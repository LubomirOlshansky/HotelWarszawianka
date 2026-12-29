extends RefCounted
## The phone's owner (F 2026-11-26, "the phone with jobs"; F 2026-12-26, one message and three apps): the
## phone button opens phone_hub.gd with phone_rules.gd's `model` of the game's facts. WORK looks for the three
## jobs as it opens: ŁUBER the next passenger (`rides.peek`, a tap = `rides.take_peeked`), GŁODNO the nearest
## kebab place from the side jobs (jobs.gd `stand_trips`; a tap pins it, the map arrow) and OGÓREK a bus tour
## (its stop is pinned). ŁUBER there is the one way to ask for a ride (F 2026-12-03): the ZADANIA row opens it
## (`open_app`), the top row has no ŁUBER button. The game pauses
## under the card (PauseReasons.PHONE). It reads the game through `m` (main.gd) when it is used, so it
## can be built before the systems it asks.
## Add-ons: Beehave and Dialogue Manager not used (a menu, no behaviour and no conversation).

const Rules := preload("res://scripts/phone_rules.gd")
const PhoneHub := preload("res://scripts/phone_hub.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Jobs := preload("res://scripts/jobs.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Activities := preload("res://scripts/activities.gd")
const QuestBook := preload("res://scripts/quest_book.gd")

var m: Node
var hud: CanvasLayer
## The jobs on WORK's screen: key -> {"owner" (whose offer it is), "offer"}. Empty anywhere else.
var _offers := {}
## Keep the row the player saw across close, including the exact part or stand.
var _suggestion := {}
## Whose job the home's own card shows (jobs.gd), for its decision.
var _offer_owner: Object
## A draw can land on a passenger nobody can drive to: WORK draws again before it says "nobody near".
const RIDE_LOOKS := 5
const NEXT_LINE_MS := 3000
var _flight_pin: Dictionary = {}
var _skip_id := ""
var _skip_attempt := -1


func _init(main: Node) -> void:
	m = main


## Connects the HUD's chip and the card's presses.
func wire(h: CanvasLayer) -> void:
	hud = h
	hud.phone_pressed.connect(open)
	var hub: Control = hud.phone_hub
	hub.closed.connect(_closed)
	hub.app_pressed.connect(_app)
	hub.home_pressed.connect(_home)
	hub.offer_taken.connect(_taken)
	hub.home_layout_changed.connect(_home_shown)
	hub.home_tick.connect(_refresh_inbox)
	hub.next_pressed.connect(_next)
	var acts: Variant = m.get("activities")
	if acts != null and acts.has_signal("inbox_changed"):
		acts.inbox_changed.connect(func(n: int) -> void: hud.set_phone_badge(n))
	hub.missed_pressed.connect(_call_back)


## The facts phone_rules.gd `model` draws from. Pause can read them without replacing the shown row.
## `search` false leaves out the nearest job: finding it walks the whole road graph (~10 ms).
func facts(remember := true, search := true) -> Dictionary:
	var wallet: Variant = m.get("wallet")
	var rides: Variant = m.get("rides")
	var flying := bool(m.get("flying"))
	var f := {"can_ride": rides != null and rides.can_request() and not flying, "flying": flying,
			"busy": busy(), "missed": _callable(_missed(), flying) if remember else []}
	var acts := m.get("activities") as Activities
	f["missed_off"] = acts.callbacks_off() if acts != null and not f.missed.is_empty() else []
	f["story"] = _story_next(wallet, f.missed)
	var status: Dictionary = hud.status_now() if hud.has_method("status_now") else {}
	if not status.is_empty():
		var active: Array = status.get("action", [])
		if active.is_empty() or (str(active[0]).is_empty() and str(active[1]).is_empty()):
			var objective := str(status.get("objective", status.get("title", "")))
			active = [objective, objective]
		if f.story.get("action") == "route":
			f.story["text"] = active
		elif f.busy:
			f["active"] = active
	if f.story.get("action") == "route" and (f.story.get("text", []) as Array).is_empty():
		f.story["text"] = Rules.words("story_underway")
	var pin := current_pin()
	if not pin.is_empty():
		var pos: Vector3 = m.call("_vehicle_position")
		var at := Vector2(pos.x, pos.z)
		pin["far"] = [Lines.far_text(at, pin["at"], true), Lines.far_text(at, pin["at"], false)]
		f["pin"] = pin
	elif not f.busy:
		if f.story.get("action") in ["complete", null]:
			f["garage_buy"] = _garage_buy()
			f["garage_entry"] = m.get("garage").quest_entry() if not (f.garage_buy as Array).is_empty() else {}
		var jobs := m.get("jobs") as Jobs
		if not f.has("garage_buy") or (f.garage_buy as Array).is_empty():
			if search and jobs != null and not bool(m.get("flying")) and jobs.places_available():
				f["trip"] = jobs.preview_stand()
	var guide: Variant = m.get("first10")
	var stories: Variant = m.get("stories")
	if remember and stories != null and stories.has_method("replay_rows"):
		f["friends"] = stories.replay_rows()
		f["heli_quests"] = stories.defs.any(func(d: Dictionary) -> bool: return str(d["id"]) in QuestBook.HELI_LINES)
	# No story before the first kebab, nor a chapter the city cannot offer yet.
	f["story_held"] = (guide != null and guide.has_method("first_win_waits") and bool(guide.first_win_waits())) \
			or stories == null or not bool(stories.has_guidance())
	if remember:
		_suggestion = f
	return f


## The one next step (phone_rules.gd `next_step`): pause, the full map and the driving screen read it here.
func next_step() -> Dictionary:
	return Rules.next_step(facts(false))


var _line: Array = []
var _line_ms := -NEXT_LINE_MS
var _line_job: Array = []
## The nearest job as last searched for, and where the car stood then: standing still never searches twice.
const TRIP_MOVED_M := 8.0
var _trip_step := {}
var _trip_at := Vector2.INF


## Whether the nearest job is worth a search now: on the ground, no chosen pin, and the jobs are free.
func _can_search() -> bool:
	var jobs := m.get("jobs") as Jobs
	return jobs != null and not bool(m.get("flying")) and current_pin().is_empty() and jobs.places_available()


## The driving screen's quiet line [pl, en] ([] none): only while nothing is on (`free`) and the phone
## is the player's. The nearest job is searched for once where the car stands, so no driving frame pays
## for it; on the move the line keeps the job's name and leaves out the metres, which would be old.
func next_line(free: bool) -> Array:
	if not free or not hud._phone_button.visible or busy():
		_line_ms = -NEXT_LINE_MS
		_trip_at = Vector2.INF
		return []
	var now := Time.get_ticks_msec()
	if now - _line_ms >= NEXT_LINE_MS:
		_line_ms = now
		var standing: bool = hud._kmh < 1
		var step := Rules.next_step(facts(false, false))
		if step.is_empty() and standing and _can_search():
			var at: Vector3 = m.call("_vehicle_position")
			var here := Vector2(at.x, at.z)
			if here.distance_to(_trip_at) > TRIP_MOVED_M:  # INF: never searched since the last job
				_trip_at = here
				_trip_step = Rules.next_step(facts(false, true))
			step = _trip_step
		var said: Array = step.get("short", step.get("line", []))
		if step.get("kind") == "trip":
			_line_job = [str(step.title[0]).get_slice(" · ", 0), str(step.title[1]).get_slice(" · ", 0)]
		elif standing or not step.is_empty() or bool(m.get("flying")):
			_line_job = []
		else:
			said = _line_job
		var head := Rules.words("next_line")
		_line = [] if said.is_empty() else [str(head[0]) % said[0], str(head[1]) % said[1]]
	return _line


## Pause's UP NEXT button: the same tap as the phone's own row, on facts read again now.
func take_next(step: Dictionary) -> void:
	facts()
	_next(str(step.kind), str(step.id))


## The map pin and an accepted delivery pointer both count as an explicit choice.
func current_pin() -> Dictionary:
	var pin: Dictionary = m.get("quest_pin")
	if pin.get("order", false) and not m.get("tracking").order_on(pin):
		return {}
	if pin.get("tour", false) and not m.get("tracking").holds_offers(pin):
		pin = pin.duplicate()
		pin.erase("tour")  # the directions can stay after the hold expires
	if not pin.is_empty() and Lines.pin_shows(pin, bool(m.get("flying"))):
		# A coordinate pin can have no QUESTS labels.
		var label := Rules.words("map_pin")
		return pin.merged({"pl": label[0], "en": label[1]})
	var jobs := m.get("jobs") as Jobs
	return jobs.stand_entry(jobs.next_stand) if jobs != null and jobs.pointing() else {}


## Pause uses the map's chapter location and visibility for its informational preview.
func story_guidance() -> Dictionary:
	var stories: Variant = m.get("stories")
	var guide: Variant = m.get("first10")
	return stories.next_guidance(null, guide != null and bool(guide.friends_wait())) if stories != null else {}


## The director supplies the chapter, temporary blocker and current miss.
func _story_next(wallet: Variant, missed: Array = []) -> Dictionary:
	var stories: Variant = m.get("stories")
	if wallet == null or stories == null or not ("intro" in wallet):
		return {}
	var reason: Array = m.call("_teleport_refusal")
	var guide: Variant = m.get("first10")
	if reason.is_empty() and (hud.call_showing() or stories.talking() or (guide != null and guide.friends_wait())):
		reason = Rules.words("busy")
	return stories.phone_story(reason, missed)


## Open NOW for a pickup, or the selected chapter even when it has no map position.
func _open_quests(id: String, pickup := false, tab := "story") -> bool:
	m.call("_open_full_map")
	if not hud.full_map_open():
		return false
	if pickup:
		hud.full_map.open_screen("jobs")
	else:
		hud.full_map.open_screen(tab, "arc_" + id if id != "" else "")
	return true


## A meaningful purchase after the workshop milestone.
func _garage_buy() -> Array:
	var garage: Variant = m.get("garage")
	if garage == null or not garage.has_method("recommendation"):
		return []
	return garage.recommendation().duplicate()


## The calls nobody answered (the director's inbox).
func _missed() -> Array:
	var acts: Variant = m.get("activities")
	return acts.inbox() if acts != null else []


## The missed calls that can be called back now: in the air only a flown caller's (the rescue line,
## the tow); the rest stay in the inbox for after landing (phone review 2026-12-20, PH-03).
func _callable(missed: Array, flying: bool) -> Array:
	var acts: Variant = m.get("activities")
	if not flying or acts == null:
		return missed
	return missed.filter(func(e: Dictionary) -> bool: return bool(acts.air_callback(str(e.get("tag", "")))))


## Something is on that a start from the phone would cut across (the map's hold refuses for the
## same reasons: main.gd `_teleport_refusal`).
func busy() -> bool:
	var stories: Variant = m.get("stories")
	return not (m.call("_teleport_refusal") as Array).is_empty() or hud.call_showing() \
			or (stories != null and stories.talking())


func open() -> void:
	if not bool(m.get("_started")) or m.get("title") != null or hud.race_view or hud.settings_open() or hud.full_map_open() or hud.phone_open():
		return
	if hud.get("vehicle_shown") == false and not bool(m.get("_phone_bench")):
		return  # Astra round 2 R04: the phone is locked until the first success, by every way in (the map's JOBS too)
	if bool(m.get("_phone_bench")):
		m.call("_end_phone_bench", false)
	print("phone: open (paused)")
	m.call("_blip_sound")
	(m.get("_pause") as PauseReasons).hold(PauseReasons.PHONE)
	var f := facts()
	hud.set_phone_badge((f["missed"] as Array).size())  # the inbox read now: one gone stale leaves the badge
	hud.open_phone(Rules.model(f))


## The phone opened straight on WORK (F 2026-12-03: the ZADANIA row "ask for a ride" opens ŁUBER here, the
## one way to ask for a ride). A job that is off now says why on its card.
func open_app(key: String) -> void:
	open()
	if hud.phone_open():
		_app("work" if Rules.JOBS.any(func(j: Array) -> bool: return j[0] == key) else key)


func _phone_decision(decision: String) -> void:
	if _offer_owner != null:
		_decide(_offer_owner, decision)
	if decision != "shown":
		_offer_owner = null


func _decide(owner: Object, decision: String) -> void:
	if owner != null and owner.has_method("offer_step"):
		owner.offer_step("pin" if owner is Jobs else "phone", decision, "phone")


## The jobs looked at and not taken are gone.
func _drop_offers() -> void:
	for key: String in _offers:
		_decide(_offers[key].owner, "displaced")
	_offers = {}
	var rides: Variant = m.get("rides")
	if rides != null:
		rides.peeked = {}


func _closed() -> void:
	_cancel_skip()
	_phone_decision("displaced")
	_drop_offers()
	var pause := m.get("_pause") as PauseReasons
	pause.release(PauseReasons.PHONE)
	_suggestion = {}
	print("phone: closed%s" % pause.still())


func _home() -> void:
	_cancel_skip()
	_phone_decision("displaced")
	_drop_offers()
	hud.phone_hub.show_home(Rules.model(facts()))


func _home_shown() -> void:
	if hud.phone_hub.shows_trip():
		if _offer_owner == null:
			_offer_owner = m.get("jobs")
			_phone_decision("shown")
	elif _offer_owner != null:
		_phone_decision("displaced")


## Main's driving tick is paused while the phone is open. Age the inbox on its home tick.
func _refresh_inbox() -> void:
	var missed := _callable(_missed(), bool(m.get("flying")))
	if missed == _suggestion.get("missed", []):
		return
	_suggestion["missed"] = missed
	var story: Dictionary = _suggestion.get("story", {})
	if story.get("id", "") != "":
		story["missed"] = missed.any(func(e: Dictionary) -> bool: return e.get("story", "") == story.id)
	hud.phone_hub.refresh_home(Rules.model(_suggestion))


## An app of the home: WORK looks for the jobs, PEOPLE is drawn by the phone itself, "cotam" opens the
## feedback card.
func _app(key: String) -> void:
	print("phone: app %s" % key)
	_phone_decision("displaced")
	match key:
		"work":
			_show_work()
		"cotam":
			hud.phone_hub.open_feedback(str(m.call("_feedback_where")))


## The three jobs as they are at this moment. What is shown is what a tap takes.
func _show_work() -> void:
	_drop_offers()
	var f := {"can_ride": false, "flying": bool(m.get("flying")), "busy": busy(), "why": m.call("_teleport_refusal"), "pin": current_pin()}
	var rides: Variant = m.get("rides")
	f.can_ride = rides != null and rides.can_request() and not f.flying
	var pos: Vector3 = m.call("_vehicle_position")
	var at := Vector2(pos.x, pos.z)
	var cards: Array = []
	for j: Array in Rules.JOBS:
		var key := str(j[0])
		var why := Rules.job_off(key, f)
		var offer := {}
		var owner: Object
		if why.is_empty():
			match key:
				"luber":
					owner = rides
					for i in RIDE_LOOKS:
						if not rides.peek().is_empty():
							offer = (rides.peeked as Dictionary).duplicate(true)
							break
				"glodno":
					var jobs := m.get("jobs") as Jobs
					owner = jobs
					if jobs != null and jobs.places_available():
						offer = Rules.food_offer(jobs.stand_trips(at, f.flying), at)
						if not offer.is_empty():
							offer["pay"] = jobs.hot_pay_range(int(offer.entry.stand))
				"ogorek":
					owner = _bus_tours()
					if owner != null:
						offer = owner.phone_offer(at)
		if not offer.is_empty():
			_offers[key] = {"owner": owner, "offer": offer}
		cards.append(Rules.job_card(key, offer, why))
	hud.phone_hub.show_work(cards)
	for key: String in _offers:
		_decide(_offers[key].owner, "shown")


## A job of WORK tapped: the ride starts, or the place is pinned on the map; the phone closes.
## The offer is taken out of `_offers` BEFORE the phone closes: closing forgets what was not taken, so a
## tap that closed first found nothing and said "busy" (Astra critique #1, 2026-12-04).
## check_phone_hub.gd `_take_after_close` guards it.
func _taken(key: String) -> void:
	print("phone: took %s" % key)
	var row: Dictionary = _offers.get(key, {})
	_offers.erase(key)
	hud.phone_hub.close()
	var offer: Dictionary = row.get("offer", {})
	var ok := false
	if not offer.is_empty():
		match key:
			"luber":
				ok = row.owner.take_peeked(offer)  # records its own decision
				if ok:
					m.set("quest_pin", {})  # the passenger is the target now; a preview alone keeps the pin (S3-54)
			"glodno":
				ok = _pin_food(offer["entry"], true)
				_decide(row.owner, "accepted" if ok else "blocked")
			"ogorek":
				# Its stop is pinned: the player gets in there. Taken work, so other offers wait on the way (`holds_offers`).
				ok = not busy() and not Lines.taken(current_pin())
				if ok:
					m.set("quest_pin", (offer["entry"] as Dictionary).merged({"tour": true}))
				_decide(row.owner, "accepted" if ok else "blocked")
	if not ok:
		_stale()


## The sightseeing bus among the director's activities (bus_tour.gd), null with --bus-tour=0.
func _bus_tours() -> Node:
	var director: Variant = m.get("activities")
	for a: Node in director.list if director != null else []:
		if a.has_method("phone_offer"):
			return a
	return null


## An app order holds offers. A suggestion is only directions, like ROUTE on the map.
func _pin_food(entry: Dictionary, order: bool) -> bool:
	var jobs := m.get("jobs") as Jobs
	if jobs == null or busy() or Lines.taken(current_pin()) or not jobs.places_available():
		return false
	var pos: Vector3 = m.call("_vehicle_position")
	if not jobs.stand_available(entry, Vector2(pos.x, pos.z), bool(m.get("flying"))):
		return false
	var pin := entry.duplicate()
	if order:
		pin["order"] = true
	m.set("quest_pin", pin)
	return true


func _stale() -> void:
	var line := Rules.words("stale")
	hud.toast(line[0], line[1])


## Read the displayed row before close. A changed pin, chapter, purchase or pickup cannot
## silently turn a tap into a different choice.
func _next(kind: String, id: String) -> void:
	if kind in ["replay", "skip_open", "skip_confirm"]:
		_story_action(kind, id)
		return
	var shown := _suggestion
	var row := Rules.next_of(shown)
	var owner: Object
	if kind == "trip":
		owner = _offer_owner
		_offer_owner = null  # The trip's own decision is recorded after validating the route.
	hud.phone_hub.close()
	if kind == "heli_quests" and bool(shown.get("heli_quests", false)):
		_open_quests("", false, "heli")
		return
	if kind == "story":
		var current := _story_next(m.get("wallet"), _missed())
		var old: Dictionary = shown.get("story", {})
		if current.get("id") == id and old.get("id") == id and current.action == old.action:
			match str(current.action):
				"route":
					return  # Closing the phone reveals the existing activity route.
				"call", "callback", "retry", "resume":
					if m.get("stories").callback(id):
						return
		_stale()
		return
	if kind == "active":
		return
	var pin := current_pin()
	var valid: bool = row.get("kind") == kind and row.get("id") == id
	var ok := false
	if valid and kind == "pickup":
		ok = not busy() and pin.get("order", false) and pin.id == id and pin.at == shown.pin.at and _open_quests("", true)
	elif valid and kind == "pin":
		# The route is on: the tap ends it, as STOP TRACKING on the map does.
		ok = not pin.get("order", false) and pin.get("id") == id and pin.get("at") == shown.pin.at
		if ok:
			m.call("_on_quest_picked", {})
			var line := Rules.words("route_ended")
			hud.toast(line[0], line[1])
	elif valid and pin.is_empty() and not busy():
		match kind:
			"garage":
				var garage: Variant = m.get("garage")
				var e: Dictionary = garage.quest_entry() if garage != null else {}
				if not e.is_empty() and _garage_buy() == shown.garage_buy:
					m.set("quest_pin", e)
					ok = true
			"trip":
				ok = _pin_food(shown.trip, false)
	if owner != null and row.get("kind") == "trip":
		owner.offer_step("pin", "accepted" if ok else "blocked", "phone")
	if not ok:
		_stale()


func _story_action(kind: String, id: String) -> void:
	var story: Variant = m.get("stories")
	if story == null:
		return
	var hub := hud.phone_hub as PhoneHub
	if hub == null or not hub.is_open():
		return
	match kind:
		"replay":
			if hub.app() != "people":
				return
			hub.close()
			if not story.replay(id):
				_stale()
		"skip_open":
			var row: Dictionary = _suggestion.get("story", {})
			if hub.app() != "" or row.get("id") != id or int(row.get("skip_attempt", -1)) < 0:
				return
			_phone_decision("displaced")
			_skip_id = id
			_skip_attempt = int(row.skip_attempt)
			hub.show_skip_confirmation(id, id == StoryArc.TAJNY_KEY)
		"skip_confirm":
			if hub.app() != "skip" or _skip_id != id:
				return
			if story.skip_current(id, _skip_attempt):
				_skip_id = ""
				_skip_attempt = -1
				hub.close()
			else:
				hub.show_skip_confirmation(id, id == StoryArc.TAJNY_KEY, true)


func _cancel_skip() -> void:
	if _skip_id == "":
		return
	var story: Variant = m.get("stories")
	if story != null:
		story.skip_decision(_skip_id, "cancel", "phone")
	_skip_id = ""
	_skip_attempt = -1


## An optional missed call still uses the director's inbox.
func _call_back(tag: String, chapter := "") -> void:
	hud.phone_hub.close()
	var acts := m.get("activities") as Activities
	var result := acts.callback_from_inbox(tag, chapter) if acts != null else Activities.Callback.EXPIRED
	if result != Activities.Callback.RINGING:
		var words := Rules.words("missed_expired" if result == Activities.Callback.EXPIRED else "busy")
		hud.toast(words[0], words[1])


## First free flight offers a pin. The phone's STORY ticket stays independent.
func first_flight() -> void:
	var wallet: Variant = m.get("wallet")
	if wallet == null or wallet.intro.has(StoryArc.FLIGHT_HOOK_KEY) or m.get("flags").autopilot or busy() \
			or hud.card_showing() or not current_pin().is_empty():
		return
	var pin := old_town_pin()
	if pin.is_empty():
		return
	wallet.mark_intro(StoryArc.FLIGHT_HOOK_KEY)
	_flight_pin = pin
	var line := StoryArc.words("heli_old_town")
	var show := Rules.button("story_show")
	var skip := Rules.button("story_ignore")
	hud.show_side_card(str(pin.pl), str(line[0]), PackedStringArray([show, skip]), pin.colour, str(pin.en), str(line[1]))
	hud.own_card(self)
	hud.set_card_close(1)


## The same place when the phone offers it and when saved map tracking brings it back.
func old_town_pin() -> Dictionary:
	var notes: Variant = m.get("notes")
	var id := "rynek_starego_miasta"
	if notes == null or not notes.by_id.has(id):
		return {}
	var place: Dictionary = notes.places[notes.by_id[id]]
	var at: Vector2 = place.at
	if not at.is_finite():
		return {}
	var pin := Lines.entry(id, "places", Lines.Line.HELI, str(place.name_pl), str(place.name_en), at, Rules.STORY_COLOUR)
	pin["short"] = QuestBook.words("flight_old_town")
	return pin


func card_pressed(index: int) -> void:
	if index == 0 and not _flight_pin.is_empty() and bool(m.get("flying")) and not busy() and current_pin().is_empty():
		m.set("quest_pin", _flight_pin)
	close_flight_hook()


func close_flight_hook() -> void:
	if hud.card_is(self):
		hud.hide_card()
	_flight_pin = {}
