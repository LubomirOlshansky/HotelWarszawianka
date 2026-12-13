extends RefCounted
## The phone's owner (F 2026-11-26, "the phone with jobs"; F 2026-11-27, the compact phone): the phone
## button opens phone_hub.gd with phone_rules.gd's `model` of the game's facts. QUESTS opens the big
## QUESTS screen (`full_map.open_screen`); ŁUBER and GŁODNO search inside the phone, then offer:
## ŁUBER the next passenger (`rides.peek`, TAKE = `rides.take_peeked`), GŁODNO the nearest kebab
## place from the side jobs (jobs.gd `offer_places`; TAKE pins it, the map arrow). ŁUBER is the one
## way to ask for a ride (F 2026-12-03): the ZADANIA row opens it (`open_app`), the top row has no
## ŁUBER button. The game pauses
## under the card (PauseReasons.PHONE). It reads the game through `m` (main.gd) when it is used, so it
## can be built before the systems it asks.
## Add-ons: Beehave and Dialogue Manager not used (a menu, no behaviour and no conversation).

const Rules := preload("res://scripts/phone_rules.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const EvTow := preload("res://scripts/ev_tow.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Feedback := preload("res://scripts/feedback.gd")

var m: Node
var hud: CanvasLayer
## The food offer on screen (phone_rules.gd `food_offer`), taken by TAKE.
var _food := {}
var _offer_owner: Object
## COTAM's card (feedback.gd, the same one Settings opens), built on first use under the phone.
var _feedback: Feedback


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
	hub.searched.connect(_searched)
	hub.offer_taken.connect(_taken)
	hub.offer_skipped.connect(_skipped)
	hub.close_overlay = _back_from_feedback
	hub.next_pressed.connect(_next)
	var acts: Variant = m.get("activities")
	if acts != null and acts.has_signal("inbox_changed"):
		acts.inbox_changed.connect(func(n: int) -> void: hud.set_phone_badge(n))
	hub.missed_pressed.connect(_call_back)


## The facts phone_rules.gd `model` draws from.
func facts() -> Dictionary:
	var wallet: Variant = m.get("wallet")
	var jobs_done := 0
	if wallet != null:
		for k: Variant in wallet.jobs:
			jobs_done += int(wallet.jobs[k])
	var rides: Variant = m.get("rides")
	return {"can_ride": rides != null and rides.can_request() and not bool(m.get("flying")),
			"busy": busy(), "jobs_done": jobs_done, "story": _story_next(wallet), "garage_buy": _garage_buy(),
			"missed": _missed()}


## The story's next chapter, for CO TERAZ?'s suggestion ({} when all are done or there is no story).
func _story_next(wallet: Variant) -> Dictionary:
	if wallet == null or m.get("stories") == null or not ("intro" in wallet):
		return {}
	var nid := StoryArc.next_id(wallet.intro, wallet.jobs)
	if nid == StoryArc.TAJNY_KEY and Tajny.calls_stopped(wallet.intro):
		# A suggestion only. Keep the opening's place in QUESTS and never lend a helicopter.
		nid = EvTow.STORY_ID
		if not Wallet.first_success(wallet) or StoryArc.is_done(nid, wallet.intro, wallet.jobs):
			return {}
	var c := StoryArc.chapter(nid)
	var f10: Variant = m.get("first10")
	if c.is_empty() or not bool(m.get("stories").playable(nid)) or (f10 != null and bool(f10.friends_wait())):
		return {}
	var title: Array = Rules.words("next_tow") if nid == EvTow.STORY_ID else c["title"]
	return {"id": nid, "title": title, "friend": c.get("friend", ["", ""]),
			"n": StoryArc.number(nid), "of": StoryArc.ids().size()}


## An upgrade Mirek can sell now ([] none): garage.gd `best_buy`.
func _garage_buy() -> Array:
	var garage: Variant = m.get("garage")
	return garage.best_buy() if garage != null and garage.has_method("best_buy") else []


## The calls nobody answered (the director's inbox).
func _missed() -> Array:
	var acts: Variant = m.get("activities")
	return acts.inbox() if acts != null else []


## Something is on that a start from the phone would cut across (the map's hold refuses for the
## same reasons: main.gd `_teleport_refusal`).
func busy() -> bool:
	var stories: Variant = m.get("stories")
	return not (m.call("_teleport_refusal") as Array).is_empty() or hud.call_showing() \
			or (stories != null and stories.talking())


func open() -> void:
	if not bool(m.get("_started")) or m.get("title") != null or hud.settings_open() or hud.full_map_open() or hud.phone_open():
		return
	if bool(m.get("_phone_bench")):
		m.call("_end_phone_bench", false)
	print("phone: open (paused)")
	m.call("_blip_sound")
	(m.get("_pause") as PauseReasons).hold(PauseReasons.PHONE)
	var f := facts()
	hud.set_phone_badge((f["missed"] as Array).size())  # the inbox read now: one gone stale leaves the badge
	hud.open_phone(Rules.model(f))


## The phone opened straight on one app (F 2026-12-03: the ZADANIA row "ask for a ride" opens ŁUBER
## here, the one way to ask for a ride). An app that is off now (no ride possible) leaves the home
## up, where its tile says why.
func open_app(key: String) -> void:
	open()
	if not hud.phone_open():
		return
	for a: Dictionary in Rules.model(facts())["apps"]:
		if str(a["key"]) == key and bool(a["enabled"]):
			_app(key)
			return


## Esc closes the phone when it is up (true), else nothing (false).
func close_if_open() -> bool:
	if hud == null or not hud.phone_open():
		return false
	hud.phone_hub.close()
	return true


func _phone_decision(decision: String) -> void:
	if _offer_owner != null and _offer_owner.has_method("offer_step"):
		_offer_owner.offer_step("pin" if _offer_owner is Jobs else "phone", decision, "phone")
	if decision != "shown":
		_offer_owner = null


func _closed() -> void:
	_phone_decision("displaced")
	var pause := m.get("_pause") as PauseReasons
	pause.release(PauseReasons.PHONE)
	var rides: Variant = m.get("rides")
	if rides != null:
		rides.peeked = {}  # a passenger looked at and not taken is gone
	_food = {}
	if _feedback != null and _feedback.visible:
		_feedback.close()  # puts the keyboard away too
	print("phone: closed%s" % pause.still())


func _home() -> void:
	_phone_decision("displaced")
	hud.phone_hub.show_home(Rules.model(facts()))


func _app_def(key: String) -> Array:
	for a: Array in Rules.APPS:
		if str(a[0]) == key:
			return a
	return []


## An app tile: the offering apps search, QUESTS opens the big screen, COTAM opens the feedback card.
func _app(key: String) -> void:
	print("phone: app %s" % key)
	match Rules.kind(key):
		"offer":
			var def := _app_def(key)
			hud.phone_hub.show_search(key, Rules.words("app_" + key), def[1])
		"screen":
			hud.phone_hub.close()
			m.call("_open_full_map")
			if hud.full_map_open():
				hud.full_map.open_screen("stories")
		"form":
			_open_feedback()


## COTAM: the feedback card over the phone (the game stays paused; BACK on the card returns to the phone).
func _open_feedback() -> void:
	var hub: Control = hud.phone_hub
	if _feedback == null:
		_feedback = Feedback.new()
		_feedback.name = "FeedbackCard"
		hub.add_child(_feedback)
		_feedback.visible = false
	_feedback.pt = hub.pt
	_feedback.safe = hub.safe
	_feedback.where = str(m.call("_feedback_where"))
	_feedback.open()


## Astra bug hunt 2026-12-07 C09: Back from COTAM returns to the phone home.
func _back_from_feedback() -> bool:
	if _feedback == null or not _feedback.visible:
		return false
	_feedback.close()
	return true


## The search is over: the offer, or nothing.
func _searched(key: String) -> void:
	var hub: Control = hud.phone_hub
	var def := _app_def(key)
	var title := Rules.words("app_" + key)
	var colour: Color = def[1]
	var offer := {}
	_food = {}
	match key:
		"luber":
			var rides: Variant = m.get("rides")
			var r: Dictionary = rides.peek() if rides != null else {}
			if not r.is_empty():
				offer = {"who": r["who"], "title": r["title"], "body": r["body"]}
		"glodno":
			var jobs := m.get("jobs") as Jobs
			if jobs != null and not busy():
				var pos: Vector3 = m.call("_vehicle_position")
				var entries := jobs.offer_places(true).map(Lines.place_entry)
				_food = Rules.food_offer(entries, Vector2(pos.x, pos.z))
				offer = _food
	if offer.is_empty():
		hub.show_none(key, title, colour)
	else:
		hub.show_offer(key, title, offer, colour)
		if hub.visible:
			_offer_owner = m.get("rides") if key == "luber" else m.get("jobs")
			_phone_decision("shown")


## TAKE: the ride starts, or the food place is pinned on the map; the phone closes.
## The offer on screen is read BEFORE the phone closes: closing forgets an offer not taken
## (`_closed` clears `rides.peeked` and `_food`), so a TAKE that closed first found nothing and said
## "busy" (Astra critique #1, 2026-12-04). check_phone_hub.gd `_take_after_close` guards it.
func _taken(key: String) -> void:
	print("phone: took %s" % key)
	var rides: Variant = m.get("rides")
	var ride: Dictionary = rides.peeked.duplicate() if rides != null else {}
	var owner := _offer_owner
	_offer_owner = null
	var food := _food.duplicate()
	hud.phone_hub.close()
	match key:
		"luber":
			if rides == null or not rides.take_peeked(ride):
				hud.toast(Rules.words("busy")[0], Rules.words("busy")[1])
			else:
				m.set("quest_pin", {})  # the passenger is the target now; a preview alone keeps the pin (S3-54)
		"glodno":
			if not food.is_empty() and not busy():
				if owner != null:
					owner.offer_step("pin", "accepted", "phone")
				# A taken order (F's playtest 2026-12-10): it holds the race offers and calls on the
				# way (map_track.gd `order_on`), as a run does.
				var order: Dictionary = (food["entry"] as Dictionary).duplicate()
				order["order"] = true
				var jobs := m.get("jobs") as Jobs
				if jobs != null:
					jobs.clear_next_stand()
				m.set("quest_pin", order)
			else:
				if owner != null:
					owner.offer_step("pin", "blocked", "phone")
				hud.toast(Rules.words("busy")[0], Rules.words("busy")[1])


## CO TERAZ?'s suggestion tapped: the story's next chapter starts (its friend, at once: story_quests.gd
## `play`, the handoff's GRAJ), or the garage is pinned on the map (the arrow leads there).
func _next(kind: String, id: String) -> void:
	print("phone: next %s %s" % [kind, id])
	hud.phone_hub.close()
	var ok := false
	match kind:
		"story":
			var stories: Variant = m.get("stories")
			ok = stories != null and not busy() and _story_next(m.get("wallet")).get("id") == id and bool(stories.play(id))
		"garage":
			var garage: Variant = m.get("garage")
			var e: Dictionary = garage.quest_entry() if garage != null else {}
			if not e.is_empty():  # not from `_quest_entries`: after a delivery it lists only the next stand
				m.set("quest_pin", e)
				ok = true
	if not ok:
		hud.toast(Rules.words("busy")[0], Rules.words("busy")[1])


## A missed call tapped: its activity's phone rings again now (the director's `take_from_inbox`).
func _call_back(tag: String) -> void:
	print("phone: call back %s" % tag)
	hud.phone_hub.close()
	var acts: Variant = m.get("activities")
	if acts == null or not bool(acts.take_from_inbox(tag)):
		hud.toast(Rules.words("busy")[0], Rules.words("busy")[1])


## SKIP: dismiss the food offer or look for the next passenger.
func _skipped(key: String) -> void:
	_phone_decision("refused")
	print("phone: skipped %s" % key)
	if key == "glodno":
		_food = {}
		_home()
	else:
		_app(key)
