extends "res://scripts/landmarks/shared.gd"
## The three apartment houses across from Kino Femina. Each mapped house builds independently
## so a sector that contains only one side of the crossing gets the same mesh as the whole city.

const CrossingGround := preload("res://scripts/ground_kit.gd")
const CROSSING_KEY := "femina_crossing"
const CROSSING_CORNER := Vector2(-2054.2, -909.3)
const CROSSING_SOUTH := Vector2(0.47, 0.88)
const CROSSING_EAST := Vector2(0.88, -0.47)
const CROSSING_REVEAL := 0.45
const CROSSING_JOINERY := Color("#45372f")
const CROSSING_FRAME := Color("#e8dfcc")
const CROSSING_WARM := Color("#657678")
## `height` is the map's own (it finds the house); `roof` is the height measured in the 3D view where the
## map is a storey short, and `crown` the blind wall above the top windows.
const CROSSING_HOUSES := [
	{"at": Vector2(-2041.85, -938.25), "height": 24.1, "base": 7.5, "spring": 4.85,
		"stone": Color("#a8937c"), "wall": Color("#ddd2b8"), "upper": 4, "win": Vector2(1.3, 1.8)},
	{"at": Vector2(-2145.2, -887.7), "height": 20.8, "roof": 24.3, "crown": 2.2, "base": 6.65, "spring": 4.55,
		"stone": Color("#d9d1c0"), "wall": Color("#d9d1c0"), "upper": 4, "win": Vector2(1.25, 1.25)},
	{"at": Vector2(-2107.7, -811.75), "height": 30.7, "roof": 34.4, "base": 7.6, "spring": 5.65,
		"stone": Color("#7d6b58"), "wall": Color("#7d6b58"), "upper": 8, "win": Vector2(1.16, 1.72)},
]
const CROSSING_SHOPS := [
	[["KAWA", Color("#345c55"), "cup"], ["NITKA", Color("#475674"), "scissors"],
		["TARG", Color("#aa6632"), "disc"], ["BUŁKA", Color("#8d4236"), "pretzel"]],
	[["KWIATY", Color("#345e48"), "flower"], ["APTEKA", Color("#355e6d"), "cross"],
		["BUŁKA", Color("#99503a"), "pretzel"], ["TOMIK", Color("#7c3d50"), "book"],
		["BANK", Color("#454971"), "disc"]],
	[["KWIATY", Color("#497059"), "flower"], ["TOMIK", Color("#a16730"), "book"],
		["BAR", Color("#8f3e40"), "cup"]],
]


## The lookup uses the bounds centre and mapped height. Keep the original rings as replacement
## zones even where the stone facade rounds off a mapped corner.
func _find_femina_crossing() -> void:
	var outlines := {}
	for b: Dictionary in data.get("buildings", []):
		if float(b["mh"]) > 0.1:
			continue
		for i in CROSSING_HOUSES.size():
			var house: Dictionary = CROSSING_HOUSES[i]
			if not is_equal_approx(float(b["h"]), float(house.height)):
				continue
			var ring := _pts(b["p"])
			if ring.size() >= 3 and _box_of([ring]).get_center().distance_to(house.at) < 0.75:
				outlines[i] = ring
	if not outlines.is_empty():
		var zones := outlines.values()
		# The OSM fallback tests the vertex mean, which is in the court of each folded outline.
		# Mark that point as well so the old box and its collider do not fill the new recesses.
		for ring: PackedVector2Array in outlines.values():
			var centre := _centre(ring)
			if not Geometry2D.is_point_in_polygon(centre, ring):
				zones.append(_circle(centre, 0.12, 4))
		_add_site(CROSSING_KEY, zones)
		sites[-1]["quiet"] = true
		sites[-1]["crossing_houses"] = outlines


func _build_femina_crossing(site: Dictionary) -> void:
	var outlines: Dictionary = site["crossing_houses"]
	_mode = M_STONE
	for i in CROSSING_HOUSES.size():
		if outlines.has(i):
			_crossing_house(outlines[i], i)


## Fit a tangent arc to the two straight runs at the mapped southwest corner. The three chords
## are also the three window faces, so the upper glazing follows the rounded plan.
func _crossing_round_corner(ring: PackedVector2Array) -> PackedVector2Array:
	const RADIUS := 6.0
	var first := -1
	var last := -1
	for i in ring.size():
		if ring[i].distance_to(CROSSING_CORNER) < 3.5:
			if first == -1:
				first = i
			last = i
	if first <= 0 or last >= ring.size() - 1:
		return ring
	var incoming := (ring[first] - ring[first - 1]).normalized()
	var outgoing := (ring[last + 1] - ring[last]).normalized()
	var intersection: Variant = Geometry2D.line_intersects_line(ring[first], incoming, ring[last], outgoing)
	if intersection == null:
		return ring
	var turn := incoming.angle_to(outgoing)
	var tangent: Vector2 = intersection - incoming * (RADIUS * tan(absf(turn) * 0.5))
	var normal := Vector2(-incoming.y, incoming.x) * signf(turn)
	var centre := tangent + normal * RADIUS
	var result := ring.slice(0, first)
	for i in 4:
		result.append(centre - normal.rotated(turn * i / 3.0) * RADIUS)
	result.append_array(ring.slice(last + 1))
	return result


func _crossing_house(raw: PackedVector2Array, house_id: int) -> void:
	var house: Dictionary = CROSSING_HOUSES[house_id]
	var ring := kit_ccw(_simplify(raw, 0.16))
	if house_id == 0:
		ring = _crossing_round_corner(ring)
	_g = _ground_under(ring)
	_night_site = house.at
	var belt := _g + float(house.base)
	var roof := _g + float(house.get("roof", house.height))
	var wall: Color = house.wall
	_cap(ring, roof, PAL_ROOF_DARK)
	kit_ledge_ring(ring, roof - 0.47, 0.42, wall.lightened(0.17), 0.32)
	kit_ledge_ring(ring, belt - 0.18, 0.32, wall.lightened(0.12), 0.27)
	if house_id == 0:
		kit_parapet_ring(_ring_out(ring, -0.08), roof, 0.55, 0.19, wall, CROSSING_FRAME)
		_crossing_masts(roof)
	elif house_id == 1:
		kit_ledge_ring(ring, roof - 2.5, 0.3, wall.lightened(0.14), 0.2)
	elif house_id == 2:
		kit_ledge_ring(ring, belt + _crossing_pitch(house, roof - belt) * 6.0, 0.23, wall.lightened(0.18), 0.23)
	var arch_axis := 0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var span := kit_front_out(a, b, out)
		var mid := (a + b) * 0.5
		var curve := house_id == 0 and mid.distance_to(CROSSING_CORNER) < 5.0
		var at_avenue := out.dot(CROSSING_EAST) > 0.97
		var banner := house_id == 2 and at_avenue and span > 17.0
		var retail := curve or (span > 40.0 if house_id < 2 else banner or
				(span > 6.0 and out.dot(-CROSSING_SOUTH) > 0.97))
		if retail:
			var chicken := house_id == 0 and out.dot(CROSSING_SOUTH) > 0.97 and span > 40.0
			var shops := _crossing_tenants(house_id, absf(out.dot(CROSSING_EAST)) > 0.97, span)
			arch_axis += _crossing_arcade(span, belt, house_id, arch_axis, shops, curve, chicken)
		else:
			kit_wall(0.0, span, _g - 0.65, belt, house.stone, 0.0)
			_collide(PackedVector2Array([a, b]), false)
			_crossing_yard_base(span, belt)
		_crossing_upper(span, belt, roof, house_id, retail, curve, banner)


## Shop names span several arches. The tower's short step in the Solidarności wall keeps the
## bookshop's colours, while its avenue end has its own bar.
func _crossing_tenants(house_id: int, avenue: bool, span: float) -> Vector2i:
	match house_id:
		0:
			return Vector2i(2, 2) if avenue else Vector2i(0, 2)
		1:
			return Vector2i(0, 3) if avenue else Vector2i(3, 2)
		_:
			if avenue:
				return Vector2i(2, 1)
			return Vector2i(0, 2) if span > 20.0 else Vector2i(1, 1)


## GroundKit supplies the bottom of each bay. Its measured glass is 0.32 m behind its own
## face, so move that face 0.13 m back from the arch to align the upper and lower glazing.
func _crossing_arcade(span: float, belt: float, house_id: int, first_axis: int,
		tenants: Vector2i, curve: bool, chicken: bool) -> int:
	var house: Dictionary = CROSSING_HOUSES[house_id]
	var stone: Color = house.stone
	var count := maxi(1, roundi(span / (3.8 if house_id == 2 else 4.5)))
	var pitch := span / count
	var radius := minf(0.94 if house_id == 2 else 1.2, pitch * 0.36)
	var centres := _spread(0.0, span, count)
	var grades: Array[float] = []
	for u: float in centres:
		grades.append(_crossing_grade(u))
	var high: float = grades.max()
	var spring := clampf(high + 4.32, _g + float(house.spring), belt - radius - 0.77)
	var foot := minf(_g, float(grades.min())) - 0.65
	var trim := stone.lightened(0.13)
	var shop_list: Array = CROSSING_SHOPS[house_id]
	var chicken_axis := 0 if _o.distance_to(CROSSING_CORNER) < _w(span, 0.0).distance_to(CROSSING_CORNER) else count - 1
	kit_night("retail_podium", float(house.get("roof", house.height)))
	var ground := CrossingGround.on(self)
	kit_arch_wall(centres, 0.0, span, spring, belt, radius, CROSSING_REVEAL, stone, stone.darkened(0.27))
	var collider := PackedVector2Array([_w(0.0, 0.0)])
	var left := 0.0
	for i in count:
		var u: float = centres[i]
		var g := grades[i]
		var axis := first_axis + i
		var a := u - radius
		var b := u + radius
		var door := axis % 3 == 1
		var shop_position := (i + 0.5) * tenants.y / count
		var shop_index := tenants.x + floori(shop_position)
		var name_axis := floori((floorf(shop_position) + 0.5) * count / tenants.y)
		var named := not curve and i == name_axis and (house_id != 2 or span > 12.0)
		var shop: Array = shop_list[shop_index]
		var chain := chicken and i == chicken_axis
		var paint: Color = Color("#8a1a1a") if chain else shop[1]
		kit_wall(left, a, foot, spring, stone, 0.0)
		if house_id == 0:
			kit_bands(left + 0.06, a - 0.21, _g + 0.12, spring, 0.58, stone, true)
		kit_arch_jambs(u, radius, foot, spring, CROSSING_REVEAL, stone.darkened(0.23))
		kit_archivolt(u, g, spring, radius, 0.13, 0.035, trim, 4)
		var join := minf(g + 4.03, spring - 0.22)
		var awnings: Array[Dictionary] = []
		if axis % 2 == 0 and not curve:
			var pavement := g
			for x: float in [a - 0.19, u, b + 0.19]:
				pavement = maxf(pavement, maxf(_crossing_grade(x, 0.57), _crossing_grade(x, 1.37)))
			if join - pavement >= 3.58:
				awnings.append({"span": [-0.115, radius * 2.0 + 0.265], "color": paint,
						"short": join - pavement < 3.81})
		ground.kit_face(0.32 - CROSSING_REVEAL)
		# The inner jambs step in slightly so the shop joinery and door tread clear the outer stone.
		ground.kit_ground_row(a - 0.075, b + 0.075, foot, join, [g] as Array[float],
				{"kit": "mdm", "seed": 22 + axis, "stone": CROSSING_JOINERY, "plinth": trim, "awnings": awnings,
				"units": [{"at": radius + 0.075, "w": radius * 2.0 - 0.07, "k": "door" if door else "shop",
					"paint": paint.darkened(0.31), "glazed": true, "transom": true}]})
		ground.kit_face(0.0)
		kit_arch_glass(u, join, spring, radius, -CROSSING_REVEAL, CROSSING_WARM,
				pack_pane(PANE_RETAIL, 0.09, 0.59 + (axis % 3) * 0.06))
		_kquad(u - 0.04, u + 0.04, join, spring + radius * 0.90, -CROSSING_REVEAL + 0.045, CROSSING_JOINERY)
		if named or chain:
			var word: String = "SKRZYDLAK" if chain else shop[0]
			kit_letters(word, u, belt - 0.73, 0.45, Color.WHITE, M_LAMP)
			if chain or shop_index % 2 == 0:
				var blade: String = "disc" if chain else shop[2]
				ground.kit_shop_blade(u + radius + maxf(0.28, (pitch * 0.5 - radius) * 0.5),
						maxf(g, _crossing_grade(u + radius + 0.28, 1.0)) + 3.83, blade, "", paint, CROSSING_FRAME, true)
		elif house_id == 0:
			kit_panes([u], [belt - 0.75], 0.58, 0.50, PAL_GLASS_DARK)
		collider.append_array(PackedVector2Array([_w(a, 0.0), _w(a, -CROSSING_REVEAL),
				_w(b, -CROSSING_REVEAL), _w(b, 0.0)]))
		left = b
	kit_wall(left, span, foot, spring, stone, 0.0)
	if house_id == 0:
		kit_bands(left + 0.21, span - 0.06, _g + 0.12, spring, 0.58, stone, true)
	collider.append(_w(span, 0.0))
	_collide(collider, false)
	return count


func _crossing_grade(u: float, v := 0.0) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y)


func _crossing_yard_base(span: float, belt: float) -> void:
	if span < 2.2:
		return
	kit_night("flats_warm")
	var centres := _spread(0.0, span, maxi(1, roundi(span / 4.4)))
	for u: float in centres:
		kit_panes([u], [_crossing_grade(u) + 1.08, belt - 2.1], 1.05, 1.0, PAL_GLASS_DARK)


## One upper storey: the wall above the shops less the blind crown under the eaves.
func _crossing_pitch(house: Dictionary, rise: float) -> float:
	return (rise - float(house.get("crown", 0.0)) - 0.56) / int(house.upper)


func _crossing_upper(span: float, belt: float, roof: float, house_id: int,
		street: bool, curve: bool, banner: bool) -> void:
	var house: Dictionary = CROSSING_HOUSES[house_id]
	var wall: Color = house.wall
	var floors: int = house.upper
	var win: Vector2 = house.win
	var pitch := _crossing_pitch(house, roof - belt)
	kit_night("flats_warm", float(house.get("roof", house.height)))
	kit_flat(5.8, true)
	if curve:
		kit_wall(0.0, span, belt, roof, wall, 0.0)
		_crossing_curve(span, belt, roof, pitch, floors)
		return
	if span < 2.05:
		kit_wall(0.0, span, belt, roof, wall, 0.0)
		return
	var centres := _spread(0.0, span, maxi(1, roundi(span / (3.75 if street else 4.15))))
	for r in floors:
		var bottom := belt + pitch * r
		var top := roof if r == floors - 1 else bottom + pitch
		var sill := bottom + (0.91 if house_id != 1 else 1.18)
		if house_id == 2 and r == 6:
			sill += 0.46
		var left := 0.0
		for c in centres.size():
			var u: float = centres[c]
			if banner and r in [1, 2, 3, 4, 5] and absf(u - span * 0.5) < 2.2:
				continue
			if street and house_id == 0 and r in [1, 2] and c % 6 == 3:
				kit_wall(left, u - 0.95, bottom, top, wall, 0.0)
				_crossing_loggia(u, bottom, top, wall)
				left = u + 0.95
			elif street:
				var balcony := house_id == 1 and r in [0, 2] and c % 5 == 2
				var low := bottom + 0.46 if balcony else sill
				kit_casement(u, low, sill + win.y - low, win.x * 0.5, CROSSING_FRAME,
						PAL_GLASS_DARK, Bars.MULLION, not balcony)
				if balcony:
					kit_balcony_run(u - 0.92, u + 0.92, low, Rail.PICKETS, PAL_IRON, CROSSING_FRAME, 0.69)
			else:
				kit_panes([u], [sill], win.x, win.y, PAL_GLASS_DARK)
		kit_wall(left, span, bottom, top, wall, 0.0)
	if house_id == 0 and street:
		var u := 0.28 if _o.distance_to(CROSSING_CORNER) < _w(span, 0.0).distance_to(CROSSING_CORNER) else span - 0.28
		kit_pier_slots([u], belt, roof - 0.48, 0.45, 0.18, CROSSING_FRAME)
	if banner:
		_crossing_banner(span * 0.5, belt + pitch, belt + pitch * 6.0)


func _crossing_loggia(u: float, bottom: float, top: float, wall: Color) -> void:
	var floor_y := bottom + 0.38
	var head := top - 0.53
	kit_wall(u - 0.95, u + 0.95, bottom, floor_y, wall, 0.0)
	kit_wall(u - 0.95, u + 0.95, head, top, wall, 0.0)
	kit_deep_loggia(u - 0.95, u + 0.95, floor_y, head, 0.0, -0.56, wall.darkened(0.49),
			CROSSING_FRAME, PAL_GLASS_DARK, _lit_flat(u, floor_y))
	_kbox(u - 0.95, u + 0.95, -0.56, -0.032, head, head + 0.09, wall.darkened(0.32))
	_cap_piece(kit_ccw(_lpoly([[u - 0.95, -0.56], [u + 0.95, -0.56],
			[u + 0.95, 0.0], [u - 0.95, 0.0]])), floor_y, wall.darkened(0.23))
	kit_face(-0.01)
	kit_balcony_run(u - 0.95, u + 0.95, floor_y, Rail.STONE_BALUSTERS, CROSSING_FRAME, wall, 0.20)
	kit_face(0.0)


func _crossing_curve(span: float, belt: float, roof: float, pitch: float, floors: int) -> void:
	var mid := span * 0.5
	var half := span * 0.44
	kit_face(0.14)
	kit_wall(mid - half, mid + half, belt + 0.18, roof - 0.52, Color("#cfc0a7"), 0.16)
	for i in floors:
		var y := belt + pitch * i + 0.83
		kit_hooded_pane(mid, y, 2.03, half - 0.14, CROSSING_FRAME, PAL_GLASS_DARK)
		kit_ledge(mid - half, mid + half, y - 0.15, 0.13, CROSSING_FRAME, 0.14)
	kit_face(0.0)
	_kbox(0.05, span - 0.05, -0.27, -0.08, roof + 0.55, roof + 1.27, CROSSING_FRAME)


func _crossing_banner(u: float, bottom: float, top: float) -> void:
	for y: float in [bottom, top - 0.13]:
		_kbox(u - 1.31, u + 1.31, -0.04, 0.30, y, y + 0.13, CROSSING_JOINERY)
	_kbox(u - 1.50, u + 1.50, 0.30, 0.34, bottom, top, Color("#a12b36"))
	kit_face(0.34)
	var word := "RABAT"
	for i in word.length():
		kit_letters(word[i], u, lerpf(top - 2.55, bottom + 0.95, i / 4.0), 1.65, CROSSING_FRAME, M_LAMP)
	kit_face(0.0)


func _crossing_masts(roof: float) -> void:
	for p: Vector2 in [Vector2(-2056.7, -917.7), Vector2(-2060.2, -920.4)]:
		var foot := Vector3(p.x, roof, p.y)
		_beam(foot, foot + Vector3.UP * 3.3, 0.12, PAL_DARK_STEEL, false)
		for turn in 3:
			var d := Vector2.from_angle(turn * TAU / 3.0) * 0.29
			var panel := foot + Vector3(d.x, 2.02, d.y)
			_beam(foot + Vector3.UP * 2.22, panel + Vector3.UP * 0.20, 0.064, PAL_DARK_STEEL, false)
			_beam(panel, panel + Vector3.UP * 0.96, 0.15, PAL_ALUMINIUM, false)
