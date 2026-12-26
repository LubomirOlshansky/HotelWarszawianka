extends "res://scripts/landmarks/shared.gd"
## The east side of Kozia from Trębacka to Skalskiego. The mapped parcels keep
## the gaps between the houses. The street and the roofs are read from both sides.

const KP_WESSEL_GROUPS := {
	"wessel": [766, 768],
	"kp_saxe": [5420, 5421, 6868, 5430],
	"kp_heyna_row": [6869, 6870, 6866, 6871, 6865, 6867],
}
## Colours read against the aerials and the former photo fronts. Heights are metres
## above each foot. The two end edges locate a through ridge on the party walls.
## A roof break gives the fraction of the run and rise at the mansard shoulder.
const KP_WESSEL_HOUSES := {
	766: {"name": "Pałac Wesslów", "at": Vector2(-699.3, -1073.6), "eave": 14.6, "base": 4.3,
		"wall": Color("#dcdacb"), "trim": Color("#efede2"), "roof": Color("#aa5342"),
		"break": Vector2(0.24, 0.52), "ring": [0, 2, 4, 7, 8, 9, 11, 13, 14, 17, 18, 19, 20, 21, 22, 24, 27],
		"knots": [Vector3(-709.2, 4.7, -1065.1), Vector3(-696.0, 5.3, -1070.0), Vector3(-701.4, 5.2, -1083.0)],
		"spine": [0, 0, 0, 0, 1, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 0, 0]},
	768: {"at": Vector2(-702.4, -1093.5), "eave": 12.9, "base": 3.6,
		"wall": Color("#d6c8aa"), "trim": Color("#e7d9bb"), "roof": Color("#945440"),
		"knots": [Vector3(-704.5, 4.4, -1100.8), Vector3(-701.0, 4.0, -1092.8),
			Vector3(-710.9, 3.5, -1089.1), Vector3(-720.0, 2.5, -1095.8)],
		"spine": [0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 1, 0, 3, 3, 0]},
	5420: {"at": Vector2(-686.7, -1097.2), "eave": 14.7, "base": 4.15,
		"wall": Color("#e0aa62"), "trim": Color("#f6efdf"), "roof": Color("#9c5242"),
		"break": Vector2(0.21, 0.57), "gable": [5],
		"knots": [Vector3(-687.7, 4.0, -1102.3), Vector3(-685.5, 3.7, -1095.0)],
		"spine": [0, 1, 1, 1, 1, 0]},
	5421: {"at": Vector2(-689.0, -1106.2), "eave": 14.2, "base": 4.0,
		"wall": Color("#d6a866"), "trim": Color("#ebd5ad"), "roof": Color("#a95e48"),
		"ends": Vector2i(1, 3), "rise": 4.1},
	6868: {"at": Vector2(-690.7, -1112.8), "eave": 11.0, "base": 3.3,
		"wall": Color("#bab09f"), "trim": Color("#e4d8c5"), "roof": Color("#6c6260"),
		"ends": Vector2i(1, 3), "rise": 5.8},
	5430: {"name": "Hôtel de Saxe", "at": Vector2(-692.4, -1118.8), "eave": 14.6, "base": 4.1,
		"wall": Color("#ddd1c3"), "trim": Color("#f1e8db"), "roof": Color("#9a5147"),
		"ends": Vector2i(3, 1), "rise": 4.2, "break": Vector2(0.23, 0.48)},
	6869: {"name": "Kamienica Heyna", "at": Vector2(-694.1, -1125.0), "eave": 14.8, "base": 4.2,
		"wall": Color("#ddcfc4"), "trim": Color("#f1e9dc"), "roof": Color("#a65a46"),
		"ends": Vector2i(3, 1), "rise": 5.0},
	6870: {"at": Vector2(-696.4, -1134.2), "eave": 15.2, "base": 4.6,
		"wall": Color("#dcd8af"), "trim": Color("#f6f2d9"), "roof": Color("#925748"),
		"ends": Vector2i(4, 2), "rise": 4.8, "break": Vector2(0.24, 0.56)},
	6866: {"at": Vector2(-698.6, -1145.6), "eave": 15.5, "base": 4.6,
		"wall": Color("#eee0ae"), "trim": Color("#f6f0d7"), "roof": Color("#ac5941"),
		"ends": Vector2i(1, 3), "rise": 4.4},
	6871: {"at": Vector2(-700.2, -1155.4), "eave": 14.7, "base": 4.4,
		"wall": Color("#e8c888"), "trim": Color("#f2e4c0"), "roof": Color("#ac5a41"),
		"ends": Vector2i(7, 3), "rise": 3.4, "break": Vector2(0.24, 0.57)},
	6865: {"at": Vector2(-699.0, -1165.4), "eave": 15.1, "base": 4.2,
		"wall": Color("#ddd8cb"), "trim": Color("#f0ebe1"), "roof": Color("#8a8c8d"),
		"ends": Vector2i(1, 3), "rise": 4.8},
	6867: {"name": "Kamienica Skalskiego", "at": Vector2(-703.3, -1173.6), "eave": 20.5, "base": 4.55,
		"wall": Color("#e8cc92"), "trim": Color("#f5e9cb"), "roof": Color("#6a7472"),
		"break": Vector2(0.19, 0.61), "gable": [6],
		"knots": [Vector3(-702.3, 4.2, -1178.55), Vector3(-699.7, 3.6, -1169.45), Vector3(-710.5, 3.1, -1170.9)],
		"spine": [1, 1, 2, 2, 0, 0, 1]},
}

## Each row names the mapped edge, its bay widths and the features visible on it.
## An omitted edge is a party wall or a short return without its own window axis.
const KP_WESSEL_FRONTS := {
	766: [
		{"edge": 0, "bays": [1], "rear": true},
		{"edge": 4, "bays": [1, 1, 1], "rear": true},
		{"edge": 6, "bays": [1, 1], "rear": true},
		{"edge": 8, "bays": [1, 1], "palace": true},
		{"edge": 10, "bays": [1, 1.12, 1], "palace": true, "risalit": true, "lobby": true, "balcony": true},
		{"edge": 11, "bays": [1], "palace": true},
		{"edge": 13, "bays": [1], "palace": true},
		{"edge": 14, "bays": [1, 1.12, 1], "palace": true, "risalit": true, "lobby": true, "balcony": true},
		{"edge": 15, "bays": [1, 1, 1], "palace": true},
		{"edge": 16, "bays": [1, 1, 1], "rear": true},
	],
	768: [
		{"edge": 3, "bays": [1, 1], "rear": true},
		{"edge": 6, "bays": [1, 1, 1, 1], "rear": true},
		{"edge": 8, "bays": [1, 1], "rear": true},
		{"edge": 9, "bays": [1, 1, 1], "rear": true},
		{"edge": 11, "bays": [1, 1, 1, 1], "rear": true},
		{"edge": 12, "bays": [1, 1], "rear": true},
		{"edge": 13, "bays": [1, 1, 1, 1, 1], "rear": true},
		{"edge": 14, "bays": [1, 1], "rear": true},
	],
	5420: [
		{"edge": 0, "bays": [1, 1, 1], "shop": true, "display": true, "awning": PAL_ROOF_GREY},
		{"edge": 1, "bays": [1], "shop": true},
		{"edge": 2, "bays": [1, 1], "shop": true},
		{"edge": 3, "bays": [1], "rear": true},
		{"edge": 4, "bays": [1, 1, 1], "rear": true},
	],
	5421: [
		{"edge": 0, "bays": [1, 1, 1], "shop": true, "awning": PAL_DARK_STEEL},
		{"edge": 2, "bays": [1, 1, 1], "rear": true},
	],
	6868: [
		{"edge": 0, "bays": [1, 1], "shop": true},
		{"edge": 2, "bays": [1, 1], "rear": true},
	],
	5430: [
		{"edge": 2, "bays": [1, 1, 1], "shop": true, "lobby": true},
		{"edge": 0, "bays": [1, 1, 1], "rear": true},
	],
	6869: [
		{"edge": 2, "bays": [1, 1, 1], "shop": true},
		{"edge": 0, "bays": [1, 1], "rear": true},
	],
	6870: [
		{"edge": 3, "bays": [0.9, 0.9, 1.25], "shop": true, "awning": PAL_DARK_BRICK},
		{"edge": 0, "bays": [1, 1, 1], "shop": true},
	],
	6866: [
		{"edge": 0, "bays": [1, 1, 1], "shop": true, "display": true, "awning": PAL_OAK},
		{"edge": 2, "bays": [1, 1, 1], "balcony": true},
	],
	6871: [
		{"edge": 4, "bays": [1], "ornate": true, "shop": true},
		{"edge": 5, "bays": [1], "ornate": true, "shop": true, "awning": PAL_IRON},
		{"edge": 6, "bays": [1], "ornate": true, "shop": true},
		{"edge": 0, "bays": [1, 1, 1], "shop": true, "awning": PAL_DARK_BRICK},
		{"edge": 1, "bays": [1], "rear": true},
	],
	6865: [
		{"edge": 0, "bays": [1, 1, 1], "shop": true, "arch": true, "three": true},
		{"edge": 2, "bays": [1, 1, 1], "rear": true, "three": true},
	],
	6867: [
		{"edge": 5, "bays": [1, 1, 1], "shop": true, "balcony": true, "four": true,
			"display": true, "awning": PAL_CREAM_STONE},
		{"edge": 2, "bays": [1, 1, 1], "shop": true, "balcony": true, "four": true},
		{"edge": 1, "bays": [1, 1], "rear": true, "four": true},
	],
}

const KP_WESSEL_AMBER := Color("#e5b783")

## Distances along the observed roof edges, as a fraction of their lengths.
## The attic fronts at no. 41 and Hôtel de Saxe have the pale triangular caps.
const KP_WESSEL_DORMERS := {
	5420: [[0, [0.19, 0.51, 0.82], Dormer.HIP], [2, [0.47], Dormer.HIP]],
	5421: [[0, [0.28, 0.72], Dormer.HIP]],
	6868: [[0, [0.52], Dormer.HIP]],
	5430: [[2, [0.18, 0.50, 0.82], Dormer.GABLE]],
	6869: [[2, [0.48], Dormer.GABLE]],
	6870: [[3, [0.24, 0.74], Dormer.HIP], [0, [0.27, 0.73], Dormer.HIP]],
	6866: [[0, [0.25, 0.75], Dormer.HIP], [2, [0.27, 0.74], Dormer.HIP]],
	6871: [[4, [0.49], Dormer.GABLE], [5, [0.48], Dormer.GABLE], [6, [0.49], Dormer.GABLE]],
	6865: [[0, [0.56], Dormer.HIP]],
	6867: [[5, [0.25, 0.72], Dormer.GABLE], [2, [0.26, 0.74], Dormer.GABLE]],
}
const KP_WESSEL_STACKS := {
	766: [[4, 0.62, 0.89, 1.10], [15, 0.18, 0.64, 0.83], [16, 0.75, 0.66, 0.76]],
	768: [[13, 0.26, 0.77, 0.95], [6, 0.74, 0.67, 0.76]],
	5420: [[4, 0.63, 0.73, 0.96]],
	5421: [[2, 0.36, 0.85, 1.15]],
	6868: [[2, 0.76, 0.88, 1.12]],
	5430: [[0, 0.29, 0.79, 1.35], [0, 0.79, 0.70, 0.90]],
	6869: [[0, 0.74, 0.85, 1.12]],
	6870: [[3, 0.58, 0.81, 1.27], [0, 0.82, 0.81, 1.03]],
	6866: [[0, 0.68, 0.88, 1.32], [2, 0.24, 0.83, 0.93]],
	6871: [[5, 0.67, 0.81, 1.22]],
	6865: [[2, 0.68, 0.71, 1.24]],
	6867: [[5, 0.30, 0.83, 0.96], [2, 0.75, 0.69, 1.25]],
}

## Resolve the parcels in both centrum.json and the prebuilt index. Array positions
## in the full map identify the source in the specs and never identify a runtime part.
func _find_kp_wessel() -> void:
	for key: String in KP_WESSEL_GROUPS:
		var zones: Array[PackedVector2Array] = []
		var ids: Array[int] = []
		for id: int in KP_WESSEL_GROUPS[key]:
			var house: Dictionary = KP_WESSEL_HOUSES[id]
			var raw := _landmark(house["name"]) if house.has("name") else _outline_at(house["at"])
			if raw.size() < 3:
				continue
			zones.append(raw)
			ids.append(id)
		if 768 in ids:
			# The Kozia wing's LoD2 bounds centre is in the cut-in, outside its ring.
			# Claim just that centre for the old roof run. The notch stays open.
			zones.append(PackedVector2Array([
				Vector2(-709.0, -1095.1), Vector2(-708.2, -1095.1),
				Vector2(-708.2, -1094.1), Vector2(-709.0, -1094.1)]))
		_add_site(key, zones)
		if not zones.is_empty():
			sites[-1]["kp_ids"] = ids
			sites[-1]["quiet"] = true


func _build_kp_wessel(site: Dictionary) -> void:
	var zones: Array[PackedVector2Array] = site["zone"]
	var ids: Array[int] = site["kp_ids"]
	for index in ids.size():
		var id := ids[index]
		var house: Dictionary = KP_WESSEL_HOUSES[id]
		var raw := zones[index]
		var ring := PackedVector2Array()
		for vertex: int in house.get("ring", []):
			if vertex < raw.size():
				ring.append(raw[vertex])
		if ring.is_empty():
			ring = raw
		if house.has("spine") and ring.size() != (house["spine"] as Array).size():
			push_error("Krakowskie Przedmieście: the mapped outline changed for building %d." % id)
			continue
		_g = _ground_under(raw)
		_kp_wessel_mass(ring, house, id)
		for face: Dictionary in KP_WESSEL_FRONTS[id]:
			_kp_wessel_front(ring, house, face)
		_kp_wessel_roof_details(ring, house, id)
		_collide(ring)


## Build the wall rings and close the slopes over them. The dark slot between the
## palace and the street row is left open, as are the notches on Kozia.
func _kp_wessel_mass(ring: PackedVector2Array, house: Dictionary, id: int) -> void:
	var wall: Color = house["wall"]
	var roof: Color = house["roof"]
	var eave := _g + float(house["eave"])
	var belt := _g + float(house["base"])
	var targets := _kp_wessel_ridge(ring, house, eave)
	var shoulder: Vector2 = house.get("break", Vector2.ZERO)
	var ends: Vector2i = house.get("ends", Vector2i(-1, -1))
	var gables: Array = house.get("gable", [])
	_flood = false
	_mode = M_STONE
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var out := _out(ring, a, b)
		if id == 766 and (out.x > 0.45 or out.y > 0.55):
			kit_flood(FLOOD_CREAM)
			kit_flood_wall(eave - _g)
		_wall(a, b, _g - 0.75, belt, out, wall.darkened(0.14))
		_wall(a, b, belt, eave, out, wall)
		_flood = false
		var edge_a := Vector3(a.x, eave, a.y)
		var edge_b := Vector3(b.x, eave, b.y)
		var cap_a := targets[i]
		var cap_b := targets[j]
		var gable := i == ends.x or i == ends.y or i in gables
		var colour := wall.darkened(0.07) if gable else roof
		var normal := out if gable else Vector2.ZERO
		if shoulder != Vector2.ZERO:
			var fold_a := edge_a.lerp(cap_a, shoulder.x)
			var fold_b := edge_b.lerp(cap_b, shoulder.x)
			fold_a.y = lerpf(edge_a.y, cap_a.y, shoulder.y)
			fold_b.y = lerpf(edge_b.y, cap_b.y, shoulder.y)
			_kp_wessel_plane(edge_a, edge_b, fold_b, fold_a, colour.darkened(0.16), normal)
			edge_a = fold_a
			edge_b = fold_b
		_kp_wessel_plane(edge_a, edge_b, cap_b, cap_a, colour, normal)
	if id == 6867:
		# The three ridges enclose a shallow plane at their junction.
		_kp_wessel_triangle(targets[0], targets[2], targets[4], roof.lightened(0.08), Vector2.ZERO)
	kit_flood_wall(0.0)


## The hero fronts use coloured stone surrounds and distinct ground openings.
## On the passages the visible upper grids are lean enough to stay in shadow.
func _kp_wessel_front(ring: PackedVector2Array, house: Dictionary, face: Dictionary) -> void:
	var edge: int = face["edge"]
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var length := kit_front_out(a, b, _out(ring, a, b))
	var wall: Color = house["wall"]
	var trim: Color = house["trim"]
	var roof: Color = house["roof"]
	var eave := _g + float(house["eave"])
	var belt := _g + float(house["base"])
	var for_palace: bool = face.get("palace", false)
	var rear: bool = face.get("rear", false)
	var ornate: bool = face.get("ornate", false)
	var widths: Array = face["bays"]
	var cols := kit_rhythm(0.0, length, widths)
	var span := length / float(cols.size())
	var hw := minf(0.66, span * 0.24)
	var floor_count := 4 if face.get("four", false) else (3 if face.get("three", false) else 2)
	var rise := (eave - belt - 0.5) / float(floor_count)
	var floor_y := belt + 0.71
	var frame := PAL_CREAM_STONE if for_palace else PAL_WHITE_STONE
	var glass := PAL_GLASS_DARK
	var rows: Array = []
	for storey in floor_count:
		rows.append(floor_y + rise * storey)
	kit_flat(0.0 if for_palace else 6.0, true)  # Profile: public_dark on the palace, flats_warm on the houses.
	if for_palace:
		kit_night("public_dark")
	else:
		kit_use(Use.FLAT)
	if rear:
		kit_panes(cols, rows, minf(1.10, 2.0 * hw), minf(1.68, rise * 0.53), glass)
		kit_panes(cols, [_g + 0.97], minf(0.93, 1.6 * hw), 1.38, glass, 0.056, false)
		kit_ledge(0.1, length - 0.1, eave - 0.20, 0.20, wall.lightened(0.08), 0.13)
		return
	_mode = M_STONE
	if for_palace:
		kit_flood(FLOOD_CREAM)
		kit_flood_wall(eave - _g)
	kit_ledge(0.07, length - 0.07, belt - 0.14, 0.19, trim, 0.18)
	kit_ledge(0.06, length - 0.06, eave - 0.30, 0.30, trim, 0.24 if for_palace or ornate else 0.18)
	kit_shade(0.08, length - 0.08, eave - 0.30, 0.16, wall, 0.047)
	kit_ledge(0.08, length - 0.08, _g - 0.04, 0.48, wall.darkened(0.28), 0.09)
	if ornate:
		kit_bands(0.08, length - 0.08, belt + 0.20, floor_y - 0.24, 0.23, wall)
		kit_bands(0.08, length - 0.08, eave - 1.02, eave - 0.48, 0.24, wall)
	for u: float in cols:
		var head := Head.GABLE if ornate else (Head.ARCH_HOOD if for_palace else Head.LINTEL)
		var window_h := minf(2.42, rise * 0.62)
		kit_tenement_window(u, floor_y, window_h, hw, frame, trim, head, glass)
		for storey in range(1, floor_count):
			var sill: float = rows[storey]
			kit_casement(u, sill, minf(1.58 if for_palace else 1.89, rise * 0.53), hw * 0.94,
					frame, glass, Bars.CROSS, true, trim)
	var middle: float = cols[cols.size() / 2]
	if face.get("balcony", false):
		kit_balcony_run(middle - span * 0.36, middle + span * 0.36, floor_y - 0.08,
				Rail.STONE_BALUSTERS if for_palace else Rail.IRON, trim if for_palace else PAL_IRON, trim, 0.7)
	if face.get("risalit", false):
		for fraction: float in [0.085, 0.36, 0.64, 0.915]:
			kit_pilaster(length * fraction, belt + 0.19, eave - 0.36, trim, minf(0.36, length * 0.026), 0.21)
		kit_pediment(length * 0.5, length * 0.46, eave, 1.95, trim, roof, 0.28, wall, 0.16)
		# The side slopes of the pediment meet the tiles a few metres behind its face.
		var left := _w(length * 0.04, 0.0)
		var right := _w(length * 0.96, 0.0)
		var peak := _w(length * 0.5, 0.0)
		var heel := _w(length * 0.5, -3.4)
		var crown := Vector3(peak.x, eave + 1.95, peak.y)
		var tie := Vector3(heel.x, eave + 2.27, heel.y)
		_flood = false
		_kp_wessel_triangle(Vector3(left.x, eave, left.y), crown, tie, roof, Vector2.ZERO)
		_kp_wessel_triangle(Vector3(right.x, eave, right.y), crown, tie, roof, Vector2.ZERO)
	if for_palace:
		kit_ledge(0.08, length - 0.08, floor_y + rise - 0.38, 0.20, trim, 0.14)
		for u: float in cols:
			# The low mezzanine lights over the arched windows of the main floor.
			kit_casement(u, floor_y + rise * 0.745, 0.66, hw * 0.8, frame, glass, Bars.CROSS, true, trim, false)
			if face.get("lobby", false) and u == middle:
				kit_door(u, _g + 0.24, 3.25, hw * 1.28, trim, PAL_DARK_DOOR, true)
				kit_use(Use.LOBBY)
				kit_face(0.11)
				kit_lobby(u - hw * 0.76, u + hw * 0.76, 2.57, KP_WESSEL_AMBER)
				kit_face(0.0)
			else:
				kit_casement(u, _g + 1.04, 1.42, hw * 0.89, frame, glass, Bars.GRID, true, trim, false)
	elif face.get("shop", false):
		kit_use(Use.RETAIL)
		var awning: Color = face.get("awning", Color.TRANSPARENT)
		for u: float in cols:
			var shop_hw := minf(span * 0.38, 1.32)
			var top := minf(belt - 0.85, _g + 3.2)
			if face.get("lobby", false) and u == middle:
				kit_gateway(u, _g + 0.16, top - _g + 0.19, shop_hw - 0.35, trim)
				kit_use(Use.LOBBY)
				kit_face(0.05)
				kit_lobby(u - shop_hw * 0.55, u + shop_hw * 0.55, top - _g - 0.47, KP_WESSEL_AMBER)
				kit_face(0.0)
				kit_use(Use.RETAIL)
			elif face.get("arch", false) and u == middle:
				kit_door(u, _g + 0.18, top - _g + 0.1, shop_hw * 0.66, trim, PAL_OAK, true)
			elif face.get("display", false) and u == middle:
				kit_display_window(u, _g + 0.16, top, shop_hw, PAL_OAK, glass, true)
			else:
				kit_shopfront(u, _g + 0.16, top, shop_hw, PAL_OAK, glass, wall.darkened(0.26), awning)
	else:
		kit_panes(cols, [_g + 0.95], minf(1.20, hw * 1.8), 1.55, glass, 0.05, false)
	_flood = false
	kit_flood_wall(0.0)


## Seat each roof fitting on its own sloping face. No fitting straddles a parcel
## line. The pale strip on the palace's long west slope is visible from both orbits.
func _kp_wessel_roof_details(ring: PackedVector2Array, house: Dictionary, id: int) -> void:
	var eave := _g + float(house["eave"])
	var ridge := _kp_wessel_ridge(ring, house, eave)
	var shoulder: Vector2 = house.get("break", Vector2.ZERO)
	var roof: Color = house["roof"]
	var trim: Color = house["trim"]
	_mode = M_STONE
	kit_use(Use.FLAT)
	for run: Array in KP_WESSEL_DORMERS.get(id, []):
		var edge: int = run[0]
		var out := _out(ring, ring[edge], ring[(edge + 1) % ring.size()])
		var style: int = run[2]
		var body := trim.darkened(0.07) if style == Dormer.GABLE else roof.darkened(0.24)
		for u: float in run[1]:
			var p := _kp_wessel_roof_point(ring, ridge, eave, shoulder, edge, Vector2(u, 0.145))
			kit_dormer(Vector2(p.x, p.z), out, p.y - 0.06, body, trim,
					PAL_GLASS_DARK, style, roof.darkened(0.16))
	for stack: Array in KP_WESSEL_STACKS[id]:
		var edge: int = stack[0]
		var p := _kp_wessel_roof_point(ring, ridge, eave, shoulder, edge, Vector2(stack[1], stack[2]))
		var ground := Vector2(p.x, p.z)
		var along := (ring[(edge + 1) % ring.size()] - ring[edge]).normalized()
		kit_front(ground, ground + along)
		kit_chimney(0.0, 0.0, p.y - 0.40, 1.8, trim.darkened(0.17), stack[3], PAL_ROOF_DARK)
	if id == 766:
		var strip := PackedVector3Array()
		for uv: Vector2 in [Vector2(0.10, 0.36), Vector2(0.90, 0.36), Vector2(0.10, 0.69), Vector2(0.90, 0.69)]:
			strip.append(_kp_wessel_roof_point(ring, ridge, eave, shoulder, 4, uv))
		kit_front(Vector2.ZERO, Vector2.RIGHT)
		var lift := Vector3.UP * 0.44
		kit_seamed_pitch(strip[0] + lift, strip[1] + lift, strip[2] + lift, strip[3] + lift,
				PAL_ROOF_PALE, NO_SEAMS)
		var out := _out(ring, ring[4], ring[5])
		for pair: Vector2i in [Vector2i(0, 1), Vector2i(1, 3), Vector2i(3, 2), Vector2i(2, 0)]:
			var p := strip[pair.x]
			var q := strip[pair.y]
			var along := Vector2(q.x - p.x, q.z - p.z).normalized()
			var normal := Vector2(along.y, -along.x)
			_kp_wessel_plane(p, q, q + lift, p + lift, PAL_CREAM_STONE, normal)
		var a := Vector2(strip[0].x, strip[0].z)
		var b := Vector2(strip[1].x, strip[1].z)
		var width := kit_front_out(a, b, out)
		for u: float in kit_rhythm(0.15, width - 0.15, [1, 1, 1, 1, 1, 1, 1]):
			var at := _w(u, 0.0)
			var y := lerpf(strip[0].y, strip[1].y, (at - a).dot(b - a) / a.distance_squared_to(b))
			kit_panes([u], [y + 0.08], 0.72, 0.24, PAL_GLASS_STEEL, 0.04, false)


## Use the same two triangles as the drawn pitch to find the height of a fitting.
func _kp_wessel_roof_point(ring: PackedVector2Array, ridge: PackedVector3Array, eave: float,
		shoulder: Vector2, i: int, uv: Vector2) -> Vector3:
	var j := (i + 1) % ring.size()
	var a := Vector3(ring[i].x, eave, ring[i].y)
	var b := Vector3(ring[j].x, eave, ring[j].y)
	var c := ridge[j]
	var d := ridge[i]
	var v := uv.y
	if shoulder != Vector2.ZERO:
		var fold_a := a.lerp(d, shoulder.x)
		var fold_b := b.lerp(c, shoulder.x)
		fold_a.y = lerpf(a.y, d.y, shoulder.y)
		fold_b.y = lerpf(b.y, c.y, shoulder.y)
		if v < shoulder.x:
			c = fold_b
			d = fold_a
			v /= shoulder.x
		else:
			a = fold_a
			b = fold_b
			v = (v - shoulder.x) / (1.0 - shoulder.x)
	if uv.x >= v:
		return a + (b - a) * (uv.x - v) + (c - a) * v
	return a + (c - a) * uv.x + (d - a) * (v - uv.x)


## The bent roofs have a branched spine. The simpler through roofs meet their end
## walls halfway across. Follow each eave's length to align the rise on bent parcels.
func _kp_wessel_ridge(ring: PackedVector2Array, house: Dictionary, eave: float) -> PackedVector3Array:
	var targets := PackedVector3Array()
	if house.has("knots"):
		var knots: Array = house["knots"]
		for k: int in house["spine"]:
			targets.append((knots[k] as Vector3) + Vector3.UP * eave)
		return targets
	var ends: Vector2i = house["ends"]
	var count := ring.size()
	targets.resize(count)
	var rise := eave + float(house["rise"])
	for side in 2:
		var first := ends[side]
		var last := ends[1 - side]
		var start := ring[first].lerp(ring[(first + 1) % count], 0.5)
		var finish := ring[last].lerp(ring[(last + 1) % count], 0.5)
		var i := (first + 1) % count
		var length := 0.0
		while i != last:
			length += ring[i].distance_to(ring[(i + 1) % count])
			i = (i + 1) % count
		i = (first + 1) % count
		var run := 0.0
		while true:
			var p := start.lerp(finish, run / length)
			targets[i] = Vector3(p.x, rise, p.y)
			if i == last:
				break
			run += ring[i].distance_to(ring[(i + 1) % count])
			i = (i + 1) % count
	return targets


## A sloped face uses the actual pitch's normal. When two corners meet at the
## ridge, the second triangle collapses, so a hip takes only one triangle.
func _kp_wessel_plane(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector2) -> void:
	_kp_wessel_triangle(a, b, c, col, out)
	_kp_wessel_triangle(a, c, d, col, out)


func _kp_wessel_triangle(a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector2) -> void:
	var cross := (b - a).cross(c - a)
	if cross.length_squared() < 0.000001:
		return
	var normal := cross.normalized()
	if out != Vector2.ZERO:
		normal = Vector3(out.x, 0.0, out.y)
	elif normal.y < 0.0:
		normal = -normal
	var uv := Vector2(-1.0, -1.0)
	_tri(a, b, c, normal, col, uv, uv, uv, -1.0)
