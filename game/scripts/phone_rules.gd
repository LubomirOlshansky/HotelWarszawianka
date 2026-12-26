extends RefCounted
## The phone's contents (F 2026-11-26, "the phone with jobs"; redesigned 2026-11-27: a compact portrait
## phone with four apps; ŁUBER and GŁODNO search and offer inside it, QUESTS opens the big screen).
## Pure, no nodes: phone.gd gathers the facts, phone_hub.gd draws what `model` returns, and
## game/tools/check_phone_hub.gd drives it with made-up facts.
##
## Every word is dialogue.json's group "phone_hub" (one line per key, TD-19): the apps' names
## (ŁUBER the ride app, GŁODNO the food-delivery app, COTAM the messenger) are only there, so a rename
## is a text change.
##
## Facts: {"can_ride": bool (rides.gd can_request), "busy": bool (something is on: a job, a call),
## "pin" and "trip": a chosen map entry and an available pickup, "jobs_done": int,
## "story": {} or {"id", "title": [pl, en], "friend": [pl, en], "n", "of"} (the story's
## next chapter), "garage_buy": [] or [pl, en] (a thing at Mirek's the wallet can pay for now),
## "missed": [{"tag", "who"}] (the director's inbox, oldest first), "missed_off": the tags among them that
## cannot be called back now}.
## Model: {"title": [pl, en], "story": a dedicated chapter ticket, "next": the optional destination,
## "missed": [{"tag", "who", "title", "sub"}] (newest first, at most MISSED_ROWS), "apps": [app]}, an app
## {"key", "title": [pl, en], "sub": [pl, en], "colour", "enabled": bool}.
## STORY stays above active work, the chosen destination, optional missed calls and apps.

const RideRules := preload("res://scripts/ride_rules.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Garage := preload("res://scripts/garage.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const DIALOGUE_PATH := "res://data/dialogue.json"
const GROUP := "phone_hub"

## The apps in the order the phone shows them: [key, colour, kind]. "cotam" is the messenger parody
## (F 2026-11-27: it is the feedback form, a message to the author). kind: "offer" an app that searches
## and offers inside the phone, "screen" opens the big QUESTS screen, "form" opens the feedback card
## (feedback.gd), "soon" does nothing yet (no app is "soon" now; the kind stays for the next one).
const APPS := [["luber", Color("#5fd4ff"), "offer"], ["glodno", Color("#ff4fd8"), "offer"],
		["ogorek", Color("#f2e2b0"), "offer"],
		["quests", Color("#ff7a2a"), "screen"], ["cotam", Color("#2fd36b"), "form"]]
## The food-delivery app's places: the side-job groups (jobs.gd `stand_trips`) it offers.
const FOOD_GROUPS := ["kebab"]
## The missed calls the home lists (the newest), above the apps: one row, its title counts the rest.
const MISSED_ROWS := 1
## The suggestion's colours: the story's gold (the UI kit's), Mirek's blue (garage.gd's).
const STORY_COLOUR := UiKit.GOLD
const GARAGE_COLOUR := Garage.GARAGE_COLOUR
## Seconds the "looking for…" screen is up before an offer (or nothing) shows.
const SEARCH_S := 1.4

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
	var k: Array = ["title", "b_close", "b_back", "b_take", "b_skip", "soon", "busy", "no_ride", "searching",
			"none_luber", "none_glodno", "none_ogorek", "offer_glodno", "offer_glodno_sub",
			"pickup_title", "pickup_now", "pickup_metres", "pickup_drive", "pickup_stop", "pickup_enter", "pickup_air", "pickup_cancel", "pickup_expire",
			"chapter_blocked", "story_busy", "next_line", "next_call", "next_blocked", "next_far", "next_pin_now",
			"b_route", "b_ride", "next_route", "ride_short", "next_trip", "next_ride", "next_pin", "map_pin", "stand", "stale",
			"next_garage_sub", "missed", "missed_sub", "missed_expired",
			"k_pin", "k_garage", "k_trip", "b_guide", "b_callback", "messages_missed", "story_label", "story_complete", "story_land", "story_missed",
			"story_call", "story_callback", "story_route", "story_underway", "story_resume", "story_retry", "story_look", "story_show", "story_ignore",
			"story_chapters", "story_current", "story_prerequisite", "story_skipped", "story_skipped_replay", "story_medal_replay",
			"story_gold", "story_silver", "story_ended", "story_skip_trouble", "story_skip_retry_title", "story_skip_retry_body",
			"story_skip", "story_skip_quit", "story_skip_confirm", "story_skip_unlock", "story_skip_commit", "story_skip_back",
			"story_skip_blocked", "story_skip_next", "story_continue", "story_defer", "story_back",
			"k_pickup", "b_view_pickup"]
	for a: Array in APPS:
		k.append("app_" + str(a[0]))
		k.append("app_%s_sub" % a[0])
	return k


## What an app does when tapped: "offer", "screen", "form" or "soon" ("" for an unknown key).
static func kind(key: String) -> String:
	for a: Array in APPS:
		if str(a[0]) == key:
			return str(a[2])
	return ""


## The phone's home for these facts.
static func model(facts: Dictionary) -> Dictionary:
	var busy := bool(facts.get("busy", false))
	var apps: Array = []
	for a: Array in APPS:
		var key := str(a[0])
		var enabled := str(a[2]) != "soon"
		if key == "luber":
			enabled = bool(facts.get("can_ride", false))
		elif key in ["glodno", "ogorek"]:
			enabled = not busy and not bool(facts.get("pin", {}).get("order", false))
		apps.append({"key": key, "title": words("app_" + key), "sub": _sub(key, facts, enabled),
				"colour": a[1], "enabled": enabled})
	var pin: Dictionary = facts.get("pin", {})
	var active: Array = facts.get("active", [])
	# One page (F 18 Dec, Kebabulo plan E): under STORY one row, the work under way, or if none the
	# next suggestion; a missed call from another friend keeps its one callback row.
	return {"title": words("title"), "story": story_of(facts.get("story", {})),
			# While a chapter drives the player (its route on), the optional row would only close the phone
			# onto the chapter's route: none (phone review 2026-12-20, PH-02).
			"active": active, "next": {} if not active.is_empty() or (busy and (pin.is_empty() or pin.get("order", false))) \
					or str((facts.get("story", {}) as Dictionary).get("action", "")) == "route" else next_of(facts),
			"missed": [] if busy else missed_of(facts), "apps": apps}


## The main chapter's ticket is independent of the optional destination and missed rows.
static func story_of(story: Dictionary) -> Dictionary:
	if story.is_empty():
		return {}
	var label := words("story_label")
	var head := [str(label[0]) % [story.n, story.of], str(label[1]) % [story.n, story.of]]
	var action := str(story.get("action", "call"))
	if action == "complete":
		var earned := int(story.get("earned", story.of))
		var title := words("story_complete")
		if earned < int(story.of):
			title = words("story_ended")
			title = [title[0] % [earned, story.of], title[1] % [earned, story.of]]
		return {"id": "", "head": head, "title": title, "action": action}
	var title := ["%s · %s" % [story.friend[0], story.title[0]], "%s · %s" % [story.friend[1], story.title[1]]]
	var reason: Array = story.get("reason", [])
	if not str(story.get("reason_key", "")).is_empty():
		reason = words(story.reason_key)
	return {"id": story.id, "head": head, "title": title, "face": str(story.friend[0]), "action": action,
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
		if not ready:
			sub = story.reason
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
		# The ticket's kicker already identifies the pin. Pause uses the full context.
		return {"kind": "pin", "id": pin["id"], "colour": pin["colour"], "title": [pin["pl"], pin["en"]], "verb": "b_guide",
				"distance": far, "sub": [w[0] % far[0], w[1] % far[1]]}
	var g: Array = facts.get("garage_buy", [])
	if not g.is_empty():
		return {"kind": "garage", "id": "garage", "colour": GARAGE_COLOUR, "face": "mirek", "verb": "b_guide",
				"title": g, "sub": words("next_garage_sub")}
	var trip: Dictionary = facts.get("trip", {})
	if not trip.is_empty() and is_finite(trip.get("road", INF)):
		# Keep the distance separate from the destination name.
		var w := words("next_route")
		return {"kind": "trip", "id": trip["id"], "colour": trip["colour"], "title": [trip.pl, trip.en], "verb": "b_guide",
				"sub": [w[0] % roundi(trip.road), w[1] % roundi(trip.road)]}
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
	var metres := roundi(entry["road"])
	return [w[0] % [entry["pl"], metres], w[1] % [entry["en"], metres]]


static func ride_line(ride: Dictionary) -> Array:
	var w := words("next_ride")
	var dest: Array = ride["story"]["to"]["name"] if not ride["story"].is_empty() else [ride["dest"], ride["dest"]]
	return [w[0] % [dest[0], roundi(ride["road"])], w[1] % [dest[1], roundi(ride["road"])]]


## Leave room for the buttons above the pedals in the narrow side column.
## Keep the passenger’s last words and the total, tip and rating on the short receipt.
static func ride_body(text: Array, line: Array, receipt: Dictionary, width: float) -> Array:
	var body := [text[1], text[3]]
	if width < 320.0:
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


## The missed calls' rows, the newest first (a caller's name "pl|en" splits into both languages).
static func missed_of(facts: Dictionary) -> Array:
	var out: Array = []
	var story: Dictionary = facts.get("story", {})
	# A chapter's ticket replaces its inbox button when the ticket can call the chapter.
	var story_calls := str(story.get("action", "call")) in ["call", "callback", "retry", "resume"]
	var story_id := str(story.get("id", ""))
	var box: Array = (facts.get("missed", []) as Array).filter(func(entry: Dictionary) -> bool:
		return not (facts.get("missed_off", []) as Array).has(entry.get("tag", "")) \
				and (not story_calls or story_id == "" or entry.get("story", "") != story_id))
	for i in range(box.size() - 1, -1, -1):
		if out.size() >= MISSED_ROWS:
			break
		var who := str(box[i].get("who", ""))
		var parts := who.split("|")
		var pl := parts[0]
		var en := parts[1] if parts.size() > 1 else parts[0]
		var w := words("missed")
		var more := "(+%d)" % (box.size() - 1) if box.size() > 1 else ""
		var suffix := " " + more if more != "" else ""
		out.append({"tag": str(box[i].get("tag", "")), "story": str(box[i].get("story", "")), "who": who,
				"caller": [pl, en], "more": more, "title": [str(w[0]) % pl + suffix, str(w[1]) % en + suffix],
				"sub": words("missed_sub")})
	return out


static func _sub(key: String, facts: Dictionary, enabled: bool) -> Array:
	match key:
		"luber":
			# Phone review 2026-12-20 (C09): the player is the driver, so the tile says why it is off:
			# land first in the air, otherwise something is on.
			if enabled:
				return words("app_luber_sub")
			return words("no_ride") if bool(facts.get("flying", false)) else words("busy")
		"glodno", "ogorek":
			return words("app_%s_sub" % key) if enabled else words("busy")
		"quests":
			var n := int(facts.get("jobs_done", 0))
			var w := words("app_quests_sub")
			return [str(w[0]) + (" · %d" % n if n > 0 else ""), str(w[1]) + (" · %d" % n if n > 0 else "")]
	return words("app_%s_sub" % key)


## The food app's offer from the side-job places (quest_lines.gd `place_entry`), with the distance
## measured from `from` to the chosen stand. {} when no stand is eligible.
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
	var name_pl := str(best["pl"])
	var name_en := str(best["en"])
	var at: Vector2 = best["at"]
	var far_pl := Lines.far_text(from, at, true)
	var far_en := Lines.far_text(from, at, false)
	if best.has("road"):
		far_pl = "%d\u00a0m" % roundi(best_d)
		far_en = far_pl
	var t := words("offer_glodno")
	var sub := words("offer_glodno_sub")
	return {"entry": best, "who": "", "colour": best["colour"], "title": t,
			"body": [name_pl + " · " + far_pl + "\n" + str(sub[0]), name_en + " · " + far_en + "\n" + str(sub[1])]}
