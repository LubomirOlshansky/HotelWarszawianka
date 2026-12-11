extends "res://scripts/landmarks/shared.gd"
## The Old Town's Christmas 2026 (F, 2026-12-11: "model it all, it's beautiful", for the Santa-hat
## boar reel and for players December to February). The city's new three-year set (2026-2029,
## lit 4 December to 14 February): on the Rynek the round ice rink round the Syrenka under a
## canopy of warm bulb strings from one mast to the house fronts, a ring of wooden stalls, white
## light trees and coloured light arches at the ways in, the tree in the north corner with gold
## gifts and a lit angel. One link of landmarks.gd's base chain (TD-10): it uses this file,
## common.gd, the facade kit and the Jarmark's object kit (jarmark_kit.gd, a kit, not an area).
## Refs (never shipped): /mnt/project-files/boar-santa-reel/refs/rynek-2026/ (the city's own
## carousel of 4 Dec 2026, drone photos of 29 Nov and 5 Dec 2026, the rink's opening).
## Spec docs/landmarks/specs/rynek_swieta.md. Always on until the seasons plan (S0) switches it
## after 14 February, like the Jarmark and the Zamkowy tree.

const XmKit := preload("res://scripts/landmarks/jarmark_kit.gd")

## The square's frame: u along its long (north-east) side from the north corner towards the east
## one, v across it towards the south-west side; the origin the fountain (common.gd RYNEK_FOUNTAIN).
## The 7 m lines (old_town.gd RYNEK_QUAD) run at u -40..+40, v -30..+29; the fronts 7 m further.
const XM_YAW := 0.853
## old_town.gd RYNEK_QUAD and the fountain's rim (that area's constants, copied: TD-10 keeps areas apart).
const XM_QUAD := [Vector2(-854.2, -1756.1), Vector2(-811.2, -1796.6), Vector2(-758.2, -1735.9), Vector2(-799.7, -1695.4)]
const XM_RIM_OUT := 4.5
const XM_RIM_H := 0.5
## The rink round the fountain: the ice from the fountain's railing out to the boards.
const XM_ICE_IN := 5.1
const XM_RINK_R := 15.0
const XM_BOARD_H := 1.1
const XM_ICE := Color("#b9cad6")
const XM_BOARD := Color("#f2f3f4")
const XM_PANEL := Color("#2d63b0")
## The canopy: the mast stands in the pond beside the Syrenka, the strings run from its crown to
## the house fronts all round.
const XM_MAST := Vector2(3.0, 0.0)
const XM_MAST_H := 15.0
const XM_STRINGS := 36
const XM_FRONT_U := 45.5
const XM_FRONT_V := 35.5
const XM_FRONT_Y := 8.0
## The stalls: groups of three on a ring, gaps at the eight ways in.
const XM_STALL_R := 22.5
const XM_GROUPS := 8
const XM_PER_GROUP := 3
## The tree in the north corner (the drone photos: by the Dekert side, near the corner).
const XM_TREE := Vector2(-31.0, -21.0)
const XM_TREE_H := 12.0
const XM_WARM := Color("#ffd9a0")
const XM_LED := Color(0.9, 0.94, 1.0)
const XM_GOLD := Color("#e8b030")
const XM_WIRE := Color("#2b2c2f")
## The arches' colours, one to each way in along the axes (the photos: teal-green, blue, white, gold).
const XM_ARCH_COLS := [Color("#3fe0a0"), Color("#4a8cff"), Color("#f4f0e6"), Color("#ffc94d")]

var _xm_top := 0.0


func _find_rynek_swieta() -> void:
	_add_site("rynek_swieta", [_circle(RYNEK_FOUNTAIN, XM_STALL_R + 2.0, 24)])


## The paving's top as old_town.gd `_build_rynek` lays it (the highest ground in the square, +3 cm),
## so the rink and the stalls stand on it.
func _xm_ground() -> float:
	var quad := PackedVector2Array(XM_QUAD)
	var box := _box_of([quad])
	var high := -INF
	for k in 36:
		var q := box.position + Vector2((k % 6) / 5.0 * box.size.x, (k / 6) / 5.0 * box.size.y)
		if Geometry2D.is_point_in_polygon(q, quad):
			high = maxf(high, map.terrain_height(q.x, q.y))
	if high == -INF:
		high = map.terrain_height(RYNEK_FOUNTAIN.x, RYNEK_FOUNTAIN.y)
	return high + 0.06


func _build_rynek_swieta(_site: Dictionary) -> void:
	_xm_top = _xm_ground()
	var c: XmKit.Ctx = XmKit.Ctx.new(self, RYNEK_FOUNTAIN, XM_YAW, _xm_top)
	_xm_rink(c)
	_xm_canopy(c)
	_xm_stalls(c)
	_xm_entrances(c)
	_xm_tree(c)
	_mode = M_STONE
	_no_roof = false


## The rink: ice from the fountain's railing to the boards, white boards with blue panels, a gap
## for the skaters' way in on the east side, the fountain's rim ringed in blue LEDs.
func _xm_rink(c: XmKit.Ctx) -> void:
	var o := RYNEK_FOUNTAIN
	var g := _xm_top
	_no_roof = true
	_mode = M_ICE
	_cap_holes(_circle(o, XM_RINK_R, 40), [_circle(o, XM_ICE_IN, 20)], g + 0.08, XM_ICE)
	_mode = M_STONE
	var n := 40
	for k in n:
		if k == 0 or k == n - 1:
			continue  # the way in, towards +u (the east corner)
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var p0 := o + c.dir(a0) * XM_RINK_R
		var p1 := o + c.dir(a1) * XM_RINK_R
		var q0 := o + c.dir(a0) * (XM_RINK_R + 0.12)
		var q1 := o + c.dir(a1) * (XM_RINK_R + 0.12)
		var out := ((p0 + p1) * 0.5 - o).normalized()
		_wall(q0, q1, g, g + XM_BOARD_H, out, XM_BOARD)
		_wall(p1, p0, g + 0.08, g + XM_BOARD_H, -out, XM_BOARD.darkened(0.04))
		_cap(PackedVector2Array([p0, p1, q1, q0]) if not Geometry2D.is_polygon_clockwise(PackedVector2Array([p0, p1, q1, q0])) else PackedVector2Array([q0, q1, p1, p0]), g + XM_BOARD_H, XM_BOARD)
		if k % 2 == 0:
			# A blue panel on the outside every other board (the photos: the city's blue boards).
			var m0 := o + c.dir(a0 + 0.012) * (XM_RINK_R + 0.14)
			var m1 := o + c.dir(a1 - 0.012) * (XM_RINK_R + 0.14)
			_wall(m0, m1, g + 0.25, g + 0.95, out, XM_PANEL)
	# The boards' top: a dark fir garland swag on the outside of every board and warm bulbs all
	# along the top rail (F 12 Dec night photo: the rink ringed in light).
	for k in n:
		if k == 0 or k == n - 1:
			continue
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var s0 := o + c.dir(a0 + 0.01) * (XM_RINK_R + 0.2)
		var s1 := o + c.dir(a1 - 0.01) * (XM_RINK_R + 0.2)
		var sm := o + c.dir((a0 + a1) * 0.5) * (XM_RINK_R + 0.24)
		_beam(Vector3(s0.x, g + 1.0, s0.y), Vector3(sm.x, g + 0.72, sm.y), 0.09, Color("#1f3a26"), false)
		_beam(Vector3(sm.x, g + 0.72, sm.y), Vector3(s1.x, g + 1.0, s1.y), 0.09, Color("#1f3a26"), false)
		for q in 3:
			var b: Vector2 = o + c.dir(a0 + (a1 - a0) * (float(q) + 0.5) / 3.0) * (XM_RINK_R + 0.06)
			c.bulb(Vector3(b.x, g + XM_BOARD_H + 0.07, b.y), 0.07, Color("#ffd9a0"))
	# The fountain's railing inside the rink and the blue lights round the pond.
	c.bulb_ring(0, 0, XM_RIM_OUT - 0.2, XM_RIM_H + 0.12 - (g - map.terrain_height(o.x, o.y)), 28, 0.09, [Color("#3a6dff"), Color("#7fb0ff")])
	for k in 20:
		var a := TAU * float(k) / 20.0
		var p: Vector2 = o + c.dir(a) * XM_ICE_IN
		var q: Vector2 = o + c.dir(a + TAU / 20.0) * XM_ICE_IN
		_beam(Vector3(p.x, g + 1.0, p.y), Vector3(q.x, g + 1.0, q.y), 0.06, Color("#c9ccd0"), false)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 1.0, p.y), 0.06, Color("#c9ccd0"), false)
	# The skate hire: a white cabin between the rink and the stalls, by the way in.
	var hire: XmKit.Ctx = XmKit.Ctx.new(self, c.w(17.2, 3.4), XM_YAW + PI * 0.5, g)
	hire.box(-2.0, 2.0, -1.0, 1.0, 0.0, 2.6, XM_BOARD, Color("#d9dcdf"))
	hire.rect_panel(0.0, 1.02, PI * 0.5, 3.0, 1.0, 2.1, Color("#cf8d4c"), M_LAMP)
	hire.done()
	_collide(_circle(o, XM_RINK_R + 0.15, 24))


## The canopy: a slim dark mast in the pond with a gold star on top; from its crown strings of warm
## bulbs fan out to the house fronts all round (the drone photos: an umbrella over the whole square).
func _xm_canopy(c: XmKit.Ctx) -> void:
	var g := _xm_top
	_no_roof = true
	var foot: float = map.terrain_height(c.w(XM_MAST.x, XM_MAST.y).x, c.w(XM_MAST.x, XM_MAST.y).y) - g
	c.prism(XM_MAST.x, XM_MAST.y, 0.2, 8, foot, XM_MAST_H, Color("#3a3c40"))
	var crown := c.p(XM_MAST.x, XM_MAST.y, XM_MAST_H - 0.4)
	_xm_star(c, XM_MAST.x, XM_MAST.y, XM_MAST_H + 1.0, 1.1, XM_GOLD)
	for k in XM_STRINGS:
		var a := TAU * (float(k) + 0.5) / XM_STRINGS
		var d := Vector2(cos(a), sin(a))
		# Where the ray meets the fronts' rectangle.
		var t := minf(XM_FRONT_U / maxf(absf(d.x), 1e-4), XM_FRONT_V / maxf(absf(d.y), 1e-4))
		var end := c.p(d.x * t, d.y * t, XM_FRONT_Y)
		c.string(crown, end, 1.6 + 0.02 * t, XM_WARM)


## The stalls: eight groups of three wooden chalets on a ring round the rink, their counters facing
## it; the middle one of every other group a bar with red-and-white candy poles, every third chalet
## with multicoloured bulbs.
func _xm_stalls(c: XmKit.Ctx) -> void:
	var g := _xm_top
	var step := 3.7 / XM_STALL_R
	var seed := 0
	for grp in XM_GROUPS:
		var mid := TAU * (float(grp) + 0.5) / XM_GROUPS
		for k in XM_PER_GROUP:
			var a := mid + (float(k) - (XM_PER_GROUP - 1) * 0.5) * step
			var out := c.dir(a)
			var at: Vector2 = RYNEK_FOUNTAIN + out * XM_STALL_R
			# The hut's -v faces the rink: its v points out.
			var hu := Vector2(out.y, -out.x)
			var yaw := atan2(hu.y, hu.x)
			XmKit.hut(self, at, yaw, g, XmKit.HUT_ROOF_DARK, false, seed, seed % 3 == 0)
			var h: XmKit.Ctx = XmKit.Ctx.new(self, at, yaw, g)
			_collide(PackedVector2Array([h.w(-1.7, -1.3), h.w(1.7, -1.3), h.w(1.7, 1.3), h.w(-1.7, 1.3)]))
			if k == 1 and grp % 2 == 0:
				for sd: float in [-1.0, 1.0]:
					_xm_candy_pole(h, sd * 1.75, -1.55)
			seed += 1


## A red-and-white candy pole, 3 m, at local (lu, lv) of the frame `h`.
func _xm_candy_pole(h: XmKit.Ctx, lu: float, lv: float) -> void:
	var bands := 12
	for k in bands:
		var col := Color("#d0222c") if k % 2 == 0 else Color("#f4f2ee")
		h.pbox(lu, lv, float(k) * 0.4, 0.08, 0.08, 0.25 * k, 0.25 * (k + 1), col)
	h.lbulb(lu, lv, 3.15, 0.12, Color("#ffe9a0"))


## The ways in: a coloured light arch on each axis just inside the 7 m lines, a white light tree
## each side of every stall gap.
func _xm_entrances(c: XmKit.Ctx) -> void:
	var g := _xm_top
	var axes := [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
	for i in 4:
		var d: Vector2 = axes[i]
		var reach := 33.0 if d.x != 0.0 else 25.5
		var at := c.w(d.x * reach, d.y * reach)
		var along := c.w(d.y, -d.x) - RYNEK_FOUNTAIN  # the arch spans across the way
		XmKit.light_arch(self, at, atan2(along.y, along.x), g, XM_ARCH_COLS[i])
	for grp in XM_GROUPS:
		var gap := TAU * float(grp) / XM_GROUPS
		for sd: float in [-1.0, 1.0]:
			var a := gap + sd * 0.11
			_xm_light_tree(c.w(cos(a) * (XM_STALL_R + 3.5), sin(a) * (XM_STALL_R + 3.5)), g, grp * 2 + int(sd > 0.0))
		# and one more on the rink side of every gap, between the boards and the stalls
		_xm_light_tree(c.w(cos(gap) * (XM_STALL_R - 3.4), sin(gap) * (XM_STALL_R - 3.4)), g, 40 + grp)
	# light trees along the house fronts at the corners and round the big tree (the photo: "as many
	# of the light trees as there are", F 12 Dec)
	for q: Vector2 in [Vector2(-36.5, -9.0), Vector2(-36.5, 9.0), Vector2(36.5, -9.0), Vector2(36.5, 9.0),
			Vector2(-14.0, -27.0), Vector2(14.0, -27.0), Vector2(-14.0, 27.0), Vector2(14.0, 27.0),
			Vector2(-24.0, -26.0), Vector2(-35.0, -14.5)]:
		_xm_light_tree(c.w(q.x, q.y), g, int(q.x * 3.0 + q.y))


## A white LED tree, 4.6 m: a lit trunk forking into branches, bulbs along them.
func _xm_light_tree(at: Vector2, g: float, seed: int) -> void:
	var t: XmKit.Ctx = XmKit.Ctx.new(self, at, float(seed) * 0.7, g)
	t.noroof(true)
	t.lbeam(Vector3(0, 0, 0), Vector3(0, 0, 2.4), 0.14, XM_LED, M_LAMP)
	var tips: Array[Vector3] = []
	for k in 5:
		var a := TAU * float(k) / 5.0
		var y0 := 1.7 + 0.25 * float(k % 2)
		var mid := Vector3(cos(a) * 0.7, sin(a) * 0.7, y0 + 1.0)
		t.lbeam(Vector3(0, 0, y0), mid, 0.09, XM_LED, M_LAMP)
		for sd: float in [-0.45, 0.45]:
			var tip := Vector3(cos(a + sd) * 1.6, sin(a + sd) * 1.6, y0 + 2.4 + 0.3 * sd)
			t.lbeam(mid, tip, 0.06, XM_LED, M_LAMP)
			tips.append(tip)
			for q in 3:
				var p := mid.lerp(tip, (float(q) + 1.0) / 3.0)
				t.lbulb(p.x, p.y, p.z, 0.09, Color("#fff4dc"))
	t.done()


## The tree in the north corner: a fir with warm and gold baubles, a star, gold gift boxes round its
## foot and a lit angel beside it.
func _xm_tree(c: XmKit.Ctx) -> void:
	var g := _xm_top
	var at := c.w(XM_TREE.x, XM_TREE.y)
	var t: XmKit.Ctx = XmKit.Ctx.new(self, at, XM_YAW, g)
	t.prism(0, 0, 3.0, 12, 0.0, 0.35, Color("#3a2a20"), Color("#4a3628"))
	t.fir(0, 0, XM_TREE_H, false, false, Color("#2b5a32"))
	t.noroof(true)
	var tiers := 7
	for k in tiers:
		var f := float(k) / tiers
		var y := 1.6 + f * (XM_TREE_H - 2.4)
		var r := XM_TREE_H * 0.34 * (1.0 - f * 0.85) + 0.15
		t.bulb_ring(0, 0, r, y, 10 + int(10.0 * (1.0 - f)), 0.17, [XM_WARM, XM_GOLD, Color("#d6252c"), XM_LED], M_LAMP, f * 2.0)
	t.done()
	_xm_star(t, 0.0, 0.0, XM_TREE_H + 0.9, 0.85, XM_GOLD)
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		var p := t.w(cos(a) * 2.6, sin(a) * 2.6)
		XmKit.gift_box(self, p, a, g + 0.35, 0.9 + 0.25 * float(k % 3), XM_GOLD if k % 2 == 0 else Color("#c01c28"))
	XmKit.led_figure(self, t.w(4.2, 2.0), XM_YAW + PI, g, 1)
	_collide(_circle(at, 3.2, 12))


## A gold eight-pointed star in two crossed planes at local (lu, lv), its centre y over the ground.
func _xm_star(c: XmKit.Ctx, lu: float, lv: float, y: float, r: float, col: Color) -> void:
	_no_roof = true
	var pts: Array = XmKit._star_pts(r, y)
	for plane in 2:
		var ax: Vector2 = c.u if plane == 0 else c.v
		var base := c.w(lu, lv)
		var cen := Vector3(base.x, c.g + y, base.y)
		for k in pts.size():
			var a: Vector2 = pts[k]
			var b: Vector2 = pts[(k + 1) % pts.size()]
			var pa := Vector3(base.x + ax.x * a.x, c.g + a.y, base.y + ax.y * a.x)
			var pb := Vector3(base.x + ax.x * b.x, c.g + b.y, base.y + ax.y * b.x)
			c.tri(cen, pa, pb, col, M_LAMP)
			c.tri(cen, pb, pa, col, M_LAMP)


# --- Plac Zamkowy: the legends' installations (the city's carousel of 4 Dec 2026) -----------------

## The WARSZAWA letters on the terrace over Trasa W-Z, facing the square's south-west (the city's
## reel: a star on top, then W, ARS, ZAWA, each letter solid colour in bulbs, ~2.5 people tall).
const XZ_LETTERS := Vector2(-696.0, -1472.0)
const XZ_LETTERS_YAW := -0.785       # local -v (the face) towards the south-west
const XZ_PIX := 0.34
## The maze of turquoise LED walls with the golden fish at its mouth and a gold ball in the middle.
const XZ_MAZE := Vector2(-716.0, -1487.0)
const XZ_MAZE_HALF := 8.6
const XZ_PANEL_W := 1.3
const XZ_PANEL_H := 2.4
const XZ_GOLD_PANEL := Color("#f2df8c")
## The other legends along the square's west side: the Golden Duck with her crown, the Wars i Sawa
## photo frame (the tree behind it from the west), the lit book "Legendy o Bazyliszku", the gold
## sleigh drawn by swans by the castle.
const XZ_DUCK := Vector2(-699.0, -1481.0)
const XZ_FRAME := Vector2(-718.0, -1513.0)
const XZ_BOOK := Vector2(-724.0, -1502.0)
const XZ_SLEIGH := Vector2(-684.0, -1492.0)
const XZ_TEAL := Color("#2fd6c8")
const XZ_TEAL_DARK := Color("#127a86")
const XZ_LETTER_COLS := [Color("#ff3b30"), Color("#2f7bff"), Color("#2fd05a"), Color("#ffcc22"), Color("#ff8a1f"),
		Color("#c94dff"), Color("#ff3b8a"), Color("#30c6ff")]


func _find_zamkowy_swieta() -> void:
	var zones: Array = []
	for c: Vector2 in [XZ_LETTERS, XZ_DUCK, XZ_FRAME, XZ_BOOK, XZ_SLEIGH]:
		zones.append(_circle(c, 3.0, 10))
	zones.append(_circle(XZ_MAZE, XZ_MAZE_HALF + 1.0, 20))
	_add_site("zamkowy_swieta", zones)


func _build_zamkowy_swieta(_site: Dictionary) -> void:
	_xz_letters()
	_xz_maze()
	_xz_duck()
	_xz_frame()
	_xz_book()
	_xz_sleigh()
	_mode = M_STONE
	_no_roof = false


## One glyph as lit pixel cubes on the frame `c`, its left edge at local u = `u0` (reading along -u
## from the -v side, as bulb_word), its bottom at y.
func _xz_glyph(c: XmKit.Ctx, ch: String, u0: float, y: float, col: Color) -> void:
	for q: Vector2i in _pow_glyph(ch):
		var row := 8 - q.y
		var cu := u0 - (float(q.x) + 0.5) * XZ_PIX
		var cy := y + float(row) * XZ_PIX
		c.box(cu - XZ_PIX * 0.5, cu + XZ_PIX * 0.5, -0.18, 0.18, cy, cy + XZ_PIX, col, XmKit.CLEAR, M_LAMP)
		c.lbulb(cu, -0.21, cy + XZ_PIX * 0.5, 0.06, Color("#fff4dc"))


func _xz_row(c: XmKit.Ctx, text: String, y: float, col0: int) -> void:
	var w := 0.0
	for ch in text:
		w += float(_pow_glyph_w(ch) + 1) * XZ_PIX
	w -= XZ_PIX
	var at := w * 0.5
	var k := col0
	for ch in text:
		_xz_glyph(c, ch, at, y, XZ_LETTER_COLS[k % XZ_LETTER_COLS.size()])
		at -= float(_pow_glyph_w(ch) + 1) * XZ_PIX
		k += 1


func _xz_letters() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_LETTERS, XZ_LETTERS_YAW)
	c.noroof(true)
	c.box(-4.2, 4.2, -0.6, 0.6, 0.0, 0.35, Color("#2a2c30"), Color("#34363c"))
	_xz_row(c, "ZAWA", 0.45, 3)
	_xz_row(c, "ARS", 0.45 + 7.4 * XZ_PIX, 0)
	_xz_row(c, "W", 0.45 + 14.8 * XZ_PIX, 0)
	_xm_star(c, 0.0, 0.0, 0.45 + 22.6 * XZ_PIX, 0.9, XM_GOLD)
	# Christmas-bulb shapes either side (the reel): a coloured bulb on a gold cap.
	for sd: float in [-1.0, 1.0]:
		for k in 2:
			var cu := sd * (3.0 - 0.9 * float(k))
			var cy := 2.2 + 2.6 * float(k)
			var col: Color = XZ_LETTER_COLS[(k * 3 + int(sd > 0.0)) % XZ_LETTER_COLS.size()]
			c.sphere(cu, 0.0, cy, 0.42, 8, 5, col, M_LAMP)
			c.frustum(cu, 0.0, 0.25, cy + 0.32, 0.18, cy + 0.6, 6, XM_GOLD)
	c.done()
	_collide(PackedVector2Array([c.w(-4.2, -0.6), c.w(4.2, -0.6), c.w(4.2, 0.6), c.w(-4.2, 0.6)]))


## The maze: 2.4 m walls of turquoise LED panels on a square grid, a gold ball in the middle, the
## golden fish on a dark plinth at its mouth (the south side).
func _xz_maze() -> void:
	# F 12 Dec photo from above (people for scale, ~1.7 m): about 80 separate LED mesh panels,
	# each ~1.3 m wide and ~2.4 m tall, a bright frame round a glowing teal (a few warm gold)
	# face, stood in folded rows that make a round, star-like maze ~18 m across; a gold lattice egg
	# on a white plinth in the middle. Here: three folded rings (r 3, 5.8, 8.6) with gaps and short
	# folded spokes between them, every panel its own box with a lit frame.
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_MAZE, 0.0)
	c.noroof(true)
	var rings := [[3.0, [0.4, 3.5]], [5.8, [1.6, 3.9, 5.6]], [XZ_MAZE_HALF, [PI * 0.5, 0.2, 2.6, 4.2]]]
	var n_panel := 0
	for ri in rings.size():
		var r: float = rings[ri][0]
		var gaps: Array = rings[ri][1]
		var n := int(round(TAU * r / XZ_PANEL_W))
		for k in n:
			var a := TAU * (float(k) + 0.5) / n
			var skip := false
			for gp: float in gaps:
				if absf(wrapf(a - gp, -PI, PI)) < XZ_PANEL_W * 0.75 / r:
					skip = true
			if skip:
				continue
			# folded: every other panel stands 0.3 m further out and turned 14 degrees
			var fold := 1.0 if k % 2 == 0 else -1.0
			var rr := r + 0.15 * fold
			_xz_panel(c, Vector2(cos(a), sin(a)) * rr, a + PI * 0.5 + 0.24 * fold, n_panel)
			n_panel += 1
	# the spokes: folded pairs between the rings, at alternating angles so the ways wind
	for k in 8:
		var a := TAU * float(k) / 8.0 + 0.2
		var r0 := 3.6 if k % 2 == 0 else 6.4
		for q in 2:
			var rr := r0 + XZ_PANEL_W * (float(q) + 0.5) * 0.95
			var fold := 1.0 if q == 0 else -1.0
			_xz_panel(c, Vector2(cos(a), sin(a)) * rr + Vector2(-sin(a), cos(a)) * 0.2 * fold, a + 0.3 * fold, n_panel)
			n_panel += 1
	# the gold lattice egg on its white plinth
	c.prism(0.0, 0.0, 0.55, 12, 0.0, 0.55, Color("#eceae4"), Color("#f4f2ec"))
	var egg_y := 0.55 + 0.95
	var lat := 5
	var mer := 8
	var pts: Array = []
	for i in lat + 1:
		var t := -1.0 + 2.0 * float(i) / lat
		var row: Array = []
		for m in mer:
			var b := TAU * float(m) / mer + 0.39 * float(i % 2)
			var rad := 0.72 * sqrt(maxf(0.0, 1.0 - t * t)) * (1.0 - 0.12 * t)
			row.append(Vector3(cos(b) * rad, sin(b) * rad, egg_y + t * 0.95))
		pts.append(row)
	for i in lat:
		for m in mer:
			var p0: Vector3 = pts[i][m]
			c.lbeam(p0, pts[i + 1][m], 0.07, XM_GOLD, M_LAMP)
			c.lbeam(p0, pts[i + 1][(m + 1) % mer], 0.07, Color("#ffd98a"), M_LAMP)
	c.sphere(0.0, 0.0, egg_y, 0.42, 10, 6, Color("#ffe6a8"), M_LAMP)
	c.done()
	_collide(c.ring(0.0, 0.0, XZ_MAZE_HALF + 0.4, 16, 0.0))
	_xz_fish(XZ_MAZE + Vector2(0.0, XZ_MAZE_HALF + 2.6))


## One maze panel: a thin glowing face (teal, every fifth warm gold) in a bright frame, `pos` its
## foot's middle in the maze's frame, `ang` the way it runs.
func _xz_panel(c: XmKit.Ctx, pos: Vector2, ang: float, k: int) -> void:
	var hw := XZ_PANEL_W * 0.5
	var face := XZ_GOLD_PANEL if k % 5 == 2 else XZ_TEAL
	c.pbox(pos.x, pos.y, ang, hw - 0.04, 0.03, 0.05, XZ_PANEL_H - 0.04, face, face, M_LAMP)
	var e := Vector2(cos(ang), sin(ang)) * hw
	var a := pos - e
	var b := pos + e
	var rim := Color("#eafffb") if face == XZ_TEAL else Color("#fff1c8")
	c.lbeam(Vector3(a.x, a.y, 0.0), Vector3(a.x, a.y, XZ_PANEL_H), 0.06, rim, M_LAMP)
	c.lbeam(Vector3(b.x, b.y, 0.0), Vector3(b.x, b.y, XZ_PANEL_H), 0.06, rim, M_LAMP)
	c.lbeam(Vector3(a.x, a.y, XZ_PANEL_H), Vector3(b.x, b.y, XZ_PANEL_H), 0.06, rim, M_LAMP)


## The golden fish (the Złota Rybka legend): an arched gold body of lit segments leaping from a dark
## plinth, its open mouth up, a teal fin and tail.
func _xz_fish(at: Vector2) -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, at, 0.4)
	c.noroof(true)
	c.box(-1.0, 1.0, -0.8, 0.8, 0.0, 0.5, Color("#26282e"), Color("#33353c"))
	var prev := Vector3.ZERO
	for k in 9:
		var t := float(k) / 8.0
		var q := Vector3(0.9 * sin(t * PI * 1.3) - 0.3, 0.0, 0.7 + t * 3.0)
		var r := 0.55 * sin(PI * (0.15 + 0.8 * t)) + 0.15
		c.sphere(q.x, q.y, q.z, r, 10, 6, Color("#f0b83a") if k % 2 == 0 else Color("#e09a28"), M_LAMP)
		if k > 0:
			c.lbeam(prev, q, 0.1, Color("#ffe08a"), M_LAMP)
		prev = q
	c.prism(prev.x, prev.y, 0.32, 10, prev.z + 0.3, prev.z + 0.42, Color("#ffd84a"), Color("#ffd84a"), M_LAMP)
	c.panel(-0.6, 0.0, PI * 0.5, [Vector2(-0.2, 0.9), Vector2(0.9, 0.5), Vector2(0.4, 1.5)], XZ_TEAL, M_LAMP, true)
	c.done()


## The Golden Duck: a gold body and a raised wing of lit lines, an orange beak and feet, a gold crown
## and a pearl necklace, on a low dark stage.
func _xz_duck() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_DUCK, -0.785)
	c.noroof(true)
	c.box(-2.2, 2.2, -1.6, 1.6, 0.0, 0.3, Color("#26282e"), Color("#33353c"))
	var gold := Color("#f2c24a")
	c.sphere(0.3, 0.0, 1.5, 1.15, 14, 8, gold, M_LAMP)
	c.sphere(-0.9, 0.0, 1.35, 0.7, 10, 6, gold.darkened(0.05), M_LAMP)
	c.frustum(0.9, 0.0, 0.42, 2.3, 0.32, 3.3, 10, gold, XmKit.CLEAR, M_LAMP)
	c.sphere(0.95, 0.0, 3.55, 0.5, 12, 7, gold, M_LAMP)
	c.frustum(1.35, 0.0, 0.18, 3.5, 0.05, 3.45, 6, Color("#ff8a1f"))
	c.lbeam(Vector3(1.4, 0.0, 3.48), Vector3(1.9, 0.0, 3.35), 0.16, Color("#ff8a1f"), M_LAMP)
	for sd: float in [-0.4, 0.4]:
		c.box(0.0, 0.7, sd - 0.25, sd + 0.25, 0.3, 0.38, Color("#ff8a1f"), XmKit.CLEAR, M_LAMP)
	# The crown: a gold ring with five points and white bulbs on them.
	c.prism(0.95, 0.0, 0.34, 10, 3.95, 4.15, XM_GOLD, XM_GOLD, M_LAMP)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var pu := 0.95 + cos(a) * 0.3
		var pv := sin(a) * 0.3
		c.lbeam(Vector3(pu, pv, 4.1), Vector3(pu, pv, 4.5), 0.08, XM_GOLD, M_LAMP)
		c.lbulb(pu, pv, 4.55, 0.07, Color("#fff4dc"))
	c.bulb_ring(0.85, 0.0, 0.48, 2.5, 12, 0.07, [Color("#2a2a30")], M_STONE)
	# The raised wing: a fan of lit lines from the shoulder, white bulbs at the tips.
	for k in 6:
		var a := deg_to_rad(20.0 + 12.0 * float(k))
		var tip := Vector3(-0.2 - cos(a) * 2.6, -1.0, 1.9 + sin(a) * 2.2)
		c.lbeam(Vector3(0.2, -0.7, 1.9), tip, 0.08, gold, M_LAMP)
		c.lbulb(tip.x, tip.y, tip.z, 0.09, Color("#fff4dc"))
	c.done()
	_collide(c.ring(0.0, 0.0, 2.2, 8))


## The Wars i Sawa frame: a 5 x 3.6 m photo frame outlined in white and blue bulbs, blue waves along
## its foot, a teal mermaid's tail curling over the corner and the names in bulbs.
func _xz_frame() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_FRAME, PI * 0.5)
	c.noroof(true)
	var hw := 2.5
	var y0 := 0.4
	var y1 := 4.0
	var rim := [Vector2(-hw, y0), Vector2(hw, y0), Vector2(hw, y1), Vector2(-hw, y1)]
	c.poly(rim, 0.0, 0.22, Color("#dbe8ff"), true)
	c.poly_bulbs(rim + [rim[0]], 0.0, 0.3, 0.08, Color("#f4f8ff"))
	for k in 8:
		var cu := -hw + 0.3 + float(k) * 0.62
		c.panel(cu, 0.0, -PI * 0.5, [Vector2(-0.32, y0), Vector2(0.32, y0), Vector2(0.2, y0 + 0.55), Vector2(-0.1, y0 + 0.7)],
				Color("#2f6fff") if k % 2 == 0 else Color("#7ec8ff"), M_LAMP, true)
	c.panel(hw - 0.4, 0.0, -PI * 0.5, [Vector2(-0.9, y1 - 0.2), Vector2(0.4, y1 + 0.7), Vector2(0.6, y1 - 0.6), Vector2(0.1, y1 - 1.3)],
			XZ_TEAL, M_LAMP, true)
	XmKit.bulb_word(c, "WARS I SAWA", 0.0, -0.08, y0 + 0.75, 0.6, Color("#ffffff"), 0.05)
	for sd: float in [-1.0, 1.0]:
		c.box(sd * hw - 0.2, sd * hw + 0.2, -0.3, 0.3, 0.0, y0, Color("#26282e"))
	c.done()


## The lit book "Legendy o Bazyliszku": an open book 3.6 m wide leaning back on a low stand, its
## pages lit cream, a gold edge and the title in bulbs.
func _xz_book() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_BOOK, -PI * 0.5)
	c.noroof(true)
	c.box(-1.9, 1.9, -0.5, 0.9, 0.0, 0.4, Color("#3a2a20"), Color("#4a3628"))
	var lean := 0.6
	for sd: float in [-1.0, 1.0]:

		c.quad(c.p(0.0, 0.0, 0.5), c.p(sd * 1.8, -0.1, 0.55), c.p(sd * 1.8, lean, 2.9), c.p(0.0, lean - 0.1, 2.85),
				Color("#fff0cc"), M_LAMP, Vector3.ZERO, true)
		c.lbeam(Vector3(sd * 1.82, -0.1, 0.55), Vector3(sd * 1.82, lean, 2.9), 0.1, XM_GOLD, M_LAMP)
	XmKit.bulb_word(c, "LEGENDY", 0.95, 0.2, 1.9, 0.38, Color("#b0322a"), 0.035)
	c.done()


## The gold sleigh drawn by two swans: a scrolled gold body on runners, the swans' white lit bodies
## and curved necks in front.
func _xz_sleigh() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_SLEIGH, PI)
	c.noroof(true)
	c.lbeam(Vector3(-1.6, -0.7, 0.15), Vector3(1.8, -0.7, 0.15), 0.12, Color("#cfd8ff"), M_LAMP)
	c.lbeam(Vector3(-1.6, 0.7, 0.15), Vector3(1.8, 0.7, 0.15), 0.12, Color("#cfd8ff"), M_LAMP)
	c.box(-1.5, 0.8, -0.75, 0.75, 0.35, 1.1, Color("#e3b34a"), Color("#c99a38"), M_LAMP)
	c.box(-1.5, -0.9, -0.75, 0.75, 1.1, 2.0, Color("#e3b34a"), Color("#f0c860"), M_LAMP)
	c.poly([Vector2(0.8, 1.1), Vector2(1.5, 1.4), Vector2(1.9, 0.9), Vector2(1.6, 0.5)], -0.75, 0.1, Color("#ffd84a"))
	c.poly([Vector2(0.8, 1.1), Vector2(1.5, 1.4), Vector2(1.9, 0.9), Vector2(1.6, 0.5)], 0.75, 0.1, Color("#ffd84a"))
	for sd: float in [-0.6, 0.6]:
		c.sphere(3.0, sd, 0.9, 0.6, 10, 6, Color("#f4f0e6"), M_LAMP)
		var neck := [Vector3(3.4, sd, 1.2), Vector3(3.7, sd, 1.9), Vector3(3.5, sd, 2.5), Vector3(3.8, sd, 2.7)]
		for k in 3:
			c.lbeam(neck[k], neck[k + 1], 0.16, Color("#f4f0e6"), M_LAMP)
		c.lbeam(neck[3], neck[3] + Vector3(0.35, 0.0, -0.1), 0.1, Color("#ff8a1f"), M_LAMP)
	c.done()
	_collide(c.ring(0.6, 0.0, 2.6, 8))
