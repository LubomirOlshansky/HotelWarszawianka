extends SceneTree
## The boat race "Wiślana Szprotka" (boat_race.gd, boat.gd, docs/design/boat-race.md). Checks that:
## - game/data/boat_race.json (tools/boat_course.py) loads: the line runs MIN_LEN m or more down the
##   river, every ring stands in open water (its centre SHORE_MIN m from a bank, both ends of its
##   opening in the water) in order down the line, the finish is last;
## - the boat (boat.gd) gets up to speed on open water within PULL_S s, turns, and a bank pushes it
##   back instead of letting it through;
## - a race with all four boats driven by the rivals' driver (the player's boat too, as on
##   autopilot) ends with every boat finished or out inside RACE_MAX s, the player's careful boat
##   with at most CAREFUL_MISSES misses inside the expected time, the times spread (they are not one boat four times);
## - the course has 2+ jump ramps in open water and the boats take them (2026-11-08);
## - three misses put the player out (ODPADASZ!), JESZCZE RAZ starts the grid again, WYJDŹ ends it;
## - roadside assistance returns the boat to the grid or its last passed ring, even after a miss;
## - the free ride (F 2026-11-07): three boats moored in open water, clear of each other; each one
##   picked on the marina card goes out, gets away from the pontoon at full throttle without the
##   rivals or the rings, ✕ ends the ride and it is back at its mooring; and they feel different:
##   the offshore fastest, the jet ski quickest off the line and steering only on the gas, the turn
##   rates jet ski > electric > offshore;
## - the race's dialogue lines exist in Polish and English for every rival's situations;
## - the play (the activity kit, TD-1): a fresh race on a rig of its own, played through the kit's
##   frame: Szymek's clock and the call, the way to the pontoon, the grid, the race, out and the
##   finish, the pill and the marina's card, the free rides, the meeting, the straight ways in and
##   the script's dice (a mirror RNG), each fact one `_ok`; the dice again frame by frame through a
##   whole race on the race's own driver (`_p_race_dice`), and what the deliberate breaks of the
##   move found unwatched (`_p_breaks`: the cards' words in both languages, the shirt, the stage's
##   clock, the car's spot kept, the wake, a rival pushed off something solid).
##   godot --headless --path game --script res://tools/check_boat_race.gd --quit-after 1200 -- --nosave

const BoatRace := preload("res://scripts/boat_race.gd")
const V2 := preload("res://scripts/boat_race_v2.gd")
const Hud := preload("res://scripts/hud.gd")
const Main := preload("res://scripts/main.gd")
const Rivals := preload("res://scripts/rivals.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Boat := preload("res://scripts/boat.gd")
const BoatStreaks := preload("res://scripts/boat_streaks.gd")
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Access := preload("res://scripts/access.gd")

const MIN_LEN := 2800.0
const SHORE_MIN := 14.0
const PULL_S := 6.0
const RACE_MAX := 320.0
const PLAYER_TIME := Vector2(60.0, 150.0)  # 2026-11-10: boats ~1.9x faster (was 130-230)
const CAREFUL_MISSES := 1
const SITUATIONS := ["start", "pass", "passed", "miss", "out", "bump", "finish", "duck"]
const STEP := 1.0 / 60.0
const V1_BASE_SEED := 1
# From the "v1 baseline:" line of this probe run on origin/main e00aada (2026-12-20): v2 must not move v1.
# Recorded again 2026-12-23 with the same v1 code, on the course laid along the rebuilt bank by the Syrenka.
const V1_BASE_TIME := 84.321716
const V1_BASE_ORDER: Array[int] = [14, 22, 30, 38, 46, 60, 80, 88, 96, 104, 112, 120, 128, 136, 144, 152, 160, 168, 176, 184, 199, 222, 230, 238, 246, 254, 270, 288, 296, 304, 314]


## The map's water from water.bin's shore channel; flat ground.
class WaterMap extends Fakes.FlatMap:
	var _r := PackedByteArray()
	var _w := 0
	var _h := 0
	var _x0 := 0.0
	var _z0 := 0.0
	var _px := 2.0

	func load_water() -> bool:
		if not FileAccess.file_exists("res://map/water.bin"):
			return false
		var b := FileAccess.get_file_as_bytes("res://map/water.bin")
		_w = b.decode_u32(0)
		_h = b.decode_u32(4)
		_x0 = b.decode_float(8)
		_z0 = b.decode_float(12)
		_px = b.decode_float(16)
		var img := Image.create_from_data(_w, _h, false, Image.FORMAT_RGBA8, b.slice(20, 20 + _w * _h * 4))
		img.convert(Image.FORMAT_R8)
		_r = img.get_data()
		return true

	func shore_distance(x: float, z: float) -> float:
		var fx := (x - _x0) / _px - 0.5
		var fz := (z - _z0) / _px - 0.5
		var i := floori(fx)
		var j := floori(fz)
		if i < 0 or j < 0 or i >= _w - 1 or j >= _h - 1:
			return 0.0
		var k := j * _w + i
		var u := fx - i
		var near := lerpf(_r[k], _r[k + 1], u)
		var far := lerpf(_r[k + _w], _r[k + _w + 1], u)
		return lerpf(near, far, fz - j) * 0.25

	func terrain_height(_x: float, _z: float) -> float:
		return 0.0

	func ground_height(_x: float, _z: float) -> float:
		return 0.0


## The play's own map: the water and the bank at different heights (the race's target stands at
## the water's, the pontoon's ring on the bank's).
class PlayMap extends WaterMap:
	func terrain_height(_x: float, _z: float) -> float:
		return -2.0

	func ground_height(_x: float, _z: float) -> float:
		return 1.5


## The roadside path with no city colliders or lane graph on the race rig.
class RoadsideMain extends Main:
	func _free_car_spot(p: Vector3, _yaw: float) -> Vector3:
		return p


## Observe successful player crossings without altering the race's simulation.
class BaselineRace extends BoatRace:
	var ring_order: Array[int] = []

	func _check_rings(k: int, dt := 0.0) -> void:
		var previous := _last_passed_ring
		super._check_rings(k, dt)
		if k == 0 and _last_passed_ring != previous:
			ring_order.append(int(rings[_last_passed_ring]["i"]))


var _fails: Array[String] = []


class MarinaSelection extends BoatRace:
	var selected := -1

	func _card_pressed(index: int) -> void:
		selected = index


func _initialize() -> void:
	var map := WaterMap.new()
	root.add_child(map)
	if not map.load_water():
		print("check_boat_race: SKIP (no game/map/water.bin)")
		quit(0)
		return
	_course(map)
	_boat(map)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	_v1_baseline(map, hud)
	var race := _race(map, hud)
	_fail_path(race, hud)
	_free(race, map)
	await _skip_after_again(map)
	await _skip_after_again(map, true)
	_lines()
	await _play(map)
	await _check_marina_pad()
	if _fails.is_empty():
		print("check_boat_race: OK (the play: %d checks)" % _plays)
		quit(0)
	else:
		for f in _fails:
			print("check_boat_race: FAIL ", f)
		quit(1)


func _fail(s: String) -> void:
	_fails.append(s)


func _check_marina_pad() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	var race := MarinaSelection.new()
	race.hud = hud
	race.phase = Activity.Phase.RUN
	var right := InputEventJoypadButton.new()
	right.button_index = JOY_BUTTON_DPAD_RIGHT
	right.pressed = true
	var choices: int = BoatRace.FLEET.size() + 1
	for index in choices:
		race.selected = -1
		race._show_marina()
		await process_frame  # the HUD places the card before it accepts pad input
		# A confirms the HUD's selection. Wrap to the first choice from the last one.
		for step in (choices if index == 0 else index):
			hud._card_pad_input(right)
		if not hud.press_card_selection() or race.selected != index:
			_fail("marina: D-pad and confirm could not select choice %d" % (index + 1))
	race.free()
	hud.free()


func _course(map: WaterMap) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BoatRace.COURSE))
	var line: Array = data["line"]
	var length := 0.0
	for i in range(1, line.size()):
		length += Vector2(line[i][0], line[i][1]).distance_to(Vector2(line[i - 1][0], line[i - 1][1]))
	if length < MIN_LEN:
		_fail("the course is %.0f m, under %.0f" % [length, MIN_LEN])
	var rings: Array = data["rings"]
	var last := -1
	for k in rings.size():
		var g: Dictionary = rings[k]
		var c := Vector2(g["x"], g["z"])
		if map.shore_distance(c.x, c.y) < SHORE_MIN * (0.6 if bool(g["finish"]) else 1.0):
			_fail("ring %d at %s is %.1f m from the bank" % [k, c, map.shore_distance(c.x, c.y)])
		var yaw := float(g["yaw"])
		var across := Vector2(cos(yaw), -sin(yaw))
		for s: float in [-1.0, 1.0]:
			var e := c + across * s * float(g["w"]) * 0.5
			if map.shore_distance(e.x, e.y) < 2.0:
				_fail("ring %d's end at %s is on the bank" % [k, e])
		if int(g["i"]) <= last:
			_fail("ring %d is not further down the line than the one before" % k)
		last = int(g["i"])
		if bool(g["finish"]) != (k == rings.size() - 1):
			_fail("ring %d: the finish must be the last ring" % k)
	print("check_boat_race: course %.0f m, %d rings" % [length, rings.size()])


func _boat(map: WaterMap) -> void:
	var b := Boat.new()
	root.add_child(b)
	b.setup(Boat.Kind.RUNABOUT, Boat.runabout_mesh(Color.ORANGE, Color.TAN, Color.WHITE, Color.BLACK), null)
	b.shore = map.shore_distance
	# Open water by the course's start, heading downstream.
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BoatRace.COURSE))
	var p := Vector2(data["line"][30][0], data["line"][30][1])
	var f := Vector2(data["flow"][0], data["flow"][1])
	b.place(p, atan2(f.x, f.y))
	b.throttle = 1.0
	var t := 0.0
	while t < PULL_S and b.forward_speed() < 0.8 * b.top():
		b.step(STEP)
		t += STEP
	if b.forward_speed() < 0.8 * b.top():
		_fail("the runabout reaches only %.1f m/s in %.0f s" % [b.forward_speed(), PULL_S])
	var yaw0: float = b.yaw
	b.steer = 1.0
	for i in 60:
		b.step(STEP)
	if absf(wrapf(b.yaw - yaw0, -PI, PI)) < 0.6:
		_fail("the runabout turns only %.2f rad in a second at speed" % absf(b.yaw - yaw0))
	# Straight at the bank: it must stay in the water.
	b.place(p, atan2(f.x, f.y) + PI * 0.5)
	b.throttle = 1.0
	b.steer = 0.0
	var worst := 99.0
	for i in 60 * 20:
		b.step(STEP)
		worst = minf(worst, map.shore_distance(b.pos.x, b.pos.y))
	if worst < 1.0:
		_fail("the runabout got %.1f m from the shore line (through the bank)" % worst)
	# Pinned nose-first against that bank at full throttle: it must still turn off it (the
	# rudder's contact bite), not sit there until the player reverses.
	var yaw1: float = b.yaw
	b.steer = 1.0
	for i in 60 * 3:
		b.step(STEP)
	if absf(wrapf(b.yaw - yaw1, -PI, PI)) < 0.8:
		_fail("the runabout pinned on a bank turns only %.2f rad in 3 s" % absf(wrapf(b.yaw - yaw1, -PI, PI)))
	# A bank scrapes, it does not stop (F 2026-11-26): half a second along a bank keeps most of the speed.
	b.place(p, 0.0)
	b.vel = Vector2(0.0, 30.0)
	b._contact = 0.0
	var v0 := b.vel.length()
	for i in 30:
		b._dt = STEP
		b._hit(Vector2(1.0, 0.0), true)
	if b.vel.length() < v0 * 0.6:
		_fail("half a second along a bank leaves only %.0f%% of the speed" % (100.0 * b.vel.length() / v0))
	# At the same X/Z separation, a hull above the other boat has no contact.
	var other := Boat.new()
	b.others.assign([other])
	other.pos = p
	b.pos = p + Vector2(0.5, 0.0)
	b.y = 2.0
	b.vel = Vector2(-5.0, 0.0)
	var before := b.pos
	b._boats()
	if b.pos != before or b.vel != Vector2(-5.0, 0.0):
		_fail("B-14 an airborne boat is pushed by the hull below it")
	b.pos = before
	b.y = other.y
	b._boats()
	if b.pos == before:
		_fail("overlapping boats at the same height still collide")
	other.free()
	b.queue_free()


func _v1_baseline(map: WaterMap, hud: Fakes.Hud) -> void:
	var race := BaselineRace.new()
	race.hud = hud
	race.map = map
	race.rng_seed = V1_BASE_SEED
	race.autopilot = true
	race.seen = func(_p: Vector3) -> bool: return false
	root.add_child(race)
	race.setup(map)
	race.board()
	for frame in roundi(RACE_MAX / STEP):
		if race.stage != BoatRace.Stage.COUNTDOWN and race.stage != BoatRace.Stage.RACE:
			break
		race._process(STEP)
	var time := float(race.last_result().get("time", -1.0))
	print("v1 baseline: %.6f %s" % [time, str(race.ring_order)])
	if race.stage != BoatRace.Stage.DONE or time <= 0.0:
		_fail("the fixed-seed v1 baseline did not finish")
	elif V1_BASE_TIME < 0.0 or V1_BASE_ORDER.is_empty():
		_fail("fill V1_BASE_TIME and V1_BASE_ORDER with the probe output from origin/main")
	else:
		if absf(time - V1_BASE_TIME) > 0.05:
			_fail("v1 baseline time %.6f differs from %.6f by more than 0.05 s" % [time, V1_BASE_TIME])
		if race.ring_order != V1_BASE_ORDER:
			_fail("v1 baseline ring order differs from %s" % str(V1_BASE_ORDER))
	race.finish("quit")
	race.free()


func _make_race(map: WaterMap, hud: CanvasLayer, v2 := false) -> Node:
	var race := BoatRace.new()
	race.v2 = v2
	race.hud = hud
	race.map = map
	race.autopilot = true
	race.log_on = OS.get_environment("BOAT_DEBUG") != ""
	# A fixed seed: the rivals' aims, mistakes and stunts are the same every run (the game randomises).
	# BOAT_SEED=n tries another; 12 seeds passed on 2026-11-12 (rings 24 m wide).
	race.rng_seed = int(OS.get_environment("BOAT_SEED")) if OS.get_environment("BOAT_SEED") != "" else 1
	race.seen = func(_p: Vector3) -> bool: return false
	root.add_child(race)
	race.setup(map)
	return race


func _race(map: WaterMap, hud: Fakes.Hud) -> Node:
	var race := _make_race(map, hud)
	race.board()
	_ok(not race.v2 and race.v2_states.is_empty() and not race.v2_camera(), "the classic race starts without the behind-boat camera")
	var t := 0.0
	var stuck_t := 0.0
	var last_li := 0.0
	while t < RACE_MAX and race.stage in [BoatRace.Stage.COUNTDOWN, BoatRace.Stage.RACE]:
		race._process(STEP)
		t += STEP
		var li: float = race.racers[0]["li"]
		stuck_t = 0.0 if li > last_li + 0.05 else stuck_t + STEP
		last_li = maxf(last_li, li)
		if stuck_t > 8.0:
			_fail("the player's boat is stuck at %s (line %.1f)" % [race.boats[0].pos, li])
			break
	# Let the rest come in.
	var extra := 0.0
	while extra < 120.0 and race.stage == BoatRace.Stage.DONE:
		var all := true
		for r: Dictionary in race.racers:
			all = all and (bool(r["finished"]) or bool(r["out"]))
		if all:
			break
		race._t = 0.0  # the autopilot's WYJDŹ waits
		race._process(STEP)
		extra += STEP
		if OS.get_environment("BOAT_DEBUG") != "" and int(extra * 60) % 120 == 0:
			var zb: Node3D = race.boats[2]
			print("dbg %.0f pos %s yaw %.2f v %.1f next %d steer %.2f thr %.1f" % [extra, zb.pos, zb.yaw, zb.forward_speed(), race.racers[2]["next"], zb.steer, zb.throttle])
	var res: Dictionary = race.last_result()
	if res.is_empty():
		_fail("the race did not finish in %.0f s (stage %d, line %.1f)" % [RACE_MAX, race.stage, race.racers[0]["li"]])
		return race
	# The arcade pass: the autopilot rocket-starts and burns a full tank on a straight.
	print("check_boat_race: arcade: %d nitro burns, %d of %d sprats, %d bank hugs" % [race.nitro_burns, race.sprats, race.crates.size(), race.hugs])
	if race.nitro_burns < 1:
		_fail("the autopilot never burnt the nitro")
	var times: Array[String] = []
	var spread := []
	for k in race.racers.size():
		var r: Dictionary = race.racers[k]
		times.append("%s %s (%d misses)" % [r["name"], ("%.1f s" % float(r["time"])) if bool(r["finished"]) else ("OUT" if bool(r["out"]) else "at line %.0f" % float(r["li"])), int(r["misses"])])
		if bool(r["finished"]):
			spread.append(float(r["time"]))
		elif not bool(r["out"]):
			_fail("%s neither finished nor dropped out" % r["name"])
	print("check_boat_race: race %s; player %d." % [", ".join(times), int(res["place"])])
	# The pack runs close since the slipstream and the bank slalom (2026-11-08): keeping clear of
	# a boat alongside costs the careful driver a ring now and then, never two.
	if int(res["misses"]) > CAREFUL_MISSES:
		_fail("the careful driver missed %d rings" % int(res["misses"]))
	if race.ramps.size() < 2:
		_fail("only %d jump ramps on the course" % race.ramps.size())
	for rp: Dictionary in race.ramps:
		if map.shore_distance(float(rp["x"]), float(rp["z"])) < SHORE_MIN:
			_fail("the ramp at %.0f, %.0f is by the bank" % [float(rp["x"]), float(rp["z"])])
	if race.jumps == 0:
		_fail("nobody jumped a ramp")
	if float(res["time"]) < PLAYER_TIME.x or float(res["time"]) > PLAYER_TIME.y:
		_fail("the player's time %.1f s is outside %s" % [float(res["time"]), PLAYER_TIME])
	if spread.size() >= 2 and float(spread.max()) - float(spread.min()) < 1.0:
		_fail("the boats finish within a second of each other: %s" % [spread])
	return race


func _fail_path(race: Node, hud: Fakes.Hud) -> void:
	race.autopilot = false
	hud.press(0)
	# The player's boat goes flat out straight down the middle, never aiming for a ring.
	var t := 0.0
	while t < 120.0 and race.stage in [BoatRace.Stage.COUNTDOWN, BoatRace.Stage.RACE]:
		var b: Node3D = race.boats[0]
		var li := clampi(int(race.racers[0]["li"]) + 6, 0, race.line.size() - 1)
		var to: Vector2 = race.line[li] - b.pos
		b.target_dir = Vector3(to.x, 0.0, to.y).normalized()
		b.throttle = 1.0
		race._process(STEP)
		t += STEP
	if race.stage != BoatRace.Stage.OUT:
		_fail("three misses did not put the player out (stage %d, misses %d)" % [race.stage, int(race.racers[0]["misses"])])
		return
	if not hud.card.begins_with("ODPADASZ"):
		_fail("no ODPADASZ card (card: %s)" % hud.card)
	hud.press(0)
	if race.stage != BoatRace.Stage.COUNTDOWN:
		_fail("JESZCZE RAZ did not start the grid again")
	hud.abort_pressed.emit()
	if race.phase != Activity.Phase.IDLE or race.boating():
		_fail("WYJDŹ did not end the race")


func _skip_after_again(map: WaterMap, v2 := false) -> void:
	var hud := Hud.new()
	root.add_child(hud)
	await process_frame  # the HUD builds its cards in _ready
	var career := Wallet.new()
	career.persistent = false
	for id: String in QuestBook.StoryArc.ids():
		if id != "boat":
			QuestBook.mark_done(career.intro, id)
	var story := StoryQuests.new()
	story.wallet = career
	story.hud = hud
	var race := _make_race(map, hud, v2) as BoatRace
	race.set_process(false)
	race.autopilot = false
	race.wallet = career
	race.invites = {"boat": ["Szprotka", "Sprat"]}
	story.add({"id": "boat", "call": race.ring})
	race.board()
	for round_number in StoryQuests.BOAT_FAILURES:
		race.stage = BoatRace.Stage.RACE
		for ring in BoatRace.MISSES:
			race._miss(0, ring)
		race._out()  # repeated detection after elimination contributes nothing
		if int(career.intro.get("qfail_boat", 0)) != round_number + 1:
			_fail("one elimination must count as one unsuccessful round")
		if round_number < StoryQuests.BOAT_FAILURES - 1:
			hud.press_card(0)  # AGAIN, inside the same activity
	if hud._card_buttons.get_child_count() != 3:
		_fail("the third unsuccessful round must offer retry, quit and skip")
	else:
		await process_frame
		if not _pad_skip(hud):
			_fail("CH-02 the elimination card must let the D-pad reach SKIP")
		hud.press_card(0)
		if QuestBook.StoryArc.is_skipped("boat", career.intro) or race.stage != BoatRace.Stage.OUT:
			_fail("BACK on the skip confirmation must restore the elimination")
		await process_frame
		_ok(_pad_skip(hud), "CH-02 the restored elimination card still takes the D-pad")
		var main: Main
		if v2:
			main = Main.new()
			main.boat_race = race
			race.v2_camera_reset.connect(main.boat_camera_reset)
			main.fcam.lead = Vector3.FORWARD * 12.0
		hud.press_card(1)
		if v2:
			_ok(not race.v2_camera(main.flying) and main.fcam.lead == Vector3.ZERO
					and race.v2_states.is_empty() and race._streaks == null and not race.nitro_on,
					"v2 story skip: cleanup releases the overlay, tanks, nitro and camera")
			main.free()
		if not QuestBook.StoryArc.is_skipped("boat", career.intro) or not race.idle() or race.boating() \
				or career.zl != 0 or career.respect != 0 or not career.jobs.is_empty():
			_fail("confirmed skip must restore the vehicle and clear the finale without a payout")
	race.free()
	story.free()
	career.free()
	hud.free()


func _pad_skip(hud: Hud) -> bool:
	var down := InputEventJoypadButton.new()
	down.button_index = JOY_BUTTON_DPAD_DOWN
	down.pressed = true
	return hud._card_pad_input(down) and hud._card_pad_input(down) and hud.press_card_selection()


func _free(race: Node, map: WaterMap) -> void:
	var n: int = BoatRace.FLEET.size()
	if n != 3 or race.fleet.size() != n:
		_fail("the marina has %d boats, not 3" % race.fleet.size())
		return
	for i in n:
		var m: Vector2 = BoatRace.fleet_spot(i)
		if map.shore_distance(m.x, m.y) < float(race.fleet[i].spec["r"]) + 0.8:
			_fail("%s's mooring %s is %.1f m from the bank" % [BoatRace.FLEET[i]["name"], m, map.shore_distance(m.x, m.y)])
		for k in range(i + 1, n):
			if m.distance_to(BoatRace.fleet_spot(k)) < float(race.fleet[i].spec["r"]) + float(race.fleet[k].spec["r"]):
				_fail("the moorings of %s and %s overlap" % [BoatRace.FLEET[i]["name"], BoatRace.FLEET[k]["name"]])
	var stats := []
	for i in n:
		race._marina_card()
		if race.stage != BoatRace.Stage.MENU:
			_fail("the pill did not open the marina card")
		race.hud.press(i)
		var name: String = BoatRace.FLEET[i]["name"]
		if race.stage != BoatRace.Stage.FREE or not race.boating() or race.player != race.fleet[i]:
			_fail("picking %s did not start its free ride (stage %d)" % [name, race.stage])
			return
		var b: Node3D = race.fleet[i]
		var m: Vector2 = BoatRace.fleet_spot(i)
		# Full throttle, bow to the river: out past the pontoon and up on the plane, then on down
		# the middle of the river (the course's line) so the turns below are in open water.
		b.throttle = 1.0
		var t := 0.0
		var best := 0.0
		var t10 := -1.0
		while t < 14.0:
			if t > 3.0:
				var li := clampi(race.line.size() / 6, 0, race.line.size() - 1)
				var to: Vector2 = race.line[li] - b.pos
				b.target_dir = Vector3(to.x, 0.0, to.y).normalized()
			race._process(STEP)
			t += STEP
			best = maxf(best, b.forward_speed())
			if t10 < 0.0 and b.forward_speed() >= 10.0:
				t10 = t
		var gone: float = b.pos.distance_to(m)
		if gone < 60.0:
			_fail("%s got only %.0f m from its mooring in 14 s (stuck by the pontoon?)" % [name, gone])
		# The turn at speed with the gas on, then coasting with the wheel over.
		b.target_dir = Vector3.ZERO
		b.throttle = 1.0
		var y0: float = b.yaw
		b.steer = 1.0
		for f in 60:
			race._process(STEP)
		var turn_gas := absf(wrapf(b.yaw - y0, -PI, PI))
		b.throttle = 0.0
		for f in 30:
			race._process(STEP)
		var y1: float = b.yaw
		for f in 30:
			race._process(STEP)
		var turn_coast := absf(wrapf(b.yaw - y1, -PI, PI)) * 2.0
		stats.append({"best": best, "t10": t10, "gas": turn_gas, "coast": turn_coast})
		print("check_boat_race: free ride %s: %.0f m out, top %.1f m/s, 10 m/s in %.1f s, turn %.2f rad/s on gas, %.2f coasting" % [name, gone, best, t10, turn_gas, turn_coast])
		for k in race.boats.size():
			if race.boats[k].visible:
				_fail("a race boat is out during the free ride")
		if i == FLEET_PIN:
			_pin(race, b, m)
		race.hud.abort_pressed.emit()
		if race.phase != Activity.Phase.IDLE or race.boating() or race.player == race.fleet[i]:
			_fail("✕ did not end the free ride in %s" % name)
		if race.fleet[i].pos.distance_to(m) > 0.5 or not race.fleet[i].visible:
			_fail("%s is not back at its mooring" % name)
	# Their own physics: the offshore is the fastest, the jet ski the quickest off the line and the
	# only one that hardly turns off the gas, the electric quicker to 10 m/s than the heavy offshore.
	var sk: Dictionary = stats[0]
	var el: Dictionary = stats[1]
	var of: Dictionary = stats[2]
	if not (float(of["best"]) > float(sk["best"]) + 3.0 and float(of["best"]) > float(el["best"]) + 3.0):
		_fail("the offshore is not clearly the fastest (%.1f vs %.1f, %.1f)" % [of["best"], sk["best"], el["best"]])
	if not (float(sk["t10"]) < float(el["t10"]) and float(el["t10"]) < float(of["t10"])):
		_fail("off the line: jet ski %.1f s, electric %.1f s, offshore %.1f s to 10 m/s (want that order)" % [sk["t10"], el["t10"], of["t10"]])
	if not (float(sk["coast"]) < 0.5 * float(sk["gas"])):
		_fail("the jet ski turns %.2f rad/s off the gas (jet steering wants under half of %.2f)" % [sk["coast"], sk["gas"]])
	if not (float(of["gas"]) < float(el["gas"]) and float(el["gas"]) < float(sk["gas"])):
		_fail("turn rates on the gas: jet ski %.2f, electric %.2f, offshore %.2f (want that order)" % [sk["gas"], el["gas"], of["gas"]])


## The long offshore nosed into the bank at full throttle, wheel straight: it must not sit pinned
## there (the pin push-off in boat.gd; Autopilot found it stuck 12 s on 2026-11-07).
const FLEET_PIN := 2


func _pin(race: Node, b: Node3D, m: Vector2) -> void:
	var to: Vector2 = BoatRace.CAR_SPOT - m
	b.place(m, atan2(to.x, to.y))
	b.target_dir = Vector3.ZERO
	b.steer = 0.0
	b.throttle = 1.0
	var still := 0.0
	var worst := 0.0
	for f in int(8.0 / STEP):
		race._process(STEP)
		still = still + STEP if b.vel.length() < 0.5 else 0.0
		worst = maxf(worst, still)
	b.throttle = 0.0
	print("check_boat_race: pinned on the bank at most %.1f s" % worst)
	if worst > 2.5:
		_fail("%s sat pinned on the bank for %.1f s at full throttle" % [BoatRace.FLEET[FLEET_PIN]["name"], worst])


func _lines() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var group: Array = data.get("boat_race", [])
	for rv: Dictionary in BoatRace.RIVALS:
		for s: String in SITUATIONS:
			var tag := "%s_%s" % [rv["tag"], s]
			var n := 0
			for l: Array in group:
				if l.size() > 2 and l[2] is Dictionary and str(l[2].get("only", "")) == tag:
					n += 1
					if str(l[0]).strip_edges() == "" or str(l[1]).strip_edges() == "":
						_fail("a %s line lacks Polish or English" % tag)
			if n == 0:
				_fail("no boat_race line for %s" % tag)


# --- the play -----------------------------------------------------------------------------------
# A fresh race on a rig of its own (the kit's director, a second activity to ask it about, the
# stand-in HUD, wallet and dialogue from fakes.gd), played one frame at a time through
# `_process`, the player pressing what a player presses: a card's button (`hud.press`), the ✕
# (`hud.abort_pressed`), the pill (`hud.context_pressed`).

var _plays := 0
var _pm: PlayMap
var _pw: Node3D
var _r: Node
var _h: Fakes.Hud
var _car: Node3D
var _wallet: Fakes.Wallet
var _dlg: Fakes.Dialogue
var _dir: Activities
var _other: Node
var _kmh := 0.0
var _flying := false
var _hour := 12.0
var _world_free := true
var _nb := 0
var _nl := 0


func _ok(cond: bool, what: String) -> void:
	_plays += 1
	if not cond:
		_fail("the play: " + what)


## A fresh race, its hud, wallet, dialogue, car and director; the car far away, idle, noon.
func _rig(seed_value := 5, v2 := false) -> void:
	if _pw != null:
		_pw.free()
	_pw = Node3D.new()
	root.add_child(_pw)
	_h = Fakes.Hud.new()
	_wallet = Fakes.Wallet.new()
	_dlg = Fakes.Dialogue.new()
	_car = Node3D.new()
	for n: Node in [_h, _wallet, _dlg, _car]:
		_pw.add_child(n)
	_kmh = 0.0
	_flying = false
	_hour = 12.0
	_world_free = true
	_nb = 0
	_nl = 0
	_far()
	_r = BoatRace.new()
	_r.v2 = v2
	_r.hud = _h
	_r.dialogue = _dlg
	_r.wallet = _wallet
	_r.map = _pm
	_r.car = _car
	_r.log_on = OS.get_environment("BOAT_DEBUG") != ""
	_r.rng_seed = seed_value
	_r.vehicle = func() -> Array: return [_car.global_position, _kmh, _flying]
	_r.clock = func() -> float: return _hour
	_r.seen = func(_p: Vector3) -> bool: return false
	_pw.add_child(_r)
	_r.setup(_pw)
	_r.boarded.connect(func() -> void: _nb += 1)
	_r.left_boat.connect(func() -> void: _nl += 1)
	_dir = Activities.new()
	_dir.world_free = func() -> bool: return _world_free
	_dir.add(_r)
	_other = Activity.new()
	_other.hud = _h
	_other.map = _pm
	_other.vehicle = _r.vehicle
	_pw.add_child(_other)
	_other.setup(_pw)
	_dir.add(_other)


func _far() -> void:
	_car.global_position = Vector3(600.0, 1.5, 600.0)
	_kmh = 0.0
	_flying = false


## The car at the pontoon's car spot plus `off` metres.
func _at(off: Vector2, kmh := 0.0, flying := false) -> void:
	_car.global_position = Vector3(BoatRace.CAR_SPOT.x + off.x, 1.5, BoatRace.CAR_SPOT.y + off.y)
	_kmh = kmh
	_flying = flying


func _fr(seconds: float, steer := false) -> void:
	for i in roundi(seconds / STEP):
		if steer:
			_steer()
		_r._process(STEP)


## The player's boat flat out down the middle, never aiming for a ring (as `_fail_path`).
func _steer() -> void:
	var b: Node3D = _r.boats[0]
	var li := clampi(int(_r.racers[0]["li"]) + 6, 0, _r.line.size() - 1) if not _r.racers.is_empty() else 0
	var to: Vector2 = _r.line[li] - b.pos
	b.target_dir = Vector3(to.x, 0.0, to.y).normalized()
	b.throttle = 1.0


func _afloat() -> bool:
	return _r.phase == Activity.Phase.RUN and _r.stage in [BoatRace.Stage.COUNTDOWN, BoatRace.Stage.RACE]


## Three misses from the grid (the stage becomes OUT); false if it did not come.
func _to_out() -> bool:
	var t := 0.0
	while t < 120.0 and _afloat():
		_steer()
		_r._process(STEP)
		t += STEP
	return _r.stage == BoatRace.Stage.OUT


## The race's own driver takes the player's boat to the line (the stage becomes DONE).
func _to_done() -> bool:
	_r.autopilot = true
	var t := 0.0
	while t < RACE_MAX and _afloat():
		_r._process(STEP)
		t += STEP
	_r.autopilot = false
	return _r.stage == BoatRace.Stage.DONE


func _toast(text: String) -> bool:
	for t in _h.toasts:
		if text in t:
			return true
	return false


func _gap() -> float:
	return float(_r._next_call) - float(_r._session)


func _idle() -> bool:
	return _r.phase == Activity.Phase.IDLE and _r.stage == BoatRace.Stage.NONE


## The call taken and the offer taken, far from the pontoon: the way.
func _start_way() -> void:
	_r.ring()
	_h.press(0)
	_h.press(0)


func _visible_boats() -> int:
	var n := 0
	for b: Node3D in _r.boats:
		if b.visible:
			n += 1
	return n


func _nothing_up(what: String) -> void:
	_ok(_h.card == "" and _h.status == "" and _h.banner == "", "%s: no card, status line or banner up" % what)
	_ok(_visible_boats() == 0 and not _r._barge.visible and _h.mini_dots == 0, "%s: boats and barge away, no minimap dots" % what)
	var rings_up := 0
	for mi: MeshInstance3D in _r._ring_nodes:
		if mi.visible:
			rings_up += 1
	_ok(rings_up == 0, "%s: no ring left standing" % what)
	_ok(not _r.flown and not _r._beacon.visible and not _r.has_target() and not _r.boating(), "%s: not flown, no ring, no target" % what)


func _play(_water: WaterMap) -> void:
	# One engine frame first: the root is in the tree only then (the car's global_position needs it).
	await process_frame
	var t0 := Time.get_ticks_msec()
	_pm = PlayMap.new()
	root.add_child(_pm)
	_pm.load_water()
	_p_clock()
	_p_call()
	_p_chain()
	_p_story_rematch()
	_p_classic_results()
	_p_classic_steering()
	_p_player_input()
	_p_roadside_assistance()
	_p_finish_arch()
	_p_boat_road_flags()
	_p_way_out()
	_p_pill()
	_p_marina()
	_p_free()
	_p_meet()
	_p_straight()
	_p_dice()
	_p_race_dice()
	_p_ducks()
	_p_look()
	_p_scrub()
	_p_arcade()
	await _p_breaks()
	_p_handling_profiles()
	_p_v2_lifecycle()
	_p_v2()
	_p_v2_course()
	_p_v2_autopilot()
	await _p_v2_frame_growth()
	if OS.get_environment("BOAT_DEBUG") != "":
		print("check_boat_race: the play took %.1f s" % (float(Time.get_ticks_msec() - t0) / 1000.0))


# 1. Szymek's clock.
func _p_clock() -> void:
	_rig()
	_fr(BoatRace.FIRST_CALL - 5.0)
	_ok(_idle() and _h.card == "", "no call before FIRST_CALL")
	_hour = 23.0
	_fr(10.0)
	_ok(_idle(), "no call at 23:00")
	_hour = 6.5
	_fr(2.0)
	_ok(_idle(), "no call at 6:30")
	_hour = 12.0
	_flying = true
	_fr(2.0)
	_ok(_idle(), "no call in the air")
	_flying = false
	_world_free = false
	_fr(2.0)
	_ok(_idle(), "no call while the director's world_free says no")
	_world_free = true
	_fr(0.52)
	_ok(_r.phase == Activity.Phase.RING, "with everything right he rings within half a second")
	_ok(not _r.ring() and not _r.meet(), "ring() and meet() answer false while the phone rings")
	_rig()
	_r._session = _r._next_call
	_hour = 23.0
	_fr(1.0)
	_ok(_idle(), "at night he does not ring")
	_r.force_hours = true
	_fr(0.52)
	_ok(_r.phase == Activity.Phase.RING, "force_hours lets him ring at night")


# 2. The call and the offer.
func _p_call() -> void:
	_rig()
	_ok(_r.ring(), "ring() starts the call when idle")
	_ok(_h.card == "📞 SZYMEK DZWONI" and _h.accent == BoatRace.COLOUR and _h.buttons == 2, "the call card: Szymek, in COLOUR, 2 buttons")
	_ok(not _r.busy() and not _r.idle(), "ringing is neither busy nor idle")
	_h.abort_pressed.emit()
	_ok(_r.phase == Activity.Phase.RING and _h.card != "", "the ✕ does nothing while it rings")
	_fr(BoatRace.CARD_LIFE + 0.1)
	_ok(_idle() and _h.card == "", "a call nobody answers goes after CARD_LIFE")
	_ok(absf(_gap() - BoatRace.CALL_COOL * 0.5) < 0.2, "the next call after a missed one is CALL_COOL * 0.5 away")
	_r.ring()
	_h.press(1)
	_ok(_idle() and _h.card == "" and absf(_gap() - BoatRace.CALL_COOL) < 0.01, "ODRZUĆ: idle, the next call CALL_COOL away")
	_r.ring()
	_h.press(0)
	_ok(_h.card == "SZYMEK: „ŚCIGAMY SIĘ?”" and _h.buttons == 2 and _h.accent == BoatRace.COLOUR, "ODBIERZ: the offer, 2 buttons, in COLOUR")
	_ok(_r.busy() and not _r.idle(), "the offer is busy")
	_h.abort_pressed.emit()
	_ok(_r.phase == Activity.Phase.OFFER and _h.card != "", "the ✕ does nothing on the offer")
	_fr(BoatRace.CARD_LIFE + 0.1)
	_ok(_idle() and _h.card == "", "an offer nobody answers goes after CARD_LIFE")
	_r.ring()
	_h.press(0)
	_h.press(1)
	_ok(_idle() and _h.card == "" and absf(_gap() - BoatRace.CALL_COOL) < 0.01, "NIE DZIŚ: idle, the next call CALL_COOL away")


# 3 to 7. The way, the arrival, the grid, the race, out, the finish: one rig.
func _p_chain() -> void:
	_rig()
	_at(Vector2(100.0, 0.0), 0.0, true)
	_start_way()
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _r.phase == Activity.Phase.RUN, "PŁYNĘ! far away: the way to the pontoon")
	_police_boat_flag(false)
	_ok(_toast("Na przystań"), "the toast 'Na przystań…'")
	var bc: Node3D = _r._beacon
	_ok(bc.visible and is_equal_approx(bc._ring_radius, BoatRace.ARRIVE - 0.5) and bc._person.visible, "the kit's ring stands at the pontoon, ARRIVE - 0.5 wide, with the figure")
	_ok(_r.has_target(), "the way has a target")
	_ok(_r.target_position().is_equal_approx(Vector3(BoatRace.CAR_SPOT.x, 1.5, BoatRace.CAR_SPOT.y)), "the target is CAR_SPOT at the bank's 1.5 m")
	_ok(_r.target_colour() == BoatRace.COLOUR and _r.target_arrow() and _r.stop_spot() == Vector3.INF, "target colour COLOUR, an arrow, no stop assist")
	_ok(not _r.flown and not _r.boating(), "on the way: not flown, not boating")
	_ok(_dir.grounded().is_empty(), "Szymek's call accepted in flight: the director lets the helicopter land on the way to the pontoon")
	_ok(_dir.targeted() == _r and _dir.busy() and _dir.busy_tag() == "boat race" and not _dir.may_start(_other), "the director: targeted, busy, 'boat race', nobody else may start")
	_ok(_r._auto_button() == 1, "TO_PIER: the autopilot's button is 1")
	# 4. Arriving.
	_at(Vector2.ZERO, 0.0, true)
	_fr(5 * STEP)
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _nb == 0, "not boarded in the air over the ring")
	_at(Vector2.ZERO, 40.0)
	_fr(5 * STEP)
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _nb == 0, "not boarded through the ring at 40 km/h")
	_at(Vector2(BoatRace.ARRIVE + 1.0, 0.0), 5.0)
	_fr(5 * STEP)
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _nb == 0, "not boarded 1 m outside ARRIVE")
	_h.show_pill("PRZYSTAŃ", "MARINA", "boat")
	_at(Vector2(3.0, 0.0), 5.0)
	_fr(2 * STEP)
	_ok(_nb == 1 and _r.stage == BoatRace.Stage.COUNTDOWN, "boarded within two frames of standing inside at 5 km/h: boarded once, the grid")
	_police_boat_flag(true)
	_ok(not _r._beacon.visible and not _r.has_target(), "boarded: the ring gone, no target")
	_ok(_r.boating() and _r.flown and not _r.target_arrow(), "boarded: boating, flown, no arrow")
	_ok(_dir.grounded() == ["Najpierw dokończ wyścig łodzi (albo ✕)", "Finish the boat race first (or ✕)"], "boarded: the director vetoes switching to the helicopter")
	_ok(_visible_boats() == 4 and _h.pill == "", "boarded: four boats, the pill down")
	_ok(_r._auto_button() == 1, "COUNTDOWN: the autopilot's button is 1")
	# 5. The grid and the race.
	var t_cd := 2 * STEP
	while _r.stage == BoatRace.Stage.COUNTDOWN and t_cd < 6.0:
		_fr(STEP)
		t_cd += STEP
	_ok(_r.stage == BoatRace.Stage.RACE and t_cd >= BoatRace.COUNT - 0.2 and t_cd <= BoatRace.COUNT + 0.6, "the countdown ends in the race within COUNT + 0.6 s")
	var seq: Array[String] = []
	for bn: String in _h.banners:
		if seq.is_empty() or seq[-1] != bn:
			seq.append(bn)
	_ok(seq == ["3", "2", "1", "START!"], "the banners 3, 2, 1, START! in order (got %s)" % [seq])
	_fr(0.5)
	_ok(_h.banner == "START!", "START! is up half a second into the race")
	_fr(0.6)
	_ok(_h.banner == "", "START! is down a second into the race")
	# The brief expected rings on the grid already; the script (old and new alike) shows them from
	# the first frame of the race (`_update_rings` runs before the stage is set and not in the
	# countdown), so that is what is pinned.
	var rings_up := 0
	for mi: MeshInstance3D in _r._ring_nodes:
		if mi.visible:
			rings_up += 1
	_ok(rings_up > 0 and rings_up <= 4, "the next rings stand in the race (%d up)" % rings_up)
	_ok(_r.has_target() and _r._auto_button() == 1, "in the race: a target (the minimap's dot)")
	var nr: Dictionary = _r.rings[mini(int(_r.racers[0]["next"]), _r.rings.size() - 1)]
	_ok(_r.target_position().is_equal_approx(Vector3(float(nr["x"]), -2.0, float(nr["z"]))), "the target is the next ring at the water's -2.0 m")
	_ok(_r.target_colour() == BoatRace.RING_NEXT and not _r.target_arrow(), "the race target is RING_NEXT, no arrow")
	_ok(_h.status_title == BoatRace.NAME and _h.tint == BoatRace.COLOUR, "the status line: NAME in COLOUR")
	_ok(_h.badge.begins_with("%d/" % _r.place_now()), "the badge is the place_now() (%s)" % _h.badge)
	_ok(_h.mini_dots == 3, "three rivals on the minimap")
	# 6. Out.
	var ok_out := _to_out()
	_ok(ok_out and _r._auto_button() == 1, "three misses: OUT")
	_ok(_h.card == "ODPADASZ! Trzy pudła." and _h.accent == BoatRace.FAIL and _h.buttons == 2, "the ODPADASZ card in FAIL, 2 buttons")
	_ok(_h.banner == "ODPADASZ!", "the banner ODPADASZ!")
	_ok(_h.cues.count("count") == 3 and _h.cues.count("go") >= 1 and _h.cues[_h.cues.size() - 1] == "fail",
			"3, 2, 1 beep once each, START! goes, OUT fails (%s)" % str(_h.cues))
	var w0: float = _r.wave_t
	_fr(BoatRace.CARD_LIFE + 2.0)
	_ok(_r.stage == BoatRace.Stage.OUT and _h.card == "ODPADASZ! Trzy pudła.", "the result card has no life: still up CARD_LIFE + 2 s later")
	_h.abort_pressed.emit()
	_ok(_r.stage == BoatRace.Stage.OUT and _h.card != "", "the ✕ does nothing behind the card")
	_ok(_r.wave_t > w0 + 10.0, "the boats run on behind the card")
	_h.press(0)
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and int(_r.racers[0]["misses"]) == 0, "JESZCZE RAZ: the grid again, no misses")
	var nl0 := _nl
	_h.abort_pressed.emit()
	_ok(_idle() and _nl == nl0 + 1, "the ✕ on the grid: idle, left_boat once more")
	_nothing_up("after the ✕ on the grid")
	_ok(absf(_gap() - BoatRace.CALL_COOL) < 0.01, "the next call is CALL_COOL away")
	_ok(_dir.may_start(_other) and not _dir.busy(), "the director is free again")
	# 7. The finish.
	_r.board()
	var done := _to_done()
	_ok(done, "the race's own driver finishes (stage DONE)")
	if not done:
		return
	_ok(_h.card.begins_with("META! ") and _h.accent == BoatRace.COLOUR and _h.buttons == 2, "the META card in COLOUR, 2 buttons")
	_ok(_h.status == "", "the status line is down behind the card")
	var res: Dictionary = _r.last_result()
	var place := int(res.get("place", 0))
	_ok(place >= 1 and place <= 4, "last_result() has the place")
	var pay: Array = BoatRace.PAY[clampi(place - 1, 0, 3)]
	var cash := int(pay[0]) + BoatRace.CRATE_PAY * int(_r.sprats)
	_ok(_wallet.money == cash and _wallet.respect == int(pay[1]), "the pay is PAY[place - 1] and the crates (place %d, %d tins: %d zł, %d)" % [place, _r.sprats, _wallet.money, _wallet.respect])
	_ok(_wallet.kinds == (["boat_race"] if cash > 0 else []), "the pay's kind is boat_race, paid once")
	_ok(("Szprotki %d/%d" % [_r.sprats, _r.crates.size()]) in _h.body, "the card counts the sprats")
	_ok(_r._auto_button() == 1, "DONE: the autopilot's button is 1")
	var c0: float = _r.clock_t
	_fr(2.0)
	_ok(_r.clock_t > c0 + 1.5 and _r.stage == BoatRace.Stage.DONE, "clock_t runs on behind the card")
	_h.press(0)
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN, "REWANŻ: the grid again")
	_fr(BoatRace.COUNT + 1.0)
	_ok(_r.stage == BoatRace.Stage.RACE, "the rematch's race")
	nl0 = _nl
	_h.abort_pressed.emit()
	_ok(_idle() and _nl == nl0 + 1, "the ✕ in the race itself: idle, left_boat")
	_nothing_up("after the ✕ in the race")
	# The autopilot at a result card.
	_r.board()
	_r.autopilot = false
	_to_out()
	_r.autopilot = true
	_r._t = 0.0
	nl0 = _nl
	_fr(2.4)
	_ok(_r.stage == BoatRace.Stage.OUT and _h.card != "", "autopilot: the result card is still up 2.4 s after it went up")
	_fr(0.2)
	_ok(_idle() and _nl == nl0 + 1, "autopilot: WYJDŹ at 2.6 s (AUTO_CARD)")
	_r.autopilot = false


## A win followed by a rematch and ✕ keeps the medals written by the finish.
func _p_story_rematch() -> void:
	_rig()
	var intro := {}
	_r.invites["boat"] = ["Wyścig łodzi", "Boat race"]
	_r.story_finished = func(id: String) -> void: QuestBook.mark_result(intro, id, false)
	_r.story_gold = func(id: String) -> void: QuestBook.mark_result(intro, id, true)
	_r.story_mark = func(id: String, active: bool) -> void: QuestBook.mark_run(intro, id, active)
	_at(Vector2.ZERO)
	_start_way()
	_fr(BoatRace.COUNT + 1.0)
	_ok(_r.stage == BoatRace.Stage.RACE and intro.has("qrun_boat"), "Szymek's chapter is running")
	# Put the player across the finish first, with the earlier rings already passed.
	var goal: Dictionary = _r.rings.back()
	var mid := Vector2(float(goal["x"]), float(goal["z"]))
	var forward := Vector2(sin(float(goal["yaw"])), cos(float(goal["yaw"])))
	_r.racers[0]["next"] = _r.rings.size() - 1
	_r.racers[0]["prev"] = mid - forward * 2.0
	_r.player.pos = mid + forward * 2.0
	_r._check_rings(0)
	_r._race_tick(STEP)
	_ok(_r.stage == BoatRace.Stage.DONE and _r.result == Activity.Result.GOLD, "crossing the line first earns gold")
	_ok(not intro.has("qrun_boat"), "the finish clears the chapter's run mark before the result card closes")
	_h.press(0)
	_ok(intro.get(QuestBook.RUN_KEY + "boat") == QuestBook.RUN_REPLAY, "CH-06 a finished chapter's rematch has a replay mark at the grid")
	_fr(BoatRace.COUNT + 1.0)
	_ok(_r.stage == BoatRace.Stage.RACE, "REWANŻ starts another race")
	_h.abort_pressed.emit()
	_ok(_idle() and intro.has("qdone_boat") and intro.has("qgold_boat") and not intro.has("qrun_boat"),
			"REWANŻ then ✕ keeps Szymek's chapter done and gold, with the run mark cleared")


## The normal camera respects Calm, and the racing effects end with the race.
func _p_classic_results() -> void:
	_rig()
	_r.board()
	_r.stage = BoatRace.Stage.RACE
	var cam := Camera3D.new()
	_pw.add_child(cam)
	var calm := Access.calm
	Access.calm = true
	_r.shake = 1.0
	_r.nitro_on = true
	var pose := cam.global_transform
	var look: Vector2 = _r.look(1.0)
	var zoom: float = _r.view_k(1.0)
	_r.shake_cam(cam, 60.0)
	_ok(cam.global_transform.is_equal_approx(pose) and look == Vector2.ZERO and zoom == 1.0,
			"CH-03 Calm cancels the normal race's shake, tilt and zoom")
	Access.calm = false
	_r.shake_cam(cam, 60.0)
	_ok(not cam.global_transform.is_equal_approx(pose), "CH-03 the normal race still shakes with Calm off")
	Access.calm = calm
	_r._finish_order.assign([1, 0])
	_r._finish()
	_fr(0.6)
	_ok(is_zero_approx(_r.shake), "CH-04 shake runs down behind the finish card")
	_r.shake = 1.0
	_h.press(0)
	_ok(is_zero_approx(_r.shake), "CH-04 another grid starts without the old shake")
	_r.stage = BoatRace.Stage.RACE
	var ring: Dictionary = _r.rings[0]
	var forward := Vector2(sin(float(ring["yaw"])), cos(float(ring["yaw"])))
	var centre: Vector2 = _r.player.pos + forward * 0.1 + forward.orthogonal() * 2.0
	_r.rings[0] = ring.duplicate()
	_r.rings[0].merge({"x": centre.x, "z": centre.y, "w": 1.0, "gold": false}, true)
	_r.racers[0]["misses"] = BoatRace.MISSES - 1
	_r.player.vel = forward * 35.0
	_r._streaks = BoatStreaks.new()
	_h.add_child(_r._streaks)
	_r.shake = 1.0
	_r._race_tick(STEP)
	_ok(_r.stage == BoatRace.Stage.OUT and _h.status == "" and not _r._streaks.visible,
			"CH-07 the third miss hides race status and streaks through the end of the tick")
	_fr(0.6)
	_ok(is_zero_approx(_r.shake), "CH-04 shake runs down behind the elimination card")


## Evaluate the police flag from main.gd against the real race on the road and on the river.
func _police_boat_flag(expected: bool) -> void:
	var source := FileAccess.get_file_as_string("res://scripts/main.gd")
	var rhs := source.get_slice("police.flying = ", 1).get_slice("\n", 0).get_slice("#", 0).strip_edges()
	var flag := Expression.new()
	if flag.parse(rhs, ["flying", "boat_race", "venues"]) != OK:
		_fail("B-09 could not read Main's police flag")
		return
	var ignored: Variant = flag.execute([false, _r, preload("res://scripts/venues.gd").new()])
	_ok(not flag.has_execute_failed() and ignored == expected,
			"B-09 police ignore the player on the drive to the pontoon (flag %s, want %s)" % [ignored, expected])


## Main's boat input keeps the Classic arrow ramp across frames.
func _p_classic_steering() -> void:
	var main := Main.new()
	var hud := Hud.new()
	main.hud = hud
	main.car = Main.Car.new()
	main.boat_race = BoatRace.new()
	main.boat_race.hud = hud
	main.boat_race.player = Boat.new()
	main.boat_race.phase = Activity.Phase.RUN
	main.boat_race.stage = BoatRace.Stage.RACE
	hud.steer_left = true
	for i in 30:
		main._read_input(STEP)
	var steer: float = main.boat_race.player.steer
	_ok(is_equal_approx(steer, 1.0), "a held Classic steering arrow reaches full boat lock (got %.2f)" % steer)
	main.boat_race.player.free()
	main.boat_race.free()
	main.car.free()
	hud.free()
	main.free()


## Point and Fixed throttle is analogue, crosses the rocket-start threshold, and releases for Fotka.
func _p_player_input() -> void:
	var main := Main.new()
	main.hud = Hud.new()
	main.car = Main.Car.new()
	main.heli = Main.Heli.new()
	main.boat_race = BoatRace.new()
	main.boat_race.hud = main.hud
	var boat := Boat.new()
	main.boat_race.player = boat
	main.boat_race.phase = Activity.Phase.RUN
	main.boat_race.stage = BoatRace.Stage.COUNTDOWN
	main.hud._stick_index = 0
	for scheme: int in [Main.Controls.POINT, Main.Controls.FIXED]:
		main.controls.scheme = scheme
		boat.vel = Vector2.ZERO
		boat.yaw = PI
		main.cam_yaw = 0.0
		main.hud.stick = Vector2(0.0, -0.25)
		main._read_input(STEP)
		boat.step(STEP)
		var partial := boat.speed()
		boat.vel = Vector2.ZERO
		main.hud.stick = Vector2.UP
		main._read_input(STEP)
		boat.step(STEP)
		_ok(partial > 0.0 and partial < boat.speed() * 0.5, "B-06: scheme %d gave full thrust on a light stick push" % scheme)
		_ok(main.boat_race.gas_hold, "B-11: scheme %d did not pass the touch stick to the rocket-start judge" % scheme)
	main.fotka = Main.Fotka.new()
	main.fotka._open = true
	boat.steer = 0.5
	main._read_input(STEP)
	_ok(is_zero_approx(boat.throttle) and is_zero_approx(boat.steer) and boat.target_dir == Vector3.ZERO,
			"B-10: Fotka left the boat driving on its last input")
	main.fotka.free()
	boat.free()
	main.boat_race.free()
	main.heli.free()
	main.car.free()
	main.hud.free()
	main.free()


## Roadside assistance before the first ring and after passing one ring and missing the next.
func _p_roadside_assistance() -> void:
	_rig()
	_r.board()
	_fr(BoatRace.COUNT + 0.8)
	var boat: Boat = _r.player
	var racer: Dictionary = _r.racers[0]
	var main := RoadsideMain.new()
	main._started = true
	main.boat_race = _r
	main.hud = _h
	main.car = Main.Car.new()
	main.car.process_mode = Node.PROCESS_MODE_DISABLED
	_pw.add_child(main.car)
	var grid := Vector2(_r.grid[0][0], _r.grid[0][1])
	boat.place(grid + Vector2(10.0, 0.0), 0.0)
	main._boat_frame()
	main._unstuck()
	_ok(boat.pos.is_equal_approx(grid) and _h.toasts.back() == "Łódź wróciła na pozycję startową"
			and _h.toasts_en.back() == "Boat returned to the starting grid",
			"B-21 roadside assistance before the first ring returns the boat to the grid and says so")
	for i in range(2):
		var ring: Dictionary = _r.rings[i]
		var mid := Vector2(ring["x"], ring["z"])
		var yaw := float(ring["yaw"])
		var forward := Vector2(sin(yaw), cos(yaw))
		if i == 1:
			mid += forward.orthogonal() * (float(ring["w"]) * 0.5 + 10.0)
		racer["prev"] = mid - forward * 2.0
		boat.place(mid + forward * 2.0, yaw)
		_r._check_rings(0)
	_ok(racer["next"] == 2 and racer["misses"] == 1, "B-21 setup: first ring passed, second missed")
	boat.vel = Vector2(1.0, 0.0)
	main._boat_frame()
	main._unstuck()
	main._boat_frame()
	var last_ring: Dictionary = _r.rings[0]
	var next_ring: Dictionary = _r.rings[2]
	var checkpoint := Vector2(last_ring["x"], last_ring["z"])
	var heading := (Vector2(next_ring["x"], next_ring["z"]) - checkpoint).normalized()
	_ok(boat.pos.is_equal_approx(checkpoint) and boat.forward().is_equal_approx(heading) and is_zero_approx(boat.speed())
			and racer["next"] == 2 and racer["misses"] == 1,
			"B-21 roadside assistance returns the stopped boat to its last passed ring facing the next (got %s, wanted %s)" % [boat.pos, checkpoint])
	_ok(_h.toasts.back() == "Łódź wróciła do ostatniego zaliczonego kółka"
			and _h.toasts_en.back() == "Boat returned to the last ring you passed",
			"B-21 roadside assistance reports the boat's return to the last passed ring in both languages")
	main.car.free()
	main.free()


# 8. The ✕ and the clock on the way.
func _p_way_out() -> void:
	_rig()
	_start_way()
	_h.abort_pressed.emit()
	_ok(_idle() and not _r._beacon.visible and not _r.has_target() and _nl == 0, "the ✕ on the way: idle, the ring gone, no left_boat")
	_start_way()
	_r._stage_t = BoatRace.PLAY_LIMIT - 0.1
	_fr(0.3)
	_ok(_idle() and not _r._beacon.visible and not _r.has_target() and _nl == 0, "30 minutes on the way: idle, the ring gone, no left_boat")
	_ok(absf(_gap() - BoatRace.CALL_COOL) < 0.5, "30 minutes on the way: the next call CALL_COOL away")


# 9. The pill.
func _p_pill() -> void:
	_rig()
	_at(Vector2(BoatRace.PILL_R + 3.0, 0.0))
	_fr(2 * STEP)
	_ok(_h.pill == "", "no pill 3 m outside PILL_R")
	_at(Vector2(BoatRace.PILL_R - 1.0, 0.0), 0.0, true)
	_fr(2 * STEP)
	_ok(_h.pill == "", "no pill in the air")
	_flying = false
	_world_free = false
	_fr(2 * STEP)
	_ok(_h.pill == "", "no pill while world_free says no")
	_world_free = true
	_h.pill_free = false
	_fr(2 * STEP)
	_ok(_h.pill == "", "no pill while somebody else holds the button")
	_h.pill_free = true
	_r.walk_up_pill = false
	_fr(2 * STEP)
	_ok(_h.pill == "", "no pill with walk_up_pill off")
	_r.walk_up_pill = true
	_fr(2 * STEP)
	_ok(_h.pill == "boat" and _h.pill_word == "PRZYSTAŃ", "inside PILL_R, free: PRZYSTAŃ, whose 'boat'")
	_far()
	_fr(2 * STEP)
	_ok(_h.pill == "", "the pill goes when the car leaves")
	_at(Vector2(30.0, 0.0))
	_fr(2 * STEP)
	_h.context_pressed.emit("call")
	_ok(_idle() and _h.card == "" and _h.pill == "boat", "somebody else's button opens nothing")
	_r.ring()
	_fr(0.3)
	_ok(_h.pill == "boat", "the pill stays up through the call")
	_h.press(0)
	_fr(0.3)
	_ok(_h.pill == "boat", "the pill stays up through the offer")
	_h.press(0)
	_fr(0.3)
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _h.pill == "boat", "the pill stays up on the way")
	var shown0: int = _h.shown
	_h.context_pressed.emit("boat")
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _h.shown == shown0 and _h.card == "" and _h.pill == "boat", "a press of it on the way opens nothing and leaves it up")
	_at(Vector2(3.0, 0.0), 5.0)
	_fr(2 * STEP)
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _h.pill == "", "the grid takes the pill down")
	_rig()
	_at(Vector2(30.0, 0.0))
	_fr(2 * STEP)
	_ok(_h.pill == "boat", "the pill is up before the meeting")
	_ok(_r.meet(), "meet() starts it")
	_ok(_h.pill == "", "meet() takes the pill down at once")


# 10. The marina's card.
func _p_marina() -> void:
	_rig()
	_at(Vector2(20.0, 0.0))
	_fr(2 * STEP)
	var nc0: float = _r._next_call
	_h.context_pressed.emit("boat")
	_ok(_r.stage == BoatRace.Stage.MENU and _r.phase == Activity.Phase.RUN, "the pill opens the marina's card")
	_ok(_h.card == "PRZYSTAŃ · wybierz łódź" and _h.buttons == BoatRace.FLEET.size() + 1 and _h.accent == BoatRace.FREE_COLOUR, "the marina's card: its title, a button a boat and WYŚCIG, in FREE_COLOUR")
	_ok(_h.card_modal, "the marina owns D-pad selection for all four choices")
	_ok(_h.pill == "" and _r.busy() and not _r.boating(), "the pill is down, busy, not boating")
	_ok(_r._auto_button() == -1, "MENU: the autopilot's button is -1")
	_r.autopilot = true
	_fr(5.0)
	_ok(_r.stage == BoatRace.Stage.MENU and _h.card != "", "with autopilot on nothing is pressed on the marina's card for 5 s")
	_r.autopilot = false
	_h.abort_pressed.emit()
	_ok(_r.stage == BoatRace.Stage.MENU and _h.card != "", "the ✕ does nothing on the marina's card")
	_fr(BoatRace.CARD_LIFE)
	_ok(_idle() and _h.card == "", "the marina's card goes after CARD_LIFE")
	_ok(_r._next_call == nc0, "its _next_call is what it was (CARD_LIFE)")
	_r._marina_card()
	_at(Vector2(BoatRace.PILL_R + 5.0, 0.0))
	_fr(2 * STEP)
	_ok(_idle() and _h.card == "", "the card goes within two frames of the car driving off")
	_ok(_r._next_call == nc0, "its _next_call is what it was (driving off)")
	_at(Vector2(20.0, 0.0))
	_r._marina_card()
	_h.press(BoatRace.FLEET.size())
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _r.boating(), "WYŚCIG: the grid")


# 11. A free ride on each boat.
func _p_free() -> void:
	_rig()
	_at(Vector2(20.0, 0.0))
	for i in BoatRace.FLEET.size():
		var name: String = BoatRace.FLEET[i]["name"]
		var nc0: float = _r._next_call
		var nb0 := _nb
		var nl0 := _nl
		_r._marina_card()
		_fr(3.0)
		_h.press(i)
		_ok(_r.stage == BoatRace.Stage.FREE and _nb == nb0 + 1, "%s: the free ride, boarded" % name)
		_ok(_r.player == _r.fleet[i] and _r.flown and _r.boating(), "%s: the player's boat, flown" % name)
		_ok(_toast("jest twoja"), "%s: the toast 'jest twoja'" % name)
		_ok(_h.status_title == "Rejs · " + name and _h.tint == BoatRace.FREE_COLOUR, "%s: the status line 'Rejs · name' in FREE_COLOUR" % name)
		_ok(_h.count == "0:00.0", "%s: the clock starts at 0:00.0 (got %s)" % [name, _h.count])
		_ok(_r._auto_button() == 1, "FREE: the autopilot's button is 1")
		_fr(2.0)
		var secs := float(_h.count.substr(2))
		_ok(secs >= 1.6 and secs <= 2.05, "%s: the clock reads the stage's 2 s, not the card's (got %s)" % [name, _h.count])
		_h.abort_pressed.emit()
		_ok(_idle() and _nl == nl0 + 1, "%s: the ✕ ends it, left_boat" % name)
		var fb: Node3D = _r.fleet[i]
		_ok(fb.visible and fb.pos.distance_to(BoatRace.fleet_spot(i)) < 0.5, "%s: back at its mooring" % name)
		_ok(_r.player == _r.boats[0] and not _r._barge.visible, "%s: the player is the race's boat again, the barge hidden" % name)
		_ok(_r._next_call == nc0, "%s: _next_call is what it was" % name)


# 12 and 13. The meeting and the straight ways in.
func _p_meet() -> void:
	_rig()
	var shown0: int = _h.shown
	_ok(_r.meet() and _r.stage == BoatRace.Stage.TO_PIER, "meet() far away starts the way")
	_ok(_h.shown == shown0, "meet(): no card shown")
	_rig()
	_at(Vector2(2.0, 0.0))
	_ok(_r.meet() and _r.stage == BoatRace.Stage.COUNTDOWN and _nb == 1, "meet() beside the pontoon boards at once")
	# Every phase but idle: meet() is false and the straight ways change nothing.
	_rig()
	_r.ring()
	_probe("while the phone rings")
	_h.press(0)
	_probe("on the offer")
	_h.press(0)
	_probe("on the way")
	_at(Vector2(3.0, 0.0), 5.0)
	_fr(2 * STEP)
	_probe("on the grid")
	_h.abort_pressed.emit()
	_r.free_ride(2)
	_probe("in a free ride")
	_h.abort_pressed.emit()
	_r.board()
	_to_out()
	_probe("behind a result card")
	_h.press(1)
	_ok(_idle(), "WYJDŹ ends it")
	_r._marina_card()
	_probe("on the marina's card")


## `meet()` and the three straight ways, asked in a phase that is not idle: false, nothing changes.
func _probe(where: String) -> void:
	var s0 := _snap()
	_ok(not _r.meet(), "meet() is false %s" % where)
	_r.board()
	_r.free_ride(2)
	_r._marina_card()
	_ok(_snap() == s0, "board(), free_ride(2) and the marina's card change nothing %s" % where)


func _snap() -> Array:
	return [_r.phase, _r.stage, _h.card, _r.player, _nb, _nl, _h.shown, _r._first, _r.riding, _r._pick]


func _p_straight() -> void:
	_rig()
	_r.board()
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _nb == 1, "board() when idle: the grid")
	_h.abort_pressed.emit()
	_ok(_idle(), "the ✕ on the grid")
	_ok(_r.meet() and _r.stage == BoatRace.Stage.TO_PIER, "after board() and a ✕ the next meet() far away goes to the pontoon")
	_rig()
	_r.free_ride(2)
	_ok(_r.stage == BoatRace.Stage.FREE and _r.player == _r.fleet[2] and _r.riding == 2, "free_ride(2) when idle: the third boat")
	_rig()
	_r._marina_card()
	_ok(_r.stage == BoatRace.Stage.MENU and _h.card == "PRZYSTAŃ · wybierz łódź", "the marina's card when idle")
	_rig()
	_r.free_ride(7)
	_ok(_r.stage == BoatRace.Stage.FREE and _r.player == _r.fleet[BoatRace.FLEET.size() - 1], "free_ride(7) takes the last boat")


# 14. The script's dice.
func _p_dice() -> void:
	var mir := RandomNumberGenerator.new()
	mir.seed = 5
	_rig(5)
	_ok(_r._rng.state == mir.state, "a fresh race's dice are the mirror's")
	_r.ring()
	_fr(BoatRace.CARD_LIFE + 0.1)
	_r.ring()
	_h.press(1)
	_r.ring()
	_h.press(0)
	_h.press(1)
	_ok(_r._rng.state == mir.state, "calls missed and declined draw nothing")
	_start_way()
	_h.abort_pressed.emit()
	_ok(_r._rng.state == mir.state, "the way and a ✕ draw nothing")
	_r._marina_card()
	_fr(BoatRace.CARD_LIFE + 0.2)
	_r.free_ride(1)
	_fr(1.0)
	_h.abort_pressed.emit()
	_ok(_idle() and _r._rng.state == mir.state, "the marina's card and a free ride draw nothing")
	_r.board()
	var aims: Array[float] = []
	for k in 4:
		aims.append(mir.randf_range(-1.0, 1.0))
	var same: bool = _r.racers.size() == 4
	for k in mini(4, _r.racers.size()):
		same = same and is_equal_approx(float(_r.racers[k]["aim"]), aims[k])
	_ok(same, "the first grid's aims are the mirror's four draws, in order")
	_ok(_r._rng.state == mir.state, "the first grid draws exactly four randf_range(-1, 1)")


# The dice in the race: every draw is the next of the one stream (the mirror follows it frame by
# frame): one for every ring a boat first aims at (the key "m<ring>" in its racer), the rest the
# rivals' stunts over the ramps.
func _p_race_dice() -> void:
	var mir := RandomNumberGenerator.new()
	mir.seed = 5
	_rig(5)
	_r.board()
	for k in 4:
		mir.randf_range(-1.0, 1.0)
	_r.autopilot = true
	var draws := 0
	var lost := false
	var t := 0.0
	while t < RACE_MAX and _afloat() and not lost:
		_r._process(STEP)
		t += STEP
		var n := 0
		while _r._rng.state != mir.state and n < 16:
			mir.randf()
			n += 1
		lost = _r._rng.state != mir.state
		draws += n
	_r.autopilot = false
	var aims := 0
	var stunts := 0
	for r: Dictionary in _r.racers:
		stunts += int(r["stunts"])
		for key: Variant in r.keys():
			if str(key).begins_with("m") and str(key).substr(1).is_valid_int():
				aims += 1
	_ok(not lost and _r.stage == BoatRace.Stage.DONE, "the race's dice stay on the one stream to the finish")
	_ok(aims >= 4 * 20, "every boat drew for the rings it aimed at (%d draws for rings)" % aims)
	_ok(draws >= aims + maxi(stunts, 1), "the race drew once a ring aimed at and at least once for a stunt (%d draws, %d rings aimed at, %d stunts)" % [draws, aims, stunts])
	if OS.get_environment("BOAT_DEBUG") != "":
		print("check_boat_race: the race's dice: %d draws, %d rings aimed at, %d stunts" % [draws, aims, stunts])


# The ducks (F 2026-11-26): three families between rings; a boat on the mother scatters them, loses
# speed and a rhythm pip, the family leaves the water; a new grid brings them back. Plus the
# record on the finish card.
func _p_ducks() -> void:
	_rig(7)
	_r.board()
	_ok(_r._ducks.size() == BoatRace.DUCK_SPOTS.size(), "three duck families on the course")
	_fr(BoatRace.COUNT + 1.5)
	_ok(_r.stage == BoatRace.Stage.RACE, "ducks: the race is on")
	var d: Dictionary = _r._ducks[1]
	var me: Boat = _r.boats[0]
	var mom: Vector2 = d["pos"]
	var before: Vector2 = Vector2(6.0, 0.0)
	me.place(mom + Vector2(0.0, 2.0), 0.0)
	me.vel = before
	_r.racers[0]["rhythm"] = 3
	_r._process(STEP)
	_ok(_r.ducks_scared >= 1 and int(d["state"]) == 1, "a boat on the mother scatters the family")
	_ok(int(_r.racers[0]["rhythm"]) == 2, "and loses a rhythm pip")
	_ok(me.vel.length() < before.length() * 0.95, "and some speed")
	_fr(BoatRace.DUCK_FLY + 0.3)
	_ok(int(d["state"]) == 2 and not (d["node"] as MeshInstance3D).visible, "the family flew off, nobody hurt")
	_h.abort_pressed.emit()
	_r.board()
	_ok(_r.ducks_scared == 0 and int(_r._ducks[1]["state"]) == 0, "a new grid brings the ducks back")
	for dd: Dictionary in _r._ducks:
		var q: Vector2 = dd["at"]
		var near := 1e9
		for g: Dictionary in _r.rings:
			near = minf(near, q.distance_to(Vector2(float(g["x"]), float(g["z"]))))
		_ok(near > 25.0, "a duck family is clear of every ring (%.0f m)" % near)


# The Szprotka look: view only, zero at a standstill, lower and rolling at speed, back to zero off the water.
func _p_look() -> void:
	_rig(7)
	_ok(_r.look(0.016) == Vector2.ZERO, "the look is flat before the race")
	_r.board()
	_fr(BoatRace.COUNT + 1.0)
	var me: Boat = _r.boats[0]
	me.vel = Vector2.from_angle(PI * 0.5 - me.yaw) * float(me.spec["top"]) * 0.9
	me.yaw_rate = 1.0
	var lk := Vector2.ZERO
	for i in 120:
		lk = _r.look(0.016)
	_ok(lk.x > 3.0 and lk.x < 12.0, "at speed the camera drops a few degrees (%.1f)" % lk.x)
	_ok(absf(lk.y) > 1.0 and absf(lk.y) <= BoatRace.LOOK_ROLL + 0.01, "a turn leans the view (%.1f deg)" % lk.y)
	_h.abort_pressed.emit()
	for i in 240:
		lk = _r.look(0.016)
	_ok(lk.length() < 0.2, "the look eases back to flat off the water")


# Banks scrub: half a second along a bank keeps most of the speed (the old x0.92 a frame left 8 %).
func _p_scrub() -> void:
	var b := Boat.new()
	b.setup(Boat.Kind.RUNABOUT, Boat.runabout_mesh(Color.ORANGE, Color.TAN, Color.WHITE, Color.BLACK), null)
	var n := Vector2(1.0, 0.0)
	b.vel = Vector2(-6.0, 20.0)
	b._dt = STEP
	b._hit(n)
	_ok(b.vel.length() < 20.9 * 0.93, "the first frame of a bank is the hard hit (%.1f of 20.9)" % b.vel.length())
	b.vel = Vector2(-0.1, 20.0)
	for i in 30:
		b._contact = 0.7
		b.vel.x = -0.1
		b._hit(n)
	_ok(b.vel.length() > 20.0 * 0.45, "half a second along a bank keeps over 45 %% of the speed (%.1f of 20)" % b.vel.length())
	b.free()  # never in the tree: freed here, or the hull and its mesh leak at exit (verify fails on it)


# The arcade pass (Fable's plan, 2026-11-26): the nitro fills and burns, the start's timing, the
# crates, the banks, Szymek's inside line, the streaks.
func _p_arcade() -> void:
	_rig(7)
	_r.board()
	_fr(BoatRace.COUNT - 0.5)
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and is_equal_approx(_r.nitro, BoatRace.NITRO_START), "nitro: the tank starts at NITRO_START")
	_fr(1.6)
	_ok(_r.stage == BoatRace.Stage.RACE, "nitro: the race is on")
	var me: Boat = _r.boats[0]
	_r.nitro = 0.1
	_r.nitro_hold = true
	_fr(STEP)
	_ok(not _r.nitro_on, "nitro: under NITRO_MIN it does not light")
	_r.nitro_hold = false
	_fr(STEP)
	_r.nitro = 0.6
	_r.nitro_hold = true
	_fr(STEP)
	_ok(_r.nitro_on and is_equal_approx(me.surge, BoatRace.NITRO_PULL) and is_equal_approx(me.turn_mult, BoatRace.NITRO_TURN), "nitro: held, it lights (pull x%.1f, rudder x%.2f)" % [me.surge, me.turn_mult])
	_ok(me.boost >= BoatRace.NITRO_BOOST - 0.001 and _r.boost_now(), "nitro: the top speed x NITRO_BOOST (boost %.2f)" % me.boost)
	_ok(_r._flame.visible and _r.shake >= 0.17, "nitro: the flame burns at the stern and the view shakes")
	var n0: float = _r.nitro
	_fr(0.5)
	_ok(_r.nitro < n0 - BoatRace.NITRO_BURN * 0.4 and _r.nitro_on, "nitro: it burns (%.2f -> %.2f in 0.5 s)" % [n0, _r.nitro])
	_ok(_r._spray.live() > 0, "nitro: the spray flies")
	var lk := Vector2.ZERO
	for i in 120:
		lk = _r.look(0.016)
	_r.nitro_hold = false
	_fr(STEP)
	_ok(not _r.nitro_on and is_equal_approx(me.surge, 1.0) and is_equal_approx(me.turn_mult, 1.0) and not _r._flame.visible, "nitro: let go, it goes out")
	_r.nitro = 0.25
	_r.nitro_hold = true
	_fr(1.0)
	_ok(not _r.nitro_on and _r.nitro <= 0.0, "nitro: it burns dry")
	_ok(_h.cues.has("tick"), "nitro: dry, a tick")
	_r._fill(0.5)
	_fr(STEP)
	_ok(not _r.nitro_on, "nitro: dry while held, it waits for the disc to be let go")
	_r.nitro_hold = false
	_fr(STEP)
	_r.nitro_hold = true
	_fr(STEP)
	_ok(_r.nitro_on, "nitro: pressed again, it lights")
	_r.nitro_hold = false
	_fr(STEP)
	_r.nitro = 0.5
	_r.racers[0]["misses"] = 0
	_r._miss(0, 3)
	_ok(is_equal_approx(_r.nitro, 0.5 - BoatRace.COST_MISS), "nitro: a miss costs COST_MISS")
	_r._fill(2.0)
	_ok(is_equal_approx(_r.nitro, 1.0), "nitro: the tank is full at 1")
	# The crates: in the water, one MultiMesh, the player takes one, three in a row are a shoal.
	_ok(_r.crates.size() >= 30 and _r.crates.size() <= BoatRace.CRATE_N, "crates: %d on the course" % _r.crates.size())
	var dry := 0
	for c: Vector2 in _r.crates:
		if _pm.shore_distance(c.x, c.y) < 3.0:
			dry += 1
	_ok(dry == 0, "crates: every one in open water (%d by the bank)" % dry)
	_ok(_r._crate_mm.visible and _r._crate_mm.multimesh.instance_count == _r.crates.size(), "crates: one MultiMesh, shown in the race")
	_r.nitro = 0.3
	var got0: int = _r.sprats
	for j in 3:
		var c: Vector2 = _r.crates[10 + j]
		me.place(c + Vector2(0.5, 0.0), me.yaw)
		_fr(STEP)
	_ok(_r.sprats == got0 + 3 and _r._crate_taken[10] and _r._crate_taken[12], "crates: the player takes them (%d)" % _r.sprats)
	_ok(_toast("ŁAWICA"), "crates: three inside SHOAL_T s are a shoal")
	_ok(_r.nitro >= minf(1.0, 0.3 + 3.0 * BoatRace.FILL_CRATE + BoatRace.FILL_SHOAL) - 0.05, "crates: each fills the tank, the shoal more (%.2f)" % _r.nitro)
	me.place(_r.crates[10] + Vector2(0.5, 0.0), me.yaw)
	_fr(STEP)
	_ok(_r.sprats == got0 + 3, "crates: a taken one is gone")
	# The banks: open water is no hug; a few metres off a bank at speed along it is.
	var li: int = _r.line.size() / 3
	var mid: Vector2 = _r.line[li]
	var along: Vector2 = (_r.line[li + 1] - _r.line[li - 1]).normalized()
	var across := Vector2(-along.y, along.x)
	_r.hug_t = 0.0
	for i in 60:
		me.pos = mid
		me.yaw = atan2(along.x, along.y)
		me.vel = along * float(me.spec["top"]) * 0.9
		_fr(STEP)
	_ok(not _r.hugging and _r.hug_t == 0.0, "banks: mid-river is no hug")
	var spot := mid
	for k in 400:
		spot = mid + across * float(k)
		if _pm.shore_distance(spot.x, spot.y) < 5.5:
			break
	var d_spot: float = _pm.shore_distance(spot.x, spot.y)
	_r.nitro = 0.2
	for i in 60:
		me.pos = spot
		me.yaw = atan2(along.x, along.y)
		me.vel = along * float(me.spec["top"]) * 0.9
		_fr(STEP)
	_ok(d_spot > BoatRace.HUG_IN and d_spot < BoatRace.HUG_D and _r.hugging, "banks: %.1f m off a bank at speed, a hug" % d_spot)
	_ok(_r.nitro > 0.2 + BoatRace.FILL_HUG * 0.3 and me.boost >= BoatRace.HUG_BOOST - 0.001, "banks: the hug fills the tank and lifts the top (%.2f, boost %.2f)" % [_r.nitro, me.boost])
	# Szymek's line leans to the inside of every ring.
	var sz: Dictionary = _r.racers[1]
	var aim0: float = sz["aim"]
	sz["aim"] = 0.0
	var g: Dictionary = _r.rings[2]
	sz.erase("m2")
	var a: Vector2 = _r._ring_aim(1, 2, BoatRace.RIVALS[0])
	var side := (a - Vector2(float(g["x"]), float(g["z"]))).dot(Vector2(cos(float(g["yaw"])), -sin(float(g["yaw"])))) * float(g["in"])
	_ok(bool(sz["m2"]) or side > 1.0, "Szymek aims at the inside of a ring (%.1f m)" % side)
	sz["aim"] = aim0
	_h.abort_pressed.emit()
	_ok(not _r.nitro_on and not _r._crate_mm.visible and _r._spray.live() == 0, "the ✕: no nitro, no crates, no spray")
	# The start: gas pressed just after START! is a rocket; gas held from the grid a false start.
	_rig(7)
	_r.board()
	_fr(BoatRace.COUNT - 0.5)
	while _r.stage == BoatRace.Stage.COUNTDOWN:
		_fr(STEP)
	_r.gas_hold = true
	_fr(STEP)
	_ok(_toast("START RAKIETA") and float(_r.racers[0]["inside_t"]) > 1.5 and _r.nitro >= BoatRace.NITRO_START + BoatRace.FILL_ROCKET - 0.01, "the start: gas on START! is a rocket start")
	_h.abort_pressed.emit()
	_rig(7)
	_r.board()
	_r.gas_hold = true
	_fr(BoatRace.COUNT + 0.8)
	_ok(_r.stage == BoatRace.Stage.RACE and _toast("FALSTART") and not _toast("START RAKIETA"), "the start: gas held from the grid is a false start")
	_ok(is_equal_approx(_r.boats[0].surge, BoatRace.FALSE_SURGE) or _r._false_t <= 0.0, "the start: the false start halves the pull a moment")
	_r.gas_hold = false
	_h.abort_pressed.emit()
	# The streaks: none at cruise, up past 80 % of the top, stronger on nitro.
	var st := BoatStreaks.new()
	_pw.add_child(st)
	for i in 60:
		st.set_speed(0.6, false, STEP)
	_ok(st.amount == 0.0 and not st.visible, "streaks: none at 60 % of the top")
	for i in 120:
		st.set_speed(1.2, false, STEP)
	_ok(absf(st.amount - BoatStreaks.MAX_A) < 0.02 and st.visible, "streaks: full at 120 %% (%.2f)" % st.amount)
	for i in 120:
		st.set_speed(1.0, true, STEP)
	_ok(absf(st.amount - BoatStreaks.NITRO_A) < 0.02, "streaks: stronger on nitro (%.2f)" % st.amount)
	st.free()


## V2 uses the normal grid, control frame and race tick with an isolated flight and pier contact.
func _p_handling_profiles() -> void:
	# Values at the normal entry points, after the original speed and turn scaling.
	var expected := {
		Boat.Kind.RUNABOUT: [39.9, 12.35, 2.17, 1.1, 3.2, 6.0, 6.0, 0.86],
		Boat.Kind.SKUTER: [38.0, 18.05, 3.5, 0.7, 2.2, 6.0, 6.0, 0.95],
		Boat.Kind.ELECTRIC: [33.25, 14.25, 2.03, 1.8, 4.2, 6.0, 6.0, 0.86],
		Boat.Kind.OFFSHORE: [51.3, 5.7, 1.33, 1.4, 3.0, 6.0, 6.0, 0.97],
	}
	for flagged in [false, true]:
		_rig(7, flagged)
		var runabout: Boat = _r.boats[0]
		if not flagged:
			_expect_handling(runabout, expected[Boat.Kind.RUNABOUT])
		else:
			_ok(is_equal_approx(runabout.top(), 40.0) and runabout.yaw_response == 9.0
					and runabout.yaw_release == 12.0 and runabout.wall_speed_keep == 0.60,
					"v2 handling is installed on the flagged race hull")
		for b: Boat in _r.fleet:
			_expect_handling(b, expected[b.kind])


func _expect_handling(b: Boat, expected: Array) -> void:
	var actual := [b.top(), float(b.spec["pull"]), float(b.spec["turn"]), float(b.spec["grip0"]),
			float(b.spec["grip1"]), b.yaw_response, b.yaw_release, float(b.spec.get("land_keep", 0.86))]
	for i in expected.size():
		_ok(is_equal_approx(actual[i], expected[i]), "%s legacy handling field %d = %.2f" %
				[Boat.Kind.keys()[b.kind], i, expected[i]])
	_ok(b.rudder_loss == 0.30 and b.air_steering == 0.25 and b.wall_speed_keep == 0.0,
			"unprofiled hull keeps legacy rudder, air and contact response")


func _p_v2_lifecycle() -> void:
	for exit in ["finish", "abort", "leave", "retry", "recover", "mission close", "destroyed hull", "scene exit"]:
		_rig(7, true)
		_r.board()
		_fr(BoatRace.COUNT + STEP)
		var main := Main.new()
		main.boat_race = _r
		_r.v2_camera_reset.connect(main.boat_camera_reset)
		var audio := Main.Sfx.new()
		var loop := AudioStreamPlayer.new()
		audio.add_child(loop)
		audio._loops["boat_nitro_loop"] = loop
		audio._level["boat_nitro_loop"] = 1.0
		audio._quiet["boat_nitro_loop"] = 0.0
		_r.sfx = audio
		_r.nitro_on = true
		_r._flame.visible = true
		audio.boat_nitro = true
		audio.motor_pitch = 1.15
		_h.nitro_taps = 1
		var overlay := BoatStreaks.new()
		overlay.enable_guide()
		_h.add_child(overlay)
		overlay.show()
		_r._streaks = overlay
		var gate: MeshInstance3D = _r._ring_nodes[0]
		var pad: MeshInstance3D = _r._ramp_nodes[0]
		_r.player.vel = Vector2(0.0, -40.0)
		_r.camera_lead(main.fcam, 80.0, 1.0)
		# Prime the same tracking window and look state the real camera uses.
		main.fcam.focus_step(Vector3.ZERO, main.fcam.lead, Basis.IDENTITY, 80.0, 8.0, 1.0)
		main._boat_look = Vector2(4.0, 2.0)
		_ok(_r.v2_camera(main.flying) and main.fcam.lead.length() > 1.0, exit + ": boat lead was active")
		main.flying = true
		_ok(not _r.v2_camera(main.flying), exit + ": helicopter uses its own lead path")
		main.flying = false
		var old_tank: V2.Racer = _r.v2_states[0]
		if exit in ["leave", "retry"]:
			_r._out()
			_ok(_r.v2_states.is_empty() and not _r.v2_camera(), exit + ": elimination retired the grid")
			# The result-card view may build up car lead before its next button is pressed.
			main.fcam.lead = Vector3.FORWARD
		match exit:
			"finish":
				var goal: Dictionary = _r.rings.back()
				var at := V2.centre(goal)
				var right := V2.across(goal)
				var forward := Vector2(-right.y, right.x)
				_r.racers[0]["next"] = _r.rings.size() - 1
				_r.racers[0]["prev"] = at - forward * 2.0
				_r.player.pos = at + forward * 2.0
				_r._check_rings(0)
				_r._race_tick(STEP)
				_ok(_r.stage == BoatRace.Stage.DONE, "v2 finish crossing opened the result")
			"abort":
				_h.abort_pressed.emit()
			"leave":
				_h.press(1)
			"retry":
				_h.press(0)
			"recover":
				_ok(_r.recover_player(), "v2 recovery closes the stuck race")
			"mission close":
				_r.run_story = "boat"
				_r.story_closed = func(_id: String) -> bool: return true
				_r._process(STEP)
			"destroyed hull":
				_r.player.free()
				_r._process(STEP)
			"scene exit":
				_pw.remove_child(_r)
		_ok(not _r.v2_camera() and main.fcam.lead == Vector3.ZERO
				and main.fcam._window == Vector3.INF and main._boat_look == Vector2.ZERO,
				exit + ": car lead path starts with a cleared frame")
		_ok(not overlay.visible and overlay.is_queued_for_deletion() and _r._streaks == null
				and not gate.visible and gate.is_queued_for_deletion() and not pad.visible
				and pad.is_queued_for_deletion(), exit + ": old overlay is hidden and queued for deletion")
		_ok(not audio.boat_nitro and audio.motor_pitch == 1.0 and audio._level["boat_nitro_loop"] == 0.0
				and not _r.nitro_on and (not is_instance_valid(_r._flame) or not _r._flame.visible)
				and _h.nitro_taps == 0, exit + ": nitro loop, flame and touch edges were cleared")
		if exit == "retry":
			_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _r.v2_states.size() == 4 and _r.v2_states[0] != old_tank,
					"retry starts a new grid with new tanks and cleared camera")
		else:
			_ok(_r.v2_states.is_empty() and _r._ring_nodes.is_empty() and _r._ramp_nodes.is_empty()
					and not _h.capture_nitro_taps, exit + ": grid state and touch capture were removed")
		_r.v2_camera_reset.disconnect(main.boat_camera_reset)
		_r.sfx = null
		audio.free()
		main.free()
		if exit == "destroyed hull":
			_r.board()
			_ok(is_instance_valid(_r.player) and _r.stage == BoatRace.Stage.COUNTDOWN, "v2 can board a replacement hull")
		if exit == "scene exit":
			_r.free()
	_rig(7, true)
	var main := Main.new()
	main.boat_race = _r
	_r.ring()
	_ok(_r.phase == Activity.Phase.RING and not _r.v2_camera(main.flying) and main.fcam.lead == Vector3.ZERO,
			"v2 flag leaves the ringing phone on the car camera")
	main.free()


func _p_v2() -> void:
	_rig(7, true)
	_r.board()
	var me: Boat = _r.boats[0]
	var sz: Boat = _r.boats[1]
	var tank: V2.Racer = _r.v2_states[0]
	var rival_tank: V2.Racer = _r.v2_states[1]
	var grid_gap := (sz.pos - me.pos).dot(_r.flow_dir.normalized())
	_ok(absf(grid_gap) < 0.001 and tank.energy == 100 and rival_tank.energy == 100, "v2: Szymek starts level on the same charge")
	_ok(_h.nitro_display == [true, 0.5, 2, false] and _r.crates.is_empty(), "v2: two HUD segments and no crates")
	_r.pad_frame(true, false)
	_fr(BoatRace.COUNT + STEP)
	_ok(_r.stage == BoatRace.Stage.RACE and _r._false_t == 0.0 and tank.energy == 100, "v2: held gas at START carries no penalty")
	_r.pad_frame(false, false)
	_fr(STEP)
	_r.pad_frame(true, false)
	_fr(STEP)
	_ok(tank.energy == 125, "v2: a fresh gas press in the rocket window adds 25")

	# Latch a touch even though it has already been released when the control frame reads it.
	_h.nitro_taps = 1
	var lit_frames := 0
	for i in roundi(V2.BURN_TIME / STEP) + 2:
		_r.pad_frame(false, false)
		_fr(STEP)
		lit_frames += int(_r.nitro_on)
	_ok(lit_frames == 99 and tank.energy == 25 and _r.nitro_burns == 1, "v2: a released tap spends exactly 100 for 1.65 s")
	_ok(_h.nitro_display == [true, 0.125, 2, false], "v2: the disc shows energy and burn state")

	tank.energy = 200
	_h.nitro_taps = 1
	_h.nitro_held = true
	for i in roundi((V2.BURN_TIME + 0.35) / STEP):
		_r.pad_frame(false, false)
		_fr(STEP)
	_ok(tank.energy == 100 and _r.nitro_burns == 2 and not _r.nitro_on, "v2: holding the disc never starts another burn")

	_h.nitro_held = false
	_h.nitro_taps = 1
	_r.pad_frame(false, false)
	_fr(STEP)
	tank.energy = 100
	me.wave = func(_x: float, _z: float) -> float: return 0.0
	me.solid = Callable()
	me.others = []
	me.vel = me.forward() * 30.0
	me.air = true
	me.y = 1.1
	me.vy = 6.0
	_fr(0.20)
	_h.nitro_taps = 1
	_r.pad_frame(false, false)
	_fr(STEP)
	_ok(tank.energy == 100 and tank.tricks == 1 and tank.trick and _r.nitro_on, "v2: a mid-burn air tap starts one trick for zero energy")
	_fr(0.8)
	_ok(not me.air and me.body_spin == 0.0 and tank.energy == 150 and _toast("Salto szprotki!"), "v2: an aligned landing awards 50 and resets the cosmetic spin")

	var gate: Dictionary = _r.rings[0]
	var centre := Vector2(float(gate["x"]), float(gate["z"]))
	var heading := Vector2(sin(float(gate["yaw"])), cos(float(gate["yaw"])))
	var right := Vector2(heading.y, -heading.x)
	var wedge := centre + right * float(gate["in"]) * (float(gate["w"]) * 0.5 - 1.0)
	_r.racers[0]["prev"] = wedge - heading
	me.pos = wedge + heading
	tank.energy = 190
	_r._check_rings(0, STEP)
	_ok(tank.energy == 200, "v2: a gold wedge caps energy at 200")

	_r.racers[1]["prev"] = centre - heading
	sz.pos = centre + heading
	rival_tank.energy = 100
	_r._check_rings(1, STEP)
	V2.before_boat(_r, 1, STEP, true)
	_ok(rival_tank.energy == 112 and int(_r.racers[1]["rhythm"]) == 0 and sz.boost == 1.0, "v2: a rival gate pays charge with no rhythm or permanent nitro")

	var pier: Vector3 = _r._piers.values()[0][0]
	me.solid = _r.solid_at
	me.pos = Vector2(pier.x + pier.z + me.radius() - 0.5, pier.y)
	me.vel = Vector2(-32.0, 24.0)
	me._solids()
	_ok(me.bumped > 0.0 and me.speed() >= 24.0, "v2: a baked pier hit at 40 m/s leaves at least 24 m/s")
	_h.abort_pressed.emit()

	_rig(7, true)
	_r.board()
	_fr(BoatRace.COUNT + STEP)
	tank = _r.v2_states[0]
	tank.energy = 200
	_h.nitro_taps = 1
	_r.pad_frame(false, false)
	_fr(V2.BURN_TIME - 0.15)
	_h.nitro_taps = 1
	_r.pad_frame(false, false)
	_fr(STEP)
	_ok(tank.energy == 100 and tank.buffered and _r.nitro_burns == 1, "v2: a late press queues without spending yet")
	_fr(0.16)
	_ok(tank.energy == 0 and not tank.buffered and _r.nitro_burns == 2 and _r.nitro_on, "v2: the buffered press spends one charge at the end of the first burn")
	_h.abort_pressed.emit()


func _p_v2_course() -> void:
	_rig(7, true)
	_r.board()
	_fr(BoatRace.COUNT + STEP)
	var forks: Array[int] = []
	for i in _r.rings.size():
		if _r.rings[i].has("narrow"):
			forks.append(i)
	_ok(forks.size() == 1 and _r.rings[forks[0]]["i"] == V2.FORK_LINE, "v2: Poniatowski has a single shared fork gate")
	if forks.size() != 1:
		return
	var fork_i := forks[0]
	var gate: Dictionary = _r.rings[fork_i]
	var narrow: Dictionary = gate["narrow"]
	var tank: V2.Racer = _r.v2_states[0]
	var right := V2.across(gate)
	var forward := Vector2(-right.y, right.x)
	var wide_at := V2.centre(gate)
	var short_at := V2.centre(narrow)
	var racer: Dictionary = _r.racers[0]
	var r: Boat = _r.boats[0]
	for test: Array in [[wide_at, 12, 0], [short_at, 100, 0],
			[wide_at.lerp(short_at, 0.5), 0, 1], [wide_at + right * 13.2, 0, 1]]:
		var at: Vector2 = test[0]
		racer["next"] = fork_i
		racer["misses"] = 0
		racer["prev"] = at - forward * 2.0
		r.pos = at + forward * 2.0
		tank.energy = 0
		_r._check_rings(0, STEP)
		_r._check_rings(0, STEP)
		_ok(racer["next"] == fork_i + 1 and tank.energy == test[1] and racer["misses"] == test[2],
				"v2: fork crossing at %s advances once, pays %d, misses %d" % test)
	_ok(_toast("SKRÓT!"), "v2: narrow opening shows the shortcut toast")
	_ok(_r._crossing(gate, short_at + forward, short_at - forward) == 0, "v2: a reverse crossing cannot score")
	_ok(_r._ring_aim(2, fork_i, _r.RIVALS[1]).is_equal_approx(wide_at)
			and _r._ring_aim(3, fork_i, _r.RIVALS[2]).is_equal_approx(short_at), "v2: rival drivers take their own opening")

	for opening: Dictionary in [gate, narrow]:
		var c := V2.centre(opening)
		var width := float(opening["w"])
		var a := c - right * width * 0.5
		var b := c + right * width * 0.5
		var pier_gap := INF
		for cell: Array in _r._piers.values():
			for pier: Vector3 in cell:
				var p := Vector2(pier.x, pier.y)
				pier_gap = minf(pier_gap, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) - pier.z)
		var shore_gap := INF
		var samples := ceili(width / 0.25)
		for i in samples + 1:
			var p := a.lerp(b, float(i) / samples)
			shore_gap = minf(shore_gap, _pm.shore_distance(p.x, p.y))
		_ok(pier_gap >= 7.0 and shore_gap >= 11.0, "v2: %.0f m opening clears piers by %.2f m and shore by %.2f m" % [width, pier_gap, shore_gap])

	var training: Dictionary = _r.ramps[0]
	_ok(training.get("training", false) and V2.centre(training).is_equal_approx(_r.line[V2.TRAINING_LINE]),
			"v2: the training ramp is centred on baked line sample %d" % V2.TRAINING_LINE)
	var landing_gap := INF
	for i in range(V2.TRAINING_LINE + 1, V2.TRAINING_LINE + 7):
		var p: Vector2 = _r.line[i]
		for side: float in [-1.0, 0.0, 1.0]:
			var sample := p + V2.across(training) * side * float(training["w"]) * 0.5
			landing_gap = minf(landing_gap, _pm.shore_distance(sample.x, sample.y))
	_ok(landing_gap >= 11.0, "v2: the training ramp has a clear landing as wide as the pad")

	# PT-31/PT-32: both a covered and an off-screen opening need room for the edge marker.
	var inside := Rect2(18, 18, 624, 330)
	var panels: Array[Rect2] = [Rect2(160, 0, 360, 105)]
	var half := Vector2(26, 22)
	for aim: Vector2 in [Vector2(340, 55), Vector2(340, -80)]:
		var edge := BoatStreaks.edge_guide(aim, inside, panels, half)
		var box := Rect2(edge - half, half * 2.0)
		_ok(inside.encloses(box) and not panels[0].intersects(box), "v2: edge guide fits clear of the race panel")

	var camera := BoatRace.FollowCamera.new()
	var basis := Basis(Vector3.RIGHT, -PI / 6.0)
	r.vel = Vector2(0, -40)
	var lead := V2.camera_lead(r, camera, 80.0, 3.0)
	var tracked := V2.frame_focus(r, lead, Vector3.ZERO, basis, 80.0)
	var screen_y := 0.5 + tracked.dot(basis.y) / 80.0
	_ok(lead.distance_to(Vector3(0, 0, -38)) < 0.01 and screen_y >= 0.62 and screen_y <= 0.68,
			"v2: boat velocity leads 38 m at 40 m/s and frames the hull low on screen")
	_r.nitro_on = true
	_ok(_r.view_k(1.0) <= 1.05, "v2: nitro widening stays within 1.05x")
	_r.nitro_on = false

	var szymek: V2.Racer = _r.v2_states[1]
	var rival: Boat = _r.boats[1]
	racer["li"] = V2.DUEL_SETUP
	_r.racers[1]["li"] = V2.DUEL_SETUP - 4.0
	_r.seen = func(_p: Vector3) -> bool: return true
	V2.before_boat(_r, 1, STEP, true)
	_ok(rival.boost == 1.0, "v2: the finale gives no catch-up while Szymek is on screen")
	_r.seen = func(_p: Vector3) -> bool: return false
	V2.before_boat(_r, 1, STEP, true)
	_ok(rival.boost > 1.0, "v2: the finale helps a trailing Szymek off screen")
	racer["li"] = V2.DUEL_START
	tank.energy = 50
	V2._start_duel(_r)
	_ok(szymek.duel_started and szymek.energy == 200 and tank.energy == 150 and _toast("Szymek: Ostatnia prosta! Dawaj!"),
			"v2: the finale starts once and charges both boats")
	for i in roundi(2.0 * (V2.TELL_TIME + V2.BURN_TIME) / STEP) + 4:
		V2.before_boat(_r, 1, STEP, true)
		if i == 0:
			_ok(is_equal_approx(szymek.tell, V2.TELL_TIME) and szymek.energy == 200
					and _r.boats[1]._mesh.mesh == _r.v2_stern_mesh, "v2: stern lights warn before the first charge")
	_ok(szymek.duel_burns == 2 and szymek.energy == 0 and szymek.tell == 0.0, "v2: Szymek signals and uses two charges")
	V2._start_duel(_r)
	_ok(tank.energy == 150 and szymek.energy == 0, "v2: crossing the sprint trigger again cannot refill either boat")
	_h.abort_pressed.emit()


func _p_v2_autopilot() -> void:
	var start := OS.get_environment("BOAT_SEED")
	var first_seed := int(start) if not start.is_empty() else 1
	var close := 0
	var gaps: Array[String] = []
	for seed_value in range(first_seed, first_seed + 10):
		_rig(seed_value, true)
		_r.autopilot = true
		_r.board()
		var tank: V2.Racer = _r.v2_states[0]
		var gap := INF
		var frames := roundi(165.0 / STEP)
		for i in frames:
			if seed_value == first_seed or _r.stage != BoatRace.Stage.RACE:
				_r._process(STEP)
			else:
				# Same movement and rules, without rebuilding effects during the nine gap probes.
				_r._step_race(STEP)
			if gap == INF and not _r.v2_states.is_empty() and _r.v2_states[1].duel_started:
				gap = _r.boats[0].pos.distance_to(_r.boats[1].pos) if not _r.racers[1]["out"] else INF
				if seed_value != first_seed:
					break
			if _r.stage not in [BoatRace.Stage.COUNTDOWN, BoatRace.Stage.RACE]:
				break
		close += int(gap <= 20.0)
		gaps.append("%d:%.1f" % [seed_value, gap])
		if seed_value == first_seed:
			_ok(_r.stage == BoatRace.Stage.DONE and _r.nitro_burns > 0, "v2: the player autopilot burns a charge and finishes (seed %d, line %.1f)"
					% [seed_value, float(_r.racers[0]["li"])])
			_ok(tank.ramps_paid.has(0), "v2: the player autopilot takes and lands the training ramp")
		_h.abort_pressed.emit()
	print("check_boat_race: v2 duel at line 288, %d/10 within 20 m (%s)" % [close, ", ".join(gaps)])
	_ok(close >= 8, "v2: Szymek is within 20 m at line 288 in at least eight of ten seeds")


func _p_v2_frame_growth() -> void:
	var old: Vector2 = await _frame_growth(false)
	var now: Vector2 = await _frame_growth(true)
	print("check_boat_race: 300 race frames grow v1 %d objects / %.0f B, v2 %d objects / %.0f B" % [old.x, old.y, now.x, now.y])
	_ok(now.x <= maxf(old.x, 0.0), "v2 frame growth: object count grows %d (v1 %d)" % [now.x, old.x])
	# MEMORY_STATIC counts live bytes in a debug build, headless too. The shared race code (wakes,
	# foam, rival driver) grows the same in v1, so v2 is held to v1's growth plus 16 KiB.
	_ok(now.y <= maxf(old.y, 0.0) + 16 * 1024, "v2 frame growth: static memory grows %.0f B, v1 %.0f B (v1 + 16 KiB allowed)" % [now.y, old.y])


## Objects and static memory added over 300 fixed race steps after a warm-up, v1 or v2 on seed 1.
func _frame_growth(v2: bool) -> Vector2:
	_rig(1, v2)
	_r.autopilot = true
	_r.set_process(false)
	var hud := Hud.new()
	_pw.add_child(hud)
	_r.hud = hud
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 90.0
	camera.rotation_degrees.x = -60.0
	_pw.add_child(camera)
	camera.make_current()
	_r.board()
	for i in roundi((BoatRace.COUNT + 12.0) / STEP):
		camera.position = _r.player.position + Vector3(0.0, 70.0, 40.0)
		_r._process(STEP)
	for i in 3:
		await process_frame
	if v2:
		var overlay: BoatStreaks = _r._streaks
		_ok(_r.stage == BoatRace.Stage.RACE and overlay != null and overlay._guide_count > 0,
				"v2 frame growth: warm-up reaches live race with an active guide")
	var start_time: float = _r.clock_t
	var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	for i in 300:
		camera.position = _r.player.position + Vector3(0.0, 70.0, 40.0)
		_r._process(STEP)
	var grown := Vector2(int(Performance.get_monitor(Performance.OBJECT_COUNT)) - objects,
			Performance.get_monitor(Performance.MEMORY_STATIC) - memory)
	_ok(_r.stage == BoatRace.Stage.RACE and is_equal_approx(_r.clock_t - start_time, 300 * STEP),
			"frame growth: all 300 steps ran in the race (v2 %s)" % v2)
	_pw.free()
	_pw = null
	return grown


# What the deliberate breaks found missing above: 119 changes made on purpose to boat_race.gd
# were run against this play, and each one it let through got its check here.
func _p_breaks() -> void:
	_rig()
	# The words: who calls and what he is to the player; the offer in both languages, its buttons
	# in order, Szymek's face.
	var call: Dictionary = _r._call_card()
	_ok(call["who"] == "Szymek" and call["about"] == ["Kumpel z przystani. Ma motorówkę i zero cierpliwości.", "Your marina mate. Has a motorboat and zero patience."], "the call: Szymek and what he is to the player, in both languages")
	var offer: Dictionary = _r._offer_card()
	_ok(offer["title"] == ["SZYMEK: „ŚCIGAMY SIĘ?”", "Szymek: \"Race you?\""], "the offer's title in both languages")
	var body: Array = offer["body"]
	_ok(body.size() == 2 and BoatRace.NAME in str(body[0]) and BoatRace.NAME in str(body[1]), "the offer names the race in both languages")
	_ok("Trzy pudła i odpadasz" in str(body[0]) and "Three misses and you're out" in str(body[1]), "the offer says the rule (three misses) in both languages")
	_ok("Złote dają dopalacz" in str(body[0]) and "Gold rings give a boost" in str(body[1]), "the offer says gold rings boost (13 Dec), in both languages")
	_ok(not offer.has("buttons") and offer["face"] == "Szymek", "the offer takes the one answer (the kit's BIORĘ / NIE TERAZ), with Szymek's face")
	# The person in the pontoon's ring wears the marina's navy (beacon.gd: the third box of the person).
	_start_way()
	var shirt: Color = ((_r._beacon._person.get_child(2) as MeshInstance3D).mesh as BoxMesh).material.albedo_color
	_ok(shirt.is_equal_approx(Color("#1f3a5f")), "the person in the pontoon's ring wears the marina's navy")
	# The stage's clock starts again on the grid; the car's place on the bank is kept for the way back.
	_fr(2.0)
	_car.rotation.y = 0.7
	_at(Vector2(3.0, 1.0), 5.0)
	_fr(2 * STEP)
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _r._stage_t < 0.05, "the stage's clock starts again on the grid")
	_ok(_r._car_spot.is_equal_approx(_car.global_position) and is_equal_approx(_r._car_yaw, 0.7), "the car's place and heading on the bank are kept at boarding")
	# Behind a result card the player is still on the water, and the finish's card waits too.
	_ok(_to_out() and _r.boating() and _r.flown, "behind the ODPADASZ card: still on the water")
	_h.press(0)
	var done := _to_done()
	_ok(done and _r.boating() and _r.flown, "behind the finish's card: still on the water")
	_fr(BoatRace.CARD_LIFE + 2.0)
	_ok(_r.stage == BoatRace.Stage.DONE and _h.card.begins_with("META! "), "the finish's card has no life: still up CARD_LIFE + 2 s later")
	_h.press(1)
	_ok(_idle(), "WYJDŹ on the finish's card ends it")
	# PŁYNĘ! taken beside the pontoon, and in the air over it.
	_rig()
	_at(Vector2(-10.0, 8.0))
	_start_way()
	_ok(_r.stage == BoatRace.Stage.COUNTDOWN and _nb == 1, "PŁYNĘ! 12.8 m from the pontoon boards at once")
	_rig()
	_at(Vector2(3.0, -2.0), 0.0, true)
	_start_way()
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _nb == 0, "PŁYNĘ! in the air over the pontoon does not board")
	# The marina's card: its life to the fifth of a second.
	_rig()
	_at(Vector2(20.0, 0.0))
	_r._marina_card()
	_fr(BoatRace.CARD_LIFE - 0.2)
	_ok(_r.stage == BoatRace.Stage.MENU and _h.card != "", "the marina's card is still up 0.2 s before CARD_LIFE")
	_fr(0.4)
	_ok(_idle() and _h.card == "", "the marina's card is gone 0.2 s after CARD_LIFE")
	# The pill: a meeting that is refused leaves it up; a free ride straight from the bank takes it down.
	_fr(2 * STEP)
	_start_way()
	_ok(_r.stage == BoatRace.Stage.TO_PIER and _h.pill == "boat", "the way taken 20 m from the pontoon, the pill still up")
	_ok(not _r.meet() and _h.pill == "boat", "a meeting refused on the way leaves the pill up")
	_h.abort_pressed.emit()
	_fr(2 * STEP)
	_ok(_idle() and _h.pill == "boat", "the pill is up by the pontoon when idle")
	_r.free_ride(1)
	_ok(_r.stage == BoatRace.Stage.FREE and _h.pill == "", "a free ride takes the pill down")
	# The wake: on the water at speed, and off it when the ride ends.
	_r.player.throttle = 1.0
	_fr(6.0)
	_ok(_r._foam_mesh.get_surface_count() > 0, "a free ride at speed leaves a wake on the water")
	_h.abort_pressed.emit()
	_ok(_idle() and _r._foam_mesh.get_surface_count() == 0, "the ✕ takes the wake off the water")
	# A thing standing in the water pushes a hull (the hull's test against the world's bodies):
	# a pile in the course's open water, 45 m down from the grid.
	var g1: Array = _r.grid[1]
	var at := Vector3(float(g1[0]) + _r.flow_dir.x * 45.0, _r.water_y, float(g1[1]) + _r.flow_dir.y * 45.0)
	var beside := at + Vector3(1.0, 0.0, 0.0)
	_ok(_r.solid_at(beside, 1.5) == Vector2.ZERO, "open water pushes nothing")
	var pile := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 2.5
	cyl.height = 8.0
	shape.shape = cyl
	pile.add_child(shape)
	root.add_child(pile)
	pile.global_position = at
	await physics_frame
	await physics_frame
	_ok(_r.solid_at(beside, 1.5).length() > 0.01, "a thing standing in the water pushes a hull")
	pile.queue_free()


## A wide finish crossing is retryable for every racer, and the race ranks crossings within a tick.
func _p_finish_arch() -> void:
	_rig()
	_r.board()
	_fr(BoatRace.COUNT + 0.8)
	var last: int = _r.rings.size() - 1
	var arch: Dictionary = _r.rings[last]
	var yaw := float(arch["yaw"])
	var forward := Vector2(sin(yaw), cos(yaw))
	var centre := Vector2(arch["x"], arch["z"])
	var beside := centre + forward.orthogonal() * (float(arch["w"]) * 0.5 + 10.0)
	var rival: Boat = _r.boats[1]
	var racer: Dictionary = _r.racers[1]
	racer["next"] = last
	racer["prev"] = beside - forward
	rival.place(beside + forward, yaw)
	rival.vel = forward * 16.0
	_r._check_rings(1)
	_ok(int(racer["next"]) == last and not bool(racer["finished"]) and int(racer["misses"]) == 0,
			"B-18 a rival that misses the finish loses its chance to retry the arch")
	for step in roundi(12.0 / STEP):
		if bool(racer["finished"]):
			break
		_r._race_tick(STEP)
	_ok(bool(racer["finished"]), "B-18 the rival finishes on the retry")

	_rig()
	_r.board()
	_fr(BoatRace.COUNT + 0.8)
	# Both boats cover at least 0.2 m on this tick. The rival reaches the line first.
	for k in [0, 1]:
		var b: Boat = _r.boats[k]
		var offset := forward.orthogonal() * (-3.0 if k == 0 else 3.0)
		b.place(centre + offset - forward * (0.20 if k == 0 else 0.04), yaw)
		b.others = []
		b.vel = forward * 21.0
		_r.racers[k]["next"] = last
	_r._race_tick(STEP)
	_ok(_r.last_result().get("place", 0) == 2 and _r._finish_order.slice(0, 2) == [1, 0],
			"B-19 a rival crossing earlier in the same tick ranks behind the player (order %s)" % [_r._finish_order])


## Only road driving contributes the obstacle fed to trams and street traffic.
func _p_boat_road_flags() -> void:
	_rig()
	var game := Main.new()
	game.car = Main.Car.new()
	_pw.add_child(game.car)
	game.boat_race = _r
	game.traffic = Main.Traffic.new()
	game.trams = Main.Trams.new()
	game.rivals = Rivals.new()
	game._feed_life(Vector3.ZERO)
	_ok(game.traffic.player_on_road and game.trams.player_on_road, "driving to the pontoon still affects road traffic")
	_r.board()
	game._feed_life(Vector3.ZERO)
	_ok(not game.traffic.player_on_road and not game.trams.player_on_road,
			"B-20 a boat under a bridge is still a road obstacle for traffic and trams")
	for node: Node in [game.traffic, game.trams, game.rivals, game]:
		node.free()
