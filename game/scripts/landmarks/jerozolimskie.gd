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
	["jerozolimskie_47", [Vector2(674.0, 22.0), Vector2(695.0, 40.0), Vector2(666.0, 40.0), Vector2(680.0, 48.0),
			Vector2(680.5, 16.8), Vector2(700.5, 18.2)],  # the bay over the gate and the corner turret, mapped as their own parts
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
const JZ_ROOM := M_STONE + 0.65  # a shop's back wall at night: the low wash
const JZ_BLOCKS := {"moda": Color("#c9574a"), "ksiazki": Color("#2f78a8"), "antyki": Color("#b5803a"), "kwiaty": Color("#4f9a55"),
	"kawa": Color("#c8703a"), "foto": Color("#d8a62e"), "herbata": Color("#3f9a8c"), "spozywczy": Color("#e0b23a"),
	"piekarnia": Color("#dd9a3c")}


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


## Resolve a point in the active facade frame for fitted glass, stone and signs.
func _jz_point(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Leave the avenue's ground wall out of the shell so the openings can be cut in real depth.
## The original outline still owns the side walls and the collider.
func _jz_open_base(ring: PackedVector2Array, end: int, y0: float, y1: float, wall: Color, second := -1) -> void:
	_mode = M_STONE
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if i != end and i != second:
			_wall(a, b, y0, y1, _out(ring, a, b), wall, run)
		run += a.distance_to(b)


## A threshold samples across its whole mouth. Use the highest edge to keep the leaf clear
## of the pavement, and run the nosing down to the foundation at the downhill end.
func _jz_threshold(l: float, r: float) -> float:
	var level := -INF
	for u: float in [l, (l + r) * 0.5, r]:
		var p := _w(u, 0.02)
		level = maxf(level, float(map.terrain_height(p.x, p.y)))
	return level


## Stone between measured openings. The same courses run out on the jambs instead of across glass.
func _jz_course_pier(l: float, r: float, top: float, wall: Color, plinth: Color, pitch: float) -> void:
	var foot := _g - 0.8
	var base := _jz_threshold(l, r) + 0.29
	_kquad(l, r, foot, base, 0.0, plinth)
	_kquad(l, r, base, top, 0.0, wall)
	var y := top - pitch
	while y > base + 0.05:
		_kquad(l, r, y - 0.028, y, 0.026, wall.darkened(0.21))
		y -= pitch


## Carve only the masonry between the upper sashes so the beds stop outside the dressed jambs.
func _jz_upper_joints(width: float, y: float, pitch: float, count: int, axes: Array, half: float, ink: Color) -> void:
	var left := 0.0
	for u: float in axes:
		for i in count:
			var bed := y + i * pitch
			_kquad(left, u - half, bed, bed + 0.023, 0.041, ink)
		left = u + half
	for i in count:
		var bed := y + i * pitch
		_kquad(left, width, bed, bed + 0.023, 0.041, ink)


## Glass is suggested by the dark frame and opaque sky reflection above the ceiling line.
## The visible room below is solid vertex colour so the shop shader cannot obscure its goods.
func _jz_display(l: float, r: float, h: float, shell: float, stone: Color, frame: Color,
		lining: Color, lamp: Color, panes: int, door: int, trade: String, seed: int,
		plinth := Color.TRANSPARENT) -> void:
	var step := _jz_threshold(l, r) + 0.035
	var foot := step + (0.03 if door >= 0 else 0.10)
	var sash := -0.18
	var back := -0.78
	var rail := h - (0.94 if h - step > 3.65 else 0.62)
	var shade := stone.darkened(0.15)
	# These fronts stand in shade all day and are passed aslant: the room is painted light, and the low
	# wash (half of M_STONE_LIT's) keeps it from burning out next to the street lamps.
	lining = lining.lightened(0.30)
	var kit := MeasuredGroundKit.on(self)
	_kquad(l, r, h, shell, 0.0, stone)
	_kquad(l, r, _g - 0.8, foot, 0.0, plinth if plinth.a > 0.0 else shade)
	kit._gf_shelf(l, r, back, 0.0, foot, 0.0, shade.lightened(0.08))
	kit._gf_shelf(l, r, back, 0.0, h, 0.0, shade, false)
	for x: float in [l, r]:
		var n := 1.0 if x == l else -1.0
		kit._gf_side(x, sash, 0.0, foot, h, n, shade)
		kit._gf_side(x, back, sash, foot, rail, n, lining.darkened(0.08))
	_kquad(l, r, foot, rail, back, lining, JZ_ROOM)
	kit._gf_shelf(l, r, back, sash, rail, 0.0, lining.darkened(0.27), false)
	_kquad(l + 0.12, r - 0.12, rail - 0.18, rail - 0.105, sash - 0.12, lamp, M_LAMP)
	_kquad(l, r, rail, h, sash, Color("#465b63"))
	_kquad(l + 0.065, r - 0.065, h - 0.20, h - 0.10, sash + 0.03, Color("#84999e"))
	for i in panes:
		var a := lerpf(l, r, float(i) / panes) + 0.068
		var b := lerpf(l, r, float(i + 1) / panes) - 0.068
		var inset := lerpf(h - 0.24, rail + 0.10, 0.43 + (seed + i) % 3 * 0.15)
		_ktri(a, h - 0.22, b, h - 0.22, a, inset, sash + 0.03, Color("#556b74"))
	_kquad(l, r, h - 0.068, h, sash + 0.068, frame)
	_kquad(l, r, rail - 0.053, rail + 0.025, sash + 0.071, frame)
	_kquad(l, r, foot, foot + 0.06, sash + 0.064, frame)
	for i in panes + 1:
		var x := lerpf(l + 0.038, r - 0.038, float(i) / panes)
		var inset := 0.108 if i > 0 and i < panes else 0.073
		_kquad(x - 0.038, x + 0.038, foot + 0.06, h - 0.069, sash + inset, frame)
	for i in panes:
		var a := lerpf(l, r, float(i) / panes)
		var b := lerpf(l, r, float(i + 1) / panes)
		if i == door:
			# The leaves and pulls stand in the opening without filling it with a black backing.
			var u := (a + b) * 0.5
			var tone: Color = JZ_BLOCKS.get(trade, [Color("#3f7d9a"), Color("#b5803a"), Color("#8a5c4a")][seed % 3])
			_kquad(lerpf(a, b, 0.22), lerpf(a, b, 0.80), step + 0.95, rail - 0.34, back + 0.022, tone, JZ_ROOM)
			for leaf: Vector2 in [Vector2(a + 0.02, u - 0.05), Vector2(u + 0.05, b - 0.02)]:
				_kquad(leaf.x, leaf.y, foot + 0.06, step + 0.72, sash + 0.035, frame.lightened(0.10))
			_kquad(u - 0.05, u + 0.05, foot + 0.06, rail - 0.054, sash + 0.073, frame)
			for dx: float in [-0.115, 0.115]:
				_kquad(u + dx - 0.022, u + dx + 0.022, step + 0.88, step + 1.27,
						sash + 0.108, Color("#bbb3a1"), M_STONE_LIT)
		elif not trade.is_empty():
			# Small goods stand on a counter, at the height a driver looks at.
			var stand := foot + (0.07 if trade == "moda" else 0.52)
			if trade != "moda":
				_kquad(a + 0.05, b - 0.05, foot + 0.02, stand, sash - 0.02, lining.darkened(0.42))
				kit._gf_shelf(a + 0.05, b - 0.05, back, sash - 0.02, stand, 0.0, lining.lightened(0.10))
			# One big block of the trade's colour behind the goods: the part that reads from a moving car.
			var block: Color = JZ_BLOCKS.get(trade, Color("#b5543c"))
			if trade == "moda" and seed % 3 > 0:  # three windows of one clothes shop, three displays
				block = Color("#3f7d9a") if seed % 3 == 1 else Color("#d0a23a")
			var inner := (b - a) * (0.20 if (seed + i) % 2 == 0 else 0.30)
			_kquad(a + inner, b - (b - a) * 0.16, stand + 0.10, rail - 0.34, back + 0.022, block, JZ_ROOM)
			_kquad(a + inner + 0.10, b - (b - a) * 0.16 - 0.10, rail - 0.62, rail - 0.50, back + 0.045, lining.lightened(0.5), JZ_ROOM)
			kit.kit_shop_goods(a + 0.06, b - 0.06, stand, minf(rail - 0.19, stand + 1.78),
					back + 0.03, sash - 0.035, trade, seed + i)


## Portal and arch use one section for the mouth, the vault and the recessed leaves.
## A zero rise makes a square passage with the same floor and return depth.
func _jz_portal(l: float, r: float, spring: float, rise: float, top: float, back: float,
		stone: Color, dress: Color, inside: Color, leaf: Color, lamp: Color,
		proud := 0.065, rim := 0.19) -> void:
	var y := _jz_threshold(l, r) + 0.026
	var kit := MeasuredGroundKit.on(self)
	_kquad(l, r, _g - 0.8, y, 0.0, stone.darkened(0.24))
	kit._gf_shelf(l, r, back, 0, y, 0, inside.darkened(0.31))
	for x: float in [l, r]:
		var n := 1.0 if x == l else -1.0
		var shoulder := back * 0.34
		kit._gf_side(x, shoulder, 0.0, y, spring, n, inside.lightened(0.16))
		_mode = M_STONE_LIT if lamp.a > 0.0 else M_STONE
		kit._mode = _mode
		kit._gf_side(x, back, shoulder, y, spring, n, inside.darkened(0.24))
		kit._mode = M_STONE
		_mode = M_STONE
		_kquad(x - rim * 0.58 if x == l else x, x if x == l else x + rim * 0.58, y, spring, proud, dress)
	_kquad(l, r, y, spring, back, leaf)
	var u := (l + r) * 0.5
	for x: float in [lerpf(l, r, 0.12), lerpf(l, r, 0.49), lerpf(l, r, 0.54), lerpf(l, r, 0.83)]:
		_kquad(x, x + 0.062, y + 0.13, spring - 0.12, back + 0.04, leaf.lightened(0.17))
	_kquad(l + 0.08, r - 0.08, spring - 0.24, spring - 0.13, back + 0.043, leaf.lightened(0.23))
	_kquad(u + 0.14, u + 0.22, y + 0.90, y + 1.28, back + 0.078, Color("#938063"))
	if lamp.a > 0.0:
		_kquad(u - 0.36, u + 0.36, spring - 0.095, spring, back * 0.55, lamp, M_LAMP)
	if rise == 0.0:
		_kquad(l, r, spring, top, 0.0, stone)
		kit._gf_shelf(l, r, back, 0.0, spring, 0, inside, false)
		return
	var half := (r - l) * 0.5
	var prev := Vector2(l, spring)
	var prev_outer := prev - Vector2(rim, 0)
	for i in range(1, 13):
		var a := PI * i / 12.0
		var dir := Vector2(-cos(a), sin(a))
		var p := Vector2(u, spring) + dir * Vector2(half, rise)
		var outer := p + dir * rim
		_ktrap(prev.x, prev.y, top, p.x, p.y, top, 0.0, stone)
		_ktri(prev.x, prev.y, p.x, p.y, u, spring, back, leaf)
		_mode = M_STONE_LIT if lamp.a > 0.0 else M_STONE
		var n := Vector2(p.y - prev.y, prev.x - p.x).normalized()
		_quad(_jz_point(prev.x, prev.y, 0.0), _jz_point(p.x, p.y, 0.0),
				_jz_point(p.x, p.y, back), _jz_point(prev.x, prev.y, back),
				Vector3(_a.x * n.x, n.y, _a.y * n.x), inside.darkened(0.16) if i % 2 == 0 else inside.darkened(0.07))
		_mode = M_STONE
		_quad(_jz_point(prev.x, prev.y, proud), _jz_point(p.x, p.y, proud),
				_jz_point(outer.x, outer.y, proud), _jz_point(prev_outer.x, prev_outer.y, proud),
				Vector3(_b.x, 0, _b.y), dress.darkened(0.10) if i % 2 == 0 else dress)
		prev = p
		prev_outer = outer


## Each block has a broken perimeter and a raised, asymmetric ridge. Its sides close against
## the dark mortar plane, so adjacent courses catch light from either direction.
func _jz_rough_pier(l: float, r: float, bottom: float, top: float, v: float, stone: Color, pitch: float, relief_scale := 1.0) -> void:
	_kquad(l, r, bottom, top, v, stone.darkened(0.30))
	var count := maxi(1, roundi((top - bottom) / pitch))
	var h := (top - bottom) / count
	var gap := minf(0.025, pitch * 0.045)
	for course in count:
		# Long and short blocks change places from course to course, so no joint runs up the pier.
		var cut := 0.0 if course % 3 == 0 else (0.38 if course % 3 == 1 else 0.63)
		for i in (1 if cut == 0.0 else 2):
			var left := l if i == 0 else l + (r - l) * cut
			var w := (r - l) * (1.0 if cut == 0.0 else (cut if i == 0 else 1.0 - cut))
			var y := bottom + course * h
			var seed := posmod(59 * course + 37 * i + roundi(l * 17.0), 13)
			var relief := pitch * (0.11 + seed * 0.017)
			var edge := minf(h, w) * (0.07 + seed * 0.015)
			var col := stone.lightened([0.0, 0.10, 0.19][seed % 3])
			var rim := [
				Vector2(left + gap, y + edge), Vector2(left + edge, y + gap),
				Vector2(left + w - gap, y + gap * 2.0), Vector2(left + w - edge, y + h - gap),
				Vector2(left + edge, y + h - gap * 2.0)]
			var centre := Vector2(left + w * (0.34 + seed * 0.029), y + h * (0.38 + seed * 0.021))
			var cap := PackedVector3Array()
			for p: Vector2 in rim:
				var q := centre.lerp(p, 0.69)
				cap.append(_jz_point(q.x, q.y, v + (relief + (q.x - centre.x) * 0.036) * relief_scale))
			var flat := Vector2(-1, -1)
			_mode = M_STONE
			for j in rim.size():
				var k := (j + 1) % rim.size()
				var a: Vector2 = rim[j]
				var b: Vector2 = rim[k]
				var p := _jz_point(a.x, a.y, v + 0.006)
				var q := _jz_point(b.x, b.y, v + 0.006)
				var normal := (q - p).cross(cap[j] - p).normalized()
				_quad(p, q, cap[k], cap[j], normal, col.lightened(0.16) if j == 3 else col.darkened(0.08 * (j % 3)))
			for j in range(1, cap.size() - 1):
				_tri(cap[0], cap[j], cap[j + 1], Vector3(_b.x, 0, _b.y), col, flat, flat, flat, -1.0)


## The pale console steps back as it descends. Thin ribs catch side light under its cap.
func _jz_console(u: float, y: float, width: float, depth: float, drop: float, stone: Color, ribs: int) -> void:
	var h := width * 0.5
	var a := PackedVector2Array([_w(u - h, 0.025), _w(u + h, 0.025),
			_w(u + h, depth * 0.36), _w(u - h, depth * 0.36)])
	var b := PackedVector2Array([_w(u - h, 0.025), _w(u + h, 0.025), _w(u + h, depth), _w(u - h, depth)])
	_mode = M_STONE
	_frustum(a, y - drop, b, y - 0.12, stone)
	_kbox(u - h - 0.07, u + h + 0.07, 0.025, depth + 0.07, y - 0.12, y, stone.lightened(0.07))
	for i in ribs:
		var x := lerpf(u - h, u + h, (i + 0.5) / ribs)
		var p := Vector3(x, y - drop + 0.06, depth * 0.36 + 0.085)
		var q := Vector3(x, y - 0.12, depth + 0.042)
		_quad(_jz_point(p.x - 0.029, p.y, p.z), _jz_point(p.x + 0.029, p.y, p.z),
				_jz_point(q.x + 0.029, q.y, q.z), _jz_point(q.x - 0.029, q.y, q.z),
				Vector3(_b.x, -0.5, _b.y).normalized(), stone.lightened(0.17))


## A shallow elliptical balcony with the same stone spindles as the flat balcony kit.
func _jz_bowed_rail(u: float, y: float, half: float, depth: float, stone: Color) -> void:
	var arc := PackedVector2Array()
	for i in 7:
		var a := PI * i / 6.0
		arc.append(_w(u - half * cos(a), _face + 0.022 + depth * sin(a)))
	_prism(arc, y - 0.18, y, stone, stone, M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(arc, y - 0.18, stone.darkened(0.17))
	for i in range(1, arc.size()):
		var a := arc[i - 1]
		var b := arc[i]
		_stone_baluster_panel(a, b, _out(arc, a, b), y, stone)


## Use the sign kit's modelled stroke outlines and fit the line horizontally while keeping its cap.
func _jz_word(word: String, u: float, y: float, v: float, width: float, cap: float,
		ink: Color, mode := M_STONE_LIT, pitch := 0.0, raised := false) -> void:
	var label := " ".join(MeasuredGroundKit._shop_sign_words(word))
	var cell := Vector2(minf(cap / 7.0, width / float(MeasuredGroundKit._shop_label_size(label).x)), cap / 7.0)
	kit_face(v - 0.06)
	var kit := MeasuredGroundKit.on(self)
	kit._shop_draw_label(label, u, y + (PixelFont.BODY + 7) * cell.y, cell, pitch, ink, mode, raised)
	kit_face(0.0)


## An enamel number helps locate a passage without adding another projecting shop board.
func _jz_address(word: String, u: float, y: float, v := 0.08) -> void:
	_kquad(u - 0.245, u + 0.245, y - 0.11, y + 0.30, v, Color("#29517b"))
	_kquad(u - 0.245, u + 0.245, y - 0.11, y - 0.047, v + 0.03, Color("#834042"))
	_jz_word(word, u, y, v + 0.04, 0.39, 0.23, Color("#f8efdc"))


## Warm ashlar and separate leases follow the surveyed openings on No. 47.
## The central span is tied to the preserved upper projection.
func _jz_47_ground(front: PackedVector2Array, trim: Color) -> void:
	var stone := Color("#dfcfac")
	var frame := Color("#323b39")
	var plinth := Color("#b3a080")
	var head := _g + 3.22
	var top := _g + 3.9
	var row := [
		[1.70, 3.82, 1, -1, "antyki", "#82857b"],
		[5.37, 9.36, 4, -1, "ksiazki", "#818d84"],
		[10.47, 11.80, 1, 0, "", "#787f76"],
		[12.80, 15.08, 1, -1, "kwiaty", "#8b998d"],
		[20.59, 22.17, 1, -1, "kawa", "#988675"],
		[23.49, 25.83, 1, -1, "kawa", "#a28972"],
		[27.49, 29.66, 1, 0, "", "#a18369"],
		[30.38, 33.75, 2, -1, "kawa", "#a58a70"],
	]
	var width := kit_front(front[1], front[0])
	var last := 0.0
	for i in row.size():
		var bay: Array = row[i]
		if i == 4:
			_jz_course_pier(last, 16.91, top, stone, plinth, 0.51)
			_jz_portal(16.91, 20.09, _g + 3.43, 0.0, top, -1.68, stone, trim,
					Color("#b79d78"), Color("#2c2925"), Color("#d5a06b"))
			last = 20.09
		_jz_course_pier(last, bay[0], top, stone, plinth, 0.51)
		var lamp := Color("#bdad8e") if i < 4 else Color("#f7b46e")
		_jz_display(bay[0], bay[1], head, top, stone, frame, Color(bay[5]), lamp, bay[2], bay[3], bay[4], 57 + i)
		if i == 2 or i == 3:
			_jz_arched_head(bay[0], bay[1], head, stone)
		last = bay[1]
	_jz_course_pier(last, width, top, stone, plinth, 0.51)
	_jz_address("47", 1.04, _g + 1.77)
	for sign: Vector2 in [Vector2(24.66, 2.08), Vector2(32.04, 2.08)]:
		# A dark part of the upper glass carries the white lettering. The floor
		# and figures stay visible beneath it when the street is in shade.
		_kquad(sign.x - 1.08, sign.x + 1.08, _g + 1.62, _g + 2.53, -0.12, Color("#384643"))
		_jz_script("WARSZAWKA", sign.x, _g + sign.y, 1.93)
		_jz_script("NA ŁYKA", sign.x, _g + sign.y - 0.36, 1.51)
	# The orthogonal streets keep their own masonry. The chamfer is the little door
	# tucked underneath the corbel, so the measured kit can cut it as a single bay.
	var corner := kit_front(front[2], front[1])
	var levels: Array[float] = [_jz_threshold(corner * 0.28, corner * 0.72)]
	MeasuredGroundKit.on(self).kit_ground_row(0.0, corner, _g - 0.8, top, levels, {
		"base": stone, "plinth": plinth, "courses": 0.51, "seed": 47,
		"units": [{"k": "door", "at": corner * 0.5, "w": corner * 0.55, "paint": "#3d3931"}]})


## Two stone corners turn a square opening's head into a low arch.
func _jz_arched_head(l: float, r: float, head: float, stone: Color) -> void:
	var half := (r - l) * 0.5
	for side: float in [-1.0, 1.0]:
		var corner := Vector2((l + r) * 0.5 + side * half, head)
		for i in 4:
			var a := PI * 0.5 * i / 4.0
			var b := PI * 0.5 * (i + 1) / 4.0
			_ktri(corner.x, corner.y, corner.x - side * half * (1.0 - cos(a)), head - 0.62 * (1.0 - sin(a)),
					corner.x - side * half * (1.0 - cos(b)), head - 0.62 * (1.0 - sin(b)), 0.004, stone)


## Slant the shared sign outlines and rake the baseline to suggest the painted café script.
func _jz_script(word: String, u: float, y: float, width: float) -> void:
	var label := " ".join(MeasuredGroundKit._shop_sign_words(word))
	var cell := width / float(MeasuredGroundKit._shop_label_size(label).x)
	var x := u - width * 0.5
	var v := -0.035
	var ink := Color("#fff1db")
	_mode = M_STONE_LIT
	for ch: String in label:
		if ch == " ":
			x += (PixelFont.SPACE + PixelFont.GAP) * cell
			continue
		var glyph: Dictionary = MeasuredGroundKit._shop_glyphs[ch]
		for run: PackedVector2Array in glyph.runs:
			var quad := PackedVector3Array()
			for p: Vector2 in run:
				var dy := (PixelFont.BODY + 7.0 - p.y) * (0.31 / 7.0)
				var a := x + p.x * cell
				quad.append(_jz_point(a + 0.29 * dy, y + dy + (a - u) * 0.048, v))
			_quad(quad[0], quad[1], quad[2], quad[3], Vector3(_b.x, 0, _b.y), ink)
		x += (int(glyph.width) + PixelFont.GAP) * cell
	_mode = M_STONE


## The small horizontal bosses and fluted strips distinguish the cream wall across the avenue.
func _jz_47_relief(width: float, trim: Color) -> void:
	for u: float in [0.5, 4.30, 8.80, 28.54, width - 0.40]:
		_kbox(u - 0.22, u + 0.22, 0.039, 0.135, _g + 4.3, _g + 10.46, trim.darkened(0.10))
		for dx: float in [-0.15, -0.05, 0.05, 0.15]:
			_kquad(u + dx - 0.029, u + dx + 0.029, _g + 4.38, _g + 10.42, 0.175, trim)
	for i in 24:
		var u := (i + 0.5) * width / 24.0
		if u < 16.85 or u > 20.16:
			_mode = M_STONE
			_disc(_jz_point(u, _g + 3.76, 0.205), Vector3(_b.x, 0, _b.y), 0.095, 7, trim)
	for u: float in [12.7, 24.2]:
		kit_balcony_run(u - 1.28, u + 1.28, _g + 4.64, Rail.STONE_BALUSTERS, trim, trim, 0.86)
		for dx: float in [-0.91, 0.91]:
			_jz_console(u + dx, _g + 4.45, 0.32, 0.62, 0.40, trim, 3)
	for row: Vector2 in [Vector2(1.90, 0.94), Vector2(6.40, 1.61), Vector2(10.2, 0.56),
			Vector2(12.7, 0.56), Vector2(15.2, 0.56), Vector2(21.6, 0.56), Vector2(24.2, 0.56),
			Vector2(26.8, 0.56), Vector2(30.2, 0.56), Vector2(32.3, 0.56), Vector2(34.4, 0.56)]:
		# Pale high transoms and a stone apron bring out the first tier's cross windows.
		_kquad(row.x - row.y + 0.10, row.x + row.y - 0.10, _g + 6.31, _g + 6.39, 0.254, trim)
		kit_ledge(row.x - row.y - 0.13, row.x + row.y + 0.13, _g + 4.96, 0.12, trim, 0.22)
		_kquad(row.x - row.y + 0.03, row.x + row.y - 0.03, _g + 7.55, _g + 8.32, 0.075, trim.darkened(0.09))
		_kquad(row.x - row.y + 0.11, row.x + row.y - 0.11, _g + 7.63, _g + 8.24, 0.113, trim)


## Measured clothes, passage, boot and pottery sequence. The pair of plain displays
## still belongs to the clothes frontage even though only one carries the fascia.
func _jz_49_ground(width: float) -> void:
	var stone := Color("#decfae")
	var skirting := Color("#806659")
	var frame := Color("#343839")
	var top := _g + 4.06
	var row := [[0.53, 3.49, 3.22, 1, -1, "moda", "#879087", "#c4ae90"],
		[4.46, 9.02, 2.98, 2, 0, "moda", "#938879", "#e1b683"],
		[10.08, 13.08, 3.18, 1, -1, "moda", "#8f9687", "#c4ae90"],
		[17.08, 19.02, 2.00, 1, 0, "", "#8d8a77", "#aeb294"],
		[20.03, 23.21, 2.72, 2, 1, "", "#8c9a92", "#c7c8ae"]]
	var last := 0.0
	for i in row.size():
		var bay: Array = row[i]
		if i == 3:
			_jz_course_pier(last, 14.53, top, stone, skirting, 0.62)
			_jz_portal(14.53, 16.96, _g + 3.49, 0.0, top, -2.12, stone,
					stone.lightened(0.15), Color("#b39a74"), Color("#2e2a26"), Color("#d99f63"))
			last = 16.96
		_jz_course_pier(last, bay[0], top, stone, skirting, 0.62)
		_jz_display(bay[0], bay[1], _g + float(bay[2]), top, stone, frame, Color(bay[6]), Color(bay[7]),
				bay[3], bay[4], bay[5], 72 + i)
		last = bay[1]
	_jz_course_pier(last, width, top, stone, skirting, 0.62)
	_kquad(4.46, 9.02, _g + 2.99, _g + 3.61, 0.044, Color("#25292b"))
	_jz_word("SZARY WILCZEK", 6.74, _g + 3.08, 0.083, 4.12, 0.40, Color("#fff4df"), M_LAMP)
	_kquad(17.15, 18.95, _g + 2.03, _g + 3.68, 0.045, Color("#e4d9bd"))
	var green := Color("#35594a")
	# One tall boot over one word, in the shop's brown wooden frame.
	_jz_word("BUTY", 18.05, _g + 2.12, 0.083, 1.55, 0.36, green)
	_kquad(17.94, 18.42, _g + 2.84, _g + 3.60, 0.088, green)
	_kquad(17.50, 18.42, _g + 2.60, _g + 2.86, 0.089, green)
	_kquad(17.46, 18.50, _g + 2.52, _g + 2.61, 0.116, Color("#283730"))
	for i in 3:
		_kquad(18.02, 18.34, _g + 2.90 + i * 0.20, _g + 2.97 + i * 0.20, 0.124, Color("#c9bb9e"))
	var wood := Color("#7b5138")
	for x: float in [17.08, 18.90]:
		for y: Vector2 in [Vector2(0.05, 1.97), Vector2(2.07, 3.66)]:
			_kquad(x, x + 0.12, _g + y.x, _g + y.y, 0.135, wood)
	_kquad(17.08, 19.02, _g + 3.66, _g + 3.82, 0.135, wood)
	_kquad(17.08, 19.02, _g + 1.97, _g + 2.07, 0.135, wood)
	_kquad(20.03, 23.21, _g + 2.75, _g + 3.76, 0.052, Color("#f1eadb"), M_STONE_LIT)
	_jz_word("BOLEK", 21.62, _g + 3.28, 0.089, 2.91, 0.34, Color("#263c84"))
	_jz_word("W KROPKI", 21.62, _g + 2.88, 0.089, 2.91, 0.31, Color("#993b38"))
	for x: float in [20.61, 21.24, 22.66]:
		_jz_pottery(x, _jz_threshold(x - 0.19, x + 0.19) + 0.65)
	_jz_address("49", 13.86, _g + 2.23)


## Cobalt bands on two cream shelves suggest the patterned pottery through the lower pane.
func _jz_pottery(u: float, y: float) -> void:
	for i in 2:
		var floor := y + i * 0.54
		var cream := Color("#d2cbb1")
		var blue := Color("#415b88")
		_kquad(u - 0.25, u + 0.25, floor - 0.067, floor, -0.30, cream)
		_ktrap(u - 0.155, floor + 0.04, floor + 0.18,
				u + 0.155, floor + 0.04, floor + 0.18, -0.33, cream)
		_kquad(u - 0.135, u + 0.135, floor + 0.11, floor + 0.15, -0.29, blue)
		_kquad(u - 0.09, u + 0.09, floor + 0.18, floor + 0.24, -0.33, cream)


## A segmented bow puts the upright bars on the curve and fans the inner ends
## into a low, rising rail. Its overhead balcony and two console urns finish the bay.
func _jz_fan_bay(u: float, wall: Color, trim: Color) -> void:
	var low := _g + 4.47
	var high := _g + 7.17
	var half := 2.14
	var depth := 0.76
	var curve := PackedVector2Array()
	var sill := PackedVector2Array()
	for i in 9:
		var x := lerpf(-1.0, 1.0, i / 8.0)
		var v := 0.14 + depth * (1.0 - x * x)
		curve.append(Vector2(u + x * half, v))
		sill.append(_w(u + x * (half + 0.12), v + 0.10))
	var slab := sill.duplicate()
	slab.append(_w(u + half + 0.12, 0.015))
	slab.append(_w(u - half - 0.12, 0.015))
	_prism(slab, low - 0.74, low, wall, trim, M_STONE, M_STONE)
	_soffit(slab, low - 0.74, wall.darkened(0.40))
	# The low relief follows the curve, with narrow ribs between the two edges.
	for i in range(1, sill.size()):
		var a := sill[i - 1]
		var b := sill[i]
		var n := _out(slab, a, b)
		_wall(a + n * 0.038, b + n * 0.038, low - 0.70, low - 0.59, n, trim.darkened(0.15))
		_wall(a + n * 0.040, b + n * 0.040, low - 0.12, low - 0.035, n, trim)
		for j in [0.25, 0.75]:
			var p := a.lerp(b, j) + n * 0.05
			var t := (b - a).normalized() * 0.034
			_wall(p - t, p + t, low - 0.57, low - 0.12, n, trim.lightened(0.08))
	var head := PackedVector2Array()
	for p: Vector2 in curve:
		head.append(_w(p.x, p.y + 0.06))
	head.append(_w(u + half, -0.06))
	head.append(_w(u - half, -0.06))
	_prism(head, high, high + 0.16, trim, trim, M_STONE, M_STONE)
	_disc(_jz_point(u, low - 0.35, 1.075), Vector3(_b.x, 0, _b.y), 0.22, 9, trim.darkened(0.1))
	_mode = M_STONE
	for i in range(1, curve.size()):
		var a: Vector2 = curve[i - 1]
		var b: Vector2 = curve[i]
		var p := _w(a.x, a.y)
		var q := _w(b.x, b.y)
		var n := Vector2(-(q - p).y, (q - p).x).normalized()
		_mode = pack_pane(PANE_HOME, _hash01(u, low), 0.70)
		_wall(p, q, low, high, n, Color("#416271"))
		_mode = M_STONE
		var a_y := low + 0.38 + (a.y - 0.14) * 0.45
		var b_y := low + 0.38 + (b.y - 0.14) * 0.45
		_quad(_jz_point(a.x, a_y, a.y + 0.055), _jz_point(b.x, b_y, b.y + 0.055),
				_jz_point(b.x, b_y + 0.063, b.y + 0.055), _jz_point(a.x, a_y + 0.063, a.y + 0.055),
				Vector3(n.x, 0, n.y), trim)
		if i > 1:
			var fan := (a.x - u) * 0.09
			_quad(_jz_point(a.x + fan - 0.058, low, a.y + 0.128), _jz_point(a.x + fan + 0.058, low, a.y + 0.128),
					_jz_point(a.x + 0.058, high, a.y + 0.128), _jz_point(a.x - 0.058, high, a.y + 0.128),
					Vector3(n.x, 0, n.y), trim)
	for side: float in [-1, 1]:
		var x := u + side * half
		_wall(_w(x, 0.0), _w(x, 0.14), low, high, _a * side, trim)
		_kquad(x - 0.068, x + 0.068, low, high, 0.247, trim)
		_jz_console(u + side * 2.19, _g + 7.98, 0.55, 1.02, 1.51, trim, 5)
		_jz_urn(u + side * 2.19, _g + 7.98, trim)
	_jz_bowed_rail(u, _g + 8.00, 2.17, 1.43, trim)


## Turn the console's urn from five small bands, with a dark lip under the rim.
func _jz_urn(u: float, y: float, trim: Color) -> void:
	var c := _w(u, 0.84)
	var shape := [Vector2(0.22, 0), Vector2(0.125, 0.14), Vector2(0.25, 0.49),
			Vector2(0.16, 0.82), Vector2(0.23, 0.92), Vector2(0.16, 1.00)]
	_mode = M_STONE
	for i in range(1, shape.size()):
		var a: Vector2 = shape[i - 1]
		var b: Vector2 = shape[i]
		_frustum(_circle(c, a.x, 7), y + a.y, _circle(c, b.x, 7), y + b.y,
				trim.darkened(0.045 * (i % 2)), trim if i == shape.size() - 1 else MH_CLEAR)


## Pale rectangular shops sit between the Hoser's dark rock-faced piers.
func _jz_51_ground(width: float, stone: Color, pale: Color, trim: Color) -> void:
	var g := _g
	var base := g - 0.8
	var top := g + 5.57
	var frame := Color("#525e60")
	var piers := [[0.0, 1.07], [5.91, 7.22], [11.92, 13.42], [16.52, 18.36], [22.87, 24.38], [28.52, width]]
	for pier: Array in piers:
		_jz_rough_pier(pier[0], pier[1], base, g + 10.5, 0.137, stone, 0.92)
		var l: float = pier[0]
		var r: float = pier[1]
		_mode = M_STONE
		_wall(_w(l, 0), _w(l, 0.137), base, g + 10.5, -_a, stone.darkened(0.14))
		_wall(_w(r, 0), _w(r, 0.137), base, g + 10.5, _a, stone.darkened(0.14))
	var glass := [[1.07, 5.91], [7.22, 11.92], [18.36, 22.87], [24.38, 28.52]]
	for i in glass.size():
		var bay: Array = glass[i]
		var l: float = bay[0]
		var r: float = bay[1]
		var inner := i == 1 or i == 2
		var head := g + 4.24
		_jz_display(l + 0.15, r - 0.15, head, top, pale, frame, Color("#788982") if not inner else Color("#8e8e81"),
				Color("#aab6a7") if not inner else Color("#d1ad83"), 2, 1 if inner else -1,
				["foto", "ksiazki", "herbata", "kwiaty"][i], 121 + i)
		_jz_word(["FOTO", "KSIĄŻKI", "HERBATY", "KWIATY"][i], (l + r) * 0.5, head - 0.72, -0.080, 2.9, 0.40, Color("#f4ead2"))
		_kquad(l, l + 0.15, base, top, 0.0, pale)
		_kquad(r - 0.15, r, base, top, 0.0, pale)
		_kquad(l + 0.06, l + 0.15, g + 0.20, head, 0.06, trim)
		_kquad(r - 0.15, r - 0.06, g + 0.20, head, 0.06, trim)
		if inner:
			_jz_crown(l + 0.17, r - 0.17, head + 0.06, 0.66, trim)
		else:
			kit_ledge(l, r, head + 0.18, 0.15, trim, 0.19)
	_jz_portal(13.42, 16.52, g + 3.11, 1.55, top, -2.30, stone, Color("#c7aa7a"),
			Color("#b98a4c"), Color("#a87638"), Color("#eda75b"))
	# The leaves stand inside the ochre vault, so the arch stays ochre round them.
	_kquad(14.17, 15.77, _jz_threshold(13.42, 16.52) + 0.03, g + 2.86, -2.19, Color("#3d3a34"))
	_kquad(14.94, 15.00, _jz_threshold(13.42, 16.52) + 0.03, g + 2.86, -2.16, Color("#8b6a3c"))
	_jz_crest(14.97, g + 4.88, trim)
	_jz_address("51", 17.59, g + 2.13, 0.31)
	_jz_flag(13.25, g + 2.98)


## A shallow segmental hood takes the softened stone moulding above each tall inner shop.
func _jz_crown(l: float, r: float, y: float, rise: float, stone: Color) -> void:
	var p := Vector2(l, y + 0.22)
	var mid := (l + r) * 0.5
	for i in range(1, 9):
		var t := i / 8.0
		var q := Vector2(lerpf(l, r, t), y + 0.22 + sin(PI * t) * rise)
		_ktrap(p.x, y, p.y - 0.052, q.x, y, q.y - 0.052, 0.068, stone.darkened(0.064))
		_ktrap(p.x, p.y - 0.052, p.y + 0.058, q.x, q.y - 0.052, q.y + 0.058, 0.149, stone)
		p = q
	_kquad(mid - 0.075, mid + 0.075, y, y + 0.11, 0.112, stone.lightened(0.08))


## One pale fan over the arch, its ribs spread from the shield in the middle.
func _jz_crest(u: float, y: float, stone: Color) -> void:
	var prev := Vector2(u - 1.50, y + 0.10)
	for i in range(1, 11):
		var t := i / 10.0
		var x := u + lerpf(-1.50, 1.50, t)
		var p := Vector2(x, y + 0.10 + 0.60 * sin(PI * t))
		_ktrap(prev.x, y, prev.y, p.x, y, p.y, 0.19, stone if i % 2 == 0 else stone.darkened(0.16))
		_ktrap(prev.x, prev.y - 0.07, prev.y + 0.03, p.x, p.y - 0.07, p.y + 0.03, 0.25, stone.lightened(0.10))
		prev = p
	_ktrap(u - 0.27, y + 0.10, y + 0.56, u + 0.27, y + 0.10, y + 0.56, 0.28, stone)
	_ktri(u - 0.27, y + 0.10, u + 0.27, y + 0.10, u, y - 0.16, 0.28, stone)
	_ktri(u - 0.17, y + 0.42, u + 0.17, y + 0.42, u, y + 0.02, 0.31, stone.darkened(0.28))


## Two folded ribbons make the flag visible from the two approaches.
func _jz_flag(u: float, y: float) -> void:
	_mode = M_STONE
	_beam(_jz_point(u, y, 0.17), _jz_point(u - 0.37, y + 0.42, 0.97), 0.044, Color("#575953"))
	for i in 3:
		var a := float(i) * 0.33
		var b := float(i + 1) * 0.33
		for stripe in 2:
			var drop := 0.19 * stripe
			var p := _jz_point(u - 0.29 - a * 0.69, y + 0.35 - a * 0.28 - drop, 0.79 + (i % 2) * 0.10)
			var q := _jz_point(u - 0.29 - b * 0.69, y + 0.35 - b * 0.28 - drop, 0.79 + ((i + 1) % 2) * 0.10)
			var col := Color("#eee6d6") if stripe == 0 else Color("#ae313d")
			var n := (q - p).cross(Vector3.DOWN).normalized()
			_quad(p, q, q + Vector3.DOWN * 0.19, p + Vector3.DOWN * 0.19, n, col)


## Two shallow bows and a grouped first tier, with columns standing clear of the dark shafts.
func _jz_51_first(width: float, pale: Color, trim: Color) -> void:
	var g := _g
	for row: Vector2 in [Vector2(3.38, 2.08), Vector2(9.57, 1.88), Vector2(14.97, 1.26),
			Vector2(20.61, 1.82), Vector2(26.44, 1.82)]:
		var outer := row.x < 5.0 or row.x > 24.0
		kit_face(0.67 if outer else 0.08)
		if outer:
			_jz_bay(row.x, 5.54, 10.13, row.y, 0.67, pale.lightened(0.04), [5.93], 2.65, row.y * 0.51)
			kit_face(0.67)
		else:
			kit_casement(row.x, g + 5.87, 2.58, row.y, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
		for dx: float in [-0.57, 0.57]:
			var x := row.x + dx * row.y
			var centre := _w(x, _face + 0.125)
			_prism(_circle(centre, 0.092, 6), g + 5.83, g + 8.58, trim, MH_CLEAR, M_STONE)
			_kbox(x - 0.13, x + 0.13, _face + 0.071, _face + 0.276, g + 8.56, g + 8.72, trim)
		kit_face(0.0)
		if outer:
			_jz_bowed_rail(row.x, g + 5.67, row.y + 0.13, 1.22, trim)
	kit_ledge(0.0, width, g + 9.31, 0.19, pale, 0.09)


## Ochre ashlar wraps the stone entry and five separate black panels of one lease.
## The chain supplies its own shop in the surveyed 2.5–9.53 m span.
func _jz_53_ground(width: float, trim: Color) -> void:
	var g := _g
	var top := g + 4.0
	var ochre := Color("#c5a979")
	var base := Color("#8a8170")
	var frame := Color("#252c2c")
	_jz_53_pier(0.0, 0.46, top, ochre, base)
	_jz_display(0.46, 2.14, g + 3.00, top, ochre, frame, Color("#798b79"),
			Color("#b2c09a"), 1, -1, "spozywczy", 53)
	_kquad(0.51, 2.09, g + 2.53, g + 2.94, -0.022, Color("#448b48"))
	# The chain row dresses its surveyed wall with a sign. Match its low glass
	# line and put a leaf below the chain door position at u 6.04.
	var last_frog := 2.14
	for shop: Vector3 in [Vector3(2.75, 4.75, -1), Vector3(5.29, 6.79, 0), Vector3(7.13, 9.42, -1)]:
		_jz_53_pier(last_frog, shop.x, top, ochre, base)
		_jz_display(shop.x, shop.y, g + 2.66, top, ochre, frame, Color("#788978"),
				Color("#b5bf99"), 1, int(shop.z), "spozywczy", 95)
		if shop.z < 0.0:
			_kquad(shop.x + 0.08, shop.y - 0.08, g + 2.17, g + 2.60, -0.020, Color("#46894a"))
		last_frog = shop.y
	_jz_53_pier(last_frog, 10.77, top, ochre, base)
	_kquad(9.62, 10.53, g + 0.37, g + 2.96, 0.091, Color("#397a46"))
	_kquad(9.70, 10.45, g + 2.51, g + 2.87, 0.127, Color("#50974f"))
	_jz_portal(10.77, 13.23, g + 2.33, 1.23, top, -0.56, ochre, trim,
			ochre.darkened(0.15), Color("#313638"), MH_CLEAR)
	_jz_address("53", 10.36, g + 3.21)
	var spans := [Vector2(14.12, 15.61), Vector2(16.75, 18.27), Vector2(19.02, 20.94),
			Vector2(22.02, 23.53), Vector2(27.17, 28.74)]
	var last := 13.23
	for i in spans.size():
		var bay: Vector2 = spans[i]
		_jz_53_pier(last, bay.x, top, ochre, base)
		_jz_display(bay.x, bay.y, g + 3.15, top, ochre, frame, Color("#52615f"),
				Color("#9bada6"), 1, 0 if i == 2 else -1, "", 151 + i)
		var u := (bay.x + bay.y) * 0.5
		if i != 2:
			_jz_packs(bay, _jz_threshold(bay.x, bay.y) + 0.27, i)
		var width_sign := bay.y - bay.x - 0.14
		_kquad(bay.x + 0.045, bay.y - 0.045, g + 1.96, g + 3.18, -0.034, Color("#242b31"))
		if i == 2:
			_jz_word("SZCZYT", u, g + 2.64, 0.012, width_sign, 0.42, Color("#f2f2e6"))
			_jz_word("I SPÓŁKA", u, g + 2.11, 0.012, width_sign, 0.34, Color("#d8dc62"))
		elif i % 2 == 0:
			_jz_ridge_logo(u, g + 2.52, width_sign * 0.48, -0.005, 2.1)
		else:
			for line in 3:
				_kquad(bay.x + 0.20, bay.x + 0.20 + width_sign * (0.72 - 0.16 * line), g + 2.86 - line * 0.24,
						g + 2.94 - line * 0.24, -0.005, Color("#f2f2e6") if line > 0 else Color("#d8dc62"))
		last = bay.y
	_jz_53_pier(last, width, top, ochre, base)
	_kbox(25.28, 25.40, 0.03, 0.15, g + 0.1, g + 10.4, Color("#9aa0a2"))  # the zinc downpipe before the last bay
	kit_balcony_run(9.94, 14.06, g + 4.51, Rail.STONE_BALUSTERS, trim, trim, 1.01)
	for u: float in [10.36, 13.63]:
		_jz_console(u, g + 4.32, 0.36, 0.79, 0.54, trim, 3)


## Low rock-faced courses in two close ochres, each stone its own length and a few centimetres proud.
func _jz_53_pier(l: float, r: float, top: float, stone: Color, plinth: Color) -> void:
	var low := _jz_threshold(l, r) + 0.32
	_kquad(l, r, _g - 0.8, low, 0.0, plinth)
	_kquad(l, r, low, top, 0.002, stone.darkened(0.17))
	var courses := maxi(1, roundi((top - low) / 0.37))
	var h := (top - low) / courses
	for row in courses:
		var u := l
		var i := 0
		while u < r - 0.01:
			var seed := posmod(41 * row + 23 * i + roundi(l * 13.0), 11)
			var end := minf(r, u + 0.52 + seed * 0.07)
			if r - end < 0.30:
				end = r
			var col := stone.darkened([0.0, 0.055, 0.02, 0.085][seed % 4])
			_kquad(u + 0.014, end - 0.014, low + row * h + 0.014, low + (row + 1) * h - 0.014, 0.022 + 0.001 * (seed % 5), col)
			u = end
			i += 1


## A shelf of angular walking packs and their compression straps fills the lower black bays.
func _jz_packs(span: Vector2, y: float, seed: int) -> void:
	var u := (span.x + span.y) * 0.5
	_kquad(span.x + 0.06, span.y - 0.06, y, y + 1.38, -0.29, Color("#30393c"), M_STONE_LIT)
	for i in 2:
		var shelf := y + i * 0.63
		var x := u + (i - 0.5) * 0.61
		var cloth := Color(["#8c704a", "#587677", "#59604f", "#9b6750"][(seed + i) % 4])
		_kquad(span.x + 0.09, span.y - 0.09, shelf, shelf + 0.055, -0.12, Color("#777a70"))
		_kbox(x - 0.21, x + 0.21, -0.26, -0.145, shelf + 0.055, shelf + 0.48, cloth)
		_ktrap(x - 0.21, shelf + 0.47, shelf + 0.49, x + 0.21, shelf + 0.47, shelf + 0.49, -0.099, cloth.lightened(0.22))
		for dx: float in [-0.12, 0.12]:
			_kquad(x + dx - 0.018, x + dx + 0.018, shelf + 0.085, shelf + 0.43,
					-0.10, cloth.darkened(0.43))


## Two broken ridges make an original mountain mark above the small shop name.
func _jz_ridge_logo(u: float, y: float, w: float, v: float, tall := 1.0) -> void:
	var ink := Color("#eeeadd")
	for side: float in [-1.0, 1.0]:
		_ktri(u, y - 0.13 * tall, u + side * w, y + 0.16 * tall, u + side * w * 0.40, y - 0.10 * tall, v, ink)
	_ktri(u - w * 0.32, y + 0.02 * tall, u, y + 0.22 * tall, u + w * 0.32, y + 0.02 * tall, v, ink)


# --- numbers 63 and 61, round one glazed court ----------------------------------------------------

## Build the heavy bed joints as shallow stone courses, with a pared underside for grazing views.
func _jz_ashlar(l: float, r: float, bottom: float, top: float, pitch: float, wall: Color) -> void:
	if r - l < 0.04 or top - bottom < 0.04:
		return
	var kit := MeasuredGroundKit.on(self)
	var y := top
	while y > bottom + 0.055:
		var bed := maxf(y - pitch, bottom)
		_kquad(l, r, bed + 0.035, y, 0.055, wall)
		kit._gf_shelf(l, r, 0.0, 0.055, bed, 0.035, wall.darkened(0.20), false)
		y = bed
	# A single stone arris closes the courses where they turn into the reveal.
	kit._gf_side(l, 0.0, 0.055, y + 0.035, top, -1.0, wall.darkened(0.08))
	kit._gf_side(r, 0.0, 0.055, y + 0.035, top, 1.0, wall.darkened(0.08))


## Leave the skirting on the pavement and dress only the masonry between the apertures.
func _jz_ashlar_pier(l: float, r: float, top: float, pitch: float, wall: Color, plinth: Color) -> void:
	var base := _jz_threshold(l, r) + 0.52
	_kquad(l, r, _g - 0.8, base, 0.0, plinth)
	_kquad(l, r, base, top, 0.0, wall.darkened(0.16))
	_jz_ashlar(l, r, base, top, pitch, wall)


## Cut the circular light through a square of ochre wall. Facets on the throat make the pale ring
## read as a moulding on the slant. The little blind panel below is separate from the oculus.
func _jz_oculus(u: float, top: float, wall: Color, plinth: Color, pale: Color) -> void:
	var y := _g + 2.64
	var half := 0.64
	var base := _jz_threshold(u - half, u + half) + 0.52
	_kquad(u - half, u + half, _g - 0.8, base, 0.0, plinth)
	_kquad(u - half, u + half, base, y - half, 0.0, wall)
	_kquad(u - half, u + half, y + half, top, 0.0, wall)
	_jz_ashlar(u - half, u + half, base, y - half, 0.46, wall)
	_jz_ashlar(u - half, u + half, y + half, top, 0.46, wall)
	_kquad(u - 0.31, u + 0.31, base, y - 0.77, 0.077, pale.darkened(0.21))
	_kquad(u - 0.23, u + 0.23, base + 0.03, y - 0.84, 0.109, Color("#675c50"))
	var normal := Vector3(_b.x, 0.0, _b.y)
	for i in 12:
		var a := Vector2.from_angle(TAU * (i + 0.5) / 12.0)
		var b := Vector2.from_angle(TAU * (i + 1.5) / 12.0)
		var sa := a * half / maxf(absf(a.x), absf(a.y))
		var sb := b * half / maxf(absf(b.x), absf(b.y))
		var bevel := (a + b).normalized()
		_quad(_jz_point(u + sa.x, y + sa.y, 0.0), _jz_point(u + sb.x, y + sb.y, 0.0),
				_jz_point(u + b.x * 0.53, y + b.y * 0.53, 0.0),
				_jz_point(u + a.x * 0.53, y + a.y * 0.53, 0.0), normal, wall)
		_quad(_jz_point(u + a.x * 0.53, y + a.y * 0.53, 0.0),
				_jz_point(u + b.x * 0.53, y + b.y * 0.53, 0.0),
				_jz_point(u + b.x * 0.38, y + b.y * 0.38, 0.093),
				_jz_point(u + a.x * 0.38, y + a.y * 0.38, 0.093),
				Vector3(_b.x + _a.x * bevel.x, bevel.y, _b.y + _a.y * bevel.x).normalized(), pale)
		_quad(_jz_point(u + a.x * 0.38, y + a.y * 0.38, 0.093),
				_jz_point(u + b.x * 0.38, y + b.y * 0.38, 0.093),
				_jz_point(u + b.x * 0.38, y + b.y * 0.38, -0.19),
				_jz_point(u + a.x * 0.38, y + a.y * 0.38, -0.19),
				Vector3(-_a.x * bevel.x, -bevel.y, -_a.y * bevel.x), pale.darkened(0.30))
		_ktri(u, y, u + a.x * 0.38, y + a.y * 0.38, u + b.x * 0.38, y + b.y * 0.38,
				-0.19, Color("#73898d") if bevel.y > 0.0 else Color("#424c4a"))
	_kquad(u - 0.042, u + 0.042, y - 0.36, y + 0.36, -0.148, Color("#60584c"))


## Narrow leases share the old masonry. The display list follows the photo metres from east to west.
func _jz_55_ground(width: float, stone: Color) -> void:
	var g := _g
	var wall := Color("#dbb26e")
	var base := Color("#937466")
	var frame := Color("#443b31")
	var top := g + 4.16
	var last := 0.0
	var rows: Array[Array] = [
		[1.5, 3.5, "kwiaty", "#9aa08a"], [6.0, 8.5, "foto", "#a89c88"],
		[9.86, 11.14, "oculus"], [12.0, 14.0, "herbata", "#a39a86"],
		[15.36, 16.64, "oculus"], [17.5, 20.0, "gate"],
		[21.86, 23.14, "oculus"], [24.5, 26.1, "moda", "#a89980"],
		[26.86, 28.14, "oculus"], [29.5, 31.5, "ksiazki", "#ab997d"],
		[34.5, 36.0, "office", "#9b9d90"],
	]
	for row: Array in rows:
		var l: float = row[0]
		var r: float = row[1]
		var kind: String = row[2]
		_jz_ashlar_pier(last, l, top, 0.46, wall, base)
		match kind:
			"oculus":
				_jz_oculus((l + r) * 0.5, top, wall, base, stone)
			"gate":
				_jz_portal(l, r, g + 2.61, 1.15, top, -1.05, wall, stone,
						Color("#a08565"), Color("#574132"), Color("#cfa879"), 0.096, 0.23)
				_jz_address("55", l - 0.41, g + 2.05)
			_:
				var head := g + (3.05 if kind in ["moda", "ksiazki", "office"] else 3.34)
				var leaf := 0 if kind == "office" else -1
				var trade := kind if JZ_BLOCKS.has(kind) else ""
				_jz_display(l, r, head, top, wall, frame, Color(row[3]), Color("#b6a98b"),
						2 if r - l > 1.9 else 1, leaf, trade, int(l * 10), base)
				_jz_ashlar(l, r, head, top, 0.46, wall)
		last = r
	_jz_ashlar_pier(last, width, top, 0.46, wall, base)
	kit_ledge(0.0, width, top + 0.18, 0.22, stone, 0.23)
	kit_balcony_run(13.0, 24.4, g + 4.56, Rail.PICKETS, Color("#292a28"), stone.darkened(0.11), 1.02)
	for u: float in [13.65, 16.72, 20.78, 23.74]:
		_jz_console(u, g + 4.39, 0.28, 0.74, 0.32, stone, 2)
	_kbox(24.06, 26.54, 0.052, 0.095, g + 3.18, g + 3.82, Color("#e4e0d3"), M_STONE_LIT)
	_jz_word("SZYK Z ALEJ", 25.30, g + 3.36, 0.106, 2.23, 0.31, Color("#292c31"), M_STONE)
	_kbox(29.02, 31.98, 0.052, 0.078, g + 3.20, g + 3.80, Color("#ece6d4"), M_STONE_LIT)
	_jz_word("KSIĄŻKOLĄD", 30.50, g + 3.31, 0.094, 2.78, 0.37, Color("#245a98"), M_STONE)
	_kquad(31.96, 32.14, g + 3.31, g + 3.62, 0.081, Color("#dcb351"))
	_kbox(33.73, 36.41, 0.052, 0.095, g + 3.18, g + 3.82, Color("#e5e2d9"), M_STONE_LIT)
	_jz_word("W PUNKT", 35.07, g + 3.33, 0.106, 2.40, 0.37, Color("#304f80"), M_STONE)


## Each projecting bay stands on two stepped brick corbels, with a dark hollow between them.
func _jz_57_bracket(u: float, y: float, red: Color) -> void:
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var c := u + side * (2.42 - 0.13 * i)
			_kbox(c - 0.38, c + 0.38, 0.0, 1.0 - 0.33 * i, y - 0.30 * (i + 1), y - 0.30 * i, red.darkened(0.10 * i))
	_quad(_jz_point(u - 2.8, y, 0.03), _jz_point(u + 2.8, y, 0.03), _jz_point(u + 2.8, y, 1.0), _jz_point(u - 2.8, y, 1.0),
			Vector3.DOWN, red.darkened(0.62))
	_kquad(u - 2.0, u + 2.0, y - 0.46, y, 0.055, red.darkened(0.48))


## Cream stone to the height of a hand over the doors, the red wall above it (photos of 2022).
func _jz_57_pier(l: float, r: float, top: float, red: Color, base: Color) -> void:
	_jz_course_pier(l, r, _g + 2.34, base.lightened(0.10), base, 0.48)
	_kquad(l, r, _g + 2.34, top, 0.0, red)


## The reopened frontage takes its barred openings from 2022. The gate and bakery are the
## only large cuts in the red band, and the pointed masonry over the gate stays below the sashes.
func _jz_57_ground(width: float, red: Color) -> void:
	var g := _g
	var top := g + 3.60
	var base := Color("#cdbd9a")
	var frame := Color("#453a33")
	var units: Array[Dictionary] = [
		{"at": 2.0, "w": 0.92, "k": "window"}, {"at": 4.25, "w": 0.86, "k": "window"},
		{"at": 7.18, "w": 0.85, "k": "window"}, {"at": 10.36, "w": 0.96, "k": "window"},
		{"at": 13.15, "w": 0.91, "k": "window"},
	]
	var levels: Array[float] = []
	for unit: Dictionary in units:
		var u: float = unit.at
		var half: float = unit.w * 0.5
		levels.append(_jz_threshold(u - half, u + half))
		unit.at = u - 0.13
		unit.merge({"sill": 0.61, "paint": "#d8d0bb", "grille": true, "arch": false, "transom": false})
	units.insert(2, {"at": 5.57, "w": 1.06, "k": "door"})  # the left stair's own door, under its hood
	levels.insert(2, _jz_threshold(5.17, 6.23))
	var spec := {"kit": "kamienica", "units": units, "stone": base.lightened(0.10), "base": base.lightened(0.10), "plinth": base, "seed": 57}
	MeasuredGroundKit.on(self).kit_ground_row(0.13, 14.68, g - 0.8, g + 3.57, levels, spec)
	_jz_57_pier(0.0, 0.13, top, red, base)
	_kquad(0.0, 14.68, g + 2.72, top, 0.030, red)
	for u: float in [0.85, 3.12, 8.74, 11.8, 14.15]:  # cellar vents in the smooth cream stone
		_kquad(u - 0.24, u + 0.24, _jz_threshold(u - 0.24, u + 0.24) + 0.22, _jz_threshold(u - 0.24, u + 0.24) + 0.48, 0.072, Color("#5b5349"))
	for y: float in [1.18, 1.72, 2.26]:
		_kquad(0.0, 5.10, g + y, g + y + 0.028, 0.030, base.darkened(0.16))
		_kquad(6.30, 14.68, g + y, g + y + 0.028, 0.030, base.darkened(0.16))
	_jz_portal(14.68, 18.35, g + 2.21, 1.20, top, -0.94, red, red.lightened(0.18),
			Color("#a37a66"), Color("#695044"), Color("#c59b6e"))
	var crown := red.lightened(0.42)
	_ktrap(14.24, g + 3.16, g + 3.44, 16.515, g + 4.26, g + 4.62, 0.228, crown)
	_ktrap(16.515, g + 4.26, g + 4.62, 18.79, g + 3.16, g + 3.44, 0.228, crown)
	_ktrap(14.48, g + 3.02, g + 3.16, 16.515, g + 4.06, g + 4.26, 0.088, red.darkened(0.11))
	_ktrap(16.515, g + 4.06, g + 4.26, 18.55, g + 3.02, g + 3.16, 0.088, red.darkened(0.11))
	_jz_address("57", 18.85, g + 1.95)
	var last := 18.35
	var shops := [Vector2(19.65, 21.48), Vector2(22.33, 24.37), Vector2(24.73, 27.61),
			Vector2(28.32, 30.25), Vector2(30.75, 32.28)]
	for i in shops.size():
		var span: Vector2 = shops[i]
		_jz_57_pier(last, span.x, top, red, base)
		_jz_display(span.x, span.y, g + 2.66, top, red, frame, Color("#9e8975"), Color("#ccb488"),
				2 if i == 2 else 1, 0 if i == 2 else -1, "piekarnia", 57 + i, base)
		last = span.y
	_jz_57_pier(last, width, top, red, base)
	for u: float in [5.7, 26.4]:
		_jz_57_bracket(u, top, red.lightened(0.12))
	var cloth := Color("#323736")
	kit_sloped_canopy(22.15, 28.18, g + 2.84, 0.81, cloth, red)
	_kbox(22.15, 28.18, 0.80, 0.84, g + 2.41, g + 2.84, cloth)
	_jz_word("EKSPRES PO BUŁKI", 25.38, g + 2.47, 0.85, 4.49, 0.31, Color("#eee3ca"))
	_kquad(22.44, 22.78, g + 2.48, g + 2.75, 0.876, Color("#b95243"))


## The 24-hour shop gets the only bright graphics on No. 59. Set the stickers at the sash,
## where either driving direction can see them without losing the warm stock behind.
func _jz_59_ground(width: float) -> void:
	var g := _g
	var wall := Color("#dbdbd0")
	var base := Color("#77786d")
	var frame := Color("#464744")
	var top := g + 3.81
	var last := 0.0
	var spans := [Vector2(3.0, 7.5), Vector2(8.5, 13.5), Vector2(15.5, 17.5),
			Vector2(18.0, 21.5), Vector2(23.5, 26.0), Vector2(28.0, 32.0)]
	for i in spans.size():
		var span: Vector2 = spans[i]
		_jz_course_pier(last, span.x, top, wall, base, 0.55)
		if i == 3:
			_jz_portal(span.x, span.y, g + 2.34, 1.29, top, -0.72, wall, JZ_TRIM,
					Color("#aba591"), Color("#48433d"), Color("#b5a080"), 0.121, 0.26)
			_jz_address("59", 22.23, g + 2.48)
		elif i == 4:
			_jz_course_pier(span.x, span.y, top, wall, base, 0.55)
			for u: float in [24.05, 25.45]:
				_jz_picture(u, g + 0.73, 0.98, 1.69, frame)
		else:
			var lining := Color("#636f63") if i == 2 else Color("#a2967a")
			var trade := "spozywczy" if i < 2 else ("ksiazki" if i == 5 else "")
			_jz_display(span.x, span.y, g + 2.94, top, wall, frame, lining, Color("#bdac89"),
					3 if i < 2 else 2, 1 if i == 1 else -1, trade, 59 + i, base)
		last = span.y
	_jz_course_pier(last, width, top, wall, base, 0.55)
	var low := _jz_threshold(15.5, 17.5) + 0.18
	for u: float in [15.73, 16.03, 16.33, 16.67, 16.97, 17.27]:
		_kquad(u - 0.032, u + 0.032, low, g + 2.76, -0.012, frame)
	_kquad(15.55, 17.45, low + 1.15, low + 1.23, 0.008, frame)
	_kquad(8.58, 9.98, g + 1.10, g + 1.83, -0.028, Color("#bdc65e"), M_STONE_LIT)
	_jz_word("24H", 9.28, g + 1.23, -0.006, 1.21, 0.40, Color("#303a25"), M_STONE)
	_kquad(12.00, 13.40, g + 1.10, g + 1.83, -0.028, Color("#647c40"))
	_jz_word("24H", 12.70, g + 1.23, -0.006, 1.21, 0.40, Color("#e5e879"))
	kit_ledge(0.0, width, top + 0.11, 0.17, wall.lightened(0.12), 0.10)
	var iron := Color("#333330")
	kit_balcony_run(17.55, 21.95, g + 4.62, Rail.IRON, iron, JZ_TRIM.darkened(0.13), 0.84)
	var count := 13
	for i in count:
		var a := lerpf(17.60, 21.90, float(i) / count)
		var b := lerpf(17.60, 21.90, float(i + 1) / count)
		_ktrap(a, g + 4.87, g + 4.93, b, g + 5.28, g + 5.34, 0.822, iron)
		_ktrap(a, g + 5.28, g + 5.34, b, g + 4.87, g + 4.93, 0.798, iron)
	for end: float in [17.55, 21.95]:  # bars at both ends, or the handrail alone runs off into the air
		var normal := -_a if end < 20.0 else _a
		_wall(_w(end, 0.01), _w(end, 0.85), g + 4.72, g + 4.765, normal, iron)
		for v: float in [0.22, 0.43, 0.64]:
			_wall(_w(end, v - 0.019), _w(end, v + 0.019), g + 4.765, g + 5.52, normal, iron)
	for u: float in [18.18, 21.32]:
		_jz_console(u, g + 4.45, 0.29, 0.67, 0.48, JZ_TRIM, 2)


## Stacked opaque papers distinguish the street's picture cases from the adjoining shop glass.
func _jz_picture(u: float, y: float, width: float, height: float, frame: Color) -> void:
	var l := u - width * 0.5
	var r := u + width * 0.5
	_kbox(l, r, 0.035, 0.085, y, y + height, frame)
	_kquad(l + 0.07, r - 0.07, y + 0.07, y + height - 0.07, 0.116, Color("#c6c1ae"))
	_kquad(l + 0.13, r - 0.13, y + 0.42, y + height - 0.16, 0.144, Color("#6e8586"))
	_ktri(l + 0.13, y + 0.42, r - 0.13, y + 0.42, u + 0.19, y + 1.40, 0.175, Color("#b1a597"))
	_kquad(l + 0.13, r - 0.27, y + 0.22, y + 0.29, 0.15, frame)


## Dark glass and a copper fascia identify the narrow lounge on No. 61. Keep the traffic side of
## the lounge room dim, with a roof strip and a warm rear partition visible through the frame.
func _jz_61_ground(width: float) -> void:
	var g := _g
	var top := g + 4.3
	var wall := Color("#d6dbd5")
	var base := Color("#8d9189")
	var frame := Color("#4e4437")
	var last := 0.0
	var spans := [Vector2(1.45, 3.25), Vector2(4.73, 6.47), Vector2(8.0, 10.0),
			Vector2(11.45, 13.04), Vector2(15.0, 18.0)]
	for i in spans.size():
		var span: Vector2 = spans[i]
		_jz_course_pier(last, span.x, top, wall, base, 0.60)
		_jz_display(span.x, span.y, g + 2.94, top, wall, frame,
				Color("#8a5c36") if i >= 2 else Color("#a8926e"), Color("#e0a860"),
				1 if i == 3 else 2, 0 if i == 3 else -1, ["antyki", "antyki", "kawa", "", "kawa"][i], 61 + i, base)
		# The honey joinery is what this house is known by: a broad frame, one post, one transom.
		var honey := Color("#c48f4e")
		var low := _jz_threshold(span.x, span.y) + 0.06
		for x: float in [span.x, span.y - 0.17]:
			_kquad(x, x + 0.17, low, g + 2.94, -0.055, honey)
		_kquad(span.x + 0.17, span.y - 0.17, g + 2.77, g + 2.94, -0.056, honey)
		_kquad(span.x + 0.17, span.y - 0.17, g + 2.14, g + 2.27, -0.085, honey)
		if i != 3:
			_kquad((span.x + span.y) * 0.5 - 0.075, (span.x + span.y) * 0.5 + 0.075, low, g + 2.77, -0.040, honey)
		last = span.y
	_jz_course_pier(last, width, top, wall, base, 0.60)
	_kbox(10.55, 14.10, 0.0, 0.13, g + 3.02, g + 4.16, Color("#b8744a"), M_STONE_LIT)
	_jz_word("DYMEK", 12.32, g + 3.58, 0.155, 2.30, 0.46, Color("#2e2018"), M_STONE)
	_jz_word("W ALEJACH", 12.32, g + 3.12, 0.155, 3.00, 0.36, Color("#2e2018"), M_STONE)
	kit_ledge(0.0, width, g + 4.30, 0.17, JZ_TRIM, 0.17)
	kit_ledge(0.0, width, g + 8.20, 0.22, JZ_TRIM, 0.16)
	# The rain pipe marks the joint between the cool plaster and the ivory corner house.
	_kbox(width - 0.27, width - 0.13, 0.20, 0.34, _jz_threshold(width - 0.27, width - 0.13), g + 19.3, Color("#4d5253"))


## Both sides of the projecting green café disc show the same original star, above head height.
func _jz_63_blade(u: float, y: float) -> void:
	var v := 0.59
	var unit := Vector3(_a.x, 0.0, _a.y)
	var green := Color("#388052")
	var radius := 0.37
	_kbox(u - 0.036, u + 0.036, 0.015, v - radius + 0.04, y - 0.043, y + 0.043, JZ_IRON)
	for side: float in [-1.0, 1.0]:
		var x := u + side * 0.04
		for i in 10:
			var a := Vector2.from_angle(TAU * i / 10.0)
			var b := Vector2.from_angle(TAU * (i + 1) / 10.0)
			_tri(_jz_point(x, y, v), _jz_point(x, y + a.y * radius, v + a.x * radius),
					_jz_point(x, y + b.y * radius, v + b.x * radius), unit * side, green, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, y - _g)
			if side < 0.0:
				_quad(_jz_point(x, y + a.y * radius, v + a.x * radius),
						_jz_point(x, y + b.y * radius, v + b.x * radius),
						_jz_point(u + 0.04, y + b.y * radius, v + b.x * radius),
						_jz_point(u + 0.04, y + a.y * radius, v + a.x * radius),
						Vector3(_b.x * (a.x + b.x), a.y + b.y, _b.y * (a.x + b.x)).normalized(), green.darkened(0.25))
			var p := Vector2.from_angle(TAU * i / 10.0 + PI * 0.5) * (0.25 if i % 2 == 0 else 0.105)
			var q := Vector2.from_angle(TAU * (i + 1) / 10.0 + PI * 0.5) * (0.105 if i % 2 == 0 else 0.25)
			_mode = M_STONE_LIT
			_tri(_jz_point(x + side * 0.009, y, v),
					_jz_point(x + side * 0.009, y + p.y, v + p.x),
					_jz_point(x + side * 0.009, y + q.y, v + q.x), unit * side, Color("#e7ead3"),
					Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, y - _g)
			_mode = M_STONE


## No. 63's chain is a sign-only fit. Give it matching masonry and a door under the chain's own
## centre, then continue the individual bays to the two coffee windows at the corner.
func _jz_63_ground(width: float) -> void:
	var g := _g
	var top := g + 4.60
	var wall := Color("#e0dfd4")
	var base := Color("#71736b")
	var frame := Color("#373e3b")
	var last := 0.0
	var spans := [Vector2(1.0, 3.0), Vector2(4.0, 6.0), Vector2(6.5, 8.0),
			Vector2(8.26, 10.18), Vector2(10.62, 13.10), Vector2(13.43, 14.86), Vector2(15.7, 17.0),
			Vector2(17.5, 20.0), Vector2(21.0, 23.5)]
	for i in spans.size():
		var span: Vector2 = spans[i]
		var coffee := i >= 7
		var chain := i in [3, 4, 5]
		_jz_ashlar_pier(last, span.x, top, 0.46, wall, base)
		var head := g + (2.80 if chain else 3.20)
		var lining := Color("#c5a177") if coffee else (Color("#91a083") if chain else Color("#788a92"))
		var trade := "kawa" if coffee else ("spozywczy" if chain else "")
		var lamp := Color("#e8b780") if coffee else Color("#b5b498")
		_jz_display(span.x, span.y, head, top, wall, frame, lining, lamp,
				1, 0 if i == 4 else -1, trade, 63 + i, base)
		if not chain:
			_jz_ashlar(span.x, span.y, g + 3.96 if coffee else head, top, 0.46, wall)
		if i < 3:
			_kquad(span.x + 0.11, span.y - 0.11, g + 0.52, g + 1.66, -0.044, Color("#3f78a6"))
			for y: float in [0.74, 1.28]:
				_kquad(span.x + 0.11, span.y - 0.11, g + y, g + y + 0.14, -0.018, Color("#c3d3dc"))
		last = span.y
	_jz_ashlar_pier(last, width, top, 0.46, wall, base)
	_kquad(17.21, 23.74, g + 3.37, g + 3.95, 0.086, Color("#5b544a"))
	_jz_word("KAWA Z GWIAZDĄ", 20.47, g + 3.50, 0.117, 6.0, 0.44, Color("#fff2d6"), M_STONE_LIT)
	_jz_63_blade(width - 0.36, g + 3.23)
	kit_ledge(0.0, width, g + 4.60, 0.21, JZ_TRIM, 0.21)
	kit_ledge(0.0, width, g + 7.43, 0.20, JZ_TRIM, 0.29)
	_kquad(0.0, width, g + 6.96, g + 7.25, 0.085, Color("#8f8c80"))  # the dark behind the dentils
	for i in floori(width / 0.72):
		var u := 0.42 + i * 0.72
		_kbox(u - 0.15, u + 0.15, 0.0, 0.20, g + 7.00, g + 7.23, JZ_TRIM.darkened(0.08))


## The corner café goes on round to Emilii Plater with its own two openings and the same name.
func _jz_63_return(wall: Color) -> void:
	var g := _g
	var top := g + 4.60
	var base := Color("#71736b")
	_jz_ashlar_pier(0.0, 0.78, top, 0.46, wall, base)
	_jz_display(0.78, 3.29, g + 3.14, top, wall, Color("#332f2c"), Color("#aa927a"),
			Color("#d2b084"), 2, -1, "kawa", 63, base)
	_jz_ashlar_pier(3.29, 4.06, top, 0.46, wall, base)
	_jz_display(4.06, 6.86, g + 3.14, top, wall, Color("#332f2c"), Color("#a6917e"),
			Color("#ccb08a"), 2, 0, "kawa", 64, base)
	_jz_ashlar_pier(6.86, 7.42, top, 0.46, wall, base)
	_kbox(0.61, 7.01, 0.012, 0.078, g + 3.30, g + 3.93, Color("#5b544a"))
	_jz_word("KAWA Z GWIAZDĄ", 3.81, g + 3.43, 0.109, 5.9, 0.42, Color("#fff2d6"))  # one café, both sides of the corner


func _build_jerozolimskie_61(_site: Dictionary) -> void:
	_lamp_floor = 6.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var whole := PackedVector2Array([_jz(409.8, 15.6), _jz(453.4, 15.6), _jz(453.1, 50.0), _jz(409.8, 49.8)])
	_g = _ground_under(whole)
	var g := _g
	var front63 := _jz_box(409.8, 434.4, 15.5, 29.6)
	var front61 := _jz_box(434.4, 453.5, 15.6, 29.8)
	# The court with its two glass pyramids stands lower than the ranges round it.
	_jz_open_base(front63, 0, g - 0.8, g + 4.6, Color("#d6d2c8"), 3)
	_jz_open_base(front63, 0, g + 4.6, g + 7.43, JZ_WHITE)
	_prism(front63, g + 7.43, g + 20.0, JZ_WHITE, MH_CLEAR, M_STONE)
	_jz_open_base(front61, 0, g - 0.8, g + 4.3, Color("#dcd8ce"))
	_jz_open_base(front61, 0, g + 4.3, g + 8.20, JZ_WHITE.lightened(0.02))
	_prism(front61, g + 8.20, g + 19.6, JZ_WHITE.lightened(0.02), MH_CLEAR, M_STONE)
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
	_lamp_uv = true
	_jz_63_ground(width)
	_lamp_uv = false
	var ivory := Color("#e0dfd4")
	_kquad(0.0, width, g + 4.6, g + 7.43, 0.0, ivory)
	_jz_upper_joints(width, g + 4.98, 0.48, 5, _spread(0.7, width - 0.7, 9), 0.76, ivory.darkened(0.22))
	var cols := _spread(0.7, width - 0.7, 9)
	for k in cols.size():
		var u: float = cols[k]
		kit_tenement_window(u, g + 4.78, 2.16, 0.61, Color("#d5cbb4"), JZ_TRIM, Head.LINTEL, Color("#526570"))
		kit_tenement_window(u, g + 9.1, 2.2, 0.55, JZ_SASH, JZ_TRIM, Head.GABLE, JZ_GLASS, Bars.TEE, JZ_TRIM)
		kit_tenement_window(u, g + 13.0, 1.9, 0.55, JZ_SASH, JZ_TRIM, Head.ARCH, JZ_GLASS)
		kit_tenement_window(u, g + 16.6, 1.9, 0.55, JZ_SASH, JZ_TRIM, Head.LINTEL, JZ_GLASS)
	kit_balcony(cols[4], g + 13.0, 3.6, Balcony.IRON, JZ_IRON, JZ_TRIM, 0.9)
	kit_balcony_run(cols[4] - 1.9, cols[4] + 1.9, g + 9.1, Rail.STONE_BALUSTERS, JZ_TRIM, JZ_TRIM, 0.9)
	kit_balcony_run(cols[1] - 1.76, cols[1] + 1.76, g + 4.79, Rail.STONE_BALUSTERS, JZ_TRIM, JZ_TRIM, 0.70)
	kit_balcony_run(cols[6] - 1.44, cols[6] + 1.44, g + 4.79, Rail.STONE_BALUSTERS, JZ_TRIM, JZ_TRIM, 0.74)
	kit_cornice(0.4, width, g + 20.0, JZ_TRIM, 0.45, 0.85)
	# The avenue front of 61: seven bays in brown frames, stone balconies stepping up to the middle.
	width = _jz_street(434.4, 453.5, 15.6)
	var brown := Color("#8a6238")
	_lamp_uv = true
	_jz_61_ground(width)
	_lamp_uv = false
	var cool := Color("#d6dbd5")
	_kquad(0.0, width, g + 4.3, g + 8.20, 0.0, cool)
	cols = _spread(0.6, width - 0.6, 7)
	_jz_upper_joints(width, g + 4.80, 0.57, 6, cols, 0.67, cool.darkened(0.22))
	for i in range(1, cols.size()):
		var seam: float = (cols[i - 1] + cols[i]) * 0.5
		for course in 6:
			var y := g + 4.83 + course * 0.57
			var u := seam + (0.27 if course % 2 == 0 else -0.27)
			_kquad(u - 0.014, u + 0.014, y, y + 0.52, 0.042, cool.darkened(0.22))
	for k in cols.size():
		var u: float = cols[k]
		kit_casement(u, g + 4.89, 2.32, 0.59, Color("#b08957"), Color("#526673"), Bars.CROSS, true, JZ_TRIM)
		kit_tenement_window(u, g + 8.9, 2.2, 0.6, brown, JZ_TRIM, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 12.6, 1.8, 0.55, brown, JZ_TRIM, Head.ARCH, JZ_GLASS)
		kit_casement(u, g + 16.4, 1.9, 0.55, brown, JZ_GLASS, Bars.TEE, true, JZ_TRIM)
	kit_balcony(cols[3], g + 16.4, 2.0, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	kit_balcony(cols[3], g + 12.6, 1.2, Balcony.STONE, JZ_TRIM, JZ_TRIM, 1.0)
	for u: float in [cols[1], cols[5]]:
		kit_balcony_run(u - 1.50, u + 1.50, g + 8.82, Rail.STONE_BALUSTERS, JZ_TRIM, JZ_TRIM, 0.83)
		for side: float in [-1.0, 1.0]:
			_jz_console(u + side * 0.93, g + 8.64, 0.27, 0.68, 0.48, JZ_TRIM, 2)
	kit_cornice(0.0, width - 0.5, g + 19.6, JZ_TRIM, 0.4, 0.9)
	kit_face(-1.1)
	kit_casements(cols, [g + 20.6], 1.6, 0.55, brown, JZ_GLASS, Bars.MULLION)
	kit_face(0.0)
	# The side towards the LIM tower and the backs.
	width = _jz_flank(409.8, 15.5, 49.8, -1)
	_lamp_uv = true
	_jz_63_return(ivory)
	_lamp_uv = false
	_kquad(7.42, 14.1, g - 0.8, g + 4.60, 0.0, Color("#d6d2c8"))
	var side_cols: Array = _spread(0.6, width - 0.6, maxi(1, floori(width / 3.2)))
	var low_cols: Array = side_cols.filter(func(u: float) -> bool: return u > 8.10)
	kit_panes(low_cols, [g + 1.6], 1.35, 1.75, JZ_TRIM, 0.03, false)
	kit_panes(low_cols, [g + 1.6], 1.05, 1.5, JZ_GLASS, 0.06)
	# The avenue's ledges, dentils and framed windows go on round the corner, as they do in the street.
	kit_ledge(0.0, width, g + 4.60, 0.21, JZ_TRIM, 0.21)
	kit_ledge(0.0, width, g + 7.43, 0.20, JZ_TRIM, 0.29)
	_kquad(0.0, width, g + 6.96, g + 7.25, 0.085, Color("#8f8c80"))
	for i in floori(width / 0.72):
		_kquad(0.27 + i * 0.72, 0.57 + i * 0.72, g + 7.00, g + 7.23, 0.12, JZ_TRIM.darkened(0.08))
	kit_casements(side_cols, [g + 4.90], 1.95, 0.56, Color("#d5cbb4"), Color("#526570"), Bars.TEE, true, JZ_TRIM)
	for u: float in side_cols:
		kit_tenement_window(u, g + 9.1, 2.2, 0.55, JZ_SASH, JZ_TRIM, Head.GABLE, JZ_GLASS, Bars.TEE, JZ_TRIM)
	_jz_yard(width, [13.0, 16.6])
	_jz_south(410.0, 453.0, 49.8, [5.4, 9.2, 13.0, 16.6])
	_lamp_floor = 0.0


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
	_lamp_floor = 6.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var front := _jz_box(453.6, 488.3, 15.6, 28.2)
	_g = _ground_under(front)
	var g := _g
	_jz_open_base(front, 0, g - 0.8, g + 3.81, Color("#eceae5"))
	_prism(front, g + 3.81, g + 14.6, Color("#eceae5"), MH_CLEAR, M_STONE)
	_prism(_jz_box(453.6, 457.4, 28.0, 33.8), g - 0.8, g + 13.6, JZ_YARD, JZ_FELT, M_STONE, M_STONE)
	_prism(_jz_box(484.0, 488.2, 28.0, 33.9), g - 0.8, g + 13.6, JZ_YARD, JZ_FELT, M_STONE, M_STONE)
	_jz_pitch(453.7, 488.2, 15.8, 21.8, 28.4, 14.74, 16.9, 14.4, JZ_FELT, Color("#d8d4cb"), 5.0)
	_collide(front)
	_jz_boxes([[459.0, 22.4, 0.9, 0.5, 15.6, 18.0], [463.6, 24.6, 0.5, 0.5, 15.6, 17.4], [468.4, 22.8, 1.3, 0.5, 15.6, 18.1],
			[473.6, 24.4, 0.6, 0.5, 15.6, 17.5], [478.2, 22.6, 1.1, 0.5, 15.6, 18.0], [483.6, 24.4, 0.8, 0.5, 15.6, 17.6]])
	var width := _jz_street(453.6, 488.3, 15.6)
	_lamp_uv = true
	_jz_59_ground(width)
	_lamp_uv = false
	kit_ledge(0.0, width, g + 7.0, 0.18, JZ_TRIM, 0.1)
	var cols := _spread(0.7, width - 0.7, 11)
	_jz_upper_joints(width, g + 4.00, 0.49, 6, cols, 0.58, Color("#bab9ae"))
	kit_casements(cols, [g + 4.53], 1.79, 0.49, Color("#d4d4c8"), JZ_GLASS, Bars.MULLION)
	kit_casements(cols, [g + 7.9, g + 11.3], 1.8, 0.55, JZ_SASH, JZ_GLASS, Bars.MULLION, true, Color("#cfccc4"))
	for u: float in cols:  # a flared hood over every window of the main floor, this plain house's one rhythm
		_kbox(u - 0.90, u + 0.90, 0.0, 0.42, g + 9.90, g + 10.08, JZ_TRIM)
		_kquad(u - 0.80, u + 0.80, g + 9.70, g + 9.90, 0.14, Color("#85867f"))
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
	_lamp_floor = 0.0


# --- number 57: the red one, rebuilt in 2026 ------------------------------------------------------

func _build_jerozolimskie57(_site: Dictionary) -> void:
	_lamp_floor = 5.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var red := Color("#ad6455")
	var deep := Color("#98503f")
	var plaster := Color("#e6e1df")
	var tile := Color("#9c543f")
	var front := _jz_box(488.5, 521.6, 15.7, 27.8)
	_g = _ground_under(front)
	var g := _g
	var none := MH_CLEAR
	_jz_open_base(front, 0, g - 0.8, g + 3.60, red)
	_prism(front, g + 3.60, g + 6.9, red, none, M_STONE)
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
			if y < 7.0:
				kit_ledge(c - 2.30, c + 2.30, g + 6.28, 0.15, deep, 0.12)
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
		kit_ledge(u - 1.19, u + 1.19, g + 6.20, 0.16, deep, 0.14)
		for off: float in [-0.62, 0.62]:
			kit_casement(u + off, g + 4.1, 1.9, 0.45, JZ_SASH, JZ_GLASS, Bars.TEE)
			for y: float in [7.9, 11.6, 15.2]:
				kit_casement(u + off, g + y, 1.9, 0.45, JZ_SASH, JZ_GLASS, Bars.TEE)
				_kquad(u + off - 0.55, u + off + 0.55, g + y - 0.36, g + y - 0.14, 0.16, red)
	kit_balcony_run(8.7, 23.3, g + 7.40, Rail.STONE_BALUSTERS, red, red, 0.94)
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
	_lamp_uv = true
	_jz_57_ground(width, red)
	_lamp_uv = false
	_jz_south(495.2, 508.0, 27.8, [1.6, 4.9, 8.2, 11.6, 15.0, 18.4])
	width = _jz_flank(495.0, 28.0, 43.0, 1)
	_jz_yard(width, [4.9, 8.2, 11.6, 15.0])
	width = _jz_flank(508.2, 28.0, 43.0, -1)
	_jz_yard(width, [4.9, 8.2, 11.6, 15.0])
	_lamp_floor = 0.0


# --- number 55: the yellow corner house with two roof pavilions -----------------------------------

func _build_jerozolimskie_55(_site: Dictionary) -> void:
	_lamp_floor = 6.0
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var yellow := Color("#e0bb78")
	var stone := Color("#e9dfc4")
	var old := Color("#c9bda0")
	var front := _jz_box(521.9, 558.4, 16.0, 28.6)
	_g = _ground_under(front)
	var g := _g
	_jz_open_base(front, 0, g - 0.8, g + 4.16, yellow)
	_prism(front, g + 4.16, g + 15.9, yellow, MH_CLEAR, M_STONE)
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
	_lamp_uv = true
	_jz_55_ground(width, stone)
	_lamp_uv = false
	_jz_upper_joints(width, g + 4.27, 0.46, 8, cols, 0.78, yellow.darkened(0.22))
	kit_ledge(0.0, width, g + 8.0, 0.22, stone, 0.14)
	for u: float in cols:
		kit_tenement_window(u, g + 4.7, 2.2, 0.62, JZ_SASH, stone, Head.LINTEL, JZ_GLASS)
		kit_tenement_window(u, g + 8.6, 2.1, 0.6, JZ_SASH, stone, Head.GABLE, JZ_GLASS, Bars.TEE, stone)
		kit_tenement_window(u, g + 12.5, 1.7, 0.55, JZ_SASH, stone, Head.SEGMENTAL, JZ_GLASS)
	for u: float in [0.35, 5.7, width - 5.7, width - 0.35]:
		_kbox(u - 0.35, u + 0.35, 0.0, 0.1, g + 4.3, g + 15.4, yellow.lightened(0.14))
	kit_balcony(cols[2], g + 8.5, 1.3, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_balcony(cols[8], g + 8.5, 1.3, Balcony.IRON, JZ_IRON, stone, 0.9)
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
	_lamp_floor = 0.0


# --- number 53: cream, six floors, a zinc belt under a dark red roof ------------------------------

func _build_jerozolimskie_53(_site: Dictionary) -> void:
	_lamp_floor = 5.0
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var cream := Color("#eee2c0")
	var stone := Color("#f0ecdd")
	var foot := Color("#dfc083")
	var ring := PackedVector2Array([_jz(607.7, 16.5), _jz(607.7, 47.8), _jz(575.7, 47.8), _jz(575.7, 19.0),
			_jz(576.4, 17.3), _jz(578.1, 16.5)])
	_g = _ground_under(ring)
	var g := _g
	_jz_open_base(ring, 5, g - 0.8, g + 4.0, foot)
	_jz_open_base(ring, 5, g + 4.0, g + 10.48, cream)
	_prism(ring, g + 10.48, g + 22.4, cream, MH_CLEAR, M_STONE)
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
	_lamp_uv = true
	_jz_53_ground(width, stone)
	_kquad(0.0, width, g + 4.0, g + 10.48, 0.0, Color("#eadfbc"))
	var cols := _spread(0.6, width - 0.6, 10)
	_jz_upper_joints(width, g + 4.63, 0.50, 6, cols, 0.87, Color("#b3b29d"))
	kit_ledge(0.0, width, g + 4.0, 0.3, stone, 0.2)
	kit_ledge(0.0, width, g + 7.9, 0.2, stone, 0.12)
	kit_ledge(0.0, width, g + 18.6, 0.5, stone.darkened(0.06), 0.06)
	_jz_53_floors(cols, cream, stone)
	kit_balcony_run(9.99, 14.01, g + 8.50, Rail.PICKETS, JZ_IRON, stone, 0.96)
	for y: float in [12.2, 15.9, 19.2]:
		kit_balcony((cols[4] + cols[5]) * 0.5, g + y, 1.9, Balcony.IRON, JZ_IRON, stone, 1.0)
	kit_balcony(cols[2], g + 15.9, 1.1, Balcony.IRON, JZ_IRON, stone, 0.9)
	kit_balcony(cols[7], g + 15.9, 1.1, Balcony.IRON, JZ_IRON, stone, 0.9)
	# The rounded corner, one window a floor behind bowed balconies.
	var a := ring[4]
	var out := _out(ring, ring[3], ring[5])
	width = kit_front_out(ring[3], ring[5], out)
	kit_night("flats_warm")
	kit_face((a - ring[3]).dot(out) + 0.02)
	for y: float in [4.7, 8.5, 12.2, 15.9, 19.1]:
		kit_casement(width * 0.5, g + y, 1.9, 0.55, JZ_SASH, JZ_GLASS, Bars.TEE, true, stone)
		if y > 5.0:
			kit_curved_balcony_run(width * 0.5, g + y, 1.45, 0.95, JZ_IRON, stone)
		else:
			_jz_bowed_rail(width * 0.5, g + y, 1.5, 1.05, stone)
	_kquad(width * 0.5 - 0.72, width * 0.5 + 0.72, g + 0.55, g + 3.15, _face + 0.03, Color("#252c2c"))
	_kquad(width * 0.5 - 0.62, width * 0.5 + 0.62, g + 0.66, g + 3.04, _face + 0.058, Color("#3d4b4c"))
	kit_face(0.0)
	_lamp_uv = false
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
	_lamp_floor = 0.0


func _jz_53_floors(cols: Array, cream: Color, stone: Color) -> void:
	kit_casements(cols, [_g + 4.7], 2.0, 0.6, JZ_SASH, JZ_GLASS, Bars.TEE, true, stone)
	for u: float in cols:
		kit_tenement_window(u, _g + 8.5, 2.0, 0.58, JZ_SASH, stone, Head.LINTEL, JZ_GLASS)
	kit_casements(cols, [_g + 12.2, _g + 15.9], 1.9, 0.56, JZ_SASH, JZ_GLASS, Bars.TEE, true, cream.darkened(0.12))
	for u: float in cols:
		kit_tenement_window(u, _g + 19.2, 1.4, 0.55, JZ_SASH, stone, Head.ARCH, JZ_GLASS)


# --- number 49: two round bays, a wide gable and a green copper roof ------------------------------

func _build_jerozolimskie_49(_site: Dictionary) -> void:
	_lamp_floor = 6.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var wall := Color("#e2d5b8")
	var trim := Color("#f0e8d6")
	var copper := Color("#7fae9d")
	var deep := Color("#4d8278")
	var whole := _jz_box(637.9, 663.0, 17.2, 71.8)
	var front := _jz_box(637.9, 663.0, 17.2, 32.0)
	_g = _ground_under(front)
	var g := _g
	_jz_open_base(front, 0, g - 0.8, g + 7.72, wall)
	_prism(front, g + 7.72, g + 28.0, wall, MH_CLEAR, M_STONE)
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
	_lamp_uv = true
	_jz_49_ground(width)
	_kquad(0.0, width, g + 4.06, g + 7.72, 0.0, Color("#decfae"))
	_jz_upper_joints(width, g + 4.25, 0.61, 6, single, 1.58, Color("#b6b4a9"))
	for span: Vector2 in [Vector2(0.0, 5.10), Vector2(9.49, width - 9.49), Vector2(width - 5.10, width)]:
		kit_ledge(span.x, span.y, g + 7.72, 0.27, trim, 0.31)
		kit_balcony_run(span.x + 0.32, span.y - 0.32, g + 7.98, Rail.STONE_BALUSTERS, trim, trim, 0.78)
	for u: float in single:
		kit_casement(u, g + 4.48, 2.68, 1.32, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
		for y: float in [8.9, 13.2, 17.2, 21.2, 25.2]:
			kit_casement(u, g + y, 2.0, 0.85, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
			if y > 9.0:
				kit_balcony(u, g + y - 0.1, 1.25, Balcony.PARAPET if y < 14.0 else Balcony.IRON, trim if y < 14.0 else JZ_IRON, trim, 0.8)
	for u: float in bays:
		_jz_fan_bay(u, wall, trim)
		_jz_bay(u, 8.0, 23.8, 2.7, 1.25, wall.lightened(0.05), [8.9, 13.2, 17.2, 21.1], 2.0, 1.15)
		kit_balcony_run(u - 2.7, u + 2.7, g + 24.0, Rail.SOLID, trim, trim, 1.2)
		kit_casement(u, g + 25.2, 2.0, 1.9, JZ_SASH, JZ_GLASS, Bars.GRID)
	for u: float in [0.4, 4.0, 10.5, width - 10.5, width - 4.0, width - 0.4]:
		kit_pilaster(u, g + 8.1, g + 27.4, trim, 0.55, 0.16)
	kit_cornice(0.4, width - 0.4, g + 27.7, trim, 0.4, 0.7)
	_lamp_uv = false
	for back: Array in [[638.0, 643.4, 71.7], [656.9, 662.9, 71.7], [643.6, 656.8, 61.8]]:
		_jz_south(back[0], back[1], back[2], [4.7, 8.5, 12.4, 16.3, 20.2, 24.0])
	_jz_south(645.4, 656.6, 32.0, [4.7, 8.5, 12.4, 16.3, 20.2, 24.0])
	width = _jz_flank(645.2, 32.0, 46.0, 1)
	_jz_yard(width, [8.5, 12.4, 16.3, 20.2, 24.0])
	width = _jz_flank(656.8, 32.0, 46.0, -1)
	_jz_yard(width, [8.5, 12.4, 16.3, 20.2, 24.0])
	_lamp_floor = 0.0


# --- number 47: the white corner house with the dome ----------------------------------------------

func _build_jerozolimskie_47(_site: Dictionary) -> void:
	_lamp_floor = 6.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var wall := Color("#eee3c6")
	var trim := Color("#f6eeda")
	var sheet := Color("#8d959d")
	var slate := Color("#566270")
	var front := PackedVector2Array([_jz(663.2, 17.5), _jz(699.0, 17.6), _jz(701.1, 19.7), _jz(701.1, 31.6), _jz(663.2, 31.6)])
	_g = _ground_under(front)
	var g := _g
	_jz_open_base(front, 0, g - 0.8, g + 3.9, Color("#e0cfb4"), 1)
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
	_lamp_uv = true
	_jz_47_ground(front, trim)
	var width := _jz_street(663.2, 699.0, 17.55)
	_jz_47_relief(width, trim)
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
		kit_balcony_run(u - 1.4, u + 1.4, g + 8.8, Rail.STONE_BALUSTERS, trim, trim, 1.0)
		for dx: float in [-0.98, 0.98]:
			_jz_console(u + dx, g + 8.60, 0.34, 0.74, 0.48, trim, 0)
		kit_balcony(u, g + 12.8, 1.4, Balcony.STONE, trim, trim, 1.0)
	# The bay over the gateway on its corbels, its round window and little balcony.
	_kbox(16.2, 20.8, 0.0, 1.2, g + 4.5, g + 18.8, wall)
	_quad(_jz_point(16.2, g + 4.5, 0.0), _jz_point(20.8, g + 4.5, 0.0), _jz_point(20.8, g + 4.5, 1.2), _jz_point(16.2, g + 4.5, 1.2),
			Vector3.DOWN, trim.darkened(0.45))
	_kquad(16.9, 20.1, g + 3.98, g + 4.5, 0.19, trim.darkened(0.42))  # the shade it throws between its corbels
	for u: float in [16.62, 20.38]:
		_jz_console(u, g + 4.5, 0.55, 1.05, 0.72, trim, 3)
		_kbox(u - 0.20, u + 0.20, 1.2, 1.28, g + 4.7, g + 16.3, trim.darkened(0.05))
	kit_face(1.2)
	for y: float in [5.0, 8.9]:
		kit_casement(18.5, g + y, 2.1, 1.45, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_tenement_window(18.5, g + 13.0, 1.8, 0.95, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
	kit_ledge(16.1, 20.9, g + 18.6, 0.3, trim, 0.2)
	kit_face(0.0)
	kit_balcony(18.5, g + 18.9, 1.7, Balcony.IRON, JZ_IRON, trim, 1.1)
	kit_casement(18.5, g + 20.9, 1.9, 0.9, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_cornice(0.0, width - 0.4, g + 24.4, trim, 0.4, 0.75)
	kit_front(_jz(680.5, 17.55), _jz(680.5, 16.55))
	_gable(0.35, -4.4, 0.0, 2.2, g + 24.8, 2.9, trim, sheet, false)
	width = _jz_street(663.2, 699.0, 17.55)
	kit_round_window(_w(18.5, 0.36), _a, _b, g + 25.1, g + 25.7, 0.6, trim, JZ_GLASS, 0.12)
	_lamp_uv = false
	# The square bay hung on the cut corner, on a swelling corbel, under its small green roof.
	var corner := _jz(700.05, 18.65)
	var ahead := (JZ_S - JZ_T).normalized()
	var across := Vector2(-ahead.y, ahead.x)
	var oriel := func(half: float, depth: float) -> PackedVector2Array:
		return PackedVector2Array([corner - across * half - ahead * 0.3, corner + across * half - ahead * 0.3,
				corner + across * half + ahead * depth, corner - across * half + ahead * depth])
	_lamp_uv = true
	_prism(oriel.call(1.72, 1.45), g + 4.4, g + 17.0, wall.lightened(0.04), trim, M_STONE, M_STONE)
	_mode = M_STONE
	_frustum(oriel.call(1.15, 0.10), g + 3.05, oriel.call(1.45, 0.75), g + 3.75, trim.darkened(0.10))
	_frustum(oriel.call(1.45, 0.75), g + 3.75, oriel.call(1.72, 1.45), g + 4.4, trim)
	for y: float in [4.4, 8.35, 12.2, 16.7]:
		_prism(oriel.call(1.84, 1.57), g + y, g + y + 0.26, trim, trim, M_STONE, M_STONE)
	_frustum(oriel.call(1.90, 1.63), g + 17.0, oriel.call(1.35, 1.10), g + 18.2, Color("#6e8f88"))
	_prism(oriel.call(1.20, 0.95), g + 18.2, g + 19.2, Color("#6e8f88"), Color("#7a9b94"), M_STONE, M_STONE)
	for face: Array in [[corner + ahead * 1.45, across, ahead, 0.78], [corner + ahead * 0.62 + across * 1.72, -ahead, across, 0.42],
			[corner + ahead * 0.62 - across * 1.72, ahead, -across, 0.42]]:
		var out: Vector2 = face[2]
		for y: float in [5.2, 9.1, 13.0]:
			var along: Vector2 = face[1] * (float(face[3]) + 0.14)
			_mode = M_STONE
			_wall(face[0] - along + out * 0.03, face[0] + along + out * 0.03, g + y - 0.12, g + y + 2.34, out, trim)
			along = face[1] * float(face[3])
			_mode = _lit(out.x * 3.0, g + y)
			_wall(face[0] - along + out * 0.06, face[0] + along + out * 0.06, g + y, g + y + 2.2, out, JZ_GLASS)
			_mode = M_STONE
			_wall(face[0] - face[1] * 0.05 + out * 0.10, face[0] + face[1] * 0.05 + out * 0.10, g + y, g + y + 2.2, out, JZ_SASH)
	_lamp_uv = false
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
	_lamp_floor = 0.0


# --- number 51, the Hoser house: dark hewn stone between pale bays, a dome over the gate ----------

func _build_hoserow(site: Dictionary) -> void:
	_lamp_floor = 5.5
	kit_night("flats_rooms")
	kit_flat(3.4, true)
	var stone := Color("#7d7266")
	var pale := Color("#e6dcc6")
	var trim := Color("#e8e2d4")
	var red := Color("#74413a")
	var lead := Color("#8f98a1")
	var front := _jz_box(608.0, 637.8, 17.0, 32.4)
	_g = _ground_under(front)
	var g := _g
	# The top storey is all hewn stone round its small arches.
	_jz_open_base(front, 0, g - 0.8, g + 5.57, pale)
	_prism(front, g + 5.57, g + 17.5, pale, MH_CLEAR, M_STONE)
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
	_lamp_uv = true
	_jz_51_ground(width, Color("#80766a"), pale, trim)
	_jz_51_first(width, pale, trim)
	# Above the refit, the original stone shafts and bowed bays pick up the old roof rhythm.
	for pier: Array in [[0.0, 1.07], [5.91, 7.22], [11.92, 13.42], [16.52, 18.36], [22.87, 24.38], [28.52, width]]:
		_kbox(pier[0], pier[1], 0.0, 0.22, g + 10.5, g + 22.3, stone)
		for k in range(8, 18):
			_kbox(pier[0] + 0.04, pier[1] - 0.04, 0.0, 0.3, g + maxf(10.5, 0.5 + 1.2 * k), g + 1.05 + 1.2 * k, stone.lightened(0.09 if k % 2 == 0 else 0.02))
	# Carry the original balcony profile into the storeys above the first tier.
	for u: float in [3.2, width - 3.2]:
		_jz_bay(u, 10.1, 17.9, 2.15, 1.0, pale.lightened(0.05), [10.2, 14.4], 2.5, 0.95)
		_jz_bowed_rail(u, g + 10.1, 2.45, 1.62, trim)
		kit_balcony(u, g + 14.3, 2.1, Balcony.STONE, trim, trim, 1.35)
		for off: float in [-1.4, 0.0, 1.4]:
			kit_tenement_window(u + off, g + 18.7, 1.9, 0.45, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
		kit_balcony(u, g + 18.5, 2.1, Balcony.STONE, trim, trim, 1.1)
	_lamp_uv = false
	# The inner bays: grouped glass, a wide arch on the third floor.
	for u: float in [9.2, width - 9.2]:
		kit_casement(u, g + 10.2, 2.6, 1.55, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
		kit_tenement_window(u, g + 14.4, 1.5, 1.45, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
		kit_balcony(u, g + 10.0, 1.8, Balcony.STONE, trim, trim, 0.6)
		kit_balcony(u, g + 14.2, 1.8, Balcony.STONE, trim, trim, 0.7)
		for off: float in [-1.42, 0.0, 1.42]:
			kit_tenement_window(u + off, g + 18.7, 1.9, 0.42, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
	# The middle bay over the gate.
	kit_casement(mid, g + 10.2, 2.4, 1.2, JZ_SASH, JZ_GLASS, Bars.THIRDS, true, trim)
	kit_tenement_window(mid, g + 14.4, 1.6, 1.15, JZ_SASH, trim, Head.ARCH, JZ_GLASS, Bars.THIRDS)
	kit_tenement_window(mid, g + 18.7, 1.9, 0.6, JZ_SASH, trim, Head.ARCH, JZ_GLASS)
	kit_balcony(mid, g + 14.2, 1.5, Balcony.STONE, trim, trim, 0.8)
	kit_balcony(mid, g + 18.5, 1.2, Balcony.STONE, trim, trim, 0.8)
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
	_lamp_floor = 0.0
