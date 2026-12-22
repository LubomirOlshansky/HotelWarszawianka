extends "res://scripts/place.gd"
## Plac Trzech Krzyży, the ground between its houses after the 2023-2025 rebuild (F, 2026-12-22: the
## square has to look alive), from street photos of May to September 2026 (Mapillary):
##  1. the tall flower beds: catmint and lavender along Ethos and by Prusa, feather grass south of the
##     church and on the small north island, mixed perennials along the ministry, low junipers round
##     Saint John of Nepomuk (BEDS: the mapped beds, simplified);
##  2. black ball-top bollards along the kerbs (BOLLARD_LINES) and the church's stone flower tubs;
##  3. benches and waiting passengers at the bus stop on the Ethos side;
##  4. summer only: café tables in front of plac Trzech Krzyży 16 and a wedding coming out of
##     St Alexander's, its car waiting in the forecourt's corner.
## The trees, low rails, slabs, grey cycle path and lamps are map data (tools/krzyzy_ground.py).
## Beds, bollards and tubs are drive-through, like the map's benches and planters (street_details.gd).
## Everything static is poured, so the place adds no draw call of its own.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

## Leaf colour, flower colours, clump height and radius, metres between clumps.
const PLANTS := {
	"lavender": {"leaf": Color("#6f8a5a"), "flowers": [Color("#8e7fb8"), Color("#a394c6"), Color("#7d8f5e")],
			"h": 0.75, "r": 0.62, "step": 1.15},
	"feather": {"leaf": Color("#7f8f58"), "flowers": [Color("#cdb98d"), Color("#bfa47a"), Color("#9a86b8"), Color("#8f9a5c")],
			"h": 0.85, "r": 0.66, "step": 1.25},
	"meadow": {"leaf": Color("#5f8045"), "flowers": [Color("#7d9a4e"), Color("#cdb98d"), Color("#8e7fb8"), Color("#6f9048"), Color("#d8b84a")],
			"h": 0.95, "r": 0.72, "step": 1.4},
	"juniper": {"leaf": Color("#35543a"), "flowers": [Color("#456a45"), Color("#3d5f40")],
			"h": 0.7, "r": 1.15, "step": 1.6},
}
const BEDS := [
	["lavender", [-71.5, 544.2, -98.9, 483.3, -102.0, 479.4, -98.1, 478.4, -69.0, 541.4, -69.3, 543.0]],
	["lavender", [-69.9, 548.1, -68.2, 547.3, -66.1, 547.7, -63.1, 554.7, -63.8, 556.0, -66.8, 557.2]],
	["lavender", [-48.4, 598.2, -46.9, 596.8, -47.1, 595.5, -63.3, 562.1, -65.6, 561.9, -65.0, 565.1]],
	["lavender", [-69.1, 572.3, -66.5, 571.8, -61.8, 598.8, -63.2, 596.8, -66.9, 585.6]],
	["lavender", [-63.3, 574.9, -58.6, 600.4, -56.1, 600.3, -53.3, 599.8, -57.4, 586.6]],
	["feather", [-122.4, 507.3, -109.4, 503.6, -109.3, 502.0, -113.9, 491.9, -116.9, 491.8, -120.2, 492.4, -123.8, 506.1]],
	["feather", [-84.3, 591.9, -81.7, 611.2, -82.3, 612.7, -90.9, 612.7, -98.2, 615.7, -99.9, 615.6, -103.6, 603.2,
			-106.1, 596.1, -105.2, 594.6, -95.2, 593.6, -86.7, 590.3, -85.0, 590.7]],
	["feather", [-66.4, 671.2, -70.0, 657.2, -78.3, 663.8, -70.0, 670.1, -67.2, 671.8]],
	["juniper", [-88.0, 623.9, -90.0, 622.3, -95.0, 623.5, -97.0, 626.1, -98.3, 632.5, -92.0, 632.7, -87.3, 630.1,
			-86.5, 631.0, -82.3, 631.7, -80.0, 630.3, -79.2, 627.2, -79.5, 626.0, -84.9, 622.2]],
	["meadow", [-120.0, 626.1, -122.7, 626.4, -123.6, 627.5, -117.9, 647.3, -112.8, 660.3, -114.5, 662.2, -117.9, 647.3]],
	["meadow", [-120.0, 626.1, -117.6, 625.9, -116.6, 626.7, -113.1, 654.4, -112.8, 660.3, -114.5, 662.2, -119.5, 640.0]],
	["meadow", [-135.8, 586.0, -125.1, 622.3, -118.2, 621.9, -117.5, 621.0, -119.8, 610.2, -127.0, 591.1, -132.9, 579.8,
			-137.2, 569.4, -144.2, 562.3, -140.8, 574.4]],
	["meadow", [-146.5, 567.9, -148.6, 568.6, -149.7, 567.9, -152.8, 557.1, -151.6, 555.5, -147.7, 558.8, -148.1, 561.8]],
	["meadow", [-161.6, 551.4, -161.0, 550.8, -159.4, 551.9, -154.8, 567.3, -156.5, 568.8]],
	["meadow", [-144.7, 585.5, -141.5, 584.5, -142.0, 582.0, -145.9, 569.9, -149.2, 570.8]],
	["meadow", [-141.4, 606.5, -141.9, 607.6, -136.3, 626.2, -130.3, 625.0, -128.9, 623.9, -134.4, 605.2]],
	["meadow", [-127.8, 646.7, -130.3, 646.4, -135.0, 630.6, -134.6, 629.4, -127.6, 628.2, -122.9, 644.5, -123.4, 645.4]],
	["meadow", [-126.9, 649.5, -129.0, 650.6, -125.1, 663.9, -118.6, 663.2, -121.9, 648.5]],
]
## Kerbs with bollards, half a metre in from the kerb line.
const BOLLARD_STEP := 3.2
const BOLLARD_LINES := [
	[-124.0, 517.4, -129.6, 521.8, -131.8, 533.0, -131.2, 545.0, -127.4, 557.4, -119.6, 572.0, -112.2, 588.0, -106.6, 603.0, -103.0, 616.0],
	[-104.0, 514.6, -98.2, 520.6, -91.4, 537.0, -87.6, 556.0, -84.4, 577.0, -82.0, 595.0, -79.6, 613.0],
	[-126.4, 508.3, -122.4, 491.4],
	[-113.2, 489.0, -106.6, 505.0],
	[-145.2, 559.6, -136.2, 568.6, -127.0, 585.0, -119.0, 604.0, -114.2, 621.0],
	[-113.0, 628.0, -111.6, 645.0, -111.6, 658.0],
	[-101.6, 486.0, -81.6, 535.0, -78.2, 547.0],
	[-71.2, 586.0, -68.4, 594.6, -63.8, 601.4],
	[-136.2, 494.0, -142.6, 520.0, -142.8, 543.0],
]
## The church's stone tubs, along the forecourt's west and south edges.
const TUBS := [Vector2(-125.6, 556.4), Vector2(-122.4, 562.4), Vector2(-119.2, 568.4), Vector2(-116.0, 574.6),
		Vector2(-108.6, 589.6), Vector2(-101.6, 588.6), Vector2(-94.6, 587.2), Vector2(-87.4, 585.6)]
const TUB_STONE := Color("#cfc9bc")
const TUB_LEAF := Color("#4f7a3a")
const TUB_FLOWERS: Array[Color] = [Color("#d8432f"), Color("#f2c53a"), Color("#e07a5f")]
const IRON := Color("#24282a")

## Bus stop on the Ethos side: benches [x, z, yaw] and passengers [x, z, yaw, dog].
const BENCHES := [[-73.4, 560.0, -1.42], [-71.6, 571.5, -1.42]]
const WAITING := [[-74.6, 557.0, 1.7, 0], [-73.9, 558.4, 1.3, 0], [-73.6, 563.0, 1.6, 0], [-73.3, 564.1, 2.2, 0],
		[-72.6, 566.8, 1.5, 1], [-72.2, 569.4, 1.1, 0], [-71.6, 574.2, 1.7, 0], [-71.3, 575.0, 0.4, 0]]
## Café tables on the south pavement of plac Trzech Krzyży 16: along its front, metres out.
const CAFE_FROM := Vector2(-139.5, 461.2)
const CAFE_TO := Vector2(-157.5, 468.3)
const CAFE_OUT := Vector2(1.45, 3.65)
const CAFE_SETS := 6
const PARASOLS: Array[Color] = [Color("#e8dfcc"), Color("#7a2f33")]

## The church's own frame (landmarks/plac3krzyzy.gd ALEKS, ALEKS_AXIS): u to the north along the nave,
## v to the east. The raised level before the south portico lies at LEVEL_H, its steps' foot at u -35.6.
const CHURCH := Vector2(-110.8, 541.7)
const CHURCH_AXIS := Vector2(-0.232, -0.973)
const LEVEL_H := 0.8
const DRESS := Color("#faf7f0")
const SUIT := Color("#23252b")
const SKIN := Color("#e9c4a6")
const RIBBON := Color("#e8a6b8")
## Guests [u, v, on the level]: two lines that leave the couple an aisle down the steps.
const GUESTS := [[-31.0, -2.3, true], [-29.8, -2.6, true], [-28.5, -2.2, true], [-27.2, -2.7, true],
		[-31.2, 2.4, true], [-29.9, 2.2, true], [-28.6, 2.7, true], [-27.3, 2.3, true],
		[-37.0, -3.0, false], [-37.2, 3.1, false], [-41.0, -2.4, false], [-41.4, 2.0, false], [-41.0, 3.4, false]]
const COUPLE_U := -32.0
const WEDDING_CAR := Vector2(-93.6, 581.6)
const WEDDING_CAR_YAW := 1.35


func build() -> void:
	var st := _tool()
	for bed: Array in BEDS:
		_plant(st, PLANTS[bed[0]], _points(bed[1]))
	for line: Array in BOLLARD_LINES:
		_bollards(st, _points(line))
	for tub: Vector2 in TUBS:
		_tub(st, tub)
	for b: Array in BENCHES:
		Props.add_stop_bench(st, _at(Vector2(b[0], b[1]), float(b[2])))
	pour(st, false, "KrzyzyBeds", Vector2(-100.0, 560.0))
	var people := _tool()
	var waiting := []
	for w: Array in WAITING:
		waiting.append([w[0], w[1], w[2], _ground(Vector2(w[0], w[1])), w[3]])
	Props.add_standers(people, waiting, 312)
	pour(people, true, "KrzyzyPeople", Vector2(-100.0, 560.0))
	var summer := _tool()
	_cafe(summer)
	_wedding(summer)
	pour_summer(summer, true, "KrzyzySummer", Vector2(-100.0, 560.0))
	_wedding_car()


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _points(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out


func _ground(p: Vector2) -> float:
	return float(map.terrain_height(p.x, p.y))


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _ground(p), p.y))


## A repeatable number from 0 to 1 for a spot (the same planting on every phone and every start).
static func _chance(p: Vector2, salt: int) -> float:
	return float(absi(hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), salt))) % 1000) / 1000.0


## Clumps on a shaken grid inside the bed, a third of a clump in from its edge.
func _plant(st: SurfaceTool, plant: Dictionary, bed: PackedVector2Array) -> void:
	var inner := Geometry2D.offset_polygon(bed, -0.35 * float(plant["r"]))
	var step := float(plant["step"])
	var flowers: Array = plant["flowers"]
	for ring: PackedVector2Array in inner:
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for i in range(floori(box.position.x / step), ceili(box.end.x / step) + 1):
			for j in range(floori(box.position.y / step), ceili(box.end.y / step) + 1):
				var cell := Vector2(i, j) * step
				var p := cell + (Vector2(_chance(cell, 1), _chance(cell, 2)) - Vector2(0.5, 0.5)) * step * 0.7
				if not Geometry2D.is_point_in_polygon(p, ring):
					continue
				# drifts of one flower a few metres across, not confetti
				var drift := floori(p.x / 4.0 + 1.5 * _chance(cell, 3)) + 3 * floori(p.y / 5.0)
				var k := 0.75 + 0.5 * _chance(cell, 4)
				_clump(st, p, float(plant["h"]) * k, float(plant["r"]) * (0.85 + 0.3 * _chance(cell, 5)),
						plant["leaf"], flowers[posmod(drift, flowers.size())])
				count += 1


## One clump: a leafy skirt and a flower head, five sides, 20 triangles.
func _clump(st: SurfaceTool, p: Vector2, h: float, r: float, leaf: Color, flower: Color) -> void:
	var at := Vector3(p.x, _ground(p), p.y)
	var turn := _chance(p, 6) * TAU
	_course(st, at, 0.0, h * 0.5, r * 0.7, r, 5, leaf, turn)
	_course(st, at, h * 0.5, h, r, r * 0.3, 5, flower, turn)
	_cap(st, at, h, r * 0.3, 5, flower.lightened(0.08), turn)


func _bollards(st: SurfaceTool, line: PackedVector2Array) -> void:
	var left := 0.0
	for i in line.size() - 1:
		var span := line[i].distance_to(line[i + 1])
		var s := left
		while s <= span:
			var p := line[i].lerp(line[i + 1], s / span)
			var at := Vector3(p.x, _ground(p), p.y)
			_course(st, at, 0.0, 0.16, 0.13, 0.11, 6, IRON)
			_course(st, at, 0.16, 0.84, 0.075, 0.065, 6, IRON)
			_course(st, at, 0.84, 0.95, 0.10, 0.085, 6, IRON)
			_cap(st, at, 0.95, 0.085, 6, IRON.lightened(0.1))
			count += 1
			s += BOLLARD_STEP
		left = s - span


## A round stone tub 1.7 m across with red and yellow flowers.
func _tub(st: SurfaceTool, p: Vector2) -> void:
	var at := Vector3(p.x, _ground(p), p.y)
	_course(st, at, 0.0, 0.62, 0.68, 0.85, 8, TUB_STONE)
	_course(st, at, 0.62, 0.72, 0.90, 0.90, 8, TUB_STONE.lightened(0.05))
	_cap(st, at, 0.72, 0.90, 8, TUB_STONE)
	_course(st, at, 0.75, 0.95, 0.76, 0.62, 8, TUB_LEAF)
	_cap(st, at, 0.95, 0.62, 8, TUB_LEAF)
	for k in 7:
		var a := TAU * k / 7.0
		var r := 0.0 if k == 6 else 0.46
		Props.box(st, at + Vector3(cos(a) * r, 1.03, sin(a) * r), Vector3(0.26, 0.2, 0.26), TUB_FLOWERS[k % TUB_FLOWERS.size()])
	count += 1


func _cafe(st: SurfaceTool) -> void:
	var yaw := -(CAFE_TO - CAFE_FROM).angle()
	var seated := []
	for i in CAFE_SETS:
		var p := CAFE_FROM.lerp(CAFE_TO, float(i) / (CAFE_SETS - 1)) + CAFE_OUT
		var xf := _at(p, yaw)
		Props.add_cafe_set(st, xf, PARASOLS[i % 2])
		if i != 3:
			var guest := xf * Vector3(1.0, 0.0, 0.5 if i % 2 == 0 else -0.5)
			seated.append([guest.x, guest.z, yaw + PI * 0.5, guest.y, 1 if i == 1 else 0])
		count += 1
	Props.add_standers(st, seated, 77)


## The church's frame to the square.
func _church(u: float, v: float) -> Vector2:
	var a := CHURCH_AXIS.normalized()
	return CHURCH + a * u + Vector2(-a.y, a.x) * v


func _wedding(st: SurfaceTool) -> void:
	var south := atan2(CHURCH_AXIS.x, CHURCH_AXIS.y)   # the way out of the door: -Z turned to the south
	var base := _ground(_church(-36.5, 0.0))
	var guests := []
	for i in GUESTS.size():
		var g: Array = GUESTS[i]
		var p := _church(g[0], g[1])
		var to := _church(COUPLE_U, 0.0) - p
		guests.append([p.x, p.y, atan2(-to.x, -to.y), base + LEVEL_H if g[2] else _ground(p), 0])
	Props.add_standers(st, guests, 2606)
	# the couple, arm in arm on the level's edge
	var bride := _church(COUPLE_U, -0.38)
	var groom := _church(COUPLE_U, 0.38)
	var turn := Basis(Vector3.UP, south)
	var b := Transform3D(turn, Vector3(bride.x, base + LEVEL_H, bride.y))
	_course(st, b.origin, 0.02, 1.0, 0.62, 0.2, 8, DRESS)
	Props.obox(st, b * Vector3(0, 1.2, 0), turn, Vector3(0.36, 0.5, 0.22), DRESS)
	Props.obox(st, b * Vector3(0, 1.6, 0), turn, Vector3(0.22, 0.26, 0.22), SKIN)
	Props.obox(st, b * Vector3(0, 1.45, 0.17), turn, Vector3(0.42, 0.75, 0.05), DRESS.darkened(0.04))   # the veil
	Props.obox(st, b * Vector3(0, 1.76, 0.02), turn, Vector3(0.25, 0.08, 0.25), Color("#6a4630"))
	Props.obox(st, b * Vector3(0, 1.05, -0.24), turn, Vector3(0.24, 0.2, 0.2), Color("#e8a6b8"))   # the bouquet
	Props.add_person(st, Transform3D(turn, Vector3(groom.x, base + LEVEL_H, groom.y)), SUIT, SUIT)
	# rice and petals on the steps
	for k in 26:
		var p := _church(-33.0 - 4.4 * _chance(Vector2(k, 1), 8), -1.8 + 3.6 * _chance(Vector2(k, 2), 9))
		var y := base + LEVEL_H * clampf((_church(-37.6, 0.0) - p).length() / 4.6, 0.0, 1.0)
		Props.box(st, Vector3(p.x, y + 0.9 + 1.3 * _chance(Vector2(k, 3), 7), p.y), Vector3(0.09, 0.03, 0.09),
				[DRESS, Color("#e8a6b8"), Color("#f2c9d3")][k % 3])


## The couple's white car with a pink ribbon and flowers on the bonnet: a parked car of soft_things.gd,
## solid and pushable like the rest, so it stays in Zima too.
func _wedding_car() -> void:
	var parked: Callable = ctx.get("parked", Callable())
	if not parked.is_valid():
		return
	var st := _tool()
	var shape := Models.parked_saloon_shape(Models.FIXED)
	for i in shape.pos.size():
		st.set_color(shape.col[i])
		st.set_normal(shape.nrm[i])
		st.set_uv(shape.uv[i])
		st.add_vertex(shape.pos[i])
	for side: float in [-1.0, 1.0]:
		Props.beam(st, Vector3(0.62 * side, 1.0, -0.95), Vector3(0.0, 0.86, -1.98), 0.09, 0.03, RIBBON)
	for k in 3:
		Props.box(st, Vector3((k - 1) * 0.24, 1.0, -1.3), Vector3(0.24, 0.18, 0.24), DRESS if k != 1 else RIBBON)
	var spots: Array[Transform3D] = [_at(WEDDING_CAR, WEDDING_CAR_YAW)]
	parked.call(spots, st.commit(), Models.material())


## A ring of quads between two radii, `sides` flat faces.
func _course(st: SurfaceTool, at: Vector3, y0: float, y1: float, r0: float, r1: float, sides: int, col: Color, turn := 0.0) -> void:
	for i in sides:
		var d0 := Vector3(cos(turn + TAU * i / sides), 0.0, sin(turn + TAU * i / sides))
		var d1 := Vector3(cos(turn + TAU * (i + 1) / sides), 0.0, sin(turn + TAU * (i + 1) / sides))
		var a := at + d0 * r0 + Vector3.UP * y0
		var b := at + d1 * r0 + Vector3.UP * y0
		var c := at + d1 * r1 + Vector3.UP * y1
		var d := at + d0 * r1 + Vector3.UP * y1
		var n := (c - a).cross(b - a).normalized()
		Props.tri(st, a, b, c, n, col)
		Props.tri(st, a, c, d, n, col)


func _cap(st: SurfaceTool, at: Vector3, y: float, r: float, sides: int, col: Color, turn := 0.0) -> void:
	var first := at + Vector3(cos(turn) * r, y, sin(turn) * r)
	for i in range(1, sides - 1):
		var b := at + Vector3(cos(turn + TAU * i / sides) * r, y, sin(turn + TAU * i / sides) * r)
		var c := at + Vector3(cos(turn + TAU * (i + 1) / sides) * r, y, sin(turn + TAU * (i + 1) / sides) * r)
		Props.tri(st, first, b, c, Vector3.UP, col)
