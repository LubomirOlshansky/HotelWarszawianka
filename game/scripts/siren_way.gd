extends RefCounted
## Making way for a siren (F 2026-12-22, "smarter police" item 1; docs/design/police.md 4): what the
## town's cars do in front of a police car, an ambulance or an escort with its lights on, and how
## that car gets between them. traffic.gd owns the drivers and calls these; nothing here keeps state.
##
## - **The town** (`ask`): every car within reach ahead of the siren on its street, in any lane, and
##   on the street it turns into, slows down and pulls over to the side of its own lane: to the kerb,
##   or from the inmost of several lanes to the middle of the road, so a way opens between the
##   lanes. On a road of one lane each way the oncoming cars pull over to their kerb too. A car
##   stays within its lane's asphalt (`aside`), and goes back when the siren is past. None changes
##   lane for it: the cars that crossed over to the kerb lane shut the way they were to open.
## - **The siren's car** (`steer`): the place across the road nearest its own lane where its body
##   clears every slower car it would come up to, also over the centre line while nothing oncoming
##   is in that way. It only says where to drive: `_race_gap` and `_side_room` (traffic.gd) still
##   brake for and keep clear of every car by where it really is, so it waits until the way is open.
##
## Before, a car giving way in a street of one lane kept to the middle of it at 18 km/h, and the
## chaser sat behind it at that speed (measured on Hoża, 22 Dec 2026).

const Traffic := preload("res://scripts/traffic.gd")
const LaneMove := preload("res://scripts/lane_move.gd")

## How often a siren asks (every PERIOD-th tick of the traffic, each siren on its own).
const PERIOD := 6
## The siren is heard this many seconds of its speed ahead, within these metres.
const HEARD := 2.4
const REACH := Vector2(Traffic.YIELD_REACH, 60.0)
## A car pulled over keeps EDGE m to the edge of its lane, and rolls at ASIDE_SPEED m/s once it is
## within ASIDE_DONE m of there.
const EDGE := 0.1
const ASIDE_SPEED := 2.5
const ASIDE_DONE := 0.15
## Pulling over is steering: so many metres across for each metre on, at most TOWN_LANE_SPEED m/s;
## in a standing queue the wheels still edge over at ASIDE_CREEP m/s.
const ASIDE_SLOPE := 0.35
const ASIDE_CREEP := 0.35
## The most its nose turns off the road's line while it does.
const ASIDE_YAW := 0.15
## ... and that of a siren's car edging between them at a crawl, where a corner that swings out
## touches the car beside it.
const WAY_YAW := 0.12
## The siren's car looks (every LOOK_EVERY-th tick) LOOK s of its speed ahead for the cars to get by, within LOOK_REACH m.
const LOOK_EVERY := 4
const LOOK := 1.6
const LOOK_REACH := Vector2(18.0, 45.0)
## ... keeps CLEAR m from their sides (a way already taken is kept down to CLEAR_LEAST) and EDGE_OWN m from the edge of the asphalt ...
const CLEAR := 0.35
const CLEAR_LEAST := 0.2
## ... and to the car of another siren, which looks for its own way, CLEAR_SIREN m.
const CLEAR_SIREN := 0.6
const EDGE_OWN := 0.15
## ... and minds an oncoming car it would meet within MEET s.
const MEET := 2.5
const HOLD := 0.35

## The strips across the road taken by the cars ahead (low, high; the siren's middle may not be
## in one), kept between calls to spare the allocation.
static var _lo := PackedFloat32Array()
static var _hi := PackedFloat32Array()


## Siren driver p asks the town's cars ahead of it to make way.
static func ask(traffic: Traffic, p: Traffic.Driver) -> void:
	var graph := traffic.graph
	var reach := clampf(p.v * HEARD, REACH.x, REACH.y)
	var left := graph.e_s1[p.edge] - p.s
	if not p.in_conn:
		_ask_street(traffic, p.edge, p.ls, reach)
		if p.next_edge < 0 or left >= reach:
			return
		_ask_street(traffic, p.next_edge, graph.e_s0[p.next_edge] - 0.01, reach - left)
	elif p.next_edge >= 0:
		_ask_street(traffic, p.next_edge, p.ls, reach)


## `ask` with the switch off (traffic.gd SIREN_WAY): the cars of its own lane and of the one it
## turns into, YIELD_REACH m ahead.
static func ask_lane(traffic: Traffic, p: Traffic.Driver) -> void:
	var graph := traffic.graph
	for o: Traffic.Driver in traffic._lane_cars[p.reg]:
		if o != p and Traffic.gives_way(o) and o.ls > p.ls and o.ls - p.ls < Traffic.YIELD_REACH:
			o.yield_t = Traffic.YIELD_TIME
	if p.in_conn or p.next_reg < 0 or graph.e_s1[p.edge] - p.s >= Traffic.YIELD_REACH:
		return
	for o: Traffic.Driver in traffic._lane_cars[p.next_reg]:
		if Traffic.gives_way(o) and o.ls - graph.e_s0[p.next_edge] < Traffic.YIELD_REACH - (graph.e_s1[p.edge] - p.s):
			o.yield_t = Traffic.YIELD_TIME


static func _ask_street(traffic: Traffic, e: int, from: float, reach: float) -> void:
	var graph := traffic.graph
	for k in graph.e_lanes[e]:
		for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[e] + k]:
			if o.ls > from and o.ls - from < reach and Traffic.gives_way(o):
				o.yield_t = Traffic.YIELD_TIME
	var rev := graph.e_reverse[e]
	if rev < 0 or graph.e_lanes[e] > 1 or graph.e_lanes[rev] > 1:
		return
	var at := graph.e_len[e] - from
	for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[rev]]:
		if o.ls < at and at - o.ls < reach + o.v * HEARD and Traffic.gives_way(o):
			o.yield_t = Traffic.YIELD_TIME


## Where town car d stands across its road while it gives way (m right of its lane's line).
static func aside(traffic: Traffic, d: Traffic.Driver) -> float:
	var graph := traffic.graph
	var room := maxf((graph.e_lw[d.edge] - d.size.x) * 0.5 - EDGE, 0.0)
	return -room if d.lane == 0 and graph.e_lanes[d.edge] > 1 else room


## A frame of town car d pulling over, or going back once the siren is past (`aside`).
static func pull_over(traffic: Traffic, d: Traffic.Driver, dt: float) -> void:
	var to := aside(traffic, d) if d.yield_t > 0.0 and d.move_state == LaneMove.Move.FOLLOW else 0.0
	d.aside = move_toward(d.aside, to, clampf(d.v * ASIDE_SLOPE, ASIDE_CREEP, Traffic.TOWN_LANE_SPEED) * dt)


## The way across the road for siren driver d (a racer on a street), from where it is (`lat`, m right
## of the road's line): sets `swerve` (m beside its lane) and holds it HOLD s. None when nobody
## slower is in its way, or when there is no way through.
static func steer(traffic: Traffic, d: Traffic.Driver, lat: float) -> void:
	var graph := traffic.graph
	var e := d.edge
	var dev := lat - d.off
	var base := d.off_target + dev
	var half := d.size.x * 0.5
	var look := clampf(d.v * LOOK, LOOK_REACH.x, LOOK_REACH.y)
	_lo.clear()
	_hi.clear()
	var held := false
	for k in graph.e_lanes[e]:
		for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[e] + k]:
			var ahead := o.ls - d.ls
			if o == d or o.flees or ahead <= -(o.length + d.length) * 0.5 - 1.0 or ahead > look + (o.length + d.length) * 0.5 or o.v > d.v + 4.0:
				continue
			var at := traffic._lat_of(o, e)
			if o.yield_t > 0.0 and o.v > 1.0 and not o.in_conn and o.move_state == LaneMove.Move.FOLLOW and ahead > 0.0:
				at = graph.lane_offset(e, o.lane) + aside(traffic, o)
			var wide := half + o.size.x * 0.5 + (CLEAR_SIREN if o.lights else CLEAR)
			# (Its racing line may lead past the car here and into it further on: its lane counts too.)
			held = _strip(at, wide, base) or absf(d.off_target - at) < wide or held
	if not held:
		return
	var low := graph.lane_offset(e, 0) - graph.e_lw[e] * 0.5 + half + EDGE_OWN
	var high := graph.lane_offset(e, graph.e_lanes[e] - 1) + graph.e_lw[e] * 0.5 - half - EDGE_OWN
	var rev := graph.e_reverse[e]
	if rev >= 0 and graph.e_lanes[e] == 1 and graph.e_lanes[rev] == 1 and graph.e_s1[e] - d.s > look * 0.5:
		low -= graph.e_lw[rev]
		var end := graph.e_len[e] - d.s
		for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[rev]]:
			var ahead := end - o.ls
			if ahead > -(o.length + d.length) * 0.5 - 1.0 and ahead < look + (d.v + o.v) * MEET:
				var at := -traffic._lat_of(o, rev)
				if o.yield_t > 0.0 and o.v > 1.0 and not o.in_conn:
					at = -(graph.lane_offset(rev, 0) + aside(traffic, o))
				_strip(at, half + o.size.x * 0.5 + CLEAR, base)
	var best := INF
	var to := base + d.swerve
	if d.way_t > 0.0 and d.swerve != 0.0 and to >= low - 0.05 and to <= high + 0.05 and _free(to, CLEAR - CLEAR_LEAST):
		best = 0.0  # (the way it is on still holds: it keeps to it, straight past them all)
	elif _free(base):
		best = 0.0
		to = base
	for i in _lo.size() * 2:
		var x := _lo[i / 2] if i % 2 == 0 else _hi[i / 2]
		if x < low or x > high or absf(x - lat) + absf(x - base) * 0.5 >= best or not _free(x):
			continue
		best = absf(x - lat) + absf(x - base) * 0.5
		to = x
	if best == INF:
		# No way with CLEAR m to spare: the middle between two cars where it just fits.
		for lo in _lo:
			for hi in _hi:
				var x := (lo + hi) * 0.5
				if hi < lo or hi - lo > (CLEAR - CLEAR_LEAST) * 2.0 or x < low or x > high \
						or absf(x - lat) + absf(x - base) * 0.5 >= best or not _free(x, CLEAR - CLEAR_LEAST):
					continue
				best = absf(x - lat) + absf(x - base) * 0.5
				to = x
	if best == INF:
		return
	d.swerve = to - base
	d.swerve_t = HOLD
	d.way_t = HOLD


static func _strip(at: float, wide: float, base: float) -> bool:
	_lo.append(at - wide)
	_hi.append(at + wide)
	return base > at - wide and base < at + wide


static func _free(x: float, less := 0.001) -> bool:
	for i in _lo.size():
		if x > _lo[i] + less and x < _hi[i] - less:
			return false
	return true
