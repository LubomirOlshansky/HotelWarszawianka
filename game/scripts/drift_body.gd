extends RefCounted
## The stadium's free drift car (docs/plans/2026-12-26-drift-rebuild.md): pure, no scene. A flat body with four
## forces: a front and a rear tyre whose sideways grip peaks and then falls off a little, a driven rear wheel that
## can spin, and the weight that moves back under gas. The player steers, gives gas, pulls the handbrake and
## brakes; the slide, the catch, the swing to the other side and the spin all come out of the forces, none of them
## is a state. Two helps make it a game: the front wheels turn part of the way into the slide by themselves (CS),
## and the gas eases off as the angle grows (TRIM).
##
## The numbers were fitted to seven manoeuvres timed on F's reference (check_drift_free.gd keeps the table as
## ranges); our own equations, none of its code. SUB steps a frame, so 60 Hz and 120 Hz drive alike.
## Units: m, s, rad, per kilogram. Heading `yaw` is the game's rotation.y (0 = -z, + left); positions are the
## floor's (x, z). `u` is the speed along the nose, `v` to its left, `r` the yaw rate (+ left).

const G := 9.81
const SUB := 4
const MAX_DT := 1.0 / 30.0
## The wheelbase and its front and rear parts; the centre of gravity's height over the wheelbase.
const BASE := 2.55
const FRONT := 1.2
const REAR := 1.35
const CG := 0.49 / 2.55
## The turning inertia (m²).
const K2 := 2.6
## The tyres: grip, the slip at the peak (its tangent, from degrees), what is left far past it.
const MU_F := 1.492
const MU_R := 1.416
const PEAK_F := 11.67
const PEAK_R := 16.0
const LEFT_F := 0.998
const LEFT_R := 0.907
const PEAK_X := 0.11
## The rear wheel: its inertia, the most push (m/s²) and power, the engine's braking, the limiter (m/s).
const WHEEL_I := 0.1753
const PUSH := 12.0
const POWER := 211.0
const ENGINE_BRAKE := 0.6
const LIMIT := 29.0
const HANDBRAKE := 120.0
## A pulled handbrake frees the tail more than it slows the car: this share of the locked wheels' braking.
const HAND_DRAG := 0.12
## And it throws the tail out the way the thumb points (rad/s²), until the slide is HAND_DEG: the quick way in.
const HAND_TURN := 8.0
const HAND_DEG := 35.0
## Let go of, it settles: this much more yaw damping, fading over HAND_SETTLE s, or every pull would end in a spin.
const HAND_CALM := 5.0
const HAND_SETTLE := 0.6
## The steering: the help's share, the thumb's range (° at speed, wider when slow), its speed (rad/s), the lock.
const CS := 0.551
const RANGE := 24.65
const STEER_RATE := 10.9
const LOCK := 1.08
## The gas help: this share off at TRIM_DEG of slide or more.
const TRIM := 0.431
const TRIM_DEG := 10.0
const GAS_RATE := 8.0
const YAW_DAMP := 1.005
const DRAG := 0.00362
## The brake (m/s²), then the reverse (its top speed, m/s, and push).
const BRAKE := 9.0
const BACK_V := 7.0
const BACK_PUSH := 5.0
## Grass: its share of the grip and its drag (m/s²).
const GRASS_GRIP := 0.55
const GRASS_DRAG := 2.6
## The body against walls: two circles on its long axis; the bounce and the rub.
const PROBE := 1.15
const PROBE_R := 0.95
const BOUNCE := 0.18
const RUB := 0.22
## And a wall it leans on drags (m/s²), so gas alone does not lap the stadium along it.
const SCRAPE := 14.0

## What the driver does: `steer` -1..1 (+ left), `gas` and `brake` 0..1, `hand` the handbrake.
var steer := 0.0
var gas := 0.0
var brake := 0.0
var hand := false

var pos := Vector2.ZERO
var yaw := 0.0
var u := 0.0
var v := 0.0
var r := 0.0
## The front wheels' angle (rad, + left), the rear wheel's speed (m/s), the gas after its help.
var wheel := 0.0
var spin := 0.0
var throttle := 0.0
## The last frame's hardest touch (m/s into it), where, and whether the car is on grass.
var hit := 0.0
var hit_at := Vector2.ZERO
var grassy := false
## It rolls back on purpose (the brake from a stop): that is no slide, so `angle` is 0.
var backing := false
var _push := 0.0
var _settle := 0.0


func place(at: Vector2, heading: float, speed := 0.0) -> void:
	pos = at
	yaw = heading
	u = speed
	spin = speed
	v = 0.0
	r = 0.0
	wheel = 0.0
	throttle = 0.0
	hit = 0.0
	backing = false
	_push = 0.0
	_settle = 0.0


## The other car's whole state and inputs (a driver tries things on a copy).
func copy(o: RefCounted) -> void:
	for k in ["steer", "gas", "brake", "hand", "pos", "yaw", "u", "v", "r", "wheel", "spin", "throttle", "grassy", "_push", "_settle", "backing"]:
		set(k, o.get(k))


func speed() -> float:
	return sqrt(u * u + v * v)


## The slide's angle (rad): from the way the car travels to its nose, + when the nose points left of it.
func angle() -> float:
	return -atan2(v, u) if speed() > 1.0 and not backing else 0.0


func ahead() -> Vector2:
	return Vector2(-sin(yaw), -cos(yaw))


func aside() -> Vector2:
	return Vector2(-cos(yaw), sin(yaw))


## The way it travels, on the floor (m/s).
func velocity() -> Vector2:
	return ahead() * u + aside() * v


## One frame. `ground` (a Ground, or null for an endless pad) holds the walls and the grass.
func step(dt: float, ground: Ground = null) -> void:
	hit = 0.0
	grassy = ground != null and ground.on_grass(pos)
	var h := minf(dt, MAX_DT) / SUB
	for i in SUB:
		_sub(h)
	if speed() < 1.2:
		backing = brake > 0.0
	elif u > 0.0:
		backing = false
	if ground != null:
		_touch(ground, dt)


## A tyre's sideways grip by its slip (1 at the peak), falling to `left` past it.
static func _grip(s: float, left: float) -> float:
	return sin(s * PI * 0.5) if s < 1.0 else left + (1.0 - left) * exp(-(s - 1.0) * 0.8)


func _sub(h: float) -> void:
	var sp := speed()
	var slide := absf(rad_to_deg(atan2(v, maxf(u, 0.5)))) if sp > 1.0 else 0.0
	# The front wheels: part of the way along the travel, plus the thumb. Rolling back there is no help.
	var travel := atan2(v + FRONT * r, maxf(absf(u), 1.5)) if sp > 1.0 else 0.0
	var help := CS * minf(1.0, sp / 4.0) * clampf(1.0 + u * 0.5, 0.0, 1.0)
	var reach := deg_to_rad(RANGE * (1.0 + 3.5 * maxf(0.0, 1.0 - sp / 12.0)))
	wheel = move_toward(wheel, clampf(help * travel + clampf(steer, -1.0, 1.0) * reach, -LOCK, LOCK), STEER_RATE * h)
	var want := clampf(gas, 0.0, 1.0)
	if want > 0.0 and sp > 6.0:
		want *= 1.0 - TRIM * minf(1.0, slide / TRIM_DEG) * clampf((sp - 8.0) / 12.0, 0.0, 1.0)
	throttle = move_toward(throttle, want, GAS_RATE * h)
	var mu := GRASS_GRIP if grassy else 1.0
	var load_f := G * REAR / BASE - _push * CG
	var load_r := G * FRONT / BASE + _push * CG
	# The front tyre, in its own wheel's frame (right for a car rolling backwards too).
	var fy := v + FRONT * r
	var slip_f := atan2(fy * cos(wheel) - u * sin(wheel), maxf(absf(u * cos(wheel) + fy * sin(wheel)), 1.0))
	var ff := -signf(slip_f) * MU_F * mu * load_f * _grip(absf(tan(clampf(slip_f, -1.4, 1.4))) / tan(deg_to_rad(PEAK_F)), LEFT_F)
	# The rear tyre: its spin and its slide share one grip.
	var slip_r := atan2(v - REAR * r, maxf(absf(u), 1.0))
	var sx := (spin - u) / maxf(absf(u), 2.0) / PEAK_X
	var sy := tan(clampf(slip_r, -1.45, 1.45)) / tan(deg_to_rad(PEAK_R))
	var s := sqrt(sx * sx + sy * sy) + 1e-6
	var fr := MU_R * mu * load_r * _grip(s, LEFT_R)
	var fx := fr * sx / s * (HAND_DRAG if hand else 1.0)
	var fs := -fr * sy / s
	# The wheel: the engine, the handbrake that stops it, the brake that turns into reverse.
	if hand:
		spin = move_toward(spin, 0.0, HANDBRAKE * h)
	elif brake > 0.0 and u < 1.5:
		spin += ((-BACK_PUSH * brake if spin > -BACK_V else 0.0) - fx) / WHEEL_I * h
	else:
		var t := throttle * minf(PUSH, POWER / maxf(spin, 1.0)) - (1.0 - throttle) * ENGINE_BRAKE * clampf(spin / 3.0, -1.0, 1.0)
		if spin > LIMIT:
			t = minf(t, 0.0)
		spin += (t - fx) / WHEEL_I * h
	var slow := DRAG * sp
	if grassy:
		slow += GRASS_DRAG / maxf(sp, 1.0)
	if brake > 0.0 and u >= 1.5:
		slow += BRAKE * brake / maxf(sp, 1.0)
	var du := fx - ff * sin(wheel) + v * r - slow * u
	var dv := fs + ff * cos(wheel) - u * r - slow * v
	var dr := (FRONT * ff * cos(wheel) - REAR * fs) / K2 - YAW_DAMP * r
	_settle = HAND_SETTLE if hand else maxf(0.0, _settle - h)
	if not hand:
		dr -= HAND_CALM * _settle / HAND_SETTLE * r
	elif u > 3.0:
		dr += HAND_TURN * clampf(steer, -1.0, 1.0) * (1.0 - smoothstep(HAND_DEG * 0.5, HAND_DEG, slide))
	_push += ((du - v * r) - _push) * minf(1.0, 8.0 * h)
	u += du * h
	v += dv * h
	r += dr * h
	if sp < 1.0 and throttle < 0.05 and brake <= 0.0:  # it comes to rest, no creeping
		var k := exp(-6.0 * h)
		u *= k
		v *= k
		r *= k
	yaw = wrapf(yaw + r * h, -PI, PI)
	pos += velocity() * h


## Out of the walls: each of the body's two circles is pushed out and gets the wall's kick where it touched.
func _touch(ground: Ground, dt: float) -> void:
	var leans := false
	for side: float in [PROBE, -PROBE]:
		var c := ground.contact(pos + ahead() * side, PROBE_R)
		if c.z <= 0.0:
			continue
		leans = true
		_shove(Vector2(c.x, c.y), c.z, side, Vector2.ZERO)
	if leans and speed() > 6.0:
		var slower := 1.0 - SCRAPE * dt / speed()
		u *= slower
		v *= slower


## Off another car that gives no way (the final's rival drives a recording): this one is pushed out and kicked.
## The hardest touch (m/s into it), 0 for none.
func bump(other: RefCounted) -> float:
	var hard := 0.0
	for side: float in [PROBE, -PROBE]:
		for his: float in [PROBE, -PROBE]:
			var d: Vector2 = pos + ahead() * side - (other.pos + other.ahead() * his)
			var deep := PROBE_R * 2.0 - d.length()
			if deep > 0.0:
				hard = maxf(hard, _shove(d.normalized() if d.length() > 1e-3 else aside(), deep, side, other.velocity()))
	return hard


## The circle at `side` m along the body stands `deep` m in something whose surface faces `n` and moves at `moves`:
## out of it, and the kick. How fast it went in (m/s).
func _shove(n: Vector2, deep: float, side: float, moves: Vector2) -> float:
	pos += n * deep
	var arm := ahead() * side - n * PROBE_R
	var vel := velocity()
	var at := vel + Vector2(arm.y, -arm.x) * r - moves
	var into := -at.dot(n)
	if into <= 0.0:
		return 0.0
	if moves == Vector2.ZERO and into > hit:
		hit = into
		hit_at = pos + arm
	var arm_n := arm.y * n.x - arm.x * n.y
	var j := (1.0 + BOUNCE) * into / (1.0 + arm_n * arm_n / K2)
	var push := n * j - at.slide(n).limit_length(RUB * j)
	vel += push
	r += (arm.y * push.x - arm.x * push.y) / K2
	u = vel.dot(ahead())
	v = vel.dot(aside())
	spin = clampf(spin, minf(u, 0.0) - 2.0, maxf(u, 0.0) + 6.0)
	return into


## What stands on the floor: one convex wall round it all, solid boxes and posts inside, grass ellipses.
class Ground:
	extends RefCounted
	## The outer wall's edges: a point and the normal towards the inside, and how far it stands in there.
	var _edge: Array[Vector2] = []
	var _in: Array[Vector2] = []
	var _thick := PackedFloat32Array()
	## Boxes [centre, half size, yaw]; posts [centre, radius]; grass [centre, half axes].
	var boxes: Array = []
	var posts: Array = []
	var grass: Array = []

	## The wall along `path` (closed here), `thick(inward normal)` m deep on its inside (the tyre stacks).
	func fence(path: PackedVector2Array, thick := Callable()) -> void:
		var mid := Vector2.ZERO
		for p in path:
			mid += p / path.size()
		for i in path.size():
			var a := path[i]
			var b := path[(i + 1) % path.size()]
			if a.distance_to(b) < 0.02:
				continue
			var n := (b - a).orthogonal().normalized()
			if n.dot(mid - a) < 0.0:
				n = -n
			var deep := float(thick.call(n)) if thick.is_valid() else 0.0
			if not _in.is_empty() and _in[-1].dot(n) > 0.999999 and _thick[-1] == deep:
				continue  # one straight wall, however many pieces it is drawn in
			_edge.append(a)
			_in.append(n)
			_thick.append(deep)

	func on_grass(p: Vector2) -> bool:
		for g: Array in grass:
			var d: Vector2 = (p - (g[0] as Vector2)) / (g[1] as Vector2)
			if d.length_squared() < 1.0:
				return true
		return false

	## The deepest touch of a circle: (normal x, normal z, depth), depth 0 or less for none.
	func contact(p: Vector2, radius: float) -> Vector3:
		var best := Vector3.ZERO
		for i in _edge.size():
			var deep := radius + _thick[i] - (p - _edge[i]).dot(_in[i])
			if deep > best.z:
				best = Vector3(_in[i].x, _in[i].y, deep)
		for b: Array in boxes:
			var q: Vector2 = (p - (b[0] as Vector2)).rotated(float(b[2]))
			var half: Vector2 = b[1]
			var near := q.clamp(-half, half)
			var d := q.distance_to(near)
			var n := (q - near) / d if d > 1e-4 else Vector2(signf(q.x) if q.x != 0.0 else 1.0, 0.0)
			var deep := radius - d if d > 1e-4 else radius + half.x - absf(q.x)
			if deep > best.z:
				n = n.rotated(-float(b[2]))
				best = Vector3(n.x, n.y, deep)
		for c: Array in posts:
			var d := p.distance_to(c[0])
			var deep := radius + float(c[1]) - d
			if deep > best.z:
				var n := (p - (c[0] as Vector2)) / maxf(d, 1e-4)
				best = Vector3(n.x, n.y, deep)
		return best
