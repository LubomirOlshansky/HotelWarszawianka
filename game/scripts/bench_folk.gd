extends Node3D
## People on the city's benches (F 2026-12-31: "people sit, and when I drive up they run away and look
## back"): the benches near the view are taken by one or two people, by the hour, the month and the
## rain. When the player's car comes at them they spring up, run clear, turn round and shake a fist, and
## walk back once it has gone; when it only roars past, they hop in their seats. Nobody is ever hit, and
## nobody here is a child.
##
## The benches are the nodes of map_builder.gd's group SEATS, each with a list of places in its meta, so a
## bench drawn by anybody else joins by carrying both. crowds.gd makes the one node of the game and gives
## it the clock, the car and the voice. One MultiMesh of its own: +1 draw call while somebody sits near.

const Models := preload("res://scripts/models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Walkers := preload("res://scripts/pedestrians.gd")
const TickTurns := preload("res://scripts/tick_turns.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

## At most this many people (the Low tier halves it), on benches this near the view (m).
const MAX := 40
const REACH := 120.0
## The benches are looked through again after this long (s) or this far (m).
const SCAN := 1.0
const SCAN_MOVE := 12.0
## A bench that starts or stops being drawn does so out of the picture, or this far away (m).
const POP := 95.0
## A node's places worked out once for the world (`_places`), kept in its meta: x, y, z, yaw each.
const WORLD := &"seats_world"
## And where the view has to be for any of them to count.
const BOUNDS := &"seats_bounds"
## Nobody gets further from their bench than this (m; the culling box).
const STRAY := 14.0
## Seats along a bench (m from its middle), by how many sit there.
const PLACES := [[0.0], [-0.46, 0.46]]
## The figure's hips sit this far in front of the backrest's side of the seat (m).
const SEAT_BACK := 0.04
## Metres between two people who sit: some benches of the map stand end into end, and the second one then
## stays empty, or its people would sit through the first one's.
const ELBOWS := 0.55

## The shapes of `mesh()`: on foot, a fist in the air, seated, in mid-leap.
enum Shape { FOOT, FIST, SEAT, LEAP }
enum Do { SIT, HOP, LEAP, RUN, LOOK, BACK }

## The car comes at a bench: this far ahead (s of driving, and m more), this near its line (m past its
## side), or this near at any speed (m).
const LOOK_AHEAD := 1.3
const AHEAD_MORE := 3.5
const WIDE := 1.5
const NEAR := 3.2
const HALF_W := 0.95
## A car faster than this (km/h) passing this near (m) makes them hop in their seats.
const PASS_KMH := 45.0
const PASS_NEAR := 7.0
const HOP_T := 0.42
const HOP_H := 0.24
## The leap off the bench: how long (s), how far and how high (m); then they run this fast (m/s) to a
## place this far off (m).
const LEAP_T := 0.45
const LEAP_FAR := 2.3
const LEAP_H := 0.75
const RUN := 4.6
const RUN_FAR := [8.0, 5.0, 3.0]
## They look back for this long at least (s) and return once the car is this far off (m), at this pace.
const STARE := 2.6
const CAR_GONE := 16.0
const PACE := 1.35
## The next one off the bench starts this much later (s).
const STAGGER := 0.12
## A bench speaks at most this often (s).
const TALK_GAP := 9.0
## Those who look back try to get a word in this often (s), with the car this near (m): dialogue.gd turns them down
## while it drives fast, and takes the line once it slows or stops.
const TALK_TRY := 0.5
const TALK_NEAR := 40.0

const TROUSERS := [0.05, 0.3, 0.45]
const COATS := ["#c8452f", "#2f6fb5", "#e0b23a", "#3b8f5a", "#efe9dc", "#7a4fa8", "#d9708f", "#34363b", "#c96b2c", "#4f9dbd", "#8f2f3c", "#8b7a5a"]


## One bench with people on it.
class Bench extends RefCounted:
	var key := Vector2i.ZERO
	var source: Node3D
	var at := Vector3.ZERO
	var yaw := 0.0
	var folk: Array[Sitter] = []
	var fled := false
	var passed := false
	## Somebody of this flight has had their say.
	var spoke := false


class Sitter extends RefCounted:
	var home := Vector3.ZERO
	var pos := Vector3.ZERO
	var from := Vector3.ZERO
	var to := Vector3.ZERO
	var yaw := 0.0
	var act := Do.SIT
	## Seconds in `act`; below 0 it has not begun.
	var t := 0.0
	var shirt := Color.WHITE
	## actor.gdshader's number for the trousers and the look.
	var dress := 0.0
	var size := 1.0
	## Their instance in the MultiMesh, -1 undrawn.
	var slot := -1


var map: Node3D
## -> {hour, weekday}; {live, month, rain...}; the view's focus; [position, km/h, flying]; on screen? (crowds.gd).
var clock: Callable
var calendar: Callable
var focus: Callable
var vehicle: Callable
var on_screen: Callable
var dialogue: Node
## crowds.gd `amount`: 1, the Low tier's half, 2 for --crowd=2.
var amount := 1.0:
	set(value):
		var before := _cap()
		amount = value
		var cap := _cap()
		if cap == before:
			return
		if cap < before:
			_trim(cap)
		_scan_t = 0.0

## A sitter had to get out of the player's way.
signal person_disturbed

## Counters (the check, the log).
var flights := 0
var hops := 0
var lines := 0
var spent_usec := 0
var slowest_usec := 0
var slowest_scan_usec := 0

var benches: Dictionary[Vector2i, Bench] = {}
var _mmi: MultiMeshInstance3D
var _mm: MultiMesh
var _buf := PackedFloat32Array()
var _scan_t := 0.0
var _scan_at := Vector2.INF
var _talk_t := 0.0
var _car := Vector3.INF
var _vel := Vector2.ZERO
## Somebody came or went: all are written anew. Somebody moved: only theirs.
var _dirty := false
var _moved := false

static var _mesh: ArrayMesh


## The figure's four shapes, for the light mesh; people_models.gd `bench_shapes` draws the detailed one.
static func mesh() -> ArrayMesh:
	if _mesh == null:
		_mesh = Models.figure(Models.family([Models.person_shape(), Models.person_shape(PeopleModels.FIST),
				Models.person_shape(Models.PERSON_SIT), Models.person_shape(Models.PERSON_LEAP)]), "bench")
	return _mesh


## The share of benches with somebody on them.
static func level(hour: float, month: int, rain: bool) -> float:
	if rain:
		return 0.0
	var by_hour := 0.75
	if hour < 5.0:
		by_hour = 0.12
	elif hour < 8.0:
		by_hour = 0.3
	elif hour >= 23.0:
		by_hour = 0.25
	elif hour >= 20.5:
		by_hour = 0.5
	var by_month := 1.0 if month >= 5 and month <= 9 else (0.75 if month == 4 or month == 10 else 0.4)
	return by_hour * by_month


## How many sit on the bench `key` at `share` (0..3): the same bench always has the same answer.
## Two at most: three of these square figures in a row look like one lump.
static func seated(key: Vector2i, share: float) -> int:
	var h := absi(hash(key))
	if float(h % 1000) / 1000.0 >= share:
		return 0
	return 1 if (h / 1000) % 5 == 0 else 2


func _ready() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	InstanceBuffers.prepare(_mm)
	_mm.mesh = mesh()
	_mm.instance_count = MAX
	_mm.visible_instance_count = 0
	_buf.resize(MAX * 16)
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.22)
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "BenchPeople"
	_mmi.multimesh = _mm
	_mmi.material_override = mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mmi.visible = false
	add_child(_mmi)


func _process(dt: float) -> void:
	if dt <= 0.0 or not clock.is_valid():
		return
	var t0 := Time.get_ticks_usec()
	var eye: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var eye2 := Vector2(eye.x, eye.z)
	_scan_t -= dt
	if (_scan_t <= 0.0 or eye2.distance_squared_to(_scan_at) > SCAN_MOVE * SCAN_MOVE) and TickTurns.mine(self, -_scan_t):
		_scan_t = SCAN
		_scan_at = eye2
		var t1 := Time.get_ticks_usec()
		_scan(eye2)
		slowest_scan_usec = maxi(slowest_scan_usec, Time.get_ticks_usec() - t1)
	step(dt)
	var spent := Time.get_ticks_usec() - t0
	spent_usec += spent
	slowest_usec = maxi(slowest_usec, spent)


## Everybody `dt` s on: the car, who runs from it, and the picture if anybody moved.
func step(dt: float) -> void:
	_talk_t = maxf(0.0, _talk_t - dt)
	var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, true]
	var car: Vector3 = veh[0]
	var kmh: float = veh[1]
	var flying: bool = veh[2]
	_vel = Vector2.ZERO
	if not flying and car.is_finite() and _car.is_finite():
		var moved := Vector2(car.x - _car.x, car.z - _car.z)
		# Its way from its last step, its speed from its own dial (a moved or reset car jumps).
		if moved.length() < 6.0 and moved.length_squared() > 0.000001:
			_vel = moved.normalized() * kmh / 3.6
	_car = Vector3.INF if flying else car
	# Further off than this the car means nothing to a bench where all sit (m, squared).
	var reach := maxf(PASS_NEAR * 1.5, _vel.length() * LOOK_AHEAD + AHEAD_MORE) + 2.0
	reach *= reach
	for key: Vector2i in benches:
		var b := benches[key]
		if not b.fled and not b.passed:
			var dx := b.at.x - _car.x
			var dz := b.at.z - _car.z
			if not (dx * dx + dz * dz < reach):
				continue
		if _car.is_finite():
			_watch(b)
		for p in b.folk:
			if p.act != Do.SIT:
				_move(b, p, dt)
				if p.slot >= 0:
					_write(p)
					_moved = true
	if _dirty:
		_draw_all()
	elif _moved:
		InstanceBuffers.send(_mm.get_rid(), _buf)
	_moved = false


# --- the phone's measure (dev_harness.gd --probe) -------------------------------------------

## Seconds between two flights of the drill, and until its people are put back in their seats.
const DRILL_EVERY := 0.5
const DRILL_BACK := 5.0
var _drill := {}


## At `now` (s): every DRILL_EVERY s the next bench empties, as if a car came at it, and is full again
## DRILL_BACK s later: the same load each time, with the real car standing.
func drill(now: float) -> void:
	for key: Vector2i in _drill.keys():
		if now - float(_drill[key]) < DRILL_BACK:
			continue
		if benches.has(key) and benches[key].fled:
			for p in benches[key].folk:
				p.act = Do.SIT
				p.pos = p.home
				p.yaw = benches[key].yaw
			benches[key].fled = false
			_dirty = true
		_drill.erase(key)
	if _drill.values().any(func(t: float) -> bool: return now - t < DRILL_EVERY):
		return
	for key: Vector2i in benches:
		if not _drill.has(key):
			_drill[key] = now
			_flee(benches[key], Vector2.RIGHT)
			return


func measure() -> void:
	spent_usec = 0
	slowest_usec = 0
	slowest_scan_usec = 0
	flights = 0


func measured(frames: int) -> String:
	var many := 0
	for b: Bench in benches.values():
		many += b.folk.size()
	return "%d on %d benches, drawn %s, %d flights, %.3f ms a frame, slowest %.3f ms, slowest scan %.3f ms" % [many, benches.size(),
			_mmi.visible, flights, spent_usec / 1000.0 / maxi(frames, 1), slowest_usec / 1000.0, slowest_scan_usec / 1000.0]


# --- who sits where ------------------------------------------------------------------------

func _cap() -> int:
	return clampi(roundi(MAX * amount), 0, MAX)


## Keep nearby benches and their groups together when the tier cuts the population.
func _trim(cap: int) -> void:
	var eye: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var nearest := benches.values()
	nearest.sort_custom(func(a: Bench, b: Bench) -> bool: return a.at.distance_squared_to(eye) < b.at.distance_squared_to(eye))
	var used := 0
	for b: Bench in nearest:
		var next := used + b.folk.size()
		if next <= cap:
			used = next
		else:
			benches.erase(b.key)
			_dirty = true


## Takes in the benches near the view and lets go of the far ones, never in the picture and near.
func _scan(eye: Vector2) -> void:
	var now: Dictionary = clock.call()
	var cal: Dictionary = calendar.call() if calendar.is_valid() else {}
	var month := int(cal.get("month", 7)) if bool(cal.get("live", false)) else 7
	var share := level(float(now["hour"]), month, bool(cal.get("rain", false)))
	var cap := _cap()
	var used := 0
	for key: Vector2i in benches.keys():
		var b := benches[key]
		var far := Vector2(b.at.x, b.at.z).distance_to(eye)
		if far > REACH * 1.15 or (not b.fled and seated(key, share) == 0 and _unseen(b.at, far)):
			benches.erase(key)
			_dirty = true
		else:
			used += b.folk.size()
	# (Two short of full is full: else a crowded street is looked through each time for the one free place.)
	if share <= 0.0 or used > cap - 2 or not is_inside_tree():
		return
	var found: Array = []
	for n: Node3D in get_tree().get_nodes_in_group(MapBuilder.SEATS):
		if not n.is_visible_in_tree():
			continue
		var list := _places(n)
		if not (n.get_meta(BOUNDS, Rect2()) as Rect2).has_point(eye):
			continue
		for i in range(0, list.size(), 4):
			var dx := list[i] - eye.x
			var dz := list[i + 2] - eye.y
			if absf(dx) > REACH or absf(dz) > REACH:
				continue
			var key := Vector2i(roundi(list[i] * 2.0), roundi(list[i + 2] * 2.0))
			if benches.has(key):
				continue
			var many := seated(key, share)
			var far := sqrt(dx * dx + dz * dz)
			var at := Vector3(list[i], list[i + 1], list[i + 2])
			if many > 0 and far < REACH and _unseen(at, far):
				found.append([far, key, at, list[i + 3], many, n])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for f: Array in found:
		if used + int(f[4]) > cap:
			break
		if _seat(f[1], f[2], f[3], f[4], f[5]):
			used += int(f[4])


## A batch owns its occupants. Culling or streaming it out also retires their poses and slots.
func _batch_visibility(source: Node3D) -> void:
	if not source.is_visible_in_tree():
		_drop_batch(source)


func _drop_batch(source: Node3D) -> void:
	for key: Vector2i in benches.keys():
		if benches[key].source == source:
			benches.erase(key)
			_dirty = true


## The places of a node of SEATS in the world.
static func _places(node: Node3D) -> PackedFloat32Array:
	if node == null:
		return PackedFloat32Array()
	if node.has_meta(WORLD):
		return node.get_meta(WORLD)
	var list: PackedFloat32Array = node.get_meta(MapBuilder.SEATS, PackedFloat32Array())
	var out := PackedFloat32Array()
	var bounds := Rect2()
	var x := node.global_transform
	var turn := x.basis.get_euler().y
	for i in range(0, list.size() - 3, 4):
		var at := x * Vector3(list[i], list[i + 1], list[i + 2])
		out.append_array([at.x, at.y, at.z, list[i + 3] + turn])
		var here := Rect2(at.x, at.z, 0.0, 0.0)
		bounds = here if i == 0 else bounds.merge(here)
	node.set_meta(WORLD, out)
	node.set_meta(BOUNDS, bounds.grow(REACH) if not out.is_empty() else Rect2())
	return out


func _unseen(at: Vector3, far: float) -> bool:
	return far > POP or not on_screen.is_valid() or not on_screen.call(at, 1.2) or benches.is_empty()


func _taken(at: Vector3, home: Vector3) -> bool:
	for b: Bench in benches.values():
		if b.at.distance_squared_to(at) < 9.0:
			for p in b.folk:
				if p.home.distance_squared_to(home) < ELBOWS * ELBOWS:
					return true
	return false


## False where the place is taken already.
func _seat(key: Vector2i, at: Vector3, yaw: float, many: int, source: Node3D) -> bool:
	var b := Bench.new()
	b.key = key
	b.source = source
	b.at = at
	b.yaw = yaw
	var h := absi(hash(key * 31 + Vector2i(7, 3)))
	var along := Vector3(cos(yaw), 0.0, -sin(yaw))
	var front := Vector3(-sin(yaw), 0.0, -cos(yaw))
	for i in many:
		var p := Sitter.new()
		p.home = at + along * float(PLACES[many - 1][i]) - front * SEAT_BACK
		if _taken(at, p.home):
			return false
		p.pos = p.home
		p.yaw = yaw
		p.shirt = Color(str(COATS[(h + i * 5) % COATS.size()]))
		p.dress = 16.0 * Models.person_look(h % 100000 + i) + float(TROUSERS[(h / 7 + i) % TROUSERS.size()])
		p.size = 0.94 + 0.03 * float((h / 11 + i * 2) % 5)
		b.folk.append(p)
	benches[key] = b
	var drop := _drop_batch.bind(source)
	if not source.tree_exiting.is_connected(drop):
		source.tree_exiting.connect(drop)
		source.visibility_changed.connect(_batch_visibility.bind(source))
	_dirty = true
	return true


# --- the car --------------------------------------------------------------------------------

func _watch(b: Bench) -> void:
	var d := Vector2(b.at.x - _car.x, b.at.z - _car.z)
	var far := d.length()
	if far > 60.0 or absf(b.at.y - _car.y) > Walkers.DIVE_LEVEL:
		b.passed = false
		return
	var speed := _vel.length()
	if b.fled:
		_keep_clear(b, speed)
		return
	var fwd := _vel / speed if speed > 0.1 else Vector2.ZERO
	var side := Vector2(-fwd.y, fwd.x)
	var ahead := d.dot(fwd)
	var lat := d.dot(side)
	if far < NEAR or (speed * 3.6 >= Walkers.DIVE_KMH
			and Walkers.in_the_way(ahead, lat, speed * LOOK_AHEAD + AHEAD_MORE, HALF_W + WIDE - Walkers.DIVE_PAD)):
		_flee(b, fwd)
		person_disturbed.emit()
	elif not b.passed and speed * 3.6 > PASS_KMH and ahead > -1.0 and ahead < 7.0 and absf(lat) < PASS_NEAR:
		b.passed = true
		hops += 1
		for i in b.folk.size():
			b.folk[i].act = Do.HOP
			b.folk[i].t = -0.07 * i
		_talk(b, b.folk[0], "pass")
	elif far > 25.0:
		b.passed = false


## Those already off the bench: whoever the car comes at again leaps again.
func _keep_clear(b: Bench, speed: float) -> void:
	if speed * 3.6 < Walkers.DIVE_KMH:
		return
	var fwd := _vel / speed
	var side := Vector2(-fwd.y, fwd.x)
	for p in b.folk:
		if p.act == Do.LEAP or p.act == Do.RUN:
			continue
		var d := Vector2(p.pos.x - _car.x, p.pos.z - _car.z)
		if Walkers.in_the_way(d.dot(fwd), d.dot(side), speed * Walkers.DIVE_LOOK + 2.5, HALF_W):
			_send(p, _way_out(p.pos, fwd), 0.0)
			person_disturbed.emit()


func _flee(b: Bench, fwd: Vector2) -> void:
	b.fled = true
	flights += 1
	# The nearest to the car goes first.
	var order := b.folk.duplicate()
	order.sort_custom(func(p: Sitter, q: Sitter) -> bool:
		return p.pos.distance_squared_to(_car) < q.pos.distance_squared_to(_car))
	for i in order.size():
		_send(order[i], _way_out((order[i] as Sitter).pos, fwd, i), STAGGER * i)
	b.spoke = false


func _send(p: Sitter, to: Vector3, wait: float) -> void:
	p.from = p.pos
	p.to = to
	p.act = Do.LEAP
	p.t = -wait


## Where somebody at `at` runs: the open spot that gets them furthest off the car's line and off its bonnet.
## `nth` of the bench fans out a little, so that they don't run in one another.
func _way_out(at: Vector3, fwd: Vector2, nth := 0) -> Vector3:
	var here := Vector2(at.x - _car.x, at.z - _car.z)
	if fwd == Vector2.ZERO:
		fwd = here.normalized() if here.length_squared() > 0.01 else Vector2.RIGHT
	var side := Vector2(-fwd.y, fwd.x)
	var lat := here.dot(side)
	var hand := 1.0 if lat >= 0.0 else -1.0
	var best := at + _flat(side * hand * maxf(HALF_W + Walkers.DIVE_CLEAR - absf(lat), 0.8))
	for far: float in RUN_FAR:
		# The best way first: looking at the ground and for walls is the dear part.
		var ways: Array = []
		for k in 8:
			var way := (side * hand).rotated(TAU * k / 8.0 + 0.22 * nth)
			var end := lat * hand + way.dot(side) * hand * far
			# Never across the car's front, and past its side at the leap already.
			var leap := lat * hand + way.dot(side) * hand * LEAP_FAR
			if leap >= HALF_W + 0.5 and end >= HALF_W + 1.4:
				ways.append([minf(end, 7.0) + way.dot(fwd) * 0.8, way])
		ways.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		for w: Array in ways:
			var to := at + _flat((w[1] as Vector2) * far)
			if _open(at, to):
				to.y = _ground(to)
				return to
	return best


static func _flat(v: Vector2) -> Vector3:
	return Vector3(v.x, 0.0, v.y)


func _ground(p: Vector3) -> float:
	return float(map.deck_height(-1, p.x, p.z)) if map != null and map.has_method("deck_height") else p.y


## Level ground all the way, no water and no wall.
func _open(a: Vector3, b: Vector3) -> bool:
	if map != null and map.has_method("deck_height"):
		var last := a.y
		for k in [0.35, 0.7, 1.0, 1.12]:
			var q := a.lerp(b, k)
			var y := _ground(q)
			if absf(y - last) > 0.45 or map.in_water(q.x, q.z, y) or map.in_quay_water(q.x, q.z):
				return false
			last = y
	if not is_inside_tree():
		return true
	var up := Vector3.UP * 0.9
	var ray := PhysicsRayQueryParameters3D.create(a + up, b + (b - a).normalized() * 0.5 + up)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _talk(b: Bench, who: Sitter, tag: String) -> void:
	if _talk_t > 0.0 or dialogue == null:
		return
	_talk_t = TALK_TRY
	var anchor := func() -> Vector3: return who.pos + Vector3(0, 2.0, 0)
	if not (dialogue.say_reaction(anchor, "", "bench_folk", tag, 3.0, Color("#f2efe8"), 2.0) as Array).is_empty():
		_talk_t = TALK_GAP
		b.spoke = true
		lines += 1


# --- the people ----------------------------------------------------------------------------

func _move(b: Bench, p: Sitter, dt: float) -> void:
	p.t += dt
	if p.t < 0.0:
		return
	var way := Vector2(p.to.x - p.from.x, p.to.z - p.from.z)
	match p.act:
		Do.HOP:
			if p.t >= HOP_T:
				p.act = Do.SIT
		Do.LEAP:
			p.yaw = lerp_angle(p.yaw, atan2(-way.x, -way.y), minf(1.0, dt * 14.0))
			var u := clampf(p.t / LEAP_T, 0.0, 1.0)
			p.pos = p.from.lerp(p.to, minf(1.0, LEAP_FAR * u / maxf(way.length(), 0.1)))
			if u >= 1.0:
				p.act = Do.RUN
		Do.RUN:
			p.yaw = lerp_angle(p.yaw, atan2(-way.x, -way.y), minf(1.0, dt * 14.0))
			p.pos = p.pos.move_toward(p.to, RUN * dt)
			if p.pos.is_equal_approx(p.to):
				p.act = Do.LOOK
				p.t = 0.0
		Do.LOOK:
			if _car.is_finite():
				p.yaw = lerp_angle(p.yaw, atan2(p.pos.x - _car.x, p.pos.z - _car.z), minf(1.0, dt * 8.0))
			if not b.spoke and p.t > 0.4 and _car.is_finite() and p.pos.distance_squared_to(_car) < TALK_NEAR * TALK_NEAR:
				_talk(b, p, "run")
			if p.t > STARE and _all_clear(b):
				p.act = Do.BACK
		Do.BACK:
			var left := Vector2(p.home.x - p.pos.x, p.home.z - p.pos.z)
			p.pos = p.pos.move_toward(p.home, PACE * dt)
			if left.length() > 0.5:
				p.yaw = lerp_angle(p.yaw, atan2(-left.x, -left.y), minf(1.0, dt * 6.0))
			else:
				p.yaw = lerp_angle(p.yaw, b.yaw, minf(1.0, dt * 8.0))
			if not _all_clear(b):
				p.act = Do.LOOK
				p.t = 0.0
			elif left.length() < 0.02 and absf(angle_difference(p.yaw, b.yaw)) < 0.1:
				p.pos = p.home
				p.yaw = b.yaw
				p.act = Do.SIT
				b.fled = b.folk.any(func(q: Sitter) -> bool: return q.act != Do.SIT)


func _all_clear(b: Bench) -> bool:
	return not _car.is_finite() or b.at.distance_to(_car) > CAR_GONE


## [shape, metres over the ground, lean forward (radians), legs moving] of somebody now.
static func pose(p: Sitter) -> Array:
	if p.t >= 0.0 or p.act == Do.LOOK:
		match p.act:
			Do.HOP:
				return [Shape.SEAT, HOP_H * sin(PI * clampf(p.t / HOP_T, 0.0, 1.0)), 0.0, false]
			Do.LEAP:
				return [Shape.LEAP, LEAP_H * sin(PI * clampf(p.t / LEAP_T, 0.0, 1.0)), 0.25, false]
			Do.RUN:
				return [Shape.FOOT, 0.12 * absf(sin(p.t * 11.0)), 0.22, true]
			Do.LOOK:
				return [Shape.FIST if p.t > 0.35 and fmod(p.t, 0.5) < 0.3 and p.t < STARE else Shape.FOOT, 0.0, 0.0, false]
			Do.BACK:
				return [Shape.FOOT, 0.03 * absf(sin(p.t * 5.0)), 0.0, true]
	# Not off yet: still seated (a second leap waits for nobody).
	return [Shape.SEAT, 0.0, 0.0, false]


func _draw_all() -> void:
	_dirty = false
	var n := 0
	var box := AABB()
	for b: Bench in benches.values():
		for p in b.folk:
			p.slot = n if n < MAX else -1
			if p.slot < 0:
				continue
			_write(p)
			box = AABB(p.home, Vector3.ZERO) if n == 0 else box.expand(p.home)
			n += 1
	if n > 0:
		InstanceBuffers.send(_mm.get_rid(), _buf)
		_mm.custom_aabb = box.grow(STRAY)
	_mm.visible_instance_count = n
	_mmi.visible = n > 0


## Somebody's instance in the buffer.
func _write(p: Sitter) -> void:
	var look := pose(p)
	var bas := (Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, -float(look[2]))).scaled(Vector3.ONE * p.size)
	var i := p.slot * 16
	for r in 3:
		_buf[i + r * 4] = bas.x[r]
		_buf[i + r * 4 + 1] = bas.y[r]
		_buf[i + r * 4 + 2] = bas.z[r]
		_buf[i + r * 4 + 3] = p.pos[r]
	_buf[i + 7] += float(look[1])
	_buf[i + 12] = p.shirt.r
	_buf[i + 13] = p.shirt.g
	_buf[i + 14] = p.shirt.b
	_buf[i + 15] = p.dress + (0.0 if look[3] else 4.0 + float(look[0]))
