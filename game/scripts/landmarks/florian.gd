extends "res://scripts/landmarks/shared.gd"
## St Florian's cathedral (Katedra św. Michała Archanioła i św. Floriana, Józef Pius Dziekoński,
## 1888-1904, rebuilt 1947-72), whole: the west block with its two stepped brick towers that turn
## octagonal under slim crocketed copper spires (75 m), the gabled middle bay, the nave with green
## aisle roofs under flying buttresses, the stepped transept gables, the choir with its two turrets
## and the flèche. Rebuilt 2026-12-23 from the 3D view and photos of every side (the first model of
## 2026-11-02 had square belfries, white bands and no buttresses). Spec
## docs/landmarks/specs/florian.md. Frame: origin at the front's middle, u across the front (+u is
## south), +v out of it (west-north-west, to Plac Weteranów 1863 roku); the body runs back to the
## apse at v -68.6. Heights are metres over the ground at the outline.
const FL_O := Vector2(434.89, -1980.8)
const FL_A := Vector2(-0.5232, 0.8522)
const FL_OSM := "Bazylika Katedralna Świętego Michała Archanioła i Świętego Floriana Męczennika"
const FL_BRICK_DARK := Color("#61362b")
const FL_TRACERY := Color("#70402f")   # the moulded brick bars of the roses and wheels
const FL_WHITE := Color("#ece7da")      # the plastered niches and the dentil friezes
const FL_BASE := Color("#8f887b")       # the granite plinth and steps
const FL_LEDGE := Color("#4b4744")      # slate ledges and the buttresses' caps
const FL_ROOF := Color("#5a616b")       # the nave's seamed roof
const FL_COPPER := Color("#74a38e")     # the spires
const FL_COPPER_DARK := Color("#567f6d")
const FL_COPPER_PALE := Color("#93b8a3")  # the aisles' flat green roofs, seen from above
const FL_IRON := Color("#2c3130")
const FL_GLASS := Color("#30343b")
const FL_LEAD := Color("#5c6168")        # the glazing bar of the gable's lancets
const FL_LOUVRE := Color("#8b8781")     # the belfry's weathered slats
const FL_GOLD := Color("#c9a24a")
const FL_MOSAIC := Color("#4f8f8a")     # the portals' tympana
const FL_CREST := Color("#3d66a8")
const FL_LAMP := Color("#ffd29a")
const FL_CYAN := Color("#9fe4ff")
const FL_TOWER_U := 8.2                 # the towers' centres
const FL_TOWER_H := 3.8                 # and their half width
const FL_FRONT := 4.1
const FL_WEST := 14.3                   # the west block's half width
const FL_NAVE := 7.2                    # the clerestory's half width
const FL_AISLE := 14.1
const FL_LOW := 10.6                    # the aisles' and chapels' eave
const FL_LEAN := 14.6                   # where their roofs meet the clerestory
const FL_EAVE := 24.4
const FL_RIDGE := 35.0
const FL_LEDGE_Y := 24.6                # the slate ledge round the west block
const FL_OCT := 31.2                    # the towers turn octagonal
const FL_BELL := 40.3                   # the belfry's foot
const FL_CONE := 49.8
const FL_GALLERY := 53.8
const FL_TIP := 71.8
const FL_CROSS := 75.0
const FL_TRANSEPT := Vector2(-43.0, -31.0)
const FL_BACK := -60.8                  # the choir's end, where the apse starts
const FL_APSE := [[7.2, -60.8], [6.6, -64.4], [3.4, -68.2], [-3.4, -68.2], [-6.6, -64.4], [-7.2, -60.8]]
const FL_FLYERS := [-8.0, -14.0, -20.0, -26.0]
const FL_CHOIR_FLYERS := [-46.4, -52.2, -57.8]
## Floodlamps in the paving, [u, v]: the front, the west block's sides, the transept's ends.
const FL_FLOODS := [[-4.5, 7.0], [4.5, 7.0], [-11.4, 7.0], [11.4, 7.0], [-17.0, 0.0], [17.0, 0.0],
		[-21.0, -37.0], [21.0, -37.0]]


func _find_florian() -> void:
	var outline := _landmark(FL_OSM)
	if outline.size() >= 3:
		_add_site("florian", [outline])


func _build_florian(site: Dictionary) -> void:
	_fl_frame()
	var outline: PackedVector2Array = _simplify((site["zone"] as Array)[0], 0.6)
	_g = _ground_under(outline)
	kit_flood(FLOOD_WARM)
	_mode = M_STONE
	_prism(_largest(Geometry2D.offset_polygon(outline, 0.25, Geometry2D.JOIN_MITER)), _g - 0.6, _g + 1.1,
			FL_BASE, FL_BASE.lightened(0.05), M_STONE, M_STONE)
	_fl_body()
	_fl_transept()
	_fl_choir()
	_fl_fleche()
	_fl_west()
	for sd: float in [-1.0, 1.0]:
		_fl_tower(sd * FL_TOWER_U, sd)
	_fl_frame()
	for f: Array in FL_FLOODS:
		_lbox(f[0], f[1], 0.3, 0.3, _g - 0.1, _g + 0.3, FL_LAMP, M_LAMP, FL_LAMP)
	_mode = M_STONE
	_collide(outline)
	# the mapped outline runs behind the porches and the choir's outer piers: walls where they are drawn
	_fl_frame()
	_collide(_rect(0.0, 0.8, FL_WEST + 0.2, 4.8))
	_collide(_rect(0.0, (FL_TRANSEPT.x + FL_BACK) * 0.5, 19.6, (FL_TRANSEPT.x - FL_BACK) * 0.5))


# --- the cathedral's own small parts ---

func _fl_frame() -> void:
	_o = FL_O
	_a = FL_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	_face = 0.0


## Turns the frame to one side of a box in the cathedral's plan: 0 the front (+v), 1 the south
## side (+u), 2 the back, 3 the north side. Returns that side's width; u then runs along it.
func _fl_side(cu: float, cv: float, hu: float, hv: float, side: int) -> float:
	_fl_frame()
	var c := [_w(cu - hu, cv + hv), _w(cu + hu, cv + hv), _w(cu + hu, cv - hv), _w(cu - hu, cv - hv)]
	return kit_front(c[side], c[(side + 1) % 4])


## An octagon in the cathedral's plan, `h` metres from its middle to each flat side; side k (0 the
## front, counting towards +u) runs from corner k to corner k + 1.
func _fl_oct(cu: float, cv: float, h: float) -> PackedVector2Array:
	_fl_frame()
	var r := h / cos(PI / 8.0)
	var ring := PackedVector2Array()
	for k in 8:
		var a := (k - 0.5) * PI / 4.0
		ring.append(_w(cu + r * sin(a), cv + r * cos(a)))
	return ring


## A pointed opening or niche on the current front, `peak` metres from its springing to its point.
func _fl_lancet(u: float, hw: float, y0: float, spring: float, peak: float, v: float, col: Color,
		mode := M_STONE, fine := false) -> void:
	_kquad(u - hw, u + hw, y0, spring, v, col, mode)
	var curve := [[1.0, 0.0], [0.8, 0.52], [0.45, 0.85], [0.0, 1.0]] if fine else [[1.0, 0.0], [0.68, 0.62], [0.0, 1.0]]
	for sd: float in [-1.0, 1.0]:
		for k in curve.size() - 1:
			_ktri(u, spring, u + sd * hw * curve[k][0], spring + peak * curve[k][1],
					u + sd * hw * curve[k + 1][0], spring + peak * curve[k + 1][1], v, col, mode)


func _fl_round(u: float, y: float, r: float, v: float, col: Color, sides := 8, mode := M_STONE) -> void:
	for k in range(1, sides - 1):
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		_ktri(u + r, y, u + r * cos(a0), y + r * sin(a0), u + r * cos(a1), y + r * sin(a1), v, col, mode)


## The big six-petal rose of the tower windows: brick bars between dark petals round a small eye.
func _fl_rose(u: float, y: float, r: float, v: float) -> void:
	_fl_round(u, y, r, v, FL_TRACERY, 12)
	for k in 6:
		var a := PI / 2.0 + TAU * k / 6.0
		_fl_round(u + cos(a) * r * 0.59, y + sin(a) * r * 0.59, r * 0.29, v + 0.03, FL_GLASS, 6)
	_fl_round(u, y, r * 0.15, v + 0.03, FL_GLASS, 5)


## The eight-spoke wheel of the twin windows: dark wedges between brick spokes.
func _fl_wheel(u: float, y: float, r: float, v: float, spokes := 8) -> void:
	_fl_round(u, y, r, v, FL_TRACERY, 12)
	var half := PI / spokes - 0.05
	for k in spokes:
		var a := TAU * (k + 0.5) / spokes
		_ktri(u + cos(a) * r * 0.1, y + sin(a) * r * 0.1, u + cos(a - half) * r * 0.95, y + sin(a - half) * r * 0.95,
				u + cos(a + half) * r * 0.95, y + sin(a + half) * r * 0.95, v + 0.03, FL_GLASS)


## A traceried window on the current front from its sill `y0` to its point `top`, as the photos show
## it: a dark brick reveal, tall panes between brick mullions, and white only in the arch round the
## tracery. `kind` is the pattern: "rose" three panes under the big rose, "wheel" two panes under a
## wheel, "three" three panes under three roundels. Its measures are shares of the half width `hw`,
## counted down from the point.
func _fl_tracery(u: float, hw: float, y0: float, top: float, kind: String) -> void:
	var peak := hw * 1.6
	var white: float = {"rose": 2.15, "wheel": 1.95, "three": 2.5}[kind]
	_fl_lancet(u, hw + 0.24, y0 - 0.2, top - peak, peak + 0.4, 0.04, FL_BRICK_DARK, M_STONE, true)
	_kquad(u - hw, u + hw, y0, top - hw * white, 0.07, FL_BRICK)
	_fl_lancet(u, hw, top - hw * white, top - peak, peak, 0.07, FL_WHITE, M_STONE, true)
	var panes := [[-0.65, 0.25, 1.7], [0.0, 0.25, 2.0], [0.65, 0.25, 1.7]]
	match kind:
		"rose":
			_fl_rose(u, top - hw * 1.03, hw * 0.78, 0.1)
			for sd: float in [-1.0, 1.0]:
				_fl_round(u + sd * hw * 0.86, top - hw * 1.66, hw * 0.1, 0.1, FL_BRICK_DARK, 6)
		"wheel":
			_fl_wheel(u, top - hw * 0.9, hw * 0.6, 0.1)
			panes = [[-0.47, 0.38, 1.52], [0.47, 0.38, 1.52]]
		"three":
			for c: Array in [[0.0, 0.84], [-0.47, 1.63], [0.47, 1.63]]:
				_fl_round(u + hw * c[0], top - hw * c[1], hw * 0.43, 0.1, FL_TRACERY, 10)
				_fl_round(u + hw * c[0], top - hw * c[1], hw * 0.34, 0.13, FL_GLASS, 8)
			panes = [[-0.65, 0.25, 2.12], [0.0, 0.25, 2.0], [0.65, 0.25, 2.12]]
	for p: Array in panes:
		_fl_lancet(u + hw * p[0], hw * p[1], y0, top - hw * (p[2] + 0.45), hw * 0.45, 0.1, FL_GLASS)


## The white dentils under an eave or a ledge, along the current front.
func _fl_dentils(u0: float, u1: float, y: float, v := 0.05, step := 0.5) -> void:
	var n := maxi(1, roundi((u1 - u0) / step))
	var w := (u1 - u0) / n
	for k in n:
		_kquad(u0 + w * (k + 0.2), u0 + w * (k + 0.8), y, y + 0.42, v, FL_WHITE)


## A brick pier under a small brick gable with slate slopes, turned the way the pier stands out of
## the wall (a square one without niches is a pinnacle with a plain point); `niches` lists [y0, y1] of the white niches on its
## front and, with `side` (-1 or +1), on that side too.
func _fl_pier(cu: float, cv: float, hu: float, hv: float, y0: float, y1: float, tip: float, niches := [], side := 0.0) -> void:
	_fl_frame()
	_prism(_rect(cu, cv, hu, hv), _g + y0, _g + y1, FL_BRICK, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	if is_equal_approx(hu, hv) and niches.is_empty():
		_frustum(_rect(cu, cv, hu + 0.12, hv + 0.12), _g + y1, _rect(cu, cv, 0.08, 0.08), _g + tip, FL_LEDGE)
	else:
		var out_u := hu >= hv
		var along := Vector2(hu, 0.0) if out_u else Vector2(0.0, hv)
		var across := Vector2(0.0, hv + 0.12) if out_u else Vector2(hu + 0.12, 0.0)
		var c := Vector2(cu, cv)
		for e: float in [-1.0, 1.0]:
			var end := c + along * e
			var foot := across * (1.0 - 0.12 / across.length())
			var face := (_a * along.x + _b * along.y).normalized() * e
			_fl_slope([[end.x - foot.x, end.y - foot.y, y1], [end.x + foot.x, end.y + foot.y, y1], [end.x, end.y, tip]],
					FL_BRICK, Vector3(face.x, 0.0, face.y))
			var a := c + across * e - along * 1.12
			var b := c + across * e + along * 1.12
			var ra := c - along * 1.12
			var rb := c + along * 1.12
			_fl_slope([[a.x, a.y, y1 - 0.12], [b.x, b.y, y1 - 0.12], [rb.x, rb.y, tip + 0.1], [ra.x, ra.y, tip + 0.1]], FL_LEDGE)
	if niches.is_empty():
		return
	for s: int in ([0] if side == 0.0 else [0, 1 if side > 0.0 else 3]):
		var w := _fl_side(cu, cv, hu, hv, s)
		for q: Array in niches:
			_fl_lancet(w * 0.5, w * 0.31, _g + q[0], _g + q[1] - w * 0.4, w * 0.4, 0.04, FL_WHITE)
	_fl_frame()


## A gabled wall on the current front between u0 and u1 from `y` up: white diagonal niches, a
## slate coping, brick pinnacles stepping up both slopes.
func _fl_stepped_gable(u0: float, u1: float, y: float, h: float, steps: int, deep: float) -> void:
	var mid := (u0 + u1) * 0.5
	var hw := (u1 - u0) * 0.5
	_ktri(u0, _g + y, u1, _g + y, mid, _g + y + h, -0.03, FL_BRICK)
	_ktri(u0, _g + y, u1, _g + y, mid, _g + y + h, -deep, FL_BRICK, M_STONE, false)
	for sd: float in [-1.0, 1.0]:
		# the coping's top, from the front of the wall to its back
		var a := _w(mid + sd * hw, 0.1)
		var b := _w(mid, 0.1)
		var c := _w(mid, -deep - 0.1)
		var d := _w(mid + sd * hw, -deep - 0.1)
		var side := _a * sd
		_quad(Vector3(a.x, _g + y + 0.12, a.y), Vector3(b.x, _g + y + h + 0.12, b.y), Vector3(c.x, _g + y + h + 0.12, c.y),
				Vector3(d.x, _g + y + 0.12, d.y), Vector3(side.x * h, hw, side.y * h).normalized(), FL_LEDGE)
		_kdiag(mid + sd * hw, _g + y, mid, _g + y + h, 0.12, 0.115 + 0.015 * sd, FL_LEDGE)
		for k in steps:
			var t := (k + 0.5) / steps
			var u := mid + sd * hw * (1.0 - t)
			var top := y + h * t
			_kbox(u - 0.24, u + 0.24, -deep - 0.02, 0.2, _g + top - 1.0, _g + top + 1.1, FL_BRICK)
			_pyramid(_rect(u, -deep * 0.5 + 0.1, 0.3, deep * 0.5 + 0.2), _g + top + 1.1, _g + top + 1.9, FL_LEDGE)
			# a pair of white niches following the slope between the pinnacles
			for q: float in [0.3, 0.7]:
				var nt := t + (q - 0.5) / steps
				var nu := mid + sd * hw * (1.0 - nt)
				var ny := y + h * nt - 1.35
				if absf(nu - mid) > 0.5 and ny - 0.5 > y - 1.5:
					_kquad(nu - 0.2, nu + 0.2, _g + ny - 0.5, _g + ny + 0.35, 0.115, FL_WHITE)


## A plain brick gable on the current front between u0 and u1 from `y` up with an unbroken slate
## coping, `hooks` dark crockets up each slope and a finial (the portals have them). `cut` is the
## height its own wall starts at where the wall behind already covers its foot.
func _fl_gablet(u0: float, u1: float, y: float, h: float, deep: float, hooks := 0, cut := 0.0) -> void:
	var mid := (u0 + u1) * 0.5
	var hw := (u1 - u0) * 0.5
	var foot := maxf(y, cut)
	var fw := hw * (y + h - foot) / h
	_ktri(mid - fw, _g + foot, mid + fw, _g + foot, mid, _g + y + h, 0.03, FL_BRICK)
	_ktri(mid - fw, _g + foot, mid + fw, _g + foot, mid, _g + y + h, -deep, FL_BRICK, M_STONE, false)
	for sd: float in [-1.0, 1.0]:
		var a := _w(mid + sd * (hw + 0.12), 0.14)
		var b := _w(mid, 0.14)
		var c := _w(mid, -deep - 0.1)
		var d := _w(mid + sd * (hw + 0.12), -deep - 0.1)
		var side := _a * sd
		_quad(Vector3(a.x, _g + y, a.y), Vector3(b.x, _g + y + h + 0.14, b.y), Vector3(c.x, _g + y + h + 0.14, c.y),
				Vector3(d.x, _g + y, d.y), Vector3(side.x * h, hw, side.y * h).normalized(), FL_LEDGE)
		_kdiag(mid + sd * hw, _g + y, mid, _g + y + h, 0.09, 0.115 + 0.03 * maxf(sd, 0.0), FL_LEDGE)
		for k in hooks:
			var t := (k + 0.6) / (hooks + 0.4)
			_pyramid(_rect(mid + sd * hw * (1.0 - t), -0.1, 0.17, 0.2), _g + y + h * t + 0.05, _g + y + h * t + 0.6, FL_LEDGE)
	if hooks > 0:
		_lbox(mid, -0.1, 0.09, 0.09, _g + y + h, _g + y + h + 0.95, FL_LEDGE, M_STONE, FL_LEDGE)
		_lbox(mid, -0.1, 0.26, 0.09, _g + y + h + 0.45, _g + y + h + 0.65, FL_LEDGE, M_STONE, FL_LEDGE)


## A sloped roof face between an eave and a ridge line (local [u, v, height] corners), turned to the side
## `look` points to.
func _fl_slope(pts: Array, col: Color, look := Vector3.UP) -> void:
	_fl_frame()
	var q: Array[Vector3] = []
	for p: Array in pts:
		var w := _w(p[0], p[1])
		q.append(Vector3(w.x, _g + p[2], w.y))
	var n := (q[1] - q[0]).cross(q[2] - q[0]).normalized()
	if n.dot(look) < 0.0:
		n = -n
	_mode = M_STONE
	# an upright face is a wall: heights along it let the night's floodlight wash it
	var uv: Array[Vector2] = []
	var top := -1.0
	for p: Array in pts:
		var wall := absf(n.y) < 0.3
		uv.append(Vector2(0.0, p[2]) if wall else Vector2(-1, -1))
		top = maxf(top, p[2]) if wall else -1.0
	if q.size() == 3:
		_tri(q[0], q[1], q[2], n, col, uv[0], uv[1], uv[2], top)
	else:
		_quad(q[0], q[1], q[2], q[3], n, col, uv[0], uv[1], uv[2], uv[3], top)


## A flying buttress on side `sd` at v: the outer pier with its point, the straight arm with a green
## copper top over a quarter arch of brick, white between the two with a small roundel at the wall
## (F's winter photo from above), and the clerestory pier with its white niche.
func _fl_flyer(sd: float, v: float, outer: float) -> void:
	_fl_pier(sd * (outer + 0.3), v, 0.8, 0.45, 1.1, 12.4, 14.2)
	_fl_pier(sd * (outer - 1.0), v, 0.5, 0.42, FL_LOW - 0.5, 15.6, 17.2)
	_fl_pier(sd * (FL_NAVE + 0.35), v, 0.5, 0.42, FL_LEAN - 1.5, 26.0, 27.6)
	# the white niche on the clerestory pier looks out over the aisle
	var w := _fl_side(sd * (FL_NAVE + 0.35), v, 0.5, 0.42, 1 if sd > 0.0 else 3)
	_fl_lancet(w * 0.5, 0.26, _g + 21.6, _g + 25.0, 0.45, 0.04, FL_WHITE)
	_fl_frame()
	var x0 := outer - 1.2
	var x1 := FL_NAVE + 0.7
	var arch: Array = []
	for k in 4:
		var a := k * PI / 6.0
		arch.append(Vector2(lerpf(x0, x1, 1.0 - cos(a)), 12.6 + 7.0 * sin(a)))
	var line := func(x: float) -> float: return remap(x, x0, x1, 15.4, 22.4)
	for k in 3:
		var p: Vector2 = arch[k]
		var q: Vector2 = arch[k + 1]
		for sv: float in [-0.45, 0.45]:
			var side := (_w(0.0, sv) - _w(0.0, 0.0)).normalized()
			var look := Vector3(side.x, 0.0, side.y)
			_fl_slope([[sd * p.x, v + sv, p.y - 1.0], [sd * p.x, v + sv, p.y], [sd * q.x, v + sv, q.y], [sd * q.x, v + sv, q.y - 1.0]],
					FL_BRICK, look)
			_fl_slope([[sd * p.x, v + sv, p.y], [sd * p.x, v + sv, line.call(p.x)], [sd * q.x, v + sv, line.call(q.x)],
					[sd * q.x, v + sv, q.y]], FL_WHITE, look)
		_fl_slope([[sd * p.x, v - 0.45, p.y - 1.0], [sd * p.x, v + 0.45, p.y - 1.0], [sd * q.x, v + 0.45, q.y - 1.0],
				[sd * q.x, v - 0.45, q.y - 1.0]], FL_BRICK_DARK, Vector3.DOWN)
	_fl_slope([[sd * x0, v - 0.62, 15.46], [sd * x0, v + 0.62, 15.46], [sd * x1, v + 0.62, 22.46], [sd * x1, v - 0.62, 22.46]],
			FL_COPPER_PALE)
	for s: int in [0, 2]:
		_fl_side(sd * (x1 + 0.7), v, 0.6, 0.45, s)
		_fl_round(0.6, _g + 20.55, 0.42, 0.03, FL_BRICK_DARK, 8)
		_fl_round(0.6, _g + 20.55, 0.26, 0.06, FL_WHITE, 6)
	_fl_frame()


# --- the body ---

## The nave from the towers to the transept: the clerestory with its traceried windows under white
## dentils, the aisles with green lean-to roofs, the flying buttresses, the long roof.
func _fl_body() -> void:
	var none := Color(0, 0, 0, 0)
	var v0 := FL_TRANSEPT.y
	_prism(_rect(0.0, (v0 - 3.0) * 0.5, FL_NAVE, (-3.0 - v0) * 0.5), _g + FL_LOW, _g + FL_EAVE, FL_BRICK, none, M_STONE)
	for sd: float in [-1.0, 1.0]:
		_fl_frame()
		_prism(_rect(sd * (FL_NAVE + FL_AISLE) * 0.5, (v0 - 4.0) * 0.5, (FL_AISLE - FL_NAVE) * 0.5, (-4.0 - v0) * 0.5),
				_g + 1.1, _g + FL_LOW, FL_BRICK, none, M_STONE)
		_fl_slope([[sd * (FL_AISLE + 0.3), v0, FL_LOW], [sd * (FL_AISLE + 0.3), -3.6, FL_LOW],
				[sd * FL_NAVE, -3.6, FL_LEAN], [sd * FL_NAVE, v0, FL_LEAN]], FL_COPPER_PALE)
		for v: float in FL_FLYERS:
			_fl_flyer(sd, v, FL_AISLE)
		var side := 1 if sd > 0.0 else 3
		var w := _fl_side(0.0, (v0 - 3.0) * 0.5, FL_NAVE, (-3.0 - v0) * 0.5, side)
		_fl_dentils(0.6, w, _g + FL_EAVE - 0.75)
		_kbox(0.0, w, -0.3, 0.3, _g + FL_EAVE - 0.2, _g + FL_EAVE + 0.05, FL_LEDGE)
		_kbox(0.0, w, 0.2, 0.27, _g + FL_EAVE + 0.65, _g + FL_EAVE + 0.72, FL_COPPER_DARK)
		for k in 5:
			var at := -5.4 - 6.0 * k + (0.0 if k > 0 else -0.2)
			if k == 4:
				at = -28.5
			var u := (-3.0 - at) if sd > 0.0 else (at - v0)
			_fl_tracery(u, 1.5, _g + 15.8, _g + 22.7, "three")
		w = _fl_side(sd * (FL_NAVE + FL_AISLE) * 0.5, (v0 - 4.0) * 0.5, (FL_AISLE - FL_NAVE) * 0.5, (-4.0 - v0) * 0.5, side)
		_kbox(0.0, w, 0.0, 0.3, _g + FL_LOW - 0.3, _g + FL_LOW, FL_LEDGE)
		_fl_dentils(0.3, w - 0.3, _g + FL_LOW - 0.85, 0.05, 0.6)
		for v: float in [-11.0, -17.0, -23.0, -28.6]:
			var u := (-4.0 - v) if sd > 0.0 else (v - v0)
			_fl_tracery(u, 1.1, _g + 3.4, _g + 8.9, "wheel")
		_fl_slope([[sd * (FL_NAVE + 0.3), FL_TRANSEPT.x, FL_EAVE], [sd * (FL_NAVE + 0.3), -2.0, FL_EAVE],
				[0.0, -2.0, FL_RIDGE], [0.0, FL_TRANSEPT.x, FL_RIDGE]], FL_ROOF)
		# two rows of small roof hatches
		for v: float in [-10.0, -17.5, -25.0]:
			_fl_hatch(sd, v, 0.42)
	# the stair turret in the south corner of the transept
	var ring := _fl_oct(16.0, -28.0, 1.7)
	_prism(ring, _g + 1.1, _g + 12.0, FL_BRICK, none, M_STONE)
	_mode = M_STONE
	_frustum(ring, _g + 12.0, _fl_oct(16.0, -28.0, 0.08), _g + 15.0, FL_LEDGE)


## A small slate hatch on the nave's roof, `t` of the way up the slope.
func _fl_hatch(sd: float, v: float, t: float) -> void:
	_fl_frame()
	var u := (FL_NAVE + 0.3) * (1.0 - t)
	var y := _g + lerpf(FL_EAVE, FL_RIDGE, t)
	_lbox(sd * u, v, 0.35, 0.4, y - 0.5, y + 0.5, FL_LEDGE, M_STONE, FL_LEDGE)


## The transept: both ends with two tall traceried windows, an oculus with a white face and the
## steep stepped gable; brick pinnacles on the corners.
func _fl_transept() -> void:
	var none := Color(0, 0, 0, 0)
	var tc := (FL_TRANSEPT.x + FL_TRANSEPT.y) * 0.5
	var th := (FL_TRANSEPT.y - FL_TRANSEPT.x) * 0.5
	var reach := 18.9
	_fl_frame()
	_prism(_rect(0.0, tc, reach, th), _g + 1.1, _g + FL_EAVE, FL_BRICK, none, M_STONE)
	for sd: float in [-1.0, 1.0]:
		var w := _fl_side(0.0, tc, reach, th, 1 if sd > 0.0 else 3)
		for u: float in [w * 0.5 - 2.35, w * 0.5 + 2.35]:
			_fl_tracery(u, 1.6, _g + 9.2, _g + 21.6, "three")
		_fl_dentils(0.8, w - 0.8, _g + FL_EAVE - 0.75)
		_kbox(0.0, w, 0.0, 0.3, _g + FL_EAVE - 0.2, _g + FL_EAVE + 0.1, FL_LEDGE)
		_kbox(0.0, w, 0.0, 0.3, _g + 7.6, _g + 8.0, FL_LEDGE)
		for u: float in [2.3, w * 0.5 - 2.0, w * 0.5 + 2.0, w - 2.3]:
			_fl_lancet(u, 0.5, _g + 3.0, _g + 5.6, 0.8, 0.05, FL_WHITE if absf(u - w * 0.5) > 3.0 else FL_GLASS)
		for k in 7:
			_fl_lancet(2.4 + k * (w - 4.8) / 6.0, 0.32, _g + 25.0, _g + 26.7, 0.5, 0.05, FL_WHITE)
		_fl_stepped_gable(0.6, w - 0.6, FL_EAVE, 12.4, 4, 0.8)
		_fl_round(w * 0.5, _g + 30.2, 0.95, 0.06, FL_WHITE, 12)
		_fl_round(w * 0.5, _g + 30.2, 0.6, 0.09, FL_GLASS, 10)
		_fl_lancet(w * 0.5, 0.3, _g + 32.2, _g + 34.2, 0.6, 0.06, FL_WHITE)
		_fl_slope([[sd * (reach - 0.8), FL_TRANSEPT.y + 0.3, FL_EAVE], [0.0, FL_TRANSEPT.y + 0.3, FL_EAVE],
				[0.0, tc, FL_RIDGE], [sd * (reach - 0.8), tc, FL_RIDGE]], FL_ROOF)
		_fl_slope([[sd * (reach - 0.8), FL_TRANSEPT.x - 0.3, FL_EAVE], [0.0, FL_TRANSEPT.x - 0.3, FL_EAVE],
				[0.0, tc, FL_RIDGE], [sd * (reach - 0.8), tc, FL_RIDGE]], FL_ROOF.darkened(0.06))
		for v: float in [FL_TRANSEPT.x + 0.3, FL_TRANSEPT.y - 0.3]:
			_fl_pier(sd * (reach - 0.1), v, 0.75, 0.75, 1.1, 27.6, 30.6, [[12.0, 16.5], [22.4, 26.6]], sd)
		# the short walls beside the crossing, over the aisles
		for s: int in [0, 2]:
			w = _fl_side(0.0, tc, reach, th, s)
			var u := w * 0.5 + (sd if s == 0 else -sd) * 13.0
			_fl_tracery(u, 1.5, _g + 16.0, _g + 22.7, "three")
			_fl_dentils(u - 5.0, u + 5.0, _g + FL_EAVE - 0.75)


## The choir and the apse: chapels with green roofs under more flying buttresses, two octagonal
## turrets with white collars at the apse's shoulders, and the east gable with its white niche
## and the dark cross.
func _fl_choir() -> void:
	var none := Color(0, 0, 0, 0)
	var v0 := FL_BACK
	var v1 := FL_TRANSEPT.x
	var cv := (v0 + v1) * 0.5
	var hv := (v1 - v0) * 0.5
	_fl_frame()
	_prism(_rect(0.0, cv, FL_NAVE, hv), _g + FL_LOW, _g + FL_EAVE, FL_BRICK, none, M_STONE)
	for sd: float in [-1.0, 1.0]:
		_fl_frame()
		var out := 18.4
		_prism(_rect(sd * (FL_NAVE + out) * 0.5, cv, (out - FL_NAVE) * 0.5, hv), _g + 1.1, _g + FL_LOW, FL_BRICK, none, M_STONE)
		_fl_slope([[sd * (out + 0.3), v0 - 0.3, FL_LOW], [sd * (out + 0.3), v1, FL_LOW], [sd * FL_NAVE, v1, FL_LEAN + 1.0],
				[sd * FL_NAVE, v0 - 0.3, FL_LEAN + 1.0]], FL_COPPER_PALE.darkened(0.05))
		var end := _fl_side(0.0, cv, out, hv, 2)
		var eu := end * 0.5 - sd * (FL_NAVE + out) * 0.5
		_ktri(end * 0.5 - sd * out, _g + FL_LOW, end * 0.5 - sd * FL_NAVE, _g + FL_LOW, end * 0.5 - sd * FL_NAVE,
				_g + FL_LEAN + 1.0, 0.0, FL_BRICK)
		_fl_tracery(eu, 1.2, _g + 3.4, _g + 8.8, "wheel")
		for v: float in FL_CHOIR_FLYERS:
			_fl_flyer(sd, v, out)
		var side := 1 if sd > 0.0 else 3
		var w := _fl_side(0.0, cv, FL_NAVE, hv, side)
		_fl_dentils(0.2, w - 0.2, _g + FL_EAVE - 0.75)
		_kbox(0.0, w, 0.0, 0.3, _g + FL_EAVE - 0.2, _g + FL_EAVE + 0.05, FL_LEDGE)
		for v: float in [-49.3, -55.0]:
			_fl_tracery((v1 - v) if sd > 0.0 else (v - v0), 1.5, _g + 16.8, _g + 22.7, "three")
		w = _fl_side(sd * (FL_NAVE + out) * 0.5, cv, (out - FL_NAVE) * 0.5, hv, side)
		_kbox(0.0, w, 0.0, 0.3, _g + FL_LOW - 0.3, _g + FL_LOW, FL_LEDGE)
		_fl_dentils(0.3, w - 0.3, _g + FL_LOW - 0.85, 0.05, 0.6)
		for v: float in [-49.3, -55.0]:
			_fl_tracery((v1 - v) if sd > 0.0 else (v - v0), 1.1, _g + 3.4, _g + 8.9, "wheel")
		_fl_slope([[sd * (FL_NAVE + 0.3), v0, FL_EAVE], [sd * (FL_NAVE + 0.3), v1, FL_EAVE], [0.0, v1, FL_RIDGE],
				[0.0, v0 + 3.0, FL_RIDGE]], FL_ROOF)
		_fl_turret(sd * 7.4, v0)
	# the apse under its hipped roof
	_fl_frame()
	var apse := _lpoly(FL_APSE)
	_prism(apse, _g + 1.1, _g + FL_EAVE, FL_BRICK, none, M_STONE)
	for i in FL_APSE.size() - 1:
		_fl_slope([[FL_APSE[i][0] * 1.03, FL_APSE[i][1] - 0.2, FL_EAVE], [FL_APSE[i + 1][0] * 1.03, FL_APSE[i + 1][1] - 0.2, FL_EAVE],
				[0.0, v0 + 3.0, FL_RIDGE]], FL_ROOF.darkened(0.05 * (i % 2)))
		_fl_frame()
		var w := kit_front_out(_w(FL_APSE[i][0], FL_APSE[i][1]), _w(FL_APSE[i + 1][0], FL_APSE[i + 1][1]),
				_w((FL_APSE[i][0] + FL_APSE[i + 1][0]) * 0.5, (FL_APSE[i][1] + FL_APSE[i + 1][1]) * 0.5) - _w(0.0, v0 + 2.0))
		_fl_dentils(0.1, w - 0.1, _g + FL_EAVE - 0.75)
		if i == 2:
			# the east gable: a white niche with a dark cross
			_fl_lancet(w * 0.5, 1.9, _g + 14.0, _g + 20.4, 2.5, 0.05, FL_BRICK_DARK, M_STONE, true)
			_fl_lancet(w * 0.5, 1.6, _g + 14.6, _g + 20.4, 2.2, 0.08, FL_WHITE, M_STONE, true)
			_kquad(w * 0.5 - 0.14, w * 0.5 + 0.14, _g + 15.8, _g + 21.4, 0.11, FL_IRON)
			_kquad(w * 0.5 - 0.85, w * 0.5 + 0.85, _g + 19.4, _g + 19.7, 0.13, FL_IRON)
			_fl_stepped_gable(0.2, w - 0.2, FL_EAVE, 6.4, 3, 0.7)
		elif w > 3.0:
			_fl_tracery(w * 0.5, 1.15, _g + 14.6, _g + 21.9, "wheel")
	for p: Array in [[3.4, -68.4], [-3.4, -68.4]]:
		_fl_pier(p[0], p[1], 0.6, 0.7, 1.1, 26.4, 28.4)


## A choir turret: a white collar on an octagonal brick shaft, a bell stage with louvred lancets,
## a slimmer stage, a dark spirelet with a gilt ball.
func _fl_turret(cu: float, cv: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(_fl_oct(cu, cv, 1.75), _g + 1.1, _g + 24.2, FL_BRICK, none, M_STONE)
	_prism(_fl_oct(cu, cv, 1.8), _g + 24.2, _g + 26.4, FL_WHITE, none, M_STONE)
	_ring_slab(_fl_oct(cu, cv, 1.8), _g + 26.4, _g + 26.8, 0.2, FL_LEDGE)
	var ring := _fl_oct(cu, cv, 1.6)
	_prism(ring, _g + 26.8, _g + 31.0, FL_BRICK, FL_LEDGE, M_STONE)
	for k in 8:
		kit_front(ring[k], ring[(k + 1) % 8])
		_fl_lancet(_front_w * 0.5, 0.36, _g + 27.4, _g + 29.6, 0.6, 0.05, FL_LOUVRE.darkened(0.35))
	ring = _fl_oct(cu, cv, 1.15)
	_prism(ring, _g + 31.0, _g + 33.6, FL_BRICK, FL_LEDGE, M_STONE)
	for k in 8:
		kit_front(ring[k], ring[(k + 1) % 8])
		_fl_lancet(_front_w * 0.5, 0.22, _g + 31.5, _g + 32.6, 0.4, 0.05, FL_GLASS)
	_mode = M_STONE
	_frustum(_fl_oct(cu, cv, 1.35), _g + 33.6, _fl_oct(cu, cv, 0.06), _g + 40.2, FL_LEDGE)
	_fl_frame()
	_lbox(cu, cv, 0.16, 0.16, _g + 40.0, _g + 40.4, FL_GOLD, M_STONE, FL_GOLD)
	_lbox(cu, cv, 0.05, 0.05, _g + 40.4, _g + 41.6, FL_GOLD, M_STONE, FL_GOLD)


## The flèche on the crossing: a flared slate foot, an open dark stage, a gilt crown, the spire
## with a gilt ball and cross.
func _fl_fleche() -> void:
	var cv := (FL_TRANSEPT.x + FL_TRANSEPT.y) * 0.5
	var slate := FL_LEDGE.darkened(0.12)
	_mode = M_STONE
	_frustum(_fl_oct(0.0, cv, 3.6), _g + FL_RIDGE - 2.4, _fl_oct(0.0, cv, 1.9), _g + FL_RIDGE + 0.8, FL_ROOF.darkened(0.12))
	_ring_slab(_fl_oct(0.0, cv, 1.9), _g + FL_RIDGE + 0.8, _g + FL_RIDGE + 2.2, 0.4, slate)
	_cap(_fl_oct(0.0, cv, 2.3), _g + FL_RIDGE + 2.23, slate)
	_prism(_fl_oct(0.0, cv, 1.1), _g + FL_RIDGE + 2.2, _g + FL_RIDGE + 7.0, slate.darkened(0.25), slate, M_STONE)
	for p: PackedVector2Array in [_fl_oct(0.0, cv, 1.75)]:
		for k in 8:
			var c := _local(p[k])
			_lbox(c.x, c.y, 0.18, 0.18, _g + FL_RIDGE + 2.2, _g + FL_RIDGE + 6.2, slate, M_STONE, slate)
			_pyramid(_rect(c.x, c.y, 0.24, 0.24), _g + FL_RIDGE + 6.2, _g + FL_RIDGE + 7.4, slate)
	_frustum(_fl_oct(0.0, cv, 1.5), _g + FL_RIDGE + 6.2, _fl_oct(0.0, cv, 1.0), _g + FL_RIDGE + 8.6, slate)
	_prism(_fl_oct(0.0, cv, 1.15), _g + FL_RIDGE + 8.6, _g + FL_RIDGE + 9.5, FL_GOLD, FL_GOLD, M_STONE)
	_frustum(_fl_oct(0.0, cv, 0.9), _g + FL_RIDGE + 9.5, _fl_oct(0.0, cv, 0.1), _g + FL_RIDGE + 15.4, slate)
	_prism(_fl_oct(0.0, cv, 0.36), _g + FL_RIDGE + 15.2, _g + FL_RIDGE + 15.9, FL_GOLD, FL_GOLD, M_STONE)
	_fl_cross(0.0, cv, FL_RIDGE + 15.9, 2.4, FL_GOLD)


func _fl_cross(cu: float, cv: float, y: float, h: float, col: Color) -> void:
	_fl_frame()
	_lbox(cu, cv, 0.09, 0.09, _g + y, _g + y + h, col, M_STONE, col)
	_lbox(cu, cv, h * 0.3, 0.08, _g + y + h * 0.6, _g + y + h * 0.6 + 0.18, col, M_STONE, col)


# --- the west front ---

## The middle bay between the towers and the narrow stair wings outside them: the main portal
## under its gable with the clock, three twin windows over
## groups of white niches, the round window half behind the portal, the gable with its three lancets.
func _fl_west() -> void:
	var none := Color(0, 0, 0, 0)
	_fl_frame()
	_prism(_rect(0.0, 0.0, 4.6, 3.6), _g + 1.1, _g + 30.2, FL_BRICK, FL_ROOF, M_STONE)
	# the nave's roof runs on between the towers to the back of the front gable
	for sd: float in [-1.0, 1.0]:
		_fl_slope([[sd * 3.4, -2.0, 30.2], [sd * 3.4, 3.0, 30.2], [0.0, 3.0, FL_RIDGE], [0.0, -2.0, FL_RIDGE]], FL_ROOF)
	for sd: float in [-1.0, 1.0]:
		_fl_frame()
		_prism(_rect(sd * 13.0, -0.5, 1.3, 3.5), _g + 1.1, _g + 22.6, FL_BRICK, none, M_STONE)
		_fl_slope([[sd * 14.4, -4.0, 22.6], [sd * 14.4, 3.1, 22.6], [sd * 11.9, 3.1, 25.4], [sd * 11.9, -4.0, 25.4]], FL_LEDGE)
		for v: float in [-3.5, 2.7]:
			_fl_pier(sd * 13.9, v, 0.55, 0.7, 1.1, 24.6, 27.0, [[12.6, 15.8], [20.6, 24.0]], sd)
			_fl_pier(sd * 12.7, v, 0.32, 0.32, 22.0, 28.6, 30.4)
		var side := 1 if sd > 0.0 else 3
		var sw := _fl_side(sd * 13.0, -0.5, 1.3, 3.5, side)
		_fl_dentils(0.9, sw - 0.9, _g + 21.9)
		_fl_tracery(sw * 0.5, 1.35, _g + 12.4, _g + 21.3, "rose")
		# the tower's side door with its roundel
		_fl_lancet(sw * 0.5, 1.35, _g + 1.12, _g + 4.6, 1.9, 0.05, FL_BRICK_DARK, M_STONE, true)
		_fl_lancet(sw * 0.5, 0.95, _g + 1.12, _g + 4.6, 1.4, 0.08, FL_IRON, M_STONE, true)
		_fl_wheel(sw * 0.5, _g + 8.6, 0.7, 0.05, 6)
		_kbox(0.0, sw, 0.0, 0.25, _g + 11.2, _g + 11.7, FL_LEDGE)
	# the middle bay's wall
	var w := _fl_side(0.0, 0.0, 4.6, 3.6, 0)
	var m := w * 0.5
	for u: float in [m - 2.4, m, m + 2.4]:
		_fl_tracery(u, 0.84, _g + 18.95, _g + 22.5, "wheel")
		_kbox(u - 1.0, u + 1.0, 0.0, 0.16, _g + 18.45, _g + 18.7, FL_LEDGE)
		for k in 4:
			_fl_lancet(u + (k - 1.5) * 0.5, 0.14, _g + 17.2, _g + 18.15, 0.22, 0.05, FL_WHITE)
	for u: float in [m - 1.75, m, m + 1.75]:
		_fl_lancet(u, 0.36, _g + 25.5, _g + 26.6, 0.4, 0.05, FL_WHITE)
	_fl_dentils(0.6, w - 0.6, _g + 23.9)
	_kbox(0.0, w, 0.0, 0.5, _g + FL_LEDGE_Y, _g + FL_LEDGE_Y + 0.5, FL_LEDGE)
	_kbox(0.4, w - 0.4, 0.0, 0.15, _g + 16.4, _g + 16.7, FL_LEDGE)
	for u: float in [m - 3.2, m + 3.2]:
		_fl_lancet(u, 0.3, _g + 12.4, _g + 15.3, 0.5, 0.05, FL_WHITE)
	_fl_round(m, _g + 14.0, 1.8, 0.04, FL_BRICK_DARK, 16)
	_fl_round(m, _g + 14.0, 1.6, 0.07, FL_BRICK, 16)
	_fl_wheel(m, _g + 14.0, 1.4, 0.1, 10)
	# the gable: three tall leaded lancets, tight white niches up both slopes and in the point
	_kbox(0.0, w, 0.0, 0.25, _g + 27.2, _g + 27.5, FL_LEDGE)
	_fl_gablet(m - 3.0, m + 3.0, 30.2, 5.0, 0.8)
	for sd: float in [-1.0, 1.0]:
		for q: Array in [[3.35, 32.0], [0.8, 34.9]]:
			_kbox(m + sd * q[0] - 0.22, m + sd * q[0] + 0.22, -0.6, 0.2, _g + q[1] - 1.9, _g + q[1], FL_BRICK)
			_pyramid(_rect(m + sd * q[0], -0.24, 0.28, 0.42), _g + q[1], _g + q[1] + 0.6, FL_LEDGE)
		for k in 5:
			_fl_lancet(m + sd * (2.2 - 0.27 * k), 0.13, _g + 30.05 + 0.45 * k, _g + 30.5 + 0.45 * k, 0.2, 0.07, FL_WHITE)
		_fl_lancet(m + sd * 0.42, 0.13, _g + 32.75, _g + 33.1, 0.2, 0.07, FL_WHITE)
		_fl_lancet(m + sd * 0.27, 0.12, _g + 33.35, _g + 33.65, 0.2, 0.07, FL_WHITE)
		for q: float in [3.45, 4.0]:
			_fl_lancet(m + sd * q, 0.13, _g + 29.2, _g + 29.6, 0.2, 0.05, FL_WHITE)
	_fl_lancet(m, 0.16, _g + 33.85, _g + 34.2, 0.35, 0.07, FL_WHITE)
	for q: Array in [[0.0, 0.46, 31.6], [-1.75, 0.42, 29.4], [1.75, 0.42, 29.4]]:
		_fl_lancet(m + q[0], q[1] + 0.16, _g + 27.8, _g + q[2], 0.95, 0.06, FL_BRICK_DARK)
		_fl_lancet(m + q[0], q[1], _g + 27.9, _g + q[2], 0.75, 0.09, FL_GLASS)
		_kquad(m + q[0] - 0.05, m + q[0] + 0.05, _g + 27.9, _g + q[2] + 0.6, 0.12, FL_LEAD)
	# the portals and the slate ledge over them
	_fl_portal(0.0, 3.7, 9.4, 14.8, 2.5, 6.0, 3.4, 1.4, 5.4)
	_fl_side(0.0, FL_FRONT + 0.8, 3.7, 0.6, 0)
	_fl_round(3.7, _g + 11.6, 0.85, 0.06, FL_IRON, 12)
	_fl_round(3.7, _g + 11.6, 0.72, 0.09, FL_GOLD, 12)
	_fl_round(3.7, _g + 11.6, 0.5, 0.11, FL_IRON, 10)
	_kdiag(3.7, _g + 11.6, 3.7, _g + 12.2, 0.05, 0.14, FL_GOLD)
	_kdiag(3.7, _g + 11.6, 4.1, _g + 11.4, 0.05, 0.14, FL_GOLD)
	for sd: float in [-1.0, 1.0]:
		_fl_pier(sd * 4.05, FL_FRONT + 0.75, 0.42, 0.6, 1.1, 8.0, 9.0, [[5.6, 7.8]])
	_fl_frame()
	for k in 3:
		_lbox(0.0, FL_FRONT + 1.7 + 0.45 * k, 4.4 - 0.3 * k, 0.45, _g - 0.6, _g + 0.75 - 0.25 * k, FL_BASE, M_STONE,
				FL_BASE.lightened(0.04))


## A gabled brick portal standing out of the front at u: half width `hu`, eave, apex, the pointed
## recess (half width, springing, peak), the door (half width, top) and the mosaic between them.
func _fl_portal(cu: float, hu: float, eave: float, apex: float, rw: float, spring: float, peak: float, dw: float, dt: float) -> void:
	var none := Color(0, 0, 0, 0)
	_fl_frame()
	_prism(_rect(cu, FL_FRONT + 0.8, hu, 0.6), _g + 1.1, _g + eave, FL_BRICK, none, M_STONE)
	_lbox(cu, FL_FRONT + 0.85, hu + 0.1, 0.65, _g - 0.6, _g + 1.1, FL_BASE, M_STONE, FL_BASE.lightened(0.05))
	var w := _fl_side(cu, FL_FRONT + 0.8, hu, 0.6, 0)
	var m := w * 0.5
	_fl_gablet(0.0, w, eave, apex - eave, 0.9, 5)
	for k in 3:
		var q := 1.0 - 0.13 * k
		_fl_lancet(m, rw * q, _g + 1.12, _g + spring, peak * q, 0.05 + 0.04 * k, [FL_BRICK_DARK, FL_BRICK, FL_BRICK_DARK][k],
				M_STONE, true)
	_fl_lancet(m, rw * 0.64, _g + dt, _g + spring, peak * 0.64, 0.17, FL_MOSAIC, M_STONE, true)
	_fl_lancet(m, rw * 0.2, _g + dt + 0.2, _g + spring + 0.1, peak * 0.3, 0.2, FL_GOLD)
	_kquad(m - dw, m + dw, _g + 0.6, _g + dt - 0.1, 0.18, FL_IRON)
	_kquad(m - 0.03, m + 0.03, _g + 0.6, _g + dt - 0.1, 0.2, FL_LEDGE)


## A tower at u `cu` on side `sd`: the square shaft with its traceried window and side portal, the
## second stage with gablets, the octagon with white niches, the louvred belfry with eight
## gablets, the copper cone, the gallery and the slim crocketed spire.
func _fl_tower(cu: float, sd: float) -> void:
	var none := Color(0, 0, 0, 0)
	var h := FL_TOWER_H
	var cv := FL_FRONT - h
	_fl_frame()
	_prism(_rect(cu, cv, h, h), _g + 1.1, _g + FL_LEDGE_Y, FL_BRICK, none, M_STONE)
	_mode = M_STONE
	_frustum(_rect(cu, cv, h + 0.35, h + 0.35), _g + FL_LEDGE_Y, _rect(cu, cv, h - 0.4, h - 0.4), _g + FL_LEDGE_Y + 1.0, FL_LEDGE)
	# corner piers: two stages with tall white niches, then slim pinnacles
	for pu: float in [-1.0, 1.0]:
		_fl_pier(cu + pu * h, FL_FRONT + 0.25, 0.62, 0.75, 1.1, 27.9, 29.6, [[12.0, 16.0], [23.6, 27.7]], pu)
		for pv: float in [-1.0, 1.0]:
			_fl_pier(cu + pu * (h - 0.3), cv + pv * (h - 0.3), 0.36, 0.36, FL_LEDGE_Y, 31.8, 33.6)
	_fl_pier(cu + sd * h, cv - h + 0.3, 0.75, 0.62, 1.1, 27.9, 29.6, [[23.6, 27.7]], sd)
	# the front: the side portal, the big window, the frieze
	var w := _fl_side(cu, cv, h, h, 0)
	_fl_tracery(w * 0.5, 1.65, _g + 12.2, _g + 22.6, "rose")
	_fl_dentils(0.7, w - 0.7, _g + 23.9)
	_kbox(0.0, w, 0.0, 0.45, _g + 11.1, _g + 11.8, FL_LEDGE)
	_fl_portal(cu, 2.3, 7.8, 12.6, 1.5, 3.9, 2.3, 0.95, 3.7)
	_fl_side(cu, FL_FRONT + 0.8, 2.3, 0.6, 0)
	_fl_round(2.3, _g + 9.2, 0.72, 0.06, FL_TRACERY, 12)
	for k in 4:
		var a := PI / 4.0 + k * PI / 2.0
		_fl_round(2.3 + cos(a) * 0.32, _g + 9.2 + sin(a) * 0.32, 0.25, 0.09, FL_GLASS, 6)
	# a bishop's crest on the pier beside the main door
	w = _fl_side(cu - sd * h, FL_FRONT + 0.25, 0.62, 0.75, 0)
	_fl_round(w * 0.5, _g + 10.0, 0.5, 0.04, FL_WHITE, 10)
	_fl_round(w * 0.5, _g + 9.95, 0.26, 0.07, FL_CREST if sd < 0.0 else FL_GOLD, 6)
	# the outer side over the stair wing's roof, and the back over the aisle
	for s: int in [1 if sd > 0.0 else 3, 2]:
		w = _fl_side(cu, cv, h, h, s)
		_fl_dentils(0.7, w - 0.7, _g + 23.9)
	# the second stage
	var h2 := h - 0.4
	_fl_frame()
	_prism(_rect(cu, cv, h2, h2), _g + FL_LEDGE_Y, _g + FL_OCT, FL_BRICK, FL_LEDGE, M_STONE)
	for s: int in [0, 2, 1 if sd > 0.0 else 3]:  # the fourth side is behind the middle bay
		w = _fl_side(cu, cv, h2, h2, s)
		var m := w * 0.5
		_fl_tracery(m, 1.0, _g + 25.7, _g + 29.8, "wheel")
		for q: float in [-2.2, 2.2]:
			_fl_lancet(m + q, 0.3, _g + 25.8, _g + 27.4, 0.4, 0.05, FL_WHITE)
		_fl_gablet(m - 1.6, m + 1.6, 29.3, 3.0, 0.4, 0, 30.9)
		for q: float in [-1.75, 1.75]:
			_kbox(m + q - 0.2, m + q + 0.2, -0.1, 0.2, _g + 28.4, _g + 31.2, FL_BRICK)
			_pyramid(_rect(m + q, 0.03, 0.26, 0.2), _g + 31.2, _g + 31.8, FL_LEDGE)
	# the octagon: white niches with a slit, corner piers with white niches on the diagonals
	for pu: float in [-1.0, 1.0]:
		for pv: float in [-1.0, 1.0]:
			_fl_pier(cu + pu * 2.75, cv + pv * 2.75, 0.52, 0.54, FL_OCT, 37.6, 39.0, [[33.4, 37.0]], pu)
			_fl_side(cu + pu * 2.75, cv + pv * 2.75, 0.52, 0.54, 2)
			_fl_lancet(0.52, 0.3, _g + 33.4, _g + 36.6, 0.4, 0.04, FL_WHITE)
	var ring := _fl_oct(cu, cv, 3.1)
	_prism(ring, _g + FL_OCT, _g + FL_BELL, FL_BRICK, none, M_STONE)
	for k in 8:
		w = kit_front(ring[k], ring[(k + 1) % 8])
		var m := w * 0.5
		_fl_dentils(0.1, w - 0.1, _g + 39.1, 0.05, 0.42)
		if k % 2 == 0:
			_fl_lancet(m, 0.66, _g + 32.4, _g + 37.0, 1.1, 0.04, FL_BRICK_DARK)
			_fl_lancet(m, 0.48, _g + 32.6, _g + 36.9, 0.9, 0.07, FL_WHITE)
			_fl_lancet(m, 0.2, _g + 35.4, _g + 36.7, 0.35, 0.1, FL_GLASS)
		else:
			_fl_lancet(m, 0.4, _g + 32.6, _g + 36.9, 0.8, 0.04, FL_WHITE)
	_ring_slab(ring, _g + FL_BELL - 0.6, _g + FL_BELL, 0.42, FL_LEDGE)
	_mode = M_STONE
	_frustum(_ring_out(ring, 0.42), _g + FL_BELL, ring, _g + FL_BELL + 0.7, FL_LEDGE)
	_fl_belfry(cu, cv)
	_fl_spire(cu, cv)


## The belfry: a tall louvred lancet on every face, a gablet over each with a copper-edged roof,
## a slim pinnacle on every corner.
func _fl_belfry(cu: float, cv: float) -> void:
	var ring := _fl_oct(cu, cv, 3.0)
	_prism(ring, _g + FL_BELL, _g + FL_CONE, FL_BRICK, Color(0, 0, 0, 0), M_STONE)
	for k in 8:
		var w := kit_front(ring[k], ring[(k + 1) % 8])
		var m := w * 0.5
		# grey slats close together right up into the point, in a stepped brick order
		_fl_lancet(m, 0.88, _g + 41.1, _g + 48.0, 2.1, 0.125, FL_BRICK_DARK, M_STONE, true)
		_fl_lancet(m, 0.6, _g + 41.2, _g + 47.8, 1.6, 0.16, FL_LOUVRE, M_STONE, true)
		for q in 11:
			var half := 0.6 if q < 10 else 0.5
			_kquad(m - half, m + half, _g + 41.5 + q * 0.7, _g + 41.78 + q * 0.7, 0.195, FL_IRON)
		var apex := _g + 52.0
		_ktri(0.0, _g + FL_CONE - 0.6, w, _g + FL_CONE - 0.6, m, apex, 0.08, FL_BRICK)
		_kdiag(0.0, _g + FL_CONE - 0.4, m, apex, 0.09, 0.23, FL_COPPER_DARK)
		_kdiag(w, _g + FL_CONE - 0.4, m, apex, 0.09, 0.265, FL_COPPER_DARK)
		var tip := _w(m, 0.1)
		var back := _w(m, -0.75)
		for e: float in [0.0, w]:
			var foot := _w(e, 0.1)
			var n := Vector3(_a.x, 0.6, _a.y) if e > 0.0 else Vector3(-_a.x, 0.6, -_a.y)
			_mode = M_STONE
			_tri(Vector3(foot.x, _g + FL_CONE - 0.6, foot.y), Vector3(tip.x, apex, tip.y), Vector3(back.x, apex, back.y), n.normalized(),
					FL_COPPER, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_fl_frame()
	for p: Vector2 in ring:
		var c := _local(p)
		_lbox(c.x, c.y, 0.15, 0.15, _g + FL_BELL + 0.6, _g + 51.4, FL_BRICK, M_STONE, FL_BRICK)
		_pyramid(_rect(c.x, c.y, 0.2, 0.2), _g + 51.4, _g + 52.2, FL_LEDGE)


## The copper cone, the dark gallery and the spire with its fourteen rings of crockets; at night
## its walls take the cool wash of photo 5.
func _fl_spire(cu: float, cv: float) -> void:
	var warm := _flood_frac
	_flood_frac = FLOOD_COOL
	_mode = M_STONE
	_frustum(_fl_oct(cu, cv, 2.95), _g + FL_CONE, _fl_oct(cu, cv, 2.25), _g + FL_GALLERY, FL_COPPER)
	var deck := _fl_oct(cu, cv, 2.25)
	_ring_slab(deck, _g + FL_GALLERY - 0.4, _g + FL_GALLERY, 0.4, FL_IRON)
	_cap(deck, _g + FL_GALLERY, FL_IRON)
	var rail := _fl_oct(cu, cv, 2.55)
	for k in 8:
		var a := rail[k]
		var b := rail[(k + 1) % 8]
		for y: float in [0.6, 1.2]:
			_beam(Vector3(a.x, _g + FL_GALLERY + y, a.y), Vector3(b.x, _g + FL_GALLERY + y, b.y), 0.09, FL_IRON, false)
		for t: float in [0.0, 0.5]:
			var p := a.lerp(b, t)
			_beam(Vector3(p.x, _g + FL_GALLERY, p.y), Vector3(p.x, _g + FL_GALLERY + 1.2, p.y), 0.09, FL_IRON, false)
	_mode = M_STONE
	var foot := 1.95
	_frustum(_fl_oct(cu, cv, foot), _g + FL_GALLERY, _fl_oct(cu, cv, 0.13), _g + FL_TIP, FL_COPPER)
	var rings := 14
	for i in rings:
		var t := (i + 0.7) / (rings + 0.5)
		var y := _g + lerpf(FL_GALLERY, FL_TIP, t)
		var r := lerpf(foot, 0.13, t)
		var lower := _fl_oct(cu, cv, r + 0.11)
		_frustum(lower, y - 0.14, _fl_oct(cu, cv, r + 0.07), y + 0.14, FL_COPPER_DARK)
		var hook := lerpf(0.42, 0.22, t)
		var c := _w(cu, cv)
		for p: Vector2 in lower:
			var out := (p - c).normalized()
			var side := Vector2(-out.y, out.x)
			var e := p + out * hook
			for s: float in [-1.0, 1.0]:
				_tri(Vector3(p.x, y - 0.2, p.y), Vector3(e.x, y + 0.24, e.y), Vector3(p.x, y + 0.22, p.y),
						Vector3(side.x, 0.0, side.y) * s, FL_COPPER_DARK, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_prism(_fl_oct(cu, cv, 0.3), _g + FL_TIP - 0.2, _g + FL_TIP + 0.3, FL_COPPER_DARK, FL_COPPER_DARK, M_STONE)
	_fl_cross(cu, cv, FL_TIP + 0.3, FL_CROSS - FL_TIP - 0.3, FL_COPPER_DARK)
	_flood_frac = warm
	_mode = M_LAMP
	for k in range(0, 8, 2):
		var p := _local((rail[k] + rail[(k + 1) % 8]) * 0.5)
		_lbox(p.x, p.y, 0.14, 0.14, _g + FL_GALLERY, _g + FL_GALLERY + 0.3, FL_CYAN, M_LAMP, FL_CYAN)
	_mode = M_STONE
