extends MeshInstance3D
## A load on a rope under the helicopter: the one owner of the pendulum, the rope and how well it was
## flown (F 2026-12-23, docs/design/heli-carry.md). Every helicopter carry uses it (cow_lift.gd,
## ev_tow.gd): the activity owns the story, the load's model and the ring, this script the rest:
##   - the swing: gravity, air drag, a rope that never stretches, the ground and roofs under the load;
##   - the rope's colour: green calm, yellow swinging, red wild (Access.tint, so it reads with the
##     colour-blind setting too), one lit box, one draw call;
##   - the churn: how much the load was shaken over the whole flight (`churn`), what the care star reads;
##   - the winch: hovering over the mission's own drop ring pays the rope out until the load stands on
##     the ground, guided to the ring's middle. The helicopter keeps its height and its controls (F,
##     build 21: "it keeps wanting to land"); flying off winds the rope back in. Never outside a ring
##     the mission passes in;
##   - the pickup's word (`coach`): the one thing still missing before the rope hooks on.
## The node is the rope's mesh. Cost: idle nothing (no _process: the activity calls `step`).

const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")
const Heli := preload("res://scripts/heli.gd")

const ROPE := 10.0
const HOOK_R := 7.0
const HOOK_SPEED := 8.0       ## m/s, the helicopter no faster than this over the pickup
const HOOK_HOLD := 0.8        ## s over the pickup before it hooks on
## `coach` speaks from COACH_R m to the load until COACH_OUT.
const COACH_R := 40.0
const COACH_OUT := 50.0
## "Release" comes this long (s) before the helicopter must be let go, for the thumb to answer; let go, it
## glides on for its speed / Heli.EASE_BRAKE metres.
const COACH_REACT := 0.4
## A word gives way only this far inside its limit (m, m/s), and after WORD_LEAST s; "hold" comes at once.
const COACH_EDGE := 1.0
const WORD_LEAST := 0.5
## The swing (1/s): the air's drag on the load, and the damping towards the helicopter's own motion.
## Together they keep the rope short of SWING_WILD on a smooth flight, past it after a hard stop.
const AIR_DRAG := 0.15
const SWING_DAMP := 0.9
## Radians from straight down (at full loaded speed the air alone holds the rope at 0.4): under SWING_CALM the rope is green, over SWING_WILD red.
const SWING_CALM := 0.45
const SWING_WILD := 0.6
const SWING_BACK := 0.03      ## it must fall this far under a line to change back (no flicker)
## Seconds that never count from the first moment the helicopter moves off (MOVES m/s) with the load:
## the first yank is the rope's, not the pilot's. As long after the helicopter braked by itself.
const CHURN_GRACE := 4.0
const EXCUSED := 3.0
const MOVES := 2.0
## The most one second of wild swinging adds to `churn` (1.0 at SWING_WILD).
const CHURN_MOST := 2.0
## A flight under this much churn is a careful one (the care star): a full-stick start, a let-go stop
## and one pause on the way pass, weaving and zigzags do not (check_sling.gd flies the real helicopter both ways).
const CAREFUL := 12.0
## The winch: the fastest it pays out and winds in (m/s; it eases off over the ground), and the longest
## rope: enough from the cruise height and over a tenement's roof.
const WINCH := 12.0
const WINCH_IN := 24.0
const PICKUP_REEL := 6.0       ## m/s when a taut pickup leaves extra line
const PICKUP_PAY_OUT := 2.0    ## leave the ground as the helicopter climbs on a short line
const WINCH_TOUCH := 2.0
const GUIDE := 0.6            ## 1/s, how fast the guide line takes the load to the ring's middle
const GUIDE_SECS := 0.9       ## s from the winch's start until the guide line pulls with all of it
## The load waits WAIT_OVER m over the ring until it hangs within WAIT_IN m of the middle: over a roof the
## helicopter is only a few metres up, and the load came down on whoever stood at the ring's edge.
const WAIT_OVER := 3.0
const WAIT_IN := 2.0
const ROPE_MOST := 70.0
## It opens with the helicopter inside the ring and slower than WINCH_SPEED, and shuts only past
## WINCH_KEEP times the ring or WINCH_GONE m/s (a thumb's twitch does not wind it back).
const WINCH_SPEED := 5.0
const WINCH_KEEP := 1.4
const WINCH_GONE := 9.0
## The load stands on the ring's own surface when its foot is this near it: a roof inside the ring is not it.
const RING_STEP := 1.5
## A surface this far over the load's foot is a wall: it goes up the face at CLIMB m/s when the rope
## pulls, never in one jump onto the roof.
const WALL := 0.6
const CLIMB := 15.0

## The rope's own width (m), the least of the picture it takes (pixels) and the most that may widen it.
const WIDE := 0.24
const DOTS := 2.0
const WIDEST := 0.7

enum Swing { CALM, SWINGS, WILD }
## What the pickup still misses: nothing to say, over the load, slower, down, up, or only the wait.
enum Cue { NONE, CENTRE, RELEASE, LOWER, HIGHER, HOLD }
## Their words in dialogue.json, group "sling".
const CUE_TAGS: Array[String] = ["", "centre", "release", "lower", "higher", "hold"]
const COLOURS: Array[Color] = [Access.GREEN, Color("#ffc23a"), Access.RED]

## map_builder.gd (heights), null in a check without a map.
var map: Node3D
## The load's top (where the rope ties on), its velocity, and its height below that point.
var p := Vector3.ZERO
var v := Vector3.ZERO
var tall := 1.0
var attached := false
var resting := false
## The rope's length now (ROPE, longer while the winch pays out).
var length := ROPE
var lowering := false
var _guide := 0.0
var _winding_pickup := false
## The pickup's word on the screen now, and how long it has stood (s).
var cue := Cue.NONE
var _cue_t := 0.0
var _said := {}
## The angle now (rad), the seconds since the hook, and the shaking so far.
var angle := 0.0
var secs := 0.0
var churn := 0.0
var swing := Swing.CALM
## Nothing counts while this runs down (s); INF until the helicopter first moves off.
var _grace := INF

static var _meshes: Array[ArrayMesh] = []


func _init() -> void:
	name = "Sling"
	material_override = Models.material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	visible = false


# --- the rules (static: check_sling.gd runs them) -----------------------------------------------

## One step of a load on the rope: `p` the rope's end (the load's top), `v` its velocity, the
## helicopter's hook at `anchor` moving at `anchor_v`, `rope` long; `floor_y` is the top of whatever
## is under the load, `tall` the load's height. Gravity, damping, the rope's pull (it never
## stretches), the ground's push and friction. Returns [p, v, resting].
static func swing_step(p: Vector3, v: Vector3, anchor: Vector3, anchor_v: Vector3, rope: float, dt: float,
		floor_y: float, tall: float) -> Array:
	v += Vector3(0, -9.8, 0) * dt
	v *= exp(-AIR_DRAG * dt)
	v = anchor_v + (v - anchor_v) * exp(-SWING_DAMP * dt)
	p += v * dt
	var d := p - anchor
	var len := d.length()
	if len > rope and len > 0.001:
		var n := d / len
		p = anchor + n * rope
		var out := v.dot(n)
		if out > 0.0:
			v -= n * out
	var on_floor := false
	var low := floor_y + tall
	if p.y <= low:
		p.y = low
		if v.y < 0.0:
			v.y = 0.0
		v.x *= exp(-6.0 * dt)
		v.z *= exp(-6.0 * dt)
		on_floor = true
	return [p, v, on_floor]


## The swing's angle from straight down (radians), 0 when the rope is too short to tell.
static func swing_angle(p: Vector3, anchor: Vector3) -> float:
	var d := p - anchor
	return 0.0 if d.length() < 0.5 else d.angle_to(Vector3.DOWN)


## The rope hooks on: the helicopter within HOOK_R m of the load, its hook no more than the rope
## above the load's top (and not inside it), going no faster than HOOK_SPEED.
static func can_hook(flat: float, above: float, speed: float) -> bool:
	return flat <= HOOK_R and above >= 0.5 and above <= ROPE + 2.0 and speed <= HOOK_SPEED


## The word for a helicopter at `at` flying `vel` (m/s) over a load whose top is `top`, coming from word `was`.
## HOLD exactly while `can_hook`; before that the first thing to put right: speed, then place, then height.
static func missing(at: Vector3, vel: Vector3, top: Vector3, was := Cue.NONE) -> Cue:
	var to := Vector2(top.x - at.x, top.z - at.z)
	var flat := to.length()
	var above := at.y - top.y
	var go := Vector2(vel.x, vel.z)
	var speed := go.length()
	if flat > (COACH_R if was == Cue.NONE else COACH_OUT):
		return Cue.NONE
	if can_hook(flat, above, speed):
		return Cue.HOLD
	# Where it would glide to, let go in a moment: "release" when that path meets the ring. Let go in time it
	# keeps saying so while it glides in, instead of asking for the centre it is already coming to.
	var fast := speed > HOOK_SPEED - (COACH_EDGE if was == Cue.RELEASE else 0.0)
	var glide := go * (1.0 / Heli.EASE_BRAKE + (COACH_REACT if speed > HOOK_SPEED else 0.0))
	var gliding := was == Cue.RELEASE and flat > HOOK_R and speed > 1.0
	if (fast or gliding) and to.distance_to(Geometry2D.get_closest_point_to_segment(to, Vector2.ZERO, glide)) <= HOOK_R:
		return Cue.RELEASE
	if flat > HOOK_R - (COACH_EDGE if was == Cue.CENTRE else 0.0):
		return Cue.CENTRE
	return Cue.HIGHER if above < 0.5 else Cue.LOWER


## A surface `top` high is a wall for a load whose foot is at `foot`, not a floor it can slide onto.
static func is_wall(top: float, foot: float) -> bool:
	return top > foot + WALL


## The colour band of an angle, coming from band `was`: a line is crossed back only SWING_BACK under it.
static func band(a: float, was: Swing) -> Swing:
	if a > SWING_WILD - (SWING_BACK if was == Swing.WILD else 0.0):
		return Swing.WILD
	if a > SWING_CALM - (SWING_BACK if was != Swing.CALM else 0.0):
		return Swing.SWINGS
	return Swing.CALM


## What `dt` s at angle `a` add to the churn: nothing while calm, 1 a second at SWING_WILD, more past it.
static func shake(a: float, dt: float) -> float:
	return clampf((a - SWING_CALM) / (SWING_WILD - SWING_CALM), 0.0, CHURN_MOST) * dt


## The stars: one for arriving (always), one for a careful flight, one for a quick one.
static func stars(careful: bool, quick: bool) -> int:
	return 1 + int(careful) + int(quick)


## "★★☆" for a result card.
static func star_text(n: int) -> String:
	return "★".repeat(clampi(n, 0, 3)) + "☆".repeat(3 - clampi(n, 0, 3))


# --- the pickup ---------------------------------------------------------------------------------

## The word to show now, `dt` s after the last call (see `missing`); no word flickers.
func coach(dt: float, at: Vector3, vel: Vector3, top: Vector3) -> Cue:
	_cue_t += dt
	var now := missing(at, vel, top, cue)
	if now != cue and (now in [Cue.NONE, Cue.HOLD] or cue == Cue.NONE or _cue_t >= WORD_LEAST):
		cue = now
		_cue_t = 0.0
	return cue


## [Polish, English] of the word on the screen; [] when there is none.
func cue_words(dialogue: Node) -> Array:
	if cue == Cue.NONE or dialogue == null:
		return []
	if not _said.has(cue):
		var l: Array = dialogue.line("sling", CUE_TAGS[cue], true)
		_said[cue] = [str(l[0]), str(l[1])] if l.size() >= 2 else []
	return _said[cue]


## The pickup starts again: no word yet.
func uncoach() -> void:
	cue = Cue.NONE
	_cue_t = 0.0


# --- the carry ----------------------------------------------------------------------------------

## Ties the load on: `at` its foot, `height` how tall it is.
func hook(at: Vector3, height: float) -> void:
	uncoach()
	tall = height
	p = at + Vector3(0, height, 0)
	v = Vector3.ZERO
	length = ROPE
	angle = 0.0
	_grace = INF
	secs = 0.0
	churn = 0.0
	swing = Swing.CALM
	attached = true
	resting = true
	lowering = false
	_guide = 0.0
	_winding_pickup = false
	_paint()
	visible = true


## The rope on its way down to a load that is not on it yet: from the hook at `anchor` to `to`.
func reach(anchor: Vector3, to: Vector3) -> void:
	p = to
	if mesh == null:
		_paint()
	visible = true
	_draw(anchor)


## Start a supported pickup's swing at the length already drawn on screen.
func pull_taut(anchor: Vector3) -> void:
	length = anchor.distance_to(p)
	_winding_pickup = true


func release() -> void:
	attached = false
	lowering = false
	visible = false


## The hook under `heli`'s belly, drawn where the helicopter is drawn.
static func anchor_of(heli: Node3D) -> Vector3:
	var t := heli.get_global_transform_interpolated() if heli.is_inside_tree() else heli.global_transform
	return t.origin + Vector3(0, 0.2, 0)


## Every frame of a carry under `heli`: the pendulum, the winch over the `ring` (its middle on the ground;
## INF: none, the winch stays shut) of radius `ring_r`, and the churn.
func fly(dt: float, heli: Node3D, ring := Vector3.INF, ring_r := 0.0) -> void:
	var hv: Vector3 = heli.vel
	step(dt, anchor_of(heli), Vector3(hv.x, heli.vy, hv.z), ring, ring_r, heli.blocked or heli.held_back)


## `fly` without a helicopter: `anchor` and its velocity, and `excused` true while the machine itself
## brakes for a tower (that swing is not the pilot's).
func step(dt: float, anchor: Vector3, anchor_v: Vector3, ring := Vector3.INF, ring_r := 0.0, excused := false) -> void:
	if not attached:
		return
	secs += dt  # the missions' clock is real time: a slow frame must not stretch it
	dt = minf(dt, 0.05)  # only the swing and the winch are clamped, so they stay stable
	_winch(dt, anchor, anchor_v, ring, ring_r)
	var from := anchor
	if lowering:
		# A guide line: the longer it lowers, the nearer the ring's middle the load hangs.
		var k := _guide
		from.x = lerpf(anchor.x, ring.x, k)
		from.z = lerpf(anchor.z, ring.z, k)
		var pull := 1.0 - exp(-GUIDE * k * dt)
		p.x = lerpf(p.x, ring.x, pull)
		p.z = lerpf(p.z, ring.z, pull)
	var before := p
	var foot := p.y - tall
	var top := _top(before)
	var r := swing_step(p, v, from, anchor_v, length, dt, top if not is_wall(top, foot) else -INF, tall)
	p = r[0]
	v = r[1]
	resting = r[2]
	if is_wall(_top(p), foot):
		# Against a wall: it stays where it was across, and a taut rope pulls it up the face.
		p.x = before.x
		p.z = before.z
		p.y = before.y
		v = Vector3.ZERO
		resting = false
		if p.distance_to(from) > length and p.y < from.y - 1.0:
			p.y += CLIMB * dt
	angle = 0.0 if resting else swing_angle(p, from)
	_count(dt, Vector2(anchor_v.x, anchor_v.z).length(), excused)
	var now := band(angle, swing)
	if now != swing:
		swing = now
		_paint()
	_draw(anchor)


## The churn of this frame: swinging, or being dragged along the ground.
func _count(dt: float, speed: float, excused: bool) -> void:
	if _grace == INF:
		if speed <= MOVES:
			return
		_grace = CHURN_GRACE
	_grace = maxf(_grace - dt, EXCUSED if excused else 0.0)
	if _grace > 0.0 or lowering or length > ROPE:
		return
	churn += dt if resting and Vector2(v.x, v.z).length() > MOVES else shake(angle, dt)


## The swing now is the pilot's own: not the first yank, nor what the helicopter did by itself.
func counts() -> bool:
	return attached and _grace <= 0.0 and not lowering and length <= ROPE


## Pays the rope out over the ring, winds it in anywhere else.
func _winch(dt: float, anchor: Vector3, anchor_v: Vector3, ring: Vector3, ring_r: float) -> void:
	var speed := Vector2(anchor_v.x, anchor_v.z).length()
	var off := Vector2(anchor.x - ring.x, anchor.z - ring.z).length() if ring != Vector3.INF else INF
	lowering = off <= ring_r * (WINCH_KEEP if lowering else 1.0) and speed <= (WINCH_GONE if lowering else WINCH_SPEED)
	_guide = clampf(_guide + (dt if lowering else -dt) / GUIDE_SECS, 0.0, 1.0)
	if not lowering:
		if _winding_pickup:
			var rate := PICKUP_REEL if length > ROPE else PICKUP_PAY_OUT
			length = move_toward(length, ROPE, rate * dt)
			_winding_pickup = length != ROPE
		else:
			length = maxf(ROPE, length - WINCH_IN * dt)
	elif not resting:
		# Never more rope than the load pulls: a slack rope would drop it straight down, past the guide line.
		var foot := p.y - tall - ring.y
		var beside := Vector2(p.x - ring.x, p.z - ring.z).length() > WAIT_IN
		var more := length + (clampf((foot - WAIT_OVER) * 1.5, 0.0, WINCH) if beside else clampf(foot * 1.5, WINCH_TOUCH, WINCH)) * dt
		length = clampf(p.distance_to(anchor) + 0.6, length, minf(more, ROPE_MOST))


## The load stands in the ring, on the ring's own surface: what a set-down asks.
func stands_on(ring: Vector3, ring_r: float) -> bool:
	return attached and resting and Vector2(p.x - ring.x, p.z - ring.z).length() <= ring_r \
			and absf(p.y - tall - ring.y) <= RING_STEP


## Lowering, but even the whole rope does not reach the ring: the player must come down.
func too_high(anchor: Vector3, ring: Vector3) -> bool:
	return lowering and anchor.y - ring.y - tall > ROPE_MOST


## The load is planted short of the ring or on a surface above it. The winch can't pull it sideways
## while it rests. Raise it clear and hover back over the marked set-down.
func needs_reposition(ring: Vector3, ring_r: float) -> bool:
	return lowering and resting and not stands_on(ring, ring_r)


## The top of whatever is under the load at `at`.
func _top(at: Vector3) -> float:
	return map.top_height(at.x, at.z, 1.2) if map != null else 0.0


## Where the load's foot is, turned to `yaw` and tilted `lean` (0..1) of the way to the rope.
func pose(anchor: Vector3, yaw: float, lean := 0.4) -> Transform3D:
	var up := Vector3.UP if resting else Vector3.UP.lerp((anchor - p).normalized(), lean).normalized()
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var right := up.cross(fwd).normalized()
	return Transform3D(Basis(right, up, right.cross(up).normalized()), p - up * tall)


# --- the rope -----------------------------------------------------------------------------------

func _draw(anchor: Vector3) -> void:
	var d := anchor - p
	var len := d.length()
	if len < 0.05:
		return
	var ry := d / len
	var rz := (Vector3.RIGHT if absf(ry.x) < 0.9 else Vector3.FORWARD).cross(ry).normalized()
	var rx := ry.cross(rz).normalized()
	var thick := _thick() / WIDE
	# The mesh runs from 0 down to -1: its local +y is the way up the rope (load to hook).
	global_transform = Transform3D(Basis(rx, ry, rz) * Basis.from_scale(Vector3(thick, len, thick)), anchor)


## How thick to draw it: never under DOTS pixels of the drawn picture, whatever the zoom and the governor's 3D
## scale. A rope thinner than one pixel vanished whole in every few frames.
func _thick() -> float:
	var view := get_viewport() if is_inside_tree() else null
	var cam := view.get_camera_3d() if view != null else null
	if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return WIDE
	return clampf(DOTS * cam.size / maxf(1.0, view.get_visible_rect().size.y * view.get_final_transform().get_scale().y * view.scaling_3d_scale), WIDE, WIDEST)


func _paint() -> void:
	if _meshes.is_empty():
		for c in COLOURS:
			_meshes.append(rope_mesh(c))
	mesh = _meshes[swing]


## A lit box WIDE thick (`_thick` widens it for the zoom) and one metre long, from y 0 down to -1.
static func rope_mesh(c: Color) -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, -0.5, 0), Vector3(WIDE, 1.0, WIDE), Models.fin(Access.tint(c), Models.LIT_SIGN), true)
	return s.mesh()
