extends "res://scripts/place.gd"
## Plac Konstytucji / MDM square dressing (pass A, 2026-12-18; docs/landmarks/specs/mdm.md):
##  1. SW corner pub pavilion ("U SZWAGRA", parody of "U Szwejka" at Plac Konstytucji 1, wrapping
##     Hotel MDM's SW/W corner per ZTXz_h135/h180 and mdm_h090/h135/h180): dark-green dado and
##     framing, warm-lit pub windows (LIT_WINDOW), green-and-white striped sloped awning with
##     valance, pale flat roof deck, under-awning warm bulbs (LIT_SIGN) and a solid collider.
##  2. Plac Konstytucji central car park, east parking pocket and Hotel MDM forecourt bays:
##     warm granite-paver bay pads, crisp white painted bay dividers, low cylindrical stone
##     bollards along the central island kerbs, two parking meters (parkomaty), and ~60 varied
##     pushable parked cars through `SoftThings.add_parked`.
## Poured static geometry joins the sector's Places mesh (0 own draw calls); parked cars share
## one MultiMesh through SoftThings on both runtime and prebuilt city paths.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")

const GREEN_DARK := Color("#1a432b")
const GREEN_DADO := Color("#1f5033")
const GREEN_STRIPE := Color("#215d37")
const WHITE_STRIPE := Color("#f2efe6")
const PAVILION_ROOF := Color("#dcd8cc")
const PAVILION_GLASS := Color("#253932")
const LAMP_WARM := Color("#ffe2a6")
const PAVER_PAD := Color("#aba79c")
const BAY_PAINT := Color("#e4e2da")
const BOLLARD_STONE := Color("#b7b1a1")
const BOLLARD_DARK := Color("#8d8779")
const METER_BODY := Color("#3a3e44")
const METER_SCREEN := Color("#8fd6ff")

const CAR_PAINTS: Array[Color] = [
	Color("#e6e4de"), Color("#c2c5c9"), Color("#70757c"), Color("#2c3036"),
	Color("#213554"), Color("#8e2e2a"), Color("#b8ad96"), Color("#345040"),
	Color("#4a5360"), Color("#d6d8dc"),
]

## SW corner pavilion ("U SZWAGRA") wing specs: [origin, along_unit, outward_unit, length, depth].
## North wing faces Plac Konstytucji along Hotel MDM's front; west wing continues south along
## Waryńskiego without overlapping the north wing's footprint.
const PAVILION_WINGS := [
	[Vector2(-545.0, 1393.5), Vector2(0.936, -0.352), Vector2(-0.352, -0.936), 8.4, 3.2],
	[Vector2(-545.0, 1396.8), Vector2(-0.082, 0.997), Vector2(-0.997, -0.082), 12.8, 3.4],
]

## Parking bay rows: [p0, p1, step, off_normal, count, car_mask_seed, draw_pad].
## Every bay is verified clear of all main carriageways, service aisles (road 744/2824/2825/287),
## tram tracks, candelabra plinths, buildings and existing baked parked cars.
const BAY_ROWS := [
	# Central island east-north long row (facing west onto aisle road[744])
	[Vector2(-554.0, 1237.3), Vector2(-538.4, 1281.0), 2.65, 4.9, 18, 11, true],
	# Central island east-mid bays (south of existing cars at z=1291..1303)
	[Vector2(-532.9, 1307.6), Vector2(-532.4, 1313.0), 2.65, 4.9, 3, 29, true],
	# Central island west row (z=1291..1321, facing east onto aisle road[744])
	[Vector2(-535.6, 1291.2), Vector2(-532.7, 1320.6), 2.65, -4.9, 12, 47, true],
	# Central island middle-east back-to-back rows (between road[2824] and road[2825])
	[Vector2(-529.0, 1321.6), Vector2(-515.0, 1316.7), 2.65, -4.9, 6, 61, true],
	[Vector2(-527.0, 1337.9), Vector2(-511.0, 1332.4), 2.65, 4.9, 6, 73, true],
	# Central island south pockets (north of west and centre candelabras, ZTXz_h090/h135)
	[Vector2(-526.0, 1337.5), Vector2(-516.8, 1334.3), 2.65, -4.9, 4, 83, true],
	[Vector2(-544.5, 1344.3), Vector2(-533.0, 1340.1), 2.65, -4.9, 5, 97, true],
	# East car park pocket (south of east_square and flanking service loop road[287])
	[Vector2(-465.5, 1296.8), Vector2(-450.5, 1291.3), 2.65, -3.5, 6, 109, true],
	[Vector2(-469.2, 1321.2), Vector2(-464.5, 1334.0), 2.65, 5.6, 5, 127, true],
	[Vector2(-468.2, 1327.8), Vector2(-461.8, 1345.2), 2.65, -5.6, 5, 139, true],
	# Hotel MDM forecourt bays (west half of front, leaving east hotel entrance bay open)
	[Vector2(-534.0, 1390.5), Vector2(-522.0, 1386.0), 3.0, 2.5, 4, 151, false],
]

## Painted-only bay block under the existing baked cars on the central island (z=1290..1304).
const EXISTING_BAY_ROW := [Vector2(-535.3, 1290.6), Vector2(-533.2, 1303.8), 2.65, 4.9, 6]

## Chunky cylindrical stone bollards along the central island's west & south kerbs (ZTXz_h045..h180).
const BOLLARD_SPANS := [
	[Vector2(-543.8, 1290.0), Vector2(-541.5, 1321.5), 10],
	[Vector2(-544.2, 1349.8), Vector2(-533.0, 1345.8), 5],
	[Vector2(-526.2, 1343.3), Vector2(-516.4, 1339.9), 4],
]

## Parking meters (parkomaty) on the south central island (ZTXz_h135).
const METERS := [
	[Vector2(-530.5, 1344.2), 0.35],
	[Vector2(-528.8, 1322.2), 1.92],
]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 1. SW corner pub pavilion ("U SZWAGRA", parody of U Szwejka).
	var col_faces := PackedVector3Array()
	for wing: Array in PAVILION_WINGS:
		_build_pavilion_wing(st, col_faces, wing[0], wing[1], wing[2], float(wing[3]), float(wing[4]))
	_add_collider(col_faces)

	# 2. Central island, east pocket & Hotel MDM forecourt parking bays + parked cars.
	var car_spots: Array[Transform3D] = []
	var car_paints: Array[Color] = []
	var paint_idx := 0
	for row: Array in BAY_ROWS:
		var p0: Vector2 = row[0]
		var p1: Vector2 = row[1]
		var step: float = float(row[2])
		var off_n: float = float(row[3])
		var n_bays: int = int(row[4])
		var seed_k: int = int(row[5])
		var draw_pad: bool = bool(row[6])
		_build_bay_row(st, car_spots, car_paints, p0, p1, step, off_n, n_bays, seed_k, draw_pad, paint_idx)
		paint_idx += n_bays

	# Painted bay lines under the already-baked cars on the central island.
	_build_bay_paint_only(st, EXISTING_BAY_ROW[0], EXISTING_BAY_ROW[1],
			float(EXISTING_BAY_ROW[2]), float(EXISTING_BAY_ROW[3]), int(EXISTING_BAY_ROW[4]))

	# 3. Chunky low stone bollards & parking meters on the central island.
	for span: Array in BOLLARD_SPANS:
		var a: Vector2 = span[0]
		var b: Vector2 = span[1]
		var nb: int = int(span[2])
		for k in nb:
			var t := float(k) / float(maxi(1, nb - 1))
			_add_stone_bollard(st, a.lerp(b, t))
			count += 1
	for m: Array in METERS:
		_add_parking_meter(st, m[0], float(m[1]))
		count += 1

	pour(st.commit(), true, "MdmSquareDressing", Vector2(-525.0, 1340.0))

	var parked: Callable = ctx.get("parked", Callable())
	if parked.is_valid() and not car_spots.is_empty():
		parked.call(car_spots, Models.parked_painted_mesh(), Models.material(), car_paints)


func _build_pavilion_wing(st: SurfaceTool, col_faces: PackedVector3Array,
		origin: Vector2, a_dir: Vector2, b_out: Vector2, length: float, depth: float) -> void:
	var a := a_dir.normalized()
	var b := b_out.normalized()
	var mid := origin + a * (length * 0.5) - b * (depth * 0.5)
	var gy: float = map.terrain_height(mid.x, mid.y)
	var basis := Basis(Vector3(a.x, 0.0, a.y), Vector3.UP, Vector3(b.x, 0.0, b.y))
	var xf := Transform3D(basis, Vector3(origin.x, gy, origin.y))

	# Main dark-green dado base (-0.15..0.92 m) and upper fascia box (2.56..3.64 m).
	_lbox(st, xf, Vector3(length * 0.5, 0.385, -depth * 0.5), Vector3(length, 1.07, depth), GREEN_DADO)
	_lbox(st, xf, Vector3(length * 0.5, 3.10, -depth * 0.5), Vector3(length, 1.08, depth), GREEN_DARK)
	# Pale flat membrane roof deck (3.67..3.79 m, 3 cm proud of fascia top) matching 3D Tiles top view.
	_lbox(st, xf, Vector3(length * 0.5, 3.73, -depth * 0.5), Vector3(length - 0.20, 0.12, depth - 0.20), PAVILION_ROOF)
	# Recessed interior glazed pub block (0.96..2.52 m, >3 cm from dado/fascia) with warm LIT_WINDOW glow.
	_lbox(st, xf, Vector3(length * 0.5, 1.74, -depth * 0.5), Vector3(length - 0.24, 1.56, depth - 0.24),
			PAVILION_GLASS, Models.LIT_WINDOW)

	# Structural dark-green corner posts & mullions proud of glass by 6 cm (z in [-0.04..+0.08], >3 cm clear of dado/fascia).
	var bays := maxi(3, roundi(length / 2.1))
	for i in bays + 1:
		var u := lerpf(0.12, length - 0.12, float(i) / float(bays))
		_lbox(st, xf, Vector3(u, 1.74, 0.02), Vector3(0.14, 1.48, 0.10), GREEN_DARK)
	# Side end posts completely disjoint in z from front mullions and glass.
	for end_u: float in [0.05, length - 0.05]:
		_lbox(st, xf, Vector3(end_u, 1.74, -depth * 0.5), Vector3(0.10, 1.48, depth - 0.36), GREEN_DARK)

	# Green-and-white striped sloped awning projecting 1.35 m outward below the fascia sign band.
	var stripes := maxi(8, roundi(length / 0.55))
	var sw := length / float(stripes)
	var awning_top := 2.86
	var awning_lip := 2.40
	var awning_out := 1.38
	for s in stripes:
		var u0 := float(s) * sw
		var u1 := u0 + sw
		var col := GREEN_STRIPE if s % 2 == 0 else WHITE_STRIPE
		# Top sloped stripe quad (facing up-outward) and front valance drop (0.24 m).
		var p0 := xf * Vector3(u0, awning_top, 0.02)
		var p1 := xf * Vector3(u1, awning_top, 0.02)
		var p2 := xf * Vector3(u1, awning_lip, awning_out)
		var p3 := xf * Vector3(u0, awning_lip, awning_out)
		_quad(st, p0, p1, p2, p3, col)
		_quad(st, p3, p2, p1, p0, col.darkened(0.18))
		var v0 := xf * Vector3(u0, awning_lip, awning_out)
		var v1 := xf * Vector3(u1, awning_lip, awning_out)
		var v2 := xf * Vector3(u1, awning_lip - 0.24, awning_out)
		var v3 := xf * Vector3(u0, awning_lip - 0.24, awning_out)
		_quad(st, v0, v1, v2, v3, col)
		_quad(st, v3, v2, v1, v0, col.darkened(0.15))

	# Warm under-awning pub lamps glowing at night (LIT_SIGN).
	var lamps := maxi(3, roundi(length / 2.6))
	for k in lamps:
		var lu := lerpf(1.0, length - 1.0, float(k) / float(maxi(1, lamps - 1)))
		_lbox(st, xf, Vector3(lu, 2.52, 0.42), Vector3(0.24, 0.08, 0.14), LAMP_WARM, Models.LIT_SIGN)

	# Collider box walls for this wing.
	var c0 := xf * Vector3(0.0, -0.2, 0.0)
	var c1 := xf * Vector3(length, -0.2, 0.0)
	var c2 := xf * Vector3(length, -0.2, -depth)
	var c3 := xf * Vector3(0.0, -0.2, -depth)
	var up := Vector3(0.0, 3.8, 0.0)
	for edge: Array in [[c0, c1], [c1, c2], [c2, c3], [c3, c0]]:
		var ea: Vector3 = edge[0]
		var eb: Vector3 = edge[1]
		col_faces.append_array([ea, eb, eb + up, ea, eb + up, ea + up])
	count += 1


func _add_collider(faces: PackedVector3Array) -> void:
	if faces.is_empty():
		return
	var body := StaticBody3D.new()
	body.name = "MdmPavilionCollider"
	body.set_meta(&"solid", &"landmark")
	var cs := CollisionShape3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	cs.shape = shape
	body.add_child(cs)
	part(body)


func _build_bay_row(st: SurfaceTool, car_spots: Array[Transform3D], car_paints: Array[Color],
		p0: Vector2, p1: Vector2, step: float, off_n: float, n_bays: int, seed_k: int,
		draw_pad: bool, paint_offset: int) -> void:
	var diff := p1 - p0
	var length := diff.length()
	if length < 0.5 or n_bays <= 0:
		return
	var t := diff / length
	var n := Vector2(t.y, -t.x)
	var bay_d := 4.8
	var sgn := 1.0 if off_n >= 0.0 else -1.0
	var front_off := off_n - sgn * (bay_d * 0.5)
	var back_off := off_n + sgn * (bay_d * 0.5)
	var row_len := float(n_bays) * step
	var start_s := -step * 0.5

	if draw_pad:
		_ground_quad(st,
				p0 + t * (start_s - 0.25) + n * front_off,
				p0 + t * (start_s + row_len + 0.25) + n * front_off,
				p0 + t * (start_s + row_len + 0.25) + n * (back_off + sgn * 0.25),
				p0 + t * (start_s - 0.25) + n * (back_off + sgn * 0.25),
				0.025, PAVER_PAD)

	# White back line + perpendicular bay dividers at y = +0.055 m (3.0 cm above paver pad).
	var lw := 0.12
	_paint_strip(st,
			p0 + t * start_s + n * back_off,
			p0 + t * (start_s + row_len) + n * back_off,
			lw, 0.055, BAY_PAINT)
	for i in n_bays + 1:
		var s := start_s + float(i) * step
		_paint_strip(st,
				p0 + t * s + n * front_off,
				p0 + t * s + n * (back_off - sgn * 0.07),
				lw, 0.055, BAY_PAINT)

	# Populate ~80% of bays with varied parked cars facing the aisle.
	var face := -n if off_n >= 0.0 else n
	var yaw := atan2(-face.x, -face.y)
	for k in n_bays:
		# Deterministic realistic gaps (~1 in 5 bays open).
		if (seed_k + k * 7) % 5 == 0:
			continue
		var s := float(k) * step
		var c := p0 + t * s + n * off_n
		var cyaw := yaw + (PI if (seed_k + k * 3) % 4 == 0 else 0.0)
		var gy: float = map.terrain_height(c.x, c.y)
		car_spots.append(Transform3D(Basis(Vector3.UP, cyaw), Vector3(c.x, gy, c.y)))
		car_paints.append(CAR_PAINTS[(paint_offset + k * 3 + seed_k) % CAR_PAINTS.size()])


func _build_bay_paint_only(st: SurfaceTool, p0: Vector2, p1: Vector2, step: float, off_n: float, n_bays: int) -> void:
	var diff := p1 - p0
	var length := diff.length()
	if length < 0.5:
		return
	var t := diff / length
	var n := Vector2(t.y, -t.x)
	var bay_d := 4.8
	var sgn := 1.0 if off_n >= 0.0 else -1.0
	var front_off := off_n - sgn * (bay_d * 0.5)
	var back_off := off_n + sgn * (bay_d * 0.5)
	var row_len := float(n_bays) * step
	var start_s := -step * 0.5
	_ground_quad(st,
			p0 + t * (start_s - 0.25) + n * front_off,
			p0 + t * (start_s + row_len + 0.25) + n * front_off,
			p0 + t * (start_s + row_len + 0.25) + n * (back_off + sgn * 0.25),
			p0 + t * (start_s - 0.25) + n * (back_off + sgn * 0.25),
			0.025, PAVER_PAD)
	_paint_strip(st, p0 + t * start_s + n * back_off, p0 + t * (start_s + row_len) + n * back_off, 0.12, 0.055, BAY_PAINT)
	for i in n_bays + 1:
		var s := start_s + float(i) * step
		_paint_strip(st, p0 + t * s + n * front_off, p0 + t * s + n * (back_off - sgn * 0.07), 0.12, 0.055, BAY_PAINT)


func _add_stone_bollard(st: SurfaceTool, at: Vector2) -> void:
	var gy: float = map.terrain_height(at.x, at.y)
	var c := Vector3(at.x, gy, at.y)
	# Chunky tapered stone bollard (6 sides): base collar + tapered drum + rounded cap.
	_taper_cyl(st, c, -0.04, 0.14, 0.22, 0.21, 6, BOLLARD_DARK, false)
	_taper_cyl(st, c, 0.14, 0.52, 0.20, 0.16, 6, BOLLARD_STONE, false)
	_taper_cyl(st, c, 0.52, 0.58, 0.16, 0.11, 6, BOLLARD_STONE.lightened(0.05), true)


func _add_parking_meter(st: SurfaceTool, at: Vector2, yaw: float) -> void:
	var gy: float = map.terrain_height(at.x, at.y)
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, gy, at.y))
	_lbox(st, xf, Vector3(0.0, 0.72, 0.0), Vector3(0.32, 1.48, 0.24), METER_BODY)
	_lbox(st, xf, Vector3(0.0, 1.18, 0.13), Vector3(0.20, 0.24, 0.04), METER_SCREEN, Models.LIT_SIGN)


func _taper_cyl(st: SurfaceTool, at: Vector3, y0: float, y1: float, r0: float, r1: float,
		sides: int, col: Color, cap_top: bool) -> void:
	for i in sides:
		var a0 := float(i) * TAU / float(sides)
		var a1 := float(i + 1) * TAU / float(sides)
		var p0 := at + Vector3(cos(a0) * r0, y0, sin(a0) * r0)
		var p1 := at + Vector3(cos(a1) * r0, y0, sin(a1) * r0)
		var p2 := at + Vector3(cos(a1) * r1, y1, sin(a1) * r1)
		var p3 := at + Vector3(cos(a0) * r1, y1, sin(a0) * r1)
		_quad(st, p0, p1, p2, p3, col)
		if cap_top and i > 0 and i < sides - 1:
			var t0 := at + Vector3(r1, y1, 0.0)
			_tri(st, t0, p2, p3, col)


func _ground_quad(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, col: Color) -> void:
	var pa := Vector3(a.x, float(map.terrain_height(a.x, a.y)) + lift, a.y)
	var pb := Vector3(b.x, float(map.terrain_height(b.x, b.y)) + lift, b.y)
	var pc := Vector3(c.x, float(map.terrain_height(c.x, c.y)) + lift, c.y)
	var pd := Vector3(d.x, float(map.terrain_height(d.x, d.y)) + lift, d.y)
	# Ensure upward-facing normal (+Y) under Godot CW front-face winding.
	var n := (pc - pa).cross(pb - pa)
	if n.y >= 0.0:
		_quad(st, pa, pb, pc, pd, col)
	else:
		_quad(st, pa, pd, pc, pb, col)


func _paint_strip(st: SurfaceTool, a: Vector2, b: Vector2, width: float, lift: float, col: Color) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.05:
		return
	var perp := Vector2(-d.y, d.x) * (width * 0.5 / l)
	_ground_quad(st, a - perp, b - perp, b + perp, a + perp, lift, col)


func _lbox(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, col: Color, mode := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, col, mode)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, mode := Models.FIXED) -> void:
	_tri(st, a, b, c, col, mode)
	_tri(st, a, c, d, col, mode)


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, mode := Models.FIXED) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.length_squared() < 0.25:
		return
	var uv := Vector2(mode, 0.0)
	for v: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.set_color(col)
		st.set_uv(uv)
		st.add_vertex(v)
