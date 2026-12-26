extends RefCounted
## One static mesh and one visible crowd frame per reach. World XZ, local y=0 at water.
## For lap two replace people_a/people_b with stand on the steps.
const Shared := preload("res://scripts/landmarks/shared.gd")
const QuayParts := preload("res://scripts/river/river_model_parts.gd")
const Quay := preload("res://scripts/river/river_model_quay.gd")
const People := preload("res://scripts/river/river_model_people.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
# Survey distances along the quay (the racing line winds past the moorings).
const START := Vector2(795, -444)
const ALONG := Vector2(-0.657, -0.754) / sqrt(0.657 * 0.657 + 0.754 * 0.754)
const OUT := Vector2(-ALONG.y, ALONG.x)
const CUTS := [0, 120, 245, 370, 490, 615, 735, 860]
const STEP := 4
const BS_LOW := -20.3
const LOWER := -21.9
const RAIL := [35, 110, 148, 219, 281, 318, 387, 412, 435, 470, 569, 654, 676, 730, 790, 829]
const LAMPS := [18, 73, 119, 163, 202, 231, 270, 307, 356, 384, 447, 501, 537, 578, 618, 664, 697, 743, 786, 836]
const SIDES := [-1.0, 1.0]
var _map: Node
var _water: float
var _wall := PackedVector3Array()
var _edge := PackedFloat32Array()
var _has_edge := false
var _boats: Array[Dictionary] = []
var _seats: Array[Array] = []
var _stone: Quay
var _figures: Array[People]
var _id := 0


static func build(course: Dictionary, water_y: float, map: Node) -> Node3D:
	return new()._build(course, water_y, map)


static func _at(p: Vector2, height := 0.0) -> Vector3:
	return Vector3(p.x, height, p.y)


static func _distance(p: Vector2) -> float:
	return (p - START).dot(ALONG)


func _build(course: Dictionary, water_y: float, map: Node) -> Node3D:
	_map = map
	_water = water_y
	var data: Dictionary = {}
	if "index_data" in map:
		data = map.index_data
	if data.is_empty() and "data" in map:
		data = map.data
	var ring := Shared.bbc_river_of(data)
	_lane(course)
	_survey(ring)
	_moorings(data, ring)
	_rows()
	var bank := Node3D.new()
	bank.name = "river_bank"
	bank.position.y = water_y
	for i in CUTS.size() - 1:
		bank.add_child(_reach(i, CUTS[i], CUTS[i + 1]))
	return bank


## Course samples are in travel order. Project the left edge onto the straight survey
## baseline so bends in the racing line don't bend a straight wall. Allow an explicit
## left_edge polyline too, for the model sheet and course checks.
func _lane(course: Dictionary) -> void:
	_edge.resize(862)
	_edge.fill(INF)
	var points := PackedVector2Array()
	for row in course.get("left_edge", []):
		points.append(row if row is Vector2 else Vector2(row[0], row[1]))
	if points.is_empty():
		var line = course.get("line", course.get("samples", []))
		var centers := PackedVector2Array()
		var widths := PackedFloat32Array()
		for row in line:
			if row is Array and row.size() >= 3 and (row[2] is float or row[2] is int):
				centers.append(Vector2(row[0], row[1]))
				widths.append(absf(row[2]))
			elif row is Dictionary and row.has("x") and row.has("z"):
				var width = row.get("left", row.get("l", 0.0))
				if width is float or width is int:
					centers.append(Vector2(row.x, row.z))
					widths.append(absf(width))
		for i in centers.size():
			var d := centers[maxi(i - 1, 0)].direction_to(centers[mini(i + 1, centers.size() - 1)])
			if d.dot(ALONG) < 0.1 and i > 5:
				break
			if widths[i] > 0 and widths[i] < 60:
				points.append(centers[i] + Vector2(d.y, -d.x) * widths[i])
	for i in range(1, points.size()):
		var a := points[i - 1]
		var end := points[i]
		var lo := _distance(a)
		var hi := _distance(end)
		if hi <= lo:
			continue
		for j in range(maxi(0, ceili(lo)), mini(_edge.size(), floori(hi) + 1)):
			var cross := (a.lerp(end, (j - lo) / (hi - lo)) - START).dot(OUT)
			_edge[j] = minf(_edge[j], cross - 0.12)
			_has_edge = true


## Leave room for overhanging fittings too (in particular the net and sail lamps).
## Vertices of a shared edge always take the same correction in every pose.
func _clear_lane(m: QuayParts) -> void:
	if not _has_edge:
		return
	for i in m.pos.size():
		var v := m.pos[i]
		var p := Vector2(v.x, v.z) - START
		var s := clampf(p.dot(ALONG), 0, 860)
		var limit := minf(_edge[floori(s)], _edge[ceili(s)])
		var over := p.dot(OUT) - limit
		if over > 0:
			m.pos[i] -= _at(OUT, 0) * over


func _survey(ring: PackedVector2Array) -> void:
	# The distance texture's texels are two metres wide. Refine its contour with the
	# mapped shoreline, and with the known retaining wall behind the sloping BS beach.
	var shore := PackedVector2Array()
	for p in ring:
		if absf((p - START).dot(OUT)) < 65 and _distance(p) > -50 and _distance(p) < 950:
			shore.append(p)
	for j in range(0, 865, STEP):
		var origin := START + ALONG * j
		var lo := -58.0
		var hi := 61.0
		for k in 10:
			var mid := (lo + hi) * 0.5
			var v := origin + OUT * mid
			if _map.shore_distance(v.x, v.y) > 0.8:
				hi = mid
			else:
				lo = mid
		var point := origin + OUT * hi
		for k in range(1, shore.size()):
			var hit = Geometry2D.segment_intersects_segment(point - OUT * 3, point + OUT * 3, shore[k - 1], shore[k])
			if hit != null:
				point = hit + OUT * 0.16
				break
		var sample := point - OUT * 0.82
		var h: float = _map.ground_height(sample.x, sample.y)
		if h > _water + 5 and _map.has_method("terrain_height"):
			h = _map.terrain_height(sample.x, sample.y)
		if j <= 260:
			var a := Vector2(791.45, -450.9)
			var end := Vector2(652.88, -640.6)
			if j > 242:
				a = end
				end = Vector2(638.6, -654.2)
			point = a.lerp(end, (j - _distance(a)) / (_distance(end) - _distance(a))) + OUT * 0.19
			h = BS_LOW + 0.21
		elif j >= 264 and j <= 312 and h > BS_LOW - 0.3:
			h = BS_LOW + 0.195
		else:
			h = maxf(LOWER + 0.04, clampf(h + 0.046, _water + 1.19, _water + 1.54))
		var limit := _edge[mini(j, 861)] - 0.65
		point -= OUT * maxf((point - START).dot(OUT) - limit, 0.0)
		_wall.append(_at(point, h - _water))


func _point(s: float) -> Vector3:
	var f := clampf(s / STEP, 0, _wall.size() - 1.001)
	return _wall[floori(f)].lerp(_wall[floori(f) + 1], f - floorf(f))


func _frame(s: float, back := 0.0) -> Transform3D:
	var d := _point(s + 2) - _point(s - 2)
	d.y = 0
	var n := d.normalized().cross(Y)
	return Transform3D(Basis(d.normalized(), Y, n), _point(s) - n * back)


func _mooring(c: Vector2, normal: Vector2, half: Vector2, key: String, sand := false) -> void:
	var u := Vector2(normal.y, -normal.x)
	var low := _water
	if _map.has_method("terrain_height"):
		low = _map.terrain_height(c.x, c.y)
		for s: float in SIDES:
			for v: float in SIDES:
				var p := c + u * s * half.x + normal * v * half.y
				low = minf(low, _map.terrain_height(p.x, p.y))
	if key == "syrenka":
		low = -23.1  # _bs_hull has a fixed datum
	var f := Transform3D(Basis(_at(u), Y, _at(normal)), _at(c, low - _water + Shared.BARGE_FREEBOARD + (0.12 if sand else 0.0)))
	_boats.append({"frame": f, "half": half, "s": _distance(c), "key": key})


func _moorings(data: Dictionary, ring: PackedVector2Array) -> void:
	for key: String in Shared.BBC_BARGES:
		if key in Shared.BBC_GONE:
			continue
		var style: Dictionary = Shared.BBC_BARGES[key]
		var sh := Shared.bbc_shore_in(ring, style.at)
		if sh.is_empty():
			continue
		var half := Vector2(style.len, style.wid) * 0.5
		_mooring(sh[0] + sh[2] * (half.y + 1.5), sh[2], half, key, style.get("sand", false))
	for site in data.get("landmarks", []):
		if site.get("name", "") != "Kaskada":
			continue
		var poly := PackedVector2Array()
		for i in range(0, site.p.size(), 2):
			poly.append(Vector2(site.p[i], site.p[i + 1]))
		if poly.size() < 3 or poly[0].x < 700:
			continue
		var f := Shared._barge_frame(poly)
		var n: Vector2 = f[2]
		_mooring(f[0], n if n.dot(OUT) > 0 else -n, Vector2(f[3], f[4]), "kaskadka")
	# Outer of the two white Syrenka boats (_bs_boats).
	var normal := Vector2(0.8075, -0.5899).normalized()
	var c := Vector2(656, -616.5) + Vector2(0.5899, 0.8075) * 33.8 + normal * 32.6
	_mooring(c, normal, Vector2(10, 2.5), "syrenka")


func _rows() -> void:
	if not "_sunk" in _map:
		return
	for sk: Dictionary in _map._sunk:
		if sk.key not in ["schodki_wisla", "schodki_wisla_w", "bs_s_rows", "bs_w_rows"]:
			continue
		var steps := str(sk.key).begins_with("schodki")
		var plan := Shared.schodki_plan(sk)
		var n: Vector2 = sk.a.direction_to(sk.b)
		var dx := (sk.a as Vector2).distance_to(sk.b) / float(sk.rows)
		for seat: Array in plan.seats:
			var p: Vector2 = seat[0] + n * (dx * 0.38 - 0.135)
			var top := lerpf(sk.ha, sk.hb, float(seat[2]) / sk.rows)
			var f := Transform3D(Basis(Y, seat[1] + PI), _at(p, top - _water))
			_seats.append([_distance(p), f, steps, seat[3]])


func _person(frame: Transform3D, action: String, seated := false, row := false) -> void:
	_id += 1
	for beat in _figures.size():
		_figures[beat].person(frame, _id, action, beat, seated, row)


func _reach(i: int, start: int, end: int) -> Node3D:
	_stone = Quay.new()
	_figures = [People.new(), People.new()]
	var steps := start < 641 and end > 441
	if steps:
		_figures.append(People.new())
	var s := start
	while s < end:
		var stop := mini(end, (s / STEP + 1) * STEP)
		_stone.courses(_point(s), _point(stop), s / STEP)
		s = stop
	_fittings(i, start, end)
	for v in _boats:
		if v.s >= start and v.s < end:
			_barge(v)
	_life(start, end)
	# Keep groups together and distribute them across treads. Limit includes even
	# the two hidden meshes, so changing pose never breaks the triangle budget.
	var seats: Array = []
	for seat in _seats:
		if seat[0] >= start and seat[0] < end:
			seats.append(seat)
	seats.sort_custom(func(a, b):
		if a[2] != b[2]:
			return a[2]  # first fill the Schodki in the mixed reach under the bridge
		return (int(a[3]) * 37) % 173 < (int(b[3]) * 37) % 173
	)
	for seat in seats:
		var total := _stone.pos.size()
		for people in _figures:
			total += people.pos.size()
		if total / 3 > 8820:
			break
		_person(seat[1], "wave" if _id % 5 == 0 else "watch", true, true)
	_clear_lane(_stone)
	for frame in _figures:
		_clear_lane(frame)
	var label := "quay_%03d" % start
	var reach := _stone.node(label)
	for beat in _figures.size():
		var people := _figures[beat].node(["people_a", "people_b", "stand"][beat])
		people.visible = beat == 0
		reach.add_child(people)
	return reach


func _fittings(i: int, start: int, end: int) -> void:
	for s: int in RAIL:
		if s >= start and s < end:
			_stone.xform = _frame(s, 0.313)
			_stone.rails(11.5)
			if s in [148, 387, 412, 435, 676, 790]:
				_stone.xform = _frame(s + 3, 0.139)
				_stone.bike(_stone.RED if s % 2 else _stone.SEA)
	if start <= 569 and end > 569:
		_stone.xform = _frame(569, 0.215)
		_stone.b(Y * 0.602, Vector3(7.283, 0.945, 0.048), _stone.SEA)
		_stone.lettering("TU BYŁO SUCHO", Y * 0.602 + Z * 0.032, X, Y, 0.094, _stone.WHITE)
	for s: int in LAMPS:
		if s >= start and s < end:
			_stone.xform = _frame(s, 0.52)
			_stone.lamp()
	for s in [start + 9, end - 26]:
		_stone.xform = _frame(s)
		_stone.ladder(_stone.xform.origin.y)
	for j in 6:
		var s := start + 15.0 + 17.5 * j
		_stone.xform = _frame(s)
		_stone.hanger(j % 3 == i % 3, _stone.xform.origin.y)
	_stone.xform = _frame(start + 57, 0.32)
	_stone.rescue()
	_stone.xform = _frame(end - 8, 0.674)
	_stone.planter()
	for s: int in [133, 164, 207, 213, 223, 273, 299, 350, 703, 712, 771, 823]:
		if s >= start and s < end:
			_stone.xform = _frame(s, 0.82)
			_stone.parasol(s)


func _barge(v: Dictionary) -> void:
	var f: Transform3D = v.frame
	var half: Vector2 = v.half
	var party: bool = v.key in ["barka_barkas", "kaskadka"]
	_stone.xform = Transform3D.IDENTITY
	for s: float in SIDES:
		var p := f * Vector3(s * (half.x - 1.23), 0.11, -half.y + 0.86)
		var wall := _frame(_distance(Vector2(p.x, p.z)) + s * 6, 0.202).origin
		_stone.rope(wall + Y * 0.234, p, 0.485, 0.087)
		_stone.beam(wall - Y * 0.076, wall + Y * 0.349, 0.233, _stone.IRON)
		_stone.b(wall + Y * 0.357, Vector3(0.452, 0.101, 0.389), _stone.STEEL)
	# Local +X is downstream. The BBC hall extents are measured from that end.
	var side := -1.0 if v.key in ["barka_wirek", "barka_zanurzenie"] else 1.0
	var spot := f.translated_local(Vector3((half.x - 3.16) * side, 0, half.y - 0.79))
	if party:
		_stone.xform = spot
		_stone.b(Vector3(0, 0.512, 0.249), Vector3(1.493, 0.99, 0.424), _stone.INK)
		for s: float in SIDES:
			_stone.disk(Vector3(s * 0.403, 1.013, 0.266), Y, 0.184, _stone.METAL)
		_person(spot.translated_local(-Z * 0.292), "dj")
		for j in range(1, 6):
			_person(spot.translated_local(-X * side * (0.534 + j * 0.77)), "dance")
		for beat in _figures.size():
			var people := _figures[beat]
			people.xform = spot
			for j in 6:
				var sag := sin(PI * j / 5.0)
				var p := Vector3(-side * j, 2.74 - 0.43 * sag, 0.073 + beat * 0.153 * sag)
				people.b(p, Vector3.ONE * 0.146, people.GOLD if j % 2 else people.WHITE)
				if j > 0:
					var prev := sin(PI * (j - 1) / 5.0)
					people.beam(p, Vector3(-side * (j - 1), 2.74 - 0.43 * prev, 0.073 + beat * 0.153 * prev), 0.026, people.INK)
		for x: float in [0, -side * 5]:
			_stone.beam(X * x, X * x + Y * 2.75, 0.069, _stone.IRON)
	elif v.key == "barka_kalmar":
		for j in 4:
			var seat := spot.translated_local(-X * j * 1.412 - Z * 0.62)
			_stone.xform = seat
			_stone.b(Y * 0.32, Vector3(0.728, 0.113, 1.29), _stone.WHITE, Basis(X, 0.198))
			_stone.b(Y * 0.669 - Z * 0.471, Vector3(0.728, 0.764, 0.108), _stone.SEA, Basis(X, -0.412))
			_person(seat.translated_local(Y * 0.39), "drink", true)
	else:
		for j in 3:
			_person(spot.translated_local(-X * side * j * 0.891), ["wave", "phone", "watch"][j])


func _life(start: int, end: int) -> void:
	for group: Array in [[28, "wave"], [33, "phone"], [52, "couple"], [104, "watch"], [115, "wave"],
			[142, "phone"], [157, "couple"], [184, "run"], [204, "drink"], [216, "wave"], [226, "run"],
			[255, "phone"], [276, "couple"], [291, "accordion"], [304, "watch"], [319, "wave"], [348, "phone"],
			[374, "drink"], [386, "phone"], [409, "phone"], [414, "wave"], [431, "phone"], [439, "watch"], [457, "watch"],
			[498, "wave"], [521, "towel"], [523, "wave"], [547, "phone"], [568, "wave"], [587, "wave"], [590, "towel"],
			[627, "wave"], [644, "net"], [661, "phone"], [680, "drink"], [692, "watch"], [711, "wave"], [727, "phone"],
			[748, "couple"], [765, "net"], [789, "wave"], [808, "watch"], [818, "phone"], [844, "couple"]]:
		var s: int = group[0]
		if s < start or s >= end:
			continue
		var action: String = group[1]
		var sit := action in ["watch", "couple"]
		var frame := _frame(s, 0.071 if sit else (0.316 if action == "net" else 0.74))
		if action == "couple":
			_id += _id % 2 + 1
			_person(frame, "couple", true)
			_person(frame.translated_local(X * 0.563), "couple", true)
		else:
			_person(frame, action, sit)
