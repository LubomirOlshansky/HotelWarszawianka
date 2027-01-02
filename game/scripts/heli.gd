extends Node3D
## Arcade rescue helicopter: steers by heading, holds a height
## above the ground, banks into turns, and treats buildings as solid by reading
## the city's roof-height grid (no physics queries).
##
## The position is the bottom of the skids: resting on a surface keeps the cabin
## about 1.5 m above it, and the skids never go below the ground, a bridge deck
## or a roof. When the city's lights are on (`lights`, set by the game) a red
## beacon and a white strobe blink, and a searchlight throws a pool on the ground.
##
## Two bodies on the same skids, the same rotor height and the same rope: the boxes below on Low and
## Medium, heli_body.gd's on High and above (`dress`).

const Models := preload("res://scripts/models.gd")
const HeliBody := preload("res://scripts/heli_body.gd")

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

## Emitted when a landing asked for with `landing = true` touches down.
signal landed

const MAX_SPEED := 50.0      # m/s, 180 km/h (build 20 plan: was 35, barely past the car's 30; B20-22 straight flight dull)
const CRUISE := 45.0         # default height above the ground, metres
const MAX_HEIGHT := 360.0    # above the ground; Varso's spire tops out at 310 m
## The height cap (GAMEPLAY_PLAN 3.1, 2026-11-03): over most of the city the helicopter tops out
## at OPEN_CEILING, so the view stays on the city instead of the map's edge and the sky past it;
## near a tall building it may climb to that roof plus ROOF_CLEAR (Varso's spire: MAX_HEIGHT).
## The roofs are read CEILING_REACH m round the helicopter (`tallest_near`) every CEILING_EVERY s.
const OPEN_CEILING := 220.0
const ROOF_CLEAR := 60.0
const CEILING_REACH := 140.0
const CEILING_EVERY := 0.25
const CLIMB_RATE := 12.0     # m/s the wanted height moves while climb is held
const RADIUS := 3.0          # footprint tested against roofs (the fuselage, not the blade tips)
const STEP := 0.6            # a ledge this low is flown up onto instead of blocking
const PAD := 12.0            # metres kept from the map's edge
## See-through parts draw after the post-process quad: it repaints the screen from
## a copy taken before the transparent pass, which would wipe them out.
const AFTER_POST := 1

## Player steering in stick axes (x right, y down). Scripted flights set `input_dir` in world space.
const MAX_YAW_RATE := TAU * 80.0 / 360.0  # rad/s
const YAW_EASE := 0.15                    # seconds to ease into a turn
const REVERSE_SHARE := 0.2                # 10 m/s at full back stick without a load
const REVERSE_AT := 0.5                   # m/s forward before reverse engages
var yaw_rate := 0.0                       # rad/s, positive to the left
var _stick := Vector2.ZERO
var _thumb := Vector2.ZERO  # the last steer(): a guided flight reads it on every physics step
var _world_input := Vector3.ZERO
var input_dir: Vector3:
	get:
		if _stick.y == 0.0:
			return _world_input
		var forward := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
		if _stick.y < 0.0:
			return forward * -_stick.y
		return Vector3.ZERO if vel.dot(forward) > REVERSE_AT else forward * (-_stick.y * REVERSE_SHARE)
	set(direction):
		_world_input = direction
		_stick = Vector2.ZERO
		yaw_rate = 0.0
## -1..1 to sink or climb.
var climb := 0.0
## Fly straight down to whatever is below and emit `landed`.
var landing := false
## A car hangs under it on the sling (ev_tow.gd, 0..1): top speed LOAD_SLOW and the easing
## LOAD_EASE lower, so the load swings less and the machine feels its weight.
var sling := 0.0
const LOAD_SLOW := 0.45  # build 20: 50 m/s × 0.55 = 27.5 m/s loaded, about the old 26 (the car swung past 0.9 rad)
const LOAD_EASE := 0.5
## The switch, both ways (F, 2026-12-03: "make the change car-heli faster"). The climb and the
## sink used to chase a target with a proportional step, so both ended in a slow exponential tail
## (4.8 s down, 3.2 s up). Now: the take-off climbs at LAUNCH_CLIMB
## until it is within LAUNCH_DONE of the wanted height; the landing sinks at up to LAND_SINK, flares
## to LAND_TOUCH over the last metres (the skids still meet the ground softly), and sheds its
## sideways speed at LAND_BRAKE instead of the cruise's 1.3. The wanted velocities only: the
## per-frame work is unchanged.
const LAUNCH_CLIMB := 26.0    # m/s, the take-off's most (normal climbs keep 13)
const LAUNCH_DONE := 3.0      # m: the take-off ends this far under the wanted height
const LAND_SINK := 26       # m/s, the landing's fastest sink
const LAND_TOUCH := 2.5       # m/s, the sink at the skids' touch
const LAND_FLARE := 0.65       # 1/s: sink = LAND_TOUCH + height over the roof * LAND_FLARE
const LAND_BRAKE := 3.0       # 1/s, how fast a landing sheds its sideways speed

## Easy flying (F, 2026-12-07: "people say it's hard to go with the heli"; ADR-0026). Before, the
## cruise height (45 m) was under every tower in the centre and a roof taller than the skids
## stopped the helicopter dead until the player found the climb pad (PT-70); and it braked as
## slowly as it sped up (1.3/s: 26 m and 3.3 s to stop from full speed, past every pad).
## The lift: every LIFT_EVERY s the roof grid is read along the current and requested velocity,
## from under it to LOOK_T s ahead (at most LOOK_MAX m), every LOOK_STEP m, LOOK_PAD m wider
## than the fuselage; the tallest top plus LIFT_CLEAR (plus LIFT_ROPE with a car on the sling)
## becomes a floor the height may not go under, held LIFT_HOLD s after the last tall read so a row
## of towers doesn't bob it. The player's own height (`alt_target`) is untouched, so past the tower
## it comes back down. It climbs up to LIFT_CLIMB m/s for a lift, and if even that can't clear the
## roof in time it slows to at least LIFT_SLOWEST of top speed, capped by the pilot's input.
## Off while landing, under LIFT_MOVING m/s (hovering and the small moves by a pickup; a push
## into a wall still lifts over it), and, while the player sinks on
## purpose, for roofs lower than the skids (a rescue roof is still reachable).
const LIFT_EVERY := 0.1
const LOOK_T := 4.5
const LOOK_MAX := 150.0
const LOOK_STEP := 6.0
const LOOK_PAD := 2.0
const LIFT_CLEAR := 8.0
const LIFT_ROPE := 12.0       # the rope (ev_tow.gd ROPE 10 m) and the car's height under the hook
const LIFT_HOLD := 1.0
const LIFT_CLIMB := 26.0      # m/s, as the take-off
const LIFT_SLOWEST := 0.2
const LIFT_MOVING := 8.0
## Speeding up eases at EASE_GO, braking, turning and letting go at EASE_BRAKE (1/s): ~11 m to stop
## from the old 35 m/s top, ~14 m from build 20's 50 (3.2 before it, 15 m).
const EASE_GO := 1.6
const EASE_BRAKE := 3.6

## The world, set by the game: ground or bridge deck under a point, and the top of
## anything (ground, deck, roof) within a radius of a point.
var ground_height: Callable = func(_x: float, _z: float) -> float: return 0.0
var top_height: Callable = func(_x: float, _z: float, _r: float) -> float: return 0.0
## The tallest roof in the square of a reach round a point (map_builder.gd `tallest_near`).
var tallest_near: Callable = func(_x: float, _z: float, _r: float) -> float: return 0.0
var bounds := Rect2(-1000, -1000, 2000, 2000)
## Map north (the L-shaped map, 2026-10-31): the corners of `bounds` that are not map, each grown
## by the 12 m pad (map_builder.gd `in_map(p, -PAD)` is false inside them); the game sets them
## (`set_map`). The clamp slides along their sides, so the helicopter can't fly over the empty
## north-east corner.
var keep_out: Array[Rect2] = []

## Horizontal velocity.
var vel := Vector3.ZERO
var vy := 0.0
## Rising from `place` (a take-off) until near the wanted height.
var _launching := false
## The height above the ground the helicopter holds; climb moves it.
var alt_target := CRUISE
## Skids above whatever is under the helicopter, and that surface's height.
var height_above := 0.0
var surface := 0.0
## Skids above the ground (not a roof): the camera frames by this, so it doesn't jump at a roof's edge.
var above_ground := 0.0
## The highest the helicopter may hold here (above the ground): see OPEN_CEILING.
var ceiling := MAX_HEIGHT
var _ceiling_wait := 0.0
## True on a frame where a building stopped the helicopter.
var blocked := false
## True on a frame where the lift slowed it for a tower by itself (sling.gd: that swing is not the pilot's).
var held_back := false
## False: no lift at all, the roofs stop it as before ADR-0026 (check_landmarks.gd flies at each
## site to prove its roof grid is solid; the lift would carry it over and prove nothing).
var auto_lift := true
## The lift's floor (world y, -INF: none), how long it is held yet, and the clock of its reads.
var lift_y := -INF
var _lift_hold := 0.0
var _lift_wait := 0.0
## How far along the requested course the last read met a roof above the skids (m, INF if clear).
var _lift_hit := INF

## 0..1, how far the city's lights are on; the game sets it every frame.
var lights := 0.0
## A promo shot's helicopter (main.gd --promo-heli) flies itself towards this point (x, z) at
## auto_share of top speed and hovers there; INF: steered by the game's input as usual.
var auto_to := Vector2.INF
var auto_share := 0.6
## A guided flight (first_flight.gd): (stick, dt) -> the wanted direction in the world, asked at the top
## of every step in place of the player's own; the player's ▲ ▼ do nothing under it.
var guide: Callable
## False: no searchlight beam or pool at night (the promo helicopter, F 2026-11-21: only its
## beacon and strobe as it approaches).
var searchlight := true
## Steady night lights (add_nav_lights): the promo helicopter's position lights and lit cockpit.
var _nav: Array[StandardMaterial3D] = []


## The promo helicopter (F 2026-11-21): red and green position lights on the sides, a white one on
## the tail and a warm lit cockpit, steady at night, so it reads in a wide night frame without a
## searchlight.
func add_nav_lights() -> void:
	_nav.append(_glow_box(Vector3(0.35, 0.22, 0.35), Vector3(-1.15, 0.1, 0.2), Color("#ff3020")))
	_nav.append(_glow_box(Vector3(0.35, 0.22, 0.35), Vector3(1.15, 0.1, 0.2), Color("#2aff6a")))
	_nav.append(_glow_box(Vector3(0.3, 0.3, 0.3), Vector3(0, 1.0, 7.5) if rich else Vector3(0, 1.2, 7.0), Color("#f4f6ff")))
	if not rich:  # the rich body's cabin is lit by itself
		_nav.append(_glow_box(Vector3(1.3, 0.7, 0.12), Vector3(0, 0.35, -2.05), Color("#ffd690")))
var _beacon: StandardMaterial3D
var _strobe: StandardMaterial3D
var _search: MeshInstance3D
var _search_beam: MeshInstance3D
var _blink := 0.0
## The rich body's night glow as last set (-1: not yet).
var _glow := -1.0
var _blur: StandardMaterial3D
## Which body it wears (`dress`).
var rich := false
## The tilting node, and the body's parts under it (all but the beacon and the strobe).
var _body: Node3D
var _parts: Node3D
var _beacon_box: MeshInstance3D
var _strobe_box: MeshInstance3D
var _rotor: Node3D
var _tail_rotor: Node3D
var _shadow: MeshInstance3D
var _shadow_mat: StandardMaterial3D
var _acc := Vector3.ZERO
var _spin := 0.0


func _ready() -> void:
	_body = Node3D.new()
	_body.position.y = HeliBody.PIVOT
	add_child(_body)
	_shadow = _make_shadow()
	add_child(_shadow)
	_make_lights()
	dress(Models.rich_road)


## Puts on the body for the quality: the rich one on High and above. A new quality shows at the next
## take-off (`place`), never in flight, so a change of level is not a hitch in the air; the rich
## body is the cheaper one in draw calls, so a phone that drops a level gains nothing by a swap.
func dress(want_rich: bool) -> void:
	if _parts != null and want_rich == rich:
		return
	rich = want_rich
	if _parts != null:
		_parts.free()
	_parts = _make_rich_body() if rich else _make_body()
	_body.add_child(_parts)
	_beacon_box.position = HeliBody.BEACON_AT - Vector3(0.0, HeliBody.PIVOT, 0.0) if rich else BEACON_AT
	_strobe_box.position = HeliBody.STROBE_AT - Vector3(0.0, HeliBody.PIVOT, 0.0) if rich else STROBE_AT


## Puts the helicopter somewhere new without sliding there.
func place(at: Vector3, yaw: float, height_above_ground: float) -> void:
	dress(Models.rich_road)
	global_position = at
	rotation.y = yaw
	yaw_rate = 0.0
	vel = Vector3.ZERO
	_acc = Vector3.ZERO
	forget_lift()
	landing = false
	_launching = true
	alt_target = height_above_ground
	_spin = 0.6
	reset_physics_interpolation()
	_shadow.reset_physics_interpolation()


## Vertical speed and roof avoidance belong to the old site. Keep the pilot's target altitude.
func forget_lift() -> void:
	vy = 0.0
	lift_y = -INF
	_lift_hold = 0.0
	_lift_wait = 0.0
	_ceiling_wait = 0.0


func speed() -> float:
	return Vector2(vel.x, vel.z).length()


func steer(stick: Vector2) -> void:
	_stick = stick.clamp(-Vector2.ONE, Vector2.ONE)
	_thumb = _stick
	_world_input = Vector3.ZERO


## 0..1, how fast the rotor turns (it spins up after take-off): the rotor sound's pitch.
func rotor_speed() -> float:
	return _spin


func _physics_process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_step(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _step(dt: float) -> void:
	var p := global_position
	if auto_to != Vector2.INF:
		var to := auto_to - Vector2(p.x, p.z)
		input_dir = Vector3(to.x, 0.0, to.y).normalized() * auto_share if to.length() > 8.0 else Vector3.ZERO
	if guide.is_valid():
		input_dir = guide.call(_thumb, dt)
		climb = 0.0
	if landing or _stick.x == 0.0:
		yaw_rate = 0.0
	else:
		yaw_rate = lerpf(yaw_rate, -_stick.x * MAX_YAW_RATE, 1.0 - exp(-dt / YAW_EASE))
		rotation.y = wrapf(rotation.y + yaw_rate * dt, -PI, PI)
	var direction := input_dir
	var before := vel
	# A heavy machine, not a cursor: ease towards the wanted velocity.
	var top := MAX_SPEED * (1.0 - LOAD_SLOW * sling)
	var want := Vector3.ZERO if landing else direction.limit_length(1.0) * top
	_lift_step(p, want, dt)
	var asked := want.length()
	want = _lift_slow(p, want, top)
	held_back = want.length() < asked - 0.5
	var ease_rate := LAND_BRAKE if landing else _ease_rate(want)
	vel = vel.lerp(want, 1.0 - exp(-ease_rate * (1.0 - LOAD_EASE * sling) * dt))

	# Move sideways, but never into anything taller than the skids; slide along it instead.
	var nx := p.x + vel.x * dt
	var nz := p.z + vel.z * dt
	blocked = false
	if _solid(nx, nz, p.y):
		blocked = true
		if not _solid(nx, p.z, p.y):
			nz = p.z
			vel.z = 0.0
		elif not _solid(p.x, nz, p.y):
			nx = p.x
			vel.x = 0.0
		else:
			nx = p.x
			nz = p.z
			vel = Vector3.ZERO
		# Pushed into a wall it wasn't flying at (the read ahead missed it): lift over that wall.
		if auto_lift and not landing and direction != Vector3.ZERO:
			var wall: float = top_height.call(p.x + direction.x * (RADIUS + LOOK_PAD),
					p.z + direction.z * (RADIUS + LOOK_PAD), RADIUS)
			lift_y = maxf(lift_y, wall + LIFT_CLEAR + (LIFT_ROPE if sling > 0.0 else 0.0))
			_lift_hold = LIFT_HOLD
	# Vector2 is single precision: a moved axis is one the clamp changed by more than its rounding.
	var kept := clamp_to_map(Vector2(p.x, p.z), Vector2(nx, nz))
	if absf(kept.x - nx) > 1e-3:
		vel.x = 0.0
		nx = kept.x
	if absf(kept.y - nz) > 1e-3:
		vel.z = 0.0
		nz = kept.y

	# Height: the wanted height follows the ground, but never sinks below what we are
	# over, so lifting off a tall roof answers the stick at once.
	var ground: float = ground_height.call(nx, nz)
	surface = top_height.call(nx, nz, RADIUS)
	_ceiling_wait -= dt
	if _ceiling_wait <= 0.0:
		_ceiling_wait = CEILING_EVERY
		ceiling = ceiling_at(nx, nz, ground)
	# While the lift holds it over a roof, the roof doesn't become the player's own height (it
	# would never come back down); a climb asked for then starts from where it is.
	var floor_alt := surface - ground
	if lift_y > -INF:
		if climb > 0.0 and ground + alt_target < p.y:
			alt_target = p.y - ground
		floor_alt = minf(floor_alt, alt_target)
	elif auto_lift and climb >= 0.0 and floor_alt - alt_target > STEP:
		# F, build 21: "if you linger in the helicopter it keeps wanting to land". A roof above the
		# player's height under it (the lift let go of a hover over the roof it had lifted it over)
		# used to become the height itself, so it sank the lift's clearance and sat on the roof.
		# Now it hovers that clearance over it (and the rope's, with a car on the sling); ▼ still
		# sets it down on the roof, and a roof it was set down on is not lifted off again. The lift's
		# clearance, so only with the lift on: without it a low ledge under it threw it over the wall.
		alt_target = floor_alt + LIFT_CLEAR + (LIFT_ROPE if sling > 0.0 else 0.0)
	alt_target = clampf(alt_target + climb * CLIMB_RATE * dt, floor_alt, maxf(ceiling, surface - ground))
	var target_y := surface if landing else ground + alt_target
	var rise := 13.0
	if not landing and lift_y > target_y:
		target_y = minf(lift_y, ground + maxf(ceiling, surface - ground))
		rise = LIFT_CLIMB
	var want_vy := clampf((target_y - p.y) * 1.5, -11.0, rise)
	if landing:
		# Straight down fast, then a flare; no asymptote to the roof (the old tail was seconds long).
		want_vy = -clampf(LAND_TOUCH + (p.y - surface) * LAND_FLARE, LAND_TOUCH, LAND_SINK)
	elif _launching:
		if target_y - p.y < LAUNCH_DONE:
			_launching = false
		else:
			want_vy = LAUNCH_CLIMB
	vy = lerpf(vy, want_vy, 1.0 - exp(-3.0 * dt))
	var y := p.y + vy * dt
	if y < surface:
		y = surface
		vy = maxf(vy, 0.0)
	global_position = Vector3(nx, y, nz)
	height_above = y - surface
	above_ground = y - ground
	if landing and height_above < 0.05 and speed() < 1.0:
		landing = false
		alt_target = surface - ground
		landed.emit()

	_turn_and_tilt(dt, before)
	_spin = move_toward(_spin, 1.0, 0.5 * dt)
	_rotor.rotate_y(27.0 * _spin * dt)
	_tail_rotor.rotate_x(40.0 * _spin * dt)
	_update_shadow(nx, nz)
	_update_lights(dt, nx, nz)


## The ease rate towards `want`: EASE_GO while it asks for more speed the way it already flies,
## EASE_BRAKE when it asks for less or another way (braking, turning, the stick let go).
func _ease_rate(want: Vector3) -> float:
	var v := vel.length()
	if v < 1.0 or (want.length() >= v - 0.5 and vel.dot(want) > 0.9 * v * want.length()):
		return EASE_GO
	return EASE_BRAKE


## The lift's read (see LIFT_EVERY): the tallest roof along the current and requested velocity,
## from under the helicopter to LOOK_T s ahead. Sets `lift_y` or lets it go after LIFT_HOLD.
func _lift_step(p: Vector3, want: Vector3, dt: float) -> void:
	_lift_hold -= dt
	_lift_wait -= dt
	if landing or not auto_lift:
		lift_y = -INF
		_lift_hold = 0.0
		return
	if _lift_wait > 0.0:
		if _lift_hold <= 0.0:
			lift_y = -INF
		return
	_lift_wait = LIFT_EVERY
	var found := -INF
	var hang := LIFT_ROPE if sling > 0.0 else 0.0
	_lift_hit = INF
	for k in 2:
		var way: Vector3 = Vector3(vel.x, 0.0, vel.z) if k == 0 else want
		var v := way.length()
		if v < LIFT_MOVING:
			continue
		var dir := way / v
		var reach := minf(maxf(speed(), v * 0.5) * LOOK_T, LOOK_MAX)
		var d := 0.0
		while d <= reach:
			var t: float = top_height.call(p.x + dir.x * d, p.z + dir.z * d, RADIUS + LOOK_PAD)
			# Sinking on purpose: a roof under the skids is where the player means to go.
			if not (climb < 0.0 and t <= p.y + STEP):
				found = maxf(found, t)
			if k == 1 and t + hang > p.y - STEP:
				_lift_hit = minf(_lift_hit, d)
			d += LOOK_STEP
	var ground: float = ground_height.call(p.x, p.z)
	if found > ground + 1.0 and found + LIFT_CLEAR + hang > ground + alt_target:
		lift_y = found + LIFT_CLEAR + hang
		_lift_hold = LIFT_HOLD
	elif _lift_hold <= 0.0:
		lift_y = -INF


## The wanted velocity `want`, slowed so the climb to `lift_y` ends before the roof that set it:
## the distance to it over the time the climb takes, with the speed floor capped at the wanted speed.
func _lift_slow(p: Vector3, want: Vector3, top: float) -> Vector3:
	var need := lift_y - p.y
	var w := want.length()
	if need <= 1.0 or w < LIFT_MOVING or landing:
		return want
	if _lift_hit == INF:
		return want
	var dir := want / w
	var hit := _lift_hit
	var allowed := maxf(hit - RADIUS, 0.0) / (need / LIFT_CLIMB + 0.6)
	return dir * clampf(allowed, minf(LIFT_SLOWEST * top, w), w)


## Map north: the bounds and the parts outside, as `map` (map_builder.gd) has them.
func set_map(map: Node3D) -> void:
	bounds = map.bounds
	keep_out.clear()
	for o: Rect2 in map.outside:
		keep_out.append(map._outside_grown(o, -PAD))


## Map north: where a move from `from` (on the map) to `to` ends, kept PAD m inside the map's
## outline: clamped to the bounds, then out of each part left outside along the side it crossed
## last (the one its sweep enters latest), so it slides along that side; at the inner corner
## it stops on whichever side it meets and slides on, never flicking between the two. A point
## already inside a part (a teleport) goes out by the nearest inner side.
func clamp_to_map(from: Vector2, to: Vector2) -> Vector2:
	var inside := bounds.grow(-PAD)
	var n := to.clamp(inside.position, inside.end)
	for g in keep_out:
		if not (n.x > g.position.x and n.x < g.end.x and n.y > g.position.y and n.y < g.end.y):
			continue
		# Each axis: the side `from` stands beyond (none if it stands within the part's span).
		var side_x := NAN
		if from.x <= g.position.x:
			side_x = g.position.x
		elif from.x >= g.end.x:
			side_x = g.end.x
		var side_z := NAN
		if from.y <= g.position.y:
			side_z = g.position.y
		elif from.y >= g.end.y:
			side_z = g.end.y
		if is_nan(side_x) and is_nan(side_z):
			# Out by the nearest of its sides inside the map (not one on the bounds).
			var best := INF
			var out := n
			var sides: Array[Vector2] = []
			if g.position.x > inside.position.x + 0.01:
				sides.append(Vector2(g.position.x, n.y))
			if g.end.x < inside.end.x - 0.01:
				sides.append(Vector2(g.end.x, n.y))
			if g.position.y > inside.position.y + 0.01:
				sides.append(Vector2(n.x, g.position.y))
			if g.end.y < inside.end.y - 0.01:
				sides.append(Vector2(n.x, g.end.y))
			for c in sides:
				if c.distance_to(n) < best:
					best = c.distance_to(n)
					out = c
			n = out
		elif is_nan(side_z):
			n.x = side_x
		elif is_nan(side_x):
			n.y = side_z
		else:
			# Both: the side whose line the move crosses later is the one it meets.
			var tx := (side_x - from.x) / (n.x - from.x) if n.x != from.x else -INF
			var tz := (side_z - from.y) / (n.y - from.y) if n.y != from.y else -INF
			if tx >= tz:
				n.x = side_x
			else:
				n.y = side_z
	return n


## The height cap at (x, z) over the ground `ground`: OPEN_CEILING, or the tallest roof within
## CEILING_REACH plus ROOF_CLEAR, never over MAX_HEIGHT.
func ceiling_at(x: float, z: float, ground: float) -> float:
	var top: float = tallest_near.call(x, z, CEILING_REACH)
	return clampf(top - ground + ROOF_CLEAR, OPEN_CEILING, MAX_HEIGHT)


## True when the top of anything near (x, z) stands above the skids at height y.
func _solid(x: float, z: float, y: float) -> bool:
	return float(top_height.call(x, z, RADIUS)) > y + STEP


## Scripted flights ease the nose towards their world-space course at this rate (1/s).
const COURSE_GAIN := 8.0


func _turn_and_tilt(dt: float, before: Vector3) -> void:
	var resting := height_above < 0.1 and speed() < 1.0
	var face := Vector2(_world_input.x, _world_input.z)
	if face.length() > 0.05 and not resting:
		rotation.y = lerp_angle(rotation.y, atan2(-face.x, -face.y), 1.0 - exp(-COURSE_GAIN * dt))
	# Bank into the turn and dip the nose when speeding up, from the smoothed acceleration.
	_acc = _acc.lerp((vel - before) / maxf(dt, 0.001), 1.0 - exp(-6.0 * dt))
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var roll := clampf(-_acc.dot(right) * 0.045, -0.42, 0.42)
	var pitch := clampf(-vel.dot(fwd) / MAX_SPEED * 0.16 - _acc.dot(fwd) * 0.025, -0.35, 0.22)
	if resting:
		roll = 0.0
		pitch = 0.0
	_body.rotation.z = lerpf(_body.rotation.z, roll, 1.0 - exp(-5.0 * dt))
	_body.rotation.x = lerpf(_body.rotation.x, pitch, 1.0 - exp(-5.0 * dt))


## The blob shadow lies on whatever is right below: wider and fainter the higher we fly.
func _update_shadow(x: float, z: float) -> void:
	var under: float = top_height.call(x, z, 0.0)
	var h := clampf((global_position.y - under) / 150.0, 0.0, 1.0)
	var grow := 1.0 + 0.8 * h
	_shadow.global_transform = Transform3D(Basis(Vector3.UP, rotation.y) * Basis.from_scale(Vector3(2.6 * grow, 1.0, 5.6 * grow)),
			Vector3(x, under + 0.45, z))
	_shadow_mat.albedo_color.a = lerpf(0.6, 0.36, h)


## The boxes' beacon and strobe, from the pivot (the rich body's are in heli_body.gd).
const BEACON_AT := Vector3(0, 2.26, 6.75)
const STROBE_AT := Vector3(0, -0.82, 0.6)


## Beacon (red, on the fin), strobe (white, under the belly) and the searchlight:
## a pool on whatever is below, a little ahead, and a faint beam down to it.
func _make_lights() -> void:
	_beacon = _glow_box(Vector3(0.22, 0.16, 0.22), BEACON_AT, Color("#ff2a1c"))
	_beacon_box = _body.get_child(-1)
	_strobe = _glow_box(Vector3(0.2, 0.08, 0.2), STROBE_AT, Color("#f4f6ff"))
	_strobe_box = _body.get_child(-1)
	var glow := load("res://scripts/models.gd").glow_material() as ShaderMaterial
	_search = MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 20
	for i in n:
		for v in [[Vector3.ZERO, 0.55], [Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)), 0.0],
				[Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n)), 0.0]]:
			st.set_color(Color(1.0, 0.95, 0.82, v[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	_search.mesh = st.commit()
	_search.material_override = glow.duplicate()
	_search.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_search.top_level = true
	_search.visible = false
	add_child(_search)
	# The beam: a cone from the apex (origin) down to a unit circle at y = -1.
	_search_beam = MeshInstance3D.new()
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		for v in [[Vector3.ZERO, 0.16], [Vector3(cos(TAU * i / n), -1, sin(TAU * i / n)), 0.03],
				[Vector3(cos(TAU * (i + 1) / n), -1, sin(TAU * (i + 1) / n)), 0.03]]:
			st.set_color(Color(1.0, 0.95, 0.85, v[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	_search_beam.mesh = st.commit()
	var beam_mat := glow.duplicate() as ShaderMaterial
	beam_mat.set_shader_parameter("lift", 0.0)
	_search_beam.material_override = beam_mat
	_search_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_search_beam.top_level = true
	_search_beam.visible = false
	add_child(_search_beam)


func _glow_box(size: Vector3, pos: Vector3, colour: Color) -> StandardMaterial3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour.darkened(0.5)
	mat.emission_enabled = true
	mat.emission = colour
	mat.emission_energy_multiplier = 0.0
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	_body.add_child(mi)
	return mat


## Blinks the beacon and strobe and lays the searchlight on the ground at night.
func _update_lights(dt: float, x: float, z: float) -> void:
	var night := lights > 0.001
	_search.visible = night and searchlight
	_search_beam.visible = night and searchlight
	if rich and _glow != lights:
		_glow = lights
		HeliBody.material().emission_energy_multiplier = lights
		# The sweep is unshaded: dimmed with the day, or its pale rim would shine at night.
		_blur.albedo_color = Color.WHITE.lerp(Color(0.35, 0.36, 0.45, 0.7), lights)
	for m: StandardMaterial3D in _nav:
		m.emission_energy_multiplier = 4.0 if night else 0.0
	if not night:
		_beacon.emission_energy_multiplier = 0.0
		_strobe.emission_energy_multiplier = 0.0
		return
	_blink = fmod(_blink + dt, 1.2)
	_beacon.emission_energy_multiplier = 5.0 if _blink < 0.5 else 0.0
	_strobe.emission_energy_multiplier = 8.0 if fmod(_blink, 0.6) < 0.06 else 0.0
	if not searchlight:
		return
	var ahead := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var px := x + ahead.x * 7.0
	var pz := z + ahead.z * 7.0
	var under: float = top_height.call(px, pz, 0.0)
	var drop := maxf(global_position.y + 0.6 - under, 0.5)
	var r := clampf(3.0 + drop * 0.12, 3.0, 14.0)
	_search.global_transform = Transform3D(Basis.from_scale(Vector3(r, 1.0, r * 1.15)), Vector3(px, under + 0.4, pz))
	# Fades with height: high up, the beam spreads thin.
	var strength := clampf(1.4 - drop / 120.0, 0.35, 1.2)
	(_search.material_override as ShaderMaterial).set_shader_parameter("strength", strength)
	var apex := global_position + Vector3(0, 0.9, 0) + ahead * 1.6
	var foot := Vector3(px, under + 0.4, pz)
	var down := foot - apex
	var side := down.cross(Vector3.UP if absf(down.normalized().y) < 0.99 else Vector3.RIGHT).normalized() * r * 0.8
	var front := side.cross(down).normalized() * r * 0.8
	_search_beam.global_transform = Transform3D(Basis(side, -down, front), apex)


func _make_shadow() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 16
	for i in n:
		# Clockwise seen from above (Godot's front faces), so the disc faces up.
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(cos(TAU * i / n), 0.0, sin(TAU * i / n)))
		st.add_vertex(Vector3(cos(TAU * (i + 1) / n), 0.0, sin(TAU * (i + 1) / n)))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	_shadow_mat = StandardMaterial3D.new()
	_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shadow_mat.albedo_color = Color(0.05, 0.05, 0.08, 0.6)
	_shadow_mat.render_priority = AFTER_POST
	mi.material_override = _shadow_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Placed in world space, so it doesn't lean with the helicopter.
	mi.top_level = true
	return mi


## The rich body's four pieces (heli_body.gd): hull, blades, their sweep and the tail fan.
func _make_rich_body() -> Node3D:
	var root := Node3D.new()
	var o := Vector3(0.0, -HeliBody.PIVOT, 0.0)
	var meshes := HeliBody.meshes()
	_part(root, meshes[0], HeliBody.material())
	_rotor = _part(root, meshes[1], HeliBody.material())
	_rotor.position = o + HeliBody.ROTOR_AT
	_tail_rotor = _part(root, meshes[2], HeliBody.material())
	_tail_rotor.position = o + HeliBody.FAN_AT
	var blur := _blur_material()
	_blur = blur
	_glow = -1.0
	blur.albedo_color = Color.WHITE
	blur.vertex_color_use_as_albedo = true
	blur.vertex_color_is_srgb = true
	blur.cull_mode = BaseMaterial3D.CULL_DISABLED
	var disc := _part(root, HeliBody.disc_mesh(), blur)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.position = o + HeliBody.ROTOR_AT + Vector3(0.0, 0.03, 0.0)
	return root


func _part(parent: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	return mi


## The see-through material of the blades' sweep.
func _blur_material() -> StandardMaterial3D:
	var blur := StandardMaterial3D.new()
	blur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blur.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blur.albedo_color = Color(0.16, 0.17, 0.19, 0.16)
	blur.render_priority = AFTER_POST
	return blur


func _make_body() -> Node3D:
	# A red-and-white rescue helicopter from boxes, readable at pixel scale. No
	# markings. The front is -Z; the pivot sits in the cabin so it tilts naturally.
	var root := Node3D.new()
	var o := Vector3(0, -HeliBody.PIVOT, 0)
	var red := Color("#c8322b")
	var white := Color("#f2efe8")
	var glass := Color("#2f3f52")
	var dark := Color("#2a2b2e")
	var metal := Color("#5c5f64")
	_box(root, Vector3(1.9, 1.5, 3.6), o + Vector3(0, 1.6, -0.2), red)           # cabin
	_box(root, Vector3(1.94, 0.45, 3.4), o + Vector3(0, 1.05, -0.2), white)      # white belly
	_box(root, Vector3(1.6, 1.15, 1.2), o + Vector3(0, 1.45, -2.4), red)         # nose
	_box(root, Vector3(1.64, 0.36, 1.2), o + Vector3(0, 1.04, -2.4), white)
	_box(root, Vector3(1.56, 0.75, 1.0), o + Vector3(0, 2.0, -2.05), glass)      # windscreen
	_box(root, Vector3(1.96, 0.55, 1.4), o + Vector3(0, 1.95, -0.85), glass)     # side windows
	_box(root, Vector3(1.25, 0.6, 2.4), o + Vector3(0, 2.6, 0.3), white)         # engine cowling
	_box(root, Vector3(0.22, 0.5, 0.22), o + Vector3(0, 3.1, -0.2), dark)        # mast
	_box(root, Vector3(0.55, 0.55, 4.8), o + Vector3(0, 2.15, 3.9), red)         # tail boom
	_box(root, Vector3(0.58, 0.14, 4.6), o + Vector3(0, 1.93, 3.9), white)       # boom stripe
	_box(root, Vector3(0.14, 1.7, 1.0), o + Vector3(0, 2.9, 6.7), red)           # fin
	_box(root, Vector3(0.16, 0.35, 1.02), o + Vector3(0, 3.6, 6.75), white)      # fin tip
	_box(root, Vector3(2.2, 0.1, 0.55), o + Vector3(0, 2.2, 5.9), white)         # stabiliser
	for x in [-1.15, 1.15]:
		_box(root, Vector3(0.14, 0.12, 4.4), o + Vector3(x, 0.06, -0.2), metal)  # skids
		_box(root, Vector3(0.14, 0.14, 0.3), o + Vector3(x, 0.18, -2.45), metal) # skid tips
		for z in [-1.2, 0.9]:
			_box(root, Vector3(0.1, 0.75, 0.1), o + Vector3(x, 0.45, z), metal)  # struts
	for z in [-1.2, 0.9]:
		_box(root, Vector3(2.4, 0.1, 0.12), o + Vector3(0, 0.82, z), metal)      # cross tubes

	_rotor = Node3D.new()
	_rotor.position = o + Vector3(0, 3.4, -0.2)
	root.add_child(_rotor)
	_box(_rotor, Vector3(0.45, 0.2, 0.45), Vector3.ZERO, dark)
	for k in 4:
		var arm := Node3D.new()
		arm.rotation.y = k * PI * 0.5
		_rotor.add_child(arm)
		_box(arm, Vector3(0.32, 0.05, 4.9), Vector3(0, 0, 2.65), dark)
	# A faint disc where the blades sweep, so the rotor reads as spinning fast.
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 5.1
	cyl.bottom_radius = 5.1
	cyl.height = 0.02
	cyl.radial_segments = 24
	cyl.rings = 1
	cyl.material = _blur_material()
	disc.mesh = cyl
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.position = o + Vector3(0, 3.42, -0.2)
	root.add_child(disc)

	_tail_rotor = Node3D.new()
	_tail_rotor.position = o + Vector3(0.2, 2.95, 6.95)
	root.add_child(_tail_rotor)
	for k in 2:
		var arm := Node3D.new()
		arm.rotation.x = k * PI * 0.5
		_tail_rotor.add_child(arm)
		_box(arm, Vector3(0.05, 1.5, 0.16), Vector3.ZERO, dark)
	return root


func _box(parent: Node3D, size: Vector3, pos: Vector3, colour: Color) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.roughness = 0.8
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
