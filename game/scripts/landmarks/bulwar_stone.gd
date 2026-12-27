extends "res://scripts/landmarks/shared.gd"
## The stone boulevard from the road bridge to the footbridge. The SUNKEN outlines own the
## level changes. Follow the very same vertices for the slab edges, stair cheeks and car walls.
## Plan A runs along the pavilions. Only the upper field-stone bank continues in plan B.
const ST_A := Vector2(0.6947, 0.7193)
const ST_B := Vector2(0.7660, 0.6428)
const ST_TOP := -17.05
const ST_WALK := -20.3
const ST_STREET := -14.3
const ST_BED := -23.6
## The retaining wall by the tunnel stands this far inland (plan A). The street's edge is at 38; the
## ground between two levels is drawn as a slope up to a metre wide, and the wall has to hide it.
const ST_WALL := 36.8
const ST_SLAB := Color("#c6c3bb")
const ST_BAND := Color("#a2a4a6")
const ST_FACE := Color("#b4b1aa")
const ST_COBBLE := Color("#5f5a57")
const ST_FIELD := Color("#b79f90")
const ST_IRON := Color("#282e34")
const ST_QUAY_IRON := Color("#6d7579")  # the slim rails over the water barely show in the photos
const ST_CAP := Color("#dbd7cb")
const ST_LEAVES := [Color("#4b663f"), Color("#5e7947"), Color("#647e52"), Color("#415f42")]

enum StoneRail { WATER, CAST, GLASS }
var _stone_posts := {}
var _stone_rails: Array[Array] = []
var _stone_joins := {}


## Small patches at the limits give each half a culling box without replacing the pavilions,
## bridge or trees. Discovery uses only the terrain index, with no building-name dependencies.
func _find_bulwar_stone() -> void:
	for key: String in ["bulwar_stone_a", "bulwar_stone_b"]:
		var box := Rect2()
		var anchors: Array[Vector2] = []
		for sk: Dictionary in map._sunk:
			if sk.get("site") == key and not sk["water"]:
				# Anchor the site on its planted terrace as well as its limits. The middle
				# of the eastern bounding box alone lands on the footbridge deck.
				if str(sk["key"]).ends_with("_garden"):
					anchors.append(sk["ring"][2])
					anchors.append(sk["ring"][3])
				var r: Rect2 = sk["box"]
				box = box.merge(r) if box.has_area() else r
		if box.has_area():
			var zone: Array = []
			anchors.append(box.position)
			anchors.append(box.end)
			for p: Vector2 in anchors:
				zone.append(_oriented_box(p, Vector2.RIGHT, Vector2.DOWN, 0.1, 0.1))
			_add_site(key, zone)


func _build_bulwar_stone(site: Dictionary) -> void:
	_no_roof = true
	_mode = M_STONE
	_stone_posts.clear()
	_stone_rails.clear()
	_stone_joins.clear()
	_o = Vector2(-300, -1575)
	_a = ST_A
	_b = Vector2(-_a.y, _a.x)
	var rings := {}
	var pick := _id
	for sk: Dictionary in map._sunk:
		if sk.get("site") != site["key"] or sk["water"]:
			continue
		var key := str(sk["key"]).trim_prefix("stone_")
		var r: PackedVector2Array = sk["ring"]
		rings[key] = r
		# Leave the pavilions' tap cells alone under the broad paving triangles.
		_id = 0 if key.ends_with("_top") else pick
		match str(sk["style"]):
			"stair":
				_stone_stair(r, sk)
			"seats":
				_stone_seats(r, int(sk["rows"]))
			_:
				_stone_slab(key, r)
	_id = pick
	if site["key"] == "bulwar_stone_a":
		_stone_west(rings)
	else:
		_stone_east(rings)
	for run: Array in _stone_rails:
		_st_finish_rail(run[0], run[1], run[2], run[3], run[4])
	_no_roof = false


static func _st_pt(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## A ruled strip between two plan edges. Keep the up normal even on the sloping courses.
func _st_strip(p: Vector2, q: Vector2, r: Vector2, s: Vector2, y: float, h: float, col: Color) -> void:
	var a := _st_pt(p, y)
	var b := _st_pt(q, y)
	var d := _st_pt(s, h)
	var n := (d - a).cross(b - a).normalized()
	_quad(a, b, _st_pt(r, h), d, n if n.y > 0.0 else -n, col, LAMPLIT, LAMPLIT, LAMPLIT, LAMPLIT)


func _st_face(p: Vector2, q: Vector2, low: float, y: float, h: float, col: Color) -> void:
	var n := Vector3(q.y - p.y, 0, p.x - q.x).normalized()
	_quad(_st_pt(p, low), _st_pt(q, low), _st_pt(q, h), _st_pt(p, y), n, col)


## A single continuous collision face takes both the stone and its open rail. A rising rail
## follows the flight so the entry and exit remain open at their own levels.
func _st_stop(p: Vector2, q: Vector2, low: float, y: float, h: float) -> void:
	var a := _st_pt(p, low)
	var b := _st_pt(q, low)
	var c := _st_pt(q, h)
	var d := _st_pt(p, y)
	map._solid(&"landmark", [a, b, c, a, c, d], _r2)


## Flat raised floors cover the grid even where the cut for the water extends under the edge.
## A small lift keeps them below the path paint and clear of the ground at the inland side.
func _stone_slab(key: String, r: PackedVector2Array) -> void:
	var level := ST_TOP
	var col := ST_SLAB
	match key:
		"a_walk", "a_pier", "b_walk", "b_landing":
			level = ST_WALK
			col = Color("#b9b6ae")
		"a_quay":
			level = -21.9
			col = ST_BAND
		"a_crest", "a_crest_e", "a_bridge", "b_crest", "b_head", "b_field", "b_field_e":
			level = ST_STREET
		"b_fork":
			level = -13.4
		"a_ramp":
			# Level across the lane, so the foot's inland corner widens with the wall beside it.
			var foot := (r[0] + r[4]) * 0.5
			var axis := Vector2(r[0].y - r[4].y, r[4].x - r[0].x).normalized()
			var run := absf((r[1] - foot).dot(axis))
			var at: Array[Vector3] = []
			for q in r:
				at.append(_st_pt(q, lerpf(ST_TOP, ST_STREET, clampf(absf((q - foot).dot(axis)) / run, 0.0, 1.0)) + 0.03))
			var up := (at[2] - at[0]).cross(at[1] - at[0]).normalized()
			up = up if up.y > 0.0 else -up
			_quad(at[0], at[1], at[2], at[3], up, ST_SLAB, LAMPLIT, LAMPLIT, LAMPLIT, LAMPLIT)
			_tri(at[0], at[3], at[4], up, ST_SLAB, LAMPLIT, LAMPLIT, LAMPLIT, -1.0)
			return
		"b_ramp":
			_st_strip(r[0], r[3], r[2], r[1], ST_TOP + 0.03, ST_STREET + 0.03, ST_SLAB)
			return
	_cap_piece(r, level + 0.03, col, LAMPLIT)
	# Close the landward skirt where the grid still dips under the upper walk.
	var first := -1
	match key:
		"a_bridge", "b_fork", "b_field_e":
			first = 1
		"b_field":
			first = 3
		"a_crest":
			first = 6
		"a_crest_e":
			first = 3
		"b_crest":
			first = 4
		"b_head":
			first = 2
	if first >= 0:
		for i in range(first, r.size() - 1 if key == "b_head" else r.size()):
			_st_face(r[i], r[(i + 1) % r.size()], ST_TOP - 0.25, level + 0.03, level + 0.03, ST_FACE)
			# Solid up to the floor and no higher, so a car on the floor itself rolls over it.
			_st_stop(r[i], r[(i + 1) % r.size()], ST_TOP - 0.25, level + 0.03, level + 0.03)


## The index ranges follow the upstream front edges of each SUNKEN ring. Omit rails
## where a flight lands flush with the adjacent floor.
func _st_edge(r: PackedVector2Array, first: int, end: int, level: float) -> void:
	for i in range(first, end):
		var p := r[i]
		var q := r[(i + 1) % r.size()]
		_st_face(p, q, ST_BED, level + 0.04, level + 0.04, ST_FACE)
		# The rail leans half a metre inland, so the stop stands at its feet and not on the wall's face.
		var feet := Vector2(p.y - q.y, q.x - p.x).normalized() * 0.2
		_st_stop(p + feet, q + feet, ST_BED, level + 1.1, level + 1.1)
		_st_rail(p, q, level, level, StoneRail.WATER)


func _stone_west(r: Dictionary) -> void:
	_st_edge(r.a_walk, 0, 7, ST_WALK)
	_st_face(r.a_walk[-1], r.a_walk[0], ST_BED, ST_WALK + 0.03, ST_WALK + 0.03, ST_FACE)
	_st_face(r.a_top[-1], r.a_top[0], ST_BED, ST_TOP + 0.03, ST_TOP + 0.03, ST_FACE)
	_st_edge(r.a_quay, 0, 3, -21.9)
	_st_edge(r.a_quay, 8, 9, -21.9)
	# Only the inland half of the foot of 463 opens onto the walk. Close its
	# short return over the lower quay without blocking that landing.
	_st_face(r.a_quay[4], r.a_quay[3], -22.0, ST_WALK + 0.04, ST_WALK + 0.04, ST_FACE)
	_st_stop(r.a_quay[4], r.a_quay[3], -22.0, ST_WALK + 0.65, ST_WALK + 0.65)
	_st_edge(r.a_top, 0, 7, ST_TOP)
	_st_edge(r.a_landing, 0, 2, ST_TOP)
	_st_edge(r.a_top, 8, 13, ST_TOP)
	_st_edge(r.a_pier, 0, 2, ST_WALK)
	# Leave the bridge abutments and both clusters of mapped bridge stairs free.
	_st_bank(_w(-84.8, 10.8), _w(-37, 18.9), 3.6)
	_st_bank(_w(15, 22), _w(31, 27), 4.2)
	_st_bank(_w(31, 27), _w(62, 29), 4.2)
	_st_face(_w(62, 29), _w(62, 34), ST_TOP, ST_STREET + 0.03, ST_STREET + 0.03, ST_FACE)
	# The lane from the embankment comes down between two walls and ends at the promenade's level.
	var ramp: PackedVector2Array = r.a_ramp
	_st_face(ramp[0], ramp[1], ST_TOP - 0.1, ST_TOP + 0.03, ST_STREET + 0.03, ST_FACE)
	_st_rail(ramp[0], ramp[1], ST_TOP, ST_STREET, StoneRail.CAST)
	_st_stop(ramp[0], ramp[1], ST_TOP - 0.4, ST_TOP + 1, ST_STREET + 1)
	_st_slabs(_w(99, 34), ramp[3])
	_st_slabs(ramp[3], ramp[3].lerp(ramp[2], 0.85))
	_st_slabs(ramp[1], _w(144, 34.7))
	_st_bank(_w(144, 34.7), _w(216, 35), 4.2)
	_st_bank(_w(216, 35), _w(221.2, 36), 4.2)


func _stone_east(r: Dictionary) -> void:
	_st_edge(r.b_tip, 0, 3, ST_TOP)
	_st_edge(r.b_top, 1, 4, ST_TOP)
	_st_edge(r.b_landing, 0, 1, ST_WALK)
	_st_edge(r.b_point, 0, 3, ST_TOP)
	_st_edge(r.b_walk, 0, 1, ST_WALK)
	_st_edge(r.b_top, 5, 13, ST_TOP)
	_st_face(r.b_top[13], r.b_top[14], ST_BED, ST_TOP + 0.03, ST_TOP + 0.03, ST_FACE)
	_st_stop(r.b_top[13], _w(405.1, 4.5), ST_BED, ST_TOP + 0.65, ST_TOP + 0.65)
	_st_bank(_w(221.2, 36), _w(232, 37), 4.0)
	_st_tunnel()
	_st_slabs(_w(293, ST_WALL), _w(379, ST_WALL))
	_st_slabs(_w(257.8, 38), _w(261.8, 38))
	_st_sill(251, 257.8)
	_st_sill(293, 379)
	# Ivy covers the slope between the terrace and the ramp's head (panorama of June 2026).
	_st_ivy(_w(272, 38), _w(293, 38), 4.6)
	var ramp: PackedVector2Array = r.b_ramp
	_st_face(ramp[0], ramp[1], ST_TOP - 0.4, ST_TOP + 0.04, ST_STREET + 0.04, ST_FACE)
	_st_rail(ramp[0], ramp[1], ST_TOP, ST_STREET, StoneRail.CAST)
	_st_stop(ramp[0], ramp[1], ST_TOP - 0.4, ST_TOP + 1, ST_STREET + 1)
	_st_landing(r.b_head)
	_o = Vector2(0, -1265)
	_a = ST_B
	_b = Vector2(-_a.y, _a.x)
	_st_field(r.b_fork, 1, -13.4)
	_st_field(r.b_field, 3)
	_st_field(r.b_field_e, 1)


## Two triangular sleeves meet at the bend. The cast posts have a thicker shaft and
## a domed four-facet button. Long pipes pass through the whole run in one piece.
func _st_post(p: Vector2, y: float, u: Vector2, v: Vector2, kind: StoneRail) -> void:
	var cell := (_st_pt(p, y) * 10.0).round()
	if _stone_posts.has(cell):
		return
	_stone_posts[cell] = true
	if kind == StoneRail.WATER:
		var foot := _st_pt(p, y)
		var elbow := _st_pt(p + v * 0.13, y + 0.8)
		var end := _st_pt(p + v * 0.32, y + 1.1)
		var offsets: Array[Vector2] = [u * 0.063 - v * 0.04, v * 0.072, -u * 0.063 - v * 0.04]
		for i in 3:
			var a := _st_pt(offsets[i], 0)
			var b := _st_pt(offsets[(i + 1) % 3], 0)
			var n := (a + b).normalized()
			_quad(foot + a, foot + b, elbow + b, elbow + a, n, ST_IRON)
			_quad(elbow + a, elbow + b, end + b, end + a, n, ST_IRON)
	elif kind == StoneRail.GLASS:
		_beam(_st_pt(p, y), _st_pt(p, y + 1.04), 0.09, ST_BAND, false)
	else:
		_beam(_st_pt(p, y), _st_pt(p, y + 1.0), 0.16, ST_IRON, false)
		var rim := _circle(p, 0.16, 4)
		var uv := Vector2(-1, -1)
		for i in rim.size():
			var a := _st_pt(rim[i - 1], y + 0.97)
			var b := _st_pt(rim[i], y + 0.97)
			var tip := _st_pt(p, y + 1.1)
			_tri(a, b, tip, (tip - a).cross(b - a).normalized(), ST_IRON, uv, uv, uv, -1)


## Mitre the coping and the three rails at the same corner. Separate quads laid along
## each edge would overlap from above at every return of the waterfront railing.
func _st_rail(p: Vector2, q: Vector2, y: float, h: float, kind: StoneRail) -> void:
	_stone_rails.append([p, q, y, h, kind])
	var inward := Vector2(p.y - q.y, q.x - p.x).normalized()
	for node: Vector3 in [_st_pt(p, y), _st_pt(q, h)]:
		var other: Vector2 = _stone_joins.get(node, inward)
		_stone_joins[node] = (other + inward) / maxf(0.5, 1.0 + other.dot(inward))


func _st_finish_rail(p: Vector2, q: Vector2, y: float, h: float, kind: StoneRail) -> void:
	var u := (q - p).normalized()
	var v := Vector2(-u.y, u.x)
	var l: Vector2 = _stone_joins[_st_pt(p, y)]
	var r: Vector2 = _stone_joins[_st_pt(q, h)]
	var a := p + l * 0.17
	var b := q + r * 0.17
	var n := maxi(1, roundi(p.distance_to(q) / (2.75 if kind == StoneRail.WATER else 2.0)))
	for i in n + 1:
		var t := float(i) / n
		_st_post(a.lerp(b, t), lerpf(y, h, t), u, v, kind)
	if kind == StoneRail.GLASS:
		_st_face(a, b, y + 0.14, y + 0.95, h + 0.95, Color("#96a8ae"))
		_st_face(b, a, y + 0.14, h + 0.95, y + 0.95, Color("#879aa1"))
	var rails: Array = [0.36, 0.76, 1.1] if kind == StoneRail.WATER else ([1.0] if kind == StoneRail.GLASS else [0.52, 0.98])
	for rise: float in rails:
		var off := 0.0
		if kind == StoneRail.WATER:
			off = 0.32 if rise > 1 else rise * 0.16
		_beam(_st_pt(a + l * off, y + rise), _st_pt(b + r * off, h + rise), 0.08, ST_QUAY_IRON if kind == StoneRail.WATER else ST_IRON, false)
	var flight := kind == StoneRail.WATER and y != h
	var lip := 0.25 if flight else 0.11
	var shift := 0.07 if flight else 0.0
	var c := _st_pt(p - l * shift, y + lip)
	var d := _st_pt(q - r * shift, h + lip)
	_quad(c, d, _st_pt(q + r * 0.36, h + lip), _st_pt(p + l * 0.36, y + lip), Vector3.UP, ST_CAP)
	_quad(_st_pt(p - l * shift, y + 0.04), _st_pt(q - r * shift, h + 0.04), d, c, _st_pt(-v, 0), ST_CAP)


## Interpolate both sides of a trapezoid. Start at the high end regardless of the direction
## OSM recorded. Use one continuous rail on the water side instead of a post on every step.
func _stone_stair(r: PackedVector2Array, sk: Dictionary) -> void:
	var side := str(sk["key"]) in ["stone_a_463", "stone_a_2004", "stone_b_687", "stone_b_692", "stone_b_693"]
	var ha := float(sk["ha"])
	var hb := ST_WALK if side else ST_TOP
	var n := int(sk["rows"])
	var forward := r[0].distance_to(sk["a"]) < r[1].distance_to(sk["a"])
	var p := r[0] if forward else r[1]
	var q := r[3] if forward else r[2]
	var end := r[1] if forward else r[0]
	var back := r[2] if forward else r[3]
	for i in n:
		var t := float(i) / n
		var f := float(i + 1) / n
		var a := p.lerp(end, t)
		var b := q.lerp(back, t)
		var c := p.lerp(end, f)
		var d := q.lerp(back, f)
		var y := lerpf(ha, hb, t) + 0.035
		var low := lerpf(ha, hb, f) + 0.035
		_st_strip(a, b, d, c, y, y, ST_SLAB if i % 4 else ST_SLAB.darkened(0.07))
		_st_face(c if forward else d, d if forward else c, low, y, y, ST_BAND)
		if side:
			_st_face(a if forward else c, c if forward else a, ST_BED, y, y, ST_FACE)
		else:
			_st_face(a if forward else c, c if forward else a, ST_TOP - 0.2, y, y, ST_FACE)
			_st_face(d if forward else b, b if forward else d, ST_TOP - 0.2, y, y, ST_FACE)
	if side:
		_st_rail(r[0], r[1], ha if forward else hb, hb if forward else ha, StoneRail.WATER)
		_st_stop(p, end, ST_BED, ha + 1.1, hb + 1.1)
	else:
		var start := p.lerp(q, 0.5)
		var finish := end.lerp(back, 0.5)
		_beam(_st_pt(start, ha + 1), _st_pt(finish, hb + 1), 0.09, ST_IRON, false)
		for t: float in [0.0, 0.5, 1.0]:
			var pos := start.lerp(finish, t)
			var y := lerpf(ha, hb, t)
			_beam(_st_pt(pos, y), _st_pt(pos, y + 1), 0.09, ST_IRON, false)


## Fold each long nose twice in plan. The shrubs sit on the back third, leaving the
## 0.62-tread line used by schodki_plan clear. The walking aisle has its own ring.
func _stone_seats(r: PackedVector2Array, n: int) -> void:
	for i in n:
		var t := float(i) / n
		var f := float(i + 1) / n
		var y := lerpf(ST_STREET, ST_TOP, t) + 0.065
		var low := lerpf(ST_STREET, ST_TOP, f) + 0.065
		var p := r[3].lerp(r[0], t)
		var q := r[2].lerp(r[1], t)
		var a := r[3].lerp(r[0], f)
		var b := r[2].lerp(r[1], f)
		var cuts := [0.0, 0.27, 0.68, 1.0]
		for j in 3:
			var l := float(cuts[j])
			var h := float(cuts[j + 1])
			var sl := _b * (0.24 if j == 1 else (-0.16 if j == 2 else 0.0))
			var sr := _b * (0.24 if j == 0 else (-0.16 if j == 1 else 0.0))
			var left := p.lerp(q, l) + (sl if i > 0 else Vector2.ZERO)
			var right := p.lerp(q, h) + (sr if i > 0 else Vector2.ZERO)
			var front := a.lerp(b, l) + (sl if i + 1 < n else Vector2.ZERO)
			var last := a.lerp(b, h) + (sr if i + 1 < n else Vector2.ZERO)
			_st_strip(front, last, right, left, y, y, ST_CAP)
			_st_face(front, last, low, y, y, ST_BAND)
			_st_hedge(left, right, y, i * 3 + j)
		_st_face(p, a, ST_TOP - 0.1, y, y, ST_FACE)
		_st_face(b, q, ST_TOP - 0.1, y, y, ST_FACE)
	# Stop at the planted terraces' ends, never across the adjacent walking flight.
	_st_stop(r[0], r[3], ST_TOP - 0.2, ST_TOP + 0.45, ST_STREET + 0.45)
	_st_stop(r[1], r[2], ST_TOP - 0.2, ST_TOP + 0.45, ST_STREET + 0.45)


func _st_hedge(left: Vector2, right: Vector2, y: float, seed: int) -> void:
	var count := maxi(1, roundi(left.distance_to(right) / 1.6))
	for k in count:
		var a := left.lerp(right, float(k) / count)
		var b := left.lerp(right, float(k + 1) / count)
		var h := y + 0.26 + 0.16 * _hash01(seed, k)
		var col: Color = ST_LEAVES[(seed + k * 3) % 4]
		_st_strip(a - _b * 0.36, b - _b * 0.36, b - _b * 0.27, a - _b * 0.27, y, h, col.darkened(0.16))
		_st_strip(a - _b * 0.27, b - _b * 0.27, b, a, h, h - 0.07, col)
		_st_face(b, a, y, h - 0.07, h - 0.07, col.darkened(0.24))


## Running bond on the inclined plane. Broken courses at phone scale pick up the changing
## sun angle while the unbroken lighter coping separates them from the street.
func _st_bank(p: Vector2, q: Vector2, width: float) -> void:
	var n := maxi(1, roundi(p.distance_to(q) / 1.30))
	var rows := 8
	var h := ST_STREET + 0.04
	var foot := ST_TOP + 0.035
	for j in rows:
		var t := float(j) / rows
		var f := float(j + 1) / rows
		var start := p - _b * (width * (1.0 - t))
		var end := q - _b * (width * (1.0 - t))
		var shift := 0.5 * (j % 2)
		var dy := _b * (width / rows)
		for i in n + j % 2:
			var a := start.lerp(end, maxf(0, (i - shift) / n))
			var b := start.lerp(end, minf(1, (i + 1 - shift) / n))
			var shade := _hash01(i, j) * 0.2
			var col := ST_COBBLE.lightened(shade) if (i + 2 * j) % 3 else ST_COBBLE.darkened(shade)
			_st_strip(a, b, b + dy, a + dy, lerpf(foot, h, t), lerpf(foot, h, f), col)
	_st_rail(p, q, ST_STREET, ST_STREET, StoneRail.CAST)
	_st_close(p, q, width)


## A slope is stopped along its crest and its foot and at both ends: without the ends a car rolled in
## between the two and drove on inside the stones.
func _st_close(p: Vector2, q: Vector2, width: float) -> void:
	var foot := _b * width
	_st_stop(p, q, ST_TOP - 0.3, ST_STREET + 1.1, ST_STREET + 1.1)
	_st_stop(p - foot, q - foot, ST_TOP - 0.3, ST_TOP + 0.9, ST_TOP + 0.9)
	for end: Vector2 in [p, q]:
		_st_stop(end - foot, end, ST_TOP - 0.3, ST_TOP + 0.9, ST_STREET + 1.1)
	_st_fill(p, q, width, ST_TOP, ST_STREET)


## Rows of stops inside a slope, closer than a car is wide: the map's lane runs along the foot of some
## banks, and a car that starts there must not stand in the stones.
func _st_fill(p: Vector2, q: Vector2, width: float, low: float, high: float) -> void:
	var rows := ceili(width / 1.6)
	for i in range(1, rows):
		var t := float(i) / rows
		var y := lerpf(low, high, t) + 0.9
		_st_stop(p - _b * (width * (1.0 - t)), q - _b * (width * (1.0 - t)), ST_TOP - 0.3, y, y)


## The top of the wall at ST_WALL: slabs from its face back to the street's own slab, which starts at 38.0.
func _st_sill(from: float, to: float) -> void:
	var y := ST_STREET + 0.045
	_st_strip(_w(from, ST_WALL), _w(to, ST_WALL), _w(to, 37.98), _w(from, 37.98), y, y, ST_SLAB)
	# The ground behind lies up to a metre lower than the slab: from there the wall is solid too.
	_st_stop(_w(from, 38.3), _w(to, 38.3), ST_TOP - 0.3, y, y)


## An ivy slope from the crest `p`-`q` down to the promenade, `width` deep: four rows of lumps that
## overlap downwards, so the cover has no holes for the ground to show through.
func _st_ivy(p: Vector2, q: Vector2, width: float) -> void:
	var n := maxi(1, roundi(p.distance_to(q) / 2.1))
	var rows := 4
	for j in rows:
		for i in n:
			var pts: Array[Vector3] = []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var t := float(c.y) / rows
				var at := p.lerp(q, float(c.x) / n) - _b * (width * t)
				var lump := 0.45 * _hash01(c.x, c.y + 7) if c.y > 0 and c.y < rows else 0.1
				# Bulge over the straight line between the levels.
				pts.append(_st_pt(at, lerpf(ST_STREET, ST_TOP, t * t * 0.5 + t * 0.5) + lump))
			var col: Color = ST_LEAVES[(i * 3 + j * 2) % 4].lerp(ST_LEAVES[1], 0.6)
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				var a: Vector3 = pts[tri[0]]
				var b: Vector3 = pts[tri[1]]
				var c: Vector3 = pts[tri[2]]
				var normal := (b - a).cross(c - a).normalized()
				_tri(a, b, c, normal if normal.y > 0.0 else -normal, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_st_rail(p, q, ST_STREET, ST_STREET, StoneRail.CAST)
	_st_close(p, q, width)


## Three courses of pale ashlar beside the sloping foot ramp.
func _st_slabs(p: Vector2, q: Vector2) -> void:
	var n := maxi(1, roundi(p.distance_to(q) / 2.6))
	for j in 3:
		var shift := 0.5 * (j % 2)
		for i in n + j % 2:
			var a := p.lerp(q, maxf(0, (i - shift) / n))
			var b := p.lerp(q, minf(1, (i + 1 - shift) / n))
			var y := ST_STREET + 0.04 - j * 0.96
			_st_face(a, b, y - 0.96, y, y, ST_SLAB.darkened(0.05 + 0.13 * _hash01(i, j)))
	_st_rail(p, q, ST_STREET, ST_STREET, StoneRail.GLASS)
	_st_stop(p, q, ST_TOP - 0.3, ST_STREET + 1.1, ST_STREET + 1.1)


## Shallow segmental arch with individual voussoirs, recessed dark reveal and stone jambs.
## The tunnel beyond the mouth is scenery. Its back stays solid.
func _st_tunnel() -> void:
	var p := _w(251, ST_WALL)
	var q := _w(257.8, ST_WALL)
	var inset := _b * 0.55
	_st_face(p + inset, q + inset, ST_TOP - 0.1, ST_STREET, ST_STREET, Color("#242328"))
	for side: float in [-1.0, 1.0]:
		var end := _w(254.4 + side * 3.4, ST_WALL)
		var inner := end - _a * (0.48 * side)
		_st_face(end if side < 0 else inner, inner if side < 0 else end, ST_TOP, ST_TOP + 1.53, ST_TOP + 1.53, ST_FACE)
		_st_face(inner if side > 0 else inner + inset, inner + inset if side > 0 else inner, ST_TOP, ST_TOP + 1.53, ST_TOP + 1.53, ST_COBBLE)
	var normal := _st_pt(-_b, 0)
	for i in 12:
		var pts: Array[Vector3] = []
		for k in [i, i + 1]:
			var angle := PI * float(k) / 12.0
			for v: Vector2 in [Vector2(2.92, 0.78), Vector2(3.4, 1.13)]:
				pts.append(_st_pt(_w(254.4 - cos(angle) * v.x, ST_WALL), ST_TOP + 1.53 + sin(angle) * v.y))
		var up := _st_pt(inset, 0)
		_quad(pts[0], pts[2], pts[3], pts[1], normal, ST_CAP if i % 2 else ST_FACE)
		_quad(pts[1], pts[3], _st_pt(Vector2(pts[3].x, pts[3].z), ST_STREET + 0.04), _st_pt(Vector2(pts[1].x, pts[1].z), ST_STREET + 0.04), normal, ST_BAND)
		_quad(pts[0], pts[2], pts[2] + up, pts[0] + up, up.cross(pts[2] - pts[0]).normalized(), ST_COBBLE)
	_st_rail(p, q, ST_STREET, ST_STREET, StoneRail.GLASS)
	_st_stop(p, q, ST_TOP - 0.3, ST_STREET + 1, ST_STREET + 1)


## The upper landing is shared by both arms of the footbridge. End the handrail just
## before the decking. The masonry continues underneath to the heel of the ramp.
func _st_landing(r: PackedVector2Array) -> void:
	_st_slabs(r[0], r[0].lerp(r[1], 0.82))
	var p := r[0].lerp(r[1], 0.82)
	_st_face(p, r[1], ST_TOP - 0.4, ST_STREET + 0.03, ST_STREET + 0.03, ST_FACE)
	_st_face(r[1], r[2], ST_TOP - 0.4, ST_STREET + 0.03, ST_STREET + 0.03, ST_BAND)
	_st_stop(p, r[1], ST_TOP - 0.4, ST_STREET, ST_STREET)
	_st_stop(r[1], r[2], ST_TOP - 0.4, ST_STREET, ST_STREET)


## Rounded warm stones in dark mortar. The course follows the toe of the existing bank
## so neither the splash floor nor the footpaths at its base need a new level.
func _st_field(r: PackedVector2Array, runs: int, level := ST_STREET) -> void:
	for i in runs:
		var p := r[i]
		var q := r[i + 1]
		var top := level + 0.04
		var count := maxi(1, roundi(p.distance_to(q) / 1.60))
		for j in count:
			var a := p.lerp(q, float(j) / count)
			var b := p.lerp(q, float(j + 1) / count)
			var low_a := a - _b * 3.8
			var low_b := b - _b * 3.8
			var ya := clampf(map.terrain_height(low_a.x, low_a.y), ST_TOP, ST_STREET - 0.65)
			var yb := clampf(map.terrain_height(low_b.x, low_b.y), ST_TOP, ST_STREET - 0.65)
			var left := _st_pt(low_a, ya)
			var right := _st_pt(low_b, yb)
			var high := _st_pt(a, top)
			var far := _st_pt(b, top)
			var normal := (high - left).cross(right - left).normalized()
			_quad(left, right, far, high, normal, ST_FIELD.darkened(0.26))
			for k in 4:
				var t := (k + 0.5 + 0.07 * (j % 2)) / 4.0
				var c := left.lerp(high, t).lerp(right.lerp(far, t), 0.5) + normal * 0.07
				var du := (right - left) * (0.43 + _hash01(k, j) * 0.05)
				var dv := (high - left) * 0.108
				var col := ST_FIELD.darkened(0.18 * _hash01(j, k)) if (k + j) % 3 else ST_FIELD.lightened(0.15)
				var u := du * 0.56
				_quad(c - du, c - u - dv, c + u - dv, c + du, normal, col)
				_quad(c - du, c + du, c + u + dv, c - u + dv, normal, col)
		# The landing's centre is the deck, with an open approach from the upper walk.
		if level == ST_STREET:
			_st_rail(p, q, level, level, StoneRail.CAST)
		_st_stop(p, q, ST_TOP - 0.3, level + 1, level + 1)
		_st_stop(p - _b * 3.8, q - _b * 3.8, ST_TOP - 0.3, level, level)
		for end: Vector2 in [p, q]:
			_st_stop(end - _b * 3.8, end, ST_TOP - 0.3, level, level + 1)
		_st_fill(p, q, 3.8, ST_TOP, level)
