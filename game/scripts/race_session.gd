extends RefCounted
## One race's mechanics (racer AI step 6b, docs/design/race-ai.md 5 "RaceSession"): the course
## (the junctions to drive through in order, the last the finish, and the finish's circle), the
## racers on it (their traffic Drivers, their profiles, shortcuts, distances and plans), their
## effort and the order. No HUD, no cards, no words, no pay: whoever runs the race (rivals.gd for
## the ladder, the guided first race and the final "Trzy mosty"; the race bench,
## game/tools/race_bench.gd `race`) keeps those, and calls this in the order a race needs it, so
## the bench measures the code that races in the game.
##
## A race, in calls: `setup` once, `course`, `add` each racer, `distances` / `prepare_step` /
## `prepare` and `plan_tick` before the start (the searches spread over frames), `start` each
## racer, then every frame `advance` and `signals`, five times a second `rank`, the reroutes from
## the traffic's `turned_back` and `hop_refused`, and `end`.
##
## Step 6b part 1a moved the statics here from rivals.gd (`Pace`, `arm_racer`, `race_stats`,
## `pace_tick`, `effort_of`, `own_pace`, `home_at`, `remaining_from` and their constants): the
## race bench and the checks drive the same functions without the game.
##
## Step 6b part 1b: the night club's pack (street_meet.gd, the race bench's `pack`), eight racers
## on one course: `round_robin` (their plans one racer a frame), `home_within` (home that near the
## finish as well), the distances shared by racers who know the same shortcuts, and `signals`'
## `seen_only`. A one-racer race is the same as before.
##
## Step 6b part 2: the police chasers (police/chase_route.gd), racers whose goal moves with the
## player: `retarget` (a new goal for all of them, one leg), `remove` (a unit that stops chasing)
## and `max_cost` (their distances bounded, as the chase's search always was). No effort, no
## lights, no finish circle there; everything else as for a race.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const RaceTrace := preload("res://scripts/race_trace.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceCommit := preload("res://scripts/race_commit.gd")
const RaceSignals := preload("res://scripts/race_signals.gd")
const PullCurve := preload("res://scripts/pull_curve.gd")

## The finish's circle (m on the ground), the same line for both cars.
const FINISH_RADIUS := 16.0
## On a road through the finish's circle a car is home level with the circle in whichever lane
## (`home_at`): this near one of that road's lanes (m), so on the road and not beside it.
const HOME_SNAP := 5.0
## Effort (docs/design/race-ai.md 6): the one thing left of "keeping the race close". A rival
## drives its own skill (ladder.gd: fixed for the race) times an effort that follows the TIME gap
## to the player and nothing else, never the player's speed: level with the player or just ahead
## it drives its own pace (1.0); leading by more than EASE_FROM s it starts to manage the lead,
## down to EFFORT_EASE of its pace from EASE_FULL s on; more than PUSH_FROM s behind it pushes,
## up to EFFORT_PUSH from PUSH_FULL s on (the corners harder too, traffic.gd, and PUSH_MISTAKES
## times its mistakes). So its whole time moves by about a tenth at most whatever the player does
## (the race bench's Independence mark allows 15 %), nobody waits, and nobody lifts off before
## the finish. The effort moves at most EFFORT_RATE a second (a driver settles into a pace).
const EFFORT_EASE := 0.9
const EFFORT_PUSH := 1.04
const EASE_FROM := 3.0
const EASE_FULL := 10.0
const LEAD_EASE: Array[float] = [EASE_FROM, EASE_FULL, EFFORT_EASE]
const PUSH_FROM := 1.0
const PUSH_FULL := 5.0
const EFFORT_RATE := 0.05
const PUSH_MISTAKES := 1.5
## Catch-up (F 2026-11-19, phone, build 12: "when I go full speed the rival should speed up, even
## faster than 100 to 150 km/h, to stay on the tail; more hardcore"; F chose catch-up for every
## rival on a decision card). This one knob DOES follow the player, against the rule above: a rival
## more than CATCH_FROM s behind the player drives faster than its own pace on a straight, rising
## to its profile's `catch` (ladder.gd; CATCH_MAX when it has none) from CATCH_FULL s behind,
## past the road's racing speed and the car's own top (`d.race_boost`, traffic.gd), up to
## CATCH_TOP m/s at most (traffic.gd RACE_BOOST_TOP). The boost comes on fast (CATCH_RATE a second) and goes as fast once it is
## back within CATCH_FROM s, so it closes the gap to the player's tail and never passes by itself:
## from there it is its own skill again, and a player who keeps driving clean stays ahead. Corners
## and traffic still hold it, though it brakes and corners harder too while boosted (its brakes
## times the boost, traffic.gd; its grip `race_corner` times the boost up to GRIP_EFFORT_MOST):
## against the race bench's pro (the best a real player does) the straights alone left every rung
## 1 to 6 s behind, with the brakes and grip 1 to 2.5 s (Janusz's first race 4 s). An easier rematch
## takes CATCH_EASE times its ease off the boost.
const CATCH_FROM := 0.5
const CATCH_FULL := 2.5
const CATCH_MAX := 1.6
const CATCH_RATE := 0.4
const CATCH_TOP := Traffic.RACE_BOOST_TOP
const CATCH_EASE := 3.0
## The time gap is the metres between the cars over the rival's own usual speed: this share of
## its straight-line speed on a main road (a town route's bends and junctions; the bench's
## clear-road races average 0.8), so a rival's seconds are its own and not the player's.
const GAP_PACE := 0.8
## A plan made for another traffic than the town has now is made again (`plan_tick` when its
## caller allows it) once the two are further apart than this share of the larger one.
const PLAN_STALE := 0.2


## One race's pace memory: the route's length at the start, the rival's effort now (`effort_of`,
## settled at EFFORT_RATE), and its range for the race log.
class Pace:
	var route_total := 0.0
	var effort := 1.0
	var lo := 1.0
	var hi := 1.0
	## The catch-up boost now (CATCH_* above) and the most it reached this race.
	var boost := 1.0
	var boost_hi := 1.0


## One car in the race.
class Racer:
	## Its traffic Driver.
	var d
	## Its name, for the log and its shortcut dice (hash(name), as RaceCuts.links wants it).
	var name := ""
	## The racer stats it was added with (ladder.gd's keys), before easing; and the profile its
	## shortcuts come from (rivals.gd's rung's own, also on Janusz's gentle day; the bench's the
	## rival's rung's, also in the final).
	var profile := {}
	var cuts_of := {}
	## The stats as armed (`profile` eased by `ease`): what its plans and its lights read.
	var stats := {}
	var ease := 0.0
	## [speed_factor, accel_factor] (Ladder.pace), the car's top speed (m/s) and its dice's seed.
	var pace := Vector2.ONE
	var top := 30.0
	var dice := 0
	## Whether it knows shortcuts at all (opts "cuts") and drives by a plan (opts "plan").
	var knows_cuts := true
	var planned := true
	## The street it will set off from (opts "from"; -1: its Driver's): its plan is searched
	## towards that one before the start, also while it has no Driver yet (step 6b part 1b: Darek
	## and Lena get theirs at the road, and their whole search fell on the start's frame).
	var from_e := -1
	## Its shortcuts (RaceCuts.links: [table, links into nodes]).
	var table := {}
	var cut_in := {}
	## Cut directions refused on any leg of this race.
	var no_cut: Dictionary[Vector2i, bool] = {}
	var cut_key: Array = []
	var safe_dists: Array[PackedFloat32Array] = []
	var refresh_leg := -1
	var refresh_tables := false
	var refresh_key: Variant
	## Per leg: the distances to the leg's junction (PackedFloat32Array) and the plan
	## (RacePlanner.Plan), each made on demand and kept (null: not yet); and the metres of course
	## left after each leg (`prepare`).
	var dists: Array = []
	var plans: Array = []
	## This racer's observations outlive any single plan or leg.
	var road_memory: RacePlanner.RoadMemory
	var distance_search: Variant
	var cut_distance_search: RacePlanner.MovementDistances
	var private_legs: Dictionary[int, bool] = {}
	var after := PackedFloat32Array()
	## The leg it drives now, its effort and its lights.
	var leg := 0
	## The next leg `_plan_ahead` has searched as far as its start.
	var ahead := -1
	var effort := Pace.new()
	var sig := RaceSignals.State.new()
	## Metres of course left (5 Hz, `rank`), started, and once home: when and its place.
	var left := INF
	var started := false
	var home := false
	var home_t := 0.0
	var place := 0


var graph: LaneGraph
## The race's traffic (traffic.gd; untyped: check_street_meet.gd races on a stand-in).
var traffic
var planner: RacePlanner
var cuts: RaceCuts
## The course: the junctions in order (the last is the finish), the finish's ground point and
## circle (INF / 0: the junction alone) and the roads through it (RacePlanner.ends).
var legs := PackedInt32Array()
var at := Vector2.INF
var radius := 0.0
var ends := {}
## A racer on the last leg inside the finish's circle is home, as well as one that arrived
## (rivals.gd's ladder races and the bench; off for Trzy mosty, whose Seba is home on arriving).
var home_circle := true
## The metres left summed leg by leg at full precision (the race bench's way) instead of the
## driver's metres plus the leg's `after` (rivals.gd's, kept in 32 bits). One leg: the same.
var exact_left := false
## Step 6b part 1b, the pack: the racers' plans are searched one racer a frame (`plan_tick`: a
## slice of one plan, so eight racers cost a frame what one does), and a racer on the last leg
## with less than `home_within` m left is home too (0: off; street_meet.gd's 12 m, as before).
var round_robin := false
## Police chases and crazy drivers' fares: the town round them is no race, so its traffic keeps
## its manners (`add` claims nothing).
var keeps_town_traffic := false
var home_within := 0.0
var _turn := 0
## Step 6b part 2, the police chase: the distances of a leg without shortcuts searched no further
## than this many metres from its junction (INF: the whole map, the owner's cache `roads_to`; the
## chase's goal moves every few seconds, and the whole map costs about 8 ms a search).
var max_cost := INF
## Moving police objectives preserve what each chaser learned and its recovery in progress.
var chase_memory := false
## The shortcut tables made for a cuts profile that every name knows alike (`_learn_cuts`), and the
## shared distance searches for matching knowledge and exclusions.
var _links := {}
var _filtered_distances := {}
var _safe_roads := {}
var _refresh_turn := 0
var _distance_turn := 0
## Confirmed heading of a fleeing target, updated by the chase perception.
var target_heading := Vector2.ZERO
var racers: Array[Racer] = []
var trace_enabled := false
var _trace: RaceTrace
## Node -> the roads' own distances to it (the owner's cache, kept across races).
var _roads := {}


## The map's lane graph, the race's traffic, the map's planner and shortcuts, and the owner's
## cache of the roads' distances (`roads`: {node: PackedFloat32Array}, shared, may be empty).
func setup(lane_graph: LaneGraph, traffic_node, race_planner: RacePlanner, race_cuts: RaceCuts, roads := {}) -> void:
	graph = lane_graph
	traffic = traffic_node
	planner = race_planner
	cuts = race_cuts
	_roads = roads
	if not graph.streets_changed.is_connected(_forget_roads):
		graph.streets_changed.connect(_forget_roads)


## Streets were shut or opened: what was searched before is another town's.
func _forget_roads() -> void:
	_roads.clear()
	_safe_roads.clear()
	_filtered_distances.clear()


## The junctions to drive through in order, the last the finish; with `finish_at` the finish is
## the circle of `circle` m round that ground point, for the last leg only (its plan ends on every
## road through it). Clears the racers.
func course(junctions: PackedInt32Array, finish_at := Vector2.INF, circle := 0.0) -> void:
	if _trace != null:
		for r in racers:
			_unwatch_trace(r)
		_trace = null
	legs = junctions
	at = finish_at
	radius = circle
	ends = planner.ends(legs[legs.size() - 1], at, radius) if radius > 0.0 and at != Vector2.INF else {}
	racers.clear()
	_safe_roads.clear()
	_filtered_distances.clear()


## A racer on Driver `d`: `name`, `profile` (ladder.gd's racer stats, before easing), `pace`
## (Ladder.pace). `opts`: "top" (the car's top speed, m/s; 30), "ease" (Ladder.ease_of; 0),
## "dice" (the seed of its own dice; 0), "cuts_of" (the profile its shortcuts come from; `profile`),
## "cuts": false (no shortcuts), "plan": false (no plan: the shortest way in metres).
func add(d, name: String, profile: Dictionary, pace: Vector2, opts := {}) -> Racer:
	var r := Racer.new()
	r.d = d
	r.name = name
	r.profile = profile
	r.cuts_of = opts.get("cuts_of", profile)
	r.ease = float(opts.get("ease", 0.0))
	r.stats = race_stats_of(profile, r.ease)
	r.pace = pace
	r.top = float(opts.get("top", 30.0))
	r.dice = int(opts.get("dice", 0))
	r.knows_cuts = bool(opts.get("cuts", true))
	r.planned = bool(opts.get("plan", true))
	if chase_memory or (traffic is Traffic and (traffic.commit_preview or (traffic.active_recovery and r.planned))
			and (d == null or (not d.ghost and d.crazy == 0))):
		r.road_memory = RacePlanner.RoadMemory.new()
	r.from_e = int(opts.get("from", -1))
	if r.knows_cuts:
		_learn_cuts(r)
	r.dists.resize(legs.size())
	r.plans.resize(legs.size())
	racers.append(r)
	# Street races retain their traffic conditions from the lead-in. Chase and fare
	# sessions still use the surrounding town's current driving policy.
	if traffic is Traffic and not keeps_town_traffic \
			and (round_robin or (d is Traffic.Driver and d.kind == Traffic.Kind.NODE and not d.ghost)):
		traffic.use_race_traffic(self, true)
	return r


## Racer `r`'s shortcuts from its `cuts_of` profile, without the hops along `no_hop` and the cuts
## onto the roads of `shut` (both {edge: true}; a plan's, after a refusal or a blocked street).
func _learn_cuts(r: Racer, no_hop := {}, shut := {}) -> void:
	var p := r.cuts_of
	var share := float(p["cuts"])
	var yards := float(p.get("yards", 0.0))
	var hops := float(p.get("hops", 0.0))
	var narrow := float(p.get("narrow", 99.0))
	var home: Array = p.get("home", []).duplicate()
	home.sort()
	var seed := hash(r.name)
	var named := (share > 0.0 and share < 1.0) or (yards > 0.0 and yards < 1.0) or (hops > 0.0 and hops < 1.0)
	var blocked_cuts := r.no_cut.keys()
	blocked_cuts.sort()
	var blocked_hops := no_hop.keys()
	blocked_hops.sort()
	var blocked_roads := shut.keys()
	blocked_roads.sort()
	r.cut_key = [share, yards, hops, narrow, home, seed if named else 0, blocked_cuts, blocked_hops, blocked_roads]
	if not _links.has(r.cut_key):
		_links[r.cut_key] = cuts.links(share, seed, yards, narrow, hops, no_hop, home, shut, r.no_cut)
	r.table = _links[r.cut_key][0]
	r.cut_in = _links[r.cut_key][1]


## Cache road-only distances before sending a live racer, for an immediate fallback on refusal.
func _safe_distances(r: Racer) -> void:
	if not r.knows_cuts or r.table.is_empty() or not r.d is Traffic.Driver or r.d.ghost:
		return
	r.safe_dists.resize(legs.size())
	for leg in legs.size():
		var node := legs[leg]
		var finish_ends := ends if leg == legs.size() - 1 else {}
		if finish_ends.is_empty() and max_cost == INF:
			r.safe_dists[leg] = roads_to(node)
		else:
			var key := [node, leg, max_cost]
			if not _safe_roads.has(key):
				_safe_roads[key] = graph.distances_to(node, max_cost, true, planner.links(node, finish_ends))
			r.safe_dists[leg] = _safe_roads[key]
	r.d.cut_roads = r.safe_dists[r.leg]


## The roads' own distances to `node` (cached in the owner's `roads`).
func roads_to(node: int) -> PackedFloat32Array:
	if not _roads.has(node):
		_roads[node] = graph.distances_to(node)
	return _roads[node]


## Racer `r`'s distances to the junction of leg `leg`: with its shortcuts, and on the last leg of
## a finish with a circle the metres to where each road through it enters (RacePlanner.links);
## the roads' own when neither adds a way. Made once and kept for the race; another racer's when
## it knows the same shortcuts (the pack's locals: one search for all eight).
func distances(r: Racer, leg: int) -> PackedFloat32Array:
	if typeof(r.dists[leg]) == TYPE_NIL:
		for o in racers:
			if o != r and typeof(o.dists[leg]) != TYPE_NIL and o.cut_in == r.cut_in and not o.private_legs.has(leg):
				r.dists[leg] = o.dists[leg]
				return r.dists[leg]
		var node := legs[leg]
		var extra := planner.links(node, ends if leg == legs.size() - 1 else {}, r.cut_in)
		if max_cost < INF:
			r.dists[leg] = graph.distances_to(node, max_cost, true, extra)
		else:
			r.dists[leg] = roads_to(node) if extra.is_empty() else graph.distances_to(node, INF, true, extra)
	return r.dists[leg]


## Racer `r`'s plan to leg `leg` (null with opts "plan": false): its own stats, its shortcuts and
## the town's traffic as it is at the moment it is made (the first time it is asked for).
func plan(r: Racer, leg: int) -> RacePlanner.Plan:
	if not r.planned:
		return null
	if r.plans[leg] == null and r.refresh_leg < 0:
		var last := leg == legs.size() - 1 and radius > 0.0 and at != Vector2.INF
		var legacy: bool = traffic is Traffic and not traffic.commit_preview
		r.plans[leg] = planner.plan(legs[leg], r.stats, r.top, r.table, traffic.race_density(), PackedInt32Array(),
				at if last else Vector2.INF, radius if last else 0.0, r.road_memory,
				not chase_memory, not legacy and r.road_memory != null, target_heading, r.no_cut, legacy)
	return r.plans[leg]


## One missing distances array a call (about 8 ms each on the Linux container), the first racer's
## first; false when none is missing.
func prepare_step() -> bool:
	for r in racers:
		for j in legs.size():
			if typeof(r.dists[j]) == TYPE_NIL:
				distances(r, j)
				if _all_there(r):
					_sum_legs(r)
				return true
	return false


## Every racer's distances now, and the metres of course left after each leg.
func prepare() -> void:
	for r in racers:
		for j in legs.size():
			distances(r, j)
		if r.after.size() != legs.size():
			_sum_legs(r)


## Every racer's distances are there.
func ready() -> bool:
	for r in racers:
		if not _all_there(r):
			return false
	return true


func _all_there(r: Racer) -> bool:
	for j in legs.size():
		if typeof(r.dists[j]) == TYPE_NIL:
			return false
	return true


## The metres of course left after each leg (leg j runs from legs[j - 1] to legs[j]).
func _sum_legs(r: Racer) -> void:
	var n := legs.size()
	r.after.resize(n)
	r.after[n - 1] = 0.0
	for j in range(n - 2, -1, -1):
		r.after[j] = r.after[j + 1] + distances(r, j + 1)[legs[j]]


## A slice of each racer's plan a frame (Traffic.PLAN_SLICE states, 0.6 ms on a desktop) once its
## distances are there: the ways on from where it stands, and once those are settled the next
## leg's, whose start it has not reached (the whole search at the start, or at a junction of the
## course, would be one frame of 12 to 55 ms). With `may_remake` a plan made for another traffic
## than the town has now (the traffic setting, the quality's share or the governor moved it) is
## dropped and made again: only while there is time to search the new one before the start.
func plan_tick(may_remake: bool) -> void:
	if not ready():
		return
	if round_robin:
		_plan_round()
		_private_distances_step()
		return
	for r in racers:
		if not r.planned or r.refresh_leg >= 0:
			continue
		if may_remake and r.plans[r.leg] != null and _stale(r.plans[r.leg]):
			r.plans.fill(null)
		var p := plan(r, r.leg)
		if p.step(_planning_edge(r.d), Traffic.PLAN_SLICE):
			_apply_ready(r, p)
			if r.leg + 1 < legs.size():
				plan(r, r.leg + 1).work(Traffic.PLAN_SLICE)
	_private_distances_step()


## `round_robin`: one slice of one racer's plan, the next racer's from the last one's on whose
## plan does not know the ways on from its street yet (before the start the street it sets off
## from, `from_e`, if given; a racer with neither, or home, waits). The search of a plan the racer
## drives already goes on through the race the same way.
func _plan_round() -> void:
	var n := racers.size()
	for i in n:
		var k := (_turn + i) % n
		var r := racers[k]
		if not r.planned or r.home or r.refresh_leg >= 0:
			continue
		var e: int = r.from_e if not r.started and r.from_e >= 0 else (_planning_edge(r.d) if r.d != null else -1)
		if e < 0:
			continue
		var p := plan(r, r.leg)
		if p.step(e, 0):
			_apply_ready(r, p)
			continue
		if p.step(e, Traffic.PLAN_SLICE):
			_apply_ready(r, p)
		_turn = k + 1
		return
	_plan_ahead()


## `round_robin`, once every racer knows its way on: one slice of the first next leg not searched yet
## as far as the streets into its start. Without it a pack reaches a gate (street_meet.gd `GATE`) with
## no plan for what follows, all its searches start there at once, and it takes the shortest way on.
func _plan_ahead() -> void:
	for r in racers:
		if not r.planned or r.home or r.refresh_leg >= 0 or r.leg + 1 >= legs.size() \
				or (r.ahead > r.leg and r.plans[r.leg + 1] != null):
			continue
		var p := plan(r, r.leg + 1)
		for e in graph.node_in[legs[r.leg]]:
			if not p.step(e, 0):
				p.step(e, Traffic.PLAN_SLICE)
				return
		r.ahead = r.leg + 1


func _apply_ready(r: Racer, p: RacePlanner.Plan) -> void:
	if r.started and traffic is Traffic and r.d != null and r.d.plan == p:
		RaceCommit.plan_ready(traffic, r.d)


## Spend the existing slice where the car will actually resume forward driving.
func _planning_edge(d) -> int:
	if d is Traffic.Driver and d.in_conn and d.conn_end >= 0.0:
		return d.next_edge
	return d.edge


## Plan `p` was made for another traffic than the town has now (PLAN_STALE).
func _stale(p: RacePlanner.Plan) -> bool:
	var now: float = traffic.race_density()
	return absf(p.density - now) > PLAN_STALE * maxf(p.density, now)


## Racer `r` sets off: its Driver armed (`arm_racer`) and sent to its leg's junction.
func start(r: Racer) -> void:
	r.stats = arm_racer(r.d, r.stats, r.pace, r.top, r.table, r.dice)
	r.started = true
	_safe_distances(r)
	if not r.safe_dists.is_empty():
		r.d.cut_refused = cut_refused
	_send(r)
	if trace_enabled and traffic is Traffic:
		if _trace == null:
			_trace = RaceTrace.new()
			_trace.begin(self)
		_trace.watch(r)


## Racer `r` on to its next leg (`advance` when it arrives; the bench's forced route by its own rule).
func next_leg(r: Racer) -> void:
	r.leg += 1
	if not r.safe_dists.is_empty():
		r.d.cut_roads = r.safe_dists[r.leg]
	_send(r, false, true)


## Racer `r` has reached the end of its leg: its Driver arrived, or on the last leg with
## `home_circle` it is inside the finish's circle.
func arrived(r: Racer) -> bool:
	if r.d.arrived:
		return true
	if r.d is Traffic.Driver and r.d.recovery != null and r.d.recovery.blocks_finish(r.d):
		return false
	if home_within > 0.0 and r.leg == legs.size() - 1 and traffic.remaining(r.d) < home_within:
		return true
	return home_circle and r.leg == legs.size() - 1 and radius > 0.0 \
			and Vector2(r.d.pos.x, r.d.pos.z).distance_to(at) < radius


## Every frame: a racer that arrived goes on to its next leg, or is home (at `now`, the race's
## clock, in the place it came).
func advance(now: float) -> void:
	for r in racers:
		if not r.started or r.home or not arrived(r):
			continue
		if r.leg < legs.size() - 1:
			next_leg(r)
		else:
			var homes := 0
			for o in racers:
				if o.home:
					homes += 1
			r.home = true
			r.home_t = now
			r.place = homes + 1
			_unwatch_trace(r)


## Keep the physical finish for field races and benchmarks. A failed recovery
## makes that finish ineligible to decide the race against the player.
func beat_player(r: Racer) -> bool:
	return r.home and not recovery_failed(r)


static func recovery_failed(r: Racer) -> bool:
	return r.d is Traffic.Driver and r.d.recovery != null and r.d.recovery.failed


## The metres of course racer `r` has left (INF: not racing).
func metres_left(r: Racer) -> float:
	var left: float = traffic.remaining(r.d)
	if not exact_left:
		if r.after.size() != legs.size():
			_sum_legs(r)
		return left + r.after[r.leg]
	for k in range(r.leg, legs.size() - 1):
		left += distances(r, k + 1)[legs[k]]
	return left


## 5 times a second: each racing racer's metres left (`left`) and its effort (`pace_tick`) against
## the player's `player_left` metres (INF: no player).
func rank(player_left: float) -> void:
	for r in racers:
		if not r.started or r.home:
			continue
		r.left = metres_left(r)
		pace_racer(r, player_left)


## Apply the session's pace policy after updating the racer's remaining distance.
func pace_racer(r: Racer, player_left: float) -> void:
	pace_tick(r.effort, r.d, float(r.stats.get("mistake", 0.0)), r.left, player_left, catch_of(r.stats, r.ease))


## Bench callers supply the post-movement clock and the player distance on rank ticks.
func observe_trace(clock: float, player_left := INF, player_home := false) -> void:
	if trace_enabled and _trace != null:
		_trace.observe(clock, player_left, player_home)


func trace_summary() -> Dictionary:
	return _trace.summary() if _trace != null else {}


func _unwatch_trace(r: Racer) -> void:
	if _trace != null and r.d is Traffic.Driver:
		_trace.unwatch(r.d)


## The place of a car with `metres` of course left: 1 + the racers home + those with less left.
func place_of(metres: float) -> int:
	var n := 1
	for r in racers:
		if r.home or (r.started and r.left < metres):
			n += 1
	return n


## Step 6b part 2: racer `r` leaves the race (a police unit that stops chasing): its plans are
## dropped here; its Driver is its owner's again.
func remove(r: Racer) -> void:
	_unwatch_trace(r)
	racers.erase(r)
	r.plans.fill(null)
	r.distance_search = null


## Step 6b part 2: a new goal for every racer (the police chase: the end of the player's street
## moved on). One leg to `junction`, no finish circle; every racer's distances (searched no
## further than `most` m, `max_cost`) and plan for it dropped and made anew, and each racer that
## has started sent there again (`race_to`: until its new plan knows the street it is on it goes
## by the metres; with `send` false its owner sends each, `resend`, a frame apart: each send builds
## a racing line). A racer not started yet is sent by its owner (`start`).
func retarget(junction: int, most := INF, send := true) -> void:
	legs = PackedInt32Array([junction])
	at = Vector2.INF
	radius = 0.0
	ends = {}
	max_cost = most
	_safe_roads.clear()
	_filtered_distances.clear()
	for r in racers:
		r.leg = 0
		r.dists = [null]
		r.plans = [null]
		r.after = PackedFloat32Array()
		r.refresh_leg = -1
		r.distance_search = null
		r.cut_distance_search = null
		r.private_legs.clear()
		if r.d != null:
			# A cut refusal's road-only spell ends with the leg it was for: nothing would clear
			# it once refresh_leg is gone (_refresh_cut_step skips it), and the racer would drive
			# roads only for the rest of the race (audit, #1573).
			r.d.cut_pending = false
			r.d.cut_road_edge = -1
	if not send:
		return
	for r in racers:
		if r.started:
			resend(r)


## Step 6b part 2: racer `r` sent again to its leg's junction by its leg's distances and plan as
## they are now (`retarget`).
func resend(r: Racer) -> void:
	_safe_distances(r)
	_send(r, chase_memory and r.started, r.started, r.started)


## Give the driver the session's finish checks so boundary recovery cannot affect an arrival.
func _send(r: Racer, same_chase := false, same_race := false, same_leg := false) -> void:
	var dist := distances(r, r.leg)
	var next_plan := plan(r, r.leg)
	if traffic is Traffic:
		if next_plan != null and r.road_memory != null and not next_plan.roads_reopened.is_connected(_roads_reopened):
			next_plan.roads_reopened.connect(_roads_reopened)
		if next_plan != null and (chase_memory or (traffic.commit_preview and r.road_memory != null)):
			_expire_exits(r, next_plan)
			_queue_private_distances(r, next_plan)
		var zone := Vector4.ZERO
		if r.leg == legs.size() - 1:
			zone.w = home_within
			if home_circle and radius > 0.0 and at != Vector2.INF:
				zone = Vector4(at.x, at.y, radius, home_within)
		var failed := same_race and recovery_failed(r)
		traffic.race_to(r.d, legs[r.leg], dist, next_plan, same_chase, zone, same_leg)
		if failed and r.d.recovery != null:
			r.d.recovery.failed = true
	else:
		traffic.race_to(r.d, legs[r.leg], dist, next_plan)


## The racer on Driver `d` (null: none).
func racer_of(d) -> Racer:
	for r in racers:
		if r.d == d:
			return r
	return null


## A racer found its street blocked and turns back (traffic.gd `turned_back`: its plan has shut
## the street): its shortcuts again without one onto the blocked street, and its metres left
## counted without that street (the plan's `no_hop` and `shut` both, or it ping-pongs back).
## The racer, or null when `d` is none racing with a plan.
func turned_back(d) -> Racer:
	var r := racer_of(d)
	if r == null or d.plan == null:
		return null
	if not d.plan.failed.is_empty():
		if r.refresh_leg >= 0:
			_queue_cut_refresh(r)
		else:
			_reroute(r)
		return r
	if not r.no_cut.is_empty():
		_queue_cut_refresh(r)
		return r
	if r.knows_cuts:
		_learn_cuts(r, d.plan.no_hop, d.plan.shut)
	_reroute(r)
	return r


## A racer found the one-way street of a wrong-way hop not empty and takes another way
## (traffic.gd `hop_refused`: its plan has dropped the hop): its metres left without that hop.
func hop_refused(d) -> Racer:
	var r := racer_of(d)
	if r == null or d.plan == null or not r.knows_cuts:
		return null
	if not r.no_cut.is_empty():
		_queue_cut_refresh(r)
		return r
	_learn_cuts(r, d.plan.no_hop, d.plan.shut)
	_reroute(r)
	return r


## Traffic disallows the cut immediately. All search and table work runs in Traffic's shared queue.
func cut_refused(d: Traffic.Driver) -> void:
	var r := racer_of(d)
	if r == null or not r.knows_cuts:
		return
	r.no_cut = d.no_cut.duplicate()
	_queue_cut_refresh(r)


func _queue_cut_refresh(r: Racer) -> void:
	var d: Traffic.Driver = r.d
	r.refresh_tables = true
	r.refresh_leg = r.leg
	r.refresh_key = null
	r.distance_search = null
	r.cut_distance_search = null
	if d.plan != null:
		d.plan.edge_metres.clear()
		d.plan.private_distances_pending = not d.plan.failed.is_empty()
	r.plans.fill(null)
	r.plans[r.leg] = d.plan
	for leg in range(r.leg, legs.size()):
		r.dists[leg] = r.safe_dists[leg]
	d.cut_pending = true
	traffic.reroute(d, r.safe_dists[r.leg])
	_sum_legs(r)
	traffic.queue_cut_refresh(_refresh_cut_step)


## One table build, one distance slice or one plan slice across the pack per frame.
## Equivalent exclusions share even an unfinished distance search.
func _refresh_cut_step() -> bool:
	for i in racers.size():
		var k := (_refresh_turn + i) % racers.size()
		var r := racers[k]
		if r.refresh_leg < 0:
			continue
		var d: Traffic.Driver = r.d
		if not d.active or not d.cut_pending or r.home:
			r.refresh_leg = -1
			continue
		_refresh_turn = k + 1
		if r.refresh_tables:
			_learn_cuts(r, d.plan.no_hop if d.plan != null else {}, d.plan.shut if d.plan != null else {})
			d.cuts = r.table
			r.refresh_tables = false
		elif r.refresh_leg < legs.size():
			_refresh_cut_distances(r, d)
		else:
			_refresh_cut_plan(r, d)
		return false
	return true


func _refresh_cut_distances(r: Racer, d: Traffic.Driver) -> void:
	var leg := r.refresh_leg
	var node := legs[leg]
	var shut: Dictionary = d.plan.shut if d.plan != null else {}
	var finish_ends := ends if leg == legs.size() - 1 else {}
	if d.plan != null and not d.plan.failed.is_empty():
		if r.cut_distance_search == null:
			r.cut_distance_search = RacePlanner.MovementDistances.new(d.plan, max_cost, true, shut, node, finish_ends)
		var search := r.cut_distance_search
		if not search.advance(Traffic.PLAN_SLICE):
			return
		r.cut_distance_search = null
		r.private_legs[leg] = true
		if leg == r.leg:
			d.plan.edge_metres = search.after
			d.plan.private_distances_pending = false
		_install_cut_distances(r, d, search.dist)
		return
	if r.refresh_key == null:
		r.refresh_key = [leg, node, max_cost, r.cut_key]
	var key: Array = r.refresh_key
	if not _filtered_distances.has(key):
		var extra := planner.links(node, finish_ends, r.cut_in, shut)
		_filtered_distances[key] = graph.distance_search(node, max_cost, true, extra, shut)
	var result: Variant = _filtered_distances[key]
	if result is LaneGraph.DistanceSearch:
		var search: LaneGraph.DistanceSearch = result
		if not graph.distance_step(search, Traffic.PLAN_SLICE):
			return
		result = search.dist
		_filtered_distances[key] = result
	if traffic.commit_preview and (not shut.is_empty() or (d.plan != null and not d.plan.no_hop.is_empty())):
		r.private_legs[leg] = true
	_install_cut_distances(r, d, result)


func _install_cut_distances(r: Racer, d: Traffic.Driver, result: PackedFloat32Array) -> void:
	var leg := r.refresh_leg
	r.refresh_key = null
	r.dists[leg] = result
	if leg == r.leg:
		traffic.reroute(d, result)
	r.refresh_leg += 1
	_sum_legs(r)


func _refresh_cut_plan(r: Racer, d: Traffic.Driver) -> void:
	if r.planned and d.plan == null:
		var resume := r.refresh_leg
		r.refresh_leg = -1
		d.plan = plan(r, r.leg)
		r.refresh_leg = resume
		return
	if d.plan != null:
		if d.plan.cut_restart_pending:
			d.plan.restart()
			return
		var e := d.next_edge if d.in_conn and not d.cut_reversing else d.edge
		if e >= 0 and not d.plan.step(e, Traffic.PLAN_SLICE):
			return
	r.refresh_leg = -1
	d.cut_pending = false
	if d.plan != null:
		d.plan.private_distances_pending = false


func _reroute(r: Racer) -> void:
	var d = r.d
	if traffic is Traffic and (chase_memory or not d.plan.failed.is_empty()):
		if d.plan == r.plans[r.leg]:
			_queue_private_distances(r, d.plan)
			if r.distance_search == null:
				traffic.reroute(d, distances(r, r.leg), d.edge_wait >= 0.0)
		return
	var exits: Dictionary = d.edge_exits if traffic is Traffic else {}
	traffic.reroute(d, _private_distances(r, d.plan, exits))


## The exclusions belong to one driver's live route, outside the shared per-leg cache.
func _private_distances(r: Racer, p: RacePlanner.Plan, exits: Dictionary) -> PackedFloat32Array:
	var shut := p.shut
	if not exits.is_empty():
		shut = shut.merged(exits)
	return graph.distances_to(p.finish, max_cost, exits.is_empty() or not r.d.ghost, planner.links(p.finish, p.ends, r.cut_in, shut), shut)


## Boundary departures use the same blocked-road expiry as the plan.
func _expire_exits(r: Racer, p: RacePlanner.Plan) -> void:
	for e: int in r.d.edge_exits.keys():
		if not p.shut.has(e):
			r.d.edge_exits.erase(e)


## Reuse the shared baseline when the last exclusion expires. Until the private search
## completes, the driver can use the time plan or keep its way through the junction.
func _queue_private_distances(r: Racer, p: RacePlanner.Plan) -> void:
	r.distance_search = null
	p.edge_metres.clear()
	if not p.failed.is_empty():
		r.distance_search = RacePlanner.MovementDistances.new(p, max_cost, true, p.shut)
	elif not p.shut.is_empty() or (r.knows_cuts and not p.no_hop.is_empty()):
		r.distance_search = graph.distance_search(p.finish, max_cost, true, planner.links(p.finish, p.ends, r.cut_in, p.shut), p.shut)
	p.private_distances_pending = r.distance_search != null


## Spend a single private distance slice across the session each frame.
func _private_distances_step() -> void:
	if traffic is Traffic and not traffic.commit_preview and not chase_memory:
		return
	var round: bool = traffic is Traffic and traffic.commit_preview
	for i in racers.size():
		var k := (_distance_turn + i) % racers.size() if round else i
		var r := racers[k]
		var search: Variant = r.distance_search
		if search == null:
			continue
		_distance_turn = k + 1
		var directed := search is RacePlanner.MovementDistances
		var done: bool = search.advance(Traffic.PLAN_SLICE) if directed else graph.distance_step(search, Traffic.PLAN_SLICE)
		if done:
			r.distance_search = null
			r.d.plan.private_distances_pending = false
			if directed:
				r.d.plan.edge_metres = search.after
			traffic.reroute(r.d, search.dist, chase_memory)
		return


## A live plan can reopen a road without a resend or a change of objective.
func _roads_reopened(p: RacePlanner.Plan) -> void:
	for r in racers:
		if r.d != null and r.d.plan == p:
			_expire_exits(r, p)
			if r.knows_cuts:
				_learn_cuts(r, p.no_hop, p.shut)
			if traffic is Traffic and not traffic.commit_preview:
				_reroute(r)
				return
			if r.knows_cuts:
				r.d.cuts = r.table
			for leg: int in r.private_legs:
				r.dists[leg] = null
			r.private_legs.clear()
			if r.refresh_leg >= 0:
				_queue_cut_refresh(r)
				return
			if not chase_memory and p.failed.is_empty():
				r.distance_search = null
				p.private_distances_pending = false
				p.edge_metres.clear()
			_reroute(r)
			return


## Every frame: the lights of each racer that races (race_signals.gd; the owner shows them); with
## `seen_only` only of those in view (the pack: a light nobody sees is not worked out).
func signals(dt: float, seen_only := false) -> void:
	for r in racers:
		if r.started and not r.home and (not seen_only or r.d.visible):
			RaceSignals.tick(r.sig, r.d, graph, r.stats, dt)


## The race is over: every racer out of racer mode on the traffic, its plans dropped.
func end() -> void:
	for r in racers:
		_unwatch_trace(r)
		if r.d != null:
			traffic.stop_racing(r.d)
		r.plans.fill(null)
		r.refresh_leg = -1
	if traffic is Traffic:
		traffic.use_race_traffic(self, false)


# --- the race core, static: the bench and the checks drive these without a session ----------------

## Effort (EFFORT_EASE above): how much of its own pace a rival drives when it leads the player
## by `lead_s` seconds (< 0: it is behind). 1.0 from PUSH_FROM s behind to EASE_FROM s ahead.
## `lead_ease` orders the start and full lead in seconds, then the effort floor.
static func effort_of(lead_s: float, lead_ease := LEAD_EASE) -> float:
	if lead_s >= 0.0:
		return lerpf(1.0, lead_ease[2], smoothstep(lead_ease[0], lead_ease[1], lead_s))
	return lerpf(1.0, EFFORT_PUSH, smoothstep(PUSH_FROM, PUSH_FULL, -lead_s))


## Catch-up (CATCH_* above): the most a rival with racer stats `stats` (ladder.gd: its `catch`,
## CATCH_MAX without) and an easier rematch's `ease` (Ladder.ease_of) speeds up when far behind.
static func catch_of(stats: Dictionary, ease := 0.0) -> float:
	var most := float(stats.get("catch", CATCH_MAX))
	return 1.0 + maxf(most - 1.0, 0.0) * maxf(1.0 - CATCH_EASE * ease, 0.0)


## The catch-up a rival `lead_s` seconds ahead of the player (< 0: behind) wants, up to `most`.
static func boost_of(lead_s: float, most: float, catch_gap := Vector2(CATCH_FROM, CATCH_FULL)) -> float:
	return lerpf(1.0, most, smoothstep(catch_gap.x, catch_gap.y, -lead_s))


## The rival's own usual speed (m/s) for the time gap (GAP_PACE above), from its car's top speed
## `top` (m/s) and its skill's share of the road's speed.
static func own_pace(top: float, share: float) -> float:
	return maxf(minf(top, Traffic.RACE_CLASS_TOP[0]) * share * GAP_PACE, 5.0)


## The racer stats of a race on rung `rung` (ladder.gd; Ladder.FINAL: the final's): in the guided
## first race (`first`) Janusz's gentle ones, eased by `ease` (Ladder.ease_of: an easier rematch).
static func race_stats(rung: int, first := false, ease := 0.0) -> Dictionary:
	return race_stats_of(Ladder.FIRST_RACER if first else Ladder.racer(rung), ease)


## ... the same from a profile (ladder.gd's keys) itself.
static func race_stats_of(profile: Dictionary, ease := 0.0) -> Dictionary:
	return Ladder.eased(profile, ease)


## Racer mode on traffic driver `d` as a race starts: racer stats `stats` (`race_stats`), its pace
## `pace` ([speed_factor, accel_factor], Ladder.pace), `top` the player's car's top speed (m/s),
## `cuts` the shortcuts it knows (race_cuts.gd `links`), `dice` the seed of its own dice for this
## race (its wrong turns and mistakes: traffic.gd `race_rng`). Returns the stats.
static func arm_racer(d, stats: Dictionary, pace: Vector2, top: float, cuts: Dictionary, dice := 0) -> Dictionary:
	# Loop 3h slice 3: each rung's own pace (Janusz 1.25 ... Mike 1.5; the final 1.45), was 1.45 flat.
	d.speed_factor = pace.x
	d.accel_factor = pace.y
	# Racer mode: the player's own car, and the skill that says how much of it this rival uses.
	d.race_top = top
	d.race_share = float(stats["share"])
	# One system (F 2026-12-13): the racer pulls on the player's own curve (pull_curve.gd), its
	# ladder `race_accel` turned into the a0 that keeps its place against the player's car.
	# Never a harder launch than the player's own car (the race bench's honest car: Mike's 13.5 was
	# under the old car's 15; on the curve the top rungs would pass the hatch's A0 off the line).
	# Crazy drivers (`own_pull`) are town cars and keep the old pull.
	if bool(stats.get("own_pull", false)):
		d.race_accel = float(stats["race_accel"])
		if "race_p" in d:
			d.race_p = 0.0
	else:
		d.race_accel = PullCurve.racer_pull(float(stats["race_accel"]), float(stats["share"]), top)
		if "race_p" in d:
			d.race_p = PullCurve.P
	d.race_brake = float(stats["brake"])
	d.race_lat = float(stats["lat"])
	d.race_effort = 1.0
	d.race_corner = 1.0
	d.race_boost = 1.0
	d.race_still = 0.0
	d.race_passes = 0
	# Human rivals: shortcuts, mistakes, wrong turns, blocking (ladder.gd's personality).
	d.cuts = cuts
	d.race_mistake = float(stats.get("mistake", 0.0))
	d.race_wrong = int(stats.get("wrong", 0))
	d.race_block = float(stats.get("block", 0.0))
	d.race_dare = float(stats.get("dare", 1.0))
	d.race_knot = float(stats.get("knot", Traffic.RACE_KNOT_LAST))
	d.race_cross_wait = float(stats.get("cross_wait", Traffic.RACE_CROSS_WAIT))
	d.race_rng = RandomNumberGenerator.new()
	d.race_rng.seed = dice
	d.cuts_taken = 0
	d.links_taken = 0
	d.mistakes = 0
	d.wrong_turns = 0
	d.blocks = 0
	return stats


## 5 times a second, the rival's effort from the time gap (`effort_of`): sets `d.race_effort` (and
## returns it) from the metres of route the rival and the player have left (INF: unknown, as with
## no player: its own pace). `mistake` is the rival's own chance of a mistake at a corner (its
## stats'); a rival that pushes makes more. `pace` is this race's memory. Nothing here reads the
## player's speed, and the effort never takes the car past its own top speed: on a straight it
## is cut to 1 / share (`d.race_effort`), in a corner it is whole (`d.race_corner`: grip is the
## car's to use at any speed, so a rival at the road's full speed still pushes through the bends).
static func pace_tick(pace: Pace, d, mistake: float, rival_left: float, player_left: float,
		catch_most := 1.0, lead_ease := LEAD_EASE, catch_gap := Vector2(CATCH_FROM, CATCH_FULL)) -> float:
	if pace.route_total <= 0.0 and is_finite(player_left) and is_finite(rival_left):
		pace.route_total = maxf(player_left, rival_left)
	var want := 1.0
	var boost := 1.0
	if rival_left < INF and player_left < INF:
		var lead_s := (player_left - rival_left) / own_pace(d.race_top, d.race_share)
		want = effort_of(lead_s, lead_ease)
		boost = boost_of(lead_s, catch_most, catch_gap)
	pace.effort = move_toward(pace.effort, want, EFFORT_RATE * 0.2)
	pace.boost = move_toward(pace.boost, boost, CATCH_RATE * 0.2)
	pace.boost_hi = maxf(pace.boost_hi, pace.boost)
	d.race_boost = pace.boost
	var effort := minf(pace.effort, 1.0 / maxf(d.race_share, 0.01))
	d.race_effort = effort
	d.race_corner = pace.effort * pace.boost
	d.race_mistake = mistake * lerpf(1.0, PUSH_MISTAKES, clampf((pace.effort - 1.0) / (EFFORT_PUSH - 1.0), 0.0, 1.0))
	pace.lo = minf(pace.lo, effort)
	pace.hi = maxf(pace.hi, effort)
	return effort


## Whether a car at `p` has reached the finish at `goal`: inside its circle (FINISH_RADIUS m on the
## ground), or on a road that runs through the circle (`ends`, RacePlanner.ends), level with it in
## whichever lane. The finish line runs across the carriageway, for the player as for a rival
## (traffic.gd `race_to`): the outer lanes of a wide street pass the circle a lane or two out (at
## the Palace two of Emilii Plater's three), and a car in them has passed the finish all the same.
## On that road only: within HOME_SNAP m of one of its lanes and at its height, so not from the
## pavement beside it and not from the street under a bridge.
static func home_at(lane_graph: LaneGraph, p: Vector3, goal: Vector3, finish_ends: Dictionary) -> bool:
	var gap := Vector2(p.x - goal.x, p.z - goal.z).length()
	if gap < FINISH_RADIUS:
		return true
	if finish_ends.is_empty() or gap > FINISH_RADIUS + RacePlanner.END_REACH:
		return false
	var hit := lane_graph.snap(Vector2(p.x, p.z), HOME_SNAP)
	if hit.is_empty() or not finish_ends.has(hit[0]):
		return false
	var e: int = hit[0]
	var s: float = hit[2]
	return s >= finish_ends[e].x and s <= finish_ends[e].y and absf(p.y - lane_graph.height(e, s)) < RacePlanner.END_LEVEL


## The driving distance from ground point `p` to the node of `dist` (at `goal`): from the nearest
## lane (either direction of the road), or the straight line if `p` is off the roads. With `ends`
## (RacePlanner.ends: the roads through the finish's circle, `dist` made with their links) a road
## through the circle counts to where it enters.
static func remaining_from(lane_graph: LaneGraph, dist: PackedFloat32Array, p: Vector2, goal: Vector3, finish_ends := {}) -> float:
	var hit := lane_graph.snap(p, 25.0)
	if hit.is_empty():
		return p.distance_to(Vector2(goal.x, goal.z)) * 1.3
	var e: int = hit[0]
	var s: float = hit[2]
	var best := _metres_on(lane_graph, dist, e, s, finish_ends)
	var rev := lane_graph.e_reverse[e]
	if rev >= 0:
		best = minf(best, _metres_on(lane_graph, dist, rev, lane_graph.e_len[e] - s, finish_ends) + 25.0)
	return best


## The metres from s on edge e to the finish of `dist`, or to where e enters the finish's circle.
static func _metres_on(lane_graph: LaneGraph, dist: PackedFloat32Array, e: int, s: float, finish_ends: Dictionary) -> float:
	if finish_ends.has(e) and s <= finish_ends[e].y:
		return maxf(finish_ends[e].x - s, 0.0)
	return lane_graph.remaining(dist, e, s)
