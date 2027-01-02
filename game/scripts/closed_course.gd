extends RefCounted
## One closed race course on the lane graph (F 2026-12-20, "races like NFS Underground 2, the city
## closed off by barriers"; the plan of 2026-12-22, phase 0): a loop of the town's real streets with
## every side street shut. Read from data/closed_courses.json by map points, so a re-bake that
## renumbers the graph keeps the course.
##
## It answers, with no scene and no traffic: the loop's lanes in order (`edges`), the streets to shut
## (`shut`: every way off it and every way onto it, the oncoming side of a two-way street with them),
## where the barrier lines stand (`barriers`), how far round the lap a point is (`along`), and which
## gate comes next with how many metres to go (`left`). One ruler for the player, the rivals and, later,
## a ghost or a player on another phone: who drives a car is nobody's business here.
##
## Draws nothing: closed_course_scene.gd does. closed_race.gd runs a race on it.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const DATA := "res://data/closed_courses.json"
## The barrier lines of the courses with `rails` (tools/bake_course_rails.gd).
const RAILS := "res://data/closed_rails.json"

## A map point of the data is this near its junction (m), or the map has changed under the course.
const ANCHOR := 12.0
## A gate counts within this many metres of its junction: wide enough for the outer lane of an avenue's
## corner, too narrow to be taken from the next street.
const GATE_R := 30.0
## A barrier line keeps this far off the loop's own carriageway (m), more at a corner, where a car comes
## out wide; it is looked for along the side street no further than BARRIER_FAR.
const BARRIER_OFF := 3.0
const CORNER_OFF := 8.0
const CORNER_NEAR := 30.0
const BARRIER_FAR := 45.0
## The barrier line runs this far past the side street's outer lanes (m).
const BARRIER_OVER := 0.8
## Behind the gate it aims at by no more than this share of a lap, a car has overshot it, not a lap to go.
const OVERSHOT := 0.2

var graph: LaneGraph
var id := ""
var version := 0
var name: Array = ["", ""]
var laps := 1
## The lap in metres (the lanes' centrelines).
var length := 0.0
## The loop's lanes from the line round to the line, and each one's metres from the line at its start.
var edges := PackedInt32Array()
var starts := PackedFloat32Array()
## The junctions of the line and of the gates, and the gates' metres from the line.
var line_node := -1
var gate_nodes := PackedInt32Array()
var gate_at := PackedFloat32Array()
## The lanes to shut while the course is on.
var shut := PackedInt32Array()
## [{at: Vector2, out: Vector2 (off the loop), half: float (m each side), y: float, edge: int}]
var barriers: Array[Dictionary] = []
## The barrier lines along the two sides of the road, closed, the way the lap is driven (empty: the
## course is shut by a line across each side street alone).
var rail_left := PackedVector2Array()
var rail_right := PackedVector2Array()
## The camera the race is driven in (follow_camera.gd VIEW_*; -1: the player's own), and whether the
## town's traffic is on the course.
var view := -1
var town := true
## Nobody walks or stands about by the course while it is shut, and its kerbs don't brake (between rails; a rally stage).
var quiet := false
## A way from a start to a finish, not a lap (rally_stage.gd).
var open_way := false
## Who races there (race_cast.gd ids), the front of the grid first.
var field: Array = []
## Why the course could not be laid ("" when it is good).
var error := ""

var _where: Dictionary[int, int] = {}


static func table() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return parsed["courses"] if parsed is Dictionary and (parsed as Dictionary).has("courses") else []


## The course `course_id` on `lane_graph`; look at `error` before using it.
static func load_course(lane_graph: LaneGraph, course_id: String) -> RefCounted:
	for row: Dictionary in table():
		if str(row["id"]) == course_id:
			var c := new()
			c._lay(lane_graph, row)
			return c
	var none := new()
	none.error = "no course %s" % course_id
	return none


func _lay(lane_graph: LaneGraph, row: Dictionary) -> void:
	graph = lane_graph
	id = str(row["id"])
	version = int(row["version"])
	name = row["name"]
	laps = int(row["laps"])
	view = int(row.get("view", -1))
	town = bool(row.get("town", true))
	field = row.get("field", [])
	line_node = _anchor(row["line"])
	for g: Array in row["gates"]:
		gate_nodes.append(_anchor(g))
	if line_node < 0 or -1 in gate_nodes:
		error = "%s: a point of the course is on no junction" % id
		return
	var from := line_node
	for to: int in gate_nodes + PackedInt32Array([line_node]):
		if not _run(from, to):
			error = "%s: no way from junction %d to %d" % [id, from, to]
			return
		if to != line_node:
			gate_at.append(length)
		from = to
	_close()
	if bool(row.get("rails", false)):
		_read_rails()


func _read_rails() -> void:
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(RAILS)) if FileAccess.file_exists(RAILS) else null
	var mine: Variant = (all as Dictionary).get(id) if all is Dictionary else null
	if not mine is Dictionary or int((mine as Dictionary).get("version", -1)) != version:
		return
	rail_left = _points(mine["left"])
	rail_right = _points(mine["right"])
	quiet = true


static func _points(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out


## The middle of the road along the course, a point every `step` m or so: [[at: Vector2, half the road's
## width there (m)], ...]. Both ways of a two-way street are the road; through a junction it bends as a
## car does. The rails stand along it.
func driven(step: float) -> Array:
	var way: Array = []
	for i in edges.size():
		var e := edges[i]
		var road := road_span(e)
		var mid := (road.x + road.y) * 0.5
		var half := (road.y - road.x) * 0.5
		var from := graph.e_s0[e]
		var to := graph.e_s1[e]
		var n := maxi(1, roundi((to - from) / step))
		for k in n + 1:
			var s := lerpf(from, to, float(k) / n)
			way.append([graph.point_at(e, s, mid), half])
		if open_way and i == edges.size() - 1:
			break
		# On to the next street: a curve that leaves in this one's direction and comes in in that one's.
		var f := edges[(i + 1) % edges.size()]
		var next := road_span(f)
		var a: Vector2 = way[-1][0]
		var b := graph.point_at(f, graph.e_s0[f], (next.x + next.y) * 0.5)
		var pull := a.distance_to(b) * 0.4
		var c := a + graph.direction(e, to - 0.1) * pull
		var d := b - graph.direction(f, graph.e_s0[f] + 0.1) * pull
		var gap := maxi(1, roundi(a.distance_to(b) / step))
		for k in range(1, gap):
			var t := float(k) / gap
			way.append([a.bezier_interpolate(c, d, b, t), lerpf(half, (next.y - next.x) * 0.5, t)])
	return way


func _anchor(p: Array) -> int:
	var at := Vector2(float(p[0]), float(p[1]))
	var n := graph.nearest_node(at)
	return n if n >= 0 and graph.node_pos[n].distance_to(at) <= ANCHOR else -1


## The shortest way on from junction `from` to `to`, its lanes added to the loop.
func _run(from: int, to: int) -> bool:
	var dist := graph.distances_to(to, INF, false)
	var n := from
	while n != to:
		var best := -1
		var least := INF
		for e in graph.node_out[n]:
			var d := graph.e_len[e] + dist[graph.e_b[e]]
			if d < least:
				least = d
				best = e
		if best < 0 or _where.has(best):
			return false
		_where[best] = edges.size()
		edges.append(best)
		starts.append(length)
		length += graph.e_len[best]
		n = graph.e_b[best]
	return true


## The ways off the course and onto it, and a barrier line across each side street.
func _close() -> void:
	var junctions: Dictionary[int, bool] = {}
	for e in edges:
		junctions[graph.e_a[e]] = true
		junctions[graph.e_b[e]] = true
	var seen: Dictionary[int, bool] = {}
	for n: int in junctions:
		for f: int in graph.node_out[n] + graph.node_in[n]:
			if not _where.has(f):
				seen[f] = true
	shut = PackedInt32Array(seen.keys())
	shut.sort()
	var done: Dictionary[int, bool] = {}
	for f in shut:
		var r := graph.e_reverse[f]
		if done.has(f) or (r >= 0 and _where.has(r)):
			continue  # the other half of a street already barred, or the loop's own oncoming side
		done[f] = true
		if r >= 0:
			done[r] = true
		_bar(f, r if r >= 0 and seen.has(r) else -1, junctions.has(graph.e_a[f]))


## A barrier line across side street `f` (and its reverse `r` if any). `off` means `f` starts on the course.
func _bar(f: int, r: int, off: bool) -> void:
	var span := _span(f)
	if r >= 0:
		var back := _span(r)
		span = Vector2(minf(span.x, -back.y), maxf(span.y, -back.x))
	var half := (span.y - span.x) * 0.5 + BARRIER_OVER
	var mid := (span.x + span.y) * 0.5
	var far := minf(graph.e_len[f] - 1.0, BARRIER_FAR)
	var walked := minf(3.0, far)
	while walked < far and not _clear_of_loop(f, off, walked, mid, half):
		walked += 1.0
	var s := walked if off else graph.e_len[f] - walked
	var out := graph.direction(f, s) * (1.0 if off else -1.0)
	barriers.append({"at": graph.point_at(f, s, mid), "out": out, "half": half, "y": graph.height(f, s), "edge": f})


## The lanes' edges to the right of the centreline: (left, right) in metres.
func _span(e: int) -> Vector2:
	var w := graph.e_lw[e] * 0.5
	return Vector2(graph.lane_offset(e, 0) - w, graph.lane_offset(e, graph.e_lanes[e] - 1) + w)


## Both directions' lanes of street `e`: (left, right) of its centreline in metres.
func road_span(e: int) -> Vector2:
	var span := _span(e)
	var r := graph.e_reverse[e]
	if r < 0:
		return span
	var back := _span(r)
	return Vector2(minf(span.x, -back.y), maxf(span.y, -back.x))


func _clear_of_loop(f: int, off: bool, walked: float, mid: float, half: float) -> bool:
	var s := walked if off else graph.e_len[f] - walked
	var at := graph.point_at(f, s, mid)
	var d := graph.direction(f, s)
	var side := Vector2(-d.y, d.x) * half
	var room := BARRIER_OFF
	for n in gate_nodes:
		if at.distance_to(graph.node_pos[n]) < CORNER_NEAR:
			room = CORNER_OFF
	for p: Vector2 in [at - side, at, at + side]:
		if from_loop(p) < room:
			return false
	return true


## How far `p` stands outside the loop's carriageway (m; under 0 on it). A two-way street counts
## with its oncoming half, which is shut and free to race on.
func from_loop(p: Vector2) -> float:
	var hit := _nearest(p)
	var e: int = edges[hit[0]]
	var span := _span(e)
	return float(hit[2]) - maxf(absf(span.x), absf(span.y))


## [index in `edges`, metres along that lane's street, metres off its centreline] nearest to `p`.
func _nearest(p: Vector2) -> Array:
	var best := [0, 0.0, INF]
	for i in edges.size():
		var e := edges[i]
		var i0 := graph.e_first[e]
		for k in graph.e_count[e] - 1:
			var a := graph.pts[i0 + k]
			var ab := graph.pts[i0 + k + 1] - a
			var l2 := ab.length_squared()
			if l2 < 0.0001:
				continue
			var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			if d < best[2]:
				best = [i, graph.cum[i0 + k] + t * sqrt(l2), d]
	return best


## The metres from the line round the lap to the loop's point nearest to `p` (0 .. `length`).
func along(p: Vector2) -> float:
	var hit := _nearest(p)
	return minf(starts[hit[0]] + float(hit[1]), length)


## ... of a driver `s` metres along street `e` (at `p` when that is none of the loop's).
func along_on(e: int, s: float, p: Vector2) -> float:
	return starts[_where[e]] + s if _where.has(e) else along(p)


## The gates of the whole race and the finish: leg k ends at `leg_node(k)`.
func legs() -> int:
	return gate_nodes.size() * laps + 1


func leg_node(leg: int) -> int:
	return line_node if leg >= legs() - 1 else gate_nodes[leg % gate_nodes.size()]


## Metres from the start to the end of leg `leg`.
func leg_end(leg: int) -> float:
	if leg >= legs() - 1:
		return length * laps
	var n := gate_nodes.size()
	return length * (leg / n) + gate_at[leg % n]


## The lap (from 1) leg `leg` is driven on.
func lap_of(leg: int) -> int:
	return mini(leg / gate_nodes.size() + 1, laps)


## Metres of course left for a car aiming at the end of leg `leg`, `at` metres round its lap. Just
## past the gate it has not taken yet it has none left to it, never a whole lap.
func left(leg: int, at: float) -> float:
	var ahead := fposmod(leg_end(leg) - at, length)
	if ahead > length * (1.0 - OVERSHOT):
		ahead = 0.0
	return ahead + length * laps - leg_end(leg)


## A car at `p` is in the gate at the end of leg `leg`.
func in_gate(leg: int, p: Vector2) -> bool:
	return p.distance_to(graph.node_pos[leg_node(leg)]) < GATE_R


## The lane point `at` metres round the lap, in lane `lane` (from the left, held to the street's own):
## [edge, lane, s].
func spot(at: float, lane := 1) -> Array:
	var i := maxi(starts.bsearch(fposmod(at, length), false) - 1, 0)
	var e := edges[i]
	var s := clampf(fposmod(at, length) - starts[i], graph.e_s0[e] + 0.5, graph.e_s1[e] - 0.5)
	return [e, clampi(lane, 0, graph.e_lanes[e] - 1), s]


## A lane point's place on the ground and its heading (a node's yaw).
func pose(at: Array) -> Transform3D:
	var e: int = at[0]
	var s: float = at[2]
	var p := graph.point_at(e, s, graph.lane_offset(e, at[1]))
	var d := graph.direction(e, s)
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, graph.height(e, s), p.y))


## The grid behind the line, best place first: every place GRID_STEP m back of the one before, in
## alternate lanes (the outer two of the street).
const GRID_FRONT := 5.0
const GRID_STEP := 5.5

func grid(places: int) -> Array:
	var out: Array = []
	for k in places:
		var back := spot(-GRID_FRONT - k * GRID_STEP)
		back[1] = 0 if k % 2 == 0 else mini(1, graph.e_lanes[back[0]] - 1)
		out.append(back)
	return out



## The start line and the corner gates as frames across the street: [{at: Vector2, dir: Vector2 (the way
## driven), out: Vector2 (the way on after it), half: float, y: float}], the line first.
func frames() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for m: float in PackedFloat32Array([length]) + gate_at:
		var i := maxi(starts.bsearch(m, true) - 1, 0)
		var e := edges[i]
		var on := edges[(i + 1) % edges.size()]
		var span := _span(e)
		var s := graph.e_len[e]
		list.append({"at": graph.point_at(e, s, (span.x + span.y) * 0.5), "dir": graph.direction(e, s - 0.1),
				"out": graph.direction(on, graph.e_s0[on]), "half": (span.y - span.x) * 0.5, "y": graph.height(e, s)})
	return list
