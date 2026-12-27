extends "res://scripts/landmarks/shared.gd"
## The neighbours of Stadion Leguminy on Łazienkowska, whole, from the 3D view and street photos (F,
## 2026-12-24, the Legia and Torwar reel): the Torwar arena, the tennis club's centre court with its two
## curved stands, and the British Embassy on Kawalerii behind the canal. Specs docs/landmarks/specs/torwar.md,
## legia_tennis.md and uk_embassy.md. The stadium itself is in ujazdow.gd, what lies on the club's courts and
## pitches in legia_bowl.gd and legia_courts.gd.


# --- Torwar -------------------------------------------------------------------------------------

## The arena's own frame: u east along Łazienkowska's front, v south out of it. The plan is OpenStreetMap's
## (each mass below is one of its parts), the heights and roofs are the 3D view's; heights are over the
## lowest ground under the hall. The forecourt lies about 2 m higher.
const TW_O := Vector2(1240.45, 1341.81)
const TW_A := Vector2(0.99774, 0.06733)
const TW_WHITE := Color("#eeede6")
const TW_COLUMN := Color("#e8e7e0")
const TW_LETTER := Color("#6f757b")
const TW_WALL := Color("#e9e4d6")
const TW_LATTICE := Color("#d8d6cc")
const TW_LATTICE_IN := Color("#8f948f")
const TW_BRICK := Color("#a4503c")
const TW_EAVE := Color("#6d3f36")
const TW_ROOF := Color("#53575a")       # bitumen felt over the hall
const TW_VAULT := [Color("#4b4f52"), Color("#575b5e")]
const TW_FELT := Color("#6d7b77")       # the entrance block's grey-green roofs
const TW_CREAM := Color("#d8cbb2")      # the annexes' pale roofs
const TW_GLASS := Color("#3d4a52")
## The hall: its four walls (u west, u east, v north, v south) and the eaves.
const TW_HALL := [-40.1, 38.6, -125.4, -26.8]
const TW_EAVES := 13.2
const TW_BAYS := 10
const TW_BAY := 9.2
## The vault over its middle: u from, u to, v from, v to, foot, rise.
const TW_ARCH := [-17.5, 15.5, -119.0, -36.0, 14.0, 5.6]
## The entrance block (glass front at v 4.7) and the portico before it: u from, u to, v from, v to.
const TW_HOUSE := [-22.0, 18.1, -27.4, 4.7]
const TW_FRONT := [-22.0, 18.1, 7.6, 10.3]
const TW_COLS := 12


func _tw_w(u: float, v: float) -> Vector2:
	return TW_O + TW_A * u + Vector2(-TW_A.y, TW_A.x) * v


func _find_torwar() -> void:
	var torwar := _landmark("Torwar")
	if torwar.size() < 3:
		return
	# the parts the outline leaves out: the cooling plant and the long west annexe
	_add_site("torwar", [torwar, PackedVector2Array([_tw_w(-22.0, -30.0), _tw_w(22.0, -30.0), _tw_w(22.0, 12.0), _tw_w(-22.0, 12.0)]),
			PackedVector2Array([_tw_w(-59.0, -132.0), _tw_w(-50.0, -132.0), _tw_w(-50.0, -112.0), _tw_w(-59.0, -112.0)]),
			PackedVector2Array([_tw_w(-50.5, -97.5), _tw_w(-39.0, -97.5), _tw_w(-39.0, -55.5), _tw_w(-50.5, -55.5)])])
	if sites[-1]["key"] == "torwar":
		sites[-1]["ring"] = torwar


func _tw_frame() -> void:
	_o = TW_O
	_a = TW_A
	_b = Vector2(-TW_A.y, TW_A.x)
	_mode = M_STONE


func _build_torwar(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_tw_frame()
	_torwar_hall(g)
	_torwar_vault(g)
	_torwar_annexes(g)
	_torwar_house(g)
	_torwar_portico(g)
	_collide(ring)


## A mass on a rectangle of the arena's frame: walls, a parapet's rim and a roof set in it. Solid where it is
## drawn: the map's outline stands up to 8 m inside the annexes.
func _tw_mass(u0: float, u1: float, v0: float, v1: float, g: float, top: float, wall: Color, roof: Color, rim := Color(0, 0, 0, 0)) -> void:
	_ubox(u0, u1, v0, v1, g - 1.7, g + top, wall, M_STONE, rim if rim.a > 0.0 else wall)
	_cap(_urect(u0 + 0.45, u1 - 0.45, v0 + 0.45, v1 - 0.45), g + top + 0.06, roof)
	_collide(_urect(u0, u1, v0, v1))


## The hall: brick below, a pale storey of ten tall windows between pilasters above with a lattice in
## the middle of each, a dark red eave, and the flat felt roof with its white rooflights.
func _torwar_hall(g: float) -> void:
	var u0: float = TW_HALL[0]
	var u1: float = TW_HALL[1]
	var v0: float = TW_HALL[2]
	var v1: float = TW_HALL[3]
	var ring := _urect(u0, u1, v0, v1)
	_prism(ring, g - 1.7, g + 5.6, TW_BRICK, Color(0, 0, 0, 0), M_STONE)
	_prism(ring, g + 5.6, g + TW_EAVES, TW_WALL, Color(0, 0, 0, 0), M_STONE)
	_collide(ring)  # drawn up to 1 m outside the map's outline
	_band(kit_ccw(ring), 0.55, g + 12.5, g + TW_EAVES, TW_WHITE)
	_band(kit_ccw(ring), 0.8, g + TW_EAVES, g + TW_EAVES + 0.55, TW_EAVE)
	_cap(_urect(u0 - 0.7, u1 + 0.7, v0 - 0.7, v1 + 0.7), g + TW_EAVES + 0.5, TW_ROOF)
	var mid := (v0 + v1) * 0.5
	for side: float in [-1.0, 1.0]:
		var u: float = u1 if side > 0.0 else u0
		var bays: Array[float] = []
		for k in TW_BAYS:
			bays.append(mid - v0 + (k - (TW_BAYS - 1) * 0.5) * TW_BAY)
		_tw_glazing(g, _w(u, v0), _w(u, v1), _a * side, bays)
		for k in TW_BAYS + 1:
			var v := mid + (k - TW_BAYS * 0.5) * TW_BAY
			_lbox(u + side * 0.15, v, 0.3, 0.7, g + 5.6, g + 12.6, TW_WHITE)
	var north: Array[float] = []
	for k in 8:
		var u := lerpf(u0, u1, (k + 0.5) / 8.0)
		if u < -14.0 or u > 11.0:  # the plant block hides the middle ones
			north.append(u - u0)
	_tw_glazing(g, _w(u0, v0), _w(u1, v0), -_b, north)
	# the rooflights and the felt's joints
	for at: Vector2 in [Vector2(-33.0, -112.0), Vector2(-30.0, -91.0), Vector2(-26.5, -85.5), Vector2(-30.0, -79.0), Vector2(-26.0, -71.5),
			Vector2(-33.0, -50.0), Vector2(32.0, -111.0), Vector2(31.0, -92.0), Vector2(32.0, -67.0), Vector2(31.5, -43.0)]:
		_lbox(at.x, at.y, 1.9, 1.05, g + 13.7, g + 14.9, Color("#e6e6e0"), M_STONE, Color("#f3f3ee"))
	for v: float in [-104.0, -77.5, -51.0]:
		for span: Array in [[u0, TW_ARCH[0]], [TW_ARCH[1], u1]]:
			_cap(_urect(span[0], span[1], v - 0.15, v + 0.15), g + 13.78, Color("#43474a"))
	for s: float in [-28.0, 26.5]:
		_cap(_urect(s - 0.12, s + 0.12, v0, v1), g + 13.76, Color("#474b4e"))


## The hall's windows on the wall from `from` to `to`, `at` m along it: dark glass, and the lattice in its middle.
func _tw_glazing(g: float, from: Vector2, to: Vector2, out: Vector2, at: Array[float]) -> void:
	var wide := kit_front_out(from, to, out)
	var cols: Array[float] = []
	for m in at:
		cols.append(m if _o.distance_squared_to(from) < 0.01 else wide - m)
	kit_face(0.0)
	kit_panes(cols, [g + 6.4], 5.5, 5.2, TW_GLASS, 0.07)
	_mode = M_STONE
	for u in cols:
		_wall(_w(u - 1.6, 0.16), _w(u + 1.6, 0.16), g + 6.6, g + 11.4, _b, TW_LATTICE)
		for k in 4:
			_wall(_w(u - 1.35, 0.22), _w(u + 1.35, 0.22), g + 6.85 + k * 1.13, g + 7.65 + k * 1.13, _b, TW_LATTICE_IN)
	_tw_frame()


## The vault: a low barrel in overlapping felt strips, a white crescent at each end, a kerb round its foot.
func _torwar_vault(g: float) -> void:
	var u0: float = TW_ARCH[0]
	var u1: float = TW_ARCH[1]
	var v0: float = TW_ARCH[2]
	var v1: float = TW_ARCH[3]
	var foot: float = g + TW_ARCH[4]
	var rise: float = TW_ARCH[5]
	_ubox(u0 - 0.6, u1 + 0.6, v0 - 0.6, v1 + 0.6, g + 13.7, foot, Color("#6a6e70"))
	const N := 14
	var none := Vector2(-1, -1)
	var prof: Array[Vector2] = []
	for k in N + 1:
		var t := -1.0 + 2.0 * k / N
		prof.append(Vector2(lerpf(u0, u1, float(k) / N), foot + rise * (1.0 - t * t)))
	for k in N:
		var d := prof[k + 1] - prof[k]
		var up := Vector2(-d.y, d.x).normalized()
		var n := Vector3(_a.x * up.x, up.y, _a.y * up.x)
		var p0 := _w(prof[k].x, v0)
		var p1 := _w(prof[k + 1].x, v0)
		var q0 := _w(prof[k].x, v1)
		var q1 := _w(prof[k + 1].x, v1)
		_quad(Vector3(p0.x, prof[k].y, p0.y), Vector3(p1.x, prof[k + 1].y, p1.y), Vector3(q1.x, prof[k + 1].y, q1.y),
				Vector3(q0.x, prof[k].y, q0.y), n, TW_VAULT[(k * 3 + 1) % 5 % 2])
		for face: Array in [[v0, -_b], [v1, _b]]:
			var a := _w(prof[k].x, face[0])
			var b := _w(prof[k + 1].x, face[0])
			var out := Vector3((face[1] as Vector2).x, 0.0, (face[1] as Vector2).y)
			var low := Vector3(a.x, foot, a.y)
			var end := Vector3(b.x, foot, b.y)
			if k > 0:  # the crescent's tips are points
				_tri(low, Vector3(b.x, prof[k + 1].y, b.y), Vector3(a.x, prof[k].y, a.y), out, Color("#f1f1ec"), none, none, none, -1.0)
			if k < N - 1:
				_tri(low, end, Vector3(b.x, prof[k + 1].y, b.y), out, Color("#f1f1ec"), none, none, none, -1.0)
	# one expansion joint across the middle
	for k in N:
		var p0 := _w(prof[k].x, -78.0)
		var p1 := _w(prof[k + 1].x, -78.0)
		var e := _b * 0.2
		_quad(Vector3(p0.x - e.x, prof[k].y + 0.06, p0.y - e.y), Vector3(p1.x - e.x, prof[k + 1].y + 0.06, p1.y - e.y),
				Vector3(p1.x + e.x, prof[k + 1].y + 0.06, p1.y + e.y), Vector3(p0.x + e.x, prof[k].y + 0.06, p0.y + e.y), Vector3.UP, Color("#3b3f42"))


## The low houses round the hall: brick with pale flat roofs at the corners, the long west annexe under
## dark felt, the white cooling plant with its fans, the plant block on the north end.
func _torwar_annexes(g: float) -> void:
	_tw_mass(-51.2, -30.2, -133.9, -125.4, g, 5.4, TW_BRICK, TW_CREAM)
	_tw_mass(-51.2, -40.1, -125.4, -113.6, g, 5.4, TW_BRICK, TW_CREAM)
	_tw_mass(27.7, 48.9, -133.1, -125.3, g, 5.4, TW_BRICK, TW_CREAM)
	_tw_mass(38.6, 48.9, -125.3, -112.8, g, 5.4, TW_BRICK, Color("#b98a72"))
	_tw_mass(-49.9, -40.1, -97.0, -56.3, g, 5.2, TW_BRICK, Color("#4c5054"))
	_tw_mass(-52.2, -40.1, -39.3, -18.8, g, 6.0, TW_BRICK, TW_CREAM)
	_tw_mass(-40.1, -30.3, -26.6, -18.8, g, 6.0, TW_BRICK, TW_CREAM)
	_tw_mass(26.6, 36.7, -26.8, -18.7, g, 6.0, TW_BRICK, TW_CREAM)
	_tw_mass(36.7, 48.5, -38.7, -18.6, g, 6.0, TW_BRICK, TW_CREAM)
	_tw_mass(-12.1, 9.6, -131.3, -125.4, g, 11.4, TW_WHITE, TW_FELT)
	# the brick annexes' windows: a low row of dark panes
	for run: Array in [[-49.9, -95.0, -58.0, -1.0, 9], [-52.2, -37.0, -21.0, -1.0, 5], [48.5, -36.5, -21.0, 1.0, 4], [48.9, -130.0, -115.0, 1.0, 4]]:
		for k in int(run[4]):
			var v := lerpf(run[1], run[2], (k + 0.5) / int(run[4]))
			var at := _w(float(run[0]) + float(run[3]) * 0.07, v)
			_mode = _lit(at.x + at.y, g + 2.0)
			_wall(at - _b * 0.8, at + _b * 0.8, g + 2.2, g + 3.9, _a * float(run[3]), TW_GLASS)
	_mode = M_STONE
	for u: float in [-47.0, -42.0, -37.0, -33.0]:
		_mode = _lit(u, g + 2.0)
		_wall(_w(u - 0.8, -18.73), _w(u + 0.8, -18.73), g + 2.4, g + 4.1, _b, TW_GLASS)
	_mode = M_STONE
	# The cooling plant: a white house under two rows of fan units, and a run of units on the annexe's west.
	_tw_mass(-58.5, -51.2, -131.4, -112.5, g, 6.0, TW_WHITE, Color("#b9bcba"))
	for r in 2:
		for k in 4:
			_tw_fans(-56.6 + r * 3.6, -128.6 + k * 4.4, g + 6.1)
	for k in 5:
		_tw_fans(-52.6, -84.0 + k * 4.4, g)


## A cooling unit: a white box with two dark fans on top.
func _tw_fans(u: float, v: float, y: float) -> void:
	_lbox(u, v, 1.3, 1.9, y, y + 1.9, Color("#dfe1de"), M_STONE, Color("#cfd2cf"))
	for s: float in [-0.95, 0.95]:
		_cap(_circle(_w(u, v + s), 0.72, 8), y + 1.94, Color("#2e3336"))


## The entrance block: white, three storeys of dark glass on its front and flanks, a grey-green roof with a
## white barrel rooflight running into a felt vault behind the parapet; a lower wing at each side, the west
## one with its big amber window, and the curved white terrace at its foot.
func _torwar_house(g: float) -> void:
	var u0: float = TW_HOUSE[0]
	var u1: float = TW_HOUSE[1]
	var v0: float = TW_HOUSE[2]
	var v1: float = TW_HOUSE[3]
	var top := 15.2
	_tw_mass(u0, u1, v0, v1, g, top, TW_WHITE, TW_FELT)
	_tw_mass(-30.3, u0, v0, -13.2, g, 14.4, TW_WHITE, TW_FELT)
	_tw_mass(u1, 26.5, v0, -13.1, g, 14.4, TW_WHITE, TW_FELT)
	# glass: the front behind the columns, both flanks between white frames
	for f: Array in [[_w(u0, v1), _w(u1, v1), _b, 10], [_w(u0, -13.2), _w(u0, v1), -_a, 4], [_w(u1, -13.1), _w(u1, v1), _a, 4]]:
		var w := kit_front_out(f[0], f[1], f[2])
		kit_face(0.0)
		kit_night("public_dark", g + top)
		kit_curtain(0.7, w - 0.7, g + 2.4, g + 13.9, (w - 1.4) / int(f[3]), 3.85, Color("#46565f"), Color("#2f383e"), TW_WHITE)
	_tw_frame()
	_mode = _lit(3.0, g + 8.0)
	_wall(_w(-30.36, -24.5), _w(-30.36, -15.0), g + 5.6, g + 12.0, -_a, Color("#a98d55"))
	_wall(_w(-28.8, -13.13), _w(-23.4, -13.13), g + 5.6, g + 12.0, _b, Color("#a98d55"))
	_mode = M_STONE
	for u: float in [-28.8, -27.0, -25.2, -23.4]:
		_lbox(u, -13.1, 0.12, 0.12, g + 5.4, g + 12.2, TW_WHITE)
	for v: float in [-24.5, -21.3, -18.2, -15.0]:
		_lbox(-30.35, v, 0.12, 0.12, g + 5.4, g + 12.2, TW_WHITE)
	for k in 3:  # the east wing's small windows
		_mode = _lit(k, g + 6.0)
		_wall(_w(26.57, -23.6 + k * 3.6), _w(26.57, -21.8 + k * 3.6), g + 7.0, g + 11.0, _a, TW_GLASS)
	_mode = M_STONE
	# the rooflight and the vault behind the front
	_tw_barrel(g + top, -7.0, 3.0, -25.5, -9.0, 2.2, Color("#ecece6"), true)
	_tw_barrel(g + top, -8.4, 4.4, -9.0, 4.3, 2.4, TW_FELT.lightened(0.05), false)
	for b: Array in [[-17.0, -20.0, 1.1, 0.8, 1.2], [-13.5, -4.0, 0.8, 0.8, 1.0], [-18.0, -9.0, 1.3, 0.9, 0.9], [9.0, -21.0, 0.9, 0.9, 1.3],
			[13.5, -14.0, 1.4, 0.8, 1.0], [10.5, -2.0, 1.0, 1.0, 1.0], [15.0, -24.0, 0.7, 0.7, 1.6], [-26.5, -20.0, 0.9, 0.9, 1.1], [22.0, -21.0, 1.2, 0.8, 1.0]]:
		_lbox(b[0], b[1], b[2], b[3], g + 14.4, g + top + float(b[4]), Color("#c9ccc8"), M_STONE, Color("#dcded9"))
	# the terrace before the west wing: a pale curved slab over a glazed corner
	var curve: Array = [[-22.0, -13.2], [-22.0, 2.0]]
	for k in 7:
		var t := PI * 0.5 * k / 6.0
		curve.append([-22.0 - 14.5 * sin(t), -11.0 + 13.0 * cos(t)])
	curve.append([-36.5, -13.2])
	_prism(kit_ccw(_lpoly(curve)), g - 1.7, g + 5.2, TW_WHITE, Color("#a9b1ae"), M_STONE)
	_collide(_lpoly(curve))


## A barrel along v between two u: `ribbed` draws the pale bars of a rooflight on it.
func _tw_barrel(y: float, u0: float, u1: float, v0: float, v1: float, rise: float, col: Color, ribbed: bool) -> void:
	const N := 8
	var pts: Array[Vector2] = []
	for k in N + 1:
		var t := -1.0 + 2.0 * k / N
		pts.append(Vector2(lerpf(u0, u1, float(k) / N), y + rise * sqrt(maxf(1.0 - t * t * 0.92, 0.0)) - rise * 0.28))
	var cuts := 11 if ribbed else 1
	for k in N:
		var d := pts[k + 1] - pts[k]
		var up := Vector2(-d.y, d.x).normalized()
		var n := Vector3(_a.x * up.x, up.y, _a.y * up.x)
		for c in cuts:
			var va := lerpf(v0, v1, float(c) / cuts)
			var vb := lerpf(v0, v1, float(c + 1) / cuts)
			var p0 := _w(pts[k].x, va)
			var p1 := _w(pts[k + 1].x, va)
			var q0 := _w(pts[k].x, vb)
			var q1 := _w(pts[k + 1].x, vb)
			_quad(Vector3(p0.x, pts[k].y, p0.y), Vector3(p1.x, pts[k + 1].y, p1.y), Vector3(q1.x, pts[k + 1].y, q1.y),
					Vector3(q0.x, pts[k].y, q0.y), n, col if c % 2 == 0 else col.darkened(0.09))
		for face: Array in [[v0, -_b], [v1, _b]]:
			var a := _w(pts[k].x, face[0])
			var b := _w(pts[k + 1].x, face[0])
			var out := Vector3((face[1] as Vector2).x, 0.0, (face[1] as Vector2).y)
			_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, pts[k + 1].y, b.y), Vector3(a.x, pts[k].y, a.y), out, col.darkened(0.12))


## The portico (T45-01, straight on): a deep white entablature over the whole front on twelve slender
## columns, TORWAR in grey letters across it (lit white at night), a low curved parapet over its middle.
func _torwar_portico(g: float) -> void:
	_tw_frame()
	var u0: float = TW_FRONT[0]
	var u1: float = TW_FRONT[1]
	var v0: float = TW_FRONT[2]
	var vf: float = TW_FRONT[3]
	var mid := (u0 + u1) * 0.5
	var y0 := g + 13.3
	var top := g + 15.9
	_ubox(u0, u1, v0, vf, y0, top, TW_WHITE, M_STONE, TW_WHITE.darkened(0.06))
	# the flat roof between the glass and the entablature
	_ubox(u0, u1, TW_HOUSE[3], v0, g + 14.4, g + 15.2, TW_WHITE, M_STONE, TW_FELT)
	_soffit(_urect(u0, u1, TW_HOUSE[3], vf), y0, TW_WHITE.darkened(0.18))
	var gf: float = map.terrain_height(_w(mid, 9.0).x, _w(mid, 9.0).y)
	for k in TW_COLS:
		var cu := mid + (float(k) - (TW_COLS - 1) * 0.5) * 3.4
		_prism(_circle(_w(cu, 9.0), 0.36, 8), gf - 0.6, y0 + 0.05, TW_COLUMN, TW_COLUMN, M_STONE, M_STONE)
	# the curved parapet
	const AW := 10.5
	const N := 14
	var prof: Array[Vector2] = []
	for k in N + 1:
		var t := -1.0 + 2.0 * k / N
		prof.append(Vector2(mid + AW * t, top + 0.03 + 1.9 * pow(maxf(1.0 - t * t, 0.0), 0.6)))
	for k in N:
		var d := prof[k + 1] - prof[k]
		var up := Vector2(-d.y, d.x).normalized()
		var a0 := _w(prof[k].x, vf)
		var a1 := _w(prof[k + 1].x, vf)
		var b0 := _w(prof[k].x, vf - 0.9)
		var b1 := _w(prof[k + 1].x, vf - 0.9)
		_quad(Vector3(a0.x, top, a0.y), Vector3(a1.x, top, a1.y), Vector3(a1.x, prof[k + 1].y, a1.y), Vector3(a0.x, prof[k].y, a0.y),
				Vector3(_b.x, 0.0, _b.y), TW_WHITE)
		_quad(Vector3(b0.x, top, b0.y), Vector3(b1.x, top, b1.y), Vector3(b1.x, prof[k + 1].y, b1.y), Vector3(b0.x, prof[k].y, b0.y),
				Vector3(-_b.x, 0.0, -_b.y), TW_WHITE)
		_quad(Vector3(a0.x, prof[k].y, a0.y), Vector3(a1.x, prof[k + 1].y, a1.y), Vector3(b1.x, prof[k + 1].y, b1.y),
				Vector3(b0.x, prof[k].y, b0.y), Vector3(_a.x * up.x, up.y, _a.y * up.x), TW_WHITE.darkened(0.04))
	# TORWAR in pixel letters on the entablature's face, each row's runs one face.
	var word := "TORWAR"
	var pu := 0.36
	var py := 0.22
	var us := mid - PixelFont.width(word) * pu * 0.5
	var y_top := g + 15.45
	var rows := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	_mode = M_LAMP
	for row: int in rows:
		var xs: Array = rows[row]
		xs.sort()
		var s0: int = xs[0]
		var prev: int = xs[0]
		for idx in range(1, xs.size() + 1):
			var x: int = xs[idx] if idx < xs.size() else -999
			if x == prev + 1:
				prev = x
				continue
			var y := y_top - float(row - PixelFont.BODY + 1) * py
			_wall(_w(us + s0 * pu, vf + 0.06), _w(us + (prev + 1) * pu, vf + 0.06), y - py, y, _b, TW_LETTER)
			s0 = x
			prev = x
	_mode = M_STONE


# --- The tennis club's centre court -------------------------------------------------------------

## The frame of the centre court: u east across it, v south along it.
const LT_O := Vector2(916.6, 1548.0)
const LT_A := Vector2(0.99851, 0.05457)
const LT_PARTS: Array[Vector2] = [Vector2(882.4, 1574.8), Vector2(942.5, 1522.8), Vector2(928.7, 1582.5), Vector2(905.4, 1589.6)]
const LT_CONCRETE := Color("#cfcdc3")
const LT_TREAD := Color("#a9ab9d")
const LT_GREEN := Color("#5c8a63")
const LT_RED := Color("#b04a3e")
const LT_FENCE := Color("#1f6e53")
const LT_ROWS := 13
const LT_LOW := 1.8
const LT_TOP := 9.6
const LT_SLICES := 8


func _find_legia_tennis() -> void:
	var rings: Array = []
	for first: Vector2 in LT_PARTS:
		for building: Dictionary in data.get("buildings", []):
			var p: Array = building["p"]
			if p.size() >= 6 and Vector2(p[0], p[1]).distance_to(first) < 0.15:
				rings.append(_pts(p))
				break
	if rings.size() == LT_PARTS.size():
		_add_site("legia_tennis", rings)
		sites[-1]["rings"] = rings


## The plan of a stand, `t` -1 (north) to 1 (south), `k` 0 at the court to 1 at the rim: a shallow arc.
func _lt_plan(side: float, t: float, k: float) -> Vector2:
	var u := lerpf(19.7 - 2.6 * t * t, 36.0 - 3.3 * t * t, k)
	return _w(side * u, t * lerpf(25.0, 28.6, k))


func _build_legia_tennis(site: Dictionary) -> void:
	_o = LT_O
	_a = LT_A
	_b = Vector2(-LT_A.y, LT_A.x)
	_mode = M_STONE
	_g = map.terrain_height(LT_O.x, LT_O.y)
	for side: float in [-1.0, 1.0]:
		_lt_stand(side)
	_lt_hall()
	# the club house south of the court and its small wing
	_prism(kit_ccw(_lpoly([[-9.0, 34.0], [14.0, 34.0], [14.0, 42.0], [-9.0, 42.0]])), _g - 1.0, _g + 4.3, Color("#e4e1d8"), Color("#565a5c"))
	_prism(kit_ccw(_lpoly([[-12.6, 35.0], [-9.0, 35.0], [-9.0, 43.7], [-14.4, 43.7], [-14.4, 41.9], [-12.6, 41.8]])), _g - 1.0, _g + 3.4,
			LT_CONCRETE, Color("#6b6f70"))
	for k in 8:
		_mode = _lit(k, _g + 1.0)
		_wall(_w(-7.6 + k * 2.75 - 0.95, 33.94), _w(-7.6 + k * 2.75 + 0.95, 33.94), _g + 1.0, _g + 3.0, -_b, Color("#46545b"))
	_mode = M_STONE
	for ring: PackedVector2Array in site["rings"]:
		_collide(ring)
	# The stands' drawn front wall is an arc up to 0.7 m before the map's outline.
	for side: float in [-1.0, 1.0]:
		var front := PackedVector2Array()
		for s in LT_SLICES + 1:
			front.append(_lt_plan(side, -1.0 + 2.0 * s / LT_SLICES, 0.0))
		_collide(front, false)


## One stand: rows of benches on raked concrete, seats in blocks of green with some red, aisles between the
## slices, four dark stairheads, a pale rim, and under it a wall that leans out on ribs.
func _lt_stand(side: float) -> void:
	var step := (LT_TOP - LT_LOW) / LT_ROWS
	for s in LT_SLICES:
		var t0 := -1.0 + 2.0 * s / LT_SLICES
		var t1 := -1.0 + 2.0 * (s + 1) / LT_SLICES
		for r in LT_ROWS:
			var k0 := float(r) / LT_ROWS
			var k1 := float(r + 1) / LT_ROWS
			var y := _g + LT_LOW + step * (r + 1)
			var a := _lt_plan(side, t0, k0)
			var b := _lt_plan(side, t1, k0)
			var c := _lt_plan(side, t1, k1)
			var d := _lt_plan(side, t0, k1)
			var red := (s * 5 + (r / 3) * 3 + (1 if side > 0.0 else 0)) % 7 == 2
			_wall(a, b, y - step, y, -_a * side, LT_CONCRETE.darkened(0.25))
			_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), Vector3.UP, LT_TREAD)
			# the seats: a low strip over the front half of the tread, short of the aisles
			var p := a.lerp(b, 0.07)
			var q := a.lerp(b, 0.93)
			var p1 := p.lerp(d.lerp(c, 0.07), 0.55)
			var q1 := q.lerp(d.lerp(c, 0.93), 0.55)
			if s % 2 == 1 and r >= 5 and r <= 7:  # the stairhead
				p = a.lerp(b, 0.36)
				p1 = p.lerp(d.lerp(c, 0.36), 0.55)
			var col := LT_RED if red else LT_GREEN
			_quad(Vector3(p.x, y + 0.42, p.y), Vector3(q.x, y + 0.42, q.y), Vector3(q1.x, y + 0.42, q1.y), Vector3(p1.x, y + 0.42, p1.y), Vector3.UP, col)
			_wall(p, q, y, y + 0.42, -_a * side, col.darkened(0.25))
		if s % 2 == 1:
			var y := _g + LT_LOW + step * 5.0
			var mid := (t0 + t1) * 0.5 - 0.075
			var ring := PackedVector2Array([_lt_plan(side, mid - 0.045, 0.4), _lt_plan(side, mid + 0.045, 0.4), _lt_plan(side, mid + 0.045, 0.62),
					_lt_plan(side, mid - 0.045, 0.62)])
			_prism(kit_ccw(ring), y, y + 2.3, LT_CONCRETE, Color("#31373a"))
	# the front wall, the rim, the wall leaning out under it, the two ends
	for s in LT_SLICES:
		var t0 := -1.0 + 2.0 * s / LT_SLICES
		var t1 := -1.0 + 2.0 * (s + 1) / LT_SLICES
		_wall(_lt_plan(side, t0, 0.0), _lt_plan(side, t1, 0.0), _g - 1.0, _g + LT_LOW, -_a * side, LT_CONCRETE)
		var r0 := _lt_plan(side, t0, 1.0)
		var r1 := _lt_plan(side, t1, 1.0)
		var e0 := _lt_plan(side, t0, 1.035)
		var e1 := _lt_plan(side, t1, 1.035)
		var top := _g + LT_TOP + 1.1
		_wall(r0, r1, _g + LT_TOP, top, -_a * side, LT_CONCRETE)
		_wall(e0, e1, _g + LT_TOP - 0.6, top, _a * side, LT_CONCRETE)
		_quad(Vector3(r0.x, top, r0.y), Vector3(r1.x, top, r1.y), Vector3(e1.x, top, e1.y), Vector3(e0.x, top, e0.y), Vector3.UP, LT_CONCRETE.lightened(0.15))
		var f0 := _lt_plan(side, t0, 0.66)
		var f1 := _lt_plan(side, t1, 0.66)
		_quad(Vector3(f0.x, _g - 1.0, f0.y), Vector3(f1.x, _g - 1.0, f1.y), Vector3(e1.x, _g + LT_TOP - 0.6, e1.y), Vector3(e0.x, _g + LT_TOP - 0.6, e0.y),
				Vector3(_a.x * side * 0.9, -0.43, _a.y * side * 0.9), LT_CONCRETE.darkened(0.12))
	for s in LT_SLICES + 1:
		var t := -1.0 + 2.0 * s / LT_SLICES
		var foot := _lt_plan(side, t * 0.985, 0.72)
		var head := _lt_plan(side, t * 0.985, 1.03)
		_beam(Vector3(foot.x, _g - 0.5, foot.y), Vector3(head.x, _g + LT_TOP - 0.5, head.y), 0.7, LT_CONCRETE)
	for t: float in [-1.0, 1.0]:
		var a := _lt_plan(side, t, 0.0)
		var b := _lt_plan(side, t, 1.035)
		var f := _lt_plan(side, t, 0.66)
		var n := Vector3(_b.x, 0.0, _b.y) * t
		var rim := _g + LT_TOP + 1.1
		_quad(Vector3(a.x, _g - 1.0, a.y), Vector3(f.x, _g - 1.0, f.y), Vector3(b.x, rim, b.y), Vector3(a.x, _g + LT_LOW + 1.1, a.y), n, LT_CONCRETE)


## The small hall at the court's north end: a low arched roof over a green front.
func _lt_hall() -> void:
	const N := 6
	var u0 := -14.5
	var u1 := 13.6
	_ubox(u0, u1, -28.6, -21.6, _g - 1.0, _g + 3.6, Color("#dcd8cc"))
	_wall(_w(u0, -21.5), _w(u1, -21.5), _g + 1.9, _g + 3.6, _b, LT_FENCE)
	for k in 9:
		var u := -12.6 + k * 3.1
		_wall(_w(u - 0.9, -21.44), _w(u + 0.9, -21.44), _g + 2.45, _g + 3.0, _b, Color("#e9efe9"))
	for k in N:
		var a0 := PI * k / N
		var a1 := PI * (k + 1) / N
		var p := Vector2(-25.1 - 3.8 * cos(a0), _g + 3.6 + 2.0 * sin(a0))
		var q := Vector2(-25.1 - 3.8 * cos(a1), _g + 3.6 + 2.0 * sin(a1))
		var up := Vector2(-(q.y - p.y), q.x - p.x).normalized()
		var c: Array[Vector2] = [_w(u0 - 0.3, p.x), _w(u1 + 0.3, p.x), _w(u1 + 0.3, q.x), _w(u0 - 0.3, q.x)]
		_quad(Vector3(c[0].x, p.y, c[0].y), Vector3(c[1].x, p.y, c[1].y), Vector3(c[2].x, q.y, c[2].y), Vector3(c[3].x, q.y, c[3].y),
				Vector3(_b.x * up.x, up.y, _b.y * up.x), Color("#e6dfcd") if k % 2 == 0 else Color("#ddd5c1"))
		for e: Array in [[u0 - 0.3, -1.0], [u1 + 0.3, 1.0]]:
			var m := _w(e[0], -25.1)
			var i := _w(e[0], p.x)
			var j := _w(e[0], q.x)
			_tri(Vector3(m.x, _g + 3.6, m.y), Vector3(i.x, p.y, i.y), Vector3(j.x, q.y, j.y), Vector3(_a.x, 0.0, _a.y) * float(e[1]),
					Color("#d3ccba"), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_collide(_urect(u0, u1, -28.6, -21.6))


# --- The British Embassy ------------------------------------------------------------------------

## Kawalerii 12 (Tony Fretton Architects, 2009): u east along the street front, v south towards the street.
const UE_O := Vector2(1080.4, 1704.7)
const UE_A := Vector2(0.99935, 0.03608)
const UE_PARTS: Array[Vector2] = [Vector2(1066.0, 1714.7), Vector2(1094.6, 1694.5), Vector2(1066.9, 1693.5), Vector2(1109.5, 1695.3)]
const UE_GLASS := Color("#66838c")
const UE_BRONZE := Color("#7c6d5a")
const UE_FIN := Color("#5b5247")
const UE_STONE := Color("#d2cdc1")
const UE_GRAVEL := Color("#b9aca2")
const UE_WING := 10.4
const UE_MID := 14.8


func _find_uk_embassy() -> void:
	var rings: Array = []
	for first: Vector2 in UE_PARTS:
		for building: Dictionary in data.get("buildings", []):
			var p: Array = building["p"]
			if p.size() >= 6 and Vector2(p[0], p[1]).distance_to(first) < 0.15:
				rings.append(_pts(p))
				break
	if rings.size() == UE_PARTS.size():
		_add_site("uk_embassy", rings)
		sites[-1]["rings"] = rings


func _ue_frame() -> void:
	_o = UE_O
	_a = UE_A
	_b = Vector2(-UE_A.y, UE_A.x)
	_mode = M_STONE


## Three storeys the whole length behind a second skin of glass on bronze fins, a fourth over the middle; the
## wings' roofs are gardens round a rooflight; a glass-roofed porch, and the garage under skylights.
func _build_uk_embassy(site: Dictionary) -> void:
	_g = _ground_under(site["rings"][2])
	var g := _g
	_ue_frame()
	_ubox(-28.8, 28.7, -10.8, 10.6, g - 1.0, g + UE_WING, UE_BRONZE, M_STONE, UE_STONE)
	_ubox(-14.0, 13.8, -10.8, 10.6, g + UE_WING, g + UE_MID, UE_BRONZE, M_STONE, UE_STONE)
	for f: Array in [[_w(-28.8, 10.6), _w(28.7, 10.6), _b, 26], [_w(28.7, -10.8), _w(28.7, 10.6), _a, 9], [_w(-28.8, -10.8), _w(-28.8, 10.6), -_a, 9],
			[_w(-28.8, -10.8), _w(28.7, -10.8), -_b, 26]]:
		var w := kit_front_out(f[0], f[1], f[2])
		kit_face(0.0)
		kit_night("office_rows", g + UE_WING)
		kit_curtain(0.4, w - 0.4, g + 0.4, g + UE_WING - 0.7, (w - 0.8) / int(f[3]), 3.1, UE_GLASS, UE_BRONZE, UE_FIN)
	_ue_frame()
	for f: Array in [[_w(-14.0, 10.6), _w(13.8, 10.6), _b, 14], [_w(-14.0, -10.8), _w(13.8, -10.8), -_b, 14]]:
		var w := kit_front_out(f[0], f[1], f[2])
		kit_face(0.0)
		kit_night("office_rows", g + UE_MID)
		kit_curtain(0.3, w - 0.3, g + UE_WING + 0.2, g + UE_MID - 0.6, (w - 0.6) / int(f[3]), 3.6, Color("#5d7a78"), UE_BRONZE, UE_STONE)
	_ue_frame()
	# the roofs inside their stone rims
	_cap(_urect(-13.2, 13.0, -10.0, 9.8), g + UE_MID + 0.05, UE_GRAVEL)
	_ubox(7.2, 7.6, -10.0, 9.8, g + UE_MID, g + UE_MID + 1.0, UE_STONE)
	for b: Array in [[-6.0, 1.0, 2.6, 0.7, 1.5], [-1.0, -1.5, 1.6, 1.4, 1.9], [2.6, 2.4, 1.0, 0.9, 1.2], [10.2, -5.0, 1.6, 2.6, 1.7], [10.2, 3.5, 1.6, 3.4, 1.3]]:
		_lbox(b[0], b[1], b[2], b[3], g + UE_MID, g + UE_MID + float(b[4]), Color("#a9b0b0"), M_STONE, Color("#c4cac8"))
	for at: Vector2 in [Vector2(-10.5, -7.0), Vector2(-7.5, -7.0), Vector2(-10.5, 6.6), Vector2(2.0, 7.4), Vector2(4.6, 7.4)]:
		_lbox(at.x, at.y, 0.7, 0.7, g + UE_MID, g + UE_MID + 0.5, UE_STONE, M_STONE, Color("#5e6a70"))
	for side: float in [-1.0, 1.0]:
		var mid := side * 21.3
		var bed := Color("#66703c") if side < 0.0 else Color("#4d7038")
		_cap(_urect(mid - 6.6, mid + 6.6, -10.0, 9.8), g + UE_WING + 0.05, Color("#dcd6c9"))
		_ubox(mid - 5.6, mid + 4.4, -7.4, -3.4, g + UE_WING, g + UE_WING + 0.9, bed.darkened(0.2), M_STONE, bed)
		_ubox(mid - 5.6, mid - 3.2, -3.4, 6.8, g + UE_WING, g + UE_WING + 0.8, bed.darkened(0.2), M_STONE, bed.lightened(0.08))
		_ubox(mid - 2.0, mid + 3.6, -2.6, 2.8, g + UE_WING, g + UE_WING + 0.7, UE_STONE, M_STONE, Color("#7f9bab"))
		for k in 4:
			_cap(_urect(mid - 2.0 + k * 1.4 + 1.3, mid - 2.0 + k * 1.4 + 1.45, -2.6, 2.8), g + UE_WING + 0.76, Color("#dfe4e4"))
	# the porch
	_ubox(-3.4, 3.4, 10.6, 18.4, g + 3.3, g + 3.9, UE_STONE, M_STONE, Color("#8ea3a6"))
	for u: float in [-3.1, 3.1]:
		for v: float in [13.0, 18.0]:
			_lbox(u, v, 0.18, 0.18, g - 0.5, g + 3.3, UE_FIN)
	# the garage under its skylights
	_ubox(28.7, 44.8, -10.4, 10.1, g - 1.0, g + 4.0, UE_STONE, M_STONE, Color("#cdc6ba"))
	for r in 2:
		for k in 4:
			_lbox(33.2 + r * 7.0, -7.6 + k * 5.0, 0.8, 0.8, g + 4.0, g + 4.25, UE_STONE, M_STONE, Color("#4b575e"))
	_wall(_w(31.5, 10.16), _w(36.5, 10.16), g + 0.1, g + 2.9, _b, Color("#5f686b"))
	for ring: PackedVector2Array in site["rings"]:
		_collide(ring)
