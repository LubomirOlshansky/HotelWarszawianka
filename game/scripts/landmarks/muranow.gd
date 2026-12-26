extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Muranów: POLIN, the monuments,
## Kino Muranów, the Dekalog estate, the Inflancka pools, Pokorna 2. Moved as it was from the one
## big file. landmarks.gd is the class the game makes; every file of game/scripts/landmarks/ is one
## link of its base chain (facade_kit.gd, common.gd, then the areas in the order of landmarks.gd's
## `extends` chain), so code here may use this file, common.gd and the facade kit, never another
## area: a helper two areas need goes to common.gd.


# --- Muzeum Niepodległości, Pałac Przebendowskich ---------------------------------------------

## The GUGiK plan, with u along the front toward the southeast and v out over the entrance.
const MUZEUM_NIEPODLEGLOSCI_O := Vector2(-1345.6, -1259.5)
const MUZEUM_NIEPODLEGLOSCI_U := Vector2(0.624, 0.781)
const MUZEUM_NIEPODLEGLOSCI_HALF := 15.4
const MUZEUM_NIEPODLEGLOSCI_FRONT := 9.6
const MUZEUM_NIEPODLEGLOSCI_BACK := -10.1
const MUZEUM_NIEPODLEGLOSCI_EAVE := 11.2
const MUZEUM_NIEPODLEGLOSCI_BOW := 7.5
const MUZEUM_NIEPODLEGLOSCI_BOW_EAVE := 14.7
const MUZEUM_NIEPODLEGLOSCI_ARC := 11  ## An odd count leaves a flat central bay for the door.
## White walls, grey mouldings, pale painted frames and verdigris from the local 3D Tiles views.
const MUZEUM_NIEPODLEGLOSCI_WALL := Color("#f3f2ee")
const MUZEUM_NIEPODLEGLOSCI_TRIM := Color("#bfc6c4")
const MUZEUM_NIEPODLEGLOSCI_FRAME := Color("#d5dfce")
const MUZEUM_NIEPODLEGLOSCI_ROOF := Color("#c2d1c3")
## Per-storey bay rhythms counted in h045, h225, h135 and h315. See the corresponding spec rows.
const MUZEUM_NIEPODLEGLOSCI_FRONT_BAYS := [[-0.5, 1.55, 1.48, -0.47], [-0.41, 1.55, 1.57, -0.47]]
const MUZEUM_NIEPODLEGLOSCI_GARDEN_BAYS := [[-0.5, 1.57, 1.48, -0.45], [-0.45, 1.55, 1.55, -0.45]]
const MUZEUM_NIEPODLEGLOSCI_BOW_BAYS := [
	[-1, 1, -1, 1, -1, -1, -1, 1, -1, 1, -1],
	[-1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1],
	[-1, -1, -1, 1, -1, 1, -1, 1, -1, -1, -1],
]


## Replace the named LoD2 mass registered by fronts.gd, using one terrain datum for all ranges.
func _build_muzeum_niepodleglosci(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(MUZEUM_NIEPODLEGLOSCI_O, MUZEUM_NIEPODLEGLOSCI_O + MUZEUM_NIEPODLEGLOSCI_U)
	var entrance := _w(0.0, 16.7)
	_g = map.terrain_height(entrance.x, entrance.y)
	_mode = M_STONE
	var foot := _ground_under(outline) - 0.55
	var bow := PackedVector2Array()
	var bow_break := PackedVector2Array()
	for i in MUZEUM_NIEPODLEGLOSCI_ARC + 1:
		var angle := PI * float(i) / MUZEUM_NIEPODLEGLOSCI_ARC
		bow.append(_w(-MUZEUM_NIEPODLEGLOSCI_BOW * cos(angle), MUZEUM_NIEPODLEGLOSCI_FRONT + 6.9 * sin(angle)))
		bow_break.append(_w(-4.4 * cos(angle), 9.75 + 3.95 * sin(angle)))
	_muzeum_niepodleglosci_roofs(bow, bow_break)
	_muzeum_niepodleglosci_shell(bow, foot)
	_muzeum_niepodleglosci_pavilions(foot)
	_muzeum_niepodleglosci_salon(bow, foot)
	_muzeum_niepodleglosci_garden(foot)
	_collide(outline)


## The main range rises behind the recessed links. Its front and rear bays stop at the projections.
func _muzeum_niepodleglosci_shell(bow: PackedVector2Array, foot: float) -> void:
	var half := MUZEUM_NIEPODLEGLOSCI_HALF
	var front := MUZEUM_NIEPODLEGLOSCI_FRONT
	var back := MUZEUM_NIEPODLEGLOSCI_BACK
	var eave := _g + MUZEUM_NIEPODLEGLOSCI_EAVE
	var axis := MUZEUM_NIEPODLEGLOSCI_U
	var origin := MUZEUM_NIEPODLEGLOSCI_O
	kit_front(origin, origin + axis)
	var ring := _urect(-half, half, back, front)
	# One plinth and string course follow the visible perimeter through each recess.
	var perimeter := bow.duplicate()
	perimeter.append_array(_lpoly([
		[15.3, front], [15.3, 12.10], [20.9, 12.10], [20.9, 4.60], [20.2, 4.60],
		[20.2, -4.70], [20.9, -4.70], [20.9, -12.20], [15.3, -12.20], [15.3, back],
		[6.5, back], [6.5, -14.3], [5.05, -14.3], [5.05, -15.7],
		[-5.05, -15.7], [-5.05, -14.3], [-6.5, -14.3], [-6.5, back],
		[-15.3, back], [-15.3, -12.20], [-20.9, -12.20], [-20.9, -4.70], [-20.2, -4.70],
		[-20.2, 4.60], [-20.9, 4.60], [-20.9, 12.10], [-15.3, 12.10], [-15.3, front],
	]))
	var fronts: Array[PackedVector2Array] = [
		PackedVector2Array([_w(-half, front), _w(-MUZEUM_NIEPODLEGLOSCI_BOW, front)]),
		PackedVector2Array([_w(MUZEUM_NIEPODLEGLOSCI_BOW, front), _w(half, front)]),
		PackedVector2Array([_w(half, back), _w(6.5, back)]),
		PackedVector2Array([_w(-6.5, back), _w(-half, back)]),
	]
	var sides: Array[PackedVector2Array] = [
		PackedVector2Array([_w(-half, -4.7), _w(-half, 4.6)]),
		PackedVector2Array([_w(half, 4.6), _w(half, -4.7)]),
	]
	for i in fronts.size():
		var edge := fronts[i]
		var rhythms := MUZEUM_NIEPODLEGLOSCI_FRONT_BAYS if i < 2 else MUZEUM_NIEPODLEGLOSCI_GARDEN_BAYS
		_muzeum_niepodleglosci_elevations(edge[0], edge[1], rhythms, true)
	for edge: PackedVector2Array in sides:
		var width := kit_front(edge[0], edge[1])
		kit_flat(width)
		_muzeum_niepodleglosci_glazing(kit_rhythm(0.0, width, [-0.75, 1.25, 1.3, -0.7]), 6.5, 2.65, 0.52)
	kit_ledge_ring(perimeter, foot, _g + 0.60 - foot, PAL_GREY_GRANITE, 0.13)
	kit_ledge_ring(perimeter, _g + 4.64, 0.22, MUZEUM_NIEPODLEGLOSCI_TRIM, 0.16)
	kit_cornice_ring(ring, eave - 0.29, MUZEUM_NIEPODLEGLOSCI_TRIM, 0.29, 0.32)
	_muzeum_niepodleglosci_weathering(ring, eave)
	_prism(ring, foot, eave, MUZEUM_NIEPODLEGLOSCI_WALL, Color.TRANSPARENT)


## Keep the tall piano nobile and smaller ground-floor pairs at their own centres.
func _muzeum_niepodleglosci_elevations(from: Vector2, to: Vector2, rhythms: Array, formal: bool) -> void:
	var width := kit_front(from, to)
	kit_flat(width)
	var lower := kit_rhythm(0.0, width, rhythms[0])
	var upper := kit_rhythm(0.0, width, rhythms[1])
	if formal:
		for u: float in [0.46, (upper[0] + upper[1]) * 0.5, width - 0.46]:
			kit_pilaster(u, _g + 4.86, _g + 10.45, MUZEUM_NIEPODLEGLOSCI_TRIM, 0.46, 0.15)
		for u in upper:
			_muzeum_niepodleglosci_heads(u, 0.93, 9.22)
	_muzeum_niepodleglosci_glazing(lower, 1.28, 2.55, 0.66)
	_muzeum_niepodleglosci_glazing(upper, 5.54, 3.24, 0.73)


## Vary daylight glass within each group and share the night light through kit_flat.
func _muzeum_niepodleglosci_glazing(bays: Array[float], sill: float, height: float, half: float) -> void:
	for u in bays:
		var phase := fposmod(_w(u, 0.0).dot(Vector2(0.79, 0.43)) * 0.53 + sill * 0.37, 1.0)
		var glass := PAL_GLASS_DARK.darkened(0.025).lerp(PAL_GLASS_DARK.lightened(0.008), phase)
		kit_casements([u], [_g + sill], height, half, MUZEUM_NIEPODLEGLOSCI_FRAME, glass,
				Bars.CROSS, true, MUZEUM_NIEPODLEGLOSCI_TRIM)


## Use small stone heads above the principal windows where the obliques show projecting trim.
func _muzeum_niepodleglosci_heads(u: float, half: float, y: float) -> void:
	kit_pediment(u, half, _g + y, 0.27, MUZEUM_NIEPODLEGLOSCI_TRIM, MUZEUM_NIEPODLEGLOSCI_TRIM, 0.17)


## The two horizontal shadows sit just below the roof frieze and the storey ledge.
func _muzeum_niepodleglosci_weathering(ring: PackedVector2Array, eave: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_shade(0.02, width - 0.02, eave - 0.65, 0.18, MUZEUM_NIEPODLEGLOSCI_WALL)
		kit_shade(0.02, width - 0.02, _g + 4.63, 0.15, MUZEUM_NIEPODLEGLOSCI_WALL)


## Follow the oval with shallow facets. The limestone portico and iron balcony mark its centre.
func _muzeum_niepodleglosci_salon(bow: PackedVector2Array, foot: float) -> void:
	var trim := MUZEUM_NIEPODLEGLOSCI_TRIM
	var eave := _g + MUZEUM_NIEPODLEGLOSCI_BOW_EAVE
	var centre := MUZEUM_NIEPODLEGLOSCI_ARC / 2
	var crown := bow.slice(1, bow.size() - 1)
	kit_cornice_ring(crown, eave - 0.3, trim, 0.3, 0.30)
	kit_ledge_ring(bow.slice(2, bow.size() - 2), _g + 4.98, 0.25, Color("#b1a9a2"), 0.52)
	for i in MUZEUM_NIEPODLEGLOSCI_ARC:
		var a := bow[i]
		var b := bow[i + 1]
		var width := kit_front(a, b)
		var mid := width * 0.5
		kit_flat(width)
		var rhythm := MUZEUM_NIEPODLEGLOSCI_BOW_BAYS
		if rhythm[0][i] > 0:
			_muzeum_niepodleglosci_glazing([mid], 1.28, 2.67, 0.53)
		if rhythm[1][i] > 0:
			_muzeum_niepodleglosci_glazing([mid], 5.75, 4.18, 0.72 if i == centre else 0.55)
			_muzeum_niepodleglosci_heads(mid, 0.93 if i == centre else 0.77, 10.36)
		if rhythm[2][i] > 0:
			_muzeum_niepodleglosci_glazing([mid], 11.64, 1.06, 0.55)
		if i == centre:
			kit_door(mid, _g + 0.39, 3.46, 0.91, trim, Color("#854b3c"), true)
			_kquad(mid - 0.6, mid + 0.6, _g + 3.04, _g + 3.51, 0.10, PAL_GLASS_DARK, M_PAVILION)
			# The slab begins inside the curved wall and rests on four close-set columns.
			kit_face(-0.57)
			kit_balcony(mid, _g + 5.19, 2.54, Balcony.IRON, PAL_IRON, trim, 2.05)
			kit_face(0.0)
			_lbox(mid, 0.37, 2.57, 1.03, foot, _g + 0.38, PAL_WARM_GRANITE)
			for du: float in [-2.03, -1.34, 1.34, 2.03]:
				kit_column(mid + du, 0.88, _g + 0.38, _g + 4.93, trim, 0.21, Order.CORINTHIAN)
		elif rhythm[1][i] < 0 and i > 0 and i < MUZEUM_NIEPODLEGLOSCI_ARC - 1:
			kit_pilaster(mid, _g + 4.86, eave - 0.72, trim, 0.69, 0.19)
		var outer_edge := i == 0 or i == MUZEUM_NIEPODLEGLOSCI_ARC - 1
		var top := _g + MUZEUM_NIEPODLEGLOSCI_EAVE if outer_edge else eave
		if not outer_edge:
			kit_shade(0.03, width - 0.03, eave - 0.66, 0.17, MUZEUM_NIEPODLEGLOSCI_WALL)
		kit_shade(0.03, width - 0.03, _g + 4.63, 0.15, MUZEUM_NIEPODLEGLOSCI_WALL)
		_wall(a, b, foot, top, _b, MUZEUM_NIEPODLEGLOSCI_WALL)
		if outer_edge:
			var high := b if i == 0 else a
			var uv := Vector2(-1.0, -1.0)
			_tri(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(high.x, eave, high.y),
					Vector3(_b.x, 0.0, _b.y), MUZEUM_NIEPODLEGLOSCI_WALL, uv, uv, uv, eave - _g)


## The garden front steps outward to a gabled middle, with a door between the taller bays.
func _muzeum_niepodleglosci_garden(foot: float) -> void:
	var origin := MUZEUM_NIEPODLEGLOSCI_O
	kit_front(origin, origin + MUZEUM_NIEPODLEGLOSCI_U)
	var ring := _lpoly([[6.5, -9.92], [6.5, -14.3], [5.05, -14.3], [5.05, -15.7],
			[-5.05, -15.7], [-5.05, -14.3], [-6.5, -14.3], [-6.5, -9.92]])
	var trim := MUZEUM_NIEPODLEGLOSCI_TRIM
	var eave := _g + MUZEUM_NIEPODLEGLOSCI_BOW_EAVE
	kit_cornice_ring(ring, eave - 0.31, trim, 0.31, 0.33)
	_muzeum_niepodleglosci_weathering(ring, eave)
	for i: int in [0, 6]:
		var return_bays: Array = [[-0.75, 1.6, -0.4], [-0.75, 1.5, -0.45]] if i == 0 else [[-0.4, 1.6, -0.75], [-0.45, 1.5, -0.75]]
		_muzeum_niepodleglosci_elevations(ring[i], ring[i + 1], return_bays, false)
		var return_width := ring[i].distance_to(ring[i + 1])
		_muzeum_niepodleglosci_glazing(kit_rhythm(0.0, return_width, return_bays[1]), 11.36, 0.96, 0.51)
	var width := kit_front(ring[3], ring[4])
	var mid := width * 0.5
	kit_flat(width)
	kit_door(mid, _g + 0.28, 3.72, 0.96, trim, PAL_OAK, true)
	var lower := kit_rhythm(0.0, width, [-0.44, 1.65, -2.0, 1.65, -0.44])
	var upper := kit_rhythm(0.0, width, [-0.44, 1.65, 2.0, 1.65, -0.44])
	_muzeum_niepodleglosci_glazing(lower, 1.28, 2.55, 0.65)
	_muzeum_niepodleglosci_glazing(upper, 5.51, 4.02, 0.73)
	_muzeum_niepodleglosci_glazing(upper, 11.45, 1.14, 0.61)
	for du: float in [-4.55, -1.49, 1.49, 4.55]:
		kit_pilaster(mid + du, _g + 4.86, eave - 0.72, trim, 0.65, 0.19)
	for u in upper:
		_muzeum_niepodleglosci_heads(u, 0.94, 9.95)
	kit_face(-2.0)
	kit_pediment(mid, 5.39, eave, 2.7, trim, MUZEUM_NIEPODLEGLOSCI_ROOF, 2.32)
	_prism(ring, foot, eave, MUZEUM_NIEPODLEGLOSCI_WALL, Color.TRANSPARENT)


## The corner pavilions keep their own short hips. A lower link fills each recessed end wall.
func _muzeum_niepodleglosci_pavilions(foot: float) -> void:
	var origin := MUZEUM_NIEPODLEGLOSCI_O
	var axis := MUZEUM_NIEPODLEGLOSCI_U
	var trim := MUZEUM_NIEPODLEGLOSCI_TRIM
	var roof := MUZEUM_NIEPODLEGLOSCI_ROOF
	var eave := _g + 11.1
	for side: float in [-1.0, 1.0]:
		for v: float in [-8.45, 8.35]:
			kit_front(origin, origin + axis)
			var u := side * 18.1
			var ring := _rect(u, v, 2.8, 3.75)
			var shoulder := _rect(u, v, 2.0, 2.81)
			var crest := _rect(u, v, 0.68, 0.96)
			_frustum(_ring_out(ring, 0.28), eave, shoulder, _g + 13.48, roof)
			_frustum(shoulder, _g + 13.48, crest, _g + 14.83, roof.lightened(0.06))
			_pyramid(crest, _g + 14.83, _g + 15.48, roof)
			var c := _w(u, v)
			_pyramid(_circle(c, 0.18, 6), _g + 15.15, _g + 15.92, roof.darkened(0.18))
			var end := signf(v)
			_muzeum_niepodleglosci_dormers(_w(u, v + end * 3.55), _b * end, 12.22, 0.68)
			_muzeum_niepodleglosci_dormers(_w(u + side * 2.63, v), _a * side, 12.22, 0.68)
			kit_cornice_ring(ring, eave - 0.32, trim, 0.32, 0.31)
			_muzeum_niepodleglosci_weathering(ring, eave)
			var face := 0 if v < 0.0 else 2
			var outside := 3 if side < 0.0 else 1
			_muzeum_niepodleglosci_elevations(ring[(face + 1) % 4], ring[face], [[-0.7, 1.45, -0.7], [-0.7, 1.45, -0.7]], false)
			var width := kit_front(ring[(outside + 1) % 4], ring[outside])
			_muzeum_niepodleglosci_blind(width * 0.5, 1.28, 2.52, 0.62)
			_muzeum_niepodleglosci_blind(width * 0.5, 5.54, 3.23, 0.68)
			_prism(ring, foot, eave, MUZEUM_NIEPODLEGLOSCI_WALL, Color.TRANSPARENT)
		kit_front(origin, origin + axis)
		var u := side * 17.73
		var link := _rect(u, -0.05, 2.47, 4.68)
		var link_eave := _g + 5.51
		_hip(u, -0.05, 2.54, 4.66, link_eave, 0.65, Color("#915751"))
		var i := 3 if side < 0.0 else 1
		var width := kit_front(link[(i + 1) % 4], link[i])
		kit_door(width * 0.5, _g + 0.17, 2.66, 0.71, trim, PAL_DARK_DOOR)
		for x in kit_rhythm(0.0, width, [1.0, -1.55, 1.0]):
			_muzeum_niepodleglosci_blind(x, 1.18, 2.25, 0.56)
		kit_shade(0.03, width - 0.03, link_eave - 0.58, 0.16, MUZEUM_NIEPODLEGLOSCI_WALL)
		kit_cornice_ring(link, link_eave - 0.2, trim, 0.2, 0.16)
		_prism(link, foot, link_eave, MUZEUM_NIEPODLEGLOSCI_WALL, Color.TRANSPARENT)
## Paint the street ends' blind openings as plaster fields with stone hoods.
func _muzeum_niepodleglosci_blind(u: float, sill: float, height: float, half: float) -> void:
	var wall := MUZEUM_NIEPODLEGLOSCI_WALL
	_kquad(u - half - 0.12, u + half + 0.12, _g + sill - 0.11, _g + sill + height + 0.09, 0.046, MUZEUM_NIEPODLEGLOSCI_TRIM)
	_kquad(u - half, u + half, _g + sill, _g + sill + height, 0.075, wall.darkened(0.06))
	_muzeum_niepodleglosci_heads(u, half + 0.22, sill + height + 0.22)


## Fold a round copper hood back into the slope around a small kit sash.
func _muzeum_niepodleglosci_dormers(at: Vector2, out: Vector2, sill: float, scale := 1.0) -> void:
	var save_o := _o
	var save_a := _a
	var save_b := _b
	var save_face := _face
	var save_flat := _flat
	var roof := MUZEUM_NIEPODLEGLOSCI_ROOF
	var along := Vector2(out.y, -out.x)
	kit_front_out(at, at + along, out)
	var radius := 0.68 * scale
	var spring := _g + sill + 0.91 * scale
	var depth := 1.6 * scale
	var body := _rect(0.0, -depth * 0.5, radius, depth * 0.5)
	kit_casements([0.0], [_g + sill], 0.7 * scale, 0.33 * scale, MUZEUM_NIEPODLEGLOSCI_FRAME,
			PAL_GLASS_DARK, Bars.CROSS, false)
	var metal := roof.darkened(0.12)
	_prism(body, _g + sill - 0.75 * scale, spring, metal, Color.TRANSPARENT)
	var toward := Vector3(_b.x, 0.0, _b.y)
	var back := toward * (-depth - 0.09)
	var lip := _w(0.0, 0.0)
	var centre := Vector3(lip.x, spring, lip.y)
	var uv := Vector2(-1.0, -1.0)
	for i in 6:
		var t0 := PI * float(i) / 6.0
		var t1 := PI * float(i + 1) / 6.0
		var aa := _w(-radius * cos(t0), 0.0)
		var bb := _w(-radius * cos(t1), 0.0)
		var a := Vector3(aa.x, spring + radius * 0.73 * sin(t0), aa.y)
		var b := Vector3(bb.x, spring + radius * 0.73 * sin(t1), bb.y)
		_tri(centre, a, b, toward, metal, uv, uv, uv, -1.0)
		var n := (b - a).cross(back).normalized()
		_quad(a, b, b + back, a + back, n if n.y > 0.0 else -n, roof)
	_o = save_o
	_a = save_a
	_b = save_b
	kit_face(save_face)
	kit_flat(save_flat)


## Run a two-pitch roof from the bow to the deep rear hip. Lower transverse roofs meet its sides.
func _muzeum_niepodleglosci_roofs(bow: PackedVector2Array, bow_break: PackedVector2Array) -> void:
	var roof := MUZEUM_NIEPODLEGLOSCI_ROOF
	var upper := roof.lightened(0.075)
	var eave := _g + MUZEUM_NIEPODLEGLOSCI_EAVE
	var shoulder := _g + 18.1
	var high := _g + 21.8
	kit_ledge_ring(bow_break, shoulder - 0.13, 0.11, roof.darkened(0.18), 0.17)
	var front_ridge := _w(0.0, 8.47)
	var back_ridge := _w(0.0, -9.35)
	var low_ring := _ring_out(bow, 0.23)
	# The short ends of the bow cornice fall to the eaves where it meets the side ranges.
	low_ring[0] = bow[0]
	low_ring[-1] = bow[-1]
	low_ring.append(_w(7.5, -10.32))
	low_ring.append(_w(-7.5, -10.32))
	var break_ring := bow_break.duplicate()
	break_ring.append(_w(4.4, -12.85))
	break_ring.append(_w(-4.4, -12.85))
	var rise := func(i: int) -> float:
		return _g + MUZEUM_NIEPODLEGLOSCI_BOW_EAVE if i > 0 and i < bow.size() - 1 else eave
	var point := func(p: Vector2, y: float) -> Vector3:
		return Vector3(p.x, y, p.y)
	var slope := func(a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
		var n := (b - a).cross(c - a).normalized()
		var uv := Vector2(-1.0, -1.0)
		_tri(a, b, c, n if n.y > 0.0 else -n, colour, uv, uv, uv, -1.0)
	for i in low_ring.size():
		var j := (i + 1) % low_ring.size()
		var a: Vector3 = point.call(low_ring[i], rise.call(i))
		var b: Vector3 = point.call(low_ring[j], rise.call(j))
		var c: Vector3 = point.call(break_ring[j], shoulder)
		var d: Vector3 = point.call(break_ring[i], shoulder)
		slope.call(a, b, c, roof)
		slope.call(a, c, d, roof)
		var p: Vector3 = point.call(front_ridge if i < bow.size() else back_ridge, high)
		if i < bow.size() - 1:
			# Match the convex hip to the straight roof planes at the first and last arc edges.
			var d_mid := d.lerp(p, 0.48)
			var c_mid := c.lerp(p, 0.48)
			d_mid.y += 0.37 * sin(PI * float(i) / MUZEUM_NIEPODLEGLOSCI_ARC)
			c_mid.y += 0.37 * sin(PI * float(j) / MUZEUM_NIEPODLEGLOSCI_ARC)
			slope.call(d, c, c_mid, upper)
			slope.call(d, c_mid, d_mid, upper)
			slope.call(d_mid, c_mid, p, upper)
		else:
			slope.call(d, c, p, upper)
		if i == bow.size() - 1:
			slope.call(c, point.call(back_ridge, high), p, upper)
		elif i == low_ring.size() - 1:
			slope.call(c, point.call(front_ridge, high), p, upper)
	for side: float in [-1.0, 1.0]:
		var u := side * 11.25
		var hip := _rect(u - side * 0.7, -0.22, 3.30, 6.45)
		_frustum(_rect(u - side * 0.37, -0.25, 4.78, 10.1), eave, hip, _g + 13.67, roof)
		_frustum(hip, _g + 13.67, _rect(side * 7.45, 0.0, 3.12, 0.18), shoulder, upper, upper)
		for v: float in [-8.02, 7.55]:
			var out := _b * signf(v)
			for pair: float in [10.12, 12.3]:
				_muzeum_niepodleglosci_dormers(_w(side * pair, v), out, 12.8)
		for v: float in [-1.27, 1.09]:
			_muzeum_niepodleglosci_dormers(_w(side * 14.43, v), _a * side, 12.83, 0.92)
		for v: float in [-7.52, -5.06, -2.62, -0.18, 2.31, 4.77, 7.24]:
			_muzeum_niepodleglosci_dormers(_w(side * 2.88, v), _a * side, 19.48, 0.48)
		_ubox(u - 0.44, u + 0.44, -0.55, 0.55, _g + 16.75, _g + 19.26, MUZEUM_NIEPODLEGLOSCI_WALL)
		_lbox(u, 0.0, 0.55, 0.65, _g + 19.26, _g + 19.46, MUZEUM_NIEPODLEGLOSCI_TRIM)
	_hip(0.0, -11.1, 6.77, 3.64, _g + MUZEUM_NIEPODLEGLOSCI_BOW_EAVE, 3.32, roof)
	for i: int in [2, 5, 8]:
		var p := (bow[i] + bow[i + 1]) * 0.5
		var out := (bow[i + 1] - bow[i]).normalized().orthogonal() * -1.0
		_muzeum_niepodleglosci_dormers(p - out * 0.55, out, 15.45, 0.92)
	_pyramid(_circle(front_ridge, 0.19, 8), high - 0.15, high + 0.63, roof.darkened(0.16))


# --- Pałac Mostowskich ----------------------------------------------------------------------

## Southeast front, with positive u along the facade and positive v into the forecourt.
const MOSTOWSKI_O := Vector2(-1720.3, -1304.3)
const MOSTOWSKI_U := Vector2(0.853, -0.522)
const MOSTOWSKI_OUTER := [[0.0, 0.0], [51.1, 0.0], [52.0, -116.2], [0.3, -124.2]]
## Inner eaves from GUGiK. The rear court flares out in front of the skewed rear range.
const MOSTOWSKI_COURTS := [
	[[14.9, -12.6], [37.7, -12.6], [37.8, -37.7], [14.7, -37.3]],
	[[17.0, -47.3], [35.6, -47.7], [35.8, -60.8], [16.9, -60.7]],
	[[15.1, -71.5], [37.2, -71.9], [37.9, -94.5], [42.8, -94.7], [43.1, -99.2],
			[9.9, -104.2], [9.5, -97.3], [14.7, -97.3]],
]
## Ridge points opposite the eaves. The cross ranges share ridge edges between adjacent courts.
const MOSTOWSKI_RIDGE := [[7.4, -6.5], [44.6, -6.5], [44.6, -108.0], [7.4, -115.0]]
const MOSTOWSKI_COURT_RIDGES := [
	[[7.4, -6.5], [44.6, -6.5], [44.6, -42.5], [7.4, -42.5]],
	[[7.4, -42.5], [44.6, -42.5], [44.6, -66.2], [7.4, -66.2]],
	[[7.4, -66.2], [44.6, -66.2], [44.6, -92.0], [44.6, -96.0], [44.6, -108.0],
			[7.4, -115.0], [7.4, -102.0], [7.4, -95.0]],
]
const MOSTOWSKI_EAVE := 13.35
const MOSTOWSKI_RISE := 3.85
const MOSTOWSKI_SHOULDER := 17.75
const MOSTOWSKI_BREAKS := Vector2(13.1, 37.9)
const MOSTOWSKI_FACE := 3.7
## Cream plaster and blue-grey roofing from the daylight views of the two long wings.
const MOSTOWSKI_WALL := Color("#eee3c9")
const MOSTOWSKI_ACCENT := Color("#b5a78d")
const MOSTOWSKI_FRAME := Color("#a39b87")
const MOSTOWSKI_ROOF := Color("#9a9ba2")
const MOSTOWSKI_FRONT_BAYS := [-0.12, 1.04, 1, 1.04, -0.12]
const MOSTOWSKI_SIDE_BAYS := {
	1: [
		-0.28, 1, 1, 1, 1, -0.28, 0.82, 0.82, 0.82, 0.82, -0.24,
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
		-0.24, 0.82, 0.82, 0.82, 0.82, -0.28, 1, 1, 1, 1, -0.3,
	],
	3: [
		-0.28, 1, 1, 1, 1, -0.28, 0.82, 0.82, 0.82, 0.82, -0.24,
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
		-0.24, 0.82, 0.82, 0.82, 0.82, -0.28, 1, 1, 1, 1, -0.3,
	],
}
const MOSTOWSKI_REAR_WING_BAYS := [-0.18, 1.09, 0.94, 0.94, 1.09, -0.18]
const MOSTOWSKI_REAR_CENTRE_BAYS := [1, 1, 1, 1, 1, 1, 1]
const MOSTOWSKI_REAR_GROUND_BAYS := [1, -3.5, 1.5, -3.5, 1]
const MOSTOWSKI_COURT_BAYS := [
	[[1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1]],
	[[1, 1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1, 1], [1, 1, 1, 1]],
	[[1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1], [1], [1], [1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1], [1], [1, 1, 1, 1, 1, 1, 1]],
]

## Replace the mapped palace as one mesh, retaining the open courts in the roof and collision.
func _build_mostowski(site: Dictionary) -> void:
	kit_front(MOSTOWSKI_O, MOSTOWSKI_O + MOSTOWSKI_U)
	var entrance := _w(25.6, 6.0)
	_g = map.terrain_height(entrance.x, entrance.y)
	_mode = M_STONE
	var outline: PackedVector2Array = site["zone"][0]
	var foot := _ground_under(outline) - 0.6
	var outer := _lpoly(MOSTOWSKI_OUTER)
	var courts: Array[PackedVector2Array] = []
	for plan: Array in MOSTOWSKI_COURTS:
		courts.append(_lpoly(plan))
	_mostowski_roofs(outer, courts)
	_mostowski_chimneys()
	_mostowski_shell(outer, courts, foot)
	_mostowski_portico(foot)
	_collide(outline)
	for court: PackedVector2Array in courts:
		_collide(court)


## Follow the portico shoulders, two long streets and the skewed rear with their own bay groups.
func _mostowski_shell(outer: PackedVector2Array, courts: Array[PackedVector2Array], foot: float) -> void:
	var eave := _g + MOSTOWSKI_EAVE
	kit_cornice_ring(outer, eave - 0.35, PAL_CREAM_STONE, 0.35, 0.47)
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var width := kit_front_out(a, b, _out(outer, a, b))
		if i == 2:
			kit_shade(0.03, width - 0.03, eave - 0.76, 0.18, MOSTOWSKI_WALL)
			kit_shade(0.03, width - 0.03, _g + 4.79, 0.18, MOSTOWSKI_WALL)
			for span: Vector2 in [Vector2(0.0, 16.5), Vector2(35.2, width)]:
				var wing := kit_rhythm(span.x, span.y, MOSTOWSKI_REAR_WING_BAYS)
				kit_panes(wing, [_g + 1.06], 1.38, 2.56, PAL_GLASS_DARK)
				kit_panes(wing, [_g + 6.04], 1.38, 2.90, PAL_GLASS_DARK)
				kit_panes(wing, [_g + 10.43], 1.33, 1.8, PAL_GLASS_DARK)
			var centre := kit_rhythm(16.5, 35.2, MOSTOWSKI_REAR_CENTRE_BAYS)
			kit_panes(centre, [_g + 6.04], 1.38, 2.9, PAL_GLASS_DARK)
			kit_panes(centre, [_g + 10.43], 1.33, 1.8, PAL_GLASS_DARK)
			var ground := kit_rhythm(16.5, 35.2, MOSTOWSKI_REAR_GROUND_BAYS)
			kit_panes(ground, [_g + 1.06], 1.38, 2.56, PAL_GLASS_DARK)
			for u in kit_rhythm(16.5, 35.2, [-1, 3.5, -1.5, 3.5, -1]):
				kit_door(u, _g - 0.25, 3.82, 0.9, MOSTOWSKI_ACCENT, PAL_DARK_DOOR)
		else:
			kit_ledge(0.03, width - 0.03, foot, _g + 0.42 - foot, PAL_WARM_GRANITE, 0.09)
			kit_ledge(0.02, width - 0.02, _g + 4.8, 0.22, MOSTOWSKI_ACCENT, 0.15)
			kit_shade(0.03, width - 0.03, eave - 0.76, 0.18, MOSTOWSKI_WALL)
			kit_shade(0.03, width - 0.03, _g + 4.79, 0.18, MOSTOWSKI_WALL)
			if i == 0:
				kit_flat(width)
				for span: Vector2 in [Vector2(0.1, MOSTOWSKI_BREAKS.x), Vector2(MOSTOWSKI_BREAKS.y, width - 0.1)]:
					var bays := kit_rhythm(span.x, span.y, MOSTOWSKI_FRONT_BAYS)
					_mostowski_elevations(bays, bays)
					kit_bands(span.x, span.y, _g + 0.48, _g + 4.7, 0.64, MOSTOWSKI_WALL)
			else:
				kit_flat(width / 5.0)
				var rhythm: Array = MOSTOWSKI_SIDE_BAYS[i]
				var bays := kit_rhythm(0.0, width, rhythm)
				var ground := bays.duplicate()
				if i == 3:
					kit_door(ground[18], _g - 0.18, 3.7, 0.84, MOSTOWSKI_ACCENT, PAL_OAK)
					ground.remove_at(18)
				var attic_arches: Array[Vector2i] = []
				for k in range(4, bays.size() - 4):
					if k < 8 or k >= bays.size() - 8:
						var u := bays[k]
						kit_round_window(_w(u, 0.0), _a, _b, _g + 10.95, _g + 11.41,
								0.52, MOSTOWSKI_ACCENT, PAL_GLASS_DARK)
						attic_arches.append(Vector2i(k, 0))
				_mostowski_elevations(bays, ground, attic_arches)
		_wall(a, b, foot, eave, _b, MOSTOWSKI_WALL)
	for c in courts.size():
		var court := courts[c]
		for i in court.size():
			var a := court[i]
			var b := court[(i + 1) % court.size()]
			var width := kit_front_out(a, b, -_out(court, a, b))
			var bays := kit_rhythm(0.0, width, MOSTOWSKI_COURT_BAYS[c][i])
			var ground := bays.duplicate()
			if i == 2 or (i == 0 and c < 2) or i == 4:
				var u: float = ground.pop_at(ground.size() / 2)
				kit_door(u, _g - 0.25, 4.45, 1.28, PAL_WHITE_STONE, PAL_DARK_DOOR, true)
			kit_panes(ground, [_g + 1.06], 1.38, 2.56, PAL_GLASS_DARK)
			kit_panes(bays, [_g + 6.04], 1.38, 2.90, PAL_GLASS_DARK)
			kit_panes(bays, [_g + 10.43], 1.33, 1.80, PAL_GLASS_DARK)
			_wall(a, b, foot, eave, _b, MOSTOWSKI_WALL)


## Dress the three palace storeys, with shorter two-leaf casements under the eaves.
func _mostowski_elevations(bays: Array[float], ground: Array[float], attic_arches: Array = []) -> void:
	kit_casements(ground, [_g + 1.06], 2.56, 0.73, MOSTOWSKI_FRAME, PAL_GLASS_DARK, Bars.CROSS)
	kit_casements(bays, [_g + 6.04], 2.90, 0.73, MOSTOWSKI_FRAME,
			PAL_GLASS_DARK, Bars.CROSS, true, MOSTOWSKI_ACCENT)
	kit_casements(bays, [_g + 10.43], 1.80, 0.68, MOSTOWSKI_FRAME,
			PAL_GLASS_DARK, Bars.MULLION, true, Color.TRANSPARENT, attic_arches)


## The portico stands on the three-arched podium. The flared kit capitals approximate the Ionic order.
func _mostowski_portico(foot: float) -> void:
	kit_front(MOSTOWSKI_O, MOSTOWSKI_O + MOSTOWSKI_U)
	var trim := PAL_WHITE_STONE
	var g := _g
	var u0 := MOSTOWSKI_BREAKS.x
	var u1 := MOSTOWSKI_BREAKS.y
	var mid := 25.65
	var half := 6.7
	var face := MOSTOWSKI_FACE
	var podium := 6.0
	kit_face(face)
	kit_flat(u1)
	for span: Vector2 in [Vector2(u0 + 0.2, mid - half - 0.2), Vector2(mid + half + 0.2, u1 - 0.2)]:
		var bay := kit_rhythm(span.x, span.y, [1])
		_mostowski_elevations(bay, bay)
	var portico_bays := kit_rhythm(mid - 6.225, mid + 6.225, [1, 1, 1])
	kit_casements(portico_bays, [g + 6.04], 3.1, 0.76, MOSTOWSKI_FRAME,
			PAL_GLASS_DARK, Bars.CROSS, true, MOSTOWSKI_ACCENT)
	kit_casements(portico_bays, [g + 11.2], 1.95, 0.72, MOSTOWSKI_FRAME,
			PAL_GLASS_DARK, Bars.MULLION)
	kit_shade(u0 + 0.03, u1 - 0.03, g + 16.98, 0.18, MOSTOWSKI_WALL)
	kit_shade(u0 + 0.03, u1 - 0.03, g + 4.77, 0.18, MOSTOWSKI_WALL)
	kit_ledge(u0, u1, g + 4.8, 0.23, trim, 0.2)
	kit_cornice(u0 + 0.5, u1 - 0.5, g + 17.40, trim, 0.35, 0.36)
	kit_bands(u0 + 0.1, u1 - 0.1, g + 0.48, g + 4.7, 0.64, MOSTOWSKI_WALL)
	kit_ledge(mid - half, mid + half, g + 16.20, 0.92, trim, 2.46)
	kit_cornice(mid - half + 0.16, mid + half - 0.16, g + 17.15, trim, 0.48, 2.62)
	kit_pediment(mid, 7.04, g + 17.63, 1.96, trim, MOSTOWSKI_ROOF, 2.61, PAL_CREAM_STONE)
	kit_colonnade(19.9, 31.4, 4, 5.1, g + 4.88, g + 16.20, trim, 0.56, Order.CORINTHIAN)
	kit_face(podium)
	kit_ledge(mid - half + 0.02, mid + half - 0.02, foot, g + 0.43 - foot, PAL_WARM_GRANITE, 0.18)
	kit_ledge(mid - half, mid + half, g + 4.61, 0.27, trim, 0.22)
	kit_shade(mid - half + 0.03, mid + half - 0.03, g + 4.60, 0.16, PAL_SANDSTONE)
	kit_bands(mid - half, mid + half, g + 0.48, g + 4.5, 0.64, MOSTOWSKI_WALL)
	kit_face(podium + 0.04)  # clear the rustication with the arch surrounds
	for u in portico_bays:
		var principal := is_equal_approx(u, mid)
		kit_door(u, g - 0.25, 4.45, 1.26 if principal else 0.96, trim, PAL_OAK, true)
		if principal:
			_kquad(u - 0.63, u + 0.63, g + 3.05, g + 3.63, podium + 0.18, PAL_GLASS_DARK, M_PAVILION)
	_ubox(19.0, 32.4, face - 0.1, podium, foot, g + 4.81, PAL_SANDSTONE)
	_prism(_urect(u0, u1, -5.8, face), foot, g + MOSTOWSKI_SHOULDER,
			MOSTOWSKI_WALL, Color.TRANSPARENT, M_STONE)
	_hip(mid - 0.15, -1.05, 12.4, 4.75, g + MOSTOWSKI_SHOULDER, 1.15, MOSTOWSKI_ROOF)


## Join outer hips and court slopes along the same ridges without spanning the courtyards.
func _mostowski_roofs(outer: PackedVector2Array, courts: Array[PackedVector2Array]) -> void:
	var eave := _g + MOSTOWSKI_EAVE
	var top := eave + MOSTOWSKI_RISE
	var eaves: Array[PackedVector2Array] = [_ring_out(outer, 0.20)]
	eaves.append_array(courts)
	var ridges: Array[PackedVector2Array] = [_lpoly(MOSTOWSKI_RIDGE)]
	for plan: Array in MOSTOWSKI_COURT_RIDGES:
		ridges.append(_lpoly(plan))
	for k in eaves.size():
		var lower := eaves[k]
		var upper := ridges[k]
		for i in lower.size():
			var j := (i + 1) % lower.size()
			var corners := PackedVector2Array([lower[i], lower[j], upper[j], upper[i]])
			# The rear court's shoulders make concave slopes in plan. Triangulate there
			# with the same eave and ridge corners as the neighbouring slopes.
			var plan := PackedVector2Array()
			var points: Array[Vector3] = []
			for m in corners.size():
				var p := corners[m]
				plan.append(p - MOSTOWSKI_O)
				points.append(Vector3(p.x, eave if m < 2 else top, p.y))
			var triangles := Geometry2D.triangulate_polygon(plan)
			var uv := Vector2(-1.0, -1.0)
			for m in range(0, triangles.size(), 3):
				var a := points[triangles[m]]
				var b := points[triangles[m + 1]]
				var c := points[triangles[m + 2]]
				var n := (b - a).cross(c - a).normalized()
				_tri(a, b, c, n if n.y > 0.0 else -n, MOSTOWSKI_ROOF, uv, uv, uv, -1.0)


## Pale chimney stacks and caps break the silhouette of the long roofs in the aerial views.
func _mostowski_chimneys() -> void:
	var top := _g + MOSTOWSKI_EAVE + MOSTOWSKI_RISE
	for v: float in [-19.0, -32.0, -55.0, -78.0, -90.0]:
		for u: float in [7.4, 44.6]:
			_lbox(u, v, 0.56, 0.84, top - 0.74, top + 0.8, PAL_CREAM_STONE)
			_lbox(u, v, 0.64, 0.92, top + 0.8, top + 0.98, PAL_PALE_CONCRETE)
	for p: Vector2 in [Vector2(19.2, -111.7), Vector2(34.3, -109.9), Vector2(25.6, -66.2), Vector2(14.8, -42.5)]:
		_lbox(p.x, p.y, 0.96, 0.56, top - 0.75, top + 1.04, PAL_CREAM_STONE)
		_lbox(p.x, p.y, 1.04, 0.64, top + 1.04, top + 1.25, PAL_PALE_CONCRETE)


# --- Hotel Saski, Plac Bankowy ---------------------------------------------------------------

## The named outline with shallow wall offsets removed. The first edge is the square front.
const HOTEL_SASKI_RING := [
	Vector2(-1457.3, -846.4), Vector2(-1456.4, -868.6), Vector2(-1455.7, -872.8),
	Vector2(-1452.6, -877.8), Vector2(-1448.0, -881.1), Vector2(-1442.4, -882.8),
	Vector2(-1396.7, -889.1), Vector2(-1396.2, -886.1), Vector2(-1398.3, -844.1),
]
## GUGiK roof break and court walls. Each shoulder vertex matches an outer eave vertex.
const HOTEL_SASKI_SHOULDER := [
	Vector2(-1449.6, -851.4), Vector2(-1448.7, -868.8), Vector2(-1447.9, -870.8),
	Vector2(-1445.9, -872.9), Vector2(-1443.6, -874.5), Vector2(-1439.1, -875.0),
	Vector2(-1405.0, -880.1), Vector2(-1403.3, -879.7), Vector2(-1404.6, -850.4),
]
const HOTEL_SASKI_COURT := [
	Vector2(-1442.5, -857.5), Vector2(-1442.6, -868.4), Vector2(-1427.8, -870.5),
	Vector2(-1425.8, -872.6), Vector2(-1415.8, -872.4), Vector2(-1409.0, -869.4),
	Vector2(-1409.6, -857.0),
]
const HOTEL_SASKI_EAVE := 16.1
const HOTEL_SASKI_TOP := 20.2
## Cool plaster, grey stone bands and painted sash from the face views, with zinc-grey roofing.
const HOTEL_SASKI_WALL := Color("#f0f0ec")
const HOTEL_SASKI_ACCENT := Color("#b6b2a9")
const HOTEL_SASKI_FRAME := Color("#a0a7a2")
const HOTEL_SASKI_BASE := Color("#8e8b83")
const HOTEL_SASKI_ROOF := Color("#a9b3bf")
## Upper bay axes by shell edge. See docs/landmarks/specs/hotel_saski.md for each face's photo count.
const HOTEL_SASKI_WEST_BAYS := [1.12, 0.89, 1.14, 0.88, 1.15, 0.88, 1.14, 0.89, 1.12, 0.99]
const HOTEL_SASKI_NORTH_BAYS := [
	1.82, -0.20, 1, 1, 1, 1, 1, -0.20, 0.94, 0.94, 1.04, 0.94, 0.94,
	-0.20, 1, 1, 1, 1, 1, -0.20, 1.82,
]
const HOTEL_SASKI_EAST_BAYS := [
	1, 1, 1, -0.28, 0.94, 0.94, 0.94, 1.12, 0.94, 0.94, 0.94, -0.28, 1, 1, 1,
]
const HOTEL_SASKI_SOUTH_BAYS := [1, 1, 1, -10.2, 1, 1, 1]
const HOTEL_SASKI_COURT_BAYS := [
	[1, 1, 1], [1.05, 1, 1, 1.05], [], [1, 1, 1], [1, 1],
	[1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1],
]
## Raised dormers from the top view (31 total). The central north gap leaves room for the pediment.
const HOTEL_SASKI_DORMER_BAYS := {
	0: [-0.42, 1, 1, 1, 1, 1, -0.44],
	2: [1], 3: [1], 4: [1],
	5: [-0.35, 1, -0.60, 1, 1, 1, 1, -5.60, 1, 1, 1, 1, -0.60, 1, -0.35],
	7: [-0.32, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.3],
}
## Palette accents for the north Plac Bankowy apron, Otto Pizzieri summer terrace and evening lights.
const HOTEL_SASKI_APRON := Color("#a8a59e")
const HOTEL_SASKI_STEP := Color("#8c8982")
const HOTEL_SASKI_CANOPY := Color("#ece7dc")
const HOTEL_SASKI_UMBRELLA := Color("#f2f0ea")
const HOTEL_SASKI_PLANTER := Color("#e8e6e0")
const HOTEL_SASKI_BARRIER := Color("#8c4332")
const HOTEL_SASKI_WOOD := Color("#9c6e44")
const HOTEL_SASKI_CHAIR := Color("#c8ab86")
const HOTEL_SASKI_HEDGE := Color("#46643a")
const HOTEL_SASKI_LAMP_WARM := Color("#ffe2a8")
const HOTEL_SASKI_LAMP_WHITE := Color("#fff2d6")
const HOTEL_SASKI_UPLIGHT := Color("#ede8dc")
const HOTEL_SASKI_SIGN_GOLD := Color("#cfa03c")
const HOTEL_SASKI_DECK_H := 0.32

## Replace the full hotel at Plac Bankowy 1 with its courtyard, north stepped apron, summer terrace
## (parody sign OTTO PIZZIERI) and evening architectural lighting.
func _build_hotel_saski(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := PackedVector2Array(HOTEL_SASKI_RING)
	var court := PackedVector2Array(HOTEL_SASKI_COURT)
	var grade := (ring[0] + ring[1]) * 0.5
	_g = map.terrain_height(grade.x, grade.y)
	_mode = M_STONE
	var foot := _ground_under(outline) - 0.6
	kit_flood(FLOOD_SOFT)
	_hotel_saski_shell(ring, foot)
	_flood = false
	_hotel_saski_court(court, foot)
	_hotel_saski_roof(ring, court)
	_hotel_saski_dormers(ring)
	_hotel_saski_apron(ring, foot)
	_hotel_saski_terrace(ring)
	_collide(outline)
	_collide(court)


## Carry the shell courses around the corner and keep the shared south wall mostly blind.
func _hotel_saski_shell(ring: PackedVector2Array, foot: float) -> void:
	var top := _g + HOTEL_SASKI_EAVE
	kit_ledge_ring(ring, _g + 4.8, 0.20, HOTEL_SASKI_ACCENT, 0.16)
	kit_cornice_ring(ring, top - 0.36, HOTEL_SASKI_ACCENT, 0.36, 0.38)
	var ground_wall := HOTEL_SASKI_WALL.lerp(HOTEL_SASKI_ACCENT, 0.24)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", HOTEL_SASKI_EAVE)
		var rhythms: Array = [1]
		match i:
			0: rhythms = HOTEL_SASKI_WEST_BAYS
			5: rhythms = HOTEL_SASKI_NORTH_BAYS
			6: rhythms = []
			7: rhythms = HOTEL_SASKI_EAST_BAYS
			8: rhythms = HOTEL_SASKI_SOUTH_BAYS
		if i == 8:
			var back := kit_rhythm(0.0, width, rhythms)
			kit_panes(back, [_g + 1.05], 1.22, 2.60, PAL_GLASS_DARK)
			kit_panes(back, [_g + 5.96], 1.36, 3.48, PAL_GLASS_DARK)
			kit_panes(back, [_g + 11.55], 1.24, 2.63, PAL_GLASS_DARK)
		else:
			kit_ledge(0.02, width - 0.02, foot, _g + 0.45 - foot, HOTEL_SASKI_BASE, 0.10)
			kit_shade(0.03, width - 0.03, top - 0.77, 0.19, HOTEL_SASKI_WALL)
			kit_shade(0.03, width - 0.03, _g + 4.79, 0.22, ground_wall)
			if not rhythms.is_empty():
				_hotel_saski_elevations(width, i, rhythms, ground_wall)
		_wall(a, b, foot, _g + 4.8, _b, ground_wall)
		_wall(a, b, _g + 4.8, top, _b, HOTEL_SASKI_WALL)


## Alternate arches with narrow openings on the west/NW, dress the 17-bay Plac Bankowy north hero
## front (with warm restaurant/shop glazing, 14 uplit pilasters, 3 balconies, pediment and parody
## sign) and the 13-bay Marszałkowska east front.
func _hotel_saski_elevations(width: float, edge: int, rhythm: Array, ground_wall: Color) -> void:
	var bays := kit_rhythm(0.0, width, rhythm)
	var door := -1
	var door_slot := -1
	match edge:
		0:
			door = 4
			door_slot = 4
		5:
			door = 8
			door_slot = 10
		7:
			door = 6
			door_slot = 7
	var arched := edge < 5
	if arched:
		kit_bands(0.18, width - 0.18, _g + 0.48, _g + 4.68, 0.64, ground_wall)
	var ground := rhythm.duplicate()
	if door_slot >= 0:
		ground[door_slot] = -ground[door_slot]
	var ground_bays := kit_rhythm(0.0, width, ground)
	for u in ground_bays:
		var k := bays.find(u)
		if arched and (edge != 0 or k % 2 == 0):
			kit_round_window(_w(u, 0.043), _a, _b, _g + 0.55, _g + 3.18,
					0.63, HOTEL_SASKI_ACCENT, PAL_GLASS_DARK)
			_kquad(u - 0.031, u + 0.031, _g + 0.55, _g + 3.72, 0.162, HOTEL_SASKI_FRAME)
			_kquad(u - 0.63, u - 0.031, _g + 2.58, _g + 2.64, 0.162, HOTEL_SASKI_FRAME)
			_kquad(u + 0.031, u + 0.63, _g + 2.58, _g + 2.64, 0.162, HOTEL_SASKI_FRAME)
		elif edge == 5 and k >= 1 and k <= 15:
			# North Plac Bankowy ground floor: warm lit Otto Pizzieri bays (1..5), central
			# entrance bays (6, 7, 9, 10) and west boutique windows (11..15).
			var is_entry := k == 7 or k == 9
			var is_rest := k >= 1 and k <= 5
			var glow := Color("#e8b666") if is_rest else (Color("#e5b268") if is_entry else Color("#eed096"))
			_kquad(u - 0.82, u + 0.82, _g + 0.34, _g + 3.68, 0.035, HOTEL_SASKI_ACCENT)
			_kquad(u - 0.68, u + 0.68, _g + 0.42, _g + 3.55, 0.072, HOTEL_SASKI_FRAME)
			kit_lobby(u - 0.60, u + 0.60, 3.45, glow, not is_entry)
			_kquad(u - 0.028, u + 0.028, _g + 0.42, _g + 3.55, 0.155, HOTEL_SASKI_FRAME)
			_kquad(u - 0.60, u + 0.60, _g + 2.52, _g + 2.58, 0.155, HOTEL_SASKI_FRAME)
		elif edge == 7 and k >= 10:
			# East Marszałkowska north-east corner: Otto Pizzieri side windows, lit in evening.
			_kquad(u - 0.80, u + 0.80, _g + 0.60, _g + 3.62, 0.035, HOTEL_SASKI_ACCENT)
			_kquad(u - 0.66, u + 0.66, _g + 0.72, _g + 3.48, 0.072, HOTEL_SASKI_FRAME)
			kit_lobby(u - 0.58, u + 0.58, 3.40, Color("#cfa054"), true)
			_kquad(u - 0.028, u + 0.028, _g + 0.72, _g + 3.48, 0.155, HOTEL_SASKI_FRAME)
		else:
			kit_face(0.054 if arched else 0.0)
			var narrow := edge == 0
			kit_casements([u], [_g + 0.76], 2.34 if narrow else 2.71, 0.44 if narrow else 0.65,
					HOTEL_SASKI_FRAME, PAL_GLASS_DARK, Bars.TEE, true, HOTEL_SASKI_ACCENT)
			kit_face(0.0)
	if door >= 0:
		var u := bays[door]
		kit_face(0.054)
		var base_y := _g + HOTEL_SASKI_DECK_H if edge == 5 else _g - 0.12
		var door_h := 3.74 if edge == 5 else 4.18
		kit_door(u, base_y, door_h, 0.71 if edge == 0 else 0.87,
				HOTEL_SASKI_ACCENT, PAL_DARK_DOOR, edge == 0)
		_kquad(u - 0.51, u + 0.51, _g + 3.02, _g + 3.58, 0.18, Color("#e8b86a"), M_PAVILION)
		kit_face(0.0)
	kit_flat(width / 4.0 if edge == 5 or edge == 7 else width)  # Profile: office_rows
	var half := 0.53 if edge == 0 else (0.54 if edge == 5 else 0.64)
	kit_casements(bays, [_g + 5.96], 3.48, half, HOTEL_SASKI_FRAME, PAL_GLASS_DARK,
			Bars.CROSS, true, HOTEL_SASKI_ACCENT)
	kit_casements(bays, [_g + 11.55], 2.63, half - 0.05, HOTEL_SASKI_FRAME, PAL_GLASS_DARK,
			Bars.CROSS, true, HOTEL_SASKI_ACCENT)
	if edge == 0:
		for k in range(0, bays.size(), 2):
			kit_pediment(bays[k], 0.76, _g + 9.77, 0.24, HOTEL_SASKI_ACCENT,
					HOTEL_SASKI_ACCENT, 0.12)
	elif edge == 5:
		# 14 Corinthian giant pilasters across the 3 risalits (4 east + 6 central + 4 west) + warm
		# amber uplight strips matching the 2019 evening illumination (hotel_saski_night_1..4.jpg).
		var p_col := HOTEL_SASKI_ACCENT.lightened(0.20)
		var pilasters: Array[float] = [
			0.42, 1.02, 3.34, 3.94,
			bays[6] - 1.04, (bays[6] + bays[7]) * 0.5, (bays[7] + bays[8]) * 0.5,
			(bays[8] + bays[9]) * 0.5, (bays[9] + bays[10]) * 0.5, bays[10] + 1.04,
			width - 3.94, width - 3.34, width - 1.02, width - 0.42,
		]
		for pu in pilasters:
			kit_pilaster(pu, _g + 5.13, _g + 15.31, p_col, 0.24, 0.13)
		kit_face(0.05)
		for pu in pilasters:
			kit_edge_line(Vector2(pu, _g + 5.45), Vector2(pu, _g + 10.60), HOTEL_SASKI_UPLIGHT, 0.14)
		kit_face(0.0)
		# Three first-floor stone balustrade balconies: east risalit, central 3-bay, west risalit.
		kit_balcony_run(bays[0] - 1.05, bays[0] + 1.05, _g + 5.91,
				Rail.SOLID, HOTEL_SASKI_ACCENT, HOTEL_SASKI_ACCENT, 0.85)
		kit_balcony_run(bays[7] - 0.88, bays[9] + 0.88, _g + 5.91,
				Rail.SOLID, HOTEL_SASKI_ACCENT, HOTEL_SASKI_ACCENT, 0.92)
		kit_balcony_run(bays[16] - 1.05, bays[16] + 1.05, _g + 5.91,
				Rail.SOLID, HOTEL_SASKI_ACCENT, HOTEL_SASKI_ACCENT, 0.85)
		# Four warm wall lanterns flanking the 3 central arched entrance bays.
		var keep_f := _flood
		_flood = false
		for ku: float in [(bays[6] + bays[7]) * 0.5, (bays[7] + bays[8]) * 0.5,
				(bays[8] + bays[9]) * 0.5, (bays[9] + bays[10]) * 0.5]:
			var lp := _w(ku, 0.26)
			_beam(Vector3(_w(ku, 0.02).x, _g + 3.55, _w(ku, 0.02).y),
					Vector3(lp.x, _g + 3.55, lp.y), 0.04, PAL_IRON, false)
			_pow_box(lp, _a, 0.10, 0.10, _g + 3.24, _g + 3.54,
					HOTEL_SASKI_LAMP_WARM, HOTEL_SASKI_LAMP_WARM, M_LAMP)
		_flood = keep_f
		# Central pediment with circular oculus and cornice LED accents.
		_hotel_saski_north_crown(bays)
		# Parody sign OTTO PIZZIERI centred above the 5 east-wing restaurant bays.
		var s_at := _w(bays[3], -0.18)
		signs.append(["OTTO PIZZIERI", Vector3(s_at.x, _g + 4.08, s_at.y),
				Vector3(_b.x, 0.0, _b.y), 0.26, HOTEL_SASKI_SIGN_GOLD])
	elif edge == 7:
		for k in [2, 9]:
			kit_pilaster((bays[k] + bays[k + 1]) * 0.5, _g + 5.13, _g + 15.31,
					HOTEL_SASKI_ACCENT.lightened(0.20), 0.24, 0.13)
		kit_balcony_run(bays[door - 1] - 0.64, bays[door + 1] + 0.64, _g + 5.91,
				Rail.SOLID, HOTEL_SASKI_ACCENT, HOTEL_SASKI_ACCENT, 0.88)
		# Second OTTO PIZZIERI sign over the north-east Marszałkowska corner bays (Street View h276).
		var es_at := _w(bays[11], -0.18)
		signs.append(["OTTO PIZZIERI", Vector3(es_at.x, _g + 4.02, es_at.y),
				Vector3(_b.x, 0.0, _b.y), 0.22, HOTEL_SASKI_SIGN_GOLD])


## Central triangular pediment with circular oculus over the north 5-bay risalit, plus warm cornice
## uplight bands over the three north risalits (hotel_saski_night_2.jpg, night_3.jpg).
func _hotel_saski_north_crown(bays: Array) -> void:
	var u_mid: float = float(bays[8])
	var hw: float = (float(bays[10]) - float(bays[6])) * 0.5 + 1.15
	var eave := _g + HOTEL_SASKI_EAVE
	kit_face(-2.40)
	kit_pediment(u_mid, hw, eave + 0.03, 2.38, HOTEL_SASKI_WALL, HOTEL_SASKI_ROOF, 2.82)
	kit_face(0.0)
	# Circular oculus on the pediment tympanum (front plane is at v = +0.42).
	var keep_m := _mode
	var keep_f := _flood
	_flood = false
	var n3 := Vector3(_b.x, 0.0, _b.y)
	var oc_y := eave + 1.12
	var oc_rim := _w(u_mid, 0.455)
	var oc_gl := _w(u_mid, 0.485)
	for pass_i in 2:
		var r := 0.62 if pass_i == 0 else 0.44
		var pt := oc_rim if pass_i == 0 else oc_gl
		var col := HOTEL_SASKI_ACCENT if pass_i == 0 else PAL_GLASS_DARK
		_mode = M_STONE
		var c3 := Vector3(pt.x, oc_y, pt.y)
		for s in 8:
			var a0 := TAU * float(s) / 8.0
			var a1 := TAU * float(s + 1) / 8.0
			var p0 := c3 + Vector3(_a.x * cos(a0) * r, sin(a0) * r, _a.y * cos(a0) * r)
			var p1 := c3 + Vector3(_a.x * cos(a1) * r, sin(a1) * r, _a.y * cos(a1) * r)
			_tri(c3, p0, p1, n3, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	# Warm cornice uplight LED accent under the cornice of the 3 risalits.
	kit_face(0.14)
	kit_edge_line(Vector2(0.25, eave - 0.50), Vector2(4.15, eave - 0.50), HOTEL_SASKI_UPLIGHT, 0.16)
	kit_edge_line(Vector2(u_mid - hw + 0.1, eave - 0.50), Vector2(u_mid + hw - 0.1, eave - 0.50),
			HOTEL_SASKI_UPLIGHT, 0.16)
	kit_edge_line(Vector2(_front_w - 4.15, eave - 0.50), Vector2(_front_w - 0.25, eave - 0.50),
			HOTEL_SASKI_UPLIGHT, 0.16)
	kit_face(0.0)
	_mode = keep_m
	_flood = keep_f


## Face the warm brick and stone walls into the open court with aligned rows of flat panes.
func _hotel_saski_court(court: PackedVector2Array, foot: float) -> void:
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		kit_night("office_rows", HOTEL_SASKI_TOP)
		var brick := i > 0 and i < 5
		var wall := PAL_RED_BRICK.lerp(PAL_WARM_GRANITE, 0.34) if brick else PAL_WARM_GRANITE.lightened(0.2)
		var cols := kit_rhythm(0.0, width, HOTEL_SASKI_COURT_BAYS[i])
		var ground_cols := cols
		if i == 0:
			kit_door(cols[0], _g - 0.12, 4.0, 1.15, HOTEL_SASKI_ACCENT, PAL_DARK_DOOR, true)
			ground_cols = kit_rhythm(0.0, width, [-1, 1, 1])
		kit_panes(ground_cols, [_g + 1.05], 1.38, 2.65, PAL_GLASS_STEEL)
		kit_panes(cols, [_g + 5.35, _g + 9.30, _g + 13.20, _g + 16.80],
				1.38, 2.06, PAL_GLASS_STEEL)
		_wall(a, b, foot, _g + HOTEL_SASKI_TOP, _b, wall)


## Join the street hips to a shallow deck around the court, plus the chiller plant and stairheads
## counted on the 2026-12-10 3D Tiles top view.
func _hotel_saski_roof(ring: PackedVector2Array, court: PackedVector2Array) -> void:
	var eaves := _ring_out(ring, 0.29)
	var shoulder := PackedVector2Array(HOTEL_SASKI_SHOULDER)
	var top := _g + HOTEL_SASKI_TOP
	_frustum(eaves, _g + HOTEL_SASKI_EAVE, shoulder, top, HOTEL_SASKI_ROOF)
	_cap_holes(shoulder, [court], top, HOTEL_SASKI_ROOF.lightened(0.06))
	# Rooftop HVAC/chiller enclosure on the north deck and two stairhead bulkheads.
	kit_front_out(ring[5], ring[6], _out(ring, ring[5], ring[6]))
	_pow_box(_w(23.0, -10.5), _a, 4.8, 1.7, top, top + 1.35,
			PAL_PALE_CONCRETE, PAL_ROOF_PALE)
	_pow_box(_w(9.2, -10.2), _a, 1.7, 1.4, top, top + 1.50,
			HOTEL_SASKI_ROOF.darkened(0.18), HOTEL_SASKI_ROOF.darkened(0.10))
	_pow_box(_w(36.0, -9.8), _a, 1.6, 1.3, top, top + 1.45,
			HOTEL_SASKI_ROOF.darkened(0.18), HOTEL_SASKI_ROOF.darkened(0.10))


## Set compact dormers into the west, curved north corner, north and east slopes.
func _hotel_saski_dormers(ring: PackedVector2Array) -> void:
	for i: int in HOTEL_SASKI_DORMER_BAYS:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", HOTEL_SASKI_TOP)
		var front := -1.7
		kit_face(front)
		for u in kit_rhythm(0.0, width, HOTEL_SASKI_DORMER_BAYS[i]):
			var top := _g + 18.42
			kit_casements([u], [_g + 17.35], 0.83, 0.45, HOTEL_SASKI_FRAME,
					PAL_GLASS_DARK, Bars.MULLION, false)
			_prism(_rect(u, front - 0.99, 0.68, 0.99), _g + 16.51, top,
					HOTEL_SASKI_ACCENT, Color.TRANSPARENT, M_STONE)
			_hip(u, front - 1.01, 0.79, 1.12, top, 0.68, HOTEL_SASKI_ROOF)


## Curved 4-step granite Plac Bankowy apron in front of the north facade, with the long low green
## hedge planter on the west half and four classic multi-globe Warsaw street lamp posts.
func _hotel_saski_apron(ring: PackedVector2Array, foot: float) -> void:
	kit_front_out(ring[5], ring[6], _out(ring, ring[5], ring[6]))
	var y_deck := _g + HOTEL_SASKI_DECK_H
	# Four stepped granite tiers, each strictly inset along the outer edges so zero walls overlap.
	var outer_uv := [
		Vector2(-0.4, 0.12), Vector2(-0.4, 5.8), Vector2(2.2, 9.6), Vector2(6.5, 11.4),
		Vector2(11.8, 11.4), Vector2(16.8, 9.5), Vector2(21.2, 6.2),
		Vector2(42.5, 5.6), Vector2(46.2, 3.6), Vector2(46.2, 0.12),
	]
	for t in 4:
		var inset := float(t) * 0.42
		var poly := PackedVector2Array()
		for k in outer_uv.size():
			var uv: Vector2 = outer_uv[k]
			var uu := uv.x
			var vv := uv.y
			if k == 0 or k == outer_uv.size() - 1:
				uu = uv.x + (inset if k == 0 else -inset)
			else:
				vv = maxf(0.55, uv.y - inset)
				if k == 1:
					uu = uv.x + inset
				elif k == outer_uv.size() - 2:
					uu = uv.x - inset
			poly.append(_w(uu, vv))
		var y0 := foot if t == 0 else _g + float(t) * 0.08
		var y1 := _g + float(t + 1) * 0.08
		var top_col := HOTEL_SASKI_APRON if t == 3 else HOTEL_SASKI_APRON.darkened(0.06)
		_prism(kit_ccw(poly), y0, y1, HOTEL_SASKI_STEP, top_col, M_STONE, M_STONE)
	# Long low green hedge planter along the west half of the north apron (Street View h191, h221).
	var hedge_c := _w(32.2, 6.85)
	_pow_box(hedge_c, _a, 8.8, 0.78, foot, _g + 0.22, HOTEL_SASKI_STEP, HOTEL_SASKI_APRON)
	_pow_box(hedge_c, _a, 8.5, 0.62, _g + 0.22, _g + 0.80,
			HOTEL_SASKI_HEDGE.darkened(0.10), HOTEL_SASKI_HEDGE)
	# Four classic black multi-globe Warsaw street lamp posts on the apron deck.
	for lp_uv: Vector2 in [Vector2(2.0, 4.2), Vector2(18.2, 4.4),
			Vector2(27.6, 4.4), Vector2(42.5, 4.0)]:
		var p := _w(lp_uv.x, lp_uv.y)
		_pow_box(p, _a, 0.14, 0.14, y_deck - 0.02, y_deck + 0.68, PAL_IRON, PAL_IRON)
		_beam(Vector3(p.x, y_deck + 0.64, p.y), Vector3(p.x, y_deck + 3.88, p.y), 0.09, PAL_IRON)
		var arm_y := y_deck + 3.45
		for dir: Vector2 in [_a, _b]:
			var q0 := p - dir * 0.50
			var q1 := p + dir * 0.50
			_beam(Vector3(q0.x, arm_y, q0.y), Vector3(q1.x, arm_y, q1.y), 0.05, PAL_IRON, false)
			for side: float in [-1.0, 1.0]:
				var gp := p + dir * (side * 0.46)
				_pow_box(gp, _a, 0.12, 0.12, arm_y + 0.01, arm_y + 0.35,
						HOTEL_SASKI_LAMP_WHITE, HOTEL_SASKI_LAMP_WHITE, M_LAMP)
		_pow_box(p, _a, 0.14, 0.14, y_deck + 3.86, y_deck + 4.28,
				HOTEL_SASKI_LAMP_WHITE, HOTEL_SASKI_LAMP_WHITE, M_LAMP)


## Otto Pizzieri summer terrace on the east half of the north Plac Bankowy apron: 3 cream pitched
## wall canopies, low timber/terracotta barrier, 3 white umbrellas, 4 white square tree planters,
## 12 wooden tables & 24 chairs, and 5 perimeter poles with warm festoon string lights
## (hotel_saski_aerial_terrace.jpg, hotel_saski_night_1.jpg, night_3.jpg).
func _hotel_saski_terrace(ring: PackedVector2Array) -> void:
	kit_front_out(ring[5], ring[6], _out(ring, ring[5], ring[6]))
	var y := _g + HOTEL_SASKI_DECK_H
	# 1. Three cream pitched wall canopies over the inner seating row (bays 1..5).
	for uc: float in [6.3, 10.8, 15.3]:
		for su: float in [-2.05, 2.05]:
			var post := _w(uc + su, 3.25)
			_beam(Vector3(post.x, y - 0.02, post.y), Vector3(post.x, y + 2.48, post.y), 0.06, PAL_IRON)
		_pow_box(_w(uc, 1.85), _a, 2.12, 1.48, y + 2.34, y + 2.48,
				HOTEL_SASKI_CANOPY.darkened(0.08), HOTEL_SASKI_CANOPY)
		_hip(uc, 1.85, 2.16, 1.52, y + 2.48, 0.72, HOTEL_SASKI_CANOPY)
		# Warm under-canopy lighting strip along the wall edge.
		_pow_box(_w(uc, 0.32), _a, 1.90, 0.08, y + 2.30, y + 2.42,
				HOTEL_SASKI_LAMP_WARM, HOTEL_SASKI_LAMP_WARM, M_LAMP)
	# 2. Low terracotta-timber barrier planter along the front of the inner seating row.
	for seg: Vector2 in [Vector2(4.0, 9.6), Vector2(11.9, 17.5)]:
		var mid := _w((seg.x + seg.y) * 0.5, 3.55)
		var hl := (seg.y - seg.x) * 0.5
		_pow_box(mid, _a, hl, 0.24, y - 0.02, y + 0.76, HOTEL_SASKI_BARRIER, HOTEL_SASKI_BARRIER)
		_pow_box(mid, _a, hl - 0.08, 0.16, y + 0.76, y + 0.94,
				HOTEL_SASKI_HEDGE, HOTEL_SASKI_HEDGE.lightened(0.08))
	# 3. Three white hexagonal freestanding umbrellas in the outer terrace row.
	for um: Vector2 in [Vector2(5.4, 6.7), Vector2(10.6, 6.3), Vector2(15.6, 5.7)]:
		var p := _w(um.x, um.y)
		_pow_box(p, _a, 0.24, 0.24, y - 0.02, y + 0.08, PAL_IRON, PAL_IRON)
		_beam(Vector3(p.x, y + 0.06, p.y), Vector3(p.x, y + 2.52, p.y), 0.07, PAL_IRON)
		var rim := _circle(p, 1.55, 6)
		_prism(rim, y + 2.24, y + 2.34, HOTEL_SASKI_UMBRELLA.darkened(0.08),
				Color.TRANSPARENT, M_STONE)
		_pyramid(rim, y + 2.34, y + 2.78, HOTEL_SASKI_UMBRELLA)
	# 4. Four white square planters with compact leafy trees.
	for pl: Vector2 in [Vector2(8.0, 6.8), Vector2(13.1, 6.2), Vector2(6.4, 8.8), Vector2(10.0, 8.7)]:
		var p := _w(pl.x, pl.y)
		_pow_box(p, _a, 0.45, 0.45, y - 0.02, y + 0.70,
				HOTEL_SASKI_PLANTER.darkened(0.06), HOTEL_SASKI_PLANTER)
		_beam(Vector3(p.x, y + 0.66, p.y), Vector3(p.x, y + 1.72, p.y), 0.08, PAL_OAK)
		var cr := _circle(p, 0.62, 6)
		_prism(cr, y + 1.48, y + 2.15, HOTEL_SASKI_HEDGE.darkened(0.06),
				Color.TRANSPARENT, M_STONE)
		_pyramid(cr, y + 2.15, y + 2.78, HOTEL_SASKI_HEDGE.lightened(0.08))
	# 5. Twelve wooden tables and 24 light-wood chairs in two neat rows (inner under canopies, outer
	# under umbrellas).
	var tables: Array[Vector2] = [
		Vector2(5.1, 1.95), Vector2(7.4, 1.95), Vector2(9.7, 1.95),
		Vector2(12.0, 1.95), Vector2(14.3, 1.95), Vector2(16.5, 1.95),
		Vector2(4.5, 5.20), Vector2(6.8, 5.30), Vector2(9.5, 5.15),
		Vector2(11.8, 5.10), Vector2(14.5, 4.95), Vector2(16.6, 4.85),
	]
	for t: Vector2 in tables:
		var p := _w(t.x, t.y)
		_pow_box(p, _a, 0.39, 0.39, y + 0.70, y + 0.75, HOTEL_SASKI_WOOD.darkened(0.10), HOTEL_SASKI_WOOD)
		_beam(Vector3(p.x, y - 0.02, p.y), Vector3(p.x, y + 0.71, p.y), 0.07, PAL_IRON, false)
		for side: float in [-1.0, 1.0]:
			var s := p + _a * (side * 0.64)
			var to := -_a * side
			_pow_box(s, to, 0.19, 0.19, y + 0.42, y + 0.46, HOTEL_SASKI_CHAIR, HOTEL_SASKI_CHAIR)
			_pow_box(s - to * 0.17, to, 0.03, 0.19, y + 0.46, y + 0.84, HOTEL_SASKI_CHAIR, HOTEL_SASKI_CHAIR)
			_beam(Vector3(s.x, y - 0.02, s.y), Vector3(s.x, y + 0.43, s.y), 0.05, HOTEL_SASKI_CHAIR.darkened(0.18), false)
	# 6. Five black perimeter stanchion poles carrying draped warm-amber festoon string lights.
	var poles_uv: Array[Vector2] = [
		Vector2(2.8, 6.2), Vector2(4.8, 9.4), Vector2(9.2, 9.7),
		Vector2(13.8, 8.3), Vector2(17.5, 6.3),
	]
	var tips: Array[Vector3] = []
	for puv in poles_uv:
		var fp := _w(puv.x, puv.y)
		_beam(Vector3(fp.x, y - 0.02, fp.y), Vector3(fp.x, y + 2.95, fp.y), 0.06, PAL_IRON)
		tips.append(Vector3(fp.x, y + 2.91, fp.y))
	for k in tips.size() - 1:
		_pow_festoon(tips[k], tips[k + 1], 0.34, 5)
	var wall_e := _w(3.2, 0.18)
	var wall_w := _w(17.5, 0.18)
	_pow_festoon(Vector3(wall_e.x, y + 3.25, wall_e.y), tips[0], 0.34, 5)
	_pow_festoon(tips[-1], Vector3(wall_w.x, y + 3.25, wall_w.y), 0.34, 5)


# --- Pałac Błękitny (Sky Blue Palace, Senatorska 35/37; spec docs/landmarks/specs/palac_blekitny.md) ---

## Palace frame: origin at SW inner courtyard corner (v23 of landmarks[128]), u NE along the main
## corpus courtyard front (35.8 m), v NW out into the courtyard of honour toward ul. Senatorska.
const PB_O := Vector2(-1313.80, -903.60)
const PB_U := Vector2(0.608901, -0.793247)
const PB_V := Vector2(-0.793247, -0.608901)

const PB_MAIN_EAVE := 10.3
const PB_MAIN_RIDGE := 14.1
const PB_WING_EAVE := 8.8
const PB_WING_RIDGE := 12.3
const PB_NE_RIDGE := 11.8
const PB_LIB_EAVE := 11.0
const PB_LIB_RIDGE := 14.8

## Three colours clearly apart (measured from daylight Street View & Mapillary, mapped to palette).
const PB_WALL := PAL_CREAM_STONE
const PB_GROUND := Color("#d7c4a5")  # PAL_SANDSTONE lightened slightly for rusticated ground floor
const PB_TRIM := Color("#f2f0e8")  # PAL_WHITE_STONE lightened slightly for cornices and portico
const PB_PLINTH := Color("#9d9686")  # PAL_WARM_GRANITE darkened for plinth base
const PB_ROOF := Color("#88b0a1")  # PAL_PATINA_COPPER lightened 16% to match bright verdigris patina
const PB_FRAME := PAL_OAK
const PB_LOBBY_WARM := Color("#f0c47a")
const PB_WATER := Color("#3a4c50")

const PB_MAIN_BAYS := [-0.3, 1, 1, 1, 1, -0.25, 1.15, 1.15, 1.15, -0.25, 1, 1, 1, 1, -0.3]
const PB_WING_LONG_BAYS := [-0.4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.4]
const PB_WING_COURT_BAYS := [-0.35, 1, 1, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, -0.35]
const PB_EAST_MAIN_BAYS := [-0.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.35]
const PB_EAST_PAV_BAYS := [-0.35, 1, 1, 1, -0.35]
const PB_CHAMFER_BAYS := [-0.3, 1, 1.2, 1, -0.3]
const PB_WEST_NW_BAYS := [-0.35, 0.85, 1.0, 0.85, -0.35]
const PB_LIB_SW_BAYS := [-0.45, 1, 1, 1, -0.45]
const PB_LIB_LONG_BAYS := [-0.4, 1, 1, 1, 1, 1, -0.4]


## Convert local palace (u, v) coordinates into world (x, z).
func _pb_pt(u: float, v: float) -> Vector2:
	return PB_O + PB_U * u + PB_V * v


## Build a CCW world ring from an array of [u, v] pairs.
func _pb_ring(coords: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Array in coords:
		out.append(_pb_pt(float(c[0]), float(c[1])))
	return kit_ccw(out)


## Hipped patina-copper roof over a local [u0..u1, v0..v1] rectangle with eaves overhang `ov`.
func _pb_hip_rect(u0: float, u1: float, v0: float, v1: float, eave: float, ridge: float, ov := 0.35) -> void:
	var lu0 := u0 - ov
	var lu1 := u1 + ov
	var lv0 := v0 - ov
	var lv1 := v1 + ov
	var hu := (lu1 - lu0) * 0.5
	var hv := (lv1 - lv0) * 0.5
	var inset := minf(hu, hv) - 0.12
	var base := _pb_ring([[lu0, lv0], [lu1, lv0], [lu1, lv1], [lu0, lv1]])
	var top := _pb_ring([
		[lu0 + inset, lv0 + inset],
		[lu1 - inset, lv0 + inset],
		[lu1 - inset, lv1 - inset],
		[lu0 + inset, lv1 - inset],
	])
	_mode = M_STONE
	_frustum(base, _g + eave, top, _g + ridge, PB_ROOF, PB_ROOF.darkened(0.06))


## Build the entire Pałac Błękitny complex: five copper-roofed wings, courtyard basin and fence.
func _build_palac_blekitny(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var grade := _pb_pt(18.0, 24.0)
	_g = map.terrain_height(grade.x, grade.y)
	_mode = M_STONE
	var foot := _ground_under(outline) - 0.6
	_pb_main_corpus(foot)
	_pb_main_portico(foot)
	_pb_west_wing(foot)
	_pb_east_wing(foot)
	_pb_ne_return(foot)
	_pb_library_pavilion(foot)
	_pb_copper_roofs()
	_pb_courtyard_basin(foot)
	_collide(outline)


## Main 2-storey palace corpus closing the SE side of the courtyard (u = -2.6..37.8, v = -14.8..0.0).
func _pb_main_corpus(foot: float) -> void:
	var ring := _pb_ring([[-2.6, 0.0], [37.8, 0.0], [37.8, -14.8], [-2.6, -14.8]])
	var eave := _g + PB_MAIN_EAVE
	var band := _g + 4.6
	kit_cornice_ring(ring, eave - 0.35, PB_TRIM, 0.35, 0.42)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)  # Profile: public_dark (keeps absolute y so upper floor stays dark)
		var dir_v := out.dot(PB_V)
		var dir_u := out.dot(PB_U)
		if dir_v > 0.8:
			# NW courtyard front: u runs NE->SW across 40.4 m (37.8 -> -2.6); court 36.5..0.0 is u = 1.3..37.8
			var c0 := 1.3
			var c1 := 37.8
			var bays := kit_rhythm(c0, c1, PB_MAIN_BAYS)
			var port_lo := bays[4] - 1.95
			var port_hi := bays[6] + 1.95
			for seg: Vector2 in [Vector2(c0 + 0.15, port_lo - 0.10), Vector2(port_hi + 0.10, c1 - 0.15)]:
				kit_ledge(seg.x, seg.y, foot, _g + 0.55 - foot, PB_PLINTH, 0.10)
				kit_ledge(seg.x, seg.y, band, 0.22, PB_TRIM, 0.16)
				kit_shade(seg.x, seg.y, band - 0.01, 0.18, PB_GROUND)
				kit_bands(seg.x + 0.05, seg.y - 0.05, _g + 0.55, band - 0.15, 0.65, PB_GROUND)
			kit_shade(c0 + 0.40, c1 - 0.40, eave - 0.77, 0.18, PB_WALL)
			# Ground-floor windows flanking the portico (clear of rustication bands)
			var gf_bays: Array = []
			for k in bays.size():
				if k < 4 or k > 6:
					gf_bays.append(bays[k])
			kit_face(0.055)
			kit_casements(gf_bays, [_g + 1.10], 2.55, 0.66, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			# Upper piano nobile: all 11 tall windows + 4 pilasters framing central 3-bay breakfront
			kit_casements(bays, [_g + 5.65], 3.15, 0.68, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_lesenes(port_lo - 0.2, port_hi + 0.2, band + 0.25, eave - 0.98, 4, PB_TRIM, 0.42)
		elif dir_v < -0.8:
			# SE garden front (40.4 m, 11 bays)
			var bays := kit_rhythm(0.0, width, PB_MAIN_BAYS)
			kit_ledge(0.04, width - 0.04, foot, _g + 0.55 - foot, PB_PLINTH, 0.10)
			kit_ledge(0.04, width - 0.04, band, 0.20, PB_TRIM, 0.14)
			kit_shade(0.04, width - 0.04, eave - 0.77, 0.18, PB_WALL)
			kit_casements(bays, [_g + 1.10], 2.50, 0.65, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bays, [_g + 5.65], 3.05, 0.65, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		elif dir_u < -0.8:
			# SW end: u runs NW->SE (v = 0 -> -14.8); exposed garden shoulder is u = 6.5..14.8
			kit_ledge(6.54, width - 0.04, foot, _g + 0.55 - foot, PB_PLINTH, 0.10)
			kit_ledge(6.54, width - 0.04, band, 0.20, PB_TRIM, 0.14)
			var sw_bays := kit_rhythm(6.8, width - 0.3, [-0.3, 1, 1, -0.3])
			kit_casements(sw_bays, [_g + 1.10], 2.50, 0.62, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(sw_bays, [_g + 5.65], 2.95, 0.62, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		_wall(a, b, foot, band, out, PB_GROUND)
		_wall(a, b, band, eave, out, PB_WALL)


## Projecting 4-column Tuscan courtyard portico, balcony terrace, lit entrance doors and roof pediment.
func _pb_main_portico(foot: float) -> void:
	var p0 := _pb_pt(0.0, 0.0)
	var p1 := _pb_pt(35.8, 0.0)
	var width := kit_front_out(p0, p1, PB_V)
	kit_night("public_dark")
	kit_flat(0.0)  # Profile: public_dark
	var mid := width * 0.5
	var hw := 5.6
	var depth := 3.2
	var deck_y := _g + 4.6
	# Steps and podium slab standing cleanly on foot -> _g + 0.56 (clear of wall at v = 0)
	_kbox(mid - hw - 0.55, mid + hw + 0.55, 0.04, depth + 0.55, foot, _g + 0.28, PB_PLINTH)
	_kbox(mid - hw - 0.25, mid + hw + 0.25, 0.04, depth + 0.25, _g + 0.28, _g + 0.56, PB_TRIM.darkened(0.04))
	# Four Tuscan columns carrying the balcony terrace entablature
	kit_colonnade(mid - hw + 0.75, mid + hw - 0.75, 4, depth - 0.45, _g + 0.56, deck_y - 0.48,
			PB_TRIM, 0.34, Order.TUSCAN)
	_kbox(mid - hw + 0.08, mid + hw - 0.08, 0.04, depth - 0.06, deck_y - 0.48, deck_y - 0.19, PB_TRIM)
	# Balcony balustrade terrace over the portico (its slab spans deck_y - 0.18 .. deck_y)
	kit_balcony_run(mid - hw, mid + hw, deck_y, Rail.SOLID, PB_TRIM, PB_TRIM.darkened(0.05), depth)
	# Three entrance doorways behind the portico with closing warm lobby glass
	var door_us := kit_rhythm(mid - 4.4, mid + 4.4, [1, 1.2, 1])
	for k in door_us.size():
		var u := door_us[k]
		var dhw := 0.85 if k == 1 else 0.65
		kit_door(u, _g + 0.56, 3.25, dhw, PB_TRIM, PAL_DARK_DOOR, k == 1)
		kit_lobby(u - dhw * 0.72, u + dhw * 0.72, 3.45, PB_LOBBY_WARM, true)
	# Central triangular pediment crowning the 3-bay breakfront at the main eave
	kit_pediment(mid, hw + 0.35, _g + PB_MAIN_EAVE - 0.02, 2.60, PB_TRIM, PB_ROOF, 0.85, PB_WALL.darkened(0.08))


## West outbuilding (Marszałkowska tram side & NW Plac Bankowy corner) plus SW link to the Library.
func _pb_west_wing(foot: float) -> void:
	var ring := _pb_ring([
		[-2.6, -6.5], [-19.4, -6.5], [-19.4, 3.6], [-15.0, 3.6],
		[-15.0, 48.3], [-9.2, 48.3], [-9.2, 49.0], [0.0, 49.0],
		[0.0, 0.0], [-2.6, 0.0],
	])
	var eave := _g + PB_WING_EAVE
	var band := _g + 4.1
	kit_cornice_ring(ring, eave - 0.32, PB_TRIM, 0.32, 0.36)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)  # Profile: public_dark (keeps absolute y so upper floor stays dark)
		var dir_u := out.dot(PB_U)
		var dir_v := out.dot(PB_V)
		var mid := (a + b) * 0.5
		var mid_u := (mid - PB_O).dot(PB_U)
		var mid_v := (mid - PB_O).dot(PB_V)
		var internal := (dir_u > 0.8 and mid_u < -1.5) or (dir_u < -0.8 and mid_u < -18.0) \
				or (dir_v < -0.8 and mid_v > -1.0)
		if not internal:
			kit_ledge(0.25, width - 0.25, foot, _g + 0.55 - foot, PB_PLINTH, 0.09)
			kit_ledge(0.25, width - 0.25, band, 0.18, PB_TRIM, 0.14)
			kit_shade(0.25, width - 0.25, eave - 0.74, 0.16, PB_WALL)
			kit_shade(0.25, width - 0.25, band - 0.01, 0.16, PB_GROUND)
		if dir_u < -0.8 and width > 40.0:
			# SW Marszałkowska tram hero front (44.7 m, 13 bays, rusticated ground floor)
			kit_bands(0.15, width - 0.15, _g + 0.55, band - 0.15, 0.62, PB_GROUND)
			var bays := kit_rhythm(0.0, width, PB_WING_LONG_BAYS)
			kit_face(0.055)
			kit_casements(bays, [_g + 1.05], 2.25, 0.58, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			kit_casements(bays, [_g + 4.95], 2.45, 0.60, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
		elif dir_u > 0.8 and width > 40.0:
			# NE courtyard face (49.0 m, 13 bays with central arched gateway + lit theatre entrance)
			var bays := kit_rhythm(0.0, width, PB_WING_COURT_BAYS)
			var gf := bays.duplicate()
			var door_u: float = gf.pop_at(6)
			kit_gateway(door_u, _g + 0.10, 2.35, 0.95, PB_TRIM, true)
			kit_lobby(door_u - 0.70, door_u + 0.70, 2.45, PB_LOBBY_WARM, true)
			kit_casements(gf, [_g + 1.05], 2.20, 0.58, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bays, [_g + 4.95], 2.40, 0.58, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		elif dir_v > 0.8 and width > 8.0:
			# NW Plac Bankowy hero front (9.2 m forward half): rusticated + upper triple window + iron balcony
			kit_bands(0.15, width - 0.15, _g + 0.55, band - 0.15, 0.62, PB_GROUND)
			var bays := kit_rhythm(0.0, width, PB_WEST_NW_BAYS)
			kit_face(0.055)
			kit_casements([bays[0], bays[2]], [_g + 1.10], 2.05, 0.58, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			kit_casements(bays, [_g + 4.92], 2.52, 0.62, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, false, PB_TRIM)
			kit_balcony_run(bays[0] - 0.75, bays[2] + 0.75, _g + 4.70, Rail.SCREEN,
					PAL_IRON, PB_TRIM, 0.95)
		elif dir_v > 0.8 and width > 4.0 and mid_v > 40.0:
			# NW recessed 5.8 m half beside Marszałkowska
			kit_bands(0.15, width - 0.15, _g + 0.55, band - 0.15, 0.62, PB_GROUND)
			var bay := kit_rhythm(0.0, width, [-0.4, 1, -0.4])
			kit_face(0.055)
			kit_casements(bay, [_g + 1.10], 2.05, 0.58, PB_FRAME, PAL_GLASS_DARK, Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			kit_casements(bay, [_g + 4.95], 2.45, 0.60, PB_FRAME, PAL_GLASS_DARK, Bars.CROSS, true, PB_TRIM)
		elif dir_v < -0.8 and mid_v < -4.0 and width > 10.0:
			# SE garden face of SW link (16.8 m, 4 bays)
			var bays := kit_rhythm(0.0, width, [-0.4, 1, 1, 1, 1, -0.4])
			kit_casements(bays, [_g + 1.05], 2.20, 0.56, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bays, [_g + 4.95], 2.35, 0.56, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		elif dir_v > 0.8 and mid_v < 10.0 and width > 3.5:
			# NW gap face of SW link (4.4 m, 1 bay)
			var bay := kit_rhythm(0.0, width, [-0.3, 1, -0.3])
			kit_casements(bay, [_g + 1.05], 2.20, 0.56, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bay, [_g + 4.95], 2.35, 0.56, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		_wall(a, b, foot, band, out, PB_GROUND)
		_wall(a, b, band, eave, out, PB_WALL)


## East outbuilding (ul. Senatorska side, chamfered NW corner with balcony, SE cross-pavilion).
func _pb_east_wing(foot: float) -> void:
	var ring := _pb_ring([
		[37.8, -7.1], [47.3, -7.1], [47.3, -0.7], [52.3, -0.7],
		[52.6, 12.6], [50.5, 13.4], [51.4, 41.8], [45.1, 48.8],
		[36.8, 48.7], [36.5, 0.0], [37.8, 0.0],
	])
	var eave := _g + PB_WING_EAVE
	var band := _g + 4.1
	kit_cornice_ring(ring, eave - 0.32, PB_TRIM, 0.32, 0.36)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)  # Profile: public_dark (keeps absolute y so upper floor stays dark)
		var dir_u := out.dot(PB_U)
		var dir_v := out.dot(PB_V)
		var mid := (a + b) * 0.5
		var mid_u := (mid - PB_O).dot(PB_U)
		var mid_v := (mid - PB_O).dot(PB_V)
		var internal := (dir_u < -0.8 and mid_v < 0.0) or (dir_v < -0.8 and mid_v < -5.0) \
				or (dir_v < -0.8 and mid_u < 39.0)
		if not internal and width > 2.5:
			kit_ledge(0.25, width - 0.25, foot, _g + 0.55 - foot, PB_PLINTH, 0.09)
			kit_ledge(0.25, width - 0.25, band, 0.18, PB_TRIM, 0.14)
			kit_shade(0.25, width - 0.25, eave - 0.74, 0.16, PB_WALL)
			kit_shade(0.25, width - 0.25, band - 0.01, 0.16, PB_GROUND)
		if dir_u > 0.8 and width > 24.0:
			# NE Senatorska hero main front (28.4 m, 8 bays, restaurant entrance on ground floor)
			var bays := kit_rhythm(0.0, width, PB_EAST_MAIN_BAYS)
			var gf := bays.duplicate()
			var rest_u: float = gf.pop_at(2)
			kit_door(rest_u, _g + 0.10, 2.95, 0.78, PB_TRIM, PAL_DARK_DOOR, false)
			kit_lobby(rest_u - 0.58, rest_u + 0.58, 2.85, PB_LOBBY_WARM, true)
			kit_casements(gf, [_g + 1.05], 2.25, 0.58, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_casements(bays, [_g + 4.95], 2.45, 0.60, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
		elif dir_u > 0.8 and width > 10.0 and width < 18.0:
			# NE Senatorska projecting SE cross-pavilion (13.3 m, 3 bays)
			var bays := kit_rhythm(0.0, width, PB_EAST_PAV_BAYS)
			kit_casements(bays, [_g + 1.05], 2.25, 0.60, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_casements(bays, [_g + 4.95], 2.45, 0.62, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
		elif dir_u > 0.45 and dir_v > 0.45 and width > 7.0:
			# Chamfered NW Senatorska corner (9.3 m, 3 bays + central iron balcony)
			var bays := kit_rhythm(0.0, width, PB_CHAMFER_BAYS)
			kit_casements(bays, [_g + 1.05], 2.20, 0.56, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_casements(bays, [_g + 4.92], 2.48, 0.60, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, false, PB_TRIM)
			kit_balcony_run(bays[1] - 1.35, bays[1] + 1.35, _g + 4.70, Rail.SCREEN,
					PAL_IRON, PB_TRIM, 0.90)
		elif dir_v > 0.8 and width > 6.0:
			# NW courtyard-end face of East Outbuilding (8.3 m, 2 bays)
			var bays := kit_rhythm(0.0, width, [-0.35, 1, 1, -0.35])
			kit_casements(bays, [_g + 1.05], 2.20, 0.58, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_casements(bays, [_g + 4.95], 2.45, 0.58, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
		elif dir_u < -0.8 and width > 40.0:
			# SW courtyard face (48.7 m, 13 bays with central arched gateway + lit door)
			var bays := kit_rhythm(0.0, width, PB_WING_COURT_BAYS)
			var gf := bays.duplicate()
			var door_u: float = gf.pop_at(6)
			kit_gateway(door_u, _g + 0.10, 2.35, 0.95, PB_TRIM, true)
			kit_lobby(door_u - 0.70, door_u + 0.70, 2.45, PB_LOBBY_WARM, true)
			kit_casements(gf, [_g + 1.05], 2.20, 0.58, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bays, [_g + 4.95], 2.40, 0.58, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		_wall(a, b, foot, band, out, PB_GROUND)
		_wall(a, b, band, eave, out, PB_WALL)


## NE return wing extending behind the East Outbuilding and stopping short of the grey-roofed neighbour.
func _pb_ne_return(foot: float) -> void:
	var ring := _pb_ring([[37.8, -15.6], [60.4, -15.6], [60.4, -7.1], [37.8, -7.1]])
	var eave := _g + PB_WING_EAVE - 0.18
	var band := _g + 4.1
	kit_cornice_ring(ring, eave - 0.30, PB_TRIM, 0.30, 0.30)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)  # Profile: public_dark (keeps absolute y so upper floor stays dark)
		var dir_v := out.dot(PB_V)
		if dir_v > 0.8:
			# NW yard face: exposed part is u = 0..13.1 from NE corner (60.4 -> 47.3)
			kit_ledge(0.04, 13.0, foot, _g + 0.55 - foot, PB_PLINTH, 0.09)
			kit_ledge(0.04, 13.0, band, 0.18, PB_TRIM, 0.12)
			var bays := kit_rhythm(0.4, 12.6, [-0.3, 1, 1, 1, -0.3])
			kit_casements(bays, [_g + 1.05], 2.15, 0.55, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_casements(bays, [_g + 4.95], 2.30, 0.55, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
		elif dir_v < -0.8:
			# SE garden face (22.6 m, 6 bays of flat panes)
			kit_ledge(0.04, width - 0.04, foot, _g + 0.55 - foot, PB_PLINTH, 0.09)
			var bays := kit_rhythm(0.4, width - 0.4, [-0.3, 1, 1, 1, 1, 1, 1, -0.3])
			kit_panes(bays, [_g + 1.05], 1.15, 2.15, PAL_GLASS_DARK)
			kit_panes(bays, [_g + 4.95], 1.15, 2.30, PAL_GLASS_DARK)
		_wall(a, b, foot, band, out, PB_GROUND)
		_wall(a, b, band, eave, out, PB_WALL)


## Monumental SW Library pavilion (Biblioteka Ordynacji Zamoyskich) along the Marszałkowska tramway.
func _pb_library_pavilion(foot: float) -> void:
	var ring := _pb_ring([
		[-46.1, -8.2], [-19.4, -8.2], [-19.4, 8.0], [-30.5, 8.0],
		[-30.5, 8.8], [-35.0, 8.8], [-35.0, 8.0], [-46.1, 8.0],
	])
	var eave := _g + PB_LIB_EAVE
	var band := _g + 4.0
	kit_cornice_ring(ring, eave - 0.40, PB_TRIM, 0.40, 0.46)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)  # Profile: public_dark
		var dir_u := out.dot(PB_U)
		var dir_v := out.dot(PB_V)
		if width > 3.5:
			kit_ledge(0.04, width - 0.04, foot, _g + 0.60 - foot, PB_PLINTH, 0.11)
			kit_ledge(0.04, width - 0.04, band, 0.24, PB_TRIM, 0.18)
			kit_shade(0.04, width - 0.04, eave - 0.82, 0.20, PB_WALL)
			kit_shade(0.04, width - 0.04, band - 0.01, 0.20, PB_GROUND)
		if dir_u < -0.8 and width > 14.0:
			# SW Marszałkowska hero front (16.2 m, 3 tall arched pedimented bays + corner quoins)
			kit_bands(0.15, width - 0.15, _g + 0.60, band - 0.15, 0.56, PB_GROUND)
			kit_pilaster(0.45, band + 0.24, eave - 0.84, PB_WALL.lightened(0.06), 0.72, 0.10)
			kit_pilaster(width - 0.45, band + 0.24, eave - 0.84, PB_WALL.lightened(0.06), 0.72, 0.10)
			var bays := kit_rhythm(0.8, width - 0.8, PB_LIB_SW_BAYS)
			kit_face(0.055)
			kit_casements(bays, [_g + 1.15], 1.85, 0.62, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			for u in bays:
				kit_tenement_window(u, _g + 5.10, 2.75, 0.86, PB_FRAME, PB_TRIM,
						Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)
				kit_pediment(u, 1.32, _g + 8.95, 0.68, PB_TRIM, PB_TRIM.darkened(0.10), 0.24)
		elif dir_v > 0.8 and width > 10.0:
			# NW Marszałkowska/court-approach hero face (two 11.1 m wings flanking the 4.5 m risalit)
			kit_bands(0.15, width - 0.15, _g + 0.60, band - 0.15, 0.56, PB_GROUND)
			var bays := kit_rhythm(0.6, width - 0.6, [-0.35, 1, 1, -0.35])
			kit_face(0.055)
			kit_casements(bays, [_g + 1.15], 1.85, 0.62, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			for u in bays:
				kit_tenement_window(u, _g + 5.10, 2.75, 0.86, PB_FRAME, PB_TRIM,
						Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)
				kit_pediment(u, 1.30, _g + 8.95, 0.66, PB_TRIM, PB_TRIM.darkened(0.10), 0.24)
		elif dir_v > 0.8 and width > 4.0 and width < 5.0:
			# NW central risalit (4.5 m, 1 monumental arched pedimented bay)
			kit_bands(0.12, width - 0.12, _g + 0.60, band - 0.15, 0.56, PB_GROUND)
			var u := width * 0.5
			kit_face(0.055)
			kit_casements([u], [_g + 1.15], 1.90, 0.66, PB_FRAME, PAL_GLASS_DARK,
					Bars.CROSS, true, PB_TRIM)
			kit_face(0.0)
			kit_tenement_window(u, _g + 5.10, 2.80, 0.90, PB_FRAME, PB_TRIM,
					Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)
			kit_pediment(u, 1.38, _g + 9.02, 0.72, PB_TRIM, PB_TRIM.darkened(0.10), 0.26)
		elif dir_v < -0.8 and width > 20.0:
			# SE garden front (26.7 m, 5 arched bays)
			var bays := kit_rhythm(0.6, width - 0.6, PB_LIB_LONG_BAYS)
			kit_casements(bays, [_g + 1.15], 1.85, 0.60, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			for u in bays:
				kit_tenement_window(u, _g + 5.10, 2.70, 0.82, PB_FRAME, PB_TRIM,
						Head.ARCH, PAL_GLASS_DARK, Bars.MULLION)
		elif dir_u > 0.8 and width > 14.0:
			# NE face: u runs SE->NW (v = -8.2 -> +8.0); NW shoulder (v = 3.6..8.0) is u = 11.8..16.2
			var u := 14.0
			kit_casements([u], [_g + 1.15], 1.85, 0.60, PB_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
			kit_tenement_window(u, _g + 5.10, 2.70, 0.80, PB_FRAME, PB_TRIM,
					Head.ARCH, PAL_GLASS_DARK, Bars.MULLION)
		_wall(a, b, foot, band, out, PB_GROUND)
		_wall(a, b, band, eave, out, PB_WALL)


## Five hipped blue-green patina copper roofs and 14 chimney stacks counted from the 3D top view.
func _pb_copper_roofs() -> void:
	# 1. Main Corpus hipped roof (10.3 -> 14.1 m)
	_pb_hip_rect(-2.6, 37.8, -14.8, 0.0, PB_MAIN_EAVE, PB_MAIN_RIDGE, 0.38)
	# 2. West Outbuilding main hip (8.8 -> 12.3 m) + SW Link cross-hip (8.8 -> 12.15 m)
	_pb_hip_rect(-15.0, 0.0, -6.5, 48.9, PB_WING_EAVE, PB_WING_RIDGE, 0.35)
	_pb_hip_rect(-19.5, -6.5, -6.5, 3.6, PB_WING_EAVE, PB_WING_RIDGE - 0.15, 0.32)
	# 3. East Outbuilding chamfered hip (8.8 -> 12.3 m) + SE Senatorska cross-pavilion hip (8.8 -> 12.2 m)
	var east_eave := _pb_ring([
		[36.2, -7.4], [50.9, -7.4], [51.75, 41.9], [45.25, 49.15], [36.45, 49.05],
	])
	var east_ridge := _pb_ring([
		[43.6, 0.0], [43.9, 0.0], [43.9, 41.4], [43.75, 41.6], [43.6, 41.4],
	])
	_mode = M_STONE
	_frustum(east_eave, _g + PB_WING_EAVE, east_ridge, _g + PB_WING_RIDGE, PB_ROOF, PB_ROOF.darkened(0.06))
	_pb_hip_rect(43.0, 52.5, -0.7, 12.6, PB_WING_EAVE, PB_WING_RIDGE - 0.12, 0.32)
	# 4. NE Return Wing hipped roof (8.62 -> 11.8 m, slightly under East Outbuilding eave)
	_pb_hip_rect(37.8, 60.4, -15.6, -7.1, PB_WING_EAVE - 0.18, PB_NE_RIDGE, 0.30)
	# 5. SW Library Pavilion hipped roof (11.0 -> 14.8 m)
	_pb_hip_rect(-46.1, -19.4, -8.2, 8.0, PB_LIB_EAVE, PB_LIB_RIDGE, 0.40)
	# 14 chimney stacks along the ridges (seated 1.2 m below ridge so every stack intersects its slope)
	var stacks := [
		# Main Corpus (3)
		[5.5, -8.6, PB_MAIN_RIDGE], [18.0, -8.4, PB_MAIN_RIDGE], [30.5, -8.6, PB_MAIN_RIDGE],
		# West Outbuilding (4)
		[-7.5, 8.5, PB_WING_RIDGE], [-7.5, 19.5, PB_WING_RIDGE],
		[-7.5, 30.5, PB_WING_RIDGE], [-7.5, 40.0, PB_WING_RIDGE],
		# East Outbuilding (4 + 1 SE junction)
		[43.8, 8.0, PB_WING_RIDGE], [43.8, 19.0, PB_WING_RIDGE],
		[43.8, 30.0, PB_WING_RIDGE], [43.8, 39.5, PB_WING_RIDGE],
		[47.5, 4.5, PB_WING_RIDGE - 0.12],
		# Library Pavilion (2)
		[-38.0, -0.1, PB_LIB_RIDGE], [-27.5, -0.1, PB_LIB_RIDGE],
	]
	for st_info: Array in stacks:
		var sp := _pb_pt(float(st_info[0]), float(st_info[1]))
		kit_front(sp, sp + PB_U)
		kit_chimney(0.0, 0.0, _g + float(st_info[2]) - 1.2, 2.25, PAL_CREAM_STONE, 0.85)


## Courtyard paving, octagonal stone basin and NW Senatorska low plinth wall with piers and iron rails.
func _pb_courtyard_basin(foot: float) -> void:
	_mode = M_STONE
	# Paved courtyard forecourt (flush on ground, skirt to foot so never floating)
	var court := _pb_ring([[0.0, 0.0], [36.5, 0.0], [36.8, 48.7], [0.0, 48.7]])
	_prism(court, foot, _g + 0.12, PAL_PALE_CONCRETE.darkened(0.08), PAL_PALE_CONCRETE, M_STONE, M_STONE)
	# Octagonal (chamfered-rectangle) stone basin in courtyard centre (u = 12.0..24.4, v = 20.5..35.5)
	var outer_kerb := _pb_ring([
		[14.2, 20.5], [22.2, 20.5], [24.4, 22.8], [24.4, 33.2],
		[22.2, 35.5], [14.2, 35.5], [12.0, 33.2], [12.0, 22.8],
	])
	var inner_rim := _pb_ring([
		[15.2, 22.0], [21.2, 22.0], [22.8, 23.8], [22.8, 32.2],
		[21.2, 34.0], [15.2, 34.0], [13.6, 32.2], [13.6, 23.8],
	])
	var water := _pb_ring([
		[15.6, 22.5], [20.8, 22.5], [22.2, 24.1], [22.2, 31.9],
		[20.8, 33.5], [15.6, 33.5], [14.2, 31.9], [14.2, 24.1],
	])
	_prism(outer_kerb, foot, _g + 0.34, PB_TRIM.darkened(0.06), Color("#5e724d"), M_STONE, M_STONE)
	# Stone basin rim with recessed open water interior (no overlapping coplanar caps)
	_prism(inner_rim, foot, _g + 0.56, PB_TRIM, Color.TRANSPARENT, M_STONE)
	_cap_holes(inner_rim, [water], _g + 0.56, PB_TRIM.lightened(0.04))
	for i in water.size():
		var wa := water[i]
		var wb := water[(i + 1) % water.size()]
		_wall(wa, wb, _g + 0.38, _g + 0.56, -_out(water, wa, wb), PB_TRIM.darkened(0.10))
	_cap(water, _g + 0.44, PB_WATER)
	# NW Senatorska perimeter low stone wall, six classical piers and wrought-iron fence spans
	kit_front_out(_pb_pt(0.0, 48.6), _pb_pt(36.8, 48.6), PB_V)
	# Four bay spans strictly between the six piers, leaving an open central carriage gate
	var bays_u := [Vector2(0.76, 7.14), Vector2(7.86, 14.46), Vector2(22.34, 28.94), Vector2(29.66, 36.04)]
	for span: Vector2 in bays_u:
		_kbox(span.x, span.y, -0.22, 0.22, foot, _g + 0.72, PB_PLINTH)
		_kbox(span.x, span.y, -0.28, 0.28, _g + 0.72, _g + 0.86, PB_TRIM)
		# Dark iron fence top and bottom horizontal rails plus intermediate stanchions (4 cm proud)
		_kbox(span.x, span.y, -0.03, 0.03, _g + 2.35, _g + 2.45, PAL_IRON)
		_kbox(span.x, span.y, -0.03, 0.03, _g + 1.00, _g + 1.08, PAL_IRON)
		for k in range(1, 4):
			var px := lerpf(span.x, span.y, float(k) / 4.0)
			_kbox(px - 0.05, px + 0.05, -0.07, 0.07, _g + 0.86, _g + 2.48, PAL_IRON)
	# Six square stone piers (two at wing junctions, two intermediate, two tall gate piers)
	for pier_u: float in [0.4, 7.5, 14.9, 21.9, 29.3, 36.4]:
		var tall := is_equal_approx(pier_u, 14.9) or is_equal_approx(pier_u, 21.9)
		var ph := 3.05 if tall else 2.65
		var pw := 0.42 if tall else 0.34
		_kbox(pier_u - pw, pier_u + pw, -pw, pw, foot, _g + ph, PB_TRIM.darkened(0.04))
		_kbox(pier_u - pw - 0.08, pier_u + pw + 0.08, -pw - 0.08, pw + 0.08,
				_g + ph, _g + ph + 0.18, PB_TRIM)


# --- Pokorna 2: the residential tower by Muranów ---------------------------------------------

## Apartamenty Murano (Pokorna 2, on Stawki; site key `pokorna2`) is built by the modern-flats
## builder at the end of this file (2026-11-28; F, 2026-11-01: "Pokorna 2 looks strange, not as
## an apartment": it was one tower under a loggia skin).


# --- Kino Muranów: ul. Generała Andersa 3-7 (Bohdan Lachert, 1950s) -------------------------

## Full rebuild (2026-12-18; spec docs/landmarks/specs/kino_muranow.md, inventory build/km/inventory.md):
## the ~170 m socialist-realist complex on ul. Generała Andersa 3-7: stepped cream arcaded podium
## (OSM 2018, 9 round arches per wing), two grand exterior staircases flanking the projecting cinema
## entrance, two 2-storey cream corner pavilions (South: OSM 7281; North: OSM 10102), cobble terrace
## with white stone balustrades and two fluted columns with dark ball finials, two 4-storey taupe-beige
## residential blocks (OSM 2014 & 2904, 9 paired bays each, flat roofs with 6 chimney clusters), giant
## recessed 3-storey open barrel-vaulted central gate arch with raised attic and flanking recessed
## balcony slots, and the Skwer Batalionu "Wigry" putti fountain and café garden.
## Frame: u along the front (SSE toward al. Solidarności), v out to the square (ENE).
const KM_AT := Vector2(-1661.5, -1209.8)          # inside the podium (OSM 2018)
const KM_NORTH_AT := Vector2(-1698.0, -1224.0)    # inside the north residential block (OSM 2014)
const KM_SOUTH_AT := Vector2(-1671.0, -1173.0)    # inside the south residential block (OSM 2904)
const KM_SOUTH_PAV_AT := Vector2(-1631.0, -1137.2)  # south corner pavilion (OSM 7281)
const KM_NORTH_PAV_AT := Vector2(-1704.3, -1272.9)  # north corner pavilion (OSM 10102)
const KM_O := Vector2(-1653.5, -1212.1)           # cinema front middle (the doors)
const KM_U := Vector2(0.481, 0.876)               # along the front (SSE)
const KM_V := Vector2(0.876, -0.481)              # out to the square (ENE)
## Levels (2026-12-20, F: "the cinema doors are buried"; build/km2/brief.md): `g` is the doors' sill, the
## square's own floor in front of them (map_builder SUNKEN `km_fore_doors`, 8.10 abs); the cinema's roof
## (the landing both side flights and the main flight's foot stand on) is g + KM_ROOF (grid nodes on it
## 13.09-13.13); the upper terrace (wings, the rims behind the side flights, the diagonals, the columns'
## terrace, the arch passage) is g + KM_H (grid 14.54-14.60, the blocks' heights are measured from it).
const KM_H := 6.55                                # upper terrace over the doors' sill (~14.65 m abs)
const KM_ROOF := 5.0                              # cinema roof over the sill (~13.1 m abs)
const KM_PLINTH := 0.9
const KM_RAIL := 1.05                             # terrace balustrade height
const KM_ARCADE_D := 1.6                          # open 3D arcade recess depth
const KM_PAV_TOP := 3.8                           # corner pavilions parapet top over the terrace (~18.45 m abs)
const KM_PAV_DECK := 3.3                          # corner pavilions recessed flat roof deck over the terrace
## The site's own flights (u, v): foot middle, top middle, tread width, OSM way. Their footprints
## (with the parapets) are map_builder SITE_FLIGHTS `kino_muranow`: no other builder draws there.
## Side flights: OSM steps 283 / 94 are their centre lines, the outer parapets OSM lines 3698 / 3697
## (v -1.8 / -2.9), 28 risers each in OSM; built from the local floor at the foot to the cinema roof.
## Main flight: OSM 807, 10 risers, from the roof (v -8.6) up to the upper terrace (v -11.5), about
## 14 m wide on the arch's axis (3D Tiles km_stairs_h241). 282: the forecourt's step up south of the
## cinema (OSM 6 steps and a pram ramp; the floor rises only 0.33 m there, so 3 risers).
const KM_SIDE_N := {"foot": Vector2(-23.5, -5.625), "top": Vector2(-11.8, -5.625), "w": 6.95, "osm": 283}
const KM_SIDE_S := {"foot": Vector2(23.5, -6.475), "top": Vector2(11.8, -6.475), "w": 6.45, "osm": 94}
const KM_MAIN := {"foot": Vector2(0.0, -8.6), "top": Vector2(0.0, -11.3), "w": 14.0, "osm": 807}  # top: the terrace lip's edge
const KM_282 := {"foot": Vector2(20.4, 0.55), "top": Vector2(23.0, 0.55), "w": 3.0, "osm": 282}
const KM_CHEEK := 0.35                            # side flights' outer parapet thickness
const KM_RISER := 0.155                           # wanted riser: the count comes from the rise
const KM_ARCH_U := -0.65                          # arch bridge centerline between OSM 2014 & 2904
const KM_ARCH_FRONT_V := -30.7                    # arch east face (recessed ~3.5 m behind blocks)
const KM_ARCH_BACK_V := -36.5                     # arch west (courtyard) face
const KM_ARCH_HALF := 5.05                        # arch block half width (10.1 m wide, u -5.7..4.4)
const KM_ARCH_R := 2.55                           # giant 3-storey open round arch half-width (5.1 m)
const KM_ARCH_SPRING := 7.2                       # arch springing over terrace (top of Row 2)
const KM_BLOCK_EAVE := 13.7                       # main blocks cornice foot over terrace (~28.3 m abs)
const KM_BLOCK_PARAPET := 14.5                    # main blocks parapet top over terrace (~29.1 m abs)
const KM_BLOCK_ROOF_Y := 13.9                     # flat roof deck over terrace (~28.5 m abs, LoD2 28.4)
const KM_ARCH_ATTIC := 16.0                       # raised east attic over arch (+1.5 m over blocks)
const KM_FOUNT := Vector2(-0.3, 19.2)             # fountain middle (u, v): OSM basin ring
const KM_FOUNT_R := 5.0                           # stone basin radius
const KM_STEP := 0.15
const KM_TREAD := 0.4
const KM_STEPS := 3
const KM_PLAT_R := KM_FOUNT_R + 1.6
const KM_BENCH_MID := Vector2(-1623.8, -1213.9)
const KM_BENCH_DIR := Vector2(-0.49, 0.872)

## Daylight 2025 photo palette (commons_01..15.jpg, build/km/inventory.md).
const KM_WALL := Color("#e5dec8")                 # podium & corner pavilions warm cream plaster
const KM_CORNICE := Color("#ede8dc")              # podium & pavilion cornices
const KM_GREY := Color("#8c8b86")                 # podium grey granite plinth
const KM_TERRACE := Color("#7a756c")              # dark cobble terrace paving (commons_02/10)
const KM_BALUSTER := Color("#ede8dc")             # white stone balustrades & terrace columns
const KM_STEP_STONE := Color("#c9c3b6")           # granite stair treads & fountain steps
const KM_STONE := Color("#c7b9a4")                # gate arch limestone piers & attic
const KM_ARCH_TRIM := Color("#dfd9cc")            # gate arch archivolt & entablature band
const KM_BLOCK_WALL := Color("#b7a590")           # residential blocks warm taupe-beige render
const KM_BLOCK_BASE := Color("#999995")           # residential blocks concrete plinth
const KM_BLOCK_TRIM := Color("#e4dfd5")           # residential surrounds, belt/string courses, cornices
const KM_WIN_FRAME := Color("#f0efe9")            # crisp white window frames
const KM_BLOCK_ROOF := Color("#7e8386")           # flat grey roofing felt/membrane (top.png)
const KM_RED := Color(0.86, 0.13, 0.1)            # MURANÓW neon letters (M_LAMP)
const KM_WHITE := Color(0.96, 0.95, 0.9)          # KINO neon letters (M_LAMP)
const KM_GLASS := Color("#2e3539")                # cinema entrance door glass (M_PAVILION)
const KM_PATINA := Color("#6f9a84")               # fountain green bronze
const KM_WATER := Color("#58798a")
const KM_POSTERS := [[-8.6, -3.1, [Color("#c8582a"), Color("#2f3f6a")]], [3.1, 8.6, [Color("#e9e4d6"), Color("#3f7a4a")]]]
const KM_TABLES := [Vector2(-10.6, 2.6), Vector2(-7.8, 4.2), Vector2(-5.2, 2.8), Vector2(-9.2, 6.0), Vector2(-12.6, 5.0)]
const KM_POSTS := [Vector2(-12.0, 8.2), Vector2(-4.0, 8.6), Vector2(4.5, 8.4), Vector2(11.5, 7.8)]
const KM_TABLE_TOP := Color("#d9d2c4")
const KM_CHAIR := Color("#3a3d40")

## Stepped podium outer terrace plan in (u, v) derived from OSM 2018 (exact 90/45 corners, open stair notches).
## Back edge tucks 1.8 m under the residential blocks (v = -29.0) so it never shares a plane with block faces.
const KM_PODIUM_OUTER := [
	[-85.5, -19.0], [-69.3, -19.0], [-69.3, -15.6], [-30.7, -15.6], [-23.5, -9.1],
	[-11.6, -9.1], [-11.6, -11.5], [11.6, -11.5], [11.6, -9.7], [23.5, -9.7],
	[30.1, -16.8], [68.7, -16.8], [68.7, -21.0], [82.0, -21.0], [82.0, -31.8],
	[75.1, -31.8], [75.1, -29.0], [-76.6, -29.0], [-76.6, -43.5], [-85.5, -43.5],
]
## The cinema's box under its roof (the doors' front at v 0): tucked 0.4 m under the upper podium, which
## reaches 0.2 m over it at u ±11.6 behind the side flights' tops (no two faces in one plane).
const KM_CINEMA_BOX := [[-11.8, -11.9], [11.8, -11.9], [11.8, 0.0], [-11.8, 0.0]]
## Stepped podium masonry body plan: north & south arcaded wings inset by KM_ARCADE_D for 3D open arcades.
const KM_PODIUM_BODY := [
	[-85.5, -19.0], [-69.3, -19.0], [-69.3, -17.2], [-31.4, -17.2], [-23.5, -9.1],
	[-11.6, -9.1], [-11.6, -11.5], [11.6, -11.5], [11.6, -9.7], [23.5, -9.7],
	[30.8, -18.4], [68.7, -18.4], [68.7, -21.0], [82.0, -21.0], [82.0, -31.8],
	[75.1, -31.8], [75.1, -29.0], [-76.6, -29.0], [-76.6, -43.5], [-85.5, -43.5],
]
## Residential block footprints in (u, v) matching OSM 2014 (north) & 2904 (south) with courtyard risalits.
const KM_NORTH_PLAN := [
	[-76.5, -26.5], [-7.0, -27.2], [-7.0, -38.9], [-15.4, -38.9], [-15.4, -37.5],
	[-68.5, -37.5], [-68.5, -38.1], [-77.5, -38.1], [-77.5, -31.8], [-76.5, -31.8],
]
const KM_SOUTH_PLAN := [
	[5.9, -27.4], [75.0, -28.1], [75.0, -38.4], [71.2, -38.4], [71.2, -37.8],
	[14.0, -37.8], [14.0, -39.2], [5.9, -39.2],
]


func _find_kino_muranow() -> void:
	var q := _outline_at(KM_AT)
	if q.size() < 3:
		return
	var north := _outline_at(KM_NORTH_AT)
	var south := _outline_at(KM_SOUTH_AT)
	var south_pav := _outline_at(KM_SOUTH_PAV_AT)
	var north_pav := _outline_at(KM_NORTH_PAV_AT)
	if north.size() < 3 or south.size() < 3:
		push_error("kino_muranow: a residential block outline is missing at KM_NORTH_AT/KM_SOUTH_AT (north %d, south %d corners): re-measure them" % [north.size(), south.size()])
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 0.6, Geometry2D.JOIN_MITER))]
	for poly: PackedVector2Array in [north, south, south_pav, north_pav]:
		if poly.size() >= 3:
			zone.append(_largest(Geometry2D.offset_polygon(poly, 1.0, Geometry2D.JOIN_MITER)))
	var fc := _km(KM_FOUNT.x, KM_FOUNT.y)
	_add_site("kino_muranow", zone)
	if sites.is_empty() or sites[-1]["key"] != "kino_muranow":
		return
	sites[-1]["body"] = q
	sites[-1]["north"] = north
	sites[-1]["south"] = south
	sites[-1]["south_pav"] = south_pav
	sites[-1]["north_pav"] = north_pav
	tree_free.append([fc, KM_PLAT_R + KM_TREAD * (KM_STEPS - 1) + 1.0])


static func _km(u: float, v: float) -> Vector2:
	return KM_O + KM_U * u + KM_V * v


func _km_frame() -> void:
	_o = KM_O
	_a = KM_U
	_b = KM_V
	kit_face(0.0)


func _km_poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for pair: Array in pts:
		out.append(_km(float(pair[0]), float(pair[1])))
	return kit_ccw(out)


## Paired bay rhythm for the 69 m residential block square faces: 9 tight pairs = 18 bays.
const KM_BLOCK_EAST_RHYTHM := [
	-0.45, 1.0, 1.0, -0.95, 1.0, 1.0, -0.95, 1.0, 1.0, -0.95,
	1.0, 1.0, -0.95, 1.0, 1.0, -0.95, 1.0, 1.0, -0.95,
	1.0, 1.0, -0.95, 1.0, 1.0, -0.95, 1.0, 1.0, -0.45,
]


func _build_kino_muranow(site: Dictionary) -> void:
	# The doors' sill: the square's floor just in front of them (SUNKEN `km_fore_doors`), not the
	# grid's slope up the podium (it gave 8.49 and buried two thirds of the glass, 2026-12-20).
	var sill := _km(0.0, 1.0)
	var g := float(map.terrain_height(sill.x, sill.y))
	_g = g
	_mode = M_STONE
	var top := g + KM_H
	var roof := g + KM_ROOF
	var podium_outer := _km_poly(KM_PODIUM_OUTER)
	var podium_body := _km_poly(KM_PODIUM_BODY)
	var north_ring := _km_poly(KM_NORTH_PLAN)
	var south_ring := _km_poly(KM_SOUTH_PLAN)
	var cinema := _km_poly(KM_CINEMA_BOX)
	_km_podium(podium_body, podium_outer, cinema, g, roof, top)
	var flights := _km_stairs(roof, top)
	_km_cinema_front(g, top)
	_km_pavilions(top)
	_km_blocks(north_ring, south_ring, top)
	_km_arch(top)
	_km_terrace_pillars(top)
	_km_fountain()
	_km_garden(g, roof)
	# Colliders: stepped podium, the cinema's box, every flight (the car never climbs one), residential
	# blocks, both corner pavilions, fountain.
	_collide(podium_outer)
	_collide(cinema)
	for plan: PackedVector2Array in flights:
		_collide(kit_ccw(plan))
	_collide(north_ring)
	_collide(south_ring)
	_collide(_km_poly([[68.8, -20.9], [83.3, -20.9], [83.3, -12.8], [68.8, -12.8]]))
	_collide(_km_poly([[-84.2, -18.9], [-69.4, -18.9], [-69.4, -10.8], [-84.2, -10.8]]))
	_collide(_circle(_km(KM_FOUNT.x, KM_FOUNT.y), KM_PLAT_R + KM_TREAD * (KM_STEPS - 1), 16))
	_mode = M_STONE


## Stepped cream podium, the cinema's box under its lower roof, two 9-bay 3D open arcades, terrace
## paving (including through the arch), white stone balustrades along wings/diagonals/links, black iron
## rail over the cinema, and the south/north 1-storey link facades.
func _km_podium(body: PackedVector2Array, outer: PackedVector2Array, cinema: PackedVector2Array, g: float,
		roof: float, top: float) -> void:
	var foot := g - 1.2
	_prism(body, foot, g + KM_PLINTH, KM_GREY, Color.TRANSPARENT, M_STONE)
	_prism(body, g + KM_PLINTH, top - 0.38, KM_WALL, Color.TRANSPARENT, M_STONE)
	var lip := _largest(Geometry2D.offset_polygon(outer, 0.2, Geometry2D.JOIN_MITER))
	_prism(lip, top - 0.38, top, KM_CORNICE, KM_TERRACE, M_STONE, M_STONE)
	# The cinema's box: its plinth, walls and the paved roof the flights land on (no lip: the side
	# flights' top treads meet its edge at roof height).
	_prism(cinema, foot, g + 0.25, KM_GREY, Color.TRANSPARENT, M_STONE)
	_prism(cinema, g + 0.25, roof, KM_WALL, KM_TERRACE, M_STONE, M_STONE)
	# Solid terrace paving floor across the recessed arch forecourt, balcony slots, and open passage.
	_km_frame()
	_ubox(-6.95, 5.85, -32.16, -29.05, top - 0.8, top - 0.03, KM_TERRACE)
	_ubox(KM_ARCH_U - KM_ARCH_R + 0.06, KM_ARCH_U + KM_ARCH_R - 0.06, KM_ARCH_BACK_V + 0.06, -32.20,
			top - 0.8, top - 0.03, KM_TERRACE)
	# Two 9-bay 3D open round-arched arcades on the north and south square wings (commons_07/09).
	for wing: Array in [[_km(-69.2, -15.6), _km(-30.8, -15.6)], [_km(30.2, -16.8), _km(68.6, -16.8)]]:
		var w := kit_front_out(wing[0], wing[1], KM_V)
		kit_open_arcade(0.0, w, foot, top - 0.42, 9, KM_ARCADE_D - 0.05, 1.0, KM_WALL,
				KM_WALL.darkened(0.22), KM_CORNICE, true, true)
		kit_attic(0.3, w - 0.3, top, KM_BALUSTER, KM_RAIL, Attic.BALUSTRADE)
	# Diagonal step-out walls & upper terrace balustrades (south diagonal carries 2 poster frames).
	var diags: Array = [
		[_km(-30.7, -15.6), _km(-23.5, -9.1), false],
		[_km(23.5, -9.7), _km(30.1, -16.8), true],
	]
	for dg: Array in diags:
		var a: Vector2 = dg[0]
		var b: Vector2 = dg[1]
		var out := Vector2(-(b - a).y, (b - a).x).normalized()
		if out.dot(KM_V) < 0.0:
			out = -out
		var w := kit_front_out(a, b, out)
		kit_attic(0.35, w - 0.35, top, KM_BALUSTER, KM_RAIL, Attic.BALUSTRADE)
		if dg[2]:
			# Two large framed cinema poster panels on the south diagonal wall (commons_08), on its own ground.
			var dm := (a + b) * 0.5 + out * 0.6
			var dgnd := float(map.terrain_height(dm.x, dm.y))
			for k in 2:
				var pu := 2.6 + float(k) * 4.2
				_kquad(pu - 1.75, pu + 1.75, dgnd + 1.05, dgnd + 3.85, 0.04, PAL_IRON)
				_kquad(pu - 1.60, pu + 1.60, dgnd + 1.18, dgnd + 3.72, 0.07,
						Color("#9a3d33") if k == 0 else Color("#d9c278"))
				_kquad(pu - 1.2, pu + 1.2, dgnd + 1.45, dgnd + 1.85, 0.10, KM_WHITE)
	# Balustrades along the terrace rim behind both side flights (between diagonals and the cinema),
	# and round the upper terrace's step down to the cinema roof: its short sides over the side
	# flights' landings, and either side of the main flight a low solid parapet (commons_13).
	for edge: Array in [
		[_km(-23.4, -9.1), _km(-11.7, -9.1), KM_V, Attic.BALUSTRADE],
		[_km(11.7, -9.7), _km(23.4, -9.7), KM_V, Attic.BALUSTRADE],
		[_km(-11.6, -11.35), _km(-11.6, -9.25), KM_U, Attic.BALUSTRADE],
		[_km(11.6, -9.85), _km(11.6, -11.35), -KM_U, Attic.BALUSTRADE],
		[_km(-11.6, -11.5), _km(-7.1, -11.5), KM_V, Attic.WALL],
		[_km(7.1, -11.5), _km(11.6, -11.5), KM_V, Attic.WALL],
	]:
		var w := kit_front_out(edge[0], edge[1], edge[2])
		kit_attic(0.2, w - 0.2, top, KM_BALUSTER, KM_RAIL if edge[3] == Attic.BALUSTRADE else 0.9, edge[3])
	# Open black wrought-iron railing round the cinema roof's front (commons_15/17), to the side
	# flights' parapets.
	for edge: Array in [
		[_km(-11.8, 0.0), _km(11.8, 0.0), KM_V],
		[_km(-11.8, -1.8), _km(-11.8, 0.0), -KM_U],
		[_km(11.8, 0.0), _km(11.8, -2.9), KM_U],
	]:
		var w := kit_front_out(edge[0], edge[1], edge[2])
		var rail_v := -0.06
		_kbox(0.0, w, rail_v - 0.04, rail_v + 0.04, roof + 0.88, roof + 0.94, PAL_IRON)
		_kbox(0.0, w, rail_v - 0.03, rail_v + 0.03, roof + 0.12, roof + 0.16, PAL_IRON)
		var posts := maxi(2, roundi(w / 2.2) + 1)
		for k in posts:
			var pu := 0.15 + (w - 0.3) * float(k) / float(posts - 1)
			_kbox(pu - 0.035, pu + 0.035, rail_v - 0.035, rail_v + 0.035, roof, roof + 0.94, PAL_IRON)
	# South 1-storey link wall facing al. Solidarności (commons_05/06): 1 door, 2 barred windows, balustrade.
	var sw := kit_front_out(_km(82.0, -31.8), _km(82.0, -21.0), KM_U)
	kit_night("public_dark")
	kit_bands(0.15, sw - 0.15, g + KM_PLINTH + 0.1, top - 0.5, 0.65, KM_WALL)
	kit_face(0.03)
	kit_door(sw - 1.5, g + 0.05, 3.1, 0.72, KM_CORNICE, PAL_DARK_DOOR, false)  # under the south mound: see the change note
	_kquad(sw - 2.0, sw - 1.0, g + 2.25, g + 2.95, 0.10, KM_GLASS, M_PAVILION)
	kit_casements([2.6, 5.8], [g + 1.15], 1.85, 0.58, PAL_IRON, PAL_GLASS_DARK, Bars.GRID, true, KM_CORNICE)
	kit_face(0.0)
	kit_attic(0.2, sw - 0.2, top, KM_BALUSTER, KM_RAIL, Attic.BALUSTRADE)
	# North 1-storey link wall facing ul. Nowolipie (h135/h180): 4 small windows + balustrade.
	var ng := float(map.terrain_height(_km(-86.5, -31.0).x, _km(-86.5, -31.0).y))
	var nw := kit_front_out(_km(-85.5, -19.0), _km(-85.5, -43.5), -KM_U)
	kit_night("public_dark")
	kit_casements(_spread(2.4, nw - 2.4, 4), [ng + 1.25], 1.7, 0.65, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_CORNICE)
	kit_attic(0.2, nw - 0.2, top, KM_BALUSTER, KM_RAIL, Attic.BALUSTRADE)


## The site's four flights, all from the facade kit's `kit_stair_flight` (2026-12-20: the old private
## boxes stacked 0.41 m risers from under the ground and their rails floated off the treads): the two
## grand side flights from the square up to the cinema roof (OSM 283 north, 94 south, commons_07/08,
## crops c08_stairs), each closed on the square side by a solid parapet whose tall end carries two
## barred windows facing the square; the main flight from the roof up to the columns' terrace (OSM 807)
## between solid parapets with square capped posts at its foot; and flight 282 at the cinema's south
## corner with its pram ramp. Returns each flight's plan for the colliders.
func _km_stairs(roof: float, top: float) -> Array[PackedVector2Array]:
	var plans: Array[PackedVector2Array] = []
	_km_frame()
	for fl: Dictionary in [KM_SIDE_N, KM_SIDE_S]:
		var foot := _km(fl["foot"].x, fl["foot"].y)
		var tip := _km(fl["top"].x, fl["top"].y)
		var y0 := float(map.terrain_height(foot.x, foot.y))
		var n := maxi(2, roundi((roof - y0) / KM_RISER))
		# Seen going up, the square (+v) is on the right of the north flight (it climbs +u) and on the
		# left of the south one; the podium's wall closes the other side.
		var north: bool = float(fl["foot"].x) < 0.0
		var outer := StairSide.PARAPET
		var hw := float(fl["w"]) * 0.5
		var low := minf(y0, float(map.terrain_height(tip.x, tip.y))) - 0.3
		for q: Vector2 in [foot + KM_V * (hw + KM_CHEEK), tip + KM_V * (hw + KM_CHEEK)]:
			low = minf(low, float(map.terrain_height(q.x, q.y)) - 0.3)
		var rec := kit_stair_flight(foot, tip, y0, roof, float(fl["w"]), n, KM_STEP_STONE,
				StairSide.NONE if north else outer, outer if north else StairSide.NONE, 0.95, KM_WALL, low,
				0, 0.9, KM_CHEEK, 0.0, roof)
		rec["site"] = "kino_muranow"
		rec["osm"] = fl["osm"]
		rec["ground_foot"] = true  # its foot stands on the square (check_site_ground.gd)
		plans.append(rec["plan"])
		# Two small barred windows in the parapet's tall end, facing the square (c08_stairs).
		var v_out := float(fl["foot"].y) + hw + KM_CHEEK
		var u_top := float(fl["top"].x)
		var u_foot := float(fl["foot"].x)
		var w := kit_front_out(_km(u_top, v_out), _km(u_foot, v_out), KM_V)
		var from_top := _o.distance_to(_km(u_top, v_out)) < 0.1
		var gw := float(map.terrain_height(_km(u_top - signf(u_top) * 2.5, v_out + 0.5).x,
				_km(u_top - signf(u_top) * 2.5, v_out + 0.5).y))
		kit_face(0.03)
		kit_casements([1.6, 3.3] if from_top else [w - 1.6, w - 3.3], [gw + 1.45], 1.15, 0.42, PAL_IRON,
				PAL_GLASS_DARK, Bars.GRID, true, KM_CORNICE)
		kit_face(0.0)
		_km_frame()
	# The main flight: roof to upper terrace, solid parapets both sides, capped posts at its foot.
	var mf := _km(KM_MAIN["foot"].x, KM_MAIN["foot"].y)
	var mt := _km(KM_MAIN["top"].x, KM_MAIN["top"].y)
	var main := kit_stair_flight(mf, mt, roof, top, float(KM_MAIN["w"]), maxi(2, roundi((top - roof) / KM_RISER)),
			KM_STEP_STONE, StairSide.PARAPET, StairSide.PARAPET, 0.9, KM_BALUSTER, roof - 0.05, 0, 0.9, 0.3, 0.0, top)
	main["site"] = "kino_muranow"
	main["osm"] = KM_MAIN["osm"]
	plans.append(main["plan"])
	_km_frame()
	for side: float in [-1.0, 1.0]:
		var pu := side * (float(KM_MAIN["w"]) * 0.5 + 0.4)
		_ubox(pu - 0.45, pu + 0.45, -8.64, -7.74, roof - 0.02, roof + 1.15, KM_BALUSTER)
		_ubox(pu - 0.52, pu + 0.52, -8.71, -7.67, roof + 1.15, roof + 1.3, KM_CORNICE)
	# Flight 282: the forecourt's step up south of the cinema, closed sides, a pram ramp's channel.
	var sf := _km(KM_282["foot"].x, KM_282["foot"].y)
	var stp := _km(KM_282["top"].x, KM_282["top"].y)
	var sy0 := float(map.terrain_height(sf.x, sf.y))
	var sy1 := float(map.terrain_height(stp.x, stp.y))
	if sy1 - sy0 < 0.1:
		return plans  # a flat forecourt there (a stub map): nothing to step up
	var s282 := kit_stair_flight(sf, stp, sy0, sy1, float(KM_282["w"]), maxi(2, roundi((sy1 - sy0) / 0.11)),
			KM_STEP_STONE, StairSide.CLOSED, StairSide.CLOSED, 0.95, KM_STEP_STONE, minf(sy0, sy1) - 0.2, 0, 0.9,
			0.35, 0.9, sy1)
	s282["site"] = "kino_muranow"
	s282["osm"] = KM_282["osm"]
	s282["ground_foot"] = true
	s282["ground_top"] = true
	plans.append(s282["plan"])
	return plans


## Cinema entrance front (u = -11.8..11.8, v = 0.0): warm glazed entrance doors (M_PAVILION),
## flanking dark-framed parody poster boards under gooseneck lamps, bold red MURANÓW & white KINO.
func _km_cinema_front(g: float, top: float) -> void:
	var n3 := Vector3(KM_V.x, 0.0, KM_V.y)
	var f := 0.06
	var keep := _mode
	# Warm-lit glazed entrance doors (M_PAVILION, 4 leaves + transom).
	_mode = M_PAVILION
	var d0 := _km(-2.4, f)
	var d1 := _km(2.4, f)
	_quad(Vector3(d0.x, g, d0.y), Vector3(d1.x, g, d1.y), Vector3(d1.x, g + 3.1, d1.y), Vector3(d0.x, g + 3.1, d0.y), n3, KM_GLASS,
			Vector2(0, 0), Vector2(4.8, 0), Vector2(4.8, 3.1), Vector2(0, 3.1), 3.1)
	_mode = M_STONE
	for u: float in [-2.4, -1.2, 0.0, 1.2, 2.4]:
		var p := _km(u, f + 0.09)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 3.15, p.y), 0.09, PAL_OAK)
	var h0 := _km(-2.45, f + 0.09)
	var h1 := _km(2.45, f + 0.09)
	for y: float in [3.15, 2.25]:
		_beam(Vector3(h0.x, g + y, h0.y), Vector3(h1.x, g + y, h1.y), 0.09, PAL_OAK)
	# Flanking dark-framed parody poster boards (shapes only, no real films) + gooseneck lamps.
	for board: Array in KM_POSTERS:
		var u0: float = board[0]
		var u1: float = board[1]
		var a := _km(u0, f)
		var b := _km(u1, f)
		_quad(Vector3(a.x, g + 0.95, a.y), Vector3(b.x, g + 0.95, b.y), Vector3(b.x, g + 3.55, b.y), Vector3(a.x, g + 3.55, a.y), n3, PAL_IRON)
		var cols: Array = board[2]
		for k in 2:
			var pu0 := lerpf(u0, u1, k * 0.5) + 0.12
			var pu1 := lerpf(u0, u1, (k + 1) * 0.5) - 0.12
			var p0 := _km(pu0, f + 0.05)
			var p1 := _km(pu1, f + 0.05)
			var col: Color = cols[k]
			_quad(Vector3(p0.x, g + 1.07, p0.y), Vector3(p1.x, g + 1.07, p1.y), Vector3(p1.x, g + 3.43, p1.y), Vector3(p0.x, g + 3.43, p0.y), n3, col)
			var t0 := _km(pu0 + 0.2, f + 0.09)
			var t1 := _km(pu1 - 0.2, f + 0.09)
			_quad(Vector3(t0.x, g + 1.38, t0.y), Vector3(t1.x, g + 1.38, t1.y), Vector3(t1.x, g + 1.68, t1.y), Vector3(t0.x, g + 1.68, t0.y), n3,
					KM_WHITE if col.get_luminance() < 0.5 else PAL_IRON)
			var c := (pu0 + pu1) * 0.5
			var m0 := _km(c - 0.55, f + 0.09)
			var m1 := _km(c + 0.55, f + 0.09)
			_quad(Vector3(m0.x, g + 2.02, m0.y), Vector3(m1.x, g + 2.02, m1.y), Vector3(m1.x, g + 3.12, m1.y), Vector3(m0.x, g + 3.12, m0.y), n3,
					col.lightened(0.35) if col.get_luminance() < 0.5 else col.darkened(0.45))
			var lamp := _km(c, f + 0.35)
			_mode = M_LAMP
			_pow_box(lamp, KM_U, 0.14, 0.1, g + 3.72, g + 3.85, BARGE_BULB, BARGE_BULB, M_LAMP)
			_mode = M_STONE
			var arm := _km(c, f)
			_beam(Vector3(arm.x, g + 3.8, arm.y), Vector3(lamp.x, g + 3.8, lamp.y), 0.04, PAL_IRON, false)
	# Red MURANÓW over the doors and white KINO at both ends (M_LAMP: lit at night).
	_km_word("MURANÓW", -0.3, g + 3.82, 0.90, 0.25, KM_RED, f)
	_km_word("KINO", -9.6, g + 4.02, 0.54, 0.13, KM_WHITE, f)
	_km_word("KINO", 9.6, g + 4.02, 0.54, 0.13, KM_WHITE, f)
	_mode = keep


## 3D block neon lettering centred at u, bottom y, height h, M_LAMP (glows at night).
func _km_word(text: String, u: float, y: float, h: float, sx: float, col: Color, f: float) -> void:
	var sy := h / 7.0
	var width := 0.0
	for ch in text:
		width += (_pow_glyph_w(ch) + 1) * sx
	width -= sx
	var at := u - width * 0.5
	var keep := _mode
	_mode = M_LAMP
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
			var p := _km(2.0 * u - (u0 + u1) * 0.5, f + 0.12)
			_pow_box(p, KM_U, (u1 - u0) * 0.5, 0.1, y + row * sy, y + (row + 1) * sy, col, col.lightened(0.15), M_LAMP)
		at += (_pow_glyph_w(ch) + 1) * sx
	_mode = keep


## Two symmetrical 2-storey cream corner pavilions (South: Stołeczne Centrum Osób Niepełnosprawnych,
## OSM 7281, commons_05/06; North: OSM 10102): rusticated ground floor with 4 barred east windows
## (and 2 display boards on al. Solidarności), belt cornice, smooth upper storey with 8 narrow east
## windows & 4 street-end windows, crowning cornice and recessed flat roof behind low parapet.
func _km_pavilions(top: float) -> void:
	var pavs := [
		[Rect2(68.8, -20.9, 14.5, 8.1), true],    # south corner pavilion (OSM 7281)
		[Rect2(-84.2, -18.9, 14.8, 8.1), false],  # north corner pavilion (OSM 10102)
	]
	for entry: Array in pavs:
		var r: Rect2 = entry[0]
		var is_south: bool = entry[1]
		# Its own ground: the floor in front of its square face (9.4-10.35 south, 8.9 north), not the
		# doors' sill; the roofline stays with the terrace (~18.45 abs).
		var front := _km(r.get_center().x, r.end.y + 0.6)
		var g := float(map.terrain_height(front.x, front.y))
		var foot := g - 1.5
		var ring := _km_poly([
			[r.position.x, r.position.y], [r.end.x, r.position.y],
			[r.end.x, r.end.y], [r.position.x, r.end.y],
		])
		var inner := _km_poly([
			[r.position.x + 0.45, r.position.y + 0.45], [r.end.x - 0.45, r.position.y + 0.45],
			[r.end.x - 0.45, r.end.y - 0.45], [r.position.x + 0.45, r.end.y - 0.45],
		])
		_prism(ring, foot, g + KM_PLINTH, KM_GREY, Color.TRANSPARENT, M_STONE)
		_prism(ring, g + KM_PLINTH, top + KM_PAV_DECK - 0.25, KM_WALL, Color.TRANSPARENT, M_STONE)
		kit_ledge_ring(ring, top - 0.31, 0.36, KM_CORNICE, 0.22)
		kit_cornice_ring(ring, top + KM_PAV_DECK - 0.25, KM_CORNICE, 0.25, 0.28)
		_prism(ring, top + KM_PAV_DECK, top + KM_PAV_TOP, KM_WALL, Color.TRANSPARENT, M_STONE)
		for i in inner.size():
			var a := inner[i]
			var b := inner[(i + 1) % inner.size()]
			_wall(a, b, top + KM_PAV_DECK, top + KM_PAV_TOP, -_out(inner, a, b), KM_WALL.darkened(0.26))
		_strip(inner, ring, top + KM_PAV_TOP, KM_CORNICE)
		_cap(inner, top + KM_PAV_DECK, KM_BLOCK_ROOF)
		# Small rooftop vent box (seen on top.png).
		_km_frame()
		_lbox(r.get_center().x, r.get_center().y, 1.4, 0.85, top + KM_PAV_DECK + 0.02, top + KM_PAV_DECK + 0.72,
				KM_BLOCK_TRIM, M_STONE, KM_BLOCK_ROOF)
		# East (square) face: 4 barred rusticated ground windows, 8 narrow vertical upper windows.
		var ew := kit_front_out(_km(r.position.x, r.end.y), _km(r.end.x, r.end.y), KM_V)
		kit_night("public_dark")
		kit_flat(ew * 0.5)
		kit_bands(0.12, ew - 0.12, g + KM_PLINTH + 0.1, top - 0.58, 0.65, KM_WALL)
		kit_shade(0.05, ew - 0.05, top - 0.34, 0.14, KM_WALL)
		kit_face(0.03)
		kit_casements(kit_rhythm(0.0, ew, [-0.55, 1.0, -0.55, 1.0, -0.55, 1.0, -0.55, 1.0, -0.55]),
				[g + 1.2], 2.15, 0.58, PAL_IRON, PAL_GLASS_DARK, Bars.GRID, true, KM_CORNICE)
		kit_face(0.0)
		kit_casements(kit_rhythm(0.0, ew, [-0.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.35]),
				[top + 0.52], 1.88, 0.38, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.NONE, true, KM_CORNICE)
		# Outer street face (south on al. Solidarności / north on ul. Nowolipie): 4 upper windows,
		# plus 2 framed display boards on south ground (commons_05/06) or 2 barred windows on north.
		var su := r.end.x if is_south else r.position.x
		var sout := KM_U if is_south else -KM_U
		var sw := kit_front_out(_km(su, r.position.y), _km(su, r.end.y), sout)
		kit_night("public_dark")
		kit_flat(sw)
		kit_bands(0.12, sw - 0.12, g + KM_PLINTH + 0.1, top - 0.58, 0.65, KM_WALL)
		kit_shade(0.05, sw - 0.05, top - 0.34, 0.14, KM_WALL)
		kit_casements(kit_rhythm(0.0, sw, [-0.4, 1, 1, 1, 1, -0.4]),
				[top + 0.52], 1.88, 0.45, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.NONE, true, KM_CORNICE)
		if is_south:
			# Two framed display poster boards on the al. Solidarności ground face (commons_06).
			for board_u: Array in [[1.2, 4.4, Color("#c7b59a")], [5.0, 7.1, Color("#3a4452")]]:
				_kquad(float(board_u[0]), float(board_u[1]), g + 1.45, g + 3.15, 0.06, KM_CORNICE)
				_kquad(float(board_u[0]) + 0.14, float(board_u[1]) - 0.14, g + 1.58, g + 3.02, 0.09, board_u[2])
		else:
			kit_face(0.03)
			kit_casements(kit_rhythm(0.0, sw, [-0.6, 1, -0.6, 1, -0.6]),
					[g + 1.2], 2.15, 0.58, PAL_IRON, PAL_GLASS_DARK, Bars.GRID, true, KM_CORNICE)
		# West (terrace) & inner side upper storey windows (above terrace).
		var ww := kit_front_out(_km(r.position.x, r.position.y), _km(r.end.x, r.position.y), -KM_V)
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, ww, [-0.5, 1, -0.4, 1, -0.4, 1, -0.4, 1, -0.5]),
				[top + 0.52], 1.88, 0.52, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_CORNICE)
		var iu := r.position.x if is_south else r.end.x
		var iw := kit_front_out(_km(iu, r.position.y), _km(iu, r.end.y), -sout)
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, iw, [-0.6, 1, -0.6, 1, -0.6]),
				[top + 0.52], 1.88, 0.48, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_CORNICE)


## Both 4-storey socialist-realist residential blocks (OSM 2014 north, 2904 south): shells with
## wrapping belt/string courses & crowning cornice, flat roofs with 6 chimney clusters, 9 paired
## bays × 4 storeys on the square faces (rusticated ground, Row 2 hoods & baluster aprons, Row 3
## framed, Row 4 shorter attic), courtyard risalits & 6 vertical glazed stairwell strips.
func _km_blocks(north_ring: PackedVector2Array, south_ring: PackedVector2Array, top: float) -> void:
	var eave := top + KM_BLOCK_EAVE
	var parapet := top + KM_BLOCK_PARAPET
	var deck := top + KM_BLOCK_ROOF_Y
	for entry: Array in [
		[north_ring, [-19.0, -43.5, -67.0], true],
		[south_ring, [19.0, 43.5, 66.0], false],
	]:
		var ring: PackedVector2Array = entry[0]
		var chimneys: Array = entry[1]
		var is_north: bool = entry[2]
		var foot := top - 1.5
		_prism(ring, foot, top + 0.65, KM_BLOCK_BASE, Color.TRANSPARENT, M_STONE)
		_prism(ring, top + 0.65, eave, KM_BLOCK_WALL, Color.TRANSPARENT, M_STONE)
		# Continuous pale belt course (above Row 1), upper string course (above Row 3), crowning cornice & coping.
		kit_ledge_ring(ring, top + 3.55, 0.34, KM_BLOCK_TRIM, 0.20)
		kit_ledge_ring(ring, top + 10.60, 0.26, KM_BLOCK_TRIM, 0.12)
		kit_cornice_ring(ring, eave, KM_BLOCK_TRIM, 0.42, 0.45)
		_prism(ring, eave + 0.42, parapet, KM_BLOCK_WALL, Color.TRANSPARENT, M_STONE)
		kit_ledge_ring(ring, parapet - 0.08, 0.10, KM_BLOCK_TRIM, 0.08)
		_cap(ring, deck, KM_BLOCK_ROOF)
		# 3 clustered rooftop chimney/ventilation stack groups per block (top.png).
		_km_frame()
		for cu: float in chimneys:
			_lbox(cu, -32.4, 2.2, 1.5, deck + 0.02, deck + 0.8, KM_BLOCK_TRIM, M_STONE, KM_BLOCK_ROOF)
			_lbox(cu - 1.1, -32.4, 0.55, 0.75, deck + 0.82, deck + 1.9, KM_BLOCK_WALL, M_STONE, PAL_IRON)
			_lbox(cu + 1.1, -32.4, 0.55, 0.75, deck + 0.82, deck + 1.9, KM_BLOCK_WALL, M_STONE, PAL_IRON)
		_km_block_east_facade(is_north, top)
		_km_block_west_facade(is_north, top)


## Square-facing east facade of one residential block: 9 pairs = 18 bays × 4 storeys (commons_01/02/07/10).
func _km_block_east_facade(is_north: bool, top: float) -> void:
	var a := _km(-76.5, -26.5) if is_north else _km(5.9, -27.4)
	var b := _km(-7.0, -27.2) if is_north else _km(75.0, -28.1)
	var w := kit_front_out(a, b, KM_V)
	kit_night("flats_warm")
	kit_flat(7.6, true)  # Profile: flats_warm
	var bays := kit_rhythm(0.0, w, KM_BLOCK_EAST_RHYTHM)
	# Row 1: horizontally rusticated ground floor on terrace with barred casements (commons_02).
	kit_bands(0.15, w - 0.15, top + 0.68, top + 3.25, 0.68, KM_BLOCK_WALL)
	kit_shade(0.05, w - 0.05, top + 3.53, 0.16, KM_BLOCK_WALL)
	kit_face(0.03)
	kit_casements(bays, [top + 1.08], 1.75, 0.84, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.GRID, true, KM_BLOCK_TRIM)
	kit_face(0.0)
	# Continuous recessed white baluster apron band under Row 2 windows (commons_02/07), clear of Row 2 surround.
	_kquad(0.08, w - 0.08, top + 3.92, top + 4.32, 0.03, KM_BLOCK_TRIM.darkened(0.06))
	kit_ledge(0.05, w - 0.05, top + 4.32, 0.11, KM_BLOCK_TRIM, 0.14)
	for bu: float in bays:
		_kquad(bu - 0.88, bu + 0.88, top + 3.95, top + 4.30, 0.055, KM_BLOCK_WALL.darkened(0.28))
		for k in 5:
			var bx := lerpf(bu - 0.72, bu + 0.72, float(k) / 4.0)
			_kquad(bx - 0.06, bx + 0.06, top + 3.95, top + 4.30, 0.08, KM_BLOCK_TRIM)
	# Row 2 (piano nobile): paired 3-part casements with projecting stone hood cornices (commons_02).
	for bu: float in bays:
		kit_tenement_window(bu, top + 4.70, 1.80, 0.84, KM_WIN_FRAME, KM_BLOCK_TRIM,
				Head.HOOD, PAL_GLASS_DARK, Bars.THIRDS)
	# Row 3: paired 3-part casements with pale sill apron panels below (commons_02), clear of Row 3 surround (7.63).
	for bu: float in bays:
		_kquad(bu - 0.88, bu + 0.88, top + 7.36, top + 7.59, 0.03, KM_BLOCK_TRIM.darkened(0.04))
	kit_casements(bays, [top + 7.86], 1.80, 0.84, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.THIRDS, true, KM_BLOCK_TRIM)
	# Row 4 (attic): shorter paired casements between upper string course and crowning cornice.
	kit_shade(0.05, w - 0.05, top + 10.58, 0.14, KM_BLOCK_WALL)
	kit_shade(0.05, w - 0.05, top + KM_BLOCK_EAVE - 0.42, 0.18, KM_BLOCK_WALL)
	kit_casements(bays, [top + 11.12], 1.45, 0.84, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_BLOCK_TRIM)


## Courtyard-facing west facade of one residential block: projecting central 2-bay risalit, main
## wing with 3 vertical glazed staircase strips + residential casements, and end risalit (h045/h090).
func _km_block_west_facade(is_north: bool, top: float) -> void:
	var rows := [top + 1.08, top + 4.70, top + 7.86, top + 11.12]
	var hs := [1.75, 1.80, 1.80, 1.45]
	# 1. Central projecting 2-bay risalit flanking the arch (Vap5ZF2muJWV_GgcH7585w_h061.jpg).
	var ra := _km(-15.4, -38.9) if is_north else _km(5.9, -39.2)
	var rb := _km(-7.0, -38.9) if is_north else _km(14.0, -39.2)
	var rw := kit_front_out(ra, rb, -KM_V)
	kit_night("flats_warm")
	kit_flat(rw, true)  # Profile: flats_warm
	kit_bands(0.15, rw - 0.15, top + 0.68, top + 3.45, 0.68, KM_BLOCK_WALL)
	var rbays := kit_rhythm(0.0, rw, [-0.4, 1.0, -0.35, 1.0, -0.4])
	kit_face(0.03)
	kit_casements(rbays, [rows[0]], hs[0], 0.86, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.THIRDS, true, KM_BLOCK_TRIM)
	kit_face(0.0)
	for fl in range(1, 4):
		kit_casements(rbays, [rows[fl]], hs[fl], 0.86, KM_WIN_FRAME, PAL_GLASS_DARK,
				Bars.THIRDS if fl < 3 else Bars.MULLION, true, KM_BLOCK_TRIM)
	# 2. Main long courtyard wing with 3 glazed staircase strips (h045/h090) & residential bays.
	var ma := _km(-68.5, -37.5) if is_north else _km(14.0, -37.8)
	var mb := _km(-15.4, -37.5) if is_north else _km(71.2, -37.8)
	var mw := kit_front_out(ma, mb, -KM_V)
	kit_night("flats_warm")
	kit_flat(7.6, true)  # Profile: flats_warm
	var stairs := [2.2, mw * 0.5, mw - 2.2]
	for su: float in stairs:
		kit_stair_strip(su, top + 0.9, top + 13.1, 0.72, KM_WIN_FRAME, PAL_GLASS_DARK, 3.05, false)
	for span: Array in [[stairs[0] + 1.6, stairs[1] - 1.6], [stairs[1] + 1.6, stairs[2] - 1.6]]:
		var mbays := _spread(float(span[0]) + 1.4, float(span[1]) - 1.4, 6)
		for fl in 4:
			kit_casements(mbays, [rows[fl]], hs[fl], 0.78, KM_WIN_FRAME, PAL_GLASS_DARK,
					Bars.MULLION, true, KM_BLOCK_TRIM)
	# 3. End risalit (north 2 bays, south 1 bay).
	var ea := _km(-77.5, -38.1) if is_north else _km(71.2, -38.4)
	var eb := _km(-68.5, -38.1) if is_north else _km(75.0, -38.4)
	var ew := kit_front_out(ea, eb, -KM_V)
	kit_night("flats_warm")
	kit_flat(ew, true)  # Profile: flats_warm
	var ebays := kit_rhythm(0.0, ew, [-0.4, 1.0, -0.35, 1.0, -0.4] if is_north else [-0.5, 1.0, -0.5])
	for fl in 4:
		kit_casements(ebays, [rows[fl]], hs[fl], 0.78, KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_BLOCK_TRIM)


## Monumental recessed central gate arch block (commons_10/11/12/17, Vap5ZF2muJWV_GgcH7585w_h061):
## giant 3-storey open barrel-vaulted portal, pale entablature with corner relief tablets, raised
## plain east attic (+1.5 m), flanking recessed stone-baluster balcony slots (east) and 4-storey
## window columns (courtyard west).
func _km_arch(top: float) -> void:
	var eave := top + KM_BLOCK_EAVE
	var attic := top + KM_ARCH_ATTIC
	var foot := top - 1.5
	var depth := KM_ARCH_FRONT_V - KM_ARCH_BACK_V
	var half := KM_ARCH_HALF
	# Giant 3-storey open barrel-vaulted arch portal (east face gets archivolt & imposts from trim).
	var fw := kit_front_out(_km(KM_ARCH_U - half, KM_ARCH_FRONT_V), _km(KM_ARCH_U + half, KM_ARCH_FRONT_V), KM_V)
	kit_open_portal(half, foot, top + KM_ARCH_SPRING, eave, KM_ARCH_R, half, depth, KM_STONE, KM_ARCH_TRIM)
	# East face architectural dressing (NO windows; commons_11/17): ground pier bands, broad pale
	# entablature frieze with sculpted corner cartouches, cornice, and raised attic coping.
	kit_ledge(0.04, half - KM_ARCH_R - 0.28, top + 3.55, 0.34, KM_ARCH_TRIM, 0.16)
	kit_ledge(half + KM_ARCH_R + 0.28, fw - 0.04, top + 3.55, 0.34, KM_ARCH_TRIM, 0.16)
	kit_ledge(0.04, fw - 0.04, top + 11.45, 1.65, KM_ARCH_TRIM, 0.16)
	kit_shade(0.04, fw - 0.04, top + 11.43, 0.18, KM_STONE)
	for cu: float in [1.05, fw - 1.05]:
		_kbox(cu - 0.62, cu + 0.62, 0.12, 0.32, top + 11.65, top + 12.90, KM_ARCH_TRIM.lightened(0.06))
	kit_cornice(0.5, fw - 0.5, eave, KM_ARCH_TRIM, 0.42, 0.48)
	# Raised plain attic block above the arch.
	_km_frame()
	var v_mid := (KM_ARCH_FRONT_V + KM_ARCH_BACK_V) * 0.5
	_lbox(KM_ARCH_U, v_mid, half, depth * 0.5, eave + 0.04, attic, KM_STONE, M_STONE, KM_BLOCK_ROOF)
	kit_front_out(_km(KM_ARCH_U - half, KM_ARCH_FRONT_V), _km(KM_ARCH_U + half, KM_ARCH_FRONT_V), KM_V)
	kit_ledge(0.0, fw, attic - 0.18, 0.20, KM_ARCH_TRIM, 0.16)
	# Courtyard (west) arch face: pale archivolt surround, cornice, and attic coping (h061).
	var bw := kit_front_out(_km(KM_ARCH_U - half, KM_ARCH_BACK_V), _km(KM_ARCH_U + half, KM_ARCH_BACK_V), -KM_V)
	var bleft := half - KM_ARCH_R
	var bright := half + KM_ARCH_R
	_kquad(bleft - 0.24, bleft, top, top + KM_ARCH_SPRING, 0.055, KM_ARCH_TRIM)
	_kquad(bright, bright + 0.24, top, top + KM_ARCH_SPRING, 0.055, KM_ARCH_TRIM)
	for i in 6:
		var a0 := PI - PI * float(i) / 6.0
		var a1 := PI - PI * float(i + 1) / 6.0
		var r0 := KM_ARCH_R
		var r1 := KM_ARCH_R + 0.26
		_ktri(half + cos(a0) * r0, top + KM_ARCH_SPRING + sin(a0) * r0,
				half + cos(a1) * r0, top + KM_ARCH_SPRING + sin(a1) * r0,
				half + cos(a0) * r1, top + KM_ARCH_SPRING + sin(a0) * r1, 0.055, KM_ARCH_TRIM)
		_ktri(half + cos(a0) * r1, top + KM_ARCH_SPRING + sin(a0) * r1,
				half + cos(a1) * r0, top + KM_ARCH_SPRING + sin(a1) * r0,
				half + cos(a1) * r1, top + KM_ARCH_SPRING + sin(a1) * r1, 0.055, KM_ARCH_TRIM)
	kit_ledge(0.04, bw - 0.04, eave - 0.1, 0.38, KM_ARCH_TRIM, 0.22)
	kit_ledge(0.04, bw - 0.04, attic - 0.18, 0.18, KM_ARCH_TRIM, 0.14)
	# Two flanking recessed bridge wings: east stone-baluster balcony slots (commons_11/12/17) and
	# west courtyard 4-storey window columns (Vap5ZF2muJWV_GgcH7585w_h061.jpg).
	var slot_front := -32.2
	for sp: Array in [[-6.96, KM_ARCH_U - half - 0.04], [KM_ARCH_U + half + 0.04, 5.86]]:
		var su0: float = sp[0]
		var su1: float = sp[1]
		_km_frame()
		_ubox(su0, su1, KM_ARCH_BACK_V + 0.04, slot_front, foot, top + KM_BLOCK_EAVE + 0.2, KM_BLOCK_WALL)
		# East recessed balcony slot (floors 2-4, stone baluster rails).
		var esw := kit_front_out(_km(su0, slot_front), _km(su1, slot_front), KM_V)
		kit_night("flats_warm")
		for sy: float in [top + 4.5, top + 7.7, top + 10.9]:
			kit_panes([esw * 0.5], [sy + 0.15], minf(0.85, esw - 0.2), 1.85, PAL_GLASS_DARK)
			kit_balcony_run(0.05, esw - 0.05, sy, Rail.STONE_BALUSTERS, KM_BALUSTER, KM_BLOCK_TRIM, 0.85)
		# Courtyard west flank: 1 column of 4 windows (rows 1-4).
		var wsw := kit_front_out(_km(su0, KM_ARCH_BACK_V + 0.04), _km(su1, KM_ARCH_BACK_V + 0.04), -KM_V)
		kit_night("flats_warm")
		for fl_y: Array in [[top + 1.08, 1.75], [top + 4.70, 1.80], [top + 7.86, 1.80], [top + 11.12, 1.45]]:
			kit_casements([wsw * 0.5], [float(fl_y[0])], float(fl_y[1]), minf(0.34, wsw * 0.26),
					KM_WIN_FRAME, PAL_GLASS_DARK, Bars.MULLION, true, KM_BLOCK_TRIM)


## Two tall fluted round cream terrace columns with dark bronze ball finials before the arch (commons_13/14).
func _km_terrace_pillars(top: float) -> void:
	for side: float in [-1.0, 1.0]:
		var p := _km(KM_ARCH_U + side * 5.2, -16.0)
		# Grey granite base, square cream pedestal, overhanging pedestal cap.
		_pow_box(p, KM_U, 0.52, 0.52, top - 0.02, top + 0.16, KM_GREY, KM_GREY)
		_pow_box(p, KM_U, 0.48, 0.48, top + 0.16, top + 1.08, KM_BALUSTER, KM_BALUSTER)
		_pow_box(p, KM_U, 0.56, 0.56, top + 1.08, top + 1.22, KM_CORNICE, KM_CORNICE)
		# Round tapered fluted cream shaft (_circle native CW winding matches _frustum/_pyramid/_prism).
		var base_ring := _circle(p, 0.44, 12)
		var shaft_lo := _circle(p, 0.36, 12)
		var mid_ring := _circle(p, 0.39, 12)
		var shaft_hi := _circle(p, 0.32, 12)
		var neck_band := _circle(p, 0.35, 12)
		_prism(base_ring, top + 1.22, top + 1.40, KM_CORNICE, KM_CORNICE, M_STONE, M_STONE)
		_prism(shaft_lo, top + 1.40, top + 2.65, KM_BALUSTER, Color.TRANSPARENT, M_STONE)
		_prism(mid_ring, top + 2.65, top + 2.78, KM_CORNICE, KM_CORNICE, M_STONE, M_STONE)
		_frustum(shaft_lo, top + 2.78, shaft_hi, top + 4.78, KM_BALUSTER)
		_prism(neck_band, top + 4.78, top + 5.12, KM_BALUSTER.darkened(0.08), KM_CORNICE, M_STONE, M_STONE)
		# Stepped square abacus capital, dark bronze dome cap, short neck, and dark ball finial.
		_pow_box(p, KM_U, 0.48, 0.48, top + 5.12, top + 5.34, KM_CORNICE, KM_CORNICE)
		var cap_lo := _circle(p, 0.35, 8)
		var cap_hi := _circle(p, 0.16, 8)
		_frustum(cap_lo, top + 5.34, cap_hi, top + 5.56, PAL_IRON)
		_pow_box(p, KM_U, 0.11, 0.11, top + 5.54, top + 5.66, PAL_IRON, PAL_IRON)
		var ball := _circle(p, 0.30, 8)
		_prism(ball, top + 5.74, top + 5.98, PAL_IRON, Color.TRANSPARENT, M_STONE)
		_pyramid(ball, top + 5.98, top + 6.14, PAL_IRON)
		var under := ball.duplicate()
		under.reverse()
		_pyramid(under, top + 5.74, top + 5.62, PAL_IRON.darkened(0.15))


## The fountain on the square: a round platform up three steps, a round stone basin with water, a
## square green-bronze pedestal, four putti round a column, and the wide upper bowl.
func _km_fountain() -> void:
	var c := _km(KM_FOUNT.x, KM_FOUNT.y)
	var g0 := float(map.terrain_height(c.x, c.y))
	var unit := _circle(Vector2.ZERO, 1.0, 24)
	var stepped: Array[bool] = []
	for k in 24:
		stepped.append(((unit[k] + unit[(k + 1) % 24]) * 0.5).dot(-KM_V) > 0.0)
	for s in KM_STEPS:
		var ro := KM_PLAT_R + KM_TREAD * (KM_STEPS - 1 - s)
		var ri := ro - KM_TREAD if s < KM_STEPS - 1 else KM_FOUNT_R - 0.05
		var y1 := g0 + KM_STEP * (s + 1)
		var shade := KM_STEP_STONE.darkened(0.04 * (KM_STEPS - 1 - s))
		for k in 24:
			var is_top := s == KM_STEPS - 1
			if not stepped[k] and not is_top:
				continue
			var y0 := g0 - 0.25 if s == 0 or not stepped[k] else g0 + KM_STEP * s
			var a := c + unit[k] * ro
			var b := c + unit[(k + 1) % 24] * ro
			var o := ((a + b) * 0.5 - c).normalized()
			_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(o.x, 0.0, o.y), shade.darkened(0.12))
			var ia := c + unit[k] * ri
			var ib := c + unit[(k + 1) % 24] * ri
			_quad(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(ib.x, y1, ib.y), Vector3(ia.x, y1, ia.y), Vector3.UP, shade)
			if not is_top:
				for side in 2:
					var j := k + side
					if stepped[(k + 2 * side - 1 + 24) % 24]:
						continue
					var e := unit[j % 24]
					var t := Vector2(-e.y, e.x) * (1.0 if side == 1 else -1.0)
					var p0 := c + e * (ro - KM_TREAD)
					var p1 := c + e * ro
					_quad(Vector3(p0.x, g0 - 0.25, p0.y), Vector3(p1.x, g0 - 0.25, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), Vector3(t.x, 0.0, t.y), shade.darkened(0.08))
	var bd := KM_BENCH_DIR.normalized()
	var bf := Vector2(-bd.y, bd.x)
	if bf.dot(c - KM_BENCH_MID) < 0.0:
		bf = -bf
	var gb := float(map.terrain_height(KM_BENCH_MID.x, KM_BENCH_MID.y))
	var m := KM_BENCH_MID
	var strip := PackedVector2Array([m - bd * 5.4 - bf * 1.0, m + bd * 5.4 - bf * 1.0, m + bd * 5.4 + bf * 1.7, m - bd * 5.4 + bf * 1.7])
	_prism(strip, gb - 0.2, gb + 0.03, KM_STEP_STONE.darkened(0.15), KM_STEP_STONE.darkened(0.05), M_STONE, M_STONE)
	var g := g0 + KM_STEP * KM_STEPS
	var outer := _circle(c, KM_FOUNT_R, 20)
	var inner := _circle(c, KM_FOUNT_R - 0.4, 20)
	for k in 20:
		var a := outer[k]
		var b := outer[(k + 1) % 20]
		var ia := inner[k]
		var ib := inner[(k + 1) % 20]
		var o := ((a + b) * 0.5 - c).normalized()
		var n := Vector3(o.x, 0.0, o.y)
		_quad(Vector3(a.x, g - 0.02, a.y), Vector3(b.x, g - 0.02, b.y), Vector3(b.x, g + 0.55, b.y), Vector3(a.x, g + 0.55, a.y), n, KM_BALUSTER.darkened(0.08))
		_quad(Vector3(ia.x, g + 0.2, ia.y), Vector3(ib.x, g + 0.2, ib.y), Vector3(ib.x, g + 0.55, ib.y), Vector3(ia.x, g + 0.55, ia.y), -n, KM_BALUSTER.darkened(0.2))
		_quad(Vector3(a.x, g + 0.55, a.y), Vector3(b.x, g + 0.55, b.y), Vector3(ib.x, g + 0.55, ib.y), Vector3(ia.x, g + 0.55, ia.y), Vector3.UP, KM_BALUSTER)
	_cap(inner, g + 0.2, KM_WATER)
	_pow_box(c, KM_U, 0.95, 0.95, g + 0.15, g + 0.5, KM_PATINA.darkened(0.1), KM_PATINA)
	_pow_box(c, KM_U, 0.75, 0.75, g + 0.5, g + 1.55, KM_PATINA, KM_PATINA)
	_pow_box(c, KM_U, 0.9, 0.9, g + 1.55, g + 1.75, KM_PATINA.lightened(0.08), KM_PATINA.lightened(0.08))
	for k in 4:
		var d := Vector2.from_angle(KM_U.angle() + PI * 0.25 + PI * 0.5 * k)
		var p := c + d * 0.48
		_pow_box(p, d, 0.17, 0.2, g + 1.75, g + 2.55, KM_PATINA.lightened(0.04), KM_PATINA)
		_pow_box(p + d * 0.02, d, 0.13, 0.13, g + 2.55, g + 2.85, KM_PATINA.lightened(0.1), KM_PATINA.lightened(0.1))
	var col := _circle(c, 0.26, 8)
	_prism(col, g + 1.75, g + 3.75, KM_PATINA, Color(0, 0, 0, 0), M_STONE)
	var lo := _circle(c, 0.4, 16)
	var hi := _circle(c, 1.75, 16)
	for k in 16:
		var a := lo[k]
		var b := lo[(k + 1) % 16]
		var ha := hi[k]
		var hb := hi[(k + 1) % 16]
		var o := ((ha + hb) * 0.5 - c).normalized()
		var n := (Vector3(o.x, 0.0, o.y) * 0.4 + Vector3.DOWN * 0.9).normalized()
		_quad(Vector3(a.x, g + 3.6, a.y), Vector3(b.x, g + 3.6, b.y), Vector3(hb.x, g + 4.1, hb.y), Vector3(ha.x, g + 4.1, ha.y), n, KM_PATINA.darkened(0.08))
		_quad(Vector3(ha.x, g + 4.1, ha.y), Vector3(hb.x, g + 4.1, hb.y), Vector3(hb.x, g + 4.3, hb.y), Vector3(ha.x, g + 4.3, ha.y), Vector3(o.x, 0.0, o.y), KM_PATINA)
	_cap(hi, g + 4.3, KM_PATINA.lightened(0.12))


## The café garden by the cinema doors and its night lights: five tables with folding chairs,
## festoons of warm bulbs along the cinema front and out to four steel posts, and six hanging
## warm paper lanterns (F's summer-night photo, 2026-11-07).
func _km_garden(g: float, roof: float) -> void:
	for t: Vector2 in KM_TABLES:
		var p := _km(t.x, t.y)
		var y := float(map.terrain_height(p.x, p.y))
		_pow_box(p, KM_U, 0.36, 0.36, y + 0.71, y + 0.75, KM_TABLE_TOP.darkened(0.1), KM_TABLE_TOP)
		_beam(Vector3(p.x, y, p.y), Vector3(p.x, y + 0.72, p.y), 0.07, KM_CHAIR, false)
		for side: float in [-1.0, 1.0]:
			var s := p + KM_U * (side * 0.62)
			var to := -KM_U * side
			_pow_box(s, to, 0.2, 0.2, y + 0.42, y + 0.46, KM_CHAIR, KM_CHAIR)
			_pow_box(s - to * 0.2, to, 0.025, 0.2, y + 0.46, y + 0.86, KM_CHAIR, KM_CHAIR)
			_beam(Vector3(s.x, y, s.y), Vector3(s.x, y + 0.43, s.y), 0.05, KM_CHAIR, false)
	var hook_y := roof - 0.82
	var hooks: Array[Vector3] = []
	for u: float in [-11.4, -5.7, 0.0, 5.7, 11.4]:
		var h := _km(u, 0.3)
		hooks.append(Vector3(h.x, hook_y, h.y))
	for i in hooks.size() - 1:
		_pow_festoon(hooks[i], hooks[i + 1], 0.35, 6)
	for k in KM_POSTS.size():
		var pp: Vector2 = KM_POSTS[k]
		var foot := _km(pp.x, pp.y)
		var y := float(map.terrain_height(foot.x, foot.y))
		_beam(Vector3(foot.x, y - 0.3, foot.y), Vector3(foot.x, y + 3.6, foot.y), 0.1, PAL_IRON)
		var from: Vector3 = hooks[mini(k + 1, hooks.size() - 1)]
		_pow_festoon(from, Vector3(foot.x, y + 3.55, foot.y), 0.6, 7)
		if k + 1 < KM_POSTS.size():
			var nxt: Vector2 = KM_POSTS[k + 1]
			var nf := _km(nxt.x, nxt.y)
			var ny := float(map.terrain_height(nf.x, nf.y))
			_pow_festoon(Vector3(foot.x, y + 3.55, foot.y), Vector3(nf.x, ny + 3.55, nf.y), 0.5, 7)
	var keep := _mode
	_mode = M_LAMP
	for u: float in [-10.5, -7.8, -5.0, 5.0, 7.8, 10.5]:
		var p := _km(u, 1.4)
		var ring := _circle(p, 0.24, 6)
		_prism(ring, hook_y - 0.95, hook_y - 0.55, Color(1.0, 0.93, 0.78), Color(1.0, 0.93, 0.78), M_LAMP, M_LAMP)
		_beam(Vector3(p.x, hook_y - 0.55, p.y), Vector3(p.x, hook_y - 0.3, p.y), 0.02, PAL_IRON, false)
	_mode = keep


# --- POLIN and the Ghetto Heroes Monument (Muranów, 2026-11-02) ----------------------------------

## Muzeum Historii Żydów Polskich POLIN (Lahdelma & Mahlamäki, 2013; spec
## docs/landmarks/specs/polin.md): a square box of grey-green glass fins, 68 m a side and 20 m to
## the crest of its edge, with one curved cut through it: the canyon on the east front, the S-shaped
## crevice across the roof with its south lip lifted, and the big lens on the west front. The roof
## behind the lens swells into a smooth hump (over the canyon hall's curved wall); a sunk
## trench on the north holds the cooling units. Second build (2026-12-24, for the view from above):
## outline, roof and lens measured on the 3D view, laid over the plan point by point.
## Frame `_polin_box`: s along the north-west front from the north corner to the west one, t along
## the east front from the north corner southwards. The canyon keeps its own frame: u along the
## east front, +v into the building; origin its centre on the front.
const POLIN_N := Vector2(-2092.7, -1745.3)
const POLIN_S := 67.4                     # the north-west front
const POLIN_T := 68.0                     # the east front
const POLIN_O := Vector2(-2068.1, -1703.6)
const POLIN_U := Vector2(0.508, 0.861)
const POLIN_H := 18.6                     # the roof over the ground; LoD2 18.0, the 3D view 18.7
const POLIN_CREST := 20.0                 # the glass edge standing round the roof
const POLIN_GUTTER := 2.2                 # the walkway sunk between the edge and the roof
const POLIN_DEPTH := 6.0                  # where the canyon's glass stands, from the front
## The canyon's sides at the foot and at the roof (u at v = 0, 2, 4, 6): the north wall curves
## and flares into the plaza, the south side is a straight plane leaning back.
const POLIN_N_FOOT := [-7.5, -4.8, -3.2, -2.5]
const POLIN_N_TOP := [-1.6, -1.5, -1.4, -1.2]
const POLIN_S_FOOT := [7.5, 5.8, 4.2, 2.5]
const POLIN_S_TOP := [1.9, 1.7, 1.4, 1.2]
## The crevice across the roof as pairs: its north edge [s, t], its south lip [s, t], how far the
## lip stands over the roof and how deep the crevice is at the lip's foot.
const POLIN_CREVICE := [
	[Vector2(7.5, 47.5), Vector2(6.3, 51.0), 0.1, 0.2], [Vector2(11.0, 43.5), Vector2(10.5, 48.4), 0.6, 0.9],
	[Vector2(16.8, 40.7), Vector2(16.0, 46.6), 1.0, 1.6], [Vector2(22.5, 40.0), Vector2(22.0, 46.1), 1.3, 1.7],
	[Vector2(30.6, 41.0), Vector2(30.0, 47.3), 1.3, 1.6], [Vector2(38.0, 42.5), Vector2(38.0, 48.0), 1.2, 1.4],
	[Vector2(46.0, 43.8), Vector2(46.0, 47.5), 0.9, 1.1], [Vector2(54.0, 45.0), Vector2(54.0, 46.8), 0.5, 0.6],
	[Vector2(60.0, 46.6), Vector2(60.5, 47.0), 0.1, 0.1]]
const POLIN_LIP_W := 10.0                 # the lip falls back to the roof over this
## The hump: from s, to s, its first t, its height.
const POLIN_HUMP := [33.0, 63.0, 4.2, 4.0]
const POLIN_TRENCH := Rect2(5.0, 2.7, 24.0, 9.2)    # the cooling units' trench (s, t)
const POLIN_PIT := Rect2(18.3, 34.9, 10.3, 4.2)     # the small pit beside the crevice
## The lens on the west front: metres from the west corner, metres over the ground.
const POLIN_LENS := [Vector2(10.4, 15.2), Vector2(11.4, 12.4), Vector2(18.0, 2.4), Vector2(46.4, 2.2), Vector2(48.4, 4.9),
		Vector2(56.6, 7.0), Vector2(60.8, 14.6), Vector2(59.6, 16.4), Vector2(38.0, 18.2), Vector2(18.4, 17.8), Vector2(12.0, 16.4)]
const POLIN_SKIN := Color("#6d8386")      # grey-green glass between the fins
const POLIN_FINS := Color("#829798")      # the fins' lit edges
const POLIN_CANYON := Color("#a39378")    # warm sand cast concrete
const POLIN_FLOOR := Color("#d6cfbf")     # pale travertine in the canyon's mouth
const POLIN_ROOF := Color("#abb3b9")
const POLIN_TEAL := Color("#7d9896")      # the coping
const POLIN_WALK := Color("#34474f")      # the sunk walkway behind it
const POLIN_PLINTH := Color("#b4b3ad")    # board-marked concrete
const POLIN_DOOR := Color("#4a3f33")      # deep-set bronze-dark glazing, warm at night
const POLIN_LENS_GLASS := Color("#8b9a5c")   # the lawn and the trees in it
const POLIN_DARK := Color("#2b2f33")


func _find_polin() -> void:
	var q := _landmark("Muzeum Historii Żydów Polskich Polin")
	if q.size() >= 3:
		_polin_box()
		var ring := PackedVector2Array([_w(0.0, 0.0), _w(0.0, POLIN_T), _w(POLIN_S, POLIN_T), _w(POLIN_S, 0.0)])
		_add_site("polin", [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER)), ring])
		if not sites.is_empty() and sites[-1]["key"] == "polin":
			sites[-1]["ring"] = ring
	_o = GETTO_O
	_a = GETTO_A
	_b = GETTO_B
	_add_site("getto", [_rect(0.0, 0.0, 15.0, 8.0)])


## The canyon's side point k (0..3) at the foot or the roof, in the plan.
func _polin_side(north: bool, top: bool, k: int) -> Vector2:
	var us: Array = (POLIN_N_TOP if top else POLIN_N_FOOT) if north else (POLIN_S_TOP if top else POLIN_S_FOOT)
	return _w(float(us[k]), POLIN_DEPTH * k / 3.0)


func _polin_frame() -> void:
	_o = POLIN_O
	_a = POLIN_U
	_b = Vector2(-0.861, 0.508)   # into the building (west-south-west)


func _polin_box() -> void:
	_o = POLIN_N
	_a = Vector2(-0.861, 0.508)
	_b = POLIN_U


## A point of the roof's frame in space.
func _polin_at(p: Vector2, y: float) -> Vector3:
	var q := _w(p.x, p.y)
	return Vector3(q.x, y, q.y)


func _polin_face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, toward := Vector3.UP) -> void:
	var n := (b - a).cross(d - a)
	if n.length() < 0.001:
		n = (c - b).cross(d - b)
	n = n.normalized()
	_quad(a, b, c, d, n if n.dot(toward) >= 0.0 else -n, col)


func _build_polin(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	# The ground falls 2 m to the north corner (the sunken ramp): heights count from the lawn and the
	# plaza, the walls go down to the lowest foot.
	var low := _ground_under(ring) - 0.4
	var g := -INF
	for q in ring:
		g = maxf(g, float(map.terrain_height(q.x, q.y)))
	_g = g
	var top := g + POLIN_H
	_polin_frame()
	var mouth := PackedVector2Array([_w(-7.5, -3.0), _w(-7.5, POLIN_DEPTH), _w(7.5, POLIN_DEPTH), _w(7.5, -3.0)])
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(-_b) > 0.9:   # the east front either side of the canyon's mouth
			for piece in Geometry2D.clip_polyline_with_polygon(PackedVector2Array([a, b]), mouth):
				_wall(piece[0], piece[-1], low, top, out, POLIN_SKIN)
			_wall(a, b, top, g + POLIN_CREST, out, POLIN_SKIN)
		else:
			_wall(a, b, low, g + POLIN_CREST, out, POLIN_SKIN)
	_polin_canyon(g, top)
	_polin_box()
	_polin_roof(ring, top)
	_polin_crevice(top)
	_polin_hump(top)
	_polin_roof_kit(top)
	_polin_fronts(g)
	_mode = M_STONE
	_collide(ring)


## The coping, the walkway sunk behind it and the flat roof round the crevice and the two pits.
func _polin_roof(ring: PackedVector2Array, top: float) -> void:
	var g := top - POLIN_H
	var crest := g + POLIN_CREST
	var inner := PackedVector2Array([_w(0.6, 0.6), _w(0.6, POLIN_T - 0.6), _w(POLIN_S - 0.6, POLIN_T - 0.6), _w(POLIN_S - 0.6, 0.6)])
	var e := POLIN_GUTTER
	var deck := PackedVector2Array([_w(e, e), _w(e, POLIN_T - e), _w(POLIN_S - e, POLIN_T - e), _w(POLIN_S - e, e)])
	_mode = M_STONE
	_strip(inner, ring, crest, POLIN_TEAL)
	_strip(deck, inner, top - 1.1, POLIN_WALK)
	for i in 4:
		_wall(inner[i], inner[(i + 1) % 4], top - 1.1, crest, -_out(inner, inner[i], inner[(i + 1) % 4]), POLIN_WALK.lightened(0.12))
		_wall(deck[i], deck[(i + 1) % 4], top - 1.1, top, _out(deck, deck[i], deck[(i + 1) % 4]), POLIN_ROOF.darkened(0.25))
	var gap := PackedVector2Array()
	for row: Array in POLIN_CREVICE:
		gap.append(row[0])
	for k in range(POLIN_CREVICE.size() - 1, -1, -1):
		gap.append(POLIN_CREVICE[k][1])
	# Rectangles of the deck that leave the two pits open; the crevice is clipped out of each.
	var t := POLIN_TRENCH
	var p := POLIN_PIT
	var s1 := POLIN_S - e
	var t1 := POLIN_T - e
	for r: Rect2 in [Rect2(e, e, t.position.x - e, t1 - e), Rect2(t.end.x, e, s1 - t.end.x, t1 - e),
			Rect2(t.position.x, e, t.size.x, t.position.y - e), Rect2(t.position.x, t.end.y, t.size.x, p.position.y - t.end.y),
			Rect2(t.position.x, p.position.y, p.position.x - t.position.x, p.size.y), Rect2(p.end.x, p.position.y, t.end.x - p.end.x, p.size.y),
			Rect2(t.position.x, p.end.y, t.size.x, t1 - p.end.y)]:
		if r.size.x < 0.01 or r.size.y < 0.01:
			continue
		var quad := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		for piece in Geometry2D.clip_polygons(quad, gap):
			var flat := PackedVector2Array()
			for q in piece:
				flat.append(_w(q.x, q.y))
			_cap(flat, top, POLIN_ROOF)
	for hole: Array in [[t, 2.8], [p, 1.6]]:
		var r: Rect2 = hole[0]
		var pit := PackedVector2Array([_w(r.position.x, r.position.y), _w(r.position.x, r.end.y), _w(r.end.x, r.end.y), _w(r.end.x, r.position.y)])
		_cap(pit, top - float(hole[1]), POLIN_DARK.lightened(0.12))
		for i in 4:
			_wall(pit[i], pit[(i + 1) % 4], top - float(hole[1]), top, -_out(pit, pit[i], pit[(i + 1) % 4]), POLIN_DARK.lightened(0.2))


## The canyon: its two leaning walls from the foot line to the roof line, the end faces on the
## front, the deep-set glass and the pale floor in its mouth.
func _polin_canyon(g: float, top: float) -> void:
	_polin_frame()
	for north: bool in [true, false]:
		for k in 3:
			var f0 := _polin_side(north, false, k)
			var f1 := _polin_side(north, false, k + 1)
			var t0 := _polin_side(north, true, k)
			var t1 := _polin_side(north, true, k + 1)
			var a := Vector3(f0.x, g - 0.4, f0.y)
			var b := Vector3(f1.x, g - 0.4, f1.y)
			var c := Vector3(t1.x, top - 0.05, t1.y)
			var d := Vector3(t0.x, top - 0.05, t0.y)
			var gap := _w(0.0, POLIN_DEPTH * (k + 0.5) / 3.0) - (f0 + f1) * 0.5
			_mode = M_STONE
			_polin_face(a, b, c, d, POLIN_CANYON if k % 2 == 0 else POLIN_CANYON.darkened(0.04), Vector3(gap.x, 0.0, gap.y))
		# the wall's end on the front: the triangle the lean leaves
		var out := -_b
		var ff := _polin_side(north, false, 0) + out * 0.03
		var tf := _polin_side(north, true, 0) + out * 0.03
		_tri(Vector3(ff.x, g - 0.4, ff.y), Vector3(tf.x, top, tf.y), Vector3(ff.x, top, ff.y), Vector3(out.x, 0.0, out.y),
				POLIN_SKIN, Vector2(0, -0.4), Vector2(ff.distance_to(tf), POLIN_H), Vector2(0, POLIN_H), POLIN_H)
	# the deep-set glazing across the canyon at its depth
	var nf := _polin_side(true, false, 3)
	var sf := _polin_side(false, false, 3)
	var nt := _polin_side(true, true, 3)
	var stt := _polin_side(false, true, 3)
	_mode = M_PAVILION
	_quad(Vector3(nf.x, g - 0.2, nf.y), Vector3(sf.x, g - 0.2, sf.y), Vector3(stt.x, top - 0.1, stt.y), Vector3(nt.x, top - 0.1, nt.y),
			Vector3(-_b.x, 0.0, -_b.y), POLIN_DOOR)
	# the floor of the mouth, from 3 m in front of the front to the glass
	_mode = M_STONE
	var floor_ring := PackedVector2Array([_w(-7.5, -3.0), _w(-7.5, 0.0)])
	for k in range(1, 4):
		floor_ring.append(_polin_side(true, false, k))
	for k in range(3, 0, -1):
		floor_ring.append(_polin_side(false, false, k))
	floor_ring.append(_w(7.5, 0.0))
	floor_ring.append(_w(7.5, -3.0))
	_cap(floor_ring, g + 0.04, POLIN_FLOOR)


## The crevice: its floor falls from the north edge to the lip's foot, the ribbed lip stands over
## it and falls back to the roof southwards.
func _polin_crevice(top: float) -> void:
	_mode = M_STONE
	for i in POLIN_CREVICE.size() - 1:
		var p: Array = POLIN_CREVICE[i]
		var q: Array = POLIN_CREVICE[i + 1]
		var n0 := _polin_at(p[0], top)
		var n1 := _polin_at(q[0], top)
		var f0 := _polin_at(p[1], top - float(p[3]))
		var f1 := _polin_at(q[1], top - float(q[3]))
		var l0 := _polin_at(p[1], top + float(p[2]))
		var l1 := _polin_at(q[1], top + float(q[2]))
		var north := Vector3(-_b.x, 0.0, -_b.y)
		_polin_face(n0, n1, f1, f0, POLIN_WALK.lightened(0.1))
		_polin_face(f0, f1, l1, l0, POLIN_WALK.lightened(0.06 if i % 2 == 0 else 0.14), north)
		var back := Vector2(0.0, POLIN_LIP_W)
		_polin_face(l0, l1, _polin_at(q[1] + back, top + 0.02), _polin_at(p[1] + back, top + 0.02), POLIN_ROOF.lightened(0.12))
	var rows := POLIN_CREVICE.size()
	for k: int in [0, rows - 1]:   # the lip's two ends
		var at: Vector2 = POLIN_CREVICE[k][1]
		var out := Vector3(_a.x, 0.0, _a.y) * (-1.0 if k == 0 else 1.0)
		_tri(_polin_at(at, top), _polin_at(at + Vector2(0.0, POLIN_LIP_W), top), _polin_at(at, top + float(POLIN_CREVICE[k][2])), out,
				POLIN_ROOF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The hump behind the lens: steep towards the north-east, running out softly to the west corner
## and dipping into the crevice.
func _polin_hump(top: float) -> void:
	var cols := 14
	var rows := 10
	var pts: Array = []
	var s0: float = POLIN_HUMP[0]
	var s1: float = POLIN_HUMP[1]
	for i in cols + 1:
		var s := s0 + 7.0 * i / 4.0 if i <= 4 else s0 + 7.0 + (s1 - s0 - 7.0) * (i - 4) / (cols - 4.0)
		var along := smoothstep(s0, s0 + 7.0, s) if s < s0 + 7.0 else 1.0 - pow((s - s0 - 7.0) / (s1 - s0 - 7.0), 1.6)
		var far := 0.0   # the crevice's north edge at this s
		for k in POLIN_CREVICE.size() - 1:
			var a: Vector2 = POLIN_CREVICE[k][0]
			var b: Vector2 = POLIN_CREVICE[k + 1][0]
			if s >= a.x and s <= b.x:
				far = lerpf(a.y, b.y, (s - a.x) / (b.x - a.x))
		if far == 0.0:
			far = 46.6
		var line: Array[Vector3] = []
		for j in rows + 1:
			var v := float(j) / rows
			var across := sin(minf(v / 0.6, 1.0) * PI * 0.5) if v < 0.8 else cos((v - 0.8) / 0.2 * PI * 0.5)
			line.append(_polin_at(Vector2(s, lerpf(POLIN_HUMP[2], far - 0.1, v)), top + 0.03 + float(POLIN_HUMP[3]) * along * across))
		pts.append(line)
	_mode = M_STONE
	for i in cols:
		for j in rows:
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i + 1][j]
			var c: Vector3 = pts[i + 1][j + 1]
			var d: Vector3 = pts[i][j + 1]
			if maxf(maxf(a.y, b.y), maxf(c.y, d.y)) > top + 0.06:
				# the soft light on a curved white membrane, which flat facets lose: darker as it steepens
				var n := (c - a).cross(d - b).normalized()
				var lean := n * signf(n.y)
				_polin_face(a, b, c, d, POLIN_ROOF.lightened(0.12).darkened(clampf((1.0 - lean.y) * 1.5 + 0.1 * lean.x, 0.0, 0.4)))


## What stands on the roof: the cooling units in their trench, the small pit's kerb, two rooflights
## against the hump, the hatch at the south corner.
func _polin_roof_kit(top: float) -> void:
	var t := POLIN_TRENCH
	var white := Color("#dcddd9")
	for k in 4:
		var s := t.position.x + 6.4 + 4.6 * k
		var mid := t.get_center().y - 0.2
		var plain := k == 1   # the second machine is a dark one with no fans
		_lbox(s, mid, 1.45, 3.4, top - 2.8, top - 0.35, Color("#6f7477") if plain else white, M_STONE, Color("#7d8285") if plain else white)
		if plain:
			continue
		for a in 2:
			for b in 5:
				_cap(_circle(_w(s - 0.65 + 1.3 * a, mid - 2.6 + 1.3 * b), 0.46, 6), top - 0.3, Color("#565b5e"))
	_lbox(t.position.x + 2.4, t.get_center().y, 1.9, 3.6, top - 2.8, top + 0.5, Color("#cfcbc2"), M_STONE, Color("#d8d4cb"))
	var p := POLIN_PIT
	var kerb := POLIN_ROOF.darkened(0.3)
	for v: float in [p.position.y - 0.2, p.end.y + 0.2]:
		_lbox(p.get_center().x, v, p.size.x * 0.5 + 0.4, 0.2, top - 0.1, top + 0.7, kerb)
	for u: float in [p.position.x - 0.2, p.end.x + 0.2]:
		_lbox(u, p.get_center().y, 0.2, p.size.y * 0.5, top - 0.1, top + 0.7, kerb)
	for at: Vector2 in [Vector2(30.6, 32.4), Vector2(31.2, 18.0)]:
		_lbox(at.x, at.y, 2.0, 0.9, top - 0.1, top + 1.5, Color("#9aa2a6"), M_STONE, Color("#8f999e"))
	_lbox(62.4, 62.4, 1.9, 1.7, top - 0.1, top + 0.9, Color("#6c7577"), M_STONE, POLIN_DARK)


## The upper and lower edge of a polygon on the vertical line at `u`, or an empty Vector2 pair.
func _polin_span(poly: Array, u: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		if (a.x <= u) != (b.x <= u):
			var y := lerpf(a.y, b.y, (u - a.x) / (b.x - a.x))
			lo = minf(lo, y)
			hi = maxf(hi, y)
	return Vector2(lo, hi) if lo < hi else Vector2.ZERO


## One upright glass fin on the current front at `u` from `y0` to `y1`.
func _polin_fin(u: float, y0: float, y1: float) -> void:
	if y1 - y0 < 0.3:
		return
	_kquad(u - 0.14, u + 0.14, y0, y1, 0.34, POLIN_FINS)
	for side: float in [-1.0, 1.0]:
		var a := _w(u + 0.14 * side, 0.0)
		var b := _w(u + 0.14 * side, 0.34)
		_wall(a, b, y0, y1, _a * side, POLIN_SKIN.darkened(0.08))


## The fins on all four fronts, the lens, the glazed wedge at the west corner, the loading dock and
## the low concrete walls and planters at the feet of the west and north-west fronts.
func _polin_fronts(g: float) -> void:
	_mode = M_STONE
	var crest := g + POLIN_CREST - 0.05
	var concrete := Color("#d9d8d2")
	var west := _w(POLIN_S, 0.0)
	var south := _w(POLIN_S, POLIN_T)
	var east := _w(0.0, POLIN_T)
	var into := _a           # s, out of the west front
	var along := _b          # t, north to south
	# the west front
	_o = west
	_a = along
	_b = into
	for k in 40:
		var u := 0.85 + 1.7 * k
		var cut := _polin_span(POLIN_LENS, u)
		if cut == Vector2.ZERO:
			_polin_fin(u, g + 0.9, crest)
		else:
			_polin_fin(u, g + 0.9, g + cut.x - 0.5)
			_polin_fin(u, g + cut.y + 0.5, crest)
	_kquad(0.0, POLIN_T, g - 2.2, g + 0.9, 0.12, POLIN_PLINTH)
	_kquad(18.0, 46.4, g + 0.2, g + 2.2, 0.16, POLIN_DARK)
	var mid := Vector2(36.0, 10.0)
	for i in POLIN_LENS.size():
		var a: Vector2 = POLIN_LENS[i]
		var b: Vector2 = POLIN_LENS[(i + 1) % POLIN_LENS.size()]
		var c := _w(mid.x, 0.1)
		var p := _w(a.x, 0.1)
		var q := _w(b.x, 0.1)
		_mode = M_PAVILION + 0.75   # keeps its colour by day, lit warm at night
		_tri(Vector3(c.x, g + mid.y, c.y), Vector3(p.x, g + a.y, p.y), Vector3(q.x, g + b.y, q.y), Vector3(_b.x, 0.0, _b.y), POLIN_LENS_GLASS.darkened(0.06 * (i % 3)),
				mid, a, b, 2.9)
		var proud := 0.3 + 0.05 * (2 if i == POLIN_LENS.size() - 1 else i % 2)   # no two beams that meet share a face's plane
		var p1 := _w(a.x, proud)
		var q1 := _w(b.x, proud)
		_beam(Vector3(p1.x, g + a.y, p1.y), Vector3(q1.x, g + b.y, q1.y), 0.4, Color("#b9c3a4"))
	_mode = M_STONE
	for k in 21:
		var u := 12.4 + 2.35 * k
		var cut := _polin_span(POLIN_LENS, u)
		if cut != Vector2.ZERO:
			_kquad(u - 0.09, u + 0.09, g + cut.x, g + cut.y, 0.2, POLIN_DARK.lightened(0.1))
	for y: float in [5.6, 9.2, 12.8]:   # the glazing's crossbars, from edge to edge of the lens
		var turned: Array = []
		for q: Vector2 in POLIN_LENS:
			turned.append(Vector2(q.y, q.x))
		var row := _polin_span(turned, y)
		_kquad(row.x, row.y, g + y - 0.07, g + y + 0.07, 0.24, POLIN_DARK.lightened(0.1))
	for r: Rect2 in [Rect2(5.5, 1.2, 9.5, 2.3), Rect2(53.0, 0.9, 12.0, 2.3)]:   # the planters
		var c := r.get_center()
		_lbox(c.x, c.y, r.size.x * 0.5, r.size.y * 0.5, g - 2.2, g + 1.2, concrete, M_STONE, concrete)
		_cap(_lrect(r, -0.4), g + 1.24, Color("#5f6b45"))
	# the north-west front, from the west corner northwards
	_o = west
	_a = -into
	_b = -along
	for k in 39:
		var u := 0.85 + 1.7 * k
		_polin_fin(u, g + (6.5 if u < 19.8 else (3.6 if u > 25.4 and u < 37.4 else 0.9)), crest)
	_kquad(19.8, POLIN_S, g - 2.2, g + 0.9, 0.12, POLIN_PLINTH)
	var c0 := _w(0.5, 0.14)
	var c1 := _w(19.6, 0.14)
	var tip := _w(0.0, 10.6)
	var side := _w(0.0, 0.0)
	var up := Vector3(c0.x, g + 6.3, c0.y)
	var far := Vector3(c1.x, g - 0.2, c1.y)
	var foot := Vector3(tip.x, g - 0.2, tip.y)
	var none := Vector2(-1, -1)
	var glass := Color("#4c6472")
	_mode = M_PAVILION
	_tri(up, Vector3(c1.x, g + 6.4, c1.y), far, Vector3(_b.x, 0.0, _b.y), glass.darkened(0.25), none, none, none, -1.0)
	var slope := (far - up).cross(foot - up).normalized()
	_tri(up, far, foot, slope if slope.y > 0.0 else -slope, glass, none, none, none, -1.0)
	_tri(up, foot, Vector3(side.x, g - 0.2, side.y), Vector3(-_a.x, 0.0, -_a.y), glass.darkened(0.12), none, none, none, -1.0)
	_mode = M_STONE
	var lift := (slope if slope.y > 0.0 else -slope) * 0.06
	for k in 9:   # the wedge's ribs fan out from the corner
		var on := foot.lerp(far, (k + 0.0) / 8.0)
		_beam(up + lift, on + lift, 0.14, POLIN_FINS)
	_beam(foot + lift, far + lift, 0.3, concrete)
	_lbox(31.3, 1.6, 5.8, 1.6, g - 2.2, g + 3.5, Color("#a4a8a8"), M_STONE, Color("#b9bcbb"))   # the loading dock
	_kquad(26.6, 35.0, g, g + 2.8, 3.26, Color("#5d666b"))
	_lbox(53.0, 5.6, 1.5, 5.4, g - 2.2, g + 2.3, Color("#b7b8b4"), M_STONE, concrete)       # the ramp's walls
	_lbox(59.5, 10.5, 5.0, 0.3, g - 2.2, g + 1.2, Color("#b7b8b4"), M_STONE, concrete)
	_lbox(13.0, 13.8, 1.3, 7.6, g - 2.2, g + 0.7, Color("#8fa9a7"), M_STONE, Color("#9fc0bd"))   # the rooflight in the lawn
	_collide(PackedVector2Array([c0, c1, tip]))
	for r: Rect2 in [Rect2(25.5, 0.0, 11.6, 3.2), Rect2(51.5, 0.2, 3.0, 10.8), Rect2(54.5, 10.2, 10.0, 0.6), Rect2(11.7, 6.2, 2.6, 15.2)]:
		_collide(_lrect(r))
	_o = west
	_a = along
	_b = into
	for r: Rect2 in [Rect2(5.5, 1.2, 9.5, 2.3), Rect2(53.0, 0.9, 12.0, 2.3)]:
		_collide(_lrect(r))
	# the south and east fronts carry wider-set fins
	_o = south
	_a = -into
	_b = along
	for k in 20:
		_polin_fin(1.7 + 3.37 * k, g + 0.4, crest)
	_o = east
	_a = -along
	_b = -into
	for k in 20:
		var u := 1.7 + 3.4 * k
		if absf(u - (POLIN_T - 48.6)) > 8.2:
			_polin_fin(u, g + 0.4, crest)


## Pomnik Bohaterów Getta (Natan Rapaport, 1948), from refs/polin/ (photos d00-d12, the ortho) and
## the 3D view: a 30 x 16 m platform of black basalt a metre over the plaza, steps cut into its west
## side between two blocks with menorahs, and on it a wall of dark grey-green labradorite 9.5 m
## wide, 3 m deep and 11 m tall, leaning in a little; the fighters' bronze stands out of a dark
## recess on its west face (towards the museum), the deportation relief lies along the back.
## Frame: u along the platform's long axis, +v west-south-west to the museum.
const GETTO_O := Vector2(-2031.0, -1741.0)
const GETTO_A := Vector2(0.457, 0.889)
const GETTO_B := Vector2(-0.889, 0.457)
const GETTO_WALL_V := -0.5
const GETTO_BLACK := Color("#2b2d30")
const GETTO_DECK := Color("#3f4245")
const GETTO_STONE := Color("#5a5e5d")      # labradorite, between lit #85868b and shade #4d5154
const GETTO_BRONZE := Color("#3a3a36")
const GETTO_RELIEF := Color("#4c4d49")


func _build_getto(_site: Dictionary) -> void:
	_o = GETTO_O
	_a = GETTO_A
	_b = GETTO_B
	var ring := _rect(0.0, 0.0, 15.0, 8.0)
	_g = _ground_under(ring)
	var g := _g
	var high := g
	for q in ring:   # the plaza rises across the platform: it stands clear of the highest corner
		high = maxf(high, float(map.terrain_height(q.x, q.y)))
	var base := high + 0.95
	# the platform: the deck behind, a block either side of the steps
	_lbox(0.0, -2.4, 15.0, 5.6, g - 0.4, base, GETTO_BLACK, M_STONE, GETTO_DECK)
	for u: float in [-11.4, 11.4]:
		_lbox(u, 5.6, 3.6, 2.4, g - 0.4, base, GETTO_BLACK, M_STONE, GETTO_DECK)
	for k in 5:
		var reach := 4.8 * (5 - k) / 5.0
		_lbox(0.0, 3.2 + reach * 0.5, 7.8, reach * 0.5, g - 0.4, base - 0.16 * (5 - k), GETTO_BLACK, M_STONE, GETTO_DECK.darkened(0.06 * (k % 2)))
	# the plinth and the wall, leaning in a little
	var front := GETTO_WALL_V + 1.5
	_lbox(0.0, GETTO_WALL_V, 5.2, 1.9, base, base + 0.5, GETTO_BLACK, M_STONE, GETTO_BLACK)
	var y0 := base + 0.5
	_mode = M_STONE
	_frustum(_rect(0.0, GETTO_WALL_V, 4.75, 1.5), y0, _rect(0.0, GETTO_WALL_V, 4.5, 1.3), base + 11.0, GETTO_STONE, GETTO_STONE.lightened(0.08))
	# the fighters: a tall dark recess with the figures standing out of it
	_lbox(0.0, front + 0.04, 1.9, 0.12, y0 + 0.9, y0 + 8.4, GETTO_BRONZE.darkened(0.2), M_STONE, GETTO_BRONZE)
	var figures := [[-1.2, 4.8, 0.3], [-0.6, 6.2, 0.42], [0.0, 6.9, 0.55], [0.6, 5.8, 0.42], [1.2, 4.5, 0.3]]
	for f: Array in figures:
		_lbox(float(f[0]), front + 0.3, 0.26, float(f[2]) * 0.5, y0 + 1.1, y0 + 1.1 + float(f[1]), GETTO_BRONZE.lightened(0.1), M_STONE, GETTO_BRONZE.lightened(0.05))
	# the deportation relief along the back: figures in a row
	var back := GETTO_WALL_V - 1.5
	_lbox(0.0, back - 0.04, 3.6, 0.12, y0 + 2.4, y0 + 6.2, GETTO_RELIEF, M_STONE, GETTO_RELIEF)
	for k in 7:
		_lbox(-3.0 + k, back - 0.2, 0.3, 0.1, y0 + 2.7, y0 + 5.2 + 0.35 * (k % 3), GETTO_RELIEF.lightened(0.1), M_STONE, GETTO_RELIEF)
	# wreaths at the foot, menorahs on polished blocks at the steps' ends
	for u: float in [-2.2, 0.0, 2.2]:
		_prism(_circle(_w(u, front + 1.1), 0.5, 7), base, base + 0.22, Color("#3f6a33"), Color("#b0413e") if u == 0.0 else Color("#d8d3c4"))
	for u: float in [-9.0, 9.0]:
		_lbox(u, 6.4, 0.9, 0.9, base, base + 1.0, GETTO_BLACK, M_STONE, GETTO_BLACK.lightened(0.06))
		_menorah(_w(u, 6.4), base + 1.0, 1.2)
	_collide(ring)


## A seven-branched bronze candlestick standing at p on y, `s` its scale (1 = 2 m tall), the arms
## across the frame's u.
func _menorah(p: Vector2, y: float, s: float) -> void:
	var foot := Vector3(p.x, y, p.y)
	var up := Vector3.UP * s
	var side := Vector3(_a.x, 0.0, _a.y) * s
	_beam(foot, foot + up * 1.9, 0.12 * s, GETTO_BRONZE)
	_beam(foot - side * 0.3, foot + side * 0.3, 0.14 * s, GETTO_BRONZE)
	for k in 3:
		var r := 0.28 * (k + 1)
		var low := 0.95 - 0.22 * k
		for sd: float in [-1.0, 1.0]:
			var elbow := foot + up * low + side * sd * r
			_beam(foot + up * low, elbow, 0.08 * s, GETTO_BRONZE)
			_beam(elbow, foot + up * 1.9 + side * sd * r, 0.08 * s, GETTO_BRONZE)


# --- The monuments pass, part 2 (photo builds, 2026-11-02) ---------------------------------------

## Seven monuments built from the Mac's photo reports (docs/landmarks/photo-reports/: Commons
## photos and the GUGiK ortho read in game coordinates). Until now each stood as a generic OSM
## piece (tools/bake_monuments.py); they are in its SKIP list now. Each has its own frame
## (_o, _a forward / the way it faces, _b = its right) and a small zone that drops the mapped
## specks under it (Słowacki's OSM parts).
const NIKE := Vector2(-1010.0, -1317.0)
const NIKE_A := Vector2(0.7071, -0.7071)        # she lunges north-east, toward Trasa W-Z
const NIKE_GRANITE := Color("#c8c0b0")
const NIKE_BRONZE := Color("#2e302c")
const SLOWACKI := Vector2(-1480.0, -978.0)
const SLOWACKI_A := Vector2(1.0, 0.0)           # east, out to Plac Bankowy, his back to the palace
const SLOWACKI_STONE := Color("#4a4a4c")
const SLOWACKI_BRONZE := Color("#33342f")
const STARZYNSKI := Vector2(-1499.0, -1101.0)
const STARZYNSKI_A := Vector2(0.7071, 0.7071)   # south-east, the Blue Tower behind him
const STARZYNSKI_BRONZE := Color("#3d3a33")
const MALY := Vector2(-981.0, -1689.0)
const MALY_A := Vector2(0.924, 0.383)           # away from the city wall (NNE-SSW) to Podwale
const MALY_BRICK := Color("#b5573c")
const MALY_BRONZE := Color("#4a4c48")
const KILINSKI := Vector2(-896.0, -1573.0)
const KILINSKI_A := Vector2(-0.7071, 0.7071)    # south-west, along Podwale
const KILINSKI_GRANITE := Color("#2d2d2f")
const KILINSKI_BRONZE := Color("#35362f")
const UMSCHLAG := Vector2(-2382.0, -2020.0)
const UMSCHLAG_A := Vector2(0.870, -0.493)      # along Stawki; +v (its right) is the street side
const UMSCHLAG_MARBLE := Color("#dadad6")
const UMSCHLAG_BLACK := Color("#26282a")
const WSCHOD := Vector2(-1718.0, -2183.0)
const WSCHOD_A := Vector2(0.991, -0.131)        # along Muranowska's median, east: the way the wagon faces
const WSCHOD_STONE := Color("#8e8478")
const WSCHOD_BRONZE := Color("#3e3f33")
const MON_GREEN := Color("#4d6b3a")
const MON_LANTERN := Color("#ffd9a0")


func _find_monuments() -> void:
	_mon_frame(NIKE, NIKE_A)
	_add_site("nike", [_rect(0.0, 0.0, 3.2, 3.2)])
	_mon_frame(SLOWACKI, SLOWACKI_A)
	_add_site("slowacki", [_rect(0.0, 0.0, 6.2, 5.2)])
	_mon_frame(STARZYNSKI, STARZYNSKI_A)
	_add_site("starzynski", [_rect(-0.5, 0.0, 2.4, 2.8)])
	_mon_frame(MALY, MALY_A)
	_add_site("maly_powstaniec", [_rect(-1.0, 0.0, 2.2, 2.2)])
	_mon_frame(KILINSKI, KILINSKI_A)
	_add_site("kilinski", [_rect(0.0, 0.0, 2.3, 2.3)])
	_mon_frame(UMSCHLAG, UMSCHLAG_A)
	_add_site("umschlagplatz", [_rect(0.0, 0.0, 8.2, 5.2)])
	_mon_frame(WSCHOD, WSCHOD_A)
	_add_site("pomnik_wschod", [_rect(0.9, 0.0, 23.9, 4.6)])


## A standing bronze figure `h` tall from y in the current frame (u forward, +v his right), the
## same build as de Gaulle's: with `stride` > 0 the legs walk (that much step at 3.3 m), else a
## cloak falls to the feet (`flare` widens its hem). `lh`/`rh` are the hands (u, v, height) at
## the 3.3 m scale; `cap` a fur cap's height (0: bare head). Returns the right hand's point.
func _mon_figure(y: float, h: float, col: Color, stride: float, lh: Vector3, rh: Vector3, flare := 1.0, cap := 0.0) -> Vector3:
	var k := h / 3.3
	var none := Color(0, 0, 0, 0)
	var hem := y
	if stride > 0.0:
		hem = y + 1.0 * k
		for side: float in [1.0, -1.0]:
			var hip := _w(0.0, 0.14 * side * k)
			var foot := _w(stride * 0.5 * side * k, 0.15 * side * k)
			_beam(Vector3(hip.x, y + 1.62 * k, hip.y), Vector3(foot.x, y + 0.08 * k, foot.y), 0.24 * k, col)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.34 * k * flare, 0.33 * k * flare), hem, _rect(0.0, 0.0, 0.23 * k, 0.27 * k), y + 1.75 * k, col)
	_prism(_rect(0.0, 0.0, 0.2 * k, 0.27 * k), y + 1.75 * k, y + 2.5 * k, col, none, M_STONE)
	_frustum(_rect(0.0, 0.0, 0.2 * k, 0.29 * k), y + 2.5 * k, _rect(0.0, 0.0, 0.14 * k, 0.18 * k), y + 2.66 * k, col, col)
	for arm: Array in [[-1.0, lh], [1.0, rh]]:
		var hand: Vector3 = arm[1]
		_beam(_mon_p(0.0, 0.31 * float(arm[0]) * k, y + 2.55 * k), _mon_p(hand.x * k, hand.y * k, y + hand.z * k), 0.13 * k, col)
	_prism(_rect(0.0, 0.0, 0.06 * k, 0.06 * k), y + 2.62 * k, y + 2.72 * k, col, none, M_STONE)
	_prism(_rect(0.02 * k, 0.0, 0.11 * k, 0.1 * k), y + 2.72 * k, y + 2.98 * k, col, col if cap <= 0.0 else none, M_STONE, M_STONE)
	if cap > 0.0:
		_frustum(_circle(_w(0.0, 0.0), 0.13 * k, 8), y + 2.98 * k, _circle(_w(0.0, 0.0), 0.15 * k, 8), y + (2.98 + cap) * k, col.darkened(0.1), col.darkened(0.15))
	return _mon_p(rh.x * k, rh.y * k, y + rh.z * k)


## A flat quad from its four corners, the normal from its own geometry (bronze cloaks, plates).
func _mon_sheet(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n := (b - a).cross(d - a).normalized()
	_quad(a, b, c, d, n, col)


## A vertical half disc standing on y across the frame's u (centre cu, cv), radius r, depth d.
func _mon_halfdisc(cu: float, cv: float, y: float, r: float, d: float, col: Color) -> void:
	var n := 10
	var nb := Vector3(_b.x, 0.0, _b.y)
	for i in n:
		var t0 := PI * i / n
		var t1 := PI * (i + 1) / n
		for side: float in [-1.0, 1.0]:
			var v := cv + side * d * 0.5
			_tri(_mon_p(cu, v, y), _mon_p(cu + r * cos(t0), v, y + r * sin(t0)), _mon_p(cu + r * cos(t1), v, y + r * sin(t1)),
					nb * side, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		var tm := (t0 + t1) * 0.5
		var out := Vector3(_a.x * cos(tm), sin(tm), _a.y * cos(tm)).normalized()
		_quad(_mon_p(cu + r * cos(t0), cv - d * 0.5, y + r * sin(t0)), _mon_p(cu + r * cos(t1), cv - d * 0.5, y + r * sin(t1)),
				_mon_p(cu + r * cos(t1), cv + d * 0.5, y + r * sin(t1)), _mon_p(cu + r * cos(t0), cv + d * 0.5, y + r * sin(t0)), out, col)


## Pomnik Bohaterów Warszawy, the Warsaw Nike (Marian Konieczny, 1964), from refs/nike/: a
## light granite pylon 3 m square at the foot, tapering, 9 m tall, "BOHATEROM WARSZAWY
## 1939-1945" low on its south-east face (the open side of the path loop); on it the dark
## bronze Nike, about 5 m, lunging north-east, the left arm up, the sword swung up and back in
## the right, her cloak flying. Shrub beds round the foot, open to the path on the south-east.
func _build_nike(_site: Dictionary) -> void:
	_mon_frame(NIKE, NIKE_A)
	_g = _ground_under(_rect(0.0, 0.0, 2.2, 2.2))
	var g := _g
	_lbox(0.0, 0.0, 3.2, 3.2, g - 0.3, g + 0.1, Color("#a9a49a"), M_STONE, Color("#b4afa5"))
	_lbox(0.0, 0.0, 2.1, 2.1, g + 0.1, g + 0.55, NIKE_GRANITE.darkened(0.06), M_STONE, NIKE_GRANITE)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 1.5, 1.5), g + 0.55, _rect(0.0, 0.0, 1.2, 1.2), g + 9.0, NIKE_GRANITE, NIKE_GRANITE.lightened(0.04))
	_lbox(0.0, 1.47, 1.0, 0.05, g + 1.3, g + 2.1, Color("#3a3834"))
	for bed: Array in [[-4.3, 0.0, 0.6, 2.6], [0.0, -4.3, 2.6, 0.6], [4.3, 0.0, 0.6, 2.6]]:
		_lbox(float(bed[0]), float(bed[1]), float(bed[2]), float(bed[3]), g - 0.2, g + 0.7, MON_GREEN, M_STONE, MON_GREEN.lightened(0.1))
	var y := g + 9.0
	var bz := NIKE_BRONZE
	_lbox(0.0, 0.0, 0.9, 0.7, y, y + 0.3, bz)
	y += 0.3
	# legs: the back one stretched, the front one bent at the knee
	_beam(_mon_p(-0.15, 0.1, y + 2.2), _mon_p(-1.1, 0.2, y + 0.1), 0.38, bz)
	_beam(_mon_p(0.15, -0.1, y + 2.2), _mon_p(0.8, -0.15, y + 1.3), 0.38, bz)
	_beam(_mon_p(0.8, -0.15, y + 1.3), _mon_p(0.85, -0.2, y + 0.1), 0.36, bz)
	# the skirt and the body, leaning into the lunge
	_frustum(_rect(0.2, 0.0, 0.7, 0.5), y + 1.2, _rect(0.3, 0.0, 0.4, 0.4), y + 2.4, bz)
	_frustum(_rect(0.3, 0.0, 0.4, 0.4), y + 2.4, _rect(0.6, 0.0, 0.32, 0.45), y + 3.6, bz, bz)
	_beam(_mon_p(0.62, 0.0, y + 3.5), _mon_p(0.8, 0.0, y + 4.1), 0.38, bz)
	# the left arm up and forward, the right with the sword up and back
	_beam(_mon_p(0.6, -0.42, y + 3.45), _mon_p(1.6, -0.6, y + 4.7), 0.18, bz)
	_beam(_mon_p(0.6, 0.42, y + 3.45), _mon_p(-0.1, 0.7, y + 4.6), 0.18, bz)
	_beam(_mon_p(-0.1, 0.7, y + 4.6), _mon_p(-1.3, 0.8, y + 5.4), 0.1, bz.lightened(0.12))
	_beam(_mon_p(-0.05, 0.45, y + 4.55), _mon_p(-0.15, 0.95, y + 4.65), 0.08, bz)
	# the cloak flying back from her shoulders
	_mon_sheet(_mon_p(0.45, -0.45, y + 3.5), _mon_p(0.45, 0.45, y + 3.5), _mon_p(-1.4, 0.7, y + 2.6), _mon_p(-1.4, -0.9, y + 2.9), bz.darkened(0.05))
	_collide(_rect(0.0, 0.0, 2.1, 2.1))


## Pomnik Juliusza Słowackiego on Plac Bankowy, from refs/slowacki/: a broad two-step dark
## granite platform (12 x 10 m), a dark granite pillar 1.8 m square and 6 m tall with the name
## cut in its face, the poet on it in a long cloak, head down, 4.5 m of dark bronze, looking
## east over the square with Corazzi's arcaded palace behind; two-lantern lamps on the
## platform's corners. The OSM parts under it (the platform and the pillar as boxes) go.
func _build_slowacki(_site: Dictionary) -> void:
	_mon_frame(SLOWACKI, SLOWACKI_A)
	_g = _ground_under(_rect(0.0, 0.0, 6.0, 5.0))
	var g := _g
	var st := SLOWACKI_STONE
	_lbox(0.0, 0.0, 6.0, 5.0, g - 0.3, g + 0.2, st.darkened(0.06), M_STONE, st.lightened(0.08))
	_lbox(0.0, 0.0, 5.2, 4.2, g + 0.2, g + 0.45, st.darkened(0.04), M_STONE, st.lightened(0.05))
	_lbox(0.0, 0.0, 1.15, 1.15, g + 0.45, g + 1.0, Color("#2e2e30"))
	_lbox(0.0, 0.0, 0.9, 0.9, g + 1.0, g + 6.2, Color("#353537"))
	_lbox(0.0, 0.0, 1.05, 1.05, g + 6.2, g + 6.45, Color("#2e2e30"), M_STONE, Color("#3a3a3c"))
	_lbox(0.93, 0.0, 0.03, 0.55, g + 4.9, g + 5.25, Color("#9a968c"))
	_mon_figure(g + 6.45, 4.4, SLOWACKI_BRONZE, 0.0, Vector3(0.25, -0.15, 1.95), Vector3(0.25, 0.12, 2.05), 1.3)
	for corner: Vector2 in [Vector2(5.0, 4.0), Vector2(5.0, -4.0), Vector2(-5.0, 4.0), Vector2(-5.0, -4.0)]:
		var top := g + 4.2
		_beam(_mon_p(corner.x, corner.y, g + 0.45), _mon_p(corner.x, corner.y, top + 0.1), 0.14, Color("#2a2a2a"))
		_beam(_mon_p(corner.x - 0.5, corner.y, top), _mon_p(corner.x + 0.5, corner.y, top), 0.08, Color("#2a2a2a"))
		for du: float in [-0.45, 0.45]:
			_prism(_square(_w(corner.x + du, corner.y), 0.15), top + 0.04, top + 0.5, MON_LANTERN, MON_LANTERN, M_LAMP, M_LAMP)
	_collide(_rect(0.0, 0.0, 6.0, 5.0))


## Pomnik Stefana Starzyńskiego on Plac Bankowy, from refs/starzynski/: the mayor of 1939
## sinking into a huge faceted bronze armchair of folded plates, only his head and shoulders
## and his hands on its edge above it, on a low rough granite block with STARZYŃSKI cut in it;
## at the foot of the Blue Tower, facing south-east over the square.
func _build_starzynski(_site: Dictionary) -> void:
	_mon_frame(STARZYNSKI, STARZYNSKI_A)
	_g = _ground_under(_rect(0.0, 0.0, 1.25, 2.0))
	var g := _g
	var bz := STARZYNSKI_BRONZE
	_lbox(0.0, 0.0, 1.25, 2.0, g - 0.2, g + 1.2, Color("#8b8984"), M_STONE, Color("#9a9893"))
	_lbox(1.27, 0.0, 0.03, 1.5, g + 0.45, g + 0.85, Color("#4a4844"))
	_lbox(-2.3, 0.0, 0.45, 2.6, g - 0.2, g + 0.6, MON_GREEN, M_STONE, MON_GREEN.lightened(0.1))
	_mode = M_STONE
	# the chair: a mass leaning back, and its folded plates standing up behind like broken slabs
	_frustum(_rect(-0.1, 0.0, 1.05, 1.9), g + 1.2, _rect(-0.55, 0.0, 0.45, 1.6), g + 3.6, bz, bz.lightened(0.06))
	var plates := [[-1.35, 4.0, 0.05], [-0.5, 4.3, -0.04], [0.5, 4.15, 0.04], [1.35, 3.8, -0.05]]
	for p: Array in plates:
		var v := float(p[0])
		_frustum(_rect(-0.55, v, 0.3, 0.42), g + 2.0, _rect(-0.95, v * (1.1 + float(p[2])), 0.12, 0.3), g + float(p[1]), bz.lightened(0.04), bz)
	# the mayor: shoulders and head above the chair's front, his hands on its edge
	_lbox(0.3, 0.0, 0.25, 0.48, g + 2.6, g + 3.05, bz.darkened(0.04))
	_lbox(0.35, 0.0, 0.13, 0.12, g + 3.05, g + 3.4, bz.darkened(0.04))
	for side: float in [-1.0, 1.0]:
		_lbox(0.85, 0.55 * side, 0.12, 0.09, g + 2.2, g + 2.36, bz.lightened(0.05))
	_collide(_rect(0.0, 0.0, 1.3, 2.05))


## Pomnik Małego Powstańca on Podwale (Jerzy Jarnuszkiewicz, 1983), from refs/maly_powstaniec/:
## a 1.4 m bronze boy in a far-too-big helmet with a white and red band, a submachine gun on
## its strap, on a narrow dark stone post; behind him against the inner face of the city wall
## a semicircular brick terrace with cobbles, a low brick wall, a black railing on its back
## edge, a bronze plaque, red and white flowers and grave candles.
func _build_maly_powstaniec(_site: Dictionary) -> void:
	_mon_frame(MALY, MALY_A)
	_g = _ground_under(_rect(-1.0, 0.0, 2.0, 2.0))
	var g := _g
	# the terrace floor: a half disc behind the post, opening forward
	var floor := PackedVector2Array()
	var arc: Array[Vector2] = []
	for i in 9:
		var t := PI * 0.5 + PI * i / 8.0
		arc.append(Vector2(-1.0 + 2.1 * cos(t), 2.1 * sin(t)))
	for q: Vector2 in arc:
		floor.append(_w(q.x, q.y))
	floor.append(_w(0.9, -2.1))
	floor.append(_w(0.9, 2.1))
	_prism(floor, g - 0.2, g + 0.08, MALY_BRICK.darkened(0.1), Color("#8d8a84"), M_STONE, M_STONE)
	# the low brick wall round the arc, the railing along its back
	for i in 8:
		var a0: Vector2 = arc[i]
		var a1: Vector2 = arc[i + 1]
		var c0 := Vector2(-1.0, 0.0)
		var seg := PackedVector2Array([_w(a0.x, a0.y), _w(a1.x, a1.y), _wl(c0 + (a1 - c0) * 0.85), _wl(c0 + (a0 - c0) * 0.85)])
		_prism(seg, g + 0.08, g + 0.65, MALY_BRICK, MALY_BRICK.lightened(0.08), M_STONE, M_STONE)
	for i in range(2, 7):
		var a0: Vector2 = arc[i]
		var a1: Vector2 = arc[i + 1]
		_beam(Vector3(_wl(a0).x, g + 0.65, _wl(a0).y), Vector3(_wl(a0).x, g + 1.5, _wl(a0).y), 0.05, Color("#1f1f20"))
		_beam(Vector3(_wl(a0).x, g + 1.45, _wl(a0).y), Vector3(_wl(a1).x, g + 1.45, _wl(a1).y), 0.05, Color("#1f1f20"))
	_beam(Vector3(_wl(arc[7]).x, g + 0.65, _wl(arc[7]).y), Vector3(_wl(arc[7]).x, g + 1.5, _wl(arc[7]).y), 0.05, Color("#1f1f20"))
	_lbox(-2.9, 0.0, 0.04, 0.45, g + 0.6, g + 1.25, Color("#6b5a3e"))
	# flowers (red and white) and candles on the terrace
	var beds := [[-2.3, -1.0, Color("#c0392b")], [-2.5, 0.0, Color("#eeeeea")], [-2.3, 1.0, Color("#c0392b")]]
	for b: Array in beds:
		_lbox(float(b[0]), float(b[1]), 0.3, 0.32, g + 0.08, g + 0.36, b[2], M_STONE, b[2])
	for cv: float in [-0.6, -0.3, 0.3, 0.6]:
		_prism(_square(_w(-0.2, cv), 0.06), g + 0.08, g + 0.26, Color("#d9442f"), Color("#ffb347"), M_LAMP, M_LAMP)
	# the post and the boy on it
	_lbox(0.6, 0.0, 0.25, 0.25, g + 0.08, g + 1.38, Color("#3b3b3c"))
	_o = _w(0.6, 0.0)
	var y := g + 1.38
	var h := 1.45
	var k := h / 3.3
	_mon_figure(y, h, MALY_BRONZE, 0.3, Vector3(0.35, -0.1, 1.95), Vector3(0.3, 0.2, 1.75), 1.15)
	# the helmet, far too big, with its white and red band
	var head := _w(0.02 * k, 0.0)
	_mode = M_STONE
	_frustum(_circle(head, 0.2, 8), y + 2.86 * k, _circle(head, 0.1, 8), y + 3.3 * k, MALY_BRONZE.darkened(0.05), MALY_BRONZE.darkened(0.05))
	_prism(_circle(head, 0.205, 8), y + 2.86 * k, y + 2.92 * k, Color("#eeeeea"), Color(0, 0, 0, 0), M_STONE)
	_prism(_circle(head, 0.205, 8), y + 2.92 * k, y + 2.98 * k, Color("#c0392b"), Color(0, 0, 0, 0), M_STONE)
	_beam(_mon_p(0.42 * k, 0.28 * k, y + 1.55 * k), _mon_p(0.48 * k, -0.25 * k, y + 2.1 * k), 0.06, Color("#2a2a2a"))
	_o = MALY
	_collide(_rect(-1.0, 0.0, 2.2, 2.2))


## Pomnik Jana Kilińskiego on Podwale (Stanisław Jackowski, 1936; here since 1959), from
## refs/kilinski/: a polished dark granite pedestal 2 m square and 4.5 m tall with a bronze
## plaque, on two steps; on it the shoemaker of the 1794 Rising striding south-west along
## Podwale in his long kontusz and fur cap, the sabre raised high in his right hand, the left
## at his belt.
func _build_kilinski(_site: Dictionary) -> void:
	_mon_frame(KILINSKI, KILINSKI_A)
	_g = _ground_under(_rect(0.0, 0.0, 2.2, 2.2))
	var g := _g
	var gr := KILINSKI_GRANITE
	_lbox(0.0, 0.0, 2.2, 2.2, g - 0.3, g + 0.3, Color("#6f6e6b"), M_STONE, Color("#7d7c79"))
	_lbox(0.0, 0.0, 1.75, 1.75, g + 0.3, g + 0.6, Color("#5f5e5b"), M_STONE, Color("#6d6c69"))
	_lbox(0.0, 0.0, 1.15, 1.15, g + 0.6, g + 1.0, gr, M_STONE, gr.lightened(0.06))
	_lbox(0.0, 0.0, 1.0, 1.0, g + 1.0, g + 4.1, gr.lightened(0.03))
	_lbox(0.0, 0.0, 1.15, 1.15, g + 4.1, g + 4.5, gr, M_STONE, gr.lightened(0.06))
	_lbox(1.03, 0.0, 0.03, 0.5, g + 2.2, g + 3.0, Color("#5d5440"))
	var bz := KILINSKI_BRONZE
	var hand := _mon_figure(g + 4.5, 3.5, bz, 0.9, Vector3(0.05, -0.38, 1.6), Vector3(0.1, 0.45, 3.55), 1.15, 0.24)
	var k := 3.5 / 3.3
	var tip := hand + Vector3(_a.x, 0.0, _a.y) * 0.3 * k + Vector3.UP * 1.0 * k
	_beam(hand, tip, 0.06 * k, bz.lightened(0.15))
	_collide(_rect(0.0, 0.0, 2.2, 2.2))


## Pomnik Umschlagplatz (Hanna Szmalenberg and Władysław Klamerus, 1988), from
## refs/umschlagplatz/: an open-topped enclosure of white-grey marble slabs, 16 m along Stawki,
## 10 m deep and 4 m high; in the middle of the street side a tall narrow gate under a black
## stone semicircle; a black band round the outside at two thirds of the height with the name
## cut in it; the names on the walls inside. A quiet place: no props, no gags.
func _build_umschlagplatz(_site: Dictionary) -> void:
	_mon_frame(UMSCHLAG, UMSCHLAG_A)
	_g = _ground_under(_rect(0.0, 0.0, 8.0, 5.0))
	var g := _g
	var m := UMSCHLAG_MARBLE
	var bk := UMSCHLAG_BLACK
	var top := g + 4.0
	_mode = M_STONE
	_cap(_rect(0.0, 0.0, 7.6, 4.6), g + 0.06, Color("#bdbdb8"))
	_lbox(0.0, -4.8, 8.0, 0.2, g - 0.3, top, m, M_STONE, m.lightened(0.04))
	for s: float in [-1.0, 1.0]:
		_lbox(7.8 * s, 0.0, 0.2, 4.6, g - 0.3, top, m, M_STONE, m.lightened(0.04))
		_lbox(4.7 * s, 4.8, 3.3, 0.2, g - 0.3, top, m, M_STONE, m.lightened(0.04))
		_lbox(1.1 * s, 4.8, 0.3, 0.3, g - 0.3, g + 4.6, m.darkened(0.03), M_STONE, m)
		# the black band outside, at two thirds of the height
		_lbox(8.03 * s, 0.0, 0.03, 5.0, g + 2.6, g + 3.1, bk)
		_lbox(4.7 * s, 5.03, 3.3, 0.03, g + 2.6, g + 3.1, bk)
		# the names: a slightly darker field on the side walls inside
		_lbox(7.57 * s, 0.0, 0.03, 3.8, g + 0.8, g + 3.4, m.darkened(0.08))
	_lbox(0.0, -5.03, 8.06, 0.03, g + 2.6, g + 3.1, bk)
	_lbox(0.0, -4.57, 6.5, 0.03, g + 0.8, g + 3.4, m.darkened(0.08))
	# the gate: a lintel over the narrow opening, the black semicircle on it
	_lbox(0.0, 4.8, 0.8, 0.3, g + 3.9, g + 4.6, bk)
	_mon_halfdisc(0.0, 4.8, g + 4.6, 1.4, 0.4, bk)
	_collide(_rect(0.0, 0.0, 8.1, 5.1))


## Pomnik Poległym i Pomordowanym na Wschodzie (Maksymilian Biskupski, 1995), from
## refs/pomnik_wschod/: in Muranowska's wide median a bronze railway flatcar piled with crosses
## (Latin and Orthodox, a matzevah and a Muslim tombstone among them), up to 6 m over the
## street, at the east end of a track of 41 bronze sleepers with the places' names, laid on a
## low mound of rounded field stones 37 m long. Respectful, like Umschlagplatz.
func _build_pomnik_wschod(_site: Dictionary) -> void:
	_mon_frame(WSCHOD, WSCHOD_A)
	_g = _ground_under(_rect(0.0, 0.0, 22.0, 2.0))
	var g := _g
	var bz := WSCHOD_BRONZE
	_lbox(0.9, 0.0, 23.9, 4.6, g - 0.3, g + 0.05, Color("#77746f"), M_STONE, Color("#827f79"))
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 22.2, 2.0), g + 0.05, _rect(0.0, 0.0, 22.0, 1.5), g + 0.45, WSCHOD_STONE, WSCHOD_STONE.lightened(0.05))
	# the 41 named sleepers west of the wagon, and the plain ones under it
	for i in 48:
		var u := -21.6 + 0.9 * i
		_lbox(u, 0.0, 0.13, 1.3, g + 0.45, g + 0.6, bz.lightened(0.04 * (i % 3)), M_STONE, bz.lightened(0.08))
	for s: float in [-1.0, 1.0]:
		_lbox(0.0, 0.72 * s, 21.9, 0.04, g + 0.6, g + 0.72, bz.lightened(0.12))
	# the flatcar on its two bogies at the track's east end
	for u: float in [16.4, 20.6]:
		_lbox(u, 0.0, 0.9, 0.85, g + 0.72, g + 1.1, bz.darkened(0.15))
	_lbox(18.5, 0.0, 3.5, 1.25, g + 1.1, g + 1.4, bz.darkened(0.08), M_STONE, bz)
	# the crosses, packed and leaning a little; every fourth Orthodox
	var rng := RandomNumberGenerator.new()
	rng.seed = 1795
	var deck := g + 1.4
	for i in 24:
		var cu := rng.randf_range(15.4, 21.6)
		var cv := rng.randf_range(-0.95, 0.95)
		var hh := rng.randf_range(2.2, 4.6)
		var lean := Vector3(rng.randf_range(-0.25, 0.25), 0.0, rng.randf_range(-0.25, 0.25))
		var foot := _mon_p(cu, cv, deck)
		var head := foot + Vector3.UP * hh + lean
		var col := bz.lightened(rng.randf_range(0.0, 0.12))
		_beam(foot, head, 0.14, col)
		var arm := 0.28 * hh
		var at := foot.lerp(head, 0.74)
		var across := Vector3(_b.x, 0.0, _b.y) * arm * 0.5 if i % 2 == 0 else Vector3(_a.x, 0.0, _a.y) * arm * 0.5
		_beam(at - across, at + across, 0.12, col)
		if i % 4 == 1:
			var top := foot.lerp(head, 0.88)
			_beam(top - across * 0.5, top + across * 0.5, 0.1, col)
			var low := foot.lerp(head, 0.4)
			_beam(low - across * 0.5 - Vector3.UP * 0.12, low + across * 0.5 + Vector3.UP * 0.12, 0.1, col)
	# the matzevah (a round-topped slab) and the Muslim tombstone (a pointed one)
	_lbox(16.0, -0.6, 0.08, 0.35, deck, deck + 1.2, bz.lightened(0.1))
	_frustum(_rect(16.0, -0.6, 0.08, 0.35), deck + 1.2, _rect(16.0, -0.6, 0.08, 0.18), deck + 1.42, bz.lightened(0.1), bz.lightened(0.1))
	_lbox(21.2, 0.55, 0.08, 0.25, deck, deck + 1.0, bz.lightened(0.06))
	_pyramid(_rect(21.2, 0.55, 0.08, 0.25), deck + 1.0, deck + 1.4, bz.lightened(0.06))
	# the cobbled apron round it (4.6 m each side, 2 m past the buffers): the kerb a car meets
	_collide(_rect(0.9, 0.0, 23.9, 4.6))


# --- The Dekalog estate and the Inflancka pools (F's photos, 2026-11-07) -------------------------

## The large-panel estate between Inflancka, Dzika and Stawki where Kieślowski shot most of the
## Dekalog (mapadekalogu.pl: Dzika 6, episodes I, IV, VI), from F's photo set
## (~/Documents/warsaw-kieslowski-photos, rows K01-K08: Dzika 6 from the south 2026, two 1970s
## fronts, GUGiK ortho and the city's 2018 oblique flights; spec docs/landmarks/specs/dekalog_estate.md).
## Five 14-storey slabs, each a chain of staggered segments: pale cream plaster with punched windows,
## narrow ochre stair strips where one segment steps back from the next, blank gable ends, and
## at both ends of every segment's long face a stack of white concrete balconies, one per floor.
## Dark flat roofs with lift houses. OpenStreetMap draws them with every balcony notch; the model
## simplifies the outline to the segments (DE_SIMPLIFY) and builds the balconies itself.
## Interior points of the five OSM outlines (Dzika 6 is radoslawa.gd's): Inflancka 15, Inflancka 19, Inflancka 11,
## Dzika 19/23, Stawki 6.
const DE_AT := [Vector2(-2522.3, -2182.1), Vector2(-2427.1, -2241.4), Vector2(-2522.9, -2328.4),
		Vector2(-2343.4, -2208.7), Vector2(-2248.0, -2192.1)]

const DE_SIMPLIFY := 1.8
const DE_FLOORS := 14
const DE_FLOOR := 2.95                 # the S_PUNCHED shader's floor height
const DE_ATTIC := 0.9
const DE_FACE := 9.0                   # a long face at least this long carries balconies
const DE_BAL_W := 3.2                  # a balcony stack's width along the face
const DE_BAL_D := 1.25                 # how far it stands out
const DE_BAL_IN := 0.5                 # held in from the face's ends
const DE_PLASTER := Color("#ece3c8")   # the 2026 photo: pale cream
const DE_GABLE := Color("#e2d7b8")
const DE_STAIR := Color("#d9b874")     # the ochre stair strips between segments
const DE_SLAB := Color("#f2f0ea")      # the balconies' white concrete
const DE_PARAPET := Color("#e9e7df")
const DE_ROOF := Color("#55585c")
const DE_LIFT := Color("#d8cfb4")


func _find_dekalog_estate() -> void:
	var zones: Array[PackedVector2Array] = []
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in DE_AT:
		var q := _outline_at(at)
		if q.size() >= 3:
			zones.append(_largest(Geometry2D.offset_polygon(q, 2.5, Geometry2D.JOIN_MITER)))
			outlines.append(q)
	_add_site("dekalog_estate", zones)
	if not sites.is_empty() and sites[-1]["key"] == "dekalog_estate":
		sites[-1]["outlines"] = outlines


func _build_dekalog_estate(site: Dictionary) -> void:
	for raw: PackedVector2Array in site["outlines"]:
		var poly := _simplify(raw, DE_SIMPLIFY)
		if poly.size() < 3:
			continue
		_dekalog_slab(poly)
	_mode = M_STONE


## One staggered slab: walls by face kind, the roof, lift houses, the balcony stacks, the ring.
func _dekalog_slab(poly: PackedVector2Array) -> void:
	_g = _ground_under(poly)
	var g := _g
	var top := g + DE_FLOOR * DE_FLOORS + DE_ATTIC
	# The long axis: the direction the longest run of parallel edges adds up along.
	var axis := Vector2.ZERO
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > axis.length():
			axis = e
	axis = axis.normalized()
	var run := 0.0
	var faces: Array = []
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var len := a.distance_to(b)
		var o := _out(poly, a, b)
		var end_on := absf(o.dot(axis)) > 0.7
		if end_on and len < DE_FACE:
			_mode = M_STONE
			_wall(a, b, g - 0.4, top + 0.6, o, DE_STAIR, run)
		elif end_on:
			_mode = M_STONE
			_wall(a, b, g - 0.4, top, o, DE_GABLE, run)
		else:
			_mode = M_SKIN + float(S_PUNCHED) / 16.0
			_wall(a, b, g - 0.4, top, o, DE_PLASTER, run)
			if len >= DE_FACE:
				faces.append([a, b, o])
		run += len
	_mode = M_STONE
	_cap(poly, top, DE_ROOF)
	# Lift houses over each segment's middle: one every ~22 m along the axis.
	var c0 := _centre(poly)
	var span := 0.0
	for q in poly:
		span = maxf(span, absf((q - c0).dot(axis)))
	var across := Vector2(-axis.y, axis.x)
	var n := maxi(1, roundi(span * 2.0 / 22.0))
	for k in n:
		var p := c0 + axis * span * (-1.0 + (2.0 * k + 1.0) / n) * 0.85
		if not Geometry2D.is_point_in_polygon(p, poly):
			continue
		_prism(PackedVector2Array([p - axis * 2.4 - across * 1.8, p + axis * 2.4 - across * 1.8, p + axis * 2.4 + across * 1.8,
				p - axis * 2.4 + across * 1.8]), top, top + 2.8, DE_LIFT, DE_ROOF, M_STONE, M_STONE)
	# The balcony stacks: at both ends of each long face, floors 1 to 13.
	for f: Array in faces:
		var a: Vector2 = f[0]
		var b: Vector2 = f[1]
		var o: Vector2 = f[2]
		var d := (b - a).normalized()
		for end: Array in [[a + d * DE_BAL_IN, a + d * (DE_BAL_IN + DE_BAL_W)], [b - d * (DE_BAL_IN + DE_BAL_W), b - d * DE_BAL_IN]]:
			_dekalog_stack(end[0], end[1], o, g, top)
	_collide(poly)


## A stack of balconies on the face between p and q, standing out along o: a slab and a solid
## parapet front with short sides on every floor above the ground floor.
func _dekalog_stack(p: Vector2, q: Vector2, o: Vector2, g: float, top: float) -> void:
	var p2 := p + o * DE_BAL_D
	var q2 := q + o * DE_BAL_D
	var d := (q - p).normalized()
	_mode = M_STONE
	for n in range(1, DE_FLOORS):
		var y := g + DE_FLOOR * n
		if y + 1.1 > top:
			break
		var slab := PackedVector2Array([p, q, q2, p2])
		if Geometry2D.is_polygon_clockwise(slab):
			slab.reverse()
		_prism(slab, y - 0.18, y, DE_SLAB, DE_SLAB, M_STONE, M_STONE)
		_wall(p2, q2, y, y + 1.05, o, DE_PARAPET)
		_wall(p, p2, y, y + 1.05, -d, DE_PARAPET)
		_wall(q2, q, y, y + 1.05, d, DE_PARAPET)


## Ośrodek Sportowy Inflancka 8, across Inflancka from the estate (F, 2026-11-07: "the centre of
## Muranów where the pools are"), from F's row K09: the GUGiK ortho (georeferenced, 0.15 m a
## pixel, it matches OSM's lap pool to under a metre), the 2018 oblique and five 2022 summer
## photos. The white air dome over the indoor pool (OSM's 14 m `building` outline), the yellow
## deck with three round leisure pools (a pale one, one with a red-brown painted floor, a deep
## blue one), the 25 m lap pool with its lanes on a sand-yellow deck, the slide tower with a red
## chute and a green spiral, and a beach volleyball court.
const IP_DOME_AT := Vector2(-2336.0, -2370.0)
const IP_DOME_H := 11.0
const IP_DOME_WALL := 1.1
const IP_DECK_H := 0.35                # the decks stand this far over the ground
const IP_LEISURE := [Vector2(-2325.9, -2413.8), Vector2(-2304.5, -2427.4), Vector2(-2289.8, -2400.6), Vector2(-2311.3, -2389.3)]
## The round pools: centre, radius, water colour.
const IP_ROUND := [[Vector2(-2310.3, -2415.2), 4.2, Color("#8fd0e2")], [Vector2(-2309.2, -2405.0), 6.4, Color("#b4806c")],
		[Vector2(-2299.3, -2406.1), 6.2, Color("#2f5e98")]]
const IP_LAP := [Vector2(-2294.6, -2381.9), Vector2(-2271.4, -2393.5), Vector2(-2265.5, -2381.8), Vector2(-2288.7, -2370.2)]
const IP_SPIRAL := Vector2(-2255.8, -2385.8)
const IP_CHUTE_END := Vector2(-2258.0, -2377.6)
const IP_SAND := Vector2(-2220.5, -2374.5)
const IP_DOME := Color("#eef0ec")
const IP_DOME_BASE := Color("#c9c7c0")
const IP_DECK := Color("#e1c35c")
const IP_LAP_DECK := Color("#d9b85a")
const IP_RIM := Color("#e8eeee")
const IP_RING := Color("#3d8fb5")
const IP_WATER := Color("#41c3e6")
const IP_LANE := Color("#1d5fa8")
const IP_RED := Color("#d8343a")
const IP_GREEN := Color("#3fa66a")
const IP_STEEL := Color("#9aa1a6")
const IP_SANDC := Color("#dccb9d")


func _find_inflancka_pools() -> void:
	var dome := _outline_at(IP_DOME_AT)
	var zone: Array = []
	if dome.size() >= 3:
		zone.append(_largest(Geometry2D.offset_polygon(dome, 1.5, Geometry2D.JOIN_MITER)))
	zone.append(PackedVector2Array(IP_LEISURE))
	zone.append(_ip_lap_deck())
	zone.append(_ip_circle(IP_SAND, 10.5, 8))
	_add_site("inflancka_pools", zone)
	if sites.is_empty() or sites[-1]["key"] != "inflancka_pools":
		return
	sites[-1]["dome"] = dome
	for plan: PackedVector2Array in [PackedVector2Array(IP_LEISURE), _ip_lap_deck()]:
		var grown := _largest(Geometry2D.offset_polygon(plan, 1.5, Geometry2D.JOIN_MITER))
		tree_free.append([grown, 0.0, _box_of([grown])])
	tree_free.append([IP_SPIRAL, 5.0])
	tree_free.append([IP_SAND, 10.0])


## The lap pool's deck: the pool grown 3.5 m, and 6 m more on the slide's end.
func _ip_lap_deck() -> PackedVector2Array:
	var p := PackedVector2Array(IP_LAP)
	var u := (p[1] - p[0]).normalized()       # along the pool, towards the slide
	var v := (p[3] - p[0]).normalized()
	var m := 3.5
	return PackedVector2Array([p[0] - u * m - v * m, p[1] + u * (m + 6.0) - v * m, p[2] + u * (m + 6.0) + v * m, p[3] - u * m + v * m])


static func _ip_circle(c: Vector2, r: float, sides := 28) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in sides:
		var t := TAU * k / sides
		out.append(c + Vector2(cos(t), sin(t)) * r)
	return out


func _build_inflancka_pools(site: Dictionary) -> void:
	var leisure := PackedVector2Array(IP_LEISURE)
	_g = _ground_under(leisure)
	var g := _g
	_mode = M_STONE
	# The decks are low slabs (IP_DECK_H) so the park's pitch and grass under them never show
	# through; on the leisure deck the three round pools: a blue ring, then the water.
	var top := g + IP_DECK_H
	_prism(leisure, g - 0.3, top, IP_DECK.darkened(0.15), IP_DECK, M_STONE, M_STONE)
	for r: Array in IP_ROUND:
		_cap(_ip_circle(r[0], float(r[1]) + 0.35), top + 0.03, IP_RING)
	for r: Array in IP_ROUND:
		_cap(_ip_circle(r[0], float(r[1])), top + 0.06, r[2])
	# The lap pool: the deck, a white rim, the water and five lane lines.
	var lap := PackedVector2Array(IP_LAP)
	_prism(_ip_lap_deck(), g - 0.3, top, IP_LAP_DECK.darkened(0.15), IP_LAP_DECK, M_STONE, M_STONE)
	var rim := Geometry2D.offset_polygon(lap, 0.45, Geometry2D.JOIN_MITER)
	if not rim.is_empty():
		_cap(rim[0], top + 0.03, IP_RIM)
	_cap(lap, top + 0.06, IP_WATER)
	var u := lap[1] - lap[0]
	var v := lap[3] - lap[0]
	for k in range(1, 6):
		var s := float(k) / 6.0
		var a := lap[0] + v * s + u.normalized() * 1.5
		var b := lap[1] + v * s - u.normalized() * 1.5
		var w := v.normalized() * 0.12
		_cap(PackedVector2Array([a - w, b - w, b + w, a + w]), top + 0.08, IP_LANE)
	# The beach volleyball court (turned with the lap pool), a low sand bed; the playground's
	# sand circle is OpenStreetMap's own.
	var cu := u.normalized()
	var cv := v.normalized()
	var court := PackedVector2Array([IP_SAND - cu * 9.0 - cv * 4.5, IP_SAND + cu * 9.0 - cv * 4.5, IP_SAND + cu * 9.0 + cv * 4.5,
			IP_SAND - cu * 9.0 + cv * 4.5])
	if Geometry2D.is_polygon_clockwise(court):
		court.reverse()
	_prism(court, g - 0.3, g + 0.2, IP_SANDC.darkened(0.2), IP_SANDC, M_STONE, M_STONE)
	for sgn: float in [-1.0, 1.0]:
		var post := IP_SAND + cv * 4.8 * sgn
		_beam(Vector3(post.x, g, post.y), Vector3(post.x, g + 2.5, post.y), 0.1, IP_STEEL)
	var n0 := IP_SAND - cv * 4.8
	var n1 := IP_SAND + cv * 4.8
	_beam(Vector3(n0.x, g + 2.35, n0.y), Vector3(n1.x, g + 2.35, n1.y), 0.06, Color("#f4f4f0"), false)
	_ip_slide(g)
	_ip_dome(site.get("dome", PackedVector2Array()))


## The slide tower: four posts and a deck at 6.5 m, the red chute down to the end of the strip
## by the lap pool and the green spiral wound round the tower down to the splash basin.
func _ip_slide(g: float) -> void:
	var c := IP_SPIRAL
	var h := 6.5
	for k in 4:
		var p := c + Vector2(cos(TAU * k / 4.0 + 0.4), sin(TAU * k / 4.0 + 0.4)) * 1.3
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + h + 1.0, p.y), 0.2, IP_STEEL)
	_prism(_ip_circle(c, 1.6, 8), g + h - 0.15, g + h, IP_STEEL, IP_STEEL.darkened(0.1), M_STONE, M_STONE)
	# The red straight chute.
	var top := c + (IP_CHUTE_END - c).normalized() * 1.6
	_beam(Vector3(top.x, g + h, top.y), Vector3(IP_CHUTE_END.x, g + 0.6, IP_CHUTE_END.y), 1.0, IP_RED)
	# The green spiral: 1.5 turns at 3.3 m, from the deck down to 1 m.
	var steps := 18
	var prev := Vector3.INF
	for k in steps + 1:
		var t := float(k) / steps
		var ang := 0.4 + t * TAU * 1.5
		var p := c + Vector2(cos(ang), sin(ang)) * 3.3
		var y := g + lerpf(h, 1.0, t)
		var here := Vector3(p.x, y, p.y)
		if prev != Vector3.INF:
			_beam(prev, here, 0.9, IP_GREEN)
		prev = here
	_cap(_ip_circle(c + Vector2(cos(0.4 + TAU * 1.5), sin(0.4 + TAU * 1.5)) * 5.0, 1.6, 12), g + IP_DECK_H + 0.06, IP_WATER)
	_collide(_ip_circle(c, 1.6, 8))


## The air dome over the indoor pool: a concrete kerb round OSM's outline, then a cushion over
## the outline's turned rectangle, rising IP_DOME_H with rounded shoulders (a superellipse).
func _ip_dome(outline: PackedVector2Array) -> void:
	var poly := _simplify(outline, 1.0)
	if poly.size() < 3:
		return
	_g = _ground_under(poly)
	var g := _g
	var axis := Vector2.ZERO
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > axis.length():
			axis = e
	axis = axis.normalized()
	var across := Vector2(-axis.y, axis.x)
	var c := _centre(poly)
	var hu := 0.0
	var hv := 0.0
	for q in poly:
		hu = maxf(hu, absf((q - c).dot(axis)))
		hv = maxf(hv, absf((q - c).dot(across)))
	hu -= 0.4
	hv -= 0.4
	var ring := PackedVector2Array([c - axis * hu - across * hv, c + axis * hu - across * hv, c + axis * hu + across * hv,
			c - axis * hu + across * hv])
	_prism(ring, g - 0.3, g + IP_DOME_WALL, IP_DOME_BASE, Color(0, 0, 0, 0), M_STONE)
	var nu := 16
	var nv := 11
	var base := g + IP_DOME_WALL
	var pts: Array = []
	for i in nu + 1:
		var row: Array = []
		var s := -1.0 + 2.0 * i / nu
		for j in nv + 1:
			var t := -1.0 + 2.0 * j / nv
			var hgt := IP_DOME_H * pow(maxf(0.0, 1.0 - pow(absf(s), 4.0)), 0.25) * pow(maxf(0.0, 1.0 - pow(absf(t), 3.0)), 0.33)
			var p := c + axis * hu * s + across * hv * t
			row.append(Vector3(p.x, base + hgt, p.y))
		pts.append(row)
	for i in nu:
		for j in nv:
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i + 1][j]
			var d: Vector3 = pts[i + 1][j + 1]
			var e: Vector3 = pts[i][j + 1]
			var nrm := (d - a).cross(b - e).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			# A faint quilting: every other cell a shade darker.
			var col := IP_DOME if (i + j) % 2 == 0 else IP_DOME.darkened(0.04)
			_quad(a, b, d, e, nrm, col)
	_collide(ring)


# --- Modern flats (2026-11-28): Słomińskiego 5 and 7, Apartamenty Murano -----------------------

## The modern flats are drawn by `_mf_site` and a `look` (common.gd, shared with the street fronts:
## the look's keys are documented there).
## Site finding by a box of the map (`_mf_find`); the boxes are also bake_sectors.py SITE_AREAS.
const S7_BOX := Rect2(-2215.0, -2560.0, 90.0, 92.0)
const S5_BOX := Rect2(-2125.0, -2592.0, 105.0, 72.0)
const S7_LOOK := {
	"wall": Color("#dcdcd6"), "frame": Color("#4d5459"), "accent": Color("#9fb4c2"), "roof": Color("#8b8d8c"),
	"rail": Rail.GLASS, "floor": 3.0, "ground": 4.4, "unit": [1.5, 1, 1], "unit_w": 9.6, "bands": false,
	"bars": Bars.NONE, "fronts": [[Vector2(-0.26, -0.97), "full"], [Vector2(0.26, 0.97), "stacks"]],
}
const S5_LOOK := {
	"wall": Color("#eeede8"), "frame": Color("#eeede8"), "accent": Color("#f4f3ee"), "roof": Color("#8d8f8e"),
	"rail": Rail.SOLID, "floor": 3.0, "ground": 4.6, "unit": [1, 1, 1], "unit_w": 9.9, "bands": true,
	"bars": Bars.NONE, "fronts": [[Vector2(-0.26, -0.97), "windows"], [Vector2(0.26, 0.97), "stacks"]],
	"skin_over": 60.0,
}
const MURANO_BOX := Rect2(-2285.0, -2298.0, 180.0, 146.0)
const MURANO_LOOK := {
	"wall": Color("#e9e7e0"), "frame": Color("#f3f2ed"), "accent": Color("#4b4e52"), "roof": Color("#9c9a94"),
	"rail": Rail.SCREEN, "floor": 2.95, "ground": 4.2, "unit": [1, 1, 1.5], "unit_w": 9.8, "bands": false,
	"bars": Bars.NONE, "fronts": [[Vector2(0.46, 0.89), "full"], [Vector2(-0.89, 0.46), "stacks"]],
	"skin_over": 30.0, "skin_under": 12.0, "panel": [Color("#8a4b42"), 1, 4],
	# The LoD2 roof levels (massing_parts.py --heights, 2026-11-28) and the 3D view: three of the
	# outlines are a block with a tower on its end, and the map's one height fits only one of them.
	"cuts": [
		[[Vector2(-2258.4, -2207.7), Vector2(-2269.6, -2220.0), Vector2(-2249.2, -2238.3), Vector2(-2238.1, -2226.0)], 46.6],
		[[Vector2(-2144.4, -2290.9), Vector2(-2136.0, -2274.7), Vector2(-2159.8, -2262.5), Vector2(-2168.2, -2278.7)], 56.3],
		[[Vector2(-2136.5, -2284.1), Vector2(-2115.2, -2242.6), Vector2(-2125.9, -2237.1), Vector2(-2147.2, -2278.6)], 6.9],
		[[Vector2(-2107.4, -2215.6), Vector2(-2121.5, -2208.4), Vector2(-2128.2, -2221.6), Vector2(-2114.2, -2228.8)], 55.6],
		[[Vector2(-2123.0, -2211.8), Vector2(-2131.5, -2207.4), Vector2(-2136.6, -2217.4), Vector2(-2128.1, -2221.8)], 44.0],
		[[Vector2(-2106.8, -2222.3), Vector2(-2116.8, -2217.2), Vector2(-2122.2, -2227.7), Vector2(-2112.1, -2232.8)], 34.1],
	],
	"rest": [[Vector2(-2246.0, -2185.0), 26.0], [Vector2(-2119.0, -2220.0), 22.0]],
}
const S5_BLUE := Color("#4f79ad")   # the tower's glass base and crown corner (Street View 2024)


## Registers `key` with every mapped part of 10 m or more whose centre lies in `box`.
func _mf_find(key: String, box: Rect2) -> void:
	var zone: Array = []
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() >= 3 and box.has_point(_centre(q)) and float(bld["h"]) >= 10.0:
			zone.append(q)
			parts.append(bld)
	if parts.is_empty():
		push_error("%s: no mapped part of 10 m or more in its box: re-measure the box" % key)
		return
	_add_site(key, zone)
	if not sites.is_empty() and sites[-1]["key"] == key:
		sites[-1]["parts"] = parts


func _find_pokorna2() -> void:
	_mf_find("pokorna2", MURANO_BOX)


## Apartamenty Murano (spec docs/landmarks/specs/pokorna2.md): white blocks of six storeys on
## Stawki with a red brick field across the middle floors of their street fronts, dark-railed
## loggias, shops behind piers at the pavement, and the white towers behind them.
func _build_pokorna2(site: Dictionary) -> void:
	_mf_site(site, MURANO_LOOK)


func _find_slominskiego7() -> void:
	_mf_find("slominskiego7", S7_BOX)


func _find_slominskiego5() -> void:
	_mf_find("slominskiego5", S5_BOX)


## Słomińskiego 7 (spec docs/landmarks/specs/slominskiego7.md): two pale grey 18-storey towers
## on the street with glass-fronted loggia stacks, stepping down to seven-storey wings behind.
func _build_slominskiego7(site: Dictionary) -> void:
	_mf_site(site, S7_LOOK)


## Słomińskiego 5 (spec docs/landmarks/specs/slominskiego5.md): the white block with a balcony
## band on every floor curving along the street, its gate, and the tower at its east end on a
## blue glass base with a blue glass corner at the crown.
func _build_slominskiego5(site: Dictionary) -> void:
	var parts: Array = site["parts"]
	_mf_site(site, S5_LOOK)
	# The tower's blue glass: its two tallest parts' first five floors, and a crown band.
	var g := _g
	for bld in parts:
		var h := float(bld["h"])
		if h < 60.0:
			continue
		var poly := kit_ccw(_simplify(_pts(bld["p"]), 0.5))
		var skin := Geometry2D.offset_polygon(poly, 0.25)
		if skin.size() != 1:
			continue
		_prism(skin[0], g - 0.3, g + 19.6, S5_BLUE, Color(0, 0, 0, 0), M_SKIN + float(S_GRID) / 16.0)
		_prism(skin[0], g + h - 6.2, g + h + 0.4, S5_BLUE, S5_LOOK["roof"], M_SKIN + float(S_GRID) / 16.0, M_STONE)
	_mode = M_STONE


# --- Intraco (Stawki 2, 1975; docs/landmarks/specs/intraco.md) --------------------------------

const INT_GLASS := Color("#204e4c")       # deep teal-green mirror glass (tuned for S_MIRROR daylight tint)
const INT_MULLION := Color("#1a3434")     # dark teal mullions, shaft collar and coping (spec)
const INT_PODIUM := Color("#1f4a40")      # dark green metal podium panels (spec & Street View)
const INT_ROOF := Color("#8a8d90")        # grey flat roofs (spec)
const INT_PLANT := Color("#2c3436")       # dark set-back roof plant storey (spec)
const INT_ACCENT := Color("#969ea2")      # brushed silver-grey canopy fascia and coping (Street View)
const INT_CANOPY := Color("#7b8488")      # fluted metallic grey canopy face under bright coping trim
const INT_FRAME := Color("#748a88")       # muted steel-teal window frames, clear of dark wall (Street View)
const INT_LOBBY := Color("#6a9894")       # warm-lit entrance glazing under the south canopy (M_PAVILION)
const INT_PANES: Array[Color] = [
	Color("#1f3538"), Color("#284447"), Color("#325356"), Color("#243d41"),
]

const INT_PODIUM_H := 7.0
const INT_SHAFT_H := 108.0  # LoD2 main roof level 108 m (tools/massing_parts.py --heights)
const INT_CROWN_H := 111.5  # LoD2 plant level up to 112 m
const INT_SHAFT_U0 := 7.6                 # west shaft edge from podium NW corner (intraco_top.png)
const INT_SHAFT_E_PAD := 4.2              # east shaft setback from podium NE corner (intraco_top.png)
const INT_SHAFT_V0 := 6.5                 # north shaft setback from podium north edge (intraco_top.png)
const INT_SHAFT_V1 := 24.9                # south shaft edge: ~18.4 m slab depth (intraco_top.png)
const INT_NOTCH_V0 := 12.8                # central recessed slot on both narrow ends (Street View & 3D Tiles)
const INT_NOTCH_V1 := 18.6
const INT_NOTCH_D := 1.7                  # inward depth of the full-height narrow-end notches


## Finds Intraco by OSM landmark name, validates its measured podium frame, and registers its zone (docs/landmarks/specs/intraco.md).
func _find_intraco() -> void:
	var raw := _landmark("Intraco")
	if raw.size() < 3:
		push_error("intraco: OSM landmark 'Intraco' is missing")
		return
	var outline := kit_ccw(_simplify(raw, 0.3))
	var frame := _int_measure(outline)
	if frame.is_empty():
		return
	var zone := _largest(Geometry2D.offset_polygon(outline, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		push_error("intraco: failed to offset Intraco outline for zone")
		return
	_add_site("intraco", [zone])
	if sites.is_empty() or sites[-1]["key"] != "intraco":
		return
	sites[-1]["outline"] = outline
	sites[-1]["frame"] = frame
	var su1: float = float(frame["w"]) - INT_SHAFT_E_PAD
	print("intraco: frame o=%s u=%s v=%s podium=%.1fx%.1f m recess=u[%.1f..%.1f] v=%.1f shaft=%.1fx%.1f m" % [
		(frame["o"] as Vector2).snapped(Vector2(0.1, 0.1)),
		(frame["a"] as Vector2).snapped(Vector2(0.001, 0.001)),
		(frame["b"] as Vector2).snapped(Vector2(0.001, 0.001)),
		float(frame["w"]), float(frame["d"]),
		float(frame["rec_u0"]), float(frame["rec_u1"]), float(frame["rec_v"]),
		su1 - INT_SHAFT_U0, INT_SHAFT_V1 - INT_SHAFT_V0,
	])


## Derives the podium local frame (u ENE along north edge, v SSE into site) and entrance recess from the outline; push_errors if missing (docs/landmarks/specs/intraco.md).
func _int_measure(ring: PackedVector2Array) -> Dictionary:
	var n := ring.size()
	var north_i := -1
	var best_len := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var length := a.distance_to(b)
		if length >= 45.0 and _out(ring, a, b).dot(Vector2(0.0, -1.0)) > 0.7 and length > best_len:
			best_len = length
			north_i = i
	if north_i < 0:
		push_error("intraco: north podium edge (>= 45 m) missing from outline (%d corners)" % n)
		return {}
	var na := ring[north_i]
	var nb := ring[(north_i + 1) % n]
	var b_v := -_out(ring, na, nb)
	var a_u := Vector2(b_v.y, -b_v.x).normalized()
	if a_u.dot(Vector2(1.0, 0.0)) < 0.7:
		push_error("intraco: north podium edge does not run east-west")
		return {}
	var o := na if (na - nb).dot(a_u) < 0.0 else nb
	var u_min := INF
	var u_max := -INF
	var v_min := INF
	var v_max := -INF
	for q in ring:
		var d := q - o
		var u := d.dot(a_u)
		var v := d.dot(b_v)
		u_min = minf(u_min, u)
		u_max = maxf(u_max, u)
		v_min = minf(v_min, v)
		v_max = maxf(v_max, v)
	var w := u_max - u_min
	var depth := v_max - v_min
	if w < 40.0 or depth < 40.0:
		push_error("intraco: outline span %.1fx%.1f m too small for podium" % [w, depth])
		return {}
	o = o + a_u * u_min + b_v * v_min
	var rec_u0 := INF
	var rec_u1 := -INF
	var rec_v_sum := 0.0
	var rec_n := 0
	for q in ring:
		var d := q - o
		var u := d.dot(a_u)
		var v := d.dot(b_v)
		if v > depth - 15.0 and v < depth - 4.0 and u > 10.0 and u < w - 10.0:
			rec_u0 = minf(rec_u0, u)
			rec_u1 = maxf(rec_u1, u)
			rec_v_sum += v
			rec_n += 1
	if rec_n < 2 or rec_u1 - rec_u0 < 8.0:
		push_error("intraco: south entrance recess missing from outline")
		return {}
	return {
		"o": o, "a": a_u, "b": b_v, "w": w, "d": depth,
		"rec_u0": rec_u0, "rec_u1": rec_u1, "rec_v": rec_v_sum / float(rec_n),
	}


## Builds Intraco's two-storey dark green podium, skinned glass slab shaft with narrow-end notches, crown and collision (docs/landmarks/specs/intraco.md).
func _build_intraco(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var podium: PackedVector2Array = site.get("outline", PackedVector2Array())
	var frame: Dictionary = site.get("frame", {})
	if podium.size() < 3 or frame.is_empty():
		return
	_g = _ground_under(podium)
	var g := _g
	_mode = M_STONE
	var shaft := _int_shaft_ring(frame)
	_int_build_podium(podium, frame, g)
	_int_build_canopy(frame, g)
	_int_build_podium_roof(frame, g)
	_int_build_shaft(shaft, g)
	_int_build_crown(frame, g)
	_collide(podium)
	_collide(shaft)


## Builds the 12-vertex H-plan shaft ring with symmetric recessed notches on both narrow ends (docs/landmarks/specs/intraco.md).
func _int_shaft_ring(frame: Dictionary) -> PackedVector2Array:
	_o = frame["o"]
	_a = frame["a"]
	_b = frame["b"]
	var u0 := INT_SHAFT_U0
	var u1: float = float(frame["w"]) - INT_SHAFT_E_PAD
	var v0 := INT_SHAFT_V0
	var v1 := INT_SHAFT_V1
	var nv0 := INT_NOTCH_V0
	var nv1 := INT_NOTCH_V1
	var nd := INT_NOTCH_D
	return kit_ccw(_lpoly([
		[u0, v0], [u1, v0],
		[u1, nv0], [u1 - nd, nv0], [u1 - nd, nv1], [u1, nv1],
		[u1, v1], [u0, v1],
		[u0, nv1], [u0 + nd, nv1], [u0 + nd, nv0], [u0, nv0],
	]))


## Builds the 108 m mirror-glass slab shaft with base collar, corner/notch pilasters and dark crown band (docs/landmarks/specs/intraco.md).
func _int_build_shaft(shaft: PackedVector2Array, g: float) -> void:
	var top := g + INT_SHAFT_H
	var skin := M_SKIN + float(S_MIRROR) / 16.0
	_prism(shaft, g - 0.5, top, INT_GLASS, INT_ROOF, skin, M_STONE)
	var collar_top := g + INT_PODIUM_H + 0.75
	var band_y := top - 2.6
	var cope_y := top - 0.6
	kit_ledge_ring(shaft, g + INT_PODIUM_H, 0.75, INT_MULLION, 0.09)
	kit_ledge_ring(shaft, band_y, 2.0, INT_PLANT, 0.07)
	kit_ledge_ring(shaft, cope_y, 0.8, INT_MULLION, 0.16)
	var n := shaft.size()
	for i in n:
		var a := shaft[i]
		var b := shaft[(i + 1) % n]
		var length := a.distance_to(b)
		if length < 3.0:
			continue
		var out := _out(shaft, a, b)
		kit_front_out(a, b, out)
		kit_pilaster(0.34, collar_top, band_y, INT_MULLION, 0.44, 0.14)
		kit_pilaster(length - 0.34, collar_top, band_y, INT_MULLION, 0.44, 0.14)
		kit_shade(0.68, length - 0.68, band_y, 0.55, INT_GLASS)


## Builds the set-back dark plant storey (108-111.5 m) and plain roof plant boxes with no mast (docs/landmarks/specs/intraco.md).
func _int_build_crown(frame: Dictionary, g: float) -> void:
	_o = frame["o"]
	_a = frame["a"]
	_b = frame["b"]
	var u0 := INT_SHAFT_U0
	var u1: float = float(frame["w"]) - INT_SHAFT_E_PAD
	var cu := (u0 + u1) * 0.5
	var cv := (INT_SHAFT_V0 + INT_SHAFT_V1) * 0.5
	var y0 := g + INT_SHAFT_H
	var y1 := g + INT_CROWN_H
	var plant := kit_ccw(_rect(cu, cv, 14.5, 5.0))
	_prism(plant, y0, y1, INT_PLANT, INT_ROOF.darkened(0.08), M_STONE, M_STONE)
	kit_ledge_ring(plant, y1 - 0.35, 0.35, INT_ACCENT.darkened(0.25), 0.12)
	# Plain roof plant boxes and low antenna-base pad (no mast: helicopter clearance rule).
	_lbox(u0 + 4.0, cv - 1.2, 2.2, 2.0, y0, y0 + 1.8, INT_PLANT.lightened(0.08), M_STONE, INT_ROOF.darkened(0.14))
	_lbox(u1 - 4.2, cv + 1.4, 2.0, 1.8, y0, y0 + 1.5, INT_PLANT.lightened(0.06), M_STONE, INT_ROOF.darkened(0.14))
	_prism(kit_ccw(_circle(_w(cu + 8.5, cv - 0.4), 2.5, 8)), y1, y1 + 0.55, INT_ROOF.darkened(0.18), INT_ROOF.darkened(0.1), M_STONE, M_STONE)


## Builds the two-storey banded dark green podium, plinth, coping, and dressed ribbon windows by face (docs/landmarks/specs/intraco.md).
func _int_build_podium(podium: PackedVector2Array, frame: Dictionary, g: float) -> void:
	var split_y := g + 3.25
	var top := g + INT_PODIUM_H
	var none := Color(0.0, 0.0, 0.0, 0.0)
	_prism(podium, g - 0.5, split_y, INT_PODIUM, none, M_STONE, M_STONE)
	_prism(podium, split_y, top, INT_PODIUM.lightened(0.06), INT_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(podium, g - 0.5, 0.9, INT_PODIUM.darkened(0.38), 0.08)
	kit_ledge_ring(podium, top - 0.18, 0.42, INT_ACCENT, 0.14)
	var a_u: Vector2 = frame["a"]
	var b_v: Vector2 = frame["b"]
	var n := podium.size()
	for i in n:
		var a := podium[i]
		var b := podium[(i + 1) % n]
		var out := _out(podium, a, b)
		var width := kit_front_out(a, b, out)
		var dot_s := out.dot(b_v)
		var dot_e := out.dot(a_u)
		kit_shade(0.0, width, top - 0.18, 0.42, INT_PODIUM.lightened(0.06))
		if dot_s > 0.7:
			if width < 17.0:
				# Central recessed entrance wall: glowing lobby, doors, upper clerestory above canopy.
				_int_dress_entrance(width, g)
			else:
				# South Stawki wings: 6 wide grouped ground-floor bays under the tall green fascia.
				var cols := kit_rhythm(0.7, width - 0.7, [2, 2, 2, -0.5, 2, 2, 2])
				_int_ribbon(cols, [g + 0.65], 2.05, 1.32, Bars.THIRDS, 0)
				_int_panel_seams(0.8, width - 0.8, g + 3.35, top - 0.62, 6)
				kit_shade(0.2, width - 0.2, g + 3.10, 0.32, INT_PODIUM)
				kit_ledge(0.0, width, g + 3.10, 0.18, INT_ACCENT.darkened(0.18), 0.09)
		elif dot_s < -0.7:
			# North service front: two horizontal ribbon bands between the two corner blocks.
			var cols := kit_rhythm(6.2, width - 6.2, [2, 2, 2, -0.6, 2, 2, 2, -0.6, 2, 2, -0.6, 2, 2])
			_int_ribbon(cols, [g + 0.65], 1.80, 1.55, Bars.MULLION, 0)
			_int_ribbon(cols, [g + 3.55], 1.65, 1.55, Bars.MULLION, 1)
			kit_shade(5.8, width - 5.8, g + 2.85, 0.30, INT_PODIUM)
			kit_ledge(5.8, width - 5.8, g + 2.85, 0.18, INT_ACCENT.darkened(0.18), 0.08)
			kit_shade(5.8, width - 5.8, g + 5.60, 0.32, INT_PODIUM.lightened(0.06))
		elif width < 14.0:
			# Side return walls of the south entrance recess: two ground bays under canopy shade.
			var cols := kit_rhythm(0.8, width - 0.8, [2, -0.5, 2])
			_int_ribbon(cols, [g + 0.65], 2.05, 1.25, Bars.THIRDS, 2)
			kit_shade(0.2, width - 0.2, g + 3.45, 0.55, INT_PODIUM)
		elif dot_e > 0.7:
			# East front facing ul. Andersa: 11 grouped ground-floor ribbon bays under green fascia.
			var cols := kit_rhythm(1.4, width - 1.4, [2, 2, 2, -0.7, 2, 2, 2, -0.7, 2, 2, 2, -0.7, 2, 2])
			_int_ribbon(cols, [g + 0.65], 2.05, 1.50, Bars.THIRDS, 1)
			_int_panel_seams(1.4, width - 1.4, g + 3.35, top - 0.62, 12)
			kit_shade(0.2, width - 0.2, g + 3.10, 0.32, INT_PODIUM)
			kit_ledge(0.0, width, g + 3.10, 0.18, INT_ACCENT.darkened(0.18), 0.09)
		else:
			# West front: service door under a small canopy at the north end, then grouped ribbon bays.
			var cols := kit_rhythm(10.5, width - 1.4, [2, -0.6, 2, 2, -0.6, 2, 2, 2, 2, -0.7, 2, 2])
			_int_ribbon(cols, [g + 0.65], 2.05, 1.40, Bars.THIRDS, 3)
			_int_panel_seams(1.4, width - 1.4, g + 3.35, top - 0.62, 12)
			kit_door(5.5, g, 2.55, 1.15, INT_ACCENT.darkened(0.12), PAL_DARK_DOOR, false)
			kit_ledge(3.2, 7.8, g + 2.85, 0.35, INT_ACCENT, 1.4)
			kit_shade(3.2, 7.8, g + 2.85, 0.45, INT_PODIUM)
			kit_shade(9.5, width - 0.2, g + 3.10, 0.32, INT_PODIUM)
			kit_ledge(9.5, width, g + 3.10, 0.18, INT_ACCENT.darkened(0.18), 0.09)


## Draws subtle vertical metal-panel seam lines across the podium's upper green cladding band (docs/landmarks/specs/intraco.md).
func _int_panel_seams(u0: float, u1: float, y0: float, y1: float, count: int) -> void:
	var seam := INT_PODIUM.darkened(0.32)
	for k in range(1, count):
		var u := lerpf(u0, u1, float(k) / float(count))
		_kquad(u - 0.035, u + 0.035, y0, y1, 0.03, seam)


## Places dressed casement windows across a ribbon with per-bay glass tone variation (docs/landmarks/specs/intraco.md).
func _int_ribbon(cols: Array[float], rows: Array[float], h: float, hw: float, bars: Bars, floor_off: int) -> void:
	for r in rows.size():
		for c in cols.size():
			var glass: Color = INT_PANES[(c * 7 + (r + floor_off) * 3) % INT_PANES.size()]
			kit_casement(cols[c], rows[r], h, hw, INT_FRAME, glass, bars, true)


## Dresses the recessed south entrance wall with M_PAVILION glowing lobby glass, doors and clerestory (docs/landmarks/specs/intraco.md).
func _int_dress_entrance(width: float, g: float) -> void:
	var mid := width * 0.5
	kit_door(mid, g, 3.0, 1.45, INT_ACCENT, PAL_DARK_DOOR, false)
	for span: Vector2 in [Vector2(0.7, mid - 1.85), Vector2(mid + 1.85, width - 0.7)]:
		_kquad(span.x, span.y, g + 0.45, g + 3.15, 0.06, INT_LOBBY, M_PAVILION)
		for f: float in [0.33, 0.67]:
			var m := lerpf(span.x, span.y, f)
			_kquad(m - 0.04, m + 0.04, g + 0.45, g + 3.15, 0.09, INT_FRAME)
		_kquad(span.x, span.y, g + 2.35, g + 2.43, 0.115, INT_FRAME)
	kit_shade(0.0, width, g + 3.45, 0.60, INT_PODIUM)
	var upper := kit_rhythm(0.7, width - 0.7, [2, 2, 2, 2])
	_int_ribbon(upper, [g + 5.10], 1.15, 1.30, Bars.THIRDS, 2)


## Builds the metallic grey south entrance canopy with bright trim lips, dark soffit and front columns (docs/landmarks/specs/intraco.md).
func _int_build_canopy(frame: Dictionary, g: float) -> void:
	_o = frame["o"]
	_a = frame["a"]
	_b = frame["b"]
	var u0: float = float(frame["rec_u0"]) + 0.08
	var u1: float = float(frame["rec_u1"]) - 0.08
	var v0: float = float(frame["rec_v"]) - 0.15
	var v1: float = float(frame["d"]) - 0.25
	var y0 := g + 3.45
	var y1 := g + 4.85
	var slab := kit_ccw(_urect(u0, u1, v0, v1))
	_prism(slab, y0, y1, INT_CANOPY, INT_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(slab, y1 - 0.16, 0.20, INT_ACCENT.lightened(0.08), 0.08)
	kit_ledge_ring(slab, y0, 0.14, INT_ACCENT.darkened(0.08), 0.06)
	_soffit(slab, y0, PAL_DARK_STEEL.darkened(0.25))
	kit_column(u0 + 1.1, v1 - 0.75, g - 0.3, y0, PAL_DARK_STEEL, 0.24, Order.TUSCAN)
	kit_column(u1 - 1.1, v1 - 0.75, g - 0.3, y0, PAL_DARK_STEEL, 0.24, Order.TUSCAN)


## Builds the podium roof skylight pavilion with dressed casements, north corner stair blocks and HVAC units (docs/landmarks/specs/intraco.md).
func _int_build_podium_roof(frame: Dictionary, g: float) -> void:
	_o = frame["o"]
	_a = frame["a"]
	_b = frame["b"]
	var w: float = float(frame["w"])
	var y0 := g + INT_PODIUM_H
	var su0: float = float(frame["rec_u0"])
	var su1: float = float(frame["rec_u1"])
	var sky := kit_ccw(_urect(su0, su1, 25.5, 35.5))
	_prism(sky, y0, y0 + 2.6, INT_PODIUM, INT_ROOF.darkened(0.06), M_STONE, M_STONE)
	kit_ledge_ring(sky, y0 + 2.35, 0.3, INT_ACCENT, 0.10)
	for i in sky.size():
		var a := sky[i]
		var b := sky[(i + 1) % sky.size()]
		var length := kit_front_out(a, b, _out(sky, a, b))
		var cols := kit_rhythm(0.6, length - 0.6, [2, 2, 2, 2])
		var hw := 1.25 if length > 12.0 else 0.85
		_int_ribbon(cols, [y0 + 0.65], 1.35, hw, Bars.MULLION, i)
	# Two taller dark-green stair/vent blocks flanking the north face with glazed fronts (Street View & 3D Tiles).
	var b_v: Vector2 = frame["b"]
	for cu: float in [3.2, w - 3.2]:
		_o = frame["o"]
		_a = frame["a"]
		_b = frame["b"]
		var blk := kit_ccw(_rect(cu, 3.0, 2.7, 2.5))
		_prism(blk, y0, y0 + 2.3, INT_PODIUM.darkened(0.06), INT_ROOF.darkened(0.12), M_STONE, M_STONE)
		kit_ledge_ring(blk, y0 + 2.05, 0.28, INT_ACCENT.darkened(0.1), 0.08)
		for i in blk.size():
			var a := blk[i]
			var b := blk[(i + 1) % blk.size()]
			var out := _out(blk, a, b)
			if out.dot(b_v) < -0.7:
				var length := kit_front_out(a, b, out)
				kit_casement(length * 0.5, y0 + 0.35, 1.45, 1.45, INT_FRAME, INT_PANES[2], Bars.GRID, false)
	# Two plain HVAC plant boxes on the east and west podium roof.
	_o = frame["o"]
	_a = frame["a"]
	_b = frame["b"]
	_lbox(10.5, 39.0, 3.2, 2.2, y0, y0 + 1.5, INT_ROOF.darkened(0.16), M_STONE, INT_ROOF.darkened(0.08))
	_lbox(w - 11.5, 38.5, 3.6, 2.4, y0, y0 + 1.6, INT_ROOF.darkened(0.16), M_STONE, INT_ROOF.darkened(0.08))


# --- Intraco Prime, Stawki 2B (docs/landmarks/specs/intraco_prime.md) --------------------------

const INTRACO_PRIME_PORTICO := 7.4
const INTRACO_PRIME_DECK := 29.6
const INTRACO_PRIME_PLANT := 33.2
const INTRACO_PRIME_BODY := Color("#4a6178")
const INTRACO_PRIME_BASE := Color("#3a4857")
const INTRACO_PRIME_ROOF := Color("#656b73")
const INTRACO_PRIME_SCREEN := Color("#222b35")
const INTRACO_PRIME_LID := Color("#3e444a")
# The T43 street photos show beige fibre cement against blue vision glass and dark mullions.
const INTRACO_PRIME_ACCENT := Color("#b7ac9d")
const INTRACO_PRIME_FRAME := Color("#222b35")
const INTRACO_PRIME_GLASS := Color("#4b7099")
const INTRACO_PRIME_STAWKI_WEST := [0.35, 1, 1, 1, 1, 1]
const INTRACO_PRIME_STAWKI_EAST := [1, 1, 1, 1, 1, 1, 1, 1, 0.4]
const INTRACO_PRIME_ANDERSA := [0.6, 1, 1, 1, 1, 1, 1, 1, 0.65]


## Registers Prime south of the original Intraco's separate podium and tower.
func _find_intraco_prime() -> void:
	var ring := _landmark("Intraco Prime")
	if ring.size() == 20:
		_add_site("intraco_prime", [ring])


## Spans the double-height corner recess with the office block and adds two inset roof screens.
func _build_intraco_prime(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var corner := ring[13]
	var north := (ring[12] - corner).normalized()
	var west := (ring[14] - corner).normalized()
	var east_end := corner + north * 7.0
	var south_end := ring[14]
	var portico := PackedVector2Array([
		east_end, east_end + west * 2.0, corner + north * 2.4 + west * 2.0,
		south_end + north * 2.4, south_end,
	])
	var base := ring.slice(0, 13)
	base.append_array(portico)
	base.append_array(ring.slice(15))
	var body := ring.slice(12)
	var portico_y := _g + INTRACO_PRIME_PORTICO
	var deck_y := _g + INTRACO_PRIME_DECK
	_prism(base, _g - 0.9, portico_y, INTRACO_PRIME_BASE, Color.TRANSPARENT)
	_prism(body, portico_y, deck_y, INTRACO_PRIME_BODY, INTRACO_PRIME_ROOF)
	_collide(base)
	_intraco_prime_facades(body)
	_intraco_prime_ground(ring, base, portico)
	portico.append(corner)
	_soffit(portico, portico_y, INTRACO_PRIME_BASE)
	_soffit(ring.slice(0, 12), portico_y, INTRACO_PRIME_BASE)

	kit_front(ring[19], ring[12])
	_lbox(26.0, 20.6, 20.5, 4.0, deck_y, _g + INTRACO_PRIME_PLANT,
			INTRACO_PRIME_SCREEN, M_STONE, INTRACO_PRIME_LID)
	_lbox(27.0, 7.5, 16.5, 3.5, deck_y, _g + INTRACO_PRIME_PLANT,
			INTRACO_PRIME_SCREEN, M_STONE, INTRACO_PRIME_LID)


## Offsets the pale vertical panels on alternating floors above the real street groups.
func _intraco_prime_facades(body: PackedVector2Array) -> void:
	var street := {
		0: INTRACO_PRIME_ANDERSA, 1: INTRACO_PRIME_STAWKI_EAST,
		3: INTRACO_PRIME_STAWKI_WEST,
	}
	var rear := {4: 7, 6: 3, 7: 14}
	for i in body.size():
		if i in [2, 5]:
			continue  # the thin setback returns read as opaque joints from the street
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", INTRACO_PRIME_DECK)
		var first := _g + INTRACO_PRIME_PORTICO + 0.14
		var top := _g + INTRACO_PRIME_DECK - 0.20
		var rhythm: Array = street.get(i, [])
		if rhythm.is_empty():
			var bays: int = rear[i]
			var rows := []
			for row in 6:
				rows.append(first + 0.56 + 3.65 * row)
			kit_panes(_spread(0.17, width - 0.17, bays), rows,
					(width - 0.34) / bays - 0.21, 2.98, INTRACO_PRIME_GLASS.darkened(0.13))
			continue
		kit_curtain(0.13, width - 0.13, first, top, (width - 0.26) / (rhythm.size() * 2),
				3.7, INTRACO_PRIME_GLASS, INTRACO_PRIME_BODY.darkened(0.26), INTRACO_PRIME_FRAME)
		var centres := kit_rhythm(0.18, width - 0.18, rhythm)
		var shift := width / centres.size() * 0.26
		var storey := (top - first) / 6.0
		kit_face(0.10)
		for row in 6:
			var sill := first + storey * row
			var offset := shift if row % 2 == 0 else -shift
			for centre: float in centres:
				var u := centre + offset
				if u > 0.30 and u < width - 0.30:
					kit_lesenes(u, u, sill + 0.38, sill + storey - 0.10,
							1, INTRACO_PRIME_ACCENT, 0.31)
			kit_shade(0.16, width - 0.16, sill + 0.12, 0.085,
					INTRACO_PRIME_ACCENT.lightened(0.32))


## Places shop bays behind the pale portico piers and carries the two low rows round to the rear.
func _intraco_prime_ground(ring: PackedVector2Array, base: PackedVector2Array,
		portico: PackedVector2Array) -> void:
	for run: Array in [[ring[12], portico[0], 11], [ring[15], ring[16], 12]]:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("office_rows", INTRACO_PRIME_PORTICO)
		kit_curtain(0.15, width - 0.15, _g + 0.10, _g + 7.22,
				(width - 0.30) / int(run[2]), 3.7, INTRACO_PRIME_GLASS.darkened(0.12),
				INTRACO_PRIME_FRAME, INTRACO_PRIME_FRAME)
	for run: Array in [[ring[16], ring[17], 5], [ring[18], ring[19], 3],
			[ring[19], ring[0], 4], [ring[11], ring[12], 4]]:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var width := kit_front_out(a, b, _out(base, a, b))
		var bays: int = run[2]
		kit_night("office_rows", INTRACO_PRIME_PORTICO)
		kit_panes(_spread(0.17, width - 0.17, bays), [_g + 0.62, _g + 4.27],
				(width - 0.34) / bays - 0.21, 2.96, INTRACO_PRIME_GLASS.darkened(0.19))

	var a := portico[2]
	var b := portico[3]
	var width := kit_front_out(a, b, _out(base, a, b))
	kit_night("office_rows", INTRACO_PRIME_PORTICO)
	var piers := kit_rhythm(-0.70, width + 0.5, [0.4, 1, 1, 1, 1, 1, 0.4])
	for i in range(piers.size() - 1):
		var left := maxf(piers[i] + 0.56, 0.15)
		var right := minf(piers[i + 1] - 0.56, width - 0.15)
		if i == 4:
			kit_lobby(left, right, 6.40, Color("#988673"))
			kit_face(0.13)
			kit_lesenes(left, right, _g + 0.16, _g + 6.34, 3, INTRACO_PRIME_FRAME, 0.10)
			kit_face(0.0)
		else:
			kit_shopfront((left + right) * 0.5, _g + 0.16, _g + 6.36, (right - left) * 0.5,
					INTRACO_PRIME_FRAME, INTRACO_PRIME_GLASS.darkened(0.22), INTRACO_PRIME_FRAME)
	kit_shade(0.14, width - 0.14, _g + INTRACO_PRIME_PORTICO - 0.07, 0.20, INTRACO_PRIME_BASE)
	kit_face(1.94)
	for u: float in piers:
		var x := clampf(u, 0.22, width - 0.22)
		kit_wall(x - 0.42, x + 0.42, _g - 0.63, _g + INTRACO_PRIME_PORTICO,
				INTRACO_PRIME_ACCENT)
		_collide(_urect(x - 0.42, x + 0.42, 1.54, 1.94))

	a = portico[1]
	b = portico[2]
	width = kit_front_out(a, b, _out(base, a, b))
	kit_night("office_rows", INTRACO_PRIME_PORTICO)
	kit_shopfront(width * 0.52, _g + 0.16, _g + 6.28, width * 0.37,
			INTRACO_PRIME_FRAME, INTRACO_PRIME_GLASS.darkened(0.22), INTRACO_PRIME_FRAME)
	kit_face(1.55)
	kit_wall(0.71, 1.57, _g - 0.63, _g + INTRACO_PRIME_PORTICO, INTRACO_PRIME_ACCENT)
	_collide(_urect(0.71, 1.57, 1.15, 1.55))


# --- The Jana Pawła II pavilions and Nowolipie 17B -----------------------------------------

const ZAGLEBIE_ORIGIN := Vector2(-2119.5, -1028.4)
const ZAGLEBIE_AXIS := Vector2(0.472, 0.882)
const ZAGLEBIE_WALL := Color("#663137")
const ZAGLEBIE_ROOF := Color("#71917d")
const ZAGLEBIE_TERRACE := Color("#363937")
const ZAGLEBIE_FRAME := Color("#292824")
const ZAGLEBIE_AWNING := Color("#8c4347")
const ZAGLEBIE_GLASS := Color("#3e4140")
# North to south: start and end along the street, depth inland, ridge above the pavement.
const ZAGLEBIE_PITCHES := [
	Vector4(16.3, 20.3, 11.45, 3.75),
	Vector4(23.2, 28.9, 11.65, 4.15),
	Vector4(32.2, 38.3, 11.65, 4.35),
	Vector4(41.7, 47.7, 11.70, 4.25),
	Vector4(50.9, 56.9, 11.90, 4.30),
	Vector4(60.1, 66.1, 11.75, 4.15),
	Vector4(69.7, 76.0, 11.10, 4.30),
]
const ZAGLEBIE_END := 77.85
const ZAGLEBIE_EAVE := 2.95
const ZAGLEBIE_COVER := 2.65

const NOWOLIPIE17B_HEIGHT := 14.2
const NOWOLIPIE17B_WALL := Color("#d8ccb2")
const NOWOLIPIE17B_ROOF := Color("#6a727c")
const NOWOLIPIE17B_HEAD := Color("#555d66")
const NOWOLIPIE17B_FRAME := Color("#eeeadf")
const NOWOLIPIE17B_PLINTH := Color("#939087")


## The fitted roof rectangles sit inside the shared OSM envelope. The links keep a wall at the
## existing pavement anchors, where the storefront system finds its fascia planes.
func _build_zaglebie_row(site: Dictionary) -> void:
	kit_front(ZAGLEBIE_ORIGIN, ZAGLEBIE_ORIGIN + ZAGLEBIE_AXIS)
	# The datum is the median ground along the front: the origin's single sample can sit low, and
	# the terrain has 3 m spikes at three of the row's outline edges (a DTM artefact), which a max
	# would lift the whole row onto. The walls run down to `foot` (the lowest ground).
	var hs: Array[float] = []
	for k in 14:
		var q := ZAGLEBIE_ORIGIN + ZAGLEBIE_AXIS * (ZAGLEBIE_END * float(k) / 13.0)
		hs.append(map.terrain_height(q.x, q.y))
	hs.sort()
	_g = hs[hs.size() / 2] + 0.1
	_mode = M_STONE
	# The northern turn is set back from the avenue and has a long transverse rear wing.
	var north := PackedVector2Array([
		_w(-5.35, -11.45), _w(16.3, -11.45), _w(16.3, 0.0),
		_w(-1.75, 0.0), _w(-1.75, -3.2), _w(-5.35, -3.2),
	])
	var foot := _ground_under(north)
	for part: PackedVector2Array in site["zone"]:
		foot = minf(foot, _ground_under(part))
	foot -= 0.25
	_prism(kit_ccw(north), foot, _g + ZAGLEBIE_EAVE, ZAGLEBIE_WALL, ZAGLEBIE_TERRACE)
	_collide(north)
	_gable(-5.35, 16.3, -9.80, 1.65, _g + ZAGLEBIE_EAVE, 0.88,
			ZAGLEBIE_WALL, ZAGLEBIE_ROOF.darkened(0.13))
	_frustum(_lrect(Rect2(-5.35, -8.15, 5.35, 4.95)), _g + ZAGLEBIE_EAVE,
			_lrect(Rect2(-4.35, -6.6, 3.35, 1.85)), _g + 3.55, ZAGLEBIE_ROOF, ZAGLEBIE_ROOF)
	for section: Vector4 in [Vector4(0.0, 4.95, 8.15, 3.9), Vector4(5.1, 9.95, 8.15, 4.2),
			Vector4(10.1, 16.05, 8.15, 4.0)]:
		_zaglebie_pitch(section, 0.20)

	var end := 16.3
	for p: Vector4 in ZAGLEBIE_PITCHES:
		if p.x - end > 0.05:
			_zaglebie_link(end, p.x, foot)
		var ring := _lrect(Rect2(p.x, -p.z, p.y - p.x, p.z))
		_prism(ring, foot, _g + ZAGLEBIE_EAVE, ZAGLEBIE_WALL, Color.TRANSPARENT)
		_collide(ring)
		_zaglebie_pitch(p, 0.0)
		end = p.y
	_zaglebie_link(end, ZAGLEBIE_END, foot)

	var terrace := kit_ccw(PackedVector2Array([
		_w(2.0, -11.25), _w(77.9, -11.0), _w(77.9, -17.33),
		_w(12.4, -17.33), _w(9.6, -14.1), _w(2.0, -14.1),
	]))
	var top := _g + ZAGLEBIE_COVER
	_prism(terrace, top - 0.19, top, ZAGLEBIE_TERRACE.darkened(0.22), ZAGLEBIE_TERRACE)
	_wall(_w(12.4, -17.30), _w(77.9, -17.30), foot, top - 0.19, -_b,
			ZAGLEBIE_TERRACE.darkened(0.12))
	for u: float in [10.3, 30.3, 49.3, 67.8, 77.65]:
		_lbox(u, -11.75, 0.08, 0.08, foot, top - 0.19, ZAGLEBIE_FRAME)
	# Small pale rooflights repeat in paired groups along the terrace.
	for i in 20:
		var u := 14.8 + i * 3.05
		var rows := 2 if i % 5 in [1, 4] else 4
		for j in rows:
			_cap_piece(_rect(u, -12.62 - j * 1.17, 0.43, 0.38), top + 0.04,
					Color("#aaa9a0").darkened(0.15 * float((i + j) % 4)))

	# The existing door leaves sit at u 7.5, 23.5, 39.5, 55.4 and 71.5.
	var bays := [Vector2(-1.48, 2.22), Vector2(2.50, 8.36), Vector2(8.70, 16.10),
		Vector2(16.40, 24.74), Vector2(25.05, 31.60), Vector2(32.00, 40.83),
		Vector2(41.15, 48.48), Vector2(48.80, 56.61), Vector2(56.92, 65.10),
		Vector2(65.42, 72.53), Vector2(72.85, 77.55)]
	kit_night("retail_podium")
	for i in bays.size():
		var bay: Vector2 = bays[i]
		var variation := float(i % 3)
		var fascia := _g + 2.66 + variation * 0.04
		var awning := ZAGLEBIE_AWNING.darkened(variation * 0.11)
		kit_shopfront((bay.x + bay.y) * 0.5, _g + 0.10, fascia, (bay.y - bay.x) * 0.5,
				ZAGLEBIE_FRAME, ZAGLEBIE_GLASS, ZAGLEBIE_WALL.darkened(0.18 + variation * 0.08), awning)
		kit_edge_line(Vector2(bay.x + 0.20, fascia - 0.22), Vector2(bay.y - 0.20, fascia - 0.22),
				Color("#ead0a6"), 0.065)
		var mullion := lerpf(bay.x, bay.y, 0.35)
		kit_face(0.055)
		kit_lesenes(mullion, mullion, _g + 0.56, fascia - 0.09, 1, ZAGLEBIE_FRAME, 0.08)
		kit_face(0.0)


## Ridges run inland. Short hips clip the ends of the long roof slopes.
func _zaglebie_pitch(section: Vector4, inset: float) -> void:
	var middle := (section.x + section.y) * 0.5
	var front := -inset
	var back := -section.z
	_frustum(_lrect(Rect2(section.x, back, section.y - section.x, front - back)),
			_g + ZAGLEBIE_EAVE, _lrect(Rect2(middle - 0.11, back + 0.85, 0.22, front - back - 1.80)),
			_g + section.w, ZAGLEBIE_ROOF, ZAGLEBIE_ROOF.lightened(0.14))
	# The narrow ribs follow the slope between the long eaves and the raised ridge.
	var rise := section.w - ZAGLEBIE_EAVE
	var half_width := (section.y - section.x) * 0.5 - 0.11
	for side: float in [-1.0, 1.0]:
		var normal := (Vector3(_a.x, 0.0, _a.y) * side * rise + Vector3.UP * half_width).normalized()
		for i in 6:
			var v := lerpf(back + 1.1, front - 1.2, float(i) / 5.0)
			var a := _w(middle + side * (0.11 + half_width * 0.025), v)
			var b := _w(middle + side * (0.11 + half_width * 0.975), v)
			var offset := Vector3(_b.x, 0.0, _b.y) * 0.048
			var high := Vector3(a.x, _g + section.w - rise * 0.025 + 0.036, a.y)
			var low := Vector3(b.x, _g + ZAGLEBIE_EAVE + rise * 0.025 + 0.036, b.y)
			_quad(high, low, low + offset, high + offset, normal, ZAGLEBIE_ROOF.darkened(0.23))


## Low connecting shop bays leave breaks between the pitched roofs behind the shop line.
func _zaglebie_link(from: float, to: float, foot: float) -> void:
	var ring := _lrect(Rect2(from, -11.5, to - from, 11.5))
	_prism(ring, foot, _g + ZAGLEBIE_EAVE - 0.18, ZAGLEBIE_WALL, ZAGLEBIE_TERRACE)
	_collide(ring)


## The avenue wall is straight through the intermediate OSM survey vertices. The other edges
## retain the end shoulders and small returns on the courtyard side.
func _build_nowolipie17b(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(raw.slice(0, 13))
	_g = _ground_under(ring)
	_mode = M_STONE
	var top := _g + NOWOLIPIE17B_HEIGHT
	_prism(ring, _g - 0.55, top, NOWOLIPIE17B_WALL, NOWOLIPIE17B_ROOF)
	_collide(ring)
	kit_front(ZAGLEBIE_ORIGIN, ZAGLEBIE_ORIGIN + ZAGLEBIE_AXIS)
	for u: float in [20.7, 37.5, 54.7, 72.2]:
		var cross := kit_ccw(PackedVector2Array([
			_w(u - 0.5, -19.45), _w(u + 0.5, -19.45), _w(u + 0.5, -21.85),
			_w(u + 2.05, -21.85), _w(u + 2.05, -23.2), _w(u + 0.5, -23.2),
			_w(u + 0.5, -26.0), _w(u - 0.5, -26.0), _w(u - 0.5, -23.2),
			_w(u - 2.05, -23.2), _w(u - 2.05, -21.85), _w(u - 0.5, -21.85),
		]))
		_prism(cross, top, top + 0.49, NOWOLIPIE17B_HEAD, NOWOLIPIE17B_HEAD.lightened(0.10))
		_prism(_rect(u, -22.55, 0.63, 0.78), top + 0.49, top + 0.85,
				NOWOLIPIE17B_HEAD, NOWOLIPIE17B_ROOF)
		kit_chimney(u - 1.45, -24.1, top, 0.77, NOWOLIPIE17B_HEAD, 0.66)
		kit_chimney(u + 1.55, -21.0, top, 0.67, NOWOLIPIE17B_HEAD, 0.63)

	var rows := [_g + 0.93, _g + 3.57, _g + 6.21, _g + 8.85, _g + 11.49]
	var street_out := Vector2(-ZAGLEBIE_AXIS.y, ZAGLEBIE_AXIS.x)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		# flats_warm groups the residential pane lights by flat.
		kit_night("flats_warm", NOWOLIPIE17B_HEIGHT)
		kit_flat(6.0)
		kit_ledge(0.04, width - 0.04, _g - 0.33, 1.03, NOWOLIPIE17B_PLINTH, 0.046)
		kit_ledge(0.04, width - 0.04, top - 0.19, 0.19, NOWOLIPIE17B_FRAME, 0.065)
		var side := out.dot(street_out)
		if side > 0.98 and width > 60.0:
			var rhythm := []
			for pair in 8:
				if pair > 0:
					rhythm.append(-0.64)
				rhythm.append_array([1.0, 1.0])
			var columns := kit_rhythm(1.0, width - 1.0, rhythm)
			kit_casements(columns, rows, 1.37, 1.02, NOWOLIPIE17B_FRAME, PAL_GLASS_DARK, Bars.MULLION)
			kit_shade(0.05, width - 0.05, top - 0.21, 0.20, NOWOLIPIE17B_WALL)
		elif side < -0.98 and width > 40.0:
			# The courtyard face is measured south to north. Door and stair share the axis.
			kit_panes([5.2, 8.4, 11.9, 15.2, 22.6, 25.9, 29.4, 32.7, 39.7, 43.0, 46.4, 49.0],
					rows, 2.05, 1.37, PAL_GLASS_DARK)
			for u: float in [1.5, 18.95, 36.15, 51.5]:
				kit_stair_strip(u, _g + 3.05, top - 0.30, 0.56, NOWOLIPIE17B_FRAME, PAL_GLASS_DARK, 2.64)
				kit_lobby(u - 0.53, u + 0.53, 2.47, Color("#ac835c"))
				kit_canopy(u, _g + 2.55, 1.03, 0.9, NOWOLIPIE17B_PLINTH, NOWOLIPIE17B_WALL)
		elif side < -0.98 and width > 6.0:
			kit_panes(kit_rhythm(0.7, width - 0.7, [1, 1]), rows, 1.90, 1.37, PAL_GLASS_DARK)
		elif side > -0.35 and side < 0.35 and width > 5.25:
			kit_casements([width * 0.52], rows, 1.36, 0.60, NOWOLIPIE17B_FRAME, PAL_GLASS_DARK, Bars.MULLION)
const RPO_WALL := Color("#ded3bf")
const RPO_OCHRE := Color("#d8b67b")
const RPO_ACCENT := Color("#8d806f")
const RPO_FRAME := Color("#f6f2e6")
const RPO_GLASS := Color("#626d76")
const RPO_IRON := Color("#39302b")
const RPO_LOBBY := Color("#d8bc91")
const RPO_TILE := Color("#ad5e49")
const RPO_METAL := Color("#85898b")
const RPO_BRICK := Color("#a5745f")
const RPO_STACK_CAP := Color("#b7aaa1")
## Eave heights follow the mapped ring in order, starting at the east end of the garden range.
const RPO_EAVES := [
	14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2, 14.2,
	13.1, 13.1, 11.8, 11.8, 11.8, 11.8, 11.8, 11.8, 11.8, 13.1, 14.2,
]
## Ridge and valley points in game metres (x, height above the foot, z).
const RPO_RIDGES := [
	Vector3(-1265.9, 17.6, -1519.5), Vector3(-1273.5, 17.6, -1504.8),  # 23–24, street
	Vector3(-1277.0, 15.5, -1499.5), Vector3(-1280.0, 15.5, -1495.0),  # 25–26, ochre pavilion
	Vector3(-1268.1, 18.0, -1501.3), Vector3(-1252.4, 18.8, -1479.8),  # 27–28, long range
	Vector3(-1277.1, 22.0, -1461.6), Vector3(-1258.5, 22.0, -1470.8),  # 29–30, garden range
	Vector3(-1273.5, 15.7, -1504.8),  # 31, lower side of the pavilion roof step
]
## Roof faces share edges at the hips and valleys, including the junction behind Długa.
const RPO_TILE_FACES := [
	[18, 19, 23, 24], [19, 20, 23], [20, 21, 24, 23],
	[16, 17, 18, 31, 25, 26], [14, 15, 16, 26], [13, 14, 26, 25], [13, 25, 31],
	[13, 24, 27, 12], [21, 27, 24], [21, 22, 28, 27], [12, 27, 28, 11], [22, 0, 28], [0, 11, 28],
	[11, 10, 9, 8, 29, 30], [8, 7, 6, 29], [6, 5, 2, 1, 30, 29], [1, 0, 11, 30],
]


func _find_rpo() -> void:
	var ring := _landmark_near(RPO_NAME, RPO_AT, 15.0)
	if ring.size() != RPO_EAVES.size():
		return
	# The run centre is inside the ring. The OSM vertex mean falls in the open court.
	# A small replacement zone catches that fallback shell and leaves Długa 27's two runs in place.
	var c := _centre(ring)
	var shell_centre := PackedVector2Array([c + Vector2(-1, -1), c + Vector2(1, -1),
		c + Vector2(1, 1), c + Vector2(-1, 1)])
	_add_site("rpo", [ring, shell_centre])


func _build_rpo(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof := PackedVector3Array()
	for i in ring.size():
		roof.append(Vector3(ring[i].x, _g + RPO_EAVES[i], ring[i].y))
	for p: Vector3 in RPO_RIDGES:
		roof.append(p + Vector3.UP * _g)

	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var out := _out(ring, a, b)
		var colour := RPO_OCHRE if i >= 14 and i <= 17 else RPO_WALL
		var width := a.distance_to(b)
		var top := maxf(RPO_EAVES[i], RPO_EAVES[j])
		var base := _g - 0.6
		if colour == RPO_OCHRE:
			_wall(a, b, base, _g + 3.5, out, RPO_WALL)
			base = _g + 3.5
		_quad(Vector3(a.x, base, a.y), Vector3(b.x, base, b.y),
				roof[j], roof[i], Vector3(out.x, 0, out.y), colour,
				Vector2(0, base - _g), Vector2(width, base - _g),
				Vector2(width, RPO_EAVES[j]), Vector2(0, RPO_EAVES[i]), top)
	for face: Array in RPO_TILE_FACES:
		var lights: Array[float] = []
		if face[0] == 18:
			lights.assign([0.20, 0.50, 0.78])
		elif face[0] == 12:
			lights.assign([0.14, 0.32, 0.50, 0.68, 0.85])
		_rpo_roof_face(roof, face, RPO_TILE, lights)
	_rpo_roof_face(roof, [2, 3, 4, 5], RPO_METAL)
	# Two vertical roof faces mark the drop to the pavilion at the street and court slopes.
	var upper := roof[24]
	var lower := roof[31]
	for step: Array in [[roof[18], lower, upper], [roof[13], upper, lower]]:
		var a: Vector3 = step[0]
		var b: Vector3 = step[1]
		var c: Vector3 = step[2]
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal, RPO_TILE.darkened(0.28),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	_rpo_stacks(roof)
	_rpo_street(ring)
	_rpo_court(ring)
	_rpo_garden(ring)
	_rpo_gate(ring)
	_collide(ring)


## Triangulate each roof facet in plan and give its pitch the corresponding upward normal.
func _rpo_roof_face(roof: PackedVector3Array, corners: Array, colour: Color, lights: Array[float] = []) -> void:
	var plan := PackedVector2Array()
	for i: int in corners:
		plan.append(Vector2(roof[i].x, roof[i].z))
	var triangles := Geometry2D.triangulate_polygon(plan)
	var a0 := plan[0]
	var a1 := plan[1] if not lights.is_empty() and corners[0] == 18 else plan[-1]
	var along := (a1 - a0).normalized()
	var downslope := (Geometry2D.get_closest_point_to_segment(_centre(plan), a0, a1) - _centre(plan)).normalized()
	for i in range(0, triangles.size(), 3):
		var a := roof[corners[triangles[i]]]
		var b := roof[corners[triangles[i + 1]]]
		var c := roof[corners[triangles[i + 2]]]
		var normal := (b - a).cross(c - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, c, normal, colour, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		if lights.is_empty():
			continue
		var patch := PackedVector2Array([plan[triangles[i]], plan[triangles[i + 1]], plan[triangles[i + 2]]])
		for t: float in lights:
			var centre := a0.lerp(a1, t) - downslope * 2.1
			if not Geometry2D.is_point_in_polygon(centre, patch):
				continue
			var plane := Plane(normal, a)
			var glazing := PackedVector3Array()
			for p: Vector2 in [centre - along * 0.34 - downslope * 0.26, centre + along * 0.34 - downslope * 0.26,
					centre + along * 0.34 + downslope * 0.26, centre - along * 0.34 + downslope * 0.26]:
				var hit: Vector3 = plane.intersects_ray(Vector3(p.x, _g + 30.0, p.y), Vector3.DOWN)
				glazing.append(hit + normal * 0.045)
			_quad(glazing[0], glazing[1], glazing[2], glazing[3], normal, RPO_GLASS)


func _rpo_street(ring: PackedVector2Array) -> void:
	for front: Array in [
		[18, 19, [-0.25, 0.91, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 0.92, -0.2], RPO_WALL],
		[16, 18, [-0.18, 1.0, 1.31, 1.0, -0.18], RPO_OCHRE],
	]:
		var a := ring[front[0]]
		var b := ring[front[1]]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var bays := kit_rhythm(0.0, width, front[2])
		var colour: Color = front[3]
		kit_casements(bays, [_g + 1.05], 1.83, 0.52, RPO_FRAME, RPO_GLASS, Bars.MULLION, false)
		for row: Vector3 in [Vector3(4.6, 2.28, 0.63), Vector3(8.5, 1.54, 0.56)]:
			kit_casements(bays, [_g + row.x], row.y, row.z, RPO_FRAME, RPO_GLASS)
		kit_ledge(0.04, width - 0.04, _g + 0.02, 0.48, RPO_ACCENT, 0.10)
		kit_ledge(0.04, width - 0.04, _g + 3.48, 0.17, RPO_WALL.lightened(0.13), 0.10)
		for y: float in [0.89, 1.47, 2.06, 2.66, 3.25]:
			kit_shade(0.03, width - 0.03, _g + y, 0.075, RPO_WALL)
		kit_shade(0.03, width - 0.03, _g + 7.84, 0.16, colour)
		kit_shade(0.03, width - 0.03, _g + 11.62, 0.30, colour)
		if colour == RPO_OCHRE:
			var middle := bays[1]
			kit_face(0.035)
			kit_lesenes(0.10, width - 0.10, _g + 3.66, _g + 11.30, 2, RPO_FRAME, 0.57)
			kit_lesenes(middle - 1.68, middle + 1.68, _g + 3.66, _g + 11.30, 2, RPO_FRAME, 0.42)
			kit_face(0.0)
			kit_balcony_run(middle - 1.35, middle + 1.35, _g + 4.44, Rail.SCREEN, RPO_IRON, RPO_WALL, 0.82, RPO_WALL)

	var width := kit_front_out(ring[14], ring[16], _out(ring, ring[14], ring[16]))
	kit_night("public_dark")
	var bays := kit_rhythm(0.0, width, [-0.20, 1.0, 1.0, -0.25])
	kit_casements(bays, [_g + 1.05, _g + 4.6, _g + 8.5], 1.53, 0.47, RPO_FRAME, RPO_GLASS, Bars.NONE, false)
	kit_lesenes(0.10, width - 0.10, _g + 3.72, _g + 10.98, 2, RPO_FRAME, 0.43)
	kit_shade(0.06, width - 0.06, _g + 3.51, 0.16, RPO_WALL)
	kit_shade(0.06, width - 0.06, _g + 11.56, 0.25, RPO_OCHRE)


func _rpo_court(ring: PackedVector2Array) -> void:
	for run: Array in [[11, 12, 6], [12, 13, 2], [13, 14, 2], [21, 22, 12], [22, 0, 3]]:
		var a := ring[run[0]]
		var b := ring[run[1]]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var bays := _spread(0.25, width - 0.25, run[2])
		kit_panes(bays, [_g + 4.8, _g + 8.34], 1.02, 1.82, RPO_GLASS)
		for i in bays.size():
			var occupied := int(run[0]) == 11 and i in [1, 4]
			kit_panes([bays[i]], [_g + 1.25], 1.02, 1.82, RPO_GLASS, 0.05, occupied)
		if int(run[0]) in [21, 22]:
			kit_panes(bays, [_g + 11.39], 0.93, 1.18, RPO_GLASS)
		kit_shade(0.05, width - 0.05, _g + minf(RPO_EAVES[run[0]], RPO_EAVES[run[1]]) - 0.18, 0.23, RPO_WALL)

	var width := kit_front_out(ring[9], ring[11], _out(ring, ring[9], ring[11]))
	kit_face(0.065)
	kit_night("public_dark")
	var bays := _spread(0.65, width - 0.65, 7)
	kit_panes(bays, [_g + 4.60, _g + 7.85], 1.23, 2.14, RPO_GLASS)
	kit_panes(bays, [_g + 11.24], 1.20, 1.40, RPO_GLASS)
	for i in bays.size():
		if i != 3:
			kit_tenement_window(bays[i], _g + 0.88, 1.57, 0.54, RPO_FRAME,
					RPO_WALL.lightened(0.15), Head.ARCH, RPO_GLASS, Bars.MULLION)
	var entry: float = bays[3]
	# The stone surround catches the wash. The wall beyond it stays in ambient light.
	kit_flood(FLOOD_SOFT)
	kit_gateway(entry, _g + 0.09, 2.12, 1.12, RPO_WALL)
	_flood = false
	kit_lobby(entry - 0.77, entry + 0.77, 2.15, RPO_LOBBY)
	kit_face(0.103)
	kit_canopy(entry, _g + 4.17, 1.40, 0.92, RPO_METAL, RPO_WALL)
	kit_face(0.065)
	kit_shade(0.08, width - 0.08, _g + 3.98, 0.18, RPO_WALL)
	kit_shade(0.08, width - 0.08, _g + 13.92, 0.29, RPO_WALL)


func _rpo_garden(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[3], ring[4], _out(ring, ring[3], ring[4]))
	kit_night("public_dark")
	var bays := _spread(0.55, width - 0.55, 6)
	kit_panes(bays, [_g + 4.58, _g + 7.65], 1.13, 1.95, RPO_GLASS)
	kit_panes(bays, [_g + 11.49], 1.04, 1.27, RPO_GLASS)
	for i in bays.size():
		var u: float = bays[i]
		kit_gateway(u, _g + 0.63, 1.86, 0.68, RPO_WALL.lightened(0.13))
		kit_panes([u], [_g + 0.86], 1.06, 1.54, RPO_GLASS, 0.083, i in [1, 4])
	kit_face(0.035)
	kit_lesenes(0.42, width - 0.42, _g + 4.04, _g + 10.07, 7, RPO_FRAME, 0.57)
	kit_face(0.0)
	kit_ledge(0.05, width - 0.05, _g + 10.06, 0.30, RPO_WALL, 0.32)
	kit_shade(0.04, width - 0.04, _g + 10.07, 0.28, RPO_WALL)
	kit_shade(0.04, width - 0.04, _g + 13.97, 0.28, RPO_WALL)
	for edge: int in [0, 1, 5, 6]:
		var a := ring[edge]
		var b := ring[edge + 1]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var ends := _spread(0.35, width - 0.35, 2 if edge in [1, 5] else 1)
		kit_panes(ends, [_g + 4.6, _g + 7.68, _g + 11.37], 1.02, 1.44, RPO_GLASS)
		kit_panes(ends, [_g + 1.15], 1.02, 1.44, RPO_GLASS, 0.05, false)
		kit_shade(0.04, width - 0.04, _g + 13.95, 0.25, RPO_WALL)


func _rpo_gate(ring: PackedVector2Array) -> void:
	var along := (ring[16] - ring[18]).normalized()
	var into_court := Vector2(along.y, -along.x)
	var start := ring[16] + along * 2.1 + into_court * 0.30
	kit_front(start, start + along * 5.6)
	for u: float in [0.0, 5.6]:
		_lbox(u, 0.0, 0.42, 0.42, _g - 0.65, _g + 3.04, RPO_ACCENT)
		_lbox(u, 0.0, 0.53, 0.53, _g + 3.04, _g + 3.31, RPO_WALL)
	# Draw the open iron leaves as bars so the entry is visible through the gate.
	for end: float in [0.0, 5.6]:
		var hinge := start + along * end
		var leaf := into_court * 2.34 + along * (0.95 if end == 0.0 else -0.95)
		var width := kit_front(hinge, hinge + leaf)
		kit_lesenes(0.10, width - 0.07, _g + 0.25, _g + 2.67, 9, RPO_IRON, 0.075)
		kit_face(0.04)
		kit_shade(0.14, width - 0.04, _g + 0.45, 0.10, RPO_IRON)
		kit_shade(0.14, width - 0.04, _g + 2.53, 0.10, RPO_IRON)


func _rpo_stacks(roof: PackedVector3Array) -> void:
	for ridge: Array in [
		[23, 24, [0.35, 0.95], 0.9],
		[27, 28, [0.12, 0.31, 0.50, 0.69, 0.88], 1.25],
		[29, 30, [0.04, 0.33, 0.69, 0.96], 1.65],
	]:
		var a := roof[ridge[0]]
		var b := roof[ridge[1]]
		var axis := Vector2(b.x - a.x, b.z - a.z).normalized()
		for t: float in ridge[2]:
			var p := a.lerp(b, t)
			var at := Vector2(p.x, p.z)
			kit_front(at, at + axis)
			_lbox(0.0, 0.0, 0.42, 0.55, p.y - 0.75, p.y + float(ridge[3]),
					RPO_BRICK, M_STONE, RPO_STACK_CAP)


# --- Pałac Marii Radziwiłłowej (docs/landmarks/specs/radziwillowa.md) --------------------------

const RADZIWILLOWA_ORIGIN := Vector2(-1317.7, -1572.7)
const RADZIWILLOWA_AXIS := Vector2(0.7009, -0.7133)
const RADZIWILLOWA_WALL := Color("#e4d7b9")
const RADZIWILLOWA_TRIM := Color("#a19989")
const RADZIWILLOWA_FRAME := Color("#f6f2e6")
const RADZIWILLOWA_GLASS := Color("#555554")
const RADZIWILLOWA_TILE := Color("#a35f4b")
const RADZIWILLOWA_EAVE := 9.6


func _build_radziwillowa(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(RADZIWILLOWA_ORIGIN, RADZIWILLOWA_ORIGIN + RADZIWILLOWA_AXIS)
	var eaves := _lpoly([
		[0.0, 0.0], [7.2, 0.0], [7.2, 3.1], [30.8, 3.1], [30.8, 0.0], [40.2, 0.0],
		[39.2, 17.5], [-0.3, 17.5],
	])
	var walls := eaves.duplicate()
	walls.insert(7, _w(23.05, 17.5))
	walls.insert(8, _w(23.05, 18.05))
	walls.insert(9, _w(15.95, 18.05))
	walls.insert(10, _w(15.95, 17.5))
	for i in walls.size():
		var a := walls[i]
		var b := walls[(i + 1) % walls.size()]
		if i == 6:
			kit_flood(FLOOD_SOFT)
		elif i == 11:
			_flood = false
		_wall(a, b, _g - 0.65, _g + RADZIWILLOWA_EAVE, _out(walls, a, b), RADZIWILLOWA_WALL)
	_collide(walls)
	_radziwillowa_roof(eaves)

	var stack := RADZIWILLOWA_WALL.lightened(0.26)
	_lbox(7.45, 9.65, 0.49, 1.16, _g + 14.6, _g + 18.5, stack)
	_lbox(32.15, 9.65, 0.49, 1.16, _g + 14.6, _g + 18.5, stack)
	_lbox(19.5, 11.55, 1.68, 0.52, _g + 14.7, _g + 16.8, stack)

	var crest := _w(19.5, 17.5)
	kit_front(crest, crest + _b)
	_gable(0.55, -2.65, 0.0, 3.55, _g + RADZIWILLOWA_EAVE, 1.8,
			RADZIWILLOWA_WALL, Color("#727b71"), false)
	_radziwillowa_forecourt(eaves[7], eaves[6])
	_radziwillowa_returns(walls)
	_radziwillowa_dormers()


## Seven axes across the forecourt, with the centre standing on the shallow projection.
func _radziwillowa_forecourt(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark", RADZIWILLOWA_EAVE)
	kit_flood(FLOOD_SOFT)
	var bays := kit_rhythm(0.0, width, [-0.35, 1, 1, 1, 1.23, 1, 1, 1, -0.35])
	for i in [0, 1, 2, 4, 5, 6]:
		var u: float = bays[i]
		kit_tenement_window(u, _g + 1.82, 2.42, 0.73, RADZIWILLOWA_FRAME,
				RADZIWILLOWA_TRIM, Head.LINTEL, RADZIWILLOWA_GLASS, Bars.CROSS)
		kit_casement(u, _g + 6.74, 1.54, 0.62, RADZIWILLOWA_FRAME, RADZIWILLOWA_GLASS,
				Bars.MULLION, true, RADZIWILLOWA_TRIM.lightened(0.13))
	var centre: float = bays[3]
	kit_face(0.55)
	kit_gateway(centre, _g + 0.20, 2.83, 1.05, RADZIWILLOWA_TRIM)
	kit_ledge(centre - 1.42, centre + 1.42, _g + 0.04, 0.18, RADZIWILLOWA_TRIM, 0.65)
	kit_casements([centre - 0.66, centre + 0.66], [_g + 6.76], 1.56, 0.43,
			RADZIWILLOWA_FRAME, RADZIWILLOWA_GLASS, Bars.MULLION)
	_flood = false


func _radziwillowa_returns(ring: PackedVector2Array) -> void:
	var plinth := RADZIWILLOWA_TRIM.lerp(RADZIWILLOWA_WALL, 0.55)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", RADZIWILLOWA_EAVE)
		if i >= 6 and i <= 10:
			kit_flood(FLOOD_SOFT)
		if width > 0.65:
			kit_shade(0.16, width - 0.16, _g + 9.46, 0.23, RADZIWILLOWA_WALL)
			kit_shade(0.16, width - 0.16, _g + 5.93, 0.17, RADZIWILLOWA_WALL)
			if i == 8:
				kit_shade(0.16, width * 0.5 - 1.46, _g + 0.88, 0.25, plinth)
				kit_shade(width * 0.5 + 1.46, width - 0.16, _g + 0.88, 0.25, plinth)
			else:
				kit_shade(0.16, width - 0.16, _g + 0.88, 0.25, plinth)
		_flood = false
		if i in [5, 11]:
			var cols := kit_rhythm(width * 0.10, width * 0.90, [-0.35, 1, 1, 1, -0.35])
			kit_casements(cols, [_g + 1.70], 2.36, 0.64, RADZIWILLOWA_FRAME,
					RADZIWILLOWA_GLASS, Bars.CROSS, true)
			kit_casements(cols, [_g + 6.70], 1.45, 0.54, RADZIWILLOWA_FRAME,
					RADZIWILLOWA_GLASS, Bars.MULLION, true)
		elif i in [0, 2, 4]:
			var cols := _spread(0.8, width - 0.8, 5 if i == 2 else 2)
			kit_panes(cols, [_g + 1.76], 1.19, 2.36, RADZIWILLOWA_GLASS)
			kit_panes(cols, [_g + 6.77], 0.89, 1.49, RADZIWILLOWA_GLASS)


## The gabled dormers have actual roof cheeks and a lean, dark casement on each face.
func _radziwillowa_dormers() -> void:
	kit_front(RADZIWILLOWA_ORIGIN, RADZIWILLOWA_ORIGIN + RADZIWILLOWA_AXIS)
	var out := _b
	var groups := [
		[[8.3, 12.7, 16.8, 23.3, 27.5, 31.7], 15.45, 11.51],
		[[10.0, 14.3, 18.6, 22.9, 27.2], 5.25, 11.78],
	]
	var dormers: Array[Vector3] = []
	for group: Array in groups:
		for u: float in group[0]:
			var p := _w(u, group[1])
			dormers.append(Vector3(p.x, _g + float(group[2]), p.y))
	for i in dormers.size():
		var p := dormers[i]
		var at := Vector2(p.x, p.z)
		var normal := out if i < 6 else -out
		kit_front(at, at + Vector2(normal.y, -normal.x))
		kit_night("public_dark", RADZIWILLOWA_EAVE)
		_lbox(0.0, -0.92, 0.71, 0.92, p.y - 0.45, p.y + 0.93, RADZIWILLOWA_TILE.darkened(0.14))
		kit_casement(0.0, p.y + 0.11, 0.72, 0.38, RADZIWILLOWA_FRAME,
				RADZIWILLOWA_GLASS, Bars.MULLION, false)
		kit_front(at, at - normal)
		_gable(-0.10, 1.88, 0.0, 0.82, p.y + 0.93, 0.80,
				RADZIWILLOWA_TRIM, RADZIWILLOWA_TILE, false)


## The main hip and the two garden hips share the valley edges.
func _radziwillowa_roof(eaves: PackedVector2Array) -> void:
	var p := PackedVector3Array()
	for corner: Vector2 in eaves:
		p.append(Vector3(corner.x, _g + RADZIWILLOWA_EAVE, corner.y))
	for ridge: Vector3 in [
		Vector3(6.4, 16.6, 10.0), Vector3(31.8, 16.6, 10.0),
		Vector3(3.6, 13.2, 3.5), Vector3(3.6, 13.2, 7.0),
		Vector3(35.6, 13.2, 3.6), Vector3(35.6, 13.2, 7.0),
	]:
		var corner := _w(ridge.x, ridge.z)
		p.append(Vector3(corner.x, _g + ridge.y, corner.y))

	var slopes := [
		[0, 1, 10], [1, 2, 11], [1, 11, 10], [0, 10, 11], [0, 11, 7], [7, 11, 8],
		[2, 3, 9], [2, 9, 8], [2, 8, 11], [3, 4, 12], [3, 12, 13], [3, 13, 9],
		[4, 5, 12], [5, 13, 12], [5, 6, 13], [6, 9, 13], [7, 8, 9], [7, 9, 6],
	]
	for face: Array in slopes:
		var a := p[face[0]]
		var b := p[face[1]]
		var c := p[face[2]]
		var n := (b - a).cross(c - a).normalized()
		if n.y < 0.0:
			n = -n
		_tri(a, b, c, n, RADZIWILLOWA_TILE, Vector2(-1.0, -1.0),
				Vector2(-1.0, -1.0), Vector2(-1.0, -1.0), -1.0)


# --- Row 84: Kamienica Muranów, Pasaż Muranów and Pływalnia Foka ------------------------------

const KAM_MUR_ORIGIN := Vector2(-2930.0, -1068.0)
const KAM_MUR_AXIS := Vector2(0.410, 0.912)
const KAM_MUR_WALL := Color("#e0e1df")
const KAM_MUR_BASE := Color("#777d82")
const KAM_MUR_ROOF := Color("#555d62")
const KAM_MUR_GREEN := Color("#697649")
const KAM_MUR_FRAME := Color("#30363a")
const KAM_MUR_GLASS := Color("#567182")
const KAM_MUR_BELLOTTIEGO := [1, 1, 1.5, 1, 1, 1.5, 1, 1, -0.4, 1, 1.5, 1, 1, 1.5, 1, 1, 1, 1]
const KAM_MUR_DZIELNA := [1, 1.5, 1, 1, 1.5, 1, 1, 1, 1, 1]
const KAM_MUR_PAWIA := [1, 1.5, 1, 1, 1.5, 1, 1]


func _find_kamienica_muranow() -> void:
	var outline := _landmark("Kamienica Muranów")
	if outline.size() < 3:
		return
	# The shell's vertex mean is in the open court. Cover that point for keeps_building(),
	# while leaving the rest of the court and the adjoining houses to the city.
	var centre := _centre(outline)
	_add_site("kamienica_muranow", [outline, _circle(centre, 0.65, 4)])


func _build_kamienica_muranow(site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(KAM_MUR_ORIGIN, KAM_MUR_ORIGIN + KAM_MUR_AXIS)
	var mapped := _simplify(site["zone"][0], 0.32)
	# End the Pawia terrace at its party wall and omit the narrow spur in the map ring.
	var body := _largest(Geometry2D.clip_polygons(mapped, _lrect(Rect2(-22, 23.7, 9.4, 15.0))))
	_g = _ground_under(body)
	var high_limit := _lpoly([[-22, 0], [55, 0], [55, 32], [-3.6, 32], [-3.6, 23.6], [-22, 23.6]])
	var high := _largest(Geometry2D.intersect_polygons(body, high_limit))
	var base := _largest(Geometry2D.offset_polygon(body, -0.52, Geometry2D.JOIN_MITER))
	_prism(base, _g - 1.0, _g + 3.2, KAM_MUR_BASE, Color.TRANSPARENT)
	_soffit(body, _g + 3.2, KAM_MUR_BASE.darkened(0.16))
	_prism(high, _g + 3.2, _g + 22.4, KAM_MUR_WALL, KAM_MUR_ROOF)
	_ring_slab(high, _g + 22.4, _g + 22.78, 0.22, KAM_MUR_WALL)
	var terraces := Geometry2D.clip_polygons(body, high_limit)
	for terrace: PackedVector2Array in terraces:
		_prism(terrace, _g + 3.2, _g + 16.2, KAM_MUR_WALL, KAM_MUR_GREEN)

	var high_inset := _largest(Geometry2D.offset_polygon(high, -0.55, Geometry2D.JOIN_MITER))
	var south := _largest(Geometry2D.intersect_polygons(high_inset, _lrect(Rect2(36.8, 0, 18, 40))))
	_cap(south, _g + 22.45, KAM_MUR_GREEN)

	_lbox(17.2, 13.0, 21.5, 3.5, _g + 22.4, _g + 25.6, Color("#51575a"), M_STONE, Color("#76724f"))
	_lbox(-8.3, 18.2, 2.65, 2.75, _g + 22.4, _g + 24.7, KAM_MUR_BASE, M_STONE, KAM_MUR_ROOF)
	_lbox(41.9, 22.6, 2.15, 2.85, _g + 22.45, _g + 24.45, KAM_MUR_BASE, M_STONE, KAM_MUR_ROOF)
	for u: float in [1.6, 11.2, 20.8, 29.5, 35.6]:
		_lbox(u, 13.0, 0.52, 0.72, _g + 25.6, _g + 26.25, KAM_MUR_BASE)
	_collide(base)
	_kam_mur_facades(high, terraces, base)


## Break the street faces at the several wall planes that make each rounded end.
func _kam_mur_facades(high: PackedVector2Array, terraces: Array, base: PackedVector2Array) -> void:
	var along := KAM_MUR_AXIS.normalized()
	var inward := Vector2(-along.y, along.x)
	var bellottiego: Array[PackedVector2Array] = []
	var pawia: Array[PackedVector2Array] = []
	var dzielna: Array[PackedVector2Array] = []
	for i in high.size():
		var a := high[i]
		var b := high[(i + 1) % high.size()]
		var mid := (a + b) * 0.5 - KAM_MUR_ORIGIN
		var u := mid.dot(along)
		var v := mid.dot(inward)
		var out := _out(high, a, b)
		if out.dot(-inward) > 0.68 and v < 9.3 and u > -4.5 and u < 40.5:
			bellottiego.append(PackedVector2Array([a, b, out]))
		elif u < -4.25 and out.dot(along) < -0.13 and v < 23.7:
			pawia.append(PackedVector2Array([a, b, out]))
		elif u > 40.0 and out.dot(along) > 0.13 and v < 31.95:
			dzielna.append(PackedVector2Array([a, b, out]))
		elif out.dot(inward) > 0.75 and v > 17.0 and v < 26.0:
			_kam_mur_court(a, b, out, v < 20.0)
	_kam_mur_slots(bellottiego, along, KAM_MUR_BELLOTTIEGO, 6)
	_kam_mur_slots(pawia, -inward, KAM_MUR_PAWIA, 6)
	_kam_mur_slots(dzielna, -inward, KAM_MUR_DZIELNA, 6)
	for ring: PackedVector2Array in terraces:
		var street_end := signf((_centre(ring) - KAM_MUR_ORIGIN).dot(along))
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			if out.dot(along) * street_end > 0.9 and a.distance_to(b) > 5.0:
				var edge: Array[PackedVector2Array] = [PackedVector2Array([a, b, out])]
				_kam_mur_slots(edge, -inward, [1, 1.5, 1] if out.dot(along) > 0.0 else [1, 1, 1.5], 4)
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var out := _out(base, a, b)
		var mid := (a + b) * 0.5 - KAM_MUR_ORIGIN
		if out.dot(inward) > 0.25 or a.distance_to(b) < 1.3:
			continue
		var width := kit_front_out(a, b, out)
		if mid.dot(along) > 41.0 and mid.dot(inward) > 19.0 and width > 9.0:
			kit_lobby(width * 0.32, width * 0.69, 2.65, Color("#9c7956"))
			_mur84_fascia("72", width * 0.51, _g + 2.98, 0.048, Color("#dad9cf"), M_STONE)
		else:
			kit_night("flats_warm", 3.2)
			kit_shop_band(0.12, width - 0.12, _g + 0.20, _g + 2.72, 2.8, KAM_MUR_GLASS.darkened(0.18))
		kit_shade(0.12, width - 0.12, _g + 3.14, 0.28, KAM_MUR_BASE)
	kit_front(KAM_MUR_ORIGIN, KAM_MUR_ORIGIN + KAM_MUR_AXIS)
	var attic_a := _w(-3.9, 9.5)
	var attic_b := _w(38.2, 9.5)
	var attic_width := kit_front(attic_b, attic_a)
	kit_flat(6.0)
	kit_night("flats_warm", 25.6)
	kit_casements(kit_rhythm(0.6, attic_width - 0.6, [2, 1, 1, 2, 1, 1, -0.6, 2, 1, 1, 2, 1]),
			[_g + 22.92], 1.98, 0.85, KAM_MUR_FRAME, KAM_MUR_GLASS, Bars.NONE, false)


## Lay out each street rhythm along the whole frontage, then put each stack on its own wall plane.
func _kam_mur_slots(edges: Array[PackedVector2Array], direction: Vector2, rhythm: Array, floors: int) -> void:
	if edges.is_empty():
		return
	edges.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool:
		return (a[0] + a[1]).dot(direction) < (b[0] + b[1]).dot(direction))
	var length := 0.0
	for edge: PackedVector2Array in edges:
		length += edge[0].distance_to(edge[1])
	var sizes := rhythm.filter(func(weight: float) -> bool: return weight > 0.0)
	var centres := kit_rhythm(0.20, length - 0.20, rhythm)
	var edge_index := 0
	var start := 0.0
	for i in centres.size():
		var edge := edges[edge_index]
		var width := edge[0].distance_to(edge[1])
		while centres[i] > start + width and edge_index + 1 < edges.size():
			start += width
			edge_index += 1
			edge = edges[edge_index]
			width = edge[0].distance_to(edge[1])
		kit_front_out(edge[0], edge[1], edge[2])
		kit_flat(6.0)
		kit_night("flats_warm", 3.2 + 3.2 * floors)
		var run := centres[i] - start
		var u := run if _a.dot(direction) > 0.0 else width - run
		var wide: bool = sizes[i] > 1.0
		var half := minf(0.82 if wide else 0.48, width * 0.23)
		if half < 0.19:
			continue
		u = clampf(u, half + 0.13, width - half - 0.13)
		kit_lesenes(u - half - 0.08, u + half + 0.08, _g + 3.55,
				_g + 3.2 + floors * 3.2 - 0.35, 1, KAM_MUR_BASE.darkened(0.42), 2.0 * half + 0.16)
		for floor_i in floors:
			var y := _g + 3.65 + 3.2 * floor_i
			if wide and half > 0.52 and floor_i < floors - 1:
				kit_face(0.03)
				kit_loggia(u, y, 2.55, half, Rail.GLASS, KAM_MUR_BASE, KAM_MUR_FRAME, KAM_MUR_GLASS)
				kit_face(0.0)
			else:
				kit_casement(u, y, 2.48, half - 0.08, KAM_MUR_FRAME, KAM_MUR_GLASS,
						Bars.MULLION if wide else Bars.NONE, false)


func _kam_mur_court(a: Vector2, b: Vector2, out: Vector2, main: bool) -> void:
	var width := kit_front_out(a, b, out)
	if width < 2.0:
		return
	kit_flat(6.0)
	kit_night("flats_warm", 22.4)
	var columns := _spread(1.1, width - 1.1, clampi(roundi(width / 4.4), 1, 6))
	var rows := [_g + 4.15, _g + 7.35, _g + 10.55, _g + 13.75, _g + 16.95, _g + 20.15]
	kit_panes(columns, rows, 0.95, 1.55, KAM_MUR_GLASS)
	if main:
		for floor_i in 5:
			var stagger := 1.20 if floor_i % 2 == 0 else 0.0
			var y := _g + 3.75 + floor_i * 3.2
			kit_balcony_run(1.65 + stagger, width - 2.85 + stagger, y, Rail.GLASS,
					KAM_MUR_BASE, KAM_MUR_WALL, 0.74, KAM_MUR_WALL)
		kit_night("glass_lantern", 22.4)
		for u: float in [0.74, width - 0.74]:
			kit_stair_strip(u, _g + 3.48, _g + 21.82, 0.32, KAM_MUR_FRAME, Color("#888076"), 3.2)


const PASAZ_MUR_ORIGIN := Vector2(-2260.0, -1152.0)
const PASAZ_MUR_AXIS := Vector2(0.467, 0.884)
# Unnamed retail outline toward Nowolipie, from centrum.json. Older sector indexes
# lack this part in site_parts, but can still build and replace its shell.
const PASAZ_MUR_SOUTH_ZONE := [
	-2188.7, -1010.9, -2186.2, -1012.3, -2182.7, -1005.8, -2197.1, -997.9,
	-2197.2, -998.3, -2230.1, -1059.3, -2234.1, -1066.9, -2234.6, -1067.7,
	-2231.4, -1069.3, -2231.0, -1068.6, -2230.6, -1067.8, -2227.8, -1069.2,
	-2225.7, -1065.6, -2219.7, -1068.7,
]
const PASAZ_MUR_WALL := Color("#b5a498")
const PASAZ_MUR_BASE := Color("#796860")
const PASAZ_MUR_ROOF := Color("#6e7074")
const PASAZ_MUR_FRAME := Color("#343d43")
const PASAZ_MUR_GLASS := Color("#66808a")
const PASAZ_MUR_NORTH_BAYS := [2, 1, 1, 1.5, 1, 1, 1, 1.5, 1, 1, 1, 1.5, 1, 1, -0.6, 1, 1, 1.5, 1, 1, 1, 1]
const PASAZ_MUR_SOUTH_BAYS := [1.5, 1, 1, 1, 1.5, 1, 1, 1, 1.5, 1, 1, 1, 1.5, 1, 1, 1, 1.5, 1, 1, 1]


func _find_pasaz_muranow() -> void:
	var north := _landmark("Pasaż Muranów")
	if north.size() < 3:
		return
	_add_site("pasaz_muranow", [north, _pts(PASAZ_MUR_SOUTH_ZONE)])


func _build_pasaz_muranow(site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(PASAZ_MUR_ORIGIN, PASAZ_MUR_ORIGIN + PASAZ_MUR_AXIS)
	# The mapped rear edges touch the housing. The top view shows the dark service gap
	# between the two building lines, so the upper retail slabs stop short of that edge.
	var north := _lpoly([[-1.7, 0.2], [8.9, 0.1], [8.9, 3.0], [86.4, 2.6],
		[86.4, 13.7], [20.8, 13.9], [20.8, 18.5], [10.9, 18.5], [10.9, 33.4], [-1.7, 33.4]])
	var south := _lpoly([[89.7, 10.1], [92.5, 10.1], [92.5, 3.3], [158.0, 2.9],
		[158.0, 0.15], [165.35, 0.15], [165.35, 13.4], [89.7, 13.8]])
	_g = _ground_under(site["zone"][0])
	var north_ground := _g
	_pasaz_muranow_slab(north)
	var head := _lpoly([[-1.7, 0.2], [8.9, 0.1], [8.9, 3.0], [10.8, 3.0],
		[10.8, 18.5], [-1.7, 18.5]])
	_prism(head, _g + 7.0, _g + 9.3, PASAZ_MUR_WALL, Color("#8f8980"))
	for u: float in [16.5, 31.4, 51.7, 71.7, 81.8]:
		_lbox(u, 9.7, 0.68, 0.57, _g + 7.0, _g + 7.58, PASAZ_MUR_WALL, M_STONE, PASAZ_MUR_ROOF)
	_g = _ground_under(site["zone"][1])
	_pasaz_muranow_slab(south)
	for u: float in [101.0, 122.5, 147.1, 158.9]:
		_lbox(u, 9.4, 0.65, 0.50, _g + 7.0, _g + 7.50, PASAZ_MUR_WALL, M_STONE, PASAZ_MUR_ROOF)
	var south_ground := _g
	var head_end := _w(-1.7, 18.5)
	_g = north_ground
	_pasaz_muranow_front(north[2], north[3], _out(north, north[2], north[3]), PASAZ_MUR_NORTH_BAYS, 7.0)
	var fascia_centre := _pasaz_muranow_front(north[0], head_end, _out(north, north[9], north[0]),
			[2, 2, 1, -0.7, 1.5, 2], 9.3, 2)
	kit_face(-1.15)
	_mur84_fascia("PASAŻ", fascia_centre, _g + 3.05, 0.075, Color("#e7e3d5"), M_LAMP)
	_pasaz_muranow_front(north[0], north[1], _out(north, north[0], north[1]), [2, -0.7, 2], 9.3)
	_pasaz_muranow_rear(north[4], north[5], _out(north, north[4], north[5]), 16)
	_g = south_ground
	fascia_centre = _pasaz_muranow_front(south[2], south[3], _out(south, south[2], south[3]),
			PASAZ_MUR_SOUTH_BAYS, 7.0, 12)
	kit_face(-1.15)
	_mur84_fascia("KAWA", fascia_centre, _g + 2.99, 0.063, Color("#b15d59"), M_LAMP)
	_pasaz_muranow_front(south[4], south[5], _out(south, south[4], south[5]), [1.5, 1], 7.0)
	_pasaz_muranow_front(south[5], south[6], _out(south, south[5], south[6]), [1, 1.5, -1, 1], 7.0)
	_pasaz_muranow_rear(south[6], south[7], _out(south, south[6], south[7]), 14)


## Solid upper edge over the setback of the shop level.
func _pasaz_muranow_slab(ring: PackedVector2Array) -> void:
	var base := _largest(Geometry2D.offset_polygon(ring, -1.15, Geometry2D.JOIN_MITER))
	_prism(base, _g - 1.1, _g + 3.25, PASAZ_MUR_BASE, Color.TRANSPARENT)
	_soffit(ring, _g + 3.25, PASAZ_MUR_BASE.darkened(0.16))
	_prism(ring, _g + 3.25, _g + 7.0, PASAZ_MUR_WALL, PASAZ_MUR_ROOF)
	_collide(base)


## Return the chosen shop bay's centre so a recessed sign clears the piers.
func _pasaz_muranow_front(a: Vector2, b: Vector2, out: Vector2, rhythm: Array,
		top: float, fascia_bay := 1) -> float:
	var width := kit_front_out(a, b, out)
	kit_night("retail_podium", top)
	var weights := rhythm.duplicate()
	if _a.dot(b - a) < 0.0:
		weights.reverse()
	var total := 0.0
	for weight: float in weights:
		total += absf(weight)
	var centres := kit_rhythm(0.40, width - 0.40, weights)
	var column := 0
	for weight: float in weights:
		if weight < 0.0:
			continue
		var u := centres[column]
		var half := (width - 0.8) * weight / total * 0.5
		column += 1
		kit_face(0.0)
		if top > 7.0:
			kit_curtain(u - half + 0.23, u + half - 0.23, _g + 3.56, _g + top - 0.34,
					1.6, top - 3.5, PASAZ_MUR_GLASS, PASAZ_MUR_BASE, PASAZ_MUR_FRAME)
		else:
			kit_ribbon(u - half + 0.35, u + half - 0.35, _g + 4.05, 2.45,
					3.6, PASAZ_MUR_FRAME, PASAZ_MUR_GLASS)
		kit_lesenes(u - half, u - half, _g + 0.20, _g + top - 0.26, 1, PASAZ_MUR_WALL, 0.27)
		if column % 4 == 1 and width > 16.0:
			kit_crown_band(_g + 3.36, _g + 3.46, Color("#465f71"), u - half + 0.41, u + half - 0.41, true)
		kit_face(-1.15)
		if column % 2 == 1:
			kit_lobby(u - half + 0.30, u + half - 0.30, 2.40,
					Color("#64808b") if top <= 7.0 else Color("#8c7866"), true)
		else:
			kit_shopfront(u, _g + 0.18, _g + 2.40, half - 0.23, PASAZ_MUR_FRAME,
					PASAZ_MUR_GLASS.darkened(0.20), PASAZ_MUR_BASE)
	kit_shade(0.35, width - 0.35, _g + 3.23, 0.09, PASAZ_MUR_BASE)
	kit_face(0.0)
	return centres[fascia_bay - 1]


func _pasaz_muranow_rear(a: Vector2, b: Vector2, out: Vector2, count: int) -> void:
	var width := kit_front_out(a, b, out)
	kit_night("retail_podium", 7.0)
	kit_panes(_spread(0.8, width - 0.8, count), [_g + 4.22], 1.08, 1.32, PASAZ_MUR_GLASS.darkened(0.20))


const FOKA_ORIGIN := Vector2(-3054.0, -1089.0)
const FOKA_AXIS := Vector2(0.961, -0.277)
const FOKA_WALL := Color("#a5bdc6")
const FOKA_BASE := Color("#3d6989")
const FOKA_ROOF := Color("#555b63")
const FOKA_SHOULDER := Color("#b9c0c2")
const FOKA_FRAME := Color("#323e48")
const FOKA_GLASS := Color("#587c8f")


func _find_plywalnia_foka() -> void:
	var outline := _landmark("Pływalnia Foka")
	if outline.size() < 3:
		return
	_add_site("plywalnia_foka", [outline])


func _build_plywalnia_foka(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(FOKA_ORIGIN, FOKA_ORIGIN + FOKA_AXIS)
	# The named pool run stops at the barrel's east side, apart from the narrow strip
	# along the pitch. The school run includes the lower east roof and link.
	var base := _lpoly([[0.4, 19.3], [0.9, -0.7], [2.1, -1.55], [4.25, -2.05],
		[50.72, -1.75], [50.72, 22.55], [30.45, 22.55], [30.45, 19.3]])
	_prism(base, _g - 1.0, _g + 5.75, FOKA_BASE, FOKA_ROOF)
	var west := _lpoly([[0.65, 19.2], [1.15, -0.25], [30.45, -0.12], [30.45, 19.2]])
	_prism(west, _g + 5.75, _g + 6.3, FOKA_WALL, FOKA_ROOF)
	var entrance := _lrect(Rect2(3.1, 19.2, 16.0, 2.2))
	_prism(entrance, _g - 0.8, _g + 3.4, FOKA_WALL, FOKA_ROOF.darkened(0.06))
	var strip := _lpoly([[50.72, -1.75], [65.0, -1.65], [65.0, 2.15],
		[63.0, 2.15], [63.0, -0.05], [50.72, -0.05]])
	_prism(strip, _g - 1.0, _g + 4.1, FOKA_BASE, FOKA_ROOF)
	_prism(_lrect(Rect2(30.45, -0.12, 20.27, 22.57)), _g + 5.75, _g + 6.5,
			FOKA_WALL, Color.TRANSPARENT)
	_foka_barrel()
	_foka_rooflights()
	for v: float in [4.1, 16.3]:
		_lbox(40.6, v, 0.32, 0.40, _g + 8.7, _g + 9.18, FOKA_ROOF)
	_collide(_largest(Geometry2D.merge_polygons(base, entrance)))
	_collide(strip)
	_foka_facades(base, entrance)


func _foka_roof_height(t: float) -> float:
	return 6.5 + lerpf(0.26, 0.46, t) + 1.94 * sin(PI * t)


func _foka_rooflights() -> void:
	for u: float in [34.6, 36.8, 44.1, 46.3]:
		var near := _g + _foka_roof_height((u - 0.53 - 30.45) / 20.27) + 0.06
		var far := _g + _foka_roof_height((u + 0.53 - 30.45) / 20.27) + 0.06
		for v: float in [7.0, 9.4, 11.8, 14.2]:
			var a := _w(u - 0.53, v - 0.60)
			var b := _w(u + 0.53, v - 0.60)
			var c := _w(u + 0.53, v + 0.60)
			var d := _w(u - 0.53, v + 0.60)
			var p := Vector3(a.x, near, a.y)
			var q := Vector3(b.x, far, b.y)
			var r := Vector3(c.x, far, c.y)
			var s := Vector3(d.x, near, d.y)
			_quad(p, q, r, s, (s - p).cross(q - p).normalized(), Color("#a6bdc3"))


## A shallow barrel spanning along the building's length, with pale sloping shoulders.
func _foka_barrel() -> void:
	const SECTIONS := 8
	var foot := _g + 6.5
	var across := Vector3(_b.x, 0.0, _b.y)
	for i in SECTIONS:
		var t0 := float(i) / SECTIONS
		var t1 := float(i + 1) / SECTIONS
		var u0 := lerpf(30.45, 50.72, t0)
		var u1 := lerpf(30.45, 50.72, t1)
		var y0 := _g + _foka_roof_height(t0)
		var y1 := _g + _foka_roof_height(t1)
		var a := _w(u0, -0.12)
		var b := _w(u1, -0.12)
		var c := _w(u1, 22.45)
		var d := _w(u0, 22.45)
		var p := Vector3(a.x, y0, a.y)
		var q := Vector3(b.x, y1, b.y)
		var r := Vector3(c.x, y1, c.y)
		var s := Vector3(d.x, y0, d.y)
		var normal := (s - p).cross(q - p).normalized()
		_quad(p, q, r, s, normal, FOKA_SHOULDER if i == 0 or i == SECTIONS - 1 else FOKA_ROOF)
		_quad(Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), q, p, -across, FOKA_WALL)
		_quad(Vector3(d.x, foot, d.y), Vector3(c.x, foot, c.y), r, s, across, FOKA_WALL)
		if i == 0:
			_quad(Vector3(a.x, foot, a.y), Vector3(d.x, foot, d.y), s, p,
					Vector3(-_a.x, 0.0, -_a.y), FOKA_SHOULDER)
		elif i == SECTIONS - 1:
			_quad(Vector3(b.x, foot, b.y), Vector3(c.x, foot, c.y), r, q,
					Vector3(_a.x, 0.0, _a.y), FOKA_SHOULDER)


func _foka_facades(base: PackedVector2Array, entrance: PackedVector2Array) -> void:
	var pitch_side := _w(30.45, -0.12)
	var pitch_east := _w(50.72, -0.12)
	var public_side := _w(30.45, 22.45)
	var public_east := _w(50.72, 22.45)
	var main_width := kit_front_out(base[7], base[0], _out(base, base[7], base[0]))
	kit_night("public_dark", 6.3)
	var broad := kit_rhythm(0.5, main_width - 0.5, [2, 2, 2, 1, -0.7])
	for u: float in broad:
		kit_curtain(u - 1.62, u + 1.62, _g + 2.0, _g + 5.40, 1.45, 3.40,
				FOKA_GLASS, FOKA_FRAME, FOKA_SHOULDER)
	kit_shade(0.35, main_width - 0.35, _g + 5.65, 0.13, FOKA_WALL)
	var end_width := kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_night("public_dark", 6.3)
	for u: float in kit_rhythm(0.4, end_width - 0.4, [-0.8, 2, 2, 1, -0.8]):
		kit_curtain(u - 1.10, u + 1.10, _g + 2.52, _g + 5.35, 1.5, 3.0,
				FOKA_GLASS, FOKA_FRAME, FOKA_SHOULDER)
	for edge: PackedVector2Array in [PackedVector2Array([public_side, public_east]),
			PackedVector2Array([pitch_east, pitch_side])]:
		var width := kit_front(edge[0], edge[1])
		kit_night("public_dark", 8.8)
		kit_face(0.13)
		var slots := kit_rhythm(0.88, width - 0.88, [1, 1, 1, 1, 1, 1, 1, 1, 1])
		for u: float in slots:
			kit_casement(u, _g + 6.12, minf(1.20, 0.31 + _foka_roof_height(u / width) - 6.76),
					0.44, FOKA_FRAME, FOKA_GLASS, Bars.NONE, false)
	var door_width := kit_front_out(entrance[2], entrance[3], _out(entrance, entrance[2], entrance[3]))
	kit_night("public_dark", 3.4)
	kit_curtain(0.65, 4.45, _g + 0.20, _g + 2.40, 1.3, 2.2, FOKA_GLASS, FOKA_FRAME, FOKA_SHOULDER)
	kit_lobby(5.6, 10.25, 2.52, Color("#9d8770"), true)
	kit_curtain(11.55, door_width - 0.65, _g + 0.20, _g + 2.40, 1.3, 2.2,
			FOKA_GLASS, FOKA_FRAME, FOKA_SHOULDER)
	kit_canopy(door_width * 0.50, _g + 2.65, 2.7, 0.74, FOKA_BASE, FOKA_WALL)
	_mur84_fascia("PŁYWALNIA", door_width * 0.50, _g + 3.27, 0.051, FOKA_FRAME, M_STONE)
	var tail := door_width * 0.50 - 1.65
	_ktri(tail - 0.33, _g + 2.91, tail, _g + 2.99, tail - 0.24, _g + 3.20, 0.065, FOKA_BASE)
	_ktri(tail - 0.25, _g + 2.95, tail + 0.32, _g + 2.95, tail + 0.23, _g + 3.18, 0.065, FOKA_BASE)
	_ktri(tail + 0.10, _g + 3.07, tail + 0.45, _g + 3.29, tail + 0.52, _g + 3.19, 0.065, FOKA_BASE)


## Short fascia words use the shared glyphs. Merge solid rectangles in each glyph into a single quad.
func _mur84_fascia(word: String, middle: float, top: float, pixel: float, ink: Color, material: float) -> void:
	var pixels := {}
	PixelFont.each_pixel(word, 0, func(x: int, y: int) -> void: pixels[Vector2i(x, y)] = true)
	var width := PixelFont.width(word)
	var left := middle - width * pixel * 0.5
	for y in PixelFont.ROWS:
		for x in width:
			if not pixels.erase(Vector2i(x, y)):
				continue
			var right := x + 1
			while pixels.erase(Vector2i(right, y)):
				right += 1
			var bottom := y + 1
			while bottom < PixelFont.ROWS:
				var solid := true
				for col in range(x, right):
					if not pixels.has(Vector2i(col, bottom)):
						solid = false
						break
				if not solid:
					break
				for col in range(x, right):
					pixels.erase(Vector2i(col, bottom))
				bottom += 1
			_kquad(left + x * pixel, left + right * pixel, top - bottom * pixel,
					top - y * pixel, _face + 0.16, ink, material)


# --- Dom studencki nr 4, Zamenhofa 10A (docs/landmarks/specs/dom_studencki_4.md) ----------------

const DS4_ORIGIN := Vector2(-1976.4, -1854.9)
const DS4_AXIS := Vector2(0.506, 0.862)
const DS4_WALL := Color("#d9d7cd")
const DS4_BASE := Color("#939089")
const DS4_FRAME := Color("#f6f4ee")
const DS4_GLASS := Color("#59646c")
const DS4_ACCESS_BAYS := [1, 1, 1, 1, 1, 1, 1, 1, -0.22, 1, 1, 1, 1, 1, 1, 1,
		-0.22, 1, 1, 1, 1, 1, 1, 1]
const DS4_ROOF := Color("#808c98")
const DS4_VENT := Color("#636a70")
const DS4_EAVE := 18.0
const DS4_EXHAUSTS := [
	[5.4, 7.9, 1.3, 0.8, 1.35], [9.5, 2.8, 1.8, 0.65, 1.9],
	[14.1, 9.7, 1.2, 0.7, 0.9], [20.0, 5.5, 1.7, 0.65, 1.15],
	[25.7, 3.0, 1.65, 0.75, 1.8], [31.4, 8.9, 1.3, 0.75, 1.2],
	[36.9, 5.0, 1.75, 0.6, 0.7], [43.7, 9.1, 1.45, 0.7, 1.35],
	[49.9, 4.8, 1.45, 0.7, 1.2], [55.6, 7.7, 1.75, 0.7, 0.95],
	[62.4, 3.4, 1.55, 0.65, 1.45], [67.5, 8.3, 1.6, 0.6, 0.75],
	[73.0, 3.9, 1.8, 0.75, 1.8], [77.0, 9.0, 1.6, 0.7, 1.85],
	# Shorter companions across the ridge and around the larger exhausts.
	[5.1, 4.8, 0.6, 0.53, 0.45], [11.0, 6.2, 0.9, 0.5, 0.68],
	[18.1, 8.55, 0.75, 0.58, 0.65], [26.2, 6.5, 1.15, 0.5, 0.65],
	[34.0, 10.5, 0.8, 0.65, 0.42], [46.6, 8.3, 0.75, 0.65, 0.7],
	[55.8, 4.0, 0.9, 0.65, 0.55], [67.6, 5.3, 0.85, 0.5, 0.75],
	[78.8, 5.6, 1.15, 0.6, 0.75], [81.3, 9.3, 0.6, 0.6, 0.5],
]


func _find_dom_studencki_4() -> void:
	_add_site("dom_studencki_4", [_landmark("Dom studencki nr 4")])


## The dormitory is the narrow slab behind Zamenhofa 10. Its own roof carries the exhaust banks.
func _build_dom_studencki_4(site: Dictionary) -> void:
	var body := _simplify(site["zone"][0], 0.13)
	_mode = M_STONE
	_g = _ground_under(body)
	_prism(body, _g - 0.8, _g + 0.85, DS4_BASE, Color.TRANSPARENT)
	_prism(body, _g + 0.85, _g + DS4_EAVE, DS4_WALL, Color.TRANSPARENT)
	kit_front(DS4_ORIGIN, DS4_ORIGIN + DS4_AXIS)
	var eave := _g + DS4_EAVE
	_hip(42.1, 6.8, 42.4, 7.1, eave, 0.48, DS4_ROOF)
	for bank: Array in DS4_EXHAUSTS:
		_lbox(bank[0], bank[1], bank[2], bank[3], eave + 0.04, eave + 0.48 + float(bank[4]),
				DS4_VENT, M_STONE, DS4_ROOF.darkened(0.11))
	_collide(body)
	_ds4_access_front(body)
	var garden := kit_front_out(body[9], body[10], _out(body, body[9], body[10]))
	kit_night("flats_warm", DS4_EAVE)
	kit_flat(5.8)
	kit_panes(_spread(2.0, garden - 2.0, 22), [_g + 1.65, _g + 4.85, _g + 8.05,
			_g + 11.25, _g + 14.45], 1.58, 1.48, DS4_GLASS)
	kit_panes(_spread(4.0, garden - 4.0, 11), [_g + 0.19], 0.91, 0.41, DS4_GLASS.darkened(0.23))
	for edge: int in [0, 6]:
		var a := body[edge]
		var b := body[edge + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", DS4_EAVE)
		kit_flat(5.4)
		var end_bays := kit_rhythm(1.8, width - 1.8, [1, 1, 1])
		var rows := [_g + 1.65, _g + 4.85, _g + 8.05, _g + 11.25, _g + 14.45]
		if edge == 0:
			kit_casements(end_bays, rows, 1.48, 0.76, DS4_FRAME, DS4_GLASS, Bars.NONE, false)
		else:
			kit_panes(end_bays, rows, 1.52, 1.48, DS4_GLASS)


## Two old joints break the long sash grid. The reception canopy sits near the first joint.
func _ds4_access_front(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[3], body[4], _out(body, body[3], body[4]))
	kit_night("flats_warm", DS4_EAVE)
	kit_flat(5.8)
	var bays := kit_rhythm(2.1, width - 2.1, DS4_ACCESS_BAYS)
	var door := bays[9]
	kit_casements(bays, [_g + 11.25, _g + 14.45], 1.48, 0.79,
			DS4_FRAME, DS4_GLASS, Bars.MULLION, false)
	kit_casements(bays, [_g + 1.65, _g + 4.85, _g + 8.05], 1.48, 0.79,
			DS4_FRAME, DS4_GLASS, Bars.NONE, false, Color.TRANSPARENT, [Vector2i(9, 0)])
	var stair := (bays[7] + bays[8]) * 0.5
	var joint := (bays[14] + bays[15]) * 0.5
	kit_lesenes(joint - 0.08, joint + 0.08, _g + 0.85, _g + 17.72, 1, DS4_BASE, 0.16)
	kit_stair_strip(stair, _g + 8.15, _g + 17.45, 0.28, DS4_BASE, DS4_GLASS, 3.1)
	kit_night("glass_lantern")
	kit_stair_strip(stair, _g + 1.92, _g + 8.15, 0.28, DS4_BASE, Color("#716f62"), 3.1)
	kit_lobby(door - 1.03, door + 1.03, 2.79, Color("#a08b6f"))
	kit_face(0.135)
	kit_lesenes(door - 0.09, door + 0.09, _g + 0.26, _g + 2.77, 1, DS4_FRAME, 0.11)
	kit_face(0.0)
	kit_canopy(door, _g + 3.12, 1.65, 1.18, DS4_BASE, DS4_WALL)
	kit_letters("AKADEMIK 4", door, _g + 3.46, 0.34, DS4_BASE.darkened(0.35))
	_kbox(door - 1.41, door + 1.41, 0.01, 0.97, _g - 0.14, _g + 0.18, DS4_BASE)


# --- SP 210, Karmelicka 13 (docs/landmarks/specs/sp_210.md) -------------------------------------

const SP210_ORIGIN := Vector2(-2172.7, -1450.8)
const SP210_AXIS := Vector2(0.469, 0.883)
const SP210_WALL := Color("#ded3bd")
const SP210_BASE := Color("#ab8177")
const SP210_FRAME := Color("#f8f6ee")
const SP210_GLASS := Color("#59656d")
const SP210_STAIR_GLASS := Color("#737979")
const SP210_ROOF := Color("#858c94")
const SP210_HALL_WALL := Color("#d6d6cd")
const SP210_HALL_ROOF := Color("#666b75")
const SP210_LINK_ROOF := Color("#5e636c")
# The unnamed OSM link joins the two named outlines at their Dzielna ends.
const SP210_LINK := [
	-2168.8, -1402.9, -2181.2, -1396.2, -2183.0, -1399.5, -2169.2, -1406.9,
	-2168.9, -1406.9, -2167.3, -1403.8,
]


func _find_sp_210() -> void:
	var school := _landmark("Szkoła Podstawowa nr 210 im. Bohaterów Pawiaka")
	var hall := _landmark("Hala Sportowa SP210")
	if school.size() >= 3 and hall.size() >= 3:
		_add_site("sp_210", [school, hall, _pts(SP210_LINK)])


## The taller gym sits on the low service wing. The bridge spans the south edge of the open yard.
func _build_sp_210(site: Dictionary) -> void:
	var school := _simplify(site["zone"][0], 0.18)
	var hall := _simplify(site["zone"][1], 0.22)
	var bridge: PackedVector2Array = site["zone"][2]
	_mode = M_STONE
	_g = minf(_ground_under(school), _ground_under(hall))
	kit_front(SP210_ORIGIN, SP210_ORIGIN + SP210_AXIS)
	var school_roof := _g + 12.8
	_prism(school, _g - 0.8, _g + 0.7, SP210_BASE, Color.TRANSPARENT)
	_prism(school, _g + 0.7, school_roof, SP210_WALL, SP210_ROOF)
	for bank: Array in [[5.1, 5.9, 2.5, 0.42, 0.95], [6.2, 11.9, 2.85, 0.45, 1.1],
			[16.0, 9.0, 1.6, 0.52, 0.75], [22.8, 12.3, 2.65, 1.15, 1.30],
			[31.5, 8.6, 2.55, 0.52, 0.9], [40.3, 7.1, 2.25, 0.56, 1.0],
			[46.6, 12.6, 1.5, 0.64, 0.82]]:
		_lbox(bank[0], bank[1], bank[2], bank[3], school_roof, school_roof + float(bank[4]),
				SP210_ROOF.darkened(0.22), M_STONE, SP210_ROOF.darkened(0.08))

	var apron_roof := _g + 4.6
	var gym := _lrect(Rect2(14.05, 45.18, 30.15, 19.18))
	var link_head := _lrect(Rect2(39.85, 33.24, 5.42, 6.3))
	_prism(hall, _g - 0.8, apron_roof, SP210_HALL_WALL, Color.TRANSPARENT)
	for exposed: PackedVector2Array in Geometry2D.clip_polygons(hall, gym):
		_cap(exposed, apron_roof, SP210_LINK_ROOF)
	_prism(gym, apron_roof, _g + 9.5, SP210_HALL_WALL, SP210_HALL_ROOF)
	_prism(link_head, apron_roof, _g + 6.0, SP210_HALL_WALL, SP210_LINK_ROOF)
	_prism(bridge, _g + 2.25, _g + 5.6, SP210_HALL_WALL, SP210_LINK_ROOF)
	_soffit(bridge, _g + 2.25, SP210_LINK_ROOF.darkened(0.15))
	_collide(school)
	_collide(hall)
	_sp210_facades(school, hall, gym, bridge)


## Classroom rows stop at their mapped offsets. The gym and bridge keep their own window lines.
func _sp210_facades(school: PackedVector2Array, hall: PackedVector2Array,
		gym: PackedVector2Array, bridge: PackedVector2Array) -> void:
	var sills := [_g + 1.77, _g + 5.38, _g + 8.98]
	for front: Array in [[1, [1, 1.15, 1]], [5, [1, 1.2, 1, 1.2, 1, 1.2, 1, 1]],
			[9, [1, 1.15, 1]], [10, [1, 1, 1.15, 1.15, 1, 1]], [0, [1, 1, -0.8, 1, 1]]]:
		var edge: int = front[0]
		var a := school[edge]
		var b := school[(edge + 1) % school.size()]
		var width := kit_front_out(a, b, _out(school, a, b))
		var rhythm: Array = front[1].duplicate()
		if _o.is_equal_approx(b):
			rhythm.reverse()
		kit_night("public_dark", 12.8)
		kit_casements(kit_rhythm(0.35, width - 0.35, rhythm), sills, 1.68, 0.9,
				SP210_FRAME, SP210_GLASS, Bars.TEE, edge != 0)
	for front: Array in [[11, 3], [15, 9], [19, 3]]:
		var edge: int = front[0]
		var a := school[edge]
		var b := school[(edge + 1) % school.size()]
		var width := kit_front_out(a, b, _out(school, a, b))
		kit_night("public_dark", 12.8)
		kit_casements(_spread(0.42, width - 0.42, front[1]), sills, 1.62, 0.86, SP210_FRAME,
				SP210_GLASS, Bars.MULLION, false, Color.TRANSPARENT,
				[Vector2i(0, 0)] if edge == 11 else [])
	for edge: int in [3, 7, 13, 17]:
		_sp210_stair_bay(school, edge, edge == 17, edge == 13)
	_sp210_gym_glazing(gym, hall, bridge)


func _sp210_stair_bay(school: PackedVector2Array, edge: int, entry: bool, link: bool) -> void:
	var a := school[edge]
	var b := school[(edge + 1) % school.size()]
	var width := kit_front_out(a, b, _out(school, a, b))
	var mid := width * 0.5
	kit_lesenes(0.0, width, _g + 0.72, _g + 12.75, 1, SP210_BASE, width - 0.22)
	kit_face(0.04)
	kit_night("office_rows", 12.8)
	# Leave a full painted spandrel between the tall stair openings.
	var first := 1 if entry or link else 0
	for floor_index in range(first, 3):
		var sill := _g + 1.65 + float(floor_index) * 3.65
		kit_stair_strip(mid, sill, sill + 1.72, 0.48, SP210_FRAME, SP210_STAIR_GLASS, 1.72)
	kit_face(0.0)
	if entry:
		kit_lobby(mid - 0.94, mid + 0.94, 2.65, Color("#948571"))
		kit_face(0.04)
		kit_canopy(mid, _g + 2.98, 1.22, 1.42, SP210_STAIR_GLASS, SP210_BASE)
		kit_face(1.46)
		kit_letters("SZKOŁA 210", mid, _g + 3.0, 0.14, SP210_FRAME)
		kit_face(0.0)
		_kbox(mid - 1.17, mid + 1.17, 0.02, 1.02, _g - 0.16, _g + 0.20, SP210_BASE.darkened(0.13))


func _sp210_gym_glazing(gym: PackedVector2Array, hall: PackedVector2Array,
		bridge: PackedVector2Array) -> void:
	for plan: Array in [[0, [4, 3]], [1, [3, 2]], [2, [7]], [3, [3]]]:
		var a := gym[int(plan[0])]
		var b := gym[(int(plan[0]) + 1) % gym.size()]
		var width := kit_front_out(a, b, _out(gym, a, b))
		kit_night("public_dark", 9.5)
		var groups: Array = plan[1]
		var bays := 0
		for n: int in groups:
			bays += n
		var centres := kit_rhythm(0.9, width - 0.9, groups)
		var step := (width - 1.8) / float(bays)
		for i in groups.size():
			var half_width := float(groups[i]) * step * 0.5 - 0.14
			kit_ribbon(centres[i] - half_width, centres[i] + half_width, _g + 6.72, 1.27,
					step, SP210_FRAME, SP210_GLASS)
			if plan[0] == 0:
				# Four of the court lights use the weekday evening work share.
				# This rank fades at the next game phase, after the public evening session.
				var spacing := half_width * 2.0 / float(groups[i])
				var lit_glass := pack_pane(1, 0.19, 0.67)
				for bay in [0, 2]:
					var u := centres[i] - half_width + (float(bay) + 0.5) * spacing
					_kquad(u - spacing * 0.5 + 0.08, u + spacing * 0.5 - 0.08,
							_g + 6.79, _g + 7.86, 0.105, SP210_STAIR_GLASS, lit_glass)

	var apron := kit_front_out(hall[4], hall[5], _out(hall, hall[4], hall[5]))
	kit_night("public_dark", 4.6)
	kit_casements(kit_rhythm(1.2, apron - 1.2, [1, 1, 1, 1, -0.5, 1, 1]),
			[_g + 1.28], 1.32, 0.82, SP210_FRAME, SP210_GLASS, Bars.MULLION, false)
	for edge: int in [0, 2]:
		var a := bridge[edge]
		var b := bridge[edge + 1]
		var width := kit_front_out(a, b, _out(bridge, a, b))
		kit_night("public_dark", 5.6)
		var bays := _spread(0.85, width - (2.0 if edge == 2 else 0.85), 7)
		kit_panes(bays, [_g + 3.72], 1.04, 0.8, SP210_GLASS, 0.05, false)


# --- Bursa nr 6, Okopowa 55A (docs/landmarks/specs/bursa_6.md) -----------------------------------

const BURSA6_ORIGIN := Vector2(-3084.3, -1600.2)
const BURSA6_AXIS := Vector2(-0.266, 0.964)
const BURSA6_WALL := Color("#d7cbb5")
const BURSA6_BASE := Color("#a2816a")
const BURSA6_FRAME := Color("#f8f5ed")
const BURSA6_GLASS := Color("#626c71")
const BURSA6_ROOF_N := Color("#747981")
const BURSA6_ROOF_S := Color("#6a7078")
const BURSA6_LINK_ROOF := Color("#717e72")
# The lower west connector belongs to the northern LoD2 run and ends at the school's wall.
const BURSA6_LINK := [-3119.1, -1624.9, -3106.65, -1627.0, -3104.95, -1616.9, -3117.4, -1614.9]


func _find_bursa_6() -> void:
	var outline := _landmark("Bursa nr 6 w Warszawie")
	if outline.size() < 3:
		return
	# The bounding-box centre of the L-shaped LoD2 run sits just outside the mapped wall.
	# Drop that run without taking the neighbouring school's shell or the open courtyard.
	var north_run_centre := _circle(Vector2(-3099.3, -1615.66), 0.65, 4)
	_add_site("bursa_6", [outline, _pts(BURSA6_LINK), north_run_centre])


## One connected perimeter up to the link roof, with two separate deck levels above it.
func _build_bursa_6(site: Dictionary) -> void:
	var outline := _simplify(site["zone"][0], 0.17)
	var link: PackedVector2Array = site["zone"][1]
	var base := _largest(Geometry2D.merge_polygons(outline, link))
	_mode = M_STONE
	_g = _ground_under(base)
	kit_front(BURSA6_ORIGIN, BURSA6_ORIGIN + BURSA6_AXIS)
	var south_limit := _lrect(Rect2(Vector2(0.18, -2.0), Vector2(34.0, 18.0)))
	var south := _largest(Geometry2D.intersect_polygons(outline, south_limit))
	var low_roof := _g + 7.7
	var north_roof := _g + 12.0
	var south_roof := _g + 13.2
	_prism(base, _g - 0.9, low_roof, BURSA6_WALL, Color.TRANSPARENT)
	for exposed: PackedVector2Array in Geometry2D.clip_polygons(link, outline):
		_cap(exposed, low_roof, BURSA6_LINK_ROOF)
	_prism(outline, low_roof, north_roof, BURSA6_WALL, Color.TRANSPARENT)
	for exposed: PackedVector2Array in Geometry2D.clip_polygons(outline, south_limit):
		_cap(exposed, north_roof, BURSA6_ROOF_N)
	_prism(south, north_roof, south_roof, BURSA6_WALL, BURSA6_ROOF_S)
	for bank: Array in [[-17.5, 24.1, 1.65, 1.25, 1.8], [-18.1, 16.6, 1.55, 0.7, 1.25],
			[-21.2, 10.6, 1.7, 0.68, 1.0], [-13.1, 8.4, 1.5, 0.58, 0.64],
			[-5.3, 6.6, 1.25, 0.68, 0.9]]:
		_lbox(bank[0], bank[1], bank[2], bank[3], north_roof, north_roof + float(bank[4]),
				BURSA6_ROOF_N.darkened(0.22), M_STONE, BURSA6_ROOF_N)
	for bank: Array in [[4.4, 9.05, 1.1, 1.55, 1.55], [10.4, 4.6, 1.3, 0.58, 0.6],
			[17.4, 6.1, 1.25, 0.75, 0.68], [25.0, 6.5, 1.05, 0.72, 0.7]]:
		_lbox(bank[0], bank[1], bank[2], bank[3], south_roof, south_roof + float(bank[4]),
				BURSA6_ROOF_S.darkened(0.22), M_STONE, BURSA6_ROOF_S)
	_collide(base)
	_bursa6_facades(outline, base)


## Street axes follow each plane of the Okopowa bend and stop at the party-wall connectors.
func _bursa6_facades(outline: PackedVector2Array, base: PackedVector2Array) -> void:
	for front: Array in [[1, [1, 1, 1.15, 1, 1, 1.15], 0.78], [2, [1], 0.83],
			[3, [1.2], 0.99], [4, [1], 0.86], [6, [1, 1, 1.15, 1, 1], 0.81],
			[8, [1, 1, 1, 1, -0.4, 1, 1.45], 0.92], [9, [1, 1], 0.74]]:
		var edge: int = front[0]
		var a := outline[edge]
		var b := outline[(edge + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("flats_warm", 13.2 if edge in [8, 9] else 12.0)
		kit_flat(5.6)
		var rhythm: Array = front[1]
		var bays := kit_rhythm(0.34, width - 0.34, rhythm)
		var upper := 9.12 if edge in [8, 9] else 8.48
		var rows := [_g + 1.62, _g + (upper + 1.62) * 0.5, _g + upper]
		var skip := [Vector2i(0, 0)] if edge == 8 else []
		if edge == 8:
			for row in rows.size():
				skip.append(Vector2i(bays.size() - 1, row))
				kit_casement(bays[-1], rows[row], 1.60, 1.38, BURSA6_FRAME, BURSA6_GLASS, Bars.THIRDS)
		kit_casements(bays, rows, 1.60, front[2], BURSA6_FRAME, BURSA6_GLASS, Bars.TEE,
				true, Color.TRANSPARENT, skip)
		kit_lesenes(0.0, width, _g - 0.24, _g + 0.88, 1, BURSA6_BASE, width - 0.12)
		if edge == 8:
			var stair := (bays[3] + bays[4]) * 0.5
			kit_stair_strip(stair, _g + 5.0, _g + 11.45, 0.43, BURSA6_FRAME, BURSA6_GLASS, 3.2)
			kit_night("glass_lantern")
			kit_stair_strip(stair, _g + 1.08, _g + 5.0, 0.43, BURSA6_FRAME, Color("#817d6d"), 3.92)
			var door := bays[0]
			kit_lobby(door - 1.02, door + 1.02, 2.78, Color("#a48b6e"))
			kit_canopy(door, _g + 2.99, 1.45, 1.16, BURSA6_BASE, BURSA6_WALL)
			kit_letters("BURSA 6", door, _g + 3.32, 0.36, BURSA6_BASE.darkened(0.35))
			_kbox(door - 1.23, door + 1.23, 0.02, 0.75, _g - 0.16, _g + 0.15, BURSA6_BASE)
	for edge: int in [20, 18]:
		var width := kit_front_out(base[edge], base[edge + 1], _out(base, base[edge], base[edge + 1]))
		kit_night("flats_warm", 7.7)
		kit_flat(5.6)
		kit_casements(kit_rhythm(0.35, width - 0.35, [1, 1, -0.65, 1, 1]),
				[_g + 1.48, _g + 4.75], 1.48, 0.66, BURSA6_FRAME, BURSA6_GLASS, Bars.TEE, false)
		kit_lesenes(0.0, width, _g - 0.22, _g + 0.74, 1, BURSA6_BASE, width - 0.12)
		if edge == 20:
			kit_stair_strip(width * 0.5, _g + 4.35, _g + 6.77, 0.39, BURSA6_FRAME, BURSA6_GLASS, 2.42)
			kit_night("glass_lantern")
			kit_stair_strip(width * 0.5, _g + 1.1, _g + 4.35, 0.39, BURSA6_FRAME, Color("#817d6d"), 3.25)
	for edge: int in [10, 11, 13, 15, 17, 18, 19]:
		var a := outline[edge]
		var b := outline[edge + 1]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("flats_warm", 12.0)
		kit_flat(5.6)
		kit_lesenes(0.0, width, _g - 0.24, _g + 1.0, 1, BURSA6_BASE, width - 0.12)
		var bays := _spread(0.5, width - 0.5, clampi(roundi(width / 2.7), 1, 5))
		var rows := [_g + 1.64, _g + 5.05, _g + 8.55]
		if edge in [11, 15, 17]:
			kit_casements(bays, rows, 1.51, 0.61, BURSA6_FRAME, BURSA6_GLASS, Bars.NONE, false)
		else:
			kit_panes(bays, rows, 1.22, 1.51, BURSA6_GLASS)


# --- Osiedle Graniczna, Grzybowska 2 (queue 99) -----------------------------------------------

const GRANICZNA_SOUTH_ORIGIN := Vector2(-1461.4, -381.8)
const GRANICZNA_SOUTH_AXIS := Vector2(0.9934, -0.1155)
const GRANICZNA_NORTH_ORIGIN := Vector2(-1458.2, -405.9)
const GRANICZNA_NORTH_AXIS := Vector2(0.969, -0.2479)
const GRANICZNA_WALL := Color("#c4c5c3")
const GRANICZNA_FRAME := Color("#f3f3ec")
const GRANICZNA_GLASS := Color("#526473")
const GRANICZNA_SHOP_GLASS := Color("#465c61")
const GRANICZNA_STAIR_GLASS := Color("#7b7973")
const GRANICZNA_LOBBY := Color("#e6ca9d")
const GRANICZNA_BASE := Color("#41494e")
const GRANICZNA_ROOF := Color("#94908a")
const GRANICZNA_TERRACE := Color("#a29b90")
const GRANICZNA_PARK_DECK := Color("#85858a")
const GRANICZNA_WELL := Color("#5c5e60")


## The one mapped outline covers two buildings and the link. The cut keeps the two south
## LoD2 runs in A, and the north run, the low east run and the OSM shell centre in B.
func _find_graniczna() -> void:
	var outline := _landmark("Osiedle \"Graniczna\"")
	if outline.size() < 3:
		return
	_graniczna_frame(GRANICZNA_NORTH_ORIGIN, GRANICZNA_NORTH_AXIS)
	var cut := -1.0
	var south := Geometry2D.intersect_polygons(outline, _urect(-16.0, 54.0, -38.0, cut))
	var north := Geometry2D.intersect_polygons(outline, _urect(-16.0, 54.0, cut, 42.0))
	if south.is_empty() or north.is_empty():
		return
	_add_site("graniczna_a", south)
	sites[-1]["grade_ring"] = outline
	_add_site("graniczna_b", north)
	sites[-1]["replaces_photo_front"] = "b2162"
	sites[-1]["grade_ring"] = outline


func _graniczna_frame(origin: Vector2, axis: Vector2) -> void:
	_o = origin
	_a = axis.normalized()
	_b = Vector2(_a.y, -_a.x)


func _build_graniczna_a(site: Dictionary) -> void:
	_graniczna_frame(GRANICZNA_SOUTH_ORIGIN, GRANICZNA_SOUTH_AXIS)
	_g = _ground_under(site["grade_ring"])
	_mode = M_STONE
	var base := kit_ccw(_lpoly([[1.0, 2.9], [43.1, 2.9], [45.0, 16.9], [37.6, 16.9],
			[34.7, 19.1], [12.2, 18.4], [3.0, 15.8]]))
	_prism(base, _g - 0.8, _g + 5.7, GRANICZNA_BASE, GRANICZNA_WELL)
	_collide(base)
	var lower := _graniczna_terrace([[0.3, 2.7], [44.9, 2.7], [46.9, 17.3], [37.6, 17.3],
			[36.0, 20.3], [33.7, 20.0], [33.4, 21.3], [11.8, 18.7], [2.7, 16.6]], 5.7, 16.0, GRANICZNA_TERRACE)
	_soffit(lower, _g + 5.7, GRANICZNA_BASE)
	# The returns step in at the shoulders. The tall passage wall remains in one plane.
	_graniczna_terrace([[0.8, 2.7], [44.9, 2.7], [46.4, 16.7], [42.0, 16.7],
			[39.3, 15.8], [12.5, 16.3], [10.8, 15.3], [3.7, 15.3]], 16.0, 22.1, GRANICZNA_TERRACE)
	_graniczna_terrace([[2.1, 2.7], [43.7, 2.7], [45.0, 15.9], [42.0, 15.9],
			[39.3, 15.8], [12.5, 16.3], [10.8, 15.3], [4.2, 15.3]], 22.1, 30.5, GRANICZNA_TERRACE)
	var roof := _graniczna_terrace([[3.0, 2.7], [42.9, 2.7], [44.3, 14.5], [39.3, 14.5],
			[39.3, 15.8], [12.5, 16.3], [10.8, 15.3], [4.8, 15.3]], 30.5, 40.8, GRANICZNA_ROOF)
	_parapet(roof, _g + 40.8, 0.28, GRANICZNA_WALL)
	for bay: Array in [
		[[6.3, 1.15], [7.6, -0.1], [20.5, -0.1], [22.0, 1.0], [22.0, 3.2], [6.3, 3.2]],
		[[24.4, 1.0], [25.8, -0.1], [38.6, -0.1], [40.0, 1.1], [40.0, 3.2], [24.4, 3.2]],
	]:
		var projection := _graniczna_terrace(bay, 5.7, 24.9, GRANICZNA_TERRACE)
		for overhang in Geometry2D.clip_polygons(projection, lower):
			_soffit(overhang, _g + 5.7, GRANICZNA_BASE)
	# A covered strip and the U of the plant screen leave the front half of the well open.
	_lbox(24.05, 11.05, 13.75, 2.05, _g + 40.8, _g + 43.5, GRANICZNA_WALL, M_STONE, GRANICZNA_ROOF)
	_graniczna_terrace([[10.3, 4.05], [37.8, 4.05], [37.8, 9.0], [37.4, 9.0],
			[37.4, 4.45], [10.7, 4.45], [10.7, 9.0], [10.3, 9.0]], 40.8, 43.5, GRANICZNA_ROOF)
	_cap(kit_ccw(_urect(10.7, 37.4, 4.45, 9.0)), _g + 40.85, GRANICZNA_WELL)
	# Keep the vents below the signed roof rim.
	for at: Vector2 in [Vector2(15.3, 6.8), Vector2(24.8, 6.6), Vector2(31.4, 7.2)]:
		kit_chimney(at.x, at.y, _g + 40.85, 0.57, GRANICZNA_PARK_DECK, 0.78)
	var frame := Transform2D(_a, _b, _o)
	_graniczna_street_facades(frame)
	_graniczna_south_returns(frame)


func _build_graniczna_b(site: Dictionary) -> void:
	_graniczna_frame(GRANICZNA_NORTH_ORIGIN, GRANICZNA_NORTH_AXIS)
	_g = _ground_under(site["grade_ring"])
	_mode = M_STONE
	var base := kit_ccw(_lpoly([[0.2, 0.65], [31.1, 0.65], [33.45, 8.0],
			[33.45, 30.1], [27.0, 35.7], [5.8, 35.7], [5.8, 33.75], [0.2, 33.75]]))
	_prism(base, _g - 0.8, _g + 7.6, GRANICZNA_WALL.darkened(0.12), GRANICZNA_PARK_DECK)
	_collide(base)
	_graniczna_terrace([[0.2, 0.65], [31.1, 0.65], [33.45, 8.0], [33.45, 29.7],
			[27.0, 34.9], [5.8, 34.9], [5.8, 33.75], [0.2, 33.75]],
			7.6, 16.3, GRANICZNA_WELL)
	# The northward setbacks leave two arms and the low deck at the bottom of the open court.
	_graniczna_terrace([[1.0, 15.0], [9.9, 15.0], [10.5, 33.55], [1.0, 33.55]],
			16.3, 19.3, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[1.5, 13.0], [11.7, 13.0], [11.7, 30.4], [1.5, 30.4]],
			19.3, 25.5, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[3.2, 12.5], [11.4, 12.5], [11.4, 26.0], [3.2, 26.0]],
			25.5, 31.0, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[21.0, 14.2], [32.9, 14.2], [32.9, 29.8], [26.7, 34.55], [20.9, 34.55]],
			16.3, 19.3, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[21.6, 13.0], [32.85, 13.0], [32.85, 24.2], [30.1, 24.2],
			[30.1, 32.2], [22.1, 32.2]], 19.3, 25.5, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[22.0, 12.5], [31.6, 12.5], [31.6, 23.0], [29.5, 23.0],
			[29.5, 28.7], [22.0, 28.7]], 25.5, 31.0, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[10.4, 30.6], [20.85, 30.6], [20.85, 34.65], [10.4, 34.65]],
			16.3, 19.3, GRANICZNA_PARK_DECK)
	_graniczna_terrace([[4.3, 0.2], [12.9, 0.2], [13.8, 3.4], [20.7, 3.4], [21.6, 0.2],
			[30.3, 0.2], [31.4, 13.2], [4.3, 13.2]], 16.3, 39.4, GRANICZNA_TERRACE)
	var roof := _graniczna_terrace([[4.4, 3.7], [30.6, 3.7], [30.6, 16.0], [27.6, 16.0],
			[27.6, 20.1], [22.8, 20.1], [22.8, 14.5], [11.8, 14.5], [11.8, 19.4],
			[6.9, 19.4], [6.9, 16.2], [4.4, 16.2]], 16.3, 40.9, GRANICZNA_ROOF)
	_parapet(roof, _g + 40.9, 0.3, GRANICZNA_WALL)
	_lbox(17.1, 8.9, 11.8, 4.35, _g + 40.9, _g + 43.7, GRANICZNA_WALL, M_STONE, GRANICZNA_ROOF)
	for u in [11.8, 22.0]:
		_lbox(u, 8.2, 1.0, 1.45, _g + 43.7, _g + 44.65, GRANICZNA_WALL, M_STONE, GRANICZNA_WELL)
	var garage := kit_ccw(_lpoly([[33.45, -6.7], [41.0, -6.7], [41.0, 1.35],
			[39.5, 1.35], [39.5, 7.75], [32.3, 7.75], [32.3, 2.2], [33.45, 2.2]]))
	_prism(garage, _g - 0.8, _g + 3.6, GRANICZNA_WALL.darkened(0.18), GRANICZNA_WELL)
	_collide(garage)
	var gallery := kit_ccw(_urect(15.1, 20.0, -8.7, 0.85))
	_prism(gallery, _g + 5.7, _g + 9.1, GRANICZNA_BASE, GRANICZNA_WELL)
	_soffit(gallery, _g + 5.7, GRANICZNA_BASE)
	var frame := Transform2D(_a, _b, _o)
	_graniczna_park_crossbar(frame)
	_graniczna_park_arms(frame)
	_graniczna_park_base(frame)


func _graniczna_terrace(plan: Array, low: float, high: float, deck: Color) -> PackedVector2Array:
	var ring := kit_ccw(_lpoly(plan))
	_prism(ring, _g + low, _g + high, GRANICZNA_WALL, deck)
	return ring


## The plan frame is kept separate from the facade kit's current edge.
func _graniczna_facade(front: Transform2D, a: Vector2, b: Vector2) -> float:
	var width := kit_front(front * a, front * b)
	kit_night("flats_warm")
	kit_flat(5.8)
	return width


func _graniczna_rows(first: float, floors: int, step := 3.2) -> Array:
	var rows: Array = []
	for floor in floors:
		rows.append(_g + first + floor * step)
	return rows


## Fit the opening to the measured width of its bay. The indices count occupied bays
## so the blind sections in the rhythm stay clear for entrance and stair glazing.
func _graniczna_flats(width: float, rhythm: Array, rows: Array, loggias: Array = [],
		balconies: Array = []) -> void:
	var cols := kit_rhythm(0.42, width - 0.42, rhythm)
	var units := 0.0
	for bay: float in rhythm:
		units += absf(bay)
	var scale := (width - 0.84) / units
	var col := 0
	for bay: float in rhythm:
		if bay < 0.0:
			continue
		var u := cols[col]
		var half := minf(1.2, bay * scale * 0.37)
		for floor in rows.size():
			var y: float = rows[floor]
			if col in loggias:
				kit_loggia(u, y - 0.43, 2.27, half, Rail.SCREEN, GRANICZNA_BASE,
						GRANICZNA_WALL, GRANICZNA_GLASS)
			else:
				var bars := Bars.MULLION if half > 0.66 else Bars.NONE
				kit_casement(u, y, 1.66, half, GRANICZNA_FRAME, GRANICZNA_GLASS, bars, false)
				if col in balconies and floor % 2 == 0:
					kit_balcony_run(u - half, u + half, y - 0.13, Rail.SCREEN, GRANICZNA_BASE,
							GRANICZNA_WALL, 0.56)
		col += 1


func _graniczna_shops(width: float, rhythm: Array, lobby: float) -> Array[float]:
	kit_night("retail_podium")
	var entries := kit_rhythm(0.8, width - 0.8, rhythm)
	for u in entries:
		kit_shopfront(u, _g + 0.22, _g + 3.5, 1.25, GRANICZNA_FRAME,
				GRANICZNA_SHOP_GLASS, GRANICZNA_BASE)
	kit_lobby(lobby - 0.82, lobby + 0.82, 3.55, GRANICZNA_LOBBY)
	kit_shade(0.65, width - 0.65, _g + 4.86, 0.49, GRANICZNA_BASE)
	return entries


func _graniczna_street_facades(frame: Transform2D) -> void:
	var lower := _graniczna_rows(6.45, 6, 3.08)
	var width := _graniczna_facade(frame, Vector2(7.6, -0.1), Vector2(20.5, -0.1))
	_graniczna_flats(width, [1.25, 0.85, 1.1, 1.05, 0.95], lower, [0, 4])
	kit_shade(0.12, width - 0.12, _g + 24.86, 0.36, GRANICZNA_WALL)
	width = _graniczna_facade(frame, Vector2(25.8, -0.1), Vector2(38.6, -0.1))
	_graniczna_flats(width, [1.15, 0.9, 1.05, 1.1, 1.1], lower, [0, 3])
	kit_shade(0.12, width - 0.12, _g + 24.86, 0.36, GRANICZNA_WALL)

	_graniczna_facade(frame, Vector2(22.0, 2.7), Vector2(24.4, 2.7))
	kit_casements([1.2], lower, 1.66, 0.5, GRANICZNA_FRAME,
			GRANICZNA_GLASS, Bars.NONE, false)
	width = _graniczna_facade(frame, Vector2(3.0, 2.7), Vector2(42.9, 2.7))
	_graniczna_flats(width, [-1.6, 0.8, 1.2, 1, 1, 0.95, 0.95, 1, 1, 0.95, 1.2, 0.8, -1.55],
			_graniczna_rows(25.72, 4, 3.58), [1, 9])
	kit_shade(0.5, width - 0.5, _g + 40.61, 0.25, GRANICZNA_WALL)

	width = _graniczna_facade(frame, Vector2(1.0, 2.9), Vector2(43.1, 2.9))
	var shops := _graniczna_shops(width, [-0.55, 1, 1, 1, 1, 1, -1.12, 1, 1, 1, 1, 1, 1, -0.48], 19.55)
	kit_face(0.26)
	for i in range(shops.size() - 1):
		var pier := (shops[i] + shops[i + 1]) * 0.5
		if absf(pier - 19.55) > 1.2:
			kit_lesenes(pier - 0.19, pier + 0.19, _g + 0.15, _g + 4.54, 1,
					GRANICZNA_WALL.darkened(0.24), 0.38)
	kit_face(0.07)
	kit_letters("SKLEP", shops[2], _g + 3.67, 0.32, GRANICZNA_FRAME)
	kit_letters("KAWIARNIA", shops[7], _g + 3.67, 0.32, GRANICZNA_FRAME)


func _graniczna_south_returns(frame: Transform2D) -> void:
	# Two short end fronts, split at the actual terrace floors.
	for side in [0, 1]:
		var east: bool = side == 0
		for tier: Array in [
			[Vector2(44.9, 2.7), Vector2(46.9, 17.3), Vector2(2.7, 16.6), Vector2(0.3, 2.7), 6.45, 3],
			[Vector2(44.9, 2.7), Vector2(46.4, 16.7), Vector2(3.7, 15.3), Vector2(0.8, 2.7), 16.55, 2],
			[Vector2(43.7, 2.7), Vector2(45.0, 15.9), Vector2(4.2, 15.3), Vector2(2.1, 2.7), 22.9, 2],
			[Vector2(42.9, 2.7), Vector2(44.3, 14.5), Vector2(4.8, 15.3), Vector2(3.0, 2.7), 31.15, 3],
		]:
			var i := 0 if east else 2
			var width := _graniczna_facade(frame, tier[i], tier[i + 1])
			var rhythm := [-0.8, 1.3, 1.2, -0.7] if tier[4] > 30.0 else [1.4, 1.1, -0.65]
			if not east:
				rhythm.reverse()
			_graniczna_flats(width, rhythm, _graniczna_rows(tier[4], tier[5]))
	# The shop glazing turns the Graniczna corner under the original overhang.
	var corner := _graniczna_facade(frame, Vector2(43.1, 2.9), Vector2(45.0, 16.9))
	kit_night("retail_podium")
	for u in kit_rhythm(0.4, corner - 0.4, [1.1, 1.15, -1.6]):
		kit_shopfront(u, _g + 0.23, _g + 3.56, 1.35, GRANICZNA_FRAME,
				GRANICZNA_SHOP_GLASS, GRANICZNA_BASE)
	kit_shade(0.32, corner - 0.32, _g + 4.92, 0.45, GRANICZNA_BASE)
	# The long passage wall has two groups of openings and paired narrow stair lights.
	var width := _graniczna_facade(frame, Vector2(39.3, 15.8), Vector2(12.5, 16.3))
	var rows := _graniczna_rows(16.65, 7)
	var cols := _spread(0.65, width * 0.40, 4)
	cols.append_array(_spread(width * 0.6, width - 0.65, 4))
	kit_panes(cols, rows, 1.62, 1.64, GRANICZNA_GLASS)
	for offset in [-0.47, 0.47]:
		kit_stair_strip(width * 0.5 + offset, _g + 16.45, _g + 39.7, 0.22,
				GRANICZNA_WALL.darkened(0.22), GRANICZNA_STAIR_GLASS, 3.22)
	width = _graniczna_facade(frame, Vector2(33.4, 21.3), Vector2(11.8, 18.7))
	var passage := _spread(0.55, width * 0.27, 2)
	passage.append_array(_spread(width * 0.47, width - 0.55, 4))
	kit_panes(passage, _graniczna_rows(6.5, 3), 1.68, 1.52, GRANICZNA_GLASS)
	for offset in [-0.46, 0.46]:
		kit_stair_strip(width * 0.35 + offset, _g + 6.27, _g + 15.32, 0.23,
				GRANICZNA_WALL.darkened(0.22), GRANICZNA_STAIR_GLASS, 3.02)


func _graniczna_park_crossbar(frame: Transform2D) -> void:
	var width := _graniczna_facade(frame, Vector2(30.3, 0.2), Vector2(31.4, 13.2))
	_graniczna_flats(width, [1.2, 1.0, 1.4, -0.7, 1.15, 1.35], _graniczna_rows(16.92, 7),
			[0, 3], [2])
	kit_stair_strip(width * 0.56, _g + 16.6, _g + 37.75, 0.22,
			GRANICZNA_WALL.darkened(0.22), GRANICZNA_STAIR_GLASS, 3.2)
	width = _graniczna_facade(frame, Vector2(4.3, 13.2), Vector2(4.3, 0.2))
	_graniczna_flats(width, [-0.38, 1.15, 1.3, 0.9, 1.2, 1.25, -0.4],
			_graniczna_rows(16.92, 7), [1, 3], [2])
	for ends: Array in [[Vector2(4.3, 0.2), Vector2(12.9, 0.2)],
			[Vector2(21.6, 0.2), Vector2(30.3, 0.2)]]:
		width = _graniczna_facade(frame, ends[0], ends[1])
		var rows := _graniczna_rows(16.92, 7)
		var cols := kit_rhythm(0.42, width - 0.42, [1.2, 1, 0.75])
		for y: float in rows:
			kit_loggia(cols[0], y - 0.43, 2.27, 0.92, Rail.SCREEN,
					GRANICZNA_BASE, GRANICZNA_WALL, GRANICZNA_GLASS)
		kit_panes(cols.slice(1), rows, 1.35, 1.66, GRANICZNA_GLASS)
	_graniczna_facade(frame, Vector2(13.8, 3.4), Vector2(20.7, 3.4))
	kit_panes([3.0, 3.9], _graniczna_rows(17.15, 7), 0.52, 1.48, GRANICZNA_GLASS)
	# Inward court face, read from the higher orbit.
	width = _graniczna_facade(frame, Vector2(22.8, 14.5), Vector2(11.8, 14.5))
	kit_panes([1.03, 2.65, width - 2.65, width - 1.03], _graniczna_rows(17.2, 7),
			0.9, 1.42, GRANICZNA_GLASS)
	for offset in [-0.45, 0.45]:
		kit_stair_strip(width * 0.5 + offset, _g + 16.8, _g + 39.9, 0.21,
				GRANICZNA_WALL.darkened(0.22), GRANICZNA_STAIR_GLASS, 3.2)
	for ends: Array in [[Vector2(27.6, 20.1), Vector2(22.8, 20.1)],
			[Vector2(11.8, 19.4), Vector2(6.9, 19.4)]]:
		width = _graniczna_facade(frame, ends[0], ends[1])
		_graniczna_flats(width, [1.15, 1], _graniczna_rows(31.8, 3))


func _graniczna_park_arms(frame: Transform2D) -> void:
	for tier: Array in [
		[Vector2(31.6, 12.5), Vector2(31.6, 22.94), [0.8, 1.0, 1.05, 1.25, -0.6, 0.9], 26.25, 1, [2]],
		[Vector2(32.85, 13.25), Vector2(32.85, 24.12), [0.8, 1.0, 1.05, 1.25, -0.6, 0.9], 20.02, 2, [1, 3]],
		[Vector2(29.5, 23.1), Vector2(29.5, 28.65), [1.12, 0.8, -0.55], 26.25, 1, [0]],
		[Vector2(30.1, 24.3), Vector2(30.1, 32.13), [1.15, 0.87, 1.18], 20.02, 2, [1]],
		[Vector2(3.2, 25.9), Vector2(3.2, 12.6), [1.02, 1.25, -0.63, 1.1, 1.2], 26.25, 1, [0]],
		[Vector2(1.5, 30.31), Vector2(1.5, 13.1), [1.15, 1.1, -0.58, 1.0, 1.2, 0.9], 20.02, 2, [1, 3]],
		[Vector2(30.1, 32.2), Vector2(22.1, 32.2), [1.15, 1, -0.65, 1], 20.02, 2, []],
		[Vector2(11.7, 30.4), Vector2(1.5, 30.4), [1.25, 1, 0.85], 20.02, 2, [0]],
		[Vector2(20.85, 34.65), Vector2(10.4, 34.65), [1.25, 1, 0.85], 16.95, 1, []],
		[Vector2(26.6, 34.55), Vector2(20.94, 34.55), [1.25, 0.9], 16.95, 1, []],
		[Vector2(10.45, 33.55), Vector2(1.0, 33.55), [1.15, 1, -0.65, 1], 16.95, 1, []],
	]:
		var width := _graniczna_facade(frame, tier[0], tier[1])
		_graniczna_flats(width, tier[2], _graniczna_rows(tier[3], tier[4]), tier[5])
	# Smaller regular windows on the two sheltered walls inside the U.
	for tier: Array in [
		[Vector2(11.4, 14.5), Vector2(11.4, 26.0), 26.2, 1],
		[Vector2(11.7, 14.5), Vector2(11.7, 30.4), 20.0, 2],
		[Vector2(22.0, 28.7), Vector2(22.0, 14.5), 26.2, 1],
		[Vector2(22.1, 32.2), Vector2(21.66, 14.5), 20.0, 2],
	]:
		var width := _graniczna_facade(frame, tier[0], tier[1])
		kit_panes(_spread(0.65, width - 0.65, 4), _graniczna_rows(tier[2], tier[3]),
				1.05, 1.38, GRANICZNA_GLASS)


func _graniczna_park_base(frame: Transform2D) -> void:
	var width := _graniczna_facade(frame, Vector2(0.2, 0.65), Vector2(31.1, 0.65))
	_graniczna_shops(width, [-0.7, 1, 1, 1, -1.45, 1, 1, -1.0], 18.1)
	# The rooms above the shop fascias follow households across the evening.
	kit_night("flats_warm")
	_graniczna_flats(width, [-0.52, 1.2, 1, 1.2, 1, -0.72, 1, 1.2, 1, 1.15, -0.6],
			_graniczna_rows(4.6, 4, 2.8))
	for face: Array in [
		[Vector2(33.45, 8.0), Vector2(33.45, 29.67), [1.25, 1, -0.65, 1.3, 1.15, 1], 4.65, 4],
		[Vector2(27.0, 34.9), Vector2(5.8, 34.9), [0.9, 1, -0.65, 1.25, 1, -0.55, 1, 1], 8.35, 2],
		[Vector2(27.0, 35.7), Vector2(5.8, 35.7), [-0.6, 1.15, 1, 1.25, 1, -0.6], 1.0, 2],
	]:
		width = _graniczna_facade(frame, face[0], face[1])
		_graniczna_flats(width, face[2], _graniczna_rows(face[3], face[4], 3.05))
	width = _graniczna_facade(frame, Vector2(0.2, 33.75), Vector2(0.2, 0.65))
	var yard := kit_rhythm(0.6, width - 0.6, [-0.7, 1.3, 1, 1, 1.25, -0.55, 1.1, 1, 1, 1.2])
	kit_panes(yard, _graniczna_rows(1.1, 5, 3.05), 1.76, 1.62, GRANICZNA_GLASS)
	width = _graniczna_facade(frame, Vector2(31.1, 0.65), Vector2(33.45, 8.0))
	kit_stair_strip(width - 1.05, _g + 4.75, _g + 15.75, 0.26,
			GRANICZNA_WALL.darkened(0.22), GRANICZNA_STAIR_GLASS, 2.75)
	kit_night("retail_podium")
	kit_shopfront(3.18, _g + 0.24, _g + 3.53, 1.31, GRANICZNA_FRAME,
			GRANICZNA_SHOP_GLASS, GRANICZNA_BASE)
	kit_shade(1.7, 4.65, _g + 4.69, 0.34, GRANICZNA_BASE)
	width = _graniczna_facade(frame, Vector2(41.0, -6.7), Vector2(41.0, 1.35))
	kit_gateway(width * 0.5, _g + 0.1, 2.78, 2.6, GRANICZNA_BASE, false)
	for ends: Array in [[Vector2(20.0, -8.7), Vector2(20.0, 0.65)],
			[Vector2(15.1, 0.65), Vector2(15.1, -8.7)]]:
		width = _graniczna_facade(frame, ends[0], ends[1])
		kit_ribbon(0.25, width - 0.25, _g + 6.44, 2.15, 1.65,
				GRANICZNA_FRAME, GRANICZNA_GLASS)


# --- Muranowska hotel (docs/landmarks/specs/ibis_stare_miasto.md) -----------------------------

const IBIS_MUR_ORIGIN := Vector2(-1757.3, -2211.7)
const IBIS_MUR_AXIS := Vector2(0.9904, -0.1385)
const IBIS_MUR_WALL := Color("#d6d0c2")
const IBIS_MUR_ACCENT := Color("#b49d87")
const IBIS_MUR_FRAME := Color("#595c5d")
const IBIS_MUR_GLASS := Color("#63727d")
const IBIS_MUR_ROOF := Color("#44474e")
const IBIS_MUR_PLANT := Color("#a9aaab")
const IBIS_MUR_PANEL := Color("#a94e50")
const IBIS_MUR_LETTERS := Color("#f3d9aa")
const IBIS_MUR_SOUTH_BAYS := [1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65,
	1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.55, 1, -1.25]
const IBIS_MUR_EAST_BAYS := [1, -0.8, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65]
const IBIS_MUR_WEST_BAYS := [1, 1, -0.6, 1, 1, -0.6, 1, 1, -0.6, 1, 1, -0.6, 1, 1]


func _find_ibis_stare_miasto() -> void:
	# The named hotel envelope rides in the sector index as well as the whole map.
	for landmark: Dictionary in data.get("landmarks", []):
		if not str(landmark["name"]).begins_with("Ibis "):
			continue
		var ring := _pts(landmark["p"])
		if Geometry2D.is_point_in_polygon(Vector2(-1718, -2227), ring):
			_add_site("ibis_stare_miasto", [ring])
			return


## Three guest wings rise around the service deck and overhang the street-level shell.
func _build_ibis_stare_miasto(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(IBIS_MUR_ORIGIN, IBIS_MUR_ORIGIN + IBIS_MUR_AXIS)
	var base := kit_ccw(_lpoly([[0.0, -5.5], [2.2, -2.7], [64.8, -2.7], [65.4, -3.7],
		[53.4, -31.05], [49.8, -28.4], [48.5, -31.1], [36.05, -31.1], [36.05, -27.5],
		[30.4, -27.5], [30.4, -31.1], [0.0, -31.2]]))
	var court := kit_ccw(_lpoly([[13.8, -14.2], [47.4, -14.2], [39.2, -31.1], [36.05, -31.1],
		[36.05, -27.5], [30.4, -27.5], [30.4, -31.1], [13.7, -31.1]]))
	var body := _lpoly([[0.0, 0.0], [13.7, 0.0], [65.7, 0.0], [67.9, -0.25],
		[68.65, -1.25], [68.3, -2.3], [55.6, -31.1], [49.8, -28.4], [48.5, -31.1],
		[39.2, -31.1], [47.4, -14.2], [13.8, -14.2], [13.7, -31.1], [0.0, -31.2], [0.0, -6.5]])
	var upper := _lpoly([[0.0, 0.0], [13.7, 0.0], [13.7, -3.9], [63.3, -3.9], [64.5, -4.2],
		[65.0, -5.3], [54.4, -29.3], [49.2, -26.9], [47.8, -29.9], [40.2, -29.9],
		[48.1, -13.65], [13.2, -13.65], [13.1, -30.55], [0.0, -31.2], [0.0, -6.5]])
	var base_top := _g + 5.4
	var eaves := _g + 21.4
	var deck := _g + 24.6
	_prism(base, _g - 1.2, base_top, IBIS_MUR_ACCENT, Color.TRANSPARENT)
	_cap(court, base_top, Color("#53565e"))
	# The small rear service cover sits one metre below the larger court deck.
	_lbox(33.225, -29.3, 2.84, 1.83, _g + 3.8, _g + 4.3, IBIS_MUR_ACCENT, M_STONE, IBIS_MUR_ROOF)
	_soffit(body, base_top, IBIS_MUR_WALL.darkened(0.18))
	_collide(base)
	# The warm western end is flush through the upper floor. Its two faces meet at the street corner.
	for ring: PackedVector2Array in [body, upper]:
		var lower := base_top if ring == body else eaves
		var higher := eaves if ring == body else deck
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var wall := IBIS_MUR_ACCENT if i == 0 or i == ring.size() - 1 else IBIS_MUR_WALL
			_wall(a, b, lower, higher, _out(ring, a, b), wall)
	_cap(kit_ccw(body), eaves, IBIS_MUR_ROOF.lightened(0.08))
	_cap(kit_ccw(upper), deck, IBIS_MUR_ROOF)
	var rim := _ring_out(upper, -0.32)
	_prism(upper, deck, deck + 0.5, IBIS_MUR_WALL, Color.TRANSPARENT)
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		_wall(a, b, deck, deck + 0.5, -_out(rim, a, b), IBIS_MUR_WALL.darkened(0.12))
	_strip(rim, upper, deck + 0.5, IBIS_MUR_WALL)
	# Plant banks run with the west and street wings. The east banks turn with the wing.
	_lbox(2.7, -16.0, 0.95, 12.7, deck, deck + 0.85, IBIS_MUR_PLANT)
	_lbox(9.5, -23.9, 1.65, 4.2, deck, deck + 1.25, IBIS_MUR_PLANT)
	_lbox(8.6, -8.3, 2.6, 3.1, deck, deck + 2.3, IBIS_MUR_PLANT)
	_lbox(22.1, -9.1, 5.1, 1.6, deck, deck + 1.05, IBIS_MUR_PLANT)
	_lbox(39.8, -7.2, 10.0, 1.15, deck, deck + 0.9, IBIS_MUR_PLANT)
	_lbox(43.0, -11.05, 5.5, 1.4, deck, deck + 1.75, IBIS_MUR_PLANT)
	kit_front(_w(54.4, -29.3), _w(65.0, -5.3))
	_lbox(13.5, 2.2, 10.0, 0.75, deck, deck + 0.95, IBIS_MUR_PLANT)
	_lbox(12.2, 5.5, 6.8, 1.35, deck, deck + 1.6, IBIS_MUR_PLANT)
	_ibis_mur_guest_fronts(body, upper)
	_ibis_mur_arcades(body, base_top)


## Guest pairs wrap the street corner. The open court has simpler glazing on all three sides.
func _ibis_mur_guest_fronts(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	var rows := [_g + 6.55, _g + 9.75, _g + 12.95, _g + 16.15, _g + 19.35]
	var top_row := [_g + 22.12]
	kit_front_out(body[0], body[1], _out(body, body[0], body[1]))
	kit_night("hotel_grid", 24.6)
	kit_flat(0.0)  # Profile: hotel_grid. Each guest room has its own light.
	var slots := kit_rhythm(0.9, 12.8, [1, 1, 1, 1])
	kit_casements(slots, rows.slice(0, 3), 1.82, 0.53, IBIS_MUR_FRAME, IBIS_MUR_GLASS, Bars.MULLION)
	kit_casements(slots, [_g + 16.15, _g + 19.35, _g + 21.87], 1.12, 0.55,
			IBIS_MUR_FRAME, IBIS_MUR_GLASS, Bars.MULLION)
	_ibis_mur_sign(6.85, _g + 23.37, 0.96, 4.9, "HOTEL ZURAW")
	for face: Array in [[body, 1, IBIS_MUR_SOUTH_BAYS, rows], [upper, 2, IBIS_MUR_SOUTH_BAYS, top_row],
			[body, 5, IBIS_MUR_EAST_BAYS, rows], [upper, 5, IBIS_MUR_EAST_BAYS, top_row]]:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid", 24.6)
		kit_casements(kit_rhythm(0.65, width - 0.7, face[2]), face[3], 1.22, 0.53,
				IBIS_MUR_FRAME, IBIS_MUR_GLASS, Bars.NONE, false)
		var head := 21.4 if ring == body else 24.6
		kit_shade(0.2, width - 0.2, _g + head - 0.16, 0.16, IBIS_MUR_WALL)
		if ring == body and i == 5:
			_ibis_mur_sign(2.65, _g + 17.74, 0.91, 2.35, "ZURAW")
	var west := kit_front_out(body[13], body[0], _out(body, body[13], body[14]))
	kit_night("hotel_grid", 24.6)
	kit_casements(kit_rhythm(0.9, west - 0.6, IBIS_MUR_WEST_BAYS + [-3.4]), rows + top_row,
			1.22, 0.54, IBIS_MUR_FRAME, IBIS_MUR_GLASS, Bars.NONE, false)
	kit_casements(kit_rhythm(0.9, west - 5.6, IBIS_MUR_WEST_BAYS), [_g + 3.1],
			0.85, 0.50, IBIS_MUR_FRAME, IBIS_MUR_GLASS, Bars.NONE, false)
	kit_shade(0.3, west - 0.3, _g + 24.38, 0.18, IBIS_MUR_WALL)
	_ibis_mur_sign(west - 3.32, _g + 16.2, 0.85, 2.25, "ZURAW")
	for i in [9, 10, 11]:
		var a := body[i]
		var b := body[i + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("hotel_grid", 21.4)
		var pairs := []
		for _pair in (6 if i == 10 else 2):
			pairs.append_array([1, 1, -0.72])
		kit_panes(kit_rhythm(1.1, width - 0.75, pairs), rows, 1.0, 1.16, IBIS_MUR_GLASS)


func _ibis_mur_sign(u: float, y: float, height: float, half_width: float, text: String) -> void:
	_kquad(u - half_width, u + half_width, y - 0.20, y + height + 0.20, 0.03, IBIS_MUR_PANEL)
	kit_face(0.035)
	kit_letters(text, u, y, height, IBIS_MUR_LETTERS, M_LAMP)
	kit_face(0.0)


## Stone piers stand at the soffit's edge. The shopfronts and reception sit behind them.
func _ibis_mur_arcades(body: PackedVector2Array, base_top: float) -> void:
	kit_front(IBIS_MUR_ORIGIN, IBIS_MUR_ORIGIN + IBIS_MUR_AXIS)
	var south_glass := [_w(2.2, -2.7), _w(64.8, -2.7)]
	var east_glass := [_w(65.4, -3.7), _w(53.4, -31.05)]
	for face: Array in [[0, 2, 12, south_glass], [5, 6, 5, east_glass]]:
		var a: Vector2 = body[face[0]]
		var b: Vector2 = body[face[1]]
		var out := _out(body, a, b) if face[0] == 5 else _out(body, body[0], body[1])
		var width := kit_front_out(a, b, out)
		var count: int = face[2]
		for u: float in _spread(0.68, width - 0.78, count + 1):
			var pier := _rect(u, -0.60, 0.36, 0.46)
			_prism(pier, _g - 1.2, base_top, IBIS_MUR_ACCENT, Color.TRANSPARENT)
			_collide(pier)
		var glass: Array = face[3]
		width = kit_front_out(glass[0], glass[1], out)
		kit_night("retail_podium", 5.4)
		kit_arcade(0.25, width - 0.25, _g + 0.07, base_top - 0.12, count,
				IBIS_MUR_ACCENT, IBIS_MUR_FRAME, IBIS_MUR_GLASS.darkened(0.19), false, false)
		if face[0] == 0:
			var bay := (width - 1.3) / count
			var door := 0.65 + bay * 3.5
			kit_lobby(door - 1.40, door + 1.40, 3.65, Color("#a79273"))
			kit_face(0.17)
			kit_lesenes(door - 1.38, door + 1.38, _g + 0.10, _g + 3.68, 3, IBIS_MUR_FRAME, 0.09)
			kit_letters("HOTEL", door, _g + 3.87, 0.58, IBIS_MUR_LETTERS, M_LAMP)
			kit_face(0.0)
			for k in 3:
				var centre := 0.65 + bay * (k + 0.5)
				_kquad(centre - 1.63, centre + 1.63, _g + 3.12, _g + 3.62, 0.12, IBIS_MUR_PANEL)


# --- Grand hotel (docs/landmarks/specs/mercure_grand.md) ----------------------------------------

const MERCURE_GRAND_ORIGIN := Vector2(-388.2, 681.0)
const MERCURE_GRAND_AXIS := Vector2(0.955, -0.296)
const MERCURE_GRAND_WALL := Color("#d7d2c8")
const MERCURE_GRAND_BASE := Color("#8c8277")
const MERCURE_GRAND_FRAME := Color("#474a4a")
const MERCURE_GRAND_GLASS := Color("#71818a")
const MERCURE_GRAND_SIGN := Color("#de5980")
const MERCURE_GRAND_MAIN_BAYS := [-0.48, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.48]
const MERCURE_GRAND_NORTH_BAYS := [-0.7, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.7]
const MERCURE_GRAND_SOUTH_BAYS := [-0.45, 1, 0.70, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45]
const MERCURE_GRAND_WING_ROOF := Color("#aaa9a5")
const MERCURE_GRAND_COURT_ROOF := Color("#6c6965")
const MERCURE_GRAND_HIGH_ROOF := Color("#525258")
const MERCURE_GRAND_PLANT := Color("#c0c1bd")
const MERCURE_GRAND_WING_TOP := 27.2
const MERCURE_GRAND_CROWN_FOOT := 42.0
const MERCURE_GRAND_CROWN_TOP := 46.5


## The street slab and two low arms share the plinth around the service hall.
func _build_mercure_grand(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(MERCURE_GRAND_ORIGIN, MERCURE_GRAND_ORIGIN + MERCURE_GRAND_AXIS * 55.8)
	var base := _lpoly([[0.0, 0.0], [55.7, 0.0], [55.7, 15.0], [49.8, 15.0],
			[49.8, 40.0], [55.7, 40.0], [55.7, 55.0], [0.0, 55.0],
			[0.0, 51.6], [-1.1, 51.6], [-1.1, 32.5], [-2.8, 32.5],
			[-2.8, 22.5], [-1.1, 22.5], [-1.1, 3.5], [0.0, 3.5]])
	var wings := _lpoly([[0.0, 0.0], [55.7, 0.0], [55.7, 15.0], [15.0, 15.0],
			[15.0, 40.0], [55.7, 40.0], [55.7, 55.0], [0.0, 55.0],
			[0.0, 51.6], [-1.1, 51.6], [-1.1, 3.5], [0.0, 3.5]])
	var hall_top := _g + 5.6
	var wing_top := _g + MERCURE_GRAND_WING_TOP
	var crown_foot := _g + MERCURE_GRAND_CROWN_FOOT
	var crown_top := _g + MERCURE_GRAND_CROWN_TOP
	_prism(base, _g - 1.0, hall_top, MERCURE_GRAND_BASE, Color.TRANSPARENT)
	_cap(_lrect(Rect2(15.0, 15.0, 34.8, 25.0)), hall_top, MERCURE_GRAND_COURT_ROOF)
	_cap(_lrect(Rect2(-2.8, 22.5, 1.7, 10.0)), hall_top, MERCURE_GRAND_COURT_ROOF)
	_prism(wings, hall_top, wing_top, MERCURE_GRAND_WALL, MERCURE_GRAND_WING_ROOF)
	var shaft := _lrect(Rect2(0.2, 1.3, 14.6, 52.4))
	var crown_bend := _lrect(Rect2(0.18, 1.27, 14.64, 52.46))
	var crown_eave := _lrect(Rect2(-0.68, 0.52, 16.36, 53.96))
	var crown := Color("#343b43")
	_prism(shaft, wing_top, crown_foot, MERCURE_GRAND_WALL, Color.TRANSPARENT)
	# Use the shared curtain-glass material directly on the signed slopes so the mullions
	# follow the flare up to the eaves.
	_mode = M_GLASS
	_frustum(shaft, crown_foot, crown_bend, crown_foot + 2.4, crown)
	_frustum(crown_bend, crown_foot + 2.4, crown_eave, crown_top, crown)
	_mode = M_STONE
	_cap(crown_eave, crown_top, MERCURE_GRAND_HIGH_ROOF)
	_mercure_grand_roof(hall_top, wing_top, crown_top)
	_collide(base)
	_mercure_grand_facades(base, wings, shaft)


## Plant is grouped into its visible roof volumes, with an open screen on the tall slab.
func _mercure_grand_roof(hall_top: float, wing_top: float, crown_top: float) -> void:
	_lbox(38.0, 27.5, 8.0, 9.0, hall_top, hall_top + 0.65,
			MERCURE_GRAND_COURT_ROOF, M_STONE, MERCURE_GRAND_COURT_ROOF.lightened(0.12))
	_lbox(24.4, 28.0, 1.15, 2.7, hall_top, hall_top + 0.70, MERCURE_GRAND_PLANT)
	var screen := _lrect(Rect2(2.85, 24.05, 9.2, 22.9))
	_ring_slab(screen, crown_top, crown_top + 2.45, 0.55, MERCURE_GRAND_PLANT)
	_parapet(screen, crown_top, 2.45, MERCURE_GRAND_PLANT)
	_lbox(7.45, 28.0, 3.4, 2.8, crown_top, crown_top + 1.35, MERCURE_GRAND_PLANT)
	_lbox(7.45, 35.3, 3.5, 2.1, crown_top, crown_top + 1.1, MERCURE_GRAND_PLANT)
	_lbox(7.45, 42.5, 3.7, 3.3, crown_top, crown_top + 1.65, MERCURE_GRAND_PLANT)
	var vent := _circle(_w(5.8, 7.4), 1.85, 10)
	_prism(vent, crown_top, crown_top + 3.3, MERCURE_GRAND_PLANT, MERCURE_GRAND_HIGH_ROOF)
	_lbox(26.5, 6.0, 7.1, 1.4, wing_top, wing_top + 0.9, MERCURE_GRAND_PLANT)
	_lbox(40.0, 6.0, 4.0, 2.5, wing_top, wing_top + 1.1, MERCURE_GRAND_PLANT)
	_lbox(49.0, 6.5, 4.0, 3.2, wing_top, wing_top + 1.9, MERCURE_GRAND_PLANT)
	_lbox(24.0, 47.0, 3.0, 2.2, wing_top, wing_top + 1.1, MERCURE_GRAND_PLANT)
	_lbox(37.0, 46.5, 8.0, 1.5, wing_top, wing_top + 1.25, MERCURE_GRAND_PLANT)
	_lbox(51.0, 45.8, 2.9, 2.6, wing_top, wing_top + 2.1, MERCURE_GRAND_PLANT)


## Guest rows and the entry on the west block, with plainer court glazing.
func _mercure_grand_facades(base: PackedVector2Array, wings: PackedVector2Array,
		shaft: PackedVector2Array) -> void:
	var lower_rows := [_g + 6.85, _g + 10.18, _g + 13.55, _g + 16.96, _g + 20.42, _g + 23.89]
	var upper_rows := [_g + 28.85, _g + 32.23, _g + 35.67, _g + 39.08]
	var krucza := MERCURE_GRAND_MAIN_BAYS
	var wing_fronts := {0: MERCURE_GRAND_NORTH_BAYS, 6: MERCURE_GRAND_SOUTH_BAYS, 9: krucza}
	for edge: int in wing_fronts:
		var a := wings[edge]
		var b := wings[(edge + 1) % wings.size()]
		var width := kit_front_out(a, b, _out(wings, a, b))
		var cols := kit_rhythm(0.25, width - 0.25, wing_fronts[edge])
		kit_flat(width / float(cols.size()))
		kit_night("hotel_grid")
		if edge == 6:
			var stair := cols[1]
			cols.remove_at(1)
			kit_stair_strip(stair, _g + 6.09, _g + 26.45, 0.47,
					MERCURE_GRAND_FRAME, MERCURE_GRAND_GLASS, 3.4)
		if edge == 9:
			kit_joints(0.3, width - 0.3, _g + 5.67, _g + 26.35, width, 3.45,
					MERCURE_GRAND_WALL.lightened(0.16))
			kit_casements(cols, lower_rows.slice(0, 1), 1.68, 0.68, MERCURE_GRAND_FRAME,
					MERCURE_GRAND_GLASS, Bars.NONE, true)
			kit_casements(cols, lower_rows.slice(1), 1.68, 0.68, MERCURE_GRAND_FRAME,
					MERCURE_GRAND_GLASS, Bars.NONE, false)
		else:
			kit_casements(cols, lower_rows, 1.68, 0.68, MERCURE_GRAND_FRAME,
					MERCURE_GRAND_GLASS, Bars.NONE, false)
		kit_shade(0.25, width - 0.25, _g + MERCURE_GRAND_WING_TOP - 0.1, 0.38, MERCURE_GRAND_WALL)
		if edge != 9:
			kit_night("industrial")
			for u: float in cols:
				kit_shopfront(u, _g + 0.55, _g + 4.46, 0.86, MERCURE_GRAND_WALL,
						MERCURE_GRAND_GLASS.darkened(0.22), MERCURE_GRAND_BASE)

	for edge: int in [1, 2, 3, 4, 5]:
		var a := wings[edge]
		var b := wings[edge + 1]
		var width := kit_front_out(a, b, _out(wings, a, b))
		kit_night("hotel_grid")
		var cols := _spread(1.0, width - 1.0, roundi(width / 3.3))
		if edge in [1, 5]:
			cols = kit_rhythm(0.1, width - 0.1, [-1.0, 1, 1, 1, -1.0])
		kit_panes(cols, lower_rows, 1.36, 1.68, MERCURE_GRAND_GLASS)
		if edge in [1, 5]:
			kit_arcade(0.95, width - 0.95, _g + 0.1, _g + 4.8, 3,
					MERCURE_GRAND_WALL, MERCURE_GRAND_BASE, MERCURE_GRAND_GLASS)

	for edge in shaft.size():
		var a := shaft[edge]
		var b := shaft[(edge + 1) % shaft.size()]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_night("hotel_grid")
		if edge == 1:
			kit_panes(_spread(1.0, width - 1.0, 14), upper_rows, 1.4, 1.62, MERCURE_GRAND_GLASS)
		else:
			var cols := kit_rhythm(0.25, width - 0.25, krucza if edge == 3 else [-0.65, 1, 1, 1, -0.65])
			kit_flat(width / float(cols.size()))
			kit_casements(cols, upper_rows, 1.62, 0.73, MERCURE_GRAND_FRAME,
					MERCURE_GRAND_GLASS, Bars.NONE, false)
			kit_face(0.04)
			kit_letters("MERIDIAN GRAND" if edge == 3 else "GRAND", width * 0.5,
					_g + 40.94, 0.92 if edge == 3 else 0.83, MERCURE_GRAND_SIGN, M_LAMP)
			kit_face(0.0)
		kit_shade(0.15, width - 0.15, _g + MERCURE_GRAND_CROWN_FOOT - 0.06, 0.18, MERCURE_GRAND_WALL)

	var service_width := kit_front_out(base[3], base[4], _out(base, base[3], base[4]))
	kit_night("hotel_grid")
	kit_ribbon(2.2, service_width - 2.2, _g + 1.25, 2.8, 2.15, MERCURE_GRAND_FRAME, MERCURE_GRAND_GLASS)
	_mercure_grand_entry(base)


## Tall ground bays flank the shallow stone vestibule and its ribbed canopy.
func _mercure_grand_entry(base: PackedVector2Array) -> void:
	for edge: int in [9, 13]:
		var a := base[edge]
		var b := base[edge + 1]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_arcade(0.22, width - 0.22, _g + 0.12, _g + 5.2, 5,
				MERCURE_GRAND_BASE.lightened(0.23), MERCURE_GRAND_BASE, MERCURE_GRAND_GLASS, false, false)
	var width := kit_front_out(base[11], base[12], _out(base, base[11], base[12]))
	var mid := width * 0.5
	kit_lobby(1.12, width - 1.12, 4.19, Color("#ac8569"))
	kit_face(0.23)
	for pier: float in [0.77, width - 0.77]:
		kit_wall(pier - 0.35, pier + 0.35, _g + 0.13, _g + 4.49, MERCURE_GRAND_WALL)
	kit_face(0.0)
	kit_canopy(mid, _g + 4.5, 4.98, 4.30, MERCURE_GRAND_FRAME, MERCURE_GRAND_BASE)
	for rib: float in _spread(0.34, width - 0.34, 11):
		kit_ledge(rib - 0.075, rib + 0.075, _g + 4.64, 0.12, MERCURE_GRAND_PLANT, 4.23)


# --- Central hotel (docs/landmarks/specs/mercure_centrum.md) -------------------------------------

const MERCURE_CENTRUM_ORIGIN := Vector2(-1593.0, 371.7)
const MERCURE_CENTRUM_AXIS := Vector2(0.943, -0.332)
const MERCURE_CENTRUM_WALL := Color("#d6cfc2")
const MERCURE_CENTRUM_FOLD := Color("#4b606c")
const MERCURE_CENTRUM_BASE := Color("#535f61")
const MERCURE_CENTRUM_FRAME := Color("#30373d")
const MERCURE_CENTRUM_GLASS := Color("#607783")
const MERCURE_CENTRUM_SIGN := Color("#eb5280")
const MERCURE_CENTRUM_WEST_BAYS := [-0.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45]
const MERCURE_CENTRUM_EAST_BAYS := [-0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.5]
const MERCURE_CENTRUM_END_BAYS := [-0.6, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]
const MERCURE_CENTRUM_ROOF := Color("#81786e")
const MERCURE_CENTRUM_BACK_ROOF := Color("#45494a")
const MERCURE_CENTRUM_PLANT := Color("#c1c0b7")
const MERCURE_CENTRUM_BASE_TOP := 7.8
const MERCURE_CENTRUM_WING_TOP := 25.7
const MERCURE_CENTRUM_STEP_TOP := 29.1


## The upper U overhangs a recessed street base. Its two square tabs face the rear court.
func _build_mercure_centrum(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(MERCURE_CENTRUM_ORIGIN, MERCURE_CENTRUM_ORIGIN + MERCURE_CENTRUM_AXIS * 101.6)
	var base := _lpoly([[0.6, -3.5], [93.6, -3.5], [94.5, -4.5], [94.5, -32.4],
			[81.6, -32.4], [81.6, -14.9], [12.6, -14.9], [12.6, -32.7],
			[-0.4, -32.7], [-0.4, -4.5]])
	var upper := _lpoly([[0.1, 0.1], [32.9, 0.1], [32.9, -2.6], [61.3, -2.6],
			[61.3, 0.1], [94.5, 0.1], [94.5, -3.5], [97.9, -3.5], [97.9, -32.4],
			[92.4, -32.4], [92.4, -36.2], [84.7, -36.2], [84.7, -32.4], [81.6, -32.4],
			[81.6, -15.0], [54.0, -15.0], [54.0, -17.3], [39.2, -17.3], [39.2, -15.0],
			[12.6, -15.0], [12.6, -32.7], [8.4, -32.7], [8.4, -36.1], [0.9, -36.1],
			[0.9, -32.7], [-3.7, -32.7], [-3.7, -3.6], [0.1, -3.6]])
	var rear := _lpoly([[12.8, -14.8], [81.4, -14.8], [81.4, -20.2], [72.6, -20.2],
			[72.6, -32.2], [21.7, -32.2], [21.7, -20.2], [12.8, -20.2]])
	var base_top := _g + MERCURE_CENTRUM_BASE_TOP
	var wing_top := _g + MERCURE_CENTRUM_WING_TOP
	var rear_top := _g + 9.8
	_prism(base, _g - 1.0, base_top, MERCURE_CENTRUM_BASE, Color.TRANSPARENT)
	_prism(upper, base_top, wing_top, MERCURE_CENTRUM_WALL, MERCURE_CENTRUM_ROOF)
	_soffit(upper, base_top, MERCURE_CENTRUM_BASE)
	_prism(rear, _g - 1.0, rear_top, MERCURE_CENTRUM_WALL, MERCURE_CENTRUM_BACK_ROOF)
	_mercure_centrum_plant(wing_top, rear_top)
	_mercure_centrum_centre(base_top, wing_top, rear_top)
	_collide(base)
	_collide(rear)
	_mercure_centrum_facades(base, upper, rear)


## The two folded glass fields rise to different roof steps.
func _mercure_centrum_centre(base_top: float, wing_top: float, rear_top: float) -> void:
	var folds: Array = [[34.8, -4.2], [34.8, 0.1]]
	for bay in 6:
		var start := 36.1 + bay * 3.6
		folds.append_array([[start, -1.0], [start + 1.8, 1.0]])
	folds.append_array([[57.7, -1.0], [59.3, 0.1], [59.3, -4.2]])
	var street_folds := _lpoly(folds)
	_prism(street_folds, base_top, _g + 26.6, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_BACK_ROOF)

	var rear_folds := _lpoly([[42.1, -16.9], [51.1, -16.9], [51.1, -17.6], [48.9, -19.1],
			[46.6, -17.45], [44.3, -19.1], [42.1, -17.6]])
	_prism(rear_folds, rear_top, _g + 27.0, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_BACK_ROOF)
	_lbox(46.7, -10.65, 18.4, 4.4, wing_top, _g + 27.9,
			MERCURE_CENTRUM_WALL, M_STONE, MERCURE_CENTRUM_ROOF)
	var step := _lrect(Rect2(39.2, -17.3, 14.8, 11.0))
	_prism(step, wing_top, _g + MERCURE_CENTRUM_STEP_TOP, MERCURE_CENTRUM_WALL, MERCURE_CENTRUM_BACK_ROOF)
	var screen_y := _g + MERCURE_CENTRUM_STEP_TOP
	var screen := _lrect(Rect2(40.15, -14.65, 12.9, 6.1))
	_ring_slab(screen, screen_y, screen_y + 3.5, 0.55, MERCURE_CENTRUM_PLANT)
	_parapet(screen, screen_y, 3.5, MERCURE_CENTRUM_PLANT)
	_mercure_centrum_fold_glass(street_folds, rear_folds, step)


## Major roof units, deck lights and the small roof over the rear access pavilion.
func _mercure_centrum_plant(wing_top: float, rear_top: float) -> void:
	_lbox(2.0, -13.0, 2.25, 3.6, wing_top, wing_top + 1.45, MERCURE_CENTRUM_PLANT)
	_lbox(10.0, -10.0, 2.3, 3.4, wing_top, wing_top + 1.7, MERCURE_CENTRUM_PLANT)
	_lbox(18.0, -8.0, 2.8, 1.9, wing_top, wing_top + 1.05, MERCURE_CENTRUM_BASE)
	_lbox(83.8, -13.0, 2.5, 3.2, wing_top, wing_top + 1.45, MERCURE_CENTRUM_PLANT)
	_lbox(89.4, -17.3, 1.4, 2.7, wing_top, wing_top + 1.2, MERCURE_CENTRUM_PLANT)
	_lbox(74.0, -8.0, 2.8, 2.1, wing_top, wing_top + 1.05, MERCURE_CENTRUM_BASE)
	_lbox(47.0, -30.5, 2.85, 3.15, _g - 1.0, rear_top + 1.5,
			MERCURE_CENTRUM_WALL, M_STONE, MERCURE_CENTRUM_PLANT)
	for u: float in [23.6, 29.3, 35.3, 57.6, 63.6, 69.4]:
		_lbox(u, -22.3, 0.64, 0.62, rear_top, rear_top + 0.26,
				MERCURE_CENTRUM_PLANT, M_STONE, MERCURE_CENTRUM_FOLD)


## The pale pier faces carry square panes above and below their three-storey glazing stacks.
func _mercure_centrum_facades(base: PackedVector2Array, upper: PackedVector2Array,
		rear: PackedVector2Array) -> void:
	var front_bays := {
		0: MERCURE_CENTRUM_WEST_BAYS, 4: MERCURE_CENTRUM_EAST_BAYS,
		7: MERCURE_CENTRUM_END_BAYS, 25: MERCURE_CENTRUM_END_BAYS,
	}
	for edge: int in front_bays:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		var cols := kit_rhythm(0.2, width - 0.2, front_bays[edge])
		kit_flat(width / float(cols.size()))
		kit_night("hotel_grid")
		kit_casements(cols, [_g + 9.85, _g + 22.76], 1.47, 0.70, MERCURE_CENTRUM_FRAME,
				MERCURE_CENTRUM_GLASS, Bars.NONE, false)
		for u: float in cols:
			kit_curtain(u - 0.69, u + 0.69, _g + 12.10, _g + 21.72, 1.4, 3.2,
					MERCURE_CENTRUM_GLASS, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_FRAME)
		kit_shade(0.18, width - 0.18, _g + 25.56, 0.27, MERCURE_CENTRUM_WALL)

	# The inner wings look into the court. The short returns remain mostly blind.
	for edge: int in [13, 14, 18, 19]:
		var a := upper[edge]
		var b := upper[edge + 1]
		var width := kit_front_out(a, b, _out(upper, a, b))
		var cols := _spread(0.8, width - 0.8, maxi(1, roundi(width / 3.0)))
		kit_night("hotel_grid")
		kit_panes(cols, [_g + 9.85, _g + 22.76], 1.32, 1.47, MERCURE_CENTRUM_GLASS)
		kit_panes(cols, [_g + 12.35, _g + 15.53, _g + 18.71], 1.28, 2.85, MERCURE_CENTRUM_GLASS)

	var rear_width := kit_front_out(rear[4], rear[5], _out(rear, rear[4], rear[5]))
	kit_ribbon(1.75, rear_width - 1.75, _g + 3.6, 4.25, 2.4,
			MERCURE_CENTRUM_FRAME, MERCURE_CENTRUM_GLASS.darkened(0.32))

	_mercure_centrum_entry(base)
	var blade_width := kit_front_out(upper[27], upper[0], _out(upper, upper[27], upper[0]))
	kit_lesenes(blade_width * 0.50, blade_width * 0.50, _g + 8.69, _g + 25.45, 1,
			MERCURE_CENTRUM_FOLD, 1.28)
	kit_face(0.04)
	var name := "MERIDIAN"
	for i in name.length():
		kit_letters(name.substr(i, 1), blade_width * 0.5, _g + 23.45 - float(i) * 1.94,
				1.13, MERCURE_CENTRUM_SIGN, M_LAMP)


## Deep glass under the soffit, with small up-down lights on the stone arcade piers.
func _mercure_centrum_entry(base: PackedVector2Array) -> void:
	var width := kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	var warm := Color("#e4bb83")
	var pier := MERCURE_CENTRUM_WALL
	for group: Vector3 in [Vector3(0.35, 35.2, 6), Vector3(57.0, width - 0.35, 6)]:
		kit_arcade(group.x, group.y, _g + 0.17, _g + 7.55, int(group.z), pier,
				MERCURE_CENTRUM_BASE, MERCURE_CENTRUM_GLASS, false, false)
		var period := (group.y - group.x - 0.8) / group.z
		for i in range(1, int(group.z) + 1):
			var u := group.x + i * period + 0.4
			# Keep the lamp clear of the small entrance's canopy.
			var low := 5.89 if absf(u - 73.2) < 2.85 else 4.65
			kit_edge_line(Vector2(u, _g + low), Vector2(u, _g + 6.4), warm, 0.17)
	kit_arcade(35.65, 56.55, _g + 0.17, _g + 7.55, 4, pier,
			MERCURE_CENTRUM_BASE, MERCURE_CENTRUM_GLASS, false, false)
	kit_lobby(41.65, 45.56, 5.12, Color("#ae876a"))
	kit_lobby(46.61, 50.59, 5.12, Color("#ae876a"))
	kit_face(0.10)
	kit_canopy(46.1, _g + 5.64, 4.72, 5.16, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_BASE)
	kit_canopy(73.2, _g + 5.64, 2.7, 4.56, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_BASE)
	for edge: int in [2, 8]:
		var a := base[edge]
		var b := base[edge + 1]
		var side := kit_front_out(a, b, _out(base, a, b))
		kit_arcade(0.3, side - 0.3, _g + 0.17, _g + 7.55, 4, pier,
				MERCURE_CENTRUM_BASE, MERCURE_CENTRUM_GLASS, false, false)


## Dress the faces of the signed chevrons while their existing roof and side volumes stay in place.
func _mercure_centrum_fold_glass(south: PackedVector2Array, north: PackedVector2Array,
		step: PackedVector2Array) -> void:
	for field: Array in [[south, 1, south.size() - 2, _g + 8.24, _g + 25.96],
			[north, 2, north.size() - 1, _g + 10.15, _g + 26.61]]:
		var ring: PackedVector2Array = field[0]
		for edge in range(int(field[1]), int(field[2])):
			var a := ring[edge]
			var b := ring[edge + 1]
			var width := kit_front_out(a, b, _out(ring, a, b))
			if width < 1.26:
				continue
			kit_night("hotel_grid")
			kit_curtain(0.12, width - 0.12, field[3], field[4], width, 3.46,
					MERCURE_CENTRUM_GLASS, MERCURE_CENTRUM_FOLD, MERCURE_CENTRUM_FRAME)
	var width := kit_front_out(step[2], step[3], _out(step, step[2], step[3]))
	kit_letters("MERIDIAN CENTRAL", width * 0.5, _g + 28.04, 0.88, MERCURE_CENTRUM_SIGN, M_LAMP)


# --- Mysia 2 (docs/landmarks/specs/pge_hq.md) ---------------------------------------------------

const PGE_HQ_WALL := Color("#c2bcb0")
const PGE_HQ_PLINTH := Color("#8c8982")
const PGE_HQ_FRAME := Color("#393e40")
const PGE_HQ_GLASS := Color("#657581")
const PGE_HQ_ROOF := Color("#555860")
const PGE_HQ_LIGHT := Color("#465c66")
const PGE_HQ_MONITOR := Color("#617884")
const PGE_HQ_CORNICE := 25.8
const PGE_HQ_COURT := 15.8
const PGE_HQ_ORIGIN := Vector2(-343.7, 315.3)
const PGE_HQ_AXIS := Vector2(0.95123, -0.30855)
# The south and east wall run, with the projecting entrance and the steps against the bank.
const PGE_HQ_SOUTH := [[48.0, 62.7], [57.1, 62.7], [57.3, 59.6], [79.2, 59.6],
	[79.2, 62.1], [118.6, 62.3], [117.5, 56.0], [130.1, 56.1], [132.2, 67.9],
	[131.2, 70.9], [45.2, 70.6], [45.3, 74.7], [32.2, 74.7], [32.3, 70.6],
	[3.8, 70.5], [3.9, 68.4], [0.1, 67.3]]
const PGE_HQ_SILLS := [5.0, 8.8, 12.6, 16.4, 20.2]


func _find_pge_hq(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	_o = PGE_HQ_ORIGIN
	_a = PGE_HQ_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	# Keep the named boundary, split into the west court range, the long south range
	# and its east return. The unsplit ring's vertex mean lands across the bank seam.
	var zones: Array[PackedVector2Array] = []
	for range_box: Rect2 in [Rect2(-1, -1, 141, 52), Rect2(-1, 51, 121, 25), Rect2(120, 51, 20, 25)]:
		zones.append_array(Geometry2D.intersect_polygons(outline, _lrect(range_box)))
	_add_site("pge_hq", zones)
	if not zones.is_empty():
		sites[-1]["outline"] = outline


func _build_pge_hq(site: Dictionary) -> void:
	_g = _ground_under(site["outline"])
	_o = PGE_HQ_ORIGIN
	_a = PGE_HQ_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var foot := _lpoly([[0.0, 0.0], [47.9, 0.5], [48.0, 17.1], [26.9, 17.1],
		[27.2, 42.0], [48.0, 42.0]] + PGE_HQ_SOUTH)
	_prism(foot, _g - 0.8, _g + 3.9, PGE_HQ_PLINTH, Color.TRANSPARENT)
	_prism(foot, _g + 3.9, _g + PGE_HQ_COURT, PGE_HQ_WALL, Color.TRANSPARENT)
	_collide(foot)

	# The west court shares its east side with the bank. Its low roof only fills our part.
	var upper := _lpoly([[0.0, 0.0], [47.9, 0.5], [48.0, 17.1], [10.8, 17.1],
		[10.8, 51.0], [48.0, 51.0]] + PGE_HQ_SOUTH)
	_prism(upper, _g + PGE_HQ_COURT, _g + PGE_HQ_CORNICE, PGE_HQ_WALL, PGE_HQ_ROOF)
	var court := _lpoly([[10.8, 17.1], [26.9, 17.1], [27.2, 42.0], [48.0, 42.0],
		[48.0, 51.0], [10.8, 51.0]])
	_cap(court, _g + PGE_HQ_COURT, PGE_HQ_ROOF.darkened(0.15))
	for v: float in [24.0, 31.0, 38.0]:
		_hip(19.0, v, 6.4, 3.25, _g + PGE_HQ_COURT, 0.95, PGE_HQ_LIGHT)

	# Setback west and south bands, and the pair of square hips on the courtyard cross-range.
	var attic := _lpoly([[1.2, 1.4], [46.6, 1.9], [46.6, 9.8], [9.3, 9.8],
		[9.3, 63.0], [117.7, 63.2], [120.1, 58.1], [128.8, 58.2], [130.1, 68.6],
		[4.8, 69.2], [4.9, 67.5], [1.3, 66.4]])
	_prism(attic, _g + PGE_HQ_CORNICE, _g + 28.1, PGE_HQ_PLINTH, PGE_HQ_ROOF)
	for u: float in [15.0, 39.0]:
		var monitor := _rect(u, 56.3, 4.1, 4.1)
		_prism(monitor, _g + PGE_HQ_CORNICE, _g + 26.35, PGE_HQ_PLINTH, Color.TRANSPARENT)
		_hip(u, 56.3, 4.1, 4.1, _g + 26.35, 1.45, PGE_HQ_MONITOR)
	for plant: Rect2 in [Rect2(24, 54, 5, 4), Rect2(64, 64, 8, 3), Rect2(121, 61, 5, 3)]:
		_prism(_lrect(plant), _g + (PGE_HQ_CORNICE if plant.position.x < 30.0 else 28.1),
				_g + (27.1 if plant.position.x < 30.0 else 29.1), PGE_HQ_PLINTH, PGE_HQ_ROOF)
	_pge_hq_fronts(foot, upper, attic)


func _pge_hq_fronts(foot: PackedVector2Array, upper: PackedVector2Array,
		attic: PackedVector2Array) -> void:
	# The projecting centre divides the long street into eight bays, three door axes and twenty bays.
	_pge_hq_mysia(foot, 20, 19, [0.9, 1, 1, 1, 1, 1, 1, 1.1])
	_pge_hq_mysia(foot, 16, 15, [1.1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
			1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9])
	_pge_hq_portal(foot)
	_pge_hq_returns(foot[22], foot[0], _out(foot, foot[22], foot[0]), [6, -0.7, 7], true)
	_pge_hq_returns(foot[0], foot[1], _out(foot, foot[0], foot[1]), [8])
	_pge_hq_returns(foot[13], foot[14], _out(foot, foot[13], foot[14]), [4, -0.6, 4])

	for edge: Vector3i in [Vector3i(8, 9, 31), Vector3i(11, 0, 13), Vector3i(0, 1, 8)]:
		var a := attic[edge.x]
		var b := attic[edge.y]
		var width := kit_front_out(a, b, _out(attic, a, b))
		kit_night("office_rows", 28.1)
		# Keep the east sign on the wall above the small panes.
		var end := width - (13.5 if edge.x == 8 else 0.75)
		kit_ribbon(0.75, end, _g + 26.55, 0.9, (end - 0.75) / edge.z,
				PGE_HQ_FRAME, PGE_HQ_GLASS)
		if edge.x == 8:
			kit_letters("PEGE", width - 7.0, _g + 26.45, 1.25, Color("#fff0cf"), M_LAMP)

	for i in range(2, 5):
		var a := upper[i]
		var b := upper[i + 1]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows", PGE_HQ_CORNICE)
		kit_panes(_spread(1.0, width - 1.0, 3 if i == 3 else 4),
				[_g + 17.35, _g + 21.05], 1.1, 1.35, PGE_HQ_GLASS)


func _pge_hq_mysia(ring: PackedVector2Array, start: int, end: int, rhythm: Array) -> void:
	var width := kit_front_out(ring[start], ring[end], _out(ring, ring[end], ring[start]))
	kit_night("office_rows", PGE_HQ_CORNICE)
	var bays := kit_rhythm(0.55, width - 0.55, rhythm)
	var step := (width - 1.1) / bays.size()
	var rows := [_g + 8.8, _g + 12.6, _g + 16.4, _g + 20.2]
	kit_casements(bays, rows, 2.22, step * 0.32, PGE_HQ_FRAME, PGE_HQ_GLASS, Bars.NONE, false)
	for y: float in [1.25, 5.0]:
		kit_ribbon(0.9, width - 0.9, _g + y, 1.7, (width - 1.8) / bays.size(),
				PGE_HQ_FRAME, PGE_HQ_GLASS)
	kit_shade(0.2, width - 0.2, _g + 4.15, 0.22, PGE_HQ_WALL)
	kit_shade(0.2, width - 0.2, _g + 25.05, 0.28, PGE_HQ_WALL)
	kit_face(0.09)
	for i in range(1, bays.size()):
		var pier := (bays[i - 1] + bays[i]) * 0.5
		kit_lesenes(pier, pier, _g + 1.1, _g + 6.83, 1, PGE_HQ_WALL, step * 0.32)


## Each positive run has one mullion per bay. A negative run leaves the blind stone break.
func _pge_hq_returns(a: Vector2, b: Vector2, out: Vector2, runs: Array, stone_piers := false) -> void:
	var width := kit_front_out(a, b, out)
	kit_night("office_rows", PGE_HQ_CORNICE)
	var total := 0.0
	for run: float in runs:
		total += absf(run)
	var step := (width - 0.84) / total
	var centres := kit_rhythm(0.42, width - 0.42, runs)
	var bay := 0
	for run: float in runs:
		if run <= 0.0:
			continue
		var half_width := run * step * 0.5 - 0.20
		for y: float in PGE_HQ_SILLS:
			kit_ribbon(centres[bay] - half_width, centres[bay] + half_width,
					_g + y, 2.05, half_width * 2.0 / run, PGE_HQ_FRAME, PGE_HQ_GLASS)
		if stone_piers:
			kit_face(0.09)
			for k in range(1, int(run)):
				var pier := centres[bay] + half_width * (2.0 * k / run - 1.0)
				kit_lesenes(pier, pier, _g + 4.92, _g + 22.33, 1, PGE_HQ_WALL, minf(2.0, step * 0.47))
			kit_face(0.0)
		bay += 1
	kit_shade(0.3, width - 0.3, _g + 24.9, 0.26, PGE_HQ_WALL)


func _pge_hq_portal(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[18], ring[17], _out(ring, ring[17], ring[18]))
	kit_night("office_rows", PGE_HQ_CORNICE)
	kit_arcade(0.43, width - 0.43, _g + 0.25, _g + 6.25, 3, PGE_HQ_PLINTH,
			PGE_HQ_WALL, PGE_HQ_GLASS, false, false)
	for u: float in kit_rhythm(0.83, width - 0.83, [1, 1, 1]):
		kit_lobby(u - 1.22, u + 1.22, 4.55, Color("#c4a988"))
	for y: float in [9.15, 13.0, 16.85, 20.70]:
		kit_ribbon(0.98, width - 0.98, _g + y, 2.45, (width - 1.96) / 3.0,
				PGE_HQ_FRAME, PGE_HQ_GLASS)
	kit_shade(0.35, width - 0.35, _g + 6.52, 0.23, PGE_HQ_WALL)
	kit_face(0.09)
	for edge: float in [1.0 / 3.0, 2.0 / 3.0]:
		var pier := lerpf(0.98, width - 0.98, edge)
		kit_lesenes(pier, pier, _g + 9.06, _g + 23.22, 1, PGE_HQ_PLINTH, 0.62)


# --- Stock Exchange Center (docs/landmarks/specs/centrum_gieldowe.md) --------------------------

const CG_WALL := Color("#bcbab0")
const CG_BODY := Color("#777973")
const CG_CROWN := Color("#668785")
const CG_FRAME := Color("#313a3c")
const CG_GLASS := Color("#566e80")
const CG_CROWN_GLASS := Color("#6c9093")
const CG_ROOF := Color("#555961")
const CG_ATRIUM := Color("#2e424f")
const CG_MAIN_TOP := 34.3
const CG_WING_TOP := 29.4


func _find_centrum_gieldowe(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	# Both LoD2 run centres and the OSM shell centre fall inside the named outline.
	_add_site("centrum_gieldowe", [outline])
	sites[-1]["replaces_photo_front"] = "b9159"


func _build_centrum_gieldowe(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_o = Vector2(-62.2, 386.2)
	_a = Vector2(0.974, -0.227).normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE

	var footprint := _lpoly([[0.0, 0.0], [3.8, 0.0], [3.8, 3.6], [37.0, 3.6],
		[37.0, 61.8], [4.2, 61.8], [4.2, 64.0], [0.0, 65.0], [-22.8, 60.4],
		[-18.3, 37.0], [-3.1, 40.3], [-4.3, 45.9], [0.0, 46.6]])
	_prism(footprint, _g - 0.75, _g + 6.2, CG_WALL, Color.TRANSPARENT)
	_prism(footprint, _g + 6.2, _g + 22.6, CG_BODY, Color.TRANSPARENT)
	_collide(footprint)

	var main := _lrect(Rect2(0.0, 3.6, 37.0, 58.2))
	var main_rim := _ring_out(main, -0.85)
	_prism(main, _g + 22.6, _g + 26.4, CG_BODY, Color.TRANSPARENT)
	_prism(main, _g + 26.4, _g + 32.5, CG_CROWN, Color.TRANSPARENT)
	_frustum(main, _g + 32.5, main_rim, _g + CG_MAIN_TOP, CG_CROWN)
	var atrium := _rect(18.2, 33.1, 6.8, 15.5)
	_cap_holes(main_rim, [atrium], _g + CG_MAIN_TOP, CG_ROOF)
	for i in atrium.size():
		var a := atrium[i]
		var b := atrium[(i + 1) % atrium.size()]
		_wall(a, b, _g + 15.8, _g + CG_MAIN_TOP, -_out(atrium, a, b), CG_BODY)
	_hip(18.2, 33.1, 6.8, 15.5, _g + 15.8, 0.85, CG_ATRIUM)

	var wing := _lpoly([[-18.3, 37.0], [-3.1, 40.3], [-4.3, 45.9],
		[-0.06, 46.6], [-0.06, 64.99], [-22.8, 60.4]])
	# Two small shoulders of the lower envelope sit outside the inset upper blocks.
	_cap(_lrect(Rect2(0.0, 0.0, 3.8, 3.6)), _g + 22.6, CG_ROOF)
	_cap(_lpoly([[-0.06, 46.6], [0.0, 46.6], [0.0, 61.8], [4.2, 61.8],
		[4.2, 64.0], [0.0, 65.0], [-0.06, 64.99]]), _g + 22.6, CG_ROOF)
	var wing_rim := _ring_out(wing, -0.7)
	_prism(wing, _g + 22.6, _g + 27.9, CG_CROWN, Color.TRANSPARENT)
	_frustum(wing, _g + 27.9, wing_rim, _g + CG_WING_TOP, CG_CROWN, CG_ROOF)
	_lbox(-11.6, 52.7, 6.3, 5.0, _g + CG_WING_TOP, _g + 31.3, CG_WALL, M_STONE, CG_ROOF)

	# Plant rooms frame the atrium; the two narrow fan banks sit along the park front.
	for room: Rect2 in [Rect2(2, 6, 23, 7), Rect2(27, 6, 7, 16), Rect2(3, 18, 6, 12),
			Rect2(3, 39, 6, 12), Rect2(12, 52, 15, 7), Rect2(28, 52, 6, 7)]:
		_prism(_lrect(room), _g + CG_MAIN_TOP, _g + 36.35, CG_WALL, CG_ROOF.lightened(0.18))
	for bank: Rect2 in [Rect2(29, 24, 4.8, 10), Rect2(29, 36, 4.8, 13)]:
		_prism(_lrect(bank), _g + CG_MAIN_TOP, _g + 35.7, CG_BODY, CG_ROOF.darkened(0.10))
	_cg_fronts(main, wing, footprint)


func _cg_fronts(main: PackedVector2Array, wing: PackedVector2Array,
		footprint: PackedVector2Array) -> void:
	var rows := [7.35, 11.10, 14.85, 18.60, 22.35]
	for i in 3:
		var a := main[i]
		var b := main[i + 1]
		var width := kit_front_out(a, b, _out(main, a, b))
		var rhythms := [[1, 1, 1.2, 1.2, 1, 1], [1, 1, 1.2, 1.2, 1.2, 1, 1],
				[1.1, 1, 1, 1, 1.1]]
		var panes := [[4, 4, 5, 5, 5, 5], [5, 5, 6, 6, 6, 5, 5], [5, 5, 5, 5, 5]]
		kit_night("office_rows", CG_MAIN_TOP)
		_cg_glass_groups(0.7, width - 0.7, rhythms[i], panes[i], rows, 26.7, 32.23)
		for y: float in rows:
			kit_ledge(0.33, width - 0.33, _g + y + 2.79, 0.38, CG_WALL, 0.30)
			kit_shade(0.33, width - 0.33, _g + y + 2.78, 0.19, CG_BODY)

	# The back of the building has broad blind wall ends and sits partly behind the west wing.
	var back := main[0].lerp(main[3], 0.58)
	var width := kit_front_out(main[0], back, _out(main, main[3], main[0]))
	kit_night("office_rows", CG_MAIN_TOP)
	var court_bays := kit_rhythm(0.4, width - 0.4, [-1.5, 1, 1, 1, 1, -1.5])
	var court_cols: Array[float] = []
	for u: float in court_bays:
		court_cols.append_array([u - 0.82, u + 0.82])
	kit_panes(court_cols, [_g + 9.0, _g + 12.7, _g + 16.4, _g + 20.1, _g + 24.0],
			1.55, 1.8, CG_GLASS)

	width = kit_front_out(wing[5], wing[4], _out(wing, wing[4], wing[5]))
	kit_night("office_rows", CG_WING_TOP)
	_cg_glass_groups(0.6, width - 0.6, [1, 1, 1, 1], [3, 4, 4, 3],
			[8.2, 12.6, 17.0], 22.9, 27.68)
	_cg_entries(footprint)


func _cg_glass_groups(u0: float, u1: float, rhythm: Array, panes: Array, rows: Array,
		crown_base: float, crown_top: float) -> void:
	var centres := kit_rhythm(u0, u1, rhythm)
	var total := 0.0
	for bay: float in rhythm:
		total += bay
	for k in centres.size():
		var span := (u1 - u0) * float(rhythm[k]) / total
		var half_width := span * 0.5 - 0.26
		var u := centres[k]
		for y: float in rows:
			kit_ribbon(u - half_width, u + half_width, _g + y, 2.48,
					half_width * 2.0 / float(panes[k]), CG_FRAME, CG_GLASS)
		var crown_panes := 3 if panes[k] >= 5 else 2
		kit_curtain(u - half_width, u + half_width, _g + crown_base, _g + crown_top,
				half_width * 2.0 / crown_panes, (crown_top - crown_base) * 0.5,
				CG_CROWN_GLASS, CG_CROWN.darkened(0.36), CG_FRAME)
		var pier := u - span * 0.5
		kit_lesenes(pier, pier, _g + crown_base - 0.1, _g + crown_top, 1, CG_WALL, 0.42)
	kit_lesenes(u1, u1, _g + crown_base - 0.1, _g + crown_top, 1, CG_WALL, 0.42)


func _cg_entries(footprint: PackedVector2Array) -> void:
	var a := footprint[5]
	var b := footprint[4]
	var width := kit_front_out(a, b, _out(footprint, b, a))
	kit_night("office_rows", CG_MAIN_TOP)
	var front := kit_rhythm(1.2, width - 1.2, [1.2, 1.1, 1.1, 1.1, 0.85])
	for u: float in front:
		kit_lobby(u - 2.0, u + 2.0, 5.15, Color("#c5ae8c"))
	kit_canopy(width * 0.53, _g + 5.53, 7.9, 1.25, CG_WALL, CG_WALL)
	a = footprint[8]
	b = footprint[7]
	width = kit_front_out(a, b, _out(footprint, b, a))
	kit_night("office_rows", CG_WING_TOP)
	for u: float in kit_rhythm(1.0, width - 1.0, [1, 1, 1, 1]):
		kit_shopfront(u, _g + 0.65, _g + 4.85, 1.8, CG_FRAME, CG_GLASS, CG_FRAME)
	kit_canopy(width * 0.5, _g + 6.22, 6.25, 1.10, CG_WALL, CG_WALL)
	kit_shade(width * 0.5 - 5.5, width * 0.5 + 5.5, _g + 7.35, 0.83, CG_FRAME)
	kit_face(0.05)
	kit_letters("MARKET 4", width * 0.5, _g + 6.63, 0.61, Color("#c4bf71"), M_LAMP)


# --- Chamber Opera and the buildings around its garden (Row 205) -------------------------

const OPERA_WALL := Color("#dcd9cd")
const OPERA_METAL := Color("#778c79")
const OPERA_HALL_METAL := Color("#63786d")
const OPERA_EAVE := 8.2
const OPERA_EAST_TOP := 17.3
const OPERA_EAST_WALL := Color("#c6ada2")
const OPERA_EAST_ROOF := Color("#71747b")
const OPERA_EAST_TRIM := Color("#d4c1b7")


func _find_opera_kameralna(theatre: PackedVector2Array) -> void:
	var palace := _outline_at(Vector2(-1794.0, -1138.3))
	var west := _outline_at(Vector2(-1845.0, -1104.0))
	var east := _outline_at(Vector2(-1782.0, -1093.0))
	if theatre.size() >= 3 and palace.size() >= 3 and west.size() >= 3 and east.size() >= 3:
		# The bent east slab's LoD2 run midpoint lies just outside its mapped footprint.
		var east_run := _box_poly(Rect2(-1775.0, -1091.3, 2.0, 2.0))
		_add_site("opera_kameralna", [theatre, palace, west, east, east_run])
		sites[-1]["replaces_photo_front"] = "b374"


func _build_opera_kameralna(site: Dictionary) -> void:
	var zones: Array = site["zone"]
	var theatre: PackedVector2Array = zones[0]
	var palace: PackedVector2Array = zones[1]
	var west: PackedVector2Array = zones[2]
	var east: PackedVector2Array = zones[3]
	_mode = M_STONE
	_g = _ground_under(theatre)
	var run := 0.0
	for i in theatre.size():
		var a := theatre[i]
		var b := theatre[(i + 1) % theatre.size()]
		var out := _out(theatre, a, b)
		if i in [6, 7]:
			kit_flood(FLOOD_SOFT)
		_wall(a, b, _g - 0.7, _g + OPERA_EAVE, out, OPERA_WALL, run)
		_flood = false
		run += a.distance_to(b)
	_cap(theatre, _g + OPERA_EAVE, OPERA_METAL)
	_opera_kameralna_hall_roof()
	_collide(theatre)
	_opera_theatre_fronts(theatre)

	_g = _ground_under(palace)
	var palace_roof := Color("#ac5a3f")
	_prism(palace, _g - 0.7, _g + 9.0, Color("#d9ceb9"), palace_roof)
	kit_front(Vector2(-1768.7, -1141.4), Vector2(-1815.4, -1124.0))
	_hip(24.9, 3.9, 24.9, 4.05, _g + 9.0, 3.9, palace_roof)
	for u: float in [9.8, 20.9, 35.5]:
		_lbox(u, 1.7, 0.72, 0.75, _g + 9.75, _g + 11.55, Color("#c8baa7"), M_STONE, palace_roof)
		_hip(u, 1.7, 0.78, 0.81, _g + 11.55, 0.7, palace_roof)
	_collide(palace)
	_opera_palace_fronts(palace)

	_g = _ground_under(west)
	_prism(west, _g - 0.7, _g + 14.5, Color("#c9c8bc"), Color("#77897e"))
	_parapet(west, _g + 14.5, 0.28, Color("#a0a79a"))
	_collide(west)
	_opera_west_slab_fronts(west)
	_opera_east_slab(east)


func _opera_east_slab(ring: PackedVector2Array) -> void:
	_g = _ground_under(ring)
	var roof_y := _g + OPERA_EAST_TOP
	_prism(ring, _g - 0.7, roof_y, OPERA_EAST_WALL, OPERA_EAST_ROOF)
	_parapet(ring, roof_y, 0.28, OPERA_EAST_ROOF.lightened(0.16))
	_collide(ring)

	var rows := []
	for floor in 5:
		rows.append(_g + 1.4 + floor * 3.15)
	var rhythm_by_edge := {
		0: [1, 1, -0.6, 1.7, 1, 1, -0.6, 1.7, 1, 1],  # church side
		8: [1, 1, -0.55, 1, 1, 1],  # street end
		12: [1],
		13: [1, 1],
		15: [1, 1, 1, -0.45, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1],  # long west face
	}
	for i: int in rhythm_by_edge:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var bays := kit_rhythm(0.75, width - 0.75, rhythm_by_edge[i])
		kit_night("flats_warm")
		kit_flat(4.6)
		kit_casements(bays, rows, 1.38, 0.66, OPERA_EAST_TRIM, OPERA_GLASS, Bars.MULLION, false)
		if i in [0, 8, 15]:
			kit_shade(0.1, width - 0.1, roof_y - 0.18, 0.26, OPERA_EAST_WALL)
			_kquad(0.1, width - 0.1, roof_y - 0.31, roof_y - 0.13, 0.11, OPERA_EAST_TRIM)

	# Three vent groups along the long roof and one over the street-end return.
	kit_front(ring[0], ring[1])
	for u: float in [8.5, 24.4, 40.0]:
		_opera_east_vent_group(u, 4.35, roof_y)
	kit_front(ring[8], ring[9])
	_opera_east_vent_group(9.0, 4.6, roof_y)


func _opera_east_vent_group(u: float, v: float, roof_y: float) -> void:
	var vent := Color("#a39d98")
	var cap := OPERA_EAST_ROOF.darkened(0.18)
	_lbox(u - 0.7, v, 0.46, 1.3, roof_y - 0.07, roof_y + 0.71, vent, M_STONE, cap)
	_lbox(u + 0.8, v + 0.6, 0.4, 0.79, roof_y - 0.07, roof_y + 0.49, vent, M_STONE, cap)


## Sloping apron around the raised hall, then the gable at the garden and the hip at the back.
func _opera_kameralna_hall_roof() -> void:
	kit_front(Vector2(-1818.2, -1091.7), Vector2(-1828.2, -1113.0))
	var apron := _lpoly([[0.0, 0.0], [23.5, 0.0], [21.8, 20.4], [0.0, 20.5]])
	var hall := _lpoly([[0.0, 3.8], [18.5, 3.8], [18.5, 16.9], [0.0, 16.9]])
	_frustum(apron, _g + OPERA_EAVE, hall, _g + 9.55, OPERA_METAL)
	_prism(hall, _g + 9.55, _g + 10.1, OPERA_HALL_METAL.darkened(0.18), Color.TRANSPARENT)
	var ridge := _lpoly([[0.0, 10.29], [13.7, 10.29], [13.7, 10.41], [0.0, 10.41]])
	for i in 4:
		var j := (i + 1) % 4
		var a := Vector3(hall[i].x, _g + 10.1, hall[i].y)
		var b := Vector3(hall[j].x, _g + 10.1, hall[j].y)
		var c := Vector3(ridge[j].x, _g + 13.1, ridge[j].y)
		var d := Vector3(ridge[i].x, _g + 13.1, ridge[i].y)
		var n := (b - a).cross(d - a).normalized()
		var out := _out(hall, hall[i], hall[j])
		if Vector2(n.x, n.z).dot(out) < 0.0:
			n = -n
		if i == 3:
			kit_flood(FLOOD_SOFT)
		_quad(a, b, c, d, n, OPERA_WALL if i == 3 else OPERA_HALL_METAL,
				Vector2(0.0, a.y - _g), Vector2(a.distance_to(b), b.y - _g),
				Vector2(a.distance_to(b), c.y - _g), Vector2(0.0, d.y - _g), 13.1)
		_flood = false
	_cap(ridge, _g + 13.1, OPERA_HALL_METAL)

const OPERA_ACCENT := Color("#566f67")
const OPERA_FRAME := Color("#493c33")
const OPERA_GLASS := Color("#616669")


func _opera_theatre_fronts(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[6], ring[8], Vector2(0.44, 0.90))
	var bays := kit_rhythm(0.7, width - 0.7, [1, 1.8, 1])
	kit_night("public_dark")
	kit_tenement_window(bays[1], _g + 4.55, 1.36, 0.83, OPERA_FRAME, OPERA_ACCENT, Head.ARCH, OPERA_GLASS)
	for i in [0, 2]:
		kit_casement(bays[i], _g + 2.5, 2.24, 0.57, OPERA_FRAME, OPERA_GLASS, Bars.CROSS)
	kit_gateway(bays[1], _g + 0.16, 3.2, 1.18, OPERA_ACCENT, false)
	for side: float in [-1.0, 1.0]:
		var door := bays[1] + side * 0.51
		kit_lobby(door - 0.42, door + 0.42, 2.62, Color("#d8bb8d"))
	kit_ledge(bays[1] - 1.65, bays[1] + 1.65, _g + 0.14, 0.16, OPERA_ACCENT, 0.65)
	kit_shade(0.28, width - 0.28, _g + 7.86, 0.25, OPERA_WALL)
	for i in [0, 1, 12]:
		var b := ring[(i + 1) % ring.size()]
		width = kit_front_out(ring[i], b, _out(ring, ring[i], b))
		var rhythm := [1, 1, 1.3, 1, 1]
		if i == 1:
			rhythm = [-0.8, 1, 1, 1, 1, 1]
		elif i == 12:
			rhythm = [1, 1, 1, 1, 1, -0.8]
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.8, width - 0.8, rhythm), [_g + 2.1], 2.7, 0.6,
				OPERA_FRAME, OPERA_GLASS, Bars.CROSS, false)
		kit_shade(0.28, width - 0.28, _g + 7.86, 0.25, OPERA_WALL)


func _opera_palace_fronts(ring: PackedVector2Array) -> void:
	for i in [2, 4, 6]:
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(ring[i], b, _out(ring, ring[i], b))
		kit_night("public_dark")
		if i == 4:
			var bays := kit_rhythm(1.1, width - 1.1, [1, 1, 1, 1, 1, 1, 1.6, 1, 1, 1, 1, 1, 1])
			kit_casements(bays, [_g + 1.85, _g + 5.45], 1.8, 0.54, OPERA_FRAME, OPERA_GLASS, Bars.MULLION, false)
			kit_lesenes(bays[6] - 2.1, bays[6] + 2.1, _g + 0.45, _g + 8.30, 2, OPERA_ACCENT.lightened(0.33), 0.18)
		else:
			kit_panes(kit_rhythm(1.0, width - 1.0, [1, 1, 1, 1, 1]), [_g + 1.85, _g + 5.45], 0.92, 1.7, OPERA_GLASS)
		kit_shade(0.28, width - 0.28, _g + 8.67, 0.24, Color("#d9ceb9"))


func _opera_west_slab_fronts(ring: PackedVector2Array) -> void:
	var rhythm := [2, 1, 1, -0.6, 1, 1, 2, 1, -0.6, 1, 1, 2]
	var rows := []
	for j in 4:
		rows.append(_g + 1.4 + j * 3.15)
	for i in [1, 6]:
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(ring[i], b, _out(ring, ring[i], b))
		kit_night("flats_warm")
		kit_flat(4.6)
		if i == 1:
			var bays := kit_rhythm(0.65, width - 0.65, rhythm)
			kit_casements(bays, rows.slice(1), 1.38, 0.7, OPERA_FRAME, OPERA_GLASS, Bars.NONE, false)
			kit_panes(bays, rows.slice(0, 1), 1.25, 1.4, OPERA_GLASS)
		else:
			var bays := []
			for j in maxi(3, roundi(width / 4.4)):
				bays.append(1)
			kit_panes(kit_rhythm(0.7, width - 0.7, bays), rows.slice(1, 3), 1.35, 1.4, OPERA_GLASS)
		kit_shade(0.28, width - 0.28, _g + 14.15, 0.22, OPERA_WALL)


# --- The northern station and metro hall (docs/landmarks/specs/dworzec_gdanski.md) -----------

const GDANSK_STATION_ORIGIN := Vector2(-2023.1, -2683.1)
const GDANSK_STATION_AXIS := Vector2(0.932, -0.362)
const GDANSK_STATION_WALL := Color("#c6c4ba")
const GDANSK_STATION_BASE := Color("#938677")
const GDANSK_STATION_ROOF := Color("#525760")
const GDANSK_HALL_ROOF := Color("#5d6269")
const GDANSK_STATION_COVER := Color("#647b87")
const GDANSK_STATION_FRAME := Color("#49585e")
const GDANSK_STATION_GLASS := Color("#7e989d")
const GDANSK_STATION_STREET_BAYS := [1, 1, 2, 2, 2, 2, 2, 2, 1, -1]
const GDANSK_METRO_COVER := Rect2(1.9, -0.35, 12.9, 7.0)
const GDANSK_REAR_COVER := Rect2(5.5, -45.5, 16.4, 5.8)


func _find_dworzec_gdanski(outline: PackedVector2Array) -> void:
	if outline.size() >= 3:
		kit_front(GDANSK_STATION_ORIGIN, GDANSK_STATION_ORIGIN + GDANSK_STATION_AXIS)
		_add_site("dworzec_gdanski", [outline, _lrect(GDANSK_METRO_COVER), _lrect(GDANSK_REAR_COVER)])


func _build_dworzec_gdanski(site: Dictionary, sign_text: String) -> void:
	kit_front(GDANSK_STATION_ORIGIN, GDANSK_STATION_ORIGIN + GDANSK_STATION_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var bar := _lrect(Rect2(0.0, -9.65, 45.0, 9.65))
	var base := _lrect(Rect2(0.55, -9.64, 43.9, 8.55))
	_prism(base, _g - 1.0, _g + 3.35, GDANSK_STATION_BASE, Color.TRANSPARENT)
	_prism(bar, _g + 3.35, _g + 8.6, GDANSK_STATION_WALL, GDANSK_STATION_ROOF)
	_soffit(bar, _g + 3.35, GDANSK_STATION_BASE)
	_collide(base)

	var west := _lpoly([[1.3, -9.7], [1.3, -24.5], [13.7, -24.6], [17.5, -38.8],
		[21.8, -37.1], [18.0, -22.0], [17.3, -18.7], [10.0, -18.7], [10.0, -9.58]])
	var east := _lpoly([[37.0, -9.5], [37.3, -14.9], [38.4, -21.5], [39.6, -27.8],
		[42.1, -34.9], [48.6, -32.3], [46.5, -26.2], [47.2, -25.4], [45.5, -18.2],
		[44.85, -9.52]])
	for wing: PackedVector2Array in [west, east]:
		_prism(wing, _g - 1.0, _g + 4.8, GDANSK_STATION_WALL, GDANSK_STATION_ROOF)
		_collide(wing)
	_gdansk_station_hall()

	kit_front(GDANSK_STATION_ORIGIN, GDANSK_STATION_ORIGIN + GDANSK_STATION_AXIS)
	var metro_cover := _lrect(GDANSK_METRO_COVER)
	var rear_cover := _lrect(GDANSK_REAR_COVER)
	_gdansk_station_cover(metro_cover, 4.0, 1.05, true)
	_gdansk_station_cover(rear_cover, 2.1, 4.2, false)
	kit_front(GDANSK_STATION_ORIGIN, GDANSK_STATION_ORIGIN + GDANSK_STATION_AXIS)
	_lbox(8.8, -42.0, 1.7, 1.3, _g - 1.0, _g + 4.5, GDANSK_STATION_WALL)
	_lbox(3.5, -24.8, 2.45, 1.0, _g - 1.0, _g + 2.9, GDANSK_STATION_BASE, M_STONE, Color("#98594d"))
	_lbox(37.9, -38.1, 1.25, 0.9, _g - 1.0, _g + 4.2, GDANSK_STATION_WALL, M_STONE, GDANSK_STATION_ROOF)
	for vent: Vector2 in [Vector2(4.4, -4.2), Vector2(9.5, -6.0), Vector2(13.7, -3.5),
			Vector2(18.3, -5.5), Vector2(21.4, -2.3), Vector2(24.7, -6.6), Vector2(27.2, -3.0),
			Vector2(32.8, -5.8), Vector2(39.8, -4.6)]:
		_lbox(vent.x, vent.y, 0.48, 0.36, _g + 8.6, _g + 9.12, GDANSK_STATION_WALL.darkened(0.20))

	_gdansk_station_facades(bar, base, west, east, sign_text)


## Cross sections from the forecourt bar to the tracks define the hall's camber and sweep.
func _gdansk_station_hall() -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var heights := PackedFloat32Array()
	for section: Array in [[16.85, -9.4, 37.4, -9.25, 8.0], [17.1, -16.5, 37.8, -15.6, 8.55],
			[18.3, -24.5, 38.7, -21.8, 9.0], [20.0, -32.5, 40.35, -28.0, 9.2],
			[22.0, -39.0, 42.8, -34.9, 9.0], [20.0, -44.6, 42.9, -35.65, 8.85]]:
		left.append(_w(section[0], section[1]))
		right.append(_w(section[2], section[3]))
		heights.append(_g + float(section[4]))
	var ring := left.duplicate()
	for i in range(right.size() - 1, -1, -1):
		ring.append(right[i])
	for i in left.size() - 1:
		var j := i + 1
		var a := Vector3(left[i].x, heights[i], left[i].y)
		var b := Vector3(right[i].x, heights[i], right[i].y)
		var c := Vector3(right[j].x, heights[j], right[j].y)
		var d := Vector3(left[j].x, heights[j], left[j].y)
		_gdansk_station_wall(a, d, _out(ring, left[i], left[j]), _g - 1.0, GDANSK_STATION_WALL)
		_gdansk_station_wall(c, b, _out(ring, right[j], right[i]), _g - 1.0, GDANSK_STATION_WALL)
		var uv := Vector2(-1, -1)
		_tri(a, b, c, (b - a).cross(c - a).normalized(), GDANSK_HALL_ROOF, uv, uv, uv, -1.0)
		_tri(a, c, d, (c - a).cross(d - a).normalized(), GDANSK_HALL_ROOF, uv, uv, uv, -1.0)

	var end := left.size() - 1
	_gdansk_station_wall(Vector3(left[end].x, heights[end], left[end].y),
			Vector3(right[end].x, heights[end], right[end].y), _out(ring, left[end], right[end]),
			_g - 1.0, GDANSK_STATION_WALL)
	_gdansk_station_wall(Vector3(right[0].x, heights[0], right[0].y),
			Vector3(left[0].x, heights[0], left[0].y), _out(ring, right[0], left[0]),
			_g - 1.0, GDANSK_STATION_WALL)
	_collide(ring)
	_lbox(24.5, -28.7, 1.15, 0.68, _g + 8.92, _g + 9.9, GDANSK_STATION_WALL.darkened(0.25))
	_lbox(34.2, -15.3, 0.64, 0.5, _g + 8.25, _g + 9.35, GDANSK_STATION_WALL.darkened(0.16))
	for i in range(1, end):
		for edge: int in [i, ring.size() - i - 2]:
			var a := ring[edge]
			var b := ring[edge + 1]
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_night("public_dark", 9.2)
			kit_ribbon(0.16, width - 0.16, _g + 5.4, 1.25, 2.6, GDANSK_STATION_FRAME, GDANSK_STATION_GLASS)
	var width := kit_front_out(left[end], right[end], _out(ring, left[end], right[end]))
	kit_night("public_dark", 8.85)
	var track_bays := [-1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1]
	var track_cols := kit_rhythm(0.24, width - 0.24, track_bays)
	var module := (width - 0.48) / track_bays.size()
	var start := track_cols.front() as float - module * 0.48
	var finish := track_cols.back() as float + module * 0.48
	_kquad(start - 0.06, finish + 0.06, _g + 1.82, _g + 8.09, 0.035, GDANSK_STATION_FRAME)
	kit_panes(track_cols, [_g + 1.96], module - 0.12, 5.98,
			GDANSK_STATION_GLASS.darkened(0.23), 0.065, false)
	kit_face(0.075)
	kit_lesenes(start, finish, _g + 1.85, _g + 8.07, track_cols.size() + 1,
			GDANSK_STATION_FRAME.lerp(GDANSK_STATION_WALL, 0.52), 0.07)


func _gdansk_station_wall(a: Vector3, b: Vector3, out: Vector2, bottom: float, colour: Color) -> void:
	_quad(Vector3(a.x, bottom, a.z), Vector3(b.x, bottom, b.z), b, a,
			Vector3(out.x, 0.0, out.y), colour)


## Keep the signed stair wedge and apply glass to its existing planes.
func _gdansk_station_cover(ring: PackedVector2Array, near_height: float, far_height: float, metro: bool) -> void:
	var top := PackedVector3Array()
	for i in ring.size():
		top.append(Vector3(ring[i].x, _g + (near_height if i < 2 else far_height), ring[i].y))
	var keep := _mode
	_mode = M_GLASS_ROOF
	_quad(top[0], top[1], top[2], top[3], (top[3] - top[0]).cross(top[1] - top[0]).normalized(),
			GDANSK_STATION_COVER)
	_mode = keep
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_gdansk_station_wall(top[i], top[j], _out(ring, ring[i], ring[j]),
				_g - 0.65, GDANSK_STATION_COVER.darkened(0.20))
		if i == 0:
			continue
		var width := kit_front_out(ring[i], ring[j], _out(ring, ring[i], ring[j]))
		var base_height := minf(top[i].y, top[j].y)
		kit_night("public_dark")
		var y := _g + 0.3
		var glass := GDANSK_STATION_GLASS.darkened(0.10)
		var bays := 7.0 if width > 10.0 else 3.0
		kit_ribbon(0.17, width - 0.17, y, base_height - y - 0.09,
				width / bays, GDANSK_STATION_FRAME, glass)
		if metro:
			kit_crown_band(y + 0.07, y + 0.42, Color("#778d9a"), 0.19, width - 0.19)


## The station bar reads as two runs of glass between end walls. Keep a central
## break below for the entrance and a larger gap at the stair canopy.
func _gdansk_station_facades(bar: PackedVector2Array, base: PackedVector2Array,
		west: PackedVector2Array, east: PackedVector2Array, sign_text: String) -> void:
	var length := kit_front_out(bar[2], bar[3], _out(bar, bar[2], bar[3]))
	kit_night("public_dark", 8.6)
	var centre := kit_rhythm(0.85, length - 0.85, GDANSK_STATION_STREET_BAYS)
	var module := (length - 1.7) / 16.0
	for i in centre.size():
		var bays: int = GDANSK_STATION_STREET_BAYS[i]
		var half := float(bays) * module * 0.5 - 0.11
		kit_curtain(centre[i] - half, centre[i] + half, _g + 4.55, _g + 7.78,
				module * 0.68, 4.1, GDANSK_STATION_GLASS, GDANSK_STATION_FRAME, GDANSK_STATION_WALL)
	kit_shade(0.40, length - 0.40, _g + 8.15, 0.14, GDANSK_STATION_WALL)
	kit_letters(sign_text, length * 0.55, _g + 8.48, 1.02, Color("#d7c58d"), M_LAMP)

	var base_length := kit_front_out(base[2], base[3], _out(base, base[2], base[3]))
	kit_night("public_dark", 3.35)
	for u: float in kit_rhythm(0.45, base_length - 0.45, [-3, 1, 1, -3, 1, 1, 1, 1]):
		kit_shopfront(u, _g + 0.10, _g + 2.56, 1.34, GDANSK_STATION_FRAME,
				GDANSK_STATION_GLASS.darkened(0.17), GDANSK_STATION_BASE)
	var door := base_length * 0.50
	kit_lobby(door - 2.63, door + 2.63, 2.68, Color("#89867a"), true)
	kit_face(0.13)
	kit_lesenes(door - 2.59, door + 2.59, _g + 0.16, _g + 2.69, 5, GDANSK_STATION_FRAME, 0.10)

	for face: Array in [
		[bar, 1, [-2, 1, 1, 1, -2], 5.95, 0.80, 0.41],
		[bar, 3, [-2, 1, 1, 1, 1, -1], 5.58, 0.86, 0.43],
		[west, 0, [1, 1, 1, 1, -1], 1.74, 1.18, 0.62],
		[west, 1, [-1, 1, 1, 1], 1.74, 1.18, 0.63],
		[east, 7, [1, 1, -1], 1.62, 1.04, 0.43],
	]:
		var ring: PackedVector2Array = face[0]
		var edge: int = face[1]
		var rhythm: Array = face[2]
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 8.6)
		kit_casements(kit_rhythm(0.38, width - 0.38, rhythm), [_g + float(face[3])],
				face[4], face[5], GDANSK_STATION_FRAME, GDANSK_STATION_GLASS.darkened(0.14), Bars.NONE, false)


# --- Trybuna Kamienna (docs/landmarks/specs/polonia_trybuna.md) -------------------------------

const POLONIA_STONE := Color("#c5bcac")
const POLONIA_TREAD := Color("#d0c7b6")
const POLONIA_ROOF := Color("#4b5666")
const POLONIA_EAVE := Color("#51393d")
const POLONIA_STEEL := Color("#8c9395")
const POLONIA_FRAME := Color("#41474c")
const POLONIA_SEATING_RHYTHM := [-0.82, 1.60, -0.13, 1.08, -0.13, 1.14, -0.13, 1.12,
		-0.54, 1.22, -0.13, 1.21, -0.13, 1.56, -0.82]


func _find_polonia_trybuna() -> void:
	var outline := _landmark('Trybuna "Kamienna"')
	if outline.size() < 3:
		return
	# Use the map outline for replacement. The larger build bounds also reach the open ends
	# and the four corner masts, without replacing anything else across the pitch.
	_add_site("polonia_trybuna", [outline])
	var site := sites[-1]
	site["quiet"] = true
	kit_front(outline[0], outline[2])
	site["box"] = _box_of([outline, _lrect(Rect2(-30.0, -1.0, 176.0, 116.0))])


func _build_polonia_trybuna(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var length := kit_front(outline[0], outline[2])
	var pitch := _w(length * 0.5, 50.0)
	_g = map.terrain_height(pitch.x, pitch.y)
	_mode = M_STONE
	kit_night("public_dark")

	# Lay the rake from front to back. Each new riser bears on the previous tread.
	# The pitch and its running apron are the city ground.
	const TOE := 20.7
	const TREAD_DEPTH := 2.03
	var foot := _g - 0.65
	var top := foot
	var front := TOE
	var aisles := _polonia_stair_spans(length)
	for step in 8:
		var back := 3.3 if step == 7 else front - TREAD_DEPTH
		var height := _g + 0.7 + step * 0.56
		var ring := _lrect(Rect2(0.2, 3.3, length - 0.4, front - 3.3))
		# The training-field rear is one wall for the entire rake.
		for i in range(1, ring.size()):
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			_wall(a, b, top, height, _out(ring, a, b), POLONIA_STONE)
		_cap(_lrect(Rect2(0.2, back, length - 0.4, front - back)), height, POLONIA_TREAD)
		if step < 5:
			for span in aisles:
				_cap(_lrect(Rect2(span.x, back + 0.03, span.y - span.x, front - back - 0.06)),
						height + 0.035, Color("#857d70"))
		top = height
		front = back
	_wall(_w(0.2, 3.3), _w(length - 0.2, 3.3), foot, top, -_b, POLONIA_STONE)
	_collide(_lrect(Rect2(0.2, 3.3, length - 0.4, TOE - 3.3)))
	_polonia_pitch_barrier(length)
	_polonia_canopy(length, top)
	_polonia_end_bank(2.0, -1.0)
	_polonia_end_bank(length + 0.5, 1.0)
	_polonia_masts(length)


## Each negative bay in the 060° seating rhythm gives the left and right edges of an aisle.
func _polonia_stair_spans(length: float) -> Array[Vector2]:
	var stair_rhythm: Array[float] = []
	var total := 0.0
	for weight: float in POLONIA_SEATING_RHYTHM:
		stair_rhythm.append(-weight)
		total += absf(weight)
	var centres := kit_rhythm(0.2, length - 0.2, stair_rhythm)
	var spans: Array[Vector2] = []
	for i in centres.size():
		var half_width := stair_rhythm[i * 2] * (length - 0.4) / total * 0.5
		spans.append(Vector2(centres[i] - half_width, centres[i] + half_width))
	return spans


## The low retaining wall has two open rails along the edge of the apron.
func _polonia_pitch_barrier(length: float) -> void:
	var wall := Color("#a79e8f")
	var top := _g + 0.50
	kit_face(23.0)
	kit_ledge(0.2, length - 0.2, top - 0.80, 0.8, wall, 0.27)
	kit_face(23.27)
	kit_shade(0.2, length - 0.2, top - 0.04, 0.11, wall)
	kit_face(23.10)
	kit_lesenes(0.35, length - 0.35, top - 0.02, top + 0.80, 15, POLONIA_FRAME, 0.12)
	var a := _w(0.35, 23.13)
	var b := _w(length - 0.35, 23.13)
	var rail := top + 0.81
	_beam(Vector3(a.x, rail, a.y), Vector3(b.x, rail, b.y), 0.085, POLONIA_FRAME, false)
	_kquad(0.35, length - 0.35, top + 0.34, top + 0.42, 23.15, POLONIA_FRAME)


## The narrow roof over the upper rows, with a shallow rise toward the pitch.
func _polonia_canopy(length: float, seat_top: float) -> void:
	var ring := _lrect(Rect2(-0.6, -0.1, length + 1.2, 10.6))
	var roof := PackedVector3Array()
	var underside := PackedVector3Array()
	for i in ring.size():
		var y := _g + (7.05 if i >= 2 else 6.65)
		roof.append(Vector3(ring[i].x, y, ring[i].y))
		underside.append(roof[i] - Vector3.UP * 0.30)
	var normal := (roof[1] - roof[0]).cross(roof[3] - roof[0]).normalized()
	_quad(roof[0], roof[1], roof[2], roof[3], -normal, POLONIA_ROOF)
	_quad(underside[0], underside[1], underside[2], underside[3], normal, POLONIA_ROOF.darkened(0.4))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		var edge := POLONIA_EAVE if i == 2 else POLONIA_ROOF
		_quad(underside[i], underside[j], roof[j], roof[i], Vector3(out.x, 0.0, out.y), edge)
	for i in 9:
		var u := lerpf(2.0, length - 2.0, i / 8.0)
		_lbox(u, 4.0, 0.14, 0.18, seat_top, _g + 6.52, POLONIA_STEEL)


## Low, open end terraces on the outside of the running apron.
func _polonia_end_bank(u: float, end: float) -> void:
	const SECTIONS := 8
	const ROWS := 3
	var arcs: Array[PackedVector2Array] = []
	for tier in range(ROWS + 1):
		var arc := PackedVector2Array()
		for i in range(SECTIONS + 1):
			var angle := lerpf(-0.70, 0.70, float(i) / SECTIONS)
			arc.append(_w(u + end * (23.0 + tier * 1.55) * cos(angle),
					62.0 + (42.0 + tier * 1.55) * sin(angle)))
		arcs.append(arc)
	var ground := _ground_under(arcs[0])
	var foot := ground - 0.45
	var lower := foot
	var edge := Color("#958b7c")
	for tier in ROWS:
		var inner := arcs[tier]
		var outer := arcs[tier + 1]
		var y := ground + 0.22 + tier * 0.32
		var bank := PackedVector2Array(inner)
		var return_arc := outer.duplicate()
		return_arc.reverse()
		bank.append_array(return_arc)
		_cap(bank, y, Color("#85866b") if tier == ROWS - 1 else Color("#ada493"))
		for i in SECTIONS:
			var a := inner[i]
			var b := inner[i + 1]
			_wall(a, b, lower, y, _out(bank, a, b), edge)
			if tier == ROWS - 1:
				_wall(outer[i + 1], outer[i], foot, y, _out(bank, outer[i + 1], outer[i]), edge)
		_wall(outer[0], inner[0], foot, y, _out(bank, outer[0], inner[0]), edge)
		_wall(inner[SECTIONS], outer[SECTIONS], foot, y,
				_out(bank, inner[SECTIONS], outer[SECTIONS]), edge)
		lower = y


## The lamp face uses the landmark shader's glow code. All four masts share the site's surface.
func _polonia_masts(length: float) -> void:
	var pitch := _w(length * 0.5, 62.0)
	for at: Vector2 in [Vector2(-8.0, 14.0), Vector2(length + 9.0, 15.0),
			Vector2(-8.0, 108.0), Vector2(length + 9.0, 109.0)]:
		var p := _wl(at)
		var foot: float = map.terrain_height(p.x, p.y)
		var base := _rect(at.x, at.y, 1.35, 1.35)
		_prism(base, foot - 0.50, foot + 0.42, POLONIA_STONE, POLONIA_TREAD)
		_collide(base)
		var mast_top := foot + (29.0 if at.y < 62.0 else 30.0)
		_frustum(_circle(p, 0.53, 8), foot + 0.40, _circle(p, 0.27, 8), mast_top,
				POLONIA_STEEL)
		var inward := (pitch - p).normalized()
		var along := Vector2(-inward.y, inward.x)
		var front := p + inward * 0.23
		var back := p - inward * 0.23
		var half := along * 1.15
		var housing := PackedVector2Array([front - half, front + half, back + half, back - half])
		_prism(housing, mast_top - 0.47, mast_top + 3.18, POLONIA_FRAME, POLONIA_STEEL)
		# M_LAMP is the sign glow in the shared building shader.
		_mode = M_LAMP
		var lens := front + inward * 0.045
		_wall(lens - along, lens + along, mast_top - 0.31, mast_top + 2.97, inward, Color("#c7d4da"))
		_mode = M_STONE


# --- Bonifraterska 13 and 15, four-storey housing on the Muranów side (N14) ---

func _find_bonifraterska_west() -> void:
	var thirteen := _tallest_at(Vector2(-1625.0, -2075.0))
	if not thirteen.is_empty():
		# The arithmetic mean of the bent OSM outline lands in the open court.
		_add_site("bonifraterska_13", [thirteen, _square(_centre(thirteen), 0.6)])
		sites[-1]["quiet"] = true
	var fifteen := _tallest_at(Vector2(-1663.0, -2146.0))
	var muranowska := _tallest_at(Vector2(-1706.0, -2145.0))
	if not fifteen.is_empty() and not muranowska.is_empty():
		_add_site("bonifraterska_15", [fifteen, muranowska])
		sites[-1]["quiet"] = true


func _build_bonifraterska_13(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.45))
	_g = _ground_under(site["zone"][0])
	var roads := [Vector4(-1642.5, -2117.6, -1609.5, -2063.5),
			Vector4(-1609.5, -2063.5, -1636.6, -2046.8)]
	_bonifraterska_west_body(ring, 11.2, 14.3, Color("#cdc5b5"), roads)
	_bonifraterska_flues(Vector2(-1645.0, -2113.0), Vector2(-1616.6, -2065.5), 10, 14.3, roads)
	_bonifraterska_flues(Vector2(-1620.8, -2064.0), Vector2(-1643.4, -2050.6), 5, 14.3, roads)
	_face_bonifraterska_west(ring, false, Color("#cdc5b5"))
	_collide(site["zone"][0])


func _build_bonifraterska_15(site: Dictionary) -> void:
	var ranges: Array = site["zone"]
	var ring := kit_ccw(_simplify(_largest(Geometry2D.merge_polygons(ranges[0], ranges[1])), 0.48))
	_g = minf(_ground_under(ranges[0]), _ground_under(ranges[1]))
	var roads := [Vector4(-1666.6, -2156.2, -1650.0, -2129.4),
			Vector4(-1732.8, -2147.1, -1666.6, -2156.2)]
	_bonifraterska_west_body(ring, 11.3, 14.4, Color("#d2c9b7"), roads)
	_bonifraterska_flues(Vector2(-1729.0, -2142.2), Vector2(-1681.9, -2148.5), 8, 14.4, roads)
	_bonifraterska_flues(Vector2(-1671.3, -2149.3), Vector2(-1656.5, -2127.6), 5, 14.4, roads)
	kit_front(Vector2(-1673.5, -2150.4), Vector2(-1664.5, -2151.6))
	_lbox(0.0, 0.0, 2.4, 1.15, _g + 13.87, _g + 15.5, Color("#969797"))
	_face_bonifraterska_west(ring, true, Color("#d2c9b7"))
	_collide(ring)


## The grey decks drain toward the courts from the higher street edges.
func _bonifraterska_deck_at(at: Vector2, deck: float, roads: Array) -> float:
	var distance := INF
	for road: Vector4 in roads:
		var a := Vector2(road.x, road.y)
		var b := Vector2(road.z, road.w)
		distance = minf(distance, at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)))
	return _g + deck - clampf(0.091 * distance, 0.0, 1.05)


func _bonifraterska_west_body(ring: PackedVector2Array, shoulder: float, deck: float, wall: Color, roads: Array) -> void:
	_mode = M_STONE
	var upper := kit_ccw(_largest(Geometry2D.offset_polygon(ring, -0.28, Geometry2D.JOIN_MITER)))
	var coping := Color("#b9b4a9")
	_prism(ring, _g - 1.0, _g + shoulder, wall, wall.darkened(0.13))
	var inner := _ring_out(upper, -0.34)
	var top := PackedVector3Array()
	for point: Vector2 in upper:
		top.append(Vector3(point.x, _bonifraterska_deck_at(point, deck, roads), point.y))
	var floor_y := _g + shoulder
	for i in upper.size():
		var j := (i + 1) % upper.size()
		var out := _out(upper, upper[i], upper[j])
		var normal := Vector3(out.x, 0.0, out.y)
		var a := top[i]
		var b := top[j]
		_quad(Vector3(a.x, floor_y, a.z), Vector3(b.x, floor_y, b.z), b, a, normal, wall)
		var rim := Vector3.UP * 0.30
		var c := Vector3(inner[i].x, a.y, inner[i].y)
		var d := Vector3(inner[j].x, b.y, inner[j].y)
		_quad(a, b, b + rim, a + rim, normal, coping)
		_quad(c, d, d + rim, c + rim, -normal, coping.darkened(0.18))
		_quad(a + rim, b + rim, d + rim, c + rim, Vector3.UP, coping)
	var indices := Geometry2D.triangulate_polygon(upper)
	var uv := Vector2(-1.0, -1.0)
	for i in range(0, indices.size(), 3):
		var a := top[indices[i]]
		var b := top[indices[i + 1]]
		var c := top[indices[i + 2]]
		var normal := (b - a).cross(c - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, c, normal, Color("#656b77"), uv, uv, uv, -1.0)


func _bonifraterska_flues(a: Vector2, b: Vector2, count: int, deck: float, roads: Array) -> void:
	var span := kit_front(a, b)
	for i in count:
		var u := span * float(i) / float(count - 1)
		var main_stack := i % 3 == 1
		var half_depth := 1.15 if main_stack else 0.49
		var rise := 0.75 if main_stack else 0.48
		var seat := _bonifraterska_deck_at(_w(u, 0.0), deck, roads)
		_lbox(u, 0.0, 0.43, half_depth, seat - 0.28, seat + rise,
				Color("#92918a"), M_STONE, Color("#aaa69b"))


# --- Konwiktorska 4, the completed apartment wings beside Polonia (N14) ---

const KONW4_WALL := Color("#e6e3d9")
const KONW4_BASE := Color("#585650")
const KONW4_DECK := Color("#777a79")
const KONW4_ORIGIN := Vector2(-1427.8, -2331.1)
const KONW4_AXIS := Vector2(0.866, -0.5)


func _find_konwiktorska_4() -> void:
	var outline := _tallest_at(Vector2(-1423.0, -2348.0))
	if not outline.is_empty():
		# The mean falls inside the notch of the U, off the built wings.
		_add_site("konwiktorska_4", [outline, _square(_centre(outline), 0.6)])
		sites[-1]["quiet"] = true


func _build_konwiktorska_4(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_prism(ring, _g - 0.9, _g + 3.32, KONW4_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 3.32, _g + 16.3, KONW4_WALL, KONW4_DECK)
	for tier: int in 2:
		kit_front(KONW4_ORIGIN, KONW4_ORIGIN + KONW4_AXIS)
		var height := 20.6 if tier == 0 else 24.1
		var start := 16.3 if tier == 0 else 20.6
		var plan := Rect2(13.0, -28.0, 40.0, 10.1) if tier == 0 else Rect2(25.0, -27.3, 26.0, 7.6)
		var deck := _lrect(plan)
		_prism(deck, _g + start, _g + height, KONW4_WALL, KONW4_DECK)
		_parapet(deck, _g + height, 0.28, KONW4_WALL)
		_face_konwiktorska_4_terrace(deck, start, height)
	_face_konwiktorska_4(ring)
	_collide(site["zone"][0])

func _face_bonifraterska_west(ring: PackedVector2Array, fifteen: bool, wall: Color) -> void:
	var base := Color("#858071") if fifteen else Color("#817c70")
	var frame := Color("#f3eee4")
	var glass := Color("#535c65")
	var street := {
		0: [0.8, 1, 1, 1, 1, 1, 1, 1, 1, 0.8],
		1: [0.85, 1, 0.85],
		6: [1, 1, 1, 1, -0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	} if fifteen else {
		0: [0.8, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.8],
		1: [0.8, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		3: [1, 1, 1],
		4: [0.8, 1, 0.8],
		8: [1, 1],
	}
	var court := {2: 8, 4: 16} if fifteen else {6: 7, 7: 15}
	var rows := [_g + 1.43, _g + 4.59, _g + 7.78]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		if not street.has(i) and not court.has(i):
			continue
		kit_night("flats_warm", 14.4)
		kit_flat(6.1)
		_kquad(0.07, span - 0.07, _g - 0.28, _g + 0.91, 0.026, base)
		kit_shade(0.09, span - 0.09, _g + (11.3 if fifteen else 11.2), 0.21, wall)
		if street.has(i):
			var columns := kit_rhythm(0.45, span - 0.45, street[i])
			var skip: Array[Vector2i] = []
			if fifteen and i == 6:
				skip.append(Vector2i(2, 0))
				kit_face(0.027)
				kit_shopfront(columns[2], _g + 0.19, _g + 2.38, 1.24, base.darkened(0.26), glass, base)
				kit_face(0.0)
			kit_casements(columns, rows, 1.68, 0.66, frame, glass, Bars.TEE, true, Color.TRANSPARENT, skip)
			kit_face(-0.28)
			kit_casements(columns, [_g + 11.69], 1.32, 0.64, frame, glass, Bars.MULLION, false)
			continue
		var columns := _spread(0.85, span - 0.85, court[i])
		var entrances := [float(columns.pop_at(2))]
		if not fifteen and i == 7:
			entrances.append(float(columns.pop_at(9)))
		for u: float in entrances:
			kit_stair_strip(u, _g + 2.76, _g + 10.57, 0.42, frame, glass, 2.65)
			kit_face(-0.28)
			kit_stair_strip(u, _g + 11.64, _g + 12.95, 0.42, frame, glass, 2.65)
			kit_face(0.0)
			kit_lobby(u - 0.58, u + 0.58, 2.55, Color("#9f845d"))
		kit_panes(columns, rows, 1.35, 1.62, glass)
		kit_face(-0.28)
		kit_panes(columns, [_g + 11.70], 1.24, 1.28, glass)


func _face_konwiktorska_4(ring: PackedVector2Array) -> void:
	var frame := Color("#35383a")
	var glass := Color("#4e565e")
	var rail := Color("#424448")
	var fronts := {
		0: [1, 1, 1, 0.9, 1],
		4: [1.1, 1],
		6: [0.95],
		8: [1.2],
		10: [1, 1],
		11: [1.15, 0.8, 1, 1.15, 0.8],
		17: [1.3, 1, -0.55, 1.08, 1.25, 1, 1.25],
		21: [0.8, 1.2, 0.85, 1.15, 0.8],
		22: [1, 1.05, 0.9, 1],
	}
	var rows := [_g + 4.04, _g + 7.20, _g + 10.37, _g + 13.55]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		if span < 4.4 and not fronts.has(i):
			continue
		kit_night("flats_warm", 16.3)
		kit_flat(6.0)
		var columns: Array = kit_rhythm(0.47, span - 0.47, fronts[i]) if fronts.has(i) else _spread(0.88, span - 0.88, maxi(1, roundi(span / 3.6)))
		for y: float in rows:
			kit_shade(0.08, span - 0.08, y - 0.48, 0.16, KONW4_WALL)
		if i in [11, 17, 21]:
			for index in columns.size():
				var wide := index % 3 != 1
				for y: float in rows:
					if i == 17 and index in [2, 4]:
						var u := float(columns[index])
						kit_casement(u, y - 0.36, 2.42, 0.82, frame, glass, Bars.MULLION, false)
						kit_face(0.025)
						kit_balcony_run(u - 1.18, u + 1.18, y - 0.37, Rail.SCREEN, rail, KONW4_WALL, 1.22)
						kit_face(0.0)
					elif wide:
						kit_french_balcony(columns[index], y - 0.38, 2.46, 0.85, frame, rail, glass)
					else:
						kit_casement(columns[index], y, 1.91, 0.53, frame, glass, Bars.NONE, false)
			if i == 17:
				var stair := span * 0.348
				kit_face(0.044)
				kit_stair_strip(stair, _g + 3.46, _g + 15.91, 0.42, frame, glass, 3.14)
				kit_face(0.0)
				kit_lobby(span * 0.51 - 1.47, span * 0.51 + 1.47, 2.95, Color("#968466"))
				kit_shopfront(span * 0.30, _g + 0.17, _g + 2.55, 1.9, frame, glass, KONW4_BASE)
			else:
				for at: float in [0.26, 0.70]:
					kit_shopfront(span * at, _g + 0.16, _g + 2.56, 3.08, frame, glass, KONW4_BASE)
		elif i in [4, 8, 10, 14, 20, 22]:
			for index in columns.size():
				var u := float(columns[index])
				if index == 0 and i in [4, 8, 10, 22]:
					for y: float in rows:
						kit_casement(u, y - 0.34, 2.45, 0.75, frame, glass, Bars.MULLION, false)
						kit_face(0.025)
						kit_balcony_run(u - 1.03, u + 1.03, y - 0.35, Rail.SCREEN, rail, KONW4_WALL, 0.96)
						kit_face(0.0)
				else:
					for y: float in rows:
						kit_loggia(u, y - 0.28, 2.35, 0.90, Rail.SCREEN, rail, KONW4_WALL, glass)
		else:
			kit_panes(columns, rows, minf(1.34, span * 0.46), 1.97, glass)


func _face_konwiktorska_4_terrace(deck: PackedVector2Array, floor_y: float, height: float) -> void:
	var frame := Color("#35383a")
	var glass := Color("#4e565e")
	for i in deck.size():
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		var span := kit_front_out(a, b, _out(deck, a, b))
		kit_night("flats_warm", height)
		kit_flat(6.0)
		var bays := _spread(0.8, span - 0.8, maxi(1, roundi(span / 4.0)))
		kit_casements(bays, [_g + floor_y + 0.58], 2.45, 0.79, frame, glass, Bars.MULLION, false)
		kit_ledge(0.14, span - 0.14, _g + height + 0.26, 0.13, Color("#77736a"), 0.024)
# --- Fort Legionów (docs/landmarks/specs/fort_legionow.md) -------------------------------------

func _find_fort_legionow() -> void:
	var redoubt := _landmark("Fort Legionów")
	if redoubt.size() < 3:
		return
	var east := _outline_at(Vector2(-1147.2, -2560.9))
	var south := _outline_at(Vector2(-1191.1, -2539.7))
	_add_site("fort_legionow", [redoubt, east, south])


## The map's cutout preserves the entrance court. The upper deck rises toward the cloth roof.
func _build_fort_legionow(site: Dictionary) -> void:
	var zones: Array = site["zone"]
	var ring := kit_ccw(zones[0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var brick := Color("#a46149")
	var slate := Color("#4a4d57")
	var centre := Vector2(-1182.0, -2576.2)
	var shoulder := PackedVector2Array()
	for point in ring:
		shoulder.append(centre + (point - centre) * 0.67)
	var wall_run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		# Only the two returns and the inner court wall receive the entrance wash.
		if i >= 36 and i < 54:
			kit_flood(FLOOD_WARM)
		_wall(a, b, _g - 1.0, _g + 9.6, _out(ring, a, b), brick, wall_run)
		_flood = false
		wall_run += a.distance_to(b)
	_slope(ring, ring, _g + 9.6, shoulder, _g + 10.6, slate)
	_cap(shoulder, _g + 10.6, slate.lightened(0.035))
	_collide(ring)
	var canvas := Color("#e9e7de")
	var skirt := _circle(centre, 12.0, 24)
	var rise := _circle(centre, 4.8, 24)
	_frustum(skirt, _g + 10.56, rise, _g + 12.4, canvas)
	_pyramid(rise, _g + 12.4, _g + 15.2, canvas)
	for i in range(1, zones.size()):
		_fort_legionow_projection(kit_ccw(zones[i]), centre, brick)
	_fort_legionow_facades(ring, brick)


## Two attached radial volumes descend from the redoubt to the moat.
func _fort_legionow_projection(ring: PackedVector2Array, centre: Vector2, brick: Color) -> void:
	var outward := (_centre(ring) - centre).normalized()
	var top := PackedVector3Array()
	var high := -INF
	var low := INF
	for point in ring:
		var distance := (point - centre).dot(outward)
		high = maxf(high, distance)
		low = minf(low, distance)
	for point in ring:
		var distance := (point - centre).dot(outward)
		var y := lerpf(5.4, 2.6, inverse_lerp(low, high, distance))
		top.append(Vector3(point.x, _g + y, point.y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := Vector3(ring[i].x, _g - 1.0, ring[i].y)
		var b := Vector3(ring[j].x, _g - 1.0, ring[j].y)
		var out := _out(ring, ring[i], ring[j])
		_quad(a, b, top[j], top[i], Vector3(out.x, 0.0, out.y), brick)
	var triangles := Geometry2D.triangulate_polygon(ring)
	var roof_normal := Vector3(outward.x * 2.8, high - low, outward.y * 2.8).normalized()
	for i in range(0, triangles.size(), 3):
		_tri(top[triangles[i]], top[triangles[i + 1]], top[triangles[i + 2]], roof_normal,
				Color("#946253"), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_collide(ring)


## Groups of arches follow the short tangent chords. The two traverses break the rhythm.
func _fort_legionow_facades(ring: PackedVector2Array, brick: Color) -> void:
	var frames := Color("#d5cbbb")
	var accent := Color("#6c4237")
	var glass := Color("#454847")
	var outer_groups := [[0, 1, 2], [4, 5, 6], [8, 9, 10], [15, 16, 17],
			[19, 20, 21], [25, 26, 27], [29, 30, 31], [33, 34, 35]]
	for group: Array in outer_groups:
		for j in group.size():
			var i: int = group[j]
			var a := ring[i]
			var b := ring[i + 1]
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_night("public_dark", 9.6)
			var rhythm := [1.0] if j != 2 else [1.0, -0.22]
			var u: float = kit_rhythm(0.30, width - 0.30, rhythm)[0]
			kit_tenement_window(u, _g + 5.25, 1.52, 0.64, frames, accent,
					Head.ARCH, glass, Bars.MULLION)
			if j != 1:
				kit_panes([u], [_g + 2.0], 0.47, 0.65, glass, 0.06)
			kit_shade(0.12, width - 0.12, _g + 9.46, 0.17, brick)
	# The gate sits below the canvas on the short ends of the curved court wall.
	for i: int in [36, 37, 39, 50, 52, 53]:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 9.6)
		kit_casements(kit_rhythm(0.5, width - 0.5, [1, 1]), [_g + 5.5],
				1.42, 0.44, frames, glass, Bars.MULLION, false)
		if i == 39:
			kit_gateway(width * 0.53, _g + 0.11, 2.72, 1.36, accent)
			kit_lobby(width * 0.53 - 0.66, width * 0.53 + 0.66, 2.15, Color("#af916b"))


# --- Mazowieckie Biuro Planowania Regionalnego, the 86 m slab (F, 2026-12-20) -----------------
# Spec docs/landmarks/specs/mbpr.md. One concrete-panel slab of the 1970s, 86 x 15.6 m, long axis
# 14.4 degrees off north: the main block (51 m), a stair core between it and the south block that
# stands 3 m higher and keeps its west face 1.7 m back behind two dark slits, and the south block
# (48 m). OpenStreetMap maps it twice (a 51 m ring of 18 corners and a 54 m ring of 8 corners
# standing inside it), so the old city drew the 54 m box poking 3 m out of the 51 m roof with
# doubled walls: the "staircase". The site replaces both rings with one set of blocks cut from the
# big ring, so the mapped notches (the east recess of the main block, the core's west step) stay.

const MBPR_AT_MAIN := Vector2(-1432.0, -755.0)
const MBPR_AT_CORE := Vector2(-1427.0, -722.0)
const MBPR_AXIS := Vector2(0.2495, 0.9684)  ## north end to south end, in plan
const MBPR_WALL := Color("#b9bbc0")
const MBPR_WALL_CORE := Color("#cdced0")
const MBPR_BAND := Color("#9fa2a8")
const MBPR_BASE := Color("#7f8187")
const MBPR_ROOF := Color("#5c5f64")
const MBPR_GLASS := Color("#2f3a45")
const MBPR_SHOP := Color("#46606c")
const MBPR_END := Color("#e3e4e5")
const MBPR_MAIN_TOP := 51.0
const MBPR_CORE_TOP := 54.0
const MBPR_SOUTH_TOP := 48.0
const MBPR_BASE_H := 4.2
const MBPR_FLOOR := 3.0


func _find_mbpr() -> void:
	var big := _outline_at(MBPR_AT_MAIN)
	var core := _outline_at(MBPR_AT_CORE)
	if big.is_empty() or core.is_empty():
		return
	_add_site("mbpr", [big, core])


## The slab's local frame: u runs north to south along the axis, v to the west.
func _mbpr_frame() -> void:
	var o := Vector2(-1427.0, -723.0)
	kit_front(o, o + MBPR_AXIS * 10.0)


## The part of `ring` between two u of the slab's frame.
func _mbpr_band(ring: PackedVector2Array, u0: float, u1: float) -> PackedVector2Array:
	var box := PackedVector2Array([_w(u0, -30.0), _w(u1, -30.0), _w(u1, 30.0), _w(u0, 30.0)])
	var cut := Geometry2D.intersect_polygons(ring, kit_ccw(box))
	var best := PackedVector2Array()
	var area := 0.0
	for c: PackedVector2Array in cut:
		var a := absf(_poly_area(c))
		if a > area:
			area = a
			best = c
	return kit_ccw(best)


func _poly_area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


func _build_mbpr(site: Dictionary) -> void:
	var parts: Array = site["zone"]
	var big: PackedVector2Array = parts[0]
	_mbpr_frame()
	_g = _ground_under(big)
	_mode = M_STONE
	var blocks: Array = [
		[_mbpr_band(big, -44.0, 11.95), MBPR_MAIN_TOP, MBPR_WALL, 17],
		[_mbpr_band(big, 11.95, 21.35), MBPR_CORE_TOP, MBPR_WALL_CORE, 18],
		[_mbpr_band(big, 21.35, 44.0), MBPR_SOUTH_TOP, MBPR_WALL, 16],
	]
	for blk: Array in blocks:
		var ring: PackedVector2Array = blk[0]
		if ring.size() < 3:
			continue
		var top: float = _g + float(blk[1])
		var wall: Color = blk[2]
		# Shop floor in a darker skin, then the panel storeys over it; only the top has a cap.
		_prism(ring, _ground_under(ring) - 0.9, _g + MBPR_BASE_H, MBPR_BASE, Color.TRANSPARENT)
		_prism(ring, _g + MBPR_BASE_H, top, wall, MBPR_ROOF)
		_collide(ring)
	for blk: Array in blocks:
		var ring: PackedVector2Array = blk[0]
		if ring.size() < 3:
			continue
		_mbpr_fronts(ring, _g + float(blk[1]), int(blk[3]), blk[0] == blocks[1][0])
	# Roof plant: air-handling boxes in two rows on the main block, a lift head on the core.
	_mbpr_frame()
	for u: float in _spread(-38.0, 8.0, 9):
		_lbox(u, 2.4, 1.1, 0.9, _g + MBPR_MAIN_TOP, _g + MBPR_MAIN_TOP + 1.5, MBPR_BAND)
		_lbox(u + 1.7, -2.6, 0.9, 0.8, _g + MBPR_MAIN_TOP, _g + MBPR_MAIN_TOP + 1.2, MBPR_BAND)
	_lbox(16.6, 1.6, 3.0, 2.6, _g + MBPR_CORE_TOP, _g + MBPR_CORE_TOP + 2.6, MBPR_WALL_CORE)
	for u: float in _spread(25.0, 40.0, 5):
		_lbox(u, 0.8, 1.0, 0.9, _g + MBPR_SOUTH_TOP, _g + MBPR_SOUTH_TOP + 1.3, MBPR_BAND)


## Windows, floor bands and the shop floor on every long edge; end walls stay nearly blank.
func _mbpr_fronts(ring: PackedVector2Array, top: float, _floors: int, is_core: bool) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var run := a.distance_to(b)
		if run < 2.5:
			continue
		var out := _out(ring, a, b)
		var along := absf((b - a).normalized().dot(MBPR_AXIS))
		var width := kit_front_out(a, b, out)
		kit_night("office_rows", top)
		if along < 0.8:
			# An end wall (Street View, south end): blank white render over the shop floor with one
			# narrow dark window slit up the storeys, off centre; a step in the outline stays plain.
			var mid_u := ((a + b) * 0.5 - Vector2(-1427.0, -723.0)).dot(MBPR_AXIS)
			if run > 8.0 and (absf(mid_u) > 40.0 or is_core):
				var y0 := _g + MBPR_BASE_H
				if is_core:
					# The core shows only what stands over its lower neighbour.
					y0 = _g + (MBPR_MAIN_TOP if mid_u < 16.0 else MBPR_SOUTH_TOP)
				kit_panes([width * 0.5], [y0], width - 0.5, top - y0 - 0.4, MBPR_END, 0.03, false)
				if not is_core:
					kit_panes([width * 0.3], [y0 + 2.0], 0.7, top - y0 - 4.0, MBPR_GLASS, 0.06, false)
			continue
		var bays := maxi(2, roundi((width - 2.6) / 3.6))
		var cols := kit_rhythm(1.3, width - 1.3, _mbpr_ones(bays))
		var rows: Array = []
		var y := _g + MBPR_BASE_H + 0.95
		while y + 1.4 < top - 0.2:
			rows.append(y)
			y += MBPR_FLOOR
		if is_core:
			# The stair core: pale concrete with two dark full-height slits, no window grid.
			kit_panes([width * 0.4, width * 0.6], [_g + MBPR_BASE_H], 0.45,
					top - _g - MBPR_BASE_H - 0.6, MBPR_GLASS, 0.05, true)
		else:
			kit_panes(cols, rows, 2.3, 1.35, MBPR_GLASS)
			var by := _g + MBPR_BASE_H + MBPR_FLOOR * 0.55
			while by < top - 0.5:
				kit_shade(0.0, width, by, 0.5, MBPR_BAND)
				by += MBPR_FLOOR * 2.0
		# Shop floor: wide dark glazing in bays, a pale fascia over it.
		var shops := kit_rhythm(2.6, width - 2.6, _mbpr_ones(maxi(2, roundi((width - 5.2) / 5.0))))
		kit_panes(shops, [_g + 0.45], 3.6, 2.9, MBPR_SHOP, 0.06)
		kit_shade(0.0, width, _g + MBPR_BASE_H, 0.35, MBPR_WALL)


func _mbpr_ones(n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(1)
	return out
