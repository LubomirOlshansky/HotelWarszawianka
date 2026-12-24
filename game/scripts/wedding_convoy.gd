extends RefCounted
## The wedding convoy the player drives in (F 2026-12-23, "you have to keep up with it";
## docs/design/wedding-quest.md, phase 1): Krzychu's car ahead, the player second, three guests behind.
##
## One leader, because a column ahead of the player tore apart in traffic (up to 1.6 km). It waits for the
## player and is never lost: `pace` turns the gap into how much of its car the leader uses. The gap is
## the smaller of the metres by road and in a straight line, so one missed turn in the one-way streets
## does not read as lost. Falling behind fails nothing. The ribbon (`ribbon`) grows with the metres
## driven close behind the leader and never shrinks.
##
## The cars are town cars in wedding dress (traffic.gd `add_car`, DRESS_WEDDING) on the racers' driver
## (`RaceSession.arm_racer`, `race_to`): no draw call and no mind of their own. This owns when they wait,
## when a car that fell behind or got stuck is moved out of sight, and the end. While it is on, the
## town's traffic is held to `TRAFFIC_MOST`: on Busy the leader stood for a third of the way.
##
## Whoever owns it calls `start`, then `tick` every frame, then `end`, whatever happened. `onward` sends the same
## cars down the next leg from where they stand. It has no HUD
## and no words: what happened comes out of `said` as a name (SAID).

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Models := preload("res://scripts/models.gd")
const Settings := preload("res://scripts/settings.gd")

## What `said` may say: the player came back into the convoy; the leader waits for them; they are ahead
## of it; it slips through a red light in sight; it is stuck and waves the player past; the convoy drove
## on without them; it stands at the stop.
const SAID: Array[StringName] = [&"close", &"wait", &"ahead", &"amber", &"wave", &"gone_on", &"there"]

const GUESTS := 3
## The leader's top speed (m/s, 73 km/h once the driver's share of the car is off it).
const TOP := 26.0
const PACE := Vector2(1.3, 1.2)
## The gap (m): full pace up to CLOSE, eased to a quarter at EASY, rolling to FAR, waiting over it, off
## again under BACK.
const CLOSE := 20.0
const EASY := 45.0
const FAR := 100.0
const BACK := 60.0
const EASED := 0.25
const ROLL := 0.2
## In the convoy: the gap the ribbon grows at (m), and the share of the leg driven so that fills it.
const TOGETHER := 45.0
const RIBBON_FULL := 0.8
## The guests drive like a town car this much faster and stronger.
const GUEST_PACE := 2.2
const GUEST_PULL := 2.5
## The grid (m between cars) and the guests' place behind the player (m).
const SPACING := 11.0
const GUEST_BACK := 8.0
## The town's traffic during a leg, at most (Settings' Low).
const TRAFFIC_MOST: float = Settings.TRAFFIC[1]
## The slow looks (the player's place on the road, the guests, the waits).
const TICK := 0.25
## A guest this far behind the player and out of sight is put back in line, on the way the player came.
const GUEST_LOST := 110.0
const RESEAT := Vector2(55.0, 100.0)
const TRAIL_STEP := 6.0
const TRAIL_MOST := 24
## The player is away: waited for this long (s), or this far off (m). The convoy drives on unseen.
const AWAY_T := 90.0
const AWAY_M := 600.0
## The leader stuck (slower than STUCK_V while it need not wait): HOP_T s later and out of sight it is
## put HOP_M on along its way; still stuck in sight after WAVE_T it waves the player past.
const STUCK_V := 1.0
const HOP_T := 20.0
const HOP_M := 40.0
const WAVE_T := 35.0
## The brakes the leader comes to its stop with (m/s²).
const STOP_BRAKE := 2.5
## The search for the way: no further than this from the leg's end (m).
const SEARCH := 5000.0

## GATHERED: it stands on its grid and waits for `go` (the couple are still in the Old Town, or at the brama).
enum State { OFF, ROLLING, WAITING, WAVED, THERE, GATHERED }

var state := State.OFF
var lead: Traffic.Driver
var guests: Array[Traffic.Driver] = []
## Metres from the player to the leader now; below zero the player is ahead.
var gap := 0.0
## 0 to 1: how much of the leg was driven together.
var ribbon := 0.0
var length := 0.0
## Where the leader stops: [edge, lane, s] and the point.
var stop: Array = []
var stop_at := Vector3.ZERO
## Counters for the check: cars put back in line, hops of a stuck leader.
var reseats := 0
var hops := 0
var said := Callable()

var _graph: LaneGraph
var _traffic: Traffic
var _dist := PackedFloat32Array()
var _stop_left := 0.0
var _most := INF
var _density := 1.0
var _tick := 0.0
var _road: Array = []
var _my_left := INF
var _trail: Array[Array] = []
var _driven := 0.0
var _lead_was := 0.0
var _away := 0.0
var _stuck := 0.0
var _close := true
var _ahead := false
var _ambered := false


## How much of its car the leader uses at a gap of `m` metres; 0: it waits.
static func pace(m: float) -> float:
	if m < CLOSE:
		return 1.0
	if m < EASY:
		return lerpf(1.0, EASED, (m - CLOSE) / (EASY - CLOSE))
	return ROLL if m <= FAR else 0.0


func setup(graph: LaneGraph, traffic: Traffic) -> void:
	_graph = graph
	_traffic = traffic


## The leg's way: the metres to its end, its stop and its length. False: it does not lie on this map.
func lay(leg: Dictionary) -> bool:
	var to := _graph.nearest_node(_point(leg["to"]))
	if to < 0:
		return false
	_dist = _graph.distances_to(to, SEARCH, false)
	_road = _on_way(_point(leg["from"]))
	stop = _on_way(_point(leg["stop"]))
	if _road.is_empty() or stop.is_empty():
		return false
	_stop_left = _graph.remaining(_dist, stop[0], stop[2])
	_my_left = _graph.remaining(_dist, _road[0], _road[2])
	length = _my_left - _stop_left
	var p := _graph.point_at(stop[0], stop[2], _graph.lane_offset(stop[0], stop[1]))
	stop_at = Vector3(p.x, _graph.height(stop[0], stop[2]), p.y)
	return _my_left < INF and length > 100.0


## The player's place on the grid: where the car stands and which way it faces (after `lay`).
func grid() -> Transform3D:
	var p := _graph.point_at(_road[0], _road[2], _graph.lane_offset(_road[0], _road[1]))
	var d := _graph.direction(_road[0], _road[2])
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, _graph.height(_road[0], _road[2]), p.y))


## The point `m` metres on from the grid along the leg, and the way there: [Vector2, Vector2], or [] past its end.
func ahead(m: float) -> Array:
	var spot := _along(_road, m)
	return [] if spot.is_empty() else [_graph.point_at(spot[0], spot[2]), _graph.direction(spot[0], spot[2])]


## Where the player's car stands behind the parked leader, for a run taken up again there (after `lay`).
func parked_behind() -> Transform3D:
	var spot := _behind(stop, SPACING)
	if spot.is_empty():
		spot = stop
	var p := _graph.point_at(spot[0], spot[2], _graph.lane_offset(spot[0], spot[1]))
	var d := _graph.direction(spot[0], spot[2])
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, _graph.height(spot[0], spot[2]), p.y))


## The leg's junctions as edges, the shortest way from the grid to its end.
func way() -> PackedInt32Array:
	var out := PackedInt32Array([_road[0]])
	while out.size() < 400:
		var f := _next(out[-1])
		if f < 0:
			break
		out.append(f)
	return out


## The cars on the road round the player's place, and off; `gather`: they stand there until `go`. False: no cars
## left in the pool.
func start(dice := 0, gather := false) -> bool:
	var ahead := _along(_road, SPACING)
	lead = _car(ahead, 1, Color("#f4f4f0"))
	if lead == null:
		return false
	RaceSession.arm_racer(lead, RaceSession.race_stats_of(Ladder.racer(0)), PACE, TOP, {}, dice)
	lead.race_mistake = 0.0
	var spot := _road
	for i in GUESTS:
		spot = _behind(spot, SPACING)
		if spot.is_empty():
			break
		var paints: Array = Models.TRAFFIC[0][i]["paint"]
		var d := _car(spot, i, Color(paints[(dice + i) % paints.size()]))
		if d != null:
			# Town cars in a hurry, not racers: three more racers cost 0.4 ms a frame in the cloud.
			d.speed_factor = GUEST_PACE
			d.accel_factor = GUEST_PULL
			guests.append(d)
	_most = _traffic.density_most
	_density = _traffic.density
	_traffic.density_most = minf(_most, TRAFFIC_MOST)
	_traffic.density = minf(_traffic.density, TRAFFIC_MOST)
	_lead_was = _traffic.remaining(lead)
	state = State.ROLLING
	if gather:
		state = State.GATHERED
		for d: Traffic.Driver in [lead] + guests:
			d.v = 0.0
			d.held = true
	return true


## A gathered convoy drives off.
func go() -> void:
	if state == State.GATHERED:
		state = State.ROLLING
		_lead_was = _traffic.remaining(lead)


## The leader is still a car on the road (a crash of its own, a cleared street: the quest goes on without it).
func leads() -> bool:
	return state != State.OFF and lead != null and lead.active


## Parked at a leg's stop, the same cars drive the next leg from where they stand, the player from `from`.
## False: they can't.
func onward(leg: Dictionary, from: Vector2) -> bool:
	if not leads() or not lay(leg):
		return false
	_road = _on_way(from)
	_my_left = INF if _road.is_empty() else _graph.remaining(_dist, _road[0], _road[2])
	_trail.clear()
	_driven = 0.0
	ribbon = 0.0
	_away = 0.0
	_stuck = 0.0
	_close = true
	_ahead = false
	_ambered = false
	for d: Traffic.Driver in [lead] + guests:
		if d.active:
			d.v_cap = 0.0
			_send(d)
	_lead_was = _traffic.remaining(lead)
	state = State.ROLLING
	return true


func _car(spot: Array, shape: int, paint: Color) -> Traffic.Driver:
	if spot.is_empty():
		return null
	var d := _traffic.add_car(spot[0], spot[1], spot[2], shape, paint, Traffic.DRESS_WEDDING)
	if d == null:
		return null
	_send(d)
	return d


## On its way, dressed: a car put somewhere else (`_put`) starts as a plain one (traffic.gd `_start`).
func _send(d: Traffic.Driver) -> void:
	d.dress = Traffic.DRESS_WEDDING
	d.slips_lights = true
	_traffic.race_to(d, _graph_end(), _dist)


func _graph_end() -> int:
	return _dist.find(0.0)


## Every frame of a leg: the player's place and the way it faces.
func tick(dt: float, at: Vector3, heading: Vector2) -> void:
	if state == State.OFF or not lead.active:
		return
	_tick -= dt
	var slow := _tick <= 0.0
	if slow:
		_tick += TICK
		_find_player(at, heading)
	var left := _traffic.remaining(lead)
	var straight := Vector2(at.x - lead.pos.x, at.z - lead.pos.z).length()
	gap = minf(_my_left - left, straight) if _my_left < INF else straight
	if gap < 0.0:
		gap = -minf(-gap, straight)
	# At the stop before the leader, on either carriageway: ahead of it, whatever the way round by the lanes is.
	var short := Vector2(at.x - stop_at.x, at.z - stop_at.z).length()
	if short < FAR and short < left - _stop_left:
		gap = -straight
	if state == State.GATHERED:
		for d: Traffic.Driver in [lead] + guests:
			d.held = true
		return
	if absf(gap) < TOGETHER and state == State.ROLLING:
		_driven += clampf(_lead_was - left, 0.0, 2.0)
		ribbon = clampf(_driven / (length * RIBBON_FULL), 0.0, 1.0)
	_lead_was = left
	_drive_lead(left)
	if slow:
		_moods(straight)
		_guests(left)


## Where the player is on the leg's roads. The road they were on is asked first: a look at every road
## round the car is only for a new one.
func _find_player(at: Vector3, heading: Vector2) -> void:
	var p := Vector2(at.x, at.z)
	var hit := _road
	var on := false
	if not _road.is_empty():
		var s := clampf(_graph.project(_road[0], p), _graph.e_s0[_road[0]], _graph.e_s1[_road[0]])
		if s < _graph.e_s1[_road[0]] - 1.0 and _graph.point_at(_road[0], s).distance_to(p) < 6.0 \
				and _graph.direction(_road[0], s).dot(heading) > 0.3:
			hit = [_road[0], _road[1], s]
			on = true
	if not on:
		hit = _graph.snap(p, 14.0, heading, true, false, false, false, at.y)
	if hit.is_empty():
		_my_left = INF
		return
	_road = hit
	_my_left = _graph.remaining(_dist, hit[0], hit[2])
	if _trail.is_empty() or (_trail[-1][3] as Vector2).distance_to(p) > TRAIL_STEP:
		_trail.append([hit[0], hit[1], hit[2], p])
		if _trail.size() > TRAIL_MOST:
			_trail.pop_front()


func _drive_lead(left: float) -> void:
	var to_stop := left - _stop_left
	if state == State.THERE or to_stop < 1.0:
		lead.held = true
		if state != State.THERE:
			state = State.THERE
			_say(&"there")
		return
	var want := pace(gap)
	if state == State.WAITING and gap > BACK:
		want = 0.0
	if want <= 0.0 and state == State.ROLLING:
		state = State.WAITING
		_say(&"wait")
	elif want > 0.0 and state == State.WAITING:
		state = State.ROLLING
	lead.held = want <= 0.0
	lead.race_effort = maxf(want, ROLL)
	# The last metres on the brakes, not on the driver's end of the road: that lies further on.
	var most := sqrt(2.0 * STOP_BRAKE * maxf(to_stop - 1.0, 0.05))
	lead.v_cap = most if most < lead.v + 1.0 else 0.0


## What the convoy makes of the player, at TICK.
func _moods(straight: float) -> void:
	if state == State.THERE:
		return
	var seen := _traffic.on_screen(lead.pos, lead.size.y)
	var close := gap < TOGETHER
	if close and not _close and gap >= 0.0:
		_say(&"close")
	if close or gap > FAR:
		_close = close
	if gap < -CLOSE and not _ahead:
		_say(&"ahead")
	_ahead = gap < -CLOSE or (_ahead and gap < 0.0)
	# Once a leg: the first is a joke, the fifth is not.
	if not _ambered and seen and lead.in_conn and lead.v > 4.0 and _on_red(lead):
		_ambered = true
		_say(&"amber")
	_away = _away + TICK if state == State.WAITING else 0.0
	if (_away > AWAY_T or straight > AWAY_M) and not seen:
		_drive_on()
		return
	_stuck = _stuck + TICK if state != State.WAITING and lead.v < STUCK_V else 0.0
	if _stuck > HOP_T and not seen:
		_hop()
	elif _stuck > WAVE_T and state == State.ROLLING:
		state = State.WAVED
		_say(&"wave")


func _on_red(d: Traffic.Driver) -> bool:
	var stops := _graph.e_stops[d.edge]
	return d.run_red and stops.size() >= 3 and _graph.light(int(stops[-2]), int(stops[-1])) != LaneGraph.GREEN


## A stuck leader, put on along its way where nobody looks.
func _hop() -> void:
	var to := _along([lead.edge, lead.lane, lead.s], HOP_M)
	if _free_unseen(to, lead):
		_put(lead, to)
		hops += 1
		_stuck = 0.0


## The player is far off: the convoy is at the stop before them.
func _drive_on() -> void:
	if not _free_unseen(stop, lead):
		return
	_put(lead, stop)
	# Past the leader: the place behind it is the couple's, and a side street has one lane.
	var spot := stop
	for d in guests:
		spot = _along(spot, SPACING)
		if _free_unseen(spot, d) and not _traffic.on_screen(d.pos, d.size.y):
			_put(d, spot)
	state = State.THERE
	lead.held = true
	_say(&"gone_on")


## The guests: behind the player, whatever their car could do; one left behind is put back in line.
func _guests(lead_left: float) -> void:
	var line := _my_left
	for i in guests.size():
		var d := guests[i]
		if not d.active:
			continue
		var left := _traffic.remaining(d)
		var room := left - _stop_left - SPACING * (i + 1)
		d.held = state == State.THERE and room < 2.0
		var ahead_of := left - line - GUEST_BACK
		# Nobody passes the couple's car, and the last metres behind a parked leader are a roll.
		d.v_cap = 0.0
		if ahead_of < 6.0 and line < INF and left > lead_left - GUEST_BACK:
			d.v_cap = maxf(_player_speed() - 1.5, 0.6)
		if state == State.THERE and room < 25.0:
			d.v_cap = maxf(sqrt(2.0 * STOP_BRAKE * maxf(room, 0.05)), 0.6)
		if left - line > GUEST_LOST and not _traffic.on_screen(d.pos, d.size.y):
			_reseat(d)


func _player_speed() -> float:
	return Vector2(_traffic.player_vel.x, _traffic.player_vel.z).length()


func _reseat(d: Traffic.Driver) -> void:
	for i in range(_trail.size() - 1, -1, -1):
		var spot: Array = _trail[i]
		var back := _graph.remaining(_dist, spot[0], spot[2]) - _my_left
		if back > RESEAT.y:
			return
		if back >= RESEAT.x and _free_unseen(spot, d):
			_put(d, spot)
			d.v = _player_speed()
			reseats += 1
			return


func _put(d: Traffic.Driver, spot: Array) -> void:
	_traffic.teleport(d, spot[0], spot[1], spot[2])
	_send(d)


func _free_unseen(spot: Array, d: Traffic.Driver) -> bool:
	if spot.is_empty() or not _traffic.lane_free(spot[0], spot[1], spot[2] - 3.0, spot[2] + 3.0, 4.0):
		return false
	var p := _graph.point_at(spot[0], spot[2], _graph.lane_offset(spot[0], spot[1]))
	return not _traffic.on_screen(Vector3(p.x, _graph.height(spot[0], spot[2]), p.y), d.size.y)


## The leg is over, however: the cars are the town's again, still in their ribbons.
func end() -> void:
	if state == State.OFF:
		return
	state = State.OFF
	_traffic.density_most = _most
	# main.gd sets the density only when a setting changes: one lowered meanwhile stays.
	if is_equal_approx(_traffic.density, minf(_density, TRAFFIC_MOST)):
		_traffic.density = _density
	for d: Traffic.Driver in [lead] + guests:
		if not d.active:
			continue
		d.held = false
		d.v_cap = 0.0
		d.slips_lights = false
		_traffic.stop_racing(d)
		d.race_top = 0.0
		d.race_accel = 0.0
		d.speed_factor = 1.0
		d.accel_factor = 1.0
		d.persistent = false
	guests.clear()


func _say(what: StringName) -> void:
	if said.is_valid():
		said.call(what)


## A driver that knows the way, in the player's place on the grid (the check's and the bench's).
func test_driver(speed: float) -> Traffic.Driver:
	var d := _traffic.add_ghost(_road[0], _road[1], _road[2])
	d.speed_factor = speed
	d.accel_factor = 2.2
	_traffic.race_to(d, _graph_end(), _dist)
	return d


## The speed (m/s) that keeps a test driver off the leader's bumper, as a person does; 0: its own.
func manners(d: Traffic.Driver) -> float:
	return maxf(lead.v - 1.0, 0.5) if gap < 14.0 and gap > -5.0 and d.active else 0.0


# --- the road ------------------------------------------------------------------------------------

static func _point(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


## The lane at a point that leads to the leg's end the shorter way: [edge, lane, s] or [].
func _on_way(p: Vector2) -> Array:
	var hit := _graph.snap(p, 30.0, Vector2.ZERO, true)
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var s: float = hit[2]
	var rev := _graph.e_reverse[e]
	if rev >= 0 and _graph.remaining(_dist, rev, _graph.e_len[e] - s) < _graph.remaining(_dist, e, s):
		e = rev
		s = _graph.e_len[e] - s
	return [e, mini(hit[1], _graph.e_lanes[e] - 1), clampf(s, _graph.e_s0[e], _graph.e_s1[e])]


## The street after `e` on the way to the leg's end; -1 at the end.
func _next(e: int) -> int:
	if _dist[_graph.e_b[e]] <= 0.0:
		return -1
	var best := -1
	var least := INF
	for f in _graph.node_out[_graph.e_b[e]]:
		var m := _graph.remaining(_dist, f, _graph.e_s0[f])
		if f != _graph.e_reverse[e] and m < least:
			least = m
			best = f
	return best


## `m` metres on from a spot along the way: [edge, lane, s] or [].
func _along(spot: Array, m: float) -> Array:
	var e: int = spot[0]
	var s: float = spot[2]
	for hop in 12:
		if s + m <= _graph.e_s1[e]:
			return [e, mini(spot[1], _graph.e_lanes[e] - 1), s + m]
		m = maxf(m - (_graph.e_s1[e] - s), 0.0)
		e = _next(e)
		if e < 0:
			return []
		s = _graph.e_s0[e]
	return []


## `m` metres back from a spot, the straightest way in at every junction: [edge, lane, s] or [].
func _behind(spot: Array, m: float) -> Array:
	if spot.is_empty():
		return []
	var e: int = spot[0]
	var s: float = spot[2]
	for hop in 12:
		if s - m >= _graph.e_s0[e]:
			return [e, mini(spot[1], _graph.e_lanes[e] - 1), s - m]
		m = maxf(m - (s - _graph.e_s0[e]), 0.0)
		var into := _graph.direction(e, _graph.e_s0[e])
		var best := -1
		var most := 0.0
		for f in _graph.node_in[_graph.e_a[e]]:
			var k := _graph.direction(f, _graph.e_s1[f]).dot(into)
			if k > most:
				most = k
				best = f
		if best < 0:
			return []
		e = best
		s = _graph.e_s1[e]
	return []
