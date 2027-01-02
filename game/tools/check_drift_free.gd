extends SceneTree
## The free drift game at the National Stadium (docs/plans/2026-12-26-drift-rebuild.md): the car the player steers.
## No map. With `-- --tracks=all` (or ids) only what depends on the track runs, on each: W1, W2, P1 to P4, G. Checks that:
## - F (the feel): seven manoeuvres measured on F's reference stay in ranges: how soon the tail goes, how deep it
##   hangs, that it straightens by itself, that a held thumb ends sideways, that a swing keeps the speed, what a
##   lift, a coasting turn and the handbrake do (F1-F7); F8 the same inputs give the same run;
## - W (what it can touch): W1 random driving for SOAK_S s, SEEDS times, never leaves the walls, never gives a
##   number that is not one; W2 the wall has no hole, and what is solid is what is drawn; W3 a car with its nose in
##   the wall backs off it with the brake; W4 the grass slows; W5 a wall bounces the car, it does not stop it dead;
## - P (the points): P1 the test driver laps in time and in points with a person's delay, without a spin; P2 circles
##   on one spot, P3 a thumb held still with the gas, and P4 the gas alone pay next to nothing; P5 the crossing
##   never moves the place to the other road; P6 a spin loses the pile, a wall costs half; P7 the
##   grass pays nothing; P8 the wall and the spin of one crash are one message with the whole loss; P9 a tap on the
##   handbrake is no hairpin;
## - G (the tracks' stars, drift_stars.gd): G1 the test driver reaches every goal of every track, and a slower, shakier one
##   the first in most runs; G2 driving blind earns
##   none, G3 the figure eight's two swings fit in one slide, G4 Agrafka needs the handbrake, G5 a star is paid once,
##   all of them once more, and nothing without the finish;
## - S (the screen): S1 the fingers' roles in both layouts, S2 the thumb's throw and its following middle, S3 the gas thumb
##   slid onto RĘCZNY holds both;
## - V (the visit, on stand-ins): V1 a test drive from the DEV page is the practice, V2 on the way out the camera, the sun's
##   shadows and the sound's car are as they were, V3 its best is kept, and never opens the quest's gate, V4 the
##   quest's own visit drives the same car, V5 the chooser: every track is laid, with its own ground and boards, and a
##   driver can start on it, V6 a car that lost the track, or stands at a wall while the gas is tapped, is put back on it.
## Prints `check_drift_free: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_drift_free.gd

const Fakes := preload("res://tools/fakes.gd")
const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")
const Pilot := preload("res://scripts/drift_pilot.gd")
const Yard := preload("res://scripts/drift_yard.gd")
const Pad := preload("res://scripts/drift_pad.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const DriftStars := preload("res://scripts/drift_stars.gd")
const DriftVenue := preload("res://scripts/drift_venue.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Drive := preload("res://scripts/drift_drive.gd")
const DriftEvent := preload("res://scripts/drift_event.gd")

const DT := 1.0 / 60.0
const SEEDS := 4
## A stage's corner between the car's two circles reaches this near its middle, no further (m).
const DEEP_MAX := 0.35
const SOAK_S := 20.0
const LAP_S := 40.0
const TRIES := 3
const LAP_POINTS := 1800.0
const BLIND_MAX := 0.25
## The test drivers that go for the stars: [the angle, how late (s), how shaky], STAR_RUNS runs each.
const STAR_DRIVERS := [[42.0, 0.1, 0.15], [45.0, 0.12, 0.15], [40.0, 0.2, 0.2]]
const STAR_RUNS := 3
## A person on a bad day, for the first star, as check_drift_event's LATE.
const SLOW_DRIVER := [38.0, 0.28, 0.25]
const SLOW_RUNS := 5

var bad := 0
var line: RefCounted
var ground: Body.Ground
var lap := 0.0


## The stand-in with sfx.gd's `car` (whose engine and tyres it plays).
class Sound extends Fakes.Sfx:
	var car: Node3D


## Counts the jumps a run asks of the city's clock at noon.
class Clock extends Node:
	var jumps := 0

	func local_clock() -> Dictionary:
		jumps += 1
		return {"hour": 12.0}


class Tod extends Node:
	var daylight := 0.0
	var sun: DirectionalLight3D


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_drift_free")
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(844, 390)  # a phone's points; headless starts at 64 x 64
	line = DriftLine.load_track("osemka")
	ground = Yard.ground(line)
	var t0 := Time.get_ticks_msec()
	var part := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tracks="):
			part = a.trim_prefix("--tracks=")
	if part != "":
		for id: String in DriftLine.ids() if part == "all" else PackedStringArray(part.split(",")):
			_take_track(id)
			_soak()
			_laps()
			_stars()
		_end(t0)
		return
	_feel()
	_take_track("osemka")
	_walls()
	_points()
	_pay()
	await _screen()
	await _visit()
	_end(t0)


func _end(t0: int) -> void:
	print("  %.0f s" % ((Time.get_ticks_msec() - t0) * 0.001))
	print("check_drift_free: OK" if bad == 0 else "check_drift_free: %d problem(s)" % bad)
	quit(0 if bad == 0 else 1)


func _take_track(id: String) -> void:
	line = DriftLine.load_track(id)
	ground = Yard.ground(line)
	lap = 0.0


func _ok(good: bool, what: String) -> void:
	if not good:
		bad += 1
		print("  BAD %s: %s" % [line.key, what])


# --- F ---------------------------------------------------------------------------------------------

## Drives [from, to, key] holds on the endless pad: per frame [t, km/h, angle (+ = nose to the thumb's left), yaw rate].
func _drive(holds: Array, seconds: float) -> Array:
	var b := Body.new()
	var out: Array = []
	for i in int(seconds * 60.0):
		var t := i * DT
		b.steer = 0.0
		b.gas = 0.0
		b.hand = false
		for h: Array in holds:
			if t < float(h[0]) - 1e-6 or t >= float(h[1]) - 1e-6:
				continue
			match h[2]:
				"gas": b.gas = 1.0
				"left": b.steer = 1.0
				"right": b.steer = -1.0
				"hand": b.hand = true
		b.step(DT)
		out.append([t + DT, b.speed() * 3.6, rad_to_deg(b.angle()), b.r])
	return out


func _at(run: Array, t: float) -> Array:
	return run[clampi(roundi(t * 60.0) - 1, 0, run.size() - 1)]


func _most(run: Array, from: float, to: float) -> float:
	var m := 0.0
	for f: Array in run:
		if f[0] >= from and f[0] <= to:
			m = maxf(m, absf(f[2]))
	return m


func _in(v: float, lo: float, hi: float, what: String) -> void:
	_ok(v >= lo and v <= hi, "%s: %.1f, wanted %.0f to %.0f" % [what, v, lo, hi])


func _feel() -> void:
	var straight := _drive([[0, 9, "gas"]], 8.0)
	_in(_at(straight, 2.4)[1], 55, 68, "F1 km/h after 2.4 s of gas")
	_in(_at(straight, 7.2)[1], 95, 150, "F1 km/h after 7.2 s of gas")
	var flick := _drive([[0, 9, "gas"], [2.6, 3.1, "left"]], 6.0)
	_in(_at(flick, 2.9)[2], 0, 8, "F2 the angle 0.3 s after the thumb")
	_in(_most(flick, 3.0, 4.2), 15, 30, "F2 the slide of a half-second turn")
	_in(absf(_at(flick, 5.2)[2]), 0, 8, "F2 straight by itself after 2.6 s")
	_in(_at(flick, 5.2)[1], 72, 95, "F2 km/h out of it")
	var held := _drive([[0, 9, "gas"], [2.6, 9, "left"]], 6.0)
	_in(_at(held, 3.6)[2], 15, 38, "F3 a held turn after 1.0 s")
	_in(_at(held, 4.4)[2], 48, 75, "F3 a held turn after 1.8 s")
	_ok(_most(held, 4.4, 6.0) > 75.0, "F3 a thumb held still never goes round")
	var swing := _drive([[0, 9, "gas"], [2.6, 3.2, "left"], [4.0, 4.8, "right"]], 6.5)
	_ok(_most(swing, 3.0, 4.0) > 17.0 and _at(swing, 5.2)[2] < -17.0, "F4 left then right swings to the other side (%.0f)" % _at(swing, 5.2)[2])
	_in(_at(swing, 5.2)[1], 62, 90, "F4 km/h through the swing")
	var lift := _drive([[0, 3.8, "gas"], [2.6, 3.2, "left"]], 6.0)
	_in(absf(_at(lift, 5.0)[2]), 0, 7, "F5 straight 1.2 s after the lift")
	var coast := _drive([[0, 2.6, "gas"], [2.6, 8, "left"]], 6.0)
	_in(_most(coast, 2.6, 4.6), 5, 22, "F6 a lazy slide without gas")
	_in(_at(coast, 5.6)[1], 0, 15, "F6 it has all but stopped 3 s later, km/h")
	# The thumb holds left all the way; the handbrake is pulled for 0.4 s.
	var hand := _drive([[0, 9, "gas"], [2.6, 3.0, "hand"], [2.6, 9, "left"]], 5.0)
	_in(_at(hand, 3.0)[2], 26, 40, "F7 the angle when the handbrake is let go")
	_in(_most(hand, 3.0, 4.4), 50, 78, "F7 the slide it starts")
	var tug := _drive([[0, 9, "gas"], [2.6, 3.0, "hand"], [2.6, 3.4, "left"]], 6.0)
	_in(_most(tug, 3.0, 6.0), 45, 70, "F7 a tug and a short turn does not spin")
	_in(_at(tug, 3.8)[1], 40, 60, "F7 km/h kept through it")
	_ok(str(_drive([[0, 9, "gas"], [2.6, 3.1, "left"]], 6.0)[300]) == str(flick[300]), "F8 the same inputs, another run")


# --- W ---------------------------------------------------------------------------------------------

func _soak() -> void:
	var rng := RandomNumberGenerator.new()
	for sd in SEEDS:
		rng.seed = sd
		var b := Body.new()
		b.place(line.at(0.0), line.yaw_at(0.0))
		var next := 0
		var fine := true
		for i in int(SOAK_S * 60.0):
			if i >= next:
				next = i + rng.randi_range(6, 70)
				b.steer = rng.randf_range(-1.3, 1.3)
				b.gas = float(rng.randf() < 0.75)
				b.brake = float(rng.randf() < 0.12)
				b.hand = rng.randf() < 0.1
			b.step(DT, ground)
			var deep := ground.contact(b.pos, 0.5)
			if not (b.pos.is_finite() and is_finite(b.u + b.v + b.r + b.yaw + b.spin)) or b.speed() > 45.0 or absf(b.r) > 14.0 or deep.z > DEEP_MAX:
				fine = false
				print("  seed %d, %.1f s: at %s, %.1f m/s, turning %.1f, %.2f m deep" % [sd, i * DT, b.pos, b.speed(), b.r, deep.z])
				break
		_ok(fine, "W1 random driving, seed %d" % sd)
	var path := DriftVenue.wall_path(line)
	_ok(path[0].distance_to(path[path.size() - 1]) < 0.1, "W2 the drawn wall is closed")
	for i in 72:
		var a := TAU * i / 72.0
		var out := Vector2(cos(a), sin(a)) * 90.0
		_ok(ground.contact(out, 1.0).z > 0.0, "W2 outside the wall towards %d° is solid" % (i * 5))


func _walls() -> void:
	var wall_z := 0.0
	while ground.contact(Vector2(0.0, wall_z), 1.0).z <= 0.0 and wall_z < 60.0:
		wall_z += 0.25
	var stuck := Body.new()
	stuck.place(Vector2(0.0, wall_z - 1.2), PI)
	stuck.gas = 1.0
	for i in 60:
		stuck.step(DT, ground)
	_ok(stuck.speed() < 1.5, "W3 the wall holds a car that pushes on it (%.1f m/s)" % stuck.speed())
	var from := stuck.pos
	stuck.gas = 0.0
	stuck.brake = 1.0
	for i in 120:
		stuck.step(DT, ground)
	var back := Points.new()
	back.pile = 100.0
	back.tick(stuck, line, DT)
	_ok(stuck.backing and stuck.angle() == 0.0 and back.spins == 0, "W3 backing off is no spin")
	_ok(stuck.pos.distance_to(from) > 3.0 and stuck.u < -1.0, "W3 the brake backs off the wall (%.1f m)" % stuck.pos.distance_to(from))
	var road := Body.new()
	road.place(Vector2.ZERO, 0.0, 15.0)
	var lawn := Body.new()
	var field := Body.Ground.new()
	field.grass.append([Vector2.ZERO, Vector2(200, 200)])
	lawn.place(Vector2.ZERO, 0.0, 15.0)
	for i in 60:
		road.step(DT)
		lawn.step(DT, field)
	_ok(lawn.speed() < road.speed() - 1.5, "W4 the grass slows (%.1f to %.1f m/s)" % [road.speed(), lawn.speed()])
	var slap := Body.new()
	slap.place(Vector2(0.0, wall_z - 6.0), -PI * 0.5 - 0.2, 17.0)
	slap.gas = 1.0
	var hard := 0.0
	for i in 90:
		slap.step(DT, ground)
		hard = maxf(hard, slap.hit)
	_ok(hard > 1.0 and slap.speed() > 7.0, "W5 a glancing wall: %.1f m/s into it, %.1f after" % [hard, slap.speed()])


# --- P ---------------------------------------------------------------------------------------------

## A run with `how` (Callable(body, points, t)) at the controls: [points, seconds, body].
func _go(how: Callable, seconds: float) -> Array:
	var b := Body.new()
	var p := Points.new()
	b.place(line.at(0.0), line.yaw_at(0.0))
	var t := 0.0
	while t < seconds and not p.finished:
		how.call(b, p, t)
		b.step(DT, ground)
		var was := p.far
		p.tick(b, line, DT)
		if p.far - was > 15.0:
			_ok(false, "P5 the run jumped from %.0f to %.0f m" % [was, p.far])
		t += DT
	p.bank()
	return [p, t, b]


func _laps() -> void:
	for late: float in [0.08, 0.2]:
		var p: Points
		var secs := 0.0
		for sd in TRIES:  # the best of a few tries, as a person has
			var d := Pilot.new()
			d.late = late
			d.want = 42.0
			d.shake = 0.1
			d.rng.seed = sd
			d.yanks = line.by_hand()
			var r := _go(func(b: Body, q: Points, _t: float) -> void: d.drive(b, line, ground, q.s, DT), LAP_S)
			if p == null or (r[0] as Points).finished and (not p.finished or (r[0] as Points).total > p.total):
				p = r[0]
				secs = r[1]
		print("  %s: a lap %.2f s late: %.1f s, %d points, %d spins, %d walls, %.0f m sideways of %.0f" % [line.key, late, secs, p.total, p.spins, p.hits, p.slid, line.length])
		_ok(p.finished and p.spins == 0, "P1 a lap %.2f s late: finished %s, %d spins" % [late, p.finished, p.spins])
		_ok(p.total > LAP_POINTS, "P1 a lap %.2f s late pays %d" % [late, p.total])
		_ok(p.slid > line.length * 0.45, "P1 a lap %.2f s late is %.0f m sideways" % [late, p.slid])
		lap = p.total if lap == 0.0 else minf(lap, p.total)
	var most := lap * BLIND_MAX
	# Circles in the middle of a loop's straight: throw it in and keep it at about 45 degrees.
	var round_: Points = _go(func(b: Body, _p: Points, t: float) -> void:
		b.gas = 1.0
		b.steer = clampf((45.0 - rad_to_deg(b.angle())) / 20.0, -1.0, 1.0) if t > 1.6 else 0.0, 45.0)[0]
	_ok(round_.total < most, "P2 circles on one spot pay %d (a lap %d)" % [round_.total, lap])
	for side: float in [-1.0, -0.6, -0.3, 0.3, 0.6, 1.0]:
		var still: Points = _go(func(b: Body, _p: Points, _t: float) -> void:
			b.gas = 1.0
			b.steer = side, 45.0)[0]
		_ok(still.total < most and not still.finished, "P3 a thumb held at %.1f pays %d" % [side, still.total])
		_ok(DriftStars.earned(line.goals, still) == 0, "G2 a thumb held at %.1f earns a star" % side)
	var gas: Points = _go(func(b: Body, _p: Points, _t: float) -> void: b.gas = 1.0, 30.0)[0]
	var lean := Body.new()
	lean.place(line.at(0.0), line.yaw_at(0.0))
	lean.gas = 1.0
	var way := 0.0
	for i in 1800:
		lean.step(DT, ground)
		way += lean.speed() * DT
	print("  gas alone: %.0f km/h along the walls" % (way / 30.0 * 3.6))
	_ok(way / 30.0 * 3.6 < 75.0, "P4 the gas alone rides the walls at %.0f km/h" % (way / 30.0 * 3.6))
	_ok(gas.total < most and not gas.finished, "P4 the gas alone pays %d" % gas.total)


## The test driver for a star: `hand` he may pull the handbrake.
func _star_run(kind: Array, sd: int, hand: bool) -> Points:
	var d := Pilot.new()
	d.want = kind[0]
	d.late = kind[1]
	d.shake = kind[2]
	d.rng.seed = sd
	d.yanks = hand
	return _go(func(b: Body, p: Points, _t: float) -> void: d.drive(b, line, ground, p.s, DT), LAP_S)[0]


func _stars() -> void:
	var hand: bool = line.by_hand()
	var got := 0
	var most := [0, 0, 0]
	var linked := false
	var pays: Array[float] = []
	for kind: Array in STAR_DRIVERS:
		for sd in STAR_RUNS:
			var p := _star_run(kind, sd, hand)
			got |= DriftStars.earned(line.goals, p)
			linked = linked or p.swings >= 2 and p.longest > line.length * 0.6
			pays.append(p.total if p.finished else 0.0)
			for i in line.goals.size():
				most[i] = maxi(most[i], DriftStars.has(line.goals[i], p))
	pays.sort()
	print("  %s: the stars' drivers got %s, at most %s of %s, median %d points" % [line.key, DriftStars.line_of(got), most, line.goals, pays[pays.size() / 2]])
	_ok(DriftStars.count(got) == DriftStars.EACH, "G1 the test driver gets %s: at most %s of %s" % [DriftStars.line_of(got), most, line.goals])
	var first := 0
	for sd in SLOW_RUNS:
		first += DriftStars.earned(line.goals, _star_run(SLOW_DRIVER, sd, hand)) & 1
	print("  %s: the slow driver got the first star %d times of %d" % [line.key, first, SLOW_RUNS])
	_ok(first * 2 > SLOW_RUNS, "G1 the first star is too hard: a slow driver got it %d times of %d" % [first, SLOW_RUNS])
	if line.key == "osemka":
		_ok(linked, "G3 no run links two swings in one slide")
	if hand:
		var bare: Array[float] = []
		for sd in STAR_RUNS:
			for kind: Array in STAR_DRIVERS.slice(0, 2):
				var p := _star_run(kind, sd, false)
				bare.append(p.total if p.finished else 0.0)
		bare.sort()
		print("  %s without the handbrake: %s" % [line.key, bare])
		_ok(bare[bare.size() / 2] < pays[pays.size() / 2] * 0.7, "G4 the handbrake is not needed (%.0f without, %.0f with)" % [bare[bare.size() / 2], pays[pays.size() / 2]])


func _pay() -> void:
	var p := Points.new()
	p.total = 99999.0
	_ok(DriftStars.earned([["points", 10]], p) == 0, "G5 a run without the finish earns a star")
	p.finished = true
	_ok(DriftStars.earned([["points", 10], ["swings", 1]], p) == 1, "G5 the points' star alone")
	var keep := {}
	_ok(DriftStars.take(keep, "osemka", 5) == [5, 2 * DriftStars.STAR_ZL, 0] and DriftStars.take(keep, "osemka", 5) == [0, 0, 0], "G5 two stars are paid once: %s" % keep)
	_ok(DriftStars.take(keep, "osemka", 7) == [2, DriftStars.STAR_ZL, 0], "G5 the third alone pays once")
	var last: Array = []
	for id in DriftLine.ids():
		if id != "osemka":
			last = DriftStars.take(keep, id, 7)
	_ok(last == [7, 3 * DriftStars.STAR_ZL + DriftStars.ALL_ZL, DriftStars.ALL_RESPECT], "G5 all of them pay once more: %s" % [last])
	_ok(DriftStars.take(keep, "wisla", 7) == [0, 0, 0] and DriftStars.kept_in_all(keep) == 12, "G5 nothing is paid twice")


func _points() -> void:
	var b := Body.new()
	b.place(line.at(60.0), line.yaw_at(60.0), 15.0)
	var p := Points.new()
	p.s = 60.0
	p.far = 60.0
	p.pile = 400.0
	p.mult = 3.0
	b.hit = 4.0
	p.tick(b, line, DT)
	_ok(absf(p.pile - 200.0) < 1.0 and p.mult < 3.0 and "hit:200" in p.said, "P6 a wall costs half: %s" % [p.said])
	b.hit = 0.0
	b.u = -8.0
	b.v = 5.0
	p.tick(b, line, DT)
	_ok(p.pile == 0.0 and p.total == 0.0 and p.spins == 1, "P6 a spin loses the pile: %.0f, %s" % [p.pile, p.said])
	_ok("lost:-400" in p.said, "P8 the wall's half and the spin's in one: %s" % [p.said])
	var pin: RefCounted = DriftLine.load_track("agrafka")
	var bend: Dictionary = pin.segments[pin.bends[0]]
	for real: bool in [false, true]:  # the same slide: a tap in it, or a pull that brought it round
		p = Points.new()
		p.start_at(float(bend["s0"]) - 3.0)
		b = Body.new()
		for i in 40:
			var at := float(bend["s0"]) - 3.0 + i * 0.5
			var lean := 40.0 if not real or i > 4 else 5.0
			b.place(pin.at(at), pin.yaw_at(at) + deg_to_rad(lean) * int(bend["sign"]), 12.0 * cos(deg_to_rad(lean)))
			b.v = -12.0 * sin(deg_to_rad(lean)) * int(bend["sign"])
			b.hand = i in [2, 3] or real and i < 12
			p.tick(b, pin, DT)
		_ok(absf(absf(rad_to_deg(b.angle())) - 40.0) < 1.0 and p.yanked.size() == int(real), "P9 a pull that %s: %d hairpins, at %.0f deg" % ["turned the car" if real else "changed nothing", p.yanked.size(), rad_to_deg(b.angle())])
	var lawn := Body.Ground.new()
	lawn.grass.append([Vector2.ZERO, Vector2(200, 200)])
	var paid: Array[float] = []
	for on: Body.Ground in [null, lawn]:  # the same slide along the line, on the road and on grass
		b = Body.new()
		b.place(line.at(20.0), line.yaw_at(20.0) + 0.7, 12.0)
		b.v = 10.0
		p = Points.new()
		p.start_at(20.0)
		for i in 20:
			b.step(DT, on)
			p.tick(b, line, DT)
		paid.append(p.pile)
	_ok(paid[0] > 0.0, "P7 the same slide on the road pays %.1f" % paid[0])
	_ok(b.grassy and p.pile == 0.0 and p.slid == 0.0, "P7 a slide on the grass (%s) pays %.1f" % [b.grassy, p.pile])
	b = Body.new()
	b.place(line.at(60.0), line.yaw_at(60.0), -4.0)
	p = Points.new()
	for i in 60:
		b.brake = 1.0
		b.step(DT, ground)
		p.tick(b, line, DT)
	_ok(b.u < -1.0 and p.spins == 0, "P6 reversing is no spin (%.1f m/s, %d spins)" % [b.u, p.spins])


## V6: a car at a wall whose driver taps the gas, never holding it for STUCK s, is put back too.
func _tapped(ev: DriftEvent) -> void:
	var drive: Drive = ev.drive
	drive.points.away = 0.0
	drive.clock = 5.0
	var from: Vector2 = ev.line.at(40.0) + Vector2(3.0, 0.0)
	drive.body.place(from, 0.0)
	for tap in 5:
		drive.body.gas = 1.0
		for i in roundi(Drive.STUCK * 0.5 / DT):
			drive._put_back(DT)
		drive.body.gas = 0.0
		for i in 24:
			drive._put_back(DT)
	_ok(drive.body.pos.distance_to(ev.line.at(40.0)) < 0.1, "V6 a car whose driver taps the gas at a wall is put back")
	from = drive.body.pos + Vector2(3.0, 0.0)
	drive.body.place(from, 0.0)
	drive._stuck = 0.0
	for i in roundi(Drive.STUCK * 3.0 / DT):
		drive._put_back(DT)
	_ok(drive.body.pos == from, "V6 a car parked with no pedal down stays where it is")


# --- S ---------------------------------------------------------------------------------------------

func _touch(pad: Pad, i: int, at: Vector2, down: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.index = i
	t.position = at
	t.pressed = down
	pad._input(t)


func _screen() -> void:
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var pad := Pad.new()
	layer.add_child(pad)
	pad.build(1.0)
	pad.set_anchors_preset(Control.PRESET_TOP_LEFT)
	pad.size = Vector2(844, 390)
	pad.set_process(false)
	for left: bool in [false, true]:
		pad.left_handed = left
		var hand_side := Vector2(120, 300) if not left else Vector2(724, 300)
		_ok(pad.role(hand_side) == "steer", "S1 the steering side (left-handed %s): %s" % [left, pad.role(hand_side)])
		_ok(pad.role(pad.gas_at()) == "gas" and pad.role(pad.hand_at()) == "hand" and pad.role(pad.brake_at()) == "brake", "S1 the pedals (left-handed %s)" % left)
		var gaps := [pad.gas_at().distance_to(pad.hand_at()) - Pad.GAS_R - Pad.HAND_R, pad.gas_at().distance_to(pad.brake_at()) - Pad.GAS_R - Pad.BRAKE_R]
		_ok(float(gaps.min()) > 8.0, "S1 the pedals keep apart: %s" % [gaps])
	pad.left_handed = false
	pad.arrows = true
	_ok(pad.role(pad.arrow_at(-1)) == "left" and pad.role(pad.arrow_at(1)) == "right", "S1 the arrows")
	pad.arrows = false
	_touch(pad, 0, Vector2(200, 300), true)
	_touch(pad, 1, pad.gas_at(), true)
	_ok(pad.steer() == 0.0 and pad.gas() == 1.0, "S2 a finger down is the middle")
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = Vector2(200 - Pad.THROW * 0.5, 300)
	pad._input(d)
	_ok(pad.steer() > 0.25 and pad.steer() < 0.7, "S2 half the way left: %.2f" % pad.steer())
	var steer := pad.steer()
	_touch(pad, 2, Vector2(190, 300), true)
	var other := InputEventScreenDrag.new()
	other.index = 2
	other.position = Vector2(270, 300)
	pad._input(other)
	_touch(pad, 2, other.position, false)
	_ok(is_equal_approx(pad.steer(), steer), "IN-09 a second steering finger must leave the first in control")
	d.position = Vector2(20, 300)
	pad._input(d)
	_ok(pad.steer() > 0.99, "S2 past the throw is full: %.2f" % pad.steer())
	d.position = Vector2(20 + Pad.THROW * 1.5, 300)
	pad._input(d)
	_ok(pad.steer() < -0.2, "S2 the middle followed, so back is quick: %.2f" % pad.steer())
	_touch(pad, 0, Vector2(20, 300), false)
	_ok(pad.steer() == 0.0 and pad.gas() == 1.0, "S2 the thumb up lets the wheel go, the gas stays")
	d.index = 1
	d.position = pad.hand_at()
	pad._input(d)
	_ok(pad.gas() == 1.0 and pad.hand(), "S3 the gas thumb slid onto the handbrake: gas %.0f, handbrake %s" % [pad.gas(), pad.hand()])
	d.position = pad.gas_at()
	pad._input(d)
	_ok(pad.gas() == 1.0 and not pad.hand(), "S3 back on the gas alone")
	layer.queue_free()
	await process_frame


# --- V ---------------------------------------------------------------------------------------------

func _visit() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var wallet := Fakes.Wallet.new()
	root.add_child(wallet)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 1.0
	cam.far = 777.0
	cam.size = 33.0
	world.add_child(cam)
	var tod := Tod.new()
	tod.sun = DirectionalLight3D.new()
	tod.sun.directional_shadow_max_distance = 900.0
	tod.add_child(tod.sun)
	root.add_child(tod)
	var sfx := Sound.new()
	world.add_child(sfx)
	var car := Fakes.Car.new()
	world.add_child(car)
	sfx.car = car
	var ev := DriftEvent.new()
	ev.hud = hud
	ev.wallet = wallet
	var dlg := Dialogue.new()
	root.add_child(dlg)
	ev.dialogue_node = dlg
	ev.tag = "drift"
	ev.cam = cam
	ev.sfx = sfx
	ev._tod = tod
	ev._player_car = car
	ev.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false, 0.0]
	ev.clock = func() -> float: return 22.0
	ev.story_closed = func(_id: String) -> bool: return false
	world.add_child(ev)
	ev.setup(world)
	var clock := Clock.new()
	root.add_child(clock)
	ev.clock_node = clock
	ev._ask_in()
	_ok(clock.jumps == 0 and ev.run_hours == DriftEvent.HOURS, "V1 a test drive leaves the city's clock alone")
	ev.clock_node = null
	_ok(ev.inside() and ev.practice and ev.drive != null and ev.drive.visible, "V1 the DEV page's way in is the practice")
	if ev.drive == null:
		return
	_ok(ev._ui == ev.drive.pad and ev.drive.pad.visible, "V1 its screen")
	_ok(ev.drive.over and ev._ui.card_ids() == PackedStringArray(["start"]), "V5 the practice opens on the tracks: %s" % ev._ui.card_ids())
	_ok(ev._ui.sheet.chosen == DriftLine.ids()[0], "V5 a new player is offered the first track without a star, not %s" % ev._ui.sheet.chosen)
	for id in DriftLine.ids():
		ev._ui.sheet.choose(id)
		ev._ui.press_card("start")
		_ok(ev.line.key == id and ev.drive.line == ev.line and not ev.drive.over and not ev._ui.result_up(), "V5 START lays %s" % id)
		_ok(ev.drive.body.pos.distance_to(ev.line.at(0.0)) < 0.1 and ev.drive.ground.contact(ev.drive.body.pos, 1.0).z <= 0.0, "V5 the car stands clear at %s's start" % id)
		_ok(ev._flames.multimesh.instance_count == ev._flame_spots.size() * 2 and ev.drive.props.get_child_count() == 2, "V5 %s's jets and boards" % id)
		ev._fire_flames()
		ev._card_button("tracks")
	ev._ui.sheet.choose("osemka")
	ev._ui.press_card("start")
	ev.drive.points.start_at(40.0)
	ev.drive.body.place(ev.line.at(40.0) + Vector2(0.0, 30.0), 0.0)
	ev.drive.points.away = Drive.LOST + 0.1
	ev.drive._put_back(DT)
	_ok(ev.drive.body.pos.distance_to(ev.line.at(40.0)) < 0.1, "V6 a lost car is put back where it left the track")
	_tapped(ev)
	ev._retry()
	for i in 5:
		await process_frame
		ev.view(cam, 0.0, DT)
	_ok(cam.projection == Camera3D.PROJECTION_PERSPECTIVE and sfx.car == ev.drive.car, "V1 the view from behind and the free car's sound")
	# Two thumbs, as on the phone: one holds the gas, the other turns; then the turning one lets go first.
	var pad: Pad = ev.drive.pad
	var thumb := Vector2(pad.size.x * 0.25, pad.size.y * 0.8)
	_touch(pad, 1, pad.gas_at(), true)
	for i in 130:
		await physics_frame
	_touch(pad, 0, thumb, true)
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = thumb - Vector2(Pad.THROW * pad.pt * 0.8, 0.0)
	pad._input(d)
	_ok(pad.gas() == 1.0 and pad.steer() > 0.4, "V1 both thumbs count: gas %.1f, steer %.2f (screen %s)" % [pad.gas(), pad.steer(), pad.size])
	var deep := 0.0
	for i in 60:
		await physics_frame
		deep = maxf(deep, rad_to_deg(ev.drive.body.angle()))
	_touch(pad, 0, d.position, false)
	for i in 120:
		await physics_frame
	var after := absf(rad_to_deg(ev.drive.body.angle()))
	print("  two thumbs: a slide of %.0f deg, %.0f after letting go, %d points" % [deep, after, ev.drive.points.total + ev.drive.points.pile])
	_ok(deep > 20.0 and after < 12.0 and ev.drive.points.total + ev.drive.points.pile > 0.0, "V1 two thumbs throw it sideways and let it straighten")
	_touch(pad, 1, pad.gas_at(), false)
	ev.drive.points.finished = true
	ev.drive.points.pile = 0.0
	ev.drive.points.total = 1234.0
	ev.drive.finish()
	_ok(int(wallet.keep.get(DriftStars.run_key("osemka"), 0)) == 1234 and not wallet.keep.has(DriftEvent.QUALI_KEY) and not ev.gate_open(), "V3 the best is kept and the gate stays shut: %s" % wallet.keep)
	_ok(ev.drive.pad.card_ids() == PackedStringArray(["retry", "tracks", "leave"]), "V3 the run's card")
	ev._leave()
	_ok(not ev.inside() and not ev.drive.visible, "V2 out")
	_ok(cam.projection == Camera3D.PROJECTION_ORTHOGONAL and cam.near == 1.0 and cam.far == 777.0 and cam.size == 33.0, "V2 the camera as it was")
	_ok(tod.sun.directional_shadow_max_distance == 900.0, "V2 the sun's shadows as they were")
	_ok(sfx.car == car and car.process_mode == Node.PROCESS_MODE_INHERIT, "V2 the player's car and its sound are back")
	ev.gate = Vector2.INF
	ev.start()
	_ok(ev.inside() and not ev.practice and ev.stage == DriftEvent.Stage.WARMUP and not ev.drive.over and sfx.car == ev.drive.car, "V4 the quest's visit drives the same car")
	ev._leave()
	_ok(cam.projection == Camera3D.PROJECTION_ORTHOGONAL or not ev.drive.lens, "V4 out again")
