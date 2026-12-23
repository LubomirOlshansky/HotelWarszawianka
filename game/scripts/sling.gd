extends MeshInstance3D
## A load on a rope under the helicopter: the one owner of the pendulum, the rope and how well it was
## flown (F 2026-12-23, docs/design/heli-carry.md). Every helicopter carry uses it (cow_lift.gd,
## ev_tow.gd): the activity owns the story, the load's model and the ring, this script the rest:
##   - the swing: gravity, air drag, a rope that never stretches, the ground and roofs under the load;
##   - the rope's colour: green calm, yellow swinging, red wild (Access.tint, so it reads with the
##     colour-blind setting too), one lit box, one draw call;
##   - the churn: how much the load was shaken over the whole flight (`churn`), what the care star reads;
##   - the winch: hovering over the mission's own drop ring pays the rope out until the load stands on
##     the ground. The helicopter keeps its height and its controls (F, build 21: "it keeps wanting to
##     land"); flying off winds the rope back in. Never outside a ring the mission passes in.
## The node is the rope's mesh. Cost: idle nothing (no _process: the activity calls `step`).

const Models := preload("res://scripts/models.gd")
const Access := preload("res://scripts/access.gd")

const ROPE := 10.0
const HOOK_R := 7.0
const HOOK_SPEED := 8.0       ## m/s, the helicopter no faster than this over the pickup
## The swing (1/s): the air's drag on the load, and the damping towards the helicopter's own motion.
## Together they keep the rope short of SWING_WILD on a smooth flight, past it after a hard stop.
const AIR_DRAG := 0.15
const SWING_DAMP := 0.9
## Radians from straight down (at full loaded speed the air alone holds the rope at 0.4): under SWING_CALM the rope is green, over SWING_WILD red.
const SWING_CALM := 0.45
const SWING_WILD := 0.6
const SWING_BACK := 0.03      ## it must fall this far under a line to change back (no flicker)
## Seconds after the hook that never count: the first yank is the rope's, not the pilot's.
const CHURN_GRACE := 4.0
## The most one second of wild swinging adds to `churn` (1.0 at SWING_WILD).
const CHURN_MOST := 2.0
## A flight under this much churn is a careful one (the care star). Measured on the real helicopter over
## the cow's 3.4 km (check_sling.gd): full speed eased off over 5 s = 2, a dead stop = 6, weaving 20+.
const CAREFUL := 5.0
## The winch: m/s of rope, the longest it pays out, and how slow the helicopter must be over the ring.
const WINCH := 6.0
const ROPE_MOST := 45.0
const WINCH_SPEED := 5.0
## The load may only be lowered onto the ring's own surface: a roof edge inside the ring is not it.
const WINCH_STEP := 1.5

enum Swing { CALM, SWINGS, WILD }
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
## The angle now, the worst so far (rad), the seconds since the hook, and the shaking so far.
var angle := 0.0
var worst := 0.0
var secs := 0.0
var churn := 0.0
var swing := Swing.CALM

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


## A surface `top` high is a wall for a load `tall` m high hanging from a hook at `anchor_y` on a rope
## `out` m longer than ROPE, not a floor: the load on it would stand level with the ordinary rope's
## hook, or above it.
static func is_wall(top: float, anchor_y: float, tall: float, out := 0.0) -> bool:
	return top + tall > anchor_y - 0.5 - maxf(out, 0.0)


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


# --- the carry ----------------------------------------------------------------------------------

## Ties the load on: `at` its foot, `height` how tall it is.
func hook(at: Vector3, height: float) -> void:
	tall = height
	p = at + Vector3(0, height, 0)
	v = Vector3.ZERO
	length = ROPE
	angle = 0.0
	worst = 0.0
	secs = 0.0
	churn = 0.0
	swing = Swing.CALM
	attached = true
	resting = true
	lowering = false
	_paint()
	visible = true


func release() -> void:
	attached = false
	lowering = false
	visible = false


## Every frame of a carry. `anchor` and `anchor_v`: the hook under the helicopter and its velocity;
## `ring` the drop ring's centre on the ground (INF: none, the winch stays shut) and `ring_r` its radius.
func step(dt: float, anchor: Vector3, anchor_v: Vector3, ring := Vector3.INF, ring_r := 0.0) -> void:
	if not attached:
		return
	dt = minf(dt, 0.05)
	secs += dt
	_winch(dt, anchor, anchor_v, ring, ring_r)
	var before := p
	var r := swing_step(p, v, anchor, anchor_v, length, dt, _floor(anchor), tall)
	p = r[0]
	v = r[1]
	resting = r[2]
	# A roof the load can't stand on under the hook is a wall (Autopilot run, 2026-11-06): the load
	# stays where it was across, losing its sideways speed.
	if map != null and is_wall(map.top_height(p.x, p.z, 1.2), anchor.y, tall, length - ROPE):
		p.x = before.x
		p.z = before.z
		v.x = 0.0
		v.z = 0.0
	angle = 0.0 if resting else swing_angle(p, anchor)
	if secs > CHURN_GRACE and not lowering:
		worst = maxf(worst, angle)
		churn += shake(angle, dt)
	var now := band(angle, swing)
	if now != swing:
		swing = now
		_paint()
	_draw(anchor)


## Pays the rope out over the ring, winds it in anywhere else.
func _winch(dt: float, anchor: Vector3, anchor_v: Vector3, ring: Vector3, ring_r: float) -> void:
	lowering = false
	if ring != Vector3.INF and Vector2(p.x - ring.x, p.z - ring.z).length() <= ring_r \
			and Vector2(anchor_v.x, anchor_v.z).length() <= WINCH_SPEED \
			and (map == null or map.top_height(p.x, p.z, 1.2) <= ring.y + WINCH_STEP):
		lowering = true
		if not resting:
			length = minf(length + WINCH * dt, ROPE_MOST)
		return
	length = maxf(ROPE, length - WINCH * dt)


## Over the ring, and even the whole rope does not reach the ground: the player must come down.
func too_high(anchor: Vector3, ring: Vector3) -> bool:
	return anchor.y - ring.y - tall > ROPE_MOST


## The floor under the hanging load: the top of whatever is there (ground, deck, roof), or the ground
## where that top is a wall (`is_wall`).
func _floor(anchor: Vector3) -> float:
	if map == null:
		return 0.0
	var top: float = map.top_height(p.x, p.z, 1.2)
	return map.ground_height(p.x, p.z) if is_wall(top, anchor.y, tall, length - ROPE) else top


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
	# The mesh runs from 0 down to -1: its local +y is the way up the rope (load to hook).
	global_transform = Transform3D(Basis(rx, ry, rz) * Basis.from_scale(Vector3(1, len, 1)), anchor)


func _paint() -> void:
	if _meshes.is_empty():
		for c in COLOURS:
			_meshes.append(rope_mesh(c))
	mesh = _meshes[swing]


## A 16 cm lit box (thick enough to read from the follow camera) one metre long, from y 0 down to -1.
static func rope_mesh(c: Color) -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, -0.5, 0), Vector3(0.16, 1.0, 0.16), Models.fin(Access.tint(c), Models.LIT_SIGN), true)
	return s.mesh()
