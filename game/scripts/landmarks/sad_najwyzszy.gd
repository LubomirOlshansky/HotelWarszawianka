extends "res://scripts/landmarks/shared.gd"
## The Supreme Court and the Institute of National Remembrance on Plac Krasińskich (site
## `sad_najwyzszy`; Marek Budzyński and Zbigniew Badowski, 1999), built whole from photos and the
## 3D view (docs/landmarks/specs/sad_najwyzszy.md): mirror glass wings round the square, the bridge
## over the street, green patinated columns under pale beams, and gardens on every roof.
##
## Two plan frames, in metres. Main (`_sam`): u north-west along the court's front from its south
## corner, v into the block. Institute (`_sai`): u north-east along its front from the palace's end,
## v away from the square. Both fronts meet at main (99.6, 0). Heights are over the square's street
## (`_g`); one roof level runs round the whole site, the ground does not.

const SAD_O := Vector2(-1264.6, -1696.5)
const SAD_U := Vector2(-0.5655, -0.8247)
const SAD_V := Vector2(0.8247, -0.5655)
const SAD_IPN_O := Vector2(-1387.3, -1739.1)
const SAD_IPN_U := Vector2(0.859, -0.512)
const SAD_IPN_V := Vector2(-0.512, -0.859)

const SAD_ROOF := 16.8  # the garden roof (measured: 23.0 m above sea datum, the street at 6.2)
const SAD_UPPER := 20.3  # the court's upper block
const SAD_BEAM_Y := 11.0
const SAD_BEAM_TOP_Y := 12.8
const SAD_BRIDGE_Y := 7.2  # the bridge's flat underside over the street
const SAD_LIFT_Y := 3.8  # the lower lifted corners beside it
const SAD_JOINT_Y := 4.3  # where the two lengths of copper cladding meet
const SAD_WELL_Y := 8.9  # the glass roofs over the court rooms, at the bottom of the light wells
const SAD_RIM := 1.3  # the pale roof edge's width

const SAD_MIRROR := Color("#8fc4dc")
const SAD_MULLION := Color("#2f5f78")
const SAD_DEEP := Color("#3f7f95")  # the glass in the columns' shade
const SAD_WELL := Color("#3f8aa8")
const SAD_TEAL := Color("#4f9a94")
const SAD_COLUMN := Color("#a9c8bb")
const SAD_STREAK := Color("#5d8d7d")
const SAD_PALE := Color("#c9dcd3")
const SAD_CAPITAL := Color("#9fb5aa")
const SAD_RELIEF := Color("#d3dfd5")
const SAD_LETTER := Color("#33403d")
const SAD_BEAM := Color("#c3cfc6")
const SAD_GROOVE := Color("#93a39b")
const SAD_SOFFIT := Color("#43484a")
const SAD_EDGE := Color("#d3d6b4")
const SAD_SOIL := Color("#737355")
const SAD_LAWN := Color("#79a350")
const SAD_MOSS := Color("#80803a")
const SAD_TUFT := Color("#77803f")
const SAD_PATH := Color("#8b8480")
const SAD_DECK := Color("#a5a29b")
const SAD_ZINC := Color("#7fa3b8")
const SAD_PLANT := Color("#cfd0c6")
const SAD_DARK := Color("#39424a")
const SAD_WATER := Color("#2f5663")
const SAD_POLE := Color("#d9dde0")
const SAD_WHITE := Color("#f2f2ee")
const SAD_RED := Color("#d3273e")

## The mapped roof outline (main frame): the court, the north wing and the Institute in one ring.
const SAD_RING: Array[Vector2] = [Vector2(0, 0), Vector2(99.6, 0), Vector2(104.5, -77.1), Vector2(118.6, -76.3),
	Vector2(113.4, 8.1), Vector2(106.8, 39.6), Vector2(92.6, 39.3), Vector2(96.9, 15.9), Vector2(83.4, 15.9),
	Vector2(83.4, 38.8), Vector2(61.0, 38.8), Vector2(61.0, 42.3), Vector2(45.4, 42.3), Vector2(45.4, 38.8),
	Vector2(0.0, 38.8)]


func _sam(u: float, v: float) -> Vector2:
	return SAD_O + SAD_U * u + SAD_V * v


func _sai(u: float, v: float) -> Vector2:
	return SAD_IPN_O + SAD_IPN_U * u + SAD_IPN_V * v


func _sam_ring(pts: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in pts:
		ring.append(_sam(p.x, p.y))
	return kit_ccw(ring)


func _sai_ring(pts: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in pts:
		ring.append(_sai(p.x, p.y))
	return kit_ccw(ring)


func _sam_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _sam_ring([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


func _sai_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _sai_ring([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


## Every mapped piece of the two buildings: their outlines, columns, beams and glass porches. The
## map's three measured blocks have their middles inside these outlines, so they go too.
func _find_sad_najwyzszy() -> void:
	var parts: Array[Dictionary] = []
	for area: PackedVector2Array in [_sam_rect(-45.0, 118.0, -9.0, 50.0), _sai_rect(-5.0, 66.0, -8.0, 18.0)]:
		for b in _parts_in(area, func(b: Dictionary) -> bool: return float(b["h"]) < 20.0):
			if not parts.has(b):
				parts.append(b)
	if parts.size() < 40:
		return
	var zone: Array = []
	for b in parts:
		zone.append(_pts(b["p"]))
	_add_site("sad_najwyzszy", zone)
	sites[-1]["parts"] = parts


func _build_sad_najwyzszy(site: Dictionary) -> void:
	# The street's level before both fronts: a mean, because the ground falls 2.5 m to the back.
	_g = 0.0
	var probes := [_sam(20.0, -7.0), _sam(60.0, -7.0), _sai(20.0, -5.0), _sai(48.0, -5.0)]
	for p: Vector2 in probes:
		_g += map.terrain_height(p.x, p.y) / probes.size()
	kit_use(Use.OFFICE)
	_sad_walls()
	_sad_roof_edge()
	_sad_upper()
	_sad_gardens()
	_sad_court()
	kit_flood(FLOOD_WARM)
	_sad_piers(site["parts"])
	_flood = false


## One face of mirror glass from a to b (main frame points as plan metres), looking to `side`. The
## skin's 2.4 x 3.8 m grid is drawn at 1.5 x 1.75 m, the real panes. `deep`: in the columns' shade.
func _sad_glass(a: Vector2, b: Vector2, y0: float, y1: float, side: Vector2, run := 0.0, deep := false) -> void:
	var dir := (b - a).normalized()
	var out := Vector2(-dir.y, dir.x)
	if out.dot(side) < 0.0:
		out = -out
	var keep := _mode
	# The halls behind the piers stay nearly dark at night, the offices do not.
	_mode = skin_use(S_DARK, Use.SERVICE) if deep else skin_use(S_MIRROR, Use.OFFICE)
	var su := 1.0 if deep else 1.6
	var sy := 1.0 if deep else 2.17
	var u0 := run * su
	var u1 := (run + a.distance_to(b)) * su
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
			Vector3(out.x, 0.0, out.y), SAD_DEEP if deep else SAD_MIRROR,
			Vector2(u0, (y0 - _g) * sy), Vector2(u1, (y0 - _g) * sy), Vector2(u1, (y1 - _g) * sy),
			Vector2(u0, (y1 - _g) * sy), SAD_UPPER * sy)
	if not deep and side != SAD_V and a.distance_to(b) > 12.0 and y1 > _g + 12.0 and not is_equal_approx(y0, _g + SAD_WELL_Y):
		# Some of the mullions stand proud: the vertical lines that read from the street.
		_mode = M_STONE
		var n := roundi(a.distance_to(b) / 3.6)
		var h := dir * 0.08
		for k in range(1, n):
			var m := a.lerp(b, float(k) / n) + out * 0.04
			_wall(m - h, m + h, y0, y1, out, SAD_MULLION)
	_mode = keep


## A level strip `h` metres tall across a glass face, proud of its mullions.
func _sad_line(a: Vector2, b: Vector2, y: float, h: float, side: Vector2, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	_wall(a + side * 0.07, b + side * 0.07, y, y + h, side, col)
	_mode = keep


## Glass down to the lowest ground under the face.
func _sad_foot(a: Vector2, b: Vector2) -> float:
	var y := INF
	for k in 5:
		var p := a.lerp(b, k / 4.0)
		y = minf(y, map.terrain_height(p.x, p.y))
	return y - 0.5


func _sad_walls() -> void:
	var roof := _g + SAD_ROOF
	var beam := _g + SAD_BEAM_Y
	# The court's two fronts behind the columns: deep glass in the shade, mirror glass over the beam.
	for f: Array in [[_sam(0, 0), _sam(99.6, 0), -SAD_V], [_sam(0, 0), _sam(0, 38.8), -SAD_U],
			[_sai(62.9, 0), _sai(77.3, 0), -SAD_IPN_V], [_sai(5.3, 0), _sai(35.2, 0), -SAD_IPN_V]]:
		_sad_glass(f[0], f[1], _sad_foot(f[0], f[1]), beam, f[2], 0.0, true)
	_sad_glass(_sam(0, 0), _sam(99.6, 0), beam, roof, -SAD_V)
	_sad_glass(_sam(0, 0), _sam(0, 38.8), beam, roof, -SAD_U)
	_sad_glass(_sai(0, 0), _sai(77.3, 0), beam, roof, -SAD_IPN_V)
	# The Institute: its south-west end and both long sides, lifted off the ground in steps beside
	# and over the street.
	_sad_glass(_sai(0, 0), _sai(0, 14.2), _g + SAD_LIFT_Y, roof, -SAD_IPN_U)
	for f: Array in [[0.0, 5.3, SAD_LIFT_Y], [35.2, 39.2, SAD_LIFT_Y], [39.2, 57.1, SAD_BRIDGE_Y], [57.1, 62.9, SAD_LIFT_Y]]:
		_sad_glass(_sai(f[0], 0), _sai(f[1], 0), _g + float(f[2]), beam, -SAD_IPN_V, f[0])
		_sad_glass(_sai(f[0], 14.2), _sai(f[1], 14.2), _g + float(f[2]), roof, SAD_IPN_V, f[0])
	for f: Array in [[5.3, 35.2], [62.9, 84.6]]:
		var a := _sai(f[0], 14.2)
		var b := _sai(f[1], 14.2)
		_sad_glass(a, b, _sad_foot(a, b), roof, SAD_IPN_V, f[0])
	# The dark transoms that read from the street, and the bridge's dark edge.
	for f: Array in [[_sai(0, 14.2), _sai(39.2, 14.2), [3.9, 7.4, 10.6, 13.8], SAD_IPN_V], [_sai(39.2, 14.2), _sai(57.1, 14.2), [10.6, 13.8], SAD_IPN_V],
			[_sai(57.1, 14.2), _sai(84.6, 14.2), [3.9, 7.4, 10.6, 13.8], SAD_IPN_V], [_sam(113.4, 8.1), _sam(106.8, 39.6), [3.5, 7.0, 10.5, 14.0], SAD_U],
			[_sai(39.8, 0), _sai(56.5, 0), [10.6], -SAD_IPN_V], [_sai(0, 0), _sai(77.3, 0), [14.6], -SAD_IPN_V],
			[_sam(0, 0), _sam(99.6, 0), [14.6], -SAD_V], [_sam(0, 0), _sam(0, 38.8), [14.6], -SAD_U]]:
		for h: float in f[2]:
			_sad_line(f[0], f[1], _g + h, 0.12, f[3], SAD_MULLION)
	_sad_line(_sai(39.2, 0), _sai(57.1, 0), _g + SAD_BRIDGE_Y, 0.4, -SAD_IPN_V, SAD_SOFFIT)
	_sad_line(_sai(39.2, 14.2), _sai(57.1, 14.2), _g + SAD_BRIDGE_Y, 0.4, SAD_IPN_V, SAD_SOFFIT)
	_sad_glass(_sai(39.2, 0), _sai(39.2, 14.2), _g + SAD_LIFT_Y, _g + SAD_BRIDGE_Y, SAD_IPN_U)
	_sad_glass(_sai(57.1, 0), _sai(57.1, 14.2), _g + SAD_LIFT_Y, _g + SAD_BRIDGE_Y, -SAD_IPN_U)
	# Under the lifted parts: the recessed ground floors and the flat dark undersides.
	for line: Array in [[Vector2(5.3, 0), Vector2(5.3, 14.2)],
			[Vector2(35.2, 0), Vector2(34.9, 5.3), Vector2(36.4, 6.7), Vector2(36.4, 12.8), Vector2(34.4, 14.2)],
			[Vector2(62.9, 0), Vector2(62.8, 5.0), Vector2(60.1, 4.5), Vector2(60.1, 11.9), Vector2(62.0, 14.2)]]:
		for k in line.size() - 1:
			var p: Vector2 = line[k]
			var q: Vector2 = line[k + 1]
			var n := (q - p).normalized()
			# the body stands at the far side of its street edge: out is towards the gap
			var side := SAD_IPN_U * n.y - SAD_IPN_V * n.x
			if p.x < 10.0 or p.x > 50.0:
				side = -side
			_sad_glass(_sai(p.x, p.y), _sai(q.x, q.y), _sad_foot(_sai(p.x, p.y), _sai(q.x, q.y)), _g + SAD_LIFT_Y, side, k * 7.0, true)
	_mode = M_STONE
	_soffit(_sai_rect(0.0, 5.3, 0.0, 14.2), _g + SAD_LIFT_Y, SAD_SOFFIT)
	_soffit(_sai_rect(34.4, 39.2, 0.0, 14.2), _g + SAD_LIFT_Y, SAD_SOFFIT)
	_soffit(_sai_rect(39.2, 57.1, 0.0, 14.2), _g + SAD_BRIDGE_Y, SAD_SOFFIT)
	_soffit(_sai_rect(57.1, 62.9, 0.0, 14.2), _g + SAD_LIFT_Y, SAD_SOFFIT)
	for v: float in [7.7, 13.6]:  # two thin round posts under the palace's corner
		var post := _circle(_sai(1.9, v), 0.27, 8)
		_prism(post, _sad_foot(post[0], post[4]), _g + SAD_LIFT_Y, SAD_GROOVE, Color(0, 0, 0, 0), M_STONE)
		_collide(post)
	# The north wing: its street side, its far end with the lifted corner, the open court's sides.
	for f: Array in [[Vector2(113.4, 8.1), Vector2(106.8, 39.6), SAD_U], [Vector2(106.8, 39.6), Vector2(96.3, 39.4), SAD_V],
			[Vector2(94.8, 27.3), Vector2(96.9, 15.9), -SAD_U], [Vector2(96.9, 15.9), Vector2(83.4, 15.9), SAD_V],
			[Vector2(83.4, 15.9), Vector2(83.4, 38.8), SAD_U], [Vector2(83.4, 38.8), Vector2(61.0, 38.8), SAD_V],
			[Vector2(45.4, 38.8), Vector2(0.0, 38.8), SAD_V]]:
		var a := _sam(f[0].x, f[0].y)
		var b := _sam(f[1].x, f[1].y)
		_sad_glass(a, b, _sad_foot(a, b), roof, f[2])
	var lift := _g + 5.5
	_sad_glass(_sam(94.8, 27.3), _sam(92.6, 39.3), lift, roof, -SAD_U)
	_sad_glass(_sam(92.6, 39.3), _sam(96.3, 39.4), lift, roof, SAD_V)
	_sad_glass(_sam(94.8, 27.3), _sam(96.3, 39.4), _g - 3.5, lift, -SAD_U, 0.0, true)
	_mode = M_STONE
	_soffit(_sam_ring([Vector2(94.8, 27.3), Vector2(92.6, 39.3), Vector2(96.3, 39.4)]), lift, SAD_SOFFIT)
	# The staircase bay at the back, on two posts over a recess.
	var low := _g + 7.4
	_sad_glass(_sam(61.0, 42.3), _sam(45.4, 42.3), _g + SAD_BEAM_Y, roof, SAD_V)
	_sad_glass(_sam(61.0, 38.8), _sam(61.0, 42.3), _g + SAD_BEAM_Y, roof, SAD_U)
	_sad_glass(_sam(45.4, 38.8), _sam(45.4, 42.3), low, roof, -SAD_U)
	_sad_glass(_sam(55.7, 42.3), _sam(45.4, 42.3), low, _g + SAD_BEAM_Y, SAD_V)
	_sad_glass(_sam(55.7, 33.0), _sam(55.7, 42.3), low, _g + SAD_BEAM_Y, SAD_U)
	_sad_glass(_sam(60.2, 33.0), _sam(46.0, 33.0), _g - 3.5, _g + SAD_BEAM_Y, SAD_V, 0.0, true)
	_sad_glass(_sam(60.2, 33.0), _sam(60.2, 38.8), _g - 3.5, _g + SAD_BEAM_Y, -SAD_U, 0.0, true)
	_sad_glass(_sam(46.0, 33.0), _sam(46.0, 38.8), _g - 3.5, low, SAD_U, 0.0, true)
	_mode = M_STONE
	_soffit(_sam_rect(45.4, 55.7, 33.0, 42.3), low, SAD_SOFFIT)
	_soffit(_sam_rect(55.7, 61.0, 33.0, 42.3), _g + SAD_BEAM_Y, SAD_SOFFIT)
	# Cars meet only what stands on the ground: the street under the bridge stays open.
	_collide(_sam_ring([Vector2(0, 0), Vector2(99.6, 0), Vector2(100.5, -14.4), Vector2(105.6, -14.1), Vector2(105.2, -16.9),
			Vector2(112.6, -16.4), Vector2(114.8, -14.3), Vector2(113.4, 8.1), Vector2(106.8, 39.6), Vector2(96.3, 39.5),
			Vector2(94.8, 26.8), Vector2(96.9, 15.9), Vector2(83.4, 15.9), Vector2(83.4, 38.8), Vector2(60.2, 38.8),
			Vector2(60.2, 33.0), Vector2(46.0, 33.0), Vector2(46.0, 38.8), Vector2(0.0, 38.8)]))
	_collide(_sai_ring([Vector2(5.3, 0), Vector2(35.2, 0), Vector2(34.9, 5.3), Vector2(36.4, 6.7), Vector2(36.4, 12.8),
			Vector2(34.4, 14.2), Vector2(5.3, 14.2)]))


## The court's upper block as the roof garden goes round it.
func _sad_upper_ring() -> PackedVector2Array:
	return _sam_rect(6.0, 75.3, 13.1, 38.9)


## The pale edge that runs round every roof, and the soil inside it.
func _sad_roof_edge() -> void:
	var ring := _sam_ring(SAD_RING)
	var inner := _ring_out(ring, -SAD_RIM)
	var y := _g + SAD_ROOF
	_mode = M_STONE
	_strip(inner, ring, y, SAD_EDGE)
	_band(ring, 0.05, y - 0.35, y + 0.0, SAD_EDGE)
	for bed in Geometry2D.clip_polygons(inner, _sad_upper_ring()):
		if absf(_area(bed)) > 4.0:
			_cap(bed, y - 0.3, SAD_SOIL)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, y - 0.3, y, -_out(inner, a, b), SAD_EDGE.darkened(0.15))


## The upper block: a glazed storey with a plant deck behind, two deep light wells with glass roofs
## at the bottom (the court rooms), and the zinc roof over the curved glass of the main hall.
func _sad_upper() -> void:
	var base := _g + SAD_ROOF - 0.3
	var y := _g + SAD_UPPER
	var front := SAD_V * -1.0
	_sad_glass(_sam(6.0, 13.1), _sam(75.3, 13.1), base, y, front)
	_sad_glass(_sam(6.0, 13.1), _sam(6.0, 38.8), base, y, -SAD_U)
	_sad_glass(_sam(75.3, 13.1), _sam(75.3, 38.8), base, y, SAD_U)
	_sad_glass(_sam(6.0, 38.8), _sam(75.3, 38.8), _g + SAD_ROOF, y, SAD_V)
	_mode = M_STONE
	for r: Array in [[6.0, 75.3, 13.1, 15.1], [6.0, 7.7, 15.1, 23.4], [44.1, 60.4, 15.1, 23.4], [74.4, 75.3, 15.1, 23.4],
			[6.0, 75.3, 23.4, 24.6], [6.0, 75.3, 37.6, 38.8], [6.0, 7.2, 24.6, 37.6], [74.1, 75.3, 24.6, 37.6]]:
		_cap_piece(_sam_rect(r[0], r[1], r[2], r[3]), y, SAD_EDGE)
	var deck := _sam_rect(7.2, 74.1, 24.6, 37.6)
	_cap_piece(deck, y - 0.7, SAD_DECK)
	for i in deck.size():
		_wall(deck[i], deck[(i + 1) % deck.size()], y - 0.7, y, -_out(deck, deck[i], deck[(i + 1) % deck.size()]), SAD_EDGE.darkened(0.15))
	for w: Array in [[7.7, 44.1, 5], [60.4, 74.4, 2]]:
		var u0: float = w[0]
		var u1: float = w[1]
		var floor_y := _g + SAD_WELL_Y
		_sad_glass(_sam(u0, 15.1), _sam(u1, 15.1), floor_y, y, SAD_V)
		_sad_glass(_sam(u0, 23.4), _sam(u1, 23.4), floor_y, y, -SAD_V)
		_sad_glass(_sam(u0, 15.1), _sam(u0, 23.4), floor_y, y, SAD_U)
		_sad_glass(_sam(u1, 15.1), _sam(u1, 23.4), floor_y, y, -SAD_U)
		_mode = M_STONE
		_cap_piece(_sam_rect(u0, u1, 15.1, 23.4), floor_y, SAD_DARK)
		var pitch := (u1 - u0) / float(w[2])
		for k in int(w[2]):
			var a := u0 + pitch * k + 0.8
			_prism(_sam_rect(a, a + pitch - 1.6, 15.7, 22.8), floor_y, floor_y + 0.8, SAD_ZINC, SAD_WELL, M_STONE, M_STONE)
			for j in 3:
				var x := a + (pitch - 1.6) * (j + 1) / 4.0
				_cap_piece(_sam_rect(x - 0.06, x + 0.06, 15.7, 22.8), floor_y + 0.84, SAD_WHITE)
	for c: Vector2 in [Vector2(67.5, 29.6), Vector2(36.7, 29.9), Vector2(21.8, 29.9)]:
		_sad_grate(_sam_rect(c.x - 4.2, c.x + 4.2, c.y - 2.7, c.y + 2.7), y - 0.7, 2.1)
	_prism(_sam_rect(10.5, 14.0, 32.0, 34.6), y - 0.7, y + 1.0, SAD_PLANT, SAD_EDGE, M_STONE, M_STONE)
	_sad_hall(y)


## A plant room under an open lattice of pale beams.
func _sad_grate(ring: PackedVector2Array, y0: float, h: float) -> void:
	_prism(ring, y0, y0 + h, SAD_PLANT.darkened(0.25), SAD_DARK, M_STONE, M_STONE)
	_mode = M_STONE
	var a := ring[0]
	var b := ring[1]
	var c := ring[3]
	for t: float in [0.03, 0.26, 0.5, 0.74, 0.97]:
		_sad_bar(a.lerp(b, t), c.lerp(ring[2], t), y0 + h + 0.04)
	for t: float in [0.05, 0.35, 0.65, 0.95]:
		_sad_bar(a.lerp(c, t), b.lerp(ring[2], t), y0 + h + 0.08)


func _sad_bar(a: Vector2, b: Vector2, y: float) -> void:
	var s := (b - a).normalized().orthogonal() * 0.17
	_quad(Vector3(a.x - s.x, y, a.y - s.y), Vector3(b.x - s.x, y, b.y - s.y), Vector3(b.x + s.x, y, b.y + s.y),
			Vector3(a.x + s.x, y, a.y + s.y), Vector3.UP, SAD_PLANT)


## A roof face through plan points with a height each, looking up.
func _sad_slope(p: Array, col: Color) -> void:
	var q: Array[Vector3] = []
	for c: Vector3 in p:
		var at := _sam(c.x, c.y)
		q.append(Vector3(at.x, c.z, at.y))
	var n := (q[1] - q[0]).cross(q[2] - q[0]).normalized()
	if n.y < 0.0:
		n = -n
	_tri(q[0], q[1], q[2], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	if q.size() > 3:
		_tri(q[0], q[2], q[3], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The main hall's top: a curved glass slope rising from the front roof, a row of small roof lights,
## a moss roof, and a zinc roof in a U that rises to the back.
func _sad_hall(y: float) -> void:
	_mode = M_STONE
	var low := _g + SAD_ROOF - 0.2
	var front := [Vector2(39.0, 1.9), Vector2(45.5, 1.7), Vector2(52.0, 1.6), Vector2(58.5, 1.7), Vector2(64.5, 2.4)]
	var back := [Vector2(43.4, 9.4), Vector2(47.8, 7.6), Vector2(52.4, 7.0), Vector2(57.0, 7.6), Vector2(61.7, 9.4)]
	var rise := y - 0.3
	for k in 4:
		var f0: Vector2 = front[k]
		var f1: Vector2 = front[k + 1]
		var b0: Vector2 = back[k]
		var b1: Vector2 = back[k + 1]
		_sad_slope([Vector3(f0.x, f0.y, low), Vector3(f1.x, f1.y, low), Vector3(b1.x, b1.y, rise), Vector3(b0.x, b0.y, rise)], SAD_ZINC.lerp(SAD_DEEP, 0.55))
		_sad_slope([Vector3(b0.x, b0.y, rise), Vector3(b1.x, b1.y, rise), Vector3(b1.x, 13.1, y), Vector3(b0.x, 13.1, y)], SAD_EDGE)
		for j in 2:  # the roof lights along the curve
			var c := b0.lerp(b1, 0.25 + 0.5 * j) + Vector2(0.0, 1.1)
			var up := _sam_rect(c.x - 0.65, c.x + 0.65, c.y - 0.45, c.y + 0.45)
			_prism(up, rise - 0.3, y + 0.25, SAD_PLANT, SAD_MIRROR, M_STONE, M_STONE)
	# its two glass cheeks
	for e: Array in [[front[0], back[0], -SAD_U], [front[4], back[4], SAD_U]]:
		var f: Vector2 = e[0]
		var b: Vector2 = e[1]
		var pf := _sam(f.x, f.y)
		var pb := _sam(b.x, b.y)
		var n := (pb - pf).normalized().orthogonal()
		if n.dot(e[2]) < 0.0:
			n = -n
		var n3 := Vector3(n.x, 0.0, n.y)
		_tri(Vector3(pf.x, low, pf.y), Vector3(pb.x, low, pb.y), Vector3(pb.x, rise, pb.y), n3, SAD_DEEP,
				Vector2(0, 0), Vector2(8, 0), Vector2(8, 3), 3.0)
		_sad_glass(pb, _sam(b.x, 13.1), low, rise, e[2], 0.0, true)
	# the zinc U and the moss roof it holds
	var z0 := y + 1.4
	var z1 := y + 3.3
	var mid := lerpf(z0, z1, 0.5)
	for q: Array in [[45.0, 47.4, 11.5, 21.0, z0, mid], [56.6, 59.0, 11.5, 21.0, z0, mid], [45.0, 59.0, 21.0, 31.4, mid, z1]]:
		_sad_slope([Vector3(q[0], q[2], q[4]), Vector3(q[1], q[2], q[4]), Vector3(q[1], q[3], q[5]), Vector3(q[0], q[3], q[5])], SAD_ZINC)
	_sad_slope([Vector3(47.4, 11.5, y + 0.3), Vector3(56.6, 11.5, y + 0.3), Vector3(56.6, 21.0, y + 0.8), Vector3(47.4, 21.0, y + 0.8)], SAD_MOSS)
	for w: Array in [[Vector2(45.0, 11.5), Vector2(45.0, 31.4), z0, z1, -SAD_U], [Vector2(59.0, 11.5), Vector2(59.0, 31.4), z0, z1, SAD_U],
			[Vector2(45.0, 31.4), Vector2(59.0, 31.4), z1, z1, SAD_V], [Vector2(47.4, 11.5), Vector2(47.4, 21.0), z0, mid, SAD_U],
			[Vector2(56.6, 11.5), Vector2(56.6, 21.0), z0, mid, -SAD_U], [Vector2(47.4, 21.0), Vector2(56.6, 21.0), mid, mid, -SAD_V],
			[Vector2(45.0, 11.5), Vector2(47.4, 11.5), z0, z0, -SAD_V], [Vector2(56.6, 11.5), Vector2(59.0, 11.5), z0, z0, -SAD_V]]:
		var a := _sam(w[0].x, w[0].y)
		var b := _sam(w[1].x, w[1].y)
		var n := Vector3(w[4].x, 0.0, w[4].y)
		_quad(Vector3(a.x, y - 0.7, a.y), Vector3(b.x, y - 0.7, b.y), Vector3(b.x, w[3], b.y), Vector3(a.x, w[2], a.y), n, SAD_ZINC.darkened(0.12))
	_quad(_sa3(47.4, 11.5, y - 0.7), _sa3(56.6, 11.5, y - 0.7), _sa3(56.6, 11.5, y + 0.3), _sa3(47.4, 11.5, y + 0.3),
			Vector3(-SAD_V.x, 0.0, -SAD_V.y), SAD_EDGE)


func _sa3(u: float, v: float, y: float) -> Vector3:
	var p := _sam(u, v)
	return Vector3(p.x, y, p.y)


## The roof gardens: lawns, paths with their round beds, shrubs, plant and the flagpoles.
func _sad_gardens() -> void:
	var y := _g + SAD_ROOF - 0.3
	_mode = M_STONE
	# North wing and the corner between the wings.
	_cap_piece(_sam_ring([Vector2(76.6, 1.3), Vector2(98.3, 1.3), Vector2(98.3, 14.6), Vector2(82.1, 14.6), Vector2(82.1, 37.5), Vector2(76.6, 37.5)]), y + 0.03, SAD_LAWN)
	_cap_piece(_sam_ring([Vector2(98.4, 1.3), Vector2(112.3, 1.3), Vector2(112.0, 8.0), Vector2(107.6, 27.0), Vector2(96.6, 26.5), Vector2(98.4, 16.0)]), y + 0.03, SAD_LAWN)
	for p: Array in [[Vector2(105.2, 3.4), Vector2(79.6, 3.4)], [Vector2(80.4, 4.2), Vector2(80.4, 37.5)]]:
		_sad_path(_sam(p[0].x, p[0].y), _sam(p[1].x, p[1].y), 1.7, y + 0.06 + 0.03 * float(p[0].x < 100.0))
	_cap_piece(_circle(_sam(89.5, 9.4), 1.7, 8), y + 0.06, SAD_MOSS)
	# The Institute: lawns either side of the cross path with its round bed.
	_cap_piece(_sai_rect(38.0, 77.0, 1.3, 12.9), y + 0.03, SAD_LAWN)
	_sad_path(_sai(47.3, 1.3), _sai(47.3, 12.9), 1.7, y + 0.06)
	_sad_path(_sai(47.3, 4.6), _sai(76.4, 4.6), 1.5, y + 0.09)
	_sad_path(_sai(76.0, 5.3), _sai(76.6, -1.0), 1.5, y + 0.12)
	_cap_piece(_circle(_sai(47.3, 7.4), 2.4, 10), y + 0.13, SAD_PATH)
	_cap_piece(_circle(_sai(47.3, 7.4), 1.3, 8), y + 0.17, SAD_TUFT)
	_sad_grate(_sai_rect(17.6, 22.4, 4.1, 9.9), y, 1.7)
	_prism(_sai_rect(25.5, 34.6, 5.4, 8.2), y, y + 1.3, SAD_PLANT, SAD_BEAM, M_STONE, M_STONE)
	_prism(_sai_rect(69.0, 74.6, 8.7, 11.7), y, y + 1.2, SAD_PLANT, SAD_PLANT.darkened(0.15), M_STONE, M_STONE)
	_prism(_sam_rect(67.0, 74.0, 3.0, 9.6), y, y + 1.1, SAD_PLANT, SAD_PLANT.darkened(0.15), M_STONE, M_STONE)
	_prism(_sam_rect(14.0, 25.5, 5.4, 7.8), y, y + 1.0, SAD_PLANT, SAD_BEAM, M_STONE, M_STONE)
	# The glass blade over the joint of the wings, highest at the street.
	var tip := _sa3(113.0, 6.6, y + 4.0)
	var foot: Array[Vector3] = [_sa3(113.4, 1.4, y + 0.3), _sa3(101.8, 9.4, y + 0.3), _sa3(112.0, 13.2, y + 0.3)]
	var mid: Vector3 = (foot[0] + foot[1] + foot[2]) / 3.0
	_mode = M_STONE
	for k in 3:
		var p: Vector3 = foot[k]
		var q: Vector3 = foot[(k + 1) % 3]
		var n := (q - p).cross(tip - p).normalized()
		if n.dot((p + q) * 0.5 - mid) < 0.0:
			n = -n
		_tri(p, q, tip, n, SAD_MIRROR if k == 2 else SAD_ZINC, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for t: Array in [[_sam(108.0, 31.0), 1.8], [_sam(100.5, 33.5), 1.6], [_sam(103.5, 36.0), 1.7], [_sam(98.8, 18.4), 1.3],
			[_sai(20.0, 11.5), 1.5], [_sai(37.0, 9.0), 1.5], [_sai(53.0, 10.6), 1.6], [_sai(58.5, 11.0), 1.8], [_sai(64.0, 10.2), 1.5],
			[_sai(54.0, 2.4), 1.2], [_sai(62.0, 2.5), 1.3]]:
		_varso_tree(t[0], y, 1.7 * float(t[1]), t[1])
	for p: Vector2 in [_sam(52.0, 0.7), _sam(56.0, 0.7), _sai(37.4, 0.7), _sai(39.6, 0.7), _sai(56.6, 0.7), _sai(58.8, 0.7)]:
		_sad_flag(p, _g + SAD_ROOF)


func _sad_path(a: Vector2, b: Vector2, w: float, y: float) -> void:
	var s := (b - a).normalized().orthogonal() * w * 0.5
	_quad(Vector3(a.x - s.x, y, a.y - s.y), Vector3(b.x - s.x, y, b.y - s.y), Vector3(b.x + s.x, y, b.y + s.y),
			Vector3(a.x + s.x, y, a.y + s.y), Vector3.UP, SAD_PATH)


func _sad_flag(p: Vector2, y: float) -> void:
	_prism(_square(p, 0.07), y - 0.3, y + 6.0, SAD_POLE, SAD_POLE, M_STONE, M_STONE)
	_mode = M_STONE
	var d := Vector2(0.94, 0.34)
	var a := p + d * 0.08
	var b := p + d * 2.0
	for k in 2:
		var y0 := y + 4.7 + 0.6 * k
		var n := d.orthogonal()
		for s: float in [1.0, -1.0]:
			_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0 - 0.25, b.y), Vector3(b.x, y0 + 0.35, b.y), Vector3(a.x, y0 + 0.6, a.y),
					Vector3(n.x * s, 0.0, n.y * s), [SAD_RED, SAD_WHITE][k])


## The small open court: Faith, Hope and Love carry the beam over shallow water, and a glass room
## stands askew beside them.
func _sad_court() -> void:
	var floor_y := INF
	for p: Vector2 in [_sam(85.0, 17.0), _sam(94.0, 17.0), _sam(85.0, 26.0)]:
		floor_y = minf(floor_y, map.terrain_height(p.x, p.y))
	var pool := _sam_rect(84.6, 95.6, 16.6, 22.6)
	_prism(pool, floor_y - 0.3, _mean_ground(pool) + 0.25, SAD_BEAM, SAD_WATER, M_STONE, M_STONE)
	_collide(pool)
	for u: float in [86.9, 90.6, 94.4]:
		var c := _sam(u, 17.5)
		var y0 := floor_y
		var top := _g + SAD_BEAM_Y
		var h := top - y0
		_frustum(_circle(c, 0.95, 6), y0, _circle(c, 0.62, 6), y0 + h * 0.5, SAD_COLUMN)
		_frustum(_circle(c, 0.62, 6), y0 + h * 0.5, _circle(c, 0.82, 6), y0 + h * 0.78, SAD_PALE)
		_frustum(_circle(c, 0.82, 6), y0 + h * 0.78, _circle(c, 0.24, 6), y0 + h * 0.84, SAD_PALE)
		_frustum(_circle(c, 0.24, 6), y0 + h * 0.84, _circle(c, 0.42, 6), y0 + h * 0.91, SAD_RELIEF)
		_frustum(_circle(c, 0.42, 6), y0 + h * 0.91, _circle(c, 0.5, 6), top, SAD_COLUMN)
	var room := _sam_ring([Vector2(83.5, 30.0), Vector2(84.4, 31.1), Vector2(87.2, 28.5), Vector2(91.3, 32.7), Vector2(87.1, 36.8), Vector2(83.5, 34.0)])
	_prism(room, _g + 5.4, _g + SAD_BEAM_Y, SAD_TEAL, SAD_LAWN.darkened(0.2), skin_use(S_DARK, Use.OFFICE), M_STONE)
	_mode = M_STONE
	_soffit(room, _g + 5.4, SAD_SOFFIT)
	var link := _sam_ring([Vector2(90.2, 33.8), Vector2(94.0, 34.4), Vector2(93.6, 35.8), Vector2(89.0, 34.9)])
	_prism(link, _g + 5.62, _g + 8.3, SAD_TEAL, SAD_EDGE, skin_use(S_DARK, Use.OFFICE), M_STONE)
	_mode = M_STONE
	_soffit(link, _g + 5.62, SAD_SOFFIT)


## The colonnades from their mapped plan: 2 m piers under 2 m beams, with grass on the beam over
## every pier.
func _sad_piers(parts: Array) -> void:
	var beams: Array[PackedVector2Array] = []
	for b: Dictionary in parts:
		if is_equal_approx(float(b["mh"]), 12.0) and is_equal_approx(float(b["h"]), 14.0):
			var ring := _sad_clean(_pts(b["p"]))
			beams.append(ring)
			_sad_beam(ring)
	for b: Dictionary in parts:
		if float(b["mh"]) > 0.0:
			continue
		var ring := kit_ccw(_pts(b["p"]))
		var c := _centre(ring)
		if is_equal_approx(float(b["h"]), 2.5):
			# the low glass porches at the entrances, sloped like the real shards
			var top := ring.duplicate()
			for i in top.size():
				top[i] = c.lerp(top[i], 0.55)
			_mode = skin_use(S_DARK, Use.OFFICE)
			_frustum(ring, map.terrain_height(c.x, c.y) - 0.6, top, map.terrain_height(c.x, c.y) + 2.5, SAD_TEAL, SAD_TEAL)
			_mode = M_STONE
			_collide(ring)
			continue
		if not is_equal_approx(float(b["h"]), 12.0):
			continue
		var q := c - SAD_O
		var at := Vector2(q.dot(SAD_U), q.dot(SAD_V))
		if at.x > 84.0 and at.y > 16.0 and at.y < 19.0:
			_collide(ring)
			continue  # the three figures of the small court
		var r := c - SAD_IPN_O
		var ipn := Vector2(r.dot(SAD_IPN_U), r.dot(SAD_IPN_V))
		# The side that faces the glass carries nothing: nobody sees it.
		var back := Vector2.ZERO
		if at.y < 0.5 and at.x > 0.0 and at.x < 99.0:
			back = SAD_V
		elif at.x < 0.0 and at.x > -3.0 and at.y < 36.0:
			back = SAD_U
		elif ipn.x > 4.0 and ipn.x < 78.0 and ipn.y < 0.0:
			back = SAD_IPN_V
		elif ipn.y > 14.0 and ipn.y < 18.0 and ipn.x > 30.0 and ipn.x < 60.0:
			back = -SAD_IPN_V
		var under := false
		for beam in beams:
			under = under or Geometry2D.is_point_in_polygon(c, beam)
		_sad_column(ring, _g + (SAD_BEAM_Y if under else SAD_BEAM_Y + 0.9), back, not under)
		if under and ipn.y < 10.0:
			_sad_tuft(c, _g + SAD_BEAM_TOP_Y)
		_collide(ring)


## A mapped ring without the points that lie on its straight edges.
func _sad_clean(raw: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in raw.size():
		var before := raw[(i + raw.size() - 1) % raw.size()] if out.is_empty() else out[-1]
		if absf((raw[i] - before).cross(raw[(i + 1) % raw.size()] - before)) > 0.12:
			out.append(raw[i])
	return kit_ccw(out)


func _sad_beam(ring: PackedVector2Array) -> void:
	var y0 := _g + SAD_BEAM_Y
	var y1 := _g + SAD_BEAM_TOP_Y
	_prism(ring, y0, y1, SAD_BEAM, SAD_BEAM.darkened(0.12), M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(ring, y0, SAD_BEAM.darkened(0.35))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 4.0:
			continue
		var out := _out(ring, a, b)
		for t: float in [0.45, 0.85, 1.25]:
			_wall(a + out * 0.03, b + out * 0.03, y0 + t, y0 + t + 0.07, out, SAD_GROOVE)


## A pier of patinated copper: two lengths of ribbed cladding with a joint, dark lines of a legal
## maxim over the joint, and a relief capital. `back` is the side that stands against the glass.
func _sad_column(ring: PackedVector2Array, top: float, back: Vector2, capped: bool) -> void:
	var c := _centre(ring)
	var ground: float = map.terrain_height(c.x, c.y)
	var lone := capped and c.distance_to(_sam(-32.5, 46.8)) < 2.0  # the outermost pier runs plain to its top
	var cap_y := top if lone else top - 1.9
	var head := _ring_out(ring, 0.1)
	var joint := _g + SAD_JOINT_Y
	var salt := _hash01(c.x, c.y)
	_mode = M_STONE
	if capped:
		_cap(head, top, SAD_CAPITAL)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var out := _out(ring, a, b)
		if out.dot(back) > 0.7:
			continue
		_wall(a, b, ground - 0.5, cap_y, out, SAD_COLUMN)
		if not lone:
			_wall(head[i], head[j], cap_y, top, out, SAD_CAPITAL)
		if a.distance_to(b) < 1.0:
			continue
		_wall(a + out * 0.06, b + out * 0.06, joint, joint + 0.1, out, SAD_LETTER.lightened(0.15))
		var flank := back != Vector2.ZERO and out.dot(back) > -0.7
		# the ribs' shade and the pale run-off, in uneven stripes
		var stripes := [[0.3 + 0.1 * salt, 0.1, SAD_STREAK], [0.72, 0.09, SAD_PALE]] if flank else \
				[[0.10, 0.07, SAD_STREAK], [0.36 + 0.06 * salt, 0.11, SAD_PALE], [0.60 - 0.05 * salt, 0.06, SAD_STREAK], [0.86, 0.09, SAD_STREAK]]
		for s: Array in stripes:
			var m := a.lerp(b, s[0])
			var h := (b - a) * float(s[1]) * 0.5
			_wall(m - h + out * 0.03, m + h + out * 0.03, ground - 0.3, cap_y, out, s[2])
		if flank:
			continue  # the relief and the maxim stand on the front only
		var mid := (a + b) * 0.5
		if not lone:
			_disc(Vector3(mid.x + out.x * 0.14, cap_y + 0.95, mid.y + out.y * 0.14), Vector3(out.x, 0.0, out.y), 0.75, 6, SAD_RELIEF)
		if back == Vector2.ZERO and out.dot(-SAD_U) < -0.3:
			continue  # the piers that stand free carry names on the sides seen from the square
		var by_monument := c.distance_to(_sam(-15.0, 42.0)) < 22.0
		for k in 4 if by_monument else 5:
			var half := (b - a) * (0.24 + 0.11 * _hash01(c.x + k, c.y))
			var y := joint + 0.75 + 0.42 * k + (0.35 if k > 2 else 0.0)
			if by_monument:
				y = joint - 0.6 - 0.42 * k  # the Uprising units' names stand under the joint
			_wall(mid - half + out * 0.06, mid + half + out * 0.06, y, y + 0.2, out, SAD_LETTER)


## A clump of grass spilling over the beam.
func _sad_tuft(c: Vector2, y: float) -> void:
	var r := 1.05 + 0.3 * _hash01(c.y, c.x)
	_frustum(_circle(c, r, 5), y, _circle(c, r * 0.6, 5), y + 0.6, SAD_TUFT.darkened(0.15), SAD_TUFT)
