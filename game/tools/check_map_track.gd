extends SceneTree
## The full map's track and "?" marks (map_track.gd, F's map ask 2026-11-16), pure rules
## and the saved key, no map, no game. Checks that:
## - a pin that is a place is tracked and saved as one "track_<id>" key in the [intro] section, a
##   second `pin({})` lets it go and takes the key away, a rival's moving pin or a request is no
##   track, an id with odd characters is saved safely;
## - a saved key is found again among the lists the world offers (a stand, a "?") and let go of after
##   TRIES tries when it never comes; a pin put meanwhile cancels the wait;
## (The legend's filters and their kinds went with the minimal map, 2026-11-17: the QUESTS screen.)
## - the "?" marks: only the steps with a fixed place that are not ticked and not otherwise shown, in
##   the UNKNOWN layer, group "unknown"; the teaser lines exist in both languages; the pin a tap offers
##   has the vehicle's line.
##   godot --headless --path game --script res://tools/check_map_track.gd

const Main := preload("res://scripts/main.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Fakes := preload("res://tools/fakes.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Trend := preload("res://scripts/trend_job.gd")

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	await process_frame
	_track()
	_story_track()
	_story_track(true)
	_food_order()
	_order_clock()
	_latest_pin()
	_quit_track()
	_unknown()
	if _problems == 0:
		print("check_map_track: OK")
		quit(0)
	else:
		print("check_map_track: %d problems" % _problems)
		quit(1)


func _place(id: String, group := "kebab") -> Dictionary:
	return Lines.entry(id, group, Lines.Line.CAR, "Stoisko", "Stand", Vector2(10, 20), Color.ORANGE)


func _track() -> void:
	var t := MapTrack.new()
	var intro := {"fs_kebab": 3, "hint_map": 1}
	t.load_from(intro)
	_expect(t.pending == "" and t.tracked == "" and not t.dirty, "a save with no track tracks nothing")
	_expect(t.pin(_place("kebab_573_-284")) and t.tracked == "kebab_573_-284" and t.dirty, "a place pinned is tracked")
	t.save_to(intro)
	_expect(intro.has("track_kebab_573_-284") and intro.has("fs_kebab") and intro.has("hint_map") and not t.dirty,
			"saved as one track_ key, the rest of [intro] untouched (%s)" % [intro])
	_expect(not t.pin(_place("kebab_573_-284")), "the same pin again changes nothing")
	_expect(t.pin(_place("garage", "garage")), "another pin replaces it")
	t.save_to(intro)
	var keys := intro.keys().filter(func(k: String) -> bool: return k.begins_with("track_"))
	_expect(keys == ["track_garage"], "one track key at most (%s)" % [keys])
	_expect(t.pin({}) and t.tracked == "", "the second tap (the pin goes) lets the track go")
	t.save_to(intro)
	_expect(not intro.keys().any(func(k: String) -> bool: return k.begins_with("track_")), "the key is taken away")
	var rival := Lines.entry("rival", "rival", Lines.Line.CAR, "Rywal", "Rival", Vector2(1, 1), Color.RED)
	_expect(not t.pin(rival) and t.tracked == "", "a rival's moving pin is not kept")
	var ride := Lines.entry("ride", "ride", Lines.Line.CAR, "Łuber", "Ride", Vector2.INF, Color.TEAL, "ride")
	_expect(not t.pin(ride), "a request is not kept")
	_expect(MapTrack.clean("kebab 12/3.5") == "kebab_12_3_5", "an id is cleaned for the save (%s)" % MapTrack.clean("kebab 12/3.5"))
	# Saved, then found again.
	var saved := {"track_unknown_garage": 1}
	var u := MapTrack.new()
	u.load_from(saved)
	_expect(u.pending == "unknown_garage" and u.tracked == "unknown_garage", "the save's track waits to be found")
	var offered := [[_place("kebab_1_2")], [MapTrack.entry_of("garage", Vector2(5, 6))]]
	var e := u.resolve(offered)
	_expect(e.get("id", "") == "unknown_garage" and u.pending == "", "found again among the lists (a '?' too)")
	_expect(not u.pin(e) and not u.dirty, "putting it back is no change to save")
	var w := MapTrack.new()
	w.load_from({"track_gone": 1})
	for i in MapTrack.TRIES - 1:
		w.resolve([[_place("other")]])
	_expect(w.pending == "gone", "still waiting before the last try")
	w.resolve([[_place("other")]])
	_expect(w.pending == "", "let go after %d tries" % MapTrack.TRIES)
	var x := MapTrack.new()
	x.load_from({"track_waiting": 1})
	x.pin(_place("kebab_9_9"))
	_expect(x.pending == "" and x.resolve([[_place("waiting")]]).is_empty(), "a pin put meanwhile cancels the wait")


## Track DESKA from the real QUESTS button, then restore it through Main in a fresh session.
func _story_track(replay := false) -> void:
	var main := Main.new()
	main.wallet = Main.Wallet.new()
	main.wallet.persistent = false
	main.wallet.intro = {"tajny": 3, "qdone_tesla": 1}
	var world := Node3D.new()
	main.trend_job = Trend.new()
	main._build_stories(world)
	var stories := QuestBook.story_facts(main.stories.defs, [16.0, 3], main.wallet.intro, main.wallet.jobs)
	var tabs := QuestBook.tabs({"stories": stories})
	var row := QuestBook.find(tabs, "story_padel")
	var pin := {}
	for tab: Dictionary in tabs:
		if tab.key == row[0]:
			for button: Dictionary in tab.items[int(row[1])].buttons:
				if button.key == "map":
					pin = button.entry
	_expect(pin.get("at") == Trend.DESKI_GATE and MapTrack.keepable(pin), "the DESKA map button pins a fixed start")
	main._on_quest_picked(pin)
	if replay:
		main.wallet.intro["qdone_padel"] = 1
		Main.PlayStart.go(main, {"id": "padel", "place": pin})
	var saved := ConfigFile.new()
	_expect(saved.parse(main.wallet._save_config().encode_to_text()) == OK
			and saved.has_section_key("intro", "track_start_padel"), "the pin is in the serialized wallet")
	main.wallet.free()
	main.trend_job.free()
	main.free()
	world.free()

	var reopened := Main.new()
	reopened.wallet = Main.Wallet.new()
	reopened.wallet.persistent = false
	for key: String in saved.get_section_keys("intro"):
		reopened.wallet.intro[key] = saved.get_value("intro", key)
	world = Node3D.new()
	root.add_child(world)
	reopened.hud = Fakes.Hud.new()
	world.add_child(reopened.hud)
	reopened.trend_job = Trend.new()
	reopened._build_stories(world)
	reopened.stories.clock = func() -> Array: return [9.0, 4]
	reopened.tracking.load_from(reopened.wallet.intro)
	reopened._restore_track()
	var expected := pin.merged({"taken": true, "start_story": "padel"}) if replay else pin
	_expect(not pin.is_empty() and reopened.quest_pin == expected and reopened.tracking.pending == "",
			"DESKA restores %s at a different hour" % ("the replay request" if replay else "the plain route"))
	if replay:
		reopened._wire_activity_start_gates()
		reopened.activities.player_world_block = func(_closing: Main.Activity, _air_ok: bool) -> String: return ""
		reopened.stories.vehicle = func() -> Array: return [Vector3(Trend.DESKI_GATE.x, 0.0, Trend.DESKI_GATE.y), 0.0, false]
		reopened.stories.ground = func(_x: float, _z: float) -> float: return 0.0
		reopened.stories.focus = true
		reopened.stories.step()
		_expect(reopened.stories._greeting_replay and reopened.quest_pin.is_empty(), "Kuba greets for a replay and uses its restored START pin")
	reopened.wallet.free()
	reopened.trend_job.free()
	reopened.free()
	world.free()


## A food-order hold belongs to this session, even if the same stand is an available map place.
func _food_order() -> void:
	var stand := _place("kebab_573_-284")
	var order := stand.duplicate()
	order["order"] = true
	var track := MapTrack.new()
	var intro := {}
	track.pin(stand)
	track.save_to(intro)
	var reopened := MapTrack.new()
	reopened.load_from(intro)
	_expect(reopened.resolve([[stand]]) == stand, "a manually tracked stand can still be restored")
	if track.pin(order):
		track.save_to(intro)
	_expect(track.order_on(order), "a session-only food order still holds offers")
	var main := Main.new()
	main.quest_pin = order
	main.tracking.tick(1.0)
	var since := main.tracking._order_ms
	_expect(main._quest_entries()[0].at == order.at and not main._quest_quit_name().is_empty()
			and main.tracking._order_ms == since, "reading NOW does not renew a pickup")
	main._quit_quest()
	_expect(main.quest_pin.is_empty() and not main.tracking.order_on(order), "QUIT clears the pickup and its offer hold")
	# Another run taking the road lets the order go out loud; the kebab counter's own run keeps it.
	var said := Fakes.Hud.new()
	var run := Main.Activity.new()
	var counter := Main.Jobs.new()
	var director := Main.Activities.new(Callable(), Callable(), main._drop_food_pickup.bind(false, true))
	main.hud = said
	main.quest_pin = order
	director._started(counter)
	_expect(main.quest_pin == order and said.toasts.is_empty(), "the order's own kebab run leaves the pickup alone")
	director._started(run)
	_expect(main.quest_pin.is_empty() and said.toasts.size() == 1, "another run cancels the pickup and says so (%s)" % [said.toasts])
	main.hud = null
	run.free()
	counter.free()
	said.free()
	main.quest_pin = order
	main.tracking.tick(Lines.ORDER_HOLD)
	_expect(main._quest_now().is_empty() and main._quest_quit_name().is_empty(), "expired orders have no QUIT")
	main.free()
	reopened.load_from(intro)
	_expect(reopened.resolve([[stand]]).is_empty(), "a taken food order leaves no arrow on restart")
	reopened.load_from({"track_kebab_573_-284": 1})
	_expect(reopened.resolve([[stand]]).is_empty(), "an old stand track may be a food order with a lost hold")


## Paused time is free, and 60 Hz driving still gets the full hold.
func _order_clock() -> void:
	var track := MapTrack.new()
	var order := _place("kebab_clock").merged({"order": true})
	track.pin(order)
	# Main supplies no elapsed play time while the player spends time on a paused screen.
	for second in 400:
		track.tick(0.0)
	_expect(track.order_on(order), "a food order survives 400 paused seconds")
	var frames := roundi((Lines.ORDER_HOLD - 1.0) * 60.0)
	for frame in frames:
		track.tick(1.0 / 60.0)
	_expect(track.order_on(order), "the pickup still holds a second before its gameplay deadline")
	track.tick(1.01)
	_expect(not track.holds_offers(order), "the pickup expires after five minutes of gameplay")


## Exercise the actual setter. Even a temporary pin that changes no save key wins.
func _latest_pin() -> void:
	var main := Main.new()
	var jobs := Main.Jobs.new()
	main.jobs = jobs
	jobs._route = preload("res://scripts/route_line.gd").new(null)
	jobs.next_stand = 0
	var pin := _place("rival", "rival")
	main.quest_pin = pin
	_expect(jobs.next_stand == -1 and main.quest_pin == pin and main.tracking.tracked == "",
			"a moving pin supersedes NEXT even without a save change")
	main.quest_pin = _place("garage", "garage")
	_expect(main.tracking.tracked == "garage", "the latest fixed destination is tracked")
	jobs.next_stand = 1
	main.quest_pin = {}
	_expect(jobs.next_stand == 1, "automatic pin cleanup leaves the new pointer alone")
	jobs._route.to_node(0, Vector2.ONE, PackedFloat32Array([0.0]))
	main._on_quest_picked({})
	_expect(jobs.next_stand == -1 and not jobs._route.active(), "STOP TRACKING clears NEXT and its route")
	jobs.free()
	main.free()


## A manually tracked destination survives both a blocked QUIT and an accepted QUIT.
func _quit_track() -> void:
	var main := Main.new()
	var hud := Fakes.Hud.new()
	var wallet := Main.Wallet.new()
	wallet.persistent = false
	main.hud = hud
	main.wallet = wallet
	var garage := MapTrack.entry_of("garage", Vector2(100, 200))
	main.quest_pin = garage
	var run := Main.Activity.new()
	run.hud = hud
	run._beacon = Node3D.new()
	run.add_child(run._beacon)
	run.phase = Main.Activity.Phase.RUN
	run._card_up = true
	main.activities.add(run)
	main._quit_quest()
	_expect(run.busy() and main.quest_pin == garage and wallet.intro.has("track_unknown_garage"),
			"AS03: a blocked QUIT leaves the saved garage route alone")
	run._card_up = false
	run._target = Vector3(20, 0, 30)
	main._quit_quest()
	_expect(run.idle() and not run.has_target() and main.quest_pin == garage and wallet.intro.has("track_unknown_garage"),
			"AS03: QUIT clears the activity's target and keeps the saved garage route")
	run.free()
	main.free()
	wallet.free()
	hud.free()


func _unknown() -> void:
	var places := {"garage": Vector2(1, 2), "heli": Vector2(3, 4), "race": Vector2(5, 6)}
	var m := MapTrack.unknown_marks({}, places, {})
	_expect(m.size() == 2 and m[0]["group"] == "unknown" and m[0]["layer"] == MapMarkers.Layer.UNKNOWN, "garage and heli only (%d)" % m.size())
	m = MapTrack.unknown_marks({"fs_garage": 12}, places, {})
	_expect(m.size() == 1 and m[0]["key"] == "heli", "a step done: its '?' goes")
	m = MapTrack.unknown_marks({}, places, {"garage": true})
	_expect(m.size() == 1 and m[0]["key"] == "heli", "a place shown otherwise: no '?'")
	m = MapTrack.unknown_marks({}, {"garage": Vector2.INF}, {})
	_expect(m.is_empty(), "no place yet: none")
	for id in MapTrack.PLACED:
		var w := MapTrack.teaser(id)
		_expect(w.size() == 2 and str(w[0]) != "unknown_" + id and str(w[1]) != "unknown_" + id and str(w[0]) != str(w[1]), "teaser %s in both languages: %s" % [id, w])
		_expect(str(w[1]).length() <= 60, "teaser %s is one short line" % id)
	var e := MapTrack.entry_of("heli", Vector2(3, 4))
	_expect(int(e["line"]) == Lines.Line.HELI and e["group"] == "unknown" and e["action"] == "" and MapTrack.keepable(e), "the heli's pin is on the HELI line and keepable")
	_expect(int(MapTrack.entry_of("garage", Vector2(1, 1))["line"]) == Lines.Line.CAR, "the garage's pin is on the car line")
