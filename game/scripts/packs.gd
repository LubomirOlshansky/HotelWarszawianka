extends Node3D
## Packs (docs/design/packs.md, F's ask 2026-11-01): the city's sporty and caffeinated crowds.
##  - **Running clubs**: three parody clubs (`RUN_CLUBS`: TEMPO NA KAWĘ, KILOMETRY I KRUASANY,
##    NOGI Z MORDORU), 20-28 runners each, strung out in bunches of
##    one to seven, everyone in his own kit, out and back on a
##    footway route (A* over the footways and crossings between the club's points, Crowds.build_routes)
##    at ~3 m/s, in their hours (mornings, lunch, evenings; the Day look's Friday 14:00 has two);
##    KOLKA (city_life.gd, Wednesdays 19:00) stays the boulevards' own club.
##  - **Cycling packs**: two parody packs (`RIDE_CLUBS`: KARBONOWE KOLANA, WATY I LATTE), 10-14
##    road riders in twos, threes and alone on carbon road bikes (our own shapes: `roadie_mesh`), out and back on
##    the cycle paths at ~7 m/s, gear meme lines (WĄWÓZ, CEGŁA and SPECJAŁ bikes, the GARNEK watch,
##    the SZPAN app: parodies, docs/design/packs.md).
##  - **Coffee raves**: at the COFFEECHAIR cafés (Storefronts.CAFES), one a weekday (08:00-15:00,
##    14 dancers) and two at weekends (09:00-15:00, 24): a DJ booth on the pavement (a table, two
##    speakers, a lit KAWOWY RAVE board and a string of party lights), DJ Espresso behind it,
##    dancers bobbing round it (the legs' swing on, a bounce and a sway at 120 bpm).
##  - Lines (`run_club`, `peleton`, `coffee_rave` in data/dialogue.json): a pack or rave on screen
##    near the view speaks every 25-45 s; the car close behind a pack gets the `car` lines, a slow
##    car at a rave the DJ's `dj` lines; a club's name as a toast the first time the car meets it.
## Drawing: the runners one MultiMesh (the pedestrians' person mesh, a faster stride), the riders
## one (roadie_mesh, a four-shape family on the actor material), the dancers one, a booth mesh per
## rave venue shown only while it is on and near: +1 to +3 draw calls only near a pack or a rave,
## nothing far from them. No sun shadow, no collision (like the dawn crowd). The logic ticks at
## 2 Hz; the packs move at 15 Hz and the dancers at 10 Hz only while near the view. The rules are
## static functions (check_packs.gd runs them on synthetic clocks and the real map).

const Exposure := preload("res://scripts/street_exposure.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const FigureDetail := preload("res://scripts/figure_detail.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Crowds := preload("res://scripts/crowds.gd")
const CityLife := preload("res://scripts/city_life.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RouteTrack := preload("res://scripts/route_track.gd")

const TICK := 0.5
const MOVE_TICK := 1.0 / 15.0
const DANCE_TICK := 0.1
## A pack or a rave has figures drawn only while the view's focus is this near it (m).
const ACTIVE_R := 420.0
## Lines: a pack or rave within LINE_VIEW of the view's focus and on screen speaks every LINE_GAP s;
## the car within CAR_NEAR of a pack's tail (on the ground) gets a `car` line.
const LINE_VIEW := 140.0
const LINE_GAP := Vector2(25.0, 45.0)
const CAR_NEAR := 12.0
const RAVE_CAR := 25.0
const RAVE_KMH := 15.0
## The toast's reach: the car this near a pack's member the first time this session.
const MEET_R := 30.0
const FORCE_R := 300.0
## Phase changes have separate screen, moving-time and location locks.
const UNSEEN_SECONDS := 20.0
const REPEAT_SECONDS := 120.0
const REPEAT_METRES := 350.0
const ARRIVAL_MIN := 7
const ARRIVAL_MAX := 12
const ROAD_PREVIEW := ARRIVAL_MAX + 6
const PLAN_STEP := 2.0
const SPAN_CELL := 32.0
const SPAN_STEP := 4.0
const SPAN_REACH := 24.0
const ACTION_SECONDS := 4.0
const SIDE_MARGIN := 0.18
const RIVER_PREP := [11.0, 12.0]
const MORDOR_PREP := [10.75, 12.0]
enum ClubAction { WARMUP, COACH, WATTS }
const PERFORMANCE_TAGS := ["warmup", "coach", "watts"]
## The formation (F 2026-12-23: not one tight column): a leading bunch of LEAD in rows ROW m apart,
## the one that performs, and behind it bunches of BUNCH[] sizes in turn, GAP m between them. A row
## holds up to COLS abreast within SIDE m of the path's middle.
const LEAD := {"run": 6, "ride": 4}
const ROW := {"run": 1.25, "ride": 2.6}
const BUNCH := {"run": [1, 5, 2, 7, 3, 1, 4], "ride": [1, 3, 2, 1, 2]}
const GAP := {"run": Vector2(3.5, 8.0), "ride": Vector2(9.0, 14.0)}
const COLS := {"run": [-0.75, 0.0, 0.75], "ride": [-0.42, 0.42]}
const SIDE := {"run": 0.85, "ride": 0.5}
## Everyone behind the lead keeps his own pace: his bunch falls back and catches up by the first
## metres, he within it by the second, over DRIFT_S seconds (the least and the most).
const DRIFT := {"run": Vector2(1.0, 0.2), "ride": Vector2(3.0, 0.45)}
const DRIFT_S := Vector2(26.0, 48.0)
## The longest club, head to tail (m): the view's margin for a head whose tail may still be seen.
const LONGEST := 85.0
## The runners' legs swing faster than a walker's (actor.gdshader `walk`), the dancers' slower.
const RUN_STRIDE := 0.3
const DANCE_STRIDE := 0.1
## The dance: beats a second (120 bpm), the bounce (m) and the sway (rad).
const BEAT := 2.0
const BOUNCE := 0.13
const SWAY := 0.55
## A rave: dancers on a weekday and at a weekend, the strip along the pavement they dance in (m).
const RAVE_WEEK := 14
const RAVE_WEEKEND := 24
const RAVE_HALF := 7.5
const RAVE_HOURS_WEEK := [8.0, 15.0]
const RAVE_HOURS_WEEKEND := [9.0, 15.0]
## The parody clubs (docs/design/packs.md). `via`: [lat, lon] points the route joins (out and back);
## `hours`: "week" (Mon-Fri), "weekend" (Sat-Sun) and "all" windows [from, to); `max` people; `v` m/s.
const RUN_CLUBS := {
	"tempo_na_kawe": {"name": "TEMPO NA KAWĘ", "gloss": "PACE FOR COFFEE", "colour": "#ff6b4a", "max": 24, "v": 3.0,
			"via": [[52.2196, 21.0170], [52.2288, 21.0222], [52.2365, 21.0175]],
			"hours": {"week": [[6.5, 9.5], [17.5, 21.0]], "weekend": [[8.0, 11.0]]}},
	"kilometry_kruasany": {"name": "KILOMETRY I KRUASANY", "gloss": "KILOMETRES AND CROISSANTS", "colour": "#b48cff", "max": 20, "v": 2.8,
			"via": [[52.2419, 21.0285], [52.2510, 21.0150]],
			"hours": {"all": [[7.0, 10.0], [12.0, 14.5], [18.0, 21.0]]}, "prep": RIVER_PREP},
	"nogi_z_mordoru": {"name": "NOGI Z MORDORU", "gloss": "LEGS FROM MORDOR", "colour": "#3fa7ff", "max": 28, "v": 3.2,
			"via": [[52.2310, 21.0085], [52.2405, 21.0080], [52.2405, 21.0185]],
			"hours": {"week": [[12.0, 14.5], [17.0, 20.5]], "weekend": [[9.0, 11.0]]}, "prep": MORDOR_PREP},
}
const RIDE_CLUBS := {
	"karbonowe_kolana": {"name": "KARBONOWE KOLANA", "gloss": "CARBON KNEES", "colour": "#e8e4d8", "max": 12, "v": 7.0,
			"via": [[52.2370, 21.0370], [52.2500, 21.0190]],
			"hours": {"week": [[13.0, 16.0], [17.5, 20.0]], "weekend": [[7.0, 11.0]]}},
	"waty_i_latte": {"name": "WATY I LATTE", "gloss": "WATTS AND LATTES", "colour": "#e0b23a", "max": 10, "v": 6.5,
			"via": [[52.2330, 20.9985], [52.2196, 21.0170]],
			"hours": {"all": [[11.0, 16.0]], "weekend": [[8.0, 11.0]]}},
}
## The share of a club in its colour; the rest wear KIT, each colour once before any comes twice.
const CLUB_KIT := 0.15
const KIT := ["#1c2230", "#f2efe8", "#d8432f", "#3b8f5a", "#5aa9c9", "#f0c23a", "#e57aa0", "#6b4a8f", "#8c939c", "#ff8a3c", "#2f5fb3",
		"#a8d13f", "#7a2f3a", "#4ae0c0"]
const DANCE := ["#ff5fa2", "#ffd23f", "#4ae0c0", "#9b6bff", "#f2efe8", "#ff8a3c", "#5aa9c9", "#e57aa0"]
const DJ_SHIRT := Color("#141416")
const BUBBLE := Color("#ffb86b")
const RAVE_BUBBLE := Color("#ff7ad1")

## The view's focus, -> Vector3.
var focus: Callable
## The game clock, -> {hour, weekday}.
var clock: Callable
## The vehicle, -> [position, km/h, flying].
var vehicle: Callable
## Is a world point on screen (traffic.gd on_screen), -> bool; unset: always.
var on_screen: Callable
## Road estimate inputs from the car, lane graph and the navigation owner.
var heading: Callable
## Counts grounded motion on the frame clock so time stopped at lights does not advance recency.
var driving: Callable
var navigation: Callable
var roads: LaneGraph
var camera: Camera3D
var map: Node3D
var dialogue: Node
var hud: CanvasLayer
## The street's beat (road_rules.gd `introduce`): a club's performance is one of its small moments.
## The other owners' `moment_status`, and true while nothing new may start (main.gd `_build_crash_scenes`).
var peers: Array[Callable] = []
var hushed: Callable
var _recency := Rules.Recency.new()
## --crowd= scale (the Low tier halves it).
var amount := 1.0
## --packs-log: each minute's summary and every event.
var log_on := false
## --packs-now: every club and every café's rave on whatever the clock says (shots, checks); with
## `force_near` set (the car's start), each pack whose loop passes within FORCE_R of it is timed to
## run past it a few seconds in.
var force := false
var force_near := Vector2.INF
var spent_usec := 0
var lines_said := 0
var meets := 0
## Clubs: {id, kind ("run" or "ride"), name, gloss, colour, max, v, hours, via (Vector2s), phase,
## route: {pts, h, cum, len} or {}, n, on, near, lat, back, shirt, tr, pos (PackedVector3Array),
## yaw, line_t, met}.
var clubs: Array[Dictionary] = []
## Raves: {id, at (booth Vector3), yaw, face (Vector2, the booth's front), slots, n, on, near, booth, line_t}.
var raves: Array[Dictionary] = []
var t := 0.0

var _rng := RandomNumberGenerator.new()
var _encounter_rng := RandomNumberGenerator.new()
var _moving := 0.0
var _plan_after := 0.0
var _occurrence := 0
var _player := Vector3.INF
var _phase_view := Rect2()
var _phase_margin := Rect2()
var _roadside_view := Rect2()
var _tick_t := 0.0
var _move_t := 0.0
var _dance_t := 0.0
var _log_t := 0.0
var _hour := 14.0
var _weekday := 5
var _route_task := -1
var _route_out: Array = []
var _run_mm: MultiMesh
var _run_mmi: MultiMeshInstance3D
var _run_buf := PackedFloat32Array()
var _ride_mm: MultiMesh
var _ride_mmi: MultiMeshInstance3D
var _ride_buf := PackedFloat32Array()
var _dance_mm: MultiMesh
var _dance_mmi: MultiMeshInstance3D
var _dance_buf := PackedFloat32Array()


# --- the rules (static: check_packs.gd) ----------------------------------------------------

## Is `hour` inside one of a club's windows on `weekday` (1 Monday .. 7 Sunday)?
static func club_on(hours: Dictionary, hour: float, weekday: int) -> bool:
	var wins: Array = (hours.get("all", []) as Array) + (hours.get("weekend" if weekday >= 6 else "week", []) as Array)
	for w: Array in wins:
		if hour >= float(w[0]) and hour < float(w[1]):
			return true
	return false


## How many run with a club now (0 outside its hours; `k` the --crowd scale).
static func club_count(spec: Dictionary, hour: float, weekday: int, k := 1.0, forced := false) -> int:
	if forced or club_on(spec["hours"], hour, weekday):
		return roundi(int(spec["max"]) * k)
	return clampi(roundi(8.0 * k), 6, 10) if k > 0.0 and prep_on(spec, hour, weekday) else 0


## Preparation uses the same kit, loop and instance capacity as the named lunch club.
static func prep_on(spec: Dictionary, hour: float, weekday: int) -> bool:
	var prep: Array = spec.get("prep", [])
	return weekday < 6 and not prep.is_empty() and hour >= float(prep[0]) and hour < float(prep[1])


## Today's rave cafés (Storefronts.CAFES' ids in order): one on a weekday, two at a weekend.
static func rave_venues(weekday: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in Storefronts.CAFES:
		ids.append(id)
	var out: Array[String] = []
	if weekday >= 6:
		out.append(ids[weekday % ids.size()])
		out.append(ids[(weekday + 2) % ids.size()])
	else:
		out.append(ids[(weekday - 1) % ids.size()])
	return out


## Dancers at a rave café now (0 when it isn't today's or outside the hours; `forced`: every café,
## any hour).
static func rave_count(id: String, hour: float, weekday: int, k := 1.0, forced := false) -> int:
	if not forced and not id in rave_venues(weekday):
		return 0
	var hrs: Array = RAVE_HOURS_WEEKEND if weekday >= 6 else RAVE_HOURS_WEEK
	if not forced and (hour < float(hrs[0]) or hour >= float(hrs[1])):
		return 0
	return roundi((RAVE_WEEKEND if weekday >= 6 else RAVE_WEEK) * k)


## A pack's head along its loop `secs` seconds in (the loop is out and back, so it never turns).
static func head_at(length: float, v: float, phase: float, secs: float) -> float:
	return fposmod(phase + v * secs, maxf(length, 0.001))


## The formation of `n` members, each [metres behind the head, metres to the right, his bunch]
## (bunch 0 leads), the farther back the later.
static func formation(kind: String, n: int, rng: RandomNumberGenerator) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var cols: Array = COLS[kind]
	var row := float(ROW[kind])
	var side := float(SIDE[kind])
	var gap: Vector2 = GAP[kind]
	var sizes: Array = BUNCH[kind]
	var turn := rng.randi() % sizes.size()
	var back := 0.0
	var bunch := 0
	while out.size() < n:
		var left := mini(int(LEAD[kind]) if bunch == 0 else int(sizes[(turn + bunch) % sizes.size()]), n - out.size())
		if bunch == 0:
			for j in left:
				out.append(Vector3((j / cols.size()) * row + rng.randf_range(-0.15, 0.15), float(cols[j % cols.size()]) + rng.randf_range(-0.08, 0.08), 0))
			back = ((left - 1) / cols.size()) * row
		else:
			back += rng.randf_range(gap.x, gap.y)
			# Rows of one, two or three, nobody quite level, a lone one anywhere but mostly on the right.
			while left > 0:
				var abreast := mini(rng.randi_range(1, cols.size()), left)
				var line := rng.randf_range(-0.4, 1.0) * side
				for k in abreast:
					var x := line if abreast == 1 else lerpf(-side, side, float(k) / (abreast - 1)) + rng.randf_range(-0.08, 0.08)
					out.append(Vector3(back + rng.randf_range(0.0, row * 0.3), clampf(x, -side, side), bunch))
				left -= abreast
				if left > 0:
					back += row * rng.randf_range(1.35, 1.8)
			back += row * 0.3
		bunch += 1
	return out


## The club's loop (pure: a worker thread runs it; check_packs.gd too): legs between its `via`
## points over `paths` ([PackedVector2Array, deck, cost per metre] each), then the way back (the
## same points reversed), so a pack runs out and back without turning in place. The map's
## footways meet their crossings mid-segment as often as at a shared corner, so any two corners of
## different paths within JOIN m are joined (JOIN_FAR m when a leg isn't found). {pts, dk} or {}
## when no leg is found.
const JOIN := 4.0
const JOIN_FAR := 7.0
static func build_loop(paths: Array, via: Array) -> Dictionary:
	var g := build_graph(paths, JOIN)
	var pts := PackedVector2Array()
	var dk := PackedInt32Array()
	var widths := PackedFloat32Array()
	var far := {}
	for i in via.size() - 1:
		var leg := graph_route(g, via[i], via[i + 1])
		if leg.is_empty():
			if far.is_empty():
				far = build_graph(paths, JOIN_FAR)
			leg = graph_route(far, via[i], via[i + 1])
		if leg.is_empty():
			continue
		var pos: PackedVector2Array = leg["pos"]
		var dks: PackedInt32Array = leg["dks"]
		var space: Dictionary = leg["space"]
		var prev := -1
		for n: int in leg["nodes"]:
			if not pts.is_empty() and pts[pts.size() - 1].distance_to(pos[n]) < 0.05:
				prev = n
				continue
			if not pts.is_empty():
				widths.append(float(space.get(_edge_key(prev, n), 0.0)))
			pts.append(pos[n])
			dk.append(dks[n])
			prev = n
	if pts.size() < 2:
		return {}
	for k in range(pts.size() - 2, -1, -1):
		pts.append(pts[k])
		dk.append(dk[k])
		widths.append(widths[k])
	return {"pts": pts, "dk": dk, "widths": widths}


static func _edge_key(a: int, b: int) -> Vector2i:
	return Vector2i(mini(a, b), maxi(a, b))


## The paths' graph (pure): corners shared by position (0.5 m), with nearby joins up to `join` m.
## Only source edges carry width. A crossing also rules out any coincident footway edge.
static func build_graph(paths: Array, join: float) -> Dictionary:
	var key_of := {}
	var pos := PackedVector2Array()
	var dks := PackedInt32Array()
	var cost := PackedFloat32Array()
	var adj: Array[PackedInt32Array] = []
	var space := {}
	for path: Array in paths:
		var pp: PackedVector2Array = path[0]
		var c := float(path[2]) if path.size() > 2 else 1.0
		var prev := -1
		for i in pp.size():
			var key := Vector2i(roundi(pp[i].x * 2.0), roundi(pp[i].y * 2.0))
			var n: int
			if key_of.has(key):
				n = key_of[key]
				cost[n] = minf(cost[n], c)
			else:
				n = pos.size()
				key_of[key] = n
				pos.append(pp[i])
				dks.append(int(path[1]))
				cost.append(c)
				adj.append(PackedInt32Array())
			if prev >= 0 and prev != n and not n in adj[prev]:
				adj[prev].append(n)
				adj[n].append(prev)
			if prev >= 0 and prev != n and path.size() >= 4 and dks[prev] == dks[n] and dks[n] == int(path[1]):
				var edge := _edge_key(prev, n)
				var old := float(space.get(edge, 0.0))
				var width := float(path[3])
				space[edge] = -1.0 if minf(old, width) < 0.0 else maxf(old, width)
			prev = n
	var grid := {}
	for i in pos.size():
		var cell := Vector2i(floori(pos[i].x / join), floori(pos[i].y / join))
		if not grid.has(cell):
			grid[cell] = PackedInt32Array()
		var arr: PackedInt32Array = grid[cell]
		arr.append(i)
		grid[cell] = arr
	for i in pos.size():
		var cell := Vector2i(floori(pos[i].x / join), floori(pos[i].y / join))
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for j: int in grid.get(cell + Vector2i(dx, dz), PackedInt32Array()):
					if j > i and pos[i].distance_to(pos[j]) < join and not j in adj[i]:
						adj[i].append(j)
						adj[j].append(i)
	# The connected parts (a corner's part id), so a route's ends are picked on one part.
	var comp := PackedInt32Array()
	comp.resize(pos.size())
	comp.fill(-1)
	var parts := 0
	for i in pos.size():
		if comp[i] >= 0:
			continue
		var stack := PackedInt32Array([i])
		comp[i] = parts
		while not stack.is_empty():
			var u := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			for v in adj[u]:
				if comp[v] < 0:
					comp[v] = parts
					stack.append(v)
		parts += 1
	return {"pos": pos, "dks": dks, "cost": cost, "adj": adj, "comp": comp, "space": space}


## A* over a graph from the corner nearest `a` to the one nearest `b` (each within 80 m), the cost
## a metre the dearer of an edge's two corners: {nodes, pos, dks} or {}.
static func graph_route(g: Dictionary, a: Vector2, b: Vector2) -> Dictionary:
	var pos: PackedVector2Array = g["pos"]
	var adj: Array[PackedInt32Array] = g["adj"]
	var cost: PackedFloat32Array = g["cost"]
	var comp: PackedInt32Array = g["comp"]
	# The corners within 80 m of each end, nearest first; the nearest pair on one connected part.
	var ca: Array = []
	var cb: Array = []
	for i in pos.size():
		if adj[i].is_empty():
			continue
		var d1 := pos[i].distance_to(a)
		if d1 < 80.0:
			ca.append([d1, i])
		var d2 := pos[i].distance_to(b)
		if d2 < 80.0:
			cb.append([d2, i])
	ca.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	cb.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var na := -1
	var nb := -1
	var best := INF
	for x: Array in ca:
		if float(x[0]) >= best:
			break
		for y: Array in cb:
			if comp[int(x[1])] == comp[int(y[1])]:
				if float(x[0]) + float(y[0]) < best:
					best = float(x[0]) + float(y[0])
					na = int(x[1])
					nb = int(y[1])
				break
	if na < 0 or nb < 0 or na == nb:
		return {}
	var n := pos.size()
	var gs := PackedFloat32Array()
	gs.resize(n)
	gs.fill(INF)
	var came := PackedInt32Array()
	came.resize(n)
	came.fill(-1)
	var done := PackedByteArray()
	done.resize(n)
	var hf := PackedFloat32Array()
	var hn := PackedInt32Array()
	gs[na] = 0.0
	Crowds._push(hf, hn, pos[na].distance_to(pos[nb]), na)
	while not hn.is_empty():
		var u := Crowds._pop(hf, hn)
		if done[u] == 1:
			continue
		done[u] = 1
		if u == nb:
			break
		for v in adj[u]:
			if done[v] == 1:
				continue
			var nd := gs[u] + pos[u].distance_to(pos[v]) * maxf(cost[u], cost[v])
			if nd < gs[v]:
				gs[v] = nd
				came[v] = u
				Crowds._push(hf, hn, nd + pos[v].distance_to(pos[nb]), v)
	if came[nb] < 0:
		return {}
	var nodes := PackedInt32Array()
	var c := nb
	while c >= 0:
		nodes.append(c)
		c = came[c]
	nodes.reverse()
	return {"nodes": nodes, "pos": pos, "dks": g["dks"], "space": g["space"]}


## The paths a club's routes may use (pure): footways and crossings for runners; for riders the
## cycle paths and their crossings at cost 1 and the footways at RIDE_FOOT a metre (the map's cycle
## paths don't all join up), kept when a point is inside the via points' box grown by 400 m.
const RIDE_FOOT := 2.5
static func paths_for(data_paths: Array, kind: String, via: Array) -> Array:
	var box := Rect2(via[0], Vector2.ZERO)
	for p: Vector2 in via:
		box = box.expand(p)
	box = box.grow(400.0)
	var out: Array = []
	for p: Dictionary in data_paths:
		var k := str(p.get("k", ""))
		var c := 1.0
		if k in ["foot", "zebra"]:
			c = 1.0 if kind == "run" else RIDE_FOOT
		elif k in ["cycle", "cyclecross"]:
			if kind == "run":
				continue
		else:
			continue
		var flat: Array = p["p"]
		var n := flat.size() / 2
		if n < 2:
			continue
		var pts := PackedVector2Array()
		var inside := false
		for i in n:
			var q := Vector2(float(flat[i * 2]), float(flat[i * 2 + 1]))
			pts.append(q)
			inside = inside or box.has_point(q)
		if inside:
			var width := float(p.get("w", 0.0)) if k in ["foot", "cycle"] else -1.0
			out.append([pts, int(p.get("dk", -1)), c, width])
	return out


## The player's drive for planning encounters ahead: the car, the road graph, the driving camera
## and the shown route (null before the navigation is up). Set `vehicle` first; it says when
## he flies. `force` too: with it on, `force_near` becomes the car's start.
func follow(car: Node3D, graph: LaneGraph, cam: Camera3D, route: Object) -> void:
	roads = graph
	camera = cam
	if force:
		force_near = Vector2(car.global_position.x, car.global_position.z)
	heading = func() -> Vector2: return Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	driving = func() -> bool:
		var vel: Vector3 = car.vel
		return not bool((vehicle.call() as Array)[2]) and Vector2(vel.x, vel.z).length_squared() > (3.0 / 3.6) ** 2
	if route != null:
		navigation = route.shown_track


# --- setup ---------------------------------------------------------------------------------

## The clubs and raves from the map data (`paths`, `origin`) and the storefronts' venues (their
## `road` and `bld` points, for the cafés' pavements; may be empty). Routes are found in a worker
## thread; the raves' slots now.
func setup(data: Dictionary, venues: Array = [], seed_value := 2611) -> void:
	_rng.seed = seed_value
	var sample_seed := Exposure.seed_for(-1, 2639)
	_encounter_rng.seed = sample_seed if sample_seed >= 0 else seed_value + 2639
	_recency.vary(posmod(_encounter_rng.seed, 1000) / 999.0)
	var origin: Array = data.get("origin", [52.234, 21.024])
	for kind in ["run", "ride"]:
		var specs: Dictionary = RUN_CLUBS if kind == "run" else RIDE_CLUBS
		for id: String in specs:
			var spec: Dictionary = specs[id]
			var via: Array = []
			for ll: Array in spec["via"]:
				via.append(Notebook.project(origin, float(ll[0]), float(ll[1])))
			clubs.append(_new_club(id, kind, spec, via))
	var jobs: Array = []
	var all_paths: Array = data.get("paths", [])
	for c: Dictionary in clubs:
		jobs.append([c["kind"], c["via"]])
	_route_out = [null]
	var out := _route_out
	# Astra bug hunt 2026-12-07 D15: hand off the read-only map paths before scanning them.
	_route_task = WorkerThreadPool.add_task(func() -> void: out[0] = _find_loops(all_paths, jobs), false, "pack routes")
	_setup_raves(data, venues, origin)
	_build_drawing()
	print("packs: %d running clubs, %d cycling packs, %d rave cafés, routes being found, amount %.2f" % [
			RUN_CLUBS.size(), RIDE_CLUBS.size(), raves.size(), amount])


func _new_club(id: String, kind: String, spec: Dictionary, via: Array) -> Dictionary:
	var cap := ceili(int(spec["max"]) * maxf(amount, 1.0))
	var lat := PackedFloat32Array()
	var back := PackedFloat32Array()
	var shirt := PackedColorArray()
	var tr := PackedFloat32Array()
	var looks := PackedFloat32Array()
	var bunch := PackedInt32Array()
	var colour := Color(str(spec["colour"]))
	var bag: Array = []
	for slot in formation(kind, cap, _rng):
		back.append(slot.x)
		lat.append(slot.y)
		bunch.append(int(slot.z))
		if bag.is_empty():
			bag = KIT.duplicate()
		shirt.append(colour if _rng.randf() < CLUB_KIT else Color(str(bag.pop_at(_rng.randi() % bag.size()))))
		tr.append(_rng.randf() * 0.99 if kind == "run" else float(_rng.randi() % 2))
		var key := id.hash() + tr.size() - 1
		looks.append(RiderModels.alpha(RiderModels.runner_look(key) if kind == "run" else RiderModels.roadie_look(key, tr[-1] > 0.5)))
	var pos := PackedVector3Array()
	pos.resize(cap)
	var yaw := PackedFloat32Array()
	yaw.resize(cap)
	return {"id": id, "kind": kind, "name": spec["name"], "gloss": spec["gloss"], "colour": colour, "max": int(spec["max"]),
			"v": float(spec["v"]), "hours": spec["hours"], "via": via, "phase": _rng.randf_range(0.0, 5000.0), "route": {},
			"n": 0, "on": false, "near": false, "lat": lat, "back": back, "bunch": bunch, "shirt": shirt, "tr": tr, "looks": looks, "pos": pos, "yaw": yaw,
			"line_t": _rng.randf_range(4.0, 10.0), "met": false, "cap": cap, "placed": 0,
			"shown": false, "seen_t": -INF, "seen_moving": -INF, "seen_at": Vector2.INF,
			"planned_moving": -INF, "planned_at": Vector2.INF, "action": {}}


## The worker filters the city's paths and builds each club's loop from its [kind, via] job.
static func _find_loops(all_paths: Array, jobs: Array) -> Array:
	var out: Array = []
	for j: Array in jobs:
		var route := build_loop(paths_for(all_paths, j[0], j[1]), j[1])
		if not route.is_empty():
			_index_spans(route)
		out.append(route)
	return out


static func _span_cell(p: Vector2) -> Vector2i:
	return Vector2i((p / SPAN_CELL).floor())


## Index continuous, compatible strips once in the route worker. An inferred graph join,
## crossing, deck change or sharp bend ends a strip. Width is the narrowest baked path.
static func _index_spans(route: Dictionary) -> void:
	var pts: PackedVector2Array = route["pts"]
	var widths: PackedFloat32Array = route["widths"]
	var cum := PackedFloat32Array([0.0])
	var distance := 0.0
	for i in range(1, pts.size()):
		distance += pts[i - 1].distance_to(pts[i])
		cum.append(distance)
	var cells := {}
	var first := 0
	var width := INF
	var prev := Vector2.ZERO
	for i in widths.size() + 1:
		var w := widths[i] if i < widths.size() else 0.0
		var dir := (pts[i + 1] - pts[i]).normalized() if w > 0.0 else Vector2.ZERO
		if w <= 0.0 or dir.dot(prev) < 0.88:
			if i > first and cum[i] - cum[first] >= 12.0:
				_index_strip(cells, pts, cum, first, i, width)
			first = i if w > 0.0 else i + 1
			width = INF
		width = minf(width, w) if w > 0.0 else INF
		prev = dir
	route["cells"] = cells
	route["cum"] = cum
	var bounds := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		bounds = bounds.expand(p)
	route["bounds"] = bounds.grow(240.0)


static func _index_strip(cells: Dictionary, pts: PackedVector2Array, cum: PackedFloat32Array,
		first: int, end: int, width: float) -> void:
	var s := cum[first] + 2.0
	var k := first
	while s < cum[end] - 1.0:
		while k + 1 < end and cum[k + 1] < s:
			k += 1
		var point := pts[k].lerp(pts[k + 1], inverse_lerp(cum[k], cum[k + 1], s))
		var key := _span_cell(point)
		if not cells.has(key):
			cells[key] = PackedVector4Array()
		var rows: PackedVector4Array = cells[key]
		rows.append(Vector4(s, cum[first], cum[end], width * 0.5 - SIDE_MARGIN))
		cells[key] = rows
		s += SPAN_STEP


func _finish_routes() -> void:
	var found: Variant = _route_out[0] if not _route_out.is_empty() else null
	var raw: Array = found if found is Array else []
	for i in mini(raw.size(), clubs.size()):
		var r: Dictionary = raw[i]
		if r.is_empty():
			continue
		var pts: PackedVector2Array = r["pts"]
		var dk: PackedInt32Array = r["dk"]
		var h := PackedFloat32Array()
		var cum: PackedFloat32Array = r["cum"]
		for k in pts.size():
			h.append(map.deck_height(dk[k], pts[k].x, pts[k].y) if map != null else 0.0)
		clubs[i]["route"] = {"pts": pts, "h": h, "cum": cum, "len": cum[-1],
				"cells": r["cells"], "bounds": r["bounds"]}
		if force and force_near != Vector2.INF:
			var best := INF
			var bs := 0.0
			for k in pts.size() / 2:
				var d := pts[k].distance_to(force_near)
				if d < best:
					best = d
					bs = cum[k]
			if best < FORCE_R:
				# The head 10 m short of the nearest point now: the pack streams past it from ~4 s in.
				clubs[i]["phase"] = bs - 10.0 - float(clubs[i]["v"]) * t
	if log_on:
		var lens := PackedStringArray()
		for c in clubs:
			lens.append("%s %s" % [c["id"], "%.0f m" % float(c["route"]["len"]) if not (c["route"] as Dictionary).is_empty() else "none"])
		print("packs: routes %s" % ", ".join(lens))


## A booth per rave café: on the pavement nearest the café's front (the storefront's `bld` and
## `road`, else the café's own point), facing the street; the dancers' slots along the pavement.
func _setup_raves(data: Dictionary, venues: Array, origin: Array) -> void:
	var by_id := {}
	for v: Dictionary in venues:
		by_id[str(v.get("id", ""))] = v
	var foot: Array = []
	var cafe_pts: Array = []
	for id: String in Storefronts.CAFES:
		var ll: Array = Storefronts.CAFES[id]
		cafe_pts.append(Notebook.project(origin, float(ll[0]), float(ll[1])))
	for p: Dictionary in data.get("paths", []):
		if str(p.get("k", "")) != "foot" or int(p.get("dk", -1)) >= 0:
			continue
		var flat: Array = p["p"]
		if flat.size() < 4:
			continue
		var q0 := Vector2(float(flat[0]), float(flat[1]))
		var near := false
		for c: Vector2 in cafe_pts:
			if q0.distance_to(c) < 400.0:
				near = true
				break
		if near:
			var pts := PackedVector2Array()
			for i in flat.size() / 2:
				pts.append(Vector2(float(flat[i * 2]), float(flat[i * 2 + 1])))
			foot.append([pts, float(p.get("w", 2.5))])
	var i := 0
	for id: String in Storefronts.CAFES:
		var at: Vector2 = cafe_pts[i]
		i += 1
		var bld := at
		var road := Vector2.INF
		if by_id.has(id) and by_id[id].get("bld", Vector2.INF) != Vector2.INF:
			bld = by_id[id]["bld"]
			road = by_id[id]["road"]
		var hit := _nearest_foot(foot, bld.lerp(road, 0.35) if road != Vector2.INF else bld, 70.0)
		if hit.is_empty():
			continue
		var q: Vector2 = hit[0]
		var along: Vector2 = hit[1]
		var w := clampf(float(hit[2]), 2.0, 6.0)
		var to_bld := bld - q
		var side := Vector2(-along.y, along.x)
		if side.dot(to_bld) < 0.0:
			side = -side  # `side` points at the café
		# The booth by the café's wall half a pavement in, its front to the street.
		var booth2 := q + side * maxf(w * 0.5 - 0.6, 0.0)
		var face := -side
		var slots: Array = []
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(id)
		var tries := 0
		while slots.size() < ceili(RAVE_WEEKEND * maxf(amount, 1.0)) and tries < 400:
			tries += 1
			var a := rng.randf_range(-RAVE_HALF, RAVE_HALF)
			var c := rng.randf_range(-w * 0.5 + 0.35, w * 0.5 - 0.35)
			var p := q + along * a + side * c
			if p.distance_to(booth2) < 1.6:
				continue
			var ok := true
			for s: Array in slots:
				if (s[0] as Vector2).distance_to(p) < 0.62:
					ok = false
					break
			if not ok:
				continue
			var to_booth := booth2 - p
			slots.append([p, atan2(-to_booth.x, -to_booth.y) + rng.randf_range(-0.6, 0.6), rng.randf() * TAU,
					Color(DANCE[rng.randi() % DANCE.size()]), rng.randf() * 0.99])
		var g := _ground(booth2)
		var dj2 := booth2 + side * 0.55
		raves.append({"id": id, "at": g, "yaw": atan2(face.x, face.y), "face": face, "dj": _ground(dj2), "dj_yaw": atan2(-face.x, -face.y),
				"slots": slots.map(func(s: Array) -> Array: return [_ground(s[0]), s[1], s[2], s[3], s[4]]),
				"n": 0, "on": false, "near": false, "booth": null, "line_t": _rng.randf_range(4.0, 10.0), "met": false})


## The pavement point nearest `p` within `reach`: [point, direction along, width] or [].
static func _nearest_foot(foot: Array, p: Vector2, reach: float) -> Array:
	var best: Array = []
	var bd := reach
	for f: Array in foot:
		var pts: PackedVector2Array = f[0]
		for j in pts.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, pts[j], pts[j + 1])
			var d := q.distance_to(p)
			if d < bd and pts[j].distance_to(pts[j + 1]) > 0.5:
				bd = d
				best = [q, (pts[j + 1] - pts[j]).normalized(), float(f[1])]
	return best


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, map.deck_height(-1, p.x, p.y) if map != null else 0.0, p.y)


# --- drawing -------------------------------------------------------------------------------

## The road riders on carbon road bikes, facing -z, in a four-shape family (CityLife.family_mesh:
## the jersey is the instance colour): a road bike with a round helmet, a time-trial bike with a
## disc wheel and an aero helmet, each twice (the family has four).
static func roadie_mesh() -> ArrayMesh:
	var tyre := [Models.TYRE, Models.FIXED]
	var carbon := [Color("#16171b"), Models.FIXED]
	var rim := [Color("#c9ccd1"), Models.FIXED]
	var skin := [Color("#e2b48c"), Models.FIXED]
	var helmet := [Color("#f2efe8"), Models.FIXED]
	var jersey := [Color.WHITE, Models.PAINT]
	var shorts := [Color("#151518"), Models.FIXED]
	var shoe := [Color("#f2efe8"), Models.FIXED]
	var parts := [tyre, tyre, carbon, carbon, carbon, rim, skin, helmet, jersey, jersey, shorts, shorts, shoe, shoe]
	var wf := [Vector3(0, 0.34, -0.52), Vector3(0.035, 0.68, 0.68)]
	var wr := [Vector3(0, 0.34, 0.52), Vector3(0.035, 0.68, 0.68)]
	var frame := [Vector3(0, 0.6, 0.0), Vector3(0.045, 0.05, 0.96)]
	var bar := [Vector3(0, 0.93, -0.5), Vector3(0.4, 0.05, 0.08)]
	var seat := [Vector3(0, 0.92, 0.3), Vector3(0.1, 0.05, 0.22)]
	var hub := [Vector3(0, 0.34, -0.52), Vector3(0.05, 0.12, 0.12)]
	var head := [Vector3(0, 1.36, -0.4), Vector3(0.22, 0.22, 0.24)]
	var lid := [Vector3(0, 1.49, -0.37), Vector3(0.27, 0.1, 0.36)]
	var torso := [Vector3(0, 1.17, -0.06), Vector3(0.38, 0.28, 0.66)]
	var arms := [Vector3(0, 1.04, -0.42), Vector3(0.46, 0.26, 0.12)]
	var leg_l := [Vector3(-0.1, 0.72, 0.16), Vector3(0.13, 0.46, 0.16)]
	var leg_r := [Vector3(0.1, 0.62, 0.1), Vector3(0.13, 0.46, 0.16)]
	var shoe_l := [Vector3(-0.1, 0.48, 0.1), Vector3(0.1, 0.07, 0.24)]
	var shoe_r := [Vector3(0.1, 0.38, 0.02), Vector3(0.1, 0.07, 0.24)]
	var road := [wf, wr, frame, bar, seat, hub, head, lid, torso, arms, leg_l, leg_r, shoe_l, shoe_r]
	var disc := [Vector3(0, 0.34, 0.52), Vector3(0.07, 0.68, 0.68)]
	var aero := [Vector3(0, 1.47, -0.28), Vector3(0.25, 0.13, 0.56)]
	var tt := [wf, disc, frame, [Vector3(0, 0.95, -0.62), Vector3(0.24, 0.05, 0.3)], seat, hub, head, aero, torso,
			[Vector3(0, 1.08, -0.5), Vector3(0.3, 0.12, 0.3)], leg_l, leg_r, shoe_l, shoe_r]
	return Models.figure(CityLife.family_mesh(parts, [road, tt, road, tt]), "roadie")


## The rave's booth, facing +z (the street): a table on trestles with two decks and a laptop, two
## speakers, a lit KAWOWY RAVE board on two posts and a string of party lights (actor.gdshader's
## LIT_SIGN glows at night). One mesh on the actor material.
static func booth_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color("#c9a46b")
	var black := Color("#18181b")
	var grey := Color("#5a5d63")
	Models.box(st, Vector3(0, 0.93, 0), Vector3(1.7, 0.06, 0.7), wood)
	for x in [-0.7, 0.7]:
		Models.box(st, Vector3(x, 0.45, 0), Vector3(0.06, 0.9, 0.6), wood)
	Models.box(st, Vector3(0, 0.55, 0.36), Vector3(1.7, 0.7, 0.02), Color("#f2efe8"))
	for x in [-0.42, 0.42]:
		Models.box(st, Vector3(x, 1.0, 0), Vector3(0.42, 0.08, 0.34), black)
		Models.box(st, Vector3(x, 1.05, 0), Vector3(0.22, 0.02, 0.22), grey)
	Models.box(st, Vector3(0, 1.08, -0.12), Vector3(0.3, 0.2, 0.02), Color("#c9ccd1"))
	for x in [-1.25, 1.25]:
		Models.box(st, Vector3(x, 0.6, 0), Vector3(0.5, 1.2, 0.45), black)
		Models.box(st, Vector3(x, 0.45, 0.23), Vector3(0.3, 0.3, 0.02), grey)
		Models.box(st, Vector3(x, 0.92, 0.23), Vector3(0.16, 0.16, 0.02), grey)
	# The board: dark, the words in warm cream (lit at night), on two posts behind the table.
	var px := 0.07
	var text := "KAWOWY RAVE"
	var bw := (PixelFont.width(text) + 6) * px
	var bh := (PixelFont.LINE + 3) * px
	var y0 := 2.55
	Models.box(st, Vector3(0, y0, -0.45), Vector3(bw, bh, 0.06), Color("#231a2e"))
	var lw := PixelFont.width(text) * px
	PixelFont.add_quads(st, text, Vector3(-lw * 0.5, y0 + bh * 0.5 - 1.5 * px, -0.41), Vector3.RIGHT, Vector3.DOWN, px,
			Color("#ffe2a8"), Models.LIT_SIGN)
	for x in [-bw * 0.5 + 0.06, bw * 0.5 - 0.06]:
		Models.box(st, Vector3(x, (y0 - bh * 0.5) * 0.5, -0.45), Vector3(0.07, y0 - bh * 0.5, 0.07), grey)
	# The party lights: a sagging string of bulbs from the posts outwards.
	var bulbs := ["#ff5fa2", "#ffd23f", "#4ae0c0", "#9b6bff", "#ff8a3c"]
	for k in 13:
		var f := float(k) / 12.0
		var x := lerpf(-bw * 0.5 - 1.2, bw * 0.5 + 1.2, f)
		var y := y0 - bh * 0.5 - 0.1 - sin(f * PI) * 0.35
		Models.box(st, Vector3(x, y, -0.45), Vector3(0.09, 0.11, 0.09), Color(bulbs[k % bulbs.size()]), Models.LIT_SIGN)
	return st.commit()


func _build_drawing() -> void:
	var run_cap := 0
	var ride_cap := 0
	for c in clubs:
		if c["kind"] == "run":
			run_cap += int(c["cap"])
		else:
			ride_cap += int(c["cap"])
	var dance_cap := 0
	for r in raves:
		dance_cap += (r["slots"] as Array).size() + 1
	var person := Models.person_mesh()
	var run_mat := Models.material().duplicate() as ShaderMaterial
	run_mat.set_shader_parameter("walk", RUN_STRIDE)
	var dance_mat := Models.material().duplicate() as ShaderMaterial
	dance_mat.set_shader_parameter("walk", DANCE_STRIDE)
	_run_mm = _new_mm(Models.figure(Models.person_mesh(), "runner"), maxi(run_cap, 1))
	_run_mmi = _new_mmi(_run_mm, "RunClubs", run_mat)
	_run_buf.resize(maxi(run_cap, 1) * 16)
	_run_buf.fill(0.0)
	_ride_mm = _new_mm(roadie_mesh(), maxi(ride_cap, 1))
	_ride_mmi = _new_mmi(_ride_mm, "CyclingPacks", Models.material())
	_ride_buf.resize(maxi(ride_cap, 1) * 16)
	_ride_buf.fill(0.0)
	_dance_mm = _new_mm(person, maxi(dance_cap, 1))
	_dance_mmi = _new_mmi(_dance_mm, "CoffeeRaves", dance_mat)
	_dance_buf.resize(maxi(dance_cap, 1) * 16)
	_dance_buf.fill(0.0)
	var bm := booth_mesh()
	for r in raves:
		var mi := MeshInstance3D.new()
		mi.name = "RaveBooth_%s" % r["id"]
		mi.mesh = bm
		mi.material_override = Models.material()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = r["at"]
		mi.rotation.y = float(r["yaw"])
		mi.visible = false
		add_child(mi)
		r["booth"] = mi


func _new_mm(mesh: Mesh, cap: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	return mm


func _new_mmi(mm: MultiMesh, n: String, mat: Material) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = n
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mmi.visible = false
	add_child(mmi)
	return mmi


# --- the logic -----------------------------------------------------------------------------

func _process(dt: float) -> void:
	if dt <= 0.0 or not clock.is_valid():
		return
	var t0 := Time.get_ticks_usec()
	t += dt
	if not force and driving.is_valid() and driving.call():
		_moving += dt
	_tick_t += dt
	if _route_task >= 0 and WorkerThreadPool.is_task_completed(_route_task):
		WorkerThreadPool.wait_for_task_completion(_route_task)
		_route_task = -1
		_finish_routes()
	if _tick_t >= TICK:
		var step := _tick_t
		_tick_t = 0.0
		tick(step)
	_move_t += dt
	if _move_t >= MOVE_TICK:
		_move_t = 0.0
		move_packs()
	_dance_t += dt
	if _dance_t >= DANCE_TICK:
		_dance_t = 0.0
		dance()
	spent_usec += Time.get_ticks_usec() - t0


## One tick of the logic: who is out, who is near the view, the lines and the toasts.
func tick(step: float) -> void:
	var now: Dictionary = clock.call()
	_hour = float(now["hour"])
	_weekday = int(now["weekday"])
	var eye3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var eye := Vector2(eye3.x, eye3.z)
	if camera != null:
		var rect := camera.get_viewport().get_visible_rect()
		_phase_view = rect.grow(rect.size.y * 0.06)
		_phase_margin = _phase_view.grow(LONGEST * rect.size.y / maxf(camera.size, 1.0))
		_roadside_view = Rect2(rect.position + rect.size * Vector2(0.05, 0.13), rect.size * Vector2(0.90, 0.82))
	var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false]
	var vp: Vector3 = veh[0]
	var car2 := Vector2(vp.x, vp.z) if vp != Vector3.INF and not bool(veh[2]) else Vector2.INF
	_player = vp
	var speed := float(veh[1]) / 3.6
	if not driving.is_valid() and car2.is_finite() and speed > 3.0 / 3.6:
		_moving += step
	_recency.advance(step, car2.is_finite() and speed > Rules.PACING_SPEED)
	var quiet := hushed.is_valid() and bool(hushed.call())
	# The forecast moves with the car's camera. Fotka can make its orbit camera current.
	var can_plan := not force and not quiet and speed >= 3.0 and car2.is_finite() and roads != null \
			and heading.is_valid() and camera != null and camera.is_current() and t >= _plan_after
	var ahead := PackedVector3Array()
	var estimated := false
	if can_plan:
		_plan_after = t + PLAN_STEP
		can_plan = not _performing() and Rules.room_for(false, _recency, Rules.ask(peers))
	for c in clubs:
		var spec: Dictionary = (RUN_CLUBS if c["kind"] == "run" else RIDE_CLUBS)[c["id"]]
		var n := mini(club_count(spec, _hour, _weekday, amount, force), int(c["cap"]))
		var route: Dictionary = c["route"]
		if route.is_empty():
			n = 0
		var on := n > 0
		if on != bool(c["on"]) and log_on:
			print("packs: %s %s (%d)" % [c["name"], "sets off" if on else "goes home", n])
		c["on"] = on
		c["n"] = n
		var prep := not force and prep_on(spec, _hour, _weekday)
		var action: Dictionary = c["action"]
		# An action whose time ran out far from the view (the player was moved) must not hold the others.
		if not on or (not action.is_empty() and (t >= float(action["at"]) + ACTION_SECONDS
				or (t < float(action["at"]) and (quiet or n != int(action["n"]))))):
			_end_action(c)
		if can_plan and _recency.rested(_visual_family(c)) and n >= minimum_visible(c["kind"]) and (route["bounds"] as Rect2).has_point(car2):
			if recent_clear(c, car2, t, _moving):
				if not estimated:
					estimated = true
					var forward: Vector2 = heading.call()
					ahead = _road_ahead(_player, forward, speed)
				if not ahead.is_empty() and not _formation_in_view(c, _head(c), n):
					_plan_encounter(c, ahead, prep)
			elif t - float(c["seen_t"]) <= TICK:
				_perform_in_place(c, prep, car2)
			can_plan = not _performing()
		c["near"] = on and _club_near(c, eye)
		if bool(c["near"]):
			_update_action(c, step)
			if bool(c["shown"]):
				_club_talk(c, step, eye, car2)
		else:
			c["shown"] = false
	for r in raves:
		var n := mini(rave_count(str(r["id"]), _hour, _weekday, amount, force), (r["slots"] as Array).size())
		var on := n > 0
		if on != bool(r["on"]) and log_on:
			var a: Vector3 = r["at"]
			print("packs: the coffee rave at %s %s (%d dancers, booth at %.0f, %.0f)" % [r["id"], "starts" if on else "packs up", n, a.x, a.z])
		r["on"] = on
		r["n"] = n
		var near := on and eye.distance_to(Vector2((r["at"] as Vector3).x, (r["at"] as Vector3).z)) < ACTIVE_R
		if near != bool(r["near"]):
			r["near"] = near
			(r["booth"] as MeshInstance3D).visible = near
		if near:
			_rave_talk(r, step, eye, car2, float(veh[1]))
	if log_on:
		_log_t -= step
		if _log_t <= 0.0:
			_log_t = 60.0
			print("packs: %s" % summary())


## A conservative lock survives leaving the camera, stopping, or circling the same block.
static func recent_clear(c: Dictionary, player: Vector2, elapsed: float, moving: float) -> bool:
	return elapsed - float(c["seen_t"]) >= UNSEEN_SECONDS \
			and moving - float(c["seen_moving"]) >= REPEAT_SECONDS \
			and player.distance_squared_to(c["seen_at"]) >= REPEAT_METRES * REPEAT_METRES \
			and _performance_clear(c, player, moving)


static func _performance_clear(c: Dictionary, player: Vector2, moving: float) -> bool:
	return moving - float(c["planned_moving"]) >= REPEAT_SECONDS \
			and player.distance_squared_to(c["planned_at"]) >= REPEAT_METRES * REPEAT_METRES


static func minimum_visible(kind: String) -> int:
	return 3 if kind == "run" else 2


## Read an existing navigation track when it still follows the player's heading. Otherwise
## follow connected road edges by heading and street name, with no route search or worker job.
func _road_ahead(at: Vector3, forward: Vector2, speed: float) -> PackedVector3Array:
	var result := PackedVector3Array()
	var p := Vector2(at.x, at.z)
	var track: RouteTrack = navigation.call() if navigation.is_valid() else null
	if track != null and track.pts.size() >= 2 \
			and track.off_d <= 14.0 and track.way().dot(forward) > 0.5:
		var level := at.y
		for sec in range(ARRIVAL_MIN - 1, ROAD_PREVIEW + 1):
			var d := track.along + speed * sec
			if d > track.total():
				return result
			var point := track.point_along(d)
			var edge := track.ids[mini(track.cum.bsearch(d), track.ids.size() - 1)] if not track.ids.is_empty() else -1
			if edge < 0:
				var lane_hit := roads.snap(point, 10.0, Vector2.ZERO, false, false, false, false, level)
				if lane_hit.is_empty():
					return result
				edge = int(lane_hit[0])
			level = roads.height(edge, roads.project(edge, point))
			result.append(Vector3(point.x, level, point.y))
		return result
	var hit := roads.snap(p, 14.0, forward, false, false, false, false, at.y)
	if hit.is_empty():
		return result
	var e: int = hit[0]
	var lane: int = hit[1]
	var s: float = hit[2]
	for sec in range(ARRIVAL_MIN - 1, ROAD_PREVIEW + 1):
		s += speed * float(sec if result.is_empty() else 1)
		var hops := 0
		while s > roads.e_len[e]:
			var next := _straight_edge(e)
			if next < 0 or hops >= 12 or roads.e_shut[e] < roads.e_len[e]:
				return result
			s -= roads.e_len[e]
			e = next
			lane = mini(lane, roads.e_lanes[e] - 1)
			hops += 1
		if roads.closed_at(e, s):
			return result
		var point := roads.point_at(e, s, roads.lane_offset(e, lane))
		if forward.dot((point - p).normalized()) < 0.45:
			return result
		result.append(Vector3(point.x, roads.height(e, s), point.y))
	return result


func _straight_edge(edge: int) -> int:
	var forward := roads.direction(edge, roads.e_len[edge])
	var best := 0.35
	var next := -1
	for e in roads.node_out[roads.e_b[edge]]:
		if e == roads.e_reverse[edge]:
			continue
		var dot := forward.dot(roads.direction(e, 0.0))
		var score := dot + (0.2 if roads.e_name[edge] != "" and roads.e_name[e] == roads.e_name[edge] else 0.0)
		if score > best:
			best = score
			next = e
	return next


func _head(c: Dictionary) -> float:
	return head_at(float(c["route"]["len"]), float(c["v"]), float(c["phase"]), t)


func _phase_visible(p: Vector3) -> bool:
	return not camera.is_position_behind(p) and _phase_view.has_point(camera.unproject_position(p + Vector3.UP))


## Relocation checks every slot, including a tail that can still be in view round a bend.
func _formation_in_view(c: Dictionary, head: float, n: int, view_offset := Vector3.ZERO) -> bool:
	var route: Dictionary = c["route"]
	var p := _route_point(route, head) - view_offset
	if not _phase_margin.has_point(camera.unproject_position(p + Vector3.UP)):
		return false
	var back: PackedFloat32Array = c["back"]
	var lat: PackedFloat32Array = c["lat"]
	for j in n:
		var pose := route_pose(route, head - back[j], lat[j])
		if _phase_visible(Vector3(pose.x, pose.y, pose.z) - view_offset):
			return true
	return false


static func _visual_family(c: Dictionary) -> StringName:
	return &"running_club" if c["kind"] == "run" else &"cycling_pack"


## Exposure follows the actual drawn members while the formation changes.
func _action_points(c: Dictionary) -> PackedVector3Array:
	var points := PackedVector3Array()
	var action: Dictionary = c["action"]
	if not bool(c["shown"]) or t - float(action.get("at", -INF)) >= ACTION_SECONDS:
		return points
	var pos: PackedVector3Array = c["pos"]
	var count := mini(int(c["n"]), int(LEAD[c["kind"]]))
	for j in count:
		var at := pos[j]
		if _phase_visible(at) and _action_sight_clear(at):
			points.append(at)
	return points


## The pack census uses the map's roof sightline and deck occlusion along the ortho camera ray.
func _action_sight_clear(at: Vector3) -> bool:
	if map == null or not map.has_method("roof_line_clear"):
		return true
	var focus_at := at + Vector3.UP
	var to_cam := camera.global_basis.z
	var origin := camera.project_ray_origin(camera.unproject_position(focus_at))
	return map.roof_line_clear(origin, focus_at) and not map.deck_hides(focus_at, to_cam)


func _performing() -> bool:
	return clubs.any(func(c: Dictionary) -> bool: return not (c["action"] as Dictionary).is_empty())


func moment_status() -> Dictionary:
	return _recency.status(false, _performing())


func _update_action(c: Dictionary, step := TICK) -> void:
	var action: Dictionary = c["action"]
	if action.is_empty() or t < float(action["at"]):
		return
	var age := t - float(action["at"])
	c["planned_moving"] = _moving
	if age >= ACTION_SECONDS:
		_end_action(c)
		return
	var tag: String = PERFORMANCE_TAGS[int(action["kind"])]
	if not bool(action["started"]):
		action["started"] = true
		Exposure.report(&"packs", _visual_family(c), action["id"], Exposure.Stage.ACTION,
				_action_points.bind(c), false, tag, Exposure.Moment.SMALL, 0, minimum_visible(c["kind"]))
	if _recency.needs_observation():
		_recency.observe(_action_points(c).size() >= minimum_visible(c["kind"]), step, _visual_family(c),
				Vector2(_player.x, _player.z), false)
	if not bool(action["said"]) and _phase_visible((c["pos"] as PackedVector3Array)[0]):
		action["said"] = true
		if float(c["line_t"]) < 4.0:
			c["line_t"] = 4.0
		var anchor := func() -> Vector3:
			return (c["pos"] as PackedVector3Array)[0] + Vector3.UP * 2.0 if bool(c["shown"]) else Vector3.INF
		_say(anchor, "", "club_performance", tag, BUBBLE, true)


func _end_action(c: Dictionary) -> void:
	var action: Dictionary = c["action"]
	if not action.is_empty():
		Exposure.report(&"packs", _visual_family(c), action["id"], Exposure.Stage.CLEARED)
		c["action"] = {}


static func _action_kind(c: Dictionary, prep: bool) -> ClubAction:
	return ClubAction.WATTS if c["kind"] == "ride" else ClubAction.WARMUP if prep else ClubAction.COACH


static func _space_for(c: Dictionary, span: Vector4, s: float) -> bool:
	var ride: bool = c["kind"] == "ride"
	var back: PackedFloat32Array = c["back"]
	var n := int(c["n"])
	var tail := back[mini(n, int(LEAD[c["kind"]])) - 1]
	return span.w >= (0.54 if ride else 0.87) and s - tail - 2.0 >= span.y \
			and s + float(c["v"]) * ACTION_SECONDS + 1.0 <= span.z


## A group that naturally arrives can perform on its existing phase. Use the same strip and
## performance locks as for a planned arrival, even while the player paces it.
func _perform_in_place(c: Dictionary, prep: bool, car2: Vector2) -> void:
	if not _performance_clear(c, car2, _moving):
		return
	var route: Dictionary = c["route"]
	var s := _head(c)
	var p := _route_point(route, s)
	var at := Vector2(p.x, p.z)
	if at.distance_squared_to(car2) > 55.0 * 55.0 or not Exposure.on_level(p, _player.y) \
			or not _phase_visible(p) or not _action_sight_clear(p):
		return
	var cells: Dictionary = route["cells"]
	var spans: PackedVector4Array = cells.get(_span_cell(at), PackedVector4Array())
	for span in spans:
		if absf(span.x - s) <= SPAN_STEP and _space_for(c, span, s):
			_begin_performance(c, p, 0.0, _action_kind(c, prep), span.w)
			return


## A candidate and its action must fit the verified strip. Test predicted camera entry
## and the current camera separately so both the old and new formations stay offscreen.
## Exposure.on_level compares the path to the nearby road and to the predicted arrival level.
func _plan_encounter(c: Dictionary, ahead: PackedVector3Array, prep: bool) -> void:
	var route: Dictionary = c["route"]
	var cells: Dictionary = route["cells"]
	var n := int(c["n"])
	var speed := float(c["v"])
	var ride: bool = c["kind"] == "ride"
	var arrivals := mini(ahead.size() - 1, ARRIVAL_MAX - ARRIVAL_MIN + 1)
	if arrivals <= 0:
		return
	var first := _encounter_rng.randi_range(0, arrivals - 1)
	var best := INF
	var chosen := Vector3.INF
	var start := 0.0
	var arrival := 0.0
	var width := 0.0
	for k in range(1, ahead.size()):
		var road := ahead[k]
		var road2 := Vector2(road.x, road.z)
		var lo := _span_cell(road2 - Vector2.ONE * SPAN_REACH)
		var hi := _span_cell(road2 + Vector2.ONE * SPAN_REACH)
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				var spans: PackedVector4Array = cells.get(Vector2i(x, y), PackedVector4Array())
				for span in spans:
					if not _space_for(c, span, span.x):
						continue
					var p := _route_point(route, span.x)
					var d := Vector2(p.x, p.z).distance_squared_to(road2)
					if d >= SPAN_REACH * SPAN_REACH or not Exposure.on_level(p, road.y):
						continue
					var score := d + (span.w * 12.0 if ride else 0.0)
					if score >= best:
						continue
					for j in arrivals:
						var i := 1 + (first + j) % arrivals
						if i > k or k - i > 6 or not Exposure.on_level(p, ahead[i].y):
							continue
						var rank := score + j * 12.0
						if rank >= best or not _projected_action(p, span.x, route, speed, ahead, i):
							continue
						if _formation_in_view(c, span.x - speed * float(i), n, ahead[0] - _player):
							continue
						var seconds := float(ARRIVAL_MIN - 1 + i)
						var now := span.x - speed * seconds
						if _formation_in_view(c, now, n):
							continue
						best = rank
						chosen = p
						start = now
						arrival = seconds
						width = span.w
						break
	if not chosen.is_finite():
		return
	c["phase"] = start - speed * t
	c["placed"] = int(c["placed"]) + 1
	_begin_performance(c, chosen, arrival, _action_kind(c, prep), width)


## Forecast some time inside the HUD margins as the car and formation continue past each other.
func _projected_action(at: Vector3, s: float, route: Dictionary, speed: float, ahead: PackedVector3Array, i: int) -> bool:
	var projected := at - (ahead[i] - _player) + Vector3.UP
	if _roadside_view.has_point(camera.unproject_position(projected)):
		return true
	if i + 2 >= ahead.size():
		return false
	projected = _route_point(route, s + speed * 2.0) - (ahead[i + 2] - _player) + Vector3.UP
	return _roadside_view.has_point(camera.unproject_position(projected))


func _begin_performance(c: Dictionary, at: Vector3, arrival: float, kind: ClubAction, width: float) -> void:
	c["planned_moving"] = _moving
	c["planned_at"] = Vector2(at.x, at.z)
	_occurrence += 1
	var id := "%s#%d" % [c["id"], _occurrence]
	c["action"] = {"id": id, "at": t + arrival, "kind": kind, "n": c["n"], "width": width, "started": false,
			"said": false}
	_recency.reset_action()
	Exposure.report(&"packs", _visual_family(c), id, Exposure.Stage.PLACED, null, false, "", Exposure.Moment.SMALL)
	if log_on:
		print("packs: encounter %s %s in %.0f s" % [id, PERFORMANCE_TAGS[kind], arrival])


## "14:00 day 5 · runs tempo_na_kawe 0, ... · rides ... · raves coffeechair_hoza 14 · lines 3".
func summary() -> String:
	var runs := PackedStringArray()
	var rides := PackedStringArray()
	for c in clubs:
		var s := "%s %d" % [c["id"], c["n"]]
		var route: Dictionary = c["route"]
		if route.is_empty():
			s += " (no route)"
		elif bool(c["on"]):
			var p := _route_point(route, head_at(float(route["len"]), float(c["v"]), float(c["phase"]), t))
			s += " @%.0f,%.0f" % [p.x, p.z]
		(runs if c["kind"] == "run" else rides).append(s)
	var rv := PackedStringArray()
	for r in raves:
		if bool(r["on"]):
			rv.append("%s %d" % [r["id"], r["n"]])
	return "%02d:%02d day %d · runs %s · rides %s · raves %s · lines %d · meets %d" % [int(_hour), int(fmod(_hour, 1.0) * 60.0),
			_weekday, ", ".join(runs), ", ".join(rides), ", ".join(rv) if not rv.is_empty() else "none", lines_said, meets]


## Is any of the pack within ACTIVE_R of the view (by its head: the pack is under LONGEST m long)?
func _club_near(c: Dictionary, eye: Vector2) -> bool:
	var route: Dictionary = c["route"]
	var head := head_at(float(route["len"]), float(c["v"]), float(c["phase"]), t)
	var p := _route_point(route, head)
	return Vector2(p.x, p.z).distance_to(eye) < ACTIVE_R


## A point `s` metres along a route (wrapping), with the heading as w: Vector4(x, y, z, yaw).
static func route_pose(route: Dictionary, s: float, lat := 0.0) -> Vector4:
	var cum: PackedFloat32Array = route["cum"]
	var pts: PackedVector2Array = route["pts"]
	var h: PackedFloat32Array = route["h"]
	var length := float(route["len"])
	var ss := fposmod(s, maxf(length, 0.001))
	var k := clampi(cum.bsearch(ss, true) - 1, 0, cum.size() - 2)
	var seg := maxf(cum[k + 1] - cum[k], 0.001)
	var f := clampf((ss - cum[k]) / seg, 0.0, 1.0)
	var dir := (pts[k + 1] - pts[k]) / seg
	var q := pts[k].lerp(pts[k + 1], f) + Vector2(-dir.y, dir.x) * lat
	return Vector4(q.x, lerpf(h[k], h[k + 1], f), q.y, atan2(-dir.x, -dir.y))


static func _route_point(route: Dictionary, s: float) -> Vector3:
	var p := route_pose(route, s)
	return Vector3(p.x, p.y, p.z)


## Every member's place now into the club's `pos` and `yaw`.
func _place_club(c: Dictionary) -> void:
	var route: Dictionary = c["route"]
	if route.is_empty():
		return
	var head := head_at(float(route["len"]), float(c["v"]), float(c["phase"]), t)
	var pos: PackedVector3Array = c["pos"]
	var yaw: PackedFloat32Array = c["yaw"]
	var lat: PackedFloat32Array = c["lat"]
	var back: PackedFloat32Array = c["back"]
	var run: bool = c["kind"] == "run"
	var action: Dictionary = c["action"]
	var age := t - float(action.get("at", INF))
	var progress := age / ACTION_SECONDS
	var active := progress > 0.0 and progress < 1.0
	var envelope := sin(PI * progress) if active else 0.0
	var kind: ClubAction = action.get("kind", ClubAction.COACH)
	var width := float(action.get("width", INF))
	var actors := int(LEAD[c["kind"]])
	var bunch: PackedInt32Array = c["bunch"]
	var drift: Vector2 = DRIFT[c["kind"]]
	var fine := FigureDetail.is_fine(_run_mm)
	for j in int(c["n"]):
		var along := head - back[j]
		if bunch[j] > 0:
			along += drift.x * sin(TAU * t / _drift_s(bunch[j]) + bunch[j] * 2.4) + drift.y * sin(TAU * t / _drift_s(j + 7) + j * 1.7)
		var side := lat[j]
		var turn := 0.0
		if active and j < actors:
			var slot := performance_slot(kind, j, progress, envelope, side)
			along += slot.x
			side = lerpf(side, clampf(slot.y, -width, width), minf(envelope * 4.0, 1.0))
			turn = slot.z
		var ps := route_pose(route, along, side)
		# A runner's bounce in the stride (the detailed figure's stride has its own).
		var y := ps.y + (absf(sin(t * 9.0 + j * 1.7)) * 0.06 if run and not fine else 0.0)
		pos[j] = Vector3(ps.x, y, ps.z)
		yaw[j] = ps.w + turn
	c["pos"] = pos
	c["yaw"] = yaw


## How long (s) number `k`'s falling back and catching up takes.
static func _drift_s(k: int) -> float:
	return lerpf(DRIFT_S.x, DRIFT_S.y, fposmod(k * 0.618034, 1.0))


## Continuous offsets return to the ordinary formation at each end of the action.
static func performance_slot(kind: ClubAction, j: int, u: float, envelope: float, side: float) -> Vector3:
	match kind:
		ClubAction.WARMUP:
			# Two rows bunch, take a step to each side and set off.
			var gather := smoothstep(0.0, 0.38, u) - smoothstep(0.45, 1.0, u)
			return Vector3((-1.8 + 0.45 * float(j >= 3)) * gather,
					side * (1.0 - 0.4 * envelope) + 0.48 * sin(TAU * u) * envelope, 0.0)
		ClubAction.COACH:
			# The leader checks behind. The front two rows overshoot, then step back in.
			var overshoot := smoothstep(0.05, 0.35, u) - smoothstep(0.42, 0.62, u)
			var along := -1.7 * envelope if j == 0 else 1.8 * overshoot
			return Vector3(along, side * (1.0 - 0.32 * envelope),
					(0.7 if j == 0 else -0.3) * envelope)
		_:
			# Stagger the two wheels before closing the gap sideways, then open out again.
			var stagger := smoothstep(0.0, 0.75, envelope)
			var narrow := smoothstep(0.25, 0.95, envelope)
			return Vector3((0.50 if j % 2 == 0 else -0.50) * stagger, side * (1.0 - 0.78 * narrow), 0.0)


## The packs' figures, 15 times a second while near the view.
func move_packs() -> void:
	var nr := 0
	var nd := 0
	var rbox := AABB()
	var dbox := AABB()
	var fine := FigureDetail.is_fine(_run_mm)
	for c in clubs:
		if not bool(c["near"]):
			continue
		_place_club(c)
		c["shown"] = true
		if not force and camera != null and _player.is_finite():
			_remember_view(c)
		var run: bool = c["kind"] == "run"
		var pos: PackedVector3Array = c["pos"]
		var yaw: PackedFloat32Array = c["yaw"]
		var shirt: PackedColorArray = c["shirt"]
		var tr: PackedFloat32Array = c["tr"]
		var looks: PackedFloat32Array = c["looks"]
		for j in int(c["n"]):
			if run:
				if nr >= _run_mm.instance_count:
					break
				Crowds.put(_run_buf, nr, pos[j], yaw[j], Crowds.STAND, shirt[j], tr[j] + (looks[j] if fine else 0.0))
				rbox = AABB(pos[j], Vector3.ZERO) if nr == 0 else rbox.expand(pos[j])
				nr += 1
			else:
				if nd >= _ride_mm.instance_count:
					break
				CityLife.put(_ride_buf, nd, pos[j], yaw[j], Vector3.ONE, shirt[j], tr[j] + looks[j])
				dbox = AABB(pos[j], Vector3.ZERO) if nd == 0 else dbox.expand(pos[j])
				nd += 1
	_send(_run_mm, _run_mmi, _run_buf, nr, rbox)
	_send(_ride_mm, _ride_mmi, _ride_buf, nd, dbox)


## The enlarged frame also covers the interval between 15 Hz pose updates.
func _remember_view(c: Dictionary) -> void:
	var pos: PackedVector3Array = c["pos"]
	if not _phase_margin.has_point(camera.unproject_position(pos[0] + Vector3.UP)):
		return
	for j in int(c["n"]):
		if _phase_visible(pos[j]):
			c["seen_t"] = t
			c["seen_moving"] = _moving
			c["seen_at"] = Vector2(_player.x, _player.z)
			return


## The dancers, 10 times a second at the raves near the view: a bounce on the beat and a sway.
func dance() -> void:
	var n := 0
	var box := AABB()
	for r in raves:
		if not bool(r["near"]):
			continue
		var slots: Array = r["slots"]
		var dj: Vector3 = r["dj"]
		if n < _dance_mm.instance_count:
			Crowds.put(_dance_buf, n, dj + Vector3(0, absf(sin(t * BEAT * PI)) * 0.05, 0), float(r["dj_yaw"]) + sin(t * 1.3) * 0.25,
					Crowds.BROAD, DJ_SHIRT, 0.2)
			box = AABB(dj, Vector3.ZERO) if n == 0 else box.expand(dj)
			n += 1
		for k in mini(int(r["n"]), slots.size()):
			if n >= _dance_mm.instance_count:
				break
			var s: Array = slots[k]
			var ph := float(s[2])
			var at: Vector3 = s[0]
			var bounce := absf(sin(t * BEAT * PI + ph)) * BOUNCE
			Crowds.put(_dance_buf, n, at + Vector3(0, bounce, 0), float(s[1]) + sin(t * BEAT * 0.5 * PI + ph) * SWAY, Crowds.STAND, s[3], s[4])
			box = box.expand(at)
			n += 1
	_send(_dance_mm, _dance_mmi, _dance_buf, n, box)


func _send(mm: MultiMesh, mmi: MultiMeshInstance3D, buf: PackedFloat32Array, n: int, box: AABB) -> void:
	mm.visible_instance_count = n
	if n > 0:
		InstanceBuffers.send(mm.get_rid(), buf)
		mm.custom_aabb = box.grow(1.5).expand(box.end + Vector3(0, 2.8, 0))
	if mmi.visible != (n > 0):
		mmi.visible = n > 0


## A pack's lines: the car close behind it (`car`), else a member's line now and then while it is
## on screen near the view; the club's name as a toast the first time the car meets it.
func _club_talk(c: Dictionary, step: float, eye: Vector2, car2: Vector2) -> void:
	var pos: PackedVector3Array = c["pos"]
	var n := int(c["n"])
	if n == 0:
		return
	var head: Vector3 = pos[0]
	var tail: Vector3 = pos[n - 1]
	var group := "run_club" if c["kind"] == "run" else "peleton"
	if car2 != Vector2.INF and not bool(c["met"]):
		var d := minf(car2.distance_to(Vector2(head.x, head.z)), car2.distance_to(Vector2(tail.x, tail.z)))
		if d < MEET_R:
			c["met"] = true
			meets += 1
			if hud != null and hud.has_method("ambient_toast"):
				var what := "Klub biegowy" if c["kind"] == "run" else "Peleton"
				var gloss := "Running club" if c["kind"] == "run" else "Cycling pack"
				hud.ambient_toast("%s %s" % [what, c["name"]], "%s: %s" % [gloss, c["gloss"]])
			if log_on:
				print("packs: the car meets %s (%.0f m)" % [c["name"], d])
	c["line_t"] = float(c["line_t"]) - step
	if float(c["line_t"]) > 0.0:
		return
	var close := car2 != Vector2.INF and car2.distance_to(Vector2(tail.x, tail.z)) < CAR_NEAR
	var seen: bool = eye.distance_to(Vector2(head.x, head.z)) < LINE_VIEW and (not on_screen.is_valid() or on_screen.call(head, 2.0))
	if not close and not seen:
		return
	c["line_t"] = _rng.randf_range(LINE_GAP.x, LINE_GAP.y)
	var j := (n - 1) if close else _rng.randi() % mini(n, 6)
	_say(func() -> Vector3: return (c["pos"] as PackedVector3Array)[mini(j, int(c["n"]) - 1)] + Vector3(0, 2.0, 0) if int(c["n"]) > 0 else Vector3.INF,
			"", group, "car" if close else "", BUBBLE, close, c)


## A rave's lines: the DJ to a slow car near the booth (`dj`), else a dancer now and then on screen.
func _rave_talk(r: Dictionary, step: float, eye: Vector2, car2: Vector2, kmh: float) -> void:
	var at: Vector3 = r["at"]
	var a2 := Vector2(at.x, at.z)
	if car2 != Vector2.INF and not bool(r["met"]) and car2.distance_to(a2) < MEET_R:
		r["met"] = true
		meets += 1
		if hud != null and hud.has_method("ambient_toast"):
			hud.ambient_toast("Kawowy rave przed COFFEECHAIR", "A coffee rave outside COFFEECHAIR")
	r["line_t"] = float(r["line_t"]) - step
	if float(r["line_t"]) > 0.0 or int(r["n"]) == 0:
		return
	var slow := car2 != Vector2.INF and car2.distance_to(a2) < RAVE_CAR and kmh < RAVE_KMH
	var seen: bool = eye.distance_to(a2) < LINE_VIEW and (not on_screen.is_valid() or on_screen.call(at, 2.0))
	if not slow and not seen:
		return
	r["line_t"] = _rng.randf_range(LINE_GAP.x, LINE_GAP.y)
	if slow and _rng.randf() < 0.6:
		var dj: Vector3 = r["dj"]
		_say(func() -> Vector3: return dj + Vector3(0, 2.2, 0), "DJ Espresso", "coffee_rave", "dj", RAVE_BUBBLE, true, r)
	else:
		var slots: Array = r["slots"]
		var p: Vector3 = slots[_rng.randi() % mini(int(r["n"]), slots.size())][0]
		_say(func() -> Vector3: return p + Vector3(0, 2.1, 0), "", "coffee_rave", "", RAVE_BUBBLE)


func _say(anchor: Callable, speaker: String, group: String, tag: String, accent: Color, prefer := false, pack: Variant = null) -> void:
	if dialogue == null:
		return
	var l: Array = dialogue.say_ambient(anchor, speaker, group, tag, 4.0, accent, 2.2, prefer or tag != "")
	if not l.is_empty():
		lines_said += 1
		if Exposure.active != null and tag in ["car", "dj"]:
			var source: Variant = pack.get("id", pack.get("at"))
			Exposure.active.record_line(&"packs", StringName(group), source, dialogue, anchor, false, tag)
		if log_on:
			print("packs: line %s/%s: %s" % [group, tag, l[0]])


## The pack or rave nearest a point (for --packs-now shots and the log): [kind, id, Vector3] or [].
func nearest_to(p: Vector2) -> Array:
	var best: Array = []
	var bd := INF
	for c in clubs:
		if (c["route"] as Dictionary).is_empty():
			continue
		var q := _route_point(c["route"], head_at(float(c["route"]["len"]), float(c["v"]), float(c["phase"]), t))
		var d := Vector2(q.x, q.z).distance_to(p)
		if d < bd:
			bd = d
			best = [c["kind"], c["id"], q]
	for r in raves:
		var a: Vector3 = r["at"]
		var d := Vector2(a.x, a.z).distance_to(p)
		if d < bd:
			bd = d
			best = ["rave", r["id"], a]
	return best


func _exit_tree() -> void:
	if _route_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_route_task)
		_route_task = -1
