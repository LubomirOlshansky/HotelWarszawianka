extends RefCounted

## Clear time before a hit on the same collider starts a new gameplay episode (seconds).
const BUMP_EPISODE_GAP := 0.25
## Minimum reported closing speeds (m/s), shared by contact events and their listeners.
const BUMP_SPEED := 2.0
const IMPACT_SPEED := 2.5
## Animatable colliders can publish a zero-argument Callable returning world velocity in m/s.
const CONTACT_VELOCITY := &"contact_velocity"

enum Feedback { NONE, TAP, KNOCK, CRASH, BIG }
enum FeedbackMass { LIGHT, STANDARD, HEAVY }
## Effective closing speed, in m/s, for light props, ordinary bodies and heavy vehicles.
const FEEDBACK_MASS_SCALE: Array[float] = [0.80, 1.0, 1.20]
## Minimum effective speed, existing sound, added dB, pitch, sparks/dust, particle size,
## shake (seconds), peak share of view, accent share, and buzz (ms, amplitude).
const FEEDBACK: Array[Dictionary] = [
	{},
	{ "speed": 2.5, "sound": "thump_soft", "db": -8.0, "pitch": 1.10, "sparks": 3, "dust": 3,
		"size": 0.65, "shake": 0.0, "view": 0.0, "punch": 0.0, "buzz": Vector2.ZERO },
	{ "speed": 5.0, "sound": "thump_hard", "db": -4.0, "pitch": 1.02, "sparks": 10, "dust": 7,
		"size": 0.85, "shake": 0.12, "view": 0.0018, "punch": 0.0, "buzz": Vector2(50, 0.60) },
	{ "speed": 10.5, "sound": "crash", "db": -2.0, "pitch": 1.0, "sparks": 20, "dust": 13,
		"size": 1.0, "shake": 0.20, "view": 0.0038, "punch": 0.0012, "buzz": Vector2(85, 0.75) },
	{ "speed": 18.0, "sound": "crash", "db": 0.0, "pitch": 0.87, "sparks": 32, "dust": 20,
		"size": 1.25, "shake": 0.30, "view": 0.0070, "punch": 0.0022, "buzz": Vector2(135, 0.95) },
]
const FEEDBACK_PUNCH_TIME := 0.04

## A mover that publishes its cached world velocity alongside its collision pose.
class ContactBody extends AnimatableBody3D:
	var contact_velocity := Vector3.ZERO
	var feedback_mass := FeedbackMass.STANDARD


## Presentation only. Pooled traffic carries its mass class across all driving presets.
static func feedback_mass(collider: Object) -> FeedbackMass:
	if not is_instance_valid(collider):
		return FeedbackMass.STANDARD
	if collider is ContactBody:
		return collider.feedback_mass
	if collider.has_meta(CONTACT_VELOCITY):
		return FeedbackMass.HEAVY
	var solid: StringName = collider.get_meta(&"solid", &"")
	return FeedbackMass.LIGHT if solid == &"hedge" or solid == &"prop" else FeedbackMass.STANDARD


## Classify the measured closing speed once, at the start of a contact episode.
static func feedback_tier(closing: float, mass: FeedbackMass) -> Feedback:
	var effective := closing * FEEDBACK_MASS_SCALE[mass]
	for i in Feedback.BIG:
		var tier := Feedback.BIG - i
		if effective >= float(FEEDBACK[tier]["speed"]):
			return tier as Feedback
	return Feedback.NONE

## Margin around the parked box's circumradius when looking up grid cells.
const PARKED_SEARCH_TOLERANCE := 0.02
## The city objects plan, step 6 (docs/design/drivable-city-build.md "Item 2. Collision answer v2"):
## the car's answer to a contact, as numbers. Pure and static: no node, no state. `car.gd` applies
## it (`_wall_answer`) and `traffic.gd` asks it how hard a hit car is shoved; nothing here knows the
## map, an object or a node.
##
## Presets (`--collide=`, main.gd; mid2 for players, V1 for `--nosave` runs):
##   v1    today's answer, written down: the car keeps what slides along the wall (the projection),
##         less the scrape; a glancing nose turns along it at Car.WALL_TURN; the first frame pushes
##         back WALL_PUSH of the speed lost (at most 1.2 m/s); traffic keeps Car.CAR_KEEP of what
##         went into it. car.gd runs its own block for v1 (untouched); this table only describes it
##         (check_collide_rules.gd drives the real car and compares).
##   soft, mid, firm  the v2 answer: the speed is turned along the wall, keeping `keep_along` of it
##         (a graze, GRAZE_DEG, keeps 97 / 90 / 80 %; F: "97 % is too arcade, start from the middle"),
##         `bounce` of it off the wall, the nose turning toward the new way at `yaw_rate`; head-on
##         (over HEADON_DEG and HEADON_SPEED) the nose is kicked `kick_deg` toward the freer side once
##         per contact episode. Traffic keeps a share by how it was hit (`car_keep`).
##   mid2  Medium for players since 31 Dec 2026 (PRESETS): its own wall table (a head-on hit
##         springs back, it doesn't skid sideways), narrow things by how squarely they are met, the
##         nose turned over several steps, and a relative response to other vehicles.
## Classes (`solidity.gd`) reach `answer` so step 7 can add Smash; today every hard class answers
## the same, and anything not hard is not in the car's collider at all.

const V1 := &"v1"
const SOFT := &"soft"
const MID := &"mid"
const FIRM := &"firm"
const MID2 := &"mid2"
## Keep the four saved chooser indices stable: index 2, "Medium", is Mid2 since 31 Dec 2026. The last choice,
## the Medium from before it, is DEV's and session-only.
const PRESETS: Array[StringName] = [V1, SOFT, MID2, FIRM, MID]
## car.gd's Handling enum (CRUISE, SPORT, GROUNDED); check_collide_rules.gd holds them equal.
const CRUISE := 0
const SPORT := 1
const GROUNDED := 2

## v1: car.gd's own numbers (check_collide_rules.gd compares them with car.gd's consts).
const V1_SCRAPE := 1.2
const V1_SCRAPE_PRESS := 3.0
const V1_SCRAPE_MIN := 0.15
const V1_WALL_TURN := 3.0
const V1_WALL_PUSH := 0.12
const V1_PUSH_MOST := 1.2
const V1_CAR_KEEP := 0.5
const V1_GHOST_PUSH := 1.5

## v2: the speed kept along the wall by the angle going in (deg from the wall: 0 parallel, 90
## head-on), linear between the points; GRAZE_DEG is "a graze". Never rising with the angle.
const GRAZE_DEG := 10.0
const KEEP_AT: Array[float] = [0.0, GRAZE_DEG, 45.0, 75.0, 90.0]
const KEEP := {
	SOFT: [1.0, 0.97, 0.88, 0.72, 0.64],
	MID: [1.0, 0.90, 0.76, 0.58, 0.52],
	FIRM: [1.0, 0.80, 0.62, 0.46, 0.43],
	# The speed that went into the wall is gone, not turned sideways: Medium sent a head-on car off
	# at half its speed along the wall with the nose still facing it (the sideways skid seen from behind).
	MID2: [1.0, 0.92, 0.74, 0.36, 0.20],
}
## The share of the speed sent back off the wall, at a head-on hit (× sin of the angle), and the
## most it may be (m/s): a little push out of the wall so the next frame is not pressed into it.
const BOUNCE := {SOFT: 0.06, MID: 0.08, FIRM: 0.10}
const BOUNCE_MOST := 1.5
## Mid2: past 45 degrees the car springs back by a share that grows to BOUNCE_HARD straight on.
const BOUNCE_HARD := 0.18
const BOUNCE_HARD_MOST := 3.0
## Mid2: a hit turns the nose over several steps, never in one: TURN_EASE of what is left a second, at
## most TURN_FASTEST rad/s. As far as TURN_WALL off a wall, TURN_NARROW past a post or a trunk.
const TURN_EASE := 8.0
const TURN_FASTEST := 3.0
const TURN_WALL := deg_to_rad(55.0)
const TURN_NARROW := deg_to_rad(28.0)
## Mid2, something narrow (a mast, a trunk, a wall's end) met nose on: how much of the car's width
## it takes says what it costs. Up to CLIP_LIGHT m it is brushed past as before; to CLIP_SOLID the car
## glances off, keeping CLIP_KEEP at the most; further in it is a head-on hit. Under CLIP_SPEED m/s
## the car always eases round it, so nobody is held at one.
const CLIP_LIGHT := 0.3
const CLIP_SOLID := 0.8
const CLIP_KEEP := 0.60
const CLIP_SPEED := 6.0
const CLIP_TURN := deg_to_rad(10.0)
const CLIP_SLIDE := deg_to_rad(15.0)
## Mid2: the body's rock on its springs, rad/s for each m/s of closing speed, and the most.
const ROCK := 0.10
const ROCK_MOST := 1.5
## The nose turns toward the new way at this rate (rad/s): 3.5 in Cruise, a little quicker in
## Sport, slower in Grounded (the body's inertia). The spec's 6 with a 35-50 deg kick swung the nose
## 55-75 deg in half a second, which Autopilot's tester read as a snap (Mac, 2026-11-14).
const YAW_RATE := {CRUISE: 3.5, SPORT: 4.0, GROUNDED: 3.0}
## Head-on: over HEADON_DEG from the wall and HEADON_SPEED m/s, a kick of KICK_MIN deg at
## HEADON_DEG rising to KICK_MAX straight on, once per contact episode.
const HEADON_DEG := 75.0
const HEADON_SPEED := 4.0
const KICK_MIN := 15.0
const KICK_MAX := 25.0
## While the contact lasts (the nose still turning off the wall) the car keeps at least the speed
## the hit gave it, less this scrape (1/s): v1's lightest scrape.
const SLIDE_SCRAPE := V1_SCRAPE * V1_SCRAPE_MIN
## The corner pivot: the contact's normal turning more than PIVOT_DEG within two frames at a front
## corner (within PIVOT_REACH m of it): keep PIVOT_KEEP and turn about the contact.
const PIVOT_DEG := 40.0
const PIVOT_REACH := 0.6
const PIVOT_KEEP := 0.8

## Traffic (a body that gives way): the share of the speed going into it that is kept, by how it
## was hit: a side swipe (the angle to its side under SWIPE_DEG), a rear-end (our way within
## INLINE_DEG of its axis) or a T-bone (across it, over CROSS_DEG); between them linear.
const SWIPE_DEG := 30.0
const INLINE_DEG := 30.0
const CROSS_DEG := 60.0
const KEEP_REAR := 0.75
const KEEP_SIDE := 0.85
const KEEP_TBONE := 0.4
## traffic.gd `_shove`: the share of the player's speed across the hit car's lane that slides it
## sideways: v1's 0.4 in line, up to SHOVE_TBONE square across (a T-boned car is knocked out of
## its lane).
const V1_SHOVE_SIDE := 0.4
const SHOVE_TBONE := 0.8
## G17's ghosting after this long held against traffic in Cruise (s; v1 and the other profiles keep
## V1_GHOST_PUSH).
const GHOST_PUSH_CRUISE := 0.8
## A moped or motorbike hit (F 2026-12-20, traffic.gd `_bike_hits`, the same in every preset: the
## car "reacts lightly"): the car keeps BIKE_KEEP_MOST of its speed at a touch, down to
## BIKE_KEEP_LEAST at BIKE_HARD m/s of closing speed or more, and is nudged away from the bike by
## up to BIKE_NUDGE m/s.
const BIKE_KEEP_MOST := 0.97
const BIKE_KEEP_LEAST := 0.88
const BIKE_HARD := 15.0
const BIKE_NUDGE := 0.8

## DEV mover trial. Speeds are m/s, angles radians, times seconds.
const MOVER_REVERSE_CAP := 2.0
const HIT_SLIDE_SPEED := 4.0
const HIT_SLIDE_DECEL := 6.0
const HIT_OFFSET_CAP := 2.0
const HIT_RETURN_SPEED := 2.5
const HIT_YAW_RATE := 0.09
const HIT_YAW_SPEED := 1.6
const HIT_YAW_DECAY := 4.0
const HIT_YAW_CAP := PI / 6.0
const HIT_SETTLED := 0.005
const HIT_BOX_INSET := Vector3(0.10, 0.25, 0.10)
const HIT_SWEEP_STEP := 0.12
## Let a blocking vehicle move a little before checking the same occupied space again.
const HIT_ROOM_RETRY := 0.05
const HIT_LONG_SHARE := 0.4
enum Vehicle { CAR, VAN, RACER, POLICE, HEAVY }
## Mass, lateral displacement multiplier, daze cap.
const HIT_CLASS: Array[Vector3] = [
	Vector3(1.0, 1.0, 2.0),  # Car
	Vector3(1.4, 0.7, 2.0),  # Van
	Vector3(1.3, 0.8, 0.9),  # Racer
	Vector3(1.5, 0.65, 1.0),  # Police
]
## Upper closing speed, daze range, lateral displacement cap.
const HIT_TIERS: Array[Vector4] = [
	Vector4(5.0, 0.20, 0.40, 0.45),
	Vector4(10.5, 0.45, 0.85, 1.2),
	Vector4(18.0, 0.85, 1.40, HIT_OFFSET_CAP),
	Vector4(26.0, 1.40, 2.00, HIT_OFFSET_CAP),
]


## Returns (closing, own, angle): XZ speeds in m/s and incidence in radians from the tangent.
## The normal points from the other body toward the player. Speed-only callers get zero in Z.
static func measure(v_player: Vector3, v_other: Vector3, normal: Vector3, include_angle := true) -> Vector3:
	var n := Vector2(normal.x, normal.z)
	if n.length_squared() <= 0.0001 or not n.is_finite():
		return Vector3.ZERO
	n = n.normalized()
	var player := Vector2(v_player.x, v_player.z)
	var relative := player - Vector2(v_other.x, v_other.z)
	var closing := maxf(0.0, -relative.dot(n))
	var own := clampf(-player.dot(n), 0.0, closing)
	return Vector3(closing, own, atan2(closing, absf(relative.cross(n))) if include_angle else 0.0)


## The preset named by `word` (`--collide=`), or V1 for anything else.
static func parse(word: String) -> StringName:
	var w := StringName(word.strip_edges().to_lower())
	return w if w in PRESETS else V1


## The share of its speed the car keeps after throwing a bike's rider at `closing` m/s (never more
## than it had, never less than BIKE_KEEP_LEAST: a bike weighs a tenth of a car).
static func bike_keep(closing: float) -> float:
	return lerpf(BIKE_KEEP_MOST, BIKE_KEEP_LEAST, clampf(closing / BIKE_HARD, 0.0, 1.0))


## The sideways nudge (m/s) the car gets off a bike it hit at `closing` m/s.
static func bike_nudge(closing: float) -> float:
	return BIKE_NUDGE * clampf(closing / BIKE_HARD, 0.0, 1.0)


## True for the v2 presets (car.gd and traffic.gd then use this table).
static func is_v2(preset: StringName) -> bool:
	return preset != V1 and preset in PRESETS


## The answer to a contact with something fixed: `speed` m/s going in, `angle_deg` from the wall
## (0 parallel, 90 head-on), `cls` the solid class (solidity.gd; every hard class the same today).
## {keep_along: share of the speed kept along the wall, bounce: share sent back off it, yaw_rate:
## rad/s the nose turns toward the new way, kick_deg: the head-on kick (0: none), scrape: 1/s while
## the contact lasts}. For V1 the numbers describe car.gd's own block on its first contact frame at
## 60 Hz (keep_along without the frame's scrape, which is `scrape`).
static func answer(preset: StringName, profile: int, speed: float, angle_deg: float, cls: StringName = &"") -> Dictionary:
	var a := clampf(angle_deg, 0.0, 90.0)
	var into := sin(deg_to_rad(a))
	if not is_v2(preset):
		# car.gd: slid = vel less what goes into the wall (cos), × exp(-scrape × dt); the first frame
		# pushes back lost × WALL_PUSH (lost = speed × sin), at most V1_PUSH_MOST.
		var push := minf(speed * into * V1_WALL_PUSH, V1_PUSH_MOST) if speed * into > 1.0 else 0.0
		return {"keep_along": cos(deg_to_rad(a)), "bounce": push / speed if speed > 0.001 else 0.0,
				"yaw_rate": V1_WALL_TURN if into > 0.05 and into < 0.9 else 0.0, "kick_deg": 0.0,
				"scrape": V1_SCRAPE * clampf(speed * into / V1_SCRAPE_PRESS, V1_SCRAPE_MIN, 1.0)}
	var keep := keep_along(preset, a, cls)
	var b := 0.0
	if preset == MID2:
		b = minf(lerpf(BOUNCE[MID] * into, BOUNCE_HARD, clampf((a - 45.0) / 45.0, 0.0, 1.0)), BOUNCE_HARD_MOST / maxf(speed, 0.001))
	else:
		b = minf(float(BOUNCE[preset]) * into, BOUNCE_MOST / maxf(speed, 0.001))
	# Never more speed out than in.
	b = minf(b, sqrt(maxf(1.0 - keep * keep, 0.0)))
	var kick := 0.0
	if a > HEADON_DEG and speed > HEADON_SPEED:
		kick = lerpf(KICK_MIN, KICK_MAX, (a - HEADON_DEG) / (90.0 - HEADON_DEG))
	return {"keep_along": keep, "bounce": b, "yaw_rate": float(YAW_RATE.get(profile, YAW_RATE[CRUISE])),
			"kick_deg": kick, "scrape": SLIDE_SCRAPE}


## The share of the speed a v2 preset keeps along a wall met at `angle_deg` (linear in KEEP_AT).
## `_cls` is the hook for step 7 (Smash); every hard class answers the same today.
static func keep_along(preset: StringName, angle_deg: float, _cls: StringName = &"") -> float:
	if not is_v2(preset):
		return cos(deg_to_rad(clampf(angle_deg, 0.0, 90.0)))
	var pts: Array = KEEP[preset]
	var a := clampf(angle_deg, 0.0, 90.0)
	for i in range(1, KEEP_AT.size()):
		if a <= KEEP_AT[i]:
			return lerpf(float(pts[i - 1]), float(pts[i]), (a - KEEP_AT[i - 1]) / (KEEP_AT[i] - KEEP_AT[i - 1]))
	return float(pts[pts.size() - 1])


## Mid2: the end of a thin line (a low wall, a rail, a fence, a stop's shelter) is easy to miss from the car
## and never a dead stop (PT-44): met in the middle it still glances off, as hard as LINE_END.
const LINES: Array[StringName] = [&"wall", &"stair_wall", &"struct_wall", &"railing", &"guard_deck", &"guard_ground",
		&"fence", &"hedge", &"platform", &"shelter", &"pocket"]
const LINE_END := 0.8


## Mid2: how much of a hit something narrow is, 0 a brush to 1 head-on, by the metres of the car's width it takes.
static func clip_share(overlap: float, speed: float) -> float:
	return clampf((overlap - CLIP_LIGHT) / (CLIP_SOLID - CLIP_LIGHT), 0.0, 1.0) if speed > CLIP_SPEED else 0.0


## Mid2: how far the nose turns this step of the `left` radians a hit still owes it.
static func turn_step(left: float, dt: float) -> float:
	return signf(left) * minf(absf(left) * (1.0 - exp(-TURN_EASE * dt)), TURN_FASTEST * dt)


## Traffic: the share of the speed going into a car that gives way which is kept. `angle_deg` is
## the angle to its side (0 a swipe along it, 90 square into it), `cross_deg` the angle between our
## way and its axis (0 in line: a rear-end, 90 across: a T-bone).
static func car_keep(preset: StringName, angle_deg: float, cross_deg: float) -> float:
	if not is_v2(preset):
		return V1_CAR_KEEP
	var a := clampf(angle_deg, 0.0, 90.0)
	var c := clampf(cross_deg, 0.0, 90.0)
	# Hit square on: a rear-end in line, a T-bone across, linear between.
	var square := lerpf(KEEP_REAR, KEEP_TBONE, clampf((c - INLINE_DEG) / (CROSS_DEG - INLINE_DEG), 0.0, 1.0))
	# A shallow angle to its side is a swipe whatever the axis.
	return lerpf(KEEP_SIDE, square, clampf(a / SWIPE_DEG, 0.0, 1.0))


## traffic.gd `_shove`: the share of the player's speed across the hit car's lane that slides it,
## by `cross_deg` (the player's way against the car's axis: 0 in line, 90 a T-bone).
static func shove_side(preset: StringName, cross_deg: float) -> float:
	if not is_v2(preset):
		return V1_SHOVE_SIDE
	return lerpf(V1_SHOVE_SIDE, SHOVE_TBONE, clampf((cross_deg - INLINE_DEG) / (90.0 - INLINE_DEG), 0.0, 1.0))


## Keep the tangent and apply Medium's share along the inward normal, relative to the mover.
## A stopped car retains Medium's first-contact pushback as well as its keep share.
static func mover_velocity(player: Vector3, other: Vector3, normal: Vector3, axis: Vector3, stopped_push: float) -> Vector3:
	var n := Vector3(normal.x, 0.0, normal.z).normalized()
	var v := Vector3(player.x, 0.0, player.z)
	var own := -v.dot(n)
	var ahead := -other.dot(n)
	var closing := own - ahead
	if closing <= 0.0:
		return v
	var angle := rad_to_deg(atan2(maxf(own, 0.0), (v + own * n).length()))
	var keep := car_keep(MID, angle, cross_angle(v, axis))
	var inward := ahead + keep * closing
	if other.is_zero_approx():
		inward -= stopped_push
	# If already travelling out along the normal, a faster mover must not speed the player up.
	var reverse_cap := minf(own, MOVER_REVERSE_CAP) if own >= 0.0 else -own
	return v + (own - clampf(inward, -reverse_cap, absf(own))) * n


static func stopped_mover_push(first: bool, lost: float) -> float:
	return minf(lost * V1_WALL_PUSH, V1_PUSH_MOST) if first and lost > 1.0 else 0.0


## Forward momentum transfer is also the constraint during a sustained rear contact.
static func hit_forward(closing: float, along: float, vehicle: Vehicle) -> float:
	var limits: Vector3 = HIT_CLASS[vehicle]
	return closing * along * HIT_LONG_SHARE / limits.x


## Mid2's struck-car response. X is forward delta-v, Y sideways slide, Z yaw speed, W daze.
static func traffic_hit(closing: float, vehicle: Vehicle, incoming: Vector3, normal: Vector3,
		arm: Vector3, heading: Basis, size: Vector3) -> Vector4:
	if closing < BUMP_SPEED or vehicle == Vehicle.HEAVY:
		return Vector4.ZERO
	var limits: Vector3 = HIT_CLASS[vehicle]
	var n := Vector3(normal.x, 0.0, normal.z).normalized()
	var cross := n.dot(heading.x)
	var along := n.dot(heading.z)
	var reach := (absf(cross) * size.z + absf(along) * size.x) * 0.5
	var lever := clampf(arm.cross(-n).y / reach, -1.0, 1.0) if reach > 0.0 else 0.0
	var yaw := clampf(HIT_YAW_RATE * closing * lever, -HIT_YAW_SPEED, HIT_YAW_SPEED)
	var side := -cross * minf(absf(incoming.dot(heading.x)), closing)
	if side != 0.0:
		side = side * shove_side(MID2, cross_angle(incoming, -heading.z)) / limits.x
	return Vector4(closing * along * HIT_LONG_SHARE / limits.x,
		clampf(side, -HIT_SLIDE_SPEED, HIT_SLIDE_SPEED), yaw, minf(_hit_tier(closing).x, limits.z))


## Daze in X and available lateral displacement in Y for the measured closing speed.
static func _hit_tier(closing: float) -> Vector2:
	var lower := BUMP_SPEED
	for i in HIT_TIERS.size():
		var tier := HIT_TIERS[i]
		if closing < tier.x or i == HIT_TIERS.size() - 1:
			return Vector2(lerpf(tier.y, tier.z, clampf(inverse_lerp(lower, tier.x, closing), 0.0, 1.0)), tier.w)
		lower = tier.x
	return Vector2.ZERO


static func hit_offset_cap(closing: float, vehicle: Vehicle) -> float:
	return _hit_tier(closing).y * HIT_CLASS[vehicle].y if closing >= BUMP_SPEED and vehicle != Vehicle.HEAVY else 0.0


## Integrate exponentially damped yaw, then bring the car straight once the daze ends.
static func hit_yaw_step(yaw: float, rate: float, dt: float, dazed: bool) -> Vector2:
	var decay := exp(-HIT_YAW_DECAY * dt)
	var next := clampf(yaw + rate * (1.0 - decay) / HIT_YAW_DECAY, -HIT_YAW_CAP, HIT_YAW_CAP)
	if not dazed:
		next *= decay
	return Vector2(next, rate * decay)


## Braking-distance-limited acceleration gives a smooth, bounded return to the lane.
static func hit_return_speed(offset: float, slide: float, dt: float) -> float:
	var speed := minf(HIT_RETURN_SPEED, sqrt(2.0 * HIT_SLIDE_DECEL * absf(offset)))
	return move_toward(slide, -signf(offset) * speed, HIT_SLIDE_DECEL * dt)


## G17: how long the car is held against traffic before it ghosts through (s).
static func ghost_push_time(preset: StringName, profile: int) -> float:
	return GHOST_PUSH_CRUISE if is_v2(preset) and profile == CRUISE else V1_GHOST_PUSH


## The angle (deg, 0..90) between a way `dir` and an axis `axis` (either way along it), on the ground.
static func cross_angle(dir: Vector3, axis: Vector3) -> float:
	var d := Vector2(dir.x, dir.z)
	var x := Vector2(axis.x, axis.z)
	if d.length() < 0.001 or x.length() < 0.001:
		return 0.0
	return rad_to_deg(acos(clampf(absf(d.normalized().dot(x.normalized())), 0.0, 1.0)))
