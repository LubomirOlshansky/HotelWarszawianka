extends "res://scripts/landmarks/shared.gd"
## The south side of Aleje Jerozolimskie from the LIM tower to Poznańska (2026-12-25): numbers 63
## and 61 round their glass court, 59 under its billboard, the red 57, the yellow 55, 53, 49 and the
## domed 47, each on its own plot. Shapes from Google's 3D view, fronts from street photos of May
## 2026 (docs/landmarks/specs/jerozolimskie_*.md). Number 51 is `hoserow`.
##
## Everything stands in the avenue's own frame: `s` metres east along it from Kemal's corner, `t`
## metres south of its middle line. A front's local u runs west from the house's east end, v out to
## the street. Heights are metres over the ground under the house.

const JZ_O := Vector2(-1647.0, 753.0)
const JZ_S := Vector2(0.9423, -0.3348)
const JZ_T := Vector2(0.3348, 0.9423)

## Site key, a point (s, t) inside each mapped outline, the photo fronts the model replaces, and the
## middles of measured houses that span several outlines.
const JZ_HOUSES := [
	["jerozolimskie_83", [Vector2(80.0, 46.0), Vector2(80.0, 69.0)], [], []],
	["jerozolimskie_61", [Vector2(420.0, 40.0), Vector2(444.0, 40.0)], [], []],
	["jerozolimskie_59", [Vector2(470.0, 22.0)], [], []],
	["jerozolimskie57", [Vector2(505.0, 22.0)], ["lod4984"], []],
	["jerozolimskie_55", [Vector2(540.0, 22.0)], ["lod5161"], []],
	["jerozolimskie_53", [Vector2(582.0, 26.0), Vector2(604.0, 40.0)], ["lod5198"], [Vector2(592.2, 32.8)]],
	["jerozolimskie_49", [Vector2(641.0, 40.0)], [], []],
	["jerozolimskie_47", [Vector2(674.0, 22.0), Vector2(695.0, 40.0), Vector2(666.0, 40.0), Vector2(680.0, 48.0)],
			["b8403", "b8404"], [Vector2(682.1, 34.8)]],
]

const JZ_WHITE := Color("#e7e4dc")
const JZ_TRIM := Color("#f2efe8")
const JZ_YARD := Color("#cfc8ba")
const JZ_GLASS := Color("#46535d")
const JZ_SASH := Color("#f0eee8")
const JZ_ZINC := Color("#98a2ac")
const JZ_FELT := Color("#54565a")
const JZ_FLUE := Color("#b5afa4")
const JZ_IRON := Color("#3a3c3e")


func _find_jerozolimskie() -> void:
	for row: Array in JZ_HOUSES:
		var at: Array = []
		for p: Vector2 in row[1]:
			at.append(_jz(p.x, p.y))
		if not _mh_find(row[0], at, []):
			continue
		# A house in several mapped parts: the measured house under it goes by the middle of its own
		# box, which falls in the yard between them.
		for p: Vector2 in row[3]:
			sites[-1]["zone"].append(_square(_jz(p.x, p.y), 1.2))
		sites[-1]["box"] = sites[-1]["box"].grow(2.0)
		if not row[2].is_empty():
			sites[-1]["replaces_photo_fronts"] = row[2]
		# Party walls: a tap reads the mapped outlines, not the triangles that reach over the next house.
		var picks: Array[PackedVector2Array] = []
		for ring: PackedVector2Array in sites[-1]["zone"]:
			if ring.size() > 4 or ring[0].distance_to(ring[2]) > 6.0:
				picks.append(ring)
		sites[-1]["pick_rings"] = picks


# --- the avenue's frame ---------------------------------------------------------------------------

func _jz(s: float, t: float) -> Vector2:
	return JZ_O + JZ_S * s + JZ_T * t


func _jz_box(s0: float, s1: float, t0: float, t1: float) -> PackedVector2Array:
	return PackedVector2Array([_jz(s0, t0), _jz(s1, t0), _jz(s1, t1), _jz(s0, t1)])


## The kit's front on the avenue from s1 west to s0 at t. Returns its width.
func _jz_street(s0: float, s1: float, t: float) -> float:
	var width := kit_front(_jz(s1, t), _jz(s0, t))
	kit_night("flats_warm")
	kit_flat(6.0)
	return width


## The kit's front on a wall facing east (`side` 1) or west (-1) at s, from t0 to t1.
func _jz_flank(s: float, t0: float, t1: float, side: int) -> float:
	var width := kit_front(_jz(s, t1), _jz(s, t0)) if side > 0 else kit_front(_jz(s, t0), _jz(s, t1))
	kit_night("flats_warm")
	kit_flat(6.0)
	return width


## Plain yard windows on the current front, about 3.2 m apart.
func _jz_yard(width: float, sills: Array, glass := JZ_GLASS) -> void:
	var rows: Array = []
	for y: float in sills:
		rows.append(_g + y)
	var cols := _spread(0.6, width - 0.6, maxi(1, floori(width / 3.2)))
	kit_panes(cols, rows, 1.35, 1.75, JZ_TRIM, 0.03, false)
	kit_panes(cols, rows, 1.05, 1.5, glass, 0.06)


## The south wall of a range at t, looking into the yard.
func _jz_south(s0: float, s1: float, t: float, sills: Array) -> void:
	kit_front(_jz(s0, t), _jz(s1, t))
	kit_night("flats_warm")
	_jz_yard(s1 - s0, sills)


## A two-pitch sheet roof over a range along the avenue: eaves `y0` in front and `y2` behind, the
## ridge at `tr`, `yr` high, closed at both ends in `wall`.
func _jz_pitch(s0: float, s1: float, t0: float, tr: float, t1: float, y0: float, yr: float, y2: float,
		col: Color, wall: Color, step := 60.0) -> void:
	_mh_slope(_jz(s0, t0), _jz(s1, t0), _jz(s1, tr), _jz(s0, tr), y0, y0, yr, yr, col, step)
	_mh_slope(_jz(s0, t1), _jz(s1, t1), _jz(s1, tr), _jz(s0, tr), y2, y2, yr, yr, col.lightened(0.05), step)
	for end: float in [s0, s1]:
		_jz_tri(_jz(end, t0), y0, _jz(end, t1), y2, _jz(end, tr), yr, JZ_S * (1.0 if end == s1 else -1.0), wall)


## The same over a range that runs away from the avenue, its ridge at `sr`.
func _jz_pitch_deep(s0: float, sr: float, s1: float, t0: float, t1: float, y0: float, yr: float, y1: float,
		col: Color, wall: Color, step := 60.0) -> void:
	_mh_slope(_jz(s0, t0), _jz(s0, t1), _jz(sr, t1), _jz(sr, t0), y0, y0, yr, yr, col, step)
	_mh_slope(_jz(s1, t0), _jz(s1, t1), _jz(sr, t1), _jz(sr, t0), y1, y1, yr, yr, col.lightened(0.05), step)
	for end: float in [t0, t1]:
		_jz_tri(_jz(s0, end), y0, _jz(s1, end), y1, _jz(sr, end), yr, JZ_T * (1.0 if end == t1 else -1.0), wall)


func _jz_tri(a: Vector2, ya: float, b: Vector2, yb: float, c: Vector2, yc: float, out: Vector2, col: Color) -> void:
	var flat := Vector2(-1, -1)
	_mode = M_STONE
	_tri(Vector3(a.x, _g + ya, a.y), Vector3(b.x, _g + yb, b.y), Vector3(c.x, _g + yc, c.y), Vector3(out.x, 0.0, out.y),
			col, flat, flat, flat, -1.0)


## Flues, hatches and plant on a roof: [s, t, half along the avenue, half across, foot, top].
func _jz_boxes(rows: Array, col := JZ_FLUE, top := Color("#74777a")) -> void:
	for r: Array in rows:
		_mh_box(_jz(r[0], r[1]), JZ_S, Vector2(r[2], r[3]), r[4], r[5], col, top)


## A bay on the current front with bevelled cheeks, its windows `hw` wide on the sill heights.
func _jz_bay(u: float, y0: float, y1: float, half: float, depth: float, wall: Color, sills: Array, h: float, hw: float,
		bars := Bars.THIRDS) -> void:
	var plan := PackedVector2Array([_w(u - half, 0.0), _w(u - half * 0.62, depth), _w(u + half * 0.62, depth), _w(u + half, 0.0)])
	_prism(plan, _g + y0, _g + y1, wall, wall.darkened(0.12), M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(plan, _g + y0, wall.darkened(0.3))
	for cheek: Array in [[plan[0], plan[1]], [plan[2], plan[3]]]:
		var a: Vector2 = cheek[0]
		var b: Vector2 = cheek[1]
		var side := _out(plan, a, b)
		var q := (b - a) * 0.22
		for y: float in sills:
			_mode = _lit(u, _g + y)
			_wall(a + q + side * 0.05, b - q + side * 0.05, _g + y, _g + y + h, side, JZ_GLASS)
	_mode = M_STONE
	kit_face(depth)
	for y: float in sills:
		kit_casement(u, _g + y, h, hw, JZ_SASH, JZ_GLASS, bars, false)
	kit_face(0.0)


## Shop fronts at the street's foot: a dark opening with a pale frame.
func _jz_shops(cols: Array, hw: float, top: float, frame: Color) -> void:
	kit_face(0.05)  # clear of the stone's courses
	for u: float in cols:
		kit_display_window(u, _g + 0.35, _g + top, hw, frame, Color("#2f3a40"), true)
	kit_face(0.0)


## A shop lease across the existing stone courses, with its own door, display and lit fascia.
func _jz_shop_unit(u: float, hw: float, head: float, name: String, paint: Color, glass: Color,
		awning := Color.TRANSPARENT) -> void:
	kit_face(0.06)
	var p := _w(u, 0.15)
	var sill: float = map.terrain_height(p.x, p.y) + 0.12
	var lintel := _g + head
	kit_night("glass_lantern")
	kit_shopfront(u, sill, lintel, hw, paint.darkened(0.32), glass, paint)
	kit_face(0.10)
	kit_letters(name, u, lintel + 0.07, 0.56, Color("#fff4d9"), M_LAMP)
	kit_face(0.06)
	# Broad silhouettes in the display leave the separate full-height door clear.
	var mid := u - hw * 0.3
	_kquad(u - hw + 0.23, u + hw * 0.4 - 0.16, sill + 0.78, sill + 0.88, 0.14, paint)
	_kquad(mid - 0.42, mid + 0.55, sill + 0.88, sill + 1.33, 0.14, glass.lightened(0.33))
	if awning.a > 0.0:
		MeasuredGroundKit.on(self)._gf_awning(u - hw, u + hw, lintel, awning)
	kit_face(0.0)
	kit_night("flats_warm")


# --- numbers 63 and 61, round one glazed court ----------------------------------------------------

func _build_jerozolimskie_61(_site: Dictionary) -> void:
	var whole := PackedVector2Array([_jz(409.8, 15.6), _jz(453.4, 15.6), _jz(453.1, 50.0), _jz(409.8, 49.8)])
	_g = _ground_under(whole)
	var g := _g
	var front63 := _jz_box(409.8, 434.4, 15.5, 29.6)
	var front61 := _jz_box(434.4, 453.5, 15.6, 29.8)
	# The court with its two glass pyramids stands lower than the ranges round it.
	_prism(front63, g - 0.8, g + 4.6, Color("#d6d2c8"), MH_CLEAR, M_STONE)
	_prism(front63, g + 4.6, g + 20.0, JZ_WHITE, MH_CLEAR, M_STONE)
	_prism(front61, g - 0.8, g + 4.3, Color("#dcd8ce"), MH_CLEAR, M_STONE)
	_prism(front61, g + 4.3, g + 19.6, JZ_WHITE.lightened(0.02), MH_CLEAR, M_STONE)
	_prism(_jz_box(409.9, 453.2, 42.0, 49.8), g - 0.8, g + 20.4, JZ_YARD, JZ_FELT.lightened(0.12), M_STONE, M_STONE)
	_prism(_jz_box(409.9, 424.4, 29.4, 42.2), g - 0.8, g + 20.2, JZ_YARD, JZ_ZINC, M_STONE, M_STONE)
	_prism(_jz_box(447.2, 453.3, 29.4, 42.2), g - 0.8, g + 20.3, JZ_YARD, JZ_ZINC.darkened(0.08), M_STONE, M_STONE)
	_prism(_jz_box(424.2, 447.4, 29.5, 42.1), g + 10.0, g + 16.2, JZ_YARD, Color("#3c5a63"), M_STONE, M_STONE)
	_mode = M_STONE
	for s: float in [429.8, 441.6]:
		var base := _jz_box(s - 4.6, s + 4.6, 31.3, 40.7)
		_pyramid(base, g + 16.25, g + 19.4, Color("#477a7e"))
		_ring_slab(base, g + 16.2, g + 16.6, 0.35, Color("#b9c0c2"))
	_collide(whole)
	# Number 63: the zinc mansard with its row of boxes.
	var ring := _jz_box(409.9, 434.3, 15.7, 29.4)
	_frustum(ring, g + 20.5, _jz_box(411.6, 434.2, 18.2, 28.4), g + 24.2, Color("#5e646b"), Color("#7b8288"))
	for k in 6:
		_jz_boxes([[413.0 + 3.9 * k, 18.2, 1.25, 1.6, 21.2, 24.7]], Color("#4d5359"), Color("#8b9298"))
	# Number 61: an attic floor set back behind the cornice, then a pale blue sheet slope.
	_prism(_jz_box(434.6, 453.3, 16.7, 29.7), g + 19.6, g + 22.7, JZ_WHITE, MH_CLEAR, M_STONE)
	_jz_pitch(434.5, 453.4, 16.4, 22.6, 29.8, 22.7, 25.8, 22.4, Color("#8fa3b8"), JZ_WHITE)
	_jz_boxes([[447.4, 20.4, 0.7, 0.45, 23.6, 26.0], [440.2, 26.8, 1.6, 1.0, 23.0, 24.8], [449.6, 27.4, 0.5, 0.9, 23.0, 25.0],
			[421.0, 24.0, 1.5, 0.6, 24.0, 25.4], [429.0, 25.6, 1.9, 1.1, 24.0, 25.3]])
	for k in 5:  # coolers along the back
		_jz_boxes([[417.0 + 7.4 * k, 46.2, 2.2, 1.3, 20.3, 21.7]], Color("#a9adae"), Color("#606568"))
	# The avenue front of 63: nine windows a floor, gables and round heads, two long balconies.
	var width := _jz_street(409.8, 434.4, 15.5)
	kit_bands(0.0, width, g + 0.6, g + 4.5, 0.8, Color("#d6d2c8"))
	kit_ledge(0.0, width, g + 4.6, 0.3, JZ_TRIM, 0.16)
	var cols := _spread(0.7, width - 0.7, 9)
	for k in cols.size():
		var u: float = cols[k]
		kit_tenement_window(u, g + 5.3, 2.1, 0.55, JZ_SASH, JZ_TRIM, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 9.1, 2.2, 0.55, JZ_SASH, JZ_TRIM, Head.GABLE, JZ_GLASS, Bars.TEE, JZ_TRIM)
		kit_tenement_window(u, g + 13.0, 1.9, 0.55, JZ_SASH, JZ_TRIM, Head.ARCH, JZ_GLASS)
		kit_tenement_window(u, g + 16.6, 1.9, 0.55, JZ_SASH, JZ_TRIM, Head.LINTEL, JZ_GLASS)
	kit_balcony(cols[4], g + 13.0, 3.6, Balcony.IRON, JZ_IRON, JZ_TRIM, 0.9)
	kit_balcony(cols[4], g + 9.1, 1.9, Balcony.STONE, JZ_TRIM, JZ_TRIM, 0.9)
	kit_balcony(cols[1], g + 5.3, 2.0, Balcony.STONE, JZ_TRIM, JZ_TRIM, 0.8)
	kit_balcony(cols[7], g + 5.3, 2.0, Balcony.STONE, JZ_TRIM, JZ_TRIM, 0.8)
	_jz_shops([cols[0], cols[2], cols[4], cols[6], cols[8]], 1.35, 3.8, Color("#3b4247"))
	kit_cornice(0.4, width, g + 20.0, JZ_TRIM, 0.45, 0.85)
	# The avenue front of 61: seven bays in brown frames, stone balconies stepping up to the middle.
	width = _jz_street(434.4, 453.5, 15.6)
	var brown := Color("#8a6238")
	kit_bands(0.0, width, g + 0.6, g + 4.2, 0.8, Color("#dcd8ce"))
	kit_ledge(0.0, width, g + 4.3, 0.3, JZ_TRIM, 0.14)
	kit_ledge(0.0, width, g + 8.2, 0.22, JZ_TRIM, 0.12)
	cols = _spread(0.6, width - 0.6, 7)
	for k in cols.size():
		var u: float = cols[k]
		kit_casement(u, g + 5.0, 2.1, 0.6, brown, JZ_GLASS, Bars.TEE, true, JZ_TRIM)
		kit_tenement_window(u, g + 8.9, 2.2, 0.6, brown, JZ_TRIM, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 12.6, 1.8, 0.55, brown, JZ_TRIM, Head.ARCH, JZ_GLASS)
		kit_casement(u, g + 16.4, 1.9, 0.55, brown, JZ_GLASS, Bars.TEE, true, JZ_TRIM)
	kit_balcony(cols[3], g + 16.4, 2.0, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	kit_balcony(cols[3], g + 12.6, 1.2, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	kit_balcony(cols[1], g + 8.9, 1.5, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	kit_balcony(cols[5], g + 8.9, 1.5, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	kit_face(0.05)
	kit_gateway(cols[3], g + 0.1, 2.5, 1.1, JZ_TRIM)
	kit_face(0.0)
	_jz_shops([cols[0], cols[1], cols[2], cols[4], cols[5], cols[6]], 1.0, 3.6, Color("#4c4339"))
	kit_cornice(0.0, width - 0.5, g + 19.6, JZ_TRIM, 0.4, 0.9)
	kit_face(-1.1)
	kit_casements(cols, [g + 20.6], 1.6, 0.55, brown, JZ_GLASS, Bars.MULLION)
	kit_face(0.0)
	# The side towards the LIM tower and the backs.
	width = _jz_flank(409.8, 15.5, 49.8, -1)
	_jz_yard(width, [1.6, 5.4, 9.2, 13.0, 16.6])
	_jz_south(410.0, 453.0, 49.8, [5.4, 9.2, 13.0, 16.6])


# --- number 83: the grey house set back from the avenue, and the billboard on its neighbour --------

func _build_jerozolimskie_83(_site: Dictionary) -> void:
	var grey := Color("#a9a398")
	var dark := Color("#8d877d")
	var house := _jz_box(62.8, 95.2, 39.7, 52.6)
	_g = _ground_under(house)
	var g := _g
	_prism(house, g - 0.8, g + 16.6, grey, MH_CLEAR, M_STONE)
	_jz_pitch(62.8, 95.2, 39.7, 46.0, 52.6, 16.6, 18.6, 16.6, Color("#4b4e50"), dark, 4.0)
	_collide(house)
	# The row of tall flues that gives this roof its outline.
	var flues: Array = []
	for k in 8:
		flues.append([65.2 + 3.9 * k, 45.2 if k % 2 == 0 else 47.4, 0.5, 0.95, 17.4, 20.2])
	_jz_boxes(flues, grey.lightened(0.14))
	var width := _jz_street(62.8, 95.2, 39.7)
	_kquad(0.0, width, g - 0.4, g + 1.4, 0.03, dark)
	var rows := [g + 2.4, g + 5.7, g + 9.0, g + 12.3]
	kit_panes(PackedFloat32Array([2.0, 4.9, 11.6, 14.8, 18.0, 24.7, 27.6, 30.5]), rows, 1.9, 1.6, JZ_GLASS, 0.06)
	# Two stair bays glazed from the door to the eaves.
	for u: float in [8.2, 21.4]:
		_kbox(u - 1.7, u - 1.3, 0.0, 0.3, g, g + 16.4, dark)
		_kbox(u + 1.3, u + 1.7, 0.0, 0.3, g, g + 16.4, dark)
		_kquad(u - 1.3, u + 1.3, g + 3.0, g + 15.6, 0.1, JZ_GLASS)
		for k in 7:
			_kbox(u - 1.3, u + 1.3, 0.1, 0.18, g + 3.0 + 1.95 * k, g + 3.12 + 1.95 * k, dark)
	kit_cornice(0.0, width, g + 16.3, dark, 0.3, 0.5)
	_jz_south(62.8, 95.2, 52.6, [2.4, 5.7, 9.0, 12.3])
	# The house behind it, on Nowogrodzka: plain pale plaster, six floors.
	var back := _jz_box(63.0, 96.2, 64.4, 73.6)
	var gb := _ground_under(back)
	var pale := Color("#d3cbbb")
	_prism(back, gb - 0.8, gb + 19.4, pale, MH_CLEAR, M_STONE)
	_g = gb
	_jz_pitch(63.0, 96.2, 64.4, 69.0, 73.6, 19.4, 21.2, 19.4, Color("#56585a"), pale.darkened(0.08), 4.0)
	_collide(back)
	_jz_boxes([[67.0, 68.0, 0.5, 0.9, 20.0, 22.6], [75.4, 70.0, 0.5, 0.9, 20.0, 22.6], [84.0, 68.0, 0.5, 0.9, 20.0, 22.6], [92.4, 70.0, 0.5, 0.9, 20.0, 22.6]])
	_jz_south(63.0, 96.2, 73.6, [4.4, 7.4, 10.4, 13.4, 16.2])
	width = _jz_street(63.0, 96.2, 64.4)
	_jz_yard(width, [1.6, 4.6, 7.6, 10.6, 13.6, 16.4])
	_g = g
	# The giant billboard over the whole blind gable of No. 85, with a second one on the roof edge.
	width = _jz_flank(62.75, 14.2, 38.6, 1)
	var night := Color("#1b1524")
	var plum := Color("#5b2458")
	_kbox(0.0, width, 0.0, 0.35, g + 3.4, g + 19.6, Color("#c9cbcc"))
	_kquad(0.15, width - 0.15, g + 3.55, g + 19.45, 0.38, night)
	_kquad(width * 0.62, width - 0.15, g + 3.55, g + 19.45, 0.41, plum)
	kit_face(0.45)
	kit_letters("PIEROGI", width * 0.32, g + 13.6, 2.6, Color("#f3e9d8"))
	kit_letters("NA ZAWSZE", width * 0.32, g + 10.6, 1.9, Color("#f3e9d8"))
	kit_letters("LOVE IS BOILED", width * 0.32, g + 7.6, 1.2, Color("#d78fb0"))
	kit_letters("P", width * 0.81, g + 7.6, 8.0, Color("#d8323a"))
	kit_face(0.0)
	_kbox(width * 0.12, width * 0.86, -0.3, 0.1, g + 21.2, g + 26.4, Color("#c9cbcc"))
	_kquad(width * 0.12 + 0.15, width * 0.86 - 0.15, g + 21.35, g + 26.25, 0.13, plum)
	kit_face(0.2)
	kit_letters("SERIAL O FARSZU", width * 0.49, g + 23.0, 1.5, Color("#f3e9d8"))
	kit_face(0.0)
	for k in 5:
		var u := width * (0.16 + 0.165 * k)
		_kbox(u - 0.09, u + 0.09, -0.25, -0.07, g + 18.6, g + 21.3, Color("#8d9194"))


# --- number 59: plain, white, four floors under a billboard as long as the house -----------------

func _build_jerozolimskie_59(_site: Dictionary) -> void:
	var front := _jz_box(453.6, 488.3, 15.6, 28.2)
	_g = _ground_under(front)
	var g := _g
	_prism(front, g - 0.8, g + 14.6, Color("#eceae5"), MH_CLEAR, M_STONE)
	_prism(_jz_box(453.6, 457.4, 28.0, 33.8), g - 0.8, g + 13.6, JZ_YARD, JZ_FELT, M_STONE, M_STONE)
	_prism(_jz_box(484.0, 488.2, 28.0, 33.9), g - 0.8, g + 13.6, JZ_YARD, JZ_FELT, M_STONE, M_STONE)
	_jz_pitch(453.7, 488.2, 15.8, 21.8, 28.4, 14.74, 16.9, 14.4, JZ_FELT, Color("#d8d4cb"), 5.0)
	_collide(front)
	_jz_boxes([[459.0, 22.4, 0.9, 0.5, 15.6, 18.0], [463.6, 24.6, 0.5, 0.5, 15.6, 17.4], [468.4, 22.8, 1.3, 0.5, 15.6, 18.1],
			[473.6, 24.4, 0.6, 0.5, 15.6, 17.5], [478.2, 22.6, 1.1, 0.5, 15.6, 18.0], [483.6, 24.4, 0.8, 0.5, 15.6, 17.6]])
	var width := _jz_street(453.6, 488.3, 15.6)
	_kquad(0.0, width, g - 0.4, g + 3.7, 0.03, Color("#dcdad4"))
	kit_ledge(0.0, width, g + 3.7, 0.25, JZ_TRIM, 0.12)
	kit_ledge(0.0, width, g + 7.0, 0.18, JZ_TRIM, 0.1)
	var cols := _spread(0.7, width - 0.7, 11)
	kit_casements(cols, [g + 4.7], 1.6, 0.55, JZ_SASH, JZ_GLASS, Bars.MULLION)
	kit_casements(cols, [g + 7.9, g + 11.3], 1.8, 0.55, JZ_SASH, JZ_GLASS, Bars.MULLION, true, Color("#cfccc4"))
	kit_face(0.05)
	kit_gateway(cols[5], g + 0.1, 2.3, 1.1, JZ_TRIM)
	kit_face(0.0)
	kit_balcony(cols[5], g + 4.6, 1.6, Balcony.IRON, JZ_IRON, JZ_TRIM, 0.8)
	_jz_shops([cols[0], cols[1], cols[2], cols[3], cols[7], cols[8], cols[9], cols[10]], 1.1, 3.2, Color("#30403a"))
	kit_cornice(0.6, width - 0.6, g + 14.45, JZ_TRIM, 0.3, 0.6)
	# The billboard: 34 by 8.6 m on a steel frame, propped from the roof behind.
	var night := Color("#1d2c4d")
	_kbox(0.5, width - 0.5, -0.85, -0.45, g + 15.0, g + 23.6, Color("#c9cbcc"))
	_kquad(0.65, width - 0.65, g + 15.15, g + 23.45, -0.42, night)
	kit_face(-0.39)  # letters stand 4 cm out of the face
	_kquad(0.65, width * 0.36, g + 15.15, g + 23.45, -0.39, Color("#d8407c"))
	_kquad(width * 0.36, width * 0.39, g + 15.15, g + 23.45, -0.39, Color("#f3c64b"))
	kit_letters("87,3", width * 0.19, g + 17.4, 4.0, Color("#fff4dc"))
	kit_letters("KEBAB FM", width * 0.69, g + 18.6, 3.0, Color("#f3c64b"))
	kit_letters("NOCĄ GRAMY OSTRO", width * 0.69, g + 16.3, 1.3, Color("#fff4dc"))
	kit_face(0.0)
	for k in 7:
		var u := 2.4 + (width - 4.8) * k / 6.0
		var foot := _w(u, -5.2)
		var head := _w(u, -0.9)
		_beam(Vector3(foot.x, g + 16.4, foot.y), Vector3(head.x, g + 22.6, head.y), 0.16, Color("#8d9194"))
	_jz_south(457.6, 483.8, 28.2, [1.4, 4.7, 7.9, 11.1])


# --- number 57: the red one, rebuilt in 2026 ------------------------------------------------------

func _build_jerozolimskie57(_site: Dictionary) -> void:
	var red := Color("#9c4740")
	var deep := Color("#8d3b34")
	var plaster := Color("#e6e1df")
	var tile := Color("#9c543f")
	var front := _jz_box(488.5, 521.6, 15.7, 27.8)
	_g = _ground_under(front)
	var g := _g
	var none := MH_CLEAR
	_prism(front, g - 0.8, g + 6.9, red, none, M_STONE)
	_prism(front, g + 6.9, g + 17.6, plaster, none, M_STONE)
	_prism(front, g + 17.6, g + 21.6, plaster, none, M_STONE)
	# The two yard wings and the stair block between the courts, dark sheet over pale plaster.
	_prism(_jz_box(488.2, 495.0, 27.6, 43.0), g - 0.8, g + 20.4, plaster.darkened(0.05), JZ_FELT, M_STONE, M_STONE)
	_prism(_jz_box(508.2, 519.0, 27.6, 43.1), g - 0.8, g + 20.0, plaster.darkened(0.05), JZ_FELT.lightened(0.05), M_STONE, M_STONE)
	_collide(front)
	_collide(_jz_box(488.2, 495.0, 27.8, 43.0))
	_collide(_jz_box(508.2, 519.0, 27.8, 43.1))
	_jz_pitch(488.5, 521.6, 15.8, 22.4, 28.0, 21.7, 27.4, 22.6, tile, plaster, 3.0)
	_jz_boxes([[499.0, 23.0, 1.1, 0.5, 26.0, 28.8], [512.4, 23.2, 1.2, 0.5, 26.0, 28.8], [517.0, 34.0, 1.4, 1.0, 20.0, 21.8],
			[511.6, 38.4, 1.9, 1.4, 20.0, 21.4], [491.4, 34.0, 0.6, 1.2, 20.3, 22.0]])
	var width := _jz_street(488.5, 521.6, 15.7)
	# Local u: the east bay 3.0-8.4, the recessed middle to 23.6, the west bay 23.6-29.2.
	var bays := [5.7, 26.4]
	for b in 2:
		var c: float = bays[b]
		var out := 1.0
		_kbox(c - 2.8, c + 2.8, 0.0, out, g + 3.6, g + 6.9, red)
		_kbox(c - 2.8, c + 2.8, 0.0, out, g + 6.9, g + 17.6, plaster)
		_kbox(c - 2.8, c + 2.8, 0.0, out, g + 17.6, g + 21.9, deep)
		_kbox(c - 2.95, c + 2.95, 0.0, out + 0.4, g + 21.8, g + 22.1, red)
		kit_face(out)
		for y: float in [4.1, 7.9, 11.6, 15.2, 18.6]:
			var frame := JZ_SASH
			kit_casement(c, g + y, 2.0, 0.75, frame, JZ_GLASS, Bars.TEE, false)
			for side: float in [-1.75, 1.75]:
				kit_casement(c + side, g + y, 2.0, 0.36, frame, JZ_GLASS, Bars.NONE, false)
			if y > 7.0 and y < 18.0:
				for part: Array in [[-1.75, 0.5], [0.0, 0.9], [1.75, 0.5]]:
					kit_ledge(c + part[0] - part[1], c + part[0] + part[1], g + y + 2.12, 0.22, red, 0.12)
					kit_ledge(c + part[0] - part[1], c + part[0] + part[1], g + y - 0.34, 0.2, red, 0.14)
		kit_face(0.0)
	# The gables over the bays: the west one wide and tall over the bay and the axis beside it, the east one low.
	for row: Array in [[28.0, 4.7, 6.6], [5.9, 3.2, 4.6]]:
		var c: float = row[0]
		kit_front(_jz(521.6 - c, 15.7), _jz(521.6 - c, 14.7))
		_gable(1.0, -6.4, 0.0, row[1], g + 22.0, row[2], plaster, tile, false)
		_jz_street(488.5, 521.6, 15.7)
		kit_face(1.03)
		for off: float in ([-1.6, 1.6] if row[1] > 4.0 else [0.0]):
			kit_casement(c + off, g + 23.0, 1.5, 0.8, red, JZ_GLASS, Bars.THIRDS)
		if row[1] > 4.0:
			_kquad(c - 0.9, c + 0.9, g + 25.8, g + 26.4, 1.06, red)
		_kquad(c - row[1] * 0.92, c + row[1] * 0.92, g + 22.05, g + 22.4, 1.06, red)
		kit_face(0.0)
	# The middle: red foot, pairs of windows, two red balconies, a long one and the loggia on top.
	var mid := [10.6, 14.0, 18.0, 21.4]
	for u: float in mid:
		for off: float in [-0.62, 0.62]:
			kit_casement(u + off, g + 4.1, 1.9, 0.45, JZ_SASH, JZ_GLASS, Bars.TEE)
			for y: float in [7.9, 11.6, 15.2]:
				kit_casement(u + off, g + y, 1.9, 0.45, JZ_SASH, JZ_GLASS, Bars.TEE)
				_kquad(u + off - 0.55, u + off + 0.55, g + y - 0.36, g + y - 0.14, 0.16, red)
	kit_balcony(16.0, g + 7.4, 7.3, Balcony.STONE, red, red, 1.0)
	kit_balcony(16.0, g + 11.2, 1.8, Balcony.STONE, red, red, 1.1)
	kit_balcony(16.0, g + 14.8, 1.8, Balcony.STONE, red, red, 1.1)
	_kquad(8.6, 23.4, g + 18.2, g + 21.5, 0.03, plaster.darkened(0.34))
	kit_panes(mid, [g + 18.4], 2.2, 2.4, JZ_GLASS, 0.06)
	kit_balcony(16.0, g + 18.2, 7.35, Balcony.STONE, red, red, 1.0)
	for k in 9:
		var u := 8.8 + 14.4 * k / 8.0
		_kbox(u - 0.16, u + 0.16, 0.78, 1.0, g + 19.1, g + 21.4, red)
	_kbox(8.5, 23.5, 0.0, 1.2, g + 21.4, g + 21.85, deep)
	# The plain strips at both ends.
	for u: float in [1.5, 31.2]:
		for y: float in [4.1, 7.9, 11.6, 15.2, 18.6]:
			kit_casement(u, g + y, 1.9, 0.6, JZ_SASH, JZ_GLASS, Bars.TEE, y < 7.0)
			if y > 7.0:
				kit_ledge(u - 0.8, u + 0.8, g + y + 2.02, 0.2, red, 0.1)
				kit_ledge(u - 0.8, u + 0.8, g + y - 0.34, 0.2, red, 0.12)
	kit_cornice(0.3, 2.9, g + 21.5, red, 0.3, 0.5)
	kit_cornice(29.4, width - 0.3, g + 21.5, red, 0.3, 0.5)
	# Dormers on the tile between the gables.
	for u: float in [11.6, 16.0, 20.4]:
		var at := _w(u, -2.6)
		_mh_box(at, JZ_S, Vector2(0.9, 1.3), 23.2, 25.7, Color("#5b6065"), Color("#9aa3aa"))
		_jz_street(488.5, 521.6, 15.7)
		kit_face(-1.3)
		kit_casement(u, g + 24.0, 1.3, 0.6, JZ_SASH, JZ_GLASS, Bars.MULLION, false)
		kit_face(0.0)
	# Reopened ground floor. The arched entry divides the bakery from the smaller shops.
	kit_face(0.05)
	kit_gateway(10.74, g + 0.13, 2.25, 1.14, plaster)
	kit_face(0.0)
	_jz_shop_unit(5.7, 3.55, 3.0, "OKRUSZEK", Color("#713629"), Color("#a58c6a"), Color("#e29b3d"))
	_jz_shop_unit(16.7, 3.35, 3.0, "DRUK", Color("#344d66"), Color("#829b9c"))
	_jz_shop_unit(26.4, 3.8, 3.0, "GUZIK", Color("#664453"), Color("#9c847b"))
	_jz_south(495.2, 508.0, 27.8, [1.6, 4.9, 8.2, 11.6, 15.0, 18.4])
	width = _jz_flank(495.0, 28.0, 43.0, 1)
	_jz_yard(width, [4.9, 8.2, 11.6, 15.0])
	width = _jz_flank(508.2, 28.0, 43.0, -1)
	_jz_yard(width, [4.9, 8.2, 11.6, 15.0])


# --- number 55: the yellow corner house with two roof pavilions -----------------------------------

func _build_jerozolimskie_55(_site: Dictionary) -> void:
	var yellow := Color("#d9ba7e")
	var stone := Color("#e9dfc4")
	var old := Color("#c9bda0")
	var front := _jz_box(521.9, 558.4, 16.0, 28.6)
	_g = _ground_under(front)
	var g := _g
	_prism(front, g - 0.8, g + 15.9, yellow, MH_CLEAR, M_STONE)
	_prism(_jz_box(544.0, 558.2, 28.4, 42.2), g - 0.8, g + 15.7, old, MH_CLEAR, M_STONE)
	_prism(_jz_box(521.7, 528.6, 28.4, 42.0), g - 0.8, g + 14.9, old, JZ_FELT, M_STONE, M_STONE)
	_collide(front)
	_collide(_jz_box(544.0, 558.2, 28.6, 42.2))
	_collide(_jz_box(521.7, 528.6, 28.6, 42.0))
	var dark := Color("#4c4d50")
	_jz_pitch(522.0, 558.3, 16.1, 22.4, 28.6, 16.2, 18.7, 16.0, dark, yellow, 5.0)
	_jz_pitch_deep(544.0, 551.0, 558.3, 26.0, 42.2, 15.8, 18.6, 15.8, dark.lightened(0.05), old, 5.0)
	# The pavilions over both ends, the east one with a lit sign on a grid.
	for row: Array in [[552.7, 558.45], [522.1, 527.9]]:
		var box := _jz_box(row[0], row[1], 15.95, 21.4)
		_prism(box, g + 15.9, g + 19.6, yellow, MH_CLEAR, M_STONE)
		_ring_slab(box, g + 19.6, g + 19.9, 0.35, stone.lightened(0.1))
		_mode = M_STONE
		_frustum(_ring_out(box, 0.3), g + 19.9, _ring_out(box, -2.2), g + 21.3, dark.lightened(0.1), dark.lightened(0.16))
		var wide := _jz_street(row[0], row[1], 15.95)
		for u: float in [0.3, wide - 0.3]:
			_kbox(u - 0.3, u + 0.3, 0.0, 0.12, g + 15.9, g + 19.6, stone)
		_jz_tri(_w(0.6, 0.4), 19.9, _w(wide - 0.6, 0.4), 19.9, _w(wide * 0.5, 0.4), 21.5, -JZ_T, stone.lightened(0.1))
		kit_tenement_window((row[1] - row[0]) * 0.5, g + 16.9, 1.5, 0.55, JZ_SASH, JZ_TRIM, Head.ARCH, JZ_GLASS)
		_jz_flank(row[1], 15.95, 21.4, 1)
		kit_tenement_window(2.7, g + 16.9, 1.5, 0.55, JZ_SASH, JZ_TRIM, Head.ARCH, JZ_GLASS)
	_jz_street(552.6, 558.6, 18.5)
	for k in 7:
		_kbox(k * 0.98, 0.06 + k * 0.98, -0.03, 0.03, g + 20.6, g + 24.8, JZ_IRON)
	for k in 4:
		_kbox(0.0, 5.94, -0.045, 0.045, g + 21.9 + k * 0.95, g + 21.96 + k * 0.95, JZ_IRON)
	kit_face(0.04)
	kit_letters("KÓŁKA", 3.0, g + 22.3, 1.4, Color("#e2574c"), M_LAMP, true)
	kit_face(0.0)
	_jz_boxes([[532.0, 23.4, 0.9, 0.5, 17.4, 19.8], [538.0, 23.2, 0.7, 0.5, 17.4, 19.6], [547.6, 23.6, 0.9, 0.5, 17.4, 19.8],
			[525.4, 33.6, 1.0, 0.6, 14.9, 17.6], [525.0, 39.0, 0.6, 0.6, 14.9, 16.6], [549.4, 33.0, 0.5, 0.9, 17.4, 19.7]])
	# The avenue front: coursed yellow, triangular heads on the main floor.
	var width := _jz_street(521.9, 558.4, 16.0)
	var cols: Array = [3.0]
	cols.append_array(_spread(5.9, width - 5.9, 9))
	cols.append(width - 3.0)
	_kquad(0.0, width, g - 0.4, g + 0.7, 0.03, Color("#a8674f"))
	kit_bands(0.0, width, g + 0.7, g + 4.0, 0.62, yellow)
	kit_ledge(0.0, width, g + 4.0, 0.3, stone, 0.2)
	kit_ledge(0.0, width, g + 8.0, 0.22, stone, 0.14)
	for u: float in cols:
		kit_tenement_window(u, g + 4.7, 2.2, 0.62, JZ_SASH, stone, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 8.6, 2.1, 0.6, JZ_SASH, stone, Head.GABLE, JZ_GLASS, Bars.TEE, stone)
		kit_tenement_window(u, g + 12.5, 1.7, 0.55, JZ_SASH, stone, Head.SEGMENTAL, JZ_GLASS)
	for u: float in [0.35, 5.7, width - 5.7, width - 0.35]:
		_kbox(u - 0.35, u + 0.35, 0.0, 0.1, g + 4.3, g + 15.4, yellow.lightened(0.14))
	kit_balcony((cols[4] + cols[6]) * 0.5, g + 4.6, 4.4, Balcony.IRON, JZ_IRON, stone, 1.0)
	kit_balcony(cols[2], g + 8.5, 1.3, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_balcony(cols[8], g + 8.5, 1.3, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_face(0.05)
	kit_gateway(cols[5], g + 0.1, 2.2, 1.25, stone)
	kit_face(0.0)
	_jz_shop_unit(6.7, 4.85, 3.12, "APTEKA ZYGZAK", Color("#236746"), Color("#95b2a5"), Color("#337c55"))
	_jz_shop_unit(width - 8.0, 5.1, 3.12, "ALIBI BANK", Color("#38395e"), Color("#9aa4af"))
	kit_cornice(0.0, width, g + 15.8, stone, 0.4, 0.8)
	# Pankiewicza: the first bays still yellow, then the unrestored part.
	width = _jz_flank(558.4, 16.0, 42.2, 1)
	_kquad(0.0, width - 6.4, g - 0.4, g + 4.0, 0.03, old.darkened(0.12))
	kit_ledge(0.0, width, g + 4.0, 0.3, stone, 0.15)
	cols = _spread(0.6, width - 0.6, 9)
	for k in cols.size():
		var u: float = cols[k]
		var trim := stone if k > 6 else old.lightened(0.12)
		kit_tenement_window(u, g + 4.7, 2.2, 0.6, JZ_SASH, trim, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 8.6, 2.1, 0.58, JZ_SASH, trim, Head.GABLE, JZ_GLASS, Bars.TEE, trim)
		kit_tenement_window(u, g + 12.5, 1.7, 0.55, JZ_SASH, trim, Head.LINTEL, JZ_GLASS)
	kit_casements([cols[0], cols[1], cols[2], cols[4], cols[5], cols[6], cols[7]], [g + 1.3], 1.8, 0.6, JZ_SASH, JZ_GLASS, Bars.TEE)
	kit_cornice(0.4, width, g + 15.7, stone.darkened(0.06), 0.4, 0.7)
	_jz_south(528.8, 543.8, 28.6, [1.4, 4.7, 8.6, 12.3])


# --- number 53: cream, six floors, a zinc belt under a dark red roof ------------------------------

func _build_jerozolimskie_53(_site: Dictionary) -> void:
	var cream := Color("#e5dfc8")
	var stone := Color("#f0ecdd")
	var foot := Color("#dfc083")
	var ring := PackedVector2Array([_jz(607.7, 16.5), _jz(607.7, 47.8), _jz(575.7, 47.8), _jz(575.7, 19.0),
			_jz(576.4, 17.3), _jz(578.1, 16.5)])
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.8, g + 4.0, foot, MH_CLEAR, M_STONE)
	_prism(ring, g + 4.0, g + 22.4, cream, MH_CLEAR, M_STONE)
	_collide(ring)
	kit_cornice_ring(kit_ccw(ring), g + 22.3, Color("#4c4442"), 0.45, 0.75)
	# Street sides: a pale zinc belt, then dark red sheet up to the white terrace round the court.
	var belt := PackedVector2Array([_jz(607.6, 21.0), _jz(607.6, 47.6), _jz(580.0, 47.6), _jz(580.0, 21.9), _jz(580.3, 21.3), _jz(580.9, 21.0)])
	var red := PackedVector2Array([_jz(603.8, 24.2), _jz(603.8, 44.6), _jz(584.4, 44.6), _jz(584.4, 24.8), _jz(584.5, 24.4), _jz(584.9, 24.2)])
	_mode = M_STONE
	_frustum(_ring_out(ring, 0.3), g + 22.75, belt, g + 24.6, Color("#a7b0b8"))
	_frustum(belt, g + 24.6, red, g + 26.4, Color("#74403c"), Color("#d4d5d2"))
	var court := _jz_box(590.2, 601.0, 33.4, 43.2)
	_prism(court, g + 26.4, g + 27.1, Color("#d9dad6"), Color("#2c3a3e"), M_STONE, M_STONE)
	for k in 5:
		_mh_box(_jz(591.8 + 1.9 * k, 38.3), JZ_T, Vector2(4.8, 0.07), 27.1, 27.2, Color("#c9ced0"))
	_mh_box(_jz(595.6, 38.3), JZ_S, Vector2(5.3, 0.07), 27.1, 27.24, Color("#c9ced0"))
	_jz_boxes([[602.4, 23.2, 1.0, 0.45, 25.0, 27.4], [595.0, 23.3, 1.2, 0.45, 25.0, 27.4], [588.4, 23.2, 1.0, 0.45, 25.0, 27.4],
			[598.6, 30.8, 1.7, 1.2, 26.4, 28.3], [590.8, 30.4, 1.4, 1.1, 26.4, 28.1]], stone.darkened(0.08))
	for t: float in [28.0, 33.0, 38.5, 43.0]:
		_jz_boxes([[583.4, t, 0.45, 1.0, 25.2, 27.5]], stone.darkened(0.08))
	# The avenue: ten windows a floor, the balconies in three columns, a stone one over the gate.
	var width := _jz_street(578.1, 607.7, 16.5)
	kit_bands(0.0, width, g + 0.6, g + 3.9, 0.6, foot)
	kit_ledge(0.0, width, g + 4.0, 0.3, stone, 0.2)
	kit_ledge(0.0, width, g + 7.9, 0.2, stone, 0.12)
	kit_ledge(0.0, width, g + 18.6, 0.5, stone.darkened(0.06), 0.06)
	var cols := _spread(0.6, width - 0.6, 10)
	_jz_53_floors(cols, cream, stone)
	for y: float in [8.5, 12.2, 15.9, 19.2]:
		kit_balcony((cols[4] + cols[5]) * 0.5, g + y, 1.9, Balcony.IRON, JZ_IRON, stone, 1.0)
	kit_balcony((cols[4] + cols[5]) * 0.5, g + 4.7, 2.3, Balcony.STONE, stone, stone, 1.0)
	kit_balcony(cols[2], g + 15.9, 1.1, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_balcony(cols[7], g + 15.9, 1.1, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_face(0.05)
	kit_gateway((cols[4] + cols[5]) * 0.5, g + 0.1, 2.0, 1.4, stone)
	kit_face(0.0)
	# The chain front covers u 2.5–9.6 on the east half. The new leases are west of the entry.
	_jz_shops([cols[0], cols[1], cols[2], cols[3]], 1.05, 3.4, Color("#2f4438"))
	_jz_shop_unit(20.6, 2.75, 3.1, "PARA", Color("#385967"), Color("#a59178"), Color("#397f85"))
	_jz_shop_unit(26.1, 2.35, 3.1, "OPTYK", Color("#6c4333"), Color("#99aaa5"))
	# The rounded corner, one window a floor behind bowed balconies.
	var a := ring[4]
	var out := _out(ring, ring[3], ring[5])
	width = kit_front_out(ring[3], ring[5], out)
	kit_night("flats_warm")
	kit_face((a - ring[3]).dot(out) + 0.02)
	for y: float in [4.7, 8.5, 12.2, 15.9, 19.1]:
		kit_casement(width * 0.5, g + y, 1.9, 0.55, JZ_SASH, JZ_GLASS, Bars.TEE, true, stone)
		kit_balcony(width * 0.5, g + y, 1.5, Balcony.IRON if y > 5.0 else Balcony.ROUND, JZ_IRON if y > 5.0 else stone, stone, 1.0)
	kit_face(0.0)
	# Pankiewicza.
	width = _jz_flank(575.7, 19.0, 47.8, -1)
	kit_bands(0.0, width, g + 0.6, g + 3.9, 0.6, foot)
	kit_ledge(0.0, width, g + 4.0, 0.3, stone, 0.2)
	kit_ledge(0.0, width, g + 7.9, 0.2, stone, 0.12)
	cols = _spread(0.6, width - 0.6, 10)
	_jz_53_floors(cols, cream, stone)
	kit_casements(cols, [g + 1.2], 1.9, 0.62, JZ_SASH, JZ_GLASS, Bars.TEE)
	for k: int in [1, 8]:
		for y: float in [8.5, 15.9]:
			kit_balcony(cols[k], g + y, 1.2, Balcony.IRON, JZ_IRON, stone, 0.9)
	_jz_south(576.0, 607.4, 47.8, [4.7, 8.5, 12.2, 15.9, 19.0])


func _jz_53_floors(cols: Array, cream: Color, stone: Color) -> void:
	kit_casements(cols, [_g + 4.7], 2.0, 0.6, JZ_SASH, JZ_GLASS, Bars.TEE, true, stone)
	for u: float in cols:
		kit_tenement_window(u, _g + 8.5, 2.0, 0.58, JZ_SASH, stone, Head.LINTEL, JZ_GLASS)
	kit_casements(cols, [_g + 12.2, _g + 15.9], 1.9, 0.56, JZ_SASH, JZ_GLASS, Bars.TEE, true, cream.darkened(0.12))
	for u: float in cols:
		kit_tenement_window(u, _g + 19.2, 1.4, 0.55, JZ_SASH, stone, Head.ARCH, JZ_GLASS)


# --- number 49: two round bays, a wide gable and a green copper roof ------------------------------

func _build_jerozolimskie_49(_site: Dictionary) -> void:
	var wall := Color("#d9d5cc")
	var trim := Color("#e8e4db")
	var copper := Color("#7fae9d")
	var deep := Color("#4d8278")
	var whole := _jz_box(637.9, 663.0, 17.2, 71.8)
	var front := _jz_box(637.9, 663.0, 17.2, 32.0)
	_g = _ground_under(front)
	var g := _g
	_prism(front, g - 0.8, g + 28.0, wall, MH_CLEAR, M_STONE)
	for part: Array in [[638.0, 645.2, 31.8, 46.2, 27.6], [656.8, 662.9, 31.8, 46.2, 27.6], [637.95, 662.95, 46.0, 61.8, 27.8],
			[638.0, 643.4, 61.6, 71.7, 27.5], [656.9, 662.9, 61.6, 71.7, 27.5]]:
		_prism(_jz_box(part[0], part[1], part[2], part[3]), g - 0.8, g + part[4], JZ_YARD.lightened(0.06), MH_CLEAR, M_STONE)
	_collide(whole)
	# Copper: steep to the avenue, nearly flat behind it, falling from the party walls to the courts.
	_mh_slope(_jz(637.8, 16.9), _jz(663.1, 16.9), _jz(663.1, 20.6), _jz(637.8, 20.6), 28.3, 28.3, 32.0, 32.0, deep, 60.0)
	_mh_slope(_jz(637.8, 32.3), _jz(663.1, 32.3), _jz(663.1, 20.6), _jz(637.8, 20.6), 28.6, 28.6, 32.0, 32.0, copper, 60.0)
	for end: float in [637.9, 663.0]:
		_jz_tri(_jz(end, 17.2), 28.0, _jz(end, 32.0), 28.0, _jz(end, 20.6), 32.0, JZ_S * (1.0 if end > 650.0 else -1.0), wall)
	_jz_pitch(637.9, 663.0, 45.7, 54.0, 62.1, 28.0, 31.2, 28.0, copper, wall, 60.0)
	for side: Array in [[645.5, 638.0, 31.5, 46.5], [656.5, 662.9, 31.5, 46.5], [643.7, 638.0, 61.5, 71.8], [656.6, 662.9, 61.5, 71.8]]:
		_mh_slope(_jz(side[0], side[2]), _jz(side[0], side[3]), _jz(side[1], side[3]), _jz(side[1], side[2]), 27.6, 27.6, 29.8, 29.8, copper.darkened(0.04), 60.0)
		var dir := JZ_S * signf(float(side[1]) - float(side[0]))
		_wall(_jz(side[1], side[2]) , _jz(side[1], side[3]), g + 27.5, g + 29.8, dir, wall)
	_jz_boxes([[646.0, 25.0, 1.3, 0.5, 29.8, 32.6], [655.0, 25.0, 1.3, 0.5, 29.8, 32.6], [650.6, 23.4, 1.7, 2.6, 30.0, 32.2],
			[641.0, 38.0, 0.5, 1.2, 28.0, 30.8], [660.0, 40.0, 0.5, 1.2, 28.0, 30.8], [645.0, 53.0, 0.9, 0.5, 30.0, 32.4],
			[656.0, 53.4, 0.9, 0.5, 30.0, 32.4]], trim.darkened(0.12), copper)
	# The gable over the avenue, three round-headed windows in it.
	kit_front(_jz(651.0, 17.2), _jz(651.0, 16.2))
	_gable(0.12, -6.5, 0.0, 8.2, g + 28.2, 5.3, wall, deep, false)
	var width := _jz_street(637.9, 663.0, 17.2)
	var middle := width - 13.1
	for off: float in [-1.1, 0.0, 1.1]:
		kit_round_window(_w(middle + off, 0.13), _a, _b, g + 29.2, g + 30.4 + (0.25 if off == 0.0 else 0.0), 0.36, trim, JZ_GLASS, 0.1)
	for side: float in [-1.0, 1.0]:  # the raking cornice
		var a := _w(middle + side * 8.1, 0.42 + side * 0.03)
		var b := _w(middle, 0.42 + side * 0.03)
		_beam(Vector3(a.x, g + 28.75, a.y), Vector3(b.x, g + 33.95, b.y), 0.4, trim)
	for u: float in [2.2, width - 2.2]:
		kit_dormer(_w(u, -1.4), _b, g + 29.9, deep.lightened(0.08), trim, JZ_GLASS)
		_jz_street(637.9, 663.0, 17.2)
	# The front: shops, wide mezzanine glass, then two bays between three columns of balconies.
	var single := [2.1, width * 0.5, width - 2.1]
	var bays := [7.3, width - 7.3]
	kit_ledge(0.0, width, g + 3.8, 0.3, trim, 0.18)
	kit_ledge(0.0, width, g + 7.7, 0.35, trim, 0.3)
	_jz_shops([2.1, 7.3, width - 2.1], 1.5, 3.4, Color("#37393b"))
	_jz_shops([width - 7.3], 2.0, 3.4, Color("#37393b"))
	kit_face(0.05)
	kit_gateway(width * 0.5, g + 0.1, 2.9, 1.2, trim, false)
	kit_face(0.0)
	for u: float in single:
		kit_casement(u, g + 4.6, 2.1, 1.1, JZ_SASH, JZ_GLASS, Bars.THIRDS)
		for y: float in [8.9, 13.2, 17.2, 21.2, 25.2]:
			kit_casement(u, g + y, 2.0, 0.85, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
			if y > 9.0:
				kit_balcony(u, g + y - 0.1, 1.25, Balcony.PARAPET if y < 14.0 else Balcony.IRON, trim if y < 14.0 else JZ_IRON, trim, 0.8)
	for u: float in bays:
		kit_casement(u, g + 4.6, 2.1, 2.0, JZ_SASH, JZ_GLASS, Bars.GRID)
		_jz_bay(u, 8.0, 23.8, 2.7, 1.25, wall.lightened(0.05), [8.9, 13.2, 17.2, 21.1], 2.0, 1.15)
		kit_balcony_run(u - 2.7, u + 2.7, g + 24.0, Rail.SOLID, trim, trim, 1.2)
		kit_casement(u, g + 25.2, 2.0, 1.9, JZ_SASH, JZ_GLASS, Bars.GRID)
	for u: float in [0.4, 4.0, 10.5, width - 10.5, width - 4.0, width - 0.4]:
		kit_pilaster(u, g + 8.1, g + 27.4, trim, 0.55, 0.16)
	kit_cornice(0.4, width - 0.4, g + 27.7, trim, 0.4, 0.7)
	for back: Array in [[638.0, 643.4, 71.7], [656.9, 662.9, 71.7], [643.6, 656.8, 61.8]]:
		_jz_south(back[0], back[1], back[2], [4.7, 8.5, 12.4, 16.3, 20.2, 24.0])
	_jz_south(645.4, 656.6, 32.0, [4.7, 8.5, 12.4, 16.3, 20.2, 24.0])
	width = _jz_flank(645.2, 32.0, 46.0, 1)
	_jz_yard(width, [8.5, 12.4, 16.3, 20.2, 24.0])
	width = _jz_flank(656.8, 32.0, 46.0, -1)
	_jz_yard(width, [8.5, 12.4, 16.3, 20.2, 24.0])


# --- number 47: the white corner house with the dome ----------------------------------------------

func _build_jerozolimskie_47(_site: Dictionary) -> void:
	var wall := Color("#e6e2d8")
	var trim := Color("#f3f0e8")
	var sheet := Color("#8d959d")
	var slate := Color("#566270")
	var front := PackedVector2Array([_jz(663.2, 17.5), _jz(699.0, 17.6), _jz(701.1, 19.7), _jz(701.1, 31.6), _jz(663.2, 31.6)])
	_g = _ground_under(front)
	var g := _g
	_prism(front, g - 0.8, g + 3.9, Color("#e0cfb4"), MH_CLEAR, M_STONE)
	_prism(front, g + 3.9, g + 24.5, wall, MH_CLEAR, M_STONE)
	for part: Array in [[687.2, 701.05, 31.4, 51.0, 24.45], [663.3, 670.6, 31.4, 47.6, 24.4], [663.4, 687.4, 44.2, 50.9, 24.3]]:
		_prism(_jz_box(part[0], part[1], part[2], part[3]), g - 0.8, g + part[4], wall if part[0] > 680.0 else JZ_YARD, MH_CLEAR, M_STONE)
	_collide(front)
	_collide(_jz_box(687.2, 701.05, 31.6, 51.0))
	_collide(_jz_box(663.3, 687.4, 31.8, 50.9))
	# Grey sheet on all four sides of the yard.
	_jz_pitch(663.2, 694.0, 17.3, 24.6, 31.9, 24.8, 28.4, 25.2, sheet, wall)
	_jz_pitch_deep(686.9, 694.0, 701.3, 24.6, 51.0, 24.8, 28.3, 24.8, sheet, wall)
	_mh_slope(_jz(694.0, 17.3), _jz(701.3, 17.3), _jz(694.0, 24.6), _jz(694.0, 24.6), 24.8, 24.8, 28.4, 28.4, sheet, 9.0)
	_mh_slope(_jz(701.3, 24.6), _jz(701.3, 17.3), _jz(694.0, 24.6), _jz(694.0, 24.6), 24.8, 24.8, 28.4, 28.4, sheet, 9.0)
	_mh_slope(_jz(670.9, 31.0), _jz(670.9, 47.6), _jz(663.3, 47.6), _jz(663.3, 31.0), 24.4, 24.4, 27.0, 27.0, sheet.darkened(0.05), 60.0)
	_jz_pitch(663.4, 687.6, 43.9, 47.6, 51.1, 24.3, 26.4, 24.3, sheet.lightened(0.04), wall)
	for row: Array in [[666.0, 22.6, 0], [670.0, 22.6, 0], [674.4, 22.6, 0], [686.8, 22.6, 0], [691.2, 22.6, 0], [676.0, 28.0, 0], [684.0, 28.0, 0]]:
		_jz_boxes([[row[0], row[1], 1.0, 0.45, 26.0, 28.9]], Color("#c4bfb4"))
	for t: float in [34.0, 38.0, 42.0, 46.5]:
		_jz_boxes([[691.6, t, 0.45, 1.0, 26.0, 28.7]], Color("#c4bfb4"))
	# The dome over the corner: a white drum with round windows, eight slate ribs, a lantern.
	var c := _jz(696.9, 21.9)
	_prism(_circle(c, 4.7, 8), g + 24.4, g + 26.6, wall, sheet, M_STONE, M_STONE)
	_ring_slab(_circle(c, 4.7, 8), g + 26.5, g + 26.9, 0.3, trim)
	for k in 8:
		var out := Vector2.from_angle(TAU * (k + 1.0) / 8.0)
		var hit := c + out * 4.5
		_mode = M_STONE
		_disc(Vector3(hit.x, g + 27.4, hit.y), Vector3(out.x, 0.0, out.y), 1.35, 12, trim)
		hit += out * 0.05
		_disc(Vector3(hit.x, g + 27.4, hit.y), Vector3(out.x, 0.0, out.y), 0.85, 10, Color("#2e3840"))
	var steps := [[4.45, 26.9], [4.3, 28.9], [3.75, 31.0], [2.75, 32.8], [1.35, 34.1]]
	_mode = M_STONE
	for k in steps.size() - 1:
		_frustum(_circle(c, steps[k][0], 16), g + steps[k][1], _circle(c, steps[k + 1][0], 16), g + steps[k + 1][1], slate.lightened(0.05 * k))
	_prism(_circle(c, 1.3, 8), g + 34.1, g + 34.5, slate.lightened(0.2), slate.lightened(0.2), M_STONE, M_STONE)
	_prism(_circle(c, 0.75, 8), g + 34.5, g + 36.6, slate.darkened(0.1), slate, M_STONE, M_STONE)
	_prism(_circle(c, 1.05, 8), g + 36.6, g + 36.9, slate.lightened(0.2), MH_CLEAR, M_STONE)
	_pyramid(_circle(c, 1.05, 8), g + 36.9, g + 39.2, slate)
	# The avenue front.
	var width := _jz_street(663.2, 699.0, 17.55)
	kit_bands(0.0, width, g + 0.6, g + 3.8, 0.75, Color("#e0cfb4"))
	kit_ledge(0.0, width, g + 3.9, 0.3, trim, 0.16)
	kit_ledge(0.0, width, g + 16.4, 0.35, trim, 0.25)
	var narrow := [10.2, 12.7, 15.2, 21.6, 24.2, 26.8, 30.2, 32.3, 34.4]
	for u: float in narrow:
		kit_casements([u], [g + 5.0, g + 8.9], 2.0, 0.55, JZ_SASH, JZ_GLASS, Bars.TEE, true, trim)
		kit_tenement_window(u, g + 12.9, 1.6, 0.55, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
		kit_casements([u], [g + 17.3, g + 21.0], 1.7, 0.52, JZ_SASH, JZ_GLASS, Bars.TEE, true, trim)
	for wide: Array in [[1.9, 0.95, Bars.MULLION], [6.4, 1.6, Bars.THIRDS]]:
		for y: float in [5.0, 8.9, 12.9, 17.3, 21.0]:
			kit_casement(wide[0], g + y, 1.8 if y > 17.0 else 2.0, wide[1], JZ_SASH, JZ_GLASS, wide[2], true, trim)
	for u: float in [narrow[1], narrow[4]]:
		for y: float in [8.8, 12.8]:
			kit_balcony(u, g + y, 1.4, Balcony.STONE, trim, trim, 1.0)
	# The bay over the gateway, its round window and little balcony.
	_kbox(16.9, 20.1, 0.0, 1.0, g + 4.2, g + 18.8, wall)
	kit_face(1.0)
	for y: float in [5.0, 8.9]:
		kit_casement(18.5, g + y, 2.1, 1.0, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_tenement_window(18.5, g + 13.0, 1.8, 0.95, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
	kit_ledge(16.8, 20.2, g + 18.6, 0.3, trim, 0.2)
	kit_face(0.0)
	kit_balcony(18.5, g + 18.9, 1.7, Balcony.IRON, JZ_IRON, trim, 1.1)
	kit_casement(18.5, g + 20.9, 1.9, 0.9, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_face(0.05)
	kit_gateway(18.5, g + 0.1, 3.4, 1.4, trim, false)
	kit_face(0.0)
	_jz_shops([2.4, 6.4, 10.4, 14.2, 22.4, 26.4, 30.4, 33.8], 1.35, 3.3, Color("#2e3236"))
	kit_cornice(0.0, width - 0.4, g + 24.4, trim, 0.4, 0.75)
	kit_front(_jz(680.5, 17.55), _jz(680.5, 16.55))
	_gable(0.35, -4.4, 0.0, 2.2, g + 24.8, 2.9, trim, sheet, false)
	width = _jz_street(663.2, 699.0, 17.55)
	kit_round_window(_w(18.5, 0.36), _a, _b, g + 25.1, g + 25.7, 0.6, trim, JZ_GLASS, 0.12)
	# The turret on the corner under its small green dome.
	var corner := _jz(700.3, 18.4)
	_prism(_circle(corner, 1.75, 8), g + 4.4, g + 17.0, wall.lightened(0.04), trim, M_STONE, M_STONE)
	_mode = M_STONE
	_frustum(_circle(corner, 0.5, 8), g + 3.0, _circle(corner, 1.75, 8), g + 4.4, trim)
	_frustum(_circle(corner, 1.95, 8), g + 17.0, _circle(corner, 1.5, 8), g + 18.6, Color("#6e8f88"))
	_frustum(_circle(corner, 1.5, 8), g + 18.6, _circle(corner, 0.4, 8), g + 19.6, Color("#7a9b94"), Color("#7a9b94"))
	for dir: Vector2 in [-JZ_T, JZ_S, (JZ_S - JZ_T).normalized()]:
		var at := corner + dir * 1.64
		var along := Vector2(-dir.y, dir.x) * 0.45
		for y: float in [5.4, 9.2, 13.1]:
			_mode = _lit(dir.x * 3.0, g + y)
			_wall(at - along, at + along, g + y, g + y + 1.9, dir, JZ_GLASS)
	_mode = M_STONE
	# Poznańska.
	width = _jz_flank(701.1, 20.2, 51.0, 1)
	_kquad(0.0, width - 0.4, g - 0.4, g + 3.9, 0.03, Color("#e0cfb4"))
	kit_ledge(0.0, width - 0.4, g + 3.9, 0.3, trim, 0.16)
	kit_ledge(0.0, width - 0.4, g + 16.4, 0.35, trim, 0.25)
	var cols := _spread(0.8, width - 1.4, 11)
	kit_casements(cols, [g + 5.0, g + 8.9, g + 12.9, g + 17.3, g + 21.0], 1.9, 0.6, JZ_SASH, JZ_GLASS, Bars.TEE, true, trim)
	for k: int in [2, 8]:
		for y: float in [8.8, 12.8]:
			kit_balcony(cols[k], g + y, 1.4, Balcony.STONE, trim, trim, 1.0)
	_jz_shops([cols[0], cols[2], cols[4], cols[6], cols[8], cols[10]], 1.2, 3.3, Color("#2e3236"))
	kit_cornice(0.4, width - 0.4, g + 24.4, trim, 0.4, 0.75)
	_jz_south(670.8, 687.0, 31.6, [5.0, 8.9, 12.9, 17.3, 21.0])
	_jz_south(663.6, 701.0, 51.0, [5.0, 8.9, 12.9, 17.3, 21.0])
	width = _jz_flank(687.2, 31.6, 44.2, -1)
	_jz_yard(width, [8.9, 12.9, 17.3, 21.0])
	width = _jz_flank(670.6, 31.6, 44.2, 1)
	_jz_yard(width, [8.9, 12.9, 17.3, 21.0])


# --- number 51, the Hoser house: dark hewn stone between pale bays, a dome over the gate ----------

func _build_hoserow(site: Dictionary) -> void:
	var stone := Color("#6d6259")
	var pale := Color("#ddd6c6")
	var trim := Color("#e8e2d4")
	var red := Color("#74413a")
	var lead := Color("#8f98a1")
	var front := _jz_box(608.0, 637.8, 17.0, 32.4)
	_g = _ground_under(front)
	var g := _g
	# The top storey is all hewn stone round its small arches.
	_prism(front, g - 0.8, g + 17.5, pale, MH_CLEAR, M_STONE)
	_prism(front, g + 17.5, g + 23.0, stone.lightened(0.05), MH_CLEAR, M_STONE)
	_prism(_jz_box(608.1, 614.4, 32.2, 46.4), g - 0.8, g + 21.0, JZ_YARD, MH_CLEAR, M_STONE)
	_prism(_jz_box(631.4, 637.7, 32.2, 46.4), g - 0.8, g + 21.0, JZ_YARD, MH_CLEAR, M_STONE)
	_collide(site["zone"][0])
	# A steep dark red front slope, higher over the middle; grey sheet falls gently to the yard.
	_mh_slope(_jz(607.9, 16.8), _jz(637.9, 16.8), _jz(637.9, 21.4), _jz(607.9, 21.4), 23.2, 23.2, 28.0, 28.0, red, 9.0)
	_mh_slope(_jz(607.9, 32.6), _jz(637.9, 32.6), _jz(637.9, 21.4), _jz(607.9, 21.4), 23.4, 23.4, 28.0, 28.0, lead, 60.0)
	for end: float in [608.0, 637.8]:
		_jz_tri(_jz(end, 17.0), 23.0, _jz(end, 32.4), 23.0, _jz(end, 21.4), 28.0, JZ_S * (1.0 if end > 620.0 else -1.0), pale.darkened(0.08))
	var ring := _jz_box(614.6, 631.4, 16.9, 26.4)
	var crown := _jz_box(617.4, 628.6, 20.6, 25.0)
	_mode = M_STONE
	_frustum(ring, g + 23.25, crown, g + 29.9, red.lightened(0.04), lead)
	for side: Array in [[614.4, 608.1], [631.4, 637.7]]:
		_mh_slope(_jz(side[0], 31.0), _jz(side[0], 46.4), _jz(side[1], 46.4), _jz(side[1], 31.0), 21.1, 21.1, 24.4, 24.4, lead.darkened(0.05), 60.0)
	_jz_boxes([[612.4, 23.2, 1.0, 0.45, 26.0, 29.2], [633.4, 23.2, 1.0, 0.45, 26.0, 29.2], [619.4, 27.6, 0.9, 0.45, 25.0, 28.0],
			[626.6, 27.6, 0.9, 0.45, 25.0, 28.0], [611.0, 38.0, 0.45, 0.9, 22.0, 25.4], [634.8, 38.0, 0.45, 0.9, 22.0, 25.4]])
	var width := _jz_street(608.0, 637.8, 17.0)
	var mid := width * 0.5
	# Piers of hewn stone, their courses in light and shade, between the five pale bays.
	for pier: Array in [[0.0, 1.1], [5.25, 7.25], [11.2, 12.95], [width - 12.95, width - 11.2], [width - 7.25, width - 5.25], [width - 1.1, width]]:
		_kbox(pier[0], pier[1], 0.0, 0.22, g - 0.4, g + 22.3, stone)
		for k in 18:
			_kbox(pier[0] + 0.04, pier[1] - 0.04, 0.0, 0.3, g + 0.5 + 1.2 * k, g + 1.05 + 1.2 * k, stone.lightened(0.09 if k % 2 == 0 else 0.02))
	kit_ledge(0.0, width, g + 4.7, 0.25, trim, 0.3)
	# The outer bays bow out over three floors behind stone balconies.
	for u: float in [3.2, width - 3.2]:
		_jz_bay(u, 5.2, 17.9, 2.15, 1.0, pale.lightened(0.05), [6.0, 10.2, 14.4], 2.5, 0.95)
		for y: float in [5.9, 10.1, 14.3]:
			kit_balcony(u, g + y, 2.1, Balcony.STONE, trim, trim, 1.35)
		for off: float in [-1.4, 0.0, 1.4]:
			kit_tenement_window(u + off, g + 18.7, 1.9, 0.45, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
		kit_balcony(u, g + 18.5, 2.1, Balcony.STONE, trim, trim, 1.1)
	# The inner bays: grouped glass, a wide arch on the third floor.
	for u: float in [9.2, width - 9.2]:
		kit_casement(u, g + 6.0, 2.5, 1.55, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
		kit_casement(u, g + 10.2, 2.6, 1.55, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
		kit_tenement_window(u, g + 14.4, 1.5, 1.45, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
		kit_balcony(u, g + 10.0, 1.8, Balcony.STONE, trim, trim, 0.6)
		kit_balcony(u, g + 14.2, 1.8, Balcony.STONE, trim, trim, 0.7)
		for off: float in [-1.42, 0.0, 1.42]:
			kit_tenement_window(u + off, g + 18.7, 1.9, 0.42, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
	# The middle bay over the gate.
	for y: float in [6.4, 10.2]:
		kit_casement(mid, g + y, 2.4, 1.2, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_tenement_window(mid, g + 14.4, 1.6, 1.15, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
	kit_tenement_window(mid, g + 18.7, 1.9, 0.6, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
	kit_balcony(mid, g + 14.2, 1.5, Balcony.STONE, trim, trim, 0.8)
	kit_balcony(mid, g + 18.5, 1.2, Balcony.STONE, trim, trim, 0.8)
	kit_face(0.05)
	kit_gateway(mid, g + 0.1, 2.9, 1.5, Color("#c98a58"))
	kit_face(0.0)
	_jz_shops([3.2, width - 3.2], 1.95, 4.2, Color("#8d9696"))
	_jz_shops([9.2, width - 9.2], 1.7, 3.8, Color("#8d9696"))
	kit_cornice(0.4, width - 0.4, g + 22.6, trim, 0.45, 0.75)
	# On the roof edge: stone spikes, dormers, and the lead dome with its needle.
	for u: float in [6.3, 11.9, width - 11.9, width - 6.3]:
		_pinnacle(u, 0.2, 0.7, g + 23.0, 4.0, stone.lightened(0.12))
	for u: float in [3.4, 9.2, width - 9.2, width - 3.4]:
		kit_dormer(_w(u, -0.9), _b, g + 24.4, lead, trim, JZ_GLASS)
		_jz_street(608.0, 637.8, 17.0)
	var c := _w(mid, -1.2)
	_prism(_circle(c, 2.3, 8), g + 23.0, g + 26.0, pale, MH_CLEAR, M_STONE)
	_ring_slab(_circle(c, 2.3, 8), g + 25.9, g + 26.2, 0.25, trim)
	kit_face(0.95)
	kit_tenement_window(mid, g + 23.9, 1.1, 0.55, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
	kit_face(0.0)
	_mode = M_STONE
	var steps := [[2.45, 26.2], [2.25, 27.1], [1.7, 28.0], [0.9, 28.6], [0.45, 28.8]]
	for k in steps.size() - 1:
		_frustum(_circle(c, steps[k][0], 12), g + steps[k][1], _circle(c, steps[k + 1][0], 12), g + steps[k + 1][1], lead.lightened(0.03 * k))
	_prism(_circle(c, 0.45, 6), g + 28.7, g + 29.7, lead.darkened(0.2), lead, M_STONE)
	_pyramid(_circle(c, 0.6, 6), g + 29.7, g + 31.6, lead.lightened(0.1))
	_jz_south(614.6, 631.2, 32.4, [2.0, 6.0, 10.2, 14.4, 18.6])
	width = _jz_flank(614.4, 32.4, 46.4, 1)
	_jz_yard(width, [6.0, 10.2, 14.4, 18.0])
	width = _jz_flank(631.4, 32.4, 46.4, -1)
	_jz_yard(width, [6.0, 10.2, 14.4, 18.0])
