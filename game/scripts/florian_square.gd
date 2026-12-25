extends "res://scripts/place.gd"
## The square before St Florian's Cathedral (Plac Weteranów 1863 roku and the church forecourt;
## docs/landmarks/specs/florianska_houses.md "The square"): the red and cream diamond paving that runs
## from al. Solidarności to the doors, the flower beds beside it, Father Skorupka's statue on its tall
## granite pedestal, benches, lamps, the blue bay on ul. Floriańska, the beer garden in the park over the
## street, people, and a summer wedding coming out of the church. The lawns, trees, parked cars and the
## fence are the map's (tools/florian_ground.py).
## From the 3D view and street photos (Mapillary; local refs only). Static, in the actors' material
## through `pour`: one draw call with the sector's other places, no colliders but the statue's.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

## People are drawn about two thirds larger than life, as in the other places (towarowa22_life.gd).
const PERSON := 1.6
## The church's doors and the way out of them, and the paved walk's direction towards the avenue.
const DOORS := Vector2(434.9, -1980.8)
const OUT := Vector2(-0.8522, -0.5232)
const WALK_DIR := Vector2(-0.854, -0.52)

const PAVED: Array = [
	# the walk through the lawns
	[Vector2(421.6, -2002.6), Vector2(391.6, -2020.8), Vector2(387.0, -2013.4), Vector2(414.6, -1996.4)],
	# the forecourt, from Floriańska's end to the street behind the tower
	[Vector2(437.0, -2010.6), Vector2(414.6, -2013.6), Vector2(406.0, -1998.6), Vector2(416.0, -1984.4),
			Vector2(427.4, -1974.6), Vector2(432.6, -1983.4), Vector2(436.4, -1996.0)],
]
const BRICK := Color("#a5786a")
const CREAM := Color("#cdbfa4")
const CELL := 2.3

const GRANITE := Color("#8d8b87")
const FIGURE := Color("#c9c6bd")
const STATUE := Vector2(414.41, -2006.28)
## The statue's two granite steps and its pedestal, each from the ground up (m): drawn and solid at one
## width. The bottom step stops a car, so its wall is as tall as a bumper: the car's box starts 0.2 m up,
## and a wall only as tall as the 0.4 m step would catch no more than its lower edge.
const STATUE_STEPS: Array[Vector3] = [Vector3(4.2, 0.4, 4.2), Vector3(3.2, 0.75, 3.2)]
const STATUE_PEDESTAL := Vector3(1.9, 4.74, 1.9)
const STATUE_STOP := 1.0

## [centre, half length along the walk, half width, flower colours]
const BEDS: Array = [
	[Vector2(396.0, -2020.6), 6.6, 1.5, ["#6b3f58", "#c9a63c"]],
	[Vector2(405.4, -2017.6), 3.6, 1.7, ["#c9a63c", "#6b3f58"]],
	[Vector2(389.4, -2007.6), 4.6, 1.1, ["#6b3f58", "#d9c9a8"]],
	[Vector2(400.6, -2000.6), 4.2, 1.1, ["#d9c9a8", "#8a5a78"]],
]
## Round shrubs: [centre, radius, colour]
const SHRUBS: Array = [
	[Vector2(403.4, -2022.4), 1.5, "#6b4152"], [Vector2(390.6, -2023.4), 1.2, "#6b4152"],
	[Vector2(421.0, -2025.0), 1.9, "#4f7a3c"], [Vector2(424.0, -2022.2), 1.4, "#5c8a44"],
	[Vector2(398.6, -1997.4), 1.6, "#4a7238"], [Vector2(401.4, -1995.6), 1.2, "#5c8a44"],
	[Vector2(395.0, -1999.0), 1.0, "#6b4152"], [Vector2(385.6, -2004.6), 1.1, "#4f7a3c"],
]
## [centre, looks towards]
const BENCHES: Array = [
	[Vector2(409.4, -2013.4), Vector2(0.52, -0.854)], [Vector2(402.8, -2017.0), Vector2(-0.52, 0.854)],
	[Vector2(396.2, -2008.8), Vector2(-0.52, -0.854)], [Vector2(405.0, -2003.4), Vector2(-0.52, -0.854)],
	[Vector2(423.6, -2013.4), Vector2(0.2, 1.0)], [Vector2(411.6, -1991.8), Vector2(0.8, -0.5)],
]
const LAMPS: Array = [Vector2(410.4, -2010.6), Vector2(393.6, -2020.8), Vector2(388.4, -2011.6),
		Vector2(409.6, -1998.0), Vector2(430.0, -2012.0), Vector2(420.4, -1981.6)]
## People about the square: [at, looks towards, shirt, trousers]
const PEOPLE: Array = [
	[Vector2(396.4, -2014.2), Vector2(0.85, 0.52), "#2a62d1", "#3b3f48"],
	[Vector2(397.2, -2012.8), Vector2(0.85, 0.52), "#f2c12e", "#2d3442"],
	[Vector2(404.0, -2009.6), Vector2(-0.85, -0.52), "#c8282a", "#23262c"],
	[Vector2(411.0, -2009.4), Vector2(0.8, 0.6), "#3a7d44", "#6b5a48"],
	[Vector2(384.6, -2017.8), Vector2(-0.85, -0.52), "#f4f2ec", "#4a5568"],
	[Vector2(383.0, -2015.8), Vector2(-0.85, -0.52), "#e8762a", "#2d3442"],
	[Vector2(431.0, -2016.6), Vector2(0.98, 0.17), "#7a52b8", "#3b3f48"],
	[Vector2(446.0, -2010.6), Vector2(0.98, 0.17), "#4fb3c9", "#2d3442"],
	[Vector2(478.0, -2004.0), Vector2(-0.98, -0.17), "#e8a6b8", "#23262c"],
	[Vector2(503.0, -2016.0), Vector2(0.98, 0.17), "#d9d2c0", "#4a5568"],
	[Vector2(536.0, -2010.6), Vector2(-0.98, -0.17), "#c8282a", "#2d3442"],
	[Vector2(600.0, -1998.6), Vector2(-0.98, -0.17), "#2a62d1", "#6b5a48"],
	[Vector2(664.0, -1984.6), Vector2(0.7, 0.7), "#f2c12e", "#3b3f48"],
	[Vector2(702.0, -1978.0), Vector2(0.6, 0.8), "#f4f2ec", "#2d3442"],
	[Vector2(742.0, -2012.0), Vector2(0.6, -0.8), "#e8762a", "#4a5568"],
	[Vector2(744.6, -2014.6), Vector2(-0.6, 0.8), "#4fb3c9", "#2d3442"],
	[Vector2(760.0, -2009.6), Vector2(-0.8, 0.6), "#3a7d44", "#23262c"],
]
## The guests, on both sides of the way out: metres from the doors along it, metres to its side, dress.
const GUESTS: Array = [
	[7.6, 2.3, "#e58fb0"], [8.9, 2.7, "#3a5a8a"], [10.2, 2.3, "#f0d77a"], [11.5, 2.8, "#4a4f58"], [12.9, 2.4, "#7fb8a4"],
	[7.2, -2.4, "#4a4f58"], [8.5, -2.7, "#c8485a"], [9.9, -2.3, "#8fb3d9"], [11.2, -2.8, "#5a4a72"], [12.6, -2.4, "#e9c9a0"],
	[13.8, 4.0, "#3b3f48"], [14.6, -3.8, "#e58fb0"],
]
const SHADES: Array = ["#c8553d", "#f1e6cc", "#3f6f5a", "#f1e6cc"]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var forecourt := PackedVector2Array(PAVED[1])
	_diamonds(st, forecourt, 0.62)
	for part in Geometry2D.clip_polygons(PackedVector2Array(PAVED[0]), forecourt):
		_diamonds(st, part, 0.3)
	for bed: Array in BEDS:
		_bed(st, bed[0], bed[1], bed[2], bed[3])
	for s: Array in SHRUBS:
		_shrub(st, s[0], s[1], Color(s[2]))
	_statue(st, _xf(STATUE, WALK_DIR))
	for b: Array in BENCHES:
		Props.add_long_bench(st, _xf(b[0], b[1]), 2.2)
		count += 1
	for at: Vector2 in LAMPS:
		Props.add_park_lamp(st, _xf(at, OUT))
		count += 1
	_blue_bay(st)
	for p: Array in PEOPLE:
		_person(st, p[0], p[1], Color(p[2]), Color(p[3]))
	pour(st, true, "FlorianSquare", STATUE)

	# what only stands there in summer: the wedding and the beer garden over the street
	var summer := SurfaceTool.new()
	summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	_wedding(summer)
	for k in SHADES.size():
		var at := Vector2(688.0 + 3.4 * k, -1955.6 + 2.6 * k)
		Props.add_cafe_set(summer, _xf(at, Vector2(0.8, 0.6)), Color(SHADES[k]))
		_person(summer, at + Vector2(0.9, 1.5), Vector2(-0.5, -0.8), Color(PEOPLE[k * 3][2]), Color("#3b3f48"))
	pour_summer(summer, true, "FlorianSquareSummer", STATUE)
	_solid(STATUE, Vector3(STATUE_STEPS[0].x, STATUE_STOP, STATUE_STEPS[0].z))
	_solid(STATUE, STATUE_PEDESTAL)


## The ground point `at`, its -z looking along `face`.
func _xf(at: Vector2, face: Vector2, up := 0.0) -> Transform3D:
	var f := face.normalized()
	var z := Vector3(-f.x, 0.0, -f.y)
	return Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), _on(at, up))


func _on(at: Vector2, up: float) -> Vector3:
	return Vector3(at.x, float(map.ground_height(at.x, at.y)) + up, at.y)


## Square slabs set on their corners along the walk: a cream bed with a brick-red slab in each
## cell, `inset` metres in from its edges (small on the pale forecourt, larger on the walk).
func _diamonds(st: SurfaceTool, poly: PackedVector2Array, inset: float) -> void:
	var a := WALK_DIR.rotated(PI / 4.0).normalized()
	var b := Vector2(-a.y, a.x)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p in poly:
		var q := Vector2(p.dot(a), p.dot(b)) / CELL
		lo = lo.min(q)
		hi = hi.max(q)
	for i in range(floori(lo.x), ceili(hi.x)):
		for j in range(floori(lo.y), ceili(hi.y)):
			var c := (a * (i + 0.5) + b * (j + 0.5)) * CELL
			for layer: Array in [[CELL * 0.5, 0.09, CREAM], [CELL * 0.5 - inset, 0.12, BRICK]]:
				var h: float = layer[0]
				var cell := PackedVector2Array([c + (a + b) * h, c + (b - a) * h, c - (a + b) * h, c + (a - b) * h])
				for part: PackedVector2Array in Geometry2D.intersect_polygons(cell, poly):
					for k in range(1, part.size() - 1):
						Props.tri(st, _on(part[0], layer[1]), _on(part[k], layer[1]), _on(part[k + 1], layer[1]),
								Vector3.UP, layer[2])


## A flower bed along the walk: a dark earth board and rows of flowers in bands of colour.
func _bed(st: SurfaceTool, at: Vector2, half_l: float, half_w: float, colours: Array) -> void:
	var xf := _xf(at, Vector2(-WALK_DIR.y, WALK_DIR.x))
	Props._xbox(st, xf, Vector3(0, 0.1, 0), Vector3(half_l * 2.0, 0.24, half_w * 2.0), Color("#4c6b35"))
	var rows := maxi(2, roundi(half_w * 2.0 / 0.8))
	var n := roundi(half_l * 2.0 / 0.95)
	for r in rows:
		for k in n:
			var x := -half_l + (k + 0.5) * half_l * 2.0 / n
			var z := -half_w + (r + 0.5) * half_w * 2.0 / rows
			var c := Color(colours[(r + k / 4) % colours.size()])
			Props._xbox(st, xf, Vector3(x + 0.12 * (r % 2), 0.34, z), Vector3(0.62, 0.26, 0.5), c.darkened(0.08 * (k % 2)))
	count += 1


## A clipped round shrub: a faceted dome of 8 sides.
func _shrub(st: SurfaceTool, at: Vector2, r: float, colour: Color) -> void:
	var o := _on(at, 0.0)
	var rings: Array = [[r, 0.0], [r * 0.96, r * 0.55], [r * 0.6, r * 1.05]]
	var top := o + Vector3(0, r * 1.25, 0)
	for k in 8:
		var d0 := Vector3(cos(k * TAU / 8.0), 0, sin(k * TAU / 8.0))
		var d1 := Vector3(cos((k + 1) * TAU / 8.0), 0, sin((k + 1) * TAU / 8.0))
		var n := (d0 + d1).normalized()
		for i in 2:
			var p0 := o + d0 * float(rings[i][0]) + Vector3.UP * float(rings[i][1])
			var p1 := o + d1 * float(rings[i][0]) + Vector3.UP * float(rings[i][1])
			var q0 := o + d0 * float(rings[i + 1][0]) + Vector3.UP * float(rings[i + 1][1])
			var q1 := o + d1 * float(rings[i + 1][0]) + Vector3.UP * float(rings[i + 1][1])
			var up := (n + Vector3.UP * (0.1 + 0.6 * i)).normalized()
			Props.tri(st, p0, p1, q1, up, colour)
			Props.tri(st, p0, q1, q0, up, colour)
			if i == 1:
				Props.tri(st, q0, q1, top, (n * 0.4 + Vector3.UP).normalized(), colour.lightened(0.05))
	count += 1


## Father Ignacy Skorupka: a pale stone figure in a cassock, the right arm raised with a cross, on a
## tall granite pedestal that narrows upwards, on two steps.
func _statue(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0, STATUE_STEPS[0].y * 0.5, 0), STATUE_STEPS[0], GRANITE.lightened(0.12))
	Props._xbox(st, xf, Vector3(0, STATUE_STEPS[1].y - 0.2, 0), Vector3(STATUE_STEPS[1].x, 0.4, STATUE_STEPS[1].z), GRANITE.lightened(0.06))
	for k in 4:
		var w := STATUE_PEDESTAL.x - 0.16 * k
		Props._xbox(st, xf, Vector3(0, 1.3 + 0.98 * k, 0), Vector3(w, 1.0, w), GRANITE.darkened(0.03 * (k % 2)))
	Props._xbox(st, xf, Vector3(0, 1.9, -0.95), Vector3(1.0, 0.9, 0.06), Color("#5a5650"))
	Props._xbox(st, xf, Vector3(0, 4.82, 0), Vector3(1.6, 0.16, 1.6), GRANITE.lightened(0.1))
	# the cassock flares to the hem; shoulders, head, the left arm down, the right one up with the cross
	for q: Array in [[5.25, 1.0, 0.8], [5.95, 0.82, 0.64], [6.6, 0.78, 0.54]]:
		Props._xbox(st, xf, Vector3(0, q[0], 0), Vector3(q[1], 0.72, q[2]), FIGURE)
	Props._xbox(st, xf, Vector3(0, 7.02, 0), Vector3(1.0, 0.24, 0.5), FIGURE.lightened(0.08))
	Props._xbox(st, xf, Vector3(0, 7.36, -0.02), Vector3(0.36, 0.42, 0.38), FIGURE.lightened(0.05))
	Props._xbeam(st, xf, Vector3(-0.5, 7.0, 0), Vector3(-0.66, 6.1, -0.12), 0.24, 0.24, FIGURE.darkened(0.06))
	Props._xbeam(st, xf, Vector3(0.46, 7.0, 0), Vector3(0.82, 8.0, -0.3), 0.24, 0.24, FIGURE)
	Props._xbeam(st, xf, Vector3(0.84, 7.9, -0.32), Vector3(0.84, 8.9, -0.32), 0.12, 0.12, FIGURE.lightened(0.1))
	Props._xbeam(st, xf, Vector3(0.54, 8.6, -0.32), Vector3(1.14, 8.6, -0.32), 0.12, 0.12, FIGURE.lightened(0.1))
	count += 1


## The blue bay on Floriańska, with its white frame and cross lines.
func _blue_bay(st: SurfaceTool) -> void:
	var xf := _xf(Vector2(516.3, -2009.0), Vector2(-0.985, -0.175))
	Props._xbox(st, xf, Vector3(0, 0.1, 0), Vector3(2.5, 0.04, 5.4), Color("#e6e9ee"))
	Props._xbox(st, xf, Vector3(0, 0.12, 0), Vector3(2.2, 0.04, 5.1), Color("#2f62b5"))
	for a: float in [-1.0, 1.0]:
		Props._xbeam(st, xf, Vector3(-1.05 * a, 0.15, -2.5), Vector3(1.05 * a, 0.15, 2.5), 0.12, 0.02, Color("#e6e9ee"))


## The wedding: the couple on the way out of the doors, the guests in two rows, petals on the slabs.
func _wedding(st: SurfaceTool) -> void:
	var side := Vector2(-OUT.y, OUT.x)
	var mid := DOORS + OUT * 9.2
	_person(st, mid + side * 0.55, OUT, Color("#23262c"), Color("#1d2025"))
	var bride := mid - side * 0.55
	_person(st, bride, OUT, Color("#fbf7ee"), Color("#fbf7ee"))
	var xf := _xf(bride, OUT)
	for q: Array in [[0.2, 1.9], [0.6, 1.55], [1.0, 1.15]]:
		Props._xbox(st, xf, Vector3(0, q[0] + 0.1, 0.05), Vector3(q[1], 0.42, q[1]), Color("#fbf7ee"))
	Props._xbox(st, xf, Vector3(0, 0.12, 1.5), Vector3(1.0, 0.06, 1.8), Color("#f4efe2"))
	Props._xbox(st, xf, Vector3(0, 1.7, -0.45), Vector3(0.36, 0.3, 0.3), Color("#e58fb0"))
	for g: Array in GUESTS:
		var at: Vector2 = DOORS + OUT * float(g[0]) + side * float(g[1])
		_person(st, at, mid - at, Color(g[2]), Color(g[2]).darkened(0.35))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1888
	for k in 60:
		var at := DOORS + OUT * rng.randf_range(6.5, 14.0) + side * rng.randf_range(-1.7, 1.7)
		Props._xbox(st, _xf(at, OUT), Vector3(0, 0.15, 0), Vector3(0.16, 0.02, 0.16),
				Color(["#f4c6d4", "#fbf7ee", "#e58fb0"][k % 3]))
	count += 1


func _person(st: SurfaceTool, at: Vector2, face: Vector2, shirt: Color, trousers: Color) -> void:
	var paved := PAVED.any(func(p: Array) -> bool: return Geometry2D.is_point_in_polygon(at, PackedVector2Array(p)))
	var xf := _xf(at, face, 0.12 if paved else 0.0)
	xf.basis = xf.basis.scaled_local(Vector3.ONE * PERSON)
	Props.add_person(st, xf, shirt, trousers)
	count += 1


func _solid(at: Vector2, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = _on(at, size.y * 0.5)
	body.rotation.y = atan2(WALK_DIR.x, WALK_DIR.y)
	part(body)
