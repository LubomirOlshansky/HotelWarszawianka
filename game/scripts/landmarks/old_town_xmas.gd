extends "res://scripts/landmarks/shared.gd"
## The Old Town's Christmas 2026 (F, 2026-12-11: "model it all, it's beautiful", for the Santa-hat
## boar reel and for players December to February). The city's new three-year set (2026-2029,
## lit 4 December to 14 February): on the Rynek the round ice rink round the Syrenka under a
## net of warm bulb strings fanning from two poles beside the boards, a ring of wooden stalls, white
## light trees and coloured light arches at the ways in, the gold-lit tree in the north corner with
## gold gifts and a lit angel. One link of landmarks.gd's base chain (TD-10): it uses this file,
## common.gd, the facade kit and the Jarmark's object kit (jarmark_kit.gd, a kit, not an area).
## Refs (never shipped): /mnt/project-files/boar-santa-reel/refs/rynek-2026/ (the city's own
## carousel of 4 Dec 2026, drone photos of 29 Nov and 5 Dec 2026, the rink's opening).
## Spec docs/landmarks/specs/rynek_swieta.md. It stands at Christmas only (landmarks.gd XMAS_SITES;
## weather.gd `xmas` says when), like the Jarmark and the Zamkowy tree.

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
const XM_ICE := Color("#f6f4ee")  # 2026-12-23: cream white, as the drone photos show it, was a blue pond by day
const XM_BOARD := Color("#f2f3f4")
const XM_GLASS := Color("#a9bcc4")  # the boards are clear panels between white posts, a white banner on some
## The canopy (F's night photo of 6 Dec 2026 and the city's drone shot): no mast in the pond, the
## Syrenka stands clear. Two slim dark poles stand just outside the boards, one each side of the
## rink along the square's long axis (the photo: back-left by the white cabins, front-right); each
## pole top is a tent peak from which warm bulb strings fan down to the stalls' backs and the
## gold-poled light trees at the ways in (tied at XM_EDGE_Y, a festoon of big bulbs from pole to
## pole round the market: `_xm_edge`), and every third anchor also takes a long string from the far pole
## across the ice, so the two fans overlap into one net of light over the rink.
const XM_POLES := [Vector2(-17.6, -3.75), Vector2(17.6, -3.75)]  # 18 m out at 192 and 348 degrees
const XM_POLE_H := 10.0
## Where the strings and the edge's festoon are tied on the outer light trees' gold poles.
const XM_EDGE_Y := 4.6
const XM_STEEL := Color("#2e3034")
const XM_POLE_GOLD := Color("#d6a43c")
## The anchors' ring: the stalls' back eaves (r 24, 2.7 m) and, in the gaps, the light trees.
const XM_ANCHOR_R := 24.0
const XM_ANCHOR_Y := 2.7
const XM_ANCHORS_PER_GROUP := 8
## Every XM_FAR_EVERY-th anchor also takes a string from the far pole (the photo: the strings over
## the ice are fewer than round the peaks).
const XM_FAR_EVERY := 2
## Bulbs along a string every XM_BULB_STEP metres, XM_BULB half-size (a lit tetrahedron, so a dot
## of 3-4 px at the reel's 80 m view, under a skater's size (2026-12-23); the kit's 1.25 m diamonds read as a dotted line, not a net).
const XM_BULB_STEP := 1.1
const XM_BULB := 0.11
## The strings' cord: lit, warm and thin (a line of light at night, a pale cord by day).
const XM_CORD := 0.028
const XM_CORD_COL := Color("#7d6242")  # 12 Dec: a dim warm cord by day, glowing at night; 23 Dec: dimmer, the skaters come first
const XM_WARM2 := Color("#ffe4a8")
## The stalls: groups of three on a ring, gaps at the eight ways in.
const XM_STALL_R := 22.5
## The stalls' planks (the 2026 set: brown wooden chalets, not white ones).
const XM_STALL_ROOF := Color("#4a4440")
const XM_WOOD := [Color("#9a6b43"), Color("#8a5c39"), Color("#a87a4e")]
const XM_GROUPS := 8
const XM_PER_GROUP := 3
## The tree in the north corner (the drone photos: by the Dekert side, near the corner): tall and
## slim, 13.5 m with a 2.8 m foot radius (the night photo: about 2.5 times as tall as wide).
const XM_TREE := Vector2(-31.0, -21.0)
const XM_TREE_H := 13.5
const XM_TREE_R := 2.8
const XM_WARM := Color("#ffd9a0")
const XM_LED := Color(0.9, 0.94, 1.0)
const XM_GOLD := Color("#e8b030")
const XM_WIRE := Color("#2b2c2f")
## The arches' colours, one to each way in along the axes (the photos: teal-green, blue, white, gold).
const XM_ARCH_COLS := [Color("#3fe0a0"), Color("#4a8cff"), Color("#f4f0e6"), Color("#ffc94d")]

var _xm_top := 0.0


func _find_rynek_swieta() -> void:
	# The laser scan's four "trees" inside the market are its parasols of 2018: no trees stand here.
	for t: Vector2 in [Vector2(-835.9, -1769.9), Vector2(-827.8, -1777.7), Vector2(-772.7, -1745.3), Vector2(-772.8, -1739.4)]:
		tree_free.append([t, 2.5])  # the bake moves a tree up to 2 m off a road
	# The yard's three big trees behind the Zakrzewski side: chestnuts, bare first of all kinds.
	for t: Array in [[Vector2(-763.6, -1679.5), 15.0], [Vector2(-762.4, -1679.5), 13.5], [Vector2(-757.7, -1672.4), 15.5]]:
		tree_set.append([t[0], 0.6, t[1], 3.4, 2])  # map_builder TreeKind.CHESTNUT
	# Behind the Barss side: roofs stand where the scan's biggest crown was; the other one smaller.
	for t: Vector2 in [Vector2(-781.7, -1820.2), Vector2(-781.6, -1821.2)]:
		tree_free.append([t, 2.0])
	tree_set.append([Vector2(-791.4, -1827.4), 0.6, 13.0, 3.0, 2])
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
	_xm_keep_guest("syrenka")


## The rink, its LED rim and the canopy's strings lie over the Syrenka's fountain and mark its
## picking cells as this site's: give them back, so a tap on the statue still opens her card
## (check_landmarks, 2026-12-12).
func _xm_keep_guest(key: String) -> void:
	var cell: float = map.ROOF_CELL
	for k in sites.size():
		if sites[k]["key"] != key:
			continue
		var box: Rect2 = sites[k]["box"]
		var i0 := maxi(floori((box.position.x - map._roof_x0) / cell), 0)
		var i1 := mini(floori((box.end.x - map._roof_x0) / cell), map._roof_nx - 1)
		var j0 := maxi(floori((box.position.y - map._roof_z0) / cell), 0)
		var j1 := mini(floori((box.end.y - map._roof_z0) / cell), map._roof_nz - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var q := Vector2(map._roof_x0 + (i + 0.5) * cell, map._roof_z0 + (j + 0.5) * cell)
				for z: PackedVector2Array in sites[k]["zone"]:
					if Geometry2D.is_point_in_polygon(q, z):
						_pick.encode_u16((j * map._roof_nx + i) * 2, k + 1)
						break
		return


## The rink: ice from the fountain's railing to the boards, clear boards between white posts, a gap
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
		if k == n / 2 - 1 or k == n / 2:
			continue  # the way in, towards -u by the pole and the skate hire (F's 12 Dec drone photo)
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var p0 := o + c.dir(a0) * XM_RINK_R
		var p1 := o + c.dir(a1) * XM_RINK_R
		var q0 := o + c.dir(a0) * (XM_RINK_R + 0.12)
		var q1 := o + c.dir(a1) * (XM_RINK_R + 0.12)
		var out := ((p0 + p1) * 0.5 - o).normalized()
		var banner := k % 5 == 2
		_wall(q0, q1, g, g + XM_BOARD_H, out, XM_BOARD if banner else XM_GLASS)
		_wall(p1, p0, g + 0.08, g + XM_BOARD_H, -out, XM_BOARD.darkened(0.04) if banner else XM_GLASS.lightened(0.12))
		_cap(PackedVector2Array([p0, p1, q1, q0]) if not Geometry2D.is_polygon_clockwise(PackedVector2Array([p0, p1, q1, q0])) else PackedVector2Array([q0, q1, p1, p0]), g + XM_BOARD_H, XM_BOARD)
		# The white post between two panels and the kick board under them.
		var post := o + c.dir(a0) * (XM_RINK_R + 0.06)
		_beam(Vector3(post.x, g, post.y), Vector3(post.x, g + XM_BOARD_H + 0.04, post.y), 0.2, XM_BOARD, false)
		if not banner:
			var m0 := o + c.dir(a0) * (XM_RINK_R + 0.15)
			var m1 := o + c.dir(a1) * (XM_RINK_R + 0.15)
			_wall(m0, m1, g, g + 0.32, out, XM_BOARD)
			var i0 := o + c.dir(a0) * (XM_RINK_R - 0.03)
			var i1 := o + c.dir(a1) * (XM_RINK_R - 0.03)
			_wall(i1, i0, g + 0.08, g + 0.36, -out, XM_BOARD)
	# The boards' top: a dark fir garland swag on the outside of every board and warm bulbs all
	# along the top rail (F 12 Dec night photo: the rink ringed in light).
	for k in n:
		if k == n / 2 - 1 or k == n / 2:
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
	# The second ring of boards, round the fountain, and the blue lights round the pond.
	c.bulb_ring(0, 0, XM_RIM_OUT - 0.2, XM_RIM_H + 0.12 - (g - map.terrain_height(o.x, o.y)), 28, 0.09, [Color("#3a6dff"), Color("#7fb0ff")])
	for k in 20:
		var a := TAU * float(k) / 20.0
		var p: Vector2 = o + c.dir(a) * XM_ICE_IN
		var q: Vector2 = o + c.dir(a + TAU / 20.0) * XM_ICE_IN
		_wall(p, q, g + 0.08, g + 0.95, (p + q) * 0.5 - o, XM_GLASS.lightened(0.1))
		_wall(q, p, g + 0.08, g + 0.95, o - (p + q) * 0.5, XM_GLASS)
		_beam(Vector3(p.x, g + 0.98, p.y), Vector3(q.x, g + 0.98, q.y), 0.14, XM_BOARD, false)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 0.95, p.y), 0.14, XM_BOARD, false)
	# The skate hire: a white cabin between the rink and the stalls, by the way in.
	# (12 Dec: on the -u side by the pole, both drone photos; its window faces the rink's way in.)
	var hire: XmKit.Ctx = XmKit.Ctx.new(self, c.w(-17.2, 3.4), XM_YAW - PI * 0.5, g)
	hire.box(-2.0, 2.0, -1.0, 1.0, 0.0, 2.6, XM_BOARD, Color("#d9dcdf"))
	hire.rect_panel(0.0, 1.05, PI * 0.5, 3.0, 1.0, 2.1, Color("#cf8d4c"), M_LAMP)  # 5 cm off the wall (2 cm z-fought)
	hire.done()
	_collide(PackedVector2Array([hire.w(-2.0, -1.0), hire.w(2.0, -1.0), hire.w(2.0, 1.0), hire.w(-2.0, 1.0)]))
	# Code review 13 Dec: the boards, not the whole disc: the way in stays open (the old disc closed it with an
	# invisible wall). Each board a 0.6 m slab (thin ones let a car tunnel through), then the fountain.
	for k in n:
		if k == n / 2 - 1 or k == n / 2:
			continue
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		_collide(PackedVector2Array([o + c.dir(a0) * (XM_RINK_R - 0.45), o + c.dir(a1) * (XM_RINK_R - 0.45),
				o + c.dir(a1) * (XM_RINK_R + 0.15), o + c.dir(a0) * (XM_RINK_R + 0.15)]))
	_collide(_circle(o, XM_RIM_OUT + 0.2, 16))


## The anchor points of the canopy, local (u, v, height): eight over the backs of every stall group
## and one in each light tree each side of every gap.
func _xm_anchors() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for grp in XM_GROUPS:
		var gap := TAU * float(grp) / XM_GROUPS
		var mid := gap + TAU * 0.5 / XM_GROUPS
		for k in XM_ANCHORS_PER_GROUP:
			var a := mid + deg_to_rad(lerpf(-12.5, 12.5, float(k) / float(XM_ANCHORS_PER_GROUP - 1)))
			out.append(Vector3(cos(a) * XM_ANCHOR_R, sin(a) * XM_ANCHOR_R, XM_ANCHOR_Y))
		# the light tree on this side of the next gap (_xm_entrances: gap +- 0.11 rad, r + 3.5), its crown
		for sd: float in [-0.11, 0.11]:
			var b := gap + TAU / XM_GROUPS * (1.0 if sd < 0.0 else 0.0) + sd
			out.append(Vector3(cos(b) * (XM_STALL_R + 3.5), sin(b) * (XM_STALL_R + 3.5), XM_EDGE_Y))
	return out


## The canopy: the two poles (a dark 10 m tube on a wider foot, a bulb on top, a small collision
## circle each), one string from the nearer pole to every anchor, a second one from the far pole to
## every third anchor, and two strings from peak to peak.
func _xm_canopy(c: XmKit.Ctx) -> void:
	var g := _xm_top
	_no_roof = true
	var tops: Array[Vector3] = []
	for pv: Vector2 in XM_POLES:
		var at := c.w(pv.x, pv.y)
		var foot: float = minf(map.terrain_height(at.x, at.y) - g, 0.0)
		_xm_mast(c, pv, foot)
		_collide(_circle(at, 0.35, 6))
		tops.append(c.p(pv.x, pv.y, XM_POLE_H - 0.15))
	var anchors := _xm_anchors()
	for i in anchors.size():
		var a: Vector3 = anchors[i]
		var end := c.p(a.x, a.y, a.z)
		var d0 := Vector2(a.x, a.y).distance_to(XM_POLES[0])
		var d1 := Vector2(a.x, a.y).distance_to(XM_POLES[1])
		var near := 0 if d0 < d1 else 1
		var len_near := minf(d0, d1)
		_xm_string(c, tops[near], end, 0.25 + 0.035 * len_near, i)
		# some anchors also from the far pole: the long strings over the ice
		if i % XM_FAR_EVERY == 0:
			_xm_string(c, tops[1 - near], end, 0.6 + 0.05 * maxf(d0, d1), i + 1)
	_xm_edge(c)
	# between the two peaks, over the Syrenka
	_xm_string(c, tops[0], tops[1], 2.2, 7)
	_xm_string(c, tops[0], tops[1], 3.4, 13)


## One canopy pole at local pv (the photos from under it, canopy_DgVj42gjLe0_01 and
## canopy_Dgp483eiHPX_02): a foot plate, a thicker lower tube to 5.5 m with a sleeve collar, a slimmer
## upper tube, a hoop at the top where the strings are tied, a short finial with a bulb.
func _xm_mast(c: XmKit.Ctx, pv: Vector2, foot: float) -> void:
	c.prism(pv.x, pv.y, 0.3, 8, foot, 0.12, XM_STEEL.darkened(0.25), XM_STEEL.darkened(0.25))
	c.prism(pv.x, pv.y, 0.14, 8, 0.12, 5.5, XM_STEEL, XM_STEEL)
	c.prism(pv.x, pv.y, 0.18, 8, 5.5, 5.85, XM_STEEL.darkened(0.15), XM_STEEL.darkened(0.15))
	c.prism(pv.x, pv.y, 0.1, 8, 5.85, XM_POLE_H + 0.35, XM_STEEL, XM_STEEL)
	var hoop := c.ring(pv.x, pv.y, 0.5, 10)
	for k in 10:
		var q0: Vector2 = hoop[k]
		var q1: Vector2 = hoop[(k + 1) % 10]
		var y := c.g + XM_POLE_H - 0.05
		c.beam(Vector3(q0.x, y, q0.y), Vector3(q1.x, y, q1.y), 0.05, XM_STEEL)
	c.prism(pv.x, pv.y, 0.045, 6, XM_POLE_H + 0.35, XM_POLE_H + 0.9, XM_STEEL, XM_STEEL)
	c.lbulb(pv.x, pv.y, XM_POLE_H + 0.98, 0.12, XM_WARM2)


## The edge (tree_Dgp483eiHPX_03: big warm bulbs on a cord between the gold poles): a festoon from
## each outer light tree's pole to the next round the market, sagging 4 % of the span.
func _xm_edge(c: XmKit.Ctx) -> void:
	var poles: Array[Vector2] = []
	for grp in XM_GROUPS:
		var gap := TAU * float(grp) / XM_GROUPS
		for sd: float in [-0.11, 0.11]:
			poles.append(Vector2(cos(gap + sd), sin(gap + sd)) * (XM_STALL_R + 3.5))
	var n := poles.size()
	for k in n:
		var a := c.p(poles[k].x, poles[k].y, XM_EDGE_Y - 0.15)
		var e := c.p(poles[(k + 1) % n].x, poles[(k + 1) % n].y, XM_EDGE_Y - 0.15)
		var span := a.distance_to(e)
		var sag := span * 0.04
		var prev := a
		for q in range(1, 5):
			var t := float(q) / 4.0
			var at := a.lerp(e, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
			c.beam(prev, at, 0.035, XM_WIRE)
			prev = at
		var nb := maxi(2, ceili(span / 1.2))
		for q in range(1, nb):
			var t := float(q) / float(nb)
			_xm_dot(c, a.lerp(e, t) - Vector3.UP * (sag * 4.0 * t * (1.0 - t) + 0.22), 0.2, Color("#ffc878"), float(q + k))


## One canopy string from a pole top to e (world): a thin lit cord sagging in four pieces (at the
## reel's distance a string of close bulbs reads as a line of light, the photo's look) and bigger
## warm bulbs hanging under the same curve every XM_BULB_STEP m. The strings leave the pole from
## a ring round it at five heights and three sideways steps (`seed`), the bulbs start 1.6 m out,
## hang at four depths and turn by string, so the many strings at a peak never lie on one plane
## (check_mesh_quality's ZFIGHT).
func _xm_string(c: XmKit.Ctx, top: Vector3, e: Vector3, sag: float, seed: int) -> void:
	var out := Vector2(e.x - top.x, e.z - top.z).normalized()
	var side := Vector2(-out.y, out.x) * (0.07 * float((seed / 5) % 3) - 0.07)
	var a := top + Vector3(out.x * 0.16 + side.x, -0.08 * float(seed % 5), out.y * 0.16 + side.y)
	var prev := a
	for k in range(1, 5):
		var t := float(k) / 4.0
		var at := a.lerp(e, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		c.beam(prev, at, XM_CORD, XM_CORD_COL, M_LAMP)
		prev = at
	var n := maxi(3, ceili(a.distance_to(e) / XM_BULB_STEP))
	for k in range(1, n):
		var t := float(k) / float(n)
		if a.distance_to(e) * t < 1.6:
			continue
		var q := a.lerp(e, t) - Vector3.UP * (sag * 4.0 * t * (1.0 - t) + 0.03 + 0.03 * float(seed % 4))
		_xm_dot(c, q, XM_BULB, XM_WARM if (k + seed) % 3 != 0 else XM_WARM2, 2.4 * float(seed) + 0.4 * float(k))


## A lit dot: a three-sided pyramid without a floor (3 triangles, under half the kit's diamond),
## point up and turned by `rot`, so the many bulbs of the canopy and the tree cost little and read
## from every side the game's cameras look from (all from above). No floor: a thousand flat bulb
## floors at a peak would lie on shared planes (ZFIGHT).
func _xm_dot(c: XmKit.Ctx, q: Vector3, s: float, col: Color, rot := 0.0) -> void:
	var top := q + Vector3(0.0, s * 1.3, 0.0)
	var foot: Array[Vector3] = []
	for k in 3:
		var a := rot + TAU * float(k) / 3.0
		foot.append(q + Vector3(cos(a) * s, -s * 0.5, sin(a) * s))
	for k in 3:
		var p0: Vector3 = foot[k]
		var p1: Vector3 = foot[(k + 1) % 3]
		c.tri(top, p0, p1, col, M_LAMP, (top + p0 + p1) / 3.0 - q)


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
			XmKit.hut(self, at, yaw, g, XM_STALL_ROOF, false, seed, seed % 3 == 0, XM_WOOD[seed % XM_WOOD.size()])
			_xm_stall_back(XmKit.Ctx.new(self, at, yaw, g), seed)
			var h: XmKit.Ctx = XmKit.Ctx.new(self, at, yaw, g)
			_collide(PackedVector2Array([h.w(-1.7, -1.3), h.w(1.7, -1.3), h.w(1.7, 1.3), h.w(-1.7, 1.3)]))
			if k == 1 and grp % 2 == 0:
				for sd: float in [-1.0, 1.0]:
					_xm_candy_pole(h, sd * 1.75, -1.55)
			seed += 1


## What stands behind a stall, on the side the houses (and the reel's camera) see: a plank door,
## stacked crates or firewood, a lit strip of fairy light under the eave.
func _xm_stall_back(h: XmKit.Ctx, seed: int) -> void:
	var wood: Color = XM_WOOD[seed % XM_WOOD.size()]
	h.rect_panel(-0.75, 1.19, PI * 0.5, 0.85, 1.9, 1.98, wood.darkened(0.32))
	h.lbeam(Vector3(-1.75, 1.56, 2.24), Vector3(1.75, 1.56, 2.24), 0.09, XM_WARM, M_LAMP)
	var crate := Color("#a97c4a")
	match seed % 3:
		0:
			h.box(0.35, 1.05, 1.3, 1.85, 0.0, 0.5, crate, crate.darkened(0.35))
			h.box(0.45, 1.0, 1.35, 1.8, 0.5, 0.95, crate.lightened(0.12), Color("#b8402f"))
		1:
			h.box(0.1, 1.4, 1.3, 1.75, 0.0, 0.85, Color("#7a5638"), Color("#c99f6b"))
		2:
			h.prism(0.5, 1.65, 0.34, 8, 0.0, 0.95, Color("#6e4a30"), Color("#3a3028"))
			h.prism(1.25, 1.65, 0.34, 8, 0.0, 0.95, Color("#7b5436"), Color("#3a3028"))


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
			_xm_light_tree(c.w(cos(a) * (XM_STALL_R + 3.5), sin(a) * (XM_STALL_R + 3.5)), g, grp * 2 + int(sd > 0.0), true)
		# and one more on the rink side of every gap, between the boards and the stalls
		_xm_light_tree(c.w(cos(gap) * (XM_STALL_R - 3.4), sin(gap) * (XM_STALL_R - 3.4)), g, 40 + grp)
	# light trees along the house fronts at the corners and round the big tree (the photo: "as many
	# of the light trees as there are", F 12 Dec)
	for q: Vector2 in [Vector2(-36.5, -9.0), Vector2(-36.5, 9.0), Vector2(36.5, -9.0), Vector2(36.5, 9.0),
			Vector2(-14.0, -27.0), Vector2(14.0, -27.0), Vector2(-14.0, 27.0), Vector2(14.0, 27.0),
			Vector2(-24.0, -26.0), Vector2(-35.0, -14.5)]:
		# the two by the tree stand on tall gold poles like the photo's (tree_Dgp483eiHPX_03)
		_xm_light_tree(c.w(q.x, q.y), g, int(q.x * 3.0 + q.y), q.y < -14.0 and q.x < -20.0)


## A white LED tree on a gold pole (tree_Dgp483eiHPX_03): a gold box at its foot, the pole wrapped
## in warm light, a crown of LED branches. `tall`: the edge's poles (the net is tied on them at
## XM_EDGE_Y), 6.4 m; else 4.6 m.
func _xm_light_tree(at: Vector2, g: float, seed: int, tall := false) -> void:
	var t: XmKit.Ctx = XmKit.Ctx.new(self, at, float(seed) * 0.7, g)
	t.noroof(true)
	var fork := 4.3 if tall else 2.4
	var s := 1.2 if tall else 1.0
	t.box(-0.45, 0.45, -0.45, 0.45, 0.0, 0.6, XM_GOLD.darkened(0.3), XM_GOLD.darkened(0.15))
	t.lbeam(Vector3(0, 0, 0.6), Vector3(0, 0, fork), 0.15, XM_POLE_GOLD, M_LAMP)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var y0 := fork - 0.7 + 0.25 * float(k % 2)
		var mid := Vector3(cos(a) * 0.7 * s, sin(a) * 0.7 * s, y0 + 1.0 * s)
		t.lbeam(Vector3(0, 0, y0), mid, 0.09, XM_LED, M_LAMP)
		for sd: float in [-0.45, 0.45]:
			var tip := Vector3(cos(a + sd) * 1.6 * s, sin(a + sd) * 1.6 * s, y0 + (2.4 + 0.3 * sd) * s)
			t.lbeam(mid, tip, 0.06, XM_LED, M_LAMP)
			for q in 3:
				var p := mid.lerp(tip, (float(q) + 1.0) / 3.0)
				t.lbulb(p.x, p.y, p.z, 0.09, Color("#fff4dc"))
	t.done()
	_collide(_circle(at, 0.5, 6))


## The tree in the north corner (the night photo: a tall slim fir covered all over in warm gold
## lights, so it glows gold, red baubles, a star on top): six tiers of needles round a trunk, eight
## strands of gold and warm dots wound round them, red baubles between; gold gift boxes round its
## foot and a lit angel beside it. By day the green tiers show through the strands.
func _xm_tree(c: XmKit.Ctx) -> void:
	var g := _xm_top
	var at := c.w(XM_TREE.x, XM_TREE.y)
	var t: XmKit.Ctx = XmKit.Ctx.new(self, at, XM_YAW, g)
	# The dais (the photo: a red skirt painted with folk flowers).
	t.prism(0, 0, 3.0, 16, 0.0, 0.6, Color("#b81d26"), Color("#4a3628"))
	t.noroof(true)
	var folk := [Color("#f2c230"), Color("#2f6fd0"), Color("#3fa64a"), Color("#f4efe6")]
	for k in 16:
		var a := TAU * (float(k) + 0.5) / 16.0
		t.round_panel(cos(a) * 2.96, sin(a) * 2.96, a, 0.2, 0.3, 8, folk[k % 4], M_STONE, 0.04)
		t.round_panel(cos(a) * 2.96, sin(a) * 2.96, a, 0.08, 0.3, 6, Color("#b81d26"), M_STONE, 0.07)
	t.noroof(false)
	t.prism(0, 0, 0.3, 6, 0.6, 2.15, Color("#4a3426"))
	var tiers := _xm_tree_tiers()
	for k in tiers.size():
		var tr: Vector4 = tiers[k]  # (y0, r0, y1, r1)
		t.frustum(0, 0, tr.y, tr.x, tr.w, tr.z, 10, Color("#2f6236") if k % 2 == 0 else Color("#295a30"),
				XmKit.CLEAR, M_STONE, -1.0, 0.31 * float(k))
	t.noroof(true)
	# The light strands: helices on the needles' outer surface from the lowest tier to the top.
	var strands := 8
	var turns := 6.0
	var y_lo := tiers[0].x + 0.15
	var y_hi := XM_TREE_H - 0.5
	for s in strands:
		var a0 := TAU * float(s) / strands
		var steps := 150
		for k in steps:
			var f := (float(k) + 0.5 * float(s % 2)) / steps
			var y := lerpf(y_lo, y_hi, f)
			var r := _xm_tree_r(tiers, y) + 0.08
			var a := a0 + TAU * turns * f
			var q := t.p(cos(a) * r, sin(a) * r, y)
			if k % 9 == 4 and s % 2 == 0:
				t.bulb(q, 0.17, Color("#d6252c"))  # a red bauble
			else:
				_xm_dot(t, q, 0.13, XM_GOLD.lightened(0.25) if (k + s) % 3 == 0 else (XM_WARM if (k + s) % 3 == 1 else Color("#ffc85a")), a)
	# The folk baubles (the photo: large discs in concentric red, yellow, blue, green rings, facing out).
	var rings := [[Color("#d6252c"), Color("#f2c230"), Color("#2f6fd0")], [Color("#f2c230"), Color("#3fa64a"), Color("#d6252c")],
			[Color("#2f6fd0"), Color("#f4efe6"), Color("#d6252c")]]
	var m := 30
	for k in m:
		var a := fposmod(float(k) * 0.618, 1.0) * TAU
		var y := lerpf(y_lo + 0.8, y_hi - 2.6, float(k) / float(m - 1))
		var r := _xm_tree_r(tiers, y) + 0.1
		var sz := 0.4 - 0.14 * (y - y_lo) / (y_hi - y_lo)
		var rc: Array = rings[k % 3]
		for q in 3:
			t.round_panel(cos(a) * r, sin(a) * r, a, sz * (1.0 - 0.32 * float(q)), y, 10, rc[q], M_LAMP, 0.03 * float(q + 1))
	t.done()
	_xm_star(t, 0.0, 0.0, XM_TREE_H + 0.9, 0.85, XM_GOLD)
	for k in 8:
		var a := TAU * float(k) / 8.0 + 0.2
		var axis := t.u if k % 2 == 0 else t.v
		var q0 := t.p(0.0, 0.0, XM_TREE_H + 0.9)
		var q1 := q0 + Vector3(axis.x * cos(a), sin(a), axis.y * cos(a)) * 1.5
		_beam(q0, q1, 0.04, XM_GOLD, false, M_LAMP)
	# Beside it (the photo): a big gold box by the gold-poled light tree (_xm_entrances).
	_xm_gift(t.w(4.6, -2.8), 0.5, g + 0.03, 1.5, XM_GOLD)

	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		var p := t.w(cos(a) * 2.6, sin(a) * 2.6)
		_xm_gift(p, a, g + 0.63, 0.9 + 0.25 * float(k % 3), XM_GOLD if k % 2 == 0 else Color("#c01c28"))
	_xm_angel(t.w(4.2, 2.0), XM_YAW + PI, g)
	_collide(_circle(at, 3.2, 12))


## The lit angel by the tree (tree_Dgp483eiHPX_03: a white LED angel in a long gown, wings spread
## behind, a halo): a gown cone, a head, arms, two wing panels side by side (each lit both ways by a
## back panel 3 cm behind, never two faces in one plane), a halo of bulbs.
func _xm_angel(at: Vector2, yaw: float, g: float) -> void:
	var a: XmKit.Ctx = XmKit.Ctx.new(self, at, yaw, g)
	a.noroof(true)
	var white := Color("#e6eeff")
	a.frustum(0, 0, 0.5, 0.0, 0.16, 1.5, 10, white, white, M_LAMP)
	a.sphere(0, 0, 1.68, 0.15, 8, 4, Color("#fff4dc"), M_LAMP)
	a.bulb_ring(0, 0, 0.52, 0.06, 12, 0.07, [Color("#3a6dff")])
	a.bulb_ring(0, 0, 0.22, 1.98, 8, 0.05, [XM_GOLD])
	for sx: float in [-1.0, 1.0]:
		a.lbeam(Vector3(sx * 0.12, -0.04, 1.36), Vector3(sx * 0.3, -0.22, 1.1), 0.07, white, M_LAMP)
		var wing := [Vector2(0.12, 1.1), Vector2(0.45, 1.0), Vector2(1.0, 1.35), Vector2(1.3, 1.9),
				Vector2(1.0, 2.3), Vector2(0.35, 1.7)]
		var front: Array = []
		var back: Array = []
		for q: Vector2 in wing:
			front.append(Vector2(q.x * sx, q.y))
			back.append(Vector2(-q.x * sx, q.y))
		a.panel(0.0, 0.2, PI * 0.5, front, white, M_LAMP, false, 0.0)
		a.panel(0.0, 0.2, -PI * 0.5, back, white, M_LAMP, false, 0.03)
	a.done()
	_collide(_circle(at, 0.55, 6))


## A gift box (the photo's gold boxes): the box, two ribbons round it and a knot, each a few cm
## proud of the last so no two faces share a plane (the kit's gift_box met the dais in one).
func _xm_gift(at: Vector2, yaw: float, g: float, size: float, col: Color) -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, at, yaw, g)
	var h := size * 0.5
	var rb := 0.12 * size
	c.box(-h, h, -h, h, 0.0, size, col.darkened(0.3), col.darkened(0.2), M_LAMP)
	c.box(-rb, rb, -h - 0.03, h + 0.03, 0.03, size + 0.03, XmKit.GOLD, XmKit.GOLD, M_LAMP)
	c.box(-h - 0.06, h + 0.06, -rb - 0.03, rb + 0.03, 0.06, size + 0.06, XmKit.GOLD, XmKit.GOLD, M_LAMP)
	c.pbox(0.0, 0.0, 0.6, 0.26 * size, 0.07 * size, size + 0.06, size + 0.3 * size, XmKit.GOLD, XmKit.CLEAR, M_LAMP)
	c.done()
	_collide(_circle(at, h, 6))


## The tree's tiers as Vector4(y0, r0, y1, r1): a slim cone (XM_TREE_R at 1.2 m to a point at
## XM_TREE_H), each tier flaring 0.3 m past it at its foot and narrowing to under half above.
func _xm_tree_tiers() -> Array[Vector4]:
	var out: Array[Vector4] = []
	var n := 6
	var y_base := 1.2
	var span := (XM_TREE_H - y_base) / (n + 0.4)
	for k in n:
		var y0 := y_base + span * float(k)
		var y1 := minf(y0 + span * 1.45, XM_TREE_H)
		var r0 := XM_TREE_R * (XM_TREE_H - y0) / (XM_TREE_H - y_base) + 0.3
		var r1 := 0.0 if k == n - 1 else r0 * 0.42
		if k == n - 1:
			y1 = XM_TREE_H
		out.append(Vector4(y0, r0, y1, r1))
	return out


## The tree's outer radius at height y: the widest tier there.
func _xm_tree_r(tiers: Array[Vector4], y: float) -> float:
	var r := 0.0
	for tr in tiers:
		if y >= tr.x and y <= tr.z:
			r = maxf(r, lerpf(tr.y, tr.w, (y - tr.x) / (tr.z - tr.x)))
	return r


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
	# The letters and the maze write the roof grid: a tap needs a top to find the site (check_landmarks).
	c.noroof(false)
	c.box(-4.2, 4.2, -0.6, 0.6, 0.0, 0.35, Color("#2a2c30"), Color("#34363c"))
	_xz_row(c, "ZAWA", 0.45, 3)
	_xz_row(c, "ARS", 0.45 + 7.4 * XZ_PIX, 0)
	_xz_row(c, "W", 0.45 + 14.8 * XZ_PIX, 0)
	_xm_star(c, 0.0, 0.0, 0.45 + 22.6 * XZ_PIX, 0.9, XM_GOLD)
	# The dark steel frame behind the letters that holds the three rows and the star up (each row
	# stood alone in the air before).
	c.box(-0.12, 0.12, -0.05, 0.3, 0.35, 0.45 + 22.6 * XZ_PIX, Color("#2a2c30"), Color("#2a2c30"))
	# Christmas-bulb shapes either side (the reel): a coloured bulb on a gold cap, each on a dark stem.
	for sd: float in [-1.0, 1.0]:
		for k in 2:
			var cu := sd * (3.0 - 0.9 * float(k))
			var cy := 2.2 + 2.6 * float(k)
			var col: Color = XZ_LETTER_COLS[(k * 3 + int(sd > 0.0)) % XZ_LETTER_COLS.size()]
			c.sphere(cu, 0.0, cy, 0.42, 8, 5, col, M_LAMP)
			c.box(cu - 0.05, cu + 0.05, -0.05, 0.05, 0.35, cy - 0.38, Color("#2a2c30"), Color("#2a2c30"))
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
	c.noroof(false)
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
			var b := TAU * float(m) / mer
			var rad := 0.72 * sqrt(maxf(0.0, 1.0 - t * t)) * (1.0 - 0.12 * t)
			row.append(Vector3(cos(b) * rad, sin(b) * rad, egg_y + t * 0.95))
		pts.append(row)
	# meridians and rings meet only at their ends (two beams leaving one point side by side
	# z-fight)
	for i in lat:
		for m in mer:
			c.lbeam(pts[i][m], pts[i + 1][m], 0.07, XM_GOLD, M_LAMP)
			if i > 0:
				c.lbeam(pts[i][m], pts[i][(m + 1) % mer], 0.06, Color("#ffd98a"), M_LAMP)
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
	# the rim: top and bottom bars full width, the sides between them, so no two bars overlap at
	# the corners (their faces z-fought there)
	var rc := Color("#dbe8ff")
	for y: float in [y0, y1]:
		c.lbeam(Vector3(-hw - 0.11, 0.0, y), Vector3(hw + 0.11, 0.0, y), 0.22, rc, M_LAMP)
	for sd: float in [-1.0, 1.0]:
		c.lbeam(Vector3(sd * hw, 0.0, y0 + 0.13), Vector3(sd * hw, 0.0, y1 - 0.13), 0.22, rc, M_LAMP)
	c.poly_bulbs(rim + [rim[0]], 0.0, 0.3, 0.08, Color("#f4f8ff"))
	for k in 8:
		var cu := -hw + 0.3 + float(k) * 0.62
		c.panel(cu, -0.04, -PI * 0.5, [Vector2(-0.32, y0), Vector2(0.32, y0), Vector2(0.2, y0 + 0.55), Vector2(-0.1, y0 + 0.7)],
				Color("#2f6fff") if k % 2 == 0 else Color("#7ec8ff"), M_LAMP, true)
	c.panel(hw - 0.4, -0.04, -PI * 0.5, [Vector2(-0.9, y1 - 0.2), Vector2(0.4, y1 + 0.7), Vector2(0.6, y1 - 0.6), Vector2(0.1, y1 - 1.3)],
			XZ_TEAL, M_LAMP, true)
	XmKit.bulb_word(c, "WARS I SAWA", 0.0, -0.08, y0 + 0.75, 0.6, Color("#ffffff"), 0.05)
	for sd: float in [-1.0, 1.0]:
		c.box(sd * hw - 0.2, sd * hw + 0.2, -0.3, 0.3, 0.0, y0 - 0.03, Color("#26282e"))  # under the rim, not in its plane
	c.done()


## The lit book "Legendy o Bazyliszku": an open book 3.6 m wide leaning back on a low stand, its
## pages lit cream, a gold edge and the title in bulbs.
func _xz_book() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_BOOK, -PI * 0.5)
	c.noroof(true)
	c.box(-1.9, 1.9, -0.5, 0.9, 0.0, 0.4, Color("#3a2a20"), Color("#4a3628"))
	var lean := 0.6
	for sd: float in [-1.0, 1.0]:

		# the pages rest on the stand (they hung 10 cm over it)
		c.quad(c.p(0.0, 0.0, 0.42), c.p(sd * 1.8, -0.1, 0.44), c.p(sd * 1.8, lean, 2.9), c.p(0.0, lean - 0.1, 2.85),
				Color("#fff0cc"), M_LAMP, Vector3.ZERO, true)
		c.lbeam(Vector3(sd * 1.82, -0.1, 0.42), Vector3(sd * 1.82, lean, 2.9), 0.1, XM_GOLD, M_LAMP)
	XmKit.bulb_word(c, "LEGENDY", 0.95, 0.2, 1.9, 0.38, Color("#b0322a"), 0.035)
	c.done()


## The gold sleigh drawn by two swans: a scrolled gold body on runners, the swans' white lit bodies
## and curved necks in front.
func _xz_sleigh() -> void:
	var c: XmKit.Ctx = XmKit.Ctx.new(self, XZ_SLEIGH, PI)
	c.noroof(true)
	c.lbeam(Vector3(-1.6, -0.7, 0.15), Vector3(1.8, -0.7, 0.15), 0.12, Color("#cfd8ff"), M_LAMP)
	c.lbeam(Vector3(-1.6, 0.7, 0.15), Vector3(1.8, 0.7, 0.15), 0.12, Color("#cfd8ff"), M_LAMP)
	c.box(-1.5, 0.8, -0.75, 0.75, 0.22, 1.1, Color("#e3b34a"), Color("#c99a38"), M_LAMP)  # on the runners
	c.box(-1.5, -0.9, -0.75, 0.75, 1.1, 2.0, Color("#e3b34a"), Color("#f0c860"), M_LAMP)
	c.poly([Vector2(0.8, 1.1), Vector2(1.5, 1.4), Vector2(1.9, 0.9), Vector2(1.6, 0.5)], -0.75, 0.1, Color("#ffd84a"))
	c.poly([Vector2(0.8, 1.1), Vector2(1.5, 1.4), Vector2(1.9, 0.9), Vector2(1.6, 0.5)], 0.75, 0.1, Color("#ffd84a"))
	for sd: float in [-0.6, 0.6]:
		c.sphere(3.0, sd, 0.75, 0.6, 10, 6, Color("#f4f0e6"), M_LAMP)  # sits on the paving
		var neck := [Vector3(3.4, sd, 1.2), Vector3(3.7, sd, 1.9), Vector3(3.5, sd, 2.5), Vector3(3.8, sd, 2.7)]
		for k in 3:
			c.lbeam(neck[k], neck[k + 1], 0.16, Color("#f4f0e6"), M_LAMP)
		c.lbeam(neck[3], neck[3] + Vector3(0.35, 0.0, -0.1), 0.1, Color("#ff8a1f"), M_LAMP)
	c.done()
	_collide(c.ring(0.6, 0.0, 2.6, 8))
