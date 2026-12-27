extends Node3D
## The left bank as the race sees it: a stone quay along the real edge, everything that happens on it and the
## crowd. Distances ("rows") run along the bank from the course file's `bank_frame`, downstream.
##
## Everything here stands over the race's still water: y = 0 is `water_y`.
## A reach of 60 m is one mesh with its walls, lamps, banners and scenes; the crowd is `river_crowd.gd`.

const Shared := preload("res://scripts/landmarks/shared.gd")
const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Quay := preload("res://scripts/river/river_model_quay.gd")
const Sets := preload("res://scripts/river/river_model_sets.gd")
const Crowd := preload("res://scripts/river/river_crowd.gd")
const Y := Vector3.UP
const REACH := 60.0
## The top of the quay over the still water: at least, and at most where the ground behind climbs at once.
const LOWEST := 1.15
const HIGHEST := 2.0
## By graphics level: how far the bank and its people are drawn, the share of people, the rows behind the front.
const SIGHT := [110.0, 130.0, 160.0, 200.0, 240.0]
const PEOPLE := [70.0, 90.0, 115.0, 140.0, 170.0]
const SHARE := [0.42, 0.6, 0.82, 0.95, 1.0]
const BACK_ROWS := [0, 1, 2, 3, 4]
## What goes on along the quay, in order; it starts again when it runs out. Its cry is the dialogue key.
const SCENES := ["megaphone", "yoga", "drums", "judges", "angler", "conga", "barista", "towels", "selfie", "chess",
		"scooter", "frisbee", "bus", "washing"]
const SCENE_GAP := 46.0
const BANNERS := ["SZPROTKA GÓRĄ", "WIOSŁA PRECZ", "TU BYŁO SUCHO", "WODA MOKRA", "NIE CHLAPAĆ", "RYBY ŚPIĄ",
		"BABCIA PATRZY", "JESZCZE RAZ", "KAMIL SKACZ", "PANIE ZDZISIU!"]
const STEPS := ["schodki_wisla", "schodki_wisla_w", "bs_s_rows", "bs_m_rows", "bs_w_rows"]

## Each scene on the bank: [kind, distance along the bank, where it stands].
var scenes: Array[Array] = []
var crowd := Crowd.new()
var _map: Node
var _grid: WaterGrid
var _water := 0.0
var _look := 2
var _wall := PackedVector3Array()
var _start := 0.0
var _step := 4.0
var _hulls: Array[PackedVector2Array] = []
var _blocked: Array[Vector2] = []
var _hot: Array[Vector2] = []  ## rows where a crowd gathers, and how wide
var _reaches: Array[MeshInstance3D] = []
var _froms := PackedFloat32Array()
var _rng := RandomNumberGenerator.new()


func build(course: Dictionary, water_y: float, map: Node, grid: WaterGrid, look: int) -> void:
	_map = map
	_grid = grid
	_water = water_y
	position.y = water_y
	_look = look
	_rng.seed = 2712
	_survey(course)
	var from := 0.0
	var stop := _start + (_wall.size() - 3) * _step
	_plan_scenes(course, stop)
	while from < stop:
		_reach(from, minf(from + REACH, stop))
		from += REACH
	_people(stop)
	crowd.finish()
	add_child(crowd)


func _survey(course: Dictionary) -> void:
	var frame: Array = course["bank_frame"]
	_start = float(frame[4])
	_step = float(frame[5])
	for row: Array in course["hulls"]:
		_exclude(Vector2(row[2], row[3]), Vector2(row[4], row[5]), row[6], row[7])
	for row: Array in course["ramps"]:
		_hot.append(Vector2(_grid.local(Vector2(row[2], row[3])).y + 16.0, 40.0))
	for row: Array in course["gates"]:
		_hot.append(Vector2(_grid.local(Vector2(row[3], row[4])).y, 75.0 if row[0] == "arch" else 45.0))
	for row: Array in course["boars"]:
		_hot.append(Vector2(_grid.local(Vector2(row[2], row[3])).y, 30.0))
	var edge: Array = course["left_edge"]
	for j in edge.size():
		var at := Vector2(edge[j][0], edge[j][1])
		var z := _start + j * _step
		var level := _grid.still(z)
		_wall.append(Vector3(at.x, clampf(_ground(at - _grid.across * 0.82) + 0.05, level + LOWEST, level + HIGHEST), at.y))


## The ground over the still water, not a bridge above it.
func _ground(p: Vector2) -> float:
	var h: float = _map.ground_height(p.x, p.y)
	return (h if h < _water + 9.0 else float(_map.terrain_height(p.x, p.y))) - _water


## Moored hulls keep the quay in front of them: neither a wall nor people go through a barge.
func _exclude(c: Vector2, axis: Vector2, length: float, width: float) -> void:
	var u := axis.normalized()
	var a := u * (length + 0.12)
	var b := u.orthogonal() * (width + 0.12)
	_hulls.append(PackedVector2Array([c - a - b, c + a - b, c + a + b, c - a + b]))
	var span := absf(_grid.along.dot(u)) * length + absf(_grid.across.dot(u)) * width + 0.85
	var z := _grid.local(c).y
	_blocked.append(Vector2(z - span, z + span))


func _open(z: float, radius: float) -> bool:
	for interval in _blocked:
		if z + radius > interval.x and z - radius < interval.y:
			return false
	return true


func _touches(from: float, to: float) -> bool:
	var a := _point(from)
	var b := _point(to)
	var p := Vector2(a.x, a.z)
	var q := Vector2(b.x, b.z)
	var n := (q - p).orthogonal().normalized()
	var section := PackedVector2Array([p - n * 1.1, q - n * 1.1, q + n * 1.1, p + n * 1.1])
	for hull in _hulls:
		if not Geometry2D.intersect_polygons(section, hull).is_empty():
			return true
	return false


func _point(z: float) -> Vector3:
	var f := clampf((z - _start) / _step, 0.0, _wall.size() - 1.001)
	return _wall[floori(f)].lerp(_wall[floori(f) + 1], f - floorf(f))


## A place on the quay: +X downstream, +Z over the river, `back` metres from the edge.
func _frame(z: float, back := 0.0) -> Transform3D:
	var d := _point(z + 2.0) - _point(z - 2.0)
	d.y = 0.0
	d = d.normalized()
	var n := d.cross(Y)
	return Transform3D(Basis(d, Y, n), _point(z) - n * back)


func _plan_scenes(course: Dictionary, stop: float) -> void:
	var next := 0
	var z := 64.0
	while z < stop - 10.0:
		if _open(z, 4.5):
			scenes.append([SCENES[next % SCENES.size()], z, _point(z) + Y * _water])
			next += 1
			z += SCENE_GAP
		else:
			z += 4.0


func _near_scene(z: float) -> bool:
	for scene: Array in scenes:
		if absf(float(scene[1]) - z) < 4.4:
			return true
	return false


func _reach(from: float, to: float) -> void:
	var stone := Quay.new()
	var z := from
	var id := int(from / _step)
	while z < to:
		var stop := minf(z + _step, to)
		if not _touches(z, stop):
			stone.courses(_point(z), _point(stop), id)
		z = stop
		id += 1
	var i := int(from / REACH)
	_fittings(stone, i, from, to)
	for scene: Array in scenes:
		var at := float(scene[1])
		if at >= from and at < to:
			var play := Sets.new()
			play.xform = _frame(at, 0.25)
			play.quay(scene[0])
			stone.take(play)
	var node := MeshInstance3D.new()
	node.name = "quay_%04d" % int(from)
	node.mesh = stone.finish()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)
	_reaches.append(node)
	_froms.append(from)


func _fittings(stone: Quay, i: int, from: float, to: float) -> void:
	for at: float in [from + 9.0, from + 34.0]:
		if at < to and _open(at, 4.0):
			stone.xform = _frame(at)
			if i % 2 == 0 or at > from + 20.0:
				stone.banner(BANNERS[(i * 3 + int(at)) % BANNERS.size()], [stone.SEA, Color("#c8301e"), Color("#7a2f8f")][int(at) % 3])
	for at: float in [from + 4.0, from + 26.0, from + 48.0]:
		if at < to and _open(at, 0.8) and not _near_scene(at):
			stone.xform = _frame(at, 0.6)
			stone.lamp()
	if i % 3 == 0 and _open(from + 37.0, 12.0) and to > from + 50.0:
		stone.xform = _frame(from + 37.0, 0.5)
		var local := stone.xform.affine_inverse()
		stone.festoon(local * _frame(from + 27.0, 0.55).origin, local * _frame(from + 47.0, 0.55).origin)
	for at: float in [from + 14.0, from + 42.0]:
		if at >= to or not _open(at, 2.4) or _near_scene(at + 2.0) or _near_scene(at - 2.0):
			continue
		stone.xform = _frame(at, 0.7)
		if (i + int(at)) % 3 == 0:
			stone.parasol(i)
		elif (i + int(at)) % 3 == 1:
			stone.planter()
		else:
			stone.rescue()
	for at: float in [from + 18.0, from + 55.0]:
		if at < to and _open(at, 0.7):
			stone.xform = _frame(at)
			stone.hanger(true, stone.xform.origin.y - _grid.still(at))
	stone.xform = Transform3D.IDENTITY


## How full the quay is there, 0 to 1: knots of people everywhere, a wall of them at a jump, a gate or an arch.
func _fullness(z: float) -> float:
	var full := 0.2 + 0.5 * smoothstep(0.1, 0.75, 0.5 + 0.5 * sin(z * 0.071) * sin(z * 0.023 + 1.3))
	for hot in _hot:
		full = maxf(full, 1.05 - 0.7 * absf(z - hot.x) / hot.y)
	return clampf(full, 0.0, 1.0)


func _people(stop: float) -> void:
	var share := float(SHARE[_look])
	var rows := 1 + int(BACK_ROWS[_look])
	var seats := _step_seats()
	seats.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var next := 0
	var z := 4.0
	while z < stop:
		while next < seats.size() and float(seats[next][0]) < z:
			if _rng.randf() < share * 0.7:
				crowd.add(8 + next % 2, seats[next][1], seats[next][0])
			next += 1
		var full := _fullness(z) * share
		for row in rows:
			var at := z + _rng.randf_range(-0.35, 0.35) + row * 0.4
			if _rng.randf() > full * (1.0 if row < 2 else 0.75) or not _open(at, 0.5) or (row < 2 and _near_scene(at)):
				continue
			var frame := _frame(at, [0.62, 2.1, 3.9, 6.0, 8.4][row] + _rng.randf_range(-0.25, 0.25))
			if row > 0:
				var ground := _ground(Vector2(frame.origin.x, frame.origin.z))
				if ground < _point(at).y - 0.3 or ground > _point(at).y + 6.5:
					continue
				frame.origin.y = maxf(ground, frame.origin.y) + 0.03
			crowd.add(_act(at), frame.rotated_local(Y, _rng.randf_range(-0.5, 0.5) - 0.35), at)
		z += 0.95


## Knots do the same thing together, so it reads: here they dance, there they wave towels.
func _act(z: float) -> int:
	if _rng.randf() < 0.3:
		return _rng.randi_range(0, 7)
	return [0, 1, 4, 2, 0, 6, 3, 5, 0, 7][int(z / 13.0) % 10]


## Everybody who sits on the city's own steps by the water, on the treads as the city draws them.
func _step_seats() -> Array:
	var seats := []
	if not "_sunk" in _map:
		return seats
	var cuts := Shared.schodki_cuts()
	for sk: Dictionary in _map._sunk:
		if sk.key not in STEPS:
			continue
		var f := Shared._schodki_frame(sk.ring, sk.a, sk.b)
		var normal: Vector2 = f.d
		var along: Vector2 = -f.side
		var basis := Basis(Vector3(along.x, 0, along.y), Y, Vector3(normal.x, 0, normal.y))
		for k in range(1, int(sk.rows), 2):
			var lip: Vector2 = sk.a + normal * ((k + 1.0) * f.reach / sk.rows - 0.195)
			var top := lerpf(sk.ha, sk.hb, float(k) / sk.rows)
			for run: Array in Shared._schodki_runs(PackedVector2Array([lip - along * 90.0, lip + along * 90.0]), sk.ring, cuts):
				var long := (run[0] as Vector2).distance_to(run[1])
				for j in int(long / 1.15):
					var p := (run[0] as Vector2).lerp(run[1], (j + 0.5) * 1.15 / long)
					seats.append([_grid.local(p).y, Transform3D(basis, Vector3(p.x, top - _water, p.y))])
	return seats


## Shows the reach of bank around the eye.
func window(z: float, _clock := 0.0) -> void:
	var sight := float(SIGHT[_look])
	for i in _reaches.size():
		_reaches[i].visible = _froms[i] + REACH > z - 14.0 and _froms[i] < z + sight
	crowd.window(z - 10.0, z + float(PEOPLE[_look]))
