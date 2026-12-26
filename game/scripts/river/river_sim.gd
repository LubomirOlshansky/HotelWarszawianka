extends RefCounted
## The four boats share this clock, course and hull solver. All coordinates are XZ metres and
## radians. No scene or frame rate is needed to drive a heat.

const Waves := preload("res://scripts/river/river_waves.gd")
const STEP := 1.0 / 60.0
const TOP := 40.0
const BOOST := 12.0
const BOOST_TIME := 2.3
const PULL := 14.0
const BRAKE := 14.0
const GRIP := 24.0
const YAW_RATE := 1.9
const RADIUS := 1.35
const KINDS := ["player", "szymek", "kamil", "zdzisiek"]
const PACE := [1.0, 1.005, 0.995, 0.95]
const CLOSE := 25.0
const HOME := 200.0
const PACE_ADJUST := 0.12
const CLEAN_TURN_EXIT := 15.0
const HARD_BOOM_CUT := 0.5
const RECOVERY_LIMIT := 25.0
const ROOM_BESIDE := 3.2
const ROOM_BEHIND := 8.0
const ROOM_AHEAD := 7.0
const ARCH_HEADROOM := 5.5
const ARCH_RUN := 1.2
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
	var progress := 0.0
	var lap_clock := 0.0
	var laps: Array[float] = []
	var place := 0
	var finish_time := 0.0
	var energy := 100.0
	var burning := 0.0
	var scraping := false
	var gap_bits := 0
	var gap_count := 0
	var crest_bits := 0
	var crest_spray := 0
	var arch_passes := 0
	var arch_laps := PackedInt32Array([-2, -2, -2])
	var arch_run := 0.0
	var jetty := false
	var wake_time := 0.0
	var air := 0.0
	var air_total := 0.0
	var air_lift := 0.0
	var launch_height := 0.0
	var steering := 0.0
	var stuck := 0.0
	var backwards := 0.0
	var recovering := 0.0
	var clean := 0.0
	var turn := -1
	var turn_lap := -1
	var turn_clear := false
	var rewarded_turns := PackedInt32Array([-2, -2])
	var clean_turns := 0
	var before_step := 0.0
	var touched := false
	var resets := 0
	var slap := 0
	var impacts := 0
	var wash := 0.0
	var drive_cut := 0.0
	var bump := 0
	var next_boost := 0.0
	var pace := 1.0
	var near_time := 0.0
	var quiet := 0.0
	var longest_quiet := 0.0
	var reaction := Vector3.ZERO
	var reaction_queue: Array[Vector3] = []

	func forward() -> Vector2:
		return Vector2(sin(yaw), cos(yaw))

	func lift() -> float:
		return sin(PI * air / air_total) * air_lift + launch_height * air / air_total if air > 0.0 else 0.0

class Segment:
	var a: Vector2
	var dir: Vector2
	var length: float
	var right: Vector2
	var widths: Vector4
	var quay: bool
	var obstacles: Array[Vector3] = []
	var boxes: Array[PackedFloat32Array] = []

var data: Dictionary
var length: float
var spacing: float
var laps_to_run := 2
var boats: Array[Hull] = []
var waves := Waves.new()
var time := 0.0
var accumulator := 0.0
var driver := ""
var seen: Callable
var _rng := RandomNumberGenerator.new()
var _segments: Array[Segment] = []
var _points := PackedVector2Array()
var _curves := PackedFloat32Array()
var _brake_boards := PackedFloat32Array()
var _boxes: Array[PackedFloat32Array] = []
var _finishers := 0
var _jetty := Vector4.ZERO
## Distance along the lap, offset and half width with a boat's room, of each hull moored in the lane.
var _moored: Array[Vector3] = []
var _boost_pending := false


func setup(course: Dictionary, laps: int, from: float, style := "", seed_value := 261226, exact_start := false) -> void:
	data = course
	length = float(course["length"])
	spacing = float(course["step"])
	laps_to_run = laps
	driver = style
	_rng.seed = seed_value
	waves.setup(course["crests"])
	for turn: Array in course["hairpins"]:
		var nearest := 0.0
		for board: Array in course["boards"]:
			if board[0] == "right" and float(board[1]) < float(turn[0]):
				nearest = maxf(nearest, float(board[1]))
		_brake_boards.append(nearest)
	for prop: Array in course["props"]:
		if prop[0] == "jetty":
			_jetty = Vector4(prop[2], prop[3], prop[4], prop[5])
	var rows: Array = course["line"]
	for row: Array in rows:
		_points.append(Vector2(row[0], row[1]))
	for row: Array in course["hulls"]:
		_boxes.append(PackedFloat32Array([row[2], row[3], row[4], row[5], row[6], row[7], 0]))
	for obstacle: Array in course["obstacles"]:
		for prop: Array in course["props"]:
			if prop[0] == obstacle[0]:
				_boxes.append(PackedFloat32Array([prop[2], prop[3], prop[4], prop[5], obstacle[1], obstacle[2], 1]))
	_curves.resize(rows.size())
	for i in rows.size():
		var j := (i + 1) % rows.size()
		var seg := Segment.new()
		seg.a = _points[i]
		var delta := _points[j] - seg.a
		seg.length = delta.length()
		seg.dir = delta / seg.length
		seg.right = Vector2(-seg.dir.y, seg.dir.x)
		seg.widths = Vector4(rows[i][2], rows[i][3], rows[j][2], rows[j][3])
		seg.quay = int(rows[i][4]) == 1
		for row: Array in course["piers"]:
			var p := Vector2(row[0], row[1])
			if p.distance_squared_to(seg.a) < 52.0 * 52.0:
				seg.obstacles.append(Vector3(p.x, p.y, row[2]))
		for rect: PackedFloat32Array in _boxes:
			if Vector2(rect[0], rect[1]).distance_squared_to(seg.a) < 68.0 * 68.0:
				seg.boxes.append(rect)
		_segments.append(seg)
	for obstacle: Array in course["obstacles"]:
		for prop: Array in course["props"]:
			if prop[0] == obstacle[0]:
				var along := direction(prop[1])
				var beside := (Vector2(prop[2], prop[3]) - point(prop[1])).dot(Vector2(-along.y, along.x))
				_moored.append(Vector3(prop[1], beside, float(obstacle[2]) + RADIUS + 0.8))
	for i in rows.size():
		var prev := _segments[posmod(i - 3, rows.size())].dir
		var next := _segments[(i + 3) % rows.size()].dir
		_curves[i] = absf(prev.angle_to(next)) / (6.0 * spacing)
	for i in KINDS.size():
		var hull := Hull.new()
		var grid: Array = course["grid"][[2, 0, 1, 3][i]]
		hull.kind = i
		hull.pace = PACE[i]
		hull.place = [3, 1, 2, 4][i]
		hull.progress = fposmod(from, length) + float(grid[0])
		if exact_start:
			hull.progress -= float(course["grid"][2][0])
		hull.clean = hull.progress
		hull.s = fposmod(hull.clean, length)
		hull.offset = float(grid[1])
		hull.segment = index_at(hull.s)
		hull.pos = point(hull.s, hull.offset)
		hull.yaw = angle(direction(hull.s))
		hull.next_boost = [5.0, 18.0, 4.0, 11.0][i]
		hull.reaction_queue.resize(18)
		hull.reaction_queue.fill(Vector3.ZERO)
		boats.append(hull)


func index_at(s: float) -> int:
	return mini(int(fposmod(s, length) / spacing), _segments.size() - 1)


func point(s: float, offset := 0.0) -> Vector2:
	var m := fposmod(s, length)
	var i := index_at(m)
	var seg := _segments[i]
	var span := minf(spacing, length - i * spacing)
	return seg.a + seg.dir * (seg.length * (m - i * spacing) / span) + seg.right * offset


func direction(s: float) -> Vector2:
	return (point(s + 4.0) - point(s - 4.0)).normalized()


func widths(s: float) -> Vector2:
	var m := fposmod(s, length)
	var i := index_at(m)
	var seg := _segments[i]
	var mix_at := (m - i * spacing) / minf(spacing, length - i * spacing)
	return Vector2(seg.widths.x, seg.widths.y).lerp(Vector2(seg.widths.z, seg.widths.w), mix_at)


static func angle(v: Vector2) -> float:
	return atan2(v.x, v.y)


## Find the nearest chord on this leg, so a boat on the low boom can't skip to the other leg.
func track(hull: Hull) -> void:
	var best := INF
	var closest := hull.segment
	var along := 0.0
	for k in range(-4, 5):
		var i := posmod(hull.segment + k, _segments.size())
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
	var new_s := fposmod(closest * spacing + along / seg.length * minf(spacing, length - closest * spacing), length)
	hull.progress += wrapf(new_s - hull.s, -length * 0.5, length * 0.5)
	hull.s = new_s
	hull.offset = (hull.pos - seg.a).dot(seg.right)


## Controls are [steer, brake, gas]. The player's boost press is latched across render frames.
func advance(dt: float, controls: Vector3, boost_pressed := false) -> void:
	_boost_pending = _boost_pending or boost_pressed
	accumulator += dt
	while accumulator + 0.00000001 >= STEP:
		accumulator -= STEP
		step(controls, _boost_pending)
		_boost_pending = false


func step(controls: Vector3, boost_pressed: bool) -> void:
	time += STEP
	for hull in boats:
		hull.before_step = hull.progress
		hull.touched = false
		var input := controls
		var boost := boost_pressed
		hull.pace = move_toward(hull.pace, _rival_pace(hull), 0.48 * STEP)
		if hull.kind != 0 or driver != "":
			input = pilot(hull, driver if hull.kind == 0 else "rival", hull.pace)
			boost = _pilot_boost(hull, input)
		drive(hull, input, boost, hull.pace)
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
		_clean_turn(hull)
		_race(hull)
	waves.set_tub(boats[3].pos, boats[3].forward(), boats[3].vel.length())
	_measure()


func _rival_pace(hull: Hull) -> float:
	var base: float = PACE[hull.kind]
	var player := boats[0]
	var remaining := length * laps_to_run - maxf(player.progress, hull.progress)
	if hull.kind == 0 or remaining <= HOME:
		return base
	var gap := hull.progress - player.progress
	var home := smoothstep(HOME, HOME + 90.0, remaining)
	# Let a leader carry its own speed once the player has fallen off the pack.
	var chase := 1.0 - smoothstep(35.0, 90.0, gap)
	if hull.kind == 1:
		var plane := smoothstep(810.0, 883.0, hull.s) * (1.0 - smoothstep(1510.0, 1605.0, hull.s))
		if plane > 0.0:
			var wake_room := clampf((23.0 - gap) / 23.0, -1.0, 1.0)
			return base * (1.0 + PACE_ADJUST * wake_room * plane * home * chase)
	if hull.kind == 3:
		return base * (1.0 - PACE_ADJUST * clampf((gap + 15.0) / 29.0, -1.0, 1.0) * home)
	if hull.kind == 2:
		var dart := -5.0 + 9.0 * sin(hull.s * 0.019)
		var room := clampf((dart - gap) / 38.0, -1.0, 1.0)
		return base * (1.0 + 0.085 * room * home * chase)
	if absf(gap) <= CLOSE or hull.pos.distance_squared_to(player.pos) <= CLOSE * CLOSE:
		return base
	if seen.is_valid() and bool(seen.call(hull.pos)):
		return base
	return base * (1.0 - signf(gap) * PACE_ADJUST * smoothstep(CLOSE, 66.0, absf(gap)) * home * chase)


## Aim the bow at the line without snapping its velocity to the new heading. Water can turn the
## moving hull with at most GRIP, however fast the thumb turns the bow.
func drive(hull: Hull, input: Vector3, boost: bool, pace := 1.0) -> void:
	if hull.recovering > 0.0:
		hull.recovering = 0.0 if hull.recovering <= STEP + 0.000001 else hull.recovering - STEP
		return
	if boost and not hull.scraping and hull.energy >= 100.0 and hull.burning <= 0.0:
		hull.energy -= 100.0
		hull.burning = BOOST_TIME
	hull.burning = maxf(0.0, hull.burning - STEP)
	hull.arch_run = maxf(0.0, hull.arch_run - STEP)
	var cut := hull.drive_cut > 0.000001
	if cut:
		hull.drive_cut = maxf(0.0, hull.drive_cut - STEP)
	else:
		hull.wash = maxf(0.0, hull.wash - STEP)
	var speed := hull.vel.length()
	var airborne := hull.air > 0.0
	hull.steering = clampf(input.x, -1.0, 1.0)
	hull.yaw += hull.steering * YAW_RATE * (0.22 if airborne else 1.0) * clampf(speed / 12.0, 0.55, 1.0) * STEP
	if speed > 5.0:
		var slip := wrapf(hull.yaw - angle(hull.vel), -PI, PI)
		hull.yaw -= slip - clampf(slip, -0.62, 0.62)
	var forward := hull.forward()
	var travel := hull.vel / speed if speed > 0.05 else forward
	var across := Vector2(-travel.y, travel.x)
	var slip := forward.dot(across)
	var churn := slow_water(hull.s, hull.offset)
	var grip := 9.0 if churn else GRIP
	var side_force := clampf(slip * speed * 6.0, -grip, grip) * (0.2 if airborne else 1.0)
	var surge := BOOST if hull.burning > 0.0 and not hull.scraping else 2.2 * smoothstep(0.0, 0.35, hull.arch_run)
	var target := (TOP + surge) * pace
	if churn:
		target *= 0.75
	if hull.scraping:
		target *= 0.89
	var gas := 0.0 if cut else clampf(input.z, 0.0, 1.0)
	var pulling := PULL * lerpf(1.0, 0.19, clampf(hull.wash, 0.0, 1.0))
	var force := pulling * gas if speed < target else -PULL * 0.85
	if input.y > 0.0:
		force = -BRAKE
	elif gas < 0.01 and speed < target:
		force = -7.0 if cut else -5.0
	# The hull plows when the bow points across its travel. Small slip still carries speed,
	# but a pinned wheel at full throttle scrubs it, especially in the turn's churn.
	var scrub := slip * slip * (90.0 if churn else 59.0)
	if hull.finish_time > 0.0:
		force = -6.0 if speed > 7.0 else 0.0
	hull.vel = (travel * maxf(0.0, speed + (force - scrub) * STEP) + across * side_force * STEP).limit_length(TOP + BOOST)
	var previous := hull.progress
	var last_pos := hull.pos
	hull.pos += hull.vel * STEP
	track(hull)
	_edges(hull)
	if airborne:
		hull.air = maxf(0.0, hull.air - STEP)
		if hull.air == 0.0:
			hull.slap += 1
	_arches(hull, previous)
	if speed > 5.0:
		for i in waves.marks.size():
			var mark := waves.crest_mark(i, time)
			var at := Vector2(mark.x, mark.y)
			var axis := Vector2(mark.z, mark.w)
			if (last_pos - at).dot(axis) < 0.0 and (hull.pos - at).dot(axis) >= 0.0 and waves.crest_factor(hull.pos, mark) > 0.4:
				hull.crest_spray += 1
	_features(hull)


func _arches(hull: Hull, previous: float) -> void:
	if hull.progress <= previous or hull.scraping or hull.lift() + ramp_height(hull) >= ARCH_HEADROOM - 2.0:
		return
	var gates: Array = data["arches"]
	for i in gates.size():
		var s := float(gates[i][0])
		var lap := floori((hull.progress - s) / length)
		if lap > hull.arch_laps[i] and previous < s + lap * length:
			hull.arch_laps[i] = lap
			hull.arch_passes += 1
			hull.arch_run = ARCH_RUN


func slow_water(s: float, offset: float) -> bool:
	for row: Array in data["hairpins"]:
		if s > float(row[0]) - 5.0 and s < float(row[1]) and offset < -7.0:
			return true
	return false


func _edges(hull: Hull) -> void:
	var seg := _segments[hull.segment]
	var t := clampf((hull.pos - seg.a).dot(seg.dir) / seg.length, 0.0, 1.0)
	var left := lerpf(seg.widths.x, seg.widths.z, t)
	var right_width := lerpf(seg.widths.y, seg.widths.w, t)
	var overhang := absf(hull.forward().dot(seg.right)) * (float(HALF_LENGTH[hull.kind]) - RADIUS)
	var room := RADIUS + overhang
	var side := hull.offset
	var old_scrape := hull.scraping
	var touching := false
	if side < room - left or side > right_width - room:
		var sign_in := 1.0 if side < room - left else -1.0
		var depth := room - left - side if sign_in > 0.0 else side - right_width + room
		touching = true
		var wall := seg.quay and sign_in > 0.0
		var normal := seg.right * sign_in
		if not wall and -hull.vel.dot(normal) > 10.0:
			for turn: Array in data["hairpins"]:
				if hull.s >= float(turn[0]) and hull.s < float(turn[1]):
					hull.drive_cut = HARD_BOOM_CUT
					break
		_hit(hull, normal, depth, false, wall, old_scrape)
	for pier in seg.obstacles:
		# Guard all three discs of the hull's capsule against each surveyed pier footprint.
		for reach: float in [-1.0, 0.0, 1.0]:
			var p := hull.pos + hull.forward() * float(reach) * (float(HALF_LENGTH[hull.kind]) - RADIUS)
			var delta := p - Vector2(pier.x, pier.y)
			var contact := pier.z + RADIUS
			if delta.length_squared() < contact * contact:
				touching = true
				_hit(hull, delta.normalized() if delta != Vector2.ZERO else -seg.dir, contact - delta.length(), true, false, old_scrape)
	for rect in seg.boxes:
		var u := Vector2(rect[2], rect[3])
		var v := Vector2(-u.y, u.x)
		for reach: float in [-1.0, 0.0, 1.0]:
			var p := hull.pos + hull.forward() * float(reach) * (float(HALF_LENGTH[hull.kind]) - RADIUS)
			var d := p - Vector2(rect[0], rect[1])
			var local := Vector2(d.dot(u), d.dot(v))
			var ext := Vector2(rect[4], rect[5]) + Vector2.ONE * RADIUS
			var room_x := ext.x - absf(local.x)
			var room_y := ext.y - absf(local.y)
			if room_x > 0.0 and room_y > 0.0:
				touching = true
				var normal := u * (-1.0 if local.x < 0.0 else 1.0) if room_x < room_y else v * (-1.0 if local.y < 0.0 else 1.0)
				_hit(hull, normal, minf(room_x, room_y), rect[6] > 0.0, rect[6] == 0.0, old_scrape)
	hull.scraping = touching or (old_scrape and (side < room - left + 0.12 or side > right_width - room - 0.12))


func _hit(hull: Hull, normal: Vector2, depth: float, solid: bool, quay: bool, rubbing: bool) -> void:
	hull.touched = true
	hull.pos += normal * (depth + 0.003)
	var incoming := -hull.vel.dot(normal)
	if incoming <= 0.0:
		return
	var speed := hull.vel.length()
	hull.vel += normal * incoming
	if solid or (not quay and incoming > 10.0):
		hull.vel = hull.vel.limit_length(speed * 0.45)
		if not rubbing:
			hull.impacts += 1
		if not quay and slow_water(hull.s, hull.offset):
			hull.wash = 2.18
	elif not rubbing:
		hull.vel *= 0.92
	else:
		hull.vel *= 0.994


## Solve the deepest circle contact first. Head-on boats separate sideways so a hit
## never cancels their throttle. The positional correction takes effect this step.
func _touches(apply_impulse := true) -> bool:
	var touched := false
	for a in boats.size():
		for b in range(a + 1, boats.size()):
			var one := boats[a]
			var two := boats[b]
			if one.recovering > 0.0 or two.recovering > 0.0 or one.pos.distance_squared_to(two.pos) > 7.6 * 7.6:
				continue
			var side := Vector2(-one.forward().y, one.forward().x)
			var head_on := one.forward().dot(two.forward()) < -0.5 and one.vel.distance_squared_to(two.vel) > 40.0 * 40.0
			if (two.pos - one.pos).dot(side) < 0.0:
				side = -side
			var contact := _contact(one, two, side, head_on)
			if contact == Vector2.ZERO:
				continue
			touched = true
			var normal := contact.normalized()
			if apply_impulse:
				var closing := maxf(0.0, (one.vel - two.vel).dot(normal))
				var impulse := normal * minf(closing * 0.30, 2.0)
				one.vel = (one.vel - impulse).limit_length(TOP + BOOST)
				two.vel = (two.vel + impulse).limit_length(TOP + BOOST)
				one.bump += 1
				two.bump += 1
				if closing > 9.0 or head_on:
					one.impacts += 1
					two.impacts += 1
			for pass_index in 4:
				if contact.length_squared() < 0.000001:
					break
				one.pos -= contact * 0.5
				two.pos += contact * 0.5
				contact = _contact(one, two, side, head_on)
	return touched


func _contact(one: Hull, two: Hull, side: Vector2, head_on: bool) -> Vector2:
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
			var normal := delta / distance if distance > 0.001 else side
			if head_on:
				var width := delta.dot(side)
				depth = sqrt(maxf(0.0, reach * reach - (distance_squared - width * width))) - width
				normal = side
			if depth > deepest:
				deepest = depth
				correction = normal * (depth + 0.004)
	return correction


func overlap(one: Hull, two: Hull) -> float:
	return maxf(0.0, _contact(one, two, Vector2.RIGHT, false).length() - 0.004)


func _jump(hull: Hull, duration: float, lift: float, clean: bool, launch := 0.0) -> void:
	hull.air = duration
	hull.air_total = duration
	hull.air_lift = lift
	hull.launch_height = launch
	if clean:
		hull.energy = minf(200.0, hull.energy + 50.0)


## The wooden deck rises over its last nine metres. The launch plane is at the lip.
func ramp_height(hull: Hull) -> float:
	if hull.jetty or hull.air > 0.0:
		return 0.0
	var delta := hull.pos - Vector2(_jetty.x, _jetty.y)
	var forward := Vector2(_jetty.z, _jetty.w)
	var along := delta.dot(forward)
	return clampf((along + 3.0) * 0.16, 0.0, 1.12) * float(along < 4.8 and absf(forward.cross(delta)) < 2.7)


func _features(hull: Hull) -> void:
	if hull.scraping:
		hull.wake_time = 0.0
		return
	for i: int in data["gaps"].size():
		var gap: Array = data["gaps"][i]
		var in_gap := absf(hull.s - float(gap[1])) < 1.4 and absf(hull.offset - float(gap[2])) < float(gap[3]) * 0.5 - RADIUS
		var plane := i != 2 or hull.vel.length() >= 25.0
		if in_gap and not plane:
			hull.vel *= 0.96
		if in_gap and plane and (hull.gap_bits & (1 << i)) == 0:
			hull.energy = minf(200.0, hull.energy + 50.0)
			hull.gap_bits |= 1 << i
			hull.gap_count += 1
	if hull.air > 0.0 or hull.vel.length() < 21.0:
		return
	var straight := hull.forward().dot(direction(hull.s)) > 0.94
	if straight and ramp_height(hull) >= 1.06:
		hull.jetty = true
		_jump(hull, 0.9, 1.52, true, 1.06)
		return
	for i in waves.marks.size():
		if (hull.crest_bits & (1 << i)) == 0 and waves.crest_factor(hull.pos, waves.crest_mark(i, time)) > 0.53:
			hull.crest_bits |= 1 << i
			var aligned := straight and (hull.kind != 2 or _rng.randf() > 0.23)
			_jump(hull, 0.6, 0.55 if aligned else 0.25, aligned)
			if not aligned:
				hull.vel *= 0.91
				hull.yaw += 0.19 * (-1.0 if hull.offset > 0.0 else 1.0)
			break
	var white := false
	for leader in boats:
		if leader == hull:
			continue
		var behind := leader.pos - hull.pos
		var back := behind.dot(leader.forward())
		if back > 5.0 and back < 26.0 and absf(behind.cross(leader.forward())) < lerpf(2.0, 5.0, back / 26.0):
			white = true
			break
	hull.wake_time = hull.wake_time + STEP if white else 0.0
	if hull.wake_time >= 0.65:
		hull.energy = minf(200.0, hull.energy + 25.0)
		hull.wake_time = 0.0
	if hull.kind != 3 and waves.tub_factor(hull.pos) > 0.64 and hull.vel.length() > 32.0 and hull.air == 0.0:
		_jump(hull, 0.47, 0.47, false)


## A hairpin taken without touching its boom, a wall or a pier fills half a bottle. Rubbing
## against another boat doesn't spoil it: the player can't choose where a rival leans.
func _clean_turn(hull: Hull) -> void:
	if hull.turn == -1 and hull.finish_time == 0.0 and hull.recovering == 0.0:
		for i in data["hairpins"].size():
			var entry := float(data["hairpins"][i][0])
			var lap := floori((hull.progress - entry) / length)
			if lap > hull.rewarded_turns[i] and hull.before_step < entry + lap * length:
				hull.turn = i
				hull.turn_lap = lap
				hull.turn_clear = true
				break
	if hull.turn == -1:
		return
	var bend: Array = data["hairpins"][hull.turn]
	var lap_start := hull.turn_lap * length
	if hull.progress < lap_start + float(bend[0]) or hull.recovering > 0.0:
		hull.turn = -1
		return
	hull.turn_clear = hull.turn_clear and not hull.touched
	if hull.progress >= lap_start + float(bend[1]) + CLEAN_TURN_EXIT:
		if hull.turn_clear:
			hull.rewarded_turns[hull.turn] = hull.turn_lap
			hull.clean_turns += 1
			hull.energy = minf(200.0, hull.energy + 50.0)
		hull.turn = -1


func _race(hull: Hull) -> void:
	if hull.finish_time > 0.0 or hull.recovering > 0.0:
		return
	var along := direction(hull.s)
	var forward_speed := hull.vel.dot(along)
	hull.stuck = hull.stuck + STEP if hull.vel.length() < 2.0 and time > 2.0 else 0.0
	hull.backwards = hull.backwards + STEP if forward_speed < -0.1 else 0.0
	var width := widths(hull.s)
	var room := RADIUS + absf(hull.forward().cross(along)) * (float(HALF_LENGTH[hull.kind]) - RADIUS)
	if not hull.scraping and not hull.touched and forward_speed > 0.1 and hull.forward().dot(along) > 0.0 \
			and hull.offset >= room - width.x and hull.offset <= width.y - room:
		hull.clean = hull.progress
	if hull.recovering == 0.0 and (hull.stuck >= 1.2 or hull.backwards >= 3.0):
		recover(hull)
	if hull.progress < (hull.laps.size() + 1) * length:
		return
	hull.laps.append(time - hull.lap_clock)
	hull.lap_clock = time
	hull.gap_bits = 0
	hull.crest_bits = 0
	hull.jetty = false
	if hull.laps.size() >= laps_to_run:
		_finishers += 1
		hull.place = _finishers
		hull.finish_time = time


## The pause card and the automatic rules use the same last clean position and reset interval.
func recover(hull: Hull) -> void:
	if hull.recovering > 0.0:
		return
	hull.stuck = 0.0
	hull.backwards = 0.0
	hull.recovering = 1.5
	hull.burning = 0.0
	hull.arch_run = 0.0
	hull.wash = 0.0
	hull.drive_cut = 0.0
	hull.turn = -1
	hull.resets += 1
	var at := clampf(hull.clean, hull.progress - RECOVERY_LIMIT, hull.progress)
	hull.clean = at
	hull.progress = at
	hull.s = fposmod(at, length)
	hull.offset = _free_offset(hull, at)
	hull.pos = point(at, hull.offset)
	hull.segment = index_at(at)
	hull.yaw = angle(direction(at))
	hull.vel = Vector2.ZERO
	hull.air = 0.0
	hull.scraping = false


## The middle of the lane, or the nearest place beside it when another boat is already there: two
## hulls put back together must not end up inside each other.
func _free_offset(hull: Hull, at: float) -> float:
	var width := widths(at)
	var side := Vector2(-direction(at).y, direction(at).x)
	for offset: float in [0.0, 4.0, -4.0, 8.0, -8.0]:
		if offset < 2.5 - width.x or offset > width.y - 2.5:
			continue
		var free := true
		for other in boats:
			if other == hull:
				continue
			var apart := other.pos - point(at, offset)
			if absf(apart.dot(side)) < 3.4 and absf(apart.cross(side)) < 7.6:
				free = false
		if free:
			return offset
	return 0.0


func place(hull: Hull) -> int:
	if hull.finish_time > 0.0:
		return hull.place
	var rank := 1
	for other in boats:
		if other != hull and (other.finish_time > 0.0 or other.progress > hull.progress):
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
	var near := false
	for i in range(1, boats.size()):
		if player.pos.distance_squared_to(boats[i].pos) <= 1600.0:
			near = true
			break
	player.near_time += STEP if near else 0.0
	var deciding := _curves[index_at(player.s)] > 0.008
	for mark: float in data["decisions"]:
		if absf(wrapf(player.s - mark, -length * 0.5, length * 0.5)) < 32.0:
			deciding = true
			break
	player.quiet = 0.0 if deciding else player.quiet + STEP
	player.longest_quiet = maxf(player.quiet, player.longest_quiet)


## The bot only chooses an aim point, gas and brake. The beginner sees the same controls 18
## steps late and chooses the easy spans. The full-gas driver keeps the wheel and leaves the brake.
func pilot(hull: Hull, style: String, pace := 1.0) -> Vector3:
	var speed := hull.vel.length()
	var beginner := style == "beginner"
	var ahead := clampf(speed * (0.56 if beginner else 0.36), 14.0 if beginner else 7.0, 25.0 if beginner else 17.0)
	if hull.kind == 1:
		ahead = clampf(speed * 0.47, 8.0, 22.0)
	if style == "full":
		ahead = clampf(speed * 0.4, 7.0, 23.0)
	if style == "careful" or style == "simple":
		ahead = clampf(speed * 0.4, 7.0, 23.0)
	var aim_s := hull.s + ahead
	var target_offset := 0.0
	if style == "rival":
		target_offset = [0.0, -1.4, 2.7, 5.5][hull.kind] + 1.7 * sin(aim_s * 0.013 + hull.kind * 1.3)
		if hull.kind == 1:
			target_offset += 3.4 * smoothstep(820.0, 920.0, aim_s) * (1.0 - smoothstep(1490.0, 1600.0, aim_s))
		if hull.kind == 2:
			target_offset += 2.1 * sin(aim_s * 0.024) * smoothstep(875.0, 985.0, aim_s)
	elif style == "beginner":
		target_offset = 0.65 * sin(aim_s * 0.016)
	elif style == "outside":
		target_offset = 5.5
	for gap: Array in data["gaps"]:
		var to_gap := wrapf(float(gap[1]) - aim_s, -length * 0.5, length * 0.5)
		var tight: bool = style == "gaps" or (gap[0] == "tram" and style == "careful")
		var line := float(gap[2]) if tight else 0.0
		if gap[0] == "tram" and style == "outside":
			line = 16.5
		if gap[0] == "sand" and not tight:
			continue
		var weight := 1.0 - smoothstep(19.0, 80.0 if gap[0] == "tram" else 62.0, absf(to_gap))
		target_offset = lerpf(target_offset, line, weight)

	if beginner or hull.kind > 0 or style == "careful":
		for i in 2:
			var bend: Array = data["hairpins"][i]
			var bend_line: float = [0.72, 0.0, 0.4, 0.1][hull.kind]
			if hull.kind == 1 and i == 1:
				bend_line = -3.0
			if hull.kind == 0:
				bend_line = 3.0 if beginner else 0.72
			var distance := absf(wrapf(aim_s - (float(bend[0]) + float(bend[1])) * 0.5, -length * 0.5, length * 0.5))
			var weight := 1.0 - smoothstep(18.0, 57.0, distance)
			target_offset = lerpf(target_offset, bend_line, weight)
	if hull.kind > 0:
		target_offset = _give_room(hull, target_offset)
	var aim := (point(aim_s, target_offset) - hull.pos).normalized()
	var error := wrapf(angle(aim) - hull.yaw, -PI, PI)
	var steer := clampf(error * (1.45 if beginner else 3.4), -1.0, 1.0)
	if style == "full":
		return Vector3(steer, 0.0, 1.0)
	if style == "simple":
		for i in _brake_boards.size():
			var bend: Array = data["hairpins"][i]
			if hull.s >= _brake_boards[i] and hull.s < float(bend[1]) - 7.0:
				var to_turn := maxf(0.0, float(bend[0]) + 12.0 - hull.s)
				var corner := sqrt(GRIP * float(bend[2]) + 2.0 * 9.0 * to_turn)
				return Vector3(steer, float(speed > corner), 1.0)
		return Vector3(steer, 0.0, 1.0)
	var target := (TOP + (BOOST if hull.burning > 0.0 else 2.2 * smoothstep(0.0, 0.35, hull.arch_run))) * pace
	var planning_brake := 13.8 if beginner else 14.0
	var corner_grip := 23.5 if beginner else (20.5 if hull.kind == 3 else 24.0)
	if hull.kind == 1:
		var rail: Array = data["hairpins"][1]
		var approach := smoothstep(float(rail[0]) - 140.0, float(rail[0]) - 55.0, hull.s)
		planning_brake = lerpf(12.5, 10.4, approach)
		corner_grip = lerpf(23.5, 18.3, approach)
	for scan in range(0, 89, 8):
		var index := index_at(hull.s + scan + (11.0 if beginner else 1.0))
		var curve := maxf(_curves[index], 0.001)
		var corner := sqrt(corner_grip / curve)
		target = minf(target, sqrt(corner * corner + 2.0 * planning_brake * float(scan)))
	var tight_fork := style == "gaps" and absf(hull.s - float(data["gaps"][1][1])) < 62.0
	if tight_fork:
		target = minf(target, 25.0)
	if style == "outside" and absf(hull.s - float(data["gaps"][0][1])) < 77.0:
		target = minf(target, 26.0)
	var brake := speed > target + 0.4
	var controls := Vector3(steer, float(brake), 1.0)
	if beginner:
		var slot := int(roundf(time / STEP)) % hull.reaction_queue.size()
		var delayed := hull.reaction_queue[slot]
		hull.reaction_queue[slot] = controls
		return delayed
	return controls


## A rival alongside or just behind the player keeps a boat's width away, on the side it is already
## on, so a duel is door to door but nobody gets shoved into the boom.
func _give_room(hull: Hull, line: float) -> float:
	var player := boats[0]
	var gap := hull.progress - player.progress
	if gap < -ROOM_BEHIND or gap > ROOM_AHEAD or player.finish_time > 0.0:
		return line
	# In a hairpin every boat needs its own line, or the inside one is sent into the boom.
	for bend: Array in data["hairpins"]:
		if hull.s > float(bend[0]) - 40.0 and hull.s < float(bend[1]):
			return line
	var side := 1.0 if hull.offset >= player.offset else -1.0
	var width := widths(hull.s)
	var clear := player.offset + side * ROOM_BESIDE
	clear = clampf(clear, maxf(2.5 - width.x, -7.0), minf(width.y - 2.5, 7.0))
	clear = maxf(line, clear) if side > 0.0 else minf(line, clear)
	# Never into something moored in the lane: there its own line is the one that gets past, and a
	# boat already level with the other side of it stays on that side.
	for spot in _moored:
		if hull.s > spot.x - 60.0 and hull.s < spot.x + 16.0 and absf(clear - spot.y) < spot.z:
			var here := hull.offset - spot.y
			if absf(here) >= spot.z and here * (line - spot.y) < 0.0:
				return spot.y + signf(here) * (spot.z + 0.6)
			return line
	return clear


func _pilot_boost(hull: Hull, input: Vector3) -> bool:
	var simple := hull.kind == 0 and driver == "simple"
	if hull.burning > 0.0 or hull.energy < 100.0 or (not simple and time < hull.next_boost) or hull.scraping or absf(hull.offset) > 6.0 or input.y > 0.0:
		return false
	if hull.kind == 1:
		var player := boats[0]
		var gap := hull.progress - player.progress
		var on_plane := hull.s >= 878.0 and hull.s <= 1490.0
		var off_rail := hull.s > 22.0 and hull.s < 160.0 and not hull.laps.is_empty() and gap < -4.0
		if absf(hull.offset) > 3.5 or hull.forward().dot(direction(hull.s)) < 0.992:
			return false
		if on_plane and gap > 10.0 and player.burning == 0.0 and hull.energy < 200.0:
			return false
		if not on_plane and not off_rail and hull.progress < length * laps_to_run - 310.0 and hull.energy < 200.0:
			return false
	var horizon := 144 if hull.kind == 0 and driver == "careful" else 120
	var straight := 0.009 if hull.kind == 0 and driver == "careful" else 0.011
	for scan in range(0, horizon + 1, 12):
		if _curves[index_at(hull.s + scan)] > straight:
			return false
	hull.next_boost = time + (20.0 if hull.kind == 2 else 12.0)
	return true
