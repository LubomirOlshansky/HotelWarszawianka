extends "res://scripts/race_session.gd"
## A race on a closed course (closed_course.gd): race_session.gd with laps and gates. The racers drive
## the shared driver; what is new is the ruler. Everybody's metres left come from the course (`left_of`),
## so a gap between two cars is a gap on the road, with no search and no shortcut in it.
##
## Who drives a car is not asked here (F 2026-12-22, "a groundwork for multiplayer"): `Entrant` is a
## place in the race with its gates, laps and times, for the player as for a rival. The clock, the
## gates and the order are decided here and nowhere else; a ghost or a player on another phone
## later feeds `drive` the same way.
##
## No HUD, no words, no pay (closed_race.gd), and no game: check_closed_race.gd races it headless.

const ClosedCourse := preload("res://scripts/closed_course.gd")
const RaceCraft := preload("res://scripts/race_craft.gd")
const RaceGrade := preload("res://scripts/race_grade.gd")

## The field's pace against the player's (race_grade.gd). What is left of the catch-up (F's pick, "stay on the tail"): a rival
## more than x s behind the player is faster by up to CATCH, all of it at y s. (It was 1.6 times: 158 km/h in a car
## that does 108.)
const CATCH := 1.12
const CATCH_GAP := Vector2(2.0, 5.0)
## A rival that has just taken the finish is home this near the line (m); the player's car has the same.
const LINE_NEAR := 5.0
## A rival that is home drives on round the course at this top (m/s). One that stopped at the line
## held up everybody behind it 10 m short of the finish (5 of 7 home in the first runs).
const COOL_TOP := 16.0


## One car's race: the leg it drives, its times. `racer` is null for a car the session does not drive.
class Entrant:
	var name := ""
	var racer: Racer = null
	## The car as race_craft.gd sees it.
	var car: RaceCraft.Car = null
	## A rival's pull, brakes and grip as it was armed at its start, and the pace (race_grade.gd) they are set for now.
	var armed := Vector3.ZERO
	var pace := 0.0
	var leg := 0
	## A rival past its last arrival: when it is over the line (s of the race's clock).
	var due := INF
	## Metres of course left, and round the lap, at the last look.
	var left := INF
	var at := 0.0
	## The clock when `drive` last said where it is.
	var seen := 0.0
	var home := false
	var time := 0.0
	var place := 0
	## The clock at the end of each lap.
	var laps: Array[float] = []


var closed_course: ClosedCourse
var entrants: Array[Entrant] = []
## The race's clock (s), as last given to `advance`.
var clock := 0.0
## How the rivals fight for places.
var craft := RaceCraft.new()
## How fast the whole field drives.
var grade := RaceGrade.new()
## The clock at the last `rank`.
var _ranked := 0.0


## The race on `on`, with the owner's planner. The streets must be shut already
## (LaneGraph.close_streets): every distance and plan made here is the closed town's, so none comes
## from, or goes into, a cache of the open one.
func lay(on: ClosedCourse, traffic_node, race_planner: RacePlanner, race_cuts: RaceCuts, level := Ladder.NORMAL) -> void:
	closed_course = on
	setup(on.graph, traffic_node, race_planner, race_cuts, {})
	round_robin = true
	var nodes := PackedInt32Array()
	for leg in on.legs():
		nodes.append(on.leg_node(leg))
	course(nodes)
	entrants.clear()
	clock = 0.0
	_ranked = 0.0
	craft.lay(on)
	grade.lay(craft.points(), craft.metres(), craft.length, on.laps, level)


## A rival on Driver `d` (race_session.gd `add`): no shortcuts on a closed course. `opts` "craft": its character
## among other cars (race_craft.gd PLAIN).
func enter_racer(d, racer_name: String, profile: Dictionary, pace: Vector2, opts := {}) -> Entrant:
	var all := opts.duplicate()
	all["cuts"] = false
	var x := _enter(racer_name)
	x.racer = add(d, racer_name, profile, pace, all)
	x.car = craft.enter(d, opts.get("craft", {}), int(opts.get("dice", 0)))
	return x


## A car somebody else drives (the player): its owner calls `drive` each frame.
func enter(who: String) -> Entrant:
	var x := _enter(who)
	x.car = craft.enter_player()
	return x


func _enter(who: String) -> Entrant:
	var x := Entrant.new()
	x.name = who
	x.left = closed_course.length * closed_course.laps
	entrants.append(x)
	return x


## The distances and plans of a lap are those of the lap before: the same junctions, the same streets.
func distances(r: Racer, leg: int) -> PackedFloat32Array:
	var before := leg - closed_course.gate_nodes.size()
	if typeof(r.dists[leg]) == TYPE_NIL and before >= 0 and leg < legs.size() - 1 and typeof(r.dists[before]) != TYPE_NIL:
		r.dists[leg] = r.dists[before]
	return super(r, leg)


## Entrant `x`'s car is at `p` now, its nose turned `yaw` (every frame, before `advance`). Returns "gate", "lap" or "home" when
## it has just taken one, "" otherwise. Gates count in their order only.
func drive(x: Entrant, p: Vector3, yaw := NAN) -> String:
	var xz := Vector2(p.x, p.z)
	craft.see(x.car, xz, clock - x.seen, yaw)
	x.seen = clock
	if x.home:
		return ""
	x.at = closed_course.along(xz)
	var last := closed_course.legs() - 1
	if x.leg < last:
		if closed_course.in_gate(x.leg, xz):
			return _through(x)
	elif closed_course.in_gate(last, xz) and _over_line(x.at):
		_come_home(x)
		return "home"
	x.left = closed_course.left(x.leg, x.at)
	# The line between two laps: a time, not a gate.
	if x.leg % closed_course.gate_nodes.size() == 0 and x.leg > 0 and x.laps.size() < x.leg / closed_course.gate_nodes.size() \
			and x.at < closed_course.gate_at[0]:
		x.laps.append(clock)
		return "lap"
	return ""


func _through(x: Entrant) -> String:
	x.leg += 1
	x.left = closed_course.left(x.leg, x.at)
	return "gate"


## `at` metres round the lap is the finish: from LINE_NEAR m short of the line on.
func _over_line(at: float) -> bool:
	return at > closed_course.length - LINE_NEAR or at < closed_course.gate_at[0] * 0.5


func _come_home(x: Entrant) -> void:
	var before := 0
	for o in entrants:
		if o.home:
			before += 1
	x.home = true
	x.time = clock
	x.left = 0.0
	x.place = before + 1
	x.laps.append(clock)


func advance(now: float) -> void:
	craft.step(maxf(now - clock, 0.0))
	clock = now
	super.advance(now)
	for x in entrants:
		var r := x.racer
		if r == null or not r.started:
			continue
		if x.home:
			if r.d.arrived:
				roll_on(r)
			continue
		if x.due < INF:
			if clock >= x.due:
				_come_home(x)
			continue
		if r.home:
			# The traffic stops its cars at the mouth of the junction, short of the line the player has to cross:
			# the rival drives on and is home when it gets there.
			var short := closed_course.length - LINE_NEAR - closed_course.along_on(r.d.edge, r.d.s, Vector2(r.d.pos.x, r.d.pos.z))
			x.left = maxf(short, 0.0)
			x.due = clock + x.left / maxf(r.d.v, 8.0)
			roll_on(r)
			continue
		x.at = closed_course.along_on(r.d.edge, r.d.s, Vector2(r.d.pos.x, r.d.pos.z))
		if r.leg % closed_course.gate_nodes.size() == 0 and r.leg > 0 and x.laps.size() < r.leg / closed_course.gate_nodes.size() \
				and x.at < closed_course.gate_at[0]:
			x.laps.append(now)
		x.leg = r.leg
		x.left = closed_course.left(x.leg, x.at)


## A rival that is home goes on to the next gate, slower, and from there to the one after.
func roll_on(r: Racer) -> void:
	r.leg = 0 if r.leg == legs.size() - 1 else r.leg + 1
	r.d.race_top = COOL_TOP
	traffic.race_to(r.d, legs[r.leg], distances(r, r.leg))


func arrived(r: Racer) -> bool:
	if r.leg < legs.size() - 1:
		return bool(r.d.arrived)
	return bool(r.d.arrived) or (r.d.edge == closed_course.edges[-1] and r.d.s > graph.e_len[r.d.edge] - LINE_NEAR)


func metres_left(r: Racer) -> float:
	return closed_course.left(r.leg, closed_course.along_on(r.d.edge, r.d.s, Vector2(r.d.pos.x, r.d.pos.z)))


## Five times a second: the player's pace, then each rival's.
func rank(player_left: float) -> void:
	for x in entrants:
		if x.racer == null and not x.home:
			grade.tick(clock, clock - _ranked, player_left, x.car.v)
	_ranked = clock
	super(player_left)


func pace_racer(r: Racer, player_left: float) -> void:
	var x: Entrant = null
	for o in entrants:
		if o.racer == r:
			x = o
	if x == null:
		super(r, player_left)  # the test flag's driver of the player's car
		return
	var share := racers.find(r) / maxf(entrants.size() - 2.0, 1.0)
	var lead := 0.0
	var pace := 1.0
	if is_finite(player_left):
		lead = (grade.ref(_metres(r.left)) - grade.ref(_metres(player_left))) / grade.now
		pace = grade.of(share, lead, player_left, clock)
	_drive_at(x, pace)
	r.d.race_boost = lerpf(1.0, minf(CATCH, float(r.stats.get("catch", CATCH))), smoothstep(CATCH_GAP.x, CATCH_GAP.y, -lead))
	r.d.race_mistake = float(r.stats.get("mistake", 0.0))
	r.d.race_mistake *= craft.mistakes(x.car)


func _metres(left: float) -> float:
	return closed_course.length * closed_course.laps - left


## Rival `x` drives at `pace` of its own: the top by it, the brakes and the grip by its square. That is the same drive, slower; with
## the bends left at full speed (traffic.gd holds `race_corner` to 0.85) the straights alone looked like waiting.
func _drive_at(x: Entrant, pace: float) -> void:
	var d = x.racer.d
	if x.armed == Vector3.ZERO:
		x.armed = Vector3(d.race_accel, d.race_brake, d.race_lat)
	if absf(pace - x.pace) < RaceGrade.STEP:
		return
	x.pace = pace
	d.race_effort = minf(pace, 1.0 / maxf(d.race_share, 0.01))
	d.race_corner = 1.0
	d.race_accel = x.armed.x * pace
	d.race_brake = x.armed.y * pace * pace
	d.race_lat = minf(x.armed.z * pace * pace, Traffic.RACE_GRIP_MOST)


func end() -> void:
	craft.end()
	super()


## The entrants in their order now: the ones home by their place, the rest by the metres left. A tie
## goes to the one entered first.
func order() -> Array[Entrant]:
	var list := entrants.duplicate()
	list.sort_custom(func(a: Entrant, b: Entrant) -> bool:
		if a.home != b.home:
			return a.home
		if a.home:
			return a.place < b.place
		if not is_equal_approx(a.left, b.left):
			return a.left < b.left
		return entrants.find(a) < entrants.find(b))
	return list


func place_now(x: Entrant) -> int:
	return x.place if x.home else order().find(x) + 1


## The seconds between `x` and entrant `o` on the road at `speed` m/s (over 0: `o` is ahead).
func gap(x: Entrant, o: Entrant, speed: float) -> float:
	return (x.left - o.left) / maxf(speed, 8.0)


## The race stops for a rival that will not get home in time: its time is what its metres left take at
## its own average so far (the results after the player is home; never a win over somebody home).
func estimate(x: Entrant) -> float:
	var done := closed_course.length * closed_course.laps - x.left
	return x.time if x.home else clock + x.left / maxf(done / maxf(clock, 1.0), 8.0)
