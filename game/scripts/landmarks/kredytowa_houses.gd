extends "res://scripts/landmarks/shared.gd"
## The houses of Kredytowa and Plac Dąbrowskiego that had no model of their own (square F6,
## 2026-12-26). One quiet site per house, shapes from the 3D view and the laser heights, fronts from
## street photos (docs/landmarks/specs/<key>.md). Heights are metres over the house's lowest ground.


const KD_GLASS := Color("#4a555c")
const KD_FRAMES := Color("#eeeae1")
const KD_FELT := Color("#53565e")
const KD_METAL := Color("#858d8f")

# Goldstanda. The outer wall turns through five facets. Three low rear volumes leave the court open.
const KD_GOLD_MAIN: PackedVector2Array = [
	Vector2(-964.8, -371.6), Vector2(-976.6, -400.6), Vector2(-976.9, -402.5),
	Vector2(-976.3, -404.4), Vector2(-974.8, -406.3), Vector2(-973.2, -407.2),
	Vector2(-939.9, -418.7), Vector2(-934.2, -402.7), Vector2(-944.0, -399.3),
	Vector2(-952.5, -396.4), Vector2(-956.2, -392.8), Vector2(-952.5, -385.5),
	Vector2(-949.0, -377.2),
]
const KD_GOLD_REAR: PackedVector2Array = [
	Vector2(-949.0, -377.2), Vector2(-952.5, -385.5), Vector2(-944.0, -386.4),
	Vector2(-936.1, -390.5), Vector2(-930.6, -393.2), Vector2(-927.6, -384.8),
]
const KD_GOLD_LINK: PackedVector2Array = [
	Vector2(-936.1, -390.5), Vector2(-940.4, -400.6), Vector2(-934.2, -402.7),
	Vector2(-930.6, -393.2),
]
const KD_GOLD_WALL := Color("#e4e1dc")
const KD_GOLD_TRIM := Color("#c4bcb0")
const KD_GOLD_EAVES := 23.75

# The club's street range and rear palace are drawn separately, with a low side link.
const KD_CLUB_FRONT: PackedVector2Array = [
	Vector2(-939.9, -418.7), Vector2(-915.6, -427.0), Vector2(-910.8, -413.4),
	Vector2(-917.8, -411.0), Vector2(-919.7, -416.1), Vector2(-930.0, -412.6),
	Vector2(-929.1, -410.1), Vector2(-935.8, -407.1),
]
const KD_CLUB_LINK: PackedVector2Array = [
	Vector2(-916.8, -411.4), Vector2(-910.8, -413.4),
	Vector2(-906.0, -400.3), Vector2(-910.0, -399.0),
]
const KD_CLUB_PALACE: PackedVector2Array = [
	Vector2(-930.6, -393.2), Vector2(-906.0, -400.3), Vector2(-897.1, -375.9),
	Vector2(-921.2, -366.7), Vector2(-927.6, -384.8),
]
const KD_CLUB_WALL := Color("#d6c6ae")
const KD_CLUB_TRIM := Color("#eadbc4")

const KD_FIVE: PackedVector2Array = [
	Vector2(-915.6, -427.0), Vector2(-890.8, -435.0), Vector2(-885.0, -420.6),
	Vector2(-884.6, -419.6), Vector2(-890.0, -417.8), Vector2(-890.9, -420.5),
	Vector2(-892.5, -420.2), Vector2(-892.6, -419.1), Vector2(-897.0, -417.5),
	Vector2(-897.4, -418.4), Vector2(-910.8, -413.4),
]
const KD_FIVE_WALL := Color("#c7bdab")
const KD_FIVE_BASE := Color("#a99f90")
const KD_FIVE_ROOF := Color("#666d62")


const KD_TWO_FOUR: PackedVector2Array = [
	Vector2(-939.8, -308.5), Vector2(-952.7, -341.7),
	Vector2(-938.9, -346.0), Vector2(-925.8, -313.7),
]
const KD_TWO_FOUR_UPPER: PackedVector2Array = [
	Vector2(-936.8, -309.65), Vector2(-949.7, -342.63),
	Vector2(-938.9, -346.0), Vector2(-925.8, -313.7),
]
const KD_TWO_FOUR_WALL := Color("#dedbd0")
const KD_TWO_FOUR_BASE := Color("#c8bfab")

const KD_TOWER: PackedVector2Array = [
	Vector2(-1057.1, -439.1), Vector2(-1050.6, -421.9), Vector2(-1057.5, -419.3),
	Vector2(-1052.4, -405.7), Vector2(-1069.0, -399.5), Vector2(-1075.8, -417.6),
	Vector2(-1068.9, -420.1), Vector2(-1073.8, -432.9),
]
const KD_TOWER_WALL := Color("#a7a6a7")
const KD_TOWER_TRIM := Color("#cccbc5")
const KD_TOWER_GREEN := Color("#6c8174")

const KD_SEVEN: PackedVector2Array = [
	Vector2(-1049.1, -341.6), Vector2(-1060.4, -337.5), Vector2(-1075.0, -377.0),
	Vector2(-1063.3, -380.9),
]
const KD_SLAB_FIVE: PackedVector2Array = [
	Vector2(-1030.2, -289.7), Vector2(-1041.9, -285.5), Vector2(-1056.3, -325.1),
	Vector2(-1044.5, -329.3),
]
const KD_SEVEN_WALL := Color("#b7b4ae")
const KD_SLAB_FIVE_WALL := Color("#c8c6bc")
const KD_SLAB_FELT := Color("#525460")

const KD_NURSERY: PackedVector2Array = [
	Vector2(-1016.6, -461.3), Vector2(-1012.7, -450.0),
	Vector2(-1041.9, -440.1), Vector2(-1045.8, -451.3),
]
const KD_NURSERY_WALL := Color("#ded8c4")
const KD_NURSERY_YELLOW := Color("#caca81")

const KD_THREE_A: PackedVector2Array = [
	Vector2(-864.6, -385.9), Vector2(-862.4, -379.4), Vector2(-863.4, -378.9),
	Vector2(-862.2, -376.0), Vector2(-868.6, -373.6), Vector2(-856.6, -335.8),
	Vector2(-868.2, -332.5), Vector2(-879.9, -369.8), Vector2(-879.6, -372.3),
	Vector2(-876.2, -374.0), Vector2(-878.5, -381.8), Vector2(-871.1, -384.0),
]
const KD_THREE_A_WALL := Color("#cac4b5")

const KD_SCHOOL_WING: PackedVector2Array = [
	Vector2(-868.2, -332.5), Vector2(-856.6, -335.8), Vector2(-855.8, -332.5),
	Vector2(-852.1, -333.6), Vector2(-850.2, -327.3), Vector2(-845.5, -328.8),
	Vector2(-844.5, -325.3), Vector2(-871.5, -317.1), Vector2(-874.7, -327.2),
	Vector2(-867.2, -329.2),
]
const KD_SCHOOL_WALL := Color("#c9c1b1")
const KD_SCHOOL_ROOF := Color("#5c5c64")
const KD_SCHOOL: PackedVector2Array = [
	Vector2(-811.1, -269.7), Vector2(-828.1, -264.8), Vector2(-844.5, -325.3),
	Vector2(-846.7, -333.2), Vector2(-830.0, -337.7),
]
const KD_ONE_A: PackedVector2Array = [
	Vector2(-817.3, -403.7), Vector2(-812.2, -406.0), Vector2(-812.2, -407.2),
	Vector2(-804.8, -409.9), Vector2(-798.4, -391.0), Vector2(-811.8, -387.2),
	Vector2(-813.3, -391.4), Vector2(-815.0, -394.4), Vector2(-814.3, -395.0),
]
const KD_ONE_A_WALL := Color("#c6b1a4")
const KD_ONE_A_ROOF := Color("#61595a")

func _find_kredytowa_houses() -> void:
	_kd_find("kredytowa_9", &"_build_kredytowa_9", [Vector2(-962, -403)], [KD_GOLD_MAIN, KD_GOLD_REAR, KD_GOLD_LINK])
	_kd_find("kredytowa_7", &"_build_kredytowa_7", [Vector2(-925, -417)], [KD_CLUB_FRONT, KD_CLUB_LINK, KD_CLUB_PALACE])
	_kd_find("kredytowa_5", &"_build_kredytowa_5", [Vector2(-901, -426)], [KD_FIVE])
	_kd_find("plac_dabrowskiego_2_4", &"_build_plac_dabrowskiego_2_4", [Vector2(-939, -327)], [KD_TWO_FOUR])
	_kd_find("plac_dabrowskiego_12", &"_build_plac_dabrowskiego_12", [Vector2(-1064, -419)], [KD_TOWER])
	_kd_find("plac_dabrowskiego_7", &"_build_plac_dabrowskiego_7", [Vector2(-1063, -359)], [KD_SEVEN])
	_kd_find("plac_dabrowskiego_5", &"_build_plac_dabrowskiego_5", [Vector2(-1043, -307)], [KD_SLAB_FIVE])
	_kd_find("plac_dabrowskiego_10", &"_build_plac_dabrowskiego_10", [Vector2(-1029, -451)], [KD_NURSERY])
	_kd_find("kredytowa_3a", &"_build_kredytowa_3a", [Vector2(-869, -361)], [KD_THREE_A])
	_kd_find("swietokrzyska_18a_wing", &"_build_swietokrzyska_18a_wing", [Vector2(-860, -326)], [KD_SCHOOL_WING])
	_kd_find("swietokrzyska_18a", &"_build_swietokrzyska_18a", [Vector2(-829, -301)], [KD_SCHOOL],
			[], [Vector2(-842.53, -301.34)])
	_kd_find("kredytowa_1a", &"_build_kredytowa_1a", [Vector2(-808, -398)], [KD_ONE_A])


## A house replaces the mapped outlines at its anchors. Its own rings also bound the model.
func _kd_find(key: String, make: StringName, anchors: Array, rings: Array, photo_fronts: Array = [],
		roof_centres: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map drops its own house by its vertex mean and the measured roof by the middle of its
		# box; either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	# The survey combines both school wings into one roof run, centred over the gap.
	for middle: Vector2 in roof_centres:
		zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).merge(_box_of(rings)).grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


## The same edge frame serves the wall's street, party or court side.
func _kd_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	if profile == "flats_warm":
		kit_flat(6.0)
	return width


func _kd_rows(first: float, rise: float, count: int) -> Array[float]:
	var rows: Array[float] = []
	for floor in count:
		rows.append(_g + first + rise * floor)
	return rows


## Plain openings on secondary elevations. The short party wall edges are passed over by the caller.
func _kd_plain(ring: PackedVector2Array, edges: Array, rows: Array, glass: Color,
		pitch := 3.2, profile := "flats_warm") -> void:
	for edge: int in edges:
		var width := _kd_front(ring, edge, profile)
		var count := roundi(width / pitch)
		var bays: Array[float] = []
		for bay in count:
			bays.append(width * (float(bay) + 0.5) / count)
		kit_panes(bays, rows, minf(1.15, width * 0.42), 1.34, glass)


## Eaves and the shallow rise to a continuous deck. The inset follows the cuts in the footprint.
func _kd_deck(ring: PackedVector2Array, eaves: float, ridge: float, inset: float, roof: Color,
		seams := 99.0) -> void:
	var inner := _ring_out(ring, -inset)
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var d := inner[i]
		var c := inner[j]
		kit_seamed_pitch(Vector3(a.x, _g + eaves, a.y), Vector3(b.x, _g + eaves, b.y),
				Vector3(d.x, _g + ridge, d.y), Vector3(c.x, _g + ridge, c.y), roof, seams)
	_cap(inner, _g + ridge, roof)


## Rooftop fixtures are oriented with the street wall. Each position is in world metres.
func _kd_roof_box(at: Vector2, half_size: Vector2, foot: float, top: float, wall: Color,
		roof: Color) -> void:
	_prism(_rect((at - _o).dot(_a), (at - _o).dot(_b), half_size.x, half_size.y),
			_g + foot, _g + top, wall, roof, M_STONE, M_STONE)


func _build_kredytowa_9(_site: Dictionary) -> void:
	_g = _ground_under(KD_GOLD_MAIN)
	_mode = M_STONE
	_prism(KD_GOLD_MAIN, _g - 0.9, _g + KD_GOLD_EAVES, KD_GOLD_WALL, Color.TRANSPARENT)
	_prism(KD_GOLD_REAR, _g - 0.9, _g + 19.9, KD_GOLD_WALL.darkened(0.07), KD_FELT)
	_prism(KD_GOLD_LINK, _g - 0.9, _g + 7.0, KD_GOLD_TRIM, Color("#565f5e"))
	_collide(KD_GOLD_MAIN)
	_collide(KD_GOLD_REAR)
	_collide(KD_GOLD_LINK)
	_kd_deck(KD_GOLD_MAIN, KD_GOLD_EAVES, 24.85, 1.2, Color("#49484c"))
	_kd_front(KD_GOLD_MAIN, 5)
	_kd_roof_box(Vector2(-958.0, -389.0), Vector2(2.1, 1.85),
			24.2, 27.35, KD_GOLD_WALL, KD_FELT)
	_kd_roof_box(Vector2(-946.6, -401.4), Vector2(2.6, 1.55), 24.1, 26.8,
			KD_GOLD_WALL, KD_FELT)
	for at: Vector2 in [Vector2(-969.6, -401.6), Vector2(-966.6, -394.4),
			Vector2(-963.1, -386.9), Vector2(-963.3, -406.8), Vector2(-957.0, -405.8),
			Vector2(-950.3, -410.6), Vector2(-944.6, -412.0), Vector2(-939.7, -412.5)]:
		_kd_roof_box(at, Vector2(0.46, 0.39), 24.3, 25.9, KD_GOLD_TRIM, KD_FELT)
	_kd_plain(KD_GOLD_MAIN, [8, 9, 10, 11], _kd_rows(2.0, 3.75, 6), KD_GLASS)
	_kd_plain(KD_GOLD_REAR, [1, 2, 3], _kd_rows(1.8, 3.5, 5), KD_GLASS)
	_kd_gold_street(0, [1.2, 1, 1, 1.05, 1, 1, 1.05, 1, 1, 1.25], [1.2, 1, 1, 1, 0.9, 1.2])
	_kd_gold_street(5, [1.1, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2], [1.3, 1.3, 1, 1.2, 1.3, 1.1, 1.3])
	for edge in range(1, 5):
		_kd_gold_street(edge, [1], [1])
	# Two continuous mitred mouldings pick out the corner from either street.
	_kd_gold_course(5.15, 0.4, 0.25)
	_kd_gold_course(18.6, 0.42, 0.50)
	_kd_gold_course(23.13, 0.35, 0.24)


func _kd_gold_course(level: float, height: float, proud: float) -> void:
	var outer := _ring_out(KD_GOLD_MAIN, proud)
	for i in 6:
		var a := KD_GOLD_MAIN[i]
		var b := KD_GOLD_MAIN[i + 1]
		_wall(outer[i], outer[i + 1], _g + level, _g + level + height, _out(KD_GOLD_MAIN, a, b), KD_GOLD_TRIM)
		var top := _g + level + height
		_quad(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y),
				Vector3(outer[i + 1].x, top, outer[i + 1].y),
				Vector3(outer[i].x, top, outer[i].y), Vector3.UP, KD_GOLD_TRIM.lightened(0.12))
		var foot := _g + level
		_quad(Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y),
				Vector3(outer[i + 1].x, foot, outer[i + 1].y),
				Vector3(outer[i].x, foot, outer[i].y), Vector3.DOWN, KD_GOLD_TRIM.darkened(0.16))


func _kd_gold_street(edge: int, rhythm: Array, ground: Array) -> void:
	var width := _kd_front(KD_GOLD_MAIN, edge)
	var inset := minf(0.55, width * 0.13)
	var bays := kit_rhythm(inset, width - inset, rhythm)
	var short_edge := edge > 0 and edge < 5
	_kquad(0.0, width, _g - 0.35, _g + 5.15, 0.036, KD_GOLD_TRIM)
	kit_face(0.036)
	for line in 7:
		var y := _g + 0.58 + line * 0.63
		_kquad(0.04, width - 0.04, y, y + 0.055, 0.064, KD_GOLD_TRIM.darkened(0.12))
	kit_face(0.09)
	kit_use(Use.RETAIL)
	if short_edge:
		# The glazing turns with the curved wall, separated by slim upright frames and transoms.
		kit_display_window(width * 0.5, _g + 0.17, _g + 4.64, width * 0.45,
				Color("#343d3b"), Color("#35434a"), true, edge == 3)
	else:
		for u in kit_rhythm(inset, width - inset, ground):
			var hw := minf(1.68, (width - inset * 2.0) / ground.size() * 0.36)
			kit_shopfront(u, _g + 0.18, _g + 4.20, hw, Color("#343d3b"), Color("#35434a"), KD_GOLD_TRIM)
	kit_night("flats_warm")
	kit_flat(6.0)
	kit_face(0.0)
	var hw := minf(0.65, width * 0.30) if short_edge else 0.68
	kit_casements(bays, [_g + 6.0, _g + 10.25, _g + 14.4], 2.7, hw,
			KD_FRAMES, KD_GLASS, Bars.TEE, true, KD_GOLD_TRIM.lightened(0.12))
	kit_casements(bays, [_g + 19.72], 1.95, hw * 0.91, KD_FRAMES, KD_GLASS, Bars.MULLION)
	if short_edge:
		return
	for i in range(1, bays.size() - 1):
		var u := (bays[i - 1] + bays[i]) * 0.5
		_kbox(u - 0.18, u + 0.18, -0.06, 0.15, _g + 5.59, _g + 18.32, KD_GOLD_TRIM.lightened(0.24))
	if edge == 0:
		kit_balcony_run(bays[2] - 0.78, bays[5] + 0.78, _g + 6.0, Rail.IRON,
				Color("#594f46"), KD_GOLD_TRIM, 0.82)
		kit_shade(bays[2] - 0.78, bays[5] + 0.78, _g + 5.72, 0.32, KD_GOLD_WALL)


func _build_kredytowa_7(_site: Dictionary) -> void:
	_g = _ground_under(KD_CLUB_FRONT)
	_mode = M_STONE
	_prism(KD_CLUB_FRONT, _g - 1.0, _g + 20.2, KD_CLUB_WALL, Color.TRANSPARENT)
	_prism(KD_CLUB_LINK, _g - 1.0, _g + 13.6, KD_CLUB_WALL.darkened(0.11), KD_METAL)
	_prism(KD_CLUB_PALACE, _g - 1.0, _g + 18.2, KD_CLUB_WALL, Color.TRANSPARENT)
	_collide(KD_CLUB_FRONT)
	_collide(KD_CLUB_LINK)
	_collide(KD_CLUB_PALACE)
	# The eave recesses are shallow. The inset stays within their inside corners.
	_kd_deck(KD_CLUB_FRONT, 20.2, 21.65, 0.8, Color("#838a8e"), 1.45)
	_kd_deck(KD_CLUB_PALACE, 18.2, 19.0, 1.0, KD_FELT)
	_kd_front(KD_CLUB_PALACE, 0)
	var cap_at := Vector2(-914.0, -384.2)
	var cap := _rect((cap_at - _o).dot(_a), (cap_at - _o).dot(_b), 5.1, 5.3)
	_prism(cap, _g + 18.15, _g + 21.6, KD_CLUB_TRIM, KD_FELT)
	for at: Vector2 in [Vector2(-921.8, -387.4), Vector2(-909.1, -390.8),
			Vector2(-905.3, -381.1), Vector2(-918.2, -375.7)]:
		_kd_roof_box(at, Vector2(0.55, 0.42), 18.4, 20.05, KD_CLUB_WALL, KD_FELT)
	_kd_plain(cap, [_edge_facing(cap, Vector2.DOWN, 6.0)], [_g + 19.92],
			KD_GLASS, 1.75, "office_rows")
	_kd_plain(KD_CLUB_FRONT, [2, 4, 6], _kd_rows(2.0, 4.05, 4), KD_GLASS, 3.0, "office_rows")
	_kd_plain(KD_CLUB_LINK, [1, 3], _kd_rows(2.1, 3.52, 3), KD_GLASS, 3.3, "office_rows")
	_kd_plain(KD_CLUB_PALACE, [0, 1, 2, 3], _kd_rows(1.65, 3.55, 5), KD_GLASS, 3.1, "office_rows")
	var width := _kd_front(KD_CLUB_FRONT, 0, "office_rows")
	var bays := kit_rhythm(1.0, width - 1.0, [1, 1, 1.22, 1.78, 1.22, 1, 1])
	var base := Color("#aa957d")
	_kquad(0.0, width, _g - 0.35, _g + 4.05, 0.041, base)
	kit_ledge(0.05, width - 0.05, _g + 4.05, 0.18, KD_CLUB_TRIM, 0.22)
	kit_ledge(0.05, width - 0.05, _g + 14.68, 0.22, KD_CLUB_TRIM, 0.33)
	kit_ledge(0.05, width - 0.05, _g + 19.6, 0.42, KD_CLUB_TRIM, 0.39)
	kit_face(0.041)
	kit_gateway(bays[3], _g + 0.05, 3.6, 1.52, KD_CLUB_TRIM, true, 6)
	kit_face(0.0)
	for i in bays.size():
		var u := bays[i]
		if i != 3:
			kit_face(0.041)
			kit_casement(u, _g + 1.05, 1.94, 0.64, Color("#5a5146"), KD_GLASS, Bars.TEE, true, base)
			kit_face(0.0)
		kit_tenement_window(u, _g + 5.85, 2.85, 0.78, KD_FRAMES, KD_CLUB_TRIM, Head.GABLE, KD_GLASS)
		kit_tenement_window(u, _g + 10.5, 2.62, 0.67, KD_FRAMES, KD_CLUB_TRIM, Head.LINTEL, KD_GLASS)
		kit_casement(u, _g + 15.8, 2.03, 0.58, KD_FRAMES, KD_GLASS, Bars.MULLION)
	kit_balcony_run(bays[3] - 2.05, bays[3] + 2.05, _g + 5.72, Rail.IRON,
			Color("#544a3e"), KD_CLUB_TRIM, 0.7)


func _build_kredytowa_5(_site: Dictionary) -> void:
	_g = _ground_under(KD_FIVE)
	_mode = M_STONE
	_prism(KD_FIVE, _g - 0.9, _g + 19.3, KD_FIVE_WALL, Color.TRANSPARENT)
	_collide(KD_FIVE)
	_kd_deck(KD_FIVE, 19.3, 20.05, 0.42, KD_FIVE_ROOF)
	_kd_plain(KD_FIVE, [4, 7], _kd_rows(1.95, 3.44, 5), Color("#515b54"))
	var rear := _kd_front(KD_FIVE, 9)
	# The ivy reaches the eave unevenly and leaves the small stair bay pale.
	var ivy := PackedVector2Array([
		Vector2(0.19, 0.58), Vector2(0.96, 0.58), Vector2(0.98, 5.85),
		Vector2(0.945, 10.1), Vector2(0.974, 14.8), Vector2(0.936, 18.62),
		Vector2(0.78, 18.46), Vector2(0.69, 18.8), Vector2(0.51, 18.48),
		Vector2(0.32, 18.64), Vector2(0.21, 17.95), Vector2(0.17, 13.6),
		Vector2(0.189, 10.34), Vector2(0.142, 7.98), Vector2(0.147, 3.5),
	])
	var ivy_tris := Geometry2D.triangulate_polygon(ivy)
	for i in range(0, ivy_tris.size(), 3):
		var a := ivy[ivy_tris[i]]
		var b := ivy[ivy_tris[i + 1]]
		var c := ivy[ivy_tris[i + 2]]
		_ktri(a.x * rear, _g + a.y, b.x * rear, _g + b.y, c.x * rear, _g + c.y,
				0.039, Color("#78805c"))
	kit_panes(kit_rhythm(0.65, rear - 0.53, [0.82, 1.08, 1.12, 1.04, 0.92]),
			_kd_rows(1.95, 3.44, 5), 1.1, 1.34, Color("#515b54"), 0.076)
	var width := _kd_front(KD_FIVE, 0)
	for at: Vector2 in [Vector2(-907.9, -422.2), Vector2(-900.1, -424.2), Vector2(-891.2, -427.2)]:
		_kd_roof_box(at, Vector2(0.73, 0.54), 19.7, 21.75, KD_FIVE_BASE, KD_FELT)
	_kquad(0.0, width, _g - 0.4, _g + 4.28, 0.04, KD_FIVE_BASE)
	kit_ledge(0.04, width - 0.04, _g + 4.15, 0.15, Color("#d9d1c2"), 0.16)
	kit_ledge(0.04, width - 0.04, _g + 18.72, 0.29, Color("#d9d1c2"), 0.24)
	var bays := kit_rhythm(0.7, width - 0.7, [1, 1.05, 1.15, 1.05, 1, 1, 1.17, 1.05, 1])
	kit_casements(bays, _kd_rows(5.53, 3.36, 4), 1.93, 0.67, KD_FRAMES, KD_GLASS, Bars.MULLION)
	kit_face(0.04)
	kit_use(Use.RETAIL)
	var shops := kit_rhythm(0.7, width - 0.7, [1.4, 1.25, 1.2, -0.76, 1.15, 1.35])
	for u in shops:
		kit_shopfront(u, _g + 0.29, _g + 3.32, 1.58, Color("#413e3a"), KD_GLASS, KD_FIVE_BASE)
	kit_shop_pane(lerpf(shops[2], shops[3], 0.5), _g + 0.12, _g + 2.95, 0.66, Color("#3b3832"), KD_GLASS)


func _build_plac_dabrowskiego_2_4(_site: Dictionary) -> void:
	_g = _ground_under(KD_TWO_FOUR)
	_mode = M_STONE
	_prism(KD_TWO_FOUR, _g - 0.9, _g + 17.8, KD_TWO_FOUR_WALL, KD_FELT)
	_prism(KD_TWO_FOUR_UPPER, _g + 17.8, _g + 21.28, KD_TWO_FOUR_WALL, Color.TRANSPARENT)
	_collide(KD_TWO_FOUR)
	_kd_deck(KD_TWO_FOUR_UPPER, 21.28, 21.95, 1.35, Color("#56585d"))
	_kd_front(KD_TWO_FOUR, 0)
	_kd_roof_box(Vector2(-944.1, -334.8), Vector2(1.25, 0.91), 21.5, 23.85, KD_TWO_FOUR_WALL, KD_FELT)
	_kd_roof_box(Vector2(-934.7, -321.3), Vector2(1.45, 0.83), 21.5, 23.95, KD_TWO_FOUR_WALL, KD_FELT)
	_kd_plain(KD_TWO_FOUR, [2], _kd_rows(1.5, 3.0, 5), KD_GLASS)
	_kd_plain(KD_TWO_FOUR_UPPER, [0, 2], [_g + 18.72], KD_GLASS)
	var width := _kd_front(KD_TWO_FOUR, 0)
	_kquad(0.0, width, _g - 0.25, _g + 3.38, 0.041, KD_TWO_FOUR_BASE)
	kit_ledge(0.05, width - 0.05, _g + 0.22, 0.39, KD_TWO_FOUR_BASE.darkened(0.13), 0.15)
	kit_ledge(0.05, width - 0.05, _g + 17.41, 0.29, KD_TWO_FOUR_WALL.lightened(0.12), 0.29)
	var bays := kit_rhythm(0.93, width - 0.93, [1.2, 1, 1, 0.85, 1.03, 1.18, 1, 1, 1.2, 1, 1])
	kit_casements(bays, _kd_rows(4.25, 3.18, 4), 2.0, 0.73, KD_FRAMES, KD_GLASS, Bars.MULLION,
			true, Color("#c9c3b5"))
	kit_face(0.042)
	for i in bays.size():
		var u := bays[i]
		if i in [2, 8]:
			kit_shop_pane(u, _g + 0.15, _g + 3.0, 0.77, Color("#514e45"), KD_GLASS)
			continue
		kit_casement(u, _g + 0.81, 2.15, 0.79, Color("#d7d1c3"), KD_GLASS, Bars.MULLION, false)
		for offset: float in [-0.56, -0.30, -0.04, 0.22, 0.48]:
			_kquad(u + offset - 0.025, u + offset + 0.025, _g + 0.83, _g + 2.94, 0.199, Color("#66645d"))
		_kquad(u - 0.78, u + 0.78, _g + 1.92, _g + 1.97, 0.229, Color("#66645d"))


func _build_plac_dabrowskiego_12(_site: Dictionary) -> void:
	_g = _ground_under(KD_TOWER)
	_mode = M_STONE
	_prism(KD_TOWER, _g - 0.95, _g + 36.4, KD_TOWER_WALL, Color.TRANSPARENT)
	_collide(KD_TOWER)
	_kd_deck(KD_TOWER, 36.4, 36.92, 0.42, KD_TOWER_GREEN)
	_kd_front(KD_TOWER, 3)
	_kd_roof_box(Vector2(-1063.7, -419.3), Vector2(3.5, 2.6), 36.45, 39.2,
			KD_TOWER_TRIM, KD_TOWER_GREEN.darkened(0.18))
	_kd_roof_box(Vector2(-1064.6, -409.6), Vector2(1.54, 1.1), 36.5, 38.55,
			KD_TOWER_WALL, KD_TOWER_GREEN)
	for at: Vector2 in [Vector2(-1061.2, -432.5), Vector2(-1058.6, -427.4),
			Vector2(-1060.7, -413.4), Vector2(-1063.1, -404.8)]:
		_kd_roof_box(at, Vector2(0.48, 0.48), 36.5, 37.82, KD_TOWER_TRIM, KD_TOWER_GREEN)
	_kd_tower_end(3, true)
	_kd_tower_end(7, false)
	for edge: int in [0, 2, 4, 6]:
		_kd_tower_long(edge)
	_kd_plain(KD_TOWER, [1, 5], _kd_rows(4.22, 2.9, 11), KD_GLASS, 3.6)


func _kd_tower_end(edge: int, shops: bool) -> void:
	var width := _kd_front(KD_TOWER, edge, "panel_estate")
	var stair := width * 0.52
	var blue := Color("#4c5b62")
	_kquad(stair - 0.66, stair + 0.66, _g + 3.6, _g + 35.82, 0.043, blue)
	var pairs: Array[float] = [width * 0.32, width * 0.69]
	var rows := _kd_rows(4.47, 2.91, 11)
	for floor in rows.size():
		var y := rows[floor]
		_kquad(0.04, stair - 0.66, y - 0.71, y - 0.52, 0.043, KD_TOWER_TRIM)
		_kquad(stair + 0.66, width - 0.04, y - 0.71, y - 0.52, 0.043, KD_TOWER_TRIM)
	kit_panes([stair], rows, 0.88, 1.19, blue.darkened(0.25), 0.076)
	kit_casements(pairs, rows, 1.53, 0.96, KD_FRAMES, KD_GLASS, Bars.MULLION, false)
	_kquad(width * 0.91, width - 0.05, _g + 3.57, _g + 36.33, 0.073, blue.darkened(0.09))
	_kquad(0.0, width, _g - 0.35, _g + 3.48, 0.044, KD_TOWER_TRIM)
	if shops:
		kit_face(0.044)
		kit_use(Use.RETAIL)
		for u in kit_rhythm(0.8, width - 0.8, [1.5, -1, 1.22]):
			kit_shopfront(u, _g + 0.25, _g + 2.58, 1.48, Color("#4b4b46"), KD_GLASS, KD_TOWER_TRIM)


func _kd_tower_long(edge: int) -> void:
	var width := _kd_front(KD_TOWER, edge)
	var bays := kit_rhythm(0.76, width - 0.76, [1.45, 1.05, 1, 1.2, 1.22])
	var rows := _kd_rows(4.18, 2.91, 11)
	kit_casements(bays, rows, 1.74, 0.67, KD_FRAMES, KD_GLASS, Bars.MULLION, false)
	kit_ledge(0.06, width - 0.06, _g + 3.23, 0.21, KD_TOWER_TRIM, 0.24)
	var balcony := bays[1] if edge in [0, 4] else bays[3]
	_kquad(balcony - 1.06, balcony + 1.06, _g + 3.69, _g + 35.84, 0.030, Color("#8a7a71"))
	for y in rows:
		if edge in [4, 6]:
			kit_balcony(balcony, y - 0.11, 1.02, Balcony.ROUND,
					Color("#67615d"), Color("#ac8573"), 0.58)
		else:
			kit_balcony_run(balcony - 0.95, balcony + 0.95, y - 0.11, Rail.IRON,
					Color("#555655"), KD_TOWER_TRIM, 0.51)


func _build_plac_dabrowskiego_7(_site: Dictionary) -> void:
	_kd_slab(KD_SEVEN, 16.7, KD_SEVEN_WALL, Color("#8c8c85"),
			[1.04, 1, 1, 0.82, 1, 0.73, 1.04, 1, 1, 0.82, 1, 1], [0, 1, 4, 8, 9], [1, 8])
	_kd_front(KD_SEVEN, 3)
	for at: Vector2 in [Vector2(-1067.3, -370.2), Vector2(-1064.9, -360.6), Vector2(-1061.1, -350.1)]:
		_kd_roof_box(at, Vector2(0.40, 2.2), 16.93, 17.94, Color("#aaa9a2"), KD_SLAB_FELT)
	_kd_roof_box(Vector2(-1060.0, -353.1), Vector2(1.13, 1.37), 16.93, 18.34,
			Color("#aaa9a2"), KD_SLAB_FELT)
	_kd_roof_box(Vector2(-1064.3, -357.0), Vector2(3.3, 0.28), 16.94, 17.59,
			Color("#999893"), KD_SLAB_FELT)


func _build_plac_dabrowskiego_5(_site: Dictionary) -> void:
	_kd_slab(KD_SLAB_FIVE, 16.65, KD_SLAB_FIVE_WALL, Color("#9d9a8e"),
			[1, 1.12, 1, 0.88, 1, 1, 1.12, 1, 0.88, 1, 1.13, 1], [1, 2, 5, 6, 9, 10], [2, 9])
	_kd_front(KD_SLAB_FIVE, 3)
	for at: Vector2 in [Vector2(-1048.3, -318.2), Vector2(-1046.0, -311.8),
			Vector2(-1041.4, -300.8), Vector2(-1040.7, -294.6)]:
		_kd_roof_box(at, Vector2(0.35, 2.0), 16.89, 17.82, Color("#a9a398"), KD_SLAB_FELT)
	_kd_roof_box(Vector2(-1046.3, -305.8), Vector2(1.02, 1.07), 16.89, 18.04,
			Color("#a9a398"), KD_SLAB_FELT)
	_kd_roof_box(Vector2(-1042.4, -307.7), Vector2(4.25, 0.28), 16.89, 17.51,
			Color("#aaa69e"), KD_SLAB_FELT)


## The related slabs share a construction system. Each site sets its own bay groups and roof fittings.
func _kd_slab(ring: PackedVector2Array, eaves: float, wall: Color, base: Color,
		rhythm: Array, balconies: Array, doors: Array) -> void:
	_g = _ground_under(ring)
	_mode = M_STONE
	_prism(ring, _g - 0.92, _g + eaves, wall, Color.TRANSPARENT)
	_collide(ring)
	_kd_deck(ring, eaves, eaves + 0.49, 0.97, KD_SLAB_FELT)
	_kd_plain(ring, [0, 2], _kd_rows(1.6, 2.95, 5), KD_GLASS, 5.5)
	var back := _kd_front(ring, 1)
	kit_casements(kit_rhythm(1.0, back - 1.0, [1.1, 1, 1, 1.1, 1, 1, 1.1, 1, 1, 1.1]),
			_kd_rows(1.35, 2.92, 5), 1.54, 0.70, KD_FRAMES, KD_GLASS, Bars.MULLION)
	var front := _kd_front(ring, 3)
	var bays := kit_rhythm(0.78, front - 0.78, rhythm)
	var rows := _kd_rows(4.03, 2.88, 4)
	kit_ledge(0.04, front - 0.04, _g + eaves - 0.33, 0.25, wall.lightened(0.13), 0.23)
	_kquad(0.0, front, _g - 0.34, _g + 3.12, 0.035, base)
	for i in bays.size():
		var u := bays[i]
		var balcony := i in balconies
		kit_casements([u], rows, 1.65, 0.83 if balcony else 0.66, KD_FRAMES, KD_GLASS, Bars.MULLION)
		for floor in rows.size():
			var y := rows[floor]
			if balcony:
				kit_balcony_run(u - 1.04, u + 1.04, y - 0.19, Rail.IRON, Color("#474949"),
						wall.lightened(0.12), 0.82, wall)
		kit_face(0.035)
		if i in doors:
			kit_shop_pane(u, _g + 0.10, _g + 2.84, 0.82, KD_FRAMES, KD_GLASS)
			kit_ledge(u - 1.04, u + 1.04, _g + 2.91, 0.2, wall, 0.56)
		else:
			kit_casement(u, _g + 0.88, 1.77, 0.78, KD_FRAMES, KD_GLASS, Bars.MULLION, false)
		kit_face(0.0)


func _build_plac_dabrowskiego_10(_site: Dictionary) -> void:
	_g = _ground_under(KD_NURSERY)
	_mode = M_STONE
	_prism(KD_NURSERY, _g - 0.85, _g + 8.35, KD_NURSERY_WALL, Color.TRANSPARENT)
	_collide(KD_NURSERY)
	_kd_deck(KD_NURSERY, 8.35, 9.05, 1.1, Color("#555962"))
	_kd_front(KD_NURSERY, 1, "public_dark")
	var curb := Vector2(-1029.15, -450.7) - _b * 1.38
	_kd_roof_box(curb, Vector2(8.4, 0.19), 8.83, 9.53,
			KD_NURSERY_WALL, Color("#7e8185"))
	for end: float in [-8.2, 8.2]:
		_kd_roof_box(curb + _a * end + _b * 1.0, Vector2(0.19, 0.81), 8.83, 9.53,
				KD_NURSERY_WALL, Color("#7e8185"))
	_kd_roof_box(Vector2(-1034.4, -448.1), Vector2(0.54, 0.64), 8.83, 10.1,
			KD_NURSERY_WALL, KD_FELT)
	_kd_plain(KD_NURSERY, [0, 2, 3], [_g + 1.35, _g + 4.72], KD_GLASS, 2.8, "public_dark")
	var width := _kd_front(KD_NURSERY, 1, "public_dark")
	_kquad(0.07, width - 0.07, _g + 0.4, _g + 7.63, 0.035, KD_NURSERY_YELLOW)
	kit_face(0.035)
	var ribbon := kit_rhythm(0.66, width - 0.66, [1, 1, 1, 1, 1, -0.7, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(ribbon, [_g + 1.21, _g + 4.72], 2.12, 0.84, KD_FRAMES,
			Color("#536567"), Bars.MULLION, true)
	kit_ledge(0.08, width - 0.08, _g + 7.55, 0.25, KD_NURSERY_WALL, 0.34)


func _build_kredytowa_3a(_site: Dictionary) -> void:
	_g = _ground_under(KD_THREE_A)
	_mode = M_STONE
	_prism(KD_THREE_A, _g - 0.95, _g + 27.46, KD_THREE_A_WALL, Color.TRANSPARENT)
	_collide(KD_THREE_A)
	_kd_deck(KD_THREE_A, 27.46, 28.0, 0.43, KD_FELT)
	_kd_front(KD_THREE_A, 6)
	_kd_roof_box(Vector2(-870.1, -364.7), Vector2(14.0, 2.05), 27.6, 30.55,
			KD_THREE_A_WALL, Color("#656369"))
	_kd_roof_box(Vector2(-872.0, -371.4), Vector2(2.9, 2.04), 30.3, 32.85,
			KD_FRAMES, Color("#79887d"))
	for at: Vector2 in [Vector2(-876.6, -370.1), Vector2(-865.6, -351.4), Vector2(-866.8, -345.3)]:
		_kd_roof_box(at, Vector2(1.35, 1.25), 27.65, 31.12, KD_THREE_A_WALL, KD_FELT)
	_kd_plain(KD_THREE_A, [4], _kd_rows(2.00, 3.12, 8), KD_GLASS)
	_kd_plain(KD_THREE_A, [1, 3, 10], _kd_rows(4.95, 3.12, 7), KD_GLASS)
	var south := _kd_front(KD_THREE_A, 5)
	kit_panes([south * 0.56], _kd_rows(4.1, 3.13, 7), 0.7, 1.10, KD_GLASS)
	var west := _kd_front(KD_THREE_A, 6)
	var rows := _kd_rows(1.88, 3.08, 8)
	var bays := kit_rhythm(0.85, west - 0.85, [1, 1, 1, 1.16, 1, 1, 1, 1.18, 1, 1, 1])
	kit_panes(bays, rows, 1.16, 1.31, KD_GLASS)
	# Continuous west light bands are broken by the paired stair axes.
	for i in [1, 5, 8]:
		for y in rows.slice(1):
			kit_balcony_run(bays[i] - 0.8, bays[i + 1] + 0.8, y - 0.2, Rail.SOLID,
					Color("#95928b"), KD_THREE_A_WALL, 0.55)


func _build_swietokrzyska_18a_wing(_site: Dictionary) -> void:
	_g = _ground_under(KD_SCHOOL_WING)
	_mode = M_STONE
	_prism(KD_SCHOOL_WING, _g - 0.9, _g + 10.25, KD_SCHOOL_WALL, Color.TRANSPARENT)
	_collide(KD_SCHOOL_WING)
	_kd_deck(KD_SCHOOL_WING, 10.25, 11.15, 0.68, KD_SCHOOL_ROOF)
	_kd_front(KD_SCHOOL_WING, 6, "public_dark")
	_kd_roof_box(Vector2(-866.8, -324.0), Vector2(3.6, 2.05), 10.58, 11.72,
			Color("#bcb2a0"), Color("#bcb095"))
	_kd_roof_box(Vector2(-855.4, -328.2), Vector2(0.64, 0.52), 10.68, 11.99,
			KD_SCHOOL_WALL, KD_FELT)
	var rows := _kd_rows(1.32, 4.18, 2)
	_kd_plain(KD_SCHOOL_WING, [3, 7, 8], rows, KD_GLASS, 3.4, "public_dark")
	var width := _kd_front(KD_SCHOOL_WING, 6, "public_dark")
	var bays := kit_rhythm(1.2, width - 1.2, [1, 1, 1, -0.45, 1, 1, 1, -0.65, 1, 1])
	kit_casements(bays, rows, 3.1, 0.89, KD_FRAMES, KD_GLASS, Bars.GRID, false, Color.TRANSPARENT, [], false)


func _build_swietokrzyska_18a(_site: Dictionary) -> void:
	_g = _ground_under(KD_SCHOOL)
	_mode = M_STONE
	_prism(KD_SCHOOL, _g - 0.95, _g + 14.95, KD_SCHOOL_WALL, Color.TRANSPARENT)
	_collide(KD_SCHOOL)
	_kd_deck(KD_SCHOOL, 14.95, 15.86, 2.45, KD_SCHOOL_ROOF)
	_kd_front(KD_SCHOOL, 4, "public_dark")
	for row: Array in [
			[Vector2(-815.3, -279.2), 0.82, 0.63], [Vector2(-824.7, -288.3), 0.93, 0.78],
			[Vector2(-820.9, -293.8), 0.62, 1.33], [Vector2(-827.0, -299.6), 2.39, 0.76],
			[Vector2(-832.1, -303.0), 0.62, 0.49], [Vector2(-827.8, -309.5), 1.02, 0.54],
			[Vector2(-836.6, -315.7), 1.15, 0.77], [Vector2(-833.3, -324.8), 0.62, 1.13]]:
		_kd_roof_box(row[0], Vector2(row[1], row[2]), 15.48, 16.72, Color("#858687"), KD_FELT.darkened(0.12))
	_kd_plain(KD_SCHOOL, [0, 1, 3], _kd_rows(1.6, 3.17, 4), KD_GLASS, 3.45, "public_dark")
	var width := _kd_front(KD_SCHOOL, 4, "public_dark")
	var bays := kit_rhythm(1.1, width - 1.1,
			[1, 1, 1, -0.56, 1, 1, 1, -0.56, 1, 1, 1, -0.56, 1, 1, 1, -0.56, 1, 1, 1, -0.56, 1, 1, 1])
	kit_casements(bays, _kd_rows(1.73, 3.20, 4), 2.04, 0.76, KD_FRAMES, Color("#4a575a"),
			Bars.MULLION, false, Color.TRANSPARENT, [], false)


func _build_kredytowa_1a(_site: Dictionary) -> void:
	_g = _ground_under(KD_ONE_A)
	_mode = M_STONE
	_prism(KD_ONE_A, _g - 0.85, _g + 21.62, KD_ONE_A_WALL, Color.TRANSPARENT)
	_collide(KD_ONE_A)
	_kd_deck(KD_ONE_A, 21.62, 23.16, 0.42, KD_ONE_A_ROOF)
	_kd_front(KD_ONE_A, 4)
	for at: Vector2 in [Vector2(-809.5, -402.3), Vector2(-809.3, -397.3),
			Vector2(-805.2, -394.2), Vector2(-808.3, -392.4)]:
		_kd_roof_box(at, Vector2(0.64, 0.52), 22.65, 24.33, Color("#bcaea1"), KD_ONE_A_ROOF)
	var rows := _kd_rows(1.85, 3.23, 6)
	_kd_plain(KD_ONE_A, [3, 5, 8], rows, KD_GLASS, 3.25)
	var south := _kd_front(KD_ONE_A, 4)
	var bays := kit_rhythm(1.05, south - 1.05, [1.24, 1, 1, 1.24])
	kit_panes(bays, rows, 1.31, 1.58, KD_GLASS)
	for y in rows.slice(2):
		kit_balcony_run(bays[1] - 0.85, bays[2] + 0.85, y - 0.19, Rail.IRON,
				Color("#625954"), Color("#ac9b90"), 0.69)
