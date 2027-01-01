extends RefCounted
## The phone's contents (F 2026-11-26, "the phone with jobs"; F 2026-12-26: far too much on it, unclear
## what is what; his pick is design A, one message and three apps).
## Pure, no nodes: phone.gd gathers the facts, phone_hub.gd draws what `model` returns, and
## game/tools/check_phone_hub.gd drives it with made-up facts.
##
## Every word is dialogue.json's group "phone_hub" (one line per key, TD-19): the names of the apps and of
## the companies the jobs come from (ŁUBER the ride app, GŁODNO the food-delivery app, OGÓREK the bus) are
## only there, so a rename is a text change.
##
## Facts: {"can_ride": bool (rides.gd can_request), "busy": bool (something is on: a job, a call),
## "pin" and "trip": a chosen map entry and an available pickup,
## "story": {} or {"id", "title": [pl, en], "friend": [pl, en], "n", "of"} (the story's
## next chapter), "friends": story_quests.gd `replay_rows`, "garage_buy": [] or [pl, en] (a thing at Mirek's
## the wallet can pay for now), "missed": [{"tag", "who"}] (the director's inbox, oldest first), "missed_off":
## the tags among them that cannot be called back now}.
## Model: {"card": which one card the home shows (CARD_*, "" none), "story": a chapter's card, "active": the
## words of what is on, "next": the optional destination, "missed": [{"tag", "story", "who", "caller"}]
## (newest first), "friends": the finished chapters (newest first), "badge": the calls waiting in PEOPLE,
## "apps": [{"key", "title": [pl, en]}]}.

const RideRules := preload("res://scripts/ride_rules.gd")
const JobPlaces := preload("res://scripts/job_places.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Garage := preload("res://scripts/garage.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const DIALOGUE_PATH := "res://data/dialogue.json"
const GROUP := "phone_hub"

## The home's three apps, in order: [key, colour]. WORK shows what can be earned now, PEOPLE the friends and
## the missed calls, "cotam" is the message to the author (F 2026-11-27, feedback.gd).
const APPS := [["work", Color("#ff7a2a")], ["people", Color("#7a5cff")], ["cotam", Color("#2fd36b")]]
## The jobs WORK shows, one card each, in order: [key, colour].
const JOBS := [["luber", Color("#5fd4ff")], ["glodno", Color("#ff4fd8")], ["ogorek", Color("#f2e2b0")]]
## The home's one card (`card_of`).
const CARD_ACTIVE := "active"
const CARD_STORY := "story"
const CARD_NEXT := "next"
## The food-delivery app's places: the side-job groups (jobs.gd `stand_trips`) it offers.
const FOOD_GROUPS := ["kebab"]
## The suggestion's colours: the story's gold (the UI kit's), Mirek's blue (garage.gd's).
const STORY_COLOUR := UiKit.GOLD
const GARAGE_COLOUR := Garage.GARAGE_COLOUR

static var _words := {}


## [Polish, English] for one key of the "phone_hub" group ([key, key] when missing).
static func words(key: String) -> Array:
	if _words.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_PATH)) if FileAccess.file_exists(DIALOGUE_PATH) else null
		var lines: Variant = d.get(GROUP, []) if d is Dictionary else []
		for l: Variant in lines:
			if l is Array and l.size() >= 3 and l[2] is Dictionary and l[2].has("only"):
				_words[str(l[2]["only"])] = [str(l[0]), str(l[1])]
	return _words.get(key, [key, key])


## Every key the model and the view ask for (check_phone_hub.gd checks them against the file).
static func keys() -> Array:
	var k: Array = ["b_close", "b_back", "b_take", "busy", "no_ride", "order_on", "race_on", "way_on", "none_luber", "none_glodno", "none_ogorek",
			"job_luber", "job_luber_sub", "job_glodno", "job_glodno_sub", "job_ogorek", "job_ogorek_sub", "job_pay", "job_pay_range",
			"pickup_title", "pickup_now", "pickup_metres", "pickup_drive", "pickup_stop", "pickup_enter", "pickup_air", "pickup_cancel", "pickup_expire",
			"chapter_blocked", "story_busy", "next_line", "next_call", "next_phone", "next_blocked", "next_far", "next_pin_now",
			"b_route", "b_ride", "next_route", "ride_short", "next_trip", "next_ride", "next_pin", "map_pin", "stand", "stale",
			"next_garage_sub", "missed", "missed_expired", "people_waits", "people_empty", "people_again", "b_heli_quests",
			"k_now", "k_pin", "k_garage", "k_trip", "b_guide", "b_end_route", "route_ended", "messages_missed", "story_complete", "story_land",
			"story_call", "story_callback", "story_route", "story_underway", "story_resume", "story_retry", "story_look", "story_show", "story_ignore",
			"story_skipped", "story_ended", "story_skip_trouble", "story_skip_retry_title", "story_skip_retry_body",
			"story_skip", "story_skip_quit", "story_skip_confirm", "story_skip_unlock", "story_skip_commit", "story_skip_back",
			"story_skip_blocked", "story_skip_next", "story_continue", "story_defer",
			"k_pickup", "b_view_pickup"]
	for a: Array in APPS:
		k.append("app_" + str(a[0]))
	return k


## The phone's home for these facts.
static func model(facts: Dictionary) -> Dictionary:
	var busy := bool(facts.get("busy", false))
	var apps: Array = []
	for a: Array in APPS:
		apps.append({"key": a[0], "title": words("app_" + str(a[0])), "colour": a[1]})
	var pin: Dictionary = facts.get("pin", {})
	var active: Array = facts.get("active", [])
	var friends: Array = (facts.get("friends", []) as Array).filter(func(r: Dictionary) -> bool: return r.cleared)
	friends.reverse()
	# While a chapter drives the player (its route on), the optional card would only close the phone
	# onto the chapter's route: none (phone review 2026-12-20, PH-02).
	var out := {"story": story_of(facts.get("story", {})), "active": active,
			"next": {} if not active.is_empty() or (busy and (pin.is_empty() or pin.get("order", false))) \
					or str((facts.get("story", {}) as Dictionary).get("action", "")) == "route" else next_of(facts),
			"missed": [] if busy else missed_of(facts), "friends": friends, "apps": apps}
	out["card"] = card_of(out)
	out["heli_quests"] = bool(facts.get("heli_quests", false))
	out["badge"] = (out.missed as Array).size() + int(not busy and bool(out.story.get("missed", false)))
	return out


## THE one card of the home: the work under way, an order waiting for its pickup, the friend who has the
## next chapter, else the next suggestion, else what is left of the story. Everything else has its place in
## WORK, PEOPLE or on the map.
static func card_of(home: Dictionary) -> String:
	var story: Dictionary = home.story
	if not (home.active as Array).is_empty():
		return CARD_ACTIVE
	if home.next.get("kind") == "pickup":
		return CARD_NEXT
	if not story.is_empty() and story.action != "complete":
		return CARD_STORY
	if not (home.next as Dictionary).is_empty():
		return CARD_NEXT
	return CARD_STORY if not story.is_empty() else ""


## Why a job of WORK cannot be asked for now ([] it can). Phone review 2026-12-20 (C09): the player is the
## driver, so ŁUBER says what is in the way, never "no drivers".
## `why` is what is on, in the map's own words (main.gd `_teleport_refusal`); without it a plain "not now".
static func job_off(key: String, facts: Dictionary) -> Array:
	var now: Array = facts.get("why", [])
	if now.is_empty():
		now = words("busy")
	if key == "luber":
		if bool(facts.get("can_ride", false)):
			return []
		return words("no_ride") if bool(facts.get("flying", false)) else now
	if bool(facts.get("pin", {}).get("order", false)):
		return words("order_on")
	if facts.get("pin", {}).has("call_out"):
		return words("race_on")
	if Lines.taken(facts.get("pin", {})):
		return words("way_on")
	return now if bool(facts.get("busy", false)) else []


## One card of WORK: {"key", "colour", "title", "sub", "pay" ([] none), "who" (the passenger's face, ""), "ready"}.
## `offer` is what is on now ({} nothing: `why` says it, or the job's own "nobody near").
static func job_card(key: String, offer: Dictionary, why: Array = []) -> Dictionary:
	var colour := Color.WHITE
	for j: Array in JOBS:
		if j[0] == key:
			colour = j[1]
	var card := {"key": key, "colour": colour, "title": words("job_" + key), "sub": why if not why.is_empty() else words("none_" + key),
			"pay": [], "who": "", "ready": not offer.is_empty()}
	if offer.is_empty():
		return card
	var sub := words("job_%s_sub" % key)
	var one := words("job_pay")
	match key:
		"luber":
			card.who = str(offer.name)
			if float(offer.road) > JobPlaces.RIDE_MAX:
				card.title = JobPlaces.LONG_RIDE
			card.sub = [sub[0] % [offer.name, roundi(offer.away), RideRules.km(offer.road)],
					sub[1] % [offer.name, roundi(offer.away), RideRules.km(offer.road, false)]]
			var fare := RideRules.fare_of(offer.road, offer.night, offer.rain)
			card.pay = [one[0] % fare, one[1] % fare]
		"glodno":
			card.sub = [sub[0] % offer.far[0], sub[1] % offer.far[1]]
			var span := words("job_pay_range")
			card.pay = [span[0] % offer.pay, span[1] % offer.pay]
		"ogorek":
			card.sub = [sub[0] % [offer.name[0], offer.far[0]], sub[1] % [offer.name[1], offer.far[1]]]
			card.pay = [one[0] % offer.pay, one[1] % offer.pay]
	return card


## The main chapter's ticket is independent of the optional destination and missed rows.
static func story_of(story: Dictionary) -> Dictionary:
	if story.is_empty():
		return {}
	var action := str(story.get("action", "call"))
	if action == "complete":
		var earned := int(story.get("earned", story.of))
		var title := words("story_complete")
		if earned < int(story.of):
			title = words("story_ended")
			title = [title[0] % [earned, story.of], title[1] % [earned, story.of]]
		return {"id": "", "title": title, "action": action}
	var title := ["%s · %s" % [story.friend[0], story.title[0]], "%s · %s" % [story.friend[1], story.title[1]]]
	var reason: Array = story.get("reason", [])
	if not str(story.get("reason_key", "")).is_empty():
		reason = words(story.reason_key)
	return {"id": story.id, "title": title, "who": story.friend, "name": story.title, "face": str(story.friend[0]), "action": action,
			"text": story.get("text", []), "reason": reason, "missed": story.get("missed", false),
			"skip_attempt": story.get("skip_attempt", -1)}


## THE next step, one for every screen (UI critique 2026-12-21: pause, map, phone and the driving screen
## gave four answers): the story's next chapter, then what `next_of` picks (the workshop, the nearest
## job). A chosen pin is what the player does now, not what is next. `line` is its one short line and
## `ready` whether a press can start it; a call that cannot go out says why in `sub`.
static func next_step(facts: Dictionary) -> Dictionary:
	var story := {} if bool(facts.get("story_held", false)) else story_of(facts.get("story", {}))
	if not story.is_empty() and not story.action in ["complete", "route"]:
		var friend: Array = facts.story.friend
		var ready: bool = story.action != "blocked"
		var call := words("next_call")
		var sub: Array = [str(call[0]) % friend[0], str(call[1]) % friend[1]]
		var line := sub
		var resumes := bool(facts.story.get("resumes", false))
		if not ready and not (story.reason as Array).is_empty():
			sub = words("story_land_resume") if resumes and facts.story.get("reason_key", "") == "story_land" else story.reason
		elif resumes:
			sub = words("story_underway")  # it goes on by itself: nobody has to be called
		if sub == line:  # on the road the line says where to do it: it is words, not a button
			var phone := words("next_phone")
			line = [str(phone[0]) % friend[0], str(phone[1]) % friend[1]]
		else:
			var why := words("next_blocked")
			line = [str(why[0]) % [friend[0], sub[0]], str(why[1]) % [friend[1], sub[1]]]
		return {"kind": "story", "id": story.id, "title": story.title, "face": str(friend[1]), "sub": sub, "line": line,
				"ready": ready, "entry": {}}
	var row := next_of(facts.merged({"pin": {}}, true))
	if row.is_empty():
		return {}
	row["line"] = row.title
	row["ready"] = true
	row["entry"] = facts.get("garage_entry", {})
	if row.kind == "trip":
		var far := words("next_far")
		var metres := roundi(facts.trip.road)
		row["line"] = [str(far[0]) % [row.title[0], metres], str(far[1]) % [row.title[1], metres]]
		row["entry"] = facts.trip
		# While driving only what it is and how far: the street is on the map and in the phone.
		row["short"] = [str(far[0]) % [str(row.title[0]).get_slice(" · ", 0), metres], str(far[1]) % [str(row.title[1]).get_slice(" · ", 0), metres]]
	return row


## A chosen destination wins the optional row. Otherwise use the shop or a pickup.
static func next_of(facts: Dictionary) -> Dictionary:
	var pin: Dictionary = facts.get("pin", {})
	if not pin.is_empty():
		var far: Array = pin.get("far", words("b_route"))
		if pin.get("order", false):
			return {"kind": "pickup", "id": pin.id, "colour": pin.colour, "title": [pin.pl, pin.en],
					"verb": "b_view_pickup", "sub": far}
		var w := words("next_pin")
		# A pin IS the route: the arrow and the road line follow it already, so its card ends it. GUIDE ME
		# here only closed the phone (F 2026-12-27: "what does guide me do?").
		return {"kind": "pin", "id": pin["id"], "colour": pin["colour"], "title": [pin["pl"], pin["en"]], "verb": "b_end_route",
				"distance": far, "sub": [w[0] % far[0], w[1] % far[1]]}
	var g: Array = facts.get("garage_buy", [])
	if not g.is_empty():
		return {"kind": "garage", "id": "garage", "colour": GARAGE_COLOUR, "face": "mirek", "verb": "b_guide",
				"title": g, "sub": words("next_garage_sub")}
	var trip: Dictionary = facts.get("trip", {})
	if not trip.is_empty() and is_finite(trip.get("road", INF)):
		# Keep the distance separate from the destination name.
		var w := words("next_route")
		var road: float = trip["road"]
		return {"kind": "trip", "id": trip["id"], "colour": trip["colour"], "title": [trip.pl, trip.en], "verb": "b_guide",
				"sub": [JobPlaces.mark_distance(w[0] % roundi(road), road, JobPlaces.Leg.PICKUP, true),
						JobPlaces.mark_distance(w[1] % roundi(road), road, JobPlaces.Leg.PICKUP, false)]}
	return {}


## NOW is a view of the exact reservation, never another search for the closest stand.
static func pickup_entry(pin: Dictionary, flying: bool) -> Dictionary:
	var label := words("pickup_now")
	var e := Lines.entry("now", "now", Lines.Line.HELI if flying else Lines.Line.CAR,
			label[0] % pin.pl, label[1] % pin.en, pin.at, pin.colour, Lines.NOW)
	e["order"] = true
	return e


## Shared by the receipt and the route toast. Distances here are road metres.
static func trip_line(entry: Dictionary) -> Array:
	var w := words("next_trip")
	var road: float = entry["road"]
	return [JobPlaces.mark_distance(w[0] % [entry["pl"], roundi(road)], road, JobPlaces.Leg.PICKUP, true),
			JobPlaces.mark_distance(w[1] % [entry["en"], roundi(road)], road, JobPlaces.Leg.PICKUP, false)]


static func ride_line(ride: Dictionary) -> Array:
	var w := words("next_ride")
	var dest: Array = ride["story"]["to"]["name"] if not ride["story"].is_empty() else [ride["dest"], ride["dest"]]
	var road: float = ride["road"]
	var line: Array[String] = []
	for lang in 2:
		var distance := RideRules.offer_km(road, lang == 0) if road > JobPlaces.RIDE_MAX else "%d m" % roundi(road)
		line.append(str(w[lang]).replace("%d m", "%s") % [dest[lang], distance])
	return line


## Leave room for the buttons above the pedals in the narrow side column.
## Keep the passenger’s last words and the total, tip and rating on the short receipt.
static func ride_body(text: Array, line: Array, receipt: Dictionary, width: float) -> Array:
	var body := [text[1], text[3]]
	if width < 350.0:
		var w := words("ride_short")
		var comment: Array = receipt.comment
		for lang in 2:
			var quote := str(comment[lang]) + "\n" if not comment.is_empty() else ""
			body[lang] = quote + w[lang] % [receipt.pay.total, receipt.pay.tip, RideRules.num(receipt.rating, 2, lang == 0)]
	for lang in 2:
		body[lang] += "\n" + line[lang]
	return body


## A chosen route resumes when the card closes. No second offer competes with it.
static func pin_line(pin: Dictionary) -> Array:
	var w := words("next_pin")
	return [w[0] % pin.pl, w[1] % pin.en]


static func button(key: String) -> String:
	return "%s|%s" % words(key)


## The missed calls, the newest first (a caller's name "pl|en" splits into both languages).
static func missed_of(facts: Dictionary) -> Array:
	var out: Array = []
	var story: Dictionary = facts.get("story", {})
	# A chapter's own card replaces its missed call when the card can call the chapter.
	var story_calls := str(story.get("action", "call")) in ["call", "callback", "retry", "resume"]
	var story_id := str(story.get("id", ""))
	for entry: Dictionary in facts.get("missed", []):
		if (facts.get("missed_off", []) as Array).has(entry.get("tag", "")) \
				or (story_calls and story_id != "" and entry.get("story", "") == story_id):
			continue
		var who := str(entry.get("who", ""))
		out.push_front({"tag": str(entry.get("tag", "")), "story": str(entry.get("story", "")), "who": who,
				"caller": [who.get_slice("|", 0), who.get_slice("|", who.get_slice_count("|") - 1)]})
	return out


## The kebab stand GŁODNO sends the player to: the nearest one open, from `from`. {} when there is none.
static func food_offer(entries: Array, from: Vector2) -> Dictionary:
	var best := {}
	var best_d := INF
	for e: Dictionary in entries:
		if not FOOD_GROUPS.has(str(e.get("group", ""))):
			continue
		var at: Vector2 = e["at"]
		if not at.is_finite() or not e.get("open", true) or e.get("cool", false):
			continue
		var d: float = e.get("road", from.distance_to(at))
		if d < best_d:
			best_d = d
			best = e
	if best.is_empty():
		return {}
	var at: Vector2 = best["at"]
	var far := [Lines.far_text(from, at, true), Lines.far_text(from, at, false)]
	if best.has("road"):
		far.fill("%d\u00a0m" % roundi(best_d))
	for lang in 2:
		far[lang] = JobPlaces.mark_distance(far[lang], best_d, JobPlaces.Leg.PICKUP, lang == 0)
	return {"entry": best, "far": far}
