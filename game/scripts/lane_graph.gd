extends RefCounted
## The road network the AI traffic and the rivals drive on, from the "graph"
## section of centrum.json (baked by tools/bake_osm.py): directed edges with their
## lanes, the curves that join lanes across a junction, the traffic-light
## controllers, a spatial grid for spawning and snapping, and shortest-path
## distances for the street races.
##
## Positions along an edge are metres along its centreline (s). A lane is the
## centreline shifted right by the lane's offset; Poland drives on the right.

## Vertical separation beyond which road users are on different levels.
const ROAD_LEVEL_GAP := 3.0
const CELL := 64.0
## Heights along an edge are sampled this far apart (the terrain grid is 10 m).
const HEIGHT_STEP := 8.0
## Loop 3a (R4): tunnel edges are in the data with their heights. Loop 3b builds the tunnels
## (portals, walls, the floor the car drives: map_builder.gd `tunnel_floor`), so they are in
## the adjacency and the spatial grid: traffic routes, spawns and snaps through them (and is
## hidden deeper inside than TUNNEL_HIDE, traffic.gd). False keeps them out (loop 3a).
const TUNNELS_DRIVEN := true
## Loop 3b: how far into a tunnel (from a portal) traffic stays drawn.
const TUNNEL_HIDE := 15.0
## Light states.
const GREEN := 0
const AMBER := 1
const RED := 2
const RED_AMBER := 3
## Two-group cycle: green, amber, all red; then the other axis. Polish lights show
## red and amber together for a second before green.
const GREEN_TIME := 18.0
const AMBER_TIME := 3.0
const CLEAR_TIME := 2.0
const CYCLE := 2.0 * (GREEN_TIME + AMBER_TIME + CLEAR_TIME)
## Mid-block pedestrian lights: long green for the cars, a short red.
const PED_GREEN := 26.0
const PED_CYCLE := 40.0
## Eligibility classes. Cars, taxis and vans use ORDINARY.
enum VehicleClass { ORDINARY, BUS, POLICE, EMERGENCY }
## Stored in one byte per exclusion. NONE is the query sentinel.
enum Restriction { NONE, ZEBRA, CYCLE_CROSSING, JUNCTION_APPROACH, SOLID_BOUNDARY, STOP_LINE }
const CROSSING_PAD := 5.0
const JUNCTION_PAD := 5.0
const STOP_PAD := 0.5
const SOLID_TOL := 0.15
const APPROACH_SIGNAL_REACH := 30.0
const APPROACH_PAINT_JOIN := 4.0
const ROAD_RULE_CELL := 128.0
const ROAD_RULE_THREAD_MIN_PATHS := 1024
const MARK_RESTRICTION := {"solid": Restriction.SOLID_BOUNDARY, "bus": Restriction.SOLID_BOUNDARY,
	"centre": Restriction.SOLID_BOUNDARY, "stop": Restriction.STOP_LINE}
## A necessary width per direction for an opposing pass, pending verification of the full sweep.
const OPPOSING_MIN_WIDTH := 2.5
const NO_OPPOSING_INTERVAL := Vector2(-1.0, -1.0)

var node_pos := PackedVector2Array()
var node_scc := PackedByteArray()
## PT-63: 1 for a node whose every edge is an access lane (e_access): nearest_node passes it by, so
## a racer's, policeman's or bus's goal near the stadium gate or the port stays on the town's roads.
var node_access := PackedByteArray()
var node_out: Array[PackedInt32Array] = []
var node_in: Array[PackedInt32Array] = []

var e_a := PackedInt32Array()
var e_b := PackedInt32Array()
var e_first := PackedInt32Array()
var e_count := PackedInt32Array()
var e_len := PackedFloat32Array()
var e_s0 := PackedFloat32Array()
var e_s1 := PackedFloat32Array()
var e_lanes := PackedInt32Array()
var e_off0 := PackedFloat32Array()
var e_lw := PackedFloat32Array()
var e_speed := PackedFloat32Array()
## 0 primary/secondary, 1 tertiary and links, 2 residential, 3 living street.
var e_class := PackedInt32Array()
## 1 a primary road (the through roads: Wisłostrada, Trasa Łazienkowska), 2 a slip road, 0 any
## other (lorries.gd: where long-haul lorries drive).
var e_through := PackedByteArray()
## PT-63: 1 on a service way baked into the graph (bake_osm GRAPH_SERVICE: the stadium gate,
## the port spit, Zaruskiego). The route, the arrow and the player use them; town traffic doesn't.
var e_access := PackedByteArray()
var e_bridge := PackedByteArray()
## Loop 3a (R8): the deck group (tools/bake_roads.py) or the tunnel each edge lies on, -1 for
## the ground; its lanes take their heights from that piece only (never "the highest deck
## over the point", which is wrong where structures stack).
var e_dk := PackedInt32Array()
var e_tn := PackedInt32Array()
## Loop 3b: which ends of a tunnel edge are portals (1 its start, 2 its end; bake `po`).
var e_po := PackedByteArray()
## Streets closed to cars since the map was drawn (tools/car_free.py `cf`: Złota's linear park):
## kept so edge indices stay put, but out of the adjacency and the spawn grid.
var e_cf := PackedByteArray()
var e_name := PackedStringArray()
## The same road the other way (for U-turns at dead ends), or -1.
var e_reverse := PackedInt32Array()
## First lane id of each edge; lane ids index per-lane lists in the traffic.
var e_lane0 := PackedInt32Array()
var lane_count := 0
## Stop lines: per edge, flat [s, controller, group, ...] sorted by s.
var e_stops: Array[PackedFloat32Array] = []
## RT-2 (TD-23): the bake's lane links (tools/lane_links.py `lk`): Vector2i(e, f) -> the landing
## lane on f for each lane of e, only where they differ from next_lane's old rule.
var _links := {}
## RT-2: each lane's turn code from the way's turn:lanes (the painted arrows; `tl`): edge ->
## PackedStringArray, one "L"/"T"/"R"/"TR"/... per lane, "" for a lane that may take anything.
var _turn_codes := {}

## Directed edge -> dedicated bus lanes, one bit per lane from the left.
var bus_mask := PackedInt32Array()
## Pairs of inclusive metres along the edge, sorted by start within each edge's run.
## Each edge gets an offset and count into the parallel arrays on its first manoeuvre query.
var move_exclusions := PackedFloat32Array()
## -1 until this edge's intervals and merge links are cached, including empty results.
var _move_first := PackedInt32Array()
var _approach_kind := PackedByteArray()
var _approach_paint: Dictionary[Vector2i, float] = {}
var _move_count := PackedInt32Array()
var _move_type := PackedByteArray()
## 0 spans all lanes. b > 0 applies between lanes b - 1 and b.
var _move_boundary := PackedByteArray()
## (edge, next edge) -> landing lanes for the lanes that end, -1 for the other lanes.
var merge_links: Dictionary[Vector2i, PackedInt32Array] = {}
## Edge -> verified opposing pass span. Empty until a corridor has been verified for the full move.
var opp_pass: Dictionary[int, Vector2] = {}
## Read-only feature geometry and packed bucket IDs, published after setup joins the worker.
class RoadRuleIndex:
	## Cell, deck and tunnel -> packed IDs of the features touching that cell.
	var cells: Dictionary[Vector3i, PackedInt32Array] = {}
	var geometry: Array = []
	var kinds := PackedByteArray()
	var widths := PackedFloat64Array()


var _road_index: RoadRuleIndex
var _road_reach := 0.0

var pts := PackedVector2Array()
var cum := PackedFloat32Array()
## Right-hand normal at each point, mitred so an offset lane keeps its width round bends.
var nrm := PackedVector2Array()

var ctrl_pos := PackedVector2Array()
var ctrl_groups := PackedInt32Array()
var ctrl_axis := PackedFloat32Array()
var ctrl_offset := PackedFloat32Array()
## Signal poles drawn by the city: controller and group per pole (-1 = unlit).
var poles := PackedInt32Array()
## Off-map links (the bake's "portals"): a road leaving the map joins a road coming
## back in nearby on the same side. Route planning uses them; nobody drives them, but a
## rival that leaves the map comes back in through one.
var portal_from := PackedInt32Array()
var portal_to := PackedInt32Array()
var portal_cost := PackedFloat32Array()
## Per edge: indices of the links from its far end (exits only).
var e_portals: Array[PackedInt32Array] = []
## The edge roadworks (edge_roadworks.gd, 2026-11-02): a road that leaves the map is closed by a
## barrier line EdgeRoadworks.CLOSE_IN metres inside the outline. Per edge, `e_shut` is where a car
## going out has to stop (s along the edge; INF: the road is open) and `e_open` where a car coming
## in from the edge starts (-INF: everywhere). The traffic stops, spawns and comes back through a
## portal by them, so no car drives through the barriers.
var e_shut := PackedFloat32Array()
## Works on part of a lane (`close_lane`), keyed by edge. Each interval is (lane, first, last) in metres.
var _lane_closures: Dictionary[int, Array] = {}
var e_open := PackedFloat32Array()
## Per edge: 1 for a street the town's cars can only vanish from: inside the map, one way, into a
## street closed to them (Ossolińskich into Krakowskie Przedmieście), or leading only into such
## streets. No town car starts on one or turns into it (traffic.gd); else it is wiped away in the
## middle of the crossing, in full view (F 2026-12-23, the helicopter reel).
var e_stub := PackedByteArray()
## Some streets were shut or opened again (`close_streets`, `open_streets`): road distances kept from
## before are another town's, and every keeper of a cache of them clears it (check_closed_race C6).
signal streets_changed
## Passing works keep this far from a junction, so the cars that turn in have room to merge, and this far
## behind a crossing, where nobody changes lanes. The lanes they may take are about a lane wide.
const WORKS_CLEAR := 30.0
const WORKS_RUNWAY := 25.0
## No car may stand in the lane this near (its middle) before works that appear: a bus needs it to steer out.
const WORKS_ROOM := 20.0
const WORKS_LANE := Vector2(2.9, 4.6)
## The streets a closed course (closed_course.gd) has shut for now, edge -> its own `e_shut` from
## before. `close_streets` sets `e_shut` to 0 on them, so every reader of the edge roadworks
## already keeps off (the racers' plans, the spawns); the town's cars never turn into one and
## every search of the road distances leaves them out. Empty: the whole town is open.
var closed: Dictionary[int, float] = {}
## Per node: flat [other node, cost, ...] links in and out, for the shortest paths.
var _portal_in: Array[PackedInt32Array] = []
var _portal_out: Array[PackedFloat32Array] = []

## Cell key -> edges passing through it.
var grid := {}
## Seconds on the shared traffic-light clock.
var clock := 0.0

var _map: Node3D
## Metres along the lane short of the barrier line where a car's nose stops (and past it where one
## starts).
const SHUT_PAD := 3.0
## ... and at least this far further in from the map's outline than the line (m).
const SHUT_CLEAR := 2.5
## Metres past each end of a barrier line that still cut a lane crossing there.
const END_SLACK := 3.0
const EdgeRoadworks := preload("res://scripts/edge_roadworks.gd")
var _heights: Array[PackedFloat32Array] = []
var _banks: Array[PackedFloat32Array] = []


## The optional city index adds road-rule tables. Graph-only tools can build the original topology.
func _init(graph: Dictionary, map: Node3D, city: Dictionary = {}) -> void:
	# Bucketing only reads the city inputs, so it can run alongside the original topology build.
	var rule_job: Thread
	if not city.is_empty():
		var paths: Array = city.get("paths", [])
		if paths.size() > ROAD_RULE_THREAD_MIN_PATHS:
			rule_job = Thread.new()
			if rule_job.start(_index_road_features.bind(city)) != OK:
				rule_job = null
	_map = map
	var flat: Array = graph["nodes"]
	var scc: Array = graph["scc"]
	for i in range(0, flat.size() - 1, 2):
		node_pos.append(Vector2(flat[i], flat[i + 1]))
		node_scc.append(int(scc[i / 2]))
		node_out.append(PackedInt32Array())
		node_in.append(PackedInt32Array())
	var by_ends := {}
	var lane_id := 0
	for e in graph["edges"]:
		var i := e_a.size()
		var a := int(e["a"])
		var b := int(e["b"])
		e_a.append(a)
		e_b.append(b)
		e_dk.append(int(e.get("dk", -1)))
		e_tn.append(int(e.get("tn", -1)))
		e_po.append(int(e.get("po", 0)))
		e_cf.append(int(e.get("cf", 0)))
		if (TUNNELS_DRIVEN or e_tn[i] < 0) and e_cf[i] == 0:
			node_out[a].append(i)
			node_in[b].append(i)
		var p: Array = e["p"]
		e_first.append(pts.size())
		e_count.append(p.size() / 2)
		var run := 0.0
		for k in range(0, p.size() - 1, 2):
			var q := Vector2(p[k], p[k + 1])
			if k > 0:
				run += q.distance_to(pts[pts.size() - 1])
			pts.append(q)
			cum.append(run)
		e_len.append(run)
		e_s0.append(float(e["s0"]))
		e_s1.append(maxf(float(e["s1"]), float(e["s0"]) + 0.1))
		e_lanes.append(int(e["n"]))
		e_off0.append(float(e["o"]))
		e_lw.append(float(e["lw"]))
		e_speed.append(float(e["v"]))
		var road := String(e["k"])
		e_class.append(_class_of(road))
		e_through.append(2 if road.ends_with("_link") else (1 if road in ["primary", "trunk", "motorway"] else 0))
		e_access.append(1 if String(e["k"]) == "service" else 0)
		e_bridge.append(int(e.get("br", 0)))
		e_name.append(String(e.get("name", "")))
		e_lane0.append(lane_id)
		lane_id += int(e["n"])
		var stops := PackedFloat32Array()
		for st in e.get("st", []):
			stops.append_array(PackedFloat32Array([float(st[0]), float(st[1]), float(st[2])]))
		e_stops.append(stops)
		by_ends[Vector2i(a, b)] = i
		_heights.append(PackedFloat32Array())
		_banks.append(PackedFloat32Array())
		var lk: Array = e.get("lk", [])
		var step := int(e["n"]) + 1
		for q in range(0, lk.size() - step + 1, step):
			var to := PackedInt32Array()
			for k in range(1, step):
				to.append(int(lk[q + k]))
			_links[Vector2i(i, int(lk[q]))] = to
		if e.has("tl"):
			_turn_codes[i] = PackedStringArray(e["tl"])
	lane_count = lane_id
	node_access.resize(node_pos.size())
	for n in node_pos.size():
		var only := node_in[n].size() + node_out[n].size() > 0
		for e in node_in[n] + node_out[n]:
			if e_access[e] == 0:
				only = false
				break
		node_access[n] = 1 if only else 0
	e_reverse.resize(e_a.size())
	for i in e_a.size():
		e_reverse[i] = by_ends.get(Vector2i(e_b[i], e_a[i]), -1)
	_build_normals()
	_build_grid()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1944
	for c in graph["ctrl"]:
		ctrl_pos.append(Vector2(c[0], c[1]))
		ctrl_groups.append(int(c[2]))
		ctrl_axis.append(float(c[3]) if c.size() > 3 else 0.0)
		ctrl_offset.append(rng.randf() * CYCLE)
	for v in graph.get("poles", []):
		poles.append(int(v))
	for e in e_a.size():
		e_portals.append(PackedInt32Array())
	for n in node_pos.size():
		_portal_in.append(PackedInt32Array())
		_portal_out.append(PackedFloat32Array())
	_find_closures()
	for link in graph.get("portals", []):
		var i := portal_from.size()
		var from := int(link[0])
		var to := int(link[1])
		portal_from.append(from)
		portal_to.append(to)
		portal_cost.append(float(link[2]))
		e_portals[from].append(i)
		_portal_out[e_b[from]].append_array(PackedFloat32Array([e_a[to], float(link[2])]))
		_portal_in[e_a[to]].append(portal_from.size() - 1)
	if not city.is_empty():
		_init_road_cache(graph["edges"])
		if rule_job != null:
			_road_index = rule_job.wait_to_finish() as RoadRuleIndex
		else:
			_road_index = _index_road_features(city)


## Where the edge roadworks close each edge (`e_shut`, `e_open`). First every edge whose centreline
## crosses a closure's barrier line (edge_roadworks.gd `closures`, the same placement the city draws):
## going out it is shut SHUT_PAD along the lane short of the line and SHUT_CLEAR in from it (a slanted
## road's bus corner), coming in it opens as far past it. Then from every dead end at the map's
## outline (within EDGE_END of it: no way on but back) the road is followed inwards, edge by edge (the
## straightest at a fork), to the first edge already cut, or failing that to where it crosses the
## CLOSE_IN line; the edges on the way lie wholly behind the barriers. Needs a map with `in_map`.
func _find_closures() -> void:
	var n := e_a.size()
	e_shut.resize(n)
	e_shut.fill(INF)
	e_open.resize(n)
	e_open.fill(-INF)
	e_stub.resize(n)
	e_stub.fill(0)
	if _map == null or not _map.has_method("in_map") or _map.bounds.size == Vector2.ZERO:
		return
	for c: Dictionary in EdgeRoadworks.closures(_map):
		_cut_at(c)
	for e in n:
		var b := e_b[e]
		if not _map.in_map(node_pos[b], -EdgeRoadworks.EDGE_END) and _dead_end(node_out[b], e_reverse[e]):
			_shut_back(e)
		var a := e_a[e]
		if not _map.in_map(node_pos[a], -EdgeRoadworks.EDGE_END) and _dead_end(node_in[a], e_reverse[e]):
			_open_on(e)
	_find_stubs()


## Marks `e_stub`: first the streets with no way on and no barriers, then, until nothing changes,
## those whose every way on is one of them.
func _find_stubs() -> void:
	var changed := true
	while changed:
		changed = false
		for e in e_a.size():
			if e_stub[e] == 1 or e_shut[e] < INF:
				continue
			var on := false
			for f in node_out[e_b[e]]:
				on = on or e_stub[f] == 0
			if not on:
				e_stub[e] = 1
				changed = true


## The edges crossing closure c's barrier line, shut or opened there.
func _cut_at(c: Dictionary) -> void:
	var out: Vector2 = c["dir"]
	# A lane passing just beyond the line's end (a bus's corner would catch it) counts as crossing.
	var side := Vector2(out.y, -out.x) * (float(c["half"]) + END_SLACK)
	var at: Vector2 = c["at"]
	var la := at - side
	var lb := at + side
	var seen := {}
	var steps := maxi(1, ceili(la.distance_to(lb) / (CELL * 0.5)))
	for j in steps + 1:
		for e in grid.get(cell_key(la.lerp(lb, float(j) / steps)), PackedInt32Array()):
			if seen.has(e):
				continue
			seen[e] = true
			var i0 := e_first[e]
			for k in e_count[e] - 1:
				var a := pts[i0 + k]
				var b := pts[i0 + k + 1]
				var hit: Variant = Geometry2D.segment_intersects_segment(a, b, la, lb)
				if hit == null:
					continue
				var s := cum[i0 + k] + a.distance_to(hit)
				# Clear of the line: SHUT_PAD along the lane, SHUT_CLEAR across the line's normal.
				if (b - a).dot(out) > 0.0:
					var stop := s - SHUT_PAD
					while stop > 0.0 and _clearance(e, stop, at, out) < SHUT_CLEAR:
						stop -= 1.0
					e_shut[e] = minf(e_shut[e], maxf(stop, 0.0))
				else:
					var go := s + SHUT_PAD
					while go < e_len[e] and _clearance(e, go, at, out) < SHUT_CLEAR:
						go += 1.0
					e_open[e] = maxf(e_open[e], minf(go, e_len[e]))


## How far in from a barrier line (through `at`, facing out along `out`) the nearest corner of a wide
## vehicle on any of edge e's lanes at s stands (m).
func _clearance(e: int, s: float, at: Vector2, out: Vector2) -> float:
	var worst := INF
	for lane in [0, e_lanes[e] - 1]:
		var p := point_at(e, s, lane_offset(e, lane))
		var across := Vector2(-direction(e, s).y, direction(e, s).x) * 1.4
		for q: Vector2 in [p + across, p - across]:
			worst = minf(worst, (at - q).dot(out))
	return worst


## How far inside the map's outline every job or rescue target keeps (m): a pickup, a door, a
## tow, a crash scene, a Leżak or a rescue spot. A tester got a kebab order at the very end of the
## map (2026-11-22): a door 5 m from the outline, behind the edge roadworks (CLOSE_IN 12 m in),
## with the land past the edge (map_edge.gd) for a view. 80 m keeps the target in the drawn city
## with a street or two of it beyond, at the camera's zoom.
const TARGET_PAD := 80.0


## Whether a job's target may stand at p: TARGET_PAD inside the outline (map_builder.gd `in_map`).
## Every place a job picks asks this (jobs.gd `_pick_address`, rides.gd, ev_tow.gd, crash_scenes.gd,
## roundup_job.gd; rescue_places.gd keeps the same pad). True on a map without an outline (a check's).
func in_play(p: Vector2) -> bool:
	if _map == null or not _map.has_method("in_map") or _map.bounds.size == Vector2.ZERO:
		return true
	return _map.in_map(p, -TARGET_PAD)


## Whether a point lies in the band at the map's edge where the roadworks stand (no traffic starts there).
func in_works_band(p: Vector2) -> bool:
	return _map != null and _map.has_method("in_map") and _map.bounds.size != Vector2.ZERO \
			and not _map.in_map(p, -(EdgeRoadworks.CLOSE_IN + SHUT_CLEAR))


## Going out along e towards the edge: to the first edge already cut, or shut where it crosses the
## CLOSE_IN line, the edges before wholly.
func _shut_back(e: int) -> void:
	var inset := EdgeRoadworks.CLOSE_IN
	var cur := e
	var walked := 0.0
	while cur >= 0 and walked <= EdgeRoadworks.WALK + 20.0:
		if e_shut[cur] < INF:
			return
		var s := e_len[cur]
		while s > 0.0 and not _map.in_map(point_at(cur, s), -inset):
			s -= 1.0
		if _map.in_map(point_at(cur, s), -inset):
			var stop := s - SHUT_PAD
			while stop > 0.0 and not _map.in_map(point_at(cur, stop), -inset - SHUT_CLEAR):
				stop -= 1.0
			e_shut[cur] = maxf(stop, 0.0)
			return
		e_shut[cur] = 0.0
		walked += e_len[cur]
		var here := direction(cur, 0.0)
		var next := -1
		var best := -0.2
		for f in node_in[e_a[cur]]:
			if f == e_reverse[cur]:
				continue
			var d := direction(f, e_len[f]).dot(here)
			if d > best:
				best = d
				next = f
		cur = next


## Coming in along e from the edge: to the first edge already cut, or open past the CLOSE_IN line,
## the edges before closed wholly.
func _open_on(e: int) -> void:
	var inset := EdgeRoadworks.CLOSE_IN
	var cur := e
	var walked := 0.0
	while cur >= 0 and walked <= EdgeRoadworks.WALK + 20.0:
		if e_open[cur] > -INF:
			return
		var s := 0.0
		while s < e_len[cur] and not _map.in_map(point_at(cur, s), -inset):
			s += 1.0
		if _map.in_map(point_at(cur, s), -inset):
			var go := s + SHUT_PAD
			while go < e_len[cur] and not _map.in_map(point_at(cur, go), -inset - SHUT_CLEAR):
				go += 1.0
			e_open[cur] = minf(go, e_len[cur])
			return
		e_open[cur] = e_len[cur]
		walked += e_len[cur]
		var here := direction(cur, e_len[cur])
		var next := -1
		var best := -0.2
		for f in node_out[e_b[cur]]:
			if f == e_reverse[cur]:
				continue
			var d := direction(f, 0.0).dot(here)
			if d > best:
				best = d
				next = f
		cur = next


## Whether a node's edges (out or in) are at most the way back: a dead end.
static func _dead_end(edges: PackedInt32Array, rev: int) -> bool:
	for f in edges:
		if f != rev:
			return false
	return true


## Whether s on edge e lies past its barrier line (the closed stretch at the map's edge).
func closed_at(e: int, s: float) -> bool:
	return s > e_shut[e] or s < e_open[e]


## Works close lane `lane` of `edge` between two stations (endpoints included), for good or until
## `reopen_lane`. The traffic merges out before it, nothing spawns, parks or snaps to a target in it.
## False, and nothing closed, where no lane would be left open along the whole edge. While cars drive,
## the caller first asks traffic.gd `lane_free` from WORKS_ROOM before the works and stays out of the player's sight; buses do not know
## of it, so never across a bus stop.
func close_lane(edge: int, lane: int, from_s: float, to_s: float) -> bool:
	if edge < 0 or edge >= e_lanes.size() or e_lanes[edge] < 2 or lane < 0 or lane >= e_lanes[edge] \
			or not is_finite(from_s) or not is_finite(to_s) or from_s < e_s0[edge] \
			or to_s > e_s1[edge] or from_s >= to_s:
		return false
	var spans: Array = _lane_closures.get(edge, [])
	# Keeping one through lane for the whole edge also keeps its junction movements connected.
	var used := 1 << lane
	for span: Vector3 in spans:
		used |= 1 << int(span.x)
	var through := false
	for k in e_lanes[edge]:
		through = through or ((used & (1 << k)) == 0 and lane_available_for(edge, k, VehicleClass.ORDINARY))
	if not through:
		return false
	spans.append(Vector3(lane, from_s, to_s))
	_lane_closures[edge] = spans
	return true


## The works are gone: opens what `close_lane` closed with the same numbers. False if there was none.
func reopen_lane(edge: int, lane: int, from_s: float, to_s: float) -> bool:
	if not _lane_closures.has(edge):
		return false
	var spans: Array = _lane_closures[edge]
	var at := spans.find(Vector3(lane, from_s, to_s))
	if at < 0:
		return false
	spans.remove_at(at)
	if spans.is_empty():
		_lane_closures.erase(edge)
	return true


## Whether passing works may take the kerb lane of `e` between two stations: an ordinary street on the
## ground with another lane the same way, WORKS_CLEAR m from both junctions, off the crossings, open and
## without works yet.
func works_fit(e: int, from_s: float, to_s: float) -> bool:
	if not _works_street(e, from_s, to_s):
		return false
	warm_road_rules(e)
	if _move_first.is_empty():
		return true
	for i in range(_move_first[e], _move_first[e] + _move_count[e]):
		if _move_type[i] != Restriction.SOLID_BOUNDARY and _move_type[i] != Restriction.JUNCTION_APPROACH \
				and move_exclusions[2 * i] < to_s and move_exclusions[2 * i + 1] > from_s - WORKS_RUNWAY:
			return false
	return true


func _works_street(e: int, from_s: float, to_s: float) -> bool:
	return e_lw[e] >= WORKS_LANE.x and e_lw[e] <= WORKS_LANE.y and e_lanes[e] >= 2 and from_s >= e_s0[e] + WORKS_CLEAR and to_s <= e_s1[e] - WORKS_CLEAR and from_s < to_s \
			and e_bridge[e] == 0 and e_tn[e] < 0 and e_dk[e] < 0 and e_access[e] == 0 and not has_lane_works(e) \
			and not closed_at(e, from_s) and not closed_at(e, to_s) \
			and lane_available_for(e, e_lanes[e] - 1, VehicleClass.ORDINARY) \
			and lane_available_for(e, e_lanes[e] - 2, VehicleClass.ORDINARY)


## Whether any part of the footprint in this lane meets works.
func lane_closed(e: int, lane: int, from_s: float, to_s: float) -> bool:
	if not _lane_closures.has(e):
		return false
	for span: Vector3 in _lane_closures[e]:
		if lane == int(span.x) and from_s <= span.z and to_s >= span.y:
			return true
	return false


## The next end of this lane, or INF. The lane opens again past the works.
func lane_end(e: int, lane: int, s: float) -> float:
	var end := INF
	if _lane_closures.has(e):
		for span: Vector3 in _lane_closures[e]:
			if lane == int(span.x) and s <= span.z:
				end = minf(end, span.y)
	return end


## Keep the requested lane where it runs through the span, otherwise use the nearest open one.
## For junction entry, use the whole next edge so a turn doesn't land in a short merge pocket.
func open_lane(e: int, preferred: int, from_s: float, to_s: float,
		vehicle_class: VehicleClass = VehicleClass.ORDINARY) -> int:
	if not lane_closed(e, preferred, from_s, to_s):
		return preferred
	for d in range(1, e_lanes[e]):
		for lane in [preferred - d, preferred + d]:
			if lane_available_for(e, lane, vehicle_class) and not lane_closed(e, lane, from_s, to_s):
				return lane
	return -1


## Limit lateral avoidance against works while keeping the driver's through lane. Along
## is the swept length, including the nose and tail at this station.
func works_offset(e: int, lane: int, along: Vector2, off: float, half_width: float) -> float:
	for span: Vector3 in _lane_closures[e]:
		var shut := int(span.x)
		if along.x > span.z or along.y < span.y or lane == shut:
			continue
		var boundary := lane_offset(e, shut)
		var room := e_lw[e] * 0.5 + half_width
		off = minf(off, boundary - room) if lane < shut else maxf(off, boundary + room)
	return off


func has_lane_works(e: int) -> bool:
	return _lane_closures.has(e)


## The charted road line may run through works on a middle lane. Keep it on a through lane.
func guide_offset(e: int) -> float:
	if not has_lane_works(e):
		return 0.0
	var lane := clampi(roundi(-e_off0[e] / e_lw[e]), 0, e_lanes[e] - 1)
	var open := open_lane(e, lane, e_s0[e], e_s1[e])
	return 0.0 if open == lane else lane_offset(e, open)


## The lane footprint at a point, for parking (also catches bays right against a closed lane).
func works_at(p: Vector2, room := 0.0) -> bool:
	for e: int in _lane_closures:
		var s := project(e, p)
		for span: Vector3 in _lane_closures[e]:
			if s + room < span.y or s - room > span.z:
				continue
			var q := point_at(e, s, lane_offset(e, int(span.x)))
			if p.distance_to(q) <= e_lw[e] * 0.5 + room:
				return true
	return false


## Shuts `edges` until `open_streets` (one course at a time: an earlier one is opened first).
## Whoever keeps distances from one search to the next forgets them on `streets_changed`.
func close_streets(edges: PackedInt32Array) -> void:
	open_streets()
	for e in edges:
		if not closed.has(e):
			closed[e] = e_shut[e]
			e_shut[e] = 0.0
	streets_changed.emit()


func open_streets() -> void:
	if closed.is_empty():
		return
	for e in closed:
		e_shut[e] = closed[e]
	closed.clear()
	streets_changed.emit()


static func _class_of(kind: String) -> int:
	if kind in ["primary", "secondary", "trunk", "motorway"]:
		return 0
	if kind in ["residential", "unclassified"]:
		return 2
	# PT-63: the few service ways baked into the graph (bake_osm GRAPH_SERVICE, the stadium
	# gate and the port spit) are access lanes: as quiet as a living street.
	if kind == "living_street" or kind == "service":
		return 3
	return 1


func _build_normals() -> void:
	nrm.resize(pts.size())
	for e in e_a.size():
		var i0 := e_first[e]
		var n := e_count[e]
		for k in n:
			var i := i0 + k
			var back := _seg_dir(i - 1) if k > 0 else Vector2.ZERO
			var ahead := _seg_dir(i) if k < n - 1 else Vector2.ZERO
			if back == Vector2.ZERO:
				back = ahead
			if ahead == Vector2.ZERO:
				ahead = back
			var r0 := Vector2(-back.y, back.x)
			var r1 := Vector2(-ahead.y, ahead.x)
			var m := (r0 + r1).normalized()
			if m == Vector2.ZERO:
				m = r1
			nrm[i] = m / maxf(m.dot(r1), 0.5)


func _seg_dir(i: int) -> Vector2:
	return (pts[i + 1] - pts[i]).normalized()


func _build_grid() -> void:
	for e in e_a.size():
		if (e_tn[e] >= 0 and not TUNNELS_DRIVEN) or e_cf[e] != 0:
			continue
		for key: int in _edge_cells(e):
			if not grid.has(key):
				grid[key] = PackedInt32Array()
			grid[key].append(e)


func _edge_cells(e: int) -> Dictionary[int, bool]:
	var cells: Dictionary[int, bool] = {}
	var i0 := e_first[e]
	for k in e_count[e] - 1:
		var a := pts[i0 + k]
		var b := pts[i0 + k + 1]
		var steps := maxi(1, ceili(a.distance_to(b) / (CELL * 0.5)))
		for j in steps + 1:
			cells[cell_key(a.lerp(b, float(j) / steps))] = true
	return cells


static func cell_key(p: Vector2) -> int:
	return (floori(p.x / CELL) + 512) * 1024 + floori(p.y / CELL) + 512


# --- geometry -------------------------------------------------------------------

## Lateral offset of lane k on edge e, metres right of the centreline.
func lane_offset(e: int, k: int) -> float:
	return e_off0[e] + e_lw[e] * k


## Index of the polyline point at or before s, starting the search at `hint`.
func seek(e: int, s: float, hint: int) -> int:
	var i0 := e_first[e]
	var last := i0 + e_count[e] - 2
	var i := clampi(hint, i0, last)
	while i < last and cum[i + 1] <= s:
		i += 1
	while i > i0 and cum[i] > s:
		i -= 1
	return i


## The point s along edge e, `off` metres right of the centreline; i from seek().
func point(e: int, s: float, off: float, i: int) -> Vector2:
	var seg := cum[i + 1] - cum[i]
	var t := clampf((s - cum[i]) / seg, 0.0, 1.0) if seg > 0.0001 else 0.0
	return pts[i].lerp(pts[i + 1], t) + nrm[i].lerp(nrm[i + 1], t) * off


func direction(e: int, s: float) -> Vector2:
	var i := seek(e, s, e_first[e])
	return (pts[i + 1] - pts[i]).normalized()


func point_at(e: int, s: float, off := 0.0) -> Vector2:
	return point(e, s, off, seek(e, s, e_first[e]))


## Distance along edge e's centreline to the point nearest p.
func project(e: int, p: Vector2) -> float:
	var best := 0.0
	var best_d := INF
	var i0 := e_first[e]
	for k in e_count[e] - 1:
		var a := pts[i0 + k]
		var ab := pts[i0 + k + 1] - a
		var l2 := ab.length_squared()
		if l2 < 0.0001:
			continue
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		var d := p.distance_squared_to(a + ab * t)
		if d < best_d:
			best_d = d
			best = cum[i0 + k] + t * sqrt(l2)
	return best


## The road surface under the centreline at s (bridge decks included). Loop 3a: the last
## knot sits at the edge's end (it used to be taken as if 8 m on, so edges meeting at a
## node on a slope disagreed by a few tenths of a metre).
func height(e: int, s: float) -> float:
	var h := _heights[e]
	if h.is_empty():
		h = _sample_heights(e)
	var k := clampi(int(s / HEIGHT_STEP), 0, h.size() - 2)
	var s0 := k * HEIGHT_STEP
	var seg := minf(HEIGHT_STEP, e_len[e] - s0)
	return lerpf(h[k], h[k + 1], clampf((s - s0) / seg, 0.0, 1.0) if seg > 0.001 else 0.0)


## How much the road of edge e rises per metre to the right of its direction at s: a street along a hillside leans, and the
## vehicles on it lean with it (traffic.gd `road_lie`). A bridge's deck and a tunnel's floor are level across.
func bank(e: int, s: float) -> float:
	if e_dk[e] >= 0 or e_tn[e] >= 0:
		return 0.0
	if _banks[e].is_empty():
		_banks[e] = _sample_banks(e)
	var b := _banks[e]
	var k := clampi(int(s / HEIGHT_STEP), 0, b.size() - 2)
	return lerpf(b[k], b[k + 1], clampf(s / HEIGHT_STEP - k, 0.0, 1.0))


const BANK_REACH := 1.5
func _sample_banks(e: int) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(maxi(2, ceili(e_len[e] / HEIGHT_STEP - 0.001) + 1))
	var i := e_first[e]
	for k in b.size():
		var s := minf(k * HEIGHT_STEP, e_len[e])
		i = seek(e, s, i)
		b[k] = (surface(e, point(e, s, BANK_REACH, i)) - surface(e, point(e, s, -BANK_REACH, i))) / (2.0 * BANK_REACH)
	return b


## Sampled the first time a car uses the edge. Loop 3a (R8): from the edge's own deck
## or tunnel (a road under a bridge stays on the terrain, a lane on a stacked deck on its own).
func _sample_heights(e: int) -> PackedFloat32Array:
	var h := PackedFloat32Array()
	var n := maxi(2, ceili(e_len[e] / HEIGHT_STEP - 0.001) + 1)
	h.resize(n)
	var i := e_first[e]
	for k in n:
		var s := minf(k * HEIGHT_STEP, e_len[e])
		i = seek(e, s, i)
		var p := point(e, s, 0.0, i)
		h[k] = surface(e, p)
	_heights[e] = h
	return h


## Loop 3b: how far inside its tunnel a point s along tunnel edge e lies, from the nearest
## portal end (INF when neither end is a portal; 0 for an edge in the open).
func tunnel_depth(e: int, s: float) -> float:
	if e_tn[e] < 0:
		return 0.0
	var depth := INF
	if e_po[e] & 1:
		depth = s
	if e_po[e] & 2:
		depth = minf(depth, e_len[e] - s)
	return depth


## Loop 3a (R8): the road surface of edge e at a point beside it: its tunnel, its deck or
## the terrain. TD-31 PR 4: of its deck group, only the road and tram pieces (a footway in the group
## can lie under the viaduct: Andersa's lanes read one 6.5 m down).
func surface(e: int, p: Vector2) -> float:
	if e_tn[e] >= 0:
		return _map.tunnel_height(e_tn[e], p.x, p.y)
	if e_dk[e] >= 0:
		return _map.deck_height(e_dk[e], p.x, p.y, true)
	return _map.terrain_height(p.x, p.y)


## The lane point nearest to p within `reach` metres among edges whose direction
## agrees with `heading` (any direction if heading is zero): [edge, lane, s] or [].
## `ground_only` leaves out bridges; `no_tunnel` leaves out tunnel edges (GAMEPLAY_PLAN 0.1: a
## teleport or tow asked for on the street must not land on the tunnel's floor under it).
## `no_access` (PT-63) leaves out the access lanes (e_access): a meet's or a rave's door stays on
## the town's roads. A finite `height_at` selects lanes on the caller's level.
func snap(p: Vector2, reach: float, heading := Vector2.ZERO, scc_only := false, ground_only := false,
		no_tunnel := false, no_access := false, height_at := INF) -> Array:
	var best: Array = []
	var best_d := reach
	var seen := {}
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var key := cell_key(p + Vector2(dx, dz) * CELL * 0.5)
			if seen.has(key) or not grid.has(key):
				continue
			seen[key] = true
			for e in grid[key]:
				if scc_only and (node_scc[e_a[e]] == 0 or node_scc[e_b[e]] == 0):
					continue
				if ground_only and e_bridge[e] == 1:
					continue
				if no_tunnel and e_tn[e] >= 0:
					continue
				if no_access and e_access[e] == 1:
					continue
				var i0 := e_first[e]
				for k in e_count[e] - 1:
					var a := pts[i0 + k]
					var b := pts[i0 + k + 1]
					var ab := b - a
					var l2 := ab.length_squared()
					if l2 < 0.0001:
						continue
					if heading != Vector2.ZERO and ab.dot(heading) < 0.5 * sqrt(l2):
						continue
					var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
					var s := cum[i0 + k] + t * sqrt(l2)
					s = clampf(s, e_s0[e], e_s1[e])
					for lane in e_lanes[e]:
						if lane_closed(e, lane, s - 2.5, s + 2.5):
							continue
						var q := point(e, s, lane_offset(e, lane), seek(e, s, i0 + k))
						var d := q.distance_to(p)
						if d < best_d and (height_at == INF or absf(height(e, s) - height_at) <= ROAD_LEVEL_GAP):
							best_d = d
							best = [e, lane, s]
	return best


## `snap` for a place far from every road (the boars' meadow): the lane at the road point nearest to `p`, however far.
## Walks the whole graph, so only for a new goal, never every frame.
func snap_far(p: Vector2, height_at := INF) -> Array:
	var near := Vector2.INF
	var near_d := INF
	for e in e_first.size():
		if e_tn[e] >= 0 or node_scc[e_a[e]] == 0 or node_scc[e_b[e]] == 0:
			continue
		for i in range(e_first[e], e_first[e] + e_count[e]):
			var d := p.distance_squared_to(pts[i])
			if d < near_d and (height_at == INF or absf(height(e, cum[i]) - height_at) <= ROAD_LEVEL_GAP):
				near_d = d
				near = pts[i]
	return snap(near, CELL * 0.5, Vector2.ZERO, true, false, true, false, height_at) if near.is_finite() else []


## A clear start (F 2026-12-14, build 21: "a car was already stuck right behind me, waiting"):
## the lane point by the kerb (the right-hand lane) of the road nearest to p going `heading`'s way,
## within `reach` m: [point, edge, s] or []. A start put down between two lanes blocks both, and
## the cars behind it can't go round; in the kerb lane they change lane and pass.
func kerb_spot(p: Vector2, reach: float, heading: Vector2, no_tunnel := true) -> Array:
	var hit := snap(p, reach, heading, true, false, no_tunnel)
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var s: float = hit[2]
	var d := direction(e, s)
	var right := Vector2(-d.y, d.x)  # the right hand of a car going d (x east, y = z south)
	var mid := point_at(e, s)
	var best := Vector2.INF
	for lane in e_lanes[e]:
		if lane_end(e, lane, s - 3.0) < s + 20.0:
			continue
		var q := point_at(e, s, lane_offset(e, lane))
		if best == Vector2.INF or (q - mid).dot(right) > (best - mid).dot(right):
			best = q
	return [best, e, s] if best.is_finite() else []


## The curve across a junction from lane (e, k) to lane (f, j): cubic Bezier
## control points, flat [p0, p1, p2, p3].
func connector(e: int, k: int, f: int, j: int) -> PackedVector2Array:
	var p0 := point_at(e, e_s1[e], lane_offset(e, k))
	var d0 := direction(e, e_s1[e])
	var p3 := point_at(f, e_s0[f], lane_offset(f, j))
	var d3 := direction(f, e_s0[f])
	var reach := maxf(p0.distance_to(p3) * 0.42, 1.0)
	if f == e_reverse[e]:
		reach = maxf(reach, 4.0)  # a U-turn swings out
	return PackedVector2Array([p0, p0 + d0 * reach, p3 - d3 * reach, p3])


## The point at t (0-1) of a cubic Bezier [p0, p1, p2, p3], or of a chain of them [p0, c1, c2,
## p1, c1, c2, p2, ...] (a race link, race_cuts.gd `chain`: pieces of one length, t shared out
## evenly between them).
static func bezier(c: PackedVector2Array, t: float) -> Vector2:
	if c.size() > 4:
		var n := (c.size() - 1) / 3
		var x := clampf(t, 0.0, 1.0) * n
		var i := mini(int(x), n - 1)
		var b := i * 3
		var w := x - i
		var v := 1.0 - w
		return c[b] * (v * v * v) + c[b + 1] * (3.0 * v * v * w) + c[b + 2] * (3.0 * v * w * w) + c[b + 3] * (w * w * w)
	var u := 1.0 - t
	return c[0] * (u * u * u) + c[1] * (3.0 * u * u * t) + c[2] * (3.0 * u * t * t) + c[3] * (t * t * t)


static func bezier_length(c: PackedVector2Array) -> float:
	var length := 0.0
	var prev := c[0]
	var m := 8 * maxi((c.size() - 1) / 3, 1)
	for k in range(1, m + 1):
		var q := bezier(c, float(k) / m)
		length += prev.distance_to(q)
		prev = q
	return maxf(length, 0.5)


## The lane on edge f to continue in after lane k of edge e: the bake's link where it has one
## (RT-2, tools/lane_links.py: straight on into the lane its line leads to, two lanes that turn
## together side by side), else the old rule: right turns take the rightmost lane, left turns the
## leftmost, straight on keeps the position.
func next_lane(e: int, k: int, f: int) -> int:
	return open_lane(f, _linked_lane(e, k, f), e_s0[f], e_s1[f])


func _linked_lane(e: int, k: int, f: int) -> int:
	var n := e_lanes[f]
	if n == 1:
		return 0
	var to: PackedInt32Array = _links.get(Vector2i(e, f), PackedInt32Array())
	if k < to.size():
		return clampi(to[k], 0, n - 1)
	var turn := direction(e, e_s1[e]).angle_to(direction(f, e_s0[f]))
	if turn > 0.6:
		return n - 1   # right turn (+angle turns clockwise seen from above: +x to +z)
	if turn < -0.6:
		return 0
	return clampi(k + (n - e_lanes[e]) / 2, 0, n - 1)


## RT-2: whether lane k of edge e may take exit f by its turn:lanes code (true where it has none).
## An exit up to 0.6 rad either way is straight on for a T, one over 0.2 rad to a side is that
## side's turn (a fork's slight right is an R lane's too). tools/lane_links.py `allows` is the same.
func lane_allows(e: int, k: int, f: int) -> bool:
	var codes: PackedStringArray = _turn_codes.get(e, PackedStringArray())
	if k >= codes.size() or codes[k].is_empty():
		return true
	var code := codes[k]
	var turn := direction(e, e_s1[e]).angle_to(direction(f, e_s0[f]))
	return (code.contains("T") and absf(turn) < 0.6) or (code.contains("R") and turn > 0.2) \
			or (code.contains("L") and turn < -0.2)


# --- road rules -------------------------------------------------------------------

## Traffic can defer cold manoeuvre queries and build one nearby edge per frame.
func road_rules_ready(e: int) -> bool:
	return _move_first.is_empty() or _move_first[e] >= 0


func warm_road_rules(e: int) -> void:
	if not road_rules_ready(e):
		_build_edge_road_rules(e)


## Whether this class can use a valid edge lane. An absent bus mask leaves access unrestricted.
func lane_available_for(e: int, lane: int, vehicle_class: VehicleClass) -> bool:
	if e < 0 or e >= e_lanes.size() or lane < 0 or lane >= e_lanes[e] or e_cf[e] != 0:
		return false
	if e >= bus_mask.size() or lane >= 32 or (bus_mask[e] & (1 << lane)) == 0:
		return true
	return vehicle_class == VehicleClass.BUS or vehicle_class == VehicleClass.POLICE \
			or vehicle_class == VehicleClass.EMERGENCY


## Whether the full swept footprint [s0, s1] may move between adjacent lanes of this edge.
## Supply the earliest tail and latest nose positions. Connectors have no edge, and the trimmed
## ends of edges belong to the connector space. The default class is for ordinary traffic. `works`: out
## of a lane that ends at works, whose yellow lines stand over the white paint.
func lateral_move_allowed(e: int, from_lane: int, to_lane: int, s0: float, s1: float,
		vehicle_class: VehicleClass = VehicleClass.ORDINARY, open_start := false, open_end := false,
		approach_speed := -1.0, works := false) -> bool:
	if not lane_available_for(e, to_lane, vehicle_class) or from_lane < 0 or from_lane >= e_lanes[e] \
			or absi(to_lane - from_lane) != 1 or not is_finite(s0) or not is_finite(s1) or s0 > s1 \
			or lane_closed(e, to_lane, s0, s1):
		return false
	if s0 < 0.0 or s1 > e_len[e] or s0 < e_open[e] or s1 > e_shut[e] \
			or (not open_start and s0 <= e_s0[e]) or (not open_end and s1 >= e_s1[e]):
		return false
	var boundary := maxi(from_lane, to_lane)
	warm_road_rules(e)
	if approach_speed >= 0.0 and not open_end and s1 >= town_approach_end(e, boundary, approach_speed):
		return false
	if _move_first.is_empty():
		return true
	for i in range(_move_first[e], _move_first[e] + _move_count[e]):
		if move_exclusions[2 * i] > s1:
			break
		if works and (_move_type[i] == Restriction.SOLID_BOUNDARY or _move_type[i] == Restriction.JUNCTION_APPROACH):
			continue
		if _move_type[i] == Restriction.JUNCTION_APPROACH:
			if approach_speed >= 0.0 or (open_start and move_exclusions[2 * i + 1] <= e_s0[e]) \
					or (open_end and move_exclusions[2 * i] >= e_s1[e]) or (open_start and open_end):
				continue
		if move_exclusions[2 * i + 1] >= s0 and (_move_boundary[i] == 0 or _move_boundary[i] == boundary):
			return false
	return true


## Latest legal nose station before a junction. The junction box trim always
## wins. Use approach paint on this boundary, or a speed-scaled raw-end setback.
func town_approach_end(e: int, boundary: int, speed: float) -> float:
	if e >= _approach_kind.size():
		return e_s1[e]
	var painted := float(_approach_paint.get(Vector2i(e, boundary), INF))
	if painted < INF:
		return minf(e_s1[e], painted)
	var kind := _approach_kind[e]
	var setback := maxf(6.0, speed * 0.65) if kind == 1 else maxf(3.0, speed * 0.35)
	if kind == 2:
		setback = maxf(12.0, speed * 1.6)
	return minf(e_s1[e], e_len[e] - setback)


## Map two rails across a split in the same road. The raw lane endpoints must
## align so a moving footprint can use the seam in place of a junction connector.
func lateral_seam(e: int, from: int, to: int, next: int) -> Vector3i:
	var none := Vector3i(-1, -1, -1)
	if e < 0 or next < 0 or e_b[e] != e_a[next] or e_a[e] == e_b[next] \
			or e_bridge[e] != e_bridge[next] or e_dk[e] != e_dk[next] or e_tn[e] != e_tn[next] \
			or e_lanes[e] != e_lanes[next] or e_cf[e] != 0 or e_cf[next] != 0 \
			or absf(direction(e, e_len[e]).angle_to(direction(next, 0.0))) >= 0.25 \
			or absf(height(e, e_len[e]) - height(next, 0.0)) > 0.10 \
			or not lane_allows(e, from, next) or not lane_allows(e, to, next):
		return none
	var node := e_b[e]
	for edge in node_in[node]:
		if e_a[edge] != e_a[e] and e_a[edge] != e_b[next]:
			return none
	for edge in node_out[node]:
		if edge != next and e_b[edge] != e_a[e]:
			return none
	var a := next_lane(e, from, next)
	var b := next_lane(e, to, next)
	if b - a != to - from or not lane_available_for(e, from, VehicleClass.ORDINARY) \
			or not lane_available_for(next, a, VehicleClass.ORDINARY):
		return none
	if point_at(e, e_len[e], lane_offset(e, from)).distance_squared_to(point_at(next, 0.0, lane_offset(next, a))) > 0.04 \
			or point_at(e, e_len[e], lane_offset(e, to)).distance_squared_to(point_at(next, 0.0, lane_offset(next, b))) > 0.04:
		return none
	if not lateral_move_allowed(e, from, to, e_s1[e], e_len[e], VehicleClass.ORDINARY, false, true) \
			or not lateral_move_allowed(next, a, b, 0.0, e_s0[next], VehicleClass.ORDINARY, true):
		return none
	return Vector3i(next, a, b)


## (Metres ahead from s, Restriction) for the first exclusion affecting this lane or either
## adjacent boundary. Distance is 0 inside an interval, and INF with NONE when none is ahead.
func next_restriction(e: int, lane: int, s: float) -> Vector2:
	if e >= 0 and e < _move_first.size() and lane >= 0 and lane < e_lanes[e] and is_finite(s):
		if _move_first[e] < 0:
			_build_edge_road_rules(e)
		for i in range(_move_first[e], _move_first[e] + _move_count[e]):
			var boundary := _move_boundary[i]
			if move_exclusions[2 * i + 1] >= s and (boundary == 0 or boundary == lane or boundary == lane + 1):
				return Vector2(maxf(0.0, move_exclusions[2 * i] - s), _move_type[i])
	return Vector2(INF, Restriction.NONE)


## A staged crossing keeps clear of mapped crossings and approaches, including on an empty zebra.
func crossing_site_clear(e: int, s: float, margin: float) -> bool:
	if _move_first.is_empty():
		return true
	warm_road_rules(e)
	for i in range(_move_first[e], _move_first[e] + _move_count[e]):
		if move_exclusions[2 * i] > s + margin:
			break
		if move_exclusions[2 * i + 1] >= s - margin and _move_type[i] != Restriction.SOLID_BOUNDARY:
			return false
	return true


## Verified landing lane on next_edge for a lane ending at a reduction, or -1 if unknown.
func merge_target(e: int, lane: int, next_edge: int) -> int:
	if e < 0 or e >= _move_first.size() or lane < 0 or lane >= e_lanes[e] or next_edge < 0 or next_edge >= e_a.size():
		return -1
	if _move_first[e] < 0:
		_build_edge_road_rules(e)
	var key := Vector2i(e, next_edge)
	if not merge_links.has(key):
		return -1
	var landings: PackedInt32Array = merge_links[key]
	return landings[lane]


## Inclusive metres along e of a verified opposing corridor containing s, or (-1, -1).
## A caller still needs to keep its entire sweep within the returned interval and check traffic.
func opposing_interval(e: int, s: float) -> Vector2:
	var span: Vector2 = opp_pass.get(e, NO_OPPOSING_INTERVAL)
	if span != NO_OPPOSING_INTERVAL and s >= span.x and s <= span.y and _opposing_width_ok(e):
		return span
	return NO_OPPOSING_INTERVAL


## A width and structure screen only. Even an edge that passes needs surveyed geometry.
func _opposing_width_ok(e: int) -> bool:
	if e < 0 or e >= e_reverse.size():
		return false
	var rev := e_reverse[e]
	return rev >= 0 and rev != e and _opposing_side_ok(e) and _opposing_side_ok(rev)


func _opposing_side_ok(e: int) -> bool:
	return e_lanes[e] == 1 and e_lw[e] >= OPPOSING_MIN_WIDTH and e_bridge[e] == 0 \
			and e_dk[e] < 0 and e_tn[e] < 0 and e_access[e] == 0 and e_cf[e] == 0 \
			and e_shut[e] == INF and e_open[e] == -INF


## The game has its graph: drop the city's lists it was made from. Everything in them has a packed copy
## here and nothing in the game reads them again (about 6 MB of small dictionaries, 2026-12-27).
static func let_go(city: Dictionary) -> void:
	city.erase("graph")
	city.erase("road_rule_marks")


## Reserve per-edge slots for the cache without computing exclusions or merges.
func _init_road_cache(edges: Array) -> void:
	_move_first.resize(edges.size())
	_move_first.fill(-1)
	_move_count.resize(edges.size())
	_approach_kind.resize(edges.size())
	for e in edges.size():
		var edge: Dictionary = edges[e]
		bus_mask.append(int(edge.get("bm", 0)))
		if e_cf[e] == 0:
			var width := e_lw[e]
			var left := e_off0[e]
			_road_reach = maxf(_road_reach, maxf(absf(left), absf(left + width * (e_lanes[e] - 1))) + width * 0.5)


## Bucket source features by level and cell. The worker owns the index until it returns.
static func _index_road_features(city: Dictionary) -> RoadRuleIndex:
	var index := RoadRuleIndex.new()
	for path in city.get("paths", []):
		var kind: String = path["k"]
		if kind == "foot":
			continue
		if kind == "zebra":
			_index_road_feature(index, path, Restriction.ZEBRA, float(path.get("w", 0.0)) * 0.5)
		elif kind == "cyclecross":
			_index_road_feature(index, path, Restriction.CYCLE_CROSSING, float(path.get("w", 0.0)) * 0.5)
	for mark in city.get("road_rule_marks", city.get("markings", [])):
		var kind: Restriction = MARK_RESTRICTION.get(mark["k"], Restriction.NONE)
		if kind != Restriction.NONE:
			_index_road_feature(index, mark, kind, 0.0)
	return index


static func _index_road_feature(index: RoadRuleIndex, feature: Dictionary, kind: Restriction, half_width: float) -> void:
	var p: Variant = feature["p"]
	var point_count: int = p.size()
	if point_count < 4:
		return
	var x0: float = p[0]
	var z0: float = p[1]
	var x1: float = p[2]
	var z1: float = p[3]
	var min_x := minf(x0, x1)
	var min_z := minf(z0, z1)
	var max_x := maxf(x0, x1)
	var max_z := maxf(z0, z1)
	for i in range(4, point_count - 1, 2):
		var x: float = p[i]
		var z: float = p[i + 1]
		min_x = minf(min_x, x)
		min_z = minf(min_z, z)
		max_x = maxf(max_x, x)
		max_z = maxf(max_z, z)
	var deck := int(feature.get("dk", -1))
	var tunnel := int(feature.get("tn", -1))
	var id := index.geometry.size()
	index.geometry.append(p)
	index.kinds.append(kind)
	index.widths.append(half_width)
	# Cover rounding at cell boundaries when the feature is later projected in float32.
	var margin := half_width + 0.001
	var from_z := floori((min_z - margin) / ROAD_RULE_CELL)
	var to_z := floori((max_z + margin) / ROAD_RULE_CELL) + 1
	for x in range(floori((min_x - margin) / ROAD_RULE_CELL), floori((max_x + margin) / ROAD_RULE_CELL) + 1):
		for z in range(from_z, to_z):
			var key := Vector3i((x + 512) * 1024 + z + 512, deck, tunnel)
			if not index.cells.has(key):
				index.cells[key] = PackedInt32Array()
			index.cells[key].append(id)


static func _road_cell_rect(lo: Vector2, hi: Vector2, margin: float) -> Rect2i:
	var padding := Vector2.ONE * margin
	var first := Vector2i(((lo - padding) / CELL).floor())
	var last := Vector2i(((hi + padding) / CELL).floor())
	return Rect2i(first, last - first + Vector2i.ONE)


func _road_radius(e: int) -> float:
	return maxf(absf(e_off0[e]), absf(lane_offset(e, e_lanes[e] - 1))) + e_lw[e] * 0.5


func _road_bounds(e: int) -> Rect2:
	var first := e_first[e]
	var bounds := Rect2(pts[first], Vector2.ZERO)
	for i in range(first + 1, first + e_count[e]):
		bounds = bounds.expand(pts[i])
	return bounds.grow(_road_radius(e) + SOLID_TOL)


## Count distinct neighboring roads, collapsing opposite directions on the same leg.
func road_degree(n: int) -> int:
	var legs: Dictionary[int, bool] = {}
	for e in node_in[n]:
		legs[e_a[e]] = true
	for e in node_out[n]:
		legs[e_b[e]] = true
	return legs.size()


func _road_junction(n: int) -> bool:
	return road_degree(n) > 2


func _add_edge_rules(e: int, rules: Array, start_junction: bool, end_junction: bool) -> void:
	var start := e_s0[e] + JUNCTION_PAD * int(start_junction)
	var end := e_s1[e] - JUNCTION_PAD * int(end_junction)
	_add_rule(rules, e, 0.0, start, Restriction.JUNCTION_APPROACH)
	_add_rule(rules, e, end, e_len[e], Restriction.JUNCTION_APPROACH)
	_approach_kind[e] = int(end_junction)
	for i in range(0, e_stops[e].size(), 3):
		var s := e_stops[e][i]
		var controller := int(e_stops[e][i + 1])
		if s >= e_len[e] - APPROACH_SIGNAL_REACH and controller >= 0 and controller < ctrl_groups.size() \
				and ctrl_groups[controller] > 1:
			_approach_kind[e] = 2
		_add_rule(rules, e, s - STOP_PAD, s + STOP_PAD, Restriction.STOP_LINE)


## Resolve one edge and cache both tables. The graph owns the source index and the cache.
func _build_edge_road_rules(e: int) -> void:
	var rules: Array[Vector4] = []
	if e_cf[e] == 0:
		_add_edge_rules(e, rules, _road_junction(e_a[e]), _road_junction(e_b[e]))
		if (e_tn[e] < 0 or TUNNELS_DRIVEN) and (e_bridge[e] == 0 or e_dk[e] >= 0):
			_project_edge_features(e, rules)
		_build_merge_links(e)
	_pack_edge_move_rules(e, rules)


func _project_edge_features(e: int, rules: Array[Vector4]) -> void:
	var cells := _edge_cells(e)
	var bounds := _road_bounds(e)
	var seen: Dictionary[int, bool] = {}
	var end := bounds.end
	for x in range(floori(bounds.position.x / ROAD_RULE_CELL), floori(end.x / ROAD_RULE_CELL) + 1):
		for z in range(floori(bounds.position.y / ROAD_RULE_CELL), floori(end.y / ROAD_RULE_CELL) + 1):
			var key := Vector3i((x + 512) * 1024 + z + 512, e_dk[e], e_tn[e])
			if not _road_index.cells.has(key):
				continue
			var ids: PackedInt32Array = _road_index.cells[key]
			for id in ids:
				if not seen.has(id):
					seen[id] = true
					_project_edge_feature(e, id, bounds, cells, rules)


func _project_edge_feature(e: int, id: int, bounds: Rect2, cells: Dictionary[int, bool], rules: Array[Vector4]) -> void:
	var kind := _road_index.kinds[id] as Restriction
	if kind == Restriction.SOLID_BOUNDARY and e_lanes[e] < 2:
		return
	var p: Variant = _road_index.geometry[id]
	var half_width := _road_index.widths[id]
	for i in range(0, p.size() - 3, 2):
		var a := Vector2(p[i], p[i + 1])
		var b := Vector2(p[i + 2], p[i + 3])
		if a == b:
			continue
		var lo := a.min(b)
		var hi := a.max(b)
		if bounds.intersects(Rect2(lo, hi - lo).grow(half_width), true) and _feature_segment_near_edge(lo, hi, half_width, cells):
			_project_rule_on_edge(e, a, b, kind, half_width, rules)


## Whole-feature buckets are conservative. Use the original per-segment cell test at projection.
func _feature_segment_near_edge(lo: Vector2, hi: Vector2, half_width: float, edge_cells: Dictionary[int, bool]) -> bool:
	var cells := _road_cell_rect(lo, hi, _road_reach + half_width + SOLID_TOL)
	for x in range(cells.position.x, cells.end.x):
		for z in range(cells.position.y, cells.end.y):
			if edge_cells.has((x + 512) * 1024 + z + 512):
				return true
	return false


## Check-only reference: project features onto all edges using the original eager walk.
func _build_road_rules_eager(edges: Array, city: Dictionary) -> void:
	var junctions := PackedByteArray()
	junctions.resize(node_pos.size())
	for n in node_pos.size():
		junctions[n] = int(_road_junction(n))
	var pending: Array[Array] = []
	var edge_bounds: Array[Rect2] = []
	edge_bounds.resize(edges.size())
	_move_first.resize(edges.size())
	_move_count.resize(edges.size())
	_approach_kind.resize(edges.size())
	var reach := 0.0
	for e in edges.size():
		var edge: Dictionary = edges[e]
		bus_mask.append(int(edge.get("bm", 0)))
		var rules: Array[Vector4] = []
		pending.append(rules)
		if e_cf[e] != 0:
			continue
		_add_edge_rules(e, rules, bool(junctions[e_a[e]]), bool(junctions[e_b[e]]))
		edge_bounds[e] = _road_bounds(e)
		reach = maxf(reach, _road_radius(e))
		_build_merge_links(e)
	var seen := PackedInt32Array()
	seen.resize(edges.size())
	var stamp := 0
	for path: Dictionary in city.get("paths", []):
		match path["k"]:
			"zebra":
				stamp = _project_rule(path, Restriction.ZEBRA, reach, edge_bounds, pending, seen, stamp)
			"cyclecross":
				stamp = _project_rule(path, Restriction.CYCLE_CROSSING, reach, edge_bounds, pending, seen, stamp)
	for mark: Dictionary in city.get("road_rule_marks", city.get("markings", [])):
		match mark["k"]:
			"solid", "bus", "centre":
				stamp = _project_rule(mark, Restriction.SOLID_BOUNDARY, reach, edge_bounds, pending, seen, stamp)
			"stop":
				stamp = _project_rule(mark, Restriction.STOP_LINE, reach, edge_bounds, pending, seen, stamp)
	for e in pending.size():
		_pack_edge_move_rules(e, pending[e])


func _add_rule(rules: Array, e: int, start: float, end: float, kind: Restriction, boundary := 0) -> void:
	if start <= e_len[e] and end >= 0.0:
		rules.append(Vector4(maxf(start, 0.0), minf(end, e_len[e]), kind, boundary))


## Match final paint against the directed edge's carriageway on the same mapped level.
func _project_rule(feature: Dictionary, kind: Restriction, reach: float, edge_bounds: Array[Rect2],
		pending: Array[Array], seen: PackedInt32Array, stamp: int) -> int:
	var p: Variant = feature["p"]
	var deck := int(feature.get("dk", -1))
	var tunnel := int(feature.get("tn", -1))
	var transverse := kind != Restriction.SOLID_BOUNDARY
	var crossing := kind == Restriction.ZEBRA or kind == Restriction.CYCLE_CROSSING
	var half_width := float(feature.get("w", 0.0)) * 0.5 if crossing else 0.0
	var search := Vector2.ONE * (reach + half_width + SOLID_TOL)
	for i in range(0, p.size() - 3, 2):
		var a := Vector2(p[i], p[i + 1])
		var b := Vector2(p[i + 2], p[i + 3])
		if a == b:
			continue
		stamp += 1
		var from := a.min(b)
		var to := a.max(b)
		var bounds := Rect2(from, to - from).grow(half_width)
		var lo := ((from - search) / CELL).floor()
		var hi := ((to + search) / CELL).floor()
		for x in range(int(lo.x), int(hi.x) + 1):
			for z in range(int(lo.y), int(hi.y) + 1):
				var key := (x + 512) * 1024 + z + 512
				if not grid.has(key):
					continue
				var candidates: PackedInt32Array = grid[key]
				for e in candidates:
					if seen[e] == stamp:
						continue
					seen[e] = stamp
					if not edge_bounds[e].intersects(bounds, true) or e_dk[e] != deck or e_tn[e] != tunnel \
							or (e_bridge[e] != 0 and deck < 0) \
							or (not transverse and e_lanes[e] < 2):
						continue
					_project_rule_on_edge(e, a, b, kind, half_width, pending[e])
	return stamp


func _project_rule_on_edge(e: int, a: Vector2, b: Vector2, kind: Restriction, half_width: float, rules: Array) -> void:
	var first := e_first[e]
	var left := e_off0[e] - e_lw[e] * 0.5
	var right := left + e_lw[e] * e_lanes[e]
	var solid := kind == Restriction.SOLID_BOUNDARY
	var pad := 0.0 if solid else STOP_PAD if kind == Restriction.STOP_LINE else CROSSING_PAD + half_width
	var feature_dir := (b - a).normalized()
	for i in range(first, first + e_count[e] - 1):
		var start := pts[i]
		var length := cum[i + 1] - cum[i]
		if length <= 0.001:
			continue
		var dir := (pts[i + 1] - start).normalized()
		var alignment := absf(dir.dot(feature_dir))
		if (solid and alignment < 0.8) or (not solid and alignment > 0.94):
			continue
		var along := Vector2((a - start).dot(dir), (b - start).dot(dir))
		var span := _strip_span(along, -half_width, length + half_width)
		if span.x > span.y:
			continue
		var across := Vector2(dir.cross(a - start), dir.cross(b - start))
		if solid:
			# Match paint between the two lane centres even if a final road fix shifted the line.
			for boundary in range(1, e_lanes[e]):
				var off := lane_offset(e, boundary)
				var stripe := _strip_span(across, off - e_lw[e] - SOLID_TOL, off + SOLID_TOL)
				_project_rule_span(rules, e, cum[i], length, along, span, stripe, kind, pad, boundary)
		else:
			_project_rule_span(rules, e, cum[i], length, along, span, _strip_span(across, left - half_width, right + half_width),
					kind, pad, 0)


## Parametric range of a line inside a slab, clamped to the line's two ends.
static func _strip_span(ends: Vector2, low: float, high: float) -> Vector2:
	var delta := ends.y - ends.x
	if absf(delta) < 0.0001:
		return Vector2(0.0, 1.0) if ends.x >= low and ends.x <= high else Vector2(1.0, 0.0)
	var a := (low - ends.x) / delta
	var b := (high - ends.x) / delta
	return Vector2(maxf(0.0, minf(a, b)), minf(1.0, maxf(a, b)))


func _project_rule_span(rules: Array, e: int, base: float, length: float, along: Vector2, s_span: Vector2,
		t_span: Vector2, kind: Restriction, pad: float, boundary: int) -> void:
	var t0 := maxf(s_span.x, t_span.x)
	var t1 := minf(s_span.y, t_span.y)
	if t0 <= t1:
		var x := lerpf(along.x, along.y, t0)
		var y := lerpf(along.x, along.y, t1)
		_add_rule(rules, e, base + clampf(minf(x, y), 0.0, length) - pad,
				base + clampf(maxf(x, y), 0.0, length) + pad, kind, boundary)


func _pack_edge_move_rules(e: int, rules: Array) -> void:
	var first := _move_type.size()
	var previous: Dictionary[Vector2i, int] = {}
	rules.sort_custom(func(a: Vector4, b: Vector4) -> bool:
		return a.x < b.x if a.x != b.x else Vector2i(int(a.z), int(a.w)) < Vector2i(int(b.z), int(b.w)))
	for rule: Vector4 in rules:
		var key := Vector2i(int(rule.z), int(rule.w))
		var last: int = previous.get(key, -1)
		if last >= 0 and move_exclusions[2 * last + 1] >= rule.x:
			move_exclusions[2 * last + 1] = maxf(move_exclusions[2 * last + 1], rule.y)
		else:
			previous[key] = _move_type.size()
			move_exclusions.append(rule.x)
			move_exclusions.append(rule.y)
			_move_type.append(int(rule.z))
			_move_boundary.append(int(rule.w))
	_move_count[e] = _move_type.size() - first
	_move_first[e] = first
	for i in range(first, _move_type.size()):
		if _move_type[i] != Restriction.SOLID_BOUNDARY or move_exclusions[2 * i + 1] < e_s1[e] - APPROACH_PAINT_JOIN:
			continue
		var key := Vector2i(e, _move_boundary[i])
		_approach_paint[key] = minf(_approach_paint.get(key, INF), move_exclusions[2 * i])


## A unique straight continuation on the same mapped road and level. Within that continuation,
## a lane ends only where its existing landing has an unambiguously aligned surviving lane.
func _build_merge_links(e: int) -> void:
	if e_lanes[e] < 2 or e_name[e].is_empty() or e_access[e] != 0 or e_shut[e] < INF:
		return
	var next := -1
	var heading := direction(e, e_s1[e])
	for f in node_out[e_b[e]]:
		if f == e_reverse[e] or e_bridge[e] != e_bridge[f] or e_dk[e] != e_dk[f] or e_tn[e] != e_tn[f] \
				or absf(heading.angle_to(direction(f, e_s0[f]))) >= 0.25:
			continue
		if next >= 0:
			return
		next = f
	if next < 0 or e_lanes[next] >= e_lanes[e] or e_name[next] != e_name[e] or e_access[next] != 0 \
			or e_open[next] > -INF or (e_bridge[e] != 0 and e_dk[e] < 0):
		return
	var landings := PackedInt32Array()
	landings.resize(e_lanes[e])
	landings.fill(-1)
	var have_merge := false
	var tol := 0.4 * minf(e_lw[e], e_lw[next])
	for lane in e_lanes[e]:
		if not lane_allows(e, lane, next):
			continue
		var j := next_lane(e, lane, next)
		var target := point_at(next, 0.0, lane_offset(next, j))
		var from := point_at(e, e_len[e], lane_offset(e, lane))
		for other in range(maxi(0, lane - 1), mini(e_lanes[e], lane + 2)):
			if other == lane or not lane_allows(e, other, next) or next_lane(e, other, next) != j:
				continue
			var kept := point_at(e, e_len[e], lane_offset(e, other))
			if kept.distance_to(target) <= tol and from.distance_to(target) > tol:
				landings[lane] = j
				have_merge = true
				break
	if have_merge:
		merge_links[Vector2i(e, next)] = landings


# --- traffic lights ---------------------------------------------------------------

## GREEN, AMBER, RED or RED_AMBER for one approach group of a controller.
func light(c: int, group: int) -> int:
	var t := fposmod(clock + ctrl_offset[c], CYCLE if ctrl_groups[c] > 1 else PED_CYCLE)
	if ctrl_groups[c] <= 1:
		if t < PED_GREEN:
			return GREEN
		if t < PED_GREEN + AMBER_TIME:
			return AMBER
		return RED_AMBER if t > PED_CYCLE - 1.0 else RED
	var half := GREEN_TIME + AMBER_TIME + CLEAR_TIME
	if group == 1:
		t = fposmod(t - half, CYCLE)
	if t < GREEN_TIME:
		return GREEN
	if t < GREEN_TIME + AMBER_TIME:
		return AMBER
	return RED_AMBER if t > CYCLE - 1.0 else RED


# --- routing ----------------------------------------------------------------------

## The frontier for a reverse distance search that can span several frames.
class DistanceSearch:
	var dist := PackedFloat32Array()
	var heap_d := PackedFloat32Array([0.0])
	var heap_n := PackedInt32Array()
	var max_cost: float
	var portals: bool
	var extra_in: Dictionary
	var shut: Dictionary


## Shortest driving distance from every node to `target` (INF where it can't be
## reached): Dijkstra over the reversed edges with a small binary heap. Loop 3g-1: with
## `max_cost` the search stops there (a police chaser's 800 m: a few hundred nodes, not the
## whole graph); nodes further away are INF or an upper bound, and the driver heads for its
## `goal` at junctions the route doesn't reach (traffic.gd _choose_next).
## Beta values (2026-11-04): `portals` false leaves the off-map links out: the player's car can't
## drive them (the edge roadworks close every road out), so the player's own routes skip them.
## Street races R3 (2026-11-05): `extra_in` adds links into a node, {node: [from, cost, from, cost...]}
## (a racer's shortcuts, race_cuts.gd), searched like the portals.
## The racer AI rebuild, step 3 (2026-11-10): `shut` ({edge: anything}) leaves blocked roads and
## any portal using them out of this driver's metres.
func distances_to(target: int, max_cost := INF, portals := true, extra_in := {}, shut := {}) -> PackedFloat32Array:
	var search := distance_search(target, max_cost, portals, extra_in, shut)
	distance_step(search, -1)
	return search.dist


## Start a search without settling any nodes. Its exclusions are a snapshot for this search.
func distance_search(target: int, max_cost: float, portals: bool, extra_in: Dictionary, shut: Dictionary) -> DistanceSearch:
	var search := DistanceSearch.new()
	search.dist.resize(node_pos.size())
	search.dist.fill(INF)
	search.dist[target] = 0.0
	search.heap_n.append(target)
	search.max_cost = max_cost
	search.portals = portals
	search.extra_in = extra_in
	search.shut = shut.duplicate()
	for e in closed:
		search.shut[e] = true
	return search


## Pop at most `budget` entries, including stale heap entries. A negative budget runs to completion.
func distance_step(search: DistanceSearch, budget: int) -> bool:
	# Take the arrays out of the search while this slice works on them: a packed array shared
	# by two references is copied whole on its first write (~80 KB of dist every slice).
	var dist := search.dist
	var heap_d := search.heap_d
	var heap_n := search.heap_n
	search.dist = PackedFloat32Array()
	search.heap_d = PackedFloat32Array()
	search.heap_n = PackedInt32Array()
	var shut := search.shut
	var extra_in := search.extra_in
	var closed := not shut.is_empty()
	while not heap_n.is_empty():
		if budget == 0:
			search.dist = dist
			search.heap_d = heap_d
			search.heap_n = heap_n
			return false
		budget -= 1
		var d := heap_d[0]
		var n := heap_n[0]
		_heap_pop(heap_d, heap_n)
		if d > dist[n]:
			continue
		if d > search.max_cost:
			break
		for e in node_in[n]:
			if closed and shut.has(e):
				continue
			var m := e_a[e]
			var nd := d + e_len[e]
			if nd < dist[m]:
				dist[m] = nd
				_heap_push(heap_d, heap_n, nd, m)
		if extra_in.has(n):
			var cuts: PackedFloat32Array = extra_in[n]
			for k in range(0, cuts.size(), 2):
				var m := int(cuts[k])
				var nd := d + cuts[k + 1]
				if nd < dist[m]:
					dist[m] = nd
					_heap_push(heap_d, heap_n, nd, m)
		if not search.portals:
			continue
		for i in _portal_in[n]:
			var from := portal_from[i]
			if closed and (shut.has(from) or shut.has(portal_to[i])):
				continue
			var m := e_b[from]
			var nd := d + portal_cost[i]
			if nd < dist[m]:
				dist[m] = nd
				_heap_push(heap_d, heap_n, nd, m)
	search.dist = dist
	search.heap_d = heap_d
	search.heap_n = heap_n
	return true


## Shortest driving distance from `source` to every node (INF where it can't be
## reached): the side jobs measure their trips with it.
## (`portals` false: without the off-map links, see distances_to.)
func distances_from(source: int, portals := true) -> PackedFloat32Array:
	var dist := PackedFloat32Array()
	dist.resize(node_pos.size())
	dist.fill(INF)
	dist[source] = 0.0
	var heap_d := PackedFloat32Array([0.0])
	var heap_n := PackedInt32Array([source])
	while not heap_n.is_empty():
		var d := heap_d[0]
		var n := heap_n[0]
		_heap_pop(heap_d, heap_n)
		if d > dist[n]:
			continue
		for e in node_out[n]:
			var m := e_b[e]
			var nd := d + e_len[e]
			if nd < dist[m]:
				dist[m] = nd
				_heap_push(heap_d, heap_n, nd, m)
		if not portals:
			continue
		var links := _portal_out[n]
		for k in range(0, links.size(), 2):
			var m := int(links[k])
			var nd := d + links[k + 1]
			if nd < dist[m]:
				dist[m] = nd
				_heap_push(heap_d, heap_n, nd, m)
	return dist


## Driving distance from lane point (e1, s1) to lane point (e2, s2), given
## distances_from(e_b[e1]).
func trip(from_end: PackedFloat32Array, e1: int, s1: float, e2: int, s2: float) -> float:
	if e1 == e2 and s2 >= s1:
		return s2 - s1
	return (e_len[e1] - s1) + from_end[e_a[e2]] + s2


func _heap_push(hd: PackedFloat32Array, hn: PackedInt32Array, d: float, n: int) -> void:
	hd.append(d)
	hn.append(n)
	var i := hd.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if hd[p] <= hd[i]:
			break
		var td := hd[p]
		hd[p] = hd[i]
		hd[i] = td
		var tn := hn[p]
		hn[p] = hn[i]
		hn[i] = tn
		i = p


func _heap_pop(hd: PackedFloat32Array, hn: PackedInt32Array) -> void:
	var last := hd.size() - 1
	hd[0] = hd[last]
	hn[0] = hn[last]
	hd.resize(last)
	hn.resize(last)
	var i := 0
	while true:
		var l := i * 2 + 1
		var r := l + 1
		var m := i
		if l < last and hd[l] < hd[m]:
			m = l
		if r < last and hd[r] < hd[m]:
			m = r
		if m == i:
			break
		var td := hd[m]
		hd[m] = hd[i]
		hd[i] = td
		var tn := hn[m]
		hn[m] = hn[i]
		hn[i] = tn
		i = m


## Distance left to the target from a point s along edge e, given distances_to().
func remaining(dist: PackedFloat32Array, e: int, s: float) -> float:
	return (e_len[e] - s) + dist[e_b[e]]


## The connected graph node nearest to p. PT-63: never a node inside the access lanes
## (node_access) unless `access_ok`: the town's drivers aim for the town's roads.
func nearest_node(p: Vector2, scc_only := true, access_ok := false) -> int:
	var best := -1
	var best_d := INF
	for n in node_pos.size():
		if scc_only and node_scc[n] == 0:
			continue
		if not access_ok and node_access[n] == 1:
			continue
		var d := node_pos[n].distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = n
	return best
