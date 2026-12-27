extends Node
## Gameplay reels (F 2026-12-22, "invent well-directed gameplay reels"; plan "20 days of posts and
## gameplay reels"), --reel=play,NAME[,TOP]: plays a mission the way a person does, for a video.
## It holds the HUD's own steering strip, stick and pedals (hud.gd `hold_stick`, `hold_pedal`), so
## the car keeps its physics, its skids and its bumps; it never moves the car, except to its start.
## Unlike the testing autopilots it doesn't pass through walls, and unlike play_as_player.gd it
## drives fast: the speed comes from the bend ahead, and it steers round the car in front.
##
## NAME: heli (a stranger's dead TESŁO along Krakowskie Przedmieście, round Plac Zamkowy and to its
## charger; with --heli --at=-440,-540, the own car out of the picture), pick (the hook, --heli
## --at=260,-950), land (the last 150 m; --heli --at=67.7,-838.1), kebab (the order of --kebab=N), police (away from --police=N by the
## points after TOP: --reel=play,police,58,X,Z,X,Z...). TOP is the most km/h it drives. Every second and every change prints one "play:" line with the reel's clock, so the
## cut finds its moments. Videos only: built by promo_mode.gd when the flag is given.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const PlaytestRoute := preload("res://scripts/playtest_route.gd")

## Sideways grip the driver counts on (m/s²): higher = later braking and more skids.
const GRIP := 8.5
## Its braking (m/s²) when it works out how soon to slow for a bend.
const BRAKING := 8.0
const FULL_LOCK_DEG := 26.0
## The car ahead is passed from this near (m), this far to the side (m).
const PASS_AHEAD := 24.0
const PASS_SIDE := 3.2
const STUCK_S := 1.6
const BACK_S := 1.1

## Over Krakowskie Przedmieście: from the university past the Bristol to the castle and round its
## square (F 2026-12-23: the turn is there, not over the Old Town's market).
const HELI_LINE := [Vector2(-497, -668), Vector2(-560, -800), Vector2(-592, -905), Vector2(-657, -1064), Vector2(-717, -1333), Vector2(-724, -1390)]
## The turn over Plac Zamkowy, one wide arc (F 2026-12-23, "the turn is far too sharp"): its middle, its
## radius (m) and how far round it goes (degrees, from due west of the middle to the way to the charger).
const TURN_AT := Vector2(-650, -1404)
const TURN_R := 74.0
const TURN_DEG := 125.0
## It aims this far ahead on its line (m), and holds this much of the stick in the turn.
const LOOK_AHEAD := 28.0
const TURN_PUSH := 0.72
## People out for a walk on Plac Zamkowy instead of the tree-lighting's crowd.
const WALKERS := 110
## The square's pigeons fly up as the helicopter comes over them (s).
const PIGEONS_AT := 39.0
## The three takes of the tow, one shot each: where the dead car stands and the way the helicopter
## looks (degrees). heli = the flight (its hook is not shown), pick = the hook on a wide road, land =
## the last 150 m to the charger by the old power station. pick,X,Z,DEG tries another place.
const TAKES := {
	"heli": [Vector2(-497, -668), 17.5],
	"pick": [Vector2(90, -1122), 20.0],
	"land": [Vector2(102, -901), 17.5],
}
## The dead car stands across the lane this much, so that its side is seen from behind the helicopter.
const STAND_DEG := 50.0
const HELI_UP := 27.0
## The queue behind it: the first cars this far back (m), then one every JAM_GAP m.
const JAM_FROM := 9.5
const JAM_GAP := 7.6
## The view's height (m): far, as in the game, so that the city shows (F 2026-12-23, "from afar, so the
## details are seen"); a little closer only where the car comes down by the charger.
const VIEW_FAR := 96.0
const VIEW_LAND := 64.0
## It hangs over the car this long (s), so that the camera is still when the shot begins.
const SETTLE_S := 4.0

var kind := ""
var top_kmh := 72.0
var _m: Node
var _t := 0.0
var _said := ""
var _second := -1
var _leg := 0
var _still := 0.0
var _back := 0.0
var _side := 1.0
var _path := PackedVector2Array()  ## the flight's line, a point about every 4 m
var _path_i := 0
var _turn_i := 0  ## where the turn begins
var _walk_mm: MultiMesh
var _walks: Array[Dictionary] = []


static func make(v: PackedStringArray, m: Node) -> Node:
	var r: Node = (load("res://scripts/promo_play.gd") as GDScript).new()
	r.name = "PromoPlay"
	r.kind = v[1] if v.size() > 1 else "kebab"
	if v.size() > 2:
		r.top_kmh = float(v[2])
	r._m = m
	r.process_priority = -10  # the thumbs are down before main.gd reads them
	m.add_child(r)
	return r


## A long take is drawn only in the seconds the cut uses (environment AW_ONLY="14.7-18,38.7-42", movie
## seconds); the rest is black and quick. Unset, everything is drawn.
func _only_drawn() -> void:
	var only := OS.get_environment("AW_ONLY")
	if only == "":
		return
	var now := Engine.get_process_frames() / 30.0
	var on := false
	for part in only.split(","):
		on = on or (now >= float(part.get_slice("-", 0)) and now < float(part.get_slice("-", 1)))
	_m.view.visible = on
	_m.sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


func _process(dt: float) -> void:
	_only_drawn()
	if not bool(_m.get("_started")) or _m.get("hud") == null:
		return
	if _t == 0.0:
		_m._zoom_view(-2)  # the view's + button: the car is seen on a phone held upright
		_m.hud.tips_off = true  # the player pressed SKIP TIPS
		if _m.tod != null and _m.tod.game_clock:
			_m.tod.speed = 0.0  # one light for every shot
	_t += dt
	if _walk_mm != null:
		_walk(dt)
	match kind:
		"heli", "pick", "land":
			_heli(dt)
		_:
			_car(dt)
	_tell()


# --- the car --------------------------------------------------------------------------------------

func _car(dt: float) -> void:
	var hud: Node = _m.hud
	hud.release_all()
	if bool(_m.get("flying")) or not hud.markers or _m.car.parked:
		return
	var goal := _car_goal()
	var st := PlaytestRoute.get_drive_state(goal.x, goal.y, false, top_kmh)
	if st.has("error") or str(st.get("goal_source", "")) == "":
		return
	var speed := float(st["speed_kmh"]) / 3.6
	if kind == "kebab" and int(_m.jobs.stage) != 1 and int(_m.jobs.stage) != 2:  # handed over: he stands by the door
		_still = 0.0
		if speed > 0.4:
			hud.hold_pedal("brake")
		return
	var far := float(st["goal_m"])
	if _back > 0.0:
		_back -= dt
		_thumb(-_side)
		hud.hold_pedal("brake")
		return
	_still = _still + dt if speed < 0.6 and far > 6.0 else 0.0
	var at := Vector2(float(st["x"]), float(st["z"]))
	var fwd := Vector2(-sin(_m.car.rotation.y), -cos(_m.car.rotation.y))
	var aim := Vector2(float(st.get("aim_x", at.x)), float(st.get("aim_z", at.y)))
	aim += Vector2(-fwd.y, fwd.x) * _dodge(at, fwd, speed)
	var bearing := rad_to_deg(fwd.angle_to(aim - at))
	if _still > STUCK_S:
		_back = BACK_S
		_side = signf(bearing) if bearing != 0.0 else 1.0
		_still = 0.0
		print("play: %.1f stuck at %s" % [_t, at.round()])
		return
	_thumb(clampf(bearing / FULL_LOCK_DEG, -1.0, 1.0))
	var want := _want(at, fwd, top_kmh / 3.6)
	if far < 45.0 and kind == "kebab":
		want = minf(want, sqrt(maxf(far - 3.0, 0.0) * 2.0 * 4.5))
	if speed > want + 1.5:
		hud.hold_pedal("brake")
	elif speed < want:
		hud.hold_pedal("gas")


func _car_goal() -> Vector2:
	if kind == "police":
		# Round the blocks, one point after another, so the chase turns.
		var legs: Array = _m.flags.reel.slice(3)
		var pts: Array[Vector2] = []
		for i in range(0, legs.size() - 1, 2):
			pts.append(Vector2(float(legs[i]), float(legs[i + 1])))
		var p := Vector2(_m.car.global_position.x, _m.car.global_position.z)
		if _leg < pts.size() - 1 and p.distance_to(pts[_leg]) < 28.0:
			_leg += 1
		return pts[_leg] if not pts.is_empty() else Vector2(NAN, NAN)
	return Vector2(NAN, NAN)


## The fastest the car may go now so that it can still take the bends ahead on GRIP.
func _want(at: Vector2, fwd: Vector2, top: float) -> float:
	var line: Variant = PlaytestRoute._line
	if line == null:
		return minf(top, 9.0)
	var pts: PackedVector2Array = line.points
	var want := top
	var gone := 0.0
	var from := at
	for i in range(1, pts.size() - 1):
		gone += from.distance_to(pts[i])
		from = pts[i]
		if gone > 70.0:
			break
		# The bend's radius from the turn over the 16 m round this point.
		var a := _back_from(pts, i, 8.0)
		var b := _on_from(pts, i, 8.0)
		var turn := absf((pts[i] - a).angle_to(b - pts[i]))
		if turn < 0.12:
			continue
		var r := 16.0 / turn
		want = minf(want, sqrt(GRIP * r + 2.0 * BRAKING * maxf(gone - 6.0, 0.0)))
	return maxf(want, 6.0)


static func _back_from(pts: PackedVector2Array, i: int, d: float) -> Vector2:
	var k := i
	while k > 0 and pts[k].distance_to(pts[i]) < d:
		k -= 1
	return pts[k]


static func _on_from(pts: PackedVector2Array, i: int, d: float) -> Vector2:
	var k := i
	while k < pts.size() - 1 and pts[k].distance_to(pts[i]) < d:
		k += 1
	return pts[k]


## Metres to the right (+) or left that the aim moves to pass the car ahead; 0 with a clear road.
func _dodge(at: Vector2, fwd: Vector2, speed: float) -> float:
	var right := Vector2(-fwd.y, fwd.x)
	var best := INF
	var side := 0.0
	for d: Object in _m.traffic._active:
		if bool(d.ghost):
			continue
		var p := Vector2(d.pos.x, d.pos.z) - at
		var ahead := p.dot(fwd)
		var off := p.dot(right)
		if ahead < 2.0 or ahead > PASS_AHEAD * clampf(speed / 14.0, 0.5, 1.4) or absf(off) > 2.4 or ahead > best:
			continue
		if absf(float(d.v)) > speed:
			continue
		best = ahead
		side = off - PASS_SIDE  # to the left of it, as one overtakes
	return side


func _thumb(v: float) -> void:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	_m.hud.hold_stick(Vector2(screen.x * 0.25, screen.y * 0.75), Vector2(v, 0.0))


# --- the helicopter -------------------------------------------------------------------------------

func _heli(dt: float) -> void:
	var hud: Node = _m.hud
	hud.release_all()
	var tow: Node = _m.ev_tow
	if tow == null or not bool(_m.get("flying")):
		return
	var h: Node3D = _m.heli
	if _leg == 0:
		_leg = 1 if kind == "heli" else 2
		if kind == "heli":
			_lay_path()
			_walkers()
		_strand(tow)
		# Small scenes under the flight, the still reels' cast (F 2026-12-23): one file per take.
		if FileAccess.file_exists("res://data/still_reels/heli_%s.json" % kind):
			(load("res://scripts/still_reel.gd") as GDScript).call("make", PackedStringArray(["play", "heli_" + kind]), _m.map, _m.heli.get_parent(), _m)
		if not tow.strand.is_empty():
			var c: Vector3 = tow.strand["at"]
			h.place(c + Vector3(0, 14, 0), deg_to_rad(_take()[1]), 14.0)
		_m.fcam.heli_view = VIEW_LAND if kind == "land" else VIEW_FAR
		if _m.flags.hide_hud:
			_m.money_pop.visible = false  # the picture is clean of the pay too
	var at := Vector2(h.global_position.x, h.global_position.z)
	var over: float = h.global_position.y - float(_m.map.ground_height(at.x, at.y))
	if not tow.strand.is_empty():
		var c: Vector3 = tow.strand["at"]
		_fly_to(Vector2(c.x, c.z), at, 0.0 if _t < SETTLE_S else (1.0 if over < 7.0 else -0.6), 10.0)
		return
	if int(tow.stage) == 3:  # set down: up and back, so that the car by the charger is seen
		hud.stick = Vector2(0.0, 0.45)
		hud.climb = 0.5
		return
	var carrying: bool = tow.job.has("resting")
	if kind == "pick":  # up and away over the road it stood on
		var ahead := Vector2.UP.rotated(-deg_to_rad(_take()[1])) * 60.0
		_fly_to(at + ahead, at, clampf((HELI_UP - over) * 0.3, -1.0, 1.0), 1.0)
		return
	var bay_near := false
	if tow.target >= 0:
		var b: Vector3 = tow.chargers[tow.target]["at"]
		bay_near = at.distance_to(Vector2(b.x, b.z)) < 70.0
	var view := VIEW_LAND if bay_near else VIEW_FAR
	_m.fcam.heli_view = lerpf(_m.fcam.heli_view, view, 1.0 - exp(-dt / 1.2))
	if _leg == 1:
		while _path_i < _path.size() - 1 and at.distance_to(_path[_path_i + 1]) <= at.distance_to(_path[_path_i]):
			_path_i += 1
		var k := mini(_path_i + int(LOOK_AHEAD / 4.0), _path.size() - 1)
		if k == _path.size() - 1:
			_leg = 2
		# One height over the street the whole way: the picture doesn't bob over every roof.
		var turning := smoothstep(_turn_i - 14.0, _turn_i, float(_path_i))
		_fly_to(_path[k], at, clampf((HELI_UP - over) * 0.3, -1.0, 1.0), 1.0, lerpf(1.0, TURN_PUSH, turning))
		return
	if tow.target < 0 or not carrying:
		return
	var bay: Vector3 = tow.chargers[tow.target]["at"]
	var goal := Vector2(bay.x, bay.z)
	var near := at.distance_to(goal)
	var roof: float = h.global_position.y - float(_m.map.top_height(at.x, at.y, 10.0))
	var climb := clampf((HELI_UP - minf(roof, over)) * 0.3, -1.0, 1.0)
	if near < 10.0:
		climb = -0.7 if over > 9.0 else 0.0
	_fly_to(goal, at, climb, 45.0)


## The flight's line: HELI_LINE and the turn, a point every 4 m, its corners rounded.
func _lay_path() -> void:
	var c := Curve2D.new()
	for p: Vector2 in HELI_LINE:
		c.add_point(p)
	var straight := c.get_baked_length()
	for i in range(0, int(TURN_DEG) + 1, 5):
		c.add_point(TURN_AT + Vector2.LEFT.rotated(deg_to_rad(i)) * TURN_R)
	var raw := PackedVector2Array()
	for i in int(c.get_baked_length() / 4.0):
		raw.append(c.sample_baked(i * 4.0))
	for i in raw.size():
		var w := mini(6, mini(i, raw.size() - 1 - i))
		var sum := Vector2.ZERO
		for j in range(i - w, i + w + 1):
			sum += raw[j]
		_path.append(sum / (2 * w + 1))
	_turn_i = int(straight / 4.0)


## Ordinary people crossing Plac Zamkowy every way (F 2026-12-23: not a crowd, "just people walking"),
## each to and fro on a clear line, in the square's own terms of what is open paving.
func _walkers() -> void:
	var life: Node3D = _m.zamkowy_life
	if life == null:
		return
	life.after_the_show()
	life.keep_awake = true
	life.flush_in = PIGEONS_AT
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	# The square and the open paving south of it, that the flight comes in over.
	var box := Rect2(life.BOX.position, Vector2(82.0, 150.0))
	var tries := 0
	while _walks.size() < WALKERS and tries < WALKERS * 60:
		tries += 1
		var a := box.position + Vector2(rng.randf() * box.size.x, rng.randf() * box.size.y)
		var b := box.position + Vector2(rng.randf() * box.size.x, rng.randf() * box.size.y)
		if a.distance_to(b) < 22.0 or not life._open(a, 0.8) or not life._open(b, 0.8) or not life._clear_line(a, b):
			continue
		var pair := 2 if rng.randf() < 0.35 else 1
		var pace := rng.randf_range(0.9, 1.4)
		var from := rng.randf() * 2.0
		for k in pair:
			var aside := (b - a).orthogonal().normalized() * 0.7 * k
			_walks.append({"a": a + aside, "b": b + aside, "u": from, "v": pace})
	_walk_mm = MultiMesh.new()
	_walk_mm.transform_format = MultiMesh.TRANSFORM_3D
	_walk_mm.use_custom_data = true
	InstanceBuffers.prepare(_walk_mm)
	_walk_mm.mesh = Models.person_mesh()
	_walk_mm.instance_count = _walks.size()
	InstanceBuffers.whiten(_walk_mm)
	_walk_mm.custom_aabb = AABB(Vector3(box.position.x, -20.0, box.position.y), Vector3(box.size.x, 80.0, box.size.y))
	var coats := ["#2a3350", "#3d4b5c", "#c8402f", "#e8e4da", "#2f5f9e", "#d9a62e", "#4c5a48", "#8f4fb5", "#5a3a22", "#ff7fa8"]
	for i in _walks.size():
		var c := Color(coats[rng.randi() % coats.size()])
		c.a = rng.randf() * 0.99
		_walk_mm.set_instance_custom_data(i, c)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _walk_mm
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.16)
	node.material_override = mat
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	life.add_child(node)
	print("play: %d people walk on Plac Zamkowy" % _walks.size())


func _walk(dt: float) -> void:
	for i in _walks.size():
		var w := _walks[i]
		var a: Vector2 = w["a"]
		var b: Vector2 = w["b"]
		w["u"] = fposmod(float(w["u"]) + dt * float(w["v"]) / a.distance_to(b), 2.0)
		var u: float = w["u"]
		var on := u < 1.0
		var dir := b - a if on else a - b
		_walk_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)), _m.zamkowy_life._floor(a.lerp(b, u if on else 2.0 - u))))


## [where the car stands, the way the helicopter looks] in this take.
func _take() -> Array:
	var v: Array = _m.flags.reel.slice(2)
	return [Vector2(float(v[0]), float(v[1])), float(v[2])] if v.size() > 2 else TAKES[kind]


## The dead car on its spot: Krakowskie is for buses and taxis, so ev_tow.gd `place_stranded` (which
## asks for a town lane) never stands one there; the hook, the rope and the pay are the game's own.
func _strand(tow: Node) -> void:
	var spot: Vector2 = _take()[0]
	var y: float = _m.map.ground_height(spot.x, spot.y)
	tow.strand = {"at": Vector3(spot.x, y, spot.y), "yaw": deg_to_rad(180.0 + _take()[1] + STAND_DEG), "e": -1, "lane": 0, "s": 0.0,
			"street": "Krakowskie", "stranger": true, "driver": null, "age": 0.0, "life": 600.0, "talk": 0.5}
	tow._show_car(tow._strand_car, tow._strand_hazards, tow._strand_body, tow.strand)
	if kind == "pick":
		_jam(spot)


## The cars stuck behind it, all lanes full: why it has to go (F's title: "save the TESŁO").
func _jam(spot: Vector2) -> void:
	var g: LaneGraph = _m.graph
	var deg: float = _take()[1]
	var hit: Array = g.snap(spot, 40.0, Vector2.UP.rotated(deg_to_rad(-deg)), false, false, true)
	if hit.is_empty():
		return
	var paints: Array[Color] = [Color("#c8402f"), Color("#e8e4da"), Color("#2f5f9e"), Color("#d9a62e"), Color("#3a3f46"), Color("#7fa07a")]
	for lane in g.e_lanes[hit[0]]:
		for k in 6:
			var e: int = hit[0]
			var s := float(hit[2]) - JAM_FROM - JAM_GAP * k - 1.3 * ((lane * 2 + k) % 3)
			# A bridge is many short pieces of road: the queue goes on along the piece behind.
			while s < g.e_s0[e]:
				var d := g.direction(e, g.e_s0[e])
				var behind: Array = g.snap(g.point_at(e, g.e_s0[e]) - d * (g.e_s0[e] - s), 6.0, d, false, false, true)
				if behind.is_empty() or behind[0] == e:
					break
				e = behind[0]
				s = behind[2]
			if s < g.e_s0[e] or lane >= g.e_lanes[e]:
				continue
			var p := g.point_at(e, s, g.lane_offset(e, lane))
			var way := g.direction(e, s)
			_m.traffic.add_parked_car(e, s, Vector3(p.x, g.height(e, s), p.y), atan2(way.x, way.y) + PI, lane, lane + k, paints[(lane * 4 + k) % paints.size()])


## The stick as a player holds it: sideways turns the nose to `to`, forward flies; easing within
## `ease` m, and hardly forward while the nose points away.
func _fly_to(to: Vector2, at: Vector2, climb: float, ease: float, most := 1.0) -> void:
	var hud: Node = _m.hud
	var d := to - at
	var yaw: float = _m.heli.rotation.y
	var off := rad_to_deg(Vector2(-sin(yaw), -cos(yaw)).angle_to(d))
	var push := most * clampf(d.length() / ease, 0.0, 1.0) * maxf(cos(deg_to_rad(off)), 0.0)
	if d.length() > 1.5:
		var screen: Vector2 = get_viewport().get_visible_rect().size
		hud.hold_stick(Vector2(screen.x * 0.25, screen.y * 0.75), Vector2.ZERO)
		hud.stick = Vector2(clampf(off / 30.0, -1.0, 1.0), -maxf(push, 0.3) if absf(off) < 80.0 else 0.0)
	hud.climb = climb


## The picture's corners on the ground (x,z: top left, top right, bottom left), to place a scene by its spot in a frame.
func _view_ground(y: float) -> String:
	var cam: Camera3D = _m.sv.get_camera_3d()
	if cam == null:
		return ""
	var size := Vector2(_m.sv.size)
	var out := PackedStringArray()
	for p: Vector2 in [Vector2.ZERO, Vector2(size.x, 0.0), Vector2(0.0, size.y)]:
		var o := cam.project_ray_origin(p)
		var d := cam.project_ray_normal(p)
		var hit := o + d * ((y - o.y) / d.y)
		out.append("%.1f,%.1f" % [hit.x, hit.z])
	return " ".join(out)


# --- the cut's log --------------------------------------------------------------------------------

func _tell() -> void:
	var state := ""
	match kind:
		"heli", "pick", "land":
			state = "stage %d leg %d" % [int(_m.ev_tow.stage), _leg]
			if _m.ev_tow.target >= 0 and int(_t) != _second:
				var bay: Vector3 = _m.ev_tow.chargers[_m.ev_tow.target]["at"]
				var car_at: Vector3 = _m.ev_tow.job.get("at", Vector3.ZERO)
				print("play: bay %s, the car %s, resting %s" % [bay.round(), car_at.round(), _m.ev_tow.job.get("resting")])
		"police":
			state = "phase %d" % int(_m.police.phase)
		_:
			state = "stage %d" % int(_m.jobs.stage)
	if state.get_slice(" leg", 0) != _said or int(_t) != _second:
		_said = state.get_slice(" leg", 0)
		_second = int(_t)
		var n: Node3D = _m.heli if bool(_m.get("flying")) else _m.car
		var v: Vector3 = n.vel
		if bool(_m.get("flying")):
			print("play: view %s" % _view_ground(float(_m.map.ground_height(n.global_position.x, n.global_position.z))))
		print("play: %.1f %s at %d,%d,%d %d km/h frame %d" % [_t, state, n.global_position.x, n.global_position.z,
				n.global_position.y, roundi(v.length() * 3.6), Engine.get_process_frames()])
