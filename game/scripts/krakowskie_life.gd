extends "res://scripts/place.gd"
## Krakowskie Przedmieście from the University to Copernicus, and the Finance Ministry courts.
## The ortho grid locates the pots, terraces and planting. The map supplies the paths, street
## lamps, parking and existing furniture. The two pavement groups and the courts pour separately
## so their meshes share the sectors where the props stand.

const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/place_kit.gd")
const StreetParts := preload("res://scripts/street_parts.gd")

const STONE := Color("#bcb5a5")
const IRON := Color("#2b3030")
const BARK := Color("#584738")
const HEDGE := Color("#4e6336")
const LEAVES: Array[Color] = [Color("#647c40"), Color("#536c39"), Color("#70884a"), Color("#496740")]
const FLOWERS: Array[Color] = [Color("#9362a0"), Color("#c75570"), Color("#d8b45f"), Color("#e1d6bc")]
const CLOTH := Color("#f2eee3")
const KP_ANGLE := 68.0

## Bowl centre, outside size, and direction along the kerb in plan degrees (x towards z).
const NORTH_POTS := [
	[Vector2(-516.8, -733.0), Vector2(1.7, 0.88), KP_ANGLE],
	[Vector2(-515.4, -727.3), Vector2(1.05, 1.05), KP_ANGLE],
	[Vector2(-513.9, -724.0), Vector2(1.62, 0.88), KP_ANGLE],
	[Vector2(-510.9, -715.6), Vector2(1.8, 0.9), KP_ANGLE],
	[Vector2(-509.2, -711.9), Vector2(1.08, 1.08), KP_ANGLE],
	[Vector2(-508.0, -708.7), Vector2(1.62, 0.9), KP_ANGLE],
	[Vector2(-506.8, -706.0), Vector2(1.10, 1.1), KP_ANGLE],
	[Vector2(-504.4, -698.8), Vector2(1.7, 0.9), KP_ANGLE],
	[Vector2(-495.0, -675.8), Vector2(1.55, 0.87), KP_ANGLE],
	[Vector2(-493.7, -671.8), Vector2(1.04, 1.04), KP_ANGLE],
	[Vector2(-492.0, -667.4), Vector2(1.55, 0.87), KP_ANGLE],
	[Vector2(-490.9, -665.0), Vector2(1.04, 1.04), KP_ANGLE],
]
const ZAMOYSKI_POTS := [
	[Vector2(-479.1, -607.2), Vector2(1.74, 0.9), KP_ANGLE],
	[Vector2(-477.8, -604.0), Vector2(1.03, 1.03), KP_ANGLE],
	[Vector2(-476.9, -601.8), Vector2(1.66, 0.88), KP_ANGLE],
	[Vector2(-475.5, -597.8), Vector2(1.06, 1.06), KP_ANGLE],
	[Vector2(-473.8, -593.5), Vector2(1.6, 0.84), KP_ANGLE],
	[Vector2(-471.9, -588.6), Vector2(1.6, 0.88), KP_ANGLE],
	[Vector2(-470.0, -583.4), Vector2(1.7, 0.9), KP_ANGLE],
	[Vector2(-469.2, -581.2), Vector2(1.06, 1.06), KP_ANGLE],
	[Vector2(-468.2, -578.8), Vector2(1.6, 0.85), KP_ANGLE],
	[Vector2(-466.0, -572.8), Vector2(1.06, 1.06), KP_ANGLE],
	[Vector2(-464.7, -569.5), Vector2(1.6, 0.86), KP_ANGLE],
]
const PLAZA_POTS := [
	[Vector2(-441.2, -496.2), Vector2(1.65, 0.90), 85.0],
	[Vector2(-441.0, -492.1), Vector2(1.02, 1.02), 85.0],
	[Vector2(-439.9, -477.0), Vector2(1.55, 0.9), 87.0],
	[Vector2(-439.7, -473.6), Vector2(1.06, 1.06), 87.0],
	[Vector2(-439.4, -471.0), Vector2(1.55, 0.88), 87.0],
	[Vector2(-430.9, -489.1), Vector2(1.45, 0.85), 85.0],
	[Vector2(-417.1, -486.4), Vector2(1.56, 0.86), -21.0],
	[Vector2(-398.6, -485.6), Vector2(1.62, 0.86), -18.0],
	[Vector2(-395.0, -465.9), Vector2(1.56, 0.85), 51.0],
	[Vector2(-393.7, -463.9), Vector2(1.60, 0.85), 51.0],
]

## Café table centres, along the shop fronts, and unbranded canvas colours from the photos.
const NORTH_CAFES := [
	[Vector2(-509.7, -674.4), KP_ANGLE, CLOTH],
	[Vector2(-508.4, -671.1), KP_ANGLE, CLOTH],
	[Vector2(-507.2, -667.9), KP_ANGLE, Color("#e4d8bc")],
]
const ZAMOYSKI_CAFES := [
	[Vector2(-449.4, -576.8), KP_ANGLE, Color("#575681")],
	[Vector2(-448.2, -573.5), KP_ANGLE, Color("#575681")],
]
const PLAZA_CAFES := [
	[Vector2(-403.8, -484.1), -19.0, CLOTH],
	[Vector2(-400.8, -484.8), -19.0, CLOTH],
]

## x, z, height and crown radius. The first nine are the sheltered garden trees that the map
## cannot place. The last three crown positions are deliberately on the mapped courtyard outlines.
const TREES: Array[Vector4] = [
	Vector4(-572, -446, 8.7, 3.1), Vector4(-564, -444, 7.5, 2.8), Vector4(-556, -444, 8.9, 3.2),
	Vector4(-549, -453, 9.7, 3.35), Vector4(-547, -440, 8.0, 2.8),
	Vector4(-571, -433, 7.8, 2.65), Vector4(-564, -428, 8.5, 3.05),
	Vector4(-551, -431, 9.1, 3.25), Vector4(-541, -428, 8.1, 2.75),
	Vector4(-529, -500, 8.5, 3.0), Vector4(-534, -524, 9.2, 3.3), Vector4(-395, -541, 8.4, 2.6),
]

const FOUNTAIN := Vector2(-535.4, -362.6)
const BASIN_ANGLE := -0.24
const OVAL := Vector2(-467.8, -732.0)
const OVAL_ANGLE := -15.0
const OVAL_SIZE := Vector2(7.4, 10.0)

## Clipped bed edges broken at entrances, where the photos show pale crossing paths.
## Start, end and half-width of each low strip.
const MINISTRY_EDGES := [
	[Vector2(-564.1, -376.9), Vector2(-561.4, -368.4), 0.45],
	[Vector2(-573.6, -366.4), Vector2(-566.2, -368.4), 0.46],
	[Vector2(-569.8, -347.3), Vector2(-560.0, -350.2), 0.48],
	[Vector2(-519.7, -378.97), Vector2(-508.5, -382.35), 0.48],
	[Vector2(-510.3, -365.65), Vector2(-502.5, -368.1), 0.48],
	[Vector2(-501.1, -368.2), Vector2(-498.2, -360.2), 0.44],
	[Vector2(-584.6, -500.0), Vector2(-576.7, -502.4), 0.44],
	[Vector2(-581.4, -494.75), Vector2(-577.7, -495.65), 0.29],
]


func build() -> void:
	var st := Kit.tool()
	var summer := Kit.tool()
	_university(st)
	_north_walk(st)
	_pavement(st, summer, NORTH_POTS, NORTH_CAFES)
	pour(st, true, "KrakowskieLife")
	pour_summer(summer, true, "KrakowskieLife")

	st = Kit.tool()
	summer = Kit.tool()
	_zamoyski(st)
	_pavement(st, summer, ZAMOYSKI_POTS, ZAMOYSKI_CAFES)
	pour(st, true, "KrakowskieLife")
	pour_summer(summer, true, "KrakowskieLife")

	st = Kit.tool()
	summer = Kit.tool()
	_copernicus(st)
	_pavement(st, summer, PLAZA_POTS, PLAZA_CAFES)
	_obozna_cover(summer)
	pour(st, true, "KrakowskieLife")
	pour_summer(summer, true, "KrakowskieLife")

	st = Kit.tool()
	_ministry(st)
	pour(st, true, "KrakowskieLife")


## Follow the terrain at the foot of each piece. Angles are read in the ortho's x/z frame.
func _at(p: Vector2, angle := 0.0) -> Transform3D:
	var y: float = map.ground_height(p.x, p.y)
	return Transform3D(Basis(Vector3.UP, -deg_to_rad(angle)), Vector3(p.x, y, p.y))


## The permanent bowls contain evergreen foliage. Only the flowers and parasols go away in winter.
func _pavement(st: SurfaceTool, summer: SurfaceTool, pots: Array, cafes: Array) -> void:
	for i in pots.size():
		var row: Array = pots[i]
		var p: Vector2 = row[0]
		var size: Vector2 = row[1]
		var frame := _at(p, row[2])
		var colour := STONE if i % 3 == 0 or p.x > -434.0 else Color("#73776c")
		Props.add_planter(st, frame, Color.TRANSPARENT, size, colour)
		Props.add_planter_blooms(summer, frame, size, FLOWERS[i % FLOWERS.size()])
	for row: Array in cafes:
		Props.add_cafe_set(summer, _at(row[0], row[1]), row[2])


## The narrow slate-framed display in front of the University, and the short granite posts on
## the gate approach. The City's column and the nearby backed benches already have map records.
func _north_walk(st: SurfaceTool) -> void:
	_board(st, _at(Vector2(-511.7, -717.0), KP_ANGLE), Color("#6e687e"))
	Props.add_kiosk(st, _at(Vector2(-505.7, -662.2), KP_ANGLE + 180.0), true)
	for p: Vector2 in [Vector2(-486.3, -651.7), Vector2(-485.2, -649.0), Vector2(-484.1, -646.2)]:
		Props.add_stone_block(st, _at(p), Vector3(0.35, 0.42, 0.35), STONE)


## The north court's continuous oval hedge and the low beds at its planting edge.
## Existing benches line the building side. The open walk round the hedge stays clear.
func _university(st: SurfaceTool) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 36:
		var a := TAU * i / 36.0
		var d := Vector2(cos(a), sin(a))
		outer.append(OVAL + (d * OVAL_SIZE).rotated(deg_to_rad(OVAL_ANGLE)))
		inner.append(OVAL + (d * (OVAL_SIZE - Vector2.ONE * 0.66)).rotated(deg_to_rad(OVAL_ANGLE)))
	_border(st, outer, inner, 0.48, HEDGE)
	for p: Vector2 in [Vector2(-470.8, -738.0), Vector2(-467.4, -738.9), Vector2(-463.9, -726.1)]:
		_bed(st, p, Vector2(1.55, 0.57), OVAL_ANGLE, Color("#73834a"))
	Props.add_long_bench(st, _at(Vector2(-477.4, -736.8), 70.0), 1.8)
	Props.add_long_bench(st, _at(Vector2(-474.5, -724.4), 67.0), 1.8)


## The west pavement has two broad dark benches, a backed bench and a black litter bin.
func _zamoyski(st: SurfaceTool) -> void:
	for row: Vector3 in [Vector3(-472.3, -583.7, KP_ANGLE), Vector3(-470.5, -579.9, KP_ANGLE)]:
		Props.add_stone_block(st, _at(Vector2(row.x, row.y), row.z), Vector3(1.85, 0.44, 0.58), IRON)
	Props.add_long_bench(st, _at(Vector2(-469.1, -576.1), KP_ANGLE), 1.9)
	_bin(st, _at(Vector2(-471.9, -581.7)))


## Copernicus's orbit paving stays open. The kerb posts and cycle dock sit on the two outside walks.
func _copernicus(st: SurfaceTool) -> void:
	for p: Vector2 in [Vector2(-441.9, -480.0), Vector2(-413.3, -485.7)]:
		_bin(st, _at(p))
	for p: Vector2 in [Vector2(-430.3, -475.3), Vector2(-430.1, -472.7), Vector2(-429.9, -470.2), Vector2(-429.8, -467.4)]:
		Props.add_stone_block(st, _at(p), Vector3(0.36, 0.4, 0.34), STONE)
	for p: Vector2 in [Vector2(-392.0, -479.4), Vector2(-392.6, -478.1), Vector2(-392.7, -476.6), Vector2(-391.9, -475.0)]:
		Props.add_ball_top_bollard(st, _at(p))

	Props.add_bike_dock(st, _at(Vector2(-382.7, -477.3), -17.0), 3, true)
	## The brown walking-direction arms stand apart from the cycle stands and stay clear of the crossing.
	var sign := _at(Vector2(-388.9, -478.8), -19.0)
	Props._xbox(st, sign, Vector3(0, 1.20, 0), Vector3(0.09, 2.40, 0.09), Color("#674a38"))
	for i in 3:
		var side := -1.0 if i % 2 == 0 else 1.0
		Props._xbox(st, sign, Vector3(0.52 * side, 2.28 - 0.20 * i, 0), Vector3(0.99, 0.13, 0.06), Color("#785542"))


## The cream tent's high cloth centre, on the café pavement beside the Oboźna bend.
func _obozna_cover(st: SurfaceTool) -> void:
	var xf := _at(Vector2(-408.05, -486.03), -19.0)
	var eaves: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1.65, -1.55), Vector2(-1.65, 1.55), Vector2(1.65, 1.55), Vector2(1.65, -1.55)]:
		var eave := xf * Vector3(corner.x, 2.58, corner.y)
		eaves.append(eave)
		var p := xf * Vector3(corner.x, 0.0, corner.y)
		var g: float = map.ground_height(p.x, p.z)
		Props.box(st, Vector3(p.x, (g + eave.y) * 0.5, p.z), Vector3(0.08, eave.y - g, 0.08), IRON)
	for i in 4:
		var a := eaves[i]
		var b := eaves[(i + 1) % 4]
		var top := xf * Vector3(0.0, 3.45, 0.0)
		var n := (b - a).cross(top - a).normalized()
		Props.tri(st, a, b, top, n, CLOTH.darkened(0.05 * (i % 2)))
		_quad(st, a - Vector3.UP * 0.20, b - Vector3.UP * 0.20, b, a, CLOTH)


## Courtyard foliage uses the street kit's faceted crown and the place kit's small bush.
## The car court already has its two low structures in the city building data.
func _ministry(st: SurfaceTool) -> void:
	_fountain(st)
	for i in TREES.size():
		var tree := TREES[i]
		var p := Vector2(tree.x, tree.y)
		# The two trees between car courts are narrower across the service lane.
		var narrow := i == 9 or i == 10
		var xf := _at(p, -16.0 if narrow else i * 43.0)
		var crown_height := tree.z * 0.67
		var trunk_top := tree.z - crown_height * 0.87
		Props._xbox(st, xf, Vector3(0.0, trunk_top * 0.5, 0.0), Vector3(0.28, trunk_top, 0.28), BARK)
		xf.origin.y += tree.z - crown_height * 0.5
		var cross_radius := tree.w if not narrow else (1.75 if i == 9 else 1.43)
		StreetParts._crown(st, xf, Vector3(cross_radius, crown_height * 0.5, tree.w * 0.98), LEAVES[i % LEAVES.size()])
		if i < 9:
			for j in 2:
				var d := Vector2.from_angle(i * 2.3 + j * 1.8) * (0.95 + 0.45 * j)
				Kit.bush(st, _at(p + d).origin, 0.66 + 0.19 * j, 0.58 + 0.18 * j, LEAVES[(i + j + 1) % LEAVES.size()])
	for row: Array in MINISTRY_EDGES:
		_hedge(st, row[0], row[1], row[2])
	_bin(st, _at(Vector2(-585.7, -500.9)))
	_bed(st, Vector2(-571.8, -361.6), Vector2(1.85, 1.45), -17.0, Color("#826d54"))
	_bed(st, Vector2(-508.2, -386.5), Vector2(1.4, 2.5), -17.0, Color("#887454"))
	_bed(st, Vector2(-515.7, -395.2), Vector2(1.7, 2.1), -17.0, Color("#837153"))


## Four lobes in the court's rotated frame. A light coping returns down to a recessed basin.
## Four arcs of low shrubs give the lobes their dark green outline in the aerial view.
func _fountain(st: SurfaceTool) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	const SIDES := 40
	var water_y := _at(FOUNTAIN).origin.y
	for i in SIDES:
		var a := TAU * i / SIDES
		var d := Vector2.from_angle(a + BASIN_ANGLE)
		var r := 7.52 + 1.62 * cos(a * 4.0)
		outer.append(FOUNTAIN + d * r)
		inner.append(FOUNTAIN + d * (r - 0.42))
		for fraction: float in [0.33, 0.66, 1.0]:
			var p := FOUNTAIN.lerp(outer[i], fraction)
			water_y = maxf(water_y, float(map.ground_height(p.x, p.y)))
	## A level waterline above the local paving and below the coping, even on the sloped court.
	water_y += 0.10
	_border(st, outer, inner, 0.0, STONE, water_y + 0.28)
	var centre := Vector3(FOUNTAIN.x, water_y, FOUNTAIN.y)
	for i in SIDES:
		var a := inner[i]
		var b := inner[(i + 1) % SIDES]
		Props.tri(st, centre, Vector3(a.x, water_y, a.y), Vector3(b.x, water_y, b.y),
			Vector3.UP, Color("#827f65"))
	for lobe in 4:
		for j in range(-3, 4):
			var a := lobe * PI * 0.5 + j * 0.117
			var r := 7.52 + 1.62 * cos(a * 4.0) + 1.15
			var p := FOUNTAIN + Vector2.from_angle(a + BASIN_ANGLE) * r
			Kit.bush(st, _at(p).origin, 0.68 + 0.10 * (absi(j) % 2), 0.61 + 0.09 * absi(j), HEDGE)


## A thin closed ribbon for the coping and hedge boundary. Its foot follows the ground so
## the mesh meets the court grade all the way round.
func _border(st: SurfaceTool, outer: PackedVector2Array, inner: PackedVector2Array, height: float,
		colour: Color, level := NAN) -> void:
	for i in outer.size():
		var j := (i + 1) % outer.size()
		var a := _at(outer[i]).origin
		var b := _at(outer[j]).origin
		var c := _at(inner[j]).origin
		var d := _at(inner[i]).origin
		var at := Vector3(a.x, a.y + height if is_nan(level) else level, a.z)
		var bt := Vector3(b.x, b.y + height if is_nan(level) else level, b.z)
		var ct := Vector3(c.x, c.y + height if is_nan(level) else level, c.z)
		var dt := Vector3(d.x, d.y + height if is_nan(level) else level, d.z)
		_quad(st, a, at, bt, b, colour.darkened(0.16))
		_quad(st, at, dt, ct, bt, colour.lightened(0.1))
		_quad(st, dt, d, c, ct, colour.darkened(0.22))


## A low continuous hedge with bevelled ends and a narrow top. Drape both ends over the ground.
func _hedge(st: SurfaceTool, a: Vector2, b: Vector2, half: float) -> void:
	var n := (b - a).normalized().orthogonal()
	var ring := PackedVector2Array([a + n * half, b + n * half, b - n * half, a - n * half])
	_plant_patch(st, ring, 0.48, HEDGE)


## Little oval beds sit in the lawn, leaving the stone paths to the map.
func _bed(st: SurfaceTool, p: Vector2, r: Vector2, angle: float, colour: Color) -> void:
	var ring := PackedVector2Array()
	for i in 10:
		ring.append(p + (Vector2.from_angle(TAU * i / 10.0) * r).rotated(deg_to_rad(angle)))
	_plant_patch(st, ring, 0.16, colour)
	for i in 4:
		var a := TAU * i / 4.0 + 0.36
		var d := (Vector2.from_angle(a) * r * 0.52).rotated(deg_to_rad(angle))
		Kit.bush(st, _at(p + d).origin, 0.27 + 0.04 * (i % 2), 0.31 + 0.04 * i, LEAVES[i])


## Low taper from the marked edge to the clipped or planted top.
func _plant_patch(st: SurfaceTool, ring: PackedVector2Array, height: float, colour: Color) -> void:
	var p := Vector2.ZERO
	for spot in ring:
		p += spot
	p /= float(ring.size())
	var centre := _at(p).origin + Vector3.UP * height
	for i in ring.size():
		var a := _at(ring[i]).origin
		var b := _at(ring[(i + 1) % ring.size()]).origin
		var c := b.lerp(centre, 0.10) + Vector3.UP * height * 0.90
		var d := a.lerp(centre, 0.10) + Vector3.UP * height * 0.90
		_quad(st, a, d, c, b, colour.darkened(0.17))
		Props.tri(st, centre, d, c, Vector3.UP, colour.lightened(0.045 * (i % 3)))


## A narrow street display on two posts. The poster is a small unlettered colour panel.
func _board(st: SurfaceTool, xf: Transform3D, panel: Color) -> void:
	for x: float in [-0.46, 0.46]:
		Props._xbox(st, xf, Vector3(x, 0.75, 0.0), Vector3(0.09, 1.50, 0.14), IRON)
	Props._xbox(st, xf, Vector3(0.0, 1.14, 0.0), Vector3(0.86, 1.15, 0.09), IRON)
	for side: float in [-1.0, 1.0]:
		var origin := xf * Vector3(0.0, 1.14, 0.055 * side)
		Props.obox(st, origin, xf.basis, Vector3(0.75, 0.99, 0.035), panel)


## Dark cylindrical litter bin with a visible opening in its lid.
func _bin(st: SurfaceTool, xf: Transform3D) -> void:
	for i in 8:
		var a := Vector3(cos(i * TAU / 8.0), 0.0, sin(i * TAU / 8.0))
		var b := Vector3(cos((i + 1) * TAU / 8.0), 0.0, sin((i + 1) * TAU / 8.0))
		var top := Vector3.UP * 0.84
		var pa := xf * (a * 0.24 + top)
		var pb := xf * (b * 0.24 + top)
		_quad(st, xf * (a * 0.23), pa, pb, xf * (b * 0.23), IRON.lightened(0.035 * (i % 3)))
		_quad(st, pa, xf * (a * 0.12 + top), xf * (b * 0.12 + top), pb, IRON.lightened(0.24))
		var low := top - Vector3.UP * 0.075
		Props.tri(st, xf * low, xf * (a * 0.235 + low), xf * (b * 0.235 + low), Vector3.UP, IRON.darkened(0.62))


## A face's first two edges select its outward side, even on the sloping court.
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	Props.tri(st, a, b, c, n, colour)
	Props.tri(st, a, c, d, (c - a).cross(d - a).normalized(), colour)
