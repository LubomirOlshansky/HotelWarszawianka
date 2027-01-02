extends "res://scripts/closed_course.gd"
## One rally stage (rally.gd; docs/plans/2026-12-25-rally-stage.md): a way from a start to a finish, not a lap, up
## Karowa and back down the same road, with a circle round a barrel at each end. Read from data/rally_stages.json.
##
## The same questions as a closed course answers (`along`, `spot`, `pose`, `from_loop`, `shut`), so closed_race.gd's
## camera, its way back onto the course and its shut town work here unchanged. What differs: the way lies over itself (up
## and down are one road, and the viaduct crosses over it), so a place on the map alone says nothing. `at` is how far the
## car has come; everything is looked for a little behind it and a little ahead (BEHIND, AHEAD). Round a barrel the metres
## come from the angle wound (`wind`), so neither cutting the circle nor driving it twice moves them.
##
## A point every STEP m, each with its height (`level`: a deck and the road under it are told apart by coming from the
## point before), half the road's width and the way's heading.

const STAGES := "res://data/rally_stages.json"
const STEP := 1.0
## The car is looked for this far behind and ahead of where it was last (m), and on the way back after a reset.
const BEHIND := 12.0
const AHEAD := 22.0
## A circle counts between these metres off the barrel, at this speed (m/s) and over; it is done this much short of its
## whole angle (rad): the way out is open once the nose points to it.
const WIND := Vector2(2.2, 11.0)
const WIND_SPARE := 0.7
## Farther than this from the barrel (m) its circle is missed; the car is put back this far before it.
const MISSED := 15.0
const RUN_UP := 16.0
## A lane of the town is the stage's own when this share of it lies this near the way (m).
const OWN_SHARE := 0.55
const OWN_NEAR := 5.0
## A bend for the signs: the way turns more than BEND_LEAST (rad) in one go, at least BEND_RATE (rad/m).
const BEND_RATE := 0.018
const BEND_LEAST := 0.55
const BEND_GAP := 5.0
## A bend's number by its tightest radius (m): 1 a hairpin .. 5 fast.
const NUMBERS: Array[float] = [9.0, 14.0, 21.0, 32.0]


## A circle round a barrel: where, the metres of the stage it runs from and to, and the angle to wind (rad, to the left).
class Donut:
	var at := Vector2.ZERO
	var r := 5.0
	var colour := Color.RED
	var from := 0.0
	var to := 0.0
	var angle := TAU
	## The angle wound so far, and where the car was last seen from the barrel.
	var wound := 0.0
	var last := Vector2.INF
	var done := false


## The way: points, heights, half widths, headings (a node's yaw), a point each STEP m.
var way := PackedVector2Array()
var ys := PackedFloat32Array()
var halves := PackedFloat32Array()
var yaws := PackedFloat32Array()
var donuts: Array[Donut] = []
## [{at: m where it begins, turn: 1 left / -1 right, number: 1..5, angle: rad}]
var notes: Array[Dictionary] = []
var stands: Array = []
## Street-lamp feet among the stands, available on the prebuilt city too.
var crowd_lamps := PackedVector2Array()
## The crews' cars off the road: {"car", "at": [x, z], "yaw": degrees} or {"tent": colour, ...}.
var crews: Array = []
## Where no fence stands: [x, z, how far round it].
var open_at: Array = []
## Blocks off the way: {"line": [x, z, x, z, ...], "side", "m", "rows"} (rally_scene.gd `_bar`).
var bars: Array = []
## The fences' cloths: [brand, its ground, its letters].
var cloths: Array = []
var medals: Array = []
## The start line and the finish line (m).
var line_at := 0.0
var finish_at := 0.0
## How far the car has come (m).
var at := 0.0


static func stage_table() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STAGES))
	return parsed["stages"] if parsed is Dictionary and (parsed as Dictionary).has("stages") else []


## The stage `stage_id` on `lane_graph`; look at `error` before using it.
static func load_stage(lane_graph: LaneGraph, stage_id: String) -> RefCounted:
	for row: Dictionary in stage_table():
		if str(row["id"]) == stage_id:
			var s := new()
			s._lay_stage(lane_graph, row)
			return s
	var none := new()
	none.error = "no stage %s" % stage_id
	return none


func _lay_stage(lane_graph: LaneGraph, row: Dictionary) -> void:
	graph = lane_graph
	id = str(row["id"])
	version = int(row["version"])
	name = row["name"]
	laps = 1
	view = int(row["view"])
	town = false
	quiet = true
	open_way = true
	stands = row["stands"]
	for lamp: Array in row.get("crowd_lamps", []):
		crowd_lamps.append(Vector2(lamp[0], lamp[1]))
	crews = row.get("crews", [])
	open_at = row.get("no_fence", [])
	bars = row.get("bars", [])
	cloths = row["cloths"]
	medals = row["medals"]
	var legs_row: Array = row["legs"]
	var from := Vector2.INF  # where the way so far ends: the tangent point of the circle just left
	for i in legs_row.size():
		var leg: Dictionary = legs_row[i]
		if leg.has("way"):
			var pts: Array = []
			if from != Vector2.INF:
				pts.append([from.x, from.y, (leg["way"] as Array)[0][2]])
			pts.append_array(leg["way"])
			if i + 1 < legs_row.size():
				var end: Array = leg["way"][-1]
				var t := _touch(Vector2(end[0], end[1]), _place(legs_row[i + 1]["barrel"]), float(legs_row[i + 1]["r"]), 1.0)
				pts.append([t.x, t.y, end[2]])
			_curve(pts)
		else:
			var next: Array = (legs_row[i + 1]["way"] as Array)[0]
			from = _circle(leg, Vector2(next[0], next[1]))
	length = (way.size() - 1) * STEP
	line_at = float(row["start"])
	finish_at = length - float(row["finish"])
	for i in way.size():
		var a := way[maxi(i - 1, 0)]
		var d := way[mini(i + 1, way.size() - 1)] - a
		yaws.append(atan2(-d.x, -d.y))
	ys.resize(way.size())
	_find_bends()
	_shut_streets()


static func _place(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


## Where a straight line from `p` touches the circle round `c` that is then driven to the left (`sgn` 1), or, looked back
## from the end of the way out, where that way leaves it (-1).
static func _touch(p: Vector2, c: Vector2, r: float, sgn: float) -> Vector2:
	var to := c - p
	var far := maxf(to.length(), r + 0.01)
	return p + (to / far).rotated(sgn * asin(r / far)) * sqrt(far * far - r * r)


## A smooth line through `pts` [x, z, half], a point each STEP m, joined to the way so far.
func _curve(pts: Array) -> void:
	var line := PackedVector2Array()
	var wide := PackedFloat32Array()
	for i in pts.size() - 1:
		var a := _place(pts[maxi(i - 1, 0)])
		var b := _place(pts[i])
		var c := _place(pts[i + 1])
		var d := _place(pts[mini(i + 2, pts.size() - 1)])
		var n := maxi(2, ceili(b.distance_to(c) / 0.25))
		for k in n:
			var t := float(k) / n
			line.append(b.cubic_interpolate_in_time(c, a, d, t, b.distance_to(c), -maxf(a.distance_to(b), 0.01), b.distance_to(c) + maxf(c.distance_to(d), 0.01)))
			wide.append(lerpf(float(pts[i][2]), float(pts[i + 1][2]), t))
	line.append(_place(pts[-1]))
	wide.append(float(pts[-1][2]))
	_append(line, wide)


## The circle of `leg`, on to `next`; returns where it is left.
func _circle(leg: Dictionary, next: Vector2) -> Vector2:
	var d := Donut.new()
	d.at = _place(leg["barrel"])
	d.r = float(leg["r"])
	d.colour = Color(str(leg["colour"]))
	var a := (way[-1] - d.at).angle()
	var leave := _touch(next, d.at, d.r, -1.0)
	d.angle = fposmod(a - (leave - d.at).angle(), TAU)
	while d.angle < TAU * float(leg["turns"]) - 0.6:
		d.angle += TAU
	d.from = (way.size() - 1) * STEP
	var line := PackedVector2Array()
	var wide := PackedFloat32Array()
	var n := ceili(d.angle * d.r / 0.25)
	for k in n + 1:
		line.append(d.at + Vector2.from_angle(a - d.angle * k / n) * d.r)
		wide.append(3.0)
	_append(line, wide)
	d.to = (way.size() - 1) * STEP
	donuts.append(d)
	return leave


## `line` onto the way, resampled to STEP.
func _append(line: PackedVector2Array, wide: PackedFloat32Array) -> void:
	if way.is_empty():
		way.append(line[0])
		halves.append(wide[0])
	var last := way[-1]
	for i in line.size():
		while last.distance_to(line[i]) >= STEP:
			last = last.move_toward(line[i], STEP)
			way.append(last)
			halves.append(wide[i])


## The heights, from the start on: `height` is (x, z, near) -> y, `first` the ground at the start.
func level(height: Callable, first: float) -> void:
	var near := first
	for i in way.size():
		near = height.call(way[i].x, way[i].y, near)
		ys[i] = near


## Back to the start: no metres driven, no angle wound.
func begin() -> void:
	at = line_at - 6.0
	for d in donuts:
		d.wound = 0.0
		d.last = Vector2.INF
		d.done = false


## The car stands before circle `d` again: what was wound so far is gone (driving past a barrel again and again is no circle).
func unwind(d: Donut) -> void:
	d.wound = 0.0
	d.last = Vector2.INF
	at = maxf(d.from - RUN_UP, line_at)


## The car has driven past circle `d` and away.
func missed(d: Donut, p: Vector2) -> bool:
	return d != null and d.last != Vector2.INF and p.distance_to(d.at) > MISSED


## A test starts at metre `m`: the circles before it are driven.
func skip_to(m: float) -> void:
	at = m
	for d in donuts:
		d.done = d.to <= m


## The circle the car is at now, or null: from a few metres before it until it is done.
func donut_now() -> Donut:
	for d in donuts:
		if not d.done:
			return d if at >= d.from - 4.0 else null
	return null


## The car is at `p` with speed `v` (m/s): its metres, and the angle round a barrel. Returns "round" when a circle is just done.
func follow(p: Vector3, v: float) -> String:
	var d := donut_now()
	var xz := Vector2(p.x, p.z)
	if d == null:
		var m := _look_for(xz, p.y)
		# Never past a circle that isn't driven yet.
		for o in donuts:
			if not o.done:
				m = minf(m, o.from)
				break
		at = m
		return ""
	var off := xz - d.at
	if d.last != Vector2.INF and off.length() > WIND.x and off.length() < WIND.y:
		d.wound = maxf(d.wound - d.last.angle_to(off), 0.0)  # to the left the angle falls (z points down the map); to the right wins nothing
	d.last = off
	at = lerpf(d.from, d.to, clampf(d.wound / d.angle, 0.0, 1.0))
	if d.wound >= d.angle - WIND_SPARE:
		d.done = true
		at = d.to
		return "round"
	return ""


## The metres of the way nearest to `p` at about height `y`, not far from where the car was.
func _look_for(p: Vector2, y: float) -> float:
	var best := clampi(roundi(at / STEP), 0, way.size() - 1)
	var least := INF
	for i in range(maxi(floori((at - BEHIND) / STEP), 0), mini(ceili((at + AHEAD) / STEP), way.size() - 1) + 1):
		var d := p.distance_squared_to(way[i])
		if absf(ys[i] - y) > 3.0:
			d += 400.0
		if d < least:
			least = d
			best = i
	return best * STEP


# --- what a closed course answers ------------------------------------------------------------

func along(p: Vector2) -> float:
	return at if donut_now() != null else _look_for(p, _y(at))


func _i(m: float) -> int:
	return clampi(roundi(m / STEP), 0, way.size() - 1)


func _y(m: float) -> float:
	return ys[_i(m)]


func half_at(m: float) -> float:
	return halves[_i(m)]


func point(m: float) -> Vector2:
	return way[_i(m)]


func way_at(m: float) -> Vector2:
	var yaw := yaws[_i(m)]
	return Vector2(-sin(yaw), -cos(yaw))


## The metres themselves: the way has no lanes.
func spot(m: float, _lane := 0) -> Array:
	return [clampf(m, 0.0, length)]


func pose(spot_at: Array) -> Transform3D:
	var i := _i(spot_at[0])
	return Transform3D(Basis(Vector3.UP, yaws[i]), Vector3(way[i].x, ys[i], way[i].y))


func from_loop(p: Vector2) -> float:
	var d := donut_now()
	if d != null and p.distance_to(d.at) < d.r + 5.0:
		return -1.0
	var m := along(p)
	return p.distance_to(point(m)) - half_at(m)


func legs() -> int:
	return 1


## The way as the offer card draws it.
func driven(step: float) -> Array:
	var out: Array = []
	for i in range(0, way.size(), maxi(roundi(step / STEP), 1)):
		out.append([way[i], halves[i]])
	return out


# --- the signs and the streets ---------------------------------------------------------------

func _find_bends() -> void:
	var from := -1
	var turned := 0.0
	var tight := 0.0
	var quiet_for := 0.0
	for i in range(4, way.size() - 4):
		var rate := wrapf(yaws[i + 4] - yaws[i - 4], -PI, PI) / (8.0 * STEP)
		var round_barrel := donuts.any(func(d: Donut) -> bool: return i * STEP > d.from - 5.0 and i * STEP < d.to + 5.0)
		var turns := absf(rate) > BEND_RATE and not round_barrel and (from < 0 or signf(rate) == signf(turned))
		if turns:
			if from < 0:
				from = i
				turned = 0.0
				tight = 0.0
			turned += rate * STEP
			tight = maxf(tight, absf(rate))
			quiet_for = 0.0
		elif from >= 0:
			quiet_for += STEP
			if quiet_for > BEND_GAP or signf(rate) == -signf(turned) and absf(rate) > BEND_RATE or round_barrel:
				if absf(turned) > BEND_LEAST:
					var number := 1
					while number <= NUMBERS.size() and 1.0 / tight > NUMBERS[number - 1]:
						number += 1
					notes.append({"at": from * STEP, "turn": signf(turned), "number": number, "angle": absf(turned)})
				from = -1


## The town's lanes that lie on the way, and every lane that leads onto them or off them.
func _shut_streets() -> void:
	var own: Dictionary[int, bool] = {}
	var box := Rect2(way[0], Vector2.ZERO)
	for p in way:
		box = box.expand(p)
	box = box.grow(OWN_NEAR)
	for e in graph.e_a.size():
		var a := graph.node_pos[graph.e_a[e]]
		var b := graph.node_pos[graph.e_b[e]]
		if not box.has_point(a) and not box.has_point(b):
			continue
		var on := 0
		var n := maxi(2, ceili(graph.e_len[e] / 4.0))
		for k in n:
			var p := graph.point_at(e, graph.e_len[e] * (k + 0.5) / n, 0.0)
			for i in range(0, way.size(), 3):
				if p.distance_squared_to(way[i]) < OWN_NEAR * OWN_NEAR:
					on += 1
					break
		if float(on) / n >= OWN_SHARE:
			own[e] = true
	var seen: Dictionary[int, bool] = {}
	for e in own:
		seen[e] = true
		for n: int in [graph.e_a[e], graph.e_b[e]]:
			for f: int in graph.node_out[n] + graph.node_in[n]:
				seen[f] = true
	shut = PackedInt32Array(seen.keys())
	shut.sort()
