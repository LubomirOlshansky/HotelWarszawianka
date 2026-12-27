extends "res://scripts/landmarks/shared.gd"
## Quiet sites around Chłodna, Ogrodowa and Plac Europejski. The specs record the
## roof volumes, the photographed fronts and the limits of their coverage.

const WO_WHITE := Color("#d4d2c8")
const WO_ROOF := Color("#55535a")
const WO_BRONZE := Color("#ad874e")
const WO_BROWN := Color("#655047")
const WO_AMBER_GLASS := Color("#615048")
const WO_67_WALL := Color("#a5aa87")
const WO_67_OCHRE := Color("#bea474")
const WO_65_WALL := Color("#dddcd6")
const WO_65_BRICK := Color("#524743")
const WO_71_WALL := Color("#b4a48e")
const WO_71_BRICK := Color("#80594a")
const WO_73_WALL := Color("#e3dfd4")
const WO_73_BASE := Color("#634641")

# The long straight frontage and the cut-off stair corner of the mapped L.
const WO_COURT_WN := Vector2(-2885.6, -267.7)
const WO_COURT_WS := Vector2(-2872.9, -214.7)
const WO_COURT_SW := Vector2(-2864.5, -211.0)
const WO_COURT_S0 := Vector2(-2864.3, -209.1)
const WO_COURT_SE := Vector2(-2822.5, -218.9)
const WO_COURT_EN := Vector2(-2825.1, -230.0)
const WO_COURT_IN := Vector2(-2860.5, -221.5)
const WO_COURT_IW := Vector2(-2863.4, -223.4)
const WO_COURT_NW := Vector2(-2873.1, -264.6)


func _find_wola_okopowa() -> void:
	# The mean of a courtyard outline can land in empty space. Use points on
	# the eaves-side parts, with the replacement markers at the mapped means.
	_wo_add("wo_chlodna64", &"_build_wo_chlodna64", [Vector2(-2850, -217)])
	_wo_add("wo_unia", &"_build_wo_unia", [Vector2(-2784, -236), Vector2(-2804, -285)])
	_wo_add("wo_ogrodowa", &"_build_wo_ogrodowa", [
		Vector2(-2884, -326), Vector2(-2860, -329), Vector2(-2833, -296), Vector2(-2824, -279),
	])
	_wo_add("wo_grzybowska", &"_build_wo_grzybowska", [Vector2(-2737, 69), Vector2(-2714, 68)])


func _wo_add(key: String, builder: StringName, anchors: Array[Vector2]) -> void:
	var outlines: Array[PackedVector2Array] = []
	var zone: Array[PackedVector2Array] = []
	for at in anchors:
		var raw := _tallest_at(at)
		if raw.is_empty() or outlines.has(raw):
			return
		outlines.append(raw)
		zone.append(raw)
		zone.append(_square(_centre(raw), 0.6))
	_add_site(key, zone)
	sites[-1]["quiet"] = true
	sites[-1]["builder"] = builder
	sites[-1]["outlines"] = outlines


## Out of the wall a-b of `ring`, whichever way round the two corners are given (`_out` needs them in
## the ring's own order, and drew this house's street windows on the inside of its walls).
func _wo_outward(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	var e := (b - a).normalized()
	var n := Vector2(e.y, -e.x)
	return -n if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.5, ring) else n


func _build_wo_chlodna64(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["outlines"][0]
	_g = _ground_under(raw)
	var ring := kit_ccw(PackedVector2Array([
		WO_COURT_WN, Vector2(-2880.6, -268.9), Vector2(-2879.2, -263.1), WO_COURT_NW,
		WO_COURT_IW, WO_COURT_IN, WO_COURT_EN, WO_COURT_SE, WO_COURT_S0, WO_COURT_SW,
		Vector2(-2871.2, -215.2), WO_COURT_WS,
	]))
	var base := kit_ccw(_ring_out(ring, -0.72))
	var lobby_top := _g + 4.55
	var deck := _g + 20.55
	_mode = M_STONE
	_prism(base, _g - 0.65, lobby_top, WO_BROWN, Color.TRANSPARENT)
	_prism(ring, lobby_top, deck, WO_WHITE, WO_ROOF)
	_strip(base, ring, lobby_top, WO_WHITE.darkened(0.25), true)
	_parapet(ring, deck, 0.45, WO_WHITE.darkened(0.08))
	_collide(base)
	kit_night("office_rows")

	var street := kit_front_out(WO_COURT_SE, WO_COURT_S0, _wo_outward(ring, WO_COURT_S0, WO_COURT_SE))
	kit_flat(0.0) # Profile: office_rows
	var rows: Array = [_g + 7.0, _g + 10.35, _g + 13.7, _g + 17.05]
	var bays := kit_rhythm(0.8, street - 1.1, [
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6, 1, 1, 1, 1,
	])
	for y: float in rows:
		for u: float in bays:
			kit_deep_window(u, y, 1.46, 0.76, WO_WHITE, PAL_GLASS_DARK, WO_BRONZE, 0.19)
	kit_face(-0.72)
	kit_curtain_grid(0.25, street - 0.3, [_g + 0.2, _g + 1.42, lobby_top - 0.13],
			28, WO_AMBER_GLASS, WO_BRONZE, [], M_PAVILION, 0.13, 0.16, false, M_GLASS)
	kit_face(0.0)

	# West wing, with a blank break between the two window fields.
	var west := kit_front_out(WO_COURT_WN, WO_COURT_WS, _wo_outward(ring, WO_COURT_WN, WO_COURT_WS))
	kit_flat(0.0) # Profile: office_rows
	bays = kit_rhythm(1.1, west - 1.2, [
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.9, 1, 1, 1, 1, 1, 1, 1, 1,
	])
	kit_casements(bays, rows, 1.4, 0.70, WO_BRONZE, PAL_GLASS_DARK, Bars.NONE, false)
	kit_face(-0.72)
	kit_curtain_grid(0.42, west - 0.45, [_g + 0.28, lobby_top - 0.14], 24,
			WO_AMBER_GLASS, WO_BRONZE.darkened(0.18), [], M_PAVILION, 0.12, 0.12, false, M_GLASS)

	# The narrow bronze stair and entry stand on the outside of the chamfered foot.
	var chamfer_a := Vector2(-2871.2, -215.2)
	var corner := kit_front_out(chamfer_a, WO_COURT_SW, _wo_outward(ring, chamfer_a, WO_COURT_SW))
	kit_flat(0.0) # Profile: office_rows
	kit_curtain_grid(0.24, corner - 0.25, [
		lobby_top + 0.06, _g + 7.1, _g + 9.6, _g + 12.1, _g + 14.6, _g + 17.1, deck - 1.2,
	], 4, WO_AMBER_GLASS, WO_BRONZE, [], M_PAVILION, 0.15, 0.12, false, M_GLASS)
	kit_face(-0.72)
	kit_lobby(1.2, corner - 1.15, 3.4, Color("#d6ab78"), true)
	kit_face(0.0)
	for u: float in [0.60, corner - 0.62]:
		var pier := _rect(u, -0.19, 0.21, 0.23)
		_prism(pier, _g - 0.65, lobby_top, WO_WHITE, Color.TRANSPARENT)
		_collide(pier)

	# The courtyard photograph resolves the volumes from above. The dark stair
	# break reads there, while its individual openings stay undecorated.
	var yard := kit_front_out(WO_COURT_NW, WO_COURT_IW, _wo_outward(ring, WO_COURT_NW, WO_COURT_IW))
	kit_proud_block(yard * 0.46, yard * 0.55, 0.38, lobby_top, deck + 0.02, WO_BROWN, 1)
	# The yard walls carry the same office windows (3D view, camera looking 180 and 270).
	kit_plain_sides(ring, rows, {"h": 1.4, "hw": 0.7, "pitch": 2.6, "frame": WO_BRONZE, "lean": true}, [
		(WO_COURT_SE + WO_COURT_S0) * 0.5, (WO_COURT_WN + WO_COURT_WS) * 0.5, (chamfer_a + WO_COURT_SW) * 0.5,
	])
	kit_front_out(WO_COURT_NW, WO_COURT_IW, _wo_outward(ring, WO_COURT_NW, WO_COURT_IW))
	for u: float in [4.0, 8.1, 12.3, 16.4, 24.0, 28.1, 32.2, 36.0]:
		_lbox(u, -3.4, 0.55, 0.55, deck, deck + 0.65, Color("#85847e"))
	kit_front(WO_COURT_EN, WO_COURT_IN)
	_lbox(7.0, -3.7, 4.2, 2.25, deck, deck + 1.65, Color("#b2b2ac"))
	_lbox(19.5, -4.0, 3.0, 2.7, deck, deck + 0.85, Color("#b4b6b6"))


func _build_wo_unia(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["outlines"][0]
	var hall_raw: PackedVector2Array = site["outlines"][1]
	_g = _ground_under(raw)
	var front := kit_ccw(_simplify(raw, 0.38))
	var hall := kit_ccw(_simplify(hall_raw, 0.38))
	var low := _g + 4.0
	var deck := _g + 9.45
	var wall := Color("#d4d4d0")
	var slate := Color("#62656a")
	var red := Color("#a82d36")
	var street_a := Vector2(-2802.1, -222.3)
	var street_b := Vector2(-2755.4, -234.1)
	var w := kit_front_out(street_a, street_b, Vector2(0.24, 0.97))
	# The three red supports under the east end are clear in the corner photo.
	# Cut the ground floor back beneath them and leave the upper outline intact.
	var end_cut := _lrect(Rect2(w - 5.7, -13.0, 6.0, 13.6))
	var foot := _largest(Geometry2D.clip_polygons(front, end_cut))
	var step_zone := _lrect(Rect2(-1.0, -13.2, 18.6, 14.0))
	var west_roof := kit_ccw(_largest(Geometry2D.intersect_polygons(front, step_zone)))
	_mode = M_STONE
	_prism(foot, _g - 0.55, low, wall, Color.TRANSPARENT)
	_prism(front, low, deck, Color("#9fa1a3"), WO_ROOF)
	_soffit(front, low, slate.darkened(0.16))
	_prism(west_roof, deck, deck + 0.75, Color("#a9aaac"), WO_ROOF)
	_parapet(west_roof, deck + 0.75, 0.30, Color("#b3b3b2"))
	for remainder in Geometry2D.clip_polygons(front, step_zone):
		_parapet(kit_ccw(remainder), deck, 0.26, Color("#a5a5a3"))
	_collide(foot)
	for t: float in [-0.30, -5.6, -10.9]:
		var pier := _rect(w - 0.44, t, 0.22, 0.22)
		_prism(pier, _g - 0.55, low, red, Color.TRANSPARENT)
		_collide(pier)

	kit_night("industrial")
	kit_flat(0.0) # Profile: industrial
	kit_ledge(0.3, w - 5.8, _g + 0.55, 0.65, slate, 0.11)
	var service_glass := Color("#3d464a")
	for run: Vector2 in [Vector2(3.6, 9.0), Vector2(10.0, 17.8), Vector2(22.7, 31.1), Vector2(32.0, w - 5.95)]:
		kit_ribbon(run.x, run.y, _g + 1.08, 1.95, 1.35, WO_WHITE, service_glass)
	kit_ribbon(0.65, 17.65, low + 1.35, 1.8, 0.97, slate, service_glass)
	kit_ribbon(22.15, w - 0.64, low + 1.35, 1.8, 0.97, slate, service_glass)
	kit_curtain_grid(0.65, 3.0, [_g + 0.3, low - 0.27], 2, service_glass,
			Color("#26272b"), [], M_PAVILION, 0.12, 0.13, false, M_GLASS)
	kit_curtain_grid(18.1, 22.0, [_g + 0.3, low - 0.12, low + 3.15], 4, service_glass,
			Color("#26272b"), [], M_PAVILION, 0.11, 0.13, false, M_GLASS)
	kit_proud_lesenes([3.30, 9.52, 22.33, 31.55, 39.75], _g + 0.45, low, 0.19, 0.24, red)
	kit_shade(0.14, w - 0.15, low - 0.03, 0.18, slate, 0.29)
	for u: float in [21.0, 28.5, 35.0, 42.4]:
		_lbox(u, -3.1, 0.19, 0.21, deck, deck + 0.37, Color("#a4a29e"))
		_lbox(u + 0.95, -7.7, 0.19, 0.21, deck, deck + 0.37, Color("#a4a29e"))

	# Seen above the yard: the taller hall and its long raised roof strip.
	_g = _ground_under(hall_raw)
	var hall_deck := _g + 11.8
	_prism(hall, _g - 0.55, hall_deck, Color("#aaa79b"), Color("#62636a"))
	_parapet(hall, hall_deck, 0.30, slate)
	_collide(hall)
	kit_plain_sides(hall, [_g + 1.9, _g + 7.2], {"h": 1.7, "hw": 1.5, "pitch": 5.2, "frame": slate, "glass": service_glass,
			"lean": true}, [Vector2(-2807.2, -256.65)])
	kit_front(Vector2(-2810.5, -329.0), Vector2(-2789.6, -252.0))
	_lbox(37.5, -0.12, 30.0, 2.4, hall_deck, hall_deck + 0.65, Color("#7d7f7e"))
	for u: float in [12.0, 21.0, 28.0, 38.0, 47.0, 53.0, 62.0]:
		_lbox(u, -0.12, 0.75, 0.51, hall_deck + 0.65, hall_deck + 1.03, Color("#92918a"))
	_lbox(73.5, -1.4, 1.9, 1.2, hall_deck, hall_deck + 1.20, Color("#969994"))
	# A narrow glazed stair on the yard end of the west spur, visible from The Bridge.
	var stair_width := kit_front_out(Vector2(-2807.9, -259.3), Vector2(-2806.5, -254.0), Vector2(-0.97, 0.25))
	kit_curtain_grid(0.42, stair_width - 0.42, [
		_g + 0.65, _g + 3.65, _g + 6.65, hall_deck - 0.75,
	], 3, service_glass, Color("#82858a"), [], M_PAVILION, 0.14, 0.16, false, M_GLASS)


func _build_wo_ogrodowa(site: Dictionary) -> void:
	var raw_67: PackedVector2Array = site["outlines"][0]
	var raw_65: PackedVector2Array = site["outlines"][1]
	var ring_67 := kit_ccw(_simplify(raw_67, 0.85))
	var ring_65 := kit_ccw(_simplify(raw_65, 0.85))
	_g = _ground_under(raw_67)
	_wo_ogrodowa_67(ring_67)
	_g = _ground_under(raw_65)
	_wo_ogrodowa_65(ring_65)

	# The adjoining works return and its low south block are legible only from above.
	for i in range(2, 4):
		var raw: PackedVector2Array = site["outlines"][i]
		var ring := kit_ccw(_simplify(raw, 0.45))
		_g = _ground_under(raw)
		var top := _g + (6.45 if i == 2 else 5.40)
		_mode = M_STONE
		_prism(ring, _g - 0.5, top, Color("#bdb9af"), Color("#656369"))
		_collide(ring)
		if i == 2:
			kit_front(Vector2(-2836.5, -313.8), Vector2(-2829.4, -286.1))
			_lbox(13.8, 0.0, 10.6, 2.1, top, top + 0.48, Color("#87857c"))


func _wo_ogrodowa_67(ring: PackedVector2Array) -> void:
	var eaves := _g + 17.55
	var plinth := _g + 3.8
	var street_a := Vector2(-2895.6, -325.3)
	var street_b := Vector2(-2872.8, -331.4)
	var loggia_axes: Array[float] = [4.45, 19.30]
	var hw := 1.20
	_mode = M_STONE
	_prism(ring, _g - 0.5, plinth, Color("#55524a"), Color.TRANSPARENT)
	# Emit the street wall as strips between the open loggias. The other faces
	# keep their roof silhouette and court offsets from the surveyed outline.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if ((a + b) * 0.5).distance_to((street_a + street_b) * 0.5) > 0.75:
			_wall(a, b, plinth, eaves, _out(ring, a, b), WO_67_WALL)
	var width := kit_front_out(street_a, street_b, Vector2(-0.25, -0.97))
	var start := 0.0
	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	for u in loggia_axes:
		_wall(_w(start, 0.0), _w(u - hw, 0.0), plinth, eaves, _b, WO_67_WALL)
		for row in 4:
			var y := plinth + row * 3.13
			_wall(_w(u - hw, 0.0), _w(u + hw, 0.0), y, y + 0.22, _b, WO_67_WALL)
			_wall(_w(u - hw, 0.0), _w(u + hw, 0.0), y + 2.64, y + 3.13, _b, WO_67_WALL)
			kit_deep_loggia(u - hw, u + hw, y + 0.22, y + 2.64, 0.0, -0.94,
					WO_67_OCHRE, WO_WHITE, PAL_GLASS_DARK, _lit_flat(u, y))
			_kbox(u - hw, u + hw, -0.94, -0.03, y + 0.08, y + 0.22, WO_67_OCHRE)
			_kbox(u - hw, u + hw, -0.94, -0.03, y + 2.64, y + 2.75, WO_67_OCHRE)
			kit_face(-0.10)
			kit_ledge(u - hw + 0.07, u + hw - 0.07, y + 0.70, 0.78, WO_WHITE, 0.07)
			kit_face(0.0)
		_wall(_w(u - hw, 0.0), _w(u + hw, 0.0), plinth + 12.52, eaves, _b, WO_67_WALL)
		start = u + hw
	_wall(_w(start, 0.0), _w(width, 0.0), plinth, eaves, _b, WO_67_WALL)
	var rows: Array = [plinth + 1.03, plinth + 4.16, plinth + 7.29, plinth + 10.42]
	var bays := kit_rhythm(0.6, width - 0.6, [1.15, -1.85, 1, 1, 1, 1, -1.85, 1.15])
	kit_casements(bays, rows, 1.44, 0.68, WO_WHITE, PAL_GLASS_DARK, Bars.MULLION, true, WO_67_OCHRE)
	kit_shop_band(0.38, width - 0.4, _g + 0.31, plinth - 0.36, 3.24, PAL_GLASS_DARK)
	kit_ledge(0.12, width - 0.12, plinth - 0.08, 0.16, WO_67_OCHRE, 0.12)

	_wo_sloping_roof(ring, eaves, 2.1, 2.1, WO_67_WALL, Color("#656f66"))
	kit_plain_sides(ring, rows, {"h": 1.44, "hw": 0.62, "pitch": 3.0, "frame": WO_WHITE, "flat": 6.0, "lean": true},
			[(street_a + street_b) * 0.5])
	kit_front_out(street_a, street_b, Vector2(-0.25, -0.97))
	for u: float in [2.3, 9.2, 16.5, 21.0]:
		kit_chimney(u, -6.4, eaves - 0.03, 2.71, Color("#858279"), 0.75)
	_collide(ring)


func _wo_ogrodowa_65(ring: PackedVector2Array) -> void:
	var eaves := _g + 19.45
	var plinth := _g + 3.9
	var terrace := _g + 16.65
	var street_a := Vector2(-2872.7, -331.35)
	var street_b := Vector2(-2849.6, -337.4)
	var width := kit_front_out(street_a, street_b, Vector2(-0.25, -0.97))
	var front_zone := _lrect(Rect2(-6.0, -12.6, width + 12.0, 13.2))
	var upper_zone := _lrect(Rect2(-6.0, -12.6, width + 12.0, 11.55))
	var street_block := kit_ccw(_largest(Geometry2D.intersect_polygons(ring, front_zone)))
	var upper := kit_ccw(_largest(Geometry2D.intersect_polygons(ring, upper_zone)))
	_mode = M_STONE
	_prism(ring, _g - 0.5, plinth, WO_65_BRICK, Color.TRANSPARENT)
	_prism(street_block, plinth, terrace, WO_65_WALL, Color("#66666a"))
	_prism(upper, terrace, eaves, WO_65_WALL, Color.TRANSPARENT)
	_wo_sloping_roof(upper, eaves, 1.45, 1.6, WO_65_WALL, Color("#56585b"))
	for wing in Geometry2D.clip_polygons(ring, front_zone):
		var rear := kit_ccw(wing)
		_prism(rear, plinth, terrace - 1.05, WO_65_WALL, Color.TRANSPARENT)
		_wo_sloping_roof(rear, terrace - 1.05, 1.85, 1.8, WO_65_WALL, Color("#56585b"))

	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	for y: float in [_g + 5.1, _g + 8.18, _g + 11.26, _g + 14.34]:
		kit_ribbon(0.85, width - 0.87, y, 1.62, 1.48, WO_65_BRICK, PAL_GLASS_DARK)
		kit_shade(0.85, width - 0.87, y + 1.70, 0.21, WO_65_WALL, 0.105)
	var shops := kit_rhythm(0.42, width - 0.42, [1.8, 1.8, 0.85, 1.8, 1.8, 1.8])
	kit_door(shops[2], _g, 3.0, 0.69, WO_65_BRICK, PAL_DARK_DOOR)
	shops.remove_at(2)
	for u: float in shops:
		kit_shopfront(u, _g + 0.25, plinth - 0.32, 1.13, PAL_DARK_STEEL, PAL_GLASS_DARK, WO_65_BRICK)
	kit_ledge(0.2, width - 0.2, plinth - 0.1, 0.18, WO_65_WALL, 0.12)

	var look := {"h": 1.5, "hw": 0.66, "pitch": 2.9, "frame": WO_65_BRICK, "flat": 6.0, "lean": true}
	var sills: Array = [_g + 5.2, _g + 8.28, _g + 11.36]
	for wing in Geometry2D.clip_polygons(ring, front_zone):
		kit_plain_sides(kit_ccw(wing), sills, look)
	kit_plain_sides(street_block, sills, look, [(street_a + street_b) * 0.5])
	kit_front_out(street_a, street_b, Vector2(-0.25, -0.97))
	# The added floor has a narrow terrace behind the street eave.
	kit_face(-1.05)
	for span: Vector2 in [Vector2(1.18, 7.7), Vector2(8.75, 15.0), Vector2(16.0, width - 1.15)]:
		kit_ribbon(span.x, span.y, terrace + 0.23, 2.1, 1.85, WO_65_BRICK, PAL_GLASS_DARK)
		kit_balcony_run(span.x, span.y, terrace + 0.10, Rail.GLASS, PAL_GLASS_STEEL, WO_65_WALL, 0.79)
	kit_face(0.0)
	for u: float in [4.8, 11.7, 18.6]:
		kit_chimney(u, -7.3, eaves - 0.03, 2.21, Color("#88847d"), 0.8)
	_collide(ring)


func _wo_sloping_roof(ring: PackedVector2Array, eaves: float, rise: float, inset: float,
		wall: Color, roof: Color) -> void:
	var slopes: Array[bool] = []
	for i in ring.size():
		slopes.append(true)
	if not _mf_slopes(ring, slopes, eaves, rise, inset, {"wall": wall, "roof": roof}):
		_cap(ring, eaves, roof)


func _build_wo_grzybowska(site: Dictionary) -> void:
	var raw_73: PackedVector2Array = site["outlines"][0]
	var raw_71: PackedVector2Array = site["outlines"][1]
	var ring_73 := kit_ccw(_simplify(raw_73, 0.55))
	var ring_71 := kit_ccw(_simplify(raw_71, 0.67))

	_g = _ground_under(raw_73)
	var plinth := _g + 3.8
	var eaves := _g + 19.1
	_mode = M_STONE
	_prism(ring_73, _g - 0.55, plinth, WO_73_BASE, Color.TRANSPARENT)
	_prism(ring_73, plinth, eaves, WO_73_WALL, Color("#666567"))
	var crown := _largest(Geometry2D.offset_polygon(ring_73, -1.25, Geometry2D.JOIN_MITER))
	_prism(kit_ccw(crown), eaves, eaves + 2.65, WO_73_WALL, Color("#56575b"))
	_collide(ring_73)
	kit_night("flats_warm")
	var a := Vector2(-2748.7, 64.4)
	var b := Vector2(-2730.4, 59.8)
	var width := kit_front_out(a, b, Vector2(-0.24, -0.97))
	kit_flat(5.6, true) # Profile: flats_warm
	var stair := width * 0.50
	for y: float in [_g + 5.55, _g + 8.95, _g + 12.35, _g + 15.75]:
		kit_ribbon(1.0, stair - 1.06, y, 1.45, 0.90, WO_BROWN, PAL_GLASS_DARK)
		kit_ribbon(stair + 1.06, width - 1.0, y, 1.45, 0.90, WO_BROWN, PAL_GLASS_DARK)
	kit_stair_strip(stair, plinth - 0.2, eaves - 0.70, 0.55, WO_BROWN, PAL_GLASS_NAVY, 1.47)
	kit_lobby(stair - 0.86, stair + 0.86, 3.1, Color("#c9ae87"), true)
	kit_shop_band(0.82, stair - 1.36, _g + 0.24, plinth - 0.32, 2.6, PAL_GLASS_DARK)
	kit_shop_band(stair + 1.36, width - 0.82, _g + 0.24, plinth - 0.32, 2.6, PAL_GLASS_DARK)
	kit_ledge(0.12, width - 0.12, plinth - 0.08, 0.17, WO_73_BASE, 0.15)
	kit_plain_sides(ring_73, [_g + 5.55, _g + 8.95, _g + 12.35, _g + 15.75], {"h": 1.45, "hw": 0.64, "pitch": 3.0,
			"frame": WO_BROWN, "flat": 5.6, "lean": true}, [(a + b) * 0.5, Vector2(-2730.2, 66.0)])
	kit_front_out(a, b, Vector2(-0.24, -0.97))
	# The street face of the added storey sits behind the old roof line.
	kit_face(-1.25)
	kit_ribbon(2.1, width - 2.1, eaves + 0.45, 1.75, 2.2, WO_BROWN, PAL_GLASS_DARK)

	_g = _ground_under(raw_71)
	var roof_base := _g + 18.8
	_mode = M_STONE
	_prism(ring_71, _g - 0.55, roof_base, WO_71_WALL, Color.TRANSPARENT)
	_wo_sloping_roof(ring_71, roof_base, 1.85, 2.0, WO_71_WALL, WO_ROOF)
	_collide(ring_71)
	a = Vector2(-2730.1, 59.75)
	b = Vector2(-2703.1, 52.6)
	width = kit_front_out(a, b, Vector2(-0.24, -0.97))
	# The plaster has fallen off in sheets and the shop bases are each painted their own colour.
	for patch: Array in [[0.3, 5.6, 4.1, 7.3], [6.4, 9.2, 4.1, 5.6], [18.4, 21.7, 4.1, 6.4], [23.0, 27.2, 4.1, 8.6],
			[2.2, 6.0, 8.4, 10.9], [10.4, 12.0, 7.0, 13.6], [16.6, 20.4, 9.6, 11.2], [22.1, 25.0, 11.0, 13.1],
			[0.3, 2.6, 12.6, 15.8], [6.6, 9.6, 14.2, 16.6], [17.2, 19.4, 13.9, 17.8], [24.2, 27.2, 15.0, 17.6]]:
		_kquad(patch[0], minf(patch[1], width - 0.2), _g + float(patch[2]), _g + float(patch[3]), 0.022, WO_71_BRICK)
	for base: Array in [[0.2, 5.2, "#8b949d"], [5.2, 10.2, "#b3918a"], [15.2, 20.4, "#d2b54c"], [20.4, 27.4, "#8f8778"]]:
		_kquad(base[0], minf(base[1], width - 0.16), _g, _g + 3.6, 0.03, Color(str(base[2])))
	var rhythm := [1, 1, 1, 1, -0.45, 1.20, -0.45, 1, 1, 1, 1]
	var rows: Array = [_g + 4.7, _g + 8.03, _g + 11.36, _g + 14.69]
	kit_casements(kit_rhythm(0.7, width - 0.7, rhythm), rows, 1.9, 0.65, Color("#7d6e60"),
			PAL_GLASS_DARK, Bars.NONE, true, Color.TRANSPARENT, [], false)
	kit_door(width * 0.5, _g, 3.25, 1.0, WO_71_WALL.darkened(0.20), PAL_DARK_DOOR)
	for u: float in kit_rhythm(1.0, width - 1.0, [2, 2, -2.9, 2, 2]):
		kit_shop_pane(u, _g + 0.22, _g + 3.35, 1.13, Color("#5b5249"), PAL_GLASS_DARK)
	kit_ledge(0.16, width - 0.16, _g + 3.72, 0.14, WO_71_WALL.darkened(0.18), 0.12)
	kit_plain_sides(ring_71, rows, {"h": 1.7, "hw": 0.6, "pitch": 2.9, "frame": Color("#7d6e60"), "lean": true},
			[(a + b) * 0.5, Vector2(-2730.2, 66.0)])
	kit_front_out(a, b, Vector2(-0.24, -0.97))
	for u: float in [4.2, 11.5, 17.4, 23.5]:
		kit_chimney(u, -7.6, roof_base - 0.03, 2.45, Color("#988a7e"), 0.75)
