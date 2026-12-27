extends "res://scripts/landmarks/shared.gd"
## Młotek, Smolna 8 (1964-76, Jan Bogusławski and Bohdan Gniewiewski), remodelled 2026-12-22 for F's
## light reel from his two photos, 17 Commons photos, the ortho and the 3D view. The slab of
## grey-brown roughcast with its rows of home windows, balconies with a yellow flower trough at both
## ends, a pale west end with the stair slot, and on top the hammer's head: a glazed event room (once
## the Akropol café) under a concrete mass with a dipped roofline, its jaw thrown out over the east
## end. At the foot the café terrace under a concrete pergola, the entrance canopy and its steps.
## Every window comes from mlotek_lights.gd's table. Frame: u along the slab from its west end, v from
## the north side to the south side. Spec mlotek.md.
const MlotekLights := preload("res://scripts/mlotek_lights.gd")
const ML_AT := Vector2(83.0, 32.0)
const ML_O := MlotekLights.O
const ML_A := MlotekLights.A
const ML_LEN := MlotekLights.LEN
const ML_WID := MlotekLights.WID
const ML_GROUND := MlotekLights.GROUND
const ML_FLOOR := MlotekLights.FLOOR
const ML_FLOORS := MlotekLights.FLOORS
const ML_BAY := 5.45         # the west balconies' reach round the corner
const ML_TOP_RAIL := 54.25   # the slab's east corner stops here, under the jaw
const ML_NECK := 57.7        # the slab's top, over the ground
const ML_LEDGE := 58.1       # the ledge under the glass
const ML_BAND := 58.55       # the glass band's sill
const ML_BAND_TOP := 60.0    # and the underside of the concrete mass
const ML_ROOF_W := Vector2(-0.25, 62.5)   # the roofline: up at the west end, a dip, up to the east tip
const ML_ROOF_LOW := Vector2(5.8, 62.0)
const ML_ROOF_E := Vector2(40.3, 63.4)
const ML_JAW_FOOT := Vector2(32.3, 55.7)  # the jaw's underside, from the slab
const ML_JAW_TIP := Vector2(39.2, 57.1)   # to its lip
const ML_TERRACE := 3.3      # the terrace floor over the site's low (north) ground
const ML_STEPS := 1.0        # the entrance flight's rise
const ML_HEAD := Color("#9a948a")
const ML_SOFFIT := Color("#46423d")
const ML_VOID := Color("#4a463f")      # the open west terrace's inside
const ML_YELLOW := Color("#e0c02e")
const ML_DARK := Color("#3a3d40")
const ML_RAIL := Color("#57534d")
const ML_BACK := Color("#7d766b")
const ML_STRIP := Color("#5f584e")
const ML_FRAME := Color("#eeeeea")
const ML_GLASS := Color("#566676")
const ML_PALE := Color("#b9b8b1")
const ML_CONCRETE := Color("#9b978e")
const ML_ROOF := Color("#75777a")
const ML_RIM := Color("#c8c6bf")
const ML_TILE := Color("#96584a")
const ML_WHITE := Color("#e6e5df")
const ML_HEDGE := Color("#3f5a34")
const ML_YEW := Color("#2c4230")
const ML_PICKETS := [Color("#e8c437"), Color("#58a868"), Color("#d8604a"), Color("#4f8fc0"), Color("#9a6cb0")]


func _find_mlotek() -> void:
	var q := _tallest_at(ML_AT)
	if q.size() < 3 or not Geometry2D.is_point_in_polygon(ML_O + ML_A * 18.0 + Vector2(-ML_A.y, ML_A.x) * 8.0, q):
		return
	_add_site("mlotek", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "mlotek":
		sites[-1]["ring"] = _simplify(q, 0.4)
		sites[-1]["raw"] = q


## The building's own frame again after a front.
func _ml_frame() -> void:
	_o = ML_O
	_a = ML_A
	_b = Vector2(-ML_A.y, ML_A.x)   # from the north side to the south side
	_face = 0.0


func _build_mlotek(site: Dictionary) -> void:
	_g = _ground_under(site["ring"])
	var g := _g
	MlotekLights.ground = g
	_ml_frame()
	_mode = M_STONE
	# shaft: the slab to the neck, a shorter piece under the top terrace, the fins that close both long
	# faces over the east balconies.
	var none := Color(0, 0, 0, 0)
	_prism(_rect(18.9, ML_WID * 0.5, 13.4, ML_WID * 0.5), g - 0.8, g + ML_NECK, ML_WALL, none, M_STONE)
	_lbox(32.85, ML_WID * 0.5, 0.55, ML_WID * 0.5, g - 0.8, g + ML_TOP_RAIL - 0.85, ML_WALL, M_STONE, ML_CONCRETE)
	for v: float in [0.12, ML_WID - 0.12]:
		_lbox(34.45, v, 1.05, 0.12, g - 0.8, g + ML_TOP_RAIL, ML_WALL, M_STONE, ML_CONCRETE)
		_lbox(32.85, v, 0.55, 0.12, g + ML_TOP_RAIL - 0.85, g + ML_TOP_RAIL, ML_WALL, M_STONE, ML_CONCRETE)
	# the west bay: its core behind the corner balconies and the pale end wall in front of them.
	_prism(_rect(2.9, ML_WID * 0.5, 2.6, 6.55), g - 0.8, g + ML_NECK, ML_BACK, none, M_STONE)
	_prism(_rect(0.15, ML_WID * 0.5, 0.15, 7.55), g - 0.8, g + ML_NECK, ML_PALE, none, M_STONE)
	_build_mlotek_fronts(g)
	_build_mlotek_stacks(g)
	_build_mlotek_head(g)
	_build_mlotek_foot(g)
	_collide_raw(site)


## window_groups, stair_slot: every home window of the table on its wall, the dark panels between the
## groups of one row, the painted lowest row with the south door, the stair slot of the west end.
func _build_mlotek_fronts(g: float) -> void:
	# Filmed with its lights out, a white frame round every black pane reads as a drawing of windows.
	var frame := ML_FRAME.darkened(MlotekLights.DARK_FRAMES) if MlotekLights.dark else ML_FRAME
	var unit := ML_WHITE.darkened(MlotekLights.DARK_FRAMES) if MlotekLights.dark else ML_WHITE
	for row in MlotekLights.ROW.size():
		var r: Array = MlotekLights.ROW[row]
		var a := MlotekLights.along(r[0], r[1])
		var b := MlotekLights.along(r[0], r[2])
		for k in ML_FLOORS:
			if not MlotekLights.exists(row, k):
				continue
			var f := MlotekLights.front(r[0], MlotekLights.inset(row, k))
			kit_front(Vector2(f.x, f.y), Vector2(f.z, f.w))
			kit_face(0.025)
			kit_home_window((a + b) * 0.5, g + MlotekLights.sill(row, k), MlotekLights.HIGH, absf(b - a) * 0.5, r[3],
					frame, ML_GLASS, MlotekLights.rank(row, k), HomeLight.AUTO, false, MlotekLights.warmth(row, k))
	var south := MlotekLights.front(MlotekLights.Face.SOUTH)
	kit_front(Vector2(south.x, south.y), Vector2(south.z, south.w))
	for k in range(1, ML_FLOORS):
		var y := g + ML_GROUND + ML_FLOOR * k + MlotekLights.SILL
		_kquad(5.75, 25.05, y - 0.1, y + MlotekLights.HIGH + 0.1, 0.028, ML_STRIP)
		_kquad(29.05, 34.35, y - MlotekLights.SILL - 0.04, y - MlotekLights.SILL + 0.04, 0.03, ML_WALL.darkened(0.14))
	_kquad(5.55, 28.9, g - 0.5, g + ML_GROUND + 2.55, 0.028, ML_PALE)
	# the door to the lawn, where the mapped path meets the front (u 13.2).
	_kquad(12.2, 14.2, g + ML_GROUND - 0.1, g + ML_GROUND + 2.3, 0.055, ML_DARK)
	_kquad(12.3, 13.15, g + ML_GROUND, g + ML_GROUND + 2.2, 0.08, ML_GLASS, pack_pane(0, 0.05, 0.7))
	_kquad(13.25, 14.1, g + ML_GROUND, g + ML_GROUND + 2.2, 0.08, ML_GLASS, pack_pane(0, 0.05, 0.7))
	_kbox(11.8, 14.6, 0.0, 1.3, g + ML_GROUND + 2.4, g + ML_GROUND + 2.6, ML_CONCRETE)
	_kbox(11.8, 14.6, 0.0, 3.9, g - 0.5, g + ML_GROUND - 0.1, ML_CONCRETE)
	for at: Vector2 in [Vector2(23.2, 17), Vector2(24.0, 14), Vector2(19.0, 13), Vector2(23.6, 12), Vector2(18.4, 9),
			Vector2(24.2, 8), Vector2(14.0, 7), Vector2(27.7, 5), Vector2(14.6, 4)]:
		var y := g + ML_GROUND + ML_FLOOR * at.y + 0.05
		_kbox(at.x - 0.42, at.x + 0.42, 0.0, 0.32, y, y + 0.55, unit)
	var north := MlotekLights.front(MlotekLights.Face.NORTH)
	kit_front(Vector2(north.x, north.y), Vector2(north.z, north.w))
	for k in ML_FLOORS:
		var y := g + ML_GROUND + ML_FLOOR * k + MlotekLights.SILL
		_kquad(10.65, 29.7, y - 0.1, y + MlotekLights.HIGH + 0.1, 0.028, ML_STRIP)
		_kquad(1.15, 6.3, y - MlotekLights.SILL - 0.04, y - MlotekLights.SILL + 0.04, 0.03, ML_WALL.darkened(0.14))
	# the stair's dark slot on the pale end.
	var west := MlotekLights.front(MlotekLights.Face.WEST)
	kit_front(Vector2(west.x, west.y), Vector2(west.z, west.w))
	_kquad(7.2, 9.85, g + 4.4, g + ML_NECK - 0.3, 0.028, ML_STRIP)
	_ml_frame()


## balcony_stack: a storey is a slab edge, a dark ribbed rail and the yellow trough on top of it; the
## deep stack over the whole east end in three bays, the west one round both corners.
func _build_mlotek_stacks(g: float) -> void:
	for v: float in [5.75, 11.6]:
		_lbox(34.25, v, 0.85, 0.12, g - 0.8, g + ML_TOP_RAIL - 0.9, ML_BACK, M_STONE, ML_CONCRETE)
	for k in range(1, ML_FLOORS):
		var y := g + ML_GROUND + ML_FLOOR * k
		var east := MlotekLights.front(MlotekLights.Face.EAST, -0.04)
		kit_front(Vector2(east.x, east.y), Vector2(east.z, east.w))
		kit_balcony_flush(0.0, ML_WID, y, 2.1, ML_RAIL, ML_CONCRETE, ML_SOFFIT)
		for bay: Vector2 in [Vector2(0.0, 5.45), Vector2(5.5, 11.3), Vector2(11.35, ML_WID)]:
			# here and there a flat has taken its trough down (photos 15, 16)
			if k == ML_FLOORS - 1 or _hash01(bay.x + 0.7, k * 1.7) < 0.9:
				kit_trough(bay.x, bay.y, y + 0.38, 0.47, ML_YELLOW)
		for face: MlotekLights.Face in [MlotekLights.Face.SOUTH, MlotekLights.Face.NORTH]:
			var f := MlotekLights.front(face)
			kit_front(Vector2(f.x, f.y), Vector2(f.z, f.w))
			var a := MlotekLights.along(face, 0.0)
			var b := MlotekLights.along(face, ML_BAY)
			kit_balcony_flush(minf(a, b), maxf(a, b), y, 2.0, ML_RAIL, ML_CONCRETE, ML_SOFFIT)
			kit_trough(minf(a, b), maxf(a, b), y + 0.38, 0.47, ML_YELLOW)
			# the balcony's west end, a metre beside the pale wall
			var w := MlotekLights.front(MlotekLights.Face.WEST)
			kit_front(Vector2(w.x, w.y), Vector2(w.z, w.w))
			var v0 := 0.0 if face == MlotekLights.Face.NORTH else ML_WID - 1.0
			_kquad(v0, v0 + 1.0, y - 0.45, y + 0.38, 0.0, ML_RAIL)
			_kquad(v0, v0 + 1.0, y + 0.38, y + 0.85, 0.0, ML_YELLOW)
	_ml_frame()


## A side of the head: the outline `pts` (u, y over the ground, convex, in order) on the plane v.
func _ml_side(pts: Array, v: float, col: Color) -> void:
	var n := Vector3(_b.x, 0.0, _b.y) * (1.0 if v > ML_WID * 0.5 else -1.0)
	var at: Array[Vector3] = []
	for p: Vector2 in pts:
		var q := _w(p.x, v)
		at.append(Vector3(q.x, _g + p.y, q.y))
	for k in range(1, at.size() - 1):
		_tri(at[0], at[k], at[k + 1], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A plane across the head from v0 to v1 between two points of its long section, facing `n` (u, y).
func _ml_across(p: Vector2, q: Vector2, v0: float, v1: float, n: Vector2, col: Color) -> void:
	var a := _w(p.x, v0)
	var b := _w(p.x, v1)
	var c := _w(q.x, v1)
	var d := _w(q.x, v0)
	_quad(Vector3(a.x, _g + p.y, a.y), Vector3(b.x, _g + p.y, b.y), Vector3(c.x, _g + q.y, c.y), Vector3(d.x, _g + q.y, d.y),
			Vector3(_a.x * n.x, n.y, _a.y * n.x).normalized(), col)


## jaw, ledge, head_glass, crown_mass, roof_plant: the hammer's head.
func _build_mlotek_head(g: float) -> void:
	var v0 := -0.6
	var v1 := ML_WID + 0.6
	_mode = M_STONE
	# The jaw: its sides in the slab's own plane, the sloping underside over the top terrace, the lip.
	var j0 := -0.05
	var j1 := ML_WID + 0.05
	for v: float in [j0, j1]:
		_ml_side([ML_JAW_FOOT, ML_JAW_TIP, Vector2(ML_JAW_TIP.x, ML_LEDGE), Vector2(ML_JAW_FOOT.x, ML_LEDGE)], v, ML_WALL)
	_ml_across(ML_JAW_FOOT, ML_JAW_TIP, j0, j1, Vector2(ML_JAW_TIP.y - ML_JAW_FOOT.y, ML_JAW_FOOT.x - ML_JAW_TIP.x), ML_SOFFIT)
	_ml_across(ML_JAW_TIP, Vector2(ML_JAW_TIP.x, ML_LEDGE), j0, j1, Vector2.RIGHT, ML_HEAD.darkened(0.06))
	# the lamp in the top terrace's open north corner (F's night photo)
	_lbox(33.4, 3.0, 0.16, 0.16, g + 55.35, g + 55.8, ML_WHITE, M_STONE if MlotekLights.dark else M_LAMP, ML_WHITE)
	# The neck's shadow gap, then the ledge all round.
	_prism(_rect(16.0, ML_WID * 0.5, 15.8, ML_WID * 0.5 - 0.5), g + ML_NECK - 0.2, g + ML_LEDGE, ML_SOFFIT, Color(0, 0, 0, 0), M_STONE)
	_cap(PackedVector2Array([_w(0.0, 0.0), _w(ML_JAW_FOOT.x, 0.0), _w(ML_JAW_FOOT.x, ML_WID), _w(0.0, ML_WID)]), g + ML_NECK, ML_CONCRETE)
	var ledge := PackedVector2Array([_w(-0.25, v0 - 0.12), _w(39.85, v0 - 0.12), _w(39.85, v1 + 0.12), _w(-0.25, v1 + 0.12)])
	_hang(ledge, g + ML_LEDGE, g + ML_BAND, ML_HEAD.lightened(0.08), ML_VOID, ML_SOFFIT)
	_build_mlotek_band(g, v0, v1)
	# crown_mass: the concrete over the glass, its roofline dipping near the west end.
	var w0 := Vector2(ML_ROOF_W.x, ML_BAND_TOP)
	var w1 := Vector2(ML_ROOF_LOW.x, ML_BAND_TOP)
	var e0 := Vector2(39.8, ML_BAND_TOP)
	for v: float in [v0, v1]:
		_ml_side([w0, w1, ML_ROOF_LOW, ML_ROOF_W], v, ML_HEAD)
		_ml_side([w1, e0, ML_ROOF_E, ML_ROOF_LOW], v, ML_HEAD)
	_ml_across(w0, ML_ROOF_W, v0, v1, Vector2.LEFT, ML_HEAD)
	_ml_across(e0, ML_ROOF_E, v0, v1, Vector2(ML_ROOF_E.y - e0.y, e0.x - ML_ROOF_E.x), ML_HEAD.darkened(0.05))
	# the east end's board-marked panel in its raised frame
	var lean := Vector2(ML_ROOF_E.y - e0.y, e0.x - ML_ROOF_E.x)
	var low := e0.lerp(ML_ROOF_E, 0.12) + Vector2(0.03, 0.0)
	var high := e0.lerp(ML_ROOF_E, 0.88) + Vector2(0.03, 0.0)
	_ml_across(low, high, v0 + 0.4, v1 - 0.4, lean, ML_HEAD.darkened(0.16))
	for k in 14:
		var v := lerpf(v0 + 0.4, v1 - 0.4, (k + 1) / 15.0)
		_ml_across(low + Vector2(0.03, 0.0), high + Vector2(0.03, 0.0), v - 0.05, v + 0.05, lean, ML_HEAD.darkened(0.28))
	_soffit(PackedVector2Array([_w(w0.x, v0), _w(e0.x, v0), _w(e0.x, v1), _w(w0.x, v1)]), g + ML_BAND_TOP, ML_SOFFIT)
	# A drain hole here and there along the mass, as on the south side.
	for u: float in [8.0, 12.6, 22.3, 27.8, 33.0]:
		for v: float in [v0, v1]:
			var s := 0.03 if v > 0.0 else -0.03
			_ml_side([Vector2(u, 61.1), Vector2(u + 0.35, 61.1), Vector2(u + 0.35, 61.45), Vector2(u, 61.45)], v + s, ML_DARK)
	_build_mlotek_roof(g, v0, v1)


## head_glass, slits, roof_loggia: what stands between the ledge and the mass. The glass is dark by
## day; at night each pane is a light of its own (MlotekLights.head_colour), the room's ceiling dimmer
## over it.
func _build_mlotek_band(g: float, v0: float, v1: float) -> void:
	var y0 := g + ML_BAND
	var y1 := g + ML_BAND_TOP
	var none := Color(0, 0, 0, 0)
	var glass_from := MlotekLights.HEAD_FROM
	_prism(_rect((glass_from + MlotekLights.HEAD_TO) * 0.5, ML_WID * 0.5, (MlotekLights.HEAD_TO - glass_from) * 0.5, ML_WID * 0.5 + 0.3),
			y0, y1, ML_DARK, none, M_STONE)
	_prism(_rect((5.5 + glass_from) * 0.5, ML_WID * 0.5, (glass_from - 5.5) * 0.5, ML_WID * 0.5 + 0.6), y0, y1, ML_HEAD, none, M_STONE)
	for p: Array in MlotekLights.head_panes():
		var face: MlotekLights.Face = p[0]
		var f := MlotekLights.front(face, MlotekLights.head_inset(face))
		kit_front(Vector2(f.x, f.y), Vector2(f.z, f.w))
		if face == MlotekLights.Face.SLIT_SOUTH or face == MlotekLights.Face.SLIT_NORTH:
			_kquad(p[1], p[2], g + p[3], g + p[4], 0.06, ML_GLASS, pack_pane(0, MlotekLights.slit_rank(p[5]), 0.3))
			continue
		_kquad(p[1], p[2], g + p[3], g + p[4], 0.03, ML_GLASS, pack_pane(0, 1.0, 0.7))
		if MlotekLights.dark:
			continue
		var tint := MlotekLights.head_colour(p[6])
		var mid := lerpf(p[3], p[4], 0.52)
		_kquad(p[1], p[2], g + p[3], g + mid, 0.06, tint, M_NIGHT_LAMP)
		_kquad(p[1], p[2], g + mid, g + p[4], 0.06, tint.darkened(0.45), M_NIGHT_LAMP)
		# the ceiling's rafters, and a lamp under them in every other pane
		for k in 2:
			var u := lerpf(p[1], p[2], 0.3 + 0.38 * k)
			_kquad(u, u + 0.12, g + mid + 0.1, g + p[4], 0.09, tint.darkened(0.1), M_NIGHT_LAMP)
		if int(p[5]) % 2 == 0:
			var u := lerpf(p[1], p[2], 0.5)
			_kquad(u, u + 0.22, g + mid - 0.05, g + mid + 0.12, 0.09, Color("#cfc4ff"), M_NIGHT_LAMP)
	_ml_frame()
	# six small vents beside the slits
	for k in 6:
		for v: float in [v0, v1]:
			var s := 0.03 if v > 0.0 else -0.03
			_ml_side([Vector2(6.0 + k * 0.8, 59.4), Vector2(6.5 + k * 0.8, 59.4), Vector2(6.5 + k * 0.8, 59.8), Vector2(6.0 + k * 0.8, 59.8)], v + s, ML_DARK)
	# the roofed terrace of the west end: posts, a low blue-grey parapet, the sky between
	for v: float in [v0 + 0.3, v1 - 0.3]:
		for u: float in [0.4, 2.7]:
			_prism(_rect(u, v, 0.14, 0.14), y0, y1, ML_HEAD, none, M_STONE)
		_lbox(2.7, v, 2.8, 0.06, y0, y0 + 0.55, ML_HEAD.darkened(0.1), M_STONE, ML_VOID)
	_lbox(0.05, ML_WID * 0.5, 0.06, ML_WID * 0.5 + 0.3, y0, y0 + 0.55, ML_HEAD.darkened(0.1), M_STONE, ML_VOID)
	_ml_west_back(y0, y1)


## The dark back of the open west terrace and the stair core rising through it (3D view).
func _ml_west_back(y0: float, y1: float) -> void:
	var a := _w(5.47, -0.55)
	var b := _w(5.47, ML_WID + 0.55)
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(-_a.x, 0.0, -_a.y), ML_VOID)
	_prism(_rect(2.0, 8.5, 1.6, 1.33), y0, y1, ML_PALE.darkened(0.2), Color(0, 0, 0, 0), M_STONE)


## roof_plant: the pale rim, the deck under it, the raised middle with its vents, the open well, the
## steel frames of both ends, masts.
func _build_mlotek_roof(g: float, v0: float, v1: float) -> void:
	var low := Vector2(0.0, -0.35)
	var line: Array[Vector2] = [ML_ROOF_W, ML_ROOF_LOW, ML_ROOF_E]
	for i in 2:
		var p := line[i]
		var q := line[i + 1]
		var up := Vector2(p.y - q.y, q.x - p.x)
		_ml_across(p + low, q + low, v0 + 0.4, v1 - 0.4, up, ML_ROOF)
		_ml_across(p, q, v0, v0 + 0.4, up, ML_RIM)
		_ml_across(p, q, v1 - 0.4, v1, up, ML_RIM)
		for v: float in [v0 + 0.4, v1 - 0.4]:
			var a := _w(p.x, v)
			var b := _w(q.x, v)
			_quad(Vector3(a.x, g + p.y - 0.35, a.y), Vector3(b.x, g + q.y - 0.35, b.y), Vector3(b.x, g + q.y, b.y), Vector3(a.x, g + p.y, a.y),
					Vector3(_b.x, 0.0, _b.y) * (1.0 if v < 0.0 else -1.0), ML_RIM.darkened(0.1))
	_lbox(ML_ROOF_W.x + 0.24, ML_WID * 0.5, 0.2, ML_WID * 0.5 + 0.2, g + 62.0, g + 62.49, ML_RIM, M_STONE, ML_RIM)
	_lbox(ML_ROOF_E.x - 0.25, ML_WID * 0.5, 0.2, ML_WID * 0.5 + 0.2, g + 62.9, g + 63.37, ML_RIM, M_STONE, ML_RIM)
	_rimmed(_rect(16.55, 8.6, 10.95, 6.1), g + 62.95, ML_RIM, ML_ROOF.lightened(0.08))
	_prism(_rect(16.55, 8.6, 10.95, 6.1), g + 61.6, g + 62.95, ML_CONCRETE, Color(0, 0, 0, 0), M_STONE)
	_lbox(3.2, 8.6, 1.9, 1.4, g + 61.6, g + 62.2, ML_RIM, M_STONE, Color("#26282b"))
	for p: Vector3 in [Vector3(9.0, 6.0, 0.9), Vector3(13.0, 11.0, 0.6), Vector3(17.5, 6.5, 0.9), Vector3(21.5, 10.5, 0.6), Vector3(25.0, 5.5, 0.7)]:
		_lbox(p.x, p.y, 0.8, 0.6, g + 62.9, g + 63.0 + p.z, ML_CONCRETE, M_STONE, ML_DARK)
	for p: Vector2 in [Vector2(37.2, 1.4), Vector2(38.2, 15.8)]:
		_lbox(p.x, p.y, 0.9, 0.5, g + 62.5, g + 63.7, ML_WHITE, M_STONE, ML_RIM)
	for p: Vector2 in [Vector2(20.0, 8.4), Vector2(22.2, 8.8)]:
		_lbox(p.x, p.y, 0.05, 0.05, g + 62.9, g + 68.5, ML_DARK, M_STONE, ML_DARK)
	# one red lamp, on the taller mast: F's night photos show none on the roof's edges (the automatic ones stood at the mapped
	# outline's corners, one of them inside the head's front)
	var red: Array[Vector3] = []
	var mast := _w(20.0, 8.4)
	red.append(Vector3(mast.x, g + 68.7, mast.y))
	if not MlotekLights.dark:
		kit_aviation(red, 0.4)
	for end: Vector2 in [Vector2(39.3, 63.0), Vector2(0.6, 62.0)]:
		var p := _w(end.x, 0.3)
		var q := _w(end.x, ML_WID - 0.3)
		_beam(Vector3(p.x, g + end.y + 1.0, p.y), Vector3(q.x, g + end.y + 1.0, q.y), 0.14, ML_DARK)
		for k in 6:
			var at := p.lerp(q, k / 5.0)
			var foot := at - _a * (0.8 if end.x > 20.0 else -0.8)
			_beam(Vector3(foot.x, g + end.y - 0.1, foot.y), Vector3(at.x, g + end.y + 1.0, at.y), 0.09, ML_DARK)


## terrace, pergola, entrance, planting: everything at the foot up to the car park's steps.
func _build_mlotek_foot(g: float) -> void:
	var t := g + ML_TERRACE
	var u0 := ML_LEN
	var u1 := 44.7
	var v0 := -1.0
	var v1 := 20.2
	# The terrace: a red tile base, a white parapet, a black fence and the painted pickets on it.
	var base := PackedVector2Array([_w(u0, v0), _w(u1, v0), _w(u1, v1), _w(29.95, v1), _w(29.95, ML_WID), _w(u0, ML_WID)])
	_prism(base, g - 0.6, t, ML_TILE, Color("#6f6a62"), M_STONE, M_STONE)
	_lbox((u0 + u1) * 0.5, v0 + 0.1, (u1 - u0) * 0.5, 0.14, t - 1.0, t + 0.6, ML_WHITE, M_STONE, ML_WHITE)
	_lbox(u1 - 0.1, (v0 + v1) * 0.5 + 0.12, 0.14, (v1 - v0) * 0.5 - 0.12, t - 1.0, t + 0.6, ML_WHITE, M_STONE, ML_WHITE)
	_lbox(39.9, v1 - 0.1, 4.64, 0.14, t - 1.0, t + 0.6, ML_WHITE, M_STONE, ML_WHITE)
	kit_front(_wat(u1, v1), _wat(u1, v0))
	kit_railing(0.0, 4.4, t + 0.6, t + 1.9, ML_DARK, 0.55, 0.07)
	kit_railing(13.0, v1 - v0, t + 0.6, t + 1.9, ML_DARK, 0.55, 0.07)
	for k in 24:
		_kquad(4.5 + k * 0.35, 4.5 + k * 0.35 + 0.31, t + 0.65, t + 1.75, 0.08, ML_PICKETS[(k * 3) % 5])
	_ml_frame()
	kit_front(_wat(u1, v0), _wat(u0, v0))
	kit_railing(0.0, u1 - u0, t + 0.6, t + 1.9, ML_DARK, 0.55, 0.07)
	_ml_frame()
	# pergola: a deep concrete frame on posts, thin slats along the slab.
	var p0 := g + 5.5
	var p1 := g + 6.6
	_hang(_rect(43.0, 8.05, 0.15, 9.05), p0, p1, ML_CONCRETE, ML_CONCRETE.lightened(0.06), ML_SOFFIT)
	_hang(_rect(39.18, -0.85, 3.67, 0.15), p0, p1, ML_CONCRETE, ML_CONCRETE.lightened(0.06), ML_SOFFIT)
	for k in 17:
		_hang(_rect(39.2, 0.25 + k * 1.0, 3.65, 0.06), p0 + 0.45, p1 - 0.15, ML_CONCRETE.darkened(0.12), ML_CONCRETE, ML_SOFFIT)
	_hang(_rect(41.4, 8.0, 0.14, 8.7), p0 + 0.1, p0 + 0.45, ML_CONCRETE.darkened(0.08), ML_CONCRETE, ML_SOFFIT)
	for v: float in [0.6, 5.6, 10.6, 15.6]:
		_prism(_rect(41.4, v, 0.17, 0.17), t - 0.1, p0 + 0.1, ML_CONCRETE, Color(0, 0, 0, 0), M_STONE)
	# entrance: the solid canopy on two wall piers, lit doors behind, a rail and the steps.
	_hang(_rect(36.45, 18.7, 6.7, 1.5), p0, p1, ML_CONCRETE.lightened(0.05), ML_CONCRETE.lightened(0.08), ML_SOFFIT)
	for u: float in [30.13, 35.4]:
		_prism(_rect(u, 18.65, 0.16, 1.3), t - 0.1, p0, ML_PALE, Color(0, 0, 0, 0), M_STONE)
	var south := MlotekLights.front(MlotekLights.Face.SOUTH)
	kit_front(Vector2(south.x, south.y), Vector2(south.z, south.w))
	_kquad(30.3, 35.2, t, p0, 0.03, ML_PALE)
	_kquad(30.9, 34.6, t, t + 2.15, 0.055, ML_DARK)
	for k in 3:
		_kquad(31.0 + k * 1.2, 32.1 + k * 1.2, t + 0.08, t + 2.05, 0.08, ML_GLASS, pack_pane(0, 1.0 if MlotekLights.dark else 0.0, 0.7))
	_ml_frame()
	kit_front(_wat(29.95, v1), _wat(u0, v1))
	kit_railing(4.0, 5.25, t, t + 1.0, ML_DARK, 0.5, 0.06)
	_ml_frame()
	# the foot is the mapped path's end, a metre under the terrace
	kit_stair_flight(_wat(32.2, 22.35), _wat(32.2, v1), t - ML_STEPS, t, 3.4, 6, ML_CONCRETE.lightened(0.12),
			StairSide.NONE, StairSide.NONE, 0.95, Color(0, 0, 0, 0), g - 0.6)
	# café: the ground floor's glass front under the first balcony, warm in the evening.
	var east := MlotekLights.front(MlotekLights.Face.EAST, ML_LEN - MlotekLights.EAST_BACK)
	kit_front(Vector2(east.x, east.y), Vector2(east.z, east.w))
	for k in 7:
		var u := 0.5 + k * 2.32
		_kquad(u - 0.08, u + 2.2, t + 0.05, t + 1.95, 0.03, ML_DARK)
		_kquad(u, u + 2.12, t + 0.15, t + 1.87, 0.06, ML_GLASS, pack_pane(0, 1.0 if MlotekLights.dark else 0.1 + 0.08 * (k % 3), 0.69))
	_ml_frame()
	# lights: warm bulbs under the pergola's beam and the canopy
	var bulb := M_STONE if MlotekLights.dark else M_LAMP
	for p: Vector2 in [Vector2(41.4, 3.1), Vector2(41.4, 8.1), Vector2(41.4, 13.1), Vector2(32.2, 18.8)]:
		var top := p0 + (0.1 if p.x > 40.0 else 0.0)
		_lbox(p.x, p.y, 0.13, 0.13, top - 0.24, top + 0.02, Color("#ffdf9e"), bulb, Color("#ffdf9e"))
	_build_mlotek_planting(t)
	_collide(PackedVector2Array([_w(u0, v0), _w(u1, v0), _w(u1, v1), _w(29.95, v1), _w(29.95, ML_WID)]), false)


## A plan point of the building's frame, for starting a front (kit_front moves the frame).
func _wat(u: float, v: float) -> Vector2:
	return ML_O + ML_A * u + Vector2(-ML_A.y, ML_A.x) * v


## planting: the hedges of the two front beds, the yew on the terrace corner, the concrete lawn
## planters and the globe lamps along the brick path. The beds and planters stop the car (check_colliders T).
func _build_mlotek_planting(t: float) -> void:
	for h: Vector4 in [Vector4(5.7, 10.8, 18.7, 0.9), Vector4(0.6, 4.9, 19.0, 0.6), Vector4(15.8, 21.4, 18.8, 0.7), Vector4(22.0, 28.3, 18.9, 1.0)]:
		var c := _w((h.x + h.y) * 0.5, h.z)
		var y: float = map.terrain_height(c.x, c.y)
		_frustum(_rect((h.x + h.y) * 0.5, h.z, (h.y - h.x) * 0.5, 0.55), y - 0.5, _rect((h.x + h.y) * 0.5, h.z, (h.y - h.x) * 0.5 - 0.15, 0.4), y + h.w,
				ML_HEDGE, ML_HEDGE.lightened(0.1))
		_collide_span(_rect((h.x + h.y) * 0.5, h.z, (h.y - h.x) * 0.5, 0.55), y - 0.5, y + maxf(h.w, 1.2))
	var yew := _w(43.2, 18.6)
	_frustum(_circle(yew, 0.5, 6), t - 0.1, _circle(yew, 1.35, 6), t + 1.5, ML_YEW)
	_pyramid(_circle(yew, 1.35, 6), t + 1.5, t + 5.0, ML_YEW.lightened(0.06))
	for p: Vector2 in [Vector2(47.9, -2.2), Vector2(47.6, 3.0)]:
		var c := _w(p.x, p.y)
		var y: float = map.terrain_height(c.x, c.y)
		_lbox(p.x, p.y, 1.9, 2.1, y - 0.6, y + 0.4, ML_CONCRETE.darkened(0.15), M_STONE, Color("#62773f"))
		_collide_span(_rect(p.x, p.y, 1.9, 2.1), y - 0.6, y + 1.2)
	for v: float in [-9.0, 4.0, 17.0]:
		var c := _w(51.7, v)
		var y: float = map.terrain_height(c.x, c.y)
		_prism(_rect(51.7, v, 0.06, 0.06), y - 0.3, y + 3.7, ML_DARK, Color(0, 0, 0, 0), M_STONE)
		_mode = M_STONE if MlotekLights.dark else M_LAMP
		var glow := Color("#ffe2ae")
		_frustum(_circle(c, 0.12, 6), y + 3.7, _circle(c, 0.27, 6), y + 3.95, glow)
		_frustum(_circle(c, 0.27, 6), y + 3.95, _circle(c, 0.12, 6), y + 4.2, glow, glow)
		_mode = M_STONE
		if not MlotekLights.dark:
			kit_paving_spill(49.4, 54.0, v - 2.6, v + 2.6, Color("#ffcf8a"))
