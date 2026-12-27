extends "res://scripts/landmarks/shared.gd"
## The houses behind Plac Zbawiciela that the square's reel looks over (2026-12-24): Mokotowska 13
## with the theatre's white-roofed hall, 15 and 15A as whole models; Jaworzyńska 4, Aleja Wyzwolenia
## 14A and 16 keep their laser-measured shape and take their real colours and flues. Shapes from
## Google's 3D view, fronts from Street View (docs/landmarks/specs/). Heights are metres over the
## ground under the house.

const M13_STONE := Color("#dac08f")  ## ochre plaster (Street View 2026-04)
const M13_LIGHT := Color("#e6d5b0")
const M13_SHEET := Color("#7d858c")
const M13_WHITE := Color("#eeede8")
## The frame of number 13: the corner of Mokotowska and Jaworzyńska, u west along Jaworzyńska,
## v into the yard.
const M13_O := Vector2(-466.6, 1665.8)
const M13_A := Vector2(-0.924, -0.3824)
const M13_B := Vector2(0.3824, -0.924)
const M13_DEEP := 13.0

const M15: PackedVector2Array = [Vector2(-459.0, 1615.4), Vector2(-451.4, 1618.4), Vector2(-463.7, 1647.8),
		Vector2(-475.0, 1643.1), Vector2(-465.0, 1618.0), Vector2(-461.0, 1619.6)]
## The lower part between 15 and the theatre; its near end stands a little inside number 15, so no wall is drawn twice.
const M15_LINK: PackedVector2Array = [Vector2(-464.0, 1647.3), Vector2(-465.6, 1651.7), Vector2(-476.4, 1647.4), Vector2(-474.4, 1642.9)]
const M15_WALL := Color("#d3c5a8")
const M15_TOP := 17.6

const M15A: PackedVector2Array = [Vector2(-521.4, 1613.8), Vector2(-503.8, 1614.6), Vector2(-500.9, 1617.6),
		Vector2(-499.6, 1622.5), Vector2(-499.6, 1633.4), Vector2(-498.6, 1636.6), Vector2(-501.8, 1637.0), Vector2(-521.8, 1629.9)]
const M15A_TOP_RING: PackedVector2Array = [Vector2(-516.8, 1614.9), Vector2(-504.2, 1615.3), Vector2(-501.6, 1617.9),
		Vector2(-500.4, 1622.6), Vector2(-500.3, 1633.0), Vector2(-499.6, 1635.8), Vector2(-502.0, 1636.0), Vector2(-516.9, 1630.8)]
const M15A_WALL := Color("#e3dcd9")
const M15A_FELT := Color("#ab9d95")
const M15A_LOW := 20.6
const M15A_TOP := 24.2

## Houses that keep the laser-measured shape: key, points inside each mapped part, wall and roof
## colours, the roofs' [plan point, height, half length] flues and the way their long side runs.
const ZBH_KEPT := [
	["jaworzynska_4", [Vector2(-507.0, 1639.0), Vector2(-519.0, 1647.0)], "#d3d6d8", "#7a8087", Vector2(0.55, 0.83), [
		[Vector2(-506.0, 1638.6), 17.0, 1.0], [Vector2(-518.6, 1649.4), 17.6, 0.8], [Vector2(-520.6, 1643.6), 17.8, 1.0]]],
	["wyzwolenia_14a", [Vector2(-310.0, 1509.0)], "#e6d6ab", "#8b9096", Vector2(0.375, -0.927), [
		[Vector2(-338.6, 1498.8), 21.6, 1.6], [Vector2(-333.6, 1500.6), 21.6, 1.8], [Vector2(-329.0, 1499.6), 21.6, 1.2],
		[Vector2(-325.4, 1504.4), 21.6, 2.4], [Vector2(-319.4, 1502.0), 21.6, 2.6], [Vector2(-314.6, 1508.6), 21.6, 1.6],
		[Vector2(-311.6, 1504.4), 21.6, 2.4], [Vector2(-305.0, 1508.6), 21.6, 2.6], [Vector2(-299.0, 1511.6), 21.6, 2.4],
		[Vector2(-293.8, 1513.6), 21.6, 1.8]]],
	["wyzwolenia_16", [Vector2(-337.0, 1545.0)], "#cbb996", "#77797c", Vector2(0.03, 1.0), [
		[Vector2(-343.0, 1543.7), 18.2, 1.6], [Vector2(-338.6, 1547.0), 18.2, 1.5], [Vector2(-334.0, 1543.5), 18.2, 1.8],
		[Vector2(-330.6, 1547.0), 18.2, 1.4], [Vector2(-327.0, 1543.6), 18.2, 1.6]]],
]


func _find_zbawiciela_houses() -> void:
	if _mh_find("mokotowska_13", [Vector2(-484.0, 1650.0)], [_m13_rect(0.0, 37.7, 0.0, M13_DEEP)]):
		sites[-1]["box"] = sites[-1]["box"].grow(1.0)
	if _mh_find("mokotowska_15", [Vector2(-463.0, 1634.0)], [M15, M15_LINK]):
		sites[-1]["replaces_photo_fronts"] = ["b409"]
	_mh_find("mokotowska_15a", [Vector2(-510.0, 1623.0)], [M15A])
	for row: Array in ZBH_KEPT:
		if not _mh_find(row[0], row[1], []):
			continue
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": Color(row[2]), "roof": Color(row[3])}
		sites[-1]["quiet"] = true


func _build_zbh_kept(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	for row: Array in ZBH_KEPT:
		if row[0] != site["key"]:
			continue
		for flue: Array in row[5]:
			_mh_box(flue[0], row[4], Vector2(flue[2], 0.42), float(flue[1]) - 2.4, float(flue[1]) + 1.1, Color("#b9b4aa"), Color("#6f7276"))


## A rectangle of number 13's own frame as a world ring.
func _m13_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([M13_O + M13_A * u0 + M13_B * v0, M13_O + M13_A * u1 + M13_B * v0,
			M13_O + M13_A * u1 + M13_B * v1, M13_O + M13_A * u0 + M13_B * v1])


## Paired windows in rows on one wall of a ring; `sills` over the ground.
func _zbh_rows(ring: PackedVector2Array, edge: int, count: int, sills: Array, h: float, hw: float, margin := 0.9) -> float:
	var width := _mh_front(ring, edge)
	kit_flat(maxf(3.0, width / count * 2.0))
	kit_face(0.0)
	var rows: Array = []
	for y: float in sills:
		rows.append(_g + y)
	kit_casements(_spread(margin, width - margin, count), rows, h, hw, MH_WHITE, MH_GLASS, Bars.MULLION)
	return width


# --- Mokotowska 13: the corner tower, the long wing and the theatre hall under its white roof ---

func _build_mokotowska_13(_site: Dictionary) -> void:
	var tower := _m13_rect(0.0, 10.2, 0.0, M13_DEEP)
	# The parts reach a little into each other, each by its own depth, so no wall is drawn twice.
	var hall := _m13_rect(10.0, 37.7, 0.0, 6.9)
	var wing := _m13_rect(9.8, 33.0, 6.6, M13_DEEP)
	var attic := _m13_rect(9.6, 32.9, 7.6, M13_DEEP - 0.6)
	var stair := _m13_rect(32.7, 39.4, 7.4, 14.0)
	_g = _ground_under(tower)
	var g := _g
	# The tower at the crossing: four floors over the stage door, a low hip in grey sheet.
	_prism(tower, g - 0.8, g + 18.6, M13_STONE, MH_CLEAR, M_STONE)
	kit_cornice_ring(kit_ccw(tower), g + 18.6, M13_LIGHT, 0.3, 0.4)
	_mode = M_STONE
	_frustum(_ring_out(tower, 0.45), g + 18.9, _ring_out(tower, -4.3), g + 21.0, M13_SHEET, M13_SHEET.lightened(0.05))
	# The hall: a white sheet roof that falls to the street.
	_prism(hall, g - 0.8, g + 10.2, M13_STONE, MH_CLEAR, M_STONE)
	var out := _ring_out(hall, 0.25)
	_mh_slope(out[0], out[1], out[2], out[3], 10.3, 10.3, 11.6, 11.6, M13_WHITE, 3.2)
	_prism(out, g + 9.95, g + 10.32, Color("#8a8374"), MH_CLEAR, M_STONE)
	for end: int in [1]:
		var a := hall[end]
		var b := hall[end + 1]
		var side := _out(hall, a, b)
		var flat := Vector2(-1, -1)
		_mode = M_STONE
		_tri(Vector3(a.x, g + 10.2, a.y), Vector3(b.x, g + 10.2, b.y), Vector3(b.x, g + 11.6, b.y), Vector3(side.x, 0.0, side.y),
				M13_STONE, flat, flat, flat, -1.0)
	# The wing behind it: stone floors, a white attic set back under a shallow grey roof.
	_prism(wing, g - 0.8, g + 14.6, M13_STONE, M13_SHEET, M_STONE, M_STONE)
	_prism(attic, g + 14.6, g + 17.2, MH_WHITE, MH_CLEAR, M_STONE)
	var roof := _ring_out(attic, 0.4)
	_mh_slope(roof[0], roof[1], roof[2], roof[3], 17.2, 17.2, 18.1, 18.1, M13_SHEET, 2.6)
	_prism(roof, g + 17.0, g + 17.2, M13_SHEET.darkened(0.2), MH_CLEAR, M_STONE)
	_wall(roof[2], roof[3], g + 17.2, g + 18.1, _out(roof, roof[2], roof[3]), MH_WHITE)
	_prism(stair, g - 0.8, g + 16.0, M13_LIGHT, MH_CLEAR, M_STONE)
	_mh_flat(stair, 16.0, 17.2, M13_LIGHT, M13_SHEET, M13_LIGHT)
	for ring: PackedVector2Array in [tower, hall, wing, stair]:
		_collide(ring)
	# Jaworzyńska: the tower's paired windows and stage door with the theatre's tall white sign ...
	var width := _mh_front(tower, 0)
	kit_flat(5.0)
	_kquad(0.0, width, g - 0.4, g + 1.1, 0.04, Color("#5d626b"))
	for u: float in [width * 0.24, width * 0.58]:
		for k in 5:
			kit_casement(u, g + 1.9 + 3.35 * k, 1.75, 0.68, MH_WHITE, MH_GLASS, Bars.MULLION)
	for k in 2:
		kit_casement(width * 0.88, g + 4.9 + 3.35 * k, 1.6, 0.55, MH_WHITE, MH_GLASS, Bars.MULLION)
	_kquad(width * 0.88 - 0.75, width * 0.88 + 0.75, g, g + 2.6, 0.075, Color("#2d2b29"))
	_kbox(width * 0.88 - 0.62, width * 0.88 + 0.62, 0.0, 0.22, g + 10.2, g + 17.4, MH_WHITE)
	for k in 5:  # the sign's upright letters, as marks
		_kquad(width * 0.88 - 0.26, width * 0.88 + 0.26, g + 15.9 - 1.3 * k, g + 16.7 - 1.3 * k, 0.24, Color("#8d3532"))
	# ... and the hall's low offices under the tall foyer windows, closed as blind panels.
	width = _mh_front(hall, 0)
	kit_flat(5.0)
	_kquad(0.0, width - 0.22, g - 0.4, g + 0.9, 0.04, Color("#5d626b"))  # stops at the tower's own plinth
	kit_ledge(0.0, width, g + 4.6, 0.16, M13_LIGHT, 0.1)
	var cols := _spread(0.8, width - 0.8, 9)
	kit_casements(cols, [g + 1.6], 1.7, 0.66, MH_WHITE, MH_GLASS, Bars.MULLION)
	for u: float in cols:
		_kquad(u - 0.95, u + 0.95, g + 5.3, g + 9.0, 0.04, M13_STONE.darkened(0.3))
		_kquad(u - 0.86, u + 0.95, g + 5.3, g + 8.86, 0.075, M13_LIGHT)
		_kbox(u - 1.0, u + 1.0, 0.0, 0.14, g + 5.16, g + 5.3, M13_STONE.darkened(0.12))
	# The wing's upper floor and white attic over the hall, the yard side and both ends.
	_zbh_rows(wing, 0, 9, [11.9], 1.6, 0.6)
	_zbh_rows(attic, 0, 8, [15.1], 1.25, 0.6)
	_zbh_rows(wing, 2, 9, [1.8, 5.2, 8.6, 12.0], 1.7, 0.6)
	_zbh_rows(attic, 2, 9, [15.1], 1.25, 0.55)
	_zbh_rows(tower, 3, 5, [1.9, 5.25, 8.6, 11.95, 15.3], 1.75, 0.66)
	_zbh_rows(tower, 1, 1, [12.4, 15.3], 1.5, 0.5, 1.0)
	_zbh_rows(stair, 0, 2, [1.6, 4.8, 8.0, 11.2, 14.2], 1.5, 0.5)
	_zbh_rows(stair, 1, 2, [1.6, 4.8, 8.0, 11.2, 14.2], 1.5, 0.5)
	# Roof windows and flues.
	for at: Vector2 in [Vector2(4.4, 3.2), Vector2(7.0, 3.4), Vector2(3.4, 6.2)]:
		_mh_box(M13_O + M13_A * at.x + M13_B * at.y, M13_A, Vector2(0.45, 0.7), 19.6, 20.9, Color("#aab1b6"), MH_GLASS)
	for row: Array in [[Vector2(5.4, 11.6), 1.2, 18.4, 21.2], [Vector2(16.0, 11.4), 0.9, 17.4, 18.9], [Vector2(25.0, 11.8), 1.1, 17.4, 19.0],
			[Vector2(35.6, 10.0), 0.8, 16.6, 18.2]]:
		var at: Vector2 = row[0]
		_mh_box(M13_O + M13_A * at.x + M13_B * at.y, M13_A, Vector2(row[1], 0.5), row[2], row[3], MH_WHITE.darkened(0.12), M13_SHEET)


# --- Mokotowska 15: beige stone, five floors, a flat grey roof behind a white kerb ---

func _build_mokotowska_15(_site: Dictionary) -> void:
	_g = _ground_under(M15)
	var g := _g
	_mh_flat(M15, -0.8, M15_TOP, M15_WALL, Color("#83888d"), MH_WHITE)
	_mh_flat(M15_LINK, -0.8, 14.8, Color("#e6d9b6"), Color("#83888d"), MH_WHITE)
	kit_cornice_ring(kit_ccw(M15), g + M15_TOP - 1.0, MH_WHITE, 0.3, 0.35)
	_collide(M15)
	_collide(M15_LINK)
	# Mokotowska: arched openings in a coursed ground floor, paired windows between flat piers.
	var width := _mh_front(M15, 1)
	kit_flat(7.0)
	_kquad(0.0, width, g - 0.5, g + 4.2, 0.05, M15_WALL.darkened(0.1))
	kit_ledge(0.0, width, g + 4.2, 0.22, MH_WHITE, 0.16)
	var cols := _spread(0.5, width - 0.5, 8)
	# The stone's courses, on the piers between the openings.
	for k in cols.size() + 1:
		var from: float = 0.0 if k == 0 else cols[k - 1] + 1.4
		var to: float = width if k == cols.size() else cols[k] - 1.4
		for y: float in [0.9, 1.75, 2.6, 3.45]:
			_kquad(from, to, g + y, g + y + 0.07, 0.08, M15_WALL.darkened(0.28))
	kit_face(0.05)
	for k in cols.size():
		var u: float = cols[k]
		if k % 2 == 0:
			kit_display_window(u, g + 0.5, g + 3.3, 1.05, Color("#33383a"), Color("#8a7f6c"), true)
		else:
			kit_gateway(u, g + 0.1, 2.3, 0.95, MH_WHITE.darkened(0.08))
	kit_face(0.0)
	for k in 9:
		kit_pilaster(clampf(0.5 + (width - 1.0) * k / 8.0, 0.35, width - 0.35), g + 4.6, g + 15.6, M15_WALL.lightened(0.18), 0.5, 0.12)
	for k in 4:
		for u: float in cols:
			for off: float in [-0.62, 0.62]:
				kit_casement(u + off, g + 5.2 + 2.95 * k, 1.75, 0.46, MH_WHITE, MH_GLASS, Bars.NONE)
	_zbh_rows(M15, 0, 2, [1.6, 5.2, 8.15, 11.1, 14.05], 1.6, 0.55)
	_zbh_rows(M15, 3, 9, [1.6, 5.2, 8.15, 11.1, 14.05], 1.6, 0.6)
	_zbh_rows(M15_LINK, 0, 1, [1.6, 5.2, 8.15, 11.1], 1.6, 0.6)
	_zbh_rows(M15_LINK, 2, 1, [1.6, 5.2, 8.15, 11.1], 1.6, 0.6)
	# The roof's wind wall, stair heads and flues.
	var along := (M15[2] - M15[1]).normalized()
	var across := Vector2(-along.y, along.x)
	var top := M15_TOP - 0.5
	_mh_box(Vector2(-463.9, 1632.0), across, Vector2(3.6, 0.16), top, top + 0.8, MH_WHITE, MH_WHITE)
	for row: Array in [[Vector2(-460.8, 1621.8), 1.6, 0.9, 0.5], [Vector2(-456.0, 1622.0), 0.8, 0.8, 0.9], [Vector2(-462.7, 1625.4), 0.9, 0.7, 1.0],
			[Vector2(-458.6, 1626.4), 0.7, 0.5, 0.8], [Vector2(-464.4, 1629.4), 1.1, 0.6, 1.0], [Vector2(-459.4, 1631.4), 1.2, 0.5, 0.9],
			[Vector2(-463.4, 1637.0), 1.9, 1.1, 0.5], [Vector2(-466.4, 1640.4), 0.9, 0.6, 1.0], [Vector2(-469.4, 1634.6), 1.1, 0.5, 0.9]]:
		_mh_box(row[0], along, Vector2(row[1], row[2]), top, top + float(row[3]), Color("#b7bbbd"), Color("#8f959a"))


# --- Mokotowska 15A: a white block of flats, its set-back top floor under pinkish felt ---

func _build_mokotowska_15a(_site: Dictionary) -> void:
	_g = _ground_under(M15A)
	var g := _g
	_mh_flat(M15A, -0.8, M15A_LOW + 0.9, M15A_WALL, Color("#6d6a6a"), MH_WHITE)
	_mh_flat(M15A_TOP_RING, M15A_LOW + 0.2, M15A_TOP, MH_WHITE, M15A_FELT, MH_WHITE)
	_collide(M15A)
	var ring := kit_ccw(M15A)
	# The south wall over Jaworzyńska 4: bare plaster with a column of windows and the loggias' dark bays.
	var width := _zbh_edge(ring, M15A[6], M15A[7])
	for k in 6:
		var y := g + 1.6 + 3.1 * k
		kit_casement(width - 1.4 if _local(M15A[7]).x > width * 0.5 else 1.4, y, 1.5, 0.55, MH_WHITE, MH_GLASS, Bars.NONE)
	# West, north and east: five even floors with loggias.
	for side: Array in [[7, 0, 5], [0, 1, 6], [3, 4, 4]]:
		width = _zbh_edge(ring, M15A[side[0]], M15A[side[1]])
		kit_flat(6.4)
		var cols := _spread(0.8, width - 0.8, side[2])
		for k in cols.size():
			var u: float = cols[k]
			if k % 3 == 1:
				_kquad(u - 1.15, u + 1.15, g + 3.2, g + M15A_LOW - 0.3, 0.03, Color("#6a6c70"))
				for f in 6:
					_kbox(u - 1.2, u + 1.2, 0.0, 0.5, g + 3.1 + 3.0 * f, g + 4.1 + 3.0 * f, MH_WHITE)
			else:
				kit_casements([u], [g + 1.4, g + 4.4, g + 7.4, g + 10.4, g + 13.4, g + 16.4], 1.6, 0.7, MH_WHITE, MH_GLASS, Bars.MULLION, false)
	# The top floor: a glazed west side on its terrace, grey louvred boxes on the south wall.
	var top_ring := kit_ccw(M15A_TOP_RING)
	width = _zbh_edge(top_ring, M15A_TOP_RING[7], M15A_TOP_RING[0])
	kit_ribbon(0.5, width - 0.5, g + M15A_LOW + 0.7, 2.2, 1.5, Color("#5d6064"), MH_GLASS)
	width = _zbh_edge(top_ring, M15A_TOP_RING[6], M15A_TOP_RING[7])
	for u: float in [width * 0.12, width * 0.6]:
		_kbox(u, u + width * 0.17, 0.0, 0.6, g + M15A_LOW + 0.3, g + M15A_TOP - 0.2, Color("#8f9091"))
		for k in 6:
			_kquad(u + width * 0.17 * (k + 0.3) / 6.0, u + width * 0.17 * (k + 0.6) / 6.0, g + M15A_LOW + 1.0, g + M15A_TOP - 0.3, 0.64, Color("#6f7072"))
	var along := (M15A[7] - M15A[6]).normalized()
	for row: Array in [[Vector2(-509.6, 1619.8), 1.6, 1.1, 1.3], [Vector2(-505.0, 1619.4), 0.5, 0.5, 0.8], [Vector2(-507.6, 1628.0), 1.6, 1.0, 0.6],
			[Vector2(-508.2, 1624.6), 0.5, 0.5, 0.7], [Vector2(-504.2, 1630.2), 0.45, 0.45, 0.9], [Vector2(-511.7, 1625.8), 0.5, 0.5, 0.9],
			[Vector2(-512.6, 1629.4), 0.6, 0.5, 1.0]]:
		_mh_box(row[0], along, Vector2(row[1], row[2]), M15A_TOP - 0.5, M15A_TOP + float(row[3]), MH_WHITE, Color("#c8ccce"))


## Puts the kit on the wall of `ring` between two of its corners. Returns the wall's width.
func _zbh_edge(ring: PackedVector2Array, a: Vector2, b: Vector2) -> float:
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("flats_warm")
	kit_face(0.0)
	return width
