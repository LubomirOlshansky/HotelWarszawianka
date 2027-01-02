extends SceneTree
## Plan and build paired 100 m runs in the production ground vertex format.

const Builder := preload("res://scripts/map_builder.gd")
const Look := preload("res://scripts/tram_look.gd")
const Beds := preload("res://scripts/tram_beds.gd")
const EPS := 0.001
const PAIR_BUDGET := 1170  ## About 6000 gross triangles over 512 m of double track.

var failures: Array[String] = []


## The game's own builder on ground that slopes evenly: only the stored ground height is the check's,
## so the real terrain_height still runs.
class TestMap extends Builder:
	var grade := Vector2.ZERO

	func _fill_height(x: float, z: float) -> float:
		return grade.dot(Vector2(x, z))


func _initialize() -> void:
	for kind: Look.Kind in [Look.Kind.SLABS, Look.Kind.GRAVEL, Look.Kind.GREEN]:
		for shape: String in ["straight", "curved", "sloped"]:
			_check_run(kind, shape)
	_check_crossings()
	_check_canopies()
	for problem in failures:
		print("FAIL: ", problem)
	print("check_tram_beds: ", "OK" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


## No tram mast stands through one of the green canopies by Centralna.
func _check_canopies() -> void:
	var map := TestMap.new()
	for row: Array in Builder.Landmarks.CEN_VAULTS:
		var at: Vector2 = row[0]
		var down: Vector2 = row[1]
		for along: float in [-7.0, 0.0, 7.0]:
			for aside: float in [-3.0, 0.0, 3.0]:
				_need(not map._tram_pole_free(at + down * along + down.orthogonal() * aside, {}, {}), "a mast may stand in the canopy at %s" % at)
		_need(map._tram_pole_free(at + down * 9.0, {}, {}), "no mast may stand past the canopy at %s" % at)
	map.free()


func _check_run(kind: Look.Kind, shape: String) -> void:
	var map := TestMap.new()
	if shape == "sloped":
		map.grade = Vector2(0.14, -0.05)
	var a := PackedVector2Array([Vector2.ZERO])
	if shape == "curved":
		# Bends inside both end ramps, plus a wider-than-nominal gap that needs a paired shoulder.
		for i in 22:
			var step := 5.0
			if i == 0 or i == 21:
				step = 0.8
			elif i == 1 or i == 20:
				step = 4.2
			a.append(a[-1] + Vector2.from_angle(i * 0.0625) * step)
	else:
		a.append(Vector2(100.0, 0.0))
	var b := map._offset(a, -5.0 if shape == "curved" else -3.9)
	var back := b.duplicate()
	back.reverse()
	var clipped := a.duplicate()
	if shape == "curved" and kind != Look.Kind.SLABS:
		# A rounded bed limit may land just past a mapped vertex with a much shorter chord.
		var chopped := a[-1] - a[-2].direction_to(a[-1]).rotated(0.6) * 0.006
		clipped.insert(clipped.size() - 1, chopped)
	var first_track := _track(clipped)
	var second_track := _track(back)
	map.data = {"trams": [first_track, second_track]}
	var first := _build(map, first_track, kind)
	var second := _build(map, second_track, kind)
	var count: float = (first[Mesh.ARRAY_VERTEX].size() + second[Mesh.ARRAY_VERTEX].size()) / 3.0
	var label := "%s %s" % [Look.Kind.keys()[kind], shape]
	_need(count > 0 and count <= PAIR_BUDGET, label + " exceeds the paired triangle budget")
	var plan := PackedVector2Array()
	if kind != Look.Kind.SLABS:
		_check_mesh(map, first, a, kind, label, plan)
		_check_mesh(map, second, back, kind, label, plan)
		for i in a.size() - 1:
			for f: float in [0.15, 0.5, 0.85]:
				_need(_covered(plan, a[i].lerp(a[i + 1], f), b[i].lerp(b[i + 1], f)),
						label + " has a hole between the tracks in segment %d" % i)
	print("tram_beds %s: %d triangles per pair" % [label, count])
	map.free()


func _track(points: PackedVector2Array) -> Dictionary:
	var flat: Array[float] = []
	var length := 0.0
	for i in points.size():
		flat.append(points[i].x)
		flat.append(points[i].y)
		if i > 0:
			length += points[i - 1].distance_to(points[i])
	return {"p": flat, "bed": [[0.0, length]]}


func _plan(map: TestMap, track: Dictionary, kind: Look.Kind, crossings: Array = []) -> Array[Look.Run]:
	var p: Array = track["p"]
	var key := Vector4(p[0], p[1], p[-2], p[-1])
	var matching := {"kind": Look.Kind.keys()[kind], "batch": Look.LIVE_BATCH, "metres": track["bed"][0]}
	var table := {"by_track": {key: [matching]}}
	return Look.runs(map, table, track, crossings, Look.ground_track_lines(map, map.data))


func _build(map: TestMap, track: Dictionary, kind: Look.Kind, crossings: Array = []) -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	map._drape_bias = 0.46
	for run in _plan(map, track, kind, crossings):
		Look.track(map, st, run)
	return st.commit_to_arrays()


func _check_crossings() -> void:
	var map := TestMap.new()
	var track := _track(PackedVector2Array([Vector2.ZERO, Vector2(100.0, 0.0)]))
	track["bed"] = [[0.0, 90.0]]
	var opposite := _track(PackedVector2Array([Vector2(100.0, -3.9), Vector2(0.0, -3.9)]))
	opposite["bed"] = [[0.0, 90.0]]
	map.data = {"trams": [track, opposite]}
	var crossings := []
	for x: float in [25.0, 50.0, 75.0]:
		crossings.append([Vector2(x, -3.0), Vector2(x, 3.0), 2.0, Rect2(x - 5.0, -5.0, 10.0, 10.0)])
	for kind: Look.Kind in [Look.Kind.SLABS, Look.Kind.GRAVEL, Look.Kind.GREEN]:
		var runs := _plan(map, track, kind, crossings)
		var label: String = Look.Kind.keys()[kind]
		var flush := 0
		var ramps := 0
		for run in runs:
			if run.kind == Look.Kind.OLD:
				continue
			_need(absf(run.lift[0]) < EPS and absf(run.lift[-1]) < EPS, label + " is raised at a run join")
			if run.bed:
				var ramp: float = run.metres[1] - run.metres[0]
				_need(absf(ramp - Look.RAMP) < EPS and absf(run.lift[1] - Look.bed_height(kind)) < EPS,
						label + " has an incorrect ramp")
				ramps += 1
			else:
				_need(run.lift.count(0.0) == run.lift.size(), label + " is raised at a crossing")
				flush += 1
		_need(flush == 3 and ramps == 4, label + " did not plan all three crossings")
		var plan := PackedVector2Array()
		for t: Dictionary in map.data["trams"]:
			var mesh := _build(map, t, kind, crossings)
			var layers: PackedVector2Array = mesh[Mesh.ARRAY_TEX_UV]
			var vertices: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
			for i in range(0, vertices.size(), 3):
				if layers[i].y in [Look.L_SLABS, map.L_BALLAST, map.L_GRAVEL, map.L_GREEN, map.L_ISLAND]:
					for j in range(i, i + 3):
						plan.append(Vector2(vertices[j].x, vertices[j].z))
		for x: float in [20.0, 25.0, 50.0, 75.0, 85.0]:
			_need(_covered(plan, Vector2(x, 0.0), Vector2(x, -3.9)),
					label + " shows bare road between its tracks at %s" % x)
		var deck := track.duplicate()
		deck["dk"] = 0
		_need(_plan(map, deck, kind, crossings).is_empty(), label + " changed a deck")
	map.free()


func _check_mesh(map: TestMap, mesh: Array, run: PackedVector2Array, kind: Look.Kind,
		label: String, plan: PackedVector2Array) -> void:
	var points: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = mesh[Mesh.ARRAY_NORMAL]
	var layers: PackedVector2Array = mesh[Mesh.ARRAY_TEX_UV]
	var start := run[0].direction_to(run[1])
	var end := run[-2].direction_to(run[-1])
	var start_seen := false
	var end_seen := false
	var bed_seen := false
	var rail_seen := false
	var sides_seen := false
	var rail_h := Beds.GREEN_RAIL_H if kind == Look.Kind.GREEN else Beds.RAIL_H
	var bed_h := Look.bed_height(kind)
	for i in range(0, points.size(), 3):
		var cross := (points[i + 2] - points[i]).cross(points[i + 1] - points[i])
		var normal := normals[i]
		var side: bool = layers[i].y == map.L_RAIL and absf(normal.y) < 0.5  # a rail's head lies in its sides' layer
		if side:
			sides_seen = true
			var middle := (points[i] + points[i + 1] + points[i + 2]) / 3.0
			_need(_outward(Vector2(middle.x, middle.z), normal, run), label + " has an inward rail wall")
		else:
			_need(normal.y > 0.0, label + " has a downward face")
		_need(cross.length_squared() > 0.0 and normal.dot(cross.normalized()) > (0.999 if side else 0.95),
				label + " has inconsistent winding and normals")
		for j in range(i, i + 3):
			var p := Vector2(points[j].x, points[j].z)
			var above := points[j].y - map._surface_height(p.x, p.y) - map.Y_ROAD - Beds.PAVING_LIFT
			if not side:
				plan.append(p)
			var layer := layers[j].y
			var flush: float = map.Y_MARK + 0.005 - map.Y_ROAD - Beds.PAVING_LIFT if layer == Beds.L_STEEL or side else 0.0
			if absf((p - run[0]).dot(start)) < EPS:
				start_seen = true
				_need(above >= -EPS and above <= flush + EPS, label + " starts above street level")
			if absf((p - run[-1]).dot(end)) < EPS:
				end_seen = true
				_need(above >= -EPS and above <= flush + EPS, label + " ends above street level")
			if layer == map.L_BALLAST or layer == map.L_GREEN:
				bed_seen = bed_seen or absf(above - bed_h) < EPS
				_need(above <= bed_h + EPS, label + " exceeds its driving height")
			if layer == Beds.L_STEEL and not side:
				rail_seen = rail_seen or absf(above - bed_h - rail_h) < EPS
				_need(above <= bed_h + rail_h + EPS, label + " has a rail above its profile")
	_need(start_seen and end_seen and bed_seen and rail_seen and sides_seen == (kind != Look.Kind.GREEN), label + " is missing part of its profile")


func _outward(p: Vector2, normal: Vector3, run: PackedVector2Array) -> bool:
	var best := INF
	var signed_width := 0.0
	var lateral := Vector2.ZERO
	for i in run.size() - 1:
		var a := run[i]
		var b := run[i + 1]
		var delta := p - Geometry2D.get_closest_point_to_segment(p, a, b)
		if delta.length_squared() < best:
			best = delta.length_squared()
			lateral = a.direction_to(b).orthogonal() * -1.0
			signed_width = delta.dot(lateral)
	var offset := signed_width - signf(signed_width) * Beds.GAUGE_HALF
	return absf(normal.y) < EPS and Vector2(normal.x, normal.z).dot(lateral) * offset > 0.0


## Intersect the centre-to-centre cross section with the upward triangles and merge their
## intervals. This detects a crack even when there is plenty of coverage on either side.
func _covered(plan: PackedVector2Array, a: Vector2, b: Vector2) -> bool:
	var bands: Array[Vector2] = []
	var ray := b - a
	for i in range(0, plan.size(), 3):
		var lo := INF
		var hi := -INF
		for edge in 3:
			var p := plan[i + edge]
			var q := plan[i + (edge + 1) % 3]
			var hit: Variant = Geometry2D.line_intersects_line(a, ray.normalized(), p, q - p)
			if hit == null or (hit - p).dot(hit - q) > EPS * EPS:
				continue
			var at: float = (hit - a).dot(ray) / ray.length_squared()
			lo = minf(lo, at)
			hi = maxf(hi, at)
		if lo <= hi and hi >= 0.0 and lo <= 1.0:
			bands.append(Vector2(lo, hi))
	bands.sort()
	var covered := 0.0
	for band in bands:
		if band.x > covered + EPS:
			return false
		covered = maxf(covered, band.y)
	return covered >= 1.0 - EPS


func _need(ok: bool, problem: String) -> void:
	if not ok and not failures.has(problem):
		failures.append(problem)
