extends RefCounted
## The barrier of a railed race course (closed_course_scene.gd `_rail`), block by block, for a camera behind the car.
##
## Two looks, and they mean something (F's "clear rules", 2026-12-26): grey concrete blocks with a sponsor's cloth where
## the road runs on, red and white plastic blocks where a car has to brake or turn. The eye rests on the straights and
## the colours are a warning. Both are what shuts a street in Warsaw: the concrete at every street race and rally there,
## the plastic at the building site on Wilcza itself.
##
## The blocks share their corners and stand on the road's height evened out over a few of them, with a foot that goes
## into the ground: the old ones were laid one by one, showed steps and sank where the ground rose. A dark foot stands in
## for the shadow a weak phone does not draw. Into the caller's SurfaceTool, in the models' material.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const FineParts := preload("res://scripts/fine_parts.gd")

## A block's section from the road's side over the top: [metres off the line, height]. Nothing of it stands on the road's side
## of the line but the foot's toe.
const SIDE: Array[Vector2] = [Vector2(-0.08, -0.35), Vector2(-0.08, 0.12), Vector2(0.05, 0.36), Vector2(0.11, 1.0), Vector2(0.33, 1.0), Vector2(0.46, -0.35)]
const HEIGHT := 1.0
const JOINT := 0.05
## The heights are evened out over so many blocks to each side; the ground may stand this far over that (m) before the
## block goes up with it.
const EVEN := 3
const SUNK := 0.06
## A cloth is so many blocks long, one brand; every so many cloths the bare concrete shows.
const CLOTH := 4
const BARE := 3
const CLOTH_LOW := 0.4
const CLOTH_HIGH := 0.95
## On the concrete a reflector stands every so many blocks: the road's edge at night.
const REFLECTOR := 2

const CONCRETE := Color("#a3a29b")
const RED := Color("#c9282c")
const WHITE := Color("#ece8df")
const AMBER := Color("#ffb21e")


## The blocks' feet: the height at each of `points` (closed), from `ground` ((Vector2) -> m) on the line and behind it (`outs`).
static func feet(points: PackedVector2Array, outs: PackedVector2Array, ground: Callable) -> PackedFloat32Array:
	var n := points.size()
	var raw := PackedFloat32Array()
	for k in n:
		raw.append(maxf(float(ground.call(points[k])), float(ground.call(points[k] + outs[k] * SIDE[-1].x))))
	var out := PackedFloat32Array()
	for k in n:
		var sum := 0.0
		for j in range(-EVEN, EVEN + 1):
			sum += raw[posmod(k + j, n)]
		out.append(maxf(sum / (EVEN * 2 + 1), raw[k] - SUNK))
	return out


## One block from `a` to `b` with the ways off the road at its ends. `loud`: red or white plastic, by `k`; `bare_a` and
## `bare_b`: nothing stands on at that end, so it is closed.
static func block(st: SurfaceTool, a: Vector3, b: Vector3, out_a: Vector2, out_b: Vector2, k: int, loud: bool, bare_a: bool, bare_b: bool) -> void:
	var along := (b - a).normalized()
	var near := PackedVector3Array()
	var far := PackedVector3Array()
	for p in SIDE:
		near.append(a + Vector3(out_a.x * p.x, p.y, out_a.y * p.x) + along * JOINT * 0.5)
		far.append(b + Vector3(out_b.x * p.x, p.y, out_b.y * p.x) - along * JOINT * 0.5)
	var core := (a + b) * 0.5 + Vector3(out_a.x, 0.0, out_a.y) * 0.18 + Vector3.UP * 0.3
	var paint := (RED if k % 2 == 0 else WHITE) if loud else CONCRETE
	for j in SIDE.size() - 1:
		quad(st, near[j], near[j + 1], far[j + 1], far[j], core, paint.darkened(0.5) if j == 0 else paint.lightened(0.12) if j == 3 else paint)
	if not bare_b:  # the joint's dark back, or what is behind shines through
		quad(st, far[1], far[3], far[3] + along * JOINT, far[1] + along * JOINT, core, paint.darkened(0.6))
	for ring: PackedVector3Array in ([near] if bare_a else []) + ([far] if bare_b else []):
		for j in range(1, SIDE.size() - 1):
			quad(st, ring[0], ring[j], ring[j + 1], ring[j + 1], core, RED if j % 2 == 1 else WHITE)
	if loud:
		# The block's own colour again on a band that is lit at night.
		_face(st, near, far, along, 0.56, 0.72, 0.12, paint, core, Models.LIT_SIGN)
	elif k % REFLECTOR == 0:
		var mid := (near[3] + near[4]) * 0.5 + along * 0.2 + Vector3.UP * 0.05
		var u := along * 0.07
		var v := (near[4] - near[3]).normalized() * 0.04
		for q: Array in [[-u - v, u - v, u - v + Vector3.UP * 0.1, -u - v + Vector3.UP * 0.1], [-u - v, -u + v, -u + v + Vector3.UP * 0.1, -u - v + Vector3.UP * 0.1],
				[u - v, u + v, u + v + Vector3.UP * 0.1, u - v + Vector3.UP * 0.1], [-u - v + Vector3.UP * 0.1, u - v + Vector3.UP * 0.1, u + v + Vector3.UP * 0.1, -u + v + Vector3.UP * 0.1]]:
			quad(st, mid + q[0], mid + q[1], mid + q[2], mid + q[3], mid, AMBER, Models.LIT_SIGN)


## A sponsor's cloth over a row of blocks: `row` is [[a, b, out at a, out at b], ...] in the lap's order, `brand` [name, ground,
## letters]; `side` 1: right of the way driven. Each letter lies flat on the block it falls on, so no bend swallows one.
static func cloth(st: SurfaceTool, row: Array, brand: Array, side: float) -> void:
	var low := Vector2(_off(CLOTH_LOW) - 0.02, CLOTH_LOW)
	var high := Vector2(_off(CLOTH_HIGH) - 0.02, CLOTH_HIGH)
	var panels := []
	var whole := 0.0
	for r: Array in row:
		var q := PackedVector3Array()
		for e: Array in [[r[0], r[2], low], [r[0], r[2], high], [r[1], r[3], high], [r[1], r[3], low]]:
			q.append((e[0] as Vector3) + Vector3(e[1].x * e[2].x, e[2].y, e[1].y * e[2].x))
		quad(st, q[0], q[1], q[2], q[3], (q[0] + q[2]) * 0.5 + Vector3(r[2].x, 0.0, r[2].y), Color(str(brand[1])))
		# Read from the road: the left barrier in the way's order, the right one against it.
		if side > 0.0:
			panels.push_front([q[2], (q[1] - q[2]).normalized(), (q[0] - q[1]).normalized(), q[1].distance_to(q[2]), r[2]])
		else:
			panels.append([q[1], (q[2] - q[1]).normalized(), (q[0] - q[1]).normalized(), q[1].distance_to(q[2]), r[2]])
		whole += q[1].distance_to(q[2])
	var text := str(brand[0])
	var px := minf(0.058, whole * 0.8 / PixelFont.width(text))
	for i in text.length():
		var wide := PixelFont.width(text[i]) * px
		var at := (whole - PixelFont.width(text) * px) * 0.5 + (PixelFont.width(text.left(i + 1)) * px - wide)
		for p: Array in panels:
			if at + wide * 0.5 <= float(p[3]):
				var origin := (p[0] as Vector3) + (p[1] as Vector3) * at + (p[2] as Vector3) * ((CLOTH_HIGH - CLOTH_LOW) * 0.5 - (PixelFont.BODY + 3.5) * px)
				PixelFont.add_quads(st, text[i], origin - Vector3(p[4].x, 0.0, p[4].y) * 0.012, p[1], p[2], px, Color(str(brand[2])), Models.FIXED)
				break
			at -= float(p[3])


## The road face's distance off the line at height `y`.
static func _off(y: float) -> float:
	return lerpf(SIDE[2].x, SIDE[3].x, inverse_lerp(SIDE[2].y, SIDE[3].y, y))


## A strip on the road face between two heights, `short` m from the block's ends.
static func _face(st: SurfaceTool, near: PackedVector3Array, far: PackedVector3Array, along: Vector3, low: float, high: float, short: float, paint: Color, core: Vector3, part: float) -> void:
	var t0 := inverse_lerp(SIDE[2].y, SIDE[3].y, low)
	var t1 := inverse_lerp(SIDE[2].y, SIDE[3].y, high)
	var lift := (near[2] - near[4]).slide(Vector3.UP).normalized() * 0.015
	quad(st, near[2].lerp(near[3], t0) + along * short + lift, near[2].lerp(near[3], t1) + along * short + lift,
			far[2].lerp(far[3], t1) - along * short + lift, far[2].lerp(far[3], t0) - along * short + lift, core, paint, part)


## A flat quad seen from the side away from `core`; the last two corners may be one.
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, core: Vector3, colour: Color, part: float = Models.FIXED) -> void:
	var n := (b - a).cross(c - a).normalized()
	var q := [a, b, c, d]
	if n.dot((a + c) * 0.5 - core) > 0.0:
		q.reverse()  # Godot's front faces are clockwise
	else:
		n = -n
	if FineParts.tools.has(st) and minf(a.distance_to(b), b.distance_to(c)) < FineParts.THIN:
		st = FineParts.cell(a)
	for k: int in ([0, 1, 2, 0, 2, 3] if c != d else ([0, 1, 2] if q[0] == a else [1, 2, 3])):
		st.set_color(colour)
		st.set_normal(n)
		st.set_uv(Vector2(part, 0.0))
		st.add_vertex(q[k])
