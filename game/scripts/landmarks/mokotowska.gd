extends "res://scripts/landmarks/shared.gd"
## Mokotowska between the seminary garden and Plac Zbawiciela, both sides: 23, 21 and 19 on the west,
## 14 and 12 on the east (the night reel's street, 2026-12-23). One site per address; heights from the
## LoD2 roofs, fronts from Street View and Mapillary (docs/landmarks/specs/mokotowska_<number>.md).
## Heights are metres over the pavement in front of the house.
const MOK_CLEAR := Color(0, 0, 0, 0)
const MOK_GLASS := Color("#4a565f")
const MOK_WHITE := Color("#eceae4")
const MOK_IRON := Color("#24262a")
const MOK_FELT := Color("#5f6266")

const M23: PackedVector2Array = [Vector2(-381.9, 1463.9), Vector2(-373.6, 1444.5), Vector2(-383.8, 1439.8),
		Vector2(-385.4, 1439.1), Vector2(-387.5, 1444.0), Vector2(-388.0, 1443.9), Vector2(-394.4, 1458.7)]
const M23_ATTIC: PackedVector2Array = [Vector2(-382.9, 1461.9), Vector2(-375.9, 1445.8), Vector2(-384.6, 1441.8),
		Vector2(-393.2, 1457.7)]
const M23_WALL := Color("#d9d9d5")
const M23_BASE := Color("#a99c97")
const M23_PLINTH := Color("#5d6065")
const M23_EAVE := 18.7

const M21: PackedVector2Array = [Vector2(-391.3, 1485.0), Vector2(-381.9, 1463.9), Vector2(-394.4, 1458.7), Vector2(-403.6, 1479.3)]
const M21_BRICK := Color("#cf9d58")
const M21_BAND := Color("#ab6238")
const M21_PLASTER := Color("#938a7e")
const M21_RUST := Color("#96785f")
const M21_STONE := Color("#d5ccb9")
const M21_PINK := Color("#b98a7c")
const M21_EAVE := 18.9

const M19: PackedVector2Array = [Vector2(-404.3, 1516.6), Vector2(-391.3, 1485.0), Vector2(-403.6, 1479.3), Vector2(-404.1, 1480.3),
		Vector2(-412.0, 1477.0), Vector2(-418.6, 1476.6), Vector2(-431.1, 1481.1), Vector2(-418.6, 1516.0)]
const M19_ATTIC: PackedVector2Array = [Vector2(-404.5, 1516.3), Vector2(-392.1, 1486.1), Vector2(-403.4, 1481.0),
		Vector2(-412.2, 1478.4), Vector2(-418.2, 1478.1), Vector2(-430.5, 1481.8), Vector2(-418.4, 1515.7)]
const M19_WALL := Color("#e2dac9")
const M19_TRIM := Color("#efe8d9")
const M19_BASE := Color("#a39784")
const M19_FRAME := Color("#26352f")
const M19_CORNICE := 19.4
const M19_ATTIC_TOP := 23.2
const M19_SHOP := Color("#8a7f6c")
const M19_SHEET := Color("#a5b1ba")  ## the seamed sheet round the roof deck (3D view, 2026-12-24)

const M14_WALL := Color("#a18a5e")
const M14_STONE := Color("#a19e97")
const M14_FIRE := Color("#b5a27c")
const M14_FELT := Color("#66646a")
const M14_TOP := 33.4
const M14_IVY: Array[Color] = [Color("#2f4a24"), Color("#3b5a2b"), Color("#48682f"), Color("#59602c"), Color("#354f28"), Color("#3f5c30"), Color("#6b4f2c")]

const M12_WALL := Color("#e9e5dc")  ## repainted: near-white (Street View 2026-08)
const M12_STONE := Color("#cbc5b9")
const M12_EAVE := 34.4
const M12_ROOF := Color("#b4b8b8")  ## pale sheet over the attic
const M12_GREEN := Color("#4f8464")  ## the mansard band, the winter garden's roof
## The street line of number 12 from its party wall round the corner to the square.
const M12_LINE: PackedVector2Array = [Vector2(-377.9, 1501.2), Vector2(-385.6, 1519.1), Vector2(-386.1, 1521.2), Vector2(-385.2, 1524.3),
		Vector2(-382.8, 1526.0), Vector2(-373.1, 1536.0)]
const M12_ROOF_RING: PackedVector2Array = [Vector2(-377.9, 1501.2), Vector2(-385.6, 1519.1), Vector2(-386.1, 1521.2),
		Vector2(-385.2, 1524.3), Vector2(-382.8, 1526.0), Vector2(-373.1, 1536.0), Vector2(-369.7, 1534.2), Vector2(-368.4, 1515.4),
		Vector2(-364.0, 1507.5)]


func _find_mokotowska() -> void:
	_find_mok("mokotowska_23", Vector2(-383.0, 1452.0), [M23])
	_find_mok("mokotowska_21", Vector2(-392.5, 1472.0), [M21])
	_find_mok("mokotowska_19", Vector2(-411.0, 1497.0), [M19])
	_find_mok("mokotowska_14", Vector2(-369.0, 1494.0), [])
	_find_mok("mokotowska_12", Vector2(-376.0, 1515.0), [])


## Finds one house by a point inside it. `rings` are the outlines its model stands on; none = the
## mapped outline itself.
func _find_mok(key: String, at: Vector2, rings: Array) -> void:
	var ring := _tallest_at(at)
	if ring.size() < 3:
		return
	var zones: Array = [ring]
	# The map's own house is dropped by its vertex mean, which can fall outside a bent outline.
	var centre := _centre(ring)
	if not Geometry2D.is_point_in_polygon(centre, ring):
		zones.append(_square(centre, 0.35))
	_add_site(key, zones)
	sites[-1]["box"] = sites[-1]["box"].grow(1.6)
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings if not rings.is_empty() else [ring])
	sites[-1]["pick_rings"] = picks


# --- shared by these houses only ---

## Starts a street front from `a` to `b` with the homes' night lights. Returns its width.
func _mok_front(a: Vector2, b: Vector2) -> float:
	var width := kit_front(a, b)
	kit_night("flats_warm")
	return width


## The old street's lamps wash its walls from below (night photo 2019-12-14): the low wash, over a wall `top` high.
func _mok_wash(top: float) -> void:
	kit_flood(FLOOD_SOFT)
	kit_flood_wall(top)


## A home window in a stone surround (`kit_proud_window`) with this street's glass and joinery.
## Somewhat more lamps than the city's flats: the street is lived in, and the camera drives along it late.
func _mok_home(u: float, y: float, h: float, hw: float, trim: Color, proud := 0.09, sashes: Array = [1, 1],
		frame := MOK_WHITE, hood := 0.0) -> void:
	kit_proud_window(u, y, h, hw, sashes, frame, MOK_GLASS, trim, proud, hood,
			pow(_hash01(y * 1.3 + 5.9, u * 0.43 + 2.3), 1.5))


## The rough stone of a rusticated base: courses `step` high, every other one a little prouder, split
## into blocks by upright joints that shift from course to course. `gaps` are [u0, u1, top] openings.
func _mok_rustic(u0: float, u1: float, y0: float, y1: float, step: float, block: float, col: Color, gaps: Array) -> void:
	var row := 0
	var y := y0
	while y + step * 0.6 < y1:
		var top := minf(y + step - 0.06, y1)
		var from := u0 - (block * 0.5 if row % 2 == 1 else 0.0)
		while from < u1:
			var a := maxf(from, u0)
			var b := minf(from + block - 0.06, u1)
			from += block
			for gap: Array in gaps:
				if y < float(gap[2]) and b > float(gap[0]) and a < float(gap[1]):
					if a < float(gap[0]) - 0.12:
						b = float(gap[0])
					elif b > float(gap[1]) + 0.12:
						a = float(gap[1])
					else:
						b = a
			if b - a < 0.12:
				continue
			var tone := _hash01(a * 3.1 + row, y * 1.7)
			# One face a stone: a box each took more triangles than the rest of the house.
			_kquad(a, b, y, top, _face + 0.055 + 0.05 * tone, col.lightened(0.10 * tone).darkened(0.05))
		y += step
		row += 1


## Rows of brackets under an eave or a cornice: a box every `step` metres.
func _mok_brackets(u0: float, u1: float, y: float, h: float, step: float, proud: float, col: Color) -> void:
	var count := maxi(2, roundi((u1 - u0) / step))
	for k in count:
		var u := lerpf(u0, u1, (float(k) + 0.5) / count)
		kit_proud_block(u - 0.09, u + 0.09, proud, y, y + h, col, -1)


## Creeper on the wall between u0 and u1 from y0 up to a ragged top `y1` at the left and `y2` at the
## right: small overlapping leaf shingles, each with its own tilt and green. `keep` are [u0, u1, y0, y1]
## openings it grows round.
func _mok_creeper(u0: float, u1: float, y0: float, y1: float, y2: float, keep: Array, step := 0.58) -> void:
	var mode := _mode
	_mode = M_STONE
	var out := Vector3(_b.x, 0.0, _b.y)
	var columns := ceili((u1 - u0) / step)
	for i in columns:
		var share := (float(i) + 0.5) / columns
		var top := lerpf(y1, y2, share) + (_hash01(i * 2.7 + u0, 4.1) - 0.5) * 1.5
		var rows := ceili((top - y0) / step)
		for j in rows:
			var deal := _hash01(i * 1.37 + u0 * 0.31, j * 2.11 + y0)
			var other := _hash01(j * 3.3 + 1.7, i * 0.77 + u1)
			var u := u0 + (float(i) + 0.5 + (other - 0.5) * 0.5) * step
			var y := y0 + (float(j) + 0.5 + (deal - 0.5) * 0.5) * step
			var covered := false
			for hole: Array in keep:
				if u > float(hole[0]) and u < float(hole[1]) and y > float(hole[2]) and y < float(hole[3]):
					covered = true
			if covered:
				continue
			if j < rows - 1:
				# The shade between the leaves, so no wall shows through a thick growth.
				_kquad(u0 + i * step, minf(u0 + (i + 1) * step, u1), y0 + j * step, y0 + (j + 1) * step, _face + 0.03, M14_IVY[0].darkened(0.45))
			var r := step * (0.62 + 0.3 * deal)
			var lean := (other - 0.5) * 0.7
			var v := _face + 0.08 + 0.041 * float((2 * i + 3 * j) % 5)
			var turn := 0.09 * float((i + j) % 2)  # neighbours turn opposite ways: never in one plane
			var points: Array[Vector3] = []
			# A four-cornered leaf cluster: tip down and out, shoulders wide, tucked in at the top.
			for corner: Vector3 in [Vector3(lean * r, -r, 0.16 + 0.12 * other), Vector3(r * 0.85, 0.12 * r, 0.05 + 0.1 * deal + turn),
					Vector3(-lean * r, r, 0.0), Vector3(-r * 0.85, -0.05 * r, 0.13 + 0.08 * other - turn)]:
				var p := _w(u + corner.x, v + corner.z)
				points.append(Vector3(p.x, y + corner.y, p.y))
			var tint: Color = M14_IVY[int(deal * 97.0) % M14_IVY.size()].darkened(0.18 * other)
			var normal := (points[1] - points[0]).cross(points[2] - points[0]).normalized()
			if normal.dot(out) < 0.0:
				normal = -normal
			# Two leaves of it, not one square: they part a little at the rib, and one hangs lower.
			# The wall's own coordinates: the wash lights the leaf as it lights the wall behind it.
			var flat := Vector2(u, y - _g)
			var slip := Vector3(0.0, -0.22 * r * (0.4 + deal), 0.0)
			_tri(points[0] + slip, points[1] + slip * 0.6, points[2].lerp(points[1], 0.3), normal, tint, flat, flat, flat, maxf(0.1, y - _g), false)
			_tri(points[0].lerp(points[3], 0.3), points[2], points[3], normal, tint.lightened(0.07 * other), flat, flat, flat, maxf(0.1, y - _g), false)
	_mode = mode


## Plain window rows on every yard side of `ring`: the edges that lie on none of the `closed` lines
## (street fronts and party walls) and are wide enough.
func _mok_yard(ring: PackedVector2Array, closed: Array, sills: Array, h: float, frame: Color) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 3.4:
			continue
		var middle := a.lerp(b, 0.5)
		var skip := false
		for line: Array in closed:
			if middle.distance_to(Geometry2D.get_closest_point_to_segment(middle, line[0], line[1])) < 1.2:
				skip = true
		if skip:
			continue
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm")
		kit_casements(_spread(0.4, width - 0.4, maxi(1, floori(width / 3.1))), sills, h, 0.58, frame, MOK_GLASS, Bars.MULLION, true)


func _mok_ground(a: Vector2, b: Vector2) -> float:
	var middle := a.lerp(b, 0.5)
	return map.terrain_height(middle.x, middle.y)


# --- Mokotowska 23: smooth pale plaster over a grooved ground floor, small iron balconies ---

func _build_mokotowska_23(_site: Dictionary) -> void:
	_g = _mok_ground(M23[0], M23[1])
	var g := _g
	_mok_wash(M23_EAVE)
	_prism(M23, g - 1.2, g + M23_EAVE, M23_WALL, MOK_FELT, M_STONE, M_STONE)
	_collide(M23)
	_prism(M23_ATTIC, g + M23_EAVE - 0.1, g + 21.2, M23_WALL.darkened(0.04), MOK_FELT.darkened(0.1), M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(M23_ATTIC), g + 21.1, 0.16, MOK_IRON.lightened(0.15), 0.35)
	kit_cornice_ring(kit_ccw(M23), g + M23_EAVE - 0.22, M23_WALL.lightened(0.05), 0.2, 0.75)
	kit_ledge_ring(kit_ccw(M23), g + M23_EAVE - 0.02, 0.1, MOK_IRON.lightened(0.2), 0.8)
	var width := _mok_front(M23[0], M23[1])
	_m23_base(width, 3)
	var bays := _spread(0.35, width - 0.35, 7)
	for bay in 7:
		var u: float = bays[bay]
		if bay != 3:
			kit_face(0.085)
			_mok_home(u, g + 2.05, 2.25, 0.68, M23_BASE.lightened(0.14), 0.06)
			kit_face(0.09)
			kit_home_window(u, g + 0.42, 0.5, 0.42, [1], MOK_IRON, MOK_GLASS, 1.0)
			kit_face(0.0)
		for storey in 3:
			var sill := g + 6.15 + storey * 4.15
			if bay in [2, 4]:
				# A glazed door on a small iron balcony.
				_mok_home(u, sill - 0.55, 2.85, 0.68, M23_WALL.lightened(0.08), 0.06)
				kit_balcony_run(u - 1.05, u + 1.05, sill - 0.72, Rail.PICKET, MOK_IRON, M23_WALL.darkened(0.12), 0.85)
			else:
				_mok_home(u, sill, 2.3, 0.68, M23_WALL.lightened(0.08), 0.06)
	# The arched gate with its dark wooden doors and a fanlight.
	var mid: float = bays[3]
	kit_face(0.05)
	kit_gateway(mid, g + 0.05, 2.95, 1.25, M23_BASE.lightened(0.18), true, 9)
	_kquad(mid - 1.14, mid + 1.14, g + 0.08, g + 2.95, 0.135, Color("#4a2b20"))
	for side: float in [-1.0, 1.0]:
		_kquad(mid + side * 0.58 - 0.42, mid + side * 0.58 + 0.42, g + 1.35, g + 2.7, 0.165, MOK_GLASS, pack_pane(0, 0.0, HOME_AMBER))
		_kquad(mid + side * 0.58 - 0.42, mid + side * 0.58 + 0.42, g + 0.3, g + 1.15, 0.165, Color("#37201a"))
		_kbox(mid + side * 1.72 - 0.11, mid + side * 1.72 + 0.11, 0.05, 0.28, g + 2.75, g + 3.1, Color("#ffd9a0"), M_LAMP)
	kit_face(0.0)
	_mok_pipe(0.22, g + 0.2, g + M23_EAVE - 0.2)
	_mok_pipe(width - 0.22, g + 0.2, g + M23_EAVE - 0.2)
	# The north gable over the seminary's gate lodge, and the yard side.
	width = _mok_front(M23[1], M23[2])
	_m23_base(width, -1)
	for storey in 3:
		for u: float in [3.4, 7.6]:
			_mok_home(u, g + 6.15 + storey * 4.15, 2.0, 0.6, M23_WALL.lightened(0.08), 0.06)
	_mok_yard(M23, [[M23[0], M23[1]], [M23[1], M23[2]], [M23[0], M23[6]]], [g + 2.2, g + 6.2, g + 10.35, g + 14.5], 2.0, MOK_WHITE)
	# The attic storey behind its narrow terrace.
	width = _mok_front(M23_ATTIC[0], M23_ATTIC[1])
	for u: float in _spread(0.8, width - 0.8, 5):
		kit_home_window(u, g + M23_EAVE + 0.5, 1.5, 0.75, [1, 1], MOK_WHITE, MOK_GLASS)
	kit_chimney(5.0, -6.0, g + 21.2, 1.5, M23_WALL.darkened(0.1), 1.6)
	kit_chimney(13.5, -5.0, g + 21.2, 1.4, M23_WALL.darkened(0.1), 1.2)


## The plinth, the grooved ground floor and the string course over it. `gate` is the bay the gate
## takes (-1 none).
func _m23_base(width: float, gate: int) -> void:
	var g := _g
	var cuts: Array = [[0.0, width]]
	if gate >= 0:
		cuts = [[0.0, width * 0.5 - 1.55], [width * 0.5 + 1.55, width]]
	_kquad(0.0, width, g - 0.6, g + 5.05, 0.05, M23_BASE)
	for cut: Array in cuts:
		_kbox(cut[0], cut[1], -0.04, 0.09, g - 0.6, g + 1.25, M23_PLINTH)
		kit_face(0.05)
		kit_bands(cut[0], cut[1], g + 1.25, g + 5.0, 0.62, M23_BASE)
		kit_face(0.0)
	kit_ledge(0.0, width, g + 5.05, 0.24, M23_WALL.lightened(0.06), 0.2)


## A round drainpipe down the front, drawn as a narrow square pipe with its brackets.
func _mok_pipe(u: float, y0: float, y1: float) -> void:
	_kbox(u - 0.07, u + 0.07, _face + 0.1, _face + 0.24, y0, y1, Color("#7b7f84"))


# --- Mokotowska 21: striped brick over a dark rusticated base, white stone, heavy balconies ---

func _build_mokotowska_21(_site: Dictionary) -> void:
	_g = _mok_ground(M21[0], M21[1])
	var g := _g
	_mok_wash(M21_EAVE)
	_prism(M21, g - 1.2, g + M21_EAVE, M21_PLASTER, MOK_FELT, M_STONE, M_STONE)
	_collide(M21)
	var width := _mok_front(M21[0], M21[1])
	var bays := _spread(0.3, width - 0.3, 8)
	var gate: float = bays[1]
	var gaps: Array = []
	for bay in 8:
		var half := 1.75 if bay == 1 else (1.0 if bay == 2 else 0.98)
		gaps.append([bays[bay] - half, bays[bay] + half, g + 4.45])
	_kquad(0.0, width, g - 0.6, g + 4.75, 0.03, M21_RUST.darkened(0.25))
	_kbox(0.0, gate - 1.7, -0.04, 0.14, g - 0.6, g + 1.05, Color("#6d5d52"))
	_kbox(float(bays[2]) + 0.95, width, -0.04, 0.14, g - 0.6, g + 1.05, Color("#6d5d52"))
	kit_face(0.03)
	_mok_rustic(0.02, width - 0.02, g + 1.1, g + 4.75, 0.46, 1.15, M21_RUST, gaps)
	for bay in 8:
		if bay == 1 or bay == 2:
			continue
		_mok_home(bays[bay], g + 1.55, 2.55, 0.68, M21_STONE, 0.17)
	# The pink stone arch of the gate with its iron leaves, and the small shop beside it.
	kit_gateway(gate, g + 0.05, 2.75, 1.32, M21_PINK, true, 9)
	_kquad(gate - 1.68, gate + 1.68, g + 4.32, g + 4.62, 0.15, M21_PINK)
	for k in 9:
		var at := gate - 1.2 + k * 0.3
		_kquad(at - 0.03, at + 0.03, g + 0.1, g + 2.75, 0.12, MOK_IRON.lightened(0.1))
	_kquad(gate - 1.3, gate + 1.3, g + 0.1, g + 0.95, 0.145, MOK_IRON)
	_kquad(gate - 1.3, gate + 1.3, g + 2.62, g + 2.78, 0.145, MOK_IRON)
	kit_shop_pane(bays[2], g + 0.15, g + 3.1, 0.85, Color("#2c3a38"), MOK_GLASS, Color("#e8b56a"))
	_kbox(bays[2] - 1.0, bays[2] + 1.0, 0.0, 0.2, g + 3.1, g + 3.62, Color("#26312f"))
	kit_face(0.0)
	kit_ledge(0.0, width, g + 4.75, 0.3, M21_STONE, 0.24)
	# Brick in stripes: dark courses between the windows' stone, first and second floors.
	_kquad(0.0, width, g + 4.75, g + 13.4, 0.03, M21_BRICK)
	for y: float in [5.35, 6.15, 6.95, 7.75, 8.55, 9.35, 10.2, 11.0, 11.8, 12.6]:
		_kquad(0.0, width, g + y, g + y + 0.24, 0.055, M21_BAND)
	kit_ledge(0.0, width, g + 9.0, 0.2, M21_STONE, 0.14)
	# Third floor: pale piers, dark red panels between them.
	_kquad(0.0, width, g + 13.4, g + 16.9, 0.03, M21_STONE.darkened(0.08))
	kit_ledge(0.0, width, g + 13.1, 0.3, M21_STONE, 0.26)
	_mok_brackets(0.1, width - 0.1, g + 12.72, 0.38, 0.72, 0.22, M21_STONE.darkened(0.12))
	for bay in 8:
		var u: float = bays[bay]
		var door := bay in [1, 5, 6]
		kit_face(0.055)
		_mok_home(u, g + (5.35 if door else 5.75), 2.8 if door else 2.4, 0.56, M21_STONE, 0.07, [1, 1], MOK_WHITE, 0.2)
		_mok_home(u, g + (9.35 if door else 9.85), 2.75 if door else 2.25, 0.56, M21_STONE, 0.07, [1, 1], MOK_WHITE, 0.16)
		if not door:
			_kquad(u - 0.78, u + 0.78, g + 5.08, g + 5.5, 0.085, M21_STONE)
		_quoins(u, g + 5.75, 2.4)
		_quoins(u, g + 9.85, 2.25)
		kit_face(0.03)
		_mok_home(u, g + 14.05, 2.15, 0.6, M21_STONE.lightened(0.05), 0.12)
		kit_face(0.0)
		if bay > 0:
			var pier := (float(bays[bay - 1]) + u) * 0.5
			_kquad(pier - 0.5, pier + 0.5, g + 13.75, g + 16.6, 0.055, Color("#7a3a30"))
			_kbox(pier - 0.18, pier + 0.18, 0.0, 0.17, g + 13.4, g + 16.9, M21_STONE)
	for end: float in [0.22, width - 0.22]:
		_kbox(end - 0.2, end + 0.2, 0.0, 0.17, g + 4.75, g + 16.9, M21_STONE)
	# Frieze, brackets and the thin dark eave.
	_kquad(0.0, width, g + 16.9, g + M21_EAVE - 0.2, 0.055, M21_STONE.darkened(0.16))
	kit_ledge(0.0, width, g + 16.9, 0.22, M21_STONE, 0.2)
	_mok_brackets(0.1, width - 0.1, g + 17.75, 0.7, 0.72, 0.5, M21_STONE.darkened(0.05))
	kit_proud_block(0.0, width, 0.78, g + 18.45, g + 18.75, M21_STONE.darkened(0.1), -1)
	_kbox(0.0, width, -0.17, 0.86, g + 18.75, g + M21_EAVE + 0.04, MOK_IRON.lightened(0.12))
	# Balconies: stone balusters on brackets below, a bowed iron one above, over the gate and at bays 6-7.
	var pair := (float(bays[5]) + float(bays[6])) * 0.5
	for row: Array in [[gate, 1.75, 1.25], [pair, 3.05, 2.6]]:
		var u: float = row[0]
		var half: float = row[1]
		for side: float in [-1.0, -0.34, 0.34, 1.0]:
			_kbox(u + side * (half - 0.25) - 0.14, u + side * (half - 0.25) + 0.14, 0.0, 0.95, g + 4.5, g + 5.02, M21_STONE.darkened(0.15))
			_kbox(u + side * (half - 0.35) - 0.1, u + side * (half - 0.35) + 0.1, 0.0, 0.7, g + 8.75, g + 9.1, M21_STONE.darkened(0.15))
		kit_balcony_run(u - half, u + half, g + 5.2, Rail.STONE_BALUSTERS, M21_STONE, M21_STONE.darkened(0.08), 1.25)
		kit_curved_balcony_run(u, g + 9.3, half - 0.1, 1.25, MOK_IRON, M21_STONE.darkened(0.1))
	_mok_yard(M21, [[M21[0], M21[1]], [M21[1], M21[2]], [M21[0], M21[3]]], [g + 1.7, g + 5.8, g + 9.9, g + 14.1], 2.1, MOK_WHITE)
	kit_chimney(6.0, -5.0, g + M21_EAVE, 2.2, M21_RUST, 1.4)
	kit_chimney(16.0, -6.5, g + M21_EAVE, 2.2, M21_RUST, 1.4)


## White stone teeth up both sides of a brick-floor window.
func _quoins(u: float, y: float, h: float) -> void:
	for k in 3:
		var at := y + h * (k + 0.35) / 3.0
		for side: float in [-1.0, 1.0]:
			_kquad(minf(u + side * 0.82, u + side * 1.04), maxf(u + side * 0.82, u + side * 1.04), at, at + h * 0.13, 0.085, M21_STONE)


# --- Mokotowska 19: the beige corner house with shops, dark frames and a glass attic ---

func _build_mokotowska_19(_site: Dictionary) -> void:
	_g = _mok_ground(M19[0], M19[1])
	var g := _g
	_mok_wash(M19_CORNICE)
	_prism(M19, g - 1.2, g + M19_CORNICE, M19_WALL, MOK_FELT, M_STONE, M_STONE)
	_collide(M19)
	_prism(M19_ATTIC, g + M19_CORNICE - 0.1, g + M19_ATTIC_TOP, Color("#39434a"), MOK_FELT.darkened(0.15), M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(M19_ATTIC), g + M19_ATTIC_TOP - 0.05, 0.3, MOK_IRON, 0.7)
	_m19_roof()
	_m19_front(M19[0], M19[1], 12, true)
	_m19_front(M19[7], M19[0], 5, false)
	_m19_front(M19[6], M19[7], 13, false)
	for side: Array in [[0, 1, 14], [6, 0, 6], [5, 6, 15]]:
		var width := kit_front(M19_ATTIC[side[0]], M19_ATTIC[side[1]])
		# A late office or two up there: whole bays lit warm behind the glass, the rest dark.
		var late: Array[Vector2i] = []
		for bay in int(side[2]):
			if _hash01(bay * 1.9 + width, 6.3) < 0.3:
				late.append_array([Vector2i(bay, 0), Vector2i(bay, 1)])
		kit_curtain_grid(0.15, width - 0.15, [g + M19_CORNICE + 0.15, g + M19_CORNICE + 1.15, g + M19_ATTIC_TOP - 0.15], int(side[2]),
				Color("#93b1b5"), Color("#66747a"), late, M_PAVILION + 0.75)
	_mok_yard(M19, [[M19[0], M19[1]], [M19[7], M19[0]], [M19[6], M19[7]], [M19[1], M19[2]]],
			[g + 6.3, g + 10.4, g + 14.7], 2.0, M19_FRAME)


## The roof over the glass storey: pale sheet slopes up to a kerb, and behind it a sunken deck with
## the building's air handlers, a long duct and the stair head.
func _m19_roof() -> void:
	var g := _g
	var foot := kit_ccw(M19_ATTIC)
	var kerb := _ring_out(foot, -4.2)
	var deck := g + M19_ATTIC_TOP + 0.7
	_mode = M_STONE
	_frustum(_ring_out(foot, 0.3), g + M19_ATTIC_TOP + 0.2, kerb, g + M19_ATTIC_TOP + 2.3, M19_SHEET)
	for i in kerb.size():
		var j := (i + 1) % kerb.size()
		_wall(kerb[j], kerb[i], deck, g + M19_ATTIC_TOP + 2.3, -_out(kerb, kerb[i], kerb[j]), M19_SHEET.darkened(0.25))
	_cap(kerb, deck + 0.02, MOK_FELT.darkened(0.1))
	var along := (M19[1] - M19[0]).normalized()
	for unit: Array in [[Vector2(-407.0, 1508.4), 1.9, 1.2, 1.9], [Vector2(-405.4, 1503.6), 1.9, 1.2, 1.9],
			[Vector2(-411.6, 1506.0), 2.4, 0.8, 1.5], [Vector2(-403.6, 1497.6), 2.6, 1.3, 2.1], [Vector2(-411.4, 1495.4), 1.4, 1.4, 2.6]]:
		_mh_box(unit[0], along, Vector2(unit[1], unit[2]), deck - g, deck - g + float(unit[3]), Color("#cfc8b6"), Color("#b9b2a0"))
		if float(unit[2]) == 1.2:
			for k in 6:  # the fans on the two big units
				var fan := _w(-1.2 + 1.2 * (k % 3), -0.5 + 1.0 * floorf(k / 3.0))
				_cap(_circle(fan, 0.38, 6), deck + float(unit[3]) + 0.03, Color("#4a4640"))


## One street side of number 19: rough stone with lit shop windows and arches, then three floors
## between flat pilasters. `garage` puts the wide car park opening beside number 21.
func _m19_front(a: Vector2, b: Vector2, count: int, garage: bool) -> void:
	var g := _g
	var width := _mok_front(a, b)
	var bays := _spread(0.5, width - 0.5, count)
	var span := (width - 1.0) / count
	var gaps: Array = []
	for bay in count:
		gaps.append([bays[bay] - 0.98, bays[bay] + 0.98, g + (4.2 if bay % 3 == 1 else 4.0)])
	if garage:
		gaps[count - 1] = [bays[count - 2] - 0.6, bays[count - 1] + 1.0, g + 4.2]
		gaps[count - 2] = [0.0, 0.0, g]
	_kquad(0.0, width, g - 0.6, g + 4.85, 0.03, M19_BASE.darkened(0.2))
	kit_face(0.03)
	var from := 0.0
	for bay in count + 1:
		var to: float = width if bay == count else float((gaps[bay] as Array)[0])
		if bay < count and float((gaps[bay] as Array)[1]) < 0.1:
			continue
		if to - from > 0.1:
			_kbox(from, to, -0.04, 0.17, g - 0.6, g + 0.75, Color("#8a5a48"))
		if bay < count:
			from = (gaps[bay] as Array)[1]
	_mok_rustic(0.02, width - 0.02, g + 0.8, g + 4.85, 0.5, 1.3, M19_BASE, gaps)
	for bay in count:
		var u: float = bays[bay]
		if garage and bay >= count - 2:
			continue
		var arched := bay % 3 == 1
		if arched:
			kit_gateway(u, g + 0.1, 3.0, 0.9, M19_TRIM.darkened(0.08))
			_kquad(u - 0.8, u + 0.8, g + 0.3, g + 3.0, 0.12, M19_FRAME)
			_kquad(u - 0.7, u + 0.7, g + 0.4, g + 2.9, 0.145, M19_SHOP, M_PAVILION + 0.75)
			_kquad(u - 0.04, u + 0.04, g + 0.4, g + 2.9, 0.17, M19_FRAME)
		else:
			kit_display_window(u, g + 0.55, g + 3.95, 0.92, M19_FRAME, M19_SHOP, true)
			_kbox(u - 1.02, u + 1.02, 0.0, 0.16, g + 3.95, g + 4.25, M19_TRIM.darkened(0.1))
	if garage:
		var left: float = float((gaps[count - 1] as Array)[0])
		var right: float = float((gaps[count - 1] as Array)[1])
		_kquad(left, right, g + 0.0, g + 4.2, 0.08, Color("#15181a"))
		_kbox(left, right, 0.0, 0.16, g + 2.9, g + 3.95, Color("#2b3034"))
		_kquad(left + 0.4, right - 0.4, g + 2.72, g + 2.82, 0.12, Color("#ffd9a0"), M_LAMP)
	kit_face(0.0)
	kit_ledge(0.0, width, g + 4.85, 0.34, M19_TRIM, 0.3)
	kit_ledge(0.0, width, g + 9.35, 0.2, M19_TRIM, 0.16)
	kit_ledge(0.0, width, g + 13.55, 0.24, M19_TRIM, 0.2)
	for bay in count + 1:
		var u := 0.5 + span * bay
		if bay % 3 == 0 or bay == count:
			kit_pilaster(clampf(u, 0.42, width - 0.42), g + 5.3, g + 13.5, M19_TRIM, 0.62, 0.16)
			kit_pilaster(clampf(u, 0.42, width - 0.42), g + 13.85, g + 17.6, M19_TRIM, 0.55, 0.14)
	for bay in count:
		var u: float = bays[bay]
		# First floor: tall dark windows over a baluster panel, a straight hood on each.
		_kbox(u - 0.95, u + 0.95, -0.04, 0.14, g + 5.2, g + 5.95, M19_TRIM.darkened(0.06))
		for k in 6:
			_kquad(u - 0.75 + k * 0.3 - 0.07, u - 0.75 + k * 0.3 + 0.07, g + 5.32, g + 5.83, 0.17, M19_TRIM.lightened(0.08))
		_mok_home(u, g + 6.05, 2.75, 0.74, M19_TRIM, 0.13, [1, 1], M19_FRAME, 0.34)
		_mok_home(u, g + 10.15, 2.4, 0.7, M19_TRIM, 0.11, [1, 1], M19_FRAME, 0.2)
		_mok_home(u, g + 14.55, 2.0, 0.7, M19_TRIM, 0.1, [1, 1], M19_FRAME)
		if bay % 5 == 0:
			kit_balcony_run(u - 1.1, u + 1.1, g + 9.75, Rail.PICKET, MOK_IRON, M19_TRIM.darkened(0.1), 0.6, M19_WALL)
	# Frieze, brackets, cornice, and the dark flashing on it.
	kit_ledge(0.0, width, g + 17.6, 0.2, M19_TRIM, 0.16)
	_mok_brackets(0.1, width - 0.1, g + 18.1, 0.7, 0.68, 0.55, M19_TRIM.darkened(0.06))
	kit_proud_block(0.0, width, 0.85, g + 18.8, g + 19.2, M19_TRIM, -1)
	_kbox(0.0, width, -0.17, 0.92, g + 19.2, g + M19_CORNICE, MOK_IRON.lightened(0.2))


# --- Mokotowska 14: the tall brown house under creeper, two stacks of bowed balconies ---

func _build_mokotowska_14(site: Dictionary) -> void:
	var north := Vector2(-369.2, 1481.0)
	var south := Vector2(-377.9, 1501.2)
	# The mapped street wall bows out a hand's width half way; straight, so the front's own stone covers it.
	var ring := PackedVector2Array()
	for corner: Vector2 in (site["pick_rings"] as Array)[0]:
		if minf(corner.distance_to(north), corner.distance_to(south)) < 0.5 \
				or corner.distance_to(Geometry2D.get_closest_point_to_segment(corner, north, south)) > 0.5:
			ring.append(corner)
	var back := Vector2(-341.4, 1493.1)
	_g = _mok_ground(north, south)
	var g := _g
	_mok_wash(M14_TOP)
	_prism(ring, g - 1.2, g + M14_TOP - 1.0, M14_FIRE, M14_FELT, M_STONE, M_STONE)
	_collide(ring)
	var width := _mok_front(north, south)
	_kquad(0.0, width, g + 5.0, g + M14_TOP - 1.0, 0.03, M14_WALL)
	_kquad(0.0, width, g - 0.6, g + 5.0, 0.03, M14_STONE.darkened(0.2))
	kit_face(0.03)
	# Grey stone ground floor in big blocks, a door with a glass canopy, low cellar lights.
	var floor_gaps: Array = []
	var low: Array[float] = [1.7, 4.6, 7.5, 12.0, 15.6, 17.6, 20.3]
	for k in low.size():
		var half := 1.3 if k == 2 else (0.85 if k in [1, 4, 5] else 1.05)
		floor_gaps.append([low[k] - half, low[k] + half, g + 4.0])
	_mok_rustic(0.02, width - 0.02, g - 0.3, g + 4.95, 0.75, 1.9, M14_STONE, floor_gaps)
	for k in low.size():
		var u := low[k]
		if k == 2:
			_kquad(u - 1.2, u + 1.2, g + 0.05, g + 3.7, 0.055, Color("#3a2219"))
			for side: float in [-1.0, 1.0]:
				_kquad(u + side * 0.6 - 0.5, u + side * 0.6 + 0.5, g + 0.3, g + 3.5, 0.085, MOK_GLASS, pack_pane(0, 0.0, HOME_AMBER))
			_kbox(u - 1.7, u + 1.7, 0.0, 1.1, g + 3.75, g + 3.92, Color("#3a3d40"))
			for side: float in [-1.0, 1.0]:
				_kbox(u + side * 1.5 - 0.12, u + side * 1.5 + 0.12, 0.05, 0.3, g + 2.6, g + 3.05, Color("#ffd9a0"), M_LAMP)
			continue
		_mok_home(u, g + 1.45, 2.35, 0.56 if k in [1, 4, 5] else 0.82, M14_STONE.lightened(0.08), 0.1, [1, 1] if k in [1, 4, 5] else [1, 1, 1])
	kit_ledge(0.0, width, g + 4.95, 0.3, M14_STONE.lightened(0.05), 0.2)
	# First floor and the long balcony over it.
	for u: float in [1.7, 5.3, 7.3, 9.3, 12.0, 14.9, 16.7, 18.5, 20.7]:
		_mok_home(u, g + 6.1, 2.4, 0.62, M14_STONE, 0.09, [1, 1])
	kit_balcony_run(0.6, width - 0.6, g + 9.75, Rail.STONE_BALUSTERS, M14_STONE.lightened(0.1), M14_STONE, 1.15, M14_WALL)
	# Upper floors: single windows at the ends and the middle, and two stacks between flat pilasters.
	for storey in 4:
		var floor_y := g + 9.9 + storey * 4.05
		for u: float in [1.7, 11.4, 20.4]:
			_mok_home(u, floor_y + 0.75, 2.2, 0.74, M14_WALL.lightened(0.12), 0.09, [1, 1, 1])
			if storey == 1:
				kit_balcony_run(u - 1.1, u + 1.1, floor_y + 0.1, Rail.STONE_BALUSTERS, M14_STONE, M14_STONE, 0.5, M14_WALL)
		for middle: float in [6.6, 16.0]:
			_kquad(middle - 2.35, middle + 2.35, floor_y - 0.05, floor_y + 3.95, 0.055, M14_WALL.darkened(0.3))
			kit_face(0.055)
			for u: float in [middle - 1.5, middle, middle + 1.5]:
				_mok_home(u, floor_y + 0.45, 2.4, 0.53, M14_WALL.lightened(0.08), 0.06)
			kit_face(0.03)
			if storey > 0:
				kit_curved_balcony_run(middle, floor_y + 0.1, 2.3, 1.3, M14_STONE.lightened(0.12), M14_STONE)
	for middle: float in [6.6, 16.0]:
		for side: float in [-1.0, 1.0]:
			kit_pilaster(middle + side * 2.75, g + 9.9, g + 25.9, M14_WALL.lightened(0.07), 0.8, 0.32)
		kit_pediment(middle, 3.3, g + 26.3, 1.1, M14_WALL.lightened(0.12), MOK_FELT, 0.5, M14_WALL.darkened(0.1))
	kit_ledge(0.0, width, g + 25.95, 0.36, M14_WALL.lightened(0.14), 0.42)
	for u: float in [1.7, 5.4, 7.8, 11.4, 14.8, 17.2, 20.4]:
		kit_tenement_window(u, g + 28.0, 0.9, 0.62, MOK_WHITE, M14_WALL.lightened(0.1), Head.ARCH, MOK_GLASS, Bars.MULLION)
	_mok_brackets(0.1, width - 0.1, g + 30.0, 0.5, 0.9, 0.55, M14_WALL.lightened(0.05))
	kit_proud_block(0.0, width, 0.92, g + 30.5, g + 30.95, M14_WALL.lightened(0.14), -1)
	kit_attic(0.0, width, g + 30.95, M14_WALL.lightened(0.05), M14_TOP - 30.95, Attic.WALL)
	kit_pediment(width * 0.5, 4.2, g + M14_TOP - 0.3, 1.0, M14_WALL.lightened(0.1), MOK_FELT, 0.3)
	# The creeper: over the whole north end, thinning to the south, out of the way of the windows.
	var keep: Array = [[6.15, 8.85, 0.0, g + 4.1]]
	for u: float in low:
		keep.append([u - 0.85, u + 0.85, g + 1.3, g + 3.9])
	for u: float in [1.7, 5.3, 7.3, 9.3, 12.0, 14.9, 16.7, 18.5, 20.7]:
		keep.append([u - 0.72, u + 0.72, g + 6.0, g + 8.6])
	for storey in 4:
		var floor_y := g + 9.9 + storey * 4.05
		keep.append([0.85, 2.55, floor_y + 0.65, floor_y + 3.05])
		keep.append([4.3, 9.0, floor_y + 0.2, floor_y + 3.4])
	kit_face(0.235)
	_mok_creeper(0.05, 5.6, g + 0.3, g + 27.0, g + 18.0, keep)
	_mok_creeper(5.6, 13.6, g + 4.6, g + 9.4, g + 9.2, keep)
	_mok_creeper(13.6, width - 2.2, g + 4.9, g + 6.2, g + 8.9, keep)
	kit_face(1.2)
	_mok_creeper(0.6, width - 3.5, g + 9.0, g + 10.9, g + 10.4, [])
	kit_face(0.0)
	# The blank fire wall over the garden, creeper on its street end.
	width = _mok_front(back, north)
	kit_face(0.16)  # the mapped wall bows out a little between the two corners
	for row in 5:
		kit_home_window(4.0, g + 9.0 + row * 4.05, 1.5, 0.6, [1, 1], MOK_WHITE, MOK_GLASS)
		kit_home_window(8.4, g + 9.0 + row * 4.05, 1.5, 0.6, [1, 1], MOK_WHITE, MOK_GLASS)
	kit_ledge(0.0, width, g + M14_TOP - 1.15, 0.2, MOK_FELT, 0.12)
	_mok_creeper(width - 13.5, width - 0.05, g + 0.4, g + 15.5, g + 17.0, [], 0.74)
	_mok_yard(ring, [[north, south], [north, back], [south, Vector2(-352.3, 1512.8)]],
			[g + 1.7, g + 5.9, g + 10.0, g + 14.1, g + 18.2, g + 22.3, g + 26.4], 1.9, MOK_WHITE)


# --- Mokotowska 12: white plaster over a stone base, box bays, a green mansard band with dormers ---

func _build_mokotowska_12(site: Dictionary) -> void:
	var ring: PackedVector2Array = (site["pick_rings"] as Array)[0]
	_g = _mok_ground(M12_LINE[0], M12_LINE[1])
	var g := _g
	_mok_wash(M12_EAVE)
	_prism(ring, g - 1.2, g + M12_EAVE, M12_WALL, M12_ROOF.darkened(0.12), M_STONE, M_STONE)
	_collide(ring)
	# Ribbed sheet in two tiers with a dark step between them (3D view, 2026-12-24).
	var eave := kit_ccw(M12_ROOF_RING)
	var step_out := _ring_out(eave, -1.1)
	var step_in := _ring_out(eave, -1.6)
	var upper := _ring_out(eave, -2.7)   # further in, the short corner side folds over
	_frustum(eave, g + M12_EAVE, step_out, g + 36.9, M12_ROOF)
	_cap(step_out, g + 36.9, M12_ROOF.darkened(0.45))
	_frustum(step_in, g + 36.8, upper, g + 38.4, M12_ROOF.darkened(0.06))
	_cap(upper, g + 38.4, M12_ROOF.darkened(0.3))
	for i in eave.size():
		var ribs := int(eave[i].distance_to(eave[(i + 1) % eave.size()]) / 2.4)
		if ribs < 2 or eave[i].x > -372.0 and eave[(i + 1) % eave.size()].x > -372.0:
			continue  # the yard sides stay plain
		for k in range(1, ribs):
			var low := eave[i].lerp(eave[(i + 1) % eave.size()], float(k) / ribs)
			var high := step_out[i].lerp(step_out[(i + 1) % step_out.size()], float(k) / ribs)
			_beam(Vector3(low.x, g + M12_EAVE + 0.05, low.y), Vector3(high.x, g + 36.8, high.y), 0.13, M12_ROOF.darkened(0.28))
	for flue: Array in [[Vector2(-371.4, 1522.0), 1.6], [Vector2(-374.6, 1513.0), 1.1], [Vector2(-372.0, 1507.0), 1.3]]:
		_mh_box(flue[0], M12_LINE[1] - M12_LINE[0], Vector2(flue[1], 0.5), 37.4, 39.8, Color("#d8d3c8"), Color("#8b8f92"))
	var width := _mok_front(M12_LINE[0], M12_LINE[1])
	# Ground floor: the café window, the rocky arch, the pharmacy's blue and white glass.
	var bay_u := 13.3
	var gaps: Array = [[0.9, 5.0, g + 4.2], [6.5, 9.7, g + 4.4], [10.7, 15.9, g + 4.0], [17.2, 19.0, g + 4.0]]
	_kquad(0.0, width, g - 0.6, g + 9.5, 0.03, M12_STONE.darkened(0.12))
	kit_face(0.03)
	_mok_rustic(0.02, width - 0.02, g - 0.3, g + 9.4, 0.62, 1.55, M12_STONE,
			gaps + [[1.0, 4.9, g + 9.0], [6.6, 9.5, g + 9.0], [10.9, 15.7, g + 9.0], [17.1, 19.1, g + 9.0]])
	kit_display_window(2.95, g + 0.6, g + 3.9, 1.8, MOK_IRON, Color("#7d6f5c"), true)
	kit_gateway(8.1, g + 0.05, 2.7, 1.15, M12_STONE.darkened(0.2), true, 9)
	for k in 9:
		# Rock-faced stones round the arch.
		var angle := PI * float(k) / 8.0
		var p := Vector2(8.1 + cos(angle) * 1.62, g + 2.75 + sin(angle) * 1.62)
		_kbox(p.x - 0.3, p.x + 0.3, 0.0, 0.2 + 0.1 * _hash01(k, 3.0), p.y - 0.28, p.y + 0.28, M12_STONE.lightened(0.1))
	_kquad(7.1, 9.1, g + 0.1, g + 2.7, 0.12, Color("#33211a"))
	_kquad(7.4, 8.8, g + 1.3, g + 2.5, 0.15, MOK_GLASS, pack_pane(0, 0.0, HOME_AMBER))
	kit_curtain_grid(10.9, 15.7, [g + 0.6, g + 2.25, g + 3.8], 3, Color("#dfe6ea"), MOK_WHITE, [], M_PAVILION + 0.9375, 0.084, 0.11, true)
	for k in 3:
		_kquad(11.05 + k * 1.6, 12.35 + k * 1.6, g + 0.75, g + 1.2, 0.12, Color("#2a4f86"))
		_kquad(11.05 + k * 1.6, 12.35 + k * 1.6, g + 3.3, g + 3.62, 0.12, Color("#2a4f86"))
	kit_curtain_grid(17.3, 18.9, [g + 0.6, g + 2.25, g + 3.8], 1, Color("#dfe6ea"), MOK_WHITE, [], M_PAVILION + 0.9375, 0.084, 0.11, true)
	# Mezzanine: wide windows under shallow arches.
	for row: Array in [[2.95, 1.75, 5], [8.05, 1.25, 4], [bay_u, 2.2, 6], [18.1, 0.8, 2]]:
		var u: float = row[0]
		var half: float = row[1]
		var parts: Array = []
		parts.resize(row[2])
		parts.fill(1)
		_mok_home(u, g + 5.7, 2.5, half, M12_STONE.lightened(0.1), 0.14, parts)
		_kbox(u - half * 0.62, u + half * 0.62, -0.04, 0.15, g + 8.55, g + 8.8, M12_STONE.lightened(0.1))
	kit_face(0.0)
	kit_ledge(0.0, width, g + 9.4, 0.28, M12_STONE.lightened(0.12), 0.22)
	# The bay: corbels, its rough plaster box, triple windows, sheer to the attic.
	var bay_out := 0.85
	_kbox(bay_u - 2.9, bay_u + 2.9, 0.0, 0.45, g + 9.0, g + 9.5, M12_STONE)
	for side: float in [-1.0, 1.0]:
		_kbox(bay_u + side * 2.55 - 0.32, bay_u + side * 2.55 + 0.32, 0.0, 0.7, g + 8.2, g + 9.5, M12_STONE.darkened(0.08))
	_kbox(bay_u - 2.9, bay_u + 2.9, 0.0, bay_out, g + 9.5, g + 29.6, M12_WALL.lightened(0.04))
	_kbox(bay_u - 3.0, bay_u + 3.0, 0.0, bay_out + 0.16, g + 29.6, g + 29.9, M12_STONE.lightened(0.1))
	for storey in 5:
		var sill := g + 10.6 + storey * 4.0
		kit_face(bay_out)
		for part: Array in [[-1.55, 0.38, [1]], [0.0, 0.74, [1, 1]], [1.55, 0.38, [1]]]:
			_mok_home(bay_u + float(part[0]), sill, 2.15, part[1], M12_WALL.lightened(0.14), 0.08, part[2])
		_kbox(bay_u - 2.3, bay_u + 2.3, bay_out - 0.04, bay_out + 0.2, sill - 0.36, sill - 0.22, M12_STONE)
		kit_face(0.0)
		for u: float in [2.2, 3.75, 8.05, 18.0]:
			_mok_home(u, sill, 2.1, 0.55, M12_WALL.lightened(0.14), 0.08)
		if storey == 0:
			for row: Array in [[2.95, 1.9], [8.05, 1.1], [18.0, 1.0]]:
				_kbox(float(row[0]) - float(row[1]), float(row[0]) + float(row[1]), -0.04, 0.3, sill + 2.65, sill + 2.85, M12_STONE.lightened(0.08))
		elif storey < 4:
			# Small oval plaques between the windows.
			for u: float in [0.8, 5.6, 9.8]:
				_kbox(u - 0.32, u + 0.32, -0.04, 0.07, sill - 1.1, sill - 0.82, M12_STONE.lightened(0.05))
	_m12_mansard(width, [2.2, 3.75, 8.05, 12.2, 14.4, 18.0])
	# Round the corner to the square: the same floors on narrow faces.
	for i in range(1, M12_LINE.size() - 1):
		width = _mok_front(M12_LINE[i], M12_LINE[i + 1])
		_kquad(0.0, width, g - 0.6, g + 9.4, 0.03, M12_STONE)
		kit_face(0.03)
		kit_bands(0.0, width, g, g + 9.3, 0.62, M12_STONE)
		kit_face(0.085)
		var cols := _spread(0.2, width - 0.2, 4 if width > 8.0 else 1)
		for u: float in cols:
			var half := 1.1 if width > 8.0 else minf(0.7, width * 0.26)
			kit_curtain_grid(u - half, u + half, [g + 0.6, g + 2.25, g + 3.8], 2, Color("#dfe6ea"), MOK_WHITE, [], M_PAVILION + 0.9375, 0.084, 0.11, true)
			_mok_home(u, g + 5.7, 2.5, half, M12_STONE.lightened(0.1), 0.12)
		kit_face(0.0)
		kit_ledge(0.0, width, g + 9.4, 0.28, M12_STONE.lightened(0.12), 0.22)
		for storey in 5:
			for u: float in cols:
				_mok_home(u, g + 10.6 + storey * 4.0, 2.1, 0.62 if width > 8.0 else 0.45, M12_WALL.lightened(0.14), 0.08)
		if width > 8.0:
			_m12_square(cols)
		_m12_mansard(width, cols, 0.03 * (i % 2))  # neighbours' undersides cross at the corner: not in one plane
	_mok_yard(ring, [[M12_LINE[0], M12_LINE[1]], [M12_LINE[1], M12_LINE[2]], [M12_LINE[2], M12_LINE[3]], [M12_LINE[3], M12_LINE[4]],
			[M12_LINE[4], M12_LINE[5]], [M12_LINE[0], Vector2(-364.0, 1507.5)], [Vector2(-373.1, 1536.0), Vector2(-358.2, 1527.7)]],
			[g + 1.7, g + 5.8, g + 10.6, g + 14.6, g + 18.6, g + 22.6, g + 26.6], 1.9, MOK_WHITE)


## The front to the square: the box bay over five floors, the narrower one beside the party wall and
## the glazed winter garden with its green roof over the café (3D view and Street View, 2026-08).
func _m12_square(cols: Array) -> void:
	var g := _g
	for bay: Array in [[float(cols[1]), 1.75, 9.9, 26.6, 4], [float(cols[3]), 1.0, 9.9, 22.6, 3]]:
		var u: float = bay[0]
		var half: float = bay[1]
		_kbox(u - half, u + half, 0.0, 0.8, g + float(bay[2]), g + float(bay[3]), M12_WALL)
		_kbox(u - half - 0.1, u + half + 0.1, 0.0, 0.95, g + float(bay[3]), g + float(bay[3]) + 0.35, M12_WALL.lightened(0.2))
		kit_face(0.8)
		for storey in int(bay[4]):
			_mok_home(u, g + 10.6 + storey * 4.0, 2.1, half * 0.72, M12_WALL.lightened(0.14), 0.08, [1, 1, 1] if half > 1.2 else [1, 1])
		kit_face(0.0)
	var from: float = float(cols[0]) + 1.0
	var to: float = float(cols[3]) - 1.0
	_kbox(from, to, 0.0, 1.7, g + 4.9, g + 6.0, M12_WALL)
	kit_face(1.7)
	kit_curtain_grid(from, to, [g + 6.0, g + 7.0, g + 8.3], 9, Color("#a9b7b4"), MOK_WHITE, [], M_PAVILION + 0.9375, 0.084, 0.11, true)
	kit_face(0.0)
	_kbox(from, to, 0.0, 1.66, g + 6.0, g + 8.3, MOK_WHITE.darkened(0.2))
	_kbox(from - 0.15, to + 0.15, 0.0, 1.9, g + 8.3, g + 8.75, M12_GREEN)


## The top of a front: the main cornice, the green mansard band with a white dormer over each window,
## and the white attic with its low windows under the roof's edge. `shift` lifts the undersides.
func _m12_mansard(width: float, cols: Array, shift := 0.0) -> void:
	var g := _g
	kit_proud_block(0.0, width, 0.55, g + 29.5 + shift, g + 30.0, M12_WALL.lightened(0.2), -1)
	_kquad(0.0, width, g + 30.0, g + 33.0, 0.12, M12_GREEN)
	for u: float in cols:
		var half := minf(0.68, width * 0.3)
		_kbox(u - half, u + half, 0.0, 0.5, g + 30.0, g + 32.2, MOK_WHITE)
		_ktri(u - half - 0.1, g + 32.2, u + half + 0.1, g + 32.2, u, g + 32.75, 0.52, MOK_WHITE)
		_kquad(u - half + 0.2, u + half - 0.2, g + 30.5, g + 31.9, 0.55, MOK_GLASS, pack_pane(0, 0.0, HOME_AMBER))
	kit_proud_block(0.0, width, 0.4, g + 33.0 + shift, g + 33.25, MOK_WHITE, -1)
	var small := maxi(1, roundi(width / 1.3))
	for u: float in _spread(0.15, width - 0.15, small):
		_kquad(u - 0.42, u + 0.42, g + 33.45, g + 34.0, 0.04, MOK_GLASS)
	_kbox(0.0, width, -0.17, 0.3, g + 34.2, g + M12_EAVE + 0.1, MOK_WHITE)
