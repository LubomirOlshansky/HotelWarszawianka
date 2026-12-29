extends "res://scripts/landmarks/shared.gd"
## Solec between the railway and Poniatowski bridges (plan E). The inland and river edges
## of each SUNKEN band are also the slab edges, so the bends have no separate survey to drift.
const SO_O := Vector2(797, -455)
const SO_U := Vector2(0.5592, 0.8290)
const SO_V := Vector2(-0.8290, 0.5592)
const SO_TOP := -17.4
const SO_LOW := -20.45
const SO_WATER := -23.13
const SO_LIFT := 0.085
const SO_RUN := 5.4
const SO_LANDING_REACHES: Array[Vector2] = [Vector2(108, 142), Vector2(172, 193), Vector2(222, 242), Vector2(243, 266)]
const SO_LANDING_RAIL_INSET := 4.6
## The inland ends of the barge gangways in the quay's (u, v) frame.
const SO_GANGWAY_LANDINGS: Array[Vector2] = [Vector2(182.0, 5.7), Vector2(230.5, 4.85)]
const SO_SEAT := Color("#bdb7a8")
const SO_FACE := Color("#98938a")
const SO_SLAB := Color("#c9c5ba")
const SO_IRON := Color("#383e40")
const SO_RUST := Color("#a65232")
const SO_RUBBER := Color("#24292a")


func _solec_frame() -> void:
	_o = SO_O
	_a = SO_U
	_b = SO_V
	_mode = M_STONE


func _find_bulwar_solec() -> void:
	var bank: Array[PackedVector2Array] = []
	for sk: Dictionary in map._sunk:
		if sk.get("site") == "bulwar_solec" and sk["ride"]:
			bank.append(sk["ring"])
	if bank.is_empty():
		return
	_add_site("bulwar_solec", bank)
	# Long diagonal triangles have boxes reaching well into the lanes and river.
	sites[-1]["pick_rings"] = bank
	_solec_frame()
	_add_site("barki_solec", [_rect(200.0, -4.9, 37.0, 9.1), _rect(110.0, 2.5, 11.0, 2.4)])
	sites[-1]["pick_rings"] = sites[-1]["zone"]


func _so3(p: Vector2, y: float) -> Vector3:
	var w := _wl(p)
	return Vector3(w.x, y, w.y)


func _so_flat(a: Vector2, b: Vector2, c: Vector2, d: Vector2, y: float, col: Color) -> void:
	_quad(_so3(a, y), _so3(b, y), _so3(c, y), _so3(d, y), Vector3.UP, col, LAMPLIT, LAMPLIT, LAMPLIT, LAMPLIT)


## A front runs upstream, including the short returns at the landing corners.
func _so_face(a: Vector2, b: Vector2, y0: float, y1: float, col: Color) -> void:
	var axis := _wl(b) - _wl(a)
	_quad(_so3(a, y0), _so3(b, y0), _so3(b, y1), _so3(a, y1), Vector3(axis.y, 0, -axis.x).normalized(), col)


func _build_bulwar_solec(site: Dictionary) -> void:
	_solec_frame()
	# A tap needs the slab heights as well as the band footprints in the pick grid.
	_no_roof = false
	_g = SO_LOW
	var crest := PackedVector2Array()
	var shore := PackedVector2Array()
	for ring: PackedVector2Array in site["zone"]:
		if crest.is_empty():
			crest.append(_local(ring[-1]) - Vector2(0, 2.2))
		crest.append(_local(ring[-2]) - Vector2(0, 2.2))
		for i in range(0 if shore.is_empty() else 1, ring.size() - 2):
			shore.append(_local(ring[i]))
	for i in crest.size() - 1:
		var a := crest[i]
		var b := crest[i + 1]
		_so_flat(a, b, b + Vector2(0, 2.2), a + Vector2(0, 2.2), SO_TOP + SO_LIFT, Color("#afa99d"))
	_so_rows(crest)
	# The older band ends higher on the lower path. Its short connector is graded
	# like the two SUNKEN approaches so the walks meet without a kerb.
	_so_join(13.38, 13.22, -18.99, SO_LOW)
	_so_join(21.23, 21.1, -17.12, SO_TOP)
	_so_quay(shore, crest)


func _so_join(v0: float, v1: float, y0: float, y1: float) -> void:
	var a := Vector2(0.46, v0)
	var b := Vector2(6, v1)
	var w := Vector2(0, 1.1)
	var axis := _so3(b, y1) - _so3(a, y0)
	var normal := Vector3(_b.x, 0, _b.y).cross(axis).normalized()
	_quad(_so3(a - w, y0 + SO_LIFT), _so3(b - w, y1 + SO_LIFT), _so3(b + w, y1 + SO_LIFT),
			_so3(a + w, y0 + SO_LIFT), normal, Color("#aaa599"))


## The two coordinates of a cut are u at the crest and u at the foot. Keep the slight
## skew of each mapped stair. The last one runs back towards the railway as it climbs.
func _so_rows(crest: PackedVector2Array) -> void:
	var start := Vector2.ONE * (crest[0].x + 0.24)
	for i in SOLEC_FLIGHTS.size():
		var f: Array = SOLEC_FLIGHTS[i]
		var foot := _local(f[0])
		var up := _local(f[1]) - foot
		var centre := foot.x + up.x * (_so_v(crest, foot.x) - foot.y) / up.y
		var cut := Vector2(centre, centre - up.x * SO_RUN / up.y)
		var last := i == SOLEC_FLIGHTS.size() - 1
		var half := Vector2.ONE * (0.86 if last else 0.95)
		var left := cut - Vector2.ONE * 1.2
		var right := Vector2.ONE * crest[-1].x if last else cut + Vector2.ONE * 1.2
		_so_bays(crest, start, left)
		_so_treads(crest, cut - half, cut + half, 18 if i == 1 else 17)
		_so_cheek(crest, left, cut - half)
		_so_cheek(crest, cut + half, right)
		start = right
	_so_cheek(crest, Vector2.ONE * crest[0].x, Vector2.ONE * (crest[0].x + 0.24))


func _so_v(line: PackedVector2Array, u: float) -> float:
	for i in range(1, line.size()):
		var a := line[i - 1]
		var b := line[i]
		if b.x >= u and b.x - a.x > 0.01:
			return lerpf(a.y, b.y, (u - a.x) / (b.x - a.x))
	return line[-1].y


func _so_cut(crest: PackedVector2Array, cut: Vector2, t: float) -> Vector2:
	var u := lerpf(cut.x, cut.y, t)
	return Vector2(u, _so_v(crest, u) - SO_RUN * t)


## Break the pours at bends. A charcoal joint goes through the whole section every
## twelve metres or so, drawn edge to edge with the pale slabs to avoid flicker.
func _so_bays(crest: PackedVector2Array, start: Vector2, end: Vector2) -> void:
	var stops := PackedVector2Array()
	for p in crest:
		if p.x > start.x and p.x < end.x:
			stops.append(Vector2.ONE * p.x)
	stops.append(end)
	for stop in stops:
		var n := maxi(1, roundi((stop.x - start.x) / 12.0))
		var prev := start
		for i in range(1, n + 1):
			var next := start.lerp(stop, float(i) / n)
			var joint := next - Vector2.ONE * 0.11 if i < n else next
			_so_treads(crest, prev, joint, 6)
			if i < n:
				_so_treads(crest, joint, next, 6, true)
			prev = next
		start = stop


func _so_treads(crest: PackedVector2Array, left: Vector2, right: Vector2, n: int, seam := false) -> void:
	var rise := (SO_TOP - SO_LOW) / n
	for k in n:
		var y := SO_TOP + SO_LIFT - rise * k
		var a := _so_cut(crest, left, float(k) / n)
		var b := _so_cut(crest, right, float(k) / n)
		var c := _so_cut(crest, right, float(k + 1) / n)
		var d := _so_cut(crest, left, float(k + 1) / n)
		var tone := SO_SEAT.darkened(_hash01(left.x, k) * 0.055) if n == 6 else Color("#ded9ca")
		var shade := Color("#817d74")
		if seam:
			_so_flat(a, b, c, d, y, shade)
		else:
			# The shadow at the back reads even from inland where the riser itself is hidden.
			var e := a.lerp(d, 0.19 if n == 6 else 0.24)
			var f := b.lerp(c, 0.19 if n == 6 else 0.24)
			_so_flat(a, b, f, e, y, shade if k > 0 else tone)
			_so_flat(e, f, c, d, y, tone)
			if k == 5 and n == 6 and _hash01(left.x, 4.1) < 0.38:
				var grass := Color("#868349") if left.x < 230.0 else Color("#bba06d")
				_so_flat(e.lerp(f, 0.12), e.lerp(f, 0.65), e.lerp(f, 0.54).lerp(c, 0.28),
						e.lerp(f, 0.25).lerp(d, 0.34), y + 0.026, grass)
		_so_face(d, c, y - rise, y, shade if seam else SO_FACE)


## Solid sloping cheeks close the exposed ends of the seats beside the shallower walking steps.
func _so_cheek(crest: PackedVector2Array, left: Vector2, right: Vector2) -> void:
	var a := _so_cut(crest, left, 0.0)
	var b := _so_cut(crest, left, 1.0)
	var c := _so_cut(crest, right, 1.0)
	var d := _so_cut(crest, right, 0.0)
	# Clear the highest corner of each seat as the cheek runs down beside it.
	var hi := SO_TOP + 0.61
	var lo := SO_LOW + 0.61
	var normal := (_so3(b, lo) - _so3(a, hi)).cross(_so3(d, hi) - _so3(a, hi)).normalized()
	_quad(_so3(a, hi), _so3(b, lo), _so3(c, lo), _so3(d, hi), normal * signf(normal.y), SO_SLAB)
	for side in 2:
		var p := a if side == 0 else d
		var q := b if side == 0 else c
		var axis := (_wl(q) - _wl(p)).normalized()
		_quad(_so3(p, hi), _so3(q, lo), _so3(q, lo - 0.85), _so3(p, hi - 0.85),
				Vector3(-axis.y, 0, axis.x) * (2.0 * side - 1.0), SO_FACE)
	_so_face(b, c, lo - 0.65, lo, SO_SLAB)
	_so_face(d, a, hi - 0.65, hi, SO_SLAB)


## The quay top spans to the toe of the seats. The two narrow stretches of walk
## between projecting slabs follow the actual indents of shore 266.
func _so_quay(shore: PackedVector2Array, crest: PackedVector2Array) -> void:
	var y := SO_LOW + SO_LIFT
	for i in shore.size() - 1:
		var a := shore[i]
		var b := shore[i + 1]
		var out := (a.x + b.x) * 0.5
		var landing := (out > 108 and out < 142.56) or (out > 171.9 and out < 194.1) \
				or (out > 221.07 and out < 242.35) or (out > 243 and out < 266)
		if b.x - a.x > 0.01:
			var c := Vector2(b.x, _so_v(crest, b.x) - SO_RUN)
			var d := Vector2(a.x, _so_v(crest, a.x) - SO_RUN)
			if landing:
				var panels := maxi(1, roundi((b.x - a.x) / 5.5))
				for k in panels:
					var t0 := float(k) / panels
					var t1 := float(k + 1) / panels
					var edge := t1 - 0.085 / (b.x - a.x)
					var tone := SO_SLAB.darkened(_hash01(out, k) * 0.045)
					_so_flat(a.lerp(b, t0), a.lerp(b, edge), d.lerp(c, edge), d.lerp(c, t0), y, tone)
					_so_flat(a.lerp(b, edge), a.lerp(b, t1), d.lerp(c, t1), d.lerp(c, edge), y, SO_FACE)
			else:
				_so_flat(a, b, c, d, y, Color("#a39f94"))
		_so_face(a, b, SO_WATER - 0.28, y - 0.28, Color("#787673"))
		_so_face(a, b, y - 0.28, y, SO_SLAB)
		# Shore 265 is tagged as a natural bank and otherwise has no wall at all.
		if out >= 30 and out <= 318:
			var low := SO_WATER - 0.28
			map._solid(&"landmark", [_so3(a, low), _so3(b, low), _so3(b, y),
					_so3(a, low), _so3(b, y), _so3(a, y)], _r2)
	for reach: Vector2 in [Vector2(30, 130), Vector2(240, 318)]:
		_so_blocks(shore, reach)
	for reach in SO_LANDING_REACHES:
		_so_landing(shore, reach, y)


## Broken courses of rough stone at the waterline. The upper stones sit back on the lower ones.
func _so_blocks(shore: PackedVector2Array, reach: Vector2) -> void:
	for row in 2:
		var u := reach.x
		while u < reach.y - 0.2:
			var r := _hash01(u, row + 0.2)
			var end := minf(u + 1.1 + 1.2 * r, reach.y)
			var v := _so_v(shore, (u + end) * 0.5)
			var hi := SO_WATER + 0.64 + row * (0.55 + 0.17 * r)
			var col := Color("#77746c").lerp(Color("#b5ac97"), _hash01(u, 5.0))
			var depth := 0.89 - row * 0.44 + r * 0.17
			var low := SO_WATER - 0.24 if row == 0 else SO_WATER + 0.64
			# The wall closes the backs. Leave a joint between neighbouring stones.
			var a := Vector2(u, v - depth)
			var b := Vector2(end - 0.06, v - depth)
			var c := Vector2(b.x - 0.04, v + 0.18)
			var d := Vector2(a.x + 0.05, v + 0.18)
			_so_flat(a, b, c, d, hi, col)
			_so_face(a, b, low, hi, col.darkened(0.18))
			_so_face(b, c, low, hi, col.darkened(0.26))
			_so_face(d, a, low, hi, col.darkened(0.32))
			u = end


func _so_landing(shore: PackedVector2Array, reach: Vector2, y: float) -> void:
	for u: float in [reach.x + 1.5, reach.y - 1.5]:
		var v := _so_v(shore, u) + 0.56
		_lbox(u, v, 0.39, 0.33, y, y + 0.12, SO_RUST)
		_prism(_circle(_w(u, v), 0.21, 8), y + 0.12, y + 0.6, SO_IRON, Color.TRANSPARENT)
		_prism(_circle(_w(u, v), 0.32, 8), y + 0.6, y + 0.73, SO_IRON, Color("#555651"))
	# Leave the middle open for a gangway. Two short iron rails with eyes below them.
	for u: float in [reach.x + SO_LANDING_RAIL_INSET, reach.y - SO_LANDING_RAIL_INSET]:
		var v := _so_v(shore, u) + 0.26
		for s: float in [-1.0, 1.0]:
			_lbox(u + s * 2.15, v, 0.065, 0.065, y, y + 0.9, SO_IRON)
		var a := Vector2(u - 2.2, v)
		var b := Vector2(u + 2.2, v)
		_beam(_so3(a, y + 0.9), _so3(b, y + 0.9), 0.12, SO_IRON)
		_collide_span(PackedVector2Array([_wl(a), _wl(b)]), y, y + 0.9, false)
		_so_ring(Vector2(u, v), y + 0.55, 0.34, 0.09, SO_IRON)


## Vertical iron eyes and the larger hollow rubber fenders share an octagonal section.
func _so_ring(p: Vector2, y: float, r: float, thick: float, col: Color) -> void:
	for i in 8:
		var a := Vector2.from_angle(TAU * i / 8.0) * r
		var b := Vector2.from_angle(TAU * (i + 1) / 8.0) * r
		_beam(_so3(p + Vector2(a.x, 0), y + a.y), _so3(p + Vector2(b.x, 0), y + b.y), thick, col, false)


## A working pair in line, the tug outside, service floats inside. Only the lines and
## gangways cross the water's edge. The hull contours also supply the car walls.
const SO_GREEN := Color("#204b40")
const SO_WHITE := Color("#ebe8dc")
const SO_DECK := Color("#9aafb3")
const SO_RED := Color("#9c3729")
const SO_WOOD := Color("#ac7b4b")


func _build_barki_solec(_site: Dictionary) -> void:
	_solec_frame()
	_g = SO_WATER
	_no_roof = false
	_so_barge(182.0, false)
	_so_barge(218.0, true)
	_so_tug(199.0)
	_so_pontoon(173.0, 2.55)
	_so_pontoon(215.0, 2.45)
	_so_dinghy()
	for landing in SO_GANGWAY_LANDINGS:
		_so_gangway(landing.x, landing.y)
	# Spring lines to the bollards beside the gangways.
	for line: Vector4 in [Vector4(167.5, 0.12, 173.5, 6.15), Vector4(196.5, 0.12, 191.5, 5.03),
			Vector4(203.5, 0.12, 191.5, 5.03), Vector4(232.5, 0.12, 240.5, 4.63)]:
		_beam(_so3(Vector2(line.x, line.y), SO_WATER + 1.45),
				_so3(Vector2(line.z, line.w), SO_LOW + 0.57), 0.09, Color("#715338"), false)


## Hard chines, a blunt stern and a narrower raked bow. The width of the red tug's
## forefoot is much smaller than the barges' to give it a distinct plan silhouette.
func _so_hull(u: float, v: float, half: float, beam: float, nose: float, deck: float, paint: Color, top: Color) -> void:
	var hull := _lpoly([[u - half, v - beam + 0.85], [u - half + 0.85, v - beam], [u + half - 3.4, v - beam],
			[u + half - 1.25, v - beam + 0.65], [u + half, v - nose], [u + half, v + nose],
			[u + half - 1.25, v + beam - 0.65], [u + half - 3.4, v + beam], [u - half + 0.85, v + beam], [u - half, v + beam - 0.85]])
	var keel := PackedVector2Array()
	for p in hull:
		keel.append(p.lerp(_w(u, v), 0.1))
	_frustum(keel, SO_WATER - 0.48, hull, SO_WATER + 0.29, Color("#432f29"))
	_prism(hull, SO_WATER + 0.29, deck - 0.17, paint, Color.TRANSPARENT)
	_prism(hull, deck - 0.17, deck, SO_RUBBER, top)
	_collide_span(hull, SO_WATER - 0.55, deck + 0.16)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var x := u + lerpf(-half + 2.6, half - 4.2, i / 3.0)
			var z := v + s * (beam + 0.1)
			_so_ring(Vector2(x, z), deck - 0.55, 0.43, 0.23, SO_RUBBER)
			_beam(_so3(Vector2(x, z), deck - 0.18), _so3(Vector2(x, z - s * 0.32), deck + 0.06), 0.09, SO_RUST)
		for x: float in [u - half + 2.5, u + half - 2.5]:
			_lbox(x, v + s * (beam - 0.4), 0.29, 0.16, deck, deck + 0.26, SO_IRON, M_STONE, SO_RUST)


func _so_barge(u: float, cargo: bool) -> void:
	var v := -3.1
	var deck := SO_WATER + 1.18
	_so_hull(u, v, 17, 3.5, 1.75, deck, SO_GREEN, SO_DECK)
	var bow := _lpoly([[u + 12.6, v - 3.32], [u + 14.9, v - 2.86], [u + 16.75, v - 1.55],
			[u + 16.75, v + 1.55], [u + 14.9, v + 2.86], [u + 12.6, v + 3.32]])
	_prism(bow, deck, deck + 0.19, SO_RUST, SO_GREEN)
	_so_cabin(u - 10.9, v, deck, 3.75, 2.3, 2.12, false)
	# Dark coaming around a long recessed hold, steel hatch covers or a strapped timber load.
	_lbox(u + 2.5, v, 8.25, 2.32, deck, deck + 0.28, SO_RUST, M_STONE, Color("#424e51"))
	for i in 3:
		var x := u - 2.75 + 5.25 * i
		if cargo and i < 2:
			for j in 5:
				var col := SO_WOOD.lightened(0.06 * ((j + i) % 3))
				_lbox(x, v + (j - 2) * 0.8, 2.48, 0.37, deck + 0.28, deck + 1.02, SO_WOOD.darkened(0.3), M_STONE, col)
			for offset: float in [-1.5, 1.5]:
				_lbox(x + offset, v, 0.09, 2.02, deck + 0.28, deck + 1.08, SO_IRON)
		else:
			_lbox(x, v, 2.51, 2.06, deck + 0.28, deck + 0.54, SO_IRON, M_STONE, Color("#657f83"))
			for j in 4:
				_lbox(x + (j - 1.5) * 1.18, v, 0.08, 1.92, deck + 0.54, deck + 0.64, SO_DECK)
	# A windlass and chain on the foredeck.
	_lbox(u + 14.4, v, 0.72, 0.84, deck + 0.19, deck + 0.42, SO_IRON)
	_prism(_circle(_w(u + 14.4, v), 0.54, 8), deck + 0.42, deck + 0.93, SO_RUST, Color("#d58b42"))
	_lbox(u + 15.86, v, 0.83, 0.1, deck + 0.19, deck + 0.31, SO_IRON)


## The blue glass uses the bar barges' warm pavilion mode at night. White uprights
## break the ribbon of windows into separate panes from either side of the river.
func _so_cabin(u: float, v: float, base: float, hu: float, hv: float, h: float, tug: bool) -> void:
	var y := base + h
	_lbox(u, v, hu, hv, base, y, SO_WHITE)
	for side: float in [-1.0, 1.0]:
		var n := 3 if tug else 5
		var bay := (2.0 * hu - 0.52) / n
		for i in n:
			_lbox(u - hu + 0.26 + bay * (i + 0.5), v + side * hv, bay * 0.41, 0.07,
					y - 1.22, y - 0.24, Color("#526974"), M_PAVILION)
		for i in 3:
			_lbox(u + side * hu, v + (i - 1) * hv * 0.6, 0.07, hv * 0.26,
					y - 1.22, y - 0.24, Color("#455966"), M_PAVILION)
	_lbox(u, v, hu + 0.24, hv + 0.24, y, y + 0.18, SO_IRON, M_STONE, SO_WHITE)
	_lbox(u - 0.56, v, hu * 0.66, hv * 0.9, y + 0.18, y + 0.29, SO_RED, M_STONE, Color("#b84634"))
	_lbox(u + hu * 0.68, v, 0.42, 0.65, y + 0.18, y + 0.44, SO_IRON, M_STONE, SO_DECK)


func _so_tug(u: float) -> void:
	var v := -10.28
	var deck := SO_WATER + 1.35
	_so_hull(u, v, 11, 3, 0.65, deck, Color("#812e28"), Color("#ab4735"))
	_lbox(u, v, 4.7, 2.16, deck, deck + 1.28, SO_WHITE, M_STONE, SO_RED)
	_so_cabin(u + 2.1, v, deck + 1.28, 2.36, 1.96, 2.42, true)
	# A fat striped exhaust stack, a towing bitt aft and a taller mast on the wheelhouse.
	var stack := _circle(_w(u - 2.45, v), 0.83, 9)
	_prism(stack, deck + 1.28, deck + 3.22, SO_RED, Color.TRANSPARENT)
	_prism(stack, deck + 3.22, deck + 3.58, SO_WHITE, Color.TRANSPARENT)
	_prism(stack, deck + 3.58, deck + 4.26, SO_IRON, SO_RUBBER)
	_lbox(u - 7.6, v, 0.39, 0.42, deck, deck + 1.02, SO_IRON)
	_lbox(u - 7.6, v, 0.28, 1.1, deck + 1.02, deck + 1.25, SO_RUST)
	_lbox(u + 2.0, v, 0.1, 0.1, deck + 3.99, deck + 5.64, SO_IRON)
	_lbox(u + 2.0, v, 0.14, 0.95, deck + 5.64, deck + 5.84, SO_WHITE)
	for side: float in [-1.0, 1.0]:
		var z := v + 2.54 * side
		var prev := Vector3.ZERO
		for i in 13:
			var t := i / 12.0
			var x := u + lerpf(-9.35, 7.55, t)
			var y := deck + 3.17 - 3.4 * t * (1.0 - t)
			var at := _so3(Vector2(x, z), y)
			if i == 0 or i == 12:
				_lbox(x, z, 0.085, 0.085, deck, y + 0.08, SO_IRON)
			else:
				_prism(_rect(x, z, 0.105, 0.105), y - 0.22, y, Color("#ffbc60"), Color("#ffdf94"), M_LAMP, M_LAMP)
			if i > 0:
				_beam(prev, at, 0.065, SO_IRON, false)
			prev = at


func _so_pontoon(u: float, v: float) -> void:
	var y := SO_WATER + 0.72
	var hull := _rect(u, v, 5.3, 1.16)
	_prism(hull, SO_WATER - 0.32, y, SO_GREEN, Color("#4a8061"))
	_collide_span(hull, SO_WATER - 0.4, y)
	for x: float in [u - 4.8, u - 1.6, u + 1.6, u + 4.8]:
		_lbox(x, v, 0.12, 1.12, y, y + 0.13, SO_GREEN)
	for x: float in [u - 4.0, u + 4.0]:
		_beam(_so3(Vector2(x, v - 1.0), y), _so3(Vector2(x + 0.8, 0.35), SO_WATER + 1.17), 0.1, SO_RUST)


## Short steel gangways with timber treads, handrails and three stanchions on each side.
func _so_gangway(u: float, v: float) -> void:
	var p := _so3(Vector2(u, 0.03), SO_WATER + 1.25)
	var q := _so3(Vector2(u, v), SO_LOW + 0.16)
	var across := Vector3(_a.x, 0, _a.y) * 0.73
	var nrm := (q - p).cross(across).normalized()
	_quad(p - across, p + across, q + across, q - across, nrm * signf(nrm.y), SO_WOOD)
	for side: float in [-1.0, 1.0]:
		var a := p + across * side
		var b := q + across * side
		_beam(a, b, 0.19, SO_IRON)
		_beam(a + Vector3.UP, b + Vector3.UP, 0.09, SO_IRON)
		for t: float in [0.0, 0.5, 1.0]:
			var post := a.lerp(b, t)
			_beam(post, post + Vector3.UP, 0.09, SO_IRON)
	for i in range(1, 10):
		var r := p.lerp(q, i / 10.0)
		_beam(r - across, r + across, 0.08, Color("#d0a371"))


func _so_dinghy() -> void:
	var y := SO_WATER + 0.24
	var outline := _lpoly([[101, 1.7], [106, 1.63], [107.8, 2.6], [106, 3.57], [101, 3.5]])
	_prism(outline, SO_WATER - 0.35, y, SO_IRON, Color("#626d71"))
	_collide_span(outline, SO_WATER - 0.4, y + 0.48)
	var inside := PackedVector2Array()
	for point in outline:
		inside.append(point.lerp(_w(104, 2.6), 0.22))
	for i in outline.size():
		var j := (i + 1) % outline.size()
		_wall(outline[i], outline[j], y, y + 0.48, _out(outline, outline[i], outline[j]), Color("#929b9e"))
		_wall(inside[i], inside[j], y, y + 0.48, -_out(inside, inside[i], inside[j]), Color("#778085"))
		_cap_piece(PackedVector2Array([outline[i], outline[j], inside[j], inside[i]]), y + 0.48, SO_DECK)
	for u: float in [102.1, 104.3, 105.8]:
		_lbox(u, 2.6, 0.21, 0.74, y + 0.24, y + 0.34, SO_WOOD)
	_lbox(100.7, 2.6, 0.36, 0.31, y, y + 0.76, SO_IRON)
	var raft := _rect(114.0, 2.64, 4.68, 1.76)
	_prism(raft, SO_WATER - 0.25, y, SO_GREEN, SO_IRON)
	_collide_span(raft, SO_WATER - 0.35, y + 0.15)
	for i in 13:
		_lbox(109.68 + 0.72 * i, 2.64, 0.33, 1.75, y, y + 0.15, SO_WOOD, M_STONE, SO_WOOD.lightened(0.05 * (i % 3)))
	_beam(_so3(Vector2(107.8, 2.6), y + 0.42), _so3(Vector2(109.5, 3.8), y + 0.16), 0.09, SO_RUST)
	_beam(_so3(Vector2(117.7, 4.3), y + 0.16), _so3(Vector2(109.5, 7.42), SO_LOW + 0.5), 0.09, SO_RUST)
