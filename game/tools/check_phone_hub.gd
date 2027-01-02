extends SceneTree
## The phone's contents and card (phone_rules.gd, phone_hub.gd; F 2026-11-26/27), pure: made-up facts in.
## Checks that:
## - every word key the rules and the view ask for is in dialogue.json's "phone_hub" group in both languages;
## - the home has ONE card (`card_of`) and three apps (WORK, PEOPLE, the message to the author), fits every
##   supported phone with nothing to scroll, and every press hands its key back;
## - WORK's cards say what the job is, how far and what it pays, or why it cannot be had now; ŁUBER only when
##   a ride can be requested; the food offer is the nearest kebab place (none: {});
## - every control is at least 44 pt;
## - one way to ask for a ride (F 2026-12-03, "why a phone with ŁUBER and a ŁUBER on the top"): the phone's
##   WORK app. No script puts up an idle ŁUBER context button (show_pill owner "ride"), hud.gd's
##   PILL_RANK has no "ride", rides.gd has no request() nor its "Szukam kursu…" wait, and the ZADANIA
##   row "ask for a ride" opens the phone on WORK (main.gd -> phone.gd `open_app`).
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
const JobPlaces := preload("res://scripts/job_places.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const Access := preload("res://scripts/access.gd")
const RideRules := preload("res://scripts/ride_rules.gd")
const Feedback := preload("res://scripts/feedback.gd")
const Fakes := preload("res://tools/fakes.gd")

var _problems := 0
var _got: Array = []


## The sightseeing pointer shares the map track save even though it comes from a phone card.
func _old_town_track() -> void:
	var game := Main.new()
	game.wallet = Main.Wallet.new()
	game.wallet.persistent = false
	game.notes = Main.Notebook.new()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	game.notes.setup(data)
	game.phone = Phone.new(game)
	var world := Node3D.new()
	root.add_child(world)
	game.hud = Hud.new()
	game.heli = Main.Heli.new()
	game.map = Fakes.FlatMap.new()
	game.cam = Camera3D.new()
	game.view = SubViewportContainer.new()
	for node: Node in [game.hud, game.heli, game.map, game.cam, game.view]:
		world.add_child(node)
	game.phone.hud = game.hud
	game.flying = true
	game.hud.set_flying(true)
	game.phone.first_flight()
	_expect(game.hud.card_is(game.phone) and game.hud.press_card(0), "the first free flight offers the Old Town route")
	var pin := game.quest_pin
	var saved := game.wallet.intro.duplicate()
	game.quest_pin = {}
	game.flying = false
	game.wallet.intro = saved
	game.tracking.load_from(saved)
	game._restore_track()
	_expect(not game.quest_pin.is_empty() and game.quest_pin == pin and pin.get("colour") == UiKit.GOLD,
			"the accepted Old Town pointer restores as the same gold map track")
	_expect(QuestBook.flight_pin(game.quest_pin) == ["Starówka", "Old Town"],
			"the airborne pointer gives the destination in both languages")
	if not game.quest_pin.is_empty():
		game.flying = true
		game.heli.position = Vector3(-925.0, 21.0, -1018.4)
		game._show_target()
		var metres := roundi(Vector2(-925.0, -1018.4).distance_to(pin.at))
		_expect(game.hud._target_direct_m == metres and game.hud._target_colour == UiKit.GOLD
				and game.hud._target_direct_label.begins_with(Lang.pick("Starówka", "Old Town"))
				and game.hud.status_now().is_empty() and game.heli.sling == 0.0,
				"over the opera a passive Old Town route has a named gold arrow with no cargo or mission")
		print("phone: Old Town from the opera, %d m" % metres)
	world.free()
	game.notes.free()
	game.wallet.free()
	game.free()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("FAIL: " + what)


func _initialize() -> void:
	for k: String in Rules.keys():
		var w := Rules.words(k)
		_expect(w[0] != k and w[1] != k and str(w[0]) != "" and str(w[1]) != "", "word key %s missing or empty" % k)
	var m := Rules.model({"can_ride": true, "busy": false})
	_expect(m.apps.map(func(a: Dictionary) -> String: return a.key) == ["work", "people", "cotam"], "the home's three apps: %s" % [m.apps])
	_expect(Rules.job_off("luber", {"can_ride": true}).is_empty() and Rules.job_off("glodno", {}).is_empty() and Rules.job_off("ogorek", {}).is_empty(), "free: every job can be asked for")
	_expect(Rules.job_off("luber", {"busy": true, "flying": true}) == Rules.words("no_ride"), "no ride in the air: says land first")
	_expect(Rules.job_off("luber", {"busy": true}) == Rules.words("busy"), "no ride on the ground: says something is on, never 'no drivers' (C09)")
	_expect(Rules.job_off("glodno", {"pin": {"call_out": 1}}) == Rules.words("race_on"), "a rival waits in the ring: no food order over the race")
	_expect(Rules.job_off("glodno", {"busy": true}) == Rules.words("busy") and Rules.job_off("ogorek", {"pin": {"order": true}}) == Rules.words("order_on"),
			"busy or an order waiting: the food and the bus say so")
	var chased := ["Nie teraz: policja siedzi ci na ogonie", "Not now: the police are on your tail"]
	for key: String in ["luber", "glodno", "ogorek"]:
		_expect(Rules.job_off(key, {"busy": true, "why": chased}) == chased, key + ": what is on is named, not only 'not now'")
	var routed := Rules.model({"story": {"id": "tesla", "n": 2, "of": 6, "friend": ["Bartek", "Bartek"], "title": ["T", "T"], "action": "route"},
			"busy": true, "pin": {"at": Vector2(10, 10), "pl": "Garaż", "en": "Garage", "far": ["1 km", "1 km"]}})
	_expect((routed["next"] as Dictionary).is_empty() and routed.card == Rules.CARD_STORY, "a chapter on its route: no optional pin card that only closes the phone (PH-02)")
	_job_cards()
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
	var far := Rules.food_offer(entries, Vector2.ZERO)
	_expect("620" in far.far[0] and "DALEKO" in far.far[0] and "Far" in far.far[1], "GŁODNO marks the far road pickup in both languages")
	var next := Rules.next_of({"trip": far.entry})
	var receipt := Rules.trip_line(far.entry)
	_expect("620 m" in next.sub[0] and "DALEKO" in next.sub[0] and "Far" in next.sub[1], "UP NEXT marks the far road pickup")
	_expect("620 m" in receipt[1] and "DALEKO" in receipt[0] and "Far" in receipt[1], "the receipt and direct ask mark the far road pickup")
	_expect("Far" not in Rules.next_of({"trip": far.entry.merged({"road": 600.0}, true)}).sub[1], "600 m is still in the pickup band")
	_expect(Rules.food_offer([entries[1]], Vector2.ZERO).is_empty(), "no straight-line fallback for an unreachable pickup")
	_co_teraz_rules()
	_one_ride_door()
	await process_frame  # the root takes the card into the tree on the first frame
	_old_town_track()
	await _view(m)
	await _co_teraz_view()
	await _action_words()
	await _work_fits()
	await _feedback_targets()
	await _story_ticket()
	await _co_teraz_facts()
	await _ride_preview()
	await _take_after_close()
	await _food_search()
	await _modal_input(m)
	await _history_focus(m)
	await _phone_edges()
	await _trip_decisions()
	await _standing_search()
	if _problems == 0:
		print("check_phone_hub: OK")
		quit(0)
	else:
		print("check_phone_hub: %d problems" % _problems)
		quit(1)


## What a job pays is the job's own sum: ŁUBER's fare before the tip, a hot kebab's least and most.
func _job_cards() -> void:
	var ride := {"name": "Ola", "away": 310.0, "road": 2100.0, "night": false, "rain": false}
	var card := Rules.job_card("luber", ride)
	var pay := RideRules.pay(2100.0, 5.0, false, false, false, 0)
	_expect(card.ready and card.who == "Ola" and card.pay[0] == "%d zł" % pay.fare and "Ola" in card.sub[1] and "2.1 km" in card.sub[1] and "2,1 km" in card.sub[0],
			"ŁUBER's card: who, how far and the fare: %s" % card)
	_expect(card.title == ["DŁUGI KURS", "Long ride"], "WORK marks a long ŁUBER ride before TAKE")
	var receipt := Rules.ride_line(ride.merged({"story": {}, "dest": "Złota"}))
	_expect("DŁUGI KURS" in receipt[0] and "Long ride" in receipt[1] and "2.1 km" in receipt[1], "the ride receipt marks the long next ride with its distance")
	var hot := Jobs.new()
	var ids: Array = [""]
	for shop: Dictionary in Jobs.Zaglebie.SHOPS:
		ids.append(str(shop["tag"]))
	for id: String in ids:
		hot._stands.append({"zag": id})
	var span := hot.hot_pay_range(0)
	for i in ids.size():
		var shop: Dictionary = Jobs.Zaglebie.shop(ids[i])
		var least := maxf(JobPlaces.DELIVERY_MIN, float(shop.get("min_road", 0.0)))
		var got := hot.hot_pay_range(i)
		_expect(got == [hot._hot_pay(least, ids[i]), hot._hot_pay(1000.0, ids[i])], "GŁODNO advertises the normal hot pay band")
		for road: float in [least, JobPlaces.DELIVERY_MAX]:
			var sum := int(str(hot._order_ticket({"road": maxf(road, least), "customer": "Ola", "name": "Złota", "across": false}, {} if shop.is_empty() else shop.merged({"tag": ids[i]})).sum))
			_expect(sum >= got[0] and sum <= got[1], "GŁODNO's range %s of stand '%s' misses the ticket's %d for %.0f m" % [got, ids[i], sum, road])
	hot.free()
	card = Rules.job_card("glodno", {"far": ["412 m", "412 m"], "pay": span})
	_expect(card.pay[0] == "%d–%d zł" % span and "412 m" in card.sub[0], "GŁODNO's card: %s" % card)
	card = Rules.job_card("ogorek", {"name": ["Trakt", "Route"], "far": ["1 km", "1 km"], "pay": 40})
	_expect(card.pay[1] == "40 zł" and "Route" in card.sub[1], "OGÓREK's card: %s" % card)
	card = Rules.job_card("ogorek", {})
	_expect(not card.ready and card.pay.is_empty() and card.sub == Rules.words("none_ogorek"), "nothing on: the card says so")
	_expect(Rules.job_card("luber", {}, Rules.words("busy")).sub == Rules.words("busy"), "the reason goes before 'nobody near'")


## STORY stays visible with the optional v3 ticket and inbox.
func _co_teraz_rules() -> void:
	var story := {"id": "padel", "title": ["Padel na Desce", "Padel at the Deck"], "friend": ["Kuba", "Kuba"], "n": 3, "of": 7}
	var missed := [{"tag": "rave", "who": "Mati"}, {"tag": "rescue", "who": "Dyspozytor 112|Dispatch 112"}, {"tag": "mirek", "who": "Mirek"}]
	var m := Rules.model({"can_ride": true, "busy": false, "story": story, "garage_buy": ["Nitro", "Nitro"], "missed": missed})
	var story_row: Dictionary = m.get("story", {})
	_expect(story_row.get("id") == "padel" and m.next.get("kind") == "garage",
			"STORY is independent of the optional destination row")
	_expect(m.card == Rules.CARD_STORY, "the friend who waits is the home's one card")
	_expect(Rules.card_of(Rules.model({"busy": true, "active": ["A", "A"], "story": story})) == Rules.CARD_ACTIVE, "work under way goes first")
	_expect(Rules.model({"story": {"id": "", "n": 7, "of": 7, "action": "complete"}, "garage_buy": ["Nitro", "Nitro"]}).card == Rules.CARD_NEXT,
			"with the story over the suggestion is the card")
	_expect(Rules.model({}).card == "", "nothing on, nothing waits: no card")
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
	_expect(Rules.next_step({"story": told, "trip": trip}).line[1] == "Phone: call Kebabulo", "next step: the story comes first")
	var grounded := Rules.next_step({"story": told.merged({"action": "blocked", "reason_key": "story_land"}, true), "trip": trip})
	_expect(not grounded.ready and grounded.sub[1] == "Land to call." and grounded.line[1].contains("Land to call."), "next step: a blocked call says why")
	var land := told.merged({"action": "blocked", "reason_key": "story_land", "resumes": true}, true)
	var landing := Rules.next_step({"story": land, "trip": trip})
	_expect(not landing.ready and landing.sub[1] == "Land to resume." and landing.line[1].contains("Land to resume."),
			"next step: a blocked automatic resume tells the player to land")
	for action: String in ["resume", "blocked"]:
		var back := Rules.next_step({"story": told.merged({"action": action, "resumes": true}, true), "trip": trip})
		_expect(back.line[1] == "Kebabulo: Chapter in progress", "next step: a run that goes on by itself asks for no call (%s: %s)" % [action, back.line])
	for held: Dictionary in [{"story": told, "story_held": true, "trip": trip}, {"story": told.merged({"action": "complete"}, true), "trip": trip}]:
		_expect(Rules.next_step(held).kind == "trip" and Rules.next_step(held).line[1].contains("120 m"), "next step: the nearest job by road")
	var g := Rules.model({"busy": false, "garage_buy": ["Nitro", "Nitro"], "trip": trip})
	_expect(str(g["next"].get("kind", "")) == "garage" and str(g["next"]["title"][1]).contains("Nitro"), "no chapter left: an upgrade Mirek can sell: %s" % [g["next"]])
	_expect(Rules.model({"busy": false})["next"].is_empty(), "nothing to suggest: no row")
	var rows: Array = m["missed"]
	_expect(rows.map(func(r: Dictionary) -> String: return r.tag) == ["mirek", "rescue", "rave"] and m.badge == 3, "every missed call, the newest first, and the badge counts them: %s" % [rows])
	var one: Array = Rules.model({"busy": false, "missed": [{"tag": "rescue", "who": "Dyspozytor 112|Dispatch 112"}]})["missed"]
	_expect(one[0].caller == ["Dyspozytor 112", "Dispatch 112"], "a caller's \"pl|en\" name splits: %s" % [one[0]])
	var busy := Rules.model({"busy": true, "story": story, "missed": missed})
	_expect(busy["next"].is_empty() and (busy["missed"] as Array).is_empty(), "something on: no suggestion and no call back")
	var one_off: Array = Rules.model({"busy": false, "missed": missed, "missed_off": ["mirek"]})["missed"]
	_expect(one_off.size() == 2 and one_off[0].tag == "rescue",
			"a missed call that would be refused now has no row, the next one has: %s" % [one_off])
	var smola := {"id": "smola", "title": ["Smoła", "Smoła"], "friend": ["Mati", "Mati"], "n": 5, "of": 7, "missed": true}
	var mati := Rules.model({"story": smola, "missed": [{"tag": "rave", "story": "rave", "who": "Mati"},
			{"tag": "rave", "story": "smola", "who": "Mati"}]})
	_expect(mati.story.get("missed", false) and mati.missed.size() == 1 and mati.missed[0].story == "rave",
			"STORY shows Smoła's miss and Mati's separate rave remains callable from the inbox")


## The home's card and PEOPLE's rows press back their signals.
func _co_teraz_view() -> void:
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1170)
	root.add_child(hub)
	var got: Array = []
	hub.next_pressed.connect(func(k: String, id: String) -> void: got.append("next:%s:%s" % [k, id]))
	hub.missed_pressed.connect(func(t: String, chapter: String) -> void: got.append("missed:%s:%s" % [t, chapter]))
	hub.open(Rules.model({"can_ride": true, "busy": false, "garage_buy": ["Nitro", "Nitro"],
			"missed": [{"tag": "rave", "story": "rave", "who": "Mati"}]}))
	await process_frame
	_buttons(hub, 3 + 1 + 1, "home with a suggestion")  # three apps, the cross, the one card's button
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect((hub.find_child("badge", true, false) as Label).text == "1", "PEOPLE's badge counts the missed call")
	(hub.find_child("app_people", true, false) as Button).pressed.emit()
	(hub.find_child("missed_rave", true, false) as Button).pressed.emit()
	_expect(got == ["next:garage:garage", "missed:rave:rave"], "the presses came back as %s" % [got])
	hub.close()
	hub.queue_free()
	await _unread_in_people()
	await _one_page()


## Every suggestion puts its real action verb on the button in both languages.
func _action_words() -> void:
	var pin := Lines.entry("stand", "kebab", Lines.Line.CAR, "Budka", "Stand", Vector2.ONE, Color.RED)
	var cases: Array = [
		[{"pin": pin}, "b_end_route"],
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
			var words := Rules.words(fixture[1])
			var wide := go.get_theme_font("font").get_string_size(go.text, HORIZONTAL_ALIGNMENT_LEFT, -1, go.get_theme_font_size("font_size")).x
			_expect(go.text == Lang.pick(words[0], words[1]) and wide < go.size.x, "%s: %s fits its hit target" % [code, go.text])
			hub.close()
	Lang.set_code(original)
	hub.queue_free()
	await process_frame


## WORK on the smallest and a common phone, both languages and text sizes: the three cards are on the screen
## at once with the ordinary text, and each says its job, distance and pay in full.
func _work_fits() -> void:
	var prior_lang := Lang.code
	var prior_scale := Access.text_scale
	var jobs := [Rules.job_card("luber", {"name": "Krzysiek", "away": 600.0, "road": 6000.0, "night": true, "rain": true}),
			Rules.job_card("glodno", {"far": ["3327 m · DALEKO", "3327 m · Far"], "pay": [64, 127]}),
			Rules.job_card("ogorek", {}, ["Nie teraz: policja siedzi ci na ogonie", "Not now: the police are on your tail"])]
	for safe_size: Vector2 in [Vector2(667, 339), Vector2(750, 369), Vector2(844, 390), Vector2(844, 419)]:
		for code: String in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			for scale: float in [1.0, Access.LARGE_TEXT]:
				Access.text_scale = scale
				var at := "WORK %dx%d %s %.2fx text" % [int(safe_size.x), int(safe_size.y), code, scale]
				var hub := PhoneHub.new()
				hub.pt = 3.0
				hub.safe = Rect2(Vector2.ZERO, safe_size * hub.pt)
				root.add_child(hub)
				hub.open(Rules.model({}))
				hub.show_work(jobs)
				await process_frame
				await process_frame
				_handset_bounds(hub, at, scale > 1.0)
				_buttons(hub, 3 + 2, at)
				_expect((hub.find_child("take_ogorek", true, false) as Button).disabled and not (hub.find_child("take_luber", true, false) as Button).disabled,
						at + ": only a job that is on takes a tap")
				for key: String in ["luber", "glodno", "ogorek"]:
					var card := hub.find_child("take_" + key, true, false) as Control
					_expect(card.get_global_rect().grow(1.0).encloses((card.find_child("picture", true, false) as Control).get_global_rect()),
							"%s: %s's picture hangs out of its card" % [at, key])
					for part: String in ["job", "detail"] if (card as Button).disabled else ["job", "pay", "take", "detail"]:
						var l := card.find_child(part, true, false) as Label
						var font := l.get_theme_font("font")
						var wide := font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x if part != "detail" else 0.0
						_expect(card.get_global_rect().grow(0.5).encloses(l.get_global_rect()) and wide <= l.size.x + 0.5
								and (part != "detail" or scale > 1.0 or l.get_line_count() <= l.max_lines_visible),
								"%s: %s's %s '%s' is cut" % [at, key, part, l.text])
				hub.close()
				hub.free()
	Access.text_scale = prior_scale
	Lang.set_code(prior_lang)


## The handset inside the safe area, nothing to scroll (unless `scrolls`), nothing cut, every button 44 pt,
## no type under its floor.
func _handset_bounds(hub: PhoneHub, at: String, scrolls := false) -> void:
	var frame := hub.find_child("Handset", true, false) as Control
	var outer := frame.get_child(0) as ScrollContainer
	var body := outer.get_child(0) as Control
	var density := hub.pt
	_expect(hub.safe.encloses(frame.get_global_rect()), at + ": handset exceeds the safe area")
	_expect(scrolls or body.get_combined_minimum_size().y <= outer.size.y + 0.5,
			"%s: the phone needs a scroll (%.0f px of content in %.0f px)" % [at, body.get_combined_minimum_size().y, outer.size.y])
	for c: Control in body.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		var rect := c.get_global_transform() * Rect2(Vector2.ZERO, c.size)
		_expect(scrolls or outer.get_global_rect().grow(4.0 * density).encloses(rect), "%s: %s is cut off" % [at, c.name])
		if c is Button:
			_expect(rect.size.x >= UiKit.HIT_MIN * density - 0.5 and rect.size.y >= UiKit.HIT_MIN * density - 0.5,
					"%s: %s has a target under 44 pt" % [at, c.name])
		if c is Label:
			var floor_pt := UiKit.T_LABEL if c.uppercase or c.name == &"badge" else UiKit.T_META
			_expect(c.get_theme_font_size("font_size") >= UiKit.px(floor_pt * Access.text_scale, density),
					"%s: '%s' is below its text floor" % [at, c.text])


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
		_expect(ticket != null and hub.find_child("next_ticket", true, false) == null, "one card on the home: the friend's, not the pin's")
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
		row["playable"] = row.cleared
	hub.show_home(Rules.model({"story": story, "friends": rows, "heli_quests": true}))
	hub.show_people()
	var replay := hub.find_child("replay_tajny", true, false) as Button
	_expect(replay != null and not replay.disabled and hub.find_child("replay_tesla", true, false) == null, "PEOPLE replays the cleared chapters and lists no other")
	var waits := hub.find_child("people_story", true, false) as Button
	_expect(waits != null and not waits.disabled, "PEOPLE has the friend with the next chapter")
	if waits != null:
		waits.pressed.emit()
		_expect(tapped.back() == ["story", "tesla"], "a tap on the friend calls")
	if replay != null:
		replay.pressed.emit()
		_expect(tapped.back() == ["replay", "tajny"], "replay selects the tapped chapter")
	var heli_quests := hub.find_child("heli_quests", true, false) as Button
	_expect(heli_quests != null and not heli_quests.disabled, "PEOPLE links to helicopter missions without a missed call")
	if heli_quests != null:
		heli_quests.pressed.emit()
		_expect(tapped.back() == ["heli_quests", ""], "the link opens the helicopter quest directory")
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
		_expect(hub.app() == "people", "PLAY AGAIN opens PEOPLE")
	hub.close()
	hub.queue_free()
	Lang.set_code(old_language)


## F 18 Dec (iPhone 16 Pro Max, landscape): the home with a story and a trip was cut off at the bottom and did
## not scroll. The home is one page: on every supported safe height, in both languages and text sizes, each kind
## of card fits the handset and every button is inside it. The message gives way only for want of room.
func _one_page() -> void:
	var lang_was := Lang.code
	var scale_was := Access.text_scale
	var story := {"id": "tajny", "n": 1, "of": 7, "friend": ["Kebabulo", "Kebabulo"],
			"title": ["Tajny klient", "The secret customer"], "text": Phone.StoryArc.hook("tajny", "sms"), "missed": true}
	var pin := Lines.entry("kebab", "jobs", Lines.Line.CAR, "Kebab · Aleja Jana Pawła II", "Kebab · Aleja Jana Pawła II", Vector2.ONE, Color.RED)
	var missed := []
	for i in 12:
		missed.append({"tag": "rave%d" % i, "story": "rave", "who": "Dyspozytor 112|Dispatch 112"})
	var facts := [{"story": story, "pin": pin, "missed": missed}, {"story": story.merged({"skip_attempt": 2}), "missed": missed},
			{"story": story.merged({"action": "blocked", "reason_key": "chapter_blocked"})},
			{"story": story, "active": ["Dowieź kebab na Aleję Jana Pawła II", "Deliver the kebab to Aleja Jana Pawła II"], "busy": true},
			{"pin": pin}, {"pin": pin.merged({"order": true, "far": ["Auto · 1234 m", "Car · 1234 m"]})}, {"garage_buy": Rules.Garage.Upgrades.NITRO.name},
			{"story": {"id": "", "n": 7, "of": 7, "action": "complete", "earned": 6}}, {}]
	var must := ["story_action", "story_skip", "story_ticket", "active_route", "next", "next", "next", "story_chapters", "clock"]
	for code in [Lang.PL, Lang.EN]:
		Lang.set_code(code)
		for scale: float in [1.0, Access.LARGE_TEXT]:
			Access.text_scale = scale
			for safe_size: Vector2 in [Vector2(844, 419), Vector2(844, 390), Vector2(750, 369), Vector2(667, 339)]:
				for i in facts.size():
					var hub := PhoneHub.new()
					hub.pt = 3.0
					hub.safe = Rect2(Vector2.ZERO, safe_size * hub.pt)
					root.add_child(hub)
					hub.open(Rules.model(facts[i]))
					await process_frame
					await process_frame
					var at := "%s %.2fx %dx%d pt home %d" % [code, scale, int(safe_size.x), int(safe_size.y), i]
					_handset_bounds(hub, at)
					_expect(hub.find_child(must[i], true, false) != null, "%s: %s is missing" % [at, must[i]])
					_expect(hub.find_child("card", true, false).get_child_count() == int(i != 8), at + ": one card at most")
					_expect(hub.find_children("app_*", "Button", true, false).size() == 3 and hub.find_child("close", true, false) != null, at + ": three apps and the cross")
					var sms := hub.find_child("story_sms", true, false) as Label
					if i == 0 and scale == 1.0 and safe_size.y >= 390.0:
						_expect(sms != null and sms.get_visible_line_count() == sms.get_line_count(), at + ": the friend's message is cut with room for it")
					hub.close()
					hub.free()
	Access.text_scale = scale_was
	Lang.set_code(lang_was)


## The lines nobody could read while driving wait in PEOPLE, counted on its badge (F 2026-12-22, 26).
func _unread_in_people() -> void:
	var hub := PhoneHub.new()
	hub.pt = 2.0
	var lines := [3]
	hub.unread = func() -> int: return lines[0]
	root.add_child(hub)
	var asked := [0]
	hub.messages_pressed.connect(func() -> void: asked[0] += 1)
	hub.open(Rules.model({}))
	await process_frame
	_expect((hub.find_child("badge", true, false) as Label).text == "3", "the badge counts the unread lines")
	(hub.find_child("app_people", true, false) as Button).pressed.emit()
	(hub.find_child("unread", true, false) as Button).pressed.emit()
	_expect(asked[0] == 1, "PEOPLE opens the unread lines")
	lines[0] = 0
	hub.refresh_home()
	_expect(hub.app() == "people" and hub.find_child("unread", true, false) == null and hub.find_child("none", true, false) != null,
			"read: the row goes, and an empty PEOPLE says so")
	# A missed call that runs out leaves the reader where they were (code review PM-05).
	var rows := []
	for i in 12:
		rows.append({"id": "f%d" % i, "friend": ["Mati", "Mati"], "title": ["Smoła", "Smoła"], "cleared": true, "playable": true})
	hub.show_home(Rules.model({"friends": rows, "missed": [{"tag": "rave", "story": "rave", "who": "Mati"}]}))
	hub.show_people()
	await process_frame
	await process_frame
	hub._scroll.scroll_vertical = 200
	(hub.find_child("replay_f9", true, false) as Button).focus_mode = Control.FOCUS_ALL
	(hub.find_child("replay_f9", true, false) as Button).grab_focus()
	await process_frame
	var was := hub._scroll.scroll_vertical
	hub.refresh_home(Rules.model({"friends": rows}))
	await process_frame
	await process_frame
	_expect(was > 0 and hub._scroll.scroll_vertical == was and hub.find_child("missed_rave", true, false) == null,
			"PEOPLE stays at %d after a missed call ran out: %d" % [was, hub._scroll.scroll_vertical])
	_expect(str(root.gui_get_focus_owner().name) == "replay_f9", "PEOPLE keeps the pad's focus")
	hub.free()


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
			"ZADANIA's \"ask for a ride\" does not open the phone's WORK app")
	var phone_src := FileAccess.get_file_as_string("res://scripts/phone.gd")
	_expect(phone_src.contains("func open_app(key: String)"), "phone.gd has no open_app")


func _view(m: Dictionary) -> void:
	var hub := PhoneHub.new()
	hub.pt = 3.0
	hub.safe = Rect2(0, 0, 2532, 1170)
	root.add_child(hub)
	hub.app_pressed.connect(func(k: String) -> void: _got.append("app:" + k))
	hub.home_pressed.connect(func() -> void: _got.append("home"))
	hub.offer_taken.connect(func(k: String) -> void: _got.append("take:" + k))
	hub.open(m)
	_expect(hub.is_open() and hub.app() == "", "opens on the home")
	_buttons(hub, 3 + 1, "home")  # three apps and the cross
	for key: String in ["work", "cotam"]:
		(hub.find_child("app_" + key, true, false) as Button).pressed.emit()
	hub.show_work([Rules.job_card("luber", {"name": "Ola", "away": 300.0, "road": 2100.0, "night": false, "rain": false})])
	_expect(hub.app() == "work", "WORK is on the screen")
	(hub.find_child("take_luber", true, false) as Button).pressed.emit()
	(hub.find_child("back", true, false) as Button).pressed.emit()
	_expect(_got == ["app:work", "app:cotam", "take:luber", "home"], "presses came back as %s" % [_got])
	var closed := [false]
	hub.closed.connect(func() -> void: closed[0] = true)
	(hub.find_child("close", true, false) as Button).pressed.emit()
	_expect(closed[0] and not hub.is_open(), "the cross closes the phone")
	# F 2026-12-26: no grandmothers in the pictures; a young passenger keeps the face.
	_expect(hub._job_art({"key": "luber", "who": "Pani Krysia"}) == PhoneHub.JOB_DIR % "luber" and "ola" in hub._job_art({"key": "luber", "who": "Ola"}),
			"WORK's picture of a passenger")
	for path: String in [PhoneHub.WALL] + Rules.JOBS.map(func(j: Array) -> String: return PhoneHub.JOB_DIR % j[0]) + Rules.APPS.map(func(a: Array) -> String: return PhoneHub.ICON_DIR % a[0]):
		_expect(ResourceLoader.exists(path), "missing picture %s" % path)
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
		_expect(hud.phone_open() and hud.phone_hub.app() == "work", "QUESTS opens the phone's WORK")
		_expect((hud.phone_hub.find_child("take_luber", true, false) as Button).disabled, "nobody near: ŁUBER's card is off")
		hud.phone_hub.close()
		_expect(game.quest_pin == pin and game.wallet.intro.has("track_garage"), "an empty ride preview and closing the phone keep the saved pin")
	var hub := hud.phone_hub as PhoneHub
	hub.close()
	rides.fare_available = true
	game.police.phase = Main.Police.Phase.CHASE
	game.phone.open_app("luber")
	var card := hub.find_child("take_luber", true, false) as Button
	_expect(card != null and card.disabled and (card.find_child("detail", true, false) as Label).text == Lang.pick(game._teleport_refusal()[0], game._teleport_refusal()[1]),
			"chase: ŁUBER's card names the chase")
	_expect(rides.peek().is_empty() and rides.peeked.is_empty(), "chase: peek returns no fare")
	hub.close()
	game.police.phase = Main.Police.Phase.CALM
	game.phone.open_app("luber")
	var take := hub.find_child("take_luber", true, false) as Button
	_expect(take != null and not take.disabled and not rides.peeked.is_empty(), "chase setup: the nearby fare is offered on clear roads")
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
	phone._offers = {"luber": {"owner": rides, "offer": {"n": 7, "name": "Ivan"}}}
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
	var opened_tab := ""
	func _open_quests(_id: String, pickup := false, tab := "story") -> bool:
		opened = pickup
		opened_tab = tab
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
	var flat := Fakes.FlatMap.new()
	rig.add_child(flat)
	var edge := {"a": 0, "b": 1, "p": [0, 0, 600, 0], "s0": 0, "s1": 600, "n": 1, "o": 1.75,
			"lw": 3.5, "v": 13.9, "k": "residential"}
	var island := edge.merged({"a": 2, "b": 3, "p": [0, 10, 600, 10]}, true)
	jobs.graph = Jobs.LaneGraph.new({"nodes": [0, 0, 600, 0, 0, 10, 600, 10], "scc": [1, 1, 1, 1],
			"edges": [edge, island], "ctrl": []}, flat)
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
	hub.home_pressed.connect(phone._home)
	hub.offer_taken.connect(phone._taken)
	hub.closed.connect(phone._closed)
	main.flying = true
	hub.open(Rules.model(phone.facts()))
	(hub.find_child("app_work", true, false) as Button).pressed.emit()
	var offer: Dictionary = phone._offers.get("glodno", {}).get("offer", {})
	var heli_at := Vector2(420, 0)
	var heli_stand := Vector2(500, 0)
	_expect(offer.get("entry", {}).get("at") == heli_stand, "GŁODNO in flight offers the stand nearest the helicopter")
	_expect(offer.get("far") == [Lines.far_text(heli_at, heli_stand, true), Lines.far_text(heli_at, heli_stand, false)],
			"GŁODNO shows the helicopter's distance in both languages: %s" % [offer.get("far", [])])
	(hub.find_child("back", true, false) as Button).pressed.emit()
	_expect(hub.is_open() and hub.app() == "" and phone._offers.is_empty(), "back from WORK drops the offers and returns to the home")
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
	(hub.find_child("app_work", true, false) as Button).pressed.emit()
	offer = phone._offers.get("glodno", {}).get("offer", {})
	_expect(offer.get("entry", {}).get("at") == Vector2(40, 0), "GŁODNO finds the nearest open stand after NASTĘPNE")
	(hub.find_child("take_glodno", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.get("at") == Vector2(40, 0) and not jobs.pointing(), "taking a GŁODNO offer replaces the NASTĘPNE route")
	_expect(main.tracking.order_on(main.quest_pin) and hud.toasts.is_empty(), "an app order holds offers after close")
	main.tracking.tick(1.0)
	var since := main.tracking._order_ms
	main.car.position.x = 495
	var pickup := Rules.model(phone.facts())
	var reserved := jobs.stand_entry(1)
	_expect(pickup.next.kind == "pickup" and pickup.next.id == reserved.id
			and pickup.next.title == [reserved.pl, reserved.en] and Rules.job_off("glodno", {"pin": phone.current_pin()}) == Rules.words("order_on"),
			"pickup row keeps the selected stand, no second search")
	hub.open(pickup)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(phone.opened and main.tracking._order_ms == since and main.quest_pin.at == Vector2(40, 0),
			"pickup opens NOW without renewing or changing the order")
	phone._suggestion = {"heli_quests": true}
	hub.open(Rules.model(phone._suggestion))
	hub.show_people()
	var heli_quests := hub.find_child("heli_quests", true, false) as Button
	if heli_quests != null:
		heli_quests.pressed.emit()
	_expect(phone.opened_tab == "heli" and not hub.is_open() and main.tracking._order_ms == since,
			"the helicopter shortcut opens QUESTS and preserves the current order")
	main.car.position.x = 0
	main.quest_pin = {}
	hub.open(Rules.model(phone.facts()))
	var shown := phone._suggestion.trip as Dictionary
	_expect(shown.at == Vector2(40, 0) and shown.road == 40, "home skips a closer disconnected lane")
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.id == shown.id and main.quest_pin.at == shown.at and not main.tracking.order_on(main.quest_pin),
			"a home tap tracks the displayed stand without taking an order")
	# The same place again: its route is on, so the card says so and the tap ends it (never GUIDE ME).
	hub.open(Rules.model(phone.facts()))
	var on := Rules.words("k_pin")
	_expect((hub.find_child("kicker", true, false) as Label).text == Lang.pick(on[0], on[1]), "a pinned place says its route is on")
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and not hub.is_open() and hud.toasts == [Rules.words("route_ended")[0]], "END ROUTE takes the route off")
	hud.toasts.clear()
	hub.open(Rules.model(phone.facts()))
	var stale := Rules.words("stale")[0] as String
	hub.closed.connect(func() -> void: jobs._stands[1].open = false, CONNECT_ONE_SHOT)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale], "stale home pickup rejected without a substitute")
	hub.open(Rules.model(phone.facts()))
	phone._app("work")
	hub.closed.connect(func() -> void:
		jobs._stands[2].cool = true
		jobs._stands[1].open = true, CONNECT_ONE_SHOT)
	(hub.find_child("take_glodno", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale, stale], "app revalidates the exact stand after close")
	hub.open(Rules.model(phone.facts()))
	phone._app("work")
	var tour := Lines.entry("bus", "bus_tour", Lines.Line.CAR, "Wycieczka", "Tour", Vector2(200, 0), Color.GREEN)
	tour["tour"] = true
	hub.closed.connect(func() -> void: main.quest_pin = tour, CONNECT_ONE_SHOT)
	(hub.find_child("take_glodno", true, false) as Button).pressed.emit()
	_expect(main.quest_pin == tour, "a cached food TAKE leaves a newly booked tour pinned")
	main.quest_pin = tour
	hub.open(Rules.model(phone.facts()))
	phone._app("work")
	_expect(not phone._offers.has("glodno") and main.quest_pin == tour, "WORK offers no GŁODNO over a booked tour")
	main.tracking.tick(Lines.ORDER_HOLD + 1.0)
	phone._app("work")
	_expect(phone._offers.has("glodno") and main.quest_pin == tour, "after the tour hold expires, WORK can replace its route")
	hub.close()
	hud.toasts.clear()
	main.quest_pin = {}
	jobs._stands[1].open = false
	_expect(Rules.model(phone.facts()).next.is_empty(), "disconnected lane alone gives no home offer")
	jobs._stands[1].open = true
	hub.open(Rules.model(phone.facts()))
	hub.closed.connect(func() -> void: jobs.rescue_busy = func() -> bool: return true, CONNECT_ONE_SHOT)
	(hub.find_child("next", true, false) as Button).pressed.emit()
	_expect(main.quest_pin.is_empty() and hud.toasts == [stale] and Rules.model(phone.facts()).next.is_empty(),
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
class TestTow extends "res://scripts/ev_tow.gd":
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
	hub.show_people()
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
	hub.app_pressed.connect(func(_key: String) -> void: hub.show_work([]))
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
	_expect(hub.app() == "people", "C09: D-pad right and A could not open the second app")
	if hub.app() == "":
		hub.show_people()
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


## The message history owns focus while a playable chapter sits under it.
func _history_focus(model: Dictionary) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var hud := Hud.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.add_child(hud)
	await process_frame
	var hub := hud.phone_hub as PhoneHub
	var facts := model.duplicate(true)
	facts["friends"] = [{"id": "padel", "friend": ["Kuba", "Kuba"], "title": ["Padel", "Padel"], "playable": true}]
	var started := [0]
	hub.next_pressed.connect(func(_kind: String, _id: String) -> void: started[0] += 1)
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	Gamepad.note(a)
	hud.open_phone(facts)
	hud.messages.unseen = 1
	hub.show_people()
	hub._focus_pad("unread")
	hud._open_history()
	await process_frame
	var owner := vp.gui_get_focus_owner()
	_expect(owner != null and hud._history_panel.is_ancestor_of(owner), "IN-12 history has its own controller focus")
	var down := InputEventJoypadButton.new()
	down.button_index = JOY_BUTTON_DPAD_DOWN
	down.pressed = true
	vp.push_input(down)
	vp.push_input(a)
	a.pressed = false
	vp.push_input(a)
	_expect(started[0] == 0, "IN-12 a controller cannot replay a chapter underneath history")
	owner = vp.gui_get_focus_owner()
	_expect(hud._history_panel == null and owner != null and hub.is_ancestor_of(owner),
			"IN-12 A closes the history and restores handset focus")
	vp.free()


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
	hub.show_people()
	_expect(hub.find_child("missed_friend", true, false) != null, "PH-08: PEOPLE shows the miss")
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
	hub.show_work([Rules.job_card("luber", {"name": "Ola", "away": 300.0, "road": 2100.0, "night": false, "rain": false})])
	vp.size = Vector2i(800, 390)
	await process_frame
	await process_frame
	_expect(hub.app() == "work" and hub.safe == hud.safe_rect() and hud.safe_rect().encloses(hub._frame.get_global_rect())
			and not (hub.find_child("take_luber", true, false) as Button).disabled,
			"PH-06: resizing keeps the same offer on screen within the new safe area")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from WORK to home")
	hub.show_people()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(hub.app() == "" and hub.is_open() and paused, "PH-04: Android Back returns from PEOPLE to home")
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
			"PH-09: the friend's card is the one card: the trip behind it makes no impression")
	hub.close()
	decisions.clear()
	game.phone._suggestion = {"trip": trip}
	hub.safe = Rect2(0, 0, 844 * hub.pt, 419 * hub.pt)
	hub.open(Rules.model(game.phone._suggestion))
	hub.resize_safe(Rect2(0, 0, 850 * hub.pt, 419 * hub.pt))
	_expect(hub.find_child("next_ticket", true, false) != null, "PH-09: with no friend waiting the home's card is the trip")
	hub.next_pressed.emit("story", "tajny")
	_expect(decisions == ["shown", "displaced"], "PH-09: choosing something else settles the displayed trip once")
	game.jobs.free()
	game.free()
	vp.queue_free()
	await process_frame
