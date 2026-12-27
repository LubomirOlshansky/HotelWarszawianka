extends "res://scripts/landmarks/shared.gd"
## The Mazowiecka street fronts between Traugutta and Świętokrzyska. Plan F6 fixes the party
## walls, the laser survey sets the roof levels, and the street photos set the bay rhythms.
## Heights are metres over the site's lowest ground.

const MZ_GLASS := Color("#48535a")
const MZ_IRON := Color("#34332f")
const MZ_ZINC := Color("#9b9fa1")

# The bank's U, from the Mazowiecka party wall around the three streets and back through the court.
const MZ_BANK: PackedVector2Array = [Vector2(-750.9, -468.1), Vector2(-757.2, -508.5),
	Vector2(-668.4, -535.9), Vector2(-659.0, -530.5), Vector2(-650.9, -488.9),
	Vector2(-667.0, -485.3), Vector2(-673.4, -515.0), Vector2(-737.6, -496.9),
	Vector2(-738.6, -495.5), Vector2(-734.5, -471.9)]
const MZ_BANK_DECK: PackedVector2Array = [Vector2(-745.4, -469.4), Vector2(-751.0, -504.5),
	Vector2(-669.2, -529.1), Vector2(-664.7, -526.6), Vector2(-657.3, -487.4),
	Vector2(-665.9, -485.6), Vector2(-672.5, -516.2), Vector2(-738.0, -498.0),
	Vector2(-739.8, -495.7), Vector2(-735.7, -471.6)]
const MZ_BANK_WALL := Color("#c8b696")
const MZ_BANK_TRIM := Color("#e8d8b9")
const MZ_BANK_BASE := Color("#9e8c73")
const MZ_BANK_FRAME := Color("#50493b")
const MZ_BANK_ROOF := Color("#565c62")
const MZ_BANK_EAVES := [18.1, 18.1, 18.1, 18.1, 18.1, 21.15, 21.15, 21.15, 21.15, 21.15]
const MZ_BANK_RIDGE := 22.1

const MZ_14: PackedVector2Array = [Vector2(-746.8, -441.7), Vector2(-750.9, -468.1),
	Vector2(-734.5, -471.9), Vector2(-729.4, -443.4)]
const MZ_14_ANNEX: PackedVector2Array = [Vector2(-729.4, -443.4), Vector2(-734.5, -471.9),
	Vector2(-720.1, -474.8), Vector2(-714.9, -444.7)]
const MZ_14_WALL := Color("#aaa298")
const MZ_14_TRIM := Color("#cec4b3")
const MZ_14_FRAME := Color("#e0dbd0")
const MZ_14_BASE := Color("#85827a")
const MZ_14_ROOF := Color("#53575b")

const MZ_12: PackedVector2Array = [Vector2(-737.9, -396.7), Vector2(-745.4, -441.9),
	Vector2(-732.5, -443.1), Vector2(-725.0, -397.6)]
const MZ_12_ANNEX: PackedVector2Array = [Vector2(-725.0, -397.6), Vector2(-732.5, -443.1),
	Vector2(-714.9, -444.7), Vector2(-707.7, -398.4)]
const MZ_12_WALL := Color("#a9a398")
const MZ_12_TRIM := Color("#c9c4b9")
const MZ_12_FRAME := Color("#e8e5dc")
const MZ_12_BASE := Color("#858783")
const MZ_12_GREEN := Color("#667d6c")

const MZ_11A: PackedVector2Array = [Vector2(-760.4, -400.8), Vector2(-764.5, -418.9),
	Vector2(-771.3, -417.5), Vector2(-771.5, -418.9), Vector2(-779.2, -417.3), Vector2(-774.9, -396.9),
	Vector2(-768.7, -398.6)]
const MZ_11A_WING: PackedVector2Array = [Vector2(-774.9, -396.9), Vector2(-779.2, -417.3),
	Vector2(-789.6, -415.2), Vector2(-785.2, -394.2)]
const MZ_11A_ARCADE: PackedVector2Array = [Vector2(-758.6, -420.2), Vector2(-755.3, -402.1),
	Vector2(-756.7, -401.8), Vector2(-760.0, -419.9)]
const MZ_11A_BRICK := Color("#99786e")
const MZ_11A_STONE := Color("#ac9b7e")
const MZ_11A_TRIM := Color("#cbb898")
const MZ_11A_FRAME := Color("#e0d4c0")
const MZ_11A_ROOF := Color("#555353")

const MZ_11: PackedVector2Array = [Vector2(-755.6, -402.0), Vector2(-750.2, -363.9),
	Vector2(-763.3, -361.6), Vector2(-768.7, -398.6)]
const MZ_11_STAIRS_N: PackedVector2Array = [Vector2(-767.12, -388.0), Vector2(-766.35, -382.7),
	Vector2(-770.5, -382.1), Vector2(-771.2, -387.4)]
const MZ_11_STAIRS_S: PackedVector2Array = [Vector2(-764.60, -370.7), Vector2(-763.82, -365.4),
	Vector2(-768.0, -364.8), Vector2(-768.8, -370.1)]
const MZ_11_WALL := Color("#ac9574")
const MZ_11_REAR := Color("#b9ada0")
const MZ_11_TRIM := Color("#79614b")
const MZ_11_FRAME := Color("#e2dfd3")
const MZ_11_ROOF := Color("#62656a")

const MZ_9: PackedVector2Array = [Vector2(-749.8, -364.0), Vector2(-746.0, -330.1),
	Vector2(-760.1, -325.3), Vector2(-764.4, -361.4)]
const MZ_9_STEP: PackedVector2Array = [Vector2(-762.67, -347.1), Vector2(-762.02, -341.7),
	Vector2(-764.2, -341.4), Vector2(-764.9, -346.8)]
const MZ_9_WALL := Color("#d1cfc4")
const MZ_9_TRIM := Color("#e9e6da")
const MZ_9_FRAME := Color("#aaa79c")
const MZ_9_BASE := Color("#858988")
const MZ_9_ROOF := Color("#6a6b70")

const MZ_7: PackedVector2Array = [Vector2(-746.0, -330.1), Vector2(-744.1, -306.9),
	Vector2(-758.3, -302.6), Vector2(-760.1, -325.3)]
const MZ_7_STEP: PackedVector2Array = [Vector2(-759.82, -322.1), Vector2(-759.40, -316.9),
	Vector2(-761.1, -316.8), Vector2(-761.6, -321.6)]
const MZ_7_WALL := Color("#888177")
const MZ_7_REAR := Color("#b2aca1")
const MZ_7_TRIM := Color("#b4a794")
const MZ_7_FRAME := Color("#ded9c9")
const MZ_7_ROOF := Color("#c2c9ce")

const MZ_68: PackedVector2Array = [Vector2(-734.5, -365.1), Vector2(-730.5, -323.6),
	Vector2(-714.4, -328.2), Vector2(-721.7, -367.3)]
const MZ_68_LINK: PackedVector2Array = [Vector2(-718.04, -347.5), Vector2(-716.56, -339.6),
	Vector2(-707.38, -340.8), Vector2(-709.2, -349.6)]
const MZ_68_WING: PackedVector2Array = [Vector2(-709.2, -349.6), Vector2(-680.5, -355.9),
	Vector2(-677.7, -344.1), Vector2(-706.8, -337.8)]
const MZ_68_WALL := Color("#aca497")
const MZ_68_TRIM := Color("#ccc6b8")
const MZ_68_FRAME := Color("#66635b")
const MZ_68_BASE := Color("#64635c")
const MZ_68_ROOF := Color("#646971")
const MZ_68_AWNING := Color("#405a48")
const MZ_68_OPEN := Vector2(0.19, 0.32)

const MZ_24: PackedVector2Array = [Vector2(-730.5, -323.6), Vector2(-727.0, -284.4),
	Vector2(-711.3, -286.0), Vector2(-714.5, -320.2), Vector2(-713.6, -320.3), Vector2(-714.4, -328.2)]
const MZ_24_WALL := Color("#c9c5b8")
const MZ_24_TRIM := Color("#dcd5c3")
const MZ_24_FRAME := Color("#5d5c54")
const MZ_24_STONE := Color("#aaa090")
const MZ_24_ROOF := Color("#535960")


func _find_mazowiecka_houses() -> void:
	_mz_find("traugutta_7_9", &"_build_traugutta_7_9",
		[Vector2(-754.0, -503.0), Vector2(-669.0, -532.0), Vector2(-744.0, -502.0), Vector2(-673.0, -522.0)], [MZ_BANK])
	_mz_find("mazowiecka_14", &"_build_mazowiecka_14",
		[Vector2(-749.5, -466.0), Vector2(-741.0, -455.0), Vector2(-725.0, -460.0)], [MZ_14, MZ_14_ANNEX])
	_mz_find("mazowiecka_12", &"_build_mazowiecka_12",
		[Vector2(-741.0, -418.0), Vector2(-716.0, -420.0)], [MZ_12, MZ_12_ANNEX])
	_mz_find("mazowiecka_11a", &"_build_mazowiecka_11a",
		[Vector2(-770.0, -413.0), Vector2(-785.0, -407.0), Vector2(-757.05, -412.6)],
		[MZ_11A, MZ_11A_WING, MZ_11A_ARCADE])
	_mz_find("mazowiecka_11", &"_build_mazowiecka_11", [Vector2(-761.0, -381.0)],
		[MZ_11, MZ_11_STAIRS_N, MZ_11_STAIRS_S])
	_mz_find("mazowiecka_9", &"_build_mazowiecka_9", [Vector2(-756.0, -350.0)], [MZ_9, MZ_9_STEP])
	_mz_find("mazowiecka_7", &"_build_mazowiecka_7", [Vector2(-753.0, -318.0)], [MZ_7, MZ_7_STEP])
	_mz_find("mazowiecka_6_8", &"_build_mazowiecka_6_8",
		[Vector2(-733.6, -363.0), Vector2(-732.9, -352.0), Vector2(-731.4, -340.0),
			Vector2(-726.5, -352.2), Vector2(-696.9, -345.3)],
		[MZ_68, MZ_68_LINK, MZ_68_WING])
	_mz_find("mazowiecka_2_4", &"_build_mazowiecka_2_4",
		[Vector2(-721.5, -313.4), Vector2(-729.55, -314.45)], [MZ_24])


## A house takes the mapped outlines its `anchors` stand in and the sector bounds of its own plans.
func _mz_find(key: String, make: StringName, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		if zones.has(ring):
			continue
		zones.append(ring)
		# The map drops its own house by its vertex mean and the measured roof by the middle of its
		# box; either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).merge(_box_of(rings)).grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


## Convert the photographed bay axes, expressed as shares of the street front, into metres.
func _mz_axes(width: float, shares: Array) -> Array:
	var axes: Array = []
	for share: float in shares:
		axes.append(share * width)
	return axes


## A wall whose roof steps up at one end. The flat part uses the usual ground-aware wall.
func _mz_wall(a: Vector2, b: Vector2, out: Vector2, ya: float, yb: float, colour: Color) -> void:
	var lower := minf(ya, yb)
	_wall(a, b, _g - 1.1, _g + lower, out, colour)
	if is_equal_approx(ya, yb):
		return
	var high := a if ya > yb else b
	var no_uv := Vector2(-1.0, -1.0)
	_tri(Vector3(a.x, _g + lower, a.y), Vector3(b.x, _g + lower, b.y),
		Vector3(high.x, _g + maxf(ya, yb), high.y), Vector3(out.x, 0.0, out.y),
		colour, no_uv, no_uv, no_uv, -1.0)


## The seamed slopes follow a second plan ring. Capping that ring preserves every notch below.
func _mz_crown_roof(ring: PackedVector2Array, crown: PackedVector2Array, eaves: Array, ridge: float,
		colour: Color, seam: float) -> void:
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_mh_slope(ring[i], ring[j], crown[j], crown[i], eaves[i], eaves[j], ridge, ridge, colour, seam)
	_mode = M_STONE
	_cap(kit_ccw(crown), _g + ridge, colour.lightened(0.08))


## Traugutta 7/9. The former Schmidt corner is part of the present U, with the historic
## entrance at the opposite end on the Czackiego chamfer.
func _build_traugutta_7_9(_site: Dictionary) -> void:
	_g = _ground_under(MZ_BANK)
	for i in MZ_BANK.size():
		var j := (i + 1) % MZ_BANK.size()
		var colour := MZ_BANK_WALL
		if i >= 4:  # the yard is plastered lighter than the street, its west wing warmer
			colour = Color("#dfc5a3") if i >= 7 else Color("#efe3cf")
		_mz_wall(MZ_BANK[i], MZ_BANK[j], _out(MZ_BANK, MZ_BANK[i], MZ_BANK[j]),
			MZ_BANK_EAVES[i], MZ_BANK_EAVES[j], colour)
	_collide(MZ_BANK)
	_mz_bank_roof()

	var west := _mh_front(MZ_BANK, 0, "office_rows")
	_mz_bank_front(west, _mz_axes(west, [0.054, 0.147, 0.244, 0.346, 0.449, 0.554, 0.652, 0.752, 0.852, 0.951]), false)
	var north := _mh_front(MZ_BANK, 1, "office_rows")
	_mz_bank_front(north, _mz_axes(north, [0.026, 0.067, 0.108, 0.149, 0.190, 0.231, 0.273, 0.315, 0.358, 0.401, 0.445,
		0.502, 0.539, 0.576, 0.613, 0.650, 0.687, 0.725, 0.763, 0.801, 0.839, 0.878, 0.916, 0.955, 0.981]), true)
	_mz_bank_entrance()
	var east := _mh_front(MZ_BANK, 3, "office_rows")
	_mz_bank_front(east, _mz_axes(east, [0.057, 0.148, 0.242, 0.336, 0.430, 0.522, 0.617, 0.707, 0.803, 0.898, 0.963]), true)

	for side: Vector2i in [Vector2i(5, 8), Vector2i(6, 24), Vector2i(8, 8)]:
		var width := _mh_front(MZ_BANK, side.x, "office_rows")
		for y: float in [6.7, 10.85, 14.8, 18.25]:
			_kquad(0.5, width - 0.5, _g + y - 0.24, _g + y - 0.04, 0.05, Color("#f6f1e6"))
		_mz_yard_rows(width, side.y, [2.5, 6.7, 10.85, 14.8, 18.25], 1.25, 1.85)
		if side.x == 6:
			kit_face(0.08)
			kit_gateway(width * 0.5, _g + 0.1, 3.6, 1.7, Color("#f6f1e6"), true)
			kit_face(0.0)
	for detail: Vector3 in [Vector3(0, 9.0, -7.0), Vector3(0, 24.0, -8.5),
		Vector3(1, 12.0, -7.9), Vector3(1, 37.0, -9.1), Vector3(1, 62.0, -9.0),
		Vector3(1, 75.0, -8.5), Vector3(3, 17.0, -9.1), Vector3(3, 29.0, -9.5)]:
		_mh_front(MZ_BANK, int(detail.x), "office_rows")
		kit_chimney(detail.y, detail.z, _g + MZ_BANK_RIDGE - 0.15, 0.95, MZ_BANK_WALL, 1.3, MZ_ZINC)
	for detail: Vector3 in [Vector3(1, 22.0, -9.5), Vector3(1, 51.0, -10.0), Vector3(3, 10.0, -10.0)]:
		_mh_front(MZ_BANK, int(detail.x), "office_rows")
		_kbox(detail.y - 1.65, detail.y + 1.65, detail.z - 1.25, detail.z + 1.25,
			_g + MZ_BANK_RIDGE - 0.16, _g + MZ_BANK_RIDGE + 0.72, MZ_ZINC.darkened(0.18))


## The dark apron below the inset attic is distinct from the shallow roof above it.
func _mz_bank_roof() -> void:
	var foot := [18.59, 18.59, 18.59, 18.59, 18.59, 21.25, 21.25, 21.25, 21.25, 21.25]
	var attic_eave := 21.63
	var g := _g
	for i in MZ_BANK.size():
		var j := (i + 1) % MZ_BANK.size()
		var a := MZ_BANK_DECK[i]
		var b := MZ_BANK_DECK[j]
		_mh_slope(MZ_BANK[i], MZ_BANK[j], b, a, MZ_BANK_EAVES[i], MZ_BANK_EAVES[j],
			foot[j], foot[i], MZ_BANK_ROOF.darkened(0.10), 2.8)
		var out := _out(MZ_BANK_DECK, a, b)
		_mode = M_STONE
		_quad(Vector3(a.x, g + foot[i], a.y), Vector3(b.x, g + foot[j], b.y),
			Vector3(b.x, g + attic_eave, b.y), Vector3(a.x, g + attic_eave, a.y),
			Vector3(out.x, 0.0, out.y), MZ_BANK_WALL.darkened(0.08))
	var eaves: Array = []
	eaves.resize(MZ_BANK.size())
	eaves.fill(attic_eave)
	_mz_crown_roof(MZ_BANK_DECK, _ring_out(MZ_BANK_DECK, -0.52), eaves, MZ_BANK_RIDGE, MZ_BANK_ROOF, 4.3)
	for side: Vector2i in [Vector2i(0, 10), Vector2i(1, 24), Vector2i(2, 2), Vector2i(3, 10)]:
		var run := _mh_front(MZ_BANK_DECK, side.x, "office_rows")
		_mz_yard_rows(run, side.y, [19.15], 0.78, 1.48)


## The simple rebuilt wings and the more ornate historic range keep their different heads.
func _mz_bank_front(width: float, axes: Array, historic: bool) -> void:
	var g := _g
	_kquad(0.05, width - 0.05, g - 0.32, g + 5.0, 0.035, MZ_BANK_BASE)
	kit_face(0.04)
	kit_bands(0.12, width - 0.12, g + 0.25, g + 4.75, 0.56, MZ_BANK_BASE)
	kit_face(0.09)
	for u: float in axes:
		kit_tenement_window(u, g + 0.88, 2.48, 0.88, MZ_BANK_FRAME, MZ_BANK_BASE.lightened(0.16),
			Head.ARCH, MZ_GLASS.darkened(0.24), Bars.NONE)
		for x: float in [-0.47, 0.0, 0.47]:
			var head := 3.36 + sqrt(0.76 * 0.76 - x * x)
			_kquad(u + x - 0.032, u + x + 0.032, g + 0.92, g + head, 0.24, MZ_IRON)
		if width < 50.0:
			_mz_archivolt(u, g + 3.36, 0.98, 0.28, 0.162, MZ_BANK_TRIM.darkened(0.19))
	kit_face(0.0)
	kit_ledge(0.1, width - 0.1, g + 0.17, 0.37, MZ_BANK_BASE.darkened(0.2), 0.16)
	kit_ledge(0.08, width - 0.08, g + 4.94, 0.29, MZ_BANK_TRIM, 0.34)
	kit_ledge(0.08, width - 0.08, g + 9.51, 0.13, MZ_BANK_TRIM.darkened(0.08), 0.12)
	kit_ledge(0.08, width - 0.08, g + 17.52, 0.53, MZ_BANK_TRIM, 0.48)
	kit_shade(0.08, width - 0.08, g + 17.45, 0.34, MZ_BANK_WALL)
	for u: float in axes:
		var dressed := historic and (width < 50.0 or u < width * 0.52)
		kit_tenement_window(u, g + 5.86, 2.65, 0.78, MZ_BANK_FRAME, MZ_BANK_TRIM,
			Head.GABLE if dressed else Head.LINTEL, MZ_GLASS, Bars.TEE)
		kit_tenement_window(u, g + 10.12, 2.43, 0.68, MZ_BANK_FRAME, MZ_BANK_TRIM,
			Head.LINTEL, MZ_GLASS, Bars.MULLION)
		kit_casement(u, g + 14.17, 1.83, 0.61, MZ_BANK_FRAME, MZ_GLASS,
			Bars.MULLION, true, MZ_BANK_TRIM)


func _mz_bank_entrance() -> void:
	var width := _mh_front(MZ_BANK, 2, "office_rows")
	var g := _g
	_kquad(0.04, width - 0.04, g - 0.35, g + 5.0, 0.035, MZ_BANK_BASE)
	kit_face(0.045)
	kit_bands(0.06, width - 0.06, g + 0.2, g + 4.77, 0.56, MZ_BANK_BASE)
	kit_face(0.1)
	for u: float in _mz_axes(width, [0.17, 0.50, 0.83]):
		kit_door(u, g + 0.12, 3.25, 0.96, MZ_BANK_TRIM.darkened(0.12), Color("#896044"), true)
		kit_tenement_window(u, g + 5.75, 2.45, 1.08, MZ_BANK_FRAME, MZ_BANK_TRIM,
			Head.ARCH, MZ_GLASS, Bars.CROSS)
		kit_tenement_window(u, g + 10.32, 2.35, 0.8, MZ_BANK_FRAME, MZ_BANK_TRIM, Head.HOOD, MZ_GLASS)
		kit_casement(u, g + 14.17, 1.83, 0.69, MZ_BANK_FRAME, MZ_GLASS, Bars.MULLION, true, MZ_BANK_TRIM)
	for u: float in _mz_axes(width, [0.055, 0.335, 0.665, 0.945]):
		kit_column(u, 0.32, g + 0.16, g + 4.92, MZ_BANK_TRIM.darkened(0.08), 0.24)
	kit_face(0.0)
	kit_ledge(0.08, width - 0.08, g + 4.96, 0.38, MZ_BANK_TRIM, 0.67)
	kit_balcony_run(0.36, width - 0.36, g + 5.46, Rail.STONE_BALUSTERS, MZ_BANK_TRIM, MZ_BANK_TRIM, 0.6)
	kit_ledge(0.08, width - 0.08, g + 17.52, 0.53, MZ_BANK_TRIM, 0.48)


## Plain panes keep the yard in the building's storey rhythm. The only trim is on the street.
func _mz_yard_rows(width: float, count: int, floors: Array, pane_width: float, height: float) -> void:
	var axes: Array = []
	for i in count:
		axes.append(width * (i + 0.5) / count)
	var rows: Array = []
	for floor: float in floors:
		rows.append(_g + floor)
	kit_panes(axes, rows, pane_width, height, MZ_GLASS, 0.06)


## Edge zero of an attached wing touches or enters the street range, which supplies that wall.
func _mz_low_wing(ring: PackedVector2Array, height: float, wall: Color, roof: Color) -> void:
	for i in range(1, ring.size()):
		var j := (i + 1) % ring.size()
		_wall(ring[i], ring[j], _g - 1.1, _g + height, _out(ring, ring[i], ring[j]), wall)
	_mode = M_STONE
	_cap(kit_ccw(ring), _g + height, roof)
	_collide_low(ring, height)


## A shallow hipped sheet roof above the photographed elevations.
func _mz_hip(ring: PackedVector2Array, crown: PackedVector2Array, eave: float, ridge: float,
		wall: Color, roof: Color, spacing := 1.65, rear := Color.TRANSPARENT) -> void:
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var stone := rear if rear.a > 0.0 and i == 2 else wall
		_wall(ring[i], ring[j], _g - 1.1, _g + eave, _out(ring, ring[i], ring[j]), stone)
	_collide(ring)
	var eaves: Array = []
	eaves.resize(ring.size())
	eaves.fill(eave)
	_mz_crown_roof(ring, crown, eaves, ridge, roof, spacing)


## The long yard halls have no windows to speak of: what they show from above is a row of ridged
## skylights across the roof and, on the northern one, bright air ducts (3D Tiles).
func _mz_hall_roof(axis: Array, top: float, count: int, ducts: bool) -> void:
	var from: Vector2 = axis[0]
	var to: Vector2 = axis[1]
	var along := (to - from).normalized()
	var across := Vector2(-along.y, along.x)
	for i in count:
		var at := from.lerp(to, (i + 0.5) / count)
		kit_rooflight([at - across * 4.6, at + across * (0.4 if ducts else 4.6)], _g + top + 0.02, 1.25, 0.85, 1.6,
				Color("#a9bcc4"), Color("#d8dcda"))
	if not ducts:
		return
	kit_front(from, to)
	kit_face(0.0)
	var length := from.distance_to(to)
	for box: Array in [[0.04, 0.40, 3.4, 4.6, 1.3], [0.46, 0.93, 3.1, 4.2, 1.1], [0.12, 0.17, 1.4, 3.4, 1.0], [0.60, 0.66, 1.2, 3.1, 0.9]]:
		_kbox(length * box[0], length * box[1], box[2], box[3], _g + top - 0.03, _g + top + box[4], Color("#c9ccca"))



func _build_mazowiecka_14(_site: Dictionary) -> void:
	_g = _ground_under(MZ_14)
	var g := _g
	var eave := 19.12
	var wall_top := 21.32
	var attic := _ring_out(MZ_14, -1.17)
	_mh_flat(MZ_14, -1.1, eave, MZ_14_WALL, MZ_14_ROOF, MZ_ZINC)
	_mh_flat(attic, eave - 0.52, wall_top, MZ_14_WALL.darkened(0.11), MZ_14_ROOF, MZ_ZINC)
	_collide(MZ_14)
	_mz_low_wing(MZ_14_ANNEX, 6.15, MZ_14_BASE, MZ_14_ROOF.darkened(0.12))
	_mz_hall_roof([Vector2(-727.6, -471.0), Vector2(-722.8, -446.5)], 6.15, 3, true)
	var attic_width := _mh_front(attic, 0, "office_rows")
	_mz_yard_rows(attic_width, 7, [19.42], 0.89, 0.96)
	var yard := _mh_front(MZ_14, 2, "office_rows")
	_mz_yard_rows(yard, 8, [7.1, 11.3, 15.5], 1.13, 1.55)
	var wing := _mh_front(MZ_14_ANNEX, 2, "public_dark")
	_mz_yard_rows(wing, 6, [1.8], 1.4, 1.45)

	var width := _mh_front(MZ_14, 0, "office_rows")
	var axes := _mz_axes(width, [0.081, 0.223, 0.365, 0.502, 0.640, 0.778, 0.919])
	_kquad(0.06, width - 0.06, g - 0.4, g + 5.2, 0.036, MZ_14_BASE)
	kit_face(0.045)
	kit_bands(0.08, width - 0.08, g + 0.45, g + 4.92, 0.61, MZ_14_BASE)
	for joint: float in _mz_axes(width, [0.15, 0.293, 0.434, 0.571, 0.709, 0.85]):
		for course in 6:
			var u := joint + (0.16 if course % 2 == 0 else -0.16)
			var y := g + 0.57 + course * 0.61
			_kquad(u - 0.027, u + 0.027, y, y + 0.46, 0.092, MZ_14_BASE.darkened(0.26))
	kit_face(0.10)
	for i in axes.size():
		var u: float = axes[i]
		if i == 6:
			kit_gateway(u, g + 0.12, 3.48, 1.04, MZ_14_TRIM.darkened(0.20))
			_kquad(u - 0.83, u + 0.83, g + 0.14, g + 2.98, 0.199, Color("#63483b"))
			_kquad(u - 0.028, u + 0.028, g + 0.14, g + 2.98, 0.23, Color("#44382f"))
			_mz_archivolt(u, g + 3.48, 1.07, 0.27, 0.188, MZ_14_TRIM.darkened(0.23))
		else:
			kit_tenement_window(u, g + 0.91, 2.57, 0.97, MZ_IRON, MZ_14_TRIM.darkened(0.15), Head.ARCH,
				MZ_GLASS.darkened(0.19), Bars.CROSS)
			_mz_archivolt(u, g + 3.48, 1.01, 0.26, 0.164, MZ_14_TRIM.darkened(0.23))
	kit_face(0.0)
	var door: float = axes[-1]
	kit_ledge(0.07, door - 1.16, g + 0.18, 0.40, MZ_14_BASE.darkened(0.21), 0.2)
	kit_ledge(door + 1.16, width - 0.07, g + 0.18, 0.40, MZ_14_BASE.darkened(0.21), 0.2)
	kit_ledge(0.07, width - 0.07, g + 5.1, 0.42, MZ_14_TRIM.darkened(0.24), 0.53)
	kit_ledge(0.07, width - 0.07, g + eave - 0.54, 0.45, MZ_14_TRIM, 0.42)
	kit_shade(0.07, width - 0.07, g + eave - 0.57, 0.34, MZ_14_WALL)
	for u: float in axes:
		kit_tenement_window(u, g + 6.35, 2.68, 0.78, MZ_14_FRAME, MZ_14_TRIM, Head.HOOD, MZ_GLASS)
		for y: float in [10.88, 15.2]:
			_kquad(u - 0.8, u + 0.8, g + y - 0.64, g + y - 0.26, 0.047, Color("#836058"))
			kit_tenement_window(u, g + y, 2.33, 0.74, MZ_14_FRAME, MZ_14_TRIM, Head.LINTEL, MZ_GLASS)
	for u: float in _mz_axes(width, [0.018, 0.154, 0.295, 0.434, 0.571, 0.709, 0.847, 0.982]):
		_kbox(u - 0.15, u + 0.15, -0.04, 0.12, g + 5.58, g + eave - 0.61, MZ_14_TRIM.darkened(0.1))
	for u: float in [2.3, 11.6, 22.1]:
		kit_chimney(u, -10.65, g + wall_top - 0.55, 1.22, MZ_14_TRIM.darkened(0.1), 1.1, MZ_ZINC)
	_kbox(12.2, 16.9, -7.7, -4.3, g + wall_top - 0.55, g + wall_top + 0.94, MZ_ZINC.darkened(0.11))
	_kbox(18.70, 21.70, -7.28, -5.72, g + wall_top - 0.49, g + wall_top - 0.36, MZ_14_ROOF)
	kit_pitch_rooflight(Vector3(20.2, g + wall_top - 0.43, -6.5), Vector2(3.05, 1.6),
		Vector2.ZERO, MZ_ZINC, MZ_GLASS)
	for unit: Vector2 in [Vector2(4.3, -5.0), Vector2(8.7, -9.3), Vector2(17.35, -10.4), Vector2(24.2, -5.6)]:
		_kbox(unit.x - 1.06, unit.x + 1.06, unit.y - 0.86, unit.y + 0.86,
			g + wall_top - 0.52, g + wall_top + 0.28, MZ_14_ROOF.lightened(0.25))


func _build_mazowiecka_12(_site: Dictionary) -> void:
	_g = _ground_under(MZ_12)
	var g := _g
	var eave := 20.55
	var ridge := 23.05
	var crown: PackedVector2Array = [Vector2(-732.3, -400.3), Vector2(-738.9, -438.5),
		Vector2(-737.0, -438.7), Vector2(-730.6, -400.5)]
	_mz_hip(MZ_12, crown, eave, ridge, MZ_12_WALL, MZ_12_GREEN, 1.8)
	_mz_low_wing(MZ_12_ANNEX, 6.22, MZ_12_BASE, Color("#535858"))
	_mz_hall_roof([Vector2(-723.4, -441.0), Vector2(-716.8, -401.5)], 6.22, 5, false)
	var yard := _mh_front(MZ_12, 2, "office_rows")
	_mz_yard_rows(yard, 11, [6.8, 10.65, 14.5, 18.25], 1.22, 1.7)
	var annex := _mh_front(MZ_12_ANNEX, 2, "public_dark")
	_mz_yard_rows(annex, 9, [1.65], 1.42, 1.58)

	var width := _mh_front(MZ_12, 0, "office_rows")
	var axes := _mz_axes(width, [0.046, 0.125, 0.205, 0.288, 0.370, 0.452,
		0.534, 0.615, 0.699, 0.783, 0.867, 0.945])
	_kquad(0.05, width - 0.05, g - 0.4, g + 5.12, 0.035, MZ_12_BASE)
	kit_face(0.045)
	kit_bands(0.10, width - 0.10, g + 0.52, g + 4.97, 0.72, MZ_12_BASE)
	kit_face(0.10)
	for i in axes.size():
		var u: float = axes[i]
		kit_shop_pane(u, g + 0.30, g + 4.34, 1.16, MZ_IRON, MZ_GLASS, Color("#f0c68c"))
		if i in [4, 5, 10]:
			_mz_awning(u, g + 4.64, 1.38, 1.12, 0.82, Color("#e4daca"))
	kit_face(0.0)
	kit_ledge(0.08, width - 0.08, g + 5.02, 0.36, MZ_12_TRIM, 0.32)
	kit_ledge(0.08, width - 0.08, g + eave - 0.48, 0.43, MZ_12_TRIM, 0.39)
	kit_shade(0.08, width - 0.08, g + eave - 0.52, 0.4, MZ_12_WALL)
	kit_ledge(0.08, width - 0.08, g + 18.43, 0.15, MZ_12_TRIM, 0.18)
	for u: float in axes:
		kit_tenement_window(u, g + 6.45, 2.55, 0.82, MZ_12_FRAME, MZ_12_TRIM, Head.LINTEL, MZ_GLASS)
		for y: float in [10.65, 14.82]:
			kit_casement(u, g + y, 2.42, 0.75, MZ_12_FRAME, MZ_GLASS, Bars.TEE, true, MZ_12_TRIM)
		kit_casement(u, g + 18.76, 0.96, 1.08, MZ_12_FRAME, MZ_GLASS, Bars.THIRDS, false)
	for i in range(1, axes.size()):
		var u := (float(axes[i - 1]) + float(axes[i])) * 0.5
		_kbox(u - 0.18, u + 0.18, -0.035, 0.09, g + 5.5, g + 18.72, MZ_12_WALL.darkened(0.14))
	for u: float in [8.15, 18.35, 30.15, 37.0]:
		kit_chimney(u, -6.35, g + ridge - 0.36, 1.13, MZ_12_GREEN.darkened(0.18), 0.92, MZ_ZINC)
	_kbox(23.3, 27.4, -7.15, -5.45, g + ridge - 0.33, g + ridge + 0.68, MZ_12_GREEN.darkened(0.13))


func _build_mazowiecka_11a(_site: Dictionary) -> void:
	_g = _ground_under(MZ_11A_ARCADE)
	var g := _g
	_mh_flat(MZ_11A, -1.1, 22.4, MZ_11A_BRICK, MZ_11A_ROOF, MZ_11A_STONE)
	_collide(MZ_11A)
	_mz_low_wing(MZ_11A_WING, 11.15, MZ_11A_BRICK.darkened(0.1), MZ_11A_ROOF.lightened(0.1))

	var width := _mh_front(MZ_11A, 0, "public_dark")
	var axes := _mz_axes(width, [0.095, 0.273, 0.448, 0.620, 0.788, 0.929])
	for row: float in [1.04, 5.1, 9.12, 13.18, 17.2]:
		_kquad(0.06, width - 0.06, g + row - 0.26, g + row + 2.28, 0.034, MZ_11A_BRICK.darkened(0.12))
		kit_face(0.035)
		kit_casements(axes, [g + row], 2.04, 1.07, MZ_11A_FRAME, MZ_GLASS, Bars.CROSS, false)
		kit_face(0.0)
		kit_ledge(0.06, width - 0.06, g + row + 2.29, 0.11, MZ_11A_BRICK.lightened(0.16), 0.11)
	_kbox(width * 0.32, width * 0.71, -6.9, -2.5, g + 21.87, g + 23.76, Color("#7a8386"))
	_kbox(width * 0.31, width * 0.72, -7.0, -2.4, g + 23.76, g + 24.0, MZ_ZINC.lightened(0.13))
	for u: float in _mz_axes(width, [0.365, 0.465, 0.565, 0.665]):
		_wall(_w(u - 0.72, -6.96), _w(u + 0.72, -6.96), g + 22.37, g + 23.43, -_b, MZ_GLASS)
	_kbox(width * 0.17, width * 0.28, -5.3, -3.9, g + 21.87, g + 22.72, MZ_ZINC)
	var upper_yard := _mh_front(MZ_11A, 4, "public_dark")
	_mz_yard_rows(upper_yard, 7, [12.8, 16.10, 19.4], 1.77, 1.5)
	var back := _mh_front(MZ_11A_WING, 2, "public_dark")
	_mz_yard_rows(back, 5, [1.5, 5.1, 8.2], 1.28, 1.49)
	_mz_11a_arcade()


## The retained screen has three real openings. The old piers carry the cornice and collide
## individually, so the court between the screen and the brick gallery stays open.
func _mz_11a_arcade() -> void:
	var width := _mh_front(MZ_11A_ARCADE, 0, "public_dark")
	var g := _g
	var arches := _mz_axes(width, [0.27, 0.5, 0.73])
	var radius := 1.57
	var spring := g + 3.87
	var top := g + 6.66
	var depth := 1.38
	kit_arch_wall(arches, 0.0, width, spring, top, radius, depth, MZ_11A_STONE,
		MZ_11A_STONE.darkened(0.27), 8, true)
	_mode = M_STONE
	_cap(_lrect(Rect2(0.0, -depth, width, depth)), top, MZ_11A_STONE)
	_wall(_w(0.0, -depth), _w(0.0, 0.0), spring, top, -_a, MZ_11A_STONE)
	_wall(_w(width, -depth), _w(width, 0.0), spring, top, _a, MZ_11A_STONE)
	var left := 0.0
	var piers: Array[Vector2] = []
	for u: float in arches:
		piers.append(Vector2(left, u - radius))
		left = u + radius
	piers.append(Vector2(left, width))
	for pier: Vector2 in piers:
		_kbox(pier.x, pier.y, -depth, 0.0, g - 0.8, spring, MZ_11A_STONE)
		_collide_span(_lrect(Rect2(pier.x, -depth, pier.y - pier.x, depth)), g - 0.8, spring)
		var u := (pier.x + pier.y) * 0.5
		if pier.x == 0.0:
			u = pier.y - 0.38
		elif pier.y == width:
			u = pier.x + 0.38
		kit_pilaster(u, g + 0.30, g + 3.82, MZ_11A_TRIM, 0.52, 0.21)
		kit_ledge(pier.x + 0.07, pier.y - 0.07, g + 0.22, 0.57, MZ_11A_STONE.darkened(0.17), 0.28)
	for arch: float in arches:
		_mz_archivolt(arch, spring, radius, 0.23, 0.047, MZ_11A_TRIM)
	for patch: Vector3 in [Vector3(0.145, 2.44, 0.52), Vector3(0.387, 1.47, 0.48),
			Vector3(0.615, 3.32, 0.43), Vector3(0.843, 2.13, 0.38)]:
		var u := width * patch.x
		_kquad(u - patch.z * 0.45, u + patch.z * 0.55, g + patch.y, g + patch.y + 0.2, 0.075, MZ_11A_BRICK)
		_kquad(u - patch.z * 0.58, u + patch.z * 0.37, g + patch.y + 0.24, g + patch.y + 0.39, 0.075,
			MZ_11A_BRICK.darkened(0.13))
	kit_gateway(width * 0.073, g + 0.37, 1.58, 0.65, MZ_11A_TRIM, true)
	kit_gateway(width * 0.927, g + 0.37, 1.58, 0.65, MZ_11A_TRIM, true)
	for u: float in _mz_axes(width, [0.073, 0.927]):
		kit_round_window(_w(u, 0.05), _a, _b, g + 4.24, g + 4.43, 0.39, MZ_11A_TRIM, MZ_IRON)
	kit_ledge(-0.16, width + 0.16, top - 0.25, 0.22, MZ_11A_TRIM, 0.27)
	kit_ledge(-0.22, width + 0.22, top - 0.06, 0.22, MZ_11A_STONE.darkened(0.18), 0.41)


## Stone wedges around a round head, with narrow mortar joints between them.
func _mz_archivolt(u: float, spring: float, radius: float, band: float, depth: float, stone: Color) -> void:
	var centre := Vector2(u, spring)
	for i in 8:
		var a0 := (i + 0.028) * PI / 8.0
		var a1 := (i + 0.972) * PI / 8.0
		var spoke0 := Vector2(cos(a0), sin(a0))
		var spoke1 := Vector2(cos(a1), sin(a1))
		var p := centre + spoke0 * radius
		var q := centre + spoke1 * radius
		var r := centre + spoke1 * (radius + band)
		var s := centre + spoke0 * (radius + band)
		var colour := stone.darkened(0.055 * (i % 3))
		_ktri(p.x, p.y, q.x, q.y, r.x, r.y, depth, colour)
		_ktri(p.x, p.y, r.x, r.y, s.x, s.y, depth, colour)


func _build_mazowiecka_11(_site: Dictionary) -> void:
	_g = _ground_under(MZ_11)
	var g := _g
	var eave := 21.7
	var top := 25.15
	var crown: PackedVector2Array = [Vector2(-761.1, -398.4), Vector2(-756.7, -367.1),
		Vector2(-758.9, -366.7), Vector2(-763.5, -397.9)]
	_mz_hip(MZ_11, crown, eave, top, MZ_11_WALL, MZ_11_ROOF, 1.65, MZ_11_REAR)
	_mz_low_wing(MZ_11_STAIRS_N, 21.25, MZ_11_REAR, MZ_11_ROOF)
	_mz_low_wing(MZ_11_STAIRS_S, 20.9, MZ_11_REAR, MZ_11_ROOF)
	for stairs: PackedVector2Array in [MZ_11_STAIRS_N, MZ_11_STAIRS_S]:
		var run := _mh_front(stairs, 2, "flats_warm")
		_mz_yard_rows(run, 2, [4.6, 7.85, 11.1, 14.35, 17.6], 0.84, 1.32)
	var yard := _mh_front(MZ_11, 2, "flats_warm")
	kit_flat(5.8)
	_mz_yard_rows(yard, 8, [1.35, 5.55, 9.0, 12.45, 15.9, 19.35], 1.05, 1.5)
	var width := _mh_front(MZ_11, 0, "flats_warm")
	kit_flat(5.8)
	var axes := _mz_axes(width, [0.055, 0.149, 0.247, 0.345, 0.443, 0.542, 0.637, 0.735, 0.832, 0.938])
	_kquad(0.06, width - 0.06, g - 0.35, g + 8.24, 0.035, MZ_11_TRIM)
	kit_face(0.055)
	for u: float in axes:
		kit_shop_pane(u, g + 0.27, g + 4.21, 1.35, MZ_IRON, MZ_GLASS, Color("#f7cd88"))
		kit_casement(u, g + 5.07, 2.12, 1.34, MZ_11_FRAME, MZ_GLASS, Bars.THIRDS, false)
	kit_face(0.0)
	for i in range(1, axes.size()):
		var u := (float(axes[i - 1]) + float(axes[i])) * 0.5
		_kbox(u - 0.18, u + 0.18, 0.01, 0.18, g - 0.42, g + 4.32, Color("#c4a56e"))
	for y: float in [4.31, 4.74, 7.44, 7.9]:
		kit_ledge(0.06, width - 0.06, g + y, 0.13, MZ_11_TRIM.lightened(0.16), 0.22)
	kit_shade(0.06, width - 0.06, g + 4.26, 0.29, MZ_11_TRIM, 0.08)
	for i in axes.size():
		var u: float = axes[i]
		for row: float in [8.92, 12.14, 15.38, 18.61]:
			var half := 0.75 if i in [0, 4, 5, 9] else 0.93
			kit_casement(u, g + row, 1.73, half, MZ_11_FRAME, MZ_GLASS, Bars.MULLION, true)
	kit_ledge(0.08, width - 0.08, g + eave - 0.52, 0.42, MZ_11_TRIM, 0.43)
	kit_shade(0.08, width - 0.08, g + eave - 0.57, 0.37, MZ_11_WALL)
	for u: float in [7.4, 18.0, 29.2]:
		kit_chimney(u, -6.15, g + top - 0.28, 1.25, MZ_11_WALL.lightened(0.13), 1.28, MZ_ZINC)
	_kbox(17.2, 21.6, -7.7, -5.6, g + top - 0.36, g + top + 0.65, MZ_11_ROOF.lightened(0.2))


func _build_mazowiecka_9(_site: Dictionary) -> void:
	_g = _ground_under(MZ_9)
	var g := _g
	var eave := 22.62
	var top := 24.75
	var crown: PackedVector2Array = [Vector2(-755.0, -360.8), Vector2(-752.0, -331.2),
		Vector2(-755.6, -330.5), Vector2(-759.4, -360.0)]
	_mz_hip(MZ_9, crown, eave, top, MZ_9_WALL, MZ_9_ROOF, 1.25)
	_mz_low_wing(MZ_9_STEP, 19.6, MZ_9_WALL.darkened(0.07), MZ_9_ROOF)
	var yard := _mh_front(MZ_9, 2, "flats_warm")
	kit_flat(5.5)
	_mz_yard_rows(yard, 8, [1.4, 5.45, 8.98, 12.49, 16.0, 19.55], 1.2, 1.57)
	_mz_yard_rows(yard, 1, [3.42, 6.93, 10.45, 13.95, 17.47, 20.9], 0.93, 0.96)
	var width := _mh_front(MZ_9, 0, "flats_warm")
	kit_flat(5.5)
	var axes := _mz_axes(width, [0.057, 0.163, 0.269, 0.379, 0.489, 0.600, 0.710, 0.823, 0.932])
	_kquad(0.05, width - 0.05, g - 0.38, g + 4.52, 0.039, MZ_9_BASE)
	kit_face(0.047)
	kit_bands(0.09, width - 0.09, g + 0.28, g + 4.3, 0.84, MZ_9_BASE)
	kit_face(0.075)
	for i in axes.size():
		var u: float = axes[i]
		if i == 6:
			kit_gateway(u, g + 0.12, 3.46, 1.30, MZ_9_BASE.darkened(0.15), false)
		else:
			kit_shop_pane(u, g + 0.34, g + 3.84, 1.10, MZ_9_FRAME.darkened(0.36), MZ_GLASS, Color("#f3ce9f"))
	kit_face(0.0)
	kit_ledge(0.07, width - 0.07, g + 4.43, 0.34, MZ_9_TRIM.darkened(0.12), 0.25)
	kit_ledge(0.07, width - 0.07, g + 9.14, 0.16, MZ_9_TRIM, 0.22)
	kit_ledge(0.07, width - 0.07, g + eave - 0.47, 0.38, MZ_9_TRIM, 0.4)
	kit_shade(0.07, width - 0.07, g + eave - 0.5, 0.38, MZ_9_WALL)
	for u: float in axes:
		kit_tenement_window(u, g + 5.51, 2.56, 0.74, MZ_9_FRAME, MZ_9_TRIM, Head.GABLE, MZ_GLASS)
		kit_tenement_window(u, g + 9.47, 2.20, 0.69, MZ_9_FRAME, MZ_9_TRIM, Head.LINTEL, MZ_GLASS)
		for y: float in [12.95, 16.30, 19.40]:
			kit_casement(u, g + y, 1.62 if y > 19.0 else 1.95, 0.66, MZ_9_FRAME, MZ_GLASS, Bars.MULLION)
	for u: float in [5.3, 13.4, 21.3, 28.85]:
		kit_chimney(u, -7.4, g + top - 0.38, 1.17, MZ_9_TRIM.darkened(0.11), 0.97, MZ_ZINC)


func _build_mazowiecka_7(_site: Dictionary) -> void:
	_g = _ground_under(MZ_7)
	var g := _g
	var eave := 21.04
	var top := 24.0
	var crown: PackedVector2Array = [Vector2(-752.3, -327.85), Vector2(-750.7, -307.6),
		Vector2(-752.46, -307.1), Vector2(-754.14, -327.28)]
	_mz_hip(MZ_7, crown, eave, top, MZ_7_WALL, MZ_7_ROOF, 1.24, MZ_7_REAR)
	_mz_low_wing(MZ_7_STEP, 19.9, MZ_7_REAR.darkened(0.07), MZ_7_ROOF.darkened(0.1))
	var yard := _mh_front(MZ_7, 2, "flats_warm")
	kit_flat(6.0)
	_mz_yard_rows(yard, 6, [1.28, 5.40, 9.2, 13.0, 16.65], 1.28, 1.66)
	for u: float in _mz_axes(yard, [0.20, 0.46, 0.72]):
		kit_peak_dormer(_w(u, -1.15), _b, g + eave + 0.37, 3.3, 1.87, 0.45, MZ_7_ROOF.lightened(0.17))
	var width := _mh_front(MZ_7, 0, "flats_warm")
	kit_flat(6.0)
	var axes := _mz_axes(width, [0.086, 0.253, 0.418, 0.580, 0.750, 0.914])
	var base := MZ_7_WALL.darkened(0.28)
	_kquad(0.06, width - 0.06, g - 0.40, g + 4.41, 0.039, base)
	kit_face(0.067)
	for i in axes.size():
		var u: float = axes[i]
		if i == 1:
			kit_gateway(u, g + 0.12, 2.5, 1.20, MZ_7_TRIM, true)
		else:
			kit_shop_pane(u, g + 0.30, g + 3.72, 1.23, MZ_7_FRAME.darkened(0.2), MZ_GLASS, Color("#f4cb8d"))
	kit_face(0.0)
	for y: float in [4.28, 8.53, 12.30]:
		kit_ledge(0.06, width - 0.06, g + y, 0.16, MZ_7_TRIM.darkened(0.11), 0.19)
	_kbox(width * 0.345, width * 0.815, -0.06, 0.73, g + 4.04, g + 4.21, MZ_IRON)
	kit_shade(width * 0.345, width * 0.815, g + 4.0, 0.31, base, 0.224)
	kit_ledge(0.06, width - 0.06, g + 20.51, 0.44, MZ_7_TRIM, 0.42)
	kit_shade(0.06, width - 0.06, g + 20.46, 0.4, MZ_7_WALL)
	for i in axes.size():
		var u: float = axes[i]
		for y: float in [5.25, 9.3, 13.15, 16.92]:
			var guarded := i in [0, 1, 4] and y > 9.0
			kit_tenement_window(u, g + y, 2.46 if guarded else 2.06, 0.72, MZ_7_FRAME, MZ_7_TRIM,
				Head.LINTEL if y < 9.0 else Head.NONE, MZ_GLASS, Bars.TEE)
			if guarded:
				kit_balcony_run(u - 0.99, u + 0.99, g + y - 0.1, Rail.IRON, MZ_IRON,
					MZ_7_TRIM.darkened(0.18), 0.39, MZ_7_WALL)
	for u: float in [4.2, 11.3, 18.6]:
		kit_chimney(u, -6.65, g + top - 0.48, 1.42, MZ_7_TRIM, 1.22, MZ_ZINC.darkened(0.17))


func _build_mazowiecka_6_8(_site: Dictionary) -> void:
	_g = _ground_under(MZ_68)
	var g := _g
	var eave := 21.65
	var ridge := 23.4
	var clearance := 3.62
	_mz_passage(MZ_68, MZ_68_OPEN, clearance, eave, MZ_68_WALL)
	var crown: PackedVector2Array = [Vector2(-729.0, -364.3), Vector2(-724.7, -327.1),
		Vector2(-720.3, -328.5), Vector2(-725.5, -365.1)]
	_mz_crown_roof(MZ_68, crown, [eave, eave, eave, eave], ridge, MZ_68_ROOF, 1.72)
	_mz_low_wing(MZ_68_LINK, 18.85, MZ_68_WALL.darkened(0.11), MZ_68_ROOF.darkened(0.08))

	# The cross wing's flat deck and a small setback above the grid facing Dowcip.
	_mh_flat(MZ_68_WING, -1.1, 21.68, MZ_68_WALL.darkened(0.08), MZ_68_ROOF, MZ_68_TRIM)
	_collide(MZ_68_WING)
	var dowcip := _mh_front(MZ_68_WING, 0, "office_rows")
	var transoms := _mz_axes(dowcip, [0.078, 0.198, 0.320, 0.440, 0.561, 0.683, 0.807, 0.926])
	kit_casements(transoms, [g + 1.34, g + 5.08, g + 8.72, g + 12.32, g + 15.92],
		2.67, 0.98, MZ_68_FRAME, MZ_GLASS, Bars.MULLION, false, MZ_68_TRIM)
	kit_ledge(0.07, dowcip - 0.07, g + 19.43, 0.54, MZ_68_AWNING, 0.42)
	_kbox(16.8, 24.1, -8.2, -4.8, g + 21.11, g + 23.98, Color("#826e66"))
	for u: float in [17.6, 19.0, 20.45, 21.9, 23.35]:
		_kquad(u - 0.45, u + 0.45, g + 21.84, g + 23.63, -4.74, MZ_GLASS)
	var end := _mh_front(MZ_68_WING, 1, "office_rows")
	_mz_yard_rows(end, 3, [1.5, 5.1, 8.7, 12.3, 15.9], 1.17, 1.8)
	var court := _mh_front(MZ_68_WING, 2, "office_rows")
	_mz_yard_rows(court, 8, [1.5, 5.1, 8.7, 12.3, 15.9], 1.19, 1.72)
	var rear := _mh_front(MZ_68, 2, "office_rows")
	_mz_yard_rows(rear, 12, [5.33, 9.61, 13.82, 18.05], 1.10, 1.65)

	var width := _mh_front(MZ_68, 0, "office_rows")
	var first := width * MZ_68_OPEN.x
	var last := width * MZ_68_OPEN.y
	var axes := _mz_axes(width, [0.045, 0.135, 0.225, 0.311, 0.400, 0.490,
		0.582, 0.672, 0.761, 0.850, 0.940])
	_kquad(0.06, first, g - 0.36, g + 5.0, 0.036, MZ_68_BASE)
	_kquad(last, width - 0.06, g - 0.36, g + 5.0, 0.036, MZ_68_BASE)
	_kquad(first, last, g + clearance, g + 5.0, 0.036, MZ_68_BASE)
	kit_face(0.037)
	for i in axes.size():
		var u: float = axes[i]
		if i not in [2, 3]:
			kit_shop_pane(u, g + 0.33, g + 4.28, 1.34, MZ_IRON, MZ_GLASS, Color("#ffd39a"))
	_mz_awning(width * 0.582, g + 4.42, width * 0.21, 1.19, 0.60, MZ_68_AWNING)
	_mz_awning(width * 0.897, g + 4.42, width * 0.095, 1.19, 0.60, MZ_68_AWNING)
	kit_face(0.0)
	kit_ledge(0.07, width - 0.07, g + 4.93, 0.35, MZ_68_TRIM, 0.27)
	kit_ledge(0.07, width - 0.07, g + eave - 0.62, 0.52, MZ_68_TRIM, 0.43)
	kit_shade(0.07, width - 0.07, g + eave - 0.66, 0.41, MZ_68_WALL)
	for u: float in axes:
		kit_tenement_window(u, g + 6.08, 2.70, 0.88, MZ_68_FRAME, MZ_68_TRIM, Head.LINTEL, MZ_GLASS)
		kit_tenement_window(u, g + 10.29, 2.47, 0.8, MZ_68_FRAME, MZ_68_TRIM, Head.NONE, MZ_GLASS)
		kit_casement(u, g + 14.34, 2.23, 0.77, MZ_68_FRAME, MZ_GLASS, Bars.TEE, true, MZ_68_TRIM)
		kit_casement(u, g + 18.0, 1.66, 0.71, MZ_68_FRAME, MZ_GLASS, Bars.MULLION, false)
	for u: float in [6.2, 15.5, 25.3, 34.0]:
		kit_chimney(u, -7.3, g + ridge - 0.32, 1.03, MZ_68_TRIM.darkened(0.08), 1.04, MZ_ZINC)
	_kbox(11.4, 28.2, -10.0, -9.13, g + ridge - 0.65, g + ridge + 0.34, MZ_ZINC)


## The bridge range has two open ends and supporting side walls beneath the upper floors.
## Plan order is street north, street south, yard south, yard north.
func _mz_passage(ring: PackedVector2Array, span: Vector2, clearance: float, top: float, wall: Color) -> void:
	var west_n := ring[0].lerp(ring[1], span.x)
	var west_s := ring[0].lerp(ring[1], span.y)
	var east_n := ring[3].lerp(ring[2], span.x)
	var east_s := ring[3].lerp(ring[2], span.y)
	var north := PackedVector2Array([ring[0], west_n, east_n, ring[3]])
	var south := PackedVector2Array([west_s, ring[1], ring[2], east_s])
	for side: PackedVector2Array in [north, south]:
		_prism(side, _g - 1.1, _g + top, wall, Color.TRANSPARENT, M_STONE)
		_collide(side)
	var bridge := PackedVector2Array([west_n, west_s, east_s, east_n])
	for edge: int in [0, 2]:
		_wall(bridge[edge], bridge[edge + 1], _g + clearance, _g + top,
			_out(bridge, bridge[edge], bridge[edge + 1]), wall)
	_mode = M_STONE
	_soffit(bridge, _g + clearance, wall.darkened(0.38))


## The green cloth falls out from the lintel, with a hanging hem.
func _mz_awning(u: float, y: float, half: float, depth: float, drop: float, fabric: Color) -> void:
	_mode = M_STONE
	var upper_left := _w(u - half, 0.10)
	var upper_right := _w(u + half, 0.10)
	var lower_left := _w(u - half, depth)
	var lower_right := _w(u + half, depth)
	var normal := Vector3(_b.x * drop, depth - 0.10, _b.y * drop).normalized()
	_quad(Vector3(upper_left.x, y, upper_left.y), Vector3(upper_right.x, y, upper_right.y),
		Vector3(lower_right.x, y - drop, lower_right.y), Vector3(lower_left.x, y - drop, lower_left.y), normal, fabric)
	_kquad(u - half, u + half, y - drop - 0.17, y - drop, depth, fabric.darkened(0.20))


func _build_mazowiecka_2_4(_site: Dictionary) -> void:
	_g = _ground_under(MZ_24)
	var g := _g
	var eave := 21.7
	var ridge := 23.42
	var crown: PackedVector2Array = [Vector2(-725.05, -322.3), Vector2(-722.1, -287.3),
		Vector2(-717.15, -287.8), Vector2(-719.85, -320.1), Vector2(-719.18, -320.28), Vector2(-719.69, -324.98)]
	for edge in MZ_24.size():
		var j := (edge + 1) % MZ_24.size()
		_wall(MZ_24[edge], MZ_24[j], g + (5.2 if edge == 0 else -1.1), g + eave,
			_out(MZ_24, MZ_24[edge], MZ_24[j]), MZ_24_WALL)
	_collide(MZ_24)
	_mz_crown_roof(MZ_24, crown, [eave, eave, eave, eave, eave, eave], ridge, MZ_24_ROOF, 1.85)
	var yard := _mh_front(MZ_24, 2, "office_rows")
	_mz_yard_rows(yard, 10, [1.52, 6.28, 10.5, 14.72, 18.65], 1.15, 1.65)

	var width := _mh_front(MZ_24, 0, "office_rows")
	var axes := _mz_axes(width, [0.062, 0.160, 0.256, 0.353, 0.45, 0.55, 0.648, 0.748, 0.844, 0.941])
	var spring := g + 3.26
	var depth := 1.25
	var radius := 1.38
	kit_arch_wall(axes, 0.0, width, spring, g + 5.2, radius, depth, MZ_24_STONE, MZ_24_STONE.darkened(0.28), 7)
	_wall(_w(0.0, -depth - 0.09), _w(width, -depth - 0.09), g - 1.1, g + 5.2, _b, MZ_24_STONE.darkened(0.34))
	var left := 0.0
	for u: float in axes:
		_kbox(left, u - radius, -depth, 0.0, g - 1.1, spring, MZ_24_STONE)
		kit_face(-depth)
		kit_tenement_window(u, g + 0.18, 3.02, 1.20, MZ_24_FRAME, MZ_24_FRAME,
			Head.ARCH, MZ_GLASS.darkened(0.30), Bars.CROSS)
		kit_night_pane(u, g + 0.24, g + 3.15, 1.12, 0.19, Color("#d9a775"))
		kit_face(0.0)
		_mz_archivolt(u, spring, radius, 0.19, 0.059, MZ_24_TRIM.darkened(0.12))
		left = u + radius
	_kbox(left, width, -depth, 0.0, g - 1.1, spring, MZ_24_STONE)
	kit_ledge(0.07, width - 0.07, g + 5.11, 0.38, MZ_24_TRIM, 0.44)
	kit_ledge(0.07, width - 0.07, g + 5.58, 0.13, MZ_24_STONE, 0.29)
	kit_ledge(0.07, width - 0.07, g + 17.8, 0.14, MZ_24_TRIM, 0.19)
	kit_ledge(0.07, width - 0.07, g + eave - 0.5, 0.4, MZ_24_TRIM, 0.38)
	kit_shade(0.07, width - 0.07, g + eave - 0.54, 0.37, MZ_24_WALL)
	for i in axes.size():
		var u: float = axes[i]
		kit_tenement_window(u, g + 6.08, 2.71, 0.87, MZ_24_FRAME, MZ_24_TRIM, Head.NONE, MZ_GLASS)
		kit_balcony_run(u - 1.01, u + 1.01, g + 6.04, Rail.IRON, MZ_IRON, MZ_24_STONE, 0.26)
		for y: float in [10.27, 14.33, 18.23]:
			kit_casement(u, g + y, 2.13 if y < 18.0 else 1.72, 0.75, MZ_24_FRAME, MZ_GLASS,
				Bars.MULLION, false, MZ_24_TRIM)
	for u: float in [6.3, 18.25, 28.45, 33.2]:
		kit_chimney(u, -6.75, g + ridge - 0.28, 1.13, MZ_24_STONE, 1.35, MZ_ZINC)
	_kbox(19.7, 22.6, -8.8, -6.6, g + ridge - 0.32, g + ridge + 0.65, MZ_ZINC.darkened(0.11))
