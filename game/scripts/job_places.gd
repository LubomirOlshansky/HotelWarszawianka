extends RefCounted
## Discover jobs (F 2026-12-10, docs/design/discover-jobs.md): how well built the way to a job's
## door is, and how far the jobs can send the player before the offer must say so.
##
## - **Well built.** A road counts as well built where it runs within REACH m of a modelled site:
##   the boxes of map_builder.gd `landmark_info` (every landmark, tower and skinned site; the plain
##   street blocks and gardens are not in it), on a CELL m grid made once at load. Each lane-graph
##   edge then knows its well-built metres (`e_built`), sampled every CELL m along it.
## - **Detail.** How many modelled sites stand near a point: a DETAIL_CELL m grid of site centres,
##   summed over the 3 x 3 cells round it, over the 90th percentile of the non-empty cells (0-1).
## - **A trip's share** (`trip_share`): the well-built metres of the shortest way (the same
##   distances `_pick_address` already has, walked back from the door's edge over `node_in`) over
##   its length.
## - **The pick** (`score`, PR 4): SHARE_W the trip's share, NEW_W the share of the trip's squares the
##   player has not visited yet (the save's visited map, wallet.gd `seen`; the weight fades as the
##   player has seen more of the well-built squares, `novelty`), DOOR_W the door's detail and PLACE_W
##   when the door is within PLACE_NEAR m of a notebook place not found yet. jobs.gd takes up to POOL
##   fitting doors and picks among the best TOP at random, so the same stand never sends to the same
##   few doors.
##
## Pure data and arithmetic, no nodes: check_delivery.gd builds it from the sites the way the game
## does and runs the orders. Cost: the build once at load (a few ms); a pick walks POOL short paths.

const LaneGraph := preload("res://scripts/lane_graph.gd")

enum Leg { PICKUP, DELIVERY, RIDE }

## All offer distances are road metres, except a pickup the player can fly straight to.
const PICKUP_MIN := 100.0
const PICKUP_NEAR := 400.0
const PICKUP_MAX := 600.0
const STAND_MARGIN := 200.0
const DELIVERY_MIN := 350.0
const DELIVERY_MAX := 1000.0
const DELIVERY_FALLBACK_MAX := 2200.0
const RIDE_MIN := 600.0
const RIDE_MAX := 1500.0
const SPECIAL_RIDE_MAX := 6000.0
const FAR := ["DALEKO", "Far"]
const LONG_RIDE := ["DŁUGI KURS", "Long ride"]


## Forward road distances within the drop-off band. Drop-offs have to be reached by lane, so
## junctions beyond this budget can stay at INF. Reuse the lane graph's heap and directed edges.
static func roads_within(graph: LaneGraph, source: int, limit: float) -> PackedFloat32Array:
	var dist := PackedFloat32Array()
	dist.resize(graph.node_pos.size())
	dist.fill(INF)
	dist[source] = 0.0
	var heap_d := PackedFloat32Array([0.0])
	var heap_n := PackedInt32Array([source])
	while not heap_n.is_empty():
		var d := heap_d[0]
		var n := heap_n[0]
		graph._heap_pop(heap_d, heap_n)
		if d > dist[n]:
			continue
		for e in graph.node_out[n]:
			var m := graph.e_b[e]
			var nd := d + graph.e_len[e]
			if nd <= limit and nd < dist[m]:
				dist[m] = nd
				graph._heap_push(heap_d, heap_n, nd, m)
	return dist


## Directed reachability without portals. A common junction can resolve most fallback
## checks without a complete distance search.
static func junction_reach(graph: LaneGraph, source: int, reverse: bool) -> PackedByteArray:
	var reached := PackedByteArray()
	reached.resize(graph.node_pos.size())
	if source < 0:
		return reached
	var links := graph.node_in if reverse else graph.node_out
	var ends := graph.e_a if reverse else graph.e_b
	var pending := PackedInt32Array([source])
	reached[source] = 1
	while not pending.is_empty():
		var n := pending[-1]
		pending.resize(pending.size() - 1)
		for e in links[n]:
			var next := ends[e]
			if reached[next] == 0:
				reached[next] = 1
				pending.append(next)
	return reached


## Pavement probes only need to know if a lane is within 3 m. Use the same grid,
## centreline projection and lane geometry as snap, stopping at the first hit.
static func kerb_has_lane(graph: LaneGraph, p: Vector2) -> bool:
	const REACH := 3.0
	var half_cell := Vector2.ONE * (LaneGraph.CELL * 0.5)
	var low := Vector2i(((p - half_cell) / LaneGraph.CELL).floor())
	var high := Vector2i(((p + half_cell) / LaneGraph.CELL).floor())
	var seen := {}
	for x in range(low.x, high.x + 1):
		for y in range(low.y, high.y + 1):
			var key := LaneGraph.cell_key(Vector2(x + 0.5, y + 0.5) * LaneGraph.CELL)
			if not graph.grid.has(key):
				continue
			for e: int in graph.grid[key]:
				if seen.has(e):
					continue
				seen[e] = true
				var first := graph.e_first[e]
				var lo := graph.e_s0[e]
				var hi := graph.e_s1[e]
				# A mitred lane offset can reach twice its nominal distance from the centre.
				var margin := REACH + 2.0 * maxf(absf(graph.lane_offset(e, 0)), absf(graph.lane_offset(e, graph.e_lanes[e] - 1)))
				var last_clamp := -INF
				for i in range(first, first + graph.e_count[e] - 1):
					var a := graph.pts[i]
					var ab := graph.pts[i + 1] - a
					var l2 := ab.length_squared()
					if l2 < 0.0001:
						continue
					var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
					var along := graph.cum[i] + t * sqrt(l2)
					var s := clampf(along, lo, hi)
					if along != s:
						if s == last_clamp:
							continue
						last_clamp = s
					elif p.distance_squared_to(a + ab * t) > margin * margin:
						continue
					var segment := graph.seek(e, s, i)
					for lane in graph.e_lanes[e]:
						var q := graph.point(e, s, graph.lane_offset(e, lane), segment)
						if q.distance_to(p) < REACH:
							return true
	return false

## The same thresholds mark all offers, including the ones that allow a longer trip.
static func distance_label(road: float, leg: Leg, polish: bool) -> String:
	var lang := 0 if polish else 1
	match leg:
		Leg.PICKUP:
			return FAR[lang] if road > PICKUP_MAX else ""
		Leg.DELIVERY:
			return FAR[lang] if road > DELIVERY_MAX else ""
		Leg.RIDE:
			return LONG_RIDE[lang] if road > RIDE_MAX else ""
	return ""


## Append the warning to a line that already gives the distance, or to a distance chip.
static func mark_distance(line: String, road: float, leg: Leg, polish: bool) -> String:
	var label := distance_label(road, leg, polish)
	return line if label.is_empty() else "%s · %s" % [line, label]


## For a delivery ticket, keep the distance and its warning on one chip.
static func delivery_distance(road: float, polish: bool) -> String:
	var line := "%d m" % (roundi(road / 10.0) * 10) if road < 950.0 else "%.1f km" % (road / 1000.0)
	return mark_distance(line.replace(".", ",") if polish else line, road, Leg.DELIVERY, polish)


const CELL := 10.0
const REACH := 35.0
## A site box bigger than this (m²) is a riverside or park site that claims whole districts: left out.
const MAX_BOX := 250000.0
const DETAIL_CELL := 100.0
const POOL := 12
const TOP := 5
const SHARE_W := 0.35
const NEW_W := 0.45
const DOOR_W := 0.1
const PLACE_W := 0.1
const PLACE_NEAR := 150.0
## A visited-map square counts as well built (for `novelty`) from this detail up.
const GOOD_DETAIL := 0.3
## Discover jobs PR 3: the visited map (wallet.gd `mark_seen`, the save's [seen]): a SEEN_CELL m square
## per bit over a fixed frame that holds the whole map (bounds -3136..2182 x -2775..1736 in 2026-12),
## so a re-bake never moves a square. A bigger map later needs a new frame and a fresh map.
const SEEN_X0 := -3200.0
const SEEN_Z0 := -2800.0
const SEEN_CELL := 100.0
const SEEN_NX := 64
const SEEN_NZ := 48
const SEEN_BITS := SEEN_NX * SEEN_NZ  # wallet.gd SEEN_MAX keeps the same number

var _x0 := 0.0
var _z0 := 0.0
var _nx := 0
var _nz := 0
var _near := PackedByteArray()
var _dnx := 0
var _dnz := 0
var _detail := PackedFloat32Array()
var _detail_top := 1.0
## Per lane-graph edge: its well-built metres, and the visited map's squares it passes (PR 4).
var e_built := PackedFloat32Array()
var e_cells: Array[PackedInt32Array] = []
## The visited map's squares that are well built (detail >= GOOD_DETAIL).
var good_cells := PackedInt32Array()
var ready := false


## Builds the grids from `sites` ([{box: Rect2, ...}], map_builder.gd `landmark_info`) over the lane
## graph's extent, and the edges' well-built metres of `graph`.
func build(sites: Array, graph) -> void:
	# Review fix (Codex, 2026-12-10): no graph or an empty one leaves the score off (first fit).
	ready = false
	if graph == null or graph.node_pos.is_empty() or graph.e_len.is_empty():
		return
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p: Vector2 in graph.node_pos:
		lo = lo.min(p)
		hi = hi.max(p)
	var bounds := [lo.x - REACH, lo.y - REACH, hi.x + REACH, hi.y + REACH]
	_x0 = float(bounds[0])
	_z0 = float(bounds[1])
	_nx = ceili((float(bounds[2]) - _x0) / CELL) + 1
	_nz = ceili((float(bounds[3]) - _z0) / CELL) + 1
	_near.resize(_nx * _nz)
	_near.fill(0)
	_dnx = ceili((float(bounds[2]) - _x0) / DETAIL_CELL) + 1
	_dnz = ceili((float(bounds[3]) - _z0) / DETAIL_CELL) + 1
	var counts := PackedFloat32Array()
	counts.resize(_dnx * _dnz)
	counts.fill(0.0)
	var used := 0
	for s: Dictionary in sites:
		if not s.has("box"):
			continue
		var box: Rect2 = s["box"]
		if box.get_area() > MAX_BOX:
			continue
		used += 1
		var g := box.grow(REACH)
		var i0 := clampi(floori((g.position.x - _x0) / CELL), 0, _nx - 1)
		var i1 := clampi(floori((g.end.x - _x0) / CELL), 0, _nx - 1)
		var j0 := clampi(floori((g.position.y - _z0) / CELL), 0, _nz - 1)
		var j1 := clampi(floori((g.end.y - _z0) / CELL), 0, _nz - 1)
		for j in range(j0, j1 + 1):
			_fill_row(j, i0, i1)
		var c := box.get_center()
		var di := floori((c.x - _x0) / DETAIL_CELL)
		var dj := floori((c.y - _z0) / DETAIL_CELL)
		if di >= 0 and dj >= 0 and di < _dnx and dj < _dnz:
			counts[dj * _dnx + di] += 1.0
	# The detail: each cell's 3 x 3 sum, then the 90th percentile of the non-empty ones as 1.
	_detail.resize(_dnx * _dnz)
	var filled: Array[float] = []
	for j in _dnz:
		for i in _dnx:
			var sum := 0.0
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a := i + di
					var b := j + dj
					if a >= 0 and b >= 0 and a < _dnx and b < _dnz:
						sum += counts[b * _dnx + a]
			_detail[j * _dnx + i] = sum
			if sum > 0.0:
				filled.append(sum)
	filled.sort()
	_detail_top = maxf(filled[int(filled.size() * 0.9)] if not filled.is_empty() else 1.0, 1.0)
	# Each edge's well-built metres.
	var n: int = graph.e_len.size()
	e_built.resize(n)
	e_cells.resize(n)
	for e in n:
		var length: float = graph.e_len[e]
		var steps := maxi(1, ceili(length / CELL))
		var hit := 0
		var cells := PackedInt32Array()
		for k in steps:
			var p: Vector2 = graph.point_at(e, length * (k + 0.5) / steps)
			if near(p):
				hit += 1
			var c := seen_cell(p)
			if c >= 0 and (cells.is_empty() or cells[cells.size() - 1] != c) and not cells.has(c):
				cells.append(c)
		e_built[e] = length * float(hit) / float(steps)
		e_cells[e] = cells
	good_cells.clear()
	for c in SEEN_BITS:
		var centre := Vector2(SEEN_X0 + (c % SEEN_NX + 0.5) * SEEN_CELL, SEEN_Z0 + (c / SEEN_NX + 0.5) * SEEN_CELL)
		if detail(centre) >= GOOD_DETAIL:
			good_cells.append(c)
	ready = used > 0


func _fill_row(j: int, i0: int, i1: int) -> void:
	for i in range(i0, i1 + 1):
		_near[j * _nx + i] = 1


## True when `p` is within REACH m of a modelled site.
func near(p: Vector2) -> bool:
	var i := floori((p.x - _x0) / CELL)
	var j := floori((p.y - _z0) / CELL)
	return i >= 0 and j >= 0 and i < _nx and j < _nz and _near[j * _nx + i] == 1


## How built up the city is round `p`, 0-1.
func detail(p: Vector2) -> float:
	var i := floori((p.x - _x0) / DETAIL_CELL)
	var j := floori((p.y - _z0) / DETAIL_CELL)
	if i < 0 or j < 0 or i >= _dnx or j >= _dnz:
		return 0.0
	return minf(_detail[j * _dnx + i] / _detail_top, 1.0)


## The well-built share (0-1) of the shortest way from lane point (e1, s1) to node `last` then
## `tail` m on along edge `e2` (or nothing more when e2 < 0), given `dist` = graph.distances_from(
## graph.e_b[e1], false). The way is walked back from `last` over the edges whose distances add up.
## `to` (not INF): the way ends with a straight leg from `last` to it (a door the lanes don't reach).
## With `cells`, the visited map's squares the way passes are put in it as keys (PR 4).
## -1 when the walk back can't reach the start (no score: the caller counts it as unbuilt).
## Review fix (Codex, 2026-12-10): the first and last edges count only the metres driven on them.
func trip_share(graph, dist: PackedFloat32Array, e1: int, s1: float, last: int, e2 := -1, tail := 0.0, cells := {},
		to := Vector2.INF) -> float:
	if not ready:
		return 0.0
	var total: float = maxf(graph.e_len[e1] - s1, 0.0)
	var built := _part(graph, e1, s1, graph.e_len[e1], cells)
	if e2 >= 0:
		total += tail
		built += _part(graph, e2, 0.0, tail, cells)
	if to != Vector2.INF:
		var from: Vector2 = graph.node_pos[last]
		var leg := from.distance_to(to)
		var steps := maxi(1, ceili(leg / CELL))
		var hit := 0
		for k in steps:
			var p := from.lerp(to, (k + 0.5) / steps)
			if near(p):
				hit += 1
			var c := seen_cell(p)
			if c >= 0:
				cells[c] = true
		total += leg
		built += leg * float(hit) / float(steps)
	var n := last
	var source: int = graph.e_b[e1]
	var guard := 0
	while n != source and guard < 4000:
		guard += 1
		var found := -1
		for f in graph.node_in[n]:
			var a: int = graph.e_a[f]
			if dist[a] < INF and absf(dist[a] + graph.e_len[f] - dist[n]) < 0.05:
				found = f
				break
		if found < 0:
			return -1.0
		total += graph.e_len[found]
		built += e_built[found]
		for c in e_cells[found]:
			cells[c] = true
		n = graph.e_a[found]
	if n != source:
		return -1.0
	return built / total if total > 0.0 else 0.0


## The well-built share (0-1) of a way along one edge `e` from `s0` to `s1` m (the door on the
## start's own lane), its squares put in `cells`.
func edge_share(graph, e: int, s0: float, s1: float, cells := {}) -> float:
	if not ready or s1 <= s0:
		return 0.0
	return _part(graph, e, s0, s1, cells) / (s1 - s0)


## Edge `e`'s well-built metres from `s0` to `s1` m, sampled every CELL m; its squares into `cells`.
func _part(graph, e: int, s0: float, s1: float, cells: Dictionary) -> float:
	var length := s1 - s0
	if length <= 0.0:
		return 0.0
	var steps := maxi(1, ceili(length / CELL))
	var hit := 0
	for k in steps:
		var p: Vector2 = graph.point_at(e, s0 + length * (k + 0.5) / steps)
		if near(p):
			hit += 1
		var c := seen_cell(p)
		if c >= 0:
			cells[c] = true
	return length * float(hit) / float(steps)


## A door's score: the trip's well-built share, the share of its squares not visited (weighted by
## `novelty_w`, 0-1), the door's detail and whether a notebook place not found yet is near the door.
static func score(share: float, door_detail: float, new_share := 0.0, novelty_w := 0.0, near_place := false) -> float:
	return SHARE_W * share + NEW_W * novelty_w * new_share + DOOR_W * door_detail + (PLACE_W if near_place else 0.0)


## How much the new squares still count (1: none of the well-built squares seen; 0: all), by
## `seen` (Callable(cell) -> bool, wallet.gd `seen`).
func novelty(seen: Callable) -> float:
	if good_cells.is_empty() or not seen.is_valid():
		return 0.0
	var n := 0
	for c in good_cells:
		if seen.call(c):
			n += 1
	return 1.0 - float(n) / float(good_cells.size())


## The visited map's square holding `p` (-1 outside the frame).
static func seen_cell(p: Vector2) -> int:
	var i := floori((p.x - SEEN_X0) / SEEN_CELL)
	var j := floori((p.y - SEEN_Z0) / SEEN_CELL)
	if i < 0 or j < 0 or i >= SEEN_NX or j >= SEEN_NZ:
		return -1
	return j * SEEN_NX + i
