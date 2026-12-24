extends "res://scripts/landmarks/shared.gd"
## The low houses at the foot of the Abakanowicz footbridge, on the corner of Karowa and
## Wybrzeże Kościuszkowskie (2026-12-24, spec docs/landmarks/specs/karowa_corner_pavilions.md;
## 3D Tiles refs/kl_low8, street photos refs/kl_low8/street): a white one-storey pavilion on a
## low terrace with a higher hall behind a band of small square windows, and a pale hall with a
## dark roof raised in the middle, a brown-red lean-to on its north-east side and a gallery
## between the two. The white pillar fence round the plot is the map's.

## The local frame: origin at the north-west end of the pavilion's south-west wall, u along that
## wall (south-east), v out of it (south-west).
const KC_O := Vector2(-84.7, -1175.2)
const KC_A := Vector2(0.628, 0.778)
const KC_WHITE := Color("#e2e0da")
const KC_TRIM := Color("#c8c6bf")
const KC_ROOF := Color("#62666d")
const KC_ROOF_DARK := Color("#53575f")
const KC_CREAM := Color("#d8d1bd")
const KC_BROWN := Color("#6e483b")
const KC_DOOR := Color("#3d3b39")
const KC_RED := Color("#6e2f2c")
const KC_FRAME := Color("#efede8")
const KC_GLASS := Color("#4a5660")
const KC_BLUE := Color("#5b839b")
const KC_STONE := Color("#a9a69e")
const KC_METAL := Color("#b9bec2")
const KC_A_LOW := 4.8
const KC_A_HIGH := 8.0
const KC_B_LOW := 4.4
const KC_B_HIGH := 6.9
const KC_LINK := 3.3


func _find_karowa_corner_pavilions() -> void:
	var zone: Array = []
	for at: Vector2 in [Vector2(-62.0, -1170.0), Vector2(-97.0, -1143.0), Vector2(-73.0, -1147.0),
			Vector2(-106.0, -1134.0)]:
		var q := _tallest_at(at)
		if q.is_empty():
			return
		zone.append(q)
	_add_site("karowa_corner_pavilions", zone)
	if not sites.is_empty() and sites[-1]["key"] == "karowa_corner_pavilions":
		sites[-1]["quiet"] = true


func _kc_frame() -> void:
	_o = KC_O
	_a = KC_A.normalized()
	_b = Vector2(-_a.y, _a.x)


func _kc_at(u: float, v: float) -> Vector2:
	var a := KC_A.normalized()
	return KC_O + a * u + Vector2(-a.y, a.x) * v


## Starts a front from local (u0, v0) to (u1, v1); v then points out of the building.
func _kc_front(u0: float, v0: float, u1: float, v1: float) -> float:
	var w := kit_front(_kc_at(u0, v0), _kc_at(u1, v1))
	kit_flat(6.0)  # Profile: public_dark
	return w


## Small square windows at the given u on the current front, sill at y.
func _kc_squares(cols: Array, y: float, h: float, hw: float) -> void:
	kit_casements(cols, [y], h, hw, KC_FRAME, KC_GLASS, Bars.NONE, false)


## A door: a pale surround and a dark leaf, on the current front.
func _kc_door(u: float, y: float, w: float, h: float, leaf: Color) -> void:
	_kquad(u - w * 0.5 - 0.12, u + w * 0.5 + 0.12, y, y + h + 0.12, 0.03, KC_TRIM)
	_kquad(u - w * 0.5, u + w * 0.5, y, y + h, 0.06, leaf)


func _build_karowa_corner_pavilions(site: Dictionary) -> void:
	var white: PackedVector2Array = kit_ccw(site["zone"][0])
	var pale: PackedVector2Array = kit_ccw(site["zone"][1])
	var link: PackedVector2Array = kit_ccw(site["zone"][2])
	var annex: PackedVector2Array = kit_ccw(site["zone"][3])
	_walls.clear()
	_caps.clear()
	var g := INF
	for ring: PackedVector2Array in [white, pale, link, annex]:
		g = minf(g, _ground_under(ring))
	_g = g
	var foot := g - 0.8
	_kc_frame()
	_mode = M_STONE
	# The white pavilion's low terrace, its wings, their wide eave, then the higher hall.
	var terrace := _largest(Geometry2D.offset_polygon(white, 1.0, Geometry2D.JOIN_MITER))
	_prism(terrace, foot, g + 0.45, KC_STONE.darkened(0.1), KC_STONE, M_STONE, M_STONE)
	_collide(terrace)
	_prism(white, g + 0.45, g + KC_A_LOW, KC_WHITE, KC_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(white, g + KC_A_LOW - 0.35, 0.4, KC_TRIM, 0.45)
	var hall := _rect(12.85, -15.2, 17.35, 10.2)
	_prism(hall, g + KC_A_LOW, g + KC_A_HIGH, KC_WHITE, KC_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(hall, g + KC_A_HIGH - 0.2, 0.3, KC_TRIM, 0.3)
	# The pale hall: low wings, the raised middle with a shallow roof.
	_prism(pale, foot, g + KC_B_LOW, KC_CREAM, KC_ROOF_DARK, M_STONE, M_STONE)
	_collide(pale)
	kit_ledge_ring(pale, g + KC_B_LOW - 0.3, 0.35, KC_TRIM.darkened(0.25), 0.4)
	_kc_raised(g)
	# The gallery between the two, and the porch box on the pale hall's south-west side.
	_prism(link, foot, g + KC_LINK, KC_WHITE, KC_ROOF_DARK, M_STONE, M_STONE)
	_collide(link)
	var porch := _rect(14.8, 43.0, 2.2, 3.2)
	_prism(porch, foot, g + 3.3, KC_CREAM, KC_ROOF_DARK, M_STONE, M_STONE)
	kit_ledge_ring(porch, g + 3.1, 0.3, KC_TRIM.darkened(0.25), 0.2)
	_collide(annex)
	for u: float in [18.6, 20.4, 22.2]:
		for v: float in [40.6, 45.6]:
			_lbox(u, v, 0.14, 0.14, foot, g + 3.0, KC_STONE.darkened(0.15))
		_lbox(u, 43.0, 0.14, 2.9, g + 3.0, g + 3.25, KC_STONE.darkened(0.15))
	_kc_lean_to(g)
	_kc_canopy(g)
	_kc_white_fronts(g)
	_kc_pale_fronts(g)
	_kc_roofs(g)
	_kc_frame()
	_mode = M_STONE


## The pale hall's raised middle: walls, a band of clerestory windows on both long sides and a
## shallow dark roof with a ridge along it.
func _kc_raised(g: float) -> void:
	_kc_frame()
	var u0 := 5.5
	var u1 := 33.5
	var v0 := 27.3
	var v1 := 37.8
	var vm := (v0 + v1) * 0.5
	var y := g + KC_B_HIGH
	var ridge := y + 0.8
	_prism(_rect((u0 + u1) * 0.5, vm, (u1 - u0) * 0.5, (v1 - v0) * 0.5), g + KC_B_LOW, y, KC_CREAM,
			Color(0, 0, 0, 0), M_STONE)
	for side: float in [-1.0, 1.0]:
		var v := vm + side * ((v1 - v0) * 0.5 + 0.35)
		var p0 := _w(u0 - 0.3, v)
		var p1 := _w(u1 + 0.3, v)
		var r0 := _w(u0 - 0.3, vm)
		var r1 := _w(u1 + 0.3, vm)
		var n := Vector3(_b.x * side * 0.14, 1.0, _b.y * side * 0.14).normalized()
		_quad(Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(r1.x, ridge, r1.y), Vector3(r0.x, ridge, r0.y), n, KC_ROOF_DARK)
	for end: float in [-1.0, 1.0]:
		var u := u0 - 0.0 if end < 0.0 else u1
		var l := _w(u, v0)
		var r := _w(u, v1)
		var m := _w(u, vm)
		_tri(Vector3(l.x, y, l.y), Vector3(r.x, y, r.y), Vector3(m.x, ridge - 0.04, m.y), Vector3(_a.x * end, 0.0, _a.y * end),
				KC_CREAM, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for f: Array in [[u0, v1, u1, v1], [u1, v0, u0, v0]]:
		var w := _kc_front(f[0], f[1], f[2], f[3])
		var cols := kit_rhythm(0.6, w - 0.6, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
		_kquad(0.5, w - 0.5, g + 4.95, g + 6.45, 0.02, KC_FRAME)
		kit_panes(cols, [g + 5.05], 1.15, 1.3, KC_GLASS, 0.06)
	_kc_frame()


## The brown-red lean-to along the pale hall's north-east side, its roof falling away from it.
func _kc_lean_to(g: float) -> void:
	_kc_frame()
	_mode = M_STONE
	var u0 := 5.0
	var u1 := 24.5
	var v0 := 15.2
	var v1 := 19.4
	var low := g + 3.0
	var high := g + 3.8
	var ring := _urect(u0, u1, v0, v1)
	_prism(ring, g - 0.8, low, KC_CREAM, Color(0, 0, 0, 0), M_STONE)
	_collide(ring)
	var p0 := _w(u0 - 0.25, v0 - 0.3)
	var p1 := _w(u1 + 0.25, v0 - 0.3)
	var p2 := _w(u1 + 0.25, v1)
	var p3 := _w(u0 - 0.25, v1)
	var n := Vector3(-_b.x * 0.18, 1.0, -_b.y * 0.18).normalized()
	_quad(Vector3(p0.x, low, p0.y), Vector3(p1.x, low, p1.y), Vector3(p2.x, high, p2.y), Vector3(p3.x, high, p3.y), n, KC_BROWN)
	for end: float in [-1.0, 1.0]:
		var u := u0 if end < 0.0 else u1
		var l := _w(u, v0)
		var r := _w(u, v1)
		_tri(Vector3(l.x, low, l.y), Vector3(r.x, low, r.y), Vector3(r.x, high - 0.04, r.y), Vector3(_a.x * end, 0.0, _a.y * end),
				KC_CREAM, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The blue canopy over the entrance at the pavilion's north-west corner.
func _kc_canopy(g: float) -> void:
	_kc_frame()
	_mode = M_STONE
	_ubox(-6.4, -0.9, 3.0, 7.2, g + 3.1, g + 3.35, KC_BLUE, M_STONE, KC_BLUE.lightened(0.08))
	for u: float in [-6.15, -1.15]:
		_lbox(u, 6.9, 0.08, 0.08, g - 0.3, g + 3.1, KC_METAL)


func _kc_white_fronts(g: float) -> void:
	var sill := g + 1.9
	var top := g + KC_A_HIGH
	# South-west, onto the yard: three wide doors, a few square windows, the entrance.
	_kc_front(0.0, 0.0, 32.5, 0.0)
	for u: float in [6.5, 10.5, 14.5]:
		_kc_door(u, g + 0.45, 2.4, 3.0, KC_DOOR)
	_kc_squares([1.6, 3.4, 19.0, 22.0, 25.0], sill, 1.3, 0.55)
	_kc_front(-5.7, 3.0, 0.0, 3.0)
	_kc_door(2.6, g + 0.45, 1.6, 2.4, KC_DOOR)
	# North-west, onto Karowa: shuttered windows and a dark door (street photos).
	_kc_front(-5.6, -31.8, -5.6, 3.0)
	_kc_squares([3.0, 5.0, 11.0, 13.0, 19.0, 21.0], sill, 1.35, 0.6)
	_kc_door(26.5, g + 0.45, 1.6, 2.6, KC_DOOR)
	_kc_squares([31.5], sill, 1.35, 0.6)
	# North-east: the doors in the recess and in the two corner wings.
	_kc_front(21.8, -26.0, 5.5, -26.0)
	for u: float in [4.0, 8.1, 12.2]:
		_kc_door(u, g + 0.45, 2.6, 3.2, KC_DOOR)
	_kc_front(32.6, -32.1, 21.8, -32.0)
	_kc_door(5.4, g + 0.45, 1.2, 2.2, KC_DOOR)
	_kc_front(5.4, -32.0, -5.5, -31.8)
	_kc_squares([2.5, 8.4], sill, 1.3, 0.55)
	# South-east end.
	_kc_front(32.5, 0.0, 31.0, -25.3)
	_kc_squares([4.0, 9.0, 14.0, 19.0], sill, 1.2, 0.5)
	# The band of small square windows round the higher hall.
	var row: Array = []
	for k in 15:
		row.append(1.6 + k * 2.25)
	_kc_front(-4.5, -5.0, 30.2, -5.0)
	_kc_squares(row, top - 2.0, 0.85, 0.45)
	_kc_front(30.2, -25.4, -4.5, -25.4)
	_kc_squares(row, top - 2.0, 0.85, 0.45)
	_kc_front(-4.5, -25.4, -4.5, -5.0)
	_kc_squares([2.0, 4.6, 7.2, 9.8, 12.4, 15.0, 17.6], top - 2.0, 0.85, 0.45)
	_kc_front(30.2, -5.0, 30.2, -25.4)
	_kc_squares([3.0, 7.0, 11.0, 15.0], top - 2.0, 0.85, 0.45)


func _kc_pale_fronts(g: float) -> void:
	var high := g + 2.75
	# South-west (the side the reel sees): small windows under the eave, two dark red doors.
	_kc_front(2.7, 39.8, 39.0, 39.8)
	_kc_squares([1.2, 2.6, 7.0, 8.4], high, 0.75, 0.5)
	_kc_squares([22.8, 24.3, 25.8, 29.6, 31.1, 32.6, 34.1], high, 0.75, 0.5)
	_kc_door(4.8, g, 1.5, 2.4, KC_RED)
	_kc_door(27.6, g, 1.5, 2.4, KC_RED)
	# North-west end.
	_kc_front(2.7, 31.0, 2.7, 39.7)
	_kc_squares([2.2, 6.4], high, 0.75, 0.5)
	_kc_door(4.3, g, 1.3, 2.3, KC_DOOR)
	_kc_front(2.9, 19.2, 2.7, 27.6)
	_kc_squares([2.4, 6.0], high, 0.75, 0.5)
	# North-east and south-east.
	_kc_front(39.0, 19.5, 27.2, 19.5)
	_kc_squares([2.0, 4.0, 6.0, 8.0, 10.0], high, 0.75, 0.5)
	_kc_front(39.2, 37.8, 39.2, 21.5)
	_kc_squares([3.0, 8.0, 13.0], high, 0.75, 0.5)
	# The gallery's two sides.
	_kc_front(27.3, 6.0, 27.2, 15.0)
	_kc_squares([1.5, 3.5, 5.5, 7.5], g + 1.4, 1.1, 0.6)
	_kc_front(30.3, 19.5, 30.4, 5.8)
	_kc_squares([2.0, 4.5, 7.0, 9.5, 12.0], g + 1.4, 1.1, 0.6)


## The vents on the flat roofs: the white hall's row of silver cowls and its box, the small ones
## in rows, a few on the lower roofs.
func _kc_roofs(g: float) -> void:
	_kc_frame()
	_mode = M_STONE
	var y := g + KC_A_HIGH
	for v: float in [-6.6, -8.4, -10.2, -12.0]:
		var ring := _circle(_w(16.5, v), 0.65, 8)
		_prism(ring, y, y + 0.45, KC_METAL, Color(0, 0, 0, 0), M_STONE)
		_pyramid(ring, y + 0.45, y + 0.9, KC_METAL.lightened(0.1))
	_lbox(21.4, -13.8, 1.9, 0.55, y, y + 0.7, KC_METAL, M_STONE, KC_METAL.lightened(0.15))
	for p: Vector2 in [Vector2(-2.0, -10.0), Vector2(4.0, -13.0), Vector2(10.0, -13.0), Vector2(26.0, -13.0),
			Vector2(-2.0, -21.0), Vector2(4.0, -21.5), Vector2(10.0, -21.0), Vector2(16.0, -21.5), Vector2(21.0, -21.0),
			Vector2(26.0, -21.5), Vector2(26.0, -8.0), Vector2(8.0, -8.0)]:
		_lbox(p.x, p.y, 0.3, 0.3, y, y + 0.45, KC_METAL.darkened(0.1))
	for u: float in [13.0, 24.0]:
		_lbox(u, 32.6, 0.35, 0.35, g + KC_B_HIGH + 0.6, g + KC_B_HIGH + 1.2, KC_METAL)
	for p: Vector2 in [Vector2(35.8, 24.0), Vector2(36.0, 28.0), Vector2(36.2, 32.0)]:
		_lbox(p.x, p.y, 0.3, 0.3, g + KC_B_LOW, g + KC_B_LOW + 0.45, KC_METAL)
