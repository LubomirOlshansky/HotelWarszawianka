extends RefCounted
## One static mesh and one visible crowd frame per reach. World XZ, local y=0 at water.
## For lap two replace people_a/people_b with stand on the steps.
const Shared := preload("res://scripts/landmarks/shared.gd")
const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Waves := preload("res://scripts/river/river_waves.gd")
const Quay := preload("res://scripts/river/river_model_quay.gd")
const People := preload("res://scripts/river/river_model_people.gd")
const Y := Vector3.UP
# Survey distances along the quay (the racing line winds past the moorings).
const START := Vector2(795, -444)
const ALONG := Vector2(-0.657, -0.754) / sqrt(0.657 * 0.657 + 0.754 * 0.754)
const OUT := Vector2(-ALONG.y, ALONG.x)
const CUTS := [0, 120, 245, 370, 490, 615, 735, 860]
const STEP := 4
const BS_LOW := -20.3
const LOWER := -21.9
# Survey metres, number of spectators, support. At the steps the two rows
# share one group. The remaining groups use the stone coping at the water.
const GROUPS := [
	[[15, 10, "rail"], [26, 12, "steps"], [39, 9, "sit"], [51, 12, "steps"]],
	[[203, 12, "steps"], [210, 8, "sit"], [221, 10, "rail"], [234, 12, "steps"]],
	[[253, 11, "rail"], [276, 9, "sit"], [291, 12, "steps"], [363, 10, "rail"]],
	[[379, 11, "rail"], [391, 12, "steps"], [409, 10, "sit"], [452, 11, "rail"]],
	[[505, 11, "rail"], [524, 10, "sit"], [577, 11, "rail"], [600, 12, "steps"]],
	[[625, 12, "steps"], [642, 10, "sit"], [681, 12, "rail"], [717, 11, "sit"]],
	[[748, 10, "rail"], [777, 9, "sit"], [808, 12, "rail"], [842, 11, "sit"]],
]
const BANNERS := [[26, "BEZ FAL"], [221, "TU BYŁO SUCHO"], [253, "WODA MOKRA"],
	[379, "CISZEJ"], [505, "RYBY ŚPIĄ"], [681, "NIE CHLAPAĆ"], [808, "JESZCZE RAZ"]]
const STRINGS := [[20, 47], [205, 230], [268, 303], [386, 417], [500, 532], [688, 710], [782, 829]]
const PARASOLS := [51, 233, 296, 395, 590, 699, 764, 826]
const LAMPS := [10, 55, 198, 239, 263, 304, 372, 401, 442, 463, 498, 534, 568, 609, 618, 659, 694, 731, 742, 789, 835]
var _map: Node
var _water: float
var _wall := PackedVector3Array()
var _edge := PackedFloat32Array()
var _blocked: Array[Vector2] = []
var _hull_footprints: Array[PackedVector2Array] = []
var _wall_runs: Array[Vector2] = []
var _stone: Quay
var _figures: Array[People]
var _id := 0


static func build(course: Dictionary, water_y: float, map: Node, water_grid: WaterGrid = null) -> Node3D:
	return new()._build(course, water_y, map, water_grid)


static func _at(p: Vector2, height := 0.0) -> Vector3:
	return Vector3(p.x, height, p.y)


static func _distance(p: Vector2) -> float:
	return (p - START).dot(ALONG)


func _build(course: Dictionary, water_y: float, map: Node, water_grid: WaterGrid = null) -> Node3D:
	_map = map
	_water = water_y
	var data: Dictionary = {}
	if "index_data" in map:
		data = map.index_data
	if data.is_empty() and "data" in map:
		data = map.data
	var ring := Shared.bbc_river_of(data)
	_lane(course)
	_moorings(course, data)
	_survey(ring, course, water_grid)
	_wall_runs = _wall_sections()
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
	for row in course.get("left_edge", []) if not course.has("bank_frame") else []:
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


func _survey(ring: PackedVector2Array, course: Dictionary, water_grid: WaterGrid) -> void:
	var frame: Array = course.get("bank_frame", [])
	var profile: Array = course.get("left_edge", []) if not frame.is_empty() else []
	for j in range(0, 865, STEP):
		var origin := START + ALONG * j
		var point := origin
		if not profile.is_empty():
			var row: Array = profile[roundi((j - float(frame[4])) / float(frame[5]))]
			point = Vector2(row[0], row[1])
		else:
			# Model sheets without the baked profile can use the original mapped shore.
			for k in ring.size():
				var hit: Variant = Geometry2D.segment_intersects_segment(origin - OUT * 62, origin + OUT * 62,
						ring[k - 1], ring[k])
				if hit is Vector2:
					point = hit
					break
		var sample := point - OUT * 0.82
		var h: float = _map.ground_height(sample.x, sample.y)
		if h > _water + 5 and _map.has_method("terrain_height"):
			h = _map.terrain_height(sample.x, sample.y)
		if j <= 260:
			h = BS_LOW + 0.21
		elif j <= 312 and h > BS_LOW - 0.3:
			h = BS_LOW + 0.195
		else:
			h = maxf(LOWER + 0.04, clampf(h + 0.046, _water + 1.19, _water + 1.54))
		if water_grid != null:
			var lift := 0.0
			for dz: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
				var cuts := water_grid.cuts(j + dz)
				lift = maxf(lift, water_grid.extra_height(Vector2(cuts.x, j + dz)))
			var chop := 2.0 * (Waves.CHOP.x + Waves.CHOP.y) + 0.001
			h = maxf(h, _water + lift + chop + 0.72)
		_wall.append(_at(point, h - _water))


func _wall_sections() -> Array[Vector2]:
	var runs: Array[Vector2] = []
	var start := 0.0
	var end: float = CUTS[-1]
	for s in range(0, int(end), STEP):
		if not _wall_touches_hull(s, s + STEP):
			continue
		if s - start >= 8.0:
			runs.append(Vector2(start, s))
		start = s + STEP
	if end - start >= 8.0:
		runs.append(Vector2(start, end))
	return runs


func _wall_touches_hull(start: float, end: float) -> bool:
	if _open((start + end) * 0.5, (end - start) * 0.5 + 1.1):
		return false
	var a := _point(start)
	var b := _point(end)
	var p := Vector2(a.x, a.z)
	var q := Vector2(b.x, b.z)
	var d := q - p
	var n := Vector2(-d.y, d.x).normalized()
	# Full footprint of the quay, from the rear of the coping to its lip.
	var section := PackedVector2Array([p - n * 1.08, q - n * 1.08, q + n * 0.134, p + n * 0.134])
	for hull in _hull_footprints:
		if not Geometry2D.intersect_polygons(section, hull).is_empty():
			return true
	return false


func _point(s: float) -> Vector3:
	var f := clampf(s / STEP, 0, _wall.size() - 1.001)
	return _wall[floori(f)].lerp(_wall[floori(f) + 1], f - floorf(f))


func _frame(s: float, back := 0.0) -> Transform3D:
	var d := _point(s + 2) - _point(s - 2)
	d.y = 0
	var n := d.normalized().cross(Y)
	return Transform3D(Basis(d.normalized(), Y, n), _point(s) - n * back)


# Project each oriented hull rectangle onto the survey line. Reserve the whole
# interval, including its shadow on shore, even for items above the deckhouse.
func _exclude(c: Vector2, axis: Vector2, length: float, width: float) -> void:
	var u := axis.normalized()
	var a := u * (length + 0.12)
	var b := u.orthogonal() * (width + 0.12)
	_hull_footprints.append(PackedVector2Array([c - a - b, c + a - b, c + a + b, c - a + b]))
	var span := absf(ALONG.dot(u)) * length + absf(OUT.dot(u)) * width + 0.85
	var interval := Vector2(_distance(c) - span, _distance(c) + span)
	_blocked.append(interval)
	var depth := absf(OUT.dot(u)) * length + absf(ALONG.dot(u)) * width
	var near := (c - START).dot(OUT) - depth
	for j in range(maxi(0, floori(interval.x)), mini(_edge.size(), ceili(interval.y) + 1)):
		_edge[j] = minf(_edge[j], near + 0.75)


func _moorings(course: Dictionary, data: Dictionary) -> void:
	for row: Array in course.get("hulls", []):
		_exclude(Vector2(row[2], row[3]), Vector2(row[4], row[5]), row[6], row[7])
	# There are two Kaskadas in the city. Include the riverside outline even
	# when the course generator has picked the namesake apartment building.
	for site in data.get("landmarks", []):
		if site.get("name", "") != "Kaskada":
			continue
		var poly := PackedVector2Array()
		for i in range(0, site.p.size(), 2):
			poly.append(Vector2(site.p[i], site.p[i + 1]))
		if poly.size() < 3 or poly[0].x < 700:
			continue
		var f := Shared._barge_frame(poly)
		_exclude(f[0], f[1], f[3], f[4])


func _open(s: float, radius: float) -> bool:
	for interval in _blocked:
		if s + radius > interval.x and s - radius < interval.y:
			return false
	return true


func _person(frame: Transform3D, action: String, seated := false, row := false) -> void:
	_id += 1
	for beat in _figures.size():
		_figures[beat].person(frame, _id, action, beat, seated, row)


# Use the same tread planes and clipped runs as the city's _schodki_band.
# The ride height is a ramp, so sampling it directly would bury their feet.
func _steps(s: int, count: int) -> bool:
	if not "_sunk" in _map:
		return false
	var cuts := Shared.schodki_cuts()
	var seats: Array[Transform3D] = []
	for sk: Dictionary in _map._sunk:
		if sk.key not in ["schodki_wisla", "schodki_wisla_w", "bs_s_rows", "bs_m_rows", "bs_w_rows"]:
			continue
		var f := Shared._schodki_frame(sk.ring, sk.a, sk.b)
		var normal: Vector2 = f.d
		var along: Vector2 = -f.side
		var basis := Basis(_at(along), Y, _at(normal))
		var per_row := count / 2
		seats.clear()
		for k: int in [int(sk.rows) - 3, int(sk.rows) - 1]:
			var lip: Vector2 = sk.a + normal * ((k + 1.0) * f.reach / sk.rows - 0.195)
			var mid := lip + along * ((s - _distance(lip)) / along.dot(ALONG))
			var spread := along * (per_row * 0.412)
			var line := PackedVector2Array([mid - spread, mid + spread])
			var runs := Shared._schodki_runs(line, sk.ring, cuts)
			if runs.size() != 1 or runs[0][0].distance_to(runs[0][1]) < spread.length() * 1.99:
				break
			var top := lerpf(sk.ha, sk.hb, float(k) / sk.rows)
			for j in per_row:
				var p := mid + along * (j - (per_row - 1) * 0.5) * 0.79
				seats.append(Transform3D(basis, _at(p, top - _water)))
		if seats.size() == count:
			for seat in seats:
				_person(seat, "wave" if _id % 3 == 0 else "watch", true, true)
			return true
	return false


func _group(s: int, count: int, kind: String) -> void:
	if not _open(s, count * 0.42 + 0.5):
		return
	if kind == "steps" and _steps(s, count):
		return
	var sit := kind == "sit"
	if not sit:
		_stone.xform = _frame(s, 0.205)
		_stone.rails(count * 0.81)
	for j in count:
		var at := s + (j - (count - 1) * 0.5) * 0.81
		var frame := _frame(at, 0.048 if sit else 0.715)
		var action: String = ["wave", "lean", "phone", "watch", "lean", "towel", "lean"][(s + j) % 7]
		if sit and action == "lean":
			action = "watch"
		_person(frame, action, sit)


func _reach(i: int, start: int, end: int) -> Node3D:
	_stone = Quay.new()
	_figures = [People.new(), People.new()]
	if start < 641 and end > 441:
		_figures.append(People.new())
	for run in _wall_runs:
		var s := maxi(start, int(run.x))
		var end_of_run := mini(end, int(run.y))
		while s < end_of_run:
			var stop := mini(end_of_run, (s / STEP + 1) * STEP)
			_stone.courses(_point(s), _point(stop), s / STEP)
			s = stop
	_fittings(i, start, end)
	for group: Array in GROUPS[i]:
		_group(group[0], group[1], group[2])
	var reach := _stone.node("quay_%03d" % start)
	reach.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for beat in _figures.size():
		var people := _figures[beat].node(["people_a", "people_b", "stand"][beat])
		people.visible = beat == 0
		people.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		reach.add_child(people)
	return reach


func _fittings(i: int, start: int, end: int) -> void:
	var sign_row: Array = BANNERS[i]
	if _open(sign_row[0], 3.7):
		_stone.xform = _frame(sign_row[0])
		_stone.banner(sign_row[1], _stone.SEA if i % 2 else Color("#ad3020"))
	var a: int = STRINGS[i][0]
	var stop: int = STRINGS[i][1]
	var mid := (a + stop) * 0.5
	if _open(mid, mid - a):
		_stone.xform = _frame(mid, 0.454)
		var local := _stone.xform.affine_inverse()
		_stone.festoon(local * _frame(a, 0.51).origin, local * _frame(stop, 0.51).origin)
	for s: int in LAMPS:
		if s >= start and s < end and _open(s, 0.74):
			_stone.xform = _frame(s, 0.52)
			_stone.lamp()
	for s: int in PARASOLS:
		if s >= start and s < end and _open(s, 3.89):
			for shift: float in [-1.94, 1.94]:
				_stone.xform = _frame(s + shift, 0.76)
				_stone.parasol(s)
	for s: int in [32, 215, 283, 425, 515, 661, 796]:
		if s < start or s >= end or not _open(s, 3):
			continue
		_stone.xform = _frame(s, 0.51)
		if s in [32, 425]:
			_stone.stage()
			_person(_frame(s, 0.72).translated_local(Y * 0.589), "dj")
			for side: float in [-1, 1]:
				_person(_stone.xform.translated_local(Vector3(side * 1.29, 0.589, 0)), "dance")
		elif s in [215, 515, 796]:
			_stone.coffee()
		else:
			_stone.chairs()
	for s: int in [9, 45, 200, 228, 260, 289, 388, 444, 511, 584, 653, 708, 756, 833]:
		if s >= start and s < end and _open(s, 0.55):
			_stone.xform = _frame(s)
			_stone.ladder(_stone.xform.origin.y)
	for j in 8:
		var s := start + 6.0 + 14.5 * j
		for group: Array in GROUPS[i]:
			if group[2] == "sit" and absf(group[0] - s) < group[1] * 0.41 + 0.65:
				s = group[0] - group[1] * 0.41 - 0.78
		if _open(s, 0.65) and absf(s - sign_row[0]) > 4.1:
			_stone.xform = _frame(s)
			_stone.hanger(j % 3 == i % 3, _stone.xform.origin.y)
	for s: int in [266, 434, 571, 730, 816]:
		if s >= start and s < end and _open(s, 1.21):
			_stone.xform = _frame(s, 0.57)
			_stone.planter()
	for s: int in [57, 244, 307, 437, 587, 725, 857]:
		if s >= start and s < end and _open(s, 0.7):
			_stone.xform = _frame(s, 0.32)
			_stone.rescue()
