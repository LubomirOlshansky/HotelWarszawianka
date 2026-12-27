extends "res://scripts/landmarks/shared.gd"
## Two unfinished U-shaped shells east of Arkadia. See docs/landmarks/specs/central_garden.md.
const CG_CONCRETE := Color("#b9b8af")
const CG_ROOF := Color("#979991")
const CG_BRICK := Color("#ae6145")
const CG_INSULATION := Color("#e1dfd2")
const CG_VOID := Color("#302c29")
const CG_STEEL := Color("#777b78")
const CG_SAND := Color("#a69a7f")
const CG_HOARDING: Array[Color] = [Color("#92b8ac"), Color("#a8c0cc"), Color("#b5c9cb"), Color("#86aea2")]
const CG_FIRST := 4.8
const CG_STOREY := 3.3
const CG_FLOORS := 8
const CG_TERRACE := CG_FIRST + CG_STOREY * CG_FLOORS
const CG_DECK := 33.73
const CG_SLAB := 0.38
const CG_ARCADE := 3.1
const CG_SETBACK := 1.1
const CG_BALCONY := 2.15
const CG_FIELD := 0.21
const CG_OPENING_FACE := 0.115
const CG_GUARD_INSET := 0.17

## The mapped slab edges, starting at the south-west tip and going round each U.
const CG_NORTH: PackedVector2Array = [
	Vector2(-2502.6, -2670.5), Vector2(-2502.6, -2710.9), Vector2(-2501.5, -2710.9),
	Vector2(-2501.5, -2713.9), Vector2(-2496.1, -2713.9), Vector2(-2496.1, -2720.6),
	Vector2(-2442.7, -2720.7), Vector2(-2442.7, -2670.7), Vector2(-2458.8, -2670.7),
	Vector2(-2458.8, -2704.5), Vector2(-2457.3, -2704.5), Vector2(-2457.3, -2707.6),
	Vector2(-2469.1, -2707.5), Vector2(-2469.1, -2705.8), Vector2(-2476.7, -2705.8),
	Vector2(-2476.7, -2707.7), Vector2(-2488.3, -2707.6), Vector2(-2488.3, -2704.6),
	Vector2(-2486.7, -2704.6), Vector2(-2486.7, -2670.5),
]
const CG_SOUTH: PackedVector2Array = [
	Vector2(-2502.5, -2580.5), Vector2(-2502.8, -2644.7), Vector2(-2439.4, -2644.9),
	Vector2(-2439.4, -2631.4), Vector2(-2442.8, -2631.4), Vector2(-2442.7, -2589.9),
	Vector2(-2458.6, -2589.8), Vector2(-2458.7, -2628.4), Vector2(-2457.3, -2628.4),
	Vector2(-2457.3, -2631.4), Vector2(-2469.0, -2631.4), Vector2(-2469.0, -2629.7),
	Vector2(-2476.6, -2629.7), Vector2(-2476.6, -2631.5), Vector2(-2488.2, -2631.5),
	Vector2(-2488.1, -2628.4), Vector2(-2486.7, -2628.4), Vector2(-2486.5, -2580.6),
]

## One row per outline edge, in its direction of travel. F is full-height, W wide, N narrow and
## B blind. A run marked + sits behind the slab edge and has a guard along that edge.
const CG_NORTH_BAYS: Array[String] = [
	"+WW NFFBNFFWNF", "B", "N", "NB", "+WN", "+WWW FWFNWWBFWFFNW",
	"NFWWBNFWFFNF +WW", "+WWWW", "+WW NFWFBNF", "B", "N", "WNF",
	"B", "NF", "B", "FNW", "N", "B", "FNWBNFW +WW", "+WWWW",
]
const CG_SOUTH_BAYS: Array[String] = [
	"+WW FFFNFFBFFWNFFN +WW", "+WW FNWFFBNFWFNFWW +WW", "+WW NF", "B",
	"NFWWBNFWFN +WW", "+WWWW", "+WW NFWBNFWNF", "B", "N", "WNF", "B", "NF",
	"B", "FNW", "N", "B", "FNWBNFWFNF +WW", "+WWWW",
]


func _find_central_garden() -> void:
	var mapped: Array[PackedVector2Array] = []
	var zones: Array[PackedVector2Array] = []
	# Both vertex means lie in or near the mouth of a court. Find the outlines under their west wings.
	for at: Vector2 in [Vector2(-2494.0, -2692.0), Vector2(-2494.0, -2612.0)]:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		mapped.append(ring)
		zones.append(ring)
		var bounds := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			bounds = bounds.expand(p)
		for middle: Vector2 in [_centre(ring), bounds.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site("central_garden", zones)
	var site: Dictionary = sites[-1]
	site["pick_rings"] = mapped
	site["box"] = (site["box"] as Rect2).expand(Vector2(-2506.5, -2726.0)).expand(Vector2(-2506.5, -2576.0))


func _build_central_garden(_site: Dictionary) -> void:
	kit_night("service")
	_cg_shell(CG_NORTH, CG_NORTH_BAYS, false)
	_cg_shell(CG_SOUTH, CG_SOUTH_BAYS, true)
	_cg_hoarding(Vector2(-2498.0, -2725.0), Vector2(-2505.5, -2725.0), false)
	_cg_hoarding(Vector2(-2505.5, -2725.0), Vector2(-2505.5, -2577.0), true)
	_cg_hoarding(Vector2(-2505.5, -2577.0), Vector2(-2498.0, -2577.0), false)
	_cg_yard(Vector2(-2473.0, -2686.0), false)
	_cg_yard(Vector2(-2473.0, -2608.0), true)


func _cg_shell(outline: PackedVector2Array, bays: Array[String], south: bool) -> void:
	# The plot falls by over 3 m. On its lowest point the first slab would hang at a bonnet's height on the
	# high side: the shell stands on the mean ground, and the foot goes down to the low corner.
	var low := _ground_under(outline)
	_g = _mean_ground(outline)
	_mode = M_STONE
	var ground_core := _ring_out(outline, -CG_ARCADE)
	_prism(ground_core, low - 1.0, _g + CG_FIRST - CG_SLAB, CG_VOID, Color.TRANSPARENT, M_STONE)
	_collide_tall(ground_core)

	# The mapped outer edges belong to the slabs, including the balcony overhangs. The exposed
	# underside reaches to the backing wall of the open ground floor.
	for floor_i in CG_FLOORS + 1:
		var y := _g + CG_FIRST + floor_i * CG_STOREY
		var deck_colour := CG_ROOF if floor_i == CG_FLOORS else CG_CONCRETE.darkened(0.08)
		_prism(outline, y - CG_SLAB, y, CG_CONCRETE, deck_colour, M_STONE, M_STONE)
		if floor_i == 0:
			_strip(ground_core, outline, y - CG_SLAB, CG_CONCRETE.darkened(0.20), true)

	var crown := _ring_out(outline, -CG_SETBACK)
	var crown_wall := _ring_out(crown, -CG_FIELD)
	var kerb_inner := _ring_out(crown, -0.26)
	var roof_y := _g + CG_DECK
	_prism(crown, roof_y - 0.36, _g + 34.0, CG_CONCRETE, Color.TRANSPARENT, M_STONE)
	_strip(crown_wall, crown, roof_y - 0.36, CG_CONCRETE.darkened(0.15), true)
	for i in crown.size():
		var j := (i + 1) % crown.size()
		_wall(kerb_inner[i], kerb_inner[j], roof_y, _g + 34.0, -_out(kerb_inner, kerb_inner[i], kerb_inner[j]),
				CG_CONCRETE.darkened(0.20))
	_strip(kerb_inner, crown, _g + 34.0, CG_CONCRETE)
	_cap(kerb_inner, roof_y, CG_ROOF)
	_cg_roof_objects(south, roof_y)

	for i in outline.size():
		_cg_front_runs(outline, bays, i, south)
		var j := (i + 1) % outline.size()
		var out := _out(outline, outline[i], outline[j])
		_cg_ground(outline[i], outline[j], out)
		var top_bays := bays[i].replace("+", "").replace(" ", "")
		_cg_field(crown_wall[i], crown_wall[j], out, top_bays, false, true, false, false)


## Where two walls, each recessed from its slab edge, meet at a plan corner.
func _cg_corner(ring: PackedVector2Array, i: int, before: float, after: float) -> Vector2:
	var p := ring[i]
	var prev := ring[posmod(i - 1, ring.size())]
	var next := ring[(i + 1) % ring.size()]
	var a := p - _out(ring, prev, p) * before
	var b := p - _out(ring, p, next) * after
	return Geometry2D.line_intersects_line(a, p - prev, b, next - p)


func _cg_depth(run: String) -> float:
	return CG_BALCONY if run.begins_with("+") else CG_FIELD


func _cg_front_runs(ring: PackedVector2Array, bays: Array[String], i: int, south: bool) -> void:
	var j := (i + 1) % ring.size()
	var a := ring[i]
	var b := ring[j]
	var out := _out(ring, a, b)
	var runs := bays[i].split(" ")
	var previous_runs := bays[posmod(i - 1, bays.size())].split(" ")
	var next_run := bays[j].get_slice(" ", 0)
	var wall_a := _cg_corner(ring, i, _cg_depth(previous_runs[-1]), _cg_depth(runs[0]))
	var wall_end := _cg_corner(ring, j, _cg_depth(runs[-1]), _cg_depth(next_run))
	var street_face := i == 0 or (not south and i == 5)
	var cursor := 0.0
	var units := float(bays[i].replace("+", "").replace(" ", "").length())
	for k in runs.size():
		var run := runs[k]
		var depth := _cg_depth(run)
		var deep := depth == CG_BALCONY
		var rhythm := run.trim_prefix("+")
		var next_cursor := cursor + rhythm.length() / units
		var lip_end := a.lerp(b, next_cursor)
		var wall_b := wall_end if k == runs.size() - 1 else lip_end - out * depth
		_cg_field(wall_a, wall_b, out, rhythm, deep, false, south and i == 0 and not deep, street_face)
		if deep:
			var lip_start := a.lerp(b, cursor)
			var rail_w := kit_front_out(lip_start, lip_end, out)
			var soffit := PackedVector2Array([lip_start, lip_end, wall_b, wall_a])
			kit_face(-CG_GUARD_INSET - 0.02)
			for floor_i in CG_FLOORS:
				var y := _g + CG_FIRST + floor_i * CG_STOREY
				_soffit(soffit, y + CG_STOREY - CG_SLAB, CG_CONCRETE.darkened(0.20))
				kit_railing(CG_GUARD_INSET, rail_w - CG_GUARD_INSET, y, y + 1.02, CG_STEEL, 3.3, 0.045)
		if k < runs.size() - 1:
			wall_a = lip_end - out * _cg_depth(runs[k + 1])
			var reveal_out := (b - a).normalized() * (1.0 if deep else -1.0)
			var reveal_w := kit_front_out(wall_b, wall_a, reveal_out)
			_kquad(0.0, reveal_w, _g + CG_FIRST, _g + CG_TERRACE - CG_SLAB, 0.0, CG_BRICK.darkened(0.15))
		cursor = next_cursor


func _cg_field(a: Vector2, b: Vector2, out: Vector2, rhythm: String, deep: bool, crown: bool,
		insulated: bool, street_face: bool) -> void:
	var width := kit_front_out(a, b, out)
	var floor_y := _g + (CG_TERRACE if crown else CG_FIRST)
	var field_top := _g + (CG_DECK - 0.36 if crown else CG_TERRACE - CG_SLAB)
	var wall := CG_INSULATION if insulated else CG_BRICK.darkened(0.15 if deep else 0.0)
	if crown:
		wall = CG_CONCRETE
	_kquad(0.0, width, floor_y, field_top, 0.0, wall)
	if rhythm == "B":
		return

	var step := width / rhythm.length()
	if not crown and rhythm.length() > 1:
		kit_lesenes(step - 0.22, width - step + 0.22, floor_y, field_top, rhythm.length() - 1, CG_CONCRETE, 0.44)
	if insulated:
		kit_face(0.035)
		kit_joints(0.0, width, floor_y, field_top, 1.27, CG_STOREY, CG_INSULATION)
		kit_face(0.0)

	for k in rhythm.length():
		var letter := rhythm[k if _o.is_equal_approx(a) else rhythm.length() - 1 - k]
		if letter == "B":
			continue
		var u := (k + 0.5) * step
		var french := letter == "F"
		var opening := minf(step * (0.78 if letter == "W" else (0.60 if french else 0.38)), step - 0.46)
		if opening <= 0.12:
			continue
		if crown:
			kit_panes([u], [floor_y + (0.46 if french else 0.67)], opening, 1.15 if french else 0.86, CG_VOID, CG_OPENING_FACE)
			continue
		# Service gives the backing planes stone mode. The slabs interrupt the full-height voids.
		if french or (deep and letter == "W"):
			kit_panes([u], [floor_y], opening, field_top - floor_y, CG_VOID, CG_OPENING_FACE)
		else:
			var sills: Array = []
			for floor_i in CG_FLOORS:
				sills.append(floor_y + floor_i * CG_STOREY + 0.62)
			kit_panes([u], sills, opening, 2.03, CG_VOID, CG_OPENING_FACE)
		if french and not deep and street_face:
			kit_face(0.18)
			for floor_i in CG_FLOORS:
				var y := floor_y + floor_i * CG_STOREY
				kit_railing(u - opening * 0.5, u + opening * 0.5, y, y + 1.03, CG_STEEL, 2.2, 0.04)
			kit_face(0.0)


func _cg_ground(a: Vector2, b: Vector2, out: Vector2) -> void:
	var width := kit_front_out(a, b, out)
	var n := floori(width / 5.2)
	for u: float in _spread(0.33, width - 0.33, n):
		var foot := _ground_under(_lrect(Rect2(u - 0.36, -1.06, 0.72, 0.78))) - 0.4
		_kbox(u - 0.36, u + 0.36, -1.06, -0.28, foot, _g + CG_FIRST - CG_SLAB, CG_CONCRETE)
		_collide_span(_lrect(Rect2(u - 0.36, -1.06, 0.72, 0.78)), foot, _g + CG_FIRST - CG_SLAB)


func _cg_roof_objects(south: bool, roof_y: float) -> void:
	var west := Vector2(-2494.0, -2620.5 if south else -2692.0)
	var east := Vector2(-2450.1, -2608.0 if south else -2686.5)
	for at: Vector2 in [west, east]:
		kit_front(at, at + Vector2.RIGHT)
		_kbox(-1.55, 1.55, -2.15, 2.15, roof_y, roof_y + 1.68, CG_CONCRETE.darkened(0.14))
		kit_face(2.15)
		kit_ledge(-1.60, 1.60, roof_y + 1.40, 0.20, CG_CONCRETE, 0.10)
		kit_face(0.0)
		for k in 3:
			var u := -3.25 + 1.36 * k
			var v := 3.3 + _hash01(u, 5.0) * 1.1
			_kbox(u, u + 1.07, v, v + 0.84, roof_y, roof_y + 0.14, PAL_TIMBER)
			_kbox(u + 0.05, u + 1.02, v + 0.05, v + 0.79, roof_y + 0.14, roof_y + 0.58, CG_BRICK)
		_kbox(2.2, 4.1, -1.3, 0.1, roof_y, roof_y + 0.08, Color("#6f7876"))


func _cg_hoarding(a: Vector2, b: Vector2, street: bool) -> void:
	var length := kit_front(a, b)
	var panel_count := ceili(length / 4.0)
	for i in panel_count:
		var u0 := length * i / panel_count
		var u1 := length * (i + 1) / panel_count
		var middle := (u0 + u1) * 0.5
		var p := _w(middle, 0.0)
		var g: float = map.terrain_height(p.x, p.y)
		_g = g
		var gate := street and i in [17, 18]
		var colour := CG_HOARDING[posmod(i * 7 + i / 3, CG_HOARDING.size())]
		if gate:
			colour = Color("#638278")
		elif street and i == 28:
			colour = Color("#ab4d48")
		_kbox(u0, u1, -0.08, 0.08, g - 0.24, g + 2.2, colour)
		_collide_span(_lrect(Rect2(u0, -0.08, u1 - u0, 0.16)), g - 0.45, g + 2.2)
		if gate:
			kit_face(0.08)
			kit_ledge(u0 + 0.15, u1 - 0.15, g + 0.86, 0.07, CG_STEEL, 0.05)
			kit_face(0.0)
		elif street and i % 6 == 2 and i != 28:
			_kquad(u0 + 0.18, u1 - 0.18, g + 0.26, g + 1.97, 0.12, Color("#c7d2ce"))
			_kquad(u0 + 0.43, u1 - 0.39, g + 0.49, g + 1.04, 0.16, Color("#8c9f9d"))
		if street and not gate:
			for k in 3:
				var s := lerpf(u0, u1, _hash01(i + 0.37, k + 2.0))
				var v := 0.24 + 0.36 * _hash01(k + 0.5, i + 21.0)
				var at := _w(s, v)
				var foot: float = map.terrain_height(at.x, at.y)
				var height := 0.17 + 0.26 * _hash01(s, v)
				_ktri(s - 0.13, foot - 0.06, s + 0.04, foot - 0.06, s - 0.19, foot + height, v, Color("#73794c"))
				_ktri(s - 0.03, foot - 0.06, s + 0.10, foot - 0.06, s + 0.18, foot + height * 0.71, v + 0.035, Color("#818459"))


func _cg_yard(at: Vector2, south: bool) -> void:
	kit_front(at, at + Vector2.RIGHT)
	_g = map.terrain_height(at.x, at.y)
	var keep_roof := _no_roof
	_no_roof = true
	for row in 6:
		for col in 4:
			var u := float(col) * 5.0 - 10.0
			var v := float(row) * 4.0 - 12.0
			var patch := _lrect(Rect2(u, v, 5.0, 4.0))
			var h := _hash01(u, v)
			var pts: Array[Vector3] = []
			for p in patch:
				pts.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.035, p.y))
			var drop := maxf(maxf(pts[0].y, pts[1].y), maxf(pts[2].y, pts[3].y)) - minf(minf(pts[0].y, pts[1].y), minf(pts[2].y, pts[3].y))
			if drop > 0.8:
				continue  # over the edge of the pit a flat patch would hang in the air
			_quad(pts[0], pts[1], pts[2], pts[3], Vector3.UP, CG_SAND.darkened(h * 0.09))
	for pond: Vector2 in [Vector2(-4.0, 4.0), Vector2(3.4, -6.0)]:
		var ring := PackedVector2Array()
		for point: Vector2 in [Vector2(-1.62, -0.44), Vector2(-0.42, -0.75), Vector2(1.32, -0.56),
				Vector2(1.63, 0.02), Vector2(0.67, 0.71), Vector2(-0.9, 0.56)]:
			ring.append(_wl(pond + point))
		_cap(ring, _ground_under(ring) + 0.095, Color("#696e67"))
	_no_roof = keep_roof
	if south:
		var hut := _lrect(Rect2(-6.3, -1.4, 5.2, 2.6))
		var g := _ground_under(hut)
		_kbox(-6.3, -1.1, -1.4, 1.2, g - 0.25, g + 2.2, Color("#888d87"))
		_kbox(-6.41, -0.99, -1.51, 1.31, g + 2.2, g + 2.37, PAL_ROOF_GREY)
		_kquad(-2.43, -1.55, g, g + 1.83, 1.25, PAL_DARK_DOOR)
		_collide_low(hut, 2.37)
	for k in 3:
		var u := 5.1 + _hash01(k, 5.0) * 2.8
		var v := -2.7 + k * 3.35
		var p := _w(u, v)
		var ring := _circle(p, 1.1 + _hash01(k, 0.3) * 0.55, 5)
		var foot := _ground_under(ring)
		_frustum(ring, foot - 0.08, _circle(p + Vector2(0.22, 0.13), 0.52, 5), foot + 0.55,
				CG_ROOF, CG_CONCRETE.darkened(0.13))
