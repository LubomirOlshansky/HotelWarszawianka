extends SceneTree
## The rally stage's check (rally.gd, rally_stage.gd, rally_drive.gd, car.gd `rally`, soft_things.gd `keep_clear`; the plan
## docs/plans/2026-12-25-rally-stage.md). Headless, on the committed lane graph with the race bench's flat map; skipped
## without map/centrum.json. For every stage of data/rally_stages.json:
## - R1 it is whole: points STEP apart, no jump of the heading, the circles where it says, its signs before its bends, and with its
##   streets shut nothing driven from a lane of it leaves it;
## - R2 the handling: full steering with the gas on settles in a circle the barrels' rings hold, let go it runs straight again,
##   and the brake stops it: the promise the offer makes ("steer all the way and keep the gas on");
## - R3 a driver who does just that drives it all, from behind the car and from above, inside the fences, by each medal's rule;
## - R4 a circle counts: only to the left, only all the way, and never by driving straight past again and again; a barrel touched costs once; the way back stays on the circle;
## - R5 off is off: left in every way there is, the player has their own car with its own handling at the start, the parked cars,
##   the city's scenes, the streets, the camera and the save are as before; the best time is kept once, for its view;
## - R6 Koszyki and Karowa after the opening: both maps, their QUESTS routes, street starts and words with DEV off.
##   godot --headless --path game --script res://tools/check_rally.gd
## Prints "check_rally: OK (...)" or the problems (exit 1). `-- --grips=0.3,0.5,0.8`: only the stage driven by drivers who use so much
## of the tyres in the bends, a row each (how the medals' times were set).

const Lang := preload("res://scripts/lang.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const Fakes := preload("res://tools/fakes.gd")
const Rally := preload("res://scripts/rally.gd")
const RallyStage := preload("res://scripts/rally_stage.gd")
const RallyDrive := preload("res://scripts/rally_drive.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Settings := preload("res://scripts/settings.gd")
const RallyScene := preload("res://scripts/rally_scene.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Tiers := preload("res://scripts/tiers.gd")

const DT := 1.0 / 60.0
const LIMIT := 240.0
## The car's middle may come this far past the road's edge: the fence stands FENCE_OFF past it, the car is this wide.
const PAST := 0.4

var _bench: RaceBench
var _graph: LaneGraph
var _problems := 0
var _notes := PackedStringArray()
var _grips := ""


## The player's car as the rally sees it, on flat ground with no walls: car.gd's own hook, `_step`.
class Car extends CharacterBody3D:
	var vel := Vector3.ZERO
	var forward_speed := 0.0
	var throttle := 0.0
	var steer := 0.0
	var target_dir := Vector3.ZERO
	var nitro_on := false
	var braking := false
	var parked := false
	var stalled := 0.0
	var top_mult := 1.0
	var accel_mult := 1.0
	var kerb_feel := Callable()
	var _contact := 0.0
	var model := "hatch"
	var rally: RefCounted

	func set_model(id: String) -> void:
		model = id

	func reset_motion() -> void:
		vel = Vector3.ZERO
		if rally != null:
			rally.reset()

	func step(dt: float) -> void:
		if rally == null:
			return
		rotation.y = rally.step(rotation.y, Vector2(vel.x, vel.z), steer, throttle, braking, dt)
		vel = Vector3(rally.vel.x, 0.0, rally.vel.y)
		position += vel * dt


class Map extends Fakes.FlatMap:
	## The whole map's index, and the sector the streamer builds at the moment, with none of the stage's rails.
	var index_data := {}
	var data := {"guards": []}

	func _on_markiewicz(_line: PackedVector2Array) -> bool:
		return false

	func _pts(_flat: Array) -> PackedVector2Array:
		return PackedVector2Array()

	func drive_height(_x: float, _z: float, _near: float) -> float:
		return 0.0


class Soft extends Node:
	var hits := Callable()

	func keep_clear(what: Callable, _gone := Callable()) -> void:
		hits = what


class Scenes extends Node:
	var held := {}

	func _init() -> void:
		add_to_group("place_scenes")

	func hold(id: StringName, on: bool) -> void:
		held[id] = on


var _traffic: Node3D
var _wallet: Node
var _hud: Node
var _car: Car
var _map: Map
var _soft: Soft
var _scenes: Scenes
var _world: Node3D
var _views: Array[int] = []
var _here := [Vector3.ZERO, 0.0, false]


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	_run()


func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--grips="):
			_grips = arg.trim_prefix("--grips=")
	await process_frame
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_rally: OK (skipped: %s)" % _bench.error)
		quit(0)
		return
	_graph = _bench.graph
	_handling()
	_open_world()
	for row: Dictionary in RallyStage.stage_table():
		var s: RallyStage = RallyStage.load_stage(_graph, str(row["id"]))
		_expect(s.error == "", "R1 %s: %s" % [row["id"], s.error])
		if s.error != "":
			continue
		if _grips != "":
			for g in _grips.split(","):
				_driven(row, float(g))
			continue
		_whole(s)
		_fan_clearance(s)
		_circles(s)
		_driven(row)
		_exits(row)
		_street(row, s)
	_bench.close()
	print("check_rally: OK (%s)" % ", ".join(_notes) if _problems == 0 else "check_rally: %d problem(s)" % _problems)
	quit(mini(_problems, 1))


## Read the tops of the trouser boxes in the actual spectator batches on the flat test map.
func _fan_clearance(stage: RallyStage) -> void:
	var scene := RallyScene.new()
	_world.add_child(scene)
	scene.build(stage, _map, Rally.Models.material(), scene)
	var seen := 0
	var clipped := 0
	var under_lamps := 0
	for half: Array in scene._fans:
		for fan: MeshInstance3D in half:
			var arrays := fan.mesh.surface_get_arrays(0)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for j in range(0, (points.size() if indices.is_empty() else indices.size()) - 2, 3):
				var a := j if indices.is_empty() else indices[j]
				if colours[a].to_html(false) != "23252b" or normals[a].y < 0.99:
					continue
				var b := j + 1 if indices.is_empty() else indices[j + 1]
				var c := j + 2 if indices.is_empty() else indices[j + 2]
				var mid := fan.position + (points[a] + points[b] + points[c]) / 3.0
				var p := Vector2(mid.x, mid.z)
				seen += 1
				for lamp: Vector2 in stage.crowd_lamps:
					if p.distance_squared_to(lamp) < 0.50 * 0.50:
						under_lamps += 1
						break
				for i in range(0, scene._lines.size(), 2):
					var q := Geometry2D.get_closest_point_to_segment(p, scene._lines[i], scene._lines[i + 1])
					if p.distance_squared_to(q) < 0.25 * 0.25:
						clipped += 1
						break
	_expect(seen > 0 and clipped == 0, "%s: %d of %d spectator trouser triangles lie within 25 cm of a barrier" % [stage.id, clipped, seen])
	_expect(under_lamps == 0, "%s: %d spectator trouser triangles lie within 50 cm of a lamp" % [stage.id, under_lamps])
	scene.free()


func _open_world() -> void:
	_traffic = Traffic.new()
	root.add_child(_traffic)
	var cam := Camera3D.new()
	root.add_child(cam)
	_traffic.setup(_graph, _bench._map, cam, {})
	_traffic.set_process(false)
	_traffic.set_physics_process(false)
	_traffic.density = 0.9
	_wallet = Wallet.new()
	_wallet.persistent = false
	_hud = Fakes.Hud.new()
	_car = Car.new()
	_map = Map.new()
	_soft = Soft.new()
	_scenes = Scenes.new()
	_world = Node3D.new()
	for n: Node in [_wallet, _hud, _car, _map, _soft, _scenes, _world]:
		root.add_child(n)


func _make(script: GDScript, flag := "", loan: RaceBench.ViewLoan = null) -> Node:
	var a: Node = script.new()
	var ctx := GameCtx.new()
	ctx.flags = {"closed_race_flag": "", "rally_flag": flag, "autopilot": false, "out_dir": ""}
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.map = _map
	ctx.world = _world
	ctx.graph = _graph
	ctx.traffic = _traffic
	ctx.settings = Settings.new()
	ctx.soft_things = _soft
	ctx.car = _car
	ctx.vehicle = func() -> Array: return _here
	if loan != null:
		loan.attach(ctx, root)
	ctx.lend_view = func(v: int) -> void:
		_views.append(v)
		if loan != null:
			loan._lend_view(v)
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_car.position = at
		_car.rotation.y = yaw
	_expect(a.install(ctx), "the activity is not there")
	_world.add_child(a)
	a.setup(_world)
	a.set_process(false)
	return a


# --- R1 ---------------------------------------------------------------------------------------

func _whole(s: RallyStage) -> void:
	for i in range(1, s.way.size()):
		var gap := s.way[i].distance_to(s.way[i - 1])
		if gap > RallyStage.STEP * 1.05 or gap < RallyStage.STEP * 0.8:
			_expect(false, "R1 %s: a step of %.2f m at %d m" % [s.id, gap, i])
			break
		if absf(wrapf(s.yaws[i] - s.yaws[i - 1], -PI, PI)) > 0.45:
			_expect(false, "R1 %s: the way breaks at %d m" % [s.id, i])
			break
	_expect(s.donuts.size() > 0 and s.notes.size() > 2 and s.finish_at > s.line_at, "R1 %s: no circle, no sign or no finish" % s.id)
	for d in s.donuts:
		_expect(d.angle >= TAU - 0.7 and d.angle < TAU * 1.75, "R1 %s: a circle of %.0f degrees" % [s.id, rad_to_deg(d.angle)])
	for m: Array in s.medals:
		_expect(float(m[0]) < float(m[1]) and float(m[1]) < float(m[2]), "R1 %s: the medals' times" % s.id)
	_graph.close_streets(s.shut)
	_expect(_graph.closed.size() == s.shut.size(), "R1 %s: %d of %d streets shut" % [s.id, _graph.closed.size(), s.shut.size()])
	_graph.open_streets()
	_expect(s.shut.size() > 8, "R1 %s: only %d streets shut" % [s.id, s.shut.size()])
	_notes.append("%s %.0f m, %d signs" % [s.id, s.length, s.notes.size()])


# --- R2 ---------------------------------------------------------------------------------------

func _handling() -> void:
	var r := RallyDrive.new()
	var h := 0.0
	var v := Vector2(0, -15.0)
	var p := Vector2.ZERO
	var box := Rect2()
	for i in 480:
		h = r.step(h, v, 1.0, 1.0, false, DT)
		v = r.vel
		p += v * DT
		if i == 240:
			box = Rect2(p, Vector2.ZERO)
		elif i > 240:
			box = box.expand(p)
	var radius := (box.size.x + box.size.y) * 0.25
	_expect(radius > 4.2 and radius < 6.2, "R2: full steering and gas is a circle of %.1f m, the barrels' are 5" % radius)
	_expect(absf(r.slip) > RallyDrive.SLIDING * 2.0, "R2: the circle is no slide (%.0f degrees)" % rad_to_deg(r.slip))
	for i in 45:
		h = r.step(h, v, 0.0, 1.0, false, DT)
		v = r.vel
	_expect(absf(r.slip) < 0.05, "R2: let go, the car still goes sideways after 0.75 s (%.0f degrees)" % rad_to_deg(r.slip))
	for i in 240:
		h = r.step(h, v, 0.0, 0.0, true, DT)
		v = r.vel
		if v.length() < 0.2:
			break
	_expect(v.length() < 0.5, "R2: the brake doesn't stop it")
	_notes.append("a circle of %.1f m" % radius)


# --- R3 ---------------------------------------------------------------------------------------

## The test's driver from the start line to the result.
func _driven(row: Dictionary, grip := 0.5) -> void:
	for above in [false, true] if _grips == "" else [false]:
		var a := _make(Rally, "bot" + (":above" if above else ""))
		_director(a)
		a.bot_grip = grip
		_views.clear()
		var before := [_wallet.zl, _wallet.respect, _wallet.jobs.duplicate(), _wallet._writes]
		a.start()
		var past := 0.0
		var where := 0.0
		var home := false
		var t := 0.0
		while t < LIMIT and a.stage != Rally.Stage.RESULT:
			t += DT
			a._process(DT)
			if a.stage == Rally.Stage.HOME and not home:
				home = true
				_expect(absf(a.best(above) - a.total()) < 0.01, "R3 %s: the best time waits for the card" % row["id"])
			if a.stage == Rally.Stage.RACE:
				_car.step(DT)
				var off: float = a.way.from_loop(Vector2(_car.position.x, _car.position.z))
				if off > past:
					past = off
					where = a.way.at
		_expect(a.stage == Rally.Stage.RESULT, "R3 %s: the driver stands at %.0f m" % [row["id"], a.way.at])
		_expect(past < PAST, "R3 %s: the driver is %.1f m off the road at %.0f m" % [row["id"], past, where])
		_expect(a.hits == 0 and a.resets == 0, "R3 %s: %d barrels touched, %d ways back" % [row["id"], a.hits, a.resets])
		_expect(_views == ([a._race_view()] as Array[int]) and a._race_view() == (Rally.FollowCamera.VIEW_NORMAL if above else int(row["view"])), "R3 %s: the camera lent: %s" % [row["id"], _views])
		var medal: int = a.medal_of(a.total())
		_expect(medal > 0 and medal < 4, "R3 %s: the plain driver gets no medal (%.1f s)" % [row["id"], a.total()])
		_notes.append("%s %.1f s, %d stars, medal %d" % ["above" if above else "behind", a.race_t_home, a.stars, medal])
		_expect(absf(a.best(above) - a.total()) < 0.01 and (above or a.best(true) == INF), "R3 %s: the best time is not kept for its view" % row["id"])
		a.card_pressed(2)
		_expect(a.idle() and _car.model == "hatch", "R3 %s: OK does not give the car back" % row["id"])
		_expect([_wallet.zl, _wallet.respect, _wallet.jobs, _wallet._writes] == [before[0], before[1], before[2], before[3] + 1],
				"R3 %s: finishing must only write the new best, once" % row["id"])
		a.free()
	_wallet.keep.erase(Rally.KEEP)


func _director(a: Node) -> Activities:
	var director := Activities.new()
	director.wallet = _wallet
	director.add(a)
	return director


# --- R4 ---------------------------------------------------------------------------------------

func _circles(s: RallyStage) -> void:
	for i in s.donuts.size():
		var d := s.donuts[i]
		for how: String in ["right", "half", "round"]:
			s.begin()
			for o in s.donuts.slice(0, i):
				o.done = true
			s.at = d.from
			var a0 := (s.point(d.from) - d.at).angle()
			var turn: float = {"right": 2.0 * TAU, "half": -d.angle * 0.6, "round": -d.angle}[how]
			var done := false
			for k in 401:
				var p := d.at + Vector2.from_angle(a0 + turn * k / 400.0) * d.r
				done = s.follow(Vector3(p.x, 0.0, p.y), 9.0) == "round" or done
			_expect(done == (how == "round"), "R4 %s: circle %d driven %s: %s" % [s.id, i, how, done])
		s.begin()


# --- R5 ---------------------------------------------------------------------------------------

func _step(a: Node, done: Callable) -> void:
	for i in 1200:
		if done.call():
			return
		a._process(DT)
	_expect(false, "R5: the run stands at stage %d" % a.stage)


func _exits(row: Dictionary) -> void:
	var id := str(row["id"])
	var spot := Vector2(row["spot"][0], row["spot"][1])
	var density: float = _traffic.density
	for how: String in ["quit_fade", "quit_set", "quit_count", "quit_race", "busted", "other_view", "freed"]:
		var loan := RaceBench.ViewLoan.new() if how == "other_view" else null
		var a := _make(Rally, "", loan)
		var director := _director(a)
		_views.clear()
		_soft.hits = Callable()
		var saved: String = _wallet._save_config().encode_to_text()
		_car.model = "hatch"
		var way: RallyStage = RallyStage.load_stage(_graph, id)
		var cruiser: Variant = null
		if how == "quit_race":
			var on := way.shut[way.shut.size() / 2]
			cruiser = _traffic.add_node_driver(Node3D.new(), Vector3(1.8, 1.4, 4.2), on, 0, (_graph.e_s0[on] + _graph.e_s1[on]) * 0.5)
			_traffic.add_child(cruiser.node)
		a.start()
		if how != "quit_fade":
			_step(a, func() -> bool: return a.stage == Rally.Stage.SET)
			_expect(_car.model == Rally.CAR and _car.rally != null, "R5 %s %s: no rally car" % [id, how])
			_expect(Rally.Models.lent_bodies.has("player_" + Rally.CAR) and Rally.Models.lent_bodies["player_" + Rally.CAR].call().size() == 3,
					"R5 %s %s: models.gd has no body for the lent car" % [id, how])
			_expect(_soft.hits.is_valid() and _scenes.held.values().all(func(on: bool) -> bool: return on) and not _graph.closed.is_empty(), "R5 %s %s: the street is not cleared" % [id, how])
		if not how in ["quit_fade", "quit_set"]:
			_step(a, func() -> bool: return a.stage == Rally.Stage.COUNT)
		if how in ["quit_race", "busted", "other_view", "freed"]:
			_step(a, func() -> bool: return a.stage == Rally.Stage.RACE)
			_expect(a.quest_name().size() == 2 and a.takes_abort(), "R5 %s %s: QUESTS has no row or no QUIT for the run" % [id, how])
			_barrel_once(a, id)
			_behind_rails(a, id)
			_own_rails(a, id)
			if how == "quit_race":
				var cues: int = _hud.cues.count("count")
				var travelled: float = a.way.at
				a._braked = null
				for d in a.way.donuts:
					a.way.at = d.from - 10.0
					a._barrel_next(d, 50.0)
					a._barrel_next(d, 50.0)
				_expect(_hud.cues.count("count") == cues + a.way.donuts.size(), "R5 %s: each upcoming barrel gets one brake cue" % id)
				a.way.at = travelled
				_straight_past(a, id)
				a.resets = 0
			_expect(director.recover_player() and a.resets == 1, "R5 %s: the tow truck takes the car off the stage" % id)
			_expect(a.stop_spot() == Vector3.INF, "R5 %s: the braking help would stop the car" % id)
		if cruiser != null:
			_expect(not _graph.closed.has(cruiser.edge), "R5 %s: a street racer of the town cruises on the shut stage" % id)
			cruiser.persistent = false
			_traffic.remove(cruiser)
			cruiser.node.free()
		match how:
			"quit_race":
				a.abort()
			"busted":
				a.finish("busted")
			"other_view":
				a._result(false)
				a._braked = a.way.donuts[0]
				_expect(loan.preserves(int(row["view"])), "Karowa borrows Behind and preserves both preferences")
				a.card_pressed(1)
				_step(a, func() -> bool: return a.stage == Rally.Stage.RACE)
				_expect(a._from_above and _views == [int(row["view"]), Rally.FollowCamera.VIEW_NORMAL] and a.attempt_name() == "rally_%s_above" % id, "R5 %s: the other view: %s %s" % [id, _views, a.attempt_name()])
				_expect(a._braked == null and _hud.race_view, "R5 %s: the rematch inherits the brake cue or unlocks the phone" % id)
				_expect(loan.preserves(Rally.FollowCamera.VIEW_NORMAL), "Karowa borrows Above without overwriting Rising")
				a.drop(true)
				_expect(loan.preserves(-1), "Karowa restores the saved seat after the rematch")
				loan.hud.free()
				loan.free()
				_wallet.keep.erase(Rally.KEEP)
			"freed":
				a.free()
			"quit_fade", "quit_set", "quit_count":
				_expect(director.abort(), "R5 %s %s: QUIT cannot leave the stage" % [id, how])
			_:
				a.drop(true)
		_expect(_car.rally == null, "R5 %s %s: the car keeps the rally's handling" % [id, how])
		if how != "freed":
			_expect(a.idle() and not _hud.race_view and _car.model == "hatch", "R5 %s %s: the city HUD or the player's own car did not come back" % [id, how])
			_expect(not _soft.hits.is_valid() and _scenes.held.values().all(func(on: bool) -> bool: return not on), "R5 %s %s: the parked cars or the scenes stay away" % [id, how])
			_expect(_views.is_empty() or _views[-1] == -1, "R5 %s %s: the camera stays lent" % [id, how])
			_expect(how == "quit_fade" or Vector2(_car.position.x, _car.position.z).distance_to(spot) < 1.0, "R5 %s %s: the car is not at the start" % [id, how])
			_expect(is_equal_approx(_traffic.density, density), "R5 %s %s: the traffic" % [id, how])
			_expect(_wallet._save_config().encode_to_text() == saved, "R5 %s %s: the save is touched" % [id, how])
			a.free()
		_expect(_graph.closed.is_empty(), "R5 %s %s: the streets stay shut" % [id, how])
	_notes.append("7 ways out")


## A barrel driven into costs once, however long the car stands in it; the way back stands on the circle.
func _barrel_once(a: Node, id: String) -> void:
	var d = a.way.donuts[0]
	var p: Vector2 = a.way.point(d.from)
	a.way.at = d.from - 1.0
	_car.position = Vector3(p.x, 0.0, p.y)
	a._process(DT)
	_car.position = Vector3(d.at.x, 0.0, d.at.y)
	for i in 10:
		a._process(DT)
	_expect(a.hits == 1, "R5 %s: a barrel touched counts %d times" % [id, a.hits])
	_expect(not a.way.donut_now().done, "R5 %s: a car that stands in the barrel has driven round it" % id)
	a._reset()
	a.resets = 0
	_expect(not a._round_hit, "R5 %s: put back before a barrel once touched, the next touch is free and a clean circle pays nothing" % id)
	_parked_once(a, id)
	# A slow phone's frames: the car is before the barrel in one and past it in the next.
	a.hits = 0
	a.way.at = d.from - 1.0
	for off: float in [-20.0, -2.8, 2.8]:
		_car.position = Vector3(d.at.x, 0.0, d.at.y + off)
		_car.rotation.y = 0.0
		a._touch_barrels(d)
	_expect(a.hits == 1, "R5 %s: a barrel driven over between two frames costs nothing" % id)
	# The camera leaves the circle along it, whatever it looked at before.
	a._after = 0.0
	a._after_look = 0.0
	_car.position = Vector3(d.at.x, 0.0, d.at.y + d.r)
	a._round_done(d)
	_expect(absf(wrapf(a._after_look - a._look_round(d), -180.0, 180.0)) < 0.1 and absf(a._after_look) > 5.0, "R5 %s: after the circle the camera looks to %.0f" % [id, a._after_look])
	a._after = 0.0
	# A slide paid before a circle leaves the next one free to pay.
	a._slide_paid = true
	a._judge(DT, d, false, 0.0)
	_expect(not a._slide_paid, "R4 %s: a slide into a circle takes the next slide's second" % id)


## A car told of twice stands once, and is drawn as far as the camera in use needs.
func _parked_once(a: Node, id: String) -> void:
	var had: Array = a._scene._bays.duplicate()
	a._scene.unpark()
	for i in 2:
		a._scene.park(Transform3D(Basis.IDENTITY, Vector3(5.0, 0.0, 5.0)))
	a._scene.seen_from(true)
	a._scene._draw_parked()
	_expect(a._scene._bay_solids.size() == 1, "R5 %s: a parked car told of twice stands %d times" % [id, a._scene._bay_solids.size()])
	_expect(a._scene._parked[0].visibility_range_end == 0.0, "R5 %s: the parked cars are not drawn from above" % id)
	_expect(a._scene._parked[0].is_in_group(MapBuilder.SMALL_CASTERS) and (a._scene._parked[0].cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON) == bool(Tiers.value(Tiers.level, "small_shadows", false)),
			"R5 %s: the parked cars' shadows do not follow the graphics level" % id)
	a._scene.seen_from(false)
	## Two cars spread across a lot exercise the mesh bounds, at creation and after a quality change.
	a._scene.park(Transform3D(Basis.IDENTITY, Vector3(50.0, 0.0, 5.0)))
	a._scene._draw_parked()
	var lot: MeshInstance3D = a._scene._parked[0]
	var radius := lot.mesh.get_aabb().size.length() * 0.5
	var was := Tiers.level
	_expect(radius > 20.0 and is_equal_approx(lot.visibility_range_end, RallyScene.reach("lens_parked") + radius),
			"R5 %s: a new parked lot clipped its near edge" % id)
	Tiers.level = Tiers.LOW if was == Tiers.EXPERIMENTAL else Tiers.EXPERIMENTAL
	a._scene._process(0.0)
	_expect(is_equal_approx(lot.visibility_range_end, RallyScene.reach("lens_parked") + radius),
			"R5 %s: a tier change dropped the parked lot's radius" % id)
	Tiers.level = was
	a._scene.seen_from(false)
	for m: float in [a._scene.stage.line_at, a._scene.stage.finish_at]:  # an arch and its word go together
		var at: Vector2 = a._scene.stage.point(m)
		var top: float = a._scene.stage.ys[a._scene.stage._i(m)] + RallyScene.ARCH_CLEAR - 1.0
		for n: MeshInstance3D in a._scene._fine:
			var loose := 0
			for v: Vector3 in n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				loose += int(v.y > top and Vector2(v.x, v.z).distance_to(at) < a._scene.stage.half_at(m) + 1.0)
			_expect(loose == 0, "R5 %s: the arch at %.0f m stands without its word far off" % [id, m])
	a._scene.unpark()
	for bay: Transform3D in had:
		a._scene.park(bay)


## The street's own rails are read from the whole map, whatever sector is being built.
func _own_rails(a: Node, id: String) -> void:
	var p: Vector2 = a.way.point(20.0)
	_map.index_data = {"guards": [{"p": [p.x, p.y, p.x + 4.0, p.y]}]}
	a._scene._find_guards()
	_expect(a._scene._guards.size() == 2, "R5 %s: a rail of the street is missed while another sector is built" % id)
	_map.index_data = {}
	a._scene._find_guards()


## Nobody stands within reach: from each barrel's circle to each of the people round it lies a solid, and they stand in one
## themselves, so nobody comes at them round the rail's end.
func _behind_rails(a: Node, id: String) -> void:
	var boxes: Array = a._scene._body.get_children().filter(func(n: Node) -> bool: return n is CollisionShape3D and n.shape is BoxShape3D)
	var open := 0
	var seen := 0
	var free := 0
	for d in a.way.donuts:
		for p: Vector3 in a._scene._fan_spots:
			var out: Vector2 = Vector2(p.x, p.z) - d.at
			if out.length() > d.r + 9.0:
				continue
			seen += 1
			var from: Vector2 = d.at + out.normalized() * d.r
			var stopped := boxes.any(func(n: CollisionShape3D) -> bool:
				var size: Vector3 = (n.shape as BoxShape3D).size
				var back := n.transform.affine_inverse()
				return AABB(-size * 0.5, size).intersects_segment(back * Vector3(from.x, p.y + 0.5, from.y), back * (p + Vector3.UP * 0.5)) != null)
			open += int(not stopped)
			free += int(not boxes.any(func(n: CollisionShape3D) -> bool:
				var size: Vector3 = (n.shape as BoxShape3D).size
				return AABB(-size * 0.5, size).grow(0.2).has_point(n.transform.affine_inverse() * (p + Vector3.UP * 0.5))))
	_expect(seen > 4 and open == 0, "R4 %s: %d of %d people by the barrels stand with nothing before them" % [id, open, seen])
	_expect(free == 0, "R4 %s: a car can drive in among %d of %d people by the barrels" % [id, free, seen])


## Driven straight past again and again, a barrel is never a circle: each time the car stands before it again.
func _straight_past(a: Node, id: String) -> void:
	var d = a.way.donuts[0]
	for n in 6:
		var from: int = a.resets
		var line: Vector2 = a.way.way_at(d.from)
		var at: Vector2 = a.way.point(d.from)
		a.way.at = d.from - 1.0
		for k in 600:
			at += line * 15.0 * DT
			_car.position = Vector3(at.x, 0.0, at.y)
			_car.vel = Vector3(line.x, 0.0, line.y) * 15.0
			a._process(DT)
			if a.resets > from:
				break
		_expect(a.resets == from + 1 and not d.done and d.wound == 0.0, "R4 %s: straight past the barrel, time %d: done %s, wound %.1f, %d resets" % [id, n, d.done, d.wound, a.resets - from])
	_car.vel = Vector3.ZERO


# --- R6 ---------------------------------------------------------------------------------------

func _street(row: Dictionary, course: RallyStage) -> void:
	var id := str(row["id"])
	var spot := Vector2(row["spot"][0], row["spot"][1])
	var lane: Array = _graph.snap(spot, 12.0, Vector2.ZERO, true, true, true, true)
	_expect(not lane.is_empty() and _graph.point_at(lane[0], lane[2], _graph.lane_offset(lane[0], lane[1])).distance_to(spot) < 3.0, "R6 %s: the start is on no street's lane" % id)
	var a := _make(Rally)
	var b := _make(ClosedRace)
	var director := _director(a)
	director.add(b)
	_here = [Vector3(spot.x, 0.0, spot.y), 0.0, false]
	for x: Node in [a, b]:
		x.opening_settled = func() -> bool: return false
		x._idle_tick(1.0)
	_expect(a.quest_entries().is_empty() and _hud.pill != "rally_spot", "R6 %s: a player meets the start before the opening is done" % id)
	for x: Node in [a, b]:
		x.opening_settled = func() -> bool: return true
		x._idle_tick(1.0)
	var entries: Array = a.quest_entries() + b.quest_entries()
	var tabs := QuestBook.tabs({"entries": entries, "car": spot})
	for group: String in ["closed_race", "rally"]:
		var found := QuestBook.find(tabs, "job_" + group)
		_expect(found[0] == "rivals", "R6: %s has no public RACES row" % group)
		if found[0] != "rivals":
			continue
		var tab: Dictionary = tabs.filter(func(t: Dictionary) -> bool: return t.key == "rivals")[0]
		var item: Dictionary = tab.items[found[1]]
		var buttons: Array = item.buttons
		_expect(not buttons.is_empty() and buttons[0].key == "map" and buttons[0].entry.group == group and buttons[0].entry.at == item.at,
				"R6: %s has no route to its street start" % group)
		for view: int in [MapMarkers.View.MINIMAP, MapMarkers.View.FULL_MAP]:
			var marks: Dictionary = _hud.markers.shown(MapMarkers.Layer.SERVICE, view, MapMarkers.Context.FREE)
			var k: int = marks.group.find(group)
			_expect(k >= 0 and marks.at[k] == item.at and marks.shape[k] == MapIcons.POI_FLAG,
					"R6: %s has no flag at the quest's start in view %d" % [group, view])
	_expect(_hud.pill == "rally_spot", "R6 %s: no button for a car that stands there (%s)" % [id, _hud.pill])
	var was: String = Lang.code
	for code: String in [Lang.EN, Lang.PL]:
		Lang.set_code(code)
		a._idle_tick(1.0)
		_expect(str(_hud.markers.owned("rally")[0]["extra"]["name"]).begins_with("Rally" if code == Lang.EN else "Rajd"), "R6 %s: the flag keeps its name in the other language" % id)
	Lang.set_code(was)
	_expect(a.quest_entries().size() == 1 and _hud.markers.owned("rally").size() == 1 and _hud.markers.owned("closed_race").size() > 0, "R6 %s: no flag or no row beside the closed races" % id)
	_hud.context_pressed.emit("rally_spot")
	_expect((course.donuts[0].angle / TAU) < 1.25 and (course.donuts[1].angle / TAU) > 1.25
			and "czerwona beczka raz, niebieska półtora" in _hud.body
			and "once round red, one and a half round blue" in _hud.body_en,
			"R6 the pre-start card teaches the two different barrel turns driven on Karowa")
	_expect(a.phase == Rally.Phase.OFFER and b.idle() and _hud.card_is(a), "R6 %s: the button brings no card" % id)
	_here[2] = true
	a._process(DT)
	_expect(a.idle(), "R6 %s: the card stays though the helicopter took off" % id)
	_hud.context_pressed.emit("rally_spot")
	_expect(a.idle(), "R6 %s: the button starts the rally from the air" % id)
	_here[2] = false
	a._idle_tick(1.0)
	_hud.context_pressed.emit("rally_spot")
	_expect(a.phase == Rally.Phase.OFFER, "R6 %s: no card after landing" % id)
	_here[0] = Vector3(spot.x + 60.0, 0.0, spot.y)
	a._process(DT)
	_expect(a.idle(), "R6 %s: the card stays when the car drives away" % id)
	a.starts.aim(spot, "rally")
	_here = [Vector3(spot.x, 0.0, spot.y), 80.0, false]
	a._idle_tick(1.0)
	_expect(a.phase == Rally.Phase.RUN and director.holds_calls() and not a._from_above and _hud.race_view,
			"R6 %s: a chosen start does not begin behind the car with calls held" % id)
	a.drop(true)
	for x: Node in [a, b]:
		x.free()
