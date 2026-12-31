extends "res://scripts/landmarks/shared.gd"
## Three surveyed street fronts. All geometry goes into the landmark's shared building surface.

const TT_FRONT_KIT := preload("res://scripts/front_kit.gd")
const TT_GROUND := preload("res://scripts/ground_kit.gd")
const TT_CHAINS := preload("res://scripts/chain_catalogue.gd")
const TT_STONE := Color("#8f8a82")
const TT_METAL := Color("#3f4441")
const TT_CORNICE := Color("#4c443e")
const TT_IRON := Color("#222323")
const TT_WHITE := Color("#e6e2dc")
const TT_SHOP_FRAME := Color("#3b3f45")
const TT_SHOP_BASE := Color("#6b6664")
const TT_SAGE := Color("#9da07e")
const TT_PODIUM := Color("#b8aca2")
const TT_43_EAST := Vector2(-104.6, -278.0)
const TT_43_WEST := Vector2(-124.4, -275.0)
const TT_43_AXES := [1.5, 3.55, 5.6, 7.6, 9.65, 11.7, 13.75, 15.8, 17.85]

# The part is loaded on the main thread. The sector builders reuse the catalogue and the mark.
static var _tt_midl_green := Color(TT_CHAINS.fascia("midl"), 1.0)


func _tt_pavement(span: Vector2, v := 0.5) -> Array[float]:
	var samples: Array[float] = []
	for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
		var p := _w(u, v)
		samples.append(map.terrain_height(p.x, p.y))
	return samples


## Keep the same ground-row sample line and record the actual apertures for both checks.
func _tt_record(site: Dictionary, span: Vector2, kind: String, samples: Array[float],
		sill: float, head: float, clear_head: float, first: float) -> void:
	fp_openings.append({"site": site["key"], "u": span, "kind": kind, "samples": samples,
		"threshold": samples.max(), "sill": sill, "head": head, "clear_head": clear_head,
		"first": first, "face": PackedVector2Array([_o, _w(_front_w, 0.0)]), "auto": true})


func _tt_address(u: float, y: float, address: String) -> void:
	kit_face(0.071)
	_kquad(u - 0.23, u + 0.23, y - 0.16, y + 0.16, 0.071, Color("#153d78"))
	kit_letters(address, u, y - 0.09, 0.18, Color.WHITE)
	kit_face(0)


## Flat-headed recess with a real jamb, floor and ceiling. Joinery can stand at any depth.
func _tt_reveal(span: Vector2, sill: float, head: float, depth: float, color: Color, rise := 0.0) -> void:
	var a := _w(span.x, 0)
	var b := _w(span.y, 0)
	var c := _w(span.x, -depth)
	var d := _w(span.y, -depth)
	var along := Vector3(_a.x, 0, _a.y)
	var up := Vector3(_b.x * rise, depth, _b.y * rise).normalized()
	_quad(_tt_point(c, sill + rise), _tt_point(a, sill), _tt_point(a, head), _tt_point(c, head + rise), along, color)
	_quad(_tt_point(b, sill), _tt_point(d, sill + rise), _tt_point(d, head + rise), _tt_point(b, head), -along, color.darkened(0.15))
	_quad(_tt_point(a, sill), _tt_point(b, sill), _tt_point(d, sill + rise), _tt_point(c, sill + rise), up, color)
	_quad(_tt_point(a, head), _tt_point(b, head), _tt_point(d, head + rise), _tt_point(c, head + rise), -up, color.darkened(0.18))


## Fill the wall between cuts. The plinth can rake through the piers without crossing a window.
func _tt_infill(u0: float, u1: float, low: float, high: float, trims: Vector2,
		stone: Color, plinth: Color) -> void:
	if high <= low or u1 - u0 < 0.001:
		return
	var plinth_top := trims.clamp(Vector2.ONE * low, Vector2.ONE * high)
	kit_wall_profile(u0, u1, Vector2.ONE * low, plinth_top, plinth)
	kit_wall_profile(u0, u1, plinth_top, Vector2.ONE * high, stone)


func _tt_shared_edge(a: Vector2, b: Vector2, ring: PackedVector2Array) -> bool:
	for i in ring.size():
		var c := ring[i]
		var d := ring[(i + 1) % ring.size()]
		if (a.is_equal_approx(c) and b.is_equal_approx(d)) or (a.is_equal_approx(d) and b.is_equal_approx(c)):
			return true
	return false


## Tamka 43 keeps _mf_site's measured volumes and collision. Each volume draws its exposed walls.
func _build_tamka_institute(site: Dictionary) -> void:
	_mf_site(site, site["look"], _tt43_volume.bind(site))


func _tt43_volume(ring: PackedVector2Array, g: float, _foot: float, top: float, look: Dictionary,
		_roof: Dictionary, site: Dictionary) -> void:
	var stone_front := _mf_outline(site["parts"][0], look)
	var tower := _mf_outline(site["parts"][1], look)
	var stone_south := _mf_outline(site["parts"][2], look)
	var bottom := g - 0.28
	kit_front(TT_43_EAST, TT_43_WEST)
	var datum: float = _tt_pavement(Vector2.ONE * _front_w)[0]
	var cornice := datum + 11.8
	if top - g > 20.0:
		_tt43_glass(tower, stone_front, stone_south, bottom, cornice, top)
		return
	var street_range := _tt_shared_edge(TT_43_EAST, TT_43_WEST, ring)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if _tt_shared_edge(a, b, tower):
			continue
		var width := kit_front_out(a, b, _out(ring, a, b))
		if street_range and _b.y < -0.9:
			_tt43_front(site, width, bottom, datum)
		else:
			kit_wall(0, width, bottom, cornice, TT_STONE, 0.0)
			_tt43_courses(width, datum, 0.0, width)
			if street_range and _b.x > 0.8:
				# The narrow blind return carries the stacked institute name.
				var lines := ["INSTYTUT", "FRYDERYKA", "CHOPINA"]
				for line in lines.size():
					kit_letters(lines[line], width * 0.5, datum + 4.75 - 0.38 * line, 0.28, TT_METAL)
			elif not street_range and width > 2.0 and _b.x > 0.7:
				for level: float in [datum + 0.8, datum + 4.05, datum + 8.25]:
					kit_casement(width * 0.5, level, 1.45, 0.47, TT_METAL, PAL_GLASS_DARK, Bars.TEE, true)
		for y: float in [datum + 3.4, datum + 6.9]:
			kit_cornice(0, width, y, TT_STONE.darkened(0.16), 0.4, 0.18)
	# Use a mitred moulding so the band follows the corner onto the square.
	kit_moulded_cornice_ring(ring, datum + 11.0, 0.8, 0.6, TT_STONE.darkened(0.19), TT_CORNICE, TT_CORNICE, 0.01)
	_cap(ring, cornice, TT_CORNICE)


func _tt43_front(site: Dictionary, width: float, bottom: float, datum: float) -> void:
	var top := datum + 3.4
	var plinth := Vector2(_tt_pavement(Vector2.ZERO)[0] + 1.9, datum + 0.9)
	var last := 0.0
	for u: float in TT_43_AXES:
		var entry := u == 9.65
		var recess := u == 17.85
		var half := 0.9 if entry else (0.6 if recess else 0.525)
		var span := Vector2(u - half, u + half)
		var samples := _tt_pavement(span)
		var threshold: float = samples.max()
		var sill := maxf(datum + 0.8, threshold + 0.16)
		var head := datum + 2.5
		if entry or recess:
			sill = threshold + (0.29 if entry else 0.0)
			head = sill + (2.38 if entry else 2.3)
		var pier_trim := Vector2(lerpf(plinth.x, plinth.y, last / width), lerpf(plinth.x, plinth.y, span.x / width))
		var bay_trim := Vector2(pier_trim.y, lerpf(plinth.x, plinth.y, span.y / width))
		_tt_infill(last, span.x, bottom, top, pier_trim, TT_STONE, TT_STONE.darkened(0.12))
		_tt_infill(span.x, span.y, bottom, sill, bay_trim, TT_STONE, TT_STONE.darkened(0.12))
		_tt_infill(span.x, span.y, head, top, bay_trim, TT_STONE, TT_STONE.darkened(0.12))
		_tt43_courses(width, datum, last, span.x)
		kit_bands(span.x, span.y, head + 0.09, top - 0.06, 0.33, TT_STONE, true)
		if entry or recess:
			var rise := 0.0
			var door := {"kind": "door", "lit": true}
			if recess:
				rise = maxf(0.0, float(_tt_pavement(span, -0.89).max()) - sill)
				_tt_reveal(span, sill, head, 0.59, TT_CORNICE, rise)
				kit_face(-0.59)
				door = {"kind": "door", "leaf": Color("#302b29")}
			var clear_head := kit_recessed_opening(span, sill + rise, head + rise, TT_STONE, TT_METAL, door)
			if entry:
				_kquad(u - 0.027, u + 0.027, sill + 0.05, head - 0.05, -0.22, TT_METAL)
				kit_stair_flight(_w(u, 0.73), _w(u, 0.0), threshold, sill, span.y - span.x, 2,
						TT_STONE.lightened(0.32), StairSide.CLOSED, StairSide.CLOSED, 0.95, Color.TRANSPARENT, bottom)
			else:
				_tt_tread(span, bottom, sill, TT_STONE.darkened(0.13))
			kit_face(0)
			_tt_record(site, span, "door", samples, sill + rise, head, clear_head, top)
		else:
			kit_recessed_opening(span, sill, head, TT_STONE, TT_METAL, {"kind": "window", "transom": true})
			_kquad(u - 0.026, u + 0.026, sill + 0.07, head - 0.07, -0.228, TT_METAL)
			for joint in range(-2, 3):
				_kdiag(u + joint * 0.22, head + 0.045, u + joint * 0.35, head + 0.24,
						0.016, 0.031, TT_STONE.darkened(0.34))
		last = span.y
	_tt_infill(last, width, bottom, top, Vector2(lerpf(plinth.x, plinth.y, last / width), plinth.y),
			TT_STONE, TT_STONE.darkened(0.12))
	_tt43_courses(width, datum, last, width)
	kit_wall(0, width, top, datum + 11.0, TT_STONE, 0.0)
	var joint := TT_STONE.darkened(0.22)
	for y: float in [6.56, 7.91, 10.23]:
		_kquad(0.015, width - 0.015, datum + y, datum + y + 0.023, 0.035, joint)
	for i in range(1, TT_43_AXES.size()):
		var u := (float(TT_43_AXES[i - 1]) + float(TT_43_AXES[i])) * 0.5
		for course: Vector2 in [Vector2(3.84, 6.56), Vector2(6.583, 6.88),
				Vector2(7.34, 7.91), Vector2(7.933, 10.23), Vector2(10.253, 10.97)]:
			_kquad(u - 0.012, u + 0.012, datum + course.x, datum + course.y, 0.035, joint)
	for u: float in TT_43_AXES:
		kit_casement(u, datum + 4.05, 2.0, 0.55, TT_METAL, PAL_GLASS_DARK, Bars.TEE, true, TT_STONE.lightened(0.19))
		kit_casement(u, datum + 8.25, 1.5, 0.55, TT_METAL, PAL_GLASS_DARK, Bars.TEE)
	for pair: Vector3 in [Vector3(3.55, 5.6, 8.25), Vector3(13.75, 15.8, 8.25), Vector3(7.6, 9.65, 4.05)]:
		kit_balcony_run(pair.x - 0.57, pair.y + 0.57, datum + pair.z, Rail.IRON, TT_IRON, TT_STONE, 0.84)
		kit_corbel_run([pair.x - 0.35, pair.y + 0.35], datum + pair.z - 0.18, 0.72, TT_CORNICE)
	var title := "INSTYTUT FRYDERYKA CHOPINA"
	var letter_height := 0.38
	kit_letters(title, 18.6 - PixelFont.width(title) * letter_height / 14.0, datum + 2.83,
			letter_height, TT_CORNICE)
	_tt_address(0.4, _tt_pavement(Vector2.ONE * 0.4)[0] + 2.05, "43")


func _tt43_courses(width: float, datum: float, left: float, right: float) -> void:
	if right - left < 0.03:
		return
	kit_bands(maxf(left, 0.012), minf(right, width - 0.012), datum + 0.34,
			datum + 2.76, 0.32, TT_STONE, true)


func _tt43_glass(tower: PackedVector2Array, north: PackedVector2Array, south: PackedVector2Array,
		bottom: float, cornice: float, top: float) -> void:
	var roof := PackedVector2Array()
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var out := _out(tower, a, b)
		var width := kit_front_out(a, b, out)
		roof.append(a)
		if _tt_shared_edge(a, b, north):
			# The sawtooth closes the north wall. Its folded edge is also the roof edge.
			var folds := _tt43_blades(width, cornice, top)
			if a.distance_to(folds[0]) > 0.01:
				folds.reverse()
			roof.append_array(folds.slice(1, -1))
		elif _tt_shared_edge(a, b, south):
			_mode = M_GLASS
			kit_wall(0, width, cornice, top, Color("#5f8fb0"), 0.0)
			_mode = M_STONE
		elif out.x > 0.68:
			_mode = M_GLASS
			kit_wall(0, width, bottom, top, Color("#5f8fb0"), 0.0)
			_mode = M_STONE
			kit_joints(0, width, bottom, top, 1.55, 1.6, Color("#5f8fb0"))
			if width > 5.0:
				_kquad(width * 0.74, width * 0.9, bottom, top, 0.066, Color("#2b4046"))
				_kquad(width * 0.14, width * 0.72, cornice + 0.25, top - 2.05, 0.065, Color("#edece3"))
				for leaf in 3:
					var x := width * (0.27 + leaf * 0.12)
					var y := lerpf(cornice, top, 0.47 + leaf * 0.095)
					_tt_paint([Vector2(x - 0.38, y - 1.4), Vector2(x - 0.55, y + 0.5),
							Vector2(x + 0.45, y + 1.75), Vector2(x + 0.72, y - 0.15)],
							Vector2.ZERO, Vector2.ONE, 0.092 + 0.026 * leaf, Color("#5d8cba").lightened(leaf * 0.09))
		else:
			kit_wall(0, width, bottom, top, Color("#656b6c"), 0.0)
	_cap(roof, top, Color("#45484a"))


func _tt43_blades(width: float, low: float, top: float) -> PackedVector2Array:
	var ring := PackedVector2Array([_w(0, 0)])
	var pitch := width / 10.0
	for i in 10:
		var left := i * pitch
		var right := left + pitch - 0.19
		var start := _w(left, 0)
		var end := _w(right, -0.35)
		var next := _w((i + 1) * pitch, 0)
		ring.append(end)
		ring.append(next)
		var glass_normal := (end - start).normalized().orthogonal()
		var slot_normal := (next - end).normalized().orthogonal()
		_mode = M_GLASS
		_wall(start, end, low, top, -glass_normal, Color("#9cc3c8").darkened(0.025 * (i % 3)))
		_mode = M_STONE
		_wall(end, next, low, top, -slot_normal, Color("#2b4046"))
		_cap(kit_ccw(PackedVector2Array([start, end, next])), low, TT_CORNICE)
		glass_normal = -glass_normal
		var y := low + 1.6
		while y < top - 0.1:
			_wall(start + glass_normal * 0.026, end + glass_normal * 0.026, y, y + 0.026,
					glass_normal, Color("#638a92"))
			y += 1.6
	return ring


## A short level tread closes the downhill side of a pavement opening.
func _tt_tread(span: Vector2, bottom: float, sill: float, color: Color) -> void:
	var a := _w(span.x, 0)
	var b := _w(span.y, 0)
	var c := _w(span.x, 0.5)
	var d := _w(span.y, 0.5)
	_quad(_tt_point(a, sill), _tt_point(b, sill), _tt_point(d, sill), _tt_point(c, sill), Vector3.UP, color)
	_wall(c, d, bottom, sill, _b, color)
	_wall(a, c, bottom, sill, -_a, color)
	_wall(d, b, bottom, sill, _a, color)


## The lower podium and back wall stop at the real slab. At the street, only the columns
## cross the open 5.5 m bay between the podium's cap and the slab's soffit.
func _build_tamka_slab(site: Dictionary) -> void:
	var front := _mf_outline(site["parts"][0], site["look"])
	var rear := _mf_outline(site["parts"][1], site["look"])
	var east := Vector2(-185.2, -269.1)
	var west := Vector2(-195.1, -268.1)
	var recess_east := Vector2(-184.744, -263.628)
	var recess_west := Vector2(-194.624, -262.569)
	kit_front(east, west)
	var width := _front_w
	_g = minf(_ground_under(front), _ground_under(rear))
	var levels := _tt_pavement(Vector2(0, width))
	var foot := _g - 0.27
	var podium := float(levels.max()) + 4.2
	var soffit := _g + 7.6
	var top := _g + float(site["parts"][1]["h"])
	_tt47_gates(site, width, foot, podium)
	for i in front.size():
		var a := front[i]
		var b := front[(i + 1) % front.size()]
		if _tt_shared_edge(a, b, rear) or _out(front, a, b).y < -0.85:
			continue
		_wall(a, b, foot, podium, _out(front, a, b), TT_PODIUM)
	_cap(front, podium, TT_PODIUM.darkened(0.12))
	_collide_low(front, podium - _g)

	# Back and sides of the exposed ground bay, drawn up to the underside of the slab.
	for i in rear.size():
		var a := rear[i]
		var b := rear[(i + 1) % rear.size()]
		var out := _out(rear, a, b)
		var w := kit_front_out(a, b, out)
		var inside_bay := _tt_shared_edge(a, b, front)
		kit_wall(0, w, podium if inside_bay else foot, soffit,
				TT_PODIUM.darkened(0.4) if inside_bay else TT_SAGE, 0.0)
		if inside_bay:
			var sill := podium + 0.27
			var centre := w * 0.62
			var courses: Array[float] = []
			for course in 9:
				courses.append(sill + course * 2.1 / 8.0)
			kit_curtain_grid(centre - 1.05, centre + 1.05, courses, 8, Color("#294238"),
					Color("#374e45"), [], M_PAVILION, 0.029, 0.027)
	_collide(rear)

	var out_front := Vector2(-(west - east).normalized().y, (west - east).normalized().x)
	var slab := kit_ccw(PackedVector2Array([east + out_front * 1.1, west + out_front * 1.1,
			Vector2(-194.8, -264.4), recess_west, Vector2(-193.3, -248.8),
			Vector2(-190.7, -249.0), Vector2(-183.6, -249.6), Vector2(-183.7, -251.4),
			Vector2(-184.1, -255.9), recess_east]))
	_soffit(slab, soffit, TT_PODIUM.darkened(0.29))
	_cap(slab, top, Color("#484943"))
	kit_ledge_ring(slab, top - 0.09, 0.09, Color("#484943"), 0.065)
	kit_night("flats_warm")
	for i in slab.size():
		var a := slab[i]
		var b := slab[(i + 1) % slab.size()]
		var out := _out(slab, a, b)
		var w := kit_front_out(a, b, out)
		if out.dot(out_front) > 0.94:
			_tt47_mural(w, soffit, top)
		else:
			kit_wall(0, w, soffit, top, TT_SAGE, 0.0)
			if out.x < -0.9 and w > 12.0:
				_tt47_west_flats(w, soffit)
	# The narrow east return is visible past 45B. Follow its street-end edge.
	var east_width := kit_front_out(east + out_front * 1.1, recess_east, Vector2.RIGHT)
	for level in 7:
		kit_casement(east_width - 0.58, soffit + 0.77 + level * 3.0, 1.05, 0.38, TT_METAL, PAL_GLASS_DARK, Bars.NONE, true)
	kit_front(east, west)
	for u: float in [0.4, 4.6, 9.2]:
		var column := _rect(u, -0.23, 0.275, 0.275)
		_prism(column, podium, soffit, TT_PODIUM.lightened(0.16), Color.TRANSPARENT, M_STONE)
		_collide_span(column, podium, soffit)
	kit_face(-0.09)
	kit_railing(6.82, width - 0.08, podium, podium + 0.97, TT_IRON, 0.18, 0.055)
	kit_face(0)


func _tt47_gates(site: Dictionary, width: float, foot: float, podium: float) -> void:
	var last := 0.0
	for gate: Vector3 in [Vector3(1.65, 0.5, 2.30), Vector3(3.15, 1.7, 3.025), Vector3(4.65, 0.5, 2.30)]:
		var span := Vector2(gate.x - gate.y * 0.5, gate.x + gate.y * 0.5)
		var samples := _tt_pavement(span)
		var sill: float = samples.max()
		var head := sill + gate.z
		kit_wall(last, span.x, foot, podium, TT_PODIUM, 0.0)
		kit_wall(span.x, span.y, foot, sill, TT_PODIUM, 0.0)
		kit_wall(span.x, span.y, head, podium, TT_PODIUM, 0.0)
		_tt_reveal(span, sill, head, 3.85, TT_PODIUM.darkened(0.58))
		_kquad(span.x, span.y, sill, head, -3.85, Color("#282322"))
		kit_face(-0.17)
		kit_railing(span.x + 0.02, span.y - 0.02, sill, head, TT_IRON, 0.14, 0.06)
		kit_face(0)
		_tt_tread(span, foot, sill, TT_PODIUM.darkened(0.32))
		_tt_record(site, span, "gate", samples, sill, head, head, podium)
		last = span.y
	kit_wall(last, width, foot, podium, TT_PODIUM, 0.0)
	_tt_address(0.7, _tt_pavement(Vector2.ONE * 0.7)[0] + 2.05, "47A")


func _tt47_west_flats(width: float, soffit: float) -> void:
	var origin := _o
	var along := _a
	var out := _b
	var pale := Color("#c4c5b6")
	for level in 7:
		var y := soffit + 0.42 + level * 3.0
		for share: float in [0.30, 0.75]:
			var u := width * share + (0.52 if level % 2 == 0 else -0.52)
			kit_front(origin, origin + along * width)
			kit_flat(5.6)
			kit_casement(u, y + 0.1, 1.73, 1.36, TT_METAL, PAL_GLASS_DARK, Bars.THIRDS, true)
			kit_canopy(u, y - 0.17, 1.04, 0.91, pale, TT_SAGE, true, false)
			_kquad(u - 1.04, u + 1.04, y - 0.07, y + 0.87, 0.91, pale)
			for side: float in [-1, 1]:
				var p := origin + along * (u + side * 1.04)
				kit_front_out(p, p + out * 0.91, along * side)
				kit_railing(0, 0.91, y - 0.07, y + 0.87, TT_IRON, 0.19, 0.055)
	kit_front(origin, origin + along * width)


## Flat paint in the facade plane. Small gaps in depth distinguish overlapping silhouettes.
func _tt_paint(points: Array, origin: Vector2, size: Vector2, v: float, color: Color, mode := M_STONE) -> void:
	var poly := PackedVector2Array()
	for point: Vector2 in points:
		poly.append(origin + point * size)
	var triangles := Geometry2D.triangulate_polygon(poly)
	for i in range(0, triangles.size(), 3):
		var a := poly[triangles[i]]
		var b := poly[triangles[i + 1]]
		var c := poly[triangles[i + 2]]
		_ktri(a.x, a.y, b.x, b.y, c.x, c.y, v, color, mode)


func _tt_oval(centre: Vector2, radius: Vector2, count: int) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for i in count:
		points.append(centre + Vector2.from_angle(TAU * i / count) * radius)
	return points


## An original pigeon and piano, painted as broad polygons (under 260 triangles including the field).
func _tt47_mural(width: float, low: float, high: float) -> void:
	var height := high - low
	var size := Vector2(width, height)
	var origin := Vector2(0, low)
	var ink := Color("#201a1a")
	var brown := Color("#6f4534")
	var fade := low + height * 0.33
	var bottom_left := _tt_point(_w(0, 0), low)
	var bottom_right := _tt_point(_w(width, 0), low)
	var c := _tt_point(_w(width, 0), fade)
	var d := _tt_point(_w(0, 0), fade)
	var out := Vector3(_b.x, 0, _b.y)
	var normals: Array[Vector3] = [out, out, out]
	var uv: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	# The driver behind the car sees only this lowest third, so it stays warm instead of fading to black.
	var ember := Color("#a4623f")
	_tri_smooth([bottom_left, bottom_right, c], normals, out, ember, uv, height, PackedColorArray([ember, ember, brown]))
	_tri_smooth([bottom_left, c, d], normals, out, ember, uv, height, PackedColorArray([ember, brown, brown]))
	kit_wall(0, width, fade, high, brown, 0.0)

	_tt_paint(_tt_oval(Vector2(0.70, 0.70), Vector2(0.245, 0.111), 20),
			origin, size, 0.024, Color("#e7833f"))
	# White keys follow the arc as individual trapezoids, with black keys in groups of two and three.
	var keys: Array[Vector2] = []
	for i in 17:
		var t := i / 16.0
		keys.append(Vector2(lerpf(0.042, 0.944, t), 0.07 + 0.10 * sin(PI * t) + 0.045 * t))
	for i in 16:
		var a := keys[i]
		var b := keys[i + 1]
		var rise := Vector2(-0.042 + 0.072 * i / 15.0, 0.105)
		_tt_paint([a, b, b + rise, a + rise], origin, size, 0.026, ink)
		var left := a.lerp(b, 0.07) + Vector2.DOWN * 0.005
		var right := a.lerp(b, 0.93) + Vector2.DOWN * 0.005
		_tt_paint([left, right, right + rise * 0.85, left + rise * 0.85],
				origin, size, 0.052, Color("#f0dec4").darkened(0.05 * (i % 2)))
		if i % 7 in [0, 1, 3, 4, 5]:
			var key := a.lerp(b, 0.89) + rise * 0.34
			var half := Vector2((b.x - a.x) * 0.21, 0)
			_tt_paint([key - half, key + half, key + half + rise * 0.58, key - half + rise * 0.58],
					origin, size, 0.078, ink)
	# Far wing, then silhouette, near wing, neck and the facial marks.
	_tt_paint([Vector2(0.49,0.52), Vector2(0.35,0.67), Vector2(0.07,0.83), Vector2(0.12,0.73),
			Vector2(0.19,0.66), Vector2(0.16,0.67), Vector2(0.28,0.56), Vector2(0.38,0.49)],
			origin, size, 0.053, Color("#8c8d91"))
	_tt_paint([Vector2(0.14,0.41), Vector2(0.31,0.49), Vector2(0.45,0.56), Vector2(0.57,0.58),
			Vector2(0.62,0.64), Vector2(0.65,0.706), Vector2(0.72,0.735), Vector2(0.79,0.724),
			Vector2(0.828,0.699), Vector2(0.819,0.668), Vector2(0.766,0.648), Vector2(0.762,0.57),
			Vector2(0.69,0.51), Vector2(0.56,0.475), Vector2(0.38,0.457), Vector2(0.20,0.385)],
			origin, size, 0.080, Color("#d6d4cf"))
	_tt_paint([Vector2(0.31,0.49), Vector2(0.20,0.576), Vector2(0.066,0.745), Vector2(0.16,0.725),
			Vector2(0.33,0.644), Vector2(0.48,0.62), Vector2(0.592,0.58), Vector2(0.577,0.529),
			Vector2(0.499,0.487), Vector2(0.36,0.441), Vector2(0.399,0.482), Vector2(0.272,0.444)],
			origin, size, 0.106, Color("#e6e3dc"))
	_tt_paint([Vector2(0.12,0.705), Vector2(0.37,0.59), Vector2(0.552,0.566), Vector2(0.49,0.535),
			Vector2(0.35,0.546), Vector2(0.24,0.601)], origin, size, 0.132, Color("#b1b0b1"))
	_tt_paint([Vector2(0.64,0.62), Vector2(0.677,0.655), Vector2(0.766,0.648), Vector2(0.76,0.587),
			Vector2(0.727,0.558), Vector2(0.677,0.577)], origin, size, 0.132, Color("#9ca9a7"))
	_tt_paint([Vector2(0.811,0.695), Vector2(0.893,0.677), Vector2(0.816,0.665)],
			origin, size, 0.108, Color("#514249"))
	_tt_paint(_tt_oval(Vector2(0.773,0.708), Vector2(0.018,0.008), 8),
			origin, size, 0.155, ink)
	for claw: Vector2 in [Vector2(0.53,0.486), Vector2(0.627,0.493)]:
		_tt_paint([claw, claw + Vector2(0.035,-0.061), claw + Vector2(0.104,-0.086),
				claw + Vector2(0.053,-0.093), claw + Vector2(0.01,-0.078), claw + Vector2(-0.035,-0.018)],
				origin, size, 0.104, Color("#b36d5d"))
	for note: Vector2 in [Vector2(0.52,0.781), Vector2(0.61,0.826), Vector2(0.73,0.839),
			Vector2(0.81,0.881), Vector2(0.902,0.925)]:
		_tt_paint(_tt_oval(note, Vector2(0.027,0.009), 6), origin, size, 0.05, ink)
		_tt_paint([note + Vector2(0.014,0), note + Vector2(0.026,0), note + Vector2(0.026,0.036),
				note + Vector2(0.066,0.025), note + Vector2(0.046,0.042), note + Vector2(0.014,0.048)],
				origin, size, 0.075, ink)


## Craft signs over the pavement for Tamka 45, 45A and 45B. A flat board is edge-on from the car, so each
## shop also hangs out its trade; every sign keeps head room over its own spot on the slope.
func _build_tamka_signs(site: Dictionary) -> void:
	var craft: Dictionary = site["look"]["craft_signs"]
	var ends: Array = craft["along"]
	kit_front(Vector2(ends[0][0], ends[0][1]), Vector2(ends[1][0], ends[1][1]))
	var kit := TT_GROUND.on(self)
	for sign: Array in craft["signs"]:
		var u: float = sign[0]
		var ground: float = _tt_pavement(Vector2.ONE * u, 0.6).max()
		kit.kit_shop_blade(u, ground + 3.4, sign[1], "", Color(str(sign[2])), Color(str(sign[3])), true)


## The box's footprint includes its western cantilever. The street floor and the rear shop
## wall use the two lower mapped rings, with separate caps and no wall at their common seam.
func _build_tamka_midl(site: Dictionary) -> void:
	var masses := _mf_masses(site, site["look"])
	var base: PackedVector2Array = masses[0][0]
	var wing: PackedVector2Array = masses[1][0]
	var upper: PackedVector2Array = masses[2][0]
	var upper_height: float = masses[2][2][0][1]
	var tiers := _mf_tiers(upper, upper_height, site["look"])
	var loft: PackedVector2Array = tiers[0][0]
	kit_front(Vector2(-177.0, -287.9), Vector2(-147.2, -290.8))
	var width := _front_w
	var west: float = _tt_pavement(Vector2.ZERO)[0]
	var east: float = _tt_pavement(Vector2.ONE * width)[0]
	_g = minf(_ground_under(base), minf(_ground_under(wing), _ground_under(upper)))
	var foot := _g - 0.29
	var soffit: float = west + masses[0][2][0][1]
	var wing_top: float = maxf(east + masses[1][2][0][1], soffit + 0.10)
	var box_top := west + upper_height
	_tt_midl_street(site, width, foot, soffit, wing_top)
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var out := _out(base, a, b)
		if _tt_midl_front_edge(a, b) or _tt_shared_edge(a, b, wing):
			continue
		_wall(a, b, foot, soffit, out, TT_WHITE)
	for i in wing.size():
		var a := wing[i]
		var b := wing[(i + 1) % wing.size()]
		var out := _out(wing, a, b)
		if _tt_midl_front_edge(a, b):
			continue
		_wall(a, b, soffit if _tt_shared_edge(a, b, base) else foot, wing_top, out, TT_WHITE)
	for exposed: PackedVector2Array in Geometry2D.clip_polygons(base, upper):
		if not Geometry2D.is_polygon_clockwise(exposed):
			_cap(exposed, soffit, Color("#494b4b"))
	# The loft's floor closes the plinth from above and forms the visible cantilever soffit.
	_soffit(upper, soffit, TT_WHITE.darkened(0.24))
	_cap(wing, wing_top, Color("#494b4b"))
	kit_ledge_ring(wing, wing_top - 0.12, 0.12, Color("#575957"), 0.075)
	_cap(loft, box_top, Color("#424545"))
	kit_ledge_ring(loft, box_top - 0.09, 0.09, Color("#4d4d4c"), 0.075)
	for i in loft.size():
		var a := loft[i]
		var b := loft[(i + 1) % loft.size()]
		var out := _out(loft, a, b)
		var w := kit_front_out(a, b, out)
		kit_wall(0, w, soffit, box_top, TT_WHITE, 0.0)
		if out.y > 0.9:
			kit_casement(14.45, soffit + 1.27, 2.2, 0.175, TT_SHOP_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
			# Green channel letters use the chain's catalogue colour on the white render.
			kit_letters(TT_CHAINS.sign("midl"), 4.55, soffit + 2.02, 1.3, _tt_midl_green, M_LAMP)
			_tt_midl_blade(0.31, soffit + 2.85)
		elif out.x < -0.88 and w > 10.0:
			# The square's side is blind too; the name tells drivers coming from there what stands here.
			kit_letters(TT_CHAINS.sign("midl"), w * 0.5, soffit + 2.02, 1.3, _tt_midl_green, M_LAMP)
		elif out.x > 0.88 and w > 10.0:
			kit_casement(6.0, soffit + 1.6, 1.2, 1.8, TT_SHOP_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
	kit_front(Vector2(-177.0, -287.9), Vector2(-147.2, -290.8))
	for plant: Vector3 in [Vector3(3.1, -8.4, 0.68), Vector3(8.5, -12.7, 0.92), Vector3(11.6, -18.5, 0.64)]:
		kit_chimney(plant.x, plant.y, box_top, plant.z, Color("#91908c"), 1.38, Color("#666767"))
	_collide(base)
	_collide(wing)
	_collide_span(upper, soffit, box_top)



func _tt_midl_front_edge(a: Vector2, b: Vector2) -> bool:
	return absf((a - _o).dot(_b)) < 0.09 and absf((b - _o).dot(_b)) < 0.09


func _tt_midl_street(site: Dictionary, width: float, foot: float, soffit: float, wing_top: float) -> void:
	var bays: Array[Vector2] = [Vector2(0.6, 8.7), Vector2(9.0, 14.4), Vector2(14.9, 18.2)]
	var start := 0.0
	for span in bays:
		var samples := _tt_pavement(span)
		# Keep the transom on one line beneath the level soffit. Each sill clears its own pavement.
		var sill: float = samples.max() + 2.3
		var head := soffit - 0.20
		var plinth := Vector2(_tt_pavement(Vector2.ONE * span.x)[0] + 1.9,
				_tt_pavement(Vector2.ONE * span.y)[0] + 1.9)
		_tt_infill(start, span.x, foot, soffit, Vector2(_tt_pavement(Vector2.ONE * start)[0] + 1.9, plinth.x),
				TT_WHITE, TT_SHOP_BASE)
		_tt_infill(span.x, span.y, foot, sill, plinth, TT_WHITE, TT_SHOP_BASE)
		kit_wall(span.x, span.y, head, soffit, TT_WHITE, 0.0)
		_tt_reveal(span, sill, head, 0.24, TT_SHOP_FRAME)
		var panes := ceili((span.y - span.x) / 1.6)
		kit_face(-0.24)
		for pane in panes:
			var left := lerpf(span.x, span.y, float(pane) / panes)
			var right := lerpf(span.x, span.y, float(pane + 1) / panes)
			kit_shop_pane((left + right) * 0.5, sill, head, (right - left) * 0.5,
					TT_SHOP_FRAME, Color("#50646a"), Color("#47696b"))
			_tt_midl_skyline(left + 0.114, right - 0.114, sill + 0.092, pane)
		kit_face(0)
		_tt_record(site, span, "shop", samples, sill, head, head - 0.11, soffit)
		start = span.y
	for slots: Vector2 in [Vector2(3, 7.5), Vector2(9, 14), Vector2(24.6, 27.2)]:
		var sill: float = _tt_pavement(slots).max() + (0.70 if slots.x > 20 else 0.51)
		kit_casement((slots.x + slots.y) * 0.5, sill, 0.58, (slots.y - slots.x) * 0.5,
				TT_SHOP_FRAME, Color("#252b2d"), Bars.THIRDS, false, Color.TRANSPARENT, false)
	var service := Vector2(27.9, 29.1)
	var samples := _tt_pavement(service)
	var grade: float = samples.max()
	var service_sill := maxf(grade, float(_tt_pavement(service, -0.32).max()) - 0.1)
	var door_top := service_sill + 3.02
	var trims := Vector2(_tt_pavement(Vector2.ONE * start)[0] + 1.9, _tt_pavement(Vector2.ONE * service.x)[0] + 1.9)
	_tt_infill(start, service.x, foot, wing_top, trims, TT_WHITE, TT_SHOP_BASE)
	_tt_infill(service.y, width, foot, wing_top, Vector2(_tt_pavement(Vector2.ONE * service.y)[0] + 1.9,
			_tt_pavement(Vector2.ONE * width)[0] + 1.9), TT_WHITE, TT_SHOP_BASE)
	if service_sill - grade > 0.035:
		var u := (service.x + service.y) * 0.5
		kit_stair_flight(_w(u, 0.62), _w(u, 0.018), grade, service_sill + 0.095, service.y - service.x,
				2, TT_SHOP_BASE, StairSide.CLOSED, StairSide.CLOSED, 0.95, Color.TRANSPARENT, foot)
	var levels: Array[float] = [service_sill]
	var row: Array[Dictionary] = TT_GROUND.on(self).kit_ground_row(service.x, service.y, foot, door_top,
			levels, {"kit": "blok", "base": TT_WHITE, "plinth": TT_SHOP_BASE, "seed": 10240,
			"units": [{"at": 0.6, "w": 1.2, "k": "door", "closed": "#333437"}]})
	for rec: Dictionary in row:
		_tt_record(site, rec["u"], "door", samples, rec["sill"], rec["head"], rec["clear_head"], wing_top)
	kit_wall(service.x, service.y, door_top, wing_top, TT_WHITE, 0.0)
	kit_ledge(start, width, wing_top - 0.80, 0.12, TT_WHITE.darkened(0.13), 0.16)
	for u: float in [21.3, 23.0, 25.0, 26.8, 28.5]:
		var sill: float = _tt_pavement(Vector2(u - 0.5, u + 0.5)).max() + 3.6
		kit_casement(u, sill, 1.05, 0.5, TT_SHOP_FRAME, PAL_GLASS_DARK, Bars.NONE, false)


## Opaque green film on the inside of each window, lit by the same night mode as the display.
func _tt_midl_skyline(left: float, right: float, sill: float, pane: int) -> void:
	_kquad(left, right, sill, sill + 0.86, -0.108, Color("#1f4b38"), M_LAMP)
	var points: Array[Vector2] = [Vector2.ZERO]
	for block in 6:
		var x := block / 6.0
		var h := 0.24 + 0.47 * (posmod(pane * 13 + block * 19, 7) / 6.0)
		var flank := 0.13 if block % 3 == 1 else 0.0
		points.append(Vector2(x, h - flank))
		if flank > 0:
			points.append(Vector2(x + 0.08, h))
		points.append(Vector2(x + 1.0 / 6.0, h - flank))
	points.append(Vector2.RIGHT)
	_tt_paint(points, Vector2(left, sill), Vector2(right - left, 1.0), -0.083,
			Color("#3f9a5a"), M_LAMP)


## The blade reads from both directions. Reuse FrontKit's actual basket and copy its front-facing
## triangles into the city buffer's established sign mode (the scratch SurfaceTool has no mesh).
func _tt_midl_blade(u: float, y: float) -> void:
	var scratch := SurfaceTool.new()
	scratch.begin(Mesh.PRIMITIVE_TRIANGLES)
	TT_FRONT_KIT._chain_mark(scratch, Transform3D.IDENTITY, Vector3.ZERO, 1.35, "midl",
			_tt_midl_green, TT_CHAINS.tube("midl"))
	var shapes := scratch.commit_to_arrays()
	var vertices: PackedVector3Array = shapes[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = shapes[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = shapes[Mesh.ARRAY_COLOR]
	var origin := _o
	var along := _a
	var out := _b
	var plan := _rect(u, 0.49, 0.09, 0.95)
	_prism(plan, y - 0.95, y + 0.95, _tt_midl_green, _tt_midl_green, M_STONE)
	_soffit(plan, y - 0.95, _tt_midl_green)
	for side: float in [-1, 1]:
		var p := origin + along * (u + side * 0.095)
		kit_front_out(p - out * 0.46, p + out * 1.44, along * side)
		_kquad(0.07, 1.83, y - 0.88, y + 0.88, 0.029, TT_CHAINS.tube("midl"), M_LAMP)
		for i in range(0, vertices.size(), 3):
			if normals[i].z < 0.9:
				continue
			var a := vertices[i]
			var b := vertices[i + 1]
			var c := vertices[i + 2]
			# Each source box has 36 vertices. The body bands overlap by a centimetre.
			var piece := floori(float(i) / 36.0)
			var v := 0.133 if a.z > 0.014 else 0.055 + 0.025 * (piece % 3)
			_ktri(0.95 + a.x, y + a.y, 0.95 + b.x, y + b.y, 0.95 + c.x, y + c.y,
					v, Color(colors[i], 1.0), M_LAMP)
	kit_front(origin, origin + along)


func _tt_point(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)
