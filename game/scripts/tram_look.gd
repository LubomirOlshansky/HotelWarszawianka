extends RefCounted
## Street tram finishes. The run plan goes to both the ground mesh and the car's height index.

const PixelFont := preload("res://scripts/pixel_font.gd")
const TramBeds := preload("res://scripts/tram_beds.gd")
## The stretches of tram_beds.json that are drawn: batch 5 (Marszałkowska by the start) waits for
## its phone numbers; check_drive.gd drives it all the same.
const LIVE_BATCH := 4
const MEASURE_BATCH := 5
const FILE := "res://data/tram_beds.json"
enum Kind { OLD, SLABS, GRAVEL, GREEN }
const L_SLABS := TramBeds.PAVING_LAYER
const STEP := 0.09
const RAIL_H := 0.035
const SLAB := TramBeds.PAVING
const STEEL := TramBeds.STEEL
const STEEL_SIDE := Color("#4c4742")
const KERB := Color("#c4bfb5")
const IN := 1.2
const OUT := 1.45
## Close the space between parallel slabs, including where they cross a road at grade.
const IN_MAX := 2.1
const OVERLAP := 0.05
const PAVING_LIFT := TramBeds.PAVING_LIFT
const KERB_W := 0.16
## Each end slopes down to the pavement over this distance.
const RAMP := 1.8
const SPAN := 8.0
const BOARD := Color("#16181b")
const AMBER := Color("#ff9d2e")


## A classified part of one track. Distances are from the mapped track's first point.
class Run:
	var kind: Kind
	var batch: int
	var bed: bool
	var legacy_bed: bool
	var from: float
	var to: float
	var line: PackedVector2Array
	## Height over the pavement at each cross-section.
	var lift := PackedFloat32Array()
	var inside := PackedVector2Array()
	var outside := PackedVector2Array()
	var metres := PackedFloat64Array()
	var profile: Array[PackedVector3Array] = []


static func load_table(map: Node3D, live_batch := LIVE_BATCH) -> Dictionary:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	var table := {"stretches": [], "by_track": {}}
	if not doc is Dictionary or not doc.get("stretches") is Array:
		push_warning("tram_look: invalid tram_beds.json")
		return table
	for item: Variant in doc["stretches"]:
		if not item is Dictionary or not item.get("polygon") is Array or item["polygon"].size() < 6 \
				or item["polygon"].size() % 2 != 0 or not Kind.has(item.get("kind", "")):
			push_warning("tram_look: invalid stretch in tram_beds.json")
			continue
		var batch := int(item.get("batch", 0))
		if batch > live_batch:
			continue
		item["ring"] = map._pts(item["polygon"])
		item["bounds"] = map._poly_box(item["ring"])
		if not item.get("track") is Array or item["track"].size() != 4 \
				or not item.get("metres") is Array or item["metres"].size() != 2:
			push_warning("tram_look: missing track or metres in %s" % item["name"])
			continue
		var p: Array = item["track"]
		var key := Vector4(p[0], p[1], p[2], p[3])
		if not table["by_track"].has(key):
			table["by_track"][key] = []
		table["by_track"][key].append(item)
		table["stretches"].append(item)
	return table


## Use the first live corridor containing this platform.
static func stretch_at(rows: Array, p: Vector2) -> Dictionary:
	for row: Dictionary in rows:
		if (row["bounds"] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, row["ring"]):
			return row
	return {}


## Classify the full source track before building sectors. The generated corridors carry
## their source distances so an adjoining or crossing track never inherits their finish.
static func runs(map: Node3D, table: Dictionary, t: Dictionary, crossings: Array, tracks: Array[Vector4]) -> Array[Run]:
	var out: Array[Run] = []
	var poly: PackedVector2Array = map._pts(t["p"])
	if poly.size() < 2 or int(t.get("dk", -1)) >= 0:
		return out
	var key := Vector4(poly[0].x, poly[0].y, poly[-1].x, poly[-1].y)
	var targeted: Array = table["by_track"].get(key, [])
	if targeted.is_empty():
		return out
	var box: Rect2 = map._poly_box(poly).grow(0.01)
	var local_crossings: Array = crossings.filter(func(row: Array) -> bool: return box.intersects(row[3]))
	var length := 0.0
	var cuts := PackedFloat32Array([0.0])
	var windows: Array[Vector2] = []
	var wide_windows: Array[Vector2] = []
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var span := a.distance_to(b)
		if span < 0.001:
			continue
		_crossing_windows(a, b, length, local_crossings, windows, OUT)
		_crossing_windows(a, b, length, local_crossings, wide_windows, TramBeds.REACH)
		length += span
	cuts.append(length)
	for row: Dictionary in targeted:
		cuts.append(clampf(float(row["metres"][0]), 0.0, length))
		cuts.append(clampf(float(row["metres"][1]), 0.0, length))
	for bed: Array in t.get("bed", []):
		cuts.append(clampf(float(bed[0]), 0.0, length))
		cuts.append(clampf(float(bed[1]), 0.0, length))
	for window: Vector2 in windows + wide_windows:
		cuts.append(clampf(window.x, 0.0, length))
		cuts.append(clampf(window.y, 0.0, length))
	cuts.sort()
	for i in cuts.size() - 1:
		var from := cuts[i]
		var to := cuts[i + 1]
		if to - from < 0.002:
			continue
		var s := (from + to) * 0.5
		var bed := false
		for b: Array in t.get("bed", []):
			bed = bed or (s > float(b[0]) and s < float(b[1]))
		var stretch := {}
		for row: Dictionary in targeted:
			var metres: Array = row["metres"]
			if s >= float(metres[0]) and s <= float(metres[1]) and (bed or row["kind"] != "GRAVEL"):
				stretch = row
				break
		var finish: Kind = Kind[stretch.get("kind", "OLD")]
		var batch := int(stretch.get("batch", 0))
		var legacy_bed := bed
		if finish != Kind.OLD:
			var gaps := windows if finish == Kind.SLABS else wide_windows
			for window: Vector2 in gaps:
				if s > window.x and s < window.y:
					bed = false
		if not out.is_empty():
			var previous := out[-1]
			if previous.kind == finish and previous.batch == batch and previous.bed == bed \
					and previous.legacy_bed == legacy_bed:
				previous.to = to
				continue
		var run := Run.new()
		run.kind = finish
		run.batch = batch
		run.bed = bed
		run.legacy_bed = legacy_bed
		run.from = from
		run.to = to
		out.append(run)
	if out.size() == 1 and out[0].kind == Kind.OLD:
		return []
	for run in out:
		run.line = map._sub_poly(poly, run.from, run.to)
		if run.kind != Kind.OLD:
			_sections(map, poly, run, tracks)
	return out


static func ground_track_lines(map: Node3D, data: Dictionary) -> Array[Vector4]:
	return TramBeds.track_lines(map, data)


## Store the ground-level crossing lines as segments with their half-width, once.
static func crossings(map: Node3D, data: Dictionary, table: Dictionary) -> Array:
	var out: Array = []
	for key: String in ["paths", "roads"]:
		var paths := key == "paths"
		for row: Dictionary in data.get(key, []):
			if int(row.get("dk", -1)) >= 0 or int(row.get("tn", -1)) >= 0:
				continue
			if paths and not row["k"] in ["zebra", "cyclecross"]:
				continue
			var line: PackedVector2Array = map._pts(row["p"])
			if line.size() < 2:
				continue
			var width: float = (map._zebra_bar(row) if row["k"] == "zebra" else 2.2) if paths else float(row["w"])
			var box: Rect2 = map._poly_box(line).grow(width * 0.5 + TramBeds.REACH)
			var near := false
			for entry: Dictionary in table["stretches"]:
				near = near or box.intersects(entry["bounds"])
			if near:
				for i in line.size() - 1:
					var reach := width * 0.5 + TramBeds.REACH * 2.0 + 0.35
					out.append([line[i], line[i + 1], width * 0.5,
							Rect2(line[i], Vector2.ZERO).expand(line[i + 1]).grow(reach)])
	return out


static func _crossing_windows(a: Vector2, b: Vector2, s: float, crossings: Array, windows: Array[Vector2], reach: float) -> void:
	var along := a.direction_to(b)
	for row: Array in crossings:
		var c: Vector2 = row[0]
		var d: Vector2 = row[1]
		var sine := absf(along.cross(c.direction_to(d)))
		if sine < 0.57:
			continue
		# Extend each crossing's centre a little: a zebra split at the track's edge still
		# reaches the slab. The extra width also clears the slab's corner on skew crossings.
		var side := c.direction_to(d)
		var hit: Variant = Geometry2D.segment_intersects_segment(a, b, c - side * reach, d + side * reach)
		if hit != null:
			var at := s + a.distance_to(hit)
			var half := (float(row[2]) + 0.35 + reach * absf(along.dot(side))) / sine
			windows.append(Vector2(at - half, at + half))


## Lay out the ramp feet, ramp tops and spans once for every finish. The slab path
## follows the source track. Beds interpolate the mitres across
## inserted stations so the inside edge of a tight curve cannot double back.
static func _sections(map: Node3D, poly: PackedVector2Array, run: Run, tracks: Array[Vector4]) -> void:
	if run.line.size() < 2:
		return
	var slab := run.kind == Kind.SLABS
	var ramp := minf(RAMP, (run.to - run.from) * 0.5) if run.bed else 0.0
	var cuts := [run.from, run.from + ramp, run.to - ramp, run.to]
	var line := PackedVector2Array()
	var sides := PackedVector2Array()
	if slab:
		for i in cuts.size() - 1:
			if cuts[i + 1] - cuts[i] < 0.001:
				continue
			var piece: PackedVector2Array = map._sub_poly(poly, cuts[i], cuts[i + 1])
			for j in piece.size() - 1:
				_span(line, sides, piece[j], piece[j + 1], Vector2.ZERO, Vector2.ZERO, SPAN)
		line.append(run.line[-1])
	else:
		var clean := _clean_bed(map, run.line)
		if clean.size() < 2:
			# The two endpoints still define the section of a sub-centimetre mapped fragment.
			clean = PackedVector2Array([run.line[0], run.line[-1]])
		var offset: PackedVector2Array = map._offset(clean, 1.0)
		var length := 0.0
		for i in clean.size() - 1:
			length += clean[i].distance_to(clean[i + 1])
		ramp = minf(RAMP, length * 0.5)
		var s := 0.0
		for i in clean.size() - 1:
			var a := clean[i]
			var b := clean[i + 1]
			var d := a.distance_to(b)
			var side_a := offset[i] - a
			var side_b := offset[i + 1] - b
			var from := 0.0
			for cut: float in [ramp - s, length - ramp - s, d]:
				if cut - from <= 0.001 or cut > d:
					continue
				_span(line, sides, a.lerp(b, from / d), a.lerp(b, cut / d),
						side_a.lerp(side_b, from / d), side_a.lerp(side_b, cut / d), TramBeds.SPAN, map)
				from = cut
			s += d
		line.append(clean[-1])
		sides.append(offset[-1] - clean[-1])
	run.line = line
	var s := run.from
	var top := bed_height(run.kind)
	var length := 0.0
	for i in line.size() - 1:
		length += line[i].distance_to(line[i + 1])
	for i in line.size():
		if i > 0:
			s += line[i - 1].distance_to(line[i])
		var end := run.to if slab else run.from + length
		run.metres.append(s)
		run.lift.append(top * clampf(minf(s - run.from, end - s) / RAMP, 0.0, 1.0) if run.bed else 0.0)
	run.lift[-1] = 0.0
	if slab:
		var left: PackedVector2Array = map._offset(line, -1.0)
		var widths := PackedFloat32Array()
		var nearby := TramBeds.nearby_lines(line, tracks)
		for i in line.size():
			var gap := TramBeds.opposing_gap(line[i], line[i].direction_to(left[i]), nearby)
			widths.append(-maxf(IN, gap * 0.5 + OVERLAP) if gap <= 2.0 * IN_MAX else -IN)
		run.inside = map._offset_var(line, widths)
		run.outside = map._offset(line, OUT)
	else:
		TramBeds.layout(run, sides, tracks, run.kind == Kind.GREEN)


static func _span(line: PackedVector2Array, sides: PackedVector2Array, a: Vector2, b: Vector2,
		left: Vector2, right: Vector2, max_span: float, map: Node3D = null) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / max_span))
	for k in n:
		var t := float(k) / n
		var p := a.lerp(b, t)
		var side := left.lerp(right, t)
		if map != null:
			var u := float(k + 1) / n
			_bed_span(map, line, sides, p, a.lerp(b, u), side, left.lerp(right, u))
		else:
			line.append(p)
			sides.append(side)


## Resolve the outer shoulder and the running surface where the surveyed ground
## changes slope between stations. The driver and the mesh get the same new stations.
static func _bed_span(map: Node3D, line: PackedVector2Array, sides: PackedVector2Array,
		a: Vector2, b: Vector2, left: Vector2, right: Vector2) -> void:
	if a.distance_squared_to(b) > 2.25:
		for off: float in [-TramBeds.IN, 0.0, TramBeds.OUT]:
			var p := a + left * off
			var q := b + right * off
			var h0: float = map.terrain_height(p.x, p.y)
			var h1: float = map.terrain_height(q.x, q.y)
			for t: float in [0.25, 0.5, 0.75]:
				var sample := p.lerp(q, t)
				if absf(lerpf(h0, h1, t) - map.terrain_height(sample.x, sample.y)) <= 0.01:
					continue
				var mid := a.lerp(b, 0.5)
				var side := left.lerp(right, 0.5)
				_bed_span(map, line, sides, a, mid, left, side)
				_bed_span(map, line, sides, mid, b, side, right)
				return
	line.append(a)
	sides.append(left)


static func _clean_bed(map: Node3D, line: PackedVector2Array) -> PackedVector2Array:
	var planar := PackedVector3Array([Vector3(line[0].x, 0.0, line[0].y)])
	for i in range(1, line.size() - 1):
		var p := Vector3(line[i].x, 0.0, line[i].y)
		if planar[-1].distance_to(p) >= TramBeds.MIN_STEP:
			planar.append(p)
	var end := Vector3(line[-1].x, 0.0, line[-1].y)
	if planar[-1].distance_to(end) >= TramBeds.MIN_STEP or planar.size() == 1:
		planar.append(end)
	else:
		planar[-1] = end
	var clean := PackedVector2Array()
	for p: Vector3 in map._stair_simplify(planar, TramBeds.PLAN_TOL):
		clean.append(Vector2(p.x, p.z))
	return clean


static func bed_height(kind: Kind) -> float:
	match kind:
		Kind.SLABS:
			return STEP
		Kind.GRAVEL:
			return TramBeds.GRAVEL_TOP
		Kind.GREEN:
			return TramBeds.GREEN_TOP
	return 0.0


## Dense samples only for ground routes near the support cells. The prebuilt index saves the
## samples by route number, so trams need neither the planner nor a terrain scan at startup.
static func height_profiles(map: Node3D, data: Dictionary) -> Dictionary:
	var profiles := {}
	var tracks: Array = data.get("trams", [])
	var rate: float = map.TRAM_HEIGHT_RATE
	for route in tracks.size():
		var track: Dictionary = tracks[route]
		if int(track.get("dk", -1)) >= 0:
			continue
		var line: PackedVector2Array = map._pts(track["p"])
		if not _near_support(line, map._tram_support_cells, map.RAISE_CELL):
			continue
		var length := 0.0
		var ends := PackedFloat32Array([0.0])
		for i in line.size() - 1:
			length += line[i].distance_to(line[i + 1])
			ends.append(length)
		var heights := PackedFloat32Array()
		heights.resize(ceili(length * rate) + 2)
		var leg := 0
		for i in heights.size():
			var s := minf(i / rate, length)
			while leg < line.size() - 2 and ends[leg + 1] < s:
				leg += 1
			var n := maxf(ends[leg + 1] - ends[leg], 0.0001)
			var p := line[leg].lerp(line[leg + 1], (s - ends[leg]) / n)
			heights[i] = map._tram_ground(p.x, p.y, map.terrain_height(p.x, p.y))
		profiles[route] = heights
	return profiles


## Test the route's centre corridor against the support index once during the build.
static func _near_support(line: PackedVector2Array, cells: Dictionary, size: float) -> bool:
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var box := Rect2(a, Vector2.ZERO).expand(b).grow(2.0)
		for z in range(floori(box.position.y / size), floori(box.end.y / size) + 1):
			for x in range(floori(box.position.x / size), floori(box.end.x / size) + 1):
				if not cells.has(Vector2i(x, z)):
					continue
				var mid := (Vector2(x, z) + Vector2(0.5, 0.5)) * size
				if mid.distance_to(Geometry2D.get_closest_point_to_segment(mid, a, b)) <= size * 0.71 + 2.0:
					return true
	return false


static func slab_quad(run: Run, i: int) -> PackedVector2Array:
	return PackedVector2Array([run.inside[i], run.inside[i + 1], run.outside[i + 1], run.outside[i]])


## The bed top below the rail head is the same triangulated surface the car drives on.
static func support(map: Node3D, run: Run) -> Array[PackedVector3Array]:
	var quads: Array[PackedVector3Array] = []
	if run.profile.is_empty():
		for i in run.line.size() - 1:
			var plan := slab_quad(run, i)
			var quad := PackedVector3Array()
			for k in 4:
				var p := plan[k]
				var section := i + int(k == 1 or k == 2)
				quad.append(Vector3(p.x, map.terrain_height(p.x, p.y) + map.Y_ROAD + PAVING_LIFT + run.lift[section], p.y))
			quads.append(quad)
		return quads
	var bands := TramBeds.GREEN_BANDS if run.kind == Kind.GREEN else TramBeds.GRAVEL_BANDS
	var previous := TramBeds.surface_row(map, run.profile[0])
	for i in range(1, run.profile.size()):
		var row := TramBeds.surface_row(map, run.profile[i])
		for k in bands.size() - 1:
			var j: int = bands[k]
			var next: int = bands[k + 1]
			quads.append(PackedVector3Array([previous[j], row[j], row[next], previous[next]]))
		previous = row
	return quads


## Draw the coloured top and the steel in the same ground surface as the former rails.
static func track(map: Node3D, st, run: Run) -> void:
	if run.line.size() < 2:
		return
	if not run.profile.is_empty():
		TramBeds.track(map, st, run, run.kind == Kind.GREEN)
		return
	var bias: float = map._drape_bias
	if run.kind == Kind.SLABS:
		var kerb: PackedVector2Array = map._offset(run.line, OUT - KERB_W)
		var s := run.from
		for i in run.line.size() - 1:
			var a := run.line[i]
			var b := run.line[i + 1]
			var h0: float = map.Y_ROAD + PAVING_LIFT + run.lift[i]
			var h1: float = map.Y_ROAD + PAVING_LIFT + run.lift[i + 1]
			var q := slab_quad(run, i)
			# Share the islands' bias so that the visible top at an overlap is the higher one.
			map._drape_bias = minf(bias, 0.34 if run.bed else 0.356)
			map._layer = L_SLABS
			map._axis = a.direction_to(b)
			map._across0 = map._axis.cross(a)
			map._along0 = a.dot(map._axis) - s
			_top(map, st, q, h0, h1, SLAB)
			map._across0 = 0.0
			map._along0 = 0.0
			if run.bed:
				map._layer = map.L_ISLAND
				_top(map, st, PackedVector2Array([kerb[i], kerb[i + 1], q[2], q[3]]), h0 + 0.008, h1 + 0.008, KERB)
				_wall(map, st, q[3], q[2], map.Y_ROAD - 0.02, map.Y_ROAD - 0.02, h0 + 0.008, h1 + 0.008, 1.0, KERB.darkened(0.2))
				_wall(map, st, q[0], q[1], map.Y_ROAD - 0.02, map.Y_ROAD - 0.02, h0, h1, -1.0, SLAB.darkened(0.2))
			s += a.distance_to(b)
	map._drape_bias = bias
	for side: float in [-1.0, 1.0]:
		_rail(map, st, run, side)
	map._axis = Vector2.ZERO
	map._across0 = 0.0


static func _rail(map: Node3D, st, run: Run, side: float) -> void:
	var line: PackedVector2Array = map._offset(run.line, side * 0.72)
	var raised := run.kind == Kind.SLABS and run.bed
	var half := 0.06 if raised else 0.15
	var left: PackedVector2Array = map._offset(run.line, side * 0.72 - half)
	var right: PackedVector2Array = map._offset(run.line, side * 0.72 + half)
	for i in line.size() - 1:
		var lift0 := run.lift[i] if raised else 0.0
		var lift1 := run.lift[i + 1] if raised else 0.0
		var y0: float = map.Y_MARK + 0.005 + lift0 + RAIL_H * lift0 / STEP
		var y1: float = map.Y_MARK + 0.005 + lift1 + RAIL_H * lift1 / STEP
		map._layer = map.L_RAIL
		map._axis = line[i].direction_to(line[i + 1]) * side
		map._across0 = map._axis.cross(line[i])
		_top(map, st, PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), y0, y1, STEEL)
		if raised:
			map._layer = map.L_RAIL
			_wall(map, st, left[i], left[i + 1], map.Y_ROAD + lift0, map.Y_ROAD + lift1, y0, y1, -1.0, STEEL_SIDE)
			_wall(map, st, right[i], right[i + 1], map.Y_ROAD + lift0, map.Y_ROAD + lift1, y0, y1, 1.0, STEEL_SIDE)


static func _top(map: Node3D, st, q: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	map._quad(st, Vector3(q[0].x, y0, q[0].y), Vector3(q[1].x, y1, q[1].y),
			Vector3(q[2].x, y1, q[2].y), Vector3(q[3].x, y0, q[3].y), Vector3.UP, col)


## An end face slopes with the same corners as the top, including the road-to-slab rail joint.
static func _wall(map: Node3D, st, a: Vector2, b: Vector2, lo0: float, lo1: float, hi0: float, hi1: float,
		side: float, col: Color) -> void:
	var d := a.direction_to(b)
	map._draped_wall(st, a, b, lo0, hi0, Vector2(-d.y, d.x) * side, col, SPAN * 1.1, lo1, hi1)


## Paving and the board share the island slab's datum and every break in its height profile.
static func island(map: Node3D, st, a: Dictionary, poly: PackedVector2Array, top: float, level: Callable,
		profile: PackedFloat32Array) -> void:
	var axis := Vector2.ZERO
	var far := 0.0
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > far:
			far = e.length()
			axis = e.normalized()
	var across := Vector2(-axis.y, axis.x)
	var lo := Vector2(INF, INF)
	for p in poly:
		lo = lo.min(Vector2(p.dot(axis), p.dot(across)))
	for part: PackedVector2Array in map._profile_parts(profile, poly):
		var part_min := Vector2(INF, INF)
		var part_max := -part_min
		for p in part:
			var q := Vector2(p.dot(axis), p.dot(across)) - lo
			part_min = part_min.min(q)
			part_max = part_max.max(q)
		for i in range(maxi(0, floori(part_min.x)), ceili(part_max.x)):
			for j in range(maxi(0, floori(part_min.y)), ceili(part_max.y)):
				var u := lo.x + i
				var v := lo.y + j
				var flag := PackedVector2Array([axis * u + across * v, axis * (u + 0.97) + across * v,
						axis * (u + 0.97) + across * (v + 0.97), axis * u + across * (v + 0.97)])
				var tone: Color = [Color("#b9b4aa"), Color("#aea99f"), Color("#c2bdb3")][(i * 7 + j * 5 + i * j) % 3]
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(flag, part):
					map._fill(st, piece, top + 0.004, tone, level)
	map._tram_island(st, a, poly, top, level, false, profile, true)
	# A narrow island can fit the case lengthwise, facing the track and the road.
	for heading: Vector2 in [axis, across]:
		var at: Vector2 = map._tram_board_site(a, poly, heading, top, level)
		if at.is_finite():
			_board(map, st, at, heading, top + (float(level.call(at)) if level.is_valid() else 0.0))
			break


## Warsaw's departure board: a black case on a grey post, its amber lines read from either face.
static func _board(map, st, at: Vector2, axis: Vector2, top: float) -> void:
	var turn := Basis(Vector3.UP, atan2(axis.x, axis.y))
	map._box_oriented(st, Vector3(at.x, top + 1.75, at.y), turn, Vector3(0.12, 3.5, 0.12), Color("#7c8481"))
	var mid := Vector3(at.x, top + 3.15, at.y)
	map._box_oriented(st, mid, turn, Vector3(1.9, 0.86, 0.22), BOARD)
	var keep: Vector2 = map._uv2
	map._uv2 = Vector2(map.Landmarks.M_LAMP, -1.0)
	for s: float in [-1.0, 1.0]:
		var n := turn * Vector3(0, 0, s)
		var right := Vector3.UP.cross(n)
		var y := 0.33
		for row: Array in [["4 ŻERAŃ", "1"], ["15 OCHOTA", "3"], ["35 BEMOWO", "7"]]:
			for part: Array in [[row[0], -0.84], [row[1], 0.72]]:
				var from: Vector3 = mid + n * 0.125 + right * float(part[1]) + Vector3.UP * y
				for rect: Rect2i in PixelFont.rects(part[0]):
					var p := from + right * (rect.position.x * 0.026) + Vector3.DOWN * ((rect.position.y - PixelFont.BODY) * 0.026)
					var w := right * (rect.size.x * 0.026 - 0.002)
					var h := Vector3.DOWN * (rect.size.y * 0.026 - 0.002)
					map._quad(st, p, p + w, p + w + h, p + h, n, AMBER)
			y -= 0.26
	map._uv2 = keep
