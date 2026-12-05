extends "res://scripts/landmarks/centre.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the Old Town and the Royal
## Route's north end: the Castle and Plac Zamkowy, the Rynek, the Barbican, the hotels, Krakowskie
## Przedmieście, Plac Bankowy, Plac Teatralny, Plac Krasińskich. Moved as it was from the one big
## file. landmarks.gd is the class the game makes; every file of game/scripts/landmarks/ is one link
## of its base chain (facade_kit.gd, common.gd, then the areas in the order of landmarks.gd's
## `extends` chain), so code here may use this file, common.gd and the facade kit, never another
## area: a helper two areas need goes to common.gd.


# --- the low-rise landmarks (the landmarks loop) -----------------------------------------------

const ZAMEK_STONE := Color("#e2d8c4")


# --- Kolumna Zygmunta (the landmarks loop, Old Town) ---------------------------------------------

## Sigismund's Column on Plac Zamkowy (1644, rebuilt 1949): OpenStreetMap maps it in a dozen
## tiny 3D parts the builder drops as specks, so the square had a dark cube. Built here: the
## stepped granite base, the pedestal, the 12 m shaft, the capital and the king in bronze with
## his cross raised and his sabre. A circle zone round it; the same on both city paths.
const ZYGMUNT := Vector2(-724.2, -1465.4)
const ZYGMUNT_GRANITE := Color("#a39e96")  # steps (photo report zygmunt.md)
const ZYGMUNT_STONE := Color("#9a9186")  # the shaft, grey-brown granite
const ZYGMUNT_PLINTH := Color("#77746f")  # the pedestal, dark grey granite
const ZYGMUNT_CAPITAL := Color("#4a443a")
const ZYGMUNT_BRONZE := Color("#4f4a40")
func _find_zygmunt() -> void:
	_add_site("zygmunt", [_circle(ZYGMUNT, 4.0, 16)])


func _build_zygmunt(_site: Dictionary) -> void:
	var c := ZYGMUNT
	_g = _ground_under(_circle(c, 3.4, 8))
	var g := _g
	var none := Color(0, 0, 0, 0)
	# Four broad low granite steps, the dark granite pedestal with bronze plaques, then the shaft
	# with its bronze ring and Corinthian capital and the square abacus (photo report zygmunt.md).
	for k in 4:
		_prism(_circle(c, 3.8 - k * 0.45, 8), g - 0.4 + k * 0.15, g + 0.15 + k * 0.15, ZYGMUNT_GRANITE, ZYGMUNT_GRANITE, M_STONE, M_STONE)
	_prism(_circle(c, 1.9, 4), g + 0.3, g + 1.5, ZYGMUNT_PLINTH.darkened(0.12), none, M_STONE)
	_prism(_circle(c, 1.5, 4), g + 1.5, g + 4.6, ZYGMUNT_PLINTH, none, M_STONE)
	_prism(_circle(c, 1.58, 4), g + 4.0, g + 4.6, ZYGMUNT_BRONZE, none, M_STONE)  # the bronze inscription band
	_prism(_circle(c, 1.7, 4), g + 4.6, g + 5.0, ZYGMUNT_PLINTH, ZYGMUNT_PLINTH.lightened(0.05), M_STONE, M_STONE)
	# The shaft, tapering a little, over a bronze sculpted ring; then the capital and the abacus.
	_mode = M_STONE
	_prism(_circle(c, 0.8, 8), g + 5.0, g + 6.0, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	_frustum(_circle(c, 0.6, 16), g + 6.0, _circle(c, 0.45, 16), g + 16.2, ZYGMUNT_STONE)
	_frustum(_circle(c, 0.5, 12), g + 16.2, _circle(c, 0.85, 12), g + 17.8, ZYGMUNT_CAPITAL)
	_prism(_circle(c, 0.95, 4), g + 17.8, g + 18.6, ZYGMUNT_STONE, ZYGMUNT_STONE, M_STONE, M_STONE)
	# The king (facing south, down Krakowskie Przedmieście): robe, body, head; the cross held
	# high in his left hand, the sabre in his right.
	_prism(_circle(c, 0.42, 8), g + 18.6, g + 19.9, ZYGMUNT_BRONZE, none, M_STONE)
	_prism(_circle(c, 0.3, 8), g + 19.9, g + 20.9, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	_prism(_circle(c, 0.16, 6), g + 20.9, g + 21.3, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	var hand := c + Vector2(0.38, 0.05)
	_prism(_circle(hand, 0.07, 4), g + 20.2, g + 22.9, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	var bar := PackedVector2Array([hand + Vector2(-0.36, -0.05), hand + Vector2(0.36, -0.05), hand + Vector2(0.36, 0.05), hand + Vector2(-0.36, 0.05)])
	_prism(bar, g + 22.25, g + 22.39, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	var sabre := PackedVector2Array([c + Vector2(-0.34, 0.1), c + Vector2(-0.3, 0.1), c + Vector2(-0.3, 0.95), c + Vector2(-0.34, 0.95)])
	_prism(sabre, g + 19.55, g + 19.65, ZYGMUNT_BRONZE, ZYGMUNT_BRONZE, M_STONE, M_STONE)
	_collide(_circle(c, 3.4, 8))


# --- Rynek Starego Miasta and its Syrenka (F, 2026-11-01) -------------------------------------

## The Old Town Market Square (about 90 x 73 m, rebuilt from rubble after the war) and the
## mermaid in its fountain. The houses round it are the map's (LoD2 on the Mac, the historic
## tenement dress of `map_builder._tenement_facades` and `OldTownRoofs`); this adds what the map
## lacks (docs/landmarks/specs/rynek.md): the cobbled paving (a border band, a field, a pale disc
## round the fountain, laid round the mapped footways), the café gardens along all four sides
## (58 umbrellas with a table and two chairs each, one colour per restaurant), and the fountain:
## a stone rim wall round the mapped pond, an octagonal pedestal and the Syrenka in bronze with
## her raised sword and round shield. Two sites: `rynek` (paving and gardens, one card) and
## `syrenka` (the statue, its own card, built later so its picking cells win).
## The square's corners are the open area's edge lines 7 m off the facades (found from the
## OSM outlines: the flood fill of what is more than 7 m from a building), the umbrellas stand
## on those lines where a facade is within 5-10 m (not in the street mouths).
const RYNEK_QUAD := [Vector2(-854.2, -1756.1), Vector2(-811.2, -1796.6), Vector2(-758.2, -1735.9), Vector2(-799.7, -1695.4)]

## Paving: how far past the 7 m line it reaches (so it stops 6.5 m off the facades, inside the
## mapped footways' 5 m strip), the border band's width, and the disc round the fountain.
const RYNEK_REACH := 0.5
const RYNEK_BAND := 1.3
const RYNEK_DISC := 11.0
## The trailer pass (F, 2026-11-08, Mapillary photos in refs/oldtown_rynek_*): the square is
## blue-grey granite setts, not sand, with pale granite bands in rings round the fountain (F's
## drone photo E05); the cafe gardens are mostly cream umbrellas inside low dark fences.
const RYNEK_FIELD := Color("#9d9b95")
const RYNEK_BORDER := Color("#86847f")
const RYNEK_LIGHT := Color("#b9b5ab")
const RYNEK_PATH := Color("#c6c2b8")
const RYNEK_PATH_W := 0.8
const RYNEK_RINGS := [17.0, 25.0, 33.0]

const RYNEK_RIM := Color("#ddd5c1")
const RYNEK_STONE := Color("#cfc8b5")

## One restaurant's umbrellas share a colour: runs of this many along a side.
const RYNEK_RUN := 5
const RYNEK_CANOPY := [Color("#efe8d6"), Color("#f3efe6"), Color("#2f5e45"), Color("#e6dcc2"), Color("#8c2f36"),
		Color("#f0eadb"), Color("#ddd2b6"), Color("#efe3c0"), Color("#f2eee4")]
## x, z, yaw (the side's direction), side: the umbrellas' places.
const RYNEK_UMBRELLAS := [
	-851.1, -1759, 2.33, 0, -847.7, -1762.2, 2.33, 0, -844.4, -1765.3, 2.33, 0,
	-841, -1768.5, 2.33, 0, -837.7, -1771.6, 2.33, 0, -834.3, -1774.8, 2.33, 0,
	-831, -1777.9, 2.33, 0, -827.6, -1781.1, 2.33, 0, -824.3, -1784.2, 2.33, 0,
	-821, -1787.4, 2.33, 0, -817.6, -1790.6, 2.33, 0, -814.3, -1793.7, 2.33, 0,
	-808.9, -1794, 0.72, 1, -805.8, -1790.5, 0.72, 1, -802.8, -1787.1, 0.72, 1,
	-799.8, -1783.6, 0.72, 1, -796.8, -1780.1, 0.72, 1, -793.7, -1776.7, 0.72, 1,
	-790.7, -1773.2, 0.72, 1, -787.7, -1769.7, 0.72, 1, -784.7, -1766.3, 0.72, 1,
	-781.6, -1762.8, 0.72, 1, -778.6, -1759.4, 0.72, 1, -775.6, -1755.9, 0.72, 1,
	-772.6, -1752.4, 0.72, 1, -769.5, -1749, 0.72, 1, -766.5, -1745.5, 0.72, 1,
	-763.5, -1742, 0.72, 1, -760.5, -1738.6, 0.72, 1, -760.8, -1733.3, -0.8, 2,
	-764.1, -1730.1, -0.8, 2, -767.4, -1726.9, -0.8, 2, -770.7, -1723.7, -0.8, 2,
	-774, -1720.5, -0.8, 2, -777.3, -1717.3, -0.8, 2, -780.6, -1714.1, -0.8, 2,
	-783.9, -1710.9, -0.8, 2, -787.2, -1707.6, -0.8, 2, -790.5, -1704.4, -0.8, 2,
	-793.8, -1701.2, -0.8, 2, -797.1, -1698, -0.8, 2, -802.4, -1698.4, -2.41, 3,
	-805.5, -1701.8, -2.41, 3, -808.5, -1705.2, -2.41, 3, -811.6, -1708.6, -2.41, 3,
	-814.7, -1712, -2.41, 3, -817.7, -1715.5, -2.41, 3, -820.8, -1718.9, -2.41, 3,
	-823.9, -1722.3, -2.41, 3, -827, -1725.7, -2.41, 3, -830, -1729.2, -2.41, 3,
	-833.1, -1732.6, -2.41, 3, -836.2, -1736, -2.41, 3, -839.3, -1739.4, -2.41, 3,
	-842.3, -1742.9, -2.41, 3, -845.4, -1746.3, -2.41, 3, -848.5, -1749.7, -2.41, 3,
	-851.5, -1753.1, -2.41, 3
]
## The fountain's rim wall: outer and inner radius, height over the ground.
const SYRENKA_RIM_OUT := 4.5
const SYRENKA_RIM_IN := 3.9
const SYRENKA_RIM_H := 0.5


func _find_rynek() -> void:
	_add_site("rynek", [_rynek_paving()])
	_add_site("syrenka", [_circle(RYNEK_FOUNTAIN, SYRENKA_RIM_OUT, 16)])


## The paving's outline: the square's quad grown RYNEK_REACH, wound the way `_cap` wants.
func _rynek_paving() -> PackedVector2Array:
	var quad := PackedVector2Array(RYNEK_QUAD)
	var grown := Geometry2D.offset_polygon(quad, RYNEK_REACH, Geometry2D.JOIN_MITER)
	var out: PackedVector2Array = grown[0] if not grown.is_empty() else quad
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


func _build_rynek(site: Dictionary) -> void:
	var poly: PackedVector2Array = site["zone"][0]
	var low := INF
	var high := -INF
	var box := _box_of([poly])
	for k in 36:
		var q := box.position + Vector2((k % 6) / 5.0 * box.size.x, (k / 6) / 5.0 * box.size.y)
		if Geometry2D.is_point_in_polygon(q, poly):
			var h: float = map.terrain_height(q.x, q.y)
			low = minf(low, h)
			high = maxf(high, h)
	if low == INF:
		return
	_g = low
	_no_roof = true
	_mode = M_STONE
	# The paving, over the highest ground in it, as a thick slab (its sides sink into the
	# ground where the square dips): border, field, then the pale disc round the fountain. The
	# mapped pond and its rim stay open.
	var top := high + 0.03
	var hole := _circle(RYNEK_FOUNTAIN, SYRENKA_RIM_OUT + 0.3, 16)
	_prism(poly, low - 0.3, top, RYNEK_BORDER, RYNEK_BORDER, M_STONE, M_STONE)
	var inner := Geometry2D.offset_polygon(poly, -RYNEK_BAND, Geometry2D.JOIN_MITER)
	if not inner.is_empty():
		_cap_holes(inner[0], [hole], top + 0.015, RYNEK_FIELD)
	_cap(_circle(RYNEK_FOUNTAIN, RYNEK_DISC + 0.5, 28), top + 0.03, RYNEK_BORDER)
	_cap_holes(_circle(RYNEK_FOUNTAIN, RYNEK_DISC, 28), [hole], top + 0.045, RYNEK_LIGHT)
	# The pale granite bands in the setts (F's drone photo E05): rings round the fountain, each
	# drawn in short pieces, a piece left out where it would leave the field.
	var field: PackedVector2Array = inner[0] if not inner.is_empty() else poly
	for r: float in RYNEK_RINGS:
		var pieces := 72
		for k in pieces:
			var t0 := TAU * k / pieces
			var t1 := TAU * (k + 1) / pieces
			var d0 := Vector2(cos(t0), sin(t0))
			var d1 := Vector2(cos(t1), sin(t1))
			var mid := RYNEK_FOUNTAIN + (d0 + d1) * 0.5 * r
			if not Geometry2D.is_point_in_polygon(mid, field):
				continue
			var w := RYNEK_PATH_W * 0.5
			var piece := PackedVector2Array([RYNEK_FOUNTAIN + d0 * (r - w), RYNEK_FOUNTAIN + d1 * (r - w),
					RYNEK_FOUNTAIN + d1 * (r + w), RYNEK_FOUNTAIN + d0 * (r + w)])
			if Geometry2D.is_polygon_clockwise(piece):
				piece.reverse()
			_cap(piece, top + 0.025, RYNEK_PATH)
	# The café gardens: the umbrellas on their lines, a colour to each run, a low fence on the
	# square's side of each run with a gap at the run's start (the garden's way in).
	var u := RYNEK_UMBRELLAS
	var run := 0
	var last_side := -1
	for k in range(0, u.size(), 4):
		var side := int(u[k + 3])
		if side != last_side:
			last_side = side
			run = 0
		var col: Color = RYNEK_CANOPY[(side * 3 + run / RYNEK_RUN) % RYNEK_CANOPY.size()]
		var gate := run % RYNEK_RUN == 0
		run += 1
		_umbrella(Vector2(u[k], u[k + 1]), float(u[k + 2]), top, col, not gate)
	_no_roof = false


func _build_syrenka(_site: Dictionary) -> void:
	var c := RYNEK_FOUNTAIN
	_g = map.terrain_height(c.x, c.y)
	var g := _g
	_mode = M_STONE
	# The rim: a low stone wall round the pond (so a car meets a wall, not the water), its top
	# an annulus, then the pedestal in the middle on a round footing.
	var outer := _circle(c, SYRENKA_RIM_OUT, 16)
	var inner := _circle(c, SYRENKA_RIM_IN, 16)
	for k in outer.size():
		var k1 := (k + 1) % outer.size()
		_wall(outer[k], outer[k1], g - 0.3, g + SYRENKA_RIM_H, (outer[k] + outer[k1]) * 0.5 - c, RYNEK_STONE)
		_wall(inner[k1], inner[k], g - 0.3, g + SYRENKA_RIM_H, c - (inner[k] + inner[k1]) * 0.5, RYNEK_STONE.darkened(0.08))
	_cap_holes(outer, [inner], g + SYRENKA_RIM_H, RYNEK_RIM)
	var stone := RYNEK_STONE
	_prism(_circle(c, 1.9, 8), g - 0.3, g + 0.35, stone.darkened(0.06), stone, M_STONE, M_STONE)
	_prism(_circle(c, 1.45, 8), g + 0.35, g + 0.6, stone, RYNEK_STONE_HI, M_STONE, M_STONE)
	_prism(_circle(c, 1.05, 8), g + 0.6, g + 2.4, stone.darkened(0.04), stone, M_STONE, M_STONE)
	_prism(_circle(c, 1.3, 8), g + 2.4, g + 2.6, RYNEK_STONE_HI, RYNEK_STONE_HI.lightened(0.05), M_STONE, M_STONE)
	_frustum(_circle(c, 0.95, 8), g + 2.6, _circle(c, 0.5, 8), g + 2.95, RYNEK_BRONZE_SHADE, RYNEK_BRONZE_SHADE)
	_o = c
	_a = Vector2(0.0, 1.0)
	_b = Vector2(-_a.y, _a.x)
	_syrenka_figure(g + 2.95)
	_collide(outer)


# --- Plac Zamkowy for the trailer (F, 2026-11-10) ----------------------------------------------

## The square round Sigismund's Column, for the Old Town take of the beta trailer (photos F sent:
## the column's raised granite plaza with its two curved flights of steps, the cafe gardens
## under cream umbrellas along the houses, the setts crowded with tourists). The column itself is
## `zygmunt` above. This adds the plaza (a low granite fan round the column from the north-east,
## round the east and south, to the south-west) with three treads down to the setts all along its
## curved edge, and two cafe gardens (the north houses' one, and the one at Kamienica Johna's
## front). The tourists and the pigeons are `plac_zamkowy_life.gd`.
const ZAMKOWY_ZONE := [Vector2(-738.0, -1530.0), Vector2(-684.0, -1530.0), Vector2(-684.0, -1433.0), Vector2(-738.0, -1433.0)]
## The plaza: radius to the first tread, the arc's two ends (degrees, 0 east, 90 south), the tread
## width and the risers' height; the plaza's top is 0.36 over the setts (the column's
## own steps top out at 0.15, 0.30, 0.45 and 0.60, so no top is coplanar with theirs).
const ZAMKOWY_R := 10.0
const ZAMKOWY_FROM := -65.0
const ZAMKOWY_TO := 150.0
const ZAMKOWY_TREAD := 0.66
## Treads down from the plaza: its top is (this + 1) risers over the setts.
const ZAMKOWY_TREADS := 3
const ZAMKOWY_RISER := 0.09
const ZAMKOWY_GRANITE := Color("#b3aea4")
const ZAMKOWY_GRANITE_DARK := Color("#9c978e")
## The cafe gardens: [x, z, yaw] of each set. The north garden runs along the footway under
## the north houses, the south one along Kamienica Johna's north front.
const ZAMKOWY_SETS := [
	-735.6, -1508.4, 0.97, -733.4, -1512.0, 0.97, -731.2, -1515.6, 0.97, -729.0, -1519.2, 0.97,
	-726.8, -1522.8, 0.97, -730.6, -1506.4, 0.97, -728.4, -1510.0, 0.97, -726.2, -1513.6, 0.97,
	-740.0, -1441.6, 0.0, -736.0, -1441.6, 0.0, -732.0, -1441.6, 0.0, -728.0, -1441.8, 0.0
]


func _find_zamkowy() -> void:
	_add_site("zamkowy", [PackedVector2Array(ZAMKOWY_ZONE)])
	# the oak in its bench: a big spreading crown, 14 m tall and 12 m across (F's photo)
	tree_set.append([ZAMKOWY_OAK, 4.0, 14.5, 6.0, 5])  # 5: TreeKind.OAK


## A ring sector round the column between two radii and two angles (degrees), wound for `_cap`.
func _zamkowy_ring(r0: float, r1: float, d0: float, d1: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := maxi(4, ceili((d1 - d0) / 6.0))
	for k in n + 1:
		out.append(ZYGMUNT + Vector2.from_angle(deg_to_rad(d0 + (d1 - d0) * k / n)) * r1)
	if r0 <= 0.01:
		out.append(ZYGMUNT)
	else:
		for k in range(n, -1, -1):
			out.append(ZYGMUNT + Vector2.from_angle(deg_to_rad(d0 + (d1 - d0) * k / n)) * r0)
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


## The lowest and highest ground under the plaza and its treads (x, y of the result), INF, -INF
## when the terrain is not there.
static func zamkowy_span(m: Object) -> Vector2:
	var low := INF
	var high := -INF
	for r: float in [4.0, ZAMKOWY_R, ZAMKOWY_R + ZAMKOWY_TREADS * ZAMKOWY_TREAD]:
		for d in range(int(ZAMKOWY_FROM), int(ZAMKOWY_TO) + 1, 15):
			var q := ZYGMUNT + Vector2.from_angle(deg_to_rad(float(d))) * r
			var h: float = m.terrain_height(q.x, q.y)
			low = minf(low, h)
			high = maxf(high, h)
	return Vector2(low, high)


## True when p lies on the plaza or its treads (the people and the pigeons use this to stand on them).
static func zamkowy_on(p: Vector2) -> bool:
	var d := p - ZYGMUNT
	if d.length() > ZAMKOWY_R + ZAMKOWY_TREADS * ZAMKOWY_TREAD:
		return false
	var a := rad_to_deg(d.angle())
	return a >= ZAMKOWY_FROM and a <= ZAMKOWY_TO


## The floor at p: the plaza's top or tread when p is on it (`high` from `zamkowy_span`), else
## the ground.
static func zamkowy_floor(m: Object, p: Vector2, high: float) -> float:
	var g: float = m.ground_height(p.x, p.y)
	if not zamkowy_on(p):
		return g
	var r := p.distance_to(ZYGMUNT)
	var k := ZAMKOWY_TREADS + 1
	if r > ZAMKOWY_R:
		k = maxi(0, ZAMKOWY_TREADS - int((r - ZAMKOWY_R) / ZAMKOWY_TREAD))
	return maxf(g, high + k * ZAMKOWY_RISER)


func _build_zamkowy(_site: Dictionary) -> void:
	_mode = M_STONE
	_no_roof = true
	# The plaza and its three treads, over the highest ground they cover (their sides sink into
	# the ground where the setts dip), like the Rynek's slab.
	var span := zamkowy_span(map)
	var low: float = span.x
	var high: float = span.y
	if low == INF:
		_no_roof = false
		return
	var y := high
	var plaza := _zamkowy_ring(0.0, ZAMKOWY_R, ZAMKOWY_FROM, ZAMKOWY_TO)
	_prism(plaza, low - 0.3, y + (ZAMKOWY_TREADS + 1) * ZAMKOWY_RISER, ZAMKOWY_GRANITE_DARK, ZAMKOWY_GRANITE, M_STONE, M_STONE)
	var r := ZAMKOWY_R
	for k in ZAMKOWY_TREADS:
		var ring := _zamkowy_ring(r, r + ZAMKOWY_TREAD, ZAMKOWY_FROM, ZAMKOWY_TO)
		_prism(ring, low - 0.3, y + (ZAMKOWY_TREADS - k) * ZAMKOWY_RISER, ZAMKOWY_GRANITE_DARK, ZAMKOWY_GRANITE.lightened(0.04 * (k + 1)), M_STONE, M_STONE)
		r += ZAMKOWY_TREAD
	# The cars stop at the plaza's edge (as they do at the real steps).
	_collide(_zamkowy_ring(0.0, r, ZAMKOWY_FROM, ZAMKOWY_TO))
	# The cafe gardens: cream umbrellas with a red one now and then, four chairs to a table.
	var u := ZAMKOWY_SETS
	var canopy: Array[Color] = [Color("#efe8d6"), Color("#f3efe6"), Color("#efe8d6"), Color("#8c2f36"), Color("#f0eadb")]
	for k in range(0, u.size(), 3):
		var p := Vector2(u[k], u[k + 1])
		var gy: float = map.terrain_height(p.x, p.y)
		_umbrella(p, float(u[k + 2]), gy, canopy[(k / 3) % canopy.size()])
		for v: float in [-0.8, 0.8]:
			_lbox(v, 0.0, 0.2, 0.2, gy, gy + 0.45, RYNEK_CHAIR, M_STONE)
	_zamkowy_oak()
	_no_roof = false


## The oak by the castle's west wing (F's photo, 2026-11-26): it stands in a round bench of
## granite blocks in two tiers, about 7.4 m across: a low step for the feet (0.42 m) and the seat
## ring (0.88 m) people sit on all round, each tier of 24 blocks in slightly different browns
## with a dark joint between them, a rounded coping on the seat, the soil on top behind an iron
## railing. F's second look (2026-11-26, "the laweczki near the tree"): the flat grey rings read as
## a fountain basin, not a bench. The tree itself is the laser scan's, made big by `tree_set`.
const ZAMKOWY_OAK := Vector2(-682.4, -1552.2)
const ZAMKOWY_BENCH := Color("#8f8170")   # the photo's warm grey-brown granite
const ZAMKOWY_JOINT := Color("#4f463d")
const ZAMKOWY_BLOCKS := 24
func _zamkowy_oak() -> void:
	var c := ZAMKOWY_OAK
	var g: float = map.terrain_height(c.x, c.y)
	# [inner r, outer r, foot, top] of the step and the seat
	for tier: Array in [[3.05, 3.75, g - 0.4, g + 0.42], [2.55, 3.15, g + 0.42, g + 0.88]]:
		var r0: float = tier[0]
		var r1: float = tier[1]
		var y0: float = tier[2]
		var y1: float = tier[3]
		for k in ZAMKOWY_BLOCKS:
			var t0 := TAU * float(k) / ZAMKOWY_BLOCKS + 0.012
			var t1 := TAU * float(k + 1) / ZAMKOWY_BLOCKS - 0.012
			var shade := ZAMKOWY_BENCH.darkened(0.07) if k % 3 == 0 else (ZAMKOWY_BENCH.lightened(0.05) if k % 3 == 1 else ZAMKOWY_BENCH)
			var blk := PackedVector2Array([c + Vector2(cos(t0), sin(t0)) * r0, c + Vector2(cos(t1), sin(t1)) * r0,
					c + Vector2(cos(t1), sin(t1)) * r1, c + Vector2(cos(t0), sin(t0)) * r1])
			if Geometry2D.is_polygon_clockwise(blk):
				blk.reverse()
			_prism(blk, y0, y1, shade.darkened(0.1), shade.lightened(0.06), M_STONE, M_STONE)
		# the joints: one dark ring just inside the blocks shows through the 2.4 cm gaps
		_prism(_circle(c, r1 - 0.06, ZAMKOWY_BLOCKS), y0, y1 - 0.02, ZAMKOWY_JOINT, Color(0, 0, 0, 0), M_STONE, M_STONE)
	# the seat's coping, a little proud of the seat ring
	_frustum(_circle(c, 3.2, ZAMKOWY_BLOCKS), g + 0.88, _circle(c, 3.12, ZAMKOWY_BLOCKS), g + 0.95,
			ZAMKOWY_BENCH.lightened(0.08))
	_prism(_circle(c, 2.55, 18), g + 0.88, g + 1.02, ZAMKOWY_BENCH.darkened(0.04), Color("#4a3b2c"), M_STONE, M_STONE)
	# the railing: posts round the soil, a top rail and a middle one
	var posts := _circle(c, 2.65, 16)
	for k in posts.size():
		var p := posts[k]
		var q := posts[(k + 1) % posts.size()]
		_prism(_square(p, 0.04), g + 0.95, g + 1.78, ANNA_IRON, ANNA_IRON, M_STONE, M_STONE)
		var d := (q - p).normalized()
		var n := Vector2(-d.y, d.x) * 0.03
		for y: float in [g + 1.3, g + 1.72]:
			_prism(PackedVector2Array([p - n, q - n, q + n, p + n]), y, y + 0.06, ANNA_IRON, ANNA_IRON, M_STONE, M_STONE)
	_collide(_circle(c, 3.75, 12))


## The Mansjonaria (Plac Zamkowy at Świętojańska, the house by the oak), modelled whole (F,
## 2026-11-26: "fix this building and roof"; it was street block 101331240's fronts on LoD2's
## mass, which read its ground-floor buttresses as walls leaning out the whole height). From F's
## oak photo and the Google 3D views (refs/mansjonaria, reference only): a three-storey house of
## pale yellow-grey plaster, the square front's ground floor held by three big sloped buttresses
## (and a fourth at the north corner), a red-brick arched door between the south ones, windows
## in dark stone surrounds (pedimented on the first floor), a band over the buttresses, a cream cornice and a steep red tile hip
## roof with dormers and white chimneys. Frame: from the square front's north corner (by
## Świętojańska) to its south corner (by the castle), u south along it (15.2 m), +v out to the
## square. Spec docs/landmarks/specs/mansjonaria.md.
const MJ_N := Vector2(-689.81, -1564.41)
const MJ_S := Vector2(-679.35, -1575.45)
const MJ_WALL := Color("#dccf9f")
const MJ_BUTTRESS := Color("#c9bb8c")   # a shade darker than the wall (F's photo)
const MJ_TRIM := Color("#e8dfc2")
const MJ_STONE := Color("#77736a")   # the window surrounds, dark stone
const MJ_GLASS := Color("#353a3c")
const MJ_BRICK := Color("#9a4b38")
const MJ_TILE := Color("#b0583d")
const MJ_ZINC := Color("#868b8b")   # the dormers' sheet-metal cheeks and fronts (3D views)
const MJ_EAVE := 12.4
const MJ_RISE := 6.2
## The plan (u, v) of the mass without its buttresses, round from the square front's north corner.
const MJ_RING := [[0.0, 0.0], [15.2, 0.0], [15.21, -0.21], [15.55, -7.84], [15.78, -13.71], [16.01, -17.1],
		[12.27, -17.13], [0.59, -16.8], [0.12, -4.65], [0.06, -2.53]]
## The buttresses on the square front: [u0, u1], all 1.48 m deep at the foot.
const MJ_BUTTRESSES := [[0.1, 2.08], [4.15, 7.23], [8.3, 11.2]]


func _find_mansjonaria() -> void:
	var outline := _landmark("Mansjonaria")
	if outline.size() < 3:
		return
	_add_site("mansjonaria", [outline])


func _build_mansjonaria(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var length := kit_front(MJ_S, MJ_N)
	# kit_front's +v is left of S->N, out to the square; u from the south corner. Re-base on the
	# north corner so u runs south (the plan above).
	_o = MJ_N
	_a = (MJ_S - MJ_N).normalized()
	_b = Vector2(-_a.y, _a.x)
	if _b.dot(Vector2(0.726, 0.688)) < 0.0:
		_b = -_b
	var mid := _w(length * 0.5, 2.0)
	_g = map.terrain_height(mid.x, mid.y)
	var g := _g
	var eave := g + MJ_EAVE
	_mode = M_STONE
	var ring := PackedVector2Array()
	for q: Array in MJ_RING:
		ring.append(_w(float(q[0]), float(q[1])))
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	var foot := _ground_under(outline) - 0.6
	_prism(ring, foot, eave, MJ_WALL, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_prism(_ring_out(ring, 0.06), foot, g + 0.55, MJ_STONE.lightened(0.25), MJ_STONE.lightened(0.25), M_STONE, M_STONE)
	kit_cornice_ring(ring, eave, MJ_TRIM, 0.35, 0.4)
	kit_ledge_ring(ring, g + 4.55, 0.25, MJ_TRIM, 0.1)  # the band over the buttresses
	# the buttresses: sloped from 1.48 m out at the foot to 0.3 m under a stone cap at 4.3 m
	for bt: Array in MJ_BUTTRESSES:
		var u0: float = bt[0]
		var u1: float = bt[1]
		var cu := (u0 + u1) * 0.5
		var hu := (u1 - u0) * 0.5
		_frustum(_rect(cu, 0.85, hu, 1.0), foot, _rect(cu, 0.075, hu - 0.04, 0.225), g + 4.3, MJ_BUTTRESS)
		_lbox(cu, 0.16, hu + 0.04, 0.3, g + 4.3, g + 4.48, MJ_BUTTRESS.darkened(0.08))
		_collide(_rect(cu, 0.85, hu, 1.0))
	# the square front: the brick-arched door and a small window on the ground floor, four axes above
	kit_face(0.0)
	kit_door(13.2, g + 0.1, 3.0, 0.75, MJ_BRICK, MJ_GLASS.darkened(0.2), true)
	kit_window(3.1, g + 1.5, 1.7, Win.FRAMED, MJ_STONE, MJ_GLASS, 0.45)
	for u: float in [3.1, 5.7, 9.75, 13.2]:
		kit_window(u, g + 5.1, 2.1, Win.PEDIMENT, MJ_STONE, MJ_GLASS, 0.55)
		kit_window(u, g + 8.7, 1.85, Win.FRAMED, MJ_STONE, MJ_GLASS, 0.52)
	# the south front (to the castle) and the north one (to Świętojańska): three rows each
	var fronts := [[_w(15.21, -0.21), _w(16.01, -17.1), 4], [_w(0.59, -16.8), _w(0.0, 0.0), 5]]
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	for f: Array in fronts:
		var flen := kit_front(f[0], f[1])
		if _b.dot((f[0] + f[1]) * 0.5 - _centre(ring)) < 0.0:
			_b = -_b
		var n: int = f[2]
		for u in _spread(1.0, flen - 1.0, n):
			kit_window(u, g + 1.5, 1.9, Win.FRAMED, MJ_STONE, MJ_GLASS, 0.5)
			kit_window(u, g + 5.1, 2.1, Win.PEDIMENT, MJ_STONE, MJ_GLASS, 0.55)
			kit_window(u, g + 8.7, 1.85, Win.FRAMED, MJ_STONE, MJ_GLASS, 0.52)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	_face = 0.0
	# the roof: a steep hip over the whole plan (0.3 m over the walls), a short ridge along v
	var base := PackedVector2Array([_w(-0.3, 0.3), _w(15.5, 0.3), _w(16.3, -17.4), _w(0.3, -17.4)])
	var crest := PackedVector2Array([_w(7.5, -7.6), _w(8.3, -7.6), _w(8.3, -9.6), _w(7.5, -9.6)])
	_frustum(base, eave + 0.3, crest, eave + 0.3 + MJ_RISE, MJ_TILE, MJ_TILE.darkened(0.06))
	# dormers: two over the square, two on each side slope; [u, v, out u, out v, slope run]
	for dm: Array in [[5.7, -1.5, 0.0, 1.0, 7.9], [9.75, -1.5, 0.0, 1.0, 7.9], [1.6, -6.0, -1.0, 0.0, 7.7],
			[1.7, -11.5, -1.0, 0.0, 7.7], [14.3, -6.0, 1.0, 0.0, 7.5], [14.5, -11.5, 1.0, 0.0, 7.5]]:
		_mansjonaria_dormer(Vector2(dm[0], dm[1]), Vector2(dm[2], dm[3]), eave + 0.3 + MJ_RISE * 1.5 / float(dm[4]))
	# two white chimneys by the ridge
	for c: Vector2 in [Vector2(5.0, -9.0), Vector2(10.8, -8.0)]:
		_lbox(c.x, c.y, 0.45, 0.35, eave + 2.5, eave + 0.3 + MJ_RISE + 0.8, MJ_TRIM.lightened(0.1))
		_lbox(c.x, c.y, 0.55, 0.45, eave + 0.3 + MJ_RISE + 0.8, eave + 0.3 + MJ_RISE + 1.0, MJ_TRIM)
	_collide(ring)


## A dormer on the Mansjonaria's roof: `at` the front's middle (u, v), `out` the way it faces
## (a unit plan step along u or v), `y` the roof's height at the front: a wide box in grey sheet
## metal (the 3D views: big zinc dormers) with a dark window and a small tile gable roof whose
## ridge runs back into the slope.
func _mansjonaria_dormer(at: Vector2, out: Vector2, y: float) -> void:
	var side := Vector2(-out.y, out.x)
	var back := at - out * 2.0
	var c := (at + back) * 0.5
	var hs := 0.95
	var hd := 1.0
	var hu := absf(side.x) * hs + absf(out.x) * hd
	var hv := absf(side.y) * hs + absf(out.y) * hd
	_lbox(c.x, c.y, hu, hv, y - 0.6, y + 1.25, MJ_ZINC)
	var f := at + out * 0.02
	_mode = _lit(at.x + at.y, y)
	var wa := _w(f.x - side.x * 0.62, f.y - side.y * 0.62)
	var wb := _w(f.x + side.x * 0.62, f.y + side.y * 0.62)
	var wo := (_a * out.x + _b * out.y).normalized()
	_wall(wa, wb, y - 0.25, y + 0.95, wo, MJ_GLASS)
	_mode = M_STONE
	var ru := absf(side.x) * (hs + 0.12) + absf(out.x) * (hd + 0.1)
	var rv := absf(side.y) * (hs + 0.12) + absf(out.y) * (hd + 0.1)
	var tu := absf(out.x) * (hd + 0.1) + 0.02
	var tv := absf(out.y) * (hd + 0.1) + 0.02
	_frustum(_rect(c.x, c.y, ru, rv), y + 1.25, _rect(c.x, c.y, tu, tv), y + 2.05, MJ_ZINC.darkened(0.1))


## The mermaid, bronze: the tail coiled on the rock with its fin flicked up, the torso, the
## head with its long hair, the right arm raising the sword over her head, the left raising the
## round shield (F's photo, 2026-11-08). `y` is the rock's top; the local frame is _o/_a/_b (u forward).
func _syrenka_figure(y: float) -> void:
	var bz := RYNEK_BRONZE
	var none := Color(0, 0, 0, 0)
	var pt := func(u: float, v: float, h: float) -> Vector3:
		var w := _w(u, v)
		return Vector3(w.x, y + h, w.y)
	# The tail: four turns of a coil rising to the hips, then two flukes.
	_beam(pt.call(0.35, -0.35, 0.12), pt.call(0.15, -0.75, 0.32), 0.46, RYNEK_BRONZE_SHADE)
	_beam(pt.call(0.15, -0.75, 0.32), pt.call(-0.3, -0.55, 0.62), 0.44, bz)
	_beam(pt.call(-0.3, -0.55, 0.62), pt.call(-0.25, -0.05, 0.95), 0.4, RYNEK_BRONZE_SHADE)
	_beam(pt.call(-0.25, -0.05, 0.95), pt.call(0.0, 0.0, 1.25), 0.36, bz)
	_beam(pt.call(0.35, -0.35, 0.12), pt.call(0.8, -0.15, 0.66), 0.13, RYNEK_BRONZE_DEEP)
	_beam(pt.call(0.35, -0.35, 0.12), pt.call(0.62, -0.7, 0.74), 0.13, RYNEK_BRONZE_DEEP)
	# The torso (a little wider at the shoulders), the neck, the head and the hair.
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.2, 0.26), y + 1.2, _rect(0.0, 0.0, 0.22, 0.3), y + 1.55, bz)
	_frustum(_rect(0.0, 0.0, 0.22, 0.3), y + 1.55, _rect(0.0, 0.0, 0.17, 0.25), y + 1.78, bz.lightened(0.04), bz)
	_prism(_rect(0.0, 0.0, 0.06, 0.06), y + 1.78, y + 1.88, bz, none, M_STONE)
	_prism(_rect(0.02, 0.0, 0.11, 0.1), y + 1.88, y + 2.14, bz.lightened(0.05), bz, M_STONE, M_STONE)
	_prism(_rect(-0.1, 0.0, 0.09, 0.14), y + 1.9, y + 2.2, RYNEK_BRONZE_DEEP, RYNEK_BRONZE_DEEP, M_STONE, M_STONE)
	_beam(pt.call(-0.14, 0.0, 2.0), pt.call(-0.42, 0.0, 1.3), 0.2, RYNEK_BRONZE_DEEP)
	# F's photo (2026-11-08): the right arm raised high over her head, the sword held across above
	# it, blade out to her left and a little up; the left arm raised too, the round shield up at
	# head height to her left, turned half forward.
	_beam(pt.call(0.0, -0.3, 1.68), pt.call(0.02, -0.42, 2.12), 0.14, bz)
	var fist: Vector3 = pt.call(0.04, -0.22, 2.5)
	_beam(pt.call(0.02, -0.42, 2.12), fist, 0.13, bz)
	_beam(fist + Vector3.UP * 0.02, pt.call(0.0, -0.36, 2.48), 0.1, RYNEK_BRONZE_SHADE)
	_beam(fist, pt.call(-0.04, 0.82, 2.7), 0.07, RYNEK_BRONZE_HI)
	_beam(pt.call(0.0, 0.3, 1.68), pt.call(0.14, 0.58, 1.82), 0.14, bz)
	var hand: Vector3 = pt.call(0.22, 0.6, 2.05)
	_beam(pt.call(0.14, 0.58, 1.82), hand, 0.13, bz)
	var face := Vector3(_a.x * 0.75 + _b.x * 0.66, 0.0, _a.y * 0.75 + _b.y * 0.66).normalized()
	var boss := hand + face * 0.08 + Vector3.UP * 0.05
	_disc(boss, face, 0.52, 12, RYNEK_BRONZE_SHADE)
	_disc(boss + face * 0.03, face, 0.4, 12, RYNEK_BRONZE_HI)
	_disc(boss + face * 0.06, face, 0.13, 8, RYNEK_BRONZE_DEEP)


# --- Plac Małachowskiego and the Presidential Palace (2026-10-31) ------------------------------

## Teatr Wielki (Antonio Corazzi, 1825-1833): the opera's mass stays LoD2's (a kept skin), and the
## model adds what LoD2 flattens, the front on Plac Teatralny: a high rusticated base with wide
## steps, the portico of eight Ionic columns under a heavy entablature and an attic crowned by a
## sculpture group. Spec docs/landmarks/specs/teatr.md.
## Frame: origin at the front's west end on the outline (the front runs 96.4 m), u along the
## front, +v out of it (south-east, to the square).
const TEATR := Vector2(-903.1, -952.5)
const TEATR_AXIS := Vector2(0.7956, -0.6058)
const TEATR_MID := 48.2
const TEATR_STONE := Color("#eee6d0")
const TEATR_BASE := Color("#cdc3a9")
const TEATR_COLUMN := Color("#f1ead7")
const TEATR_SCULPT := Color("#d9d2bf")
## Portico column centres across the front, u from the middle: ten (T06-04, 2026-11-08).
const TEATR_COLS := [-15.3, -11.9, -8.5, -5.1, -1.7, 1.7, 5.1, 8.5, 11.9, 15.3]
const TEATR_HALF := 17.0          ## the portico's half width over its columns
const TEATR_ARCADE := 8.6         ## the arcaded ground storey under the columns (F's photo, 2026-11-08)
const TEATR_COL_H := 11.2         ## the columns' height
const TEATR_ARCH := Color("#4a4136")    ## the arcade's openings in shade, lamp-lit at night
const TEATR_PED_HALF := 15.0      ## the raised middle block and its pediment, half width
const TEATR_RELIEF := Color("#cfc6ae")   ## the tympanum's relief, in the stone's shade
const TEATR_BRONZE := Color("#4d5a52")   ## the quadriga's dark green-bronze (T06-04)
const TEATR_COPPER := Color("#7fa894")   ## the green copper roofs (T06-08)


## The Royal Castle (Zamek Królewski). Pass 1 kept LoD2's mass in its skin and added the stone
## plinth; pass 2 (2026-11-02, from 13 Commons photos and the GUGiK orthophoto, refs/zamek/ on the
## Mac) adds what makes it read as the castle: the Clock Tower's shaft with its cream quoins, the
## gate, the iron balcony, four clock dials, and its green copper helm with the lantern, a second
## onion and the spire; the two square corner turrets of the west front with their bulbous caps;
## the cream-white Vistula front over a rusticated ground floor with its cornice; the oval central
## risalit with its copper dome and gilt figures; and the row of tubbed ball trees on the terrace
## in front of it. Spec docs/landmarks/specs/zamek.md.
func _build_zamek(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	if ring.size() < 3:
		return
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_mode = M_STONE
	var n := ring.size()
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		var len := p.distance_to(q)
		if len < 0.5:
			continue
		var out := _out(ring, p, q)
		var steps := maxi(ceili(len / 6.0), 1)
		for k in steps:
			var a := p.lerp(q, float(k) / steps) + out * 0.7
			var b := p.lerp(q, float(k + 1) / steps) + out * 0.7
			_g = minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))
			_wall(a, b, _g - 1.0, _g + 2.2, out, ZAMEK_STONE, p.distance_to(a))
	var yard: float = map.terrain_height(ZAMEK_YARD.x, ZAMEK_YARD.y)
	_zamek_mass(yard)
	_zamek_court_paving()
	_zamek_river_front()
	_zamek_square_front(ring)
	_zamek_e_front(yard)
	_zamek_clock_tower()
	for c: Vector2 in ZAMEK_TURRETS:
		_zamek_turret(c)
	_zamek_towers(yard)
	_zamek_roof_details(yard)
	_zamek_tubs()


## The Great Courtyard's paving (photo report "Courtyard", photo 06): cobble setts laid in fans,
## crossed by two lighter granite walks about 3 m wide from the gates on the axes x -635 and z -1523,
## a granite band along the walls. Flat caps a few cm over the yard, clipped to the court pentagon;
## the fans are three thin darker arcs a quarter, centred on the cross's corners (about 300 tris).
const ZAMEK_SETTS := Color("#b0a590")
const ZAMEK_GRANITE := Color("#a9adad")
const ZAMEK_CROSS := Vector2(-635.0, -1523.0)


func _zamek_court_paving() -> void:
	var court := PackedVector2Array(ZAMEK_COURT)
	var y := -INF
	for c: Vector2 in court:
		y = maxf(y, float(map.terrain_height(c.x, c.y)))
	y = maxf(y, float(map.terrain_height(ZAMEK_CROSS.x, ZAMEK_CROSS.y)))
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_mode = M_STONE
	_g = y
	# one height for every layer: facade_kit `_cap` keeps a later cap only where earlier ones left
	# the ground bare, so the walks, the band and the fans go first and the setts fill the rest
	var py := y + 0.11
	# the site's courts are holes for every cap (facade_kit `_holes`): the paving is the court itself
	var keep_holes := _holes
	_holes = [] as Array[PackedVector2Array]
	# the granite band along the walls, 1.4 m wide, one strip an edge
	for i in court.size():
		var p := court[i]
		var q := court[(i + 1) % court.size()]
		var inn := -_out(court, p, q) * 1.4
		var strip := PackedVector2Array([p, q, q + inn, p + inn])
		if Geometry2D.is_polygon_clockwise(strip):
			strip.reverse()
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(court, strip):
			_cap(piece, py, ZAMEK_GRANITE)
	# the two walks
	var cx := ZAMEK_CROSS
	var walks := [PackedVector2Array([Vector2(cx.x - 1.5, -1560.0), Vector2(cx.x + 1.5, -1560.0), Vector2(cx.x + 1.5, -1480.0), Vector2(cx.x - 1.5, -1480.0)]),
		PackedVector2Array([Vector2(-670.0, cx.y - 1.5), Vector2(-595.0, cx.y - 1.5), Vector2(-595.0, cx.y + 1.5), Vector2(-670.0, cx.y + 1.5)])]
	for k in walks.size():
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(court, walks[k]):
			_cap(piece, py, ZAMEK_GRANITE)
	# the fans: in each quarter three arcs round the cross's corner, darker setts
	var dark := ZAMEK_SETTS.darkened(0.09)
	for q in 4:
		var sx := 1.0 if q % 2 == 0 else -1.0
		var sz := 1.0 if q < 2 else -1.0
		var c := cx + Vector2(sx * 1.5, sz * 1.5)
		for r: float in [6.0, 10.5, 15.0, 19.5]:
			for j in 8:
				var t0 := PI * 0.5 * j / 8.0
				var t1 := PI * 0.5 * (j + 1) / 8.0
				var d0 := Vector2(sx * cos(t0), sz * sin(t0))
				var d1 := Vector2(sx * cos(t1), sz * sin(t1))
				var quad := PackedVector2Array([c + d0 * r, c + d1 * r, c + d1 * (r + 0.3), c + d0 * (r + 0.3)])
				if Geometry2D.is_polygon_clockwise(quad):
					quad.reverse()
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(court, quad):
					_cap(piece, py, dark)
	_cap(court, py, ZAMEK_SETTS)
	_holes = keep_holes


## Pass 2's colours (the photos' hues, calmed to the palette) and places (the orthophoto and the
## mapped parts, world x and z).
const ZAMEK_CREAM := Color("#e6dbc0")     # quoins, cornices, the gate's surround, the lantern

const ZAMEK_RUSTIC := Color("#cbb6a6")    # its rusticated ground floor, pinkish grey
const ZAMEK_COPPER := Color("#6f9e86")    # the helms and the dome, green copper
const ZAMEK_GILT := Color("#d6b04c")
const ZAMEK_DIAL := Color("#1f2a3a")      # the clock faces: dark blue, gilt numerals
const ZAMEK_IRON := Color("#2b2a2a")
const ZAMEK_GATE := Color("#2f2a26")

## The square corner turrets at the two ends of the west front.
const ZAMEK_TURRETS := [Vector2(-675.0, -1476.7), Vector2(-669.6, -1565.7)]
## The courtyard (the ground the Vistula front's storeys count from) and that front's eave.
const ZAMEK_YARD := Vector2(-632.0, -1517.0)
const ZAMEK_EAVE := 17.0
## The row of tubs on the terrace in front of the Vistula front, 7 m out, one every 4 m.
const ZAMEK_TUBS := [Vector2(-590.4, -1580.2), Vector2(-572.4, -1530.2)]


## The Vistula front, rebuilt whole (F, 2026-11-26, his garden photo and PAP's aerial diagram: "this
## green kupol is like off"). Pass 2 laid one cream wall over every east edge and stood a round drum
## with a squat dome on it; the real front (Merlini and Fontana, rebuilt 1971-1984) is a composition:
## from the north, a gabled side risalit, a loggia of four round arches under a balustraded balcony,
## the convex oval central risalit under its tall bell-shaped copper roof with the gilt sculpture
## group, a second loggia and the second gabled risalit. Three storeys over a rusticated ground floor:
## tall pedimented windows on the piano nobile, square ones above, green-grey glazing in cream
## surrounds, a cream cornice. Frame: origin (-609.6, -1596.8) on the outline's main front line,
## u south along it (the outline's steps: the north risalit u -16..0, 5 m proud; the loggias
## u 0..18 and 41..59; the oval u 18..41, 6.4 m out; the south risalit u 59..75.3, 5.9 m proud),
## +v out of it towards the river. Spec docs/landmarks/specs/zamek.md "Vistula front".
const ZV_O := Vector2(-609.6, -1596.8)
const ZV_A := Vector2(0.347, 0.938)
## [u0, u1, face v, bays, kind]: 0 a risalit (pediment, three bays), 1 a loggia (four arches).
const ZV_PARTS := [[-16.0, 0.0, 5.3, 3, 0], [0.0, 18.0, 1.0, 4, 1], [41.0, 59.0, 1.0, 4, 1], [59.0, 75.3, 7.2, 3, 0]]
## The oval: its middle on the front line, its half width along u and its depth out of it.
const ZV_OVAL := Vector3(29.6, 11.6, 6.9)
const ZV_GLASS := Color("#5e6f6a")   # the photos' grey-green glazing and frames
const ZV_RUSTIC := Color("#d8cfbf")  # the rusticated ground floor, a warm pale stone
const ZV_COPPER := Color("#8db8a6")  # the oval roof, a pale old patina (F's garden photo)
## The loggias' depth: a dark warm brown by day, at night it glows warm like the lit arcades in
## F's night photo (M_LAMP: its colour x 2.4).
const ZV_LOGGIA := Color("#4a3526")
const ZV_TILE := Color("#a9534a")  # the same as ZAMEK_ROOF (fix round 1)


func _zamek_river_front() -> void:
	var yard: float = map.terrain_height(ZAMEK_YARD.x, ZAMEK_YARD.y)
	var top := yard + ZAMEK_EAVE
	_o = ZV_O
	_a = ZV_A.normalized()
	_b = Vector2(_a.y, -_a.x)  # out of the front, east to the river
	_g = yard
	_mode = M_STONE
	# a museum front lit every evening (F's night photo from the Lower Garden): every window warm
	kit_night("palace_warm")
	for part: Array in ZV_PARTS:
		_zv_part(float(part[0]), float(part[1]), float(part[2]), int(part[3]), int(part[4]), yard, top)
	# the risalits' and the oval's return walls back to the loggias' face
	for r: Array in [[0.0, 5.3], [59.0, 7.2]]:
		var u := float(r[0])
		_zv_return(u, 1.0, float(r[1]), yard, top)
	_zv_oval(yard, top)
	# the risalits' outer sides, from A's river face (0.5 m inside the line) out to the risalit's face:
	# without them the gap behind the 1.2 m facade box showed as a blank hole from the north and the
	# south (F's reel note, 4 Dec)
	for e: Array in [[-16.0, 5.3, -_a], [75.3, 7.2, _a]]:
		var eu := float(e[0])
		_zamek_face(_w(eu, -0.5), _w(eu, float(e[1])), e[2], top, ZAMEK_VISTULA)


## The foot of the front at u, v: the terrace in front of it (the Upper Garden), never above the yard.
func _zv_foot(u: float, v: float) -> float:
	var p := _w(u, v + 1.5)
	return minf(float(map.terrain_height(p.x, p.y)), _g) - 0.6


## One straight part of the front from u0 to u1 with its face `v`: the wall, the rustication, the
## string courses and the cornice, then its windows (`bays` of them a storey) and, by `kind`, a
## loggia of four arches under a balcony (1) or a pediment over the cornice (0).
func _zv_part(u0: float, u1: float, v: float, bays: int, kind: int, yard: float, top: float) -> void:
	var foot := minf(_zv_foot(u0, v), _zv_foot(u1, v))
	kit_face(v)
	_kbox(u0, u1, v - 1.2, v, foot, yard + 4.6, ZV_RUSTIC)
	kit_bands(u0, u1, yard + 0.2, yard + 4.4, 0.55, ZV_RUSTIC)
	_kbox(u0, u1, v - 1.2, v, yard + 4.6, top, ZAMEK_VISTULA)
	kit_ledge(u0, u1, yard + 4.45, 0.4, ZAMEK_CREAM, 0.14)
	kit_ledge(u0, u1, yard + 10.7, 0.3, ZAMEK_CREAM, 0.1)
	kit_cornice(u0, u1, top, ZAMEK_CREAM, 0.6, 0.7)
	# corner quoins: cream strips at both ends from the rustication to the cornice
	for e: float in [u0 + 0.45, u1 - 0.45]:
		_kbox(e - 0.45, e + 0.45, v - 0.04, v + 0.1, yard + 4.6, top - 0.4, ZAMEK_CREAM)
	var centres := _spread(u0 + 0.6, u1 - 0.6, bays)
	for i in bays:
		var u: float = centres[i]
		var mid := kind == 0 and i == 1
		kit_window(u, yard + 5.7, 3.3, Win.PEDIMENT if mid or kind == 1 else Win.SILL_HEAD, ZAMEK_CREAM, ZV_GLASS, 0.72)
		kit_window(u, yard + 11.7, 2.4, Win.SILL_HEAD, ZAMEK_CREAM, ZV_GLASS, 0.66)
		if kind == 0:
			# the risalit's ground floor: arched windows, the middle one a door under a balcony
			kit_window(u, yard + 1.0, 2.2, Win.ARCHED, ZAMEK_CREAM, ZV_GLASS, 0.62)
			if mid:
				kit_balcony(u, yard + 5.7, 1.6, Balcony.STONE, ZAMEK_CREAM, ZAMEK_CREAM, 0.9)
	if kind == 1:
		# the loggia: four open round arches on rusticated piers, dark inside
		var arch := _spread(u0, u1, 4)
		for au: float in arch:
			# (0.06 and 0.12 proud: clear of the rustication's lines at 0.03)
			_arch_panel(_w(au, v), _a, _b, 1.75, foot + 0.4, yard + 2.6, ZAMEK_CREAM, 0.06, M_STONE)
			_arch_panel(_w(au, v), _a, _b, 1.5, foot + 0.4, yard + 2.6, ZV_LOGGIA, 0.12, M_LAMP)
		# the balcony over it: a slab and a balustrade along the whole loggia
		_kbox(u0 + 0.3, u1 - 0.3, v, v + 0.9, yard + 4.6, yard + 4.9, ZAMEK_CREAM)
		kit_face(v + 0.75)
		kit_attic(u0 + 0.4, u1 - 0.4, yard + 4.9, ZAMEK_CREAM, 1.0, Attic.BALUSTRADE)
		kit_face(v)
		return
	# the risalit's pediment over the cornice, a relief in its field and three statues on it
	var um := (u0 + u1) * 0.5
	var hw := (u1 - u0) * 0.5 - 0.3
	var py := top + 0.6
	var ph := 3.4
	kit_pediment(um, hw, py, ph, ZAMEK_CREAM, ZV_TILE, 0.7, ZAMEK_VISTULA.darkened(0.12))
	_kbox(um - 1.1, um + 1.1, v + 0.55, v + 0.8, py + 0.5, py + 2.3, ZAMEK_CREAM.darkened(0.06))  # the cartouche
	for s: float in [-1.0, 0.0, 1.0]:
		var su := um + s * (hw - 0.5)
		var sy := py + (ph - 0.3 if s == 0.0 else 0.15)  # the middle one sunk into the apex, not hung over it
		_lbox(su, v + 0.3, 0.35, 0.3, sy, sy + 0.5, ZAMEK_CREAM)
		_lbox(su, v + 0.3, 0.22, 0.2, sy + 0.5, sy + 2.1, ZAMEK_GILT.darkened(0.1), M_GOLD)
	# the risalit's own gable roof running back from the pediment into the castle's roof
	var ka := _a
	var kb := _b
	_a = kb
	_b = ka
	_gable(v + 0.65, v - 9.0, um, hw + 0.2, py, ph, ZAMEK_CREAM, ZV_TILE, false)
	_a = ka
	_b = kb


## A short wall at u from face v0 out to v1 (a risalit's side), the ground floor rusticated.
func _zv_return(u: float, v0: float, v1: float, yard: float, top: float) -> void:
	var foot := _zv_foot(u, v1)
	var a := _w(u, v0)
	var b := _w(u, v1)
	# the north risalit (ending at u 0) shows its side to the south, the south one (from u 59) to the north
	var out := _a if u < 1.0 else -_a
	_wall(a, b, foot, yard + 4.6, out, ZV_RUSTIC)
	_wall(a, b, yard + 4.6, top, out, ZAMEK_VISTULA)


## The oval central risalit: a convex half ellipse of three storeys (arched French windows on the
## ground floor, tall ones on the piano nobile, round oculi above), its cornice, and the tall
## bell-shaped copper roof (a flared eave, a convex shoulder, a full ellipse whose back half stands in
## the castle's roof) crowned by a small lantern and a thin gilt spire, two statues on its rim.
func _zv_oval(yard: float, top: float) -> void:
	var c := ZV_OVAL.x
	var ha := ZV_OVAL.y
	var hb := ZV_OVAL.z
	var n := 10
	var pts: Array[Vector2] = []  # local (u, v), from the south end round to the north end
	for k in n + 1:
		var t := PI * float(k) / float(n)
		# a superellipse, fuller at the ends than an ellipse: the oval meets the loggias squarely
		pts.append(Vector2(c + ha * signf(cos(t)) * pow(absf(cos(t)), 0.75), hb * pow(sin(t), 0.75) + 0.4))
	for k in n:
		_mode = M_STONE
		var p: Vector2 = pts[k]
		var q: Vector2 = pts[k + 1]
		var a := _w(p.x, p.y)
		var b := _w(q.x, q.y)
		var mid := (p + q) * 0.5
		var d2 := (q - p).normalized()
		var nrm2 := Vector2(d2.y, -d2.x)  # the facet's outward normal in the local plan
		var out := (_a * nrm2.x + _b * nrm2.y).normalized()
		var foot := _zv_foot(mid.x, mid.y)
		_wall(a, b, foot, yard + 4.6, out, ZV_RUSTIC)
		_wall(a, b, yard + 4.6, top + 0.6, out, ZAMEK_VISTULA)
		# the window bay of this facet: a frame of local axes on the facet
		var along := (b - a).normalized()
		var fc := (a + b) * 0.5
		var fy := [[yard + 0.9, 2.7, 0.62, true], [yard + 5.7, 3.4, 0.7, false]]
		for w: Array in fy:
			var y0 := float(w[0])
			var hh := float(w[1])
			var hw := float(w[2])
			_arch_panel(fc + out * 0.02, along, out, hw + 0.2, y0 - 0.15, y0 + hh - hw, ZAMEK_CREAM, 0.02, M_STONE)
			_arch_panel(fc + out * 0.02, along, out, hw, y0, y0 + hh - hw, ZV_GLASS, 0.07, _lit(float(k) * 3.1, y0))
		_mode = M_STONE
		# the oculus on the second floor, in a cream ring
		var oc := fc + out * 0.06
		_disc(Vector3(oc.x, yard + 13.2, oc.y), Vector3(out.x, 0.0, out.y), 0.95, 10, ZAMEK_CREAM)
		var oi := fc + out * 0.1
		_disc(Vector3(oi.x, yard + 13.2, oi.y), Vector3(out.x, 0.0, out.y), 0.65, 10, ZV_GLASS)
		# string courses
		_wall(a + out * 0.1, b + out * 0.1, yard + 4.45, yard + 4.85, out, ZAMEK_CREAM)
		_wall(a + out * 0.08, b + out * 0.08, yard + 10.7, yard + 11.0, out, ZAMEK_CREAM)
	_mode = M_STONE
	# the cornice and the copper roof, full ellipses round the oval's middle
	var cw := _w(c, 0.4)
	var ring := func(sa: float, sb: float) -> PackedVector2Array:
		var r := PackedVector2Array()
		for k in 20:
			var t := TAU * (float(k) + 0.5) / 20.0
			r.append(cw + _a * (sa * signf(cos(t)) * pow(absf(cos(t)), 0.75)) + _b * (sb * signf(sin(t)) * pow(absf(sin(t)), 0.75)))
		return r
	var y := top + 0.6
	_prism(ring.call(ha + 0.55, hb + 0.55), y, y + 0.7, ZAMEK_CREAM, Color(0, 0, 0, 0), M_STONE)
	_prism(ring.call(ha + 0.2, hb + 0.2), y + 0.7, y + 1.1, ZAMEK_CREAM.darkened(0.05), Color(0, 0, 0, 0), M_STONE)
	# the bell (Fable 2026-11-26): a flared eave just past the drum, a concave kick, a convex
	# shoulder rising to a small lantern, about 0.55 of the oval's width tall with the spire
	var eave: PackedVector2Array = ring.call(ha + 0.4, hb + 0.4)
	var prof := [[0.97, 1.9], [0.92, 3.1], [0.83, 4.9], [0.68, 6.8], [0.5, 8.3], [0.32, 9.5], [0.18, 10.3], [0.12, 10.6]]
	_frustum(eave, y + 1.1, ring.call(ha * 0.97, hb * 0.97), y + 1.9, ZV_COPPER.darkened(0.04))
	for k in prof.size() - 1:
		var s0 := float(prof[k][0])
		var s1 := float(prof[k + 1][0])
		_frustum(ring.call(ha * s0, hb * s0), y + float(prof[k][1]), ring.call(ha * s1, hb * s1), y + float(prof[k + 1][1]),
				ZV_COPPER.lightened(0.04 * float(k % 2)), ZV_COPPER if k == prof.size() - 2 else Color(0, 0, 0, 0))
	# the dormer-oculi in the copper: one each side of the front
	var ry := y + 3.4
	for s: float in [-0.45, 0.0, 0.45]:
		var t := PI * 0.5 + s
		var at := cw + _a * (ha * 0.92 * cos(t)) + _b * (hb * 0.92 * sin(t))
		var o3 := (_a * cos(t) / ha + _b * sin(t) / hb).normalized()
		_disc(Vector3(at.x, ry, at.y) + Vector3(o3.x, 0.0, o3.y) * 0.15, Vector3(o3.x, 0.25, o3.y).normalized(), 0.7, 8, ZAMEK_CREAM)
	# the crown: a small open lantern, its cap, and a thin gilt spire with a ball
	var top_y := y + 10.6
	_prism(_circle(cw, 1.0, 8), top_y, top_y + 1.7, ZAMEK_CREAM, Color(0, 0, 0, 0), M_STONE)
	for k in 8:
		var t := TAU * (float(k) + 0.5) / 8.0
		var dir := Vector2(cos(t), sin(t))
		_disc(Vector3(cw.x + dir.x * 1.01, top_y + 0.85, cw.y + dir.y * 1.01), Vector3(dir.x, 0.0, dir.y), 0.32, 6, ZV_GLASS.darkened(0.3))
	_frustum(_circle(cw, 1.25, 8), top_y + 1.7, _circle(cw, 0.25, 8), top_y + 3.0, ZV_COPPER)
	_mode = M_GOLD
	_prism(_circle(cw, 0.08, 6), top_y + 3.0, top_y + 6.4, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	_prism(_circle(cw, 0.3, 6), top_y + 4.0, top_y + 4.5, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	# two statues on the cornice where the oval meets the loggias
	for s: float in [-1.0, 1.0]:
		var at := cw + _a * (s * (ha - 0.3)) + _b * 0.8
		_prism(_square(at, 0.4), y + 0.7, y + 1.2, ZAMEK_CREAM, ZAMEK_CREAM, M_STONE, M_STONE)
		_prism(_square(at, 0.25), y + 1.2, y + 3.0, ZAMEK_GILT.darkened(0.12), ZAMEK_GILT, M_GOLD, M_GOLD)
	_mode = M_STONE


## The square front (F, 2026-11-10, the trailer's Old Town take: "from the side of Plac Zamkowy it had
## no facade"; photos F sent, 14 of the castle): the red plaster wall of the west wing and of the
## south wing's end, as the castle shows it to the square: a pale stone plinth, the plaster to the eave,
## three thin cream string courses and the cornice, and four rows of windows (`ZAMEK_ROWS`,
## `_zamek_window`: 2026-11-26 rework), one to a 3.6 m bay. The Clock Tower and the two corner turrets keep their own bays.
## It stands 0.3 m proud of LoD2's wall (which still shows above the eave and round the tower).
const ZAMEK_PLASTER := Color("#d98568")
const ZAMEK_PLINTH := Color("#c9bea8")
const ZAMEK_PANE := Color("#334048")   # deep blue-grey glass (the reviewer: it must read as glass, not holes)
## The south front's gate: its middle (39 m east of the SW corner), the round-arched opening 3.6 x 4.6 m in a
## cream surround 5.6 x 6.6 m, 0.25 m proud, under a small cornice.
const ZAMEK_GATE_X := -636.5
const ZAMEK_SASH := Color("#eeeae0")   # the white sash cross
## The window rows over a bay's ground: [sill, head, half width, a cornice over the head] (the
## photos 01_west_square and 02_west_column: ground floor, piano nobile, second floor, the top
## floor's square windows under the eave).
const ZAMEK_ROWS := [[1.3, 3.2, 0.55, false], [4.7, 7.5, 0.62, true], [8.8, 11.0, 0.6, false],
		[12.2, 13.7, 0.55, false]]
const ZAMEK_BAY := 3.6
## Fix round 1 (2026-11-26): the square front's bays are 4.7 m, the south front's 5.6 m and it has three rows
## (a small square window, a tall hooded one, a small square one) with courses between.
const ZAMEK_SQUARE_BAY := 4.7
const ZAMEK_SOUTH_BAY := 5.6
const ZAMEK_ROWS_S := [[2.9, 4.5, 0.6, false], [6.6, 9.4, 0.68, true], [12.4, 14.0, 0.6, false]]
const ZAMEK_COURSES_S := [5.3, 10.9]
## Absolute eave of the square front over the courtyard's ground, and its string courses over a bay's ground.
const ZAMEK_SQUARE_EAVE := 15.5
const ZAMEK_COURSES := [4.15, 8.3, 11.75]


func _zamek_square_front(ring: PackedVector2Array) -> void:
	var yard: float = map.terrain_height(ZAMEK_YARD.x, ZAMEK_YARD.y)
	var top := yard + ZAMEK_SQUARE_EAVE
	var n := ring.size()
	var run := 0.0
	_mode = M_STONE
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		var len := p.distance_to(q)
		if len < 0.2:
			continue
		# a short edge (the gate's two pilaster steps in the outline) gets the wall but no window, so
		# the front has no gap showing the mass behind it (the first gate shot: two dark strips)
		var short := len < 3.0
		var out := _out(ring, p, q)
		# the west front (A's north-west face and the tower's own faces are the mass pass's), and the
		# south front to the SE tower's west face (x -604.7)
		var west := not short and out.x < -0.55 and (p.x + q.x) * 0.5 < -660.0 and (p.y + q.y) * 0.5 < -1473.6
		var south := (out.y > 0.55 or (short and absf(out.x) > 0.55 and (p.y + q.y) * 0.5 > -1474.8)) \
				and (p.x + q.x) * 0.5 < -604.7 and (p.x + q.x) * 0.5 > -677.0
		if not (west or south):
			continue
		var d := (q - p) / len
		var bays := 1 if short else maxi(1, roundi(len / (ZAMEK_SOUTH_BAY if south else ZAMEK_SQUARE_BAY)))
		var bay := len / bays
		var rows: Array = ZAMEK_ROWS_S if south else ZAMEK_ROWS
		var courses: Array = ZAMEK_COURSES_S if south else ZAMEK_COURSES
		for k in bays:
			var a := p + d * (bay * k) + out * 0.3
			var b := p + d * (bay * (k + 1)) + out * 0.3
			var mid := (a + b) * 0.5
			var g := minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))
			var h := top - g
			if h < 6.0:
				continue
			# The wall: plinth, plaster, courses, cornice.
			_wall(a, b, g - 0.6, g + 1.1, out, ZAMEK_PLINTH, run)
			_wall(a, b, g + 1.1, top, out, ZAMEK_PLASTER, run)
			var o2 := out * 0.04
			for c: float in courses:
				_wall(a + o2, b + o2, g + c, g + c + 0.22, out, ZAMEK_CREAM, run)
			_wall(a + out * 0.45, b + out * 0.45, top - 0.35, top + 0.5, out, ZAMEK_CREAM, run)
			_ledge(a, b, a + out * 0.45, b + out * 0.45, top + 0.5, ZAMEK_CREAM)
			run += bay
			if short:
				continue
			# The windows, not where the tower or a turret stands.
			var near_tower := absf(mid.y - ZAMEK_CLOCK.y) < 6.4 and west
			var near_turret := false
			for t: Vector2 in ZAMEK_TURRETS:
				if mid.distance_to(t) < 4.4:
					near_turret = true
			# the south gate's bay and the one over it carry no window
			var near_gate := south and absf(mid.x - ZAMEK_GATE_X) < 3.0
			if near_tower or near_turret:
				continue
			# rows: [sill, head, half width, hooded] (the photos: four storeys of windows, the
			# piano nobile's tallest under a hood, the top floor's square), kit windows in cream
			# surrounds with the white sash cross (F, 2026-11-26, "those windows look bad": flush
			# surrounds were cut away by `_wall`'s coplanar check, leaving bare dark holes)
			_o = mid
			_a = d
			_b = out
			_face = 0.0
			for r: Array in rows:
				# the gate's bay has no window below the middle row
				if near_gate and float(r[0]) < 6.0:
					continue
				var y0: float = g + float(r[0])
				var y1: float = g + float(r[1])
				if y1 > top - 0.9:
					continue
				# the reviewer's fixes (2026-11-26): frames 15 % wider, brighter cream, glass towards blue-grey
				kit_window(0.0, y0, y1 - y0, Win.HOODED if bool(r[3]) else Win.FRAMED, ZAMEK_CREAM.lightened(0.08), ZAMEK_PANE,
						float(r[2]) * 1.15, ZAMEK_SASH)
	_zamek_south_gate()
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_mode = M_STONE


## The south front's gate: a round-arched dark opening 3.6 x 4.6 m in a cream stone surround 5.6 x 6.6 m
## standing 0.25 m proud, under a small cornice (spec section 3). On the front's wall plane, 0.3 m out of
## the outline, facing south.
func _zamek_south_gate() -> void:
	var at := Vector2(ZAMEK_GATE_X, -1473.7 + 0.3)
	var g: float = minf(map.terrain_height(at.x - 2.0, at.y), map.terrain_height(at.x + 2.0, at.y))
	var along := Vector2(1, 0)
	var out := Vector2(0, 1)
	_g = g
	_mode = M_STONE
	_arch_panel(at, along, out, 2.8, g - 0.2, g - 0.2 + 3.8, ZAMEK_CREAM, 0.25, M_STONE)
	_arch_panel(at, along, out, 1.8, g, g + 2.8, ZAMEK_GATE, 0.3, M_STONE)
	_o = at
	_a = along
	_b = out
	_lbox(0.0, 0.2, 3.2, 0.3, g + 6.4, g + 6.8, ZAMEK_CREAM)


# --- Pass 3 (2026-11-26): the whole castle as one model, LoD2 gone ---------------------------------

## The courtyard, a pentagon that stays open ground; wing A (the Saxon, Vistula wing); the U of the
## other four wings as two matched polylines of six points (outer on the mapped outline, inner on the
## yard). Spec docs/landmarks/specs/zamek.md section 2.
const ZAMEK_COURT := [Vector2(-658.0, -1549.5), Vector2(-614.0, -1549.5), Vector2(-604.0, -1528.0),
		Vector2(-605.0, -1490.0), Vector2(-658.5, -1490.0)]
const ZAMEK_SAXON := [Vector2(-635.0, -1604.2), Vector2(-610.6, -1613.5), Vector2(-578.0, -1528.2),
		Vector2(-605.0, -1527.0)]
const ZAMEK_U_OUT := [Vector2(-604.0, -1567.8), Vector2(-671.7, -1568.0), Vector2(-677.6, -1474.6),
		Vector2(-594.4, -1473.6), Vector2(-583.4, -1519.7), Vector2(-589.5, -1544.0)]
const ZAMEK_U_IN := [Vector2(-604.0, -1549.5), Vector2(-658.0, -1549.5), Vector2(-658.5, -1490.0),
		Vector2(-605.0, -1490.0), Vector2(-604.0, -1528.0), Vector2(-601.0, -1544.0)]
## Heights over the yard: the U's eave and ridge, A's crest (its eave is `ZAMEK_EAVE`).
const ZAMEK_U_EAVE := 15.9
const ZAMEK_U_RIDGE := 22.8
const ZAMEK_CREST := 25.0
## A's crest, a thin quad on its midline.
const ZAMEK_CREST_A := Vector2(-618.85, -1598.6)
const ZAMEK_CREST_B := Vector2(-595.45, -1537.9)
## The towers: the south-east corner tower's plan, the Grodzka Tower (square to wing E) and the north wing tower.
const ZAMEK_SE_TOWER := Rect2(-601.7, -1469.9, 9.5, 9.5)
const ZAMEK_GRODZKA := Vector2(-600.5, -1518.0)
const ZAMEK_NORTH_TOWER := Vector2(-635.5, -1553.5)
const ZAMEK_DORMER := Color("#7f948b")
const ZAMEK_CHIMNEY := Color("#eeeae0")


# --- Pałac pod Blachą and Biblioteka Królewska --------------------------------------------

const BLACHA_WALL := Color("#e8e4d8")
const BLACHA_BASE := Color("#bdb1a0")
const BLACHA_TRIM := Color("#d6c7b3")
const BLACHA_FRAME := Color("#82796d")
const BLACHA_GLASS := Color("#56676b")
const BLACHA_COPPER := Color("#8dbfa3")
const BLACHA_WING_ROOF := Color("#7a9a92")
const BLACHA_PAVING := Color("#6b6f72")
const BIBLIOTEKA_ROOF := Color("#8a6f5e")
const BLACHA_COURT_DATUM := Vector2(-561.0, -1464.0)
const BLACHA_PAVILION := [
	Vector2(-539.6, -1477.4), Vector2(-519.0, -1480.4),
	Vector2(-515.5, -1459.1), Vector2(-536.6, -1455.9),
]
const BLACHA_NORTH_WING := [
	Vector2(-591.9, -1471.7), Vector2(-533.1, -1486.4), Vector2(-531.8, -1478.5),
	Vector2(-539.33, -1477.30), Vector2(-539.8, -1478.75), Vector2(-586.1, -1467.2),
	Vector2(-586.7, -1469.2), Vector2(-590.8, -1468.1),
]
const BLACHA_ROAD_WING := [
	Vector2(-583.1, -1447.6), Vector2(-529.3, -1456.6),
	Vector2(-528.1, -1449.0), Vector2(-581.9, -1440.0),
]
const BLACHA_ROAD_RETURN := [
	Vector2(-528.55, -1450.15), Vector2(-527.0, -1450.35),
	Vector2(-526.75, -1448.60), Vector2(-528.30, -1448.35),
]
const BIBLIOTEKA_RING := [
	Vector2(-594.1, -1479.5), Vector2(-530.6, -1496.5),
	Vector2(-528.2, -1487.6), Vector2(-591.9, -1471.7),
]


## Both roofs share the court datum and keep a level eave over their separately sampled bases.
func _build_palac_pod_blacha(_site: Dictionary) -> void:
	var court_y: float = map.terrain_height(BLACHA_COURT_DATUM.x, BLACHA_COURT_DATUM.y)
	kit_flood(FLOOD_CREAM)
	var pavilion := kit_ccw(PackedVector2Array(BLACHA_PAVILION))
	var north := PackedVector2Array(BLACHA_NORTH_WING)
	var road := PackedVector2Array(BLACHA_ROAD_WING)
	var road_return := PackedVector2Array(BLACHA_ROAD_RETURN)
	var eave := court_y + 11.0
	var wing := court_y + 6.15
	_blacha_shell(pavilion, eave)
	_blacha_shell(north, wing)
	_blacha_shell(road, wing)
	_blacha_shell(road_return, wing - 0.42)
	_cap(road_return, wing - 0.42, BLACHA_WING_ROOF)
	_cap(north, wing, BLACHA_WING_ROOF.darkened(0.10))
	_frustum(road, wing, _ring_out(road, -0.85), wing + 0.33, BLACHA_WING_ROOF,
			BLACHA_WING_ROOF.lightened(0.08))
	var ridge_n := pavilion[0].lerp(pavilion[1], 0.54).lerp(pavilion[3].lerp(pavilion[2], 0.54), 0.30)
	var ridge_s := pavilion[3].lerp(pavilion[2], 0.54).lerp(pavilion[0].lerp(pavilion[1], 0.54), 0.30)
	var ridge_edge := (pavilion[1] - pavilion[0]).normalized() * 0.14
	var ridge := PackedVector2Array([ridge_n - ridge_edge, ridge_n + ridge_edge,
		ridge_s + ridge_edge, ridge_s - ridge_edge])
	_frustum(_ring_out(pavilion, 0.30), eave, ridge, eave + 6.2, BLACHA_COPPER, BLACHA_COPPER)
	_blacha_roof_fittings(pavilion, ridge_n, ridge_s, eave)
	kit_front(road[0], road[1])
	for u: float in [8.6, 16.5, 30.2]:
		kit_chimney(u, 4.1, wing + 0.30, 0.42, BLACHA_WING_ROOF.darkened(0.34), 0.64)
	_blacha_pavilion_faces(pavilion, court_y, eave)
	kit_cornice_ring(north, wing - 0.38, BLACHA_TRIM, 0.36, 0.27)
	kit_cornice_ring(road, wing - 0.38, BLACHA_TRIM, 0.36, 0.27)
	_blacha_wing_face(north, 4, wing, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], false)
	_blacha_wing_face(road, 0, wing, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], false)
	_blacha_wing_face(road, 2, wing,
			[1, 1, 1, -0.13, 1, 1, 1, 1, 1, 1, 1, -0.13, 1, 1, 1, 1, 1, 1, -0.13, 1, 1, 1], true)
	_blacha_wing_face(road, 3, wing, [1], false)
	_blacha_court()


func _build_biblioteka_krolewska(_site: Dictionary) -> void:
	var court_y: float = map.terrain_height(BLACHA_COURT_DATUM.x, BLACHA_COURT_DATUM.y)
	kit_flood(FLOOD_CREAM)
	var ring := kit_ccw(PackedVector2Array(BIBLIOTEKA_RING))
	var deck := court_y + 12.65
	_blacha_shell(ring, deck)
	_cap(ring, deck, BIBLIOTEKA_ROOF)
	var inside := _ring_out(ring, -0.29)
	for i in inside.size():
		var a := inside[i]
		var b := inside[(i + 1) % inside.size()]
		_wall(a, b, deck, deck + 0.66, -_out(inside, a, b), BLACHA_BASE)
	kit_ledge_ring(inside, deck, 0.66, BLACHA_WALL, 0.29)
	kit_ledge_ring(_ring_out(ring, -0.33), deck + 0.66, 0.10, BLACHA_TRIM, 0.37)
	kit_front(ring[0], ring[1])
	for u: float in [13.0, 34.0, 51.0]:
		kit_chimney(u, 4.4, deck, 0.27, BIBLIOTEKA_ROOF.darkened(0.25), 0.75)
	_biblioteka_faces(ring, deck)


## The ring with extra points every `step` m along each edge, so `_collide` sets each piece's
## foot on the escarpment's own ground: one foot per corner left the Library's long walls'
## colliders metres under the slope in mid-edge (check_colliders B, 2026-12-04).
func _blacha_steps(ring: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var n := maxi(1, ceili(a.distance_to(b) / step))
		for k in n:
			out.append(a.lerp(b, float(k) / n))
	return out


## Reuse each ground sample for both adjoining sections. The limestone base is a continuous
## band above grade, with the main wall rising from it to the common eave.
func _blacha_shell(ring: PackedVector2Array, top: float) -> void:
	_mode = M_STONE
	_collide(_blacha_steps(ring, 3.0))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var normal := Vector3(out.x, 0.0, out.y)
		var steps := ceili(a.distance_to(b) / 3.0)
		var p := a
		var g0: float = map.terrain_height(p.x, p.y)
		for k in range(1, steps + 1):
			var q := a.lerp(b, float(k) / steps) if k < steps else b
			var g1: float = map.terrain_height(q.x, q.y)
			var plinth0 := minf(top - 0.20, g0 + 0.75)
			var plinth1 := minf(top - 0.20, g1 + 0.75)
			var low0 := Vector3(p.x, minf(g0 - 0.65, plinth0 - 0.20), p.y)
			var low1 := Vector3(q.x, minf(g1 - 0.65, plinth1 - 0.20), q.y)
			var sill0 := Vector3(p.x, plinth0, p.y)
			var sill1 := Vector3(q.x, plinth1, q.y)
			_quad(low0, low1, sill1, sill0, normal, BLACHA_BASE,
					Vector2(0.0, 0.0), Vector2(3.0, 0.0), Vector2(3.0, 0.8), Vector2(0.0, 0.8), 0.8)
			_quad(sill0, sill1, Vector3(q.x, top, q.y), Vector3(p.x, top, p.y), normal, BLACHA_WALL,
					Vector2(0.0, 0.0), Vector2(3.0, 0.0), Vector2(3.0, top - plinth1),
					Vector2(0.0, top - plinth0), top - (plinth0 + plinth1) * 0.5)
			p = q
			g0 = g1


## The paving sits on the sloping terrain. Its four edges reach the two wings and the pavilion.
func _blacha_court() -> void:
	var nw: Vector2 = BLACHA_NORTH_WING[5] + Vector2(0.0, -0.23)
	var ne: Vector2 = BLACHA_PAVILION[0] + Vector2(0.25, -0.26)
	var sw: Vector2 = BLACHA_ROAD_WING[0] + Vector2(0.0, 0.22)
	var se: Vector2 = BLACHA_PAVILION[3] + Vector2(0.25, 0.54)
	var columns := 15
	var rows := 6
	var grid := PackedVector3Array()
	for j in rows + 1:
		var v := float(j) / rows
		var start := nw.lerp(sw, v)
		var end := ne.lerp(se, v)
		for i in columns + 1:
			var p := start.lerp(end, float(i) / columns)
			grid.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.16, p.y))
	var mortar := BLACHA_PAVING.lightened(0.23)
	for j in rows:
		for i in columns:
			var k := j * (columns + 1) + i
			var a := grid[k]
			var b := grid[k + 1]
			var c := grid[k + columns + 2]
			var d := grid[k + columns + 1]
			var joint_a := a.lerp(d, 0.027)
			var joint_b := b.lerp(c, 0.027)
			var stone_a := joint_a.lerp(joint_b, 0.028)
			var stone_d := d.lerp(c, 0.028)
			_blacha_paving_quad(a, b, joint_b, joint_a, mortar)
			_blacha_paving_quad(joint_a, stone_a, stone_d, d, mortar)
			var colour := BLACHA_PAVING.lightened(float((i * 3 + j * 2) % 5) * 0.012)
			_blacha_paving_quad(stone_a, joint_b, c, stone_d, colour)


func _blacha_paving_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	var uv := Vector2(-1, -1)
	_tri(a, b, c, Vector3.UP, colour, uv, uv, uv, -1.0, false)
	_tri(a, c, d, Vector3.UP, colour, uv, uv, uv, -1.0, false)


## The pavilion's two formal fronts share their seven-bay rhythm and the upper two floors.
func _blacha_pavilion_faces(ring: PackedVector2Array, level: float, top: float) -> void:
	kit_cornice_ring(ring, top - 0.46, BLACHA_TRIM, 0.46, 0.31)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_g = level
		kit_night("public_dark", top - level)
		kit_shade(0.15, width - 0.15, top - 0.85, 0.14, BLACHA_WALL)
		if i == 1 or i == 3:
			_blacha_formal_front(width, level, top, i == 3)
		else:
			_blacha_pavilion_return(width, level, i == 0)


func _blacha_formal_front(width: float, level: float, top: float, court: bool) -> void:
	var axes := kit_rhythm(0.50, width - 0.50, [1.0, 0.95, 1.08, 1.24, 1.08, 0.95, 1.0])
	var mid := width * 0.5
	kit_casements(axes, [level + 6.45], 2.38, 0.66, BLACHA_FRAME, BLACHA_GLASS, Bars.CROSS, true, BLACHA_TRIM)
	if court:
		var entry := _blacha_face_ground(mid)
		kit_door(mid, entry + 0.08, 3.48, 0.97, BLACHA_TRIM, BLACHA_FRAME.darkened(0.45), true)
		_g = entry
		kit_lobby(mid - 0.68, mid + 0.68, 2.39, Color("#a48158"))
		_g = level
		for u: float in [mid - 4.55, mid - 1.93, mid + 1.93, mid + 4.55]:
			kit_pilaster(u, _blacha_face_ground(u) + 0.20, top - 0.84, BLACHA_TRIM, 0.44, 0.28)
		kit_face(0.20)
		kit_attic(mid - 4.75, mid + 4.75, top - 0.03, BLACHA_TRIM, 0.92)
		kit_pediment(mid, 2.15, top + 0.89, 1.03, BLACHA_TRIM, BLACHA_BASE, 0.29, BLACHA_BASE)
		for u: float in [mid - 3.48, mid + 3.48]:
			_kp_figure(u, 0.19, top + 0.89, 1.03, BLACHA_TRIM)
		_kp_figure(mid, 0.28, top + 1.85, 0.88, BLACHA_TRIM)
		kit_face(0.0)
	else:
		kit_pediment(mid, 4.35, top - 0.06, 1.51, BLACHA_TRIM, BLACHA_BASE, 0.39, BLACHA_BASE)
		kit_ledge(0.18, width - 0.18, level - 0.24, 0.22, BLACHA_TRIM, 0.19)
		kit_ledge(0.18, width - 0.18, level - 4.14, 0.20, BLACHA_BASE, 0.17)
		for u: float in axes:
			if _blacha_face_ground(u) < level - 3.45:
				kit_casement(u, level - 3.38, 2.24, 0.59, BLACHA_FRAME, BLACHA_GLASS, Bars.CROSS, true)
			if _blacha_face_ground(u) < level - 7.0:
				kit_panes([u], [level - 6.95], 0.88, 1.20, BLACHA_GLASS, 0.07, false)
	for i in axes.size():
		if court and i == 3:
			continue
		kit_tenement_window(axes[i], level + 0.99, 2.66, 0.65, BLACHA_FRAME, BLACHA_TRIM,
				Head.GABLE if i % 2 == 0 else Head.HOOD, BLACHA_GLASS, Bars.CROSS)
	if court:
		kit_ledge(mid - 1.54, mid + 1.54, level + 4.67, 0.23, BLACHA_TRIM, 0.34)
	else:
		kit_ledge(0.18, width - 0.18, level + 4.75, 0.20, BLACHA_TRIM, 0.20)


## Only the outer stretches of the pavilion returns show past the wing roofs.
func _blacha_pavilion_return(width: float, level: float, north: bool) -> void:
	var rhythm := [-0.8, 1, 1, -2.6] if north else [-0.85, 1, -2.3]
	var bays := kit_rhythm(0.8, width - 0.8, rhythm)
	kit_casements(bays, [level + 6.45, level + 1.02], 2.33, 0.64, BLACHA_FRAME, BLACHA_GLASS, Bars.CROSS)
	for u: float in bays:
		if level - 3.55 > _blacha_face_ground(u):
			kit_casement(u, level - 3.48, 2.05, 0.55, BLACHA_FRAME, BLACHA_GLASS, Bars.TEE, true)


## The lower wing has a dressed row above a second row that emerges on the downhill side.
func _blacha_wing_face(ring: PackedVector2Array, i: int, top: float, rhythm: Array, roadside: bool) -> void:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = top - 6.4
	kit_night("public_dark", 6.4)
	var axes := kit_rhythm(0.42, width - 0.42, rhythm)
	kit_shade(0.12, width - 0.12, top - 0.42, 0.16, BLACHA_WALL)
	var sill := top - 4.47
	kit_casements(axes, [sill], 1.81, 0.53, BLACHA_FRAME, BLACHA_GLASS,
			Bars.CROSS if roadside else Bars.MULLION, roadside, BLACHA_TRIM if roadside else Color.TRANSPARENT)
	for i_bay in axes.size():
		var u := axes[i_bay]
		if roadside or i_bay % 3 == 0 or axes.size() == 1:
			kit_pediment(u, 0.79, top - 2.35, 0.29, BLACHA_TRIM, BLACHA_BASE, 0.12)
		if not roadside:
			continue
		var ground := _blacha_face_ground(u)
		if i_bay == 12 and ground < sill - 0.70:
			kit_door(u, ground + 0.06, minf(2.65, sill - ground - 0.60), 0.50, BLACHA_TRIM, BLACHA_FRAME.darkened(0.4))
		elif ground < sill - 1.53:
			var base := maxf(ground + 0.66, sill - 2.6)
			kit_casement(u, base, minf(1.12, sill - base - 0.23), 0.44, BLACHA_FRAME, BLACHA_GLASS, Bars.MULLION, false)
	if roadside:
		kit_ledge(0.23, axes[12] - 0.86, sill - 0.45, 0.16, BLACHA_TRIM, 0.16)
		kit_ledge(axes[12] + 0.86, width - 0.23, sill - 0.45, 0.16, BLACHA_TRIM, 0.16)


func _blacha_face_ground(u: float) -> float:
	var at := _w(u, 0.0)
	return map.terrain_height(at.x, at.y)


func _blacha_roof_fittings(pavilion: PackedVector2Array, ridge_n: Vector2, ridge_s: Vector2, eave: float) -> void:
	kit_front(ridge_n, ridge_s)
	_g = eave
	kit_night("public_dark", 6.2)
	for u: float in [0.13, _front_w - 0.13]:
		kit_chimney(u, 0.0, eave + 5.76, 1.21, BLACHA_TRIM, 0.74)
	for i: int in [1, 3]:
		var a := pavilion[i]
		var b := pavilion[(i + 1) % pavilion.size()]
		var out := _out(pavilion, a, b)
		for f: float in [0.23, 0.77]:
			kit_dormer(a.lerp(b, f) - out * 2.52, out, eave + 0.92, BLACHA_COPPER.darkened(0.24),
					BLACHA_COPPER.darkened(0.14), BLACHA_GLASS.darkened(0.2))


## The garden's sash heads share a common line. Oculi are visible only where the Library's
## lower wall clears the falling grade. The court above the palace wing shows a blind attic.
func _biblioteka_faces(ring: PackedVector2Array, deck: float) -> void:
	kit_cornice_ring(ring, deck - 0.44, BLACHA_TRIM, 0.34, 0.28)
	for i: int in [0, 1, 2]:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_g = deck - 12.65
		kit_night("public_dark", 12.65)
		kit_shade(0.20, width - 0.20, deck - 0.86, 0.17, BLACHA_WALL)
		if i == 2:
			var panels := kit_rhythm(1.0, width - 1.0, [1, -0.7, 1, -0.7, 1])
			kit_casements(panels, [deck - 2.1], 0.52, 0.44, BLACHA_FRAME, BLACHA_GLASS, Bars.NONE, false)
			kit_face(0.07)
			kit_lesenes(0.34, width - 0.34, deck - 5.2, deck - 0.95, 4, BLACHA_TRIM, 0.35)
			continue
		var rhythm := [1] if i == 1 else [1, 1, 1, 1, -0.14, 1, 1, 1, 1, -0.14, 1, 1, 1, 1, -0.14, 1, 1, 1, 1]
		var axes := kit_rhythm(0.65, width - 0.65, rhythm)
		kit_casements(axes, [deck - 5.0], 3.02, 0.75, BLACHA_FRAME, BLACHA_GLASS, Bars.CROSS, true, BLACHA_TRIM)
		kit_ledge(0.20, width - 0.20, deck - 6.61, 0.23, BLACHA_TRIM, 0.19)
		for u: float in axes:
			kit_ledge(u - 0.98, u + 0.98, deck - 1.60, 0.19, BLACHA_TRIM, 0.17)
			var low := deck - 10.56
			if i == 0 and _blacha_face_ground(u) < low - 0.43:
				var at := _w(u, 0.047)
				kit_round_window(at, _a, _b, low, low + 0.42, 0.41, BLACHA_TRIM, BLACHA_GLASS)
		if i == 1:
			kit_ledge(0.20, width - 0.20, deck - 10.6, 0.20, BLACHA_BASE, 0.16)
			kit_face(0.07)
			kit_lesenes(0.44, width - 0.44, deck - 6.36, deck - 0.93, 2, BLACHA_TRIM, 0.52)


## Where a wall's foot goes: the lowest ground along a to b, a metre under it.
func _zamek_foot(a: Vector2, b: Vector2) -> float:
	var lo := INF
	for k in 5:
		var p := a.lerp(b, float(k) / 4.0)
		lo = minf(lo, float(map.terrain_height(p.x, p.y)))
	return lo - 1.0


## The cream cornice at an eave along a to b (0.35 m tall, 0.45 m proud): its front and its top, through
## `_ledge` so the strips of two edges meeting at a corner don't overlap.
func _zamek_eave_band(a: Vector2, b: Vector2, out: Vector2, y: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var o := out * 0.45
	_wall(a + o, b + o, y - 0.35, y, out, ZAMEK_CREAM)
	_ledge(a, b, a + o, b + o, y, ZAMEK_CREAM)
	_mode = keep


## A wall face with the building shader's own windows (`M_MONUMENT`, no mesh per window): the cream
## plinth band to 1.1 m over the ground, the plaster `col` to the eave, the cornice. Never on a face
## that carries kit windows (the Roesslera lesson: two grids on one face).
func _zamek_face(a: Vector2, b: Vector2, out: Vector2, eave: float, col: Color) -> void:
	var foot := _zamek_foot(a, b)
	_g = foot + 1.0
	_mode = M_STONE
	_wall(a, b, foot, _g + 1.1, out, ZAMEK_PLINTH)
	_mode = M_MONUMENT
	_wall(a, b, _g + 1.1, eave, out, col)
	_mode = M_STONE
	_zamek_eave_band(a, b, out, eave)


## A's plan: the spec's quad with its river face 0.5 m inside the Vistula front's line, so it is never
## coplanar with the front's walls.
func _zamek_saxon_ring() -> PackedVector2Array:
	var fa := ZV_A.normalized()
	var fb := Vector2(fa.y, -fa.x)
	var line_o := ZV_O - fb * 0.5
	var s0: Vector2 = ZAMEK_SAXON[0]
	var s1: Vector2 = ZAMEK_SAXON[1]
	var s2: Vector2 = ZAMEK_SAXON[2]
	var s3: Vector2 = ZAMEK_SAXON[3]
	var ne: Vector2 = Geometry2D.line_intersects_line(s0, s1 - s0, line_o, fa)
	var se: Vector2 = Geometry2D.line_intersects_line(s2, s3 - s2, line_o, fa)
	return PackedVector2Array([s0, ne, se, s3])


## A polyline's points moved `d` metres away from its twin `other` (mitred at the corners): the
## roof's eave grown out of the wall.
func _zamek_grow(poly: Array, other: Array, d: float) -> PackedVector2Array:
	var res := PackedVector2Array()
	var n := poly.size()
	for i in n:
		var dir := Vector2.ZERO
		var first := Vector2.ZERO
		for e in [i - 1, i]:
			if e < 0 or e > n - 2:
				continue
			var pa: Vector2 = poly[e]
			var pb: Vector2 = poly[e + 1]
			var t := (pb - pa).normalized()
			var nn := Vector2(-t.y, t.x)
			var away: Vector2 = (pa + pb) * 0.5 - ((other[e] as Vector2) + (other[e + 1] as Vector2)) * 0.5
			if nn.dot(away) < 0.0:
				nn = -nn
			if first == Vector2.ZERO:
				first = nn
			dir += nn
		dir = dir.normalized()
		res.append((poly[i] as Vector2) + dir * (d / maxf(dir.dot(first), 0.3)))
	return res


## A roof slope a-b-c-d (two triangles, facing up) in the tile colour.
func _zamek_slope(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	for t: Array in [[a, b, c], [a, c, d]]:
		var p: Vector3 = t[0]
		var q: Vector3 = t[1]
		var r: Vector3 = t[2]
		var n := (q - p).cross(r - p).normalized()
		if n.y < 0.0:
			n = -n
		_tri(p, q, r, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The mass: wing A's walls and hip roof, the U's walls (the courtyard faces, B's north face; the west,
## south and east faces are the front passes') and its matched-polyline roof ring, and the collision.
func _zamek_mass(yard: float) -> void:
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_mode = M_STONE
	_g = yard
	var tile := Color(ZAMEK_ROOF)
	var saxon := _zamek_saxon_ring()
	var a_eave := yard + ZAMEK_EAVE
	var u_eave := yard + ZAMEK_U_EAVE
	# A: the north end and the west face north of B in cream with shader windows, the river face plain
	# behind the front, the south end plain (it stands inside wing E)
	_zamek_face(saxon[0], saxon[1], _out(saxon, saxon[0], saxon[1]), a_eave, ZAMEK_VISTULA)
	var west_b := Vector2(-621.0, -1567.7)
	_zamek_face(west_b, saxon[0], _out(saxon, west_b, saxon[0]), a_eave, ZAMEK_VISTULA)
	_g = yard
	_wall(saxon[1], saxon[2], _zamek_foot(saxon[1], saxon[2]), a_eave, _out(saxon, saxon[1], saxon[2]), ZAMEK_VISTULA)
	# the south end: its east part stands proud of wing E's face, so it carries windows too (4 Dec)
	_zamek_face(saxon[2], saxon[3], _out(saxon, saxon[2], saxon[3]), a_eave, ZAMEK_VISTULA)
	# the courtyard: its five faces, salmon with shader windows (A's, the NE edge, to A's eave)
	# the NE corner is where B's yard face meets A's west wall line (NW to the E corner): fix round 1
	var court := PackedVector2Array(ZAMEK_COURT)
	var e_court: Vector2 = court[2]
	var west_line: Vector2 = Geometry2D.line_intersects_line(saxon[0], e_court - saxon[0], Vector2(0.0, ZAMEK_COURT[1].y), Vector2(1.0, 0.0))
	court[1] = west_line
	for i in court.size():
		var ca := court[i]
		var cb := court[(i + 1) % court.size()]
		# B's yard face is cream (fix round 1), the others salmon
		_zamek_face(ca, cb, -_out(court, ca, cb), a_eave if i == 1 else u_eave, ZAMEK_VISTULA if i == 0 else ZAMEK_PLASTER)
	# B's north face from the turret's corner to A's west face
	_zamek_face(Vector2(-672.0, -1568.05), Vector2(-621.0, -1567.8), Vector2(0.0, -1.0), u_eave, ZAMEK_PLASTER)
	# A's hip roof: the quad grown 0.4 m, 17.0 m to a thin crest at 25.0 m
	_mode = M_STONE
	var cd := (ZAMEK_CREST_B - ZAMEK_CREST_A).normalized()
	var ce := Vector2(cd.y, -cd.x) * 0.1
	var crest := PackedVector2Array([ZAMEK_CREST_A - ce, ZAMEK_CREST_A + ce, ZAMEK_CREST_B + ce, ZAMEK_CREST_B - ce])
	# the roof's base: the quad with its SW corner at the courtyard's E corner, grown 0.4 m, so the west eave
	# never stands more than 0.4 m past the courtyard's NE to E wall
	var roof_base := PackedVector2Array([saxon[0], saxon[1], saxon[2], e_court])
	_frustum(_ring_out(roof_base, 0.4), a_eave, crest, yard + ZAMEK_CREST, tile, tile.darkened(0.06))
	_zamek_u_roof(yard, tile)
	# the collision: A, then the U's five wings (the courtyard stays open)
	_collide(saxon)
	for i in 5:
		_collide(PackedVector2Array([ZAMEK_U_OUT[i], ZAMEK_U_OUT[i + 1], ZAMEK_U_IN[i + 1], ZAMEK_U_IN[i]]))


## The U's roof: one ring of slopes from the matched polylines, the ridge at R_i = (outer_i + inner_i) / 2,
## the outer edge grown 0.4 m out and the inner 0.4 m into the yard; hips at the outer corners, valleys
## at the courtyard's, and two closed end gables that stand under A's roof.
func _zamek_u_roof(yard: float, tile: Color) -> void:
	_mode = M_STONE
	var n := ZAMEK_U_OUT.size()
	var ey := yard + ZAMEK_U_EAVE
	var ry := yard + ZAMEK_U_RIDGE
	var outer := _zamek_grow(ZAMEK_U_OUT, ZAMEK_U_IN, 0.4)
	var inner := _zamek_grow(ZAMEK_U_IN, ZAMEK_U_OUT, 0.4)
	var ridge: Array[Vector3] = []
	for i in n:
		var r := ((ZAMEK_U_OUT[i] as Vector2) + (ZAMEK_U_IN[i] as Vector2)) * 0.5
		ridge.append(Vector3(r.x, ry, r.y))
	for i in n - 1:
		_zamek_slope(Vector3(outer[i].x, ey, outer[i].y), Vector3(outer[i + 1].x, ey, outer[i + 1].y), ridge[i + 1], ridge[i], tile)
		_zamek_slope(Vector3(inner[i + 1].x, ey, inner[i + 1].y), Vector3(inner[i].x, ey, inner[i].y), ridge[i], ridge[i + 1], tile.darkened(0.03))
	for end: Array in [[0, 1], [n - 1, n - 2]]:
		var i: int = end[0]
		var o: Vector2 = ZAMEK_U_OUT[i]
		var inn: Vector2 = ZAMEK_U_IN[i]
		var po := Vector3(o.x, ey, o.y)
		var pi := Vector3(inn.x, ey, inn.y)
		var toward: Vector3 = ridge[i] - ridge[end[1]]
		var nrm := (pi - po).cross(ridge[i] - po).normalized()
		if nrm.dot(toward) < 0.0:
			nrm = -nrm
		_tri(po, pi, ridge[i], nrm, tile.darkened(0.08), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Wing E's river face (O3 to O4, south of the Vistula front), in the Vistula front's colours: a
## rusticated ground floor to 4.6 m, a cream band, cream walls to the eave under a cream cornice, and
## three rows of kit windows over the ground floor's (spec section 3). Kit windows, so the wall is
## plain (M_STONE, never the shader's grid on it).
func _zamek_e_front(yard: float) -> void:
	# The face runs on past O4 to the Saxon wing's south end, where the Vistula front's south risalit
	# stands, so no notch opens between them (F 2026-11-26, "the hole" by the rotunda: O4 to O5 turns
	# in to the yard and had no wall, so A's plain south end showed through).
	var saxon := _zamek_saxon_ring()
	var o3: Vector2 = ZAMEK_U_OUT[3]
	var o4: Vector2 = ZAMEK_U_OUT[4]
	# never null: the ring's corners are constants and the two lines cross at about 75 degrees
	var end: Vector2 = Geometry2D.line_intersects_line(o3, o4 - o3, saxon[2], saxon[3] - saxon[2])
	var len := kit_front(o3, end)
	# the notch's roof: the east slope carried on from O4 to the new end, up to the ridge over O4
	var ey := yard + ZAMEK_U_EAVE
	var rr := (o4 + (ZAMEK_U_IN[4] as Vector2)) * 0.5
	var ga: Vector2 = _zamek_grow(ZAMEK_U_OUT, ZAMEK_U_IN, 0.4)[4]  # the ring's own eave corner: one shared edge
	var gb := end + _b * 0.4
	_mode = M_STONE
	var pa := Vector3(ga.x, ey, ga.y)
	var pb := Vector3(gb.x, ey, gb.y)
	var pc := Vector3(rr.x, yard + ZAMEK_U_RIDGE, rr.y)
	var nrm := (pb - pa).cross(pc - pa).normalized()
	if nrm.y < 0.0:
		nrm = -nrm
	_tri(pa, pb, pc, nrm, Color(ZAMEK_ROOF), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = M_STONE
	_g = yard
	var top := yard + ZAMEK_U_EAVE
	var a := _w(0.0, 0.0)
	var b := _w(len, 0.0)
	var foot := _zamek_foot(a, b)
	_wall(a, b, foot, yard + 4.6, _b, ZV_RUSTIC)
	_wall(a, b, yard + 4.6, top, _b, ZAMEK_VISTULA)
	kit_face(0.0)
	kit_bands(0.0, len, foot, yard + 4.4, 0.55, ZV_RUSTIC)
	kit_ledge(0.0, len, yard + 4.45, 0.4, ZAMEK_CREAM, 0.14)
	kit_ledge(0.0, len, yard + 10.7, 0.3, ZAMEK_CREAM, 0.1)
	kit_cornice(0.0, len, top, ZAMEK_CREAM, 0.6, 0.7)
	for u: float in _spread(0.0, len, roundi(len / ZAMEK_BAY)):
		kit_window(u, yard + 1.4, 1.6, Win.SILL, ZAMEK_CREAM, ZV_GLASS, 0.55)
		kit_window(u, yard + 5.2, 2.6, Win.PEDIMENT, ZAMEK_CREAM, ZV_GLASS, 0.62)
		kit_window(u, yard + 9.0, 2.2, Win.SILL_HEAD, ZAMEK_CREAM, ZV_GLASS, 0.58)
		kit_window(u, yard + 12.4, 1.5, Win.FRAMED, ZAMEK_CREAM, ZV_GLASS, 0.5)
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_face = 0.0


## The three smaller towers seen over the roofs: the south-east corner tower (shader windows, cream
## quoins, a copper square bell, a lantern, a gilt spire), the Grodzka Tower (a bulb, an open lantern,
## an onion, a spire) and the north wing tower (a copper pyramid and a gilt ball).
func _zamek_towers(yard: float) -> void:
	var none := Color(0, 0, 0, 0)
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_mode = M_STONE
	# the SE tower (fix round 1: 9.5 m square, east and south faces of the projection, to 11.0 m over the
	# yard: it stands on the low slope), from the low ground. The south wing's outer wall east of the
	# south front (x -604.7 to O3) is the mass's, a shader face, since the tower no longer hides it.
	_zamek_face(Vector2(-604.7, -1473.5), ZAMEK_U_OUT[3], Vector2(0, 1), yard + ZAMEK_U_EAVE, ZAMEK_PLASTER)
	var r := ZAMEK_SE_TOWER
	var x0 := r.position.x
	var x1 := r.end.x
	var z0 := r.position.y
	var z1 := r.end.y
	var top := yard + 11.0
	var ring := PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])
	_zamek_face(Vector2(x1, z0), Vector2(x1, z1), Vector2(1, 0), top, ZAMEK_PLASTER)
	_zamek_face(Vector2(x1, z1), Vector2(x0, z1), Vector2(0, 1), top, ZAMEK_PLASTER)
	_zamek_face(Vector2(x0, z1), Vector2(x0, z0), Vector2(-1, 0), top, ZAMEK_PLASTER)
	_zamek_face(Vector2(x0, z0), Vector2(x1, z0), Vector2(0, -1), top, ZAMEK_PLASTER)
	_mode = M_STONE
	var foot := _zamek_foot(Vector2(x0, z1), Vector2(x1, z1))
	for c: Vector2 in ring:
		_lbox(c.x, c.y, 0.35, 0.35, foot, top, ZAMEK_CREAM)
	kit_cornice_ring(ring, top, ZAMEK_CREAM, 0.35, 0.45)
	var cx := r.get_center().x
	var cz := r.get_center().y
	var tile := Color(ZAMEK_COPPER)
	var sq := func(h: float) -> PackedVector2Array:
		return PackedVector2Array([Vector2(cx - h, cz - h), Vector2(cx + h, cz - h), Vector2(cx + h, cz + h), Vector2(cx - h, cz + h)])
	var bell := PackedVector2Array([Vector2(x0 - 0.3, z0 - 0.3), Vector2(x1 + 0.3, z0 - 0.3), Vector2(x1 + 0.3, z1 + 0.3), Vector2(x0 - 0.3, z1 + 0.3)])
	_frustum(bell, top, sq.call(3.6), yard + 13.2, tile)
	_frustum(sq.call(3.6), yard + 13.2, sq.call(0.9), yard + 16.0, tile.lightened(0.03), tile.darkened(0.05))
	_mode = M_GOLD
	var cc := Vector2(cx, cz)
	_prism(_circle(cc, 0.5, 6), yard + 16.0, yard + 16.9, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	_prism(_circle(cc, 0.07, 6), yard + 16.8, yard + 17.2, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	_mode = M_STONE
	_collide(ring)
	# the Grodzka Tower: a 7 m shaft square to wing E, to 25.0 m
	var ga: Vector2 = ((ZAMEK_U_IN[4] as Vector2) - (ZAMEK_U_IN[3] as Vector2)).normalized()
	_o = ZAMEK_GRODZKA
	_a = ga
	_b = Vector2(-ga.y, ga.x)
	var gtop := yard + 25.0
	_lbox(0.0, 0.0, 3.5, 3.5, yard + 15.4, gtop, ZAMEK_PLASTER)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(su * 3.5, sv * 3.5, 0.35, 0.35, yard + 15.4, gtop, ZAMEK_CREAM)
	kit_cornice_ring(_rect(0.0, 0.0, 3.5, 3.5), gtop, ZAMEK_CREAM, 0.35, 0.45)
	_zamek_shaft_lights(ZAMEK_GRODZKA, ga, 3.5, [yard + 18.0, yard + 21.5], 1.8, 0.5)
	_frustum(_circle(ZAMEK_GRODZKA, 3.7, 8), gtop + 0.35, _circle(ZAMEK_GRODZKA, 3.9, 8), yard + 25.6, tile.darkened(0.04))
	for prof: Array in [[3.9, 25.6, 4.2, 26.8], [4.2, 26.8, 1.4, 29.0]]:
		_frustum(_circle(ZAMEK_GRODZKA, float(prof[0]), 8), yard + float(prof[1]), _circle(ZAMEK_GRODZKA, float(prof[2]), 8),
				yard + float(prof[3]), tile, tile.lightened(0.04) if float(prof[3]) > 28.0 else none)
	_prism(_circle(ZAMEK_GRODZKA, 1.2, 8), yard + 29.0, yard + 31.6, ZAMEK_CREAM, ZAMEK_CREAM.darkened(0.08), M_MONUMENT, M_STONE)
	_mode = M_STONE
	var onion := [[1.5, 31.6], [1.9, 32.1], [1.2, 32.6], [0.3, 33.0]]
	for k in onion.size() - 1:
		_frustum(_circle(ZAMEK_GRODZKA, float(onion[k][0]), 8), yard + float(onion[k][1]),
				_circle(ZAMEK_GRODZKA, float(onion[k + 1][0]), 8), yard + float(onion[k + 1][1]), tile)
	_prism(_circle(ZAMEK_GRODZKA, 0.08, 6), yard + 32.9, yard + 35.5, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	_prism(_circle(ZAMEK_GRODZKA, 0.3, 6), yard + 34.2, yard + 34.7, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	# the north wing tower, a cream gabled risalit on B's yard face (fix round 1): the 4.5 m shaft out of
	# the roof to 18.9 m, a copper pyramid to 22.0 m under the 22.8 m ridge, a small gilt ball
	_mode = M_STONE
	_o = ZAMEK_NORTH_TOWER
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	var ntop := yard + 18.9
	_lbox(0.0, 0.0, 2.25, 2.25, yard + 15.0, ntop, ZAMEK_VISTULA)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(su * 2.25, sv * 2.25, 0.3, 0.3, yard + 15.0, ntop, ZAMEK_CREAM)
	kit_cornice_ring(_rect(0.0, 0.0, 2.25, 2.25), ntop - 0.5, ZAMEK_CREAM, 0.3, 0.4)
	_zamek_shaft_lights(ZAMEK_NORTH_TOWER, Vector2(1, 0), 2.25, [yard + 17.4], 0.9, 0.3)
	_mode = M_STONE
	_pyramid(_rect(0.0, 0.0, 2.5, 2.5), ntop, yard + 22.0, tile)
	_mode = M_GOLD
	_prism(_circle(ZAMEK_NORTH_TOWER, 0.3, 6), yard + 22.0, yard + 22.5, ZAMEK_GILT, ZAMEK_GILT, M_GOLD, M_GOLD)
	_mode = M_STONE
	_o = Vector2.ZERO
	_face = 0.0


## One framed kit window per face of a square tower of half width `half` round `c`, its first axis
## along `a`, at each sill in `sills`.
func _zamek_shaft_lights(c: Vector2, a: Vector2, half: float, sills: Array, h: float, hw: float) -> void:
	var b := Vector2(-a.y, a.x)
	for n: Vector2 in [a, b, -a, -b]:
		_o = c + n * half
		_b = n
		_a = Vector2(-n.y, n.x)
		_face = 0.0
		for y: float in sills:
			kit_window(0.0, y, h, Win.FRAMED, ZAMEK_CREAM, ZAMEK_PANE, hw)
	_face = 0.0


## The roof's small things: white chimneys (one every 8 m along A's crest and the U's ridge, 1.2 m off it
## on alternate sides, 1.4 m over the ridge, the base 1.5 m under the slope) and 18 dormers on the
## courtyard slopes of the north and south wings.
func _zamek_roof_details(yard: float) -> void:
	_mode = M_STONE
	var saxon := _zamek_saxon_ring()
	var keep_out: Array[Vector2] = [ZAMEK_GRODZKA, ZAMEK_NORTH_TOWER, ZAMEK_SE_TOWER.get_center(), ZAMEK_CLOCK]
	for t: Vector2 in ZAMEK_TURRETS:
		keep_out.append(t)
	var ridges: Array = [[ZAMEK_CREST_A, ZAMEK_CREST_B, ZAMEK_CREST, 0.75, false]]
	for i in 4:
		ridges.append([((ZAMEK_U_OUT[i] as Vector2) + (ZAMEK_U_IN[i] as Vector2)) * 0.5,
				((ZAMEK_U_OUT[i + 1] as Vector2) + (ZAMEK_U_IN[i + 1] as Vector2)) * 0.5, ZAMEK_U_RIDGE, 0.9, true])
	var k := 0
	for rd: Array in ridges:
		var p0: Vector2 = rd[0]
		var p1: Vector2 = rd[1]
		var len := p0.distance_to(p1)
		var d := (p1 - p0) / len
		var s := 4.0
		while s < len - 3.0:
			var q := p0 + d * s + Vector2(-d.y, d.x) * (1.2 if k % 2 == 0 else -1.2)
			k += 1
			s += 8.0
			var blocked := bool(rd[4]) and Geometry2D.is_point_in_polygon(q, saxon)
			for t: Vector2 in keep_out:
				if q.distance_to(t) < 4.0 + (4.0 if t == ZAMEK_SE_TOWER.get_center() else 0.0):
					blocked = true
			if blocked:
				continue
			var ridge_y: float = yard + float(rd[2])
			_o = q
			_a = d
			_b = Vector2(-d.y, d.x)
			_lbox(0.0, 0.0, 0.65, 0.35, ridge_y - float(rd[3]) - 1.5, ridge_y + 1.4, ZAMEK_CHIMNEY)
			_lbox(0.0, 0.0, 0.78, 0.48, ridge_y + 1.4, ridge_y + 1.58, ZAMEK_CHIMNEY.darkened(0.08))
	# the dormers: 9 on each yard slope, from 6 m in from the wing's ends, 40 % up the slope
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	for wing: Array in [[0, 1, 44.0], [2, 3, 53.5]]:
		var ia := wing[0] as int
		var ib := wing[1] as int
		var i_a: Vector2
		var i_b: Vector2
		var r_a: Vector2
		var r_b: Vector2
		if ia == 0:  # the north wing: from the yard's NW corner along the inner edge towards A
			i_a = ZAMEK_U_IN[1]
			i_b = ZAMEK_U_IN[0]
			r_a = ((ZAMEK_U_OUT[1] as Vector2) + (ZAMEK_U_IN[1] as Vector2)) * 0.5
			r_b = ((ZAMEK_U_OUT[0] as Vector2) + (ZAMEK_U_IN[0] as Vector2)) * 0.5
		else:  # the south wing: from the SW corner east
			i_a = ZAMEK_U_IN[2]
			i_b = ZAMEK_U_IN[3]
			r_a = ((ZAMEK_U_OUT[2] as Vector2) + (ZAMEK_U_IN[2] as Vector2)) * 0.5
			r_b = ((ZAMEK_U_OUT[3] as Vector2) + (ZAMEK_U_IN[3] as Vector2)) * 0.5
		var edge_len := i_a.distance_to(i_b)
		var run := float(wing[2])
		for m in 9:
			var dist := 6.0 + (run - 12.0) * float(m) / 8.0
			var s := dist / edge_len
			var pin := i_a.lerp(i_b, s)
			var pr := r_a.lerp(r_b, s)
			var out := (pin - pr).normalized()
			var at := (pin + out * 0.4).lerp(pr, 0.4)
			if at.distance_to(ZAMEK_NORTH_TOWER) < 3.4:
				# the one the north tower stands on is left out: any other spot on B's slope runs into the
				# valleys of A's roof or the wing's end (a coplanar hip), so B keeps 8 (escalated)
				continue
			kit_dormer(at, out, yard + ZAMEK_U_EAVE + 0.4 * (ZAMEK_U_RIDGE - ZAMEK_U_EAVE), ZAMEK_DORMER, ZAMEK_CREAM.lightened(0.05), ZAMEK_PANE)
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_face = 0.0


## A flat strip between two parallel segments (a cornice's top), through `_cap` so the strips of
## two edges meeting at a corner don't overlap (z-fight).
func _ledge(a: Vector2, b: Vector2, c: Vector2, d: Vector2, y: float, col: Color) -> void:
	var quad := PackedVector2Array([a, b, d, c])
	if Geometry2D.is_polygon_clockwise(quad):
		quad.reverse()
	_cap(quad, y, col)


## The Clock Tower: the shaft (0.3 m proud of the mapped one) with cream quoins and string
## courses, the gate to the courtyard, the balcony (stone slab, iron rail) two thirds up, a dial on every face, the
## cornice with a gilt frieze, then the helm: the copper onion, the open lantern, a second onion,
## the spire with two gilt balls and a flag (56 m).
func _zamek_clock_tower() -> void:
	_o = ZAMEK_CLOCK
	_a = ZAMEK_FRONT
	_b = Vector2(_a.y, -_a.x)  # out of the front, west to Plac Zamkowy
	var sq := _w(0.0, 9.0)
	var g: float = map.terrain_height(sq.x, sq.y)
	_g = g
	var wall := Color(ZAMEK_WALL)
	var h := 4.6
	# the shaft plain, then the shader's windows on the three faces that carry no kit windows (the
	# west face has its own kit windows: never two grids on one face, the Roesslera lesson)
	_lbox(0.0, 0.0, h, h, g - 0.6, g + 29.5, wall, M_STONE, wall)
	_mode = M_MONUMENT
	_wall(_w(h + 0.02, -h), _w(h + 0.02, h), g + 6.4, g + 29.5, _a, wall)
	_wall(_w(-h - 0.02, h), _w(-h - 0.02, -h), g + 6.4, g + 29.5, -_a, wall)
	_wall(_w(h, -h - 0.02), _w(-h, -h - 0.02), g + 6.4, g + 29.5, -_b, wall)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(su * h, sv * h, 0.45, 0.45, g + 0.3, g + 29.5, ZAMEK_CREAM, M_STONE, ZAMEK_CREAM)
	for y: float in [12.6, 19.0]:
		_lbox(0.0, 0.0, h + 0.2, h + 0.2, g + y, g + y + 0.45, ZAMEK_CREAM, M_STONE, ZAMEK_CREAM)
	# the gate: a cream rusticated surround, the dark passage
	_mode = M_STONE
	_wall(_w(-2.8, h + 0.05), _w(2.8, h + 0.05), g - 0.3, g + 6.4, _b, ZAMEK_CREAM)
	_wall(_w(-2.0, h + 0.1), _w(2.0, h + 0.1), g - 0.3, g + 5.0, _b, ZAMEK_GATE)
	_lbox(0.0, h + 0.15, 0.7, 0.15, g + 5.4, g + 6.2, ZAMEK_GILT, M_STONE, ZAMEK_GILT)
	# the balcony on the square's side: a cream stone slab resting on the upper string course (its
	# underside at the course's top, so it reads as part of the shaft, not stuck on), the iron railing
	# over it (F 2026-11-26: the old black slab floated half a metre over the course)
	kit_face(h)
	kit_balcony(0.0, g + 19.71, 1.5, Balcony.IRON, ZAMEK_IRON, ZAMEK_CREAM, 0.8)
	# the west face's windows (the reviewer's fix): one per stage between the string courses, over the
	# gate's cornice, 1.0 x 2.0 m framed, and a door window over the balcony
	for sill: float in [8.4, 14.8]:
		kit_window(0.0, g + sill, 2.0, Win.FRAMED, ZAMEK_CREAM.lightened(0.08), ZAMEK_PANE, 0.5)
	kit_window(0.0, g + 20.3, 1.1, Win.FRAMED, ZAMEK_CREAM.lightened(0.08), ZAMEK_PANE, 0.5)
	kit_face(0.0)
	# the dials, one on each face
	for f: Vector2 in [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)]:
		var nrm := _a * f.x + _b * f.y
		_zamek_clock(_w(f.x * (h + 0.02), f.y * (h + 0.02)), g + 24.0, nrm)
	_lbox(0.0, 0.0, h + 0.4, h + 0.4, g + 29.5, g + 30.3, ZAMEK_CREAM, M_STONE, ZAMEK_CREAM)
	_lbox(0.0, 0.0, h + 0.15, h + 0.15, g + 30.3, g + 30.7, ZAMEK_GILT, M_STONE, ZAMEK_GILT)
	# the helm
	var c := ZAMEK_CLOCK
	_mode = M_STONE
	var prof := [[4.4, 30.7], [4.4, 32.0], [5.0, 33.6], [4.6, 35.2], [3.2, 37.0], [1.9, 38.4]]
	for k in prof.size() - 1:
		_frustum(_circle(c, float(prof[k][0]), 8), g + float(prof[k][1]), _circle(c, float(prof[k + 1][0]), 8),
				g + float(prof[k + 1][1]), ZAMEK_COPPER.lightened(0.03 * k), ZAMEK_COPPER)
	_prism(_circle(c, 1.8, 8), g + 38.4, g + 42.0, ZAMEK_CREAM, Color(0, 0, 0, 0), M_MONUMENT)
	_prism(_circle(c, 2.05, 8), g + 42.0, g + 42.4, ZAMEK_CREAM, ZAMEK_COPPER, M_STONE, M_STONE)
	_mode = M_STONE
	var cap := [[1.6, 42.4], [2.1, 43.4], [1.6, 44.6], [0.6, 45.8], [0.2, 46.4]]
	for k in cap.size() - 1:
		_frustum(_circle(c, float(cap[k][0]), 8), g + float(cap[k][1]), _circle(c, float(cap[k + 1][0]), 8),
				g + float(cap[k + 1][1]), ZAMEK_COPPER, ZAMEK_COPPER)
	_prism(_circle(c, 0.14, 4), g + 46.4, g + 55.6, ZAMEK_COPPER, ZAMEK_COPPER, M_STONE, M_STONE)
	for y: float in [49.6, 55.6]:
		_prism(_circle(c, 0.42, 6), g + y, g + y + 0.75, ZAMEK_GILT, ZAMEK_GILT, M_STONE, M_STONE)
	_wall(c + _a * 0.15, c + _a * 1.6, g + 53.6, g + 54.6, _b, ZAMEK_COPPER)
	_wall(c + _a * 1.6, c + _a * 0.15, g + 53.6, g + 54.6, -_b, ZAMEK_COPPER)
	_o = ZAMEK_CLOCK
	_collide(_rect(0.0, 0.0, h, h))


## One face of the Clock Tower's clock (Zegar Wieży Zygmuntowskiej, the oldest in Warsaw's public
## spaces): a square cream stone panel on the plaster so it reads from the square, a gilt rim, a
## cream face with dark numerals, and the hands at ten past ten. `n` points out of the face.
func _zamek_clock(c: Vector2, y: float, n: Vector2) -> void:
	var side := Vector2(-n.y, n.x)
	_mode = M_STONE
	var pa := c - side * 2.5 + n * 0.06
	var pb := c + side * 2.5 + n * 0.06
	_wall(pa, pb, y - 2.5, y + 2.5, n, ZAMEK_CREAM)
	var pa2 := c - side * 2.1 + n * 0.11
	var pb2 := c + side * 2.1 + n * 0.11
	_wall(pa2, pb2, y - 2.1, y + 2.1, n, ZAMEK_GILT.darkened(0.15))
	_dial(c + n * 0.14, y, n, 1.95, Color("#f4ecd6"), Color("#2a2220"))
	# the hands: hour towards ten, minute towards two, as thin dark bars from the middle
	var n3 := Vector3(n.x, 0.0, n.y)
	var s3 := Vector3(side.x, 0.0, side.y)
	var mid := Vector3(c.x, y, c.y) + n3 * 0.36
	for hand: Array in [[0.55, 0.83, 1.0, 0.1], [-0.5, 0.87, 1.55, 0.07]]:
		var dir := s3 * float(hand[0]) + Vector3.UP * float(hand[1])
		var wide := dir.cross(n3).normalized() * float(hand[3])
		var lift := n3 * (0.04 if float(hand[0]) < 0.0 else 0.0)  # the minute hand over the hour hand
		var tip := mid + lift + dir.normalized() * float(hand[2])
		_quad(mid + lift - wide, mid + lift + wide, tip + wide * 0.4, tip - wide * 0.4, n3, Color("#2a2220"))


## A corner turret of the west front: a square shaft out of the roof with cream quoins, a
## cornice, a bulbous copper cap, a small open lantern, a cap and a spire with a gilt ball (31 m).
func _zamek_turret(c: Vector2) -> void:
	_o = c
	_a = ZAMEK_FRONT
	_b = Vector2(_a.y, -_a.x)
	var sq := _w(0.0, 7.0)
	var g: float = map.terrain_height(sq.x, sq.y)
	_g = g
	var wall := Color(ZAMEK_WALL)
	_lbox(0.0, 0.0, 2.25, 2.25, g - 0.5, g + 20.5, wall, M_MONUMENT, wall)  # from the ground, inside the mass
	_collide(_rect(0.0, 0.0, 2.25, 2.25))
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(su * 2.25, sv * 2.25, 0.3, 0.3, g + 11.0, g + 20.5, ZAMEK_CREAM, M_STONE, ZAMEK_CREAM)
	_lbox(0.0, 0.0, 2.55, 2.55, g + 20.5, g + 21.1, ZAMEK_CREAM, M_STONE, ZAMEK_CREAM)
	_mode = M_STONE
	var prof := [[2.1, 21.1], [2.6, 22.3], [2.2, 23.4], [1.2, 24.5], [0.75, 25.0]]
	for k in prof.size() - 1:
		_frustum(_circle(c, float(prof[k][0]), 8), g + float(prof[k][1]), _circle(c, float(prof[k + 1][0]), 8),
				g + float(prof[k + 1][1]), ZAMEK_COPPER.lightened(0.03 * k), ZAMEK_COPPER)
	_prism(_circle(c, 0.7, 6), g + 25.0, g + 26.6, ZAMEK_CREAM, Color(0, 0, 0, 0), M_STONE)
	_frustum(_circle(c, 0.9, 6), g + 26.6, _circle(c, 0.15, 6), g + 28.2, ZAMEK_COPPER)
	_prism(_circle(c, 0.08, 4), g + 28.2, g + 30.6, ZAMEK_COPPER, ZAMEK_COPPER, M_STONE, M_STONE)
	_prism(_circle(c, 0.3, 6), g + 29.2, g + 29.8, ZAMEK_GILT, ZAMEK_GILT, M_STONE, M_STONE)


## The tubs of the Upper Garden's terrace (Krajobraz's design: "a row of tubs with spherical trees
## marks the terrace edges"): one every 4 m along the Vistula front.
func _zamek_tubs() -> void:
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	var a: Vector2 = ZAMEK_TUBS[0]
	var b: Vector2 = ZAMEK_TUBS[1]
	var n := maxi(int(a.distance_to(b) / 4.0), 1)
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		_tub(p, float(map.terrain_height(p.x, p.y)), k)


## A garden tub with a ball-headed tree (a clipped maple on a bare stem): a painted barrel with a
## white rim, the stem, the ball.
const TUB_PAINT := [Color("#b8473a"), Color("#4c6b4a"), Color("#4c6b4a")]
const TUB_RIM := Color("#efece4")
const TUB_LEAF := Color("#4f7f36")
const TUB_BARK := Color("#5a4636")


func _tub(p: Vector2, g: float, k: int) -> void:
	_g = g
	var none := Color(0, 0, 0, 0)
	_prism(_square(p, 0.45), g, g + 0.6, TUB_PAINT[k % TUB_PAINT.size()], none, M_STONE)
	_prism(_square(p, 0.48), g + 0.6, g + 0.78, TUB_RIM, TUB_BARK, M_STONE, M_STONE)
	_prism(_square(p, 0.06), g + 0.78, g + 2.0, TUB_BARK, none, M_STONE)
	_mode = M_STONE
	_frustum(_circle(p, 0.35, 6), g + 1.9, _circle(p, 0.78, 6), g + 2.45, TUB_LEAF.darkened(0.08))
	_frustum(_circle(p, 0.78, 6), g + 2.45, _circle(p, 0.32, 6), g + 3.05, TUB_LEAF, TUB_LEAF.lightened(0.06))


# --- Arkady Kubickiego and the castle gardens ---------------------------------------------------

## Kubicki's Arcades (Jakub Kubicki, 1818-1821) under the castle's Vistula terrace, and the gardens
## Ogród Park Krajobraz restored on and below them (krajobraz.com.pl/projekt/zamek-krolewski: the
## Upper Garden on the arcades' vault, 2015; the Lower Garden down to Wisłostrada, 2019). The
## mapped building stood as a grey box; the model is the arcade wall facing the Lower Garden in
## terracotta plaster with cream-ringed round arches every 12 m, a cream cornice and an iron
## railing, the white stone portal block in the middle, and the Upper Garden's lawn on its top at
## the terrace's level; then tubbed ball trees along the terrace edge and white vases on pedestals
## round the Lower Garden's sunken lawn carpet (its grass is map_builder's LAWN_CARPETS). The
## gardens' hedges, paths and flowerbeds are the map's own; the fountains are park_details'.
## Spec docs/landmarks/specs/zamek.md "Gardens".
const ARK_PLASTER := Color("#c8693f")
const ARK_STONE := Color("#e4dfd2")
const ARK_LAWN := Color("#74a24c")
const ARK_DARK := Color("#3a2c26")
const ARK_GRAVEL := Color("#cfcbc0")
const ARK_WATER := Color("#5ea8d8")
## The Upper Garden's big fountain (a tulip bowl in a round basin), on the vault.
const ARK_FOUNTAIN := Vector2(-556.8, -1585.8)
## The portal block's middle (the mapped outline's bump on its east side).
const ARK_PORTAL := Vector2(-546.9, -1590.0)
## The Lower Garden's white vases, both long sides of the lawn carpet: on the round beds the map
## has there (map_builder draws their rings low, GARDEN_RINGS).
const ARK_VASES := [Vector2(-520.4, -1580.7), Vector2(-507.6, -1585.8), Vector2(-492.3, -1591.9),
		Vector2(-478.1, -1597.4), Vector2(-463.5, -1603.2), Vector2(-449.0, -1608.9), Vector2(-534.4, -1614.5),
		Vector2(-521.6, -1619.5), Vector2(-506.2, -1625.6), Vector2(-492.0, -1631.2), Vector2(-477.5, -1637.0),
		Vector2(-462.8, -1642.7)]
## Fountains on the ground (in the map's basin rings): the Upper Garden's small one by the castle
## and the one in the Lower Garden's west hedge quarter; centre, water radius.
const ARK_POOLS := [[Vector2(-585.5, -1574.5), 1.0], [Vector2(-537.5, -1656.4), 2.0]]
## The site's reach: the arcades and both gardens (the sectors build what lies in it).
const ARK_BOX := Rect2(-612.0, -1700.0, 162.0, 215.0)


func _find_arkady() -> void:
	var outline := _landmark("Arkady Kubickiego")
	if outline.size() < 3:
		return
	_add_site("arkady", [outline])
	if not sites.is_empty() and sites[-1]["key"] == "arkady":
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).merge(ARK_BOX)


func _build_arkady(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	if ring.size() < 3:
		return
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	var n := ring.size()
	# the two levels: the Lower Garden at the wall's foot, the terrace on its top
	var low := INF
	var up := -INF
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		if p.distance_to(q) < 0.5:
			continue
		var out := _out(ring, p, q)
		var m := (p + q) * 0.5
		if out.x > 0.3:
			low = minf(low, map.terrain_height(m.x + out.x * 3.0, m.y + out.y * 3.0))
		elif out.x < -0.3:
			up = maxf(up, map.terrain_height(m.x + out.x * 6.0, m.y + out.y * 6.0))
	if low == INF:
		low = _ground_under(ring)
	if up == -INF:
		up = low
	var top := maxf(up + 0.15, low + 7.5)
	_g = low
	var run := 0.0
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		var len := p.distance_to(q)
		if len < 0.3:
			continue
		var out := _out(ring, p, q)
		var foot: float = minf(map.terrain_height(p.x + out.x, p.y + out.y), map.terrain_height(q.x + out.x, q.y + out.y)) - 0.5
		var portal := ((p + q) * 0.5).distance_to(ARK_PORTAL) < 9.5
		var face := ARK_STONE if portal else ARK_PLASTER
		_mode = M_STONE
		_wall(p, q, foot, top - 0.7, out, face if out.x > 0.3 else ARK_PLASTER.darkened(0.06), run)
		_wall(p + out * 0.25, q + out * 0.25, top - 0.7, top, out, ARK_STONE, run)
		_ledge(p, q, p + out * 0.25, q + out * 0.25, top, ARK_STONE)
		if out.x > 0.3:
			# the arches: round-headed, ringed in cream, one every 12 m (a big one in the portal)
			if portal and len > 4.0:
				_ark_arch(p, q, out, len * 0.5, 3.5, foot + 0.5, minf(top - 1.2, foot + 6.8))
			elif len >= 8.0:
				var count := maxi(floori(len / 12.0), 1)
				for k in count:
					_ark_arch(p, q, out, (k + 0.5) * len / count, 3.0, foot + 0.5, minf(top - 1.5, foot + 5.5))
			# the railing on the edge, a post at each end
			var ra := p + out * 0.1
			var rb := q + out * 0.1
			for post: Vector2 in [ra, rb]:
				_prism(_square(post, 0.05), top, top + 1.0, ZAMEK_IRON, ZAMEK_IRON, M_STONE, M_STONE)
			for side: float in [1.0, -1.0]:
				_wall(ra if side > 0.0 else rb, rb if side > 0.0 else ra, top + 0.9, top + 1.0, out * side, ZAMEK_IRON)
				_wall(ra if side > 0.0 else rb, rb if side > 0.0 else ra, top, top + 0.12, out * side, ZAMEK_IRON)
		run += len
	# the Upper Garden on the vault: where the terrain has no terrace (the cloud's flat ground) the
	# vault gets a lawn of its own; the gravel walk along the edge always (it hides the terrain's
	# slope down to the wall's top)
	if top > up + 1.0:
		_cap(ring, top + 0.01, ARK_LAWN)
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		if p.distance_to(q) < 0.3:
			continue
		var out := _out(ring, p, q)
		if out.x > 0.3:
			_ledge(p, q, p - out * 3.5, q - out * 3.5, top + 0.06, ARK_GRAVEL)
	_ark_fountain(ARK_FOUNTAIN, top)
	# tubs along the terrace edge, 3 m in from the railing, one every 10 m
	var tub_k := 0
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		var len := p.distance_to(q)
		var out := _out(ring, p, q)
		if out.x <= 0.3 or len < 10.0 or ((p + q) * 0.5).distance_to(ARK_PORTAL) < 9.5:
			continue
		var count := floori(len / 10.0)
		for j in count:
			var t := (j + 0.5) / count
			_tub(p.lerp(q, t) - out * 3.0, top, tub_k)
			tub_k += 1
	# the Lower Garden's vases round the lawn carpet, the fountains' water
	for v: Vector2 in ARK_VASES:
		_vase(v, float(map.terrain_height(v.x, v.y)))
	for pool: Array in ARK_POOLS:
		var pc: Vector2 = pool[0]
		var pr: float = pool[1]
		var py: float = map.terrain_height(pc.x, pc.y)
		_g = py
		_cap(_circle(pc, pr, 10), py + 0.38, ARK_WATER)
		_prism(_circle(pc, 0.07, 4), py + 0.38, py + 1.6, ARK_JET, ARK_JET, M_LAMP, M_LAMP)
	_ark_night(ring, top)
	_g = low
	_collide(ring)


## The gardens' evening lights (F's night photo from the Lower Garden, 2026-12-04): a row of small
## cool-white ground spots along the terrace edge over the arcades, the portal's passage lit warm;
## the fountains' jets glow (ARK_JET, M_LAMP). Fixtures only, no
## light sources: the shader's M_LAMP glows their own colour once the lamps are on.
const ARK_JET := Color("#bfe0f6")
const ARK_SPOT := Color("#d6e8ff")
const ARK_PASSAGE := Color("#6e4c2e")  # by day a dark wooden gate, at night a warm glow


func _ark_night(ring: PackedVector2Array, top: float) -> void:
	var n := ring.size()
	for i in n:
		var p := ring[i]
		var q := ring[(i + 1) % n]
		var len := p.distance_to(q)
		var out := _out(ring, p, q)
		if out.x <= 0.3 or len < 3.0:
			continue
		var portal := ((p + q) * 0.5).distance_to(ARK_PORTAL) < 9.5
		if portal and len > 4.0:
			# the passage behind the portal's big arch, in front of its dark opening
			var d := (q - p).normalized()
			var mid := p + d * len * 0.5 + out * 0.15  # in front of the arch's dark opening (0.08)
			var fy: float = minf(map.terrain_height(p.x + out.x, p.y + out.y), map.terrain_height(q.x + out.x, q.y + out.y))
			var l := mid - d * 2.3
			var r := mid + d * 2.3
			_mode = M_LAMP
			_quad(Vector3(l.x, fy + 0.1, l.y), Vector3(r.x, fy + 0.1, r.y), Vector3(r.x, fy + 3.9, r.y), Vector3(l.x, fy + 3.9, l.y), Vector3(out.x, 0.0, out.y), ARK_PASSAGE)
			_mode = M_STONE
		# the spots on the terrace, 0.6 m in from the railing, one every 4.5 m: a lit square face up
		# (two triangles: they are seen from above; the site's budget holds about 40)
		var count := floori(len / 4.5)
		_mode = M_LAMP
		for k in count:
			var c := p.lerp(q, (k + 0.5) / count) - out * 0.6
			_cap_piece(_square(c, 0.16), top + 0.14, ARK_SPOT)
		_mode = M_STONE


## A round-headed arch on the wall p→q: a cream ring and the dark opening inside it, `at` metres
## along the wall, half as wide as `half`, from y0 to the crown at y1 (the head a half circle).
func _ark_arch(p: Vector2, q: Vector2, out: Vector2, at: float, half: float, y0: float, y1: float) -> void:
	var d := (q - p).normalized()
	var mid := p + d * at
	var n3 := Vector3(out.x, 0.0, out.y)
	for layer in 2:
		var push := 0.04 if layer == 0 else 0.08
		var hw := half + 0.45 if layer == 0 else half
		var crown := y1 + 0.45 if layer == 0 else y1
		var col := ARK_STONE if layer == 0 else ARK_DARK
		var spring := crown - hw
		var l := mid - d * hw + out * push
		var r := mid + d * hw + out * push
		_quad(Vector3(l.x, y0, l.y), Vector3(r.x, y0, r.y), Vector3(r.x, spring, r.y), Vector3(l.x, spring, l.y), n3, col)
		var c := Vector3(mid.x + out.x * push, spring, mid.y + out.y * push)
		var seg := 6
		for s in seg:
			var t0 := PI * s / seg
			var t1 := PI * (s + 1) / seg
			var e0 := Vector3(d.x * cos(t0), sin(t0), d.y * cos(t0)) * hw
			var e1 := Vector3(d.x * cos(t1), sin(t1), d.y * cos(t1)) * hw
			_tri(c, c + e0, c + e1, n3, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The Upper Garden's fountain: a round stone basin 6 m across with its water, a tulip bowl on a
## stem in the middle, a jet.
func _ark_fountain(c: Vector2, y: float) -> void:
	_g = y
	_prism(_circle(c, 3.6, 10), y, y + 0.15, ARK_GRAVEL.darkened(0.05), ARK_GRAVEL, M_STONE, M_STONE)
	_prism(_circle(c, 3.1, 10), y + 0.15, y + 0.6, ARK_STONE, ARK_STONE, M_STONE, M_STONE)
	_cap(_circle(c, 2.8, 10), y + 0.62, ARK_WATER)
	_mode = M_STONE
	_frustum(_circle(c, 0.25, 6), y + 0.6, _circle(c, 0.3, 6), y + 1.3, ARK_STONE)
	_frustum(_circle(c, 0.3, 8), y + 1.3, _circle(c, 1.1, 8), y + 1.8, ARK_STONE, ARK_WATER)
	_prism(_circle(c, 0.07, 4), y + 1.8, y + 2.7, ARK_JET, ARK_JET, M_LAMP, M_LAMP)


## A white garden vase on a square pedestal.
func _vase(p: Vector2, g: float) -> void:
	_g = g
	_prism(_square(p, 0.32), g - 0.1, g + 1.0, ARK_STONE.darkened(0.04), ARK_STONE, M_STONE, M_STONE)
	_mode = M_STONE
	_frustum(_circle(p, 0.16, 6), g + 1.0, _circle(p, 0.4, 6), g + 1.5, ARK_STONE)
	_frustum(_circle(p, 0.4, 6), g + 1.5, _circle(p, 0.3, 6), g + 1.85, ARK_STONE, ARK_DARK.lightened(0.2))


## The Barbican (Barbakan; Gianbattista of Venice's brick outwork of 1548 in front of the Nowomiejska
## gate, burned down in 1944 and rebuilt in 1952-1954): a model instead of a skin. The mapped
## outline is a C of wall 3.5 m thick opening to the east; it is drawn as one brick-Gothic wall
## (`M_GOTHIC`: buttresses and lancets) with a crenellated parapet and four octagonal turrets with
## conical roofs on its curve. Spec docs/landmarks/specs/barbakan.md. Heights are estimates (no LoD2
## in the cloud).
const BARB_WALL := Color("#b2604a")  # F's photos 2026-11-08: a warmer orange-red brick
const BARB_ROOF := Color("#a9502f")   # photos 1-2 and the ortho: terracotta tile
const BARB_STONE := Color("#c4b69a")
const BARB_HEIGHT := 9.5
const BARB_TOWER_H := 13.0
const BARB_TOWER_R := 2.2
## The turrets' centres on the wall's mid-line, world x and z.
## F's photos (2026-11-08): the four towers stand in two pairs on the arms toward the city, at
## the mapped 13 m tower outlines (the 2026-11-02 spots were guesses), radius 2.2 m.
const BARB_TOWERS := [Vector2(-946.8, -1827.5), Vector2(-938.4, -1825.1), Vector2(-939.4, -1841.6), Vector2(-930.5, -1836.5)]
## The round bastion's centre (the C's west end); the arms' centre lines, tower to tower; the
## arms' half thickness; the passage's middle; the grille and passage colours.
const BARB_BASTION := Vector2(-949.4, -1837.2)
const BARB_ARMS := [[Vector2(-950.5, -1831.3), Vector2(-934.5, -1826.2)], [Vector2(-947.5, -1843.6), Vector2(-931.5, -1835.3)]]
const BARB_ARM_HALF := 1.75
const BARB_PASSAGE_MID := Vector2(-941.0, -1833.5)
const BARB_GRILLE := Color("#1d1b19")
const BARB_PASSAGE := Color("#2a211d")
const BARB_MERLON := 1.45
## The gates: [foot in plan, outward normal]: the bastion's front toward Freta and its inner face.
const BARB_GATES := [[Vector2(-955.95, -1836.6), Vector2(-1.0, 0.05)], [Vector2(-952.85, -1837.0), Vector2(1.0, 0.25)]]
## The gate wall across the C's open east end, between the eastern towers (photo 4).
const BARB_GATE_WALL := [Vector2(-934.6, -1826.6), Vector2(-929.4, -1832.9)]


func _find_barbakan() -> void:
	var outline := _landmark("Barbakan")
	if outline.size() >= 3:
		_add_site("barbakan", [outline])
		if not sites.is_empty() and sites[-1]["key"] == "barbakan":
			sites[-1]["ring"] = _simplify(outline, 0.35)


func _build_barbakan(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_g = _ground_under(ring)
	var g := _g
	var top := g + BARB_HEIGHT
	# the curtain: plain brick to the walk under a stone course (the photos show loopholes, not
	# the Gothic shader's tall lancets)
	_prism(ring, g - 1.5, top, BARB_WALL, BARB_STONE, M_STONE, M_STONE)
	var centre := BARB_BASTION
	# F's photos (2026-11-08): only the round bastion wears the crown; the arms carry tiled roofs
	var outer: Array = []  # the bastion's outer face, as [a, b, out]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var m := (a + b) * 0.5
		var out := _out(ring, a, b)
		if m.x < centre.x + 0.5 and out.dot(m - centre) > 0.0 and a.distance_to(b) > 0.2:
			outer.append([a, b, out])
	for e: Array in outer:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var out: Vector2 = e[2]
		# a corbel band 0.6 m under the crown, standing 0.18 m proud, then the parapet
		var band := PackedVector2Array([a + out * 0.18, b + out * 0.18, b - out * 0.2, a - out * 0.2])
		_prism(band, top - 0.75, top, BARB_WALL.darkened(0.1), BARB_WALL.darkened(0.06), M_STONE, M_STONE)
		var par := PackedVector2Array([a + out * 0.1, b + out * 0.1, b - out * 0.35, a - out * 0.35])
		_prism(par, top, top + 0.9, BARB_WALL, BARB_WALL.darkened(0.05), M_STONE, M_STONE)
	# loopholes: two rows of slits and a row of round holes under the crown (photo 3)
	var hole := 0.0
	for e: Array in outer:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var out: Vector2 = e[2]
		var len := a.distance_to(b)
		var d := (b - a) / len
		var t := fposmod(-hole, 2.6)
		while t < len:
			var c := a + d * t + out * 0.04
			var row := int(hole + t) / 3 % 2
			for y: float in ([g + 3.2, g + 7.6] if row == 0 else [g + 5.4]):
				var slit := PackedVector2Array([c - d * 0.14, c + d * 0.14, c + d * 0.14 - out * 0.08, c - d * 0.14 - out * 0.08])
				_prism(slit, y, y + (0.28 if y > g + 7.0 else 0.6), BARB_GRILLE, Color(0, 0, 0, 0), M_STONE, M_STONE)
			t += 2.6
		hole += len
	# the merlons: brick posts every BARB_MERLON along the outer face, each under a grey stone
	# pyramid, a little pointed gable between each pair (photos 2, 3 and 5)
	var walked := 0.0
	var next := 0.6
	for e: Array in outer:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var out: Vector2 = e[2]
		var len := a.distance_to(b)
		var d := (b - a) / len
		while next < walked + len:
			var c := a + d * (next - walked) - out * 0.12
			var post := PackedVector2Array([c - d * 0.3 - out * 0.25, c + d * 0.3 - out * 0.25, c + d * 0.3 + out * 0.25, c - d * 0.3 + out * 0.25])
			_prism(post, top + 0.9, top + 1.75, BARB_WALL, Color(0, 0, 0, 0), M_STONE, M_STONE)
			_pyramid(post, top + 1.75, top + 2.25, BARB_STONE.darkened(0.15))
			var gc := c + d * (BARB_MERLON * 0.5)
			if next + BARB_MERLON * 0.5 < walked + len:
				var l := gc - d * (BARB_MERLON * 0.5 - 0.3) + out * 0.13
				var r := gc + d * (BARB_MERLON * 0.5 - 0.3) + out * 0.13
				var n3 := Vector3(out.x, 0.0, out.y)
				_tri(Vector3(l.x, top + 0.9, l.y), Vector3(r.x, top + 0.9, r.y), Vector3(gc.x + out.x * 0.13, top + 1.55, gc.y + out.y * 0.13),
						n3, BARB_WALL.lightened(0.04), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			next += BARB_MERLON
		walked += len
	# the four towers: round brick drums with a tile cone swelling out over a deep eave
	for c: Vector2 in BARB_TOWERS:
		var th := g + BARB_TOWER_H
		_prism(_circle(c, BARB_TOWER_R, 12), g - 1.5, th, BARB_WALL, BARB_STONE, M_STONE, M_STONE)
		for y: float in [g + 4.0, g + 7.5, g + 10.5]:  # a slit window a storey, on the outer side
			var o := (c - BARB_PASSAGE_MID).normalized()
			var sc := c + o * (BARB_TOWER_R + 0.03)
			var sd := Vector2(-o.y, o.x)
			_prism(PackedVector2Array([sc - sd * 0.13, sc + sd * 0.13, sc + sd * 0.13 - o * 0.1, sc - sd * 0.13 - o * 0.1]), y, y + 0.6, BARB_GRILLE, Color(0, 0, 0, 0), M_STONE, M_STONE)
		_frustum(_circle(c, BARB_TOWER_R + 0.55, 12), th - 0.1, _circle(c, BARB_TOWER_R - 0.1, 12), th + 0.6, BARB_ROOF, BARB_ROOF)
		_frustum(_circle(c, BARB_TOWER_R - 0.1, 12), th + 0.6, _circle(c, 0.15, 12), th + 5.2, BARB_ROOF.lightened(0.04), BARB_ROOF)
		_lbox_at(c, 0.06, th + 5.2, th + 6.4, BARB_STONE.darkened(0.3))
	# the arms between each pair of towers: a tiled ridge roof over the walk (photo 2)
	for arm: Array in BARB_ARMS:
		var p0: Vector2 = arm[0]
		var p1: Vector2 = arm[1]
		var d := (p1 - p0).normalized()
		var n := Vector2(-d.y, d.x)
		var foot := PackedVector2Array([p0 - n * 1.9, p1 - n * 1.9, p1 + n * 1.9, p0 + n * 1.9])
		var ridge := PackedVector2Array([p0 - n * 0.06, p1 - n * 0.06, p1 + n * 0.06, p0 + n * 0.06])
		_frustum(foot, top - 0.1, ridge, top + 1.5, BARB_ROOF, BARB_ROOF)
		# the bridge's two pointed arches over the moat on the arm's outer face, iron grilles in
		# brick fans (photos 1, 2 and 5)
		var side := n if n.dot((p0 + p1) * 0.5 - centre) > 0.0 else -n
		side = side if (((p0 + p1) * 0.5 + side * 3.0) - BARB_PASSAGE_MID).length() > (((p0 + p1) * 0.5) - BARB_PASSAGE_MID).length() else -side
		for f: float in [0.3, 0.7]:
			var at := p0.lerp(p1, f) + side * BARB_ARM_HALF
			_lancet_panel(at, d, side, 2.2, g - 0.5, g + 1.9, BARB_WALL.lightened(0.07), 0.04, M_STONE)
			_lancet_panel(at, d, side, 1.6, g - 0.5, g + 1.9, BARB_GRILLE, 0.09, M_STONE)
	# the gates: a pointed arch through the bastion's front (photo 3) and its inner face, and the
	# gate wall between the eastern towers toward Nowomiejska (photo 4)
	for gate: Array in BARB_GATES:
		var at: Vector2 = gate[0]
		var out: Vector2 = (gate[1] as Vector2).normalized()
		var along := Vector2(-out.y, out.x)
		_lancet_panel(at, along, out, 2.3, g - 0.5, g + 3.4, BARB_STONE.darkened(0.05), 0.04, M_STONE)
		_lancet_panel(at, along, out, 1.75, g - 0.5, g + 3.4, BARB_PASSAGE, 0.09, M_STONE)
	_o = BARB_GATE_WALL[0]
	_a = (BARB_GATE_WALL[1] - BARB_GATE_WALL[0]).normalized()
	_b = Vector2(-_a.y, _a.x)
	var span: float = BARB_GATE_WALL[0].distance_to(BARB_GATE_WALL[1])
	var u0 := span * 0.5 - 1.8
	var u1 := span * 0.5 + 1.8
	_lbox(u0 * 0.5, 0.0, u0 * 0.5, 0.45, g - 0.5, top - 1.0, BARB_WALL, M_STONE, BARB_STONE)
	_lbox((u1 + span) * 0.5, 0.0, (span - u1) * 0.5, 0.45, g - 0.5, top - 1.0, BARB_WALL, M_STONE, BARB_STONE)
	_arch(u0, u1, 0.45, g + 3.6, top - 1.0, BARB_WALL)
	_arch(u0, u1, -0.45, g + 3.6, top - 1.0, BARB_WALL)
	_lbox(span * 0.5, 0.0, span * 0.5, 0.45, top - 1.0, top - 0.6, BARB_STONE.darkened(0.1), M_STONE, BARB_STONE)
	var k := 0.4
	while k < span - 0.3:
		_lbox(k, 0.0, 0.32, 0.4, top - 0.6, top + 0.5, BARB_WALL, M_STONE, BARB_STONE.darkened(0.15))
		k += 1.3
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_collide(ring)


func _build_teatr(_site: Dictionary) -> void:
	_o = TEATR
	_a = TEATR_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)  # (0.606, 0.796): out of the front, to the square
	var m := TEATR_MID
	_g = map.terrain_height(_w(m, 3.0).x, _w(m, 3.0).y)
	var g := _g
	var light := TEATR_STONE.lightened(0.04)
	var hw := TEATR_HALF
	var y0 := g + TEATR_ARCADE      # the columns' floor, over the arcaded ground storey
	var y1 := y0 + TEATR_COL_H      # their tops
	_mode = M_STONE
	# the ground storey (F's dusk photo, 2026-11-08): a rusticated arcade as deep as the portico,
	# square piers with dark arched openings between them, two low steps along its front
	_lbox(m, 3.5, hw + 1.6, 3.5, g - 0.6, y0 - 1.0, TEATR_BASE, M_STONE, light)
	_lbox(m, 3.6, hw + 1.8, 3.6, y0 - 1.0, y0, light, M_STONE, light)
	for k in 2:
		_lbox(m, 7.2 + 0.4 * k, hw + 1.0 - k, 0.2 + 0.4 * k, g - 0.6, g + 0.3 - 0.15 * k, TEATR_BASE, M_STONE,
				TEATR_BASE.lightened(0.04))
	_mode = M_GLASS
	for u: float in TEATR_COLS:
		# an arch between each pair of the columns' bays: a dark opening with a round head (a
		# pointed pair of triangles reads as one from the game's distance)
		var c := m + u
		var wa := _w(c - 1.15, 7.03)
		var wb := _w(c + 1.15, 7.03)
		_wall(wa, wb, g + 0.3, y0 - 3.2, _b, TEATR_ARCH)
		var top := _w(c, 7.03)
		_tri(Vector3(wa.x, y0 - 3.2, wa.y), Vector3(wb.x, y0 - 3.2, wb.y), Vector3(top.x, y0 - 2.0, top.y),
				Vector3(_b.x, 0.0, _b.y), TEATR_ARCH, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), y0 - 2.0 - g)
	_mode = M_STONE
	# the balustrade round the columns' floor
	for side: Array in [[m, 7.0, hw + 1.6, 0.15], [m - hw - 1.45, 3.5, 0.15, 3.5], [m + hw + 1.45, 3.5, 0.15, 3.5]]:
		_lbox(float(side[0]), float(side[1]), float(side[2]), float(side[3]), y0, y0 + 1.1, light, M_STONE, light)
	# ten columns across the front on the arcade (T06-04, F's photo)
	for u: float in TEATR_COLS:
		_column(m + u, 4.6, 0.62, y0, y1, TEATR_COLUMN)
	# the entablature, back to the wall (architrave, the carved frieze a shade darker, cornice)
	_lbox(m, 3.0, hw + 0.5, 3.2, y1, y1 + 1.4, light, M_STONE, light)
	_lbox(m, 3.0, hw + 0.8, 3.4, y1 + 1.4, y1 + 2.6, TEATR_SCULPT, M_STONE, light)
	_lbox(m, 3.0, hw + 1.1, 3.7, y1 + 2.6, y1 + 3.1, light, M_STONE, light)
	var ya := y1 + 3.1
	# the attic over the portico: a plain block, the quadriga at its front edge
	_lbox(m, 2.6, hw - 0.2, 2.6, ya, ya + 2.0, TEATR_STONE, M_STONE, light)
	_lbox(m, 2.6, hw + 0.2, 2.9, ya + 2.0, ya + 2.4, light, M_STONE, light)
	_teatr_quadriga(m, 3.4, ya + 2.4)
	# behind the attic, the raised middle block with its windows (three a side), its cornice and
	# the pediment with the relief in the tympanum (T06-04, T06-08, F's photo)
	var pv0 := -0.5
	var pv1 := -9.0
	var pc := (pv0 + pv1) * 0.5
	var ph := (pv0 - pv1) * 0.5
	var yc := ya + 7.6
	_lbox(m, pc, TEATR_PED_HALF, ph, y1, yc, TEATR_STONE, M_MONUMENT, light)
	_lbox(m, pc, TEATR_PED_HALF + 0.5, ph + 0.5, yc, yc + 0.6, TEATR_SCULPT, M_STONE, light)
	_lbox(m, pc, TEATR_PED_HALF + 0.8, ph + 0.8, yc + 0.6, yc + 1.2, light, M_STONE, light)
	_teatr_pediment(m, pv0 + 0.8, pv1 - 0.8, TEATR_PED_HALF + 0.8, yc + 1.2, yc + 6.4)
	# the portico's back wall (proud of LoD2's) on the columns' floor, and its doors in shade
	_lbox(m, -0.1, hw - 1.6, 0.2, y0, y1, TEATR_STONE.darkened(0.06), M_STONE, TEATR_STONE)
	_mode = M_GLASS
	for u: float in [-10.2, -6.8, -3.4, 0.0, 3.4, 6.8, 10.2]:
		_wall(_w(m + u - 1.0, 0.13), _w(m + u + 1.0, 0.13), y0 + 0.2, y0 + 4.6, _b, Color("#3a3d40"))
	_mode = M_STONE
	_collide(_rect(m, 3.5, hw + 1.6, 3.6))


## The pediment over the middle block: a triangular gable from v0 (front) to v1 (back), half
## width `hw`, from y0 to the ridge y1; two green copper slopes, stone ends, and the tympanum's
## relief a shade darker, 0.15 m proud of the front.
func _teatr_pediment(m: float, v0: float, v1: float, hw: float, y0: float, y1: float) -> void:
	var l := _w(m - hw, v0)
	var r := _w(m + hw, v0)
	var t := _w(m, v0)
	var lb := _w(m - hw, v1)
	var rb := _w(m + hw, v1)
	var tb := _w(m, v1)
	var out := Vector3(_b.x, 0.0, _b.y)
	var top := y1 - _g
	_mode = M_STONE
	_tri(Vector3(l.x, y0, l.y), Vector3(r.x, y0, r.y), Vector3(t.x, y1, t.y), out, TEATR_STONE,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), top)
	_tri(Vector3(lb.x, y0, lb.y), Vector3(rb.x, y0, rb.y), Vector3(tb.x, y1, tb.y), -out, TEATR_STONE,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), top)
	# the relief: a smaller triangle just proud of the tympanum
	var k := 0.78
	var f := _b * 0.15
	var rl := _w(m - hw * k, v0) + f
	var rr := _w(m + hw * k, v0) + f
	var rt := _w(m, v0) + f
	var ry0 := y0 + 0.4
	_tri(Vector3(rl.x, ry0, rl.y), Vector3(rr.x, ry0, rr.y), Vector3(rt.x, ry0 + (y1 - y0) * k - 0.4, rt.y), out,
			TEATR_RELIEF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), top)
	# the two slopes, green copper
	for side: float in [-1.0, 1.0]:
		var a0 := _w(m + side * hw, v0)
		var a1 := _w(m + side * hw, v1)
		var n2 := _a * side * (y1 - y0) / hw
		var nrm := Vector3(n2.x, 1.0, n2.y).normalized()
		_quad(Vector3(a0.x, y0, a0.y), Vector3(a1.x, y0, a1.y), Vector3(tb.x, y1, tb.y), Vector3(t.x, y1, t.y), nrm,
				TEATR_COPPER, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), top)


## The Apollo quadriga (T06-04): a plinth, four horses abreast rearing out to the square, the
## chariot and the god behind them, all in dark bronze; low boxes, read from above.
func _teatr_quadriga(m: float, v: float, y: float) -> void:
	_lbox(m, v, 4.6, 1.6, y, y + 0.9, TEATR_STONE, M_STONE, TEATR_STONE.lightened(0.04))
	var b := y + 0.9
	for u: float in [-2.7, -0.95, 0.95, 2.7]:
		var lean := 0.5 if absf(u) > 2.0 else 0.2  # the outer pair rear higher
		_lbox(m + u * 1.05, v + 0.3, 0.32, 1.1, b + 0.9, b + 1.9, TEATR_BRONZE)       # body
		_lbox(m + u * 1.1, v + 1.3, 0.25, 0.35, b + 1.6, b + 2.9 + lean, TEATR_BRONZE)  # neck and head
		_lbox(m + u * 1.05, v - 0.6, 0.25, 0.25, b, b + 0.9, TEATR_BRONZE)             # hind legs
		_lbox(m + u * 1.1, v + 1.0, 0.2, 0.3, b + 0.6, b + 1.3, TEATR_BRONZE)          # raised forelegs
	_lbox(m, v - 1.0, 1.0, 0.5, b, b + 1.2, TEATR_BRONZE)       # the chariot
	_lbox(m, v - 1.0, 0.35, 0.3, b + 1.2, b + 3.4, TEATR_BRONZE)  # Apollo
	_lbox(m + 0.5, v - 0.8, 0.12, 0.12, b + 2.6, b + 3.9, TEATR_BRONZE)  # his raised arm


# --- Plac Bankowy: Corazzi's palaces and the Bank Polski rotunda -----------------------------

## Plac Bankowy's west side (Antonio Corazzi, 1825-1830; spec docs/landmarks/specs/bankowy.md,
## from the Mac's Commons photos and GUGiK ortho in docs/landmarks/photo-reports/ratusz.md,
## 2026-11-02). The masses stay LoD2's in their skins, now in the photos' pale ochre-cream under
## green copper; the models add what LoD2 squashes into stubs. The Ratusz (Pałac Komisji
## Rządowej Przychodów i Skarbu): the cour d'honneur open to the square, both wings ending in
## colonnades of free-standing white columns two storeys tall under an entablature, the small
## four-column porches in the court, and at the court's back the giant portico of six Corinthian
## columns on an arcaded base under an attic with no pediment. The Bank Polski and Exchange
## (Gmach Giełdy i Banku Polskiego) at Bielańska: the rounded corner's upper tier of round
## arches over the open arcade, the drum and its shallow green dome. Column positions and the
## rotunda's rings are OpenStreetMap's (building parts with heights), which match the ortho.
const BANK_WALL := Color("#e6d6ae")
const BANK_COLUMN := Color("#f2eee3")
const BANK_TRIM := Color("#ece4cc")
const BANK_BASE := Color("#cdbf98")
const BANK_ROOF := Color("#7da894")
const BANK_DARK := Color("#27303a")
const BANK_LEAD := Color("#a3aaa8")
## Columns closer than this (m) carry one entablature (the colonnades' ~2.7 m, the porches' ~3.3 m).
const BANK_SPAN := 3.45
## The giant portico: its six front columns (OSM) run from BANK_PORTICO_A to _B, it reaches
## BANK_PORTICO_DEPTH m back to the wall, the columns stand on the arcaded base's top.
const BANK_PORTICO_A := Vector2(-1587.6, -995.69)
const BANK_PORTICO_B := Vector2(-1595.27, -1010.9)
const BANK_PORTICO_DEPTH := 5.2
const BANK_PORTICO_BASE := 6.6
const BANK_PORTICO_TOP := 16.8
## The rotunda (OSM's round parts): centre, the drum's radius and its top, the dome's rise; the
## rounded corner's upper face (radius), and the open arcade's piers round the corner (the map's
## own 1.3-2.3 m piers, kept by LoD2; ours stand over them), an arched window over each opening.
const BANK_ROT := Vector2(-1479.7, -894.85)
const BANK_ROT_R := 12.05
const BANK_ROT_DRUM := Vector2(13.2, 17.5)
const BANK_ROT_RISE := 4.0
const BANK_ROT_FACE := 15.75
const BANK_ROT_PIERS := [Vector2(-1466.8, -904.6), Vector2(-1465.2, -900.8), Vector2(-1464.5, -896.9),
		Vector2(-1464.7, -893.0), Vector2(-1465.8, -889.2), Vector2(-1467.5, -885.8), Vector2(-1470.2, -882.9),
		Vector2(-1473.4, -879.9)]


## The Ratusz: what stands on the mapped columns and the giant portico (`_bank_portico`).
func _build_ratusz(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var grown := Geometry2D.offset_polygon(outline, 3.0, Geometry2D.JOIN_MITER)
	if grown.is_empty():
		return
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	# the colonnades and porches: the mapped columns two storeys tall (the giant ones are the portico's)
	var cols: Array[Dictionary] = []
	for bld in _parts_in(grown[0], func(b: Dictionary) -> bool:
			return str(b["kind"]) == "column" and float(b["h"]) < 12.0):
		var q := _pts(bld["p"])
		var c := _centre(q)
		var r := 0.0
		for p in q:
			r = maxf(r, p.distance_to(c))
		cols.append({"c": c, "r": r, "y0": float(bld["mh"]), "y1": float(bld["h"])})
	_bank_colonnades(cols)
	_bank_portico()


## Columns and their entablatures: every chain of columns closer than BANK_SPAN gets one
## stylobate under it and one entablature (a cornice on top) over it, as single polygons so
## the corners do not double up.
func _bank_colonnades(cols: Array[Dictionary]) -> void:
	var n := cols.size()
	var links: Array = []
	for i in n:
		links.append([])
	for i in n:
		for j in range(i + 1, n):
			if (cols[i]["c"] as Vector2).distance_to(cols[j]["c"]) < BANK_SPAN:
				links[i].append(j)
				links[j].append(i)
	var seen := {}
	for i in n:
		var c: Vector2 = cols[i]["c"]
		var g: float = map.terrain_height(c.x, c.y)
		var r: float = cols[i]["r"] + 0.06
		_column(c.x, c.y, r, g + float(cols[i]["y0"]), g + float(cols[i]["y1"]), BANK_COLUMN)
	# walk each chain from an end (or any column of a ring)
	for start in n:
		if seen.has(start) or (links[start] as Array).size() > 1 and _bank_has_end(start, links, seen):
			continue
		var chain := PackedVector2Array()
		var at := start
		var prev := -1
		var y1: float = cols[start]["y1"]
		var y0: float = cols[start]["y0"]
		var r: float = cols[start]["r"]
		while at >= 0 and not seen.has(at):
			seen[at] = true
			chain.append(cols[at]["c"])
			var nxt := -1
			for j: int in links[at]:
				if j != prev and not seen.has(j):
					nxt = j
					break
			prev = at
			at = nxt
		if chain.size() < 2:
			continue
		var g: float = map.terrain_height(chain[0].x, chain[0].y)
		for p in chain:
			g = minf(g, map.terrain_height(p.x, p.y))
		var keep := _mode
		_mode = M_STONE
		for poly in _bank_band(chain, r + 0.55, 0.9, g - 0.5, g + minf(y0, 1.6), BANK_BASE, BANK_TRIM):
			_collide(poly)
		_bank_band(chain, r + 0.15, 0.3, g + y1, g + y1 + 1.0, BANK_TRIM, BANK_TRIM)
		_bank_band(chain, r + 0.35, 0.5, g + y1 + 1.0, g + y1 + 1.4, BANK_TRIM.lightened(0.04), BANK_LEAD)
		_mode = keep


## Whether column i's chain still has an unwalked end (so the walk starts there, not mid-chain).
func _bank_has_end(i: int, links: Array, seen: Dictionary) -> bool:
	var todo := [i]
	var met := {i: true}
	while not todo.is_empty():
		var k: int = todo.pop_back()
		if (links[k] as Array).size() <= 1 and not seen.has(k):
			return true
		for j: int in links[k]:
			if not met.has(j):
				met[j] = true
				todo.append(j)
	return false


## A band `half` m each side of the polyline `chain`, run on `ext` m past both ends, y0 to y1.
## Returns the band's outlines (the stylobate's are the car's).
func _bank_band(chain: PackedVector2Array, half: float, ext: float, y0: float, y1: float, col: Color, top: Color) -> Array[PackedVector2Array]:
	var line := chain.duplicate()
	line[0] = chain[0] + (chain[0] - chain[1]).normalized() * ext
	var last := chain.size() - 1
	line[last] = chain[last] + (chain[last] - chain[last - 1]).normalized() * ext
	var out: Array[PackedVector2Array] = []
	for poly: PackedVector2Array in Geometry2D.offset_polyline(line, half, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT):
		if poly.size() >= 3:
			_prism(poly, y0, y1, col, top, M_STONE, M_STONE)
			out.append(poly)
	return out


## The giant portico at the court's back: the rusticated arcaded base, six columns, the
## entablature and the plain attic, the dark back wall with its tall windows between.
## Frame: u from the north-east column along the row, +v out of the portico into the court.
func _bank_portico() -> void:
	_o = BANK_PORTICO_A
	_a = (BANK_PORTICO_B - BANK_PORTICO_A).normalized()
	_b = Vector2(-_a.y, _a.x)
	if _b.dot(Vector2(0.893, -0.45)) < 0.0:
		_b = -_b
	var span := BANK_PORTICO_A.distance_to(BANK_PORTICO_B)
	var m := span * 0.5
	var d := BANK_PORTICO_DEPTH
	_g = map.terrain_height(_w(m, 0.0).x, _w(m, 0.0).y)
	var g := _g
	var base := g + BANK_PORTICO_BASE
	var top := g + BANK_PORTICO_TOP
	var bay := span / 5.0
	# the back wall inside the portico, its tall windows (the arches go first: they stand off it)
	for k in 5:
		_arch_panel(_w((k + 0.5) * bay, -d + 0.3), _a, _b, 0.85, base + 1.2, base + 5.6, BANK_DARK, 0.04, M_GLASS)
	_lbox(m, -d + 0.15, m + 1.0, 0.15, base, top, BANK_WALL.darkened(0.08), M_STONE, BANK_WALL)
	# the base: rusticated, a round arch under each bay, a string course on top
	for k in 5:
		_arch_panel(_w((k + 0.5) * bay, 1.0), _a, _b, 1.05, g + 0.4, g + 4.2, BANK_DARK, 0.04, M_STONE)
	_lbox(m, -d * 0.5 + 0.5, m + 1.0, d * 0.5 + 0.5, g - 0.6, base - 0.4, BANK_BASE, M_STONE, BANK_BASE)
	_lbox(m, -d * 0.5 + 0.55, m + 1.1, d * 0.5 + 0.55, base - 0.4, base, BANK_TRIM, M_STONE, BANK_TRIM.darkened(0.04))
	# six Corinthian columns
	for k in 6:
		_column(k * bay, 0.0, 0.74, base, top, BANK_COLUMN)
	# the entablature, its cornice, and the attic over the portico (no pediment)
	_lbox(m, -d * 0.5 + 0.35, m + 0.95, d * 0.5 + 0.35, top, top + 1.4, BANK_TRIM, M_STONE, BANK_TRIM)
	_lbox(m, -d * 0.5 + 0.5, m + 1.2, d * 0.5 + 0.5, top + 1.4, top + 1.9, BANK_TRIM.lightened(0.04), M_STONE, BANK_LEAD)
	_lbox(m, -d * 0.5 + 0.2, m + 0.7, d * 0.5 + 0.2, top + 1.9, top + 4.1, BANK_WALL, M_STONE, BANK_LEAD)
	_lbox(m, -d * 0.5 + 0.3, m + 0.8, d * 0.5 + 0.3, top + 4.1, top + 4.4, BANK_TRIM, M_STONE, BANK_LEAD)
	_collide(_rect(m, -d * 0.5 + 0.5, m + 1.0, d * 0.5 + 0.5))


## The Bank Polski's rounded corner: the upper tier's round arches over the open arcade (whose
## piers are the map's), a cornice, the drum ringed by small windows and the shallow green dome.
func _build_gielda(_site: Dictionary) -> void:
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	var c := BANK_ROT
	_g = map.terrain_height(c.x + BANK_ROT_FACE, c.y)  # the corner's foot, on the street
	var g := _g
	var none := Color(0, 0, 0, 0)
	# the arcade's piers round the corner, the cornice band over them, an arched window over each
	# opening in the upper tier, the cornice under the drum
	var angles: Array[float] = []
	for pc: Vector2 in BANK_ROT_PIERS:
		var out := (pc - c).normalized()
		var along := Vector2(-out.y, out.x)
		var h := 1.2
		_prism(PackedVector2Array([pc + (out + along) * h, pc + (out - along) * h, pc - (out + along) * h,
				pc - (out - along) * h]), g - 0.5, g + 7.1, BANK_WALL, none, M_STONE, M_STONE)
		angles.append(atan2(out.y, out.x))
	for k in angles.size() - 1:
		var t := (angles[k] + angles[k + 1]) * 0.5
		var out := Vector2(cos(t), sin(t))
		var along := Vector2(-out.y, out.x)
		_arch_panel(c + out * BANK_ROT_FACE, along, out, 1.25, g + 7.5, g + 11.2, BANK_TRIM, 0.04, M_STONE)
		_arch_panel(c + out * BANK_ROT_FACE, along, out, 0.95, g + 8.15, g + 11.2, BANK_DARK, 0.1, M_GLASS)
	var a0: float = angles[0] - 0.08
	var a1: float = angles[angles.size() - 1] + 0.08
	var ring := PackedVector2Array()
	var steps := 12
	for k in steps + 1:
		var t := a0 + (a1 - a0) * k / steps
		ring.append(c + Vector2(cos(t), sin(t)) * (BANK_ROT_FACE + 0.35))
	for k in range(steps, -1, -1):
		var t := a0 + (a1 - a0) * k / steps
		ring.append(c + Vector2(cos(t), sin(t)) * (BANK_ROT_FACE - 1.4))
	_prism(ring, g + 7.1, g + 7.5, BANK_TRIM, BANK_TRIM, M_STONE, M_STONE)
	_prism(ring, g + 13.6, g + 14.4, BANK_TRIM, BANK_LEAD, M_STONE, M_STONE)
	# the drum over the roofs: the wall a hand proud of LoD2's, a window per bay, the cornice
	var r := BANK_ROT_R
	for k in 16:
		var t := TAU * (k + 0.5) / 16.0
		var out := Vector2(cos(t), sin(t))
		_arch_panel(c + out * (r + 0.12), Vector2(-out.y, out.x), out, 0.6, g + BANK_ROT_DRUM.x + 1.0,
				g + BANK_ROT_DRUM.y - 1.9, BANK_DARK, 0.05, M_GLASS)
	_prism(_circle(c, r + 0.12, 32), g - 0.5, g + BANK_ROT_DRUM.y, BANK_WALL, none, M_STONE, M_STONE)
	_prism(_circle(c, r + 0.55, 32), g + BANK_ROT_DRUM.y, g + BANK_ROT_DRUM.y + 0.6, BANK_TRIM, BANK_LEAD, M_STONE, M_STONE)
	# the shallow dome: a spherical cap in four rings, a small round light on top
	var y0 := g + BANK_ROT_DRUM.y + 0.6
	var rings := 4
	_mode = M_STONE
	for k in rings:
		var s0 := float(k) / rings
		var s1 := float(k + 1) / rings
		var r0 := (r + 0.2) * cos(s0 * PI * 0.5)
		var r1 := maxf((r + 0.2) * cos(s1 * PI * 0.5), 1.4)
		_frustum(_circle(c, r0, 32), y0 + BANK_ROT_RISE * sin(s0 * PI * 0.5), _circle(c, r1, 32),
				y0 + BANK_ROT_RISE * sin(s1 * PI * 0.5), BANK_ROOF.darkened(0.03 * k),
				BANK_ROOF if k == rings - 1 else none)
	_prism(_circle(c, 1.2, 12), y0 + BANK_ROT_RISE, y0 + BANK_ROT_RISE + 0.9, BANK_TRIM, BANK_ROOF.lightened(0.08), M_STONE, M_STONE)


# --- Filharmonia Narodowa and Teatr Polski ----------------------------------------------------

## Filharmonia Narodowa (Jasna 5; Karol Kozłowski's hall of 1901, rebuilt in 1955; spec
## docs/landmarks/specs/filharmonia.md, from the Mac's photos and ortho in
## docs/landmarks/photo-reports/filharmonia.md, 2026-11-02). The mass stays LoD2's in its skin
## of pale cream stone; the model adds the Jasna front: a rusticated base, the giant order of
## smooth cream-white columns with Ionic capitals, a French door in each bay behind the balcony's
## iron railing, two composers on the balcony (Chopin and Moniuszko), FILHARMONIA NARODOWA cut in
## the frieze, the cornice and the attic's balustrade; below, the rusticated arcade of round-headed
## openings; on the Sienkiewicza wall the round "fn" sign on its bracket (red ring, green letters)
## and SALA KONCERTOWA (the institution's own words, not a brand). Reworked 2026-11-24 from the
## Commons photos in refs/filharmonia (4-14): the tall arched windows and ten composers were wrong.
## Frame: u along the mapped Jasna front from its north end, +v out of it to the street (east).
const FIL_A := Vector2(-860.7, -77.7)
const FIL_B := Vector2(-837.6, -27.0)
const FIL_WALL := Color("#e3ded2")
const FIL_COLUMN := Color("#ede9de")
const FIL_BASE := Color("#c9c3b5")
const FIL_STATUE := Color("#f1efe9")
const FIL_DARK := Color("#232a33")
const FIL_IRON := Color("#2b2c2e")
const FIL_LEAD := Color("#a2a7a8")
const FIL_NEON := Color(0.2, 1.0, 0.45)
const FIL_RING := Color("#ff4a2a")        # the roundel's red neon ring
const FIL_DOOR := Color("#5e3a26")        # the French doors' brown frames
const FIL_INSCRIPTION := Color("#5f5a50") # the letters cut in the frieze
const FIL_COLS := 11
const FIL_END := 4.8       # the solid corner bays at both ends of the colonnade
const FIL_BASE_TOP := 4.5
const FIL_TOP := 15.0


func _build_filharmonia(_site: Dictionary) -> void:
	_o = FIL_A
	_a = (FIL_B - FIL_A).normalized()
	_b = Vector2(_a.y, -_a.x)    # east, to Jasna
	var span := FIL_A.distance_to(FIL_B)
	var m := span * 0.5
	_g = minf(map.terrain_height(FIL_A.x, FIL_A.y), map.terrain_height(FIL_B.x, FIL_B.y))
	var g := _g
	var base := g + FIL_BASE_TOP
	var top := g + FIL_TOP
	var bay := (span - 2.0 * FIL_END) / float(FIL_COLS - 1)
	# The rusticated base (2026-11-24, refs/filharmonia 5, 7, 9): an arcade of round-headed openings,
	# one per bay, dark behind their grilles, on a step; the piers between them banded with grooves.
	_lbox(m, 0.25, m + 0.2, 0.5, g - 0.6, base, FIL_BASE, M_STONE, FIL_BASE.lightened(0.05))
	_lbox(m, 0.95, m + 0.2, 0.2, g - 0.6, g + 0.15, FIL_BASE.darkened(0.08), M_STONE, FIL_BASE.darkened(0.04))   # the step
	var arch_hw := minf(1.35, bay * 0.3)
	for k in FIL_COLS - 1:
		var u := FIL_END + (k + 0.5) * bay
		_arch_panel(_w(u, 0.75), _a, _b, arch_hw, g + 0.15, g + 2.75, FIL_DARK, 0.02, M_GLASS)
		_lbox(u, 0.79, arch_hw, 0.01, g + 2.55, g + 2.62, FIL_IRON, M_STONE, FIL_IRON)   # the grille's transom
	# The grooves: on each pier under a column, and on the two solid end bays.
	var pier := bay * 0.5 - arch_hw - 0.1
	var ends: Array[Vector2] = [Vector2(0.2, FIL_END - pier - 0.05), Vector2(span - FIL_END + pier + 0.05, span - 0.2)]
	for row in 6:
		var y := g + 0.75 + row * 0.6
		var groove := FIL_BASE.darkened(0.14)
		for k in FIL_COLS:
			_lbox(FIL_END + k * bay, 0.765, pier, 0.015, y, y + 0.04, groove, M_STONE, groove)
		for e: Vector2 in ends:
			_lbox((e.x + e.y) * 0.5, 0.765, (e.y - e.x) * 0.5, 0.015, y, y + 0.04, groove, M_STONE, groove)
	# The balcony along the colonnade's foot (the base's cornice carries it), its iron railing
	# between the columns; behind it a rectangular French door in each bay (brown frames, a cross).
	_lbox(m, 1.3, m + 0.25, 1.15, base - 0.35, base, FIL_WALL.lightened(0.03), M_STONE, FIL_WALL)
	_lbox(m, 0.05, m, 0.3, base, top, FIL_WALL, M_STONE, FIL_WALL)
	for k in FIL_COLS - 1:
		var u := FIL_END + (k + 0.5) * bay
		_lbox(u, 0.37, 0.85, 0.02, base + 0.05, base + 3.5, FIL_DOOR, M_STONE, FIL_DOOR)
		_lbox(u, 0.4, 0.06, 0.02, base + 0.05, base + 3.5, FIL_DOOR.lightened(0.15), M_STONE, FIL_DOOR)
		_lbox(u, 0.4, 0.85, 0.02, base + 2.2, base + 2.3, FIL_DOOR.lightened(0.15), M_STONE, FIL_DOOR)
		_lbox(u, 0.36, 1.0, 0.04, base + 3.5, base + 3.75, FIL_WALL.darkened(0.05), M_STONE, FIL_WALL)   # the lintel
		# The railing: a top rail and a low dark band (a solid 1 m box read as a black slab).
		_lbox(u, 2.35, bay * 0.5 - 0.75, 0.03, base + 0.85, base + 0.92, FIL_IRON, M_STONE, FIL_IRON)
		_lbox(u, 2.35, bay * 0.5 - 0.75, 0.015, base + 0.05, base + 0.85, FIL_IRON.lightened(0.25), M_STONE, FIL_IRON)
	# Two composers, not ten (the photos): Chopin and Moniuszko on the balcony either side of the middle.
	var mid := (FIL_COLS - 1) / 2
	for k: int in [mid - 2, mid + 1]:
		_fil_composer(_w(FIL_END + (k + 0.5) * bay, 1.2), base)
	for k in FIL_COLS:
		var u := FIL_END + k * bay
		_column(u, 1.55, 0.62, base, top, FIL_COLUMN)
		# The Ionic capital: the volutes either side, wider than the shaft along the front.
		_lbox(u, 1.55, 0.95, 0.5, top - 0.55, top - 0.25, FIL_COLUMN.lightened(0.04), M_STONE, FIL_COLUMN)
		for sd in [-1.0, 1.0]:
			_lbox(u + sd * 0.85, 1.55, 0.14, 0.52, top - 0.75, top - 0.3, FIL_COLUMN.darkened(0.04), M_STONE, FIL_COLUMN)
	# The entablature with FILHARMONIA NARODOWA cut in its frieze, the cornice, and the attic's
	# balustrade (a plinth, balusters in panels between posts, the top rail).
	_lbox(m, 0.85, m + 0.2, 1.4, top, top + 1.2, FIL_COLUMN, M_STONE, FIL_COLUMN)
	_fil_word("FILHARMONIA NARODOWA", m, top + 0.3, 0.62, 0.26, 2.26, FIL_INSCRIPTION)
	_lbox(m, 1.0, m + 0.45, 1.6, top + 1.2, top + 1.65, FIL_COLUMN.lightened(0.04), M_STONE, FIL_LEAD)
	_lbox(m, 0.2, m + 0.1, 0.45, top + 1.65, top + 1.95, FIL_WALL, M_STONE, FIL_WALL)
	_lbox(m, 0.2, m + 0.1, 0.45, top + 2.75, top + 2.95, FIL_WALL.lightened(0.04), M_STONE, FIL_LEAD)
	var posts := int(span / 4.6)
	for k in posts + 1:
		_lbox(-0.1 + k * (span + 0.2) / posts, 0.2, 0.22, 0.4, top + 1.95, top + 2.75, FIL_WALL, M_STONE, FIL_WALL)
	var n_bal := int(span / 0.62)
	for k in n_bal:
		var u := 0.31 + k * span / n_bal
		_lbox(u, 0.35, 0.08, 0.08, top + 1.95, top + 2.75, FIL_COLUMN, M_STONE, FIL_COLUMN)
	# The corner at Sienkiewicza (refs/filharmonia 1, 13): the round "fn" sign on a bracket out of the
	# side wall, a red neon ring round the green letters, both faces; the hall's name lower down.
	var disc_at := _w(span + 1.5, -3.0)
	var y_fn := top - 3.2
	var nb := Vector3(_b.x, 0.0, _b.y)
	_lbox(span + 0.75, -3.0, 0.75, 0.05, y_fn + 1.05, y_fn + 1.15, FIL_IRON, M_STONE, FIL_IRON)
	_lbox(span + 0.75, -3.0, 0.75, 0.05, y_fn - 0.05, y_fn + 0.05, FIL_IRON, M_STONE, FIL_IRON)
	# A hidden plate between the two faces joins them to the bracket, and a stone strip on the side
	# wall (the corner's pilaster, from the front's face back past the bracket) carries it.
	_lbox(span + 1.5, -3.0, 0.68, 0.01, y_fn - 0.13, y_fn + 1.23, FIL_IRON, M_STONE, FIL_IRON)
	_ubox(span - 0.05, span + 0.08, -3.8, -0.2, base, top, FIL_WALL, M_STONE, FIL_WALL)
	for sd in [-1.0, 1.0]:
		var c: Vector3 = Vector3(disc_at.x, y_fn + 0.55, disc_at.y) + nb * (0.08 * sd)
		var keep := _mode
		_mode = M_LAMP
		_disc(c, nb * sd, 1.05, 18, FIL_RING)
		_mode = keep
		_disc(c + nb * (0.06 * sd), nb * sd, 0.92, 18, FIL_DARK)
		if sd > 0.0:   # one sign: the neon is seen from both sides (two overlapped from an angle)
			signs.append(["FN", c + nb * 0.09, nb, 0.85, FIL_NEON])
	var n3 := Vector3(_b.x, 0.0, _b.y)
	var name_at := _w(span - FIL_END * 0.5 - 1.0, 0.8)
	signs.append(["SALA", Vector3(name_at.x, base - 1.0, name_at.y), n3, 0.45, FIL_NEON])
	signs.append(["KONCERTOWA", Vector3(name_at.x, base - 2.1, name_at.y), n3, 0.45, FIL_NEON])
	_collide(_rect(m, 1.0, m + 0.3, 1.2))


## An inscription cut in the frieze: `text` in PixelFont's letters as dark stone runs, centred at
## u `cu`, from y `y0`, `h` high, `sx` m a pixel across, standing out to v `v` (the frieze's face).
## The reader faces -v, so the word runs along -u.
func _fil_word(text: String, cu: float, y0: float, h: float, sx: float, v: float, col: Color) -> void:
	var sy := h / 7.0
	var width := 0.0
	for ch in text:
		width += (_pow_glyph_w(ch) + 1) * sx
	width -= sx
	var at := cu - width * 0.5
	for ch in text:
		var lit := {}
		for q: Vector2i in _pow_glyph(ch):
			lit[q] = true
		for q: Vector2i in lit:
			if lit.has(q - Vector2i(1, 0)):
				continue
			var e := q
			while lit.has(e + Vector2i(1, 0)):
				e += Vector2i(1, 0)
			var row := PixelFont.BODY + 6 - q.y
			var u0 := at + q.x * sx
			var u1 := at + (e.x + 1) * sx
			_lbox(2.0 * cu - (u0 + u1) * 0.5, v, (u1 - u0) * 0.5, 0.02, y0 + row * sy, y0 + (row + 1) * sy, col, M_STONE, col)
		at += (_pow_glyph_w(ch) + 1) * sx


## A composer on a window sill: white stone, standing, a cloak to the ankles, one hand at the chest.
func _fil_composer(at: Vector2, y: float) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	var fwd := keep_b
	_o = at
	_a = fwd
	_b = Vector2(-fwd.y, fwd.x)
	var col := FIL_STATUE
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.34, 0.42), y, _rect(0.0, 0.0, 0.22, 0.3), y + 1.85, col, Color(0, 0, 0, 0))
	_frustum(_rect(0.0, 0.0, 0.22, 0.3), y + 1.85, _rect(0.0, 0.0, 0.17, 0.27), y + 2.25, col, col)
	_prism(_circle(_w(0.02, 0.0), 0.15, 6), y + 2.25, y + 2.6, col.lightened(0.03), col, M_STONE, M_STONE)
	var s := _w(0.0, 0.22)
	var h := _w(0.3, 0.0)
	_beam(Vector3(s.x, y + 2.1, s.y), Vector3(h.x, y + 1.7, h.y), 0.13, col)
	_o = keep_o
	_a = keep_a
	_b = keep_b


## Teatr Polski (Karasia 2; Czesław Przybylski, 1912-1913; spec docs/landmarks/specs/teatr_polski.md,
## from the Mac's photos and ortho in docs/landmarks/photo-reports/teatr_polski.md, 2026-11-02).
## The mass stays LoD2's in its skin (cream-grey render, the hall's green copper roof); the model
## adds the Karasia front: the two rounded corner bays (drums) at its ends with balustraded tops,
## round-arched doors and windows on the ground floor, tall windows over a long iron balcony on
## the middle storey, a row of oval windows (oculi) on the top one, the cornice and a stone
## balustrade along the roof edge, and the small green kiosk on the walk.
## Frame: u along the mapped front from its north end, +v out of it to Karasia (west).
const TP_A := Vector2(-299.0, -482.1)
const TP_B := Vector2(-306.0, -499.6)
const TP_DRUMS := [Vector2(-297.6, -479.9), Vector2(-306.6, -502.3)]
const TP_DRUM_R := 2.4
const TP_WALL := Color("#e2ddcd")
const TP_TRIM := Color("#ebe7dc")
const TP_BASE := Color("#c8c2b1")
const TP_DARK := Color("#262c33")
const TP_IRON := Color("#2a2b2c")
const TP_LEAD := Color("#a0a5a5")
const TP_KIOSK := Color("#3f7d5a")
const TP_EAVES := 16.0


func _build_teatr_polski(_site: Dictionary) -> void:
	_o = TP_A
	_a = (TP_B - TP_A).normalized()
	_b = Vector2(-_a.y, _a.x)
	if _b.x > 0.0:
		_b = -_b                  # west, to Karasia
	var span := TP_A.distance_to(TP_B)
	var m := span * 0.5
	_g = minf(map.terrain_height(TP_A.x, TP_A.y), map.terrain_height(TP_B.x, TP_B.y))
	var g := _g
	var top := g + TP_EAVES
	var bays := 5
	var bay := span / bays
	var n3 := Vector3(_b.x, 0.0, _b.y)
	# openings first (they stand off the face): arched doors below, tall windows, oculi on top
	for k in bays:
		var u := (k + 0.5) * bay
		_arch_panel(_w(u, 0.35), _a, _b, 1.05, g + 0.3, g + 3.3, TP_DARK, 0.04, M_GLASS)
		_arch_panel(_w(u, 0.35), _a, _b, 0.85, g + 5.6, g + 9.4, TP_DARK, 0.04, M_GLASS)
		var oc := _w(u, 0.4)
		_disc(Vector3(oc.x, g + 12.6, oc.y), n3, 0.75, 10, TP_TRIM)
		_disc(Vector3(oc.x, g + 12.6, oc.y) + n3 * 0.03, n3, 0.55, 10, TP_DARK)
	_lbox(m, 0.05, m, 0.3, g - 0.5, top, TP_WALL, M_STONE, TP_WALL)
	_lbox(m, 0.25, m + 0.1, 0.45, g - 0.5, g + 0.9, TP_BASE, M_STONE, TP_BASE)
	_lbox(m, 0.3, m, 0.5, g + 4.6, g + 4.9, TP_TRIM, M_STONE, TP_TRIM)        # string course
	_lbox(m, 0.3, m, 0.5, g + 10.4, g + 10.7, TP_TRIM, M_STONE, TP_TRIM)
	# the long iron balcony across the middle storey
	_lbox(m, 0.95, m - 0.6, 0.6, g + 5.2, g + 5.45, TP_TRIM, M_STONE, TP_TRIM)
	_lbox(m, 1.52, m - 0.6, 0.03, g + 5.45, g + 6.4, TP_IRON, M_STONE, TP_IRON)
	# cornice and the balustrade along the roof edge
	_lbox(m, 0.5, m, 0.7, top, top + 0.6, TP_TRIM, M_STONE, TP_LEAD)
	_lbox(m, 0.35, m, 0.12, top + 0.6, top + 1.5, TP_TRIM, M_STONE, TP_TRIM)
	# the drums: round bays to the cornice, a cornice ring and a balustraded top
	for c: Vector2 in TP_DRUMS:
		_prism(_circle(c, TP_DRUM_R, 16), g - 0.5, top, TP_WALL, Color(0, 0, 0, 0), M_STONE, M_STONE)
		_prism(_circle(c, TP_DRUM_R + 0.3, 16), top, top + 0.6, TP_TRIM, TP_LEAD, M_STONE, M_STONE)
		_prism(_circle(c, TP_DRUM_R + 0.35, 16), g - 0.5, g + 0.9, TP_BASE, TP_BASE, M_STONE, M_STONE)
		_parapet(_circle(c, TP_DRUM_R + 0.1, 16), top + 0.6, 0.9, TP_TRIM)
		for side: float in [-1.0, 1.0]:
			var out := (_b + _a * side * 0.55).normalized()
			_arch_panel(c + out * (TP_DRUM_R + 0.02), Vector2(-out.y, out.x), out, 0.55, g + 5.8, g + 9.2, TP_DARK, 0.04, M_GLASS)
	# the green kiosk on the walk
	_lbox(m + 3.0, 4.0, 1.0, 0.75, g, g + 2.5, TP_KIOSK, M_STONE, TP_KIOSK.darkened(0.15))
	_collide(_rect(m + 3.0, 4.0, 1.0, 0.75))


## The Staszic Palace (Pałac Staszica; Corazzi, 1820-1823) on Krakowskie Przedmieście, east side
## across from the University: the mass stays LoD2's (a kept skin); the model adds the plinth band
## and cornice along the street front, a portico of four columns under a pediment at the
## middle, and Thorvaldsen's seated Copernicus on his granite pedestal in front. Spec
## docs/landmarks/specs/staszic.md. Frame: origin at the front's north corner on the outline,
## u south along the front (53 m, straight), +v out of it to the street (west).
const STASZIC := Vector2(-415.8, -405.5)
const STASZIC_AXIS := Vector2(0.166, 0.986)
const STASZIC_MID := 14.0
const STASZIC_WALL := Color("#e6dcc4")
const STASZIC_TRIM := Color("#f0e9d6")
const STASZIC_BASE := Color("#b9ae96")
const STASZIC_ROOF := Color("#6a8f80")
const STASZIC_DOOR := Color("#3a3d40")
const STASZIC_GRANITE := Color("#8f8b85")
const STASZIC_BRONZE := Color("#4a4f46")
const STASZIC_GOLD := Color("#c9a24a")


func _build_staszic(_site: Dictionary) -> void:
	_o = STASZIC
	_a = STASZIC_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)  # (-0.986, 0.166): out of the front, to the street (west)
	var m := STASZIC_MID
	_g = map.terrain_height(_w(m, 3.0).x, _w(m, 3.0).y)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	# the plinth band and the cornice along the whole front
	_lbox(26.75, 0.2, 26.75, 0.3, g - 0.6, g + 1.4, STASZIC_BASE, M_STONE, STASZIC_BASE.lightened(0.05))
	_lbox(27.5, 0.25, 25.5, 0.7, g + 15.2, g + 16.0, STASZIC_TRIM, M_STONE, STASZIC_TRIM)
	for pu: float in [2.6, 51.0]:  # corner pilasters carry the cornice
		_lbox(pu, 0.2, 0.7, 0.3, g + 1.4, g + 15.2, STASZIC_TRIM, M_STONE, STASZIC_TRIM)
	# the portico: stylobate, two steps, four columns, entablature, pediment, three doors
	_lbox(m, 3.0, 7.9, 3.3, g - 0.6, g + 1.2, STASZIC_BASE, M_STONE, STASZIC_BASE.lightened(0.05))
	_lbox(m, 6.7, 6.9, 0.55, g - 0.6, g + 0.65, STASZIC_BASE, M_STONE, STASZIC_BASE.lightened(0.04))
	_mode = M_GLASS
	for u: float in [-3.6, 0.0, 3.6]:
		_wall(_w(m + u - 1.1, 0.4), _w(m + u + 1.1, 0.4), g + 1.4, g + 6.2, _b, STASZIC_DOOR)
	_mode = M_STONE
	for u: float in [-5.4, -1.8, 1.8, 5.4]:
		_column(m + u, 4.3, 0.55, g + 1.2, g + 10.7, STASZIC_TRIM)
	_lbox(m, 2.8, 7.3, 2.6, g + 10.7, g + 11.7, STASZIC_WALL, M_STONE, STASZIC_TRIM)
	_lbox(m, 2.8, 7.6, 2.8, g + 11.7, g + 12.2, STASZIC_TRIM, M_STONE, STASZIC_TRIM)
	var ka := _a
	var kb := _b
	_a = kb
	_b = ka
	_gable(5.4, 0.3, m, 7.4, g + 12.2, 2.4, STASZIC_WALL, STASZIC_ROOF)
	_a = ka
	_b = kb
	var oc := _w(m, 5.45)
	_disc(Vector3(oc.x, g + 13.4, oc.y), Vector3(_b.x, 0.0, _b.y), 0.6, 8, STASZIC_DOOR)
	# Copernicus: granite steps and pedestal, the robed figure seated, an armillary sphere
	var su := m
	var sv := 15.0
	_lbox(su, sv, 2.0, 2.0, g - 0.4, g + 0.3, STASZIC_GRANITE, M_STONE, STASZIC_GRANITE.lightened(0.05))
	_lbox(su, sv, 1.55, 1.55, g + 0.3, g + 0.7, STASZIC_GRANITE, M_STONE, STASZIC_GRANITE.lightened(0.05))
	_lbox(su, sv, 1.0, 1.0, g + 0.7, g + 2.6, STASZIC_GRANITE.lightened(0.1), M_STONE, none)
	_lbox(su, sv, 1.2, 1.2, g + 2.6, g + 2.9, STASZIC_GRANITE, M_STONE, STASZIC_GRANITE.lightened(0.05))
	_lbox(su, sv, 0.55, 0.45, g + 2.9, g + 3.7, STASZIC_BRONZE, M_STONE, STASZIC_BRONZE.lightened(0.05))
	_lbox(su - 0.05, sv, 0.36, 0.3, g + 3.7, g + 4.6, STASZIC_BRONZE, M_STONE, STASZIC_BRONZE.lightened(0.05))
	_lbox(su - 0.05, sv, 0.17, 0.17, g + 4.6, g + 4.95, STASZIC_BRONZE, M_STONE, STASZIC_BRONZE)
	var arm0 := _w(su - 0.1, sv + 0.3)
	var arm1 := _w(su - 0.4, sv + 1.05)
	_beam(Vector3(arm0.x, g + 4.2, arm0.y), Vector3(arm1.x, g + 4.1, arm1.y), 0.1, STASZIC_BRONZE)
	_lbox(su - 0.4, sv + 1.15, 0.2, 0.2, g + 3.95, g + 4.35, STASZIC_GOLD, M_STONE, STASZIC_GOLD)
	# the car meets the stylobate and the pedestal
	_collide(_rect(m, 3.0, 7.9, 3.3))
	_collide(_rect(su, sv, 2.0, 2.0))


# --- Krakowskie Przedmieście from photos (2026-11-02; first pass K1-K5 2026-11-01) -------------

## The street's landmarks, rebuilt from the reference set F's Mac gathered (refs/krakowskie/: 29
## Commons photos and three GUGiK orthophotos; docs/landmarks/photo-reports/krakowskie.md) where
## the first pass (2026-11-01) had only the OpenStreetMap outlines: the Carmelite church's front
## (`karmelici`, a kept skin), Mickiewicz's monument (`mickiewicz`), the University's main gate
## (`brama_uw`) and the portico of Pałac Kazimierzowski behind it (`kazimierzowski`, a kept skin),
## Pałac Czapskich (`czapski`), Pałac Potockich and its gates (`potocki`), the separate gallery
## (`kordegarda`), and Hotel Bristol's corner belvedere (`bristol`, a kept skin). Specs in
## docs/landmarks/specs/: karmelici.md, mickiewicz.md, brama_uw.md, kazimierzowski.md, czapski.md,
## potocki.md, kordegarda.md, bristol.md. Where the report's ortho reading and the mapped outline
## disagree by more than its ±3 m (Bristol's rotunda, the Potocki front), the outline wins, since
## the model must sit on the building the game draws.
const MICK := Vector2(-626.0, -1078.0)  # the plinth's centre (ortho; OSM node (-626, -1075))
const MICK_AXIS := Vector2(0.259, 0.966)  # along the street (south); +v is the street side (west)
const BRAMA := Vector2(-462.0, -642.0)  # the gate's centre on the east building line (ortho, ±4 m)
## The clear opening between the pavilions (the University's own figure, 3.8 x 4.5 m; F 2026-11-03),
## so the pavilions (4.4 m square) stand at u ±(1.9 + 2.2); side gates 3 m, piers outside them.
const BRAMA_OPEN := Vector2(3.8, 4.5)
const BRAMA_PAV := 4.1
const BRAMA_PIER := 9.8

const KAZIM := Vector2(-268.0, -730.0)  # in front of the centre risalit, facing WSW down the avenue
const KAZIM_OUT := Vector2(-0.909, 0.416)
const CZAP := Vector2(-599.3, -600.5)  # the centre risalit's face, facing east over the forecourt
const CZAP_OUT := Vector2(0.964, -0.266)
const POTOCKI := Vector2(-683.3, -919.0)
const POTOCKI_AXIS := Vector2(-0.2, -0.98)
## The mapped palace breaks in metres along the court front (u) and east toward the street (v).
## The open end of each range meets its separate street pavilion.
const POTOCKI_PLAN := [
	[-9.5, -22.0], [60.4, -22.4], [60.2, 16.45], [56.55, 16.45], [55.65, 46.0], [45.55, 46.0],
	[46.45, 15.5], [49.25, 7.9], [49.2, -2.4], [8.95, -2.4], [8.95, 0.02], [-0.95, 0.02],
	[-0.65, 14.0], [1.75, 17.0], [3.15, 48.2], [-8.05, 48.2], [-8.86, -3.5], [-8.5, -16.0],
]
## The upper hips share a continuous ridge around the court. Each point matches an eave corner.
const POTOCKI_RIDGE := [
	[-4.2, -12.4], [54.4, -12.2], [54.8, 12.0], [51.8, 15.0], [51.0, 42.0], [50.3, 42.0],
	[50.6, 16.0], [53.7, 8.0], [51.3, -10.9], [7.7, -11.1], [6.0, -10.9], [-3.8, -10.7],
	[-3.4, 13.5], [-2.6, 16.5], [-1.9, 44.5], [-3.3, 44.5], [-5.3, -4.0], [-4.7, -9.0],
]
## The main block is taller than the narrow side ranges where the roofs turn into the court.
const POTOCKI_RIDGE_Y := [18.6, 18.6, 17.0, 16.55, 16.55, 16.55, 16.55, 17.0, 18.6,
		18.6, 18.6, 18.6, 16.55, 16.55, 16.55, 16.55, 17.0, 18.6]
const POTOCKI_ENDS := [
	[[45.55, 46.0], [55.65, 46.0], [55.93, 56.01], [45.26, 56.8]],
	[[-8.05, 48.2], [3.15, 48.2], [3.69, 59.58], [-7.85, 60.45]],
]
## The two street gates of Pałac Potockich, each between a wing's end and the Kordegarda.
const POTOCKI_GATES := [[Vector2(-636.6, -974.4), Vector2(-631.6, -963.6)],
		[Vector2(-626.9, -946.6), Vector2(-625.4, -935.2)]]
const KORDEGARDA := Vector2(-626.3, -947.5)
const KORDEGARDA_NORTH := Vector2(-630.1, -962.9)
const BRISTOL_TOWER := Vector2(-557.8, -894.0)  # the rounded south-west corner at Karowa
const BRISTOL_KAROWA_END := Vector2(-504.6, -918.8)  # where the main block turns away from Karowa
const BRISTOL_KRAK_NORTH := Vector2(-583.0, -933.2)
const BRISTOL_KRAK_SOUTH := Vector2(-562.4, -893.6)
const BRISTOL_BAY := 4.4
const BRISTOL_MEZZ := 6.6  # 5.2 m ground floor and 1.4 m mezzanine
const BRISTOL_SILL := 7.28
const BRISTOL_ANNEX_TOP := 18.4
const BRISTOL_CORNICE := 25.2
const BRISTOL_MANSARD_INSET := 1.95
const BRISTOL_ROOF := 30.05
const BRISTOL_DRUM_TOP := 32.4
# K6 (2026-11-01): the two statues of Krakowskie Przedmieście's north end, spots projected from
# their published coordinates (Prus 52.24173 N 21.01636 E, Twardowski Square; Wyszyński
# 52.24112 N 21.01661 E, in front of the Visitationists' church); the facings are estimates.
const PRUS := Vector2(-519.7, -860.3)
const WYSZYNSKI := Vector2(-503.0, -792.6)
const STREET_AXIS := Vector2(0.37, 0.93)  # along Krakowskie Przedmieście here (south); +v is west
const KP_STONE := Color("#e2d8c0")
const KP_TRIM := Color("#f1eadb")
const KP_BASE := Color("#b3a994")

const KP_BRONZE := Color("#5e5c4c")
const KP_GRANITE := Color("#8d8a86")
const KP_COPPER := Color("#6f9382")
const KP_IRON := Color("#25282a")

# The photos' colours (report sections 1-6).
const MICK_GRANITE := Color("#cfcac0")
const MICK_BALUSTER := Color("#d8d4cc")
const MICK_BRONZE := Color("#3a3a32")
const MICK_PATINA := Color("#4a5048")
const MICK_FLAME := Color("#c9a13a")
const BRAMA_WHITE := Color("#f2f0ea")
const BRAMA_TRIM := Color("#dcd6c8")
const KAZIM_ROOF := Color("#b5503a")
const CZAP_WALL := Color("#d3644e")
const CZAP_SHADE := Color("#b5503f")
const CZAP_WHITE := Color("#f2efe8")
const CZAP_ROOF := Color("#a8503c")
## Palace and gallery colours from the v2 spec, with a darker hedge and plinth for depth.
const POTOCKI_WALL := Color("#ede8dc")
const POTOCKI_ROOF := Color("#d0643a")  # orange terracotta, as the 3D Tiles views read it (was #c5502f, deep red)
const POTOCKI_TRIM := Color("#f7f4ec")
const POTOCKI_IRON := Color("#1f2224")
const POTOCKI_SCULPT := Color("#e4ded0")
const POTOCKI_HEDGE := Color("#485f36")
const POTOCKI_PLINTH := Color("#b3a994")
const POTOCKI_TURF := Color("#6f8f4e")
const POTOCKI_PAVING := Color("#cfc6b4")
const POTOCKI_LAMP := Color("#ffd27a")
const POTOCKI_EAVE := 12.4
const POTOCKI_CURB := 15.2
const KORD_WHITE := Color("#efede6")
const KORD_SCULPT := Color("#c9c7c0")
const KORD_ROOF := Color("#8d8b86")
const KORD_GLASS := Color("#3a3d40")
const KORD_DOOR := Color("#4a3328")
const BRISTOL_WALL := Color("#e9e1c8")
const BRISTOL_SHADE := Color("#cfc6ac")
const BRISTOL_SLATE := Color("#5d6266")
const BRISTOL_ZINC := Color("#a9adb0")
const BRISTOL_GLASS := Color("#33383e")


func _find_krakowskie() -> void:
	_o = MICK
	_a = MICK_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_add_site("mickiewicz", [_rect(0.0, 1.4, 8.6, 6.9)])
	_add_site("prus", [_circle(PRUS, 3.2, 12)])
	_add_site("wyszynski", [_circle(WYSZYNSKI, 3.6, 12)])
	_o = BRAMA
	_a = STREET_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_add_site("brama_uw", [_rect(0.0, 0.0, BRAMA_PIER + 0.8, 2.6)])
	_find_uw_kampus()
	var guard := _landmark("Galeria Kordegarda")
	if guard.size() >= 3:
		_add_site("kordegarda", [guard])
		if not sites.is_empty() and sites[-1]["key"] == "kordegarda":
			sites[-1]["ring"] = guard
	var czap := _landmark("Pałac Czapskich")
	if czap.size() >= 3:
		_add_site("czapski", [_largest(Geometry2D.offset_polygon(czap, 0.6, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == "czapski":
			sites[-1]["ring"] = _simplify(czap, 0.5)


## A gilt candelabrum on a post (Mickiewicz's terrace): a bronze stem, three arms with globes and
## the gilt flame on top.
func _kp_candelabrum(p: Vector2, y: float, h: float) -> void:
	_prism(_circle(p, 0.32, 6), y, y + 0.6, MICK_BRONZE, MICK_BRONZE, M_STONE, M_STONE)
	_frustum(_circle(p, 0.16, 6), y + 0.6, _circle(p, 0.09, 6), y + h - 1.2, MICK_BRONZE)
	_prism(_circle(p, 0.5, 6), y + h - 1.2, y + h - 1.05, MICK_BRONZE, MICK_BRONZE, M_STONE, M_STONE)
	for k in 3:
		var q := p + Vector2.from_angle(TAU * k / 3.0) * 0.42
		_prism(_circle(q, 0.17, 6), y + h - 1.05, y + h - 0.7, Color("#f0dfae"), Color("#f0dfae"), M_LAMP, M_LAMP)
	_frustum(_circle(p, 0.09, 6), y + h - 1.05, _circle(p, 0.07, 6), y + h - 0.45, MICK_BRONZE)
	_frustum(_circle(p, 0.2, 6), y + h - 0.45, _circle(p, 0.02, 6), y + h, MICK_FLAME)


## Adam Mickiewicz's monument (Cyprian Godebski, 1898), photos 1-4: in its own lawn square on the
## east side, facing the street (west). A raised granite terrace 16 x 10 m, 1.6 m high, with a
## stone balustrade on its front and sides, a wide flight of eight steps from the street and a
## second on the north side, a bronze candelabrum with gilt flames on each corner; on it the
## stepped pedestal with a cartouche and a bronze wreath at its foot, the tall shaft with a
## bronze medallion, and the poet standing (right hand on his chest, cloak), 13.5 m in all.
## Frame: origin at the plinth's centre, u south along the street, +v west (the street side).
func _build_mickiewicz(_site: Dictionary) -> void:
	_o = MICK
	_a = MICK_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(MICK.x, MICK.y)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var t := g + 1.6  # the terrace
	_mode = M_STONE
	_lbox(0.0, 0.0, 8.0, 5.0, g - 0.5, t, MICK_GRANITE.darkened(0.08), M_STONE, MICK_GRANITE.lightened(0.03))
	for k in 8:  # the street flight, 6 m wide
		_lbox(0.0, 5.0 + 0.35 * (8 - k) * 0.5, 3.0, 0.175 * (8 - k), g - 0.5, g + 0.2 * (k + 1), MICK_GRANITE,
				M_STONE, MICK_GRANITE.lightened(0.04))
	for k in 4:  # the north flight, 4 m wide
		_lbox(-8.0 - 0.35 * (4 - k) * 0.5, 0.0, 0.175 * (4 - k), 2.0, g - 0.5, g + 0.4 * (k + 1), MICK_GRANITE,
				M_STONE, MICK_GRANITE.lightened(0.04))
	# the balustrade: the front either side of the flight, the two sides (the north one broken
	# by its flight), the back
	for sd: float in [-1.0, 1.0]:
		_kp_balustrade(sd * 3.3, 4.8, sd * 7.8, 4.8, t, 0.95, MICK_BALUSTER, 2.3)
		_kp_balustrade(7.8, sd * 4.8, 7.8, sd * 0.4, t, 0.95, MICK_BALUSTER, 2.2)
		_kp_balustrade(-7.8, sd * 4.8, -7.8, sd * 2.3, t, 0.95, MICK_BALUSTER, 2.5)
	_kp_balustrade(-7.8, -4.8, 7.8, -4.8, t, 0.95, MICK_BALUSTER, 3.9)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_kp_candelabrum(_w(su * 7.2, sv * 4.2), t, 5.0)
	# the pedestal: two steps, the die with the cartouche, the bronze wreath group at its foot
	_lbox(0.0, 0.0, 2.6, 2.6, t, t + 0.5, MICK_GRANITE, M_STONE, MICK_GRANITE.lightened(0.05))
	_lbox(0.0, 0.0, 2.1, 2.1, t + 0.5, t + 1.0, MICK_GRANITE, M_STONE, MICK_GRANITE.lightened(0.05))
	_lbox(0.0, 0.0, 1.7, 1.7, t + 1.0, t + 3.2, MICK_GRANITE.lightened(0.03), M_STONE, none)
	_lbox(0.0, 1.72, 0.8, 0.05, t + 1.6, t + 2.8, MICK_GRANITE.lightened(0.1), M_STONE, MICK_GRANITE)  # cartouche
	_lbox(0.0, 2.1, 1.4, 0.35, t + 1.0, t + 1.8, MICK_PATINA, M_STONE, MICK_PATINA)  # wreath and foliage
	_lbox(0.0, 0.0, 1.9, 1.9, t + 3.2, t + 3.6, MICK_GRANITE.lightened(0.06), M_STONE, MICK_GRANITE.lightened(0.1))
	# the shaft with its medallion, a cornice
	_lbox(0.0, 0.0, 1.05, 1.05, t + 3.6, t + 9.4, MICK_GRANITE.lightened(0.08), M_STONE, none)
	var med := _w(0.0, 1.08)
	_disc(Vector3(med.x, t + 6.4, med.y), Vector3(_b.x, 0.0, _b.y), 0.65, 8, MICK_PATINA)
	_lbox(0.0, 0.0, 1.35, 1.35, t + 9.4, t + 9.9, MICK_GRANITE.lightened(0.06), M_STONE, MICK_GRANITE.lightened(0.1))
	# the poet: cloak, chest, head, the right hand on the chest
	_kp_figure(0.0, 0.0, t + 9.9, 4.5, MICK_PATINA)
	_lbox(0.3, 0.4, 0.14, 0.12, t + 9.9 + 3.0, t + 9.9 + 3.35, MICK_PATINA, M_STONE, MICK_PATINA)
	_collide(_rect(0.0, 1.4, 8.0, 6.4))


## Pałac Kazimierzowski (the rector's palace at the far end of the campus avenue), photos 16-17:
## the mass stays LoD2's (a kept skin, now in its ochre with a red tile roof); the model adds the
## centre risalit's front, which closes the vista from the gate: a rusticated ground floor with
## three round-arched doors, four white Corinthian columns over two storeys on it, an entablature
## and a triangular pediment. Frame: origin in front of the risalit, u along the front (SSE), +v out
## of it (west-south-west, down the avenue).
func _build_kazimierzowski(_site: Dictionary) -> void:
	_o = KAZIM
	_b = KAZIM_OUT.normalized()
	_a = Vector2(_b.y, -_b.x)
	_g = map.terrain_height(KAZIM.x, KAZIM.y)
	var g := _g
	var ochre := Color("#e2c77a")
	_mode = M_STONE
	_lbox(0.0, 0.5, 6.4, 0.9, g - 0.5, g + 4.6, ochre.lightened(0.12), M_STONE, ochre)  # the rusticated porch
	for k in 4:  # its courses
		_lbox(0.0, 1.42, 6.4, 0.04, g + 0.6 + k * 1.0, g + 0.72 + k * 1.0, ochre.darkened(0.1), M_STONE, ochre)
	for u: float in [-3.2, 0.0, 3.2]:
		_kp_arch_open(u, 1.5, g + 0.0, g + 2.5, 0.85, KP_WOOD)
	_lbox(0.0, 0.6, 6.5, 1.0, g + 4.6, g + 5.0, KAZIM_WHITE, M_STONE, KAZIM_WHITE)
	for u: float in [-4.5, -1.5, 1.5, 4.5]:
		_column(u, 0.9, 0.42, g + 5.0, g + 12.6, KAZIM_WHITE)
	_lbox(0.0, 0.4, 6.0, 0.9, g + 12.6, g + 13.6, KAZIM_WHITE, M_STONE, KAZIM_WHITE)
	var ka := _a
	var kb := _b
	_a = kb
	_b = ka
	_gable(1.3, -0.5, 0.0, 6.0, g + 13.6, 2.4, KAZIM_WHITE, KAZIM_ROOF)
	_a = ka
	_b = kb
	_collide(_rect(0.0, 0.5, 6.4, 0.9))


const KAZIM_WHITE := Color("#f3f1ea")


# --- The University's main campus (F's 21 photos, 2026-11-15) ---------------------------------

## Kampus Centralny Uniwersytetu Warszawskiego behind the main gate, from F's photos of
## 2026-11-15 (refs/uw_campus/f_photos: the gate, Pałac Uruskich, the Old Library's front and
## flank, Pałac Kazimierzowski's garden front, the escarpment wall over Powiśle, the guards'
## kiosk and their cart, the campus board's numbered plan 1-23 and aerial), OSM outlines and LoD2
## heights. Spec docs/landmarks/specs/uw_kampus.md. The board's numbers: 1 the gate (`brama_uw`),
## 3 Pałac Czetwertyńskich-Uruskich (`uruski`, OSM "Wydział Geografii..."), 13 Pałac
## Kazimierzowski (`kazimierzowski`, its garden front added here), 17 the Old Library (`stara_buw`,
## OSM "Stary BUW"), the escarpment wall (`uw_skarpa`, OSM wall line 1629), the guards' kiosk
## (`uw_straz`, OSM kiosk "Ruch") and the campus furniture (`uw_kampus`: bollards and chains, the
## flagpoles, the howitzer in the palace garden).

const UW_CREAM := Color("#ebdcb6")      ## Pałac Uruskich's warm cream plaster (photos 8047, 8049)
const UW_CREAM_LIT := Color("#f2e7cb")  ## its pilasters, cornice and window surrounds
const UW_LIB := Color("#ede4c9")        ## the Old Library's pale stone (8056)
const UW_LIB_TRIM := Color("#f5efdc")   ## its columns, balustrades and cornice
const UW_COPPER := Color("#7aa08e")     ## the Old Library's green copper roof (8070)
const UW_YELLOW := Color("#e6cd7e")     ## Kazimierzowski's garden front (8065, 8066)
const UW_BRICK := Color("#9a4a36")      ## the escarpment wall's brick (8066-8068)
const UW_BRICK_DARK := Color("#7d3a2b")
const UW_CAP := Color("#b9b3a5")        ## its concrete coping
const UW_KIOSK := Color("#2f5a48")      ## the guards' kiosk, green panelling (8063, 8074)
const UW_KIOSK_DARK := Color("#21423a")
const UW_TILE := Color("#c4553a")       ## its red sheet-tile roof
const UW_BLIND := Color("#d6d4c8")      ## the pale blinds behind its windows

## The Old Library's front (the board's 17): the outline's west face, north end to south end,
## so +v points out (west, down the avenue to the gate). The middle (u 6.1-19.4) stands 2.9 m out.
const UW_LIB_N := Vector2(-334.9, -713.7)
const UW_LIB_S := Vector2(-324.3, -690.5)
## Pałac Uruskich's street front (the board's 3): north end to south end, +v out to the street.
const UW_URU_N := Vector2(-487.3, -691.7)
const UW_URU_S := Vector2(-469.2, -650.5)
## Kazimierzowski's garden front (east, over the escarpment): the middle risalit's face, south
## end to north end so +v points east, out over Powiśle.
const UW_KAZ_S := Vector2(-238.7, -736.0)
const UW_KAZ_N := Vector2(-244.1, -747.6)


func _find_uw_kampus() -> void:
	var kiosk := _landmark_near("Ruch", Vector2(-402.0, -691.0), 20.0)
	if kiosk.size() >= 3:
		_add_site("uw_straz", [_largest(Geometry2D.offset_polygon(kiosk, 0.5, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == "uw_straz":
			sites[-1]["ring"] = kiosk


## The campus's quiet sites (no card): found with the other quiet sites at the end of the list,
## because the cards (`info`) skip quiet sites and a carded site after one gets another's tap id.
func _find_uw_kampus_quiet() -> void:
	# The escarpment wall: a thin zone along the line (no building's centre falls in it).
	var wall := _uw_skarpa_line()
	if wall.size() >= 2:
		var band := Geometry2D.offset_polyline(wall, 2.0, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT)
		if not band.is_empty():
			_add_site("uw_skarpa", [_largest(band)])
			if not sites.is_empty() and sites[-1]["key"] == "uw_skarpa":
				sites[-1]["line"] = wall
				sites[-1]["quiet"] = true
	# The furniture: thin zones round each row (bollards in front of Uruski, the flagpoles).
	_o = UW_URU_N
	_a = (UW_URU_S - UW_URU_N).normalized()
	_b = Vector2(-_a.y, _a.x)
	var zones: Array = [_rect(23.0, 3.0, 22.0, 0.6)]
	_o = UW_LIB_N
	_a = (UW_LIB_S - UW_LIB_N).normalized()
	_b = Vector2(-_a.y, _a.x)
	zones.append(_rect(12.8, 13.0, 19.0, 0.8))
	_add_site("uw_kampus", zones)
	if not sites.is_empty() and sites[-1]["key"] == "uw_kampus":
		sites[-1]["quiet"] = true


## OSM's escarpment wall (way 1629 of the 2026-11-15 map), copied here: `lines` reach only the
## sectors, and the site must be found the same on both city paths.
const UW_SKARPA := [-210.5, -650.9, -214.2, -658.9, -208.4, -661.6, -214.3, -674.7, -213.2, -675.7, -212.6, -676.6, -212.3, -677.9, -212.0, -678.7, -212.4, -680.4, -213.5, -681.9, -214.7, -682.7, -216.2, -683.0, -219.4, -706.0, -219.8, -709.2, -215.7, -710.9, -221.0, -722.9, -212.4, -726.9, -231.3, -773.4, -241.6, -781.5, -292.2, -821.1, -299.0, -822.8, -317.5, -819.6, -361.8, -811.5, -365.1, -815.5]


func _uw_skarpa_line() -> PackedVector2Array:
	return _pts(UW_SKARPA)


## A segmental (curved) gable on a face in the local frame: the face at v (its out side towards
## +v when `side` is 1, -v when -1), from u - hw to u + hw, its foot at y, its crown `rise` over it;
## the face in `col`, a moulding along the curve in `trim` and its top running `depth` back in.
func _uw_arc_gable(cu: float, v: float, hw: float, y: float, rise: float, depth: float, col: Color, trim: Color,
		side := 1.0) -> void:
	var seg := 8
	var n3 := Vector3(_b.x, 0.0, _b.y) * side
	var prev_u := cu - hw
	var prev_y := y
	var c0 := _w(cu, v)
	for k in range(1, seg + 1):
		var t := float(k) / seg
		var uu := cu - hw + 2.0 * hw * t
		var yy := y + rise * sin(PI * t)
		var p0 := _w(prev_u, v)
		var p1 := _w(uu, v)
		var q0 := _w(prev_u, v + side * 0.08)
		var q1 := _w(uu, v + side * 0.08)
		var e0 := _w(prev_u, v - side * depth)
		var e1 := _w(uu, v - side * depth)
		# The face as a fan from the base's middle: a quad down to the base line has no height
		# at the ends (degenerate triangles in check_mesh_quality).
		_tri(Vector3(c0.x, y, c0.y), Vector3(p0.x, prev_y, p0.y), Vector3(p1.x, yy, p1.y), n3, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		if side > 0.0:
			_quad(Vector3(q0.x, prev_y, q0.y), Vector3(q1.x, yy, q1.y), Vector3(q1.x, yy + 0.22, q1.y),
					Vector3(q0.x, prev_y + 0.22, q0.y), n3, trim)
			_quad(Vector3(q0.x, prev_y + 0.22, q0.y), Vector3(q1.x, yy + 0.22, q1.y), Vector3(e1.x, yy + 0.22, e1.y),
					Vector3(e0.x, prev_y + 0.22, e0.y), Vector3.UP, trim.darkened(0.05))
		else:
			_quad(Vector3(q1.x, yy, q1.y), Vector3(q0.x, prev_y, q0.y), Vector3(q0.x, prev_y + 0.22, q0.y),
					Vector3(q1.x, yy + 0.22, q1.y), n3, trim)
			_quad(Vector3(q1.x, yy + 0.22, q1.y), Vector3(q0.x, prev_y + 0.22, q0.y), Vector3(e0.x, prev_y + 0.22, e0.y),
					Vector3(e1.x, yy + 0.22, e1.y), Vector3.UP, trim.darkened(0.05))
		prev_u = uu
		prev_y = yy


## The University's main gate (Brama Główna, Krakowskie Przedmieście 26/28; Stefan Szyller,
## 1910), rebuilt from F's photos 8047-8049 (2026-11-15): two white pavilions, each on a plinth
## with a pair of banded pilasters either side of a shell-headed niche and its statue (Minerva
## north, Apollo south), garland capitals, an entablature, a broken segmental pediment round a
## big cartouche, a stepped attic with scrolls and an iron lamp on a post at the top; the three
## flags on the south pavilion. Between them the wrought-iron gate's two leaves and its scrolled
## arch with the crowned eagle; outside each pavilion a narrow iron side gate with a scrolled
## overthrow, and the outer pier, banded like the pilasters, with its carved urn.
## Frame: origin at the gate's centre on the building line, u south along the street, +v out to
## the street (west-south-west).
func _build_brama_uw(_site: Dictionary) -> void:
	_o = BRAMA
	_a = STREET_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(BRAMA.x, BRAMA.y)
	var g := _g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var shade := BRAMA_TRIM.darkened(0.12)
	var iron := KP_IRON
	for sd: float in [-1.0, 1.0]:
		var u := sd * BRAMA_PAV
		# the pavilion: plinth, body, the banded pilaster pairs, the niche and its statue
		_lbox(u, 0.0, 2.35, 2.35, g - 0.5, g + 0.9, BRAMA_TRIM, M_STONE, BRAMA_TRIM)
		_lbox(u, 0.0, 2.2, 2.2, g + 0.9, g + 5.9, BRAMA_WHITE, M_STONE, none)
		for su: float in [-1.0, 1.0]:
			for k in 2:
				var pu := u + su * (1.85 - 0.62 * k)
				_lbox(pu, 2.26, 0.26, 0.08, g + 0.9, g + 5.4, BRAMA_WHITE.lightened(0.03), M_STONE, BRAMA_WHITE)
				for r in 6:  # the bands
					_lbox(pu, 2.35, 0.27, 0.02, g + 1.25 + 0.7 * r, g + 1.33 + 0.7 * r, shade, M_STONE, shade)
				_lbox(pu, 2.3, 0.3, 0.1, g + 5.4, g + 5.75, BRAMA_TRIM, M_STONE, BRAMA_TRIM)  # garland capital
		_kp_arch_open(u, 2.25, g + 1.7, g + 4.3, 0.62, shade.darkened(0.2))
		_lbox(u, 2.4, 0.55, 0.18, g + 1.45, g + 1.75, BRAMA_TRIM, M_STONE, BRAMA_TRIM)  # the statue's console
		_kp_figure(u, 2.3, g + 1.75, 2.5, BRAMA_WHITE.darkened(0.06))
		# the entablature, the broken segmental pediment and its cartouche
		_lbox(u, 0.0, 2.4, 2.4, g + 5.9, g + 6.5, BRAMA_TRIM, M_STONE, BRAMA_TRIM)
		_lbox(u, 0.0, 2.55, 2.55, g + 6.5, g + 6.75, BRAMA_WHITE, M_STONE, BRAMA_WHITE)
		for sv: float in [-1.0, 1.0]:  # the segmental pediment on the street and campus faces
			_uw_arc_gable(u, sv * 2.5, 2.5, g + 6.75, 1.1, 0.35, BRAMA_WHITE, BRAMA_TRIM, sv)
		var cart := _w(u, 2.66)  # clear of the pediment's trim at v 2.58 (2 cm apart z-fought)
		_lbox(u, 2.15, 0.85, 0.4, g + 6.75, g + 8.6, BRAMA_WHITE.lightened(0.02), M_STONE, BRAMA_WHITE)
		_disc(Vector3(cart.x, g + 7.65, cart.y), Vector3(_b.x, 0.0, _b.y), 0.62, 8, BRAMA_TRIM)
		_disc(Vector3(cart.x, g + 7.65, cart.y) + Vector3(_b.x, 0.0, _b.y) * 0.04, Vector3(_b.x, 0.0, _b.y), 0.42, 8, BRAMA_WHITE)
		# the stepped attic with its scrolls, its dark cap, the iron lamp on its post
		_lbox(u, 0.0, 1.9, 1.9, g + 6.75, g + 8.3, BRAMA_WHITE, M_STONE, BRAMA_WHITE)
		for su: float in [-1.0, 1.0]:
			var sc := _w(u + su * 1.3, 0.0)
			_frustum(_circle(sc, 0.5, 6), g + 8.3, _circle(sc, 0.18, 6), g + 9.0, BRAMA_TRIM, BRAMA_TRIM)
		_lbox(u, 0.0, 1.1, 1.1, g + 8.3, g + 9.4, BRAMA_WHITE, M_STONE, BRAMA_WHITE)
		_lbox(u, 0.0, 1.2, 1.2, g + 9.4, g + 9.52, Color("#77756f"), M_STONE, Color("#8a8882"))
		_lbox(u, 0.0, 0.55, 0.55, g + 9.6, g + 10.2, BRAMA_WHITE, M_STONE, BRAMA_TRIM)
		var c := _w(u, 0.0)
		_prism(_circle(c, 0.06, 6), g + 10.2, g + 12.6, iron, iron, M_STONE, M_STONE)
		_frustum(_circle(c, 0.16, 6), g + 12.6, _circle(c, 0.24, 6), g + 13.1, Color("#f0dfae"), none)
		_mode = M_LAMP
		_prism(_circle(c, 0.2, 6), g + 12.65, g + 13.05, Color("#f0dfae"), none, M_LAMP)
		_mode = M_STONE
		_frustum(_circle(c, 0.28, 6), g + 13.1, _circle(c, 0.04, 6), g + 13.45, iron, iron)
		# the outer pier: plinth, banded shaft, cornice, the carved urn
		var p := sd * BRAMA_PIER
		_lbox(p, 0.0, 0.75, 0.75, g - 0.3, g + 0.8, BRAMA_TRIM, M_STONE, BRAMA_TRIM)
		_lbox(p, 0.0, 0.62, 0.62, g + 0.8, g + 5.1, BRAMA_WHITE, M_STONE, none)
		for r in 6:
			_lbox(p, 0.0, 0.64, 0.64, g + 1.2 + 0.68 * r, g + 1.27 + 0.68 * r, shade, M_STONE, shade)
		_lbox(p, 0.0, 0.8, 0.8, g + 5.1, g + 5.55, BRAMA_TRIM, M_STONE, BRAMA_TRIM)
		_lbox(p, 0.0, 0.5, 0.5, g + 5.55, g + 6.0, BRAMA_WHITE, M_STONE, BRAMA_WHITE)
		var q := _w(p, 0.0)
		_frustum(_circle(q, 0.22, 8), g + 6.0, _circle(q, 0.58, 8), g + 6.6, BRAMA_TRIM)
		_frustum(_circle(q, 0.58, 8), g + 6.6, _circle(q, 0.4, 8), g + 7.0, BRAMA_TRIM)
		_frustum(_circle(q, 0.4, 8), g + 7.0, _circle(q, 0.1, 8), g + 7.5, BRAMA_TRIM, BRAMA_TRIM)
		# the side gate between the pavilion and the pier: frame, bars, the scrolled overthrow
		var g0 := BRAMA_PAV + 2.2
		var g1 := BRAMA_PIER - 0.62
		var gu := sd * (g0 + g1) * 0.5
		var gw := (g1 - g0) * 0.5
		_lbox(gu, 0.0, gw, 0.04, g + 0.2, g + 0.32, iron, M_STONE, iron)
		_lbox(gu, 0.0, gw, 0.04, g + 3.6, g + 3.72, iron, M_STONE, iron)
		var bars := maxi(int(gw * 2.0 / 0.32), 4)
		for k in bars + 1:
			_lbox(gu - gw + 2.0 * gw * k / bars, 0.0, 0.025, 0.025, g + 0.2, g + 3.72, iron, M_STONE, iron)
		for k in 3:  # the overthrow's scrolls, rising to the middle
			var su := gu + (float(k) - 1.0) * gw * 0.6
			var top := g + 3.72 + (0.9 if k == 1 else 0.55)
			_lbox(su, 0.0, gw * 0.28, 0.03, top - 0.08, top, iron, M_STONE, iron)
			_lbox(su, 0.0, 0.03, 0.03, g + 3.72, top, iron, M_STONE, iron)
		_disc(Vector3(_w(gu, 0.05).x, g + 2.0, _w(gu, 0.05).y), Vector3(_b.x, 0.0, _b.y), 0.35, 8, iron)
	# the flags on the south pavilion's street face (Poland, Warsaw, the EU)
	var flags: Array = [[Color("#f3f1ee"), Color("#d4213d")], [Color("#e9c331"), Color("#c8322e")], [Color("#2a4a9a"), Color("#2a4a9a")]]
	for k in 3:
		var fu := BRAMA_PAV - 0.5 + 0.5 * k
		var base := _w(fu, 2.42)
		var tip := _w(fu + 0.35 * (k - 1), 3.3)
		var n3 := Vector3(_a.x, 0.0, _a.y)
		var pole := Vector3(_a.x, 0.0, _a.y) * 0.025
		_quad(Vector3(base.x, g + 4.4, base.y) - pole, Vector3(tip.x, g + 5.9, tip.y) - pole, Vector3(tip.x, g + 5.9, tip.y) + pole,
				Vector3(base.x, g + 4.4, base.y) + pole, Vector3(_b.x, 0.0, _b.y), iron)
		var f: Array = flags[k]
		_quad(Vector3(tip.x, g + 5.85, tip.y), Vector3(base.x, g + 4.5, base.y), Vector3(base.x, g + 3.95, base.y),
				Vector3(tip.x, g + 5.3, tip.y), n3, f[0])
		_quad(Vector3(base.x, g + 4.5, base.y), Vector3(tip.x, g + 5.85, tip.y), Vector3(tip.x, g + 5.3, tip.y),
				Vector3(base.x, g + 3.95, base.y), -n3, f[0])
		_quad(Vector3(tip.x, g + 5.3, tip.y), Vector3(base.x, g + 3.95, base.y), Vector3(base.x, g + 3.4, base.y),
				Vector3(tip.x, g + 4.75, tip.y), n3, f[1])
		_quad(Vector3(base.x, g + 3.95, base.y), Vector3(tip.x, g + 5.3, tip.y), Vector3(tip.x, g + 4.75, tip.y),
				Vector3(base.x, g + 3.4, base.y), -n3, f[1])
	# the main gate: two leaves of bars with a scrolled band, the arch of scrolls, the eagle
	var hw := BRAMA_OPEN.x * 0.5  # the clear opening, 3.8 x 4.5 m (University, bgl.uw.edu.pl)
	var top := BRAMA_OPEN.y
	_lbox(0.0, 0.0, hw, 0.05, g + 0.25, g + 0.4, iron, M_STONE, iron)
	_lbox(0.0, 0.0, hw, 0.05, g + 1.9, g + 2.0, iron, M_STONE, iron)
	_lbox(0.0, 0.0, hw, 0.05, g + top - 0.15, g + top, iron, M_STONE, iron)
	_lbox(0.0, 0.0, 0.05, 0.06, g + 0.25, g + top, iron, M_STONE, iron)  # where the leaves meet
	for k in 13:
		var bu := -hw + 0.15 + (2.0 * hw - 0.3) * k / 12.0
		_lbox(bu, 0.0, 0.022, 0.022, g + 0.25, g + top, iron, M_STONE, iron)
	for sd: float in [-1.0, 1.0]:  # a ring of scrolls in each leaf
		var rc := _w(sd * hw * 0.5, 0.06)
		_disc(Vector3(rc.x, g + 1.15, rc.y), Vector3(_b.x, 0.0, _b.y), 0.55, 8, iron)
		_disc(Vector3(rc.x, g + 1.15, rc.y) + Vector3(_b.x, 0.0, _b.y) * 0.04, Vector3(_b.x, 0.0, _b.y), 0.4, 8, BRAMA_TRIM.darkened(0.55))
	for k in 7:  # the arch: scroll bars rising to the eagle
		var t := (float(k) - 3.0) / 3.0
		var au := t * hw * 0.95
		var ah := 1.35 * (1.0 - t * t)
		_lbox(au, 0.0, 0.03, 0.03, g + top, g + top + ah, iron, M_STONE, iron)
		if k < 6:
			var t1 := (float(k) - 2.0) / 3.0
			var bh := 1.35 * (1.0 - t1 * t1)
			_lbox(au + hw * 0.95 / 6.0, 0.0, hw * 0.95 / 6.0, 0.03, g + top + (ah + bh) * 0.5 - 0.05, g + top + (ah + bh) * 0.5 + 0.05,
					iron, M_STONE, iron)
	_lbox(0.0, 0.0, 0.32, 0.1, g + top + 1.35, g + top + 2.0, iron, M_STONE, iron)  # the eagle
	_lbox(0.0, 0.0, 0.85, 0.06, g + top + 1.65, g + top + 1.95, iron, M_STONE, iron)  # its wings
	for sd: float in [-1.0, 1.0]:
		_lbox(sd * 0.7, 0.0, 0.18, 0.06, g + top + 1.95, g + top + 2.25, iron, M_STONE, iron)
	_frustum(_circle(_w(0.0, 0.0), 0.16, 6), g + top + 2.0, _circle(_w(0.0, 0.0), 0.22, 6), g + top + 2.3, KP_GOLD, KP_GOLD)
	_collide(_rect(0.0, 0.0, BRAMA_PIER + 0.4, 2.3))


## Pałac Czetwertyńskich-Uruskich (Krakowskie Przedmieście 30, Andrzej Gołoński 1844-47, the
## board's 3), F's photos 8047 and 8049: its street front in warm cream. LoD2 keeps the mass (a
## kept skin); the model adds the front: a rusticated ground floor, the two end risalits a storey
## taller (three bays each, corner pilasters, a deep cornice on rows of consoles), the lower middle
## (seven bays) with its iron balcony over the door and a statue on the cornice, pedimented windows
## on the first floor, plain ones above. In front of it the bollards and chains (`uw_kampus`).
func _build_uruski(_site: Dictionary) -> void:
	kit_front(UW_URU_N, UW_URU_S)
	_g = map.terrain_height((UW_URU_N.x + UW_URU_S.x) * 0.5, (UW_URU_N.y + UW_URU_S.y) * 0.5)
	var g := _g
	_mode = M_STONE
	var wall := UW_CREAM
	var trim := UW_CREAM_LIT
	var glass := PAL_GLASS_DARK
	var mid := [11.3, 33.8]
	var base_top := g + 5.0
	# the middle: wall, rustication, the first-floor band, windows with relief panels under the
	# pedimented ones, cornice, the balcony
	kit_face(0.1)
	kit_wall(mid[0], mid[1], g - 0.4, g + 16.0, wall)
	kit_bands(mid[0], mid[1], g + 0.6, base_top, 0.55, wall)
	kit_ledge(mid[0], mid[1], base_top, 0.35, trim, 0.12)
	kit_face(0.15)  # the ground floor's openings stand clear of the rustication's grooves
	var bays := kit_window_grid(mid[0] + 0.6, mid[1] - 0.6, 7, [g + 1.3], 2.5, Win.SILL, trim, glass, 0.62, [Vector2i(1, 0)])
	kit_door(bays[1], g, 3.4, 0.75, trim, PAL_OAK)
	kit_face(0.1)
	kit_window_grid(mid[0] + 0.6, mid[1] - 0.6, 7, [g + 6.4], 2.6, Win.PEDIMENT, trim, glass, 0.62, [Vector2i(1, 0)])
	kit_window_grid(mid[0] + 0.6, mid[1] - 0.6, 7, [g + 11.3], 2.1, Win.SILL_HEAD, trim, glass, 0.58)
	kit_window(bays[1], g + 6.4, 2.9, Win.PEDIMENT, trim, glass, 0.62)  # the balcony door
	kit_balcony(bays[1], g + 6.2, 1.6, Balcony.IRON, PAL_IRON, trim, 1.1)
	for k in bays.size():
		if k != 1:
			_kbox(bays[k] - 0.55, bays[k] + 0.55, 0.1, 0.16, g + 5.55, g + 6.05, trim)  # the panel under the sill
	kit_ledge(mid[0], mid[1], g + 10.6, 0.2, trim)
	kit_cornice(mid[0], mid[1], g + 16.0, trim, 0.55, 0.9)
	_uw_uruski_group((bays[1] + bays[2]) * 0.5, g + 16.55, trim.darkened(0.08))
	# the risalits: a storey taller, four fluted giant pilasters, the frieze of paired consoles
	# under the deep cornice (photos 8047, 8049)
	for r: Array in [[0.0, 11.3], [33.8, 45.0]]:
		_uw_uruski_risalit(r[0], r[1], 0.7, g, base_top, wall, trim, glass)
	# the south risalit's side over the gate (8049): the same three bays, then plain wall back to
	# where LoD2's mass steps in
	var side := kit_front(UW_URU_S, Vector2(-456.1, -655.9))
	kit_face(0.1)  # clear of LoD2's wall on the outline
	kit_wall(-0.7, side, g - 0.4, g + 20.6, wall)
	kit_bands(-0.7, side, g + 0.6, base_top, 0.55, wall)
	kit_ledge(-0.7, side, base_top, 0.35, trim, 0.12)
	kit_cornice(11.3, side, g + 20.6, trim, 0.6, 1.0)
	_uw_uruski_risalit(-0.7, 11.3, 0.1, g, base_top, wall, trim, glass)
	kit_front(UW_URU_N, UW_URU_S)
	_collide(_lrect(Rect2(0.0, -1.0, 45.0, 2.0)))


## One face of Uruski's risalit from u0 to u1 standing at v: rusticated ground floor, three bays
## between four fluted giant pilasters with leafy capitals, pedimented first-floor windows over
## relief panels, the frieze of paired consoles and the deep cornice at g + 20.6.
func _uw_uruski_risalit(u0: float, u1: float, v: float, g: float, base_top: float, wall: Color, trim: Color, glass: Color) -> void:
	kit_face(v)
	kit_wall(u0, u1, g - 0.4, g + 20.6, wall)
	kit_bands(u0, u1, g + 0.6, base_top, 0.55, wall)
	kit_ledge(u0, u1, base_top, 0.35, trim, 0.12)
	var step := (u1 - u0 - 1.0) / 3.0
	var flute := trim.darkened(0.12)
	for i in 4:  # the giant pilasters, fluted, from the first floor to the frieze
		var pu := u0 + 0.5 + i * step
		kit_pilaster(pu, base_top + 0.35, g + 18.7, trim, 0.8, 0.16)
		for f: float in [-0.2, 0.0, 0.2]:
			_kbox(pu + f - 0.04, pu + f + 0.04, v + 0.15, v + 0.17, base_top + 0.9, g + 18.0, flute)
		_kbox(pu - 0.5, pu + 0.5, v - 0.02, v + 0.3, g + 18.0, g + 18.7, trim.lightened(0.04))  # the capital's leaves
	var centres: Array[float] = []
	for i in 3:
		centres.append(u0 + 0.5 + (i + 0.5) * step)
	kit_face(v + 0.05)
	for c: float in centres:
		kit_window(c, g + 1.3, 2.5, Win.SILL, trim, glass, 0.62)
		kit_window(c, g + 6.4, 2.6, Win.PEDIMENT, trim, glass, 0.62)
		kit_window(c, g + 11.0, 2.4, Win.SILL_HEAD, trim, glass, 0.6)
		kit_window(c, g + 15.4, 2.0, Win.SILL_HEAD, trim, glass, 0.6)
		_kbox(c - 0.55, c + 0.55, v + 0.05, v + 0.11, g + 5.55, g + 6.05, trim)  # the panel under the sill
	kit_face(v)
	kit_ledge(u0, u1, g + 10.4, 0.2, trim)
	kit_ledge(u0, u1, g + 18.7, 0.25, trim, 0.2)  # the frieze's foot
	var n := int((u1 - u0) / 0.7)
	for k in n:  # the paired consoles of the frieze
		var cu := u0 + 0.35 + k * (u1 - u0 - 0.7) / maxf(n - 1, 1)
		_kbox(cu - 0.1, cu + 0.1, v, v + 0.7, g + 19.0, g + 20.05, trim)
	kit_cornice(u0, u1, g + 20.6, trim, 0.6, 1.3)


## The sculpture group on Uruski's middle (8047, 8049): a high pedestal with scrolls at its
## sides, a rearing horse and two figures, about 4.5 m over the cornice.
func _uw_uruski_group(u: float, y: float, col: Color) -> void:
	var lit := col.lightened(0.06)
	_lbox(u, 0.5, 1.3, 0.8, y, y + 1.4, lit, M_STONE, lit)  # the pedestal
	for s: float in [-1.0, 1.0]:
		_lbox(u + s * 1.55, 0.5, 0.3, 0.5, y, y + 0.9, lit, M_STONE, lit)  # its scrolls
	var top := y + 1.4
	_lbox(u + 0.1, 0.5, 0.95, 0.32, top + 0.9, top + 1.7, col, M_STONE, col)  # the horse's body
	for s: float in [-1.0, 1.0]:
		_lbox(u + s * 0.7, 0.5, 0.12, 0.12, top, top + 0.95, col, M_STONE, col)  # its legs
	_lbox(u + 1.0, 0.5, 0.2, 0.18, top + 1.5, top + 2.6, col, M_STONE, col)  # its raised neck and head
	_kp_figure(u - 0.3, 0.5, top + 1.5, 1.8, col)  # the rider
	_kp_figure(u - 1.0, 0.75, top, 2.5, col)  # the figure holding it


## The Old Library (Stara Biblioteka, Antoni Adamski and Stefan Szyller 1891-94, the board's 17),
## F's photos 8050, 8056, 8070, 8071: its front closes the avenue from the gate. LoD2 keeps the
## mass (a kept skin, the roof in green copper); the model adds the front: a rusticated ground
## floor with the door and two statues in round-headed niches, four Corinthian half-columns over
## the first and mezzanine floors on the middle and pilasters on the ends, tall round-headed
## windows over little balustrades, the mezzanine's paired windows, the entablature, balustrades
## on the ends, and on the middle the attic with the clock (a real one: the hands show Warsaw's
## time) and the sculpture group of three. On the flanks, giant pilasters with busts between the
## windows (8070), along the 24 m nearest the front.
func _build_stara_buw(_site: Dictionary) -> void:
	kit_front(UW_LIB_N, UW_LIB_S)
	_g = map.terrain_height((UW_LIB_N.x + UW_LIB_S.x) * 0.5, (UW_LIB_N.y + UW_LIB_S.y) * 0.5)
	var g := _g
	_mode = M_STONE
	var wall := UW_LIB
	var trim := UW_LIB_TRIM
	var glass := PAL_GLASS_DARK
	var top := g + 15.4  # the entablature's foot
	for part: Array in [[0.0, 6.1, 0.12], [19.4, 25.5, 0.12], [6.1, 19.4, 3.02]]:
		var u0: float = part[0]
		var u1: float = part[1]
		var f: float = part[2]
		var middle := f > 1.0
		kit_face(f)
		kit_wall(u0, u1, g - 0.4, top + 1.3, wall)
		kit_bands(u0, u1, g + 0.5, g + 4.6, 0.5, wall)
		kit_ledge(u0, u1, g + 4.6, 0.3, trim, 0.14)
		kit_ledge(u0, u1, g + 12.2, 0.18, trim)
		kit_ledge(u0, u1, top, 1.3, trim, 0.1)  # the entablature
		kit_cornice(u0, u1, top + 1.3, trim, 0.4, 0.8)
		if middle:
			# ground floor: a niche, the door, a niche; above, three arched windows between four half-columns
			kit_face(f + 0.05)
			for k in 3:
				var cu := u0 + 2.2 + k * 4.45
				if k == 1:
					kit_door(cu, g, 4.0, 1.05, trim, PAL_DARK_DOOR, true)
				else:
					_kp_arch_open(cu, f + 0.07, g + 0.6, g + 3.0, 0.85, wall.darkened(0.2))
					_lbox(cu, f + 0.25, 0.45, 0.3, g + 0.0, g + 0.9, trim, M_STONE, trim)
					_kp_figure(cu, f + 0.25, g + 0.9, 2.5, trim.darkened(0.05))
			kit_face(f)
			for k in 4:
				kit_column(u0 + 0.75 + k * (u1 - u0 - 1.5) / 3.0, f + 0.5, g + 5.0, top, trim, 0.48, Order.CORINTHIAN)
			for k in 3:
				var wu := u0 + 0.75 + (k + 0.5) * (u1 - u0 - 1.5) / 3.0
				kit_window(wu, g + 6.4, 3.4, Win.ARCHED, trim, glass, 0.85)
				_kp_balustrade(wu - 1.2, f + 0.25, wu + 1.2, f + 0.25, g + 5.0, 0.9, trim, 0.6)
				for s: float in [-0.45, 0.45]:
					kit_window(wu + s, g + 12.7, 1.25, Win.PLAIN, trim, glass, 0.32)
			# the attic, the clock and the group
			kit_face(f - 0.3)
			kit_wall(u0 + 0.3, u1 - 0.3, top + 1.7, top + 4.4, wall)
			kit_ledge(u0 + 0.3, u1 - 0.3, top + 4.4, 0.3, trim, 0.12)
			_dial(_w((u0 + u1) * 0.5, f - 0.25), top + 3.0, _b, 0.9)
			var gu := (u0 + u1) * 0.5
			_lbox(gu, f - 1.2, 2.6, 0.9, top + 4.7, top + 5.2, trim, M_STONE, trim)
			_kp_figure(gu, f - 1.2, top + 5.2, 3.0, trim.darkened(0.08))
			for s: float in [-1.0, 1.0]:
				_kp_figure(gu + s * 1.6, f - 1.2, top + 5.2, 2.0, trim.darkened(0.08))
				_lbox(gu + s * 1.0, f - 1.2, 0.5, 0.12, top + 7.3, top + 7.5, trim.darkened(0.08), M_STONE, trim)  # the arms raised
		else:
			kit_pilaster(u0 + 0.5, g + 5.0, top, trim, 0.8, 0.2)
			kit_pilaster(u1 - 0.5, g + 5.0, top, trim, 0.8, 0.2)
			var cu := (u0 + u1) * 0.5
			kit_face(f + 0.05)
			kit_window(cu, g + 1.2, 2.4, Win.SILL, trim, glass, 0.75)
			kit_face(f)
			kit_window(cu, g + 6.4, 3.4, Win.ARCHED, trim, glass, 0.8)
			_kp_balustrade(cu - 1.2, f + 0.25, cu + 1.2, f + 0.25, g + 5.0, 0.9, trim, 0.6)
			for s: float in [-0.45, 0.45]:
				kit_window(cu + s, g + 12.7, 1.25, Win.PLAIN, trim, glass, 0.32)
			kit_attic(u0, u1, top + 1.7, trim, 1.1, Attic.BALUSTRADE)
	# the flanks: giant pilasters with busts between the tall windows (photo 8070)
	for side: Array in [[UW_LIB_N, Vector2(-318.7, -721.8)], [UW_LIB_S, Vector2(-306.4, -698.5)]]:
		var a0: Vector2 = side[0]
		var a1: Vector2 = side[1]
		var length := kit_front(a1, a0) if side[0] == UW_LIB_N else kit_front(a0, a1)
		kit_face(0.1)
		var n := int(length / 4.6)
		for k in n + 1:
			var pu := 0.6 + k * (length - 1.2) / maxf(n, 1)
			kit_pilaster(pu, g + 4.6, top + 1.3, trim, 0.8, 0.22)
		for k in n:
			var wu := 0.6 + (k + 0.5) * (length - 1.2) / maxf(n, 1)
			kit_window(wu, g + 1.2, 2.4, Win.SILL, trim, glass, 0.7)
			kit_window(wu, g + 6.0, 4.0, Win.ARCHED, trim, glass, 0.8)
			var bc := _w(wu, _face + 0.3)
			_lbox(wu, _face + 0.2, 0.32, 0.22, g + 11.0, g + 11.35, trim, M_STONE, trim)  # the bust's console
			_prism(_circle(bc, 0.26, 6), g + 11.35, g + 11.8, trim.darkened(0.06), trim.darkened(0.06), M_STONE, M_STONE)
			_prism(_circle(bc, 0.17, 6), g + 11.8, g + 12.25, trim.darkened(0.06), trim.darkened(0.06), M_STONE, M_STONE)
		kit_ledge(0.0, length, g + 4.6, 0.3, trim, 0.14)
		kit_ledge(0.0, length, top, 1.3, trim, 0.1)
		kit_cornice(0.0, length, top + 1.3, trim, 0.4, 0.8)
	kit_front(UW_LIB_N, UW_LIB_S)
	_collide(_lrect(Rect2(6.1, 0.0, 13.3, 3.1)))


## Pałac Kazimierzowski's garden front (east, over the escarpment), F's photos 8065-8068: the
## middle risalit in the palace's yellow with white trim: tall French windows on the ground floor,
## an iron balcony across the first floor's three round-headed windows, the second floor's square
## ones, the cornice and the curved gable with its sculpture on top, the dormers' red roof beside
## it (LoD2's). In the garden before it the old howitzer on its plinth (8065).
func _build_kazimierzowski_garden() -> void:
	kit_front(UW_KAZ_S, UW_KAZ_N)
	_g = map.terrain_height((UW_KAZ_S.x + UW_KAZ_N.x) * 0.5, (UW_KAZ_S.y + UW_KAZ_N.y) * 0.5)
	var g := _g
	_mode = M_STONE
	var wall := UW_YELLOW
	var trim := KAZIM_WHITE
	var glass := PAL_GLASS_DARK
	var w := UW_KAZ_S.distance_to(UW_KAZ_N)
	kit_face(0.12)
	kit_wall(0.0, w, g - 0.4, g + 13.2, wall)
	kit_pilaster(0.4, g + 0.4, g + 12.6, trim, 0.7, 0.14)
	kit_pilaster(w - 0.4, g + 0.4, g + 12.6, trim, 0.7, 0.14)
	var bays := kit_window_grid(1.4, w - 1.4, 3, [g + 0.35], 3.3, Win.FRAMED, trim, glass, 0.85)
	kit_window_grid(1.4, w - 1.4, 3, [g + 5.3], 2.9, Win.ARCHED, trim, glass, 0.8)
	kit_window_grid(1.4, w - 1.4, 3, [g + 9.6], 1.6, Win.SILL, trim, glass, 0.7)
	kit_ledge(0.0, w, g + 4.6, 0.25, trim)
	kit_balcony((bays[0] + bays[2]) * 0.5, g + 4.85, (bays[2] - bays[0]) * 0.5 + 1.3, Balcony.IRON, PAL_IRON, trim, 1.2)
	kit_ledge(0.0, w, g + 8.9, 0.18, trim)
	kit_cornice(0.0, w, g + 13.2, trim, 0.45, 0.8)
	# the curved gable: a segment of a circle over the risalit, a relief, the sculpture on top
	var seg := 8
	var ring := PackedVector2Array()
	var ys: Array[float] = []
	for k in seg + 1:
		var t := float(k) / seg
		ring.append(Vector2(lerpf(0.6, w - 0.6, t), 0.0))
		ys.append(g + 13.65 + 3.0 * sin(PI * t))
	var n3 := Vector3(_b.x, 0.0, _b.y)
	var mid := _w(w * 0.5, 0.12)
	for k in seg:
		var p0 := _w(ring[k].x, 0.12)
		var p1 := _w(ring[k + 1].x, 0.12)
		# a fan from the base's middle (a quad to the base line has no height at the ends)
		_tri(Vector3(mid.x, g + 13.65, mid.y), Vector3(p0.x, ys[k], p0.y), Vector3(p1.x, ys[k + 1], p1.y), n3, wall,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		var q0 := _w(ring[k].x, 0.3)
		var q1 := _w(ring[k + 1].x, 0.3)
		var e0 := _w(ring[k].x, -1.5)
		var e1 := _w(ring[k + 1].x, -1.5)
		# the moulding along the curve, and its top back to the roof
		_quad(Vector3(q0.x, ys[k], q0.y), Vector3(q1.x, ys[k + 1], q1.y), Vector3(q1.x, ys[k + 1] + 0.3, q1.y),
				Vector3(q0.x, ys[k] + 0.3, q0.y), n3, trim)
		_quad(Vector3(q0.x, ys[k] + 0.3, q0.y), Vector3(q1.x, ys[k + 1] + 0.3, q1.y), Vector3(e1.x, ys[k + 1] + 0.3, e1.y),
				Vector3(e0.x, ys[k] + 0.3, e0.y), Vector3.UP, KAZIM_ROOF)
	var rc := _w(w * 0.5, 0.18)
	_disc(Vector3(rc.x, g + 15.0, rc.y), n3, 1.1, 8, trim)
	_lbox(w * 0.5, -0.4, 0.9, 0.6, g + 16.95, g + 17.4, trim, M_STONE, trim)
	_kp_figure(w * 0.5, -0.4, g + 17.4, 1.8, trim.darkened(0.08))
	_kp_figure(w * 0.5 + 0.7, -0.4, g + 17.4, 1.3, trim.darkened(0.08))
	# the howitzer in the garden, wheels and barrel in army green, on a low stone plinth
	var hu := 2.0
	var hv := 9.0
	var olive := Color("#4d5638")
	var hg: float = map.terrain_height(_w(hu, hv).x, _w(hu, hv).y)
	_lbox(hu, hv, 1.8, 1.3, hg - 0.3, hg + 0.25, PAL_GREY_STONE, M_STONE, PAL_GREY_STONE)
	for s: float in [-1.0, 1.0]:
		var wc := _w(hu + s * 0.85, hv)
		_disc(Vector3(wc.x, hg + 0.85, wc.y), Vector3(_a.x, 0.0, _a.y) * s, 0.62, 8, olive.darkened(0.2))
	_lbox(hu, hv + 0.3, 0.6, 0.35, hg + 0.6, hg + 1.15, olive, M_STONE, olive)  # the shield
	var b0 := _w(hu, hv - 0.2)
	var b1 := _w(hu, hv - 2.4)
	var bd := (b1 - b0).normalized()
	var side := Vector2(-bd.y, bd.x) * 0.12
	_prism(PackedVector2Array([b0 - side, b1 - side, b1 + side, b0 + side]), hg + 0.95, hg + 1.25, olive, olive.lightened(0.1), M_STONE, M_STONE)
	_prism(PackedVector2Array([_w(hu - 0.1, hv + 0.4), _w(hu - 0.1, hv + 2.2), _w(hu + 0.1, hv + 2.2), _w(hu + 0.1, hv + 0.4)]),
			hg + 0.15, hg + 0.45, olive.darkened(0.1), olive, M_STONE, M_STONE)  # the trail


# --- UW teaching buildings, Oboźna and the north campus lane -------------------------------

const NEOFILOLOGII_WALL := Color("#dad4c5")
const NEOFILOLOGII_TILE := Color("#ba694e")
const NEOFILOLOGII_ACCENT := Color("#8d8272")
const NEOFILOLOGII_FRAME := Color("#f7f7ef")
const NEOFILOLOGII_GLASS := Color("#73848a")
const NEOFILOLOGII_DORMER := Color("#747b6d")
const CIUW_WALL := Color("#e2dac9")
const CIUW_BASE := Color("#a28a6d")
const CIUW_TILE := Color("#b86a50")
const CIUW_FRAME := Color("#fffff6")
const CIUW_GLASS := Color("#697c86")


func _find_uw_teaching_buildings() -> void:
	var neofilologii := _landmark("Wydział Neofilologii")
	if neofilologii.size() >= 3:
		_add_site("neofilologii", [neofilologii])
	var ciuw := _landmark("Dawne Centrum Informatyczne UW")
	if ciuw.size() >= 3:
		_add_site("centrum_informatyczne_uw", [ciuw])


## Dom Kupców has a continuous ridge and two changes of depth in its Oboźna wall.
func _build_neofilologii(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-327.9, -564.9), Vector2(-271.5, -591.9))
	var walls := _lpoly([[0.0, 0.0], [62.5, 0.0], [62.5, 10.2], [46.7, 10.2],
			[46.7, 12.5], [17.9, 12.35], [17.9, 11.8], [0.0, 11.8]])
	var eaves := _inset_ring(walls, -0.22)
	var ridge := _lpoly([[5.9, 5.64], [57.2, 5.64], [57.2, 5.94], [44.4, 5.94],
			[44.2, 6.08], [20.9, 6.08], [20.75, 5.94], [5.9, 5.94]])
	var eave_y := _g + 11.8
	var ridge_y := _g + 17.9
	_prism(walls, _g - 1.0, eave_y, NEOFILOLOGII_WALL, Color.TRANSPARENT)
	_slope(walls, eaves, eave_y, ridge, ridge_y, NEOFILOLOGII_TILE)
	_cap(ridge, ridge_y, NEOFILOLOGII_TILE)
	_collide(walls)
	_neofilologii_attic(walls, eave_y, ridge_y)
	_neofilologii_fronts(walls)


func _neofilologii_attic(walls: PackedVector2Array, eave: float, ridge: float) -> void:
	kit_night("public_dark", 17.9)
	var groups := [Vector4(2.2, 17.1, 11.8, 5), Vector4(18.9, 45.9, 12.42, 7),
		Vector4(47.6, 61.2, 10.2, 4)]
	for group: Vector4 in groups:
		var front := group.z - 1.53
		for u: float in _spread(group.x, group.y, int(group.w)):
			_lbox(u, front, 0.62, 0.62, eave + 0.72, eave + 2.92, NEOFILOLOGII_DORMER)
			_hip(u, front, 0.68, 0.68, eave + 2.92, 0.29, NEOFILOLOGII_DORMER)
			kit_face(front + 0.62)
			kit_casement(u, eave + 1.93, 0.86, 0.38, NEOFILOLOGII_FRAME,
					NEOFILOLOGII_GLASS, Bars.MULLION, false)
			_lbox(u, 1.63, 0.61, 0.64, eave + 0.82, eave + 3.03, NEOFILOLOGII_DORMER)
			_hip(u, 1.63, 0.66, 0.69, eave + 3.03, 0.28, NEOFILOLOGII_DORMER)
	for u: float in [11.0, 23.2, 39.7, 54.0]:
		kit_chimney(u, 5.94, ridge - 0.63, 1.32, NEOFILOLOGII_WALL, 0.82)
	kit_front(walls[1], walls[0])
	kit_night("public_dark", 17.9)
	kit_face(-0.99)
	for group: Vector4 in groups:
		for u: float in _spread(group.x, group.y, int(group.w)):
			kit_panes([62.5 - u], [eave + 2.01], 0.77, 0.83, NEOFILOLOGII_GLASS)


func _neofilologii_fronts(walls: PackedVector2Array) -> void:
	kit_front(walls[1], walls[0])
	kit_night("public_dark", 11.8)
	var rear := _spread(1.0, 61.5, 18)
	kit_panes(rear, [_g + 5.49, _g + 8.82], 1.22, 1.38, NEOFILOLOGII_GLASS)
	for i in rear.size():
		kit_panes([rear[i]], [_g + 3.08], 1.22, 1.38, NEOFILOLOGII_GLASS, 0.05, i in [3, 11, 16])
	for edge: int in [1, 7]:
		var a := walls[edge]
		var b := walls[(edge + 1) % walls.size()]
		var width := kit_front_out(a, b, _out(walls, a, b))
		kit_night("public_dark", 11.8)
		var ends := kit_rhythm(0.4, width - 0.4, [-1, 1, 1, -1.25])
		kit_casements(ends, [_g + 3.18, _g + 6.0, _g + 9.06], 1.47, 0.55,
				NEOFILOLOGII_FRAME, NEOFILOLOGII_GLASS, Bars.TEE)
	var rhythms := [[1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1]]
	for run in 3:
		var edge: int = [6, 4, 2][run]
		var a := walls[edge]
		var b := walls[edge + 1]
		var width := kit_front_out(a, b, _out(walls, a, b))
		kit_night("public_dark", 11.8)
		var cols := kit_rhythm(0.48, width - 0.48, rhythms[run])
		for bay in cols.size():
			var u := cols[bay]
			kit_tenement_window(u, _g + 5.50, 2.12, 0.66, NEOFILOLOGII_FRAME,
					NEOFILOLOGII_ACCENT.lightened(0.28), Head.LINTEL, NEOFILOLOGII_GLASS, Bars.TEE)
			kit_casement(u, _g + 9.10, 1.35, 0.55, NEOFILOLOGII_FRAME, NEOFILOLOGII_GLASS, Bars.MULLION)
			if run == 1 and bay == 2:
				kit_gateway(u, _g + 1.50, 3.10, 0.96, NEOFILOLOGII_ACCENT, false)
				kit_balcony_run(u - 1.34, u + 1.34, _g + 5.25, Rail.SCREEN,
						Color("#4f4b45"), NEOFILOLOGII_ACCENT, 0.78)
			else:
				var datum := _g
				# Only a few ground rooms in the twilight reference are occupied.
				# Rate the other sashes as upper panes under public_dark, at the same sill.
				if bay != [3, 5, 1][run]:
					_g -= 2.0
				kit_casement(u, datum + 3.15, 1.44, 0.57, NEOFILOLOGII_FRAME, NEOFILOLOGII_GLASS, Bars.TEE)
				_g = datum
		for y: float in [_g + 2.77, _g + 5.00, _g + 8.63]:
			kit_ledge(0.08, width - 0.08, y, 0.16, NEOFILOLOGII_ACCENT.lightened(0.24))
		for y: float in [_g + 3.06, _g + 4.84]:
			if run == 1:
				kit_shade(0.08, cols[2] - 1.32, y, 0.07, NEOFILOLOGII_WALL)
				kit_shade(cols[2] + 1.32, width - 0.08, y, 0.07, NEOFILOLOGII_WALL)
			else:
				kit_shade(0.08, width - 0.08, y, 0.07, NEOFILOLOGII_WALL)
		kit_shade(0.08, width - 0.08, _g + 11.71, 0.28, NEOFILOLOGII_WALL)


## Gmach Pokuratorski: a long hip, a raised stone base and a projecting centre on the lane.
func _build_centrum_informatyczne_uw(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-309.0, -809.7), Vector2(-291.9, -772.0))
	var walls := _lpoly([[0.0, 0.0], [14.8, 0.0], [14.8, 1.32], [26.6, 1.32],
			[26.6, 0.0], [41.45, 0.0], [41.45, -17.2], [0.0, -17.2]])
	var eave := _g + 13.8
	var ridge := _g + 19.8
	for edge in walls.size():
		var a := walls[edge]
		var b := walls[(edge + 1) % walls.size()]
		var normal := _out(walls, a, b)
		if edge == 2:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, _g + 4.55, normal, CIUW_BASE)
		_wall(a, b, _g + 4.55, eave, normal, CIUW_WALL)
		_flood = false
	_hip(20.725, -8.6, 21.0, 8.85, eave, ridge - eave, CIUW_TILE)
	for chimney: Vector3 in [Vector3(8.9, -8.3, 1.7), Vector3(12.0, -7.5, 1.1),
			Vector3(14.7, -9.6, 0.85), Vector3(28.0, -7.9, 1.15),
			Vector3(31.7, -8.45, 1.55), Vector3(33.0, -9.65, 0.9)]:
		_lbox(chimney.x, chimney.y, 0.48, 0.38, ridge - 1.6, ridge + chimney.z,
				CIUW_WALL, M_STONE, CIUW_WALL.darkened(0.32))
	_collide(walls)
	_pokuratorski_roof_glass(eave)
	var centre := _w(20.7, 0.0)
	kit_front(centre, centre + _b)
	_gable(1.46, -3.8, 0.0, 6.0, eave, 2.45, CIUW_WALL, CIUW_TILE, false)
	_pokuratorski_fronts(walls, eave)


func _pokuratorski_fronts(walls: PackedVector2Array, eave: float) -> void:
	for edge: int in [0, 2, 4, 5, 6, 7]:
		var a := walls[edge]
		var b := walls[(edge + 1) % walls.size()]
		var width := kit_front_out(a, b, _out(walls, a, b))
		kit_night("public_dark", 13.8)
		if edge == 6:
			kit_panes(_spread(0.7, width - 0.7, 13), [_g + 1.5, _g + 5.3, _g + 9.35],
					1.31, 2.0, CIUW_GLASS, 0.05, false)
			continue
		if edge == 2:
			var cols := kit_rhythm(0.45, width - 0.45, [1, 1.15, 1])
			for i in cols.size():
				kit_gateway(cols[i], _g + 0.40, 2.43 if i == 1 else 1.95,
						0.92 if i == 1 else 0.74, CIUW_BASE, true)
				for y: float in [_g + 5.26, _g + 9.32]:
					kit_tenement_window(cols[i], y, 2.4, 0.69, CIUW_FRAME,
							CIUW_BASE.lightened(0.32), Head.LINTEL, CIUW_GLASS, Bars.TEE)
			var datum := _g
			_g = datum + 0.40
			kit_lobby(cols[1] - 0.79, cols[1] + 0.79, 2.43, Color("#9e866e"))
			_g = datum
			kit_flood(FLOOD_CREAM)
			kit_lesenes(0.12, width - 0.12, _g + 4.72, eave - 0.58, 4, CIUW_FRAME, 0.61)
			kit_ledge(0.04, width - 0.04, _g + 4.43, 0.24, CIUW_WALL, 0.25)
			kit_ledge(0.04, width - 0.04, eave - 0.56, 0.31, CIUW_WALL, 0.25)
			_flood = false
			continue
		var rhythm := [1, 1, 1, 1, 1] if edge in [0, 4] else [-0.46, 1, 1, 1, 1, -0.46]
		var cols := kit_rhythm(0.52, width - 0.52, rhythm)
		var datum := _g
		# The porter has the lit opening. Keep basement storage glazing off its schedule.
		_g -= 3.1
		kit_casements(cols, [datum + 1.53], 1.77, 0.66, CIUW_FRAME, CIUW_GLASS, Bars.MULLION)
		_g = datum
		kit_casements(cols, [_g + 5.28, _g + 9.35], 2.39, 0.67, CIUW_FRAME, CIUW_GLASS, Bars.TEE)
		kit_ledge(0.06, width - 0.06, _g + 4.43, 0.22, CIUW_BASE.lightened(0.29), 0.13)
		kit_shade(0.06, width - 0.06, eave - 0.24, 0.28, CIUW_WALL)


## Roof lights sit flush with the long planes of the signed hip.
func _pokuratorski_roof_glass(eave: float) -> void:
	# The hip ends at a 0.30 m wide ridge, so the slope travels 8.70 m.
	const SLOPE := 6.0 / 8.7
	var groups := [Vector3(6.10, -1.92, 2), Vector3(9.3, -1.92, 3), Vector3(12.6, -1.92, 2),
		Vector3(28.5, -1.92, 2), Vector3(32.0, -1.92, 3), Vector3(35.3, -1.92, 2),
		Vector3(18.0, -5.05, 2), Vector3(23.3, -5.05, 2), Vector3(26.8, -13.2, 4)]
	for group: Vector3 in groups:
		var rear := group.y < -8.6
		var normal := (Vector3.UP + Vector3(_b.x, 0, _b.y) * (-SLOPE if rear else SLOPE)).normalized()
		for pane in int(group.z):
			var u := group.x + (float(pane) - (group.z - 1.0) * 0.5) * 0.65
			var corners := PackedVector3Array()
			for offset: Vector2 in [Vector2(-0.29, -0.61), Vector2(0.29, -0.61),
					Vector2(0.29, 0.61), Vector2(-0.29, 0.61)]:
				var v := group.y + offset.y
				var at := _w(u + offset.x, v)
				var inset := v + 17.45 if rear else 0.25 - v
				corners.append(Vector3(at.x, eave + 0.055 + inset * SLOPE, at.y))
			_quad(corners[0], corners[1], corners[2], corners[3], normal, Color("#53616b"))


# --- Auditorium Maximum (docs/landmarks/specs/auditorium_maximum.md) ------------------------------

const AUDIMAX_FRONT_WEST := Vector2(-376.4, -755.1)
const AUDIMAX_FRONT_EAST := Vector2(-314.4, -783.2)
const AUDIMAX_PLAN := [
	[0.0, 0.0], [5.8, 0.0], [5.8, -1.1], [62.3, -1.1], [62.3, 0.0], [68.0, 0.0],
	[68.0, -34.4], [53.5, -34.4], [53.5, -37.2], [47.7, -37.2], [47.7, -36.0],
	[20.3, -36.0], [20.3, -37.2], [14.4, -37.2], [14.4, -34.5], [0.0, -34.5],
]
const AUDIMAX_WALL := Color("#f0f0eb")
const AUDIMAX_STONE := Color("#f7f6ed")
const AUDIMAX_GRANITE := Color("#b5b1a9")
const AUDIMAX_DECK := Color("#9da0a5")
const AUDIMAX_ZINC := Color("#c6cdd3")
const AUDIMAX_SASH := Color("#fffdf3")
const AUDIMAX_REVEAL := Color("#c6c2b6")
const AUDIMAX_GLASS := Color("#758b91")
const AUDIMAX_TIMBER := Color("#65483a")
const AUDIMAX_FRONT_BAYS := [1, 1, 1, 1, 1, 1, 1, 1]
const AUDIMAX_FLANK_BAYS := [-0.45, 1, 1, 1, 1, 1, 1, 1, 1, -0.53]
const AUDIMAX_EAVE := 10.4


## Keep the LoD2 height breaks within the named OSM outline's own axis.
func _build_auditorium_maximum(site: Dictionary) -> void:
	kit_front(AUDIMAX_FRONT_WEST, AUDIMAX_FRONT_EAST)
	var plan := _lpoly(AUDIMAX_PLAN)
	var ring := kit_ccw(plan)
	var entrance := _w(34.05, 2.8)
	_g = map.terrain_height(entrance.x, entrance.y)
	var foot := minf(_ground_under(site["zone"][0]), _g) - 0.55
	_mode = M_STONE
	_prism(ring, foot, _g + 0.48, AUDIMAX_GRANITE, Color.TRANSPARENT)
	_prism(ring, _g + 0.48, _g + AUDIMAX_EAVE, AUDIMAX_WALL, AUDIMAX_DECK)
	_collide_span(_lrect(Rect2(0.0, -34.4, 68.0, 33.3)), foot, _g + AUDIMAX_EAVE)
	for part: Rect2 in [Rect2(0, -1.1, 5.8, 1.1), Rect2(62.3, -1.1, 5.7, 1.1),
			Rect2(14.4, -36.0, 39.1, 1.6), Rect2(14.4, -37.2, 5.9, 1.2),
			Rect2(47.7, -37.2, 5.8, 1.2)]:
		_collide_span(_lrect(part), foot, _g + AUDIMAX_EAVE)
	kit_cornice_ring(ring, _g + 9.64, AUDIMAX_STONE, 0.38, 0.32)
	kit_ledge_ring(ring, _g + 10.24, 0.19, AUDIMAX_ZINC.darkened(0.24), 0.14)
	_audimax_roof()
	_audimax_portico()
	_audimax_campus_front()
	_audimax_returns(plan)


## Lift the hall hip above the low deck and place the larger plant shown from above.
func _audimax_roof() -> void:
	var hall := _rect(34.0, -18.0, 15.5, 10.5)
	_prism(hall, _g + AUDIMAX_EAVE, _g + 12.78, AUDIMAX_WALL.darkened(0.12), Color.TRANSPARENT)
	kit_ledge_ring(hall, _g + 12.58, 0.21, AUDIMAX_ZINC.lightened(0.12), 0.17)
	_frustum(_ring_out(hall, 0.17), _g + 12.79, _rect(34.0, -18.0, 8.1, 0.12),
			_g + 15.10, AUDIMAX_ZINC, AUDIMAX_ZINC.lightened(0.05))
	var duct := AUDIMAX_ZINC.darkened(0.12)
	for d: float in [15.9, 20.8]:
		_lbox(58.2, -d, 5.45, 0.63, _g + AUDIMAX_EAVE, _g + 11.22, duct, M_STONE, AUDIMAX_ZINC)
		_lbox(63.0, -d - 1.12, 0.65, 0.56, _g + AUDIMAX_EAVE, _g + 11.62, duct, M_STONE, AUDIMAX_ZINC)
	for u: float in [22.8, 30.2, 38.0, 45.2]:
		_lbox(u, -30.1, 2.5, 0.65, _g + AUDIMAX_EAVE, _g + 11.72, duct)
	for d: float in [13.0, 17.7, 22.4, 27.0]:
		_lbox(17.35, -d, 0.84, 0.72, _g + AUDIMAX_EAVE, _g + 11.24, duct)
	for u: float in [17.9, 50.1]:
		_lbox(u, -4.4, 0.13, 2.83, _g + AUDIMAX_EAVE, _g + 10.63, AUDIMAX_ZINC)
	for run: Vector3 in [Vector3(7.8, -6.3, 0.47), Vector3(13.4, -4.9, 0.36),
			Vector3(55.4, -6.0, 0.52), Vector3(62.2, -8.4, 0.68), Vector3(58.9, -28.9, 0.33)]:
		_lbox(run.x, run.y, 0.56, 0.43, _g + AUDIMAX_EAVE, _g + AUDIMAX_EAVE + run.z, duct)
	_lbox(39.2, -20.8, 0.73, 0.68, _g + 14.56, _g + 14.99, AUDIMAX_DECK.darkened(0.23))
	var width := kit_front_out(hall[0], hall[1], -_b)
	var clerestory := kit_rhythm(0.0, width, [-0.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.40])
	kit_panes(clerestory, [_g + 11.49], 1.86, 0.58, AUDIMAX_GLASS)
	kit_front(AUDIMAX_FRONT_WEST, AUDIMAX_FRONT_EAST)


## Four free columns and an open porch under the flat attic.
func _audimax_portico() -> void:
	var g := _g
	for step in 4:
		var run := float(3 - step) * 0.34
		_kbox(27.35 - run, 40.75 + run, -1.13, 2.87 + run,
				g - 0.08 + step * 0.18, g + 0.10 + step * 0.18, AUDIMAX_GRANITE)
	var columns := kit_colonnade(28.5, 39.6, 4, 1.62, g + 0.64, g + 8.87, AUDIMAX_STONE, 0.49)
	var out := Vector3(_b.x, 0.0, _b.y)
	for u: float in columns:
		_collide_span(_rect(u, 1.62, 0.55, 0.55), g + 0.64, g + 8.87)
		for offset: float in [-0.42, 0.42]:
			var p := _w(u + offset, 2.33)
			_disc(Vector3(p.x, g + 8.61, p.y), out, 0.17, 8, AUDIMAX_STONE)
	_kbox(27.45, 40.65, -1.18, 2.43, g + 8.87, g + 9.58, AUDIMAX_STONE)
	var soffit := _lrect(Rect2(27.45, -1.11, 13.2, 3.54))
	_quad(Vector3(soffit[0].x, g + 8.87, soffit[0].y),
			Vector3(soffit[1].x, g + 8.87, soffit[1].y),
			Vector3(soffit[2].x, g + 8.87, soffit[2].y),
			Vector3(soffit[3].x, g + 8.87, soffit[3].y), Vector3.DOWN, AUDIMAX_STONE)
	_kbox(27.21, 40.89, -1.4, 2.64, g + 9.58, g + 9.93, AUDIMAX_STONE)
	_lbox(34.05, -0.95, 6.36, 3.31, g + 9.93, g + 10.78, AUDIMAX_WALL, M_STONE, AUDIMAX_DECK)
	var attic := _rect(34.05, -0.95, 6.36, 3.31)
	kit_ledge_ring(attic, g + 10.78, 0.15, AUDIMAX_STONE, 0.11)


## Aligned paired sashes on the campus wings, and timber doors in the deep portico.
func _audimax_campus_front() -> void:
	var g := _g
	kit_face(-1.1)
	kit_flat(5.45)
	for wing: Vector2 in [Vector2(5.8, 27.6), Vector2(40.5, 62.3)]:
		var bays := kit_rhythm(wing.x, wing.y, AUDIMAX_FRONT_BAYS)
		for u in bays:
			kit_tenement_window(u, g + 1.16, 2.67, 0.66, AUDIMAX_SASH, AUDIMAX_REVEAL,
					Head.NONE, AUDIMAX_GLASS, Bars.CROSS)
			kit_tenement_window(u, g + 5.19, 2.35, 0.65, AUDIMAX_SASH, AUDIMAX_REVEAL,
					Head.LINTEL, AUDIMAX_GLASS.lightened(0.08), Bars.CROSS)
			_kquad(u - 0.59, u + 0.66, g + 2.01, g + 2.10, -0.97, AUDIMAX_SASH)
			_kquad(u - 0.58, u + 0.65, g + 5.93, g + 6.02, -0.97, AUDIMAX_SASH)
		var bay_width := (wing.y - wing.x) / float(bays.size())
		kit_lesenes(wing.x + bay_width - 0.16, wing.y - bay_width + 0.16, g + 4.96,
				g + 8.31, bays.size() - 1, AUDIMAX_STONE.darkened(0.11), 0.32)
		kit_ledge(wing.x + 0.13, wing.y - 0.13, g + 4.38, 0.18, AUDIMAX_STONE, 0.15)
		kit_shade(wing.x + 0.14, wing.y - 0.14, g + 4.38, 0.12, AUDIMAX_WALL)
		kit_shade(wing.x + 0.12, wing.y - 0.12, g + 9.23, 0.15, AUDIMAX_WALL)
	for u in kit_rhythm(28.5, 39.6, [1, 1, 1]):
		kit_gateway(u, g + 0.64, 2.98, 0.84, AUDIMAX_STONE, false)
		_kquad(u - 0.73, u + 0.73, g + 0.66, g + 3.57, -1.014, AUDIMAX_TIMBER)
		for dx: float in [-0.34, 0.34]:
			for row in 4:
				var y := g + 1.02 + row * 0.59
				_kquad(u + dx - 0.21, u + dx + 0.21, y, y + 0.38, -0.983,
						AUDIMAX_GLASS.darkened(0.2), M_PAVILION)
		kit_ledge(u - 1.05, u + 1.05, g + 3.96, 0.22, AUDIMAX_STONE, 0.22)
		kit_tenement_window(u, g + 5.39, 2.12, 0.67, AUDIMAX_SASH, AUDIMAX_REVEAL,
				Head.NONE, AUDIMAX_GLASS, Bars.CROSS)
	for u: float in [30.35, 37.75]:
		_kbox(u - 0.10, u + 0.10, -1.13, -0.72, g + 4.79, g + 4.87, AUDIMAX_TIMBER.darkened(0.6))
		_kbox(u - 0.15, u + 0.15, -0.87, -0.61, g + 4.50, g + 4.80, Color("#f0d6ac"), M_LAMP)
		_kbox(u - 0.19, u + 0.19, -0.90, -0.58, g + 4.80, g + 4.95, AUDIMAX_TIMBER.darkened(0.6))
	kit_face(0.0)
	for u: float in [2.92, 65.16]:
		kit_gateway(u, g + 0.16, 2.69, 0.76, AUDIMAX_STONE, false)
		_kquad(u - 0.63, u + 0.63, g + 0.25, g + 2.79, 0.09, AUDIMAX_TIMBER)
		kit_casement(u, g + 5.28, 2.2, 0.61, AUDIMAX_SASH, AUDIMAX_GLASS,
				Bars.CROSS, true, AUDIMAX_REVEAL)


## Keep tall lecture-room windows on the short sides and the lighter treatment on the rear.
func _audimax_returns(plan: PackedVector2Array) -> void:
	var g := _g
	for side: Vector2i in [Vector2i(5, 6), Vector2i(15, 0)]:
		var a := plan[side.x]
		var b := plan[side.y]
		var width := kit_front_out(a, b, _out(plan, a, b))
		var east := side.x == 5
		var start := 12.1 if east else 2.85
		var end := 31.7 if east else 22.45
		var bays := kit_rhythm(start, end, AUDIMAX_FLANK_BAYS)
		kit_flat(4.4)
		kit_casements(bays, [g + 4.66], 3.56, 0.62, AUDIMAX_SASH, AUDIMAX_GLASS,
				Bars.CROSS, true)
		kit_casements(bays, [g + 1.24], 1.64, 0.57, AUDIMAX_SASH, AUDIMAX_GLASS,
				Bars.MULLION, true)
		kit_lesenes(start + 0.12, end - 0.16, g + 0.61, g + 9.02, 9,
				AUDIMAX_STONE.darkened(0.12), 0.38)
		kit_shade(0.16, width - 0.16, g + 9.23, 0.15, AUDIMAX_WALL)
		var blind := Vector2(0.65, 10.98) if east else Vector2(23.54, width - 0.65)
		kit_joints(blind.x, blind.y, g + 0.52, g + 4.1, 3.1, 0.83, AUDIMAX_WALL.lightened(0.35))
		kit_ledge(blind.x, blind.y, g + 4.38, 0.16, AUDIMAX_STONE, 0.11)
	var back := {
		6: [-0.83, 1, 1, 1, 1, -0.55],
		8: [-0.34, 1, 1, -0.34],
		10: [-0.32, 1, 1, 1, 1, 1.12, 1, 1, 1, 1, -0.32],
		12: [-0.34, 1, 1, -0.34],
		14: [-0.55, 1, 1, 1, 1, -0.83],
	}
	for i: int in back:
		var a := plan[i]
		var b := plan[i + 1]
		var width := kit_front_out(a, b, _out(plan, a, b))
		var bays := kit_rhythm(0.0, width, back[i])
		kit_lesenes(0.32, width - 0.32, g + 0.55, g + 9.02, bays.size() + 1,
				AUDIMAX_STONE.darkened(0.1), 0.30)
		if i == 10:
			kit_flat(5.8)
			kit_casements(bays, [g + 1.17, g + 5.21], 2.26, 0.62, AUDIMAX_SASH,
					AUDIMAX_GLASS, Bars.MULLION, false)
		else:
			kit_panes(bays, [g + 1.17, g + 5.21], 1.24, 2.26, AUDIMAX_GLASS, 0.081)
		kit_shade(0.17, width - 0.17, g + 9.23, 0.15, AUDIMAX_WALL)


## The escarpment wall round the campus's Powiśle side (OSM's wall line): red brick, from the
## lower ground on the slope side up to a parapet a metre over the campus, a concrete coping,
## brick piers every ~6 m, graffiti on the slope face (F's 8066: a big magenta-and-black piece, teal
## tags) and the curved iron railing along the palace's terraces (8067, 8068). The footpath
## under it is the map's. OSM's 2 m grey wall is left out (SITE_WALLS: "").
func _build_uw_skarpa(site: Dictionary) -> void:
	var line: PackedVector2Array = site["line"]
	_mode = M_STONE
	var rng := RandomNumberGenerator.new()
	rng.seed = 1816
	var tags: Array[Color] = [Color("#b8337e"), Color("#4fb9b0"), Color("#e8e4dc"), Color("#2b2a2e"), Color("#7cc6d8"),
			Color("#d9b43c"), Color("#8c3fa3")]
	var run := 0.0
	var next_piece := 6.0
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var length := a.distance_to(b)
		if length < 0.2:
			continue
		var d := (b - a) / length
		var nrm := Vector2(-d.y, d.x)
		# the slope's side is the lower one
		var mid := (a + b) * 0.5
		var h_l: float = map.terrain_height(mid.x + nrm.x * 5.0, mid.y + nrm.y * 5.0)
		var h_r: float = map.terrain_height(mid.x - nrm.x * 5.0, mid.y - nrm.y * 5.0)
		var out := nrm if h_l < h_r else -nrm
		var up_side: float = maxf(h_l, h_r)
		var low: float = minf(h_l, h_r)
		var foot := minf(low, up_side - 0.6) - 0.5
		var top := up_side + 1.0
		var back := -out * 0.35
		var front := out * 0.25
		_prism(PackedVector2Array([a + back, b + back, b + front, a + front]), foot, top, UW_BRICK, UW_BRICK_DARK, M_STONE, M_STONE)
		_prism(PackedVector2Array([a + back * 1.25, b + back * 1.25, b + front * 1.35, a + front * 1.35]), top, top + 0.14,
				UW_CAP, UW_CAP.lightened(0.05), M_STONE, M_STONE)
		# a darker brick course every 1.5 m down the slope face
		var y := top - 1.0
		while y > foot + 0.6 and top - foot > 1.6:
			_wall(a + front * 1.08, b + front * 1.08, y, y + 0.08, out, UW_BRICK_DARK)
			y -= 1.5
		# piers
		var k0 := ceili((run) / 6.0)
		var k1 := floori((run + length) / 6.0)
		for k in range(k0, k1 + 1):
			var t := (k * 6.0 - run) / length
			var p := a.lerp(b, clampf(t, 0.0, 1.0))
			_prism(PackedVector2Array([p - d * 0.3 + back * 1.1, p + d * 0.3 + back * 1.1, p + d * 0.3 + front * 1.6,
					p - d * 0.3 + front * 1.6]), foot, top + 0.25, UW_BRICK_DARK, UW_CAP, M_STONE, M_STONE)
		# graffiti on the slope face where the wall stands tall enough
		while next_piece < run + length:
			var t := (next_piece - run) / length
			var face_h := top - foot
			if face_h > 1.8:
				var c := a.lerp(b, t) + out * 0.3
				var w := rng.randf_range(1.2, 3.2)
				var y0 := foot + 0.7 + rng.randf_range(0.0, 0.4)
				var y1 := minf(y0 + rng.randf_range(0.9, 1.9), top - 0.3)
				var col := tags[rng.randi() % tags.size()]
				var col2 := tags[rng.randi() % tags.size()]
				_wall(c - d * w * 0.5, c + d * w * 0.5, y0, y1, out, col)
				_wall(c - d * w * 0.3 + out * 0.02, c + d * w * 0.35 + out * 0.02, y0 + (y1 - y0) * 0.3, y1 - (y1 - y0) * 0.15,
						out, col2)
				_wall(c - d * w * 0.45 + out * 0.03, c + d * w * 0.2 + out * 0.03, y0 + (y1 - y0) * 0.55, y0 + (y1 - y0) * 0.65,
						out, Color("#2b2a2e"))
			next_piece += rng.randf_range(5.0, 14.0)
		# the iron railing on the palace's stretch (the first 17 points, round the terraces)
		if i < 17:
			var r0 := a + back * 0.6
			var r1 := b + back * 0.6
			_prism(PackedVector2Array([r0 - out * 0.03, r1 - out * 0.03, r1 + out * 0.03, r0 + out * 0.03]), top + 0.98, top + 1.04,
					PAL_IRON, PAL_IRON, M_STONE, M_STONE)
			_prism(PackedVector2Array([r0 - out * 0.03, r1 - out * 0.03, r1 + out * 0.03, r0 + out * 0.03]), top + 0.2, top + 0.24,
					PAL_IRON, PAL_IRON, M_STONE, M_STONE)
			var bars := maxi(int(length / 0.45), 1)
			for k in bars:
				var p := r0.lerp(r1, (k + 0.5) / bars)
				var bar := PackedVector2Array([p - d * 0.02 - out * 0.02, p + d * 0.02 - out * 0.02, p + d * 0.02 + out * 0.02,
						p - d * 0.02 + out * 0.02])
				_prism(bar, top + 0.14, top + 1.0, PAL_IRON, PAL_IRON, M_STONE, M_STONE)
		run += length


## The guards' kiosk (Straż Uniwersytecka; OSM's green kiosk "Ruch"), F's photos 8063 and 8074:
## a low pavilion in dark green panelling on a plinth, wide windows with pale blinds between green
## pilasters, a glazed door with a ramp and rail, a deep cornice, a red sheet-tile hipped roof with
## green vent boxes along its ridge, the guards' name board over the door.
func _build_uw_straz(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	_prism(ring, g - 0.4, g + 0.45, UW_KIOSK_DARK, none, M_STONE)
	_prism(ring, g + 0.45, g + 3.1, UW_KIOSK, none, M_STONE)
	# the windows and pilasters round every edge
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 1.2:
			continue
		var out := _out(ring, a, b)
		var d := (b - a) / length
		var n := maxi(int(length / 1.9), 1)
		for k in n:
			var c := a.lerp(b, (k + 0.5) / n) + out * 0.03
			var hw := minf(length / n * 0.5 - 0.22, 0.85)
			_wall(c - d * hw, c + d * hw, g + 0.95, g + 2.6, out, UW_BLIND)
			_wall(c - d * hw + out * 0.01, c + d * hw + out * 0.01, g + 0.95, g + 1.05, out, UW_KIOSK_DARK)
		for k in n + 1:
			var p := a.lerp(b, float(k) / n) + out * 0.04
			_wall(p - d * 0.12, p + d * 0.12, g + 0.45, g + 3.1, out, UW_KIOSK_DARK)
	# the cornice and the roof
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.35, Geometry2D.JOIN_MITER))
	_prism(eave, g + 3.1, g + 3.45, UW_KIOSK_DARK, UW_KIOSK_DARK, M_STONE, M_STONE)
	var inner := _largest(Geometry2D.offset_polygon(ring, -1.6, Geometry2D.JOIN_MITER))
	if inner.size() >= 3:
		_frustum(_resample(eave, inner.size()), g + 3.45, inner, g + 4.25, UW_TILE, UW_TILE.darkened(0.08))
	else:
		_pyramid(eave, g + 3.45, g + 4.4, UW_TILE)
	var c0 := _centre(ring)
	for k in 3:
		var q := c0 + Vector2.from_angle(0.5 + k * 2.1) * 1.1
		_prism(_square(q, 0.28), g + 4.0, g + 4.55, UW_KIOSK, UW_KIOSK_DARK, M_STONE, M_STONE)
	# the name board on the longest edge (over the door), and the door's glass
	var best := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[best].distance_to(ring[(best + 1) % ring.size()]):
			best = i
	var a := ring[best]
	var b := ring[(best + 1) % ring.size()]
	var out := _out(ring, a, b)
	var m := (a + b) * 0.5 + out * 0.42
	var dd := (b - a).normalized()
	_wall(m - dd * 1.4, m + dd * 1.4, g + 3.0, g + 3.42, out, Color("#e9e4d6"))
	_wall(m - dd * 1.2 + out * 0.01, m + dd * 1.2 + out * 0.01, g + 3.14, g + 3.28, out, Color("#3b3f44"))
	var dm := (a + b) * 0.5 + out * 0.06
	_wall(dm - dd * 0.6, dm + dd * 0.6, g + 0.45, g + 2.7, out, PAL_GLASS_DARK)
	_collide(ring)


## A ring with `n` points (the outline's own corners first, then ones between them), so a
## frustum can join two rings of different counts.
func _resample(ring: PackedVector2Array, n: int) -> PackedVector2Array:
	if ring.size() == n:
		return ring
	var total := 0.0
	for i in ring.size():
		total += ring[i].distance_to(ring[(i + 1) % ring.size()])
	var out := PackedVector2Array()
	for k in n:
		var s := total * k / n
		for i in ring.size():
			var seg := ring[i].distance_to(ring[(i + 1) % ring.size()])
			if s <= seg:
				out.append(ring[i].lerp(ring[(i + 1) % ring.size()], s / maxf(seg, 0.001)))
				break
			s -= seg
	return out


## The campus's furniture: the cast-iron bollards with their hanging chains in front of Pałac
## Uruskich (8049), and the flagpoles before the Old Library (8056: Poland's, Warsaw's, the
## University's, the EU's flags).
func _build_uw_kampus(_site: Dictionary) -> void:
	_mode = M_STONE
	var iron := Color("#2e3236")
	# the bollards and chains
	kit_front(UW_URU_N, UW_URU_S)
	var posts: Array[Vector2] = []
	var u := 2.0
	while u < 44.0:
		posts.append(_w(u, 3.2))
		u += 2.9
	for k in posts.size():
		var p := posts[k]
		var gy: float = map.terrain_height(p.x, p.y)
		_prism(_circle(p, 0.15, 6), gy - 0.2, gy + 0.75, iron, iron, M_STONE, M_STONE)
		_frustum(_circle(p, 0.15, 6), gy + 0.75, _circle(p, 0.05, 6), gy + 0.95, iron, iron)
		_prism(_circle(p, 0.2, 6), gy + 0.0, gy + 0.12, iron, iron, M_STONE, M_STONE)
		if k > 0:  # the chain: two sagging links
			var q := posts[k - 1]
			var gq: float = map.terrain_height(q.x, q.y)
			var m := (p + q) * 0.5
			var gm := (gy + gq) * 0.5
			for s: Array in [[q, gq + 0.7, m, gm + 0.45], [m, gm + 0.45, p, gy + 0.7]]:
				var p0: Vector2 = s[0]
				var p1: Vector2 = s[2]
				var dir := (p1 - p0).normalized()
				var side := Vector2(-dir.y, dir.x) * 0.025
				var y0: float = s[1]
				var y1: float = s[3]
				_quad(Vector3(p0.x, y0 + 0.05, p0.y) + Vector3(side.x, 0, side.y), Vector3(p1.x, y1 + 0.05, p1.y) + Vector3(side.x, 0, side.y),
						Vector3(p1.x, y1, p1.y) + Vector3(side.x, 0, side.y), Vector3(p0.x, y0, p0.y) + Vector3(side.x, 0, side.y),
						Vector3(side.x, 0, side.y).normalized(), iron)
				_quad(Vector3(p1.x, y1 + 0.05, p1.y) - Vector3(side.x, 0, side.y), Vector3(p0.x, y0 + 0.05, p0.y) - Vector3(side.x, 0, side.y),
						Vector3(p0.x, y0, p0.y) - Vector3(side.x, 0, side.y), Vector3(p1.x, y1, p1.y) - Vector3(side.x, 0, side.y),
						-Vector3(side.x, 0, side.y).normalized(), iron)
	# the flagpoles on the Old Library's forecourt: two left of the front, three right
	kit_front(UW_LIB_N, UW_LIB_S)
	var flags: Array = [[Color("#f3f1ee"), Color("#d4213d")], [Color("#e9c331"), Color("#c8322e")],
			[Color("#8c2030"), Color("#8c2030")], [Color("#2a4a9a"), Color("#2a4a9a")], [Color("#f3f1ee"), Color("#d4213d")]]
	var spots := [-4.0, -0.5, 25.0, 28.5, 32.0]
	for k in spots.size():
		var p := _w(spots[k], 13.0)
		var gy: float = map.terrain_height(p.x, p.y)
		_prism(_circle(p, 0.2, 6), gy - 0.2, gy + 0.3, PAL_GREY_GRANITE, PAL_GREY_GRANITE, M_STONE, M_STONE)
		_frustum(_circle(p, 0.07, 6), gy + 0.3, _circle(p, 0.045, 6), gy + 11.0, Color("#eceef0"), Color("#eceef0"))
		var f: Array = flags[k]
		var fly := _a * (1.0 if k < 2 else -1.0)
		var n3 := Vector3(_b.x, 0.0, _b.y)
		var p1 := p + fly * 1.9
		_quad(Vector3(p.x, gy + 10.7, p.y), Vector3(p1.x, gy + 10.5, p1.y), Vector3(p1.x, gy + 9.9, p1.y), Vector3(p.x, gy + 10.1, p.y), n3, f[0])
		_quad(Vector3(p1.x, gy + 10.5, p1.y), Vector3(p.x, gy + 10.7, p.y), Vector3(p.x, gy + 10.1, p.y), Vector3(p1.x, gy + 9.9, p1.y), -n3, f[0])
		_quad(Vector3(p.x, gy + 10.1, p.y), Vector3(p1.x, gy + 9.9, p1.y), Vector3(p1.x, gy + 9.3, p1.y), Vector3(p.x, gy + 9.5, p.y), n3, f[1])
		_quad(Vector3(p1.x, gy + 9.9, p1.y), Vector3(p.x, gy + 10.1, p.y), Vector3(p.x, gy + 9.5, p.y), Vector3(p1.x, gy + 9.3, p1.y), -n3, f[1])


## Pałac Czapskich (Krasiński-Czapski palace, the Academy of Fine Arts), photos 18-19: built whole
## (the first pass kept a skin and its front's direction was unknown). It stands 90 m back from
## the street, facing east over its forecourt: three storeys in brick-red plaster with white
## pilasters, quoins and cornice, the corner pavilions stepping forward, a centre risalit under a
## white pediment with a cartouche and a balcony over the door, a red tile hipped roof with a
## row of white chimneys. Frame: origin on the risalit's face, u north along the front, +v east.
func _build_czapski(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_o = CZAP
	_b = CZAP_OUT.normalized()
	_a = Vector2(_b.y, -_b.x)
	_g = _ground_under(ring)
	var g := _g
	var h := 15.0  # the main cornice (LoD2: eaves ~17 m over the yard, ridge ~23 m)
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	_prism(ring, g - 0.5, g + 1.2, CZAP_SHADE, none, M_STONE)
	_prism(ring, g + 1.2, g + h, CZAP_WALL, none, M_MONUMENT)
	var band := _largest(Geometry2D.offset_polygon(ring, 0.15, Geometry2D.JOIN_MITER))
	_prism(band, g + 5.2, g + 5.6, CZAP_WHITE, CZAP_WHITE, M_STONE, M_STONE)
	var eave := _largest(Geometry2D.offset_polygon(ring, 0.45, Geometry2D.JOIN_MITER))
	_prism(eave, g + h, g + h + 0.7, CZAP_WHITE, CZAP_WHITE, M_STONE, M_STONE)
	# white quoins on every outer corner of the outline
	for i in ring.size():
		var p := ring[i]
		var d0 := (p - ring[(i + ring.size() - 1) % ring.size()]).normalized()
		var d1 := (ring[(i + 1) % ring.size()] - p).normalized()
		if absf(d0.cross(d1)) < 0.5:
			continue
		var lp := _local(p)
		_lbox(lp.x, lp.y, 0.45, 0.45, g + 1.2, g + h, CZAP_WHITE, M_STONE, CZAP_WHITE)
	# the front: pilasters between the bays, the risalit with its door, balcony and pediment
	for u: float in [-14.0, -10.0, 10.0, 14.6]:
		_lbox(u, 0.15, 0.35, 0.2, g + 1.2, g + h, CZAP_WHITE, M_STONE, CZAP_WHITE)
	for u: float in [-5.1, -1.8, 1.8, 5.5]:
		_lbox(u, 0.55, 0.35, 0.2, g + 1.2, g + h, CZAP_WHITE, M_STONE, CZAP_WHITE)
	_kp_arch_open(0.2, 0.76, g + 0.0, g + 3.6, 1.1, KP_WOOD)
	_lbox(0.2, 1.2, 1.8, 0.5, g + 5.6, g + 5.8, CZAP_WHITE, M_STONE, CZAP_WHITE)  # the balcony
	_lbox(0.2, 1.68, 1.8, 0.03, g + 5.8, g + 6.8, KP_IRON, M_STONE, KP_IRON)
	var ka := _a
	var kb := _b
	_a = kb
	_b = ka
	_gable(1.0, -1.0, 0.2, 5.8, g + h + 0.7, 2.6, CZAP_WHITE, CZAP_ROOF)
	_a = ka
	_b = kb
	var cart := _w(0.2, 1.02)
	_disc(Vector3(cart.x, g + h + 1.6, cart.y), Vector3(_b.x, 0.0, _b.y), 0.6, 8, CZAP_WHITE.darkened(0.12))
	_kp_figure(0.2, 0.6, g + h + 3.3, 1.6, CZAP_WHITE)
	# the roofs: the main body and the two corner wings, red tile hips; the chimney row
	var y := g + h + 0.7
	_hip(0.3, -10.0, 14.6, 9.4, y, 6.0, CZAP_ROOF)
	_hip(-19.7, -11.6, 5.5, 16.4, y, 5.0, CZAP_ROOF)
	_hip(20.4, -11.4, 5.4, 16.4, y, 5.0, CZAP_ROOF)
	for u: float in [-10.0, -4.0, 4.0, 10.0]:
		_lbox(u, -10.0, 0.5, 0.8, y + 2.0, y + 7.4, CZAP_WHITE, M_STONE, CZAP_WHITE.darkened(0.2))
	_collide(ring)


## The whole palace follows the mapped U, with the gallery as a separate site in its open end.
func _build_potocki(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var axis := POTOCKI_AXIS.normalized()
	kit_front(POTOCKI, POTOCKI + axis)
	var ground := _w(24.0, 26.0)
	_g = map.terrain_height(ground.x, ground.y)
	_mode = M_STONE
	var palace := _lpoly(POTOCKI_PLAN)
	var ridge := _lpoly(POTOCKI_RIDGE)
	var ends: Array[PackedVector2Array] = []
	for points: Array in POTOCKI_ENDS:
		ends.append(_lpoly(points))
	_potocki_palace(palace, ridge)
	_potocki_wing_ends(ends)
	kit_front(POTOCKI, POTOCKI + axis)
	_potocki_court()
	_potocki_gates()
	_collide(outline)


## The principal ranges have three window levels, with deeper trim and rustication in the court.
func _potocki_palace(ring: PackedVector2Array, ridge: PackedVector2Array) -> void:
	var eave := _g + POTOCKI_EAVE
	var none := Color.TRANSPARENT
	_prism(ring, _g - 1.55, eave, POTOCKI_WALL, none, M_STONE)
	kit_ledge_ring(ring, _g - 1.54, 2.10, POTOCKI_PLINTH, 0.11)
	kit_ledge_ring(ring, _g + 5.60, 0.16, POTOCKI_TRIM, 0.14)
	kit_cornice_ring(ring, eave - 0.30, POTOCKI_TRIM, 0.30, 0.31)
	for i in ring.size():
		# The short returns hold each break in the plan. The end walls are mostly behind the pavilions.
		if i in [4, 14]:
			continue
		var width := _potocki_front(ring, i)
		if width < 5.3:
			continue
		var is_court := i >= 5 and i <= 13
		var bays := maxi(1, roundi(width / 3.85))
		if i == 8:
			bays = 11
		kit_face(0.0)
		var band_step := 0.80 if is_court else 1.48
		kit_bands(0.24, width - 0.24, _g + 0.63, _g + 4.60, band_step, POTOCKI_WALL)
		var centres: Array[float] = []
		for j in bays:
			if i == 8 and j >= 4 and j <= 6:
				continue
			centres.append(width * (float(j) + 0.5) / float(bays))
		kit_panes(centres, [_g + 1.37], 1.16, 2.35, PAL_GLASS_DARK, 0.079)
		kit_panes(centres, [_g + 9.74], 1.04, 1.65, PAL_GLASS_DARK)
		if i == 8:
			for u: float in centres:
				kit_window(u, _g + 6.08, 2.20, Win.SILL_HEAD, POTOCKI_TRIM, PAL_GLASS_DARK, 0.63)
		else:
			kit_panes(centres, [_g + 6.08], 1.26, 2.20, PAL_GLASS_DARK)
		if i == 8:
			for u: float in [0.49, width - 0.49]:
				kit_pilaster(u, _g + 5.78, eave - 0.34, POTOCKI_TRIM, 0.58, 0.15)
			_potocki_pavilion(width)
	_potocki_mansard(ring, ridge, POTOCKI_RIDGE_Y, eave, _g + POTOCKI_CURB, [4, 14])
	var axis := POTOCKI_AXIS.normalized()
	kit_front(POTOCKI, POTOCKI + axis)
	for u: float in [5.7, 23.5, 39.6, 52.5]:
		_lbox(u, -11.73, 0.48, 0.36, _g + 18.15, _g + 19.52, POTOCKI_WALL)


## The three central bays project over the steps, with a low pediment and stone-framed oculus.
func _potocki_pavilion(width: float) -> void:
	var mid := width * 0.5
	var eave := _g + POTOCKI_EAVE
	var front := 1.16
	_prism(_urect(mid - 5.05, mid + 5.05, -0.32, front), _g - 0.68, eave,
			POTOCKI_WALL, Color.TRANSPARENT, M_STONE)
	kit_face(front)
	kit_ledge(mid - 5.02, mid + 5.02, _g + 0.43, 0.28, POTOCKI_PLINTH, 0.10)
	kit_ledge(mid - 5.02, mid + 5.02, _g + 5.60, 0.19, POTOCKI_TRIM, 0.28)
	kit_ledge(mid - 5.02, mid + 5.02, _g + 4.73, 0.12, POTOCKI_TRIM, 0.10)
	kit_cornice(mid - 4.79, mid + 4.79, eave - 0.34, POTOCKI_TRIM, 0.34, 0.36)
	for u: float in [-4.65, -1.62, 1.62, 4.65]:
		kit_pilaster(mid + u, _g + 5.82, eave - 0.35, POTOCKI_TRIM, 0.64, 0.22)
	for u: float in [-3.16, 0.0, 3.16]:
		kit_window(mid + u, _g + 6.33, 2.15, Win.HOODED, POTOCKI_TRIM, PAL_GLASS_DARK, 0.65, POTOCKI_TRIM)
		kit_window(mid + u, _g + 9.64, 1.75, Win.SILL, POTOCKI_TRIM, PAL_GLASS_DARK, 0.55, POTOCKI_TRIM)
		if u != 0.0:
			kit_round_window(_w(mid + u, front), _a, _b, _g + 1.33, _g + 3.16, 0.65, POTOCKI_TRIM)
	kit_door(mid, _g + 0.45, 3.80, 0.94, POTOCKI_TRIM, KP_WOOD, true)
	_ubox(mid - 2.53, mid + 2.53, 0.99, 2.81, _g - 0.66, _g + 0.22, POTOCKI_PLINTH)
	_ubox(mid - 2.31, mid + 2.31, 1.02, 2.18, _g + 0.19, _g + 0.49, POTOCKI_PLINTH)
	_collide(_urect(mid - 2.53, mid + 2.53, 0.99, 2.81))
	kit_face(-0.65)
	kit_pediment(mid, 5.21, eave, 1.20, POTOCKI_TRIM, POTOCKI_ROOF, 2.06, POTOCKI_WALL.darkened(0.09))
	var eye := _w(mid, 1.49)
	var out := Vector3(_b.x, 0.0, _b.y)
	_disc(Vector3(eye.x, eave + 0.49, eye.y), out, 0.34, 10, POTOCKI_TRIM)
	_mode = M_GLASS
	eye = _w(mid, 1.54)
	_disc(Vector3(eye.x, eave + 0.49, eye.y), out, 0.24, 10, PAL_GLASS_DARK)
	_mode = M_STONE


## Face out of the solid for either winding of the plan ring.
func _potocki_front(ring: PackedVector2Array, edge: int) -> float:
	var from := ring[edge]
	var to := ring[(edge + 1) % ring.size()]
	var along := to - from
	if Vector2(-along.y, along.x).dot(_out(ring, from, to)) < 0.0:
		return kit_front(to, from)
	return kit_front(from, to)


## The two lower street pavilions have their own hips, three bays, and dressed corner edges.
func _potocki_wing_ends(ends: Array[PackedVector2Array]) -> void:
	var eave := _g + 8.58
	for ring: PackedVector2Array in ends:
		_prism(ring, _g - 1.49, eave, POTOCKI_TRIM, Color.TRANSPARENT, M_STONE)
		kit_ledge_ring(ring, _g - 1.48, 2.10, POTOCKI_PLINTH, 0.14)
		kit_ledge_ring(ring, _g + 4.60, 0.16, POTOCKI_TRIM, 0.17)
		kit_cornice_ring(ring, eave - 0.35, POTOCKI_TRIM, 0.35, 0.35)
		for edge in [1, 2, 3]:
			var width := _potocki_front(ring, edge)
			var bays := 3 if edge == 2 else 2
			for k in bays:
				var u := width * (float(k) + 0.5) / float(bays)
				kit_round_window(_w(u, 0.0), _a, _b, _g + 1.04, _g + 3.15, 0.60, POTOCKI_TRIM)
				if edge == 2:
					kit_window(u, _g + 5.49, 2.10, Win.SILL_HEAD, POTOCKI_TRIM,
							PAL_GLASS_DARK, 0.63, POTOCKI_TRIM)
				else:
					kit_panes([u], [_g + 5.49], 1.26, 2.10, PAL_GLASS_DARK)
			if edge != 2:
				continue
			for k in 7:
				var y := _g + 0.64 + 0.99 * float(k) + (0.15 if k > 4 else 0.0)
				var quoin := 0.59 if k % 2 == 0 else 0.43
				_wall(_w(0.09, 0.055), _w(quoin, 0.0), y, y + 0.67, _b, POTOCKI_WALL)
				_wall(_w(width - quoin, 0.0), _w(width - 0.09, 0.055), y, y + 0.67, _b, POTOCKI_WALL)
		var ridge := _inset_ring(ring, 4.20)
		_potocki_mansard(ring, ridge, [13.17, 13.17, 13.17, 13.17], eave, _g + 11.24, [0, 1, 3], true)


## A steep lower skirt and shallow upper hips share the curb, keeping the U open to the sky.
func _potocki_mansard(ring: PackedVector2Array, ridge: PackedVector2Array, ridge_y: Array, eave: float,
		curb: float, skip: Array, single := false) -> void:
	var saved_flood := _flood
	_flood = false
	var eaves := _ring_out(ring, 0.25)
	var inset := (curb - eave) / tan(deg_to_rad(70.0))
	var bend := _inset_ring(eaves, inset)
	_slope(ring, eaves, eave, bend, curb, POTOCKI_ROOF)
	var top := PackedVector3Array()
	for i in ridge.size():
		top.append(Vector3(ridge[i].x, _g + float(ridge_y[i]), ridge[i].y))
	var tile := POTOCKI_ROOF.lightened(0.07)
	for i in bend.size():
		var j := (i + 1) % bend.size()
		_potocki_roof_patch(PackedVector3Array([Vector3(bend[i].x, curb, bend[i].y),
				Vector3(bend[j].x, curb, bend[j].y), top[j], top[i]]), tile)
	_potocki_roof_patch(top, POTOCKI_ROOF)
	_flood = saved_flood
	_potocki_dormers(eaves, eave, skip, single)


## The upper hips fan out at the short returns, so triangulate in plan and light each face.
func _potocki_roof_patch(points: PackedVector3Array, tile: Color) -> void:
	var plan := PackedVector2Array()
	for p in points:
		plan.append(Vector2(p.x, p.z))
	var indices := Geometry2D.triangulate_polygon(plan)
	for k in range(0, indices.size(), 3):
		var a := points[indices[k]]
		var b := points[indices[k + 1]]
		var c := points[indices[k + 2]]
		var n := (b - a).cross(c - a).normalized()
		_tri(a, b, c, n if n.y > 0.0 else -n, tile, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Small gabled dormers sit in the skirt, centered on each roof face at the specified pitch.
func _potocki_dormers(eaves: PackedVector2Array, eave: float, skip: Array, single: bool) -> void:
	for i in eaves.size():
		if i in skip:
			continue
		var length := _potocki_front(eaves, i)
		if length < 5.25:
			continue
		var count := 1 if single else 1 + floori((length - 3.70) / 3.80)
		for j in count:
			var u := length * 0.5 + (float(j) - float(count - 1) * 0.5) * 3.80
			var v := -0.19
			var box := _urect(u - 0.65, u + 0.65, v - 1.80, v)
			for edge in box.size():
				var from := box[edge]
				var to := box[(edge + 1) % box.size()]
				var out := _out(box, from, to)
				if out.dot(_b) >= -0.5:
					_wall(from, to, eave - 0.12, eave + 1.88, out, POTOCKI_WALL)
			kit_face(v)
			kit_window(u, eave + 0.68, 0.98, Win.PLAIN, POTOCKI_TRIM, PAL_GLASS_DARK, 0.34)
			kit_face(v - 1.48)
			kit_pediment(u, 0.72, eave + 1.88, 0.30, POTOCKI_TRIM, POTOCKI_ROOF, 1.53)


## The paved axis and clipped hedges sit over the mapped court grading and grass.
func _potocki_court() -> void:
	var lawn_centres: Array[Vector2] = [Vector2(24.0, 25.0), Vector2(24.0, 40.0)]
	var mapped := 0
	for area: Dictionary in data["areas"]:
		if area["k"] != "grass":
			continue
		var grass := _pts(area["p"])
		for centre in lawn_centres:
			if Geometry2D.is_point_in_polygon(_w(centre.x, centre.y), grass):
				mapped += 1
	if mapped < 2:
		for u: float in [16.0, 32.0]:
			_potocki_grade(_rect(u, 33.1, 7.0, 11.0), 0.05, POTOCKI_TURF)
	# The path continues past both lawn plots to the centre of the gallery and the palace steps.
	var stations := PackedFloat32Array([0.42, 8.0, 16.0, 24.0, 32.0, 40.0, 48.0, 54.50])
	for k in stations.size() - 1:
		var v := stations[k]
		var far := stations[k + 1]
		var from := _potocki_path_axis(v)
		var to := _potocki_path_axis(far)
		_potocki_grade(_lpoly([[from - 0.80, v], [from + 0.80, v], [to + 0.80, far], [to - 0.80, far]]),
				0.065, POTOCKI_PAVING)
	var edges: Array = [[11.57, 35.93, 19.50, 31.00], [11.64, 36.22, 33.24, 47.34]]
	if mapped < 2:
		edges = [[9.24, 22.71, 22.34, 43.86], [25.29, 38.76, 22.34, 43.86]]
	for bounds: Array in edges:
		var lo: float = bounds[0]
		var hi: float = bounds[1]
		var back: float = bounds[2]
		var front: float = bounds[3]
		for u: float in [lo, hi]:
			_potocki_hedge(u - 0.24, u + 0.24, back, front)
		for v: float in [back, front]:
			var path_u := _potocki_path_axis(v)
			var left := clampf(path_u - 1.10, lo + 0.24, hi - 0.24)
			var right := clampf(path_u + 1.10, lo + 0.24, hi - 0.24)
			_potocki_hedge(lo + 0.24, left, v - 0.24, v + 0.24)
			_potocki_hedge(right, hi - 0.24, v - 0.24, v + 0.24)


## The path joins the pavilion steps to the centre of the gallery's rear wall.
func _potocki_path_axis(v: float) -> float:
	return lerpf(29.0, 24.2, (v - 0.42) / 54.08)


## Sample the terrain at the path and lawn corners to keep the low surfaces visible on the grade.
func _potocki_grade(ring: PackedVector2Array, rise: float, col: Color) -> void:
	var points: Array[Vector3] = []
	for p in ring:
		points.append(Vector3(p.x, map.terrain_height(p.x, p.y) + rise, p.y))
	_quad(points[0], points[1], points[2], points[3], Vector3.UP, col)


## A planted edge follows the grade with a narrow, bevelled top to read as a clipped hedge.
func _potocki_hedge(u0: float, u1: float, v0: float, v1: float) -> void:
	if u1 - u0 < 0.15 or v1 - v0 < 0.15:
		return
	var ring := _urect(u0, u1, v0, v1)
	var top := _inset_ring(ring, 0.045)
	var lower: Array[Vector3] = []
	var upper: Array[Vector3] = []
	for i in ring.size():
		var g: float = map.terrain_height(ring[i].x, ring[i].y)
		lower.append(Vector3(ring[i].x, g - 0.13, ring[i].y))
		upper.append(Vector3(top[i].x, g + 0.49, top[i].y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		_quad(lower[i], lower[j], upper[j], upper[i], Vector3(out.x, 0.0, out.y), POTOCKI_HEDGE)
	_quad(upper[0], upper[1], upper[2], upper[3], Vector3.UP, POTOCKI_HEDGE.lightened(0.12))


## Each gate has a pedestrian portal against the wing, and ironwork between the two piers.
func _potocki_gates() -> void:
	for side in POTOCKI_GATES.size():
		var pair: Array = POTOCKI_GATES[side]
		var length := kit_front(pair[1], pair[0])
		var centre := _w(length * 0.5, 0.0)
		var ground: float = map.terrain_height(centre.x, centre.y)
		var outer := length - 2.62 if side == 0 else 2.62
		var inner := 0.48 if side == 0 else length - 0.48
		var door_lo := outer + 0.47 if side == 0 else -0.76
		var door_hi := length + 0.32 if side == 0 else outer - 0.47
		var wall := _urect(door_lo, door_hi, -0.60, 0.30)
		_prism(wall, ground - 0.70, ground + 3.09, POTOCKI_WALL, POTOCKI_TRIM, M_STONE)
		kit_face(0.30)
		kit_cornice(door_lo + 0.49, door_hi - 0.49, ground + 2.99, POTOCKI_TRIM, 0.14, 0.13)
		kit_door((door_lo + door_hi) * 0.5, ground + 0.09, 2.58, 0.58, POTOCKI_TRIM, KP_WOOD, true)
		_potocki_piers(outer, ground)
		_potocki_piers(inner, ground)
		_potocki_groups(outer, signf(inner - outer), ground)
		_potocki_groups(inner, signf(outer - inner), ground)
		_potocki_lanterns(inner, ground)
		_potocki_ironwork(minf(inner, outer) + 0.55, maxf(inner, outer) - 0.55, ground)
		_collide(_urect(-0.11, length + 0.12, -0.44, 0.44))


## Rusticated piers carry a projecting entablature and the stone sculpture plinth.
func _potocki_piers(u: float, ground: float) -> void:
	var ring := _rect(u, 0.0, 0.60, 0.60)
	_prism(ring, ground - 0.72, ground + 4.20, POTOCKI_WALL, Color.TRANSPARENT, M_STONE)
	kit_ledge_ring(ring, ground - 0.70, 1.10, POTOCKI_PLINTH, 0.07)
	var origin := _o
	var along := _a
	for edge in ring.size():
		var from := ring[edge]
		var to := ring[(edge + 1) % ring.size()]
		if absf((to - from).normalized().dot(along)) < 0.9:
			continue
		_potocki_front(ring, edge)
		kit_face(0.013)
		kit_bands(0.04, 1.16, ground + 0.15, ground + 3.79, 0.86, POTOCKI_WALL)
	kit_front(origin, origin + along)
	kit_cornice_ring(ring, ground + 3.89, POTOCKI_TRIM, 0.31, 0.21)
	_lbox(u, 0.0, 0.64, 0.57, ground + 4.16, ground + 4.60, POTOCKI_SCULPT)


## A seated figure and putto share each cap. The bent knee and raised arm break the silhouette.
func _potocki_groups(u: float, side: float, ground: float) -> void:
	var col := POTOCKI_SCULPT
	var at := _w(u - side * 0.16, -0.02)
	_mode = M_STONE
	_frustum(_rect(u - side * 0.14, 0.06, 0.37, 0.35), ground + 4.57,
			_rect(u - side * 0.17, -0.04, 0.25, 0.23), ground + 5.23, col)
	_frustum(_circle(at, 0.25, 6), ground + 5.12, _circle(at - _b * 0.05, 0.18, 6), ground + 5.91, col, col)
	_prism(_circle(at - _b * 0.05, 0.14, 6), ground + 5.86, ground + 6.20, col, col, M_STONE)
	_lbox(u - side * 0.02, 0.25, 0.22, 0.20, ground + 4.70, ground + 5.12, col)
	_kp_figure(u + side * 0.37, 0.16, ground + 4.59, 1.04, col.lightened(0.04))
	_beam(_potocki_point(u + side * 0.01, 0.02, ground + 5.65), _potocki_point(u + side * 0.34, 0.18, ground + 5.43),
			0.16, col)


## Glazed street lanterns project from a gilt bracket on the gallery-side piers.
func _potocki_lanterns(u: float, ground: float) -> void:
	var base := _w(u, 0.92)
	_beam(_potocki_point(u, 0.57, ground + 2.67), _potocki_point(u, 0.93, ground + 2.89), 0.13, PAL_GOLD, true, M_GOLD)
	_mode = M_GOLD
	_frustum(_circle(base, 0.13, 6), ground + 2.85, _circle(base, 0.22, 6), ground + 3.01, PAL_GOLD)
	_prism(_circle(base, 0.22, 6), ground + 3.01, ground + 3.58, POTOCKI_LAMP, Color.TRANSPARENT, M_LAMP)
	_pyramid(_circle(base, 0.28, 6), ground + 3.58, ground + 3.82, PAL_GOLD)
	_mode = M_STONE


## The iron bars rise to the arched crest, with small gilt curls around a central cartouche.
func _potocki_ironwork(lo: float, hi: float, ground: float) -> void:
	var mid := (lo + hi) * 0.5
	_lbox(mid, 0.0, (hi - lo) * 0.5, 0.075, ground - 0.09, ground + 0.09, POTOCKI_IRON)
	_lbox(mid, 0.0, (hi - lo) * 0.5, 0.075, ground + 3.32, ground + 3.46, POTOCKI_IRON)
	for k in 13:
		var t := float(k) / 12.0
		var u := lerpf(lo, hi, t)
		var y := ground + 0.07
		var bar_top := ground + 3.60 + 0.94 * sin(PI * t)
		_two_sided(_potocki_point(u - 0.047, 0.0, y), _potocki_point(u + 0.047, 0.0, y),
				_potocki_point(u + 0.047, 0.0, bar_top), _potocki_point(u - 0.047, 0.0, bar_top), POTOCKI_IRON)
	for k in 8:
		var t0 := float(k) / 8.0
		var t1 := float(k + 1) / 8.0
		_beam(_potocki_point(lerpf(lo, hi, t0), 0.0, ground + 3.59 + 0.96 * sin(PI * t0)),
				_potocki_point(lerpf(lo, hi, t1), 0.0, ground + 3.59 + 0.96 * sin(PI * t1)), 0.11, POTOCKI_IRON)
	_beam(_potocki_point(mid, -0.014, ground + 3.68), _potocki_point(mid, 0.047, ground + 3.68), 0.08, POTOCKI_IRON)
	for flip: float in [-1.0, 1.0]:
		var from := _potocki_point(mid, 0.043, ground + 3.68)
		for k in 9:
			var t := float(k) / 8.0
			var angle := TAU * t
			var radius := 1.0 - 0.78 * t
			var to := _potocki_point(mid + flip * (1.32 - radius * cos(angle) * 0.93), 0.043,
					ground + 3.83 + sin(angle) * radius * 0.57)
			var offset := Vector3(_b.x, 0.0, _b.y).cross(to - from).normalized() * 0.033
			_mode = M_GOLD
			_two_sided(from - offset, to - offset, to + offset, from + offset, PAL_GOLD)
			from = to
	var centre := _potocki_point(mid, 0.08, ground + 4.13)
	var out := Vector3(_b.x, 0.0, _b.y)
	_beam(centre - out * 0.09, centre, 0.18, POTOCKI_IRON)
	_mode = M_GOLD
	_disc(centre, out, 0.36, 10, PAL_GOLD)
	_mode = M_STONE
	_disc(centre + out * 0.047, out, 0.245, 10, POTOCKI_IRON)


## A point in the gate frame at an absolute height.
func _potocki_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Kordegarda, the palace guardhouse and gallery, keeps its C-shaped plan and flat attic.
func _build_kordegarda(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["ring"]
	var ring := _simplify(outline, 0.32)
	_g = _ground_under(ring)
	_mode = M_STONE
	_kordegarda_walls(ring)
	var width := kit_front(KORDEGARDA, KORDEGARDA_NORTH)
	kit_face(0.0)
	_kordegarda_openings(width)
	_kordegarda_supports(width)
	_kordegarda_balustrade(width)
	_kordegarda_sculpture_groups(width)
	_collide(outline)


## The white plinth and cornice trace the C; the flat roof stops at the attic base.
func _kordegarda_walls(ring: PackedVector2Array) -> void:
	_prism(ring, _g - 0.62, _g + 6.60, KORD_WHITE, Color.TRANSPARENT, M_STONE)
	kit_ledge_ring(ring, _g - 0.61, 1.41, KORD_WHITE.darkened(0.12), 0.10)
	kit_cornice_ring(ring, _g + 6.22, KORD_WHITE, 0.38, 0.35)
	_cap(ring, _g + 6.60, KORD_ROOF)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		if width < 5.40 or width > 13.50:
			continue
		var edge := b - a
		var out := _out(ring, a, b)
		if Vector2(-edge.y, edge.x).dot(out) > 0.0:
			kit_front(a, b)
		else:
			kit_front(b, a)
		kit_face(-0.06)
		kit_attic(0.22, width - 0.22, _g + 6.57, KORD_WHITE, 0.63, Attic.WALL)
		kit_face(0.0)
		if out.x < -0.85:
			kit_door(width * 0.50, _g + 0.11, 3.20, 0.68, KORD_WHITE.lightened(0.06), KORD_DOOR, true)
		else:
			for t: float in [0.31, 0.69]:
				kit_round_window(_w(width * t, 0.0), _a, _b, _g + 1.28, _g + 3.93, 0.54, KORD_WHITE, KORD_GLASS)


## The kit supplies the round surrounds. An aligned warm pane lights each of the gallery arches.
func _kordegarda_openings(width: float) -> void:
	var step := width / 7.0
	for k in 7:
		var u := step * (float(k) + 0.5)
		if k == 3:
			kit_door(u, _g + 0.10, 4.00, 0.80, KORD_WHITE.lightened(0.06), KORD_DOOR, true)
		else:
			var at := _w(u, 0.0)
			kit_round_window(at, _a, _b, _g + 1.20, _g + 4.20, 0.65, KORD_WHITE.lightened(0.08), KORD_GLASS)
			_arch_panel(at, _a, _b, 0.65, _g + 1.20, _g + 4.20, KORD_GLASS, 0.124, M_PAVILION)
	var mid := width * 0.5
	kit_ledge(mid - 0.98, mid + 0.98, _g + 4.96, 0.44, KORD_WHITE, 0.16)
	_mode = M_LAMP
	_wall(_w(mid - 0.86, 0.194), _w(mid + 0.86, 0.194), _g + 5.01, _g + 5.35, _b, KORD_WHITE)
	_mode = M_STONE


## Eight shallow pilasters set the rhythm of the gallery bays.
func _kordegarda_supports(width: float) -> void:
	for k in 8:
		var u := clampf(width * float(k) / 7.0, 0.20, width - 0.20)
		kit_pilaster(u, _g + 0.80, _g + 6.00, KORD_WHITE.lightened(0.035), 0.44, 0.16)


## The open stone attic has a rail and plinth from the kit, with dies at the tighter gallery spacing.
func _kordegarda_balustrade(width: float) -> void:
	kit_face(0.03)
	var base := _g + 6.60
	kit_ledge(0.08, width - 0.08, base - 0.04, 0.22, KORD_WHITE, 0.26)
	kit_ledge(0.08, width - 0.08, base + 0.73, 0.17, KORD_WHITE, 0.24)
	for k in 11:
		var u := lerpf(0.27, width - 0.27, float(k) / 10.0)
		_prism(_rect(u, 0.12, 0.13, 0.10), base + 0.15, base + 0.77,
				KORD_WHITE, Color.TRANSPARENT, M_STONE)
		if k < 10:
			var gap := (width - 0.54) / 10.0
			for fraction: float in [0.33, 0.67]:
				_frustum(_rect(u + gap * fraction, 0.12, 0.075, 0.077), base + 0.18,
						_rect(u + gap * fraction, 0.12, 0.045, 0.053), base + 0.74, KORD_WHITE)


## Three figures crown the entrance. Standing figures and urns mark the two street corners.
func _kordegarda_sculpture_groups(width: float) -> void:
	var y := _g + 6.60
	var mid := width * 0.5
	_lbox(mid, 0.05, 1.34, 0.42, y - 0.07, y + 0.71, KORD_WHITE)
	_lbox(mid, 0.04, 0.69, 0.36, y + 0.68, y + 1.07, KORD_SCULPT)
	_kordegarda_figure(mid, 0.09, y + 1.05, 1.65, 0.0)
	for side: float in [-1.0, 1.0]:
		_kordegarda_figure(mid + side * 0.79, 0.08, y + 0.69, 1.38, side)
		var u := mid + side * (mid - 0.76)
		_lbox(u, -0.05, 0.68, 0.55, y - 0.07, y + 0.72, KORD_WHITE)
		_kordegarda_figure(u + side * 0.12, 0.06, y + 0.70, 1.52, -side)
		var urn := _w(u - side * 0.43, 0.01)
		_frustum(_circle(urn, 0.13, 6), y + 0.68, _circle(urn, 0.23, 6), y + 1.02, KORD_SCULPT)
		_frustum(_circle(urn, 0.23, 6), y + 1.02, _circle(urn, 0.11, 6), y + 1.26, KORD_SCULPT, KORD_SCULPT)


## Broad shoulders, drapery and an arm make the attic figures readable from the street.
func _kordegarda_figure(u: float, v: float, y: float, h: float, lean: float) -> void:
	var hip := u - lean * 0.08
	var shoulder := u + lean * 0.17
	_frustum(_rect(hip, v, h * 0.21, h * 0.135), y,
			_rect(hip, v - 0.04, h * 0.12, h * 0.10), y + h * 0.46, KORD_SCULPT)
	_frustum(_rect(hip, v - 0.04, h * 0.12, h * 0.10), y + h * 0.46,
			_rect(shoulder, v - 0.06, h * 0.19, h * 0.105), y + h * 0.79, KORD_SCULPT, KORD_SCULPT)
	var head := _w(shoulder, v + 0.01)
	_frustum(_circle(head, h * 0.083, 6), y + h * 0.76,
			_circle(head, h * 0.067, 6), y + h, KORD_SCULPT, KORD_SCULPT)
	for side: float in [-1.0, 1.0]:
		var a := _w(shoulder + side * h * 0.155, v + 0.015)
		var b := _w(hip + side * h * 0.22, v + h * 0.12)
		_beam(Vector3(a.x, y + h * 0.73, a.y), Vector3(b.x, y + h * 0.40, b.y),
				h * 0.118, KORD_SCULPT)


## Hotel Bristol (1901), spec v2, 2026-11-27. Models the entire block around its open court,
## with pilastered street fronts, a zinc mansard and the corner drum's floodlit belvedere.
## Each street frame follows its mapped edge, with u along the wall and positive v out over the street.
func _build_bristol(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := _simplify(outline, 1.3)
	# Split the stepped service wing across the garden wall, retaining the mapped envelope.
	var karowa := ring.find(BRISTOL_KAROWA_END)
	var corner_at := ring.find(Vector2(-559.9, -890.5))
	if karowa < 0 or corner_at < 0:
		# A map re-bake moved the vertices the split and the drum hang on: say so, do not slice blind.
		push_error("bristol: outline vertex not found after _simplify (karowa %d, corner %d); the hotel is not built" % [karowa, corner_at])
		return
	var garden := ring[-1].lerp(ring[0], 0.8)
	var annex := ring.slice(0, karowa + 1)
	annex.insert(0, garden)
	ring = ring.slice(karowa)
	ring.append(garden)
	# Keep the two extra faces on the mapped corner's curve, under the drum.
	var corner := ring.find(Vector2(-559.9, -890.5))
	if corner < 0:
		push_error("bristol: the drum's corner vertex is not on the street ring; the hotel is not built")
		return
	ring.insert(corner, Vector2(-557.3, -889.7))
	ring.insert(corner + 2, BRISTOL_KRAK_SOUTH)
	_g = _ground_under(outline)
	_mode = M_STONE
	var courts: Array[PackedVector2Array] = []
	var along := Vector2(0.87, -0.49).normalized()
	for mapped in _holes:
		var court := _simplify(mapped, 0.85)
		var c := _centre(court)
		for i in court.size():
			court[i] += along * (court[i] - c).dot(along) * 0.26
		courts.append(court)
	_holes = []  # Bristol walls its own open court to the new mansard roof.
	_bristol_mass(ring, courts)
	_bristol_mansard(ring, courts)
	_bristol_annex(annex)
	_bristol_front(BRISTOL_KRAK_NORTH, BRISTOL_KRAK_SOUTH, true)
	_bristol_front(Vector2(-553.6, -891.0), BRISTOL_KAROWA_END, false)
	_bristol_drum(ring)
	_bristol_belvedere()
	_collide(outline)


## The exterior shell, with untrimmed garden windows and a continuous cornice. The court's
## cream walls use the monument material's window grid and stop flush with the roof opening.
func _bristol_mass(ring: PackedVector2Array, courts: Array[PackedVector2Array]) -> void:
	var y0 := _g + BRISTOL_MEZZ
	var y1 := _g + BRISTOL_CORNICE
	# Sample the plaster between the monument shader's window strips. The kit places the actual bays.
	var foot_uv := Vector2(2.48, BRISTOL_MEZZ)
	var eave_uv := Vector2(2.48, BRISTOL_CORNICE)
	var street_run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_mode = M_STONE
		# The last two edges face the garden and overlook the lower annex, respectively.
		if i == ring.size() - 2:
			_wall(a, b, _g - 0.6, y1, out, BRISTOL_WALL)
			var length := kit_front(b, a)
			var rows: Array[float] = [_g + 1.92]
			for storey in 4:
				rows.append(_g + BRISTOL_SILL + 3.6 * storey)
			kit_panes(_spread(0.0, length, 10), rows, 1.44, 2.35, BRISTOL_GLASS)
			continue
		if i == ring.size() - 1:
			var annex_top := _g + BRISTOL_ANNEX_TOP
			_wall(a, b, annex_top, y1, out, BRISTOL_WALL)
			var length := kit_front(b, a)
			kit_panes(_spread(0.0, length, 7), [annex_top + 0.6], 1.44, 2.35, BRISTOL_GLASS)
			continue
		_wall(a, b, _g - 0.6, y0, out, BRISTOL_SHADE, street_run)
		street_run += a.distance_to(b)
		_mode = M_MONUMENT
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
				Vector3(out.x, 0.0, out.y), BRISTOL_WALL, foot_uv, foot_uv, eave_uv, eave_uv, BRISTOL_CORNICE)
	_mode = M_STONE
	kit_ledge_ring(ring, _g + 0.28, 0.32, BRISTOL_SHADE.darkened(0.12), 0.12)
	kit_ledge_ring(ring, _g + 5.0, 0.2, KP_TRIM, 0.17)
	kit_cornice_ring(ring, _g + BRISTOL_CORNICE - 0.42, KP_TRIM, 0.42, 0.66)
	_mode = M_MONUMENT
	for court in courts:
		for i in court.size():
			var a := court[i]
			var b := court[(i + 1) % court.size()]
			_wall(a, b, _g - 0.6, _g + BRISTOL_ROOF, -_out(court, a, b), BRISTOL_WALL)
	_mode = M_STONE


## The lower service wing steps away from Karowa behind the ornate court block.
func _bristol_annex(ring: PackedVector2Array) -> void:
	_mode = M_STONE
	var top := _g + BRISTOL_ANNEX_TOP
	var rows: Array[float] = [_g + 1.92, _g + BRISTOL_SILL, _g + BRISTOL_SILL + 3.6, _g + BRISTOL_SILL + 7.2]
	# The last edge is shared by the tall block. Only the exposed walls need faces.
	for i in ring.size() - 1:
		var a := ring[i]
		var b := ring[i + 1]
		var out := _out(ring, a, b)
		_wall(a, b, _g - 0.6, top, out, BRISTOL_WALL)
		var length := kit_front(b, a)
		kit_panes(_spread(0.0, length, maxi(1, floori(length / 6.2))), rows, 1.44, 2.35, BRISTOL_GLASS)
	_cap(ring, top, BRISTOL_SLATE)


## Lay out the street bays symmetrically, keeping the first and last away from the corner returns.
func _bristol_front(from: Vector2, to: Vector2, krakowskie: bool) -> void:
	var length := kit_front(from, to)
	kit_face(0.0)
	var mid := length * 0.5
	var bays := floori(length / BRISTOL_BAY)
	if bays % 2 == 0:
		bays -= 1
	var first := mid - (bays - 1) * BRISTOL_BAY * 0.5
	var centres: Array[float] = []
	for bay in bays:
		centres.append(first + bay * BRISTOL_BAY)
	_bristol_gf(centres, mid if krakowskie else -10.0, krakowskie)
	_bristol_bays(centres)
	# The giant pairs frame every other bay from the mezzanine to the cornice.
	for bay in range(0, bays, 2):
		for side: float in [-1.0, 1.0]:
			kit_pilaster(centres[bay] + side * 1.53, _g + BRISTOL_MEZZ, _g + BRISTOL_CORNICE - 0.78, KP_TRIM, 0.6, 0.25)
	# The gallery spans five openings. Individual balconies match the width of their windows.
	kit_face(-0.045)
	kit_balcony(mid, _g + BRISTOL_SILL, 2.0 * BRISTOL_BAY + 0.79, Balcony.IRON, PAL_IRON, KP_TRIM, 1.05)
	for bay in range(0, bays, 2):
		kit_balcony(centres[bay], _g + BRISTOL_SILL + 7.2, 0.79, Balcony.IRON, PAL_IRON, KP_TRIM, 0.82)
	kit_face(0.0)
	if krakowskie:
		_bristol_gable(mid)
	_bristol_dormers(centres, mid if krakowskie else -10.0)


## Tall shop glazing and a mezzanine above it carry the storefront rhythm up to the giant order.
## Krakowskie's recessed panes use the warm-lit pavilion glass, as does the corner café.
func _bristol_gf(centres: Array[float], entrance: float, warm: bool, hw := 1.58) -> void:
	for u in centres:
		if absf(u - entrance) < BRISTOL_BAY * 0.5:
			continue
		kit_panes([u], [_g + 0.62], hw * 2.0, 4.06, PAL_IRON, 0.028)
		_mode = M_PAVILION if warm else M_GLASS
		_wall(_w(u - hw + 0.09, 0.08), _w(u + hw - 0.09, 0.08), _g + 0.72, _g + 4.58, _b, BRISTOL_GLASS)
	kit_panes(centres, [_g + 5.54], 1.4, 0.75, BRISTOL_GLASS)
	_mode = M_STONE
	if entrance >= 0.0:
		_bristol_entrance(entrance)


## The projecting doorway carries the two-post café canopy and the small gold neon board.
func _bristol_entrance(u: float) -> void:
	kit_face(0.7)
	_ubox(u - 2.18, u + 2.18, -0.05, 0.7, _g - 0.2, _g + 5.0, BRISTOL_SHADE)
	kit_door(u, _g + 0.12, 3.84, 1.56, KP_TRIM, PAL_IRON)
	_mode = M_PAVILION
	_wall(_w(u - 1.46, 0.78), _w(u + 1.46, 0.78), _g + 0.22, _g + 3.87, _b, BRISTOL_GLASS)
	_mode = M_STONE
	_lbox(u, 1.34, 2.42, 1.42, _g + 4.18, _g + 4.42, PAL_IRON)
	for side: float in [-1.0, 1.0]:
		kit_column(u + side * 2.12, 2.51, _g - 0.18, _g + 4.18, PAL_IRON, 0.10)
	_lbox(u, 0.74, 1.83, 0.08, _g + 4.46, _g + 5.02, Color("#2a2420"))
	# Batch the neon font's contiguous pixels into short runs on the board, in the site mesh.
	var word := "BRISTOL"
	_mode = M_LAMP
	var pitch := 0.065
	var left := u - Neon.word_width(word) * pitch * 0.5
	for ch in word:
		var rows: Array = Neon.FONT[ch]
		for row in rows.size():
			var line: String = rows[row]
			var start := -1
			for x in line.length() + 1:
				if x < line.length() and line[x] == "#":
					if start < 0:
						start = x
				elif start >= 0:
					var y := _g + 4.52 + (rows.size() - 1 - row) * pitch
					_wall(_w(left + start * pitch, 0.83), _w(left + x * pitch, 0.83), y, y + pitch, _b, Color("#ffd173"))
					start = -1
		left += (String(rows[0]).length() + 1) * pitch
	_mode = M_STONE
	kit_face(0.0)


## The four 3.6 m storeys have 1.4 m by 2.4 m panes and the first storey gets pedimented heads.
## Small attic panes occupy the tall frieze below the main cornice.
func _bristol_bays(centres: Array[float]) -> void:
	for storey in 4:
		var y := _g + BRISTOL_SILL + 3.6 * storey
		var style := Win.PEDIMENT if storey == 0 else Win.SILL_HEAD
		for u in centres:
			kit_window(u, y, 2.4, style, KP_TRIM, BRISTOL_GLASS)
	kit_panes(centres, [_g + 22.82], 0.83, 1.02, BRISTOL_GLASS)
	kit_ledge(centres[0] - 1.8, centres[-1] + 1.8, _g + 22.47, 0.16, KP_TRIM, 0.13)


## The three-bay segmental crown, its pale arch rim and relief cartouche above the blank frieze.
func _bristol_gable(mid: float) -> void:
	var half_width := 1.5 * BRISTOL_BAY
	var rise := 3.5
	var radius := (half_width * half_width + rise * rise) / (2.0 * rise)
	var angle := asin(half_width / radius)
	var base := _g + BRISTOL_CORNICE
	var front := Vector3(_b.x, 0.0, _b.y)
	var at := Vector3(_o.x, 0.0, _o.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	var centre := at + along * mid + Vector3.UP * base
	var face := centre + front * 0.43
	var back := front * -2.5
	var rim := Vector3.UP * 0.24
	var prev := face - along * half_width
	var uv := Vector2(-1, -1)
	for k in range(1, 7):
		var theta := lerpf(-angle, angle, k / 6.0)
		var next := face + along * (radius * sin(theta)) + Vector3.UP * (radius * (cos(theta) - cos(angle)))
		_tri(face, prev, next, front, BRISTOL_WALL, uv, uv, uv, -1.0)
		_tri(face + back, prev + back + rim, next + back + rim, -front, BRISTOL_WALL, uv, uv, uv, -1.0)
		_quad(prev, next, next + rim, prev + rim, front, KP_TRIM)
		var slope := (next - prev).cross(back).normalized()
		_quad(prev + rim, next + rim, next + back + rim, prev + back + rim, slope, BRISTOL_SLATE)
		prev = next
	kit_ledge(mid - half_width, mid + half_width, _g + 24.08, 0.5, KP_TRIM, 0.21)
	var seal := face + front * 0.04 + Vector3.UP * 1.38
	_disc(seal, front, 0.84, 10, KP_TRIM)
	_disc(seal + front * 0.03, front, 0.63, 10, BRISTOL_SHADE)
	_disc(seal + front * 0.06, front, 0.39, 4, KP_TRIM)


## The steep lower zinc pitch breaks at a 30 cm curb into the shallower roof above the court.
func _bristol_mansard(ring: PackedVector2Array, courts: Array[PackedVector2Array]) -> void:
	var curb := _inset_ring(ring, BRISTOL_MANSARD_INSET)
	var top := _inset_ring(ring, 3.65)
	var flood := _flood
	_flood = false
	_slope(ring, ring, _g + BRISTOL_CORNICE, curb, _g + 28.3, BRISTOL_ZINC)
	_prism(curb, _g + 28.3, _g + 28.6, BRISTOL_ZINC.lightened(0.13), Color(0, 0, 0, 0), M_STONE)
	var upper_zinc := BRISTOL_ZINC.lightened(0.21)
	_slope(ring, curb, _g + 28.6, top, _g + BRISTOL_ROOF, upper_zinc)
	_cap_holes(top, courts, _g + BRISTOL_ROOF, upper_zinc)
	_flood = flood


## Hipped zinc dormers take every other street bay, with larger round heads at the terminals.
## The three central Krakowskie bays are taken by the gable.
func _bristol_dormers(centres: Array[float], gable: float) -> void:
	var flood := _flood
	_flood = false
	var y := _g + 26.03
	var v := -0.48
	var depth := 2.5
	var body := BRISTOL_ZINC.darkened(0.08)
	kit_face(v)
	for bay in range(0, centres.size(), 2):
		var u := centres[bay]
		if absf(u - gable) < 1.5 * BRISTOL_BAY - 0.05:
			continue
		var large := bay == 0 or bay == centres.size() - 1
		var hw := 1.09 if large else 0.85
		var top := y + (2.18 if large else 1.96)
		var box := _rect(u, v - depth * 0.5, hw, depth * 0.5)
		# The back of each dormer is inside the mansard. Draw the front and cheeks.
		for i in range(1, box.size()):
			var a := box[i]
			var b := box[(i + 1) % box.size()]
			_wall(a, b, y - 0.53, top, _out(box, a, b), body)
		_pyramid(_rect(u, v - depth * 0.5, hw + 0.11, depth * 0.5 + 0.09),
				top, top + 0.65, BRISTOL_ZINC.darkened(0.14))
		if large:
			kit_round_window(_w(u, v), _a, _b, y + 0.18, y + 1.19, 0.66, BRISTOL_ZINC.lightened(0.2), BRISTOL_GLASS)
		else:
			kit_panes([u], [y + 0.19], 1.22, 1.45, BRISTOL_GLASS)
	kit_face(0.0)
	_flood = flood


## The 12-sided drum rises through the roof. Below it, the mapped curved frontage carries the
## same shop, sill and storey bands as the streets, so the tower reads as part of the building.
func _bristol_drum(ring: PackedVector2Array) -> void:
	var none := Color(0, 0, 0, 0)
	var drum := _circle(BRISTOL_TOWER, 3.4, 12)
	_prism(drum, _g + BRISTOL_CORNICE, _g + BRISTOL_DRUM_TOP, BRISTOL_WALL, none, M_STONE)
	for k in 8:
		var at := BRISTOL_TOWER + Vector2.from_angle(TAU * (k + 0.5) / 8.0) * 3.18
		var out := (at - BRISTOL_TOWER).normalized()
		kit_front(at, at + Vector2(out.y, -out.x))
		kit_pilaster(0.0, _g + BRISTOL_CORNICE, _g + BRISTOL_DRUM_TOP - 0.04, KP_TRIM, 0.6, 0.49)
	var sills: Array[float] = []
	for storey in 4:
		sills.append(_g + BRISTOL_SILL + 3.6 * storey)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(BRISTOL_TOWER) > 5.3 or b.distance_to(BRISTOL_TOWER) > 5.3:
			continue
		var length := kit_front(b, a)
		var mid := length * 0.5
		var shops: Array[float] = [mid]
		_bristol_gf(shops, -10.0, true, minf(1.58, mid - 0.2))
		kit_panes(shops, sills, 1.1, 2.4, BRISTOL_GLASS)
		for y: float in [6.46, 13.85, 21.05]:
			kit_ledge(0.12, length - 0.12, _g + y, 0.15, KP_TRIM, 0.16)


## The v1 belvedere keeps the oversailing ring, eight columns, blue core, shallow cap and finial.
func _bristol_belvedere() -> void:
	var c := BRISTOL_TOWER
	var top := _g + BRISTOL_DRUM_TOP
	var none := Color(0, 0, 0, 0)
	_prism(_circle(c, 3.9, 12), top, top + 0.5, KP_TRIM, KP_TRIM, M_STONE, M_STONE)
	_prism(_circle(c, 3.6, 12), top + 0.5, top + 1.3, BRISTOL_WALL, BRISTOL_WALL, M_STONE)
	var core := Color("#4a7ad8").darkened(0.24)  # Keep the core in shade by day.
	_prism(_circle(c, 2.6, 8), top + 0.5, top + 4.0, core, none, M_LAMP)
	kit_front(c, c + Vector2.RIGHT)
	for k in 8:
		var p := Vector2.from_angle(TAU * k / 8.0) * 3.0
		kit_column(p.x, p.y, top + 1.3, top + 4.0, KP_TRIM, 0.2)
	_prism(_circle(c, 3.5, 12), top + 4.0, top + 4.6, KP_TRIM, KP_TRIM, M_STONE, M_STONE)
	_frustum(_circle(c, 3.3, 12), top + 4.6, _circle(c, 2.0, 12), top + 5.6, BRISTOL_WALL)
	_frustum(_circle(c, 2.0, 12), top + 5.6, _circle(c, 0.5, 12), top + 6.2, BRISTOL_WALL, BRISTOL_WALL)
	_prism(_circle(c, 0.12, 4), top + 6.2, top + 7.4, Color("#c9a24a"), Color("#c9a24a"), M_STONE, M_STONE)

## Rynek Mariensztacki (BACKLOG M2): the 1949 estate's square. Its six houses on the south side
## (Mariensztat 19 to 25) each carry a relief panel on the street face (a framed terracotta
## field, a pale sun and two standing figures), the "socialist-realist" touch the estate is
## known for; the square's fountain ring stays the map's. A placeholder composition: the real
## panels' subjects and positions wait for the Mac's photos (QUESTIONS). The card is here.
## The panels' centres and the face's z (from each house's outline), the face looks north.
const MARIENSZTAT_PANELS := [
	Vector2(-522.2, -1334.4), Vector2(-506.9, -1333.9), Vector2(-494.8, -1334.05),
	Vector2(-482.8, -1334.15), Vector2(-470.9, -1334.3), Vector2(-457.3, -1334.55),
]
const MZ_FIELD := Color("#b0634a")
const MZ_FRAME := Color("#efe6d2")


func _find_mariensztat() -> void:
	var zones: Array = []
	_a = Vector2(-1.0, 0.0)
	_b = Vector2(0.0, -1.0)
	for p: Vector2 in MARIENSZTAT_PANELS:
		_o = p
		zones.append(_rect(0.0, 0.5, 2.4, 1.0))
	_add_site("mariensztat", zones)


func _build_mariensztat(_site: Dictionary) -> void:
	_a = Vector2(-1.0, 0.0)
	_b = Vector2(0.0, -1.0)
	_mode = M_STONE
	for p: Vector2 in MARIENSZTAT_PANELS:
		_o = p
		_g = map.terrain_height(p.x, p.y)
		var g := _g
		_lbox(0.0, 0.0, 2.3, 0.1, g - 0.3, g + 0.9, MZ_FRAME.darkened(0.25), M_STONE, MZ_FRAME.darkened(0.2))
		for s: float in [-1.0, 1.0]:  # a pilaster each side, from the plinth up to the panel
			_lbox(s * 1.95, 0.0, 0.1, 0.08, g + 0.9, g + 5.5, MZ_FRAME, M_STONE, MZ_FRAME)
		_lbox(0.0, 0.05, 2.0, 0.1, g + 5.5, g + 9.0, MZ_FRAME, M_STONE, MZ_FRAME)
		_lbox(0.0, 0.08, 1.7, 0.1, g + 5.8, g + 8.7, MZ_FIELD, M_STONE, MZ_FIELD)
		for s: float in [-1.0, 1.0]:  # a standing figure either side of the sun
			_lbox(s * 1.1, 0.12, 0.28, 0.12, g + 5.8, g + 7.3, MZ_FRAME, M_STONE, MZ_FRAME)
			_lbox(s * 1.1, 0.12, 0.18, 0.12, g + 7.3, g + 7.8, MZ_FRAME, M_STONE, MZ_FRAME)
		var c := _w(0.0, 0.23)
		_disc(Vector3(c.x, g + 7.8, c.y), Vector3(_b.x, 0.0, _b.y), 0.7, 8, MZ_FRAME)


## Bolesław Prus's statue (Anna Kamieńska-Łapińska, 1977) on Twardowski Square: 3.6 m of bronze,
## an old man standing slightly bent in a long coat, hands and cane behind his back, on a low
## granite base. K6; the facing (towards the street) is an estimate. Spec prus.md.
func _build_prus(_site: Dictionary) -> void:
	_o = PRUS
	_a = STREET_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(PRUS.x, PRUS.y)
	var g := _g
	_mode = M_STONE
	_lbox(0.0, 0.0, 1.5, 1.5, g - 0.3, g + 0.35, KP_GRANITE, M_STONE, KP_GRANITE.lightened(0.06))
	_lbox(0.0, 0.0, 1.2, 1.2, g + 0.35, g + 0.6, KP_GRANITE.lightened(0.05), M_STONE, KP_GRANITE.lightened(0.1))
	var c := _w(0.0, 0.0)
	var top := g + 0.6
	_frustum(_circle(c, 0.5, 8), top, _circle(c, 0.42, 8), top + 1.6, KP_BRONZE)  # the long coat
	_frustum(_circle(c, 0.42, 8), top + 1.6, _circle(c, 0.3, 8), top + 2.4, KP_BRONZE)  # the shoulders
	_frustum(_circle(c, 0.3, 8), top + 2.4, _circle(c, 0.14, 8), top + 2.6, KP_BRONZE)  # the neck
	_prism(_circle(_w(0.1, 0.0), 0.2, 8), top + 2.6, top + 3.0, KP_BRONZE, KP_BRONZE, M_STONE, M_STONE)
	_lbox(-0.45, 0.0, 0.1, 0.12, top + 0.1, top + 1.5, KP_BRONZE, M_STONE, KP_BRONZE)  # the cane behind
	_collide(_rect(0.0, 0.0, 1.5, 1.5))


## Cardinal Stefan Wyszyński's statue (Andrzej Renes, 1987) before the Visitationists' church:
## the Primate seated, bronze, on a granite pedestal with a wide slab for candles and flowers.
## K6; the facing (west, to the street) is an estimate. Spec wyszynski.md.
func _build_wyszynski(_site: Dictionary) -> void:
	_o = WYSZYNSKI
	_a = STREET_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(WYSZYNSKI.x, WYSZYNSKI.y)
	var g := _g
	_mode = M_STONE
	var robe := Color("#5e5c4c")
	for k in 2:  # two steps, the pedestal, the slab
		_lbox(0.0, 0.0, 3.2 - 0.6 * k, 3.2 - 0.6 * k, g - 0.3 + 0.2 * k, g + 0.2 * (k + 1), KP_GRANITE, M_STONE,
				KP_GRANITE.lightened(0.05))
	_lbox(0.0, 0.0, 1.9, 1.9, g + 0.4, g + 1.9, KP_GRANITE.lightened(0.06), M_STONE, KP_GRANITE.lightened(0.1))
	_lbox(0.0, 0.2, 2.6, 2.2, g + 1.9, g + 2.2, KP_GRANITE.lightened(0.04), M_STONE, KP_GRANITE.lightened(0.1))
	var top := g + 2.2
	_lbox(-0.2, 0.0, 0.5, 1.1, top, top + 1.6, robe, M_STONE, robe)  # the throne's back
	_lbox(0.2, 0.0, 1.0, 1.1, top, top + 0.8, robe, M_STONE, robe)  # the seat and robe
	_lbox(0.55, 0.0, 0.5, 0.9, top + 0.0, top + 0.5, robe, M_STONE, robe)  # the hem on the knees
	var c := _w(0.0, 0.0)
	_frustum(_circle(c, 0.5, 8), top + 0.8, _circle(c, 0.38, 8), top + 1.7, robe)  # chest
	_prism(_circle(_w(0.1, 0.0), 0.17, 8), top + 1.7, top + 2.1, robe, robe, M_STONE, M_STONE)  # head
	_lbox(0.45, 0.3, 0.4, 0.14, top + 1.2, top + 1.3, robe, M_STONE, robe)  # the hand at the chin
	_collide(_rect(0.0, 0.0, 3.2, 3.2))


# --- Old Town hotels -----------------------------------------------------------------------

## The Old Town hotels (F, 2026-11-01: "what about hotels in old town?"). OpenStreetMap maps
## none of them as a building (they are rooms in tenements), so each hotel is a **front** put on
## the street-facing facade of the tenement nearest a published spot: a portal (two pilasters,
## an architrave and a warm glass door), a flat canopy, a dark fascia board with its name in
## neon (HOTEL over the name), two flag arms and two lanterns. The house itself stays the map's
## (the zone is the strip in front of the facade, so nothing is dropped). Names are parodies:
## Castle Inn becomes KASZTEL INN, Hotel Bellotto (the painter's real surname) CANALETTO, an
## aparthotel on the Market Square STARÓWKA. The spots are estimates (no photo is reachable from
## the cloud): the Mac look check waits in QUESTIONS. Each entry: key, "o" the middle of the
## facade edge (found offline: the tenement within 45 m of the published spot, its edge nearest
## a street, from centrum.json; constants, so a streamed sector needs no building data), "out"
## the facade's outward normal, the name, the board and canopy colours, the tube colour and the
## flag's stripes from the facade out.
const HOTELS := [
	{"key": "hotel_kasztel", "o": Vector2(-705.6, -1580.7), "out": Vector2(-0.732186, 0.681105),
			"word": "KASZTEL INN", "board": "#1f2a44", "canopy": "#2b3350", "tube": Color(1.0, 0.82, 0.4),
			"flag": ["#f2efe8", "#d6283a"]},
	{"key": "hotel_canaletto", "o": Vector2(-860.7, -1774.25), "out": Vector2(-0.765613, 0.643301),
			"word": "CANALETTO", "board": "#5a1f26", "canopy": "#3b2326", "tube": Color(1.0, 0.9, 0.62),
			"flag": ["#2f8a4a", "#f2efe8", "#d6283a"]},
	{"key": "hotel_starowka", "o": Vector2(-779.85, -1769.15), "out": Vector2(-0.755688, 0.654932),
			"word": "STARÓWKA", "board": "#27443a", "canopy": "#233a32", "tube": Color(1.0, 0.7, 0.5),
			"flag": ["#f2efe8", "#d6283a"]},
]
const HOTEL_TRIM := Color("#e6dcc8")


func _find_hotels() -> void:
	var polonia := _landmark("Hotel Polonia Palace")
	if polonia.size() >= 3:
		_add_site("polonia", [polonia])
		if not sites.is_empty() and sites[-1]["key"] == "polonia":
			sites[-1]["ring"] = _simplify(polonia, 0.7)
	var sobieski := _landmark("Radisson Blu Sobieski")
	if sobieski.size() >= 3:
		_add_site("sobieski", [sobieski])
		if not sites.is_empty() and sites[-1]["key"] == "sobieski":
			sites[-1]["ring"] = _simplify(sobieski, 1.2)
	for h: Dictionary in HOTELS:
		_o = h["o"]
		_b = h["out"]
		_a = Vector2(-_b.y, _b.x)
		# The strip in front of the facade, 6 m wide: the house behind is not touched.
		_add_site(h["key"], [_rect(0.0, 0.95, 3.0, 0.95)])


## One hotel front in the frame `_find_hotels` set: u along the facade, v out of it.
func _build_hotel(site: Dictionary) -> void:
	var spec: Dictionary = {}
	for h: Dictionary in HOTELS:
		if h["key"] == site["key"]:
			spec = h
	if spec.is_empty():
		return
	_o = spec["o"]
	_b = spec["out"]
	_a = Vector2(-_b.y, _b.x)
	_g = map.terrain_height(_o.x, _o.y)
	var g := _g
	var board := Color(spec["board"])
	var canopy := Color(spec["canopy"])
	_mode = M_STONE
	# The portal: two pilasters and the architrave, 0.4 m into the facade line and out of it, so
	# a LoD2 wall a little off OSM's edge still meets them.
	for sd: float in [-1.0, 1.0]:
		_lbox(sd * 1.5, 0.0, 0.3, 0.4, g - 0.2, g + 3.4, HOTEL_TRIM, M_STONE, HOTEL_TRIM)
	_lbox(0.0, 0.0, 1.8, 0.45, g + 3.0, g + 3.4, HOTEL_TRIM, M_STONE, HOTEL_TRIM)
	# The door: warm glass between the pilasters, lit from inside at night.
	_mode = M_PAVILION
	_wall(_w(-1.2, 0.3), _w(1.2, 0.3), g + 0.05, g + 3.0, _b, Color("#f3d9a8"))
	# The canopy over it, and the board above that.
	_mode = M_STONE
	_lbox(0.0, 0.7, 2.2, 0.6, g + 3.3, g + 3.55, canopy, M_STONE, canopy.lightened(0.1))
	_lbox(0.0, 0.0, 2.3, 0.3, g + 3.5, g + 5.7, board, M_STONE, board.lightened(0.08))
	# The flag arms at the board's ends, each with its stripes hanging in the plane of the arm.
	var stripes: Array = spec["flag"]
	for sd: float in [-1.0, 1.0]:
		_lbox(sd * 2.2, 0.6, 0.04, 0.6, g + 5.7, g + 5.8, HOTEL_TRIM.darkened(0.45), M_STONE)
		var w := 0.9 / stripes.size()
		for n in stripes.size():
			_lbox(sd * 2.2, 0.2 + w * (n + 0.5), 0.02, w * 0.5, g + 4.55, g + 5.75, Color(stripes[n]), M_STONE)
		# A lantern on the pilaster's outer face.
		_mode = M_LAMP
		_lbox(sd * 1.9, 0.3, 0.12, 0.12, g + 2.5, g + 2.9, HOTEL_LAMP, M_LAMP)
		_mode = M_STONE
	# The name: HOTEL over it, in neon on the board's face (map_builder's _build_landmark_signs).
	var word: String = spec["word"]
	var o3 := Vector3(_b.x, 0.0, _b.y)
	var k := minf(0.34, 4.2 / Neon.length_of(word))
	var face := _w(0.0, 0.3 - 0.4 + 0.03)
	signs.append(["HOTEL", Vector3(face.x, g + 4.95, face.y), o3, 0.25, Color(1.0, 0.45, 0.45)])
	signs.append([word, Vector3(face.x, g + 3.85, face.y), o3, k, spec["tube"]])
	_collide(_rect(0.0, 0.0, 2.0, 0.4))
	# Tapping the house's front (12 m wide, 7 m deep behind the facade, 2 m out) opens the card.
	var pick := _rect(0.0, -2.5, 6.0, 4.5)
	var cell: float = map.ROOF_CELL
	var box := _box_of([pick])
	var i0 := maxi(floori((box.position.x - map._roof_x0) / cell), 0)
	var i1 := mini(floori((box.end.x - map._roof_x0) / cell), map._roof_nx - 1)
	var j0 := maxi(floori((box.position.y - map._roof_z0) / cell), 0)
	var j1 := mini(floori((box.end.y - map._roof_z0) / cell), map._roof_nz - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var q := Vector2(map._roof_x0 + (i + 0.5) * cell, map._roof_z0 + (j + 0.5) * cell)
			if Geometry2D.is_point_in_polygon(q, pick):
				_pick.encode_u16((j * map._roof_nx + i) * 2, _id)


## --- The palace hotels (F, 2026-11-01: "model the Bristol and the other hotels properly") ------
## One builder for the two turn-of-the-century grand hotels, from their OSM outlines (no photos):
## a rusticated plinth under a balcony band, string courses, a stepped cornice and a slate
## mansard with a dormer every 4.4 m on the public fronts, and on the longest public front a
## forward bay with a canopied lit door, a gilded name board and a pediment. `whole` builds the
## mass too (Polonia Palace; the OSM outline is a low shed there), otherwise the mass is the
## kept skin's (Bristol). `party` is a neighbour's outline (a shared wall carries no trim).
## Specs docs/landmarks/specs/bristol.md and polonia.md.
const POLONIA_H := 25.5


func _palace_hotel(ring: PackedVector2Array, g: float, h: float, spec: Dictionary, party: PackedVector2Array) -> void:
	_g = g
	var none := Color(0, 0, 0, 0)
	var wall: Color = spec["wall"]
	var base: Color = spec["base"]
	var trim: Color = spec["trim"]
	var slate: Color = spec["slate"]
	var n := ring.size()
	var shared := PackedVector2Array()
	if party.size() >= 3:
		var grown := Geometry2D.offset_polygon(party, 0.8, Geometry2D.JOIN_MITER)
		if not grown.is_empty():
			shared = grown[0]
	var edges: Array[Dictionary] = []  # the public edges: a, b, length, out
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var out := _out(ring, a, b)
		var mid := (a + b) * 0.5
		if shared.size() >= 3 and Geometry2D.is_point_in_polygon(mid + out * 0.1, shared):
			continue
		edges.append({"a": a, "b": b, "len": a.distance_to(b), "out": out})
	_mode = M_STONE
	if spec["whole"]:
		for k in 5:  # the rusticated courses, each with its light edge
			var y0 := g - 0.6 + 6.0 * k / 5.0
			var y1 := g - 0.6 + 6.0 * (k + 1) / 5.0
			_prism(ring, y0, y1, base.darkened(0.12 if k == 0 else (0.0 if k % 2 == 1 else 0.05)), none, M_STONE)
		_bays(ring, 0.8, 4.6, 4.2, 1.9, spec["glass"], shared)
		_prism(ring, g + 5.4, g + h, wall, none, M_MONUMENT)
	else:
		var plinth := _inset_ring(ring, -0.25)
		for k in 4:
			_prism(plinth, g - 0.6 + 6.0 * k / 4.0, g - 0.6 + 6.0 * (k + 1) / 4.0,
					base.darkened(0.1 if k == 0 else (0.0 if k % 2 == 1 else 0.05)), none, M_STONE)
		_bays(ring, 0.9, 4.6, 4.2, 1.9, spec["glass"], shared)
	_prism(_inset_ring(ring, -0.45), g + 5.4, g + 5.85, trim, trim.darkened(0.06), M_STONE, M_STONE)  # the balcony band
	_prism(_inset_ring(ring, -0.2), g + h - 6.4, g + h - 6.05, trim, none, M_STONE)  # under the top floor
	_prism(_inset_ring(ring, -0.35), g + h - 2.0, g + h - 1.2, trim, none, M_STONE)  # the cornice's frieze
	_prism(_inset_ring(ring, -0.8), g + h - 1.2, g + h - 0.5, trim, trim.darkened(0.08), M_STONE, M_STONE)  # its ledge
	_prism(_inset_ring(ring, -0.3), g + h - 0.5, g + h + 0.35, trim, none, M_STONE)  # the parapet's plinth
	if spec.has("balcony_rows"):
		# Polonia's long balconies (F's photos 2, 4): a slab 0.6 m out with a dark iron railing.
		for yb: float in spec["balcony_rows"]:
			_prism(_inset_ring(ring, -0.6), g + yb, g + yb + 0.25, trim, trim.darkened(0.05), M_STONE, M_STONE)
			_prism(_inset_ring(ring, -0.58), g + yb + 0.25, g + yb + 0.85, Color("#5a5450"), Color(0, 0, 0, 0), M_STONE)
	# The mansard: slate, pitched in from the parapet to a flat top (`mansard_h` tall; Polonia's
	# is a storey and a half, steep, F's photos).
	var mh: float = spec.get("mansard_h", 3.25)
	var m0 := _inset_ring(ring, 0.9)
	var m1 := _inset_ring(ring, 2.8)
	_mode = M_STONE
	_slope(ring, m0, g + h + 0.35, m1, g + h + 0.35 + mh, slate)
	_cap(m1, g + h + 0.35 + mh, slate.lightened(0.06))
	# Dormers, one every 4.4 m on each public front, each in its edge's frame (u along, v out).
	var avoid: Vector2 = spec.get("avoid", Vector2(INF, INF))
	var avoid_r: float = spec.get("avoid_r", 0.0)
	var street_at: Vector2 = spec.get("street_at", Vector2.ZERO)  # when given, the front is within 30 m of it
	var front := -1
	var front_len := 0.0
	for k in edges.size():
		var e: Dictionary = edges[k]
		var el: float = e["len"]
		if el > front_len and (not spec.has("street_at") or ((e["a"] + e["b"]) * 0.5).distance_to(street_at) < 30.0):
			front_len = el
			front = k
		if el < 9.0:
			continue
		_o = e["a"]
		_b = e["out"]
		_a = (e["b"] - e["a"]) / el
		var cnt := floori((el - 2.0) / 4.4)
		var u0 := (el - (cnt - 1) * 4.4) * 0.5
		for j in cnt:
			var u := u0 + j * 4.4
			if _w(u, 0.0).distance_to(avoid) < avoid_r:
				continue
			var y := g + h + 0.35
			_mode = M_STONE
			var dh := 1.7 if mh < 4.0 else 2.4   # Polonia's dormers are a full storey (photo 4)
			_lbox(u, -1.7, 0.55, 0.6, y + 0.3, y + 0.3 + dh, wall, M_STONE, wall)
			_hip(u, -1.7, 0.7, 0.75, y + 0.3 + dh, 0.8, slate.lightened(0.1))
			_mode = M_GLASS
			_wall(_w(u - 0.32, -1.07), _w(u + 0.32, -1.07), y + 0.65, y + dh, e["out"], spec["glass"])
	if front < 0 or front_len < 18.0:
		return
	# The forward bay on the longest public front.
	var fe: Dictionary = edges[front]
	_o = (fe["a"] + fe["b"]) * 0.5
	_b = fe["out"]
	_a = (fe["b"] - fe["a"]) / front_len
	var board: Color = spec["board"]
	var canopy: Color = spec["canopy"]
	_mode = M_STONE
	_lbox(0.0, 0.5, 5.0, 0.5, g - 0.6, g + 5.4, base.darkened(0.04), M_STONE, base)
	_lbox(0.0, 0.45, 5.0, 0.45, g + 5.4, g + h - 1.9, wall, M_MONUMENT, wall)
	for sd: float in [-1.0, 1.0]:
		_lbox(sd * 4.8, 0.95, 0.28, 0.12, g + 5.4, g + h - 1.9, trim, M_STONE, trim)
		_lbox(sd * 2.1, 1.0, 0.22, 0.1, g - 0.2, g + 4.0, trim, M_STONE, trim)  # the door's surround
	_lbox(0.0, 1.0, 2.3, 0.1, g + 3.9, g + 4.2, trim, M_STONE, trim)
	_lbox(0.0, 0.5, 5.3, 0.55, g + h - 1.9, g + h + 0.6, trim, M_STONE, trim.darkened(0.06))
	_mode = M_PAVILION
	_wall(_w(-1.8, 1.04), _w(1.8, 1.04), g + 0.05, g + 3.9, _b, Color("#f3d9a8"))
	_mode = M_STONE
	_lbox(0.0, 2.0, 3.7, 1.1, g + 4.3, g + 4.55, canopy, M_STONE, canopy.lightened(0.12))
	for sd: float in [-1.0, 1.0]:  # the canopy's two posts
		_column(sd * 3.4, 2.9, 0.12, g - 0.2, g + 4.3, trim.darkened(0.3))
		_mode = M_LAMP
		_lbox(sd * 2.5, 1.16, 0.1, 0.1, g + 2.6, g + 3.0, HOTEL_LAMP, M_LAMP)
		_mode = M_STONE
	_lbox(0.0, 1.06, 3.2, 0.05, g + 4.6, g + 5.3, board, M_STONE, board.lightened(0.08))
	var word: String = spec["name"]
	var face := _w(0.0, 1.13)
	signs.append([word, Vector3(face.x, g + 4.78, face.y), Vector3(_b.x, 0.0, _b.y),
			minf(0.2, float(spec["name_w"]) / Neon.length_of(word)), spec["tube"]])
	if spec.has("pediment_w"):
		_wide_pediment(fe, g, h, float(spec["pediment_w"]), wall, trim, slate, spec)
		return
	# The pediment, in a frame turned to face out of the bay.
	_a = fe["out"]
	_b = Vector2(-_a.y, _a.x)
	_o = (fe["a"] + fe["b"]) * 0.5
	_mode = M_STONE
	_lbox(0.0, 0.0, 0.6, 3.6, g + h + 0.6, g + h + 2.4, wall, M_STONE, trim)
	_gable(0.62, -0.5, 0.0, 3.7, g + h + 2.4, 1.9, wall, slate.lightened(0.05))


## Polonia's crown over the entrance (F's photos 1, 3, 4): the middle five bays rise through the
## mansard as a wall `w` m either side of the bay's centre to a wide low pediment with an oval
## window in its tympanum, and the hotel's name in gold letters on the frieze under it.
func _wide_pediment(fe: Dictionary, g: float, h: float, w: float, wall: Color, trim: Color, slate: Color, spec: Dictionary) -> void:
	_o = (fe["a"] + fe["b"]) * 0.5
	_b = fe["out"]
	_a = (fe["b"] - fe["a"]) / float(fe["len"])
	var y0 := g + h + 0.35
	var yt := y0 + 0.3
	_mode = M_STONE
	_lbox(0.0, -0.8, w + 0.3, 1.85, y0 - 0.4, yt + 0.2, trim, M_STONE, trim)   # the cornice under the gable
	# The gable's two raking cornices and its face, in a frame turned to face out of the front.
	var mid: Vector2 = (fe["a"] + fe["b"]) * 0.5
	_a = fe["out"]
	_b = Vector2(-_a.y, _a.x)
	_o = mid
	_gable(1.0, -2.6, 0.0, w + 0.3, yt + 0.2, 3.8, wall, slate.lightened(0.05))
	# The oval window: a dark pane in a pale ring, on the gable's face.
	_o = mid
	_b = fe["out"]
	_a = (fe["b"] - fe["a"]) / float(fe["len"])
	var n3 := Vector3(_b.x, 0.0, _b.y)
	var oc := _w(0.0, 1.04)
	_mode = M_STONE
	_disc(Vector3(oc.x, yt + 1.7, oc.y), n3, 1.2, 12, trim.lightened(0.05))
	var og := _w(0.0, 1.08)
	_mode = M_GLASS
	_disc(Vector3(og.x, yt + 1.7, og.y), n3, 0.85, 12, spec["glass"])
	_mode = M_STONE
	var word: String = spec.get("name_high", "")
	if word != "":
		var at := _w(0.0, 0.96)
		signs.append([word, Vector3(at.x, g + h - 3.4, at.y), Vector3(_b.x, 0.0, _b.y),
				minf(0.24, w * 1.5 / Neon.length_of(word)), spec["tube"]])


## Hotel Polonia Palace (1913), Al. Jerozolimskie 45: the one grand hotel that came through the
## Uprising standing. Built whole (the OSM outline is a low shed) from the outline's `ring`.
func _build_polonia(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	var party := _landmark("Hotel Metropol")
	# F's photos (2026-11-08): warm cream stone, a pale ground floor of tall shop windows, long
	# balconies on the first and fourth floors, a steep grey-blue zinc mansard a storey and a half
	# high with a dormer at every bay, and the middle bays' wide pediment with the oval window and
	# the gold name on the frieze (spec docs/landmarks/specs/polonia.md).
	_palace_hotel(ring, _ground_under(ring), POLONIA_H, {
			"wall": Color("#e2d0aa"), "base": Color("#d3c19c"), "trim": Color("#efe5cf"), "slate": Color("#626b72"),
			"glass": Color("#353a40"), "name": "POLONIA PALACE", "name_w": 6.6, "board": Color("#3a1f24"),
			"tube": Color(1.0, 0.85, 0.5), "whole": true, "canopy": Color("#6b2a2f"),
			"mansard_h": 5.6, "pediment_w": 8.5, "name_high": "POLONIA PALACE HOTEL",
			"balcony_rows": [9.2, 20.4]}, party)
	_collide(ring)


# --- Plac Krasińskich: Pomnik Powstania Warszawskiego and Pałac Krasińskich --------------------

## The Warsaw Uprising Monument (Wincenty Kućma and Jacek Budyn, 1989; spec
## docs/landmarks/specs/pomnik_powstania.md, from the Mac's Commons photos and GUGiK ortho,
## 2026-11-02). Two bronze groups at the Supreme Court's foot, 26 m apart: "Szturmujący" (north),
## insurgents running out of a broken brick wall under two huge tilted granite slabs, on a
## granite landing beside the wide steps up to the court's colonnade; "Przejście kanałami"
## (south, on the paved square's west edge), a priest and soldiers going down a sewer manhole.
## Frame: u along the court's wall (bearing 67, ENE), +v the groups' front (SSE, to the square).
## OpenStreetMap maps only the big group's outline (way 1327606552) and a nameless 4x5 m way for
## the small one, neither a building: the zone is a 0.2 m square in front of the landing, so the
## site drops nothing of the map.
const PP := Vector2(-1235.0, -1700.0)        # the big group's centre (the OSM outline's)
const PP_AXIS := Vector2(0.9205, -0.3907)    # u: bearing 67
const PP_LANDING := 0.6                      # the landing over the ground at PP
const PP_KANALY := Vector2(-1234.5, -1674.0) # the small group's centre (ortho)
const PP_KANALY_FWD := Vector2(0.766, 0.643) # the small group faces SE, bearing ~130
const PP_GRANITE := Color("#c5c7ba")
const PP_GRANITE_TOP := Color("#d6d8d3")
const PP_GRANITE_SHADE := Color("#9a9f9b")
const PP_BRONZE := Color("#3b3628")
const PP_BRONZE_DARK := Color("#2a261f")
const PP_STEPS := Color("#cfd0ca")
const PP_SETTS := Color("#8f8a8a")
const PP_MANHOLE := Color("#1f1d1a")
const PP_LAMP := Color("#ffb066")
## The ruin's brick wall in bronze, in pieces of broken height: [cu, hu, top over the landing].
const PP_WALL := [[-6.6, 0.9, 2.6], [-5.0, 0.8, 3.6], [-3.5, 0.8, 3.1], [3.3, 0.9, 3.8], [5.0, 0.8, 2.9], [6.6, 0.8, 2.2]]
## The "rubble city" between the slabs: vertical bronze blocks [cu, cv, hu, hv, top].
const PP_RUBBLE := [[-2.2, -0.9, 0.55, 0.7, 4.6], [-1.2, -1.2, 0.45, 0.6, 5.6], [-0.2, -0.8, 0.5, 0.75, 4.1],
		[0.8, -1.3, 0.45, 0.55, 5.2], [1.8, -0.9, 0.5, 0.7, 4.4]]
## The fighters running out of the wall: [cu, cv, heading u, heading v, pose] (0 running, 1 kneeling
## with a rifle, 2 running with a rifle raised).
const PP_FIGHTERS := [[-7.0, 0.9, -0.6, 0.8, 0], [-5.6, 1.6, -0.35, 0.94, 2], [-3.4, 1.2, -0.1, 1.0, 0],
		[-2.0, 2.3, 0.0, 1.0, 1], [-0.6, 1.3, 0.05, 1.0, 2], [0.9, 2.1, 0.15, 1.0, 0], [2.3, 1.1, 0.2, 0.98, 0],
		[3.9, 1.9, 0.3, 0.95, 2], [5.4, 1.1, 0.45, 0.9, 0], [6.8, 2.0, 0.6, 0.8, 1], [7.6, 0.8, 0.7, 0.7, 2]]


func _find_pomnik_powstania() -> void:
	# Only where the square is (the start-area-sized test maps have no Plac Krasińskich).
	if _landmark("Pałac Krasińskich").size() < 3:
		return
	var p := PP + Vector2(0.39, 0.92) * 6.5
	_add_site("pomnik_powstania", [PackedVector2Array([p, p + Vector2(0.2, 0), p + Vector2(0.2, 0.2), p + Vector2(0, 0.2)])])


func _build_pomnik_powstania(_site: Dictionary) -> void:
	_o = PP
	_a = PP_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(PP.x, PP.y)
	var land := _g + PP_LANDING
	var foot := minf(_g, minf(map.terrain_height(_w(-20.0, 6.0).x, _w(-20.0, 6.0).y),
			map.terrain_height(_w(0.0, 7.0).x, _w(0.0, 7.0).y))) - 0.6
	# the landing the big group stands on, level with the top of the court's steps
	_lbox(0.0, 0.0, 9.0, 3.4, foot, land, PP_GRANITE_SHADE, M_STONE, PP_GRANITE_TOP)
	# four treads down from its front edge to the square
	for k in 4:
		var top := land - 0.17 * (k + 1)
		_lbox(0.0, 3.4 + 0.45 * k + 0.225, 9.0, 0.225, foot, top, PP_STEPS.darkened(0.05), M_STONE, PP_STEPS)
	# the wide flight west of it, rising towards the colonnade (risers along u)
	for k in 8:
		var v0 := 4.0 - 1.5 * (k + 1)
		var top := land - 0.19 * (7 - k)
		_lbox(-18.0, v0 + 0.75, 9.0, 0.75, foot, top, PP_STEPS.darkened(0.05), M_STONE, PP_STEPS)
	_collide(_rect(-9.0, -0.5, 18.0, 5.6))
	# the broken brick wall in bronze, the gap in the middle where the fighters come out
	for wpc: Array in PP_WALL:
		_lbox(wpc[0], -1.6, wpc[1], 0.55, land, land + float(wpc[2]), PP_BRONZE_DARK, M_STONE, PP_BRONZE)
	for r: Array in PP_RUBBLE:
		_lbox(r[0], r[1], r[2], r[3], land, land + float(r[4]), PP_BRONZE_DARK, M_STONE, PP_BRONZE)
	# the two tilted slabs: the short high one leaning west, the long one east, broad faces to the square
	var up := Vector3(_a.x, 0.0, _a.y)
	var front := Vector3(_b.x, 0.0, _b.y)
	var bl := _w(-4.2, -1.4)
	_pp_slab(Vector3(bl.x, land + 1.0, bl.y), (-up * 0.5 + front * 0.18 + Vector3.UP).normalized(), front, 9.0, 4.8, 1.2)
	var br := _w(4.4, -1.5)
	_pp_slab(Vector3(br.x, land + 1.2, br.y), (up * 0.46 + front * 0.15 + Vector3.UP).normalized(), front, 10.5, 5.6, 1.3)
	# the insurgents
	for f: Array in PP_FIGHTERS:
		_pp_fighter(_w(f[0], f[1]), _a * float(f[2]) + _b * float(f[3]), land, 2.3, int(f[4]))
	# up-lights at the front edge, warm on the bronze at night
	for u: float in [-5.0, 0.0, 5.0]:
		var keep := _mode
		_mode = M_LAMP
		_prism(_rect(u, 3.1, 0.18, 0.12), land, land + 0.16, PP_LAMP, PP_LAMP, M_LAMP, M_LAMP)
		_mode = keep
	# "Przejście kanałami": the low stone block, the manhole at its front, the priest, three soldiers
	var c := PP_KANALY
	var fwd := PP_KANALY_FWD.normalized()
	var side := Vector2(-fwd.y, fwd.x)
	var gk: float = map.terrain_height(c.x, c.y)
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_o = c
	_a = fwd
	_b = side
	_g = gk
	_lbox(0.0, 0.0, 3.4, 4.6, gk - 0.4, gk + 0.06, PP_SETTS, M_STONE, PP_SETTS)
	_lbox(-0.6, 0.0, 0.8, 1.4, gk + 0.06, gk + 0.8, PP_GRANITE_SHADE, M_STONE, PP_GRANITE)
	_mode = M_STONE
	_prism(_circle(_w(1.1, 0.4), 0.45, 8), gk + 0.06, gk + 0.12, PP_MANHOLE, PP_MANHOLE, M_STONE, M_STONE)
	# the broken stepped slab lying in the bed in front, the "sewer cover" debris
	_lbox(2.4, -2.2, 1.2, 0.8, gk + 0.06, gk + 0.38, PP_BRONZE, M_STONE, PP_BRONZE.lightened(0.08))
	_lbox(2.0, -2.0, 0.7, 0.5, gk + 0.38, gk + 0.62, PP_BRONZE, M_STONE, PP_BRONZE.lightened(0.08))
	_pp_priest(_w(-0.6, -0.9), fwd, gk + 0.8)
	_pp_fighter(_w(-0.4, 0.8), fwd, gk + 0.8, 2.3, 3)
	_pp_fighter(_w(0.5, -0.2), (fwd + side * 0.4).normalized(), gk + 0.06, 2.3, 1)
	_pp_fighter(_w(1.1, 0.4), fwd, gk - 0.75, 2.3, 4)
	_collide(_rect(0.0, 0.0, 1.6, 1.7))
	_o = keep_o
	_a = keep_a
	_b = keep_b


## A tilted granite slab: from `base` along `up` for `length`, `width` across (in the plane of
## up and the world's up), `thick` along `face` (its broad face's normal, roughly).
func _pp_slab(base: Vector3, up: Vector3, face: Vector3, length: float, width: float, thick: float) -> void:
	var t := (face - up * face.dot(up)).normalized()
	var s := up.cross(t).normalized()
	var hw := s * width * 0.5
	var ht := t * thick * 0.5
	var top := base + up * length
	var keep := _mode
	_mode = M_STONE
	var c := [base - hw - ht, base + hw - ht, base + hw + ht, base - hw + ht]
	var d := [top - hw - ht, top + hw - ht, top + hw + ht, top - hw + ht]
	var cols := [PP_GRANITE_SHADE, PP_GRANITE, PP_GRANITE, PP_GRANITE]
	for k in 4:
		var a0: Vector3 = c[k]
		var a1: Vector3 = c[(k + 1) % 4]
		var mid := (a0 + a1) * 0.5 - base
		_quad(a0, a1, d[(k + 1) % 4], d[k], mid.normalized(), cols[k])
	_quad(d[0], d[1], d[2], d[3], up, PP_GRANITE_TOP)
	_quad(c[0], c[1], c[2], c[3], -up, PP_GRANITE_SHADE)
	_mode = keep


## One bronze insurgent at `at` heading `fwd`, standing on y, `h` tall. Poses: 0 running, 1
## kneeling with a rifle, 2 running with a rifle raised, 3 bending down over the manhole,
## 4 half in the manhole (only the chest and arms show).
func _pp_fighter(at: Vector2, fwd: Vector2, y: float, h: float, pose: int) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_o = at
	_a = fwd.normalized()
	_b = Vector2(-_a.y, _a.x)
	var k := h / 2.3
	var bz := PP_BRONZE
	var none := Color(0, 0, 0, 0)
	var p := func(u: float, v: float, yy: float) -> Vector3:
		var w := _w(u * k, v * k)
		return Vector3(w.x, y + yy * k, w.y)
	var hip: Vector3
	var sh: Vector3
	match pose:
		1:
			hip = p.call(0.0, 0.0, 0.62)
			sh = p.call(0.12, 0.0, 1.35)
			_beam(p.call(0.0, 0.16, 0.6), p.call(0.42, 0.16, 0.55), 0.2 * k, bz)    # thigh forward
			_beam(p.call(0.42, 0.16, 0.55), p.call(0.45, 0.16, 0.0), 0.18 * k, bz)  # shin down
			_beam(p.call(0.0, -0.16, 0.6), p.call(-0.1, -0.16, 0.08), 0.2 * k, bz)  # knee on the ground
			_beam(p.call(-0.1, -0.16, 0.08), p.call(-0.55, -0.16, 0.06), 0.16 * k, bz)
		3:
			hip = p.call(-0.2, 0.0, 1.0)
			sh = p.call(0.45, 0.0, 1.3)
			for sd: float in [1.0, -1.0]:
				_beam(p.call(-0.2, 0.15 * sd, 1.0), p.call(-0.25 + 0.15 * sd, 0.18 * sd, 0.0), 0.2 * k, bz)
		4:
			hip = p.call(0.0, 0.0, 0.5)
			sh = p.call(0.0, 0.0, 1.35)
		_:
			hip = p.call(0.1, 0.0, 1.02)
			sh = p.call(0.32, 0.0, 1.72)
			_beam(p.call(0.1, 0.14, 1.0), p.call(0.55, 0.15, 0.05), 0.2 * k, bz)    # front leg
			_beam(p.call(0.1, -0.14, 1.0), p.call(-0.45, -0.15, 0.18), 0.2 * k, bz) # back leg pushing off
			_beam(p.call(-0.45, -0.15, 0.18), p.call(-0.6, -0.15, 0.05), 0.14 * k, bz)
	# the quilted jacket: a thick torso from the hip to the shoulders
	_beam(hip, sh, 0.46 * k, bz)
	# the head and the helmet
	var head := sh + Vector3.UP * 0.2 * k + (sh - hip).normalized() * 0.05 * k
	var hp := Vector2(head.x, head.z)
	_mode = M_STONE
	_prism(_circle(hp, 0.11 * k, 6), head.y - 0.08 * k, head.y + 0.12 * k, bz.lightened(0.08), none, M_STONE)
	_prism(_circle(hp, 0.16 * k, 6), head.y + 0.08 * k, head.y + 0.2 * k, PP_BRONZE_DARK, PP_BRONZE_DARK, M_STONE, M_STONE)
	# the arms and what they hold
	var sl := sh + Vector3(_b.x, 0.0, _b.y) * 0.24 * k
	var sr := sh - Vector3(_b.x, 0.0, _b.y) * 0.24 * k
	var fw := Vector3(_a.x, 0.0, _a.y)
	match pose:
		1, 2:
			var butt := sh - Vector3(_b.x, 0.0, _b.y) * 0.08 * k + fw * 0.3 * k + Vector3.UP * (0.05 if pose == 1 else 0.25) * k
			var muzzle := butt + fw * 1.1 * k + Vector3.UP * (0.08 if pose == 1 else 0.55) * k
			_beam(sr, butt + fw * 0.35 * k, 0.11 * k, bz)
			_beam(sl, butt + fw * 0.65 * k + Vector3.UP * 0.05 * k, 0.11 * k, bz)
			_beam(butt, muzzle, 0.07 * k, PP_BRONZE_DARK)
		3, 4:
			for s: Vector3 in [sl, sr]:
				_beam(s, s + fw * 0.55 * k - Vector3.UP * 0.5 * k, 0.11 * k, bz)
		_:
			_beam(sl, sl + fw * 0.5 * k + Vector3.UP * 0.25 * k, 0.11 * k, bz)    # an arm flung forward
			_beam(sr, sr - fw * 0.35 * k - Vector3.UP * 0.4 * k, 0.11 * k, bz)    # the other swinging back
	_o = keep_o
	_a = keep_a
	_b = keep_b


## The priest of "Przejście kanałami": standing, bareheaded, in a long robe, hands joined.
func _pp_priest(at: Vector2, fwd: Vector2, y: float) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_o = at
	_a = fwd.normalized()
	_b = Vector2(-_a.y, _a.x)
	var bz := PP_BRONZE
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.42, 0.5), y, _rect(0.0, 0.0, 0.26, 0.34), y + 1.75, bz, none)
	_frustum(_rect(0.0, 0.0, 0.26, 0.34), y + 1.75, _rect(0.0, 0.0, 0.2, 0.3), y + 2.15, bz, bz)
	_prism(_circle(_w(0.03, 0.0), 0.13, 6), y + 2.15, y + 2.45, bz.lightened(0.08), bz.lightened(0.05), M_STONE, M_STONE)
	var hands := _w(0.35, 0.0)
	for sd: float in [1.0, -1.0]:
		var s := _w(0.0, 0.3 * sd)
		_beam(Vector3(s.x, y + 2.05, s.y), Vector3(hands.x, y + 1.7, hands.y), 0.13, bz)
	_o = keep_o
	_a = keep_a
	_b = keep_b


## Pałac Krasińskich (Tylman van Gameren, 1677-1683; spec docs/landmarks/specs/krasinski.md, from
## the Mac's Commons photos and GUGiK ortho, 2026-11-02): the white baroque palace on the square,
## its long axis NNW-SSE, the street front to the ENE, the garden front to Ogród Krasińskich.
## Three storeys over a plinth under a balustrade with vases, a mint-green copper hip roof with
## dormers and chimneys, a central risalit on both fronts under a pediment full of relief with a
## statue on its apex and on its feet, four corner pavilions under pyramid roofs, the loggia arches
## of the street front's wings, the balcony porch over the main door.
## Frame (the OSM outline's minimum rectangle, 77.6 x 29.7 m): u along the axis to the SSE,
## +v to the garden (WSW), so the street front is at v = -13.8.
const KRAS := Vector2(-1374.23, -1687.33)
const KRAS_AXIS := Vector2(0.5592, 0.8290)
const KRAS_EAVES := 16.0       # LoD2: the walls' top ~16.5 m with the cornice
const KRAS_RISE := 5.2         # LoD2: the ridge ~21.5 m
const KRAS_WALL := Color("#e6e5e0")
const KRAS_TRIM := Color("#c3c5bc")
const KRAS_RELIEF := Color("#b9bbba")
const KRAS_ROOF := Color("#6ea58b")
const KRAS_LEAD := Color("#a0a7ac")
const KRAS_DARK := Color("#1d2a3a")
const KRAS_DOOR := Color("#5e432f")
const KRAS_STATUE := Color("#cfd0cb")
## The plan, in the frame above: the main block, the four corner pavilions, the two risalits:
## [cu, cv, hu, hv].
const KRAS_BODY := [0.0, -0.45, 34.3, 13.35]
const KRAS_PAVILIONS := [[-34.4, -10.2, 4.3, 4.1], [-34.4, 10.4, 4.3, 4.4], [34.4, -10.2, 4.3, 4.1], [34.4, 10.4, 4.3, 4.4]]
const KRAS_RISALITS := [[0.0, -13.9, 10.4, 0.9], [0.0, 13.6, 10.2, 0.8]]


func _find_krasinski() -> void:
	var outline := _landmark("Pałac Krasińskich")
	if outline.size() < 3:
		return
	_add_site("krasinski", [outline, Geometry2D.convex_hull(outline)])
	if not sites.is_empty() and sites[-1]["key"] == "krasinski":
		sites[-1]["ring"] = outline


func _build_krasinski(site: Dictionary) -> void:
	_o = KRAS
	_a = KRAS_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var plan: Array[PackedVector2Array] = [_rect(KRAS_BODY[0], KRAS_BODY[1], KRAS_BODY[2], KRAS_BODY[3])]
	for r: Array in KRAS_PAVILIONS + KRAS_RISALITS:
		plan.append(_rect(r[0], r[1], r[2], r[3]))
	var ring: PackedVector2Array = plan[0]
	for k in range(1, plan.size()):
		var merged := Geometry2D.merge_polygons(ring, plan[k])
		ring = _largest(merged)
	_g = _ground_under(ring)
	var g := _g
	var top := g + KRAS_EAVES
	var none := Color(0, 0, 0, 0)
	# the walls with the window rhythm, the plinth, the string course over the ground floor
	_prism(ring, g - 0.8, top, KRAS_WALL, none, M_MONUMENT, M_STONE)
	_kras_band(ring, 0.15, g - 0.8, g + 0.9, KRAS_TRIM.darkened(0.05), none)
	_kras_band(ring, 0.12, g + 5.0, g + 5.35, KRAS_TRIM, none)
	# the cornice (its top the lead walkway behind the balustrade) and the balustrade
	_kras_band(ring, 0.45, top, top + 0.5, KRAS_TRIM, KRAS_LEAD)
	var rail := Geometry2D.offset_polygon(ring, 0.3, Geometry2D.JOIN_MITER)
	if not rail.is_empty():
		_parapet(rail[0], top + 0.5, 0.85, KRAS_TRIM)
	# vases on the balustrade along both long fronts, one every ~3.3 m
	for v: float in [-14.4, 13.3]:
		var u := -32.0
		while u <= 32.01:
			if absf(u) > 11.5:
				_lbox(u, v + (-0.45 if v < 0.0 else 0.45), 0.22, 0.22, top + 1.35, top + 2.0, KRAS_TRIM.lightened(0.05), M_STONE, KRAS_TRIM)
			u += 3.3
	# the copper roof: the main hip over the block inside the walkways, pyramids on the pavilions
	_hip(0.0, -0.6, 34.0, 10.6, top + 0.5, KRAS_RISE, KRAS_ROOF)
	for pv: Array in KRAS_PAVILIONS:
		_mode = M_STONE
		_pyramid(_rect(pv[0], pv[1], float(pv[2]) - 0.2, float(pv[3]) - 0.2), top + 0.5, top + 0.5 + KRAS_RISE + 0.6, KRAS_ROOF.darkened(0.04))
	# dormers along both long slopes (dark louvres) and the white chimneys
	for side: float in [-1.0, 1.0]:
		for u: float in [-27.0, -20.0, -14.0, 14.0, 20.0, 27.0]:
			var dv := -0.6 + side * 8.0
			var y0 := top + 0.5 + KRAS_RISE * (2.6 / 10.6) - 0.3
			_lbox(u, dv, 0.65, 0.55, y0, y0 + 1.1, KRAS_ROOF.darkened(0.1), M_STONE, KRAS_ROOF.darkened(0.1))
			var face := _w(u, dv + side * 0.62)
			var e := _a * 0.45
			var n := _b * side
			_quad(Vector3(face.x - e.x, y0 + 0.25, face.y - e.y), Vector3(face.x + e.x, y0 + 0.25, face.y + e.y),
					Vector3(face.x + e.x, y0 + 0.95, face.y + e.y), Vector3(face.x - e.x, y0 + 0.95, face.y - e.y),
					Vector3(n.x, 0.0, n.y), KRAS_DARK)
		for u: float in [-24.0, -12.5, 12.5, 24.0]:
			var cv := -0.6 + side * 4.5
			_lbox(u, cv, 0.55, 0.55, top + 3.0, top + 5.6, Color("#e5e5e0"), M_STONE, KRAS_TRIM)
	# the pediments over both risalits, with the relief's recessed field and the statues
	for r: Array in KRAS_RISALITS:
		var out := signf(r[1])
		var face_v: float = float(r[1]) + out * float(r[3])
		_kras_pediment(face_v, out, float(r[2]) + 0.4, top + 0.5)
	# the street front: the loggia's round arches in the wings, the porch, the steps, the door
	for u: float in [-19.0, -16.0, -13.0, 13.0, 16.0, 19.0]:
		_kras_arch(u, -13.8, -1.0, g + 6.0, g + 9.6, 1.1)
	for u: float in [-19.0, -16.0, -13.0, 13.0, 16.0, 19.0]:
		_kras_arch(u, -13.8, -1.0, g + 1.0, g + 3.6, 0.9)
	_kras_arch(0.0, -14.8, -1.0, g + 6.2, g + 9.8, 1.0)
	_kras_door(0.0, -14.8, -1.0, g)
	for u: float in [-2.6, -1.3, 1.3, 2.6]:
		_column(u, -16.1, 0.28, g + 0.3, g + 5.0, KRAS_TRIM)
	_lbox(0.0, -15.75, 3.4, 0.95, g + 5.0, g + 5.45, KRAS_TRIM, M_STONE, KRAS_TRIM.lightened(0.05))
	_parapet(_rect(0.0, -15.75, 3.3, 0.85), g + 5.45, 0.8, KRAS_TRIM)
	for k in 3:
		_lbox(0.0, -16.9 - 0.4 * k, 4.2, 0.2 + 0.2 * k, g - 0.5, g + 0.3 - 0.1 * k, KRAS_TRIM, M_STONE, KRAS_TRIM.lightened(0.04))
	# the garden front: the garden door under a small balcony, the arches of the wings' ground floor
	_kras_door(0.0, 14.4, 1.0, g)
	_lbox(0.0, 15.0, 2.2, 0.6, g + 4.6, g + 5.0, KRAS_TRIM, M_STONE, KRAS_TRIM.lightened(0.05))
	_parapet(_rect(0.0, 15.0, 2.1, 0.5), g + 5.0, 0.75, KRAS_TRIM)
	for u: float in [13.5, 16.5, 19.5, 22.5, -13.5, -16.5, -19.5]:
		_kras_arch(u, 12.9, 1.0, g + 1.0, g + 3.6, 0.9)
	for k in 3:
		_lbox(0.0, 15.2 + 0.4 * k, 3.4, 0.2 + 0.2 * k, g - 0.5, g + 0.3 - 0.1 * k, KRAS_TRIM, M_STONE, KRAS_TRIM.lightened(0.04))
	_collide(site["ring"])


## A band round the ring grown `grow` m, from y0 to y1: a plinth, a string course, the cornice.
func _kras_band(ring: PackedVector2Array, grow: float, y0: float, y1: float, col: Color, cap: Color) -> void:
	var r := Geometry2D.offset_polygon(ring, grow, Geometry2D.JOIN_MITER)
	if not r.is_empty():
		_prism(r[0], y0, y1, col, cap, M_STONE, M_STONE)


## A pediment on the face v = `face_v` (outward sign `out`), `hw` wide each side of u = 0, from y:
## the triangle, its roof slopes back into the main roof, the recessed relief field, a statue on
## the apex and one on each foot.
func _kras_pediment(face_v: float, out: float, hw: float, y: float) -> void:
	var keep_a := _a
	var keep_b := _b
	# a frame turned so the pediment faces +u (as _gable wants): u' = out * v, v' = u
	_a = keep_b * out
	_b = keep_a
	var h := 5.4
	_gable(absf(face_v) + 0.45, absf(face_v) - 9.0, 0.0, hw, y, h, KRAS_TRIM, KRAS_ROOF, false)
	# the relief field: a darker triangle 0.12 m proud, inside the frame's mouldings
	var fu := absf(face_v) + 0.57
	var l := _w(fu, -hw + 1.2)
	var rr := _w(fu, hw - 1.2)
	var ap := _w(fu, 0.0)
	var keep := _mode
	_mode = M_STONE
	_tri(Vector3(l.x, y + 0.45, l.y), Vector3(rr.x, y + 0.45, rr.y), Vector3(ap.x, y + h - 0.85, ap.y),
			Vector3(_a.x, 0.0, _a.y), KRAS_RELIEF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep
	# the statues: the apex figure on a pedestal, a figure on each foot
	_kras_statue(absf(face_v) - 0.2, 0.0, y + h - 0.3, 3.6)
	for sd: float in [-1.0, 1.0]:
		_kras_statue(absf(face_v) - 0.1, sd * (hw - 0.6), y + 0.2, 2.5)
	_a = keep_a
	_b = keep_b


## A stone statue on a pedestal at (u, v), standing on y, `h` tall with the pedestal: one arm raised.
func _kras_statue(u: float, v: float, y: float, h: float) -> void:
	var col := KRAS_STATUE
	_lbox(u, v, 0.45, 0.45, y, y + h * 0.22, KRAS_TRIM, M_STONE, KRAS_TRIM.lightened(0.05))
	_mode = M_STONE
	_frustum(_rect(u, v, 0.32, 0.36), y + h * 0.22, _rect(u, v, 0.2, 0.25), y + h * 0.8, col, col)
	_prism(_circle(_w(u, v), 0.14, 6), y + h * 0.8, y + h * 0.92, col, col.lightened(0.05), M_STONE, M_STONE)
	var s := _w(u, v + 0.24)
	var hand := _w(u + 0.15, v + 0.4)
	_beam(Vector3(s.x, y + h * 0.76, s.y), Vector3(hand.x, y + h * 1.02, hand.y), 0.12, col)


## A round-headed opening drawn on the face v = `fv` (outward sign `out`): dark glass from y0 to
## the springing y1, a half disc of 6 pieces over it.
func _kras_arch(u: float, fv: float, out: float, y0: float, y1: float, hw: float) -> void:
	var v := fv + out * 0.06
	var n := Vector3(_b.x, 0.0, _b.y) * out
	var keep := _mode
	_mode = M_STONE
	var a := _w(u - hw, v)
	var b := _w(u + hw, v)
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, KRAS_DARK)
	var c := _w(u, v)
	var cc := Vector3(c.x, y1, c.y)
	for k in 6:
		var t0 := PI * k / 6.0
		var t1 := PI * (k + 1) / 6.0
		var p0 := _w(u + cos(t0) * hw, v)
		var p1 := _w(u + cos(t1) * hw, v)
		_tri(cc, Vector3(p0.x, y1 + sin(t0) * hw, p0.y), Vector3(p1.x, y1 + sin(t1) * hw, p1.y), n, KRAS_DARK,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep


## A carved double door in a stone portal on the face v = `fv`.
func _kras_door(u: float, fv: float, out: float, g: float) -> void:
	_lbox(u, fv + out * 0.1, 1.6, 0.1, g + 0.3, g + 4.6, KRAS_TRIM, M_STONE, KRAS_TRIM)
	var v := fv + out * 0.26
	var n := Vector3(_b.x, 0.0, _b.y) * out
	var a := _w(u - 1.1, v)
	var b := _w(u + 1.1, v)
	var keep := _mode
	_mode = M_STONE
	_quad(Vector3(a.x, g + 0.3, a.y), Vector3(b.x, g + 0.3, b.y), Vector3(b.x, g + 4.0, b.y), Vector3(a.x, g + 4.0, a.y), n, KRAS_DOOR)
	_mode = keep


# --- The monuments pass, part 2 (photo builds, 2026-11-02) ---------------------------------------

## Sąd Najwyższy's colonnade (Marek Budzyński and Zbigniew Badowski, 1999; spec
## docs/landmarks/specs/sad_najwyzszy.md, from the Mac's Plac Krasińskich photo reports, 2026-11-02).
## OpenStreetMap maps the court's columns as 2 m boxes 12 m tall under 2 m beams (12-14 m) in
## "marble #deeded", so they drew white; the photos show them green and ribbed, with dark metal
## lettering low on the shafts and relief rosettes in the capitals. The main block (LoD2, real roof)
## stays the map's: only the mapped colonnade is rebuilt, in its mapped plan and heights.
const SN_BOX := Rect2(-1345.0, -1790.0, 145.0, 100.0)
const SN_WEST_BEAM := Vector2(-1316.0, -1763.0)  # the north-west wing's beam, mapped without a colour
const SN_GREEN := Color("#738483")
const SN_RIB := Color("#83948f")
const SN_CAP := Color("#8b9b95")
const SN_ROSE := Color("#a9b5ab")
const SN_LETTERS := Color("#4f5c59")
const SN_BEAM := Color("#6f807e")
const SN_BEAM_TOP := Color("#5c6b69")


func _find_sad_najwyzszy() -> void:
	if _landmark("Sąd Najwyższy").size() < 3:
		return
	var parts := _parts_in(_box_poly(SN_BOX), func(b: Dictionary) -> bool:
			if str(b["c"]).to_lower() == "#deeded":
				return true
			return float(b["mh"]) >= 11.5 and _centre(_pts(b["p"])).distance_to(SN_WEST_BEAM) < 3.0)
	if parts.is_empty():
		return
	var zone: Array = []
	for b in parts:
		zone.append(_pts(b["p"]))
	_add_site("sad_najwyzszy", zone)
	if not sites.is_empty() and sites[-1]["key"] == "sad_najwyzszy":
		sites[-1]["parts"] = parts


func _build_sad_najwyzszy(site: Dictionary) -> void:
	var beams: Array[PackedVector2Array] = []
	var beam_y: Array[float] = []
	for b: Dictionary in site["parts"]:
		if float(b["mh"]) < 11.5:
			continue
		var poly := _pts(b["p"])
		_g = _ground_under(poly)
		var y0 := _g + float(b["mh"])
		_prism(poly, y0, _g + float(b["h"]), SN_BEAM, SN_BEAM_TOP, M_STONE, M_STONE)
		# the beam's soffit, seen from the steps
		var keep := _mode
		_mode = M_STONE
		_cap_piece(poly, y0 - 0.01, SN_BEAM.darkened(0.2))
		_mode = keep
		beams.append(poly)
		beam_y.append(y0)
	for b: Dictionary in site["parts"]:
		if float(b["mh"]) >= 11.5:
			continue
		var poly := _pts(b["p"])
		_g = _ground_under(poly)
		var top := _g + float(b["h"])
		var c := _centre(poly)
		for k in beams.size():
			if Geometry2D.is_point_in_polygon(c, beams[k]):
				top = beam_y[k]  # the shaft meets its beam whatever the ground does
				break
		_sn_column(poly, _g, top)
		_collide(poly)


## One column: a dark plinth, the band of lettering, the green shaft with its ribs, the wider
## capital with a rosette on every face.
func _sn_column(poly: PackedVector2Array, g: float, top: float) -> void:
	var none := Color(0, 0, 0, 0)
	var plinth := Geometry2D.offset_polygon(poly, 0.06, Geometry2D.JOIN_MITER)
	var cap := Geometry2D.offset_polygon(poly, 0.14, Geometry2D.JOIN_MITER)
	var band := Geometry2D.offset_polygon(poly, 0.015, Geometry2D.JOIN_MITER)
	var cap_y := top - 1.0
	_prism(plinth[0] if not plinth.is_empty() else poly, g - 0.3, g + 0.5, SN_LETTERS.darkened(0.2), SN_LETTERS, M_STONE, M_STONE)
	_prism(band[0] if not band.is_empty() else poly, g + 0.5, g + 3.0, SN_LETTERS, none, M_STONE)
	_prism(poly, g + 3.0, cap_y, SN_GREEN, none, M_STONE)
	_prism(cap[0] if not cap.is_empty() else poly, cap_y, top, SN_CAP, none, M_STONE)
	var keep := _mode
	_mode = M_STONE
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := a.distance_to(b)
		if length < 0.8:
			continue
		var d := (b - a) / length
		var out := _out(poly, a, b)
		# the ribs: two thin vertical fins on every face (front and sides, no tops: they end
		# under the capital and on the lettering band)
		var nrm := Vector3(out.x, 0.0, out.y)
		var side := Vector3(d.x, 0.0, d.y)
		for t: float in [length / 3.0, length * 2.0 / 3.0]:
			var m := a + d * t
			var l0 := m - d * 0.05
			var l1 := m + d * 0.05
			var f0 := l0 + out * 0.08
			var f1 := l1 + out * 0.08
			_quad(Vector3(f0.x, g + 3.0, f0.y), Vector3(f1.x, g + 3.0, f1.y), Vector3(f1.x, cap_y, f1.y), Vector3(f0.x, cap_y, f0.y), nrm, SN_RIB)
			_quad(Vector3(l0.x, g + 3.0, l0.y), Vector3(f0.x, g + 3.0, f0.y), Vector3(f0.x, cap_y, f0.y), Vector3(l0.x, cap_y, l0.y), -side, SN_RIB.darkened(0.08))
			_quad(Vector3(f1.x, g + 3.0, f1.y), Vector3(l1.x, g + 3.0, l1.y), Vector3(l1.x, cap_y, l1.y), Vector3(f1.x, cap_y, f1.y), side, SN_RIB.darkened(0.08))
		var mid := (a + b) * 0.5 + out * 0.2
		_disc(Vector3(mid.x, cap_y + 0.5, mid.y), nrm, minf(0.32, length * 0.2), 6, SN_ROSE)
	_mode = keep



## Three photo builds from the Mac gather (docs/landmarks/photo-reports/vitkac.md, jablkowskich.md,
## sheraton.md, CITY_INVENTORY 80-82). Each is built whole over its OpenStreetMap outline (the
## GUGiK LoD2 block and the mapped parts in the zone are dropped), colours and storeys from the
## photos, heights from the reports. The OSM outlines were trusted over the reports' ortho boxes
## where they disagree (Vitkac's ortho box sits ~20 m south of the outline, inside the error of the
## report's frame). Brands only as parodies: VIPKAC (a VIP's hangover), SZERATON.
## Specs docs/landmarks/specs/vitkac.md, jablkowscy.md, sheraton.md.


# --- The garden before Pałac Krasińskich (F's photos, 2026-11-06) ------------------------------

const KG_LAWN := Color("#7fbb6a")
const KG_GRAVEL := Color("#dccfb4")
const KG_FLOWER := Color("#8a4f9a")
const KG_RED := Color("#b23a52")
const KG_HEDGE := Color("#3f6b42")


## A flat bed in the garden frame: `h` metres over the highest ground under its edge and middle, so
## the slope of the lawn doesn't bury it.
func _kg_flat(poly: PackedVector2Array, h: float, col: Color, base := INF) -> float:
	var c := _centre(poly)
	var hi: float = map.terrain_height(c.x, c.y)
	for q in poly:
		hi = maxf(hi, map.terrain_height(q.x, q.y))
	if base != INF:
		hi = base
	_prism(poly, hi - 0.8, hi + h, col, col, M_STONE, M_STONE)
	return hi


## The formal garden on the palace's axis, from the aerial photos: the flower ring round the two
## fountains, then a cross of lawn on gravel with flowers in its corners, and hedged lawn panels.
func _build_kras_garden() -> void:
	_o = KRAS
	_a = KRAS_AXIS
	_b = Vector2(-_a.y, _a.x)
	var ring := _kg_flat(_circle(_w(0.0, 42.0), 13.0, 28), 0.04, KG_FLOWER)
	_kg_flat(_circle(_w(0.0, 42.0), 10.5, 28), 0.08, KG_LAWN, ring)
	var cross := _kg_flat(_circle(_w(0.0, 86.0), 16.0, 12), 0.12, KG_GRAVEL)
	_kg_flat(_rect(0.0, 86.0, 13.5, 3.0), 0.2, KG_LAWN, cross)
	_kg_flat(_rect(0.0, 86.0, 3.0, 13.5), 0.2, KG_LAWN, cross)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_kg_flat(_rect(su * 7.5, 86.0 + sv * 7.5, 3.0, 3.0), 0.2, KG_RED if su == sv else KG_FLOWER, cross)
			_pinnacle(su * 4.2, 86.0 + sv * 4.2, 1.1, cross + 0.15, 2.6, KG_HEDGE)
	for v: float in [60.0, 112.0]:  # the lawn panels, hedge all round
		_kg_flat(_rect(0.0, v, 9.0, 6.0), 0.14, KG_LAWN)
		_kg_flat(_rect(0.0, v - 6.0, 9.0, 0.4), 0.6, KG_HEDGE)
		_kg_flat(_rect(0.0, v + 6.0, 9.0, 0.4), 0.6, KG_HEDGE)
		_kg_flat(_rect(-9.0, v, 0.4, 6.0), 0.6, KG_HEDGE)
		_kg_flat(_rect(9.0, v, 0.4, 6.0), 0.6, KG_HEDGE)


# --- Pałac Prymasowski (Senatorska 13/15, docs/landmarks/specs/palac_prymasowski.md) ------------

## Classical three-storey palace behind a cour d'honneur on Senatorska: cream render with white
## trim, steep red-tiled mansard with white dormers and chimneys, central four-column/pilaster
## risalit with triangular pediment and warm night-lit door under a balcony, two curved single-
## storey quadrant colonnades of white columns, and two street-end pavilions with four-column
## porticos and red hipped roofs.
const PP_NAME := "Pałac Prymasowski"
const PP_RENDER := Color("#e4ddca")          # cream classical render (spec)
const PP_TRIM := Color("#f1eee6")            # white trim, frames, pilasters, columns, cornice (spec)
const PP_PLINTH := Color("#cfc7b5")          # base plinth (spec)
const PP_TILE := Color("#b4513a")            # steep red-tiled mansard and pavilion roofs (spec)
const PP_PANE := Color("#4a5660")            # window glass (spec)
const PP_DOOR_WOOD := Color("#6b4a32")       # main entrance wooden door (spec)
const PP_CHIMNEY := Color("#c9c2b3")         # chimney stacks (spec)
const PP_RELIEF := Color("#d5cdb8")          # shaded tympanum and end-attic relief panels
const PP_DOOR_GLOW := Color("#ffd9a0")       # warm night glow at main door (M_PAVILION / M_LAMP)
const PP_PLINTH_H := 0.8
const PP_MAIN_H := 14.0
const PP_MANSARD_H := 4.0
const PP_PEDIMENT_H := 3.0
const PP_COL_H := 6.0
const PP_PAV_H := 9.0
const PP_PAV_HIP_H := 2.5
const PP_ARC_SEGS := 10                      # segments per curved colonnade arc (>= 8 required)


## Finds Pałac Prymasowski's OSM outline and registers the `prymasowski` site with a 0.5 m outward
## zone offset so the map's plain 14 m prism is replaced cleanly.
func _find_prymasowski() -> void:
	var raw := _landmark(PP_NAME)
	if raw.size() < 3:
		push_error("prymasowski: landmark outline '%s' is missing from centrum.json" % PP_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("prymasowski", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "prymasowski":
		sites[-1]["raw"] = raw


## Builds Pałac Prymasowski entirely from its mapped outline: three-storey corps de logis with
## pedimented piano nobile windows, central giant-order risalit and pediment, steep red mansard
## with white dormers and chimneys, rear two-storey annexes, two curved colonnades, two corner
## pavilions with four-column porticos and red hipped roofs, and outline collision.
func _build_prymasowski(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _pp_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_pp_set_frame(m)
	_pp_main_block(m, g)
	_pp_risalit(m, g)
	_pp_mansard(m, g)
	# Rear two-storey side annexes behind the curved galleries, covering the full OSM footprint.
	_pp_rear_annex(float(m["u_pos"]) - 0.25, float(m["sw_rear_u1"]), float(m["v_back"]) + 0.08,
			float(m["sw_rear_v1"]), g, 1.0)
	_pp_rear_annex(float(m["ne_rear_u0"]), float(m["u_neg"]) + 0.25, float(m["v_back"]) + 0.08,
			float(m["ne_rear_v1"]), g, -1.0)
	# Curved quadrant colonnades (NE = -1.0, SW = +1.0) and corner pavilions at Senatorska.
	for side: float in [-1.0, 1.0]:
		_pp_arc_wing(m, side, g)
		_pp_pavilion(m, side, g)
	_collide(raw)
	_mode = M_STONE


## Restores the palace's main local frame (+u along main block toward SW, +v into courtyard NW).
func _pp_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _pp_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Ensures counter-clockwise winding for plan polygons handed to _prism, _cap and ring helpers.
func _pp_ccw(ring: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array(ring)
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


## Derives the palace's symmetry frame and measures the main block, central risalit, both curved
## arcs, both corner pavilions, and both rear annexes directly from the OSM outline.
func _pp_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := _pp_ccw(raw)
	var n := poly.size()
	var best_i := 0
	var best_l := 0.0
	for i in n:
		var ln := poly[i].distance_to(poly[(i + 1) % n])
		if ln > best_l:
			best_l = ln
			best_i = i
	if best_l < 5.0:
		return {}
	var ea := poly[best_i]
	var eb := poly[(best_i + 1) % n]
	var axis := (eb - ea).normalized()
	var court := Vector2(-axis.y, axis.x)
	var mid_long := (ea + eb) * 0.5
	if (_centre(poly) - mid_long).dot(court) < 0.0:
		court = -court
		axis = -axis
	_o = _centre(poly)
	_a = axis
	_b = court
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in poly:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	var umid := (lo.x + hi.x) * 0.5
	# Locate the central courtyard risalit front edge (facing +court near the middle of the U).
	var ris_i := -1
	var ris_v := -INF
	var ris_len := 12.7
	for i in n:
		var p0 := poly[i]
		var p1 := poly[(i + 1) % n]
		var ln := p0.distance_to(p1)
		var out := _out(poly, p0, p1)
		var ml := _local((p0 + p1) * 0.5)
		if out.dot(court) > 0.9 and ln > 8.0 and ln < 18.0 and absf(ml.x - umid) < 15.0 and ml.y < hi.y - 20.0:
			if ml.y > ris_v:
				ris_v = ml.y
				ris_i = i
				ris_len = ln
	if ris_i < 0:
		return {}
	var origin := (poly[ris_i] + poly[(ris_i + 1) % n]) * 0.5
	_o = origin
	_a = axis
	_b = court
	var loc: Array[Vector2] = []
	lo = Vector2(INF, INF)
	hi = Vector2(-INF, -INF)
	for p in poly:
		var l := _local(p)
		loc.append(l)
		lo = lo.min(l)
		hi = hi.max(l)
	var ris_hw := ris_len * 0.5
	# Measure main block courtyard wings, projecting end blocks, and rear garden recess from edges.
	var v_front := -4.78
	var v_end := -3.36
	var u_wing_neg := -16.9
	var u_wing_pos := 16.9
	var u_neg := -26.1
	var u_pos := 26.35
	var v_back := lo.y
	var v_back_mid := lo.y + 5.5
	var u_back_neg := -14.1
	var u_back_pos := 13.7
	for i in n:
		var p0 := poly[i]
		var p1 := poly[(i + 1) % n]
		var l0 := loc[i]
		var l1 := loc[(i + 1) % n]
		var ln := p0.distance_to(p1)
		var out := _out(poly, p0, p1)
		var mu := (l0.x + l1.x) * 0.5
		var mv := (l0.y + l1.y) * 0.5
		if out.dot(court) > 0.9 and ln > 7.0 and ln < 14.0 and mv < -1.0 and mv > -10.0:
			if absf(mu) > ris_hw + 1.0 and absf(mu) < 15.0:
				v_front = mv
				if mu < 0.0:
					u_wing_neg = minf(l0.x, l1.x)
				else:
					u_wing_pos = maxf(l0.x, l1.x)
			elif absf(mu) >= 15.0 and absf(mu) < 28.0:
				v_end = mv
				if mu < 0.0:
					u_neg = minf(l0.x, l1.x)
				else:
					u_pos = maxf(l0.x, l1.x)
		elif out.dot(-court) > 0.9 and ln > 20.0 and mv > v_back + 2.0 and mv < v_back + 9.0:
			v_back_mid = mv
			u_back_neg = minf(l0.x, l1.x)
			u_back_pos = maxf(l0.x, l1.x)
	# Measure the two inner straight colonnade transitions and street-end pavilions from vertices.
	var sw_pav_u0 := INF
	var sw_pav_u1 := -INF
	var sw_pav_v0 := INF
	var sw_pav_v1 := -INF
	var ne_pav_u0 := INF
	var ne_pav_u1 := -INF
	var ne_pav_v0 := INF
	var ne_pav_v1 := -INF
	var sw_arc_u := 45.8
	var sw_arc_v := 15.6
	var sw_pav_meet := 28.7
	var ne_arc_u := -45.6
	var ne_arc_v := 13.8
	var ne_pav_meet := 28.5
	var sw_rear_u1 := u_pos + 12.0
	var sw_rear_v1 := -8.5
	var ne_rear_u0 := u_neg - 10.0
	var ne_rear_v1 := -15.0
	for l in loc:
		if l.x > 38.0 and l.y > 25.0:
			sw_pav_u0 = minf(sw_pav_u0, l.x)
			sw_pav_u1 = maxf(sw_pav_u1, l.x)
			sw_pav_v0 = minf(sw_pav_v0, l.y)
			sw_pav_v1 = maxf(sw_pav_v1, l.y)
		elif l.x < -38.0 and l.y > 22.0:
			ne_pav_u0 = minf(ne_pav_u0, l.x)
			ne_pav_u1 = maxf(ne_pav_u1, l.x)
			ne_pav_v0 = minf(ne_pav_v0, l.y)
			ne_pav_v1 = maxf(ne_pav_v1, l.y)
		if l.x > u_pos + 5.0 and l.y < -7.0:
			sw_rear_u1 = maxf(sw_rear_u1, l.x)
			sw_rear_v1 = maxf(sw_rear_v1, l.y)
		elif l.x < u_neg - 2.0 and l.y < -14.0:
			ne_rear_u0 = minf(ne_rear_u0, l.x)
			ne_rear_v1 = maxf(ne_rear_v1, l.y)
	for i in n:
		var l0 := loc[i]
		var l1 := loc[(i + 1) % n]
		var ln := l0.distance_to(l1)
		var out := _out(poly, poly[i], poly[(i + 1) % n])
		if ln > 10.0 and ln < 18.0 and l0.y > 10.0 and l1.y > 10.0 and l0.y < 32.0 and l1.y < 32.0:
			if out.dot(-axis) > 0.9 and l0.x > 35.0:
				sw_arc_u = (l0.x + l1.x) * 0.5
				sw_arc_v = minf(l0.y, l1.y)
				sw_pav_meet = maxf(l0.y, l1.y)
			elif out.dot(axis) > 0.9 and l0.x < -35.0:
				ne_arc_u = (l0.x + l1.x) * 0.5
				ne_arc_v = minf(l0.y, l1.y)
				ne_pav_meet = maxf(l0.y, l1.y)
	return {
		"o": origin, "a": axis, "b": court,
		"ris_hw": ris_hw, "v_ris_wall": -1.55,
		"v_front": v_front, "v_end": v_end,
		"u_wing_neg": u_wing_neg, "u_wing_pos": u_wing_pos,
		"u_neg": u_neg, "u_pos": u_pos,
		"v_back": v_back, "v_back_mid": v_back_mid,
		"u_back_neg": u_back_neg, "u_back_pos": u_back_pos,
		"sw_arc_u": sw_arc_u, "sw_arc_v": sw_arc_v, "sw_pav_meet": sw_pav_meet,
		"ne_arc_u": ne_arc_u, "ne_arc_v": ne_arc_v, "ne_pav_meet": ne_pav_meet,
		"sw_pav": Rect2(sw_pav_u0, sw_pav_v0, sw_pav_u1 - sw_pav_u0, sw_pav_v1 - sw_pav_v0),
		"ne_pav": Rect2(ne_pav_u0, ne_pav_v0, ne_pav_u1 - ne_pav_u0, ne_pav_v1 - ne_pav_v0),
		"sw_rear_u1": sw_rear_u1, "sw_rear_v1": sw_rear_v1,
		"ne_rear_u0": ne_rear_u0, "ne_rear_v1": ne_rear_v1,
	}


## Builds the three-storey corps de logis (0 - 14.0 m) with plinth, floor string courses, cornice
## ring, classical end-block attics, courtyard pedimented first-floor windows, and garden windows.
func _pp_main_block(m: Dictionary, g: float) -> void:
	_pp_set_frame(m)
	var u_neg: float = m["u_neg"]
	var u_wing_neg: float = m["u_wing_neg"]
	var ris_hw: float = m["ris_hw"]
	var u_wing_pos: float = m["u_wing_pos"]
	var u_pos: float = m["u_pos"]
	var v_front: float = m["v_front"]
	var v_end: float = m["v_end"]
	var v_ris: float = m["v_ris_wall"]
	var v_back: float = m["v_back"]
	var v_back_mid: float = m["v_back_mid"]
	var u_bneg: float = m["u_back_neg"]
	var u_bpos: float = m["u_back_pos"]
	var none := Color(0, 0, 0, 0)
	var ring := _pp_ccw(_lpoly([
		[u_neg, v_back], [u_bneg, v_back], [u_bneg, v_back_mid],
		[u_bpos, v_back_mid], [u_bpos, v_back], [u_pos, v_back],
		[u_pos, v_end], [u_wing_pos, v_end], [u_wing_pos, v_front],
		[ris_hw, v_front], [ris_hw, v_ris], [-ris_hw, v_ris],
		[-ris_hw, v_front], [u_wing_neg, v_front], [u_wing_neg, v_end],
		[u_neg, v_end],
	]))
	_prism(ring, g - 0.5, g + PP_MAIN_H, PP_RENDER, none, M_STONE)
	_cap(ring, g + PP_MAIN_H - 0.05, PP_TILE.darkened(0.24))
	kit_ledge_ring(ring, g - 0.4, PP_PLINTH_H + 0.4, PP_PLINTH, 0.10)
	kit_ledge_ring(ring, g + 4.65, 0.22, PP_TRIM, 0.08)
	kit_ledge_ring(ring, g + 9.25, 0.18, PP_TRIM, 0.07)
	kit_cornice_ring(ring, g + PP_MAIN_H - 0.45, PP_TRIM, 0.45, 0.48)
	var sy0 := g + 1.35
	var sy1 := g + 5.45
	var sy2 := g + 9.95
	var h0 := 2.45
	var h1 := 2.40
	var h2 := 2.10
	# Courtyard front: flanking wings (3 bays each) and slightly projecting end blocks (3 bays each).
	var front_spans := [
		[u_neg, u_wing_neg, v_end, true],
		[u_wing_neg, -ris_hw, v_front, false],
		[ris_hw, u_wing_pos, v_front, false],
		[u_wing_pos, u_pos, v_end, true],
	]
	for sp: Array in front_spans:
		var u0: float = sp[0]
		var u1: float = sp[1]
		var vf: float = sp[2]
		var is_end: bool = sp[3]
		var w := _pp_front_edge(_w(u0, vf), _w(u1, vf), m["b"])
		var pad := 1.05 if is_end else 0.90
		kit_window_grid(pad, w - pad, 3, [sy0], h0, Win.SILL, PP_TRIM, PP_PANE, 0.62)
		kit_window_grid(pad, w - pad, 3, [sy1], h1, Win.PEDIMENT, PP_TRIM, PP_PANE, 0.65)
		kit_window_grid(pad, w - pad, 3, [sy2], h2, Win.SILL, PP_TRIM, PP_PANE, 0.60)
		if is_end:
			# Flanking corner pilasters and classical sculpted attic pavilion over each end block,
			# extending back to meet the steep mansard skirt cleanly with no dark gap behind the wall.
			kit_pilaster(0.45, g + PP_PLINTH_H, g + PP_MAIN_H - 0.45, PP_TRIM, 0.56, 0.14)
			kit_pilaster(w - 0.45, g + PP_PLINTH_H, g + PP_MAIN_H - 0.45, PP_TRIM, 0.56, 0.14)
			var attic_d := absf(v_end - v_front) + 0.55
			_kbox(0.06, w - 0.06, -attic_d, 0.04, g + PP_MAIN_H + 0.02, g + PP_MAIN_H + 1.78, PP_RENDER)
			_kbox(-0.02, w + 0.02, -attic_d - 0.06, 0.14, g + PP_MAIN_H + 1.78, g + PP_MAIN_H + 2.00, PP_TRIM)
			_kbox(0.85, w - 0.85, 0.02, 0.10, g + PP_MAIN_H + 0.34, g + PP_MAIN_H + 1.54, PP_RELIEF)
		_pp_set_frame(m)
	# Rear garden faces and outer side flanks: rhythmic windows with sill bands.
	var back_runs := [
		[_w(u_neg, v_back), _w(u_bneg, v_back), -(m["b"] as Vector2), 3],
		[_w(u_bneg, v_back_mid), _w(u_bpos, v_back_mid), -(m["b"] as Vector2), 8],
		[_w(u_bpos, v_back), _w(u_pos, v_back), -(m["b"] as Vector2), 3],
		[_w(u_neg, v_end), _w(u_neg, v_back), -(m["a"] as Vector2), 4],
		[_w(u_pos, v_back), _w(u_pos, v_end), m["a"] as Vector2, 4],
	]
	for br: Array in back_runs:
		var a_pt: Vector2 = br[0]
		var b_pt: Vector2 = br[1]
		var out_n: Vector2 = br[2]
		var bays: int = br[3]
		var w := _pp_front_edge(a_pt, b_pt, out_n)
		var cols := _spread(1.1, w - 1.1, bays)
		for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
			kit_ledge(0.6, w - 0.6, float(row[0]) - 0.18, 0.14, PP_TRIM, 0.10)
			kit_panes(cols, [float(row[0])], 1.25, float(row[1]), PP_PANE, 0.06)
		_pp_set_frame(m)


## Builds the central courtyard risalit: steps, four giant pilasters behind four giant white Tuscan
## columns, wooden main door with warm night glow under a first-floor stone balcony, three bays of
## upper windows, entablature, and a 3.0 m triangular pediment returning into the mansard.
func _pp_risalit(m: Dictionary, g: float) -> void:
	_pp_set_frame(m)
	var ris_hw: float = m["ris_hw"]
	var v_ris: float = m["v_ris_wall"]
	var v_front: float = m["v_front"]
	var w := _pp_front_edge(_w(-ris_hw, v_ris), _w(ris_hw, v_ris), m["b"])
	var cu := w * 0.5
	var port_depth := absf(v_ris)  # distance from recessed risalit wall to v = 0.0 (~1.55 m)
	# Classical entrance steps / stylobate under the four giant columns (top 4 cm below the
	# plinth ring so the step cap never z-fights with kit_ledge_ring at y = g + 0.8 m).
	var step_top := g + PP_PLINTH_H - 0.04
	for k in 3:
		var step_d := port_depth + 0.55 - float(k) * 0.25
		var y0 := g - 0.4 if k == 0 else g + float(k) * 0.25
		var y1 := step_top if k == 2 else g + float(k + 1) * 0.25
		_kbox(-0.20, w + 0.20, 0.13, step_d, y0, y1, PP_PLINTH)
	# Three-bay wall openings behind the portico: main wooden door + warm glow, balcony, windows.
	var bays := _spread(1.4, w - 1.4, 3)
	kit_door(cu, step_top, 3.38, 1.12, PP_TRIM, PP_DOOR_WOOD, false)
	# Warm night-lit glazed transom and flanking door lamps (M_PAVILION / M_LAMP, existing codes).
	var keep := _mode
	_mode = M_PAVILION
	_wall(_w(cu - 0.96, 0.08), _w(cu + 0.96, 0.08), step_top + 2.58, step_top + 3.25,
			_b, PP_DOOR_GLOW)
	_mode = M_LAMP
	for su: float in [-1.52, 1.52]:
		_kbox(cu + su - 0.12, cu + su + 0.12, 0.02, 0.24, g + 2.55, g + 3.05, PP_DOOR_GLOW, M_LAMP)
	_mode = keep
	for k in 3:
		var bu: float = bays[k]
		if k != 1:
			kit_window(bu, g + 1.35, 2.45, Win.SILL, PP_TRIM, PP_PANE, 0.62)
		kit_window(bu, g + 5.45, 2.40, Win.PEDIMENT, PP_TRIM, PP_PANE, 0.65)
		kit_window(bu, g + 9.95, 2.10, Win.SILL, PP_TRIM, PP_PANE, 0.60)
	# Small stone balcony over the main door (tucked cleanly behind the giant portico columns).
	kit_balcony(cu, g + 5.45, 1.35, Balcony.STONE, PP_TRIM, PP_TRIM, 0.72)
	# Four giant pilasters (0.8 - 13.1 m) on the wall and four giant white Tuscan columns in front.
	var col_u := [0.95, cu - 1.95, cu + 1.95, w - 0.95]
	for pu: float in col_u:
		kit_pilaster(pu, g + PP_PLINTH_H, g + PP_MAIN_H - 0.90, PP_TRIM, 0.72, 0.16)
		kit_column(pu, port_depth - 0.35, step_top, g + PP_MAIN_H - 0.90, PP_TRIM, 0.38, Order.TUSCAN)
	# Portico entablature bridging out over the giant columns (top 6 cm proud of cornice ring).
	_kbox(-0.14, w + 0.14, 0.08, port_depth + 0.18, g + PP_MAIN_H - 0.90, g + PP_MAIN_H + 0.06, PP_TRIM)
	# 3.0 m triangular pediment whose red tile slopes run back into the main mansard.
	var back_reach := absf(v_front - v_ris) + 0.80
	kit_face(-back_reach)
	kit_pediment(cu, ris_hw + 0.22, g + PP_MAIN_H + 0.06, PP_PEDIMENT_H, PP_TRIM, PP_TILE,
			back_reach + port_depth + 0.18, PP_RELIEF)
	kit_face(0.0)
	_pp_set_frame(m)


## Builds the steep red-tiled mansard roof (4.0 m rise to 18.0 m) over the main block, rear corner
## hips, eight white kit_dormer windows (front and rear slopes), and three chimney stacks.
func _pp_mansard(m: Dictionary, g: float) -> void:
	_pp_set_frame(m)
	_mode = M_STONE
	var u_neg: float = m["u_neg"]
	var u_pos: float = m["u_pos"]
	var u_wing_neg: float = m["u_wing_neg"]
	var u_wing_pos: float = m["u_wing_pos"]
	var ris_hw: float = m["ris_hw"]
	var v_front: float = m["v_front"]
	var v_back: float = m["v_back"]
	var v_back_mid: float = m["v_back_mid"]
	var u_bneg: float = m["u_back_neg"]
	var u_bpos: float = m["u_back_pos"]
	var eave := g + PP_MAIN_H + 0.04
	var curb := eave + 2.90
	var top := g + PP_MAIN_H + PP_MANSARD_H
	# Main two-slope mansard over the corps de logis core.
	var m0 := _pp_ccw(_urect(u_neg + 0.15, u_pos - 0.15, v_back_mid + 0.05, v_front - 0.05))
	var m1 := _pp_ccw(_urect(u_neg + 1.30, u_pos - 1.30, v_back_mid + 1.20, v_front - 1.20))
	var m2 := _pp_ccw(_urect(u_neg + 5.20, u_pos - 5.20, v_back_mid + 4.40, v_front - 4.40))
	_slope(m0, m0, eave, m1, curb, PP_TILE)
	_slope(m0, m1, curb, m2, top, PP_TILE.lightened(0.06))
	_cap(m2, top, PP_TILE.darkened(0.05))
	# Rear projecting corner wings get tucked red hip roofs joining the main mansard cleanly.
	_hip((u_neg + u_bneg) * 0.5, (v_back + v_back_mid + 1.2) * 0.5,
			(u_bneg - u_neg) * 0.5 - 0.12, (v_back_mid + 1.2 - v_back) * 0.5 - 0.10,
			eave, PP_MANSARD_H - 0.45, PP_TILE)
	_hip((u_bpos + u_pos) * 0.5, (v_back + v_back_mid + 1.2) * 0.5,
			(u_pos - u_bpos) * 0.5 - 0.12, (v_back_mid + 1.2 - v_back) * 0.5 - 0.10,
			eave, PP_MANSARD_H - 0.45, PP_TILE)
	# White dormers (kit_dormer) on the steep lower mansard skirt: two per courtyard flank and four
	# along the garden rear slope (every second bay).
	var court_dir: Vector2 = m["b"]
	var dorm_y := eave + 0.68
	for span: Array in [[u_wing_neg + 1.1, -ris_hw - 1.1, 2], [ris_hw + 1.1, u_wing_pos - 1.1, 2]]:
		for du: float in _spread(float(span[0]), float(span[1]), int(span[2])):
			kit_dormer(_w(du, v_front - 0.28), court_dir, dorm_y, PP_TRIM, PP_TRIM, PP_PANE)
	for du: float in _spread(u_bneg + 1.8, u_bpos - 1.8, 4):
		kit_dormer(_w(du, v_back_mid + 0.28), -court_dir, dorm_y, PP_TRIM, PP_TRIM, PP_PANE)
	# Three cream masonry chimney stacks along the mansard crest.
	_pp_chimney(-ris_hw + 0.9, v_front - 3.6, top - 1.0, top + 2.00)
	_pp_chimney(ris_hw - 0.9, v_front - 3.6, top - 1.0, top + 2.00)
	_pp_chimney(0.0, (v_back_mid + v_front) * 0.5, top - 1.0, top + 1.65)


## Builds one masonry chimney stack with a slightly projecting cap, rooted inside the roof.
func _pp_chimney(cu: float, cv: float, y0: float, y1: float) -> void:
	_lbox(cu, cv, 0.58, 0.45, y0, y1 - 0.18, PP_CHIMNEY)
	_lbox(cu, cv, 0.70, 0.57, y1 - 0.18, y1, PP_TRIM)


## Builds a two-storey rear service annex (0 - 9.0 m) behind the curved colonnade with plinth,
## string course, cornice, red hipped roof (+2.5 m), and windows on exposed sides.
func _pp_rear_annex(u0: float, u1: float, v0: float, v1: float, g: float, out_u: float) -> void:
	if u1 - u0 < 3.0 or v1 - v0 < 3.0:
		return
	var none := Color(0, 0, 0, 0)
	var ring := _pp_ccw(_urect(u0, u1, v0, v1))
	_prism(ring, g - 0.5, g + PP_PAV_H, PP_RENDER, none, M_STONE)
	_cap(ring, g + PP_PAV_H - 0.05, PP_TILE.darkened(0.24))
	kit_ledge_ring(ring, g - 0.4, PP_PLINTH_H + 0.4, PP_PLINTH, 0.08)
	kit_ledge_ring(ring, g + 4.60, 0.20, PP_TRIM, 0.07)
	kit_cornice_ring(ring, g + PP_PAV_H - 0.40, PP_TRIM, 0.40, 0.40)
	_hip((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5 + 0.12, (v1 - v0) * 0.5 + 0.12,
			g + PP_PAV_H + 0.03, PP_PAV_HIP_H, PP_TILE)
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	# Rear face (facing -b) and outer flank (facing out_u * a).
	var rear_w := _pp_front_edge(_w(u0, v0), _w(u1, v0), -keep_b)
	var rear_bays := maxi(2, roundi((rear_w - 2.0) / 3.6))
	var rear_cols := _spread(1.1, rear_w - 1.1, rear_bays)
	for sy: float in [g + 1.35, g + 5.35]:
		kit_ledge(0.6, rear_w - 0.6, sy - 0.16, 0.12, PP_TRIM, 0.08)
		kit_panes(rear_cols, [sy], 1.20, 2.15, PP_PANE, 0.06)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	var side_u := u1 if out_u > 0.0 else u0
	var side_w := _pp_front_edge(_w(side_u, v0), _w(side_u, v1), keep_a * out_u)
	var side_bays := maxi(2, roundi((side_w - 2.0) / 3.6))
	var side_cols := _spread(1.1, side_w - 1.1, side_bays)
	for sy: float in [g + 1.35, g + 5.35]:
		kit_ledge(0.6, side_w - 0.6, sy - 0.16, 0.12, PP_TRIM, 0.08)
		kit_panes(side_cols, [sy], 1.20, 2.15, PP_PANE, 0.06)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	# Courtyard-facing upper storey windows above the 6.0 m colonnade roof so no blank rear wing wall shows.
	var front_w := _pp_front_edge(_w(u0, v1), _w(u1, v1), keep_b)
	var front_bays := maxi(2, roundi((front_w - 2.0) / 3.8))
	var front_cols := _spread(1.2, front_w - 1.2, front_bays)
	kit_ledge(0.6, front_w - 0.6, g + 6.30, 0.12, PP_TRIM, 0.08)
	kit_panes(front_cols, [g + 6.46], 1.20, 1.55, PP_PANE, 0.06)
	_o = keep_o
	_a = keep_a
	_b = keep_b


## Builds one curved single-storey quadrant colonnade (NE: side = -1.0, SW: side = +1.0): 10-segment
## smooth circular arc plus straight gallery run to the corner pavilion, continuous stylobate,
## free-standing white Tuscan columns every ~3.1 m standing 1.7 m proud of the recessed cream back
## wall, flat entablature roof at 6.0 m with soffit, and thin cream parapet.
func _pp_arc_wing(m: Dictionary, side: float, g: float) -> void:
	_pp_set_frame(m)
	var u_start: float = m["u_pos"] if side > 0.0 else m["u_neg"]
	var v_start: float = float(m["v_end"]) - 0.75
	var u_end: float = m["sw_arc_u"] if side > 0.0 else m["ne_arc_u"]
	var v_arc_end: float = m["sw_arc_v"] if side > 0.0 else m["ne_arc_v"]
	var v_pav: float = m["sw_pav_meet"] if side > 0.0 else m["ne_pav_meet"]
	var r_u := absf(u_end - u_start)
	var r_v := absf(v_arc_end - v_start)
	var cu := u_start
	var cv := v_arc_end
	var p_in := PackedVector2Array()
	var n_out := PackedVector2Array()
	# Sample PP_ARC_SEGS (10 >= 8) smooth quadrant arc segments from the main block to the straight run.
	for k in PP_ARC_SEGS + 1:
		var t := float(k) / float(PP_ARC_SEGS)
		var ang := t * PI * 0.5
		var lu := cu + side * r_u * sin(ang)
		var lv := cv - r_v * cos(ang)
		if k == 0:
			lu -= side * 0.35  # tuck cleanly into the main block side wall
		p_in.append(Vector2(lu, lv))
		n_out.append(Vector2(side * sin(ang), -cos(ang)).normalized())
	# Continue along the straight gallery run to meet the street-end pavilion.
	var straight_segs := 3
	for k in range(1, straight_segs + 1):
		var t := float(k) / float(straight_segs)
		var lv := lerpf(v_arc_end, v_pav + 0.45, t)
		p_in.append(Vector2(u_end, lv))
		n_out.append(Vector2(side, 0.0))
	var cnt := p_in.size()
	var col_off := 0.45
	var back_off := 2.15  # back wall recessed 1.70 m behind column centers
	var outer_off := 8.10
	var stylo := PackedVector2Array()
	var back_poly := PackedVector2Array()
	var roof_poly := PackedVector2Array()
	var soffit_poly := PackedVector2Array()
	var par_in := PackedVector2Array()
	var par_out := PackedVector2Array()
	for i in cnt:
		stylo.append(_w(p_in[i].x, p_in[i].y))
		back_poly.append(_w(p_in[i].x + n_out[i].x * back_off, p_in[i].y + n_out[i].y * back_off))
		roof_poly.append(_w(p_in[i].x - n_out[i].x * 0.08, p_in[i].y - n_out[i].y * 0.08))
		soffit_poly.append(_w(p_in[i].x - n_out[i].x * 0.08, p_in[i].y - n_out[i].y * 0.08))
		par_in.append(_w(p_in[i].x - n_out[i].x * 0.04, p_in[i].y - n_out[i].y * 0.04))
		par_out.append(_w(p_in[i].x + n_out[i].x * (outer_off - 0.36), p_in[i].y + n_out[i].y * (outer_off - 0.36)))
	for i in range(cnt - 1, -1, -1):
		stylo.append(_w(p_in[i].x + n_out[i].x * (back_off + 0.12), p_in[i].y + n_out[i].y * (back_off + 0.12)))
		back_poly.append(_w(p_in[i].x + n_out[i].x * outer_off, p_in[i].y + n_out[i].y * outer_off))
		roof_poly.append(_w(p_in[i].x + n_out[i].x * (outer_off + 0.08), p_in[i].y + n_out[i].y * (outer_off + 0.08)))
		soffit_poly.append(_w(p_in[i].x + n_out[i].x * (back_off + 0.06), p_in[i].y + n_out[i].y * (back_off + 0.06)))
		par_in.append(_w(p_in[i].x + n_out[i].x * 0.34, p_in[i].y + n_out[i].y * 0.34))
		par_out.append(_w(p_in[i].x + n_out[i].x * outer_off, p_in[i].y + n_out[i].y * outer_off))
	var none := Color(0, 0, 0, 0)
	# Stylobate plinth (0 - 0.45 m), recessed gallery back wing (0 - 5.30 m), flat entablature roof
	# (5.30 - 6.00 m), overhang soffit, and thin cream parapet (6.00 - 6.45 m).
	_prism(_pp_ccw(stylo), g - 0.5, g + 0.45, PP_PLINTH, PP_PLINTH.lightened(0.05), M_STONE, M_STONE)
	_prism(_pp_ccw(back_poly), g - 0.5, g + PP_COL_H - 0.70, PP_RENDER, none, M_STONE)
	_prism(_pp_ccw(roof_poly), g + PP_COL_H - 0.70, g + PP_COL_H, PP_TRIM, PAL_ROOF_PALE, M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(_pp_ccw(soffit_poly), g + PP_COL_H - 0.70, PP_TRIM.darkened(0.12))
	_prism(_pp_ccw(par_in), g + PP_COL_H, g + PP_COL_H + 0.46, PP_RENDER, PP_TRIM, M_STONE, M_STONE)
	_prism(_pp_ccw(par_out), g + PP_COL_H, g + PP_COL_H + 0.46, PP_RENDER, PP_TRIM, M_STONE, M_STONE)
	# Free-standing white Tuscan columns every ~3.1 m along the curved colonnade and straight run.
	for i in range(1, cnt - 1):
		var col_l := p_in[i] + n_out[i] * col_off
		kit_column(col_l.x, col_l.y, g + 0.45, g + PP_COL_H - 0.70, PP_TRIM, 0.28, Order.TUSCAN)
	# Back-wall openings in the shadow of the colonnade (central arched door + alternating panes)
	# and outer wall windows along the street/garden side.
	var mid_seg := PP_ARC_SEGS / 2
	for i in cnt - 1:
		var b0 := _w(p_in[i].x + n_out[i].x * back_off, p_in[i].y + n_out[i].y * back_off)
		var b1 := _w(p_in[i + 1].x + n_out[i + 1].x * back_off, p_in[i + 1].y + n_out[i + 1].y * back_off)
		var o0 := _w(p_in[i].x + n_out[i].x * outer_off, p_in[i].y + n_out[i].y * outer_off)
		var o1 := _w(p_in[i + 1].x + n_out[i + 1].x * outer_off, p_in[i + 1].y + n_out[i + 1].y * outer_off)
		var in_n := -((_a * n_out[i].x + _b * n_out[i].y) + (_a * n_out[i + 1].x + _b * n_out[i + 1].y)).normalized()
		var seg_w := _pp_front_edge(b0, b1, in_n)
		if i == mid_seg:
			kit_door(seg_w * 0.5, g + 0.45, 3.10, 0.85, PP_TRIM, PP_DOOR_WOOD, true)
		elif i > 0 and i < cnt - 2 and seg_w > 2.2:
			kit_panes([seg_w * 0.5], [g + 1.25], 1.15, 2.45, PP_PANE, 0.06)
		var out_w := _pp_front_edge(o0, o1, -in_n)
		if i > 0 and i < cnt - 2 and out_w > 2.4:
			kit_panes([out_w * 0.5], [g + 1.45], 1.25, 2.25, PP_PANE, 0.06)
		_pp_set_frame(m)


## Builds one street-end corner pavilion (NE: side = -1.0, SW: side = +1.0): two storeys to 9.0 m,
## four-column Tuscan portico with triangular pediment facing into the courtyard entrance, street
## and flank windows, red hipped roof (+2.5 m), and chimney stack.
func _pp_pavilion(m: Dictionary, side: float, g: float) -> void:
	_pp_set_frame(m)
	var rect: Rect2 = m["sw_pav"] if side > 0.0 else m["ne_pav"]
	var port_depth := 1.80
	var u0 := rect.position.x + (port_depth if side > 0.0 else 0.0)
	var u1 := rect.end.x - (0.0 if side > 0.0 else port_depth)
	var v0 := rect.position.y
	var v1 := rect.end.y
	var none := Color(0, 0, 0, 0)
	var ring := _pp_ccw(_urect(u0, u1, v0, v1))
	_prism(ring, g - 0.5, g + PP_PAV_H, PP_RENDER, none, M_STONE)
	_cap(ring, g + PP_PAV_H - 0.05, PP_TILE.darkened(0.24))
	kit_ledge_ring(ring, g - 0.4, PP_PLINTH_H + 0.4, PP_PLINTH, 0.10)
	kit_ledge_ring(ring, g + 4.55, 0.22, PP_TRIM, 0.08)
	kit_cornice_ring(ring, g + PP_PAV_H - 0.45, PP_TRIM, 0.45, 0.45)
	# Courtyard-facing four-column portico and triangular pediment (facing inward along -side * axis).
	var port_u := u0 if side > 0.0 else u1
	var court_in := -(m["a"] as Vector2) * side
	var pw := _pp_front_edge(_w(port_u, v0), _w(port_u, v1), court_in)
	# Center the 9.2 m four-column portico cleanly within the courtyard face so its triangular
	# pediment tucks under the pavilion's red hipped roof without poking past the street corner.
	var port_w := minf(9.2, pw - 2.2)
	var p_lo := (pw - port_w - 1.2) if side > 0.0 else 1.2
	var p_hi := p_lo + port_w
	var p_mid := (p_lo + p_hi) * 0.5
	# Portico stylobate / steps, four white Tuscan columns, entablature, and triangular pediment.
	for k in 2:
		var sd := port_depth + 0.30 - float(k) * 0.25
		var y0 := g - 0.4 if k == 0 else g + 0.32
		var y1 := g + 0.65 if k == 1 else g + 0.32
		_kbox(p_lo - 0.15, p_hi + 0.15, -0.04, sd, y0, y1, PP_PLINTH)
	kit_colonnade(p_lo + 0.60, p_hi - 0.60, 4, port_depth - 0.30, g + 0.65, g + PP_PAV_H - 0.65,
			PP_TRIM, 0.34, Order.TUSCAN)
	_kbox(p_lo - 0.12, p_hi + 0.12, 0.08, port_depth + 0.10, g + PP_PAV_H - 0.65, g + PP_PAV_H + 0.05, PP_TRIM)
	kit_face(-1.80)
	kit_pediment(p_mid, port_w * 0.5 + 0.12, g + PP_PAV_H + 0.05, 1.85, PP_TRIM, PP_TILE,
			port_depth + 1.90, PP_RELIEF)
	kit_face(0.0)
	# Three-bay two-storey openings behind the portico columns.
	var p_bays := _spread(p_lo + 0.9, p_hi - 0.9, 3)
	kit_door(p_bays[1], g + 0.65, 2.95, 0.85, PP_TRIM, PP_DOOR_WOOD, false)
	for k in 3:
		if k != 1:
			kit_window(p_bays[k], g + 1.35, 2.25, Win.SILL, PP_TRIM, PP_PANE, 0.58)
		kit_window(p_bays[k], g + 5.30, 2.15, Win.SILL, PP_TRIM, PP_PANE, 0.58)
	_pp_set_frame(m)
	# Senatorska street face (+b): five classical two-storey bays.
	var st_w := _pp_front_edge(_w(u0, v1), _w(u1, v1), m["b"])
	var st_bays := clampi(roundi((st_w - 1.8) / 3.2), 4, 5)
	kit_window_grid(1.1, st_w - 1.1, st_bays, [g + 1.35], 2.25, Win.SILL, PP_TRIM, PP_PANE, 0.60)
	kit_window_grid(1.1, st_w - 1.1, st_bays, [g + 5.30], 2.15, Win.SILL_HEAD, PP_TRIM, PP_PANE, 0.60)
	_pp_set_frame(m)
	# Outer flank and rear face of the pavilion.
	var outer_u := u1 if side > 0.0 else u0
	for face: Array in [[_w(outer_u, v0), _w(outer_u, v1), (m["a"] as Vector2) * side],
			[_w(u0, v0), _w(u1, v0), -(m["b"] as Vector2)]]:
		var fw := _pp_front_edge(face[0], face[1], face[2])
		var fbays := maxi(2, roundi((fw - 2.0) / 3.4))
		var fcols := _spread(1.1, fw - 1.1, fbays)
		for sy: float in [g + 1.35, g + 5.30]:
			kit_ledge(0.6, fw - 0.6, sy - 0.16, 0.12, PP_TRIM, 0.08)
			kit_panes(fcols, [sy], 1.20, 2.10, PP_PANE, 0.06)
		_pp_set_frame(m)
	# Red hipped roof (+2.5 m) and chimney stack.
	var pcu := (u0 + u1) * 0.5
	var pcv := (v0 + v1) * 0.5
	_hip(pcu, pcv, (u1 - u0) * 0.5 + 0.16, (v1 - v0) * 0.5 + 0.16, g + PP_PAV_H + 0.04, PP_PAV_HIP_H, PP_TILE)
	_pp_chimney(pcu, pcv, g + PP_PAV_H + PP_PAV_HIP_H - 0.8, g + PP_PAV_H + PP_PAV_HIP_H + 1.15)


# --- Pałac Jabłonowskich (Senatorska 14, Plac Teatralny; docs/landmarks/specs/palac_jablonowskich.md) ---

## Rebuilt neo-baroque palace on Plac Teatralny opposite Teatr Wielki: long concave white front
## (three storeys over a rusticated ground floor), two projecting corner pavilions under tall
## dark grey mansards with round-top central dormers, a central risalit with four-column portico,
## arched wooden door, stone balcony, triangular pediment and attic lucarne, lower dark grey
## mansards with dormers between, a slender ~45 m clock tower with glowing dials, balustrade,
## dark grey cupola, lantern and spire behind the west pavilion, and a white five-storey courtyard
## block under a grey-green roof round an open light well (shape from 3D Tiles and LoD2, 2026-11-29).
const PJ_NAME := "Pałac Jabłonowskich"
const PJ_WALL := Color("#ecebe6")          # white neo-baroque front plaster (spec)
const PJ_BASE := Color("#dcdad3")          # rusticated ground floor (spec)
const PJ_TRIM := Color("#f4f3ef")          # white trim, frames, pilasters, cornices, lantern (spec)
const PJ_PLINTH := Color("#cbc8bf")        # stone base plinth
const PJ_ROOF := Color("#5f6468")          # dark grey mansards and tower cupola (3D Tiles 2026-11-28)
const PJ_REAR := Color("#e2e0d9")          # white-grey render of the five-storey courtyard block (3D Tiles 2026-11-29)
const PJ_REAR_PLINTH := Color("#c9c5bb")   # stone base plinth on the courtyard block
const PJ_REAR_TRIM := Color("#efede7")     # white string courses and eaves band on the courtyard block
const PJ_REAR_ROOF := Color("#6d7975")     # grey-green sheet roof round the light well (3D Tiles)
const PJ_PLANT := Color("#aeb3b6")         # mechanical plant boxes on the light well's low roof
const PJ_ATRIUM_FRAME := Color("#3b4044")  # dark steel window frames on the courtyard block
const PJ_GLASS := Color("#4a5660")         # window glass (spec)
const PJ_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # glass tones
const PJ_DOOR := Color("#6b4a32")          # main arched wooden door (spec)
const PJ_DOOR_GLOW := Color("#ffd9a0")     # warm night glow at the main entrance arch
const PJ_CLOCK_FACE := Color("#f6f2e2")    # white clock face, softly lit at night via M_LAMP
const PJ_CLOCK_INK := Color("#242428")     # dark clock hands and cardinal marks
const PJ_SPIRE := Color("#3a4042")         # dark metal tower spire
const PJ_RELIEF := Color("#dedcd4")        # shaded tympanum relief panel
const PJ_FRONT_H := 14.0                   # main wing eaves height
const PJ_PAV_H := 15.5                     # corner pavilion attic top height
const PJ_PAV_MANSARD_H := 9.5              # steep corner pavilion mansard rise (LoD2 tops about 25 m)
const PJ_MID_MANSARD_H := 11.5             # middle wing mansard rise (LoD2 ridge about 25.5-26 m)
const PJ_REAR_H := 15.0                    # courtyard block eaves (LoD2: walls 15 m, roof 18 m, light well 3 m)
const PJ_REAR_ROOF_H := 18.0               # courtyard block roof top
const PJ_WELL_H := 3.0                     # low roof at the bottom of the light well
const PJ_WELL_FLOOR := Color("#4b4f4e")    # dark felt of that low roof, so the well reads as a pit from above
const PJ_TOWER_TOP := 34.0                 # clock tower square shaft top


## Finds Pałac Jabłonowskich's OSM outline and registers the `jablonowskich` site with a 0.5 m
## outward zone offset so the map's plain 14 m prism is replaced cleanly.
func _find_jablonowskich() -> void:
	var raw := _landmark(PJ_NAME)
	if raw.size() < 3:
		push_error("jablonowskich: landmark outline '%s' is missing from centrum.json" % PJ_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("jablonowskich", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "jablonowskich":
		sites[-1]["raw"] = raw


## Builds Pałac Jabłonowskich from its mapped outline: concave white neo-baroque front with
## rusticated ground floor, central risalit and portico, two tall-mansard corner pavilions,
## lower mansards with dormers, ~45 m clock tower behind the west pavilion, pale-yellow rear
## wings round a paved courtyard, and full outline collision.
func _build_jablonowskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _pj_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_pj_set_frame(m)
	_pj_front_wing(m, g)
	_pj_risalit(m, g)
	_pj_mansard(m, g)
	for side: float in [-1.0, 1.0]:
		_pj_pavilion(m, side, g)
	_pj_tower(m, g)
	_pj_rear_wings(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores the palace's main local frame (+u West-to-East along Senatorska, +v SE toward Plac Teatralny).
func _pj_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives the palace symmetry frame and measures the central front, angled wings, corner pavilions,
## and rear courtyard wings directly from the OSM outline vertices.
func _pj_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := kit_ccw(raw)
	var n := poly.size()
	var want_se := Vector2(0.52, 0.85).normalized()
	var best_i := -1
	var best_l := 0.0
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ln := a.distance_to(b)
		if ln > 20.0 and _out(poly, a, b).dot(want_se) > 0.85 and ln > best_l:
			best_l = ln
			best_i = i
	if best_i < 0:
		return {}
	var ea := poly[best_i]
	var eb := poly[(best_i + 1) % n]
	var out_b := _out(poly, ea, eb)
	var axis_a := Vector2(out_b.y, -out_b.x)
	var origin := (ea + eb) * 0.5
	_o = origin
	_a = axis_a
	_b = out_b
	var loc: Array[Vector2] = []
	for p in poly:
		loc.append(_local(p))
	var mid_hw := best_l * 0.5
	var wp_u0 := INF
	var wp_u1 := -INF
	var wp_v0 := INF
	var wp_v1 := -INF
	var wp_v_in := 6.80
	var ep_u0 := INF
	var ep_u1 := -INF
	var ep_u_back := 32.38
	var ep_v0 := INF
	var ep_v1 := -INF
	var ep_v_in := 6.68
	var rear_u0 := INF
	var rear_u1 := -INF
	var rear_v_front := -INF
	var rear_v_back := INF
	var rear_v_mid := -49.10
	var rear_back_u0 := INF
	var rear_back_u1 := -INF
	for l in loc:
		if l.x < -16.0 and l.y > -4.0:
			wp_u0 = minf(wp_u0, l.x)
			wp_u1 = maxf(wp_u1, l.x)
			wp_v0 = minf(wp_v0, l.y)
			wp_v1 = maxf(wp_v1, l.y)
			if l.x > -21.0 and l.y > 4.0 and l.y < 9.0:
				wp_v_in = l.y
		elif l.x > 16.0 and l.y > -5.0:
			ep_u0 = minf(ep_u0, l.x)
			ep_u1 = maxf(ep_u1, l.x)
			ep_v0 = minf(ep_v0, l.y)
			ep_v1 = maxf(ep_v1, l.y)
			if l.x > 30.0 and l.y < 0.0:
				ep_u_back = l.x
			if l.x < 21.0 and l.y > 4.0 and l.y < 9.0:
				ep_v_in = l.y
		if l.y < -14.5:
			rear_u0 = minf(rear_u0, l.x)
			rear_u1 = maxf(rear_u1, l.x)
			rear_v_front = maxf(rear_v_front, l.y)
			rear_v_back = minf(rear_v_back, l.y)
			if l.y < -52.0:
				rear_back_u0 = minf(rear_back_u0, l.x)
				rear_back_u1 = maxf(rear_back_u1, l.x)
			elif l.y < -46.0 and l.y > -51.5:
				rear_v_mid = l.y
	return {
		"o": origin, "a": axis_a, "b": out_b,
		"mid_hw": mid_hw,
		"wp_u0": wp_u0, "wp_u1": wp_u1, "wp_v0": wp_v0, "wp_v1": wp_v1, "wp_v_in": wp_v_in,
		"ep_u0": ep_u0, "ep_u1": ep_u1, "ep_u_back": ep_u_back,
		"ep_v0": ep_v0, "ep_v1": ep_v1, "ep_v_in": ep_v_in,
		"rear_u0": rear_u0, "rear_u1": rear_u1,
		"rear_v_front": minf(rear_v_front, -15.10),
		"rear_v_mid": rear_v_mid, "rear_v_back": rear_v_back,
		"rear_back_u0": rear_back_u0, "rear_back_u1": rear_back_u1,
		"ris_hw": 5.5,
	}


## One of four close glass tones for a window, by a stable hash of its column and floor (lean-kit
## refit 2026-11-28).
func _pj_glass(c: int, r: int) -> Color:
	return PJ_GLASSES[absi(hash(Vector2i(c, r))) % PJ_GLASSES.size()]


## Draws horizontal rustication bands (kit_bands) only on the wall piers between openings so the
## grooves never overlap window panes or doors.
func _pj_rusticate_piers(u0: float, u1: float, centres: Array, gap_hw: float, y0: float, y1: float) -> void:
	var cur := u0
	for c_var in centres:
		var c := float(c_var)
		var stop := c - gap_hw
		if stop - cur > 0.35:
			kit_bands(cur + 0.08, stop - 0.08, y0, y1, 1.35, PJ_BASE)
		cur = maxf(cur, c + gap_hw)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.35, PJ_BASE)


## Builds a white neo-baroque roof frontispiece / central dormer gable using kit_round_window and
## kit_pediment, rooted cleanly into the mansard slope behind it.
func _pj_attic_gable(cu: float, y0: float, hw: float, h: float, depth: float) -> void:
	_kbox(cu - hw, cu + hw, -depth, 0.06, y0 - 0.20, y0 + h, PJ_TRIM)
	_kbox(cu - hw - 0.14, cu + hw + 0.14, -depth - 0.04, 0.16, y0 + h, y0 + h + 0.22, PJ_TRIM)
	# Flanking narrow scroll shoulders at the base of the lucarne.
	for s: float in [-1.0, 1.0]:
		_kbox(cu + s * (hw + 0.32) - 0.32, cu + s * (hw + 0.32) + 0.32,
				-depth * 0.55, 0.04, y0 - 0.10, y0 + h * 0.45, PJ_TRIM)
	kit_round_window(_w(cu, 0.06), _a, _b, y0 + 0.35, y0 + h - 0.92, minf(0.66, hw * 0.44), PJ_TRIM, PJ_GLASS)
	kit_face(-depth)
	kit_pediment(cu, hw + 0.16, y0 + h + 0.22, hw * 0.65, PJ_TRIM, PJ_ROOF, depth + 0.18, PJ_RELIEF)
	kit_face(0.0)


## Builds the concave central front wing (0 - 14.0 m) between the two corner pavilions: rusticated
## ground floor (0 - 5.0 m), white upper storeys (5.0 - 14.0 m), string courses, main cornice,
## flanking window grids with pedimented first floor and iron balconies, and rear courtyard panes.
func _pj_front_wing(m: Dictionary, g: float) -> void:
	_pj_set_frame(m)
	var mid_hw: float = m["mid_hw"]
	var wp_u1: float = m["wp_u1"]
	var wp_v0: float = m["wp_v0"]
	var wp_v_in: float = m["wp_v_in"]
	var ep_u0: float = m["ep_u0"]
	var ep_v0: float = m["ep_v0"]
	var ep_v_in: float = m["ep_v_in"]
	var rv: float = m["rear_v_front"]
	var ru0: float = m["rear_u0"]
	var ru1: float = m["rear_u1"]
	var ris_hw: float = m["ris_hw"]
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_lpoly([
		[wp_u1, wp_v_in], [-mid_hw, 0.0], [mid_hw, 0.0], [ep_u0, ep_v_in],
		[ep_u0, ep_v0], [ep_u0 + 10.2, ep_v0], [ru1 - 0.4, rv + 1.0], [ru1 - 0.4, rv],
		[ru0 + 0.4, rv], [ru0 + 0.4, rv + 1.0], [wp_u1 - 10.9, wp_v0], [wp_u1, wp_v0],
	]))
	_prism(ring, g - 0.5, g + 5.0, PJ_BASE, none, M_STONE)
	_prism(ring, g + 5.0, g + PJ_FRONT_H, PJ_WALL, none, M_STONE)
	_cap(ring, g + PJ_FRONT_H - 0.05, PJ_ROOF.darkened(0.24))
	var sy0 := g + 1.35
	var sy1 := g + 5.65
	var sy2 := g + 10.25
	var h0 := 2.45
	var h1 := 2.60
	var h2 := 2.25
	# Central straight front flanking spans (outside the central risalit).
	var w_mid := kit_front_out(_w(-mid_hw, 0.0), _w(mid_hw, 0.0), m["b"])
	var cu := w_mid * 0.5
	var flank_spans := [
		[0.06, cu - ris_hw - 0.06, 1],
		[cu + ris_hw + 0.06, w_mid - 0.06, 0],
	]
	for span: Array in flank_spans:
		var u0: float = span[0]
		var u1: float = span[1]
		var bal_idx: int = span[2]
		kit_ledge(u0, u1, g - 0.4, 1.12, PJ_PLINTH, 0.10)
		kit_ledge(u0, u1, g + 4.88, 0.22, PJ_TRIM, 0.09)
		kit_ledge(u0, u1, g + 9.70, 0.16, PJ_TRIM, 0.07)
		kit_cornice(u0 + 0.50, u1 - 0.50, g + PJ_FRONT_H - 0.45, PJ_TRIM, 0.45, 0.50)
		var bays := kit_window_grid(u0 + 0.65, u1 - 0.65, 2, [sy0], h0, Win.SILL, PJ_TRIM, PJ_GLASS, 0.66)
		kit_window_grid(u0 + 0.65, u1 - 0.65, 2, [sy1], h1, Win.PEDIMENT, PJ_TRIM, PJ_GLASS, 0.68)
		kit_window_grid(u0 + 0.65, u1 - 0.65, 2, [sy2], h2, Win.SILL, PJ_TRIM, PJ_GLASS, 0.64)
		_pj_rusticate_piers(u0 + 0.10, u1 - 0.10, bays, 0.98, g + 0.72, g + 4.80)
		kit_balcony(bays[bal_idx], sy1, 0.74, Balcony.IRON, PAL_IRON, PJ_TRIM, 0.60)
	_pj_set_frame(m)
	# Two angled transition wings linking the central straight front to the corner pavilions.
	var angled := [
		[_w(wp_u1, wp_v_in), _w(-mid_hw, 0.0)],
		[_w(mid_hw, 0.0), _w(ep_u0, ep_v_in)],
	]
	for seg: Array in angled:
		var a_pt: Vector2 = seg[0]
		var b_pt: Vector2 = seg[1]
		var d := (b_pt - a_pt).normalized()
		var out_n := Vector2(-d.y, d.x)
		if out_n.dot(m["b"]) < 0.0:
			out_n = -out_n
		var wa := kit_front_out(a_pt, b_pt, out_n)
		kit_ledge(0.08, wa - 0.08, g - 0.4, 1.12, PJ_PLINTH, 0.09)
		kit_ledge(0.08, wa - 0.08, g + 4.88, 0.22, PJ_TRIM, 0.08)
		kit_ledge(0.08, wa - 0.08, g + 9.70, 0.16, PJ_TRIM, 0.07)
		kit_cornice(0.56, wa - 0.56, g + PJ_FRONT_H - 0.45, PJ_TRIM, 0.45, 0.48)
		var abays := kit_window_grid(0.85, wa - 0.85, 2, [sy0], h0, Win.SILL, PJ_TRIM, PJ_GLASS, 0.66)
		kit_window_grid(0.85, wa - 0.85, 2, [sy1], h1, Win.PEDIMENT, PJ_TRIM, PJ_GLASS, 0.68)
		kit_window_grid(0.85, wa - 0.85, 2, [sy2], h2, Win.SILL, PJ_TRIM, PJ_GLASS, 0.64)
		_pj_rusticate_piers(0.12, wa - 0.12, abays, 0.98, g + 0.72, g + 4.80)
		_pj_set_frame(m)
	# Two diagonal rear shoulder walls linking the corner pavilions back to the rear modern blocks
	# (the front wing's back wall closes the light well on the Senatorska side).
	var shoulders := [
		[_w(ep_u0 + 10.2, ep_v0), _w(ru1 - 0.4, rv + 1.0), 1.0],
		[_w(ru0 + 0.4, rv + 1.0), _w(wp_u1 - 10.9, wp_v0), -1.0],
	]
	for sh: Array in shoulders:
		var p0: Vector2 = sh[0]
		var p1: Vector2 = sh[1]
		var side_s: float = sh[2]
		var d := (p1 - p0).normalized()
		var out_n := Vector2(-d.y, d.x)
		if out_n.dot((m["a"] as Vector2) * side_s - (m["b"] as Vector2)) < 0.0:
			out_n = -out_n
		var ws := kit_front_out(p0, p1, out_n)
		var scols := _spread(1.4, ws - 1.4, 3)
		kit_ledge(0.35, ws - 0.35, g + 4.88, 0.18, PJ_TRIM, 0.08)
		kit_ledge(0.35, ws - 0.35, g + 9.70, 0.14, PJ_TRIM, 0.07)
		kit_ledge(0.35, ws - 0.35, g + PJ_FRONT_H - 0.38, 0.32, PJ_TRIM, 0.24)
		for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
			kit_panes(scols, [float(row[0])], 1.25, float(row[1]), PJ_GLASS, 0.06)
		_pj_set_frame(m)


## Builds the central risalit projecting 1.0 m forward of the central front: entrance steps, four
## Tuscan portico columns, arched wooden main door with warm night glow, first-floor stone balcony,
## four giant upper pilasters, three bays of pedimented/framed windows, 3.0 m triangular pediment,
## and the neo-baroque arched attic lucarne behind it.
func _pj_risalit(m: Dictionary, g: float) -> void:
	_pj_set_frame(m)
	var ris_hw: float = m["ris_hw"]
	var w := kit_front_out(_w(-ris_hw, 0.0), _w(ris_hw, 0.0), m["b"])
	var cu := w * 0.5
	var proj := 1.0
	# Projecting risalit mass (1.0 m forward of v = 0.0, tucked 10 cm behind into the main wall).
	_kbox(0.0, w, -0.10, proj, g - 0.5, g + 5.0, PJ_BASE)
	_kbox(0.0, w, -0.10, proj, g + 5.0, g + PJ_FRONT_H, PJ_WALL)
	kit_face(proj)
	kit_ledge(-0.04, w + 0.04, g + 9.72, 0.18, PJ_TRIM, 0.08)
	kit_cornice(0.45, w - 0.45, g + PJ_FRONT_H - 0.45, PJ_TRIM, 0.48, 0.56)
	# Four-column entrance portico in front of the main arched door, carrying the first-floor balcony.
	var port_d := 2.10
	var step_top := g + 0.45
	_kbox(0.10, w - 0.10, proj + 0.04, proj + port_d + 0.45, g - 0.4, g + 0.22, PJ_PLINTH)
	_kbox(0.28, w - 0.28, proj + 0.04, proj + port_d + 0.20, g + 0.22, step_top, PJ_PLINTH)
	kit_colonnade(1.05, w - 1.05, 4, proj + port_d - 0.32, step_top, g + 4.48, PJ_TRIM, 0.34, Order.TUSCAN)
	_kbox(0.18, w - 0.18, proj + 0.04, proj + port_d + 0.12, g + 4.48, g + 5.04, PJ_TRIM)
	# Stone balustrade crowning the portico balcony (front and two side returns).
	kit_face(proj + port_d + 0.02)
	kit_attic(0.25, w - 0.25, g + 5.04, PJ_TRIM, 0.96, Attic.BALUSTRADE)
	for s_u: float in [0.36, w - 0.36]:
		_kbox(s_u - 0.14, s_u + 0.14, proj + 0.08, proj + port_d - 0.18, g + 5.04, g + 5.24, PJ_TRIM)
		_kbox(s_u - 0.10, s_u + 0.10, proj + 0.08, proj + port_d - 0.18, g + 5.24, g + 5.80, PJ_TRIM.darkened(0.12))
		_kbox(s_u - 0.14, s_u + 0.14, proj + 0.08, proj + port_d - 0.18, g + 5.80, g + 6.00, PJ_TRIM)
	kit_face(proj)
	# Main arched wooden door with warm night glow inside the arch head and flanking entrance lamps.
	kit_door(cu, step_top, 3.65, 1.15, PJ_TRIM, PJ_DOOR, true)
	var keep := _mode
	_mode = M_PAVILION
	_arch_panel(_w(cu, proj), _a, _b, 0.96, step_top + 2.35, step_top + 2.55, PJ_DOOR_GLOW, 0.11, M_PAVILION)
	_mode = M_LAMP
	for su: float in [-1.62, 1.62]:
		_kbox(cu + su - 0.12, cu + su + 0.12, proj + 0.02, proj + 0.22, g + 2.40, g + 2.95, PJ_DOOR_GLOW, M_LAMP)
	_mode = keep
	# Three-bay openings on the risalit behind the portico and across the two upper storeys.
	var bays := _spread(1.1, w - 1.1, 3)
	for k in 3:
		var bu: float = bays[k]
		if k != 1:
			kit_window(bu, g + 1.35, 2.45, Win.SILL, PJ_TRIM, PJ_GLASS, 0.62)
		kit_window(bu, g + 5.65, 2.60, Win.PEDIMENT, PJ_TRIM, PJ_GLASS, 0.68)
		kit_window(bu, g + 10.25, 2.25, Win.SILL_HEAD, PJ_TRIM, PJ_GLASS, 0.64)
	# Four giant white pilasters framing the three upper bays of the central risalit.
	for pu: float in [0.55, cu - 1.72, cu + 1.72, w - 0.55]:
		kit_pilaster(pu, g + 5.06, g + PJ_FRONT_H - 0.45, PJ_TRIM, 0.64, 0.15)
	# 3.0 m triangular pediment crowning the risalit (14.03 - 17.03 m) returning into the mansard.
	kit_face(-1.80)
	kit_pediment(cu, ris_hw + 0.25, g + PJ_FRONT_H + 0.03, 3.0, PJ_TRIM, PJ_ROOF, proj + 2.30, PJ_RELIEF)
	# Signature neo-baroque arched attic lucarne rising behind the triangular pediment.
	kit_face(0.0)
	_pj_attic_gable(cu, g + PJ_FRONT_H + 1.30, 1.95, 2.95, 2.60)
	_pj_set_frame(m)


## Builds the lower grey-green mansard (4.5 m rise to 18.5 m) over the concave central wing and
## places kit_dormer windows along the front, angled, and rear slopes.
func _pj_mansard(m: Dictionary, g: float) -> void:
	_pj_set_frame(m)
	_mode = M_STONE
	var mid_hw: float = m["mid_hw"]
	var wp_u1: float = m["wp_u1"]
	var wp_v0: float = m["wp_v0"]
	var wp_v_in: float = m["wp_v_in"]
	var ep_u0: float = m["ep_u0"]
	var ep_v0: float = m["ep_v0"]
	var ep_v_in: float = m["ep_v_in"]
	var rv: float = m["rear_v_front"]
	var ru0: float = m["rear_u0"]
	var ru1: float = m["rear_u1"]
	var ris_hw: float = m["ris_hw"]
	var eave := g + PJ_FRONT_H + 0.03
	var curb := eave + 7.00
	var top := g + PJ_FRONT_H + PJ_MID_MANSARD_H
	var m0 := kit_ccw(_lpoly([
		[wp_u1 + 0.08, wp_v_in - 0.08], [-mid_hw, -0.05], [mid_hw, -0.05], [ep_u0 - 0.08, ep_v_in - 0.08],
		[ep_u0 - 0.08, rv + 0.12], [wp_u1 + 0.08, rv + 0.12],
	]))
	var m1 := _inset_ring(m0, 2.60)
	var m2 := _inset_ring(m0, 4.80)
	_slope(m0, m0, eave, m1, curb, PJ_ROOF)
	_slope(m0, m1, curb, m2, top, PJ_ROOF.lightened(0.05))
	_cap(m2, top, PJ_ROOF.darkened(0.06))
	# Pitched grey-green mansard skirts over both diagonal rear shoulders so no flat wedges show from above.
	var sh_e := kit_ccw(_lpoly([
		[ep_u0 + 0.04, ep_v0 - 0.06], [ep_u0 + 9.9, ep_v0 - 0.06],
		[ru1 - 0.55, rv + 0.20], [ep_u0 + 0.04, rv + 0.20],
	]))
	var sh_e1 := _inset_ring(sh_e, 1.10)
	_slope(sh_e, sh_e, eave + 0.04, sh_e1, eave + 3.40, PJ_ROOF)
	_cap(sh_e1, eave + 3.40, PJ_ROOF.darkened(0.06))
	var sh_w := kit_ccw(_lpoly([
		[wp_u1 - 10.6, wp_v0 - 0.06], [wp_u1 - 0.04, wp_v0 - 0.06],
		[wp_u1 - 0.04, rv + 0.20], [ru0 + 0.55, rv + 0.20],
	]))
	var sh_w1 := _inset_ring(sh_w, 1.10)
	_slope(sh_w, sh_w, eave + 0.04, sh_w1, eave + 3.40, PJ_ROOF)
	_cap(sh_w1, eave + 3.40, PJ_ROOF.darkened(0.06))
	# Rows of dormers on the steep lower mansard slopes (front wings, angled wings, rear slope).
	var front_dir: Vector2 = m["b"]
	var dorm_y := eave + 0.72
	for span: Array in [[-mid_hw + 0.8, -ris_hw - 0.8, 2], [ris_hw + 0.8, mid_hw - 0.8, 2]]:
		for du: float in _spread(float(span[0]), float(span[1]), int(span[2])):
			kit_dormer(_w(du, -0.35), front_dir, dorm_y, PJ_TRIM, PJ_TRIM, PJ_GLASS)
	for seg: Array in [[_w(wp_u1, wp_v_in), _w(-mid_hw, 0.0)], [_w(mid_hw, 0.0), _w(ep_u0, ep_v_in)]]:
		var a_pt: Vector2 = seg[0]
		var b_pt: Vector2 = seg[1]
		var d := (b_pt - a_pt).normalized()
		var out_n := Vector2(-d.y, d.x)
		if out_n.dot(front_dir) < 0.0:
			out_n = -out_n
		kit_dormer((a_pt + b_pt) * 0.5 - out_n * 0.35, out_n, dorm_y, PJ_TRIM, PJ_TRIM, PJ_GLASS)


## Builds one projecting corner pavilion (West: side = -1.0, East: side = +1.0): rusticated ground
## floor, two tall upper storeys with pilasters, pedimented first-floor windows and central stone
## balcony, elevated cornice and attic parapet to 15.5 m, steep 6.0 m grey-green mansard with a
## prominent round-top central dormer gable, and flank dormers.
func _pj_pavilion(m: Dictionary, side: float, g: float) -> void:
	_pj_set_frame(m)
	var u0: float = m["wp_u0"] if side < 0.0 else m["ep_u0"]
	var u1: float = m["wp_u1"] if side < 0.0 else m["ep_u1"]
	var v0: float = m["wp_v0"] if side < 0.0 else m["ep_v0"]
	var v1: float = m["wp_v1"] if side < 0.0 else m["ep_v1"]
	var v_in: float = m["wp_v_in"] if side < 0.0 else m["ep_v_in"]
	var u_back_out: float = u0 if side < 0.0 else float(m["ep_u_back"])
	var none := Color(0, 0, 0, 0)
	var ring: PackedVector2Array
	if side < 0.0:
		ring = kit_ccw(_lpoly([[u0, v0], [u1, v0], [u1, v1], [u0, v1]]))
	else:
		ring = kit_ccw(_lpoly([[u0, v0], [u_back_out, v0], [u1, v1], [u0, v1]]))
	_prism(ring, g - 0.5, g + 5.0, PJ_BASE, none, M_STONE)
	_prism(ring, g + 5.0, g + PJ_PAV_H, PJ_WALL, none, M_STONE)
	_cap(ring, g + PJ_PAV_H - 0.06, PJ_ROOF.darkened(0.24))
	kit_ledge_ring(ring, g - 0.4, 1.15, PJ_PLINTH, 0.11)
	kit_ledge_ring(ring, g + 4.92, 0.24, PJ_TRIM, 0.11)
	kit_ledge_ring(ring, g + 9.78, 0.18, PJ_TRIM, 0.08)
	kit_cornice_ring(ring, g + 14.20, PJ_TRIM, 0.50, 0.56)
	kit_ledge_ring(ring, g + PJ_PAV_H - 0.18, 0.18, PJ_TRIM, 0.16)
	var sy0 := g + 1.40
	var sy1 := g + 5.75
	var sy2 := g + 10.45
	var h0 := 2.48
	var h1 := 2.75
	var h2 := 2.25
	# Senatorska front face: three grand bays, pilasters, central stone balcony, pedimented first floor.
	var wf := kit_front_out(_w(u0, v1), _w(u1, v1), m["b"])
	var fbays := kit_window_grid(1.45, wf - 1.45, 3, [sy0], h0, Win.SILL_HEAD, PJ_TRIM, PJ_GLASS, 0.72)
	kit_window_grid(1.45, wf - 1.45, 3, [sy1], h1, Win.PEDIMENT, PJ_TRIM, PJ_GLASS, 0.74)
	kit_window_grid(1.45, wf - 1.45, 3, [sy2], h2, Win.SILL_HEAD, PJ_TRIM, PJ_GLASS, 0.70)
	_pj_rusticate_piers(0.18, wf - 0.18, fbays, 1.05, g + 0.75, g + 4.86)
	kit_balcony(fbays[1], sy1, 2.35, Balcony.STONE, PJ_TRIM, PJ_TRIM, 1.05)
	for pu: float in [0.58, (fbays[0] + fbays[1]) * 0.5, (fbays[1] + fbays[2]) * 0.5, wf - 0.58]:
		kit_pilaster(pu, g + 5.18, g + 13.80, PJ_TRIM, 0.66, 0.15)
	# Prominent white round-top central dormer gable breaking into the steep pavilion mansard.
	_pj_attic_gable(wf * 0.5, g + PJ_PAV_H + 0.04, 2.25, 3.35, 3.10)
	_pj_set_frame(m)
	# Inner forecourt return face (exposed between v_in and v1).
	var in_u := u1 if side < 0.0 else u0
	var in_out := -(m["a"] as Vector2) * side
	var wi := kit_front_out(_w(in_u, v_in + 0.15), _w(in_u, v1), in_out)
	var ibays := kit_window_grid(0.85, wi - 0.85, 2, [sy0], h0, Win.SILL, PJ_TRIM, PJ_GLASS, 0.62)
	kit_window_grid(0.85, wi - 0.85, 2, [sy1], h1, Win.SILL_HEAD, PJ_TRIM, PJ_GLASS, 0.64)
	kit_window_grid(0.85, wi - 0.85, 2, [sy2], h2, Win.SILL, PJ_TRIM, PJ_GLASS, 0.60)
	_pj_rusticate_piers(0.14, wi - 0.14, ibays, 0.94, g + 0.75, g + 4.86)
	_pj_set_frame(m)
	# Outer flank face: four rhythmic window bays with sill bands.
	var p_out0 := _w(u0, v0) if side < 0.0 else _w(u_back_out, v0)
	var p_out1 := _w(u0, v1) if side < 0.0 else _w(u1, v1)
	var d_out := (p_out1 - p_out0).normalized()
	var n_out := Vector2(-d_out.y, d_out.x)
	if n_out.dot((m["a"] as Vector2) * side) < 0.0:
		n_out = -n_out
	var wo := kit_front_out(p_out0, p_out1, n_out)
	var ocols := _spread(1.4, wo - 1.4, 4)
	for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
		kit_ledge(0.6, wo - 0.6, float(row[0]) - 0.18, 0.14, PJ_TRIM, 0.10)
		kit_panes(ocols, [float(row[0])], 1.32, float(row[1]), PJ_GLASS, 0.06)
	_pj_set_frame(m)
	# Steep 9.5 m grey mansard roof over the corner pavilion (15.5 - 25.0 m, LoD2 2026-11-29).
	_mode = M_STONE
	var eave := g + PJ_PAV_H + 0.03
	var curb := eave + 7.20
	var top := g + PJ_PAV_H + PJ_PAV_MANSARD_H
	var m0 := _inset_ring(ring, 0.16)
	var m1 := _inset_ring(ring, 3.10)
	var m2 := _inset_ring(ring, 5.40)
	_slope(m0, m0, eave, m1, curb, PJ_ROOF)
	_slope(m0, m1, curb, m2, top, PJ_ROOF.lightened(0.06))
	_cap(m2, top, PJ_ROOF.darkened(0.06))
	kit_ledge_ring(m1, curb - 0.10, 0.18, PJ_TRIM.darkened(0.08), 0.10)
	# Central kit_dormer on the outer flank slope of the pavilion mansard.
	var dp := p_out0.lerp(p_out1, 0.55) - n_out * 0.60
	kit_dormer(dp, n_out, eave + 0.90, PJ_TRIM, PJ_TRIM, PJ_GLASS)


## Builds the ~45 m clock tower rising behind the west corner pavilion (toward Teatr Wielki):
## 7 x 7 m white square shaft with corner pilasters, arched belfry windows, four softly glowing
## clock faces with dark hands, overhanging cornice and balustrade at 34 m, grey-green baroque
## cupola, white octagonal kit_lantern, and slender dark spire to ~45.4 m.
func _pj_tower(m: Dictionary, g: float) -> void:
	_pj_set_frame(m)
	var wp_u0: float = m["wp_u0"]
	var wp_u1: float = m["wp_u1"]
	var wp_v0: float = m["wp_v0"]
	var tu := (wp_u0 + wp_u1) * 0.5 - 0.9
	var tv := wp_v0 + 4.1
	var h := 3.5
	var ring := kit_ccw(_rect(tu, tv, h, h))
	# Square shaft rooted inside the west pavilion up to 34.0 m.
	_prism(ring, g + 13.0, g + PJ_TOWER_TOP, PJ_WALL, PJ_ROOF.darkened(0.20), M_STONE, M_STONE)
	# Four corner pilasters and horizontal stage string courses.
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(tu + su * h, tv + sv * h, 0.34, 0.34, g + 18.0, g + PJ_TOWER_TOP - 0.60, PJ_TRIM, M_STONE, PJ_TRIM)
	kit_ledge_ring(ring, g + 22.8, 0.28, PJ_TRIM, 0.18)
	kit_ledge_ring(ring, g + 27.6, 0.28, PJ_TRIM, 0.18)
	kit_cornice_ring(ring, g + PJ_TOWER_TOP - 0.55, PJ_TRIM, 0.55, 0.65)
	# Belfry arched windows (middle stage) and glowing clock faces (upper stage) on all four faces.
	var faces := [
		[Vector2(0.0, 1.0), m["b"] as Vector2, m["a"] as Vector2],
		[Vector2(0.0, -1.0), -(m["b"] as Vector2), -(m["a"] as Vector2)],
		[Vector2(1.0, 0.0), m["a"] as Vector2, -(m["b"] as Vector2)],
		[Vector2(-1.0, 0.0), -(m["a"] as Vector2), m["b"] as Vector2],
	]
	for f: Array in faces:
		var fv: Vector2 = f[0]
		var out_n: Vector2 = f[1]
		var along: Vector2 = f[2]
		var fc := _w(tu + fv.x * h, tv + fv.y * h)
		kit_round_window(fc, along, out_n, g + 23.6, g + 25.5, 0.72, PJ_TRIM, PJ_GLASS)
		_pj_clock_face(fc, g + 30.6, out_n, 1.58)
	# Balustraded gallery around the 34.0 m tower top (kit_attic on all four sides + corner piers).
	var gal_h := 3.72
	for f: Array in faces:
		var fv: Vector2 = f[0]
		var out_n: Vector2 = f[1]
		var along: Vector2 = f[2]
		var fc := _w(tu + fv.x * gal_h, tv + fv.y * gal_h)
		var gw := kit_front_out(fc - along * (gal_h - 0.36), fc + along * (gal_h - 0.36), out_n)
		kit_attic(0.0, gw, g + PJ_TOWER_TOP, PJ_TRIM, 1.08, Attic.BALUSTRADE)
		_pj_set_frame(m)
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			_lbox(tu + su * gal_h, tv + sv * gal_h, 0.32, 0.32, g + PJ_TOWER_TOP, g + PJ_TOWER_TOP + 1.32, PJ_TRIM)
	# Baroque grey-green copper cupola (34.0 - 38.6 m) rising to the octagonal white lantern.
	_mode = M_STONE
	var c := _w(tu, tv)
	var prof := [[2.95, 34.0], [3.20, 35.3], [2.55, 36.7], [1.75, 37.9], [1.45, 38.6]]
	for k in prof.size() - 1:
		_frustum(_circle(c, float(prof[k][0]), 8), g + float(prof[k][1]),
				_circle(c, float(prof[k + 1][0]), 8), g + float(prof[k + 1][1]),
				PJ_ROOF.lightened(0.02 * k), PJ_ROOF.darkened(0.05))
	# White octagonal lantern (kit_lantern: 38.6 - 42.2 m), upper bulb cap, and bold dark spire (~46.4 m).
	kit_lantern(tu, tv, g + 38.6, 3.6, 1.42, PJ_TRIM, PJ_ROOF, PJ_GLASS, 8)
	_mode = M_STONE
	_frustum(_circle(c, 1.25, 8), g + 41.7, _circle(c, 0.85, 8), g + 42.7, PJ_ROOF.darkened(0.04))
	_frustum(_circle(c, 0.85, 8), g + 42.7, _circle(c, 0.28, 8), g + 43.4, PJ_ROOF)
	_frustum(_circle(c, 0.28, 6), g + 43.3, _circle(c, 0.08, 6), g + 46.4, PJ_SPIRE, PJ_SPIRE)
	_prism(_circle(c, 0.32, 6), g + 44.3, g + 44.85, PAL_GOLD, PAL_GOLD, M_STONE, M_STONE)


## Draws one tower clock face at plan point `c` and height `y` facing `n`: a dark contrast rim,
## a softly glowing M_LAMP dial face, four dark cardinal marks, and bold dark hour/minute hands.
func _pj_clock_face(c: Vector2, y: float, n: Vector2, r: float) -> void:
	var n3 := Vector3(n.x, 0.0, n.y)
	var side := Vector2(-n.y, n.x)
	var s3 := Vector3(side.x, 0.0, side.y)
	var base := Vector3(c.x, y, c.y)
	var keep := _mode
	_mode = M_STONE
	_disc(base + n3 * 0.04, n3, r * 1.15, 12, PJ_SPIRE)
	_mode = M_LAMP
	_disc(base + n3 * 0.08, n3, r, 12, PJ_CLOCK_FACE)
	_mode = M_STONE
	# Four dark cardinal hour ticks (12, 3, 6, 9) and hands at ten past ten, spaced cleanly off the dial.
	var tick_base := base + n3 * 0.115
	for k in 4:
		var ang := TAU * float(k) / 4.0
		var dir := s3 * cos(ang) + Vector3.UP * sin(ang)
		var perp := Vector3(dir.x, dir.y, dir.z).cross(n3).normalized() * 0.09
		var p0 := tick_base + dir * (r * 0.68)
		var p1 := tick_base + dir * (r * 0.92)
		_quad(p0 - perp, p1 - perp, p1 + perp, p0 + perp, n3, PJ_CLOCK_INK)
	var h_base := base + n3 * 0.14
	for hand: Array in [[0.55, 0.83, r * 0.58, 0.10, 0.0], [-0.50, 0.87, r * 0.82, 0.075, 0.03]]:
		var dir := (s3 * float(hand[0]) + Vector3.UP * float(hand[1])).normalized()
		var wide := dir.cross(n3).normalized() * float(hand[3])
		var mid := h_base + n3 * float(hand[4])
		var tip := mid + dir * float(hand[2])
		_quad(mid - wide, mid + wide, tip + wide * 0.38, tip - wide * 0.38, n3, PJ_CLOCK_INK)
	_mode = keep


## Builds the five-storey courtyard block behind the palace (3D Tiles and LoD2, 2026-11-29): white-grey
## walls to 15 m under a grey-green sheet roof that rises to 18 m on its outer faces, round an open
## light well whose floor is a low roof at 3 m with plant boxes. The front wing's tall mansard closes
## the well on the Senatorska side. The glass vault seen next door belongs to the neighbouring block.
func _pj_rear_wings(m: Dictionary, g: float) -> void:
	_pj_set_frame(m)
	var ru0: float = m["rear_u0"]
	var ru1: float = m["rear_u1"]
	var rv_f: float = m["rear_v_front"]
	var rv_mid: float = m["rear_v_mid"]
	var rv_b: float = m["rear_v_back"]
	var rb_u0: float = m["rear_back_u0"]
	var rb_u1: float = m["rear_back_u1"]
	var ct_u0 := ru0 + 10.0
	var ct_u1 := ru1 - 9.9
	var ct_v0 := rv_mid + 4.6
	var eave := g + PJ_REAR_H
	var none := Color(0, 0, 0, 0)
	# Three wall volumes on the stepped OSM rear footprint: west and east wings beside the well and
	# the back range behind it.
	var west_l := [[ru0, ct_v0], [ct_u0, ct_v0], [ct_u0, rv_f], [ru0, rv_f]]
	var east_l := [[ct_u1, ct_v0], [ru1, ct_v0], [ru1, rv_f], [ct_u1, rv_f]]
	var back_l := [
		[ru0, ct_v0], [ru0, rv_mid], [rb_u0, rv_mid], [rb_u0, rv_b], [rb_u1, rv_b],
		[rb_u1, rv_mid], [ru1, rv_mid], [ru1, ct_v0], [ct_u1, ct_v0], [ct_u0, ct_v0],
	]
	for wing: Array in [west_l, east_l, back_l]:
		_prism(kit_ccw(_lpoly(wing)), g - 0.5, eave, PJ_REAR, none, M_STONE)
	# The roof: each outer face slopes 2.4 m in up to 18 m; faces on the well and on the front wing
	# rise straight; edges two wings share get nothing, so the three tops meet flush.
	var d := 2.4
	_pj_hip_top(west_l, [0.0, -1.0, 0.0, d], eave, g + PJ_REAR_ROOF_H)
	_pj_hip_top(east_l, [0.0, d, 0.0, -1.0], eave, g + PJ_REAR_ROOF_H)
	_pj_hip_top(back_l, [d, d, d, d, d, d, d, -1.0, 0.0, -1.0], eave, g + PJ_REAR_ROOF_H)
	# The light well: a low roof at 3 m and its plant boxes.
	_cap(kit_ccw(_lpoly([[ct_u0, ct_v0], [ct_u1, ct_v0], [ct_u1, rv_f], [ct_u0, rv_f]])), g + PJ_WELL_H,
			PJ_WELL_FLOOR)
	var p_top := PJ_PLANT.lightened(0.08)
	var cu := (ct_u0 + ct_u1) * 0.5
	for pl: Array in [[cu - 3.0, ct_v0 + 2.4, 1.6, 1.0, 1.4], [cu + 2.8, ct_v0 + 2.6, 1.3, 1.0, 1.2],
			[cu, (ct_v0 + rv_f) * 0.5 + 1.0, 2.0, 1.2, 1.6]]:
		_lbox(float(pl[0]), float(pl[1]), float(pl[2]), float(pl[3]),
				g + PJ_WELL_H, g + PJ_WELL_H + float(pl[4]), PJ_PLANT, M_STONE, p_top)
	# Five storeys of windows. The long outer faces take framed casements on the two street-level
	# storeys (lean kit) and panes above; the short steps and the well's faces take panes only.
	var rows: Array = [g + 1.15, g + 4.05, g + 6.95, g + 9.85, g + 12.75]
	var win_h := 1.85
	var faces := [
		[_w(ru0, rv_mid), _w(ru0, rv_f), -(m["a"] as Vector2), 10, 0],
		[_w(ru1, rv_mid), _w(ru1, rv_f), m["a"] as Vector2, 10, 0],
		[_w(rb_u0, rv_b), _w(rb_u1, rv_b), -(m["b"] as Vector2), 9, 0],
		[_w(rb_u1, rv_mid), _w(ru1, rv_mid), -(m["b"] as Vector2), 2, 1],
		[_w(ru0, rv_mid), _w(rb_u0, rv_mid), -(m["b"] as Vector2), 1, 1],
		[_w(rb_u0, rv_b), _w(rb_u0, rv_mid), -(m["a"] as Vector2), 1, 1],
		[_w(rb_u1, rv_b), _w(rb_u1, rv_mid), m["a"] as Vector2, 1, 1],
		[_w(ct_u0, ct_v0), _w(ct_u0, rv_f), m["a"] as Vector2, 5, 2],
		[_w(ct_u1, rv_f), _w(ct_u1, ct_v0), -(m["a"] as Vector2), 5, 2],
		[_w(ct_u1, ct_v0), _w(ct_u0, ct_v0), m["b"] as Vector2, 5, 2],
	]
	for fc: Array in faces:
		var wf := kit_front_out(fc[0], fc[1], fc[2])
		var cols := _spread(minf(1.2, wf * 0.28), wf - minf(1.2, wf * 0.28), int(fc[3]))
		var kind: int = fc[4]
		if kind == 2:
			# The well's faces from its low roof up, under a white eaves band.
			kit_ledge(0.04, wf - 0.04, eave - 0.38, 0.38, PJ_REAR_TRIM, 0.12)
			kit_panes(cols, rows.slice(1), 1.40, win_h, PJ_GLASS, 0.06)
			_pj_set_frame(m)
			continue
		kit_ledge(0.04, wf - 0.04, g - 0.4, 1.25, PJ_REAR_PLINTH, 0.08)
		kit_ledge(0.04, wf - 0.04, g + 3.70, 0.22, PJ_REAR_TRIM, 0.09)
		kit_ledge(0.04, wf - 0.04, eave - 0.38, 0.38, PJ_REAR_TRIM, 0.24)
		if kind == 0:
			kit_ledge(0.04, wf - 0.04, g + 9.55, 0.18, PJ_REAR_TRIM, 0.08)
			for r in 2:
				for c in cols.size():
					kit_casement(float(cols[c]), float(rows[r]), win_h, 0.74, PJ_ATRIUM_FRAME,
							_pj_glass(c, r), Bars.NONE, false)
			kit_panes(cols, rows.slice(2), 1.48, win_h, PJ_GLASS, 0.06)
		else:
			kit_panes(cols, rows, 1.48, win_h, PJ_GLASS, 0.06)
		_pj_set_frame(m)


## The roof over one courtyard-block wall volume, from its eaves `y0` to `y1`. `loc` is the volume's
## plan in the palace frame (u, v, axis-aligned edges), and `insets` holds one entry per edge, from
## that edge's first corner: a slope that far in (> 0), a straight rise (0), or nothing (< 0, an
## edge another volume shares, so the tops meet flush). Writes the faces and the flat top.
func _pj_hip_top(loc: Array, insets: Array, y0: float, y1: float) -> void:
	var n := loc.size()
	var pts: Array[Vector2] = []
	for q: Array in loc:
		pts.append(Vector2(float(q[0]), float(q[1])))
	var area := 0.0
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
	var turn := 1.0 if area > 0.0 else -1.0
	var top: Array[Vector2] = []
	for i in n:
		var a := pts[(i + n - 1) % n]
		var p := pts[i]
		var b := pts[(i + 1) % n]
		var e0 := (p - a).normalized()
		var e1 := (b - p).normalized()
		var in0 := Vector2(-e0.y, e0.x) * turn
		var in1 := Vector2(-e1.y, e1.x) * turn
		top.append(p + in0 * maxf(float(insets[(i + n - 1) % n]), 0.0) + in1 * maxf(float(insets[i]), 0.0))
	for i in n:
		if float(insets[i]) < 0.0:
			continue
		var j := (i + 1) % n
		var w0 := _w(pts[i].x, pts[i].y)
		var w1 := _w(pts[j].x, pts[j].y)
		var t0 := _w(top[i].x, top[i].y)
		var t1 := _w(top[j].x, top[j].y)
		var p0 := Vector3(w0.x, y0, w0.y)
		var p1 := Vector3(w1.x, y0, w1.y)
		var p2 := Vector3(t1.x, y1, t1.y)
		var p3 := Vector3(t0.x, y1, t0.y)
		var e := pts[j] - pts[i]
		var out_l := -Vector2(-e.y, e.x).normalized() * turn
		var out_w := _w(pts[i].x + out_l.x, pts[i].y + out_l.y) - w0
		var nrm := (p1 - p0).cross(p3 - p0).normalized()
		if Vector2(nrm.x, nrm.z).dot(out_w) < 0.0:
			nrm = -nrm
		var col := PJ_REAR_ROOF if float(insets[i]) > 0.0 else PJ_REAR
		var l := w0.distance_to(w1)
		_quad(p0, p1, p2, p3, nrm, col, Vector2(0, y0 - _g), Vector2(l, y0 - _g), Vector2(l, y1 - _g),
				Vector2(0, y1 - _g), y1 - _g if float(insets[i]) > 0.0 else -1.0)
	var top_w := PackedVector2Array()
	for t in top:
		top_w.append(_w(t.x, t.y))
	_cap(kit_ccw(top_w), y1, PJ_REAR_ROOF.darkened(0.05))


# --- Pałac Biskupów Krakowskich (Miodowa 5, corner of Senatorska; docs/landmarks/specs/palac_biskupow_krakowskich.md) ---

## Pałac Biskupów Krakowskich: late-baroque L-shaped bishops' palace around a west-facing parking
## courtyard. The NE palace wing wears cream render over an ochre rusticated ground floor, giant
## pilasters, an arched wooden portal under a wide wrought-iron balcony, a central attic pediment,
## and a tall hipped green copper roof with dormers wrapping the east corner; the SW side wing is
## slightly lower in pale cream under a red tile roof with dormer rows.
const BK_NAME := "Pałac Biskupów Krakowskich"
const BK_PALACE_WALL := Color("#eadcbf")   # palace upper cream render (spec)
const BK_GROUND := Color("#d9a66a")        # ochre rusticated ground floor (spec & Street View)
const BK_TRIM := Color("#f4f1ea")          # white surrounds, pilasters, string courses, cornices
const BK_PLINTH := Color("#b9b2a2")        # warm stone plinth band (PAL_WARM_GRANITE)
const BK_WING_WALL := Color("#e8dcc2")     # side wing pale cream render (spec)
const BK_COPPER := Color("#7fa392")        # green copper hipped roof (spec & 3D Tiles)
const BK_TILE := Color("#b4553f")          # red tile side-wing roof (spec & 3D Tiles)
const BK_GLASS := Color("#4a5660")         # window glass (spec)
const BK_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # glass tones
const BK_DOOR := Color("#6b4a32")          # arched wooden main portal (spec)
const BK_DOOR_GLOW := Color("#ffd9a0")     # warm night glow in the main door arch
const BK_IRON := Color("#2e3236")          # wrought-iron balcony railing (spec)
const BK_RELIEF := Color("#ded8cc")        # shaded tympanum panel on the central attic pediment
const BK_GROUND_H := 4.8                   # palace rusticated ground-floor height
const BK_PALACE_H := 14.0                  # palace wing eaves height
const BK_WING_H := 13.0                    # side wing eaves height
const BK_COPPER_RISE := 6.0                # palace green copper hipped roof rise (ridge ~20 m)
const BK_TILE_RISE := 5.0                  # side wing red tile roof rise (ridge ~18 m)


## Finds Pałac Biskupów Krakowskich's OSM outline and registers the `biskupow_krakowskich` site
## with a 0.5 m outward zone offset so the map's plain 14 m prism and photo front b822 are replaced.
func _find_biskupow_krakowskich() -> void:
	var raw := _landmark(BK_NAME)
	if raw.size() < 3:
		push_error("biskupow_krakowskich: landmark outline '%s' is missing from centrum.json" % BK_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("biskupow_krakowskich", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "biskupow_krakowskich":
		sites[-1]["raw"] = raw
		sites[-1]["replaces_photo_front"] = "b822"


## Builds Pałac Biskupów Krakowskich from its mapped L-outline: the NE late-baroque palace arm
## (ochre rusticated ground floor, arched portal with warm night glow, wrought-iron balcony,
## cream upper storeys, giant pilasters, tall hipped green copper roof with dormers wrapping the
## east corner), the SW cream three-storey wing under a red tile roof with dormer rows, plainer
## courtyard faces, and full outline collision.
func _build_biskupow_krakowskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _bk_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_bk_set_frame(m)
	_bk_palace_wing(m, g)
	_bk_side_wing(m, g)
	_bk_roofs(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores the L-plan local frame: origin at the east corner, +u WNW along the palace wing,
## +v SSW along the side wing.
func _bk_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives the L-plan axes and exact arm extents directly from the OSM outline vertices: east
## corner origin, +u along the NE palace arm (WNW), +v along the SW side wing (SSW).
func _bk_frame(raw: PackedVector2Array) -> Dictionary:
	var corner := raw[0]
	var nw := raw[0]
	var sw := raw[0]
	for p in raw:
		if p.x > corner.x:
			corner = p
		if p.y < nw.y:
			nw = p
		if p.y > sw.y:
			sw = p
	var arm_a := nw - corner
	if arm_a.length() < 10.0:
		return {}
	var axis_a := arm_a.normalized()
	var axis_b := Vector2(-axis_a.y, axis_a.x)
	if axis_b.dot(sw - corner) < 0.0:
		axis_b = -axis_b
	_o = corner
	_a = axis_a
	_b = axis_b
	var u_max := 0.0
	var v_max := 0.0
	var v_split_sum := 0.0
	var v_split_cnt := 0
	var u_split_sum := 0.0
	var u_split_cnt := 0
	for p in raw:
		var l := _local(p)
		u_max = maxf(u_max, l.x)
		v_max = maxf(v_max, l.y)
		if l.x > 12.0 and l.y > 5.0 and l.y < 25.0:
			v_split_sum += l.y
			v_split_cnt += 1
		if l.y > 12.0 and l.x > 5.0 and l.x < 25.0:
			u_split_sum += l.x
			u_split_cnt += 1
	var v_split := v_split_sum / float(v_split_cnt) if v_split_cnt > 0 else 14.85
	var u_split := u_split_sum / float(u_split_cnt) if u_split_cnt > 0 else 15.25
	return {
		"o": corner, "a": axis_a, "b": axis_b,
		"u_max": u_max, "v_max": v_max,
		"u_split": u_split, "v_split": v_split,
	}


## One of four close glass tones for a window, by a stable hash of its column and floor, so the
## fronts do not read as one printed sheet (lean-kit refit 2026-11-28).
func _bk_glass(c: int, r: int) -> Color:
	return BK_GLASSES[absi(hash(Vector2i(c, r))) % BK_GLASSES.size()]


## Draws horizontal rustication bands (kit_bands) only on wall piers between ground-floor openings
## so grooves never overlap window surrounds or the arched portal.
func _bk_rusticate_piers(u0: float, u1: float, skips: Array, y0: float, y1: float) -> void:
	var cur := u0
	for sp_var in skips:
		var sp: Vector2 = sp_var
		if sp.x - cur > 0.35:
			kit_bands(cur + 0.08, sp.x - 0.08, y0, y1, 1.50, BK_GROUND)
		cur = maxf(cur, sp.y)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.50, BK_GROUND)


## Builds the NE late-baroque palace arm (0 - 14.0 m): ochre rusticated ground floor, cream upper
## storeys, main street front with 13 bays, arched wooden portal (glowing warm at night), 3-bay
## wrought-iron balcony, giant pilasters, central attic pediment, grand 3-bay east corner end,
## and plainer west and courtyard faces.
func _bk_palace_wing(m: Dictionary, g: float) -> void:
	_bk_set_frame(m)
	var u_max: float = m["u_max"]
	var u_split: float = m["u_split"]
	var v_split: float = m["v_split"]
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_urect(0.0, u_max, 0.0, v_split))
	# Courtyard and west-end ground floors are cream like the upper storeys (3D Tiles h045 & h090);
	# emitting them first lets `_wall` clip the ochre street-front prism cleanly with zero z-fighting.
	_wall(_w(u_split, v_split), _w(u_max, v_split), g - 0.5, g + BK_GROUND_H, m["b"] as Vector2, BK_PALACE_WALL)
	_wall(_w(u_max, 0.0), _w(u_max, v_split), g - 0.5, g + BK_GROUND_H, m["a"] as Vector2, BK_PALACE_WALL)
	_prism(ring, g - 0.5, g + BK_GROUND_H, BK_GROUND, none, M_STONE)
	_prism(ring, g + BK_GROUND_H, g + BK_PALACE_H, BK_PALACE_WALL, none, M_STONE)
	_cap(ring, g + BK_PALACE_H - 0.05, BK_COPPER.darkened(0.24))
	# Belt course, second-floor sill string course, and main cornice cleanly mitred around the palace arm.
	kit_ledge_ring(ring, g + BK_GROUND_H - 0.14, 0.28, BK_TRIM, 0.10)
	kit_ledge_ring(ring, g + 9.76, 0.18, BK_TRIM, 0.09)
	kit_cornice_ring(ring, g + BK_PALACE_H - 0.50, BK_TRIM, 0.50, 0.52)
	var sy0 := g + 1.25
	var sy1 := g + 5.65
	var sy2 := g + 9.95
	var h0 := 2.35
	var h1 := 2.40
	var h2 := 2.15
	# 1. Main NNE street front (v = 0, facing -b): 13 bays, central portal + iron balcony + pilasters.
	var wn := kit_front_out(_w(0.0, 0.0), _w(u_max, 0.0), -(m["b"] as Vector2))
	var cu := wn * 0.5
	var bays := 13
	var bay_w := (wn - 2.70) / float(bays)
	var centres := _spread(1.35, wn - 1.35, bays)
	# Plinth and ground-floor sill band split cleanly either side of the main arched portal.
	kit_ledge(0.06, cu - 1.38, g - 0.4, 1.15, BK_PLINTH, 0.10)
	kit_ledge(cu + 1.38, wn - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	kit_ledge(0.80, cu - 1.45, sy0 - 0.16, 0.14, BK_TRIM, 0.10)
	kit_ledge(cu + 1.45, wn - 0.80, sy0 - 0.16, 0.14, BK_TRIM, 0.10)
	# Big arched wooden door in the middle bay with warm night glow inside the arch fanlight.
	kit_door(cu, g + 0.05, 3.85, 1.15, BK_TRIM, BK_DOOR, true)
	_arch_panel(_w(cu, 0.0), _a, _b, 0.96, g + 2.55, g + 2.75, BK_DOOR_GLOW, 0.11, M_PAVILION)
	# Ground-floor flanking panes and rustication grooves on the ochre piers between openings.
	var gf_cols: Array[float] = []
	var n_skips: Array = []
	for k in bays:
		var c: float = centres[k]
		var hw_gap := 1.42 if k == 6 else 0.92
		n_skips.append(Vector2(c - hw_gap, c + hw_gap))
		if k != 6:
			gf_cols.append(c)
	for c in gf_cols.size():
		kit_casement(gf_cols[c], sy0, h0, 0.62, BK_TRIM, _bk_glass(c, 0), Bars.TEE, true)
	_bk_rusticate_piers(0.12, wn - 0.12, n_skips, g + 0.80, g + BK_GROUND_H - 0.20)
	# First floor (piano nobile): kit_window_grid on flanks, pedimented windows in the central 3 bays.
	for k in bays:
		if k < 5 or k > 7:
			kit_casement(float(centres[k]), sy1, h1, 0.64, BK_TRIM, _bk_glass(k, 1), Bars.TEE, true, BK_TRIM)
	for k: int in [5, 6, 7]:
		var c: float = centres[k]
		kit_window(c, sy1, h1, Win.PEDIMENT, BK_TRIM, BK_GLASS, 0.65)
		kit_window(c, sy2, h2, Win.SILL_HEAD, BK_TRIM, BK_GLASS, 0.62)
	# Second-floor flanking panes resting directly over the continuous string course at g + 9.76.
	var f2_cols: Array[float] = []
	for k in bays:
		if k < 5 or k > 7:
			f2_cols.append(float(centres[k]))
	for c in f2_cols.size():
		kit_casement(f2_cols[c], sy2, h2, 0.60, BK_TRIM, _bk_glass(c, 2), Bars.TEE, true)
	# Wrought-iron balcony spanning the central 3 bays over the arched portal (Street View).
	kit_balcony(cu, sy1, bay_w * 1.32, Balcony.IRON, BK_IRON, BK_TRIM, 1.02)
	# Giant white pilasters flanking the central 3 bays and corners (rising from balcony to cornice).
	for pu: float in [0.55, cu - bay_w * 1.5, cu - bay_w * 0.5, cu + bay_w * 0.5, cu + bay_w * 1.5, wn - 0.55]:
		var y_base := g + 5.60 if absf(pu - cu) < bay_w * 1.6 else g + BK_GROUND_H + 0.16
		kit_pilaster(pu, y_base, g + BK_PALACE_H - 0.92, BK_TRIM, 0.56, 0.14)
	# Central late-baroque attic pediment crowning the middle 3 bays, tucked fully into the copper roof.
	_kbox(cu - 4.70, cu + 4.70, -3.15, 0.08, g + BK_PALACE_H, g + BK_PALACE_H + 1.15, BK_TRIM)
	kit_face(-3.15)
	kit_pediment(cu, 4.85, g + BK_PALACE_H + 1.15, 1.55, BK_TRIM, BK_COPPER, 3.31, BK_RELIEF)
	kit_face(0.0)
	_bk_set_frame(m)
	# 2. Grand ESE east corner end (u = 0, v = 0..v_split, facing -a): 3 bays, pilasters, rustication.
	var we := kit_front_out(_w(0.0, 0.0), _w(0.0, v_split), -(m["a"] as Vector2))
	kit_ledge(0.06, we - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	var ec := kit_window_grid(1.55, we - 1.55, 3, [sy0], h0, Win.SILL, BK_TRIM, BK_GLASS, 0.64)
	kit_window_grid(1.55, we - 1.55, 3, [sy1], h1, Win.PEDIMENT, BK_TRIM, BK_GLASS, 0.65)
	kit_window_grid(1.55, we - 1.55, 3, [sy2], h2, Win.SILL_HEAD, BK_TRIM, BK_GLASS, 0.62)
	var e_skips: Array = []
	for c_var in ec:
		var c := float(c_var)
		e_skips.append(Vector2(c - 1.00, c + 1.00))
	_bk_rusticate_piers(0.12, we - 0.12, e_skips, g + 0.80, g + BK_GROUND_H - 0.20)
	for pu: float in [0.58, (ec[0] + ec[1]) * 0.5, (ec[1] + ec[2]) * 0.5, we - 0.58]:
		kit_pilaster(pu, g + BK_GROUND_H + 0.16, g + BK_PALACE_H - 0.92, BK_TRIM, 0.56, 0.14)
	_bk_set_frame(m)
	# 3. Plainer WNW west end (u = u_max, v = 0..v_split, facing +a).
	var ww := kit_front_out(_w(u_max, 0.0), _w(u_max, v_split), m["a"] as Vector2)
	kit_ledge(0.06, ww - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	var wcols := _spread(2.4, ww - 2.4, 2)
	for row: Array in [[sy0, h0], [sy1, h1]]:
		kit_ledge(1.4, ww - 1.4, float(row[0]) - 0.16, 0.12, BK_TRIM, 0.08)
		kit_panes(wcols, [float(row[0])], 1.25, float(row[1]), BK_GLASS, 0.06)
	kit_panes(wcols, [sy2], 1.25, h2, BK_GLASS, 0.06)
	_bk_set_frame(m)
	# 4. Plainer SSW courtyard face of the palace wing (v = v_split, u = u_split..u_max, facing +b).
	var wc := kit_front_out(_w(u_split, v_split), _w(u_max, v_split), m["b"] as Vector2)
	kit_ledge(0.14, wc - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	var ccols := _spread(1.5, wc - 1.5, 9)
	for row: Array in [[sy0, h0], [sy1, h1]]:
		kit_ledge(0.8, wc - 0.8, float(row[0]) - 0.16, 0.12, BK_TRIM, 0.08)
		kit_panes(ccols, [float(row[0])], 1.25, float(row[1]), BK_GLASS, 0.06)
	kit_panes(ccols, [sy2], 1.25, h2, BK_GLASS, 0.06)
	_bk_set_frame(m)


## Builds the long SW cream side wing (0 - 13.0 m): three-storey street front with 11 window bays,
## string courses, pilasters and cornice, plus plainer courtyard and SW end faces.
func _bk_side_wing(m: Dictionary, g: float) -> void:
	_bk_set_frame(m)
	var u_split: float = m["u_split"]
	var v_split: float = m["v_split"]
	var v_max: float = m["v_max"]
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_urect(0.0, u_split, v_split, v_max))
	_prism(ring, g - 0.5, g + BK_WING_H, BK_WING_WALL, none, M_STONE)
	_cap(ring, g + BK_WING_H - 0.05, BK_TILE.darkened(0.24))
	var sy0 := g + 1.20
	var sy1 := g + 5.00
	var sy2 := g + 9.05
	var h0 := 2.15
	var h1 := 2.30
	var h2 := 2.00
	# 1. ESE street front (u = 0, v = v_split..v_max, facing -a): 11 regular bays, pilasters, cornice.
	var ws := kit_front_out(_w(0.0, v_split), _w(0.0, v_max), -(m["a"] as Vector2))
	kit_ledge(0.14, ws - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	kit_ledge(0.14, ws - 0.06, g + 4.35, 0.22, BK_TRIM, 0.09)
	kit_ledge(0.14, ws - 0.06, sy2 - 0.18, 0.16, BK_TRIM, 0.09)
	kit_cornice(0.56, ws - 0.56, g + BK_WING_H - 0.46, BK_TRIM, 0.46, 0.48)
	var sbays := 11
	var sc := _spread(1.45, ws - 1.45, sbays)
	for c in sc.size():
		kit_casement(float(sc[c]), sy1, h1, 0.62, BK_TRIM, _bk_glass(c + 20, 1), Bars.TEE, true, BK_TRIM)
	kit_ledge(0.80, ws - 0.80, sy0 - 0.16, 0.14, BK_TRIM, 0.09)
	for c in sc.size():
		kit_casement(float(sc[c]), sy0, h0, 0.59, BK_TRIM, _bk_glass(c + 20, 0), Bars.TEE, true)
		kit_casement(float(sc[c]), sy2, h2, 0.59, BK_TRIM, _bk_glass(c + 20, 2), Bars.TEE, true)
	for pu: float in [0.55, (sc[3] + sc[4]) * 0.5, (sc[6] + sc[7]) * 0.5, ws - 0.55]:
		kit_pilaster(pu, g + 4.58, g + BK_WING_H - 0.88, BK_TRIM, 0.50, 0.12)
	_bk_set_frame(m)
	# 2. Plainer WNW courtyard face (u = u_split, v = v_split..v_max, facing +a): panes + sill ledges.
	var wc := kit_front_out(_w(u_split, v_split), _w(u_split, v_max), m["a"] as Vector2)
	kit_ledge(0.14, wc - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	kit_ledge(0.14, wc - 0.06, g + 4.35, 0.18, BK_TRIM, 0.08)
	kit_cornice(0.56, wc - 0.56, g + BK_WING_H - 0.42, BK_TRIM, 0.42, 0.36)
	var ccols := _spread(1.45, wc - 1.45, 11)
	for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
		kit_ledge(0.8, wc - 0.8, float(row[0]) - 0.16, 0.12, BK_TRIM, 0.08)
		kit_panes(ccols, [float(row[0])], 1.20, float(row[1]), BK_GLASS, 0.06)
	_bk_set_frame(m)
	# 3. SW end face (v = v_max, u = 0..u_split, facing +b).
	var we := kit_front_out(_w(0.0, v_max), _w(u_split, v_max), m["b"] as Vector2)
	kit_ledge(0.06, we - 0.06, g - 0.4, 1.15, BK_PLINTH, 0.10)
	kit_ledge(0.06, we - 0.06, g + 4.35, 0.18, BK_TRIM, 0.08)
	kit_cornice(0.56, we - 0.56, g + BK_WING_H - 0.42, BK_TRIM, 0.42, 0.36)
	var ecols := _spread(2.2, we - 2.2, 3)
	for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
		kit_ledge(1.2, we - 1.2, float(row[0]) - 0.16, 0.12, BK_TRIM, 0.08)
		kit_panes(ecols, [float(row[0])], 1.20, float(row[1]), BK_GLASS, 0.06)
	_bk_set_frame(m)


## Builds both pitched roofs solid down to the cornices and places kit_dormer rows on every slope:
## the tall green copper hipped roof over the palace arm and east corner, and the red tile roof
## over the SW side wing hipped at the far end and tucked cleanly into the copper roof at the L-junction.
func _bk_roofs(m: Dictionary, g: float) -> void:
	_bk_set_frame(m)
	_mode = M_STONE
	var u_max: float = m["u_max"]
	var u_split: float = m["u_split"]
	var v_split: float = m["v_split"]
	var v_max: float = m["v_max"]
	var axis_a: Vector2 = m["a"]
	var axis_b: Vector2 = m["b"]
	# 1. Palace tall hipped green copper roof (14.0 -> 20.0 m) wrapping the east corner.
	var p_eave := g + BK_PALACE_H
	var p_ov := 0.35
	var p_hv := v_split * 0.5 + p_ov
	_hip(u_max * 0.5, v_split * 0.5, u_max * 0.5 + p_ov, p_hv, p_eave, BK_COPPER_RISE, BK_COPPER)
	# Dormers low on all four slopes of the green copper roof (6 NNE street, 2 ESE east hip, 5 SSW court, 1 WNW hip).
	var p_din := 1.08
	var p_dy := p_eave + BK_COPPER_RISE * (p_din / maxf(p_hv - 0.15, 1.0))
	var p_in := p_din - p_ov
	var p_mid := u_max * 0.5
	for span: Array in [[6.4, p_mid - 5.4, 3], [p_mid + 5.4, u_max - 6.4, 3]]:
		for du: float in _spread(float(span[0]), float(span[1]), int(span[2])):
			kit_dormer(_w(du, p_in), -axis_b, p_dy, BK_TRIM, BK_TRIM, BK_GLASS)
	for dv: float in _spread(3.5, v_split - 3.5, 2):
		kit_dormer(_w(p_in, dv), -axis_a, p_dy, BK_TRIM, BK_TRIM, BK_GLASS)
	for du: float in _spread(16.0, u_max - 6.4, 5):
		kit_dormer(_w(du, v_split - p_in), axis_b, p_dy, BK_TRIM, BK_TRIM, BK_GLASS)
	kit_dormer(_w(u_max - p_in, v_split * 0.5), axis_a, p_dy, BK_TRIM, BK_TRIM, BK_GLASS)
	# 2. Side wing red tile roof (13.0 -> 18.0 m), hipped at the SW end and meeting the palace copper
	# roof along the exact diagonal valley so nothing protrudes past the palace's ESE corner wall.
	var w_eave := g + BK_WING_H
	var w_ridge := w_eave + BK_TILE_RISE
	var w_ov := 0.30
	var u_r := u_split * 0.5
	var half_run := u_r + w_ov
	var v_end := v_max + w_ov
	var v_r0 := 9.9
	var v_r1 := v_end - half_run
	var pt3 := func(u: float, v: float, y: float) -> Vector3:
		var q := _w(u, v)
		return Vector3(q.x, y, q.y)
	var e_se0: Vector3 = pt3.call(-w_ov, v_split, w_eave)
	var e_se1: Vector3 = pt3.call(-w_ov, v_end, w_eave)
	var e_nw0: Vector3 = pt3.call(u_split + w_ov, v_split, w_eave)
	var e_nw1: Vector3 = pt3.call(u_split + w_ov, v_end, w_eave)
	var r0: Vector3 = pt3.call(u_r, v_r0, w_ridge)
	var r1: Vector3 = pt3.call(u_r, v_r1, w_ridge)
	var a3 := Vector3(axis_a.x, 0.0, axis_a.y)
	var b3 := Vector3(axis_b.x, 0.0, axis_b.y)
	var n_se := (-a3 * BK_TILE_RISE + Vector3.UP * half_run).normalized()
	var n_nw := (a3 * BK_TILE_RISE + Vector3.UP * half_run).normalized()
	var n_sw := (b3 * BK_TILE_RISE + Vector3.UP * half_run).normalized()
	_quad(e_se0, e_se1, r1, r0, n_se, BK_TILE)
	_quad(e_nw1, e_nw0, r0, r1, n_nw, BK_TILE)
	_tri(e_se1, e_nw1, r1, n_sw, BK_TILE.darkened(0.05), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# Dormer rows low on both slopes of the red tile roof (longer row on the courtyard slope, smaller on street).
	var w_din := 1.30
	var w_dy := w_eave + BK_TILE_RISE * (w_din / half_run)
	var w_in := w_din - w_ov
	for dv: float in _spread(17.2, v_r1 - 1.2, 6):
		kit_dormer(_w(u_split - w_in, dv), axis_a, w_dy, BK_TRIM, BK_TRIM, BK_GLASS)
	for dv: float in _spread(18.0, v_r1 - 1.2, 4):
		kit_dormer(_w(w_in, dv), -axis_a, w_dy, BK_TRIM, BK_TRIM, BK_GLASS)


# --- Archiwum Główne Akt Dawnych (Pałac Raczyńskich, Długa 7; docs/landmarks/specs/archiwum_agad.md) ---

## Classicist Raczyński Palace on Długa, seat of the Central Archives of Historical Records:
## U-shaped complex round an open tree courtyard (the SE Kilińskiego block is a separate mapped
## apartment building outside this outline). The Długa front wears cream render over a rusticated
## ground floor, a stepped 13-bay composition with four giant engaged columns under a wide
## triangular pediment, flanking giant pilasters under stone attic balustrades, a stone balustrade
## balcony, pedimented piano-nobile windows, short mezzanine windows, and a big red tile hipped
## roof with dormers; the two plain yellow three-storey courtyard wings carry grey-green metal
## pitched roofs meeting the red tile roof in clean valleys.
const AG_NAME := "Archiwum Główne Akt Dawnych"
const AG_WALL := Color("#e2d3a8")       # palace front warm cream render (spec & Street View)
const AG_BASE := Color("#d4c497")       # rusticated ground-floor render (spec & Street View)
const AG_PLINTH := Color("#9e9684")     # weathered stone socle at pavement level (Street View)
const AG_TRIM := Color("#efe6cc")       # columns, pilasters, balustrade, cornices, surrounds (spec)
const AG_RELIEF := Color("#cfc6ad")     # shaded tympanum relief inside the pediment
const AG_REAR := Color("#d9c48f")       # plain yellow render of the courtyard wings (spec & Street View)
const AG_TILE := Color("#b5583f")       # red tile hipped roof on the Długa front wing (spec & 3D Tiles)
const AG_METAL := Color("#7d8b80")      # grey-green standing-seam metal roofs on courtyard wings & pediment saddle (3D Tiles)
const AG_COURT := Color("#5d6a55")      # dark green-grey courtyard ground (spec)
const AG_GLASS := Color("#4a5660")      # window glass (spec)
const AG_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # glass tones
const AG_DOOR := Color("#6b4a32")       # main wooden door on Długa (spec)
const AG_DOOR_GLOW := Color("#e0be82")  # warm amber night glow over the main Długa entrance
const AG_GROUND_H := 5.0                # palace rusticated ground-floor height
const AG_FRONT_H := 15.0                # palace front wing eaves height
const AG_FRONT_ROOF_H := 6.0            # front wing red tile hipped roof rise (ridge 21.0 m)
const AG_WING_H := 13.0                 # courtyard wings eaves height
const AG_WING_ROOF_H := 4.0             # courtyard wings grey-green metal roof rise (ridge 17.0 m)
const AG_KIL_WALL := Color("#9f7d78")   # dusty mauve render of the Kilińskiego wing (3D Tiles 2026-11-29)
const AG_KIL_PLINTH := Color("#7d6c66") # its darker socle
const AG_KIL_TRIM := Color("#d9d0c5")   # its pale cornice, string course and window frames
const AG_ZINC := Color("#b4bcc0")       # pale zinc mansard of the Kilińskiego wing (3D Tiles)
const AG_KIL_H := 11.6                  # Kilińskiego wing eaves (LoD2 walls 11-12 m)
const AG_KIL_CURB := 3.0                # its steep lower mansard rise (to 14.6 m)
const AG_KIL_TOP := 4.4                 # its whole mansard rise (top 16.0 m, LoD2 15-16 m)
const AG_KIL_BOX := [-1030.0, -1795.0, -1012.0, -1780.0]  # the box the wing's mapped part centres in


## Finds Archiwum Główne Akt Dawnych's OSM outline and registers the `archiwum_agad` site with a
## 0.5 m outward zone offset so the map's plain 14 m prism and photo front b1828 are replaced cleanly.
func _find_archiwum_agad() -> void:
	var raw := _landmark(AG_NAME)
	if raw.size() < 3:
		push_error("archiwum_agad: landmark outline '%s' is missing from centrum.json" % AG_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	# The zinc-roofed Kilińskiego wing closing the yard's south-east end is its own mapped part
	# (24 corners, 10.9 m, "apartments"): read it by its centre and make it part of the site.
	var kil := PackedVector2Array()
	var box := _lpoly_world_box(AG_KIL_BOX)
	var kil_parts := _parts_in(box, func(b: Dictionary) -> bool:
			return _pts(b["p"]).size() >= 16 and float(b.get("h", 0.0)) < 13.0)
	if kil_parts.is_empty():
		push_error("archiwum_agad: the Kilińskiego wing's mapped part is missing near (-1021, -1788)")
	else:
		kil = _pts(kil_parts[0]["p"])
	var zones: Array = [zone]
	if kil.size() >= 3:
		var kz := _largest(Geometry2D.offset_polygon(kil, 0.5, Geometry2D.JOIN_MITER))
		zones.append(kz if kz.size() >= 3 else kil)
	_add_site("archiwum_agad", zones)
	if not sites.is_empty() and sites[-1]["key"] == "archiwum_agad":
		sites[-1]["raw"] = raw
		sites[-1]["kil"] = kil
		sites[-1]["replaces_photo_front"] = "b1828"


## Builds Archiwum Główne Akt Dawnych (Pałac Raczyńskich) from its mapped U-outline: stepped
## classicist palace front on Długa with engaged columns, pediment, balustrade balcony and red tile
## hipped roof with dormers; two plain yellow courtyard wings under grey-green metal pitched roofs;
## dark courtyard ground with trees; and full outline collision.
func _build_archiwum_agad(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _ag_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_ag_set_frame(m)
	_ag_front_wing(m, g)
	_ag_front_risalit(m, g)
	_ag_side_wings(m, g)
	_ag_roofs(m, g)
	_ag_courtyard(m, g)
	_collide(raw)
	var kil: PackedVector2Array = site.get("kil", PackedVector2Array())
	if kil.size() >= 3:
		_ag_kilinskiego(kil, raw)
	_mode = M_STONE


## Restores the palace's main local frame: origin at the SW Długa corner, +u SW-to-NE along Długa,
## +v NW-to-SE into the courtyard.
func _ag_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives the U-plan axes, stepped Długa front risalit bounds, and courtyard wing extents directly
## from the OSM outline vertices.
func _ag_frame(raw: PackedVector2Array) -> Dictionary:
	var sw := raw[0]
	var ne := raw[0]
	for p in raw:
		if p.x < sw.x:
			sw = p
		if p.y < ne.y:
			ne = p
	var span := ne - sw
	if span.length() < 20.0:
		return {}
	var axis_a := span.normalized()
	var axis_b := Vector2(-axis_a.y, axis_a.x)
	if axis_b.dot(_centre(raw) - sw) < 0.0:
		axis_b = -axis_b
	_o = sw
	_a = axis_a
	_b = axis_b
	var u_front := span.length()
	var u_ris0 := INF
	var u_ris1 := -INF
	var u_mid0 := INF
	var u_mid1 := -INF
	var v_back_sum := 0.0
	var v_back_cnt := 0
	var sw_out0 := 10.35
	var sw_in0 := 19.02
	var sw_out1 := 11.88
	var sw_in1 := 20.34
	var v_sw_end := 54.80
	var ne_in0 := 35.66
	var ne_out0 := 45.75
	var ne_in1 := 36.72
	var ne_out1 := 47.42
	var v_ne_end := 53.75
	var sw_max_v := 0.0
	var ne_max_v := 0.0
	for p in raw:
		var l := _local(p)
		if l.y < -0.60:
			u_ris0 = minf(u_ris0, l.x)
			u_ris1 = maxf(u_ris1, l.x)
		if l.y < -0.15 and l.y > -0.60:
			u_mid0 = minf(u_mid0, l.x)
			u_mid1 = maxf(u_mid1, l.x)
		if l.y > 15.8 and l.y < 17.2 and l.x > 1.0 and l.x < 36.0:
			v_back_sum += l.y
			v_back_cnt += 1
		if l.y > 48.0 and l.x < 28.0:
			if l.y > sw_max_v:
				sw_max_v = l.y
			if l.x < 14.0 and l.y > 53.0:
				sw_out1 = l.x
			if l.x > 18.0:
				sw_in1 = l.x
		if l.y > 48.0 and l.x > 30.0:
			if l.y > ne_max_v:
				ne_max_v = l.y
			if l.x < 40.0 and l.y > 53.0:
				ne_in1 = minf(ne_in1, l.x)
			if l.x > 44.0:
				ne_out1 = maxf(ne_out1, l.x)
		if l.y > 16.0 and l.y < 20.5:
			if l.x > 9.0 and l.x < 13.0:
				sw_out0 = l.x
			elif l.x > 18.0 and l.x < 20.2:
				sw_in0 = l.x
			elif l.x > 35.0 and l.x < 36.5:
				ne_in0 = l.x
	var v_back := v_back_sum / float(v_back_cnt) if v_back_cnt > 0 else 16.45
	if u_ris0 >= u_ris1:
		u_ris0 = u_front * 0.36
		u_ris1 = u_front * 0.64
	if u_mid0 >= u_mid1:
		u_mid0 = u_front * 0.22
		u_mid1 = u_front * 0.78
	if sw_max_v > 40.0:
		v_sw_end = sw_max_v
	if ne_max_v > 40.0:
		v_ne_end = ne_max_v
	# Keep each side wing a constant-width parallelogram so roof eaves and ridge stay coplanar.
	var sw_w := ((sw_in0 - sw_out0) + (sw_in1 - sw_out1)) * 0.5
	var sw_c0 := (sw_out0 + sw_in0) * 0.5
	var sw_c1 := (sw_out1 + sw_in1) * 0.5
	var ne_w := ((ne_out0 - ne_in0) + (ne_out1 - ne_in1)) * 0.5
	var ne_c0 := (ne_in0 + ne_out0) * 0.5
	var ne_c1 := (ne_in1 + ne_out1) * 0.5
	# Align the front wing's NE end flush with the NE courtyard wing's outer edge at v_back.
	var u_front_aligned := maxf(u_front, ne_c0 + ne_w * 0.5)
	return {
		"o": sw, "a": axis_a, "b": axis_b,
		"u_front": u_front_aligned, "v_back": v_back,
		"u_mid0": u_mid0, "u_mid1": u_mid1,
		"u_ris0": u_ris0, "u_ris1": u_ris1,
		"v_mid": -0.32, "v_ris": -1.12,
		"sw_c0": sw_c0, "sw_c1": sw_c1, "sw_hw": sw_w * 0.5, "v_sw_end": v_sw_end,
		"ne_c0": ne_c0, "ne_c1": ne_c1, "ne_hw": ne_w * 0.5, "v_ne_end": v_ne_end,
	}


## One of four close glass tones for a window, by a stable hash of its column and floor (lean-kit
## refit 2026-11-28), so the dressed side faces do not read as one printed sheet.
func _ag_glass(c: int, r: int) -> Color:
	return AG_GLASSES[absi(hash(Vector2i(c, r))) % AG_GLASSES.size()]


## Draws horizontal rustication grooves (kit_bands) only on the wall piers between openings so
## bands never overlap window surrounds or the main portal.
func _ag_rusticate_piers(u0: float, u1: float, skips: Array, y0: float, y1: float) -> void:
	var cur := u0
	for sp_var in skips:
		var sp: Vector2 = sp_var
		if sp.x - cur > 0.35:
			kit_bands(cur + 0.08, sp.x - 0.08, y0, y1, 0.98, AG_BASE)
		cur = maxf(cur, sp.y)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 0.98, AG_BASE)


## Builds the Długa palace front wing (0 - 15.0 m): stepped 12-vertex mass with rusticated ground
## floor, cream upper storeys, outer 3-bay flanks, 2-bay pilastered intermediate wings under stone
## attic balustrades, 5-bay SW end face, dressed NE end face, SW lawn return, and courtyard front face.
func _ag_front_wing(m: Dictionary, g: float) -> void:
	_ag_set_frame(m)
	var uf: float = m["u_front"]
	var vb: float = m["v_back"]
	var um0: float = m["u_mid0"]
	var um1: float = m["u_mid1"]
	var ur0: float = m["u_ris0"]
	var ur1: float = m["u_ris1"]
	var vm: float = m["v_mid"]
	var vr: float = m["v_ris"]
	var sw_out0: float = float(m["sw_c0"]) - float(m["sw_hw"])
	var sw_in0: float = float(m["sw_c0"]) + float(m["sw_hw"])
	var ne_in0: float = float(m["ne_c0"]) - float(m["ne_hw"])
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_lpoly([
		[0.0, 0.0], [um0, 0.0], [um0, vm], [ur0, vm], [ur0, vr],
		[ur1, vr], [ur1, vm], [um1, vm], [um1, 0.0], [uf, 0.0],
		[uf, vb], [0.0, vb],
	]))
	# Emit the courtyard-facing ground floor in cream/yellow first so `_wall` clips the rusticated prism cleanly.
	_wall(_w(sw_in0, vb), _w(ne_in0, vb), g - 0.5, g + AG_GROUND_H, m["b"] as Vector2, AG_REAR)
	_prism(ring, g - 0.5, g + AG_GROUND_H, AG_BASE, none, M_STONE)
	_prism(ring, g + AG_GROUND_H, g + AG_FRONT_H, AG_WALL, none, M_STONE)
	_cap(ring, g + AG_FRONT_H - 0.06, AG_TILE.darkened(0.24))
	var sy0 := g + 1.45
	var sy1 := g + 5.75
	var sy2 := g + 11.20
	var h0 := 2.15
	var h1 := 2.60
	var h2 := 1.45
	var out_nw := -(m["b"] as Vector2)
	# 1. Outer 3-bay flanks along Długa (v = 0.0) with white window sashes across all three storeys.
	for span: Array in [[0.0, um0], [um1, uf]]:
		var wf := kit_front_out(_w(float(span[0]), 0.0), _w(float(span[1]), 0.0), out_nw)
		kit_ledge(0.06, wf - 0.06, g - 0.4, 1.25, AG_PLINTH, 0.10)
		kit_ledge(0.06, wf - 0.06, g + AG_GROUND_H - 0.14, 0.26, AG_TRIM, 0.10)
		kit_ledge(0.06, wf - 0.06, g + 10.65, 0.20, AG_TRIM, 0.09)
		kit_cornice(0.54, wf - 0.54, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.48)
		var bays := _spread(1.10, wf - 1.10, 3)
		var skips: Array = []
		for c_var in bays:
			var c := float(c_var)
			kit_window(c, sy0, h0, Win.SILL, AG_TRIM, AG_GLASS, 0.62, AG_TRIM)
			kit_window(c, sy1, h1, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.64, AG_TRIM)
			kit_window(c, sy2, h2, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.60, AG_TRIM)
			skips.append(Vector2(c - 0.96, c + 0.96))
		_ag_rusticate_piers(0.10, wf - 0.10, skips, g + 0.90, g + AG_GROUND_H - 0.20)
		_ag_set_frame(m)
	# 2. Intermediate 2-bay stepped wings (v = v_mid): giant pilasters + stone attic balustrades.
	for seg: Array in [[um0, ur0, false], [ur1, um1, true]]:
		var u_lo: float = seg[0]
		var u_hi: float = seg[1]
		var is_ne: bool = seg[2]
		var wm := kit_front_out(_w(u_lo, vm), _w(u_hi, vm), out_nw)
		kit_ledge(0.06, wm - 0.06, g - 0.4, 1.25, AG_PLINTH, 0.10)
		kit_ledge(0.06, wm - 0.06, g + AG_GROUND_H - 0.14, 0.26, AG_TRIM, 0.10)
		kit_ledge(0.06, wm - 0.06, g + 10.65, 0.20, AG_TRIM, 0.09)
		kit_cornice(0.54, wm - 0.54, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.50)
		kit_attic(0.15, wm - 0.15, g + AG_FRONT_H + 0.02, AG_TRIM, 1.05, Attic.BALUSTRADE)
		var mbays := _spread(1.05, wm - 1.05, 2)
		var mskips: Array = []
		for c_var in mbays:
			var c := float(c_var)
			kit_window(c, sy0, h0, Win.SILL, AG_TRIM, AG_GLASS, 0.62, AG_TRIM)
			kit_window(c, sy1, h1, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.64, AG_TRIM)
			kit_window(c, sy2, h2, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.58, AG_TRIM)
			mskips.append(Vector2(c - 0.96, c + 0.96))
		_ag_rusticate_piers(0.10, wm - 0.10, mskips, g + 0.90, g + AG_GROUND_H - 0.20)
		# Two giant flat pilasters per intermediate wing: one at the outer corner, one between bays.
		var outer_u := 0.42 if is_ne else wm - 0.42
		for pu: float in [outer_u, (float(mbays[0]) + float(mbays[1])) * 0.5]:
			kit_pilaster(pu, g + AG_GROUND_H + 0.14, g + AG_FRONT_H - 0.92, AG_TRIM, 0.58, 0.15)
		_ag_set_frame(m)
	# 3. SW end face of front wing (u = 0, v = 0..v_back, facing -a): 5 bays, rusticated ground floor.
	var wsw := kit_front_out(_w(0.0, 0.0), _w(0.0, vb), -(m["a"] as Vector2))
	kit_ledge(0.06, wsw - 0.06, g - 0.4, 1.25, AG_PLINTH, 0.10)
	kit_ledge(0.06, wsw - 0.06, g + AG_GROUND_H - 0.14, 0.26, AG_TRIM, 0.10)
	kit_ledge(0.06, wsw - 0.06, g + 10.65, 0.20, AG_TRIM, 0.09)
	kit_cornice(0.54, wsw - 0.54, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.48)
	var swb := _spread(1.40, wsw - 1.40, 5)
	var sw_skips: Array = []
	for c_var in swb:
		var c := float(c_var)
		kit_window(c, sy0, h0, Win.SILL, AG_TRIM, AG_GLASS, 0.60, AG_TRIM)
		kit_window(c, sy1, h1, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.62, AG_TRIM)
		kit_window(c, sy2, h2, Win.SILL, AG_TRIM, AG_GLASS, 0.58, AG_TRIM)
		sw_skips.append(Vector2(c - 0.92, c + 0.92))
	_ag_rusticate_piers(0.12, wsw - 0.12, sw_skips, g + 0.90, g + AG_GROUND_H - 0.20)
	_ag_set_frame(m)
	# 4. NE end face of front wing (u = u_front, v = 0..v_back, facing +a): party wall dressed cleanly.
	var wne := kit_front_out(_w(uf, 0.0), _w(uf, vb), m["a"] as Vector2)
	kit_ledge(0.06, wne - 0.06, g - 0.4, 1.25, AG_PLINTH, 0.09)
	kit_ledge(0.06, wne - 0.06, g + AG_GROUND_H - 0.14, 0.24, AG_TRIM, 0.08)
	kit_ledge(0.06, wne - 0.06, g + 10.65, 0.18, AG_TRIM, 0.08)
	kit_cornice(0.54, wne - 0.54, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.40)
	_ag_set_frame(m)
	# 5. SE lawn return of front wing (v = v_back, u = 0..sw_out0, facing +b): quiet 1-bay corner return.
	var wl := kit_front_out(_w(0.0, vb), _w(sw_out0, vb), m["b"] as Vector2)
	kit_ledge(0.06, wl - 0.08, g - 0.4, 1.25, AG_PLINTH, 0.10)
	kit_ledge(0.06, wl - 0.08, g + AG_GROUND_H - 0.14, 0.26, AG_TRIM, 0.10)
	kit_ledge(0.06, wl - 0.08, g + 10.65, 0.20, AG_TRIM, 0.09)
	kit_cornice(0.54, wl - 0.54, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.46)
	kit_panes([wl - 1.85], [sy0], 1.18, h0, AG_GLASS, 0.06)
	kit_panes([wl - 1.85], [sy1], 1.18, h1, AG_GLASS, 0.06)
	kit_panes([wl - 1.85], [sy2], 1.18, h2, AG_GLASS, 0.06)
	_ag_rusticate_piers(0.12, wl - 0.12, [Vector2(wl - 2.75, wl - 0.95)], g + 0.90, g + AG_GROUND_H - 0.20)
	_ag_set_frame(m)
	# 6. SE courtyard face of front wing (v = v_back, u = sw_in0..ne_in0, facing +b): 5 bays + arched passage.
	var wc := kit_front_out(_w(sw_in0, vb), _w(ne_in0, vb), m["b"] as Vector2)
	kit_ledge(0.10, wc - 0.10, g - 0.4, 1.15, AG_PLINTH, 0.08)
	kit_ledge(0.10, wc - 0.10, g + AG_GROUND_H - 0.14, 0.22, AG_TRIM, 0.08)
	kit_ledge(0.10, wc - 0.10, g + 10.65, 0.18, AG_TRIM, 0.08)
	kit_cornice(0.54, wc - 0.54, g + AG_FRONT_H - 0.46, AG_TRIM, 0.46, 0.40)
	var cbays := _spread(1.30, wc - 1.30, 5)
	kit_door(wc * 0.5, g + 0.05, 3.65, 1.15, AG_TRIM, AG_DOOR, true)
	var c_gf: Array[float] = []
	for k in 5:
		if k != 2:
			c_gf.append(float(cbays[k]))
	kit_panes(c_gf, [sy0], 1.20, h0, AG_GLASS, 0.06)
	for row: Array in [[sy1, h1], [sy2, h2]]:
		kit_ledge(0.75, wc - 0.75, float(row[0]) - 0.16, 0.12, AG_TRIM, 0.08)
		kit_panes(cbays, [float(row[0])], 1.20, float(row[1]), AG_GLASS, 0.06)
	_ag_set_frame(m)


## Dresses the projecting central risalit on Długa (v = v_ris): rusticated ground floor with the
## warm-glowing main wooden door, stone balustrade balcony at 5.0 m, four giant engaged Tuscan
## columns framing three pedimented piano-nobile windows and three mezzanine windows, entablature
## architrave and cornice, and the classical triangular pediment returning into the red tile roof.
func _ag_front_risalit(m: Dictionary, g: float) -> void:
	_ag_set_frame(m)
	var ur0: float = m["u_ris0"]
	var ur1: float = m["u_ris1"]
	var vr: float = m["v_ris"]
	var out_nw := -(m["b"] as Vector2)
	var w := kit_front_out(_w(ur0, vr), _w(ur1, vr), out_nw)
	var cu := w * 0.5
	var sy0 := g + 1.45
	var sy1 := g + 5.75
	var sy2 := g + 11.20
	var h0 := 2.15
	var h1 := 2.60
	var h2 := 1.45
	# Plinth split cleanly around the main Długa entrance door, plus belt, string course, architrave and cornice.
	kit_ledge(0.04, cu - 1.32, g - 0.4, 1.25, AG_PLINTH, 0.10)
	kit_ledge(cu + 1.32, w - 0.04, g - 0.4, 1.25, AG_PLINTH, 0.10)
	kit_ledge(0.04, w - 0.04, g + AG_GROUND_H - 0.14, 0.26, AG_TRIM, 0.10)
	kit_ledge(0.04, w - 0.04, g + 10.65, 0.20, AG_TRIM, 0.09)
	kit_ledge(0.04, w - 0.04, g + AG_FRONT_H - 1.15, 0.24, AG_TRIM.lightened(0.03), 0.20)
	kit_cornice(0.35, w - 0.35, g + AG_FRONT_H - 0.50, AG_TRIM, 0.50, 0.58)
	# Main wooden door in the central bay, glowing warm at night via transom and entrance sconces.
	kit_door(cu, g + 0.05, 3.60, 1.05, AG_TRIM, AG_DOOR, false)
	var keep := _mode
	_mode = M_PAVILION
	_kbox(cu - 0.90, cu + 0.90, 0.05, 0.09, g + 2.85, g + 3.45, AG_DOOR_GLOW, M_PAVILION)
	_mode = M_LAMP
	for su: float in [-1.40, 1.40]:
		_kbox(cu + su - 0.10, cu + su + 0.10, 0.02, 0.18, g + 2.45, g + 2.92, AG_DOOR_GLOW, M_LAMP)
	_mode = keep
	# Three-bay rhythm across ground, piano nobile (pedimented), and mezzanine storeys with white sashes.
	var bays := _spread(1.15, w - 1.15, 3)
	var skips: Array = []
	for k in 3:
		var bu: float = bays[k]
		if k == 1:
			skips.append(Vector2(cu - 1.56, cu + 1.56))
		else:
			kit_window(bu, sy0, h0, Win.FRAMED, AG_TRIM, AG_GLASS, 0.64, AG_TRIM)
			skips.append(Vector2(bu - 0.98, bu + 0.98))
		kit_window(bu, sy1, h1, Win.PEDIMENT, AG_TRIM, AG_GLASS, 0.66, AG_TRIM)
		kit_window(bu, sy2, h2, Win.SILL_HEAD, AG_TRIM, AG_GLASS, 0.60, AG_TRIM)
	_ag_rusticate_piers(0.10, w - 0.10, skips, g + 0.90, g + AG_GROUND_H - 0.20)
	# Stone balustrade balcony spanning the central risalit at 5.0 m.
	kit_balcony(cu, g + 5.18, w * 0.46, Balcony.STONE, AG_TRIM.lightened(0.03), AG_TRIM, 0.92)
	# Four giant engaged Tuscan columns framing the three bays from the balcony up to the architrave.
	var col_stone := AG_TRIM.lightened(0.04)
	for col_u: float in [1.05, (float(bays[0]) + float(bays[1])) * 0.5, (float(bays[1]) + float(bays[2])) * 0.5, w - 1.05]:
		kit_column(col_u, 0.40, g + 5.16, g + AG_FRONT_H - 1.12, col_stone, 0.42, Order.TUSCAN)
	# Classical triangular pediment (2.65 m tall, ~1:4.8 pitch matching Street View) returning into the red roof.
	kit_face(-4.95)
	kit_pediment(cu, w * 0.5 + 0.15, g + AG_FRONT_H + 0.03, 2.65, col_stone, AG_METAL, 5.20, AG_RELIEF)
	kit_face(0.0)
	_ag_set_frame(m)


## Builds the two plain yellow three-storey courtyard wings (SW and NE, 0 - 13.0 m) as clean
## constant-width parallelograms with plinths, belt/string courses, cornices, and kit_panes grids.
func _ag_side_wings(m: Dictionary, g: float) -> void:
	_ag_set_frame(m)
	var vb: float = m["v_back"]
	var none := Color(0, 0, 0, 0)
	var sy0 := g + 1.30
	var sy1 := g + 5.15
	var sy2 := g + 9.45
	var h0 := 2.05
	var h1 := 2.40
	var h2 := 1.50
	var wings := [
		[float(m["sw_c0"]), float(m["sw_c1"]), float(m["sw_hw"]), float(m["v_sw_end"])],
		[float(m["ne_c0"]), float(m["ne_c1"]), float(m["ne_hw"]), float(m["v_ne_end"])],
	]
	for wi in wings.size():
		var wd: Array = wings[wi]
		var c0: float = wd[0]
		var c1: float = wd[1]
		var hw: float = wd[2]
		var ve: float = wd[3]
		var p_sw0 := _w(c0 - hw, vb)
		var p_ne0 := _w(c0 + hw, vb)
		var p_ne1 := _w(c1 + hw, ve)
		var p_sw1 := _w(c1 - hw, ve)
		var ring := kit_ccw(PackedVector2Array([p_sw0, p_ne0, p_ne1, p_sw1]))
		_prism(ring, g - 0.5, g + AG_WING_H, AG_REAR, none, M_STONE)
		_cap(ring, g + AG_WING_H - 0.05, AG_METAL.darkened(0.24))
		# Long SW face, long NE face, and SE end face.
		var d_sw := (p_sw1 - p_sw0).normalized()
		var n_sw := Vector2(-d_sw.y, d_sw.x)
		if n_sw.dot(-(m["a"] as Vector2)) < 0.0:
			n_sw = -n_sw
		var n_ne := -n_sw
		var faces := [
			[p_sw0, p_sw1, n_sw, 10],
			[p_ne0, p_ne1, n_ne, 10],
			[p_sw1, p_ne1, m["b"] as Vector2, 2],
		]
		for fi in faces.size():
			var fc: Array = faces[fi]
			# The wing's outer long face and its end face are side faces seen from the street:
			# dressed casements; the courtyard face keeps plain panes (facade-kit.md section 9).
			var outer: bool = fi == 2 or fi == wi
			var wf := kit_front_out(fc[0], fc[1], fc[2])
			var nbays: int = fc[3]
			kit_ledge(0.08, wf - 0.08, g - 0.4, 1.15, AG_PLINTH, 0.09)
			kit_ledge(0.08, wf - 0.08, g + 4.55, 0.20, AG_TRIM, 0.08)
			kit_ledge(0.08, wf - 0.08, g + 9.05, 0.16, AG_TRIM, 0.08)
			kit_cornice(0.54, wf - 0.54, g + AG_WING_H - 0.42, AG_TRIM, 0.42, 0.36)
			var margin := minf(1.45, wf * 0.24)
			var cols := _spread(margin, wf - margin, nbays)
			for row: Array in [[sy0, h0], [sy1, h1], [sy2, h2]]:
				kit_ledge(0.70, wf - 0.70, float(row[0]) - 0.16, 0.12, AG_TRIM, 0.08)
				if outer:
					for c in cols.size():
						kit_casement(float(cols[c]), float(row[0]), float(row[1]), 0.61, AG_TRIM,
								_ag_glass(c + wi * 20 + fi * 7, int(float(row[0]))), Bars.CROSS, false)
				else:
					kit_panes(cols, [float(row[0])], 1.22, float(row[1]), AG_GLASS, 0.06)
			_ag_set_frame(m)


## Builds all pitched roofs solid down to the cornices: the tall red tile hipped roof over the
## Długa front wing with six small dormers (four street-facing, two courtyard-facing), and the
## grey-green metal pitched roofs on both courtyard wings tucked cleanly into the red tile slope.
func _ag_roofs(m: Dictionary, g: float) -> void:
	_ag_set_frame(m)
	_mode = M_STONE
	var uf: float = m["u_front"]
	var vb: float = m["v_back"]
	var axis_b: Vector2 = m["b"]
	# 1. Front wing red tile hipped roof (15.0 -> 21.0 m): full hip at the SW corner and shorter
	# hip at the NE party-wall end (matching top.jpg) so the NE courtyard wing joins cleanly.
	var f_eave := g + AG_FRONT_H
	var f_ov := 0.35
	var f_hv := vb * 0.5 + f_ov
	var fr0 := kit_ccw(_lpoly([
		[-f_ov, -f_ov], [uf + f_ov, -f_ov], [uf + f_ov, vb + f_ov], [-f_ov, vb + f_ov],
	]))
	var fr1 := kit_ccw(_lpoly([
		[vb * 0.5, vb * 0.5 - 0.15], [uf - 3.60, vb * 0.5 - 0.15],
		[uf - 3.60, vb * 0.5 + 0.15], [vb * 0.5, vb * 0.5 + 0.15],
	]))
	_frustum(fr0, f_eave, fr1, f_eave + AG_FRONT_ROOF_H, AG_TILE, AG_TILE.darkened(0.06))
	# Small dormers on the red tile front slope (2 each side of the pediment) and courtyard slope (2).
	var f_din := 1.45
	var f_dy := f_eave + AG_FRONT_ROOF_H * (f_din / maxf(f_hv - 0.15, 1.0))
	var f_in := f_din - f_ov
	for du: float in [6.4, 12.8, uf - 12.8, uf - 6.4]:
		kit_dormer(_w(du, f_in), -axis_b, f_dy, AG_TILE.darkened(0.08), AG_TRIM, AG_GLASS)
	var court_mid: float = (float(m["sw_c0"]) + float(m["sw_hw"]) + float(m["ne_c0"]) - float(m["ne_hw"])) * 0.5
	for du: float in [court_mid - 3.6, court_mid + 3.6]:
		kit_dormer(_w(du, vb - f_in), axis_b, f_dy, AG_TILE.darkened(0.08), AG_TRIM, AG_GLASS)
	# 2. Grey-green metal pitched roofs (13.0 -> 17.0 m) on both courtyard wings, hipped at the SE
	# ends and extending their ridges cleanly into the front red tile slope so no gap shows.
	var w_eave := g + AG_WING_H
	var w_ridge := w_eave + AG_WING_ROOF_H
	var w_ov := 0.28
	var wings := [
		[float(m["sw_c0"]), float(m["sw_c1"]), float(m["sw_hw"]), float(m["v_sw_end"])],
		[float(m["ne_c0"]), float(m["ne_c1"]), float(m["ne_hw"]), float(m["v_ne_end"])],
	]
	for wd: Array in wings:
		var c0: float = wd[0]
		var c1: float = wd[1]
		var hw: float = wd[2]
		var ve: float = wd[3]
		var span_v := ve - vb
		var slope_u := (c1 - c0) / maxf(span_v, 1.0)
		var v_r0 := vb - 2.90  # ridge tucked cleanly inside front red tile roof (where red roof > 17.2 m)
		var c_r0 := c0 + slope_u * (v_r0 - vb)
		var half_run := hw + w_ov
		var v_e1 := ve + w_ov
		var c_e1 := c0 + slope_u * (v_e1 - vb)
		var v_r1 := v_e1 - half_run
		var c_r1 := c0 + slope_u * (v_r1 - vb)
		var p3 := func(u: float, v: float, y: float) -> Vector3:
			var q := _w(u, v)
			return Vector3(q.x, y, q.y)
		var e_sw0: Vector3 = p3.call(c0 - half_run, vb, w_eave)
		var e_sw1: Vector3 = p3.call(c_e1 - half_run, v_e1, w_eave)
		var e_ne0: Vector3 = p3.call(c0 + half_run, vb, w_eave)
		var e_ne1: Vector3 = p3.call(c_e1 + half_run, v_e1, w_eave)
		var r0: Vector3 = p3.call(c_r0, v_r0, w_ridge)
		var r1: Vector3 = p3.call(c_r1, v_r1, w_ridge)
		var n_sw := (e_sw1 - e_sw0).cross(r0 - e_sw0).normalized()
		if n_sw.y < 0.0:
			n_sw = -n_sw
		var n_ne := (e_ne0 - e_ne1).cross(r1 - e_ne1).normalized()
		if n_ne.y < 0.0:
			n_ne = -n_ne
		var n_se := (e_ne1 - e_sw1).cross(r1 - e_sw1).normalized()
		if n_se.y < 0.0:
			n_se = -n_se
		_quad(e_sw0, e_sw1, r1, r0, n_sw, AG_METAL)
		_quad(e_ne1, e_ne0, r0, r1, n_ne, AG_METAL)
		_tri(e_sw1, e_ne1, r1, n_se, AG_METAL.darkened(0.05),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Builds the open inner courtyard ground (dark green-grey #5d6a55) and three low courtyard trees
## matching the 3D Tiles top view, well below the palace roof ridge.
func _ag_courtyard(m: Dictionary, g: float) -> void:
	_ag_set_frame(m)
	_mode = M_STONE
	var vb: float = m["v_back"]
	var v_sw: float = m["v_sw_end"]
	var v_ne: float = m["v_ne_end"]
	var ve := minf(v_sw, v_ne)
	var sw_in0: float = float(m["sw_c0"]) + float(m["sw_hw"])
	var sw_in1: float = float(m["sw_c1"]) + float(m["sw_hw"])
	var ne_in0: float = float(m["ne_c0"]) - float(m["ne_hw"])
	var ne_in1: float = float(m["ne_c1"]) - float(m["ne_hw"])
	var court_ring := kit_ccw(_lpoly([
		[sw_in0 + 0.15, vb + 0.15],
		[ne_in0 - 0.15, vb + 0.15],
		[ne_in1 - 0.15, v_ne - 0.10],
		[sw_in1 + 0.15, v_sw - 0.10],
	]))
	_cap(court_ring, g + 0.06, AG_COURT)
	var mid0 := (sw_in0 + ne_in0) * 0.5
	var mid1 := (sw_in1 + ne_in1) * 0.5
	# Three trees along the inner courtyard (matching top.jpg and h315), well under roof height.
	var trees := [
		[0.24, -2.2, 9.5, 2.7],
		[0.52, 1.8, 10.8, 3.0],
		[0.78, -0.6, 9.2, 2.6],
	]
	for tr: Array in trees:
		var t: float = tr[0]
		var du: float = tr[1]
		var cu := lerpf(mid0, mid1, t) + du
		var cv := lerpf(vb, ve, t)
		_varso_tree(_w(cu, cv), g + 0.06, float(tr[2]), float(tr[3]))




## A rectangle in world metres [x0, z0, x1, z1] as a polygon, for `_parts_in`.
func _lpoly_world_box(b: Array) -> PackedVector2Array:
	return PackedVector2Array([Vector2(b[0], b[1]), Vector2(b[2], b[1]), Vector2(b[2], b[3]), Vector2(b[0], b[3])])


## Builds the Kilińskiego wing of the Archiwum (shape from 3D Tiles and LoD2, 2026-11-29): an L of
## three storeys in dusty mauve render on its own mapped outline, eaves at 11.6 m, a pale zinc
## mansard (steep to 14.6 m, then to 16.0 m) with a dormer over every third bay, framed first-floor windows in the
## lean kit on every long face (not the walls it shares with the palace's outline), and its own
## collision.
func _ag_kilinskiego(raw: PackedVector2Array, palace: PackedVector2Array) -> void:
	var ring := kit_ccw(raw)
	var g := _ground_under(ring)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var eave := g + AG_KIL_H
	_prism(ring, g - 0.5, eave, AG_KIL_WALL, none, M_STONE)
	kit_ledge_ring(ring, g - 0.4, 1.0, AG_KIL_PLINTH, 0.08)
	kit_ledge_ring(ring, g + 3.95, 0.2, AG_KIL_TRIM, 0.08)
	kit_cornice_ring(ring, eave - 0.45, AG_KIL_TRIM, 0.45, 0.45)
	# The zinc mansard: a steep lower slope and a low upper one to a flat top.
	var m1 := _inset_ring(ring, 1.1)
	var m2 := _inset_ring(ring, 2.3)
	_slope(ring, ring, eave, m1, eave + AG_KIL_CURB, AG_ZINC)
	_slope(ring, m1, eave + AG_KIL_CURB, m2, eave + AG_KIL_TOP, AG_ZINC.lightened(0.06))
	_cap(m2, eave + AG_KIL_TOP, AG_ZINC.darkened(0.04))
	# Windows on every face longer than 8 m (the short jogs stay plain): three storeys, about 3.3 m bays, framed casements on
	# the two lower storeys and plain panes in the top one; a dormer over every second bay.
	var sills: Array[float] = [g + 1.25, g + 4.75, g + 8.15]
	var n := ring.size()
	var c_idx := 0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var ln := a.distance_to(b)
		if ln < 8.0:
			continue
		# A wall on the palace's outline is a party wall: no windows on it.
		var mid := (a + b) * 0.5
		var shared := false
		for k in palace.size():
			var pc := Geometry2D.get_closest_point_to_segment(mid, palace[k], palace[(k + 1) % palace.size()])
			if pc.distance_to(mid) < 1.0:
				shared = true
				break
		if shared:
			continue
		var out := _out(ring, a, b)
		var wf := kit_front_out(a, b, out)
		var bays := maxi(1, int(round((wf - 1.6) / 3.3)))
		var cols := _spread(0.8 + (wf - 1.6) / float(bays) * 0.5, wf - 0.8 - (wf - 1.6) / float(bays) * 0.5, bays)
		for c in cols.size():
			kit_casement(float(cols[c]), sills[1], 2.05, 0.62, AG_KIL_TRIM, _ag_glass(c_idx + c, 1), Bars.CROSS, false)
		kit_panes(cols, [sills[0]], 1.24, 2.05, AG_GLASS, 0.06)
		kit_panes(cols, [sills[2]], 1.24, 1.85, AG_GLASS, 0.06)
		for c in range(1, cols.size(), 3):
			var at := a.lerp(b, float(cols[c]) / wf) - out * 0.55
			kit_dormer(at, out, eave + 0.6, AG_ZINC.lightened(0.10), AG_KIL_TRIM, AG_GLASS)
		c_idx += cols.size()
	_collide(raw)



# --- Długa: Pałac Teppera-Dückerta and Villa Bogoria -----------------------------------------

const TEPPERA_WALL := Color("#ded0a8")
const TEPPERA_STONE := Color("#a59777")
const TEPPERA_FRAME := Color("#f7f3e9")
const TEPPERA_GLASS := Color("#666d76")
const TEPPERA_TILE := Color("#c05a34")  # Old Town terracotta
const BOGORIA_WALL := Color("#e1ded3")  # Piedra Paloma limestone
const BOGORIA_GRANITE := Color("#555256")
const BOGORIA_FRAME := Color("#77665b")
const BOGORIA_GLASS := Color("#637280")
const BOGORIA_TERRACE := Color("#898884")
const BOGORIA_ROOF := Color("#69725a")
const BOGORIA_ORIGIN := Vector2(-1515.2, -1352.2)
const BOGORIA_AXIS := Vector2(0.459, 0.888)


## The palace's LoD2 bounds centre and OSM shell's vertex mean both fall in
## the open court. Claim those two points in addition to the mapped U.
func _find_dluga_palaces() -> void:
	var teppera := _landmark("Pałac Teppera-Dückerta")
	if teppera.size() >= 3:
		var zones: Array[PackedVector2Array] = [teppera]
		for centre: Vector2 in [Vector2(-1347.71, -1443.51), _centre(teppera)]:
			zones.append(PackedVector2Array([centre + Vector2(-1, -1), centre + Vector2(1, -1),
					centre + Vector2(1, 1), centre + Vector2(-1, 1)]))
		_add_site("teppera_duckerta", zones)
	var bogoria := _landmark("Villa Bogoria")
	if bogoria.size() >= 3:
		_add_site("villa_bogoria", [bogoria])
		sites[-1]["replaces_photo_front"] = "b12871"


## The roof joins three skewed ranges around the open court. Points start at the
## garden end of the southwest wing and follow the eaves, then mark the ridges.
func _build_teppera_duckerta(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_o = Vector2(-1385.4, -1441.2)
	_a = Vector2(0.717, -0.697).normalized()
	_b = Vector2(-_a.y, _a.x)
	var eave := 12.2
	var ring := _lpoly([
		[0.0, 0.0], [9.7, 0.0], [11.2, 3.9], [38.1, 3.8], [38.1, 0.5], [50.0, -1.1],
		[55.5, 31.9], [63.7, 30.4], [65.0, 40.2], [52.2, 42.3], [52.7, 43.8], [41.5, 45.9],
		[40.6, 38.4], [43.1, 38.0], [39.5, 14.9], [30.4, 16.0], [30.4, 16.8],
		[22.4, 17.7], [22.2, 16.9], [12.9, 18.0], [16.0, 43.2], [18.7, 42.7],
		[20.0, 50.0], [8.9, 51.9], [7.1, 22.1], [0.0, 23.1],
	])
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		if edge == 16:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 1.0, _g + eave, _out(ring, a, b), TEPPERA_WALL)
		_flood = false
	_collide(ring)
	var roof := PackedVector3Array()
	for p in ring:
		roof.append(Vector3(p.x, _g + eave, p.y))
	for ridge: Vector3 in [
		Vector3(4.8, 17.3, 5.0), Vector3(5.5, 16.8, 10.4),
		Vector3(10.2, 17.3, 21.0), Vector3(13.2, 17.3, 45.0),
		Vector3(45.0, 17.3, 4.2), Vector3(45.8, 16.8, 9.0),
		Vector3(49.8, 17.3, 36.3), Vector3(61.0, 16.6, 35.7),
		Vector3(47.2, 17.3, 41.4),
	]:
		var p := _w(ridge.x, ridge.z)
		roof.append(Vector3(p.x, _g + ridge.y, p.y))
	var slopes := [
		# Garden elevation and its two projecting hips.
		[0, 1, 26], [1, 2, 27, 26], [2, 3, 31, 27], [3, 4, 30, 31], [4, 5, 30],
		# Northeast wing and the short return on Długa.
		[5, 6, 32, 31, 30], [6, 7, 33, 32], [7, 8, 33], [8, 9, 32, 33],
		[9, 10, 11, 34, 32], [11, 12, 34], [12, 13, 34], [13, 14, 31, 32, 34],
		# Court front and southwest wing.
		[14, 15, 16, 17, 18, 19, 27, 31], [19, 20, 29, 28, 27],
		[20, 21, 22, 29], [22, 23, 29], [23, 24, 28, 29], [24, 25, 28],
		[25, 0, 26, 27, 28],
	]
	var no_window := Vector2(-1, -1)
	for slope: Array in slopes:
		var plan := PackedVector2Array()
		for index: int in slope:
			plan.append(Vector2(roof[index].x, roof[index].z))
		var triangles := Geometry2D.triangulate_polygon(plan)
		for i in range(0, triangles.size(), 3):
			var a := roof[slope[triangles[i]]]
			var b := roof[slope[triangles[i + 1]]]
			var c := roof[slope[triangles[i + 2]]]
			var n := (c - a).cross(b - a).normalized()
			_tri(a, b, c, n if n.y > 0.0 else -n, TEPPERA_TILE,
					no_window, no_window, no_window, -1.0)
	for stack: Vector3 in [
		Vector3(5.7, 16.7, 13.0), Vector3(9.2, 16.5, 26.5), Vector3(11.9, 16.6, 38.0),
		Vector3(15.5, 16.05, 10.1), Vector3(26.2, 16.05, 9.8), Vector3(36.4, 16.05, 9.3),
		Vector3(47.0, 16.55, 16.0), Vector3(48.6, 16.7, 27.8), Vector3(55.8, 16.55, 36.0),
	]:
		kit_chimney(stack.x, stack.z, _g + stack.y, 1.12, TEPPERA_FRAME, 0.85)
	kit_night("public_dark", eave)
	for u: float in [14.8, 37.2]:
		kit_dormer(_w(u, 13.4), _b, _g + 14.35, TEPPERA_TILE, TEPPERA_FRAME, TEPPERA_GLASS)
	_teppera_facades(ring, eave)
	_teppera_gate_piers()


## The three-axis centre of the court is dressed more formally than the two wings.
func _teppera_facades(ring: PackedVector2Array, eave: float) -> void:
	var dressed := {
		8: [1, 1, 1, 1], 10: [1, 1.15, 1], 22: [1, 1.2, 1],
		14: [1, 1, 1], 16: [1.05, 1.25, 1.05], 18: [1, 1, 1],
	}
	var plain := {0: 3, 2: 8, 4: 4, 5: 9, 13: 8, 19: 8, 24: 5, 25: 6}
	for edge in ring.size():
		if not dressed.has(edge) and not plain.has(edge):
			continue
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", eave)
		var formal := edge in [14, 16, 18]
		if edge == 16:
			kit_flood(FLOOD_CREAM)
		kit_shade(0.08, width - 0.08, _g + eave - 0.18, 0.16, TEPPERA_WALL)
		if dressed.has(edge) or edge in [13, 19]:
			kit_ledge(0.08, width - 0.08, _g + 0.22, 0.43, TEPPERA_STONE, 0.075)
			kit_ledge(0.11, width - 0.11, _g + 4.13, 0.12, TEPPERA_STONE, 0.12)
		elif edge in [0, 2, 4, 25]:
			kit_ledge(0.16, width - 0.16, _g + 4.13, 0.13, TEPPERA_STONE, 0.09)
		if dressed.has(edge):
			var bays := kit_rhythm(0.38, width - 0.38, dressed[edge])
			for i in bays.size():
				var u := bays[i]
				if edge == 16 and i == 1:
					kit_gateway(u, _g + 0.10, 2.71, 0.9, TEPPERA_STONE)
					kit_lobby(u - 0.73, u + 0.73, 2.69, Color("#b69b76"))
				else:
					kit_casement(u, _g + 1.28, 1.62, 0.53, TEPPERA_FRAME, TEPPERA_GLASS, Bars.CROSS)
				kit_tenement_window(u, _g + 5.10, 2.28, 0.63, TEPPERA_FRAME, TEPPERA_STONE,
						Head.HOOD if formal else Head.LINTEL, TEPPERA_GLASS, Bars.CROSS)
				kit_tenement_window(u, _g + 8.96, 1.70, 0.54, TEPPERA_FRAME, TEPPERA_STONE,
						Head.ARCH if edge == 16 else Head.NONE, TEPPERA_GLASS, Bars.CROSS)
			if edge == 16:
				kit_lesenes(0.22, width - 0.22, _g + 4.33, _g + 11.72, 2, TEPPERA_STONE, 0.33)
				kit_cornice(0.32, width - 0.32, _g + 11.88, TEPPERA_FRAME, 0.23, 0.32)
				kit_pediment(width * 0.5, width * 0.43, _g + 12.07, 1.42,
						TEPPERA_WALL, TEPPERA_TILE, 0.42, TEPPERA_STONE)
		else:
			var bays := _spread(0.52, width - 0.52, plain[edge])
			if edge in [13, 19, 25]:
				kit_casements(bays, [_g + 5.2], 1.75, 0.49,
						TEPPERA_FRAME, TEPPERA_GLASS, Bars.MULLION, false)
				kit_panes(bays, [_g + 8.96], 0.98, 1.7, TEPPERA_GLASS)
			else:
				kit_panes(bays, [_g + 5.2, _g + 8.96], 1.05, 1.7, TEPPERA_GLASS)
			# Only selected low rooms on the quieter sides stay occupied in the evening.
			for i in bays.size():
				kit_panes([bays[i]], [_g + 1.32], 0.98, 1.7, TEPPERA_GLASS, 0.05, i % 3 == edge % 3)
		_flood = false


## Stone piers and the small wind figures at the ends of the two mapped fences.
## The city owns the railings and their collision, including the central gap.
func _teppera_gate_piers() -> void:
	var a := Vector2(-1336.2, -1419.3)
	var b := Vector2(-1323.6, -1437.2)
	kit_front(a, b)
	for u: float in [0.68, 9.20, 12.98, 21.16]:
		_lbox(u, -0.23, 0.38, 0.36, _g - 0.48, _g + 1.98, TEPPERA_STONE)
		_lbox(u, -0.23, 0.45, 0.43, _g + 1.98, _g + 2.19, TEPPERA_WALL)
		var side := -1.0 if u < 11.0 else 1.0
		_frustum(_rect(u, -0.23, 0.27, 0.23), _g + 2.19,
				_rect(u + side * 0.12, -0.26, 0.23, 0.16), _g + 3.12, TEPPERA_WALL)
		_lbox(u + side * 0.13, -0.25, 0.13, 0.13, _g + 3.12, _g + 3.39, TEPPERA_WALL)


## The limestone street body follows the mapped arc. Flat terraces step
## back above it, with a light well continuing down through all three tiers.
func _build_villa_bogoria(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_o = BOGORIA_ORIGIN
	_a = BOGORIA_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var outline := _lpoly([
		[0.0, 0.0], [0.05, -11.45], [12.95, -11.43], [11.45, -22.35],
		[0.05, -20.8], [0.0, -32.4], [58.0, -40.1], [59.3, -29.8],
		[59.3, -26.75], [59.05, -24.4], [58.55, -21.6], [57.8, -18.4],
		[56.1, -14.9], [55.15, -12.65], [53.15, -10.1], [50.4, -7.15],
		[47.7, -5.1], [46.1, -4.1], [43.1, -2.4], [39.85, -1.1],
		[36.7, -0.5], [33.3, 0.0],
	])
	var body := kit_ccw(outline)
	var terrace := _largest(Geometry2D.offset_polygon(body, -2.1, Geometry2D.JOIN_MITER))
	var attic := _largest(Geometry2D.offset_polygon(body, -4.4, Geometry2D.JOIN_MITER))
	var patio := _lrect(Rect2(25.5, -24.0, 11.0, 9.0))
	_prism(body, _g - 1.0, _g + 12.8, BOGORIA_WALL, Color.TRANSPARENT)
	_prism(terrace, _g + 12.8, _g + 16.0, BOGORIA_WALL, Color.TRANSPARENT)
	_prism(attic, _g + 16.0, _g + 19.2, BOGORIA_WALL, Color.TRANSPARENT)
	for i in patio.size():
		var a := patio[i]
		var b := patio[(i + 1) % patio.size()]
		_wall(a, b, _g - 1.0, _g + 19.2, -_out(patio, a, b), BOGORIA_WALL)
	_cap_holes(body, [patio], _g + 12.8, BOGORIA_TERRACE)
	_cap_holes(terrace, [patio], _g + 16.0, BOGORIA_TERRACE)
	_cap_holes(attic, [patio], _g + 19.2, BOGORIA_ROOF)
	_collide(body)
	_bogoria_facades(outline, terrace, attic, patio)


## The three street runs and the corner chain have separate bay rhythms.
func _bogoria_facades(outline: PackedVector2Array, terrace: PackedVector2Array,
		attic: PackedVector2Array, patio: PackedVector2Array) -> void:
	for street: Array in [
		[21, [1, 1, 1, 1.12, 1, 1, 1, 1, 1]],
		[6, [0.9, 1.2, 0.9]],
		[5, [1, 1, 1.2, 1, 1, -1, 1, 1, 1]],
	]:
		var edge: int = street[0]
		var a := outline[edge]
		var b := outline[(edge + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("flats_warm", 12.8)
		kit_flat(6.0)
		var bays := kit_rhythm(0.5, width - 0.5, street[1])
		for i in bays.size():
			var u := bays[i]
			var half := 1.46 if edge == 5 else (1.28 if edge == 21 else 1.14)
			_bogoria_base_bay(u, half, i % 3 != 1)
			if edge == 21 and i == 3:
				kit_gateway(u, _g + 0.1, 2.65, half + 0.12, BOGORIA_GRANITE, false)
				kit_lobby(u - half, u + half, 2.63, Color("#c9ac89"))
				kit_face(0.15)
				kit_lesenes(u - half + 0.05, u + half - 0.05, _g + 0.13, _g + 2.60,
						3, BOGORIA_FRAME, 0.075)
				kit_face(0.0)
			else:
				kit_shopfront(u, _g + 0.22, _g + 2.38, half + 0.12,
						BOGORIA_FRAME, BOGORIA_GLASS, BOGORIA_WALL)
		kit_shade(0.08, width - 0.08, _g + 3.24, 0.13, BOGORIA_WALL)
		kit_shade(0.08, width - 0.08, _g + 12.70, 0.16, BOGORIA_WALL)
	_bogoria_curve(outline)
	_bogoria_setback(terrace, 12.8)
	_bogoria_setback(attic, 16.0)
	for edge in patio.size():
		var a := patio[edge]
		var b := patio[(edge + 1) % patio.size()]
		var width := kit_front_out(a, b, -_out(patio, a, b))
		kit_night("flats_warm", 19.2)
		kit_flat(5.0)
		if edge in [1, 3]:
			# Light circulation panes have independent ranks within each floor.
			kit_stair_strip(width * 0.5, _g + 0.48, _g + 18.94, 0.45,
					BOGORIA_FRAME, Color("#a49b89"), 3.2)
		kit_panes([width * 0.20, width * 0.80], [
			_g + 1.0, _g + 4.14, _g + 7.34, _g + 10.54, _g + 13.74, _g + 16.94,
		], 1.3, 1.52, BOGORIA_GLASS)


## Place each arc bay on the mapped chord that contains its centre so the glazing
## follows the limestone curve. Keep enough stone at both ends of a chord.
func _bogoria_curve(outline: PackedVector2Array) -> void:
	var ends: Array[float] = [0.0]
	for edge in range(7, 21):
		ends.append(ends[-1] + outline[edge].distance_to(outline[edge + 1]))
	var bays := kit_rhythm(0.0, ends[-1], [0.85, 1, 1, 1, 1, 1, 1, 0.85])
	for i in bays.size():
		var segment := 0
		while ends[segment + 1] < bays[i]:
			segment += 1
		var a := outline[7 + segment]
		var b := outline[8 + segment]
		var width := kit_front_out(a, b, _out(outline, a, b))
		var distance := bays[i] - ends[segment]
		var half := minf(1.12, width * 0.36)
		var u := clampf(distance if _o == a else width - distance, half + 0.21, width - half - 0.21)
		kit_night("flats_warm", 12.8)
		kit_flat(6.0)
		_bogoria_base_bay(u, half, i % 3 != 1)
		kit_shopfront(u, _g + 0.22, _g + 2.38, half, BOGORIA_FRAME, BOGORIA_GLASS, BOGORIA_WALL)
	for edge in range(7, 21):
		var a := outline[edge]
		var b := outline[edge + 1]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_shade(0.04, width - 0.04, _g + 3.24, 0.13, BOGORIA_WALL)
		kit_shade(0.04, width - 0.04, _g + 12.70, 0.16, BOGORIA_WALL)


func _bogoria_base_bay(u: float, half: float, recessed: bool) -> void:
	var span := half + 0.16
	kit_lesenes(u - span, u + span, _g + 3.29, _g + 12.55, 2,
			BOGORIA_WALL.darkened(0.17), 0.12)
	for row: float in [3.36, 6.56, 9.76]:
		if recessed:
			kit_loggia(u, _g + row, 2.68, half, Rail.GLASS, BOGORIA_FRAME, BOGORIA_WALL, BOGORIA_GLASS)
		else:
			kit_casement(u, _g + row + 0.44, 2.16, half, BOGORIA_FRAME,
					BOGORIA_GLASS, Bars.MULLION, false)
		if row < 9.0:
			kit_shade(u - half, u + half, _g + row + 2.93, 0.12, BOGORIA_WALL)


## Penthouse glazing is sparser, leaving a run of limestone above the terraces.
func _bogoria_setback(ring: PackedVector2Array, foot: float) -> void:
	var axis := BOGORIA_AXIS.normalized()
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		if ((a + b) * 0.5 - BOGORIA_ORIGIN).dot(axis) < 16.5 and a.distance_to(b) < 26.0:
			continue  # the north party-wall notch
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_shade(0.06, width - 0.06, _g + foot + 3.05, 0.11, BOGORIA_WALL)
		if width < 2.8:
			continue
		kit_night("flats_warm", foot + 3.2)
		kit_flat(6.0)
		var rhythm := [1.0]
		if width >= 38.0:
			rhythm = [1, 1, 1.2, 1, 1, -1, 1, 1]
		elif width >= 20.0:
			rhythm = [1, 1, 1.15, 1, 1, 1, 1]
		elif width >= 7.5:
			rhythm = [1, 1.2, 1]
		kit_casements(kit_rhythm(0.27, width - 0.27, rhythm), [_g + foot + 0.54],
				2.04, minf(1.15, (width - 0.54) * 0.33 / rhythm.size()),
				BOGORIA_FRAME, BOGORIA_GLASS, Bars.MULLION, false)


# --- Dom Pod Królami (Hipoteczna 2; docs/landmarks/specs/dom_pod_krolami.md) ---

const KROLAMI_ORIGIN := Vector2(-1141.0, -1277.3)
const KROLAMI_AXIS := Vector2(0.630982, 0.775797)
const KROLAMI_WALL := Color("#e2e0d7")
const KROLAMI_ACCENT := Color("#aaa092")
const KROLAMI_FRAME := Color("#504139")
const KROLAMI_GLASS := Color("#515b60")
const KROLAMI_ROOF := Color("#75827d")


func _find_dom_pod_krolami() -> void:
	var outline := _landmark("Dom Pod Królami")
	if outline.size() < 3:
		return
	# This footprint contains both the OSM shell centre and the centre of the single LoD2 run.
	_add_site("dom_pod_krolami", [outline])
	sites[-1]["replaces_photo_front"] = "b12755"


func _build_dom_pod_krolami(site: Dictionary) -> void:
	_mode = M_STONE
	var front_end := KROLAMI_ORIGIN + KROLAMI_AXIS * 48.5
	kit_front(KROLAMI_ORIGIN, front_end)
	var outline: PackedVector2Array = site["zone"][0]
	var street := _w(24.4, 0.0)
	_g = (_ground_under(outline) + map.terrain_height(street.x, street.y)) * 0.5
	var base := _g - 1.5
	var high_eave := _g + 15.7
	var low_eave := _g + 8.0
	var house := _lrect(Rect2(13.3, -12.6, 22.1, 12.6))
	# The Hipoteczna wash belongs to the three street wall sections.
	kit_flood(FLOOD_WARM)
	_wall(_w(0.0, 0.0), _w(13.3, 0.0), base, low_eave, _b, KROLAMI_WALL)
	_wall(_w(13.3, 0.0), _w(35.4, 0.0), base, high_eave, _b, KROLAMI_WALL)
	_wall(_w(35.4, 0.0), _w(48.5, 0.0), base, low_eave, _b, KROLAMI_WALL)
	_flood = false
	_prism(house, base, high_eave, KROLAMI_WALL, Color.TRANSPARENT)
	_hip(24.35, -6.30, 11.05, 6.30, high_eave, 5.6, KROLAMI_ROOF)

	# The end ranges carry the tall corner hips. Lower saddle roofs join them along the long edges.
	for range_plan: Rect2 in [Rect2(0.0, -31.2, 7.8, 31.2), Rect2(41.0, -31.2, 7.5, 31.2)]:
		var centre := range_plan.get_center()
		_prism(_lrect(range_plan), base, low_eave, KROLAMI_WALL, Color.TRANSPARENT)
		_hip(centre.x, centre.y, range_plan.size.x * 0.5, 15.6, low_eave, 3.4, KROLAMI_ROOF)
	for range_plan: Rect2 in [Rect2(7.8, -31.2, 33.2, 7.7), Rect2(7.8, -7.4, 5.5, 7.4),
			Rect2(35.4, -7.4, 5.6, 7.4)]:
		var centre := range_plan.get_center()
		_prism(_lrect(range_plan), base, low_eave, KROLAMI_WALL, Color.TRANSPARENT)
		# Open gable ends sit inside the adjacent roofs or the main house.
		_gable(range_plan.position.x - 2.0, range_plan.end.x + 2.0, centre.y,
				range_plan.size.y * 0.5, low_eave, 1.65, KROLAMI_WALL, KROLAMI_ROOF.darkened(0.05), false)

	var link := _lrect(Rect2(21.6, -23.5, 5.5, 10.9))
	_prism(link, base, _g + 6.85, KROLAMI_WALL, Color.TRANSPARENT)
	_hip(24.35, -18.05, 2.75, 5.45, _g + 6.85, 0.45, Color("#626e69"))
	_collide(outline)
	# Court walls follow the two voids on either side of the low link.
	_collide(_lpoly([[7.8, -23.5], [21.6, -23.5], [21.6, -12.6], [13.3, -12.6],
			[13.3, -7.4], [7.8, -7.4]]))
	_collide(_lpoly([[27.1, -23.5], [41.0, -23.5], [41.0, -7.4], [35.4, -7.4],
			[35.4, -12.6], [27.1, -12.6]]))

	for stack: Vector3 in [Vector3(20.1, 20.85, -6.3), Vector3(28.8, 20.85, -6.3),
			Vector3(3.9, 11.0, -9.0), Vector3(3.9, 11.0, -22.0),
			Vector3(44.75, 11.0, -10.2), Vector3(44.75, 11.0, -21.4),
			Vector3(18.3, 9.35, -27.35), Vector3(33.2, 9.35, -27.35)]:
		kit_chimney(stack.x, stack.z, _g + stack.y, 1.0, KROLAMI_ACCENT.lightened(0.24))
	var returns := [_w(0.0, -31.2), _w(0.0, 0.0), _w(48.5, 0.0), _w(48.5, -31.2)]
	_krolami_inner_faces()
	_krolami_return(returns[0], returns[1], [1.2, 1, 1, 1, -0.75, 1, 1, 1.15], false)
	_krolami_return(returns[2], returns[3], [1.15, 1, 1, 1, 1, 1.2, 1.35], true)

	# The shallow street cross-gable meets the front slope of the tall hip.
	kit_front(KROLAMI_ORIGIN, front_end)
	var pediment := _w(24.35, 0.03)
	var behind := _w(24.35, -1.0)
	kit_flood(FLOOD_WARM)
	kit_front(pediment, behind)
	_gable(0.0, 3.1, 0.0, 5.2, high_eave, 2.2, KROLAMI_WALL, KROLAMI_ROOF, false)
	_flood = false
	_krolami_hipoteczna(front_end)


func _krolami_hipoteczna(front_end: Vector2) -> void:
	kit_front(KROLAMI_ORIGIN, front_end)
	kit_night("public_dark", 15.7)
	kit_flood(FLOOD_WARM)
	var oculus := _w(24.35, 0.072)
	var normal := Vector3(_b.x, 0.0, _b.y)
	var opening := Vector3(oculus.x, _g + 16.5, oculus.y)
	_disc(opening, normal, 0.36, 10, KROLAMI_ACCENT)
	_mode = pack_pane(1, 0.99, 0.75)
	_disc(opening + normal * 0.035, normal, 0.26, 10, KROLAMI_FRAME.darkened(0.35))
	_mode = M_STONE
	var centre := kit_rhythm(13.7, 35.0, [1, 1, 1, 1.15, 1, 1, 1])
	var lower := kit_rhythm(0.75, 13.3, [1.35, 1, 1]) + centre
	lower.append_array(kit_rhythm(35.4, 47.75, [1, 1, 1.35]))
	kit_casements(lower, [_g + 1.02, _g + 5.36], 1.6, 0.56, KROLAMI_FRAME, KROLAMI_GLASS,
			Bars.CROSS, true, Color.TRANSPARENT, [Vector2i(6, 0)])
	kit_gateway(centre[3], _g + 0.12, 2.61, 0.9, KROLAMI_ACCENT, false)
	kit_casements(centre, [_g + 13.0], 1.72, 0.63, KROLAMI_FRAME, KROLAMI_GLASS)
	for i in centre.size():
		if i == 3:
			kit_french_balcony(centre[i], _g + 8.97, 2.28, 0.64, KROLAMI_FRAME,
					KROLAMI_FRAME.darkened(0.28), KROLAMI_GLASS, KROLAMI_ACCENT)
		else:
			var head := Head.GABLE if i == 2 or i == 4 else Head.LINTEL
			kit_tenement_window(centre[i], _g + 9.28, 2.08, 0.62, KROLAMI_FRAME,
					KROLAMI_ACCENT, head, KROLAMI_GLASS, Bars.CROSS)
	kit_ledge(centre[3] - 1.55, centre[3] + 1.55, _g + 8.72, 0.22, KROLAMI_ACCENT, 0.48)
	kit_shade(centre[3] - 1.55, centre[3] + 1.55, _g + 8.72, 0.18, KROLAMI_WALL)
	kit_ledge(0.16, 23.1, _g - 0.08, 0.56, KROLAMI_ACCENT, 0.08)
	kit_ledge(25.6, 48.34, _g - 0.08, 0.56, KROLAMI_ACCENT, 0.08)
	for end: Vector2 in [Vector2(0.15, 13.16), Vector2(35.54, 48.35)]:
		kit_ledge(end.x, end.y, _g + 7.72, 0.22, KROLAMI_WALL.lightened(0.17), 0.15)
		kit_shade(end.x, end.y, _g + 7.68, 0.22, KROLAMI_WALL)
	kit_ledge(13.49, 35.22, _g + 15.43, 0.22, KROLAMI_WALL.lightened(0.17), 0.16)
	kit_shade(13.49, 35.22, _g + 15.39, 0.22, KROLAMI_WALL)
	_krolami_reliefs(0.2, 48.3, 31)
	_flood = false


## The royal busts read as pale reliefs on darker circular fields at the driving zoom.
func _krolami_reliefs(u0: float, u1: float, count: int) -> void:
	kit_ledge(u0, u1, _g + 3.95, 0.79, KROLAMI_WALL.darkened(0.09), 0.06)
	var normal := Vector3(_b.x, 0.0, _b.y)
	for u: float in _spread(u0 + 0.18, u1 - 0.18, count):
		var field := _w(u, 0.10)
		_disc(Vector3(field.x, _g + 4.345, field.y), normal, 0.33, 8, KROLAMI_ACCENT)
		_ktri(u - 0.20, _g + 4.16, u + 0.20, _g + 4.16, u, _g + 4.43, 0.145,
				KROLAMI_WALL.lightened(0.16))
		var head := _w(u, 0.175)
		_disc(Vector3(head.x, _g + 4.46, head.y), normal, 0.115, 6, KROLAMI_WALL.lightened(0.16))


func _krolami_return(a: Vector2, b: Vector2, rhythm: Array, service: bool) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark", 8.0)
	var cols := kit_rhythm(0.7, width - 0.7, rhythm)
	var skip := [Vector2i(5, 0)] if service else []
	kit_casements(cols, [_g + 1.09, _g + 5.34], 1.62, 0.61, KROLAMI_FRAME,
			KROLAMI_GLASS, Bars.CROSS, true, Color.TRANSPARENT, skip)
	if service:
		kit_gateway(cols[5], _g + 0.08, 2.70, 0.97, KROLAMI_ACCENT, false)
		_krolami_reliefs(0.18, 7.55, 6)
	kit_ledge(0.18, width - 0.18, _g + 7.72, 0.22, KROLAMI_WALL.lightened(0.17), 0.15)
	kit_shade(0.18, width - 0.18, _g + 7.68, 0.22, KROLAMI_WALL)
	kit_ledge(0.18, width - 0.18, _g + 4.83, 0.17, KROLAMI_ACCENT.lightened(0.21), 0.10)


func _krolami_inner_faces() -> void:
	# Plan coordinates are captured before turning the kit frame to each wall.
	var faces: Array = []
	for e: Array in [
		[48.5, -31.2, 0.0, -31.2, 12], [7.8, -23.5, 21.6, -23.5, 4],
		[27.1, -23.5, 41.0, -23.5, 4], [7.8, -7.4, 7.8, -23.5, 5],
		[41.0, -23.5, 41.0, -7.4, 5], [13.3, -7.4, 7.8, -7.4, 2],
		[41.0, -7.4, 35.4, -7.4, 2], [21.6, -23.5, 21.6, -12.6, 3],
		[27.1, -12.6, 27.1, -23.5, 3],
	]:
		faces.append([_w(e[0], e[1]), _w(e[2], e[3]), e[4]])
	var west := [_w(13.3, -12.6), _w(13.3, -7.4)]
	var east := [_w(35.4, -7.4), _w(35.4, -12.6)]
	var west_upper := [_w(13.3, -12.6), _w(13.3, 0.0)]
	var east_upper := [_w(35.4, 0.0), _w(35.4, -12.6)]
	var rear := [_w(35.4, -12.6), _w(13.3, -12.6)]
	for face: Array in faces:
		var width := kit_front(face[0], face[1])
		kit_night("public_dark")
		kit_panes(_spread(0.38, width - 0.38, face[2]), [_g + 1.21, _g + 5.02],
				0.94, 1.46, KROLAMI_GLASS)
	for face: Array in [west, east]:
		var width := kit_front(face[0], face[1])
		kit_night("public_dark")
		kit_panes(_spread(0.35, width - 0.35, 2), [_g + 1.12, _g + 5.16], 0.98, 1.5, KROLAMI_GLASS)
	var width := kit_front(west_upper[0], west_upper[1])
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.8, width - 0.8, [1, 1, 1, 1]), [_g + 9.34, _g + 13.0],
			1.62, 0.53, KROLAMI_FRAME, KROLAMI_GLASS, Bars.MULLION)
	width = kit_front(east_upper[0], east_upper[1])
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.8, width - 0.8, [-1.7, 1, -1.2]), [_g + 9.34, _g + 13.0],
			1.62, 0.53, KROLAMI_FRAME, KROLAMI_GLASS, Bars.MULLION)
	width = kit_front(rear[0], rear[1])
	kit_night("public_dark")
	var rear_cols := _spread(0.75, width - 0.75, 7)
	kit_panes(rear_cols, [_g + 9.24, _g + 13.0], 1.22, 1.78, KROLAMI_GLASS)
	rear_cols.remove_at(3)  # The cross-court link meets the lower wall here.
	kit_panes(rear_cols, [_g + 1.17, _g + 5.20], 1.14, 1.65, KROLAMI_GLASS)


# --- Pałac Blanka (Senatorska 14; docs/landmarks/specs/palac_blanka.md) ---

const BLANKA_ORIGIN := Vector2(-970.4, -1211.1)
const BLANKA_AXIS := Vector2(0.777815, -0.628493)
const BLANKA_WALL := Color("#e3cfaa")
const BLANKA_ACCENT := Color("#ac9673")
const BLANKA_FRAME := Color("#f0ebe0")
const BLANKA_GLASS := Color("#697175")
const BLANKA_IRON := Color("#49423a")
const BLANKA_LIGHT := Color("#ffca76")
const BLANKA_ROOF := Color("#a75843")


func _find_palac_blanka() -> void:
	var outline := _landmark("Pałac Blanka")
	if outline.size() < 3:
		return
	# The OSM and LoD2 shell centres land in the open court. Claim just their
	# small rectangle, clear of the gate opening and Jabłonowskich.
	var centres := PackedVector2Array([Vector2(-938.2, -1210.6), Vector2(-934.6, -1210.6),
			Vector2(-934.6, -1206.1), Vector2(-938.2, -1206.1)])
	_add_site("palac_blanka", [outline, centres])


func _build_palac_blanka(site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(BLANKA_ORIGIN, BLANKA_ORIGIN + BLANKA_AXIS * 44.9)
	_g = _ground_under(site["zone"][0])
	var base := _g - 0.6
	var main_eave := _g + 9.35
	var wing_eave := _g + 8.45
	var main := _lpoly([[0.0, 0.0], [20.5, 0.0], [20.5, -0.92], [28.4, -0.92], [28.4, 0.0],
			[44.9, 0.0], [47.2, 15.8], [28.5, 15.2], [27.0, 17.05], [22.3, 17.0],
			[20.65, 15.2], [0.0, 14.85]])
	kit_flood(FLOOD_CREAM)
	for i in range(6, 11):
		_wall(main[i], main[i + 1], base, main_eave, _out(main, main[i], main[i + 1]), BLANKA_WALL)
	_flood = false
	_prism(main, base, main_eave, BLANKA_WALL, Color.TRANSPARENT)
	_blanka_roof(main_eave,
			[Vector3(0.0, 0.0, 0.0), Vector3(44.9, 0.0, 0.0),
			Vector3(47.2, 0.0, 15.8), Vector3(0.0, 0.0, 14.85),
			Vector3(7.9, 5.95, 7.0), Vector3(39.3, 5.95, 7.5)],
			[[0, 1, 5, 4], [1, 2, 5], [2, 3, 4, 5], [3, 0, 4]])
	# Small roof over the court risalit, with sides buried into the main roof slope.
	_blanka_roof(main_eave,
			[Vector3(20.65, 0.0, 15.2), Vector3(22.3, 0.0, 17.0), Vector3(27.0, 0.0, 17.05),
			Vector3(28.5, 0.0, 15.2), Vector3(20.65, 0.0, 10.5), Vector3(28.5, 0.0, 10.5),
			Vector3(24.65, 4.3, 13.6), Vector3(24.65, 4.3, 10.5)],
			[[0, 1, 6], [1, 2, 6], [2, 3, 6], [3, 5, 7, 6], [4, 0, 6, 7]])
	for stack: Vector3 in [Vector3(10.2, 14.97, 7.03), Vector3(17.2, 15.0, 7.15),
			Vector3(31.5, 15.0, 7.38), Vector3(38.2, 14.95, 7.48),
			Vector3(5.25, 11.85, 26.6), Vector3(12.0, 11.85, 36.54),
			Vector3(44.1, 11.85, 28.7), Vector3(38.6, 11.85, 38.12)]:
		kit_chimney(stack.x, stack.z, _g + stack.y, 0.95, BLANKA_FRAME, 0.72)
	_blanka_wings(base, wing_eave)
	_collide(site["zone"][0])

	kit_front(BLANKA_ORIGIN, BLANKA_ORIGIN + BLANKA_AXIS * 44.9)
	var rear := _w(24.45, -0.92)
	var inside := _w(24.45, 1.0)
	_blanka_gate()
	kit_front(rear, inside)
	_gable(0.0, 6.2, 0.0, 3.95, main_eave, 5.2, BLANKA_WALL, BLANKA_ROOF, false)
	_blanka_main_faces(main)


## Paired L roofs turn at a common ridge height, with a valley toward the court.
func _blanka_wings(base: float, eave: float) -> void:
	var west: Array[Vector3] = [
		Vector3(0.0, 0.0, 14.80), Vector3(3.8, 0.0, 14.91), Vector3(3.8, 0.0, 18.48),
		Vector3(9.0, 0.0, 18.5), Vector3(10.6, 0.0, 20.5), Vector3(10.9, 0.0, 33.0),
		Vector3(20.15, 0.0, 33.65), Vector3(21.3, 0.0, 35.4), Vector3(21.3, 0.0, 39.45),
		Vector3(19.8, 0.0, 40.8), Vector3(0.15, 0.0, 39.4),
		Vector3(5.15, 3.75, 22.1), Vector3(5.35, 3.75, 35.95), Vector3(16.8, 3.75, 37.0),
	]
	var east: Array[Vector3] = [
		Vector3(47.17, 0.0, 15.73), Vector3(43.6, 0.0, 15.55), Vector3(43.85, 0.0, 19.1),
		Vector3(40.1, 0.0, 19.6), Vector3(38.85, 0.0, 21.3), Vector3(40.5, 0.0, 34.55),
		Vector3(30.9, 0.0, 34.0), Vector3(29.35, 0.0, 35.25), Vector3(29.55, 0.0, 39.8),
		Vector3(31.2, 0.0, 41.55), Vector3(48.85, 0.0, 42.65),
		Vector3(43.5, 3.75, 22.9), Vector3(45.1, 3.75, 38.35), Vector3(33.55, 3.75, 37.95),
		Vector3(50.1, 0.0, 40.6), Vector3(49.85, 0.0, 39.0),
	]
	var common_faces := [[0, 1, 2, 3, 4, 11], [4, 5, 12, 11], [5, 6, 13, 12],
			[6, 7, 8, 9, 13], [9, 10, 12, 13]]
	for roof: Array[Vector3] in [west, east]:
		kit_front(BLANKA_ORIGIN, BLANKA_ORIGIN + BLANKA_AXIS * 44.9)
		var ring := PackedVector2Array()
		for at: Vector3 in roof:
			if is_zero_approx(at.y):
				ring.append(_w(at.x, at.z))
		# The northeast pavilion has an extra chamfer along the street.
		if ring.size() == 13:
			_blanka_roof(eave, roof, common_faces + [[0, 15, 12, 11], [15, 14, 10, 12]])
		else:
			_blanka_roof(eave, roof, common_faces + [[0, 10, 12, 11]])
		kit_flood(FLOOD_CREAM)
		for i in range(4, 9):
			_wall(ring[i], ring[i + 1], base, eave, _out(ring, ring[i], ring[i + 1]), BLANKA_WALL)
		_flood = false
		_prism(kit_ccw(ring), base, eave, BLANKA_WALL, Color.TRANSPARENT)
		_blanka_wing_faces(ring)


func _blanka_main_faces(ring: PackedVector2Array) -> void:
	for edge: int in [0, 2, 4]:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 9.35)
		var cols := _spread(0.42, width - 0.42, {0: 6, 2: 3, 4: 5}[edge])
		kit_panes(cols, [_g + 1.57], 1.05, 1.83, BLANKA_GLASS)
		kit_panes(cols, [_g + 5.25], 1.18, 2.28, BLANKA_GLASS)
		kit_shade(0.15, width - 0.15, _g + 9.07, 0.21, BLANKA_WALL)
	for edge: int in range(5, 11):
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 9.35)
		if edge != 5:
			kit_flood(FLOOD_CREAM)
		if edge != 8:
			_blanka_bands(width, 9.35)
		match edge:
			8:
				var u := width * 0.5
				kit_gateway(u, _g + 0.1, 2.64, 1.0, BLANKA_ACCENT)
				kit_french_balcony(u, _g + 4.88, 2.53, 0.67, BLANKA_FRAME, BLANKA_IRON,
						BLANKA_GLASS, BLANKA_ACCENT)
				kit_ledge(u - 1.55, u + 1.55, _g + 4.63, 0.22, BLANKA_ACCENT, 0.52)
				kit_shade(u - 1.55, u + 1.55, _g + 4.63, 0.21, BLANKA_WALL)
				kit_pediment(u, 1.97, _g + 8.65, 1.17, BLANKA_FRAME, BLANKA_ROOF, 0.25,
						BLANKA_ACCENT.lightened(0.24))
				_kbox(u - 0.19, u + 0.19, 0.03, 0.33, _g + 4.0, _g + 4.23, BLANKA_IRON)
				_kbox(u - 0.13, u + 0.13, 0.10, 0.30, _g + 3.72, _g + 4.0, BLANKA_LIGHT, M_LAMP)
			7, 9:
				kit_casements(kit_rhythm(0.25, width - 0.25, [1]), [_g + 5.18], 2.28,
						0.39, BLANKA_FRAME, BLANKA_GLASS, Bars.MULLION)
			_:
				var rhythm := [1, 1, 1, 1] if edge == 5 else [1, 1, 1, 1.15]
				var cols := kit_rhythm(0.48, width - 0.48, rhythm)
				kit_casements(cols, [_g + 1.58], 1.91, 0.59, BLANKA_FRAME, BLANKA_GLASS)
				for u: float in cols:
					kit_tenement_window(u, _g + 5.15, 2.3, 0.66, BLANKA_FRAME,
							BLANKA_ACCENT, Head.LINTEL, BLANKA_GLASS, Bars.CROSS)
		_flood = false


func _blanka_wing_faces(ring: PackedVector2Array) -> void:
	var east := ring.size() == 13
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 8.45)
		if edge >= 4 and edge <= 8:
			kit_flood(FLOOD_CREAM)
		if edge >= 4:
			_blanka_bands(width, 8.45)
		var street: Array = []
		match edge:
			9:
				street = [1.05, 1, 1, 1, 1] if east else [1, 1, 1, 1, 1, 1.05]
			10:
				if east:
					street = [1]
			12:
				street = [1, 1, 1, 1, -0.6, 1, 1, 1, 1]
		if not street.is_empty():
			var cols := kit_rhythm(0.48, width - 0.48, street)
			kit_casements(cols, [_g + 1.48], 1.80, 0.57, BLANKA_FRAME, BLANKA_GLASS)
			for u: float in cols:
				kit_tenement_window(u, _g + 5.0, 1.76, 0.58, BLANKA_FRAME, BLANKA_ACCENT,
						Head.LINTEL, BLANKA_GLASS, Bars.CROSS)
		elif edge in [4, 5, 7]:
			var cols := _spread(0.35, width - 0.35, ceili(width / 3.55))
			kit_panes(cols, [_g + 1.5, _g + 5.05], 1.04, 1.72, BLANKA_GLASS)
		_flood = false


func _blanka_bands(width: float, eave: float) -> void:
	kit_ledge(0.16, width - 0.16, _g - 0.05, 0.67, BLANKA_ACCENT, 0.075)
	kit_ledge(0.16, width - 0.16, _g + 4.02, 0.19, BLANKA_ACCENT.lightened(0.15), 0.09)
	kit_ledge(0.16, width - 0.16, _g + eave - 0.27, 0.2, BLANKA_FRAME, 0.15)
	kit_shade(0.16, width - 0.16, _g + eave - 0.31, 0.19, BLANKA_WALL)
	for y: float in [0.94, 3.52]:
		kit_shade(0.16, width - 0.16, _g + y, 0.048, BLANKA_WALL.lightened(0.17))


## The open gate leaves a drive between the two stone piers and their warm lanterns.
func _blanka_gate() -> void:
	var threshold := 39.85
	for u: float in [22.35, 28.44]:
		var at := _w(u, threshold)
		var foot: float = map.terrain_height(at.x, at.y)
		_kbox(u - 0.37, u + 0.37, threshold - 0.37, threshold + 0.37, foot - 0.3, foot + 2.55, BLANKA_WALL)
		_kbox(u - 0.45, u + 0.45, threshold - 0.45, threshold + 0.45, foot + 2.55, foot + 2.75, BLANKA_ACCENT)
		_kbox(u - 0.19, u + 0.19, threshold - 0.19, threshold + 0.19, foot + 2.75, foot + 3.16,
				BLANKA_LIGHT, M_LAMP)
		_kbox(u - 0.23, u + 0.23, threshold - 0.23, threshold + 0.23, foot + 3.16, foot + 3.27, BLANKA_IRON)
	kit_face(threshold)
	for rail: Vector2 in [Vector2(21.26, 22.0), Vector2(28.80, 29.52)]:
		kit_lesenes(rail.x, rail.y, _g + 0.10, _g + 1.95, 5, BLANKA_IRON, 0.052)
		for y: float in [0.25, 1.78]:
			_kquad(rail.x, rail.y, _g + y, _g + y + 0.06, threshold + 0.08, BLANKA_IRON)
	var leaves := [[_w(22.75, threshold), _w(22.75, threshold - 2.1)],
			[_w(28.04, threshold - 2.1), _w(28.04, threshold)]]
	for leaf: Array in leaves:
		var width := kit_front(leaf[0], leaf[1])
		kit_lesenes(0.0, width, _g + 0.10, _g + 1.95, 8, BLANKA_IRON, 0.053)
		for y: float in [0.25, 1.78]:
			_kquad(0.0, width, _g + y, _g + y + 0.06, 0.08, BLANKA_IRON)


## The roof plan gives each facet its eave or ridge points in local metres.
func _blanka_roof(eave: float, points: Array[Vector3], faces: Array) -> void:
	var world := PackedVector3Array()
	for point in points:
		var at := _w(point.x, point.z)
		world.append(Vector3(at.x, eave + point.y, at.y))
	for face: Array in faces:
		var plan := PackedVector2Array()
		for i: int in face:
			plan.append(Vector2(points[i].x, points[i].z))
		var triangles := Geometry2D.triangulate_polygon(plan)
		for j in range(0, triangles.size(), 3):
			var a := world[face[triangles[j]]]
			var b := world[face[triangles[j + 1]]]
			var c := world[face[triangles[j + 2]]]
			var n := (b - a).cross(c - a).normalized()
			_tri(a, b, c, n if n.y > 0.0 else -n, BLANKA_ROOF,
					Vector2(-1.0, -1.0), Vector2(-1.0, -1.0), Vector2(-1.0, -1.0), -1.0)
# --- Royal Route: the two Dziekankas and Krakowskie Przedmieście 21/23 -------------------------

func _find_dziekanka_row() -> void:
	# These named outlines are in the city index as well as the whole map.
	for entry: Array in [
		["nowa_dziekanka", "Nowa Dziekanka", "b1458"],
		["dziekanka", "Dziekanka", "b12660"],
		["departament_mecenatu", "Departament Mecenatu Państwa Ministerstwa Kultury i Dziedzictwa Narodowego", ""],
	]:
		var outline := _landmark(entry[1])
		if outline.size() < 3:
			continue
		var zone: Array = [outline]
		if entry[0] == "nowa_dziekanka":
			# The L-shaped LoD2 run's bounds centre falls in its open court.
			zone.append(PackedVector2Array([
				Vector2(-597.36, -1152.55), Vector2(-595.36, -1152.55),
				Vector2(-595.36, -1150.55), Vector2(-597.36, -1150.55),
			]))
		_add_site(entry[0], zone)
		if entry[2] != "":
			sites[-1]["replaces_photo_front"] = entry[2]


## Massing plans use metres along and across the street front.
func _dziekanka_plan(points: Array[Vector2]) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for point: Vector2 in points:
		ring.append(_wl(point))
	return kit_ccw(ring)


## One pitched face. Each plan point carries its height relative to the street.
func _dziekanka_roof_face(points: Array[Vector2], heights: Array[float], colour: Color,
		outward := Vector3.UP) -> void:
	var vertices := PackedVector3Array()
	for i in points.size():
		var p := _wl(points[i])
		vertices.append(Vector3(p.x, _g + heights[i], p.y))
	var normal := (vertices[1] - vertices[0]).cross(vertices[2] - vertices[0]).normalized()
	if normal.dot(outward) < 0.0:
		normal = -normal
	if vertices.size() == 4:
		_quad(vertices[0], vertices[1], vertices[2], vertices[3], normal, colour)
	else:
		var no_uv := Vector2(-1, -1)
		_tri(vertices[0], vertices[1], vertices[2], normal, colour, no_uv, no_uv, no_uv, -1.0)


func _build_nowa_dziekanka(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(Vector2(-628.1, -1175.9), Vector2(-608.6, -1128.6))
	var street := _w(28.0, 0.0)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var base := minf(_g, _ground_under(outline)) - 1.0
	var wall := Color("#d8cdb6")
	var metal := Color("#717970")
	var membrane := Color("#535964")
	var north_street := Vector2(0.0, 0.0)
	var north_court := Vector2(0.68, -14.76)
	var south_street := Vector2(58.25, 0.11)
	var south_court := Vector2(58.77, -14.70)
	var ridge_north := Vector2(7.7, -7.4)
	var ridge_south := Vector2(50.8, -7.35)
	var eave := 16.0
	var ridge := 19.9
	_prism(_dziekanka_plan([north_street, south_street, south_court, north_court]),
			base, _g + eave, wall, Color.TRANSPARENT)
	_dziekanka_roof_face([north_street, south_street, ridge_south, ridge_north], [eave, eave, ridge, ridge], metal)
	_dziekanka_roof_face([north_court, ridge_north, ridge_south, south_court], [eave, ridge, ridge, eave], metal)
	_dziekanka_roof_face([north_street, ridge_north, north_court], [eave, ridge, eave], metal)
	_dziekanka_roof_face([south_street, south_court, ridge_south], [eave, eave, ridge], metal)

	var wing := _dziekanka_plan([
		Vector2(38.26, -14.71), Vector2(47.45, -14.71), Vector2(47.89, -28.28),
		Vector2(45.52, -28.29), Vector2(46.09, -43.84), Vector2(60.21, -43.21), south_court,
	])
	var wing_wall := Color("#ded7c8")
	_prism(wing, base, _g + 15.55, wing_wall, membrane)
	_parapet(wing, _g + 15.55, 0.45, wing_wall)
	var spur := _dziekanka_plan([
		Vector2(1.62, -14.74), Vector2(1.8, -19.05), Vector2(10.51, -18.92), Vector2(10.31, -14.75),
	])
	_prism(spur, base, _g + 13.6, wall, membrane)
	# The five low street-slope vents and the pale stacks on the court slope.
	for u: float in [11.2, 21.0, 30.8, 40.5, 49.6]:
		kit_chimney(u, -2.8, _g + 17.32, 0.38, metal.darkened(0.23), 0.45)
	for u: float in [15.4, 37.4]:
		kit_chimney(u, -9.1, _g + 18.77, 0.78, wall, 0.85)
	for at: Vector2 in [Vector2(51.7, -21.0), Vector2(54.8, -35.3), Vector2(54.8, -38.4)]:
		kit_chimney(at.x, at.y, _g + 15.43, 0.78, wing_wall, 0.86)
	_nowa_dziekanka_fronts(north_street, south_street, north_court, wall, wing_wall)
	_collide(outline)


func _build_dziekanka(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(Vector2(-595.4, -1115.4), Vector2(-581.3, -1084.6))
	var street := _w(15.0, 0.0)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var base := minf(_g, _ground_under(outline)) - 1.0
	var wall := Color("#d49a80")
	var clay := Color("#b95c40")
	var wing_clay := Color("#b46149")
	var main := _rect(16.85, -5.5, 16.85, 5.5)
	_prism(main, base, _g + 17.1, wall, Color.TRANSPARENT)
	_gable(0.0, 33.7, -5.5, 5.5, _g + 17.1, 4.8, wall, clay)

	var north_street := Vector2(-10.06, 0.12)
	var north_garden := Vector2(-7.0, -33.23)
	var east_end := Vector2(23.27, -31.36)
	var court_east_end := Vector2(20.5, -23.7)
	var court_elbow := Vector2(0.8, -24.0)
	var north_ridge_start := Vector2(-5.0, -5.2)
	var ridge_elbow := Vector2(-3.2, -28.8)
	var east_ridge_end := Vector2(19.4, -27.85)
	var eave := 9.2
	var ridge := 13.7
	var nose := Vector2(-5.2, 0.062)
	var nose_corner := Vector2(-5.22, 1.15)
	var nose_end := Vector2(-3.9, 0.85)
	var wings := _dziekanka_plan([
		north_street, nose, nose_corner, nose_end, Vector2.ZERO, Vector2(0.0, -11.0),
		court_elbow, court_east_end, east_end, north_garden,
	])
	_prism(wings, base, _g + eave, wall.darkened(0.04), Color.TRANSPARENT)
	_cap(_dziekanka_plan([nose, nose_corner, nose_end, Vector2.ZERO]), _g + eave, wing_clay)
	_dziekanka_roof_face([north_street, north_garden, ridge_elbow, north_ridge_start], [eave, eave, ridge, ridge], wing_clay)
	_dziekanka_roof_face([Vector2.ZERO, north_ridge_start, ridge_elbow, court_elbow], [eave, ridge, ridge, eave], wing_clay)
	_dziekanka_roof_face([north_street, north_ridge_start, Vector2.ZERO], [eave, ridge, eave], wing_clay)
	_dziekanka_roof_face([north_garden, east_end, east_ridge_end, ridge_elbow], [eave, eave, ridge, ridge], wing_clay)
	_dziekanka_roof_face([court_elbow, ridge_elbow, east_ridge_end, court_east_end], [eave, ridge, ridge, eave], wing_clay)
	_dziekanka_roof_face([court_east_end, east_ridge_end, east_end], [eave, ridge, eave], wing_clay)

	# The south roof is a single slope across the narrow, diagonal closing range.
	var south_bend := Vector2(25.74, -14.17)
	var south_wall := Vector2(27.58, -11.0)
	var court_south := Vector2(22.5, -11.0)
	var south := _dziekanka_plan([east_end, south_bend, south_wall, court_south, court_east_end])
	_prism(south, base, _g + eave, wall.darkened(0.04), Color.TRANSPARENT)
	_dziekanka_roof_face([east_end, south_bend, south_wall, court_south], [eave, eave, eave, 10.7], wing_clay)
	_dziekanka_roof_face([east_end, court_south, court_east_end], [eave, 10.7, eave], wing_clay)
	var a := _wl(court_south)
	var b := _wl(court_east_end)
	var no_uv := Vector2(-1, -1)
	var inside := Vector3(-_a.x, 0.0, -_a.y)
	_tri(Vector3(a.x, _g + eave, a.y), Vector3(b.x, _g + eave, b.y),
			Vector3(a.x, _g + 10.7, a.y), inside, wall, no_uv, no_uv, no_uv, 10.7)
	for u: float in [1.7, 8.1, 11.0, 19.0, 24.1, 31.9]:
		kit_chimney(u, -5.35, _g + 21.21, 1.62, Color("#e4d6c1"), 0.83)
	for at: Vector2 in [Vector2(-4.4, -10.8), Vector2(-3.8, -23.3), Vector2(3.5, -28.45),
			Vector2(10.5, -28.15), Vector2(16.1, -27.95)]:
		kit_chimney(at.x, at.y, _g + 13.19, 1.06, Color("#dec9af"), 0.70)
	for u: float in [9.5, 17.5, 26.3]:
		kit_chimney(u, -2.5, _g + 19.0, 0.49, clay.darkened(0.28), 0.45)
	_collide(_dziekanka_plan([Vector2(0.0, -11.0), court_elbow, court_east_end, court_south]))
	_dziekanka_fronts(north_street, nose, nose_end, court_elbow, court_east_end, court_south, wall)
	_collide(outline)


func _build_departament_mecenatu(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(Vector2(-667.5, -1048.7), Vector2(-710.4, -1035.0))
	var street := _w(22.0, 0.0)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE
	var wall := Color("#cfaa89")
	var clay := Color("#b75b44")
	var corner := Vector2.ZERO
	var west_street := Vector2(45.03, 0.0)
	var west_court := Vector2(45.08, -14.26)
	var court_elbow := Vector2(10.42, -13.89)
	var party_court := Vector2(10.07, -21.35)
	var party_street := Vector2(-1.03, -21.11)
	var ridge_west := Vector2(45.05, -7.13)
	var ridge_elbow := Vector2(5.35, -7.0)
	var ridge_party := Vector2(4.52, -21.23)
	var eave := 17.1
	var ridge := 20.6
	var shell := _dziekanka_plan([corner, west_street, west_court, court_elbow, party_court, party_street])
	_prism(shell, minf(_g, _ground_under(outline)) - 1.0, _g + eave, wall, Color.TRANSPARENT)
	_dziekanka_roof_face([corner, west_street, ridge_west, ridge_elbow], [eave, eave, ridge, ridge], clay)
	_dziekanka_roof_face([west_court, court_elbow, ridge_elbow, ridge_west], [eave, eave, ridge, ridge], clay)
	_dziekanka_roof_face([corner, ridge_elbow, ridge_party, party_street], [eave, ridge, ridge, eave], clay)
	_dziekanka_roof_face([court_elbow, party_court, ridge_party, ridge_elbow], [eave, eave, ridge, ridge], clay)
	_dziekanka_roof_face([west_street, west_court, ridge_west], [eave, eave, ridge], wall, Vector3(_a.x, 0.0, _a.y))
	_dziekanka_roof_face([party_street, ridge_party, party_court], [eave, ridge, eave], wall, Vector3(-_b.x, 0.0, -_b.y))
	_mecenat_roof_glass(corner, west_street, ridge_elbow, ridge_west, [0.13, 0.21, 0.29, 0.37, 0.45, 0.53, 0.61, 0.69, 0.77, 0.86, 0.94])
	_mecenat_roof_glass(court_elbow, west_court, ridge_elbow, ridge_west, [0.10, 0.20, 0.30, 0.40, 0.50, 0.61, 0.72, 0.90])
	_mecenat_roof_glass(corner, party_street, ridge_elbow, ridge_party, [0.26, 0.41, 0.53, 0.65, 0.78, 0.90])
	_mecenat_roof_glass(court_elbow, party_court, ridge_elbow, ridge_party, [0.75])
	for u: float in [7.0, 24.7, 43.4]:
		kit_chimney(u, -7.1, _g + 20.20, 1.12, clay.darkened(0.22), 0.78)
	_mecenat_fronts(west_street, west_court, court_elbow, party_court, party_street, wall)
	_collide(outline)


## Lime plaster, salmon infill and ivory sashes on the dormitory.
func _nowa_dziekanka_fronts(north: Vector2, south: Vector2, rear: Vector2, wall: Color, wing_wall: Color) -> void:
	var street_n := _wl(north)
	var street_s := _wl(south)
	var rear_n := _wl(rear)
	var main_court := _w(37.95, -14.73)
	var step_outer := _w(47.45, -14.71)
	var step_inner := _w(47.89, -28.28)
	var inner_taper := _w(45.52, -28.29)
	var wing_end := _w(46.09, -43.84)
	var wing_s := _w(60.21, -43.21)
	var accent := Color("#ba7775")
	var frame := Color("#f6efe0")
	var glass := Color("#5c6266")
	var stair := Color("#c7b5a2")
	var width := kit_front(street_n, street_s)
	kit_night("flats_warm", 16.0)
	kit_flat(6.2)
	var bays := kit_rhythm(0.75, width - 0.75, [1.7, 1, 1, 1, 1, 1, 1, 1.25, 1, 1, 1, 1, 1, 1, 1.7])
	var passage := bays[7]
	for span: Vector2 in [Vector2(0.13, passage - 1.84), Vector2(passage + 1.84, width - 0.13)]:
		_kquad(span.x, span.y, _g + 0.18, _g + 2.15, 0.028, wall.darkened(0.25))
		kit_shade(span.x, span.y, _g + 2.35, 0.16, wall)
	for i in bays.size():
		var u := bays[i]
		var end_bay := i == 0 or i == bays.size() - 1
		var panel := 2.61 if end_bay else 1.46
		kit_lesenes(u - panel, u + panel, _g + 12.32, _g + 14.63, 1, accent, 2.0 * panel)
		if not end_bay:
			kit_casement(u, _g + 12.74, 1.26, 0.77, frame, glass, Bars.MULLION, false)
		kit_casement(u, _g + 6.21, 2.83, 1.21 if end_bay else 0.68, frame, glass,
				Bars.THIRDS if end_bay else Bars.CROSS)
		if i == 7:
			kit_gateway(u, _g + 0.08, 3.35, 1.49, accent.darkened(0.20), false)
			kit_crown_band(_g + 2.65, _g + 3.07, Color("#996542"), u - 1.36, u + 1.36)
			continue
		kit_lesenes(u - panel, u + panel, _g + 2.44, _g + 4.72, 1, accent, 2.0 * panel)
		if not end_bay:
			kit_casement(u, _g + 2.78, 1.39, 0.60, frame, glass, Bars.NONE, false)
			for offset: float in [-0.27, 0.0, 0.27]:
				_kquad(u + offset - 0.036, u + offset + 0.036, _g + 2.81, _g + 4.10, 0.145, Color("#50443f"))
	for h: float in [4.94, 11.62, 15.47]:
		kit_shade(0.15, width - 0.15, _g + h, 0.19, wall)
	for i in range(1, bays.size()):
		var seam := (bays[i - 1] + bays[i]) * 0.5
		kit_lesenes(seam - 0.11, seam + 0.11, _g + 5.10, _g + 11.32, 1, wall.darkened(0.17), 0.22)
	kit_ledge(0.03, width - 0.04, _g + 15.53, 0.29, wall.lightened(0.11), 0.18)

	width = kit_front(rear_n, street_n)
	kit_night("flats_warm", 16.0)
	kit_flat(5.0)
	bays = kit_rhythm(0.62, width - 0.62, [1.2, 1, 1, 1.2])
	kit_casements(bays, [_g + 2.83, _g + 6.19, _g + 12.74], 1.64, 0.65, frame, glass, Bars.MULLION, false)
	kit_panes([bays[0], bays[1]], [_g + 0.72], 0.84, 0.64, glass, 0.060, false)
	kit_shade(0.17, width - 0.17, _g + 15.47, 0.20, wall)

	width = kit_front(main_court, rear_n)
	kit_night("flats_warm", 16.0)
	kit_flat(6.2)
	kit_panes(_spread(1.7, width - 1.7, 9), [_g + 3.0, _g + 6.25, _g + 12.75], 1.17, 1.57, glass)
	width = kit_front(step_inner, step_outer)
	kit_night("glass_lantern")
	kit_stair_strip(width - 1.85, _g + 2.8, _g + 12.7, 0.52, frame, stair, 3.30)
	kit_night("flats_warm", 15.55)
	kit_flat(5.0)
	kit_panes(_spread(1.2, width - 3.1, 3), [_g + 3.0, _g + 7.1, _g + 11.4], 1.15, 1.56, glass)
	width = kit_front(wing_end, inner_taper)
	kit_night("flats_warm", 15.55)
	kit_flat(5.0)
	kit_panes(_spread(1.0, width - 1.0, 4), [_g + 3.0, _g + 7.1, _g + 11.4], 1.15, 1.56, glass)
	width = kit_front(wing_s, wing_end)
	kit_night("flats_warm", 15.55)
	kit_flat(5.0)
	bays = kit_rhythm(0.65, width - 0.65, [1, 1.15, 1])
	kit_casements(bays, [_g + 3.22, _g + 7.35, _g + 11.48], 1.69, 0.76, frame, glass, Bars.MULLION, false)
	kit_lesenes(0.07, width - 0.07, _g + 0.21, _g + 2.80, 1, accent.darkened(0.1), width - 0.14)
	kit_shade(0.08, width - 0.08, _g + 15.26, 0.22, wing_wall)


## The old inn keeps the big carriage arch and the smaller doorway inside its silhouette.
func _dziekanka_fronts(north: Vector2, nose: Vector2, nose_end: Vector2,
		court_elbow: Vector2, court_east_end: Vector2, court_south: Vector2, wall: Color) -> void:
	var west_n := _w(0.0, 0.0)
	var west_s := _w(33.7, 0.0)
	var east_n := _w(0.0, -11.0)
	var east_s := _w(33.7, -11.0)
	var link_n := _wl(north)
	var link_nose := _wl(nose)
	var link_tip_end := _wl(nose_end)
	var inner_n := _wl(court_elbow)
	var inner_e := _wl(court_east_end)
	var inner_s := _wl(court_south)
	var garden_n := _w(-7.0, -33.23)
	var garden_s := _w(23.27, -31.36)
	var accent := Color("#a36453")
	var frame := Color("#f2eadc")
	var glass := Color("#625859")
	var width := kit_front(west_n, west_s)
	kit_night("flats_warm", 17.1)
	kit_flat(5.5)
	var bays := kit_rhythm(0.66, width - 0.66, [1, 1, 1, 1, 1, 1, 1.15, 1, 1, 1, 1])
	kit_casements(bays, [_g + 14.02], 1.67, 0.54, frame, glass, Bars.TEE)
	bays = kit_rhythm(0.66, width - 0.66, [1, 1, 1, 1, -2.35, 1, 1, 1, 1])
	kit_casements(bays, [_g + 1.24, _g + 5.51, _g + 9.74], 2.08, 0.62, frame, glass, Bars.CROSS)
	var gate := width * 0.5
	kit_gateway(gate, _g + 0.03, 7.70, 3.43, accent)
	_arch_panel(_w(gate - 0.28, 0.0), _a, _b, 2.99, _g + 0.035, _g + 7.56,
			Color("#936257"), 0.081, M_STONE)
	kit_face(0.082)
	kit_gateway(gate, _g + 0.09, 3.30, 1.48, accent.lightened(0.31))
	kit_crown_band(_g + 2.67, _g + 3.34, Color("#a27655"), gate - 1.09, gate + 1.09)
	kit_face(0.0)
	for h: float in [4.31, 8.59]:
		kit_shade(0.13, gate - 3.85, _g + h, 0.15, wall)
		kit_shade(gate + 3.85, width - 0.13, _g + h, 0.15, wall)
	for h: float in [12.76, 16.67]:
		kit_shade(0.13, width - 0.13, _g + h, 0.17, wall)
	kit_ledge(0.06, width - 0.06, _g + 16.75, 0.25, wall.lightened(0.09), 0.15)

	# The low nose has two frontage planes around its short projecting step.
	width = kit_front(link_n, link_nose)
	kit_night("flats_warm", 9.2)
	kit_flat(4.0)
	kit_casements(kit_rhythm(0.30, width - 0.30, [1, 1.15]), [_g + 1.72, _g + 5.42],
			1.55, 0.48, frame, glass, Bars.MULLION)
	width = kit_front(link_tip_end, west_n)
	kit_night("flats_warm", 9.2)
	kit_flat(4.0)
	kit_casements(kit_rhythm(0.23, width - 0.23, [1]), [_g + 1.72, _g + 5.42],
			1.53, 0.55, frame, glass, Bars.MULLION)
	width = kit_front(west_s, east_s)
	kit_night("flats_warm", 17.1)
	kit_flat(5.5)
	bays = kit_rhythm(0.85, width - 0.85, [1, 1])
	kit_casements(bays, [_g + 6.05, _g + 10.12], 1.78, 0.56, frame, glass, Bars.MULLION)
	kit_panes([width * 0.5], [_g + 17.92], 0.8, 1.05, glass)
	width = kit_front(inner_s, east_n)
	kit_night("flats_warm", 17.1)
	kit_flat(5.5)
	kit_panes(_spread(0.8, width - 0.8, 7), [_g + 1.64, _g + 5.58, _g + 9.65, _g + 13.96], 1.05, 1.79, glass)
	width = kit_front(east_n, inner_n)
	kit_night("glass_lantern")
	kit_stair_strip(width - 2.35, _g + 1.92, _g + 8.55, 0.53, frame, Color("#c7b5a2"), 2.25)
	kit_night("flats_warm", 9.2)
	kit_flat(4.0)
	kit_panes(_spread(0.85, width - 3.50, 3), [_g + 1.72, _g + 5.21], 1.05, 1.47, glass)
	width = kit_front(inner_n, inner_e)
	kit_night("flats_warm", 9.2)
	kit_flat(4.0)
	kit_panes(_spread(1.0, width - 1.0, 6), [_g + 1.65, _g + 5.16], 0.99, 1.50, glass)
	width = kit_front(garden_s, garden_n)
	kit_night("flats_warm", 9.2)
	kit_flat(4.0)
	kit_panes(_spread(1.2, width - 1.2, 8), [_g + 1.65, _g + 5.12], 1.02, 1.56, glass)


## The standing-seam slopes have flush rectangular lights. Interpolate from eave to ridge
## so the lights stay parallel to the seams across the skewed plan.
func _mecenat_roof_glass(e0: Vector2, e1: Vector2, r0: Vector2, r1: Vector2, positions: Array) -> void:
	var half := 0.58 / e0.distance_to(e1)
	for t: float in positions:
		var e_left := e0.lerp(e1, t - half)
		var e_right := e0.lerp(e1, t + half)
		var r_left := r0.lerp(r1, t - half)
		var r_right := r0.lerp(r1, t + half)
		_dziekanka_roof_face([e_left.lerp(r_left, 0.28), e_right.lerp(r_right, 0.28),
				e_right.lerp(r_right, 0.57), e_left.lerp(r_left, 0.57)],
				[18.13, 18.13, 19.15, 19.15], Color("#687784"))


func _mecenat_fronts(west: Vector2, back: Vector2, elbow: Vector2, court_end: Vector2, street_end: Vector2, wall: Color) -> void:
	var street_corner := _o
	var street_w := _wl(west)
	var court_w := _wl(back)
	var court_e := _wl(elbow)
	var court_s := _wl(court_end)
	var street_s := _wl(street_end)
	var stone := Color("#87847d")
	var frame := Color("#f2eadb")
	var glass := Color("#555c62")
	var width := kit_front(street_corner, street_w)
	kit_night("public_dark")
	var bays := kit_rhythm(0.61, width - 0.61, [1, 1, 1, -0.2, 1, 1, 1, 1, 1, 1, 1, -0.2, 1, 1, 1])
	_kquad(0.045, width - 0.045, _g - 0.24, _g + 5.72, 0.027, stone)
	for i in bays.size():
		var u := bays[i]
		kit_casement(u, _g + 12.80, 2.20, 0.63, frame, glass, Bars.CROSS)
		if i in [0, 2, 3, 6, 9, 10, 12]:
			kit_tenement_window(u, _g + 7.26, 3.12, 0.63, frame, wall.darkened(0.16), Head.LINTEL, glass)
		else:
			kit_casement(u, _g + 7.26, 3.12, 0.63, frame, glass, Bars.CROSS)
	kit_face(0.055)
	for i in bays.size():
		if i == 1 or i == 11:
			kit_gateway(bays[i], _g + 0.10, 2.77, 0.88, stone.lightened(0.18))
		else:
			var at := _w(bays[i], 0.0)
			_arch_panel(at, _a, _b, 0.77, _g + 1.46, _g + 3.44, stone.lightened(0.18), 0.062, M_STONE)
			var rank := 0.17 if i == 3 or i == 8 else 0.78
			_arch_panel(at, _a, _b, 0.62, _g + 1.59, _g + 3.40, glass, 0.090, pack_pane(1, rank, 0.7))
	kit_face(0.0)
	for h: float in [5.91, 11.62, 16.55]:
		kit_shade(0.13, width - 0.13, _g + h, 0.19, wall)
	kit_ledge(0.05, width - 0.05, _g + 16.71, 0.30, stone.lightened(0.26), 0.19)

	width = kit_front(street_s, street_corner)
	kit_night("public_dark")
	bays = kit_rhythm(0.48, width - 0.48, [1.05, 1, 1, 1, 1, 1, 1.05])
	_kquad(0.045, width - 0.045, _g - 0.24, _g + 5.72, 0.027, stone)
	kit_casements(bays, [_g + 7.26], 3.12, 0.68, frame, glass, Bars.CROSS)
	kit_casements(bays, [_g + 12.80], 2.20, 0.66, frame, glass, Bars.CROSS)
	kit_face(0.055)
	var door := bays[5]
	kit_night("industrial")
	for i in bays.size():
		if i == 5:
			continue
		kit_shopfront(bays[i], _g + 0.17, _g + 3.88, 0.98, frame.darkened(0.29), glass, stone.darkened(0.10))
	kit_gateway(door, _g + 0.12, 3.62, 0.96, stone.lightened(0.20))
	kit_lobby(door - 0.78, door + 0.78, 3.55, Color("#958677"), true)
	_kquad(door - 1.79, door + 1.79, _g + 5.08, _g + 5.69, 0.10, stone.darkened(0.47))
	_mecenat_cinema_letters(door)
	kit_face(0.0)
	for h: float in [5.91, 11.62, 16.55]:
		kit_shade(0.13, width - 0.13, _g + h, 0.19, wall)
	kit_ledge(0.05, width - 0.05, _g + 16.71, 0.30, stone.lightened(0.26), 0.19)

	width = kit_front(street_w, court_w)
	kit_night("public_dark")
	bays = kit_rhythm(0.60, width - 0.60, [-2.2, 1, 1])
	kit_casements(bays, [_g + 7.14, _g + 12.78], 2.29, 0.62, frame, glass, Bars.MULLION)
	for edge: Array in [[court_w, court_e], [court_e, court_s]]:
		width = kit_front(edge[0], edge[1])
		kit_night("public_dark")
		var columns := _spread(1.05, width - 1.05, maxi(2, roundi(width / 3.25)))
		kit_panes(columns, [_g + 1.64], 1.11, 2.27, glass, 0.05, false)
		kit_panes(columns, [_g + 7.28, _g + 12.79], 1.11, 2.27, glass)


## The cinema fascia uses the existing pixel font and the landmark's shared lamp material.
func _mecenat_cinema_letters(centre: float) -> void:
	var word := "KINO KULTURA"
	var pitch := 0.051
	var left := centre - float(PixelFont.width(word)) * pitch * 0.5
	for ch: String in word:
		var pixels := PixelFont.pixels(ch)
		for p: Vector2i in pixels:
			if p - Vector2i(1, 0) in pixels:
				continue
			var end := p + Vector2i(1, 0)
			while end in pixels:
				end.x += 1
			var y := _g + 5.20 + float(PixelFont.BODY + 6 - p.y) * pitch
			_kquad(left + p.x * pitch, left + end.x * pitch, y, y + pitch, 0.15, Color("#eadcc4"), M_LAMP)
		left += float(PixelFont.char_width(ch) + PixelFont.GAP) * pitch
# --- Krakowskie Przedmieście 32 and 7 (docs/landmarks/specs, row 66) ----------------------------

const TYSZKIEWICZ_WALL := Color("#d2c0a7")
const TYSZKIEWICZ_ACCENT := Color("#92806b")
const TYSZKIEWICZ_FRAME := Color("#f4f1e7")
const TYSZKIEWICZ_GLASS := Color("#687985")
const TYSZKIEWICZ_TILE := Color("#ad614b")  # Terracotta on the 3D top view, alongside Uruski's copper.
const TYSZKIEWICZ_NORTHWEST := Vector2(-511.2, -746.3)
const TYSZKIEWICZ_STREET := Vector2(0.40136, 0.91592)
const GRODZICKI_WALL := Color("#ba9d86")
const GRODZICKI_ACCENT := Color("#786457")
const GRODZICKI_FRAME := Color("#ece8df")
const GRODZICKI_GLASS := Color("#667782")
const GRODZICKI_ROOF := Color("#555966")  # Blue-grey hips in the top view.
const GRODZICKI_COURT_ROOF := Color("#60636d")


func _find_royal_route_houses() -> void:
	var palace := _landmark("Pałac Tyszkiewiczów-Potockich")
	if palace.size() >= 3:
		_add_site("tyszkiewicz_potocki", [palace])
		_tyszkiewicz_lod2_cut()
	var house := _landmark("Kamienica Grodzickiego")
	if house.size() >= 3:
		_add_site("grodzicki", [house])
		sites[-1]["replaces_photo_front"] = "b7088"


## GUGiK groups the palace, archive and Uruski in one LoD2 run. Lower the palace under the
## ground without taking the rest of the run. Keep the lower part of the shared court wall
## where its long source triangles continue past the seam into the archive.
func _tyszkiewicz_lod2_cut() -> void:
	var court := Vector2(TYSZKIEWICZ_STREET.y, -TYSZKIEWICZ_STREET.x)
	var below_palace := PackedVector2Array()
	# The survey mesh and OSM party walls differ by up to 1.7 m at the Uruski join.
	for point: Vector2 in [
		Vector2(-0.3, -0.5), Vector2(59.95, -0.5), Vector2(59.95, 7.73), Vector2(55.72, 7.73),
		Vector2(55.84, 15.2), Vector2(35.4, 15.2), Vector2(35.4, 17.8), Vector2(23.9, 17.8),
		Vector2(23.9, 15.2), Vector2(10.6, 15.2), Vector2(10.6, 25.42), Vector2(-0.3, 25.42),
	]:
		below_palace.append(TYSZKIEWICZ_NORTHWEST + TYSZKIEWICZ_STREET * point.x + court * point.y)
	var shared_wall := PackedVector2Array()
	for point: Vector2 in [Vector2(10.6, 15.2), Vector2(11.15, 15.2), Vector2(11.15, 25.42), Vector2(10.6, 25.42)]:
		shared_wall.append(TYSZKIEWICZ_NORTHWEST + TYSZKIEWICZ_STREET * point.x + court * point.y)
	var base := TYSZKIEWICZ_NORTHWEST + court * 24.85
	lod2_tops.append([below_palace, -2.0, base])
	lod2_tops.append([shared_wall, 11.4, base])


## Two hips share the palace's L-shaped plan. The court gable joins the long roof at its ridge.
func _build_tyszkiewicz_potocki(site: Dictionary) -> void:
	_o = TYSZKIEWICZ_NORTHWEST
	_a = TYSZKIEWICZ_STREET
	_b = Vector2(_a.y, -_a.x)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 13.2
	var perimeter := PackedVector2Array([
		Vector2(0, 0), Vector2(58.3, 0), Vector2(58.3, 7.75), Vector2(56.1, 7.75),
		Vector2(56.1, 11.49), Vector2(53.5, 11.49), Vector2(53.5, 14.65), Vector2(35.0, 14.65),
		Vector2(35.0, 17.05), Vector2(24.35, 17.05), Vector2(24.35, 14.65), Vector2(10.9, 14.65),
		Vector2(10.9, 25.22), Vector2(0, 25.22),
	])
	var ring := PackedVector2Array()
	for point in perimeter:
		ring.append(_wl(point))
	for i in ring.size():
		_flood = false
		if i == 0 or i == ring.size() - 1:
			kit_flood(FLOOD_CREAM)
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, _g - 0.55, eave, _out(ring, a, b), TYSZKIEWICZ_WALL)
	_flood = false
	_collide(kit_ccw(site["zone"][0]))

	# Eaves first, followed by the ridge junctions. Each face uses the matching perimeter edges,
	# including the party-wall steps at the south end.
	var points := PackedVector3Array()
	for point in perimeter:
		points.append(Vector3(point.x, 0, point.y))
	points.append_array(PackedVector3Array([
		Vector3(5.25, 4.4, 7.325), Vector3(29.675, 4.4, 7.325), Vector3(51.0, 4.4, 7.325),
		Vector3(5.25, 4.4, 19.85), Vector3(29.675, 2.0, 17.05),
	]))
	for face: Array in [
		[0, 1, 16, 14], [1, 2, 3, 4, 5, 6, 16], [6, 7, 15, 16],
		[7, 8, 18, 15], [9, 10, 15, 18], [10, 11, 14, 15],
		[11, 12, 17, 14], [12, 13, 17], [13, 0, 14, 17],
	]:
		var plan := PackedVector2Array()
		var vertices := PackedVector3Array()
		for i: int in face:
			var point := points[i]
			plan.append(Vector2(point.x, point.z))
			var world := _w(point.x, point.z)
			vertices.append(Vector3(world.x, eave + point.y, world.y))
		var triangles := Geometry2D.triangulate_polygon(plan)
		for i in range(0, triangles.size(), 3):
			var a := vertices[triangles[i]]
			var b := vertices[triangles[i + 1]]
			var c := vertices[triangles[i + 2]]
			var normal := (b - a).cross(c - a).normalized()
			_tri(a, b, c, normal if normal.y >= 0.0 else -normal, TYSZKIEWICZ_TILE,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)

	var north := _w(24.35, 17.05)
	var south := _w(35.0, 17.05)
	var peak := _w(29.675, 17.05)
	_tri(Vector3(north.x, eave, north.y), Vector3(south.x, eave, south.y),
			Vector3(peak.x, eave + 2.0, peak.y), Vector3(_b.x, 0, _b.y), TYSZKIEWICZ_WALL,
			Vector2(0, 13.2), Vector2(10.65, 13.2), Vector2(5.325, 15.2), 15.2)
	# The two raised attic walls are visible against the roof.
	_lbox(29.15, 0.22, 8.55, 0.22, eave, eave + 0.86, TYSZKIEWICZ_WALL)
	_lbox(0.22, 12.35, 0.22, 4.85, eave, eave + 0.86, TYSZKIEWICZ_WALL)
	for stack: Vector3 in [
		Vector3(7.5, 6.8, 17.0), Vector3(16.5, 9.6, 15.95), Vector3(21.5, 6.3, 16.7),
		Vector3(33.0, 8.9, 16.35), Vector3(40.3, 10.2, 15.7), Vector3(47.0, 6.8, 17.0),
		Vector3(51.6, 8.6, 16.0), Vector3(5.2, 18.7, 17.0),
	]:
		kit_chimney(stack.x, stack.y, _g + stack.z, 1.15, TYSZKIEWICZ_WALL.lightened(0.16), 0.82)
	_tyszkiewicz_facades(ring)


## The clear street pitch hides the attic. Its two dormer groups face the courtyard.
func _build_grodzicki(site: Dictionary) -> void:
	_o = Vector2(-523.8, -699.6)
	_a = Vector2(17.5, 48.9).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 14.5
	var hip := PackedVector2Array([_w(0, 0), _w(51.94, 0), _w(50.68, 15.3), _w(-1.44, 15.3)])
	var walls := PackedVector2Array([hip[0], hip[1], hip[2], _w(32.7, 15.3),
		_w(32.7, 17.0), _w(19.85, 17.0), _w(19.85, 15.3), hip[3]])
	_prism(kit_ccw(walls), _g - 0.55, eave, GRODZICKI_WALL, Color.TRANSPARENT)
	_collide(kit_ccw(site["zone"][0]))

	var ridge := PackedVector2Array([_w(6.3, 7.47), _w(45.8, 7.47), _w(45.8, 7.77), _w(6.3, 7.77)])
	_frustum(hip, eave, ridge, _g + 18.0, GRODZICKI_ROOF, GRODZICKI_ROOF)

	# The pale edge above the east slope and around its splayed north end.
	var rim := PackedVector2Array([hip[3], hip[0], hip[1], _w(51.9, 0.36), _w(0.34, 0.36), _w(-1.08, 15.3)])
	_prism(kit_ccw(rim), eave, _g + 15.0, GRODZICKI_WALL, GRODZICKI_WALL.lightened(0.16))

	var centre := _rect(26.275, 13.95, 6.425, 3.05)
	var cap := _rect(26.275, 13.6, 5.65, 2.05)
	_prism(kit_ccw(centre), eave, _g + 16.0, GRODZICKI_WALL, Color.TRANSPARENT)
	_frustum(centre, _g + 16.0, cap, _g + 16.9, GRODZICKI_COURT_ROOF, GRODZICKI_COURT_ROOF)

	# Grey shed roofs run back into the main pitch.
	var dormers := [6.5, 9.15, 11.8, 14.45, 17.1, 35.4, 38.0, 40.6, 43.2, 45.8]
	for u: float in dormers:
		var north_front := _w(u - 0.77, 15.03)
		var south_front := _w(u + 0.77, 15.03)
		var north_back := _w(u - 0.77, 10.25)
		var south_back := _w(u + 0.77, 10.25)
		var a := Vector3(north_front.x, _g + 16.06, north_front.y)
		var b := Vector3(south_front.x, _g + 16.06, south_front.y)
		var c := Vector3(south_back.x, _g + 16.79, south_back.y)
		var d := Vector3(north_back.x, _g + 16.79, north_back.y)
		var normal := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, normal if normal.y > 0.0 else -normal, GRODZICKI_COURT_ROOF)
		_wall(north_front, south_front, eave, a.y, _b, GRODZICKI_COURT_ROOF)
		var base_a := Vector3(a.x, eave, a.z)
		var base_b := Vector3(b.x, eave, b.z)
		_tri(base_a, a, d, Vector3(-_a.x, 0, -_a.y), GRODZICKI_ROOF,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_tri(base_b, b, c, Vector3(_a.x, 0, _a.y), GRODZICKI_ROOF,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for stack: Vector3 in [
		Vector3(5.2, 9.2, 16.9), Vector3(11.8, 8.3, 17.55), Vector3(20.5, 8.8, 17.25),
		Vector3(30.0, 8.7, 17.3), Vector3(37.1, 8.7, 17.3), Vector3(47.2, 8.2, 16.9),
	]:
		kit_chimney(stack.x, stack.y, _g + stack.z, 1.05, GRODZICKI_ROOF.lightened(0.31), 0.72)
	kit_front(_w(0.0, 15.03), _w(51.94, 15.03))
	kit_night("flats_warm")
	kit_casements(dormers, [_g + 14.88], 0.90, 0.43, GRODZICKI_FRAME, GRODZICKI_GLASS, Bars.MULLION, false)
	_grodzicki_facades(hip, walls)


## Krakowskie's nineteen bays and the five-axis Wizytek return share the rusticated base.
func _tyszkiewicz_facades(ring: PackedVector2Array) -> void:
	var g := _g
	var street := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("public_dark")
	kit_flood(FLOOD_CREAM)
	var bays := kit_rhythm(0.85, street - 0.85,
			[0.9, 1, 1, 1, 1, 1, 1, 1, 1.08, 1.12, 1.08, 1, 1, 1, 1, 1, 1, 1, 0.9])
	var middle: float = bays[9]
	var stone := TYSZKIEWICZ_ACCENT.lightened(0.21)
	kit_ledge(0.03, street - 0.03, g + 0.24, 0.41, TYSZKIEWICZ_ACCENT, 0.13)
	kit_joints(0.15, middle - 1.4, g + 0.72, g + 4.75, street, 0.54, TYSZKIEWICZ_WALL)
	kit_joints(middle + 1.4, street - 0.15, g + 0.72, g + 4.75, street, 0.54, TYSZKIEWICZ_WALL)
	kit_ledge(0.08, street - 0.08, g + 4.71, 0.18, stone, 0.19)
	kit_shade(0.1, street - 0.1, g + 4.69, 0.15, TYSZKIEWICZ_WALL)
	kit_cornice(0.52, street - 0.52, g + 12.99, stone, 0.22, 0.37)
	kit_shade(0.1, street - 0.1, g + 12.56, 0.16, TYSZKIEWICZ_WALL)
	for i in bays.size():
		var u: float = bays[i]
		if i != 9:
			kit_night("industrial")
			kit_casement(u, g + 1.29, 2.17, 0.62, TYSZKIEWICZ_FRAME, TYSZKIEWICZ_GLASS)
		kit_night("public_dark")
		var head := Head.GABLE if i in [1, 3, 5, 7, 8, 9, 10, 11, 13, 15, 17] else Head.HOOD
		kit_tenement_window(u, g + 5.37, 3.14, 0.67, TYSZKIEWICZ_FRAME, stone, head,
				TYSZKIEWICZ_GLASS, Bars.CROSS)
		kit_casement(u, g + 10.76, 1.05, 0.65, TYSZKIEWICZ_FRAME, TYSZKIEWICZ_GLASS, Bars.MULLION)
		if i > 0:
			var pier: float = (bays[i - 1] + u) * 0.5
			kit_lesenes(pier - 0.2, pier + 0.2, g + 5.0, g + 10.23, 1, stone, 0.24)

	kit_gateway(middle, g + 0.11, 3.67, 1.23, stone, false)
	_kquad(middle - 1.17, middle + 1.17, g + 0.15, g + 3.07, 0.093, TYSZKIEWICZ_ACCENT.darkened(0.52))
	for u: float in [middle - 0.57, middle + 0.57]:
		_kquad(u - 0.45, u + 0.45, g + 0.74, g + 2.79, 0.12, PAL_BRONZE)
	kit_crown_band(g + 3.15, g + 3.69, Color("#a8794f"), middle - 1.10, middle + 1.10)
	kit_balcony_run(middle - 4.65, middle + 4.65, g + 5.18, Rail.SOLID, stone, stone, 1.35)
	kit_face(1.36)
	kit_lesenes(middle - 4.45, middle + 4.45, g + 5.38, g + 6.05, 20, stone.lightened(0.18), 0.12)
	kit_face(0.0)
	kit_shade(middle - 4.63, middle + 4.63, g + 4.98, 0.26, TYSZKIEWICZ_WALL)
	for offset: float in [-3.72, -1.9, 1.9, 3.72]:
		_tyszkiewicz_atlas(middle + offset, signf(offset))
	# The Potocki cartouche rises out of the shallow street attic.
	_lbox(middle, -0.23, 1.06, 0.37, g + 14.02, g + 14.52, stone)
	var crest := _w(middle, 0.20)
	_disc(Vector3(crest.x, g + 14.61, crest.y), Vector3(_b.x, 0, _b.y), 0.57, 8, stone)
	for side: float in [-1, 1]:
		_pyramid(_rect(middle + side * 0.86, -0.18, 0.53, 0.39), g + 14.03, g + 14.65, stone)

	var width := kit_front_out(ring[-1], ring[0], _out(ring, ring[-1], ring[0]))
	kit_night("public_dark")
	bays = kit_rhythm(1.1, width - 1.1, [1.25, 0.92, 1, 0.92, 1.25])
	kit_ledge(0.08, width - 0.08, g + 0.24, 0.41, TYSZKIEWICZ_ACCENT, 0.13)
	kit_joints(0.15, width - 0.15, g + 0.72, g + 4.68, width, 0.54, TYSZKIEWICZ_WALL)
	kit_ledge(0.08, width - 0.08, g + 4.71, 0.18, stone, 0.19)
	kit_cornice(0.55, width - 0.53, g + 12.99, stone, 0.22, 0.37)
	kit_shade(0.09, width - 0.08, g + 12.56, 0.17, TYSZKIEWICZ_WALL)
	for i in bays.size():
		var u: float = bays[i]
		var outer := i == 0 or i == bays.size() - 1
		kit_night("industrial")
		kit_casement(u, g + 1.56, 2.27, 0.69, TYSZKIEWICZ_FRAME, TYSZKIEWICZ_GLASS)
		kit_night("public_dark")
		kit_tenement_window(u, g + 5.61, 3.50, 0.92 if outer else 0.77, TYSZKIEWICZ_FRAME, stone,
				Head.GABLE if outer else Head.HOOD, TYSZKIEWICZ_GLASS, Bars.CROSS)
	kit_balcony_run(bays[1] - 1.12, bays[3] + 1.12, g + 5.42, Rail.SOLID, stone, stone, 0.9,
			TYSZKIEWICZ_WALL)
	_flood = false

	for edge: int in [6, 8, 10, 11]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		if edge == 8:
			middle = width * 0.5
			kit_gateway(middle, g + 0.11, 2.5, 0.77, stone)
			kit_tenement_window(middle, g + 5.0, 3.24, 1.05, TYSZKIEWICZ_FRAME, stone,
					Head.ARCH, TYSZKIEWICZ_GLASS, Bars.GRID)
			kit_panes(_spread(0.9, width - 0.9, 3), [g + 10.68], 0.85, 1.02, TYSZKIEWICZ_GLASS)
		else:
			var court_bays := _spread(0.53, width - 0.53, 5 if edge == 6 else 4)
			kit_panes(court_bays, [g + 1.48, g + 5.53], 1.05, 2.26, TYSZKIEWICZ_GLASS)
			kit_panes(court_bays, [g + 10.58], 0.91, 1.03, TYSZKIEWICZ_GLASS)


## A sandstone atlas with bent knees, a broad shoulder and a raised arm under the slab.
func _tyszkiewicz_atlas(u: float, side: float) -> void:
	var g := _g
	var stone := TYSZKIEWICZ_WALL.lightened(0.14)
	_lbox(u, 0.54, 0.44, 0.43, g + 0.22, g + 1.75, TYSZKIEWICZ_ACCENT.lightened(0.13))
	_frustum(_rect(u, 0.76, 0.24, 0.30), g + 1.71,
			_rect(u - side * 0.14, 0.65, 0.31, 0.23), g + 3.83, stone)
	var head := _w(u - side * 0.12, 0.75)
	_prism(_circle(head, 0.20, 6), g + 3.79, g + 4.30, stone, stone)
	var elbow := _w(u + side * 0.35, 0.80)
	var hand := _w(u + side * 0.23, 0.81)
	_beam(Vector3(elbow.x, g + 3.50, elbow.y), Vector3(hand.x, g + 5.02, hand.y), 0.12, stone)
	var knee := _w(u - side * 0.12, 0.96)
	var foot := _w(u + side * 0.15, 0.84)
	_beam(Vector3(foot.x, g + 1.73, foot.y), Vector3(knee.x, g + 2.81, knee.y), 0.13, stone.darkened(0.12))


## The dark shop plinth stays below two continuous orders. The stair lights face the court.
func _grodzicki_facades(hip: PackedVector2Array, walls: PackedVector2Array) -> void:
	var g := _g
	var width := kit_front_out(hip[0], hip[1], _out(walls, hip[0], hip[1]))
	kit_night("flats_warm")
	kit_flat(6.0)
	var bays := kit_rhythm(0.57, width - 0.57,
			[0.72, 1.16, 0.72, 1, 1, 1, 1, 1, 1.08, 1.16, 1.08, 1, 1, 1, 1, 1, 0.72, 1.16, 0.72])
	var middle: float = bays[9]
	var trim := GRODZICKI_FRAME.lerp(GRODZICKI_ACCENT, 0.28)
	var iron := GRODZICKI_ACCENT.darkened(0.51)
	kit_ledge(0.08, width - 0.08, g + 0.14, 0.29, GRODZICKI_ACCENT, 0.13)
	kit_ledge(0.06, width - 0.06, g + 4.42, 0.22, trim, 0.29)
	kit_shade(0.08, middle - 1.45, g + 4.35, 0.21, GRODZICKI_WALL)
	kit_shade(middle + 1.45, width - 0.08, g + 4.35, 0.21, GRODZICKI_WALL)
	kit_ledge(0.07, width - 0.07, g + 8.98, 0.22, trim, 0.24)
	kit_shade(0.08, width - 0.08, g + 8.93, 0.16, GRODZICKI_WALL)
	kit_cornice(0.54, width - 0.52, g + 14.13, trim, 0.24, 0.35)
	kit_shade(0.08, width - 0.08, g + 13.67, 0.15, GRODZICKI_WALL)
	for i in bays.size():
		var u: float = bays[i]
		var narrow := i in [0, 2, 16, 18]
		kit_tenement_window(u, g + 5.19, 2.2, 0.44 if narrow else 0.60, GRODZICKI_FRAME, trim,
				Head.HOOD if narrow else Head.GABLE, GRODZICKI_GLASS, Bars.CROSS)
		kit_tenement_window(u, g + 9.88, 2.10, 0.43 if narrow else 0.58, GRODZICKI_FRAME, trim,
				Head.LINTEL if narrow else Head.HOOD, GRODZICKI_GLASS, Bars.CROSS)
		if i > 0:
			var pier: float = (bays[i - 1] + u) * 0.5
			kit_lesenes(pier - 0.21, pier + 0.21, g + 4.92, g + 8.70, 1, trim, 0.26)
			kit_lesenes(pier - 0.21, pier + 0.21, g + 9.24, g + 13.54, 1, trim, 0.26)
	for i in [1, 3, 4, 5, 6, 8, 10, 12, 13, 14, 15, 17]:
		var u: float = bays[i]
		kit_shopfront(u, g + 0.25, g + 3.44, 0.97, iron, GRODZICKI_GLASS, GRODZICKI_ACCENT)
		if i in [8, 10]:
			# The daytime shop frame remains visible around the closing display glass.
			kit_face(0.04)
			kit_lobby(u - 0.85, u + 0.32, 3.31, Color("#9d8a76"), true)
			kit_face(0.0)
	kit_gateway(middle, g + 0.11, 2.96, 1.08, trim)
	for i in [1, 9, 17]:
		var u: float = bays[i]
		var half_width := 3.72 if i == 9 else 2.55
		kit_ledge(u - half_width, u + half_width, g + 4.70, 0.20, trim, 0.95)
		kit_face(0.90)
		kit_ledge(u - half_width, u + half_width, g + 5.72, 0.09, iron, 0.067)
		kit_lesenes(u - half_width, u + half_width, g + 4.90, g + 5.72,
				roundi(half_width * 2.0 / 0.43), iron, 0.075)
		kit_face(0.0)

	width = kit_front_out(hip[3], hip[0], _out(walls, hip[3], hip[0]))
	kit_night("flats_warm")
	kit_flat(6.0)
	bays = kit_rhythm(0.67, width - 0.67, [0.78, 1, 1, 1, 0.78])
	kit_ledge(0.08, width - 0.08, g + 4.42, 0.22, trim, 0.18)
	kit_ledge(0.08, width - 0.08, g + 8.98, 0.22, trim, 0.18)
	kit_cornice(0.54, width - 0.52, g + 14.13, trim, 0.24, 0.35)
	kit_shade(0.08, width - 0.08, g + 13.67, 0.15, GRODZICKI_WALL)
	kit_casements(bays, [g + 1.05, g + 5.19, g + 9.88], 2.1, 0.59, GRODZICKI_FRAME,
			GRODZICKI_GLASS, Bars.CROSS, true, trim)

	for edge: int in [2, 4, 6]:
		var a := walls[edge]
		var b := walls[(edge + 1) % walls.size()]
		width = kit_front_out(a, b, _out(walls, a, b))
		kit_night("flats_warm")
		kit_flat(6.0)
		var court_bays := _spread(0.53, width - 0.53, 5)
		if edge == 4:
			court_bays.remove_at(2)
			middle = width * 0.5
			kit_gateway(middle, g + 0.12, 2.63, 0.79, trim, false)
			kit_night("glass_lantern")
			kit_stair_strip(middle - 0.30, g + 4.69, g + 12.15, 0.55, GRODZICKI_FRAME, Color("#9c7756"), 2.48)
			kit_night("flats_warm")
			kit_panes(court_bays, [g + 13.04], 0.83, 1.33, GRODZICKI_GLASS)
		kit_panes(court_bays, [g + 1.23, g + 5.14, g + 9.49], 1.14, 2.04, GRODZICKI_GLASS)

# --- Plac Zamkowy north (docs/landmarks/specs/plac_zamkowy_north.md) ------------------------------

const PZN_FRAME := Color("#ede6d7")
const PZN_BASE := Color("#80756a")
const PZN_GLASS := Color("#45525a")
const PZN_MEMBRANE := Color("#505563")
const PZN_PITCHED := [
	# Long side first, then the return. Hip lengths are fractions of the ridge axis.
	{"ring": [Vector2(-724.0, -1602.05), Vector2(-715.18, -1591.42),
			Vector2(-706.01, -1599.22), Vector2(-715.6, -1604.55)],
		"eave": 13.8, "rise": 6.4, "hip": Vector2(0.18, 0.0),
		"wall": Color("#b7aea0"), "tile": Color("#b46247")},
	{"ring": [Vector2(-715.10, -1591.32), Vector2(-709.63, -1585.04),
			Vector2(-701.15, -1593.13), Vector2(-705.91, -1599.28)],
		"eave": 12.7, "rise": 5.8, "hip": Vector2.ZERO,
		"wall": Color("#d3c5a9"), "tile": Color("#a85840")},
	{"ring": [Vector2(-709.54, -1584.94), Vector2(-701.59, -1576.43),
			Vector2(-693.80, -1585.1), Vector2(-701.04, -1593.06)],
		"eave": 13.5, "rise": 6.0, "hip": Vector2.ZERO,
		"wall": Color("#c5ac84"), "tile": Color("#b75f47")},
	# Dwór Dziekana Kapituły, along the court and back toward the lane.
	{"ring": [Vector2(-690.05, -1612.26), Vector2(-668.46, -1632.39),
			Vector2(-675.53, -1640.67), Vector2(-697.32, -1620.90)],
		"eave": 9.3, "rise": 4.9, "hip": Vector2(0.16, 0.08),
		"wall": Color("#c6bcaa"), "tile": Color("#bb6549")},
	{"ring": [Vector2(-669.95, -1618.05), Vector2(-661.58, -1625.54),
			Vector2(-671.38, -1639.16), Vector2(-680.19, -1631.74)],
		"eave": 10.2, "rise": 4.5, "hip": Vector2(0.38, 0.38),
		"wall": Color("#d3c8b3"), "tile": Color("#ad573f")},
	{"ring": [Vector2(-675.63, -1638.76), Vector2(-670.28, -1643.25),
			Vector2(-667.11, -1639.92), Vector2(-672.15, -1635.50)],
		"eave": 9.8, "rise": 2.6, "hip": Vector2(0.10, 0.12),
		"wall": Color("#cdc0a9"), "tile": Color("#b76246")},
	# The two roof runs of the east lane house and the two Plebania wings.
	{"ring": [Vector2(-663.96, -1643.21), Vector2(-652.46, -1629.12),
			Vector2(-641.95, -1640.35), Vector2(-652.21, -1653.34)],
		"eave": 11.4, "rise": 5.9, "hip": Vector2(0.08, 0.13),
		"wall": Color("#d9cbb5"), "tile": Color("#bc694b")},
	{"ring": [Vector2(-651.01, -1628.75), Vector2(-642.25, -1622.03),
			Vector2(-633.09, -1627.60), Vector2(-641.89, -1640.25)],
		"eave": 11.0, "rise": 5.1, "hip": Vector2(0.08, 0.40),
		"wall": Color("#d0bfaa"), "tile": Color("#bf6d50")},
	{"ring": [Vector2(-670.35, -1660.84), Vector2(-665.78, -1646.71),
			Vector2(-652.38, -1653.42), Vector2(-659.88, -1662.94)],
		"eave": 14.0, "rise": 5.0, "hip": Vector2(0.0, 0.34),
		"wall": Color("#d3bf96"), "tile": Color("#b45e46")},
	{"ring": [Vector2(-651.61, -1654.10), Vector2(-641.77, -1656.51),
			Vector2(-643.72, -1666.58), Vector2(-659.80, -1662.97)],
		"eave": 12.8, "rise": 5.6, "hip": Vector2(0.30, 0.28),
		"wall": Color("#d4c8b2"), "tile": Color("#a85840")},
]

const PZN_FLAT := [
	# Main café deck. The shorter cheek facing the lane belongs to the second volume.
	{"ring": [Vector2(-673.81, -1582.76), Vector2(-657.16, -1600.09),
			Vector2(-664.52, -1608.72), Vector2(-669.32, -1604.98),
			Vector2(-672.26, -1602.15), Vector2(-682.22, -1591.66)],
		"eave": 10.6, "wall": Color("#b7a38c")},
	{"ring": [Vector2(-657.09, -1600.03), Vector2(-650.05, -1605.89),
			Vector2(-656.72, -1616.45), Vector2(-665.25, -1609.70)],
		"eave": 8.1, "wall": Color("#bba78d")},
	{"ring": [Vector2(-679.51, -1575.65), Vector2(-673.26, -1582.01),
			Vector2(-678.49, -1587.58), Vector2(-684.77, -1581.15)],
		"eave": 6.4, "wall": Color("#c1b09a")},
	{"ring": [Vector2(-684.85, -1581.19), Vector2(-678.55, -1587.64),
			Vector2(-684.14, -1593.72), Vector2(-691.11, -1587.78)],
		"eave": 8.4, "wall": Color("#c6b9a5")},
	{"ring": [Vector2(-672.29, -1602.22), Vector2(-669.45, -1605.15),
			Vector2(-672.82, -1608.79), Vector2(-675.82, -1605.79)],
		"eave": 6.2, "wall": Color("#ada290")},
	{"ring": [Vector2(-662.98, -1618.32), Vector2(-659.37, -1621.94),
			Vector2(-656.37, -1616.84), Vector2(-658.97, -1614.93)],
		"eave": 3.3, "wall": Color("#b8ae9e")},
]

const PZN_LINK := [Vector2(-670.95, -1642.59), Vector2(-665.33, -1646.38),
		Vector2(-663.99, -1643.24), Vector2(-668.36, -1640.77)]


func _build_plac_zamkowy_north(_site: Dictionary) -> void:
	_mode = M_STONE
	for i in PZN_PITCHED.size():
		var house: Dictionary = PZN_PITCHED[i]
		var ring := PackedVector2Array(house["ring"])
		_g = _mean_ground(ring)
		var eave: float = _g + house["eave"]
		_prism(kit_ccw(ring), _ground_under(ring) - 1.0, eave, house["wall"], Color.TRANSPARENT)
		_collide(ring)
		_pzn_pitched_roof(ring, eave, house["rise"], house["hip"], house["wall"], house["tile"])
		_pzn_house_faces(ring, house, i)
		_pzn_roof_details(ring, house, i)
	for i in PZN_FLAT.size():
		var house: Dictionary = PZN_FLAT[i]
		var ring := PackedVector2Array(house["ring"])
		_g = _mean_ground(ring)
		var eave: float = _g + house["eave"]
		_prism(kit_ccw(ring), _ground_under(ring) - 1.0, eave, house["wall"], PZN_MEMBRANE)
		_collide(ring)
		_pzn_cafe_faces(ring, house, i)
	var link := PackedVector2Array(PZN_LINK)
	_g = _mean_ground(link)
	var floor_y := _g + 4.6
	var eave := _g + 8.9
	var plaster := Color("#c6ba9f")
	_prism(kit_ccw(link), floor_y, eave, plaster, Color.TRANSPARENT)
	_soffit(kit_ccw(link), floor_y, PZN_BASE)
	_collide_span(link, floor_y, eave)
	_pzn_pitched_roof(link, eave, 2.1, Vector2.ZERO, plaster, Color("#b35e44"))
	for edge: int in [0, 2]:
		var width := kit_front_out(link[edge], link[edge + 1], _out(link, link[edge], link[edge + 1]))
		kit_night("public_dark", eave - _g)
		kit_casements(kit_rhythm(0.3, width - 0.3, [1, 1]), [floor_y + 1.4], 1.06, 0.4, PZN_FRAME, PZN_GLASS)
	_pzn_terrace()


## Four roof planes meeting at a ridge. A zero hip length makes that end a masonry gable.
func _pzn_pitched_roof(ring: PackedVector2Array, eave: float, rise: float, hip: Vector2,
		wall: Color, tile: Color) -> void:
	var left := ring[0].lerp(ring[3], 0.5)
	var right := ring[1].lerp(ring[2], 0.5)
	var eaves: Array[Vector3] = []
	for p in ring:
		eaves.append(Vector3(p.x, eave, p.y))
	var peak_a := left.lerp(right, hip.x)
	var peak_b := right.lerp(left, hip.y)
	var ridge_a := Vector3(peak_a.x, eave + rise, peak_a.y)
	var ridge_b := Vector3(peak_b.x, eave + rise, peak_b.y)
	for edge: int in [0, 2]:
		var near := eaves[edge]
		var far := eaves[edge + 1]
		var first := ridge_a if edge == 0 else ridge_b
		var last := ridge_b if edge == 0 else ridge_a
		var normal := (far - near).cross(first - near).normalized()
		_quad(near, far, last, first, normal if normal.y > 0.0 else -normal, tile)
	for edge: int in [1, 3]:
		var next := (edge + 1) % 4
		var peak := ridge_b if edge == 1 else ridge_a
		var out := _out(ring, ring[edge], ring[next])
		var normal := (eaves[next] - eaves[edge]).cross(peak - eaves[edge]).normalized()
		if Vector2(normal.x, normal.z).dot(out) < 0.0:
			normal = -normal
		var colour := wall if is_zero_approx(normal.y) else tile
		_tri(eaves[edge], eaves[next], peak, normal, colour, Vector2(-1, -1),
				Vector2(-1, -1), Vector2(-1, -1), -1.0)


# [edge, rhythm, kind]. The courtyard and the shaded flank get shallower punched glazing.
const PZN_HOUSE_FACES := [
	[[0, [1, 1, 1, 1], "street"], [2, [1, 1, 1, 1], "court"]],
	[[0, [1, 1, 1], "street"], [2, [-0.45, 1, 1, 1], "court"]],
	[[0, [1, 1, 1], "street"], [2, [1, 1, 1, -0.35], "court"]],
	[[0, [1, 1, 1, 1, 1, 1], "street"], [2, [-0.45, 1, 1, 1, 1, 1, -1.5], "court"], [3, [1, 1], "court"]],
	[[0, [1, 1, 1], "street"], [1, [1, 1, 1, -1.5], "return"]],
	[[0, [1], "court"]],
	[[0, [-0.48, 1, 1, 1, 1, 1, 1], "street"], [2, [1, 1, 1, 1, 1], "court"]],
	[[0, [1, 1, 1], "street"], [2, [1, 1, 1, 1], "court"]],
	[[0, [1, 1, 1, 1], "street"], [3, [1, 1, 1, 1], "return"]],
	[[0, [1, 1, 1, 1], "street"], [1, [1, 1, 1], "return"], [2, [1, 1, 1], "court"]],
]
const PZN_DORMERS := [
	[0.37, 0.67], [0.55], [0.48],
	[0.27, 0.63], [0.51], [],
	[0.25, 0.50, 0.76], [0.49], [0.32, 0.64], [0.54],
]


func _pzn_house_faces(ring: PackedVector2Array, house: Dictionary, index: int) -> void:
	var eave: float = house["eave"]
	var wall: Color = house["wall"]
	var profile := "public_dark" if index in [5, 8, 9] else "flats_warm"
	var floors := 4 if index in [0, 1, 2, 8, 9] else 3
	var base: Array[float] = []
	for floor_index in floors:
		base.append(_g + 1.0 + (eave - 1.7) * float(floor_index) / floors)
	for face: Array in PZN_HOUSE_FACES[index]:
		var edge: int = face[0]
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night(profile, eave)
		kit_flat(6.0)
		var bays := kit_rhythm(0.45, width - 0.45, face[1])
		if face[2] == "court":
			kit_panes(bays, base, 0.86, 1.26, PZN_GLASS)
			continue
		var upper := base.slice(1, base.size() - 1)
		kit_casements(bays, upper, 1.74, 0.59, PZN_FRAME, PZN_GLASS, Bars.TEE, true,
				wall.lightened(0.42) if index in [0, 3, 8] else Color.TRANSPARENT)
		kit_casements(bays, [base[-1]], 1.34, 0.56, PZN_FRAME, PZN_GLASS, Bars.MULLION, false)
		var entry := bays.size() / 2
		var door := bays[entry]
		kit_casements(bays, [base[0] + 0.11], 1.27, 0.54, PZN_FRAME, PZN_GLASS, Bars.MULLION,
				true, Color.TRANSPARENT, [Vector2i(entry, 0)] if face[2] == "street" else [])
		var top := _g + eave
		kit_shade(0.13, width - 0.13, top - 0.17, 0.22, wall)
		kit_ledge(0.06, width - 0.06, top - 0.13, 0.19, wall.lightened(0.36), 0.13)
		if face[2] == "street":
			kit_gateway(door, _g + 0.06, 2.12, 0.66, PZN_BASE.lightened(0.20), index != 1)
			kit_ledge(0.08, door - 1.02, _g + 0.39, 0.43, PZN_BASE, 0.09)
			kit_ledge(door + 1.02, width - 0.08, _g + 0.39, 0.43, PZN_BASE, 0.09)


## Place roof details along the pitches and party lines recorded in the orbit views.
func _pzn_roof_details(ring: PackedVector2Array, house: Dictionary, index: int) -> void:
	if PZN_DORMERS[index].is_empty():
		return
	var hip: Vector2 = house["hip"]
	var ridge_start := ring[0].lerp(ring[3], 0.5)
	var ridge_end := ring[1].lerp(ring[2], 0.5)
	var a := ridge_start.lerp(ridge_end, hip.x)
	var b := ridge_end.lerp(ridge_start, hip.y)
	var out := _out(ring, ring[0], ring[1])
	kit_front_out(ring[0], ring[1], out)
	kit_night("public_dark" if index >= 8 else "flats_warm", float(house["eave"]) + float(house["rise"]))
	var eave: float = _g + house["eave"]
	var rise: float = house["rise"]
	var stack := (house["wall"] as Color).lightened(0.45)
	for along: float in [0.12, 0.82]:
		var at := a.lerp(b, along) - _o
		kit_chimney(at.dot(_a), at.dot(_b), eave + rise - 0.85, 2.06, stack, 0.72)
	for along: float in PZN_DORMERS[index]:
		var at := ring[0].lerp(ring[1], along).lerp(a.lerp(b, along), 0.35)
		var cheek := Color("#878781") if index in [0, 1, 2, 6] else (house["tile"] as Color).darkened(0.12)
		kit_dormer(at, out, eave + rise * 0.35, cheek, PZN_FRAME, PZN_GLASS)
	if index in [0, 3]:
		var at := ring[3].lerp(ring[2], 0.48).lerp(a.lerp(b, 0.48), 0.36)
		kit_dormer(at, _out(ring, ring[2], ring[3]), eave + rise * 0.36,
				(house["tile"] as Color).darkened(0.16), PZN_FRAME, PZN_GLASS)


func _pzn_cafe_faces(ring: PackedVector2Array, house: Dictionary, index: int) -> void:
	var eave: float = house["eave"]
	var wall: Color = house["wall"]
	var top := _g + eave
	_parapet(kit_ccw(ring), top, 0.24, wall.darkened(0.13))
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("retail_podium", eave)
	kit_ledge(0.08, width - 0.08, top - 0.14, 0.21, wall.lightened(0.28), 0.14)
	kit_shade(0.1, width - 0.1, top - 0.22, 0.24, wall)
	if index == 0:
		var bays := kit_rhythm(0.42, width - 0.42, [1, 1, 1, 1, 1, 1, 1])
		kit_casements(bays, [_g + 4.25, _g + 7.16], 1.16, 0.61, PZN_FRAME, PZN_GLASS, Bars.MULLION)
		kit_shade(0.3, width - 0.3, _g + 3.68, 0.15, wall)
		for u in bays.slice(0, bays.size() - 1):
			kit_shopfront(u, _g + 0.32, _g + 2.73, 1.02, PZN_FRAME, PZN_GLASS, PZN_BASE)
		kit_lobby(bays[-1] - 0.98, bays[-1] + 0.98, 2.8, Color("#a28b62"), true)
		kit_canopy(bays[-1], _g + 3.06, 1.25, 0.76, PZN_BASE.darkened(0.28), wall)
		for u: float in [3.25, width - 6.0]:
			_lbox(u, -3.0, 0.95, 0.58, top, top + 0.38, PZN_BASE, M_STONE, PZN_MEMBRANE.lightened(0.24))
		for edge: int in [2, 4, 5]:
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			var run := kit_front_out(a, b, _out(ring, a, b))
			kit_night("retail_podium", eave)
			kit_panes(_spread(0.5, run - 0.5, 3), [_g + 1.4, _g + 4.2, _g + 7.0], 0.9, 1.18, PZN_GLASS)
	elif index == 1:
		var bays := kit_rhythm(0.4, width - 0.4, [-1, 1, -1])
		kit_casements(bays, [_g + 1.0, _g + 4.45], 1.31, 0.58, PZN_FRAME, PZN_GLASS, Bars.MULLION)
		var end_width := kit_front_out(ring[1], ring[2], _out(ring, ring[1], ring[2]))
		kit_night("flats_warm", eave)
		kit_stair_strip(end_width * 0.26, _g + 1.65, _g + 6.25, 0.36, PZN_FRAME, PZN_GLASS, 1.55)
		kit_casements(kit_rhythm(0.4, end_width - 0.4, [-1, 1, 1]), [_g + 1.1, _g + 4.5],
				1.26, 0.55, PZN_FRAME, PZN_GLASS, Bars.MULLION)
	else:
		var bays := kit_rhythm(0.36, width - 0.36, [1, 1])
		var rows := [_g + 1.04] if index == 5 else [_g + 1.04, _g + 3.9]
		kit_casements(bays, rows, 1.2, 0.50, PZN_FRAME, PZN_GLASS, Bars.MULLION, false)


func _pzn_terrace() -> void:
	var ring := PackedVector2Array(PZN_FLAT[0]["ring"])
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	for i in 8:
		var along := 4.0 + (width - 4.2) * float(i) / 8.0
		var depth := 3.05 if i % 2 == 0 else 5.45
		var at := _w(along, depth)
		var canvas := Color("#e8dfc9") if i % 3 != 0 else Color("#d4c8ad")
		_barge_umbrella(along, depth, map.terrain_height(at.x, at.y), 1.47, canvas)


# --- Nowe Miasto, the two churches ---------------------------------------------------------------

const KAZ_CROSSING := Vector2(-1035.8, -2123.4)
const KAZ_AXIS := Vector2(0.935, -0.355)
const KAZ_WALL := Color("#f4f4ef")
const KAZ_STONE := Color("#b3ad9e")
const KAZ_FRAME := Color("#55514c")
const KAZ_GLASS := Color("#51595a")
const KAZ_COPPER := Color("#a1c8b8")
const KAZ_CONVENT := Color("#ddd3bb")
const KAZ_TILE := Color("#a35a49")

const NAW_CENTRE := Vector2(-1022.0, -2247.0)
const NAW_AXIS := Vector2(0.943, -0.333)
const NAW_BRICK := Color("#a66b52")
const NAW_BUFF := Color("#d9c5ab")
const NAW_FRAME := Color("#4a3c35")
const NAW_GLASS := Color("#494d50")
const NAW_TILE := Color("#935449")
const NAW_PLASTER := Color("#e0ddd0")
const NAW_COPPER := Color("#73a99b")


func _find_nowemiasto_churches() -> void:
	var cross_plan := _landmark("Kościół pw. św. Kazimierza")
	if cross_plan.size() >= 3:
		var zones: Array = [cross_plan]
		var convent := _landmark("Klasztor Sióstr Sakramentek")
		if convent.size() >= 3:
			zones.append(convent)
			# The bent OSM shell and one LoD2 run have their centres in the open courts.
			# The four attached outlying parts also have centres outside the named outlines.
			for centre: Vector2 in [Vector2(-1000.31, -2100.67), Vector2(-1008.91, -2108.80),
					Vector2(-1008.08, -2115.07), Vector2(-1030.79, -2135.46),
					Vector2(-1020.41, -2128.08), Vector2(-1021.92, -2142.32)]:
				zones.append(_square(centre, 0.9))
		_add_site("kazimierz_sakramentki", zones)
		sites[-1]["quiet"] = true
	var visitation := _landmark("Kościół parafialny pw. Nawiedzenia Najświętszej Maryi Panny")
	if visitation.size() >= 3:
		_add_site("nawiedzenia_nmp", [visitation])
		sites[-1]["quiet"] = true


## The white Greek cross and its copper crown at Rynek Nowego Miasta.
func _build_kazimierz_sakramentki(site: Dictionary) -> void:
	var cross_plan: PackedVector2Array = site["zone"][0]
	_g = map.terrain_height(KAZ_CROSSING.x, KAZ_CROSSING.y)
	_mode = M_STONE
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var eave := _g + 11.2
	_kazimierz_arms(cross_plan, _ground_under(cross_plan) - 0.6, eave)
	_collide(cross_plan)
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	kit_flood(FLOOD_CREAM)
	_gable(-12.24, -5.32, 0.81, 4.89, eave, 2.95, KAZ_WALL, KAZ_COPPER, false)
	_flood = false
	_gable(12.02, 5.22, 0.44, 5.48, eave, 2.92, KAZ_WALL, KAZ_COPPER, false)

	var north_south := _b
	kit_front(KAZ_CROSSING, KAZ_CROSSING + north_south)
	_gable(-11.09, -5.3, 0.01, 4.8, eave, 2.86, KAZ_WALL, KAZ_COPPER, false)
	_gable(12.25, 6.1, -0.39, 4.78, eave, 2.86, KAZ_WALL, KAZ_COPPER, false)

	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	_kazimierz_crown(eave)
	if site["zone"].size() > 1:
		_kazimierz_convent()


## The market arm, its three shorter counterparts and the narrow Greek-cross returns.
func _kazimierz_arms(plan: PackedVector2Array, foot: float, eave: float) -> void:
	var axis := KAZ_AXIS.normalized()
	var across := Vector2(-axis.y, axis.x)
	for i in plan.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var out := _out(plan, a, b)
		var mid := (a + b) * 0.5 - KAZ_CROSSING
		var u := mid.dot(axis)
		var v := mid.dot(across)
		var width := kit_front_out(a, b, out)
		var end := width > 8.0 and maxf(absf(u), absf(v)) > 10.0
		var market := end and u < -11.0
		if market:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, foot, eave, out, KAZ_WALL)
		kit_night("public_dark", 11.2)
		if end:
			var bay := kit_rhythm(0.0, width, [-0.65, 1.7, -0.65])[0]
			var pilaster := KAZ_STONE.lightened(0.24)
			kit_lesenes(0.28, bay - 1.76, _g + 0.8, eave - 0.65, 2, pilaster, 0.57)
			kit_lesenes(bay + 1.76, width - 0.28, _g + 0.8, eave - 0.65, 2, pilaster, 0.57)
			kit_shade(0.14, width - 0.14, eave - 0.34, 0.16, KAZ_WALL)
			if market:
				kit_ledge(0.12, bay - 1.27, _g + 0.15, 0.52, KAZ_STONE, 0.13)
				kit_ledge(bay + 1.27, width - 0.12, _g + 0.15, 0.52, KAZ_STONE, 0.13)
				kit_ledge(0.02, width - 0.02, eave - 0.32, 0.31, KAZ_STONE.lightened(0.43), 0.24)
				kit_tenement_window(bay, _g + 5.65, 1.86, 0.84, KAZ_FRAME, KAZ_STONE,
						Head.ARCH, KAZ_GLASS, Bars.CROSS)
				kit_gateway(bay, _g + 0.27, 3.28, 0.92, KAZ_STONE)
				kit_pediment(bay, 1.49, _g + 4.47, 0.66, KAZ_WALL, KAZ_STONE, 0.20)
				kit_pediment(bay, width * 0.46, eave - 0.12, 2.40, KAZ_WALL, KAZ_COPPER, 0.19,
						KAZ_STONE.lightened(0.23))
				var landing := _ground_under(PackedVector2Array([a, b]))
				_kbox(bay - 1.32, bay + 1.32, -0.10, 0.95, landing - 0.38, _g + 0.16, KAZ_STONE)
				_kbox(bay - 1.38, bay + 1.38, -0.09, 1.28, landing - 0.38, _g + 0.02, KAZ_STONE.darkened(0.05))
			else:
				kit_shade(0.13, width - 0.13, _g + 0.64, 0.36, KAZ_STONE.lightened(0.2))
				kit_casement(bay, _g + 5.65, 1.96, 0.84, KAZ_FRAME, KAZ_GLASS, Bars.CROSS, false, KAZ_STONE)
		elif width > 4.0 and u < 5.0:
			var bay := kit_rhythm(0.0, width, [-0.4, 1.0, -0.4])[0]
			kit_casement(bay, _g + 5.6, 1.72, 0.52, KAZ_FRAME, KAZ_GLASS, Bars.NONE, false)
		_flood = false


func _kazimierz_crown(eave: float) -> void:
	var core := _lpoly([[-5.97, -4.02], [-4.63, -5.96], [4.74, -6.10], [5.83, -4.94],
		[5.78, 5.69], [4.93, 6.89], [-4.32, 7.11], [-5.97, 5.31]])
	var drum := _ring_out(core, -0.28)
	var spring := _ring_out(drum, 0.42)
	_kazimierz_drum(core, eave, _g + 17.65, 13.0, 2.12)
	_strip(drum, core, _g + 17.65, KAZ_WALL.darkened(0.08))
	_kazimierz_drum(drum, _g + 17.65, _g + 21.1, 18.2, 1.65)
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	_frustum(drum, _g + 21.1, spring, _g + 21.4, KAZ_WALL)
	var centre := _centre(spring)
	var ring := spring
	var y := _g + 21.4
	# Each pair is the height and plan scale of a course of the copper dome.
	for course: Vector2 in [Vector2(23.8, 0.97), Vector2(26.6, 0.89), Vector2(29.3, 0.74),
			Vector2(31.5, 0.52)]:
		var next := PackedVector2Array()
		for p in spring:
			next.append(centre.lerp(p, course.y))
		_frustum(ring, y, next, _g + course.x, KAZ_COPPER)
		ring = next
		y = _g + course.x

	var lantern := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI * 0.875
		lantern.append(centre + (_a * cos(angle) + _b * sin(angle)) * 1.53)
	_frustum(ring, y, lantern, _g + 33.0, KAZ_COPPER)
	var cap := _ring_out(lantern, 0.22)
	_prism(lantern, _g + 33.0, _g + 37.8, KAZ_WALL, Color.TRANSPARENT)
	for i in range(1, lantern.size(), 2):
		var a := lantern[i]
		var b := lantern[(i + 1) % lantern.size()]
		var width := kit_front_out(a, b, _out(lantern, a, b))
		kit_night("public_dark", 37.8)
		_arch_panel(_w(width * 0.5, 0.0), _a, _b, 0.37, _g + 33.76, _g + 36.06,
				KAZ_FRAME, 0.055, _lit(width * 0.5, _g + 33.76))
	_frustum(lantern, _g + 37.8, cap, _g + 38.05, KAZ_COPPER.darkened(0.1))
	_pyramid(cap, _g + 38.05, _g + 39.22, KAZ_COPPER.darkened(0.1))
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var local := _local(centre)
	var iron := Color("#5a5446")
	_lbox(local.x, local.y, 0.045, 0.045, _g + 39.14, _g + 40.4, iron)
	_lbox(local.x, local.y, 0.39, 0.038, _g + 39.91, _g + 40.00, iron)


func _kazimierz_drum(ring: PackedVector2Array, y0: float, y1: float, sill: float, height: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(-KAZ_AXIS.normalized()) > 0.75:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, y0, y1, out, KAZ_WALL)
		var width := kit_front_out(a, b, out)
		kit_shade(0.06, width - 0.06, y1 - 0.06, 0.18, KAZ_WALL)
		if width > 5.0:
			var bay := kit_rhythm(0.0, width, [-1.0, 1.3, -1.0])[0]
			kit_night("public_dark", y1 - _g)
			if y1 - y0 > 5.0:
				kit_tenement_window(bay, _g + sill, height, 0.77, KAZ_FRAME, KAZ_STONE,
						Head.ARCH, KAZ_GLASS, Bars.MULLION)
				kit_lesenes(0.2, width - 0.2, y0 + 0.12, y1 - 0.26, 2, KAZ_STONE.lightened(0.2), 0.51)
			else:
				kit_casement(bay, _g + sill, height, 0.77, KAZ_FRAME, KAZ_GLASS, Bars.MULLION, false)
		_flood = false


func _kazimierz_convent() -> void:
	# Wall ranges follow the garden edges. The cross range and low walk leave two open courts.
	var grey := Color("#696b64")
	var ranges := [
		[Rect2(4.63, -18.7, 9.4, 12.7), 8.3, 4.0, KAZ_TILE.darkened(0.11)],
		[Rect2(12.03, -5.74, 6.45, 11.88), 7.9, 2.8, Color("#555f6b")],
		[Rect2(5.04, 7.35, 8.55, 16.05), 9.2, 4.2, KAZ_TILE],
		[Rect2(-4.01, 23.19, 9.14, 29.55), 10.3, 5.3, KAZ_TILE],
		[Rect2(5.13, 41.85, 34.65, 10.64), 9.5, 4.6, KAZ_TILE],
		[Rect2(39.78, 14.20, 12.24, 66.49), 8.7, 5.0, KAZ_TILE],
		[Rect2(13.59, 21.03, 26.19, 3.52), 3.2, 0.0, grey],
	]
	# Each row describes the occupied edge, its bay widths and whether it faces a street.
	var faces := [
		[[0, [1, 1.15, 1], true], [3, [1, 1, 1], false]],
		[[1, [1, -0.65, 1], false]],
		[[3, [1, 1, 1.15, 1], true], [1, [1, 1, 1, 1], false]],
		[[3, [1, 1, 1, 1.1, 1, 1, 1], true], [1, [1, 1, 1, 1, 1], false]],
		[[2, [1, 1, 1, 1, -0.55, 1, 1, 1, 1], true], [0, [1, 1, 1, 1, 1, 1, 1, 1], false]],
		[[1, [1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1], true],
			[3, [1, 1, 1, 1, -1.65, 1, 1, 1, 1], false]],
		[],
	]
	for i in ranges.size():
		var part: Array = ranges[i]
		var plan: Rect2 = part[0]
		var ring := _lrect(plan)
		var eave: float = _g + part[1]
		var rise: float = part[2]
		var roof: Color = part[3]
		_prism(ring, _ground_under(ring) - 0.6, eave, KAZ_CONVENT, roof if rise == 0.0 else Color.TRANSPARENT)
		if rise > 0.0:
			var centre := plan.get_center()
			_hip(centre.x, centre.y, plan.size.x * 0.5 + 0.16, plan.size.y * 0.5 + 0.16, eave, rise, roof)
		_collide(ring)
		for front: Array in faces[i]:
			var edge: int = front[0]
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var bays := kit_rhythm(0.70, width - 0.70, front[1])
			var rows := [eave - 5.13, eave - 2.12]
			kit_night("public_dark", eave - _g)
			if front[2]:
				var gateway := i == 3
				var bars := Bars.MULLION if i < 4 else Bars.NONE
				kit_casements(bays, rows, 1.62, 0.54, KAZ_FRAME, KAZ_GLASS,
						bars, false, Color.TRANSPARENT, [Vector2i(3, 0)] if gateway else [])
				kit_shade(0.21, width - 0.21, eave - 0.07, 0.19, KAZ_CONVENT)
				if gateway:
					kit_gateway(bays[3], _g + 0.03, 2.65, 0.82, KAZ_STONE, false)
			else:
				kit_panes(bays, rows, 0.93, 1.48, KAZ_GLASS, 0.06, false)
		kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var north_return := _lpoly([[14.02, -18.73], [28.4, -18.74], [28.45, -13.8],
		[16.64, -13.68], [16.63, -5.77], [14.02, -5.77]])
	_prism(north_return, _ground_under(north_return) - 0.6, _g + 3.5, KAZ_CONVENT, grey)
	_collide(north_return)
	_kazimierz_convent_roofs()


## Chimney stacks on the ridges and the clearest dormers on the outward tile slopes.
func _kazimierz_convent_roofs() -> void:
	var stack := Color("#d3c6ae")
	for at: Vector3 in [Vector3(0.55, 15.12, 30.4), Vector3(0.55, 15.12, 45.5),
			Vector3(9.32, 12.86, 16.9), Vector3(16.1, 13.65, 47.2), Vector3(32.2, 13.65, 47.2),
			Vector3(45.9, 13.26, 25.1), Vector3(45.9, 13.26, 44.7), Vector3(45.9, 13.26, 65.7)]:
		kit_chimney(at.x, at.z, _g + at.y, 1.27, stack, 0.76)
	for side in [[-2.68, -0.55, 11.63, [30.5, 35.6, 40.8, 45.9]],
			[50.32, 47.84, 9.82, [25.0, 37.0, 54.6, 69.3]]]:
		for v: float in side[3]:
			var u: float = side[0]
			var back: float = side[1]
			var y: float = _g + side[2]
			var out := _a * signf(u - back)
			var a := _w(u, v - 0.53)
			var b := _w(u, v + 0.53)
			_wall(a, b, y - 0.30, y + 0.68, out, KAZ_CONVENT)
			_gable(u, back, v, 0.58, y + 0.68, 0.54, KAZ_CONVENT, KAZ_TILE.darkened(0.14), false)
			kit_front_out(a, b, out)
			kit_panes([0.53], [y + 0.04], 0.49, 0.51, KAZ_GLASS, 0.065, false)
			kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)


## The Gothic church on Przyrynek, with lower aisles, two copper helmets and its own belfry.
func _build_nawiedzenia_nmp(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = map.terrain_height(NAW_CENTRE.x, NAW_CENTRE.y)
	var foot := _ground_under(outline) - 0.65
	_mode = M_STONE
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
	var nave := _rect(-4.45, -0.82, 11.02, 6.43)
	for i in nave.size():
		var a := nave[i]
		var b := nave[(i + 1) % nave.size()]
		if i == 3:
			kit_flood(FLOOD_WARM)
		_wall(a, b, foot, _g + 11.4, _out(nave, a, b), NAW_BRICK)
		_flood = false
	_gable(-15.47, 6.57, -0.82, 6.52, _g + 11.4, 8.30, NAW_BRICK, NAW_TILE)
	kit_flood(FLOOD_WARM)
	_nawiedzenia_gable_steps(-15.64, -0.82, _g + 11.4, 6.49, 8.3, 7)
	_nawiedzenia_west_face(nave[3], nave[0])
	_flood = false
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
	_nawiedzenia_gable_steps(6.71, -0.82, _g + 11.4, 6.49, 8.3, 7)
	var aisle_tile := NAW_TILE.darkened(0.1)
	_nawiedzenia_lean_to(Rect2(-15.45, -12.60, 22.10, 5.55), -7.05, foot, 6.2, 9.1, NAW_BRICK, aisle_tile)
	_nawiedzenia_lean_to(Rect2(-15.44, 5.58, 22.08, 6.0), 5.58, foot, 6.2, 9.1, NAW_BRICK, aisle_tile)
	_nawiedzenia_aisle_faces()
	_nawiedzenia_choir(foot)
	_nawiedzenia_chapel(Vector2(10.75, -9.58), Vector2(4.73, 3.18), foot, 13.60, 19.0, 22.40)
	_nawiedzenia_chapel(Vector2(11.51, 8.30), Vector2(4.78, 3.88), foot, 10.80, 16.0, 18.00)
	_nawiedzenia_lean_to(Rect2(15.08, -12.62, 6.94, 7.17), -5.45, foot, 6.5, 9.2, NAW_PLASTER, NAW_COPPER.darkened(0.12))
	var service_a := _w(15.10, -12.62)
	var service_b := _w(22.02, -12.62)
	var service_width := kit_front_out(service_a, service_b, -_b)
	kit_night("public_dark", 6.5)
	kit_panes(kit_rhythm(0.65, service_width - 0.65, [1, 1.1]), [_g + 2.0, _g + 4.43],
			0.72, 1.04, NAW_GLASS, 0.055, false)
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)

	# These are the projecting masonry supports that set the plan, under the aisle and choir roofs.
	for u: float in [-14.9, -9.48, -3.48, 1.48]:
		_frustum(_rect(u, -12.68, 0.54, 0.85), foot, _rect(u, -12.46, 0.43, 0.54), _g + 5.8, NAW_BRICK)
	for v: float in [-8.0, -3.46, 4.44, 10.18]:
		_frustum(_rect(-15.50, v, 1.35, 0.57), foot, _rect(-15.15, v, 0.83, 0.45), _g + 7.1, NAW_BRICK)
	_nawiedzenia_belfry(foot)
	_collide(outline)


func _nawiedzenia_west_face(a: Vector2, b: Vector2) -> void:
	var width := kit_front_out(a, b, -NAW_AXIS.normalized())
	kit_night("public_dark", 19.7)
	var axis := kit_rhythm(0.0, width, [-0.7, 1.4, -0.7])[0]
	var centre := _w(axis, 0.0)
	_lancet_panel(centre, _a, _b, 1.30, _g + 0.10, _g + 2.99, NAW_FRAME.lightened(0.17), 0.045, M_STONE)
	_lancet_panel(centre, _a, _b, 0.97, _g + 0.13, _g + 2.84, NAW_FRAME.darkened(0.39), 0.085, M_STONE)
	_lancet_panel(centre, _a, _b, 0.75, _g + 5.25, _g + 7.7, NAW_BUFF.darkened(0.1), 0.05, M_STONE)
	_lancet_panel(centre, _a, _b, 0.54, _g + 5.47, _g + 7.52, NAW_GLASS, 0.09, _lit(axis, _g + 5.47))
	kit_ledge(0.19, width - 0.19, _g + 11.08, 0.24, NAW_BRICK.lightened(0.18), 0.20)
	kit_shade(0.2, width - 0.2, _g + 11.08, 0.18, NAW_BRICK)
	var recesses := kit_rhythm(2.15, width - 2.15, [0.65, 1, 1.25, 1, 0.65])
	var heads := [12.94, 14.94, 16.55, 14.94, 12.94]
	for i in recesses.size():
		var recess := _w(recesses[i], 0.0)
		_lancet_panel(recess, _a, _b, 0.45, _g + 11.85, _g + heads[i], NAW_BUFF, 0.43, M_STONE)


func _nawiedzenia_aisle_faces() -> void:
	for side: float in [-1.0, 1.0]:
		var out := Vector2(-NAW_AXIS.y, NAW_AXIS.x).normalized() * side
		var v := -7.25 if side < 0.0 else 5.61
		var width := kit_front_out(_w(-15.46, v), _w(6.57, v), out)
		kit_night("public_dark", 11.4)
		for bay in kit_rhythm(1.8, width - 1.8, [1, 1, 1]):
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.40, _g + 9.25, _g + 10.13,
					NAW_GLASS, 0.052, _lit(bay, _g + 9.25))
		kit_shade(0.14, width - 0.14, _g + 11.27, 0.13, NAW_BRICK)
		kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
		v = -12.60 if side < 0.0 else 11.58
		width = kit_front_out(_w(-15.44, v), _w(6.64, v), out)
		kit_night("public_dark", 6.2)
		var rhythm := [1, 1, 1] if side < 0.0 else [1, 0.8, -2.2, 0.63]
		for bay in kit_rhythm(0.60, width - 0.60, rhythm):
			var centre := _w(bay, 0.0)
			if side > 0.0:
				_lancet_panel(centre, _a, _b, 0.73, _g + 1.83, _g + 4.13,
						NAW_BRICK.darkened(0.24), 0.05, M_STONE)
			_lancet_panel(centre, _a, _b, 0.55, _g + 2.04, _g + 4.04,
					NAW_GLASS, 0.089, _lit(bay, _g + 2.04))
		kit_shade(0.14, width - 0.14, _g + 6.04, 0.13, NAW_BRICK)
		kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


func _nawiedzenia_choir(foot: float) -> void:
	var apse := _lpoly([[6.44, -6.52], [21.84, -5.68], [24.54, -2.97], [23.82, 0.74],
		[20.35, 4.45], [6.44, 5.56]])
	var ridge := _lpoly([[6.44, -1.02], [19.26, -1.03], [20.12, -0.96], [20.17, -0.73],
		[19.83, -0.61], [6.44, -0.60]])
	_prism(apse, foot, _g + 11.0, NAW_BRICK, Color.TRANSPARENT)
	_frustum(apse, _g + 11.0, ridge, _g + 17.8, NAW_TILE, NAW_TILE)
	for i in range(1, 4):
		var a := apse[i]
		var b := apse[i + 1]
		var width := kit_front_out(a, b, _out(apse, a, b))
		var bay := kit_rhythm(0.0, width, [-0.45, 1, -0.45])[0]
		kit_night("public_dark", 11.0)
		if i == 2:
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.66, _g + 2.23, _g + 7.55,
					NAW_BRICK.darkened(0.25), 0.043, M_STONE)
		_lancet_panel(_w(bay, 0.0), _a, _b, 0.46, _g + 2.54, _g + 7.40,
				NAW_GLASS, 0.078, _lit(bay, _g + 2.54))
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


## The solid lower wall and one slope of an aisle or the north service annex.
func _nawiedzenia_lean_to(plan: Rect2, high_v: float, foot: float, low: float, high: float,
		wall: Color, roof: Color) -> void:
	var low_v := plan.end.y if is_equal_approx(high_v, plan.position.y) else plan.position.y
	var u0 := plan.position.x
	var u1 := plan.end.x
	var lo0 := _w(u0, low_v)
	var lo1 := _w(u1, low_v)
	var hi0 := _w(u0, high_v)
	var hi1 := _w(u1, high_v)
	var a := Vector3(lo0.x, _g + low, lo0.y)
	var b := Vector3(lo1.x, _g + low, lo1.y)
	var c := Vector3(hi1.x, _g + high, hi1.y)
	var d := Vector3(hi0.x, _g + high, hi0.y)
	_prism(_lrect(plan), foot, _g + low, wall, Color.TRANSPARENT)
	_quad(a, b, c, d, (Vector3.UP + Vector3(_b.x, 0.0, _b.y)
			* ((high - low) / (low_v - high_v))).normalized(), roof)
	var along := Vector3(_a.x, 0.0, _a.y)
	var plain := Vector2(-1, -1)
	_tri(a, d, Vector3(hi0.x, a.y, hi0.y), -along, wall, plain, plain, plain, high)
	_tri(b, Vector3(hi1.x, b.y, hi1.y), c, along, wall, plain, plain, plain, high)


## Heights for the two flared green helmet roofs and their narrow metal finials.
func _nawiedzenia_chapel(at: Vector2, half: Vector2, foot: float, eave: float, crown: float, tip: float) -> void:
	var centre := _wl(at)
	var inner_x := half.x - 0.55
	var inner_z := half.y - 0.55
	var ring := _lpoly([
		[at.x - inner_x, at.y - half.y], [at.x + inner_x, at.y - half.y],
		[at.x + half.x, at.y - inner_z], [at.x + half.x, at.y + inner_z],
		[at.x + inner_x, at.y + half.y], [at.x - inner_x, at.y + half.y],
		[at.x - half.x, at.y + inner_z], [at.x - half.x, at.y - inner_z],
	])
	var shoulder := PackedVector2Array()
	var neck := PackedVector2Array()
	for corner in ring:
		shoulder.append(centre.lerp(corner, 0.72))
		neck.append(centre.lerp(corner, 0.15))
	_prism(ring, foot, _g + eave, NAW_PLASTER, Color.TRANSPARENT)
	_frustum(ring, _g + eave, shoulder, _g + lerpf(eave, crown, 0.55), NAW_COPPER)
	_frustum(shoulder, _g + lerpf(eave, crown, 0.55), neck, _g + crown, NAW_COPPER)
	_pyramid(neck, _g + crown, _g + tip, NAW_COPPER.darkened(0.15))
	for i: int in [2, 0 if at.y < 0.0 else 4]:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var bays := kit_rhythm(0.0, width, [-0.9, 1, -0.9])
		kit_night("public_dark", eave)
		kit_casements(bays, [_g + 2.08, _g + eave - 4.25], 1.68, 0.58, NAW_FRAME, NAW_GLASS,
				Bars.MULLION if i == 4 else Bars.NONE, false)
		if at.y < 0.0:
			var at_face := _w(bays[0], 0.055)
			_mode = _lit(bays[0], _g + eave - 1.22)
			_disc(Vector3(at_face.x, _g + eave - 1.22, at_face.y), Vector3(_b.x, 0.0, _b.y), 0.43, 8, NAW_FRAME)
			_mode = M_STONE
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


func _nawiedzenia_belfry(foot: float) -> void:
	var plinth := _lpoly([[-6.20, 10.95], [3.47, 10.95], [3.37, 19.53],
		[2.95, 20.50], [-5.08, 20.59], [-6.13, 19.55]])
	var shaft := _lpoly([[-5.98, 10.98], [3.29, 10.98], [3.23, 19.57],
		[2.92, 19.88], [-5.31, 19.98], [-5.96, 19.59]])
	_prism(plinth, foot, _g + 1.3, NAW_BRICK, Color.TRANSPARENT)
	_frustum(plinth, _g + 1.3, shaft, _g + 4.0, NAW_BRICK)
	var south := _b
	var west := -_a
	for i in shaft.size():
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var out := _out(shaft, a, b)
		var lit_side := out.dot(south) > 0.75 or out.dot(west) > 0.75
		if lit_side:
			kit_flood(FLOOD_WARM)
		_wall(a, b, _g + 4.0, _g + 26.40, out, NAW_BRICK)
		var width := kit_front_out(a, b, out)
		if width > 6.5:
			_nawiedzenia_belfry_face(width, lit_side, out.dot(-south) > 0.75)
		_flood = false

	# The tower's saddle is transverse to the nave.
	kit_front(NAW_CENTRE, NAW_CENTRE + south)
	_gable(19.92, 10.98, 1.36, 4.72, _g + 26.4, 6.20, NAW_BRICK, NAW_TILE.darkened(0.14))
	kit_flood(FLOOD_WARM)
	_nawiedzenia_gable_steps(20.07, 1.36, _g + 26.4, 4.72, 6.20, 6)
	_flood = false
	_nawiedzenia_gable_steps(10.84, 1.36, _g + 26.4, 4.72, 6.20, 6)
	for side: float in [-1.0, 1.0]:
		var u := 20.30 if side > 0.0 else 10.61
		var out := south * side
		var width := kit_front_out(_w(u, -3.31), _w(u, 6.03), out)
		if side > 0.0:
			kit_flood(FLOOD_WARM)
		for bay in kit_rhythm(1.06, width - 1.06, [0.8, 1, 1.05, 1, 1.05, 1, 0.8]):
			var rise := 3.64 - absf(bay - width * 0.5) * 0.92
			kit_lesenes(bay - 0.23, bay + 0.23, _g + 26.7, _g + 26.7 + rise, 1, NAW_BUFF, 0.42)
		_flood = false
		kit_front(NAW_CENTRE, NAW_CENTRE + south)


func _nawiedzenia_belfry_face(width: float, street: bool, church_side: bool) -> void:
	var lower := kit_rhythm(0.0, width, [-0.82, 1, 1, -0.82])
	var middle := kit_rhythm(0.0, width, [-0.9, 1, -0.9])[0]
	# The openings in the bell stage are in shadow, even on the floodlit faces.
	var washed := _flood
	_flood = false
	var recess := NAW_FRAME.darkened(0.29)
	if church_side:
		for bay in lower:
			_kquad(bay - 0.41, bay + 0.41, _g + 12.1, _g + 16.0, 0.06, recess)
	else:
		for bay in lower:
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.46, _g + 12.1, _g + 16.26,
					recess, 0.075, M_STONE)
	_lancet_panel(_w(middle, 0.0), _a, _b, 0.63, _g + 19.1, _g + 21.54,
			recess, 0.075, M_STONE)
	_flood = washed
	var vents := kit_rhythm(0.72, width - 0.72, [0.9, 0.82, -0.42, 0.93, 0.9])
	for i in vents.size():
		var fill := NAW_BUFF if i != 2 else NAW_FRAME
		var bay := vents[i]
		_kquad(bay - 0.40, bay + 0.40, _g + 24.4, _g + 25.68, 0.055, fill)
	kit_shade(0.09, width - 0.09, _g + 26.09, 0.20, NAW_BRICK)
	if street:
		kit_lesenes(0.55, width - 0.55, _g + 6.5, _g + 16.48, 2, NAW_BRICK.lightened(0.18), 0.43)
		kit_shade(0.09, width - 0.09, _g + 18.48, 0.16, NAW_BUFF)


## Stepped masonry end walls stand slightly beyond the sloping roof.
func _nawiedzenia_gable_steps(u: float, v: float, y: float, half: float, rise: float, count: int) -> void:
	var step := rise / float(count)
	for i in count:
		var y0 := y + i * step
		var width := half * (1.0 - (float(i) + 0.20) / float(count))
		_lbox(u, v, 0.22, width, y0, y0 + step + (0.18 if i == count - 1 else 0.0), NAW_BRICK)
# --- Zakroczymska 1: the Franciscan church and friary (spec stygmatow.md) -------------------

const STYGMATOW_ORIGIN := Vector2(-1204.5, -2164.65)
const STYGMATOW_AXIS := Vector2(0.976, -0.218)
const STYGMATOW_WALL := Color("#e3d4b6")
const STYGMATOW_FRONT := Color("#d9c49e")
const STYGMATOW_COPPER := Color("#7b9e8a")
const STYGMATOW_HELM := Color("#526c63")
const STYGMATOW_TRIM := Color("#a49a84")
const STYGMATOW_FRAME := Color("#53443a")
const STYGMATOW_GLASS := Color("#515e63")
const STYGMATOW_FRIARY := Color("#d6bf9a")
const STYGMATOW_SASH := Color("#eee6d3")
const STYGMATOW_EAVE := 22.0
const STYGMATOW_RIDGE := 26.3
const STYGMATOW_BELFRY_TOP := 26.6


func _find_stygmatow() -> void:
	var church := _landmark("Kościół pw. Stygmatów św. Franciszka")
	if church.size() < 3:
		return
	var friary := _landmark("Klasztor Ojców Franciszkanów Konwentualnych")
	var zone: Array = [church]
	if friary.size() >= 3:
		# The OSM vertex mean and the LoD2 run centre lie in the open court.
		zone.append_array([friary, _square(_centre(friary), 1.0), _square(Vector2(-1211.8, -2192.6), 1.0)])
	_add_site("stygmatow", zone)
	sites[-1]["quiet"] = true
	sites[-1]["friary"] = friary


func _build_stygmatow(site: Dictionary) -> void:
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
	var church: PackedVector2Array = site["zone"][0]
	_g = _ground_under(church)
	_mode = M_STONE
	var foot := _g - 0.8
	var eave := _g + STYGMATOW_EAVE
	var rise := STYGMATOW_RIDGE - STYGMATOW_EAVE
	_prism(_rect(-1.45, 0.0, 20.05, 5.6), foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	_gable(18.6, -21.5, 0.0, 5.6, eave, rise, STYGMATOW_WALL, STYGMATOW_COPPER, false)
	_prism(_rect(-3.25, 0.25, 6.25, 11.85), foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	_hip(-3.25, 0.25, 6.25, 11.85, eave, rise, STYGMATOW_COPPER)
	_stygmatow_apse(foot, eave, rise)

	# The four low ranges rise up to the high nave walls and end at the transept.
	for span: Vector2 in [Vector2(-21.5, -9.5), Vector2(3.0, 17.0)]:
		for side: float in [-1.0, 1.0]:
			var inner := side * 5.6
			var outer := -11.55 if side < 0.0 else 11.7
			var u := (span.x + span.y) * 0.5
			var half := (span.y - span.x) * 0.5
			var lip := _rect(u, (inner + outer) * 0.5, half, absf(outer - inner) * 0.5)
			var shoulder := _rect(u, inner + side * 0.1, half, 0.1)
			_prism(lip, foot, _g + 13.3, STYGMATOW_WALL, Color.TRANSPARENT)
			_frustum(lip, _g + 13.3, shoulder, _g + 16.0, STYGMATOW_COPPER, STYGMATOW_COPPER)

	var front := _lpoly([[17.0, -6.9], [20.0, -6.9], [20.0, -2.6], [19.2, -2.6],
			[19.2, 2.6], [20.2, 2.6], [20.2, 7.0], [17.0, 7.0]])
	kit_flood(FLOOD_CREAM)
	_prism(front, foot, _g + 23.5, STYGMATOW_FRONT, STYGMATOW_COPPER)
	_gable(20.05, 16.7, 0.0, 5.4, _g + 23.5, 3.0, STYGMATOW_FRONT, STYGMATOW_COPPER, false)
	for v: float in [-8.8, 9.15]:
		_stygmatow_belfry(v, foot)
	_stygmatow_zakroczymska()
	_flood = false
	_stygmatow_sides()
	_collide(church)
	var friary: PackedVector2Array = site["friary"]
	if friary.size() >= 3:
		kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
		_build_stygmatow_friary(friary)


## The apse roof is a half cone meeting the end of the nave ridge.
func _stygmatow_apse(foot: float, eave: float, rise: float) -> void:
	var arc := PackedVector2Array()
	for i in range(11):
		var angle := PI * float(i) / 10.0
		arc.append(_w(-21.5 - 6.2 * sin(angle), 5.6 * cos(angle)))
	_prism(arc, foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	var spring := _w(-21.5, 0.0)
	var apex := Vector3(spring.x, eave + rise, spring.y)
	var uv := Vector2(-1.0, -1.0)
	for i in range(arc.size() - 1):
		var a := Vector3(arc[i].x, eave, arc[i].y)
		var b := Vector3(arc[i + 1].x, eave, arc[i + 1].y)
		var normal := (b - a).cross(apex - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, apex, normal, STYGMATOW_COPPER, uv, uv, uv, -1.0)
	for i: int in [1, 4, 8]:
		var width := kit_front_out(arc[i], arc[i + 1], (arc[i].lerp(arc[i + 1], 0.5) - spring).normalized())
		kit_night("public_dark")
		kit_casement(width * 0.5, _g + 16.85, 3.1, 0.66, STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.MULLION, false)
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)


## Square belfry with the swollen copper helm, lantern and needle seen above Zakroczymska.
func _stygmatow_belfry(v: float, foot: float) -> void:
	var u := 19.0
	var top := _g + STYGMATOW_BELFRY_TOP
	var centre := _w(u, v)
	var lower := _rect(u, v, 2.4, 2.4)
	var upper := _rect(u, v, 2.16, 2.16)
	kit_flood(FLOOD_CREAM)
	_prism(lower, foot, _g + 16.4, STYGMATOW_FRONT, Color.TRANSPARENT)
	_frustum(lower, _g + 16.4, upper, _g + 16.8, STYGMATOW_FRONT)
	_prism(upper, _g + 16.8, top, STYGMATOW_FRONT, Color.TRANSPARENT)
	_prism(_rect(u, v, 2.32, 2.32), top, top + 0.45, STYGMATOW_WALL, STYGMATOW_HELM)
	_flood = false
	var base := _circle(centre, 2.48, 8)
	var belly := _circle(centre, 2.12, 8)
	var shoulder := _circle(centre, 1.68, 8)
	var neck := _circle(centre, 0.95, 8)
	_frustum(base, top + 0.45, belly, _g + 28.35, STYGMATOW_HELM)
	_frustum(belly, _g + 28.35, shoulder, _g + 29.85, STYGMATOW_HELM)
	_frustum(shoulder, _g + 29.85, neck, _g + 30.75, STYGMATOW_HELM)
	_prism(neck, _g + 30.75, _g + 33.1, STYGMATOW_HELM.darkened(0.25), Color.TRANSPARENT)
	var lantern_cap := _circle(centre, 1.28, 8)
	var spire := _circle(centre, 0.61, 8)
	_frustum(neck, _g + 33.1, lantern_cap, _g + 33.55, STYGMATOW_HELM)
	_frustum(lantern_cap, _g + 33.55, spire, _g + 34.55, STYGMATOW_HELM)
	_pyramid(spire, _g + 34.55, _g + 37.0, STYGMATOW_HELM)
	for edge: int in [0, 2, 4, 6]:
		var width := kit_front_out(neck[edge], neck[edge + 1], _out(neck, neck[edge], neck[edge + 1]))
		kit_lesenes(0.07, width - 0.07, _g + 30.82, _g + 33.05, 1, STYGMATOW_COPPER, 0.16)
	kit_flood(FLOOD_CREAM)
	# Rear and outer return of each belfry, above the nave-side sheds.
	for edge: int in [3, 0 if v < 0.0 else 2]:
		var next := (edge + 1) % upper.size()
		var width := kit_front_out(upper[edge], upper[next], _out(upper, upper[edge], upper[next]))
		kit_night("public_dark")
		kit_gateway(width * 0.5, _g + 18.3, 4.65, 1.02, STYGMATOW_TRIM)
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)


## Two orders on the three street axes. The outer bays stand proud of the main portal.
func _stygmatow_zakroczymska() -> void:
	var front := _w(19.2, 12.175)
	kit_front(front, front - _b * 24.0)
	kit_flood(FLOOD_CREAM)
	kit_night("public_dark")
	var bays := kit_rhythm(0.0, 24.0, [1, 2, 1])
	var centre := bays[1]
	var order := STYGMATOW_TRIM.lightened(0.53)
	kit_door(centre, _g + 0.65, 4.1, 1.32, STYGMATOW_TRIM, STYGMATOW_FRAME, true)
	kit_pediment(centre, 1.84, _g + 5.55, 0.76, order, STYGMATOW_TRIM, 0.22)
	kit_tenement_window(centre, _g + 14.15, 5.15, 1.17, STYGMATOW_FRAME,
			STYGMATOW_TRIM, Head.ARCH, STYGMATOW_GLASS, Bars.MULLION)
	kit_ledge(centre - 2.42, centre + 2.08, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
	kit_face(0.85)
	kit_pediment(centre - 0.18, 5.35, _g + 23.5, 2.96, order, STYGMATOW_COPPER, 0.1, STYGMATOW_FRONT)
	kit_face(0.98)
	kit_casement(centre - 0.18, _g + 23.85, 0.97, 0.5, STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.NONE, false)
	for panel: Vector3 in [Vector3(5.28, 9.55, 1.0), Vector3(14.79, 19.03, 0.8)]:
		kit_face(panel.z)
		kit_lesenes(panel.x + 0.13, panel.y - 0.13, _g + 1.5, _g + 12.0, 2, order, 0.53)
		kit_lesenes(panel.x + 0.23, panel.y - 0.23, _g + 12.72, _g + 22.7, 2, order, 0.43)
		kit_ledge(panel.x, panel.y, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
		kit_shade(panel.x, panel.y, _g + 23.35, 0.48, STYGMATOW_FRONT)
	for bay: float in [bays[0], bays[2]]:
		kit_face(2.2)
		kit_gateway(bay, _g + 0.62, 2.55, 0.72, STYGMATOW_TRIM)
		kit_gateway(bay, _g + 4.68, 3.25, 0.65, STYGMATOW_TRIM)
		kit_lesenes(bay - 2.25, bay + 2.25, _g + 1.5, _g + 12.0, 2, order, 0.47)
		kit_ledge(bay - 2.36, bay + 2.36, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
		kit_face(1.96)
		kit_tenement_window(bay, _g + 18.3, 4.65, 1.02, STYGMATOW_FRAME,
				STYGMATOW_TRIM, Head.ARCH, STYGMATOW_GLASS, Bars.NONE)
		kit_lesenes(bay - 1.91, bay + 1.91, _g + 17.1, _g + 25.6, 2, order, 0.42)
		kit_shade(bay - 2.04, bay + 2.04, _g + 26.46, 0.55, STYGMATOW_FRONT)


## Two clerestory bays, a wider transept opening, then two bays and a blind margin at the tower.
func _stygmatow_sides() -> void:
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
	var rows: Array = []
	for side: float in [-1.0, 1.0]:
		var nave := 5.6 * side
		var crossing := -11.6 if side < 0.0 else 12.1
		rows.append([_w(-21.15, nave), _w(-9.75, nave), _b * side, [1, 1], 2.9, 0.68])
		rows.append([_w(-9.25, crossing), _w(2.75, crossing), _b * side, [1.4], 3.1, 0.98])
		rows.append([_w(3.2, nave), _w(16.95, nave), _b * side,
				[1, 1, -0.65] if side > 0.0 else [-0.65, 1, 1], 2.9, 0.68])
	var south_aisles := _lpoly([[-21.25, 11.7], [-9.75, 11.7], [3.2, 11.7], [16.8, 11.7]])
	for row: Array in rows:
		var width := kit_front_out(row[0], row[1], row[2])
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, width, row[3]), [_g + 16.7], row[4], row[5],
				STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.MULLION, false)
		kit_shade(0.0, width, _g + STYGMATOW_EAVE - 0.06, 0.34, STYGMATOW_WALL)
	for i: int in [0, 2]:
		var width := kit_front(south_aisles[i], south_aisles[i + 1])
		kit_night("public_dark")
		for bay: float in kit_rhythm(0.0, width, [1, 1]):
			if i == 0:
				kit_casement(bay, _g + 8.55, 2.1, 0.74, STYGMATOW_FRAME,
						STYGMATOW_GLASS, Bars.MULLION, false)
			else:
				kit_gateway(bay, _g + 8.55, 1.8, 0.74, STYGMATOW_TRIM)
		kit_shade(0.0, width, _g + 13.25, 0.28, STYGMATOW_WALL)


func _build_stygmatow_friary(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	var wall := STYGMATOW_FRIARY
	var tile := Color("#a05a49")
	var eave := _g + 9.5
	var foot := _g - 0.8
	# The back and two side ranges leave the court open to the church's north wall.
	_prism(_rect(-1.1, -41.25, 20.45, 5.6), foot, eave, wall, Color.TRANSPARENT)
	_hip(-1.1, -41.25, 20.45, 5.6, eave, 4.3, tile)
	for range_plan: Vector4 in [Vector4(-16.05, -25.8, 5.5, 14.36), Vector4(13.65, -25.95, 5.75, 14.5)]:
		_prism(_rect(range_plan.x, range_plan.y, range_plan.z, range_plan.w), foot, eave, wall, Color.TRANSPARENT)
		_hip(range_plan.x, range_plan.y - 1.7, range_plan.z, range_plan.w + 1.7, eave, 4.3, tile)
	var court_cover := _rect(5.2, -31.8, 2.9, 4.6)
	var cover := Color("#737d73")
	_prism(court_cover, foot, _g + 8.6, wall.darkened(0.08), Color.TRANSPARENT)
	_hip(5.2, -31.8, 2.9, 4.6, _g + 8.6, 0.65, cover)
	_collide(outline)
	_stygmatow_friary_faces()


func _stygmatow_friary_faces() -> void:
	var outer := _lpoly([[19.4, -39.95], [19.4, -11.55], [-21.55, -11.44], [-21.55, -40.16],
			[-21.55, -46.85], [19.35, -46.85], [19.35, -40.0]])
	var court := _lpoly([[-10.55, -11.5], [-10.55, -35.65], [7.9, -35.65],
			[7.9, -27.15], [7.9, -11.55]])
	var width := kit_front(outer[1], outer[0])
	kit_night("public_dark")
	var street := kit_rhythm(0.55, width - 0.55, [1, 1.15, 1, 1, 1, 1, 1, 1])
	kit_casements(street, [_g + 2.1, _g + 5.55], 2.26, 0.59, STYGMATOW_SASH,
			STYGMATOW_GLASS, Bars.CROSS, false, Color.TRANSPARENT, [Vector2i(1, 0)])
	kit_gateway(street[1], _g + 0.55, 2.72, 0.76, STYGMATOW_TRIM)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	kit_shade(0.1, width - 0.1, _g + 5.2, 0.18, STYGMATOW_FRIARY)
	width = kit_front(outer[3], outer[2])
	kit_night("public_dark")
	var lane := kit_rhythm(0.5, width - 0.55, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(lane, [_g + 2.0, _g + 5.46], 2.23, 0.59, STYGMATOW_SASH,
			STYGMATOW_GLASS, Bars.NONE, false)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	width = kit_front(outer[5], outer[4])
	kit_night("public_dark")
	kit_panes(_spread(1.5, width - 1.5, 12), [_g + 2.25, _g + 5.6], 1.12, 2.02, STYGMATOW_GLASS)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	width = kit_front(outer[6], outer[5])
	kit_night("public_dark")
	kit_panes(_spread(1.25, width - 1.25, 2), [_g + 2.25, _g + 5.6], 1.12, 2.02, STYGMATOW_GLASS)
	for edge: int in [0, 1, 3]:
		width = kit_front(court[edge], court[edge + 1])
		kit_night("public_dark")
		kit_panes(_spread(1.6, width - 1.6, roundi(width / 3.0)), [_g + 1.95, _g + 5.5],
				1.08, 2.0, STYGMATOW_GLASS)


# --- Zakroczymska 6: Pałac Sapiehów (spec palac_sapiehow.md) --------------------------------

const SAPIEHOW_ORIGIN := Vector2(-1209.0, -2280.0)
const SAPIEHOW_AXIS := Vector2(0.337, 0.942)
const SAPIEHOW_WALL := Color("#dcc2a6")
const SAPIEHOW_WING := Color("#d2b598")
const SAPIEHOW_METAL := Color("#818b84")
const SAPIEHOW_TILE := Color("#aa5947")
const SAPIEHOW_TRIM := Color("#ad947b")
const SAPIEHOW_FRAME := Color("#f4eee3")
const SAPIEHOW_GLASS := Color("#60717a")
const SAPIEHOW_ENTRY := Color("#634334")


func _find_palac_sapiehow() -> void:
	var outline := _landmark("Pałac Sapiehów")
	if outline.size() < 3:
		return
	# The concave palace outline excludes its own OSM centre and the north LoD2 run's centre.
	_add_site("palac_sapiehow", [outline, _square(_centre(outline), 1.0), _square(Vector2(-1191.0, -2277.8), 1.0)])
	sites[-1]["quiet"] = true


func _build_palac_sapiehow(site: Dictionary) -> void:
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var foot := _g - 0.8
	_sapiehow_corps(foot)
	var eave := _g + 10.4
	_sapiehow_north_range(foot, eave)
	# Tile roofs meet their crosswings above the eaves. The forecourt between the links stays open.
	# Each range is given as (u, v, half-length, half-depth).
	for wing: Vector4 in [Vector4(-41.9, -17.68, 5.5, 5.03),
			Vector4(17.2, -7.85, 4.65, 6.85), Vector4(60.4, -8.1, 4.6, 6.8),
			Vector4(76.3, -7.3, 11.25, 5.85)]:
		_prism(_rect(wing.x, wing.y, wing.z, wing.w), foot, eave, SAPIEHOW_WING, Color.TRANSPARENT)
		_hip(wing.x, wing.y, wing.z, wing.w, eave, 4.4, SAPIEHOW_TILE)
	var axis := _a
	_a = _b
	_b = -axis
	_gable(-0.52, -6.8, 2.6, 2.65, eave, 3.65, SAPIEHOW_WING, SAPIEHOW_TILE, false)
	for u: float in [65.85, 84.4]:
		_gable(-1.37, -6.1, -u, 2.8, eave, 3.95, SAPIEHOW_WING, SAPIEHOW_TILE, false)
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	_collide(outline)
	_sapiehow_street_wings()
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	_sapiehow_garden_faces()
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	_sapiehow_court_front()
	_flood = false


## The street wall steps back before the north connector, under one continuous tile roof.
func _sapiehow_north_range(foot: float, eave: float) -> void:
	var body := _lpoly([[-47.35, -12.65], [12.65, -12.65], [12.65, -2.0], [-0.8, -2.0],
			[-0.8, -0.65], [-47.35, -0.65]])
	var ridge := _lpoly([[-41.3, -6.9], [7.1, -7.45], [7.1, -7.15], [-0.8, -7.15],
			[-0.83, -6.6], [-41.3, -6.6]])
	_prism(body, foot, eave, SAPIEHOW_WING, Color.TRANSPARENT)
	_slope(body, _inset_ring(body, -0.11), eave, ridge, eave + 4.4, SAPIEHOW_TILE)
	_cap(ridge, eave + 4.4, SAPIEHOW_TILE)
	kit_night("public_dark")
	kit_dormer(_w(-23.0, -10.9), -_b, eave + 1.34, SAPIEHOW_TILE, SAPIEHOW_FRAME, SAPIEHOW_GLASS)
	for u: float in [-32.2, -9.1]:
		kit_chimney(u, -6.92, eave + 3.95, 1.1, SAPIEHOW_TRIM, 0.7)


## A low mansard follows the recessed court line and the two projecting hipped end pavilions.
func _sapiehow_corps(foot: float) -> void:
	var body := _lpoly([[12.8, -30.7], [65.1, -30.7], [65.1, -14.8], [55.85, -14.8],
			[51.8, -14.8], [48.2, -18.5], [29.7, -18.5], [25.5, -14.5], [12.8, -14.5]])
	var eave := _g + 14.3
	var run := 0.0
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		if i >= 2 and i <= 7:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, foot, eave, _out(body, a, b), SAPIEHOW_WALL, run)
		_flood = false
		run += a.distance_to(b)
	var skirt := _inset_ring(body, -0.16)
	var shoulder := _inset_ring(body, 0.85)
	var ridge := _lpoly([[19.0, -24.1], [59.1, -24.1], [59.1, -22.2], [55.8, -22.2],
			[53.0, -22.2], [49.5, -23.5], [28.4, -23.5], [24.5, -22.1], [19.0, -22.1]])
	_slope(body, skirt, eave, shoulder, _g + 15.3, SAPIEHOW_METAL.darkened(0.09))
	_slope(body, shoulder, _g + 15.3, ridge, _g + 17.4, SAPIEHOW_METAL)
	_cap(ridge, _g + 17.4, SAPIEHOW_METAL)

	var risalit := _rect(39.0, -18.5, 5.0, 0.68)
	kit_flood(FLOOD_CREAM)
	_prism(risalit, foot, eave, SAPIEHOW_WALL.lightened(0.05), Color.TRANSPARENT)
	# The front and garden crowns stand across the main roof axis.
	var axis := _a
	var cross := _b
	_a = cross
	_b = -axis
	_gable(-17.72, -21.4, -39.0, 5.25, eave, 3.5, SAPIEHOW_WALL, SAPIEHOW_METAL, false)
	_flood = false
	_gable(-30.82, -27.7, -39.0, 3.8, eave, 2.5, SAPIEHOW_WALL, SAPIEHOW_METAL, false)
	_a = axis
	_b = cross
	# The sculptural group is small at driving scale. Keep its three stone silhouettes.
	var crest := SAPIEHOW_TRIM.lightened(0.32)
	_lbox(39.0, -18.48, 0.45, 0.32, _g + 17.55, _g + 18.36, crest)
	_pyramid(_rect(39.0, -18.48, 0.4, 0.29), _g + 18.36, _g + 18.86, crest)
	for u: float in [34.38, 43.62]:
		_frustum(_rect(u, -18.08, 0.34, 0.26), eave + 0.1, _rect(u, -18.08, 0.2, 0.16),
				eave + 1.43, crest, crest)
	for u: float in [20.4, 29.1, 34.3, 45.3, 51.8, 59.0]:
		_lbox(u, -23.7, 0.38, 0.4, _g + 16.55, _g + 18.45, SAPIEHOW_WALL.darkened(0.18), M_STONE, SAPIEHOW_METAL)


## Five groups of three bays. The angled shoulders each take two bays and their recess takes one.
func _sapiehow_court_front() -> void:
	var edges := _lpoly([[12.95, -14.5], [25.4, -14.5], [25.55, -14.55], [29.65, -18.45],
			[29.85, -18.5], [34.0, -18.5], [34.02, -17.82], [43.98, -17.82],
			[44.0, -18.5], [48.1, -18.5], [48.25, -18.45], [51.75, -14.85],
			[51.9, -14.8], [64.95, -14.8]])
	var rhythms := [[1, 1, 1], [1, 1], [1], [1, 1.25, 1], [1], [1, 1], [1, 1, 1]]
	kit_flood(FLOOD_CREAM)
	for face in rhythms.size():
		var width := kit_front(edges[face * 2], edges[face * 2 + 1])
		kit_night("public_dark")
		var bays := kit_rhythm(0.42, width - 0.42, rhythms[face])
		var skip: Array = []
		if face == 0:
			skip = [Vector2i(0, 0), Vector2i(1, 0)]
		elif face == 3:
			skip = [Vector2i(1, 0)]
		elif face == 6:
			skip = [Vector2i(1, 0), Vector2i(2, 0)]
		kit_casements(bays, [_g + 1.65], 2.8, 0.72, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
				Bars.CROSS, true, Color.TRANSPARENT, skip)
		kit_casements(bays, [_g + 11.07], 1.83, 0.62, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION)
		for i in bays.size():
			var head := Head.ARCH if face == 3 and i == 1 else Head.HOOD
			var half_window := 0.56 if face in [1, 5] else 0.77
			kit_tenement_window(bays[i], _g + 5.9, 3.0, half_window, SAPIEHOW_FRAME,
					SAPIEHOW_TRIM.lightened(0.10), head, SAPIEHOW_GLASS, Bars.CROSS)
		kit_shade(0.03, width - 0.03, _g + 4.98, 0.28, SAPIEHOW_WALL)
		kit_shade(0.03, width - 0.03, _g + 10.47, 0.25, SAPIEHOW_WALL)
		kit_shade(0.03, width - 0.03, _g + 14.12, 0.46, SAPIEHOW_WALL)
		if face in [0, 3, 6]:
			kit_lesenes(0.3, width - 0.3, _g + 5.13, _g + 10.21, 2, SAPIEHOW_TRIM, 0.46)
		if face == 3:
			_sapiehow_entrance(width, bays[1])


func _sapiehow_entrance(width: float, door: float) -> void:
	kit_door(door, _g + 1.0, 3.38, 1.14, SAPIEHOW_TRIM.lightened(0.14), SAPIEHOW_ENTRY, true)
	kit_ledge(door - 1.59, door + 1.59, _g + 0.49, 0.24, SAPIEHOW_TRIM, 1.05)
	kit_ledge(door - 1.42, door + 1.42, _g + 0.73, 0.23, SAPIEHOW_TRIM, 0.70)
	kit_balcony_run(door - 1.32, door + 1.32, _g + 5.54, Rail.SCREEN,
			Color("#53463b"), SAPIEHOW_TRIM, 0.92)
	kit_ledge(0.0, width, _g + 13.83, 0.32, SAPIEHOW_TRIM.lightened(0.18), 0.28)
	kit_face(0.1)
	kit_pediment(door, 5.23, _g + 14.31, 3.48, SAPIEHOW_TRIM.lightened(0.28),
			SAPIEHOW_METAL, 0.12, SAPIEHOW_WALL.darkened(0.14))


## Window groups along Zakroczymska. The six middle bays of the north range cross the wall jog.
func _sapiehow_street_wings() -> void:
	var edges := _lpoly([[-47.25, -0.65], [-33.05, -0.65], [-33.05, -0.65], [-8.0, -0.65],
			[-8.0, -0.65], [-0.9, -0.65], [-0.7, -2.0], [12.48, -2.0],
			[12.65, -1.0], [21.8, -1.0], [55.85, -1.3], [64.93, -1.3],
			[65.15, -1.45], [81.1, -1.45], [81.1, -1.45], [87.46, -1.45]])
	var rhythms := [[1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1], [1, 1, 1],
			[1, 1.25, 1], [1, 1.25], [1, 1, 1, 1, 1], [1, 1]]
	for face in rhythms.size():
		var width := kit_front(edges[face * 2], edges[face * 2 + 1])
		kit_night("public_dark")
		var bays := kit_rhythm(0.24, width - 0.24, rhythms[face])
		var door := 1 if face in [4, 5] else -1
		kit_casements(bays, [_g + 2.0, _g + 5.7], 2.37, 0.62, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
				Bars.MULLION, true, Color.TRANSPARENT, [Vector2i(door, 0)])
		if door >= 0:
			kit_gateway(bays[door], _g + 0.86, 2.96, 0.86, SAPIEHOW_TRIM, false)
		kit_shade(0.013, width - 0.013, _g + 4.98, 0.21, SAPIEHOW_WING)
		kit_shade(0.013, width - 0.013, _g + 10.24, 0.38, SAPIEHOW_WING)
		if face in [2, 6, 7]:
			kit_face(0.15 if face == 2 else 0.1)
			var crown := bays[-1] if face == 2 else (0.85 if face == 6 else width * 0.55)
			kit_casement(crown, _g + 10.75, 1.32, 0.53, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
					Bars.NONE, false, SAPIEHOW_TRIM)


## Smaller windows on the garden wall, wing returns and the short walls of the forecourt.
func _sapiehow_garden_faces() -> void:
	var garden := _lpoly([[65.1, -30.7], [12.8, -30.7], [12.8, -14.5], [65.1, -14.8]])
	var wings := _lpoly([[-0.85, -12.65], [-35.5, -12.65], [-36.4, -12.65], [-36.4, -22.71],
			[-47.4, -22.71], [-47.35, -0.65], [87.55, -1.45], [87.55, -13.15],
			[87.55, -13.15], [65.05, -13.15], [21.85, -1.0], [21.85, -14.7],
			[55.8, -14.9], [55.8, -1.30]])
	var width := kit_front(garden[0], garden[1])
	kit_night("public_dark")
	var rear := _spread(2.6, width - 2.6, 15)
	kit_panes(rear, [_g + 1.65, _g + 11.16], 1.34, 1.85, SAPIEHOW_GLASS)
	kit_casements(rear, [_g + 5.85], 3.15, 0.71, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION, true)
	for y: float in [4.98, 10.47, 14.12]:
		kit_shade(0.08, width - 0.08, _g + y, 0.28, SAPIEHOW_WALL)
	for face: int in [0, 1]:
		width = kit_front(garden[1 + 2 * face], garden[(2 + 2 * face) % garden.size()])
		kit_night("public_dark")
		kit_panes(_spread(2.1, width - 2.1, 4), [_g + 5.85, _g + 11.16], 1.13, 1.86, SAPIEHOW_GLASS)
		kit_shade(0.08, width - 0.08, _g + 14.12, 0.3, SAPIEHOW_WALL)
	for face in 7:
		width = kit_front(wings[2 * face], wings[2 * face + 1])
		kit_night("public_dark")
		var rows := [_g + 2.1, _g + 5.85]
		if face == 2:
			# The north street return has three sash axes and a blind stretch at the corner.
			var return_bays := kit_rhythm(0.65, width - 0.65, [-0.55, 1, 1, 1, -2.2])
			kit_casements(return_bays, rows, 2.18, 0.56, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION)
		else:
			kit_panes(_spread(1.65, width - 1.65, maxi(2, roundi(width / 3.15))), rows, 1.12, 2.18, SAPIEHOW_GLASS)
		kit_shade(0.06, width - 0.06, _g + 10.25, 0.3, SAPIEHOW_WING)
# --- Polska Wytwórnia Papierów Wartościowych (docs/landmarks/specs/pwpw.md) ------------------

const PWPW_ORIGIN := Vector2(-1246.0, -2420.0)
const PWPW_AXIS := Vector2(0.969, -0.247)
const PWPW_DATUM := Vector2(-1236.4, -2383.7)
const PWPW_WALL := Color("#d4ccba")  # warm stone in the Sanguszki street photos
const PWPW_ROOF := Color("#626870")  # grey membrane in the 3D top view
const PWPW_PLANT := Color("#92958e")
const PWPW_BARREL := Color("#46545e")
const PWPW_PLINTH := Color("#978074")
const PWPW_BASE := Color("#8d7e6d")  # dark brown-grey panels at the foot of the works
const PWPW_FRAME := Color("#434947")
const PWPW_GLASS := Color("#526571")
const PWPW_RECEPTION_GLOW := Color("#e5c996")
const PWPW_STAIR_GLOW := Color("#e6dac2")

## Mapped part centres from massing_parts.py. Roof datums are measured up from PWPW_DATUM so
## the roofs of joined wings stay aligned across the slope. The two detached parts use local grade.
const PWPW_EAVES := {
	Vector2i(-1213, -2412): 17.2,  # north-west street range
	Vector2i(-1236, -2384): 20.0,  # west return at Zakroczymska
	Vector2i(-1203, -2364): 20.3,  # south-west range with the lower street projection
	Vector2i(-1188, -2396): 12.4,  # low west service hall
	Vector2i(-1176, -2437): 15.1,  # north-west side of the centre projection
	Vector2i(-1153, -2450): 21.7,  # projecting Sanguszki range
	Vector2i(-1161, -2427): 21.4,  # west spine of the centre court
	Vector2i(-1153, -2403): 20.5,  # foot of the west spine
	Vector2i(-1132, -2426): 21.4,  # east spine of the centre court
	Vector2i(-1126, -2410): 20.5,  # foot of the east spine
	Vector2i(-1136, -2390): 20.5,  # Wójtowska range against the centre court
	Vector2i(-1112, -2393): 24.0,  # Wójtowska stair block
	Vector2i(-1108, -2404): 17.8,  # connector to the east hall
	Vector2i(-1083, -2410): 17.8,  # east hall supporting the setback roof
	Vector2i(-1101, -2458): 17.2,  # long north-east street range
	Vector2i(-1071, -2464): 13.5,  # north half of the east return
	Vector2i(-1062, -2427): 13.5,  # south half of the east return
	Vector2i(-1112, -2439): 14.2,  # two-level attachment at the north end of the east court
	Vector2i(-1121, -2423): 4.7,   # small east court lean-to
	Vector2i(-1121, -2477): 6.4,   # reception above its own grade
	Vector2i(-1055, -2422): 4.4,   # low shed above its own grade
}

## [lower roof datum, plan limits of the upper piece] for the mapped outlines with two levels.
const PWPW_STEPS := {
	Vector2i(-1203, -2364): [15.6, Rect2(-5.0, -66.4, 85.0, 22.0)],
	Vector2i(-1236, -2384): [17.6, Rect2(1.8, -49.0, 14.0, 23.0)],
	Vector2i(-1153, -2450): [8.2, Rect2(75.0, -0.1, 47.0, 15.0)],
	Vector2i(-1153, -2403): [5.0, Rect2(74.0, -46.0, 12.8, 14.0)],
	Vector2i(-1136, -2390): [5.0, Rect2(75.0, -65.0, 45.0, 20.6)],
	Vector2i(-1112, -2393): [17.8, Rect2(120.1, -63.0, 6.0, 12.0)],
	Vector2i(-1108, -2404): [5.0, Rect2(125.0, -62.0, 14.0, 22.0)],
	Vector2i(-1112, -2439): [5.0, Rect2(118.0, -11.5, 26.0, 10.0)],
}

const PWPW_DETACHED := [Vector2i(-1121, -2477), Vector2i(-1055, -2422)]

## Bay groups on the simplified OSM edges. A negative width reserves a blank pier.
## The stepped end walls have their own eaves where the high part is set back.
const PWPW_STREET_FACES := {
	Vector2i(-1213, -2412): [
		{"edge": 5, "bays": [-0.6, 1, 1, 1, 1, 1, 1, -0.38, 1, 1, 1, 1, 1, 1, -0.7],
			"tiers": 3, "attic": true, "dressed": true},
		{"edge": 3, "bays": [-0.65, 1, -0.45], "tiers": 3, "attic": true},
	],
	Vector2i(-1236, -2384): [
		{"edge": 3, "bays": [-0.5, 1, 1, 1, 1, 1, -0.65],
			"tiers": 3, "attic": true, "dressed": true, "eave": 17.6},
	],
	Vector2i(-1203, -2364): [
		{"edge": 2, "bays": [1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1], "tiers": 4},
		{"edge": 7, "bays": [-1.2, 0.8, -0.7], "tiers": 2, "eave": 15.6},
	],
	Vector2i(-1153, -2450): [
		{"edge": 5, "bays": [-1.35, 0.65, -0.55], "tiers": 3, "attic": true},
		{"edge": 6, "bays": [-0.3, 1, 1, 1, 1, -0.3],
			"tiers": 4, "attic": true, "dressed": true, "entry": true, "base_lights": true},
		{"edge": 8, "bays": [-1], "tiers": 0},
		{"edge": 10, "bays": [-0.25, 0.6, -0.25], "tiers": 3, "attic": true},
	],
	Vector2i(-1136, -2390): [
		{"edge": 14, "bays": [1, 1, 1, 1, 1, 1, 1, 1, -0.4], "tiers": 4, "base_lights": true},
	],
	Vector2i(-1108, -2404): [
		{"edge": 2, "bays": [1], "tiers": 3},
		{"edge": 6, "bays": [1], "tiers": 3},
	],
	Vector2i(-1083, -2410): [
		{"edge": 8, "bays": [-0.18, 1, -0.18], "tiers": 4, "ribbon": true},
		{"edge": 6, "bays": [-0.12, 1, -0.12], "tiers": 4, "ribbon": true},
		{"edge": 4, "bays": [-0.15, 1, -0.3], "tiers": 4, "ribbon": true},
		{"edge": 0, "bays": [-0.32, 1.2, 1, 1.15, -0.35], "tiers": 4, "ribbon": true},
	],
	Vector2i(-1101, -2458): [
		{"edge": 0, "bays": [-0.4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.48],
			"tiers": 4, "attic": true, "dressed": true},
	],
	Vector2i(-1071, -2464): [
		{"edge": 1, "bays": [-0.54, 0.48, -1], "tiers": 3, "attic": true},
		{"edge": 4, "bays": [-0.45, 1, 1, 1, 1, -0.28], "tiers": 3, "attic": true},
	],
	Vector2i(-1062, -2427): [
		{"edge": 2, "bays": [-0.34, 1, 1, 1, 1, 1, 1, -0.45], "tiers": 3, "attic": true},
	],
}

## Exposed court walls. The joined and roofed-over edges can stay plain.
const PWPW_COURT_FACES := {
	Vector2i(-1176, -2437): [3],
	Vector2i(-1161, -2427): [2, 4, 6],
	Vector2i(-1132, -2426): [3, 5],
	Vector2i(-1126, -2410): [0, 2],
	Vector2i(-1101, -2458): [4, 5],
	Vector2i(-1071, -2464): [6],
	Vector2i(-1062, -2427): [0],
	Vector2i(-1112, -2439): [8],
}


func _find_pwpw() -> void:
	var outlines := {}
	for bld: Dictionary in data.get("buildings", []):
		if bld.get("kind", "") not in ["industrial", "office", "outbuilding"]:
			continue
		var ring := _pts(bld["p"])
		var centre := Vector2i(_centre(ring).round())
		if ring.size() >= 3 and PWPW_EAVES.has(centre):
			outlines[centre] = ring
	# Earlier maps have no works here. The outline set comes through SITE_AREAS on a sector build.
	if outlines.is_empty():
		return
	var zone: Array[PackedVector2Array] = []
	var ranges := {}
	for centre: Vector2i in PWPW_EAVES:
		if not outlines.has(centre):
			continue
		var ring: PackedVector2Array = outlines[centre]
		ranges[centre] = kit_ccw(_simplify(ring, 0.85))
		zone.append(ring)
		var mid := _centre(ring)
		if not Geometry2D.is_point_in_polygon(mid, ring):
			zone.append(_square(mid, 0.35))
	# GUGiK's main run encloses a court, so its bounding-box centre is outside any mapped wing.
	if outlines.has(Vector2i(-1153, -2450)):
		zone.append(_square(Vector2(-1150.01, -2411.97), 1.0))
	_add_site("pwpw", zone)
	sites[-1]["ranges"] = ranges
	sites[-1]["quiet"] = true


func _build_pwpw(site: Dictionary) -> void:
	_g = map.terrain_height(PWPW_DATUM.x, PWPW_DATUM.y)
	_mode = M_STONE
	kit_front(PWPW_ORIGIN, PWPW_ORIGIN + PWPW_AXIS)
	_b = -_b  # The roof plan uses positive v uphill toward Sanguszki.
	var ranges: Dictionary = site["ranges"]
	var raised := {}
	var eaves := {}
	for centre: Vector2i in ranges:
		var ring: PackedVector2Array = ranges[centre]
		var foot := _ground_under(ring)
		var top: float = (_g if centre not in PWPW_DETACHED else foot) + PWPW_EAVES[centre]
		eaves[centre] = top
		if PWPW_STEPS.has(centre):
			var step: Array = PWPW_STEPS[centre]
			var lower := _g + float(step[0])
			_prism(ring, foot - 0.6, lower, PWPW_WALL, PWPW_ROOF)
			for upper: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(step[1])):
				var high := kit_ccw(upper)
				_prism(high, lower, top, PWPW_WALL, PWPW_ROOF)
				raised[centre] = high
		else:
			var roof := PWPW_ROOF.darkened(0.18) if centre == Vector2i(-1121, -2477) else PWPW_ROOF
			_prism(ring, foot - 0.6, top, PWPW_WALL, roof)
		_collide(ring)
	_pwpw_roof_masses(ranges)
	_pwpw_wall_foot()
	_pwpw_facades(ranges, raised, eaves)


## The shallow street ridges, roof plant, and the southeast hall's long barrel.
func _pwpw_roof_masses(ranges: Dictionary) -> void:
	if ranges.has(Vector2i(-1213, -2412)):
		_hip(35.2, -20.9, 37.8, 5.35, _g + 17.2, 0.8, PWPW_ROOF.lightened(0.05))
	if ranges.has(Vector2i(-1101, -2458)):
		_hip(147.9, 0.1, 25.0, 4.7, _g + 17.2, 0.75, PWPW_ROOF.lightened(0.06))
	if ranges.has(Vector2i(-1188, -2396)):
		for box: Vector4 in [
			Vector4(26.0, -39.0, 8.2, 6.6), Vector4(45.7, -33.6, 9.7, 3.4),
			Vector4(49.0, -43.4, 13.0, 3.8), Vector4(68.8, -36.9, 6.2, 6.8),
		]:
			_lbox(box.x, box.y, box.z, box.w, _g + 12.4, _g + 16.0, PWPW_PLANT)
		_lbox(36.0, -34.4, 7.5, 1.2, _g + 12.4, _g + 17.1, PWPW_BARREL)
		_lbox(58.7, -43.8, 6.1, 1.7, _g + 12.4, _g + 17.5, PWPW_PLANT.darkened(0.12))
		_lbox(67.0, -36.2, 2.5, 2.1, _g + 16.0, _g + 18.5, PWPW_PLANT.lightened(0.08))
	if ranges.has(Vector2i(-1153, -2450)):
		_lbox(86.1, 7.6, 2.0, 2.8, _g + 21.7, _g + 23.0, PWPW_PLANT)
		_lbox(111.3, 6.9, 1.7, 2.7, _g + 21.7, _g + 22.7, PWPW_PLANT)
	if ranges.has(Vector2i(-1126, -2410)):
		_lbox(116.3, -41.2, 1.75, 1.9, _g + 20.5, _g + 23.4, PWPW_PLANT)
	if ranges.has(Vector2i(-1083, -2410)):
		_lbox(153.7, -49.0, 13.6, 11.9, _g + 17.8, _g + 18.7, PWPW_PLANT.lightened(0.16))
		_lbox(145.4, -56.9, 3.0, 2.0, _g + 18.7, _g + 20.1, PWPW_PLANT)
		_lbox(146.7, -41.8, 4.1, 1.8, _g + 18.7, _g + 20.4, PWPW_PLANT)
		_lbox(158.7, -49.1, 6.4, 11.3, _g + 18.7, _g + 19.5, PWPW_PLANT)
		_pwpw_barrel(158.7, -49.1, 6.25, 11.15, _g + 19.5, 3.7)
		_lbox(168.3, -48.0, 1.65, 9.4, _g + 17.8, _g + 19.6, PWPW_PLANT)
	if ranges.has(Vector2i(-1112, -2439)):
		for u: float in [151.0, 155.2, 160.6]:
			var ring := _rect(u, -14.2, 1.45, 5.35)
			var ground := _ground_under(ring)
			_prism(ring, ground - 0.2, ground + 2.45, PWPW_BARREL, PWPW_BARREL.lightened(0.16))


## Six curved roof strips between two closed, low arched ends.
func _pwpw_barrel(u: float, v: float, half_width: float, half_depth: float, y: float, rise: float) -> void:
	var south := _w(u, v - half_depth)
	var north := _w(u, v + half_depth)
	var axis := (north - south).normalized()
	var toward_north := Vector3(axis.x, 0.0, axis.y)
	var south_base := Vector3(south.x, y, south.y)
	var north_base := Vector3(north.x, y, north.y)
	for i in 6:
		var a := PI * float(i) / 6.0
		var b := PI * float(i + 1) / 6.0
		var da := Vector3(_a.x * half_width * cos(a), rise * sin(a), _a.y * half_width * cos(a))
		var db := Vector3(_a.x * half_width * cos(b), rise * sin(b), _a.y * half_width * cos(b))
		var m := (a + b) * 0.5
		var n := Vector3(_a.x * cos(m) / half_width, sin(m) / rise, _a.y * cos(m) / half_width).normalized()
		_quad(south_base + da, south_base + db, north_base + db, north_base + da, n, PWPW_BARREL)
		_tri(south_base, south_base + da, south_base + db, -toward_north, PWPW_BARREL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
		_tri(north_base, north_base + da, north_base + db, toward_north, PWPW_BARREL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


## The public-side stone plinth follows the slope and turns back toward the reception forecourt.
func _pwpw_wall_foot() -> void:
	var runs := [
		_pts([-1255.2, -2396.0, -1259.2, -2405.9, -1226.0, -2427.4, -1195.2, -2447.2,
				-1155.0, -2472.7, -1142.7, -2480.8]),
		_pts([-1138.2, -2483.7, -1127.7, -2490.8, -1100.4, -2507.9, -1086.9, -2512.0,
				-1079.0, -2511.6, -1071.0, -2508.5, -1064.1, -2502.4, -1057.8, -2494.0]),
	]
	for run: PackedVector2Array in runs:
		var edge := PackedVector3Array()
		for i in run.size():
			var p := run[i]
			var before := run[maxi(i - 1, 0)]
			var after := run[mini(i + 1, run.size() - 1)]
			var side := (after - before).normalized().orthogonal() * 0.22
			var ground: float = map.terrain_height(p.x, p.y)
			edge.append(Vector3(p.x - side.x, ground, p.y - side.y))
			edge.append(Vector3(p.x + side.x, ground, p.y + side.y))
		for i in run.size() - 1:
			var a := edge[2 * i]
			var b := edge[2 * i + 1]
			var c := edge[2 * i + 2]
			var d := edge[2 * i + 3]
			var up := Vector3.UP * 0.82
			var down := Vector3.DOWN * 0.3
			var along := (run[i + 1] - run[i]).normalized()
			var n := Vector3(along.y, 0.0, -along.x)
			_quad(a + down, c + down, c + up, a + up, -n, PWPW_PLINTH)
			_quad(b + down, d + down, d + up, b + up, n, PWPW_PLINTH)
			_quad(a + up, b + up, d + up, c + up, Vector3.UP, PWPW_PLINTH.lightened(0.09))
			var start := (a + b) * 0.5 + up
			var end := (c + d) * 0.5 + up
			var cap := Vector3.UP * 1.08
			for rail: float in [0.14, 1.01]:
				var lift := Vector3.UP * rail + n * 0.045
				var depth := Vector3.UP * 0.065
				_quad(start + lift, end + lift, end + lift + depth, start + lift + depth, -n, PWPW_FRAME)
			var length := start.distance_to(end)
			var bars := maxi(1, roundi(length / 1.85))
			for j in bars:
				var t := float(j + 0.5) / bars
				var half := 0.055 / length
				var left := start.lerp(end, t - half)
				var right := start.lerp(end, t + half)
				_quad(left, right, right + cap, left + cap, -n, PWPW_FRAME)
			var ring := PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z),
					Vector2(d.x, d.z), Vector2(c.x, c.z)])
			_collide_span(ring, minf(a.y, c.y) - 0.3, maxf(a.y, c.y) + 1.90)


func _pwpw_facades(ranges: Dictionary, raised: Dictionary, eaves: Dictionary) -> void:
	var datum := _g
	for centre: Vector2i in PWPW_STREET_FACES:
		if not ranges.has(centre):
			continue
		var ring: PackedVector2Array = ranges[centre]
		for face: Dictionary in PWPW_STREET_FACES[centre]:
			var top: float = datum + face["eave"] if face.has("eave") else eaves[centre]
			_pwpw_street(ring, face, top)
	for centre: Vector2i in PWPW_COURT_FACES:
		if not ranges.has(centre):
			continue
		for edge: int in PWPW_COURT_FACES[centre]:
			var top: float = datum + 5.0 if centre == Vector2i(-1112, -2439) else eaves[centre]
			_pwpw_court(ranges[centre], edge, top)
	# These two court faces stand on the real setback, inside their original plan edges.
	for centre: Vector2i in [Vector2i(-1153, -2450), Vector2i(-1136, -2390)]:
		if not raised.has(centre):
			continue
		var ring: PackedVector2Array = raised[centre]
		var inward := -PWPW_AXIS.normalized().orthogonal()
		if centre == Vector2i(-1136, -2390):
			inward = -inward
		var edge := _edge_facing(ring, inward, 18.0)
		if edge >= 0:
			_pwpw_court(ring, edge, eaves[centre])
	if ranges.has(Vector2i(-1213, -2412)):
		_pwpw_stair(ranges[Vector2i(-1213, -2412)], 0, eaves[Vector2i(-1213, -2412)], true)
	if ranges.has(Vector2i(-1112, -2393)):
		_pwpw_stair(ranges[Vector2i(-1112, -2393)], 0, eaves[Vector2i(-1112, -2393)], false)
	if ranges.has(Vector2i(-1121, -2477)):
		_pwpw_reception(ranges[Vector2i(-1121, -2477)], eaves[Vector2i(-1121, -2477)])
	_g = datum


## A street elevation uses the survey's bay widths, including spaces reserved for blank piers.
func _pwpw_street(ring: PackedVector2Array, face: Dictionary, top: float) -> void:
	var edge: int = face["edge"]
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, a.lerp(b, 0.5), b]))
	kit_night("industrial")
	kit_flat(0.0)  # Profile: industrial
	var rows: Array[float] = []
	for tier: int in range(int(face["tiers"]) - 1, -1, -1):
		var sill := top - 4.7 - 3.65 * tier
		if sill >= _g + 0.55:
			rows.append(sill)
	var base_top := minf(_g + 2.8, rows[0] - 0.33) if not rows.is_empty() else _g + 2.0
	_pwpw_bands(width, base_top, top)
	var rhythm: Array = face["bays"]
	var inset := minf(0.54, width * 0.12)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var units := 0.0
	for weight: float in rhythm:
		units += absf(weight)
	var unit := (width - 2.0 * inset) / units
	var index := 0
	var dressed: bool = face.get("dressed", false)
	var entry: bool = face.get("entry", false)
	var base_lights: bool = face.get("base_lights", false) and not rows.is_empty() and rows[0] >= base_top + 2.12
	for weight: float in rhythm:
		if weight <= 0.0:
			continue
		var at := centres[index]
		var bay := unit * weight
		if face.get("ribbon", false):
			for sill: float in rows:
				kit_ribbon(at - bay * 0.40, at + bay * 0.40, sill + 0.30, 1.42,
						2.15, PWPW_FRAME, PWPW_GLASS)
		else:
			var half := minf(bay * 0.35, 1.58)
			kit_casements([at], rows, 2.46, half, PWPW_FRAME, PWPW_GLASS,
					Bars.CROSS if dressed else Bars.MULLION, dressed)
			if face.get("attic", false):
				kit_casement(at, top - 1.94, 0.78, half * 0.72, PWPW_FRAME, PWPW_GLASS, Bars.NONE, false)
			if base_lights and (not entry or absf(at - width * 0.5) > 3.2):
				kit_casement(at, base_top + 0.37, 1.08, half * 0.69, PWPW_FRAME, PWPW_GLASS, Bars.NONE, false)
		if index + 1 < centres.size() and not face.get("ribbon", false):
			var pier := (at + centres[index + 1]) * 0.5
			kit_lesenes(pier, pier, base_top + 0.12, top - 0.93, 1, PWPW_WALL.lightened(0.17), 0.48)
		index += 1
	if entry:
		_pwpw_portal(width * 0.5, 2.2)


func _pwpw_bands(width: float, base_top: float, top: float) -> void:
	var margin := minf(0.16, width * 0.05)
	kit_shade(margin, width - margin, base_top, base_top - _g + 0.25, PWPW_BASE.lightened(0.24))
	kit_ledge(margin, width - margin, top - 0.57, 0.31, PWPW_BASE.lightened(0.19), 0.17)
	kit_shade(margin, width - margin, top - 0.59, 0.25, PWPW_WALL)


func _pwpw_portal(u: float, half_width: float) -> void:
	kit_face(0.10)
	kit_gateway(u, _g + 0.08, 2.88, half_width, PWPW_BASE.lightened(0.12), false)
	kit_canopy(u, _g + 3.80, half_width + 0.43, 0.93, PWPW_BASE, PWPW_WALL)
	kit_face(0.0)


func _pwpw_court(ring: PackedVector2Array, edge: int, top: float) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, b]))
	kit_night("industrial")
	var count := maxi(1, roundi((width - 0.85) / 4.0))
	var rows: Array[float] = []
	for level in 4:
		var sill := top - 4.0 - 3.65 * level
		if sill > _g + 0.85:
			rows.append(sill)
	kit_panes(_spread(0.43, width - 0.43, count), rows, minf(1.9, (width - 0.85) / count * 0.59),
			1.62, PWPW_GLASS, 0.065)


## Upper stair panes follow the industrial profile. One work-rank landing stays lit past midnight.
func _pwpw_stair(ring: PackedVector2Array, edge: int, top: float, corner: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, b]))
	kit_night("industrial")
	_pwpw_bands(width, _g + 2.6, top)
	var u := width * 0.5
	var landing := _g + (4.2 if corner else 3.1)
	if corner:
		kit_lesenes(0.22, width - 0.22, _g + 2.68, top - 0.92, 2, PWPW_BASE.lightened(0.24), 0.65)
		_pwpw_portal(u, 1.26)
	kit_stair_strip(u, landing + 2.76, top - 1.75, 0.42, PWPW_FRAME, PWPW_GLASS, 3.55)
	_kquad(u - 0.50, u + 0.50, landing, landing + 2.40, 0.03, PWPW_FRAME)
	_kquad(u - 0.42, u + 0.42, landing + 0.08, landing + 2.32, 0.067, PWPW_STAIR_GLOW,
			pack_pane(1, 0.04 if corner else 0.16, 0.75))


## The separated reception's corner entrance reads in warm glass below its dark fascia.
func _pwpw_reception(ring: PackedVector2Array, top: float) -> void:
	for edge: int in [0, 2, 3, 4, 6, 8, 10]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_g = _ground_under(PackedVector2Array([a, a.lerp(b, 0.5), b]))
		kit_night("industrial")
		_pwpw_bands(width, _g + 1.0, top)
		if edge in [2, 3]:
			var u := width * 0.5
			var half := width * 0.34
			_pwpw_portal(u, half)
			kit_face(0.12)
			kit_lobby(u - half + 0.28, u + half - 0.28, 2.80, PWPW_RECEPTION_GLOW)
		else:
			var centres := kit_rhythm(0.38, width - 0.38, [1, 1, 1] if width < 12.0 else [1, 1, 1.25, 1.25, 1])
			var half := minf(0.74, (width - 0.76) * 0.13)
			kit_casements(centres, [_g + 1.44], 1.81, half, PWPW_FRAME, PWPW_GLASS, Bars.MULLION, false)
# --- Nowe Miasto, Bonifraterska and Piesza (specs jana_bozego.md and benona.md) -----------------

const JANA_ORIGIN := Vector2(-1600.0, -2148.8)
const JANA_AXIS := Vector2(0.8526, -0.5226)
const JANA_WALL := Color("#e0d2b6")
const JANA_FRONT := Color("#eee9de")
const JANA_STONE := Color("#aea18e")
const JANA_FRAME := Color("#cdc4aa")
const JANA_GLASS := Color("#565a58")
const JANA_WING_WALL := Color("#c2b393")
const JANA_WING_FRAME := Color("#f3ead7")
const JANA_COPPER := Color("#78918a")
const JANA_LANTERN := Color("#526d64")
const JANA_CAP := Color("#465955")
const JANA_TILE := Color("#a76150")
const JANA_WINGS := [Rect2(-1.3, -26.5, 7.0, 16.7), Rect2(-1.3, 10.04, 7.55, 13.55)]

const BENONA_ORIGIN := Vector2(-991.5, -2162.4)
const BENONA_AXIS := Vector2(0.949, -0.315)
const BENONA_WALL := Color("#e6dcc8")
const BENONA_STONE := Color("#ab987e")
const BENONA_FRAME := Color("#c7bba4")
const BENONA_GLASS := Color("#555654")
const BENONA_TILE := Color("#765953")
const BENONA_COPPER := Color("#668c81")
const BENONA_HOUSE_WALL := Color("#c7bda8")
const BENONA_HOUSE_ROOF := Color("#79847c")


func _find_jana_bozego() -> void:
	var church := _landmark("Kościół Świętego Jana Bożego")
	if church.is_empty():
		return
	# Two unnamed plans abut the church on Bonifraterska. The named convent is across Dolańskiego.
	kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
	_add_site("jana_bozego", [church, _lrect(JANA_WINGS[0]), _lrect(JANA_WINGS[1])])


func _build_jana_bozego(site: Dictionary) -> void:
	kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var nave := _rect(9.38, -0.48, 11.43, 5.62)
	var low_body := _rect(16.42, -1.55, 10.93, 11.62)
	kit_flood(FLOOD_CREAM)
	_wall(nave[3], nave[0], _g - 0.8, _g + 13.7, -_a, JANA_FRONT)
	_flood = false
	_prism(nave, _g - 0.8, _g + 13.7, JANA_WALL, Color.TRANSPARENT)
	_gable(-2.05, 20.81, -0.48, 5.62, _g + 13.7, 4.4, JANA_WALL, JANA_COPPER)
	_prism(low_body, _g - 0.8, _g + 7.5, JANA_WALL, Color.TRANSPARENT)
	_hip(16.42, -1.55, 10.93, 11.62, _g + 7.5, 3.2, JANA_COPPER)
	# Two shoulders rise off the lower wrap, just behind the projecting main gable.
	var shoulders: Array[PackedVector2Array] = []
	for shoulder: Rect2 in [Rect2(-1.4, -10.0, 7.2, 4.0), Rect2(-1.4, 5.0, 7.2, 5.18)]:
		var c := shoulder.get_center()
		var h := shoulder.size * 0.5
		var ring := _lrect(shoulder)
		shoulders.append(ring)
		kit_flood(FLOOD_CREAM)
		_wall(ring[3], ring[0], _g - 0.8, _g + 11.4, -_a, JANA_FRONT)
		var outer_edge := 0 if c.y < 0.0 else 2
		_wall(ring[outer_edge], ring[outer_edge + 1], _g - 0.8, _g + 11.4,
				_out(ring, ring[outer_edge], ring[outer_edge + 1]), JANA_FRONT)
		_flood = false
		_prism(ring, _g - 0.8, _g + 11.4, JANA_WALL, Color.TRANSPARENT)
		_hip(c.x, c.y, h.x, h.y, _g + 11.4, 1.8, JANA_COPPER)
	_jana_bozego_lantern()
	_jana_bozego_front(nave, shoulders)
	_jana_bozego_courtyard(nave, low_body)
	for i in JANA_WINGS.size():
		kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
		var plan: Rect2 = JANA_WINGS[i]
		var c := plan.get_center()
		var h := plan.size * 0.5
		var ring: PackedVector2Array = site["zone"][i + 1]
		_g = _ground_under(ring)
		var eave := 7.5 if i == 0 else 7.2
		_prism(ring, _g - 0.8, _g + eave, JANA_WING_WALL, Color.TRANSPARENT)
		_hip(c.x, c.y, h.x, h.y, _g + eave, 2.6 if i == 0 else 2.5, JANA_TILE)
		var stacks := [-21.3, -14.6] if i == 0 else [18.0]
		for at: float in stacks:
			kit_chimney(c.x + 0.52, at, _g + eave + 1.85, 1.85, JANA_WING_FRAME, 0.82)
		_jana_bozego_wing(ring, eave, i == 0)
	for ring: PackedVector2Array in site["zone"]:
		_collide(ring)


## The narrow lantern and its bell-shaped copper cap sit on the street end of the ridge.
func _jana_bozego_lantern() -> void:
	var c := _w(0.9, -0.48)
	_prism(_circle(c, 1.58, 8), _g + 16.6, _g + 21.55, JANA_LANTERN, Color.TRANSPARENT)
	_frustum(_circle(c, 1.65, 8), _g + 21.55, _circle(c, 1.11, 8), _g + 22.75, JANA_CAP)
	_frustum(_circle(c, 1.11, 8), _g + 22.75, _circle(c, 0.46, 8), _g + 23.95, JANA_CAP)
	_pyramid(_circle(c, 0.46, 8), _g + 23.95, _g + 24.48, JANA_CAP)
	_lbox(0.9, -0.48, 0.065, 0.065, _g + 24.34, _g + 25.1, JANA_LANTERN)
	_lbox(0.9, -0.48, 0.053, 0.33, _g + 24.81, _g + 24.90, JANA_LANTERN)


## The white street order, with the working dial on the pediment above the choir window.
func _jana_bozego_front(nave: PackedVector2Array, shoulders: Array[PackedVector2Array]) -> void:
	var width := kit_front(nave[0], nave[3])
	var middle := kit_rhythm(0.0, width, [-0.7, 2.2, -0.7])[0]
	kit_night("public_dark", 13.7)
	kit_flood(FLOOD_CREAM)
	kit_gateway(middle, _g + 0.40, 3.05, 1.02, JANA_STONE, false)
	kit_tenement_window(middle, _g + 8.45, 2.95, 0.95, JANA_FRAME, JANA_STONE,
			Head.LINTEL, JANA_GLASS, Bars.TEE)
	for side: float in [-1.0, 1.0]:
		var start := 0.12 if side < 0.0 else middle + 1.40
		var end := middle - 1.40 if side < 0.0 else width - 0.12
		kit_ledge(start, end, _g + 0.12, 0.58, JANA_STONE, 0.13)
		for offset: float in [2.27, 4.89]:
			kit_pilaster(middle + offset * side, _g + 1.02, _g + 13.06,
					JANA_FRONT.darkened(0.055), 0.69, 0.24)
		var plaque := middle + side * 1.83
		_kquad(plaque - 0.22, plaque + 0.22, _g + 1.54, _g + 2.02, 0.05, JANA_STONE.darkened(0.29))
	kit_shade(0.15, width - 0.15, _g + 13.05, 0.14, JANA_FRONT)
	kit_cornice(0.43, width - 0.43, _g + 13.44, JANA_FRONT, 0.28, 0.37)
	kit_pediment(middle, width * 0.5, _g + 13.72, 4.28, JANA_FRONT, JANA_FRONT,
			0.29, Color("#ded6c9"))
	_dial(_w(middle, 0.34), _g + 15.60, _b, 0.64, Color("#e4ddd0"), Color("#5e5649"))
	_flood = false
	_kbox(middle - 1.66, middle + 1.66, -0.08, 0.95, _g - 0.14, _g + 0.18, JANA_STONE)
	_kbox(middle - 1.50, middle + 1.50, -0.06, 0.58, _g + 0.18, _g + 0.39, JANA_STONE)
	var cross_at := _w(middle + 0.58, 2.70)
	var cross_ground: float = map.terrain_height(cross_at.x, cross_at.y)
	_lbox(middle + 0.58, 2.70, 0.43, 0.30, cross_ground - 0.15, cross_ground + 0.36, JANA_STONE)
	var wood := Color("#523d31")
	_lbox(middle + 0.58, 2.70, 0.10, 0.09, cross_ground + 0.32, cross_ground + 4.06, wood)
	_lbox(middle + 0.58, 2.71, 0.65, 0.105, cross_ground + 2.95, cross_ground + 3.13, wood)
	for ring in shoulders:
		width = kit_front(ring[0], ring[3])
		var bay := kit_rhythm(0.35, width - 0.35, [1])[0]
		kit_night("public_dark", 11.4)
		kit_flood(FLOOD_CREAM)
		kit_casements([bay], [_g + 4.85, _g + 8.38], 1.88, 0.63, JANA_FRAME, JANA_GLASS, Bars.CROSS, true)
		kit_gateway(bay, _g + 0.21, 2.72, 0.64, JANA_STONE, false)
		kit_ledge(0.07, width - 0.07, _g + 7.22, 0.24, JANA_STONE, 0.17)
		kit_ledge(0.07, width - 0.07, _g + 11.10, 0.25, JANA_FRONT, 0.23)
		kit_shade(0.12, width - 0.12, _g + 11.08, 0.11, JANA_FRONT)
		_flood = false


func _jana_bozego_courtyard(nave: PackedVector2Array, low: PackedVector2Array) -> void:
	for edge: int in [0, 2]:
		var a := nave[edge]
		var b := nave[edge + 1]
		var width := kit_front_out(a, b, _out(nave, a, b))
		kit_night("public_dark", 13.7)
		var bays := kit_rhythm(3.1, width - 1.7, [1, 1, 1])
		kit_casements(bays, [_g + 10.38], 2.13, 0.61, JANA_FRAME, JANA_GLASS, Bars.MULLION, true)
		kit_shade(0.10, width - 0.10, _g + 13.65, 0.16, JANA_WALL)
	var rear_width := kit_front(nave[2], nave[1])
	var rear_vent := _w(rear_width * 0.5, 0.05)
	_disc(Vector3(rear_vent.x, _g + 14.87, rear_vent.y), Vector3(_b.x, 0.0, _b.y), 0.40, 10, JANA_GLASS)
	for edge: int in [0, 1, 2]:
		var a := low[edge]
		var b := low[edge + 1]
		var width := kit_front_out(a, b, _out(low, a, b))
		kit_night("public_dark", 7.5)
		kit_panes(_spread(1.55, width - 1.55, 4 if edge == 1 else 3),
				[_g + 1.07, _g + 4.45], 0.95, 1.46, JANA_GLASS, 0.05, false)
		if edge == 1:
			kit_ledge(0.12, width - 0.12, _g + 0.2, 0.40, JANA_STONE)
		kit_shade(0.12, width - 0.12, _g + 7.40, 0.14, JANA_WALL)


func _jana_bozego_wing(ring: PackedVector2Array, eave: float, north: bool) -> void:
	var rhythm := [1.08, 0.93, 1.13, 1.0, 0.85] if north else [1.05, 1.04, 0.92, 1.0]
	var width := kit_front(ring[0], ring[3])
	kit_night("public_dark", eave)
	var bays := kit_rhythm(0.18, width - 0.18, rhythm)
	var sills := [_g + 1.23, _g + 4.60]
	kit_casements(bays, sills, 1.70, 0.56, JANA_WING_FRAME, JANA_GLASS, Bars.CROSS, true)
	kit_ledge(0.12, width - 0.12, _g + 0.19, 0.46, JANA_STONE, 0.1)
	kit_shade(0.10, width - 0.10, _g + eave - 0.08, 0.16, JANA_WING_WALL)
	var edge := 0 if north else 2
	width = kit_front_out(ring[edge], ring[edge + 1], _out(ring, ring[edge], ring[edge + 1]))
	kit_night("public_dark", eave)
	kit_casements(kit_rhythm(0.0, width, [1]), sills,
			1.67, 0.53, JANA_WING_FRAME, JANA_GLASS, Bars.CROSS, true)
	width = kit_front(ring[2], ring[1])
	kit_night("public_dark", eave)
	kit_panes(_spread(1.45, width - 1.45, rhythm.size() - 1), [_g + 1.38, _g + 4.6],
			0.95, 1.45, JANA_GLASS, 0.05, false)


func _find_benona() -> void:
	var church := _landmark("Kościół pw. św. Benona")
	if church.is_empty():
		return
	_add_site("benona", [church, _landmark("Klasztor Ojców Redemptorystów")])


func _build_benona(site: Dictionary) -> void:
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var nave := _rect(8.07, 0.47, 8.31, 6.04)
	kit_flood(FLOOD_CREAM)
	_wall(nave[3], nave[0], _g - 0.9, _g + 13.9, -_a, BENONA_WALL)
	_flood = false
	_prism(nave, _g - 0.9, _g + 13.9, BENONA_WALL, Color.TRANSPARENT)
	_gable(0.37, 16.38, 0.47, 6.04, _g + 13.9, 6.2, BENONA_WALL, BENONA_TILE)
	# The curved shoulders of the street gable narrow to a short upright attic and peak.
	kit_flood(FLOOD_CREAM)
	_frustum(_rect(0.23, 0.47, 0.56, 6.1), _g + 13.9,
			_rect(0.23, 0.47, 0.56, 4.03), _g + 16.2, BENONA_WALL)
	_frustum(_rect(0.23, 0.47, 0.56, 4.03), _g + 16.2,
			_rect(0.23, 0.47, 0.56, 3.62), _g + 17.65, BENONA_WALL)
	_gable(-0.33, 0.79, 0.47, 3.62, _g + 17.65, 2.55, BENONA_WALL, BENONA_COPPER, false)
	var chapel := _rect(7.94, 10.91, 4.19, 4.69)
	_wall(chapel[3], chapel[0], _g - 0.9, _g + 12.3, -_a, BENONA_WALL)
	_flood = false
	_prism(chapel, _g - 0.9, _g + 12.3, BENONA_WALL, Color.TRANSPARENT)
	# Carry the chapel ridge into the nave slope. Only the free south end shows a hip.
	_frustum(_rect(7.94, 9.34, 4.25, 6.32), _g + 12.3,
			_rect(7.94, 6.90, 0.12, 3.88), _g + 17.0, BENONA_TILE, BENONA_TILE)
	var sacristy := _rect(18.22, -5.52, 3.65, 2.89)
	_prism(sacristy, _g - 0.9, _g + 7.4, BENONA_WALL, Color.TRANSPARENT)
	_hip(18.22, -5.52, 3.65, 2.89, _g + 7.4, 2.4, BENONA_TILE.darkened(0.18))
	_benona_apse()
	_benona_lantern()
	_benona_front(nave)
	_benona_returns(nave, chapel, sacristy)
	_collide(site["zone"][0])
	if site["zone"].size() > 1:
		var ring: PackedVector2Array = site["zone"][1]
		_g = _ground_under(ring)
		_benona_house()
		_collide(ring)


## Short gable over the presbytery, followed by a fan over the rounded east wall.
func _benona_apse() -> void:
	var plan := _lpoly([[16.1, -2.6], [20.5, -2.6], [22.4, -2.13], [23.45, -1.0],
		[23.95, 0.95], [23.52, 2.65], [22.43, 3.86], [20.5, 4.8], [16.1, 4.8]])
	_prism(plan, _g - 0.9, _g + 11.5, BENONA_WALL, Color.TRANSPARENT)
	_gable(16.1, 20.5, 1.1, 3.7, _g + 11.5, 5.3, BENONA_WALL, BENONA_TILE, false)
	var ridge := _w(20.5, 1.1)
	var apex := Vector3(ridge.x, _g + 16.8, ridge.y)
	for i in range(1, plan.size() - 2):
		var a := Vector3(plan[i].x, _g + 11.5, plan[i].y)
		var b := Vector3(plan[i + 1].x, _g + 11.5, plan[i + 1].y)
		var normal := (apex - a).cross(b - a).normalized()
		var uv := Vector2(-1, -1)
		_tri(a, b, apex, normal, BENONA_TILE, uv, uv, uv, -1.0)
	for edge: int in [3, 5]:
		var a := plan[edge]
		var b := plan[edge + 1]
		var width := kit_front_out(a, b, _out(plan, a, b))
		kit_night("public_dark", 11.5)
		kit_tenement_window(width * 0.5, _g + 7.65, 1.32, 0.43, BENONA_FRAME, BENONA_STONE,
				Head.ARCH, BENONA_GLASS, Bars.MULLION)
	var a := plan[4]
	var b := plan[5]
	var out := _out(plan, a, b)
	_arch_panel(a.lerp(b, 0.57), (b - a).normalized(), out, _g + 2.4, _g + 3.43,
			0.35, BENONA_WALL.darkened(0.29), 0.06, M_STONE)
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)


## A faceted copper belfry with a narrow opening between four solid corner posts.
func _benona_lantern() -> void:
	var c := _w(3.39, 0.47)
	var base := _circle(c, 1.72, 8)
	var neck := _circle(c, 0.94, 8)
	_prism(base, _g + 18.8, _g + 23.4, BENONA_COPPER.darkened(0.2), Color.TRANSPARENT)
	_frustum(base, _g + 23.4, neck, _g + 24.65, BENONA_COPPER, BENONA_COPPER)
	for du: float in [-0.49, 0.49]:
		for dv: float in [-0.49, 0.49]:
			_prism(_rect(3.39 + du, 0.47 + dv, 0.20, 0.20), _g + 24.6, _g + 27.2,
					BENONA_COPPER.darkened(0.14), Color.TRANSPARENT)
	_frustum(_circle(c, 1.30, 8), _g + 27.2, _circle(c, 1.08, 8), _g + 28.05, BENONA_COPPER)
	_pyramid(_circle(c, 1.08, 8), _g + 28.05, _g + 29.62, BENONA_COPPER)
	var iron := Color("#4c5549")
	_lbox(3.39, 0.47, 0.058, 0.058, _g + 29.4, _g + 30.6, iron)
	_lbox(3.39, 0.47, 0.046, 0.37, _g + 30.13, _g + 30.25, iron)


## Two paired Tuscan pilasters frame the one axis on Piesza.
func _benona_front(nave: PackedVector2Array) -> void:
	var width := kit_front(nave[0], nave[3])
	kit_night("public_dark", 20.1)
	kit_flood(FLOOD_CREAM)
	var middle := kit_rhythm(0.0, width, [-0.7, 1.4, -0.7])[0]
	kit_gateway(middle, _g + 0.37, 3.10, 0.88, BENONA_STONE, false)
	kit_pediment(middle, 1.59, _g + 3.90, 0.92, BENONA_WALL, BENONA_STONE, 0.24)
	kit_tenement_window(middle, _g + 7.15, 2.31, 0.71, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.TEE)
	for side: float in [-1.0, 1.0]:
		var inner := middle + 3.68 * side
		_kbox(inner - 0.28, inner + 0.28, -0.03, 0.13, _g + 1.12, _g + 13.34, BENONA_WALL.darkened(0.09))
		kit_pilaster(middle + 5.04 * side, _g + 1.12, _g + 13.34, BENONA_WALL.darkened(0.09), 0.57, 0.19)
		var start := 0.14 if side < 0.0 else middle + 1.27
		var end := middle - 1.27 if side < 0.0 else width - 0.14
		kit_ledge(start, end, _g + 0.18, 0.73, BENONA_STONE, 0.13)
	kit_shade(0.10, width - 0.10, _g + 13.23, 0.14, BENONA_WALL)
	kit_ledge(0.10, width - 0.10, _g + 13.43, 0.45, BENONA_WALL, 0.33)
	kit_face(0.095)
	kit_tenement_window(middle, _g + 14.86, 1.54, 0.46, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.MULLION)
	kit_ledge(middle - 3.52, middle + 3.52, _g + 17.52, 0.16, BENONA_WALL, 0.13)
	var emblem := _w(middle, 0.19)
	_disc(Vector3(emblem.x, _g + 18.63, emblem.y), Vector3(_b.x, 0.0, _b.y), 0.38, 12, BENONA_STONE)
	var relief := BENONA_STONE.darkened(0.22)
	_kquad(middle - 0.045, middle + 0.045, _g + 18.42, _g + 18.87, 0.223, relief)
	_kquad(middle - 0.17, middle + 0.17, _g + 18.66, _g + 18.74, 0.250, relief)
	_flood = false
	_kbox(middle - 1.29, middle + 1.29, -0.04, 0.69, _g - 0.14, _g + 0.17, BENONA_STONE)
	_kbox(middle - 1.16, middle + 1.16, -0.03, 0.39, _g + 0.17, _g + 0.36, BENONA_STONE)


func _benona_returns(nave: PackedVector2Array, chapel: PackedVector2Array, sacristy: PackedVector2Array) -> void:
	var width := kit_front(nave[1], nave[0])
	kit_night("public_dark", 13.9)
	var bays := kit_rhythm(1.05, width - 0.75, [1, 1, 1])
	kit_casements(bays, [_g + 8.09], 2.08, 0.66, BENONA_FRAME, BENONA_GLASS, Bars.CROSS, true)
	kit_casement(bays[2], _g + 2.0, 1.44, 0.49, BENONA_FRAME, BENONA_GLASS, Bars.MULLION)
	kit_shade(0.12, width - 0.12, _g + 13.81, 0.15, BENONA_WALL)
	width = kit_front(nave[3], nave[2])
	kit_night("public_dark", 13.9)
	kit_casements(kit_rhythm(12.76, width - 0.18, [1]), [_g + 8.09], 2.08, 0.63,
			BENONA_FRAME, BENONA_GLASS, Bars.CROSS, true)
	kit_shade(0.12, width - 0.12, _g + 13.81, 0.15, BENONA_WALL)
	for edge: int in [1, 2, 3]:
		var a := chapel[edge]
		var b := chapel[(edge + 1) % chapel.size()]
		width = kit_front_out(a, b, _out(chapel, a, b))
		kit_night("public_dark", 12.3)
		if edge == 3:
			kit_flood(FLOOD_CREAM)
		var rhythm := [-1] if edge == 2 else [1]
		kit_casements(kit_rhythm(0.40, width - 0.40, rhythm), [_g + 2.12, _g + 6.45],
				1.75, 0.59, BENONA_FRAME, BENONA_GLASS, Bars.MULLION, true)
		kit_ledge(0.14, width - 0.14, _g + 12.00, 0.24, BENONA_WALL, 0.14)
		kit_shade(0.14, width - 0.14, _g + 11.95, 0.15, BENONA_WALL)
		_flood = false
	width = kit_front(sacristy[2], sacristy[1])
	kit_night("public_dark", 7.4)
	var bay := kit_rhythm(0.0, width, [1])[0]
	kit_tenement_window(bay, _g + 2.63, 1.64, 0.55, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.MULLION)
	kit_shade(0.12, width - 0.12, _g + 7.33, 0.14, BENONA_WALL)


func _benona_house() -> void:
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)
	var house := _rect(15.45, -23.03, 5.05, 9.17)
	_prism(house, _g - 0.9, _g + 10.4, BENONA_HOUSE_WALL, Color.TRANSPARENT)
	_hip(15.45, -23.03, 5.05, 9.17, _g + 10.4, 3.0, BENONA_HOUSE_ROOF)
	var sash := Color("#eee6d4")
	for at: float in [-25.0, -21.7]:
		kit_chimney(15.39, at, _g + 13.18, 1.08, BENONA_HOUSE_WALL, 0.73)
	# Small metal dormers have flush sash instead of projecting stone surrounds.
	var dormers := [[_w(11.58, -26.25), -_a], [_w(11.58, -21.35), -_a], [_w(15.45, -15.12), _b]]
	for dormer: Array in dormers:
		var at: Vector2 = dormer[0]
		var out: Vector2 = dormer[1]
		var across := Vector2(out.y, -out.x) * 0.6
		kit_front(at - across, at + across)
		kit_night("public_dark", 13.4)
		_prism(_rect(0.6, -0.67, 0.55, 0.68), _g + 10.65, _g + 12.19, BENONA_HOUSE_ROOF, Color.TRANSPARENT)
		_hip(0.6, -0.67, 0.62, 0.76, _g + 12.19, 0.44, BENONA_HOUSE_ROOF)
		kit_face(0.01)
		kit_casement(0.6, _g + 11.20, 0.79, 0.35, sash, BENONA_GLASS, Bars.NONE, false)
	var sills := [_g + 1.12, _g + 4.60, _g + 7.19]
	for edge in house.size():
		var a := house[edge]
		var b := house[(edge + 1) % house.size()]
		var width := kit_front_out(a, b, _out(house, a, b))
		kit_night("public_dark", 10.4)
		if edge in [2, 3]:
			var rhythm := [1.0, 1.1, 1.1, 1.0] if edge == 3 else [1, 1]
			kit_casements(kit_rhythm(0.6, width - 0.6, rhythm), sills,
					1.52, 0.52, sash, BENONA_GLASS, Bars.CROSS if edge == 3 else Bars.MULLION, edge == 3)
			kit_ledge(0.12, width - 0.12, _g + 0.20, 0.47, BENONA_STONE, 0.10)
			kit_shade(0.12, width - 0.12, _g + 10.34, 0.15, BENONA_HOUSE_WALL)
		else:
			kit_panes(_spread(1.24, width - 1.24, 4 if edge == 1 else 2),
					sills, 0.91, 1.52, BENONA_GLASS, 0.05, false)


# --- Bonifraterska 10 at Sapieżyńska (N14) ---

func _find_bonifraterska_10() -> void:
	var outline := _tallest_at(Vector2(-1521.0, -2044.0))
	if outline.is_empty():
		return
	# The OSM mean and the LoD2 bounds centre both fall outside this concave footprint.
	_add_site("bonifraterska_10", [outline, _square(_centre(outline), 0.6),
			_square(Vector2(-1509.7, -2037.55), 0.85)])
	sites[-1]["quiet"] = true


func _build_bonifraterska_10(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var deck := _g + 13.9
	_prism(ring, _g - 1.0, deck, Color("#d4cbb6"), Color("#636a76"))
	var coping := Color("#bdb6a6")
	var inner := _ring_out(ring, -0.34)
	_parapet(ring, deck, 0.4, coping)
	_parapet(inner, deck, 0.4, coping.darkened(0.18))
	_strip(inner, ring, deck + 0.4, coping)
	kit_front(Vector2(-1515.1, -2027.4), Vector2(-1524.7, -2049.2))
	_lbox(0.0, 0.0, 1.12, 1.23, deck, deck + 1.3, Color("#b7ad95"))
	for u: float in [4.0, 9.8, 15.3, 20.5]:
		_lbox(u, 0.0, 0.39, 0.94, deck, deck + 0.62, Color("#8e8e87"))
	kit_front(Vector2(-1510.7, -2028.5), Vector2(-1491.9, -2037.5))
	for u: float in [1.8, 7.6, 14.7]:
		_lbox(u, 0.0, 0.39, 1.02, deck, deck + 0.55, Color("#8e8e87"))
	_face_bonifraterska_10(ring)
	_collide(ring)


# --- Bonifraterska 10B and 16, the two 1968 corner blocks (N14) ---

const BONIF10B_WALL := Color("#d6cebc")
const BONIF16_WALL := Color("#b3a194")
const BONIF10B_BASE := Color("#625f5d")
const BONIF16_BASE := Color("#766d61")


func _find_bonifraterska_east() -> void:
	_bonifraterska_corner_site("bonifraterska_10b", Vector2(-1575, -2122), Vector2(-1563.20, -2136.75))
	_bonifraterska_corner_site("bonifraterska_16", Vector2(-1604, -2197), Vector2(-1590.90, -2193.05))


func _bonifraterska_corner_site(key: String, at: Vector2, lod2_centre: Vector2) -> void:
	var outline := _tallest_at(at)
	if outline.is_empty():
		return
	# Both bounds centres land just outside their L-shaped bodies.
	_add_site(key, [outline, _square(_centre(outline), 0.55), _square(lod2_centre, 0.65)])
	sites[-1]["quiet"] = true


func _build_bonifraterska_east(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	var north: bool = site["key"] == "bonifraterska_16"
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var top := 16.4 if north else 16.3
	var wall := BONIF16_WALL if north else BONIF10B_WALL
	var base := BONIF16_BASE if north else BONIF10B_BASE
	_prism(ring, _g - 0.85, _g + 2.95, base, Color.TRANSPARENT)
	_prism(ring, _g + 2.95, _g + top, wall, Color("#666c76"))
	_parapet(ring, _g + top, 0.28, Color("#aaa597"))
	var roof_runs := [
		[Vector2(-1612.0, -2189.5), Vector2(-1588.0, -2203.0), 4],
		[Vector2(-1581.0, -2196.0), Vector2(-1576.0, -2186.0), 3],
	] if north else [
		[Vector2(-1574.0, -2119.5), Vector2(-1551.5, -2132.0), 3],
		[Vector2(-1556.2, -2137.3), Vector2(-1560.0, -2151.6), 3],
	]
	for run: Array in roof_runs:
		var span := kit_front(run[0], run[1])
		var vents := _spread(0.0, span, run[2])
		for i in vents.size():
			var long := i % 2 == 1
			var half_width := 0.91 if long else 0.48
			_lbox(vents[i], 0.0, half_width, 0.42, _g + top, _g + top + 0.57, Color("#818078"),
					M_STONE, Color("#565961"))
	_face_bonifraterska_east(ring, north, wall, base)
	_collide(site["zone"][0])


# --- Konwiktorska 7 and 9, Association of the Blind (N14) ---

const KONW7_WALL := Color("#e3ded3")
const KONW7_BASE := Color("#8c8a84")
const KONW7_TILE := Color("#a35b4a")
const KONW9_WALL := Color("#b8b5a9")
const KONW9_BASE := Color("#686b66")
const KONW9_DECK := Color("#656b73")


func _find_konwiktorska_association() -> void:
	var seven := _landmark("Polski Związek Niewidomych")
	if not seven.is_empty():
		_add_site("konwiktorska_7", [seven])
		sites[-1]["quiet"] = true
	var nine := _tallest_at(Vector2(-1474.0, -2253.0))
	if not nine.is_empty():
		_add_site("konwiktorska_9", [nine])
		sites[-1]["quiet"] = true


func _build_konwiktorska_7(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 11.5
	_prism(ring, _g - 0.8, _g + 0.9, KONW7_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 0.9, eave, KONW7_WALL, KONW7_TILE.darkened(0.16))
	var width := kit_front(Vector2(-1575.5, -2216.9), Vector2(-1521.5, -2247.4))
	_hip(width * 0.5, 6.87, width * 0.5, 6.87, eave, 4.4, KONW7_TILE)
	for u: float in [7.4, 14.9, 22.2, 30.0, 39.0, 48.0, 54.0]:
		_lbox(u, 6.57, 0.46, 0.43, eave + 3.02, eave + 5.12, Color("#ccc4ae"),
				M_STONE, Color("#767267"))
	_face_konwiktorska_7(ring)
	_collide(site["zone"][0])


func _build_konwiktorska_9(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_prism(ring, _g - 0.8, _g + 0.65, KONW9_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 0.65, _g + 11.2, KONW9_WALL, KONW9_DECK)
	var width := kit_front(Vector2(-1505.9, -2244.1), Vector2(-1458.8, -2270.8))
	var middle := 8.66
	var ridge := _g + 11.73
	var valley := _g + 11.35
	for side: float in [-1.0, 1.0]:
		var outer := middle + side * 8.6
		var a := _w(0.5, outer)
		var b := _w(width - 0.22, outer)
		var c := _w(width - 0.22, middle)
		var d := _w(0.5, middle)
		_quad(Vector3(a.x, ridge, a.y), Vector3(b.x, ridge, b.y), Vector3(c.x, valley, c.y),
				Vector3(d.x, valley, d.y), Vector3.UP, KONW9_DECK)
	_parapet(ring, _g + 11.2, 0.64, KONW9_WALL)
	_lbox(43.6, 9.3, 3.22, 2.35, _g + 11.27, _g + 14.0, KONW9_WALL,
			M_STONE, KONW9_DECK.darkened(0.06))
	for u: float in [8.4, 20.6, 28.0, 35.1, 48.0]:
		_lbox(u, 10.6, 0.43, 0.43, _g + 11.32, _g + 12.15, KONW9_BASE)
	_face_konwiktorska_9(ring)
	_collide(site["zone"][0])

# Street fronts at Bonifraterska 10 and the two 1968 corner blocks.

func _face_bonifraterska_10(ring: PackedVector2Array) -> void:
	var wall := Color("#d4cbb6")
	var base := Color("#8a8170")
	var frame := Color("#f1eee6")
	var glass := Color("#52575e")
	var fronts := {
		0: [0.8, 1.0, 1.0, 1.0],
		1: [1.0, 1.0, 1.0, 1.0, 0.8],
		2: [-1.2, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
		3: [1.0, 1.0, 1.0],
		5: [1.0, 0.8],
	}
	var rows := [_g + 1.46, _g + 4.60, _g + 7.79]
	for i in 7:
		var a := ring[i]
		var b := ring[i + 1]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 14.3)
		kit_flat(6.0)
		_kquad(0.10, span - 0.10, _g - 0.28, _g + 0.84, 0.026, base)
		kit_shade(0.12, span - 0.12, _g + 10.54, 0.22, wall)
		var columns: Array = kit_rhythm(0.45, span - 0.45, fronts[i]) if fronts.has(i) else _spread(0.55, span - 0.55, 7 if i == 4 else 3)
		if i == 4 or i == 6:
			var stair := float(columns.pop_at(2 if i == 4 else 1))
			kit_face(0.041)
			kit_stair_strip(stair, _g + 2.7, _g + 12.72, 0.47, frame, glass, 3.12)
			kit_face(0.0)
			kit_lobby(stair - 0.53, stair + 0.53, 2.53, Color("#947b58"))
			kit_panes(columns, rows + [_g + 11.12], 1.24, 1.44, glass)
			continue
		var skip: Array[Vector2i] = []
		if i == 2:
			var hinge := span * 0.070
			kit_face(0.041)
			kit_stair_strip(hinge, _g + 3.3, _g + 12.9, 0.42, base, glass, 3.14)
			kit_face(0.0)
			kit_lobby(hinge - 0.67, hinge + 0.67, 2.63, Color("#a58e6a"))
		if i == 1:
			skip.append(Vector2i(0, 0))
			kit_face(0.027)
			kit_shopfront(columns[0], _g + 0.16, _g + 2.44, 1.13, base.darkened(0.2), glass, base)
			kit_face(0.0)
		kit_casements(columns, rows, 1.63, 0.68, frame, glass, Bars.TEE, false, Color.TRANSPARENT, skip)
		kit_casements(columns, [_g + 11.05], 1.36, 0.64, frame, glass, Bars.MULLION, false)


func _face_bonifraterska_east(ring: PackedVector2Array, north: bool, wall: Color, base: Color) -> void:
	var frame := Color("#f3efe6")
	var glass := Color("#4e555f")
	var rail := Color("#d4cbbd")
	var fronts := {
		3: [1, 1.15, 1, 1],
		4: [1, 1, 1.15, 1],
		7: [0.9, 1, 0.85],
		8: [1.1],
		10: [1, 1.15, 1, 1, -0.8, 1, 1],
		11: [1, 1],
	} if north else {
		0: [1, 1],
		1: [1, 1],
		2: [1, 1, 1, 1.15, 1, 1, 1, 0.85],
		3: [0.8, -0.95, 1.2],
		5: [1, 1, -0.8, 1, 1],
		6: [1, 1, 1],
		7: [1, 1, 1, 1, 1],
	}
	var rows := [_g + 3.70, _g + 6.77, _g + 9.86, _g + 12.94]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		if span < 3.6:
			continue
		kit_night("flats_warm", 16.5)
		kit_flat(6.2)
		kit_shade(0.16, span - 0.16, _g + 3.12, 0.22, wall)
		var columns: Array = kit_rhythm(0.4, span - 0.4, fronts[i]) if fronts.has(i) else _spread(0.6, span - 0.6, maxi(1, roundi(span / 4.0)))
		var outer_stair := i == (10 if north else 3)
		var inner_stair := i == 5
		var stair := span * (0.653 if north and outer_stair else 0.445)
		if outer_stair or inner_stair:
			if north and inner_stair:
				stair = float(columns.pop_at(2))
			if outer_stair:
				if north:
					_kquad(stair - 0.72, stair + 0.72, _g + 3.17, _g + 15.65, 0.027, Color("#d1c6b7"))
					for seam: float in [6.56, 9.65, 12.73]:
						kit_shade(0.15, stair - 0.77, _g + seam, 0.09, wall)
						kit_shade(stair + 0.77, span - 0.15, _g + seam, 0.09, wall)
				else:
					_kquad(0.12, span - 0.12, _g + 3.17, _g + 15.96, 0.027, base.darkened(0.11))
			kit_face(0.035)
			kit_stair_strip(stair, _g + 3.33, _g + 15.47, 0.38, frame, glass, 3.04)
			kit_face(0.0)
			if inner_stair:
				kit_lobby(stair - 0.66, stair + 0.66, 2.56, Color("#9c825d"))
		var balcony_slots: Array = []
		if north and i in [4, 6]:
			balcony_slots = [0, columns.size() - 1]
		if not north and i in [3, 5]:
			balcony_slots = [0, columns.size() - 1]
		for index in columns.size():
			var u := float(columns[index])
			if index in balcony_slots:
				for y: float in rows:
					kit_casement(u, y - 0.31, 2.24, 0.71, frame, glass, Bars.MULLION, false)
					kit_face(0.025)
					kit_balcony_run(u - 1.09, u + 1.09, y - 0.32, Rail.SOLID, rail, base.lightened(0.17), 0.91)
					kit_face(0.0)
			elif fronts.has(i):
				kit_casements([u], rows, 1.6, 0.74, frame, glass, Bars.MULLION, false)
			else:
				kit_panes([u], rows, 1.45, 1.54, glass)
		if not north and i == 2:
			kit_shopfront(span * 0.23, _g + 0.08, _g + 2.2, 2.4, frame.darkened(0.3), glass, Color("#7c514b"))
			kit_shopfront(span * 0.46, _g + 0.08, _g + 2.2, 2.48, base.lightened(0.2), glass, Color("#657457"))
			kit_lobby(span * 0.76 - 0.77, span * 0.76 + 0.77, 2.72, Color("#9d8059"))
		elif north and i == 10:
			kit_shopfront(span * 0.83, _g + 0.12, _g + 2.13, 2.6, base.darkened(0.25), glass, Color("#943f39"))
		else:
			var ground: Array = []
			for u: float in columns:
				if not inner_stair or absf(u - stair) > 2.0:
					ground.append(u)
			kit_panes(ground, [_g + 0.75], 1.16, 1.13, glass)


func _face_konwiktorska_7(ring: PackedVector2Array) -> void:
	var frame := Color("#fffaf0")
	var glass := Color("#696766")
	var trim := Color("#bab1a2")
	var street := [0.9, 1, 1, 1, 1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 11.5)
		kit_flat(6.3)
		kit_shade(0.10, span - 0.10, _g + 11.5, 0.23, KONW7_WALL)
		if i == 3:
			var columns := kit_rhythm(0.70, span - 0.70, street)
			var entry := columns[8]
			for u: float in columns:
				if u != entry:
					kit_casement(u, _g + 1.36, 1.86, 0.60, frame, glass, Bars.TEE)
				kit_tenement_window(u, _g + 4.86, 1.85, 0.58, frame, trim, Head.HOOD, glass)
				kit_casement(u, _g + 8.51, 1.70, 0.57, frame, glass, Bars.TEE)
			for y: float in [1.21, 2.18, 3.2, 4.0]:
				kit_shade(0.24, entry - 1.62, _g + y, 0.042, KONW7_WALL)
				kit_shade(entry + 1.62, span - 0.24, _g + y, 0.042, KONW7_WALL)
			kit_lobby(entry - 0.98, entry + 0.98, 2.76, Color("#947655"))
			kit_canopy(entry, _g + 3.21, 1.53, 1.4, trim, KONW7_WALL)
			_hip(entry, 0.60, 1.55, 0.81, _g + 3.39, 0.77, KONW7_TILE)
			continue
		if i == 1:
			kit_panes(_spread(0.8, span - 0.8, 18), [_g + 1.4, _g + 4.91, _g + 8.50], 1.24, 1.78, glass)
			continue
		var end := [1, 1.15, 1] if i == 2 else ([1, 1] if i == 0 else [1])
		kit_casements(kit_rhythm(0.36, span - 0.36, end), [_g + 1.42, _g + 4.91, _g + 8.50],
				1.75, 0.58, frame, glass, Bars.MULLION, false)


func _face_konwiktorska_9(ring: PackedVector2Array) -> void:
	var frame := Color("#e4e2d7")
	var glass := Color("#535a5c")
	var rows := [_g + 1.47, _g + 4.66, _g + 7.88]
	for i in range(1, ring.size()):
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 11.8)
		kit_flat(5.6)
		kit_shade(0.12, span - 0.12, _g + 10.77, 0.24, KONW9_WALL)
		if i == 1 or i == 3:
			var counts := [7, 8, 7, 8] if i == 1 else [8, 8, 8, 8]
			var centres := kit_rhythm(0.88, span - 0.88, counts)
			var unit := (span - 1.76) / (30.0 if i == 1 else 32.0)
			for group in counts.size():
				var centre := centres[group]
				var half_width := (float(counts[group]) * unit - 0.34) * 0.5
				for y: float in rows:
					var low := centre - half_width
					var high := centre + half_width
					if i == 1 and group == 0 and y == rows[0]:
						low += 4.0
					kit_ribbon(low, high, y, 1.93, unit, frame, glass)
				if i == 3:
					kit_face(0.088)
					kit_lesenes(centre - half_width, centre + half_width, _g + 0.78, _g + 10.65,
							counts[group] + 1, KONW9_WALL.lightened(0.17), 0.25)
					kit_face(0.0)
			if i == 1:
				var entry := centres[0] - 3.45
				kit_lobby(entry - 1.17, entry + 1.17, 2.88, Color("#99815e"))
				kit_face(0.025)
				kit_canopy(entry + 0.58, _g + 4.02, 3.83, 1.65, KONW9_BASE, KONW9_WALL)
				kit_face(0.0)
		else:
			kit_casements(kit_rhythm(1.05, span - 1.05, [1, 1, 1, 1]), rows, 1.88, 0.63,
					frame, glass, Bars.MULLION, false)
