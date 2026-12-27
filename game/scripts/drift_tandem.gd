extends RefCounted
## The final's tandem of Bokiem na Narodowym (docs/plans/2026-12-26-drift-rebuild.md, part 2): the player's car
## (drift_body.gd) and Hrabia, who drives a RECORDED lap of the same car (data/drift_hrabia.json, made by
## tools/record_drift_rival.gd). Pure, so check_drift_event.gd runs whole finals with no scene. He does not react with
## his wheel, only with his clock: `rate`, how fast his recording runs.
##   - Run 1, he leads: he hurries (LEAD_RATE) with a player on his bumper, so that he stays the one to chase, and waits
##     (WAIT) for one who falls behind.
##   - Run 2, you lead: he closes in (CHASE_RATE) and hangs on your bumper, but never drives into a slower car: his
##     recording slows until he is BEHIND m back. Stand still for PARK_S s and he steers round you and finishes alone.
##   - BLISKO: the chaser within CLOSE m (centre to centre), on the same stretch of road, earns BOOST (you) or HIS_BOOST (him) times more.
##   - KONTAKT: the cars are solid. A touch from behind him costs what a wall costs; the next one counts once the cars
##     were apart. His recording gives no way, the player's car gets the whole kick.
##   - PREZENT: your spin gives him GIFT points.
##   - His points are his lap's own, times `share_of`: all of them for a player who qualified with a lap like his, fewer
##     for one who only just got through, and fewer again after each final lost in a row.
## `said` (each frame): "close", "contact:N", "gap", "gift", "parked".

const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")

const DATA := "res://data/drift_hrabia.json"
## Where the leader and the chaser stand at the start (m along the line): the straight, which pays nothing.
const LEAD_AT := 20.0
const CHASE_AT := 10.0
const CLOSE := 10.0
const CLOSE_ROAD := 25.0
const BOOST := 1.5
const HIS_BOOST := 1.2
const GIFT := 150.0
## His share of his lap's points: YOURS of the player's best run over his lap, within SHARE; then EASE by the finals
## lost to him in a row (0, 1, 2 or more).
const YOURS := 0.8
const SHARE := Vector2(0.55, 1.0)
const EASE := [1.0, 0.8, 0.65]
## Run 1: LEAD_RATE with you LEAD.x m behind him or nearer, down to 1 at LEAD.y m.
const LEAD := Vector2(5.0, 12.0)
const LEAD_RATE := 1.22
## His recording runs at 1 up to WAIT.x m ahead of you, down to WAIT_RATE from WAIT.y m.
const WAIT := Vector2(14.0, 40.0)
const WAIT_RATE := 0.72
## Run 2: up to this rate from CHASE.x m behind you to CHASE.y m.
const CHASE := Vector2(9.0, 18.0)
const CHASE_RATE := 1.14
## Behind you he keeps this far back (m along the line), easing off over BEHIND_EASE m before it.
const BEHIND := 6.5
const BEHIND_EASE := 5.0
## A player this far off his way (m) is not in it.
const ASIDE := 6.0
## UCIEKASZ: this far ahead of him (m) after he was close.
const AWAY := 18.0
## Under PARK_V m/s for PARK_S s, PARK_FROM s into the run: parked. He goes round at DODGE m.
const PARK_V := 3.0
const PARK_S := 3.0
const PARK_FROM := 4.0
const DODGE := 3.4
## A touch counts from this hard (m/s), and again once the cars are APART m from centre to centre.
const TOUCH_V := 1.0
const APART := 5.5

static var _laps: Array[Lap] = []


## A recorded lap: per frame (1 / hz s) the place, the way it faces (unwrapped), the front wheels, its metre, its points.
class Lap:
	extends RefCounted
	var hz := 15.0
	var pos := PackedVector2Array()
	var yaw := PackedFloat32Array()
	var wheel := PackedFloat32Array()
	var s := PackedFloat32Array()
	var points := PackedFloat32Array()

	func seconds() -> float:
		return (pos.size() - 1) / hz

	func total() -> float:
		return points[points.size() - 1]

	func value(of: PackedFloat32Array, t: float) -> float:
		var at := clampf(t * hz, 0.0, of.size() - 1.001)
		var i := int(at)
		return lerpf(of[i], of[i + 1], at - i)

	## The place at `t`, smooth through the frames.
	func place(t: float) -> Vector2:
		var at := clampf(t * hz, 0.0, pos.size() - 1.001)
		var i := int(at)
		return pos[i].cubic_interpolate(pos[i + 1], pos[maxi(i - 1, 0)], pos[mini(i + 2, pos.size() - 1)], at - i)

	func facing(t: float) -> float:
		var at := clampf(t * hz, 0.0, yaw.size() - 1.001)
		var i := int(at)
		return cubic_interpolate(yaw[i], yaw[i + 1], yaw[maxi(i - 1, 0)], yaw[mini(i + 2, yaw.size() - 1)], at - i)


## His laps (read once).
static func laps() -> Array[Lap]:
	if not _laps.is_empty():
		return _laps
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not d is Dictionary:
		push_error("drift_tandem.gd: %s is not a JSON object" % DATA)
		return _laps
	for rows: Array in d["laps"]:
		var lap := Lap.new()
		lap.hz = float(d["hz"])
		for row: Array in rows:  # cm, cm, 0.1°, °, dm, points
			lap.pos.append(Vector2(float(row[0]), float(row[1])) * 0.01)
			lap.yaw.append(deg_to_rad(float(row[2]) * 0.1))
			lap.wheel.append(deg_to_rad(float(row[3])))
			lap.s.append(float(row[4]) * 0.1)
			lap.points.append(float(row[5]))
		_laps.append(lap)
	return _laps


static func share_of(best: float, lap_points: float, losses: int) -> float:
	return clampf(best * YOURS / maxf(lap_points, 1.0), SHARE.x, SHARE.y) * float(EASE[clampi(losses, 0, EASE.size() - 1)])


## 1: he leads, you chase; 2: you lead, he chases.
var run := 1
var lap: Lap
var share := 1.0
## His car as the screen, the sound and the touch read it.
var him := Body.new()
var him_s := 0.0
var his := 0.0
## How far he is ahead of you along the line (m, negative behind).
var ahead := 0.0
var apart := 0.0
var rate := 1.0
var t := 0.0
var clock := 0.0
var close := false
var close_s := 0.0
var contacts := 0
var gifts := 0
var parked := false
var done := false
## The scoring is over (`finish`): he still drives on, to his stop past the line.
var closed := false
var said: PackedStringArray = []
## What his car can touch once it rolls out by itself.
var ground: Body.Ground
var _armed := true
var _was_close := false
var _crawl := 0.0
var _spins := 0
var _dodge := 0.0


## A run of the final. `lap_no` picks one of his laps, `best` is the player's best run so far.
static func make(run_no: int, lap_no: int, best := 0.0, losses := 0) -> RefCounted:
	var d := new()
	d.run = run_no
	d.lap = laps()[posmod(lap_no, laps().size())]
	d.share = share_of(best, d.lap.total(), losses)
	d._pose(0.0, Vector2.ZERO, 1.0)
	return d


## Where the player starts (m along the line): his laps all start at CHASE_AT.
func your_start() -> float:
	return LEAD_AT if run == 2 else 0.0


## One frame, after the player's own step and points.
func step(dt: float, you: Body, pts: Points) -> void:
	said.clear()
	clock += dt
	ahead = him_s - pts.s
	apart = him.pos.distance_to(you.pos)
	_crawl = _crawl + dt if you.speed() < PARK_V and clock > PARK_FROM else 0.0
	if run == 2 and _crawl > PARK_S and not parked:
		parked = true
		said.append("parked")
	rate = _pace(you, pts)
	var was := t
	t = minf(t + dt * rate, lap.seconds())
	if done:  # over the line: he brakes
		him.steer = 0.0
		him.gas = 0.0
		him.brake = 1.0 if him.u > 0.5 else 0.0
		him.step(dt, ground)
	else:
		_pose((t - was) / dt if dt > 0.0 else 0.0, you.pos, dt)
	apart = him.pos.distance_to(you.pos)
	ahead = him_s - pts.s
	done = him_s >= _end()
	if closed:
		you.bump(him)
		return
	# The same stretch of road too: at the crossing he can be metres away and half a lap ahead.
	var near := apart < CLOSE and absf(ahead) < CLOSE_ROAD and not parked and not done and you.speed() > PARK_V
	close = near and (ahead > 0.0 if run == 1 else ahead < 0.0)
	pts.boost = BOOST if close and run == 1 else 1.0
	his += (lap.value(lap.points, t) - lap.value(lap.points, was)) * share * (HIS_BOOST if close and run == 2 else 1.0)
	if close:
		close_s += dt
		if not _was_close:
			_was_close = true
			said.append("close")
	elif _was_close and (absf(ahead) > AWAY or run == 1 and apart > AWAY):
		_was_close = false
		if run == 2 and ahead < 0.0:
			said.append("gap")
	if pts.spins > _spins:
		_spins = pts.spins
		gifts += 1
		his += GIFT * share
		said.append("gift")
	if apart > APART:
		_armed = true
	if parked and not done:
		return
	var hard := you.bump(him)
	if hard > TOUCH_V and _armed and not done:
		_armed = false
		contacts += 1
		if run == 1 and ahead > 0.0:
			var said_was := pts.said.size()
			pts.bump()
			said.append(pts.said[said_was])
			pts.said.remove_at(said_was)
		else:
			said.append("contact:0")


## The run is over for you: he gets what is left of his lap, as if with nobody near.
func finish() -> void:
	if closed:
		return
	closed = true
	his += (lap.total() - lap.value(lap.points, t)) * share


func _end() -> float:
	return lap.s[lap.s.size() - 1] - 0.1


func _pace(you: Body, pts: Points) -> float:
	if parked:
		return 1.0
	if ahead > 0.0:
		return lerpf(LEAD_RATE, 1.0, smoothstep(LEAD.x, LEAD.y, ahead)) * lerpf(1.0, WAIT_RATE, smoothstep(WAIT.x, WAIT.y, ahead)) if run == 1 else 1.0
	# Behind you: never into you, unless you are off his way.
	if pts.off > ASIDE and apart > BEHIND:
		return 1.0
	if -ahead > BEHIND + BEHIND_EASE:
		return lerpf(1.0, CHASE_RATE, smoothstep(CHASE.x, CHASE.y, -ahead)) if run == 2 else 1.0
	# At his own pace less what brings him down to yours by BEHIND m.
	var slow := clampf(you.speed() / maxf(lap_speed(), 3.0), 0.0, 1.0)
	return lerpf(slow, 1.0, clampf((-ahead - BEHIND) / BEHIND_EASE, 0.0, 1.0)) if -ahead > BEHIND else slow * clampf((-ahead - 4.5) / 2.0, 0.0, 1.0)


func lap_speed() -> float:
	return lap.place(t).distance_to(lap.place(t + 0.1)) * 10.0


## His car at `t`, its speeds from the recording times `pace`; parked, he goes round the player standing at `you`.
func _pose(pace: float, you: Vector2, dt: float) -> void:
	var h := 0.5 / lap.hz
	var a := maxf(t - h, 0.0)
	var b := minf(t + h, lap.seconds())
	var span := maxf(b - a, 1e-3)
	var at := lap.place(t)
	var way := (lap.place(b) - lap.place(a)) / span
	him.yaw = lap.facing(t)
	if parked:
		var side := way.orthogonal().normalized() if way.length() > 0.5 else him.aside()
		if side.dot(at - you) < 0.0:
			side = -side
		var want := maxf(0.0, DODGE - absf(side.dot(at - you))) * (1.0 - smoothstep(6.0, 12.0, at.distance_to(you)))
		_dodge = move_toward(_dodge, want, 5.0 * dt)
		at += side * _dodge
	him.pos = at
	him.u = way.dot(him.ahead()) * pace
	him.v = way.dot(him.aside()) * pace
	him.r = (lap.facing(b) - lap.facing(a)) / span * pace
	him.wheel = lap.value(lap.wheel, t)
	him.spin = him.u + (3.0 if absf(him.angle()) > 0.2 else 0.0)
	him.throttle = 0.8 if him.speed() > 2.0 else 0.0
	him_s = lap.value(lap.s, t)
