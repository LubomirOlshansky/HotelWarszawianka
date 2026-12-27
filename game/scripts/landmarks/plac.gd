extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Plac Piłsudskiego and Plac
## Małachowskiego: Muzeum Narodowe's model, Hotel Europejski, the Tomb, the Metropolitan, Zachęta,
## the Presidential Palace. Moved as it was from the one big file. landmarks.gd is the class the
## game makes; every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd,
## common.gd, then the areas in the order of landmarks.gd's `extends` chain), so code here may use
## this file, common.gd and the facade kit, never another area: a helper two areas need goes to
## common.gd.


# --- Państwowe Muzeum Etnograficzne, Kredytowa 1 -----------------------------------------------

const ETNO_CORNER := Vector2(-769.0, -477.1)
const ETNO_WEST := Vector2(-848.3, -449.3)
## The daylight references show ivory ashlar, ochre base and dressings, and pale painted sash.
const ETNO_WALL := Color("#eadac1")
const ETNO_STONE := Color("#b99a74")
const ETNO_FRAME := Color("#eceee7")
const ETNO_GLASS := Color("#8c9fa9")
const ETNO_PLINTH := Color("#8a8176")
const ETNO_ROOF := Color("#888d90")
const ETNO_EAVE := 20.3
const ETNO_DECK := 21.15
const ETNO_KREDYTOWA := [
	-0.36, 1.03, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.22, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.03, -0.36,
]
const ETNO_MAZOWIECKA := [
	-0.42, 1.14, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.02, -0.40,
]
const ETNO_BLIND_ARCHES := [5, 6, 7, 8, 9, 10, 11]
## Sill, springing height and glass half-width of each tier.
const ETNO_OPENINGS := [Vector3(1.55, 2.96, 1.15), Vector3(8.15, 3.81, 1.12), Vector3(15.12, 1.92, 0.68)]
## Roof groups in metres west along Kredytowa and back from its street wall.
const ETNO_ROOF_LIGHTS := [
	Rect2(18.0, 5.0, 9.4, 3.4), Rect2(37.0, 5.2, 10.3, 4.2), Rect2(56.5, 5.1, 12.0, 3.5),
	Rect2(73.0, 19.0, 4.1, 9.4), Rect2(71.8, 36.5, 4.6, 9.5),
	Rect2(7.7, 22.2, 3.9, 10.6), Rect2(10.1, 39.0, 3.7, 8.4),
]
const ETNO_ROOF_PLANT := [
	Rect2(10.5, 9.1, 5.6, 2.6), Rect2(29.0, 8.4, 6.0, 2.7), Rect2(49.8, 8.2, 4.7, 3.4),
	Rect2(64.0, 9.9, 4.5, 2.6), Rect2(75.1, 10.0, 5.2, 4.0),
	Rect2(75.1, 31.0, 4.8, 3.3), Rect2(67.1, 46.6, 4.2, 4.0),
	Rect2(6.4, 13.0, 4.2, 5.2), Rect2(8.4, 34.7, 4.3, 3.0), Rect2(12.2, 49.2, 5.2, 3.2),
]


## The two unnamed OSM ranges share a seam across the Kredytowa wing. The low courts are separate.
## docs/landmarks/specs/muzeum_etnograficzne.md
func _build_muzeum_etnograficzne(site: Dictionary) -> void:
	var zone: Array = site["zone"]
	var joined := Geometry2D.merge_polygons(zone[0], zone[1])
	if joined.size() != 1:
		push_error("muzeum_etnograficzne: the historic ranges no longer meet along the mapped seam")
		return
	var ring := kit_ccw(_simplify(joined[0], 0.65))
	var pavement := ETNO_CORNER.lerp(ETNO_WEST, 0.5) + Vector2(-0.8, -2.3)
	_g = map.terrain_height(pavement.x, pavement.y)
	_mode = M_STONE
	var foot := _ground_under(ring) - 0.5
	_etno_elevations(ring, foot)
	_frustum(ring, _g + ETNO_EAVE, _ring_out(ring, -1.4), _g + ETNO_DECK, ETNO_ROOF, ETNO_ROOF)
	kit_ledge_ring(ring, _g + ETNO_EAVE - 0.24, 0.38, Color("#c1b8ad"), 0.24)
	kit_cornice_ring(ring, _g + 19.66, ETNO_STONE.lerp(ETNO_WALL, 0.65), 0.34, 0.48)
	kit_ledge_ring(ring, _g + 0.94, 0.18, ETNO_PLINTH, 0.20)
	_collide(ring)
	for i in range(2, 4):
		var low := kit_ccw(_simplify(zone[i], 0.7))
		# The two low roofs touch along a mapped seam at different heights.
		low = _ring_out(low, -0.06)
		var roof_y := _g + (11.0 if i == 2 else 6.8)
		var wall := Color("#ad9281") if i == 2 else Color("#6d737c")
		_prism(low, minf(foot, _ground_under(low) - 0.45), roof_y, wall, ETNO_ROOF.darkened(0.13))
		_etno_court_infill(low, i == 2, wall)
		_collide(low)
	_etno_roofs()


## Long banks of rooflights and smaller housings sit behind the street parapet.
func _etno_roofs() -> void:
	kit_front(ETNO_CORNER, ETNO_WEST)
	var deck := _g + ETNO_DECK
	var zinc := Color("#b1b5b3")
	for strip: Rect2 in ETNO_ROOF_LIGHTS:
		var c := strip.get_center()
		_lbox(c.x, -c.y, strip.size.x * 0.5, strip.size.y * 0.5, deck - 0.04, deck + 0.58, zinc,
				M_STONE, ETNO_ROOF.darkened(0.10))
		var along := strip.size.x > strip.size.y
		for j in [-1, 0, 1]:
			var u := c.x + (float(j) * strip.size.x * 0.24 if along else 0.0)
			var v := -c.y + (float(j) * strip.size.y * 0.24 if not along else 0.0)
			_cap(_rect(u, v, strip.size.x * (0.109 if along else 0.41),
					strip.size.y * (0.41 if along else 0.109)), deck + 0.62, Color("#62757e"))
	for i in ETNO_ROOF_PLANT.size():
		var block: Rect2 = ETNO_ROOF_PLANT[i]
		var c := block.get_center()
		_lbox(c.x, -c.y, block.size.x * 0.5, block.size.y * 0.5, deck - 0.05,
				deck + (1.4 if i % 3 == 0 else 0.9), zinc)
	_lbox(42.0, -25.3, 5.7, 3.4, _g + 10.95, _g + 12.4, zinc)
	_lbox(42.0, -31.2, 3.7, 1.2, _g + 10.95, _g + 12.1, zinc)
	_lbox(43.0, -10.8, 24.6, 0.40, deck - 0.03, deck + 0.48, zinc)
	_lbox(75.5, -27.0, 0.5, 10.4, deck - 0.03, deck + 0.43, zinc)
	_lbox(10.45, -28.4, 0.4, 7.1, deck - 0.03, deck + 0.44, zinc)


## The two long edges that meet at Mazowiecka carry the ceremonial fronts.
func _etno_elevations(ring: PackedVector2Array, foot: float) -> void:
	var west := (ETNO_WEST - ETNO_CORNER).normalized()
	var inland := Vector2(west.y, -west.x)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var mid := (a + b) * 0.5 - ETNO_CORNER
		var u := mid.dot(west)
		var at_corner := minf(a.distance_to(ETNO_CORNER), b.distance_to(ETNO_CORNER)) < 1.0
		var street := at_corner and width > 40.0
		var court := not street and mid.dot(inland) > 11.0 and u > 13.0 and u < 72.0
		var plaster := ETNO_WALL
		if court and out.dot(inland) < 0.72:
			plaster = Color("#cfab8c")
		_wall(a, b, foot, _g + 1.10, out, ETNO_PLINTH)
		_wall(a, b, _g + 1.10, _g + 6.63, out, ETNO_STONE.lightened(0.11) if street else plaster)
		_wall(a, b, _g + 6.63, _g + ETNO_EAVE, out, plaster)
		if street:
			_etno_street(width, out.dot(inland) < -0.80)
		elif width > 5.0:
			_etno_secondary(width, court, plaster)


## A shared stone order frames the ground arches, tall piano nobile and small upper lights.
func _etno_street(width: float, main: bool) -> void:
	var bays := kit_rhythm(0.0, width, ETNO_KREDYTOWA if main else ETNO_MAZOWIECKA)
	var trim := ETNO_STONE.lerp(ETNO_WALL, 0.53)
	var apron := ETNO_STONE.darkened(0.22)
	var gallery := _g + ETNO_OPENINGS[1].x
	kit_flat(width * 0.5 + 0.01)
	kit_joints(0.05, width - 0.05, _g + 1.13, _g + 6.28, width, 0.52, ETNO_STONE)
	kit_ledge(0.05, width - 0.05, _g + 6.45, 0.29, trim, 0.30)
	kit_ledge(0.05, width - 0.05, _g + 14.03, 0.30, trim, 0.28)
	kit_shade(0.05, width - 0.05, _g + 19.28, 0.34, ETNO_WALL)
	kit_shade(0.05, width - 0.05, _g + 6.43, 0.23, ETNO_STONE)
	for k in range(1, bays.size()):
		var pier := (bays[k - 1] + bays[k]) * 0.5
		kit_lesenes(pier - 0.25, pier + 0.25, _g + 7.23, _g + 13.86, 1, trim)
		_kquad(pier - 0.38, pier + 0.38, _g + 13.60, _g + 13.91, 0.065, trim.lightened(0.12))
	for i in bays.size():
		var u := bays[i]
		var entrance := main and i == bays.size() / 2
		var side_door := not main and i == 0
		var blind := not main and i in ETNO_BLIND_ARCHES
		# Dressings sit in front of the rustication and lesenes.
		kit_face(0.042)
		if entrance:
			_etno_entry(u)
		elif side_door:
			kit_gateway(u, _g + 0.40, 3.85, 1.05, trim)
		elif blind:
			_arch_panel(_w(u, 0.0), _a, _b, 1.38, _g + 1.42, _g + 4.45, trim, 0.072, M_STONE)
			_arch_panel(_w(u, 0.0), _a, _b, 1.13, _g + 1.63, _g + 4.42,
					ETNO_STONE.darkened(0.14), 0.113, M_STONE)
		for floor in range(1 if entrance or side_door or blind else 0, ETNO_OPENINGS.size()):
			var opening: Vector3 = ETNO_OPENINGS[floor]
			var sill := _g + opening.x
			kit_face(0.042)
			kit_tenement_window(u, sill, opening.y, opening.z, ETNO_FRAME, trim, Head.ARCH, ETNO_GLASS, Bars.NONE)
			# A 12 cm painted bar holds together at driving resolution.
			var top := sill + opening.y * 0.66
			if floor == 2:
				top = sill + opening.y - 0.14
			else:
				_kquad(u - opening.z + 0.07, u + opening.z, top - 0.06, top + 0.06, 0.188, ETNO_FRAME)
				top -= 0.06
			kit_face(0.158)
			kit_lesenes(u - 0.06, u + 0.06, sill, top, 1, ETNO_FRAME, 0.12)
		_kquad(u - 1.03, u + 1.03, _g + 18.08, _g + 18.26, 0.097, trim)
		if main and not entrance:
			_kquad(u - 1.01, u + 1.01, gallery - 0.76, gallery - 0.26, 0.084, apron)
			for j in [-1, 0, 1]:
				var baluster := u + float(j) * 0.42
				_kquad(baluster - 0.07, baluster + 0.07, gallery - 0.76, gallery - 0.28, 0.115, trim)
		kit_face(0.0)


## Two columns support the central stone balcony over the stepped Kredytowa entry.
func _etno_entry(u: float) -> void:
	var entry_grade: Vector2 = _w(u, 1.5)
	var y := minf(_g, map.terrain_height(entry_grade.x, entry_grade.y))
	kit_gateway(u, _g + 0.76, 3.64, 1.28, ETNO_STONE.lightened(0.13))
	_arch_panel(_w(u, 0.0), _a, _b, 1.10, _g + 4.15, _g + 4.43,
			Color("#8798a0"), 0.144, M_PAVILION)
	_kquad(u - 1.06, u + 1.06, _g + 4.20, _g + 4.30, 0.173, Color("#5f4b3c"))
	for step in 4:
		var run := 1.62 - float(step) * 0.27
		var top := lerpf(y, _g + 0.79, float(step + 1) / 4.0)
		var bottom := lerpf(y, _g + 0.79, float(step) / 4.0) - 0.025
		_kbox(u - 1.68, u + 1.68, -0.04, run, bottom, top, ETNO_PLINTH)
	for du in [-1.95, 1.95]:
		kit_column(u + du, 0.50, _g + 0.12, _g + 6.40, ETNO_STONE.lightened(0.14), 0.36, Order.CORINTHIAN)
	_kbox(u - 2.60, u + 2.60, -0.03, 1.04, _g + 6.29, _g + 6.94, ETNO_STONE)
	kit_face(-0.04)
	kit_balcony_run(u - 2.57, u + 2.57, _g + 7.12, Rail.SOLID, ETNO_STONE.darkened(0.20),
			ETNO_STONE.lightened(0.17), 1.08)
	for i in range(-8, 9):
		var baluster := u + float(i) * 0.266
		_kquad(baluster - 0.055, baluster + 0.055, _g + 7.15, _g + 8.02, 1.081, ETNO_WALL)
	kit_face(0.042)


## Keep the service drive dressed and the court glazing light in geometry.
func _etno_secondary(width: float, court: bool, plaster: Color) -> void:
	var count := maxi(1, roundi(width / (3.85 if court else 4.25)))
	var bays: Array = []
	kit_flat(width + 1.0)
	for i in count:
		bays.append(width * (float(i) + 0.5) / count)
	if court:
		kit_panes(bays, [_g + 2.1, _g + 8.5], 1.60, 2.96, ETNO_GLASS)
		kit_panes(bays, [_g + 15.4], 1.17, 2.3, ETNO_GLASS)
		kit_ledge(0.1, width - 0.1, _g + 7.76, 0.13, plaster.darkened(0.17), 0.16)
	else:
		for u: float in bays:
			kit_casement(u, _g + 1.95, 2.63, 0.88, ETNO_FRAME, ETNO_GLASS, Bars.MULLION, false, ETNO_STONE)
			kit_casement(u, _g + 8.46, 3.12, 0.88, ETNO_FRAME, ETNO_GLASS, Bars.CROSS, false, ETNO_STONE)
			kit_casement(u, _g + 15.27, 2.23, 0.64, ETNO_FRAME, ETNO_GLASS, Bars.MULLION, false, ETNO_STONE)


## The two new courtyard ranges show utilitarian windows and a dark glazed pavilion.
func _etno_court_infill(ring: PackedVector2Array, tall: bool, wall: Color) -> void:
	for k in ring.size():
		var a := ring[k]
		var b := ring[(k + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if width < 8.0 or out.y < -0.10:
			continue
		if tall:
			var bays: Array = []
			var count := maxi(1, roundi(width / 3.2))
			for i in count:
				bays.append(width * (float(i) + 0.5) / count)
			kit_panes(bays, [_g + 2.05, _g + 6.58], 1.36, 1.9, ETNO_GLASS)
		else:
			kit_curtain(0.2, width - 0.2, _g + 0.85, _g + 6.25, 2.65, 2.7,
					ETNO_GLASS.darkened(0.14), wall, Color("#a4a8a8"))


# --- Muzeum Narodowe (the landmarks loop; a real model since the museum and Plac loop) ----------

## The OSM selection and the west approach datum are also used by the city and its tools.
const MUZEUM := Vector2(24.0, 251.0)
const MUZEUM_DOOR := Vector2(-2.95, 276.7)
const MUZEUM_AXIS := Vector2(0.957659, -0.287897)
const MUZEUM_TANK := Vector2(151.0, 210.0)
const MUZEUM_GUN := Vector2(156.0, 223.0)
const MUZEUM_YARD_DIR := Vector2(-0.276, -0.961)
const MUZEUM_ROOF := Color("#575b62")
const MUZEUM_PIERS := Color("#e6ddc6")
const MUZEUM_PLINTH := Color("#b5ac97")
const MUZEUM_GLASS := Color("#3d444c")
const MUZEUM_FRAME := Color("#49423d")
const MUZEUM_IRON := Color("#1d1e21")
const MUZEUM_POLE := Color("#e8e8e4")
const MUZEUM_BANNER := Color("#3a4496")
const MUZEUM_LANTERN := Color("#8cabb7")
const MUZEUM_RIB := Color("#c4d5d6")
const MUZEUM_CURB := Color("#383b42")
const ARMY_OLIVE := Color("#5a6141")
const ARMY_TRACK := Color("#2f302b")
const ARMY_PAD := Color("#9a968d")

const MUZEUM_WEST := Rect2(-37.2, -62.8, 16.8, 79.6)
const MUZEUM_INNER_W := Rect2(25.8, -63.0, 16.6, 79.8)
const MUZEUM_INNER_E := Rect2(77.2, -63.0, 16.8, 79.8)
const MUZEUM_EAST := Rect2(138.6, -62.8, 17.8, 79.6)
const MUZEUM_GARDEN_BACK := Rect2(-20.4, 0.0, 46.2, 16.8)
const MUZEUM_ENTRY_BACK := Rect2(42.4, -11.4, 34.8, 28.2)
const MUZEUM_ARMY_BACK := Rect2(94.0, -0.9, 44.6, 17.7)
const MUZEUM_ARMY_LINK := Rect2(94.0, -62.8, 44.6, 10.1)
const MUZEUM_PAVILION := Rect2(40.6, 16.8, 37.8, 15.7)

const MUZEUM_OUTER_EAVE := 17.0
const MUZEUM_INNER_EAVE := 18.2
const MUZEUM_LINK_EAVE := 5.4
const MUZEUM_PARK_EAVE := 21.0

enum MuseumFront { GALLERY, WEST, BLIND, INNER, ENTRY, PARK, ARMY, LINK, COURT, REAR }

var _muzeum_lantern_glass := false


func _find_muzeum() -> void:
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 20 or float(bld["h"]) < 10.0 or not _box_of([q]).has_point(MUZEUM):
			continue
		if Geometry2D.is_point_in_polygon(MUZEUM, q):
			# The main gaps in the hull cover the LoD2 centroid. Small notches at the park edge
			# contain independent service buildings, so leave those to the city.
			var ring := _simplify(q, 1.0)
			var zone: Array = [q]
			for court in Geometry2D.clip_polygons(Geometry2D.convex_hull(ring), ring):
				if absf(_area(court)) > 1000.0:
					zone.append(court)
			_add_site("muzeum", zone)
			var site: Dictionary = sites[-1]
			var box: Rect2 = site["box"]
			box = box.grow(1.0)
			for exhibit in [MUZEUM_TANK, MUZEUM_GUN]:
				box = box.merge(Rect2(exhibit - Vector2(5.0, 5.0), Vector2(10.0, 10.0)))
			site["box"] = box
			return


func _muzeum_at(u: float, v: float) -> Vector2:
	return MUZEUM_DOOR + MUZEUM_AXIS * u + Vector2(-MUZEUM_AXIS.y, MUZEUM_AXIS.x) * v


## Four ranges perpendicular to Aleje, three open courts and an articulated rear cross range.
func _build_muzeum(_site: Dictionary) -> void:
	var datum := _muzeum_at(60.0, -19.0)
	var grade: float = map.terrain_height(datum.x, datum.y)
	var outer := grade + MUZEUM_OUTER_EAVE
	var inner := grade + MUZEUM_INNER_EAVE
	var link := grade + MUZEUM_LINK_EAVE
	var park := grade + MUZEUM_PARK_EAVE
	_o = MUZEUM_DOOR
	_a = MUZEUM_AXIS
	_b = Vector2(-_a.y, _a.x)
	_g = grade
	_mode = M_STONE
	# Night photos (2019, 2020): the stone is washed from the ground. The colour changes with the
	# occasion, so the game keeps the everyday warm one.
	kit_flood(FLOOD_SOFT)
	# A thin overhanging eave and a shallow shoulder pick out each range from above.
	for area: Rect2 in [MUZEUM_WEST, MUZEUM_EAST]:
		_muzeum_cap(area, outer, 0.48, MUZEUM_ROOF)
	for area: Rect2 in [MUZEUM_GARDEN_BACK, MUZEUM_ARMY_BACK]:
		_muzeum_cap(area, outer - 0.09, 0.48, MUZEUM_ROOF)
	for area: Rect2 in [MUZEUM_INNER_W, MUZEUM_INNER_E]:
		_muzeum_cap(area, inner, 0.36, MUZEUM_ROOF.lightened(0.10))
	_muzeum_cap(MUZEUM_ENTRY_BACK, inner - 0.09, 0.36, MUZEUM_ROOF.lightened(0.10))
	_muzeum_cap(MUZEUM_ARMY_LINK, link, 0.24, MUZEUM_ROOF)
	_muzeum_cap(MUZEUM_PAVILION, park, 0.95, MUZEUM_ROOF.darkened(0.16))
	_muzeum_roof(outer + 0.48, inner + 0.36)
	_muzeum_sign(_lrect(MUZEUM_WEST), outer + 0.55)
	_collide(_lpoly([[-37.2, -62.8], [-20.4, -62.8], [-20.4, 0.0], [25.8, 0.0],
		[25.8, -63.0], [42.4, -63.0], [42.4, -11.4], [77.2, -11.4], [77.2, -63.0],
		[156.4, -62.8], [156.4, 16.8], [78.4, 16.8], [78.4, 32.5], [40.6, 32.5],
		[40.6, 16.8], [-37.2, 16.8]]))
	_collide(_lrect(Rect2(94.0, -52.7, 44.6, 51.8)))

	# Exposed walls. Each directed edge puts the court or street on its outward side.
	var fronts := [
		[Vector4(-37.2, -62.8, -37.2, 16.8), outer, 20, MuseumFront.WEST],
		[Vector4(-20.4, -62.8, -37.2, -62.8), outer, 4, MuseumFront.GALLERY],
		[Vector4(-20.4, 0.0, -20.4, -62.8), outer, 15, MuseumFront.COURT],
		[Vector4(25.8, 0.0, -20.4, 0.0), outer - 0.09, 11, MuseumFront.COURT],
		[Vector4(25.8, -63.0, 25.8, 0.0), inner, 15, MuseumFront.COURT],
		[Vector4(42.4, -63.0, 25.8, -63.0), inner, 4, MuseumFront.BLIND],
		[Vector4(42.4, -11.4, 42.4, -63.0), inner, 13, MuseumFront.INNER],
		[Vector4(77.2, -11.4, 42.4, -11.4), inner - 0.09, 9, MuseumFront.ENTRY],
		[Vector4(77.2, -63.0, 77.2, -11.4), inner, 13, MuseumFront.INNER],
		[Vector4(94.0, -63.0, 77.2, -63.0), inner, 4, MuseumFront.BLIND],
		[Vector4(94.0, -0.9, 94.0, -63.0), inner, 15, MuseumFront.COURT],
		[Vector4(138.6, -0.9, 94.0, -0.9), outer - 0.09, 11, MuseumFront.COURT],
		[Vector4(138.6, -62.8, 138.6, -0.9), outer, 15, MuseumFront.COURT],
		[Vector4(138.6, -62.8, 94.0, -62.8), link, 11, MuseumFront.LINK],
		[Vector4(94.0, -52.7, 138.6, -52.7), link, 11, MuseumFront.LINK],
		[Vector4(156.4, -62.8, 138.6, -62.8), outer, 4, MuseumFront.GALLERY],
		[Vector4(156.4, 16.8, 156.4, -62.8), outer, 19, MuseumFront.ARMY],
		[Vector4(-37.2, 16.8, 40.6, 16.8), outer - 0.09, 19, MuseumFront.REAR],
		[Vector4(78.4, 16.8, 156.4, 16.8), outer - 0.09, 19, MuseumFront.REAR],
		[Vector4(40.6, 16.8, 40.6, 32.5), park, 4, MuseumFront.PARK],
		[Vector4(40.6, 32.5, 78.4, 32.5), park, 9, MuseumFront.PARK],
		[Vector4(78.4, 32.5, 78.4, 16.8), park, 4, MuseumFront.PARK],
	]
	for front in fronts:
		_muzeum_front(front[0], front[1], front[2], front[3])
	# The step above the cross range is visible at the north of the taller park pavilion.
	_wall(_muzeum_at(78.4, 16.8), _muzeum_at(40.6, 16.8), inner - 0.1, park,
			-Vector2(-MUZEUM_AXIS.y, MUZEUM_AXIS.x), MUZEUM_STONE)

	_o = _muzeum_at(59.8, 0.0)
	_a = MUZEUM_AXIS
	_b = Vector2(-_a.y, _a.x)
	_muzeum_court_paving()
	for i in 3:
		_lbox(0.0, -12.6 - i * 0.64, 9.1, 1.3 if i == 0 else 0.32, grade - 0.65,
				grade + 0.66 - i * 0.21, MUZEUM_PLINTH, M_STONE, MUZEUM_PLINTH)
	_flood = false  # the forecourt's gate, the tank and the gun stay unlit
	_muzeum_forecourt()
	_tank(MUZEUM_TANK, MUZEUM_YARD_DIR)
	_field_gun(MUZEUM_GUN, MUZEUM_YARD_DIR.rotated(-0.5))


## Two terracotta runs frame the mapped pool and the centre aisle in Lorentz Court.
func _muzeum_court_paving() -> void:
	_mode = M_STONE
	for u: float in [-10.8, 10.8]:
		for i in 6:
			var ring := _rect(u, -54.0 + i * 5.0, 3.65, 2.5)
			var points: Array[Vector3] = []
			for p in ring:
				points.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.065, p.y))
			_quad(points[0], points[1], points[2], points[3], Vector3.UP, Color("#a66f5c"))


func _muzeum_cap(area: Rect2, eave: float, rise: float, colour: Color) -> void:
	var rim := _lrect(area, 0.34)
	_prism(rim, eave - 0.43, eave, MUZEUM_PIERS, Color.TRANSPARENT, M_STONE)
	_frustum(rim, eave, _lrect(area, -2.15), eave + rise, colour, colour.lightened(0.05))


func _muzeum_roof(outer: float, inner: float) -> void:
	# The long sides and the transverse return share a low U-shaped glazed ridge.
	var path := PackedVector2Array([_w(37.0, -58.4), _w(37.0, -7.3), _w(82.6, -7.3), _w(82.6, -58.4)])
	for u: float in [34.1, 85.5]:
		_lbox(u, -58.1, 6.15, 4.44, inner - 0.18, inner + 0.35, MUZEUM_CURB)
	for u: float in [34.1, 39.9, 79.7, 85.5]:
		_lbox(u, -30.6, 0.22, 23.1, inner - 0.04, inner + 0.07, MUZEUM_CURB)
	_muzeum_lantern_glass = true
	kit_rooflight(path, inner + 0.08, 2.8, 3.3, 1.13, MUZEUM_LANTERN, MUZEUM_RIB)
	for u: float in [34.1, 85.5]:
		kit_rooflight(PackedVector2Array([_w(u - 5.9, -58.1), _w(u + 5.9, -58.1)]),
				inner + 0.35, 4.25, 5.2, 0.90, MUZEUM_LANTERN, MUZEUM_RIB)
	_muzeum_lantern_glass = false
	# Smaller ridge lights and the staggered service housings behind the main glass return.
	for u: float in [33.4, 82.9]:
		kit_rooflight(PackedVector2Array([_w(u - 4.2, 9.8), _w(u + 4.2, 9.8)]),
				inner + 0.02, 2.9, 1.75, 1.0, MUZEUM_LANTERN, MUZEUM_RIB)
	kit_rooflight(PackedVector2Array([_w(49.8, 8.2), _w(64.0, 8.2)]),
			inner + 0.02, 1.8, 1.27, 1.05, MUZEUM_LANTERN, MUZEUM_RIB)
	_lbox(69.5, 4.4, 3.8, 2.4, inner - 0.06, inner + 2.7, MUZEUM_PLINTH, M_STONE, MUZEUM_ROOF)
	_lbox(73.0, 9.6, 2.5, 1.35, inner - 0.05, inner + 1.35, MUZEUM_PLINTH)
	_lbox(54.0, 12.5, 6.4, 1.05, inner - 0.05, inner + 0.83, MUZEUM_PLINTH)
	_lbox(-28.6, 4.5, 5.1, 2.15, outer - 0.06, outer + 1.2, MUZEUM_PLINTH, M_STONE, MUZEUM_ROOF.lightened(0.24))
	_lbox(145.8, 9.0, 2.1, 1.6, outer - 0.07, outer + 0.8, MUZEUM_PLINTH)
	for row: Vector3 in [Vector3(-28.6, -43.0, 5), Vector3(148.8, -44.0, 6), Vector3(98.0, 9.0, 5)]:
		for i in int(row.z):
			var p := Vector2(row.x, row.y) + (Vector2(7.0, 0.0) if row.x > 0.0 and row.x < 130.0 else Vector2(0.0, 7.1)) * i
			_lbox(p.x, p.y, 0.62, 0.46, outer - 0.04, outer + 0.42, MUZEUM_PLINTH)


## The gallery-roof code draws diamonds. Use plain roof glass on the two fingers,
## while the transverse return over the court keeps the kit's gallery finish.
func _tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color, ua: Vector2, ub: Vector2, uc: Vector2,
		top: float, roof := true) -> void:
	var mode := _mode
	if _muzeum_lantern_glass and mode == M_GLASS_ROOF + 0.75:
		var u := (Vector2(a.x + b.x + c.x, a.z + b.z + c.z) / 3.0 - _o).dot(_a)
		if u < MUZEUM_INNER_W.end.x or u > MUZEUM_INNER_E.position.x:
			_mode = M_GLASS
	super._tri(a, b, c, n, col, ua, ub, uc, top, roof)
	_mode = mode


func _muzeum_front(edge: Vector4, eave: float, bays: int, kind: MuseumFront) -> void:
	var a := _muzeum_at(edge.x, edge.y)
	var b := _muzeum_at(edge.z, edge.w)
	var wide := kit_front(a, b)
	kit_flat(0.0)  # Profile: public_dark
	kit_night("public_dark")
	var mid := (a + b) * 0.5
	var floor_y: float = map.terrain_height(mid.x, mid.y)
	_g = floor_y
	var base := minf(floor_y, minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y)))
	_wall(a, b, base - 0.8, eave, _b, MUZEUM_STONE)
	# The roof and the other fronts supply the joins at the ends of a run.
	kit_ledge(0.10, wide - 0.10, base - 0.2, 1.1, MUZEUM_PLINTH, 0.13)
	kit_shade(0.12, wide - 0.12, eave - 0.43, 0.33, MUZEUM_STONE)
	var rhythm: Array = []
	rhythm.resize(bays)
	rhythm.fill(1.0)
	if kind == MuseumFront.ARMY:
		# The park and avenue ends have punched stacks. The long field between is largely blind.
		rhythm = [1, 1, 1, 1, -11, 1, 1, 1, 1]
	var inset := 0.44
	var cols := kit_rhythm(inset, wide - inset, rhythm)
	var pitch := (wide - 2.0 * inset) / bays
	var h := eave - floor_y
	if kind == MuseumFront.LINK:
		kit_panes(cols, [floor_y + 0.32 * h], 1.88, 0.40 * h, MUZEUM_GLASS, 0.05, false)
		return
	var piers: Array[float] = []
	if kind == MuseumFront.ARMY:
		piers = [inset + pitch * 4, wide - inset - pitch * 4]
	else:
		for i in bays + 1:
			piers.append(clampf(inset + i * pitch, 0.67, wide - 0.67))
	var deep := kind == MuseumFront.ENTRY or kind == MuseumFront.PARK
	var depth := 1.12 if deep else (0.54 if kind == MuseumFront.BLIND or kind == MuseumFront.INNER else 0.28)
	kit_pier_slots(piers, base + 0.82, eave - 0.51, 0.88 if deep else 0.65, depth, MUZEUM_PIERS, depth > 0.34)
	match kind:
		MuseumFront.BLIND:
			kit_panes(cols, [eave - 2.25], 0.40, 0.46, MUZEUM_GLASS, 0.045, false)
		MuseumFront.INNER:
			for i in cols.size():
				kit_casement(cols[i], floor_y + 0.14 * h, 0.26 * h, 0.56, MUZEUM_FRAME, MUZEUM_GLASS,
						Bars.MULLION, false, Color.TRANSPARENT, i % 4 == 1)
			kit_panes(cols, [eave - 2.0], 0.38, 0.39, MUZEUM_GLASS, 0.045, false)
		MuseumFront.COURT, MuseumFront.REAR, MuseumFront.ARMY:
			kit_panes(cols, [floor_y + 0.14 * h, floor_y + 0.40 * h, floor_y + 0.67 * h],
					1.56, 0.16 * h, MUZEUM_GLASS, 0.055, false)
			if kind == MuseumFront.ARMY:
				kit_panes(_spread(19.0, wide - 19.0, 10), [eave - 3.15], 0.57, 1.0, MUZEUM_GLASS, 0.06, false)
		MuseumFront.ENTRY:
			for i in cols.size():
				var u: float = cols[i]
				if i >= 3 and i <= 5:
					kit_face(0.07)
					kit_lobby(u - 0.96, u + 0.96, 0.29 * h, Color("#655043"))
					kit_face(0.0)
				else:
					kit_casement(u, floor_y + 0.10 * h, 0.19 * h, 0.69, MUZEUM_FRAME, MUZEUM_GLASS, Bars.MULLION, false)
			kit_casements(cols, [floor_y + 0.51 * h], 0.26 * h, 0.79, MUZEUM_FRAME, MUZEUM_GLASS, Bars.CROSS, false)
		MuseumFront.PARK:
			kit_casements(cols, [floor_y + 0.22 * h], 0.59 * h, 0.90, MUZEUM_FRAME, MUZEUM_GLASS, Bars.MULLION, false)
		_:
			var west := kind == MuseumFront.WEST
			var bars := Bars.CROSS if west else Bars.MULLION
			kit_casements(cols, [floor_y + 0.40 * h, floor_y + 0.67 * h],
					0.16 * h, 0.78, MUZEUM_FRAME, MUZEUM_GLASS, bars, false)
			for i in cols.size():
				if west and i in [9, 10]:
					kit_door(cols[i], floor_y, 0.26 * h, 1.05, MUZEUM_PLINTH, MUZEUM_FRAME, true)
				else:
					kit_casement(cols[i], floor_y + 0.14 * h, 0.16 * h, 0.78, MUZEUM_FRAME, MUZEUM_GLASS,
							bars, false, Color.TRANSPARENT, i % 4 == 1)


## The museum's lit roof sign (F's night photos from Rondo de Gaulle'a, 2026-11-26 and 2026-12-15;
## Street View and the 3D Tiles render agree): built white letters on the west wing's roof, set back
## from its parapet over the north end of the front that faces the rondo, so they read from the Palm
## down Al. Jerozolimskie: the wave mark (the museum's logo kept as a plain stylised zigzag wave, not
## the real mark) and MUZEUM NARODOWE in serif capitals (the institution's own name, like
## Filharmonia Narodowa's). By day the white letters are hard to see against the sky (F's day photo
## of 2026-12-14 showed only the mark), at night they glow (M_LAMP). Dark steel rail and posts.
const MUZEUM_SIGN_FROM := Vector2(-213.9, 238.5)  # the Palm: the sign faces it
const MUZEUM_SIGN_CAP := 1.65      # the letters' cap height (photo: a third of a window bay's pitch)
const MUZEUM_SIGN_START := 7.0     # from the front's north corner to the wave's left edge
const MUZEUM_SIGN_BACK := 1.4      # behind the parapet's face
const MUZEUM_SIGN_LIFT := 0.45     # the letters' foot over the parapet's top
const MUZEUM_SIGN_WHITE := Color("#f4f6f8")
const MUZEUM_SIGN_STEEL := Color("#2c2e31")


func _muzeum_sign(ring: PackedVector2Array, top: float) -> void:
	# The longest straight front facing the Palm.
	var best := -1.0
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var out := Vector2.ZERO
	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		var o := _out(ring, p, q)
		var facing := o.dot((MUZEUM_SIGN_FROM - (p + q) * 0.5).normalized())
		var score := p.distance_to(q) * facing
		if facing > 0.5 and score > best:
			best = score
			a = p
			b = q
			out = o
	if best < 30.0:
		return
	# Read left to right from outside: start at the end that is on the left seen from the Palm.
	var right := Vector2(out.y, -out.x)  # the viewer's right, facing -out
	if (b - a).dot(right) < 0.0:
		var t := a
		a = b
		b = t
	right = (b - a).normalized()
	var r3 := Vector3(right.x, 0.0, right.y)
	var h := MUZEUM_SIGN_CAP
	var foot := top + MUZEUM_SIGN_LIFT
	var base := a + right * MUZEUM_SIGN_START - out * MUZEUM_SIGN_BACK
	var o3 := Vector3(base.x, foot, base.y)
	# The wave: a zigzag of four peaks drawn twice, one line inside the other (an outline, as the
	# real mark is), 1.7 caps high and 2.6 wide.
	var wave_w := 2.6 * h
	var wave_h := 1.7 * h
	# Each stroke a little deeper than the last (their front faces must not share a plane).
	var depth := Vector3(out.x, 0.0, out.y) * -0.035
	for inset: float in [0.0, 0.17]:
		var prev := Vector3.ZERO
		for k in 9:
			var x := inset * h + float(k) / 8.0 * (wave_w - 2.0 * inset * h)
			var y := (wave_h - inset * h) if k % 2 == 0 else inset * h
			var pt := o3 + r3 * x + Vector3.UP * (y - 0.05 * h)
			if k > 0:
				var nudge := depth * float(k % 2) + depth * (2.0 if inset > 0.0 else 0.0)
				_beam(prev + nudge, pt + nudge, h * 0.09, MUZEUM_SIGN_WHITE, false, M_LAMP)
			prev = pt
	var word_at := o3 + r3 * (wave_w + 0.9 * h) + Vector3.UP * 0.2 * h
	var length := wave_w + 0.9 * h + _serif_word("MUZEUM NARODOWE", word_at, r3, h, MUZEUM_SIGN_WHITE)
	# The steel: a rail under the letters and one behind them, on posts every 3 m down to the roof.
	var back := -out * 0.35
	for y: float in [foot - 0.1, foot + 0.9 * h]:
		var p0 := base + back
		var p1 := base + back + right * length
		_beam(Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), 0.12, MUZEUM_SIGN_STEEL, false)
	var n := ceili(length / 3.0)
	for k in n + 1:
		var p := base + back + right * length * float(k) / n
		# Thinner than the rails, so no post face lies in a rail's face (z-fighting).
		_beam(Vector3(p.x, top - 1.0, p.y), Vector3(p.x, foot + 0.9 * h + 0.06, p.y), 0.09, MUZEUM_SIGN_STEEL, false)


## Lorentz court's existing open iron gates and six blue banners, in the entrance frame.
func _muzeum_forecourt() -> void:
	var vf := -62.7
	var u0 := -17.2
	var u1 := 17.2
	var gate := 3.6
	var u := u0
	var fence := MUZEUM_IRON
	var keep := _mode
	while u <= u1 + 0.01:
		if absf(u - 1.35) > gate:
			var gy: float = map.terrain_height(_w(u, vf).x, _w(u, vf).y)
			_lbox(u, vf, 0.07, 0.07, gy - 0.1, gy + 2.2, fence, M_STONE, fence)
			if int(round((u - u0) / 1.2)) % 5 == 0:
				_lbox(u, vf, 0.16, 0.16, gy - 0.1, gy + 2.5, fence, M_STONE, fence)
		u += 1.2
	for seg in [Vector2(u0, 1.35 - gate), Vector2(1.35 + gate, u1)]:
		var p0 := _w(seg.x, vf)
		var p1 := _w(seg.y, vf)
		var y0: float = map.terrain_height(p0.x, p0.y)
		var y1: float = map.terrain_height(p1.x, p1.y)
		_beam(Vector3(p0.x, y0 + 2.0, p0.y), Vector3(p1.x, y1 + 2.0, p1.y), 0.08, fence)
		_beam(Vector3(p0.x, y0 + 0.4, p0.y), Vector3(p1.x, y1 + 0.4, p1.y), 0.08, fence)
		_collide(_rect((seg.x + seg.y) * 0.5, vf, (seg.y - seg.x) * 0.5, 0.15))
	# the gate's two open leaves, swung in
	for side in [-1.0, 1.0]:
		var hinge: float = 1.35 + side * gate
		var at := _w(hinge, vf)
		var g: float = map.terrain_height(at.x, at.y)
		_lbox(hinge, vf, 0.2, 0.2, g - 0.1, g + 2.6, fence, M_STONE, fence)
		_wall(_w(hinge, vf + 0.5), _w(hinge, vf + 3.0), g, g + 2.2, _w(1.0, 0.0) - _w(0.0, 0.0), fence)
		_collide(_rect(hinge, vf + 1.6, 0.15, 1.45))
	# six flagpoles in a row before the steps, a banner hung from each
	var k := 0
	for fu in [-9.0, -5.4, -1.8, 1.8, 5.4, 9.0]:
		var base := _w(fu, -23.0)
		var by: float = map.terrain_height(base.x, base.y)
		_beam(Vector3(base.x, by, base.y), Vector3(base.x, by + 11.0, base.y), 0.14, MUZEUM_POLE)
		_mode = M_STONE
		var col := MUZEUM_BANNER if k % 2 == 0 else MUZEUM_BANNER.lightened(0.12)
		_wall(_w(fu + 0.07, -23.0), _w(fu + 1.0, -23.0), by + 6.5, by + 10.6, -_b, col)
		_wall(_w(fu + 1.0, -23.0), _w(fu + 0.07, -23.0), by + 6.5, by + 10.6, _b, col)
		k += 1
	_mode = keep


## A tank on show (a hull on its tracks, an eight-sided turret, the gun), on a pad; `dir` its nose.
func _tank(c: Vector2, dir: Vector2) -> void:
	var g: float = map.terrain_height(c.x, c.y)
	_o = c
	_a = dir
	_b = Vector2(-dir.y, dir.x)
	_lbox(0.0, 0.0, 4.0, 2.4, g - 0.3, g + 0.15, ARMY_PAD, M_STONE, ARMY_PAD)
	for v in [-1.45, 1.45]:
		_lbox(0.0, v, 3.4, 0.4, g + 0.15, g + 1.1, ARMY_TRACK, M_STONE, ARMY_TRACK)
	_lbox(-0.1, 0.0, 3.1, 1.1, g + 0.5, g + 1.55, ARMY_OLIVE, M_STONE, ARMY_OLIVE.darkened(0.08))
	var turret := _circle(_w(-0.4, 0.0), 1.15, 8)
	_prism(turret, g + 1.55, g + 2.3, ARMY_OLIVE.lightened(0.04), ARMY_OLIVE, M_STONE, M_STONE)
	var muzzle := _w(4.3, 0.0)
	var root := _w(0.6, 0.0)
	_beam(Vector3(root.x, g + 1.9, root.y), Vector3(muzzle.x, g + 2.0, muzzle.y), 0.2, ARMY_OLIVE.darkened(0.25))
	_collide(_rect(0.0, 0.0, 3.4, 1.9))


## A field gun on show: the carriage and its shield, two wheels, the barrel raised, the split trail.
func _field_gun(c: Vector2, dir: Vector2) -> void:
	var g: float = map.terrain_height(c.x, c.y)
	_o = c
	_a = dir
	_b = Vector2(-dir.y, dir.x)
	_lbox(-0.6, 0.0, 3.0, 1.7, g - 0.3, g + 0.15, ARMY_PAD, M_STONE, ARMY_PAD)
	_lbox(0.0, 0.0, 0.7, 0.6, g + 0.6, g + 1.1, ARMY_OLIVE, M_STONE, ARMY_OLIVE)
	_lbox(0.45, 0.0, 0.06, 0.95, g + 0.7, g + 1.9, ARMY_OLIVE.darkened(0.1), M_STONE, ARMY_OLIVE)
	for v in [-0.95, 0.95]:
		_lbox(0.0, v, 0.6, 0.1, g + 0.15, g + 1.35, ARMY_TRACK, M_STONE, ARMY_TRACK)
	var root := _w(0.2, 0.0)
	var muzzle := _w(3.4, 0.0)
	_beam(Vector3(root.x, g + 1.05, root.y), Vector3(muzzle.x, g + 2.0, muzzle.y), 0.17, ARMY_OLIVE.darkened(0.25))
	for v in [-1.0, 1.0]:
		var p0 := _w(-0.4, v * 0.3)
		var p1 := _w(-3.2, v * 1.0)
		_beam(Vector3(p0.x, g + 0.75, p0.y), Vector3(p1.x, g + 0.25, p1.y), 0.16, ARMY_OLIVE.darkened(0.15))


## Plac Piłsudskiego's edges: Hotel Europejski (its mapped outline) and the Tomb of the Unknown
## Soldier (built at its place, like Sigismund's Column; its zone the mapped outline, which
## drops the hundred tiny 3D parts it is mapped in).
## Hotel Europejski (Enrico Marconi, 1857-1877; restored and reopened in 2018), rebuilt from
## photos (F, 2026-11-03: the Krakowskie Przedmieście front square on, the north-east corner close
## up, two aerials; with refs/krakowskie 28-29 and the GUGiK LoD2 heights). Spec
## docs/landmarks/specs/europejski.md. Cream stone all round: a rusticated ground floor of tall
## round-arched shop windows; three floors above, the first with pedimented windows over
## balustrade panels, the second with capped windows, the third small; at each rounded corner a
## bow-front of Corinthian columns in two tiers with curved balconies and arched windows; the main
## cornice, a balustrade attic, and set back behind it the dark louvred glass roof storey with its
## rounded ends; an inner courtyard under a glass roof. The plan is the outline's four straight
## fronts (OSM) with the corners rounded at EURO_R; edge 0 is Krakowskie Przedmieście (east),
## 1 the south front, 2 Plac Piłsudskiego's side (west), 3 Ossolińskich (north).
const EURO_CORNERS := [Vector2(-615.39, -913.99), Vector2(-587.82, -854.59),
		Vector2(-673.81, -833.85), Vector2(-688.95, -895.68)]  # the fronts' lines meeting (NE, SE, SW, NW)
const EURO_R := 6.5        # the bow-fronts' radius (front photo: ~13 m pavilions on a 65 m front)
const EURO_SEGS := 5       # facets per bow (a column on every joint)
const EURO_PAV := 13.0     # each corner pavilion's reach along a front, from the corner
const EURO_BAY := 3.6      # the window bays between the pavilions (11 on Krakowskie)
const EURO_GF := 7.2       # the rusticated ground floor's top (LoD2: eaves ~20 m, roof storey ~25 m)
const EURO_T1 := 12.4      # the first floor's top: the lower column tier's entablature
const EURO_T2 := 13.4      # the second balcony, the upper tier's foot
const EURO_CORNICE := 19.4
const EURO_TOP := 20.0     # the cornice's top, the attic's foot
const EURO_ATTIC := 21.5
const EURO_ROOF := 25.0    # the roof storey's top
const EURO_COURT := 8.5    # the courtyard's glass roof
const EUROPEJSKI_WALL := Color("#eeeae0")  # photo 29 (refs/krakowskie) and F's photos
const EUROPEJSKI_BASE := Color("#e4dfd2")
const EUROPEJSKI_TRIM := Color("#f6f3ea")
const EUROPEJSKI_SHADE := Color("#cfc8b8")
const EUROPEJSKI_ROOF := Color("#4a8776")   # the roof storey: weathered teal-green copper (3D Tiles 2026-12-13; it was near-black)
const EUROPEJSKI_LEAD := Color("#8d918e")
const EUROPEJSKI_GLASS := Color("#3a3f47")
const EUROPEJSKI_SHOP := Color("#4a4036")
const EUROPEJSKI_GOLD := Color(1.0, 0.8, 0.45)
const EUROPEJSKI_WORD := "HOTEL EUROPEJSKI"
## Courtyard bounds in the orthogonal frame rooted at NW corner (EURO_CORNERS[3]), +u east along
## the north front, +v south perpendicular to it (3D Tiles europejski_top.png 2026-12-11).
const EURO_COURT_U0 := 16.0   # west inner wall (16 m inside Plac Piłsudskiego front)
const EURO_COURT_U1 := 58.0   # east inner wall (~17 m inside NE, ~29 m inside SE)
const EURO_COURT_V0 := 16.0   # north inner wall (16 m inside Ossolińskich front)
const EURO_COURT_V1 := 48.0   # south inner wall (~16 m inside south front)
const EURO_COURT_R := 3.5     # rounded inner corner radius
const EURO_COURT_SEGS := 3    # facets per rounded inner corner
const EURO_ROOF_STEP := 0.7   # setback of the glazed courtyard roof storey from the stone court wall
const EUROPEJSKI_COURT_DECK := Color("#545b60")     # dark slate-grey courtyard terrace (3D Tiles top)
const EUROPEJSKI_ATRIUM_GLASS := Color("#334c62")   # dark blue-grey atrium skylight glass (M_GLASS_ROOF)
const EUROPEJSKI_ATRIUM_FRAME := Color("#bcc4ca")   # lighter steel frame ribs and skylight ridges
const EUROPEJSKI_COURT_CURTAIN := Color("#4e6d70")  # blue-green courtyard roof-storey curtain glass
const EUROPEJSKI_ROOF_SPANDREL := Color("#3b4e50")  # dark teal-grey spandrel band on inner roof storey
const EUROPEJSKI_MULLION := Color("#9ab0aa")        # pale metallic mullions on inner roof storey
const EUROPEJSKI_ROOF_DECK := Color("#88908e")      # pale grey-green mechanical roof deck (3D Tiles top)
const EUROPEJSKI_HVAC := Color("#b6bcbd")           # pale sheet-metal HVAC housings and ducts
const EUROPEJSKI_HVAC_TOP := Color("#4b5358")       # medium-dark cooling fan grilles on chiller rows
const EUROPEJSKI_RIM := Color("#5d7872")            # patinated green-grey inner roof-storey coping rim
## The Tomb: the middle of its arcade, the arcade's long axis (north), its piers along it.
const GROB := Vector2(-865.75, -768.7)
const GROB_AXIS := Vector2(-0.2425, -0.970)
const GROB_PIERS := [-5.55, -1.85, 1.85, 5.55]
## The two square planters on the Tomb's axis, 15 m to each side (OSM outlines; the 3D Tiles top
## view shows low dark granite frames full of clipped shrubs, about 7 m square).
const GROB_PLANTERS := [
	[Vector2(-874.2, -786.2), Vector2(-867.3, -787.9), Vector2(-865.6, -781.0), Vector2(-872.5, -779.3)],
	[Vector2(-866.9, -757.2), Vector2(-860.0, -758.8), Vector2(-858.3, -751.9), Vector2(-865.2, -750.2)],
]
const GROB_SHRUB := Color("#3f5a34")
const GROB_ROW := 2.98            # each row of piers this far from the axis
const GROB_STONE := Color("#ddd3bf")
const GROB_COPPER := Color("#6d9a9c")
const GROB_PLASTER := Color("#eceae2")
const GROB_GRANITE := Color("#7f7c78")
const GROB_BRONZE := Color("#4f4a40")
const GROB_FLAME := Color("#ffb04a")


func _find_plac() -> void:
	var euro := _landmark("Hotel Europejski")
	if euro.size() >= 3:
		_add_site("europejski", [euro])
		if not sites.is_empty() and sites[-1]["key"] == "europejski":
			sites[-1]["ring"] = _euro_ring(0.0)
			sites[-1]["raw"] = euro
	if era == 1930 or era == 2030:
		_find_saski()
		if era == 1930:
			_find_poniatowski_1930()
	else:
		var grob := _landmark("Grób Nieznanego Żołnierza")
		if grob.size() >= 3:
			var grown := Geometry2D.offset_polygon(grob, 1.0, Geometry2D.JOIN_MITER)
			var zones: Array = [grown[0] if not grown.is_empty() else grob]
			# The two planters flanking the Tomb are mapped as 2.5 m black "buildings" (drawn as
			# boxes with lit windows, F 2026-12-03); their zones hide them and _build_grob makes them.
			for ring: Array in GROB_PLANTERS:
				zones.append(Geometry2D.offset_polygon(PackedVector2Array(ring), 0.3, Geometry2D.JOIN_MITER)[0])
			_add_site("grob", zones)
	if era == 2026:
		_find_bruhl_dig()
	_find_plac2()


## The inward normal of front e (from corner e to e + 1).
func _euro_in(e: int) -> Vector2:
	var a: Vector2 = EURO_CORNERS[e % 4]
	var b: Vector2 = EURO_CORNERS[(e + 1) % 4]
	var t := (b - a).normalized()
	var n := Vector2(-t.y, t.x)
	var mid := (EURO_CORNERS[0] + EURO_CORNERS[1] + EURO_CORNERS[2] + EURO_CORNERS[3]) * 0.25
	return n if n.dot(mid - (a + b) * 0.5) > 0.0 else -n


## Front e's length, corner to corner.
func _euro_len(e: int) -> float:
	return (EURO_CORNERS[e % 4] as Vector2).distance_to(EURO_CORNERS[(e + 1) % 4])


## How far from corner i the bow meets the straight fronts (its tangent points, inset 0).
func _euro_tan(i: int) -> float:
	var c: Vector2 = EURO_CORNERS[i % 4]
	var u1 := ((EURO_CORNERS[(i + 3) % 4] as Vector2) - c).normalized()
	var u2 := ((EURO_CORNERS[(i + 1) % 4] as Vector2) - c).normalized()
	return EURO_R / tan(absf(u1.angle_to(u2)) * 0.5)


## A point on front e, u metres from its corner, moved d metres in (out when d < 0).
func _euro_pt(e: int, u: float, d: float) -> Vector2:
	var a: Vector2 = EURO_CORNERS[e % 4]
	var t := ((EURO_CORNERS[(e + 1) % 4] as Vector2) - a).normalized()
	return a + t * u + _euro_in(e) * d


## Corner i's bow at inset d: EURO_SEGS + 1 points from front i - 1's side to front i's. Every
## inset shares the bow's centre, so the rings stay concentric with the same corner count.
func _euro_arc(i: int, d: float) -> PackedVector2Array:
	var c: Vector2 = EURO_CORNERS[i % 4]
	var n1 := _euro_in(i + 3)
	var n2 := _euro_in(i)
	var u1 := ((EURO_CORNERS[(i + 3) % 4] as Vector2) - c).normalized()
	var u2 := ((EURO_CORNERS[(i + 1) % 4] as Vector2) - c).normalized()
	var half := absf(u1.angle_to(u2)) * 0.5
	var centre := c + (u1 + u2).normalized() * EURO_R / sin(half)
	var r := maxf(EURO_R - d, 0.6)
	var cd := c + (n1 + n2) * d / (1.0 + n1.dot(n2))
	var p1 := cd + u1 * r / tan(half)
	var p2 := cd + u2 * r / tan(half)
	var a1 := (p1 - centre).angle()
	var da := wrapf((p2 - centre).angle() - a1, -PI, PI)
	var out := PackedVector2Array()
	for k in EURO_SEGS + 1:
		out.append(centre + Vector2.from_angle(a1 + da * k / EURO_SEGS) * r)
	return out


## The whole plan at inset d (out when d < 0): the four bows joined by the straight fronts.
func _euro_ring(d: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in 4:
		ring.append_array(_euro_arc(i, d))
	return ring


## Corner i's pavilion as a path at inset d: from front i - 1's pavilion end round the bow to
## front i's.
func _euro_path(i: int, d: float) -> PackedVector2Array:
	var path := PackedVector2Array([_euro_pt(i + 3, _euro_len(i + 3) - EURO_PAV, d)])
	path.append_array(_euro_arc(i, d))
	path.append(_euro_pt(i, EURO_PAV, d))
	return path


## A segment's outward normal (away from the plan's middle).
func _euro_out(a: Vector2, b: Vector2) -> Vector2:
	var t := (b - a).normalized()
	var n := Vector2(t.y, -t.x)
	var mid := (EURO_CORNERS[0] + EURO_CORNERS[1] + EURO_CORNERS[2] + EURO_CORNERS[3]) * 0.25
	return n if n.dot((a + b) * 0.5 - mid) > 0.0 else -n


## A balcony along a path: the slab (front and top) `deep` out from the wall at y, and its
## balustrade near the slab's edge (a pale rail and plinth, darker between: the balusters' shade).
func _euro_balcony(i: int, y: float, deep: float) -> void:
	var wall := _euro_path(i, 0.0)
	var edge := _euro_path(i, -deep)
	var rail := _euro_path(i, -deep + 0.08)
	_mode = M_STONE
	for j in wall.size() - 1:
		var out := _euro_out(wall[j], wall[j + 1])
		var n := Vector3.UP
		_quad(Vector3(wall[j].x, y + 0.28, wall[j].y), Vector3(wall[j + 1].x, y + 0.28, wall[j + 1].y),
				Vector3(edge[j + 1].x, y + 0.28, edge[j + 1].y), Vector3(edge[j].x, y + 0.28, edge[j].y), n, EUROPEJSKI_TRIM)
		_wall(edge[j], edge[j + 1], y, y + 0.28, out, EUROPEJSKI_TRIM.darkened(0.04))
		for s: float in [1.0, -1.0]:
			_wall(rail[j], rail[j + 1], y + 0.28, y + 0.42, out * s, EUROPEJSKI_TRIM)
			_wall(rail[j], rail[j + 1], y + 0.42, y + 1.0, out * s, EUROPEJSKI_SHADE)
			_wall(rail[j], rail[j + 1], y + 1.0, y + 1.15, out * s, EUROPEJSKI_TRIM.lightened(0.04))


## A column on a plan spot: a hexagonal shaft and a flared (Corinthian) capital.
func _euro_column(p: Vector2, y0: float, y1: float, r: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(_circle(p, r, 6), y0, y1 - 0.5, EUROPEJSKI_TRIM, none, M_STONE)
	_mode = M_STONE
	_frustum(_circle(p, r, 6), y1 - 0.5, _circle(p, r * 1.7, 6), y1, EUROPEJSKI_TRIM.lightened(0.05), EUROPEJSKI_TRIM)


## A face in the current front's frame: u0..u1, y0..y1 (absolute), v out from the wall.
func _euro_face(u0: float, u1: float, y0: float, y1: float, v: float, col: Color, mode := M_STONE) -> void:
	_mode = mode
	_wall(_w(u0, v), _w(u1, v), y0, y1, _b, col, 0.0 if mode != M_GLASS else 0.75 - (u1 - u0) * 0.5)
	_mode = M_STONE


## A ledge (a sill, a window cap) in the front's frame: its face `deep` out and its top.
func _euro_ledge(u0: float, u1: float, y0: float, y1: float, deep: float, col: Color) -> void:
	_euro_face(u0, u1, y0, y1, deep, col)
	var a := _w(u0, 0.0)
	var b := _w(u1, 0.0)
	var c := _w(u1, deep)
	var d := _w(u0, deep)
	_quad(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y1, c.y), Vector3(d.x, y1, d.y), Vector3.UP, col.lightened(0.04))


## A window with its surround in the front's frame (the pane `hw` half wide).
func _euro_window(cu: float, y0: float, y1: float, hw: float) -> void:
	_euro_face(cu - hw - 0.18, cu + hw + 0.18, y0 - 0.18, y1 + 0.1, 0.04, EUROPEJSKI_TRIM)
	_euro_face(cu - hw, cu + hw, y0, y1, 0.08, EUROPEJSKI_GLASS, M_GLASS)


## A round-headed opening with its surround on a plan spot (`along` the wall, `out` from it).
func _euro_arched(at: Vector2, along: Vector2, out: Vector2, hw: float, y0: float, spring: float, glass: Color) -> void:
	_arch_panel(at, along, out, hw + 0.22, y0, spring, EUROPEJSKI_TRIM, 0.04, M_STONE)
	_arch_panel(at, along, out, hw, y0, spring, glass, 0.08, M_GLASS)
	_mode = M_STONE


func _build_europejski(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", site["ring"])
	var ring := _euro_ring(0.0)
	_g = _ground_under(raw)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# Bows first: their columns, windows and balconies stand off the walls drawn after them.
	for i in 4:
		var arc := _euro_arc(i, 0.0)
		var cols := _euro_arc(i, -0.55)
		for k in arc.size():
			_euro_column(cols[k], g + EURO_GF + 1.15, g + EURO_T1, 0.32)
			_euro_column(cols[k], g + EURO_T2 + 1.15, g + EURO_CORNICE, 0.34)
		for k in arc.size() - 1:
			var mid := (arc[k] + arc[k + 1]) * 0.5
			var along := (arc[k + 1] - arc[k]).normalized()
			var out := _euro_out(arc[k], arc[k + 1])
			_euro_arched(mid, along, out, 0.5, g + EURO_GF + 1.4, g + EURO_T1 - 1.6, EUROPEJSKI_GLASS)
			_euro_arched(mid, along, out, 0.5, g + EURO_T2 + 1.4, g + EURO_CORNICE - 3.2, EUROPEJSKI_GLASS)
			if k == EURO_SEGS / 2:
				_euro_arched(mid, along, out, 0.75, g + 0.3, g + 4.4, EUROPEJSKI_SHOP)
		_euro_balcony(i, g + EURO_GF, 1.0)
		_euro_balcony(i, g + EURO_T1 + 0.05, 0.8)
	# The fronts, each in its own frame: u from its corner, +v out of the wall.
	for e in 4:
		var length := _euro_len(e)
		_o = EURO_CORNERS[e]
		_a = ((EURO_CORNERS[(e + 1) % 4] as Vector2) - _o).normalized()
		_b = -_euro_in(e)
		# the pavilions' straight parts: paired columns at the inner end, an arched window per storey
		for end in 2:
			var t := _euro_tan(e if end == 0 else e + 1)
			var s := 1.0 if end == 0 else -1.0
			var u0 := 0.0 if end == 0 else length
			var inner := u0 + s * EURO_PAV
			for du: float in [0.6, 1.5]:
				var p := _w(inner - s * du, 0.55)
				_euro_column(p, g + EURO_GF + 1.15, g + EURO_T1, 0.32)
				_euro_column(p, g + EURO_T2 + 1.15, g + EURO_CORNICE, 0.34)
			var cw := (u0 + s * t + inner - s * 2.0) * 0.5
			var at := _w(cw, 0.0)
			_euro_arched(at, _a, _b, 0.65, g + EURO_GF + 1.4, g + EURO_T1 - 1.5, EUROPEJSKI_GLASS)
			_euro_arched(at, _a, _b, 0.65, g + EURO_T2 + 1.4, g + EURO_CORNICE - 3.1, EUROPEJSKI_GLASS)
			_euro_arched(at, _a, _b, 0.95, g + 0.3, g + 4.4, EUROPEJSKI_SHOP)
		# the window bays between the pavilions
		var span := length - 2.0 * EURO_PAV
		var n := maxi(int(round(span / EURO_BAY)), 1)
		var bay := span / n
		for k in n:
			var cu := EURO_PAV + (k + 0.5) * bay
			if (k - n / 2) % 2 == 0:  # the ground floor: tall arched shop windows, doors between
				_euro_arched(_w(cu, 0.0), _a, _b, 1.15, g + 0.3, g + 4.5, EUROPEJSKI_SHOP)
			else:
				_euro_window(cu, g + 0.3, g + 3.6, 0.6)
				_euro_window(cu, g + 4.6, g + 5.6, 0.55)
			# the first floor: a balustrade panel, the window, its cap and pediment
			_euro_ledge(cu - 1.05, cu + 1.05, g + EURO_GF + 0.3, g + EURO_GF + 1.1, 0.16, EUROPEJSKI_TRIM)
			_euro_window(cu, g + EURO_GF + 1.3, g + EURO_T1 - 1.4, 0.62)
			_euro_ledge(cu - 0.95, cu + 0.95, g + EURO_T1 - 1.25, g + EURO_T1 - 1.05, 0.2, EUROPEJSKI_TRIM)
			var p0 := _w(cu - 0.95, 0.12)
			var p1 := _w(cu + 0.95, 0.12)
			var p2 := _w(cu, 0.12)
			var yb := g + EURO_T1 - 1.05
			_tri(Vector3(p0.x, yb, p0.y), Vector3(p1.x, yb, p1.y), Vector3(p2.x, yb + 0.6, p2.y), Vector3(_b.x, 0.0, _b.y),
					EUROPEJSKI_TRIM, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			# the second floor's capped window, the third's small one
			_euro_window(cu, g + EURO_T2 + 0.6, g + EURO_T2 + 2.7, 0.58)
			_euro_ledge(cu - 0.9, cu + 0.9, g + EURO_T2 + 2.85, g + EURO_T2 + 3.05, 0.2, EUROPEJSKI_TRIM)
			_euro_window(cu, g + EURO_T2 + 4.0, g + EURO_T2 + 5.1, 0.5)
		# the attic's dies at the bay joints and the pavilions' ends
		for k in n + 1:
			_lbox(EURO_PAV + k * bay, -0.15, 0.22, 0.22, g + EURO_TOP, g + EURO_ATTIC, EUROPEJSKI_TRIM, M_STONE, EUROPEJSKI_TRIM)
		if e == 0:  # Krakowskie Przedmieście: the name over the middle bays
			var mu := length * 0.5
			_euro_face(mu - 4.2, mu + 4.2, g + EURO_T1 + 0.05, g + EURO_T2 - 0.05, 0.1, EUROPEJSKI_BASE)
			var k := 7.2 / Neon.length_of(EUROPEJSKI_WORD)
			var at := _w(mu, -0.25)
			var yk := g + (EURO_T1 + EURO_T2) * 0.5 - 0.5 * k * Neon.ROW_H * Neon.PIXEL
			signs.append([EUROPEJSKI_WORD, Vector3(at.x, yk, at.y), Vector3(_b.x, 0.0, _b.y), k, EUROPEJSKI_GOLD])
	# The walls: the ground floor's rusticated courses, the stone above, the string courses.
	var courses := 6
	for k in courses:
		var y0 := g - 0.6 + (EURO_GF + 0.6) * k / courses
		var y1 := g - 0.6 + (EURO_GF + 0.6) * (k + 1) / courses
		_prism(ring, y0, y1, EUROPEJSKI_BASE.darkened(0.06 if k % 2 == 0 else 0.0), none, M_STONE)
	_prism(ring, g + EURO_GF, g + EURO_CORNICE, EUROPEJSKI_WALL, none, M_STONE)
	_prism(_euro_ring(-0.25), g + EURO_GF - 0.25, g + EURO_GF, EUROPEJSKI_TRIM, none, M_STONE)
	_prism(_euro_ring(-0.2), g + EURO_T1, g + EURO_T1 + 0.3, EUROPEJSKI_TRIM, none, M_STONE)
	_prism(_euro_ring(-0.3), g + EURO_CORNICE - 0.7, g + EURO_CORNICE, EUROPEJSKI_TRIM.darkened(0.03), none, M_STONE)
	# The main cornice and the roof round the courtyard.
	_euro_court_frame()
	var court := _euro_court_ring(EURO_COURT_U0, EURO_COURT_U1, EURO_COURT_V0, EURO_COURT_V1, EURO_COURT_R)
	var inner := _euro_court_ring(EURO_COURT_U0 - EURO_ROOF_STEP, EURO_COURT_U1 + EURO_ROOF_STEP,
			EURO_COURT_V0 - EURO_ROOF_STEP, EURO_COURT_V1 + EURO_ROOF_STEP, EURO_COURT_R + EURO_ROOF_STEP)
	_prism(_euro_ring(-0.7), g + EURO_CORNICE, g + EURO_TOP, EUROPEJSKI_TRIM.lightened(0.04), none, M_STONE)
	_mode = M_STONE
	_cap_holes(_euro_ring(-0.7), [court], g + EURO_TOP, EUROPEJSKI_LEAD)
	# The balustrade attic: plinth, the balusters' shade, rail.
	var attic := _euro_ring(0.15)
	_parapet(attic, g + EURO_TOP, 0.3, EUROPEJSKI_TRIM)
	_parapet(_euro_ring(0.3), g + EURO_TOP + 0.3, EURO_ATTIC - EURO_TOP - 0.55, EUROPEJSKI_SHADE)
	_parapet(attic, g + EURO_ATTIC - 0.25, 0.25, EUROPEJSKI_TRIM.lightened(0.04))
	# The roof storey: dark louvred glass set back behind the attic, its top curving in.
	var louvre0 := _euro_ring(1.7)
	var louvre1 := _euro_ring(3.0)
	_mode = M_STONE
	_prism(louvre0, g + EURO_TOP, g + EURO_ROOF - 1.3, EUROPEJSKI_ROOF, none, M_STONE)
	_mode = M_STONE
	_frustum(louvre0, g + EURO_ROOF - 1.3, _euro_ring(2.2), g + EURO_ROOF - 0.5, EUROPEJSKI_ROOF.lightened(0.04))
	_frustum(_euro_ring(2.2), g + EURO_ROOF - 0.5, louvre1, g + EURO_ROOF, EUROPEJSKI_ROOF.lightened(0.08))
	_cap_holes(louvre1, [inner], g + EURO_ROOF, EUROPEJSKI_ROOF_DECK)
	# The courtyard: inward walls with facade-kit windows, glazed roof storey, pitched atrium skylight
	# bays with steel frame grids, raised east pavilion, and roof-deck HVAC plant (3D Tiles 2026-12-11).
	_euro_courtyard(g, court, inner)
	_collide(raw)  # the mapped outline: the car meets the facade where the map's pavement ends


## Sets the orthogonal local frame aligned with Hotel Europejski's courtyard: origin at NW corner,
## +u east along the Ossolińskich (north) front, +v south perpendicular to it.
func _euro_court_frame() -> void:
	_o = EURO_CORNERS[3]
	_a = ((EURO_CORNERS[0] as Vector2) - _o).normalized()
	_b = Vector2(-_a.y, _a.x)


## A counter-clockwise rounded rectangle in the courtyard frame (u0..u1, v0..v1, corner radius r),
## with EURO_COURT_SEGS facets per rounded corner.
func _euro_court_ring(u0: float, u1: float, v0: float, v1: float, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var corners: Array = [
		[u0 + r, v0 + r, PI, 1.5 * PI],
		[u1 - r, v0 + r, -0.5 * PI, 0.0],
		[u1 - r, v1 - r, 0.0, 0.5 * PI],
		[u0 + r, v1 - r, 0.5 * PI, PI],
	]
	for cfg: Array in corners:
		var cu: float = cfg[0]
		var cv: float = cfg[1]
		var a0: float = cfg[2]
		var a1: float = cfg[3]
		for k in EURO_COURT_SEGS + 1:
			var ang := lerpf(a0, a1, float(k) / float(EURO_COURT_SEGS))
			pts.append(_w(cu + cos(ang) * r, cv + sin(ang) * r))
	return kit_ccw(pts)


## An open-bottom 3-face steel skylight frame bar from a to b (6 triangles, no night flood).
func _euro_bar(a: Vector3, b: Vector3, w: float, h: float, col: Color) -> void:
	var dir := (b - a).normalized()
	var side := Vector3.UP.cross(dir)
	if side.length_squared() < 0.001:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := dir.cross(side).normalized()
	if up.y < 0.0:
		up = -up
		side = -side
	var sx := side * (w * 0.5)
	var sy := up * (h * 0.5)
	var keep := _mode
	_mode = M_STONE
	_quad(a - sx + sy, b - sx + sy, b + sx + sy, a + sx + sy, up, col.lightened(0.06))
	_quad(a - sx - sy, b - sx - sy, b - sx + sy, a - sx + sy, -side, col)
	_quad(a + sx + sy, b + sx + sy, b + sx - sy, a + sx - sy, side, col.darkened(0.06))
	_mode = keep


## One pitched glass skylight ridge in the courtyard frame: dark steel curb, dark blue-grey glass
## slopes (M_GLASS_ROOF + 0.5 with interior UVs so the sky reflects cleanly by day and glows softly
## warm amber at night without diagonal bars), and a lighter 3D steel frame grid of ridge, eave
## beams, optional mid-slope purlins, and transverse structural ribs.
func _euro_skylight_bay(u0: float, u1: float, v0: float, v1: float, y_base: float, y_eave: float,
		y_ridge: float, bays: int, glass: Color, purlins := true) -> void:
	var none := Color(0, 0, 0, 0)
	var curb := kit_ccw(_rect((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5))
	_prism(curb, y_base, y_eave, PAL_DARK_STEEL, none, M_STONE)
	var vm := (v0 + v1) * 0.5
	var rise := y_ridge - y_eave
	var run := (v1 - v0) * 0.5
	var b3 := Vector3(_b.x, 0.0, _b.y)
	var a3 := Vector3(_a.x, 0.0, _a.y)
	var nn := (-b3 * rise + Vector3.UP * run).normalized()
	var ns := (b3 * rise + Vector3.UP * run).normalized()
	var p_nw := _w(u0, v0)
	var p_ne := _w(u1, v0)
	var p_sw := _w(u0, v1)
	var p_se := _w(u1, v1)
	var p_rw := _w(u0, vm)
	var p_re := _w(u1, vm)
	var v_nw := Vector3(p_nw.x, y_eave, p_nw.y)
	var v_ne := Vector3(p_ne.x, y_eave, p_ne.y)
	var v_sw := Vector3(p_sw.x, y_eave, p_sw.y)
	var v_se := Vector3(p_se.x, y_eave, p_se.y)
	var v_rw := Vector3(p_rw.x, y_ridge, p_rw.y)
	var v_re := Vector3(p_re.x, y_ridge, p_re.y)
	# Interior pane UVs (-2.33, -2.33) in M_GLASS_ROOF + 0.5 suppress the shader's diagonal mesh lines
	# while keeping sky reflection by day and soft warm amber atrium glow at night under our 3D frame.
	var guv := Vector2(-2.33, -2.33)
	_mode = M_GLASS_ROOF + 0.5
	_quad(v_nw, v_ne, v_re, v_rw, nn, glass, guv, guv, guv, guv)
	_quad(v_se, v_sw, v_rw, v_re, ns, glass, guv, guv, guv, guv)
	_tri(v_nw, v_sw, v_rw, -a3, glass, guv, guv, guv, -1.0)
	_tri(v_se, v_ne, v_re, a3, glass, guv, guv, guv, -1.0)
	# Visible lighter steel frame grid raised cleanly proud of the glass (no z-fighting, no night flood).
	var frame := EUROPEJSKI_ATRIUM_FRAME
	_euro_bar(v_rw + Vector3(0.0, 0.10, 0.0), v_re + Vector3(0.0, 0.10, 0.0), 0.24, 0.20, frame)
	_euro_bar(v_nw + Vector3(0.0, 0.06, 0.0), v_ne + Vector3(0.0, 0.06, 0.0), 0.18, 0.14, frame)
	_euro_bar(v_sw + Vector3(0.0, 0.06, 0.0), v_se + Vector3(0.0, 0.06, 0.0), 0.18, 0.14, frame)
	if purlins:
		var ym := (y_eave + y_ridge) * 0.5 + 0.06
		for vp: float in [(v0 + vm) * 0.5, (v1 + vm) * 0.5]:
			var pa := _w(u0, vp)
			var pb := _w(u1, vp)
			_euro_bar(Vector3(pa.x, ym, pa.y), Vector3(pb.x, ym, pb.y), 0.14, 0.12, frame)
	for k in bays + 1:
		var u := lerpf(u0, u1, float(k) / float(bays))
		var qn := _w(u, v0)
		var qs := _w(u, v1)
		var qm := _w(u, vm)
		var apex := Vector3(qm.x, y_ridge + 0.06, qm.y)
		_euro_bar(Vector3(qn.x, y_eave + 0.04, qn.y), apex, 0.16, 0.12, frame)
		_euro_bar(Vector3(qs.x, y_eave + 0.04, qs.y), apex, 0.16, 0.12, frame)
	_mode = M_STONE


## Rebuilds Hotel Europejski's courtyard: inward historic stone walls with facade-kit window rows,
## the 2-storey glazed courtyard roof storey (kit_curtain) with coping parapet, the multi-bay pitched
## atrium glass skylight roof with lighter steel frame grids and central lantern, the raised east
## courtyard pavilion, and roof-deck HVAC plant runs (3D Tiles europejski_top.png, h000..h300).
func _euro_courtyard(g: float, court: PackedVector2Array, inner: PackedVector2Array) -> void:
	_euro_court_frame()
	var u0 := EURO_COURT_U0
	var u1 := EURO_COURT_U1
	var v0 := EURO_COURT_V0
	var v1 := EURO_COURT_V1
	var r := EURO_COURT_R
	var iu0 := u0 - EURO_ROOF_STEP
	var iu1 := u1 + EURO_ROOF_STEP
	var iv0 := v0 - EURO_ROOF_STEP
	var iv1 := v1 + EURO_ROOF_STEP
	var ir := r + EURO_ROOF_STEP
	var centre := _w((u0 + u1) * 0.5, (v0 + v1) * 0.5)
	# 1. Inward historic stone walls (g + 8.5..20.0 m) and courtyard-side roof storey (20.0..25.0 m).
	for j in court.size():
		var a := court[j]
		var b := court[(j + 1) % court.size()]
		var dir := (b - a).normalized()
		var n := Vector2(-dir.y, dir.x)
		if n.dot(centre - (a + b) * 0.5) < 0.0:
			n = -n
		_mode = M_STONE
		_wall(a, b, g + EURO_COURT, g + EURO_TOP, n, EUROPEJSKI_WALL)
	for j in inner.size():
		var a := inner[j]
		var b := inner[(j + 1) % inner.size()]
		var dir := (b - a).normalized()
		var n := Vector2(-dir.y, dir.x)
		if n.dot(centre - (a + b) * 0.5) < 0.0:
			n = -n
		# Straight runs take kit_curtain over dark spandrel backing; corner facets use M_GLASS.
		if a.distance_to(b) > 8.0:
			_mode = M_STONE
			_wall(a, b, g + EURO_TOP, g + EURO_ROOF, n, EUROPEJSKI_ROOF_SPANDREL)
		else:
			_mode = M_GLASS
			_wall(a, b, g + EURO_TOP, g + EURO_ROOF, n, EUROPEJSKI_COURT_CURTAIN)
	_mode = M_STONE
	# Patinated green-grey inner roof-storey coping rim around the courtyard opening (25.0..25.45 m).
	var inner_rim := _euro_court_ring(iu0 - 1.1, iu1 + 1.1, iv0 - 1.1, iv1 + 1.1, ir + 1.1)
	var rim_top := g + EURO_ROOF + 0.45
	for j in inner.size():
		var a := inner[j]
		var b := inner[(j + 1) % inner.size()]
		var dir := (b - a).normalized()
		var n := Vector2(-dir.y, dir.x)
		if n.dot(centre - (a + b) * 0.5) < 0.0:
			n = -n
		_wall(a, b, g + EURO_ROOF, rim_top, n, EUROPEJSKI_RIM)
	for j in inner_rim.size():
		var a := inner_rim[j]
		var b := inner_rim[(j + 1) % inner_rim.size()]
		var dir := (b - a).normalized()
		var n := Vector2(-dir.y, dir.x)
		if n.dot((a + b) * 0.5 - centre) < 0.0:
			n = -n
		_wall(a, b, g + EURO_ROOF, rim_top, n, EUROPEJSKI_RIM.darkened(0.06))
	_strip(inner, inner_rim, rim_top, EUROPEJSKI_RIM.lightened(0.05))
	# 2. Facade-kit windows on the four straight stone courtyard walls and kit_curtain on the roof storey.
	var court_faces: Array = [
		[_w(u0 + r, v0), _w(u1 - r, v0), _b, 10, false],   # north wall, faces south
		[_w(u1, v0 + r), _w(u1, v1 - r), -_a, 7, true],    # east wall, faces west (pavilion covers low middle)
		[_w(u1 - r, v1), _w(u0 + r, v1), -_b, 10, false],  # south wall, faces north
		[_w(u0, v1 - r), _w(u0, v0 + r), _a, 7, false],    # west wall, faces east
	]
	var roof_faces: Array = [
		[_w(u0 + r, iv0), _w(u1 - r, iv0), _b],
		[_w(iu1, v0 + r), _w(iu1, v1 - r), -_a],
		[_w(u1 - r, iv1), _w(u0 + r, iv1), -_b],
		[_w(iu0, v1 - r), _w(iu0, v0 + r), _a],
	]
	for face: Array in court_faces:
		var w := kit_front_out(face[0], face[1], face[2])
		var bays: int = face[3]
		var is_east: bool = face[4]
		kit_night("hotel_grid", EURO_TOP)
		kit_flat(6.2)  # Profile: hotel_grid
		kit_ledge(0.0, w, g + EURO_TOP - 0.55, 0.55, EUROPEJSKI_TRIM, 0.22)
		kit_shade(0.0, w, g + EURO_TOP - 0.55, 0.35, EUROPEJSKI_WALL)
		kit_ledge(0.0, w, g + EURO_T1, 0.28, EUROPEJSKI_TRIM, 0.14)
		kit_ledge(0.0, w, g + EURO_COURT, 0.45, PAL_PALE_CONCRETE, 0.12)
		var rhythm: Array = []
		for _k in bays:
			rhythm.append(1)
		var cols := kit_rhythm(1.0, w - 1.0, rhythm)
		var skip_low: Array = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0)] if is_east else []
		kit_casements(cols, [g + 9.5], 2.1, 0.58, PAL_DARK_STEEL, EUROPEJSKI_GLASS, Bars.MULLION, true, Color(0, 0, 0, 0), skip_low)
		kit_casements(cols, [g + 13.3], 2.1, 0.58, PAL_DARK_STEEL, EUROPEJSKI_GLASS, Bars.MULLION, true)
		kit_casements(cols, [g + 16.7], 1.65, 0.54, PAL_DARK_STEEL, EUROPEJSKI_GLASS, Bars.MULLION, true)
	for rface: Array in roof_faces:
		var rw := kit_front_out(rface[0], rface[1], rface[2])
		kit_night("office_rows", EURO_ROOF)
		kit_curtain(0.0, rw, g + EURO_TOP + 0.12, g + EURO_ROOF - 0.12, 2.3, 2.38,
				EUROPEJSKI_COURT_CURTAIN, EUROPEJSKI_ROOF_SPANDREL, EUROPEJSKI_MULLION)
	# 3. Courtyard deck, raised east inner pavilion, and multi-bay pitched glass atrium roof.
	_euro_court_frame()
	_mode = M_STONE
	_cap(court, g + EURO_COURT, EUROPEJSKI_COURT_DECK)
	# East raised inner pavilion / terrace wing along the east courtyard wall (3D Tiles top).
	var pav_top := g + 11.3
	_lbox(54.35, 32.0, 3.55, 9.5, g + EURO_COURT, pav_top, EUROPEJSKI_WALL.darkened(0.04), M_STONE,
			EUROPEJSKI_COURT_DECK.darkened(0.08))
	_parapet(kit_ccw(_rect(54.35, 32.0, 3.55, 9.5)), pav_top, 0.28, PAL_PALE_CONCRETE)
	# Skylight ridge running N-S along the pavilion top (rotated 90 deg in the courtyard frame).
	var keep_a := _a
	var keep_b := _b
	_a = keep_b
	_b = -keep_a
	_euro_skylight_bay(25.0, 39.0, -56.5, -52.2, pav_top, pav_top + 0.25, pav_top + 0.85, 4, EUROPEJSKI_ATRIUM_GLASS, false)
	_a = keep_a
	_b = keep_b
	# Glazed ribbon on the pavilion's west face looking across the atrium roof.
	var pw := kit_front_out(_w(50.8, 41.5), _w(50.8, 22.5), -_a)
	kit_night("hotel_grid", 11.3)
	kit_ribbon(1.2, pw - 1.2, g + 9.25, 1.4, 2.75, PAL_DARK_STEEL, EUROPEJSKI_GLASS)
	# Main atrium glazed skylight roof: three parallel E-W pitched skylight banks with steel frame grid.
	_euro_court_frame()
	_euro_skylight_bay(18.4, 49.0, 35.0, 40.15, g + EURO_COURT, g + 8.9, g + 10.75, 7, EUROPEJSKI_ATRIUM_GLASS, true)
	_euro_skylight_bay(18.4, 49.0, 40.45, 45.6, g + EURO_COURT, g + 8.9, g + 10.75, 7, EUROPEJSKI_ATRIUM_GLASS, true)
	_euro_skylight_bay(19.2, 48.2, 29.2, 33.4, g + EURO_COURT, g + 8.9, g + 10.25, 6, EUROPEJSKI_ATRIUM_GLASS.lightened(0.05), false)
	_euro_skylight_bay(18.6, 48.8, 18.2, 27.4, g + EURO_COURT, g + 8.85, g + 10.05, 7, EUROPEJSKI_ATRIUM_GLASS.darkened(0.04), true)
	# Central glazed lantern astride the north skylight bay (warm interior clerestory + pitched glass cap).
	var lantern_ring := kit_ccw(_rect(29.0, 22.8, 4.5, 1.8))
	_prism(lantern_ring, g + 9.4, g + 10.55, EUROPEJSKI_ATRIUM_GLASS.lightened(0.08), Color(0, 0, 0, 0), M_PAVILION)
	_euro_skylight_bay(24.5, 33.5, 21.0, 24.6, g + 10.45, g + 10.55, g + 11.25, 3, EUROPEJSKI_ATRIUM_GLASS.lightened(0.06), false)
	# 4. Roof-deck HVAC chiller rows and ductwork on the four wings (3D Tiles europejski_top.png).
	var deck_y := g + EURO_ROOF
	# South wing chiller banks (dark louvered tops) + duct spine
	_lbox(26.0, 54.6, 12.0, 1.75, deck_y, deck_y + 1.35, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	_lbox(54.0, 54.6, 11.0, 1.75, deck_y, deck_y + 1.35, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	_lbox(40.0, 57.6, 22.0, 0.55, deck_y, deck_y + 0.72, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC.lightened(0.05))
	# North wing air-handling housings and connecting duct
	_lbox(25.0, 8.8, 11.0, 1.65, deck_y, deck_y + 1.15, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC.darkened(0.08))
	_lbox(52.0, 9.0, 10.0, 1.7, deck_y, deck_y + 1.2, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	_lbox(39.0, 8.9, 3.2, 0.55, deck_y, deck_y + 0.72, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC.lightened(0.05))
	# West wing mechanical boxes
	_lbox(8.9, 24.5, 2.0, 6.5, deck_y, deck_y + 1.1, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC.darkened(0.08))
	_lbox(8.9, 40.0, 2.0, 6.0, deck_y, deck_y + 1.15, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	# East wing wider mechanical plant clusters and duct run
	_lbox(67.0, 24.0, 3.8, 6.8, deck_y, deck_y + 1.2, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	_lbox(68.5, 41.0, 5.2, 7.0, deck_y, deck_y + 1.35, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC_TOP)
	_lbox(61.8, 33.0, 0.7, 13.0, deck_y, deck_y + 0.75, EUROPEJSKI_HVAC, M_STONE, EUROPEJSKI_HVAC.lightened(0.05))


# --- TR Warszawa's building site ----------------------------------------------------------

## The Tomb of the Unknown Soldier: the three arches left of the Saxon Palace's colonnade (blown
## up in 1944). A granite platform, two rows of four stone piers, round arches on both long
## faces, the entablature and its cornice over them; under the middle arch the tomb slab with
## wreaths and the eternal flame (it glows at night) on the square's side.
func _build_grob(_site: Dictionary) -> void:
	_saski_frame()
	_g = map.terrain_height(GROB.x, GROB.y)
	var g := _g
	var light := GROB_STONE.lightened(0.06)
	# The arcade is floodlit all night (the night photo in the spec).
	kit_flood(FLOOD_WARM)
	_lbox(0.0, 0.0, 7.6, 4.4, g - 0.5, g + 0.3, GROB_GRANITE, M_STONE, GROB_GRANITE)
	for v: float in [-GROB_ROW, GROB_ROW]:
		for u: float in GROB_PIERS:
			_prism(_rect(u, v, 0.65, 0.65), g + 0.3, g + 5.0, GROB_STONE, Color.TRANSPARENT, M_STONE)
			_prism(_rect(u, v, 0.8, 0.8), g + 5.0, g + 5.35, light, Color.TRANSPARENT, M_STONE)
		# The arches between the piers, on the row's outer face.
		var face := v + signf(v) * 0.65
		for k in GROB_PIERS.size() - 1:
			_arch(float(GROB_PIERS[k]) + 0.65, float(GROB_PIERS[k + 1]) - 0.65, face, g + 3.6, g + 5.35, GROB_STONE)
	# White attic and balustrade round a sunk blue-green sheet roof, and over every pier the stub of the
	# palace's colonnade (photos 2 and 5).
	var rim := _rect(0.0, 0.0, 6.3, 3.75)
	_prism(rim, g + 5.35, g + 7.3, GROB_PLASTER, Color.TRANSPARENT, M_STONE)
	_cap(kit_ccw(rim), g + 6.6, GROB_COPPER)
	var middle := _w(0.0, 0.0)
	for k in 4:
		var p := rim[k]
		var q := rim[(k + 1) % 4]
		var inward := (middle - (p + q) * 0.5).normalized()
		_quad(Vector3(p.x, g + 6.6, p.y), Vector3(q.x, g + 6.6, q.y), Vector3(q.x, g + 7.3, q.y), Vector3(p.x, g + 7.3, p.y), Vector3(inward.x, 0.0, inward.y),
				GROB_PLASTER.darkened(0.12))
	for v: float in [-3.4, 3.4]:
		for k in GROB_PIERS.size():
			_prism(_rect(clampf(float(GROB_PIERS[k]), -5.8, 5.8), v, 0.48, 0.42), g + 7.2, g + 8.0 + 0.16 * ((k * 2 + int(v > 0.0)) % 3),
					GROB_STONE, light, M_STONE, M_STONE)
	_flood = false
	_grob_memorial()
	_collide(_rect(0.0, 0.0, 6.3, 3.7))
	_grob_planters()


## The planters: a 0.45 m dark granite frame and a 0.4 m mound of clipped shrubs inside it.
func _grob_planters() -> void:
	for ring: Array in GROB_PLANTERS:
		var outer := PackedVector2Array(ring)
		var c := (outer[0] + outer[2]) * 0.5
		var g: float = map.terrain_height(c.x, c.y)
		var inner: PackedVector2Array = Geometry2D.offset_polygon(outer, -0.35, Geometry2D.JOIN_MITER)[0]
		_prism(outer, g - 0.2, g + 0.45, GROB_GRANITE, GROB_GRANITE.lightened(0.08), M_STONE, M_STONE)
		_prism(inner, g + 0.45, g + 0.85, GROB_SHRUB, GROB_SHRUB.lightened(0.12), M_STONE, M_STONE)


## The memorial furniture shared by today's remnant and the original gallery.
func _grob_memorial() -> void:
	var g := _g
	_cap(kit_ccw(_rect(0.0, 0.0, 1.2, 0.8)), g + 0.34, GROB_GRANITE.darkened(0.3))
	var bowl := _w(0.0, -1.9)
	_prism(_circle(bowl, 0.35, 4), g + 0.3, g + 1.0, GROB_BRONZE, GROB_BRONZE, M_STONE, M_STONE)
	_mode = M_LAMP
	_pyramid(_circle(bowl, 0.26, 4), g + 1.0, g + 1.75, GROB_FLAME)
	_mode = M_STONE


# --- Pałac Saski, the historical reel ----------------------------------------------------------

const SASKI_HALF_GALLERY := 20.35
const SASKI_WING_END := 64.0
const SASKI_GARDEN := -5.0
const SASKI_SQUARE := 38.0
const SASKI_PAVILION_END := 48.0
const SASKI_PAVILION_FRONT := 41.0
const SASKI_EAVE := 15.5
const SASKI_GALLERY_FACE := 4.12  # square-side edge of the upper cornice
const SASKI_WALL := Color("#e4dbbf")
const SASKI_STONE := Color("#b7aa8f")
const SASKI_FRAME := Color("#554b41")
const SASKI_GLASS := Color("#414447")
const SASKI_ROOF := Color("#777e76")
## Edge order: garden, outer return, setback square front, step, pavilion, inner return.
const SASKI_RHYTHMS := [
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1, 1, 1],
	[],
	[1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
]


## The surviving arcade sets the local plan for both eras. +u north along it, +v to the square.
func _saski_frame() -> void:
	_o = GROB
	_a = GROB_AXIS
	_b = Vector2(-_a.y, _a.x)


func _saski_wing_ring(side: float) -> PackedVector2Array:
	return _lpoly([
		[side * SASKI_HALF_GALLERY, SASKI_GARDEN], [side * SASKI_WING_END, SASKI_GARDEN],
		[side * SASKI_WING_END, SASKI_SQUARE], [side * SASKI_PAVILION_END, SASKI_SQUARE],
		[side * SASKI_PAVILION_END, SASKI_PAVILION_FRONT], [side * SASKI_HALF_GALLERY, SASKI_PAVILION_FRONT],
	])


func _find_saski() -> void:
	_saski_frame()
	_add_site("palac_saski", [_saski_wing_ring(1.0), _saski_wing_ring(-1.0),
			_rect(0.0, 0.0, SASKI_HALF_GALLERY, 5.0)])


const PONIATOWSKI_V := SASKI_GALLERY_FACE + 27.0
const PONIATOWSKI_PEDESTAL := 4.5
const PONIATOWSKI_GRANITE := Color("#6e6761")  # dark polished granite (F's 1930s postcard, 2026-12-04)
const PONIATOWSKI_TRIM := Color("#847c75")
const PONIATOWSKI_STEP := Color("#a59c92")  # the low pale step the wreaths lay on


func _find_poniatowski_1930() -> void:
	_saski_frame()
	_add_site("poniatowski_1930", [_rect(0.0, PONIATOWSKI_V, 2.8, 4.4)])
	sites[-1]["quiet"] = true


## Period monument on the square side of the gallery. All stone and bronze use the site's surface.
func _build_poniatowski_1930() -> void:
	_saski_frame()
	_o = _w(0.0, PONIATOWSKI_V)
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	var g := _g
	var top := g + PONIATOWSKI_PEDESTAL
	var shaft := _rect(0.0, 0.0, 1.14, 2.48)
	var base := _rect(0.0, 0.0, 1.5, 3.0)
	_lbox(0.0, 0.0, 2.30, 3.90, g - 0.2, g + 0.14, PONIATOWSKI_STEP)
	_lbox(0.0, 0.0, 1.50, 3.00, g + 0.14, g + 0.30, PONIATOWSKI_TRIM)
	_lbox(0.0, 0.0, 1.40, 2.85, g + 0.30, g + 0.38, PONIATOWSKI_GRANITE)
	_prism(shaft, g + 0.38, top, PONIATOWSKI_GRANITE, PONIATOWSKI_GRANITE)
	kit_ledge_ring(shaft, top - 0.15, 0.15, PONIATOWSKI_TRIM, 0.10)
	_collide_span(base, g - 0.2, g + 0.4)
	_collide_span(shaft, g + 0.4, top)
	for u: float in [-2.6, 2.6]:
		for v: float in [-4.2, 0.0, 4.2]:
			var p := _w(u, v)
			var foot: float = map.terrain_height(p.x, p.y)
			_lbox(u, v, 0.17, 0.17, foot - 0.12, foot + 0.46, PONIATOWSKI_GRANITE.darkened(0.14))
	_poniatowski_horse()
	_poniatowski_rider()


## A tapered octagonal prism lofted through local stations [centre, full width, full depth].
## Coordinates are (u, height above coping, v), so +v is the horse's forward direction.
func _poniatowski_bronze(stations: Array, col := PLAC_BRONZE) -> void:
	var rings: Array[PackedVector3Array] = []
	for i in stations.size():
		var at: Vector3 = stations[i][0]
		var before: Vector3 = stations[maxi(0, i - 1)][0]
		var after: Vector3 = stations[mini(i + 1, stations.size() - 1)][0]
		var axis := (after - before).normalized()
		var side := (Vector3.RIGHT - axis * axis.x).normalized()
		var depth := axis.cross(side)
		var ring := PackedVector3Array()
		for j in 8:
			var angle := TAU * j / 8.0
			var p := at + side * (cos(angle) * float(stations[i][1]) * 0.5) \
					+ depth * (sin(angle) * float(stations[i][2]) * 0.5)
			var w := _w(p.x, p.z)
			ring.append(Vector3(w.x, _g + PONIATOWSKI_PEDESTAL + p.y, w.y))
		rings.append(ring)
	var uv := Vector2(-1.0, -1.0)
	for i in rings.size() - 1:
		var low := rings[i]
		var high := rings[i + 1]
		var middle := (low[0] + low[4] + high[0] + high[4]) * 0.25
		for j in 8:
			var k := (j + 1) % 8
			var out := (low[j] + low[k] + high[k] + high[j]) * 0.25 - middle
			_poniatowski_face(low[j], low[k], high[k], out, col, uv)
			_poniatowski_face(low[j], high[k], high[j], out, col, uv)
	for i in [0, rings.size() - 1]:
		var ring := rings[i]
		var other := rings[1 if i == 0 else i - 1]
		var out := ring[0] + ring[4] - other[0] - other[4]
		for j in range(1, 7):
			_poniatowski_face(ring[0], ring[j], ring[j + 1], out, col, uv)


func _poniatowski_face(a: Vector3, b: Vector3, c: Vector3, out: Vector3, col: Color, uv: Vector2) -> void:
	var n := (b - a).cross(c - a).normalized()
	_tri(a, b, c, n if n.dot(out) > 0.0 else -n, col, uv, uv, uv, -1.0)


func _poniatowski_horse() -> void:
	var dark := PLAC_BRONZE.darkened(0.18)
	# Croup, flanks, barrel and chest.
	_poniatowski_bronze([[Vector3(0, 2.08, -1.81), 0.57, 0.76], [Vector3(0, 2.04, -1.38), 1.07, 1.17],
			[Vector3(0, 1.95, -0.59), 1.20, 1.38], [Vector3(0, 2.00, 0.28), 1.18, 1.38],
			[Vector3(0, 2.13, 0.83), 0.90, 1.29], [Vector3(0, 2.25, 1.08), 0.60, 0.89]])
	_poniatowski_bronze([[Vector3(0, 2.02, 0.67), 0.82, 1.15], [Vector3(0, 2.62, 1.02), 0.61, 1.07],
			[Vector3(0, 3.17, 1.36), 0.46, 0.78], [Vector3(0, 3.34, 1.65), 0.38, 0.44]])
	_poniatowski_bronze([[Vector3(0, 3.22, 1.49), 0.43, 0.42], [Vector3(0, 3.26, 1.76), 0.52, 0.57],
			[Vector3(0, 2.98, 2.11), 0.38, 0.46], [Vector3(0, 2.72, 2.30), 0.37, 0.32],
			[Vector3(0, 2.69, 2.42), 0.27, 0.23]])
	_poniatowski_bronze([[Vector3(0, 2.55, 0.54), 0.23, 0.13], [Vector3(0, 3.12, 1.02), 0.24, 0.22],
			[Vector3(0, 3.49, 1.52), 0.22, 0.15], [Vector3(0, 3.39, 1.92), 0.13, 0.06]], dark)
	for side: float in [-1.0, 1.0]:
		_poniatowski_bronze([[Vector3(side * 0.15, 3.39, 1.70), 0.14, 0.18],
				[Vector3(side * 0.22, 3.67, 1.76), 0.06, 0.08]], dark)
	# The right foreleg lifts and folds at the knee. The other three hooves meet the stone.
	_poniatowski_bronze([[Vector3(-0.39, 2.06, 0.61), 0.39, 0.64], [Vector3(-0.43, 1.42, 0.72), 0.26, 0.34],
			[Vector3(-0.45, 1.04, 1.44), 0.23, 0.29], [Vector3(-0.46, 0.65, 1.44), 0.16, 0.19],
			[Vector3(-0.46, 0.57, 1.31), 0.25, 0.24]])
	_poniatowski_bronze([[Vector3(0.39, 2.01, 0.55), 0.37, 0.59], [Vector3(0.45, 1.32, 0.67), 0.24, 0.29],
			[Vector3(0.46, 0.58, 0.76), 0.16, 0.23], [Vector3(0.47, 0.15, 0.94), 0.16, 0.20],
			[Vector3(0.47, -0.04, 1.06), 0.26, 0.30]])
	_poniatowski_bronze([[Vector3(-0.39, 2.01, -1.35), 0.53, 0.60], [Vector3(-0.49, 1.34, -1.10), 0.33, 0.50],
			[Vector3(-0.48, 0.83, -1.73), 0.21, 0.22], [Vector3(-0.48, 0.17, -1.96), 0.15, 0.25],
			[Vector3(-0.48, -0.04, -1.84), 0.25, 0.29]])
	_poniatowski_bronze([[Vector3(0.39, 2.00, -1.36), 0.53, 0.60], [Vector3(0.48, 1.34, -0.94), 0.33, 0.45],
			[Vector3(0.48, 0.84, -1.21), 0.21, 0.25], [Vector3(0.49, 0.17, -0.98), 0.15, 0.23],
			[Vector3(0.49, -0.04, -0.85), 0.25, 0.29]])
	_poniatowski_bronze([[Vector3(0, 2.35, -1.66), 0.31, 0.27], [Vector3(0.04, 1.99, -2.11), 0.30, 0.28],
			[Vector3(0.06, 1.44, -2.35), 0.24, 0.25], [Vector3(0.13, 0.84, -2.45), 0.18, 0.20],
			[Vector3(0.21, 0.65, -2.61), 0.08, 0.12]], dark)


func _poniatowski_rider() -> void:
	var col := PLAC_BRONZE
	var cloth := col.darkened(0.11)
	_poniatowski_bronze([[Vector3(0, 2.51, -0.55), 0.93, 0.90], [Vector3(0, 2.77, -0.49), 0.69, 0.53],
			[Vector3(0, 3.26, -0.46), 0.61, 0.46], [Vector3(0, 3.72, -0.43), 0.81, 0.49],
			[Vector3(0, 3.88, -0.41), 0.45, 0.33]])
	# Drapery from the shoulders down over the horse's flank and croup.
	_poniatowski_bronze([[Vector3(0, 3.78, -0.50), 0.68, 0.21], [Vector3(0.07, 3.28, -0.69), 0.69, 0.28],
			[Vector3(0.17, 2.70, -1.02), 0.85, 0.35], [Vector3(0.26, 2.38, -1.33), 0.61, 0.19]], cloth)
	for side: float in [-1.0, 1.0]:
		_poniatowski_bronze([[Vector3(side * 0.32, 2.70, -0.55), 0.35, 0.45],
				[Vector3(side * 0.61, 2.31, -0.11), 0.31, 0.37], [Vector3(side * 0.66, 1.72, -0.20), 0.21, 0.24],
				[Vector3(side * 0.65, 1.56, -0.02), 0.23, 0.15]])
	_poniatowski_bronze([[Vector3(0.33, 3.66, -0.33), 0.29, 0.28], [Vector3(0.49, 3.18, 0.03), 0.24, 0.24],
			[Vector3(0.32, 3.37, 0.69), 0.17, 0.20]])
	_poniatowski_bronze([[Vector3(-0.30, 3.67, -0.43), 0.30, 0.31], [Vector3(-0.46, 3.74, 0.11), 0.24, 0.26],
			[Vector3(-0.58, 3.80, 0.63), 0.20, 0.23], [Vector3(-0.67, 3.78, 0.98), 0.23, 0.19]])
	_poniatowski_bronze([[Vector3(-0.63, 3.84, 0.82), 0.09, 0.09], [Vector3(-0.72, 3.75, 1.13), 0.14, 0.08],
			[Vector3(-0.94, 3.48, 1.94), 0.095, 0.055], [Vector3(-1.00, 3.35, 2.20), 0.025, 0.025]], col.lightened(0.13))
	_poniatowski_bronze([[Vector3(-0.74, 3.87, 1.04), 0.055, 0.075],
			[Vector3(-0.71, 3.65, 1.10), 0.06, 0.065]], col)
	_poniatowski_bronze([[Vector3(0.32, 3.36, 0.64), 0.065, 0.07],
			[Vector3(0.26, 3.04, 1.36), 0.048, 0.05], [Vector3(0.18, 2.90, 2.21), 0.04, 0.044]], cloth)
	_poniatowski_bronze([[Vector3(0, 3.77, -0.41), 0.28, 0.26], [Vector3(0, 3.98, -0.37), 0.32, 0.32],
			[Vector3(0, 4.20, -0.38), 0.44, 0.42], [Vector3(0, 4.40, -0.40), 0.38, 0.37],
			[Vector3(0, 4.49, -0.41), 0.20, 0.24]])
	_poniatowski_bronze([[Vector3(0, 4.25, -0.40), 0.45, 0.44],
			[Vector3(0, 4.33, -0.41), 0.46, 0.43]], col.lightened(0.10))


func _build_palac_saski() -> void:
	_saski_frame()
	_g = map.terrain_height(GROB.x, GROB.y)
	_mode = M_STONE
	kit_flood(FLOOD_CREAM)
	_saski_arcades()
	_saski_gallery()
	_grob_memorial()
	for side: float in [-1.0, 1.0]:
		_saski_wing(side)


## The lower gallery continues the Tomb's three bays in both directions. The matched rows
## of true openings share barrel soffits, with the memorial furniture in the middle.
func _saski_arcades() -> void:
	var g := _g
	var platform := GROB_GRANITE
	_lbox(0.0, 0.0, SASKI_HALF_GALLERY, 3.9, g - 0.7, g + 0.3, platform, M_STONE, platform)
	for v: float in [-GROB_ROW, GROB_ROW]:
		var face := v + signf(v) * 0.65
		for i in 12:
			var u := -SASKI_HALF_GALLERY + i * 3.7
			_lbox(u, v, 0.65, 0.65, g + 0.3, g + 5.35, SASKI_STONE)
			_lbox(u, v, 0.75, 0.76, g + 3.36, g + 3.6, SASKI_STONE.lightened(0.13))
			_collide(_rect(u, v, 0.65, 0.65))
			if i < 11:
				_arch(u + 0.65, u + 3.05, face, g + 3.6, g + 5.35, SASKI_STONE)
	for i in 11:
		var u := -SASKI_HALF_GALLERY + (i + 0.5) * 3.7
		var front := _w(u, GROB_ROW + 0.65)
		var back := _w(u, -GROB_ROW - 0.65)
		# Carry the same six arch segments across the passage.
		for j in 6:
			var a := PI * j / 6.0
			var b := PI * (j + 1) / 6.0
			var p := Vector3(_a.x * cos(a), sin(a), _a.y * cos(a))
			var q := Vector3(_a.x * cos(b), sin(b), _a.y * cos(b))
			var pf := Vector3(front.x, g + 3.6, front.y)
			var pb := Vector3(back.x, g + 3.6, back.y)
			_quad(pf + p * 1.2, pf + q * 1.2, pb + q * 1.2, pb + p * 1.2,
					-(p + q).normalized(), SASKI_STONE)
	_lbox(0.0, 0.0, SASKI_HALF_GALLERY, 4.0, g + 5.35, g + 5.95, SASKI_STONE, M_STONE, SASKI_STONE)


## The columns are paired across the gallery, over the lower piers and below the flat cap.
func _saski_gallery() -> void:
	var g := _g
	var roof := SASKI_EAVE - 0.06  # a small step at the meeting with the wing cornices
	for v: float in [-GROB_ROW, GROB_ROW]:
		kit_colonnade(-SASKI_HALF_GALLERY, SASKI_HALF_GALLERY, 12, v, g + 5.95, g + 14.25,
				SASKI_STONE.lightened(0.1), 0.475, Order.CORINTHIAN)
	_lbox(0.0, 0.0, SASKI_HALF_GALLERY, 3.85, g + 14.25, g + 15.16, SASKI_STONE)
	_lbox(0.0, 0.0, SASKI_HALF_GALLERY, SASKI_GALLERY_FACE, g + 15.16, g + roof, SASKI_STONE, M_STONE, SASKI_ROOF)
	# Pierced stone rails at the column bases and above the entablature. The balusters
	# are two-sided cut-outs between solid masonry rails.
	for v: float in [-3.57, 3.57]:
		for h: float in [5.95, roof]:
			_lbox(0.0, v, SASKI_HALF_GALLERY, 0.15, g + h, g + h + 0.14, SASKI_STONE)
			_lbox(0.0, v, SASKI_HALF_GALLERY, 0.13, g + h + 0.84, g + h + 1.0, SASKI_STONE)
			for i in 11:
				for j in 4:
					var u := -SASKI_HALF_GALLERY + i * 3.7 + 0.9 + j * 0.63
					var p := _w(u - 0.09, v)
					var q := _w(u + 0.09, v)
					_two_sided(Vector3(p.x, g + h + 0.14, p.y), Vector3(q.x, g + h + 0.14, q.y),
							Vector3(q.x, g + h + 0.84, q.y), Vector3(p.x, g + h + 0.84, p.y), SASKI_STONE)
				if h == roof:
					_lbox(-SASKI_HALF_GALLERY + i * 3.7, v, 0.2, 0.2, g + h + 0.14, g + h + 0.84, SASKI_STONE)


func _saski_wing(side: float) -> void:
	_saski_frame()
	var ring := _saski_wing_ring(side)
	var court := kit_ccw(_rect(side * 42.0, 16.5, 12.0, 9.0))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_saski_front(width, SASKI_RHYTHMS[i], i == 4)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		kit_night("public_dark")
		var bays: Array = [1, 1, 1, 1, 1, 1] if width > 20.0 else [1, 1, 1, 1]
		kit_panes(kit_rhythm(1.0, width - 1.0, bays), [_g + 1.15, _g + 6.05, _g + 11.05],
				1.2, 2.1, SASKI_GLASS)
	_inside_wall(court, _g - 0.9, _g + SASKI_EAVE, SASKI_WALL.darkened(0.1), M_STONE)
	_saski_frame()
	_saski_roofs(side, kit_ccw(ring), court)
	_collide(ring)


func _saski_front(width: float, rhythm: Array, pavilion: bool) -> void:
	var g := _g
	kit_flat(0.0)  # public_dark
	kit_night("public_dark")
	var bays := kit_rhythm(0.45, width - 0.45, rhythm)
	var ground := bays.duplicate()
	if pavilion:
		var u: float = ground.pop_at(ground.size() / 2)
		kit_face(0.04)
		kit_arcade(u - 1.35, u + 1.35, g + 0.63, g + 4.5, 1, SASKI_STONE, SASKI_STONE,
				SASKI_GLASS, true, false)
		kit_face(0.0)
	kit_casements(ground, [g + 1.15], 2.3, 0.65, SASKI_FRAME, SASKI_GLASS, Bars.MULLION)
	kit_casements(bays, [g + 11.05], 2.15, 0.65, SASKI_FRAME, SASKI_GLASS, Bars.MULLION,
			true, SASKI_STONE.lightened(0.1))
	for u: float in bays:
		kit_tenement_window(u, g + 6.05, 2.65, 0.72, SASKI_FRAME, SASKI_STONE,
				Head.GABLE if pavilion else Head.HOOD, SASKI_GLASS, Bars.TEE)
	kit_lesenes(0.04, width - 0.04, g + 5.4, g + 14.65, rhythm.size() + 1, SASKI_STONE, 0.27)
	kit_joints(0.08, width - 0.08, g + 0.64, g + 5.15, width, 0.73, SASKI_STONE)
	kit_shade(0.06, width - 0.06, g + 14.94, 0.19, SASKI_WALL)
	_wall(_w(0.0, 0.0), _w(width, 0.0), g - 0.9, g + 5.4, _b, SASKI_STONE)
	_wall(_w(0.0, 0.0), _w(width, 0.0), g + 5.4, g + SASKI_EAVE, _b, SASKI_WALL)


func _saski_roofs(side: float, ring: PackedVector2Array, court: PackedVector2Array) -> void:
	var g := _g
	kit_ledge_ring(ring, g + 0.08, 0.52, SASKI_STONE.darkened(0.17), 0.12)
	kit_ledge_ring(ring, g + 5.20, 0.2, SASKI_STONE.lightened(0.1), 0.18)
	kit_cornice_ring(ring, g + SASKI_EAVE - 0.35, SASKI_STONE, 0.35, 0.44)
	_cap_holes(ring, [court], g + SASKI_EAVE, SASKI_ROOF)
	_attic(ring, g + SASKI_EAVE, 1.0, SASKI_STONE)
	var half := (SASKI_WING_END - SASKI_HALF_GALLERY) * 0.5
	var centre := (SASKI_WING_END + SASKI_HALF_GALLERY) * 0.5 * side
	_hip(centre, 1.35, half - 0.3, 6.15, g + SASKI_EAVE, 0.95, SASKI_ROOF)
	_hip(centre, 31.6, half - 0.3, 6.1, g + SASKI_EAVE, 0.95, SASKI_ROOF)
	_hip(side * 25.3, 16.5, 4.7, 9.0, g + SASKI_EAVE, 0.95, SASKI_ROOF)
	_hip(side * 58.85, 16.5, 4.85, 9.0, g + SASKI_EAVE, 0.95, SASKI_ROOF)
	for at: Vector2 in [Vector2(38.0, 1.35), Vector2(53.0, 1.35),
			Vector2(34.0, 31.6), Vector2(50.0, 31.6)]:
		kit_chimney(side * at.x, at.y, g + 16.22, 1.23, SASKI_STONE.darkened(0.12))
const METRO_COURT_R := 25.4
## Centres of the three mapped bridges into the courtyard and of the roof plant.
const METRO_GATES := [Vector2(-806.8, -900.0), Vector2(-826.5, -949.5), Vector2(-775.2, -947.6)]
const METRO_BLOCKS := [Vector2(-832.6, -921.6), Vector2(-804.6, -963.0), Vector2(-775.4, -909.0)]
const METRO_BASE_H := 5.0
const METRO_H := 20.8
const METRO_RING_H := 24.1
const METRO_TOP_H := 27.9
const METRO_CROWN_H := 30.1
const METRO_CROWN_SIDES := 40
const METRO_UPPER_SETBACK := 4.35
const METRO_SETBACK := 2.4
const METRO_GATE_H := 6.6
const METRO_GATE_W := 6.0
const METRO_FIN_STEP := 2.4
const METRO_POST_STEP := 6.5
const METRO_GRANITE := Color("#777c80")
const METRO_GLASS := Color("#4a6b76")
const METRO_SKY_GLASS := Color("#93b4bb")
const METRO_SLAB := Color("#3f4347")
const METRO_SOFFIT := Color("#30353a")
const METRO_SLOT := Color("#b9c8ce")
const METRO_STONE := Color("#cdc6b8")
const METRO_SILVER := Color("#b9c0c3")
const METRO_ROOF := Color("#5e6163")
## The white floor edges between the court's glass ribbons.
const METRO_COURT_BAND := Color("#dfe5e6")
const METRO_UPPER_GLASS := Color("#56747f")
const METRO_EAVE := Color("#e6eaec")
const METRO_PLANT_WALL := Color("#dfe3e6")
const METRO_PLANT_ROOF := Color("#b4babd")
const METRO_LOUVRE := Color("#6d7276")
const METRO_CROWN := Color("#d9dde2")
const METRO_CROWN_INSIDE := Color("#c3c9d0")
const METRO_CROWN_POST := Color("#7b8288")
const METRO_CROWN_RIM := Color("#eceff1")
const METRO_PAVING := Color("#bcb7ac")
const METRO_LOBBY := Color("#8ba6b2")
const METRO_SHOPS := [Color("#b99a78"), Color("#8ba6b2"), Color("#c4a988"), Color("#7c8f98")]
const METRO_LAMP := Color("#c7e0f1")
const METRO_POOL := Color("#71848c")
const METRO_JET := Color("#e4eff2")
## Hotel Wiktoria. Both long bars are five room floors high. The two terraces are the
## podium roof, open to the sky either side of a central service spine.
const WIK_BASE_H := 8.3
const WIK_FLOOR_H := 3.3
const WIK_TOP := 26.35
const WIK_WHITE := Color("#e8e7e1")
const WIK_WINDOW := Color("#584d45")
const WIK_GLASS_BASE := Color("#44535a")
const WIK_CANOPY := Color("#3b3d3e")
const WIK_ROOF := Color("#696c74")
func _find_plac2() -> void:
	var metro := _landmark("Metropolitan")
	var hotel := _landmark("Sofitel Victoria")
	if era == 1930 or era == 2030:
		_find_reel_neighbours(metro, hotel)
	else:
		if metro.size() >= 3:
			_add_site("metropolitan", [metro])
			if not sites.is_empty() and sites[-1]["key"] == "metropolitan":
				sites[-1]["ring"] = _simplify(metro, 0.4)
		if hotel.size() >= 3:
			_add_site("wiktoria", [hotel])
			if not sites.is_empty() and sites[-1]["key"] == "wiktoria":
				sites[-1]["ring"] = _simplify(hotel, 0.8)
	# The mapped Dom bez Kantów outline covers only some wings. The whole ring replaces them all.
	if _landmark("Dom Bez Kantów").size() >= 3:
		_add_site("bez_kantow", [_krl_ring(false)])
		sites[-1]["courts"] = [_krl_ring(true)] as Array[PackedVector2Array]


## Metropolitan, Plac Piłsudskiego 1–3. The three gate notches in the mapped office outline
## carry recessed glazed links above a walk-through base (docs/landmarks/specs/metropolitan.md).
func _build_metropolitan(site: Dictionary) -> void:
	var ring := kit_ccw(site["ring"])
	ring.reverse()  # the kit's local u follows this winding with the street on the left
	var courtyard_y: float = map.terrain_height(METRO_COURT.x, METRO_COURT.y)
	_g = lerpf(_ground_under(ring), courtyard_y, 0.5)
	var court := _circle(METRO_COURT, METRO_COURT_R, 32)
	var exits := PackedVector2Array()
	var passages: Array[PackedVector2Array] = []
	for gate: Vector2 in METRO_GATES:
		var axis := (gate - METRO_COURT).normalized()
		var across := Vector2(-axis.y, axis.x) * METRO_GATE_W * 0.5
		var mouth := _exit_point(ring, METRO_COURT, axis, 120.0)
		var end := mouth + axis * 10.0
		exits.append(mouth)
		passages.append(PackedVector2Array([METRO_COURT - across, end - across, end + across, METRO_COURT + across]))
	_metro_street(ring, exits)
	_metro_ground(ring, court, passages, exits)
	_metro_court(court)
	_metro_roof(ring, court)


## The square and street wings share the fin pitch. At a gate the mapped notch is already
## recessed from the curved fin line, so its central edge takes only the pale link glazing.
func _metro_street(ring: PackedVector2Array, exits: PackedVector2Array) -> void:
	kit_night("office_rows")
	var run := 0.0
	var post := METRO_POST_STEP * 0.68
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front(a, b)
		var mid := a.lerp(b, 0.5)
		var gate := _metro_link(mid, _b, exits)
		var finned := _metro_clear(mid, exits, 4.4) or w > 9.0
		kit_flat(0.0)  # Profile: office_rows
		if gate:
			kit_curtain_grid(0.0, w, [_g + METRO_GATE_H, _g + 11.25, _g + 16.05, _g + METRO_H],
					maxi(1, roundi(w / 2.1)), METRO_SLOT, METRO_SILVER, [],
					pack_pane(PANE_OFFICE_ROOM, 0.12, 0.75), 0.055, 0.07, true)
			_collide_span(PackedVector2Array([a, b]), _g + METRO_GATE_H, _g + METRO_H, false)
		else:
			var glass := METRO_GLASS.lightened(0.055) if _b.y > 0.3 else METRO_GLASS
			var prev_out := _out(ring, ring[posmod(i - 1, ring.size())], a)
			var next_out := _out(ring, b, ring[(i + 2) % ring.size()])
			var mitres := Vector2(_a.dot(prev_out) / (1.0 + _b.dot(prev_out)),
					_a.dot(next_out) / (1.0 + _b.dot(next_out))) * 0.81
			kit_fin_curtain(w, run, _g + METRO_BASE_H, _g + METRO_H, 5, METRO_FIN_STEP,
					glass, METRO_SKY_GLASS, METRO_GRANITE, METRO_SLAB, finned, mitres)
			_wall(a, b, _g + METRO_BASE_H - 0.17, _g + METRO_BASE_H, _b, METRO_SOFFIT)
			_collide_span(PackedVector2Array([a, b]), _g + METRO_BASE_H, _g + METRO_H, false)
		while post < run + w:
			var u := clampf(post - run, 0.0, w)
			if not gate and _metro_clear(_w(u, 0.0), exits, 5.0):
				var p := _w(u, -0.85)
				var foot := _ground_under(_circle(p, 0.45, 8)) - 0.12
				kit_column(u, -0.85, foot, _g + METRO_BASE_H - 0.17, METRO_STONE, 0.45, Order.ROUND)
				_collide_span(_circle(p, 0.45, 8), foot, _g + METRO_BASE_H - 0.17)
				var start := maxf(0.0, u - 0.42)
				var end := minf(w, u + 0.42)
				var y := _g + METRO_BASE_H - 0.215
				kit_face(-0.32)
				kit_edge_line(Vector2(start, y), Vector2(end, y), METRO_LAMP, 0.10)
				kit_face(0.0)
			post += METRO_POST_STEP
		run += w


func _metro_clear(p: Vector2, exits: PackedVector2Array, gap: float) -> bool:
	for mouth in exits:
		if p.distance_squared_to(mouth) < gap * gap:
			return false
	return true


## The bridge end is the back edge of its notch, transverse to the passage.
func _metro_link(mid: Vector2, out: Vector2, exits: PackedVector2Array) -> bool:
	for mouth in exits:
		var axis := (mouth - METRO_COURT).normalized()
		if mid.distance_to(mouth) < 4.4 and absf((mid - mouth).dot(axis)) < 1.1 and out.dot(axis) > 0.78:
			return true
	return false


## Open the annulus to the three street mouths. The resulting pieces are ground-floor wings
## with their own inner, outer and passage walls, rather than a solid invisible perimeter.
func _metro_wings(outline: PackedVector2Array, court: PackedVector2Array,
		passages: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = [outline]
	for cut in passages:
		var next: Array[PackedVector2Array] = []
		for piece in pieces:
			next.append_array(Geometry2D.clip_polygons(piece, cut))
		pieces = next
	var wings: Array[PackedVector2Array] = []
	for piece in pieces:
		wings.append_array(Geometry2D.clip_polygons(piece, court))
	return wings


func _metro_ground(ring: PackedVector2Array, court: PackedVector2Array, passages: Array[PackedVector2Array],
		exits: PackedVector2Array) -> void:
	var lower := _largest(Geometry2D.offset_polygon(ring, -METRO_SETBACK, Geometry2D.JOIN_MITER))
	var soffit := _g + METRO_BASE_H - 0.17
	_mode = M_STONE
	for wing in _metro_wings(ring, court, passages):
		_soffit(wing, soffit, METRO_SOFFIT)
	for wing in _metro_wings(lower, court, passages):
		for i in wing.size():
			var a := wing[i]
			var b := wing[(i + 1) % wing.size()]
			var out := _out(wing, a, b)
			var w := kit_front_out(a, b, out)
			var mid := a.lerp(b, 0.5)
			var radial := (mid - METRO_COURT).normalized()
			var courtyard := radial.dot(out) < -0.80
			var foot := _ground_under(PackedVector2Array([a, mid, b])) - 0.15
			if absf(radial.dot(out)) < 0.26:
				_wall(a, b, foot, soffit, out, METRO_SLAB)
			elif not courtyard:
				# Cafés and lobbies between dark posts, each on its own hours, not one white band.
				kit_face(0.0)
				_wall(a, b, foot, soffit, out, METRO_SLAB)
				var n := maxi(1, roundi(w / METRO_POST_STEP))
				for k in n:
					var unit := (int(absf(a.x) + absf(a.y)) + k) % 4
					var glass: Color = METRO_SHOPS[unit]
					var rank := 0.8 if glass.b > glass.r else 0.7
					_kquad(w * k / n + 0.14, w * (k + 1) / n - 0.14, foot + 0.4, soffit - 0.3, 0.05, glass,
							pack_pane(PANE_LOBBY, 0.12 + 0.24 * unit, rank))
			else:
				kit_face(-0.12)
				kit_crown_band(foot, soffit, METRO_LOBBY)
				if courtyard:
					var y := soffit - 0.10
					kit_face(-0.055)
					kit_edge_line(Vector2(0.02, y), Vector2(w - 0.02, y), METRO_LAMP, 0.11)
			_collide_span(PackedVector2Array([a, b]), foot, soffit, false)
	for i in passages.size():
		var cut := passages[i]
		var axis := (exits[i] - METRO_COURT).normalized()
		var side := Vector2(-axis.y, axis.x)
		for piece in Geometry2D.intersect_polygons(ring, cut):
			for bridge in Geometry2D.clip_polygons(piece, court):
				_soffit(bridge, _g + METRO_GATE_H, METRO_SOFFIT)
				for k in bridge.size():
					var a := bridge[k]
					var b := bridge[(k + 1) % bridge.size()]
					if absf((b - a).normalized().dot(axis)) > 0.999:
						_wall(a, b, soffit, _g + METRO_GATE_H, _out(bridge, a, b), METRO_SOFFIT)
		# Real gaps between slender pavement posts admit walkers while keeping cars out.
		for k in range(-2, 3):
			var p := exits[i] - axis * 1.3 + side * k * 1.18
			var footprint := _circle(p, 0.12, 6)
			var foot := _ground_under(footprint)
			_prism(footprint, foot - 0.09, foot + 0.83, METRO_SLAB, METRO_SILVER, M_STONE, M_STONE)
			_collide_span(footprint, foot - 0.09, foot + 0.83)


func _metro_court(court: PackedVector2Array) -> void:
	var storey := (METRO_H - METRO_BASE_H) / 5.0
	_inside_wall(court, _g + METRO_BASE_H - 0.17, _g + METRO_BASE_H,
			METRO_SILVER.darkened(0.28), M_STONE)
	_inside_wall(court, _g + METRO_BASE_H, _g + METRO_H, METRO_COURT_BAND,
			skin_use(S_RIBBON, Use.OFFICE), 3.8 / storey)
	var gc: float = map.terrain_height(METRO_COURT.x, METRO_COURT.y)
	var water := _circle(METRO_COURT, 6.9, court.size())
	var middle := _circle(METRO_COURT, 16.0, court.size())
	_mode = M_STONE
	# Drape the apron between the flush fountain and the shop walls; the city ground is
	# higher at some of the court's doors than around the jets.
	var edges: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i in court.size():
		edges[0].append(Vector3(water[i].x, gc + 0.065, water[i].y))
		for j in range(1, 3):
			var p := middle[i] if j == 1 else court[i]
			edges[j].append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.045, p.y))
	for j in 2:
		for i in court.size():
			var next := (i + 1) % court.size()
			_quad(edges[j][i], edges[j][next], edges[j + 1][next], edges[j + 1][i], Vector3.UP, METRO_PAVING)
	_cap(water, gc + 0.065, METRO_POOL)
	for k in 6:
		var p := METRO_COURT + Vector2.from_angle(TAU * k / 6.0) * 4.2
		_beam(Vector3(p.x, gc + 0.065, p.y), Vector3(p.x, gc + 1.45, p.y), 0.12, METRO_JET)
	_beam(Vector3(METRO_COURT.x, gc + 0.065, METRO_COURT.y),
			Vector3(METRO_COURT.x, gc + 1.9, METRO_COURT.y), 0.15, METRO_JET)


func _metro_roof(ring: PackedVector2Array, court: PackedVector2Array) -> void:
	var deck := _g + METRO_H
	var roof := _g + METRO_RING_H
	var upper := _largest(Geometry2D.offset_polygon(ring, -METRO_UPPER_SETBACK, Geometry2D.JOIN_MITER))
	var eave := _largest(Geometry2D.offset_polygon(upper, 1.0, Geometry2D.JOIN_MITER))
	var roof_deck := _largest(Geometry2D.offset_polygon(eave, -0.45, Geometry2D.JOIN_MITER))
	var crown_r := METRO_COURT_R + 3.0
	var court_top := _circle(METRO_COURT, crown_r - 0.50, METRO_CROWN_SIDES)
	_mode = M_STONE
	_cap_holes(ring, [court], deck, METRO_ROOF)
	_prism(upper, deck, roof - 0.50, METRO_UPPER_GLASS, Color.TRANSPARENT, skin_use(S_MIRROR, Use.SERVICE))
	_inside_wall(court_top, deck, roof, METRO_UPPER_GLASS, skin_use(S_MIRROR, Use.SERVICE))
	_prism(eave, roof - 0.50, roof, METRO_EAVE, Color.TRANSPARENT, M_STONE)
	_cap_holes(eave, [upper], roof - 0.50, METRO_EAVE.darkened(0.15), true)
	_cap_holes(eave, [roof_deck], roof, METRO_EAVE)
	_cap_holes(roof_deck, [court_top], roof, METRO_ROOF)
	kit_panel_screen_ring(METRO_COURT, crown_r, roof, _g + METRO_CROWN_H, METRO_CROWN_SIDES,
			METRO_CROWN, METRO_CROWN_INSIDE, METRO_CROWN_POST, METRO_CROWN_RIM)
	_metro_plant(roof, crown_r, roof_deck)


## Each plant room spreads across its wing, with a straight round-ended outer wall and a
## concave inner wall that joins the screen. Four horizontal louvres cover the court half.
func _metro_plant(roof: float, crown_r: float, roof_deck: PackedVector2Array) -> void:
	var top := _g + METRO_TOP_H
	var screen := _circle(METRO_COURT, crown_r - 0.20, METRO_CROWN_SIDES)
	for mid: Vector2 in METRO_BLOCKS:
		var axis := (mid - METRO_COURT).normalized()
		kit_front(METRO_COURT, METRO_COURT + Vector2(axis.y, -axis.x))
		var core := _lpoly([[-8.0, crown_r - 4.0], [8.0, crown_r - 4.0],
				[11.2, crown_r + 8.0], [-11.2, crown_r + 8.0]])
		var rounded := _largest(Geometry2D.offset_polygon(core, 3.0, Geometry2D.JOIN_ROUND))
		var plant := _largest(Geometry2D.clip_polygons(_simplify(rounded, 0.14), screen))
		plant = _largest(Geometry2D.intersect_polygons(plant, roof_deck))
		_prism(plant, roof, top, METRO_PLANT_WALL, METRO_PLANT_ROOF, M_STONE, M_STONE)
		var grille := _largest(Geometry2D.offset_polygon(plant, -0.65, Geometry2D.JOIN_MITER))
		for i in 4:
			var slat := _rect(0.0, crown_r + 1.35 + i * 1.40, 12.5, 0.43)
			for strip in Geometry2D.intersect_polygons(grille, slat):
				_cap(strip, top + 0.035, METRO_LOUVRE.lightened(0.06 * (i % 2)))


## A wall round the inside of a ring (a courtyard), facing its middle, in `mode`.
func _inside_wall(ring: PackedVector2Array, y0: float, y1: float, col: Color, mode: float, scale_y := 1.0) -> void:
	var keep := _mode
	_mode = mode
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		var out := -_out(ring, a, b)
		if scale_y == 1.0:
			_wall(a, b, y0, y1, out, col, run)
		else:
			# Fit the painted spandrel rhythm to the measured floor height.
			var h := (y1 - y0) * scale_y
			_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
					Vector3(out.x, 0.0, out.y), col, Vector2(run, 0.0), Vector2(run + width, 0.0),
					Vector2(run + width, h), Vector2(run, h), h)
		run += width
	_mode = keep


## Where a ray from `c` along `d` last crosses a ring (its outer front), within `reach`.
func _exit_point(ring: PackedVector2Array, c: Vector2, d: Vector2, reach: float) -> Vector2:
	var best := c + d * reach
	var far := -1.0
	for i in ring.size():
		var hit: Variant = Geometry2D.segment_intersects_segment(c, c + d * reach, ring[i], ring[(i + 1) % ring.size()])
		if hit != null and (hit as Vector2).distance_to(c) > far:
			far = (hit as Vector2).distance_to(c)
			best = hit
	return best


## Vertical fins standing `depth` out from a ring's walls, one every `step` metres along it,
## `w` thick, from y0 to y1, with a top; none within `gap` of a point in `skip` (a doorway).
func _fins(ring: PackedVector2Array, y0: float, y1: float, step: float, w: float, depth: float, col: Color,
		skip: PackedVector2Array, gap: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var next := step * 0.5   # where the next fin stands, from the start of the current edge
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 0.01:
			continue
		var e := (b - a) / length
		var out := _out(ring, a, b)
		while next <= length:
			var p := a + e * next
			next += step
			var clear := true
			for s in skip:
				if p.distance_to(s) < gap:
					clear = false
					break
			if not clear:
				continue
			var p0 := p - e * w * 0.5
			var p1 := p + e * w * 0.5
			var q0 := p0 + out * depth
			var q1 := p1 + out * depth
			_wall(p0, q0, y0, y1, -e, col)
			_wall(q0, q1, y0, y1, out, col)
			_wall(q1, p1, y0, y1, e, col)
			_quad(Vector3(p0.x, y1, p0.y), Vector3(q0.x, y1, q0.y), Vector3(q1.x, y1, q1.y), Vector3(p1.x, y1, p1.y),
					Vector3.UP, col.lightened(0.06))
		next -= length
	_mode = keep


## Królewska is the long north edge. Set the frame at its west end, clear of the projecting
## canopy. Two narrow stair volumes flank the south bar at its ends.
func _build_wiktoria(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	_o = Vector2(-777.2, -648.5)
	_a = Vector2(0.9701, -0.2425).normalized()
	_b = Vector2(-_a.y, _a.x)
	_face = 0
	kit_night("hotel_grid")
	var y := _g + WIK_BASE_H
	var top := _g + WIK_TOP
	_prism(_rect(50.6, 25.5, 48.8, 24.0), _g - 0.6, y, WIK_GLASS_BASE, Color.TRANSPARENT, M_GLASS)
	_lbox(50.6, 25.5, 50.35, 25.45, y - 0.51, y, WIK_WHITE, M_STONE, Color("#655957"))
	for z: float in [7.25, 43.75]:
		_lbox(50.6, z, 50.35, 7.25, y, top, WIK_WHITE, M_STONE, WIK_ROOF)
		kit_roof_parapet(Rect2(0.25, z - 7.25, 100.7, 14.5), top, top, top + 0.34, WIK_WHITE, WIK_ROOF, 0.32)
		for x: float in [8.3, 16.4, 24.5, 76.7, 84.8, 92.9]:
			_lbox(x, z, 0.55, 0.74, top, top + 0.56, WIK_ROOF.lightened(0.32))
	_lbox(50.6, 25.5, 9.9, 11, y, top, WIK_WHITE, M_STONE, WIK_ROOF)
	_lbox(50.6, 26.8, 7.4, 12.13, top, top + 2.67, WIK_ROOF.lightened(0.15), M_STONE, WIK_ROOF)
	_lbox(50.6, 43.44, 22.9, 4.51, top, top + 2.04, WIK_ROOF.lightened(0.2), M_STONE, WIK_ROOF)
	for u: float in [31, 35, 66, 70]:
		_lbox(u, 43.5, 1.27, 1.67, top + 2.04, top + 2.5, WIK_CANOPY, M_STONE, WIK_GLASS_BASE)
	for k in 7:
		_prism(_circle(_w(44 + k * 2.2, 40.7), 0.84, 8), top + 2.04, top + 2.86,
				WIK_WHITE, WIK_CANOPY, M_STONE, M_STONE)
	for u: float in [-2.25, 103.45]:
		_lbox(u, 37.66, 2.5, 4.91, _g - 0.6, top + 0.14, WIK_WHITE, M_STONE, WIK_ROOF)
	# Only the west deck has a long grate. Three joints cross the east terrace.
	_lbox(20.4, 20.6, 14.5, 2.1, y, y + 0.21, WIK_CANOPY)
	for i in 28:
		_lbox(6.9 + i, 20.6, 0.085, 2.08, y + 0.21, y + 0.27, WIK_ROOF.lightened(0.3))
	for x: float in [74.4, 82.2, 90]:
		_lbox(x, 25.5, 0.17, 10.98, y, y + 0.09, WIK_ROOF.lightened(0.23))
	for z: float in [17, 21.7, 27.2, 33.5]:
		_lbox(47.2, z, 0.64, 0.81, top + 2.67, top + 3.09, WIK_CANOPY, M_STONE, WIK_ROOF.lightened(0.34))
	for side: float in [-1, 1]:
		var long_axis := _a
		var depth_axis := _b
		_a = depth_axis
		_b = long_axis * side
		# The end elevations have the joints of the stone panels but no room windows.
		var end_face := 100.95 if side > 0 else -0.25
		_wiktoria_panels(0, 14.5, end_face, 4)
		_wiktoria_panels(36.5, 51, end_face, 4)
		_wiktoria_panels(32.75, 42.57, end_face + 5, 3)
		_wiktoria_panels(14.5, 36.5, 60.5 if side > 0 else -40.7, 6)
		# The terrace sits on a dark ribbon of glass between pale spandrels.
		var podium := 99.4 if side > 0 else -1.8
		for h: float in [1.05, 3.47]:
			_kquad(1.5, 49.5, _g + h, _g + h + 0.92, podium + 0.05, WIK_WHITE)
		kit_face(60.5 if side > 0 else -40.7)
		kit_casements([18.26], [y + 1.21, y + 4.51, y + 7.81, y + 11.11, y + 14.41],
				2.05, 1.02, WIK_CANOPY, WIK_WINDOW, Bars.NONE)
		_a = long_axis
		_b = depth_axis * side
		kit_face(51.0 if side > 0 else 0.0)
		_wiktoria_rooms(0.25, 100.95, 26)
		kit_face(14.5 if side > 0 else -36.5)
		_wiktoria_rooms(0.25, 40.7, 10)
		kit_face(14.5 if side > 0 else -36.5)
		_wiktoria_rooms(60.5, 100.95, 10)
		_b = depth_axis
	# Deep glazing on the north side and an extended porte-cochère on two pairs of piers.
	_b = -_b
	kit_face(-1.5)
	kit_curtain_grid(1.8, 99.4, [_g + 0.28, _g + 4.14, y - 0.51], 40, WIK_GLASS_BASE, WIK_CANOPY,
			[], M_PAVILION, 0.12, 0.21, true)
	for x: float in [5.2, 21.3, 37.4, 53.5, 69.6, 85.7, 96]:
		_lbox(x, -0.83, 0.65, 0.77, _g - 0.7, y - 0.51, WIK_WHITE.darkened(0.15))
	_kbox(33.1, 81.7, -1.44, 7.45, _g + 4.07, _g + 4.69, WIK_CANOPY)
	for x: float in [34, 48.1, 66.7, 80.8]:
		_lbox(x, 6.56, 0.32, 0.43, _g - 0.5, _g + 4.07, WIK_WHITE)
	kit_face(7.45)
	_kquad(33.42, 81.38, _g + 4.18, _g + 4.33, 7.51, Color("#ead2a0"), M_LAMP)
	_collide(ring)


func _wiktoria_panels(start: float, end: float, face: float, count: int) -> void:
	var joint := WIK_WHITE.darkened(0.17)
	for k in range(1, count):
		var u := lerpf(start, end, float(k) / count)
		_kquad(u - 0.044, u + 0.044, _g + WIK_BASE_H, _g + WIK_TOP, face + 0.026, joint)
	for k in 5:
		var y := _g + WIK_BASE_H + k * WIK_FLOOR_H + 0.54
		_kquad(start, end, y, y + 0.078, face + 0.048, joint)


## Repeated white panels with a dark recess, a bronze pane and narrow projecting joint.
func _wiktoria_rooms(start: float, end: float, count: int) -> void:
	var pitch := (end - start) / count
	var bays: Array[float] = []
	for i in count:
		bays.append(start + pitch * (i + 0.5))
	for i in range(1, count):
		var u := start + pitch * i
		_kbox(u - 0.092, u + 0.092, _face - 0.12, _face + 0.18, _g + WIK_BASE_H, _g + WIK_TOP, WIK_WHITE.darkened(0.045))
	for floor_i in 5:
		var sill := _g + WIK_BASE_H + 1.21 + floor_i * WIK_FLOOR_H
		kit_casements(bays, [sill], 2.04, 1.06, WIK_CANOPY, WIK_WINDOW, Bars.NONE, false)
		kit_ledge(start, end, sill - 0.31, 0.17, WIK_WHITE, 0.26)
		kit_shade(start, end, sill - 0.31, 0.095, WIK_WHITE)
	kit_face(0)


# --- Interwar neighbours of Plac Piłsudskiego (promo reel) ---------------------------------------

const BRUHL_ORIGIN := Vector2(-916.0, -887.0)
const BRUHL_AXIS := Vector2(0.574, -0.819)
const BRUHL_WALL := Color("#e3d3ba")
const BRUHL_TRIM := Color("#aa8963")
const BRUHL_SASH := Color("#f4eee1")
const BRUHL_ROOF := Color("#55555a")
const BRUHL_COURT := Rect2(-15.2, 10.04, 30.5, 36.2)
const BRUHL_PLAN := [
	Rect2(-23.8, -10.7, 9.0, 21.4), Rect2(-14.88, -9.45, 8.0, 18.9),
	Rect2(-6.96, -9.49, 13.92, 19.55), Rect2(6.88, -9.37, 8.0, 18.82),
	Rect2(14.8, -10.76, 9.0, 21.4),
	Rect2(-23.7, 10.58, 8.6, 36.0), Rect2(15.12, 10.58, 8.6, 36.0),
]
const KROLEWSKA_AT := Vector2(-748.0, -704.0)
const KROLEWSKA_AXIS := Vector2(-0.883, 0.469)
const KRONENBERG_AT := Vector2(-753.0, -674.0)
const OSSOLINSKICH_AT := Vector2(-793.0, -901.0)
const OSSOLINSKICH_AXIS := Vector2(0.970, -0.243)
const WIERZBOWA_AT := Vector2(-856.0, -946.0)
const WIERZBOWA_AXIS := Vector2(0.819, 0.574)
const KROLEWSKA_STONE := Color("#ddc7a7")
const KROLEWSKA_TRIM := Color("#987052")
const KROLEWSKA_SASH := Color("#f1e8d4")
const NORTH_STONE := Color("#cfb99c")
const NORTH_TRIM := Color("#8e725d")
const NORTH_SASH := Color("#f1e6d2")

# Each row gives its plan, eaves and ridge, street bay weights and optional end bay weights.
# The first edge of each rectangle faces the street.
const KROLEWSKA_HOUSES := [
	[Rect2(0, 0, 37, 19), 18.5, 22.0, [1.1, 1, 1, 1.15, 1.15, 1, 1, 1.1], [1, 1, 1.15, 1.15, 1, 1]],
	[Rect2(37.12, 0.16, 21, 17), 17.1, 20.4, [1, 1, 1.3, 1, 1], []],
	[Rect2(58.24, 0.07, 33, 18), 16.0, 20.5, [1, 1, 1, 1.25, 1.25, 1, 1, 1], []],
	[Rect2(2.5, 18.93, 9, 11), 17.8, 20.1, [], []],
	[Rect2(43, 17.09, 6, 8), 13.6, 16.0, [], []],
]
const KRONENBERG_PLAN := [
	[Rect2(0, 0, 56, 23), 16.3, 22.4, [1.15, 1, 1, 1, 1.4, 1.4, 1, 1, 1, 1.15], [1.2, 1, 1, 1.2]],
	[Rect2(12, 22.92, 30, 18), 11.5, 14.3, [], []],
]
const WIERZBOWA_HOUSES := [
	[Rect2(0, -19, 22, 19), 13.5, 17.2, [1, 1, 1.3, 1, 1], []],
	[Rect2(22.14, -23, 25, 23.12), 15.4, 19.4, [1.1, 1, 1, 1, 1, 1.1], []],
	[Rect2(47.28, -24, 21, 24.05), 15.0, 19.5, [1, 1, 1, 1, 1], [1, 1.25, 1.25, 1]],
]
const OSSOLINSKICH_HOUSES := [
	[Rect2(9, -20, 18, 20), 16.0, 20.0, [1, 1, 1.2, 1, 1], []],
	[Rect2(27.14, -17.1, 19, 17), 13.8, 17.6, [1, 1.2, 1.2, 1], []],
	[Rect2(46.28, -18, 18, 18), 14.7, 18.6, [1.1, 1, 1, 1.1], []],
]


## Convert a plan rectangle to a world ring, without changing the facade frame.
func _reel_ring(at: Vector2, axis: Vector2, r: Rect2) -> PackedVector2Array:
	var depth := Vector2(-axis.y, axis.x)
	var start := at + axis * r.position.x + depth * r.position.y
	var u := axis * r.size.x
	var v := depth * r.size.y
	return PackedVector2Array([start, start + u, start + u + v, start + v])


func _find_reel_neighbours(metro: PackedVector2Array, hotel: PackedVector2Array) -> void:
	var bruhl: Array = []
	for rect: Rect2 in BRUHL_PLAN:
		bruhl.append(_reel_ring(BRUHL_ORIGIN, BRUHL_AXIS, rect))
	var south := _reel_zones(KROLEWSKA_AT, KROLEWSKA_AXIS, KROLEWSKA_HOUSES)
	south.append_array(_reel_zones(KRONENBERG_AT, -KROLEWSKA_AXIS, KRONENBERG_PLAN))
	var north := _reel_zones(WIERZBOWA_AT, WIERZBOWA_AXIS, WIERZBOWA_HOUSES)
	north.append_array(_reel_zones(OSSOLINSKICH_AT, OSSOLINSKICH_AXIS, OSSOLINSKICH_HOUSES))
	for ring: PackedVector2Array in bruhl + south + north:
		tree_free.append([ring, 0.0, _box_of([ring])])
		parked_free.append([ring, _box_of([ring])])
	var court := _reel_ring(BRUHL_ORIGIN, BRUHL_AXIS, BRUHL_COURT)
	tree_free.append([court, 0.0, _box_of([court])])
	parked_free.append([court, _box_of([court])])
	# Replacement is by the box centre of a LoD2 run, or the centre of an OSM part. Include
	# the modern plot hulls so recessed lobes and inner parts are removed with their models.
	var south_replacement := south.duplicate()
	var north_replacement := north.duplicate()
	if hotel.size() >= 3:
		south_replacement.append(Geometry2D.convex_hull(hotel))
	if metro.size() >= 3:
		north_replacement.append(Geometry2D.convex_hull(metro))
	_add_site("palac_bruhla", bruhl)
	_add_site("krolewska_1930", south_replacement)
	_add_site("plac_north_1930", north_replacement)


func _reel_zones(at: Vector2, axis: Vector2, houses: Array) -> Array:
	var rings: Array = []
	for house: Array in houses:
		rings.append(_reel_ring(at, axis, house[0]))
	return rings


## A roof's intermediate ring follows the bottom pitch of a mansard.
func _reel_hip(ring: PackedVector2Array, eaves: float, ridge: float, roof: Color, broken := false, peak := false) -> void:
	var a := ring[1] - ring[0]
	var b := ring[3] - ring[0]
	var c := _centre(ring)
	var u := a.normalized() * (0.22 if peak else maxf(0.22, (a.length() - b.length()) * 0.5))
	var v := b.normalized() * (0.22 if peak else maxf(0.22, (b.length() - a.length()) * 0.5))
	var top := PackedVector2Array([c - u - v, c + u - v, c + u + v, c - u + v])
	if broken:
		var knee := ring.duplicate()
		for i in knee.size():
			knee[i] = ring[i].lerp(top[i], 0.30)
		var knee_y := lerpf(eaves, ridge, 0.68)
		_frustum(ring, eaves, knee, knee_y, roof)
		_frustum(knee, knee_y, top, ridge, roof.lightened(0.12), roof)
	else:
		_frustum(ring, eaves, top, ridge, roof, roof)


func _build_palac_bruhla(site: Dictionary) -> void:
	_mode = M_STONE
	var ranges: Array = site["zone"]
	_g = map.terrain_height(BRUHL_ORIGIN.x, BRUHL_ORIGIN.y)
	kit_flood(FLOOD_CREAM)
	for i in ranges.size():
		var ring: PackedVector2Array = ranges[i]
		var wing := i >= 5
		var pavilion := i == 0 or i == 4
		var central := i == 2
		var roofline := 9.3 if wing else (15.8 if pavilion else 15.6)
		var ridge := 13.0 if wing else (25.0 if central else (22.7 if pavilion else 19.0))
		_prism(ring, minf(_g, _ground_under(ring)) - 0.4, _g + roofline, BRUHL_WALL, Color.TRANSPARENT)
		_reel_hip(_ring_out(ring, 0.17), _g + roofline, _g + ridge, BRUHL_ROOF, central or pavilion, pavilion)
		_collide(ring)
		if pavilion or central:
			kit_front(ring[0], ring[1])
			kit_chimney(ring[0].distance_to(ring[1]) * 0.5,
					ring[0].distance_to(ring[3]) * 0.5, _g + ridge - 0.14, 1.55 if pavilion else 0.65,
					BRUHL_ROOF.darkened(0.18), 0.26)
		for edge in 4:
			var end := edge % 2 == 1
			if not wing and end and not ((edge == 3 and i == 0) or (edge == 1 and i == 4)):
				continue
			var a := ring[edge]
			var b := ring[(edge + 1) % 4]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var rhythm := [1, 1]
			if wing and end:
				rhythm = [1.2, 1, 1, 1, 1, 1, 1.2] if edge == (1 if i == 5 else 3) else [1.2, 1, 1, 1, 1, 1.2]
			elif central:
				rhythm = [1, 1.12, 1]
			elif pavilion and not end or wing:
				rhythm = [1]
			var court := not wing and edge == 2
			_bruhl_elevation(width, rhythm, roofline, wing, pavilion and not end, court, central)
	_bruhl_gate()
	_bruhl_court()


func _bruhl_elevation(width: float, rhythm: Array, eaves: float, wing: bool,
		pavilion: bool, court: bool, central: bool) -> void:
	var bays := kit_rhythm(0.35, width - 0.35, rhythm)
	kit_night("public_dark")
	kit_ledge(0.09, width - 0.09, _g + 0.15, 0.62, BRUHL_TRIM, 0.18)
	kit_ledge(0.09, width - 0.09, _g + eaves - 0.42, 0.35, BRUHL_TRIM, 0.25)
	kit_shade(0.1, width - 0.1, _g + eaves - 0.43, 0.3, BRUHL_WALL)
	kit_ledge(0.10, width - 0.10, _g + (4.5 if wing else 5.2), 0.22, BRUHL_TRIM, 0.15)
	if not wing:
		kit_ledge(0.10, width - 0.10, _g + 9.65, 0.30, BRUHL_TRIM, 0.18)
	if court and central:
		kit_pediment(width * 0.5, width * 0.49, _g + eaves - 0.05, 2.2, BRUHL_WALL, BRUHL_TRIM,
				0.48, BRUHL_TRIM.lightened(0.2))
	for u: float in bays:
		if court and central:
			kit_gateway(u, _g + 0.8, 3.5, 0.98, BRUHL_TRIM)
		else:
			kit_casement(u, _g + 1.3, 2.0 if wing else 2.5, 0.88, BRUHL_SASH,
					PAL_GLASS_DARK, Bars.CROSS, true, BRUHL_TRIM)
		if wing:
			kit_casement(u, _g + 5.1, 1.8, 0.87, BRUHL_SASH, PAL_GLASS_DARK, Bars.MULLION)
		elif court:
			kit_tenement_window(u, _g + 6.0, 2.8, 1.12 if pavilion else 0.94, BRUHL_SASH,
					BRUHL_TRIM, Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)
		else:
			kit_casement(u, _g + 6.0, 2.8, 0.95, BRUHL_SASH, PAL_GLASS_DARK, Bars.CROSS)
		if pavilion:
			kit_lesenes(u - 1.55, u + 1.55, _g + 11.2, _g + 13.15, 2, BRUHL_TRIM, 0.70)
		elif not wing:
			kit_casement(u, _g + 11.3, 1.6, 0.77, BRUHL_SASH, PAL_GLASS_DARK, Bars.CROSS)
	if not wing:
		kit_lesenes(0.36, width - 0.36, _g + 5.54, _g + 9.60, 2, BRUHL_TRIM, 0.38)


func _bruhl_gate() -> void:
	var gate := _reel_ring(BRUHL_ORIGIN, BRUHL_AXIS, Rect2(-18.0, 46.25, 36.0, 0.5))
	kit_front(gate[0], gate[1])
	var iron := Color("#3f3a35")
	for u in [0.70, 13.9, 22.1, 35.30]:
		_kbox(u - 0.60, u + 0.60, -0.60, 0.60, _g - 0.35, _g + 5.34, BRUHL_WALL)
		_kbox(u - 0.73, u + 0.73, -0.70, 0.70, _g + 5.30, _g + 5.71, BRUHL_TRIM)
		# Faceted drapery, shoulders and head suggest the stone figures in silhouette.
		var base := _w(u, 0.0)
		var shoulder := base + _a * 0.16
		_frustum(_circle(base, 0.46, 6), _g + 5.71, _circle(shoulder, 0.27, 6),
				_g + 6.76, BRUHL_SASH)
		_frustum(_circle(shoulder, 0.27, 6), _g + 6.76, _circle(shoulder, 0.17, 6),
				_g + 7.10, BRUHL_WALL, BRUHL_WALL)
		_prism(_circle(shoulder + _a * 0.09, 0.16, 6), _g + 7.05, _g + 7.34, BRUHL_SASH, BRUHL_SASH)
	for span: Vector3 in [Vector3(1.2, 13.4, 3.6), Vector3(14.4, 21.6, 4.3), Vector3(22.6, 34.8, 3.6)]:
		_kbox(span.x, span.y, -0.16, 0.16, _g - 0.3, _g + 0.45, BRUHL_TRIM)
		for h in [0.54, span.z - 0.14]:
			_kbox(span.x, span.y, -0.10, 0.10, _g + h, _g + h + 0.10, iron)
		var bars := roundi((span.y - span.x) / 0.42)
		for j in bars:
			var u := lerpf(span.x, span.y, (j + 0.5) / bars)
			for side in [-1.0, 1.0]:
				_wall(_w(u - 0.05, 0.04 * side), _w(u + 0.05, 0.04 * side), _g + 0.44,
						_g + span.z + 0.06, _b * side, iron)


## The court paving follows the current grade between the wings.
func _bruhl_court() -> void:
	var grid := Vector2i(10, 12)
	var step := BRUHL_COURT.size / Vector2(grid)
	for u in grid.x:
		for v in grid.y:
			var cell := Rect2(BRUHL_COURT.position + Vector2(u, v) * step, step)
			var ring := _reel_ring(BRUHL_ORIGIN, BRUHL_AXIS, cell)
			var vertices := PackedVector3Array()
			for p: Vector2 in ring:
				vertices.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.18, p.y))
			_quad(vertices[0], vertices[1], vertices[2], vertices[3], Vector3.UP, Color("#b8ad97"))


func _build_krolewska_1930(_site: Dictionary) -> void:
	_reel_house_row(KROLEWSKA_AT, KROLEWSKA_AXIS, KROLEWSKA_HOUSES,
			[KROLEWSKA_STONE, KROLEWSKA_TRIM, KROLEWSKA_SASH], 0, 0, false)
	_reel_house_row(KRONENBERG_AT, -KROLEWSKA_AXIS, KRONENBERG_PLAN,
			[KROLEWSKA_STONE.lightened(0.08), KROLEWSKA_TRIM, KROLEWSKA_SASH], 0, -1, true)
	_mode = M_STONE
	var c := KROLEWSKA_AT + KROLEWSKA_AXIS * 75.0 + Vector2(-0.469, -0.883) * 20.0
	_g = map.terrain_height(c.x, c.y)
	var bay := _circle(c, 6.0, 12)
	_prism(bay, _g - 0.5, _g + 8.8, KROLEWSKA_STONE.darkened(0.08), Color.TRANSPARENT)
	_frustum(bay, _g + 8.8, _circle(c, 0.6, 12), _g + 11.3, BRUHL_ROOF, BRUHL_ROOF)
	_collide(bay)


func _build_plac_north_1930(_site: Dictionary) -> void:
	var colours := [NORTH_STONE, NORTH_TRIM, NORTH_SASH]
	_reel_house_row(WIERZBOWA_AT, WIERZBOWA_AXIS, WIERZBOWA_HOUSES, colours, 2, 2, false)
	_reel_house_row(OSSOLINSKICH_AT, OSSOLINSKICH_AXIS, OSSOLINSKICH_HOUSES, colours, 2, -1, false)


func _reel_house_row(at: Vector2, axis: Vector2, houses: Array, colours: Array, street_edge: int,
		balconies: int, mansard: bool) -> void:
	_mode = M_STONE
	for i in houses.size():
		var house: Array = houses[i]
		var ring := _reel_ring(at, axis, house[0])
		var stone: Color = colours[0].darkened(float(i % 3) * 0.062)
		var roof := BRUHL_ROOF.lerp(Color("#795a49"), float((i + 1) % 3) * 0.24)
		_g = _ground_under(ring)
		var eaves: float = house[1]
		var ridge: float = house[2]
		_prism(ring, _g - 0.35, _g + eaves, stone, Color.TRANSPARENT)
		_reel_hip(ring, _g + eaves, _g + ridge, roof, mansard and i == 0)
		_collide(ring)
		kit_front(ring[0], ring[1])
		kit_chimney(ring[0].distance_to(ring[1]) * 0.5, ring[0].distance_to(ring[3]) * 0.5,
				_g + ridge - 0.16, 0.95, colours[1])
		var malhome := i == 0 and balconies == 0
		var floors := 5 if malhome else (4 if eaves >= 13.0 else 3)
		var storey := (eaves - 4.4) / float(floors - 1)
		var rows: Array = []
		for f in range(floors - 1):
			rows.append(_g + 4.4 + f * storey)
		for edge in 4:
			var a := ring[edge]
			var b := ring[(edge + 1) % 4]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var rhythm: Array = house[3] if edge == street_edge else []
			# The first house of the south row faces the square on its east return.
			if edge == (3 if balconies == 0 else 1):
				rhythm = house[4]
			if rhythm.is_empty():
				if edge == 2 or width > 12.0:
					var rear: Array = []
					var count := maxi(1, roundi(width / 4.4))
					for j in count:
						rear.append(width * (j + 0.5) / count)
					kit_panes(rear, rows, 1.06, 1.6, PAL_GLASS_DARK)
				continue
			kit_flat(6.0)
			kit_night("flats_warm")
			var bays := kit_rhythm(0.3, width - 0.3, rhythm)
			var trim: Color = colours[1]
			var sash: Color = colours[2]
			kit_ledge(0.1, width - 0.1, _g + 0.15, 0.45, trim, 0.10)
			kit_ledge(0.1, width - 0.1, _g + 3.9, 0.25, trim, 0.15)
			kit_ledge(0.1, width - 0.1, _g + eaves - 0.32, 0.28, trim, 0.32)
			kit_shade(0.12, width - 0.12, _g + eaves - 0.35, 0.21, stone)
			for j in bays.size():
				var u := bays[j]
				var stairs := j == 0 and not mansard
				if stairs:
					kit_gateway(u, _g + 0.48, 2.6, 0.61, trim, false)
				else:
					kit_shopfront(u, _g + 0.55, _g + 2.80, 0.95, sash, PAL_GLASS_DARK, trim)
				for f in rows.size():
					var y: float = rows[f]
					if not stairs:
						if malhome and f == 0:
							kit_tenement_window(u, y, 1.95, 0.60, sash, trim, Head.GABLE, PAL_GLASS_DARK, Bars.CROSS)
						else:
							kit_casement(u, y, 1.96 if f == 0 else 1.64, 0.60, sash, PAL_GLASS_DARK,
									Bars.MULLION if f == 0 else Bars.NONE, f == 0, trim if f == 0 else Color.TRANSPARENT)
					if i == balconies and j in [bays.size() / 2 - 1, bays.size() / 2] and f < 3:
						kit_balcony_run(u - 0.93, u + 0.93, y - 0.17, Rail.SCREEN, trim, stone, 0.88, stone)
				if stairs:
					kit_stair_strip(u, rows[0], eaves + _g - 0.65, 0.50, sash, PAL_GLASS_DARK, storey)
			if malhome:
				for u in [width * 0.22, width * 0.39, width * 0.61, width * 0.78]:
					var base := _w(u, 0.13)
					_prism(_circle(base, 0.24, 6), _g + eaves - 0.20, _g + eaves + 0.36, trim, trim)


# --- Plac Małachowskiego and the Presidential Palace (2026-10-31) ------------------------------

## Zachęta (Stefan Szyller, 1898-1900): the white gallery on Plac Małachowskiego, its front to the
## east. A rusticated ground floor over a basement band, the upper floor of tall windows, a cornice
## and a balustrade; the end pavilions stand forward under acroteria; in the middle two pylons
## frame two giant columns before three doors, the attic with ARTIBVS over them and a pediment
## full of sculpture; steps between two candelabra. Behind, the top-lit halls under glass.
## Frame: u along the front from its north end (u < 0) to the church's side, +v out of the front.
const ZACHETA := Vector2(-833.4, -593.3)
const ZACHETA_AXIS := Vector2(0.3339, 0.9426)
const ZACHETA_TRIM := Color("#f7f3e9")
const ZACHETA_FRAME := Color("#e4e1d6")
const ZACHETA_COPPER := Color("#8da696")
const ZACHETA_WHITE := Color("#ebeae4")
const ZACHETA_BASE := Color("#bfb9ad")
const ZACHETA_COLUMN := Color("#948e84")
const ZACHETA_GLASS := Color("#3d4850")
const ZACHETA_DOOR := Color("#4a3328")
const ZACHETA_ROOF := Color("#8d9092")
const ZACHETA_SKY := Color("#82909d")
const ZACHETA_BAR := Color("#a9b4bd")
const ZACHETA_SCULPT := Color("#f4f3ee")
const ZACHETA_IRON := Color("#2f3331")


func _find_zacheta() -> void:
	var outline := _landmark("Zachęta")
	if outline.size() >= 3:
		_add_site("zacheta", [outline])
		if not sites.is_empty() and sites[-1]["key"] == "zacheta":
			sites[-1]["ring"] = outline


func _build_zacheta(site: Dictionary) -> void:
	_g = _ground_under(site["ring"])
	_o = ZACHETA
	_a = ZACHETA_AXIS.normalized()
	_b = Vector2(_a.y, -_a.x)
	_face = 0.0
	kit_night("public_dark")
	kit_flood(FLOOD_CREAM)
	kit_flood_wall(17.0)
	# The church and Królewska walls diverge from the axis of the portico.
	var plan := _lpoly([[-21, 0], [21, 0], [22.6, -2.4], [22.6, -9], [23.3, -9],
			[27, -46.6], [-20, -45.2], [-23.3, -43.3], [-26.7, -2.4], [-23.4, -2.4], [-22, -1.7]])
	var clear := Color(0, 0, 0, 0)
	_prism(plan, _g - 0.8, _g + 3.0, ZACHETA_BASE, clear, M_STONE)
	_prism(plan, _g + 3.0, _g + 16.3, ZACHETA_WHITE, ZACHETA_ROOF, M_STONE, M_STONE)
	for y: float in [3.0, 8.1, 14.7]:
		kit_ledge_ring(plan, _g + y, 0.55 if y > 14 else 0.32, ZACHETA_TRIM, 0.5 if y > 14 else 0.24)
	kit_ledge_ring(plan, _g + 16.24, 0.18, ZACHETA_TRIM, 0.16)
	_zacheta_roofs()
	_zacheta_portico()
	_collide(site["ring"])
	_collide(_rect(0, 2.1, 7.8, 2.1))
	# Recessed north end, Królewska, service front, church. Keep the blind gallery walls.
	for i: int in [8, 7, 5, 4]:
		var width := kit_front_out(plan[i], plan[i + 1], _out(plan, plan[i], plan[i + 1]))
		kit_night("public_dark")
		kit_shade(0, width, _g + 14.7, 0.32, ZACHETA_BASE)
		match i:
			8:
				_zacheta_arch(1.6, 9.55, 12.15)
				_kquad(0.7, 2.5, _g, _g + 3.8, 0.09, ZACHETA_DOOR)
			7:
				_zacheta_order(width, [3.3, 7, 10.7, 16.6, 20.3, 24, 30, 33.7, 37.4])
			5:
				_zacheta_service(width)
			4:
				# Three groups of pale recesses below a blind hall wall (h045).
				var axes := [2.85, 6.35, 9.85, 15.7, 19.2, 22.7, 28.7, 32.2]
				kit_casements(axes,
						[_g + 0.73], 1.22, 0.68, ZACHETA_FRAME, ZACHETA_GLASS, Bars.THIRDS)
				kit_shade(0, width, _g + 8.1, 0.34, ZACHETA_COLUMN)
				for x: float in axes:
					_zacheta_arch(x, 3.96, 5.94, true)
				for x: float in [0.78, 12.75, 25.7, width - 1.1]:
					_kbox(x - 0.72, x + 0.72, -0.1, 0.32, _g + 3.32, _g + 14.7, ZACHETA_TRIM)


## Two archivolts, a transom and a continuous mullion. The south ground-floor triplet is infilled.
func _zacheta_arch(u: float, sill: float, spring: float, blind := false, door := false) -> void:
	var hw := 1.06 if door else 0.84
	var at := _w(u, _face)
	var y := _g + sill
	var top := _g + spring
	_arch_panel(at, _a, _b, hw + 0.31, y - 0.12, top, ZACHETA_BASE, 0.06, M_STONE)
	_arch_panel(at, _a, _b, hw + 0.18, y, top, ZACHETA_TRIM, 0.1, M_STONE)
	var pane := ZACHETA_WHITE if blind else (ZACHETA_DOOR if door else ZACHETA_GLASS)
	_arch_panel(at, _a, _b, hw, y, top, pane, 0.14, M_STONE if blind or door else _lit_flat(u, y))
	var frame := ZACHETA_IRON if door else ZACHETA_FRAME
	_kquad(u - 0.065, u + 0.065, y, top + hw, _face + 0.18, frame)
	_kquad(u - hw, u + hw, top - 0.09, top + 0.04, _face + 0.21, frame)
	if door:
		for s: float in [-0.52, 0.52]:
			for h: float in [2.25, 3.7]:
				_kquad(u + s - 0.34, u + s + 0.34, _g + h, _g + h + 1.12, _face + 0.19, ZACHETA_DOOR.lightened(0.13))
	else:
		kit_ledge(u - 1.13, u + 1.13, y - 0.17, 0.17, ZACHETA_TRIM, 0.31)
		_kbox(u - 0.21, u + 0.21, _face - 0.06, _face + 0.27, top + 0.91, top + 1.35, ZACHETA_TRIM)


func _zacheta_order(width: float, bays: Array, front := false) -> void:
	var start := -width * 0.5 if front else 0.0
	for k in 9:
		var y := _g + 3.54 + k * 0.51
		_kquad(start, start + width, y, y + 0.065, 0.028, ZACHETA_BASE)
	for u: float in bays:
		if not front or absf(u) > 6:
			kit_casement(u, _g + 0.7, 1.18, 0.69, ZACHETA_FRAME, ZACHETA_GLASS, Bars.THIRDS)
			_zacheta_arch(u, 3.96, 5.94, front and u > 0)
		else:
			_zacheta_arch(u, 1.68, 5.82, false, true)
		_zacheta_arch(u, 9.55, 11.98)
		_kquad(u - 0.76, u + 0.76, _g + 8.55, _g + 9.26, 0.08, ZACHETA_BASE)
		_kquad(u - 0.63, u + 0.63, _g + 8.67, _g + 9.16, 0.12, ZACHETA_WHITE)
		if front and absf(u) < 6:
			continue
		if u != 9.9:
			kit_pilaster(u - 1.78, _g + 8.42, _g + 14.48, ZACHETA_TRIM, 0.44, 0.24)
		if u in [17.1, 10.7, 24.0, 37.4]:
			kit_pilaster(u + 1.78, _g + 8.42, _g + 14.48, ZACHETA_TRIM, 0.44, 0.24)


func _zacheta_service(width: float) -> void:
	for u: float in [1.1, 15.8, 30.5, width - 1.2]:
		_kbox(u - 0.8, u + 0.8, -0.15, 0.29, _g + 3.32, _g + 14.7, ZACHETA_TRIM)
	for x: float in [3.3, 18, 32.7]:
		var basement := [x, x + 9.36] if x < 4 else [x, x + 3.12, x + 6.24, x + 9.36]
		kit_casements(basement, [_g + 0.8], 1.2, 0.61, ZACHETA_FRAME, ZACHETA_GLASS, Bars.MULLION)
		if x < 4:
			for k in 4:
				_zacheta_arch(x + k * 3.12, 3.93, 6.12)
		else:
			_kquad(x - 1, x + 10.4, _g + 3.6, _g + 7.8, 0.05, ZACHETA_WHITE.darkened(0.04))
	_kquad(6.7, 9.1, _g, _g + 2.85, 0.09, ZACHETA_DOOR)
	kit_face(0.29)
	kit_casement(1.1, _g + 10.1, 2.6, 0.68, ZACHETA_FRAME, ZACHETA_GLASS)


func _zacheta_portico() -> void:
	var g := _g
	var light := ZACHETA_TRIM
	_zacheta_order(42, [-17.1, -13.5, -9.9, -4.1, 0, 4.1, 9.9, 13.5, 17.1], true)
	kit_shade(-21, 21, g + 14.7, 0.29, ZACHETA_BASE)
	for s: float in [-1.0, 1.0]:
		_lbox(s * 20.12, 0.16, 0.93, 0.38, g - 0.5, g + 16.95, ZACHETA_WHITE)
		_lbox(s * 20.12, 0.12, 1.06, 0.57, g + 14.48, g + 15.34, light)
		_pyramid(_rect(s * 20.12, 0.16, 0.82, 0.44), g + 16.95, g + 18.21, ZACHETA_SCULPT)
		for k in 9:
			var x := s * (9.3 + k * 1.14)
			_kquad(x - 0.4, x + 0.4, g + 15.5, g + 16, 0.065, ZACHETA_BASE)
			if k % 3 == 1:
				_lbox(x, 0, 0.2, 0.23, g + 15.25, g + 16.77, light)
				_pyramid(_rect(x, 0, 0.24, 0.27), g + 16.77, g + 17.16, light)
		_lbox(s * 7.0, 0.6, 1.6, 0.68, g - 0.5, g + 16.96, ZACHETA_WHITE)
		_lbox(s * 7.0, 1.18, 1.7, 0.36, g + 14.1, g + 15.2, light)
		_lbox(s * 2.2, 1.6, 0.9, 0.9, g - 0.5, g + 3.4, ZACHETA_BASE, M_STONE, light)
		_column(s * 2.2, 1.6, 0.62, g + 3.4, g + 15.2, ZACHETA_COLUMN)
		# a candelabrum on its pedestal before each pylon
		_lbox(s * 7.0, 3.0, 0.7, 0.7, g - 0.5, g + 2.2, ZACHETA_BASE, M_STONE, ZACHETA_BASE)
		_lbox(s * 7.0, 3.0, 0.14, 0.14, g + 2.2, g + 5.6, ZACHETA_IRON, M_STONE, ZACHETA_IRON)
		_lbox(s * 7.0, 3.0, 0.7, 0.12, g + 5.0, g + 5.2, ZACHETA_IRON, M_STONE, ZACHETA_IRON)
		for k: float in [-0.7, 0.0, 0.7]:
			_mode = M_LAMP
			_prism(_rect(s * 7.0 + k, 3.0, 0.16, 0.16), g + 5.2 if k != 0.0 else g + 5.6, g + 5.6 if k != 0.0 else g + 6.0,
					Color("#f3e3b0"), Color("#f3e3b0"), M_LAMP, M_LAMP)
			_mode = M_STONE
	_lbox(0.0, 1.0, 8.6, 1.5, g + 15.2, g + 16.4, light, M_STONE, light)
	_lbox(0.0, 0.9, 8.6, 1.3, g + 16.4, g + 18.4, ZACHETA_WHITE, M_STONE, light)
	_lbox(0.0, 1.0, 9.6, 1.5, g + 18.4, g + 18.8, light, M_STONE, light)
	var keep_a := _a
	var keep_b := _b
	# The pediment faces +v: swap the frame so _gable's u runs out of the front.
	_a = keep_b
	_b = -keep_a
	_gable(2.5, -0.5, 0.0, 9.6, g + 18.8, 4.2, ZACHETA_BASE, ZACHETA_COPPER, false)
	_a = -keep_a
	_b = keep_b
	kit_face(2.2)
	kit_letters("A R T I B V S", 0, g + 16.96, 0.84, Color("#a08a64"))
	kit_face(0)
	_a = keep_a
	# Low relief, with the heads and sloping folds standing clear of the shaded stone.
	for i in range(-5, 6):
		var x := i * 1.23
		var h := 3.33 - absf(x) * 0.415
		var lean := sin(i * 1.7) * 0.23
		var foot := _rect(x, 2.68, 0.61, 0.28)
		var shoulder := _rect(x + lean, 2.63, 0.43, 0.22)
		_frustum(foot, g + 18.8, shoulder, g + 18.8 + h * 0.71, ZACHETA_SCULPT, light)
		var centre := _w(x + lean, 2.69)
		var brow := _circle(centre, minf(0.32, h * 0.19), 7)
		_frustum(_circle(centre, 0.14, 7), g + 18.8 + h * 0.71, brow, g + 18.8 + h * 0.9, light)
		_frustum(brow, g + 18.8 + h * 0.9, _circle(centre, 0.11, 7), g + 18.8 + h, ZACHETA_SCULPT, light)
	_beam(Vector3(_w(-9.8, 2.85).x, g + 18.75, _w(-9.8, 2.85).y), Vector3(_w(0.0, 2.85).x, g + 23.1, _w(0.0, 2.85).y), 0.45, light)
	# (the right one 6 cm further out: the two meet at the apex, and coplanar faces flicker)
	_beam(Vector3(_w(9.8, 2.91).x, g + 18.75, _w(9.8, 2.91).y), Vector3(_w(0.0, 2.91).x, g + 23.1, _w(0.0, 2.91).y), 0.45, light)
	# steps
	for k in 7:
		_lbox(0.0, (4.2 - k * 0.55) * 0.5, 6.0, (4.2 - k * 0.55) * 0.5, g - 0.5, g + 0.24 * (k + 1), ZACHETA_BASE, M_STONE,
				ZACHETA_BASE.lightened(0.04))


## Hip planes carry inset roof windows. Interpolate their corners on the slope so that the
## copper border keeps its depth even where a pitch runs out at a diagonal valley.
func _zacheta_pitch(a: Vector2, b: Vector2, c: Vector2, d: Vector2, low: float, high: float, glass := true,
		high_end := 0.0, span := Vector2(0.1, 0.9)) -> void:
	var p := Vector3(a.x, _g + low, a.y)
	var q := Vector3(b.x, _g + low, b.y)
	var r := Vector3(c.x, _g + high, c.y)
	# A ridge between eaves that converge has to fall with them, or the pitch twists and cuts its glass.
	var s := Vector3(d.x, _g + (high_end if high_end > 0.0 else high), d.y)
	kit_seamed_pitch(p, q, r, s, ZACHETA_COPPER, 1.32)
	if glass:
		var lift := Vector3.UP * 0.09
		var left := p.lerp(r, 0.28) + lift
		var right := q.lerp(s, 0.28) + lift
		kit_seamed_pitch(left.lerp(right, span.x), left.lerp(right, span.y),
				r.lerp(s, span.x) + lift, r.lerp(s, span.y) + lift, ZACHETA_SKY, 0.78)


func _zacheta_roofs() -> void:
	var deck := _lpoly([[-26.2, -9], [23.3, -9], [27, -46.6], [-20, -45.2], [-23.3, -43.3]])
	_prism(deck, _g + 16.3, _g + 19.0, ZACHETA_WHITE, ZACHETA_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(deck, _g + 18.55, 0.45, ZACHETA_TRIM, 0.22)
	_flood = false  # only the walls are floodlit: the copper and the rooflight stay dark
	# New L-wing, with a tall strip just under the coping and plant behind the rooflight.
	for i: int in [2, 4]:
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		var dir := (b - a).normalized()
		var out := _out(deck, a, b)
		var count := 24 if i == 2 else 10
		for j in count:
			var mid := a + (b - a) * ((j + 0.5) / count if i == 2 else (j + 0.5) / 21.0)
			_wall(mid - dir * 0.59 + out * 0.06, mid + dir * 0.59 + out * 0.06,
					_g + 17.14, _g + 18.32, out, ZACHETA_GLASS)
	_lbox(-2.6, -30.6, 10.1, 7.25, _g + 19, _g + 21, ZACHETA_ROOF)
	kit_rooflight([_w(-12.7, -30.6), _w(7.5, -30.6)], _g + 21, 7.25, 3.45, 1.2, Color("#7f8fa0"), ZACHETA_BAR)
	for lantern: Array in [[Vector2(12.4, -4.9), Vector2(17.6, -4.9), 19.1, 2.3, 1.75], [Vector2(15.6, -17.2), Vector2(15.6, -10.4), 20.3, 3.7, 2.7]]:
		var ends: Array[Vector2] = [_w(lantern[0].x, lantern[0].y), _w(lantern[1].x, lantern[1].y)]
		kit_rooflight(PackedVector2Array(ends), _g + float(lantern[2]), lantern[3], lantern[4], 2.2, ZACHETA_SKY, ZACHETA_SKY.lightened(0.12))
	_lbox(-14.5, -30.6, 1.8, 7.2, _g + 19, _g + 21.05, ZACHETA_COPPER)
	for v: float in [-36, -33, -30, -27]:
		_lbox(-14.4, v, 0.56, 0.49, _g + 21.05, _g + 21.77, ZACHETA_ROOF)
	_lbox(-18.3, -28.5, 1.8, 2.4, _g + 19, _g + 20.5, ZACHETA_IRON)
	for v: float in [-29.9, -28.5, -27.1]:
		_prism(_circle(_w(-18.3, v), 0.61, 8), _g + 20.5, _g + 20.8, ZACHETA_BASE, ZACHETA_GLASS, M_STONE, M_STONE)
	for u: float in [-16, -10, -4, 2, 6]:
		_lbox(u, -40, 0.54, 0.4, _g + 19, _g + 19.82, ZACHETA_BASE)
	# Close the exposed gable ends down to the deck.
	_lbox(0, -4.84, 9.35, 4.36, _g + 16.3, _g + 18.8, ZACHETA_WHITE)
	_ktri(7.5, _g + 19, 23.3, _g + 19, 15.4, _g + 21.51, -9, ZACHETA_COPPER)
	var saved_a := _a
	var saved_b := _b
	_b = -saved_b
	_ktri(-9.35, _g + 18.8, 9.35, _g + 18.8, 0, _g + 23, 22.8, ZACHETA_COPPER)
	_a = saved_b
	for side: float in [-1, 1]:
		_b = saved_a * side
		_ktri(-9, _g + 19, -5, _g + 19.6, -5, _g + 19, 20.9, ZACHETA_COPPER)
		_kquad(-9, -5, _g + 16.3, _g + 19, 20.9, ZACHETA_COPPER)
		_ktri(-5, _g + 16.3, -5, _g + 19.6, -0.45, _g + 16.3, 20.9, ZACHETA_COPPER)
	_a = saved_a
	_b = saved_b
	# Long hall alongside the church. Its far end is a hip, its near end meets the cross roof.
	_zacheta_pitch(Vector2(26.9, -46.5), Vector2(23.3, -9), Vector2(16.8, -37.8), Vector2(15.4, -9), 19, 21.95, true, 21.51, Vector2(0.06, 0.66))
	_zacheta_pitch(Vector2(7.5, -45.95), Vector2(7.5, -9), Vector2(16.8, -37.8), Vector2(15.4, -9), 19, 21.95, true, 21.51, Vector2(0.06, 0.66))
	_zacheta_pitch(Vector2(7.5, -45.95), Vector2(26.9, -46.5), Vector2(16.8, -37.8), Vector2(16.8, -37.8), 19, 21.95, false)
	_zacheta_pitch(Vector2(-25, -22.8), Vector2(-26, -9), Vector2(-17, -16), Vector2(-17, -16), 19, 21.6, false)
	_zacheta_pitch(Vector2(-25, -22.8), Vector2(-6, -22.8), Vector2(-17, -16), Vector2(-6, -16), 19, 21.6, false)
	_zacheta_pitch(Vector2(-26, -9), Vector2(-6, -9), Vector2(-17, -16), Vector2(-6, -16), 19, 21.6)
	for s: float in [-1, 1]:
		_zacheta_pitch(Vector2(s * 9.35, -0.5), Vector2(s * 9.35, -22.8), Vector2(0, -0.5), Vector2(0, -22.8), 18.8, 23)
		_zacheta_pitch(Vector2(s * 9.35, -0.45), Vector2(s * 20.9, -0.45), Vector2(s * 9.35, -5), Vector2(s * 20.9, -5), 16.3, 19.6)
		_zacheta_pitch(Vector2(s * 9.35, -9), Vector2(s * 20.9, -9), Vector2(s * 9.35, -5), Vector2(s * 20.9, -5), 19, 19.6, false)
		for v: float in [-12, -20]:
			_lbox(s * 21.35, v, 0.4, 0.42, _g + 19, _g + 21.4, ZACHETA_BASE)
	_flood = true


# --- Filharmonia Narodowa and Teatr Polski ----------------------------------------------------

const PREZ := Vector2(-514.0, -1005.5)
const PREZ_AXIS := Vector2(-0.9089, 0.4170)
## Stone, roof and forecourt colours from the v2 parts table.
const PREZ_WALL := Color("#efe9da")
const PREZ_BASE := Color("#ddd6c4")
const PREZ_SLATE := Color("#7a7f84")  # mid grey, as the 3D Tiles views read it (Codex had #4a4e52, near black on the sheet)
const PREZ_PAVILION_ROOF := Color("#6b7275")
const PREZ_ARCH := Color("#4d4a42")
const PREZ_STATUES := Color("#e4ded0")
const PREZ_BRONZE := Color("#3a403c")
const PREZ_GRANITE := Color("#24262a")
const PREZ_LION := Color("#e6e0d2")
const PREZ_BOLLARD := Color("#ece6d8")
const PREZ_CHAIN := Color("#2a2c2e")
const PREZ_IRON := Color("#1f2224")
const PREZ_LANTERN := Color("#ffd9a0")
const PREZ_PLAQUE := Color("#f3ead6")
const PREZ_FLAG_WHITE := Color("#f2f2f2")
const PREZ_FLAG_RED := Color("#c8102e")
const PREZ_FRONT_U := 94.0
const PREZ_STATUE_U := 75.0
## The line of the hedge between the paved court and the monument's square (3D view, 2026-12-22).
const PREZ_FENCE_U := 57.0
const PREZ_PATINA := Color("#74877b")
const PREZ_GLAZING := Color("#a3bab2")
const PREZ_DOME := Color("#e3e3dc")
const PREZ_DOME_RIB := Color("#cfd2cd")
const PREZ_FLAT_ROOF := Color("#6f7272")
const PREZ_SLABS: Array[Color] = [Color("#cfcabe"), Color("#c7c2b6"), Color("#d4d0c5")]
const PREZ_SQUARE: Array[Color] = [Color("#c6c3ba"), Color("#cbc8bf"), Color("#c1beb5")]
const PREZ_SEAM := Color("#8d887d")
const PREZ_DOME_AT := Vector2(-18.0, -31.5)
const PREZ_WING_EAVE := 10.5
const PREZ_WING_RISE := 4.2
const PREZ_BAY := 3.6


func _find_prezydencki() -> void:
	var outline := _landmark("Pałac Prezydencki")
	if outline.size() < 3:
		return
	# The zone is the hull: the LoD2 model is one run round the forecourt, its centre in it.
	_add_site("prezydencki", [Geometry2D.convex_hull(outline)])
	if not sites.is_empty() and sites[-1]["key"] == "prezydencki":
		sites[-1]["ring"] = outline


## Presidential Palace, spec v2 (2026-11-27), a whole model around the mapped forecourt.
## Builds the main block and risalit, both wings and street pavilions, and the forecourt's
## monument, lions, bollards and inner gate. The existing hull replaces the LoD2 mass.
func _build_prezydencki(site: Dictionary) -> void:
	_prez_frame()
	var court := _w(40.0, 0.0)
	_g = map.terrain_height(court.x, court.y)
	_mode = M_STONE
	_prez_ground()
	_prez_main()
	_prez_annex()
	_prez_links()
	_prez_dome_pavilion()
	_prez_garden_gallery()
	_prez_risalit()
	_prez_wing(84.0, -40.5, -25.5, -25.5)
	_prez_wing(88.0, 23.0, 40.0, 23.0)
	_prez_pavilion(84.0, -41.1, -24.9, -24.9)
	_prez_pavilion(88.0, 23.0, 40.6, 23.0)
	_prez_bollards()
	for v: float in [-11.0, -7.0, 7.0, 11.0]:
		_prez_lion(v)
	_prez_inner_fence()
	_prez_sentries()
	_prez_statue_base()
	_prez_horse_rider()
	_prez_plaques()
	_collide(site["ring"])


## Restores the site axes after a facade pass. +u points to the street and -v to the north.
func _prez_frame() -> void:
	_o = PREZ
	_a = PREZ_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	kit_face(0.0)


## The base and the upper walls share a seam. Each footing follows the lowest ground on its edge.
func _prez_masonry(ring: PackedVector2Array, base: float, top: float, detailed: Array[int]) -> void:
	for i in ring.size():
		var from := ring[i]
		var to := ring[(i + 1) % ring.size()]
		var out := _out(ring, from, to)
		_mode = M_STONE
		_wall(from, to, _prez_footing(from, to), _g + base, out, PREZ_BASE)
		# Monument mode supplies windows on the outside walls. The authored fronts use plain stone.
		_mode = M_STONE if i in detailed else M_MONUMENT
		_wall(from, to, _g + base, _g + top, out, PREZ_WALL)
	_mode = M_STONE


## Sink the bottom of a wall below grade on the palace's downhill garden side.
func _prez_footing(from: Vector2, to: Vector2) -> float:
	var low := _g - 0.6
	var n := maxi(1, ceili(from.distance_to(to) / 8.0))
	for i in n + 1:
		var p := from.lerp(to, float(i) / n)
		low = minf(low, map.terrain_height(p.x, p.y) - 0.3)
	return low


## Three floors and a deep white attic above the rusticated base, under a green hipped roof. The
## block is only as wide as the court: the low links and the dome pavilion stand beside it.
func _prez_main() -> void:
	var ring := _urect(-25.0, 0.0, -24.0, 25.0)
	var from := _w(0.0, 42.0)
	var to := _w(0.0, -41.0)
	kit_front(from, to)
	# The visible bays each side of the risalit (front u = 42 - v). The panes share sill courses.
	for span: Vector2 in [Vector2(17.0, 28.0), Vector2(56.0, 66.0)]:
		kit_bands(span.x, span.y, _g, _g + 4.0, 0.98, PREZ_BASE)
		var bays: Array[float] = []
		var count := floori((span.y - span.x) / 1.85)
		for i in count:
			bays.append(lerpf(span.x, span.y, (i + 0.5) / count))
		kit_panes(bays, [_g + 1.0], 0.95, 2.1, PREZ_ARCH, 0.075)
		kit_panes(bays, [_g + 4.55], 1.05, 2.7, PAL_GLASS_DARK)
		kit_panes(bays, [_g + 8.0], 1.05, 2.2, PAL_GLASS_DARK)
		kit_panes(bays, [_g + 10.95], 1.0, 1.75, PAL_GLASS_DARK)
		kit_panes(bays, [_g + 13.55], 0.85, 0.95, PAL_GLASS_DARK)
		for sill: float in [4.35, 7.8, 10.75, 13.35]:
			kit_ledge(span.x, span.y, _g + sill, 0.13, PREZ_WALL)
		var pilaster := 22.4 if span.x < 28.0 else 61.4
		kit_pilaster(pilaster, _g + 4.18, _g + 13.21, PREZ_WALL, 0.42, 0.16)
		kit_face(0.14)
		kit_attic(span.x + 0.16, span.y - 0.1, _g + 15.5, PREZ_WALL, 2.0, Attic.WALL)
		kit_face(0.0)
	_prez_frame()
	_prez_masonry(ring, 4.0, 15.5, [1])
	kit_cornice_ring(ring, _g + 15.05, PREZ_WALL, 0.45, 0.4)
	_prez_roof(ring, _rect(-12.5, 0.5, 0.6, 14.0), _g + 15.5, _g + 20.5, PREZ_PATINA)
	for v: float in [-9.0, 11.0]:
		_lbox(-12.5, v, 0.5, 0.9, _g + 20.3, _g + 21.5, PREZ_WALL)
	# Skylights lie in the south hip, which rises 5 m from v -24 to the ridge's end at v -13.5.
	for u: float in [-16.0, -12.5, -9.0]:
		var lo := _g + 15.5 + 5.0 * 2.5 / 10.5 + 0.09
		var hi := _g + 15.5 + 5.0 * 4.3 / 10.5 + 0.09
		_quad(_prez_point(u - 0.8, -21.5, lo), _prez_point(u + 0.8, -21.5, lo),
				_prez_point(u + 0.8, -19.7, hi), _prez_point(u - 0.8, -19.7, hi), Vector3.UP, PAL_GLASS_DARK)
	# The two end bays stand forward on the garden side, each under its own low hip.
	for v: Vector2 in [Vector2(14.0, 25.0), Vector2(-24.0, -15.0)]:
		var bay := _urect(-26.5, -24.9, v.x, v.y)
		_prism(bay, _prez_footing(bay[0], bay[3]), _g + 15.5, PREZ_WALL, Color(0, 0, 0, 0), M_MONUMENT)
		kit_cornice_ring(bay, _g + 15.0, PREZ_WALL, 0.45, 0.3)
		_prez_roof(bay, _rect(-25.6, (v.x + v.y) * 0.5, 0.1, 1.5), _g + 15.5, _g + 17.0, PREZ_PATINA)
		_collide(bay)


## The low garden annex joins the south end of the main block under its own hip.
func _prez_annex() -> void:
	var ring := _urect(-25.0, -14.0, 42.0, 50.0)
	_prism(ring, _prez_footing(ring[3], ring[0]), _g + 12.0, PREZ_WALL, Color(0, 0, 0, 0), M_MONUMENT)
	kit_cornice_ring(ring, _g + 11.6, PREZ_WALL, 0.4, 0.3)
	_prez_roof(ring, _rect(-19.5, 46.0, 1.65, 0.15), _g + 12.0, _g + 15.0, PREZ_PATINA)


## The court's pale stone slabs in their grid and the lighter square round the monument, laid on
## the ground. They are unlit at night and give no roof for the helicopter.
func _prez_ground() -> void:
	var flood := _flood
	var no_roof := _no_roof
	_flood = false
	_no_roof = true
	_prez_slabs(Rect2(1.3, -25.3, 52.0, 48.2), Vector2(4.0, 3.0), PREZ_SLABS)
	# Beside the hedge strip (v -15..13) the paving runs on to the square.
	_prez_slabs(Rect2(53.3, -25.3, 8.0, 10.0), Vector2(4.0, 5.0), PREZ_SLABS)
	_prez_slabs(Rect2(53.3, 13.0, 8.0, 9.9), Vector2(4.0, 5.0), PREZ_SLABS)
	_prez_slabs(Rect2(61.3, -25.3, 30.0, 48.2), Vector2(5.0, 6.0), PREZ_SQUARE)
	# The monument stands on a low two-step platform.
	var at := _w(PREZ_STATUE_U, 0.0)
	var y: float = map.terrain_height(at.x, at.y)
	_lbox(PREZ_STATUE_U, 0.0, 7.6, 7.6, y - 0.4, y + 0.17, PREZ_SQUARE[2])
	_lbox(PREZ_STATUE_U, 0.0, 6.2, 6.2, y + 0.17, y + 0.26, PREZ_SLABS[2])
	_flood = flood
	_no_roof = no_roof


## A rectangle (u, v) of slabs of about `cell`, each with a seam along two of its sides.
func _prez_slabs(area: Rect2, cell: Vector2, tones: Array[Color]) -> void:
	var nu := maxi(1, roundi(area.size.x / cell.x))
	var nv := maxi(1, roundi(area.size.y / cell.y))
	var du := area.size.x / nu
	var dv := area.size.y / nv
	var seam := 0.16
	for i in nu:
		for j in nv:
			var u := area.position.x + i * du
			var v := area.position.y + j * dv
			_prez_slab(u, u + du - seam, v, v + dv - seam, tones[(i * 2 + j * 5 + i * j) % tones.size()])
			_prez_slab(u + du - seam, u + du, v, v + dv, PREZ_SEAM)
			_prez_slab(u, u + du - seam, v + dv - seam, v + dv, PREZ_SEAM)


func _prez_slab(u0: float, u1: float, v0: float, v1: float, col: Color) -> void:
	var points: Array[Vector3] = []
	for p in _urect(u0, u1, v0, v1):
		points.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.1, p.y))
	_quad(points[0], points[1], points[2], points[3], Vector3.UP, col)


## The lower green-roofed ranges that close the gaps beside the main block, to the north and
## between the main block, the south wing and the dome.
func _prez_links() -> void:
	for link: Array in [[-25.0, 0.0, 25.0, 42.0, 11.0], [-12.0, -0.05, -40.0, -23.9, 12.4]]:
		var ring := _urect(link[0], link[1], link[2], link[3])
		var top: float = _g + link[4]
		_prism(ring, _prez_footing(ring[0], ring[3]), top, PREZ_WALL, Color(0, 0, 0, 0), M_MONUMENT)
		kit_cornice_ring(ring, top - 0.4, PREZ_WALL, 0.4, 0.3)
		var half := Vector2(link[1] - link[0], link[3] - link[2]) * 0.5
		var mid := Vector2(link[0] + half.x, link[2] + half.y)
		var run := minf(half.x, half.y) - 0.2
		_prez_roof(ring, _rect(mid.x, mid.y, half.x - run, half.y - run), top, top + 1.8, PREZ_PATINA)
		_collide(ring)


## The white garden pavilion at the back, by the Bristol: two storeys with three tall round
## windows to the garden, a parapet, and a pale dome of ribbed rings on its flat roof.
func _prez_dome_pavilion() -> void:
	var ring := _urect(-24.2, -12.0, -39.0, -24.0)
	var foot := _prez_footing(ring[0], ring[3])
	_prism(ring, foot, _g + 9.6, PREZ_WALL.lightened(0.2), PREZ_FLAT_ROOF, M_STONE)
	kit_cornice_ring(ring, _g + 8.6, PREZ_WALL, 0.4, 0.35)
	for side: Array in [[-18.1, -38.82, 6.1, 0.18], [-18.1, -24.18, 6.1, 0.18],
			[-24.02, -31.5, 0.18, 7.1], [-12.18, -31.5, 0.18, 7.1]]:
		_lbox(side[0], side[1], side[2], side[3], _g + 9.6, _g + 10.5, PREZ_WALL)
	kit_front(_w(-24.2, -39.0), _w(-24.2, -24.0))
	for u: float in [3.2, 7.5, 11.8]:
		kit_round_window(_w(u, 0.035), _a, _b, _g + 4.6, _g + 6.7, 1.0, PREZ_WALL)
		kit_panes([u], [_g + 1.0], 1.6, 2.2, PAL_GLASS_DARK)
	_prez_frame()
	var c := PREZ_DOME_AT
	_frustum(_prez_circle(c, 5.2), _g + 9.6, _prez_circle(c, 5.1), _g + 10.3, PREZ_FLAT_ROOF.lightened(0.2),
			PREZ_DOME_RIB.darkened(0.15))
	var profile: Array[Vector2] = [Vector2(4.7, 10.3), Vector2(4.45, 11.4), Vector2(3.9, 12.3),
			Vector2(3.0, 13.1), Vector2(1.9, 13.65), Vector2(0.8, 13.95)]
	for i in profile.size() - 1:
		var lo := profile[i]
		var hi := profile[i + 1]
		# A narrow step at the foot of each ring draws the rib.
		_frustum(_prez_circle(c, lo.x), _g + lo.y, _prez_circle(c, lo.x - 0.04), _g + lo.y + 0.2, PREZ_DOME_RIB.darkened(0.12))
		_frustum(_prez_circle(c, lo.x - 0.04), _g + lo.y + 0.2, _prez_circle(c, hi.x), _g + hi.y,
				PREZ_DOME if i % 2 == 0 else PREZ_DOME_RIB)
	_pyramid(_prez_circle(c, 0.8), _g + 13.95, _g + 14.55, PREZ_DOME_RIB)
	_collide(ring)


func _prez_circle(at: Vector2, r: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in 16:
		var angle := TAU * i / 16.0
		ring.append(_w(at.x + r * cos(angle), at.y + r * sin(angle)))
	return ring


## The long low gallery along the garden front: a pale wall under a glazed lean-to roof.
func _prez_garden_gallery() -> void:
	var ring := _urect(-31.0, -25.05, -23.0, 23.0)
	var foot := _prez_footing(ring[0], ring[3])
	_prism(ring, foot, _g + 3.4, PREZ_BASE.darkened(0.1), Color(0, 0, 0, 0), M_STONE)
	var high := _g + 4.8
	var low := _g + 3.4
	_quad(_prez_point(-25.0, -23.3, high), _prez_point(-31.4, -23.3, low),
			_prez_point(-31.4, 23.3, low), _prez_point(-25.0, 23.3, high), Vector3.UP, PREZ_GLAZING)
	for i in 15:
		var v := -21.0 + i * 3.0
		_quad(_prez_point(-25.0, v - 0.09, high + 0.05), _prez_point(-31.4, v - 0.09, low + 0.05),
				_prez_point(-31.4, v + 0.09, low + 0.05), _prez_point(-25.0, v + 0.09, high + 0.05),
				Vector3.UP, PREZ_PATINA)
	for v: float in [-23.0, 23.0]:
		var out := _b * signf(v)
		_tri(_prez_point(-25.05, v, low), _prez_point(-31.0, v, low), _prez_point(-25.05, v, high - 0.02),
				Vector3(out.x, 0.0, out.y), PREZ_WALL, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	kit_front(_w(-31.0, -23.0), _w(-31.0, 23.0))
	var bays: Array[float] = []
	for i in 15:
		var u := 2.0 + i * 3.0
		if absf(u - 23.0) > 4.5:
			bays.append(u)
	kit_panes(bays, [_g + 0.9], 1.5, 1.8, PAL_GLASS_DARK)
	_prez_frame()
	var porch := _urect(-33.2, -30.95, -4.0, 4.0)
	_prism(porch, _prez_footing(porch[0], porch[3]), _g + 3.1, PREZ_WALL, Color(0, 0, 0, 0), M_STONE)
	_prez_roof(porch, _rect(-32.0, 0.0, 0.1, 3.0), _g + 3.1, _g + 4.0, PREZ_GLAZING)
	_collide(ring)
	_collide(porch)


## Both long wings use the same cadence on their courtyard faces and carry flat slate dormers.
func _prez_wing(length: float, v0: float, v1: float, court_v: float) -> void:
	var ring := _urect(0.0, length, v0, v1)
	var faces_positive_v := court_v == v1
	var from := _w(0.0 if faces_positive_v else length, court_v)
	var to := _w(length if faces_positive_v else 0.0, court_v)
	var width := kit_front(from, to)
	var count := floori(width / PREZ_BAY)
	var first := (width - (count - 1) * PREZ_BAY) * 0.5
	_prez_wing_gf(width, first, count)
	_prez_wing_upper(width, first, count)
	_prez_wing_lanterns(first, count)
	_prez_frame()
	_prez_masonry(ring, 4.2, PREZ_WING_EAVE, [2 if faces_positive_v else 0])
	kit_cornice_ring(ring, _g + 10.03, PREZ_WALL, 0.47, 0.45)
	_prez_wing_roof(length, v0, v1, court_v)


## The arches sit forward of the rustication so the horizontal grooves are behind the surrounds.
func _prez_wing_gf(width: float, first: float, count: int) -> void:
	kit_bands(0.04, width - 0.04, _g, _g + 4.2, 1.04, PREZ_BASE)
	for i in count:
		var u := first + i * PREZ_BAY
		kit_round_window(_w(u, 0.035), _a, _b, _g + 0.85, _g + 2.75, 0.7, PREZ_BASE.lightened(0.09))


## Individual heads and sills alternate with paired sash panes on continuous stone courses.
func _prez_wing_upper(width: float, first: float, count: int) -> void:
	kit_ledge(0.04, width - 0.04, _g + 4.38, 0.12, PREZ_WALL, 0.11)
	kit_ledge(0.04, width - 0.04, _g + 7.38, 0.15, PREZ_WALL, 0.11)
	kit_ledge(0.04, width - 0.04, _g + 9.9, 0.1, PREZ_WALL, 0.13)
	for i in count:
		var u := first + i * PREZ_BAY
		if i % 3 == 0:
			kit_window(u, _g + 4.7, 2.3, Win.SILL_HEAD, PREZ_WALL, PAL_GLASS_DARK, 0.65)
		else:
			kit_panes([u - 0.35, u + 0.35], [_g + 4.7], 0.6, 2.3, PAL_GLASS_DARK)
		if i % 3 == 1:
			kit_window(u, _g + 7.75, 1.9, Win.SILL_HEAD, PREZ_WALL, PAL_GLASS_DARK, 0.65)
		else:
			kit_panes([u - 0.35, u + 0.35], [_g + 7.75], 0.6, 1.9, PAL_GLASS_DARK)


## A shallow four-sided wall fixture with a dark iron hood over its warm, emissive glass.
func _prez_wing_lanterns(first: float, count: int) -> void:
	for i in range(0, count - 1, 2):
		var u := first + (i + 0.5) * PREZ_BAY
		var glass := _rect(u, 0.12, 0.12, 0.15)
		var hood := _rect(u, 0.12, 0.15, 0.15)
		_prism(glass, _g + 2.35, _g + 2.72, PREZ_LANTERN, Color(0, 0, 0, 0), M_LAMP)
		_pyramid(hood, _g + 2.72, _g + 2.85, PREZ_IRON)


## The dormers follow the central run of the hip, with their cheeks buried up the slope.
func _prez_wing_roof(length: float, v0: float, v1: float, court_v: float) -> void:
	var half_width := (v1 - v0) * 0.5
	var shoulder := half_width - 0.15
	var ridge := _rect(length * 0.5, (v0 + v1) * 0.5, length * 0.5 - shoulder, 0.15)
	_prez_roof(_urect(0.0, length, v0, v1), ridge, _g + PREZ_WING_EAVE,
			_g + PREZ_WING_EAVE + PREZ_WING_RISE, PREZ_SLATE)
	var inward := signf((v0 + v1) * 0.5 - court_v)
	var setback := 2.4
	var roof_y := _g + PREZ_WING_EAVE + PREZ_WING_RISE * setback / shoulder
	var from := _w(0.0 if inward < 0.0 else length, court_v + inward * setback)
	var to := _w(length if inward < 0.0 else 0.0, court_v + inward * setback)
	kit_front(from, to)
	var count := floori((length - half_width - 9.6) / (2.0 * PREZ_BAY)) + 1
	for i in count:
		var u := 9.6 + i * 2.0 * PREZ_BAY
		var front_left := _prez_point(u - 0.6, 0.0, roof_y + 1.0)
		var front_right := _prez_point(u + 0.6, 0.0, roof_y + 1.0)
		var back_left := _prez_point(u - 0.6, -2.0, roof_y + 1.0)
		var back_right := _prez_point(u + 0.6, -2.0, roof_y + 1.0)
		var foot := roof_y - 0.03
		var cheek := PREZ_SLATE.lightened(0.18)
		var along := Vector3(_a.x, 0.0, _a.y)
		_wall(_w(u - 0.6, 0.0), _w(u + 0.6, 0.0), foot, roof_y + 1.0, _b, cheek)
		_tri(front_left, back_left, _prez_point(u - 0.6, 0.0, foot), -along, cheek,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_tri(front_right, back_right, _prez_point(u + 0.6, 0.0, foot), along, cheek,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_quad(front_left, front_right, back_right, back_left, Vector3.UP, PREZ_SLATE.lightened(0.09))
		kit_panes([u], [roof_y + 0.18], 0.8, 0.58, PAL_GLASS_DARK)
	_prez_frame()


## A hip with roof UVs so the palace floodlight shader lights the walls below it.
func _prez_roof(eaves: PackedVector2Array, ridge: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	for i in eaves.size():
		var j := (i + 1) % eaves.size()
		var a := Vector3(eaves[i].x, y0, eaves[i].y)
		var b := Vector3(eaves[j].x, y0, eaves[j].y)
		var c := Vector3(ridge[j].x, y1, ridge[j].y)
		var d := Vector3(ridge[i].x, y1, ridge[i].y)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, col)
	_cap(ridge, y1, col)


## The pavilions continue the wings with two bays on the court and gables ending at the street.
func _prez_pavilion(start: float, v0: float, v1: float, court_v: float) -> void:
	var end := start + 8.0
	var ring := _urect(start, end, v0, v1)
	var faces_positive_v := court_v == v1
	var from := _w(start if faces_positive_v else end, court_v)
	var to := _w(end if faces_positive_v else start, court_v)
	kit_front(from, to)
	_prez_wing_gf(8.0, 2.2, 2)
	_prez_wing_upper(8.0, 2.2, 2)
	_prez_wing_lanterns(2.2, 2)
	_prez_frame()
	_prez_pavilion_front(end, v0, v1)
	_prez_masonry(ring, 4.2, 12.7, [1, 2 if faces_positive_v else 0])
	kit_cornice_ring(ring, _g + 12.0, PREZ_WALL, 0.7, 0.45)
	_gable(end, start - 0.05, (v0 + v1) * 0.5, (v1 - v0) * 0.5 + 0.35,
			_g + 12.7, 3.2, PREZ_WALL, PREZ_PAVILION_ROOF, true)


## The street temple front has pilasters rising past the three balcony bays to a plain tympanum.
func _prez_pavilion_front(end: float, v0: float, v1: float) -> void:
	var width := kit_front(_w(end, v1), _w(end, v0))
	var mid := width * 0.5
	kit_bands(0.04, width - 0.04, _g, _g + 4.2, 1.04, PREZ_BASE)
	kit_face(0.035)
	kit_door(mid, _g + 0.12, 3.34, 0.9, PREZ_BASE.lightened(0.09), PREZ_ARCH, true)
	kit_face(0.0)
	for x: float in [-2.65, 2.65]:
		kit_round_window(_w(mid + x, 0.035), _a, _b, _g + 0.85, _g + 2.75, 0.7, PREZ_BASE.lightened(0.09))
	for x: float in [-4.25, -1.35, 1.35, 4.25]:
		kit_pilaster(mid + x, _g + 4.15, _g + 11.66, PREZ_WALL, 0.72, 0.19)
	kit_ledge(mid - 4.85, mid + 4.85, _g + 11.65, 0.38, PREZ_WALL, 0.27)
	# The balcony's back overlaps the pilasters, which join it to the wall.
	kit_balcony(mid, _g + 4.69, 3.5, Balcony.IRON, PREZ_IRON, PREZ_WALL, 0.84)
	for x: float in [-6.1, -2.65, 0.0, 2.65, 6.1]:
		kit_panes([mid + x], [_g + 4.75], 1.18, 2.65, PAL_GLASS_DARK)
		kit_panes([mid + x], [_g + 8.4], 1.18, 2.08, PAL_GLASS_DARK)
	kit_pediment(mid, mid + 0.35, _g + 12.7, 3.2, PREZ_WALL, PREZ_PAVILION_ROOF, 0.38)
	_prez_frame()


## Seven dark arches under engaged Corinthian columns, with the centre of the balustrade stepped out.
func _prez_risalit() -> void:
	var ring := _urect(0.0, 1.2, -14.0, 14.0)
	kit_front(_w(1.2, 14.0), _w(1.2, -14.0))
	kit_bands(0.03, 27.97, _g, _g + 4.0, 0.98, PREZ_BASE)
	for u: float in [2.0, 6.0, 10.0, 14.0, 18.0, 22.0, 26.0]:
		_arch_panel(_w(u, 0.035), _a, _b, 1.22, _g + 0.12, _g + 2.4, PREZ_WALL, 0.03, M_STONE)
		_arch_panel(_w(u, 0.035), _a, _b, 1.1, _g + 0.2, _g + 2.4, PREZ_ARCH, 0.07, M_GLASS)
		kit_panes([u], [_g + 5.3], 1.4, 3.15, PAL_GLASS_DARK)
		kit_panes([u], [_g + 9.75], 1.4, 2.65, PAL_GLASS_DARK)
		kit_panes([u], [_g + 13.58], 1.1, 0.95, PAL_GLASS_DARK)
	kit_ledge(0.03, 27.97, _g + 4.0, 0.23, PREZ_WALL, 0.38)
	# The shafts remain engaged in the masonry at this depth.
	for u: float in [2.5, 7.1, 11.7, 16.3, 20.9, 25.5]:
		kit_column(u, 0.25, _g + 4.2, _g + 15.4, PREZ_WALL, 0.5, Order.CORINTHIAN)
	kit_cornice_ring(ring, _g + 15.78, PREZ_WALL, 0.62, 0.32)
	kit_face(0.08)
	kit_attic(0.06, 27.94, _g + 16.4, PREZ_WALL, 2.0, Attic.WALL)
	_prez_frame()
	_prez_masonry(ring, 4.0, 16.4, [1])
	# The risalit roof ties the crown back into the main roof slope.
	_cap(_urect(-1.2, 1.2, -14.0, 14.0), _g + 16.36, PREZ_PATINA)
	_prez_figures()
	_prez_flags()


## Stone figures on low square plinths accent the columns and the outer balustrade.
func _prez_figures() -> void:
	for v: float in [-19.0, -11.5, -6.9, -2.3, 2.3, 6.9, 11.5, 19.0]:
		var central := absf(v) < 14.0
		var u := 1.26 if central else 0.12
		var y := _g + (18.4 if central else 17.5)
		_lbox(u, v, 0.28, 0.29, y, y + 0.5, PREZ_WALL)
		_frustum(_rect(u, v, 0.2, 0.22), y + 0.5, _rect(u + 0.03, v, 0.15, 0.16),
				y + 1.98, PREZ_STATUES, PREZ_STATUES)
		_lbox(u + 0.06, v, 0.105, 0.11, y + 1.98, y + 2.4, PREZ_STATUES)


## Twin poles carry Polish flags in two horizontal bands, visible from either side.
func _prez_flags() -> void:
	for v: float in [-4.0, 4.0]:
		var foot := _g + 18.39
		var u := 1.06
		_beam(_prez_point(u, v, foot), _prez_point(u, v, foot + 6.0), 0.085, PREZ_FLAG_WHITE, false)
		_two_sided(_prez_point(u, v, foot + 5.32), _prez_point(u, v + 1.8, foot + 5.32),
				_prez_point(u, v + 1.8, foot + 5.87), _prez_point(u, v, foot + 5.87), PREZ_FLAG_WHITE)
		_two_sided(_prez_point(u, v, foot + 4.77), _prez_point(u, v + 1.8, foot + 4.77),
				_prez_point(u, v + 1.8, foot + 5.32), _prez_point(u, v, foot + 5.32), PREZ_FLAG_RED)


## Square bollards and three-segment chains replace the street fence and keep the entrance open.
func _prez_bollards() -> void:
	for row: Array in [[-25.0, -22.5, -18.0, -13.5, -9.0], [9.0, 13.5, 18.0, 22.5]]:
		for i in row.size():
			var v: float = row[i]
			_lbox(PREZ_FRONT_U, v, 0.225, 0.225, _g - 0.6, _g + 1.1, PREZ_BOLLARD)
			if i == 0:
				continue
			var prev: float = row[i - 1]
			var a := _prez_point(PREZ_FRONT_U, prev + 0.2, _g + 0.92)
			var b := _prez_point(PREZ_FRONT_U, lerpf(prev, v, 0.28), _g + 0.67)
			var c := _prez_point(PREZ_FRONT_U, lerpf(prev, v, 0.72), _g + 0.67)
			var d := _prez_point(PREZ_FRONT_U, v - 0.2, _g + 0.92)
			_beam(a, b, 0.058, PREZ_CHAIN, false)
			_beam(b, c, 0.058, PREZ_CHAIN, false)
			_beam(c, d, 0.058, PREZ_CHAIN, false)
		var first: float = row.front()
		var last: float = row.back()
		_collide(_urect(PREZ_FRONT_U - 0.17, PREZ_FRONT_U + 0.17, first, last))


## Each reclining lion faces the street, with its paws and tail lying on the long plinth.
func _prez_lion(v: float) -> void:
	var u := PREZ_FRONT_U
	var y := _g + 1.6
	var ring := _rect(u, v, 1.4, 0.65)
	_prism(_rect(u, v, 1.36, 0.61), _g - 0.65, y - 0.16, PREZ_BOLLARD, Color(0, 0, 0, 0))
	_prism(ring, y - 0.16, y, PREZ_LION, PREZ_LION)
	_frustum(_prez_oval_ring(u - 0.33, v, 0.875, 0.42), y,
			_prez_oval_ring(u - 0.23, v, 0.76, 0.31), y + 0.67, PREZ_LION, PREZ_LION)
	_frustum(_prez_oval_ring(u + 0.41, v, 0.37, 0.42), y + 0.2,
			_prez_oval_ring(u + 0.5, v, 0.36, 0.33), y + 0.98, PREZ_LION.darkened(0.07), PREZ_LION)
	_lbox(u + 0.81, v, 0.25, 0.24, y + 0.62, y + 1.01, PREZ_LION)
	_lbox(u + 1.04, v, 0.13, 0.154, y + 0.63, y + 0.81, PREZ_LION.lightened(0.04))
	for side: float in [-1.0, 1.0]:
		_lbox(u + 0.79, v + 0.235 * side, 0.405, 0.11, y, y + 0.23, PREZ_LION)
		_pyramid(_rect(u + 0.65, v + 0.18 * side, 0.073, 0.065), y + 0.97, y + 1.09, PREZ_LION)
	_beam(_prez_point(u - 1.08, v - 0.24, y + 0.35), _prez_point(u - 0.84, v - 0.49, y + 0.09), 0.11, PREZ_LION)
	_beam(_prez_point(u - 0.88, v - 0.49, y + 0.08), _prez_point(u - 0.29, v - 0.38, y + 0.07), 0.11, PREZ_LION)
	_collide(ring)


## The inner railings meet the wings and stop at dressed stone piers on either side of the drive.
func _prez_inner_fence() -> void:
	var u := PREZ_FENCE_U
	for span: Vector2 in [Vector2(-25.53, -5.44), Vector2(5.44, 23.03)]:
		for h: float in [0.45, 2.38]:
			_beam(_prez_point(u, span.x, _g + h), _prez_point(u, span.y, _g + h), 0.085, PREZ_IRON, false)
		var posts := ceili((span.y - span.x) / 2.2)
		for i in posts:
			var v := lerpf(span.x, span.y, (i + 0.5) / posts)
			_prism(_rect(u, v, 0.047, 0.047), _g - 0.55, _g + 2.49, PREZ_IRON, Color(0, 0, 0, 0))
			_mode = M_GOLD
			_pyramid(_rect(u, v, 0.061, 0.061), _g + 2.49, _g + 2.6, PAL_GOLD)
			_mode = M_STONE
			if i == posts - 1:
				continue
			var picket := lerpf(span.x, span.y, float(i + 1) / posts)
			_two_sided(_prez_point(u, picket - 0.028, _g + 0.45), _prez_point(u, picket + 0.028, _g + 0.45),
					_prez_point(u, picket + 0.028, _g + 2.4), _prez_point(u, picket - 0.028, _g + 2.4), PREZ_IRON)
		_collide(_urect(u - 0.14, u + 0.14, span.x, span.y))
	for v: float in [-5.5, 5.5]:
		_lbox(u, v, 0.5, 0.5, _g - 0.7, _g + 0.38, PREZ_BASE)
		_lbox(u, v, 0.4, 0.41, _g + 0.38, _g + 3.14, PREZ_WALL)
		_lbox(u, v, 0.51, 0.5, _g + 3.14, _g + 3.4, PREZ_WALL)
		_collide(_rect(u, v, 0.5, 0.5))


## Two small sentry boxes stand just inside the open gate below grey pyramid roofs.
func _prez_sentries() -> void:
	for v: float in [-7.0, 7.0]:
		var u := PREZ_FENCE_U - 2.0
		var ring := _rect(u, v, 0.7, 0.7)
		kit_front(_w(u + 0.7, v + 0.7), _w(u + 0.7, v - 0.7))
		kit_door(0.7, _g + 0.03, 1.83, 0.27, PREZ_WALL, PREZ_IRON)
		_prez_frame()
		_prism(ring, _g - 0.65, _g + 2.14, PREZ_WALL, Color(0, 0, 0, 0), M_MONUMENT)
		_pyramid(_rect(u, v, 0.77, 0.77), _g + 2.14, _g + 2.6, PREZ_PAVILION_ROOF)
		_collide(ring)


## Two low cream information panels stand on iron legs at the street side of the monument.
func _prez_plaques() -> void:
	for v: float in [-3.0, 3.0]:
		for dv: float in [-0.44, 0.44]:
			_lbox(88.0, v + dv, 0.055, 0.055, _g - 0.55, _g + 0.66, PREZ_IRON)
		_lbox(88.0, v, 0.055, 0.6, _g + 0.66, _g + 1.56, PREZ_PLAQUE, M_LAMP)


## The polished granite pedestal has a stepped foot and a lighter cap over its inscription band.
func _prez_statue_base() -> void:
	var u := PREZ_STATUE_U
	_lbox(u, 0.0, 2.6, 1.5, _g - 0.68, _g + 0.32, PREZ_GRANITE.lightened(0.09))
	_lbox(u, 0.0, 2.34, 1.3, _g + 0.32, _g + 3.9, PREZ_GRANITE)
	_lbox(u, 0.0, 2.48, 1.42, _g + 3.9, _g + 4.2, PREZ_GRANITE.lightened(0.14))
	_mode = M_STONE
	_wall(_w(u + 2.37, 0.73), _w(u + 2.37, -0.73), _g + 3.08, _g + 3.36, _a, PREZ_GRANITE.darkened(0.2))
	_collide(_rect(u, 0.0, 2.6, 1.5))


## The horse walks toward the street with one bent foreleg. The rider holds the sword low ahead.
func _prez_horse_rider() -> void:
	var u := PREZ_STATUE_U
	var y := _g + 4.2
	var bronze := PREZ_BRONZE
	var belly := _prez_oval_ring(u - 0.24, 0.0, 0.97, 0.33)
	var barrel := _prez_oval_ring(u - 0.27, 0.0, 1.06, 0.42)
	_frustum(belly, y + 0.99, barrel, y + 1.37, bronze)
	_frustum(barrel, y + 1.37, _prez_oval_ring(u - 0.27, 0.0, 0.89, 0.29), y + 1.84, bronze, bronze)
	for side: float in [-1.0, 1.0]:
		var v := side * 0.26
		var hoof := u - 0.85 - side * 0.28
		var hock := _prez_point(u - 1.04, v, y + 0.57)
		_beam(_prez_point(u - 0.94, v, y + 1.37), hock, 0.25, bronze)
		_beam(hock, _prez_point(hoof, v, y + 0.06), 0.13, bronze)
		_lbox(hoof, v, 0.1, 0.08, y, y + 0.11, bronze)
	var knee := _prez_point(u + 0.76, -0.24, y + 0.69)
	_beam(_prez_point(u + 0.51, -0.24, y + 1.34), knee, 0.21, bronze)
	_beam(knee, _prez_point(u + 0.97, -0.24, y + 0.34), 0.13, bronze)
	_beam(_prez_point(u + 0.44, 0.24, y + 1.36), _prez_point(u + 0.31, 0.24, y + 0.07), 0.17, bronze)
	_lbox(u + 0.31, 0.24, 0.105, 0.09, y, y + 0.11, bronze)
	var crest := _prez_oval_ring(u + 0.88, 0.0, 0.22, 0.18)
	_frustum(_prez_oval_ring(u + 0.56, 0.0, 0.47, 0.29), y + 1.28, crest, y + 2.44, bronze)
	_frustum(_prez_oval_ring(u + 1.21, 0.0, 0.25, 0.13), y + 1.88,
			_prez_oval_ring(u + 1.0, 0.0, 0.25, 0.19), y + 2.38, bronze, bronze)
	for v: float in [-0.13, 0.13]:
		_beam(_prez_point(u + 0.87, v, y + 2.29), _prez_point(u + 0.81, v, y + 2.61), 0.085, bronze)
	var tail := _prez_point(u - 1.35, 0.04, y + 0.86)
	_beam(_prez_point(u - 1.13, 0.0, y + 1.67), tail, 0.19, bronze)
	_beam(tail, _prez_point(u - 1.28, 0.18, y + 0.29), 0.14, bronze)
	var tunic := _prez_oval_ring(u - 0.26, 0.0, 0.23, 0.27)
	_frustum(tunic, y + 1.65, _prez_oval_ring(u - 0.22, 0.0, 0.17, 0.2), y + 1.98, bronze)
	_frustum(_prez_oval_ring(u - 0.22, 0.0, 0.17, 0.2), y + 1.98,
			_prez_oval_ring(u - 0.21, 0.0, 0.21, 0.28), y + 2.67, bronze, bronze)
	_frustum(_prez_oval_ring(u - 0.17, 0.0, 0.095, 0.095), y + 2.62,
			_prez_oval_ring(u - 0.13, 0.0, 0.15, 0.14), y + 2.83, bronze)
	_prism(_prez_oval_ring(u - 0.12, 0.0, 0.15, 0.14), y + 2.83, y + 3.15, bronze, bronze)
	for side: float in [-1.0, 1.0]:
		var v := side * 0.35
		var rider_knee := _prez_point(u + 0.11, v, y + 1.56)
		_beam(_prez_point(u - 0.27, v * 0.7, y + 1.86), rider_knee, 0.23, bronze)
		_beam(rider_knee, _prez_point(u - 0.04, v, y + 1.15), 0.13, bronze)
	_beam(_prez_point(u - 0.21, 0.2, y + 2.55), _prez_point(u + 0.77, 0.16, y + 2.11), 0.15, bronze)
	var hand := _prez_point(u + 0.28, -0.5, y + 2.14)
	_beam(_prez_point(u - 0.21, -0.21, y + 2.53), hand, 0.15, bronze)
	_beam(hand, _prez_point(u + 1.65, -0.59, y + 1.76), 0.056, bronze.lightened(0.12))


## Eight-point horizontal rings keep the animal silhouettes faceted at game scale.
func _prez_oval_ring(u: float, v: float, hu: float, hv: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in 8:
		var angle := TAU * i / 8.0
		ring.append(_w(u + hu * cos(angle), v + hv * sin(angle)))
	return ring


## A Palace-frame plan point lifted to an absolute height for beams and flag panels.
func _prez_point(u: float, v: float, y: float) -> Vector3:
	var pos := _w(u, v)
	return Vector3(pos.x, y, pos.y)

# --- Biuro Bezpieczeństwa Narodowego (docs/landmarks/specs/bbn.md) ---------------------------

const BBN_WALL := Color("#7e9488")
const BBN_BASE := Color("#53635b")
const BBN_FRAME := Color("#b8c7c0")
const BBN_GLASS := Color("#465a63")
const BBN_DECK := Color("#848080")
const BBN_PLANT := Color("#686e72")
const BBN_PLANT_WALL := Color("#afb5ae")
const BBN_EAVE := 10.6


func _find_bbn() -> void:
	var outline := _landmark("Biuro Bezpieczeństwa Narodowego")
	if outline.size() >= 3:
		_add_site("bbn", [outline])
		sites[-1]["replaces_photo_front"] = "b764"


## Karowa 10's low slab, southwest notch and inset roof block beside the palace garden.
func _build_bbn(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var deck := _g + BBN_EAVE
	var prior_flood := _flood
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		var forecourt := out.dot(Vector2(0.54, 0.84)) > 0.95 and width > 30.0
		if forecourt:
			kit_flood(FLOOD_WARM)
		_wall(a, b, _g - 0.9, _g + 2.45, out, BBN_BASE)
		_wall(a, b, _g + 2.45, deck, out, BBN_WALL)
		_flood = prior_flood
		if forecourt:
			_bbn_forecourt(width)
		elif out.dot(Vector2(0.84, -0.54)) > 0.92:
			var bays := kit_rhythm(1.2, width - 1.2, [1, 1, 1, 1, 1, 1, 1, 1, 1])
			for y: float in [_g + 5.92, _g + 7.26]:
				kit_ribbon(1.2, width - 1.2, y, 0.76, (width - 2.4) / bays.size(), BBN_FRAME, BBN_GLASS)
			kit_shade(0.18, width - 0.18, deck - 0.16, 0.20, BBN_WALL)
		elif out.dot(Vector2(-0.54, -0.84)) > 0.92 and width > 30.0:
			var bays := kit_rhythm(1.5, width - 1.5, [1.1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1.1])
			kit_casements(bays, [_g + 5.98, _g + 7.32], 0.82, 1.28, BBN_FRAME, BBN_GLASS, Bars.NONE, false)
			kit_shade(0.18, width - 0.18, deck - 0.16, 0.20, BBN_WALL)
		elif width > 9.0:
			kit_panes(_spread(1.6, width - 1.6, 2), [_g + 6.1, _g + 7.45], 1.35, 0.74, BBN_GLASS)
	_cap(ring, deck, BBN_DECK)
	var rim := Color("#aab1ac")
	var inner := _ring_out(ring, -0.28)
	_parapet(ring, deck, 0.30, rim)
	_strip(inner, ring, deck + 0.30, rim)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, deck + 0.30, -_out(inner, a, b), rim)
	_collide(ring)
	var origin := Vector2(-381.4, -1044.8)
	kit_front(origin, origin + Vector2(0.842, -0.539))
	# The plant bay is lower than the main block at its forecourt end.
	_lbox(18.6, -2.5, 5.3, 8.2, deck, _g + 13.3, BBN_PLANT_WALL, M_STONE, BBN_PLANT)
	_lbox(18.6, 7.3, 5.3, 1.4, deck, _g + 12.35, BBN_WALL, M_STONE, BBN_PLANT.darkened(0.12))
	var paint := Color("#ccc7ba")
	var pad := _lrect(Rect2(28.5, -8.0, 19.0, 16.0))
	_strip(_ring_out(pad, -0.42), pad, deck + 0.05, paint)
	for u: float in [36.45, 39.05]:
		_cap(_lrect(Rect2(u, -1.75, 0.5, 3.50)), deck + 0.05, paint)
	_cap(_lrect(Rect2(36.95, -0.25, 2.10, 0.5)), deck + 0.05, paint)


## The continuous strips over the arrival give way to narrow shutter-like bays by the lawn.
func _bbn_forecourt(width: float) -> void:
	var bays := kit_rhythm(1.0, width - 1.0,
			[1.15, 1, 1, 1, 1.15, -0.75, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var split := (bays[4] + bays[5]) * 0.5 - 0.55
	var sills := [_g + 5.76, _g + 7.03]
	for y: float in sills:
		kit_ribbon(0.85, split, y, 0.65, (split - 0.85) / 5.0, BBN_FRAME, BBN_GLASS)
	kit_casements(bays.slice(5), sills, 0.66, 0.92, BBN_FRAME, BBN_GLASS, Bars.NONE, false)
	for i in range(5, bays.size()):
		kit_lesenes(bays[i] - 1.38, bays[i] - 1.38, _g + 2.54, _g + 9.72,
				1, BBN_WALL.darkened(0.19), 0.26)
	kit_shade(0.16, width - 0.16, _g + BBN_EAVE - 0.17, 0.26, BBN_WALL)
	kit_curtain(1.35, split - 0.40, _g + 1.55, _g + 4.16, 2.8, 3.0,
			BBN_GLASS.darkened(0.18), BBN_BASE.darkened(0.26), BBN_FRAME)
	var entry := split - 2.35
	kit_canopy(entry, _g + 4.74, 1.95, 0.62, BBN_BASE, BBN_WALL)
	kit_face(0.10)
	# Broad stone mullions keep the forecourt panes legible even when their rooms are all lit.
	for i in range(1, 5):
		var pier := lerpf(1.35, split - 0.40, i / 5.0)
		kit_lesenes(pier, pier, _g + 1.53, _g + 4.17, 1, BBN_BASE, 0.28)
	kit_face(0.04)
	var ground := _g
	_g = ground + 1.18
	kit_lobby(entry - 1.25, entry + 1.25, 2.92, Color("#c6a37c"))
	_g = ground
	kit_face(0.17)
	kit_lesenes(entry, entry, _g + 1.28, _g + 4.10, 1, BBN_BASE, 0.14)


# --- Plac Piłsudskiego from photos (2026-11-02) ----------------------------------------------------

## The square's monuments and masts, from the reference set F's Mac gathered (refs/pilsudskiego/:
## 6 Commons photos and the GUGiK ortho; docs/landmarks/photo-reports/pilsudskiego.md), in place
## of the generic OSM pieces (tools/bake_monuments.py SKIP). Spec docs/landmarks/specs/plac_pilsudskiego.md.
## The paving's chequer is the ground shader's (`plac_at`). No humour on any of them.
## Pomnik Ofiar Tragedii Smoleńskiej 2010 (2018): a polished black stone stair seen from the side,
## sheer on the west, stepped down to the east, ~10 m tall, 4 m deep, 6 m long, on a low base of
## glass and water. The spot is the ortho's (OSM (-761, -736)).
const SMOLENSK := Vector2(-765.0, -737.0)
const SMOLENSK_BLACK := Color("#1e1e22")
const SMOLENSK_GLASS := Color("#2b3a42")
## Józef Piłsudski (Tadeusz Łodziana, 1995): the marshal in a greatcoat, both hands on the sabre, on
## a rough granite block; OSM's spot (in the ortho's censored part), facing the square.
const PILSUDSKI := Vector2(-673.3, -817.8)
## Lech Kaczyński (2021): a standing bronze on a stepped pedestal of dark granite, which OSM maps
## as two 2.5 m "buildings" (x -681.7..-672.3, z -768..-756.7) beside its statue node (-671.3,
## -762.7); the model replaces them. The report read a statue's shadow at (-745, -823): that is
## the Papal Cross's (OSM (-738, -817)).
const KACZYNSKI := Vector2(-677.0, -762.3)
const PLAC_CENTRE := Vector2(-780.0, -800.0)
const PLAC_BRONZE := Color("#4a4f46")
const PLAC_GRANITE := Color("#8f8d88")
const PLAC_DARK_GRANITE := Color("#2e3032")
## The masts round the paved field (photo 1: about ten thin poles), five along each long side.
const PLAC_MASTS := [Vector2(-832.0, -863.0), Vector2(-806.0, -864.0), Vector2(-780.0, -864.5), Vector2(-754.0, -865.0),
		Vector2(-741.0, -864.0), Vector2(-832.0, -741.0), Vector2(-806.0, -740.5), Vector2(-786.0, -740.0),
		Vector2(-744.0, -739.5), Vector2(-724.0, -739.0)]
const PLAC_MAST_H := 14.0


func _find_plac_photos() -> void:
	_add_site("smolensk", [_circle(SMOLENSK, 7.4, 12)])
	_add_site("pilsudski", [_circle(PILSUDSKI, 2.2, 10)])
	_add_site("kaczynski", [_circle(KACZYNSKI, 6.6, 12)])
	var zones: Array = []
	for p: Vector2 in PLAC_MASTS:
		zones.append(_circle(p, 0.4, 6))
	_add_site("plac_maszty", zones)
	_find_plac_centralny()


## The frame of a statue on `at` facing the square: +v towards it.
func _plac_frame(at: Vector2) -> void:
	_o = at
	_b = (PLAC_CENTRE - at).normalized()
	_a = Vector2(_b.y, -_b.x)


func _build_smolensk(_site: Dictionary) -> void:
	_o = SMOLENSK
	_a = Vector2(0.0, -1.0)  # u north along its 6 m length
	_b = Vector2(1.0, 0.0)   # +v east, where the steps come down
	_g = map.terrain_height(SMOLENSK.x, SMOLENSK.y)
	var g := _g
	_mode = M_STONE
	_lbox(0.0, 0.0, 4.5, 3.6, g - 0.4, g + 0.25, SMOLENSK_GLASS, M_STONE, SMOLENSK_GLASS.lightened(0.15))
	_lbox(0.0, 0.0, 3.4, 2.4, g + 0.25, g + 0.3, SMOLENSK_BLACK, M_STONE, Color("#4c6670"))  # the water film
	var steps := 8
	var rise := 9.7 / steps
	for k in steps:  # sheer at v = -2, each step 0.5 m shorter towards the east
		var v1 := 2.0 - 0.5 * k
		_lbox(0.0, (-2.0 + v1) * 0.5, 3.0, (v1 + 2.0) * 0.5, g + 0.3 + rise * k, g + 0.3 + rise * (k + 1),
				SMOLENSK_BLACK, M_STONE, SMOLENSK_BLACK.lightened(0.06))
	_collide(_rect(0.0, 0.0, 7.0, 7.0))  # a car keeps clear of the base (the check tests from its tallest cell, 4 m off the middle)


func _build_pilsudski(_site: Dictionary) -> void:
	_plac_frame(PILSUDSKI)
	_g = map.terrain_height(PILSUDSKI.x, PILSUDSKI.y)
	var g := _g
	_mode = M_STONE
	_lbox(0.0, 0.0, 1.6, 1.6, g - 0.3, g + 0.25, PLAC_GRANITE.darkened(0.1), M_STONE, PLAC_GRANITE)
	# the rough block, a little uneven, the lettering panel and the two eagle badges
	_frustum(_rect(0.0, 0.0, 1.3, 1.25), g + 0.25, _rect(0.05, 0.0, 1.15, 1.1), g + 3.1, PLAC_GRANITE, PLAC_GRANITE.lightened(0.05))
	_lbox(0.0, 1.2, 0.8, 0.04, g + 1.6, g + 2.4, PLAC_GRANITE.lightened(0.18), M_STONE, PLAC_GRANITE)
	for su: float in [-1.0, 1.0]:
		_lbox(su * 1.05, 1.12, 0.22, 0.06, g + 2.5, g + 2.95, PLAC_BRONZE, M_STONE, PLAC_BRONZE)
	_kp_figure(0.0, 0.0, g + 3.1, 3.4, PLAC_BRONZE)
	_lbox(0.0, 0.45, 0.05, 0.05, g + 3.1, g + 4.8, PLAC_BRONZE, M_STONE, PLAC_BRONZE)  # the sabre under his hands
	_lbox(0.0, 0.38, 0.22, 0.12, g + 4.7, g + 4.9, PLAC_BRONZE, M_STONE, PLAC_BRONZE)
	_collide(_rect(0.0, 0.0, 1.6, 1.6))


func _build_kaczynski(_site: Dictionary) -> void:
	_plac_frame(KACZYNSKI)
	_g = map.terrain_height(KACZYNSKI.x, KACZYNSKI.y)
	var g := _g
	_mode = M_STONE
	_lbox(0.0, 0.0, 4.8, 5.4, g - 0.3, g + 0.8, PLAC_DARK_GRANITE, M_STONE, PLAC_DARK_GRANITE.lightened(0.08))
	_lbox(0.0, 0.0, 3.4, 3.9, g + 0.8, g + 1.65, PLAC_DARK_GRANITE, M_STONE, PLAC_DARK_GRANITE.lightened(0.1))
	_lbox(0.0, 0.0, 2.0, 2.3, g + 1.65, g + 2.5, PLAC_DARK_GRANITE, M_STONE, PLAC_DARK_GRANITE.lightened(0.12))
	_kp_figure(0.0, 0.0, g + 2.5, 3.6, PLAC_BRONZE)
	_collide(_rect(0.0, 0.0, 4.8, 5.4))


func _build_plac_masts(_site: Dictionary) -> void:
	_mode = M_STONE
	for p: Vector2 in PLAC_MASTS:
		_g = map.terrain_height(p.x, p.y)
		var g := _g
		_prism(_circle(p, 0.28, 6), g - 0.3, g + 0.6, PLAC_GRANITE, PLAC_GRANITE, M_STONE, M_STONE)
		_frustum(_circle(p, 0.13, 6), g + 0.6, _circle(p, 0.08, 6), g + PLAC_MAST_H, Color("#9a9c9e"), Color("#9a9c9e"))
		_prism(_circle(p, 0.2, 6), g + PLAC_MAST_H, g + PLAC_MAST_H + 0.4, Color("#f4eedc"), Color("#f4eedc"), M_LAMP, M_LAMP)
		_o = p
		_a = Vector2(1.0, 0.0)
		_b = Vector2(0.0, 1.0)
		_collide(_rect(0.0, 0.0, 0.3, 0.3))
	_plac_lawn_edge()


## The masts' merged mesh also carries the chamfer at the lawn side of the paving border.
func _plac_lawn_edge() -> void:
	# Plan coordinates match plac_at() in ground.gdshader. Extra points follow terrain breaks.
	var east := Vector2(0.969445, -0.245307)
	var south := Vector2(-east.y, east.x)
	var origin := Vector2(-800.0, -790.0)
	var stone := Color("#8a8b86")
	var runs: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-79, -14.4), Vector2(-53.4, -14.4), Vector2(-44.5, -14.4),
			Vector2(-26, -14.4), Vector2(-26, -28.4), Vector2(-26, -36.3), Vector2(-26, -44.3),
			Vector2(-15.6, -44.3), Vector2(-10, -44.3), Vector2(-10, -53.6)]),
		PackedVector2Array([Vector2(5.6, -53.6), Vector2(69.6, -53.6)]),
		PackedVector2Array([Vector2(69.1, 63.3), Vector2(38.2, 63.3), Vector2(5.2, 63.3)]),
		PackedVector2Array([Vector2(-10, 63.3), Vector2(-10, 53.2), Vector2(-19.3, 53.2),
			Vector2(-26, 53.2), Vector2(-26, 41.2), Vector2(-26, 23.1), Vector2(-40.1, 23.1),
			Vector2(-61.3, 23.1), Vector2(-79, 23.1)]),
	]
	var saved_roof := _no_roof
	_no_roof = true
	for run: PackedVector2Array in runs:
		var top := PackedVector3Array()
		var foot := PackedVector3Array()
		for i in run.size():
			var p := run[i]
			var incoming := (p - run[maxi(i - 1, 0)]).normalized()
			var outgoing := (run[mini(i + 1, run.size() - 1)] - p).normalized()
			# Right-angle mitres use both outside normals. Straight segments share one.
			var d := (incoming + outgoing) / maxf(1.0, 1.0 + incoming.dot(outgoing))
			var a := origin + east * p.x + south * p.y
			var b := a + (east * d.y - south * d.x) * 0.22
			top.append(Vector3(a.x, map.terrain_height(a.x, a.y) + 0.10, a.y))
			foot.append(Vector3(b.x, map.terrain_height(b.x, b.y) - 0.06, b.y))
		for i in run.size() - 1:
			var normal := (top[i + 1] - top[i]).cross(foot[i] - top[i]).normalized()
			_quad(top[i], top[i + 1], foot[i + 1], foot[i], normal, stone)
	_no_roof = saved_roof


# --- Plac Centralny (F's photos, 2026-11-05; the tribune and the field's place, 2026-11-08) ---------

func _find_plac_centralny() -> void:
	_pcz_frame()
	var f := PCZ_FIELD
	_add_site("plac_centralny", [_rect(f.get_center().x, f.get_center().y, f.size.x * 0.5, f.size.y * 0.5)])
	_add_site("trybuna", [_rect(-2.0, 2.8, 12.6, 7.4)])
	var zones: Array = []
	for l: Array in PCZ_LAMPS:
		zones.append(_circle(_pcz_world(l[0], l[1]), 0.8, 6))
	_add_site("plac_centralny_lamps", zones)


# --- Dom bez Kantów and Królewska 2: the block on the square's south-east corner (2026-11-15) ---

## The long block between Królewska, the street along the square's east side, Tokarzewskiego-
## Karaszewicza and Krakowskie Przedmieście, round a courtyard (F's photos 2026-11-15, an
## orthophoto of the roofs; spec docs/landmarks/specs/bez_kantow.md). Two buildings stand in it:
## Dom bez Kantów (1933-35, the Ministry of Military Affairs' housing block, six storeys of pale
## sandstone over an arcade, every corner rounded: OpenStreetMap's outline holds its south-east
## wings) and, west of it, the cream plaster block of Królewska 2 (four storeys over a high
## rusticated arcade, the bowed corner on the square, LoD2's west and north wings). LoD2 draws
## only those two wings and a low strip for the east one; the whole ring is ours and replaces it.
## The frame is the block's own: s along the Królewska front (east-north-east), t north into the
## block, both in metres from the south-west corner of its bounding rectangle.
const KRL_O := Vector2(-650.7, -731.2)
const KRL_U := Vector2(0.9698, -0.2437)
const KRL_N := Vector2(-0.2437, -0.9698)
## The sandstone wings start where OpenStreetMap's outline of Dom bez Kantów meets the cream block:
## on the Królewska front at s 27.5, on the Tokarzewskiego-Karaszewicza front at s 69.3.
const KRL_SOUTH_AT := 27.5
const KRL_NORTH_AT := 69.3
const KRL_COURT := Rect2(22.0, 17.5, 56.0, 35.5)   # the courtyard: s 22..78, t 17.5..53 (LoD2's inner walls, the orthophoto)
const KRL_E_A := 21.8          # the cream block's eave over the ground (four storeys over the arcade)
const KRL_E_B := 25.9          # Dom bez Kantów's eave (LoD2's wings reach 22 to 26 m)
const KRL_PLASTER := Color("#e9e2cf")
const KRL_PLASTER_BASE := Color("#e4ddcb")
const KRL_STONE_A := Color("#d6c8a8")
const KRL_ASHLAR := Color("#cfcbbf")   # grey sandstone (3D Tiles 2026-12-13; it was warm #dac9a2)
const KRL_STONE_B := Color("#bdb9ad")
const KRL_GLASS := Color("#323a40")
const KRL_FRAME := Color("#ece7da")
const KRL_ROOF := Color("#6d7470")
## The outer outline in the block's frame (s, t): the south-west and north-west corners are the cream
## block's (LoD2), the rest is OpenStreetMap's outline of Dom bez Kantów (its rounded corners).
const KRL_OUTER := [
	[0.0, 8.0], [0.9, 4.7], [3.0, 2.3], [5.7, 0.8], [8.0, 0.0],
	[98.5, 0.8], [101.9, 1.6], [103.2, 2.3], [105.3, 4.5], [106.0, 5.8], [106.6, 8.7], [106.7, 10.0],
	[98.5, 58.7], [97.9, 62.2], [97.2, 64.9], [96.8, 66.3], [95.5, 68.8], [94.4, 69.8], [91.2, 71.4], [87.5, 71.6],
	[7.0, 71.9], [4.9, 71.4], [2.0, 69.9], [0.5, 67.7], [0.0, 64.9]]


## A point in the block's own frame, in the world.
func _krl_w(s: float, t: float) -> Vector2:
	return KRL_O + KRL_U * s + KRL_N * t


func _krl_st(p: Vector2) -> Vector2:
	var d := p - KRL_O
	return Vector2(d.dot(KRL_U), d.dot(KRL_N))


## The outer outline (`court` false) or the courtyard's (true), world metres.
func _krl_ring(court: bool) -> PackedVector2Array:
	var out := PackedVector2Array()
	if court:
		var r := KRL_COURT
		for q: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			out.append(_krl_w(q.x, q.y))
		return out
	for q: Array in KRL_OUTER:
		out.append(_krl_w(q[0], q[1]))
	return out


## Whether a point of the block (frame metres) is Dom bez Kantów's sandstone: the south front from
## s 27.5 on, the east wing, the north front from s 69.3 on.
func _krl_sandstone(st: Vector2) -> bool:
	if st.y < KRL_COURT.position.y + 5.0:
		return st.x >= KRL_SOUTH_AT
	if st.y > KRL_COURT.end.y - 5.0:
		return st.x >= KRL_NORTH_AT
	return st.x >= KRL_COURT.end.x - 5.0


func _krl_poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts:
		out.append(_krl_w(q[0], q[1]))
	return out


## The whole block from the outline, the courtyard and the two storey heights.
func _build_bez_kantow(_site: Dictionary) -> void:
	var outer := _krl_ring(false)
	_g = _ground_under(outer)
	var g := _g
	_mode = M_STONE
	# the roofs: the cream block at its eave, Dom bez Kantów at its own (the courtyard is left open)
	var cream := _largest(Geometry2D.intersect_polygons(outer, _krl_poly([[-1.0, -1.0], [KRL_SOUTH_AT, -1.0], [KRL_SOUTH_AT, 35.0],
			[KRL_NORTH_AT, 35.0], [KRL_NORTH_AT, 80.0], [-1.0, 80.0]])))
	var stone := _largest(Geometry2D.intersect_polygons(outer, _krl_poly([[KRL_SOUTH_AT, -1.0], [120.0, -1.0], [120.0, 80.0],
			[KRL_NORTH_AT, 80.0], [KRL_NORTH_AT, 35.0], [KRL_SOUTH_AT, 35.0]])))
	_cap(cream, g + KRL_E_A, KRL_ROOF)
	_cap(stone, g + KRL_E_B, KRL_ROOF)
	# where the sandstone wings stand over the cream ones: a step in the eave, facing west
	var west := -KRL_U
	_wall(_krl_w(KRL_SOUTH_AT, 0.0), _krl_w(KRL_SOUTH_AT, KRL_COURT.position.y), g + KRL_E_A, g + KRL_E_B, west, KRL_ASHLAR)
	_wall(_krl_w(KRL_NORTH_AT, KRL_COURT.end.y), _krl_w(KRL_NORTH_AT, 71.9), g + KRL_E_A, g + KRL_E_B, west, KRL_ASHLAR)
	_krl_faces(outer, false)
	_krl_faces(_krl_ring(true), true)
	_collide(outer)


## Every edge of a ring as a front: the walls, the arcade, the rows of panes, the string courses
## and the cornice. `court` faces turn into the courtyard and are plainer.
func _krl_faces(ring: PackedVector2Array, court: bool) -> void:
	var g := _g
	var n := ring.size()
	for k in n:
		var p := ring[k]
		var q := ring[(k + 1) % n]
		if p.distance_to(q) < 0.8:
			continue
		var out := _out(ring, p, q)
		if court:
			out = -out
		if (Vector2(-(q - p).y, (q - p).x)).dot(out) < 0.0:
			var tmp := p
			p = q
			q = tmp
		var mid := _krl_st((p + q) * 0.5)
		var sandstone := _krl_sandstone(mid)
		var e := g + (KRL_E_B if sandstone else KRL_E_A)
		var wall := KRL_ASHLAR if sandstone else KRL_PLASTER
		var stone := KRL_STONE_B if sandstone else KRL_STONE_A
		var base := KRL_ASHLAR.lightened(0.04) if sandstone else KRL_PLASTER_BASE
		# the walls: the ground floor in its paler base, then the upper floors; everything stands on them
		_wall(p, q, g - 1.0, g + 6.3, out, base)
		_wall(p, q, g + 6.3, e, out, wall)
		var le := kit_front(p, q)
		kit_face(0.0)
		var rows: Array = [g + 7.9, g + 11.0, g + 14.1, g + 17.2, g + 20.3] if sandstone else [g + 7.7, g + 10.9, g + 14.1, g + 17.3]
		var m := maxi(1, roundi(le / (3.4 if court else 3.1)))
		var cs: Array = []
		for i in m:
			cs.append((float(i) + 0.5) * le / float(m))
		if court:
			kit_panes(cs, [g + 1.3, g + 4.4] + rows, 1.3, 2.0, KRL_GLASS, 0.05)
			kit_cornice(0.0, le, e, stone, 0.4, 0.6)
			continue
		# ground floor: the pale base (walled above), a string course over it, the arches along every front
		kit_ledge(0.0, le, g + 6.3, 0.35, stone, 0.2)
		var na := maxi(1, roundi(le / 6.0))
		var hw := minf(1.6, le / float(na) * 0.3)
		for i in na:
			_arch_win(_w((float(i) + 0.5) * le / float(na), 0.0), _a, _b, hw, g + 0.5, g + 4.3, KRL_GLASS)
		# the upper floors: a pale frame behind each pane, a sill band under each row
		kit_panes(cs, rows, 1.5, 2.2, KRL_FRAME, 0.04)
		kit_panes(cs, rows, 1.2, 1.9, KRL_GLASS, 0.07)
		for yr in rows:
			kit_ledge(0.0, le, float(yr) - 0.25, 0.18, stone, 0.12)
		if sandstone:
			kit_ledge(0.0, le, g + 13.0, 0.4, stone, 0.25)  # the heavy string course under the third floor
			kit_panes(cs, [g + 24.2], 0.9, 0.45, KRL_GLASS, 0.05)  # the slit windows of the attic
		elif le < 8.0:
			# small stone balustrades under the first floor's windows on the bowed corner
			for cu in cs:
				_kbox(float(cu) - 1.0, float(cu) + 1.0, 0.0, 0.4, g + 7.0, g + 7.85, stone.lightened(0.05))
		kit_cornice(0.0, le, e, stone, 0.5, 0.9)


# --- Pałac Brühla, June 2026 excavation (docs/landmarks/specs/bruhl_dig.md) -------------------

const DIG_ORIGIN := Vector2(-895.0, -864.0)
const DIG_RIM := [
	Vector2(-936, -938), Vector2(-915, -937), Vector2(-856, -893),
	Vector2(-845, -851), Vector2(-835, -801), Vector2(-877, -790),
	Vector2(-897, -841), Vector2(-924, -875), Vector2(-947, -886),
]
const DIG_DEPTH := 2.3
const DIG_DATUM := Vector2(-838.0, -890.0)
# Dry excavation sand, weathered brick and pale concrete from the 3 June photo set.
const DIG_SAND := Color("#bdb098")
const DIG_BANK := Color("#96846e")
const DIG_BRICK := Color("#9d5b48")
const DIG_MORTAR := Color("#b3967f")
const DIG_CONCRETE := Color("#a6a398")
const DIG_STEEL := Color("#92999b")
const DIG_YELLOW := Color("#dea72c")
const DIG_TRODDEN := Color("#a39683")
const DIG_RUBBLE := Color("#aaa397")
# Low, irregular patches on the sand: centre u/v and radii along and across the plot.
const DIG_SOIL_PATCHES := [
	Vector4(-9, -42, 13, 18), Vector4(-12, -16, 5, 15),
	Vector4(31, -2, 5.2, 8.7), Vector4(10, 26, 6.5, 12), Vector4(19, 56, 9, 7.5),
	Vector4(16, -16, 7.2, 5.0), Vector4(16, 9.0, 4.5, 3.8),
	Vector4(30, 27.5, 5, 4.0), Vector4(7.0, 43, 3.2, 5.0), Vector4(-17, -28, 5.2, 5.7),
]
# Low parallel runs and short returns. Each row is local centre u/v, half-width/depth and height.
const DIG_CELLARS := [
	[9.0, -25.0, 21.0, 0.52, 0.86], [28.9, -25.0, 1.1, 0.54, 0.72],
	[0.0, -9.5, 13.0, 0.44, 1.04], [26.5, -9.5, 9.6, 0.48, 0.76],
	[12.0, 7.5, 16.5, 0.49, 1.20], [34.0, 7.5, 3.5, 0.52, 1.03],
	[12.4, 24.0, 11.2, 0.48, 0.83], [31.2, 24.0, 6.2, 0.41, 0.68],
	[16.0, 42.0, 13.0, 0.44, 1.21], [31.1, 56.2, 7.0, 0.45, 0.61],
	[-11.0, -17.2, 0.46, 7.2, 0.96], [4.5, -17.2, 0.43, 7.2, 0.77],
	[26.1, -17.2, 0.45, 7.2, 0.95],
	[0.8, -1.3, 0.43, 7.6, 0.83], [21.0, -1.3, 0.47, 7.6, 1.09],
	[36.5, -0.8, 0.43, 7.7, 0.91], [5.2, 15.7, 0.51, 7.7, 0.89],
	[27.5, 14.8, 0.53, 6.8, 1.23], [13.5, 33.0, 0.44, 8.5, 0.93],
	[32.0, 35.9, 0.47, 10.4, 0.86], [4.6, 49.2, 0.47, 6.7, 0.71],
	[23.2, 48.5, 0.49, 5.9, 0.86],
]


## Install the site and its terrain cut while the city is finding landmarks, before any
## sector drapes grass or builds its ground. The fence stands outside the grown cut.
func _find_bruhl_dig() -> void:
	var ring := PackedVector2Array(DIG_RIM)
	_add_site("bruhl_dig", [ring])
	tree_free.append([ring, 0, _box_of([ring])])
	install_dig_cut(map)


## The dig's terrain cut as one more entry on `map`'s sunken list (map_builder.gd SUNKEN's
## form). Both city paths call it: the runtime city while it finds landmarks, the prebuilt one
## from map_builder.restore_heights, so the two lower the same ground (bake_city's height
## parity check failed by 3.4 m at the dig when only the runtime path cut it, 2026-12-03).
## Only in 2026: the reel's other eras keep the lawn.
static func install_dig_cut(map: Node) -> void:
	if era != 2026 or not map.has_method("_load_sunken") or map._t_h.is_empty():
		return
	for existing: Dictionary in map._sunk:
		if existing["key"] == "bruhl_dig":
			return
	var ring := PackedVector2Array(DIG_RIM)
	var inset := Geometry2D.offset_polygon(ring, -4.6, Geometry2D.JOIN_MITER)
	var cut: PackedVector2Array = inset[0] if not inset.is_empty() else ring
	var spec := {"key": "bruhl_dig", "ring": cut, "sub": 10, "a": DIG_DATUM, "b": DIG_DATUM,
			"hb": NAN, "drop": DIG_DEPTH + 0.28, "bare": true}
	var sunk: Dictionary = map.get_script().sunk_entry(spec,
			map._grid_height(DIG_DATUM.x, DIG_DATUM.y), map._terrain["step"])
	map._sunk.append(sunk)
	var box: Rect2 = sunk["box"]
	map._sunk_box = box if not map._sunk_box.has_area() else map._sunk_box.merge(box)
	map._index_sunk()


func _build_bruhl_dig(site: Dictionary) -> void:
	_o = DIG_ORIGIN
	_a = Vector2(-GROB_AXIS.y, GROB_AXIS.x).normalized()
	_b = -GROB_AXIS.normalized()
	# Read the rim outside the cut, in the same frame in the city and in the isolated check.
	var rim: PackedVector2Array = site["zone"][0]
	_g = map._grid_height(DIG_DATUM.x, DIG_DATUM.y)
	var sand_y := _g - DIG_DEPTH
	_id = 0  # The works are scenery without a landmark card.
	_mode = M_STONE
	kit_night("industrial")
	_bruhl_cut(rim, sand_y)
	_bruhl_cellars(sand_y)
	_bruhl_yard(sand_y)
	_bruhl_fence(rim)


## Join the untouched shoulder to the floor. Sample along the rim as well as at its corners
## so the banks meet the old lawn over the height grid's rises and dips.
func _bruhl_cut(rim: PackedVector2Array, sand_y: float) -> void:
	var lip := _ring_out(rim, -2.1)
	var toe := _ring_out(rim, -7.0)
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var steps := ceili(lip[i].distance_to(lip[j]) / 5.0)
		var bank_colour := DIG_BANK.lerp(DIG_SAND, 0.09 * (i % 4))
		for k in steps:
			var t := float(k) / steps
			var next := float(k + 1) / steps
			var a := _bruhl_lawn_point(lip[i].lerp(lip[j], t))
			var b := _bruhl_lawn_point(lip[i].lerp(lip[j], next))
			var c := toe[i].lerp(toe[j], next)
			var d := toe[i].lerp(toe[j], t)
			_bruhl_slope(a, b, Vector3(c.x, sand_y, c.y), Vector3(d.x, sand_y, d.y), bank_colour)
	_cap_piece(toe, sand_y, DIG_SAND)
	for i in DIG_SOIL_PATCHES.size():
		var shape: Vector4 = DIG_SOIL_PATCHES[i]
		var ring := PackedVector2Array()
		for k in 9:
			var angle := TAU * float(k) / 9.0
			var jag := 0.82 + 0.18 * sin(float(7 * k + 3 * i))
			ring.append(_w(shape.x + cos(angle) * shape.z * jag, shape.y + sin(angle) * shape.w * jag))
		var colour := DIG_TRODDEN if i < 5 else DIG_RUBBLE
		for patch: PackedVector2Array in Geometry2D.intersect_polygons(toe, ring):
			_cap(patch, sand_y + 0.035, colour.lerp(DIG_SAND, 0.10 * (i % 3)))


func _bruhl_lawn_point(p: Vector2) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + 0.025, p.y)


func _bruhl_slope(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	for corners: Array in [[a, b, c], [a, c, d]]:
		var n: Vector3 = (corners[1] - a).cross(corners[2] - a).normalized()
		var uv := Vector2(-1, -1)
		_tri(a, corners[1], corners[2], n if n.y > 0.0 else -n, colour, uv, uv, uv, -1.0)


## Three low, uneven lengths give each ruin a broken profile and weathered crown.
func _bruhl_cellars(y: float) -> void:
	for i in DIG_CELLARS.size():
		var run: Array = DIG_CELLARS[i]
		var long_u: bool = run[2] > run[3]
		var long_side := Vector2.RIGHT if long_u else Vector2.DOWN
		var across := Vector2(-long_side.y, long_side.x)
		var half_run: float = run[2] if long_u else run[3]
		var half_width: float = run[3] if long_u else run[2]
		var centre := Vector2(run[0], run[1])
		var breakpoints := [-half_run, half_run * -0.41, half_run * 0.29, half_run]
		for k in 3:
			var start: float = breakpoints[k]
			var finish: float = breakpoints[k + 1]
			var fragment := centre + long_side * ((start + finish) * 0.5)
			var length := (finish - start) * 0.5
			var width := half_width * (0.90 + (i + k * 2) % 4 * 0.055)
			var colour := DIG_BRICK.lerp(DIG_MORTAR, 0.052 * ((i + k) % 5))
			var crown: float = y + run[4] * (0.55 + (i * 2 + k * 3) % 7 * 0.11)
			_lbox(fragment.x, fragment.y, length if long_u else width, width if long_u else length,
					y - 0.05, crown, colour, M_STONE, colour.lerp(DIG_MORTAR, 0.33))
			# Exposed mortar on alternating fragments catches the light without striping the plot.
			if (i + k) % 2 == 0 and crown > y + 0.53:
				var outward := _a * across.x + _b * across.y
				for side: float in [-1.0, 1.0]:
					var face := centre + across * ((width + 0.025) * side)
					_wall(_wl(face + long_side * (start + 0.10)), _wl(face + long_side * (finish - 0.10)),
							crown - 0.24, crown - 0.20, outward * side, colour.lerp(DIG_MORTAR, 0.68))
	_bruhl_vault(10.6, 9.0, y, 2.5, 3.1)
	_bruhl_vault(25.0, 26.0, y, 2.1, 2.6)


## A short barrel fragment with an open end and a deliberately uneven broken back edge.
func _bruhl_vault(u: float, v: float, y: float, radius: float, length: float) -> void:
	var front := -Vector3(_b.x, 0.0, _b.y)
	for i in 8:
		var a := PI * float(i) / 8.0
		var b := PI * float(i + 1) / 8.0
		var spring := y + 0.50
		var left := Vector2(cos(a), sin(a))
		var right := Vector2(cos(b), sin(b))
		var inside := radius - 0.33
		var p0 := _bruhl_point(u + left.x * radius, v, spring + left.y * radius * 0.65)
		var p1 := _bruhl_point(u + right.x * radius, v, spring + right.y * radius * 0.65)
		var q0 := _bruhl_point(u + left.x * inside, v, spring + left.y * inside * 0.65)
		var q1 := _bruhl_point(u + right.x * inside, v, spring + right.y * inside * 0.65)
		var reach_a := -front * (length + sin(a * 3.0) * 0.18)
		var reach_b := -front * (length + sin(b * 3.0) * 0.18)
		var normal := (p1 - p0).cross(front).normalized()
		var brick := DIG_BRICK.lerp(DIG_MORTAR, float(i % 3) * 0.16)
		_quad(p0, p1, p1 + reach_b, p0 + reach_a, normal, brick)
		_quad(q0, q1, q1 + reach_b, q0 + reach_a, -normal, brick.darkened(0.26))
		_quad(p0, q0, q1, p1, front, brick.lightened(0.07))
		_quad(p0 + reach_a, q0 + reach_a, q1 + reach_b, p1 + reach_b, -front, brick.darkened(0.12))
	_lbox(u - radius + 0.17, v + length * 0.28, 0.25, length * 0.29, y, y + 0.53, DIG_BRICK)
	_lbox(u + radius - 0.17, v + length * 0.28, 0.25, length * 0.29, y, y + 0.53, DIG_BRICK)


func _bruhl_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


func _bruhl_yard(y: float) -> void:
	for heap: Vector4 in [Vector4(-20, -47, 6.4, 1.75), Vector4(8.0, -42, 5.6, 1.45),
			Vector4(-20, -32, 5.0, 1.25), Vector4(19, -31, 4.2, 1.28), Vector4(32, 46, 4.1, 1.44),
			Vector4(11, 61, 3.9, 1.18)]:
		var pile := _circle(_w(heap.x, heap.y), heap.z, 8)
		for i in pile.size():
			pile[i] = pile[i].lerp(_w(heap.x, heap.y), float(i % 3) * 0.12)
		var crown := _circle(_w(heap.x + 0.85, heap.y - 0.4), heap.z * 0.24, pile.size())
		_frustum(pile, y - 0.07, crown, y + heap.w, DIG_SAND.darkened(0.08), DIG_SAND.lightened(0.14))
	_lbox(22.2, -26.6, 0.9, 1.2, y, y + 2.10, DIG_CONCRETE)
	_lbox(12.5, 12.0, 0.92, 0.72, y, y + 1.05, DIG_CONCRETE.darkened(0.12))
	_lbox(34.0, -15.0, 1.8, 0.75, y, y + 0.20, DIG_CONCRETE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260603
	for i in 15:
		var u := 7.5 + 2.9 * (i % 5) + rng.randf_range(-0.7, 0.7)
		var v := -21.0 + 2.3 * floorf(i / 5.0) + rng.randf_range(-0.5, 0.5)
		var r := rng.randf_range(0.17, 0.46)
		_pyramid(_circle(_w(u, v), r, 4), y - 0.03, y + r * 0.58,
				DIG_MORTAR.lerp(DIG_BRICK, rng.randf_range(0.1, 0.76)))
	for i in 8:
		var a := _bruhl_point(20.5 + rng.randf_range(-2.3, 2.3), 34.0 + rng.randf_range(-1.6, 1.6), y + 0.07)
		var b := _bruhl_point(20.4 + rng.randf_range(-1.1, 1.1), 34.0 + rng.randf_range(-0.95, 0.95), y + rng.randf_range(0.38, 0.72))
		var c := _bruhl_point(20.5 + rng.randf_range(-2.3, 2.3), 34.0 + rng.randf_range(-1.6, 1.6), y + 0.09)
		var rust := Color("#6d4332").lightened(0.05 * (i % 4))
		_beam(a, b, 0.055, rust, false)
		_beam(b, c, 0.055, rust, false)
	for line: Array in [
		[Vector2(-18, -23), Vector2(-15, -22), Vector2(-10, -27), Vector2(-5, -30), Vector2(8, -34)],
		[Vector2(35, 35), Vector2(37, 37), Vector2(37, 41), Vector2(33, 42), Vector2(31, 40)],
	]:
		for i in line.size() - 1:
			_beam(_bruhl_point(line[i].x, line[i].y, y + 0.055),
					_bruhl_point(line[i + 1].x, line[i + 1].y, y + 0.055), 0.082, Color("#266eaa"), false)
	for p: Vector2 in [Vector2(-14, -11), Vector2(18, -12), Vector2(30, 11), Vector2(18, 46)]:
		_lbox(p.x, p.y, 0.055, 0.055, y, y + 0.75, DIG_MORTAR)
		_lbox(p.x + 0.13, p.y, 0.13, 0.055, y + 0.62, y + 0.75, Color("#f0ddc2"))
	_bruhl_excavator(y)
	for p: Vector2 in [_w(-20.0, -63.0), _w(36.4, 39.0)]:
		var pos := _local(p)
		var foot: float = y if pos.y > 0.0 else map.terrain_height(p.x, p.y) + 0.18
		_lbox(pos.x, pos.y, 0.09, 0.09, foot - 0.08, foot + 3.10, DIG_STEEL.darkened(0.32))
		var head := _rect(pos.x, pos.y + 0.22, 0.26, 0.26)
		_prism(head, foot + 2.94, foot + 3.18, Color("#c39862"),
				Color("#ffe2af"), M_LAMP, M_LAMP)


## Short tracked excavator. The boom is lifted above its cab with the bucket curled in.
func _bruhl_excavator(y: float) -> void:
	var u := -4.5
	var v := -50.0
	var dark := Color("#454341")
	for side: float in [-0.97, 0.97]:
		var track := _rect(u, v + side, 1.95, 0.37)
		_frustum(track, y + 0.04, _ring_out(track, -0.11), y + 0.79, dark, dark.lightened(0.16))
		for along: float in [-1.15, 0.0, 1.15]:
			_lbox(u + along, v + side, 0.27, 0.365, y + 0.19, y + 0.51, dark.lightened(0.045))
	_lbox(u - 0.03, v, 0.94, 0.81, y + 0.70, y + 1.08, dark)
	_lbox(u - 0.55, v, 1.1, 1.08, y + 1.06, y + 2.00, DIG_YELLOW)
	_lbox(u + 0.49, v - 0.45, 0.64, 0.54, y + 1.29, y + 2.98, Color("#454c4e"))
	_lbox(u + 0.56, v - 0.45, 0.59, 0.56, y + 2.03, y + 2.84, Color("#6a8790"))
	_lbox(u + 0.48, v - 0.45, 0.69, 0.61, y + 2.98, y + 3.10, DIG_YELLOW)
	var boom := _bruhl_point(u + 0.47, v + 0.62, y + 1.58)
	var knuckle := _bruhl_point(u + 2.30, v + 0.62, y + 3.88)
	var stick := _bruhl_point(u + 3.87, v + 0.62, y + 3.42)
	var bucket := _bruhl_point(u + 5.16, v + 0.62, y + 0.78)
	_beam(boom, knuckle, 0.45, DIG_YELLOW)
	_beam(knuckle, stick, 0.39, DIG_YELLOW)
	_beam(stick, bucket, 0.32, DIG_YELLOW)
	_beam(boom + Vector3.UP * 0.40, knuckle + Vector3.DOWN * 0.32, 0.14, dark.lightened(0.30))
	_frustum(_rect(u + 5.1, v + 0.62, 0.66, 0.5), y + 0.08,
			_rect(u + 5.25, v + 0.62, 0.40, 0.40), y + 0.91, dark, dark.lightened(0.12))


## Grey mesh panels are thin strips in the shared material, with solid panels on the west.
func _bruhl_fence(rim: PackedVector2Array) -> void:
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var direction := (b - a).normalized()
		var normal := Vector3(direction.y, 0.0, -direction.x)
		var panels := ceili(a.distance_to(b) / 3.9)
		for k in panels:
			var p := _bruhl_lawn_point(a.lerp(b, float(k) / panels))
			var q := _bruhl_lawn_point(a.lerp(b, float(k + 1) / panels))
			var inset := (q - p).normalized() * 0.09
			var metal := DIG_STEEL.lightened(0.05 * ((i + k) % 3))
			_bruhl_fence_strip(p, p + inset, normal, -0.08, 2.05, metal.lightened(0.09))
			_bruhl_fence_strip(p + inset, q, normal, 1.90, 1.99, metal)
			_bruhl_fence_strip(p + inset, q, normal, 0.08, 0.16, metal)
			if i >= 6:
				_bruhl_fence_strip(p + inset * 1.5, q - inset * 0.5, normal, 0.16, 1.90, metal.darkened(0.08))
			else:
				var wire := p.lerp(q, 0.50)
				_bruhl_fence_strip(wire, wire + inset * 0.52, normal, 0.16, 1.90, metal)
				_bruhl_fence_strip(p + inset, q, normal, 0.94, 0.985, metal.darkened(0.06))
			if i < 6 and k % 7 == 2:
				var white := Color("#ede9e0")
				var red := Color("#bd4637")
				var face := normal * 0.045
				_bruhl_fence_strip(p + inset * 2.0 + face, q - inset * 2.0 + face, normal, 0.23, 0.98, white)
				for stripe: float in [0.13, 0.43, 0.73]:
					var left := p.lerp(q, stripe) + face * 2.0
					var right := p.lerp(q, stripe + 0.11) + face * 2.0
					_bruhl_fence_strip(left, right, normal, 0.23, 0.98, red)


func _bruhl_fence_strip(a: Vector3, b: Vector3, n: Vector3, low: float, high: float, colour: Color) -> void:
	_quad(a + Vector3.UP * low, b + Vector3.UP * low, b + Vector3.UP * high, a + Vector3.UP * high, n, colour)


# --- Plac Teatralny and Canaletta (row 61) --------------------------------------------

## The named rings are in both city indices. Petyskusa's bent LoD2 run has its
## bounds centre in the yard, so it needs a separate, narrowly targeted zone.
func _find_plac_teatralny() -> void:
	var petyskus := _landmark("Kamienica Petyskusa")
	if petyskus.size() >= 3:
		_add_site("petyskus", [petyskus, _circle(Vector2(-1109.41, -1048.92), 0.5, 4)])
		sites[-1]["replaces_photo_front"] = "b392"
	var reduta := _landmark("Reduta Bank Polski")
	if reduta.size() >= 3:
		_add_site("reduta_bp", [reduta])
	var puro := _landmark("PURO Warszawa Stare Miasto")
	if puro.size() >= 3:
		_add_site("puro_hotel", [puro])


const PETYSKUS_WALL := Color("#dfd0ad")
const PETYSKUS_SAND := Color("#9e8666")
const PETYSKUS_FRAME := Color("#f5f2e8")
const PETYSKUS_GLASS := Color("#536871")
const PETYSKUS_IRON := Color("#394941")
const PETYSKUS_ROOF := Color("#7c8d80")
const PETYSKUS_ANNEX_WALL := Color("#c7ac85")
const PETYSKUS_ZINC := Color("#a6adb1")


## Two street ranges under one folded hip, with the zinc annex in the open yard.
func _build_petyskus(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var street := _pts([
		-1164.4, -1041.2, -1158.7, -1047.9, -1126.6, -1066.0,
		-1117.9, -1067.5, -1062.3, -1051.6, -1055.2, -1045.8,
	])
	var yard := _pts([
		-1152.8, -1030.8, -1148.4, -1036.6, -1122.0, -1052.0,
		-1118.8, -1052.6, -1069.5, -1039.1, -1065.0, -1035.1,
	])
	var eaves := _g + 14.0
	var ridge_y := _g + 19.4
	var body := street.duplicate()
	var ridge := PackedVector2Array()
	var ridge_yard := PackedVector2Array()
	for i in street.size():
		var mid := street[i].lerp(yard[i], 0.5)
		if i == 0:
			# The western end is fully hipped. At the east party wall the ridge
			# nearly reaches the joint with Wierzbowa 9.
			mid += Vector2(3.65, -2.6)
		elif i == street.size() - 1:
			mid += Vector2(-0.35, -0.25)
		var half_width := (street[i] - yard[i]).normalized() * 0.14
		ridge.append(mid + half_width)
		ridge_yard.append(mid - half_width)
	yard.reverse()
	ridge_yard.reverse()
	body.append_array(yard)
	ridge.append_array(ridge_yard)
	_prism(body, _g - 0.9, eaves, PETYSKUS_WALL, Color.TRANSPARENT)
	_slope(body, body, eaves, ridge, ridge_y, PETYSKUS_ROOF)
	_cap(ridge, ridge_y, PETYSKUS_ROOF)
	_collide(body)

	var gable_at := street[3].lerp(street[4], 0.47)
	kit_front(gable_at, gable_at + _out(body, street[3], street[4]))
	var gable_bay := _lrect(Rect2(-0.2, -5.9, 0.72, 11.8))
	_prism(gable_bay, _g - 0.9, eaves, PETYSKUS_WALL, Color.TRANSPARENT)
	_gable(0.52, -8.2, 0.0, 5.9, eaves, 3.65, PETYSKUS_WALL, PETYSKUS_ROOF.lightened(0.09), false)
	_collide(gable_bay)

	kit_front(Vector2(-1120.6, -1048.2), Vector2(-1106.5, -1044.35))
	var annex := _lrect(Rect2(0.0, 0.0, 14.6, 10.5))
	var link := _lrect(Rect2(3.45, -6.25, 6.65, 6.45))
	_prism(annex, _g - 0.9, _g + 12.0, PETYSKUS_ANNEX_WALL, Color.TRANSPARENT)
	_hip(7.3, 5.25, 7.3, 5.25, _g + 12.0, 3.4, PETYSKUS_ZINC)
	_prism(link, _g - 0.9, _g + 13.1, PETYSKUS_ANNEX_WALL, PETYSKUS_ZINC.darkened(0.12))
	_collide(annex)
	_collide(link)
	_petyskus_facades(street, body, gable_at, annex, link)


## The two office tiers share the tall arched shop rhythm below, with one bay in each corner panel.
func _petyskus_facades(street: PackedVector2Array, body: PackedVector2Array, gable_at: Vector2,
		annex: PackedVector2Array, link: PackedVector2Array) -> void:
	var rhythms := [
		[1], [1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1.15], [1],
		[1.15, 1, 1, 1, 1, 1.15, 1.1, 1.1, 1.1, 1.15, 1, 1, 1, 1, 1, 1.15],
		[0.9, 1, 0.9], [0.8, 1, 1, 0.8],
	]
	for i in rhythms.size():
		var a := street[i] if i < 5 else body[-1]
		var b := street[i + 1] if i < 5 else body[0]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 14.0)
		var columns := kit_rhythm(0.42, width - 0.42, rhythms[i])
		var gable_u := (gable_at - _o).dot(_a)
		var hw := 0.68 if i == 4 or i == 5 else 0.82
		kit_ledge(0.18, width - 0.18, _g + 4.92, 0.29, PETYSKUS_SAND, 0.16)
		kit_ledge(0.12, width - 0.12, _g + 13.63, 0.31, PETYSKUS_WALL.lightened(0.12), 0.23)
		kit_shade(0.18, width - 0.18, _g + 13.63, 0.36, PETYSKUS_WALL)
		kit_shade(0.15, width - 0.15, _g + 0.28, 0.28, PETYSKUS_SAND)
		if i == 3:
			kit_face(0.52)
			kit_ledge(gable_u - 5.85, gable_u + 5.85, _g + 4.92, 0.29, PETYSKUS_SAND, 0.16)
			kit_ledge(gable_u - 5.85, gable_u + 5.85, _g + 13.63, 0.31, PETYSKUS_WALL.lightened(0.12), 0.24)
		for j in columns.size():
			var u: float = columns[j]
			var face := 0.52 if i == 3 and absf(u - gable_u) < 4.8 else 0.0
			kit_face(face)
			kit_tenement_window(u, _g + 6.1, 2.30, hw, PETYSKUS_FRAME,
					PETYSKUS_SAND.lightened(0.2), Head.LINTEL, PETYSKUS_GLASS, Bars.CROSS)
			kit_casement(u, _g + 10.35, 1.81, hw * 0.93, PETYSKUS_FRAME, PETYSKUS_GLASS,
					Bars.CROSS, true, PETYSKUS_SAND.lightened(0.2))
			var gateway := i == 0 or i == 2 or (i == 5 and j == 1)
			var shop := i == 1 and j >= 2 and j <= 6
			if gateway:
				var door_hw := 1.03 if i < 5 else 0.78
				kit_gateway(u, _g + 0.28, 2.62, door_hw, PETYSKUS_SAND)
				if i == 2:
					kit_face(face + 0.035)
					kit_lobby(u - 0.86, u + 0.86, 2.81, Color("#ac8c69"), true)
			else:
				var arch_hw := hw + (0.04 if i >= 4 else 0.22)
				kit_tenement_window(u, _g + 0.62, 2.73, arch_hw, PETYSKUS_IRON,
						PETYSKUS_SAND, Head.ARCH, PETYSKUS_GLASS, Bars.NONE)
				if shop:
					kit_face(face + 0.083)
					kit_lobby(u - 0.87, u + 0.87, 2.62, Color("#aa7958"), true)
		kit_face(0.0)
		for j in range(1, columns.size()):
			var u := (columns[j - 1] + columns[j]) * 0.5
			kit_face(0.52 if i == 3 and absf(u - gable_u) < 5.6 else 0.0)
			if i == 1 or i == 3:
				kit_lesenes(u, u, _g + 5.34, _g + 13.22, 1, PETYSKUS_SAND.lightened(0.29), 0.32)
		kit_face(0.0)
		if i == 0 or i == 2 or i == 4:
			var u: float = columns[0] if i != 4 else columns[1]
			kit_balcony_run(u - 1.19, u + 1.19, _g + 5.95, Rail.SCREEN,
					PETYSKUS_IRON, PETYSKUS_SAND.darkened(0.18), 0.62)
		if i == 1:
			kit_face(0.23)
			var shop_begin: float = columns[2] - 1.23
			var shop_end: float = columns[6] + 1.23
			kit_canopy((shop_begin + shop_end) * 0.5, _g + 2.93, (shop_end - shop_begin) * 0.5,
					1.35, Color("#ab5440"), PETYSKUS_SAND)
	for ring: PackedVector2Array in [body, annex]:
		var first := 5 if ring == body else 1
		var last := body.size() - 1 if ring == body else annex.size()
		for i in range(first, last):
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_night("office_rows", 14.0)
			kit_panes(_spread(0.75, width - 0.75, maxi(1, roundi(width / 3.65))),
					[_g + 1.65, _g + 5.9, _g + 9.65], 1.14, 1.58, PETYSKUS_GLASS)
	var link_a := link[1]
	var link_b := link[2]
	var link_width := kit_front_out(link_a, link_b, _out(link, link_a, link_b))
	kit_gateway(link_width * 0.5, _g + 0.16, 2.35, 0.83, PETYSKUS_SAND)
	kit_lobby(link_width * 0.5 - 0.67, link_width * 0.5 + 0.67, 2.29, Color("#a1886c"), true)


const REDUTA_BP_WALL := Color("#bca28b")
const REDUTA_BP_BASE := Color("#81574d")
const REDUTA_BP_FRAME := Color("#493d35")
const REDUTA_BP_GLASS := Color("#505b60")
const REDUTA_BP_ATTIC := Color("#5c5250")
const REDUTA_BP_METAL := Color("#8c9ba8")


## The hall, its recessed attic, and two distinct roof levels on Daniłowiczowska.
func _build_reduta_bp(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-1232.0, -1186.9), Vector2(-1198.3, -1173.3))
	var hall := _lpoly([[0.0, 0.0], [36.35, 0.0], [37.65, -1.45], [40.1, -14.95], [-0.25, -14.78]])
	var entrance := _lpoly([[36.8, -1.5], [38.1, -0.95], [40.48, -10.6], [38.35, -10.95]])
	var pavilion := _lpoly([[31.05, -14.66], [32.3, -19.22], [33.35, -20.0],
			[39.88, -18.72], [40.65, -17.27], [40.04, -14.57]])
	var foot := _g + 1.55
	var masonry := _g + 16.6
	var attic := _lpoly([[0.12, -0.32], [36.55, -0.32], [39.68, -14.64], [-0.02, -14.64]])
	var ridge := _lpoly([[0.95, -9.03], [38.35, -9.03], [38.43, -9.32], [0.95, -9.32]])
	_prism(hall, _g - 0.85, foot, REDUTA_BP_BASE, Color.TRANSPARENT)
	_prism(hall, foot, masonry, REDUTA_BP_WALL, REDUTA_BP_WALL.darkened(0.15))
	var eaves := _g + 19.6
	for i in attic.size():
		var a := attic[i]
		var b := attic[(i + 1) % attic.size()]
		# The yard side carries its masonry up to the roof. The street-side band
		# is recessed in shadow behind the top of the historic wall.
		var wall := REDUTA_BP_WALL.darkened(0.08) if i == 2 else REDUTA_BP_ATTIC
		_wall(a, b, masonry, eaves, _out(attic, a, b), wall)
	_slope(attic, attic, eaves, ridge, _g + 23.4, REDUTA_BP_METAL)
	_cap(ridge, _g + 23.4, REDUTA_BP_METAL)
	_prism(pavilion, _g - 0.85, foot, REDUTA_BP_BASE, Color.TRANSPARENT)
	_prism(pavilion, foot, _g + 18.3, REDUTA_BP_WALL.darkened(0.08), REDUTA_BP_METAL.lightened(0.12))
	# The cream wash ends at the masonry shoulder, below its terracotta head.
	kit_flood(FLOOD_CREAM)
	_prism(entrance, _g - 0.85, foot, REDUTA_BP_BASE, Color.TRANSPARENT)
	_prism(entrance, foot, _g + 16.6, REDUTA_BP_WALL, Color.TRANSPARENT)
	_flood = false
	_prism(entrance, _g + 16.6, _g + 22.1, Color("#ab7865"), REDUTA_BP_METAL.lightened(0.07))
	_collide(hall)
	_collide(entrance)
	_collide(pavilion)
	_reduta_bp_facades(hall, attic, entrance, pavilion)


## The bank keeps the glazed attic narrow and gives its two arched tiers different proportions.
func _reduta_bp_facades(hall: PackedVector2Array, attic: PackedVector2Array,
		entrance: PackedVector2Array, pavilion: PackedVector2Array) -> void:
	var grade := _g
	var width := kit_front_out(hall[0], hall[1], _out(hall, hall[0], hall[1]))
	kit_night("public_dark", 19.6)
	var columns := kit_rhythm(0.52, width - 0.45, [1.05, 1, 1, 1, 1, 1, 0.8, -0.55])
	var trim := REDUTA_BP_WALL.darkened(0.22)
	kit_ledge(0.17, width - 0.12, _g + 1.47, 0.21, REDUTA_BP_BASE, 0.14)
	kit_ledge(0.15, width - 0.12, _g + 8.78, 0.24, REDUTA_BP_BASE, 0.18)
	kit_ledge(0.15, width - 0.12, _g + 16.16, 0.36, trim, 0.18)
	kit_shade(0.17, width - 0.15, _g + 16.16, 0.31, REDUTA_BP_WALL)
	for i in columns.size():
		var u: float = columns[i]
		var hw := 0.80 if i == 6 else 1.20
		var lower_head := Head.ARCH if i % 2 == 0 else Head.GABLE
		# Treat the raised hall as an upper floor for the night profile, with one occupied bay.
		_g = grade - 2.0 if i != 3 else grade
		kit_tenement_window(u, grade + 2.65, 4.24, hw, REDUTA_BP_FRAME, trim, lower_head, REDUTA_BP_GLASS)
		_g = grade
		kit_tenement_window(u, _g + 9.96, 3.36, hw * 0.86, REDUTA_BP_FRAME,
				trim.lightened(0.08), Head.ARCH, REDUTA_BP_GLASS, Bars.CROSS)
	for i in range(1, columns.size()):
		var u := (columns[i - 1] + columns[i]) * 0.5
		kit_lesenes(u, u, _g + 9.13, _g + 15.8, 1, trim.lightened(0.15), 0.4)

	width = kit_front_out(attic[0], attic[1], _out(attic, attic[0], attic[1]))
	kit_night("public_dark", 19.6)
	kit_casements(kit_rhythm(0.55, width - 0.6, [1.05, 1, 1, 1, 1, 1, 0.8, -0.55]),
			[_g + 17.16], 1.67, 1.81, Color("#a28d7e"), REDUTA_BP_GLASS.darkened(0.25), Bars.MULLION, false)

	width = kit_front_out(entrance[1], entrance[2], _out(entrance, entrance[1], entrance[2]))
	kit_night("public_dark", 19.6)
	var east_axes := kit_rhythm(0.22, width - 0.18, [0.85, 1, 1.8, 1, 0.85])
	var door: float = east_axes[2]
	kit_gateway(door, _g + 1.26, 3.26, 1.30, trim)
	_kquad(door - 1.25, door + 1.25, _g + 1.27, _g + 3.64, 0.095, Color("#82403e"))
	_g = grade + 3.58
	kit_lobby(door - 1.02, door + 1.02, 0.87, Color("#aa7959"), true)
	_g = grade
	for i in 3:
		kit_ledge(door - 1.55 - i * 0.17, door + 1.55 + i * 0.17,
				_g + 0.15 + (2 - i) * 0.36, 0.36, REDUTA_BP_WALL.darkened(0.22), 0.37 + i * 0.30)
	kit_tenement_window(door, _g + 7.23, 4.05, 1.11, REDUTA_BP_FRAME,
			trim, Head.LINTEL, REDUTA_BP_GLASS)
	kit_lesenes(0.41, width - 0.43, _g + 4.97, _g + 15.16, 2, trim.lightened(0.08), 0.78)
	kit_ledge(0.14, width - 0.15, _g + 15.62, 0.49, REDUTA_BP_WALL, 0.29)
	kit_shade(0.20, width - 0.20, _g + 15.62, 0.42, REDUTA_BP_WALL)
	kit_casements([east_axes[1], east_axes[2], east_axes[3]], [_g + 17.0], 1.6, 0.48,
			REDUTA_BP_FRAME, REDUTA_BP_GLASS.darkened(0.22), Bars.NONE, false)

	width = kit_front_out(pavilion[3], pavilion[4], _out(pavilion, pavilion[3], pavilion[4]))
	kit_night("public_dark")
	kit_panes(kit_rhythm(0.10, width - 0.10, [1]), [_g + 8.65, _g + 13.4],
			0.68, 1.42, REDUTA_BP_GLASS.darkened(0.22))
	width = kit_front_out(pavilion[4], pavilion[5], _out(pavilion, pavilion[4], pavilion[5]))
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.14, width - 0.16, [1, 1]), [_g + 3.15, _g + 8.65, _g + 13.4],
			1.32, 0.38, REDUTA_BP_FRAME, REDUTA_BP_GLASS, Bars.NONE, false)
	width = kit_front_out(hall[3], hall[4], _out(hall, hall[3], hall[4]))
	kit_night("public_dark")
	kit_panes(_spread(1.1, width - 1.1, 7), [_g + 3.1, _g + 10.43], 1.35, 2.83, REDUTA_BP_GLASS, 0.05, false)
	width = kit_front_out(attic[2], attic[3], _out(attic, attic[2], attic[3]))
	kit_night("public_dark")
	kit_panes(_spread(0.8, width - 0.8, 7), [_g + 17.42], 1.18, 1.02, REDUTA_BP_GLASS)


const PURO_HOTEL_CONCRETE := Color("#d7d3c5")
const PURO_HOTEL_RECESS := Color("#a09786")
const PURO_HOTEL_ROOF := Color("#737675")
const PURO_HOTEL_TERRACE := Color("#928579")
const PURO_HOTEL_FRAME := Color("#55514b")
const PURO_HOTEL_GLASS := Color("#647570")
const PURO_HOTEL_LETTERS := [
	[Vector4(0, 0, 0, 1), Vector4(0, 1, 0.82, 1), Vector4(0.82, 1, 0.82, 0.50), Vector4(0.82, 0.50, 0, 0.50)],
	[Vector4(0.35, 0, 0.35, 1)],
	[Vector4(0, 1, 0, 0), Vector4(0, 0, 0.82, 0), Vector4(0.82, 0, 0.82, 1)],
	[Vector4(0, 0, 0, 1), Vector4(0, 1, 0.82, 1), Vector4(0.82, 1, 0.82, 0.50), Vector4(0.82, 0.50, 0, 0.50),
		Vector4(0.37, 0.50, 0.85, 0)],
	[Vector4(0, 0, 0, 1), Vector4(0, 1, 0.82, 1), Vector4(0, 0.50, 0.67, 0.50), Vector4(0, 0, 0.82, 0)],
]


## Canaletta 4 as built, using the current mapped footprint. The supplied aerial
## captures the earlier office, so the modern terrace and roof setbacks are estimates.
func _build_puro_hotel(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-1116.3, -1005.8), Vector2(-1088.5, -992.6))
	var deck := _g + 26.45
	_prism(kit_ccw(outline), _g - 0.85, deck, PURO_HOTEL_CONCRETE, PURO_HOTEL_ROOF)
	_parapet(outline, deck, 0.35, PURO_HOTEL_CONCRETE)

	var pavilion := _lrect(Rect2(17.4, -23.9, 6.0, 5.0))
	_prism(pavilion, _g - 0.85, _g + 4.4, PURO_HOTEL_RECESS, PURO_HOTEL_ROOF)
	var bar := _lrect(Rect2(3.25, -13.0, 14.5, 8.5))
	_prism(bar, deck, _g + 30.5, PURO_HOTEL_RECESS, PURO_HOTEL_ROOF.darkened(0.10))
	_cap(_lrect(Rect2(1.1, -4.45, 24.1, 3.4)), deck + 0.04, PURO_HOTEL_TERRACE)

	_collide(outline)
	_collide(pavilion)
	_puro_hotel_facades(outline, pavilion, bar, deck)


## One room module per axis in the precast grid. The recessed patio gets thinner dressing.
func _puro_hotel_facades(outline: PackedVector2Array, pavilion: PackedVector2Array,
		bar: PackedVector2Array, deck: float) -> void:
	var faces := {
		0: [1, 1], 2: [1, 1, 1, 1, 1, 1], 3: [1, 1, 1, 1],
		7: [1, 1, 1, 1], 8: [1, 1, 1, 1.1, 1.1, 1, 1, 1],
		9: [1, 1], 11: [1, -0.45, 1, 1, 1, 1, 1, 1],
	}
	var rows := [_g + 5.20, _g + 8.30, _g + 11.40, _g + 14.50,
			_g + 17.60, _g + 20.70, _g + 23.80]
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("hotel_grid", 26.8)
		if not faces.has(i):
			if i in [4, 5, 6]:
				kit_panes(_spread(0.6, width - 0.6, 2 if i == 5 else 3), rows,
						2.10, 2.05, PURO_HOTEL_GLASS.darkened(0.11))
			continue
		var rhythm: Array = faces[i].duplicate()
		if not _o.is_equal_approx(a):
			rhythm.reverse()
		var columns := kit_rhythm(0.44, width - 0.44, rhythm)
		var hw := minf(1.25, (width - 0.88) / columns.size() * 0.32)
		var street_side := i == 8
		var bars := Bars.MULLION if street_side else Bars.NONE
		var trim := PURO_HOTEL_RECESS.lightened(0.13) if street_side else Color.TRANSPARENT
		kit_casements(columns, rows, 2.12, hw, PURO_HOTEL_FRAME, PURO_HOTEL_GLASS, bars, false, trim)
		kit_shade(0.17, width - 0.17, _g + 26.4, 0.20, PURO_HOTEL_CONCRETE)
		kit_shade(0.16, width - 0.16, _g + 4.80, 0.28, PURO_HOTEL_RECESS)
		kit_shade(0.14, width - 0.14, _g + 0.24, 0.24, PURO_HOTEL_RECESS)
		for j in range(1, columns.size()):
			var u := (columns[j - 1] + columns[j]) * 0.5
			kit_lesenes(u, u, _g + 4.87, _g + 26.0, 1, PURO_HOTEL_RECESS.lightened(0.1), 0.25)
		if street_side:
			_puro_hotel_street_level(columns)
	var side_a := pavilion[1]
	var side_b := pavilion[2]
	var pavilion_width := kit_front_out(side_a, side_b, _out(pavilion, side_a, side_b))
	kit_night("hotel_grid")
	for u: float in kit_rhythm(0.18, pavilion_width - 0.18, [1, 1]):
		kit_casement(u, _g + 0.54, 3.12, 0.84, PURO_HOTEL_FRAME, PURO_HOTEL_GLASS.darkened(0.06), Bars.MULLION, false)

	# kit_lobby's closing-hours glass is also used at the rooftop bar's own floor level.
	var bar_width := kit_front_out(bar[2], bar[3], _out(bar, bar[2], bar[3]))
	var grade := _g
	_g = deck + 0.46
	for u: float in kit_rhythm(0.68, bar_width - 0.68, [1, 1, 1, 1]):
		kit_lesenes(u - 1.63, u - 1.63, _g, _g + 3.12, 1, PURO_HOTEL_FRAME, 0.09)
		kit_lobby(u - 1.39, u + 1.39, 3.05, Color("#a9967d"), true)
	_g = grade


func _puro_hotel_street_level(columns: Array[float]) -> void:
	for i in columns.size():
		var u := columns[i]
		kit_face(0.0)
		kit_shopfront(u, _g + 0.29, _g + 3.72, 1.39, PURO_HOTEL_FRAME,
				PURO_HOTEL_GLASS.darkened(0.04), PURO_HOTEL_RECESS)
		if i == 3 or i == 4:
			kit_lobby(u - 1.17, u + 1.17, 3.52, Color("#b3a28d"))
		elif i >= 5:
			kit_lobby(u - 1.19, u + 1.19, 3.52, Color("#a77e5d"), true)
		if i >= 3:
			# Keep the bronze division visible across the lit glass at street level.
			kit_face(0.13)
			kit_lesenes(u, u, _g + 0.30, _g + 3.52, 1, PURO_HOTEL_FRAME, 0.12)
	var centre := (columns[3] + columns[4]) * 0.5
	var pen := centre - 2.03
	# Five small letterforms in the same lamp material as the shared facade kit.
	for letter: Array in PURO_HOTEL_LETTERS:
		for i in letter.size():
			var s: Vector4 = letter[i]
			kit_face(0.056 + 0.024 * i)
			kit_edge_line(Vector2(pen + s.x * 0.59, _g + 4.05 + s.y * 0.59),
					Vector2(pen + s.z * 0.59, _g + 4.05 + s.w * 0.59), Color("#f0d9ba"), 0.083)
		pen += 0.87
	kit_face(0.0)
# --- Plac Dąbrowskiego and Czackiego -----------------------------------------------------------

const AMBASADA_WLOCH_ANNEX := [-928.4, -348.9, -919.3, -351.8, -917.9, -352.1,
	-915.9, -345.2, -926.0, -342.1]
const WLOCH_RHYTHM := [-0.53, 0.95, 1, 1, 1, 1.35, 1, 1, 1, 0.95, -0.53]
const WLOCH_ACCENT := Color("#8d8173")
const WLOCH_FRAME := Color("#4f4a43")
const BRAIN_CZACKIEGO := [-0.55, 1, 1, 1, 1, 1, 1, 1, -0.65]
const BRAIN_DOWCIP := [-0.78, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.55]
const BRAIN_ACCENT := Color("#926b5d")
const BRAIN_FRAME := Color("#4a4b48")
const TECHNIKA_RHYTHM := [-0.33, 1.1, 0.95, 1.02, 1.2, 1.02, 0.95, 1.1, -0.34]
const TECHNIKA_ACCENT := Color("#827b6e")
const TECHNIKA_FRAME := Color("#f1eee4")


func _find_dabrowskiego_czackiego() -> void:
	var palace := _landmark("Ambasada Włoch")
	if palace.size() >= 3:
		_add_site("ambasada_wloch", [palace, _pts(AMBASADA_WLOCH_ANNEX)])
	_add_site("brain_embassy", [_landmark("Brain Embassy")])
	if not sites.is_empty() and sites[-1]["key"] == "brain_embassy":
		sites[-1]["replaces_photo_front"] = "b883"
	_add_site("dom_technika", [_landmark("Dom Technika")])


## Pałac Szlenkierów wraps its open court in four pitched ranges.
## docs/landmarks/specs/ambasada_wloch.md
func _build_ambasada_wloch(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var annex := kit_ccw(site["zone"][1])
	_g = _ground_under(outline)
	_mode = M_STONE
	var foot := _g - 0.65
	var plaster := Color("#c4b7a6")
	var roof := Color("#798276")
	kit_front(Vector2(-964.8, -371.6), Vector2(-953.2, -341.6))
	var front := kit_ccw(_lpoly([[0.0, 0.0], [32.16, 0.0], [33.55, -19.42], [0.55, -19.42]]))
	var north := kit_ccw(_lpoly([[0.55, -19.42], [7.6, -19.42], [7.6, -39.29], [1.1, -39.46]]))
	var south := kit_ccw(_lpoly([[26.7, -19.42], [33.55, -19.42], [34.88, -35.3],
		[29.95, -35.59], [29.77, -38.45], [26.7, -38.6]]))
	var rear := kit_ccw(_lpoly([[7.6, -32.4], [26.7, -32.4], [26.7, -38.6], [7.6, -39.29]]))
	# Cream spill on the flanks keeps the central amber wash from ending in a hard dark edge.
	for span: Vector2 in [Vector2(0.0, 9.15), Vector2(9.15, 23.01), Vector2(23.01, 32.16)]:
		kit_flood(FLOOD_WARM if is_equal_approx(span.x, 9.15) else FLOOD_CREAM)
		_wall(_w(span.x, 0.0), _w(span.y, 0.0), foot, _g + 5.95, _b, WLOCH_ACCENT, span.x)
		_wall(_w(span.x, 0.0), _w(span.y, 0.0), _g + 5.95, _g + 17.6, _b, plaster, span.x)
		_flood = false
	_prism(front, foot, _g + 17.6, plaster, Color.TRANSPARENT)
	_frustum(front, _g + 17.6, _lrect(Rect2(4.6, -8.94, 23.35, 0.35)), _g + 23.0, roof, roof)
	_prism(north, foot, _g + 17.1, plaster, Color.TRANSPARENT)
	_frustum(north, _g + 17.1, _lrect(Rect2(4.0, -35.9, 0.35, 13.6)), _g + 21.9, roof, roof)
	_prism(south, foot, _g + 16.8, plaster, Color.TRANSPARENT)
	var south_ridge := kit_ccw(_lpoly([[29.85, -22.5], [30.2, -22.5], [30.75, -34.65],
		[30.32, -34.85], [30.05, -35.6], [29.86, -35.65]]))
	_frustum(south, _g + 16.8, south_ridge, _g + 21.0, roof.darkened(0.05), roof)
	_prism(rear, foot, _g + 15.5, plaster.darkened(0.06), Color.TRANSPARENT)
	_frustum(rear, _g + 15.5, _lrect(Rect2(10.3, -36.1, 13.5, 0.35)), _g + 19.3,
			roof.darkened(0.14), roof.darkened(0.14))
	_prism(annex, foot, _g + 4.9, plaster.darkened(0.15), Color("#56585b"))
	for u: float in [8.4, 15.1, 23.3]:
		_lbox(u, -9.1, 0.72, 0.48, _g + 22.45, _g + 23.65, plaster.darkened(0.20))
	_lbox(4.1, -29.4, 0.43, 0.75, _g + 21.4, _g + 22.5, plaster.darkened(0.20))
	_collide(kit_ccw(outline))
	_collide(annex)
	# Cache the world points before changing the front frame.
	var court := [_w(7.6, -19.42), _w(26.7, -19.42), _w(26.7, -32.4), _w(7.6, -32.4)]
	var east_start := _w(7.6, -39.29)
	var east_end := _w(26.7, -38.60)
	var east_dir := (east_end - east_start).normalized()
	var vents := [annex[2], annex[3]]
	_ambasada_wloch_square(plaster)
	for i in court.size():
		var a: Vector2 = court[i]
		var b: Vector2 = court[(i + 1) % court.size()]
		var d := (b - a).normalized()
		kit_front_out(a, b, Vector2(d.y, -d.x))
		kit_night("public_dark")
		var cols := _dabrowskiego_grid(a.distance_to(b), 5 if i % 2 == 0 else 3)
		kit_casements(cols, [_g + 1.7, _g + 6.45, _g + 10.7], 2.35, 0.70,
				WLOCH_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
	_dabrowskiego_punched(east_start, east_end, Vector2(east_dir.y, -east_dir.x),
			[_g + 1.7, _g + 5.85, _g + 10.3], 3.2, "public_dark")
	_dabrowskiego_punched(vents[0], vents[1], _out(annex, vents[0], vents[1]), [_g + 1.1], 2.6, "public_dark")


## Nine axes on the square, with a rusticated base, high piano nobile and shallow iron balcony.
func _ambasada_wloch_square(wall: Color) -> void:
	var axes := kit_rhythm(0.0, 32.16, WLOCH_RHYTHM)
	var middle: float = axes[4]
	kit_night("public_dark", 17.6)
	for i in axes.size():
		var u: float = axes[i]
		kit_flood(FLOOD_WARM if i in [3, 4, 5] else FLOOD_CREAM)
		if i != 4:
			kit_tenement_window(u, _g + 1.35, 2.65, 0.69, WLOCH_FRAME, WLOCH_ACCENT.lightened(0.12),
					Head.LINTEL, PAL_GLASS_STEEL, Bars.CROSS)
		kit_tenement_window(u, _g + 6.62, 3.15, 0.78 if i != 4 else 0.92, WLOCH_FRAME, wall.lightened(0.19),
				Head.GABLE if i in [2, 4, 6] else Head.HOOD, PAL_GLASS_STEEL)
		kit_tenement_window(u, _g + 12.65, 2.40, 0.64, WLOCH_FRAME, wall.lightened(0.16),
				Head.LINTEL, PAL_GLASS_STEEL, Bars.MULLION)
		_flood = false
	for span: Vector2 in [Vector2(0.10, 9.15), Vector2(9.15, 23.01), Vector2(23.01, 32.06)]:
		kit_flood(FLOOD_WARM if is_equal_approx(span.x, 9.15) else FLOOD_CREAM)
		kit_ledge(span.x, span.y, _g + 5.66, 0.30, wall.lightened(0.14), 0.23)
		kit_cornice(span.x + 0.52, span.y - 0.52, _g + 17.25, wall.lightened(0.21), 0.28, 0.53)
		kit_shade(span.x, span.y, _g + 16.86, 0.24, wall)
		_flood = false
	kit_flood(FLOOD_CREAM)
	for flank: Vector2 in [Vector2(0.13, middle - 1.8), Vector2(middle + 1.8, 32.03)]:
		kit_bands(flank.x, flank.y, _g + 0.29, _g + 1.06, 0.28, WLOCH_ACCENT)
		kit_bands(flank.x, flank.y, _g + 4.46, _g + 5.59, 0.25, WLOCH_ACCENT)
	kit_flood(FLOOD_WARM)
	kit_gateway(middle, _g + 0.08, 3.58, 1.32, wall.lightened(0.2))
	for side: float in [middle - 1.75, middle + 1.75]:
		kit_pilaster(side, _g + 0.31, _g + 5.48, wall.darkened(0.12), 0.48, 0.24)
	kit_lobby(middle - 0.91, middle + 0.91, 3.32, Color("#efe1c6"), true)
	kit_balcony_run(middle - 2.13, middle + 2.13, _g + 6.38, Rail.SCREEN, PAL_IRON, wall, 0.77)
	kit_shade(middle - 2.05, middle + 2.05, _g + 6.18, 0.23, wall)
	kit_ledge(middle - 1.07, middle + 1.07, _g + 0.14, 0.10, WLOCH_ACCENT, 0.16)
	_kquad(middle + 1.8, middle + 2.48, _g + 2.06, _g + 2.58, 0.07, PAL_BRONZE)
	_dabrowskiego_letters("6", middle + 2.14, _g + 2.17, 0.049, Color("#e7d7b3"), M_STONE)
	_flood = false


## The terracotta crown keeps the lower terrace, rear recess and recessed west roof.
## docs/landmarks/specs/brain_embassy.md
func _build_brain_embassy(site: Dictionary) -> void:
	var body := kit_ccw(_simplify(site["zone"][0], 0.43))
	_g = _ground_under(body)
	_mode = M_STONE
	var terrace := _g + 18.5
	var wall := Color("#bcb7aa")
	var metal := Color("#678077")
	var roof := Color("#666970")
	var crown_roof := Color("#aaa49a")
	_prism(body, _g - 0.65, terrace - 0.34, wall, Color.TRANSPARENT)
	_prism(_ring_out(body, 0.13), terrace - 0.34, terrace - 0.08, metal, metal)
	_prism(_ring_out(body, -0.22), terrace - 0.08, terrace, metal, roof)
	kit_front(Vector2(-664.0, -374.7), Vector2(-625.7, -383.0))
	var crown := kit_ccw(_lpoly([[1.7, -2.2], [37.35, -2.2], [37.35, -22.25], [25.1, -22.25],
		[25.1, -13.95], [8.55, -13.75], [8.55, -12.1], [1.7, -12.1]]))
	_prism(crown, terrace, _g + 25.6, BRAIN_ACCENT, crown_roof)
	_lbox(5.0, -20.85, 3.3, 0.78, terrace, _g + 25.15, BRAIN_ACCENT, M_STONE, crown_roof)
	_lbox(2.6, -16.1, 0.9, 3.95, terrace, _g + 24.65, BRAIN_ACCENT, M_STONE, crown_roof)
	_lbox(28.2, -11.1, 2.0, 1.85, _g + 25.6, _g + 26.35, Color("#9d968b"), M_STONE, Color("#b8b2a7"))
	_collide(body)
	var south_cap := [_w(1.7, -2.2), _w(37.35, -2.2)]
	var east_cap := [_w(37.35, -2.2), _w(37.35, -22.25)]
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var out := _out(body, a, b)
		if i in [0, 1]:
			_brain_embassy_street(a, b, out, wall, i == 0)
		elif i != 7:
			_dabrowskiego_punched(a, b, out, [_g + 2.1, _g + 5.55, _g + 8.85, _g + 12.15, _g + 15.45],
					3.6, "office_rows")
	kit_front(south_cap[0], south_cap[1])
	_brain_embassy_attic([-0.50, 1, 1, 1, 0.88, 1, 1, -0.42], wall)
	kit_front(east_cap[0], east_cap[1])
	_brain_embassy_attic([-0.38, 1, 1, 1, -0.40], wall)


## The lower stone grid has seven fields on Czackiego and twelve on Dowcip.
func _brain_embassy_street(a: Vector2, b: Vector2, out: Vector2, wall: Color, czackiego: bool) -> void:
	var w := kit_front_out(a, b, out)
	var axes := kit_rhythm(0.0, w, BRAIN_CZACKIEGO if czackiego else BRAIN_DOWCIP)
	var base := wall.darkened(0.19)
	var glass := Color("#667581")
	var hw := 0.92 if czackiego else 1.0
	kit_night("office_rows", 18.5)
	kit_casements(axes, [_g + 4.95, _g + 8.35, _g + 11.75, _g + 15.15], 2.49, hw,
			BRAIN_FRAME, glass, Bars.MULLION)
	kit_lesenes(0.56, w - 0.59, _g + 4.57, _g + 17.73, axes.size() + 1, wall.lightened(0.13), 0.31)
	for sill: float in [4.95, 8.35, 11.75, 15.15]:
		kit_ledge(0.14, w - 0.14, _g + sill - 0.28, 0.08, wall.lightened(0.12), 0.09)
	kit_shade(0.2, w - 0.2, _g + 17.99, 0.21, wall)
	kit_ledge(0.10, w - 0.10, _g + 4.41, 0.16, base, 0.17)
	kit_ledge(0.10, w - 0.10, _g + 0.11, 0.41, base, 0.10)
	if czackiego:
		for i in [0, 1, 2, 3]:
			kit_shopfront(axes[i], _g + 0.16, _g + 3.62, 1.10, BRAIN_FRAME, glass, base)
		for i in [4, 5, 6]:
			kit_casement(axes[i], _g + 1.35, 1.78, 0.70, BRAIN_FRAME, glass, Bars.MULLION)
		var entry: float = axes[2]
		kit_lobby(entry - 0.86, entry + 0.86, 3.32, Color("#eee2c9"), true)
		kit_face(0.07)
		kit_canopy(entry, _g + 3.80, 1.24, 0.82, Color("#697873"), wall)
		kit_face(0.0)
		var sign: float = axes[0] + 0.35
		_kquad(sign - 1.39, sign + 1.39, _g + 3.70, _g + 4.28, 0.076, Color("#8c4842"))
		_dabrowskiego_letters("BIURO", sign, _g + 3.80, 0.072, Color("#fce7cd"), M_LAMP)
	else:
		for i in range(1, axes.size() - 1):
			kit_casement(axes[i], _g + 1.44, 1.76, 0.61, BRAIN_FRAME, glass, Bars.MULLION, false)


func _brain_embassy_attic(rhythm: Array, wall: Color) -> void:
	kit_night("office_rows", 25.6)
	var axes := kit_rhythm(0.0, _front_w, rhythm)
	kit_casements(axes, [_g + 19.1, _g + 22.45], 2.2, 1.07, BRAIN_FRAME, PAL_GLASS_STEEL,
			Bars.NONE, false)
	kit_ledge(0.05, _front_w - 0.05, _g + 21.82, 0.13, wall.darkened(0.13), 0.07)


## The named H separates the east roof, the lower west range and the high transverse hall.
## docs/landmarks/specs/dom_technika.md
func _build_dom_technika(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.62))
	_g = _ground_under(ring)
	_mode = M_STONE
	var wall := Color("#beb9ad")
	var roof := Color("#686b6e")
	var body_top := _g + 20.0
	kit_front(Vector2(-609.8, -315.0), Vector2(-618.2, -350.5))
	# The street elevations get their stone wash before the rest of the H is emitted.
	kit_flood(FLOOD_WARM)
	for i in 13:
		var a := ring[i]
		var b := ring[i + 1]
		var out := _out(ring, a, b)
		_wall(a, b, _g - 0.65, _g + 6.60, out, TECHNIKA_ACCENT.lerp(wall, 0.31))
		_wall(a, b, _g + 6.60, body_top, out, wall)
	_flood = false
	_prism(ring, _g - 0.65, body_top, wall, Color.TRANSPARENT)
	for front: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -17.5, 42.0, 20.0))):
		_prism(kit_ccw(front), body_top, _g + 21.3, wall, roof)
	var attic := _lrect(Rect2(0.7, -15.85, 35.2, 13.45))
	_prism(attic, _g + 21.3, _g + 24.4, wall.darkened(0.10), Color.TRANSPARENT)
	_frustum(attic, _g + 24.4, _lrect(Rect2(1.8, -11.65, 33.0, 4.45)), _g + 25.4, roof, roof)
	for rear: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -43.5, 42.0, 18.4))):
		_prism(kit_ccw(rear), body_top, _g + 21.0, wall.darkened(0.10), roof.darkened(0.10))
	_hip(18.15, -32.4, 17.5, 6.3, _g + 21.0, 1.6, roof.darkened(0.10))
	for link: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(Rect2(-2.0, -25.1, 42.0, 7.6))):
		_prism(kit_ccw(link), body_top, _g + 24.7, wall.darkened(0.06), roof)
	var hall := _lrect(Rect2(11.2, -27.7, 13.0, 11.2))
	_prism(hall, _g + 21.05, _g + 24.7, wall.darkened(0.06), Color.TRANSPARENT)
	_frustum(hall, _g + 24.7, _lrect(Rect2(14.2, -25.6, 6.7, 7.0)), _g + 25.8, roof, roof)
	_lbox(24.45, -17.65, 1.7, 1.9, _g + 24.2, _g + 28.9, wall.lightened(0.08), M_STONE, roof)
	_lbox(7.1, -8.8, 1.44, 1.0, _g + 24.85, _g + 25.95, wall.darkened(0.17), M_STONE, roof)
	_lbox(31.2, -7.9, 0.9, 0.7, _g + 24.75, _g + 25.8, wall.darkened(0.17), M_STONE, roof)
	_lbox(8.45, -32.5, 1.5, 1.16, _g + 22.1, _g + 23.75, wall.darkened(0.16), M_STONE, roof)
	_lbox(31.8, -34.55, 1.16, 0.9, _g + 21.7, _g + 23.35, wall.darkened(0.16), M_STONE, roof)
	_collide(ring)
	var axis_points := PackedVector2Array()
	for u: float in kit_rhythm(0.0, 36.48, TECHNIKA_RHYTHM):
		axis_points.append(_w(u, 0.0))
	var attic_front := [_w(0.7, -2.4), _w(35.9, -2.4)]
	for i in axis_points.size():
		var edge := 12 - i * 2
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_dom_technika_axis(i, clampf(_local(axis_points[i]).x, 2.1, width - 2.1), width, wall)
	kit_flood(FLOOD_WARM)
	for edge in [1, 3, 5, 7, 9, 11]:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_shade(0.06, width - 0.06, _g + 7.96, 0.30, wall)
		kit_shade(0.06, width - 0.06, _g + 19.86, 0.28, wall.lightened(0.19))
	_flood = false
	kit_front(attic_front[0], attic_front[1])
	kit_night("public_dark", 24.4)
	var attic_rhythm := [-0.5, 1, 1, 1, 1, 1, 1, 1, 1, -0.35, 1, 1, 1, 1, 1, 1, 1, 1,
		-0.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.5]
	kit_casements(kit_rhythm(0.0, _front_w, attic_rhythm), [_g + 21.8], 1.42, 0.33, TECHNIKA_FRAME,
			PAL_GLASS_STEEL, Bars.NONE, false)
	for i in [15, 17, 19, 20, 22, 23, 25, 27, 29, 31, 32, 33, 34, 36, 37, 39, 41]:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_dabrowskiego_punched(a, b, _out(ring, a, b),
				[_g + 1.55, _g + 5.18, _g + 8.9, _g + 12.62, _g + 16.3], 3.4, "public_dark")


## The seven dressed axes follow the measured projections and recesses of the signed street wall.
func _dom_technika_axis(i: int, u: float, width: float, wall: Color) -> void:
	var trim := wall.lightened(0.26)
	var base := TECHNIKA_ACCENT.lerp(wall, 0.31)
	var glass := PAL_GLASS_STEEL
	kit_night("public_dark", 21.3)
	kit_flood(FLOOD_WARM)
	if i in [0, 3, 6]:
		var centre := i == 3
		kit_gateway(u, _g + 0.05, 3.87 if centre else 3.21, 1.31 if centre else 0.96,
				trim, not centre)
		if centre:
			kit_lobby(u - 1.0, u + 1.0, 3.49, Color("#efe1c2"), true)
			kit_canopy(u, _g + 4.78, 1.47, 0.68, PAL_IRON, base)
	else:
		kit_casement(u, _g + 0.94, 2.66, 1.12, TECHNIKA_FRAME, glass, Bars.THIRDS)
	kit_casement(u, _g + 4.83, 1.75, 0.86, TECHNIKA_FRAME, glass, Bars.THIRDS)
	kit_tenement_window(u, _g + 8.45, 2.42, 0.89, TECHNIKA_FRAME, trim, Head.HOOD, glass)
	kit_tenement_window(u, _g + 12.1, 3.25, 1.07, TECHNIKA_FRAME, trim, Head.ARCH, glass, Bars.CROSS)
	kit_ledge(0.04, width - 0.04, _g + 7.66, 0.30, base, 0.31)
	kit_ledge(0.04, width - 0.04, _g + 19.58, 0.28, trim, 0.34)
	kit_shade(0.07, width - 0.07, _g + 19.56, 0.23, wall)
	if i in [0, 3, 6]:
		kit_pediment(u, minf(u, width - u) - 0.23, _g + 17.27, 1.48 if i == 3 else 0.94,
				trim, trim.darkened(0.11), 0.55)
		kit_balcony_run(u - 1.57, u + 1.57, _g + 11.9, Rail.SCREEN, PAL_IRON, trim, 0.54)
	if i in [2, 3, 4]:
		for side: float in [u - 1.65, u + 1.65]:
			kit_pilaster(side, _g + 8.1, _g + 17.43, trim, 0.51, 0.21)
	else:
		kit_lesenes(0.23, width - 0.23, _g + 8.1, _g + 17.24, 2, trim, 0.39)
	if i == 2:
		_kquad(u - 1.47, u + 1.47, _g + 3.81, _g + 4.51, 0.065, Color("#49413a"))
		# The restaurant letters share the closing lobby's evening phase.
		_dabrowskiego_letters("BAR", u, _g + 3.96, 0.073, Color("#fff0d5"), pack_pane(0, 0.25, 0.7))
	_flood = false


## Plain windows on the backs and in the courts, where the city view needs no carved surrounds.
func _dabrowskiego_punched(a: Vector2, b: Vector2, out: Vector2, rows: Array, spacing: float,
		profile: String) -> void:
	var width := kit_front_out(a, b, out)
	if width < 2.4:
		return
	kit_night(profile)
	var cols := _dabrowskiego_grid(width, maxi(1, roundi(width / spacing)))
	kit_panes(cols, rows, 1.35, 2.03, PAL_GLASS_STEEL)


func _dabrowskiego_grid(width: float, bays: int) -> Array[float]:
	var weights: Array = []
	weights.resize(bays)
	weights.fill(1.0)
	return kit_rhythm(0.45, width - 0.45, weights)


## Wall-mounted lettering uses the shared glyphs and the same mesh as the façade.
func _dabrowskiego_letters(word: String, centre: float, y: float, pitch: float, colour: Color, mode: float) -> void:
	var width := -1
	for letter in word:
		width += _pow_glyph_w(letter) + 1
	var u := centre - float(width) * pitch * 0.5
	for letter in word:
		for pixel: Vector2i in _pow_glyph(letter):
			var x := u + pixel.x * pitch
			var h := y + (6 - pixel.y + PixelFont.BODY) * pitch
			_kquad(x, x + pitch, h, h + pitch, _face + 0.13, colour, mode)
		u += (_pow_glyph_w(letter) + 1) * pitch


# --- City offices (docs/landmarks/specs/urzad_miasta.md) ----------------------------------------

const UM_WALL := Color("#c4b9a9")
const UM_COPPER := Color("#6d8d78")
const UM_ROOF := Color("#626970")
const UM_EAVE := 23.3


func _find_urzad_miasta(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	# The run's box centre and the map outline's vertex mean both fall in the open court.
	var survey_centre := _square(Vector2(-869.9, -415.0), 1.0)
	var osm_centre := _square(Vector2(-873.4, -419.5), 1.0)
	_add_site("urzad_miasta", [outline, survey_centre, osm_centre])


## Green street roofs and the plain flat rear wing share one mapped outline.
func _build_urzad_miasta(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var origin := Vector2(-858.7, -446.3)
	kit_front(origin, origin + Vector2(-0.942, 0.335))
	var front := _lpoly([
		[0.0, 0.0], [34.02, 0.11], [33.38, -15.4], [29.75, -15.31],
		[28.22, -16.7], [25.94, -16.56], [25.26, -15.53], [21.47, -15.92],
		[20.74, -13.85], [18.12, -15.73], [-1.58, -15.84],
	])
	var east_wing := _lpoly([
		[5.56, -15.8], [18.12, -15.73], [18.42, -32.71], [18.42, -36.7], [5.93, -36.7],
	])
	var rear := _lpoly([
		[5.93, -36.7], [18.42, -36.7], [18.42, -32.71], [28.38, -32.67],
		[28.39, -30.01], [33.30, -30.07], [32.55, -54.53], [25.79, -54.92],
		[25.69, -45.09], [6.08, -44.85],
	])
	var foot := _g - 0.8
	_prism(front, foot, _g + UM_EAVE, UM_WALL, UM_COPPER)
	_prism(east_wing, foot, _g + 25.7, UM_WALL.darkened(0.08), UM_ROOF)
	_prism(rear, foot, _g + 27.2, UM_WALL.darkened(0.06), UM_ROOF.lightened(0.20))
	_collide(front)
	_collide(east_wing)
	_collide(rear)

	_hip(4.2, -8.0, 4.8, 7.65, _g + UM_EAVE, 3.6, UM_COPPER.darkened(0.14))
	_frustum(_rect(16.9, -7.85, 8.1, 7.8), _g + UM_EAVE,
			_rect(16.9, -7.85, 3.7, 0.15), _g + 29.5, UM_COPPER, UM_COPPER.darkened(0.06))
	_gable(33.6, 25.02, -7.8, 7.6, _g + UM_EAVE, 3.8, UM_WALL, UM_COPPER.darkened(0.10),
			false)
	# The raised stone front shoulders into the hip behind the street eave.
	var gable := _lrect(Rect2(10.95, -1.36, 11.8, 1.58))
	_prism(gable, _g + UM_EAVE, _g + UM_EAVE + 0.65, UM_WALL, Color.TRANSPARENT)
	var shoulder := _lrect(Rect2(12.18, -1.15, 9.34, 1.32))
	_frustum(gable, _g + UM_EAVE + 0.65, shoulder, _g + UM_EAVE + 2.18, UM_WALL)
	_frustum(shoulder, _g + UM_EAVE + 2.18, _lrect(Rect2(14.7, -1.04, 4.3, 1.16)),
			_g + UM_EAVE + 3.53, UM_WALL, UM_ROOF)

	for stair: Vector3 in [Vector3(27.0, -15.1, 2.65), Vector3(22.1, -14.5, 1.76)]:
		var ring := _circle(_w(stair.x, stair.y), stair.z, 10)
		_prism(ring, foot, _g + 23.18, UM_WALL.darkened(0.04), Color.TRANSPARENT)
		_frustum(ring, _g + 23.18, _circle(_w(stair.x, stair.y), stair.z * 0.82, 10),
				_g + 23.85, UM_ROOF, UM_ROOF)
	_lbox(22.8, -39.25, 1.55, 2.2, _g + 27.2, _g + 29.4,
			UM_WALL.darkened(0.16), M_STONE, UM_ROOF)
	_lbox(12.6, -26.5, 0.53, 6.2, _g + 25.7, _g + 26.6,
			UM_ROOF.lightened(0.20), M_STONE)
	_lbox(28.2, -49.1, 1.75, 1.45, _g + 27.2, _g + 28.45,
			UM_ROOF.lightened(0.23), M_STONE)
	_um_elevations(front, east_wing, rear)


const UM_ACCENT := Color("#77716b")
const UM_FRAME := Color("#efede5")
const UM_GLASS := Color("#63727b")


## The street front has a tall rusticated base, three arches and a grouped stone middle.
func _um_elevations(front: PackedVector2Array, east_wing: PackedVector2Array,
		rear: PackedVector2Array) -> void:
	var width := kit_front_out(front[0], front[1], _out(front, front[0], front[1]))
	kit_night("public_dark")
	var bays := kit_rhythm(0.5, width - 0.5, [0.85, 1, 1.18, 1.25, 1.18, 1, 0.85])
	var trim := UM_ACCENT.lerp(UM_WALL, 0.36)
	kit_face(-0.01)
	kit_ledge(0.12, width - 0.12, _g - 0.25, 0.69, UM_ACCENT, 0.11)
	kit_face(0.0)
	for i in bays.size():
		var u := bays[i]
		for y: float in [_g + 7.35, _g + 11.05, _g + 14.75, _g + 18.42]:
			var hw := 1.42 if i in [2, 3, 4] else 1.13
			kit_tenement_window(u, y, 2.16, hw, UM_FRAME, trim,
					Head.LINTEL if y < _g + 11.0 else Head.NONE, UM_GLASS, Bars.TEE)
		if i not in [2, 3, 4]:
			kit_lesenes(u, u, _g + 1.25, _g + 4.09, 1, UM_FRAME, 2.28)
			kit_panes([u - 0.55, u + 0.55], [_g + 1.33], 1.02, 2.68, UM_GLASS, 0.065, false)
	kit_face(0.03)
	for y: float in [_g + 6.82, _g + 22.83]:
		kit_shade(0.2, width - 0.22, y, 0.19, UM_WALL)
	kit_face(0.0)
	for i in [1, 5]:
		var u := bays[i]
		kit_balcony_run(u - 1.42, u + 1.42, _g + 11.0, Rail.SCREEN,
				UM_ACCENT.darkened(0.28), UM_WALL, 0.48)
	# The portal surround carries the warm wash. Its high glass stays lit after hours.
	kit_flood(FLOOD_WARM)
	kit_gateway(bays[3], _g + 0.55, 3.55, 1.54, trim)
	for i in [3, 4]:
		var pier := (bays[i - 1] + bays[i]) * 0.5
		kit_lesenes(pier, pier, _g + 0.85, _g + 6.38, 1, UM_WALL, 0.38)
	_flood = false
	for i in [2, 4]:
		var u := bays[i]
		kit_gateway(u, _g + 1.21, 2.54, 1.23, trim)
		kit_panes([u - 0.56, u + 0.56], [_g + 1.39], 1.02, 2.27, UM_GLASS, 0.085, false)
	kit_crown_band(_g + 3.76, _g + 4.55, Color("#c09e70"), bays[3] - 1.02, bays[3] + 1.02)
	kit_lesenes(bays[3] + 2.19, bays[3] + 2.19, _g + 2.1, _g + 2.44, 1, UM_FRAME, 0.39)

	var side_rows := [_g + 5.1, _g + 8.62, _g + 12.15, _g + 15.67, _g + 19.19]
	var a := front[-1]
	var b := front[0]
	width = kit_front_out(a, b, _out(front, a, b))
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.4, width - 0.4, [0.9, 1, -1.2, 1, 0.9]), side_rows,
			1.87, 0.83, UM_FRAME, UM_GLASS, Bars.MULLION, true)
	a = east_wing[-1]
	b = east_wing[0]
	width = kit_front_out(a, b, _out(east_wing, a, b))
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.35, width - 0.35, [1, 1, 1, 1, 1, -0.85, 1, 1, 1]),
			side_rows, 1.74, 0.64, UM_FRAME, UM_GLASS, Bars.NONE, false)

	var courts := [[east_wing, 1], [rear, 2], [rear, 3], [rear, 5], [rear, 6], [rear, 7], [rear, 8]]
	for facade: Array in courts:
		var ring: PackedVector2Array = facade[0]
		var edge: int = facade[1]
		a = ring[edge]
		b = ring[(edge + 1) % ring.size()]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var bays_inside := _spread(0.55, width - 0.55, maxi(1, roundi(width / 3.0)))
		kit_panes(bays_inside, [_g + 2.3], 1.18, 1.65, UM_GLASS.darkened(0.12), 0.05, false)
		kit_panes(bays_inside, [_g + 5.8, _g + 9.3, _g + 12.8, _g + 16.3, _g + 19.8, _g + 23.2],
				1.18, 1.65, UM_GLASS.darkened(0.12))


## docs/landmarks/specs/hotel_mazowiecki.md. Street range and two lower roof levels in the court.
const MAZOWIECKI_WALL := Color("#aaa397")
const MAZOWIECKI_ACCENT := Color("#66615c")
const MAZOWIECKI_FRAME := Color("#ded8c9")
const MAZOWIECKI_GLASS := Color("#535e66")


func _build_hotel_mazowiecki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(-739.3, -396.6), Vector2(-734.5, -365.1))
	var wall := MAZOWIECKI_WALL
	var foot := MAZOWIECKI_ACCENT
	var street_roof := Color("#777b83")
	var yard_roof := Color("#55585d")
	var street_edges := _lpoly([[0.0, 0.0], [31.86, 0.0], [31.62, -12.99],
		[22.21, -13.0], [21.28, -14.86], [10.86, -14.83], [10.06, -12.93], [1.07, -12.99]])
	var street := kit_ccw(street_edges)
	_prism(street, _g - 0.8, _g + 4.3, foot, Color.TRANSPARENT)
	_prism(street, _g + 4.3, _g + 17.3, wall, street_roof)
	var attic := _rect(16.0, -6.81, 15.55, 6.05)
	_prism(attic, _g + 17.3, _g + 19.8, wall.lightened(0.06), Color.TRANSPARENT)
	_gable(31.55, 0.45, -6.81, 6.05, _g + 19.8, 2.3, street_roof, street_roof)
	_hip(16.12, -13.55, 5.15, 1.25, _g + 17.3, 2.5, street_roof)
	for u: float in [4.7, 13.35, 24.55, 28.25]:
		_lbox(u, -6.85, 0.48, 0.59, _g + 21.75, _g + 22.8, wall.darkened(0.12), M_STONE)

	var yard_edges := _lpoly([[2.75, -17.3], [31.4, -17.6], [30.88, -32.0], [2.98, -31.51]])
	var yard := kit_ccw(yard_edges)
	_prism(yard, _g - 0.8, _g + 6.7, wall.darkened(0.21), yard_roof)
	_parapet(yard, _g + 6.7, 0.28, wall.darkened(0.09))
	_lbox(6.15, -15.05, 4.65, 2.45, _g - 0.8, _g + 5.1, wall.darkened(0.18), M_STONE, yard_roof)
	_lbox(26.95, -15.32, 4.48, 2.45, _g - 0.8, _g + 5.1, wall.darkened(0.18), M_STONE, yard_roof)
	_collide(kit_ccw(_simplify(outline, 0.35)))
	var attic_front := _lpoly([[0.45, -0.76], [31.55, -0.76]])
	var blade := _lpoly([[13.67, 0.0], [13.67, 0.72], [13.82, 0.72], [13.82, 0.0]])
	_prism(kit_ccw(blade), _g + 2.71, _g + 3.62, MAZOWIECKI_ACCENT, MAZOWIECKI_ACCENT)
	_mazowiecki_facades(street_edges, attic_front, yard_edges, blade)


func _mazowiecki_facades(street: PackedVector2Array, attic_front: PackedVector2Array,
		yard: PackedVector2Array, blade: PackedVector2Array) -> void:
	var width := kit_front_out(street[0], street[1], _out(street, street[0], street[1]))
	kit_night("hotel_grid", 19.8)
	kit_flat(2.88)
	var upper := [-0.4, 1, 1, 1.03, 1, 1.03, 1.03, 1, 1.03, 1, 1, -0.4]
	var bays := kit_rhythm(0.34, width - 0.34, upper)
	var rows := [_g + 5.22, _g + 8.22, _g + 11.22, _g + 14.22]
	kit_casements(bays, rows, 1.77, 0.83, MAZOWIECKI_FRAME, MAZOWIECKI_GLASS, Bars.CROSS, true)
	kit_ledge(0.07, width - 0.07, _g + 4.16, 0.19, MAZOWIECKI_FRAME, 0.13)
	kit_ledge(0.07, width - 0.07, _g + 17.05, 0.23, MAZOWIECKI_FRAME, 0.17)
	kit_shade(0.08, width - 0.08, _g + 16.92, 0.16, MAZOWIECKI_WALL)
	var arches := kit_rhythm(0.38, width - 0.38, [-0.4, 1, 1, 1.15, 1.15, 1, 1, 1, -0.4])
	var pier_start := 0.08
	for i in arches.size():
		var u := arches[i]
		var hw := 1.45 if i in [2, 3] else 1.18
		var stone := MAZOWIECKI_ACCENT.lightened(0.16)
		for y: float in [0.55, 0.92, 1.34, 1.76, 2.16, 2.54, 2.96, 3.35, 3.76]:
			kit_shade(pier_start, u - hw - 0.31, _g + y, 0.045, MAZOWIECKI_ACCENT)
		pier_start = u + hw + 0.31
		kit_gateway(u, _g + 0.17, 2.03, hw, stone)
		if i == 3:
			kit_lobby(u - hw + 0.12, u + hw - 0.12, 2.13, Color("#b5a080"))
			kit_face(0.116)
			kit_lesenes(u - hw + 0.12, u + hw - 0.12, _g + 0.18, _g + 2.10, 3, MAZOWIECKI_ACCENT, 0.10)
			kit_letters("HOTEL", u, _g + 3.77, 0.34, Color("#eedabc"), M_LAMP)
			kit_face(0.0)
		else:
			kit_panes([u - hw * 0.45, u + hw * 0.45], [_g + 0.64],
					hw * 0.83, 1.42, MAZOWIECKI_GLASS, 0.082, false)
	for y: float in [0.55, 0.92, 1.34, 1.76, 2.16, 2.54, 2.96, 3.35, 3.76]:
		kit_shade(pier_start, width - 0.08, _g + y, 0.045, MAZOWIECKI_ACCENT)

	width = kit_front_out(attic_front[0], attic_front[1], _out(street, street[0], street[1]))
	kit_night("hotel_grid", 19.8)
	kit_flat(2.88)
	bays = kit_rhythm(0.18, width - 0.18, upper)
	kit_casements(bays, [_g + 18.1], 0.96, 0.6, MAZOWIECKI_FRAME, MAZOWIECKI_GLASS, Bars.NONE, false)

	for face: Array in [[6, 7, [-0.6, 1, 1]], [4, 5, [1.2, 1.2]], [2, 3, [1, 1, -0.7]]]:
		var a := street[face[0]]
		var b := street[face[1]]
		width = kit_front_out(a, b, _out(street, a, b))
		kit_night("hotel_grid", 19.8)
		kit_flat(3.8)
		var back := kit_rhythm(0.28, width - 0.28, face[2])
		kit_panes(back, rows, 1.35, 1.62, MAZOWIECKI_GLASS)
		kit_lesenes(0.25, width - 0.25, _g + 4.29, _g + 17.16, 3, MAZOWIECKI_WALL.darkened(0.13), 0.14)
		if face[0] == 4:
			kit_panes([width * 0.5], [_g + 4.59, _g + 7.59, _g + 10.59, _g + 13.59],
					0.67, 1.79, MAZOWIECKI_GLASS.darkened(0.18), 0.07, false)

	for i in [1, 2, 3]:
		var a := yard[i]
		var b := yard[(i + 1) % yard.size()]
		width = kit_front_out(a, b, _out(yard, a, b))
		kit_night("hotel_grid", 6.7)
		var rhythm := [1, 1, 1, -1.2, 1, 1, 1] if i == 2 else [-1.2, 1, 1, 1, -0.6]
		var service := kit_rhythm(0.5, width - 0.5, rhythm)
		kit_panes(service, [_g + 1.2, _g + 4.12], 1.64, 1.45, MAZOWIECKI_GLASS.darkened(0.13))

	for i in [0, 2]:
		var a := blade[i]
		var b := blade[i + 1]
		width = kit_front_out(a, b, _out(blade, a, b))
		kit_crown_band(_g + 2.78, _g + 3.55, Color("#a56b39"), 0.03, width - 0.03, true)
		kit_face(0.11)
		for j in 5:
			kit_letters("HOTEL".substr(j, 1), width * 0.5, _g + 3.43 - 0.137 * j,
					0.105, Color("#f3deba"), M_LAMP)


# Heurich's tenement and the adjoining office wing. See the kamienica_krasinskich spec.
const KRASINSKICH_ORIGIN := Vector2(-750.0, -550.0)
const KRASINSKICH_AXIS := Vector2(0.964, -0.267)
const KRASINSKICH_STONE := Color("#d8d5cd")
const KRASINSKICH_TRIM := Color("#8a8278")
const KRASINSKICH_FRAME := Color("#454747")
const KRASINSKICH_GLASS := Color("#687a84")
const KRASINSKICH_MODERN := Color("#c9c9c2")
const KRASINSKICH_ROOF := Color("#55585e")
const KRASINSKICH_LINK := Color("#627078")
const KRASINSKICH_ZINC := Color("#8a9092")


func _build_kamienica_krasinskich(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(KRASINSKICH_ORIGIN, KRASINSKICH_ORIGIN + KRASINSKICH_AXIS)
	var historic := _lpoly([
		[-13.2, -29.5], [14.5, -29.5], [14.5, -14.5], [3.6, -14.5],
		[3.6, 8.5], [14.5, 8.5], [14.5, 18.4], [12.5, 18.4],
		[12.5, 21.4], [-13.0, 22.1], [-15.1, 20.2],
	])
	var modern := _lpoly([
		[18.0, -29.4], [46.85, -29.4], [48.2, 20.65], [29.7, 21.1],
		[29.6, 17.0], [18.0, 17.0], [18.0, 8.5], [26.1, 8.5],
		[26.1, -14.5], [18.0, -14.5],
	])
	_prism(historic, _g - 0.85, _g + 29.5, KRASINSKICH_STONE, KRASINSKICH_ROOF)
	var west_deck := _lpoly([
		[-13.2, -29.5], [-3.1, -29.5], [-3.1, 21.82], [-13.0, 22.1], [-15.1, 20.2],
	])
	_prism(west_deck, _g + 29.5, _g + 30.2, KRASINSKICH_STONE, KRASINSKICH_ROOF)
	_prism(modern, _g - 0.85, _g + 25.9, KRASINSKICH_MODERN, KRASINSKICH_ROOF.lightened(0.16))
	var modern_top := kit_ccw(_grown(modern, -1.2))
	_prism(modern_top, _g + 25.9, _g + 28.6, KRASINSKICH_LINK.darkened(0.15), KRASINSKICH_ROOF)

	# The link facings close the north and south ends of the seam between the two U plans.
	# The existing wing walls close its east and west sides.
	for link: Array in [[-28.2, -14.5, 28.9], [8.5, 17.0, 28.4]]:
		var low: float = link[0]
		var high: float = link[1]
		var y := _g + float(link[2])
		_wall(_w(14.5, low), _w(18.0, low), _g - 0.85, y, -_b, KRASINSKICH_LINK)
		_wall(_w(14.5, high), _w(18.0, high), _g - 0.85, y, _b, KRASINSKICH_LINK)
		_cap(_lrect(Rect2(14.5, low, 3.5, high - low)), y, KRASINSKICH_ROOF)

	_cap(_lrect(Rect2(3.6, -14.5, 22.5, 23.0)), _g + 0.06, Color("#414741"))
	_lbox(18.4, -1.0, 5.2, 4.0, _g, _g + 4.0, KRASINSKICH_MODERN, M_STONE, KRASINSKICH_ROOF)
	_collide(kit_ccw(_simplify(outline, 0.36)))
	_krasinskich_roof_plant()
	# Read the north and south walls from the wing rings and the roof setback from its own ring.
	var link_south_a := _w(14.5, 17.0)
	var link_south_b := _w(18.0, 17.0)
	var link_out := _b
	_krasinskich_old_front(historic, 10,
			[1, 1, 1, 1.18, 1, 1, 1, 1, 1, 1, 1, 1, 1.18, 1, 1, 1],
			[1, 1, 1, 1.18, 1, 1, 1.18, 1])
	_krasinskich_old_front(historic, 0, [1, 1, 1, 1.2, 1, 1, 1, -0.5], [1, 1, 1])
	_krasinskich_old_front(historic, 8, [0.85, 1, 1, 1, 1.15, 1, 1, 1, -0.75], [1, 1, 1])
	_krasinskich_old_front(historic, 9, [1], [1])
	_krasinskich_new_front(modern, 0, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	_krasinskich_new_front(modern, 1, [1, 1, 1, 1, 1, -0.48, 1, 1, 1, 1, 1, -0.48, 1, 1, 1, 1, 1])
	_krasinskich_new_front(modern, 2, [1, 1, 1, -0.7, 1.1, 1, 1])
	_krasinskich_new_front(modern, 4, [1, 1, 1])
	_krasinskich_attic_glass(modern_top)
	_krasinskich_court(historic, [2, 3, 4])
	_krasinskich_court(modern, [6, 7, 8])
	var seam := kit_front_out(link_south_a, link_south_b, link_out)
	kit_night("office_rows", 28.4)
	kit_curtain(0.16, 2.14, _g + 4.22, _g + 27.9, 0.98, 3.4,
			KRASINSKICH_GLASS, KRASINSKICH_LINK, KRASINSKICH_FRAME)
	kit_night("glass_lantern")
	kit_stair_strip(seam - 0.70, _g + 4.22, _g + 27.9, 0.35,
			KRASINSKICH_FRAME, Color("#b0aba0"), 3.4)
	kit_lobby(0.20, seam - 0.20, 3.92, Color("#958577"))


## Astragal and shadow lines separate the shop and mezzanine from the stone upper floors.
func _krasinskich_old_front(ring: PackedVector2Array, edge: int, rhythm: Array, shop_rhythm: Array) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", 29.5)
	var bays := kit_rhythm(0.13, width - 0.13, rhythm)
	var half_opening := minf(0.65, (width - 0.26) / rhythm.size() * 0.26)
	for u: float in bays:
		kit_tenement_window(u, _g + 9.05, 2.53, half_opening, KRASINSKICH_FRAME,
				KRASINSKICH_TRIM, Head.LINTEL, KRASINSKICH_GLASS, Bars.NONE)
	kit_casements(bays, [_g + 13.15, _g + 17.15], 2.88, half_opening,
			KRASINSKICH_FRAME, KRASINSKICH_GLASS, Bars.MULLION, false)
	kit_casements(bays, [_g + 21.15], 2.88, half_opening,
			KRASINSKICH_FRAME, KRASINSKICH_GLASS, Bars.NONE, false)
	kit_panes(bays, [_g + 26.43], half_opening * 1.72, 0.96, KRASINSKICH_GLASS)
	for y: float in [8.38, 12.71, 25.45, 28.92]:
		kit_shade(0.01, width - 0.01, _g + y, 0.19, KRASINSKICH_STONE)
	_kquad(0.02, width - 0.02, _g + 0.08, _g + 0.23, 0.04, KRASINSKICH_TRIM)
	kit_night("retail_podium", 7.88)
	var shops := kit_rhythm(0.21, width - 0.21, shop_rhythm)
	var shop_half := (width - 0.42) / shop_rhythm.size() * 0.42
	for i in shops.size():
		var u: float = shops[i]
		kit_shopfront(u, _g + 0.27, _g + 4.02, shop_half, KRASINSKICH_FRAME,
				KRASINSKICH_GLASS.darkened(0.18), KRASINSKICH_TRIM)
		kit_casement(u, _g + 4.93, 2.50, shop_half - 0.13, KRASINSKICH_FRAME,
				KRASINSKICH_GLASS, Bars.THIRDS, false)
		if edge == 10 and i in [2, 3, 5]:
			kit_lobby(u - shop_half + 0.12, u + shop_half * 0.40 - 0.10, 3.84,
					Color("#988979"), true)


## The addition's slimmer frames are grouped by the stone piers and the blind stair bay.
func _krasinskich_new_front(ring: PackedVector2Array, edge: int, rhythm: Array) -> void:
	var a := ring[edge]
	var b := ring[edge + 1]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", 25.9)
	var bays := kit_rhythm(0.45, width - 0.45, rhythm)
	var frame_half := (width - 0.9) / rhythm.size() * 0.27
	for sill: float in [1.30, 5.33, 9.36, 13.39, 17.42, 21.45]:
		for u: float in bays:
			_kquad(u - frame_half, u + frame_half, _g + sill - 0.10, _g + sill + 2.77,
					0.028, KRASINSKICH_FRAME)
		kit_panes(bays, [_g + sill], frame_half * 1.76, 2.52, KRASINSKICH_GLASS)
	kit_shade(0.05, width - 0.05, _g + 25.61, 0.20, KRASINSKICH_MODERN)


func _krasinskich_attic_glass(ring: PackedVector2Array) -> void:
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		if a.distance_squared_to(b) < 100.0:
			continue
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 28.6)
		kit_ribbon(0.45, width - 0.45, _g + 26.29, 1.83, 2.83, KRASINSKICH_FRAME, KRASINSKICH_GLASS)


func _krasinskich_court(ring: PackedVector2Array, edges: Array) -> void:
	for edge: int in edges:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 25.9)
		kit_panes(_spread(0.58, width - 0.58, maxi(2, roundi(width / 2.9))),
				[_g + 5.32, _g + 9.35, _g + 13.38, _g + 17.41, _g + 21.44],
				1.15, 1.96, KRASINSKICH_GLASS)


## The rooflight strip and plant banks are simplified into continuous roof masses.
func _krasinskich_roof_plant() -> void:
	var rooflights := _lpoly([
		[-12.5, -28.3], [-8.7, -28.3], [-9.4, 20.1], [-14.1, 20.1],
	])
	var rooflight_top := _lpoly([
		[-11.0, -28.0], [-9.1, -28.0], [-9.8, 19.8], [-12.5, 19.8],
	])
	_frustum(rooflights, _g + 30.2, rooflight_top, _g + 31.2,
			KRASINSKICH_ZINC, KRASINSKICH_LINK)
	for bank: Rect2 in [Rect2(6.1, -27.1, 2.3, 11.1), Rect2(10.5, -27.1, 2.3, 11.1),
			Rect2(23.0, -24.7, 9.0, 4.5), Rect2(35.0, -1.0, 8.4, 12.9),
			Rect2(-7.7, 13.7, 16.7, 5.4), Rect2(-7.2, -22.0, 5.0, 12.3)]:
		var modern := bank.position.x > 18.0
		var base := _g + (28.6 if modern else 29.5)
		_prism(_lrect(bank), base - 0.05, base + (1.6 if modern else 1.25),
				KRASINSKICH_ZINC.darkened(0.13), KRASINSKICH_ZINC)
	var east_plant := _lpoly([
		[35.0, -23.0], [42.7, -23.0], [42.7, -4.5], [39.0, -4.5],
		[39.0, -17.5], [35.0, -17.5],
	])
	var south_plant := _lpoly([
		[30.0, 0.0], [33.2, 0.0], [33.2, 13.0], [37.8, 13.0],
		[37.8, 15.0], [23.6, 15.0], [23.6, 11.5], [30.0, 11.5],
	])
	_prism(east_plant, _g + 28.55, _g + 30.2, KRASINSKICH_ZINC.darkened(0.13), KRASINSKICH_ZINC)
	_prism(south_plant, _g + 28.55, _g + 29.9, KRASINSKICH_ZINC.darkened(0.13), KRASINSKICH_ZINC)
