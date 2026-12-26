extends SceneTree
## The flight home (scripts/first_flight.gd, F 2026-12-26): the real helicopter, guided from the Palm to
## Kemal's over the city's own roofs (map/index.res, the prebuilt index), with every kind of thumb. Whatever
## the player does it lands at Kemal's in time, at a height a first flight should have, and is never
## carried over a tower or stopped by a wall; a player who steers feels it.
## A second place to start (the game was closed after the tasting and goes on from there) and a taken landing place are flown too.
##   godot --headless --path game --script res://tools/check_first_flight.gd -- --nosave

const FirstFlight := preload("res://scripts/first_flight.gd")
const Heli := preload("res://scripts/heli.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const HeliVisitor := preload("res://scripts/heli_visitor.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Fakes := preload("res://tools/fakes.gd")

const INDEX := "res://map/index.res"
const DT := 1.0 / 60.0
## The meeting's kerb by the Palm (tajny_klient.gd `_find_palm_kerb`) and Kemal's (check_story_goals.gd prints it).
const PALM_KERB := Vector2(-217.8, 280.5)
const KEMAL := Vector2(-1647.3, 752.9)
## Other places the flight may go on from: the start, by Kemal's, south of Centralna, the Pawilon.
const ELSEWHERE := [Vector2(-961.6, 95.0), Vector2(-1450.0, 640.0), Vector2(-1000.0, 800.0), Vector2(-1203.0, -93.0)]
## 1.5 km: hands off about 75 s, the thumb held down all the way the longest.
const TIME_MAX := 120.0
const TIME_MIN := 25.0
const LOW := 55.0
const HIGH := 95.0
## A thumb held to one side moves the flight at least this far off the hands-off one (m).
const FELT := 15.0
const NEAR := 3.0

var _failed := 0
var _map: Node3D
var _heli: Heli
var _landed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not ResourceLoader.exists(INDEX):
		print("check_first_flight: FAIL (no map/index.res: run tools/setup_map.sh)")
		quit(1)
		return
	_map = (load(INDEX) as PackedScene).instantiate()
	root.add_child(_map)
	_heli = Heli.new()
	root.add_child(_heli)
	_heli.set_physics_process(false)
	_heli.ground_height = _map.ground_height
	_heli.top_height = _map.top_height
	_heli.tallest_near = _map.tallest_near
	_heli.set_map(_map)
	_heli.landed.connect(func() -> void: _landed = true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	var random := [Vector2.ZERO]
	var thumbs := {
		"hands off": func(_t: float) -> Vector2: return Vector2.ZERO,
		"full left": func(_t: float) -> Vector2: return Vector2.LEFT,
		"full right": func(_t: float) -> Vector2: return Vector2.RIGHT,
		"up": func(_t: float) -> Vector2: return Vector2.UP,
		"down": func(_t: float) -> Vector2: return Vector2.DOWN,
		"swaying": func(t: float) -> Vector2: return Vector2(sin(t * 0.7), -0.3),
		"random": func(t: float) -> Vector2:
			if fmod(t, 1.5) < DT:
				random[0] = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1))
			return random[0],
	}
	var plain := PackedVector2Array()
	for name: String in thumbs:
		var f := _fly(name, PALM_KERB, thumbs[name], 0)
		if name == "hands off":
			plain = f
		elif name == "full left" or name == "full right":
			var most := _apart(f, plain)
			_expect(most >= FELT, "%s: moves the flight %.0f m to the side" % [name, most])
	for near: Vector2 in ELSEWHERE:
		var at := _open(near)
		_fly("hands off from %.0f, %.0f" % [at.x, at.y], at, thumbs["hands off"], 0)
		_fly("full right from %.0f, %.0f" % [at.x, at.y], at, thumbs["full right"], 0)
	_fly("two places taken", PALM_KERB, thumbs["hands off"], 2)
	_held_thumb()
	_chapter()
	_visitor()
	print("check_first_flight: %s" % ("OK" if _failed == 0 else "FAIL (%d)" % _failed))
	quit(int(_failed > 0))


## The nearest open ground to `near`: a car stands there, not in a house.
func _open(near: Vector2) -> Vector2:
	for r in range(0, 80, 4):
		for k in 16:
			var p := near + Vector2.from_angle(TAU * k / 16.0) * r
			if float(_map.top_height(p.x, p.y, 6.0)) < float(_map.ground_height(p.x, p.y)) + 1.0:
				return p
	return near


## One flight, every rule on it; its track.
func _fly(name: String, from: Vector2, thumb: Callable, refused: int) -> PackedVector2Array:
	var flight := FirstFlight.new()
	var places: Array[Vector3] = []
	for on: float in [0.0, 12.0, 24.0]:
		var p := KEMAL + Vector2(0.951, -0.309) * on
		places.append(Vector3(p.x, _map.ground_height(p.x, p.y), p.y))
	_heli.place(Vector3(from.x, _map.ground_height(from.x, from.y) + 6.0, from.y), 0.0, Heli.CRUISE)
	var usec := Time.get_ticks_usec()
	flight.start(_heli, places)
	usec = Time.get_ticks_usec() - usec
	_landed = false
	var t := 0.0
	var step_usec := 0
	var low := INF
	var high := 0.0
	var blocked := 0
	var wall := ""
	var track := PackedVector2Array()
	var left := refused
	while t < TIME_MAX + 20.0:
		t += DT
		_heli.steer(thumb.call(t))
		_heli.climb = 1.0  # a thumb on ▲ (or the pad's trigger) changes nothing
		var step_from := Time.get_ticks_usec()
		_heli._step(DT)
		step_usec += Time.get_ticks_usec() - step_from
		var p := _heli.global_position
		track.append(Vector2(p.x, p.z))
		blocked += int(_heli.blocked)
		if _heli.blocked and wall == "":
			wall = " (first at %.0f, %.0f, %.0f m up, %.1f s)" % [p.x, p.z, _heli.above_ground, t]
		if flight.leg == FirstFlight.Leg.FLY and t > 5.0:
			low = minf(low, _heli.above_ground)
			high = maxf(high, _heli.above_ground)
		if _landed:
			_landed = false
			if left <= 0:
				break
			left -= 1
			_heli.place(p, _heli.rotation.y, Heli.CRUISE)  # main.gd `_on_heli_landed`: the car can't stand here
	flight.stop()
	var place := places[refused % places.size()]
	var off := Vector2(_heli.global_position.x - place.x, _heli.global_position.z - place.z).length()
	_expect(off < NEAR and t <= TIME_MAX, "%s: lands %.1f m from the place after %.0f s" % [name, off, t])
	if low < INF:
		_expect(low >= LOW and high <= HIGH, "%s: %.0f to %.0f m over the ground" % [name, low, high])
	_expect(blocked == 0, "%s: %d steps against a wall%s" % [name, blocked, wall])
	if from == PALM_KERB:
		_expect(t >= TIME_MIN, "%s: %.0f s is long enough to be a flight" % [name, t])
	_expect(not _heli.guide.is_valid() and _heli.auto_lift, "%s: the helicopter is let go" % name)
	print("  %s: a step takes %.0f us" % [name, step_usec * DT / t])
	print("  %s: the roofs read in %.1f ms, thumb on %.0f %% of the way, first touch %.1f s" % [name, usec / 1000.0,
			100.0 * flight.steered_s / maxf(flight.flown_s, 0.01), flight.first_touch])
	return track


## A phone under 60 fps steps the physics twice between two reads of the stick: a held thumb steers both.
func _held_thumb() -> void:
	var flight := FirstFlight.new()
	var places: Array[Vector3] = [Vector3(KEMAL.x, _map.ground_height(KEMAL.x, KEMAL.y), KEMAL.y)]
	_heli.place(Vector3(PALM_KERB.x, _map.ground_height(PALM_KERB.x, PALM_KERB.y) + 6.0, PALM_KERB.y), 0.0, Heli.CRUISE)
	flight.start(_heli, places)
	_heli.steer(Vector2.RIGHT)
	for k in 4:
		_heli._step(DT)
	flight.stop()
	_expect(flight.steered_s > 3.5 * DT, "a held thumb steered %.0f of 4 steps" % (flight.steered_s / DT))


## The chapter with SZYBA only counted, its kerb on the real lanes.
class Chapter extends "res://scripts/tajny_klient.gd":
	var windows := 0
	var kerb := {}

	func _open_window() -> void:
		windows += 1

	func _kerb_at(_id: String) -> Dictionary:
		return kerb


## The chapter's own part (tajny_klient.gd): the way home takes off, the arrow leads to Kemal's, the lines come
## once each, there is no way out and no pads in the air, and SZYBA opens after the landing, the sticker won.
func _chapter() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	var car := Node3D.new()
	var t := Chapter.new()
	for n: Node in [hud, dlg, car, t]:
		root.add_child(n)
	t.set_process(false)
	t.graph = LaneGraph.new(data["graph"], _map)
	var hit := t.graph.snap(KEMAL, 12.0, Vector2.ZERO, true)
	t.kerb = {"ring": Vector3(KEMAL.x, 0.0, KEMAL.y), "edge": int(hit[0]), "s": float(hit[2])}
	t.hud = hud
	t.dialogue_node = dlg
	t.car = car
	t.heli = _heli
	t.active = true
	t._beacon = Tajny.Beacon.new()
	t.add_child(t._beacon)
	t._beacon.setup(Tajny.COLOUR, Tajny.DARK)
	var air := [false]
	t.take_off = func() -> void:
		_heli.place(Vector3(PALM_KERB.x, _map.ground_height(PALM_KERB.x, PALM_KERB.y) + 6.0, PALM_KERB.y), 0.0, Heli.CRUISE)
		air[0] = true
	t.vehicle = func() -> Array: return [_heli.global_position, 0.0, air[0]]
	_landed = false
	t.phase = Tajny.Phase.RUN
	t._go_home()
	_expect(air[0] and t.stage == Tajny.Stage.FLIGHT, "the way home: the chapter takes off")
	_expect(hud.guided and t.flies_to_target() and t.has_target() and not t._can_abort() and not t.load_words().is_empty(),
			"in the air: no height pads, the arrow leads to Kemal's, no way out, HELI can't land it")
	var said: Array[String] = []
	var s := 0.0
	while s < TIME_MAX and not _landed:
		s += DT
		_heli.steer(Vector2.ZERO)
		_heli._step(DT)
		t._run_tick(DT)
		if not hud.toasts.is_empty() and (said.is_empty() or said[-1] != str(hud.toasts[-1])):
			said.append(str(hud.toasts[-1]))
	_expect(said.size() == 4, "the flight says four things, each once: %s" % [said])
	_expect(t.windows == 0, "SZYBA waits for the landing")
	air[0] = false
	for k in roundi(2.0 / DT):
		t._run_tick(DT)
	_expect(t.windows == 1 and t.stage == Tajny.Stage.PAYOFF and t.won and t.cp == Tajny.Cp.RACED,
			"down: SZYBA opens once by itself, the sticker is the player's and the landing is saved")
	_expect(not hud.guided and not _heli.guide.is_valid() and not t.flies_to_target() and t._can_abort(), "down: the helicopter is let go")
	air[0] = true
	t.stage = Tajny.Stage.NONE
	t._to_fly()
	t._ended()
	_expect(not hud.guided and not _heli.guide.is_valid(), "a chapter that ends in the air lets the helicopter go")
	for n: Node in [t, car, dlg, hud]:
		n.free()


## Kebabulo's helicopter comes down ahead of the car (heli_visitor.gd): on open ground clear of the lanes and
## the trees for its whole rotor, standing before a car at town pace is past it, never for a car that comes
## another way, solid once down, and gone when it is left behind.
func _visitor() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var pad := HeliVisitor.PAD
	var rotor := Heli.HeliBody.BLADE_REACH
	_expect(float(_map.top_height(pad.x, pad.y, rotor)) < float(_map.ground_height(pad.x, pad.y)) + 1.0, "visitor: open ground under it")
	var tree := INF
	var trees: Array = data["trees3d"]
	for i in range(0, trees.size() - 5, 6):
		tree = minf(tree, Vector2(trees[i], trees[i + 1]).distance_to(pad) - float(trees[i + 3]))
	_expect(tree > rotor - 0.5, "visitor: the nearest crown %.1f m from its middle (rotor %.1f)" % [tree, rotor])
	var graph := LaneGraph.new(data["graph"], _map)
	var hit := graph.snap(pad, 30.0, Vector2.ZERO, false)
	var lane := graph.point_at(int(hit[0]), float(hit[2]), graph.lane_offset(int(hit[0]), int(hit[1]))).distance_to(pad)
	_expect(lane > rotor + 1.5, "visitor: the nearest lane's middle %.1f m from it" % lane)
	var v := HeliVisitor.new()
	root.add_child(v)
	v.prepare(_map)
	v.heli.set_physics_process(false)
	_expect(v.heli.rich and not v.heli.visible, "visitor: built out of sight, in the body of few draw calls")
	v.tick(pad + Vector2(100.0, 0.0), Vector2(0.0, -1.0), 0.0)
	_expect(v.state == HeliVisitor.State.READY, "visitor: not for a car on Marszałkowska")
	var ahead := HeliVisitor.ALONG
	var back := 118.0
	var t := 0.0
	while v.state != HeliVisitor.State.STANDS and t < 30.0:
		t += DT
		v.tick(pad - ahead * back, ahead, 0.0)
		back -= 11.0 * DT  # 40 km/h
		if v.state == HeliVisitor.State.COMING:
			v.heli._step(DT)
	_expect(v.state == HeliVisitor.State.STANDS and back > 0.0 and v.heli.global_position.distance_to(
			Vector3(pad.x, _map.ground_height(pad.x, pad.y), pad.y)) < 2.0, "visitor: down after %.1f s, the car still %.0f m away" % [t, back])
	_expect(v.get_child_count() == 2, "visitor: a car can't drive through it")
	v.tick(pad + ahead * 160.0, ahead, 0.0)
	_expect(v.state == HeliVisitor.State.DONE and v.heli == null, "visitor: gone once left behind")
	v.free()


## The furthest any point of `a` lies from the track `b` (m), by eye on one second steps.
func _apart(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var most := 0.0
	for i in range(0, a.size(), 60):
		var near := INF
		for k in range(0, b.size(), 15):
			near = minf(near, a[i].distance_to(b[k]))
		most = maxf(most, near)
	return most


func _expect(ok: bool, what: String) -> void:
	print("%s | %s" % ["ok" if ok else "FAIL", what])
	_failed += int(not ok)
