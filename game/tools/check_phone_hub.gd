extends SceneTree
## The phone's contents and card (phone_rules.gd, phone_hub.gd; F 2026-11-26/27), pure: made-up facts in.
## Checks that:
## - every word key the rules and the view ask for is in dialogue.json's "phone_hub" group in both
##   languages;
## - the apps come in order (ŁUBER, GŁODNO, ZADANIA, COTAM), COTAM never enabled, ŁUBER only when a ride
##   can be requested (and then says why not), GŁODNO off while something is on; what each app does
##   (offer, screen, form, soon);
## - the food offer is the nearest kebab place of the entries (others ignored, none: {});
## - the card draws: the home's four tiles, the search screen, an offer (TAKE / SKIP), nothing on
##   offer, every control at least 44 pt, and each press hands its key back; the search ends by itself;
## - one way to ask for a ride (F 2026-12-03, "why a phone with ŁUBER and a ŁUBER on the top"): the phone's
##   ŁUBER app. No script puts up an idle ŁUBER context button (show_pill owner "ride"), hud.gd's
##   PILL_RANK has no "ride", rides.gd has no request() nor its "Szukam kursu…" wait, and the ZADANIA
##   row "ask for a ride" opens the phone on ŁUBER (main.gd -> phone.gd `open_app`).
## - TAKE really takes (Astra critique #1, 2026-12-04): phone.gd `_taken` closes the card, and closing
##   forgets an offer not taken, so the ride offered and the food place pinned must be read first.
##   Runs the real phone.gd and phone_hub.gd with a made-up main, HUD and rides.
##   godot --headless --path game --max-fps 60 --quit-after 3600 --script res://tools/check_phone_hub.gd -- --nosave

const Rules := preload("res://scripts/phone_rules.gd")
const PhoneHub := preload("res://scripts/phone_hub.gd")
const Lang := preload("res://scripts/lang.gd")
const Phone := preload("res://scripts/phone.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Hud := preload("res://scripts/hud.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Main := preload("res://scripts/main.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const Access := preload("res://scripts/access.gd")
const RideRules := preload("res://scripts/ride_rules.gd")
const Feedback := preload("res://scripts/feedback.gd")

var _problems := 0
var _got: Array = []


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("FAIL: " + what)


func _initialize() -> void:
	for k: String in Rules.keys():
		var w := Rules.words(k)
		_expect(w[0] != k and w[1] != k and str(w[0]) != "" and str(w[1]) != "", "word key %s missing or empty" % k)
	var m := Rules.model({"can_ride": true, "busy": false, "jobs_done": 12})
	var keys: Array = []
	for a: Dictionary in m["apps"]:
		keys.append(a["key"])
	_expect(keys == ["luber", "glodno", "ogorek", "quests", "cotam"], "apps order %s" % [keys])
	_expect(bool(m["apps"][4]["enabled"]), "COTAM is the feedback form, always on")
	_expect(bool(m["apps"][0]["enabled"]) and bool(m["apps"][1]["enabled"]) and bool(m["apps"][2]["enabled"]) and bool(m["apps"][3]["enabled"]), "four apps on")
	_expect(str(m["apps"][3]["sub"][1]).ends_with("12"), "the jobs count shows: %s" % [m["apps"][3]["sub"]])
	var off := Rules.model({"can_ride": false, "busy": true, "flying": true})
	_expect(not bool(off["apps"][0]["enabled"]) and off["apps"][0]["sub"] == Rules.words("no_ride"), "no ride in the air: off and says land first")
	var off_ground := Rules.model({"can_ride": false, "busy": true})
	_expect(off_ground["apps"][0]["sub"] == Rules.words("busy"), "no ride on the ground: says something is on, never 'no drivers' (C09)")
	var routed := Rules.model({"story": {"id": "tesla", "n": 2, "of": 6, "friend": ["Bartek", "Bartek"], "title": ["T", "T"], "action": "route"},
			"busy": true, "pin": {"at": Vector2(10, 10), "pl": "Garaż", "en": "Garage", "far": ["1 km", "1 km"]}})
	_expect((routed["next"] as Dictionary).is_empty(), "a chapter on its route: no optional pin row that only closes the phone (PH-02)")
	_expect(not bool(off["apps"][1]["enabled"]) and not bool(off["apps"][2]["enabled"]), "busy: the food and the bus app are off")
	_expect(bool(off["apps"][3]["enabled"]), "QUESTS stays on")
	_expect(Rules.kind("luber") == "offer" and Rules.kind("glodno") == "offer" and Rules.kind("ogorek") == "offer" and Rules.kind("quests") == "screen"
			and Rules.kind("cotam") == "form" and Rules.kind("x") == "", "what each app does")
	var entries := [
		{"id": "a", "group": "kebab", "pl": "Daleki Kebab", "en": "Far Kebab", "at": Vector2(500, 0), "colour": Color.RED},
		{"id": "b", "group": "kebab", "pl": "Bliski Kebab", "en": "Near Kebab", "at": Vector2(80, 0), "colour": Color.RED},
		{"id": "c", "group": "sloik", "pl": "Słoiki", "en": "Jars", "at": Vector2(10, 0), "colour": Color.RED}]
	var food := Rules.food_offer(entries, Vector2.ZERO)
	_expect(not food.is_empty() and food["entry"]["id"] == "b", "the nearest kebab place is offered, got %s" % [food.get("entry", {}).get("id", "none")])
	_expect(Rules.food_offer([entries[2]], Vector2.ZERO).is_empty(), "no kebab place: no food offer")
	entries[1]["road"] = INF
	entries[0]["road"] = 620.0
	_expect(Rules.food_offer(entries, Vector2.ZERO).entry.id == "a", "unreachable counter ignored")
	_expect(Rules.food_offer([entries[1]], Vector2.ZERO).is_empty(), "no straight-line fallback for an unreachable pickup")
	_co_teraz_rules()
	_one_ride_door()
	await process_frame  # the root takes the card into the tree on the first frame
	await _view(m)
	await _co_teraz_view()
	await _action_words()
	await _small_iphones()
	await _feedback_targets()
	await _story_ticket()
	await _co_teraz_facts()
	await _ride_preview()
	await _take_after_close()
	await _food_search()
	await _modal_input(m)
	await _phone_edges()
	await _trip_decisions()
	await _standing_search()
	if _problems == 0:
		print("check_phone_hub: OK")
		quit(0)
	else:
		print("check_phone_hub: %d problems" % _problems)
		quit(1)


## STORY stays visible with the optional v3 ticket and inbox.
func _co_teraz_rules() -> void:
	var story := {"id": "padel", "title": ["Padel na Desce", "Padel at the Deck"], "friend": ["Kuba", "Kuba"], "n": 3, "of": 7}
	var missed := [{"tag": "rave", "who": "Mati"}, {"tag": "rescue", "who": "Dyspozytor 112|Dispatch 112"}, {"tag": "mirek", "who": "Mirek"}]
	var m := Rules.model({"can_ride": true, "busy": false, "story": story, "garage_buy": ["Nitro", "Nitro"], "missed": missed})
	_expect(m["title"] == Rules.words("title") and str(m["title"][0]) == "CO TERAZ?", "the phone's title is CO TERAZ?: %s" % [m["title"]])
	var story_row: Dictionary = m.get("story", {})
	_expect(story_row.get("id") == "padel" and m.next.get("kind") == "garage",
			"STORY is independent of the optional destination row")
	var blocked: Dictionary = Rules.model({"busy": true, "story": story}).get("story", {})
	_expect(blocked.get("id") == "padel", "STORY survives an active side job")
	var pin := Lines.entry("chosen", "garage", Lines.Line.CAR, "A", "B", Vector2.ONE, Color.RED)
	pin["far"] = ["50 m", "50 m"]
	var trip := pin.merged({"road": 120})
	var top := Rules.model({"pin": pin, "story": story, "garage_buy": ["Nitro", "Nitro"], "trip": trip, "missed": missed})
	_expect(top.story.id == "padel" and top.next.kind == "pin" and top.missed == m.missed,
			"the v3 route ticket and inbox remain below STORY")
	_expect(Rules.next_of({"trip": trip}).sub[1].contains("120 m"), "short trip after the shop")
	# One next step for every screen: the story first, even with a pin; then the job, with its road metres.
	var told := {"id": "tajny", "n": 1, "of": 7, "title": ["A", "A"], "friend": ["Kebabulo", "Kebabulo"], "action": "call"}
	_expect(Rules.next_step({"story": told, "trip": trip}).line[1] == "Call Kebabulo", "next step: the story comes first")
	var grounded := Rules.next_step({"story": told.merged({"action": "blocked", "reason_key": "story_land"}, true), "trip": trip})
	_expect(not grounded.ready and grounded.sub[1] == "Land to call." and grounded.line[1].contains("Land to call."), "next step: a blocked call says why")
	for held: Dictionary in [{"story": told, "story_held": true, "trip": trip}, {"story": told.merged({"action": "complete"}, true), "trip": trip}]:
		_expect(Rules.next_step(held).kind == "trip" and Rules.next_step(held).line[1].contains("120 m"), "next step: the nearest job by road")
	var g := Rules.model({"busy": false, "garage_buy": ["Nitro", "Nitro"], "trip": trip})
	_expect(str(g["next"].get("kind", "")) == "garage" and str(g["next"]["title"][1]).contains("Nitro"), "no chapter left: an upgrade Mirek can sell: %s" % [g["next"]])
	_expect(Rules.model({"busy": false})["next"].is_empty(), "nothing to suggest: no row")
	var rows: Array = m["missed"]
	_expect(rows.size() == Rules.MISSED_ROWS and str(rows[0]["tag"]) == "mirek" and str(rows[0]["title"][1]).ends_with("(+2)"),
			"the newest missed call first, at most MISSED_ROWS, the rest counted: %s" % [rows])
	var one: Array = Rules.model({"busy": false, "missed": [{"tag": "rescue", "who": "Dyspozytor 112|Dispatch 112"}]})["missed"]
	_expect(str(one[0]["title"][0]).contains("Dyspozytor 112") and not str(one[0]["title"][0]).contains("|")
			and str(one[0]["title"][1]).contains("Dispatch 112"), "a caller's \"pl|en\" name splits: %s" % [one[0]["title"]])
	var busy := Rules.model({"busy": true, "story": story, "missed": missed})
	_expect(busy["next"].is_empty() and (busy["missed"] as Array).is_empty(), "something on: no suggestion and no call back")
	var one_off: Array = Rules.model({"busy": false, "missed": missed, "missed_off": ["mirek"]})["missed"]
	_expect(one_off.size() == 1 and one_off[0].tag == "rescue",
			"a missed call that would be refused now has no row, the next one has: %s" % [one_off])
	var smola := {"id": "smola", "title": ["Smoła", "Smoła"], "friend": ["Mati", "Mati"], "n": 5, "of": 7, "missed": true}
	var mati := Rules.model({"story": smola, "missed": [{"tag": "rave", "story": "rave", "who": "Mati"},
			{"tag": "rave", "story": "smola", "who": "Mati"}]})
	_expect(mati.story.get("missed", false) and mati.missed.size() == 1 and mati.missed[0].story == "rave",
			"STORY shows Smoła's miss and Mati's separate rave remains callable from the inbox")


## The home with CO TERAZ?'s rows: the suggestion and the missed calls press back their signals, and the
## phone keeps its height (the tiles go smaller).
func _co_teraz_view() -> void:
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1170)
	root.add_child(hub)
	var got: Array = []
	hub.next_pressed.connect(func(k: String, id: String) -> void: got.append("next:%s:%s" % [k, id]))
	hub.missed_pressed.connect(func(t: String, chapter: String) -> void: got.append("missed:%s:%s" % [t, chapter]))
	var m := Rules.model({"can_ride": true, "busy": false, "garage_buy": ["Nitro", "Nitro"],
			"missed": [{"tag": "rave", "story": "rave", "who": "Mati"}]})
	hub.open(m)
	await process_frame
	_buttons(hub, 5 + 1 + 2, "CO TERAZ? home")  # five apps, the close bar, the suggestion (PROWADŹ; ZADANIA is its tile), one missed call
	(hub.find_child("next", true, false) as Button).pressed.emit()
	(hub.find_child("missed_rave", true, false) as Button).pressed.emit()
	_expect(got == ["next:garage:garage", "missed:rave:rave"], "CO TERAZ? presses came back as %s" % [got])
	# The whole handset (body and bezel) inside the frame `_place` gives it: the big phone, and the
	# shortest safe area we ship to (iPhone 12/13 mini landscape: 339 pt; Codex review of PR 5).
	for h_pt: float in [390.0, 339.0]:
		hub.close()
		hub.safe = Rect2(0, 0, 2532, h_pt * hub.pt)
		hub.open(m)
		await process_frame
		var frame: Control = hub.get("_frame")
		var need := frame.get_combined_minimum_size().y
		_expect(need <= frame.size.y + 1.0 and frame.size.y <= h_pt * hub.pt,
				"CO TERAZ?'s rows fit the handset in a %.0f pt safe area (%.0f over %.0f)" % [h_pt, need / hub.pt, frame.size.y / hub.pt])
	hub.close()
	hub.queue_free()
	await _tiles_fit()
	await _unread_gives_way()
	await _one_page()


## Every suggestion puts its real action verb on the button in both languages.
func _action_words() -> void:
	var pin := Lines.entry("stand", "kebab", Lines.Line.CAR, "Budka", "Stand", Vector2.ONE, Color.RED)
	var cases: Array = [
		[{"pin": pin}, "b_guide"],
		[{"pin": pin.merged({"order": true})}, "b_view_pickup"],
		[{"garage_buy": ["Nitro", "Nitro"]}, "b_guide"],
		[{"trip": pin.merged({"road": 120.0})}, "b_guide"],
	]
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1017)
	root.add_child(hub)
	var original := Lang.code
	for code: String in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for fixture: Array in cases:
			var model := Rules.model(fixture[0])
			_expect(model.next.verb == fixture[1], "suggestion verb for %s is %s" % [fixture[0], model.next.verb])
			hub.open(model)
			await process_frame
			var go := hub.find_child("next", true, false) as Button
			var label := go.get_node("verb") as Label
			var words := Rules.words(fixture[1])
			_expect(label.text == Lang.pick(words[0], words[1]) and go.get_global_rect().encloses(label.get_global_rect()),
					"%s: %s fits its hit target" % [code, label.text])
			hub.close()
	Lang.set_code(original)
	hub.queue_free()
	await process_frame


## Check actual rectangles and type at the two short landscape safe areas, with production copy.
func _small_iphones() -> void:
	var prior_lang := Lang.code
	var prior_scale := Access.text_scale
	var upgrade: Array = Rules.Garage.Upgrades.NITRO.name
	var stand := Lines.entry("stand", "kebab", Lines.Line.CAR, "Kebab przy rondzie Dmowskiego",
			"Kebab at Dmowski Roundabout", Vector2.ONE, Color.RED)
	stand.merge({"order": true, "far": ["Auto · 1234 m", "Car · 1234 m"]})
	var complete := {"id": "", "n": 7, "of": 7, "action": "complete"}
	var routes := [Rules.model({"story": complete, "garage_buy": upgrade}), Rules.model({"pin": stand})]
	var titles := [upgrade, [stand.pl, stand.en]]
	var quote := ["Tylko nie przez rondo. O tej porze stoi aż do Wisły.",
			"Anywhere but the roundabout. At this hour it's backed up to the river."]
	var ride := {"name": "Kebabulo", "away": 300.0, "road": 2100.0, "their": 4.8, "note": quote,
			"night": false, "rain": false}
	for safe_size: Vector2 in [Vector2(667, 339), Vector2(750, 369)]:
		var hub := PhoneHub.new()
		hub.pt = 3.0
		hub.safe = Rect2(Vector2.ZERO, safe_size * hub.pt)
		hub.theme = UiKit.theme(hub.pt)
		var viewport := SubViewport.new()
		viewport.size = Vector2i(hub.safe.size)
		root.add_child(viewport)
		viewport.add_child(hub)
		for code: String in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			for scale: float in [1.0, Access.LARGE_TEXT]:
				Access.text_scale = scale
				var at := "%dx%d %s %.2fx text" % [int(safe_size.x), int(safe_size.y), code, scale]
				for i in routes.size():
					hub.open(routes[i])
					await process_frame
					await process_frame
					_handset_bounds(hub, at + " route")
					_full_line(hub, "route_name", Lang.pick(titles[i][0], titles[i][1]), at)
					var detail: Array = routes[i].next.sub
					_full_line(hub, "route_detail", Lang.pick(detail[0], detail[1]), at)
				var surge := safe_size.y == 369.0
				ride["night"] = surge
				ride["rain"] = surge
				var copy := RideRules.offer_text(ride)
				hub.show_offer("luber", Rules.words("app_luber"), {"who": "kebabulo",
						"title": [copy[0], copy[2]], "body": [copy[1], copy[3]]}, Color.CYAN)
				await process_frame
				await process_frame
				_handset_bounds(hub, at + " offer")
				_full_line(hub, "offer_title", Lang.pick(copy[0], copy[2]).trim_prefix("ŁUBER · "), at)
				var title := hub.find_child("offer_title", true, false) as Label
				if surge and code == Lang.EN and scale > 1.0:
					_expect(title != null and title.get_visible_line_count() >= 2, at + ": surge fixture exercises a wrapped title")
				_expect(hub.find_child("take", true, false) != null and hub.find_child("close", true, false) != null,
						at + ": TAKE and the home bar stay available")
		viewport.queue_free()
		await process_frame
	Access.text_scale = prior_scale
	Lang.set_code(prior_lang)


func _handset_bounds(hub: PhoneHub, at: String) -> void:
	var frame := hub.find_child("Handset", true, false) as Control
	var outer := frame.get_child(0) as ScrollContainer
	var body := outer.get_child(0) as Control
	var note := body.find_child("offer_body", true, false)
	var density := hub.pt
	_expect(hub.safe.encloses(frame.get_global_rect()), at + ": handset exceeds the safe area")
	_expect(body.get_combined_minimum_size().y <= outer.size.y + 0.5, at + ": handset requires outer scrolling")
	for c: Control in body.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		var rect := c.get_global_transform() * Rect2(Vector2.ZERO, c.size)
		if note == null or not note.is_ancestor_of(c):
			_expect(outer.get_global_rect().grow(0.5).encloses(rect), "%s: %s is cut off" % [at, c.name])
		if c is Button:
			_expect(rect.size.x >= UiKit.HIT_MIN * density - 0.5 and rect.size.y >= UiKit.HIT_MIN * density - 0.5,
					"%s: %s has a target under 44 pt" % [at, c.name])
			if c.text != "":
				_expect(c.get_theme_font_size("font_size") >= UiKit.px(UiKit.T_META * Access.text_scale, density),
						"%s: %s has button text below the requested size" % [at, c.name])
		if c is Label:
			var words := 0
			for word: String in c.text.split(" ", false):
				words += int(word.to_upper() != word.to_lower())
			var tile := str(c.get_parent().get_parent().name).begins_with("app_") or str(c.get_parent().name).begins_with("app_")
			var floor_pt := UiKit.T_FINE if tile else UiKit.T_LABEL if c.uppercase and words in [1, 2, 3] else UiKit.T_META
			_expect(c.get_theme_font_size("font_size") >= UiKit.px(floor_pt * Access.text_scale, density),
					"%s: '%s' is below its text floor" % [at, c.text])


func _full_line(hub: Control, label_name: String, expected: String, at: String) -> void:
	var label := hub.find_child(label_name, true, false) as Label
	_expect(label != null and label.text == expected and label.get_line_count() > 0
			and label.get_visible_line_count() == label.get_line_count()
			and label.size.y >= label.get_combined_minimum_size().y
			and label.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING,
			"%s: '%s' is missing or cut" % [at, expected])


class KeyboardFeedback extends Feedback:
	var keyboard := 0.0

	func _keyboard_height() -> float:
		return keyboard


func _feedback_targets() -> void:
	var form := KeyboardFeedback.new()
	form.safe = Rect2(0, 0, 667, 339)
	form.theme = UiKit.theme(form.pt)
	root.add_child(form)
	form.open()
	var actions := form.find_children("*", "Button", true, false)
	_expect(actions.size() == 2, "COTAM has Send and Close")
	for room: float in [339.0, 132.0]:
		form.keyboard = 0.0 if room == 339.0 else root.get_visible_rect().size.y - room
		await process_frame
		await process_frame
		var exposed := Rect2(0, 0, 667, room)
		for target: Button in actions:
			var rect := target.get_global_transform() * Rect2(Vector2.ZERO, target.size)
			_expect(exposed.encloses(rect) and rect.size.x >= UiKit.HIT_MIN and rect.size.y >= UiKit.HIT_MIN,
					"COTAM %s is cut or under 44 pt with %.0f pt available" % [target.name, room])
		_expect(form._form_scroll.size.y >= UiKit.HIT_MIN and form._email.size.y >= UiKit.HIT_MIN,
				"COTAM can scroll the full-height reply field into view")
	for label: Label in [form._lead, form._note, form._status]:
		_expect(label.get_theme_font_size("font_size") >= UiKit.T_META, "COTAM reading text is under 14 pt")
	form.close()
	form.queue_free()
	await process_frame


## STORY fits narrow handsets in each language and owns its own action and miss.
func _story_ticket() -> void:
	var hub := PhoneHub.new()
	hub.safe = Rect2(0, 0, 254, 339)
	root.add_child(hub)
	var old_language := Lang.code
	var tapped: Array = []
	hub.next_pressed.connect(func(k: String, id: String) -> void: tapped.append([k, id]))
	var story := {"id": "tesla", "n": 2, "of": 7, "friend": ["Bartek", "Bartek"],
			"title": ["Stanęło TESŁO", "The dead TESŁO"], "text": Phone.StoryArc.hook("tesla", "sms"), "missed": true}
	var unrelated := {"tag": "rave", "story": "rave", "who": "Mati"}
	var mate := {"tag": "ev", "story": "tesla", "who": "Bartek"}
	var pin := Lines.entry("chosen", "places", Lines.Line.CAR, "Wybrany cel", "Chosen destination", Vector2.ONE, Color.RED)
	for language in [Lang.PL, Lang.EN]:
		Lang.set_code(language)
		var model := Rules.model({"story": story, "pin": pin, "missed": [unrelated, mate]})
		_expect(model.missed[0].tag == "rave", "one genuine story miss appears only in STORY")
		hub.open(model)
		await process_frame
		await process_frame
		var ticket := hub.find_child("story_ticket", true, false) as Control
		var route := hub.find_child("next_ticket", true, false) as Control
		_expect(ticket != null and route != null and ticket.get_index() < route.get_index(), "STORY renders before the v3 route ticket")
		if ticket == null:
			hub.close()
			continue
		var button := ticket.find_child("story_action", true, false) as Button
		_expect(button != null and button.size.y >= 44.0 and ticket.size.x <= hub.safe.size.x, "STORY action meets the touch floor at narrow width")
		var verb := Rules.words("story_call")
		_expect(button != null and button.text == Lang.pick(verb[0], verb[1]), "STORY uses the localized CALL verb")
		var found_sms := false
		for label: Label in ticket.find_children("*", "Label", true, false):
			if label.text == Lang.pick(story.text[0], story.text[1]):
				found_sms = label.autowrap_mode != TextServer.AUTOWRAP_OFF and label.get_theme_font_size("font_size") >= 14
		_expect(found_sms, "the full localized SMS wraps at 14 pt")
		if button != null:
			button.pressed.emit()
		var chapters := ticket.find_child("story_chapters", true, false) as Button
		_expect(chapters != null, "STORY links to the replay list")
		hub.show_skip_confirmation("tajny", true)
		await process_frame
		var commit := hub.find_child("skip_commit", true, false) as Button
		var back := hub.find_child("skip_back", true, false) as Button
		var confirmation := hub.find_child("skip_confirmation", true, false) as Control
		_expect(commit != null and back != null and commit.size.y >= 44.0 and back.size.y >= 44.0,
				"skip confirmation has two explicit safe-size actions")
		_expect(confirmation != null and confirmation.size.x <= hub.safe.size.x,
				"the opening skip ticket fits a narrow handset")
		hub.close()
	_expect(tapped == [["story", "tesla"], ["story", "tesla"]], "the same chapter receives CALL in both languages")
	var blocked := story.merged({"action": "blocked", "reason_key": "story_land"})
	hub.open(Rules.model({"story": blocked, "busy": true}))
	await process_frame
	_expect(hub.find_child("story_ticket", true, false) != null and hub.find_child("story_action", true, false) == null,
			"a busy chapter keeps the ticket without presenting a callable button")
	var rows := Phone.StoryArc.rows({"qskip_tajny": 1}, {})
	for row: Dictionary in rows:
		row["playable"] = row.skipped
	hub.show_chapters(rows)
	var replay := hub.find_child("replay_tajny", true, false) as Button
	var locked := hub.find_child("replay_tesla", true, false) as Button
	_expect(replay != null and not replay.disabled and locked != null and locked.disabled, "only cleared chapters can replay")
	if replay != null:
		replay.pressed.emit()
		_expect(tapped.back() == ["replay", "tajny"], "replay selects the tapped chapter")
	var finale := Rules.model({"story": {"id": "", "n": 7, "of": 7, "action": "complete", "earned": 6}})
	_expect("6/7" in str(finale.story.title[1]) and finale.story.title != Rules.words("story_complete"),
			"the skipped finale shows the earned count")
	hub.show_home(finale)
	var view_story := hub.find_child("story_chapters", true, false) as Button
	var view_words := Rules.words("story_look")
	_expect(view_story != null and view_story.text == Lang.pick(view_words[0], view_words[1]),
			"the finale keeps the localized VIEW STORY action")
	if view_story != null:
		view_story.pressed.emit()
		_expect(tapped.back() == ["chapters", ""], "VIEW STORY opens Chapters")
	hub.close()
	hub.queue_free()
	Lang.set_code(old_language)


## F 18 Dec (iPhone 16 Pro Max, landscape): CO TERAZ? with a story and a trip was cut off at the
## bottom and did not scroll. The home is one page: on the 16 Pro Max (419 pt) and the iPhone 11
## (393 pt) safe heights, in both languages, with the story SMS, a trip and a missed call, the whole
## content fits the handset (nothing to scroll) and every button is inside it, CALL and the trip's go
## button included.
func _one_page() -> void:
	var lang_was := Lang.code
	var story := {"id": "tajny", "n": 1, "of": 7, "friend": ["Kebabulo", "Kebabulo"], "face": "kebabulo",
			"title": ["Tajny klient", "The secret customer"], "text": Phone.StoryArc.hook("tajny", "sms")}
	var pin := Lines.entry("kebab", "jobs", Lines.Line.CAR, "Kebab · Aleja Jana Pawła II", "Kebab · Aleja Jana Pawła II", Vector2.ONE, Color.RED)
	# The tallest homes (Kebabulo plan E): the story with its own missed call, plus a pin and five other
	# missed calls; or work under way with a pin (one row: the work wins).
	var five := []
	for i in 5:
		five.append({"tag": "rave%d" % i, "story": "rave", "who": "Dyspozytor 112|Dispatch 112"})
	var story_missed := story.duplicate()
	story_missed["missed"] = true
	var models := [Rules.model({"story": story, "pin": pin}),
			Rules.model({"story": story_missed, "pin": pin, "missed": five}),
			Rules.model({"story": story, "pin": pin, "active": ["Dowieź kebab", "Deliver the kebab"], "busy": true})]
	# Review E1: the skip-eligible and the blocked chapter in the same crowd.
	var skip := story_missed.duplicate()
	skip["skip_attempt"] = 2
	var blocked := story_missed.duplicate()
	blocked["action"] = "blocked"
	blocked["reason_key"] = "chapter_blocked"
	models.append(Rules.model({"story": skip, "pin": pin, "missed": five}))
	models.append(Rules.model({"story": blocked, "pin": pin, "missed": five}))
	_expect(models[2]["next"].is_empty(), "work under way and a suggestion both on the home (one row under STORY)")
	_expect(models[1]["missed"].size() == 1, "missed calls are one callback row, not a list")
	for code in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for px: float in [3.0, 2.0]:
			for safe_size: Vector2 in [Vector2(844, 419), Vector2(844, 393), Vector2(844, 390),
					Vector2(750, 369), Vector2(667, 339)]:
				for mi in models.size():
					var hub := PhoneHub.new()
					hub.pt = px
					hub.safe = Rect2(Vector2.ZERO, safe_size * px)
					root.add_child(hub)
					hub.open(models[mi])
					await process_frame
					await process_frame
					var at := "%s %.0fx %dx%d pt model %d" % [code, px, int(safe_size.x), int(safe_size.y), mi]
					var frame := hub.find_child("Handset", true, false) as Control
					var scroll := frame.get_child(0) as ScrollContainer
					var content := scroll.get_child(0) as Control
					if safe_size.y in [339.0, 369.0]:
						_handset_bounds(hub, at)
					_expect(content.get_combined_minimum_size().y <= scroll.size.y + 0.5,
							"%s: the phone needs a scroll (%.0f px of content in %.0f px)" % [at, content.get_combined_minimum_size().y, scroll.size.y])
					# The give-way steps are taken only for want of room (F 18 Dec renders: measured before
					# layout, the SMS read 3 lines where 2 fit and the bar went with 100+ px still free).
					var free := scroll.size.y - content.get_combined_minimum_size().y
					var sms := hub.find_child("story_sms", true, false) as Label
					_expect(hub.find_child("close", true, false) != null or free < UiKit.TOUCH * px,
							"%s: the home bar gave way with %.0f px free" % [at, free])
					_expect(sms == null or sms.max_lines_visible > 2 or free < sms.get_line_height() + 1.0,
							"%s: the SMS lost a line with %.0f px free" % [at, free])
					var tile := hub.find_child("app_*", true, false) as Control
					_expect(tile == null or tile.size.y >= PhoneHub.TILE_H_ROWS * px - 0.5 or free < 8.0 * px,
							"%s: the tiles got lower with %.0f px free" % [at, free])
					var mark := hub.find_child("story_missed", true, false) as Label
					_expect(mi not in [1, 3, 4] or (mark != null and mark.size.x >= mark.get_theme_font("font").get_string_size(mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, mark.get_theme_font_size("font_size")).x - 1.0),
							"%s: the chapter's missed-call mark is missing or cut" % at)
					var must: Array[String] = ["story_chapters", "active_route" if mi == 2 else "next"]
					var dropped_route := mi != 2 and hub.find_child("next", true, false) == null
					if dropped_route:
						must.erase("next")
					if mi != 4:
						must.append("story_action")
					if mi == 3:
						must.append("story_skip")
					if mi in [1, 3, 4]:
						must.append("missed_rave4")
						var chip := hub.find_child("missed_rave4", true, false) as Button
						var compact := chip != null and chip.get_parent().name == &"status"
						if safe_size.y == 339.0 and mi == 3:
							_expect(compact, at + ": the skip-eligible crowded home exercises the callback chip")
						if compact:
							_check_missed_chip(hub, chip, at)
					for name_: String in must:
						var b := hub.find_child(name_, true, false) as Control
						_expect(b != null and scroll.get_global_rect().grow(0.5).encloses(b.get_global_rect()), "%s: %s is cut off" % [at, name_])
						_expect(b == null or b.size.y >= 44.0 * px - 0.5, "%s: %s is under 44 pt" % [at, name_])
					if dropped_route:
						# Measure the ticket at this width, including any wrapped place name.
						hub.show_home(Rules.model({"pin": pin}))
						await process_frame
						await process_frame
						var route := hub.find_child("next_ticket", true, false) as Control
						_expect(route != null and free < route.size.y + 5.0 * px, "%s: the route gave way with %.0f px free" % [at, free])
					hub.close()
					hub.queue_free()
					await process_frame
	Lang.set_code(lang_was)


## Unread messages never push the next suggestion out of the phone: a home that shows it with nothing
## unread shows it with three unread as well, and the way to the list stays (F 2026-12-22).
func _unread_gives_way() -> void:
	var lang_was := Lang.code
	var story := {"id": "tesla", "n": 2, "of": 7, "friend": ["Bartek", "Bartek"],
			"title": ["Stanęło TESŁO", "The dead TESŁO"], "text": Phone.StoryArc.hook("tesla", "sms"), "missed": false}
	var pin := Lines.entry("chosen", "places", Lines.Line.CAR, "Wybrany cel", "Chosen destination", Vector2.ONE, Color.RED)
	var folded := 0
	for code in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for h_pt: float in [339.0, 354.0, 375.0, 390.0, 430.0]:
			var seen := {}
			for unread: int in [0, 3]:
				var hub := PhoneHub.new()
				hub.pt = 2.0
				hub.safe = Rect2(0, 0, 667.0 * 2.0, h_pt * 2.0)
				hub.unread = func() -> int: return unread
				root.add_child(hub)
				hub.open(Rules.model({"story": story, "pin": pin}))
				await process_frame
				await process_frame
				seen[unread] = hub.find_child("next_ticket", true, false) != null
				var b := hub.find_child("unread", true, false) as Button
				if unread > 0:
					var at := "%s, %d pt tall, 3 unread" % [code, int(h_pt)]
					_expect(b != null and b.size.y >= 44.0 * hub.pt - 0.5, at + ": no way to the messages, or under 44 pt")
					if b != null and b.get_parent().name == &"status":
						folded += 1
						var words := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
						_expect(words <= b.size.x, at + ": the folded row's words are cut off")
				hub.free()
			_expect(seen[3] or not seen[0], "%s, %d pt tall: unread messages pushed the next suggestion out" % [code, int(h_pt)])
	_expect(folded > 0, "no home was tight enough to fold the unread row")
	Lang.set_code(lang_was)


func _check_missed_chip(hub: PhoneHub, chip: Button, at: String) -> void:
	var caller := chip.find_child("missed_caller", true, false) as Label
	var count := chip.find_child("missed_count", true, false) as Label
	_expect(caller != null and caller.text == Lang.pick("Dyspozytor 112", "Dispatch 112")
			and caller.size.x > 30.0 * hub.pt, at + ": compact callback lost the caller")
	_expect(count != null and count.text == "(+4)" and chip.get_global_rect().encloses(count.get_global_rect()),
			at + ": compact callback lost the additional-call count")
	var calls: Array = []
	hub.missed_pressed.connect(func(tag: String, chapter: String) -> void: calls.append([tag, chapter]))
	chip.pressed.emit()
	_expect(calls == [["rave4", "rave"]], at + ": compact callback selects the wrong entry")


## PT-94 (Autopilot 14 Dec, 1266x585): at 1.5 and 3 px a point, 390 and 339 pt tall, in both
## languages, every app tile's name fits its tile and its icon stays inside it; a greyed tile (ŁUBER
## with no drivers, GŁODNO busy) still answers a tap with why ("Brak kierowców" / "Nie teraz").
func _tiles_fit() -> void:
	var lang_was := Lang.code
	var m := Rules.model({"can_ride": false, "busy": true, "flying": true, "garage_buy": ["Nitro", "Nitro"],
			"missed": [{"tag": "rave", "who": "Mati"}]})
	for code in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for px: float in [1.5, 3.0]:
			for h_pt: float in [390.0, 339.0]:
				var hub := PhoneHub.new()
				hub.pt = px
				hub.safe = Rect2(0, 0, 844.0 * px, h_pt * px)
				root.add_child(hub)
				hub.open(m)
				await process_frame
				await process_frame
				var at := "%s %.1fx %.0f pt" % [code, px, h_pt]
				for t: Button in hub.find_children("app_*", "Button", true, false):
					var tr := t.get_global_rect()
					for l: Label in t.find_children("*", "Label", true, false):
						if not l.is_visible_in_tree():
							continue
						var tx := l.text.to_upper() if l.uppercase else l.text
						var w := l.get_theme_font("font").get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
						_expect(w <= tr.size.x - 4.0 * px + 0.5, "%s: %s's name '%s' is %.0f px in a %.0f px tile" % [at, t.name, tx, w, tr.size.x])
					var holder := t.find_children("*", "CenterContainer", true, false)
					if not holder.is_empty():
						var icon := (holder[0] as Control).get_child(0) as Control
						_expect(tr.grow(-1.0 * px).encloses(icon.get_global_rect()), "%s: %s's icon sticks out of its tile" % [at, t.name])
				var lt := hub.find_child("app_luber", true, false) as Button
				_expect(lt != null and not lt.disabled, "%s: the greyed ŁUBER tile takes no tap, so it can't say why" % at)
				if lt != null:
					var got: Array = []
					hub.app_pressed.connect(func(k: String) -> void: got.append(k))
					lt.pressed.emit()
					await process_frame
					var why := hub.find_child("why", true, false) as Label
					_expect(got.is_empty(), "%s: a greyed ŁUBER opened the app" % at)
					_expect(why != null and why.is_visible_in_tree() and why.text == Lang.pick(str(Rules.words("no_ride")[0]), str(Rules.words("no_ride")[1])),
							"%s: a tap on the greyed ŁUBER did not say why" % at)
				hub.close()
				hub.queue_free()
				await process_frame
	Lang.set_code(lang_was)


## The card: its screens, buttons, sizes and presses.
## The old ride-calling way (the top row's ŁUBER button, a tap, "Szukam kursu…", a card) must not
## come back beside the phone's ŁUBER app: the sources are read, nothing is run.
func _one_ride_door() -> void:
	var pill_ride := RegEx.create_from_string("show_pill\\([^\\n]*\"ride\"\\s*\\)")
	var dir := DirAccess.open("res://scripts")
	_expect(dir != null, "res://scripts can't be read")
	if dir == null:
		return
	for f: String in dir.get_files():
		if not f.ends_with(".gd"):
			continue
		var src := FileAccess.get_file_as_string("res://scripts/" + f)
		_expect(pill_ride.search(src) == null, "%s puts up a ŁUBER context button (owner \"ride\"): a ride is asked for in the phone" % f)
		_expect(not src.contains("Szukam kursu"), "%s has the old \"Szukam kursu…\" wait" % f)
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var rank_line := ""
	for l: String in hud_src.split("\n"):
		if l.begins_with("const PILL_RANK"):
			rank_line = l
	_expect(rank_line != "" and not rank_line.contains("\"ride\":"), "hud.gd PILL_RANK ranks an idle \"ride\" button: %s" % rank_line)
	var rides_src := FileAccess.get_file_as_string("res://scripts/rides.gd")
	_expect(RegEx.create_from_string("(?m)^func request\\(").search(rides_src) == null, "rides.gd has request() again (the old button's way)")
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(main_src.contains("phone.open_app(\"luber\")") and not main_src.contains("rides.request("),
			"ZADANIA's \"ask for a ride\" does not open the phone's ŁUBER app")
	var phone_src := FileAccess.get_file_as_string("res://scripts/phone.gd")
	_expect(phone_src.contains("func open_app(key: String)"), "phone.gd has no open_app")


func _view(m: Dictionary) -> void:
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1170)
	root.add_child(hub)
	hub.app_pressed.connect(func(k: String) -> void: _got.append("app:" + k))
	hub.home_pressed.connect(func() -> void: _got.append("home"))
	hub.searched.connect(func(k: String) -> void: _got.append("searched:" + k))
	hub.offer_taken.connect(func(k: String) -> void: _got.append("take:" + k))
	hub.offer_skipped.connect(func(k: String) -> void: _got.append("skip:" + k))
	hub.open(m)
	_expect(hub.is_open() and hub.app() == "", "opens on the home")
	_buttons(hub, 5 + 1, "home")  # five apps and the close cross
	(hub.find_child("app_glodno", true, false) as Button).pressed.emit()
	(hub.find_child("app_quests", true, false) as Button).pressed.emit()
	_expect(_got == ["app:glodno", "app:quests"], "presses came back as %s" % [_got])
	# The search screen ends by itself (SEARCH_S of real time), once.
	_got.clear()
	hub.show_search("luber", Rules.words("app_luber"), Color.CYAN)
	_expect(hub.app() == "luber" and hub.find_child("searching", true, false) != null, "the search screen")
	_buttons(hub, 2, "search")  # back and close
	await create_timer(Rules.SEARCH_S + 0.4).timeout
	_expect(_got == ["searched:luber"], "the search ended once: %s" % [_got])
	# A new screen while a search runs: the old search stays silent.
	_got.clear()
	hub.show_search("glodno", Rules.words("app_glodno"), Color.ORANGE)
	hub.show_none("glodno", Rules.words("app_glodno"), Color.ORANGE)
	await create_timer(Rules.SEARCH_S + 0.4).timeout
	_expect(_got.is_empty() and hub.find_child("none", true, false) != null, "a stale search does not answer: %s" % [_got])
	# An offer.
	hub.show_offer("luber", Rules.words("app_luber"), {"who": "Ivan", "title": ["ŁUBER · NOWY KURS", "ŁUBER · New ride"],
			"body": [" Ivan ★ 4,8 · 300 m · 2,1 km", "Ivan ★ 4.8 · 300 m · 2.1 km"]}, Color.CYAN)
	_buttons(hub, 4, "offer")  # back, close, SKIP, TAKE
	(hub.find_child("skip", true, false) as Button).pressed.emit()
	(hub.find_child("take", true, false) as Button).pressed.emit()
	(hub.find_child("back", true, false) as Button).pressed.emit()
	_expect(_got == ["skip:luber", "take:luber", "home"], "offer presses came back as %s" % [_got])
	var closed := [false]
	hub.closed.connect(func() -> void: closed[0] = true)
	hub.close()
	_expect(closed[0] and not hub.is_open(), "closes")
	hub.free()


func _buttons(hub: Control, n: int, what: String) -> void:
	var buttons := hub.find_children("*", "Button", true, false)
	_expect(buttons.size() == n, "%s: %d buttons, got %d" % [what, n, buttons.size()])
	for b: Node in buttons:
		_expect((b as Button).custom_minimum_size.y >= 44.0 * 3.0, "%s: %s under 44 pt" % [what, b.name])


## A made-up script from source (the stubs below stand in for main.gd, hud.gd and rides.gd).
func _stub(base: String, body: String) -> Object:
	var g := GDScript.new()
	g.source_code = "extends %s\n%s" % [base, body]
	g.reload()
	return g.new()


## A ride search can come up empty and keep the pin. The player gate holds the tile, search and TAKE.
func _ride_preview() -> void:
	var game := Main.new()
	var rig := Node.new()
	root.add_child(rig)
	var hud := Hud.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	game.car = preload("res://scripts/car.gd").new()
	var rides := NearbyRideSearch.new()
	game.rides = rides
	rides.car = game.car
	rides.hud = hud
	game.hud = hud
	game.wallet = preload("res://scripts/wallet.gd").new()
	game.wallet.persistent = false
	rides.wallet = game.wallet
	game.police = Main.Police.new()
	game._wire_activity_start_gates()
	game.activities.add(rides, func() -> bool: return true)
	game._started = true
	game._pause = PauseReasons.new(self)
	for node: Node in [hud, game.car, game.wallet]:
		rig.add_child(node)
	game.phone = Phone.new(game)
	game.phone.wire(hud)
	var pin := Lines.entry("garage", "garage", Lines.Line.CAR, "Warsztat", "Garage", Vector2(200.0, 0.0), Color.WHITE)
	game.quest_pin = pin
	var rows := game._quest_entries().filter(func(e: Dictionary) -> bool: return e.get("action") == "ride")
	_expect(not rows.is_empty(), "the available ride search is listed in QUESTS")
	if not rows.is_empty():
		game._on_quest_picked(rows[0])
		await process_frame
		_expect(hud.phone_open() and hud.phone_hub.app() == "luber", "QUESTS opens the phone's ŁUBER search")
		if hud.phone_open() and hud.phone_hub.app() == "luber":
			await hud.phone_hub.searched
			hud.phone_hub.close()
		_expect(game.quest_pin == pin and game.wallet.intro.has("track_garage"), "an empty ride preview and closing the phone keep the saved pin")
	var hub := hud.phone_hub as PhoneHub
	hub.close()
	rides.fare_available = true
	game.police.phase = Main.Police.Phase.CHASE
	game.phone.open()
	var tile := hub.find_child("app_luber", true, false) as Button
	_expect(tile != null, "chase: ŁUBER is still on the home screen")
	if tile != null:
		tile.pressed.emit()
		_expect(hub.find_child("why", true, false) != null and hub.find_child("searching", true, false) == null,
				"chase: ŁUBER's home tile explains why it cannot search")
	_expect(rides.peek().is_empty() and rides.peeked.is_empty(), "chase: peek returns no fare")
	hub.close()
	game.police.phase = Main.Police.Phase.CALM
	game.phone.open_app("luber")
	_expect(hub.app() == "luber", "chase setup: the tile opens a search on clear roads")
	game.police.phase = Main.Police.Phase.CHASE
	game.phone._searched("luber")
	_expect(hub.find_child("none", true, false) != null and hub.find_child("take", true, false) == null,
			"chase: a search that finishes during a chase shows no fare")
	hub.close()
	game.police.phase = Main.Police.Phase.CALM
	game.phone.open_app("luber")
	game.phone._searched("luber")
	var take := hub.find_child("take", true, false) as Button
	_expect(take != null and not rides.peeked.is_empty(), "chase setup: the nearby fare is offered on clear roads")
	game.police.phase = Main.Police.Phase.CHASE
	if take != null:
		take.pressed.emit()
		_expect(rides.idle() and game.quest_pin == pin, "chase: TAKE rechecks the gate and leaves the fare untaken")
	hub.close()
	rides.free()
	game.police.free()
	game.free()
	rig.free()


## A reachable fare for the real preview and acceptance paths, without the city graph.
class NearbyRideSearch extends "res://scripts/rides.gd":
	var fare_available := false

	func _nearby(_preview: bool) -> Dictionary:
		if not fare_available:
			return {}
		_offers += 1
		return {"n": _base + _offers, "name": "Ivan", "away": 300.0, "road": 2100.0,
				"their": 4.8, "note": [], "night": false, "rain": false}

	func _car_lane(_ground := false) -> Array:
		return [0, 0.0, 0.0]

	func _reachable(_fare: Dictionary, _hit: Array) -> bool:
		return true


## TAKE on a ŁUBER offer starts that ride, and TAKE on a GŁODNO offer pins that place, even though
## the phone closes first (its `closed` clears what was on offer). The old order gave "busy" both times.
func _take_after_close() -> void:
	var main := _stub("Node", "var rides: Object\nvar _pause: RefCounted\nvar flying := false\nvar stories = null\nvar quest_pin := {}\nfunc _teleport_refusal() -> Array:\n\treturn []") as Node
	var rides := _stub("RefCounted", "var peeked := {}\nvar taken := {}\nfunc peek() -> Dictionary:\n\treturn {\"who\": \"Ivan\", \"title\": [\"T\", \"T\"], \"body\": [\"B\", \"B\"]}\nfunc take_peeked(offer: Dictionary = {}) -> bool:\n\tvar r := offer if not offer.is_empty() else peeked\n\tif r.is_empty():\n\t\treturn false\n\ttaken = r\n\tpeeked = {}\n\treturn true")
	var hud := _stub("CanvasLayer", "var phone_hub: Control\nvar toasts := []\nfunc toast(a, b) -> void:\n\ttoasts.append(a)\nfunc call_showing() -> bool:\n\treturn false") as CanvasLayer
	main.set("rides", rides)
	main.set("_pause", PauseReasons.new(self))
	root.add_child(main)
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1170)
	root.add_child(hub)
	hud.set("phone_hub", hub)
	var phone := Phone.new(main)
	phone.hud = hud
	hub.closed.connect(phone._closed)
	# The stub's take_peeked must match the real one's: an `offer` argument (the audit, #1324).
	var args: Array = []
	for meth: Dictionary in (load("res://scripts/rides.gd") as GDScript).get_script_method_list():
		if str(meth["name"]) == "take_peeked":
			args = (meth["args"] as Array).map(func(a: Dictionary) -> String: return str(a["name"]))
	_expect(args == ["offer"], "rides.gd take_peeked takes the offer the phone read (args %s)" % [args])
	# ŁUBER: the passenger looked at is the one who gets in.
	hub.open(Rules.model({"can_ride": true, "busy": false, "jobs_done": 0}))
	rides.set("peeked", {"n": 7, "name": "Ivan"})
	main.set("quest_pin", {"id": "garage"})
	phone._searched("luber")
	rides.set("peeked", {"n": 8, "name": "Other"})
	phone._taken("luber")
	_expect(int(rides.get("taken").get("n", -1)) == 7, "ŁUBER TAKE started no ride (the offer was wiped by the close)")
	_expect((main.get("quest_pin") as Dictionary).is_empty(), "a taken ŁUBER ride keeps the old pin (S3-54: only a preview keeps it)")
	_expect((hud.get("toasts") as Array).is_empty(), "ŁUBER TAKE said busy: %s" % [hud.get("toasts")])
	_expect(not hub.is_open() and (rides.get("peeked") as Dictionary).is_empty(), "the phone closes and nothing stays peeked")
	# Nothing on offer still says busy.
	hub.open(Rules.model({"can_ride": true, "busy": false, "jobs_done": 0}))
	phone._taken("luber")
	_expect((hud.get("toasts") as Array).size() == 1, "TAKE with nothing on offer did not say busy")
	hub.queue_free()
	main.queue_free()
	hud.free()  # never in the tree: freed here, or its canvas leaks at exit (verify fails on the warning)
	await process_frame


## Open the real phone row without a city or a second search.
class PickupPhone extends Phone:
	var opened := false
	func _open_quests(_id: String, pickup := false) -> bool:
		opened = pickup
		return true


## GŁODNO looks from the vehicle in use, dismisses a declined offer and works after NASTĘPNE.
func _food_search() -> void:
	var main := Main.new()
	var rig := Node3D.new()
	root.add_child(rig)
	main.car = CharacterBody3D.new()
	main.heli = Node3D.new()
	rig.add_child(main.car)
	rig.add_child(main.heli)
	main.heli.position = Vector3(420, 40, 0)
	var jobs := Jobs.new()
	jobs.car = main.car
	var edge := {"a": 0, "b": 1, "p": [0, 0, 600, 0], "s0": 0, "s1": 600, "n": 1, "o": 1.75,
			"lw": 3.5, "v": 13.9, "k": "residential"}
	var island := edge.merged({"a": 2, "b": 3, "p": [0, 10, 600, 10]}, true)
	jobs.graph = Jobs.LaneGraph.new({"nodes": [0, 0, 600, 0, 0, 10, 600, 10], "scc": [1, 1, 1, 1],
			"edges": [edge, island], "ctrl": []}, null)
	jobs._route = RouteLine.new(jobs.graph)
	jobs._stands.assign([
		{"open": true, "cool": true, "ring": Vector3.ZERO, "name": "Declined"},
		{"open": true, "cool": false, "ring": Vector3(40, 0, 0), "name": "Car", "edge": 0, "s": 40.0},
		{"open": true, "cool": false, "ring": Vector3(500, 0, 0), "name": "Heli", "edge": 0, "s": 500.0},
		{"open": false, "ring": Vector3(421, 0, 0), "name": "Closed"},
		{"open": true, "cool": false, "ring": Vector3(10, 0, 10), "name": "Island", "edge": 1, "s": 10.0},
	])
	main.jobs = jobs
	main._pause = PauseReasons.new(self)
	var hud := _stub("CanvasLayer", "var phone_hub: Control\nvar toasts := []\nfunc toast(a, b) -> void:\n\ttoasts.append(a)\nfunc call_showing() -> bool:\n\treturn false") as CanvasLayer
	var hub := PhoneHub.new()
	rig.add_child(hub)
	hud.set("phone_hub", hub)
	var phone := PickupPhone.new(main)
	phone.hud = hud
	hub.next_pressed.connect(phone._next)
	hub.app_pressed.connect(phone._app)
	hub.searched.connect(phone._searched)
	hub.offer_skipped.connect(phone._skipped)
	hub.offer_taken.connect(phone._taken)
	hub.closed.connect(phone._closed)
	main.flying = true
	hub.open(Rules.model(phone.facts()))
	(hub.find_child("app_glodno", true, false) as Button).pressed.emit()
	await hub.searched
	var offer := phone._food
	var heli_at := Vector2(420, 0)
	var heli_stand := Vector2(500, 0)
	_expect(offer.get("entry", {}).get("at") == heli_stand, "GŁODNO in flight offers the stand nearest the helicopter")
	_expect(not offer.is_empty() and str(offer["body"][0]).contains(Lines.far_text(heli_at, heli_stand, true))
			and str(offer["body"][1]).contains(Lines.far_text(heli_at, heli_stand, false)),
			"GŁODNO shows the helicopter's distance in both languages: %s" % [offer.get("body", [])])
	(hub.find_child("skip", true, false) as Button).pressed.emit()
	_expect(hub.is_open() and hub.app() == "" and phone._food.is_empty(), "GŁODNO NIE TERAZ dismisses the offer to phone home")
	main.flying = false
	jobs.next_stand = 1
	var garage := preload("res://scripts/garage.gd").new()
	garage.at = Vector3(200.0, 0.0, 0.0)
	main.garage = garage
	var rows := main._quest_entries()
	var jobs_rows := QuestBook._jobs(rows, Vector2.ZERO, "", {})
	_expect(main._quest_now().is_empty() and jobs_rows.any(func(e: Dictionary) -> bool: return e["id"] == "job_kebab" and e["at"] == Vector2(40.0, 0.0)),
			"NASTĘPNE's stand appears as the kebab job in QUESTS")
	_expect(jobs_rows.any(func(e: Dictionary) -> bool: return e["id"] == "job_garage"),
			"the garage remains in QUESTS while NASTĘPNE points to a stand")
	jobs.next_stand = 3
	rows = main._quest_entries()
	_expect(not rows.is_empty() and rows[0]["action"] == Lines.NOW and rows[0]["at"] == Vector2(421.0, 0.0),
			"QUESTS keeps the NOW row when NASTĘPNE's stand closes")
	# The phone gives NASTĘPNE priority. Pick the garage explicitly from QUESTS instead.
	jobs.next_stand = 1
	main._on_quest_picked(garage.quest_entry())
	_expect(main.quest_pin.get("id") == "garage" and not jobs.pointing(), "the garage pin replaces the next-stand pointer")
	main.quest_pin = {}
	jobs.next_stand = 1
	hub.open(Rules.model(phone.facts()))
	(hub.find_child("app_glodno", true, false) as Button).pressed.emit()
	await hub.searched
	offer = phone._food
	_expect(offer.get("entry", {}).get("at") == Vector2(40, 0), "GŁODNO finds the nearest open stand after NASTĘPNE")
	var take := hub.find_child("take", true, false) as Button
	if take != null:
		take.pressed.emit()
	_expect(main.quest_pin.get("at") == Vector2(40, 0) and not jobs.pointing(), "taking a GŁODNO offer replaces the NASTĘPNE route")
	_expect(main.tracking.order_on(main.quest_pin) and hud.toasts.is_empty(), "an app order holds offers after close")
	main.tracking._order_ms = maxi(0, main.tracking._order_ms - 1000)
	var since := main.tracking._order_ms
	main.car.position.x = 495
	var pickup := Rules.model(phone.facts())
	var reserved := jobs.stand_entry(1)
	_expect(pickup.next.kind == "pickup" and pickup.next.id == reserved.id
			and pickup.next.title == [reserved.pl, reserved.en] and not pickup.apps[1].enabled,
			"pickup row keeps the selected stand, no second search")
	hub.open(pickup)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(phone.opened and main.tracking._order_ms == since and main.quest_pin.at == Vector2(40, 0),
			"pickup opens NOW without renewing or changing the order")
	main.car.position.x = 0
	main.quest_pin = {}
	hub.open(Rules.model(phone.facts()))
	var shown := phone._suggestion.trip as Dictionary
	_expect(shown.at == Vector2(40, 0) and shown.road == 40, "home skips a closer disconnected lane")
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.id == shown.id and main.quest_pin.at == shown.at and not main.tracking.order_on(main.quest_pin),
			"a home tap tracks the displayed stand without taking an order")
	main.quest_pin = {}
	hub.open(Rules.model(phone.facts()))
	var stale := Rules.words("stale")[0] as String
	hub.closed.connect(func() -> void: jobs._stands[1].open = false, CONNECT_ONE_SHOT)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale], "stale home pickup rejected without a substitute")
	hub.open(Rules.model(phone.facts()))
	phone._searched("glodno")
	hub.closed.connect(func() -> void:
		jobs._stands[2].cool = true
		jobs._stands[1].open = true, CONNECT_ONE_SHOT)
	(hub.find_child("take", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale, stale], "app revalidates the exact stand after close")
	jobs._stands[1].open = false
	_expect(Rules.model(phone.facts()).next.is_empty(), "disconnected lane alone gives no home offer")
	jobs._stands[1].open = true
	hub.open(Rules.model(phone.facts()))
	hub.closed.connect(func() -> void: jobs.rescue_busy = func() -> bool: return true, CONNECT_ONE_SHOT)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale, stale, stale] and Rules.model(phone.facts()).next.is_empty(),
			"a rescue taking the slot blocks both a cached pickup and a new one")
	hub.close()
	garage.free()
	jobs.free()
	main.free()
	rig.free()
	hud.free()


## Real chapter selection with controllable start gates.
class TestStories extends "res://scripts/story_quests.gd":
	var ok := true
	var played: Array[String] = []
	func callback(id: String, _source := "phone") -> bool:
		played.append(id)
		return true


## Bartek can ring without a charger and a road graph in the phone fixture.
class TestTow extends Main.EvTow:
	func story_ready() -> bool:
		return true


func _co_teraz_facts() -> void:
	var main := _stub("Node", "var wallet: Object\nvar stories: Object\nvar first10: Object\nvar garage: Object\nvar activities = null\nvar rides = null\nvar flying := false\nvar quest_pin := {}\nfunc _teleport_refusal() -> Array:\n\treturn []\nfunc _quest_entries() -> Array:\n\treturn [{\"id\": \"next_stand\"}]") as Node
	var wallet := Main.Wallet.new()
	wallet.persistent = false
	main.set("wallet", wallet)
	var stories := TestStories.new()
	stories.wallet = wallet
	stories.start_block = func() -> String: return "" if stories.ok else "busy"
	var opening: Node = load("res://scripts/tajny_klient.gd").new()
	opening.active = true
	stories.bind_opening(opening.call_now)
	stories.add({"id": "tesla", "call": func() -> bool: return true})
	main.set("stories", stories)
	main.set("first10", _stub("RefCounted", "var wait := false\nfunc friends_wait() -> bool:\n\treturn wait"))
	main.set("garage", _stub("RefCounted", "func recommendation() -> Array:\n\treturn [\"Nitro\", \"Nitro\"]\nfunc quest_entry() -> Dictionary:\n\treturn {\"id\": \"garage\"}"))
	var hud := _stub("CanvasLayer", "var phone_hub: Control\nvar toasts := []\nfunc toast(a, b) -> void:\n\ttoasts.append(a)\nfunc call_showing() -> bool:\n\treturn false") as CanvasLayer
	root.add_child(main)
	var hub := PhoneHub.new()
	root.add_child(hub)
	hud.set("phone_hub", hub)
	var phone := Phone.new(main)
	phone.hud = hud
	var w: Object = main.get("wallet")
	_expect(not phone._story_next(w).is_empty(), "CO TERAZ?: a playable next chapter is suggested")
	main.get("stories").set("ok", false)
	_expect(phone._story_next(w).action == "blocked", "CO TERAZ?: a blocked chapter stays visible")
	main.get("stories").set("ok", true)
	main.get("first10").set("wait", true)
	_expect(phone._story_next(w).action == "blocked", "guide holds the start")
	main.get("first10").set("wait", false)
	opening.active = true
	wallet.intro = {"tajny_no": 2, "tajny_owed": 1}
	_expect(phone._story_next(wallet).id == "tajny", "no helicopter yet: do not promise Bartek")
	wallet.jobs["race"] = 1
	var next: Dictionary = Rules.model(phone.facts())["story"]
	_expect(next.get("id") == "tajny", "two refusals and a win leave Kebabulo in CO TERAZ")
	wallet.intro["tajny"] = 3
	var model := Rules.model(phone.facts())
	_expect(model.story.get("id") == "tesla" and model.story.get("action") == "call" and model.next.is_empty(),
			"Bartek appears as a callable STORY chapter and leaves the optional route row empty")
	wallet.mark_story_invitation("tesla", false)
	model = Rules.model(phone.facts())
	_expect(model.story.get("text") == Phone.StoryArc.hook("tesla", "sms") and model.story.get("action") == "callback"
			and not model.story.get("missed", true), "the exposed Bartek row keeps the callable SMS without a missed indicator")
	wallet.intro.erase("tajny")
	var toasts_before: int = hud.toasts.size()
	phone._next("story", "tesla")
	_expect(stories.played.is_empty() and hud.toasts.size() == toasts_before + 1, "a displayed Bartek tap rechecks the live chapter and reports the change")
	wallet.intro["tajny"] = 3
	phone.facts()
	main.get("stories").set("ok", false)
	toasts_before = hud.toasts.size()
	phone._next("story", "tesla")
	_expect(stories.played.is_empty() and hud.toasts.size() == toasts_before + 1, "a blocked tap rechecks the slot and reports the change")
	main.get("stories").set("ok", true)
	var before_view: int = hud.toasts.size()
	phone._suggestion["story"]["action"] = "blocked"
	phone._next("story", "tesla")
	_expect(stories.played.is_empty() and hud.toasts.size() == before_view + 1,
			"a stale blocked action cannot call the next chapter")
	phone.facts()
	phone._next("story", "tesla")
	_expect(stories.played == ["tesla"] and Phone.StoryArc.next_id(wallet.intro, wallet.jobs) == "tesla",
			"Bartek receives one callback after the opening settles")
	var tow := TestTow.new()
	tow.quiet_ring = true
	var director := Main.Activities.new()
	director.now = func() -> float: return 1000.0
	director.player_world_block = func(_closing: Main.Activity, air_ok: bool) -> String:
		return "land" if bool(main.get("flying")) and not air_ok else ""
	director.add(tow, func() -> bool: return true)
	director._inbox = [{"tag": "ev", "story": "tesla", "who": "Bartek", "at": 1000.0}]
	main.set("activities", director)
	stories.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, bool(main.get("flying"))]
	model = Rules.model(phone.facts())
	_expect(model.story.action == "callback" and model.story.missed and model.missed.is_empty(),
			"Bartek's grounded miss has a single callback on the STORY ticket")
	main.set("flying", true)
	var in_flight := phone.facts()
	_expect(in_flight.missed.size() == 1, "Bartek's missed chapter is eligible for callback in flight")
	hub.missed_pressed.connect(phone._call_back)
	hub.open(Rules.model(in_flight))
	var callback := hub.find_child("missed_ev", true, false) as Button
	_expect(callback != null and not callback.disabled, "Bartek's missed chapter has a callback button in flight")
	if callback != null:
		callback.pressed.emit()
		_expect(tow.phase == Main.Activity.Phase.RING and director.inbox().is_empty(),
				"Bartek's in-flight callback rings the tow chapter and consumes its inbox entry")
	hub.close()
	tow.free()
	main.set("flying", false)
	wallet.intro["qdone_tesla"] = 1
	_expect(phone._story_next(wallet).get("id") != "tesla", "a completed tow is not suggested again")
	opening.free()
	stories.free()
	wallet.free()
	hub.queue_free()
	main.queue_free()
	hud.free()
	await process_frame


## Use the viewport's input order while paused, as for a phone over the minimap in play.
func _modal_input(model: Dictionary) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hud := Hud.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [], "landmarks": [], "bounds": [-900.0, -600.0, 900.0, 600.0]})
	await process_frame
	var pause := PauseReasons.new(self)
	var hub: PhoneHub = hud.phone_hub
	hub.closed.connect(func() -> void: pause.release(PauseReasons.PHONE))
	hub.home_pressed.connect(func() -> void: hub.show_home(model))
	hub.app_pressed.connect(func(key: String) -> void: hub.show_none(key, Rules.words("app_" + key), Color.CYAN))
	var maps := [0]
	hud.map_pressed.connect(func() -> void: maps[0] += 1)
	var touch := InputEventScreenTouch.new()
	touch.position = hud._minimap.get_global_rect().get_center()
	touch.pressed = true
	pause.hold(PauseReasons.PHONE)
	hud.open_phone(model)
	vp.push_input(touch)
	touch.pressed = false
	vp.push_input(touch)
	_expect(not hub.is_open(), "C05 setup: the phone's scrim closed it on the minimap press")
	_expect(maps[0] == 0, "C05: tapping the minimap to close the phone opened the map")
	hub.close()

	Gamepad.install()
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	Gamepad.note(a)
	pause.hold(PauseReasons.PHONE)
	hud.open_phone(model)
	await process_frame
	var right := InputEventJoypadButton.new()
	right.button_index = JOY_BUTTON_DPAD_RIGHT
	right.pressed = true
	vp.push_input(right)
	vp.push_input(a)
	a.pressed = false
	vp.push_input(a)
	_expect(hub.app() == "glodno", "C09: D-pad right and A could not open the second app")
	if hub.app() == "":
		hub.show_none("glodno", Rules.words("app_glodno"), Color.CYAN)
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	vp.push_input(back)
	_expect(hub.is_open() and hub.app() == "" and paused, "C09: B did not return from the app to the paused phone home")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	vp.push_input(escape)
	_expect(not hub.is_open() and not paused, "C09: Escape did not close the paused phone from home")
	hub.close()

	vp.queue_free()
	await process_frame


func _phone_edges() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hud := Hud.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.add_child(hud)
	var game := Main.new()
	game.hud = hud
	game._started = true
	game._pause = PauseReasons.new(self)
	game.phone = Phone.new(game)
	game.phone.wire(hud)
	var hub := hud.phone_hub as PhoneHub
	var clock := [1000.0]
	game.activities.now = func() -> float: return clock[0]
	game.activities._inbox = [{"tag": "other", "who": "Darek", "at": 995.0},
			{"tag": "friend", "who": "Mati", "at": 1000.0}]
	game.phone.open()
	_expect(hub.find_child("missed_friend", true, false) != null, "PH-08: the open home shows the miss")
	clock[0] += 296.0
	await create_timer(0.35, true).timeout
	_expect(hud.phone_badge == 1 and hub.find_child("missed_friend", true, false) != null,
			"PH-08: expiry updates the badge while the latest call is still available")
	clock[0] += 5.0
	await create_timer(0.35, true).timeout
	_expect(paused and hub.is_open() and hud.phone_badge == 0
			and hub.find_child("missed_friend", true, false) == null,
			"PH-08: the expired latest call disappears during PHONE pause")
	hub.missed_pressed.emit("friend", "")
	hud._messages_tick(0.0)
	_expect(hud._toast_item.get("text_en") == "That missed call has expired.", "PH-08: a stale tap explains expiry")
	hub.close()

	game.phone.open()
	var cotam := hub.find_child("app_cotam", true, false) as Button
	cotam.pressed.emit()
	var form := hub.get_node("FeedbackCard") as Control
	var presses := [0]
	hub.app_pressed.connect(func(_key: String) -> void: presses[0] += 1)
	for button: JoyButton in [JOY_BUTTON_X, JOY_BUTTON_A]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = true
		vp.push_input(event)
		event.pressed = false
		vp.push_input(event)
	var focused := vp.gui_get_focus_owner()
	_expect(form.visible and focused != null and form.is_ancestor_of(focused) and presses[0] == 0,
			"PH-05: X and A keep focus and actions inside the real COTAM form")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not form.visible and hub.is_open() and paused and vp.gui_get_focus_owner() == cotam,
			"PH-04/05: Android Back closes COTAM and returns focus to its tile")
	if form.visible:
		form.call("close")
	cotam.pressed.emit()
	form.call("close")
	_expect(vp.gui_get_focus_owner() == cotam, "PH-05: the form's own close also restores focus")
	hub.show_search("glodno", Rules.words("app_glodno"), Color.CYAN)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from search to home")
	hub.show_offer("glodno", Rules.words("app_glodno"), {"title": ["T", "T"], "body": ["B", "B"]}, Color.CYAN)
	var offer := hub.find_child("offer", true, false)
	var search_id := hub._search_id
	vp.size = Vector2i(800, 390)
	await process_frame
	await process_frame
	_expect(hub.safe == hud.safe_rect() and hud.safe_rect().encloses(hub._frame.get_global_rect())
			and hub.find_child("offer", true, false) == offer and hub._search_id == search_id,
			"PH-06: resizing keeps the same offer on screen within the new safe area")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from offer to home")
	hub.show_chapters([])
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from chapters to home")
	hub.show_skip_confirmation("tajny", true)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from skip confirmation to home")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	vp.push_input(cancel)
	_expect(not hub.is_open() and not paused, "PH-04: ui_cancel closes home and releases PHONE pause")
	hub.close()
	game.free()
	vp.queue_free()
	await process_frame


class CountingPhone extends "res://scripts/phone.gd":
	var searches := 0

	func busy() -> bool:
		return false

	func _can_search() -> bool:
		return true

	func facts(_remember := true, search := true) -> Dictionary:
		searches += int(search)
		var f := {"story_held": true}
		if search:
			f["trip"] = {"id": "kebab", "colour": Color.RED, "road": 417.0, "pl": "Kebab · Aleje", "en": "Kebab · Aleje", "at": Vector2.ONE}
		return f


## The driving line's job search (about 10 ms) runs once where the car stands, and again only after it
## has moved: at a standstill it used to repeat every NEXT_LINE_MS (audit of PR 1850, 2026-12-22).
func _standing_search() -> void:
	var vp := SubViewport.new()
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var car := Node3D.new()
	vp.add_child(car)
	var main := _stub("Node", "var car: Node3D\nvar flying := false\nfunc _vehicle_position() -> Vector3:\n\treturn car.global_position") as Node
	main.set("car", car)
	var phone := CountingPhone.new(main)
	phone.hud = hud
	hud._phone_button.visible = true
	var look := func() -> Array:
		phone._line_ms = -CountingPhone.NEXT_LINE_MS
		return phone.next_line(true)
	hud._kmh = 0
	var first: Array = look.call()
	for i in 5:
		_expect(look.call() == first and not first.is_empty(), "standing still keeps the NEXT line")
	_expect(phone.searches == 1, "standing still searches for the job once, not %d times" % phone.searches)
	hud._kmh = 40
	car.position.x = 30.0
	look.call()
	_expect(phone.searches == 1, "no search on the move")
	hud._kmh = 0
	look.call()
	_expect(phone.searches == 2, "a stop somewhere else searches again")
	phone.next_line(false)
	look.call()
	_expect(phone.searches == 3, "after a job the next stop searches again")
	main.free()
	vp.queue_free()
	await process_frame


func _trip_decisions() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var game := Main.new()
	game.hud = hud
	game.jobs = Jobs.new()
	game._pause = PauseReasons.new(self)
	game.phone = Phone.new(game)
	game.phone.wire(hud)
	var decisions: Array = []
	game.jobs.attempt.connect(func(_step: String, facts: Dictionary) -> void: decisions.append(facts.decision))
	var hub := hud.phone_hub as PhoneHub
	var trip := Lines.entry("kebab", "jobs", Lines.Line.CAR, "Kebab", "Kebab", Vector2.ONE, Color.RED)
	trip["road"] = 400.0
	var story := {"id": "tajny", "action": "call", "n": 1, "of": 7, "friend": ["Kebabulo", "Kebabulo"],
			"title": ["Tajny klient", "The secret customer"], "text": Phone.StoryArc.hook("tajny", "sms"),
			"skip_attempt": 2, "missed": true}
	var facts := {"story": story, "trip": trip, "missed": [{"tag": "friend", "who": "Mati"}]}
	game.phone._suggestion = facts
	hub.safe = Rect2(0, 0, 844 * hub.pt, 275 * hub.pt)
	hub.open(Rules.model(facts))
	_expect(hub.find_child("next_ticket", true, false) == null and decisions.is_empty(),
			"PH-09: the trip discarded by the compact home produces no impression")
	hub.close()
	decisions.clear()
	game.phone._suggestion = {"story": story, "trip": trip}
	hub.safe = Rect2(0, 0, 844 * hub.pt, 419 * hub.pt)
	hub.open(Rules.model(game.phone._suggestion))
	hub.resize_safe(Rect2(0, 0, 850 * hub.pt, 419 * hub.pt))
	_expect(hub.find_child("next_ticket", true, false) != null, "PH-09: the larger home shows the trip")
	hub.next_pressed.emit("story", "tajny")
	_expect(decisions == ["shown", "displaced"], "PH-09: choosing STORY settles the displayed trip once")
	game.jobs.free()
	game.free()
	vp.queue_free()
	await process_frame
