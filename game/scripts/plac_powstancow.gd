extends "res://scripts/place.gd"
## Plac Powstańców Warszawy as it is since September 2026 (photos of 12 September 2026 and the
## published site plan, reference only): Ogród Muzyki, the maze garden in the south, and Plac pod
## Pergolami over the car park in the north. The ground (gravel, granite walk, paving stripes) and
## the trees are the map's (tools/powstancow_square.py), the pergola and its glass pavilions a
## landmark site (powstancow.gd `powstancow_pergola`); this adds what stands on the ground: the
## raised beds with rusted steel edges, full of grasses, sage and shrubs; timber benches; the
## instruments anyone may play (chrome drums, tube bells, a xylophone, drum columns), two
## trampolines set in the gravel; bike stands; the red carpet at the hotel; and the people of a
## warm lunch hour (chess, picnics on the lawn, a coffee cart, somebody with a dog).
## Built at runtime on both city paths, poured in the actors' material: no draw call of its own.
## The beds' edges and the instruments stop a car; the rest is drive-through.
##
## Frame: the bank hall's (landmarks/works.gd NBP_O, NBP_A): `u` south along the square, `v` west.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Release := preload("res://scripts/release.gd")  # flags only in a debug run (check_dev_flags)

const O := Vector2(-703.2, -225.0)
const A := Vector2(0.32948, 0.94416)
const RUST := Color("#8c4a2b")
const RUST_TOP := Color("#a8603a")
const SOIL := Color("#5d6b3c")
const CHROME := Color("#c9d0d4")
const STEEL := Color("#4a4f55")
const TUBE := Color("#8693a8")
const TIMBER := Color("#a8693c")
const EDGE_H := 0.5
## How high a bed's solid stands, m, over the drawn edge: the car's box starts 0.2 m up, so against a
## solid as low as the edge the shortest way out of a touch was up, and the car ended in the plants.
const EDGE_SOLID := 1.4
## The raised beds in the frame, corner by corner (OpenStreetMap's own beds; the two it has between
## them that are lawn in the photos stay the map's grass).
const BEDS: Array[PackedVector2Array] = [
	[Vector2(103.0, 70.0), Vector2(103.0, 66.0), Vector2(115.3, 66.0), Vector2(115.3, 70.0)],
	[Vector2(117.9, 69.7), Vector2(117.9, 61.9), Vector2(130.3, 61.9), Vector2(130.3, 69.7)],
	[Vector2(113.1, 58.3), Vector2(130.3, 58.3), Vector2(130.3, 51.6), Vector2(119.1, 51.6), Vector2(119.1, 49.0), Vector2(113.1, 49.0)],
	[Vector2(96.8, 58.3), Vector2(110.5, 58.3), Vector2(110.5, 51.6), Vector2(96.8, 51.6)],
	[Vector2(100.6, 40.5), Vector2(100.6, 49.0), Vector2(106.7, 49.0), Vector2(106.7, 43.8), Vector2(115.4, 43.8), Vector2(115.4, 46.4),
			Vector2(119.1, 46.4), Vector2(119.1, 40.5)],
	[Vector2(89.3, 70.1), Vector2(89.3, 66.0), Vector2(94.3, 66.0), Vector2(94.3, 61.9), Vector2(100.5, 61.9), Vector2(100.5, 70.1)],
	[Vector2(78.2, 58.3), Vector2(94.3, 58.3), Vector2(94.3, 49.0), Vector2(88.2, 49.0), Vector2(88.2, 51.6), Vector2(78.2, 51.6)],
	[Vector2(98.0, 40.5), Vector2(98.0, 46.5), Vector2(94.3, 46.5), Vector2(94.3, 43.8), Vector2(86.9, 43.8), Vector2(86.9, 40.5)],
	[Vector2(12.3, 48.8), Vector2(12.3, 41.4), Vector2(17.5, 41.4), Vector2(17.5, 48.8)],  # 2 m shorter than the map's: room for a car to turn before the pergola's legs
	[Vector2(24.8, 56.2), Vector2(24.8, 52.3), Vector2(37.9, 52.3), Vector2(37.9, 57.5)],
]
## What grows in the beds, picked clump by clump: [colour, radius, height].
const PLANTS := [
	[Color("#8fb04e"), 0.75, 0.8], [Color("#6f9c46"), 0.8, 0.6], [Color("#c8b566"), 0.55, 0.95], [Color("#7d6cb8"), 0.5, 0.75],
	[Color("#4a7a40"), 0.85, 0.7], [Color("#9a86c9"), 0.45, 0.6], [Color("#86a856"), 0.7, 0.55], [Color("#5f8f4c"), 0.8, 0.9],
	[Color("#d98a4a"), 0.35, 0.45],
]
## Timber benches: [u, v, yaw from the frame's u axis].
const BENCHES := [[98.0, 50.6, 0.0], [106.0, 50.6, 0.0], [84.0, 48.0, 0.0], [116.2, 52.6, PI], [92.0, 65.0, 0.0], [109.0, 64.9, 0.0],
		[122.6, 61.0, 0.0], [84.6, 62.5, 0.0], [125.0, 45.0, PI], [16.0, 51.0, PI], [31.0, 51.3, 0.0], [44.0, 51.6, PI], [52.0, 51.6, PI],
		[74.6, 56.0, PI * 0.5], [74.6, 45.0, PI * 0.5]]
## Standing people: [u, v, facing (yaw from the frame), shirt, trousers].
const PEOPLE := [
	[108.6, 47.0, 0.4, "#c8463c", "#2f3540"], [110.6, 46.3, 3.4, "#e8e4d8", "#4a5a78"], [122.0, 48.2, 1.2, "#3f7f9a", "#2b2e35"],
	[90.6, 47.4, 2.2, "#e0b23c", "#37415a"], [100.4, 60.0, 1.6, "#5a6f8f", "#23262c"], [112.0, 60.4, -1.5, "#d9d2c3", "#6a5140"],
	[82.0, 59.6, 1.5, "#7a4f86", "#2d2f36"], [71.8, 52.0, 0.4, "#2f6f58", "#30343c"], [72.7, 52.5, 3.5, "#d86f4a", "#3b4454"],
	[69.0, 47.8, 1.0, "#f0ece0", "#525c6c"], [56.2, 45.0, 1.6, "#394a63", "#22252b"], [43.0, 47.0, 1.6, "#b8483e", "#2f3440"],
	[44.2, 47.4, -1.2, "#86a2b8", "#3a3530"], [49.0, 43.0, 0.2, "#e6dcc4", "#4f4a44"], [22.0, 52.0, 1.5, "#4f8f62", "#2b2f37"],
	[8.0, 48.0, 0.7, "#d8d4ca", "#38425a"], [9.2, 48.9, 3.6, "#c9553f", "#2d2f36"],
]
## Picnics on the long lawn by the street: [u, v, blanket]; two sit on each (from the waist up).
const PICNICS := [[88.6, 33.6, "#c9473d"], [101.2, 32.8, "#3f73a8"], [113.4, 33.2, "#e2c14b"], [125.2, 33.6, "#efe9da"], [82.2, 45.0, "#5b8f6a"]]
## The hotel's red carpet: from its portal (landmarks/powstancow.gd HW_O, HW_A) to the kerb.
const HOTEL := Vector2(-770.5, -190.0)
const HOTEL_OUT := Vector2(0.94386, -0.33035)
## The long car's middle in the square's frame: on the pavement, its side to the kerb (v 62.7).
const LONG_CAR := Vector2(10.9, 63.8)
## Which way its nose points: along the square's A (south), the way this one-way street runs (nose north until 2026-12-24).
const LONG_CAR_TURN := PI
## The window cleaners' cradle: m south of the portal's middle, its floor's height; the cornice it hangs under.
const CRADLE := Vector2(4.6, 37.5)
const CRADLE_ROOF := 54.6

var _st: SurfaceTool
var _summer: SurfaceTool
var _rng := RandomNumberGenerator.new()


func build() -> void:
	_rng.seed = 1944
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_summer = SurfaceTool.new()
	_summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "PlacPowstancowSolids"
	body.set_meta(&"solid", &"prop")
	for ring in BEDS:
		_bed(ring, body)
	for b: Array in BENCHES:
		Props.add_long_bench(_st, _xf(b[0], b[1], b[2]), 1.9)
	_instruments(body)
	_bikes()
	_carpet()
	if not _filmed():  # the reel's own car and cradle move
		_long_car(body)
		_cradle()
	for p: Array in PEOPLE:
		Props.add_person(_st, _xf(p[0], p[1], p[2]), Color(p[3]), Color(p[4]))
	_dog(_xf(101.4, 59.2, 1.6))
	_lunch()
	pour(_st, true, "PlacPowstancow")
	pour_summer(_summer, true, "PlacPowstancowLato")
	part(body)


## The world point of a frame (u, v) on the ground, `up` m over it.
func _at(u: float, v: float, up := 0.0) -> Vector3:
	var p := O + A * u + Vector2(-A.y, A.x) * v
	return Vector3(p.x, map.ground_height(p.x, p.y) + up, p.y)


## A transform standing at (u, v), its x axis turned `yaw` from the frame's u axis.
func _xf(u: float, v: float, yaw := 0.0, up := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-A.y, A.x) + yaw), _at(u, v, up))


## One raised bed: the rusted edge round it (its outer face, the rim), the soil and the plants.
func _bed(ring: PackedVector2Array, body: StaticBody3D) -> void:
	var top := -INF
	for c in ring:
		top = maxf(top, _at(c.x, c.y).y)
	top += EDGE_H
	var centre := Vector2.ZERO
	for c in ring:
		centre += c / ring.size()
	var inner: PackedVector2Array = Geometry2D.offset_polygon(ring, -0.1, Geometry2D.JOIN_MITER)[0]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		var n2 := (b - a).orthogonal().normalized()
		if Geometry2D.is_point_in_polygon(mid + n2 * 0.05, ring):
			n2 = -n2
		var out := _dir(n2)
		var pa := _at(a.x, a.y, -0.1)
		var pb := _at(b.x, b.y, -0.1)
		var qa := Vector3(pa.x, top, pa.z)
		var qb := Vector3(pb.x, top, pb.z)
		Props.tri(_st, pa, pb, qb, out, RUST)
		Props.tri(_st, pa, qb, qa, out, RUST)
		var ia := _at((a - n2 * 0.1).x, (a - n2 * 0.1).y)
		var ib := _at((b - n2 * 0.1).x, (b - n2 * 0.1).y)
		ia.y = top
		ib.y = top
		Props.tri(_st, qa, qb, ib, Vector3.UP, RUST_TOP)
		Props.tri(_st, qa, ib, ia, Vector3.UP, RUST_TOP)
	var idx := Geometry2D.triangulate_polygon(inner)
	for k in range(0, idx.size(), 3):
		var t: Array[Vector3] = []
		for j in 3:
			var p := _at(inner[idx[k + j]].x, inner[idx[k + j]].y)
			t.append(Vector3(p.x, top - 0.06, p.z))
		Props.tri(_st, t[0], t[1], t[2], Vector3.UP, SOIL)
	_plants(inner, top - 0.08)
	for piece: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(ring):
		var pts := PackedVector3Array()
		for c in piece:
			var p := _at(c.x, c.y)
			pts.append(Vector3(p.x, top - EDGE_H - 0.3, p.z))
			pts.append(Vector3(p.x, top - EDGE_H + EDGE_SOLID, p.z))
		var shape := CollisionShape3D.new()
		var hull := ConvexPolygonShape3D.new()
		hull.points = pts
		shape.shape = hull
		body.add_child(shape)


## A frame direction as a world one.
func _dir(d: Vector2) -> Vector3:
	var p := A * d.x + Vector2(-A.y, A.x) * d.y
	return Vector3(p.x, 0.0, p.y)


## Clumps on a jittered grid, the same kinds drifting together (a wave picks the kind): each a
## five-sided tuft.
func _plants(ring: PackedVector2Array, y: float) -> void:
	var box := Rect2(ring[0], Vector2.ZERO)
	for c in ring:
		box = box.expand(c)
	var u := box.position.x + 0.5
	while u < box.end.x:
		var v := box.position.y + 0.5
		while v < box.end.y:
			var at := Vector2(u + _rng.randf_range(-0.35, 0.35), v + _rng.randf_range(-0.35, 0.35))
			var drift := sin(u * 0.55) + cos(v * 0.7 + u * 0.2)
			var pick: Array = PLANTS[posmod(floori(drift * 2.2) + _rng.randi_range(0, 2), PLANTS.size())]
			if _filmed("_winter"):  # no sage in December: the clumps stand dry
				pick = [Color("#8f7f5c").lerp(Color("#6b5a44"), (pick[0] as Color).b), pick[1], pick[2]]
			var r: float = pick[1] * _rng.randf_range(0.85, 1.15)
			var clear := Geometry2D.is_point_in_polygon(at, ring)
			for i in ring.size():
				clear = clear and Geometry2D.get_closest_point_to_segment(at, ring[i], ring[(i + 1) % ring.size()]).distance_to(at) > r * 0.45
			if clear:
				_tuft(at, y, r, pick[2] * _rng.randf_range(0.8, 1.2), pick[0])
				count += 1
			v += 1.25
		u += 1.25


func _tuft(at: Vector2, y: float, r: float, h: float, col: Color) -> void:
	var c := _at(at.x, at.y)
	var tip := Vector3(c.x, y + h, c.z)
	var turn := _rng.randf_range(0.0, TAU)
	for k in 5:
		var a := turn + TAU * k / 5.0
		var b := turn + TAU * (k + 1) / 5.0
		var m := (a + b) * 0.5
		Props.tri(_st, Vector3(c.x + cos(a) * r, y, c.z + sin(a) * r), Vector3(c.x + cos(b) * r, y, c.z + sin(b) * r), tip,
				Vector3(cos(m) * h, r, sin(m) * h).normalized(), col.darkened(0.1) if k % 2 == 0 else col)


## A box in a transform's own axes.
func _xb(st: SurfaceTool, xf: Transform3D, at: Vector3, size: Vector3, col: Color) -> void:
	Props.obox(st, xf * at, xf.basis, size, col)


## The garden's instruments and the trampolines (photos): three chrome drums on forked legs, a rack
## of tube bells, a low xylophone, a pair of drum columns.
func _instruments(body: StaticBody3D) -> void:
	for d: Vector2 in [Vector2(109.0, 48.4), Vector2(110.4, 48.9), Vector2(93.2, 47.9)]:
		var xf := _xf(d.x, d.y, 0.3)
		for side: float in [-1.0, 1.0]:
			Props.beam(_st, xf * Vector3(side * 0.1, 0.0, 0.0), xf * Vector3(side * 0.36, 0.95, 0.0), 0.07, 0.07, CHROME)
		_xb(_st, xf, Vector3(0, 1.0, 0), Vector3(0.95, 0.12, 0.62), CHROME)
		_xb(_st, xf, Vector3(0, 1.05, 0), Vector3(0.62, 0.12, 0.95), CHROME.lightened(0.1))
	var bells := _xf(121.4, 47.6, 0.0)
	for side: float in [-1.0, 1.0]:
		_xb(_st, bells, Vector3(side * 1.2, 1.1, 0), Vector3(0.1, 2.2, 0.1), STEEL)
	_xb(_st, bells, Vector3(0, 2.15, 0), Vector3(2.4, 0.1, 0.12), STEEL)
	for k in 9:
		var tall := 1.55 - 0.1 * k
		_xb(_st, bells, Vector3(-0.96 + 0.24 * k, 2.05 - tall * 0.5, 0), Vector3(0.1, tall, 0.1), TUBE)
	_solid(body, bells, Vector3(2.6, 2.2, 0.4))
	var xylo := _xf(85.4, 48.9, 0.2)
	for side: float in [-1.0, 1.0]:
		_xb(_st, xylo, Vector3(side * 0.6, 0.36, 0), Vector3(0.12, 0.72, 0.12), CHROME)
	for k in 9:
		_xb(_st, xylo, Vector3(-0.88 + 0.22 * k, 0.77, 0), Vector3(0.16, 0.05, 0.75 - 0.045 * k), CHROME.lightened(0.15))
	for k in 3:
		var drum := _xf(107.6 + 0.6 * k, 47.9 + 0.2 * k, 0.4 * k)
		var tall := 0.75 + 0.18 * k
		_xb(_st, drum, Vector3(0, tall * 0.5 + 0.02, 0), Vector3(0.4, tall + 0.04, 0.4), TUBE)
		_xb(_st, drum, Vector3(0, tall + 0.03, 0), Vector3(0.46, 0.08, 0.46), STEEL)
	for t: Vector2 in [Vector2(116.9, 63.6), Vector2(116.9, 66.6)]:
		var xf := _xf(t.x, t.y)
		_xb(_st, xf, Vector3(0, 0.05, 0), Vector3(1.75, 0.1, 1.75), Color("#9da1a3"))
		_xb(_st, xf, Vector3(0, 0.09, 0), Vector3(1.4, 0.1, 1.4), Color("#2a2d31"))
	Props.add_person(_st, _xf(116.9, 63.6, 0.6, 0.14), Color("#e86f3c"), Color("#3a62a0"))


func _solid(body: StaticBody3D, xf: Transform3D, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(xf.basis, xf.origin + Vector3.UP * size.y * 0.5)
	body.add_child(shape)


## The bike stands south of the car park's pavilion: eight hoops, five bikes left at them.
func _bikes() -> void:
	const PAINTS: Array[Color] = [Color("#c8463c"), Color("#2f6f9a"), Color("#e8e4d8"), Color("#3a3d42"), Color("#5fa36a")]
	for k in 8:
		var xf := _xf(66.8, 41.4 + 0.95 * k, 0.0)
		for side: float in [-1.0, 1.0]:
			_xb(_st, xf, Vector3(side * 0.35, 0.4, 0), Vector3(0.06, 0.8, 0.06), STEEL)
		_xb(_st, xf, Vector3(0, 0.8, 0), Vector3(0.76, 0.06, 0.06), STEEL)
		if k % 3 == 2:
			continue
		var paint := PAINTS[k % PAINTS.size()]
		for side: float in [-1.0, 1.0]:
			_xb(_st, xf, Vector3(side * 0.52 + 0.2, 0.34, 0.24), Vector3(0.62, 0.62, 0.05), Color("#26282c"))
		_xb(_st, xf, Vector3(0.2, 0.67, 0.24), Vector3(0.95, 0.08, 0.06), paint)
		_xb(_st, xf, Vector3(-0.1, 0.86, 0.24), Vector3(0.24, 0.07, 0.14), Color("#2c2620"))
		_xb(_st, xf, Vector3(0.66, 0.96, 0.24), Vector3(0.06, 0.06, 0.5), STEEL)


## The hotel's guest arrives: a red carpet to the kerb, brass posts, a doorman either side.
func _carpet() -> void:
	var side := Vector2(-HOTEL_OUT.y, HOTEL_OUT.x)
	var yaw := atan2(-HOTEL_OUT.y, HOTEL_OUT.x)
	# One straight cloth from the porch's step (landmarks/powstancow.gd lays the runner inside) to the kerb, held over
	# the highest bump under it: pieces at their own heights showed the pavement in the joints (2026-12-27).
	# It ends short of the guest's long car; a filmed reel's car stops further out, so there it runs on to it.
	var posts := 6 if _filmed() else 5
	var from := HOTEL + side * -0.4 + HOTEL_OUT * 3.3
	var to := HOTEL + side * -0.4 + HOTEL_OUT * (11.45 if _filmed() else 10.1)
	var ya := _cloth_ground(from, side)
	var yb := _cloth_ground(to, side)
	var bump := 0.0
	for k in 13:
		var t := k / 12.0
		bump = maxf(bump, _cloth_ground(from.lerp(to, t), side) - lerpf(ya, yb, t))
	var a := Vector3(from.x, ya + bump, from.y)
	var b := Vector3(to.x, yb + bump, to.y)
	var along := (b - a).normalized()
	var across := along.cross(Vector3.UP).normalized()
	_xb(_st, Transform3D(Basis(along, across.cross(along), across), (a + b) * 0.5), Vector3(0, 0.05, 0), Vector3(a.distance_to(b), 0.06, 2.0), Color("#b3262b"))
	for k in posts:
		var p := HOTEL + side * -0.4 + HOTEL_OUT * (4.0 + 1.35 * k)
		var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _cloth_ground(p, side), p.y))
		for s: float in [-1.0, 1.0]:
			_xb(_st, xf, Vector3(0, 0.5, s * 1.3), Vector3(0.1, 1.0, 0.1), Color("#d8b04a"))
			if k < posts - 1:
				_xb(_st, xf, Vector3(0.675, 0.86, s * 1.3), Vector3(1.3, 0.06, 0.05), Color("#8e1f25"))
	for s: float in [-1.0, 1.0]:
		var p := HOTEL + side * (-0.4 + s * 2.1) + HOTEL_OUT * 4.6
		Props.add_person(_st, Transform3D(Basis(Vector3.UP, yaw - PI * 0.5), Vector3(p.x, map.ground_height(p.x, p.y), p.y)),
				Color("#5b1f2a"), Color("#1f2024"))


## The highest ground across the carpet at `p`: the drawn pavement lies over the measured ground here.
func _cloth_ground(p: Vector2, side: Vector2) -> float:
	var y: float = map.ground_height(p.x, p.y)
	if map.has_method("_drawn_height"):
		for w: float in [-0.95, 0.0, 0.95]:
			y = maxf(y, map._drawn_height(p.x + side.x * w, p.y + side.y * w))
	return y


## A black dog on a lead, trotting beside its owner.
func _dog(xf: Transform3D) -> void:
	var coat := Color("#26241f")
	_xb(_st, xf, Vector3(0, 0.42, 0), Vector3(0.62, 0.24, 0.22), coat)
	_xb(_st, xf, Vector3(0.38, 0.6, 0), Vector3(0.24, 0.22, 0.2), coat)
	_xb(_st, xf, Vector3(0.53, 0.56, 0), Vector3(0.12, 0.1, 0.12), Color("#5a4630"))
	_xb(_st, xf, Vector3(-0.38, 0.6, 0), Vector3(0.06, 0.26, 0.06), coat)
	for x: float in [-0.24, 0.24]:
		for z: float in [-0.08, 0.08]:
			_xb(_st, xf, Vector3(x, 0.15, z), Vector3(0.08, 0.3, 0.08), coat)


## What only a warm day has: picnics on the lawn, chess in the shade of the pergola, the coffee
## cart with its tables.
func _lunch() -> void:
	const SHIRTS: Array[Color] = [Color("#e9e4d6"), Color("#c65a42"), Color("#48779a"), Color("#d9b14a"), Color("#6d5a8c"), Color("#5f8f6a")]
	for k in PICNICS.size():
		var p: Array = PICNICS[k]
		var xf := _xf(p[0], p[1], 0.35 * (k % 3 - 1))
		_xb(_summer, xf, Vector3(0, 0.05, 0), Vector3(2.2, 0.05, 1.7), Color(p[2]))
		_xb(_summer, xf, Vector3(0.1, 0.18, 0.1), Vector3(0.45, 0.24, 0.3), Color("#a8793f"))
		for s: float in [-1.0, 1.0]:
			var sit := xf * Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.7, -0.72, 0.15 * s))
			Props.add_person(_summer, sit, SHIRTS[(k * 2 + int(s > 0.0)) % SHIRTS.size()], Color("#39424f"))
	for k in 2:
		var xf := _xf(46.5 + 3.2 * k, 45.6, 0.0)
		_xb(_summer, xf, Vector3(0, 0.36, 0), Vector3(0.24, 0.72, 0.24), Color("#8f8d88"))
		_xb(_summer, xf, Vector3(0, 0.75, 0), Vector3(0.85, 0.08, 0.85), Color("#e8e2d2"))
		_xb(_summer, xf, Vector3(0, 0.8, 0), Vector3(0.5, 0.04, 0.5), Color("#33302c"))
		for s: float in [-1.0, 1.0]:
			_xb(_summer, xf, Vector3(s * 0.85, 0.22, 0), Vector3(0.42, 0.44, 0.42), Color("#8f8d88"))
			Props.add_person(_summer, xf * Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.85, -0.42, 0)),
					SHIRTS[(k + 2 * int(s > 0.0)) % SHIRTS.size()], Color("#2f3440"))
	Props.add_ice_cream_cart(_summer, _xf(72.6, 47.6, PI * 0.5), Color("#2f6f58"))
	for c: Vector2 in [Vector2(70.0, 44.0), Vector2(73.6, 43.4), Vector2(69.4, 55.6)]:
		Props.add_cafe_set(_summer, _xf(c.x, c.y, 0.2), Color("#f1ebdc"))


## The vehicles standing at a kerb: [name, map x,z, heading]. check_place_scripts.gd holds them to the lane beside them.
static func standing() -> Array:
	var side := Vector2(-A.y, A.x)
	return [["the guest's long car", O + A * LONG_CAR.x + side * LONG_CAR.y, -A.rotated(LONG_CAR_TURN)]]


## The guest's long black car, two wheels up on the pavement at the end of the carpet, and its driver.
func _long_car(body: StaticBody3D) -> void:
	var xf := _xf(LONG_CAR.x, LONG_CAR.y, LONG_CAR_TURN)
	var paint := Color("#1d2026")
	var glass := Color("#5f7380")
	_xb(_st, xf, Vector3(0, 0.62, 0), Vector3(6.9, 0.5, 1.86), paint)
	_xb(_st, xf, Vector3(0, 0.34, 0), Vector3(6.6, 0.16, 1.78), paint.darkened(0.3))
	_xb(_st, xf, Vector3(0.2, 1.06, 0), Vector3(4.5, 0.42, 1.58), glass)
	_xb(_st, xf, Vector3(0.2, 1.31, 0), Vector3(4.2, 0.1, 1.5), paint)
	for x: float in [-1.55, -0.3, 0.95]:   # the pillars between the long row of windows
		_xb(_st, xf, Vector3(x, 1.03, 0), Vector3(0.12, 0.54, 1.68), paint)
	for x: float in [-2.35, 2.35]:
		for z: float in [-0.86, 0.86]:
			_xb(_st, xf, Vector3(x, 0.33, z), Vector3(0.66, 0.66, 0.24), Color("#17181a"))
			_xb(_st, xf, Vector3(x, 0.33, z + signf(z) * 0.09), Vector3(0.34, 0.34, 0.14), CHROME)
	for x: float in [-3.42, 3.42]:
		_xb(_st, xf, Vector3(x, 0.48, 0), Vector3(0.16, 0.12, 1.8), CHROME)
		for z: float in [-0.68, 0.68]:
			_xb(_st, xf, Vector3(x, 0.7, z), Vector3(0.14, 0.16, 0.34), Color("#f3ecd2") if x < 0.0 else Color("#a32222"))
	_solid(body, xf, Vector3(6.9, 1.4, 1.9))
	Props.add_person(_st, _xf(LONG_CAR.x + 2.6, LONG_CAR.y + 1.7, PI), Color("#23262d"), Color("#17191d"))


## Whether a hotel reel is being filmed (still_reel.gd, `--reel=still,hotel_warszawa...`), or its version `which`.
static func _filmed(which := "") -> bool:
	for a in Release.game_args():
		if a.begins_with("--reel=still,hotel_warszawa" + which):
			return true
	return false


## The window cleaners' cradle on the tower's front, hung under the great cornice, two
## cleaners at the rail and their buckets.
func _cradle() -> void:
	var along := Vector2(-HOTEL_OUT.y, HOTEL_OUT.x)
	var p := HOTEL + along * CRADLE.x + HOTEL_OUT * 0.95
	var foot: float = map.ground_height(HOTEL.x, HOTEL.y)
	var xf := Transform3D(Basis(Vector3.UP, atan2(-along.y, along.x)), Vector3(p.x, foot + CRADLE.y, p.y))
	var orange := Color("#e0702c")
	_xb(_summer, xf, Vector3(0, 0.06, 0), Vector3(4.4, 0.12, 0.8), STEEL)
	for z: float in [-0.38, 0.38]:
		_xb(_summer, xf, Vector3(0, 0.55, z), Vector3(4.4, 0.4 if z * _front_side(xf) > 0.0 else 0.1, 0.06), orange)
		_xb(_summer, xf, Vector3(0, 1.08, z), Vector3(4.4, 0.08, 0.07), orange)
	var roof := CRADLE_ROOF - CRADLE.y
	for x: float in [-2.16, 2.16]:
		_xb(_summer, xf, Vector3(x, 0.62, 0), Vector3(0.1, 1.1, 0.76), orange)
		_xb(_summer, xf, Vector3(x, (roof + 1.17) * 0.5, 0), Vector3(0.07, roof - 1.17, 0.07), Color("#33363a"))
	for k in 2:
		var turn := Basis(Vector3.UP, 0.0 if _front_side(xf) > 0.0 else PI)
		Props.add_person(_summer, xf * Transform3D(turn, Vector3(-1.0 + 2.0 * k, 0.13, 0)), Color("#f0c23a"), Color("#2f4a6d"))
	_xb(_summer, xf, Vector3(0.1, 0.27, 0.1), Vector3(0.3, 0.3, 0.3), Color("#3f86b8"))


## +1 where the transform's z axis points away from the hotel, else -1.
func _front_side(xf: Transform3D) -> float:
	return signf(xf.basis.z.dot(Vector3(HOTEL_OUT.x, 0.0, HOTEL_OUT.y)))
