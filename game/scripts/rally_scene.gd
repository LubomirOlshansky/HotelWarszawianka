extends "res://scripts/closed_course_scene.gd"
## What a rally stage looks like (rally_stage.gd, rally.gd): low fences with advertising cloths along both sides of the
## way, a start and a finish arch, an oil drum on tyres under a tall flag for each circle, arrows painted round it, block
## people behind the fences and lighting masts. The looks and the parody brands are the Barbórka reel's (F, 2026-12-25).
##
## Cost: as closed_course_scene.gd, one mesh in the models' material a stretch of LOT m, so that what is out of sight costs
## nothing, and no light. People stand in two meshes a stretch, which hop in turn while they cheer (`cheer`); nothing
## moves otherwise.

const RallyStage := preload("res://scripts/rally_stage.gd")

const LOT := 70.0
## The fence stands this far past the road's edge (m), before the city's own kerb posts, and is this high; its solid is the parent's.
const FENCE_OFF := 0.25
const FENCE_H := 1.0
## A fence is left out where another part of the way at the same level comes this near past its own edge (m).
const FENCE_CLEAR := 0.1
## ... or where one already stands (both ways of one road).
const FENCE_TWICE := 1.6
const LEVEL := 2.5
## A cloth is this many blocks long, one brand.
const CLOTH := 4
## The people: past the fence, a row behind the other, one beside the other (m), how many of the places are taken.
const FAN_OFF := 1.7
const FAN_ROW := 0.75
const FAN_STEP := 0.72
const FAN_SHARE := 0.8
const FAN_SEEN := 110.0
const COATS := ["#2b3440", "#5a2c33", "#28443a", "#6b6250", "#3c3a4e", "#7a7f86", "#8e3a2a", "#1f2a3a", "#a08a52"]
const HATS := ["#c8202a", "#f1efe8", "#23262c", "#2f5f8f", "#d9a321", "#3d5a40"]
const SKIN := ["#e0b497", "#d3a283", "#b98563"]
## A hop's height (m) and how many a second.
const HOP := 0.22
const HOP_HZ := 2.3
const BARREL_R := 0.46
const ARCH_CLEAR := 7.4

var stage: RallyStage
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
## The blocks of the cloth being laid: [where, how long].
var _cloth: Array = []
var _dice := RandomNumberGenerator.new()


func build(course: RefCounted, map: Node3D, material: Material, solids: Node3D, ground: Material = null) -> void:
	if _static != null:
		return
	stage = course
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
	for m: Dictionary in stage.stands:
		_stand(lots, m)
	for k: int in lots:
		_piece(self, lots[k], material, "Rally")
	_people(material)
	if ground != null:
		_piece(self, paint, ground, "RallyPaint")
	_static = MeshInstance3D.new()
	add_child(_static)
	show_course(false)


func show_course(on: bool) -> void:
	visible = on
	if _body == null:
		return
	for cs: Node in _body.get_children():
		(cs as CollisionShape3D).disabled = not on
	_cheer = 0.0
	set_process(on)


## The people are drawn as far as the camera in use needs: the city's own stands far above.
func seen_from(above: bool) -> void:
	for half: Array in _fans:
		for n: MeshInstance3D in half:
			n.visibility_range_end = 0.0 if above else FAN_SEEN + n.mesh.get_aabb().size.length() * 0.5


## The people hop for the next `s` seconds.
func cheer(s: float) -> void:
	_cheer = maxf(_cheer, s)


func _process(dt: float) -> void:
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
		lots[k] = _begin()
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


## The fence outside the circle round a barrel.
func _ring_fence(lots: Dictionary[int, SurfaceTool], d: RallyStage.Donut) -> void:
	var line := PackedVector2Array()
	var r := d.r + 3.0 + FENCE_OFF
	for k in ceili(TAU * r) + 3:
		line.append(d.at + Vector2.from_angle(k / r) * r)
	var y := stage.ys[stage._i(d.from + 1.0)]
	# The angle rises: the barrel is on the right, the people on the left.
	_blocks(lots, line, -1.0, func(_k: int) -> float: return y, func(_k: int) -> float: return d.from)


## Blocks of about RAIL_BLOCK m along `line`, where nothing else is in the way; `y_at` and `m_at` by its points.
func _blocks(lots: Dictionary[int, SurfaceTool], line: PackedVector2Array, side: float, y_at: Callable, m_at: Callable) -> void:
	var from := 0
	var n := 0
	var mine: Array = []
	for i in range(1, line.size()):
		if line[from].distance_to(line[i]) < RAIL_BLOCK:
			continue
		var a := line[from]
		var b := line[i]
		var mid := (a + b) * 0.5
		var y := float(y_at.call(from))
		var free := true
		for p: Vector2 in [a, mid, b]:
			free = free and _clear(p, y, FENCE_CLEAR)
		if free and not _stands_near(mid, y):
			var st := _stretch(lots, float(m_at.call(from)))
			_panel(st, a, b, side, y, n)
			mine.append([mid, y])
			n += 1
		else:
			n = ceili(float(n) / CLOTH) * CLOTH  # the next cloth starts anew
		from = i
	for m: Array in mine:
		var c := _cell(m[0])
		var had: Array = _stood.get(c, [])
		had.append(Vector3(m[0].x, m[1], m[0].y))
		_stood[c] = had


## One block: a steel frame with a cloth on the road's side; every CLOTH blocks carry one brand, its name on the second.
func _panel(st: SurfaceTool, a: Vector2, b: Vector2, side: float, y: float, k: int) -> void:
	var brand: Array = stage.cloths[(k / CLOTH) % stage.cloths.size()]
	var from := Vector3(a.x, _height(a, y), a.y)
	var to := Vector3(b.x, _height(b, y), b.y)
	var d := (b - a).normalized()
	var back := Vector3(-d.y, 0, d.x) * side
	var x := (to - from).normalized() * side
	var up := back.cross(x).normalized()
	var xf := Transform3D(Basis(x, up, back), (from + to) * 0.5)
	var long := from.distance_to(to)
	_box(st, xf, Vector3(0, 0.56, 0), Vector3(long + 0.02, 0.86, 0.1), Color(str(brand[1])))
	_box(st, xf, Vector3(0, FENCE_H + 0.03, 0), Vector3(long + 0.02, 0.07, 0.12), STEEL)
	_box(st, xf, Vector3(long * 0.5, 0.06, 0.1), Vector3(0.1, 0.12, 0.8), FOOT)
	if k % CLOTH == 0:
		_cloth.clear()
	_cloth.append([xf, long])
	if _cloth.size() == CLOTH:
		_name_on(st, str(brand[0]), Color(str(brand[2])), side)
	_collider(Vector3(long + 0.1, RAIL_SOLID, 0.4), Transform3D(xf.basis, xf * Vector3(0, RAIL_SOLID * 0.5, 0.16)))


## `text` across the last CLOTH blocks, each letter flat on the block it falls on, so that no bend swallows one.
func _name_on(st: SurfaceTool, text: String, ink: Color, side: float) -> void:
	# The reader on the road reads the blocks of the left fence in the way's order, those of the right one against it.
	var blocks := _cloth.duplicate()
	if side > 0.0:
		blocks.reverse()
	var whole := 0.0
	for b: Array in blocks:
		whole += b[1]
	# In the upper half: from behind the car the road is drawn over the foot of a fence (ground.gdshader).
	var px := minf(0.058, whole * 0.8 / PixelFont.width(text))
	var at := (whole - PixelFont.width(text) * px) * 0.5
	for i in text.length():
		var wide := PixelFont.width(text[i]) * px
		var from := (whole - PixelFont.width(text) * px) * 0.5 + (PixelFont.width(text.left(i + 1)) * px - wide)
		at = from
		for b: Array in blocks:
			if at + wide * 0.5 <= float(b[1]):
				var xf: Transform3D = b[0]
				PixelFont.add_quads(st, text[i], xf * Vector3(float(b[1]) * 0.5 - at, 0.68 + (PixelFont.BODY * 0.5 + 1.5) * px, -0.09), -xf.basis.x, -xf.basis.y, px, ink, Models.FIXED)
				break
			at -= float(b[1])


# --- the barrels -----------------------------------------------------------------------------

func _barrel(d: RallyStage.Donut, material: Material) -> void:
	var s := Models.Shape.new()
	var ink := Models.fin(d.colour)
	var white := Models.fin(WHITE)
	for k in 7:
		var at := Vector3(cos(TAU * k / 7.0), 0.0, sin(TAU * k / 7.0)) * 0.72
		s.box(at + Vector3.UP * 0.16, Vector3(0.5, 0.32, 0.5), Models.fin(BLACK) if k % 2 == 0 else white)
	for k in 4:
		var low := 0.05 + 0.34 * k
		for j in 10:
			var u := Vector3(cos(TAU * j / 10.0), 0.0, sin(TAU * j / 10.0)) * BARREL_R
			var v := Vector3(cos(TAU * (j + 1) / 10.0), 0.0, sin(TAU * (j + 1) / 10.0)) * BARREL_R
			s.quad(u + Vector3.UP * low, v + Vector3.UP * low, v + Vector3.UP * (low + 0.34), u + Vector3.UP * (low + 0.34), ink if k % 2 == 0 else white, u + v)
			if k == 3:
				s.tri(u + Vector3.UP * 1.41, v + Vector3.UP * 1.41, Vector3.UP * 1.41, white, Vector3.UP)
	# The flag, seen over the car from behind it and as a bright spot from above.
	s.box(Vector3(0, 2.4, 0), Vector3(0.07, 2.4, 0.07), Models.fin(STEEL))
	for turn in 2:
		var flat := Vector3(0.62, 1.7, 0.05) if turn == 0 else Vector3(0.05, 1.7, 0.62)
		s.box(Vector3(0, 3.0, 0), flat, Models.fin(d.colour, Models.LIT_SIGN))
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
	for k in 5:
		# A tail bent along the circle, then the head: strips across the way, each its length ahead and half its width.
		var strips := [[0.0, 0.2], [0.8, 0.2], [1.6, 0.2], [2.2, 0.2], [2.2, 0.75], [2.7, 0.42], [3.3, 0.0]]
		for j in strips.size() - 1:
			if strips[j][0] == strips[j + 1][0]:
				continue
			var q := PackedVector3Array()
			for e: Array in [[strips[j], -1.0], [strips[j], 1.0], [strips[j + 1], 1.0], [strips[j + 1], -1.0]]:
				var out := Vector2.from_angle(TAU * k / 5.0 - float(e[0][0]) / d.r)
				var p := d.at + out * (d.r + float(e[0][1]) * float(e[1]))
				q.append(Vector3(p.x, _height(p, near) + PAINT_Y, p.y))
			if (q[1] - q[0]).cross(q[2] - q[0]).y > 0.0:
				q.reverse()
			for i: int in [0, 1, 2, 0, 2, 3]:
				paint.set_color(Color("#ffd84a"))
				paint.set_normal(Vector3.UP)
				paint.set_uv(PAINT_UV)
				paint.add_vertex(q[i])


# --- the arches ------------------------------------------------------------------------------

## An inflated arch over the way at `m` with `words` on it, for who comes against the way and with it, and a chequered line under it.
func _arch(st: SurfaceTool, paint: SurfaceTool, m: float, words: Array) -> void:
	var at := stage.point(m)
	var y := stage.ys[stage._i(m)]
	var xf := Transform3D(Basis(Vector3.UP, stage.yaws[stage._i(m)]), Vector3(at.x, _height(at, y), at.y))
	var half := stage.half_at(m) + 1.6
	var blue := Color("#1d3f8c")
	for x: float in [-half, half]:
		for k in 5:
			_box(st, xf, Vector3(x, 0.85 + k * 1.7, 0), Vector3(1.3, 1.7, 1.3), blue if k % 2 == 0 else WHITE)
		_collider(Vector3(1.3, 3.0, 1.3), Transform3D(xf.basis, xf * Vector3(x, 1.5, 0)))
	_box(st, xf, Vector3(0, ARCH_CLEAR + 1.0, 0), Vector3(half * 2.0 + 1.3, 2.0, 1.3), blue)
	for face: float in [-1.0, 1.0]:
		var word := str(words[int(face > 0.0)])
		var px := minf(0.13, (half * 2.0 - 1.0) / PixelFont.width(word))
		PixelFont.add_quads(st, word, xf * Vector3(-face * PixelFont.width(word) * px * 0.5, ARCH_CLEAR + 1.0 + PixelFont.BODY * 0.5 * px + 2.0 * px, face * 0.67),
				xf.basis.x * face, Vector3.DOWN, px, WHITE, Models.LIT_SIGN)
	var cols := roundi(stage.half_at(m) * 2.0 / 0.7)
	for i in cols:
		for row in 3:
			var p := xf * Vector3((i - (cols - 1) * 0.5) * 0.7, 0, (row - 1) * 0.7)
			_paint(paint, Vector3(p.x, _height(Vector2(p.x, p.z), y) + PAINT_Y, p.z), xf.basis, Vector2(0.7, 0.7), WHITE if (i + row) % 2 == 0 else BLACK)


# --- the people ------------------------------------------------------------------------------

var _crowd: Array[Dictionary] = [{}, {}]

## A row of the data: {"barrel": i, "from": deg, "to": deg, "rows": n} round a circle, or {"way": [from, to], "side": 1 / -1, "rows": n};
## "mast": the angles or metres where a lighting mast stands behind them.
func _stand(lots: Dictionary[int, SurfaceTool], row: Dictionary) -> void:
	var rows := int(row["rows"])
	if row.has("barrel"):
		var d := stage.donuts[int(row["barrel"])]
		var near := stage.ys[stage._i(d.from + 1.0)]
		for j in rows:
			var r := d.r + 3.0 + FENCE_OFF + FAN_OFF + j * FAN_ROW
			var a := deg_to_rad(float(row["from"])) + (j % 2) * 0.5 * FAN_STEP / r
			while a < deg_to_rad(float(row["to"])):
				var out := Vector2.from_angle(a)
				_fan(d.at + out * r, -out, near, d.from)
				a += FAN_STEP / r
		for deg: float in row.get("mast", []):
			var out := Vector2.from_angle(deg_to_rad(deg))
			_mast(_stretch(lots, d.from), d.at + out * (d.r + 7.5 + rows * FAN_ROW), -out, near)
		return
	var side := float(row["side"])
	for j in rows:
		var m := float(row["way"][0]) + (j % 2) * 0.5 * FAN_STEP
		while m < float(row["way"][1]):
			var i := stage._i(m)
			var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * side
			_fan(stage.point(m) + right * (stage.halves[i] + FENCE_OFF + FAN_OFF + j * FAN_ROW), -right, stage.ys[i], m)
			m += FAN_STEP
	for m: float in row.get("mast", []):
		var i := stage._i(m)
		var right := Vector2(cos(stage.yaws[i]), -sin(stage.yaws[i])) * side
		_mast(_stretch(lots, m), stage.point(m) + right * (stage.halves[i] + 3.6 + rows * FAN_ROW), -right, stage.ys[i])


## Somebody at `p` who looks along `face`, unless the way, a slope or a gap in the row is there.
func _fan(p: Vector2, face: Vector2, near: float, m: float) -> void:
	p += Vector2(_dice.randf_range(-0.12, 0.12), _dice.randf_range(-0.12, 0.12))
	if _dice.randf() > FAN_SHARE or not _clear(p, near, FENCE_OFF + 0.7):
		return
	var y := _height(p, near)
	if absf(y - near) > 0.9:
		return
	if _fan_spots.is_empty() or _fan_spots[-1].distance_to(Vector3(p.x, y, p.y)) > 6.0:
		_fan_spots.append(Vector3(p.x, y, p.y))
	var lot := int(m / LOT)
	var half := _dice.randi() % 2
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
	match _dice.randi() % 9:
		0, 1, 2:  # both arms up
			for x: float in [-0.32, 0.32]:
				_box(st, xf, Vector3(x, 1.6, 0), Vector3(0.14, 0.62, 0.16), coat)
		3:  # a flag
			_box(st, xf, Vector3(0.34, 1.9, 0), Vector3(0.05, 1.5, 0.05), STEEL)
			_box(st, xf, Vector3(0.34, 2.52, 0.4), Vector3(0.05, 0.28, 0.8), WHITE)
			_box(st, xf, Vector3(0.34, 2.24, 0.4), Vector3(0.05, 0.28, 0.8), RED)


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
	_box(st, xf, Vector3(0, 0.6, 0), Vector3(1.2, 0.8, 1.7), Color("#8d8461"))
	_box(st, xf, Vector3(0, 0.45, 1.3), Vector3(0.1, 0.1, 1.0), STEEL)
	for x: float in [-0.68, 0.68]:
		_box(st, xf, Vector3(x, 0.3, 0), Vector3(0.16, 0.6, 0.6), BLACK)
	_box(st, xf, Vector3(0, 4.0, 0), Vector3(0.16, 6.4, 0.16), STEEL)
	for x: float in [-0.72, -0.24, 0.24, 0.72]:
		_box(st, xf, Vector3(x, 7.25, -0.12), Vector3(0.42, 0.5, 0.2), Color("#fff1cf"), Models.LIT_SIGN)


## Somebody stands within `r` m of `p`.
func fans_near(p: Vector3, r: float) -> bool:
	for at: Vector3 in _fan_spots:
		if at.distance_squared_to(p) < r * r:
			return true
	return false
