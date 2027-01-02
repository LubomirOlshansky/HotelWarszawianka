extends RefCounted
## The kamikaze taxi (F, 2027-01-01): a tired liftback with a taxi sign, ahead of the player in free driving, that does
## what nobody expects. It cuts into the player's lane and stops dead for a fare nobody else can see, or swings round across the street.
## The wild taxis that race and cut in are crazy_drivers.gd's; this is the one who never looks in the mirror.
##
## road_life.gd owns it and steps it at 4 Hz. A town taxi going the player's way is taken, or one is put out where the
## player can't see it appear. It dawdles until the player is REACT seconds of their own speed away, then acts, so there
## is always room to brake or go round (never nearer than LEAST.x). Each act once before one comes again. No card and no
## pay: getting past it closely is daring.gd's business. Then it drives off in a hurry as ordinary traffic.

const RouteAhead := preload("res://scripts/route_ahead.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Models := preload("res://scripts/models.gd")
const Pacer := preload("res://scripts/pacer.gd")

const ACTS: Array[StringName] = [&"stop", &"turn"]
const FAMILY := &"kamikaze_taxi"
## Moving seconds before the first one and between two.
static var FIRST: float = Pacer.num("street_moments", "kamikaze_first")
static var GAP: float = Pacer.num("street_moments", "kamikaze_gap")
## The street has had no other moment for this long.
static var QUIET: float = Pacer.num("street_moments", "kamikaze_quiet")
const LOOK := 1.0
## Most come out of the town's own traffic, so for the last SOON moving seconds before one is due, and until it is
## found, more of the cars born out of sight are taxis: one put there itself would have to start past the clear road,
## too far to be met before the next lights.
const SOON := 90.0
const WISH := 0.5
## Where one is taken or put out from above, metres ahead. The street lens can send it farther up the road.
const AHEAD := Vector2(45.0, 120.0)
const SIDE := 9.0
## It is slower than the town until it acts, so the player catches up; then it is late.
const DAWDLE := 0.45
## Farther than READS through the street lens nobody can tell a car's pace: there it crawls, so they meet sooner.
const CRAWL := 0.2
const READS := 92.0
## What the town's traffic does, m/s.
const PACE := 13.9
const HURRY := 1.45
## It acts when the player is this many seconds behind it at their speed, between LEAST.x and LEAST.y metres.
const REACT := {&"stop": 3.0, &"turn": 3.2}
const LEAST := Vector2(18.0, 44.0)
## Below this speed (km/h) of the player's nothing happens: behind a crawling car it is no joke.
const SLOWEST := 22.0
const STOPS := 6.0
## It acts only with this much open road before it.
const CLEAR := 16.0
## The cut into the player's lane takes at most this long, then it stops where it is.
const CUTS := 1.6
## No stop this near (m) to a lane shut by road works: the other lane would be the only way past.
const WORKS := 60.0
const TURN_SPEED := 5.0
## A turn that finds no room for this long becomes a stop.
const TURN_TRIES := 2.0
## The ordinary time and distance to give up on a taxi. Distant street-lens starts get more room.
const LIFE := 40.0
const BEHIND := 15.0
const FAR := 200.0
const RETRY := 0.4
const BUBBLE := Color("#f3c72b")
## Sun-tired white, beige and grey.
const PAINT: Array[String] = ["#d6d8da", "#cbbd9f", "#a9adb0"]

var life: Node
## An act a test asks for, at once and out of the beat ("" none, "now" any).
var forced := ""
## The one on the road: {d, generation, act, n, pace, age, t, state, try_at, spoke, patience}; {}: none. `state` 0 comes, 1 acts, 2 leaves.
var out := {}
var sent := 0
var acted := 0
var _next_at := FIRST
var _wait := 0.0
var _last := &""


func _init(owner: Node) -> void:
	life = owner


func active() -> bool:
	return not out.is_empty()


## Until it has acted no other small scene starts.
func waiting() -> bool:
	return active() and int(out["state"]) < 2


func step(dt: float, v: Array) -> void:
	life.traffic.taxi_wish = WISH if not active() and (forced != "" or life._recency.moving > _next_at - SOON) else 0.0
	if active():
		_follow(dt, v)
		return
	_wait -= dt
	if _wait > 0.0 or bool(v[2]) or float(v[1]) < SLOWEST or life._quiet() or _at_work():
		return
	_wait = LOOK
	if forced == "" and (life._recency.moving < _next_at or not _room()):
		return
	_send(v)


## Never while the player carries an order or is on a job: the delay would cost them.
func _at_work() -> bool:
	return life.free_drive.is_valid() and not bool(life.free_drive.call())


func _room() -> bool:
	if life.waits() or not life._prepared_near.is_empty() or not life.stall.is_empty():
		return false
	for row: Dictionary in [life._recency.status(false)] + Rules.ask(life.peers):
		if minf(float(row["small_age"]), float(row["major_age"])) < QUIET or bool(row["small_waiting"]) or bool(row["major_active"]) \
				or not (row["prepared_near"] as Dictionary).is_empty():
			return false
	return true


func _send(v: Array) -> void:
	var me: Vector3 = v[0]
	var b: Vector3 = life.car.global_basis.z
	var way := -Vector2(b.x, b.z).normalized()
	var traffic: Traffic = life.traffic
	var speed := float(v[1]) / 3.6
	if not traffic.through_lens():
		speed = maxf(speed, 8.0)
	var d := _town_taxi(me, way, speed)
	var borrowed := d != null
	if d == null:
		d = _new_taxi(me, way, speed)
	if d == null:
		return
	sent += 1
	var act := _pick(d)
	var away := d.pos.distance_to(me)
	var patience := LIFE
	if traffic.through_lens() and away > AHEAD.y:
		patience = maxf(LIFE, _catch_up(away, speed).x + STOPS + CUTS + TURN_TRIES + LOOK)
	out = {"d": d, "generation": d.generation, "act": act, "n": sent, "pace": d.pace(), "age": 0.0, "t": 0.0, "state": 0, "try_at": 0.0, "spoke": false, "patience": patience}
	_last = act
	d.persistent = true
	d.set_pace(Vector2.ONE * DAWDLE)
	life._log("kamikaze: %s by a taxi %s %d m ahead" % [act, "of the town's" if borrowed else "put there", roundi(away)])


func _pick(d: Traffic.Driver) -> StringName:
	if ACTS.has(StringName(forced)):
		return StringName(forced)
	return &"turn" if _last != &"turn" and life.graph.e_reverse[d.edge] >= 0 else &"stop"


func _fits(d: Traffic.Driver) -> bool:
	return d.kind == Traffic.Kind.TAXI and d.shape in [Models.TAXI_CITY, Models.TAXI_APP] and not (d.loud or d.persistent or d.parked or d.ghost or d.in_conn) and d.crazy == 0 and d.node == null \
			and d.race_accel <= 0.0 and d.tag == "" and d.edge >= 0 and life.graph.e_tn[d.edge] < 0


func _town_taxi(me: Vector3, way: Vector2, speed: float) -> Traffic.Driver:
	var best: Traffic.Driver
	var least := INF
	var traffic: Traffic = life.traffic
	var reach := traffic.scene_reach(AHEAD.y)
	for d: Traffic.Driver in traffic.drivers():
		if not _fits(d) or absf(d.pos.y - me.y) > Traffic.BODY_LEVEL_GAP:
			continue
		var rel := Vector2(d.pos.x - me.x, d.pos.z - me.z)
		var along := rel.dot(way)
		if along < AHEAD.x or along > reach or along > least or absf(rel.cross(way)) > SIDE or Vector2(-sin(d.yaw), -cos(d.yaw)).dot(way) < 0.9 \
				or not _runway(d.edge, d.s, along, speed):
			continue
		least = along
		best = d
	return best


## The seconds until a taxi this far ahead is near enough to act, and the metres it covers meanwhile: it crawls
## while it is too far to read, then dawdles. The floor keeps the wait bounded behind a player as slow as it.
static func _catch_up(away: float, speed: float) -> Vector2:
	var react_at := clampf(speed * float(REACT[&"stop"]), LEAST.x, LEAST.y)
	var far := maxf(away - READS, 0.0) / maxf(speed - PACE * CRAWL, 1.0)
	var near := maxf(minf(away, READS) - react_at, 0.0) / maxf(speed - PACE * DAWDLE, 1.0)
	return Vector2(far + near, (far * CRAWL + near * DAWDLE) * PACE)


## Whether it can be caught up with before its next stop line: a light would only put it in a queue.
func _runway(e: int, s: float, away: float, speed: float) -> bool:
	var pace := PACE * DAWDLE
	var goes := maxf(away - LEAST.y, 0.0) * pace / maxf(speed - pace, 2.0)
	if away > AHEAD.y and life.traffic.through_lens():
		goes = _catch_up(away, speed).y
	var stops: PackedFloat32Array = life.graph.e_stops[e]
	for k in range(0, stops.size(), 3):
		if stops[k] > s:
			return stops[k] - s > goes + CLEAR
	return true


func _new_taxi(me: Vector3, way: Vector2, speed: float) -> Traffic.Driver:
	var traffic: Traffic = life.traffic
	var graph: LaneGraph = life.graph
	var reach := traffic.scene_reach(AHEAD.y)
	var ask := RouteAhead.Request.new()
	ask.arrival = Vector2(AHEAD.x / speed, reach / speed)
	ask.reach = reach
	ask.limit = reach
	var size: Vector3 = Models.TRAFFIC[Traffic.Kind.TAXI][Models.TAXI_CITY]["size"]
	## A visible sample must not use up one of RouteAhead's eight candidate slots.
	ask.suitable = func(at: Vector3) -> bool: return not traffic.birth_visible(at, 2.5, size.z * 0.5)
	for c: Dictionary in RouteAhead.candidates(graph, {}, me, way, speed, ask):
		var e: int = c["edge"]
		var s: float = c["s"]
		var lane: int = c["lane"]
		var point: Vector2 = c["point"]
		var at := Vector3(point.x, c["height"], point.y)
		if not traffic.lane_free(e, lane, s - 9.0, s + 9.0, 0.0) or not _runway(e, s, at.distance_to(me), speed):
			continue
		var d := traffic.add_car(e, lane, s, Models.TAXI_CITY, Color(PAINT[life._rng.randi() % PAINT.size()]), Traffic.DRESS_NONE, Traffic.Kind.TAXI)
		if d != null:
			d.v = 6.0
		return d
	return null


func _follow(dt: float, v: Array) -> void:
	var d: Traffic.Driver = out["d"]
	if not d.active or d.generation != int(out["generation"]):
		_over("gone")
		return
	out["age"] = float(out["age"]) + dt
	var me: Vector3 = v[0]
	var b: Vector3 = life.car.global_basis.z
	var way := -Vector2(b.x, b.z)
	var rel := Vector2(d.pos.x - me.x, d.pos.z - me.z)
	var along := rel.dot(way)
	var away := d.pos.distance_to(me)
	if int(out["state"]) == 0 and _at_work():
		_over("not met")  # before it can act: an order may have come since the last step
		return
	var traffic: Traffic = life.traffic
	var unread: bool = traffic.through_lens() and away > READS
	match int(out["state"]):
		0:
			d.set_pace(Vector2.ONE * (CRAWL if unread else DAWDLE))
			var speed := float(v[1]) / 3.6
			if away < clampf(speed * float(REACT[out["act"]]), LEAST.x, LEAST.y) and away > maxf(speed * 2.0, LEAST.x * 0.8) and along > 0.0 \
					and absf(rel.cross(way)) < SIDE and Vector2(-sin(d.yaw), -cos(d.yaw)).dot(way) > 0.85 \
					and not d.in_conn and d.v > 1.5 and (out["act"] == &"turn" or _open_road(d)) and _in_the_way(d, me) and life.traffic.moment_visible(d.pos, me.y):
				_act(d, dt, float(v[1]))
				if not active():
					return
		1:
			out["t"] = float(out["t"]) + dt
			if out["act"] == &"stop" and d.speed_factor > 0.0 and (float(out["t"]) > CUTS or d.lane == _lane_of(d, me) and absf(d.off - d.off_target) < 0.5):
				d.set_pace(Vector2.ZERO)
				d.indicator = Traffic.Indicator.HAZARDS
			if float(out["t"]) > (STOPS if out["act"] == &"stop" else 2.5) or (out["act"] == &"stop" and _at_work()):
				out["state"] = 2
				d.set_pace(Vector2.ONE * HURRY)
				d.indicator = Traffic.Indicator.OFF
	# Also as it comes back towards the player: the turn itself is over in two seconds.
	if int(out["state"]) != 0 and not bool(out["spoke"]) and life._clock >= float(out["try_at"]):
		out["try_at"] = life._clock + RETRY
		out["spoke"] = _say(d)
		if bool(out["spoke"]):
			life._log("kamikaze: says its line")
	# Caught by a red light with the player close, or the player is already on its bumper: no fair surprise left in it. It drives on as
	# the town does instead of holding them up, and the next one gets its turn.
	if int(out["state"]) == 0 and ((d.v < 1.0 and float(out["age"]) > 3.0 and away < LEAST.y) or (along > 0.0 and away < LEAST.x)):
		_over("held up")
		return
	var far := maxf(FAR, traffic.scene_reach(AHEAD.y) + 20.0)
	if int(out["state"]) != 1 and (float(out["age"]) > float(out["patience"]) or along < -BEHIND or away > far or life._quiet() or _at_work()):
		_over("done" if int(out["state"]) == 2 else "not met")


func _act(d: Traffic.Driver, dt: float, kmh: float) -> void:
	if out["act"] == &"turn" and not _turn(d):
		out["t"] = float(out["t"]) + dt
		if float(out["t"]) < TURN_TRIES:
			return
		out["act"] = &"stop"
		if _works_near(d):
			_over("not met")
			return
	if out["act"] == &"stop":
		var lane := _lane_of(d, life.car.global_position)
		if lane != d.lane:
			life.traffic._change_lane_to(d, lane)
	out["state"] = 1
	out["t"] = 0.0
	acted += 1
	life.met_small(FAMILY, d.pos)
	var generation := d.generation
	Exposure.report(&"road_life", FAMILY, out["n"], Exposure.Stage.ACTION,
			func() -> Variant: return d.pos if d.active and d.generation == generation else null, false, "", Exposure.Moment.SMALL)
	life._log("kamikaze: %s %d m ahead at %d km/h" % [out["act"], roundi(d.pos.distance_to(life.car.global_position)), roundi(kmh)])


## Nothing ahead of it to stop for: in a queue or at a red light its stop would be no surprise.
func _open_road(d: Traffic.Driver) -> bool:
	return not _works_near(d) and life.traffic._red_gap(d) > CLEAR and life.traffic.lane_free(d.edge, d.lane, d.s + d.length * 0.5 + 1.0, d.s + CLEAR, 0.0)


## Road works shut a lane of its road beside it or soon after: whoever stops there closes the street.
func _works_near(d: Traffic.Driver) -> bool:
	for k in int(life.graph.e_lanes[d.edge]):
		if life.graph.lane_closed(d.edge, k, d.s - d.length, d.s + WORKS):
			return true
	return false


## The player has it before them: on its road, in its lane or the next one, and nothing stands between the two.
## A turn shows over the roof of an ordinary car, so there only a van or a lorry hides it.
func _in_the_way(d: Traffic.Driver, me: Vector3) -> bool:
	var ahead := Vector2(d.pos.x - me.x, d.pos.z - me.z)
	var far := ahead.length()
	var way := ahead / far
	if out["act"] == &"stop" and absf(_side(d, me)) > float(life.graph.e_lw[d.edge]) * 1.5:
		return false
	for o: Traffic.Driver in life.traffic.drivers():
		if o == d or not o.active or o.parked or (out["act"] == &"turn" and o.size.y < 1.9) or absf(o.pos.x - me.x) > far or absf(o.pos.z - me.z) > far:
			continue
		var rel := Vector2(o.pos.x - me.x, o.pos.z - me.z)
		var along := rel.dot(way)
		if along > 3.0 and along < far and absf(rel.cross(way)) < 1.8 and Vector2(-sin(o.yaw), -cos(o.yaw)).dot(way) > 0.0:
			return false
	return true


## Metres to the right of the taxi.
static func _side(d: Traffic.Driver, at: Vector3) -> float:
	return Vector2(at.x - d.pos.x, at.z - d.pos.z).dot(Vector2(cos(d.yaw), -sin(d.yaw)))


## The lane of the taxi's road that `at` is in, its own where that is no lane beside it.
func _lane_of(d: Traffic.Driver, at: Vector3) -> int:
	var graph: LaneGraph = life.graph
	var k := roundi((d.off + _side(d, at) - graph.lane_offset(d.edge, 0)) / graph.e_lw[d.edge])
	return k if absi(k - d.lane) == 1 and k >= 0 and k < graph.e_lanes[d.edge] else d.lane


func _turn(d: Traffic.Driver) -> bool:
	var graph: LaneGraph = life.graph
	var rev := graph.e_reverse[d.edge]
	if rev < 0:
		return false
	return life.traffic.turn_round(d, rev, clampf(graph.e_len[d.edge] - d.s, graph.e_s0[rev] + 0.5, maxf(graph.e_s1[rev] - 1.0, graph.e_s0[rev] + 0.5)), TURN_SPEED)


func _say(d: Traffic.Driver) -> bool:
	return life.dialogue == null or not life.dialogue.say_reaction(d.speech_anchor(d.size.y + 0.2), "", life.LINES, "kamikaze_%s" % out["act"], 3.2, BUBBLE,
			d.size.y + 0.2, true, "crazy").is_empty()


func _over(why: String) -> void:
	var d: Traffic.Driver = out["d"]
	if d.active and d.generation == int(out["generation"]):
		d.set_pace(out["pace"])
		d.persistent = false
		if d.indicator == Traffic.Indicator.HAZARDS:
			d.indicator = Traffic.Indicator.OFF
	if int(out["state"]) > 0:
		Exposure.report(&"road_life", FAMILY, out["n"], Exposure.Stage.CLEARED)
		_next_at = life._recency.moving + GAP * life._rng.randf_range(0.8, 1.3)
	life._log("kamikaze: %s after %.0f s" % [why, out["age"]])
	out = {}
