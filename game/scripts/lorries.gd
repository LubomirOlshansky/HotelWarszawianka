extends RefCounted
## Long-haul lorries in the town's traffic (F, 2026-12-23: "на трасах додати дальнобойщиків, що їдуть"):
## where they may drive, how the trailer follows its tractor, and what each one looks like.
##
## A lorry is one Driver of the BUS kind (models.gd BUS_LORRY), so it is one instance of the buses'
## MultiMesh (+0 draw calls). traffic.gd drives it by its middle, like every car. After each step
## `pose` finds the hitch (the kingpin) on the lane ahead of the middle, points the tractor along
## the lane and drags the trailer's axles after the hitch, so the trailer cuts a bend as a real one
## does. `write` puts the instance at the hitch with the tractor's heading; the angle of the trailer,
## the company and the shapes of cab and trailer ride in the instance's paint channels, and
## lorry.gdshaderinc bends the mesh by it.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Tiers := preload("res://scripts/tiers.gd")

## At most this many out at once, and the share of the spawns on their roads that are lorries: the
## through roads (primary: Wisłostrada, Trasa Łazienkowska) and the other wide avenues.
const MOST := 3
const CHANCE_THROUGH := 0.12
const CHANCE_AVENUE := 0.035
## The measures (m), from the hitch: the tractor's front, the trailer's front and rear, and the middle
## of its three axles behind the hitch. Together 16.5 m, the longest a lorry may be on Polish roads.
const FRONT := 4.5
const TRAILER_FRONT := 1.6
const REAR := 12.0
const AXLES := 7.7
const LENGTH := FRONT + REAR
## The hitch is this far ahead of the lorry's middle, the tractor's front axle this far ahead of it.
const HITCH := LENGTH * 0.5 - FRONT
const STEER := 3.1
## The cab behind which the tractor's box ends (from the hitch), for the player's collisions.
const CAB_BACK := -2.1
## It never folds further than this (rad), and turns at this share of a car's speed in a bend.
const FOLD := 1.25
const TURN_PACE := 0.7
## A crossing car waits this long (s) for a standing lorry, or a lorry for it, before the town's rule
## for knots lets it through (others: 8 s).
const PATIENCE := 40.0
## A turn it can make: nearly straight on, or a junction curve of at least this radius (m).
const STRAIGHT := 0.35
const RADIUS := 12.0
## From every lorry road a lorry can go on for at least this far (m) without a turn it can't make.
const RUN := 600.0
## `liking` of a road or a turn no lorry fits.
const UNFIT := 0.000001
const ROADS := "res://data/lorry_roads.json"
## The packing of the paint channels (lorry.gdshaderinc has the other half): red + 2 x the fold's step,
## green + 2 x the look, blue + 2 x the company (after the couriers').
const FOLD_STEPS := 8191.0
const CABS := 3
const TRAILERS := 4

## Per edge: 1 where a lorry may drive, 2 on a through road, 0 elsewhere.
var roads := PackedByteArray()
## Per edge: how far a lorry can go on from its start (m; INF: for ever, 0: no road for it).
var run := PackedFloat32Array()
## Per edge: 1 where no lorry may drive (`banned`).
var closed := PackedByteArray()
## Per edge: 1 where a lorry on its way out of town goes on by it: too near the map's edge to be a lorry
## road (RUN), or behind the roadworks there.
var leaves := PackedByteArray()
## Streets no lorry takes, wide or not: a weight limit of their own, or the showpiece centre streets with
## trams and crowds (lorry_roads.json).
var keep_off := []
## The city's zones closed to lorries day and night (x, z rings), and the streets they end at, which are
## open (F, 2026-12-25: "шо би тракі ці їздили там де їм мона").
var zones: Array[PackedVector2Array] = []
var border := []
## The zones that are one stretch with a sign of its own: closed on a border street too.
var signs: Array[PackedVector2Array] = []
var out := 0
## How many may be out (main.gd --lorries=N; 0 none), and a share of the chances above (tests: more).
var most := MOST
var eager := 1.0
var graph: LaneGraph
var _rng := RandomNumberGenerator.new()


## --lorries=N: at most N at once, and far more eager to come, so a shot or a test meets one soon.
func ask(count: int) -> void:
	if count >= 0:
		most = count
		eager = 8.0


## The lorry roads of a graph: wide enough, and a lorry on one can go on for RUN m by roads and turns
## fit for it, so it does not have to turn round or squeeze into a side street in front of the player.
func setup(lane_graph: LaneGraph) -> void:
	graph = lane_graph
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROADS))
	keep_off = rules["keep_off"]
	border = rules["border"]
	zones.clear()
	signs.clear()
	for zone: Dictionary in rules["zones"]:
		var ring := PackedVector2Array()
		for i in range(0, zone["ring"].size(), 2):
			ring.append(Vector2(zone["ring"][i], zone["ring"][i + 1]))
		zones.append(ring)
		if zone.has("sign"):
			signs.append(ring)
	_rng.seed = 2034
	var n := graph.e_a.size()
	roads.resize(n)
	roads.fill(0)
	run.resize(n)
	run.fill(0.0)
	var ways := {}  # edge -> the wide roads it can turn into
	closed.resize(n)
	leaves.resize(n)
	leaves.fill(0)
	for e in n:
		closed[e] = int(banned(e))
		var kind := graph.e_through[e]
		if (kind > 0 or (graph.e_class[e] == 0 and graph.e_lanes[e] >= 2)) and graph.e_shut[e] == INF \
				and closed[e] == 0:
			roads[e] = 2 if kind == 1 else 1
			run[e] = INF
			ways[e] = PackedInt32Array()
	for e: int in ways:
		for f in graph.node_out[graph.e_b[e]]:
			if ways.has(f) and can_turn(e, f):
				ways[e].append(f)
	# Peel off the roads that lead nowhere, the last one first: what stays goes on for ever, and each
	# peeled road's run is its own length and the longest run after it.
	var again := true
	while again:
		again = false
		for e: int in ways:
			if run[e] < INF:
				continue
			var most := 0.0
			for f: int in ways[e]:
				most = maxf(most, run[f])
			if most < INF:
				run[e] = graph.e_len[e] + most
				again = true
	_keep_ways_out(ways)
	for e: int in ways:
		if run[e] < RUN:
			run[e] = 0.0
			roads[e] = 0


## Drops the roads that end only at streets closed to lorries or too small for them: the lorry would
## have to go on into one. What stays goes on for ever or leaves by the map's edge.
func _keep_ways_out(ways: Dictionary) -> void:
	var out_of_town := {}
	for e: int in ways:
		if run[e] == INF or _at_edge(e):
			out_of_town[e] = true
	var again := true
	while again:
		again = false
		for e: int in ways:
			if not out_of_town.has(e) and Array(ways[e]).any(func(f: int) -> bool: return out_of_town.has(f)):
				out_of_town[e] = true
				again = true
	for e: int in ways:
		if out_of_town.has(e):
			leaves[e] = 1
		else:
			run[e] = 0.0


## Whether edge e ends at the map's edge: nothing after it, or its road goes on behind the roadworks there.
func _at_edge(e: int) -> bool:
	var works := false
	for f in graph.node_out[graph.e_b[e]]:
		if f != graph.e_reverse[e] and graph.e_shut[f] < INF and closed[f] == 0 and can_turn(e, f):
			leaves[f] = 1
			works = true
	return works or graph.node_out[graph.e_b[e]].size() == int(graph.e_reverse[e] >= 0)


## Whether edge e is closed to lorries: kept off by name, or in one of the zones, wholly or in part.
func banned(e: int) -> bool:
	if graph.e_name[e] in keep_off:
		return true
	var rings := signs if graph.e_name[e] in border else zones
	for share: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var at := graph.point_at(e, graph.e_len[e] * share, 0.0)
		for ring in rings:
			if Geometry2D.is_point_in_polygon(at, ring):
				return true
	return false


## Whether a lorry can turn from the end of edge e into edge f.
func can_turn(e: int, f: int) -> bool:
	if f == graph.e_reverse[e]:
		return false
	var turn := absf(graph.direction(e, graph.e_s1[e]).angle_to(graph.direction(f, graph.e_s0[f])))
	if turn < STRAIGHT:
		return true
	var lane := graph.e_lanes[e] / 2
	var curve := graph.connector(e, lane, f, graph.next_lane(e, lane, f))
	return LaneGraph.bezier_length(curve) / turn >= RADIUS


## How much a lorry on edge e likes the way on into f, times the town's own liking for it: a road it
## can stay on, one that goes on for ever before one that ends or leaves town; a road or a turn unfit for
## it only when nothing else is open, and never one closed to it.
func liking(e: int, f: int) -> float:
	if closed[f] != 0:
		return 0.0
	if (roads[f] == 0 and leaves[f] == 0) or not can_turn(e, f):
		return UNFIT
	return (1.0 if run[f] == INF else 0.02) * (3.0 if roads[f] == 2 else 1.0)


## Whether the spawn of a car at s on edge e is a lorry instead (its own dice, so every other car's
## stay the same). None at the Blocks level: a lorry folds its cab and trailer out of one mesh of them all, and
## blocks made of that mesh would be a mix of every one.
func wants(e: int, s: float) -> bool:
	if roads[e] == 0 or Tiers.blocks:
		return false
	var chance := CHANCE_THROUGH if roads[e] == 2 else CHANCE_AVENUE
	return _rng.randf() < chance * eager and out < most and s - graph.e_s0[e] > LENGTH * 0.5 and graph.e_s1[e] - s > LENGTH * 0.5


## The metres a lorry has to the stop line when there is no room for the whole of it beyond the junction
## (INF: go): with its trailer left in the box it would shut the crossing for everybody.
func box_gap(d: Traffic.Driver, traffic: Traffic) -> float:
	var left := graph.e_s1[d.edge] - d.s - LENGTH * 0.5
	if d.next_edge < 0 or left < -1.0 or left > 30.0:
		return INF
	var start := graph.e_s0[d.next_edge]
	for o: Traffic.Driver in traffic._lane_cars[d.next_reg]:
		if o != d and o.v < 1.5 and not o.in_conn and o.ls - o.length * 0.5 - start < LENGTH + 2.0:
			return maxf(left, 0.0)
	return INF


## Whether a lorry is one of the two that wait for each other at a crossing: `d`, or the car in its way.
## A racer or a crazy driver in the way (traffic.gd `racing_mode`) is not waited for: neither gives way as
## town cars do. One stopped askew beside a lorry's nose behind Kebabulo, and the three stood 67 s.
func between(d: Traffic.Driver) -> bool:
	var other := instance_from_id(d.cross_traffic) as Traffic.Driver if d.cross_traffic != 0 else null
	if other != null and Traffic.racing_mode(other):
		return false
	return d.lorry or (other != null and other.lorry)


## A lorry's company, cab, cab paint and trailer (fleet_looks.gd LORRY_LIVERIES).
func dress(d: Traffic.Driver) -> void:
	paint(d, FleetLooks.pick_lorry(_rng.randi() % 100), _rng.randi())


static func paint(d: Traffic.Driver, company: int, roll: int) -> void:
	var livery: Dictionary = FleetLooks.LORRY_LIVERIES[company]
	d.paint = livery["body"]
	var colours: Array = livery["cabs"]
	var trailers: Array = livery["trailers"]
	# Most long-haul cabs are the tall sleeper; the older square one and the low one are rarer.
	var turn := roll % 20
	var cab := 0 if turn < 12 else (2 if turn < 17 else 1)
	var look: int = cab + CABS * int(trailers[(roll / 7) % trailers.size()]) \
			+ CABS * TRAILERS * int(colours[(roll / 31) % colours.size()])
	d.upload_paint = Color(d.paint.r, d.paint.g + 2.0 * look, d.paint.b + 2.0 * (FleetLooks.LIVERIES.size() + company))


## The point `ahead` m along d's way (traffic.gd `_way_at`), straight on from the end of its next
## street: a roundabout's streets can be shorter than a tractor, and the way beyond isn't chosen yet.
static func _on_way(d: Traffic.Driver, traffic: Traffic, ahead: float) -> Vector2:
	var g := traffic.graph
	var p := traffic._way_at(d, ahead)
	if d.next_edge < 0:
		return p
	var to_next := d.conn_len + (-d.cu if d.in_conn else g.e_s1[d.edge] - d.s)
	var past := ahead - to_next - (g.e_len[d.next_edge] - g.e_s0[d.next_edge])
	return p + g.direction(d.next_edge, g.e_len[d.next_edge]) * past if past > 0.0 else p


## Puts the tractor and the trailer of `d`, whose middle traffic.gd has just moved to `p` on its lane:
## the hitch and the front axle on the lane ahead, the trailer's axles dragged after the hitch. `d.pos`
## and `d.yaw` become the middle and the heading of the whole, nose to tail, for the others' looks.
static func pose(d: Traffic.Driver, traffic: Traffic, p: Vector2) -> void:
	var g := traffic.graph
	var way := Vector2(-sin(d.yaw), -cos(d.yaw))
	if d.hitch == Vector2.INF:
		way = g.direction(d.edge, d.s)
		d.cab_yaw = atan2(-way.x, -way.y)
	if not d.in_conn and d.next_edge < 0 and d.s + HITCH + STEER > g.e_len[d.edge]:
		# The road ends here (the map's edge): straight on.
		d.hitch = p + way * HITCH
	else:
		var hitch := _on_way(d, traffic, HITCH)
		var ahead := _on_way(d, traffic, HITCH + STEER) - hitch
		if d.hitch == Vector2.INF or hitch.distance_squared_to(d.hitch) > 64.0:
			d.axles = hitch - way * AXLES
		d.hitch = hitch
		if ahead.length_squared() > 1.0:
			d.cab_yaw = lerp_angle(d.cab_yaw, atan2(-ahead.x, -ahead.y), 0.5)
	var pull := (d.hitch - d.axles).normalized()
	var yaw := d.cab_yaw + clampf(angle_difference(d.cab_yaw, atan2(-pull.x, -pull.y)), -FOLD, FOLD)
	pull = Vector2(-sin(yaw), -cos(yaw))
	d.axles = d.hitch - pull * AXLES
	d.trail_yaw = yaw
	var nose := d.hitch + Vector2(-sin(d.cab_yaw), -cos(d.cab_yaw)) * FRONT
	var tail := d.hitch - pull * REAR
	var whole := nose - tail
	d.yaw = atan2(-whole.x, -whole.y)
	d.pos.x = (nose.x + tail.x) * 0.5
	d.pos.z = (nose.y + tail.y) * 0.5


## The lorry's instance at slot offset b of the buses' buffer: at the hitch, facing as the tractor.
static func write(d: Traffic.Driver, buf: PackedFloat32Array, b: int) -> void:
	var z := d.clip
	var c := cos(d.cab_yaw)
	var s := sin(d.cab_yaw)
	# At the map's edge it shortens towards its tail, as every car does.
	var back := REAR * (1.0 - z)
	buf[b] = c
	buf[b + 2] = s * z
	buf[b + 3] = d.hitch.x + s * back
	buf[b + 8] = -s
	buf[b + 10] = c * z
	buf[b + 11] = d.hitch.y + c * back
	buf[b + 12] = d.upload_paint.r + 2.0 * roundf((angle_difference(d.cab_yaw, d.trail_yaw) / PI + 0.5) * FOLD_STEPS)


## The two boxes the player's car can hit, in the frame of a body at the middle of the trailer
## (traffic.gd `_bodies_step`): the trailer's transform and size, then the cab's local ones.
static func boxes(d: Traffic.Driver) -> Array:
	var trailer := Transform3D(Basis(Vector3.UP, d.trail_yaw), Vector3(d.hitch.x, d.pos.y, d.hitch.y)) \
			* Transform3D(Basis.IDENTITY, Vector3(0.0, d.size.y * 0.5 + 0.1, (REAR - TRAILER_FRONT) * 0.5))
	var cab := Transform3D(Basis(Vector3.UP, d.cab_yaw), Vector3(d.hitch.x, d.pos.y, d.hitch.y)) \
			* Transform3D(Basis.IDENTITY, Vector3(0.0, d.size.y * 0.5 + 0.1, (CAB_BACK - FRONT) * 0.5))
	return [trailer, Vector3(d.size.x, d.size.y, REAR + TRAILER_FRONT),
			trailer.affine_inverse() * cab, Vector3(d.size.x, d.size.y, FRONT + CAB_BACK)]
