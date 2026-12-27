extends RefCounted
## Four boats on one run down the left bank, on one clock. Coordinates are XZ metres and radians, heights are
## metres over the still level. No scene or frame rate is needed to drive a heat.
##
## A hull rides the water: a spring and a damper hold it on `river_waves.gd`'s surface and on the ramps, and
## when the water or the deck falls away faster than gravity it flies. Nothing about a jump is scripted.

const Waves := preload("res://scripts/river/river_waves.gd")
const STEP := 1.0 / 60.0
const TOP := 38.0
const BOOST := 12.0
const BOOST_TIME := 1.8
const PULL := 15.0
const BOOST_PULL := 30.0
const BRAKE := 18.0
const GRIP := 22.0
const YAW_RATE := 1.75
## The carve: brake and steer together. The bow turns faster and the hull holds more water, for some speed;
## let go after CARVE_LEAST s and it shoots out of the bend.
const CARVE_YAW := 3.1
const CARVE_GRIP := 40.0
const CARVE_DRAG := 6.5
const CARVE_LEAST := 0.45
const CARVE_RUN := 1.2
const CARVE_PUSH := 9.0
const SLIP := 0.62
const RADIUS := 1.35
## The hull on the water: gravity, the spring and its damper, and how far under the bow and stern are asked.
const GRAVITY := 19.0
const SPRING := 190.0
const DAMP := 19.0
const LEAVE := 0.13
const DIP := 0.32
## A flight shorter than this is a skip, not a jump.
const JUMP := 0.38
const LANDING_SLIP := 0.24
const KINDS := ["player", "szymek", "kamil", "zdzisiek"]
const PACE := [1.0, 1.0, 1.004, 0.985]
## How much a rival's pace may bend towards the race: trailing the player, and leading.
const CATCH_UP := 0.07
const WAIT := 0.13
const HOME := 200.0
const BOTTLE := 100.0
const FULL := 200.0
const SPRAT := 9.0
const LANDING := 25.0
const GATE_RUN := 1.3
const RECOVERY_LIMIT := 25.0
const ROOM_BESIDE := 3.2
const ROOM_BEHIND := 5.0
const HOP := 5.2
const BUMPER := 1.5
const BOAR := 0.95
const BOAR_GAP := 2.7
const BOAR_SWEEP := 13.0
const BOARS := 4
const GUEST := 9.0
const RUN_UP := 22.0
const RING := 3.6
## Coming down is forgiven for a moment: a roller met then costs little.
const SOFT := 0.25
const SOFT_LOSS := 0.12
## A clean landing shoots on for this long.
const LANDING_RUN := 0.45
const DUCKS := 5
## Local fore/aft centres and radii follow each model's beam and transom.
const CONTACT := [
	[Vector2(-1.79, 1.62), Vector2(0.49, 1.57), Vector2(2.22, 0.91)],
	[Vector2(-2.01, 1.69), Vector2(0.29, 1.67), Vector2(2.17, 1.16)],
	[Vector2(-0.77, 0.99), Vector2(0.67, 0.98)],
	[Vector2(-1.83, 1.72), Vector2(0.38, 1.70), Vector2(2.04, 1.39)],
]
const HALF_LENGTH := [3.1, 3.3, 1.6, 3.4]


class Hull:
	var kind := 0
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var yaw := 0.0
	var s := 0.0
	var offset := 0.0
	var segment := 0
	var place := 0
	var finish_time := 0.0
	var pace := 1.0
	## The ride: height over the still level and how it moves, the bow's angle (up is plus), the lean.
	var y := 0.0
	var rise := 0.0
	var pitch := 0.0
	var pitch_rate := 0.0
	var roll := 0.0
	var roll_rate := 0.0
	var under := 0.0  ## the surface under it a step ago
	var air := 0.0  ## seconds since it left the water; 0 on it
	var lip := false  ## this flight came off a ramp
	var top_air := 0.0
	var jumps := 0
	var good_landings := 0
	var landed := 0.0  ## seconds since the last real jump ended
	var ring := 0.0  ## seconds a flamingo stays round the driver
	var slap := 0
	var slam := 0.0  ## how hard the last landing was, m/s
	var spin := 0.0  ## the rider's trick in the air, 0 to 1
	var energy := BOTTLE
	var burning := 0.0
	var run := 0.0  ## a gate's or a carve's push, seconds left
	var carve := 0.0  ## seconds in this carve
	var carving := false
	var carves := 0
	var sprats := 0
	var gates := 0
	var scraping := false
	var touched := false
	var steering := 0.0
	var stuck := 0.0
	var braking := false  ## whoever holds the brake wants to stand still
	var backwards := 0.0
	var recovering := 0.0
	var clean := 0.0
	var resets := 0
	var impacts := 0
	var bump := 0
	var shaken := 0.0  ## seconds the driver waves a fist
	var next_boost := 0.0
	var guest := 0.0  ## seconds a boar that was hit rides along on the stern
	var mood := 0.0  ## seconds left of what a rival is up to: Zdzisiek's shove, Szymek's block
	var next_mood := 0.0
	var side := 1.0
	var draft := 0.0
	var near_time := 0.0
	var steer_time := 0.0
	var quiet := 0.0
	var longest_quiet := 0.0
	var reaction_queue: Array[Vector3] = []

	func forward() -> Vector2:
		return Vector2(sin(yaw), cos(yaw))


class Segment:
	var a: Vector2
	var dir: Vector2
	var length: float
	var right: Vector2
	var widths: Vector4
	var wall: bool


## An inflatable that throws a boat back: a flamingo at its place, or a duck out of Zdzisiek's tub.
class Bumper:
	var at := Vector2.ZERO
	var s := 0.0
	var duck := false
	var hit := -100.0  ## when a boat last struck it
	var push := Vector2.ZERO
	var taken := -100.0  ## when it went off round a driver
	var born := -100.0


var data: Dictionary
var length: float
var spacing: float
var start := 0.0
var finish := 0.0
var boats: Array[Hull] = []
var bumpers: Array[Bumper] = []
## Each golden sprat: x, z, height over the water, distance along the course.
var sprats: Array[Vector4] = []
var taken := PackedByteArray()  ## a bit per boat
## Each family of boars: x, z of the middle of its crossing, and the lane's direction there.
var boars: Array[Vector4] = []
var boar_hits := PackedFloat32Array()
var ramps: Array[PackedFloat32Array] = []
var waves := Waves.new()
var time := 0.0
var accumulator := 0.0
var driver := ""
## What happened this frame, for the sounds, the captions and the splashes: [what, boat, value].
var events: Array[Array] = []
var _segments: Array[Segment] = []
var _curves := PackedFloat32Array()
var _finishers := 0
var _boost_pending := false
var _next_duck := 0
var _sprat_at := PackedInt32Array()
var _rng := RandomNumberGenerator.new()


func setup(course: Dictionary, from: float, style := "", seed_value := 261227) -> void:
	data = course
	length = float(course["length"])
	spacing = float(course["step"])
	start = float(course["start"])
	finish = float(course["finish"])
	driver = style
	_rng.seed = seed_value
	waves.setup(course["swells"])
	var rows: Array = course["line"]
	for i in rows.size() - 1:
		var seg := Segment.new()
		seg.a = Vector2(rows[i][0], rows[i][1])
		var delta := Vector2(rows[i + 1][0], rows[i + 1][1]) - seg.a
		seg.length = delta.length()
		seg.dir = delta / seg.length
		seg.right = Vector2(-seg.dir.y, seg.dir.x)
		seg.widths = Vector4(rows[i][2], rows[i][3], rows[i + 1][2], rows[i + 1][3])
		seg.wall = int(rows[i][4]) == 1
		_segments.append(seg)
	_curves.resize(_segments.size())
	for i in _segments.size():
		var before := _segments[maxi(i - 3, 0)].dir
		var after := _segments[mini(i + 3, _segments.size() - 1)].dir
		_curves[i] = absf(before.angle_to(after)) / (6.0 * spacing)
	for row: Array in course["ramps"]:
		ramps.append(PackedFloat32Array([row[2], row[3], row[4], row[5], row[6], row[7], row[8], row[0], row[1]]))
	for row: Array in course["bumpers"]:
		var bumper := Bumper.new()
		bumper.at = Vector2(row[2], row[3])
		bumper.s = row[0]
		bumpers.append(bumper)
	for i in DUCKS:
		var duck := Bumper.new()
		duck.duck = true
		duck.at = Vector2(1e6, 1e6)
		bumpers.append(duck)
	for row: Array in course["boars"]:
		boars.append(Vector4(row[2], row[3], row[4], row[5]))
	boar_hits.resize(boars.size() * BOARS)
	boar_hits.fill(-100.0)
	_lay_sprats(course["sprats"])
	for i in KINDS.size():
		var hull := Hull.new()
		var grid: Array = course["grid"][[2, 0, 1, 3][i]]
		hull.kind = i
		hull.pace = PACE[i]
		hull.place = [3, 1, 2, 4][i]
		hull.s = clampf(from + (float(grid[0]) if from <= start + 1.0 else float(grid[0]) + 13.0), 8.0, length - 20.0)
		hull.clean = hull.s
		hull.offset = float(grid[1])
		hull.segment = index_at(hull.s)
		hull.pos = point(hull.s, hull.offset)
		hull.yaw = angle(direction(hull.s))
		hull.y = waves.height(hull.pos.x, hull.pos.y, 0.0)
		hull.under = hull.y
		hull.next_boost = [4.0, 9.0, 3.5, 7.0][i]
		hull.next_mood = [0.0, 9.0, 0.0, 7.0][i]
		hull.reaction_queue.resize(16)
		hull.reaction_queue.fill(Vector3.ZERO)
		boats.append(hull)


## A line of sprats follows the lane; with a height it bows over a ramp's flight.
func _lay_sprats(rows: Array) -> void:
	for row: Array in rows:
		var count := int(row[3])
		for i in count:
			var s := float(row[0]) + i * float(row[2])
			var p := point(s, row[1])
			var share := (i + 1.0) / (count + 1.0)
			sprats.append(Vector4(p.x, p.y, 0.75 + float(row[4]) * 4.0 * share * (1.0 - share), s))
	taken.resize(sprats.size())
	taken.fill(0)
	sprats.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.w < b.w)
	_sprat_at.resize(_segments.size() + 2)
	var next := 0
	for i in _sprat_at.size():
		while next < sprats.size() and sprats[next].w < i * spacing:
			next += 1
		_sprat_at[i] = next


func index_at(s: float) -> int:
	return clampi(int(s / spacing), 0, _segments.size() - 1)


func point(s: float, offset := 0.0) -> Vector2:
	var i := index_at(s)
	var seg := _segments[i]
	return seg.a + seg.dir * (seg.length * (s - i * spacing) / spacing) + seg.right * offset


func direction(s: float) -> Vector2:
	return (point(minf(s + 4.0, length)) - point(maxf(s - 4.0, 0.0))).normalized()


func widths(s: float) -> Vector2:
	var i := index_at(s)
	var seg := _segments[i]
	return Vector2(seg.widths.x, seg.widths.y).lerp(Vector2(seg.widths.z, seg.widths.w), clampf(s / spacing - i, 0.0, 1.0))


static func angle(v: Vector2) -> float:
	return atan2(v.x, v.y)


## The boat's place along the course, from the nearest chord.
func track(hull: Hull) -> void:
	var best := INF
	var closest := hull.segment
	var along := 0.0
	for i in range(maxi(hull.segment - 4, 0), mini(hull.segment + 5, _segments.size())):
		var seg := _segments[i]
		var delta := hull.pos - seg.a
		var travel := clampf(delta.dot(seg.dir), 0.0, seg.length)
		var d := (delta - seg.dir * travel).length_squared()
		if d < best:
			best = d
			closest = i
			along = travel
	hull.segment = closest
	var seg := _segments[closest]
	hull.s = (closest + along / seg.length) * spacing
	hull.offset = (hull.pos - seg.a).dot(seg.right)


## Controls are [steer, brake, gas]. The player's boost press is latched across render frames.
func advance(dt: float, controls: Vector3, boost_pressed := false) -> void:
	events.clear()
	_boost_pending = _boost_pending or boost_pressed
	accumulator += dt
	while accumulator + 0.00000001 >= STEP:
		accumulator -= STEP
		step(controls, _boost_pending)
		_boost_pending = false


func step(controls: Vector3, boost_pressed: bool) -> void:
	time += STEP
	for hull in boats:
		hull.touched = false
		var input := controls
		var boost := boost_pressed
		hull.pace = move_toward(hull.pace, _rival_pace(hull), 0.12 * STEP)
		if hull.kind != 0 or driver != "":
			input = pilot(hull, driver if hull.kind == 0 else "rival")
			boost = _pilot_boost(hull, input)
		drive(hull, input, boost)
	var bumped := _touches()
	for sweep in 5 if bumped else 1:
		# Course edges and neighbouring hulls can both constrain the same boat.
		for hull in boats:
			track(hull)
			_edges(hull)
			track(hull)
		if not bumped or sweep == 4 or not _touches(false):
			break
	for hull in boats:
		_ride(hull)
		_meet(hull)
		_race(hull)
	_tub_life()
	waves.set_tub(boats[3].pos, boats[3].forward(), boats[3].vel.length())
	_measure()


## A rival far behind the player pulls a little harder and one far ahead waits a little. Nobody bends in the last
## stretch: there the race is what it is.
func _rival_pace(hull: Hull) -> float:
	var base: float = PACE[hull.kind]
	if hull.kind == 0:
		return base
	var player := boats[0]
	var fair := smoothstep(HOME, HOME + 150.0, finish - maxf(player.s, hull.s))
	var gap := hull.s - player.s
	var bend := CATCH_UP * smoothstep(12.0, 60.0, -gap) - WAIT * smoothstep(12.0, 60.0, gap)
	return base * (1.0 + bend * fair)


func drive(hull: Hull, input: Vector3, boost: bool) -> void:
	if hull.recovering > 0.0:
		hull.recovering = 0.0 if hull.recovering <= STEP + 0.000001 else hull.recovering - STEP
		return
	hull.shaken = maxf(0.0, hull.shaken - STEP)
	hull.guest = maxf(0.0, hull.guest - STEP)
	hull.ring = maxf(0.0, hull.ring - STEP)
	hull.landed += STEP
	if boost and hull.energy >= BOTTLE and hull.burning <= 0.0 and hull.finish_time == 0.0:
		hull.energy -= BOTTLE
		hull.burning = BOOST_TIME
		events.append(["boost", hull.kind, 0.0])
	hull.burning = maxf(0.0, hull.burning - STEP)
	hull.run = maxf(0.0, hull.run - STEP)
	var speed := hull.vel.length()
	var airborne := hull.air > 0.05
	hull.steering += (clampf(input.x, -1.0, 1.0) - hull.steering) * (1.0 - exp(-13.0 * STEP))
	var braking := input.y > 0.0 and hull.finish_time == 0.0
	hull.braking = braking
	_carve(hull, braking and absf(hull.steering) > 0.3 and speed > 16.0 and not airborne)
	var turning := CARVE_YAW if hull.carving else YAW_RATE
	hull.yaw += hull.steering * turning * (0.35 if airborne else 1.0) * clampf(speed / 12.0, 0.55, 1.0) * STEP
	if speed > 5.0:
		var slip := wrapf(hull.yaw - angle(hull.vel), -PI, PI)
		hull.yaw -= slip - clampf(slip, -SLIP, SLIP)
	var forward := hull.forward()
	var travel := hull.vel / speed if speed > 0.05 else forward
	var across := Vector2(-travel.y, travel.x)
	var slip := forward.dot(across)
	var grip := CARVE_GRIP if hull.carving else GRIP
	var side_force := clampf(slip * speed * 6.5, -grip, grip) * (0.12 if airborne else 1.0)
	var target := TOP * hull.pace + (BOOST if hull.burning > 0.0 else (CARVE_PUSH if hull.run > 0.0 else 0.0))
	if hull.scraping:
		target *= 0.8
	var force := 0.0
	if hull.finish_time > 0.0:
		force = -9.0 if speed > 9.0 else 0.0
	elif airborne:
		force = 3.0 if hull.burning > 0.0 else -0.6
	elif hull.carving:
		force = -CARVE_DRAG if speed > 21.0 else PULL
	elif braking:
		force = -BRAKE
	elif speed < target:
		force = (BOOST_PULL if hull.burning > 0.0 or hull.run > 0.0 else PULL) * clampf(input.z, 0.0, 1.0)
		if input.z < 0.01:
			force = -5.0
	else:
		force = -11.0
	# The hull plows when the bow points across its travel, less so in a carve, where it is meant to.
	var scrub := 0.0 if airborne else slip * slip * (16.0 if hull.carving else 52.0)
	hull.vel = (travel * maxf(0.0, speed + (force - scrub) * STEP) + across * side_force * STEP).limit_length(TOP + BOOST + 3.0)
	hull.pos += hull.vel * STEP
	track(hull)
	_edges(hull)


func _carve(hull: Hull, on: bool) -> void:
	if on:
		if not hull.carving:
			hull.carve = 0.0
		hull.carving = true
		hull.carve += STEP
		return
	if not hull.carving:
		return
	hull.carving = false
	if hull.carve >= CARVE_LEAST and not hull.touched and not hull.scraping:
		hull.run = CARVE_RUN * clampf(hull.carve / 0.9, 0.6, 1.0)
		hull.carves += 1
		hull.energy = minf(FULL, hull.energy + 8.0)
		events.append(["carve", hull.kind, hull.carve])


## The deck under a point, or -INF where there is none.
func deck(p: Vector2) -> float:
	for ramp in ramps:
		var dx := p.x - ramp[0]
		var dz := p.y - ramp[1]
		if absf(dx) > 12.0 or absf(dz) > 12.0:
			continue
		var along := dx * ramp[2] + dz * ramp[3] + ramp[5] * 0.5
		var inside := ramp[4] * 0.5 - absf(dz * ramp[2] - dx * ramp[3])
		if along >= 0.0 and along <= ramp[5] and inside >= 0.0:
			# Its sides slope, so a boat that comes at it aslant is lifted, not struck.
			return ramp[6] * along / ramp[5] * minf(1.0, inside / 0.8)
	return -INF


## The surface under a point: water, or a ramp's deck where that is higher.
func surface(p: Vector2) -> float:
	return maxf(waves.height(p.x, p.y, time), deck(p))


## Heave, pitch and roll. The water pushes up and never pulls down, so a crest or a lip throws the hull.
func _ride(hull: Hull) -> void:
	var forward := hull.forward()
	var speed := hull.vel.length()
	var reach := float(HALF_LENGTH[hull.kind]) * 0.72
	var bow := surface(hull.pos + forward * reach)
	var stern := surface(hull.pos - forward * reach)
	var middle := surface(hull.pos)
	var under := (bow + stern + middle * 2.0) * 0.25
	var climb := clampf((under - hull.under) / STEP, -16.0, 16.0)
	hull.under = under
	var rest := under + GRAVITY / SPRING
	var flying := hull.air > 0.0
	if flying:
		hull.rise -= GRAVITY * STEP
	else:
		hull.rise += maxf(-GRAVITY, SPRING * (rest - hull.y) + DAMP * (climb - hull.rise)) * STEP
	hull.y += hull.rise * STEP
	var pitch_to := 0.0
	var stiff := 34.0
	var soften := 9.0
	if flying:
		hull.air += STEP
		hull.top_air = maxf(hull.top_air, hull.air)
		if hull.air > (0.1 if hull.lip else JUMP):
			hull.spin = minf(1.0, hull.spin + STEP / (0.28 if hull.lip else 0.6))
		pitch_to = clampf(atan2(hull.rise, maxf(speed, 12.0)) * 0.9, -0.3, 0.34)
		if hull.y <= rest:
			_land(hull, climb)
	else:
		if hull.y > rest + LEAVE and hull.rise > climb:
			hull.air = STEP
			hull.lip = hull.under > 0.0 and deck(hull.pos - hull.vel * STEP * 3.0) > -INF
			hull.spin = 0.0
		pitch_to = atan2(bow - stern, reach * 2.0) * 0.9 + 0.05 + (0.09 if hull.burning > 0.0 else 0.0)
		stiff = 150.0
		soften = 17.0
	# Never through a crest, however hard the slap.
	hull.y = maxf(hull.y, under - DIP)
	hull.pitch_rate += (stiff * (pitch_to - hull.pitch) - soften * hull.pitch_rate) * STEP
	hull.pitch += hull.pitch_rate * STEP
	var lean := hull.steering * (0.44 if hull.carving else 0.27) * clampf(speed / 30.0, 0.0, 1.0)
	hull.roll_rate += (95.0 * (lean - hull.roll) - 13.0 * hull.roll_rate) * STEP
	hull.roll += hull.roll_rate * STEP


## Touching down pointing the way it flies keeps the speed and pays; landing sideways costs some.
func _land(hull: Hull, climb: float) -> void:
	var flight := hull.air
	hull.air = 0.0
	hull.slam = clampf(climb - hull.rise, 0.0, 16.0)
	hull.slap += 1
	hull.rise = climb + minf(hull.slam * 0.14, 1.2)
	hull.spin = 0.0
	if flight < JUMP:
		return
	hull.jumps += 1
	hull.landed = 0.0
	var slip := absf(wrapf(hull.yaw - angle(hull.vel), -PI, PI))
	var good := slip <= LANDING_SLIP and not hull.scraping
	if good:
		hull.good_landings += 1
		hull.run = maxf(hull.run, LANDING_RUN)
		hull.energy = minf(FULL, hull.energy + LANDING * clampf(flight / 0.8, 0.5, 1.6))
	else:
		hull.vel *= 0.92
	events.append(["land" if good else "splash", hull.kind, flight])


## Sprats, gates, flamingos, ducks and boars.
func _meet(hull: Hull) -> void:
	if hull.recovering > 0.0 or hull.finish_time > 0.0:
		return
	var bit := 1 << hull.kind
	var first := _sprat_at[maxi(0, hull.segment - 1)]
	var last := _sprat_at[mini(hull.segment + 3, _sprat_at.size() - 1)]
	for i in range(first, last):
		var sprat := sprats[i]
		if taken[i] & bit or absf(hull.y + 0.7 - sprat.z) > 1.9:
			continue
		if Vector2(sprat.x, sprat.y).distance_squared_to(hull.pos) < 2.9 * 2.9:
			taken[i] |= bit
			hull.sprats += 1
			hull.energy = minf(FULL, hull.energy + SPRAT)
			events.append(["sprat", hull.kind, float(i)])
	for row: Array in data["gates"]:
		if row[0] == "sprat" and hull.gates & (1 << int(row[1]) % 31) == 0 and absf(hull.s - float(row[1])) < 1.2:
			hull.gates |= 1 << int(row[1]) % 31
			hull.run = GATE_RUN
			hull.energy = minf(FULL, hull.energy + 15.0)
			events.append(["gate", hull.kind, float(row[1])])
	for bumper in bumpers:
		if time - bumper.hit < 1.6 or time - bumper.taken < RING + 1.0 or absf(bumper.at.x - hull.pos.x) > 6.0 or hull.y > hull.under + 1.7:
			continue
		var away := hull.pos - bumper.at
		var reach := BUMPER + RADIUS
		for along: float in [0.0, 1.6]:
			var from := away + hull.forward() * along
			if from.length_squared() >= reach * reach:
				continue
			bumper.hit = time
			bumper.push = hull.vel * 0.4 - from.normalized() * 6.0
			var side := signf(hull.vel.cross(from))
			var forward := hull.vel.normalized()
			hull.vel = hull.vel * 0.88 + Vector2(-forward.y, forward.x) * side * 5.5
			_hop(hull, HOP)
			if not bumper.duck:
				hull.ring = RING
				hull.shaken = RING
				bumper.taken = time
			events.append(["duck" if bumper.duck else "flamingo", hull.kind, 0.0])
			break
	for i in boars.size():
		var place := boars[i]
		if absf(place.x - hull.pos.x) > 22.0 or absf(place.y - hull.pos.y) > 22.0:
			continue
		for j in BOARS:
			var p := boar_at(i, j)
			if time - boar_hits[i * BOARS + j] < 2.0 or hull.y > hull.under + 1.0:
				continue
			if p.distance_squared_to(hull.pos + hull.forward() * 1.2) < (BOAR + RADIUS) * (BOAR + RADIUS):
				boar_hits[i * BOARS + j] = time
				hull.vel *= 0.9
				_hop(hull, HOP * 0.85)
				if hull.guest <= 0.0:
					hull.guest = GUEST
				events.append(["boar", hull.kind, 0.0])


func _hop(hull: Hull, up: float) -> void:
	hull.rise = maxf(hull.rise, up)
	hull.y = maxf(hull.y, hull.under + 0.2)
	hull.pitch_rate += 1.6
	if hull.air == 0.0:
		hull.air = STEP
		hull.lip = false


## A boar family swims over and back in a line, the sow first.
func boar_at(family: int, i: int) -> Vector2:
	var place := boars[family]
	var forward := Vector2(place.z, place.w)
	var across := Vector2(-forward.y, forward.x)
	return Vector2(place.x, place.y) + across * _sweep(family, i) + forward * sin(i * 2.1) * 1.1


func _sweep(family: int, i: int) -> float:
	var phase := fposmod((time * 3.1 + family * 11.0 - i * BOAR_GAP) / (BOAR_SWEEP * 4.0), 1.0)
	return BOAR_SWEEP * (1.0 - 4.0 * absf(phase - 0.5))


## The way a boar swims: towards the river (1) or the bank (-1).
func boar_heading(family: int, i: int) -> float:
	return 1.0 if fposmod((time * 3.1 + family * 11.0 - i * BOAR_GAP) / (BOAR_SWEEP * 4.0), 1.0) < 0.5 else -1.0


## Zdzisiek empties his bathtub: a duck in the wake for whoever chases him.
func _tub_life() -> void:
	var tub := boats[3]
	var player := boats[0]
	var gap := tub.s - player.s
	if gap < 14.0 or gap > 55.0 or time < tub.next_mood or tub.finish_time > 0.0 or finish - tub.s < HOME:
		return
	tub.next_mood = time + 5.5
	tub.shaken = 1.0
	var duck := bumpers[bumpers.size() - DUCKS + _next_duck]
	_next_duck = (_next_duck + 1) % DUCKS
	duck.at = tub.pos - tub.forward() * 4.6
	duck.s = tub.s
	duck.hit = -100.0
	duck.born = time
	events.append(["quack", 3, 0.0])


## The sides of the lane. The quay is stone: it stops the sideways speed. The river side is a line of inflated
## rollers: a boat sinks into them and is thrown back.
func _edges(hull: Hull) -> void:
	var seg := _segments[hull.segment]
	var t := clampf((hull.pos - seg.a).dot(seg.dir) / seg.length, 0.0, 1.0)
	var left := lerpf(seg.widths.x, seg.widths.z, t)
	var right_width := lerpf(seg.widths.y, seg.widths.w, t)
	var room := RADIUS + absf(hull.forward().dot(seg.right)) * (float(HALF_LENGTH[hull.kind]) - RADIUS)
	var side := hull.offset
	var was := hull.scraping
	var over_left := room - left - side
	var over_right := side - right_width + room
	if over_left <= 0.0 and over_right <= 0.0:
		hull.scraping = was and (over_left > -0.12 or over_right > -0.12)
		return
	var normal := seg.right if over_left > 0.0 else -seg.right
	hull.pos += normal * (maxf(over_left, over_right) + 0.003)
	hull.touched = true
	hull.scraping = true
	var into := -hull.vel.dot(normal)
	if into <= 0.0:
		return
	var stone := seg.wall and over_left > 0.0
	var speed := hull.vel.length()
	hull.vel += normal * into * (1.12 if stone else 1.55)
	if was and into < 3.0:
		hull.vel *= 0.997
		return
	var kept := 1.0 - clampf(into * (0.017 if stone else 0.022), 0.0, SOFT_LOSS if hull.landed < SOFT else 0.45)
	hull.vel = hull.vel.limit_length(speed * kept)
	if into > 4.0:
		hull.impacts += 1
		hull.shaken = 0.8
		events.append(["stone" if stone else "roller", hull.kind, into])


## Solve the deepest circle contact first. The positional correction takes effect this step.
func _touches(apply_impulse := true) -> bool:
	var touched := false
	for a in boats.size():
		for b in range(a + 1, boats.size()):
			var one := boats[a]
			var two := boats[b]
			if one.recovering > 0.0 or two.recovering > 0.0 or absf(one.y - two.y) > 1.5 \
					or one.pos.distance_squared_to(two.pos) > 7.6 * 7.6:
				continue
			var side := Vector2(-one.forward().y, one.forward().x)
			if (two.pos - one.pos).dot(side) < 0.0:
				side = -side
			var contact := _contact(one, two, side)
			if contact == Vector2.ZERO:
				continue
			touched = true
			var normal := contact.normalized()
			if apply_impulse:
				var closing := maxf(0.0, (one.vel - two.vel).dot(normal))
				# Side by side they shove: bodywork rubs, nobody loses the race to a nudge from behind.
				var shove := normal * minf(closing * 0.55 + 0.25, 4.0)
				one.vel = (one.vel - shove).limit_length(TOP + BOOST)
				two.vel = (two.vel + shove).limit_length(TOP + BOOST)
				if closing > 2.5:
					one.bump += 1
					two.bump += 1
					one.shaken = 0.9
					two.shaken = 0.9
					events.append(["bump", one.kind, float(two.kind)])
			for pass_index in 4:
				if contact.length_squared() < 0.000001:
					break
				one.pos -= contact * 0.5
				two.pos += contact * 0.5
				contact = _contact(one, two, side)
	return touched


func _contact(one: Hull, two: Hull, side: Vector2) -> Vector2:
	var forward := one.forward()
	var other := two.forward()
	var centre := two.pos - one.pos
	var correction := Vector2.ZERO
	var deepest := 0.0
	for a: Vector2 in CONTACT[one.kind]:
		for b: Vector2 in CONTACT[two.kind]:
			var delta := centre + other * b.x - forward * a.x
			var reach := a.y + b.y
			var distance_squared := delta.length_squared()
			if distance_squared >= reach * reach:
				continue
			var distance := sqrt(distance_squared)
			var depth := reach - distance
			if depth > deepest:
				deepest = depth
				correction = (delta / distance if distance > 0.001 else side) * (depth + 0.004)
	return correction


func overlap(one: Hull, two: Hull) -> float:
	return maxf(0.0, _contact(one, two, Vector2.RIGHT).length() - 0.004)


func _race(hull: Hull) -> void:
	if hull.finish_time > 0.0 or hull.recovering > 0.0:
		return
	var along := direction(hull.s)
	var forward_speed := hull.vel.dot(along)
	hull.stuck = hull.stuck + STEP if hull.vel.length() < 2.0 and time > 2.0 and not hull.braking else 0.0
	hull.backwards = hull.backwards + STEP if forward_speed < -0.1 else 0.0
	if not hull.touched and forward_speed > 0.1 and hull.forward().dot(along) > 0.0:
		hull.clean = hull.s
	if hull.stuck >= 1.2 or hull.backwards >= 2.0:
		recover(hull)
	if hull.s >= finish:
		_finishers += 1
		hull.place = _finishers
		hull.finish_time = time - start_time()
		events.append(["finish", hull.kind, float(hull.place)])


## Everybody's clock starts on GO.
func start_time() -> float:
	return 0.0


## The pause card and the automatic rules use the same last clean position and reset interval.
func recover(hull: Hull) -> void:
	if hull.recovering > 0.0:
		return
	hull.stuck = 0.0
	hull.backwards = 0.0
	hull.recovering = 1.2
	hull.burning = 0.0
	hull.run = 0.0
	hull.carving = false
	hull.resets += 1
	hull.clean = clampf(hull.clean, hull.s - RECOVERY_LIMIT, hull.s)
	hull.s = _clear_of_ramps(maxf(hull.clean, 8.0))
	hull.offset = _free_offset(hull, hull.s)
	hull.pos = point(hull.s, hull.offset)
	hull.segment = index_at(hull.s)
	hull.yaw = angle(direction(hull.s))
	hull.vel = Vector2.ZERO
	hull.air = 0.0
	hull.rise = 0.0
	hull.under = surface(hull.pos)
	hull.y = hull.under
	hull.pitch = 0.0
	hull.roll = 0.0
	hull.scraping = false


## A boat is never put back on a ramp or right before one: it needs a run-up.
func _clear_of_ramps(at: float) -> float:
	for ramp: Array in data["ramps"]:
		if at > float(ramp[0]) - RUN_UP and at < float(ramp[0]) + float(ramp[7]) + 4.0:
			return maxf(8.0, float(ramp[0]) - RUN_UP)
	return at


## The middle of the lane, or the nearest place beside it when another boat is already there.
func _free_offset(hull: Hull, at: float) -> float:
	var side := Vector2(-direction(at).y, direction(at).x)
	for offset: float in [0.0, 4.0, -4.0]:
		var free := true
		for other in boats:
			var apart := other.pos - point(at, offset)
			if other != hull and absf(apart.dot(side)) < 3.4 and absf(apart.cross(side)) < 7.6:
				free = false
		if free:
			return offset
	return 0.0


func place(hull: Hull) -> int:
	if hull.finish_time > 0.0:
		return hull.place
	var rank := 1
	for other in boats:
		if other != hull and (other.finish_time > 0.0 or other.s > hull.s):
			rank += 1
	return rank


func under_bridge(s: float) -> bool:
	for bridge: Array in data["bridges"]:
		if s >= float(bridge[0]) and s <= float(bridge[1]):
			return true
	return false


func _measure() -> void:
	var player := boats[0]
	if player.finish_time > 0.0:
		return
	for i in range(1, boats.size()):
		if player.pos.distance_squared_to(boats[i].pos) <= 1600.0:
			player.near_time += STEP
			break
	# Quiet is a thumb at rest on the water: no steering, nothing in the air.
	var busy := absf(player.steering) > 0.12 or player.air > 0.1 or player.carving
	player.steer_time += STEP if busy else 0.0
	player.quiet = 0.0 if busy else player.quiet + STEP
	player.longest_quiet = maxf(player.quiet, player.longest_quiet)


func _pilot_boost(hull: Hull, input: Vector3) -> bool:
	if hull.burning > 0.0 or hull.energy < BOTTLE or hull.scraping or input.y > 0.0 or hull.air > 0.0:
		return false
	if driver == "full" and hull.kind == 0:
		return time > hull.next_boost
	if time < hull.next_boost or hull.forward().dot(direction(hull.s)) < 0.97:
		return false
	# Fifty metres of clear exit are enough to spend it.
	for scan in range(0, 61, 10):
		if _curves[index_at(hull.s + scan)] > 0.017:
			return false
	hull.next_boost = time + [0.5, 6.0, 3.0, 8.0][hull.kind]
	return true


## The bot only chooses an aim point, gas and brake. The beginner sees the same controls 16 steps late. The
## full-gas driver keeps the wheel and never brakes.
func pilot(hull: Hull, style: String) -> Vector3:
	var speed := hull.vel.length()
	var beginner := style == "beginner"
	var ahead := clampf(speed * (0.6 if beginner else 0.36), 8.0, 24.0)
	var aim_s := hull.s + ahead
	var target := _wanted(hull, style, aim_s)
	if hull.kind > 0:
		target = _manners(hull, target)
	target = _dodge(hull, target)
	var width := widths(minf(aim_s, length))
	target = clampf(target, 3.8 - width.x, width.y - 3.8)
	var aim := (point(minf(aim_s, length - 1.0), target) - hull.pos).normalized()
	var error := wrapf(angle(aim) - hull.yaw, -PI, PI)
	var steer := clampf(error * (1.7 if beginner else 3.6), -1.0, 1.0)
	if style == "full":
		return Vector3(steer, 0.0, 1.0)
	var grip := [30.0, 27.0, 27.0, 23.0][hull.kind] as float
	if beginner:
		grip = 21.0
	var allowed := 99.0
	for scan in range(4, 61, 8):
		var curve := maxf(_curves[index_at(hull.s + scan)], 0.001)
		# The bends open up when they are cut across the lane.
		var corner := sqrt(grip / maxf(curve - 0.0055, 0.004))
		allowed = minf(allowed, sqrt(corner * corner + 2.0 * 11.0 * maxf(0.0, scan - 6.0)))
	var brake := speed > allowed + 0.6
	if style == "carve" or style == "careful" or hull.kind > 0:
		# Carve where the bend is tight: it turns while it slows.
		var tight := _curves[index_at(hull.s + 9.0)] > 0.015
		brake = brake or (tight and absf(error) > 0.12 and speed > 24.0)
		if hull.carving and absf(error) < 0.07:
			brake = false
	var controls := Vector3(steer, float(brake), 1.0)
	if beginner:
		var slot := int(roundf(time / STEP)) % hull.reaction_queue.size()
		var delayed := hull.reaction_queue[slot]
		hull.reaction_queue[slot] = controls
		return delayed
	return controls


## Where in the lane a driver wants to be: over the ramps and through the sprats, else across the bend.
func _wanted(hull: Hull, style: String, aim_s: float) -> float:
	var bend := 0.0
	var i := index_at(aim_s)
	var before := _segments[maxi(i - 5, 0)].dir
	var after := _segments[mini(i + 5, _segments.size() - 1)].dir
	bend = clampf(before.angle_to(after) * 14.0, -5.5, 5.5)
	var line := bend * ([0.8, 0.95, 0.6, 0.3][hull.kind] as float)
	if style == "beginner":
		line = 1.2 * sin(aim_s * 0.02)
	if hull.kind == 2:
		line += 1.6 * sin(aim_s * 0.031)
	elif hull.kind == 3:
		line += 1.5
	# Sprats are worth a detour, most of all to the player's own driver.
	if style != "beginner" and style != "full":
		var seg := _segments[i]
		for k in range(_sprat_at[i], _sprat_at[mini(i + 3, _sprat_at.size() - 1)]):
			if taken[k] & (1 << hull.kind) == 0:
				var there := (Vector2(sprats[k].x, sprats[k].y) - seg.a).dot(seg.right)
				line = lerpf(line, there, ([0.85, 0.35, 0.5, 0.1][hull.kind] as float) * (1.0 - smoothstep(0.011, 0.019, _curves[i])))
				break
	for ramp in ramps:
		var to_ramp := ramp[7] - aim_s
		if to_ramp > -8.0 and to_ramp < 46.0:
			# Kamil takes every jump. Szymek and Pan Zdzisiek take turns at going round, one on each side.
			var number := int(ramp[7])
			var over := hull.kind == 0 or hull.kind == 2 or (number % 2 == 0) == (hull.kind == 1)
			var round_it := ramp[8] + (ramp[4] * 0.5 + 2.1) * (1.0 if hull.kind == 1 else -1.0)
			var goal := ramp[8] + ([0.0, -1.2, 1.6, 0.6][hull.kind] as float) if over else round_it
			line = lerpf(line, goal, 1.0 - smoothstep(26.0, 46.0, to_ramp))
			break
	return line


## What a rival does about the player: Szymek covers the line in front of a chaser, Zdzisiek leans on a neighbour,
## everybody else leaves a boat's width.
func _manners(hull: Hull, line: float) -> float:
	var player := boats[0]
	var gap := hull.s - player.s
	hull.mood = maxf(0.0, hull.mood - STEP)
	if player.finish_time > 0.0:
		return line
	if hull.kind == 1 and gap > 5.0 and gap < 18.0 and finish - hull.s > 120.0:
		if hull.mood == 0.0 and time > hull.next_mood:
			hull.mood = 1.6
			hull.next_mood = time + 6.0
			events.append(["block", 1, 0.0])
		if hull.mood > 0.0:
			return lerpf(line, player.offset, 0.65)
	if hull.kind == 3 and absf(gap) < 4.5 and absf(hull.offset - player.offset) < 7.0:
		if hull.mood == 0.0 and time > hull.next_mood:
			hull.mood = 0.9
			hull.next_mood = time + 5.0
			events.append(["shove", 3, 0.0])
		if hull.mood > 0.0:
			return player.offset
	if gap < -17.0 or gap > 7.0:
		return line
	var side := 1.0 if hull.offset >= player.offset else -1.0
	# One that follows keeps out of the wake, where it would sit in the lens.
	var clear := player.offset + side * (ROOM_BESIDE if gap > -5.0 else ROOM_BEHIND)
	return maxf(line, clear) if side > 0.0 else minf(line, clear)


## Go round a flamingo, a duck or a swimming boar.
func _dodge(hull: Hull, line: float) -> float:
	var look := hull.vel.length() * 1.1
	for bumper in bumpers:
		var to := bumper.s - hull.s
		if to < 1.0 or to > look or time - bumper.hit < 1.0:
			continue
		var seg := _segments[index_at(bumper.s)]
		var at := (bumper.at - seg.a).dot(seg.right)
		if absf(line - at) < 4.4:
			var width := widths(bumper.s)
			var side := 1.0 if line >= at else -1.0
			if at + side * 4.4 > width.y - 2.4 or at + side * 4.4 < 2.4 - width.x:
				side = -side
			line = at + side * 4.4
	return line
