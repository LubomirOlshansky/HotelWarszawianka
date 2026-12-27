extends "res://scripts/landmarks/shared.gd"
## Miodowa. Plans use the mapped wall vertices. Heights are relative to the
## lowest terrain sample on each footprint, including on the flat test map.

const MZ_GLASS := Color("#50606a")
const MZ_TRIM := Color("#f5f1e6")
const MZ_STONE := Color("#bcb8ab")
const MZ_COPPER := Color("#93b98a")
const MZ_SHADE := Color("#5f8f7c")
const MZ_WHITE := Color("#efece2")
const MZ_PAC := Color("#ece8dc")
const MZ_BAND := Color("#d9d3c4")
const MZ_MINT := Color("#a9d5cf")
const MZ_SAGE := Color("#8ccbb0")
const MZ_RED := Color("#cc7362")
const MZ_OCHRE := Color("#e2cf9f")
const MZ_GREEN := Color("#8fc08c")


func _build_miodowa_zachod(site: Dictionary) -> void:
	var p: PackedVector2Array = site.get("outline", site["zone"][0])
	_g = _ground_under(p)
	_mode = M_STONE
	kit_night("office_rows")
	if site["key"] != "paca":
		_collide(p)
	match site["key"]:
		"paca":
			_mz_paca(p)
		"chodkiewicz":
			_mz_chodkiewicz(p)
		"church_bazylianie":
			kit_night("flats_warm")
			_mz_bazylianie(p)
		"church_cerkiew":
			_mz_cerkiew(p)
		"church_kapucyni":
			_mz_kapucyni(p)
		"church_kapucyni_klasztor":
			kit_night("flats_warm")
			_mz_klasztor(p)


func _mz_at(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## Each wall corner drains from one point on the ridge. Repeated points
## make hips. A skew quadrilateral is two independently lit triangles.
func _mz_roof(ring: PackedVector2Array, e: float, h: float, a: Vector2, b: Vector2,
		ends: Array, metal: Color, spacing := 0.0, shade := Color.TRANSPARENT) -> void:
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var c := a if i in ends else b
		var d := a if j in ends else b
		var col := shade if shade.a > 0.0 and _out(ring, ring[i], ring[j]).y < -0.2 else metal
		var edge := (ring[j] - ring[i]).normalized()
		if spacing > 0.0 and absf(edge.cross(d - c)) < 0.04:
			var u := _local(ring[i])
			var v := _local(ring[j])
			var s := _local(c)
			var t := _local(d)
			kit_seamed_pitch(_mz_at(u, e), _mz_at(v, e), _mz_at(s, h), _mz_at(t, h), col, spacing)
		else:
			_mz_pitch(_mz_at(ring[i], e), _mz_at(ring[j], e), _mz_at(c, h), col)
			if c != d:
				_mz_pitch(_mz_at(ring[j], e), _mz_at(d, h), _mz_at(c, h), col)


func _mz_pitch(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1, -1)
	_tri(a, b, c, -n if n.y < 0.0 else n, col, uv, uv, uv, -1.0)


func _mz_edge(p: PackedVector2Array, i: int) -> float:
	var j := (i + 1) % p.size()
	return kit_front_out(p[i], p[j], _out(p, p[i], p[j]))


func _mz_course(lo: float, hi: float, y: float, h: float, col: Color, depth := 0.24) -> void:
	kit_ledge(lo, hi, y, h, col, depth)
	# Trim the underside at the ends where two ledges turn a concave corner.
	var bevel := minf(depth * 0.52, (hi - lo) * 0.24)
	_soffit(_lpoly([[lo, _face], [hi, _face], [hi - bevel, _face + depth],
			[lo + bevel, _face + depth]]), y, col.darkened(0.14))


func _mz_eave(w: float, e: float, col := MZ_TRIM) -> void:
	_mz_course(0.04, w - 0.04, e - 0.36, 0.28, col)
	_kquad(0.0, w, e - 0.55, e - 0.36, 0.05, col.darkened(0.1))


## Lighter treatment for the returns and the cloister. The full surround
## is reserved for the public fronts.
func _mz_rows(w: float, e: float, floors: int, bays := 0, attic := false, door := -1) -> void:
	var count := bays if bays > 0 else maxi(1, floori(w / 3.05))
	var dy := (e - _g - 0.55) / floors
	for i in count:
		var u := w * (i + 0.5) / count
		for k in floors:
			var y := _g + dy * (k + 0.3)
			if k == 0 and i == door:
				kit_door(u, _g, dy * 0.86, 0.85, MZ_STONE, PAL_OAK)
			elif k == floors - 1 and attic:
				kit_casement(u, e - 2.63, 1.26, 0.57, MZ_TRIM, MZ_GLASS, Bars.MULLION, false)
			else:
				kit_casement(u, y, dy * 0.5, 0.63, MZ_BAND, MZ_GLASS, Bars.TEE)
	_mz_eave(w, e)


func _mz_oval(u: float, y: float, ru: float, ry: float, v: float, col: Color) -> void:
	for i in 16:
		var t := TAU * i / 16.0
		var s := t + TAU / 16.0
		_ktri(u, y, u + ru * cos(t), y + ry * sin(t), u + ru * cos(s), y + ry * sin(s), v, col)


## A barrel hood runs back into the roof. Its round-headed casement is
## set into a smaller concentric arch.
func _mz_lucarne(u: float, v: float, y: float, col: Color, depth: float) -> void:
	var spring := y + 1.05
	var at := _w(u, v)
	_arch_panel(at, _a, _b, 0.97, y - 0.36, spring, col, 0.0, M_STONE)
	kit_round_window(at + _b * 0.015, _a, _b, y + 0.14, spring, 0.54, MZ_TRIM, MZ_GLASS, 0.15)
	_kquad(u - 0.04, u + 0.04, y + 0.14, spring + 0.52, v + 0.14, MZ_BAND)
	for sign_x: float in [-1.0, 1.0]:
		var p := at + _a * sign_x * 0.97
		_wall(p, p - _b * depth, y - 0.36, spring, _a * sign_x, col.darkened(0.12))
	for i in 4:
		var t := PI * i / 4.0
		var s := t + PI / 4.0
		var a := _mz_at(at + _a * (cos(t) * 0.97), spring + sin(t) * 0.97)
		var b := _mz_at(at + _a * (cos(s) * 0.97), spring + sin(s) * 0.97)
		var n := _mz_at(_a * cos((t + s) * 0.5), sin((t + s) * 0.5))
		var run := _mz_at(_b * depth, 0.0)
		_quad(a, b, b - run, a - run, n, col.lightened(0.07))


func _mz_chodkiewicz(p: PackedVector2Array) -> void:
	var wall := Color("#ebe6d6")
	var metal := Color("#9cc488")
	var pilaster := Color("#e2d6b0")
	var e := _g + 14.35
	kit_front(p[0], p[6])
	_prism(p, _g - 0.6, e, wall, Color.TRANSPARENT)
	# The shallow returns on both faces carry cross pitches. The end
	# beside the pavilion has a two-metre notch at the back.
	var ridge_l := _w(8.6, 8.45)
	var ridge_r := _w(32.3, 8.45)
	var pan := PackedVector2Array([p[0], p[6], p[8], p[13], p[14], p[15]])
	_mz_roof(pan, e, _g + 20.55, ridge_l, ridge_r, [0, 3, 4, 5], metal, 0.89)
	for u: float in [11.3, 30.8]:
		kit_chimney(u, 8.7, _g + 19.5, 2.24, wall, 0.83, MZ_STONE)
	for block: Array in [[0, 1, 5], [2, 4, 3], [5, 6, 4]]:
		var width := kit_front(p[block[1]], p[block[0]])
		var n: int = block[2]
		var mid := n == 3
		if mid:
			kit_face(0.32)
			kit_wall(0.0, width, _g - 0.6, e, wall)
		_mz_course(0, width, _g + 0.74, 0.28, MZ_STONE, 0.13)
		_mz_course(0, width, _g + 5.05, 0.37, MZ_BAND)
		_mz_course(0, width, _g + 11.27, 0.23, pilaster)
		kit_cornice(0.43, width - 0.43, e - 0.37, MZ_TRIM, 0.37, 0.44)
		_soffit(_lrect(Rect2(-0.07, _face + 0.14, width + 0.14, 0.3)), e - 0.37, MZ_BAND)
		for u: float in _spread(0, width, n):
			if mid and absf(u - width * 0.5) < 0.1:
				kit_door(u, _g, 4.65, 1.24, MZ_STONE, Color("#533929"), true)
			else:
				kit_casement(u, _g + 1.54, 2.67, 0.73, MZ_TRIM, MZ_GLASS, Bars.TEE, true, MZ_BAND)
			kit_casement(u, _g + 5.86, 4.12, 0.84, MZ_TRIM, MZ_GLASS, Bars.GRID, true, MZ_STONE)
			_mz_course(u - 1.1, u + 1.1, _g + 10.25, 0.24, MZ_TRIM)
			kit_casement(u, _g + 12.03, 1.31, 0.64, MZ_TRIM, MZ_GLASS, Bars.MULLION, true, pilaster)
		for k in n + 1:
			var axis := clampf(width * k / n, 0.38, width - 0.38)
			kit_pilaster(axis, _g + 5.42, _g + 11.27, pilaster, 0.57, 0.19)
			if mid:
				kit_column(axis, 1.89, _g - 0.6, _g + 5.58, MZ_TRIM, 0.32)
		if mid:
			_collide(_lrect(Rect2(0.0, 0.0, width, 2.2)))  # the columns and the balcony over the door
			var c := width * 0.5
			kit_balcony(c, _g + 5.78, c + 0.06, Balcony.IRON, PAL_IRON, MZ_TRIM, 2.09)
			_soffit(_lrect(Rect2(-0.06, 0.33, width + 0.12, 2.09)), _g + 5.52, MZ_BAND)
			kit_face(-6.4)
			kit_pediment(c, c + 0.04, e, 3.98, MZ_TRIM, metal, 7.1, wall.darkened(0.035), 0.29)
			_mz_oval(c, e + 1.65, 1.02, 0.74, 0.77, MZ_STONE)
			_mz_oval(c, e + 1.65, 0.79, 0.52, 0.81, MZ_GLASS)
	for edge: int in [8, 10, 12, 15]:
		var width := _mz_edge(p, edge)
		_mz_rows(width, e, 3, 4 if edge != 10 else 3, true)
		var bays := 3 if edge == 10 else 4
		for j in bays + 1:
			kit_pilaster(clampf(width * j / bays, 0.43, width - 0.43), _g + 5.4, _g + 11.2, pilaster)
		if edge == 10:
			kit_face(-4.0)
			kit_pediment(width * 0.5, width * 0.5, e, 2.45, wall, metal, 4.08)
		elif edge != 15:
			for u: float in _spread(2.6, width - 2.6, 2):
				_mz_lucarne(u, -2.0, e + 1.48, metal, 3.35)
	_mz_rows(kit_front(p[8], p[6]), e, 3, 5, true)


# Basilian monastery. Two short, unequal returns wrap the church.
func _mz_bazylianie(p: PackedVector2Array) -> void:
	var e := _g + 17.45
	var w := kit_front(p[5], p[4])
	var front := PackedVector2Array([p[5], p[4], p[3], p[2], p[11], p[10], p[7], p[6]])
	_prism(front, _g - 0.6, e, MZ_WHITE, Color.TRANSPARENT)
	_mz_roof(front, e, _g + 20.48, _w(3.6, -3.55), _w(w - 3.6, -3.55),
			[0, 5, 6, 7], MZ_COPPER, 0.0, MZ_SHADE)
	var c := w * 0.5
	kit_cornice(0.45, w - 0.45, e - 0.39, MZ_TRIM, 0.39, 0.54)
	_soffit(_lrect(Rect2(0, 0.14, w, 0.4)), e - 0.39, MZ_BAND)
	_mz_course(0, w, _g + 0.64, 0.36, MZ_STONE, 0.16)
	_mz_course(0, w, _g + 5.62, 0.32, MZ_BAND)
	_mz_course(0, w, _g + 12.94, 0.22, MZ_BAND)
	# Nine axes. On each side the last bay before the giant order is a door.
	var axes := kit_rhythm(0, w, [4, 4, 4, 5, 5, 5, 4, 4, 4])
	for j in axes.size():
		var u := axes[j]
		if j in [2, 6]:
			kit_door(u, _g, 4.97, 1.17, MZ_STONE, Color("#69262a"), true)
			_kquad(u - 0.04, u + 0.04, _g, _g + 3.8, 0.11, PAL_IRON)
			_mz_course(u - 1.52, u + 1.52, _g + 5.3, 0.21, MZ_TRIM, 0.4)
		else:
			kit_casement(u, _g + 1.64, 3.0, 0.86, MZ_TRIM, MZ_GLASS, Bars.GRID, true, MZ_STONE)
			_mz_course(u - 1.13, u + 1.13, _g + 4.97, 0.19, MZ_STONE)
		kit_casement(u, _g + 6.78, 4.35, 0.96, MZ_TRIM, MZ_GLASS, Bars.GRID, true, MZ_STONE)
		_mz_course(u - 1.18, u + 1.18, _g + 6.46, 0.18, MZ_STONE)
		_mz_course(u - 1.35, u + 1.35, _g + 11.53, 0.26, MZ_STONE, 0.39)
		kit_casement(u, _g + 14.06, 1.58, 0.76, MZ_TRIM, MZ_GLASS, Bars.TEE, true, MZ_STONE)
	for dx: float in [-7.55, -2.52, 2.52, 7.55]:
		kit_pilaster(c + dx, _g + 1.0, e - 0.89, MZ_BAND, 1.06, 0.28)
		_mz_course(c + dx - 0.72, c + dx + 0.72, e - 1.02, 0.24, MZ_TRIM, 0.43)
	kit_face(-3.44)
	kit_pediment(c, 8.53, e, 2.79, MZ_TRIM, MZ_COPPER, 3.95, MZ_WHITE.darkened(0.04), 0.3)
	kit_face(0.0)
	for u: float in [5.65, 9.32, w - 9.32, w - 5.65]:
		_mz_lucarne(u, -0.83, e + 0.72, MZ_COPPER, 2.6)
	# The high white band at the change in roof level. Its ends step
	# down onto the side pitches, leaving the hall's hip visible behind.
	for stage: Array in [[11.0, 22.95, 7.6], [9.35, 26.85, 6.76]]:
		var r: float = stage[0]
		var h: float = _g + stage[1]
		var v: float = -stage[2]
		_lbox(c, v, r, 1.17, e - 0.26, h, MZ_WHITE, M_STONE, MZ_COPPER)
		kit_face(v + 1.17)
		_mz_course(c - r, c + r, h - 0.57, 0.4, MZ_TRIM, 0.35)
		_kquad(c - r, c + r, h - 0.92, h - 0.64, _face + 0.055, MZ_BAND)
	kit_face(0.0)
	var cut := p[2].lerp(p[1], 0.68)
	var cut_in := p[11].lerp(p[0], 0.735)
	var annex := PackedVector2Array([cut, p[1], p[0], cut_in])
	var left := PackedVector2Array([p[7], p[8], p[9], p[10]])
	var right := PackedVector2Array([p[2], cut, cut_in, p[11]])
	for wing: PackedVector2Array in [left, right, annex]:
		var low := wing == annex
		var top := _g + (4.55 if low else 16.54)
		var a := wing[0].lerp(wing[3], 0.5)
		var b := wing[1].lerp(wing[2], 0.5)
		_prism(wing, _g - 0.6, top, MZ_WHITE, Color.TRANSPARENT)
		_mz_roof(wing, top, top + (0.75 if low else 3.75), a.lerp(b, 0.26), a.lerp(b, 0.74),
				[0, 3], MZ_COPPER, 0.0, MZ_SHADE)
		for edge in [0, 1]:
			_mz_rows(_mz_edge(wing, edge), top, 1 if low else 3, 0, not low)
	for edge in [1, 7]:
		_mz_rows(_mz_edge(front, edge), e, 3, 2, true)


func _mz_cerkiew(p: PackedVector2Array) -> void:
	var e := _g + 20.95
	_prism(p, _g - 0.6, e, MZ_WHITE, Color.TRANSPARENT)
	var axis := p[6].lerp(p[7], 0.5)
	var back := p[2].lerp(p[3], 0.5)
	kit_front(p[6], p[7])
	_mz_roof(p, e, _g + 27.46, axis.lerp(back, 0.15), axis.lerp(back, 0.65),
			[6, 7], MZ_COPPER, 1.26, MZ_SHADE)
	# Raised seam over the ridge and a small cross on the street end.
	var ridge := axis.lerp(back, 0.15)
	var length := kit_front(ridge, axis.lerp(back, 0.65))
	_lbox(length * 0.5, 0, length * 0.5, 0.15, _g + 27.23, _g + 27.57, MZ_SHADE)
	_mz_cross(0.35, 0, _g + 27.45, 1.86)
	for i in 6:
		var w := _mz_edge(p, i)
		_mz_eave(w, e)
		_mz_course(0.1, w - 0.1, e - 1.36, 0.19, MZ_BAND)
		var n := 3 if w > 12 else 1
		for u: float in _spread(0.0, w, n):
			var hw := minf(1.07, w * 0.21)
			kit_round_window(_w(u, 0), _a, _b, _g + 9.9, _g + 16.16, hw, MZ_STONE, MZ_GLASS)
			_kquad(u - 0.048, u + 0.048, _g + 9.9, _g + 16.16 + hw, 0.13, MZ_BAND)
			for y: float in [12.9, 15.9]:
				_kquad(u - hw, u + hw, _g + y, _g + y + 0.08, 0.16, MZ_TRIM)
		for u: float in [0.39, w - 0.39]:
			kit_pilaster(u, _g + 0.95, e - 1.36, MZ_BAND, 0.58, 0.16)
		_mz_course(0.0, w, _g + 0.63, 0.32, MZ_STONE, 0.13)


func _mz_cross(u: float, v: float, y: float, h: float) -> void:
	_lbox(u, v, 0.066, 0.06, y, y + h, PAL_IRON)
	_lbox(u, v, h * 0.25, 0.1, y + h * 0.62, y + h * 0.62 + 0.124, PAL_IRON)


# Capuchins. The nave stops well short of the monastery. The outer
# aisle, side chapels and west end have independent lower roof lines.
func _mz_kapucyni(p: PackedVector2Array) -> void:
	kit_front(p[28], p[9])
	var e := _g + 17.0
	var low := _g + 10.25
	var c := 9.27
	var end := 20.48
	var nave := PackedVector2Array([p[1], p[6], _w(15.32, end), _w(3.22, end)])
	var nave_front := _w(c, -0.59)
	var nave_back := _w(c, end)
	var inner := _w(18.05, 31.55)
	var west := _w(-0.14, 31.84)
	var west_roof := PackedVector2Array([_w(3.22, 25.65), _w(15.32, 25.65),
			_w(15.32, 31.81), p[14], _w(3.22, 31.85)])
	var choir := _lrect(Rect2(3.22, end, 12.1, 5.17))
	var aisles := [PackedVector2Array([p[28], p[0], _w(3.22, 31.85), west]),
			PackedVector2Array([p[7], p[9], p[10], inner, _w(15.32, 31.81)])]
	var outer := PackedVector2Array([p[10], p[12], p[13], inner])
	var chapels := [PackedVector2Array([p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20]]),
			PackedVector2Array([p[19], p[18], p[17], p[16], p[15], west])]
	_prism(nave, _g - 0.6, e, MZ_OCHRE, Color.TRANSPARENT)
	# Gable ends are vertical, leaving a steep copper slope on either side.
	for i in [0, 2]:
		var a := nave[i]
		var b := nave[i + 1]
		var tip := nave_front if i == 0 else nave_back
		var out := _out(nave, a, b)
		var uv := Vector2(-1, -1)
		_tri(_mz_at(a, e), _mz_at(b, e), _mz_at(tip, e + 5.9), _mz_at(out, 0),
				MZ_RED if i == 0 else MZ_OCHRE, uv, uv, uv, -1.0)
		var k := 3 if i == 0 else 1
		kit_seamed_pitch(Vector3(_local(nave[i]).x, e, _local(nave[i]).y),
				Vector3(_local(nave[k]).x, e, _local(nave[k]).y),
				_mz_at(_local(tip), e + 5.9), _mz_at(_local(nave_back if i == 0 else nave_front), e + 5.9),
				MZ_GREEN, 1.1)
	for side in 2:
		var aisle: PackedVector2Array = aisles[side]
		var u := 3.22 if side == 0 else 15.32
		_prism(aisle, _g - 0.6, low, MZ_OCHRE, Color.TRANSPARENT)
		_mz_lean(aisle, u, low, 0.68)
	_prism(outer, _g - 0.6, low - 2.2, MZ_OCHRE, Color.TRANSPARENT)
	_mz_lean(outer, 18.3, low - 2.2, 0.56)
	for chapel: PackedVector2Array in chapels:
		var h := low - 1.16
		_prism(chapel, _g - 0.6, h, MZ_OCHRE, Color.TRANSPARENT)
		var l := chapel[0].lerp(chapel[1], 0.54)
		var r := chapel[-1].lerp(chapel[-2], 0.54)
		_mz_roof(chapel, h, h + 1.75, l.lerp(r, 0.25), l.lerp(r, 0.75),
				[0, 1, 2, 3] if chapel.size() == 8 else [0, 1], MZ_GREEN.darkened(0.07))
	_prism(west_roof, _g - 0.6, low + 0.04, MZ_OCHRE, Color.TRANSPARENT)
	_mz_roof(west_roof, low + 0.04, low + 2.9, _w(5.1, 27.3), _w(13.25, 27.3),
			[0, 4], MZ_GREEN)
	_prism(choir, _g - 0.6, _g + 15.9, MZ_OCHRE, Color.TRANSPARENT)
	_mz_roof(choir, _g + 15.9, _g + 18.66, _w(5.96, 23), _w(12.6, 23), [0, 3], MZ_GREEN)
	kit_lantern(c, 22.85, _g + 17.56, 5.74, 1.45, MZ_GREEN, MZ_GREEN.darkened(0.14), MZ_GLASS)
	_mz_cross(c, 22.85, _g + 23.2, 1.52)
	for i in [1, 3]:
		var length := _mz_edge(nave, i)
		_mz_eave(length, e)
		for u: float in _spread(0, length, 4):
			kit_round_window(_w(u, 0), _a, _b, low + 2.41, e - 2.14, 0.88, MZ_TRIM, MZ_GLASS)
			_kquad(u - 0.04, u + 0.04, low + 2.41, e - 1.26, 0.13, MZ_BAND)
			_kquad(u - 0.88, u + 0.88, e - 2.22, e - 2.14, 0.16, MZ_BAND)
		for j in 5:
			kit_pilaster(lerpf(0.45, length - 0.45, j / 4.0), low + 1.55, e - 0.57, MZ_TRIM, 0.54)
	_mz_rows(_mz_edge(outer, 1), low - 2.2, 2, 7)
	for i in [13, 14, 15, 17, 19, 23, 27]:
		var length := _mz_edge(p, i)
		for u: float in _spread(0, length, maxi(1, floori(length / 4.5))):
			kit_round_window(_w(u, 0), _a, _b, _g + 2.93, _g + 5.77, 0.76, MZ_TRIM, MZ_GLASS)
	_mz_kap_front(nave, aisles, e, low)


## Lean-to with a high edge against the nave. The triangular returns
## share the rake of the sheet, including on the skew outside aisle.
func _mz_lean(ring: PackedVector2Array, u: float, e: float, slope: float) -> void:
	var top: Array[Vector3] = []
	for q in ring:
		var y := e + maxf(0.0, 3.35 - absf(_local(q).x - u)) * slope
		top.append(_mz_at(q, y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var n := _mz_at(_out(ring, ring[i], ring[j]), 0.0)
		var a := _mz_at(ring[i], e)
		var b := _mz_at(ring[j], e)
		var uv := Vector2(-1, -1)
		if top[i].y > e + 0.002:
			_tri(a, b, top[i], n, MZ_OCHRE, uv, uv, uv, -1.0)
		if top[j].y > e + 0.002:
			_tri(top[i], b, top[j], n, MZ_OCHRE, uv, uv, uv, -1.0)
	for i in range(1, ring.size() - 1):
		_mz_pitch(top[0], top[i], top[i + 1], MZ_GREEN)


func _mz_kap_front(nave: PackedVector2Array, aisles: Array, e: float, low: float) -> void:
	var w := _mz_edge(nave, 0)
	var c := w * 0.5
	_kquad(0.0, w, _g - 0.6, e, 0.04, MZ_RED)
	for i in 4:
		var r := 3.9 - i * 0.14
		_lbox(c, 3.25 - i * 0.71, r, 0.36, _g - 0.6, _g + 0.4 + i * 0.23, MZ_STONE)
	kit_face(0.04)
	for dx: float in [-5.18, -2.65, 2.65, 5.18]:
		_mz_course(c + dx - 0.8, c + dx + 0.8, _g - 0.6, 2.51, MZ_BAND, 0.56)
		kit_pilaster(c + dx, _g + 1.91, e - 1.73, MZ_TRIM, 1.19, 0.39)
		_mz_course(c + dx - 0.82, c + dx + 0.82, e - 2.03, 0.26, MZ_TRIM, 0.54)
	kit_door(c, _g + 1.02, 4.55, 1.16, MZ_STONE, PAL_DARK_DOOR, true)
	for dx: float in [-1.48, 1.48]:
		kit_pilaster(c + dx, _g + 1.09, _g + 5.86, MZ_STONE, 0.39, 0.32)
	_mz_course(c - 1.95, c + 1.95, _g + 5.92, 0.34, MZ_STONE, 0.51)
	kit_round_window(_w(c, 0.06), _a, _b, _g + 7.41, _g + 12.63, 1.29, MZ_TRIM, MZ_GLASS, 0.32)
	_kquad(c - 0.06, c + 0.06, _g + 7.41, _g + 13.89, 0.19, MZ_BAND)
	for y: float in [9.43, 11.06, 12.63]:
		_kquad(c - 1.29, c + 1.29, _g + y, _g + y + 0.09, 0.23, MZ_BAND)
	kit_balcony(c, _g + 7.36, 1.73, Balcony.STONE, MZ_TRIM, MZ_STONE, 0.95)
	_mz_course(-0.15, w + 0.15, e - 1.73, 0.36, MZ_TRIM, 0.58)
	kit_cornice(0.12, w - 0.12, e - 0.53, MZ_TRIM, 0.53, 0.78)
	_soffit(_lrect(Rect2(-0.38, 0.18, w + 0.76, 0.64)), e - 0.53, MZ_BAND)
	kit_pediment(c, c + 0.27, e, 5.98, MZ_TRIM, MZ_GREEN, 0.55, MZ_RED, 0.45)
	_mz_oval(c, e + 2.27, 1.22, 0.94, 0.66, MZ_TRIM)
	_mz_oval(c, e + 2.27, 0.94, 0.69, 0.7, MZ_BAND)
	_lbox(c, 0.1, 0.38, 0.46, e + 5.5, e + 6.56, MZ_TRIM)
	_mz_cross(c, 0.11, e + 6.56, 1.91)
	for side in 2:
		var width := _mz_edge(aisles[side], 0)
		_kquad(0.0, width, _g - 0.6, low, 0.052, MZ_RED)
		kit_round_window(_w(width * 0.5, 0.07), _a, _b, _g + 3.21, _g + 6.73, 0.73, MZ_TRIM, MZ_GLASS)
		_mz_course(0, width, low - 0.38, 0.38, MZ_TRIM, 0.32)
		# S-shaped red shoulders, capped with a pale raking moulding.
		for i in 8:
			var t := i / 8.0
			var s := (i + 1) / 8.0
			var u := width * (t if side == 0 else 1.0 - t)
			var v := width * (s if side == 0 else 1.0 - s)
			var a := low + 0.5 + 4.28 * (0.5 + cos(t * PI) * 0.5)
			var b := low + 0.5 + 4.28 * (0.5 + cos(s * PI) * 0.5)
			_ktrap(u, low, a, v, low, b, 0.17, MZ_RED)
			_ktrap(u, low, a, v, low, b, -0.26, MZ_RED, false)
			_ktrap(u, a - 0.27, a, v, b - 0.27, b, 0.21, MZ_TRIM)
			var n := (_mz_at(_a * (a - b), v - u) * signf(v - u)).normalized()
			_quad(_mz_at(_w(u, 0.21), a), _mz_at(_w(v, 0.21), b),
					_mz_at(_w(v, -0.26), b), _mz_at(_w(u, -0.26), a), n, MZ_BAND)


func _mz_klasztor(p: PackedVector2Array) -> void:
	var cream := Color("#e9dcb9")
	kit_front(p[16], p[17])
	var join := _w(0, 8.82)
	var end := _w(27.62, 0)
	var north := PackedVector2Array([p[16], end, p[22], join])
	var west := PackedVector2Array([p[9], p[10], p[11], p[12], p[13], p[15], p[16], join])
	var elbow := PackedVector2Array([end, p[17], p[18], p[19], p[20], p[21], p[22]])
	var south := PackedVector2Array([join, p[23], p[24], p[25], p[6], p[7], p[8], p[9]])
	var east := PackedVector2Array([p[6], p[5], p[4], p[3], p[2], p[1], p[31], p[30],
			p[29], p[28], p[27], p[26], p[25]])
	var link := PackedVector2Array([p[31], p[32], p[0], p[1]])
	var e := _g + 3.16
	_prism(north, _g - 0.6, e, cream, Color.TRANSPARENT)
	_collide(north)
	for i in [0, 2]:
		var col := Color("#7d5a72") if i == 0 else Color("#d1af70")
		var a := north[i]
		var b := north[i + 1]
		var f := a.lerp(north[(i + 3) % 4], 0.5)
		var t := b.lerp(north[(i + 2) % 4], 0.5)
		_mz_pitch(_mz_at(a, e), _mz_at(b, e), _mz_at(f, e + 1.86), col)
		_mz_pitch(_mz_at(b, e), _mz_at(t, e + 1.86), _mz_at(f, e + 1.86), col)
		var w := _mz_edge(north, i)
		kit_panes(_spread(0, w, 8), [_g + 1.24], 0.92, 1.16, MZ_GLASS)
		_mz_eave(w, e)
		var gable := _mz_edge(north, i + 1)
		_ktri(0, e, gable, e, gable * 0.5, e + 1.86, 0, cream)
	# The occupied ranges rise in steps towards the lane.
	kit_front(p[13], p[13] + (p[17] - p[16]))
	for row: Array in [
			[west, 10.65, 14.32, _w(5.3, 4), _w(5.6, 10), [0, 1, 2, 3, 7], MZ_GREEN, [1, 2, 3, 4, 5]],
			[elbow, 7.55, 9.8, _w(40.0, 8.1), _w(43, 8.3), [0, 5, 6], MZ_SHADE, [0, 3]],
			[south, 11.12, 15.94, _w(15.6, 18.7), _w(20.6, 28.6), [0, 1, 2, 6, 7], MZ_COPPER, [2, 3, 5, 6]],
			[east, 13.2, 17.92, _w(28.6, 37.42), _w(37.3, 34.03), [0, 1, 2, 11, 12], MZ_GREEN.darkened(0.08), [0, 1, 2, 3, 6, 7, 11]],
			[link, 9.18, 11.16, _w(44.1, 30.87), _w(45.8, 34.4), [0, 1], MZ_COPPER, [0, 2]]]:
		var ring: PackedVector2Array = row[0]
		var top: float = _g + row[1]
		var levels := 2 if top < _g + 10.0 else 3
		_prism(ring, _g - 0.6, top, cream, Color.TRANSPARENT)
		_collide(ring)
		_mz_roof(ring, top, _g + row[2], row[3], row[4], row[5], row[6])
		for i: int in row[7]:
			var w := _mz_edge(ring, i)
			if w < 2.6:
				continue
			_mz_rows(w, top, levels, 0, false, 1 if w > 11.0 else -1)
			_mz_course(0.04, w - 0.04, _g + 0.63, 0.24, MZ_STONE, 0.12)
			if w > 12:
				for u: float in _spread(2.5, w - 2.5, 2):
					kit_dormer(_w(u, -1.65), _b, top + 0.98, row[6], MZ_TRIM, MZ_GLASS)
	_mz_garden_wall(p[10], p[7])


func _mz_garden_wall(a: Vector2, b: Vector2) -> void:
	var w := kit_front(a, b)
	_collide(PackedVector2Array([a, b]), false)
	for i in 32:
		var u := w * i / 32.0
		var v := w * (i + 1) / 32.0
		var h := _g + 2.89 + cos(PI * i / 4.0) * 0.29
		var k := _g + 2.89 + cos(PI * (i + 1) / 4.0) * 0.29
		for f: float in [-0.19, 0.19]:
			_ktrap(u, _g - 0.6, h, v, _g - 0.6, k, f, MZ_TRIM, f > 0)
			_ktrap(u, h, h + 0.19, v, k, k + 0.19, f, MZ_BAND, f > 0)
		var n := _mz_at(_a * (h - k), v - u).normalized()
		_quad(_mz_at(_w(u, -0.19), h + 0.19), _mz_at(_w(v, -0.19), k + 0.19),
				_mz_at(_w(v, 0.19), k + 0.19), _mz_at(_w(u, 0.19), h + 0.19), n, MZ_BAND)
	for i in 5:
		_lbox(w * i / 4.0, 0, 0.29, 0.31, _g - 0.6, _g + 3.43, MZ_TRIM)


# Pac. The courtyard axis is nearly 28 degrees off the street normal.
# Origin at the west corner of the main house. Negative v goes to the gate.
func _mz_yard_frame(p: PackedVector2Array) -> void:
	kit_front(p[38], p[38] + Vector2(54.822, 83.633))


func _mz_paca(p: PackedVector2Array) -> void:
	# Keep the mapped outer collision except at the three gate openings
	# and the service exit. The piers and reveals close the remaining gaps,
	# and every part stops the car from the court's side as well.
	_collide(p.slice(0, 4), false)
	_collide(p.slice(10, 15), false)
	_collide(p.slice(16) + PackedVector2Array([p[0]]), false)
	_mz_gate(p)
	_mz_wings(p)
	_mz_house(p)


func _mz_gate(p: PackedVector2Array) -> void:
	_mz_yard_frame(p)
	var e := _g + 15.34
	var parapet := _g + 18.56
	var centre := Vector2(40.55, -71.42)
	var ring := PackedVector2Array()
	for k in 20:
		if k not in [7, 14]: # two longer chords take the vaults
			ring.append(_wl(centre + Vector2.from_angle(PI * k / 10.0) * 6.74))
	var l := _w(-1.23, -62)
	var r := _w(62.08, -62)
	var la := _w(28.1, -62)
	var lb := _w(32.6, -62)
	var ca := _w(34.35, -62)
	var cb := _w(39.12, -62)
	var ra := p[14].lerp(p[15], 0.79)
	var rb := p[16]
	_collide(PackedVector2Array([p[14], ra]), false)
	var outline := PackedVector2Array([p[0], p[2], p[3], p[5], p[7], p[10], p[11], p[12], p[13],
			p[14], ra, rb, p[17], r, _w(53, -62), _w(50.25, -60), _w(47.7, -62),
			cb, ca, lb, la, _w(15.1, -62), _w(12, -59.8), _w(9.4, -62), l])
	# The sheet between the pitches is pierced right through. The collar
	# stands proud of the sheet, with no cap over the court.
	_holes.append(ring)
	_cap(outline, e, MZ_MINT)
	_holes.pop_back()
	for i in outline.size():
		if i in [2, 3, 4, 10, 17, 19]:
			continue
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		_wall(a, b, _g - 0.6, e, _out(outline, a, b), MZ_PAC)
		_collide(PackedVector2Array([a, b]), false)
		if i in [0, 6]:
			_mz_street(_mz_edge(outline, i), e)
		elif i in [7, 8, 9, 16, 20]:
			_mz_rows(_mz_edge(outline, i), e, 3, 0, true)
		elif i in [14, 15, 21, 22]:
			_mz_rows(_mz_edge(outline, i), e, 3, 1, true)
	# Green standing seams on the northern return, blue on the south.
	_mz_yard_frame(p)
	var north := PackedVector2Array([p[0], p[2], _w(26.7, -71.25), _w(23.65, -62), l])
	var south := PackedVector2Array([p[11], p[12], p[13], p[14], _w(48.8, -78.6)])
	kit_front(p[0], p[12])
	_mz_roof(north, e, _g + 17.18, _w(4.1, 3.33), _w(25.78, 4.65), [0, 4], MZ_SAGE, 1.37)
	_mz_roof(south, e, _g + 17.22, _w(54.65, 5.35), _w(71.66, 5.35), [0, 4], MZ_MINT, 1.32)
	_mz_yard_frame(p)
	for x: float in [16.8, 54.2]:
		var corner := _rect(x, -65.1, 6.8, 3.1)
		_mz_roof(corner, e, e + 1.22, _w(x - 3, -65.1), _w(x + 3, -65.1), [0, 3], MZ_SAGE, 1.75)
	# The inner faces of the rotunda face the centre. Its outer white
	# drum starts on the apron, above the passages.
	var outer := _ring_out(ring, 0.54)
	_prism(outer, e, parapet, MZ_PAC, Color.TRANSPARENT)
	_strip(ring, outer, parapet, MZ_BAND)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front(a, b)
		if i not in [6, 12]:
			_wall(a, b, _g - 0.6, parapet, _b, MZ_PAC)
			_collide(PackedVector2Array([a, b]), false)
			kit_panes([w * 0.5], [_g + 3.05, _g + 10.12], 1.04, 2.47, MZ_GLASS)
			for y: float in [2.85, 9.92]:
				_kquad(0.33, w - 0.33, _g + y, _g + y + 0.16, 0.09, MZ_BAND)
		_kquad(0, w, parapet - 0.53, parapet - 0.16, 0.05, MZ_BAND)
	# Side vaults follow the two service drives. The central route
	# enters the round court, then turns towards the main house.
	_mz_vault(p[3], p[5], la, lb, 1.7, 3.72, e, e)
	_mz_vault(p[5], p[7], ring[12], ring[13], 2.02, 6.32, e, parapet)
	_mz_vault(p[7], p[10], rb, ra, 1.7, 3.72, e, e)
	_mz_vault(ring[7], ring[6], ca, cb, 1.91, 4.04, parapet, e)
	for i in range(1, 6):
		var w := _mz_edge(outline, i)
		if i in [2, 4]:
			_mz_oval(w * 0.5, _g + 7.56, 1.14, 1.14, 0.074, MZ_STONE)
			_mz_oval(w * 0.5, _g + 7.56, 0.91, 0.91, 0.11, MZ_BAND)
			_mz_oval(w * 0.5, _g + 7.69, 0.43, 0.53, 0.15, MZ_TRIM)
		if i in [2, 3, 4]:
			for s: float in [-1.0, 1.0]:
				var axis := w * 0.5 + s * (w * 0.5 - 0.52)
				kit_column(axis, 0.33, _g - 0.6, _g + 9.46, MZ_TRIM, 0.34)
		_mz_course(0, w, _g + 9.46, 0.46, MZ_BAND, 0.88)
		kit_metope_frieze(0, w, _g + 10.14, 2.53, 1.25, Color("#b8ad9e"), MZ_BAND)
		# Low relief of a procession along the curved frieze.
		for u: float in _spread(0.0, w, maxi(1, roundi(w / 1.16))):
			_ktri(u - 0.46, _g + 10.42, u + 0.37, _g + 10.42, u + 0.11, _g + 11.97, 0.1, MZ_TRIM)
			_mz_oval(u + 0.1, _g + 11.99, 0.18, 0.21, 0.14, MZ_TRIM)
		_mz_course(0.0, w, _g + 12.84, 0.24, MZ_TRIM, 0.35)
		_mz_eave(w, e, MZ_BAND)


func _mz_street(w: float, e: float) -> void:
	_mz_eave(w, e, MZ_BAND)
	_mz_course(0.0, w, _g + 5.71, 0.26, MZ_BAND, 0.15)
	_mz_course(0.0, w, _g + 11.63, 0.21, MZ_BAND, 0.12)
	_kquad(0, w, _g - 0.6, _g + 1.16, 0.05, MZ_STONE)
	for u: float in _spread(0, w, roundi(w / 3.4)):
		kit_casement(u, _g + 1.87, 2.92, 0.74, MZ_TRIM, MZ_GLASS, Bars.TEE, true, MZ_BAND)
		kit_casement(u, _g + 6.8, 3.16, 0.78, MZ_TRIM, MZ_GLASS, Bars.TEE, true, MZ_BAND)
		_mz_course(u - 1.02, u + 1.02, _g + 10.32, 0.23, MZ_BAND, 0.31)
		kit_casement(u, _g + 12.68, 1.36, 0.66, MZ_TRIM, MZ_GLASS, Bars.MULLION)


## A barrel between non-parallel chords. Cut each face at the same
## angles and join corresponding points, even where the passage splays.
func _mz_vault(a: Vector2, b: Vector2, c: Vector2, d: Vector2, r: float, h: float,
		top_a: float, top_b: float) -> void:
	var spring := _g + h
	var front := (a + b) * 0.5
	var back := (c + d) * 0.5
	var x := (b - a).normalized()
	var z := (d - c).normalized()
	for s: float in [-1.0, 1.0]:
		var l := front + x * (s * r)
		var t := back + z * (s * r)
		var edge := (t - l).normalized()
		_wall(l, t, _g - 0.6, spring, Vector2(-edge.y, edge.x) * s, MZ_BAND)
		_collide(PackedVector2Array([a if s < 0 else b, l, t, c if s < 0 else d]), false)
	for face: Array in [[b, a, top_a], [c, d, top_b]]:
		var w := kit_front(face[0], face[1])
		var u := w * 0.5
		kit_face(0)
		_kquad(0, u - r, _g - 0.6, face[2], 0, MZ_PAC)
		_kquad(u + r, w, _g - 0.6, face[2], 0, MZ_PAC)
		for i in 8:
			var t := PI * i / 8.0
			var s := t + PI / 8.0
			_ktrap(u + r * cos(s), spring + r * sin(s), face[2],
					u + r * cos(t), spring + r * sin(t), face[2], 0, MZ_PAC)
			_kdiag(u + (r + 0.14) * cos(s), spring + (r + 0.14) * sin(s),
					u + (r + 0.14) * cos(t), spring + (r + 0.14) * sin(t), 0.14, 0.064, MZ_STONE)
	for i in 8:
		var t := PI * i / 8.0
		var s := t + PI / 8.0
		var one := _mz_at(front + x * (r * cos(t)), spring + r * sin(t))
		var two := _mz_at(front + x * (r * cos(s)), spring + r * sin(s))
		var three := _mz_at(back + z * (r * cos(s)), spring + r * sin(s))
		var four := _mz_at(back + z * (r * cos(t)), spring + r * sin(t))
		var n := (two - one).cross(three - one).normalized()
		_quad(one, two, three, four, -n if n.y > 0 else n, MZ_BAND.darkened(0.16))


func _mz_wings(p: PackedVector2Array) -> void:
	_mz_yard_frame(p)
	var left := _lpoly([[-1.23, -62], [9.4, -62], [12, -59.8], [12, -24.8],
			[9.7, -22.6], [-0.45, -22.6]])
	var right := PackedVector2Array([_w(50.25, -60), _w(53, -62), _w(62.08, -62),
			p[20], p[21], _w(52.2, -21.5), _w(50.25, -23.8)])
	var link := PackedVector2Array([left[-1], _w(4.4, -22.6), _w(4.2, -10.5), _w(-0.21, -10.5)])
	for side in 2:
		_mz_yard_frame(p)
		var ring := left if side == 0 else right
		var x := 6.2 if side == 0 else 56.15
		var e := _g + (13.53 if side == 0 else 14.13)
		_prism(ring, _g - 0.6, e, MZ_PAC, Color.TRANSPARENT)
		_collide(ring)
		_mz_roof(ring, e, _g + 16.16, _w(x, -56.48), _w(x, -28.4),
				[0, 1, 2], MZ_MINT, 1.63)
		for i: int in ([2, 4, 5] if side == 0 else [2, 5, 6]):
			var w := _mz_edge(ring, i)
			var yard := i == (2 if side == 0 else 6)
			_mz_pac_rows(w, e, yard)
			if side == 1 and yard:
				_mz_vine(w)
	_prism(link, _g - 0.6, _g + 13.0, MZ_PAC, Color.TRANSPARENT)
	_collide(link)
	_mz_roof(link, _g + 13, _g + 14.46, link[0].lerp(link[1], 0.5).lerp(link[2], 0.13),
			link[2].lerp(link[3], 0.5).lerp(link[0], 0.13), [0, 1], MZ_SAGE)
	for i in [1, 3]:
		_mz_pac_rows(_mz_edge(link, i), _g + 13, false)


func _mz_pac_rows(w: float, e: float, yard: bool) -> void:
	var cols := _spread(0, w, maxi(1, roundi(w / 3.52)))
	_mz_eave(w, e, MZ_BAND)
	_kquad(0, w, _g + 5.3, _g + 5.54, 0.06, MZ_BAND)
	kit_panes(cols, [_g + 1.68, _g + 6.51], 1.33, 2.49, MZ_GLASS, 0.077)
	kit_panes(cols, [e - 2.81], 1.16, 1.23, MZ_GLASS)
	for u: float in cols:
		for y: float in [1.68, 6.51]:
			_kquad(u - 0.86, u + 0.86, _g + y - 0.17, _g + y, 0.1, MZ_BAND)
			if yard:
				_kquad(u - 0.04, u + 0.04, _g + y, _g + y + 2.49, 0.132, MZ_BAND)


func _mz_vine(w: float) -> void:
	# Jagged lobes climb the piers, leaving the panes clear.
	var n := roundi(w / 3.52)
	for j in range(2, n - 1):
		var u := w * j / n
		var h := 5.2 + 6.25 * absf(sin(j * 1.63))
		for i in 7:
			var y := _g + 0.61 + h * i / 7.0
			var x := u + 0.24 * sin(i * 4.0 + j)
			var r := 0.85 - i * 0.046
			var v := 0.14 + 0.05 * i
			var leaf := Color("#607939").lerp(Color("#a4442a"), (i + j * 0.55) / 11.0)
			_ktri(x - r, y, x + r, y + 0.45, x - 0.24, y + 2.74, v, leaf)
			_ktri(x + r, y + 1.05, x - r, y + 1.52, x + 0.29, y - 0.34, v + 0.025, leaf.lightened(0.08))


func _mz_house(p: PackedVector2Array) -> void:
	_mz_yard_frame(p)
	var e := _g + 13.92
	var l := _w(22.25, -10.0)
	var r := _w(38.27, -10.0)
	var body := PackedVector2Array([_w(-0.21, -10.5), _w(17.4, -10.5), _w(17.4, -10), l, r,
			_w(43.2, -10), _w(43.2, -10.62), _w(60.41, -10.62), p[22], p[23], p[24], p[25], p[37], p[38]])
	_prism(body, _g - 0.6, e, MZ_PAC, MZ_MINT)
	_collide(body)
	var back := PackedVector2Array([_w(15.85, -5.05), _w(43.55, -5.05), p[25], p[26], p[36], p[37]])
	var left_inner := _w(20.83, 13.64)
	var right_inner := _w(38.4, 14.03)
	var garden := PackedVector2Array([left_inner, right_inner, p[31], p[32]])
	var attic := _lrect(Rect2(22.25, -5.36, 16.02, 12.14))
	var high := _g + 19.63
	_prism(back, _g - 0.6, _g + 15.01, MZ_PAC, Color.TRANSPARENT)
	_mz_roof(back, _g + 15.01, _g + 22.1, _w(22.7, 4.31), _w(37.22, 4.31), [0, 4, 5], MZ_MINT, 1.43)
	_prism(garden, _g - 0.6, _g + 11.31, MZ_PAC, Color.TRANSPARENT)
	_mz_roof(garden, _g + 11.31, _g + 12.12, _w(23.1, 15.6), _w(36.1, 15.6),
			[0, 3], MZ_MINT)
	_prism(attic, e - 0.16, high, MZ_PAC, Color.TRANSPARENT)
	_mz_roof(attic, high, _g + 21.73, _w(26.2, 0.51), _w(34.4, 0.51), [0, 3], MZ_MINT, 1.27)
	# Pyramidal side risalits and shallow links to the centre.
	for x: float in [10.37, 50.45]:
		var wing := _rect(x, -5.3, 6.63, 5.2)
		_pyramid(wing, e, _g + 18.56, MZ_MINT)
		var mid := 19.77 if x < 30 else 40.76
		_hip(mid, -5.23, 2.48, 4.69, e, 1.9, MZ_MINT)
	for edge in [1, 5]:
		_mz_pac_rows(_mz_edge(back, edge), _g + 15.01, false)
	_mz_rows(_mz_edge(garden, 2), _g + 11.31, 2, 5)
	for edge in [7, 10, 12, 13]:
		_mz_pac_rows(_mz_edge(body, edge), e, false)
	for edge in [0, 2, 4, 6]:
		var w := _mz_edge(body, edge)
		var projecting: bool = edge == 0 or edge == 6
		var n := 5 if projecting else 1
		_mz_rows(w, e, 3, n, true)
		_mz_course(0, w, _g + 5.01, 0.23, MZ_BAND)
		if projecting:
			for x: float in [0.48, w - 0.48]:
				kit_pilaster(x, _g + 0.82, e - 0.52, MZ_BAND, 0.61)
	var w := _mz_edge(attic, 0)
	_mz_eave(w, high)
	kit_round_window(_w(w * 0.5, 0.02), _a, _b, e + 0.63, e + 0.94, 3.72, MZ_STONE, MZ_GLASS, 0.34)
	for dx: float in [-1.53, 1.53]:
		_kquad(w * 0.5 + dx - 0.13, w * 0.5 + dx + 0.13, e + 0.57, e + 4.46, 0.16, MZ_TRIM)
	_mz_course(w * 0.5 - 4.32, w * 0.5 + 4.32, e + 0.36, 0.21, MZ_TRIM)
	_mz_arcade(l, r, e)
	_mz_turret(PackedVector2Array([p[35], left_inner, p[33], p[34]]))
	_mz_turret(PackedVector2Array([right_inner, p[27], p[28], p[30]]))


func _mz_arcade(l: Vector2, r: Vector2, e: float) -> void:
	var w := kit_front(r, l)
	var depth := 4.07
	var lintel := _g + 5.04
	var spring := _g + 3.03
	var bay := w / 5.0
	var centres := _spread(0.0, w, 5)
	kit_face(depth)
	kit_arch_wall(centres, 0, w, spring, lintel, 1.21, 0.83, MZ_PAC, MZ_BAND, 6, true)
	_soffit(_lrect(Rect2(0, 0, w, depth - 0.83)), lintel, MZ_BAND.darkened(0.1))
	for k in 6:
		var lo := maxf(0, k * bay - (bay * 0.5 - 1.21))
		var hi := minf(w, k * bay + (bay * 0.5 - 1.21))
		_kbox(lo, hi, depth - 0.83, depth, _g - 0.6, spring, MZ_PAC)
		kit_ledge(lo - 0.065, hi + 0.065, spring - 0.19, 0.19, MZ_BAND, 0.16)
		if k == 0 or k == 5:
			_kbox(lo, hi, -0.03, depth - 0.83, _g - 0.6, lintel, MZ_PAC)
	_collide(_lrect(Rect2(0.0, 0.0, w, depth)))  # the car stops at the piers, not at the doors behind them
	_kbox(0, w, 0, depth, lintel, e, MZ_PAC)
	_mz_course(0, w, lintel, 0.33, MZ_BAND, 0.32)
	_mz_course(0, w, e - 3.8, 0.2, MZ_BAND)
	for u: float in centres:
		kit_round_window(_w(u, depth + 0.02), _a, _b, lintel + 0.76, e - 4.96, 0.89, MZ_STONE, MZ_GLASS)
		_kquad(u - 0.05, u + 0.05, lintel + 0.76, e - 4.07, depth + 0.15, MZ_TRIM)
		kit_casement(u, e - 2.95, 1.63, 0.67, MZ_TRIM, MZ_GLASS, Bars.TEE, true, MZ_BAND)
		kit_face(0.0)
		kit_door(u, _g, 3.92, 0.82, MZ_BAND, PAL_DARK_DOOR, true)
		kit_face(depth)
	_mz_eave(w, e)


func _mz_turret(base: PackedVector2Array) -> void:
	var centre := _centre(base)
	var e := _g + 17.62
	_prism(base, _g - 0.6, e, MZ_PAC, Color.TRANSPARENT)
	var last := base
	var h := e
	for row: Array in [[0.82, 0.53], [0.69, 1.31], [0.61, 2.71], [0.33, 4.45], [0.14, 4.92]]:
		var cap := PackedVector2Array()
		for q in base:
			cap.append(centre.lerp(q, row[0]))
		_frustum(last, h, cap, e + row[1], MZ_MINT)
		h = e + row[1]
		last = cap
	_pyramid(last, h, h + 1.61, MZ_SAGE)
	for i in [1, 2, 3]:
		var width := _mz_edge(base, i)
		_mz_pac_rows(width, e, false)
