extends "res://scripts/landmarks/shared.gd"
## Plac Krasińskich: the Warsaw Uprising Monument with its terrace and planted bed, and the houses
## round the square and down Długa and Miodowa that had no model of their own (2026-12-23). One site
## per house. Shapes come from the 3D view and the measured heights, the ground plan from the 2025
## orthophoto (the square was relaid after the 3D view was taken), fronts from 2026 street photos
## (docs/landmarks/specs/<key>.md). Rings run south-west, south-east, north-east, north-west (or the
## same turn from another corner), so every edge faces out; heights are metres over the house's
## lowest ground.
const PK_CLEAR := Color(0, 0, 0, 0)
const PK_GLASS := Color("#46535d")
const PK_WHITE := Color("#eeebe4")
const PK_FELT := Color("#7b858b")
const PK_FELT_DARK := Color("#5f686d")
const PK_RED := Color("#a3553f")
const PK_RED_DARK := Color("#8c4635")
const PK_ZINC := Color("#66727a")
const PK_SHOP := Color("#46535a")

# --- the monument (Wincenty Kućma and Jacek Budyn, 1989) ---
## The terrace's paved top, world plan: from the steps' east end round by the colonnade and the hedge.
const PK_TERRACE: PackedVector2Array = [Vector2(-1221.1, -1702.6), Vector2(-1246.8, -1685.3), Vector2(-1256.5, -1680.8),
		Vector2(-1260.6, -1687.2), Vector2(-1252.4, -1698.6), Vector2(-1245.2, -1703.2), Vector2(-1239.0, -1707.8),
		Vector2(-1236.4, -1709.2), Vector2(-1233.8, -1709.0), Vector2(-1225.4, -1704.0)]
## The dark setts the two slabs stand on; the rest of the terrace is pale stone with dark stripes.
const PK_SETTS: PackedVector2Array = [Vector2(-1223.4, -1701.0), Vector2(-1237.9, -1691.3), Vector2(-1248.0, -1701.3),
		Vector2(-1245.2, -1703.2), Vector2(-1239.0, -1707.8), Vector2(-1236.4, -1709.2), Vector2(-1233.8, -1709.0),
		Vector2(-1225.4, -1704.0)]
const PK_STEPS_E := Vector2(-1218.6, -1699.0)   # the bottom step's east end
const PK_STEPS_U := Vector2(-0.829, 0.559)      # along the steps, westwards
const PK_STEPS_V := Vector2(0.559, 0.829)       # down the steps, to the square
const PK_STEPS_LEN := 31.0
const PK_TREADS := 5
const PK_TREAD := 0.88
const PK_GRANITE := Color("#f1efe8")
const PK_GRANITE_SHADE := Color("#8f8d88")
const PK_BRONZE := Color("#47413a")
const PK_BRONZE_DARK := Color("#312c27")
const PK_PALE := Color("#bfbebb")
const PK_STRIPE := Color("#77767b")
const PK_SETT := Color("#7b797c")
const PK_KANALY := Vector2(-1235.4, -1674.1)
const PK_KANALY_FWD := Vector2(0.82, 0.57)
const PK_LAMP := Color("#ffb066")
## Wreaths on the terrace: x, z, the flowers' colour.
const PK_WREATHS := [[-1238.0, -1690.6, Color("#d8433c")], [-1235.4, -1690.2, Color("#f3efe6")], [-1231.4, -1692.0, Color("#d8433c")],
		[-1227.4, -1695.2, Color("#e9c24a")]]
## Every insurgent of the big group: [x, z, heading x, heading z, pose] (poses: `_pk_fighter`).
const PK_FIGHTERS := [[-1246.4, -1698.0, -0.8, 0.5, 0], [-1243.4, -1696.4, -0.6, 0.8, 2], [-1240.9, -1693.9, -0.4, 0.9, 0],
		[-1238.7, -1692.7, -0.2, 1.0, 1], [-1237.2, -1693.9, 0.0, 1.0, 2], [-1235.5, -1692.0, 0.4, 0.9, 0],
		[-1232.2, -1693.4, 0.5, 0.85, 0], [-1230.2, -1695.6, 0.55, 0.83, 2], [-1228.2, -1697.0, 0.6, 0.8, 1],
		[-1234.4, -1694.0, 0.3, 0.95, 2]]
## The planted bed along the square's west side (a band of junipers and flowers under the trees).
const PK_BED: PackedVector2Array = [Vector2(-1242.4, -1682.6), Vector2(-1237.4, -1675.4), Vector2(-1239.6, -1673.4),
		Vector2(-1236.2, -1668.6), Vector2(-1233.8, -1668.0), Vector2(-1224.2, -1654.4), Vector2(-1227.4, -1652.4),
		Vector2(-1250.6, -1671.8), Vector2(-1256.8, -1680.2), Vector2(-1247.0, -1684.8)]
const PK_JUNIPER := Color("#4f6b45")
const PK_JUNIPER_PALE := Color("#6d8a55")
const PK_FLOWERS := [Color("#c8433c"), Color("#d9604a"), Color("#e8dcc8")]

# --- the houses ---
const KOMORA: PackedVector2Array = [Vector2(-1246.6, -1595.8), Vector2(-1232.2, -1618.6), Vector2(-1246.7, -1627.3), Vector2(-1259.5, -1607.2)]
const KOMORA_WALL := Color("#e9dfcd")
const KOMORA_BASE := Color("#dfc48c")
const KOMORA_TRIM := Color("#f3ece0")
const KOMORA_EAVE := 11.8
const KOMORA_RIDGE := 18.8

const DLUGA_ROW: PackedVector2Array = [Vector2(-1261.4, -1572.75), Vector2(-1246.6, -1595.8), Vector2(-1256.5, -1601.5), Vector2(-1270.6, -1578.6)]
const DLUGA_END: PackedVector2Array = [Vector2(-1279.1, -1579.0), Vector2(-1266.0, -1565.6), Vector2(-1261.4, -1572.75), Vector2(-1274.0, -1586.5)]
const DLUGA_WING: PackedVector2Array = [Vector2(-1297.4, -1617.7), Vector2(-1280.8, -1595.7), Vector2(-1267.2, -1605.7), Vector2(-1283.8, -1627.7)]
const DLUGA_LINK: PackedVector2Array = [Vector2(-1269.5, -1602.6), Vector2(-1257.0, -1601.6), Vector2(-1259.5, -1607.2), Vector2(-1268.0, -1609.0)]
const DLUGA_ORANGE := Color("#d99463")
const DLUGA_CREAM := Color("#ece0c6")
const DLUGA_EAVE := 12.6
const DLUGA_RIDGE := 17.8

const D19: PackedVector2Array = [Vector2(-1247.2, -1534.8), Vector2(-1218.9, -1576.7), Vector2(-1230.1, -1584.2), Vector2(-1258.3, -1542.3)]
const S4: PackedVector2Array = [Vector2(-1205.9, -1507.8), Vector2(-1177.8, -1549.4), Vector2(-1189.0, -1556.9), Vector2(-1217.1, -1515.3)]
const BLOCK_TOP := 16.6
const BLOCK_FIRST := 1.7
const BLOCK_STOREY := 2.95

const M23: PackedVector2Array = [Vector2(-1223.1, -1594.9), Vector2(-1175.3, -1563.4), Vector2(-1173.9, -1565.4), Vector2(-1167.5, -1561.2),
		Vector2(-1160.8, -1571.2), Vector2(-1167.8, -1575.7), Vector2(-1169.0, -1573.7), Vector2(-1217.2, -1605.5)]
const M23_SHOPS: PackedVector2Array = [Vector2(-1217.2, -1605.5), Vector2(-1169.0, -1573.7), Vector2(-1168.3, -1574.8), Vector2(-1216.5, -1606.6)]
const M23_WALL := Color("#e3d6bd")
const M23_BROWN := Color("#6d4f44")
const M23_TOP := 17.5
const M23_FIRST := 5.0
const M23_STOREY := 2.98

const M26: PackedVector2Array = [Vector2(-1199.9, -1620.6), Vector2(-1169.6, -1600.4), Vector2(-1164.5, -1608.3), Vector2(-1194.8, -1628.5)]
const M26_SQUARE: PackedVector2Array = [Vector2(-1182.6, -1643.9), Vector2(-1197.5, -1626.3), Vector2(-1190.7, -1620.5), Vector2(-1175.8, -1638.1)]
const M26_WALL := Color("#ecdcc4")
const M26_BASE := Color("#dcae8c")
const M26_ROOF := Color("#87929a")
const M26_EAVE := 14.0
const M26_RIDGE := 17.8

const D22: PackedVector2Array = [Vector2(-1202.7, -1691.3), Vector2(-1190.8, -1682.8), Vector2(-1162.7, -1717.8), Vector2(-1172.4, -1729.8)]
const D22_WALL := Color("#e8b7a0")
const D22_TRIM := Color("#f2ddcf")
const D22_GREEN := Color("#8fb193")
const D22_SHEET := Color("#a2615c")
const D22_EAVE := 13.2
const D22_RIDGE := 17.4

const SW9_WEST: PackedVector2Array = [Vector2(-1236.6, -1820.4), Vector2(-1209.3, -1783.7), Vector2(-1196.7, -1793.0), Vector2(-1224.0, -1829.7)]
const SW9_EAST: PackedVector2Array = [Vector2(-1209.7, -1840.2), Vector2(-1182.4, -1803.6), Vector2(-1169.8, -1812.8), Vector2(-1197.0, -1849.5)]
const SW9_LINK: PackedVector2Array = [Vector2(-1213.2, -1815.1), Vector2(-1204.8, -1803.8), Vector2(-1190.24, -1814.72), Vector2(-1198.64, -1825.92)]
const SW9_WALL := Color("#ead9ab")
const SW9_END := Color("#e3ac98")
const SW9_ROOF := Color("#8792a0")
const SW9_TOP := 11.8


## Each house takes its mapped outline(s); every anchor lies inside one.
func _find_plac_krasinskich() -> void:
	# Only where the square is (the small test maps have no Plac Krasińskich).
	if _landmark("Pałac Krasińskich").size() < 3:
		return
	# OpenStreetMap maps the monument's outline, not a building: the zone is a patch of the terrace,
	# so the site drops nothing of the map.
	_add_site("pomnik_powstania", [_square(Vector2(-1231.5, -1691.6), 0.1)])
	sites[-1]["box"] = sites[-1]["box"].expand(Vector2(-1261.0, -1710.0)).expand(Vector2(-1218.0, -1652.0))
	_find_pk("komora_celna", [Vector2(-1245.0, -1611.0)], [KOMORA], ["b798"])
	_find_pk("dluga_red_row", [Vector2(-1255.0, -1586.0), Vector2(-1282.0, -1611.0)], [DLUGA_ROW, DLUGA_END, DLUGA_WING, DLUGA_LINK])
	_find_pk("dluga_19", [Vector2(-1238.0, -1559.0)], [D19], ["b799"])
	_find_pk("schillera_4", [Vector2(-1197.0, -1532.0)], [S4])
	_find_pk("miodowa_23", [Vector2(-1196.0, -1584.0)], [M23, M23_SHOPS], ["b800"])
	_find_pk("miodowa_26", [Vector2(-1182.0, -1614.0)], [M26, M26_SQUARE], ["b1844"])
	_find_pk("dluga_22", [Vector2(-1195.0, -1690.0), Vector2(-1180.0, -1710.0)], [D22])
	_find_pk("swietojerska_9", [Vector2(-1216.0, -1808.0)], [SW9_WEST, SW9_EAST, SW9_LINK])


func _find_pk(key: String, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map's own house is dropped by its vertex mean and its measured roof by the middle of
		# its box, and either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	# Balconies, eaves and dormers stand past the mapped outline.
	sites[-1]["box"] = sites[-1]["box"].grow(1.8)
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings)
	sites[-1]["pick_rings"] = picks
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


# --- shared by this square only ---

## One edge of a ring as the current front, with its night profile. Returns the width.
func _pk_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var width := kit_front(ring[edge], ring[(edge + 1) % ring.size()])
	kit_night(profile)
	return width


## The plan itself as the current frame, so roof corners are given in world metres.
func _pk_world() -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	_face = 0.0


## The house's plain walls from under the ground to `top`, and its street collision. On a slope the
## ground dips between two corners: `deep` takes the wall down to it, and the collision follows it in
## short pieces (straight between the corners it hung above a car's bonnet).
func _pk_walls(ring: PackedVector2Array, top: float, wall: Color, deep := 0.8) -> void:
	_mode = M_STONE
	_prism(ring, _g - deep, _g + top, wall, PK_CLEAR, M_STONE, M_STONE)
	if deep <= 0.8:
		_collide(ring)
		return
	var foot := PackedVector2Array()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var n := ceili(a.distance_to(b) / 10.0)
		for k in n:
			foot.append(a.lerp(b, float(k) / n))
	_collide(foot)


## One seamed roof slope between four plan points: the eave a-b at `low`, the ridge d-c at `high`.
func _pk_slope(a: Vector2, b: Vector2, c: Vector2, d: Vector2, low: float, high: float, colour: Color, spacing: float) -> void:
	_pk_world()
	kit_seamed_pitch(Vector3(a.x, _g + low, a.y), Vector3(b.x, _g + low, b.y), Vector3(d.x, _g + high, d.y),
			Vector3(c.x, _g + high, c.y), colour, spacing)


## A hipped roof over a four-cornered ring whose first edge is a long one. `hip_a` and `hip_b` are how
## far the ridge stops short of the fourth and the second edge (0 = a gable). `over` = the eave's
## overhang. Returns the ridge's two ends in plan.
func _pk_hip(ring: PackedVector2Array, low: float, high: float, hip_a: float, hip_b: float, colours: Array, spacing := 1.1,
		over := 0.35) -> PackedVector2Array:
	var r := _ring_out(ring, over)
	var start := (r[3] + r[0]) * 0.5
	var end := (r[1] + r[2]) * 0.5
	var along := (end - start).normalized()
	var a := start + along * hip_a
	var b := end - along * hip_b
	_pk_slope(r[0], r[1], b, a, low, high, colours[0], spacing)
	_pk_slope(r[1], r[2], b, b, low, high, colours[1], spacing)
	_pk_slope(r[2], r[3], a, b, low, high, colours[2], spacing)
	_pk_slope(r[3], r[0], a, a, low, high, colours[3], spacing)
	return PackedVector2Array([a, b])


## The eave under a roof: a moulded cornice round the ring, its underside hiding the roof's overhang.
func _pk_eave(ring: PackedVector2Array, eave: float, colour: Color, proud := 0.42) -> void:
	kit_ledge_ring(ring, _g + eave - 0.62, 0.3, colour, proud * 0.5)
	kit_ledge_ring(ring, _g + eave - 0.32, 0.34, colour.lightened(0.08), proud)


## A row of dormers on the slope over a front: `us` along it, `back` metres up from the wall, where the
## slope (`rise` per metre) is that much higher than the eave.
func _pk_dormers(ring: PackedVector2Array, edge: int, us: Array, back: float, eave: float, rise: float, body: Color, trim: Color) -> void:
	for u: float in us:
		_pk_front(ring, edge)
		kit_dormer(_w(u, -back), _b, _g + eave + (back + 0.35) * rise, body, trim)


## A flat roof behind a raised kerb: the walls run up to `top`, the felt lies 0.35 m lower.
func _pk_flat_roof(ring: PackedVector2Array, top: float, wall: Color, felt: Color, edge: Color) -> void:
	_mode = M_STONE
	_cap(ring, _g + top - 0.35, felt)
	var inner := _ring_out(ring, -0.3)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var out := _out(ring, ring[i], ring[j])
		_wall(ring[i], ring[j], _g + top - 0.35, _g + top, out, wall)
		_wall(inner[j], inner[i], _g + top - 0.35, _g + top, -out, edge.darkened(0.2))
	_strip(inner, ring, _g + top, edge)


## Evenly spaced centres of `n` bays across `width`, `margin` in from each end.
func _pk_bays(width: float, n: int, margin := 0.0) -> Array[float]:
	var out: Array[float] = []
	for k in n:
		out.append(margin + (width - 2.0 * margin) * (float(k) + 0.5) / n)
	return out


## A solid with an upright outline whose every corner has its own top and foot height: the monument's
## leaning slabs. `feet` is the outline of the underside, corner for corner.
func _pk_solid(top_ring: PackedVector2Array, tops: Array, feet: PackedVector2Array, foots: Array, y: float, side: Color, top: Color) -> void:
	_mode = M_STONE
	var flat := Vector2(-1.0, -1.0)
	var middle := _centre(top_ring)
	var n := top_ring.size()
	for i in n:
		var j := (i + 1) % n
		var a := Vector3(feet[i].x, y + foots[i], feet[i].y)
		var b := Vector3(feet[j].x, y + foots[j], feet[j].y)
		var c := Vector3(top_ring[j].x, y + tops[j], top_ring[j].y)
		var d := Vector3(top_ring[i].x, y + tops[i], top_ring[i].y)
		var normal := (b - a).cross(d - a).normalized()
		var out := (top_ring[i] + top_ring[j]) * 0.5 - middle
		if normal.dot(Vector3(out.x, 0.0, out.y)) < 0.0:
			normal = -normal
		_quad(a, b, c, d, normal, side)
	var index := Geometry2D.triangulate_polygon(top_ring)
	for k in range(0, index.size(), 3):
		for under in 2:
			var pts: Array[Vector3] = []
			for q in 3:
				var i: int = index[k + q]
				pts.append(Vector3(feet[i].x, y + foots[i], feet[i].y) if under == 1 else Vector3(top_ring[i].x, y + tops[i], top_ring[i].y))
			var normal := (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
			if (normal.y < 0.0) == (under == 0):
				normal = -normal
			_tri(pts[0], pts[1], pts[2], normal, PK_GRANITE_SHADE if under == 1 else top, flat, flat, flat, -1.0)


# --- Pomnik Powstania Warszawskiego ---

func _build_pomnik_powstania(_site: Dictionary) -> void:
	_mode = M_STONE
	_g = map.terrain_height(-1232.0, -1686.0)
	var land := _g
	for p in PK_TERRACE:
		land = maxf(land, map.terrain_height(p.x, p.y))
	land += 0.16
	_pk_terrace(land)
	_pk_steps(land)
	_pk_slabs(land)
	_pk_bronze(land)
	for f: Array in PK_FIGHTERS:
		_pk_fighter(Vector2(f[0], f[1]), Vector2(f[2], f[3]), land, 2.75, int(f[4]))
	# Warm up-lights before the bronze, as at night on the square.
	for at: Vector2 in [Vector2(-1242.6, -1693.6), Vector2(-1236.6, -1690.9), Vector2(-1230.0, -1694.0), Vector2(-1226.0, -1697.6)]:
		_prism(_circle(at, 0.2, 6), land, land + 0.12, PK_LAMP, PK_LAMP, M_LAMP, M_LAMP)
	_pk_tributes(land)
	_pk_kanaly()
	_pk_bed()


func _pk_terrace(land: float) -> void:
	var top := kit_ccw(PK_TERRACE)
	_prism(top, _g - 1.0, land, PK_PALE.darkened(0.12), PK_PALE, M_STONE, M_STONE)
	var setts := kit_ccw(PK_SETTS)
	_cap(setts, land + 0.05, PK_SETT)
	# Dark setts run across the pale stone in stripes, level with the steps.
	for k in 6:
		var foot := PK_STEPS_E - PK_STEPS_V * (6.6 + 2.45 * k)
		var stripe := PackedVector2Array([foot - PK_STEPS_V * 0.3, foot + PK_STEPS_U * 60.0 - PK_STEPS_V * 0.3,
				foot + PK_STEPS_U * 60.0 + PK_STEPS_V * 0.3, foot + PK_STEPS_V * 0.3])
		for piece in Geometry2D.intersect_polygons(stripe, PK_TERRACE):
			for rest in Geometry2D.clip_polygons(piece, PK_SETTS):
				if rest.size() >= 3:
					_cap(kit_ccw(rest), land + 0.05, PK_STRIPE)
	# The steps are part of what stops a car.
	var ring := PackedVector2Array([PK_STEPS_E, PK_STEPS_E + PK_STEPS_U * PK_STEPS_LEN])
	for i in range(1, PK_TERRACE.size()):
		ring.append(PK_TERRACE[i])
	ring.append(PK_TERRACE[0])
	_collide(ring)


## Long treads from the terrace to the square. The ground climbs to the west, so each length of
## them shares out its own drop.
func _pk_steps(land: float) -> void:
	_o = PK_STEPS_E
	_a = PK_STEPS_U
	_b = PK_STEPS_V
	var lengths := 4
	for s in lengths:
		var u0 := PK_STEPS_LEN * s / lengths
		var u1 := PK_STEPS_LEN * (s + 1) / lengths
		var mid := _w((u0 + u1) * 0.5, 0.0)
		var low: float = map.terrain_height(mid.x, mid.y) + 0.1
		for k in PK_TREADS:
			var v0 := -PK_TREAD * (PK_TREADS - k)
			var at := _w((u0 + u1) * 0.5, v0)
			var y := maxf(lerpf(land, low, float(k + 1) / (PK_TREADS + 1)), map.terrain_height(at.x, at.y) + 0.06)
			_kquad_steps(u0, u1, v0, v0 + PK_TREAD, minf(y, land), low - 0.6)


## One tread: its top and the riser under its front edge, in the steps' frame.
func _kquad_steps(u0: float, u1: float, v0: float, v1: float, y: float, foot: float) -> void:
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, foot, y, PK_PALE.lightened(0.06), M_STONE, PK_PALE.darkened(0.03))


## The two leaning slabs of pale granite. The western one lifts its sharp corner to the square, the
## eastern one falls from its high end to the ground by the colonnade.
func _pk_slabs(land: float) -> void:
	var side := PK_GRANITE
	var top := PK_GRANITE.darkened(0.36)
	_pk_solid(PackedVector2Array([Vector2(-1245.0, -1701.8), Vector2(-1240.7, -1694.0), Vector2(-1238.7, -1694.7), Vector2(-1238.0, -1699.9), Vector2(-1240.0, -1700.4)]),
			[6.5, 8.0, 7.7, 5.9, 5.8],
			PackedVector2Array([Vector2(-1244.5, -1701.6), Vector2(-1241.2, -1696.2), Vector2(-1239.6, -1696.6), Vector2(-1238.4, -1699.9), Vector2(-1240.0, -1700.4)]),
			[3.0, 5.0, 5.0, 3.6, 3.1], land, side, top)
	_pk_solid(PackedVector2Array([Vector2(-1245.0, -1701.8), Vector2(-1240.0, -1700.4), Vector2(-1236.2, -1704.3), Vector2(-1238.4, -1705.9)]),
			[6.5, 5.8, 3.4, 3.6],
			PackedVector2Array([Vector2(-1244.5, -1701.6), Vector2(-1240.0, -1700.4), Vector2(-1236.4, -1704.1), Vector2(-1238.6, -1705.6)]),
			[3.0, 3.1, 0.4, 0.4], land, side.darkened(0.04), top)
	_pk_solid(PackedVector2Array([Vector2(-1236.1, -1694.7), Vector2(-1233.8, -1692.9), Vector2(-1225.2, -1702.7), Vector2(-1227.5, -1704.6)]),
			[9.3, 9.3, 2.9, 2.9],
			PackedVector2Array([Vector2(-1235.0, -1696.0), Vector2(-1232.7, -1694.2), Vector2(-1226.4, -1701.3), Vector2(-1228.7, -1703.2)]),
			[6.4, 6.4, 0.2, 0.2], land, side, top)
	# The low block it comes to rest on.
	_pk_solid(PackedVector2Array([Vector2(-1227.4, -1699.4), Vector2(-1223.6, -1702.4), Vector2(-1225.6, -1704.6), Vector2(-1229.0, -1702.0)]),
			[3.3, 1.9, 1.9, 3.3],
			PackedVector2Array([Vector2(-1227.4, -1699.4), Vector2(-1223.6, -1702.4), Vector2(-1225.6, -1704.6), Vector2(-1229.0, -1702.0)]),
			[0.0, 0.0, 0.0, 0.0], land, side.lightened(0.04), top)


## The bronze ruin: a broken brick wall under the western slab, upright ribs of a fallen city in the
## gap, and the leaning beams under the eastern slab.
func _pk_bronze(land: float) -> void:
	# The wall: brick by brick lower to the south, its courses as pale ledges.
	var from := Vector2(-1247.4, -1699.4)
	var to := Vector2(-1240.2, -1696.0)
	var width := kit_front_out(from, to, Vector2(-0.4, 0.9))
	var tops: Array[float] = [4.4, 3.9, 3.6, 3.1, 2.9, 3.3, 3.0, 2.4]
	for k in tops.size():
		var u0 := width * k / tops.size()
		_kbox(u0, u0 + width / tops.size(), -0.5, 0.12 * float(k % 2), land, land + tops[k], PK_BRONZE if k % 2 == 0 else PK_BRONZE.lightened(0.06))
	for row in 6:
		_kbox(0.0, width * (1.0 - 0.06 * row), 0.1, 0.2, land + 0.35 + 0.45 * row, land + 0.45 + 0.45 * row, PK_BRONZE_DARK)
	# The pier under the high end and the ribs in the gap.
	for rib: Array in [[-1234.6, -1696.5, 0.95, 6.4], [-1236.5, -1698.6, 0.5, 5.2], [-1237.3, -1697.2, 0.45, 4.3], [-1235.6, -1700.2, 0.5, 4.6],
			[-1237.6, -1701.4, 0.6, 4.9], [-1234.2, -1700.9, 0.5, 4.2], [-1241.6, -1699.3, 0.9, 3.6], [-1238.6, -1698.2, 0.6, 5.2]]:
		_prism(_circle(Vector2(rib[0], rib[1]), rib[2], 5), land, land + float(rib[3]), PK_BRONZE_DARK if float(rib[2]) < 0.56 else PK_BRONZE,
				PK_BRONZE.lightened(0.1), M_STONE, M_STONE)
	for k in 6:
		var t := float(k) / 5.0
		var foot := Vector2(-1232.4, -1695.8).lerp(Vector2(-1228.2, -1700.6), t)
		var head := foot + Vector2(-1.7, -0.9) * (1.0 - 0.5 * t)
		_beam(Vector3(foot.x + 0.5, land, foot.y + 0.35), Vector3(head.x, land + 5.4 - 3.9 * t, head.y), 0.55, PK_BRONZE if k % 2 == 0 else PK_BRONZE_DARK)
	# The barricade heap between the runners.
	_pk_world()
	for heap: Array in [[-1239.6, -1693.4, 0.8, 0.5, 0.9], [-1238.3, -1693.5, 0.6, 0.7, 1.3], [-1236.4, -1693.2, 0.7, 0.5, 0.8], [-1244.9, -1697.3, 0.9, 0.6, 1.2]]:
		_kbox(heap[0] - heap[2], heap[0] + heap[2], heap[1] - heap[3], heap[1] + heap[3], land, land + float(heap[4]), PK_BRONZE_DARK)


## What people leave here all year: wreaths leaning at the runners' feet with a white and red ribbon,
## bunches of flowers and glass grave candles along the top step.
func _pk_tributes(land: float) -> void:
	_pk_world()
	for w: Array in PK_WREATHS:
		var at := Vector2(w[0], w[1])
		_prism(_circle(at, 0.55, 8), land, land + 0.34, PK_JUNIPER.darkened(0.15), PK_JUNIPER, M_STONE, M_STONE)
		_prism(_circle(at, 0.3, 6), land + 0.2, land + 0.44, w[2], w[2], M_STONE, M_STONE)
		_kbox(at.x - 0.5, at.x + 0.5, at.y + 0.5, at.y + 0.62, land, land + 0.2, Color("#f4f1ea"))
		_kbox(at.x - 0.5, at.x + 0.5, at.y + 0.62, at.y + 0.74, land, land + 0.12, Color("#c8313a"))
	for k in 14:
		var at := Vector2(-1238.6, -1689.9).lerp(Vector2(-1226.6, -1696.3), k / 13.0) + Vector2(0.0, 0.35 * float((k * 5) % 3))
		var glass := Color("#b8322f") if k % 3 != 0 else Color("#e6b04a")
		_prism(_circle(at, 0.13, 5), land, land + 0.34, glass, PK_LAMP, M_LAMP if k % 2 == 0 else M_STONE, M_LAMP)


## "Przejście kanałami": the ruined wall, the priest beside it, soldiers going down the manhole.
func _pk_kanaly() -> void:
	var gk: float = map.terrain_height(PK_KANALY.x, PK_KANALY.y) + 0.1
	var fwd := PK_KANALY_FWD.normalized()
	_o = PK_KANALY
	_a = fwd
	_b = Vector2(-fwd.y, fwd.x)
	for k in 5:
		var v := -1.4 + 0.65 * k
		_lbox(-0.5 - 0.08 * float(k % 2), v, 0.62, 0.33, gk - 0.4, gk + 1.15 + 0.16 * float((k * 3) % 4), PK_BRONZE_DARK if k % 2 == 0 else PK_BRONZE, M_STONE, PK_BRONZE.lightened(0.1))
	_prism(_circle(_w(1.2, 0.5), 0.62, 8), gk - 0.1, gk + 0.06, PK_BRONZE, PK_BRONZE_DARK.darkened(0.4), M_STONE, M_STONE)
	_pk_priest(_w(0.2, -2.1), fwd, gk)
	_pk_fighter(_w(-0.3, 0.9), fwd, gk + 0.75, 2.5, 3)
	_pk_fighter(_w(0.55, -0.6), (fwd + _b * 0.4).normalized(), gk, 2.5, 1)
	_pk_fighter(_w(1.2, 0.5), fwd, gk - 0.75, 2.5, 4)
	_o = PK_KANALY
	_a = fwd
	_b = Vector2(-fwd.y, fwd.x)
	_collide(_rect(0.0, -0.4, 1.7, 2.3))


## The bed on the square's west side: a kerb of low granite blocks, dark soil, spreading junipers and
## a strip of flowers towards the square. The trees themselves are the map's.
func _pk_bed() -> void:
	var ring := kit_ccw(PK_BED)
	var low := INF
	for p in ring:
		var y: float = map.terrain_height(p.x, p.y)
		low = minf(low, y)
	# The ground falls to the square, so the bed's top follows it corner by corner.
	var tops: Array = []
	var foots: Array = []
	for p in ring:
		tops.append(map.terrain_height(p.x, p.y) + 0.45)
		foots.append(low - 0.5)
	_pk_solid(ring, tops, ring, foots, 0.0, PK_GRANITE.darkened(0.1), Color("#66553f"))
	_collide(ring)
	var n := ring.size()
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var length := a.distance_to(b)
		var count := maxi(1, roundi(length / 2.2))
		for k in count:
			var p := a.lerp(b, (k + 0.06) / count)
			var q := a.lerp(b, (k + 0.94) / count)
			var y: float = maxf(map.terrain_height(p.x, p.y), map.terrain_height(q.x, q.y)) + 0.62
			kit_front_out(p, q, _out(ring, a, b))
			_kbox(0.0, p.distance_to(q), -0.45, 0.05, y - 0.7, y, PK_GRANITE.lightened(0.02 * float(k % 3)))
	var line := [Vector2(-1252.0, -1678.6), Vector2(-1248.8, -1679.6), Vector2(-1247.4, -1674.0), Vector2(-1244.6, -1677.6), Vector2(-1243.4, -1671.6),
			Vector2(-1241.2, -1670.4), Vector2(-1238.8, -1667.0), Vector2(-1236.4, -1664.6), Vector2(-1234.6, -1662.0), Vector2(-1231.6, -1661.8),
			Vector2(-1231.2, -1657.8), Vector2(-1228.0, -1655.8)]
	for k in line.size():
		_pk_bush(line[k], 1.55 + 0.22 * float((k * 5) % 4), 0.95 + 0.12 * float((k * 3) % 4), PK_JUNIPER if k % 3 != 1 else PK_JUNIPER_PALE)
	for k in 26:
		var t := float(k % 13) / 12.0
		var at := Vector2(-1241.8, -1680.4).lerp(Vector2(-1238.8, -1676.0), t) if k < 13 else Vector2(-1232.6, -1665.2).lerp(Vector2(-1226.0, -1656.2), t)
		at += Vector2(-0.8, 0.5) * float(k % 2) * 0.9
		var y: float = map.terrain_height(at.x, at.y) + 0.4
		_prism(_circle(at, 0.36, 5), y, y + 0.34, PK_FLOWERS[k % 3], PK_FLOWERS[(k + 1) % 3], M_STONE, M_STONE)


## One spreading juniper: a low skirt and a smaller crown, eight-sided and turned against each other.
func _pk_bush(at: Vector2, r: float, h: float, colour: Color) -> void:
	var y: float = map.terrain_height(at.x, at.y) + 0.35
	_frustum(_circle(at, r, 7), y, _circle(at + Vector2(0.15, -0.1), r * 0.72, 7), y + h * 0.6, colour.darkened(0.12), colour)
	_frustum(_circle(at + Vector2(0.15, -0.1), r * 0.72, 7), y + h * 0.6, _circle(at + Vector2(0.3, -0.15), r * 0.25, 7), y + h, colour, colour.lightened(0.08))


## One bronze insurgent at `at` heading `fwd`, standing on y, `h` tall. Poses: 0 running, 1
## kneeling with a rifle, 2 running with a rifle raised, 3 bending down over the manhole,
## 4 half in the manhole (only the chest and arms show).
func _pk_fighter(at: Vector2, fwd: Vector2, y: float, h: float, pose: int) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_o = at
	_a = fwd.normalized()
	_b = Vector2(-_a.y, _a.x)
	var k := h / 2.3
	var bz := PK_BRONZE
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
	_prism(_circle(hp, 0.11 * k, 6), head.y - 0.27 * k, head.y + 0.12 * k, bz.lightened(0.08), none, M_STONE)
	_prism(_circle(hp, 0.16 * k, 6), head.y + 0.08 * k, head.y + 0.2 * k, PK_BRONZE_DARK, PK_BRONZE_DARK, M_STONE, M_STONE)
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
			_beam(butt, muzzle, 0.07 * k, PK_BRONZE_DARK)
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
func _pk_priest(at: Vector2, fwd: Vector2, y: float) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_o = at
	_a = fwd.normalized()
	_b = Vector2(-_a.y, _a.x)
	var bz := PK_BRONZE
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


# --- Komora Celna, the old customs house on the corner of Długa and Miodowa ---

func _build_komora_celna(_site: Dictionary) -> void:
	_g = _ground_under(KOMORA)
	var g := _g
	_pk_walls(KOMORA, KOMORA_EAVE - 0.3, KOMORA_WALL)
	var ridge := _pk_hip(KOMORA, KOMORA_EAVE, KOMORA_RIDGE, 8.2, 8.2, [PK_RED, PK_RED_DARK.lightened(0.05), PK_RED_DARK, PK_RED])
	_pk_eave(KOMORA, KOMORA_EAVE, KOMORA_TRIM, 0.55)
	for side: Array in [[0, 8], [1, 2], [2, 7], [3, 4]]:
		var width := _pk_front(KOMORA, side[0])
		# The ochre plinth with its cellar windows.
		_kquad(0.0, width, g - 0.4, g + 2.3, 0.03, KOMORA_BASE)
		kit_ledge(0.0, width, g + 2.3, 0.16, KOMORA_TRIM, 0.1)
		for u: float in _pk_bays(width, side[1], 0.5):
			kit_face(0.03)
			kit_casement(u, g + 0.75, 0.75, 0.5, KOMORA_TRIM, PK_GLASS, Bars.MULLION, false)
			kit_face(0.0)
			kit_tenement_window(u, g + 3.5, 2.35, 0.66, PK_WHITE, KOMORA_TRIM, Head.HOOD, PK_GLASS)
			kit_ledge(u - 0.95, u + 0.95, g + 3.05, 0.2, KOMORA_TRIM, 0.16)
			kit_tenement_window(u, g + 7.9, 1.75, 0.62, PK_WHITE, KOMORA_TRIM, Head.NONE, PK_GLASS, Bars.CROSS)
			kit_ledge(u - 0.9, u + 0.9, g + 7.45, 0.2, KOMORA_TRIM, 0.18)
	# Two rows of dark zinc dormers towards Długa, one towards the garden.
	var rise := (KOMORA_RIDGE - KOMORA_EAVE) / (KOMORA[0].distance_to(KOMORA[3]) * 0.5 + 0.35)
	_pk_dormers(KOMORA, 0, [3.6, 6.9, 10.2, 13.5, 16.8, 20.1, 23.4], 1.5, KOMORA_EAVE, rise, PK_ZINC, PK_WHITE)
	_pk_dormers(KOMORA, 0, [7.4, 10.7, 14.0, 17.3, 19.9], 4.4, KOMORA_EAVE, rise, PK_ZINC, PK_WHITE)
	_pk_dormers(KOMORA, 2, [6.2, 12.0, 17.8], 1.7, KOMORA_EAVE, rise, PK_ZINC, PK_WHITE)
	_pk_dormers(KOMORA, 1, [8.45], 1.6, KOMORA_EAVE, (KOMORA_RIDGE - KOMORA_EAVE) / 8.55, PK_ZINC, PK_WHITE)
	_pk_front(KOMORA, 2)
	for spot: Array in [[8.6, -4.6], [15.0, -4.9]]:
		kit_pitch_rooflight(Vector3(spot[0], g + KOMORA_EAVE - (spot[1] - 0.35) * rise, spot[1]), Vector2(0.9, 1.3), Vector2(0.0, -rise), PK_FELT_DARK, PK_GLASS)
	_pk_chimneys(ridge, KOMORA_RIDGE, [0.0, 0.5, 1.0], 1.5)


## White plastered chimneys along a ridge, at the given shares of its length.
func _pk_chimneys(ridge: PackedVector2Array, high: float, shares: Array, wide: float, colour := PK_WHITE) -> void:
	kit_front(ridge[0], ridge[1])
	var width := ridge[0].distance_to(ridge[1])
	for t: float in shares:
		kit_chimney(clampf(width * t, 0.3, width - 0.3), 0.9, _g + high - 1.8, 3.1, colour.darkened(0.05), wide, PK_FELT_DARK)


# --- The red-roofed row down Długa: the orange house, its cream end, the palace wing in the garden ---

func _build_dluga_red_row(_site: Dictionary) -> void:
	_g = _ground_under(DLUGA_ROW)
	var g := _g
	_pk_walls(DLUGA_ROW, DLUGA_EAVE - 0.3, DLUGA_ORANGE)
	_pk_walls(DLUGA_END, 11.0 - 0.3, DLUGA_CREAM)
	# The street slope climbs to a ridge past the middle; behind it lies a flat zinc deck.
	var r := _ring_out(DLUGA_ROW, 0.35)
	var back_n := r[1].lerp(r[2], 0.62)
	var back_s := r[0].lerp(r[3], 0.62)
	var ridge_s := back_s.lerp(back_n, 0.17)
	_pk_slope(r[0], r[1], back_n, ridge_s, DLUGA_EAVE, DLUGA_RIDGE, PK_RED, 1.1)
	_pk_slope(r[3], r[0], ridge_s, ridge_s, DLUGA_EAVE, DLUGA_RIDGE, PK_RED_DARK, 1.1)
	_pk_slope(r[2], r[3], ridge_s, back_n, DLUGA_EAVE + 1.4, DLUGA_RIDGE, PK_FELT, 1.4)
	_wall(r[2], r[3], g + DLUGA_EAVE - 0.3, g + DLUGA_EAVE + 1.4, _out(r, r[2], r[3]), DLUGA_CREAM)
	_pk_party(r[1], r[2], back_n)
	_pk_eave(DLUGA_ROW, DLUGA_EAVE, DLUGA_ORANGE.lightened(0.35), 0.4)
	var rise := (DLUGA_RIDGE - DLUGA_EAVE) / (DLUGA_ROW[1].distance_to(DLUGA_ROW[2]) * 0.62 + 0.6)
	_pk_dormers(DLUGA_ROW, 0, [6.4, 10.4, 14.4, 18.4, 22.4], 1.7, DLUGA_EAVE, rise, PK_RED_DARK, PK_WHITE)
	_pk_chimneys(PackedVector2Array([ridge_s, back_n]), DLUGA_RIDGE, [0.02, 0.45, 0.97], 1.6)
	for side: Array in [[0, 8], [2, 8]]:
		var width := _pk_front(DLUGA_ROW, side[0])
		_kquad(0.0, width, g - 0.4, g + 2.2, 0.03, DLUGA_ORANGE.darkened(0.14))
		kit_ledge(0.0, width, g + 2.2, 0.14, DLUGA_ORANGE.lightened(0.25), 0.08)
		for u: float in _pk_bays(width, side[1], 0.4):
			kit_casement(u, g + 0.7, 0.75, 0.5, PK_WHITE, PK_GLASS, Bars.MULLION, false)
			for y: float in [3.0, 6.2, 9.4]:
				kit_casement(u, g + y, 1.7, 0.58, PK_WHITE, PK_GLASS, Bars.CROSS, true, DLUGA_ORANGE.lightened(0.28))
	# The cream end house under its own hip.
	var ends := _pk_hip(DLUGA_END, 11.0, 16.4, 4.6, 0.6, [PK_RED, PK_RED, PK_RED_DARK, PK_RED])
	_pk_eave(DLUGA_END, 11.0, DLUGA_CREAM.lightened(0.2), 0.4)
	for side: Array in [[0, 5], [1, 2], [3, 2]]:
		var width := _pk_front(DLUGA_END, side[0])
		_kquad(0.0, width, g - 0.4, g + 1.9, 0.03, DLUGA_CREAM.darkened(0.12))
		for u: float in _pk_bays(width, side[1], 0.5):
			for y: float in [2.6, 5.5, 8.3]:
				kit_casement(u, g + y, 1.6, 0.55, PK_WHITE, PK_GLASS, Bars.CROSS, true, DLUGA_CREAM.lightened(0.3))
	_pk_dormers(DLUGA_END, 0, [6.5, 11.5], 1.5, 11.0, 1.05, PK_RED_DARK, PK_WHITE)
	_pk_chimneys(ends, 16.4, [0.1], 1.2)
	_pk_garden_wing()


## The upright triangle that closes a roof against the higher house next door.
func _pk_party(a: Vector2, b: Vector2, top: Vector2) -> void:
	var flat := Vector2(-1.0, -1.0)
	var out := Vector2(-(b - a).y, (b - a).x).normalized()
	_mode = M_STONE
	_tri(Vector3(a.x, _g + DLUGA_EAVE, a.y), Vector3(b.x, _g + DLUGA_EAVE, b.y), Vector3(top.x, _g + DLUGA_RIDGE, top.y), Vector3(out.x, 0.0, out.y),
			PK_WHITE, flat, flat, flat, -1.0)
	_tri(Vector3(top.x, _g + DLUGA_RIDGE, top.y), Vector3(b.x, _g + DLUGA_EAVE, b.y), Vector3(b.x, _g + DLUGA_EAVE + 1.4, b.y), Vector3(out.x, 0.0, out.y),
			PK_WHITE, flat, flat, flat, -1.0)


## The wing across the garden and the gate link with its columns.
func _pk_garden_wing() -> void:
	var g := _g
	_pk_walls(DLUGA_WING, 10.7, DLUGA_CREAM.lightened(0.25))
	_pk_walls(DLUGA_LINK, 8.2, DLUGA_CREAM.lightened(0.25))
	_pk_flat_roof(DLUGA_LINK, 8.6, DLUGA_CREAM.lightened(0.25), PK_FELT, PK_WHITE)
	var ridge := _pk_hip(DLUGA_WING, 11.0, 17.4, 8.0, 8.0, [PK_RED, PK_RED, PK_RED_DARK, PK_RED_DARK])
	_pk_eave(DLUGA_WING, 11.0, PK_WHITE, 0.5)
	for side: Array in [[0, 7], [1, 4], [2, 7], [3, 4]]:
		var width := _pk_front(DLUGA_WING, side[0])
		_kquad(0.0, width, g - 0.4, g + 1.7, 0.03, DLUGA_CREAM.darkened(0.12))
		for u: float in _pk_bays(width, side[1], 0.6):
			kit_tenement_window(u, g + 2.7, 2.3, 0.62, PK_WHITE, PK_WHITE.darkened(0.04), Head.LINTEL, PK_GLASS)
			kit_casement(u, g + 7.4, 1.6, 0.58, PK_WHITE, PK_GLASS, Bars.CROSS, true, PK_WHITE.darkened(0.04))
	var rise := 6.4 / 8.8
	_pk_dormers(DLUGA_WING, 2, [8.0, 19.6], 1.8, 11.0, rise, PK_ZINC, PK_WHITE)
	_pk_dormers(DLUGA_WING, 1, [8.4], 1.8, 11.0, rise, PK_ZINC, PK_WHITE)
	_pk_front(DLUGA_WING, 1)
	for k in 5:
		kit_pitch_rooflight(Vector3(5.0 + 1.7 * k, g + 11.0 + 1.35 * rise, -1.0), Vector2(0.8, 1.0), Vector2(0.0, -rise), PK_WHITE, PK_GLASS)
	_pk_chimneys(ridge, 17.4, [0.0, 1.0], 1.4)
	var gate := _pk_front(DLUGA_LINK, 2)
	_kquad(gate * 0.5 - 1.4, gate * 0.5 + 1.4, g, g + 5.4, 0.03, Color("#4c4a48"))
	kit_colonnade(0.7, gate - 0.7, 4, 0.75, g, g + 7.6, PK_WHITE, 0.33)
	_kbox(0.0, gate, 0.0, 1.2, g + 7.6, g + 8.5, PK_WHITE)
	_pk_front(DLUGA_LINK, 0)
	_kbox(3.6, 8.2, -4.2, -1.6, g + 8.2, g + 11.0, PK_WHITE.darkened(0.03))


# --- Długa 19 and Schillera 4, the pale five-storey blocks with glass boxes on the roof ---

func _build_dluga_19(_site: Dictionary) -> void:
	_pk_block(D19, Color("#ecdfb9"), Color("#5a4540"), Color("#e4dccb"))


func _build_schillera_4(_site: Dictionary) -> void:
	_pk_block(S4, Color("#edd9b4"), Color("#6b4c42"), Color("#e9e2d4"))


## One block: three stairs of flats, each with a stack of loggias, narrow stair windows and pairs of
## rooms; blank white ends; a low felt roof with three glazed stair lights and two ribs.
func _pk_block(ring: PackedVector2Array, wall: Color, panel: Color, end: Color) -> void:
	_g = _ground_under(ring)
	var g := _g
	_pk_walls(ring, BLOCK_TOP, wall)
	var eave := BLOCK_TOP
	var roof := _pk_hip(ring, eave, eave + 0.75, 0.0, 0.0, [PK_FELT, PK_FELT, PK_FELT.darkened(0.05), PK_FELT], 60.0, 0.25)
	for e: int in [1, 3]:
		var width := _pk_front(ring, e)
		_kquad(0.0, width, g - 0.4, g + eave, 0.03, end)
		_ktri(0.0, g + eave, width, g + eave, width * 0.5, g + eave + 0.72, 0.03, end)
	kit_ledge_ring(ring, g + eave - 0.3, 0.3, PK_WHITE, 0.25)
	for side: int in [0, 2]:
		var width := _pk_front(ring, side)
		_kquad(0.0, width, g - 0.4, g + BLOCK_FIRST - 0.5, 0.03, Color("#9b948a"))
		kit_flat(3.6)
		for part in 3:
			var at := width * part / 3.0
			var stack := at + (13.6 if side == 0 else 11.2)
			# White strips between the bays, the full height of the wall.
			for u: float in [0.25, 5.2, 8.3]:
				_kquad(at + u - 0.16, at + u + 0.16, g + BLOCK_FIRST - 0.5, g + eave - 0.3, 0.03, PK_WHITE)
			_kbox(stack - 2.7, stack - 2.5, 0.0, 1.25, g + BLOCK_FIRST - 0.2, g + eave - 0.2, PK_WHITE)
			_kbox(stack + 2.5, stack + 2.7, 0.0, 1.25, g + BLOCK_FIRST - 0.2, g + eave - 0.2, PK_WHITE)
			# The lowest balcony hangs at a car's roof: it stops the car like the wall behind it.
			_collide(PackedVector2Array([_w(stack - 2.7, 0.0), _w(stack - 2.7, 1.25), _w(stack + 2.7, 1.25), _w(stack + 2.7, 0.0)]), false)
			_kquad(stack - 2.5, stack + 2.5, g + BLOCK_FIRST - 0.2, g + eave - 0.3, 0.03, wall.darkened(0.16))
			for floor in 5:
				var y := g + BLOCK_FIRST + BLOCK_STOREY * floor
				kit_casements([at + 1.9, at + 3.7], [y + 0.85], 1.45, 0.62, PK_WHITE, PK_GLASS, Bars.MULLION)
				kit_casements([at + 6.1, at + 7.4], [y + 0.85], 1.45, 0.42, PK_WHITE, PK_GLASS, Bars.NONE)
				if side == 0:
					kit_casement(at + 9.7, y + 0.85, 1.45, 0.72, PK_WHITE, PK_GLASS, Bars.MULLION)
				else:
					kit_casement(at + 15.2, y + 0.85, 1.45, 0.72, PK_WHITE, PK_GLASS, Bars.MULLION)
				kit_face(0.03)
				kit_casement(stack - 1.2, y + 0.1, 2.1, 0.95, PK_WHITE, PK_GLASS, Bars.MULLION, false)
				kit_casement(stack + 1.3, y + 0.85, 1.4, 0.85, PK_WHITE, PK_GLASS, Bars.MULLION, false)
				kit_face(0.0)
				_kbox(stack - 2.5, stack + 2.5, 0.0, 1.2, y - 0.14, y, PK_WHITE.darkened(0.12))
				var tint := panel.lerp([Color("#8a5a48"), Color("#d9cfba"), Color("#4a3f3d"), Color("#a6683f")][(floor * 3 + part * 2 + side) % 4], 0.45)
				_kbox(stack - 2.5, stack + 2.5, 1.12, 1.22, y, y + 0.95, tint)
				if (floor * 2 + part * 5 + side) % 5 == 0:
					# An awning let down, or washing on the line.
					_kquad(stack - 2.2, stack - 0.4, y + 1.15, y + 2.2, 1.1, Color("#d8d3c6"))
	# A few small windows by the corners of the blank ends.
	_pk_front(ring, 1)
	for floor in 5:
		kit_casement(1.6, g + BLOCK_FIRST + 0.9 + BLOCK_STOREY * floor, 1.2, 0.5, PK_WHITE, PK_GLASS, Bars.MULLION)
	var deck := g + eave + 0.45
	kit_front(roof[0], roof[1])
	var long := roof[0].distance_to(roof[1])
	for k in 3:
		_pk_stair_light(long * (float(k) + 0.5) / 3.0, deck)
	for k in 2:
		_kbox(long * float(k + 1) / 3.0 - 0.3, long * float(k + 1) / 3.0 + 0.3, -4.9, 4.9, deck - 0.3, deck + 0.85, PK_FELT.lightened(0.1))
	for spot: Array in [[4.0, 3.4], [13.6, -3.6], [22.0, 3.8], [30.2, -3.9], [38.8, 3.5], [46.4, -3.4]]:
		_kbox(spot[0] - 0.35, spot[0] + 0.35, spot[1] - 0.35, spot[1] + 0.35, deck - 0.4, deck + 0.7, PK_FELT_DARK)


## A white glazed box over a stair: sloping glass between white bars.
func _pk_stair_light(u: float, deck: float) -> void:
	_kbox(u - 2.5, u + 2.5, -1.75, 1.75, deck - 0.4, deck + 0.75, PK_WHITE.darkened(0.06))
	_frustum(_rect(u, 0.0, 2.6, 1.85), deck + 0.75, _rect(u, 0.0, 2.1, 0.35), deck + 1.45, Color("#d7dedd"), Color("#e9ecea"))
	for k in 5:
		var at := u - 2.2 + 1.1 * k
		for s: float in [-1.0, 1.0]:
			var a := _w(at, 1.85 * s)
			var b := _w(lerpf(at, u, 0.18), 0.35 * s)
			_beam(Vector3(a.x, deck + 0.8, a.y), Vector3(b.x, deck + 1.5, b.y), 0.1, PK_FELT_DARK)


# --- Miodowa 23, the long block over the shops ---

func _build_miodowa_23(_site: Dictionary) -> void:
	_g = _ground_under(M23)
	var g := _g
	_pk_walls(M23, M23_TOP - 0.35, M23_WALL)
	_pk_flat_roof(M23, M23_TOP, PK_WHITE, PK_FELT, PK_WHITE.darkened(0.08))
	_prism(M23_SHOPS, g - 0.8, g + 4.55, M23_BROWN, PK_FELT_DARK, M_STONE, M_STONE)
	_collide(M23_SHOPS)
	_m23_street()
	_m23_yard()
	# The Długa end: a white wall with one column of balconies; the far end: two columns.
	var width := _pk_front(M23, 7)
	_kquad(0.0, width, g - 0.4, g + M23_TOP, 0.03, PK_WHITE)
	_kquad(width - 5.0, width, g - 0.3, g + 4.4, 0.055, M23_BROWN)
	kit_face(0.055)
	kit_shop_pane(width - 2.6, g + 0.5, g + 3.6, 1.7, PK_WHITE, PK_SHOP, Color("#ffd89a"))
	kit_face(0.03)
	for floor in 4:
		var y := g + M23_FIRST + M23_STOREY * floor
		kit_casement(width * 0.62, y + 0.1, 2.15, 1.0, PK_WHITE, PK_GLASS, Bars.THIRDS, false)
		kit_balcony_run(width * 0.62 - 2.5, width * 0.62 + 1.6, y, Rail.SOLID, M23_WALL.lightened(0.15), M23_WALL.darkened(0.2), 1.3)
	kit_face(0.0)
	width = _pk_front(M23, 3)
	for floor in 5:
		var y := g + M23_TOP - 15.6 + M23_STOREY * floor
		for part in 2:
			var u := width * (0.27 + 0.48 * part)
			_kquad(u - 2.3, u + 2.3, y - 0.1, y + 2.7, 0.03, M23_WALL.darkened(0.15))
			kit_face(0.03)
			kit_casement(u, y + 0.1, 2.15, 1.5, PK_WHITE, PK_GLASS, Bars.THIRDS, false)
			kit_face(0.0)
			kit_balcony_run(u - 2.3, u + 2.3, y, Rail.SOLID, Color("#ead9b2"), M23_WALL.darkened(0.2), 1.3)
	# Flues, vents and the white lift house on the felt.
	_pk_front(M23, 0)
	var deck := g + M23_TOP - 0.35
	for k in 13:
		var u := 3.2 + 4.15 * k
		var v := -3.2 if k % 2 == 0 else -8.6
		_kbox(u - 0.75, u + 0.75, v - 0.32, v + 0.32, deck - 0.1, deck + 0.95, PK_FELT.lightened(0.12))
		_kbox(u + 1.6, u + 2.0, -5.6, -5.2, deck - 0.1, deck + 0.75, PK_WHITE.darkened(0.12))
	_kbox(38.4, 41.0, -7.6, -5.2, deck - 0.1, deck + 2.1, PK_WHITE)
	_kbox(38.2, 41.2, -7.8, -5.0, deck + 2.1, deck + 2.25, PK_FELT_DARK)


## Miodowa: brown shop fronts in the podium, four floors of beige render over it, cut by tall strips
## of stair glass between white fins.
func _m23_street() -> void:
	var g := _g
	var width := _pk_front(M23, 6)
	kit_flat(3.4)
	_kquad(0.12, width - 0.12, g + M23_TOP - 0.55, g + M23_TOP - 0.35, 0.055, PK_WHITE)
	var part := width / 4.0
	for k in 4:
		var at := part * k
		var stair := at + 1.7
		_kquad(stair - 1.35, stair + 1.35, g + 4.6, g + M23_TOP - 0.4, 0.03, Color("#4f5a61"))
		for fin: float in [stair - 1.45, stair + 1.45]:
			_kbox(fin - 0.14, fin + 0.14, 0.0, 0.42, g + 4.6, g + M23_TOP - 0.35, PK_WHITE)
		kit_face(0.03)
		kit_curtain_grid(stair - 1.3, stair + 1.3, [g + 4.7, g + 6.8, g + 8.9, g + 11.0, g + 13.1, g + 15.2, g + 16.9], 3, PK_GLASS, PAL_ALUMINIUM)
		kit_face(0.0)
		for fin: float in [at + 6.6, at + 10.6]:
			_kquad(fin - 0.18, fin + 0.18, g + 4.7, g + M23_TOP - 0.55, 0.055, PK_WHITE)
		for floor in 4:
			var y := g + M23_FIRST + 0.85 + M23_STOREY * floor
			for w: Array in [[4.7, 0.78], [8.0, 0.62], [9.6, 0.62], [12.4, 1.05]]:
				if at + w[0] < width - 1.2:
					kit_casement(at + w[0], y, 1.5, w[1], PK_WHITE, PK_GLASS, Bars.THIRDS if float(w[1]) > 0.9 else Bars.MULLION)
	width = _pk_front(PackedVector2Array([M23_SHOPS[3], M23_SHOPS[2]]), 0, "retail")
	kit_ledge(0.0, width, g + 4.1, 0.45, M23_BROWN.lightened(0.12), 0.5)
	for k in 14:
		var u := width * (float(k) + 0.5) / 14.0
		if k % 5 == 3:
			_kquad(u - 1.0, u + 1.0, g, g + 3.0, 0.055, PK_WHITE.darkened(0.08))
			_kquad(u - 0.6, u + 0.6, g, g + 2.5, 0.08, PAL_DARK_DOOR)
		else:
			kit_shop_pane(u, g + 0.35, g + 3.3, 1.55, PK_WHITE if k % 3 == 0 else PAL_DARK_STEEL, PK_SHOP, Color("#ffd89a"))
			_kquad(u - 1.6, u + 1.6, g + 3.4, g + 3.95, 0.055, [Color("#3b2f2b"), Color("#4f6b4a"), Color("#8f3f36"), Color("#d8cfbe")][k % 4])


## The yard: white walls, and balconies of every flat's own colour standing out in stacks.
func _m23_yard() -> void:
	var g := _g
	var width := _pk_front(M23, 0)
	kit_flat(3.6)
	_kquad(0.0, width, g - 0.4, g + 1.6, 0.03, Color("#a39c90"))
	_kquad(0.0, width, g + 1.6, g + M23_TOP - 0.4, 0.03, Color("#ece5d6"))
	kit_face(0.03)
	var tints: Array[Color] = [Color("#f0ece2"), Color("#d8c9a8"), Color("#b9795a"), Color("#e6dfd0"), Color("#8f8c84")]
	for part in 7:
		var at := width * part / 7.0
		_kquad(at + 0.3, at + 0.62, g + 1.6, g + M23_TOP - 0.4, 0.055, M23_WALL.darkened(0.06))
		for floor in 5:
			var y := g + 1.95 + 2.98 * floor
			kit_casement(at + 1.75, y + 0.85, 1.45, 0.72, PK_WHITE, PK_GLASS, Bars.MULLION)
			kit_casement(at + 4.1, y + 0.1, 2.15, 0.85, PK_WHITE, PK_GLASS, Bars.MULLION, false)
			kit_casement(at + 6.4, y + 0.85, 1.45, 0.72, PK_WHITE, PK_GLASS, Bars.MULLION)
			if floor > 0:
				kit_balcony_run(at + 2.9, at + 5.4, y, Rail.SOLID, tints[(part * 3 + floor * 2) % 5], PK_WHITE.darkened(0.15), 1.25)
	kit_face(0.0)


# --- Miodowa 26, the long classicist house beside the cathedral ---

func _build_miodowa_26(_site: Dictionary) -> void:
	_g = _ground_under(M26)
	var g := _g
	_pk_walls(M26, M26_EAVE - 0.3, M26_WALL)
	_pk_walls(M26_SQUARE, M26_EAVE - 0.3, M26_WALL)
	var ridge := _pk_hip(M26, M26_EAVE, M26_RIDGE, 5.0, 0.0, [M26_ROOF, M26_ROOF, M26_ROOF.darkened(0.06), M26_ROOF.lightened(0.04)], 0.9)
	_pk_hip(M26_SQUARE, M26_EAVE, M26_RIDGE - 0.1, 0.0, 4.6, [M26_ROOF.lightened(0.04), M26_ROOF, M26_ROOF.darkened(0.06), M26_ROOF], 0.9)
	for e: Array in [[M26, 1], [M26_SQUARE, 3]]:
		var ring: PackedVector2Array = e[0]
		var width := _pk_front(ring, e[1])
		_ktri(0.0, g + M26_EAVE - 0.3, width, g + M26_EAVE - 0.3, width * 0.5, g + M26_RIDGE - 0.15, 0.0, M26_WALL)
	_pk_eave(M26, M26_EAVE, PK_WHITE, 0.5)
	_pk_eave(M26_SQUARE, M26_EAVE - 0.04, PK_WHITE, 0.46)   # under the other wing's where they meet
	_m26_front(M26, 0, 12, 6)
	_m26_front(M26_SQUARE, 0, 7, 3)
	var width := _pk_front(M26, 2)
	for u: float in _pk_bays(width, 10, 6.0):
		for y: float in [1.6, 6.0, 10.2]:
			kit_casement(u, g + y, 1.7, 0.55, PK_WHITE, PK_GLASS, Bars.CROSS)
	# The pediment over the square.
	width = _pk_front(M26_SQUARE, 0)
	kit_ledge(width * 0.5 - 4.4, width * 0.5 + 4.4, g + M26_EAVE, 0.25, PK_WHITE, 0.6)
	var out := _b
	_o = _w(width * 0.5, 0.0)
	_b = -_a
	_a = out   # the gable's ridge runs out over the front
	_gable(0.35, -3.4, 0.0, 4.2, g + M26_EAVE + 0.25, 1.9, M26_WALL, M26_ROOF, false)
	_pk_chimneys(ridge, M26_RIDGE, [0.12, 0.42, 0.7, 0.93], 1.1, M26_WALL)
	_pk_front(M26, 0)
	var rise := (M26_RIDGE - M26_EAVE) / 5.05
	for u: float in [5.6, 11.8, 18.2, 24.4, 30.8]:
		kit_pitch_rooflight(Vector3(u, g + M26_EAVE + 2.75 * rise, -2.4), Vector2(0.8, 1.1), Vector2(0.0, -rise), PK_FELT_DARK, PK_GLASS)


## Salmon rusticated ground floor, tall windows on the first floor, square ones under the cornice.
func _m26_front(ring: PackedVector2Array, edge: int, bays: int, door: int) -> void:
	var g := _g
	var width := _pk_front(ring, edge)
	_kquad(0.0, width, g - 0.4, g + 4.9, 0.03, M26_BASE)
	for k in 5:
		_kquad(0.0, width, g + 0.75 + 0.8 * k, g + 0.83 + 0.8 * k, 0.05, M26_BASE.darkened(0.16))
	kit_ledge(0.0, width, g + 4.9, 0.3, PK_WHITE, 0.2)
	kit_ledge(0.0, width, g + 9.35, 0.18, PK_WHITE, 0.12)
	var cols := _pk_bays(width, bays, 0.6)
	for k in cols.size():
		var u := cols[k]
		kit_face(0.05)
		if k == door:
			kit_door(u, g, 3.6, 0.95, PAL_DARK_DOOR, PK_WHITE)
		else:
			kit_casement(u, g + 1.75, 1.75, 0.6, PK_WHITE, PK_GLASS, Bars.CROSS, true, M26_BASE.lightened(0.2))
		kit_face(0.0)
		kit_tenement_window(u, g + 5.95, 2.45, 0.62, PK_WHITE, PK_WHITE.darkened(0.03), Head.LINTEL, PK_GLASS)
		kit_casement(u, g + 10.3, 1.6, 0.6, PK_WHITE, PK_GLASS, Bars.CROSS, true, PK_WHITE.darkened(0.03))


# --- Długa 22, the pink house that closes the square to the east ---

func _build_dluga_22(_site: Dictionary) -> void:
	_g = _ground_under(D22)
	var g := _g
	_pk_walls(D22, D22_EAVE - 0.3, D22_WALL)
	# Its square end is copper, the rest red sheet: the slopes are cut at the first ridge chimney.
	var r := _ring_out(D22, 0.4)
	var start := (r[0] + r[1]) * 0.5
	var end := (r[2] + r[3]) * 0.5
	var a := start.lerp(end, 0.17)
	var b := start.lerp(end, 0.86)
	var cut := 0.2
	var street := r[1].lerp(r[2], cut)
	var garden := r[0].lerp(r[3], cut)
	var top := a.lerp(b, 0.05)
	_pk_slope(r[0], r[1], a, a, D22_EAVE, D22_RIDGE, D22_GREEN, 0.9)
	_pk_slope(r[1], street, top, a, D22_EAVE, D22_RIDGE, D22_GREEN.darkened(0.05), 0.9)
	_pk_slope(garden, r[0], a, top, D22_EAVE, D22_RIDGE, D22_GREEN.darkened(0.08), 0.9)
	_pk_slope(street, r[2], b, top, D22_EAVE, D22_RIDGE, D22_SHEET, 1.0)
	_pk_slope(r[3], garden, top, b, D22_EAVE, D22_RIDGE, D22_SHEET.darkened(0.08), 1.0)
	_pk_slope(r[2], r[3], b, b, D22_EAVE, D22_RIDGE, D22_SHEET.lightened(0.05), 1.0)
	_pk_eave(D22, D22_EAVE, D22_TRIM, 0.5)
	for side: Array in [[0, 5], [1, 14], [2, 4], [3, 13]]:
		var width := _pk_front(D22, side[0])
		_kquad(0.0, width, g - 0.4, g + 4.1, 0.03, D22_WALL.darkened(0.1))
		kit_ledge(0.0, width, g + 4.1, 0.24, D22_TRIM, 0.18)
		var cols := _pk_bays(width, side[1], 0.6)
		for k in cols.size():
			var u := cols[k]
			kit_face(0.03)
			if side[0] == 1 or (side[0] == 0 and k in [1, 2, 3]):
				_kquad(u - 0.95, u + 0.95, g, g + 3.4, 0.055, D22_TRIM)
				_kquad(u - 0.72, u + 0.72, g, g + 3.15, 0.08, Color("#5b4338"))
				kit_face(0.08)
				kit_shop_pane(u, g + 0.7, g + 2.95, 0.62, PAL_OAK, PK_SHOP, Color("#ffd89a"))
			else:
				kit_casement(u, g + 1.4, 1.6, 0.55, PK_WHITE, PK_GLASS, Bars.CROSS, true, D22_TRIM)
			kit_face(0.0)
			kit_tenement_window(u, g + 5.2, 2.0, 0.58, PK_WHITE, D22_TRIM, Head.LINTEL, PK_GLASS)
			kit_casement(u, g + 9.2, 1.7, 0.56, PK_WHITE, PK_GLASS, Bars.CROSS, true, D22_TRIM)
	var ridge := PackedVector2Array([top, b])
	_pk_chimneys(ridge, D22_RIDGE, [0.04, 0.4, 0.8], 1.8)
	_pk_front(D22, 1)
	var rise := (D22_RIDGE - D22_EAVE) / 7.9
	for k in 7:
		for pair in 2:
			kit_pitch_rooflight(Vector3(13.0 + 4.3 * k + 1.1 * pair, g + D22_EAVE + 2.9 * rise, -2.5), Vector2(0.7, 1.2), Vector2(0.0, -rise), PK_WHITE, PK_GLASS)


# --- Świętojerska 9, the teachers' training centre: two parallel wings and a low hall between them ---

func _build_swietojerska_9(_site: Dictionary) -> void:
	_g = _ground_under(SW9_WEST)
	var g := _g
	for ring: PackedVector2Array in [SW9_WEST, SW9_EAST]:
		_pk_walls(ring, SW9_TOP - 0.35, SW9_WALL, 2.4)
		_pk_flat_roof(ring, SW9_TOP, PK_WHITE, SW9_ROOF, PK_WHITE.darkened(0.05))
		for side: int in [0, 2]:
			var width := _pk_front(ring, side, "public_dark")
			_sw9_bands(width)
		for side: int in [1, 3]:
			var width := _pk_front(ring, side)
			_kquad(0.0, width, g - 2.3, g + SW9_TOP - 0.35, 0.03, SW9_END)
			# The stair's glazed slot in the pink end.
			_kquad(width * 0.42, width * 0.58, g + 0.2, g + SW9_TOP - 0.6, 0.055, PK_WHITE)
			_kquad(width * 0.44, width * 0.56, g + 3.0, g + SW9_TOP - 1.2, 0.08, PK_GLASS)
			_kquad(width * 0.45, width * 0.55, g + 0.2, g + 2.5, 0.08, PAL_DARK_DOOR)
		_pk_front(ring, 0)
		var deck := g + SW9_TOP - 0.35
		_kbox(0.6, 45.0, -8.1, -7.7, deck - 0.05, deck + 0.18, SW9_ROOF.darkened(0.12))
		for k in 9:
			var u := 4.0 + 4.7 * k
			_kbox(u - 0.8, u + 0.8, -4.6 - 5.0 * float(k % 2), -4.1 - 5.0 * float(k % 2), deck - 0.1, deck + 0.7, SW9_ROOF.lightened(0.15))
	_pk_walls(SW9_LINK, 6.25, SW9_WALL, 2.4)
	_pk_flat_roof(SW9_LINK, 6.6, SW9_WALL, SW9_ROOF.darkened(0.08), PK_WHITE)
	for side: int in [1, 3]:
		var width := _pk_front(SW9_LINK, side, "public_dark")
		kit_curtain_grid(1.0, width - 1.0, [g + 0.6, g + 3.0, g + 5.6], 7, PK_GLASS, PK_WHITE)
	_pk_front(SW9_LINK, 1)
	_kbox(6.4, 9.6, -7.6, -5.4, g + 6.2, g + 8.2, PK_WHITE)


## Three floors of ribbon windows: white frames in cream bands, a pier every third pane.
func _sw9_bands(width: float) -> void:
	var g := _g
	var bays := int(width / 3.05)
	_kquad(0.0, width, g - 2.3, g + 0.7, 0.03, Color("#a49d92"))
	for floor in 3:
		var y := g + 1.5 + 3.55 * floor
		_kquad(0.2, width - 0.2, y - 0.12, y + 2.02, 0.03, PK_WHITE)
		for bay in bays:
			var u := width * (float(bay) + 0.5) / bays
			kit_casement(u, y, 1.9, 1.22, PK_WHITE, PK_GLASS, Bars.THIRDS, false)
		for bay in bays + 1:
			var u := clampf(width * float(bay) / bays, 0.16, width - 0.16)
			_kbox(u - 0.16, u + 0.16, 0.0, 0.16, y - 0.5, y + 2.4, SW9_WALL.lightened(0.12))
