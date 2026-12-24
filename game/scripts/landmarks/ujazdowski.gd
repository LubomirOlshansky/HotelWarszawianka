extends "res://scripts/landmarks/shared.gd"
## Zamek Ujazdowski and the Laboratorium beside it (2026-12-24, the place of a still reel). One part
## of landmarks.gd (its PARTS list): it may use this file, shared.gd, common.gd and the facade kit,
## never another part.
##
## The castle was first built from its OpenStreetMap outline alone (2026-11-01): wings 10 m deep and
## 9 m high round a courtyard of 31 x 42 m, round towers with witches' hats, a classical portal. The
## 3D view, GUGiK's roof model and photos show another house, built here: wings 16 m deep, 13 m to the
## eave and 21.8 m to the ridge, a courtyard of only 23 x 17.5 m under a white tent roof, six-sided
## towers of three storeys under green copper bells, rows of barrel dormers looking into the court,
## tall white chimneys on every ridge, and to the escarpment one projecting bay whose own hipped roof
## stands over the ridge. Specs docs/landmarks/specs/ujazdowski.md and ujazdowski_lab.md.
##
## Castle frame: origin UJ_O, u along the north wall (2.25 degrees off east), +v south; heights over
## the ground _g. Side 0 is the west front (the entrance), 1 north, 2 east, 3 south.

const UJ_O := Vector2(460.5, 1601.7)
const UJ_ANGLE := 0.03927
const UJ_WALL := Color("#efece4")
const UJ_BASE := Color("#c9c4b8")
const UJ_TRIM := Color("#d9d4c7")
const UJ_HOOD := Color("#5c6462")       # the sheet-metal tops of hoods and string courses
const UJ_COPPER := Color("#74a592")
const UJ_COPPER_SHADE := Color("#679583")
const UJ_BELL := Color("#5f9482")
const UJ_GLASS := Color("#3a4148")
const UJ_SASH := Color("#e6e2d8")
const UJ_TENT := Color("#fcfcfa")
const UJ_GATE := Color("#4b3b2e")
const UJ_FLUE := Color("#b3aea2")
## The walls [u0, v0, u1, v1], the courtyard's and the ridge's rectangles.
const UJ_BOX := [-27.4, -25.5, 23.4, 26.0]
const UJ_COURT := [-11.0, -8.3, 12.2, 9.2]
const UJ_RIDGE := [-22.5, -20.6, 17.55, 20.85]
const UJ_BAY := [23.4, -12.2, 29.3, 12.5]
const UJ_EAVE := 13.0
const UJ_KICK := 14.2                    # the roof's flatter foot ends here
const UJ_TOP := 21.8
const UJ_BAY_EAVE := 12.4
const UJ_BAY_TOP := 24.1
## The corner towers: [u, v, the first corner's angle in degrees].
const UJ_TOWERS := [[-28.0, -25.9, 15.0], [23.7, -26.1, 45.0], [-27.7, 26.5, 45.0], [23.9, 26.5, 15.0]]
const UJ_TOWER_R := 3.45
const UJ_TOWER_TOP := 20.0
## The copper bell over a tower: [radius, height], then the onion and its point.
const UJ_HELM := [[3.95, 20.35], [3.7, 21.1], [3.25, 23.2], [2.55, 24.7], [1.5, 25.6], [0.5, 25.9], [0.45, 27.4],
		[1.1, 27.5], [0.85, 28.2], [0.15, 29.1]]
## Window axes along each front, metres from its left end seen from outside; the ground floor's.
const UJ_WEST_UP := [2.1, 5.6, 10.3, 15.0, 18.7, 22.6, 26.3, 30.0, 34.7, 39.4, 42.8]
const UJ_WEST_LOW := [2.1, 5.6, 10.3, 15.0, 18.7, 26.3, 30.0, 34.7, 39.4, 42.8]
const UJ_SOUTH_UP := [3.4, 6.7, 17.8, 21.8, 26.0, 30.1, 34.2, 38.5, 41.7]
const UJ_SOUTH_LOW := [6.7, 17.8, 21.8, 26.0, 30.1, 34.2, 38.5]
const UJ_NORTH_UP := [3.3, 6.6, 10.8, 14.8, 19.0, 23.1, 27.3, 38.7, 42.2]
const UJ_NORTH_LOW := [3.3, 6.6, 10.8, 19.0, 23.1, 32.7, 38.7, 42.2]
const UJ_SILL_LOW := 1.7
const UJ_SILL_UP := 6.9
const UJ_STRING := 5.3


func _find_ujazdowski() -> void:
	var ring := _landmark("Zamek Ujazdowski")
	if ring.size() >= 3:
		_add_site("ujazdowski", [ring])
	var lab := _landmark_near("Laboratorium", UJ_LAB_O, 40.0)
	if lab.size() >= 3:
		_add_site("ujazdowski_lab", [lab])


func _build_ujazdowski(site: Dictionary) -> void:
	var ring: PackedVector2Array = (site["zone"] as Array)[0]
	_uj_frame()
	_g = _ground_under(ring)
	_mode = M_STONE
	_uj_walls()
	_uj_roof()
	_uj_bay()
	for side in 4:
		_uj_front(side)
	for t: Array in UJ_TOWERS:
		_uj_tower(t[0], t[1], t[2])
	_uj_frame()
	_mode = M_STONE
	_collide(ring)


func _uj_frame() -> void:
	_o = UJ_O
	_a = Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))
	_b = Vector2(-_a.y, _a.x)
	_face = 0.0


## A rectangle [u0, v0, u1, v1] of the castle's plan, grown by `d`.
func _uj_ring(r: Array, d := 0.0) -> PackedVector2Array:
	return _lpoly([[r[0] - d, r[1] - d], [r[2] + d, r[1] - d], [r[2] + d, r[3] + d], [r[0] - d, r[3] + d]])


## Outer walls with their plinth and cornice, the court's walls and its tent roof.
func _uj_walls() -> void:
	var none := Color(0, 0, 0, 0)
	_prism(_uj_ring(UJ_BOX), _g - 0.6, _g + UJ_EAVE, UJ_WALL, none, M_STONE)
	_prism(_uj_ring(UJ_BOX, 0.12), _g - 0.6, _g + 0.8, UJ_BASE, UJ_BASE, M_STONE, M_STONE)
	_prism(_uj_ring(UJ_BOX, 0.45), _g + UJ_EAVE - 0.7, _g + UJ_EAVE - 0.05, UJ_TRIM, none, M_STONE)
	_soffit(_uj_ring(UJ_BOX, 0.45), _g + UJ_EAVE - 0.7, UJ_TRIM.darkened(0.15))
	var c := UJ_COURT
	var mid := _w((c[0] + c[2]) * 0.5, (c[1] + c[3]) * 0.5)
	var court := _uj_ring(c)
	for i in 4:
		var a := court[i]
		var b := court[(i + 1) % 4]
		_wall(a, b, _g - 0.2, _g + UJ_EAVE, (mid - (a + b) * 0.5).normalized(), UJ_WALL)
	# the white tent over the whole court: two shallow slopes, the ridge along u
	var y0 := _g + 12.5
	var y1 := _g + 13.9
	var vm: float = (c[1] + c[3]) * 0.5
	var u0: float = c[0] + 0.35
	var u1: float = c[2] - 0.35
	for v: float in [c[1] + 0.35, c[3] - 0.35]:
		kit_seamed_pitch(Vector3(u0, y0, v), Vector3(u1, y0, v), Vector3(u0, y1, vm), Vector3(u1, y1, vm), UJ_TENT, 5.7)
		_lbox((u0 + u1) * 0.5, v, (u1 - u0) * 0.5, 0.06, y0 - 0.7, y0 - 0.02, UJ_TENT.darkened(0.06))
	for u: float in [u0, u1]:
		var p := [_w(u, c[1] + 0.35), _w(u, c[3] - 0.35), _w(u, vm)]
		var out := _a * (-1.0 if u == u0 else 1.0)
		var uv := Vector2(-1, -1)
		_tri(Vector3(p[0].x, y0, p[0].y), Vector3(p[1].x, y0, p[1].y), Vector3(p[2].x, y1, p[2].y),
				Vector3(out.x, 0, out.y), UJ_TENT.darkened(0.06), uv, uv, uv, -1.0)


## The ring roof: steep outer slopes with a flatter foot, long inner slopes down to the court, the
## chimneys, the court's barrel dormers and the few pointed ones outside.
func _uj_roof() -> void:
	var eave := _uj_corners(UJ_BOX, 0.75)
	var kick := _uj_corners(UJ_BOX, -0.75)
	var ridge := _uj_corners(UJ_RIDGE, 0.0)
	var court := _uj_corners(UJ_COURT, -0.3)
	for i in 4:
		var j := (i + 1) % 4
		var tone := UJ_COPPER if i % 2 == 0 else UJ_COPPER_SHADE
		kit_seamed_pitch(_uj_at(eave[i], UJ_EAVE - 0.05), _uj_at(eave[j], UJ_EAVE - 0.05), _uj_at(kick[i], UJ_KICK),
				_uj_at(kick[j], UJ_KICK), tone.darkened(0.05), 60.0)
		kit_seamed_pitch(_uj_at(kick[i], UJ_KICK), _uj_at(kick[j], UJ_KICK), _uj_at(ridge[i], UJ_TOP),
				_uj_at(ridge[j], UJ_TOP), tone, 60.0)  # plain: from above the old sheets read as one
		kit_seamed_pitch(_uj_at(court[i], UJ_EAVE - 0.1), _uj_at(court[j], UJ_EAVE - 0.1), _uj_at(ridge[i], UJ_TOP),
				_uj_at(ridge[j], UJ_TOP), tone, 60.0)
		var lift := 0.06 * (i % 2)  # the caps cross at the corners: never on one level
		_beam(_uj_world(ridge[i], UJ_TOP + lift), _uj_world(ridge[j], UJ_TOP + lift), 0.3 + lift, UJ_BELL)
	for u: float in [-16.9, -3.8, 4.4, 14.5]:
		_uj_chimney(u, UJ_RIDGE[1] + 0.4, 0.6, 1.5)
	for u: float in [-18.5, -12.1, 2.2, 12.6]:
		_uj_chimney(u, UJ_RIDGE[3] - 0.4, 0.6, 1.5)
	for v: float in [-18.0, 14.5]:
		_uj_chimney(UJ_RIDGE[0] + 0.6, v, 1.9, 0.65)
	for v: float in [-17.0, 15.8]:
		_uj_chimney(UJ_RIDGE[2] - 0.5, v, 1.9, 0.65)
	for u: float in [-8.6, -4.8, -0.9, 2.9, 6.6, 10.5]:
		_uj_dormer(Vector2(u, UJ_COURT[1] - 0.7), Vector2(0, 1))
		_uj_dormer(Vector2(u - 0.4, UJ_COURT[3] + 0.7), Vector2(0, -1))
	for v: float in [-7.4, -4.1, -0.8, 2.5, 5.8]:
		_uj_dormer(Vector2(UJ_COURT[0] - 0.7, v), Vector2(1, 0))
		_uj_dormer(Vector2(UJ_COURT[2] + 0.7, v), Vector2(-1, 0))
	_uj_frame()
	# the outer slopes' four pointed dormers a side, a window's width
	var y := _g + UJ_KICK + 1.5
	for u: float in [-19.6, -8.1, 0.6, 13.8]:
		kit_peak_dormer(_w(u, UJ_BOX[3] - 1.2), _b, y, 1.9, 1.7, 1.83, UJ_COPPER, UJ_GLASS)
	for u: float in [-18.4, -4.6, 2.6, 15.6]:
		kit_peak_dormer(_w(u, UJ_BOX[1] + 1.2), -_b, y, 1.9, 1.7, 1.83, UJ_COPPER_SHADE, UJ_GLASS)


func _uj_corners(r: Array, d: float) -> Array[Vector2]:
	return [Vector2(r[0] - d, r[1] - d), Vector2(r[2] + d, r[1] - d), Vector2(r[2] + d, r[3] + d), Vector2(r[0] - d, r[3] + d)]


## A point of the frame as `kit_seamed_pitch` takes it: (u, absolute height, v).
func _uj_at(p: Vector2, h: float) -> Vector3:
	return Vector3(p.x, _g + h, p.y)


func _uj_world(p: Vector2, h: float) -> Vector3:
	var q := _w(p.x, p.y)
	return Vector3(q.x, _g + h, q.y)


## A plastered stack astride the ridge with its dark flues.
func _uj_chimney(u: float, v: float, hu: float, hv: float) -> void:
	_lbox(u, v, hu, hv, _g + UJ_TOP - 2.6, _g + UJ_TOP + 1.7, UJ_WALL)
	_lbox(u, v, hu + 0.12, hv + 0.12, _g + UJ_TOP + 1.7, _g + UJ_TOP + 1.95, UJ_TRIM, M_STONE, UJ_TRIM)
	_lbox(u, v, hu - 0.14, hv - 0.14, _g + UJ_TOP + 1.95, _g + UJ_TOP + 2.35, UJ_FLUE, M_STONE, UJ_FLUE.darkened(0.3))


## One of the court's barrel dormers: its window at `at` (castle plan), facing `out` (castle plan).
func _uj_dormer(at: Vector2, out: Vector2) -> void:
	_uj_frame()
	var p := _w(at.x, at.y)
	var o := _a * out.x + _b * out.y
	_o = p
	_b = o
	_a = Vector2(-o.y, o.x)
	var y0 := _g + UJ_EAVE + 0.3
	var y1 := _g + 15.9
	_lbox(0.0, -1.9, 0.95, 1.9, y0 - 0.6, y1, UJ_COPPER_SHADE.darkened(0.1), M_STONE)
	_frustum(_rect(0.0, -1.85, 1.1, 2.0), y1, _rect(0.0, -1.85, 0.55, 2.0), y1 + 0.42, UJ_COPPER.lightened(0.08), UJ_COPPER.lightened(0.14))
	kit_casement(0.0, y0 + 0.4, 1.7, 0.62, UJ_SASH, UJ_GLASS, Bars.CROSS, false)


## The bay over the escarpment with its own roof standing above the ridge, three arches at its foot.
func _uj_bay() -> void:
	_uj_frame()
	var none := Color(0, 0, 0, 0)
	_prism(_uj_ring(UJ_BAY), _g - 0.6, _g + UJ_BAY_EAVE, UJ_WALL, none, M_STONE)
	_prism(_uj_ring(UJ_BAY, 0.12), _g - 0.6, _g + 0.8, UJ_BASE, UJ_BASE, M_STONE, M_STONE)
	_prism(_uj_ring(UJ_BAY, 0.45), _g + UJ_BAY_EAVE - 0.7, _g + UJ_BAY_EAVE - 0.05, UJ_TRIM, none, M_STONE)
	var e := UJ_BAY_EAVE - 0.05
	var n0 := _uj_at(Vector2(30.05, -12.95), e)
	var s0 := _uj_at(Vector2(30.05, 13.25), e)
	var n1 := _uj_at(Vector2(18.9, -6.7), UJ_BAY_TOP)
	var s1 := _uj_at(Vector2(18.9, 6.8), UJ_BAY_TOP)
	var nc := _uj_at(Vector2(17.5, -7.8), UJ_TOP)
	var sc := _uj_at(Vector2(17.5, 7.9), UJ_TOP)
	var nv := _uj_at(Vector2(22.9, -12.95), e + 0.5)
	var sv := _uj_at(Vector2(22.9, 13.25), e + 0.5)
	kit_seamed_pitch(n0, s0, n1, s1, UJ_COPPER, 1.6)
	for f: Array in [[nc, n0, n1], [nv, n0, nc], [s0, sc, s1], [s0, sv, sc]]:
		kit_seamed_pitch(f[0], f[1], f[2], f[2], UJ_COPPER_SHADE, 60.0)
	kit_seamed_pitch(nc, sc, n1, s1, UJ_COPPER, 60.0)
	_beam(_uj_world(Vector2(18.9, -6.7), UJ_BAY_TOP), _uj_world(Vector2(18.9, 6.8), UJ_BAY_TOP), 0.3, UJ_BELL)
	kit_front_out(_w(29.3, -12.2), _w(29.3, 12.5), _a)
	for u: float in [8.2, 11.8, 15.4]:
		_arch_panel(_w(u, 0.0), _a, _b, 1.45, _g + 0.8, _g + 2.9, UJ_TRIM, 0.03, M_STONE)
		_arch_panel(_w(u, 0.0), _a, _b, 1.15, _g + 0.8, _g + 2.9, UJ_GLASS, 0.07, _lit(u, _g + 1.0))
		_uj_opening(u, UJ_SILL_UP - 0.5, 2.8, true)
	_uj_opening(21.1, UJ_SILL_UP - 0.5, 2.8, true)
	_uj_opening(21.1, UJ_SILL_LOW, 1.9, false)
	_uj_opening(1.9, UJ_SILL_UP + 1.1, 1.2, false, 0.5)
	_uj_opening(4.2, UJ_SILL_UP + 0.4, 1.2, false, 0.5)
	kit_ledge(0.0, _front_w, _g + UJ_STRING, 0.2, UJ_HOOD, 0.16)


## One long front: window rows, the metal-topped string course, the gate or the small doors.
func _uj_front(side: int) -> void:
	_uj_frame()
	var c := _uj_ring(UJ_BOX)
	match side:
		0:
			_uj_frame_side(c[0], c[3], -_a, 2.3)
			for u: float in UJ_WEST_UP:
				_uj_opening(u, UJ_SILL_UP, 2.6, true)
			for u: float in UJ_WEST_LOW:
				_uj_opening(u, UJ_SILL_LOW, 2.0, false)
			_arch_panel(_w(22.6, 0.0), _a, _b, 2.0, _g, _g + 2.9, UJ_TRIM.darkened(0.08), 0.06, M_STONE)
			_arch_panel(_w(22.6, 0.0), _a, _b, 1.45, _g, _g + 2.9, UJ_GATE, 0.1, M_STONE)
			_kbox(22.3, 22.9, -0.02, 0.24, _g + 4.3, _g + 5.0, UJ_TRIM)
			for sd: float in [-1.0, 1.0]:
				_kbox(22.6 + sd * 2.5 - 0.14, 22.6 + sd * 2.5 + 0.14, 0.05, 0.35, _g + 2.7, _g + 3.2, HOTEL_LAMP, M_LAMP)
			_mode = M_STONE
			kit_ledge(0.0, _front_w, _g + UJ_STRING, 0.2, UJ_HOOD, 0.16)
			_uj_banner(11.4, [Color("#23252b"), Color("#e7a23a"), Color("#d8508a")])
			_uj_banner(33.6, [Color("#2f4a8c"), Color("#efe9dc"), Color("#e2553d")])
		1:
			_uj_frame_side(c[1], c[0], -_b, 2.6)
			for u: float in UJ_NORTH_UP:
				_uj_opening(u, UJ_SILL_UP, 2.6, true)
			for u: float in UJ_NORTH_LOW:
				_uj_opening(u, UJ_SILL_LOW, 2.0, false)
			_uj_opening(32.7, UJ_SILL_UP + 1.6, 1.0, false, 0.5)
			kit_door(14.8, _g, 2.9, 0.9, UJ_TRIM, UJ_GATE)
			kit_door(27.3, _g, 2.9, 0.9, UJ_TRIM, UJ_GATE)
			kit_ledge(0.0, _front_w, _g + UJ_STRING, 0.2, UJ_HOOD, 0.16)
		2:
			_uj_frame_side(c[2], c[1], _a, 2.7)
			for u: float in [2.8, 6.8, 36.3, 40.2]:
				_uj_opening(u, UJ_SILL_UP, 2.6, true)
				_uj_opening(u, UJ_SILL_LOW, 2.0, false)
			for r: Array in [[0.0, 10.8], [35.5, _front_w]]:
				kit_ledge(r[0], r[1], _g + UJ_STRING, 0.2, UJ_HOOD, 0.16)
		3:
			_uj_frame_side(c[3], c[2], _b, 3.0)
			for u: float in UJ_SOUTH_UP:
				_uj_opening(u, UJ_SILL_UP, 2.6, true)
			for u: float in UJ_SOUTH_LOW:
				_uj_opening(u, UJ_SILL_LOW, 2.0, false)
			_uj_opening(12.9, UJ_SILL_UP + 1.6, 1.0, false, 0.5)
			_uj_opening(10.0, UJ_SILL_UP - 0.4, 0.8, false, 0.5)
			_uj_opening(13.2, UJ_SILL_LOW + 0.3, 1.0, false, 0.5)
			kit_door(3.4, _g, 2.9, 0.9, UJ_TRIM, UJ_GATE)
			kit_door(41.7, _g, 2.9, 0.9, UJ_TRIM, Color("#7d3a34"))
			kit_ledge(0.0, _front_w, _g + UJ_STRING, 0.2, UJ_HOOD, 0.16)


## One of the two exhibition banners hung before the west front's windows (a drone photo): our own
## picture, three flat shapes on a plain ground.
func _uj_banner(u: float, ink: Array[Color]) -> void:
	var y := _g + 2.5
	_kbox(u - 2.6, u + 2.6, _face + 0.34, _face + 0.42, y, y + 7.3, ink[0])
	_kquad(u - 1.7, u + 0.5, y + 3.4, y + 6.4, _face + 0.47, ink[1])
	_kquad(u - 0.4, u + 1.8, y + 1.7, y + 4.6, _face + 0.52, ink[2])
	_kquad(u - 1.7, u + 1.8, y + 0.7, y + 1.0, _face + 0.47, ink[1])


## The frame of a front from its left corner, pulled in by the tower's share of the wall.
func _uj_frame_side(left: Vector2, right: Vector2, out: Vector2, skip: float) -> void:
	kit_front_out(left, right, out)
	_o += _a * skip
	_front_w -= skip * 2.0


## A window in its stone surround under a metal-topped hood; `apron` puts the pale panel under it.
func _uj_opening(u: float, sill: float, h: float, apron: bool, hw := 0.72) -> void:
	var y := _g + sill
	if apron:
		_kquad(u - hw - 0.2, u + hw + 0.2, y - 1.05, y - 0.26, _face + 0.04, UJ_TRIM)
	kit_tenement_window(u, y, h, hw, UJ_SASH, UJ_TRIM, Head.METAL_HOOD, UJ_GLASS, Bars.CROSS, UJ_HOOD)


## A six-sided corner tower: three storeys, metal-topped courses, a copper bell and its onion.
func _uj_tower(u: float, v: float, first: float) -> void:
	_uj_frame()
	var none := Color(0, 0, 0, 0)
	var shaft := _uj_hex(u, v, UJ_TOWER_R, first)
	_prism(shaft, _g - 0.6, _g + UJ_TOWER_TOP, UJ_WALL, none, M_STONE)
	_prism(_uj_hex(u, v, UJ_TOWER_R + 0.14, first), _g - 0.6, _g + 0.8, UJ_BASE, UJ_BASE, M_STONE, M_STONE)
	for y: float in [UJ_STRING, UJ_EAVE - 0.3]:
		_prism(_uj_hex(u, v, UJ_TOWER_R + 0.22, first), _g + y, _g + y + 0.22, UJ_HOOD, UJ_HOOD, M_STONE, M_STONE)
	_prism(_uj_hex(u, v, UJ_TOWER_R + 0.4, first), _g + UJ_TOWER_TOP - 0.45, _g + UJ_TOWER_TOP + 0.35, UJ_TRIM, none, M_STONE)
	_mode = M_STONE
	for k in UJ_HELM.size() - 1:
		var lo: Array = UJ_HELM[k]
		var hi: Array = UJ_HELM[k + 1]
		var tone := UJ_BELL if k < 5 else UJ_BELL.darkened(0.2)
		_frustum(_uj_hex(u, v, lo[0], first), _g + lo[1], _uj_hex(u, v, hi[0], first), _g + hi[1],
				tone.lightened(0.04 * k) if k < 5 else tone)
	# the lantern's posts round its dark middle, and the gilt ball
	_prism(_uj_hex(u, v, 0.72, first), _g + 25.85, _g + 26.15, UJ_BELL, UJ_BELL, M_STONE, M_STONE)
	for p in _uj_hex(u, v, 0.72, first):
		_beam(Vector3(p.x, _g + 26.1, p.y), Vector3(p.x, _g + 27.5, p.y), 0.24, UJ_BELL)
	_prism(_uj_hex(u, v, 0.34, first), _g + 29.05, _g + 29.75, PAL_GOLD, PAL_GOLD, M_STONE, M_STONE)
	var centre := _w(u, v)
	var box := _uj_ring(UJ_BOX, 0.4)
	for k in 6:
		var a := shaft[k]
		var b := shaft[(k + 1) % 6]
		var mid := (a + b) * 0.5
		var out := (mid - centre).normalized()
		if Geometry2D.is_point_in_polygon(mid + out * 0.3, box):
			# a face over the roof: only its top storey shows
			kit_front_out(a, b, out)
			_uj_opening(_front_w * 0.5, 14.9, 2.1, false, 0.6)
			continue
		kit_front_out(a, b, out)
		_uj_opening(_front_w * 0.5, UJ_SILL_LOW, 2.0, false, 0.62)
		_uj_opening(_front_w * 0.5, UJ_SILL_UP, 2.5, false, 0.62)
		_uj_opening(_front_w * 0.5, 14.9, 2.1, false, 0.6)


func _uj_hex(u: float, v: float, r: float, first: float) -> PackedVector2Array:
	_uj_frame()
	var ring := PackedVector2Array()
	for k in 6:
		var a := deg_to_rad(first + 60.0 * k)
		ring.append(_w(u + r * cos(a), v + r * sin(a)))
	return ring


# --- Laboratorium: the long white house south of the castle -----------------------------------------

## Frame: origin at the north-west corner, u across (16.4 m, east), v along (50.2 m, south).
const UJ_LAB_O := Vector2(453.2, 1641.6)
const UJ_LAB_ALONG := Vector2(-14.6, 48.0)
const UJ_LAB := [0.0, 0.0, 16.4, 50.2]
const UJ_LAB_WALL := Color("#ece7dc")
const UJ_LAB_ROOF := Color("#97493f")
const UJ_LAB_EAVE := 5.6
const UJ_LAB_KNEE := 9.8
const UJ_LAB_TOP := 12.8


## One floor under a steep red tile roof of two pitches, small dormers on it, five chimneys on the
## ridge (OpenStreetMap's "Laboratorium", the art centre's second house).
func _build_ujazdowski_lab(site: Dictionary) -> void:
	var ring: PackedVector2Array = (site["zone"] as Array)[0]
	_uj_lab_frame()
	_g = _ground_under(ring)
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	_prism(_uj_ring(UJ_LAB), _g - 0.6, _g + UJ_LAB_EAVE, UJ_LAB_WALL, none, M_STONE)
	_prism(_uj_ring(UJ_LAB, 0.1), _g - 0.6, _g + 0.6, UJ_BASE, UJ_BASE, M_STONE, M_STONE)
	_prism(_uj_ring(UJ_LAB, 0.3), _g + UJ_LAB_EAVE - 0.45, _g + UJ_LAB_EAVE - 0.05, UJ_TRIM, none, M_STONE)
	var eave := _uj_corners(UJ_LAB, 0.6)
	var knee := _uj_corners([3.7, 2.6, 12.7, 47.6], 0.0)
	var r0 := Vector2(8.2, 10.1)
	var r1 := Vector2(8.2, 41.0)
	var ridge: Array[Vector2] = [r0, r0, r1, r1]
	for i in 4:
		var j := (i + 1) % 4
		var tone := UJ_LAB_ROOF if i % 2 == 1 else UJ_LAB_ROOF.darkened(0.06)
		kit_seamed_pitch(_uj_at(eave[i], UJ_LAB_EAVE - 0.05), _uj_at(eave[j], UJ_LAB_EAVE - 0.05),
				_uj_at(knee[i], UJ_LAB_KNEE), _uj_at(knee[j], UJ_LAB_KNEE), tone, 90.0)
		kit_seamed_pitch(_uj_at(knee[i], UJ_LAB_KNEE), _uj_at(knee[j], UJ_LAB_KNEE), _uj_at(ridge[i], UJ_LAB_TOP),
				_uj_at(ridge[j], UJ_LAB_TOP), tone.lightened(0.04), 90.0)
	_beam(_uj_world(r0, UJ_LAB_TOP), _uj_world(r1, UJ_LAB_TOP), 0.28, UJ_LAB_ROOF.darkened(0.12))
	for v: float in [12.0, 18.5, 25.5, 32.5, 39.0]:
		_lbox(8.2, v, 1.15, 0.45, _g + UJ_LAB_TOP - 0.9, _g + UJ_LAB_TOP + 1.3, UJ_LAB_WALL, M_STONE, UJ_FLUE)
	var y := _g + 7.3
	for k in 8:
		var v := 5.0 + 5.75 * k
		kit_peak_dormer(_w(0.95, v), -_a, y, 1.9, 1.5, 0.98, UJ_LAB_ROOF.darkened(0.12), UJ_GLASS)
		kit_peak_dormer(_w(15.45, v), _a, y, 1.9, 1.5, 0.98, UJ_LAB_ROOF.darkened(0.12), UJ_GLASS)
	for u: float in [5.0, 8.2, 11.4]:
		kit_peak_dormer(_w(u, 0.75), -_b, y, 1.3, 1.2, 1.3, UJ_LAB_ROOF.darkened(0.12), UJ_GLASS)
	var c := _uj_ring(UJ_LAB)
	var outs := [-_b, _a, _b, -_a]
	for i in 4:
		var w := kit_front_out(c[i], c[(i + 1) % 4], outs[i])
		var n := roundi(w / 3.85)
		for k in n:
			var u := w * (k + 0.5) / n
			if w > 20.0 and k == n / 2:
				kit_door(u, _g, 2.8, 0.85, UJ_TRIM, UJ_GATE)
				continue
			kit_casement(u, _g + 1.6, 1.9, 0.6, UJ_SASH, UJ_GLASS, Bars.CROSS, true, UJ_TRIM)
		_uj_lab_frame()
		outs = [-_b, _a, _b, -_a]
	_mode = M_STONE
	_collide(ring)


func _uj_lab_frame() -> void:
	_o = UJ_LAB_O
	_b = UJ_LAB_ALONG.normalized()
	_a = Vector2(_b.y, -_b.x)
	_face = 0.0
