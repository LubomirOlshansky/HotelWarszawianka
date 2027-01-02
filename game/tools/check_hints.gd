extends SceneTree
## First hour step 6 (docs/design/onboarding-hints.md): the hints in play (hints.gd), the loading
## tips on the title (title.gd) and the spotlight (hud.gd), without the map.
## - the words: every hint in both languages, eight words at most; every tip twelve at most;
## - `decide` on made-up facts: nothing in a chase, a scripted moment or under a card; "stop in the
##   ring" on the way into a ring too fast, twice at most; "reverse" after STALL_HINT s stuck, once;
##   HELI on a roof call by car; the climb pad on the first flight until it is used; "hover low"
##   near the person (the climb pad lit, build 20); the minimap after the first pay, GAP s apart, never once the map was opened;
##   each hint goes when its thing is done or after LIFE s;
## - the save's [intro] round trip, and `done_tags` on a fixture wallet;
## - the title: the tips load, a new one every TIP_EVERY s while the city builds, none after it
##   (the last stays), the done ones last, the line clear of NOWA GRA at the phone's sizes;
## - the DEV page: six taps on the version do nothing, the seventh opens it, then one tap does;
##   our A/B switches are there and on no tab; Max quality shows for everyone;
## - the spotlight on each target at the phone's sizes: its words inside the safe area and off
##   the thing it rings, and gone with `spotlight_off` and `clear_all`.
##   godot --headless --path game --script res://tools/check_hints.gd

const Hints := preload("res://scripts/hints.gd")
const Messages := preload("res://scripts/messages.gd")
const EvTow := preload("res://scripts/ev_tow.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Title := preload("res://scripts/title.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Hud := preload("res://scripts/hud.gd")
const Main := preload("res://scripts/main.gd")
const Missions := preload("res://scripts/missions.gd")
const Wallet := preload("res://scripts/wallet.gd")
const SettingsPanel := preload("res://scripts/settings_panel.gd")
## The A/B switches that live on the DEV page only (the Fable critique's list).
const DEV_KEYS := ["camera", "handling", "zones", "collide", "soft_fences", "chatter", "perf", "camera_view", "time"]
const SCREENS := [Vector2i(2532, 1170), Vector2i(1334, 750), Vector2i(1280, 720), Vector2i(2868, 1320)]

var _problems := 0
var _facts := 0


func _expect(ok: bool, what: String) -> void:
	_facts += 1
	if not ok:
		_problems += 1
		print("FAIL: " + what)


func _initialize() -> void:
	_words()
	_decide()
	_map_coach()
	_save()
	await _title()
	_offer_refusal()
	_camera_migration()
	await _spotlight()
	await _dev()
	if _problems == 0:
		print("check_hints: OK (%d facts: %d hints, %d tips, the rules, the save, the title at %d sizes, the spotlight at %d sizes, the DEV page)" % [
				_facts, Hints.IDS.size(), _tip_count(), SCREENS.size(), SCREENS.size()])
		quit(0)
	else:
		print("check_hints: FAILED (%d of %d facts)" % [_problems, _facts])
		quit(1)


## Refusing Kebabulo's invite still teaches the phone, where he can be called back.
func _offer_refusal() -> void:
	var game := Main.new()
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_vehicle_shown(true)
	game.hud = hud
	game.hints = Hints.new()
	game.wallet = Wallet.new()
	game.wallet.persistent = false
	game.car = Main.Car.new()
	game.missions = Missions.new()
	var t: Node = load("res://scripts/tajny_klient.gd").new()
	game.tajny = t
	t.wallet = game.wallet
	t.hud = hud
	t.dialogue_node = Main.Dialogue.new()
	root.add_child(t.dialogue_node)
	t._beacon = Node3D.new()
	t.add_child(t._beacon)
	_expect(t.ring() and t.phase == Main.Activity.Phase.RING and not t.poster.is_empty(), "AS05: Kebabulo's invite is up")
	hud._call_t = Hud.INVITE_GRACE  # no press counts in its first instant
	_expect(hud.press_card((t.poster["go"] as Array).size()) and t.idle() and t.declines == 1 and hud.messages.declines == 1,
			"AS05: the X on his invite saves an explicit refusal and spaces the next call")
	game._hints_frame(Hints.GAP + 0.2)
	_expect(game.hints.current == "phone", "AS05: the phone tutorial follows the refused invite in free driving")
	t.dialogue_node.free()
	t.free()
	game.car.free()
	game.missions.free()
	game.wallet.free()
	game.free()
	hud.free()


## The legacy card uses a real HUD and Settings file. The same wallet reset used by NOWA GRA
## leaves both answers in place, including when the old file originally had no camera key.
func _camera_migration() -> void:
	var game := Main.new()
	var hud := Hud.new()
	game.hud = hud
	game.car = Main.Car.new()
	game.wallet = Wallet.new()
	game.wallet.persistent = false
	game.wallet.path = "user://check_hints_camera_wallet.cfg"
	game.missions = Missions.new()
	game.tod = Main.TimeOfDay.new()
	game.weather = Main.Weather.new()
	game._started = true
	root.add_child(game.car)
	root.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	hud.allow_view(true)
	hud._relayout()
	var activity := Main.Activity.new()
	game.activities.list.append(activity)
	var path := "user://check_hints_legacy_camera.cfg"
	var road_time := Messages.OFFER_SPACING + Hints.GAP + 0.2
	for answer: int in [0, 1]:
		var cfg := ConfigFile.new()
		cfg.set_value("sound", "music", 0.37)
		if answer == 0:
			cfg.set_value("display", "camera_view", Main.FollowCamera.VIEW_NORMAL)
		cfg.save(path)
		game.settings = Main.Settings.new()
		game.settings.path = path
		game.settings.load_file()
		game.settings.save()  # e.g. an unrelated volume change before the question arrives
		game.settings.load_file()
		game.fcam.set_mode(game.settings.camera_view)
		game.hints = Hints.new()
		game.hints.start_view_hint(game.wallet, true)
		hud.messages.tick(road_time, Messages.FREE, 0.0)
		if answer == 0:
			game.title = Title.new()
			game._hints_frame(0.2)
			_expect(not hud.card_showing(), "the question waits at the title")
			game.title.free()
			game.title = null
			game.first10 = Main.First10.new()
			game.first10.guide = true
			game.first10._running = true
			game._hints_frame(0.2)
			_expect(not hud.card_showing(), "the question waits through the first-ten guide")
			game.first10.free()
			game.first10 = null
			game.flying = true
			game.heli = Main.Heli.new()
			game._hints_frame(0.2)
			_expect(not hud.card_showing(), "the question waits on a flight")
			game.flying = false
			game.heli.free()
			game.heli = null
			game.car.vel.x = Hints.STOP_FAST + 1.0
			game._hints_frame(0.2)
			_expect(not hud.card_showing(), "the question waits at speed, including sideways")
			game.car.vel = Vector3.ZERO
			activity.phase = Main.Activity.Phase.RUN
			game._hints_frame(0.2)
			_expect(not hud.card_showing(), "the question waits during an activity even with no card")
			activity.phase = Main.Activity.Phase.IDLE
			hud.show_card("Race", "", PackedStringArray(["GO"]), UiKit.GOLD)
			hud.own_card(activity)
			game._hints_frame(0.2)
			_expect(hud.card_is(activity), "the question leaves the activity's card alone")
			hud.hide_card()
			hud.messages.tick(road_time, Messages.FREE, 0.0)
		game._hints_frame(0.2)
		_expect(hud.card_is(game.hints) and not hud.showing_view_hint() and not hud.card_button_text(0).is_empty()
				and not hud.card_button_text(1).is_empty(), "a calm drive gets just the two-button question")
		if answer == 0:
			hud.show_call("Friend", "Ready?", UiKit.GOLD)
			hud.own_card(activity)
			game._hints_frame(Hints.GAP)
			_expect(hud.card_is(activity) and hud.call_showing() and game.settings.camera_offer_pending,
					"an incoming call takes the slot and leaves the question pending")
			hud.hide_card()
			hud.messages.tick(road_time, Messages.FREE, 0.0)
			game._hints_frame(road_time)
			_expect(hud.card_is(game.hints), "the unanswered question returns after the call")
			game.car.forward_speed = Hints.STOP_FAST + 1.0
			game._hints_frame(0.2)
			_expect(not hud.card_showing() and game.settings.camera_offer_pending, "speed takes away the unanswered question")
			game.car.forward_speed = 0.0
			hud.messages.tick(road_time, Messages.FREE, 0.0)
			game._hints_frame(road_time)
		var view := Main.FollowCamera.VIEW_HIGH if answer == 0 else Main.FollowCamera.VIEW_NORMAL
		_expect(hud.press_card(answer) and not hud.card_showing() and game.fcam.mode == view, "the answer applies immediately")
		var reloaded := Main.Settings.new()
		reloaded.path = path
		reloaded.load_file()
		_expect(reloaded.camera_view == view and not reloaded.camera_offer_pending and is_equal_approx(reloaded.music, 0.37),
				"restart remembers the answer without changing another setting")
		var before := FileAccess.get_file_as_bytes(path)
		game.wallet.zl = 100
		game.wallet.persistent = true
		game.wallet.flush()
		_expect(game.wallet.start_over() and game.wallet.zl == 0 and FileAccess.get_file_as_bytes(path) == before,
				"NOWA GRA resets the wallet and preserves the settings file")
		game.wallet.persistent = false
		game.settings = Main.Settings.new()
		game.settings.path = path
		game.settings.load_file()
		game.hints = Hints.new()
		game.hints.start_view_hint(game.wallet, true)
		game._hints_frame(0.2)
		_expect(game.settings.camera_view == view and not game.settings.camera_offer_pending and not hud.card_is(game.hints),
				"the next career keeps the answer")
		hud.end_view_hint()
	for scratch: String in [path, game.wallet.path, game.wallet.previous_path()]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))
	for node: Node in [activity, game.car, game.wallet, game.missions, game.tod, game.weather, hud, game]:
		node.free()


func _tip_count() -> int:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(Hints.FILE))
	return ((d as Dictionary).get("tips", []) as Array).size() if d is Dictionary else 0


func _words() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/hints.gd")
	var words_of := source.get_slice("static func words_of", 1).get_slice("\nfunc ", 0)
	_expect(not words_of.contains("FileAccess") and not words_of.contains("JSON.parse"),
			"C26: the map coach reads and parses tips.json on every text lookup")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(Hints.FILE))
	_expect(d is Dictionary, "tips.json parses")
	if not d is Dictionary:
		return
	var hints: Dictionary = (d as Dictionary).get("hints", {})
	for id: String in Hints.IDS + Hints.MAP_IDS:
		_expect(hints.has(id), "hint %s has words" % id)
		var w: Dictionary = hints.get(id, {})
		for lang in ["pl", "en"]:
			var text := str(w.get(lang, ""))
			_expect(text != "" and text.split(" ", false).size() <= 8, "hint %s (%s) is 1 to 8 words: \"%s\"" % [id, lang, text])
		_expect(Hints.TARGETS.has(id) or id in Hints.MAP_IDS, "hint %s has a target" % id)
	var tips: Array = (d as Dictionary).get("tips", [])
	_expect(tips.size() >= 12, "at least 12 tips (%d)" % tips.size())
	var jokes := 0
	for t: Dictionary in tips:
		for lang in ["pl", "en"]:
			var text := str(t.get(lang, ""))
			_expect(text != "" and text.split(" ", false).size() <= 12, "tip (%s) is 1 to 12 words: \"%s\"" % [lang, text])
		if str(t.get("tag", "")) == "":
			jokes += 1
	_expect(jokes * 2 <= tips.size() - jokes, "two game facts or more to each joke (%d jokes of %d)" % [jokes, tips.size()])


## Free driving, nothing going on.
func _free(more := {}) -> Dictionary:
	var f := {"context": Messages.FREE, "card": false, "flying": false, "flew": false, "speed": 10.0, "stalled": 0.0, "in_ring": false,
			"roof_call": false, "heli_shown": true, "climbed": false, "land_near": false, "earned": false, "map_open": false}
	f.merge(more, true)
	return f


## A HUD that shows its coach only when `shown` is set (the messages director may drop a request).
class StubHud extends RefCounted:
	var shown := false
	var asked := ""
	var other := ""  # another cue's words in the one slot
	func spotlight(_t: String, w: String, _life := 7.0) -> void:
		asked = w
	func spotlight_target() -> String:
		return "car" if shown or other != "" else ""
	func spotlight_words() -> String:
		return other if other != "" else (asked if shown else "")
	func spotlight_off() -> void:
		shown = false


## Hunt 14 Dec C15/D05: a coach the director drops (a moving gap) must not use up the hint's TIMES.
func _dropped_coach() -> void:
	var h := Hints.new()
	var hud := StubHud.new()
	var f := _free({"context": Messages.QUEST, "in_ring": true, "speed": 12.0})
	h.tick(0.2, _free({"context": Messages.QUEST}), hud)
	var id := h.tick(0.2, f, hud)
	_expect(id != "" and int(h.seen.get(id, 0)) == 0, "a requested coach is not counted before it is on screen")
	for i in 30:
		h.tick(0.2, f, hud)
	_expect(int(h.seen.get(id, 0)) == 0 and h.current != id, "a coach dropped before it showed is taken back, still unseen")
	var h2 := Hints.new()
	var hud2 := StubHud.new()
	h2.tick(0.2, _free({"context": Messages.QUEST}), hud2)
	var id2 := h2.tick(0.2, f, hud2)
	hud2.shown = true
	h2.tick(0.2, f, hud2)
	_expect(id2 != "" and int(h2.seen.get(id2, 0)) == 1, "a coach that shows is counted once")
	var h3 := Hints.new()
	var hud3 := StubHud.new()
	h3.tick(0.2, _free({"context": Messages.QUEST}), hud3)
	var id3 := h3.tick(0.2, f, hud3)
	hud3.other = "Request a helicopter rescue in QUESTS."
	h3.tick(0.2, f, hud3)
	_expect(id3 != "" and int(h3.seen.get(id3, 0)) == 0, "another cue on screen does not count as the hint")


func _decide() -> void:
	_dropped_coach()
	var road := Hints.new()
	var road_hud := StubHud.new()
	var ready := _free({"street_record":true, "street_record_running":true})
	_expect(road.tick(Hints.GAP, ready, road_hud) == "street_record" and not road.seen.has("street_record"),
			"road hint counts only after placement")
	road_hud.shown = true
	road.tick(0.2, _free({"street_record_running":true}), road_hud)
	_expect(road.current == "street_record", "the visible road hint keeps its slot during the attempt")
	road.tick(0.2, _free(), road_hud)
	_expect(road.current == "", "ending the attempt clears the road hint")
	var intro := {}
	road.save_to(intro)
	var loaded := Hints.new()
	loaded.load_from(intro)
	_expect(loaded.seen.get("street_record") == 1 and loaded.tick(Hints.GAP, ready, null) == "", "road hint survives reload")
	loaded.load_from({"tips_off":1})
	_expect(loaded.tick(Hints.GAP, ready, null) == "", "SKIP TIPS suppresses the road hint")
	var h := Hints.new()
	# Nothing in a chase or a scripted moment, nor under a card.
	for ctx in [Messages.CHASE, Messages.FOCUS]:
		_expect(h.tick(0.2, _free({"context": ctx, "in_ring": true, "speed": 12.0}), null) == "", "no hint in context %d" % ctx)
	_expect(h.tick(0.2, _free({"card": true, "stalled": 5.0}), null) == "", "no hint under a card")
	# The ring: on the way in too fast, during a job (QUEST); twice at most.
	h.tick(0.2, _free({"context": Messages.QUEST}), null)
	_expect(h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 12.0}), null) == "stop", "stop on the way into a ring at 43 km/h")
	_expect(h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 12.0}), null) == "" and h.current == "stop", "the stop hint stays while the car is fast in the ring")
	h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 0.5}), null)
	_expect(h.current == "", "the stop hint goes once the car stands")
	h.tick(0.2, _free({"context": Messages.QUEST}), null)
	_expect(h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 8.0}), null) == "stop", "stop the second time")
	h.tick(0.2, _free({"context": Messages.QUEST}), null)
	h.tick(0.2, _free({"context": Messages.QUEST}), null)
	_expect(h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 8.0}), null) == "", "no stop hint the third time")
	_expect(h.tick(0.2, _free({"context": Messages.QUEST, "in_ring": true, "speed": 3.0}), null) == "", "no stop hint for a slow car")
	# SKIP TIPS (onboarding phase 2, 13 Dec): a save that skipped them gets no hint and no map coach mark.
	h = Hints.new()
	h.load_from({"tips_off": 1})
	_expect(h.tick(0.2, _free({"stalled": 5.0}), null) == "" and h.decide_map({"has_book": true, "has_story": true}) == "",
			"no hint and no map coach mark after SKIP TIPS")
	# Pause → JAK GRAĆ? (13 Dec): tips back on lets hints come again; POWTÓRZ WSKAZÓWKI shows a seen one once more.
	var th := TipsHud.new()
	th.tips_off = false
	_expect(h.tick(0.2, _free({"stalled": 5.0}), th) == "reverse" and not h.skipped, "tips back on: hints come again")
	h.tick(0.2, _free(), th)
	h.tick(0.2, _free({"stalled": 5.0}), th)
	_expect(h.current == "", "a seen hint does not come twice")
	h.tick(0.2, _free(), th)
	th.tips_replay = true
	_expect(h.tick(0.2, _free({"stalled": 5.0}), th) == "reverse" and not th.tips_replay, "POWTÓRZ WSKAZÓWKI: the seen hint once more, the ask cleared")
	# Codex review 13 Dec #7: a replay holds after a relaunch, though the hint has not come again yet.
	var kept := {"hint_reverse": 1, "hint_map": 1}
	var hr := Hints.new()
	hr.load_from(kept)
	th.tips_replay = true
	hr.tick(0.2, _free(), th)
	hr.save_to(kept)
	hr = Hints.new()
	hr.load_from(kept)
	_expect(int(hr.seen.get("reverse", 0)) == 0 and not hr.did.has("map") and not Hints.done_tags(FakeIntro.new(kept)).has("map"),
			"a replay is saved: its counters back to 0 after a relaunch (%s)" % [kept])
	th.free()
	# P5 (13 Dec): after a call turned down, the phone once, in a free moment; gone when it opens.
	h = Hints.new()
	_expect(h.tick(0.2, _free({"declined": true, "phone_shown": false}), null) == "", "no phone hint while the phone is not on screen")
	var eligible := _free({"declined": true, "phone_shown": true})
	_expect(h.tick(Hints.GAP - 1.0, eligible, null) == "", "the phone hint waits for twenty eligible seconds")
	_expect(h.tick(60.0, _free({"declined": true, "phone_shown": true, "card": true}), null) == "", "a card freezes the phone hint delay")
	_expect(h.tick(1.0, eligible, null) == "phone", "one phone spotlight after the free delay")
	h.tick(0.2, _free({"declined": true, "phone_shown": true, "phone_open": true}), null)
	_expect(h.current == "" and h.did.has("phoned"), "the phone hint goes when the phone opens, and is done for good")
	var ph := {}
	var hp := Hints.new()
	hp.tick(Hints.GAP, eligible, null)
	hp.save_to(ph)
	hp = Hints.new()
	hp.load_from(ph)
	_expect(not hp.did.has("phoned") and int(hp.seen.get("phone", 0)) == 1, "the phone hint seen is not the phone opened (%s)" % [ph])
	_expect(hp.tick(600.0, eligible, null) == "", "an already seen phone spotlight stays spent after restart")
	h._since = Hints.GAP
	_expect(h.tick(0.2, _free({"declined": true, "phone_shown": true}), null) == "", "never again once the phone was opened")
	# Stuck: hold BRAKE to reverse, once, after STALL_HINT s.
	h = Hints.new()
	_expect(h.tick(0.2, _free({"stalled": Hints.STALL_HINT - 0.5}), null) == "", "no reverse hint before %.0f s" % Hints.STALL_HINT)
	_expect(h.tick(0.2, _free({"stalled": Hints.STALL_HINT}), null) == "reverse", "reverse after %.0f s stuck" % Hints.STALL_HINT)
	h.tick(0.2, _free({"stalled": 0.0}), null)
	_expect(h.current == "", "the reverse hint goes once the car moves")
	_expect(h.tick(0.2, _free({"stalled": 6.0}), null) == "", "the reverse hint shows once")
	# A roof call by car: HELI, once; gone at take-off.
	h = Hints.new()
	_expect(h.tick(0.2, _free({"roof_call": true, "heli_shown": false}), null) == "", "no HELI hint while the chip is hidden")
	_expect(h.tick(0.2, _free({"roof_call": true}), null) == "heli", "HELI on a roof call by car")
	h.tick(0.2, _free({"roof_call": true, "flying": true, "flew": true, "climbed": true}), null)
	_expect(h.current == "", "the HELI hint goes at the take-off")
	_expect(h.did.has("flown"), "the flight is noted")
	# Bartek's TESŁO (story chapter 3): HELI before his call to a player who never flew, once;
	# not to one who has flown, not in a job; and while his run waits on the ground.
	h = Hints.new()
	_expect(h.tick(0.2, _free({"tesla_next": true, "heli_shown": false}), null) == "", "no TESŁO hint while the chip is hidden")
	_expect(h.tick(0.2, _free({"tesla_next": true, "context": Messages.QUEST}), null) == "", "no TESŁO hint during a job")
	_expect(h.tick(0.2, _free({"tesla_next": true}), null) == "tesla" and h.words("tesla") != "", "TESŁO: the HELI chip before chapter 3")
	_expect(Hints.TARGETS.get("tesla", "") == "heli", "the TESŁO hint rings the HELI chip")
	h.tick(0.2, _free({"tesla_next": true, "flying": true}), null)
	_expect(h.current != "tesla", "the TESŁO hint goes at the take-off (the climb pad may follow)")
	h.tick(0.2, _free({"tesla_next": true, "flying": true, "flew": true, "climbed": true}), null)
	_expect(h.tick(0.2, _free({"tow_call": true}), null) == "", "the TESŁO hint shows once")
	h = Hints.new()
	h.did["flown"] = 1
	_expect(h.tick(0.2, _free({"tesla_next": true}), null) == "", "no TESŁO hint to a player who has flown")
	_expect(h.tick(0.2, _free({"tow_call": true, "context": Messages.QUEST}), null) == "tesla", "TESŁO: HELI while his run waits on the ground")
	_expect(EvTow.STORY_ID in StoryArc.ids(), "Bartek's questline is a story chapter")
	var arc := {}
	for id in StoryArc.ids():
		if id == EvTow.STORY_ID:
			break
		arc[StoryArc.DONE_KEY + id] = 1
	_expect(EvTow.story_next(arc, {}) and not EvTow.story_next({}, {}), "his chapter is next once the two before it are done")
	# The first flight: the climb pad until it is used; then "land" near the person.
	h = Hints.new()
	_expect(h.tick(0.2, _free({"flying": true}), null) == "fly", "hanging still on the first flight: how to fly on")
	# The borrowed flight flew on with the stick let go; the player's own hovers, and the hint says it.
	var fly_words := h.words("fly").to_lower()
	_expect(fly_words.contains("hover") or fly_words.contains("zawis"), "the first flight says letting go hovers: %s" % fly_words)
	_expect(h.tick(0.2, _free({"flying": true, "flew": true}), null) == "climb", "then the climb pad, once it moves")
	h.tick(0.2, _free({"flying": true, "flew": true, "climbed": true}), null)
	_expect(h.current == "", "the climb hint goes once the pad is used")
	_expect(h.tick(0.2, _free({"flying": true}), null) == "", "the climb hint shows once")
	_expect(h.tick(0.2, _free({"flying": true, "flew": true, "land_near": true}), null) == "land", "land by the person, near")
	h.tick(0.2, _free({"flying": true, "land_near": false}), null)
	_expect(h.current == "", "the land hint goes at the pick-up")
	# Build 20 (Astra B-10): a roof pick-up is a low hover, not a landing (a roof refuses CAR), so the
	# hint lights the ▲ ▼ pad and never says to land.
	_expect(Hints.TARGETS["land"] == "climb", "the rescue hint lights the climb pad, not CAR")
	var tips: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/tips.json"))
	var land: Dictionary = tips["hints"]["land"]
	_expect(not String(land["en"]).to_lower().begins_with("land") and not String(land["pl"]).to_lower().contains("wyląd"),
			"the rescue hint asks for a hover, not a landing (%s)" % land["en"])
	# The minimap: after the first pay, in free driving, GAP s after the last hint; never once the
	# map was opened; gone when it opens.
	h = Hints.new()
	_expect(h.tick(0.2, _free(), null) == "", "no minimap hint before any pay")
	_expect(h.tick(0.2, _free({"earned": true, "context": Messages.QUEST}), null) == "", "no minimap hint during a job")
	_expect(h.tick(0.2, _free({"earned": true, "invited": true}), null) == "", "no minimap hint while Kebabulo's job is offered")
	_expect(h.tick(0.2, _free({"earned": true}), null) == "minimap", "the minimap after the first pay")
	h.tick(0.2, _free({"earned": true, "map_open": true}), null)
	_expect(h.current == "" and h.did.has("map"), "the minimap hint goes when the map opens")
	h = Hints.new()
	h.tick(0.2, _free({"stalled": 4.0}), null)  # reverse
	h.tick(0.2, _free(), null)
	_expect(h.tick(0.2, _free({"earned": true}), null) == "", "the minimap hint waits %.0f s after another" % Hints.GAP)
	for i in int(Hints.GAP / 0.2) + 1:
		h.tick(0.2, _free(), null)
	_expect(h.tick(0.2, _free({"earned": true}), null) == "minimap", "the minimap hint after %.0f s" % Hints.GAP)
	h = Hints.new()
	h.tick(0.2, _free({"map_open": true}), null)
	_expect(h.tick(0.2, _free({"earned": true}), null) == "", "no minimap hint once the map was opened")
	# The minimap also after MINIMAP_DRIVE_S s of free driving with no pay yet; never in FOCUS or
	# under a card; twice at most.
	h = Hints.new()
	_expect(h.decide(_free({"drive_s": Hints.MINIMAP_DRIVE_S - 1.0})) == "", "no minimap hint at 59 s of driving")
	_expect(h.decide(_free({"drive_s": Hints.MINIMAP_DRIVE_S})) == "minimap", "the minimap hint at 60 s of free driving, unpaid")
	_expect(h.decide(_free({"drive_s": 90.0, "context": Messages.FOCUS})) == "", "no minimap hint in FOCUS at 90 s")
	_expect(h.decide(_free({"drive_s": 90.0, "card": true})) == "", "no minimap hint under a card at 90 s")
	_expect(h.decide(_free({"drive_s": 90.0, "map_open": true, "context": Messages.CHASE})) == "", "no minimap hint in a chase at 90 s")
	h = Hints.new()
	var ticks := int(Hints.MINIMAP_DRIVE_S / 0.2)
	var got := ""
	for i in ticks - 2:
		got = h.tick(0.2, _free({"driving": true}), null)
	_expect(got == "", "tick: no minimap hint just before 60 s of driving")
	for i in 6:
		got = h.tick(0.2, _free({"driving": true}), null)
		if got != "":
			break
	_expect(got == "minimap", "tick sums the driving: the minimap hint at 60 s")
	h = Hints.new()
	for i in ticks + 5:
		h.tick(0.2, _free({"driving": true, "context": Messages.QUEST}), null)
	_expect(h.current == "" and h.shown_log.is_empty(), "a job's driving does not count towards the minimap hint")
	h = Hints.new()
	h.seen["minimap"] = 1
	_expect(h.decide(_free({"earned": true})) == "minimap", "the minimap hint shows a second time if the map stayed shut")
	h.seen["minimap"] = 2
	_expect(h.decide(_free({"earned": true})) == "", "the minimap hint shows twice at most")
	# A hint goes after LIFE s, and at once when a chase begins.
	h = Hints.new()
	h.tick(0.2, _free({"stalled": 4.0}), null)
	for i in int(Hints.LIFE / 0.2) + 1:
		h.tick(0.2, _free({"stalled": 4.0}), null)
	_expect(h.current == "", "a hint goes after %.0f s" % Hints.LIFE)
	h = Hints.new()
	h.tick(0.2, _free({"flying": true}), null)
	h.tick(0.2, _free({"flying": true, "context": Messages.CHASE}), null)
	_expect(h.current == "", "a hint goes when a chase begins")


## The full map's coach marks (2026-11-17: QUESTS, a friend's dot, the hold): one at a time, in
## order, each gone when its thing is done, once, none over the QUESTS screen, the save keys, the replay.
func _map_coach() -> void:
	var h := Hints.new()
	var all := {"has_book": true, "has_story": true}
	_expect(h.decide_map({"has_book": true, "has_story": true, "screen": true}) == "", "no coach mark over the QUESTS screen")
	_expect(h.decide_map({"has_book": false, "has_story": false}) == "map_hold", "no QUESTS and no friend's dot: only the hold")
	_expect(h.map_tick(0.1, all) == "map_quests", "the first coach mark: the QUESTS button")
	_expect(h.map_tick(0.1, all) == "map_quests", "it stays until QUESTS is opened")
	_expect(h.map_tick(0.1, {"has_book": true, "has_story": true, "did_quests": true}) == "map_pin", "QUESTS opened: a friend's dot comes next")
	_expect(h.map_tick(0.1, {"has_book": true, "has_story": true, "did_pin": true}) == "map_hold", "a dot tapped: the hold comes next")
	_expect(h.map_tick(0.1, {"has_book": true, "has_story": true, "did_hold": true}) == "", "held: none left")
	_expect(h.dirty and int(h.seen.get("map_quests", 0)) == 1 and int(h.seen.get("map_pin", 0)) == 1, "each shown once is counted")
	h.map_reset()
	_expect(h.map_tick(0.1, all) == "", "never again once all three were shown")
	var intro := {}
	h.save_to(intro)
	_expect(intro.has("hint_map_quests") and intro.has("hint_map_hold") and intro.has("hint_map_pin"), "the [intro] keys of the coach marks: %s" % intro)
	var back := Hints.new()
	back.load_from(intro)
	_expect(back.map_tick(0.1, all) == "", "a loaded save does not coach again")
	# The QUESTS screen coming up takes the mark down.
	h = Hints.new()
	h.map_tick(0.1, all)
	_expect(h.map_tick(0.1, {"has_book": true, "has_story": true, "screen": true}) == "", "the QUESTS screen up: no coach mark")
	# A mark nobody did gives way after COACH_LIFE s.
	h = Hints.new()
	h.map_tick(0.1, all)
	var after := ""
	for i in int(Hints.COACH_LIFE / 0.5) + 2:
		after = h.map_tick(0.5, all)
	_expect(after == "map_pin", "an ignored coach mark gives way after %.0f s (%s)" % [Hints.COACH_LIFE, after])
	# The "?": every mark again, once each, the save untouched.
	var played: Array[String] = []
	var rf := {"has_book": true, "has_story": true, "replay": true, "did_quests": true, "did_hold": true, "did_pin": true}
	back.dirty = false
	for i in 8:
		var id := back.map_tick(0.1, rf)
		if id != "" and not id in played:
			played.append(id)
	_expect(played == ["map_quests", "map_pin", "map_hold"], "the replay plays all three in order (%s)" % [played])
	_expect(not back.dirty, "a replay does not touch the save")
	_expect(back.map_tick(0.1, rf) == "", "the replay ends after the third")


func _save() -> void:
	var h := Hints.new()
	h.tick(0.2, _free({"stalled": 4.0, "map_open": true}), null)
	_expect(h.dirty, "a hint shown marks the save dirty")
	var intro := {}
	h.save_to(intro)
	_expect(not h.dirty and int(intro.get("hint_reverse", 0)) == 1 and intro.has("hint_map"), "the [intro] keys: %s" % intro)
	var back := Hints.new()
	back.load_from(intro)
	_expect(back.tick(0.2, _free({"stalled": 4.0}), null) == "", "a loaded save does not show the reverse hint again")
	_expect(back.did.has("map"), "a loaded save remembers the map")
	var w := Wallet.new()
	w.persistent = false
	_expect(Hints.done_tags(w).is_empty(), "a fresh wallet has done nothing")
	w.intro = intro
	w.ladder = {"halina": 1}
	var tags := Hints.done_tags(w)
	_expect(tags.has("map") and tags.has("raced") and not tags.has("flown"), "done_tags: %s" % tags)
	w.free()


func _title() -> void:
	for screen: Vector2i in SCREENS:
		var vp := SubViewport.new()
		vp.size = screen
		vp.disable_3d = true
		root.add_child(vp)
		var t: CanvasLayer = Title.new()
		vp.add_child(t)
		await process_frame
		var tag := "title %dx%d" % [screen.x, screen.y]
		_expect(t.tips.size() >= 12, "%s: the tips load (%d)" % [tag, t.tips.size()])
		var first: String = t.tip_text()
		_expect(first != "", "%s: a tip shows while the city builds" % tag)
		t._process(Title.TIP_EVERY + 0.1)
		_expect(t.tip_text() != first, "%s: a new tip after %.0f s" % [tag, Title.TIP_EVERY])
		# The widest tip stays clear of NOWA GRA in the corner.
		var widest := 0.0
		for i in t.tips.size():
			t.next_tip()
			var l := t.get("_tip") as Label
			var w := ThemeDB.fallback_font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			widest = maxf(widest, w)
			var nb := (t.get("_new_btn") as Control)
			var words := Rect2(l.position.x + (l.size.x - w) * 0.5, l.position.y, w, l.size.y)
			var corner := Rect2(nb.position, nb.size)
			_expect(not words.intersects(corner), "%s: the tip \"%s\" runs under NOWA GRA" % [tag, l.text])
			_expect(l.get_theme_font_size("font_size") >= 10, "%s: the tip \"%s\" at %d px" % [tag, l.text, l.get_theme_font_size("font_size")])
		# Design system v2 (13 Dec): every tip has its topic (F 13 Dec: no picture), its words at
		# T_META or more inside the card; the card, the bar and NOWA GRA keep apart and on screen; the
		# bar is a 44 pt target or more; a tap on the card shows the next tip and never starts the game.
		var pt: float = t.get("_pt")
		for i in t.tips.size():
			var tip: Dictionary = t.tips[i]
			_expect((tip.get("kind", []) as Array).size() == 2, "%s: tip %d has a topic" % [tag, i])
			t.next_tip()
			var lt := t.get("_tip") as Label
			_expect(lt.get_theme_font_size("font_size") >= UiKit.px(UiKit.T_META, pt), "%s: the tip \"%s\" under 14 pt" % [tag, lt.text])
		var card := (t.get("_card") as Control).get_global_rect()
		var bar := (t.get("_go") as Control).get_global_rect()
		var view := Rect2(Vector2.ZERO, Vector2(screen))
		_expect(view.encloses(card) and view.encloses(bar) and not card.intersects(bar), "%s: card %s and bar %s apart, on screen" % [tag, card, bar])
		_expect(bar.size.y >= UiKit.HIT_MIN * pt - 0.5, "%s: the bar is %.0f pt tall" % [tag, bar.size.y / pt])
		# F 2026-12-26: the bar says what is loading. Every phase has its words, and they fit beside the aside.
		for ph: String in t.PHASES:
			t.phase_name = ph
			for waits: bool in [false, true]:
				t.queued = waits
				t._shown = 0.995
				t._set_prompt()
				_expect(t.stage_text() != "" and t._prompt.autowrap_mode == TextServer.AUTOWRAP_OFF
						and t._prompt.get_rect().end.x <= t._aside.position.x, "%s: phase %s: '%s' and '%s' fit the bar" % [tag, ph, t._prompt.text, t._aside.text])
		t.phase_name = ""
		t.queued = false
		t._set_prompt()
		var before: String = t.tip_text()
		t._input(_tap(card.get_center()))
		_expect(t.tip_text() != before and not t.queued, "%s: a tap on the card shows the next tip and keeps no start" % tag)
		t._input(_tap(bar.get_center()))
		_expect(t.queued, "%s: a tap while it loads is kept" % tag)
		t._input(_tap(bar.get_center()))
		_expect(not t.queued, "%s: a second tap on the bar takes it back" % tag)
		# UI review 13 Dec (02): the engine's copy of a touch (emulated mouse/touch) is not a second tap.
		var copy := _tap(bar.get_center())
		copy.device = InputEvent.DEVICE_ID_EMULATION
		t._input(copy)
		_expect(not t.queued, "%s: an emulated copy of a tap queued a start" % tag)
		# (01) a wheel turn is not a click; (03) N while loading queues nothing.
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		wheel.position = bar.get_center()
		t._input(wheel)
		var n := InputEventKey.new()
		n.keycode = KEY_N
		n.pressed = true
		t._input(n)
		_expect(not t.queued, "%s: a wheel turn or N while loading queued a start" % tag)
		# Done tags last.
		t.set_done(PackedStringArray(["flown", "raced"]))
		var order: Array = t.tips
		var seen_done := false
		var ok := true
		for i in range(1, order.size()):
			var is_done: bool = str(order[i].get("tag", "")) in ["flown", "raced"]
			if seen_done and not is_done:
				ok = false
			seen_done = seen_done or is_done
		_expect(ok, "%s: the tips about things done come last" % tag)
		# Ready: the last tip stays.
		t.set_ready()
		var last: String = t.tip_text()
		t._process(Title.TIP_EVERY * 2.0)
		_expect(t.tip_text() == last and last != "", "%s: the last tip stays under TAP TO DRIVE" % tag)
		vp.queue_free()
		await process_frame


func _spotlight() -> void:
	for screen: Vector2i in SCREENS:
		var vp := SubViewport.new()
		vp.size = screen
		vp.disable_3d = true
		root.add_child(vp)
		var hud: CanvasLayer = Hud.new()
		vp.add_child(hud)
		hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
		await process_frame
		var safe: Rect2 = hud.safe_rect()
		var wallet := Wallet.new()
		wallet.persistent = false
		wallet.session[Wallet.SEEN_AT] = 1
		var returning := Hints.new()
		returning.start_view_hint(wallet, true)
		hud.tips_off = true
		_expect(not returning.show_view(wallet, hud, true), "hidden button never acknowledges the hint")
		hud.allow_view(true)
		hud._relayout()
		_expect(not returning.show_view(wallet, hud, false), "wait for safe driving")
		_expect(returning.show_view(wallet, hud, true), "returning even with tips off")
		await process_frame
		_expect(not wallet.keep.has(Hints.VIEW_KEY) and hud.showing_view_hint() and safe.encloses(hud._view_plate.get_rect()),
				"callout is visible before acknowledgement at %s" % screen)
		for i in 35:
			hud._frame(0.2)
			returning.show_view(wallet, hud, true)
		_expect(not wallet.keep.has(Hints.VIEW_KEY) and hud.showing_view_hint() and wallet.keep.get(Hints.VIEW_DRIVES) == 1,
				"seven visible seconds keep the hint up and count one drive, never an acknowledgement")
		hud.allow_view(false)
		hud.allow_view(true)
		hud._relayout()
		returning.show_view(wallet, hud, true)
		returning.show_view(wallet, hud, true)
		_expect(wallet.keep.get(Hints.VIEW_DRIVES) == 1, "a temporary owner returning the HUD isn't a new drive")
		for drive in range(2, Hints.MAX_VIEW_DRIVES + 1):
			hud.end_view_hint()
			returning.start_view_hint(wallet, true)
			_expect(returning.show_view(wallet, hud, true), "the introduction retries on drive %d" % drive)
			returning.show_view(wallet, hud, true)
		hud.end_view_hint()
		returning.start_view_hint(wallet, true)
		_expect(not returning.show_view(wallet, hud, true) and not wallet.keep.has(Hints.VIEW_KEY),
				"the drive limit retires the callout without marking it acknowledged")
		wallet.keep.erase(Hints.VIEW_DRIVES)
		returning.start_view_hint(wallet, true)
		for i in ceili(Hints.VIEW_LIFE) + 2:  # 3 min of it held the other driving hints back (1 Jan)
			returning.show_view(wallet, hud, true, 1.0)
			if i == 5:  # a card hides it for a while: the time it had is not given back
				hud.end_view_hint()
		_expect(not hud.showing_view_hint() and not returning.show_view(wallet, hud, true) and not wallet.keep.has(Hints.VIEW_KEY),
				"unanswered, the introduction leaves the road to the other hints until the next drive")
		returning.start_view_hint(wallet, true)
		returning.show_view(wallet, hud, true)
		var close: Button = hud._view_close
		_expect(close.is_visible_in_tree() and hud._view_plate.get_global_rect().encloses(close.get_global_rect())
				and hud._over_panel(close.get_global_rect().get_center()), "dismissal is visible and excluded from steering")
		hud.view_dismissed.connect(returning.acknowledge_view.bind(wallet), CONNECT_ONE_SHOT)
		for down in [true, false]:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = down
			click.position = close.get_global_rect().get_center()
			vp.push_input(click, true)
		_expect(wallet.keep.has(Hints.VIEW_KEY) and not hud.showing_view_hint(), "closing the introduction acknowledges it")
		returning.start_view_hint(wallet, true)
		_expect(not returning.show_view(wallet, hud, true), "a dismissed callout never repeats")
		hud.allow_view(false)
		hud.tips_off = false
		wallet.free()
		var words := "Trzymaj HAMULEC, żeby cofnąć i jeszcze"
		for target in ["minimap", "heli", "climb", "brake", "car"]:
			hud.set_flying(target == "climb")
			hud.spotlight(target, words)
			await process_frame
			var tag := "spotlight %s at %dx%d" % [target, screen.x, screen.y]
			var r: Rect2 = hud.spotlight_target_rect()
			var label: Rect2 = hud.spotlight_label_rect()
			_expect(r.has_area(), "%s: the target is on screen" % tag)
			_expect(safe.grow(1.0).encloses(label), "%s: the words %s inside the safe area %s" % [tag, label, safe])
			if target != "car":
				_expect(not label.intersects(r.grow(-2.0)), "%s: the words %s cover the target %s" % [tag, label, r])
			_expect(hud.spotlight_target() == target and hud.spotlight_words() == words, "%s: up" % tag)
		hud.spotlight_off()
		_expect(hud.spotlight_target() == "", "spotlight_off takes it down")
		hud.spotlight("car", words, 1.0)
		hud._process(1.2)
		_expect(hud.spotlight_target() == "", "the spotlight goes by itself after its life")
		hud.spotlight("minimap", words)
		hud.clear_all()
		_expect(hud.spotlight_target() == "", "clear_all takes the spotlight down")
		vp.queue_free()
		await process_frame


func _dev() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var panel: Control = SettingsPanel.new()
	panel.pt = 3.0
	vp.add_child(panel)
	panel.open({"controls": 1, "follow": true, "traffic": 1, "quality": 0, "auto": "High", "master": 1.0, "music": 1.0,
			"effects": 1.0, "fps": 0, "weather": 0, "time": 0})
	await process_frame
	var exp: Button = panel._groups["quality"][SettingsPanel.QUALITY.size() - 1]
	_expect(exp.visible, "Max quality (was Experimental) shows for everyone (perf thread, F 2026-11-20)")
	_expect(str(panel._subtitle.text).ends_with(SettingsPanel.version()), "DEV: the version under the title (%s)" % panel._subtitle.text)
	for i in SettingsPanel.DEV_TAPS - 1:
		_expect(not panel.dev_tap(), "DEV: tap %d does not open it" % (i + 1))
	_expect(panel.dev_tap() and panel._tab == SettingsPanel.DEV_PAGE, "DEV: the seventh tap opens it")
	_expect(exp.visible, "Max quality still shows once DEV opened")
	var dev_page: Control = panel._pages[SettingsPanel.DEV_PAGE]
	for key: String in DEV_KEYS:
		var b: Button = panel._groups[key][0]
		_expect(dev_page.is_ancestor_of(b), "DEV: %s is on the DEV page" % key)
		for t: Array in SettingsPanel.TABS:
			if t[1] != "dev":
				_expect(not panel._pages[SettingsPanel.page_of(t[1])].is_ancestor_of(b), "DEV: %s is not on tab %s" % [key, t[1]])
	_expect(dev_page.is_ancestor_of(dev_page.find_child("bench", true, false)), "DEV: TEST is on the DEV page")
	panel.set_page("game")
	_expect(panel.dev_tap() and panel._tab == SettingsPanel.DEV_PAGE, "DEV: one tap opens it again in the same run")
	# Settings redesign step 4: the quality presets are a view over quality, fps and image.
	var asked := []
	panel.changed.connect(func(k: String, v: Variant) -> void: asked.append([k, v]))
	_expect(panel._chosen("preset") == 0, "presets: Auto, 60 fps, Piksel lights Auto (lit %d)" % panel._chosen("preset"))
	(panel._groups["preset"][1] as Button).pressed.emit()
	_expect(asked == [["quality", 1], ["fps", 1]] and panel._chosen("preset") == 1,
			"presets: Bateria sets Low and 30 fps and stays lit (asked %s, lit %d)" % [asked, panel._chosen("preset")])
	(panel._groups["quality"][3] as Button).pressed.emit()
	_expect(panel._chosen("preset") == SettingsPanel.PRESET.size() - 1, "presets: a level of one's own lights WŁASNE")
	(panel._groups["preset"][SettingsPanel.PRESET.size() - 1] as Button).pressed.emit()
	_expect(panel.page() == "advanced" and panel._chosen("preset") == SettingsPanel.PRESET.size() - 1,
			"presets: WŁASNE opens ZAAWANSOWANE and stays lit (page %s)" % panel.page())
	_expect(SettingsPanel.TABS[panel._tab_button(panel._tab)][1] == "picture", "presets: ZAAWANSOWANE keeps OBRAZ lit")
	(panel._groups["preset"][2] as Button).pressed.emit()
	_expect(panel._chosen("quality") == 4 and panel._chosen("fps") == 0 and panel._chosen("image") == 0 and panel._chosen("preset") == 2,
			"presets: Najlepsza is Ultra, 60 fps, Piksel")
	# Step 5: PRZYWRÓĆ DOMYŚLNE asks first, then asks main.gd for the defaults; every default names a row.
	asked.clear()
	var restore := panel.find_child("defaults", true, false) as Button
	restore.pressed.emit()
	_expect(asked.is_empty(), "defaults: the first tap only asks (asked %s)" % [asked])
	restore.pressed.emit()
	_expect(asked == [["defaults", 1]], "defaults: the second tap restores (asked %s)" % [asked])
	for k: String in (preload("res://scripts/settings.gd").new()).player_defaults():
		_expect(panel._groups.has(k) or panel._bars.has(k) or panel._stepbars.has(k), "defaults: %s is a settings row" % k)
	vp.queue_free()
	await process_frame
	# --settings-tab=tips and =dev ask for a page past the tabs before the panel is built (main.gd's
	# start): the panel must open on that page, not on the last tab.
	for page: int in [SettingsPanel.TIPS_PAGE, SettingsPanel.DEV_PAGE]:
		var early := SubViewport.new()
		early.size = Vector2i(2532, 1170)
		early.disable_3d = true
		root.add_child(early)
		var p2: Control = SettingsPanel.new()
		p2.pt = 3.0
		p2.set_tab(page)
		early.add_child(p2)
		p2.open({"controls": 1, "follow": true, "traffic": 1, "quality": 0, "auto": "High", "master": 1.0, "music": 1.0,
				"effects": 1.0, "fps": 0, "weather": 0, "time": 0})
		await process_frame
		_expect(p2._tab == page and p2._pages[page].visible, "DEV: page %d asked for before the build opens on it" % page)
		if page == SettingsPanel.DEV_PAGE:
			_expect(p2.dev_on and p2._groups["quality"][SettingsPanel.QUALITY.size() - 1].visible, "DEV: asked for before the build, DEV is on")
		early.queue_free()
		await process_frame


## A finger down at `at`.
static func _tap(at: Vector2) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = at
	return e


## The two fields hints.gd reads from hud.gd's tips (13 Dec), and the spotlight calls it makes.
class TipsHud extends Object:
	var tips_off := false
	var tips_replay := false
	var _on := ""
	var _words := ""
	func spotlight_words() -> String:
		return _words if _on != "" else ""
	func spotlight(t: String, w: String, _l := 7.0) -> void:
		_words = w
		_on = t  # shown at once (hints.gd counts a hint once it is on screen, hunt 14 Dec)
	func spotlight_off() -> void:
		_on = ""
	func spotlight_target() -> String:
		return _on


## A wallet's intro alone, for `Hints.done_tags`.
class FakeIntro extends RefCounted:
	var intro: Dictionary
	func _init(d: Dictionary) -> void:
		intro = d
