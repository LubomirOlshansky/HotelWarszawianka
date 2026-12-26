extends "res://scripts/place.gd"
## Street furniture and small scenes around Rynek Mariensztacki. Positions are x east, z south.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Play := preload("res://scripts/park_props_play.gd")

const SQUARE := Vector2(-483, -1364)
const STREET := Vector2(-412, -1348)
const YARD := Vector2(-392, -1318)
const PLAYGROUND := Vector2(-372, -1297)
const BIKES := Vector2(-444.7, -1392.15)  # east of the cycleway bend
const STALL := Vector2(-461.5, -1350.5)
## The three stone tubs stand round the map's own trees.
const PLANTERS := [Vector2(-492.9, -1365.1), Vector2(-477, -1365.9), Vector2(-497, -1352)]
const BENCHES := [Vector2(-501.7, -1346.5), Vector2(-492.7, -1346.5), Vector2(-482.1, -1346.5),
		Vector2(-508.2, -1386.2), Vector2(-489.8, -1387.7)]
const SQUARE_LAMPS := [Vector2(-509.5, -1382.8), Vector2(-501, -1387), Vector2(-458.2, -1388),
		Vector2(-458.2, -1361), Vector2(-474, -1347.8), Vector2(-510, -1347.6)]
const STREET_LAMPS := [Vector2(-435.5, -1346.6), Vector2(-421.5, -1346.8),
		Vector2(-405.3, -1347.7), Vector2(-389.5, -1348.3)]
## The other streets, the lane behind the south row and the car park, which the map gives no lamp at all: a lantern
## every 23 m or so on alternate pavements, clear of lanes, parked cars, trees and walls. Their pools of light, and those
## of the lists above, are "mariensztat" in game/data/garden_lights.json (tools/bake_lights.py).
const QUARTER_LAMPS := [Vector2(-378.2, -1205.9), Vector2(-361.1, -1190.5), Vector2(-198.0, -1322.0), Vector2(-220.0, -1329.2),
		Vector2(-223.8, -1306.5), Vector2(-245.8, -1313.7), Vector2(-252.0, -1291.5), Vector2(-448.4, -1327.5),
		Vector2(-452.4, -1304.8), Vector2(-430.8, -1296.8), Vector2(-437.7, -1274.7), Vector2(-415.7, -1267.6),
		Vector2(-417.4, -1244.5), Vector2(-426.2, -1223.2), Vector2(-449.3, -1226.6), Vector2(-470.0, -1215.2),
		Vector2(-492.9, -1221.0), Vector2(-514.5, -1211.7), Vector2(-539.0, -1213.3), Vector2(-559.0, -1198.9),
		Vector2(-541.8, -1366.2), Vector2(-533.0, -1344.9), Vector2(-547.0, -1326.6), Vector2(-535.8, -1306.4),
		Vector2(-518.0, -1321.1), Vector2(-500.4, -1306.1), Vector2(-483.6, -1321.9), Vector2(-398.2, -1231.6),
		Vector2(-380.0, -1245.7), Vector2(-357.1, -1243.1), Vector2(-344.1, -1262.2), Vector2(-322.6, -1270.8),
		Vector2(-299.6, -1271.2), Vector2(-286.6, -1290.4), Vector2(-322.0, -1356.7), Vector2(-344.2, -1364.0),
		Vector2(-358.5, -1345.9), Vector2(-438.2, -1376.4), Vector2(-295.2, -1231.5), Vector2(-330.5, -1202.6)]
## The low pale wall round the car park behind Bednarska, on its street and school sides.
const LOT_WALL := [[Vector2(-350.0, -1238.7), Vector2(-325.0, -1255.4)], [Vector2(-350.0, -1238.0), Vector2(-332.4, -1204.6)]]
## The coach park under the viaduct, where the Old Town's tour coaches wait: rear, front, paint (metres and
## places from the straight-down view; off the drive through the park).
const COACHES := [[Vector2(-457.4, -1453.8), Vector2(-450.8, -1443.4), "#e9ebea"], [Vector2(-463.2, -1447.5), Vector2(-456.8, -1437.4), "#f0efea"],
		[Vector2(-476.4, -1446.2), Vector2(-465.1, -1442.0), "#e4e7e8"], [Vector2(-468.9, -1434.0), Vector2(-457.6, -1429.9), "#dfe3e6"],
		[Vector2(-464.4, -1428.7), Vector2(-453.6, -1424.5), "#f0efea"], [Vector2(-455.2, -1436.3), Vector2(-448.4, -1426.2), "#eceeec"],
		[Vector2(-449.8, -1442.3), Vector2(-443.4, -1432.1), "#a93a40"]]
# Building 819's front edge, from its footprint. Local -Z points out from the facade.
const BEDNARSKA_FRONT := [Vector2(-379.4, -1221.1), Vector2(-367.1, -1200.5)]
const CORNER_BOLLARDS := [Vector2(-450, -1339.4), Vector2(-450, -1337.7),
		Vector2(-440.9, -1346.1), Vector2(-439.7, -1346.1),
		Vector2(-441.7, -1337.2), Vector2(-439.9, -1337.1)]
const BINS := [Vector2(-472.2, -1389.3), Vector2(-476.6, -1347.6), Vector2(-510.8, -1349.4),
		Vector2(-437.2, -1346.8)]
const METERS := [Vector2(-450.6, -1377), Vector2(-450.5, -1355.8)]
const HYDRANT := Vector2(-441.3, -1349.2)
const COATS := [Color("#a94e40"), Color("#2f5872"), Color("#c7a25e"), Color("#69637f"),
		Color("#578276"), Color("#d0ba98"), Color("#723d54"), Color("#596754")]
const STONE := Color("#b9b0a0")
const IRON := Color("#222528")
const CREAM := Color("#f1e5cc")
const SNOW := Color("#e6edf2")
const WOOD := Color("#875f42")
const SKIN := Color("#dcb391")
const DARK := Color("#39414a")

var _solids: StaticBody3D
var _summer_solids: StaticBody3D


func build() -> void:
	_solids = _body("MariensztatSolids")
	_summer_solids = _body("MariensztatCafeSolids")
	_summer_solids.add_to_group(&"summer_set")
	var square := _tool()
	var snow := _tool()
	for p: Vector2 in SQUARE_LAMPS:
		_lamppost(square, p, 0.0)
	for p: Vector2 in PLANTERS:
		_planter(square, snow, p)
	for p: Vector2 in BENCHES:
		_stone_bench(square, snow, p)
	for p: Vector2 in BINS.slice(0, 3):
		_bin(square, p)
	_chess(square)
	pour(square, true, "MariensztatSquareFurniture", SQUARE)
	var people := _tool()
	_square_people(people)
	pour(people, true, "MariensztatSquareLife", SQUARE)

	var summer := _tool()
	_cafe(summer)
	_flower_stall(summer)
	pour_summer(summer, true, "MariensztatCafeAndFlowers", SQUARE)
	_lit_tree(snow, PLANTERS[0])
	pour_winter(snow, true, "MariensztatWinter", SQUARE)

	var street := _tool()
	for p: Vector2 in STREET_LAMPS:
		_lamppost(street, p, -0.12)
	for i in 9:
		_bollard(street, Vector2(-451.7, -1379.6 + 3.45 * i))
	for p: Vector2 in CORNER_BOLLARDS:
		_bollard(street, p)
	for p: Vector2 in METERS:
		_meter(street, p)
	_bin(street, BINS[-1])
	_hydrant(street)
	_bike_stands(street)
	_lane_gardens(street)
	pour(street, true, "MariensztatStreetFurniture", STREET)

	# Poured by neighbourhood, so each lantern lands in its own sector's mesh.
	for near: Vector2 in [Vector2(-530, -1330), Vector2(-430, -1230), Vector2(-300, -1300)]:
		var lamps := _tool()
		for p: Vector2 in QUARTER_LAMPS:
			if _nearest_quarter(p) == near:
				_street_lantern(lamps, p)
		pour(lamps, true, "MariensztatLanterns", near)

	_lamp_halos()
	var coaches := _tool()
	for c: Array in COACHES:
		_coach(coaches, c[0], c[1], Color(c[2]))
	pour(coaches, true, "MariensztatCoaches", COACHES[0][0])
	var walls := _tool()
	for run: Array in LOT_WALL:
		_low_wall(walls, run[0], run[1])
	pour(walls, true, "MariensztatLotWall", LOT_WALL[0][0])

	var bednarska := _tool()
	_bracket_lamps(bednarska)
	pour(bednarska, true, "BednarskaBracketLamps", BEDNARSKA_FRONT[0])

	var yard := _tool()
	_yard(yard)
	_playground(yard)
	pour(yard, true, "MariensztatYards", YARD)


func _nearest_quarter(p: Vector2) -> Vector2:
	if p.x < -460.0:
		return Vector2(-530, -1330)
	return Vector2(-430, -1230) if p.x < -365.0 else Vector2(-300, -1300)


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.terrain_height(p.x, p.y), p.y))


func _facing(p: Vector2, target: Vector2) -> Transform3D:
	var d := p.direction_to(target)
	return _at(p, atan2(-d.x, -d.y))


func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, col: Color, mat := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, col, mat)


func _beam(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, width: float, col: Color) -> void:
	Props.beam(st, xf * a, xf * b, width, width, col)


## A faceted surface between two horizontal rings, with its upper face when requested.
func _round(st: SurfaceTool, xf: Transform3D, low: Vector2, high: Vector2, sides: int,
		col: Color, cap := false, mat := Models.FIXED) -> void:
	for i in sides:
		var u := Vector2.from_angle(TAU * i / sides)
		var v := Vector2.from_angle(TAU * (i + 1) / sides)
		var a := xf * Vector3(u.x * low.y, low.x, u.y * low.y)
		var b := xf * Vector3(v.x * low.y, low.x, v.y * low.y)
		var c := xf * Vector3(v.x * high.y, high.x, v.y * high.y)
		var d := xf * Vector3(u.x * high.y, high.x, u.y * high.y)
		var n := (d - a).cross(b - a).normalized()
		Props.tri(st, a, b, c, n, col, mat)
		if high.y > 0.0:
			Props.tri(st, a, c, d, n, col, mat)
			if cap:
				Props.tri(st, c, (xf * Vector3(0, high.x, 0)), d,
						xf.basis.y, col, mat)


func _body(label: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.set_meta(&"solid", &"prop")
	part(body)
	return body


## Vertical faces for low street furniture. A car meets its sides without getting onto a low solid.
func _solid(xf: Transform3D, size: Vector3, body: StaticBody3D) -> void:
	var shape := CollisionShape3D.new()
	var half := Vector2(size.x, size.z) * 0.5
	var ring := [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]
	var faces := PackedVector3Array()
	for i in 4:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 4]
		var lo := Vector3(a.x, -0.12, a.y)
		var hi := Vector3(a.x, size.y, a.y)
		var lo_next := Vector3(b.x, -0.12, b.y)
		var hi_next := Vector3(b.x, size.y, b.y)
		faces.append_array([lo, hi, hi_next, lo, hi_next, lo_next])
	var sides := ConcavePolygonShape3D.new()
	sides.set_faces(faces)
	sides.backface_collision = true
	shape.shape = sides
	shape.transform = xf
	body.add_child(shape)


func _lantern(st: SurfaceTool, xf: Transform3D) -> void:
	_round(st, xf, Vector2(0, 0.105), Vector2(0.12, 0.145), 4, IRON)
	_round(st, xf, Vector2(0.12, 0.132), Vector2(0.48, 0.228), 4, Color("#ffe1a5"), false, Models.LIT_SIGN)
	_round(st, xf, Vector2(0.48, 0.246), Vector2(0.63, 0.082), 4, IRON)
	_round(st, xf, Vector2(0.63, 0.064), Vector2(0.75, 0), 6, IRON)
	for i in 4:
		var d := Vector3.FORWARD.rotated(Vector3.UP, i * PI * 0.5)
		_beam(st, xf, d * 0.143 + Vector3.UP * 0.107, d * 0.231 + Vector3.UP * 0.49, 0.034, IRON)


func _lamppost(st: SurfaceTool, p: Vector2, yaw: float) -> void:
	var xf := _at(p, yaw)
	_round(st, xf, Vector2(-0.02, 0.22), Vector2(0.15, 0.22), 8, IRON)
	_round(st, xf, Vector2(0.15, 0.19), Vector2(0.36, 0.125), 8, IRON)
	_round(st, xf, Vector2(0.36, 0.109), Vector2(1.15, 0.085), 8, IRON)
	_round(st, xf, Vector2(1.15, 0.080), Vector2(4.05, 0.048), 8, IRON)
	_round(st, xf, Vector2(4.05, 0.10), Vector2(4.29, 0), 8, IRON)
	for sign_: float in [-1.0, 1.0]:
		var a := Vector3(0.04 * sign_, 3.52, 0)
		var b := Vector3(0.34 * sign_, 4.09, 0)
		var c := Vector3(0.65 * sign_, 4.17, 0)
		var d := Vector3(0.89 * sign_, 3.99, 0)
		_beam(st, xf, a, b, 0.065, IRON)
		_beam(st, xf, b, c, 0.061, IRON)
		_beam(st, xf, c, d, 0.055, IRON)
		_lantern(st, xf.translated_local(d - Vector3.UP * 0.65))
	_solid(xf, Vector3(0.42, 4.08, 0.42), _solids)


## The plain street version: one lantern on top of a slim post, about a third of the square's twin lamp.
func _street_lantern(st: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p)
	_round(st, xf, Vector2(-0.05, 0.19), Vector2(0.62, 0.12), 6, IRON, true)
	_round(st, xf, Vector2(0.62, 0.075), Vector2(3.62, 0.05), 6, IRON)
	_box(st, xf, Vector3(0, 3.42, 0), Vector3(0.62, 0.06, 0.06), IRON)
	_round(st, xf, Vector2(3.6, 0.09), Vector2(3.74, 0.16), 4, IRON)
	_round(st, xf, Vector2(3.74, 0.15), Vector2(4.16, 0.25), 4, Color("#ffe1a5"), false, Models.LIT_SIGN)
	_round(st, xf, Vector2(4.16, 0.29), Vector2(4.42, 0.06), 4, IRON, true)
	_solid(xf, Vector3(0.34, 4.1, 0.34), _solids)


## One soft halo over each lantern after dark, as the city's street lamps have: one MultiMesh, shown at night.
func _lamp_halos() -> void:
	var heads: Array[Vector3] = []
	for p: Vector2 in SQUARE_LAMPS + STREET_LAMPS:
		heads.append(_at(p).origin + Vector3.UP * 3.75)
	for p: Vector2 in QUARTER_LAMPS:
		heads.append(_at(p).origin + Vector3.UP * 3.95)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Props.halo(4.2, Color(1.0, 0.72, 0.38, 0.8))
	mm.instance_count = heads.size()
	for i in heads.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, heads[i]))
	var halos := MultiMeshInstance3D.new()
	halos.name = "MariensztatLampHalos"
	halos.multimesh = mm
	halos.material_override = Props.glow_material(true)
	halos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halos.add_to_group(&"night_lights")
	part(halos)


## A knee-high wall with a coping, in lengths of about 4 m that follow the ground.
func _low_wall(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	var n := ceili(a.distance_to(b) / 4.0)
	for i in n:
		var from := a.lerp(b, float(i) / n)
		var to := a.lerp(b, float(i + 1) / n)
		var xf := _facing((from + to) * 0.5, to)
		var long := from.distance_to(to)
		_box(st, xf, Vector3(0, 0.2, 0), Vector3(0.34, 0.9, long), STONE)
		_box(st, xf, Vector3(0, 0.7, 0), Vector3(0.5, 0.1, long), STONE.lightened(0.25))
		_solid(xf, Vector3(0.4, 0.75, long), _solids)


## A tour coach at rest: a white shell, a dark band of glass all round, the roof's cooler and hatches.
func _coach(st: SurfaceTool, rear: Vector2, front: Vector2, paint: Color) -> void:
	var xf := _facing((rear + front) * 0.5, front)
	var long := rear.distance_to(front)
	var glass := Color("#2b343b")
	_box(st, xf, Vector3(0, 0.98, 0), Vector3(2.5, 1.2, long), paint)
	_box(st, xf, Vector3(0, 2.07, 0.05), Vector3(2.44, 1.0, long - 0.14), glass)
	_box(st, xf, Vector3(0, 2.9, 0.1), Vector3(2.5, 0.66, long - 0.2), paint)
	_box(st, xf, Vector3(0, 3.33, long * 0.2), Vector3(1.7, 0.24, 2.6), paint.darkened(0.12))
	for z: float in [-0.3, -0.05]:
		_box(st, xf, Vector3(0, 3.27, long * z), Vector3(0.8, 0.1, 0.8), glass.lightened(0.15))
	_box(st, xf, Vector3(0, 1.9, -long * 0.5 + 0.02), Vector3(2.2, 1.5, 0.12), glass)
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(side * 1.26, 0.86, 0), Vector3(0.03, 0.16, long * 0.72), Color("#a93a40") if paint.r > paint.g * 0.98 and paint.g > 0.8 else CREAM)
		for z: float in [-0.29, 0.27]:
			_box(st, xf, Vector3(side * 1.12, 0.48, long * z), Vector3(0.36, 0.98, 0.98), Color("#1d1f22"))
	_solid(xf, Vector3(2.6, 3.2, long), _solids)


func _bracket_lamps(st: SurfaceTool) -> void:
	var along: Vector2 = BEDNARSKA_FRONT[0].direction_to(BEDNARSKA_FRONT[1])
	var out := Vector2(-along.y, along.x)
	for t: float in [0.34, 0.66]:
		var wall: Vector2 = BEDNARSKA_FRONT[0].lerp(BEDNARSKA_FRONT[1], t)
		var xf := _facing(wall, wall + out)
		_box(st, xf, Vector3(0, 3.27, -0.08), Vector3(0.21, 0.44, 0.17), IRON)
		_beam(st, xf, Vector3(0, 3.14, -0.12), Vector3(0, 3.66, -0.57), 0.072, IRON)
		_beam(st, xf, Vector3(0, 3.66, -0.57), Vector3(0, 3.51, -0.80), 0.065, IRON)
		_lantern(st, xf.translated_local(Vector3(0, 2.87, -0.80)))


func _planter(st: SurfaceTool, snow: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p).scaled_local(Vector3(0.86, 1.0, 0.86))
	# Each coping sits level, its base reaches the lowest of the nearby paving samples.
	var foot := 0.0
	for x: float in [-2.5, 2.5]:
		for z: float in [-2.5, 2.5]:
			foot = minf(foot, float(map.terrain_height(p.x + x, p.y + z)) - xf.origin.y)
	_box(st, xf, Vector3(0, foot * 0.5 + 0.18, 0), Vector3(4.92, 0.58 - foot, 4.92), STONE.darkened(0.10))
	# A bench of brown boards runs round the rim.
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(0, 0.565, side * 2.32), Vector3(5.02, 0.27, 0.46), WOOD)
		_box(st, xf, Vector3(side * 2.31, 0.557, 0), Vector3(0.48, 0.28, 4.18), WOOD)
	# The recessed soil and a narrow evergreen bed leave the map tree's trunk clear.
	_box(st, xf, Vector3(0, 0.54, 0), Vector3(4.49, 0.14, 4.49), Color("#5d7048"))
	for i in 7:
		var x := -1.82 + 0.59 * i
		var z := 1.34 + 0.12 * sin(i * 2.0)
		var bush := xf.translated_local(Vector3(x, 0.631, z))
		_round(st, bush, Vector2(-0.03, 0.26), Vector2(0.13, 0.38), 7, Color("#4a6238"))
		_round(st, bush, Vector2(0.13, 0.38), Vector2(0.35 + 0.07 * (i % 3), 0.10), 7,
				Color("#587448").lightened(0.03 * (i % 3)), true)
	_box(snow, xf, Vector3(0, 0.755, -2.21), Vector3(4.79, 0.09, 0.46), SNOW)
	_box(snow, xf, Vector3(-2.25, 0.742, 0.18), Vector3(0.39, 0.08, 4.27), SNOW)
	_solid(_at(p), Vector3(4.3, 0.70, 4.3), _solids)


func _stone_bench(st: SurfaceTool, snow: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p)
	for x: float in [-2.44, 0.0, 2.44]:
		var g := float(map.terrain_height(p.x + x, p.y)) - xf.origin.y - 0.06
		_box(st, xf, Vector3(x, (g + 0.41) * 0.5, 0), Vector3(0.47, 0.41 - g, 0.58), STONE.darkened(0.15))
	_box(st, xf, Vector3(0, 0.45, 0), Vector3(6.6, 0.16, 0.76), STONE)
	_box(st, xf, Vector3(0, 0.35, 0), Vector3(6.51, 0.05, 0.68), STONE.darkened(0.10))
	# The chess players use the central bench. Leave their seats clear of deep snow.
	var drift := 1.55 if p == BENCHES[1] else 5.4
	_box(snow, xf, Vector3((6.6 - drift) * 0.41, 0.562, 0.05), Vector3(drift, 0.072, 0.55), SNOW)
	_solid(xf, Vector3(6.6, 0.53, 0.76), _solids)


func _lit_tree(st: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p).translated_local(Vector3(0.32, 0.61, -0.2))
	_box(st, xf, Vector3.UP * 0.64, Vector3(0.20, 2.72, 0.20), WOOD)
	for i in 3:
		var h := 0.37 + i * 0.56
		var r := 0.96 - i * 0.23
		var waist := Vector2(h + 0.43, r * (1.0 - 0.43 / 0.96))
		_round(st, xf, Vector2(h, r), waist, 9, Color("#315b45").lightened(0.04 * i))
		_round(st, xf, waist, Vector2(h + 0.96, 0), 9, SNOW)
		for k in 9:
			var d := Vector2.from_angle(TAU * (k + 0.5) / 9)
			var y := h + 0.18 + 0.16 * (k % 2)
			var reach := r * cos(PI / 9.0) * (1.0 - (y - h) / 0.96) + 0.016
			var colour := Color("#ffd18a") if k % 3 else Color("#ef9766")
			_box(st, xf, Vector3(d.x * reach, y, d.y * reach), Vector3.ONE * 0.075, colour, Models.LIT_SIGN)


func _cafe(st: SurfaceTool) -> void:
	for i in 5:
		var p := Vector2(-511.5 + i * 2.22, -1337.35 - 0.2 * (i % 2))
		var xf := _at(p)
		_round(st, xf, Vector2(0, 0.26), Vector2(0.06, 0.20), 8, IRON, true)
		_round(st, xf, Vector2(0.035, 0.045), Vector2(0.75, 0.042), 6, IRON)
		_round(st, xf, Vector2(0.73, 0.53), Vector2(0.80, 0.52), 12, CREAM, true)
		_box(st, xf, Vector3(0.26, 0.825, -0.06), Vector3(0.11, 0.055, 0.11), Color("#e5ded5"))
		_solid(xf, Vector3(0.86, 0.80, 0.86), _summer_solids)
		for sign_: float in [-1.0, 1.0]:
			var seat := _facing(p + Vector2(0.10 * sign_, 0.94 * sign_), p)
			_chair(st, seat)
			_solid(seat, Vector3(0.40, 0.91, 0.41), _summer_solids)
			if sign_ == (-1.0 if i % 2 else 1.0):
				_sitter(st, seat, COATS[i] if i % 2 else COATS[i + 2], 0.45)
		if i % 2 == 0:
			_round(st, xf, Vector2(0.79, 0.033), Vector2(2.53, 0.033), 6, IRON)
			_round(st, xf, Vector2(2.16, 1.49), Vector2(2.62, 0), 10, CREAM)
			_round(st, xf, Vector2(2.10, 1.481), Vector2(2.16, 1.49), 10, CREAM.darkened(0.10))


func _chair(st: SurfaceTool, xf: Transform3D) -> void:
	for x: float in [-0.16, 0.16]:
		_box(st, xf, Vector3(x, 0.205, -0.15), Vector3(0.046, 0.41, 0.048), IRON)
		_box(st, xf, Vector3(x, 0.425, 0.17), Vector3(0.041, 0.85, 0.041), IRON)
	_box(st, xf, Vector3(0, 0.423, -0.015), Vector3(0.39, 0.055, 0.40), WOOD)
	_box(st, xf, Vector3(0, 0.77, 0.171), Vector3(0.39, 0.26, 0.048), WOOD)


func _sitter(st: SurfaceTool, xf: Transform3D, coat: Color, y: float) -> void:
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(0.09 * side, y + 0.072, -0.19), Vector3(0.15, 0.17, 0.39), DARK)
		_box(st, xf, Vector3(0.09 * side, (y + 0.16) * 0.5, -0.36), Vector3(0.141, y - 0.027, 0.15), DARK)
		_box(st, xf, Vector3(0.09 * side, 0.055, -0.40), Vector3(0.14, 0.11, 0.24), IRON)
	_box(st, xf, Vector3(0, y + 0.33, 0.017), Vector3(0.405, 0.53, 0.276), coat)
	_box(st, xf, Vector3(0, y + 0.62, -0.013), Vector3(0.126, 0.13, 0.13), SKIN)
	_box(st, xf, Vector3(0, y + 0.78, -0.021), Vector3(0.239, 0.245, 0.235), SKIN)
	_box(st, xf, Vector3(0, y + 0.913, 0.006), Vector3(0.25, 0.078, 0.253), Color("#553e32"))


func _flower_stall(st: SurfaceTool) -> void:
	var xf := _at(STALL)
	for x: float in [-1.18, 1.18]:
		for z: float in [-0.57, 0.57]:
			_box(st, xf, Vector3(x, 1.07, z), Vector3(0.073, 2.14, 0.073), WOOD)
	_box(st, xf, Vector3(0, 0.80, 0), Vector3(2.55, 0.12, 1.28), Color("#68806a"))
	for i in 6:
		var c := Vector3(-1.06 + i * 0.422, 2.2, 0.015)
		_box(st, xf, c, Vector3(0.42, 0.063, 1.64), CREAM if i % 2 == 0 else Color("#a76049"))
		var bucket := xf.translated_local(Vector3(-0.99 + i * 0.395, 0.864, 0.03 + 0.19 * (i % 2)))
		_round(st, bucket, Vector2(0, 0.116), Vector2(0.28, 0.174), 8, Color("#757c7a"), true)
		for k in 5:
			var d := Vector2.from_angle(k * TAU / 5.0 + i * 0.3)
			var tip := Vector3(d.x * 0.13, 0.52 + 0.065 * (k % 3), d.y * 0.13)
			_beam(st, bucket, Vector3(d.x * 0.065, 0.255, d.y * 0.065), tip, 0.017, Color("#4b783e"))
			var flower := bucket.translated_local(tip)
			var petals: Color = [Color("#bd3e43"), Color("#e1a72f"), Color("#da7995")][i % 3]
			_round(st, flower, Vector2(-0.026, 0.025), Vector2(0.039, 0.065), 5, petals)
			_round(st, flower, Vector2(0.039, 0.065), Vector2(0.088, 0.045), 5, petals.lightened(0.09), true)
	var seller := STALL + Vector2(0.15, 0.86)
	Props.add_person(st, _facing(seller, STALL), COATS[4], DARK)
	_solid(xf, Vector3(2.55, 2.14, 1.24), _summer_solids)


func _bollard(st: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p)
	Props.add_ball_top_bollard(st, xf)
	_solid(xf, Vector3(0.16, 0.89, 0.16), _solids)


func _bin(st: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p)
	_round(st, xf, Vector2(0, 0.19), Vector2(0.78, 0.23), 8, Color("#343d3b"))
	_round(st, xf, Vector2(0.78, 0.24), Vector2(0.86, 0.24), 8, IRON)
	_round(st, xf, Vector2(0.81, 0.20), Vector2(0.83, 0.20), 8, Color("#191d1c"), true)
	_box(st, xf, Vector3(0.22, 0.50, 0), Vector3(0.08, 1.0, 0.13), IRON)
	_solid(xf, Vector3(0.48, 0.91, 0.48), _solids)


func _meter(st: SurfaceTool, p: Vector2) -> void:
	var xf := _at(p, -PI * 0.5)
	_box(st, xf, Vector3(0, 0.58, 0), Vector3(0.22, 1.16, 0.19), Color("#28343c"))
	_box(st, xf, Vector3(0, 1.21, -0.02), Vector3(0.29, 0.38, 0.30), Color("#344952"))
	_box(st, xf, Vector3(0, 1.29, -0.180), Vector3(0.165, 0.105, 0.015), Color("#90b9be"))
	_box(st, xf, Vector3(0, 1.525, -0.034), Vector3(0.32, 0.30, 0.28), Color("#3d76a0"))
	_solid(xf, Vector3(0.30, 1.67, 0.29), _solids)


func _hydrant(st: SurfaceTool) -> void:
	var xf := _at(HYDRANT)
	var yellow := Color("#dfae2b")
	_round(st, xf, Vector2(0, 0.184), Vector2(0.12, 0.17), 8, yellow.darkened(0.10))
	_round(st, xf, Vector2(0.12, 0.105), Vector2(0.76, 0.105), 8, yellow)
	_round(st, xf, Vector2(0.76, 0.167), Vector2(0.86, 0.116), 8, yellow, true)
	_box(st, xf, Vector3(0, 0.90, 0), Vector3(0.10, 0.10, 0.11), IRON)
	_box(st, xf, Vector3(0, 0.60, -0.108), Vector3(0.19, 0.17, 0.22), yellow.lightened(0.08))
	_solid(xf, Vector3(0.31, 0.95, 0.32), _solids)


func _hoop(st: SurfaceTool, xf: Transform3D, centre: Vector3, r: float, n: int, width: float, col: Color) -> void:
	for i in n:
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		_beam(st, xf, centre + Vector3(a.x, a.y, 0) * r, centre + Vector3(b.x, b.y, 0) * r, width, col)


func _bike_stands(st: SurfaceTool) -> void:
	for i in 3:
		var p := BIKES + Vector2(i - 1.0, 0)
		var xf := _at(p, PI * 0.5)
		var steel := Color("#718080")
		var a := Vector3(-0.43, 0.74, -0.25)
		var b := Vector3(0.43, 0.74, -0.25)
		_beam(st, xf, a - Vector3.UP * 0.76, a, 0.071, steel)
		_beam(st, xf, a, b, 0.066, steel)
		_beam(st, xf, b, b - Vector3.UP * 0.76, 0.071, steel)
		var frame: Color = [Color("#9d3d34"), Color("#396c80"), Color("#d6b45d")][i]
		for x: float in [-0.55, 0.55]:
			var hub := Vector3(x, 0.34, 0.04)
			_hoop(st, xf, hub, 0.325, 10, 0.043, IRON)
			_beam(st, xf, hub + Vector3.UP * 0.3, hub - Vector3.UP * 0.3, 0.015, steel)
			_beam(st, xf, hub + Vector3.RIGHT * 0.3, hub - Vector3.RIGHT * 0.3, 0.015, steel)
		var crank := Vector3(-0.02, 0.36, 0.04)
		var saddle := Vector3(-0.24, 0.80, 0.04)
		var head := Vector3(0.35, 0.75, 0.04)
		for edge: Array in [[crank, saddle], [saddle, head], [head, crank],
				[head, Vector3(0.55, 0.34, 0.04)], [saddle, Vector3(-0.55, 0.34, 0.04)],
				[crank, Vector3(-0.55, 0.34, 0.04)]]:
			_beam(st, xf, edge[0], edge[1], 0.036, frame)
		_box(st, xf, saddle + Vector3(0, 0.029, 0), Vector3(0.23, 0.064, 0.14), IRON)
		_beam(st, xf, head, head + Vector3(0.08, 0.20, 0), 0.036, steel)
		_box(st, xf, head + Vector3(0.08, 0.21, 0), Vector3(0.05, 0.049, 0.40), IRON)
		_solid(xf, Vector3(1.70, 0.97, 0.60), _solids)


func _side_figure(st: SurfaceTool, xf: Transform3D, coat: Color, left: Vector3, right: Vector3, skirt := false) -> void:
	if skirt:
		_round(st, xf, Vector2(0.07, 0.28), Vector2(0.91, 0.18), 7, coat.darkened(0.28))
	for sign_: float in [-1, 1]:
		_box(st, xf, Vector3(0.112 * sign_, 0.058, -0.046), Vector3(0.155, 0.116, 0.258), IRON)
		if not skirt:
			_box(st, xf, Vector3(0.112 * sign_, 0.487, 0), Vector3(0.152, 0.77, 0.21), DARK)
	_box(st, xf, Vector3(0, 1.15, 0.006), Vector3(0.43, 0.60, 0.285), coat)
	_box(st, xf, Vector3(0, 1.57, 0), Vector3(0.246, 0.245, 0.24), SKIN)
	_box(st, xf, Vector3(0, 1.71, 0.022), Vector3(0.256, 0.082, 0.26), Color("#523b30"))
	for k in 2:
		var sign_ := -1.0 if k == 0 else 1.0
		var hand := left if k == 0 else right
		var elbow := (Vector3(0.236 * sign_, 1.37, 0) + hand) * 0.5 + Vector3(0.059 * sign_, -0.16, 0.055)
		_beam(st, xf, Vector3(0.225 * sign_, 1.38, 0.01), elbow, 0.126, coat)
		_beam(st, xf, elbow, hand, 0.098, coat)
		_box(st, xf, hand, Vector3(0.08, 0.085, 0.09), SKIN)


func _square_people(st: SurfaceTool) -> void:
	var pairs := [
		[Vector2(-510.1, -1367.0), Vector2(-509.0, -1367.5)],
		[Vector2(-508.4, -1381.7), Vector2(-507.4, -1382.1)],
		[Vector2(-487.0, -1385.6), Vector2(-486.1, -1386.5)],
		[Vector2(-482.4, -1357.3), Vector2(-481.5, -1356.3)],
		[Vector2(-459.5, -1354.0), Vector2(-460.1, -1352.9)],
	]
	for i in pairs.size():
		var a: Vector2 = pairs[i][0]
		var b: Vector2 = pairs[i][1]
		Props.add_person(st, _facing(a, b), COATS[i], DARK)
		Props.add_person(st, _facing(b, a), COATS[i + 3], WOOD.darkened(0.35))
	_pram(st)
	_musicians(st)
	_pigeons(st)


func _chess(st: SurfaceTool) -> void:
	var p: Vector2 = BENCHES[1]
	var xf := _at(p)
	for sign_: float in [-1.0, 1.0]:
		var seat := xf.translated_local(Vector3(sign_ * 0.83, 0, -0.06))
		seat = seat.rotated_local(Vector3.UP, -sign_ * 0.62)
		_sitter(st, seat, COATS[2] if sign_ < 0.0 else COATS[6], 0.53)
	_box(st, xf, Vector3(0, 0.565, -0.005), Vector3(0.58, 0.068, 0.56), WOOD.darkened(0.16))
	for j in 8:
		for i in 8:
			var c := Vector3((i - 3.5) * 0.067, 0.605, (j - 3.5) * 0.067)
			var light := (i + j) % 2 == 0
			Props.tri(st, xf * (c + Vector3(-0.0335, 0, -0.0335)), xf * (c + Vector3(0.0335, 0, -0.0335)),
					xf * (c + Vector3(0.0335, 0, 0.0335)), Vector3.UP, CREAM if light else DARK)
			Props.tri(st, xf * (c + Vector3(-0.0335, 0, -0.0335)), xf * (c + Vector3(0.0335, 0, 0.0335)),
					xf * (c + Vector3(-0.0335, 0, 0.0335)), Vector3.UP, CREAM if light else DARK)
			if (j == 0 or j == 2 or j == 5 or j == 7) and (i * 3 + j) % 5 < 3:
				var piece := xf.translated_local(c)
				_round(st, piece, Vector2(0, 0.025), Vector2(0.032 + 0.012 * (i % 3), 0.017), 5,
						CREAM.lightened(0.12) if j > 3 else IRON, true)


func _pram(st: SurfaceTool) -> void:
	var p := Vector2(-504.8, -1358.9)
	var target := p + Vector2(0.4, -1.06)
	var xf := _facing(p, target)
	_side_figure(st, xf, COATS[6], Vector3(-0.24, 1.0, -0.43), Vector3(0.24, 1.0, -0.43), true)
	var pram := _facing(target, target + target - p)
	var cloth := Color("#426c70")
	_box(st, pram, Vector3(0, 0.61, 0), Vector3(0.66, 0.34, 0.99), cloth)
	_box(st, pram, Vector3(0, 0.785, 0.18), Vector3(0.60, 0.05, 0.51), CREAM)
	for k in 5:
		var a := (k / 5.0) * PI * 0.64
		var b := ((k + 1) / 5.0) * PI * 0.64
		var v0 := Vector3(0, 0.77 + sin(a) * 0.42, -0.16 - cos(a) * 0.34)
		var v1 := Vector3(0, 0.77 + sin(b) * 0.42, -0.16 - cos(b) * 0.34)
		var width := Vector3.RIGHT * 0.335
		var normal := (v1 - v0).cross(width).normalized()
		Props.tri(st, pram * (v0 - width), pram * (v1 - width), pram * (v1 + width), pram.basis * normal, cloth.lightened(0.10))
		Props.tri(st, pram * (v0 - width), pram * (v1 + width), pram * (v0 + width), pram.basis * normal, cloth.lightened(0.10))
	for x: float in [-0.30, 0.30]:
		_beam(st, pram, Vector3(x, 0.21, 0.28), Vector3(x, 0.97, 0.66), 0.037, IRON)
		_beam(st, pram, Vector3(x, 0.21, -0.33), Vector3(x, 0.47, 0.24), 0.043, IRON)
		for z: float in [-0.33, 0.28]:
			var wheel := pram.translated_local(Vector3(x, 0, z)).rotated_local(Vector3.UP, PI * 0.5)
			_hoop(st, wheel, Vector3.UP * 0.18, 0.159, 8, 0.047, IRON)
	_beam(st, pram, Vector3(-0.31, 0.97, 0.66), Vector3(0.31, 0.97, 0.66), 0.054, IRON)
	_solid(pram, Vector3(0.70, 0.89, 1.06), _solids)


func _musicians(st: SurfaceTool) -> void:
	var piano := _facing(Vector2(-471.4, -1381.0), Vector2(-477, -1377))
	_side_figure(st, piano, COATS[1], Vector3(-0.28, 1.17, -0.26), Vector3(0.27, 1.20, -0.26))
	_box(st, piano, Vector3(0, 1.19, -0.26), Vector3(0.53, 0.33, 0.20), Color("#914832"))
	for k in 7:
		_box(st, piano, Vector3(-0.139 + k * 0.038, 1.19, -0.368), Vector3(0.016, 0.322, 0.035), IRON)
		_box(st, piano, Vector3(-0.21, 1.067 + k * 0.038, -0.369), Vector3(0.071, 0.030, 0.031), CREAM)
	var fiddle := _facing(Vector2(-471.6, -1378.9), Vector2(-477, -1377))
	_side_figure(st, fiddle, COATS[7], Vector3(-0.30, 1.54, -0.43), Vector3(0.27, 1.33, -0.45))
	_box(st, fiddle, Vector3(-0.10, 1.453, -0.22), Vector3(0.18, 0.094, 0.24), Color("#a36539"))
	_beam(st, fiddle, Vector3(-0.11, 1.46, -0.25), Vector3(-0.30, 1.54, -0.47), 0.055, WOOD)
	_beam(st, fiddle, Vector3(0.31, 1.30, -0.46), Vector3(-0.30, 1.62, -0.32), 0.021, CREAM)
	var case_ := _at(Vector2(-473.0, -1379.9), 0.24)
	_box(st, case_, Vector3(0, 0.08, 0), Vector3(0.83, 0.13, 0.34), DARK)


func _pigeons(st: SurfaceTool) -> void:
	var p := Vector2(-482.4, -1370.5)
	var xf := _facing(p, p + Vector2(1, -0.3))
	_side_figure(st, xf, COATS[0], Vector3(-0.25, 0.93, -0.18), Vector3(0.24, 0.94, -0.52))
	_box(st, xf, Vector3(-0.25, 0.82, -0.20), Vector3(0.16, 0.22, 0.12), CREAM.darkened(0.18))
	for i in 8:
		var at := p + Vector2(1.05 + 0.41 * (i % 4), -1.09 + 0.77 * (i / 4) + 0.22 * sin(i * 2.2))
		var bird := _facing(at, p)
		var grey := Color("#7b858d").lightened(0.045 * (i % 4))
		_box(st, bird, Vector3(0, 0.13, 0), Vector3(0.165, 0.141, 0.247), grey)
		_box(st, bird, Vector3(0, 0.22, -0.105), Vector3(0.091, 0.119, 0.106), Color("#617c77"))
		_box(st, bird, Vector3(0, 0.278, -0.144), Vector3(0.083, 0.085, 0.093), grey)
		_box(st, bird, Vector3(0, 0.26, -0.203), Vector3(0.039, 0.034, 0.057), Color("#333942"))
		_box(st, bird, Vector3(0, 0.144, 0.139), Vector3(0.105, 0.05, 0.13), DARK)
		for x: float in [-0.047, 0.047]:
			_box(st, bird, Vector3(x, 0.035, -0.015), Vector3(0.019, 0.081, 0.026), Color("#a77875"))


func _lane_gardens(st: SurfaceTool) -> void:
	# The map supplies the seven hedge runs, including the short returns by doors.
	# The new low masonry runs along their house side with gaps on the same approaches.
	for ends: Vector2 in [Vector2(-530.7, -525.4), Vector2(-519.6, -515.7), Vector2(-511.8, -503.7),
			Vector2(-498.1, -490.1), Vector2(-487.6, -479.5), Vector2(-473.8, -457.1)]:
		var segments := ceili((ends.y - ends.x) / 2.4)
		for k in segments:
			var x0 := lerpf(ends.x, ends.y, float(k) / segments)
			var x1 := lerpf(ends.x, ends.y, float(k + 1) / segments)
			var a := _at(Vector2(x0, -1319.5))
			var b := _at(Vector2(x1, -1319.5))
			var xf := _at(Vector2((x0 + x1) * 0.5, -1319.5))
			var rise := atan2(b.origin.y - a.origin.y, x1 - x0)
			xf.origin.y = (a.origin.y + b.origin.y) * 0.5
			xf = xf.rotated_local(Vector3.BACK, rise)
			_box(st, xf, Vector3(0, 0.134, 0), Vector3(x1 - x0 - 0.018, 0.38, 0.29), STONE.darkened(0.17))
			_box(st, xf, Vector3(0, 0.352, 0), Vector3(x1 - x0 - 0.024, 0.063, 0.35), STONE)
			_solid(xf, Vector3(x1 - x0, 0.38, 0.32), _solids)


func _yard(st: SurfaceTool) -> void:
	var yard_bench := _at(YARD + Vector2(1.9, 3.6), -0.16)
	Props.add_long_bench(st, yard_bench, 2.45)
	_solid(yard_bench, Vector3(2.45, 0.85, 0.60), _solids)
	var cat := yard_bench.translated_local(Vector3(0.52, 0.48, 0))
	var fur := Color("#b67645")
	_box(st, cat, Vector3(0, 0.127, 0), Vector3(0.46, 0.28, 0.29), fur)
	_box(st, cat, Vector3(-0.24, 0.22, -0.073), Vector3(0.20, 0.23, 0.21), fur.lightened(0.14))
	for z: float in [-0.149, 0.001]:
		_box(st, cat, Vector3(-0.25, 0.361, z), Vector3(0.066, 0.097, 0.063), fur)
	_beam(st, cat, Vector3(0.18, 0.09, 0.07), Vector3(0.35, 0.15, 0.18), 0.070, fur)
	_beam(st, cat, Vector3(0.35, 0.15, 0.18), Vector3(0.49, 0.26, 0.10), 0.067, fur.darkened(0.14))

	var left := _at(YARD + Vector2(-3.4, 5.0))
	var right := _at(YARD + Vector2(3.2, 4.4))
	for xf: Transform3D in [left, right]:
		_box(st, xf, Vector3(0, 1.10, 0), Vector3(0.083, 2.22, 0.083), WOOD)
		_box(st, xf, Vector3(0, 2.07, 0), Vector3(0.078, 0.088, 1.31), WOOD)
		_solid(xf, Vector3(0.11, 2.2, 0.11), _solids)
	for side: float in [-0.54, 0.54]:
		var a := left * Vector3(0, 2.10, side)
		var b := right * Vector3(0, 2.10, side)
		var middle := a.lerp(b, 0.5) - Vector3.UP * 0.25
		Props.beam(st, a, middle, 0.022, 0.022, DARK)
		Props.beam(st, middle, b, 0.022, 0.022, DARK)
		for i in 4:
			var t := 0.19 + i * 0.21 + side * 0.05
			var peg := a.lerp(middle, t * 2.0) if t < 0.5 else middle.lerp(b, t * 2.0 - 1.0)
			var colour: Color = [CREAM, Color("#8699a6"), Color("#ad6651"), Color("#c2aa6c")][i]
			Props.box(st, peg - Vector3.UP * (0.37 + 0.07 * (i % 2)), Vector3(0.57 + (i % 2) * 0.19, 0.74 + 0.14 * (i % 2), 0.05), colour)


func _playground(st: SurfaceTool) -> void:
	var xf := _at(PLAYGROUND, 0.07)
	var dx := float(map.terrain_height(PLAYGROUND.x + 3, PLAYGROUND.y)) - float(map.terrain_height(PLAYGROUND.x - 3, PLAYGROUND.y))
	var dz := float(map.terrain_height(PLAYGROUND.x, PLAYGROUND.y + 3)) - float(map.terrain_height(PLAYGROUND.x, PLAYGROUND.y - 3))
	var normal := Vector3(-dx / 6, 1, -dz / 6).normalized()
	xf.basis = Basis(Quaternion(Vector3.UP, normal)) * xf.basis
	Play.add_playground(st, xf, Color("#407f9a"), false)
	# The rubber surfacing follows the ground while the equipment keeps one shallow local grade.
	var rubber := Color("#a76959")
	for x in range(-3, 3):
		for z in range(-2, 2):
			var a := _at(PLAYGROUND + Vector2(x * 1.11, z * 1.36)).origin + Vector3.UP * 0.015
			var b := _at(PLAYGROUND + Vector2((x + 1) * 1.11, z * 1.36)).origin + Vector3.UP * 0.015
			var c := _at(PLAYGROUND + Vector2((x + 1) * 1.11, (z + 1) * 1.36)).origin + Vector3.UP * 0.015
			var d := _at(PLAYGROUND + Vector2(x * 1.11, (z + 1) * 1.36)).origin + Vector3.UP * 0.015
			Props.tri(st, a, b, c, Vector3.UP, rubber)
			Props.tri(st, a, c, d, Vector3.UP, rubber)
	for p: Vector3 in [Vector3(-1.9, 0, 1.8), Vector3(2, 0, 1.8), Vector3(-1.7, 0, -1.3)]:
		var size := Vector3(2.33, 2.4, 0.7) if p.x < -1.8 else (Vector3(0.85, 1.61, 0.8) if p.x > 0 else Vector3(2.1, 0.24, 1.7))
		_solid(xf.translated_local(p), size, _solids)
	# Picket fence with a gate gap on the south side. The tall mapped boundary is farther out.
	var corners := [Vector2(-4.1, -3.55), Vector2(4.1, -3.55), Vector2(4.1, 3.55),
			Vector2(0.76, 3.55), Vector2(-0.76, 3.55), Vector2(-4.1, 3.55), Vector2(-4.1, -3.55)]
	for k in corners.size() - 1:
		if k == 3:
			continue
		var from: Vector2 = PLAYGROUND + corners[k]
		var to: Vector2 = PLAYGROUND + corners[k + 1]
		var n := ceili(from.distance_to(to) / 0.23)
		for i in n:
			var p := from.lerp(to, (i + 0.5) / n)
			var post := _facing(p, p + from.direction_to(to).orthogonal())
			var colour: Color = [Color("#d38b47"), Color("#618b95"), Color("#9c5753")][(i / 4) % 3]
			_box(st, post, Vector3(0, 0.35, 0), Vector3(0.123, 0.76 + 0.05 * (i % 2), 0.064), colour)
		var a := _at(from)
		var b := _at(to)
		Props.beam(st, a.origin + Vector3.UP * 0.36, b.origin + Vector3.UP * 0.36, 0.086, 0.087, WOOD)
		var mid := _facing((from + to) * 0.5, (from + to) * 0.5 + from.direction_to(to).orthogonal())
		_solid(mid, Vector3(from.distance_to(to), 0.74, 0.15), _solids)
