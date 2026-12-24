extends RefCounted
## Pościg (docs/design/eventful-drives.md, pack 1 step 5): the police chase someone else. A dark
## Pasatini 1.9 TDJ tears past the player's car with a patrol car behind it, lights and siren on, and
## both are gone. It is no chase of the player's: no card, no toast, no respect, and a bump into
## either car is an ordinary one.
##
## road_life.gd owns it, in the emergency vehicles' slot (never beside an ambulance, a fire engine or
## the wedding), and steps it at 4 Hz. Both cars are traffic.gd's racers on one bounded route which
## runs along the player's road past them, so the Pasatini goes round slower cars and the traffic
## pulls over for the patrol's lights (the Pasatini alone doesn't: `flees`).
##
## Two racers would not arrive together, so each step sets their top speeds from the gap between them
## (`_pace`): the patrol closes up to GAP m and stays there, and the Pasatini eases off when it falls back.
##
## **The shared police cars.** The patrol is one unit of police.gd's pool (`pursuit_car`, role
## "pursuit"): it sees nothing, starts and joins nothing, and only sets off while PURSUIT_SPARE units
## stay free for a chase of the player.
##
## Once the player has seen it, `seen` hands the Pasatini's paint to crash_scenes.gd, whose next big
## scene may be the same car pulled over ("caught").

const Exposure := preload("res://scripts/street_exposure.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")

const KIND := &"police_pursuit"
## False: none but --pursuit=now's (the switch for a phone that can't afford it).
const ON := true
## The share of the emergency slot's runs that are a pursuit, while it has rested.
const SHARE := 0.4
## Where the Pasatini starts (m back along the player's road, out of sight); a test's, maybe in view.
const BACK := Vector2(110.0, 170.0)
const BACK_NEAR := Vector2(45.0, 65.0)
## The patrol behind the Pasatini, middle to middle (m), and where the Pasatini starts to ease off.
const GAP := 15.0
const GAP_LONG := 22.0
## The Pasatini's top speed (m/s, 86 km/h), pull and corner grip; the patrol may be CATCH_UP m/s faster.
const TOP := 24.0
const ACCEL := 4.5
const LAT := 7.0
const CATCH_UP := 5.0
## The patrol pulls harder and drives closer than a racer does (s behind the car it follows), or a slower
## car they go round would part them.
const PATROL_ACCEL := 6.0
const PATROL_HEADWAY := 0.2
const START_SPEED := 15.0
## The least it eases off to while the patrol is far behind, as a share of TOP.
const EASE := 0.65
## Where they head: a graph node so far beyond the player (m, straight; by road at most ROUTE m), and
## another one from where they are when they come within NEXT_LEG m of it.
const LEG := Vector2(700.0, 1200.0)
const ROUTE := 2600.0
const NEXT_LEG := 120.0
## They need two lanes the same way from their start to WIDE m past the player (nobody gets by on one), a
## junction's link shorter than LINK m aside. A pair still out of sight after GIVE_UP s stuck in traffic
## and goes, or its siren would wail behind the player for nothing.
const WIDE := 120.0
const LINK := 15.0
const GIVE_UP := 35.0
## It is over LIFE s after it set off, or AWAY s after both cars left the picture ahead of the player,
## or FAR m away. Still in view then, the lights go off and they drive on as traffic, LINGER s at most.
const LIFE := 75.0
const AWAY := 3.0
const FAR := 420.0
const LINGER := 40.0
## The patrol has lost it (the player stood in its way or rammed it): PARTED m apart for PARTED_TIME s,
## it calms down before the player's eyes instead of flashing beside them.
const PARTED := 60.0
const PARTED_TIME := 5.0

## road_life.gd: the graph, the traffic, the police, the player's road, the memory of moments.
var life: Node
## func(paint: Color): the player has seen a chase of a Pasatini in this paint.
var seen := Callable()
var on := ON
## The pursuit on the street: {runaway, patrol, generations, paint, age, away, parted, done, linger, met}; {}: none.
var out := {}
var sent := 0


func _init(owner: Node) -> void:
	life = owner


## A chase is on the road (its cars may still be there after it, driving on as traffic).
func running() -> bool:
	return not out.is_empty() and not bool(out["done"])


## Sends the pair up behind the player (`near`: a test's, maybe in view). True if it set off.
func send(near: bool) -> bool:
	if not out.is_empty():
		return false
	var graph: RefCounted = life.graph
	var traffic: Traffic = life.traffic
	var rng: RandomNumberGenerator = life._rng
	var road: Dictionary = life._player_road()
	if road.is_empty():
		return false
	var span := BACK_NEAR if near else BACK
	var back := rng.randf_range(span.x, span.y)
	var first: Dictionary = life._behind(int(road["e"]), float(road["s"]), back)
	if first.is_empty():
		return false
	var second: Dictionary = life._behind(int(first["e"]), float(first["s"]), GAP)
	if second.is_empty():
		return false
	for spot: Dictionary in [first, second]:
		var e: int = spot["e"]
		var s: float = spot["s"]
		var at: Vector2 = graph.point_at(e, s, graph.lane_offset(e, 0))
		if not traffic.lane_free(e, 0, s - 5.0, s + 5.0, 2.0) \
				or (not near and traffic.on_screen(Vector3(at.x, graph.height(e, s), at.y), 1.6)):
			return false
	var goal: Dictionary = life._node_ahead(int(road["e"]), float(road["s"]), road["fwd"], LEG, ROUTE, "away")
	if goal.is_empty():
		return false
	var dist: PackedFloat32Array = goal["dist"]
	if not _passes(int(first["e"]), float(first["s"]), dist, int(road["e"]), float(road["s"])):
		return false
	var paint := Color(Traffic.PASAT_PAINT[rng.randi() % (Traffic.PASAT_PAINT.size() - 1)])  # the dark ones
	var patrol: Traffic.Driver = life.police.pursuit_car(int(second["e"]), 0, float(second["s"]))
	if patrol == null:
		return false
	var runaway := traffic.add_car(int(first["e"]), 0, float(first["s"]), Models.TAXI_PASAT, paint,
			Traffic.DRESS_NONE, Traffic.Kind.TAXI)
	if runaway == null:
		life.police.pursuit_leave(patrol)
		return false
	runaway.flees = true
	for d: Traffic.Driver in [runaway, patrol]:
		life._arm(d)
		d.race_top = TOP
		d.race_accel = ACCEL
		d.race_lat = LAT
		traffic.race_to(d, int(goal["node"]), dist)
		d.v = START_SPEED
	patrol.race_accel = PATROL_ACCEL
	patrol.race_headway = PATROL_HEADWAY
	sent += 1
	life._recency.reset_action()
	out = {"runaway": runaway, "patrol": patrol, "generations": Vector2i(runaway.generation, patrol.generation),
			"paint": paint, "age": 0.0, "away": 0.0, "parted": 0.0, "done": false, "linger": 0.0, "met": false}
	var pair := out
	_report(Exposure.Stage.ACTION, func() -> Array[Vector3]:
		var points: Array[Vector3] = []
		for d: Traffic.Driver in [runaway, patrol]:
			points.append(d.pos if is_same(out, pair) and d.active else Vector3.INF)
		return points)
	life._log("pursuit %d from edge %d, %.0f m back" % [sent, first["e"], back])
	return true


## The way from (e, s) by `dist` runs past the player at (at_e, at_s), and has two lanes from its start to
## WIDE m past them.
func _passes(e: int, s: float, dist: PackedFloat32Array, at_e: int, at_s: float) -> bool:
	var graph: RefCounted = life.graph
	var left := INF  # what must still be wide, once the player's edge is reached
	for hop in 40:
		var run: float = graph.e_len[e]
		if graph.e_lanes[e] < 2 and run > LINK:
			return false
		if e == at_e and at_s >= s:
			left = at_s + WIDE
		left -= run
		if left <= 0.0:
			return true
		s = 0.0
		var best := -1
		var best_way := INF
		for f: int in graph.node_out[graph.e_b[e]]:
			var way: float = graph.e_len[f] + dist[graph.e_b[f]]
			if way < best_way:
				best_way = way
				best = f
		if best < 0:
			return false
		e = best
	return false


func _report(stage: Exposure.Stage, anchor: Variant = null) -> void:
	Exposure.report(&"road_life", KIND, sent, stage, anchor, false, "", Exposure.Moment.MAJOR, 2)


## One tick of road_life.gd's; `v` is the player's [position, km/h, flying, ...].
func step(dt: float, v: Array) -> void:
	if out.is_empty():
		return
	var traffic: Traffic = life.traffic
	var runaway: Traffic.Driver = out["runaway"]
	var patrol: Traffic.Driver = out["patrol"]
	var generations: Vector2i = out["generations"]
	if not patrol.active or patrol.generation != generations.y:
		end("the patrol is gone")
		return
	if bool(out["done"]):
		out["linger"] = float(out["linger"]) + dt
		if not traffic.on_screen(patrol.pos, patrol.size.y) or float(out["linger"]) > LINGER:
			end("over")
		return
	if not runaway.active or runaway.generation != generations.x:
		end("the Pasatini is gone")
		return
	out["age"] = float(out["age"]) + dt
	var me: Vector3 = v[0]
	var both := traffic.moment_visible(runaway.pos, me.y) and traffic.moment_visible(patrol.pos, me.y)
	if life._recency.needs_observation():
		life._recency.observe(both and not bool(v[2]), dt, KIND, Vector2(runaway.pos.x, runaway.pos.z), true)
		if not life._recency.needs_observation():
			out["met"] = true
			life._log("the player sees the pursuit, %.0f m apart" % runaway.pos.distance_to(patrol.pos))
			if seen.is_valid():
				seen.call(out["paint"])
	var shown := in_view()
	var far := runaway.pos.distance_to(me)
	# (Behind a player who drove off from it, it is still coming.)
	var past := (me - runaway.pos).dot(Vector3(-sin(runaway.yaw), 0.0, -cos(runaway.yaw))) < 0.0
	out["away"] = float(out["away"]) + dt if bool(out["met"]) and not shown and (past or far > BACK.y) else 0.0
	if not shown and not bool(out["met"]) and float(out["age"]) > GIVE_UP:
		end("stuck")
		return
	if not shown and (float(out["away"]) >= AWAY or far > FAR or float(out["age"]) > LIFE):
		end("away")
		return
	var parted := bool(out["met"]) and runaway.pos.distance_to(patrol.pos) > PARTED
	out["parted"] = float(out["parted"]) + dt if parted else 0.0
	if (runaway.arrived or traffic.remaining(runaway) < NEXT_LEG) and not _next_leg(runaway, patrol) \
			or float(out["age"]) > LIFE or float(out["parted"]) >= PARTED_TIME:
		_calm(runaway, patrol)
		return
	_pace(runaway, patrol)
	if life.sfx != null:
		life.sfx.ambulance_siren(patrol.pos + Vector3.UP * 1.6, false, true)


func in_view() -> bool:
	for d: Traffic.Driver in [out["runaway"], out["patrol"]]:
		if d.active and life.traffic.on_screen(d.pos, d.size.y):
			return true
	return false


## Both tops from the gap between them.
func _pace(runaway: Traffic.Driver, patrol: Traffic.Driver) -> void:
	# Neither owes the town's delay out of sight (traffic.gd AWAY_*): the pair arrives together.
	runaway.away_debt = 0.0
	patrol.away_debt = 0.0
	var traffic: Traffic = life.traffic
	var gap := traffic.remaining(patrol) - traffic.remaining(runaway)
	if not is_finite(gap) or gap < 0.0:
		gap = runaway.pos.distance_to(patrol.pos)
	patrol.race_top = clampf(runaway.v + (gap - GAP) * 0.5, 3.0, TOP + CATCH_UP)
	runaway.race_top = TOP * clampf(1.0 - (gap - GAP_LONG) / 20.0, EASE, 1.0)


## They come to the end of their route in view: on to another node the way they drive.
func _next_leg(runaway: Traffic.Driver, patrol: Traffic.Driver) -> bool:
	if runaway.in_conn or patrol.in_conn:
		return not runaway.arrived
	var ahead := Vector2(-sin(runaway.yaw), -cos(runaway.yaw))
	var goal: Dictionary = life._node_ahead(runaway.edge, runaway.s, ahead, LEG, ROUTE, "away")
	if goal.is_empty():
		return false
	for d: Traffic.Driver in [runaway, patrol]:
		life.traffic.race_to(d, int(goal["node"]), goal["dist"])
	return true


## Over in view: the lights go off and both drive on as traffic. The patrol keeps its role, so it
## never turns on the player who watches it.
func _calm(runaway: Traffic.Driver, patrol: Traffic.Driver) -> void:
	out["done"] = true
	_report(Exposure.Stage.CLEARED)
	life.traffic.stop_racing(runaway)
	runaway.flees = false
	runaway.persistent = false
	life.traffic.stop_racing(patrol)
	life.traffic.set_lights(patrol, false)
	_hush()
	life._log("the pursuit calms down in view after %.0f s" % float(out["age"]))


## The cars go: out of sight at once, in view (a pool's car lost) as traffic.
func end(why: String) -> void:
	if not bool(out["done"]):
		_report(Exposure.Stage.CLEARED)
		var runaway: Traffic.Driver = out["runaway"]
		if runaway.active and runaway.generation == (out["generations"] as Vector2i).x:
			if life.traffic.on_screen(runaway.pos, runaway.size.y):
				life.traffic.stop_racing(runaway)
				runaway.flees = false
				runaway.persistent = false
			else:
				life.traffic.drop_parked(runaway)
	var patrol: Traffic.Driver = out["patrol"]
	if patrol.active and patrol.generation == (out["generations"] as Vector2i).y:
		life.police.pursuit_leave(patrol)
	_hush()
	life._log("pursuit over (%s, %.0f s, %s)" % [why, out["age"], "seen" if bool(out["met"]) else "not seen"])
	out = {}


func _hush() -> void:
	if life.sfx != null:
		life.sfx.ambulance_siren(Vector3.INF)
