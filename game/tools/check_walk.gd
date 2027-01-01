extends SceneTree
## TD-31: walk the lane graph and structure widths on both city paths from the map index.
## FALL: the carried driving height drops more than 1 m between adjacent lane samples.
## HIDDEN: the raw level (`_drive_level`) carried drops over 1 m while driving height does not: a
## per-read fallback hiding a gap (STRIP did, until TD-31 PR 3 made the gaps seams); 0 since.
## GRADE: the driving grade exceeds 12% over 4 m, outside 12 m of deck ends and portals.
## HOLE: drawn and sampled level-zero ground differ by over 0.10 m outside tunnel corridors.
## LEVEL: the traffic surface and driving height differ by over 0.5 m at the lane point (and, TD-31 PR 4,
## no walker on the W-Z portal's lid where the car drives; FALL also on walkers over a lid).
## SAG: traffic's interpolated height differs from its own surface by over 0.10 m.
## CROSS: a dip over 1.2 m across a corridor recovers before the far edge.
## PROBE: FALL, HIDDEN and CROSS along eight headings, keyed by site and finding kind.
## SEAM: along a grass median, over the joint of two of its cross-sections, the car's height steps or a kerb
## is felt (map_builder.gd `kerb_feel`); or over the median's side none is.
## PATHS: paired height reads differ by over 0.01 m or disagree on a non-finite value.
## NAN: a sampled height is NaN or infinite.
## The W-Z probe also holds the drawn ground profile to 0.02 m on each path.
## Both paths take under two minutes on one core. The baseline in tools/check_walk_baseline.json
## ratchets the worst per 20 m cell or named probe. Add -- --record to re-record it:
##   godot --headless --path game --script res://tools/check_walk.gd [-- --record]
## Other options: --path=runtime|prebuilt|both --verbose --box=x0,z0,x1,z1 --plant-gap

const MapBuilder := preload("res://scripts/map_builder.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const INDEX_JSON := "res://map/index.json"
const INDEX_SCENE := "res://map/index.res"
const BASELINE := "../tools/check_walk_baseline.json"

const STEP := 0.5
const CROSS_STEP := 5.0
const FALL_DROP := 1.0
const GRADE_MAX := 0.12
const HOLE_BIAS := 0.10
const LEVEL_TOL := 0.50
const SAG_TOL := 0.10
const CROSS_DROP := 1.2
const PATHS_TOL := 0.01
const PATHS_NAN := 99.0
const WORSE_TOL := 0.02
const GRADE_WORSE_TOL := 0.005
const EDGE_MARGIN := 14.0
const GRADE_RUN := 4.0
const GRADE_SAMPLES := int(GRADE_RUN / STEP)
const GRADE_EXEMPT := 12.0
const CELL := 20.0
const GAP_WIDTH := 2.0
## Near the west end of the long Łazienkowski road piece, in a cell clear of existing lane falls.
const GAP_FRACTION := 0.9
const KINDS := ["FALL", "HIDDEN", "GRADE", "HOLE", "LEVEL", "SAG", "CROSS", "PROBE", "SEAM", "PATHS", "NAN"]
const PROBE_STEP := 0.25
const PROBE_REACH := 6.0
const PROBE_KINDS := ["FALL", "HIDDEN", "CROSS"]
const PORTAL_PROBE := "W-Z tunnel hole by Plac Zamkowy"
## Name, exact map point, along-road heading, and seed height on the intended surface.
const PROBES := [
	# PT-41 (once map_builder.gd's FILL_SEAM, a seam since TD-31 PR 3) and check_stuck_spots.gd's replay.
	["PT-41 Poniatowski approach slit", Vector2(937.5, -135.9), Vector2(0.9487, -0.3162), -4.48],
	# TD-31 PR 3's review (Astra): the road's and the tram's approaches 9 m west of PT-41, 1.75 m over
	# the ground between them (under the seams' first drop rule of 2 m).
	["Poniatowski approach road-to-tram slit", Vector2(927.633, -132.729), Vector2(0.9487, -0.3162), -4.63],
	# 7cab93e4 added both west-end strip coordinates and heights to check_stuck_spots.gd SEAMS.
	["Poniatowski west deck-to-approach strip", Vector2(850.5, -107.0), Vector2(0.9487, -0.3162), -4.73],
	["Poniatowski west road-to-tram strip", Vector2(843.0, -112.5), Vector2(0.9487, -0.3162), -4.69],
	# f8ba22d3 (once DECK_JOINT_SLACK, a seam since TD-31 PR 3). Shared road-piece ends in deck group 2.
	["Świętokrzyski pylon joint north carriageway", Vector2(876.0, -1002.7), Vector2(0.814, -0.581), -11.53],
	["Świętokrzyski pylon joint south carriageway", Vector2(875.1, -990.5), Vector2(0.827, -0.562), -11.25],
	# #1019 / 1220267e: the square over the W-Z's east mouth (frame (-681.5, -1406.1)), a level since
	# TD-31 PR 4 (map_builder `_make_lids`). 6.25 m inside the mouth, so the walks end on the lid at the
	# headwall's solid face and never step off it into the open cut (a wall stands there).
	[PORTAL_PROBE, Vector2(-687.734, -1405.630), Vector2(0.9971, -0.0757), 5.47],
]

var _path := "both"
var _record := false
var _verbose := false
var _plant_gap := false
var _boxed := false
var _box := Rect2()
var _findings: Dictionary[String, Dictionary] = {}
var _baseline: Dictionary = {}
var _grade_ends: Dictionary[Vector2i, PackedVector2Array] = {}
var _sample_count := 0
var _gap_at := Vector2.ZERO
var _gap_active := false
var _gap_key := ""
var _probe_findings: Dictionary[String, Vector3i] = {}
var _portal_trace: Array = []
var _portal_drawn: Dictionary[String, Array] = {}
var _baseline_drawn: Dictionary = {}

## The ordering is the index's edge, lane and distance order, then piece and cross-section order.
## Packed (x, z, drive, raw) and (lane, surface, terrain, drawn). INF marks an unused field.
var _runtime_samples := PackedVector4Array()
var _runtime_heights := PackedVector4Array()
var _comparing := false
var _medians: Array = []
var _path_mismatch := false


func _open_map(prebuilt: bool) -> MapBuilder:
	var map: MapBuilder
	if prebuilt:
		if not ResourceLoader.exists(INDEX_SCENE):
			print("check_walk: missing map/index.res (run tools/setup_map.sh)")
			return null
		var scene := load(INDEX_SCENE) as PackedScene
		if scene == null:
			print("check_walk: could not load map/index.res")
			return null
		map = scene.instantiate() as MapBuilder
		root.add_child(map)
		SectorStreamer.ready_prebuilt(map)
	else:
		var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON))
		if not index is Dictionary:
			print("check_walk: could not read map/index.json (run tools/setup_map.sh)")
			return null
		map = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
		map.data = map.index_data
	return map


func _initialize() -> void:
	var start := Time.get_ticks_msec()
	if not _parse_args() or (not _record and not _read_baseline()):
		quit(1)
		return
	if _path != "prebuilt" and not _walk_path(false):
		quit(1)
		return
	if _path != "runtime" and not _walk_path(true):
		quit(1)
		return
	print("check_walk: total %d ms" % (Time.get_ticks_msec() - start))
	if _record:
		if not _write_baseline():
			quit(1)
			return
		_report()
		quit(0)
	else:
		quit(_report())


func _parse_args() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg == "--nosave":
			continue
		if arg.begins_with("--path="):
			_path = arg.trim_prefix("--path=")
		elif arg.begins_with("--box="):
			var coords := arg.trim_prefix("--box=").split(",")
			if coords.size() != 4:
				print("check_walk: expected --box=x0,z0,x1,z1")
				return false
			for coord in coords:
				if not coord.is_valid_float() or not is_finite(float(coord)):
					print("check_walk: invalid box coordinate %s" % coord)
					return false
			var lo := Vector2(float(coords[0]), float(coords[1]))
			var hi := Vector2(float(coords[2]), float(coords[3]))
			if hi.x <= lo.x or hi.y <= lo.y:
				print("check_walk: box must have positive width and depth")
				return false
			_box = Rect2(lo, hi - lo)
			_boxed = true
		elif arg == "--record":
			_record = true
		elif arg == "--verbose":
			_verbose = true
		elif arg == "--plant-gap":
			_plant_gap = true
		else:
			print("check_walk: unknown argument %s" % arg)
			return false
	if _path not in ["both", "runtime", "prebuilt"]:
		print("check_walk: expected --path=runtime|prebuilt|both")
		return false
	if _plant_gap and (_path == "prebuilt" or _record):
		print("check_walk: --plant-gap requires the runtime path and a recorded baseline")
		return false
	return true


func _read_baseline() -> bool:
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(_baseline_path()))
	if not saved is Dictionary or not saved.get("keys") is Dictionary:
		print("check_walk: could not read tools/check_walk_baseline.json (use --record)")
		return false
	_baseline = saved["keys"]
	_baseline_drawn = saved.get("probes", {}).get(PORTAL_PROBE, {}).get("drawn", {})
	for key: String in _baseline.keys():
		var parts := key.split(" ")
		var entry: Variant = _baseline[key]
		var probe := key.begins_with("PROBE ") and parts.size() > 2 and parts[-1] in PROBE_KINDS
		var cell := parts.size() == 3 and parts[0] in KINDS and parts[0] != "PROBE" \
				and parts[1].is_valid_int() and parts[2].is_valid_int()
		if not (probe or cell) or not entry is Dictionary or not entry.has("n") or not entry.has("worst"):
			print("check_walk: invalid baseline key %s" % key)
			return false
		if _boxed:
			if probe:
				if not _probe_in_box(key.substr(6, key.rfind(" ") - 6)):
					_baseline.erase(key)
			else:
				var origin := Vector2(int(parts[1]), int(parts[2])) * CELL
				if not _box.intersects(Rect2(origin, Vector2.ONE * CELL)):
					_baseline.erase(key)
	return true


func _walk_path(prebuilt: bool) -> bool:
	var start := Time.get_ticks_msec()
	var map := _open_map(prebuilt)
	if map == null:
		return false
	var graph := LaneGraph.new(map.data["graph"], map)
	# Keep the same cross-section stations when the selftest splits a piece.
	var decks := map._decks.duplicate() if _plant_gap and not prebuilt else map._decks
	_gap_active = _plant_gap and not prebuilt
	if _gap_active and not _cut_gap(map, graph):
		map.free()
		return false
	_index_grade_ends(map, graph)
	_sample_count = 0
	_portal_trace = []
	_comparing = prebuilt and _path == "both"
	_walk_lanes(map, graph)
	for piece in decks:
		_walk_corridor(map, piece, "deck %d" % int(piece["g"]))
	for piece: Dictionary in map._tunnels:
		_walk_corridor(map, piece, "tunnel %d" % int(piece["g"]))
	for piece: Dictionary in map._fills:
		if not bool(piece["s"]):
			_walk_corridor(map, piece, "fill")
	_walk_probes(map)
	_walk_lid_footways(map)
	_walk_medians(map)
	var path_name := "prebuilt" if prebuilt else "runtime"
	if not _portal_trace.is_empty():
		_portal_drawn[path_name] = _portal_trace
	print("check_walk: %s %d samples in %d ms" % [
			path_name, _sample_count, Time.get_ticks_msec() - start])
	map.free()
	if _comparing and (_path_mismatch or _sample_count != _runtime_samples.size()):
		print("check_walk: runtime and prebuilt sample locations do not match (%d / %d)" % [
				_runtime_samples.size(), _sample_count])
		return false
	return true


func _walk_lanes(map: MapBuilder, graph: LaneGraph) -> void:
	var interior := map.bounds.grow(-EDGE_MARGIN)
	var history := PackedFloat32Array()
	history.resize(GRADE_SAMPLES)
	var compare_paths := _path == "both"
	for e in graph.e_len.size():
		if graph.e_len[e] < 1.0:
			continue
		var level_zero := graph.e_dk[e] < 0 and graph.e_tn[e] < 0
		var name := graph.e_name[e]
		var s0 := graph.e_s0[e]
		var last := floori((graph.e_s1[e] - s0) / STEP)
		for k in graph.e_lanes[e]:
			var off := graph.lane_offset(e, k)
			var hint := graph.e_first[e]
			var prev := NAN
			var prev_raw := NAN
			var held := 0
			for i in last + 1:
				var s := s0 + i * STEP
				hint = graph.seek(e, s, hint)
				var p := graph.point(e, s, off, hint)
				if not interior.has_point(p) or (_boxed and not _box.has_point(p)) or graph.closed_at(e, s):
					prev = NAN
					prev_raw = NAN
					held = 0
					continue
				var lane := graph.height(e, s)
				var surface := graph.surface(e, p)
				var drive := map.drive_height(p.x, p.y, prev if is_finite(prev) else lane)
				var raw := map._drive_level(p.x, p.y, prev_raw if is_finite(prev_raw) else lane)
				var ground := INF
				var drawn := INF
				if level_zero:
					ground = surface
					# A street's plate over a railway cutting (map_builder.gd `_build_surfaces`) is what
					# is drawn there; the ground mesh under it is the cutting's.
					drawn = map._plate_level(p, map._drawn_height(p.x, p.y))
				if compare_paths:
					_compare_paths(p, name, drive, raw, lane, surface, ground, drawn)
				_sample_count += 1
				if not is_finite(lane) or not is_finite(surface) or not is_finite(drive) \
						or not is_finite(raw) or (level_zero and not is_finite(drawn)):
					_add("NAN", p, name, 1.0)
				if level_zero:
					var hole := absf(drawn - ground)
					if is_finite(hole) and hole > HOLE_BIAS and is_nan(map.tunnel_floor_under(p.x, p.y)):
						_add("HOLE", p, name, hole)
				var level := absf(surface - drive)
				if is_finite(level) and level > LEVEL_TOL:
					_add("LEVEL", p, name, level)
				var sag := absf(lane - surface)
				if is_finite(sag) and sag > SAG_TOL:
					_add("SAG", p, name, sag)
				var drop := prev - drive
				_check_hidden(p, name, drop, prev_raw - raw)
				prev_raw = raw
				if not is_finite(drive):
					prev = NAN
					held = 0
					continue
				_check_fall(p, name, drop)
				var slot := i % GRADE_SAMPLES
				if held >= GRADE_SAMPLES:
					var grade := absf(drive - history[slot]) / GRADE_RUN
					if grade > GRADE_MAX and not _near_grade_end(p):
						_add("GRADE", p, name, grade)
				history[slot] = drive
				held += 1
				prev = drive


## The exemption is spatial: a neighbouring level-zero edge can meet the same ramp or portal.
func _index_grade_ends(map: MapBuilder, graph: LaneGraph) -> void:
	_grade_ends.clear()
	for piece: Dictionary in map._decks:
		var pts: PackedVector2Array = piece["pts"]
		_add_grade_end(pts[0])
		_add_grade_end(pts[-1])
	for e in graph.e_po.size():
		if graph.e_po[e] & 1:
			_add_grade_end(graph.point_at(e, 0.0))
		if graph.e_po[e] & 2:
			_add_grade_end(graph.point_at(e, graph.e_len[e]))


func _add_grade_end(p: Vector2) -> void:
	var lo := ((p - Vector2.ONE * GRADE_EXEMPT) / CELL).floor()
	var hi := ((p + Vector2.ONE * GRADE_EXEMPT) / CELL).floor()
	for x in range(int(lo.x), int(hi.x) + 1):
		for z in range(int(lo.y), int(hi.y) + 1):
			var cell := Vector2i(x, z)
			var ends: PackedVector2Array = _grade_ends.get(cell, PackedVector2Array())
			ends.append(p)
			_grade_ends[cell] = ends


func _near_grade_end(p: Vector2) -> bool:
	var cell := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	if _grade_ends.has(cell):
		for end in _grade_ends[cell]:
			if p.distance_squared_to(end) <= GRADE_EXEMPT * GRADE_EXEMPT:
				return true
	return false


func _walk_corridor(map: MapBuilder, piece: Dictionary, name: String) -> void:
	var pts: PackedVector2Array = piece["pts"]
	var hs: PackedFloat32Array = piece["h"]
	var left := float(piece["l"])
	var right := float(piece["r"])
	var step_at := 0.0
	var travelled := 0.0
	for i in pts.size() - 1:
		var ab := pts[i + 1] - pts[i]
		var length := ab.length()
		if length == 0.0:
			continue
		var normal := Vector2(-ab.y, ab.x) / length
		while step_at <= travelled + length:
			var t := (step_at - travelled) / length
			_walk_across(map, name, pts[i].lerp(pts[i + 1], t), normal, lerpf(hs[i], hs[i + 1], t), left, right)
			step_at += CROSS_STEP
		travelled += length


func _walk_across(map: MapBuilder, name: String, centre: Vector2, normal: Vector2,
		height: float, left: float, right: float, step: float = STEP, probe: bool = false) -> void:
	var prev := NAN
	var prev_raw := NAN
	var shoulder := NAN
	var low := NAN
	var low_at := centre
	var compare_paths := _path == "both"
	var read_drawn := name == PORTAL_PROBE
	var last := ceili((left + right) / step)
	for i in last + 1:
		var p := centre + normal * minf(-left + i * step, right)
		if _boxed and not _box.has_point(p):
			prev = NAN
			prev_raw = NAN
			shoulder = NAN
			low = NAN
			if read_drawn:
				_portal_trace.append(null)
			continue
		var drive := map.drive_height(p.x, p.y, prev if is_finite(prev) else height)
		var raw := map._drive_level(p.x, p.y, prev_raw if is_finite(prev_raw) else height)
		var drawn := INF
		if read_drawn:
			drawn = map._drawn_height(p.x, p.y)
			_portal_trace.append(drawn if is_finite(drawn) else str(drawn))
		if compare_paths:
			_compare_paths(p, name, drive, raw, INF, height, INF, drawn)
		_sample_count += 1
		if not is_finite(height) or not is_finite(drive) or not is_finite(raw) or (read_drawn and not is_finite(drawn)):
			_add("NAN", p, name, 1.0)
		var drop := prev - drive
		if probe and is_finite(drop):
			_check_fall(p, name, drop, true)
		_check_hidden(p, name, drop, prev_raw - raw, probe)
		if not is_finite(drive):
			shoulder = NAN
			low = NAN
		elif is_finite(low):
			if shoulder - drive > CROSS_DROP:
				if drive < low:
					low = drive
					low_at = p
			else:
				if i < last and absf(drive - shoulder) <= CROSS_DROP:
					_add("CROSS", low_at, name, shoulder - low, probe)
				low = NAN
		elif is_finite(prev) and drop > CROSS_DROP:
			shoulder = prev
			low = drive
			low_at = p
		prev = drive
		prev_raw = raw


func _probe_in_box(name: String) -> bool:
	for probe: Array in PROBES:
		if probe[0] == name:
			var centre: Vector2 = probe[1]
			return _box.intersects(Rect2(centre - Vector2.ONE * PROBE_REACH, Vector2.ONE * 2.0 * PROBE_REACH))
	return false


func _walk_probes(map: MapBuilder) -> void:
	for probe: Array in PROBES:
		var name: String = probe[0]
		if _boxed and not _probe_in_box(name):
			continue
		if not _probe_findings.has(name):
			_probe_findings[name] = Vector3i.ZERO
		var centre: Vector2 = probe[1]
		var along: Vector2 = (probe[2] as Vector2).normalized()
		var height: float = probe[3]
		for axis in 4:
			var heading := along.rotated(axis * PI / 4.0)
			for direction: Vector2 in [heading, -heading]:
				_walk_across(map, name, centre, direction, height, PROBE_REACH, PROBE_REACH, PROBE_STEP, true)


## TD-31 PR 4: the walkers on the ground footways that cross a portal lid (pedestrians.gd `_carry_lids`),
## at the carried heights' own samples: no step over FALL_DROP the ground there does not take itself
## (a walker in the cut beside the road never jumps onto a lid over it, none drops off a lid's edge),
## and on the W-Z's square some walk on the lid where the car drives (a LEVEL at the probe if none).
func _walk_lid_footways(map: MapBuilder) -> void:
	var people := Pedestrians.new()
	people.setup(map, null, null, map.data)
	var centre: Vector2 = PROBES[PROBES.size() - 1][1]
	var on_square := 0
	for i: int in people._lid_h:
		var h: PackedFloat32Array = people._lid_h[i]
		var prev := NAN
		var prev_ground := NAN
		for k in h.size():
			var s: float = people._len[i] * k / (h.size() - 1)
			var q: Vector2 = people._at(i, s)
			var ground := map.terrain_height(q.x, q.y)
			if not _boxed or _box.has_point(q):
				if _path == "both":
					_compare_paths(q, "walkers", h[k], h[k], INF, INF, INF, INF)
				_sample_count += 1
				if not is_finite(h[k]):
					_add("NAN", q, "walkers", 1.0)
				elif is_finite(prev) and absf(h[k] - prev) > FALL_DROP and absf((h[k] - prev) - (ground - prev_ground)) > 0.01:
					_add("FALL", q, "walkers", absf(h[k] - prev))
				var lid := map.lid_height(q.x, q.y)
				if q.distance_to(centre) < PROBE_REACH and lid > ground + FALL_DROP and absf(h[k] - lid) <= 0.05 \
						and absf(map.drive_height(q.x, q.y, lid) - lid) <= 0.05:
					on_square += 1
			prev = h[k]
			prev_ground = ground
	people.free()
	if on_square == 0 and (not _boxed or _box.encloses(Rect2(centre - Vector2.ONE * PROBE_REACH, Vector2.ONE * 2.0 * PROBE_REACH))):
		_add("LEVEL", centre, PORTAL_PROBE, 99.0)


## Every grass median on the ground, over each of its inner cross-sections and off its sides: one lawn with a
## kerb round it (each strip quad's four sides were kerbs, and the car jolted along Królewska's lawn).
func _walk_medians(map: MapBuilder) -> void:
	var walked := 0
	var sides := 0
	if _medians.is_empty():  # the saved index has them packed: both paths walk the split's own list
		_medians = (JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)) as Dictionary).get("medians", [])
	for m: Dictionary in _medians:
		if m["k"] != "grass" or int(m.get("dk", -1)) >= 0:
			continue
		var s4: Array = m["s"]
		var rows := s4.size() / 4
		for i in range(1, rows - 1):
			var left := Vector2(s4[i * 4], s4[i * 4 + 1])
			var right := Vector2(s4[i * 4 + 2], s4[i * 4 + 3])
			var mid := (left + right) * 0.5
			if left.distance_to(right) < 0.6 or (_boxed and not _box.has_point(mid)):
				continue
			var before := (Vector2(s4[i * 4 - 4], s4[i * 4 - 3]) + Vector2(s4[i * 4 - 2], s4[i * 4 - 1])) * 0.5
			var after := (Vector2(s4[i * 4 + 4], s4[i * 4 + 5]) + Vector2(s4[i * 4 + 6], s4[i * 4 + 7])) * 0.5
			if (i == 1 and mid.distance_to(before) < 0.5) or (i == rows - 2 and mid.distance_to(after) < 0.5):
				continue  # the lawn's own end, a few centimetres on, is a kerb
			var a := mid.move_toward(before, 0.25)
			var b := mid.move_toward(after, 0.25)
			var up := map.raise_at(a.x, a.y)
			var lawn := up > 0.0
			for t in 11:  # a bent strip's corner may cut the line: only lawn all the way is one surface
				var p := a.lerp(b, t / 10.0)
				lawn = lawn and map.raise_at(p.x, p.y) > 0.0
			if lawn:
				walked += 1
				var feel := map.kerb_feel(a, b, map.terrain_height(b.x, b.y) + map.raise_at(b.x, b.y))
				if feel != Vector2(up, 0.0):
					_add("SEAM", mid, "median", maxf(feel.y, absf(feel.x - up)))
			var off := right.move_toward(mid, -0.25)
			if map.raise_at(off.x, off.y) == 0.0:
				var on := right.move_toward(mid, 0.25)
				sides += 1
				if map.kerb_feel(on, off, map.terrain_height(off.x, off.y)).y == 0.0:
					_add("SEAM", right, "median side without its kerb", 1.0)
	print("check_walk: %d median cross-sections walked, %d of their sides crossed" % [walked, sides])


func _compare_paths(p: Vector2, name: String, drive: float, raw: float,
		lane: float, surface: float, ground: float, drawn: float) -> void:
	var sample := Vector4(p.x, p.y, drive, raw)
	var heights := Vector4(lane, surface, ground, drawn)
	if not _comparing:
		_runtime_samples.append(sample)
		_runtime_heights.append(heights)
		return
	if _sample_count >= _runtime_samples.size():
		_path_mismatch = true
		return
	var old := _runtime_samples[_sample_count]
	var old_heights := _runtime_heights[_sample_count]
	if sample == old and heights == old_heights:
		return
	if p.distance_squared_to(Vector2(old.x, old.y)) > 0.000001:
		_path_mismatch = true
		return
	var delta := maxf(_path_delta(old.z, sample.z), _path_delta(old.w, sample.w))
	if heights != old_heights:
		for i in 4:
			delta = maxf(delta, _path_delta(old_heights[i], heights[i]))
	if delta > PATHS_TOL:
		_add("PATHS", p, name, delta)


func _path_delta(a: float, b: float) -> float:
	if a == b or (is_nan(a) and is_nan(b)):
		return 0.0
	return absf(a - b) if is_finite(a) and is_finite(b) else PATHS_NAN


func _check_fall(p: Vector2, name: String, drop: float, probe: bool = false) -> void:
	if drop > FALL_DROP:
		_add("FALL", p, name, drop, probe)


func _check_hidden(p: Vector2, name: String, drop: float, raw_drop: float, probe: bool = false) -> void:
	if raw_drop > FALL_DROP and drop <= FALL_DROP and is_finite(raw_drop) and is_finite(drop):
		_add("HIDDEN", p, name, raw_drop, probe)


func _add(kind: String, p: Vector2, name: String, value: float, probe: bool = false) -> void:
	var key := "PROBE %s %s" % [name, kind] if probe else "%s %d %d" % [kind, floori(p.x / CELL), floori(p.y / CELL)]
	if probe:
		var counts := _probe_findings[name]
		counts[PROBE_KINDS.find(kind)] += 1
		_probe_findings[name] = counts
	if not _findings.has(key):
		_findings[key] = {"n": 1, "worst": value, "at": p, "name": "" if probe else name}
		if _gap_active and _gap_key.is_empty() and not probe and kind in PROBE_KINDS \
				and not _baseline.has(key) and p.distance_to(_gap_at) <= CELL:
			_gap_key = key
		return
	var entry := _findings[key]
	if kind != "GRADE":
		entry["n"] += 1
	if value > float(entry["worst"]):
		entry["worst"] = value
		entry["at"] = p
		entry["name"] = "" if probe else name


## Split a road piece under a lane in the deck group used by the most traffic edges.
func _cut_gap(map: MapBuilder, graph: LaneGraph) -> bool:
	var counts: Dictionary[int, int] = {}
	var group := -1
	var most := 0
	for g in graph.e_dk:
		if g >= 0:
			var count: int = counts.get(g, 0) + 1
			counts[g] = count
	for g in counts:
		if counts[g] > most:
			group = g
			most = counts[g]
	var best := -1
	var length := GAP_WIDTH
	for i in map._decks.size():
		var piece := map._decks[i]
		var cum: PackedFloat32Array = piece["cum"]
		if int(piece["g"]) == group and piece["k"] == "road" and cum[-1] > length \
				and _lanes_cross_gap(map, graph, piece, group):
			best = i
			length = cum[-1]
	if best < 0:
		print("check_walk: no lane-carrying road piece for the planted gap in deck %d" % group)
		return false
	var original := map._decks[best]
	var along := length * GAP_FRACTION
	var left := _slice_deck(original, 0.0, along - GAP_WIDTH * 0.5)
	var right := _slice_deck(original, along + GAP_WIDTH * 0.5, length)
	var lp: PackedVector2Array = left["pts"]
	var rp: PackedVector2Array = right["pts"]
	_gap_at = (lp[-1] + rp[0]) * 0.5
	map._decks[best] = left
	map._decks.append(right)
	map._deck_cells.clear()
	map._deck_any.clear()
	map._deck_feet.clear()
	map._index_decks()
	map._index_cut_decks()
	print("check_walk: planted 2 m gap in deck %d road --at=%.2f,%.2f" % [group, _gap_at.x, _gap_at.y])
	return true


func _lanes_cross_gap(map: MapBuilder, graph: LaneGraph, piece: Dictionary, group: int) -> bool:
	var pts: PackedVector2Array = piece["pts"]
	var cum: PackedFloat32Array = piece["cum"]
	var along := cum[-1] * GAP_FRACTION
	if minf(along, cum[-1] - along) <= GAP_WIDTH * 0.5:
		return false
	var i := 0
	while cum[i + 1] < along:
		i += 1
	var tangent := (pts[i + 1] - pts[i]).normalized()
	var centre := pts[i].lerp(pts[i + 1], inverse_lerp(cum[i], cum[i + 1], along))
	var interior := map.bounds.grow(-EDGE_MARGIN)
	for e in graph.e_dk.size():
		if graph.e_dk[e] != group or graph.e_len[e] < 1.0:
			continue
		var s := graph.project(e, centre)
		if s <= graph.e_s0[e] + STEP or s >= graph.e_s1[e] - STEP or graph.closed_at(e, s):
			continue
		for k in graph.e_lanes[e]:
			var p := graph.point_at(e, s, graph.lane_offset(e, k))
			if absf((p - centre).dot(tangent)) <= GAP_WIDTH * 0.5 and interior.has_point(p) \
					and map._deck_hit(piece, p).z > 0.0:
				return true
	return false


func _slice_deck(piece: Dictionary, from: float, to: float) -> Dictionary:
	var pts: PackedVector2Array = piece["pts"]
	var hs: PackedFloat32Array = piece["h"]
	var cum: PackedFloat32Array = piece["cum"]
	var out_pts := PackedVector2Array()
	var out_h := PackedFloat32Array()
	var out_cum := PackedFloat32Array()
	for i in pts.size() - 1:
		var run := cum[i + 1] - cum[i]
		if run <= 0.0 or cum[i + 1] <= from or cum[i] >= to:
			continue
		var lo := maxf(from, cum[i])
		var hi := minf(to, cum[i + 1])
		if out_pts.is_empty():
			var t := (lo - cum[i]) / run
			out_pts.append(pts[i].lerp(pts[i + 1], t))
			out_h.append(lerpf(hs[i], hs[i + 1], t))
			out_cum.append(lo - from)
		var t := (hi - cum[i]) / run
		out_pts.append(pts[i].lerp(pts[i + 1], t))
		out_h.append(lerpf(hs[i], hs[i + 1], t))
		out_cum.append(hi - from)
	var box := Rect2(out_pts[0], Vector2.ZERO)
	for p in out_pts:
		box = box.expand(p)
	var slice := piece.duplicate()
	slice["pts"] = out_pts
	slice["h"] = out_h
	slice["cum"] = out_cum
	slice["box"] = box.grow(maxf(float(piece["l"]), float(piece["r"])) + 1.0)
	return slice


func _write_baseline() -> bool:
	var keys := {}
	for key in _findings:
		var entry := _findings[key]
		keys[key] = {"n": entry["n"], "worst": entry["worst"]}
	var file := FileAccess.open(_baseline_path(), FileAccess.WRITE)
	if file == null:
		print("check_walk: could not write tools/check_walk_baseline.json (%s)" % error_string(FileAccess.get_open_error()))
		return false
	var saved := {"recorded": Time.get_date_string_from_system(true), "keys": keys,
			"probes": {PORTAL_PROBE: {"drawn": _portal_drawn}}}
	if not file.store_string(JSON.stringify(saved, "  ", true, true) + "\n"):
		print("check_walk: failed to write tools/check_walk_baseline.json")
		return false
	_baseline = keys
	_baseline_drawn = _portal_drawn
	print("check_walk: recorded %d keys in tools/check_walk_baseline.json" % keys.size())
	return true


func _baseline_path() -> String:
	return ProjectSettings.globalize_path("res://").path_join(BASELINE).simplify_path()


## The visible portal lid is a separate mesh from _drawn_height's triangulated ground. Compare
## the drawn ground trace sample by sample, since that read has no portal-roof height to test.
func _check_portal_drawn() -> bool:
	var ok := true
	for path in _portal_drawn:
		var trace := _portal_drawn[path]
		if trace.count(null) == trace.size():
			continue
		var expected: Variant = _baseline_drawn.get(path)
		if not expected is Array or expected.size() != trace.size():
			print("check_walk: W-Z drawn %s trace missing or different length (use --record)" % path)
			ok = false
			continue
		var changed := 0
		var worst := 0.0
		for i in trace.size():
			var got: Variant = trace[i]
			if got == null or got == expected[i]:
				continue
			var delta := absf(float(got) - float(expected[i])) if got is float and expected[i] is float else PATHS_NAN
			worst = maxf(worst, delta)
			if delta > WORSE_TOL:
				changed += 1
		print("check_walk: W-Z drawn %s max change %.4f m (%d samples over 0.02 m)" % [path, worst, changed])
		ok = ok and changed == 0
	return ok


func _report() -> int:
	var new_keys: Array[String] = []
	var worse_keys: Array[String] = []
	var worst_keys: Array[String] = []
	var gone := 0
	for kind: String in KINDS:
		var keys: Array[String] = []
		var prefix := kind + " "
		var now := 0
		var was := 0
		var missing := 0
		var added := 0
		var worse := 0
		var tolerance := GRADE_WORSE_TOL if kind == "GRADE" else WORSE_TOL
		for key: String in _baseline:
			if key.begins_with(prefix):
				was += int(_baseline[key]["n"])
				if not _findings.has(key):
					missing += 1
		for key in _findings:
			if not key.begins_with(prefix):
				continue
			keys.append(key)
			var entry := _findings[key]
			now += int(entry["n"])
			if not _baseline.has(key):
				added += 1
				new_keys.append(key)
			elif float(entry["worst"]) > float(_baseline[key]["worst"]) + tolerance:
				worse += 1
				worse_keys.append(key)
		print("check_walk: %-5s %d findings now / %d baseline (%d keys now, %d new, %d gone, %d worse)" % [
				kind, now, was, keys.size(), added, missing, worse])
		gone += missing
		keys.sort_custom(_worst_first)
		for i in mini(keys.size(), 40 if _verbose else 5):
			worst_keys.append(keys[i])
	new_keys.sort()
	worse_keys.sort()
	for i in mini(new_keys.size(), 20):
		_print_key(new_keys[i], "  new ")
	for i in mini(worse_keys.size(), 20 - mini(new_keys.size(), 20)):
		_print_key(worse_keys[i], "  worse ")
	if gone > 0:
		print("check_walk: %d keys gone (remove them with --record)" % gone)
	for key in worst_keys:
		_print_key(key, "  ")
	_report_probes()
	var drawn_ok := _check_portal_drawn()
	if _plant_gap:
		if not _gap_key.is_empty() and drawn_ok:
			print("check_walk: ordinary walk caught %s" % _gap_key)
			print("check_walk: selftest OK")
			return 0
		print("check_walk: selftest failed (%s)" % (
				"missed the planted gap" if _gap_key.is_empty() else "W-Z drawn trace differs"))
		return 1
	if new_keys.is_empty() and worse_keys.is_empty() and drawn_ok:
		print("check_walk: OK")
		return 0
	print("check_walk: FAIL (%d new keys, %d worse keys%s)" % [
			new_keys.size(), worse_keys.size(), "" if drawn_ok else ", W-Z drawn trace differs"])
	return 1


func _worst_first(a: String, b: String) -> bool:
	var av := float(_findings[a]["worst"])
	var bv := float(_findings[b]["worst"])
	return av > bv if av != bv else a < b


func _print_key(key: String, prefix: String) -> void:
	var entry := _findings[key]
	var p: Vector2 = entry["at"]
	var name: String = entry["name"]
	var label := "" if key.begins_with("PROBE ") else (" (unnamed)" if name.is_empty() else " " + name)
	print("%s%s %.4f (%d) --at=%.3f,%.3f%s" % [
			prefix, key, float(entry["worst"]), int(entry["n"]), p.x, p.y, label])


func _report_probes() -> void:
	for probe: Array in PROBES:
		var name: String = probe[0]
		if not _probe_findings.has(name):
			continue
		var p: Vector2 = probe[1]
		var counts := _probe_findings[name]
		print("check_walk: probe %s --at=%.3f,%.3f FALL %d HIDDEN %d CROSS %d" % [
				name, p.x, p.y, counts.x, counts.y, counts.z])
