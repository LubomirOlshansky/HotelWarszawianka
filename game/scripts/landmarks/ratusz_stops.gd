extends "res://scripts/landmarks/shared.gd"
## Metro Ratusz-Arsenał's four tram islands. The boarding edges and slab levels are the map's.

const RS_STATION := "Metro Ratusz-Arsenał"
## A point inside each island, the canopy's start on its boarding axis, and length.
## The start of each vault leaves the existing metro stairwell and its landing clear.
const RS_STOPS := [
	[Vector2(-1483.2, -1169.6), Vector2(-1498.6, -1166.8), 60.0],
	[Vector2(-1492.0, -1186.0), Vector2(-1498.3, -1177.5), 56.0],
	[Vector2(-1576.7, -1183.8), Vector2(-1579.2, -1191.6), 14.0],
	[Vector2(-1611.3, -1255.6), Vector2(-1610.7, -1255.8), 14.0],
]
## One mapped shelter is outside the islands, on the other side of the Andersa tracks.
const RS_STRAY_SHELTER := Vector2(-1583.1, -1217.2)
const RS_PROFILE := [Vector2(0.0, 0.90), Vector2(0.035, 1.80), Vector2(0.14, 2.60),
		Vector2(0.32, 3.20), Vector2(0.55, 3.51), Vector2(0.78, 3.60), Vector2(1.0, 3.52)]
const RS_WARM := Color("#ffe0a6")
const RS_GLASS := Color("#9ebfb9")
const RS_FROST := Color("#bdceca")
const RS_JOINT := Color("#a6b8b6")
const RS_GLINT := Color("#d7e4e2")


func _find_ratusz_stops() -> void:
	var platforms: Array[Dictionary] = []
	var zones: Array[PackedVector2Array] = []
	for row: Dictionary in data.get("platforms", []):
		if not row.has("tram"):
			continue
		var poly := _pts(row["p"])
		var box := _box_of([poly])
		for i in RS_STOPS.size():
			var survey: Array = RS_STOPS[i]
			if not box.has_point(survey[0]) or not Geometry2D.is_point_in_polygon(survey[0], poly):
				continue
			# The southern Andersa outline lacks a name in the committed map.
			if row.get("name", "") != RS_STATION and (i != 3 or row.has("name")):
				continue
			var boarding := _rs_boarding_segment(row["te"])
			if boarding.is_empty():
				continue
			var start := boarding[0]
			var segment := boarding[1] - start
			var axis := (segment if segment.x > 0.0 else -segment).normalized()
			var side := axis.orthogonal()
			var track := start + axis * ((survey[1] as Vector2) - start).dot(axis)
			if ((survey[0] as Vector2) - track).dot(side) < 0.0:
				side = -side
			platforms.append({"poly": poly, "h": float(row["h"]), "origin": track,
					"axis": axis, "inward": side, "length": survey[2], "vault": i < 2})
			zones.append(poly)
			prop_free.append([poly, box])
			platform_railings[poly[0]] = true
			# The height scan took the old canopies' ribs for a row of 4 m trees (one even in the metro's stairwell).
			for clear: PackedVector2Array in Geometry2D.offset_polygon(poly, 2.0):
				tree_free.append([clear, 0.0, _box_of([clear])])
	if platforms.is_empty():
		return
	var stray := _box_poly(Rect2(RS_STRAY_SHELTER - Vector2.ONE * 0.3, Vector2.ONE * 0.6))
	prop_free.append([stray, _box_of([stray])])
	_add_site("ratusz_stops", zones)
	sites[-1]["platforms"] = platforms
	sites[-1]["quiet"] = true  # the metro already has a card


## The longest mapped boarding-edge segment sets the stop's longitudinal axis.
func _rs_boarding_segment(edges: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var longest := 0.0
	for flat: Array in edges:
		var run := _pts(flat)
		for i in range(1, run.size()):
			var length := run[i].distance_squared_to(run[i - 1])
			if length > longest:
				longest = length
				best = PackedVector2Array([run[i - 1], run[i]])
	return best


## The platform's own cross section at u, track edge first and road edge last.
func _rs_edges(poly: PackedVector2Array, u: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if u < minf(a.x, b.x) or u > maxf(a.x, b.x) or is_equal_approx(a.x, b.x):
			continue
		var v := lerpf(a.y, b.y, (u - a.x) / (b.x - a.x))
		lo = minf(lo, v)
		hi = maxf(hi, v)
	return Vector2(lo, hi)


func _rs_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


func _build_ratusz_stops(site: Dictionary) -> void:
	_no_roof = true
	for p: Dictionary in site["platforms"]:
		_o = p.origin
		_a = p.axis
		_b = p.inward
		var at: Vector2 = (p.origin as Vector2) + (p.axis as Vector2) * 2.0 + (p.inward as Vector2) * 1.5
		_g = map.platform_top(at.x, at.y)  # the slab as drawn: the outline touches the metro's stairwell
		if is_nan(_g):
			_g = _ground_under(p.poly) + float(p.h) + 0.1
		var poly := PackedVector2Array()
		for q: Vector2 in p.poly:
			poly.append(Vector2((q - _o).dot(_a), (q - _o).dot(_b)))
		if p.vault:
			_rs_vault(poly, float(p.length))
		else:
			_rs_flat_roof(poly, float(p.length))
	_no_roof = false


func _rs_vault(poly: PackedVector2Array, length: float) -> void:
	var across := Vector3(_a.x, 0.0, _a.y)
	var bays := roundi(length / 4.0)
	var last := PackedVector3Array()
	for i in range(bays + 1):
		var u := float(i) * 4.0
		var edges := _rs_edges(poly, u)
		var back := edges.y - 0.23
		_g = _rs_slab(poly, u)  # the hall steps down the street with its slab
		# The tube's outer face finishes at least 0.35 m short of the boarding edge.
		var front := edges.x + 0.50
		var rib := PackedVector3Array()
		for pr: Vector2 in RS_PROFILE:
			rib.append(_rs_point(u, lerpf(back, front, pr.x), _g + pr.y))
		var end_frame := i == 0 or i == bays
		kit_profile_tube(rib, across, 0.24 if end_frame else 0.20, PAL_WHITE_STONE, 6 if end_frame else 5)
		if not last.is_empty():
			_rs_vault_bay(last, rib, i == 1, i == bays, i % 2 == 0)
		if i % 3 == 1:
			_rs_bench(u + 0.35, back - 0.68)
		if i == 3 or i == bays - 3:
			_rs_information(u, back - 0.17)
		if i == floori(bays * 0.5):
			_rs_display(rib[4])
			_prism(_circle(_w(u + 1.1, back - 0.62), 0.22, 8), _g - 0.03, _g + 0.86,
					PAL_DARK_STEEL, PAL_ALUMINIUM, M_STONE, M_STONE)
		last = rib


func _rs_vault_bay(a: PackedVector3Array, b: PackedVector3Array, first: bool, last: bool, glint: bool) -> void:
	# Only two bands carry fill. The two-sided seams and reflections leave a view of the platform.
	var frosted_low := (1.40 - 0.90) / 0.90
	var frosted_high := (1.65 - 0.90) / 0.90
	_rs_band(a[0].lerp(a[1], frosted_low), b[0].lerp(b[1], frosted_low),
			b[0].lerp(b[1], frosted_high), a[0].lerp(a[1], frosted_high), RS_FROST)
	_mode = M_GLASS_ROOF
	_rs_band(a[2], b[2], b[3], a[3], RS_GLASS)
	_mode = M_STONE

	for k: int in [2, 4, 6]:
		kit_stay(a[k], b[k], Vector3.UP, 0.075, PAL_ALUMINIUM)
	for k: int in [3, 5]:
		kit_stay(a[k], b[k], Vector3.UP, 0.03, RS_JOINT)
	for k in range(1, a.size()):
		var mid0 := a[k - 1].lerp(b[k - 1], 0.5)
		var mid1 := a[k].lerp(b[k], 0.5)
		var along := Vector3(_a.x, 0.0, _a.y)
		var face := along.cross(mid1 - mid0).normalized()
		var rise := face * 0.026 if k == 1 or k == 3 else Vector3.ZERO
		kit_stay(mid0 + rise, mid1 + rise, face, 0.03, RS_JOINT)
	if glint:
		_rs_glint(a[2], b[2], b[3], a[3], 0.10)  # only this band has glass
	_rs_shade(a[0], b[0], b[6], a[6])

	var lamp_a := a[4] - Vector3.UP * 0.10
	var lamp_b := b[4] - Vector3.UP * 0.10
	var half := Vector3(_b.x, 0.0, _b.y) * 0.036
	_mode = M_NIGHT_LAMP
	_quad(lamp_a - half, lamp_b - half, lamp_b + half, lamp_a + half, Vector3.DOWN, RS_WARM)
	_mode = M_STONE
	var p := Vector2(a[0].x, a[0].z)
	var q := Vector2(b[0].x, b[0].z)
	var across := (q - p).normalized().orthogonal() * 0.09
	_rs_parapet(PackedVector2Array([p + across, p - across, q - across, q + across]), first, last)
	for h: float in [0.25, 0.52]:
		_beam(a[0] + Vector3.UP * h, b[0] + Vector3.UP * h, 0.065, PAL_ALUMINIUM, false)


func _rs_band(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	var normal := (b - a).cross(d - a).normalized()
	_quad(a, b, c, d, normal, color)


## The building mesh is double-sided, so the same reflection strip reads from above and below.
func _rs_glint(a: Vector3, b: Vector3, c: Vector3, d: Vector3, width: float) -> void:
	var start := a.lerp(b, 0.12).lerp(d.lerp(c, 0.12), 0.18)
	var end := a.lerp(b, 0.42).lerp(d.lerp(c, 0.42), 0.82)
	var out := (b - a).cross(d - a).normalized()
	# Clear of the glass and of the seams that already stand 26 mm off it, or the three planes flicker.
	kit_stay(start + out * 0.055, end + out * 0.055, out, width, RS_GLINT)


func _rs_shade(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var p := a.lerp(d, 0.08)
	var q := b.lerp(c, 0.08)
	var r := b.lerp(c, 0.76)
	var s := a.lerp(d, 0.76)
	# Follow the slab and keep clear of the tactile band.
	var y := a.y - RS_PROFILE[0].y + 0.016
	var y1 := b.y - RS_PROFILE[0].y + 0.016
	_quad(Vector3(p.x, y, p.z), Vector3(q.x, y1, q.z), Vector3(r.x, y1, r.z), Vector3(s.x, y, s.z),
			Vector3.UP, PAL_PALE_CONCRETE.lerp(PAL_GLASS_PALE, 0.19))


## The panel sides and cap run continuously between ribs, without internal end faces.
func _rs_parapet(wall: PackedVector2Array, first: bool, last: bool) -> void:
	for i in wall.size():
		if (i == 0 and not first) or (i == 2 and not last):
			continue
		var p := wall[i]
		var q := wall[(i + 1) % wall.size()]
		_wall(p, q, _g - 0.23, _g + 0.9, -(q - p).normalized().orthogonal(), PAL_ALUMINIUM)
		_collide_span(PackedVector2Array([p, q]), _g - 0.03, _g + 0.9, false)
	_cap(kit_ccw(wall), _g + 0.9, PAL_ALUMINIUM)


## Andersa's tilted 14 m roofs. On the narrower island the eave projects over the road-side
## kerb, while the posts and glass wall stay on the slab and the track side stays clear.
func _rs_flat_roof(poly: PackedVector2Array, length: float) -> void:
	var track := maxf(_rs_edges(poly, 0.0).x, _rs_edges(poly, length).x) + 0.17
	var road := track + 2.6
	var back_post := minf(_rs_edges(poly, 0.0).y, _rs_edges(poly, length).y) - 0.25
	_rs_frosted_roof(length, road, track)

	for u: float in [0.24, length - 0.24]:
		for v: float in [track + 0.21, back_post]:
			_lbox(u, v, 0.065, 0.065, _g - 0.23, _g + 3.04 - 0.065 * (v - track), PAL_DARK_STEEL)
			_collide_span(_rect(u, v, 0.065, 0.065), _g - 0.03, _g + 3.04 - 0.065 * (v - track))
	for i in 5:
		var u0 := lerpf(0.24, length - 0.24, float(i) / 5.0)
		var u1 := lerpf(0.24, length - 0.24, float(i + 1) / 5.0)
		var a := _rs_point(u0, back_post, _g + 0.28)
		var b := _rs_point(u1, back_post, _g + 0.28)
		var low := Vector3.UP * 1.12
		var high := low + Vector3.UP * 0.25
		var top := Vector3.UP * 2.60
		_rs_band(a + low, b + low, b + high, a + high, RS_FROST)
		if i % 2 == 0:
			_rs_glint(a + high, b + high, b + top, a + top, 0.085)
		if i > 0:
			_beam(a, a + top, 0.07, PAL_ALUMINIUM, false)
		_beam(a, b, 0.065, PAL_ALUMINIUM, false)
		kit_stay(a + top, b + top, Vector3(_b.x, 0.0, _b.y), 0.07, PAL_ALUMINIUM)

	_rs_panel_railing(poly)
	for u: float in [3.2, 9.0]:
		var level := _g
		_g = _rs_slab(poly, u)
		_rs_bench(u, back_post - 0.43)
		_g = level
	_rs_information(5.9, back_post - 0.12)
	_kbox(3.3, 10.7, track + 0.12, track + 0.44, _g + 3.04, _g + 3.67, PAL_DARK_STEEL)
	var facing := -_b
	kit_front_out(_w(0.0, track + 0.11), _w(length, track + 0.11), facing)
	kit_letters("METRO RATUSZ-ARSENAŁ", length * 0.5, _g + 3.15, 0.38, RS_WARM, M_NIGHT_LAMP)


func _rs_frosted_roof(length: float, road: float, track: float) -> void:
	var top := PackedVector3Array([_rs_point(0.0, road, _g + 2.92),
			_rs_point(0.0, track, _g + 3.09), _rs_point(length, track, _g + 3.09),
			_rs_point(length, road, _g + 2.92)])
	var down := Vector3.DOWN * 0.08
	_mode = M_GLASS_ROOF
	_rs_band(top[0], top[1], top[2], top[3], RS_GLASS)
	_rs_band(top[0] + down, top[3] + down, top[2] + down, top[1] + down, RS_GLASS)
	_mode = M_STONE
	for i in top.size():
		var j := (i + 1) % top.size()
		_rs_band(top[i], top[j], top[j] + down, top[i] + down, RS_FROST)
	for t: float in [0.24 / length, 1.0 / 3.0, 2.0 / 3.0, 1.0 - 0.24 / length]:
		var a := top[0].lerp(top[3], t)
		var b := top[1].lerp(top[2], t)
		kit_stay(a + Vector3.UP * 0.026, b + Vector3.UP * 0.026, Vector3.UP, 0.03, RS_JOINT)
		_beam(a - Vector3.UP * 0.095, b - Vector3.UP * 0.095, 0.09, PAL_ALUMINIUM, false)


func _rs_panel_railing(poly: PackedVector2Array) -> void:
	var start := INF
	var end := -INF
	for p: Vector2 in poly:
		start = minf(start, p.x)
		end = maxf(end, p.x)
	var count := ceili((end - start - 4.0) / 3.6)
	for i in count:
		var u0 := lerpf(start + 2.0, end - 2.0, float(i) / count) + 0.085
		var u1 := lerpf(start + 2.0, end - 2.0, float(i + 1) / count) - 0.085
		var a := _rs_point(u0, _rs_edges(poly, u0).y - 0.10, _rs_slab(poly, u0) + 0.92)
		var b := _rs_point(u1, _rs_edges(poly, u1).y - 0.10, _rs_slab(poly, u1) + 0.92)
		var n := Vector3(_b.x, 0.0, _b.y)
		var foot := PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z)])
		if not map.stop_rail_clear(foot[0], foot[1], a.y - 0.92):
			continue  # the traffic's own lane
		_collide_span(foot, minf(a.y, b.y) - 0.95, maxf(a.y, b.y), false)
		_quad(a - Vector3.UP * 0.66, b - Vector3.UP * 0.66, b, a, n, PAL_ALUMINIUM)
		_beam(a, b, 0.055, PAL_DARK_STEEL, false)
		_beam(a - Vector3.UP * 1.15, a, 0.065, PAL_DARK_STEEL, false)


## The slab at u: Andersa's islands lean with the street.
func _rs_slab(poly: PackedVector2Array, u: float) -> float:
	var p := _w(u, _rs_edges(poly, u).y - 0.4)
	var top: float = map.platform_top(p.x, p.y)
	return _g if is_nan(top) else top


func _rs_bench(u: float, v: float) -> void:
	_lbox(u, v, 1.03, 0.24, _g + 0.43, _g + 0.50, PAL_ALUMINIUM)
	_lbox(u, v + 0.20, 1.03, 0.04, _g + 0.54, _g + 0.88, PAL_DARK_STEEL)
	for x: float in [u - 0.76, u + 0.76]:
		_lbox(x, v, 0.045, 0.13, _g - 0.04, _g + 0.43, PAL_DARK_STEEL)
		_lbox(x, v + 0.20, 0.045, 0.045, _g + 0.50, _g + 0.87, PAL_ALUMINIUM)


func _rs_information(u: float, v: float) -> void:
	_lbox(u, v, 0.57, 0.085, _g + 1.05, _g + 2.33, PAL_DARK_STEEL)
	_lbox(u, v, 0.06, 0.055, _g - 0.04, _g + 1.05, PAL_DARK_STEEL)
	_lbox(u, v - 0.083, 0.50, 0.012, _g + 1.13, _g + 2.25, PAL_CREAM_STONE)
	_lbox(u, v - 0.101, 0.48, 0.010, _g + 2.03, _g + 2.22, PAL_SIGNAL_RED)
	for i in 4:
		_lbox(u - i * 0.06, v - 0.101, 0.39 - i * 0.065, 0.009,
				_g + 1.88 - i * 0.16, _g + 1.92 - i * 0.16, PAL_GLASS_STEEL)


func _rs_display(hook: Vector3) -> void:
	var offset := Vector2(hook.x, hook.z) - _o
	var u := offset.dot(_a)
	var v := offset.dot(_b)
	_lbox(u, v, 0.055, 0.055, _g + 3.25, hook.y, PAL_DARK_STEEL)
	_lbox(u, v, 0.73, 0.10, _g + 2.76, _g + 3.25, PAL_IRON)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			_lbox(u - i * 0.08, v + side * 0.105, 0.59 - i * 0.08, 0.009,
					_g + 3.11 - i * 0.13, _g + 3.15 - i * 0.13, RS_WARM, M_NIGHT_LAMP)
