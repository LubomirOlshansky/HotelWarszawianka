extends "res://scripts/landmarks/shared.gd"
## Pałac Staszica, its court and Thorvaldsen's Copernicus. The four pitched wings replace
## the mapped palace. See docs/landmarks/specs/staszic.md for the ortho and Street View readings.

const SZ_ORIGIN := Vector2(-421.7, -431.6)
const SZ_ALONG := Vector2(0.936939, -0.349493)
const SZ_IN := Vector2(0.349493, 0.936939)
const SZ_MONUMENT := Vector2(-413.0, -462.0)

## Local x runs east along the north front. Local z runs back into the palace. The forked
## south wall and the west bend keep the mapped offsets. Y is eave height above the base.
const SZ_EAVES := [
	[Vector3(0, 19.35, 0), Vector3(40.34, 19.35, 0)],
	[Vector3(40.34, 19.35, 0), Vector3(40.47, 19.35, 19.3), Vector3(40.76, 18.65, 19.6),
		Vector3(47.31, 18.65, 61.73), Vector3(48.04, 19.05, 61.78), Vector3(52.72, 19.05, 77.83)],
	[Vector3(52.72, 19.05, 77.83), Vector3(41.85, 19.05, 80.93), Vector3(40.4, 18.65, 76.54),
		Vector3(28.48, 18.65, 76.29), Vector3(28.26, 19.15, 79.6), Vector3(10.46, 19.15, 79.25),
		Vector3(10.44, 18.65, 76.15), Vector3(-1.51, 18.65, 75.86), Vector3(-2.48, 19.05, 81.04),
		Vector3(-13.71, 19.05, 79.1)],
	[Vector3(-13.71, 19.05, 79.1), Vector3(-10.62, 19.05, 63.45), Vector3(-10.55, 18.65, 63.05),
		Vector3(-2.13, 18.65, 20.02), Vector3(-2.60, 19.35, 19.84), Vector3(0, 19.35, 0)],
]
const SZ_SIDE_COUNTS := [[13], [6, 0, 13, 0, 5], [3, 1, 4, 0, 5, 0, 4, 1, 3], [5, 0, 13, 0, 6]]
const SZ_ARCADES := [[0], [], [1, 7], [0, 4]]
const SZ_BASE_TOP := 6.95
const SZ_RIDGE := [Vector2(6.8, 9.0), Vector2(33.6, 9.0), Vector2(41.8, 69.2), Vector2(-6.2, 70.8)]
const SZ_STRIP := [Vector2(7.7, 22.4), Vector2(32.8, 22.4), Vector2(36.2, 66.1), Vector2(2.6, 66.1)]
const SZ_COURT := [Vector2(10.8, 28.0), Vector2(29.8, 28.0), Vector2(33.7, 61.8), Vector2(6.0, 62.1)]
const SZ_COURT_TOP := 18.8
const SZ_RIDGE_Y := 21.25
const SZ_ATTIC := Rect2(12.05, -0.36, 16.24, 20.15)
const SZ_DOME := Vector2(20.17, 8.3)
const SZ_DECK := 23.70

## Daylight stone and the copper colours from the Commons facade and GUGiK ortho.
const SZ_IVORY := Color("#ece2cc")
const SZ_TRIM := Color("#f5efdf")
const SZ_STONE_BASE := Color("#c8bca5")
const SZ_COPPER := Color("#829e90")
const SZ_INNER := Color("#b8b5a9")
const SZ_DOME_COPPER := Color("#70ab9d")
const SZ_GRANITE := Color("#806967")
const SZ_DIE := Color("#4e4342")
const SZ_BRONZE := Color("#4a5045")
const SZ_FRAME := Color("#d3d0c5")
const SZ_GLASS := Color("#525c61")
const SZ_JOINERY := Color("#584539")
const SZ_LOBBY := Color("#675747")
const SZ_WASH := Color("#d4b592")


## The landmark and building have the same perimeter. The step zone also keeps the monument
## in the streamer's reach and gives it the palace's card.
func _find_staszic() -> void:
	var palace := _landmark("Pałac Staszica")
	if palace.size() < 3:
		return
	_add_site("staszic", [palace, _sz_steps(3.95, 3.45)])


func _build_staszic(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = 0.0
	for wing: Array in SZ_EAVES:
		var corner: Vector3 = wing[0]
		var at := _sz_at(Vector2(corner.x, corner.z))
		_g += map.terrain_height(at.x, at.y) / SZ_EAVES.size()
	_mode = M_STONE
	kit_flood(FLOOD_CREAM)
	_sz_wings()
	_sz_attic_mass()
	_sz_roof_heads()
	_sz_court()
	_sz_north()
	_sz_sides()
	_sz_attic_faces()
	_sz_roof_fittings()
	_collide(outline)
	_collide(_sz_ring(SZ_COURT))
	_sz_monument()


func _sz_at(p: Vector2) -> Vector2:
	return SZ_ORIGIN + SZ_ALONG * p.x + SZ_IN * p.y


func _sz_ring(plan: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in plan:
		ring.append(_sz_at(p))
	return ring


## The roof kit takes v out of the north front. The measured roof plan uses depth inward.
func _sz_plan_frame() -> void:
	kit_front(SZ_ORIGIN, _sz_at(Vector2(40.34, 0)))
	_b = -SZ_IN


func _sz_roof_point(p: Vector2, height: float) -> Vector3:
	return Vector3(p.x, _g + height, -p.y)


## Each wing has a mitred street pitch, a shorter reverse pitch and a pale service strip
## above the court. The street pitches pick up every outside setback at the eaves.
func _sz_wings() -> void:
	for side in SZ_EAVES.size():
		var eaves: Array = SZ_EAVES[side]
		var next := (side + 1) % SZ_EAVES.size()
		var ridge0: Vector2 = SZ_RIDGE[side]
		var ridge1: Vector2 = SZ_RIDGE[next]
		var axis := 0 if side % 2 == 0 else 2
		var start: float = eaves[0][axis]
		var end: float = eaves[-1][axis]
		for j in eaves.size() - 1:
			var a: Vector3 = eaves[j]
			var b: Vector3 = eaves[j + 1]
			var pa := _sz_at(Vector2(a.x, a.z))
			var pb := _sz_at(Vector2(b.x, b.z))
			var along := (pb - pa).normalized()
			var outward := Vector2(along.y, -along.x)
			var na := Vector3(outward.x, 0, outward.y)
			kit_flood_wall(maxf(a.y, b.y))
			var foot := SZ_BASE_TOP if j in SZ_ARCADES[side] or (side == 2 and j == 4) else -0.70
			_quad(Vector3(pa.x, _g + foot, pa.y), Vector3(pb.x, _g + foot, pb.y),
					Vector3(pb.x, _g + b.y, pb.y), Vector3(pa.x, _g + a.y, pa.y), na, SZ_IVORY,
					Vector2(0, foot), Vector2(pa.distance_to(pb), foot), Vector2(pa.distance_to(pb), b.y), Vector2(0, a.y), maxf(a.y, b.y))
			var t0 := inverse_lerp(start, end, a[axis])
			var t1 := inverse_lerp(start, end, b[axis])
			_sz_plan_frame()
			var e0 := _sz_roof_point(Vector2(a.x, a.z), a.y)
			var e1 := _sz_roof_point(Vector2(b.x, b.z), b.y)
			var r0 := _sz_roof_point(ridge0.lerp(ridge1, t0), SZ_RIDGE_Y)
			var r1 := _sz_roof_point(ridge0.lerp(ridge1, t1), SZ_RIDGE_Y)
			if absf(b[axis] - a[axis]) < 1.0:
				_sz_roof_triangle(e0, e1, r1)
				_sz_roof_triangle(e0, r1, r0)
			else:
				kit_seamed_pitch(e0, e1, r0, r1, SZ_COPPER, NO_SEAMS)
		kit_seamed_pitch(_sz_roof_point(SZ_STRIP[side], SZ_COURT_TOP), _sz_roof_point(SZ_STRIP[next], SZ_COURT_TOP),
				_sz_roof_point(ridge0, SZ_RIDGE_Y), _sz_roof_point(ridge1, SZ_RIDGE_Y), SZ_COPPER.lightened(0.06), NO_SEAMS)
		kit_seamed_pitch(_sz_roof_point(SZ_COURT[side], SZ_COURT_TOP), _sz_roof_point(SZ_COURT[next], SZ_COURT_TOP),
				_sz_roof_point(SZ_STRIP[side], SZ_COURT_TOP), _sz_roof_point(SZ_STRIP[next], SZ_COURT_TOP), SZ_INNER, NO_SEAMS)
	kit_flood_wall(0.0)


## At a setback the tiny return panel has a separate normal on each triangle.
func _sz_roof_triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	var pa := _w(a.x, a.z)
	var pb := _w(b.x, b.z)
	var pc := _w(c.x, c.z)
	var p := Vector3(pa.x, a.y, pa.y)
	var q := Vector3(pb.x, b.y, pb.y)
	var r := Vector3(pc.x, c.y, pc.y)
	var n := (q - p).cross(r - p).normalized()
	var uv := Vector2(-1, -1)
	_tri(p, q, r, n if n.y >= 0.0 else -n, SZ_COPPER, uv, uv, uv, -1.0)


## The north attic is the front wall of the square dome well. Its low rim sits above
## the roof's recessed dark deck, leaving the copper dome visible from street level.
func _sz_attic_mass() -> void:
	_sz_plan_frame()
	var plan := Rect2(SZ_ATTIC.position.x, -SZ_ATTIC.end.y, SZ_ATTIC.size.x, SZ_ATTIC.size.y)
	var well := _lrect(plan)
	_prism(well, _g + 18.55, _g + SZ_DECK, SZ_IVORY, PAL_ROOF_DARK)
	kit_moulded_cornice_ring(well, _g + 23.03, 0.55, 0.39, SZ_TRIM, SZ_TRIM, SZ_INNER, 0.0)
	kit_roof_parapet(plan, _g + SZ_DECK, _g + SZ_DECK, _g + 24.18, SZ_IVORY, SZ_INNER, 0.35)
	for box: Rect2 in [Rect2(12.05, -1.38, 4.02, 1.56), Rect2(24.11, -1.42, 4.18, 1.60)]:
		var ring := _lrect(Rect2(box.position.x, -box.end.y, box.size.x, box.size.y))
		_prism(ring, _g + 7.02, _g + 19.63, SZ_IVORY, SZ_TRIM)
		kit_moulded_cornice_ring(ring, _g + 19.12, 0.43, 0.32, SZ_TRIM, SZ_TRIM, SZ_INNER, 0.0)
	var at := _sz_at(SZ_DOME)
	var radii: Array[float] = [5.38, 5.38, 5.11, 4.47, 3.44, 2.12, 0.94, 0.22]
	var rise: Array[float] = [0.0, 0.26, 1.18, 2.03, 2.81, 3.36, 3.65, 3.72]
	for j in radii.size() - 1:
		_frustum(_circle(at, radii[j], 24), _g + SZ_DECK + rise[j], _circle(at, radii[j + 1], 24),
				_g + SZ_DECK + rise[j + 1], SZ_DOME_COPPER)
	_sz_dome_seams(at, radii, rise)
	_pyramid(_circle(at, 0.22, 24), _g + SZ_DECK + rise[-1], _g + SZ_DECK + 3.97, SZ_DOME_COPPER.darkened(0.2))
	_beam(Vector3(at.x, _g + SZ_DECK + 3.87, at.y), Vector3(at.x, _g + SZ_DECK + 5.14, at.y), 0.07, PAL_DARK_STEEL)


## The map has one solid ring. Four inward walls and a separate paved floor keep the large
## court open all the way down and give the roof strips a genuine inner edge.
func _sz_court() -> void:
	var court := _sz_ring(SZ_COURT)
	var mid := _centre(court)
	var grade: float = map.terrain_height(mid.x, mid.y)
	for at: Vector2 in court:
		grade = maxf(grade, map.terrain_height(at.x, at.y))
	grade += 0.10
	var bed := minf(_g - 0.75, grade - 0.5)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var along := (b - a).normalized()
		var inward := Vector2(-along.y, along.x)
		_wall(a, b, bed, _g + SZ_COURT_TOP, inward, SZ_IVORY.darkened(0.04))
		var width := kit_front_out(a, b, inward)
		kit_night("public_dark")
		var bays: int = [5, 11, 9, 11][i]
		var centres := _spread(0.15, width - 0.15, bays)
		kit_panes(centres, [_g + 1.05, _g + 4.60, _g + 8.30, _g + 12.20, _g + 15.50], 1.20, 1.85, SZ_GLASS, 0.07, false)
		kit_ledge(0.0, width, _g + 7.25, 0.27, SZ_TRIM, 0.20)
		if i in [0, 2]:
			kit_ledge(0.0, width, _g + 14.75, 0.24, SZ_TRIM, 0.19)
		kit_ledge(0.0, width, _g + SZ_COURT_TOP - 0.36, 0.28, SZ_TRIM, 0.27)
		if i == 0:
			kit_proud_lesenes([0.40, width * 0.21, width * 0.40, width * 0.60, width * 0.79, width - 0.40],
					_g + 7.54, _g + 14.72, 0.46, 0.16, SZ_TRIM)
	_cap(court, grade, PAL_PALE_CONCRETE)
	_cap(_circle(mid, 2.18, 16), grade + 0.04, Color("#7e865a"))
	_sz_plan_frame()
	var seam := SZ_STONE_BASE.darkened(0.07)
	for d: float in [30.5, 37.5, 44.5, 51.5, 58.5]:
		var t := inverse_lerp(28.0, 62.0, d)
		_cap(_rect(19.9 - t * 0.55, -d, 8.15 + t * 4.0, 0.065), grade + 0.033, seam)


func _sz_steps(half_width: float, half_depth: float) -> PackedVector2Array:
	return PackedVector2Array([
		SZ_MONUMENT - SZ_ALONG * half_width - SZ_IN * half_depth,
		SZ_MONUMENT + SZ_ALONG * half_width - SZ_IN * half_depth,
		SZ_MONUMENT + SZ_ALONG * half_width + SZ_IN * half_depth,
		SZ_MONUMENT - SZ_ALONG * half_width + SZ_IN * half_depth,
	])


## In the square on its own terrain datum. The figure and the armillary share this base.
func _sz_monument() -> void:
	_flood = false
	var step := _sz_steps(3.95, 3.45)
	var grade := _ground_under(step)
	var top := grade + 0.30
	_prism(step, grade - 0.40, top, SZ_GRANITE, SZ_GRANITE.lightened(0.16))
	_prism(_sz_steps(3.46, 2.96), top - 0.07, top + 0.32, SZ_GRANITE, SZ_GRANITE.lightened(0.13))
	_prism(_sz_steps(2.96, 2.48), top + 0.26, top + 0.64, SZ_GRANITE, SZ_GRANITE.lightened(0.13))
	_prism(_sz_steps(1.94, 1.65), top + 0.59, top + 1.07, SZ_GRANITE, SZ_GRANITE.lightened(0.12))
	_prism(_sz_steps(1.47, 1.22), top + 1.04, top + 3.12, SZ_DIE, SZ_DIE)
	_prism(_sz_steps(1.62, 1.36), top + 3.06, top + 3.35, SZ_DIE.lightened(0.06), SZ_DIE.lightened(0.07))
	_sz_copernicus(top + 3.35)
	# One wall at the second step: a car rode up the low ones and stood inside the plinth.
	_collide(_sz_steps(3.46, 2.96))


## Flat roof rooms sit in the two southern corners and a low green roof covers the
## stepped south attic. The pale open terrace lies behind the dome well.
func _sz_roof_heads() -> void:
	for head: Array in [
		[Vector2(-4.8, 71.2), Vector2(-0.19, 0.982), 6.7, 2.85],
		[Vector2(43.7, 70.2), Vector2(0.33, 0.944), 6.35, 3.05],
	]:
		var at := _sz_at(head[0])
		var along: Vector2 = SZ_ALONG * head[1].x + SZ_IN * head[1].y
		kit_front(at, at + along)
		var half_length: float = head[2]
		var half_width: float = head[3]
		var plan := Rect2(-half_length, -half_width, 2.0 * half_length, 2.0 * half_width)
		_prism(_lrect(plan), _g + 18.85, _g + 21.85, SZ_IVORY, PAL_ROOF_PALE.darkened(0.16))
		kit_roof_parapet(plan, _g + 21.85, _g + 21.85, _g + 22.14, SZ_IVORY, PAL_ROOF_GREY, 0.22)
	_sz_plan_frame()
	_lbox(20.17, -23.50, 6.15, 3.60, _g + 18.65, _g + 20.36, SZ_IVORY, M_STONE, SZ_INNER.lightened(0.12))
	_lbox(19.36, -76.26, 8.88, 2.62, _g + 18.75, _g + 20.69, SZ_IVORY)
	_hip(19.36, -76.26, 8.88, 2.62, _g + 20.69, 0.84, SZ_COPPER)


## Thirteen opened ground-floor bays, with genuine soffits, reveals and a recessed back.
## Out on the wings the same masonry encloses glass, with a through bay at the corners.
func _sz_arches(width: float, centres: Array, open: Array, gallery: bool) -> void:
	var bay := width / centres.size()
	var rad := minf(1.07, bay * 0.35)
	var spring := _g + 4.30
	var top := _g + SZ_BASE_TOP
	var depth := 0.71
	kit_arch_wall(centres, 0.0, width, spring, top, rad, depth, SZ_IVORY, SZ_IVORY.darkened(0.21), 5 if gallery else 4)
	var left := 0.0
	for i in centres.size() + 1:
		var right := float(centres[i]) - rad if i < centres.size() else width
		kit_face(-depth)
		kit_proud_block(left, right, depth, _g + 0.94, spring, SZ_IVORY)
		kit_proud_block(left, right, depth, _g - 0.70, _g + 0.94, SZ_STONE_BASE)
		kit_face(0.0)
		var courses := [1.41, 1.95, 2.49, 3.03, 3.57, 4.11] if gallery else [1.58, 2.54, 3.50]
		for y: float in courses:
			kit_shade(left + 0.03, right - 0.03, _g + y, 0.045, SZ_IVORY.lightened(0.11), 0.033)
		left = right + 2.0 * rad
	kit_face(-2.72 if gallery else -0.78)
	for i in centres.size():
		var u: float = centres[i]
		if gallery:
			if i in [4, 5, 6, 7, 8]:
				kit_crown_band(_g + 0.72, _g + 4.24, SZ_LOBBY, u - 0.69, u + 0.69)
		elif i in open:
			_kquad(u - rad - 0.10, u + rad + 0.10, _g - 0.7, top, -2.72, SZ_IVORY.darkened(0.59))
		else:
			kit_round_window(_w(u, _face), _a, _b, _g + 0.25, spring, rad * 0.85, SZ_JOINERY, SZ_GLASS, 0.15)
			_kquad(u - 0.045, u + 0.045, _g + 0.25, spring + rad * 0.81, _face + 0.12, SZ_JOINERY)
			_kquad(u - rad * 0.85, u + rad * 0.85, _g + 2.55, _g + 2.66, _face + 0.15, SZ_JOINERY)
	if gallery:
		_kquad(0.0, width, _g - 0.70, top, -2.69, SZ_IVORY.darkened(0.63))
		var floor_ring := _rect(width * 0.5, -1.35, width * 0.5, 1.37)
		var floor_points: Array[Vector3] = []
		for p: Vector2 in floor_ring:
			floor_points.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.026, p.y))
		_quad(floor_points[0], floor_points[1], floor_points[2], floor_points[3], Vector3.UP, SZ_STONE_BASE.darkened(0.13))
	kit_face(0.0)


## The north front has four rectangular bays either side of the five-bay Corinthian centre.
## The outer bays of that centre have blind niches, and the three arched windows have stone rails.
func _sz_north() -> void:
	_sz_plan_frame()
	kit_flat(0.0)  # Profile: palace_warm
	kit_night("palace_warm")
	kit_flood_wall(19.35)
	var w := _front_w
	var bay := w / 13.0
	var centres := kit_rhythm(0.0, w, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	_sz_arches(w, centres, [], true)
	kit_ledge(0.02, w - 0.02, _g + 6.96, 0.38, SZ_TRIM, 0.50)
	kit_ledge(0.02, w - 0.02, _g + 7.38, 0.19, SZ_TRIM, 0.31)
	for interval: Vector3 in [Vector3(0, 12.04, 0), Vector3(12.05, 16.07, 1.38),
			Vector3(16.08, 24.10, 0), Vector3(24.11, 28.29, 1.42), Vector3(28.30, w, 0)]:
		kit_face(interval.z)
		kit_ledge(interval.x, interval.y, _g + 17.5, 0.47, SZ_TRIM, 0.66)
		kit_metope_frieze(interval.x + 0.08, interval.y - 0.08, _g + 17.26, 0.24, 0.65, SZ_IVORY, SZ_TRIM)
		kit_ledge(interval.x, interval.y, _g + 17.98, 0.14, SZ_TRIM, 0.76)
		if interval.z < 0.1:
			kit_ledge(interval.x, interval.y, _g + 19.14, 0.19, SZ_INNER, 0.22)
	kit_face(0.0)
	for i in 14:
		var u := clampf(i * bay, 0.38, w - 0.38)
		if i in [4, 5, 6, 7, 8, 9]:
			var v := 1.39 if i in [4, 5, 8, 9] else 0.10
			kit_column(u, v, _g + 7.53, _g + 16.83, SZ_TRIM, 0.46, Order.CORINTHIAN)
			kit_face(v + 0.36)
			kit_edge_line(Vector2(u, _g + 8.03), Vector2(u, _g + 8.38), SZ_WASH, 0.085)
			kit_face(0.0)
		else:
			kit_pilaster(u, _g + 7.54, _g + 16.83, SZ_TRIM, 0.66, 0.20)
	for i in centres.size():
		var u: float = centres[i]
		var niche := i in [4, 8]
		kit_face(1.38 if i == 4 else 1.42 if i == 8 else 0.0)
		kit_casement(u, _g + 14.03, 2.00, 0.54, SZ_FRAME, SZ_GLASS, Bars.CROSS, true, SZ_TRIM)
		if niche:
			kit_round_window(_w(u, _face), _a, _b, _g + 7.60, _g + 10.37, 0.86, SZ_TRIM, SZ_IVORY.darkened(0.12), 0.12, M_STONE)
		elif i in [5, 6, 7]:
			kit_tenement_window(u, _g + 7.66, 3.16, 0.88, SZ_FRAME, SZ_TRIM, Head.ARCH_HOOD, SZ_GLASS, Bars.TEE)
			kit_balcony_run(u - 0.92, u + 0.92, _g + 7.57, Rail.STONE_BALUSTERS, SZ_TRIM, SZ_TRIM, 0.56)
		else:
			kit_tenement_window(u, _g + 7.76, 2.95, 0.65, SZ_FRAME, SZ_TRIM, Head.HOOD, SZ_GLASS, Bars.CROSS)
	kit_face(0.0)


## Street walls follow the eaves segments. The south center is the five-bay porch and
## balcony in the Świętokrzyska photograph. Both west end blocks turn their arcades.
func _sz_sides() -> void:
	for side in range(1, SZ_EAVES.size()):
		var edges: Array = SZ_EAVES[side]
		for j in edges.size() - 1:
			var a: Vector3 = edges[j]
			var b: Vector3 = edges[j + 1]
			var pa := _sz_at(Vector2(a.x, a.z))
			var pb := _sz_at(Vector2(b.x, b.z))
			var d := (pb - pa).normalized()
			var w := kit_front_out(pa, pb, Vector2(d.y, -d.x))
			if w < 0.75:
				continue
			var n: int = SZ_SIDE_COUNTS[side][j]
			var eave := minf(a.y, b.y)
			kit_flood_wall(maxf(a.y, b.y))
			kit_night("palace_warm")
			kit_ledge(0.0, w, _g + 6.96, 0.28, SZ_TRIM, 0.27)
			kit_proud_block(0.0, w, 0.48, _g + eave - 1.19, _g + eave - 0.82, SZ_TRIM)
			kit_ledge(0.0, w, _g + eave - 0.80, 0.13, SZ_TRIM, 0.56)
			if n == 0:
				kit_ledge(0.0, w, _g - 0.65, 1.63, SZ_STONE_BASE, 0.07)
				continue
			var rhythm: Array[int] = []
			rhythm.resize(n)
			rhythm.fill(1)
			var centres := kit_rhythm(0.0, w, rhythm)
			if j in SZ_ARCADES[side]:
				var through := [0] if side == 2 or j == 4 else [n - 1]
				_sz_arches(w, centres, through, false)
			elif (side == 1 and j in [0, 4]) or (side == 2 and j in [0, 8]):
				kit_ledge(0.06, w - 0.06, _g - 0.64, 1.62, SZ_STONE_BASE, 0.064)
				for y: float in [1.42, 2.11, 2.80, 3.49, 4.18, 5.77, 6.46]:
					kit_shade(0.06, w - 0.06, _g + y, 0.048, SZ_IVORY.lightened(0.10), 0.032)
				for u: float in centres:
					kit_round_window(_w(u, 0.07), _a, _b, _g + 0.46, _g + 4.25, 0.93, SZ_JOINERY, SZ_GLASS, 0.16)
			elif side == 2 and j == 4:
				_sz_south_porch(w, centres)
			else:
				kit_ledge(0.0, w, _g - 0.65, 1.63, SZ_STONE_BASE, 0.07)
				kit_ledge(0.0, w, _g + 4.13, 0.17, SZ_TRIM, 0.18)
				for y: float in [1.40, 1.94, 2.48, 3.02, 3.56, 4.60, 5.12, 5.64, 6.16, 6.68]:
					kit_shade(0.06, w - 0.06, _g + y, 0.053, SZ_IVORY.lightened(0.10), 0.035)
				kit_face(0.065)
				for k in centres.size():
					var u: float = centres[k]
					if side == 3 and k in [0, 7, 12]:
						kit_shop_pane(u, _g + 0.08, _g + 3.67, 0.70, SZ_JOINERY, PAL_OAK)
					else:
						kit_slot_window(u, _g + 1.11, _g + 3.61, 0.65, SZ_STONE_BASE, SZ_GLASS)
					kit_slot_window(u, _g + 4.68, _g + 6.29, 0.59, SZ_STONE_BASE, SZ_GLASS)
				kit_face(0.0)
			if side == 3 and j == 4:
				for k in n + 1:
					kit_pilaster(clampf(w * k / n, 0.31, w - 0.31), _g + 7.31, _g + 17.12, SZ_TRIM, 0.61, 0.19)
			elif side == 1 and j == 0:
				var axes: Array[float] = []
				for k in n + 1:
					axes.append(clampf(w * k / n, 0.31, w - 0.31))
				kit_proud_lesenes(axes, _g + 7.32, _g + 17.12, 0.61, 0.16, SZ_TRIM)
			if side == 2 and j in [1, 7]:
				continue  # The photographed corner returns are blank above their passage.
			for u: float in centres:
				if side == 1:
					kit_slot_window(u, _g + 8.16, _g + 10.94, 0.65, SZ_FRAME, SZ_GLASS)
					kit_slot_window(u, _g + 13.71, _g + 15.67, 0.59, SZ_FRAME, SZ_GLASS)
				else:
					if side == 3 and j == 2:
						kit_casement(u, _g + 8.16, 2.78, 0.66, SZ_FRAME, SZ_GLASS, Bars.NONE, true)
					else:
						kit_tenement_window(u, _g + 8.16, 2.78, 0.66, SZ_FRAME, SZ_TRIM, Head.LINTEL, SZ_GLASS, Bars.MULLION)
					kit_casement(u, _g + 13.71, 1.96, 0.59, SZ_FRAME, SZ_GLASS, Bars.NONE, side == 2 or j != 2)
	kit_flood_wall(0.0)


## The actual south porch sits beneath the balcony, with three dark center passages.
func _sz_south_porch(width: float, centres: Array) -> void:
	_kquad(0.0, width, _g - 0.66, _g + SZ_BASE_TOP, -2.36, SZ_IVORY.darkened(0.45))
	kit_face(-2.36)
	for i in centres.size():
		var u: float = centres[i]
		if i in [1, 2, 3]:
			kit_crown_band(_g + 0.16, _g + 5.68, SZ_LOBBY.darkened(0.36), u - 0.89, u + 0.89)
		else:
			kit_casement(u, _g + 1.14, 2.25, 0.68, SZ_JOINERY, SZ_GLASS, Bars.MULLION)
	kit_face(0.0)
	for u: float in kit_rhythm(0.0, width, [1, 1, 1, 1, 1]):
		kit_column(u, -0.40, _g + 0.06, _g + 6.58, SZ_TRIM, 0.42, Order.TUSCAN)
	_kbox(0.0, width, -2.38, 0.31, _g + 6.55, _g + 7.0, SZ_TRIM)
	kit_balcony_run(0.16, width - 0.16, _g + 7.28, Rail.STONE_BALUSTERS, SZ_TRIM, SZ_TRIM, 0.66)
	kit_ledge(0.13, width - 0.13, _g + 19.69, 0.45, SZ_TRIM, 0.23)
	kit_ledge(width * 0.24, width * 0.76, _g + 20.12, 0.47, SZ_IVORY, 0.11)


## The lower fan on the court side is glazed too, above the pale open terrace.
func _sz_attic_faces() -> void:
	_sz_plan_frame()
	kit_face(-SZ_ATTIC.end.y)
	var rear := _w(20.17, _face)
	kit_round_window(rear, _a, -_b, _g + 20.44, _g + 21.59, 1.25, SZ_TRIM, SZ_GLASS, 0.13)
	kit_face(0.36)
	kit_fanlight(20.17, _g + 20.04, 2.02, SZ_TRIM, SZ_FRAME, SZ_GLASS)
	_sz_attic_carvings()
	# Lettering advances toward the viewer's right, which is west on the north face.
	kit_front(_sz_at(Vector2(40.34, 0)), SZ_ORIGIN)
	kit_face(0.36)
	kit_letters("SOCIETAS", 20.17, _g + 19.46, 0.38, PAL_DARK_STEEL)
	kit_letters("SCIENTIARVM VARSAVIENSIS", 20.17, _g + 18.96, 0.38, PAL_DARK_STEEL)


## Narrow raised seams follow the meridians on the copper shell.
func _sz_dome_seams(at: Vector2, radii: Array[float], rise: Array[float]) -> void:
	for k in range(0, 24, 2):
		var radial := Vector2.from_angle(TAU * (k + 0.5) / 24.0)
		var side := Vector3(-radial.y, 0.0, radial.x) * 0.033
		for j in range(1, radii.size() - 2):
			var a := at + radial * (radii[j] + 0.026)
			var b := at + radial * (radii[j + 1] + 0.026)
			var p := Vector3(a.x, _g + SZ_DECK + rise[j] + 0.022, a.y)
			var q := Vector3(b.x, _g + SZ_DECK + rise[j + 1] + 0.022, b.y)
			var n := (q - p).cross(side).normalized()
			_quad(p - side, q - side, q + side, p + side, n if n.y >= 0.0 else -n, SZ_DOME_COPPER.darkened(0.17))


## Short raised skylights, vents and chimneys distinguish the north hipped shoulders,
## the long copper wings and the two flat south roof rooms in the overhead references.
func _sz_roof_fittings() -> void:
	_sz_plan_frame()
	for at: Vector2 in [Vector2(5.3, 5.0), Vector2(8.5, 6.3), Vector2(9.2, 11.4),
			Vector2(8.6, 14.2), Vector2(34.8, 5.2), Vector2(32.9, 7.8), Vector2(32.15, 13.3)]:
		var north_slope := at.y <= 9.0
		var y := lerpf(19.35, SZ_RIDGE_Y, at.y / 9.0) if north_slope else lerpf(SZ_RIDGE_Y, SZ_COURT_TOP, (at.y - 9.0) / 13.4)
		var slope := -0.211 if north_slope else 0.183
		kit_shed_lantern(at.x, -at.y, 0.70, 0.58, _g + y, 0.24, 0.0, slope, PAL_GLASS_STEEL, PAL_ROOF_GREY)
	for vent: Vector3 in [Vector3(-1.1, 20.12, 33.7), Vector3(-3.6, 20.99, 55.6),
			Vector3(40.9, 20.48, 49.6), Vector3(38.4, 20.34, 29.6), Vector3(47.5, 19.93, 71.5),
			Vector3(6.1, 20.86, 18.2), Vector3(23.7, SZ_DECK, 16.1)]:
		kit_chimney(vent.x, -vent.z, _g + vent.y - 0.30, 0.90, SZ_IVORY, 0.92, PAL_ROOF_GREY)
	for centre: Vector3 in [Vector3(-4.6, 21.85, 67.4), Vector3(-5.6, 21.85, 73.5), Vector3(43.9, 21.85, 71.0)]:
		kit_shed_lantern(centre.x, -centre.z, 1.46, 1.55, _g + centre.y, 0.40, 0.0, 0.0, PAL_GLASS_PALE, PAL_ALUMINIUM)


## Mirrored winged reliefs on the attic face. Four griffins and two little urns sit on
## the projecting plinths. The planes change enough to cast shadows under the cornice.
func _sz_attic_carvings() -> void:
	var ivory := SZ_TRIM.lightened(0.11)
	for side: float in [-1.0, 1.0]:
		var u := 20.17 + side * 3.55
		_sz_relief(Vector3(u, _g + 21.44, 0.375), side, Vector3(0.53, 0.32, 0.27), [
			Vector2(-0.49, 0.23), Vector2(0.27, 0.54), Vector2(2.0, 0.82), Vector2(1.72, 0.36),
			Vector2(1.42, 0.07), Vector2(0.84, -0.12), Vector2(0.48, -0.15), Vector2(0.11, -0.25),
		], ivory)
		_sz_relief(Vector3(u, _g + 21.24, 0.40), side, Vector3(0.04, 0.05, 0.49), [
			Vector2(-0.89, 0.53), Vector2(-0.51, 0.47), Vector2(-0.27, 0.72), Vector2(0.15, 0.69),
			Vector2(0.31, 0.29), Vector2(0.48, -0.03), Vector2(0.75, -0.85), Vector2(0.42, -1.17),
			Vector2(0.22, -0.72), Vector2(-0.17, -0.38), Vector2(-0.27, 0.26),
		], ivory.darkened(0.035))
		_disc(_sz_point(u - 0.16 * side, _g + 22.08, 0.54), Vector3(_b.x, 0, _b.y), 0.23, 8, ivory)
	for u: float in [14.06, 26.18]:
		var y := _g + 19.63
		var at := _w(u, 1.02)
		_frustum(_circle(at, 0.28, 8), y, _circle(at, 0.17, 8), y + 0.45, ivory)
		_frustum(_circle(at, 0.17, 8), y + 0.45, _circle(at, 0.30, 8), y + 0.87, ivory, ivory)
		for side: float in [-1, 1]:
			var x := u + side * 0.89
			_sz_relief(Vector3(x, y, 1.06), side, Vector3(0.20, 0.42, 0.34), [
				Vector2(-0.42, 0.05), Vector2(-0.36, 0.68), Vector2(-0.51, 0.86), Vector2(-0.28, 1.02),
				Vector2(0.02, 0.88), Vector2(0.17, 0.73), Vector2(0.84, 1.04), Vector2(0.76, 0.72),
				Vector2(0.46, 0.45), Vector2(0.69, 0.12), Vector2(0.40, 0.01), Vector2(0.12, 0.13),
			], ivory)


func _sz_point(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## One low carving. Each facet runs from the cut edge to the ridge of the carving.
func _sz_relief(base: Vector3, side: float, peak: Vector3, edge: Array, stone: Color) -> void:
	var tip := _sz_point(base.x + side * peak.x, base.y + peak.y, base.z + peak.z)
	var out := Vector3(_b.x, 0.0, _b.y)
	var uv := Vector2(-1, -1)
	for i in edge.size():
		var a: Vector2 = edge[i]
		var b: Vector2 = edge[(i + 1) % edge.size()]
		var p := _sz_point(base.x + side * a.x, base.y + a.y, base.z)
		var q := _sz_point(base.x + side * b.x, base.y + b.y, base.z)
		var n := (p - tip).cross(q - tip).normalized()
		_tri(tip, p, q, n if n.dot(out) >= 0.0 else -n, stone, uv, uv, uv, -1.0)


## Horizontal cast sections with different breadth and depth shape the robe, head and hands.
func _sz_bronze_form(base: float, sections: Array, colour: Color, sides := 8) -> void:
	var lower := PackedVector2Array()
	var y0 := base
	for j in sections.size():
		var section: Array = sections[j]
		var at: Vector3 = section[0]
		var scale: Vector2 = section[1]
		var ring := PackedVector2Array()
		for k in sides:
			var p := Vector2.from_angle(TAU * (k + 0.25) / sides) * scale
			ring.append(_w(at.x + p.x, at.z + p.y))
		var y := base + at.y
		if j > 0:
			_frustum(lower, y0, ring, y, colour, colour if j == sections.size() - 1 else Color.TRANSPARENT)
		lower = ring
		y0 = y


## Seated bronze with two bent knees in the drapery, the forward right hand holding
## an open armillary, and the other forearm lying along the robe.
func _sz_copernicus(y: float) -> void:
	kit_front(SZ_MONUMENT, SZ_MONUMENT + SZ_ALONG)
	_b = -SZ_IN
	_mode = M_STATUE_LIT
	var fold := SZ_BRONZE.darkened(0.13)
	_kbox(-0.75, 0.78, -0.85, 0.36, y - 0.035, y + 0.36, fold, M_STATUE_LIT)
	_sz_bronze_form(y, [
		[Vector3(0, 0.19, 0.25), Vector2(0.69, 0.74)], [Vector3(0, 0.60, 0.50), Vector2(0.80, 0.68)],
		[Vector3(0, 1.17, 0.53), Vector2(0.86, 0.71)], [Vector3(0, 1.49, 0.16), Vector2(0.72, 0.54)],
		[Vector3(0, 1.70, -0.31), Vector2(0.54, 0.42)],
	], fold)
	for side: float in [-1, 1]:
		_sz_bronze_form(y, [
			[Vector3(side * 0.44, 0.04, 0.78), Vector2(0.24, 0.39)], [Vector3(side * 0.43, 0.22, 0.87), Vector2(0.28, 0.45)],
			[Vector3(side * 0.40, 1.28, 0.70), Vector2(0.35, 0.46)],
			[Vector3(side * 0.39, 1.46, 0.60), Vector2(0.27, 0.36)],
		], SZ_BRONZE.lightened(0.04 if side < 0 else 0.10), 7)
	_sz_bronze_form(y, [
		[Vector3(-0.07, 1.20, -0.35), Vector2(0.54, 0.39)], [Vector3(-0.14, 1.86, -0.45), Vector2(0.59, 0.43)],
		[Vector3(-0.15, 2.34, -0.47), Vector2(0.71, 0.43)], [Vector3(-0.11, 2.51, -0.46), Vector2(0.52, 0.34)],
		[Vector3(-0.07, 2.61, -0.40), Vector2(0.22, 0.23)],
	], SZ_BRONZE.lightened(0.07))
	_sz_bronze_form(y, [
		[Vector3(-0.07, 2.51, -0.40), Vector2(0.16, 0.18)], [Vector3(-0.07, 2.65, -0.32), Vector2(0.25, 0.23)],
		[Vector3(-0.08, 2.86, -0.33), Vector2(0.32, 0.31)], [Vector3(-0.10, 3.11, -0.37), Vector2(0.29, 0.29)],
		[Vector3(-0.10, 3.25, -0.38), Vector2(0.15, 0.17)],
	], SZ_BRONZE.lightened(0.12))
	var right := _sz_point(0.60, y + 1.82, 0.08)
	var palm := _sz_point(0.86, y + 1.78, 0.87)
	_beam(_sz_point(0.40, y + 2.31, -0.40), right, 0.40, SZ_BRONZE, false, M_STATUE_LIT)
	_beam(right, palm, 0.28, SZ_BRONZE.lightened(0.06), false, M_STATUE_LIT)
	_beam(_sz_point(-0.66, y + 2.32, -0.40), _sz_point(-0.73, y + 1.64, 0.02), 0.36, fold, false, M_STATUE_LIT)
	_beam(_sz_point(-0.73, y + 1.64, 0.02), _sz_point(-0.28, y + 1.48, 0.77), 0.27, SZ_BRONZE, false, M_STATUE_LIT)
	var ring_centre := palm + Vector3(0.02, 0.34, -0.08)
	var span := Vector3(_a.x, 0.0, _a.y)
	var forward := Vector3(_b.x, 0.0, _b.y)
	_sz_armillary(ring_centre, span, Vector3.UP, 0.39)
	_sz_armillary(ring_centre, forward, Vector3.UP, 0.36)
	_sz_armillary(ring_centre, span, (forward + Vector3.UP * 0.32).normalized(), 0.33)
	_mode = M_STONE


## One open ring of the armillary. Two faces and a turned edge keep it legible in profile.
func _sz_armillary(at: Vector3, right: Vector3, up: Vector3, radius: float) -> void:
	var n := right.cross(up).normalized()
	var rise := n * 0.027
	for i in 12:
		var a := Vector2.from_angle(TAU * i / 12.0)
		var b := Vector2.from_angle(TAU * (i + 1) / 12.0)
		var a3 := a.x * right + a.y * up
		var b3 := b.x * right + b.y * up
		var p := at + a3 * radius
		var q := at + b3 * radius
		var r := at + b3 * (radius - 0.05)
		var s := at + a3 * (radius - 0.05)
		var bronze := SZ_BRONZE.lightened(0.22)
		_quad(p + rise, q + rise, r + rise, s + rise, n, bronze)
		_quad(p - rise, q - rise, r - rise, s - rise, -n, bronze)

