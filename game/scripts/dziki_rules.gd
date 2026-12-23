extends RefCounted
## The rules and numbers of the wild boar families (dziki.gd), pure and static so
## game/tools/check_dziki.gd tests the same code the game runs. F 2026-12-20: "boars that run round
## the city in little groups, in the parks, and scare people a bit". Plan:
## /mnt/project-files/codex/2026-12-20-boars/ (Astra 6.3 plan v1, Opus review v1, slice 1).
##
## A family is a sow (locha) and her young: the sow walks a park path, the young follow the trail she
## left (not a straight line to her, so they go round what she went round), each at its own gap and
## side, and one of them now and then stays behind and sprints after the rest. Nobody is ever hurt: a
## car that touches one makes it hop aside and the family runs off (no damage, no reward).

## The family's states.
enum { GRAZE, WALK, TROT, ALERT, FLEE }
const STATE_NAMES := ["graze", "walk", "trot", "alert", "flee"]

## The leader's speed in each state (m/s; tuning, not measured boar speeds).
const SPEED := [0.25, 1.0, 2.6, 0.0, 5.2]
## How long a state lasts (s, min and max).
const LASTS := [Vector2(2.5, 7.0), Vector2(4.0, 10.0), Vector2(2.0, 5.0), Vector2(0.5, 1.0), Vector2(2.0, 3.5)]

## A young one's gap behind the one before it on the trail (m), and its side offset (m, either way).
const GAP := 1.3
const SIDE := 0.45
## A young one's top speed is the leader's times this, plus CATCH_UP once it is LAG_M behind.
const FOLLOW_FAST := 1.5
const CATCH_UP := 2.4
const LAG_M := 2.5
## Two animals keep this far apart (m, between centres).
const KEEP_APART := 0.65
## The trail's samples are this far apart (m); the trail keeps TRAIL_N of them.
const TRAIL_STEP := 0.3
const TRAIL_N := 64

## The car scares the family when it comes closer than SCARE_M and is closing at CLOSING m/s or more,
## or is within NEAR_M at any speed over NEAR_KMH. The horn within HORN_M scares it too.
const SCARE_M := 16.0
const CLOSING := 1.5
const NEAR_M := 6.0
const NEAR_KMH := 8.0
const HORN_M := 26.0
## The car touches an animal within TOUCH_M (between centres, on the ground, |dy| < TOUCH_DY): it hops
## HOP_M aside over HOP_T s.
const TOUCH_M := 1.8
const TOUCH_DY := 1.6
const HOP_M := 2.0
const HOP_T := 0.4

## The look (time_of_day.gd look_mode: DAY, DAWN, DUSK, NIGHT = 0..3) to encounters a minute spent
## near a boar park. Dusk and night are boar time (Warsaw's boars are mostly nocturnal); by day rare.
const RATE := [0.06, 0.4, 0.5, 0.45]
const WINTER_RATE := 0.7
const RAIN_RATE := 0.65

## The family's looks: a dark bristly sow, striped light-brown piglets (warchlaki) in summer, browner
## half-grown young in winter. The scale is on the city's squat dog shape (city_life.gd dog_mesh):
## 0.30 x 0.50 x 0.64 m, so the sow is ~0.7 m wide, 1.1 m high, 1.9 m long: half again a real
## boar, so she reads at the driving zoom on a phone (the first shots at life size were a few
## pixels, the size of a walker's head; the city's dogs are drawn 1.35x too).
const SOW_COAT := Color("#4a3426")
const SOW_SCALE := Vector3(2.4, 2.2, 2.9)
const PIGLET_COATS := [Color("#b07f52"), Color("#a7774f"), Color("#bd8a5a")]
const YOUNG_WINTER_COATS := [Color("#6b4a33"), Color("#74503a"), Color("#5f412d")]
const PIGLET_SCALE := Vector3(1.25, 1.15, 1.5)
const YOUNG_WINTER_SCALE := Vector3(1.6, 1.5, 2.0)

## The fewest young; the most is the tier's cap less the sow.
const MIN_YOUNG := 2


## Encounters a minute near a boar park for the look, the season and the rain (0..1).
static func rate(look: int, winter: bool, rain: float) -> float:
	var r: float = RATE[clampi(look, 0, RATE.size() - 1)]
	if winter:
		r *= WINTER_RATE
	return r * lerpf(1.0, RAIN_RATE, clampf(rain, 0.0, 1.0))


## A new family for the tier's cap (animals in all): the sow first, then the young. Each member is
## {sow, scale, coat, gap (m along the trail behind the sow), side (m), speed (its own spread)}.
static func family(rng: RandomNumberGenerator, cap: int, winter: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append({"sow": true, "scale": SOW_SCALE, "coat": SOW_COAT, "gap": 0.0, "side": 0.0, "speed": 1.0})
	var most := maxi(MIN_YOUNG, cap - 1)
	var n := rng.randi_range(MIN_YOUNG, most)
	var coats: Array = YOUNG_WINTER_COATS if winter else PIGLET_COATS
	var sc: Vector3 = YOUNG_WINTER_SCALE if winter else PIGLET_SCALE
	var gap := GAP * 1.5  # the sow is long: the first one keeps more
	for k in n:
		var size := rng.randf_range(0.92, 1.08)
		out.append({"sow": false, "scale": sc * size, "coat": coats[k % coats.size()], "gap": gap,
				"side": rng.randf_range(-SIDE, SIDE), "speed": rng.randf_range(0.92, 1.1)})
		gap += GAP * rng.randf_range(0.85, 1.2)
	return out


## How scared the family should be of the car at `car` (ground plane) moving `vel` (m/s): 0 calm,
## 1 alert (look up), 2 flee. `at` is the nearest animal.
static func threat(at: Vector2, car: Vector2, vel: Vector2) -> int:
	var d := at - car
	var dist := d.length()
	if dist > SCARE_M:
		return 0
	var kmh := vel.length() * 3.6
	if dist < NEAR_M and kmh > NEAR_KMH:
		return 2
	var closing := vel.dot(d / maxf(dist, 0.01))
	if closing >= CLOSING:
		return 2
	return 1 if dist < SCARE_M * 0.6 else 0


## The direction (+1 forward along the route, -1 back) that takes the family away from `from`, given
## the route's heading at the leader.
static func away_dir(heading: Vector2, leader: Vector2, from: Vector2) -> int:
	return 1 if heading.dot(leader - from) >= 0.0 else -1


## Whether the car's middle `car` (3D) touches an animal at `at` (3D).
static func touches(at: Vector3, car: Vector3) -> bool:
	if absf(at.y - car.y) > TOUCH_DY:
		return false
	return Vector2(at.x, at.z).distance_to(Vector2(car.x, car.z)) < TOUCH_M


## The hop away from a touching car: unit direction on the ground, sideways off the car's way.
static func hop_dir(at: Vector2, car: Vector2, vel: Vector2) -> Vector2:
	var fwd := vel.normalized() if vel.length() > 0.5 else (at - car).normalized()
	if fwd == Vector2.ZERO:
		fwd = Vector2.RIGHT
	var side := Vector2(-fwd.y, fwd.x)
	return side if side.dot(at - car) >= 0.0 else -side


## The yaw city_life.gd's `put` wants for an animal facing `dir` (the dog mesh faces -z).
static func yaw_of(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)


## Arrive at `target` from `pos`: the new position after `dt` at most `top` m/s, slowing inside 1 m.
static func arrive(pos: Vector2, target: Vector2, top: float, dt: float) -> Vector2:
	var d := target - pos
	var dist := d.length()
	if dist < 0.001:
		return pos
	var step := minf(dist, top * dt * clampf(dist, 0.3, 1.0))
	return pos + d / dist * step


## A push that keeps animal i at least KEEP_APART from the others (`pos` all, the scale's z as size).
static func apart(pos: PackedVector2Array, i: int, size: PackedFloat32Array) -> Vector2:
	var push := Vector2.ZERO
	for j in pos.size():
		if j == i:
			continue
		var d := pos[i] - pos[j]
		var want := KEEP_APART * 0.5 * (size[i] + size[j])
		var dist := d.length()
		if dist < want and dist > 0.0001:
			push += d / dist * (want - dist) * 0.5
		elif dist <= 0.0001:
			push += Vector2(0.01 * float(i - j), 0.0)
	return push


## A route: a park path resampled every `step` m and cut where `ok` (Vector2 -> bool) says no, as
## pieces of at least `min_len` m.
static func pieces(points: PackedVector2Array, ok: Callable, step := 1.5, min_len := 24.0) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var cur := PackedVector2Array()
	for k in points.size() - 1:
		var a := points[k]
		var b := points[k + 1]
		var n := maxi(1, ceili(a.distance_to(b) / step))
		for m in n:
			var p := a.lerp(b, float(m) / float(n))
			if ok.call(p):
				cur.append(p)
			else:
				_keep(out, cur, step, min_len)
				cur = PackedVector2Array()
	if ok.call(points[points.size() - 1]):
		cur.append(points[points.size() - 1])
	_keep(out, cur, step, min_len)
	return out


static func _keep(out: Array[PackedVector2Array], cur: PackedVector2Array, step: float, min_len: float) -> void:
	if cur.size() >= 2 and cur[0].distance_to(cur[cur.size() - 1]) * 0.5 + _len(cur) * 0.5 >= min_len:
		out.append(cur)


static func _len(pts: PackedVector2Array) -> float:
	var s := 0.0
	for k in range(1, pts.size()):
		s += pts[k].distance_to(pts[k - 1])
	return s


## Cumulative lengths of a route.
static func lengths(pts: PackedVector2Array) -> PackedFloat32Array:
	var cum := PackedFloat32Array()
	cum.resize(pts.size())
	var s := 0.0
	for k in pts.size():
		if k > 0:
			s += pts[k].distance_to(pts[k - 1])
		cum[k] = s
	return cum


## The point `s` m along a route (clamped to its ends).
static func along(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	if s <= 0.0:
		return pts[0]
	var n := pts.size()
	if s >= cum[n - 1]:
		return pts[n - 1]
	var lo := 0
	var hi := n - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if cum[mid] <= s:
			lo = mid
		else:
			hi = mid
	var seg := cum[hi] - cum[lo]
	return pts[lo].lerp(pts[hi], (s - cum[lo]) / seg if seg > 0.0 else 0.0)


## The route's unit heading at `s` (forward).
static func heading(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var a := along(pts, cum, s - 0.75)
	var b := along(pts, cum, s + 0.75)
	var h := b - a
	return h.normalized() if h.length() > 0.001 else Vector2.RIGHT


## The trail's point `back` m behind its newest sample (trail[0] newest, TRAIL_STEP apart).
static func on_trail(trail: PackedVector3Array, back: float) -> Vector3:
	if trail.is_empty():
		return Vector3.ZERO
	var f := back / TRAIL_STEP
	var k := clampi(int(f), 0, trail.size() - 1)
	var k2 := mini(k + 1, trail.size() - 1)
	return trail[k].lerp(trail[k2], clampf(f - float(k), 0.0, 1.0))
