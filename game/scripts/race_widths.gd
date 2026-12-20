extends RefCounted
## Offline road-width queries. Edge offsets use LaneGraph.point_at's frame, in signed metres
## from the edge centreline, increasing to the right. A connector uses the centreline of its
## from-lane to LaneGraph.next_lane Bezier, approximated by the bake's equal-t chords. The
## chord count is ceil(control polygon length / 0.5 m), with a minimum of two. Station is
## distance along those chords. No racer loads or uses this data yet.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const PATH := "res://map/race_widths.bin"
const SOURCE := "res://map/centrum.json"
const EMPTY := Vector2(INF, -INF)
const CLEARANCE := 0.25
const MAGIC := 0x31445752 # RWD1, little endian
const HEADER := 84
const EDGE_SIZE := 8
const CONNECTOR_SIZE := 14
const RUN_SIZE := 8
const FALLBACK := 0x80
const MAX_BYTES := 16 * 1024 * 1024

## Opt in to the derived intervals. With the switch off, queries are lane-band constrained.
var wide_lines := false
var _graph: LaneGraph
var _data := PackedByteArray()
var _connectors := 0
var _runs := 0
var _connector_base := 0
var _run_base := 0
var _set_base := 0


func _init(graph: LaneGraph) -> void:
	_graph = graph


## Returns false quietly for absent, obsolete or incompatible data. The streamed map
## supplies its source digest from the prebuilt index. The monolithic map uses centrum.json.
func load(path: String = PATH) -> bool:
	_data = PackedByteArray()
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < HEADER or file.get_length() > MAX_BYTES:
		return false
	var data := file.get_buffer(file.get_length())
	if data.size() < HEADER or data.decode_u32(0) != MAGIC:
		return false
	var digest := _graph.source_fingerprint
	if digest.is_empty() and FileAccess.file_exists(SOURCE):
		digest = FileAccess.get_sha256(SOURCE)
	if digest.is_empty() or data.slice(4, 36).hex_encode() != digest:
		return false
	var edges := data.decode_u32(68)
	if edges != _graph.e_a.size() or edges == 0:
		return false
	_connectors = data.decode_u32(72)
	_runs = data.decode_u32(76)
	_connector_base = HEADER + EDGE_SIZE * edges
	_run_base = _connector_base + CONNECTOR_SIZE * _connectors
	_set_base = _run_base + RUN_SIZE * _runs
	if _runs < edges + _connectors or _set_base >= data.size() 			or _set_base + data.decode_u32(80) != data.size():
		return false
	if data.decode_u32(HEADER) != 0:
		return false
	var previous := -1
	for e in edges:
		var at := HEADER + EDGE_SIZE * e
		var first := data.decode_u32(at)
		if first <= previous or first >= _runs or data.decode_s16(at + 4) != _graph.e_dk[e] 				or data.decode_s16(at + 6) != _graph.e_tn[e]:
			return false
		previous = first
	for k in _connectors:
		var at := _connector_base + CONNECTOR_SIZE * k
		var first := data.decode_u32(at + 8)
		if first <= previous or first >= _runs:
			return false
		previous = first
	_data = data
	return true


func bytes_used() -> int:
	return _data.size()


## (deck group, tunnel ID). -1 means absent. Graph height remains authoritative on that
## level, including grades and portal ramps.
func level(edge: int) -> Vector2i:
	return Vector2i(_graph.e_dk[edge], _graph.e_tn[edge])


## Minimum and maximum centreline surface height in a station span, in world metres.
## LaneGraph interpolates linearly between its height knots.
func height_range(edge: int, stations: Vector2) -> Vector2:
	var start := clampf(stations.x, 0.0, _graph.e_len[edge])
	var end := clampf(stations.y, start, _graph.e_len[edge])
	var a := _graph.height(edge, start)
	var b := _graph.height(edge, end)
	var out := Vector2(minf(a, b), maxf(a, b))
	for i in range(floori(start / LaneGraph.HEIGHT_STEP) + 1, ceili(end / LaneGraph.HEIGHT_STEP)):
		var h := _graph.height(edge, i * LaneGraph.HEIGHT_STEP)
		out = Vector2(minf(out.x, h), maxf(out.y, h))
	return out


## Component containing the chosen lane centre, or EMPTY. The lane argument also
## selects the fallback lane. Use sections() to inspect disconnected components.
func section(edge: int, s: float, lane: int = 0) -> Vector2:
	if not _valid_lane(edge, lane) or not is_finite(s):
		return EMPTY
	var centre := _graph.lane_offset(edge, lane)
	for band in sections(edge, s, lane):
		if band.x <= centre and centre <= band.y:
			return band
	return EMPTY


func sections(edge: int, s: float, lane: int = 0) -> PackedVector2Array:
	if not _valid_lane(edge, lane) or not is_finite(s):
		return PackedVector2Array()
	var fallback := _lane_band(edge, lane)
	if not wide_lines or _data.is_empty():
		return PackedVector2Array([fallback])
	var runs := _edge_runs(edge)
	var mm := clampf(s * 1000.0, 0.0, _end_mm(runs.y - 1))
	return _bands(_seek(runs, mm), fallback)


## Lane centres in the component reached from the chosen lane, including that lane
## when its centre fits. A mask never joins components across a cut.
func lane_mask(edge: int, s: float, lane: int = 0) -> int:
	var band := section(edge, s, lane)
	if band == EMPTY:
		return 0
	var mask := 0
	for k in _graph.e_lanes[edge]:
		var off := _graph.lane_offset(edge, k)
		if band.x <= off and off <= band.y:
			mask |= 1 << k
	return mask


## Test a conservative swept footprint on one edge. The caller supplies the minima and
## maxima of all four corners throughout the sweep, in station and signed offset metres.
## Add 25 cm of clearance at both sides, and require one contiguous interval in every
## touched slab. Passing a path's endpoints alone would omit the nose and the tail.
func contains_sweep(edge: int, stations: Vector2, lateral: Vector2, lane: int = 0) -> bool:
	if not _valid_lane(edge, lane) or not _valid_sweep(stations, lateral) or stations.y > _graph.e_len[edge]:
		return false
	var fallback := _lane_band(edge, lane)
	if not wide_lines or _data.is_empty():
		return _encloses(fallback, lateral)
	return _contains(_edge_runs(edge), stations, lateral, fallback)


## The mapped junction corridor belongs to a single legal lane link. Mixed-level
## links return EMPTY and cannot provide a swept-width proof.
func connector_section(edge: int, lane: int, exit: int, s: float) -> Vector2:
	if not _valid_connector(edge, lane, exit) or not is_finite(s) or s < 0.0:
		return EMPTY
	var fallback := _connector_band(edge, exit)
	if not wide_lines or _data.is_empty():
		return fallback if s <= _connector_length(edge, lane, exit) else EMPTY
	var runs := _connector_runs(edge, lane, exit)
	if runs.x == runs.y or s * 1000.0 > _end_mm(runs.y - 1) + 1.0:
		return EMPTY
	for band in _bands(_seek(runs, s * 1000.0), fallback):
		if band.x <= 0.0 and band.y >= 0.0:
			return band
	return EMPTY


func contains_connector_sweep(edge: int, lane: int, exit: int, stations: Vector2, lateral: Vector2) -> bool:
	if not _valid_connector(edge, lane, exit) or not _valid_sweep(stations, lateral):
		return false
	var fallback := _connector_band(edge, exit)
	if not wide_lines or _data.is_empty():
		return stations.y <= _connector_length(edge, lane, exit) and _encloses(fallback, lateral)
	var runs := _connector_runs(edge, lane, exit)
	return runs.x < runs.y and stations.y * 1000.0 <= _end_mm(runs.y - 1) + 1.0 			and _contains(runs, stations, lateral, fallback)


func _valid_lane(edge: int, lane: int) -> bool:
	return edge >= 0 and edge < _graph.e_a.size() and _graph.e_cf[edge] == 0 			and lane >= 0 and lane < _graph.e_lanes[edge]


func _valid_connector(edge: int, lane: int, exit: int) -> bool:
	return _valid_lane(edge, lane) and _valid_lane(exit, 0) and _graph.e_b[edge] == _graph.e_a[exit] 			and level(edge) == level(exit) and _graph.lane_allows(edge, lane, exit)


func _lane_band(edge: int, lane: int) -> Vector2:
	var centre := _graph.lane_offset(edge, lane)
	var half := _graph.e_lw[edge] * 0.5
	return Vector2(centre - half, centre + half)


func _connector_band(edge: int, exit: int) -> Vector2:
	var half := minf(_graph.e_lw[edge], _graph.e_lw[exit]) * 0.5
	return Vector2(-half, half)


func _connector_length(edge: int, lane: int, exit: int) -> float:
	var curve := _graph.connector(edge, lane, exit, _graph.next_lane(edge, lane, exit))
	var polygon_length := curve[0].distance_to(curve[1]) + curve[1].distance_to(curve[2]) + curve[2].distance_to(curve[3])
	var count := maxi(2, ceili(polygon_length / 0.5))
	var previous := curve[0]
	var length := 0.0
	for i in range(1, count + 1):
		var p := LaneGraph.bezier(curve, float(i) / count)
		length += p.distance_to(previous)
		previous = p
	return length


func _edge_runs(edge: int) -> Vector2i:
	var at := HEADER + EDGE_SIZE * edge
	var end := _data.decode_u32(at + EDGE_SIZE) if at + EDGE_SIZE < _connector_base else _runs
	if at + EDGE_SIZE == _connector_base and _connectors > 0:
		end = _data.decode_u32(_connector_base + 8)
	return Vector2i(_data.decode_u32(at), end)


func _connector_runs(edge: int, lane: int, exit: int) -> Vector2i:
	var low := 0
	var high := _connectors
	while low < high:
		var mid := (low + high) >> 1
		var at := _connector_base + mid * CONNECTOR_SIZE
		var e := _data.decode_u32(at)
		var f := _data.decode_u32(at + 4)
		var k := _data.decode_u16(at + 12)
		if e == edge and f == exit and k == lane:
			var end := _data.decode_u32(at + CONNECTOR_SIZE + 8) if mid + 1 < _connectors else _runs
			return Vector2i(_data.decode_u32(at + 8), end)
		if e < edge or (e == edge and (f < exit or (f == exit and k < lane))):
			low = mid + 1
		else:
			high = mid
	return Vector2i.ZERO


func _end_mm(run: int) -> int:
	return _data.decode_u32(_run_base + run * RUN_SIZE)


func _seek(runs: Vector2i, mm: float) -> int:
	var low := runs.x
	var high := runs.y - 1
	while low < high:
		var mid := (low + high) >> 1
		if _end_mm(mid) < mm:
			low = mid + 1
		else:
			high = mid
	return low


func _bands(run: int, fallback: Vector2) -> PackedVector2Array:
	var at := _set_base + _data.decode_u32(_run_base + run * RUN_SIZE + 4)
	var out := PackedVector2Array()
	if at >= _data.size():
		return out
	var count := _data[at] & 0x7f
	if at + 1 + count * 4 > _data.size():
		return out
	var single_lane := (_data[at] & FALLBACK) != 0
	for i in count:
		var pair := at + 1 + i * 4
		var lo := _data.decode_s16(pair) / 100.0
		var hi := _data.decode_s16(pair + 2) / 100.0
		if single_lane:
			lo = maxf(lo, fallback.x)
			hi = minf(hi, fallback.y)
		if lo < hi:
			out.append(Vector2(lo, hi))
	return out


func _contains(runs: Vector2i, stations: Vector2, lateral: Vector2, fallback: Vector2) -> bool:
	var first := _seek(runs, stations.x * 1000.0)
	var last := _seek(runs, stations.y * 1000.0)
	for run in range(first, last + 1):
		var fits := false
		for band in _bands(run, fallback):
			if _encloses(band, lateral):
				fits = true
				break
		if not fits:
			return false
	return true


static func _valid_sweep(stations: Vector2, lateral: Vector2) -> bool:
	return stations.is_finite() and lateral.is_finite() and stations.x >= 0.0 			and stations.x <= stations.y and lateral.x <= lateral.y


static func _encloses(band: Vector2, lateral: Vector2) -> bool:
	return band.x <= lateral.x - CLEARANCE and band.y >= lateral.y + CLEARANCE
