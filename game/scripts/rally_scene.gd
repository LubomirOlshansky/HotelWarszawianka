extends "res://scripts/closed_course_scene.gd"
## What a rally stage looks like (rally_stage.gd, rally.gd): a chain of concrete road blocks along both sides of the way,
## most with an advertising cloth, a start and a finish arch, an oil drum under a tall flag for each circle, arrows painted
## round it, block people behind steel crowd rails, marshals before the bends, lighting masts, a big screen, the crews' cars and the
## town's parked cars as they look from the road. The parody brands are the Barbórka reel's (F, 2026-12-25); the blocks, the
## rails, the marshals and the screen are the real stage's of 2025 and 2026.
##
## Cost: as closed_course_scene.gd, one mesh in the models' material a stretch of LOT m, so that what is out of sight costs
## nothing, and no light. People stand in two meshes a stretch, which hop in turn while they cheer (`cheer`); nothing
## moves otherwise.

const RallyProps := preload("res://scripts/rally_props.gd")
const TyreSmoke := preload("res://scripts/tyre_smoke.gd")
const RallyStage := preload("res://scripts/rally_stage.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")

const LOT := 70.0
## The blocks stand this far past the road's edge (m), round the city's own kerb posts, and are this high; their solid is the parent's.
const FENCE_OFF := 0.2
const FENCE_H := 1.0
## A block's section, from the road's side over the top: [metres off the line, height]. The foot goes into the ground.
const BLOCK_SIDE := [Vector2(-0.16, -0.3), Vector2(-0.16, 0.1), Vector2(-0.02, 0.34), Vector2(0.04, FENCE_H), Vector2(0.3, FENCE_H), Vector2(0.48, -0.3)]
const CONCRETE := Color("#a3a29b")
## The chain's height is the road's, evened out over so many blocks to each side: a kerb under one end tilts nothing.
const EVEN := 3
## The ground at a block may lie this far over its foot (m); more, and the block is lifted with it, by LIFT at most and by no
## more than LIFT_STEP from one block to the next; else the chain stops.
const SUNK := 0.2
const LIFT := 0.6
const LIFT_STEP := 0.3
## What is painted on the road lies this high over it (m): the lens draws the road no more than about 0.1 higher.
## An arrow with a strip steeper than this (m) lies over a kerb.
const ARROW_STEP := 0.06
## Shorter pieces of a circle's fence than this many blocks, between a door and a lamp, are left out.
const RING_LEAST := 3
## An arrow round a barrel may stand this far from its own fifth of the circle (degrees), to lie on flat road.
const ARROW_SEEK := 24
const FLAT_Y := 0.1
## The joint between two blocks (m), and the cloth's foot and head on the road's side.
const JOINT := 0.05
const CLOTH_LOW := 0.36
const CLOTH_HIGH := 0.96
## Every so many cloths the concrete shows.
const BARE := 3
## A fence is left out where another part of the way at the same level comes this near past its own edge (m).
const FENCE_CLEAR := 0.1
## ... or where one already stands (both ways of one road).
const FENCE_TWICE := 1.6
const LEVEL := 2.5
## A cloth is this many blocks long, one brand.
const CLOTH := 4
## No cloth where the city's own steel rail stands this near (m).
const GUARD_NEAR := 1.6
## ... and the blocks stand so far before it, towards the road (m).
const GUARD_ROOM := 0.6
## The people: past the fence, a row behind the other, one beside the other (m), how many of the places are taken.
const FAN_OFF := 1.9
const FAN_ROW := 0.75
const FAN_STEP := 0.72
const FAN_SHARE := 0.8
## Space around a fan's feet for the torso and its turn, plus the thickness of a rail.
const FAN_CLEAR := 0.44
const COATS := ["#2b3440", "#5a2c33", "#28443a", "#6b6250", "#3c3a4e", "#7a7f86", "#8e3a2a", "#1f2a3a", "#a08a52"]
## The steel rail before the people stands this far past the fence (m).
const RAIL_AT := 1.25
## The ground under the people lies at most this far under and over the road (m).
const FAN_LEVEL := Vector2(-1.0, 2.2)
## One in so many of them holds a flag; the rest have better things to hold (`_fan`).
const FLAG_ONE_IN := 90
const VEST := Color("#ff7a1a")
const HATS := ["#8e2c30", "#d8d5cb", "#23262c", "#34506e", "#6a5a3c", "#3d5a40", "#3a2c22", "#5b6067", "#2b2320", "#7b7f85"]
const BOBBLES := ["#d8b23a", "#c4473f", "#4d86b8", "#e8e4da"]
const SKIN := ["#e0b497", "#d3a283", "#b98563"]
## A hop's height (m) and how many a second.
const HOP := 0.34
const HOP_HZ := 2.3
## Trees this near the road's edge are down for the run (m).
const TREE_ROOM := 4.5
## What stands parked by the road, the commonest first, and its paint: a Warsaw kerb is grey, white and black.
const EVERYDAY := ["kompakt", "miejski", "suvik", "sedanik", "kombiak", "dostawczak", "miejski", "paszat", "suvik", "kompakt", "bawarka", "maluch", "kombiak"]
const PAINTS := ["#b9bdc0", "#e8e8e4", "#23262a", "#5b6168", "#1f3350", "#7d1f24", "#8d949a", "#e8e8e4", "#3b4a3f", "#6f7f8c", "#23262a", "#9a7b4f", "#a7b7a0"]
const PARKED_LOT := 60.0
const ARCH_CLEAR := 7.4

var stage: RallyStage
var smoke: TyreSmoke
## The smoke machines' mouths under the start's arch.
var _vents := PackedVector3Array()
var _fans: Array[Array] = [[], []]
var _cheer := 0.0
var _hop_t := 0.0
## The drums, by circle: [node, how far it is knocked over (0 .. 1), the way it leans].
var drums: Array[Array] = []
## Where a fence stands: the middle of each block and its height, in cells of 4 m.
var _stood: Dictionary[Vector2i, Array] = {}
var _cells: Dictionary[Vector2i, PackedInt32Array] = {}
## A person here and there, to know where people stand.
var _fan_spots: PackedVector3Array = []
var _fan_requests: Array[Array] = []
var _fan_levels := PackedFloat32Array()
var _fan_barriers: Dictionary[Vector2i, PackedInt32Array] = {}
var _fan_lamps := PackedVector2Array()
## The blocks of the cloth being laid: [its upper corner to the reader's left, along it, down it, how long].
var _cloth: Array = []
## The town's parked cars near the way: their bays, and whether they are to be drawn anew.
var _bays: Array[Transform3D] = []
var _bays_new := false
var _parked: Array[MeshInstance3D] = []
var _dice := RandomNumberGenerator.new()


func build(course: RefCounted, map: Node3D, material: Material, solids: Node3D, ground: Material = null) -> void:
	if _static != null:
		return
	stage = course
	_static_material = material
	_course = course
	_map = map
	_dice.seed = hash(stage.id)
	_body = StaticBody3D.new()
	_body.name = "RallySolids"
	_body.set_meta(&"solid", SOLID)
	solids.add_child(_body)
	_walls = StaticBody3D.new()
	_walls.name = "RallyWalls"
	solids.add_child(_walls)
	for i in stage.way.size():
		var c := _cell(stage.way[i])
		var had: PackedInt32Array = _cells.get(c, PackedInt32Array())
		had.append(i)
		_cells[c] = had
	_find_guards()
	_fan_lamps.append_array(stage.crowd_lamps)
	_begin_set()
	var lots: Dictionary[int, SurfaceTool] = {}
	var paint := _begin()
	for side: float in [-1.0, 1.0]:
		_fence_line(lots, side)
	for d in stage.donuts:
		_ring_fence(lots, d)
		_barrel(d, material)
		_ring_arrows(paint, d)
	var both := stage.point(stage.line_at).distance_to(stage.point(stage.finish_at)) < 12.0  # there and back on one road: one arch
	_arch(_stretch(lots, stage.line_at), paint, stage.line_at, ["META", "START"] if both else ["START", "START"])
	if not both:
		_arch(_stretch(lots, stage.finish_at), paint, stage.finish_at, ["META", "META"])
	for row: Dictionary in stage.crews:
		if row.has("fan"):
			_odd_fan(lots, row)
	for row: Dictionary in stage.bars:
		_bar(lots, row)
	for m: Dictionary in stage.stands:
		_stand(lots, m)
	for n: Dictionary in stage.notes:
		_marshal(lots, n)
	for row: Dictionary in stage.crews:
		if not row.has("fan"):
			_crew_car(lots, row)
	for fan: Array in _fan_requests:
		_fan(fan[0], fan[1], fan[2], fan[3])
	_fan_requests.clear()
	_fan_levels.clear()
	_fan_barriers.clear()
	_fan_lamps.clear()
	for k: int in lots:
		_piece(self, lots[k], material, "Rally")
	_people(material)
	_finish_set(material)
	smoke = TyreSmoke.new()
	smoke.name = "Smoke"
	add_child(smoke)
	if ground != null:
		_piece(self, paint, ground, "RallyPaint").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_static = MeshInstance3D.new()
	add_child(_static)
	seen_from(false)
	show_course(false)


func show_course(on: bool) -> void:
	visible = on
	if smoke != null:
		smoke.clear()
	if _body == null:
		return
	for cs: Node in _body.get_children():
		(cs as CollisionShape3D).disabled = not on
	_cheer = 0.0
	_clear_line(stage.way if on and dressed else PackedVector2Array())
	if is_inside_tree():
		get_tree().set_group(&"karowa_posts", "visible", not on)
	set_process(on)


## Only what hangs over the road or stands at its edge: the park's trees are what Karowa looks like.
func _by_course(p: Vector2) -> bool:
	var c := _cell(p)
	for dx in range(-3, 4):
		for dz in range(-3, 4):
			for i: int in _cells.get(c + Vector2i(dx, dz), PackedInt32Array()):
				if p.distance_to(stage.way[i]) < stage.halves[i] + TREE_ROOM:
					return true
	return false


## The people and the parked cars are drawn as far as the camera in use needs: the city's own stands far above.
func seen_from(above: bool) -> void:
	super(above)
	for n in _parked:
		n.visibility_range_end = _parked_reach(n, above)
	for half: Array in _fans:
		for n: MeshInstance3D in half:
			n.visibility_range_end = 0.0 if above else reach("lens_people") + n.mesh.get_aabb().size.length() * 0.5


## Visibility ranges are measured from the lot centre, so keep its near edge in reach.
func _parked_reach(lot: MeshInstance3D, above: bool) -> float:
	return 0.0 if above else reach("lens_parked") + lot.mesh.get_aabb().size.length() * 0.5


## GO: the smoke machines blow.
func blow() -> void:
	for at in _vents:
		for k in 7:
			smoke.puff(at, Vector3(0.0, 1.2 + k * 0.7, 0.0), 1.0 + k * 0.12)


## The people hop for the next `s` seconds.
func cheer(s: float) -> void:
	_cheer = maxf(_cheer, s)


func _process(dt: float) -> void:
	super(dt)
	if _bays_new:
		_draw_parked()
	for row: Array in drums:
		if row[1] > 0.0:
			row[1] = maxf(float(row[1]) - dt * 0.8, 0.0)
			(row[0] as Node3D).transform.basis = Basis(row[2], sin(float(row[1]) * PI) * 1.1)
	if _cheer <= 0.0 and _hop_t == 0.0:
		return
	_cheer -= dt
	_hop_t = _hop_t + dt if _cheer > 0.0 else 0.0
	for k in 2:
		var y := absf(sin((_hop_t * HOP_HZ + k * 0.5) * PI)) * HOP if _hop_t > 0.0 else 0.0
		for n: MeshInstance3D in _fans[k]:
			n.position.y = y


## Barrel `i` is hit by a car going `v`: it falls over and is put back.
func knock(i: int, v: Vector2) -> void:
	var row: Array = drums[i]
	row[1] = 1.0
	row[2] = Vector3(v.y, 0.0, -v.x).normalized() if v.length() > 0.5 else Vector3.RIGHT


func set_gate(_i: int) -> void:
	pass


func _height(p: Vector2, near: float) -> float:
	if _map != null and _map.has_method(&"drive_height"):
		var h: float = _map.call(&"drive_height", p.x, p.y, near)
		if absf(h - near) < 1.3:
			return h
	return near


static func _cell(p: Vector2) -> Vector2i:
	return Vector2i((p / 4.0).floor())


func _stretch(lots: Dictionary[int, SurfaceTool], m: float) -> SurfaceTool:
	var k := int(m / LOT)
	if not lots.has(k):
		lots[k] = FineParts.split(_begin())
	return lots[k]


# --- the fences ------------------------------------------------------------------------------

## A place at height `y` is off every part of the way at its level by `spare` m.
func _clear(p: Vector2, y: float, spare: float) -> bool:
	for d in stage.donuts:
		if p.distance_to(d.at) < d.r and absf(stage.ys[stage._i(d.from + 1.0)] - y) < LEVEL:
			return false  # inside a circle is the barrel alone
	var c := _cell(p)
	for dx in range(-3, 4):
		for dz in range(-3, 4):
			for i: int in _cells.get(c + Vector2i(dx, dz), PackedInt32Array()):
				if absf(stage.ys[i] - y) < LEVEL and p.distance_to(stage.way[i]) < stage.halves[i] + spare:
					return false
	return true


func _stands_near(p: Vector2, y: float) -> bool:
	var c := _cell(p)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q: Vector3 in _stood.get(c + Vector2i(dx, dz), []):
				if absf(q.y - y) < LEVEL and p.distance_to(Vector2(q.x, q.z)) < FENCE_TWICE:
					return true
	return false


## The fence along one side of the way (1: to the right of the way driven).
func _fence_line(lots: Dictionary[int, SurfaceTool], side: float) -> void:
	var line := PackedVector2Array()
	for i in stage.way.size():
		var yaw := stage.yaws[i]
		line.append(stage.way[i] + Vector2(cos(yaw), -sin(yaw)) * side * (stage.halves[i] + FENCE_OFF))
	_blocks(lots, line, side, func(k: int) -> float: return stage.ys[k], func(k: int) -> float: return k * RallyStage.STEP)


## A chain of blocks off the way (data `bars`): what closes a street, the top of some stairs, or lines the road after the finish.
## "line": its points, "side": 1, the road is on its left, "m": by which metre it stands, "rows" of people behind it.
func _bar(lots: Dictionary[int, SurfaceTool], row: Dictionary) -> void:
	var m := float(row["m"])
	var side := float(row["side"])
	var near := stage.ys[stage._i(m)]
	var line := PackedVector2Array()
	var run: Array[int] = []
	var p: Array = row["line"]
	for k in range(0, p.size() - 3, 2):
		var a := Vector2(p[k], p[k + 1])
		var b := Vector2(p[k + 2], p[k + 3])
		var n := maxi(roundi(a.distance_to(b) / RAIL_BLOCK), 1)
		for j in n + (1 if k == p.size() - 4 else 0):
			run.append(line.size())
			line.append(a.lerp(b, float(j) / n))
	_chain(lots, line, run, side, func(k: int) -> float: return _ground_at(line[k], near), func(_k: int) -> float: return m)
	for k in line.size() - 1:
		var out := (line[k + 1] - line[k]).orthogonal().normalized() * -side
		for j in int(row.get("rows", 0)) * 3:
			_queue_fan(line[k].lerp(line[k + 1], (j % 3 + 0.5) / 3.0) + out * (1.1 + (j / 3) * FAN_ROW), -out, near, m)


## The fence outside the circle round a barrel.
func _ring_fence(lots: Dictionary[int, SurfaceTool], d: RallyStage.Donut) -> void:
	var line := PackedVector2Array()
	var r := d.r + 3.0 + FENCE_OFF
	for k in ceili(TAU * r) + 3:
		line.append(d.at + Vector2.from_angle(k / r) * r)
	var y := stage.ys[stage._i(d.from + 1.0)]
	# The angle rises: the barrel is on the right, the people on the left.
	_blocks(lots, line, -1.0, func(_k: int) -> float: return y, func(_k: int) -> float: return d.from, RING_LEAST)


## Blocks of about RAIL_BLOCK m along `line`, where nothing else is in the way; `y_at` and `m_at` by its points.
## A chain of fewer than `least` blocks is left out.
func _blocks(lots: Dictionary[int, SurfaceTool], line: PackedVector2Array, side: float, y_at: Callable, m_at: Callable, least := 1) -> void:
	var from := 0
	var mine: Array = []
	var run: Array[int] = [0]  # the points of `line` where the blocks of the chain being laid meet
	for i in range(1, line.size()):
		if line[from].distance_to(line[i]) < RAIL_BLOCK:
			continue
		var mid := (line[from] + line[i]) * 0.5
		var y := float(y_at.call(from))
		var free := not stage.open_at.any(func(q: Array) -> bool: return mid.distance_to(Vector2(q[0], q[1])) < float(q[2]))
		for p: Vector2 in [line[from], mid, line[i]]:
			free = free and _clear(p, y, FENCE_CLEAR)
		if free and not _stands_near(mid, y):
			run.append(i)
			mine.append([mid, y])
		else:
			if run.size() > least:
				_chain(lots, line, run, side, y_at, m_at)
			run = [i]
		from = i
	if run.size() > least:
		_chain(lots, line, run, side, y_at, m_at)
	for m: Array in mine:
		var c := _cell(m[0])
		var had: Array = _stood.get(c, [])
		had.append(Vector3(m[0].x, m[1], m[0].y))
		_stood[c] = had


var _chains := 0
## Every block and rail from above, two points each.
var _lines := PackedVector2Array()

## One unbroken chain of blocks: they share their corners, so it runs whole round a bend and over a kerb.
func _chain(lots: Dictionary[int, SurfaceTool], line: PackedVector2Array, run: Array[int], side: float, y_at: Callable, m_at: Callable) -> void:
	if run.size() < 2:
		return
	var raw := PackedFloat32Array()
	var out := PackedVector2Array()
	var foot := PackedVector2Array()
	for k in run.size():
		var d := (line[run[mini(k + 1, run.size() - 1)]] - line[run[maxi(k - 1, 0)]]).normalized()
		out.append(Vector2(-d.y, d.x) * side)
		var rail := _guard_at(line[run[k]]) - line[run[k]]
		var room := rail.dot(out[k]) if rail.length() < GUARD_NEAR else INF
		foot.append(line[run[k]] - out[k] * clampf(GUARD_ROOM - room, 0.0, GUARD_ROOM))  # the city's rail stays behind the block
		raw.append(_height(line[run[k]] - out[k] * 0.4, float(y_at.call(run[k]))))
	var at := PackedVector3Array()
	for k in run.size():
		var sum := 0.0
		var n := 0
		for j in range(maxi(k - EVEN, 0), mini(k + EVEN, run.size() - 1) + 1):
			sum += raw[j]
			n += 1
		at.append(Vector3(foot[k].x, sum / n, foot[k].y))
	# A pavement or a bank behind the road's edge must not swallow the blocks: they rise with it, and where it is higher
	# than that, or one end of a block would stand a step over the other, the chain stops before it and goes on after it.
	var lift := PackedFloat32Array()
	for k in run.size():
		var ground := maxf(_ground_at(foot[k] + out[k] * 0.35, at[k].y), _ground_at(foot[k], at[k].y))
		lift.append(maxf(ground - SUNK - at[k].y, 0.0))
		var step := k > 0 and absf(lift[k] - lift[k - 1]) > LIFT_STEP
		if lift[k] > LIFT or step:
			_chain(lots, line, run.slice(0, k), side, y_at, m_at)
			_chain(lots, line, run.slice(k if step and lift[k] <= LIFT else k + 1), side, y_at, m_at)
			return
	for k in run.size():
		at[k].y += lift[k]
	_chains += 2  # the next chain opens with another brand
	var bare := false
	for k in run.size() - 1:
		if k % CLOTH == 0:  # a cloth behind the city's steel rail would show in two halves
			bare = range(k, mini(k + CLOTH, run.size() - 1)).any(func(j: int) -> bool: return _by_guard(line[run[j]], line[run[j + 1]]))
		_panel(_stretch(lots, float(m_at.call(run[k]))), at[k], at[k + 1], out[k], out[k + 1], side, k, k == 0, k == run.size() - 2, bare, maxf(lift[k], lift[k + 1]))


## Block `k` of a chain from `a` to `b`, with the ways off the road at its ends; every CLOTH blocks carry one brand's cloth or none.
func _panel(st: SurfaceTool, a: Vector3, b: Vector3, out_a: Vector2, out_b: Vector2, side: float, k: int, first: bool, last: bool, bare := false, lift := 0.0) -> void:
	_fan_barrier(a, b)
	var along := (b - a).normalized()
	var ends: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for p: Vector2 in BLOCK_SIDE:
		if p.y < 0.0:
			p.y -= lift  # it stands on what is under it, on the road's side too
		ends[0].append(a + Vector3(out_a.x * p.x, p.y, out_a.y * p.x) + along * JOINT * 0.5)
		ends[1].append(b + Vector3(out_b.x * p.x, p.y, out_b.y * p.x) - along * JOINT * 0.5)
	var core := (a + b) * 0.5 + Vector3(out_a.x, 0.0, out_a.y) * 0.15 + Vector3.UP * 0.3
	for j in BLOCK_SIDE.size() - 1:
		_quad(st, ends[0][j], ends[0][j + 1], ends[1][j + 1], ends[1][j], core, CONCRETE.lightened(0.12) if j == 3 else CONCRETE.darkened(0.45) if j == 0 else CONCRETE)  # a dark foot: a weak phone draws no shadows
	if not last:  # the joint's dark back, or the grass behind shines through
		_quad(st, ends[1][1], ends[1][3], ends[1][3] + along * JOINT, ends[1][1] + along * JOINT, core, CONCRETE.darkened(0.6))
	for e in 2:
		if first and e == 0 or last and e == 1:
			for j in range(1, BLOCK_SIDE.size() - 1):
				_quad(st, ends[e][0], ends[e][j], ends[e][j + 1], ends[e][j + 1], core, RED if j % 2 == 1 else WHITE)  # the bare end of a chain is marked, as on a building site
	var long := a.distance_to(b)
	var mid := (a + b) * 0.5
	var back := Vector3(-along.z, 0.0, along.x) * side
	var x := along * side
	var up := back.normalized().cross(x).normalized()
	_collider(Vector3(long + 0.1, RAIL_SOLID, 0.5), Transform3D(Basis(x, up, back.normalized()), mid + back.normalized() * 0.15 + up * RAIL_SOLID * 0.5))
	var turn := k / CLOTH + _chains
	if k % CLOTH == 0:
		_cloth.clear()
	if bare or turn % BARE == BARE - 1:
		return
	var brand: Array = stage.cloths[(turn - turn / BARE) % stage.cloths.size()]
	# The cloth lies on the block's road side and over the joints.
	var low := Vector2(lerpf(-0.02, 0.04, inverse_lerp(0.34, FENCE_H, CLOTH_LOW)) - 0.02, CLOTH_LOW)
	var high := Vector2(lerpf(-0.02, 0.04, inverse_lerp(0.34, FENCE_H, CLOTH_HIGH)) - 0.02, CLOTH_HIGH)
	var q := PackedVector3Array()
	for e: Array in [[a, out_a, low], [a, out_a, high], [b, out_b, high], [b, out_b, low]]:
		q.append((e[0] as Vector3) + Vector3(e[1].x * e[2].x, e[2].y, e[1].y * e[2].x))
	_quad(st, q[0], q[1], q[2], q[3], core, Color(str(brand[1])))
	var right := side > 0.0  # the reader on the road reads the right fence against the way
	_cloth.append([q[2] if right else q[1], (q[1] - q[2]).normalized() if right else (q[2] - q[1]).normalized(), (q[0] - q[1]).normalized(), q[1].distance_to(q[2])])
	if _cloth.size() == CLOTH:
		_name_on(st, str(brand[0]), Color(str(brand[2])), side)


var _guards := PackedVector2Array()

## The city's steel guard rails by the stage, as pairs of points.
func _find_guards() -> void:
	_guards.clear()
	if _map == null or not &"data" in _map:
		return
	var box := Rect2(stage.point(0.0), Vector2.ZERO)
	for m in range(0, int(stage.length), 10):
		box = box.expand(stage.point(m))
	box = box.grow(20.0)
	if _map.has_method("lamps_in"):
		_fan_lamps = _map.lamps_in(box)
	var whole: Dictionary = _map.index_data if not _map.index_data.is_empty() else _map.data  # `data` is a streamed sector's while one is built
	for g: Dictionary in whole.get("guards", []):
		var p: Array = g["p"]
		if int(g.get("dk", -1)) >= 0 and _map._on_markiewicz(_map._pts(p)):
			continue  # on the viaduct they are its kerbs, with no rail (city_barriers.gd)
		for k in range(0, p.size() - 3, 2):
			if box.has_point(Vector2(p[k], p[k + 1])):
				_guards.append_array([Vector2(p[k], p[k + 1]), Vector2(p[k + 2], p[k + 3])])


## Whether one of them runs right by the way from `a` to `b`.
func _by_guard(a: Vector2, b: Vector2) -> bool:
	return _guard_at((a + b) * 0.5).distance_to((a + b) * 0.5) < GUARD_NEAR


## The nearest point of one, or INF.
func _guard_at(p: Vector2) -> Vector2:
	var best := Vector2.INF
	for k in range(0, _guards.size(), 2):
		var q := Geometry2D.get_closest_point_to_segment(p, _guards[k], _guards[k + 1])
		if best == Vector2.INF or q.distance_to(p) < best.distance_to(p):
			best = q
	return best


## A flat quad seen from the side away from `core`; the last two corners may be one.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, core: Vector3, colour: Color, part := Models.FIXED) -> void:
	var n := (b - a).cross(c - a).normalized()
	var q := [a, b, c, d]
	if n.dot((a + c) * 0.5 - core) > 0.0:
		q.reverse()  # Godot's front faces are clockwise
	else:
		n = -n
	for k: int in ([0, 1, 2, 0, 2, 3] if c != d else ([0, 1, 2] if q[0] == a else [1, 2, 3])):
		st.set_color(colour)
		st.set_normal(n)
		st.set_uv(Vector2(part, 0.0))
		st.add_vertex(q[k])


## `text` across the last CLOTH blocks, each letter flat on the block it falls on, so that no bend swallows one.
func _name_on(st: SurfaceTool, text: String, ink: Color, side: float) -> void:
	# The reader on the road reads the blocks of the left fence in the way's order, those of the right one against it.
	var blocks := _cloth.duplicate()
	if side > 0.0:
		blocks.reverse()
	var whole := 0.0
	for b: Array in blocks:
		whole += b[3]
	var px := minf(0.062, whole * 0.8 / PixelFont.width(text))
	for i in text.length():
		var wide := PixelFont.width(text[i]) * px
		var at := (whole - PixelFont.width(text) * px) * 0.5 + (PixelFont.width(text.left(i + 1)) * px - wide)
		for b: Array in blocks:
			if at + wide * 0.5 <= float(b[3]):
				PixelFont.add_quads(st, text[i], (b[0] as Vector3) + (b[1] as Vector3) * at + (b[2] as Vector3) * ((CLOTH_HIGH - CLOTH_LOW) * 0.5 - (PixelFont.BODY + 3.5) * px), b[1], b[2], px, ink, Models.FIXED)
				break
			at -= float(b[3])


# --- the barrels -----------------------------------------------------------------------------

func _barrel(d: RallyStage.Donut, material: Material) -> void:
	var s := Models.Shape.new()
	RallyProps.drum(s, d.colour)
	var n := MeshInstance3D.new()
	n.name = "Barrel"
	n.mesh = s.mesh()
	n.material_override = material
	add_child(n)
	n.position = Vector3(d.at.x, _height(d.at, stage.ys[stage._i(d.from + 1.0)]), d.at.y)
	drums.append([n, 0.0, Vector3.RIGHT])


## Arrows on the road round the barrel, the way it is driven.
func _ring_arrows(paint: SurfaceTool, d: RallyStage.Donut) -> void:
	var near := stage.ys[stage._i(d.from + 1.0)]
	# A tail bent along the circle, then the head: strips across the way, each its length ahead and half its width.
	var strips := [[0.0, 0.2], [0.8, 0.2], [1.6, 0.2], [2.2, 0.2], [2.2, 0.75], [2.7, 0.42], [3.3, 0.0]]
	for k in 5:
		for off: int in range(0, ARROW_SEEK + 1, 4):
			var quads := _arrow_at(d, TAU * k / 5.0 + deg_to_rad(off), strips, near)
			if quads.is_empty():
				quads = _arrow_at(d, TAU * k / 5.0 - deg_to_rad(off), strips, near)
			if quads.is_empty():
				continue
			for q in quads:
				for i: int in [0, 1, 2, 0, 2, 3]:
					paint.set_color(Color("#ffd84a"))
					paint.set_normal(Vector3.UP)
					paint.set_uv(PAINT_UV)
					paint.add_vertex(q[i])
			break


## The strips of an arrow that starts at the angle `from`; none where a kerb would make it stand up like a board or hide a part.
func _arrow_at(d: RallyStage.Donut, from: float, strips: Array, near: float) -> Array[PackedVector3Array]:
	var quads: Array[PackedVector3Array] = []
	var raised := NAN
	for j in strips.size() - 1:
		if strips[j][0] == strips[j + 1][0]:
			continue
		var q := PackedVector3Array()
		for e: Array in [[strips[j], -1.0], [strips[j], 1.0], [strips[j + 1], 1.0], [strips[j + 1], -1.0]]:
			var p := d.at + Vector2.from_angle(from - float(e[0][0]) / d.r) * (d.r + float(e[0][1]) * float(e[1]))
			q.append(Vector3(p.x, _ground_at(p, _height(p, near)) + FLAT_Y, p.y))
		var ys := [q[0].y, q[1].y, q[2].y, q[3].y]
		var mid := (q[0] + q[2]) * 0.5
		if float(ys.max()) - float(ys.min()) > ARROW_STEP or absf(_ground_at(Vector2(mid.x, mid.z), mid.y) + FLAT_Y - mid.y) > ARROW_STEP * 0.5:
			return []
		# The road the wheels feel runs smoothly over a low kerb; the drawn one has a step there.
		if _map != null and _map.has_method(&"kerb_feel"):
			for i in 4:
				var to := q[(i + 1) % 4]
				var kerb: Vector2 = _map.call(&"kerb_feel", Vector2(q[i].x, q[i].z), Vector2(to.x, to.z), near)
				if kerb.y > 0.0 or not is_nan(raised) and not is_equal_approx(kerb.x, raised):
					return []
				raised = kerb.x
		if (q[1] - q[0]).cross(q[2] - q[0]).y > 0.0:
			q.reverse()
		quads.append(q)
	return quads


# --- the arches ------------------------------------------------------------------------------

## An inflated arch over the way at `m` with `words` on it, for who comes against the way and with it, and a chequered line under it.
func _arch(st: SurfaceTool, paint: SurfaceTool, m: float, words: Array) -> void:
	var at := stage.point(m)
	var y := stage.ys[stage._i(m)]
	var xf := Transform3D(Basis(Vector3.UP, stage.yaws[stage._i(m)]), Vector3(at.x, _height(at, y), at.y))
	var half := stage.half_at(m) + 1.6
	FineParts.keep(st)  # the arch is seen from far off, and never without its word
	RallyProps.arch(st, xf, half, ARCH_CLEAR, str(words[0]), str(words[1]))
	FineParts.split(st)
	for x: float in [-half, half]:
		_collider(Vector3(1.9, 3.0, 1.9), Transform3D(xf.basis, xf * Vector3(x, 1.5, 0)))
		RallyProps.smoke_pot(st, xf.translated_local(Vector3(x * 0.84, FENCE_H, 1.7)))  # on the blocks: beside them there is no room
		_vents.append(xf * Vector3(x * 0.84, FENCE_H + 0.7, 1.7))
	var cols := roundi(stage.half_at(m) * 2.0 / 0.7)
	for i in cols:
		for row in 3:
			var p := xf * Vector3((i - (cols - 1) * 0.5) * 0.7, 0, (row - 1) * 0.7)
			_paint(paint, Vector3(p.x, _height(Vector2(p.x, p.z), y) + FLAT_Y, p.z), xf.basis, Vector2(0.7, 0.7), WHITE if (i + row) % 2 == 0 else BLACK)


# --- the people ------------------------------------------------------------------------------

var _crowd: Array[Dictionary] = [{}, {}]

## A row of the data: {"barrel": i, "from": deg, "to": deg, "rows": n} round a circle, or {"way": [from, to], "side": 1 / -1, "rows": n};
## "mast": the angles or metres where a lighting mast stands behind them.
func _stand(lots: Dictionary[int, SurfaceTool], row: Dictionary) -> void:
	var rows := int(row["rows"])
	if row.has("barrel"):
		var d := stage.donuts[int(row["barrel"])]
		var near := stage.ys[stage._i(d.from + 1.0)]
		var rr := d.r + 3.0 + FENCE_OFF + RAIL_AT
		var turn := 2.4 / rr
		var first := _lines.size()
		var ends: Array[Array] = []
		for k in floori(deg_to_rad(float(row["to"]) - float(row["from"])) / turn):
			for e: float in [0.0, 2.3 / rr]:
				var out := Vector2.from_angle(deg_to_rad(float(row["from"])) + k * turn + e)
				ends.append([d.at + out * rr, out, near, d.from])
		_crowd_rail(lots, ends, rows)
		for j in rows:
			var r := d.r + 3.0 + FENCE_OFF + FAN_OFF + j * FAN_ROW
			var a := deg_to_rad(float(row["from"])) + (j % 2) * 0.5 * FAN_STEP / r
			while a < deg_to_rad(float(row["to"])):
				var out := Vector2.from_angle(a)
				if _behind_rail(d.at + out * d.r, d.at + out * (r - 0.3), first):
					_queue_fan(d.at + out * r, -out, near, d.from)
				a += FAN_STEP / r
		for deg: float in row.get("mast", []):
			var out := Vector2.from_angle(deg_to_rad(deg))
			_mast(_stretch(lots, d.from), d.at + out * (d.r + 7.5 + rows * FAN_ROW), -out, near)
		return
	var side := float(row["side"])
	var ends: Array[Array] = []
	var at := float(row["way"][0])
	while at + 2.4 < float(row["way"][1]):
		for e: float in [at, at + 2.3]:
			var i := stage._i(e)
			var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * side
			ends.append([stage.point(e) + right * (stage.halves[i] + FENCE_OFF + RAIL_AT), right, stage.ys[i], e])
		at += 2.4
	_crowd_rail(lots, ends, rows)
	for j in rows:
		var m := float(row["way"][0]) + (j % 2) * 0.5 * FAN_STEP
		while m < float(row["way"][1]):
			var i := stage._i(m)
			var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * side
			_queue_fan(stage.point(m) + right * (stage.halves[i] + FENCE_OFF + FAN_OFF + j * FAN_ROW), -right, stage.ys[i], m)
			m += FAN_STEP
	for m: float in row.get("mast", []):
		var i := stage._i(m)
		var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * side
		_mast(_stretch(lots, m), stage.point(m) + right * (stage.halves[i] + 3.6 + rows * FAN_ROW), -right, stage.ys[i])


## A rail (of `_lines`, from `first` on) lies between the cars at `from` and who stands at `to`: where a slope or a door leaves a
## gap nobody stands.
func _behind_rail(from: Vector2, to: Vector2, first: int) -> bool:
	for k in range(first, _lines.size(), 2):
		if Geometry2D.segment_intersects_segment(from, to, _lines[k], _lines[k + 1]) != null:
			return true
	return false


## One of a kind among the people (data `crews`, "fan": ladder, picnic, sign): in `row` behind the rail, round a barrel at `deg` or
## along the way at metre `m`.
func _odd_fan(lots: Dictionary[int, SurfaceTool], row: Dictionary) -> void:
	var back := FENCE_OFF + FAN_OFF + float(row["row"]) * FAN_ROW
	var m := float(row.get("m", 0.0))
	var p: Vector2
	var face: Vector2
	if row.has("barrel"):
		var d := stage.donuts[int(row["barrel"])]
		var out := Vector2.from_angle(deg_to_rad(float(row["deg"])))
		m = d.from
		p = d.at + out * (d.r + 3.0 + back)
		face = -out
	else:
		var i := stage._i(m)
		face = -Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * float(row["side"])
		p = stage.point(m) - face * (stage.half_at(m) + back)
	var near := stage.ys[stage._i(m)]
	var y := _stands_at(p, near)
	if is_nan(y) or not _clear(p, near, FENCE_OFF + 0.7):
		return
	_odd.append(p)
	var st := _stretch(lots, m)
	var xf := Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.y)), Vector3(p.x, y, p.y))
	match str(row["fan"]):
		"ladder":
			RallyProps.ladder_fan(st, xf)
		"picnic":
			RallyProps.picnic_fan(st, xf)
		"sign":
			RallyProps.sign_fan(st, xf)
		"sheet":
			RallyProps.sheet_fans(st, xf)


## Draw fans after all stands are laid. A return rail from the next stand can cross this one's row.
func _queue_fan(p: Vector2, face: Vector2, near: float, m: float) -> void:
	_fan_requests.append([p, face, near, m])


func _fan_barrier(a: Vector3, b: Vector3) -> void:
	var start := Vector2(a.x, a.z)
	var end := Vector2(b.x, b.z)
	var box := Rect2(start, Vector2.ZERO).expand(end).grow(FAN_CLEAR)
	var lo := _cell(box.position)
	var hi := _cell(box.end)
	var i := _lines.size()
	for x in range(lo.x, hi.x + 1):
		for z in range(lo.y, hi.y + 1):
			var key := Vector2i(x, z)
			var barriers := _fan_barriers.get(key, PackedInt32Array()) as PackedInt32Array
			barriers.append(i)
			_fan_barriers[key] = barriers
	_lines.append_array([start, end])
	_fan_levels.append((a.y + b.y) * 0.5)


func _fan_room(p: Vector2, y: float) -> bool:
	for i: int in _fan_barriers.get(_cell(p), PackedInt32Array()):
		if absf(y - _fan_levels[i / 2]) < 1.2:
			var q := Geometry2D.get_closest_point_to_segment(p, _lines[i], _lines[i + 1])
			if p.distance_squared_to(q) < FAN_CLEAR * FAN_CLEAR:
				return false
	for lamp: Vector2 in _fan_lamps:
		if p.distance_squared_to(lamp) < 0.65 * 0.65:
			return false
	return true


## Move a fan along the row or back from it, keeping its spot on walkable ground off the road.
func _fit_fan(p: Vector2, face: Vector2, near: float, y: float) -> Vector3:
	if not _fan_room(p, y):
		var side := face.orthogonal()
		for step: float in [0.24, 0.48, 0.72, 0.96, 1.2, 1.44, 1.68, 1.92]:
			for dir: Vector2 in [side, -side, -face, (side - face).normalized(), (-side - face).normalized()]:
				var q := p + dir * step
				if not _fan_room(q, y) or _by_odd(q) or not _clear(q, near, FENCE_OFF + 0.7):
					continue
				var ground := _stands_at(q, near)
				if not is_nan(ground) and absf(ground - y) < 0.35:
					return Vector3(q.x, ground, q.y)
	return Vector3(p.x, y, p.y)


## Somebody at `p` who looks along `face`, unless the way, a slope or a gap in the row is there.
func _fan(p: Vector2, face: Vector2, near: float, m: float) -> void:
	p += Vector2(_dice.randf_range(-0.12, 0.12), _dice.randf_range(-0.12, 0.12))
	if _dice.randf() > FAN_SHARE or _by_odd(p) or not _clear(p, near, FENCE_OFF + 0.7):
		return
	var y := _stands_at(p, near)
	if is_nan(y):
		return
	var at := _fit_fan(p, face, near, y)
	p = Vector2(at.x, at.z)
	y = at.y
	if _fan_spots.is_empty() or _fan_spots[-1].distance_to(Vector3(p.x, y, p.y)) > 6.0:
		_fan_spots.append(Vector3(p.x, y, p.y))
	var lot := int(m / LOT)
	var half := lot % 2  # neighbouring stretches hop in turn: one drawing for each
	if not _crowd[half].has(lot):
		_crowd[half][lot] = _begin()
	var st: SurfaceTool = _crowd[half][lot]
	var tall := _dice.randf_range(0.92, 1.08)
	var xf := Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.y) + _dice.randf_range(-0.3, 0.3)).scaled(Vector3.ONE * tall), Vector3(p.x, y, p.y))
	var coat := Color(str(COATS[_dice.randi() % COATS.size()]))
	_box(st, xf, Vector3(0, 0.38, 0), Vector3(0.36, 0.76, 0.26), Color("#23252b"))
	_box(st, xf, Vector3(0, 1.08, 0), Vector3(0.52, 0.66, 0.34), coat)
	_box(st, xf, Vector3(0, 1.55, 0), Vector3(0.28, 0.28, 0.28), Color(str(SKIN[_dice.randi() % SKIN.size()])))
	_box(st, xf, Vector3(0, 1.72, 0), Vector3(0.32, 0.14, 0.32), Color(str(HATS[_dice.randi() % HATS.size()])))
	_heads += 1
	if _heads % FLAG_ONE_IN == FLAG_ONE_IN / 2:
		_box(st, xf, Vector3(0.34, 1.9, 0), Vector3(0.05, 1.5, 0.05), STEEL)
		_box(st, xf, Vector3(0.34, 2.52, 0.4), Vector3(0.05, 0.28, 0.8), WHITE)
		_box(st, xf, Vector3(0.34, 2.24, 0.4), Vector3(0.05, 0.28, 0.8), RED)
		return
	match _dice.randi() % 9:
		0, 1:  # both arms up
			for x: float in [-0.32, 0.32]:
				_box(st, xf, Vector3(x, 1.6, 0), Vector3(0.14, 0.62, 0.16), coat)
		2:  # one fist
			_box(st, xf, Vector3(0.32, 1.6, 0), Vector3(0.14, 0.66, 0.16), coat)
		3, 4:  # films it all on the phone
			for x: float in [-0.16, 0.16]:
				_box(st, xf, Vector3(x, 1.42, -0.3), Vector3(0.12, 0.14, 0.5), coat)
			_box(st, xf, Vector3(0, 1.52, -0.56), Vector3(0.34, 0.2, 0.04), Color("#cfe6ff"))
		5:  # a child on the shoulders
			RallyProps.shoulder_child(st, xf, Color(str(COATS[_dice.randi() % COATS.size()])).lightened(0.3), Color(str(BOBBLES[_dice.randi() % BOBBLES.size()])))


func _by_odd(p: Vector2) -> bool:
	for q in _odd:
		if q.distance_to(p) < 0.95:
			return true
	return false


var _heads := 0
var _odd := PackedVector2Array()

## The ground as it is drawn at `p`, near the height `y`.
func _ground_at(p: Vector2, y: float) -> float:
	var h := _stands_at(p, y)
	return y if is_nan(h) else h


## The ground under who stands at `p`: a bank or a raised pavement by the road too; NAN: a wall or a drop.
func _stands_at(p: Vector2, near: float) -> float:
	var y := near
	if _map != null and _map.has_method(&"drive_height"):
		y = _map.call(&"drive_height", p.x, p.y, near)
		if _map.has_method(&"_drawn_height"):
			var drawn: float = _map.call(&"_drawn_height", p.x, p.y)
			if absf(drawn - y) < 1.5:
				y = maxf(y, drawn)
	return y if y - near > FAN_LEVEL.x and y - near < FAN_LEVEL.y else NAN


## The steel crowd rail before `rows` of people, in panels: two of `ends` each, [where, off the road, the road's height, m].
## Where a run of panels begins or ends the rail turns back past the last row: nobody drives into the people from the side.
func _crowd_rail(lots: Dictionary[int, SurfaceTool], ends: Array[Array], rows: int) -> void:
	var deep := FAN_OFF - RAIL_AT + (rows - 1) * FAN_ROW + 0.5
	var was: Array = []  # the end of the panel before, [the rail's foot, its row of `ends`]
	for k in range(0, ends.size(), 2):
		var feet: Array[Vector3] = []
		for e: Array in [ends[k], ends[k + 1]]:
			var foot := _rail_foot(e[0], e[2])
			if foot != Vector3.INF:
				feet.append(foot)
		if feet.size() == 2 and absf(feet[0].y - feet[1].y) < 0.5:
			if was.is_empty():
				_rail_back(lots, feet[0], ends[k], deep)
			var mid: Vector2 = (ends[k][0] + ends[k + 1][0]) * 0.5 + ends[k][1] * deep
			_rail_panel(_stretch(lots, ends[k][3]), feet[0], feet[1], deep if _clear(mid, ends[k][2], 0.3) else 0.0, ends[k][1])
			was = [feet[1], ends[k + 1]]
		elif not was.is_empty():
			_rail_back(lots, was[0], was[1], deep)
			was = []
	if not was.is_empty():
		_rail_back(lots, was[0], was[1], deep)


func _rail_foot(p: Vector2, near: float) -> Vector3:
	var y := _stands_at(p, near) if _clear(p, near, FENCE_OFF + 0.5) else NAN
	return Vector3.INF if is_nan(y) else Vector3(p.x, y, p.y)


## The rail's end at `foot` (its row `end` as in `_crowd_rail`), back past the people, as far as there is ground for it.
func _rail_back(lots: Dictionary[int, SurfaceTool], foot: Vector3, end: Array, deep: float) -> void:
	var a := foot
	var n := ceili(deep / 2.4)
	for k in n:
		var b := _rail_foot(end[0] + end[1] * deep * (k + 1.0) / n, end[2])
		if b == Vector3.INF or absf(b.y - a.y) > 0.5:
			return
		_rail_panel(_stretch(lots, end[3]), a, b)
		a = b


## Solid: at a barrel it is all that stands between the cars and the people, and the people `deep` m behind it (`out`) are solid too.
func _rail_panel(st: SurfaceTool, a: Vector3, b: Vector3, deep := 0.0, out := Vector2.ZERO) -> void:
	_fan_barrier(a, b)
	var along := (b - a).normalized()
	var off := along.cross(Vector3.UP).normalized()
	var back := off * signf(off.dot(Vector3(out.x, 0.0, out.y))) * deep * 0.5
	_collider(Vector3(a.distance_to(b) + 0.2, RAIL_SOLID, 0.3 + deep), Transform3D(Basis(along, off.cross(along), off), (a + b) * 0.5 + back + Vector3.UP * RAIL_SOLID * 0.5))
	for y: float in [0.22, 1.08]:
		Props.beam(st, a + Vector3.UP * y, b + Vector3.UP * y, 0.05, 0.05, STEEL)
	for k in 6:
		var p := a.lerp(b, k / 5.0)
		var edge := k == 0 or k == 5
		Props.box(st, p + Vector3.UP * (0.54 if edge else 0.65), Vector3(0.05, 1.08, 0.05) if edge else Vector3(0.025, 0.84, 0.025), STEEL)


## A marshal on the outside of the bend `n`, with a yellow flag down and an extinguisher.
func _marshal(lots: Dictionary[int, SurfaceTool], n: Dictionary) -> void:
	var m := maxf(float(n["at"]) - 3.0, 0.0)
	var i := stage._i(m)
	var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * signf(float(n["turn"]))
	var p := stage.point(m) + right * (stage.halves[i] + FENCE_OFF + 1.0)
	var y := _stands_at(p, stage.ys[i])
	if is_nan(y) or not _clear(p, stage.ys[i], FENCE_OFF + 0.5):
		return
	var st := _stretch(lots, m)
	var xf := Transform3D(Basis(Vector3.UP, atan2(right.x, right.y)), Vector3(p.x, y, p.y))
	RallyProps.marshal(st, xf)


# --- the cars that stand -----------------------------------------------------------------------

## A crew's car or its tent, off the road where the data puts it.
func _crew_car(lots: Dictionary[int, SurfaceTool], row: Dictionary) -> void:
	var at := _at(row["at"])
	var m := float(row["m"])
	var y := _stands_at(at, stage.ys[stage._i(m)])
	if is_nan(y):
		return
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(row["yaw"]))), Vector3(at.x, y, at.y))
	var st := _stretch(lots, m)
	match str(row.get("prop", "")):
		"tent":
			RallyProps.tent(st, xf, Color(str(row["colour"])))
		"screen":
			RallyProps.screen(st, xf)
		"tow":
			RallyProps.tow_truck(st, xf)
		"stall":
			RallyProps.fan_zone(st, xf)
			for k in 5:  # the queue
				var p := xf * Vector3(-0.4 + (k % 2) * 0.35, 0.0, -1.9 - k * 0.7)
				_queue_fan(Vector2(p.x, p.z), Vector2(xf.basis.z.x, xf.basis.z.z), y, m)
		_:
			ShowCars.put(st, str(row["car"]), str(row.get("paint", "")), xf)


## A town's car stood parked in `bay`: a finer one stands there for the run.
func park(bay: Transform3D) -> void:
	for b in _bays:
		if b.origin.distance_squared_to(bay.origin) < 0.25:
			return  # told again: soft_things.gd clears the way anew when the fences' setting changes or a sector comes back
	_bays.append(bay)
	_bays_new = true


func unpark() -> void:
	_bays.clear()
	_bays_new = true


func _draw_parked() -> void:
	_bays_new = false
	for n in _parked:
		n.queue_free()
	_parked.clear()
	for cs in _bay_solids:
		cs.queue_free()
	_bay_solids.clear()
	var lots: Dictionary[Vector2i, SurfaceTool] = {}
	for bay in _bays:
		var p := bay.origin
		var seed := absi(roundi(p.x * 10.0) * 73856093 ^ roundi(p.z * 10.0) * 19349663)
		var c := Vector2i((Vector2(p.x, p.z) / PARKED_LOT).floor())
		if not lots.has(c):
			lots[c] = _begin()
		ShowCars.put(lots[c], EVERYDAY[seed % EVERYDAY.size()], PAINTS[(seed / 13) % PAINTS.size()], bay)
		_collider(Vector3(1.8, 1.4, 4.3), Transform3D(bay.basis, p + Vector3.UP * 0.7))
		_bay_solids.append(_body.get_child(-1))
	for c: Vector2i in lots:
		var n := _piece(self, lots[c], _static_material, "Parked")
		n.add_to_group(MapBuilder.SMALL_CASTERS)  # shadows where the city's own parked cars have them
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(Tiers.value(Tiers.level, "small_shadows", false)) \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end = _parked_reach(n, _above)
		_parked.append(n)


var _bay_solids: Array[Node] = []
var _static_material: Material


func _people(material: Material) -> void:
	for half in 2:
		for lot: int in _crowd[half]:
			var n := _piece(self, _crowd[half][lot], material, "Fans")
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_fans[half].append(n)
		_crowd[half].clear()


## A lighting mast that looks along `face`: a trailer, a pole and four bright panes. No light of its own.
func _mast(st: SurfaceTool, p: Vector2, face: Vector2, near: float) -> void:
	var y := _height(p, near)
	if absf(y - near) > 1.25 or not _clear(p, near, 1.6):
		return
	var xf := Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.y)), Vector3(p.x, y, p.y))
	RallyProps.mast(st, xf)


## Somebody stands within `r` m of `p`.
func fans_near(p: Vector3, r: float) -> bool:
	for at: Vector3 in _fan_spots:
		if at.distance_squared_to(p) < r * r:
			return true
	return false
