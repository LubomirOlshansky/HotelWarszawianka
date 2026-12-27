extends "res://scripts/landmarks/shared.gd"
## The museum bank and the flights between the viewing plaza and the long steps.
## World-space edges come from SUNKEN so there is only one survey for the mesh and ground.
const BK_TOP := -17.05
const BK_WALK := -20.3
const BK_QUAY := -21.9
const BK_RIVER := -23.13
const BK_HIGH := -14.3
const BK_FLOOR := Color("#c6c3bb")
const BK_NOSE := Color("#ded9cc")
const BK_FACE := Color("#999793")
const BK_IRON := Color("#282e34")
const BK_ROCK := [Color("#c7ad98"), Color("#ac897b"), Color("#b79f90"), Color("#c1b4a7"), Color("#ae9588")]
const BK_LEAF := [Color("#476647"), Color("#71854d"), Color("#597649")]
const BK_RED := Color("#b5382c")
const BK_WHITE := Color("#ece7dc")
const BK_ORIGIN := Vector2(265, -1041)
const BK_AXIS := Vector2(0.7133, 0.7009)
const BK_SHIP := Vector2(0, -9.0)
const BK_BARGE := Vector2(57.5, -12.0)


func _bkop_frame(at: Vector2) -> void:
	_a = BK_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_o = BK_ORIGIN + _a * at.x + _b * at.y
	_mode = M_STONE


## Small anchors exclude no buildings. In particular the gone barka_marina still owns
## outline 7116. Only the two new hulls get tap cells here, clear of the steps.
func _find_bulwar_kopernik() -> void:
	var bank: Array[PackedVector2Array] = []
	for sk: Dictionary in map._sunk:
		if sk["site"] == "bulwar_kopernik" and not sk["water"]:
			bank.append(sk["ring"])
	if bank.is_empty():
		return
	var box := _box_of(bank)
	_add_site("bulwar_kopernik", [_oriented_box(box.position, Vector2.RIGHT, Vector2.DOWN, 0.1, 0.1),
			_oriented_box(box.end, Vector2.RIGHT, Vector2.DOWN, 0.1, 0.1)])
	sites[-1]["pick_rings"] = bank
	_bkop_frame(Vector2.ZERO)
	_add_site("statki_powisle", [_rect(-18.7, -9, 0.1, 0.1), _rect(75.4, -12, 0.1, 0.1)])
	sites[-1]["pick_rings"] = [_rect(BK_SHIP.x, BK_SHIP.y, 19, 3.5), _rect(BK_BARGE.x, BK_BARGE.y, 18, 4)]


static func _bkop_pt(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## A ruled panel, including the sloping ends of the wall. Both top corners can
## change height independently as the ramp rises towards the park.
func _bkop_panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n := (d - a).cross(b - a).normalized()
	_quad(a, b, c, d, n, col)


func _bkop_stop(a: Vector3, b: Vector3, low: float) -> void:
	var p := Vector3(a.x, low, a.z)
	var q := Vector3(b.x, low, b.z)
	map._solid(&"landmark", [p, q, b, p, b, a], _r2)


## Two iron pipes pass through cast posts with a wider shoe and a pyramidal button.
## The last post of a continuing run belongs to the next section.
func _bkop_rail(a: Vector3, b: Vector3, last := true, cast_post := true) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.45))
	var w := 0.15 if cast_post else 0.1
	for i in n + int(last):
		var p := a.lerp(b, float(i) / n)
		_beam(p, p + Vector3.UP, w, BK_IRON, false)
		if cast_post:
			var rim := _circle(Vector2(p.x, p.z), 0.17, 4)
			var uv := Vector2(-1, -1)
			for j in 4:
				var l := _bkop_pt(rim[j], p.y + 0.98)
				var r := _bkop_pt(rim[j - 1], p.y + 0.98)
				var h := p + Vector3.UP * 1.13
				_tri(l, r, h, (h - l).cross(r - l).normalized(), BK_IRON, uv, uv, uv, -1)
	for rise: float in [0.5, 0.98]:
		_beam(a + Vector3.UP * rise, b + Vector3.UP * rise, 0.083, BK_IRON, false)


func _build_bulwar_kopernik(_site: Dictionary) -> void:
	_no_roof = true
	_mode = M_STONE
	var rings := {}
	for sk: Dictionary in map._sunk:
		if sk["site"] != "bulwar_kopernik" or sk["water"]:
			continue
		var key := str(sk["key"]).trim_prefix("bk_")
		var r: PackedVector2Array = sk["ring"]
		rings[key] = r
		match key:
			"crest", "head":
				_cap_piece(r, BK_HIGH + 0.03, BK_FLOOR, LAMPLIT)
				# Inland the ground lies up to a metre under the slab: solid to the floor and no higher.
				for i in range(5 if key == "crest" else 2, r.size()):
					var edge := _bkop_pt(r[(i + 1) % r.size()], BK_HIGH + 0.03)
					_bkop_stop(_bkop_pt(r[i], BK_HIGH + 0.03), edge, BK_TOP - 0.3)
			"top", "apron":
				_cap_piece(r, BK_TOP + 0.04, BK_FLOOR, LAMPLIT)
			"quay":
				_cap_piece(r, BK_QUAY + 0.05, BK_FACE, LAMPLIT)
			"walk":
				_cap_piece(r, BK_WALK + 0.05, BK_FLOOR.darkened(0.06), LAMPLIT)
			"stone", "stone_w":
				_bkop_setts(_bkop_pt(r[0], BK_QUAY), _bkop_pt(r[1], BK_QUAY),
						_bkop_pt(r[2], BK_WALK), _bkop_pt(r[3], BK_WALK), 5)
			"ramp":
				_bkop_panel(_bkop_pt(r[0], -16.6), _bkop_pt(r[1], BK_HIGH + 0.05),
						_bkop_pt(r[2], BK_HIGH + 0.05), _bkop_pt(r[3], -16.6), BK_FLOOR)
			_:
				_bkop_steps(r, sk)
	_bkop_river_edge(rings)
	_bkop_museum(rings.crest, rings.ramp, rings.head)
	_no_roof = false


## Narrow walking stairs have separate footprints. The long seats have a broad
## pale nose, dark riser and transverse joints instead of a single grey incline.
func _bkop_steps(r: PackedVector2Array, sk: Dictionary) -> void:
	var diagonal: bool = sk["key"] == "bk_675"
	var seat: bool = sk["style"] == "seats"
	var a := r[0] if diagonal else r[3]
	var b := r[3] if diagonal else r[2]
	var c := r[2] if diagonal else r[1]
	var d := r[1] if diagonal else r[0]
	var top := float(sk["ha"])
	var low := BK_WALK if top == BK_TOP else BK_QUAY
	var n := int(sk["rows"])
	var bays := maxi(1, roundi(a.distance_to(b) / 4.3)) if seat else 1
	for i in n:
		var t := float(i) / n
		var f := float(i + 1) / n
		var p := a.lerp(d, t)
		var q := b.lerp(c, t)
		var l := a.lerp(d, f)
		var h := b.lerp(c, f)
		var y := lerpf(top, low, t) + 0.05
		var foot := lerpf(top, low, f) + 0.05
		var edge := l.lerp(p, 0.17) if seat else l
		var end := h.lerp(q, 0.17) if seat else h
		for k in bays:
			var u := float(k) / bays
			var v := float(k + 1) / bays
			var col := BK_FLOOR.darkened(0.1 * _hash01(k, i) + (0.0 if seat else 0.12))
			_quad(_bkop_pt(p.lerp(q, u), y), _bkop_pt(p.lerp(q, v), y), _bkop_pt(edge.lerp(end, v), y),
					_bkop_pt(edge.lerp(end, u), y), Vector3.UP, col, LAMPLIT, LAMPLIT, LAMPLIT, LAMPLIT)
		if seat:
			_quad(_bkop_pt(edge, y), _bkop_pt(end, y), _bkop_pt(h, y), _bkop_pt(l, y), Vector3.UP, BK_NOSE, LAMPLIT, LAMPLIT, LAMPLIT, LAMPLIT)
		_bkop_panel(_bkop_pt(l, foot), _bkop_pt(h, foot), _bkop_pt(h, y), _bkop_pt(l, y), BK_FACE)
		_bkop_panel(_bkop_pt(p, low - 0.2), _bkop_pt(l, low - 0.2), _bkop_pt(l, y), _bkop_pt(p, y), BK_FACE)
		# The right cheek of these two is the retaining wall that _bkop_river_edge draws.
		if diagonal or sk["key"] == "bk_676":
			continue
		_bkop_panel(_bkop_pt(h, low - 0.2), _bkop_pt(q, low - 0.2), _bkop_pt(q, y), _bkop_pt(h, y), BK_FACE)
	if diagonal or sk["key"] == "bk_676":
		# A hand inside the flight, clear of the posts on the walls that meet it.
		var hand := 0.14 / a.distance_to(b)
		_bkop_rail(_bkop_pt(a.lerp(b, hand), top + 0.2), _bkop_pt(d.lerp(c, hand), low + 0.2), true, false)
		_bkop_rail(_bkop_pt(b.lerp(a, hand), top + 0.2), _bkop_pt(c.lerp(d, hand), low + 0.2), true, false)
		_bkop_stop(_bkop_pt(a, top + 1), _bkop_pt(d, low + 1), low - 0.3)
		_bkop_stop(_bkop_pt(b, top + 1), _bkop_pt(c, low + 1), low - 0.3)


## Every exposed lip goes down beyond the grown floor. Keep the two path
## landings open, especially the foot of the long diagonal flight.
func _bkop_wall(a: Vector2, b: Vector2, top: float, bottom: float, rail := true, last := true) -> void:
	var p := _bkop_pt(a, top + 0.04)
	var q := _bkop_pt(b, top + 0.04)
	_bkop_panel(_bkop_pt(a, bottom), _bkop_pt(b, bottom), q, p, BK_FACE)
	_bkop_stop(p + Vector3.UP * 0.95, q + Vector3.UP * 0.95, bottom)
	if rail:
		_bkop_rail(p, q, last, false)


func _bkop_river_edge(r: Dictionary) -> void:
	var quay: PackedVector2Array = r.quay
	for i in 3:
		_bkop_wall(quay[i], quay[i + 1], BK_QUAY + 0.01, BK_RIVER - 0.5, false)
	var apron: PackedVector2Array = r.apron
	var top: PackedVector2Array = r.top
	var walk: PackedVector2Array = r.walk
	_bkop_wall(walk[-2], walk[-3], BK_TOP, BK_WALK - 0.4)
	_bkop_wall(apron[0], apron[1], BK_TOP, BK_WALK - 0.4, true, false)
	_bkop_wall(apron[1], apron[2], BK_TOP, BK_WALK - 0.4)
	_bkop_wall(top[1], top[2], BK_TOP, BK_WALK - 0.4)
	# The far side of the trench beside stair 675 and the right cheek of 676.
	_bkop_wall(top[0], top[1], BK_TOP, BK_WALK - 0.4, false)
	_bkop_wall(apron[3], apron[0], BK_TOP, BK_WALK - 0.4, false)
	for i in range(5, top.size() - 1):
		_bkop_panel(_bkop_pt(top[i], BK_TOP - 1), _bkop_pt(top[i + 1], BK_TOP - 1),
				_bkop_pt(top[i + 1], BK_TOP + 0.04), _bkop_pt(top[i], BK_TOP + 0.04), BK_FACE)


## Stagger the joints on the inclined grey courses. Interpolating both ends
## independently keeps the taper flush with the lane and ramp.
func _bkop_setts(a: Vector3, b: Vector3, c: Vector3, d: Vector3, rows: int) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 0.96))
	for j in rows:
		var t := float(j) / rows
		var f := float(j + 1) / rows
		var off := 0.5 * (j % 2)
		for i in n + j % 2:
			var u := maxf(0, (i - off) / n)
			var v := minf(1, (i + 1 - off) / n)
			var p := a.lerp(b, u)
			var q := a.lerp(b, v)
			var l := d.lerp(c, u)
			var h := d.lerp(c, v)
			var col := Color("#928c85").darkened(0.26 * _hash01(i, j))
			_bkop_panel(p.lerp(l, t), q.lerp(h, t), q.lerp(h, f), p.lerp(l, f), col)


## The museum terrace above the lane: field stones up to its railing, then, where path 323
## climbs between them, a second lower bank of setts with a railing of its own.
func _bkop_museum(crest: PackedVector2Array, ramp: PackedVector2Array, head: PackedVector2Array) -> void:
	var inland := Vector2(-0.6428, 0.7660)
	for i in [1, 2]:
		_bkop_stones(crest[i], crest[i + 1], crest[i] - inland * 3.8, crest[i + 1] - inland * 3.8, false)
	_bkop_stones(crest[3], crest[4], ramp[3], ramp[2], true)
	for i in [1, 2, 3]:
		_bkop_rail(_bkop_pt(crest[i], BK_HIGH + 0.03), _bkop_pt(crest[i + 1], BK_HIGH + 0.03), i == 3)
		_bkop_stop(_bkop_pt(crest[i], BK_HIGH + 1), _bkop_pt(crest[i + 1], BK_HIGH + 1), BK_TOP - 0.3)
		_bkop_shrubs(crest[i] + inland * 1.05, crest[i + 1] + inland * 1.05, i)
	# The stones run on round the short return beside the splash plaza.
	_bkop_panel(_bkop_pt(crest[1], BK_TOP), _bkop_pt(crest[0], BK_TOP), _bkop_pt(crest[0], BK_HIGH + 0.03),
			_bkop_pt(crest[1], BK_HIGH + 0.03), BK_ROCK[1])
	var p := ramp[0]
	var q := ramp[1]
	var foot_p := p - inland * 0.6
	var foot_q := q - inland * 3.4
	_bkop_setts(_bkop_pt(foot_p, _bkop_foot(foot_p)), _bkop_pt(foot_q, _bkop_foot(foot_q)),
			_bkop_pt(q, BK_HIGH + 0.05), _bkop_pt(p, -16.6), 5)
	_bkop_rail(_bkop_pt(p, -16.6), _bkop_pt(q, BK_HIGH + 0.05), false)
	_bkop_rail(_bkop_pt(head[0], BK_HIGH + 0.03), _bkop_pt(head[1], BK_HIGH + 0.03))
	_bkop_stop(_bkop_pt(p, -15.6), _bkop_pt(q, BK_HIGH + 1), BK_TOP - 0.3)
	_bkop_stop(_bkop_pt(head[0], BK_HIGH + 1), _bkop_pt(head[1], BK_HIGH + 1), BK_TOP - 0.3)
	var foot_end := head[1] - inland * 4.6
	_bkop_close(p, q, foot_p, foot_q, _bkop_foot(foot_p), _bkop_foot(foot_q))
	_bkop_close(head[0], head[1], foot_q, foot_end, _bkop_foot(foot_q), _bkop_foot(foot_end))
	# The setts go on to the flight. A plain wall here let the ground's slope show before it.
	_bkop_setts(_bkop_pt(foot_q, _bkop_foot(foot_q)), _bkop_pt(foot_end, _bkop_foot(foot_end)),
			_bkop_pt(head[1], BK_HIGH + 0.05), _bkop_pt(head[0], BK_HIGH + 0.05), 5)


## A bank's crest has its railing's stop. This closes its foot and its ends, or a car drives in under the stones.
func _bkop_close(p: Vector2, q: Vector2, foot_p: Vector2, foot_q: Vector2, low_p: float, low_q: float) -> void:
	_bkop_stop(_bkop_pt(foot_p, low_p + 0.9), _bkop_pt(foot_q, low_q + 0.9), BK_TOP - 0.3)
	_bkop_stop(_bkop_pt(foot_p, low_p + 0.9), _bkop_pt(p, BK_HIGH + 1), BK_TOP - 0.3)
	_bkop_stop(_bkop_pt(foot_q, low_q + 0.9), _bkop_pt(q, BK_HIGH + 1), BK_TOP - 0.3)
	# And rows inside, closer than a car is wide: the map's lane runs along the foot.
	var rows := ceili(maxf(p.distance_to(foot_p), q.distance_to(foot_q)) / 1.6)
	for i in range(1, rows):
		var t := float(i) / rows
		_bkop_stop(_bkop_pt(foot_p.lerp(p, t), lerpf(low_p, BK_HIGH, t) + 0.9),
				_bkop_pt(foot_q.lerp(q, t), lerpf(low_q, BK_HIGH, t) + 0.9), BK_TOP - 0.3)


## The lane's own level at the foot of a bank. The blurred grid climbs towards the terrace, so
## it is held between the promenade and just under the crest.
func _bkop_foot(p: Vector2) -> float:
	return clampf(map.terrain_height(p.x, p.y), BK_TOP, BK_HIGH - 0.65)


## Rounded warm stones in dark mortar, the same courses as bulwar_stone's banks so that the two
## meet without a seam. `climbs`: the foot follows the ramp instead of the lane.
func _bkop_stones(p: Vector2, q: Vector2, foot_p: Vector2, foot_q: Vector2, climbs: bool) -> void:
	var low_p := -16.6 if climbs else _bkop_foot(foot_p)
	var low_q := BK_HIGH - 0.05 if climbs else _bkop_foot(foot_q)
	_bkop_close(p, q, foot_p, foot_q, low_p, low_q)
	var count := maxi(1, roundi(p.distance_to(q) / 1.6))
	for j in count:
		var t := float(j) / count
		var f := float(j + 1) / count
		var low_a := foot_p.lerp(foot_q, t)
		var low_b := foot_p.lerp(foot_q, f)
		var ya := lerpf(-16.6, BK_HIGH - 0.05, t) if climbs else _bkop_foot(low_a)
		var yb := lerpf(-16.6, BK_HIGH - 0.05, f) if climbs else _bkop_foot(low_b)
		var left := _bkop_pt(low_a, ya)
		var right := _bkop_pt(low_b, yb)
		var high := _bkop_pt(p.lerp(q, t), BK_HIGH + 0.03)
		var far := _bkop_pt(p.lerp(q, f), BK_HIGH + 0.03)
		# The wedge above the ramp runs out to nothing where the two walks meet.
		if far.distance_to(right) < 0.6:
			continue
		var normal := (high - left).cross(right - left).normalized()
		_quad(left, right, far, high, normal, BK_ROCK[0].darkened(0.3))
		var rows := clampi(roundi(high.distance_to(left) / 1.05), 1, 4)
		for k in rows:
			var c := left.lerp(high, (k + 0.5) / rows).lerp(right.lerp(far, (k + 0.5) / rows), 0.5) + normal * 0.07
			var du := (right - left) * (0.43 + _hash01(k, j) * 0.05)
			var dv := (high - left) * (0.43 / rows)
			var u := du * 0.56
			var col: Color = BK_ROCK[int(_hash01(j, k) * 4.99)]
			_quad(c - du, c - u - dv, c + u - dv, c + du, normal, col)
			_quad(c - du, c + du, c + u + dv, c - u + dv, normal, col)


## Low rounded shrubs behind the railing, with gaps so that the white museum shows between them.
func _bkop_shrubs(p: Vector2, q: Vector2, lot: int) -> void:
	var n := maxi(1, roundi(p.distance_to(q) / 3.1))
	for i in n:
		if (i + lot) % 5 == 4:
			continue
		var c := p.lerp(q, (i + 0.5) / n)
		var h := 0.62 + 0.34 * _hash01(i, lot)
		_frustum(_circle(c, 1.02, 7), BK_HIGH, _circle(c, 0.62, 7), BK_HIGH + h, BK_LEAF[(i + lot) % 3])
		_collide_span(_circle(c, 0.8, 5), BK_HIGH - 2.0, BK_HIGH + h)


## The two moored hulls lie clear of the quay in the bank's own frame.
func _build_statki_powisle(_site: Dictionary) -> void:
	_bkop_frame(Vector2.ZERO)
	_g = BK_RIVER
	_no_roof = false
	_bkop_steamer(BK_SHIP.x, BK_SHIP.y)
	_bkop_party_barge(BK_BARGE.x, BK_BARGE.y)


func _bkop_at(u: float, v: float, y: float) -> Vector3:
	return _bkop_pt(_w(u, v), y)


## A white rail on stanchions round a deck, drawn along straight runs only.
func _bkop_deck_rail(a: Vector2, b: Vector2, y: float, col: Color) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.4))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_beam(_bkop_at(p.x, p.y, y), _bkop_at(p.x, p.y, y + 0.95), 0.08, col, false)
	for rise: float in [0.5, 0.95]:
		_beam(_bkop_at(a.x, a.y, y + rise), _bkop_at(b.x, b.y, y + rise), 0.08, col, false)


## The red restaurant ship: two open decks under a red awning and a paddle guard on each side.
func _bkop_steamer(u: float, v: float) -> void:
	var deck := BK_RIVER + 1.5
	var roof := deck + 2.55
	var hull := _lpoly([[u - 19, v - 1.9], [u - 17, v - 3.3], [u + 11, v - 3.3], [u + 16.2, v - 2.1], [u + 19, v],
			[u + 16.2, v + 2.1], [u + 11, v + 3.3], [u - 17, v + 3.3], [u - 19, v + 1.9]])
	_prism(hull, BK_RIVER - 0.5, deck - 0.42, Color("#23262a"), Color.TRANSPARENT)
	_prism(hull, deck - 0.42, deck, BK_RED, Color("#a9815c"))
	_collide_span(hull, BK_RIVER - 0.6, deck + 1.0)
	# The saloon, its warm windows and the upper deck on top of it.
	_lbox(u - 2.5, v, 12.5, 2.25, deck, roof, BK_RED.darkened(0.12))
	for side: float in [-1.0, 1.0]:
		for i in 8:
			if i == 3 or i == 4:
				continue
			_lbox(u - 13.2 + 3.05 * i, v + side * 2.25, 1.12, 0.07, deck + 0.85, deck + 2.1, Color("#f0d9ae"), M_PAVILION)
		_bkop_deck_rail(Vector2(u - 16.8, v + side * 3.15), Vector2(u + 11.0, v + side * 3.15), deck, BK_WHITE)
		_bkop_deck_rail(Vector2(u - 15.6, v + side * 2.95), Vector2(u + 10.6, v + side * 2.95), roof + 0.2, BK_WHITE)
		for i in 5:
			_bkop_belt(u - 14.5 + 6.0 * i, v + side * 3.05, roof + 0.72, side)
		_bkop_paddle(u - 2.5, v + side * 3.3, side, deck)
	_lbox(u - 2.5, v, 13.3, 3.05, roof, roof + 0.2, BK_WHITE, M_STONE, Color("#b98f66"))
	# Tables on the upper deck show at the open bow end, the awning covers the rest.
	for i in 3:
		for side: float in [-1.0, 1.0]:
			_lbox(u + 6.4 + 1.75 * i, v + side * 1.45, 0.5, 0.42, roof + 0.2, roof + 0.95, BK_WHITE.darkened(0.3), M_STONE, BK_WHITE)
	var eave := roof + 2.45
	var cloth := _rect(u - 5.6, v, 9.9, 3.0)
	_prism(cloth, eave, eave + 0.24, BK_RED.lightened(0.08), Color.TRANSPARENT)
	_frustum(cloth, eave + 0.24, _rect(u - 5.6, v, 9.3, 0.25), eave + 1.0, BK_RED.lightened(0.05))
	for i in 5:
		for side: float in [-1.0, 1.0]:
			_beam(_bkop_at(u - 15.0 + 4.7 * i, v + side * 2.75, roof + 0.2), _bkop_at(u - 15.0 + 4.7 * i, v + side * 2.75, eave), 0.11, BK_WHITE, false)
	for side: float in [-1.0, 1.0]:
		_lbox(u - 5.6, v + side * 3.06, 9.6, 0.06, eave - 0.14, eave - 0.02, Color("#ffcf89"), M_LAMP)
	# The wheelhouse on the foredeck and a banded funnel behind the awning's front edge.
	_lbox(u + 12.4, v, 1.5, 1.35, deck, deck + 2.7, BK_WHITE)
	_lbox(u + 12.4, v, 1.56, 1.41, deck + 1.35, deck + 2.25, Color("#50646e"), M_PAVILION)
	_lbox(u + 12.4, v, 1.8, 1.65, deck + 2.7, deck + 2.88, BK_RED)
	var stack := _circle(_w(u + 5.1, v), 0.52, 8)
	_prism(stack, roof + 0.2, roof + 3.3, Color("#23262a"), Color.TRANSPARENT)
	_prism(stack, roof + 3.3, roof + 3.8, BK_RED, Color.TRANSPARENT)
	_prism(stack, roof + 3.8, roof + 4.3, Color("#23262a"), Color("#17191b"))
	# The broad gangway to the quay under red hoops.
	var p := _bkop_at(u - 12.0, v + 3.3, deck + 0.04)
	var q := _bkop_at(u - 12.0, 0.7, BK_QUAY + 0.16)
	var across := Vector3(_a.x, 0, _a.y) * 1.1
	var n := (q - p).cross(across).normalized()
	_quad(p - across, p + across, q + across, q - across, n * signf(n.y), Color("#a9815c"))
	for side: float in [-1.0, 1.0]:
		_beam(p + across * side, q + across * side, 0.18, BK_IRON)
	for i in 5:
		var c := p.lerp(q, 0.06 + 0.22 * i)
		var prev := c - across
		for k in range(1, 7):
			var a := PI * k / 6.0
			var at := c - across * cos(a) + Vector3.UP * 2.25 * sin(a)
			_beam(prev, at, 0.13, BK_RED.lightened(0.1), false)
			prev = at


## A lifebelt is a flat red octagon with a pale middle, facing out from the rail.
func _bkop_belt(u: float, v: float, y: float, side: float) -> void:
	var n := Vector3(_b.x, 0, _b.y) * side
	for ring: Vector2 in [Vector2(0.37, 0.05), Vector2(0.17, 0.09)]:
		var c := _bkop_at(u, v + side * ring.y, y)
		var col := BK_RED.lightened(0.18) if ring.x > 0.3 else BK_WHITE
		for i in 4:
			var a := TAU * i / 8.0
			_bkop_fan(c, a, ring.x, n, col)
			_bkop_fan(c, a + PI, ring.x, n, col)


func _bkop_fan(c: Vector3, a: float, r: float, n: Vector3, col: Color) -> void:
	var along := Vector3(_a.x, 0, _a.y)
	var p := c + (along * cos(a) + Vector3.UP * sin(a)) * r
	var q := c + (along * cos(a + TAU / 8.0) + Vector3.UP * sin(a + TAU / 8.0)) * r
	var uv := Vector2(-1, -1)
	if (q - c).cross(p - c).dot(n) > 0.0:
		_tri(c, p, q, n, col, uv, uv, uv, -1)
	else:
		_tri(c, q, p, n, col, uv, uv, uv, -1)


## Half a drum over the paddle wheel: a pale fan on a red guard, the ship's mark from above
## and from the quay.
func _bkop_paddle(u: float, v: float, side: float, deck: float) -> void:
	var r := 2.35
	var y := deck - 0.45
	var out := Vector3(_b.x, 0, _b.y) * side
	var along := Vector3(_a.x, 0, _a.y)
	var c := _bkop_at(u, v, y)
	var w := out * 1.35
	var uv := Vector2(-1, -1)
	for i in 8:
		var a := PI * i / 8.0
		var b := PI * (i + 1) / 8.0
		var p := (along * cos(a) + Vector3.UP * sin(a)) * r
		var q := (along * cos(b) + Vector3.UP * sin(b)) * r
		var n := (p + q).normalized()
		_quad(c + p, c + q, c + q + w, c + p + w, n, BK_RED)
		_quad(c + p + w, c + q + w, c + q * 0.74 + w, c + p * 0.74 + w, out, BK_RED)
		var h := c + w
		var col := BK_WHITE if i % 2 == 0 else BK_RED.darkened(0.3)
		if side > 0.0:
			_tri(h, h + q * 0.74, h + p * 0.74, out, col, uv, uv, uv, -1)
		else:
			_tri(h, h + p * 0.74, h + q * 0.74, out, col, uv, uv, uv, -1)
	_lbox(u, v + side * 0.68, r, 0.67, BK_RIVER - 0.3, y, Color("#23262a"))


## The long dark party barge under a white tent. By night an unbroken blue line runs round it.
func _bkop_party_barge(u: float, v: float) -> void:
	var deck := BK_RIVER + 1.15
	var hull := _lpoly([[u - 18, v - 2.6], [u - 16.6, v - 4], [u + 16.6, v - 4], [u + 18, v - 2.6],
			[u + 18, v + 2.6], [u + 16.6, v + 4], [u - 16.6, v + 4], [u - 18, v + 2.6]])
	_prism(hull, BK_RIVER - 0.5, deck, Color("#2b2f36"), Color("#6e665f"))
	_collide_span(hull, BK_RIVER - 0.6, deck + 1.0)
	for i in hull.size():
		var a := hull[i]
		var b := hull[(i + 1) % hull.size()]
		var n := (b - a).normalized()
		var out := Vector2(n.y, -n.x)
		if out.dot((a + b) * 0.5 - _w(u, v)) < 0.0:
			out = -out
		_beam(_bkop_pt(a + out * 0.09, deck - 0.12), _bkop_pt(b + out * 0.09, deck - 0.12), 0.3, Color("#4a5cff"), true, M_LAMP)
	# Glass sides under the tent, dark frames between the bays.
	var eave := deck + 2.75
	_lbox(u + 1.5, v, 11.6, 3.05, deck, eave, Color("#3a3430"))
	for side: float in [-1.0, 1.0]:
		for i in 7:
			_lbox(u - 8.4 + 3.3 * i, v + side * 3.05, 1.38, 0.07, deck + 0.35, eave - 0.3, Color("#efce9a"), M_PAVILION)
		_lbox(u + 1.5 + side * 11.6, v, 0.07, 2.3, deck + 0.35, eave - 0.3, Color("#efce9a"), M_PAVILION)
		_bkop_deck_rail(Vector2(u - 16.6, v + side * 3.8), Vector2(u + 16.6, v + side * 3.8), deck, BK_IRON)
		_lbox(u + 1.5, v + side * 3.72, 12.3, 0.06, eave - 0.02, eave + 0.2, Color("#4a5cff"), M_LAMP)
	# Three peaks in one cloth: each bay rises to its own short ridge.
	for i in 3:
		var c := u + 1.5 + (i - 1) * 8.2
		_prism(_rect(c, v, 4.1, 3.65), eave, eave + 0.2, BK_WHITE, Color.TRANSPARENT)
		_frustum(_rect(c, v, 4.1, 3.65), eave + 0.2, _rect(c, v, 0.5, 0.4), eave + 1.9, BK_WHITE.darkened(0.03 * (i % 2)))
	# The open stern deck has lounge blocks and low tables.
	for i in 2:
		for side: float in [-1.0, 1.0]:
			_lbox(u - 15.4 + 3.0 * i, v + side * 2.2, 0.85, 0.5, deck, deck + 0.46, Color("#4d5361"), M_STONE, Color("#8b93a8"))
		_lbox(u - 15.4 + 3.0 * i, v, 0.45, 0.45, deck, deck + 0.55, BK_IRON, M_STONE, Color("#b08a63"))
	_lbox(u + 15.4, v, 1.2, 1.7, deck, deck + 1.05, Color("#3a3430"), M_STONE, Color("#b08a63"))
	var p := _bkop_at(u + 4.0, v + 4.0, deck + 0.04)
	var q := _bkop_at(u + 4.0, -2.0, BK_QUAY + 0.16)
	var across := Vector3(_a.x, 0, _a.y) * 0.8
	var up := (q - p).cross(across).normalized()
	_quad(p - across, p + across, q + across, q - across, up * signf(up.y), Color("#9b7a58"))
	for side: float in [-1.0, 1.0]:
		_beam(p + across * side, q + across * side, 0.16, BK_IRON)
		_beam(p + across * side + Vector3.UP, q + across * side + Vector3.UP, 0.08, BK_IRON, false)
