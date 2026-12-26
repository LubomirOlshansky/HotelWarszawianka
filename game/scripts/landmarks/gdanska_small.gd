extends "res://scripts/landmarks/shared.gd"
## The low houses between Arkadka and Dworzec Gdański: the green car wash on Słomińskiego, the
## brick huts by the viaduct, the two sheds by the station's car park and the pavilions round the
## Inflancka pools. The map gives the pavilions 14 m; they are one storey. Specs: docs/landmarks/specs/
## gdanska_small.md.

const CW_AT := Vector2(-2151.0, -2650.0)
const CW_GREEN := Color("#2fa37c")
const CW_EDGE := Color("#22c08c")
const CW_ROOF := Color("#5f666b")
const CW_YELLOW := Color("#e9c33a")
const CW_H := 5.4
## The street front, the depth of its bar, and the drive-through ends (from the map's outline).
const CW_WEST := Vector2(-2167.6, -2630.8)
const CW_EAST := Vector2(-2134.4, -2643.7)
const CW_BAR := 6.0

const GH_AT: Array[Vector2] = [Vector2(-1979.0, -2728.5), Vector2(-1967.0, -2729.0)]
const GH_BRICK := Color("#a8907a")
const GH_FASCIA := Color("#6d3a33")
const GH_TRIM := Color("#cfc6b4")
const GH_ROOF := Color("#4b4a49")

const GS_HUT_AT := Vector2(-2090.0, -2687.0)
const GS_WALL := Color("#cdc9bd")
const GS_RED := Color("#97323f")
## The red-roofed shed is not on the map: corners read from the view from above.
const GS_SHED: PackedVector2Array = [Vector2(-2119.9, -2721.0), Vector2(-2106.6, -2728.8),
	Vector2(-2103.7, -2723.9), Vector2(-2117.0, -2716.1)]

const IS_PAVILION_AT := Vector2(-2322.0, -2421.0)
const IS_CANOPY_AT := Vector2(-2352.0, -2407.0)
const IS_CHANGING_AT := Vector2(-2361.6, -2356.6)
const IS_WALL := Color("#dcd8cc")
const IS_ROOF := Color("#8d908d")
const IS_BLUE := Color("#3f86a8")


func _find_gdanska_small() -> void:
	_gs_site("carwash_slominskiego", [_outline_at(CW_AT)])
	_gs_site("gdanska_huts", [_outline_at(GH_AT[0]), _outline_at(GH_AT[1])])
	var hut := _outline_at(GS_HUT_AT)
	if hut.size() >= 3:
		_gs_site("gdanska_sheds", [hut])
		(sites[-1]["zone"] as Array).append(GS_SHED)
		sites[-1]["box"] = _box_of(sites[-1]["zone"])
		var grown := _ring_out(kit_ccw(GS_SHED), 1.5)
		tree_free.append([grown, 0.0, _box_of([grown])])
	_gs_site("inflancka_small", [_outline_at(IS_PAVILION_AT), _outline_at(IS_CANOPY_AT), _outline_at(IS_CHANGING_AT)])


## A site only when every outline is on the map; `rings` keeps them for the builder.
func _gs_site(key: String, rings: Array) -> void:
	var zone: Array = []
	for ring: PackedVector2Array in rings:
		if ring.size() < 3:
			return
		zone.append(ring)
		if not Geometry2D.is_point_in_polygon(_centre(ring), ring):
			zone.append(_square(_centre(ring), 0.6))
	_add_site(key, zone)
	sites[-1]["rings"] = rings


## The outward normal of the wall a-b of a house round `middle`, whichever way it is drawn.
static func _gs_out(a: Vector2, b: Vector2, middle: Vector2) -> Vector2:
	var n := (b - a).normalized().orthogonal()
	return n if n.dot(a - middle) > 0.0 else -n


## A flat-roofed body: walls, a coping of `edge` and the deck a hand below it.
func _gs_body(ring: PackedVector2Array, h: float, wall: Color, edge: Color, deck: Color, lip := 0.35) -> void:
	var inner := _ring_out(ring, -lip)
	_prism(ring, _g - 0.5, _g + h, wall, Color.TRANSPARENT, M_STONE)
	_strip(inner, ring, _g + h, edge)
	for i in inner.size():
		var j := (i + 1) % inner.size()
		_wall(inner[i], inner[j], _g + h - 0.3, _g + h, -_out(inner, inner[i], inner[j]), edge.darkened(0.25))
	_cap(inner, _g + h - 0.3, deck)


# --- the car wash -------------------------------------------------------------------------

func _build_carwash_slominskiego(site: Dictionary) -> void:
	kit_night("retail_podium")
	var ring := kit_ccw(site["rings"][0])
	_g = _ground_under(ring)
	var g := _g
	_mode = M_STONE
	# The mapped north side holds a round office: its arc of 24 points becomes eight.
	var plan := PackedVector2Array([ring[0]])
	for p in ring:
		if p.distance_to(plan[-1]) > 1.3 and p.distance_to(plan[0]) > 1.3:
			plan.append(p)
	_gs_body(plan, CW_H, CW_GREEN, CW_EDGE, CW_ROOF, 0.4)
	_collide(ring)

	var south := _gs_out(CW_WEST, CW_EAST, CW_AT)
	var wide := kit_front_out(CW_WEST, CW_EAST, south)
	var deck := g + CW_H - 0.3
	# The seam between the wash bar on the street and the halls behind it.
	_kbox(0.9, wide - 1.0, -CW_BAR - 0.12, -CW_BAR + 0.12, deck, deck + 0.34, CW_EDGE)
	# The street front: a pale foot, three pairs of dark slots and the name between them.
	kit_wall(0.0, wide, g - 0.3, g + 0.6, PAL_WARM_GRANITE)
	for part: float in [0.22, 0.5, 0.78]:
		for side: float in [-0.75, 0.75]:
			kit_window(wide * part + side, g + 0.9, 3.0, Win.PLAIN, CW_EDGE, PAL_GLASS_NAVY, 0.62)
	kit_face(0.06)
	kit_letters("MOKRA", wide * 0.36, g + 2.0, 1.55, CW_YELLOW, M_STONE, true)
	kit_letters("FURA", wide * 0.64, g + 2.0, 1.55, CW_YELLOW, M_STONE, true)
	kit_face(0.0)
	# Its low hedge, open where the two paths come in.
	for run: Array in [[1.5, 12.0], [14.0, 22.0], [24.0, 34.0]]:
		_lbox((run[0] + run[1]) * 0.5, 1.5, (run[1] - run[0]) * 0.5, 0.5, g - 0.3, g + 0.9, Color("#58723f"))
		_collide_low(_lrect(Rect2(run[0], 1.0, run[1] - run[0], 1.0)), 0.9)
	_gs_wash_mouth(CW_WEST, CW_WEST - south * CW_BAR, g)
	_gs_wash_mouth(CW_EAST, CW_EAST - south * CW_BAR, g)
	# Rear hall doors on the yard side: three bays with coloured brushes behind them.
	var yard_a := Vector2(-2173.2, -2645.1)
	var yard_b := Vector2(-2153.6, -2652.7)
	var yard := kit_front_out(yard_a, yard_b, _gs_out(yard_a, yard_b, CW_AT))
	for k in 3:
		var u := yard * (k + 0.5) / 3.0
		kit_display_window(u, g + 0.1, g + 3.5, 2.5, CW_EDGE, PAL_GLASS_STEEL, false, true)
	# The roof lights: three pale vaults across the bar, small domes on the halls.
	kit_front_out(CW_WEST, CW_EAST, south)
	var along := (CW_EAST - CW_WEST).normalized()
	for part: float in [0.24, 0.5, 0.72]:
		var mouth := CW_WEST + along * wide * part - south * 0.6
		kit_front_out(mouth, mouth - south * (CW_BAR - 1.0), along)
		kit_glazed_barrel(Rect2(0.0, -1.0, CW_BAR - 1.0, 2.0), deck, 0.75, PAL_GLASS_PALE.lightened(0.25), PAL_WHITE_STONE)
	kit_front_out(CW_WEST, CW_EAST, south)
	for at: Vector2 in [Vector2(5.0, -9.5), Vector2(9.0, -8.4), Vector2(12.4, -10.6), Vector2(21.0, -9.4), Vector2(24.0, -11.4),
			Vector2(27.0, -9.0), Vector2(23.4, -14.0), Vector2(29.0, -13.0)]:
		_lbox(at.x, at.y, 0.6, 0.6, deck, deck + 0.35, PAL_WHITE_STONE)


## A drive-through mouth on a short end of the wash bar, with brush stripes in its shade.
func _gs_wash_mouth(a: Vector2, b: Vector2, g: float) -> void:
	var wide := kit_front_out(a, b, _gs_out(a, b, CW_AT))
	var mid := wide * 0.5
	kit_display_window(mid, g + 0.05, g + 3.9, 1.9, CW_EDGE, PAL_GLASS_NAVY, false, true)
	kit_face(0.14)
	_kbox(mid - 1.8, mid - 1.35, 0.12, 0.2, g + 0.1, g + 3.3, CW_YELLOW)
	_kbox(mid + 1.35, mid + 1.8, 0.12, 0.2, g + 0.1, g + 3.3, PAL_SIGNAL_RED)
	kit_face(0.0)


# --- the brick huts by the viaduct --------------------------------------------------------

func _build_gdanska_huts(site: Dictionary) -> void:
	kit_night("service")
	_mode = M_STONE
	for k in 2:
		var ring := kit_ccw(site["rings"][k])
		_g = _ground_under(ring)
		_prism(ring, _g - 0.5, _g + 3.5, GH_BRICK, Color.TRANSPARENT, M_STONE)
		var eave := _ring_out(ring, 0.35)
		_strip(ring, eave, _g + 3.5, GH_FASCIA, true)
		_prism(eave, _g + 3.5, _g + 3.85, GH_FASCIA, GH_ROOF, M_STONE)
		_collide(ring)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var n := _out(ring, a, b)
			var wide := kit_front_out(a, b, n)
			if wide < 5.0:
				continue
			kit_wall(0.0, wide, _g - 0.3, _g + 0.5, PAL_GREY_GRANITE)
			if k == 1 and n.x > 0.7:   # towards the viaduct: a window, a sprayed wall and the bins
				kit_window(wide * 0.86, _g + 1.5, 1.4, Win.SILL, GH_TRIM, PAL_GLASS_DARK, 0.7)
				_kbox(wide * 0.08, wide * 0.7, 0.0, 0.05, _g + 0.6, _g + 2.6, Color("#c9c4b8"))
				kit_face(0.05)
				kit_letters("DZIK", wide * 0.39, _g + 0.8, 1.5, Color("#35518f"), M_STONE, true)
				kit_face(0.0)
				var bins: Array[Color] = [Color("#d8b52f"), Color("#2f6bb0"), Color("#4c7a4a")]
				for j in bins.size():
					_kbox(1.2 + j * 1.5, 2.4 + j * 1.5, 0.6, 1.5, _g - 0.2, _g + 1.25, bins[j])
				_collide_low(_lrect(Rect2(1.2, 0.6, 4.2, 0.9)), 1.25)
			elif absf(n.x) > 0.7:   # the long sides: a steel door between two barred windows
				kit_door(wide * 0.5, _g + 0.1, 2.2, 0.65, GH_TRIM, PAL_DARK_STEEL)
				for u: float in [0.2, 0.8]:
					kit_window(wide * u, _g + 1.3, 1.1, Win.SILL, GH_TRIM, PAL_GLASS_DARK, 0.65)
			elif k == 0 and n.y > 0.7:   # the west hut's south face: a dark steel shutter
				_kbox(wide * 0.5 - 1.7, wide * 0.5 + 1.7, 0.0, 0.06, _g + 0.2, _g + 2.7, PAL_DARK_STEEL)
			elif n.y > 0.7:   # the east hut's: a pale painted field
				_kbox(wide * 0.5 - 2.3, wide * 0.5 + 2.3, 0.0, 0.05, _g + 1.9, _g + 3.0, GH_TRIM)
			else:
				kit_window(wide * 0.5, _g + 1.3, 1.1, Win.SILL, GH_TRIM, PAL_GLASS_DARK, 0.65)
		var c := _centre(ring)
		_lbox_at(c + Vector2(0.8, 2.2), 0.35, _g + 3.8, _g + 4.7, GH_BRICK.darkened(0.2))
		_lbox_at(c + Vector2(-1.1, -1.8), 0.45, _g + 3.8, _g + 4.2, PAL_ALUMINIUM)


# --- the sheds by the car park ------------------------------------------------------------

func _build_gdanska_sheds(site: Dictionary) -> void:
	kit_night("service")
	_mode = M_STONE
	var hut := kit_ccw(site["rings"][0])
	_g = _ground_under(hut)
	_gs_body(hut, 3.4, GS_WALL, PAL_GREY_STONE, Color("#77787a"))
	_collide(hut)
	for i in hut.size():
		var a := hut[i]
		var b := hut[(i + 1) % hut.size()]
		var wide := kit_front_out(a, b, _out(hut, a, b))
		if wide > 8.0:
			for u: float in [0.25, 0.5, 0.75]:
				kit_window(wide * u, _g + 1.4, 1.0, Win.SILL, PAL_GREY_STONE, PAL_GLASS_DARK, 0.7)
		else:
			kit_door(wide * 0.5, _g + 0.1, 2.2, 0.6, PAL_GREY_STONE, PAL_DARK_DOOR)
	var shed := kit_ccw(GS_SHED)
	_g = _ground_under(shed)
	_prism(shed, _g - 0.5, _g + 2.7, GS_WALL.lightened(0.15), Color.TRANSPARENT, M_STONE)
	_collide(shed)
	var a := GS_SHED[0]
	var b := GS_SHED[1]
	var deep := GS_SHED[1].distance_to(GS_SHED[2])
	var wide := kit_front_out(a, b, _gs_out(a, b, _centre(shed)))
	_gable(-0.4, wide + 0.4, -deep * 0.5, deep * 0.5 + 0.45, _g + 2.62, 1.5, GS_WALL.lightened(0.15), GS_RED)
	kit_front_out(GS_SHED[2], GS_SHED[3], _gs_out(GS_SHED[2], GS_SHED[3], _centre(shed)))
	_kbox(wide * 0.3 - 1.5, wide * 0.3 + 1.5, 0.0, 0.07, _g + 0.1, _g + 2.3, GS_RED.darkened(0.25))
	for u: float in [0.62, 0.84]:
		kit_window(wide * u, _g + 1.2, 0.9, Win.SILL, PAL_GREY_STONE, PAL_GLASS_DARK, 0.7)


# --- the pavilions round the Inflancka pools ----------------------------------------------

func _build_inflancka_small(site: Dictionary) -> void:
	kit_night("public_dark")
	_mode = M_STONE
	var pavilion := kit_ccw(site["rings"][0])
	var canopy := kit_ccw(site["rings"][1])
	var changing := kit_ccw(site["rings"][2])
	_g = _ground_under(pavilion)
	_gs_body(pavilion, 3.9, IS_WALL, PAL_WHITE_STONE, IS_ROOF)
	_collide(pavilion)
	_is_long_fronts(pavilion, 3.9)
	_is_roof_plant(pavilion, 3.6, 5)

	# The open stand beside it: a white roof on posts over three steps, a back wall on the north.
	_g = _ground_under(canopy)
	var slab := _ring_out(canopy, 0.3)
	_strip(_ring_out(canopy, -3.0), slab, _g + 3.5, PAL_WHITE_STONE.darkened(0.2), true)
	_cap(PackedVector2Array(_reversed(_ring_out(canopy, -3.0))), _g + 3.49, PAL_WHITE_STONE.darkened(0.25))
	_prism(slab, _g + 3.5, _g + 3.8, PAL_WHITE_STONE, Color("#e9e8e2"), M_STONE)
	var south := _edge_facing(canopy, Vector2(0.45, 0.9), 10.0)
	var a := canopy[south]
	var b := canopy[(south + 1) % canopy.size()]
	var wide := kit_front_out(a, b, _out(canopy, a, b))
	for step in 3:
		_kbox(0.2, wide - 0.2, -6.4 + step * 0.05, -1.4 - step * 1.6, _g - 0.3, _g + 0.42 * (step + 1), PAL_PALE_CONCRETE)
	_kbox(0.0, wide, -6.65, -6.4, _g - 0.3, _g + 3.5, IS_WALL)
	for k in 7:
		var u := lerpf(0.3, wide - 0.3, k / 6.0)
		_kbox(u - 0.12, u + 0.12, -0.35, -0.11, _g - 0.3, _g + 3.5, PAL_WHITE_STONE)
		_kbox(u - 0.1, u + 0.1, -6.6, 0.2, _g + 3.8, _g + 4.05, PAL_ALUMINIUM)
	_collide(canopy)

	_g = _ground_under(changing)
	_gs_body(changing, 3.3, IS_WALL, PAL_WHITE_STONE, IS_ROOF)
	_collide(changing)
	_is_long_fronts(changing, 3.3)
	_is_roof_plant(changing, 3.0, 3)


static func _reversed(ring: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array(ring)
	out.reverse()
	return out


## A blue band under the coping, high windows and doors along the long sides.
func _is_long_fronts(ring: PackedVector2Array, h: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var wide := kit_front_out(a, b, _out(ring, a, b))
		if wide < 4.0:
			continue
		kit_wall(0.0, wide, _g + h - 0.75, _g + h - 0.3, IS_BLUE)
		if wide < 9.0:
			kit_door(wide * 0.5, _g + 0.1, 2.2, 0.7, PAL_WHITE_STONE, PAL_DARK_DOOR)
			continue
		var bays := floori(wide / 3.4)
		for k in bays:
			var u := wide * (k + 0.5) / bays
			if k % 4 == 1:
				kit_door(u, _g + 0.1, 2.2, 0.7, PAL_WHITE_STONE, PAL_DARK_DOOR)
			else:
				kit_window(u, _g + 1.2, 1.2, Win.SILL, PAL_WHITE_STONE, PAL_GLASS_STEEL, 1.1)


func _is_roof_plant(ring: PackedVector2Array, y: float, count: int) -> void:
	var edge := _edge_facing(ring, Vector2(0.45, 0.9), 9.0)
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var wide := kit_front_out(a, b, _out(ring, a, b))
	for k in count:
		var u := wide * (k + 0.5) / count
		_lbox(u, -2.2 - 1.0 * (k % 2), 0.5 + 0.2 * (k % 2), 0.45, _g + y, _g + y + 0.6, PAL_ALUMINIUM if k % 2 == 0 else PAL_WHITE_STONE)
