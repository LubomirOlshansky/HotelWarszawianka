extends "res://scripts/landmarks/ujazdow.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Praga: Stadion Narodowy and
## Bazar Różyckiego. Moved as it was from the one big file. landmarks.gd is the class the game
## makes; every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd,
## common.gd, then the areas in the order of landmarks.gd's `extends` chain), so code here may use
## this file, common.gd and the facade kit, never another area: a helper two areas need goes to
## common.gd.
## Stadion Narodowy's grass embankment (2026-11-01): the old Stadion Dziesięciolecia's earth
## bank below the promenade, bare ground in the map, in one band per gap between two masts
## (`_find_embankment`). map_builder's _build_areas lays them as grass under every mapped area,
## so the plazas, lawns, steps, paths and roads on the bank stay on top.
var embankment: Array[PackedVector2Array] = []


## Stadion Narodowy: 72 pairs of masts are mapped round it (columns from the ground to
## 50 m, spikes 44-60 m a few metres further out); they give its outline at every angle.
func _find_stadium() -> void:
	var inner: Array[Vector2] = []
	var outer: Array[Vector2] = []
	var area := Rect2(1250, -820, 450, 450)
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		if not area.has_point(c):
			continue
		var lo := q[0]
		var hi := q[0]
		for v in q:
			lo = lo.min(v)
			hi = hi.max(v)
		if (hi - lo).length() > 2.5:
			continue
		var h := float(bld["h"])
		var mh := float(bld["mh"])
		if absf(h - 50.0) < 0.5 and mh < 0.5:
			inner.append(c)
		elif absf(h - 60.0) < 0.5 and absf(mh - 44.0) < 0.5:
			outer.append(c)
	if inner.size() < 24 or inner.size() != outer.size():
		return
	var centre := Vector2.ZERO
	for v in inner:
		centre += v
	centre /= inner.size()
	var by_angle := func(a: Vector2, b: Vector2) -> bool: return (a - centre).angle() < (b - centre).angle()
	inner.sort_custom(by_angle)
	outer.sort_custom(by_angle)
	var zone := PackedVector2Array()
	for v in outer:
		zone.append(centre + (v - centre) * 1.08)
	# The Arka's cut (F's photos, 2026-11-21): OSM's slivers of "building" along its cheek walls, the
	# headwall's strip and the flights' outlines stood as boxes in the cut; the site draws them.
	var arka_zone := PackedVector2Array([Vector2(1636.6, -728.1), Vector2(1665.1, -679.9), Vector2(1638.9, -664.4), Vector2(1610.3, -712.5)])
	_add_site("stadium", [zone, arka_zone])
	sites[-1]["inner"] = inner
	sites[-1]["outer"] = outer
	sites[-1]["centre"] = centre
	_find_embankment(inner, centre)


## How far out the grass embankment starts, in inner-mast radii: under the mapped plaza and
## the lawns round the stadium (the plaza's outer edge is at 1.2 to 1.35), so the band shows
## only where they end and the bank falls to the streets.
const BANK_FROM := 1.15
## How far out the bank may reach, in inner-mast radii.
const BANK_TO := 1.75
## A ray whose ground falls less than this (metres) has no bank (a road ramp, a bridge).
const BANK_DROP := 2.0


## The embankment's bands. Along each mast's ray from the centre, in 2 m steps from BANK_FROM:
## the bank's slope starts where the ground falls at least 15 % over the next 4 m once it is
## 2.5 m under the start (under the plaza's terrace, so its inner slope with the lawns and
## stairs does not count), and its foot is where it flattens to under 9 % (the street, the
## car parks, the river walk start there). A band per gap between two masts, from BANK_FROM
## out to the feet (a 3-ray median, so a stair or a ramp in the terrain makes no notch).
func _find_embankment(inner: Array[Vector2], c: Vector2) -> void:
	var n := inner.size()
	var reach := PackedFloat32Array()
	reach.resize(n)
	for k in n:
		var d := inner[k] - c
		var r := d.length()
		var dir := d / r
		var start: float = map.terrain_height(c.x + dir.x * r * BANK_FROM, c.y + dir.y * r * BANK_FROM)
		var steep := false
		var foot := r * BANK_TO
		var t := r * BANK_FROM
		while t <= r * BANK_TO:
			var h0: float = map.terrain_height(c.x + dir.x * t, c.y + dir.y * t)
			var drop: float = h0 - map.terrain_height(c.x + dir.x * (t + 4.0), c.y + dir.y * (t + 4.0))
			if not steep:
				steep = h0 < start - 2.5 and drop >= 0.6
			elif drop < 0.35:
				foot = t
				break
			t += 2.0
		var fell: float = start - map.terrain_height(c.x + dir.x * foot, c.y + dir.y * foot)
		reach[k] = foot if steep and fell >= BANK_DROP else r * BANK_FROM
	embankment.clear()
	for k in n:
		var k1 := (k + 1) % n
		var ra := _median3(reach[(k + n - 1) % n], reach[k], reach[k1])
		var rb := _median3(reach[k], reach[k1], reach[(k + 2) % n])
		var da := (inner[k] - c).normalized()
		var db := (inner[k1] - c).normalized()
		var ia := (inner[k] - c).length() * BANK_FROM
		var ib := (inner[k1] - c).length() * BANK_FROM
		if ra - ia < 1.0 and rb - ib < 1.0:
			continue
		embankment.append(PackedVector2Array([c + da * ia, c + db * ib, c + db * maxf(rb, ib + 0.5), c + da * maxf(ra, ia + 0.5)]))


static func _median3(a: float, b: float, c: float) -> float:
	return maxf(minf(a, b), minf(maxf(a, b), c))


# --- Stadion Narodowy -------------------------------------------------------------------------

## The bowl in the old stadium's embankment (spec docs/landmarks/specs/stadium.md): a woven
## skin leaning out like a basket from the embankment's crest to the roof's edge, red below
## and white above like the flag, 72 masts leaning with it and spiking above the roof, a
## raised white rim and a membrane roof ringing the open middle, two tiers of red seats round
## a striped pitch, and the needle with the folded roof hanging over the centre on its cables.
## The outline at every angle comes from the mapped masts; heights from the mapped parts
## (roof rim 44-46.2 m, mast tips 60 m, upper tier 19-38.5 m, hub 37-43 m, folded roof
## 55-63 m, needle 30-100 m, over the street round it).
## The promenade's inner and outer edges, in inner-mast radii (the concourse glass is at 0.935).
const PROM_FROM := 0.955
## F's night photos (2026-11-21): the spikes' tip lamps and the rim's line of light (pale by day).
## The roof's opening, half sizes along and across the pitch (the polycarbonate band's inner edge in
## the 3D Tiles top view, 2026-11-28), and the band's width.
const STADIUM_OPEN := Vector2(62.0, 46.0)
const STADIUM_BAND := 5.0
const STADIUM_TIP := Color(0.96, 0.97, 1.0)
const STADIUM_RIM_LIGHT := Color(0.84, 0.87, 0.92)
const STADIUM_LAMP := Color("#fff1cf")
## The stairs' light lines (pale sand by day, warm at night), on the mapped stairs within STAIR_REACH m of the centre.
const STADIUM_STAIR := Color("#e0701a")
const STAIR_REACH := 270.0
## The stairs' light lines: one per step (F's drone photo, 2026-11-21).
const STAIR_STEP := 0.6
## F (2026-11-21): the flights read as dark slabs with thin stripes from the heli's 485 m view.
## Each line is now over half the step, so a flight reads as a glowing ladder.
const STAIR_LINE := 0.36
## The handrail light: its height over the treads and its bright warm white (F's night photo).
const STAIR_RAIL := 0.95
const STADIUM_RAIL := Color("#f2822a")
## The lines ride over the stone treads (map_builder rounds the ground up to whole risers of
## 0.16 m): at ground level they were hidden under the treads in checkered bits.
const STAIR_LIFT := 0.19
## F's drone photo (2026-11-21): the broad flights up the embankment at the ends of the
## avenues have a lit portal in their middle, a passage into the bank under the promenade.
const PORTAL_STAIR_W := 20.0
const PORTAL_W := 9.0
## Only a long flight has one (the short wide ones are landings at the promenade).
const PORTAL_MIN_RUN := 10.0
const PORTAL_CONCRETE := Color("#b9b6ae")
const PORTAL_GLOW := Color("#ffd89a")
## The Arka (F's photos, 2026-11-21): the road tunnel under the stadium's east plaza, between its
## two stair blocks (OSM service road 2156). The mouth's centre, the way out (east), the front
## wall's half width and top, the opening's half width and the springing of its arch.
const ARKA_AT := Vector2(1650.0, -703.5)
const ARKA_OUT := Vector2(0.86, -0.51)
const ARKA_HALF := 9.0
const ARKA_TOP := 10.5
const ARKA_OPEN := 5.0
const ARKA_RIM := 0.9
const ARKA_DEPTH := 1.5
## Where the headwall stands: this far back along the cut from ARKA_AT (the terrain rises there).
const ARKA_BACK := 25.5
const ARKA_SPRING := 4.0
const ARKA_RISE := 3.5
const ARKA_GRANITE := Color("#6e655a")
const ARKA_WHITE := Color("#e9e6df")
const PROM_TO := 1.04


func _build_stadium(site: Dictionary) -> void:
	var inner: Array = site["inner"]
	var outer: Array = site["outer"]
	var c: Vector2 = site["centre"]
	var n := inner.size()
	var street := INF
	for v in outer:
		var q: Vector2 = c + ((v as Vector2) - c) * 1.25
		street = minf(street, map.terrain_height(q.x, q.y))
	_g = street
	var pitch: float = map.terrain_height(c.x, c.y)
	var roof_y := street + 44.0
	var rim_y := street + 46.2
	var skin_top := street + 41.0
	# The pitch's long axis: the masts' principal axis (the outline is an oval round it).
	var sxx := 0.0
	var sxy := 0.0
	var syy := 0.0
	for v in inner:
		var dd := (v as Vector2) - c
		sxx += dd.x * dd.x
		sxy += dd.x * dd.y
		syy += dd.y * dd.y
	var axis := Vector2.from_angle(0.5 * atan2(2.0 * sxy, sxx - syy))
	var across := Vector2(-axis.y, axis.x)
	var dirs: Array[Vector2] = []
	for v in inner:
		dirs.append(((v as Vector2) - c).normalized())
	# A rounded rectangle round the pitch (half-sizes along and across the axis), sampled at
	# the masts' angles so every ring of the bowl meets the next one quad by quad.
	var oblong := func(half_a: float, half_b: float, power: float) -> PackedVector2Array:
		var ring := PackedVector2Array()
		for d: Vector2 in dirs:
			var x := absf(d.dot(axis)) / half_a
			var y := absf(d.dot(across)) / half_b
			ring.append(c + d * pow(pow(x, power) + pow(y, power), -1.0 / power))
		return ring
	var scaled := func(s: float) -> PackedVector2Array:
		var ring := PackedVector2Array()
		for v in inner:
			ring.append(c + ((v as Vector2) - c) * s)
		return ring
	# Rings at every mast angle.
	var base := PackedVector2Array()   # the skin's foot, on the crest
	var mid := PackedVector2Array()    # the basket's belly
	var top := PackedVector2Array()    # the skin's top, under the roof edge
	var edge := PackedVector2Array()   # the roof's outer edge
	var inset := PackedVector2Array()  # the rim's inner foot, where the membrane starts
	var foot := PackedFloat32Array()
	for k in n:
		var vi: Vector2 = inner[k]
		var vo: Vector2 = outer[k]
		var d := vi - c
		base.append(c + d * 0.965)
		# F's photos (2026-11-21): the white masts stand clear in front of the skin all the way up,
		# so the basket leans a little less than the masts (it was 0.25 / 0.62: they hid in it).
		mid.append(vi + (vo - vi) * 0.13)
		top.append(vi + (vo - vi) * 0.52)
		edge.append(vo + (vo - c).normalized() * 1.5)
		inset.append(vo - (vo - c).normalized() * 1.5)
		foot.append(map.terrain_height(vi.x, vi.y) - 1.0)
	# The opening (3D Tiles top view, 2026-11-28): the polycarbonate band's inner edge lies 62 m
	# along and 46 m across from the centre, not 70 x 54 (the band's outer edge plus 3 m).
	var hole: PackedVector2Array = oblong.call(STADIUM_OPEN.x, STADIUM_OPEN.y, 4.0)
	# The concourse: a dark glass curtain wall set back behind the masts' feet, from the
	# crest to 7.5 m (the Mac photo check, 2026-11-01); the skin starts over it.
	_mode = M_GLASS
	var glass := PackedVector2Array()
	for k in n:
		glass.append(c + ((inner[k] as Vector2) - c) * 0.935)
	var grun := 0.0
	for k in n:
		var k1 := (k + 1) % n
		var gl := glass[k].distance_to(glass[k1])
		var go := (glass[k] + glass[k1]) * 0.5 - c
		var y0 := minf(foot[k], foot[k1]) - 0.5
		var y1 := maxf(foot[k], foot[k1]) + 7.5
		_quad(Vector3(glass[k].x, y0, glass[k].y), Vector3(glass[k1].x, y0, glass[k1].y),
				Vector3(glass[k1].x, y1, glass[k1].y), Vector3(glass[k].x, y1, glass[k].y),
				Vector3(go.x, 0.0, go.y).normalized(), Color("#2b3440"),
				Vector2(grun, y0 - street), Vector2(grun + gl, y0 - street), Vector2(grun + gl, y1 - street),
				Vector2(grun, y1 - street), y1 - street)
		grun += gl
	for k in n:
		foot[k] += 7.0
	# The skin: two bands, its panels continuous all the way round (the shader turns them
	# from red to silver with the height).
	_mode = M_WEAVE
	var run := 0.0
	for k in n:
		var k1 := (k + 1) % n
		var len0 := base[k].distance_to(base[k1])
		var out := (base[k] + base[k1]) * 0.5 - c
		var nrm := Vector3(out.x, 0.0, out.y).normalized()
		var ym := lerpf(foot[k], skin_top, 0.45)
		var ym1 := lerpf(foot[k1], skin_top, 0.45)
		var p0 := Vector3(base[k].x, foot[k], base[k].y)
		var p1 := Vector3(base[k1].x, foot[k1], base[k1].y)
		var m0 := Vector3(mid[k].x, ym, mid[k].y)
		var m1 := Vector3(mid[k1].x, ym1, mid[k1].y)
		var t0 := Vector3(top[k].x, skin_top, top[k].y)
		var t1 := Vector3(top[k1].x, skin_top, top[k1].y)
		_quad(p0, p1, m1, m0, nrm, Color.WHITE, Vector2(run, foot[k] - street), Vector2(run + len0, foot[k1] - street),
				Vector2(run + len0, ym1 - street), Vector2(run, ym - street), skin_top - street)
		_quad(m0, m1, t1, t0, (nrm + Vector3(0, -0.25, 0)).normalized(), Color.WHITE, Vector2(run, ym - street),
				Vector2(run + len0, ym1 - street), Vector2(run + len0, skin_top - street), Vector2(run, skin_top - street), skin_top - street)
		run += len0
	_collide(base)
	# The promenade at the masts' feet on the old embankment's crest, from the concourse's
	# glass out to the mapped plaza (its lawns and stairs down the bank start there), in two
	# greys every three masts, a kerb down to the ground on its outer edge. Each corner sits
	# over the highest ground round it (the crest is a ridge between the 10 m grid's points).
	_mode = M_STONE
	var deck := PackedFloat32Array()
	for k in n:
		var hi := -INF
		for j in [-1, 0, 1]:
			var dj: Vector2 = (inner[(k + j + n) % n] as Vector2) - c
			var dk: Vector2 = (inner[k] as Vector2) - c
			var ray: Vector2 = (dk + dj) * 0.5 if j != 0 else dk
			for s in [PROM_FROM, 0.98, 1.0, 1.02, PROM_TO]:
				hi = maxf(hi, map.terrain_height(c.x + ray.x * s, c.y + ray.y * s))
		deck.append(hi + 0.2)
	for k in n:
		var k1 := (k + 1) % n
		var a0: Vector2 = c + ((inner[k] as Vector2) - c) * PROM_FROM
		var b0: Vector2 = c + ((inner[k1] as Vector2) - c) * PROM_FROM
		var a1: Vector2 = c + ((inner[k] as Vector2) - c) * PROM_TO
		var b1: Vector2 = c + ((inner[k1] as Vector2) - c) * PROM_TO
		var tone := Color("#cbc6ba") if (k / 3) % 2 == 0 else Color("#c3beb2")
		_quad(Vector3(a0.x, deck[k], a0.y), Vector3(b0.x, deck[k1], b0.y), Vector3(b1.x, deck[k1], b1.y),
				Vector3(a1.x, deck[k], a1.y), Vector3.UP, tone)
		var ka := minf(map.terrain_height(a1.x, a1.y), deck[k]) - 0.3
		var kb := minf(map.terrain_height(b1.x, b1.y), deck[k1]) - 0.3
		var ko := (a1 + b1) * 0.5 - c
		_quad(Vector3(a1.x, ka, a1.y), Vector3(b1.x, kb, b1.y), Vector3(b1.x, deck[k1], b1.y), Vector3(a1.x, deck[k], a1.y),
				Vector3(ko.x, 0.0, ko.y).normalized(), Color("#a9a59b"))
	# F's night photos (2026-11-21): lamp posts round the promenade's outer edge, one every
	# other mast, and lines of warm light across the mapped stairs down the embankment.
	for k in range(0, n, 2):
		var lp: Vector2 = c + ((inner[k] as Vector2) - c) * (PROM_TO - 0.008)
		_prism(_circle(lp, 0.12, 4), deck[k], deck[k] + 4.6, Color("#3a3c40"), Color("#3a3c40"), M_STONE, M_STONE)
		_prism(_circle(lp, 0.32, 4), deck[k] + 4.6, deck[k] + 5.0, STADIUM_LAMP, STADIUM_LAMP, M_LAMP, M_LAMP)
	# F's drone photo: a warm line of light along the promenade's outer edge, at the facade's foot.
	_mode = M_LAMP
	for k in n:
		var k1 := (k + 1) % n
		var ea: Vector2 = c + ((inner[k] as Vector2) - c) * PROM_TO
		var eb: Vector2 = c + ((inner[k1] as Vector2) - c) * PROM_TO
		var ia: Vector2 = c + ((inner[k] as Vector2) - c) * (PROM_TO - 0.006)
		var ib: Vector2 = c + ((inner[k1] as Vector2) - c) * (PROM_TO - 0.006)
		_quad(Vector3(ia.x, deck[k] + 0.05, ia.y), Vector3(ib.x, deck[k1] + 0.05, ib.y),
				Vector3(eb.x, deck[k1] + 0.05, eb.y), Vector3(ea.x, deck[k] + 0.05, ea.y), Vector3.UP, STADIUM_STAIR)
	for st: Dictionary in data.get("steps", []):
		var sp: Array = st["p"]
		var w := float(st.get("w", 0.0))
		if sp.size() < 4 or w < 7.0:
			continue
		var s0 := Vector2(float(sp[0]), float(sp[1]))
		var s1 := Vector2(float(sp[sp.size() - 2]), float(sp[sp.size() - 1]))
		if (s0 + s1).distance_to(c * 2.0) > STAIR_REACH * 2.0:
			continue
		var run_len := s0.distance_to(s1)
		var e := (s1 - s0) / maxf(run_len, 0.01)
		var side := Vector2(-e.y, e.x)
		var half := side * w * 0.47
		# F's drone photo (2026-11-21): every step's nosing glows, so a flight reads as a
		# block of gold lines from the air; a lit strip runs down both of its edges.
		var t := 0.3
		while t < run_len - 0.2:
			var m0 := s0 + e * t
			var m1 := m0 + e * 0.2
			var y0: float = _stair_top(m0, side * w * 0.5) + STAIR_LIFT
			var y1: float = _stair_top(m1, side * w * 0.5) + STAIR_LIFT
			if w >= PORTAL_STAIR_W and run_len >= PORTAL_MIN_RUN:
				# The portal's block covers the flight's middle: a line on each side of it.
				var gap := side * PORTAL_W * 0.5 + side * 0.6
				for sg in [-1.0, 1.0]:
					var g0: Vector2 = gap * sg
					var g1: Vector2 = half * sg
					_quad(Vector3(m0.x + g0.x, y0, m0.y + g0.y), Vector3(m0.x + g1.x, y0, m0.y + g1.y),
							Vector3(m1.x + g1.x, y1, m1.y + g1.y), Vector3(m1.x + g0.x, y1, m1.y + g0.y), Vector3.UP, STADIUM_STAIR)
			else:
				_quad(Vector3(m0.x - half.x, y0, m0.y - half.y), Vector3(m0.x + half.x, y0, m0.y + half.y),
						Vector3(m1.x + half.x, y1, m1.y + half.y), Vector3(m1.x - half.x, y1, m1.y - half.y), Vector3.UP, STADIUM_STAIR)
			t += STAIR_STEP
		for sgn in [-1.0, 1.0]:
			var o0: Vector2 = side * (w * 0.5 - 0.15) * sgn
			var o1: Vector2 = side * (w * 0.5 - 0.5) * sgn
			var k := 0.0
			while k < run_len - 0.01:
				var k2 := minf(k + 3.0, run_len)
				var q0 := s0 + e * k
				var q1 := s0 + e * k2
				var h0: float = _stair_top(q0, side * w * 0.5) + STAIR_LIFT
				var h1: float = _stair_top(q1, side * w * 0.5) + STAIR_LIFT
				# F (2026-11-21): the handrails glow along the whole flight, at hand height, so each
				# flight reads from the air as a bright diagonal.
				# A lit ribbon on the rail's inner face ties it to the tread (its foot lies on the ground), so the rail does not float.
				_quad(Vector3(q0.x + o0.x, h0 + STAIR_RAIL, q0.y + o0.y), Vector3(q0.x + o1.x, h0 + STAIR_RAIL, q0.y + o1.y),
						Vector3(q1.x + o1.x, h1 + STAIR_RAIL, q1.y + o1.y), Vector3(q1.x + o0.x, h1 + STAIR_RAIL, q1.y + o0.y), Vector3.UP, STADIUM_RAIL)
				_quad(Vector3(q0.x + o1.x, h0, q0.y + o1.y), Vector3(q1.x + o1.x, h1, q1.y + o1.y),
						Vector3(q1.x + o1.x, h1 + STAIR_RAIL, q1.y + o1.y), Vector3(q0.x + o1.x, h0 + STAIR_RAIL, q0.y + o1.y),
						Vector3(-side.x * sgn, 0.0, -side.y * sgn), STADIUM_RAIL)
				k = k2
		if w >= PORTAL_STAIR_W and run_len >= PORTAL_MIN_RUN:
			_stadium_portal(s0, s1, w)
			_mode = M_LAMP
	_mode = M_STONE
	_stadium_arka()

	# The roof: the raised rim (its outer face over the skin, its inner face sloping to the
	# membrane), its soffit back to the skin's top, then the membrane down to the open middle
	# in panels.
	for k in n:
		var k1 := (k + 1) % n
		var o := (edge[k] + edge[k1]) * 0.5 - c
		var on := Vector3(o.x, 0, o.y).normalized()
		_quad(Vector3(edge[k].x, roof_y - 1.6, edge[k].y), Vector3(edge[k1].x, roof_y - 1.6, edge[k1].y),
				Vector3(edge[k1].x, rim_y, edge[k1].y), Vector3(edge[k].x, rim_y, edge[k].y), on, Color("#dcdee2"))
		_quad(Vector3(edge[k].x, rim_y, edge[k].y), Vector3(edge[k1].x, rim_y, edge[k1].y),
				Vector3(inset[k1].x, roof_y, inset[k1].y), Vector3(inset[k].x, roof_y, inset[k].y),
				(Vector3.UP * 1.5 - on * 2.2).normalized(), Color("#c9ccd1"))
		_quad(Vector3(edge[k].x, roof_y - 1.6, edge[k].y), Vector3(edge[k1].x, roof_y - 1.6, edge[k1].y),
				Vector3(top[k1].x, skin_top, top[k1].y), Vector3(top[k].x, skin_top, top[k].y), Vector3.DOWN, Color("#9da1a8"))
		# F's night photos (2026-11-21): a line of light along the rim's foot, its own grey by day.
		var e0 := edge[k] + (edge[k] - c).normalized() * 0.05
		var e1 := edge[k1] + (edge[k1] - c).normalized() * 0.05
		_mode = M_LAMP
		_quad(Vector3(e0.x, roof_y - 1.6, e0.y), Vector3(e1.x, roof_y - 1.6, e1.y),
				Vector3(e1.x, roof_y - 1.0, e1.y), Vector3(e0.x, roof_y - 1.0, e0.y), on, STADIUM_RIM_LIGHT)
		_mode = M_STONE
	_mode = M_MEMBRANE
	var hole_y := roof_y - 3.5
	for k in n:
		var k1 := (k + 1) % n
		var p0 := Vector3(inset[k].x, roof_y, inset[k].y)
		var p1 := Vector3(inset[k1].x, roof_y, inset[k1].y)
		var p2 := Vector3(hole[k1].x, hole_y, hole[k1].y)
		var p3 := Vector3(hole[k].x, hole_y, hole[k].y)
		# The last STADIUM_BAND m before the opening are dark grey polycarbonate (the Mac photo
		# check; its width and tone from the 3D Tiles top view, 2026-11-28).
		var g0 := p3 + (p0 - p3) * (STADIUM_BAND / p0.distance_to(p3))
		var g1 := p2 + (p1 - p2) * (STADIUM_BAND / p1.distance_to(p2))
		var nr := (p1 - p0).cross(p3 - p0).normalized()
		if nr.y < 0.0:
			nr = -nr
		_quad(p0, p1, g1, g0, nr, Color("#f4f4f1") if k % 2 == 0 else Color("#eaebe8"))
		_quad(g0, g1, p2, p3, nr, Color("#46525c") if k % 2 == 0 else Color("#4e5a64"))
	# The bowl, from the pitch out: advertising boards, the lower tier of red seats, a grey
	# gangway, the dark glass of the boxes, then the upper tier up under the roof. Every
	# sixth wedge is a lighter aisle.
	_mode = M_STONE
	var seat := Color("#c42a31")
	var bowl := [
		[oblong.call(61.0, 42.0, 8.0), pitch + 0.4, Color("#2d3138")],
		[oblong.call(61.0, 42.0, 8.0), pitch + 1.4, seat],
		[oblong.call(78.0, 59.0, 6.0), pitch + 13.0, Color("#8e8a88")],
		[oblong.call(81.0, 62.0, 6.0), pitch + 13.0, Color("#3d4652")],
		[oblong.call(81.0, 62.0, 6.0), pitch + 19.0, seat],
		[scaled.call(0.86), street + 38.5, Color()]]
	for t in range(1, bowl.size()):
		var r0: PackedVector2Array = bowl[t - 1][0]
		var y0: float = bowl[t - 1][1]
		var col: Color = bowl[t - 1][2]
		var r1: PackedVector2Array = bowl[t][0]
		var y1: float = bowl[t][1]
		for k in n:
			var k1 := (k + 1) % n
			var p0 := Vector3(r0[k].x, y0, r0[k].y)
			var p1 := Vector3(r0[k1].x, y0, r0[k1].y)
			var p2 := Vector3(r1[k1].x, y1, r1[k1].y)
			var p3 := Vector3(r1[k].x, y1, r1[k].y)
			var nr := (p1 - p0).cross(p3 - p0).normalized()
			if absf(nr.y) < 0.2:
				# A wall (the boards, the boxes): faces the pitch.
				var mid2 := (r0[k] + r0[k1]) * 0.5 - c
				if Vector2(nr.x, nr.z).dot(mid2) > 0.0:
					nr = -nr
			elif nr.y < 0.0:
				nr = -nr
			var aisle := k % 6 == 0 and col == seat
			_quad(p0, p1, p2, p3, nr, col.lightened(0.25) if aisle else col)
	# The pitch: grass out to the boards, mown in stripes across it, and its white lines.
	var rim0: PackedVector2Array = bowl[0][0]
	_cap(rim0, pitch + 0.4, Color("#4f8a3a"))
	var flat := func(a: Vector2, b: Vector2, w: float, y: float, col: Color) -> void:
		var s := (b - a).normalized().orthogonal() * w * 0.5
		_quad(Vector3(a.x - s.x, y, a.y - s.y), Vector3(b.x - s.x, y, b.y - s.y), Vector3(b.x + s.x, y, b.y + s.y),
				Vector3(a.x + s.x, y, a.y + s.y), Vector3.UP, col)
	var at := func(x: float, y: float) -> Vector2: return c + axis * x + across * y
	for b in 12:
		if b % 2 == 0:
			var x0 := -52.5 + b * 8.75
			flat.call(at.call(x0, 0.0), at.call(x0 + 8.75, 0.0), 68.0, pitch + 0.43, Color("#5a9643"))
	# Lines at three heights 3 cm apart, so lines that cross never share a plane.
	var line := Color("#f2f2ee")
	var y_long := pitch + 0.47
	var y_short := pitch + 0.50
	var y_box := pitch + 0.53
	for side: float in [-1.0, 1.0]:
		flat.call(at.call(-52.5, side * 34.0), at.call(52.5, side * 34.0), 0.6, y_long, line)
		flat.call(at.call(side * 52.5, -34.3), at.call(side * 52.5, 34.3), 0.6, y_short, line)
		# The penalty area: 16.5 m deep, 40.3 m wide; its front at the third height.
		flat.call(at.call(side * 52.2, -20.15), at.call(side * 36.0, -20.15), 0.6, y_long, line)
		flat.call(at.call(side * 52.2, 20.15), at.call(side * 36.0, 20.15), 0.6, y_long, line)
		flat.call(at.call(side * 36.0, -20.45), at.call(side * 36.0, 20.45), 0.6, y_box, line)
	flat.call(at.call(0.0, -34.3), at.call(0.0, 34.3), 0.6, y_short, line)
	for k in 16:
		var a0: float = TAU * k / 16.0
		var a1: float = TAU * (k + 1) / 16.0
		# Neighbouring arcs overlap at their joints: every other one 3 cm higher.
		flat.call(at.call(cos(a0) * 9.15, sin(a0) * 9.15), at.call(cos(a1) * 9.15, sin(a1) * 9.15), 0.6,
				y_box + (k % 2) * 0.03, line)
	# The masts: from the foot of the skin, leaning out with it, spiking over the roof.
	for k in n:
		var vi: Vector2 = inner[k]
		var vo: Vector2 = outer[k]
		var a := Vector3(vi.x, foot[k], vi.y)
		var b := Vector3(vo.x, street + 60.0, vo.y)
		_beam(a, b, 0.55, Color("#e4e6ea"))
		# The spike over the rim, thicker: the stadium's silhouette from the street.
		var s0 := a.lerp(b, (rim_y - 1.0 - a.y) / (b.y - a.y))
		_beam(s0, b + (b - a).normalized() * 0.4, 1.0, Color("#f2f3f5"))
		# F's night photos (2026-11-21): a white lamp on every spike's tip.
		var tip := b + (b - a).normalized() * 0.4
		_prism(_circle(Vector2(tip.x, tip.z), 0.6, 4), tip.y - 0.2, tip.y + 0.9, STADIUM_TIP, STADIUM_TIP, M_LAMP, M_LAMP)
	# The needle (mapped 30-100 m): a white spindle through a dark hub ring where the cables
	# meet (37-43 m, 15.6 m across), the folded roof stored in a white drum above it (55-63 m,
	# 21 m across), and a red light on its tip; a cable from the hub to every third mast's
	# angle on the roof's inner edge.
	var steel := Color("#f1f1ee")
	var ring10 := func(radius: float) -> PackedVector2Array:
		var ring := PackedVector2Array()
		for k in 10:
			ring.append(c + Vector2.from_angle(TAU * k / 10.0) * radius)
		return ring
	_frustum(ring10.call(0.6), street + 30.0, ring10.call(1.0), street + 37.0, steel)
	_prism(ring10.call(7.8), street + 37.0, street + 43.0, Color("#2c2d31"), Color("#3a3b40"), M_STONE, M_STONE)
	_frustum(ring10.call(1.0), street + 43.0, ring10.call(1.2), street + 51.5, steel)
	_frustum(ring10.call(1.2), street + 51.5, ring10.call(10.5), street + 55.0, steel)
	_frustum(ring10.call(10.5), street + 55.0, ring10.call(10.5), street + 61.0, Color("#e6e7e4"))
	_frustum(ring10.call(10.5), street + 61.0, ring10.call(1.6), street + 63.5, steel, steel)
	_frustum(ring10.call(1.0), street + 63.5, ring10.call(0.3), street + 99.0, steel)
	_prism(ring10.call(0.45), street + 99.0, street + 100.5, Color("#ff3b30"), Color("#ff6a5c"), M_LAMP, M_LAMP)
	var hub := Vector3(c.x, street + 40.0, c.y)
	var keep_id := _id
	_id = 0
	for k in range(0, n, 3):
		var h: Vector2 = hole[k]
		# A few cm of height apart at the hub, so neighbours' flat tops don't z-fight there.
		var lift := Vector3(0.0, (k / 3 % 5) * 0.03, 0.0)
		_beam(hub + lift, Vector3(h.x, hole_y, h.y), 0.18, Color("#c8cbd0"), false)
	_id = keep_id


# --- Praga: St Florian's cathedral and Bazar Różyckiego (2026-11-02, photo reports) ----------

## Bazar Różyckiego (Targowa, since 1882): Warsaw's oldest market. From the Mac's photo report
## (docs/landmarks/photo-reports/bazar_rozyckiego.md: one 2023 photo and the orthophoto): the old
## stalls, a dense patchwork of low tin- and tarp-roofed sheds with awnings and crates, face the
## 2023 rebuild's grid of dark green box kiosks with flat white-edged roofs across narrow lanes.
## OpenStreetMap maps the stalls as 26 retail outlines 4.3 m tall; the 16 regular 5.7 x 9.7 and
## 5.8 x 11.7 m boxes are the new kiosks, the rest the old stall rows (cut into stalls 2.6-4.2 m
## wide, seeded by position). Spec docs/landmarks/specs/bazar.md.
const BAZAR_BOX := Rect2(1025.0, -2032.0, 110.0, 70.0)
const BAZAR_KIOSK := Color("#2f6b55")
const BAZAR_KIOSK_ROOF := Color("#3b7a62")
const BAZAR_FASCIA := Color("#e9ece6")
const BAZAR_SHUTTER := Color("#9a9c98")
const BAZAR_GLASS := Color(1.0, 0.84, 0.58)
const BAZAR_DOOR := Color("#23262a")
const BAZAR_PLINTH := Color("#5a5854")
## The old stalls' walls (faded paint, sheet metal) and roofs (tin, blue tarp, rust, grey felt).
const BAZAR_WALLS := ["#b9b2a2", "#8f9a9e", "#c7b98f", "#7f8f7a", "#a46d52", "#d6d0c2", "#6f7d8c"]
const BAZAR_ROOFS := ["#7d8084", "#3f6fa8", "#8a5638", "#5e5d59", "#9a9a94", "#4f7fb0", "#6e4a36"]
## Awnings (striped canvas reads as one colour from above) and the crates' wood.
const BAZAR_AWNINGS := ["#c0392b", "#2e6da4", "#e0b33a", "#3f8f5a", "#e7e2d6"]
const BAZAR_CRATE := Color("#a7814f")


func _find_bazar() -> void:
	var stalls: Array = []
	var kiosks: Array = []
	for bld in data["buildings"]:
		if bld.get("kind", "") != "retail" or float(bld["h"]) > 5.0:
			continue
		var q := _pts(bld["p"])
		if q.size() < 3 or not BAZAR_BOX.has_point(_centre(q)):
			continue
		if _bazar_kiosk(q):
			kiosks.append(q)
		else:
			stalls.append(q)
	if stalls.is_empty() and kiosks.is_empty():
		return
	_add_site("bazar", stalls + kiosks)
	if not sites.is_empty() and sites[-1]["key"] == "bazar":
		sites[-1]["stalls"] = stalls
		sites[-1]["kiosks"] = kiosks


## A new kiosk: a four-cornered box of 45-75 m^2 with right angles.
func _bazar_kiosk(q: PackedVector2Array) -> bool:
	if q.size() != 4:
		return false
	var area := absf(_area(q))
	if area < 45.0 or area > 75.0:
		return false
	for i in 4:
		var e0 := (q[(i + 1) % 4] - q[i]).normalized()
		var e1 := (q[(i + 2) % 4] - q[(i + 1) % 4]).normalized()
		if absf(e0.dot(e1)) > 0.08:
			return false
	return true


## A seeded 0..1 from a stall's position and a salt (the same every run and every sector).
func _bazar_rand(p: Vector2, salt: int) -> float:
	var x := sin(p.x * 12.9898 + p.y * 78.233 + float(salt) * 37.719) * 43758.5453
	return x - floorf(x)


func _build_bazar(site: Dictionary) -> void:
	for q: PackedVector2Array in site["kiosks"]:
		_bazar_kiosk_box(q)
	for q: PackedVector2Array in site["stalls"]:
		_bazar_row(q)


## The frame of a ring: u along its longest edge, from the ring's centre.
func _bazar_frame(q: PackedVector2Array) -> Rect2:
	var longest := 0.0
	for i in q.size():
		var e := q[(i + 1) % q.size()] - q[i]
		if e.length() > longest:
			longest = e.length()
			_a = e.normalized()
	_b = Vector2(-_a.y, _a.x)
	_o = _centre(q)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p in q:
		lo = lo.min(_local(p))
		hi = hi.max(_local(p))
	return Rect2(lo, hi - lo)


## A 2023 kiosk: a dark green box under a flat roof with a white edge that overhangs a little,
## three shop units along each long side (whatever its length), a lit window or a grey roller
## shutter each.
func _bazar_kiosk_box(q: PackedVector2Array) -> void:
	var r := _bazar_frame(q)
	var g := _ground_under(q)
	_g = g
	var none := Color(0, 0, 0, 0)
	var top := g + 3.1
	var plan := _rect(r.get_center().x, r.get_center().y, r.size.x * 0.5, r.size.y * 0.5)
	_prism(plan, g - 0.3, g + 0.15, BAZAR_PLINTH, none, M_STONE)
	_prism(plan, g + 0.15, top, BAZAR_KIOSK, none, M_STONE)
	var roof := _rect(r.get_center().x, r.get_center().y, r.size.x * 0.5 + 0.35, r.size.y * 0.5 + 0.35)
	_prism(roof, top, top + 0.3, BAZAR_FASCIA, BAZAR_KIOSK_ROOF, M_STONE, M_STONE)
	# Three units a side (F's look check, 2026-11-03: the working count; the photo shows paired
	# rows but hides their ends).
	var units := 3
	var uw := r.size.x / units
	for sv: float in [-1.0, 1.0]:
		var v := r.get_center().y + sv * (r.size.y * 0.5 + 0.04)
		for k in units:
			var u0 := r.position.x + uw * k + 0.25
			var u1 := r.position.x + uw * (k + 1) - 0.25
			var lit := _bazar_rand(_w(u0, v), 3) < 0.6
			_mode = M_PAVILION if lit else M_STONE
			_wall(_w(u0, v), _w(u1, v), g + 0.35, g + 2.5, _b * sv, BAZAR_GLASS if lit else BAZAR_SHUTTER)
	_mode = M_STONE
	_collide(plan)


## An old stall row: the outline cut into stalls 2.6-4.2 m wide along its length, each clipped to
## the outline, its own height, faded wall and patched roof; on a whole (rectangular) stall an
## awning over one long side and a stack of crates before it.
func _bazar_row(q: PackedVector2Array) -> void:
	var r := _bazar_frame(q)
	var u := r.position.x
	while u < r.end.x - 0.5:
		var w := lerpf(2.6, 4.2, _bazar_rand(_w(u, 0.0), 1))
		var u1 := minf(u + w, r.end.x)
		if r.end.x - u1 < 1.8:
			u1 = r.end.x
		var cell := _rect((u + u1) * 0.5, r.get_center().y, (u1 - u) * 0.5, r.size.y * 0.5 + 0.5)
		var pieces := Geometry2D.intersect_polygons(cell, q)
		var spot := _w(u, r.position.y)
		if not pieces.is_empty():
			var piece := _largest(pieces)
			if piece.size() >= 3 and absf(_area(piece)) > 2.0:
				var g := _ground_under(piece)
				_g = g
				var top := g + lerpf(2.5, 3.3, _bazar_rand(spot, 2))
				var wall := Color(BAZAR_WALLS[int(_bazar_rand(spot, 3) * BAZAR_WALLS.size()) % BAZAR_WALLS.size()])
				var roof := Color(BAZAR_ROOFS[int(_bazar_rand(spot, 4) * BAZAR_ROOFS.size()) % BAZAR_ROOFS.size()])
				_prism(piece, g - 0.2, top, wall, roof, M_STONE, M_STONE)
				# The old roofs are patched (F's look check: keep them apart from the kiosks' clean
				# green tops): a sheet or a tarp of another colour over part of most stalls.
				if _bazar_rand(spot, 10) < 0.7:
					var pu := lerpf(u + 0.3, u1 - 0.3, _bazar_rand(spot, 11))
					var pv := r.get_center().y + (r.size.y * 0.5) * (_bazar_rand(spot, 12) - 0.5)
					var patch := _rect(pu, pv, maxf((u1 - u) * 0.28, 0.6), maxf(r.size.y * 0.22, 0.8))
					var pc := Color(BAZAR_ROOFS[int(_bazar_rand(spot, 13) * BAZAR_ROOFS.size()) % BAZAR_ROOFS.size()])
					if pc.is_equal_approx(roof):
						pc = roof.lightened(0.25)
					for pq: PackedVector2Array in Geometry2D.intersect_polygons(patch, piece):
						if pq.size() >= 3 and not Geometry2D.is_polygon_clockwise(pq):
							_cap(pq, top + 0.04, pc)
				var whole := absf(_area(piece)) > 0.9 * (u1 - u) * r.size.y
				if whole and r.size.y < 14.0:
					var sv := -1.0 if _bazar_rand(spot, 5) < 0.5 else 1.0
					var edge := r.get_center().y + sv * r.size.y * 0.5
					var col := Color(BAZAR_AWNINGS[int(_bazar_rand(spot, 6) * BAZAR_AWNINGS.size()) % BAZAR_AWNINGS.size()])
					var a0 := _w(u + 0.15, edge)
					var a1 := _w(u1 - 0.15, edge)
					var b0 := _w(u + 0.15, edge + sv * 1.3)
					var b1 := _w(u1 - 0.15, edge + sv * 1.3)
					var hi := top - 0.35
					var lo := top - 0.9
					var n := (Vector3(_b.x, 0.0, _b.y) * sv * 0.55 + Vector3.UP * 1.3).normalized()
					_quad(Vector3(a0.x, hi, a0.y), Vector3(a1.x, hi, a1.y), Vector3(b1.x, lo, b1.y), Vector3(b0.x, lo, b0.y), n, col)
					# the shop front under it: a dark opening, or a closed shutter
					var open := _bazar_rand(spot, 7) < 0.7
					_wall(_w(u + 0.4, edge + sv * 0.03), _w(u1 - 0.4, edge + sv * 0.03), g + 0.3, lo - 0.1, _b * sv,
							BAZAR_DOOR if open else BAZAR_SHUTTER)
					if open and _bazar_rand(spot, 8) < 0.6:
						var cu := lerpf(u + 0.7, u1 - 0.7, _bazar_rand(spot, 9))
						_lbox(cu, edge + sv * 0.75, 0.35, 0.28, g, g + 0.55, BAZAR_CRATE, M_STONE, BAZAR_CRATE.lightened(0.1))
				_collide(piece)
		u = u1


# --- Port Praski (F, 2026-11-20; spec docs/landmarks/specs/port_praski.md) -----------------------

## Port Praski, the Praga bank's river port: dug from 1919, never finished, closed in 1980 and a
## fenced wasteland for forty years; since 2016 a housing quarter in a "Praga tenement" style.
## Each new block (APA, ADS: 7-8 storeys, 24-27 m) has its fronts cut into tenement-wide
## sections, each in its own material: dark red clinker, grey-brown brick, cream limestone,
## copper-framed loggias, sandstone (refs/port-praski: 90 Mapillary photos 2025-26, Bryła's view
## of Sierakowskiego 1-3 over the basin). OpenStreetMap maps them as plain outlines, newer than
## GUGiK's 2018 survey (no LoD2), so the site rebuilds every one of them, found by the vertex
## mean of its outline: [mean, look]. Looks: "row" the tenement sections, "latarnia" the brown
## tower with stacked timber loggias on Okrzei, "works" Krowia 6 (the restored red-brick works
## with its glass storey, the brick-and-glass tower behind it), "minter" the Minter tenement on
## Okrzei (1860-63, Korczak's school, a hotel from 2026: HOTEL AHOJ), "garden" the courtyard deck.
const PP_BLOCKS := [
	[Vector2(380.9, -1582.1), "latarnia"],  # Latarnia, Okrzei / Wybrzeże Szczecińskie (2016)
	[Vector2(417.7, -1611.9), "row"],       # Port, Okrzei 2 (2016)
	[Vector2(485.7, -1598.5), "row"],       # Port II, the basin side (2016-21)
	[Vector2(518.3, -1630.3), "row"],       # Port II on Krowia
	[Vector2(546.4, -1661.1), "works"],     # Krowia 6
	[Vector2(519.8, -1683.6), "row"],       # Krowia / Okrzei
	[Vector2(580.2, -1681.9), "row"],       # Sierakowskiego 4
	[Vector2(607.6, -1616.0), "row"],       # Sierakowskiego 5, round its garden court
	[Vector2(642.4, -1583.0), "row"],       # Sierakowskiego 1-3 on the quay (2024)
	[Vector2(665.9, -1692.7), "row"],       # Sierakowskiego 2, round its garden deck
	[Vector2(636.3, -1740.2), "row"],       # Sierakowskiego / Okrzei
	[Vector2(453.3, -1646.6), "minter"],    # the Minter tenement, Okrzei
	[Vector2(681.9, -1682.0), "garden"],    # Sierakowskiego 2's courtyard deck (over its garage)
]
## The basin's own buildings, the same way: the lock's control tower (red brick, a glass room
## on top) and its two pump houses at the lock's heads, and the long white sheds on the south
## pier (the rowing and rescue station's, photo 1668958797675054).
const PP_BASIN := [
	[Vector2(500.1, -1504.1), "tower"],
	[Vector2(504.5, -1483.0), "pump"],
	[Vector2(544.4, -1492.7), "pump"],
	[Vector2(552.5, -1449.4), "pier"],
	[Vector2(577.2, -1428.4), "pier"],
	[Vector2(592.2, -1412.5), "pier"],
	[Vector2(627.5, -1407.3), "pier"],
]
## How near an outline's vertex mean must lie to a listed one (metres).
const PP_FIND := 2.0
## The tenement sections: [wall, facade seed (building.gdshader facade(): storey 3.0-3.2 m, the
## window rhythm), trim (the joints, ledges and slabs)]. Read off the photos: Port II's clinker
## and limestone, Sierakowskiego 1-3's cream stone, red brick and copper loggias.
const PP_LOOKS := [
	[Color("#8a4434"), 0.18, Color("#6b3328")],   # 0 dark red clinker, wide French windows
	[Color("#857565"), 0.43, Color("#695c50")],   # 1 grey-brown brick
	[Color("#d9d0c0"), 0.31, Color("#bcb2a1")],   # 2 cream limestone, stone ledges
	[Color("#5c3f33"), 0.73, Color("#a0663f")],   # 3 copper loggias: a dark wall behind copper frames
	[Color("#a8553d"), 0.86, Color("#85412f")],   # 4 red brick
	[Color("#c9b79a"), 0.985, Color("#ab9a7f")],  # 5 sandstone
]
const PP_SECTION := 11.5        # a tenement section's width along a front (metres, about)
const PP_ROOF := Color("#a9a8a2")
const PP_GREEN_ROOF := Color("#7f9658")
const PP_GLASS := Color("#9fb6c0")    # the balconies' glass fronts
const PP_SLAB := Color("#cfcac0")     # their slabs
const PP_BRICK := Color("#a34f39")    # Krowia 6 and the lock's red brick
const PP_BRICK_TRIM := Color("#c2735b")
const PP_MINTER := Color("#d8c39a")   # the Minter tenement's warm plaster
const PP_TIMBER := Color("#8a5a3a")   # Latarnia's loggia frames


func _pp_mean(q: PackedVector2Array) -> Vector2:
	var s := Vector2.ZERO
	for p in q:
		s += p
	return s / maxf(q.size(), 1)


func _find_port_praski() -> void:
	var parts: Array = []
	var zone: Array[PackedVector2Array] = []
	var basin: Array = []
	var bzone: Array[PackedVector2Array] = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var m := _pp_mean(q)
		if m.x < 360.0 or m.x > 700.0 or m.y < -1760.0 or m.y > -1395.0:
			continue
		for spec: Array in PP_BLOCKS:
			if m.distance_to(spec[0]) < PP_FIND:
				parts.append([q, float(bld["h"]), str(spec[1])])
				zone.append(q)
				# A bent outline's centre can lie outside it (the plain block would stay and
				# z-fight the model): its hull joins the zone (Sierakowskiego 2's hull holds
				# the courtyard deck, which is ours too).
				var hull := Geometry2D.convex_hull(q)
				if hull.size() >= 4:
					zone.append(hull)
		for spec: Array in PP_BASIN:
			if m.distance_to(spec[0]) < PP_FIND:
				basin.append([q, float(bld["h"]), str(spec[1])])
				bzone.append(q)
	if not parts.is_empty():
		_add_site("port_praski", zone)
		if not sites.is_empty() and sites[-1]["key"] == "port_praski":
			sites[-1]["parts"] = parts
	# The basin's site reaches the quay, the hoarding and the lock as well as its buildings.
	var reach: Array[PackedVector2Array] = []
	reach.append(_box_poly(Rect2(488.0, -1640.0, 545.0, 245.0)))
	_add_site("pp_basin", bzone if not bzone.is_empty() else reach)
	if not sites.is_empty() and sites[-1]["key"] == "pp_basin":
		sites[-1]["parts"] = basin
		sites[-1]["box"] = _box_of(reach + bzone)


# --- the new blocks ---

func _build_port_praski(site: Dictionary) -> void:
	_pp_rings.clear()
	for p: Array in site["parts"]:
		_pp_rings.append(p[0])
	for p: Array in site["parts"]:
		var raw: PackedVector2Array = p[0]
		_pp_self = raw
		var ring := _simplify(raw, 0.25)
		if ring.size() < 3 or absf(_area(ring)) < 20.0:
			continue
		if Geometry2D.is_polygon_clockwise(ring):
			ring.reverse()
		var g := _ground_under(ring)
		_g = g
		var look: String = p[2]
		match look:
			"latarnia":
				_pp_row(ring, g, float(p[1]), [3])
			"works":
				_pp_works(ring, g, float(p[1]))
			"minter":
				_pp_minter(ring, g)
			"garden":
				_pp_garden(ring, g)
				continue
			_:
				_pp_row(ring, g, float(p[1]), [])
		_collide(raw)
		pocket_rings.append(raw)
	_mode = M_STONE


## Every part's outline while Port Praski builds, and the one building now: a wall that stands
## against a neighbour (OSM's shared party walls) is inside the block and is left out, or the two
## back-to-back walls flicker.
var _pp_rings: Array[PackedVector2Array] = []
var _pp_self := PackedVector2Array()


func _pp_party_wall(p: Vector2) -> bool:
	for r in _pp_rings:
		if r != _pp_self and Geometry2D.is_point_in_polygon(p, r):
			return true
	return false


## A seeded 0..1 for a section (the same every run and every sector).
func _pp_rand(p: Vector2, salt: int) -> float:
	return _bazar_rand(p * 0.37, salt + 101)


## A box standing on a front: from p0 to p1 along it, d0 to d1 metres out (`o` the outward
## normal), y0 to y1; its sides and top (its foot never shows).
func _pp_band(p0: Vector2, p1: Vector2, o: Vector2, d0: float, d1: float, y0: float, y1: float, col: Color) -> void:
	var poly := PackedVector2Array([p0 + o * d0, p1 + o * d0, p1 + o * d1, p0 + o * d1])
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	_prism(poly, y0, y1, col, col.lightened(0.04), M_STONE, M_STONE)


## A block in tenement sections (the "row" look): every front cut into sections about
## PP_SECTION wide, each its own look (PP_LOOKS, seeded by its place; `only` limits the looks),
## its own window rhythm (the facade shader's seed, shops on the ground floor), its own parapet
## height (the row's broken skyline), joints between the sections, stone ledges on the limestone,
## copper or timber frames round the loggias, glass balconies on some brick sections.
func _pp_row(ring: PackedVector2Array, g: float, h: float, only: Array) -> void:
	var top := g + h
	var run := 0.0
	var last := -1
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 0.05:
			continue
		var o := _out(ring, a, b)
		var t := (b - a) / length
		var n := maxi(1, roundi(length / PP_SECTION))
		for k in n:
			var s0 := a + t * (length * k / n)
			var s1 := a + t * (length * (k + 1) / n)
			var mid := (s0 + s1) * 0.5
			var pick := int(_pp_rand(mid, 1) * 6.0) % 6
			if not only.is_empty():
				pick = int(only[0])
			elif pick == last:
				pick = (pick + 1 + int(_pp_rand(mid, 2) * 4.0)) % 6
			last = pick
			var look: Array = PP_LOOKS[pick]
			var wall: Color = look[0]
			var trim: Color = look[2]
			if not only.is_empty():
				trim = PP_TIMBER
			var seed: float = look[1]
			var seg := s0.distance_to(s1)
			if _pp_party_wall(mid + o * 0.4):
				continue
			_mode = seed
			_wall(s0, s1, g - 0.3, top, o, wall, run + length * k / n)
			_mode = M_STONE
			if seg < 4.0:
				continue
			# The broken skyline: a section's parapet 0, 0.9 or 1.8 m over the roof.
			var lift: float = [0.0, 0.0, 0.9, 1.8][int(_pp_rand(mid, 3) * 4.0) % 4] if only.is_empty() else 0.0
			if lift > 0.0:
				_pp_band(s0, s1, o, -0.35, 0.0, top, top + lift, wall)
			# The joint before each section (a pier in the next one's trim, a little proud).
			if k > 0 or i > 0:
				_pp_band(s0 - t * 0.22, s0 + t * 0.22, o, 0.0, 0.16, g + 3.2, top + lift, trim)
			var fh := 3.0 + 0.7 * fposmod(seed * 7.13, 1.0)
			var floors := floori(h / fh)
			match pick:
				2:
					# limestone: a ledge every second storey and a cornice
					var j := 2
					while j < floors:
						_pp_band(s0, s1, o, 0.0, 0.14, g + j * fh - 0.12, g + j * fh + 0.06, trim)
						j += 2
					_pp_band(s0, s1, o, 0.0, 0.3, top + lift - 0.45, top + lift, trim)
				3:
					# loggias: frames at every floor slab and at both ends of the section
					for j in range(1, floors + 1):
						_pp_band(s0 + t * 0.2, s1 - t * 0.2, o, 0.0, 0.75, g + j * fh - 0.28, g + j * fh, trim)
					for e: Vector2 in [s0 + t * 0.2, s1 - t * 0.45]:
						_pp_band(e, e + t * 0.25, o, 0.0, 0.75, g + fh, top + lift, trim)
				_:
					if (pick == 0 or pick == 1 or pick == 4) and _pp_rand(mid, 4) < 0.55 and seg >= 7.0:
						# glass balconies (kit PARAPET in glass) in every third window bay
						var sp := 2.2 + 1.4 * fposmod(seed * 3.71, 1.0)
						var run0 := run + length * k / n
						var flip := Vector2(-t.y, t.x).dot(o) < 0.0
						if flip:
							kit_front(s1, s0)
						else:
							kit_front(s0, s1)
						var bay := ceili(run0 / sp - 0.5)
						while true:
							var u := (bay + 0.5) * sp - run0
							bay += 1
							if u > seg - 1.2:
								break
							if u < 1.2 or bay % 3 != 0:
								continue
							for j in range(1, floors):
								kit_balcony(seg - u if flip else u, g + j * fh + 0.26, 0.95, Balcony.PARAPET, PP_GLASS, PP_SLAB, 1.2)
		run += length
	_mode = M_STONE
	_cap(ring, top, PP_ROOF)
	# A big roof: a planted patch and a plant room (the photos' green roofs, rooftop masts).
	if absf(_area(ring)) > 700.0:
		var c := _centre(ring)
		if Geometry2D.is_point_in_polygon(c, ring) and _dist_to_ring(c, ring) > 6.0:
			_prism(_square(c, 2.2), top, top + 2.4, Color("#8f8e89"), Color("#7d7c77"), M_STONE, M_STONE)
			var d := Vector2(4.5, 0.0) if _dist_to_ring(c + Vector2(4.5, 0.0), ring) > 4.0 else Vector2(0.0, 4.5)
			if _dist_to_ring(c + d, ring) > 4.0:
				_prism(_square(c + d, 2.6), top, top + 0.35, PP_ROOF.darkened(0.1), PP_GREEN_ROOF, M_STONE, M_STONE)




## Krowia 6: the restored red-brick works (three tall storeys, arched windows, a glass and white
## storey on top) along the street fronts that face the corner of Krowia (photos 1572343553967513,
## 1227635669243797), and behind it the tower (brick and glass, terraces) up to the outline's height.
func _pp_works(ring: PackedVector2Array, g: float, h: float) -> void:
	var corner := Vector2(552.6, -1623.0)   # where the photos were taken from
	var towards := (corner - _centre(ring)).normalized()
	var strips: Array[PackedVector2Array] = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var o := _out(ring, a, b)
		if a.distance_to(b) >= 8.0 and o.dot(towards) > 0.35:
			var s := PackedVector2Array([a + o * 0.5, b + o * 0.5, b - o * 13.0, a - o * 13.0])
			if Geometry2D.is_polygon_clockwise(s):
				s.reverse()
			strips.append(s)
	# The strips of two facing edges overlap at their corner: one outline for them all first, so
	# no two old pieces stand in each other (coplanar walls and tops flicker).
	var merged: Array[PackedVector2Array] = []
	for s in strips:
		var cur := s
		var rest: Array[PackedVector2Array] = []
		for m in merged:
			var u := Geometry2D.merge_polygons(cur, m)
			var outer: Array[PackedVector2Array] = []
			for q in u:
				if not Geometry2D.is_polygon_clockwise(q):
					outer.append(q)
			if outer.size() == 1:
				cur = outer[0]
			else:
				rest.append(m)
		rest.append(cur)
		merged = rest
	var old: Array[PackedVector2Array] = []
	for s in merged:
		for r in Geometry2D.intersect_polygons(ring, s):
			if r.size() >= 3 and not Geometry2D.is_polygon_clockwise(r) and absf(_area(r)) > 40.0:
				old.append(r)
	var tower: Array[PackedVector2Array] = [ring]
	for r in old:
		var next: Array[PackedVector2Array] = []
		for piece in tower:
			for q in Geometry2D.clip_polygons(piece, _grown(r, 0.06)):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
					next.append(q)
		tower = next
	for piece in tower:
		if absf(_area(piece)) < 30.0:
			continue
		_pp_row(_simplify(piece, 0.2), g, h, [1])
	var y1 := g + 13.8
	for r in old:
		var piece := _simplify(r, 0.2)
		_prism(piece, g - 0.3, y1, PP_BRICK, Color(0, 0, 0, 0), M_STONE)
		for i in piece.size():
			var a := piece[i]
			var b := piece[(i + 1) % piece.size()]
			var length := a.distance_to(b)
			if length < 5.0 or _dist_to_ring((a + b) * 0.5, ring) > 0.4:
				continue
			kit_front(a, b)
			if _out(piece, a, b).dot(_b) < 0.0:
				kit_front(b, a)
			var bays := maxi(1, floori(length / 3.1))
			kit_window_grid(0.9, length - 0.9, bays, [g + 0.9, g + 5.4, g + 9.6], [3.0, 2.9, 2.7], Win.ARCHED,
					PP_BRICK_TRIM, PAL_GLASS_DARK, 0.62)
			kit_ledge(0.0, length, g + 4.6, 0.22, PP_BRICK_TRIM)
		_ring_slab(piece, y1 - 0.5, y1, 0.35, PP_BRICK_TRIM)
		# the glass storey set back on it, white-framed
		var top := _largest(Geometry2D.offset_polygon(piece, -1.4, Geometry2D.JOIN_MITER))
		if top.size() >= 3:
			_prism(top, y1, y1 + 3.2, PP_GLASS.darkened(0.15), Color(0, 0, 0, 0), M_PAVILION + 0.5)
			_ring_slab(top, y1 + 3.2, y1 + 3.6, 0.3, Color("#eceae4"))
			_cap(top, y1 + 3.6, Color("#e4e2dc"))


## The Minter tenement (Okrzei, 1860-63, the Praga gymnasium where Korczak sat his finals; the
## AC hotel from 2026, here HOTEL AHOJ): four tall storeys in warm plaster, the typed tenement
## facade (rusticated shop floor, tall windows, a heavy cornice), a hotel sign on the Okrzei front.
func _pp_minter(ring: PackedVector2Array, g: float) -> void:
	var h := 18.2
	_prism(ring, g - 0.3, g + h, PP_MINTER, Color(0, 0, 0, 0), HouseTypes.encode(1, 0.6))
	kit_cornice_ring(ring, g + h - 0.2, PP_MINTER.lightened(0.06), 0.45, 0.6)
	_mode = M_STONE
	_cap(ring, g + h + 0.25, PAL_ROOF_GREY)
	var okrzei := Vector2(459.5, -1671.8)
	var i := _edge_facing(ring, (okrzei - _centre(ring)).normalized(), 10.0)
	if i >= 0:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front(a, b)
		if _out(ring, a, b).dot(_b) < 0.0:
			w = kit_front(b, a)
		_usign("HOTEL AHOJ", w * 0.5, 0.25, g + h - 2.6, _b, minf(w * 0.6, 12.0), 1.4, Color("#f2e6c8"))


## Sierakowskiego 2's courtyard deck over its garage: a planted podium with paths and three trees.
func _pp_garden(ring: PackedVector2Array, g: float) -> void:
	_prism(ring, g - 0.3, g + 1.1, Color("#8f8a80"), PP_GREEN_ROOF, M_STONE, M_STONE)
	var c := _centre(ring)
	for k in 3:
		var p := c + Vector2.from_angle(TAU * k / 3.0 + 0.4) * 9.0
		if Geometry2D.is_point_in_polygon(p, ring) and _dist_to_ring(p, ring) > 2.5:
			_varso_tree(p, g + 1.1, 5.5, 2.2)
	_collide(ring)


# --- the basin: the open quay, the railing, the lock, the pier, the Doki hoarding ---

## The north quay's water edge from the lock to the basin's end, 0.6 m inland (read off the
## water map, x every 20 m): the railing runs along it.
const PP_QUAY := [Vector2(550.0, -1527.4), Vector2(560.0, -1530.4), Vector2(580.0, -1535.4), Vector2(600.0, -1540.4),
		Vector2(620.0, -1536.6), Vector2(640.0, -1539.4), Vector2(660.0, -1542.4), Vector2(676.0, -1546.0),
		Vector2(684.0, -1551.4), Vector2(700.0, -1551.4), Vector2(720.0, -1552.4), Vector2(740.0, -1551.4),
		Vector2(760.0, -1549.4), Vector2(780.0, -1546.4), Vector2(800.0, -1542.4), Vector2(820.0, -1538.4),
		Vector2(860.0, -1528.4), Vector2(900.0, -1519.4), Vector2(940.0, -1510.4), Vector2(980.0, -1501.4),
		Vector2(1020.0, -1491.4), Vector2(1060.0, -1482.4)]
## The open stretch of the new boulevard (October 2024, in front of Sierakowskiego 1-3): between
## the quay street's kerb and the water.
const PP_WALK := [Vector2(620.0, -1554.0), Vector2(637.0, -1553.2), Vector2(655.0, -1555.0), Vector2(677.0, -1559.0),
		Vector2(686.0, -1561.0), Vector2(686.5, -1551.6), Vector2(676.0, -1546.4), Vector2(660.0, -1542.8),
		Vector2(640.0, -1539.8), Vector2(620.0, -1537.0)]
## Its red-brick herringbone square at the east end (photo 1030459645977956).
const PP_HERRING := [Vector2(664.0, -1556.6), Vector2(685.5, -1560.6), Vector2(686.0, -1552.0), Vector2(668.0, -1545.0)]
## The timber seating steps down to the water (from, to along the quay).
const PP_SEAT_STEPS := [Vector2(631.0, -1538.2), Vector2(653.0, -1541.0)]
## The lock in the basin's mouth (2017-20): its chamber's axis from the west head to the east
## head, and the chamber's half width (the water map's channel, 8-10 m).
const PP_LOCK_A := Vector2(492.0, -1494.0)
const PP_LOCK_B := Vector2(548.0, -1506.0)
const PP_LOCK_HALF := 5.2
## The Doki building site's hoarding, black and blue "signal flags" with PORT PRASKI (photos
## 1006907995018108, 1030459645977956, 1499668478205423): round the quay's green west of the open
## stretch, and from the quay street's end east along the whole north quay. Kept off every road.
const PP_FENCE_W := [Vector2(560.0, -1606.0), Vector2(586.0, -1586.0), Vector2(616.0, -1556.0), Vector2(619.0, -1545.0)]
const PP_FENCE_E := [Vector2(690.0, -1626.0), Vector2(689.0, -1566.0), Vector2(700.0, -1556.0), Vector2(720.0, -1557.0),
		Vector2(740.0, -1556.0), Vector2(760.0, -1554.0), Vector2(780.0, -1551.0), Vector2(800.0, -1547.0),
		Vector2(820.0, -1543.0), Vector2(860.0, -1533.0), Vector2(900.0, -1524.0), Vector2(940.0, -1515.0),
		Vector2(980.0, -1506.0), Vector2(1020.0, -1496.0)]
const PP_FENCE_COLS := [Color("#151a22"), Color("#1f6fd0"), Color("#5ab7ea"), Color("#0e3b75"), Color("#151a22"), Color("#2a86d8")]
const PP_RAIL := Color("#24272a")
const PP_PAVE := Color("#b9b6ae")
const PP_HERRING_COL := Color("#8d6a5c")
const PP_CONCRETE := Color("#dcdad3")


func _build_pp_basin(site: Dictionary) -> void:
	# The pier's sheds stand wall to wall (OSM splits one long shed): one outline for those that
	# touch, so no party wall, slab or roof is drawn twice.
	var parts: Array = []
	var sheds: Array[PackedVector2Array] = []
	for p: Array in site["parts"]:
		if str(p[2]) == "tower" or str(p[2]) == "pump":
			parts.append(p)
			continue
		var cur: PackedVector2Array = _grown(p[0], 0.05)
		var rest: Array[PackedVector2Array] = []
		for m in sheds:
			var outer: Array[PackedVector2Array] = []
			for q in Geometry2D.merge_polygons(cur, m):
				if not Geometry2D.is_polygon_clockwise(q):
					outer.append(q)
			if outer.size() == 1:
				cur = outer[0]
			else:
				rest.append(m)
		rest.append(cur)
		sheds = rest
	for m in sheds:
		parts.append([m, 7.4, "shed"])
	for p: Array in parts:
		var raw: PackedVector2Array = p[0]
		var ring := _simplify(raw, 0.2)
		if ring.size() < 3:
			continue
		if Geometry2D.is_polygon_clockwise(ring):
			ring.reverse()
		var g := _ground_under(ring)
		_g = g
		match str(p[2]):
			"tower":
				# red brick to 7.5 m, the glass control room, a white roof slab over it
				_prism(ring, g - 0.3, g + 7.5, PP_BRICK, Color(0, 0, 0, 0), M_STONE)
				_ring_slab(ring, g + 7.2, g + 7.6, 0.25, PP_CONCRETE)
				_prism(ring, g + 7.6, g + 10.4, PP_GLASS.darkened(0.2), Color(0, 0, 0, 0), M_PAVILION + 0.5)
				_ring_slab(ring, g + 10.4, g + 10.9, 0.45, PP_CONCRETE)
				_cap(ring, g + 10.9, PP_CONCRETE.darkened(0.05))
			"pump":
				_prism(ring, g - 0.3, g + 4.4, PP_BRICK, PAL_ROOF_GREY, M_STONE, M_STONE)
				_ring_slab(ring, g + 4.1, g + 4.5, 0.2, PP_CONCRETE)
			_:
				# the pier's sheds: white render, two blue window bands, a flat roof
				_prism(ring, g - 0.3, g + 7.4, Color("#e8e6df"), Color(0, 0, 0, 0), M_STONE)
				_ring_slab(ring, g + 1.0, g + 2.5, 0.05, Color("#3d6b97"))
				_ring_slab(ring, g + 4.3, g + 6.1, 0.05, Color("#3d6b97"))
				_ring_slab(ring, g + 7.1, g + 7.6, 0.2, PP_CONCRETE)
				_cap(ring, g + 7.6, PAL_ROOF_PALE)
		_collide(raw)
		pocket_rings.append(raw)
	_pp_walk()
	_pp_railing()
	_pp_lock()
	_pp_fence(PackedVector2Array(PP_FENCE_W))
	_pp_fence(PackedVector2Array(PP_FENCE_E))
	_mode = M_STONE


## A flat paving laid on the terrain (each corner 6 cm over its own ground): no wall, no roof grid.
func _pp_drape(poly: PackedVector2Array, col: Color, lift := 0.06) -> void:
	var ids := Geometry2D.triangulate_polygon(poly)
	var keep := _no_roof
	_no_roof = true
	_mode = M_STONE
	for k in range(0, ids.size(), 3):
		var q: Array[Vector3] = []
		for m in 3:
			var p := poly[ids[k + m]]
			q.append(Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y))
		_tri(q[0], q[1], q[2], Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_no_roof = keep


## The open boulevard: grey block paving, the herringbone square, lamps with a hooked arm, wooden
## benches facing the water, and the timber steps people sit on, down to the water.
func _pp_walk() -> void:
	var walk := PackedVector2Array(PP_WALK)
	if Geometry2D.is_polygon_clockwise(walk):
		walk.reverse()
	_pp_drape(walk, PP_PAVE)
	var sq := PackedVector2Array(PP_HERRING)
	if Geometry2D.is_polygon_clockwise(sq):
		sq.reverse()
	_pp_drape(sq, PP_HERRING_COL, 0.09)
	# lamps along the land side, benches along the water side
	var lamps := [Vector2(624.0, -1551.0), Vector2(642.0, -1551.4), Vector2(660.0, -1554.0), Vector2(678.0, -1557.0)]
	for p: Vector2 in lamps:
		var y: float = map.terrain_height(p.x, p.y)
		_prism(_square(p, 0.09), y, y + 6.0, Color("#8e9396"), Color(0, 0, 0, 0), M_STONE)
		_pp_band(p, p + Vector2(0.0, 1.6), Vector2(1.0, 0.0), -0.05, 0.05, y + 5.8, y + 6.0, Color("#8e9396"))
		_prism(_square(p + Vector2(0.0, 1.5), 0.22), y + 5.55, y + 5.85, Color("#fff1c8"), Color("#8e9396"), M_LAMP, M_STONE)
	for k in 4:
		var p := Vector2(624.0 + k * 13.5, 0.0)
		p.y = -1541.5 - (p.x - 620.0) * 0.13
		if p.x > 629.0 and p.x < 655.0:
			continue  # the steps are there
		var y: float = map.terrain_height(p.x, p.y)
		var t := Vector2(1.0, 0.13).normalized()
		var o := Vector2(t.y, -t.x)   # the back away from the water
		_pp_band(p - t * 1.0, p + t * 1.0, -o, -0.25, 0.25, y + 0.42, y + 0.5, PAL_TIMBER)
		_pp_band(p - t * 1.0, p + t * 1.0, -o, -0.3, -0.24, y + 0.5, y + 0.95, PAL_TIMBER)
		for e: Vector2 in [p - t * 0.85, p + t * 0.75]:
			_pp_band(e, e + t * 0.1, -o, -0.25, 0.25, y, y + 0.42, PP_RAIL)
	# the seating steps: three timber tiers down from the quay towards the water, 0.45 m each
	var a: Vector2 = PP_SEAT_STEPS[0]
	var b: Vector2 = PP_SEAT_STEPS[1]
	var tt := (b - a).normalized()
	var water := Vector2(tt.y, -tt.x)
	if water.y < 0.0:
		water = -water   # the water lies south of the quay (+z)
	var g := minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))
	var wl: float = map.terrain_height((a.x + b.x) * 0.5 + water.x * 6.0, (a.y + b.y) * 0.5 + water.y * 6.0)
	for k in 4:
		var y := g - 0.45 * k
		if y < wl + 0.3:
			break
		_pp_band(a, b, water, -0.6 + k * 0.9, 0.3 + k * 0.9, minf(wl, y - 1.0), y, PAL_TIMBER if k % 2 == 0 else PAL_TIMBER.darkened(0.12))


## The black railing along the quay: a top rail and a post every 3 m (none at the steps).
func _pp_railing() -> void:
	for i in PP_QUAY.size() - 1:
		var a: Vector2 = PP_QUAY[i]
		var b: Vector2 = PP_QUAY[i + 1]
		var length := a.distance_to(b)
		var t := (b - a) / length
		var o := Vector2(t.y, -t.x)
		var n := maxi(1, roundi(length / 3.0))
		for k in n:
			var p0 := a + t * (length * k / n)
			var p1 := a + t * (length * (k + 1) / n)
			var m := (p0 + p1) * 0.5
			if m.x > PP_SEAT_STEPS[0].x - 0.5 and m.x < PP_SEAT_STEPS[1].x + 0.5:
				continue
			var y0: float = map.terrain_height(p0.x, p0.y)
			var y1: float = map.terrain_height(p1.x, p1.y)
			var y := minf(y0, y1)
			_pp_band(p0, p1, o, -0.03, 0.03, y + 1.0, y + 1.08, PP_RAIL)
			_pp_band(p0, p0 + t * 0.06, o, -0.03, 0.03, y0 - 0.1, y0 + 1.0, PP_RAIL)
			_pp_band(p0, p1, o, -0.015, 0.015, y + 0.12, y + 0.18, PP_RAIL)


## The lock: white concrete walls along both sides of the chamber, its two heads' striped gates
## (yellow and black, under the deck's level) and a pontoon with the rescue boats inside it.
func _pp_lock() -> void:
	var t := (PP_LOCK_B - PP_LOCK_A).normalized()
	var o := Vector2(-t.y, t.x)
	var c := (PP_LOCK_A + PP_LOCK_B) * 0.5
	var wl: float = map.terrain_height(c.x, c.y)
	for s: float in [-1.0, 1.0]:
		var e0 := PP_LOCK_A + o * s * PP_LOCK_HALF
		var e1 := PP_LOCK_B + o * s * PP_LOCK_HALF
		var gy := maxf(map.terrain_height(e0.x + o.x * s * 3.0, e0.y + o.y * s * 3.0), map.terrain_height(e1.x + o.x * s * 3.0, e1.y + o.y * s * 3.0))
		_pp_band(e0, e1, o * s, 0.0, 1.4, wl - 0.5, gy + 0.35, PP_CONCRETE)
	for u: float in [3.0, PP_LOCK_A.distance_to(PP_LOCK_B) - 3.0]:
		var p := PP_LOCK_A + t * u
		var gy: float = map.terrain_height(p.x + o.x * (PP_LOCK_HALF + 3.0), p.y + o.y * (PP_LOCK_HALF + 3.0))
		var n := 6
		for k in n:
			var v0 := -PP_LOCK_HALF + 2.0 * PP_LOCK_HALF * k / n
			var v1 := -PP_LOCK_HALF + 2.0 * PP_LOCK_HALF * (k + 1) / n
			_pp_band(p + o * v0 - t * 0.6, p + o * v1 - t * 0.6, t, 0.0, 1.2, wl - 0.3, gy - 0.4,
					Color("#e8c22c") if k % 2 == 0 else Color("#1d1d1f"))
		# the walkway over the gate
		_pp_band(p - o * (PP_LOCK_HALF + 1.4) - t * 0.9, p + o * (PP_LOCK_HALF + 1.4) - t * 0.9, t, 0.0, 1.8, gy - 0.4, gy - 0.1, PP_CONCRETE)
	# the pontoon by the north quay just inside the basin, two small boats on it
	var pa := Vector2(556.0, -1524.0)
	var pt := Vector2(0.95, 0.31).normalized()
	var po := Vector2(pt.y, -pt.x)
	var pw: float = map.terrain_height(pa.x + 4.0, pa.y + 4.0)
	_pp_band(pa, pa + pt * 18.0, po, -1.2, 1.2, pw - 0.2, pw + 0.45, Color("#9a9c9a"))
	for k in 2:
		var bc := pa + pt * (5.0 + k * 8.0) - po * 2.9
		var hull := PackedVector2Array([bc - pt * 2.8 - po * 1.0, bc + pt * 2.0 - po * 1.0, bc + pt * 3.1, bc + pt * 2.0 + po * 1.0, bc - pt * 2.8 + po * 1.0])
		if Geometry2D.is_polygon_clockwise(hull):
			hull.reverse()
		var paint := Color("#d9372e") if k == 0 else Color("#2b5fa8")
		_prism(hull, pw - 0.3, pw + 0.55, paint, Color("#efefea"), M_STONE, M_STONE)
		_prism(_square(bc - pt * 0.6, 0.75), pw + 0.55, pw + 1.6, Color("#f2f2ee"), paint, M_STONE, M_STONE)


## A hoarding along a polyline: 2.5 m panels in the black and blues of the signal flags, a
## lighter diamond on some, a post at each corner, and PORT PRASKI in white on the longest runs.
func _pp_fence(line: PackedVector2Array) -> void:
	var k := 0
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var length := a.distance_to(b)
		var t := (b - a) / length
		var o := Vector2(t.y, -t.x)
		var n := maxi(1, roundi(length / 2.5))
		for j in n:
			var p0 := a + t * (length * j / n)
			var p1 := a + t * (length * (j + 1) / n)
			var y := minf(map.terrain_height(p0.x, p0.y), map.terrain_height(p1.x, p1.y))
			var col: Color = PP_FENCE_COLS[int(_pp_rand(p0, 7) * PP_FENCE_COLS.size()) % PP_FENCE_COLS.size()]
			_pp_band(p0, p1, o, -0.04, 0.04, y - 0.1, y + 3.0, col)
			if _pp_rand(p0, 8) < 0.35:
				# a motif: a pale diamond (two triangles) on both faces
				var m := (p0 + p1) * 0.5
				var lit := Color("#c9e6f7") if col.v < 0.3 else Color("#101318")
				for s: float in [-1.0, 1.0]:
					var f := m + o * s * 0.075
					var nn := Vector3(o.x * s, 0.0, o.y * s)
					var l := f - t * 0.7
					var r := f + t * 0.7
					_quad(Vector3(l.x, y + 1.25, l.y), Vector3(f.x, y + 0.55, f.y), Vector3(r.x, y + 1.25, r.y), Vector3(f.x, y + 1.95, f.y), nn, lit)
			k += 1
		_pp_band(a - t * 0.06, a + t * 0.06, o, -0.08, 0.08, map.terrain_height(a.x, a.y) - 0.1, map.terrain_height(a.x, a.y) + 3.2, PP_RAIL)
		var ring := PackedVector2Array([a - o * 0.08, b - o * 0.08, b + o * 0.08, a + o * 0.08])
		_collide(ring)
		# the words on the long runs, both faces (the water's side reads a joke)
		if length > 35.0:
			var w := kit_front(a, b)
			var y: float = map.terrain_height((a.x + b.x) * 0.5, (a.y + b.y) * 0.5)
			_usign("PORT PRASKI", w * 0.3, 0.12, y + 0.8, _b, 11.0, 1.5, Color("#f4f6f8"))
			_usign("STATKI WKRÓTCE", w * 0.7, -0.12, y + 0.8, -_b, 14.0, 1.5, Color("#f4f6f8"))


# --- Pomnik Kościuszkowców (F 2026-11-20: "it's there", with the skaters round it) ---------------

## The monument's plinth outline on the plaza (OSM's plaza keeps it as a notch) and the soldier's
## facing: west, to the left bank, the way the division tried to cross in September 1944.
const KOSC_PLINTH := [Vector2(474.0, -1551.0), Vector2(461.0, -1548.0), Vector2(460.0, -1554.0), Vector2(472.0, -1557.0)]
const KOSC_AT := Vector2(466.7, -1552.5)
const KOSC_A := Vector2(-0.974, 0.225)
const KOSC_BRONZE := Color("#55604f")   # the green-grey patina of the bridge photos
const KOSC_GRANITE := Color("#77736d")
const KOSC_PAVING := Color("#b9b4aa")
## The skaters' granite ledges on the plaza, west of the monument: [u, v, half length, half width].
const KOSC_LEDGES := [[11.0, -7.5, 5.0, 0.45], [11.0, 7.5, 5.0, 0.45], [24.0, 0.0, 3.5, 0.45]]


func _find_kosciuszkowcy() -> void:
	_add_site("kosciuszkowcy", [PackedVector2Array(KOSC_PLINTH)])


## Pomnik Kościuszkowców (Andrzej Kasten and Bogusław Chyliński, 1985), from the Mapillary
## photos from the bridge ramp (refs/kosciuszkowcy): a 12 m bronze soldier on a dark granite
## plinth, 16 m in all, striding west to the river, his left arm flung up and out with the hand
## open (Warsaw calls it "Pięć piw proszę", five beers please), the PPSh at his right hip, the
## hood over his helmet and a cape that sweeps back and to his right like a sail down to the
## plinth. Round it the granite plaza, the skaters' ledges.
func _build_kosciuszkowcy(_site: Dictionary) -> void:
	_mon_frame(KOSC_AT, KOSC_A)
	var g := _ground_under(PackedVector2Array(KOSC_PLINTH))
	_g = g
	# the plinth: a step all round, then the dark granite block, a little narrower at its top
	_lbox(0.0, 0.0, 7.4, 3.9, g - 0.3, g + 0.35, KOSC_PAVING.darkened(0.08), M_STONE, KOSC_PAVING)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 6.4, 3.0), g + 0.35, _rect(0.0, 0.0, 6.04, 2.73), g + 3.8, KOSC_GRANITE, KOSC_GRANITE.lightened(0.05))
	_lbox(0.0, 0.0, 6.15, 2.85, g + 3.7, g + 4.0, KOSC_GRANITE.darkened(0.12), M_STONE, KOSC_GRANITE.lightened(0.05))
	var y := g + 4.0
	var bz := KOSC_BRONZE
	var k := 12.0 / 3.3
	# the legs: the left one forward and bent, the right one stretched back
	_beam(_mon_p(0.1 * k, -0.15 * k, y + 1.55 * k), _mon_p(0.75 * k, -0.2 * k, y + 0.85 * k), 0.27 * k, bz)
	_beam(_mon_p(0.75 * k, -0.2 * k, y + 0.85 * k), _mon_p(0.85 * k, -0.22 * k, y + 0.05 * k), 0.25 * k, bz)
	_beam(_mon_p(-0.05 * k, 0.15 * k, y + 1.55 * k), _mon_p(-0.75 * k, 0.2 * k, y + 0.05 * k), 0.26 * k, bz)
	_lbox(0.9 * k, -0.22 * k, 0.2 * k, 0.1 * k, y, y + 0.12 * k, bz)
	_lbox(-0.72 * k, 0.2 * k, 0.2 * k, 0.1 * k, y, y + 0.12 * k, bz)
	# the body, leaning into the stride; the hooded head with the helmet's brim
	_frustum(_rect(0.1 * k, 0.0, 0.26 * k, 0.33 * k), y + 1.45 * k, _rect(0.32 * k, 0.0, 0.22 * k, 0.36 * k), y + 2.55 * k, bz, bz)
	_beam(_mon_p(0.36 * k, 0.0, y + 2.5 * k), _mon_p(0.42 * k, 0.0, y + 2.68 * k), 0.15 * k, bz)
	_frustum(_rect(0.44 * k, 0.0, 0.17 * k, 0.16 * k), y + 2.66 * k, _rect(0.4 * k, 0.0, 0.1 * k, 0.1 * k), y + 3.05 * k, bz.darkened(0.06), bz)
	_lbox(0.5 * k, 0.0, 0.2 * k, 0.19 * k, y + 2.8 * k, y + 2.84 * k, bz.darkened(0.1))
	# the left arm flung up and out, the open hand: five fingers (five beers)
	var shoulder := _mon_p(0.36 * k, -0.34 * k, y + 2.45 * k)
	var wrist := _mon_p(1.15 * k, -1.05 * k, y + 3.45 * k)
	_beam(shoulder, wrist, 0.13 * k, bz)
	for f in 5:
		var spread := -0.5 + 0.25 * f
		var tip := _mon_p((1.15 + 0.22 * cos(spread)) * k, (-1.05 - 0.22 * sin(spread + 0.8)) * k, y + (3.45 + 0.2 + 0.05 * f) * k)
		_beam(wrist, tip, 0.035 * k, bz)
	# the right arm down to the hip and the PPSh: the barrel forward, the drum under it
	var rs := _mon_p(0.3 * k, 0.36 * k, y + 2.4 * k)
	var rh := _mon_p(0.42 * k, 0.42 * k, y + 1.7 * k)
	_beam(rs, rh, 0.12 * k, bz)
	_beam(_mon_p(0.1 * k, 0.42 * k, y + 1.62 * k), _mon_p(1.05 * k, 0.4 * k, y + 1.82 * k), 0.07 * k, bz.darkened(0.12))
	_mode = M_STONE
	_frustum(_circle(_w(0.55 * k, 0.42 * k), 0.13 * k, 8), y + 1.45 * k, _circle(_w(0.55 * k, 0.42 * k), 0.13 * k, 8), y + 1.62 * k, bz.darkened(0.12), bz.darkened(0.12))
	# the cape: from the hood and both shoulders back and out to his right, a sail down to the plinth
	var cb := bz.darkened(0.08)
	var hood := _mon_p(0.25 * k, 0.0, y + 3.0 * k)
	var sl := _mon_p(0.2 * k, -0.4 * k, y + 2.5 * k)
	var sr := _mon_p(0.2 * k, 0.4 * k, y + 2.5 * k)
	var far_top := _mon_p(-1.1 * k, 1.25 * k, y + 2.75 * k)
	var far_low := _mon_p(-1.35 * k, 1.55 * k, y + 0.35 * k)
	var back_low := _mon_p(-1.0 * k, -0.3 * k, y + 0.25 * k)
	var mid := _mon_p(-1.25 * k, 0.55 * k, y + 1.4 * k)
	# the cape's bulk: a second, darker fold behind the sail, so it reads as a heavy wedge from the
	# side too and not as one sheet (the bridge photos: a trapezoid as wide as the man is tall)
	var fold_top := _mon_p(-1.45 * k, 1.0 * k, y + 2.35 * k)
	var fold_low := _mon_p(-1.6 * k, 1.2 * k, y + 0.3 * k)
	var nape := _mon_p(-0.4 * k, 0.5 * k, y + 2.4 * k)
	var crest := _mon_p(-0.45 * k, 0.6 * k, y + 2.95 * k)
	# each quad as two triangles with their own normals (the cloth's quads are not flat)
	var cloth := [[hood, sr, far_top, crest, cb], [sr, far_top, far_low, mid, cb],
			[hood, crest, mid, sl, cb.lightened(0.04)], [crest, far_top, mid, mid, cb.lightened(0.04)],
			[sl, mid, far_low, back_low, cb.lightened(0.02)],
			[sl, back_low, _mon_p(0.0, -0.35 * k, y + 1.3 * k), _mon_p(0.1 * k, -0.4 * k, y + 2.2 * k), cb],
			[sr, far_top, fold_top, nape, cb.darkened(0.1)], [far_top, far_low, fold_low, fold_top, cb.darkened(0.14)],
			[nape, fold_top, fold_low, back_low, cb.darkened(0.1)]]
	for q: Array in cloth:
		var pa: Vector3 = q[0]
		var pb: Vector3 = q[1]
		var pc: Vector3 = q[2]
		var pd: Vector3 = q[3]
		_tri(pa, pb, pc, (pb - pa).cross(pc - pa).normalized(), q[4], Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		if pd != pc:
			_tri(pa, pc, pd, (pc - pa).cross(pd - pa).normalized(), q[4], Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# the skaters' ledges: low granite blocks on the plaza in front of him
	for l: Array in KOSC_LEDGES:
		var lu: float = l[0]
		var lv: float = l[1]
		var lg: float = map.terrain_height(_w(lu, lv).x, _w(lu, lv).y)
		_lbox(lu, lv, float(l[2]), float(l[3]), lg - 0.2, lg + 0.45, KOSC_GRANITE.lightened(0.12), M_STONE, KOSC_GRANITE.lightened(0.2))
		_collide(_rect(lu, lv, float(l[2]), float(l[3])))
	_collide(_rect(0.0, 0.0, 6.4, 3.0))
	_mode = M_STONE


## The portal in a broad flight (s0 its foot, s1 its head, w wide): a concrete block over the
## flight's middle from the foot to the head, its front a warm lit opening into the bank.
func _stadium_portal(s0: Vector2, s1: Vector2, w: float) -> void:
	var run_len := s0.distance_to(s1)
	if run_len < PORTAL_MIN_RUN:
		return
	if map.ground_height(s1.x, s1.y) < map.ground_height(s0.x, s0.y):
		var sw := s0
		s0 = s1
		s1 = sw
	var e := (s1 - s0) / run_len
	var side := Vector2(-e.y, e.x) * PORTAL_W * 0.5
	var foot: float = map.ground_height(s0.x, s0.y)
	var head: float = maxf(map.ground_height(s1.x, s1.y), foot + 3.6)
	var poly := PackedVector2Array([s0 - side - e * 0.4, s0 + side - e * 0.4, s1 + side, s1 - side])
	_prism(poly, foot - 0.4, head + 0.25, PORTAL_CONCRETE, PORTAL_CONCRETE.darkened(0.08), M_STONE, M_STONE)
	# The opening on the block's front, inset from its edges, glowing warm at night (dark glass by day it reads as a doorway).
	var f := s0 - e * 0.46
	var o := side * 0.78
	var top := foot + minf(head - foot - 0.7, 4.2)
	_mode = M_LAMP
	_quad(Vector3(f.x - o.x, foot, f.y - o.y), Vector3(f.x + o.x, foot, f.y + o.y),
			Vector3(f.x + o.x, top, f.y + o.y), Vector3(f.x - o.x, top, f.y - o.y), Vector3(-e.x, 0.0, -e.y), PORTAL_GLOW)
	# A lit line under the block's head beam, as in the photo.
	_quad(Vector3(f.x - side.x, top + 0.35, f.y - side.y), Vector3(f.x + side.x, top + 0.35, f.y + side.y),
			Vector3(f.x + side.x, top + 0.5, f.y + side.y), Vector3(f.x - side.x, top + 0.5, f.y - side.y), Vector3(-e.x, 0.0, -e.y), PORTAL_GLOW)
	_mode = M_STONE


## The Arka (F's photos, 2026-11-21): the stadium's east pedestrian entrance, a granite headwall at the
## foot of the embankment, at the end of the sunken service road (OSM 2156) that runs down the cut,
## with a tall white-rimmed arch and lit glass doors, the stair flights running up on both sides.
## The wall closes the cut: its top is level with the terrace the flights climb to.
func _stadium_arka() -> void:
	var e := ARKA_OUT.normalized()
	var side := Vector2(-e.y, e.x)
	var a := ARKA_AT - e * ARKA_BACK
	var g: float = map.ground_height(a.x + e.x * 2.0, a.y + e.y * 2.0)
	var n3 := Vector3(e.x, 0.0, e.y)
	# The slab behind the doorway's recess (1.3 m deep, so the lit glass shows through the arch),
	# and a cap over the recess.
	var front := a - e * 1.3
	var back := a - e * (1.3 + ARKA_DEPTH)
	_prism(PackedVector2Array([front - side * ARKA_HALF, front + side * ARKA_HALF, back + side * ARKA_HALF, back - side * ARKA_HALF]),
			g - 3.0, g + ARKA_TOP, ARKA_GRANITE, PORTAL_CONCRETE, M_STONE, M_STONE)
	var cap0 := a + e * 0.05
	_quad(Vector3(cap0.x - side.x * ARKA_HALF, g + ARKA_TOP, cap0.y - side.y * ARKA_HALF), Vector3(cap0.x + side.x * ARKA_HALF, g + ARKA_TOP, cap0.y + side.y * ARKA_HALF),
			Vector3(front.x + side.x * ARKA_HALF, g + ARKA_TOP, front.y + side.y * ARKA_HALF), Vector3(front.x - side.x * ARKA_HALF, g + ARKA_TOP, front.y - side.y * ARKA_HALF), Vector3.UP, PORTAL_CONCRETE)
	# The arch: points along an ellipse from one springing to the other (across, up).
	var segs := 14
	var arch: Array[Vector2] = []
	for i in segs + 1:
		var ang := PI * float(i) / float(segs)
		arch.append(Vector2(-cos(ang) * ARKA_OPEN, ARKA_SPRING + sin(ang) * ARKA_RISE))
	var f := a + e * 0.05
	var at := func(u: float, v: float, d: float) -> Vector3:
		var q: Vector2 = f + side * u - e * d
		return Vector3(q.x, g + v, q.y)
	# The rim's outer edge: the arch pushed out by ARKA_RIM (from its centre).
	var rim := func(p: Vector2) -> Vector2:
		var c := Vector2(0.0, ARKA_SPRING)
		return c + (p - c) * ((p - c).length() + ARKA_RIM) / maxf((p - c).length(), 0.01)
	# The headwall's face round the rim: the piers, then the spandrel above each arch segment.
	var out_arch: Array[Vector2] = []
	for q: Vector2 in arch:
		out_arch.append(rim.call(q))
	_quad(at.call(-ARKA_HALF, -0.3, 0.0), at.call(out_arch[0].x, -0.3, 0.0), at.call(out_arch[0].x, ARKA_TOP, 0.0),
			at.call(-ARKA_HALF, ARKA_TOP, 0.0), n3, ARKA_GRANITE)
	_quad(at.call(out_arch[segs].x, -0.3, 0.0), at.call(ARKA_HALF, -0.3, 0.0), at.call(ARKA_HALF, ARKA_TOP, 0.0),
			at.call(out_arch[segs].x, ARKA_TOP, 0.0), n3, ARKA_GRANITE)
	for i in segs:
		var o0: Vector2 = out_arch[i]
		var o1: Vector2 = out_arch[i + 1]
		_quad(at.call(o0.x, o0.y, 0.0), at.call(o1.x, o1.y, 0.0), at.call(o1.x, ARKA_TOP, 0.0), at.call(o0.x, ARKA_TOP, 0.0), n3, ARKA_GRANITE)
	# The white rim, proud of the wall, with its legs down to the ground; it glows at night so it reads
	# from the wide frame.
	_mode = M_LAMP
	for i in segs:
		var i0: Vector2 = arch[i]
		var i1: Vector2 = arch[i + 1]
		_quad(at.call(i0.x, i0.y, -0.2), at.call(i1.x, i1.y, -0.2), at.call(out_arch[i + 1].x, out_arch[i + 1].y, -0.2),
				at.call(out_arch[i].x, out_arch[i].y, -0.2), n3, ARKA_WHITE)
	for sg in [-1.0, 1.0]:
		var u0: float = sg * ARKA_OPEN
		var u1: float = sg * (ARKA_OPEN + ARKA_RIM)
		_quad(at.call(minf(u0, u1), 0.0, -0.2), at.call(maxf(u0, u1), 0.0, -0.2), at.call(maxf(u0, u1), ARKA_SPRING, -0.2),
				at.call(minf(u0, u1), ARKA_SPRING, -0.2), n3, ARKA_WHITE)
	# The doors: a lit glass front set back under the arch, warm at night.
	_mode = M_LAMP
	_quad(at.call(-ARKA_OPEN, 0.0, 1.2), at.call(ARKA_OPEN, 0.0, 1.2), at.call(ARKA_OPEN, ARKA_SPRING, 1.2),
			at.call(-ARKA_OPEN, ARKA_SPRING, 1.2), n3, PORTAL_GLOW)
	for i in segs:
		var j0: Vector2 = arch[i]
		var j1: Vector2 = arch[i + 1]
		# Two triangles, the one that would have zero area at a springing left out.
		if i < segs - 1:
			_tri(at.call(j0.x, ARKA_SPRING, 1.2), at.call(j1.x, ARKA_SPRING, 1.2), at.call(j1.x, j1.y, 1.2), n3, PORTAL_GLOW,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		if i > 0:
			_tri(at.call(j0.x, ARKA_SPRING, 1.2), at.call(j1.x, j1.y, 1.2), at.call(j0.x, j0.y, 1.2), n3, PORTAL_GLOW,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# F (2026-11-21): the road to the Arka. A dark asphalt road, 8 m
	# wide, straight, as F's aerial photo shows: it runs down the middle of the cut square into the doorway.
	_mode = M_STONE
	var road_len := ARKA_BACK - 1.3  # to the cut's mouth: the plaza's own road goes on from there
	var rd0 := 0.0
	while rd0 < road_len:
		var rd1 := minf(rd0 + 1.5, road_len)
		var rp := []
		for rt: float in [rd0, rd1]:
			var k := rt / road_len
			var off := 0.0
			var c0 := a + e * (1.3 + rt) + side * off
			rp.append(c0)
		var r0: Vector2 = rp[0]
		var r1: Vector2 = rp[1]
		var ry0: float = map.ground_height(r0.x, r0.y) + 0.07
		var ry1: float = map.ground_height(r1.x, r1.y) + 0.07
		_quad(Vector3(r0.x - side.x * 5.0, ry0, r0.y - side.y * 5.0), Vector3(r0.x + side.x * 5.0, ry0, r0.y + side.y * 5.0),
				Vector3(r1.x + side.x * 5.0, ry1, r1.y + side.y * 5.0), Vector3(r1.x - side.x * 5.0, ry1, r1.y - side.y * 5.0), Vector3.UP, Color("#2a2c31"))
		rd0 = rd1
	# The cut's cheek walls and their granite parapets (map_builder SUNKEN `arka_cut`: its floor is level).
	_no_roof = true
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "")) == "stadium":
			_sunk_edges(sk)
	_no_roof = false
	_mode = M_STONE
	# Lamp posts at the top corners of the two flights that frame the entrance (F's night photo).
	for sg in [-1.0, 1.0]:
		var lq: Vector2 = a - e * 6.0 + side * (ARKA_HALF + 7.0) * sg
		var ly: float = map.ground_height(lq.x, lq.y)
		_prism(_circle(lq, 0.12, 4), ly, ly + 4.6, Color("#3a3c40"), Color("#3a3c40"), M_STONE, M_STONE)
		_prism(_circle(lq, 0.32, 4), ly + 4.6, ly + 5.0, STADIUM_LAMP, STADIUM_LAMP, M_LAMP, M_LAMP)
	_mode = M_STONE


## The ground's highest point across a flight at p (centre and both edges, `half` the half-width):
## the city's stone flight (map_builder._stair_flight) lays its treads at or over that, so a lit
## line at the centre's ground sank under every other tread (F, 2026-11-21: "the lighting on the
## stairs is a little broken").
func _stair_top(p: Vector2, half: Vector2) -> float:
	return maxf(map.ground_height(p.x, p.y), maxf(map.ground_height(p.x + half.x, p.y + half.y),
			map.ground_height(p.x - half.x, p.y - half.y)))


# --- Teatr Powszechny (docs/landmarks/specs/powszechny.md) --------------------------------------

const PWS_ORIGIN := Vector2(1636.1, -1474.2)
const PWS_WEST_NORTH := Vector2(1636.5, -1464.5)
const PWS_WEST_SOUTH := Vector2(1636.1, -1402.5)
const PWS_OFFICE_TOP := 10.9
const PWS_STAGE_TOP := 11.5
const PWS_ANNEX_TOP := 12.2
const PWS_TOWER_TOP := 18.6
const PWS_FOYER := Vector2(27.0, 53.0)
const PWS_RECESS := -0.9
const PWS_FOYER_HEAD := 8.9
## Cool grey roof membrane, lifted from the dark palette value to match the aerial views in game light.
const PWS_ROOF := Color("#b9babc")


## Build the full SKINS replacement around the open court, then use the mapped ring for collision.
func _build_powszechny(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := _simplify(outline, 0.25)
	_g = map.terrain_height(1636.3, -1431.0)
	_mode = M_STONE
	_o = PWS_ORIGIN
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	var court := _urect(22.6, 34.8, 41.6, 63.6)
	var annex := _lpoly([[20.4, 0.0], [22.5, 0.2], [36.5, 1.3], [36.5, 10.0], [20.4, 10.0]])
	_powszechny_roofs(ring, court, annex)
	_powszechny_tower()
	_powszechny_plant()
	_powszechny_court(court)
	_powszechny_offices(annex)
	kit_front(PWS_WEST_NORTH, PWS_WEST_SOUTH)
	_powszechny_sign()
	_powszechny_foyer()
	_powszechny_mass(ring)
	_collide(outline)


## Close the stepped envelope and leave the west lobby open back to its recessed glazing.
func _powszechny_mass(ring: PackedVector2Array) -> void:
	var foot := _g - 1.8
	var top := _g + PWS_OFFICE_TOP
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a == PWS_WEST_SOUTH and b == PWS_WEST_NORTH:
			continue
		_wall(a, b, foot, top, _out(ring, a, b), PAL_WHITE_STONE)
	var span := PWS_WEST_NORTH.distance_to(PWS_WEST_SOUTH)
	var head := _g + PWS_FOYER_HEAD
	var cream := PAL_SANDSTONE.lightened(0.28)
	_wall(_w(0.0, 0.0), _w(PWS_FOYER.x, 0.0), foot, _g + 2.55, _b, PAL_WHITE_STONE)
	_wall(_w(0.0, 0.0), _w(PWS_FOYER.x, 0.0), _g + 2.55, top, _b, cream)
	_wall(_w(PWS_FOYER.x, 0.0), _w(PWS_FOYER.y, 0.0), head, top, _b, PAL_WHITE_STONE)
	_wall(_w(PWS_FOYER.y, 0.0), _w(span, 0.0), foot, top, _b, PAL_WHITE_STONE)
	_wall(_w(PWS_FOYER.x, PWS_RECESS), _w(PWS_FOYER.y, PWS_RECESS), foot, head, _b, PAL_DARK_STEEL)
	_wall(_w(PWS_FOYER.x, 0.0), _w(PWS_FOYER.x, PWS_RECESS), foot, head, _a, PAL_PALE_CONCRETE)
	_wall(_w(PWS_FOYER.y, PWS_RECESS), _w(PWS_FOYER.y, 0.0), foot, head, -_a, PAL_PALE_CONCRETE)
	var soffit := _urect(PWS_FOYER.x, PWS_FOYER.y, PWS_RECESS, 0.0)
	_quad(Vector3(soffit[0].x, head, soffit[0].y), Vector3(soffit[1].x, head, soffit[1].y),
			Vector3(soffit[2].x, head, soffit[2].y), Vector3(soffit[3].x, head, soffit[3].y),
			Vector3.DOWN, PAL_DARK_STEEL)


## Run tight rows of square office lights along the east and south, with service doors at grade.
func _powszechny_offices(annex: PackedVector2Array) -> void:
	var upper := [_g + 4.8, _g + 8.0]
	var length := kit_front(Vector2(1678.0, -1402.1), Vector2(1678.7, -1469.5))
	kit_window_grid(1.2, length - 1.6, 34, upper, 1.12, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.54)
	kit_window_grid(1.0, 10.0, 5, [_g + 1.4], 0.9, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.51)
	kit_door(14.0, _g - 0.45, 2.8, 1.45, PAL_GREY_STONE, PAL_DARK_DOOR)
	kit_door(56.0, _g - 0.25, 2.95, 1.6, PAL_GREY_STONE, PAL_DARK_DOOR)
	_ubox(17.0, 51.0, -0.06, 0.055, _g - 1.3, _g + 3.6, PAL_BROWN_RENDER.lightened(0.2))
	kit_face(0.055)
	kit_window_grid(18.0, 50.0, 15, [_g + 1.4], 0.85, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.48)
	kit_face(0.0)
	for h: float in [4.58, 7.79]:
		kit_ledge(0.25, length - 0.3, _g + h, 0.14, PAL_PALE_CONCRETE, 0.12)
	length = kit_front(PWS_WEST_SOUTH, Vector2(1678.0, -1402.1))
	kit_window_grid(7.0, length - 4.1, 19, upper, 1.12, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.54)
	kit_window_grid(13.4, length - 4.1, 15, [_g + 1.4], 0.9, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.48)
	kit_window_grid(4.7, 6.6, 1, [_g + 1.4, _g + 4.8, _g + 8.0],
			1.12, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.51)
	kit_door(9.9, _g - 0.2, 2.9, 2.7, PAL_GREY_STONE, PAL_GLASS_STEEL)
	for h: float in [4.58, 7.79]:
		kit_ledge(6.8, length - 0.3, _g + h, 0.14, PAL_PALE_CONCRETE, 0.12)
	length = kit_front(annex[2], annex[1])
	kit_window_grid(2.2, length - 1.1, 4, [_g + 7.3], 1.1, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.44)
	kit_door(length * 0.54, _g - 0.3, 2.5, 1.25, PAL_GREY_STONE, PAL_DARK_DOOR)
	kit_front(Vector2(1656.4, -1472.6), Vector2(1640.8, -1472.9))
	kit_door(5.25, _g - 0.48, 7.75, 3.25, PAL_GREY_STONE, PAL_DARK_STEEL)


## Glaze the recessed public foyer and give the secondary doors on the cream wall a smaller hood.
func _powszechny_foyer() -> void:
	_ubox(PWS_FOYER.x, PWS_FOYER.y, PWS_RECESS - 0.05, 0.95, _g - 1.4, _g + 0.12,
			PAL_GREY_GRANITE, M_STONE, PAL_PALE_CONCRETE)
	kit_face(PWS_RECESS)
	var screen_start := PWS_FOYER.x + 0.35
	var screen_end := PWS_FOYER.y - 0.35
	kit_window_grid(screen_start, screen_end, 13, [_g + 3.35], 5.05, Win.PLAIN,
			PAL_ALUMINIUM, PAL_GLASS_NAVY, 0.89)
	for u: float in _spread(screen_start, screen_end, 13):
		if u >= 33.0 and u <= 47.0:
			kit_door(u, _g + 0.12, 2.68, 0.78, PAL_DARK_STEEL, PAL_GLASS_STEEL)
		else:
			kit_window(u, _g + 0.28, 2.52, Win.PLAIN, PAL_ALUMINIUM, PAL_GLASS_NAVY, 0.89)
	for h: float in [3.11, 4.32, 5.46, 6.6, 7.74, 8.55]:
		kit_ledge(PWS_FOYER.x, PWS_FOYER.y, _g + h, 0.085, PAL_DARK_STEEL.lightened(0.18), 0.145)
	kit_face(0.0)
	kit_door(9.5, _g - 0.2, 2.45, 1.03, PAL_DARK_STEEL, PAL_GLASS_STEEL)
	kit_window_grid(13.0, 25.9, 7, [_g + 1.15], 0.9, Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.49)
	for u: float in [4.45, 9.0, 13.5, 18.0, 22.5]:
		_wall(_w(u, 0.04), _w(u + 0.065, 0.04), _g + 3.2, _g + 9.04, _b, PAL_SANDSTONE.lightened(0.16))
	kit_window_grid(54.5, 61.0, 3, [_g + 1.4, _g + 4.8, _g + 8.0], 1.08,
			Win.PLAIN, PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.52)
	kit_ledge(5.0, 12.9, _g + 2.88, 0.3, PAL_DARK_STEEL, 1.45)


## Put pale mesh letters on the street's dark fascia, using the same font as other site signs.
func _powszechny_sign() -> void:
	_ubox(4.2, 53.2, -0.16, 0.22, _g + 9.04, _g + 11.27, PAL_DARK_STEEL)
	var word := "TEATR POWSZECHNY"
	var pixel_width := 0.41
	var pixel_height := 0.24
	var start := 28.7 - PixelFont.width(word) * pixel_width * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var u := start + x * pixel_width
		var y := _g + 11.02 - (row - PixelFont.BODY) * pixel_height
		_wall(_w(u, 0.26), _w(u + pixel_width, 0.26), y - pixel_height, y, _b, PAL_WHITE_STONE))


## Finish the four inward-facing walls of the light court down to its paved floor.
func _powszechny_court(court: PackedVector2Array) -> void:
	_prism(court, _g - 1.6, _g - 0.4, PAL_GREY_STONE, PAL_GREY_GRANITE, M_STONE, M_STONE)
	for i in court.size():
		var length := kit_front(court[i], court[(i + 1) % court.size()])
		var sills := [_g + 1.2, _g + 4.8, _g + 8.0]
		if i == 3:
			sills = [_g + 1.2, _g + 4.0]
			kit_window_grid(0.65, length - 0.65, 10, [_g + 6.3], 2.4, Win.PLAIN,
					PAL_ALUMINIUM, PAL_GLASS_NAVY, 0.94)
		kit_window_grid(0.8, length - 0.8, roundi(length / 1.92), sills, 1.05, Win.PLAIN,
				PAL_PALE_CONCRETE, PAL_GLASS_DARK, 0.5)
		kit_ledge(0.16, length - 0.16, _g + PWS_OFFICE_TOP - 0.13, 0.24, PAL_PALE_CONCRETE, 0.12)
		_wall(_w(0.0, 0.0), _w(length, 0.0), _g - 1.8, _g + PWS_OFFICE_TOP, _b, PAL_WHITE_STONE)


## Keep the roof open where the court cuts it and lift the auditorium, foyer and north annex.
func _powszechny_roofs(ring: PackedVector2Array, court: PackedVector2Array, annex: PackedVector2Array) -> void:
	var roof := _g + PWS_OFFICE_TOP
	_cap_holes(ring, [court], roof, PWS_ROOF)
	kit_ledge_ring(ring, roof - 0.13, 0.22, PAL_PALE_CONCRETE, 0.12)
	_prism(annex, roof - 0.22, _g + PWS_ANNEX_TOP, PAL_WHITE_STONE, PWS_ROOF, M_STONE, M_STONE)
	_ubox(4.5, 20.0, 10.5, 31.5, roof - 0.2, _g + 12.5, PAL_WHITE_STONE, M_STONE, PWS_ROOF.lightened(0.06))
	_ubox(6.3, 20.3, 34.5, 61.5, roof - 0.2, _g + 11.8, PAL_PALE_CONCRETE, M_STONE, PWS_ROOF)
	kit_ledge_ring(_urect(4.5, 20.0, 10.5, 31.5), _g + 12.37, 0.21, PAL_PALE_CONCRETE, 0.12)
	kit_ledge_ring(_urect(6.3, 20.3, 34.5, 61.5), _g + 11.68, 0.2, PAL_PALE_CONCRETE, 0.12)


## Raise the white fly tower over its lower stage block and give the blank head a shallow coping.
func _powszechny_tower() -> void:
	_ubox(20.1, 35.3, 23.8, 41.5, _g + PWS_OFFICE_TOP - 0.2, _g + PWS_STAGE_TOP,
			PAL_WHITE_STONE, M_STONE, PWS_ROOF)
	var tower := _urect(20.3, 35.0, 24.2, 34.4)
	_prism(tower, _g + PWS_STAGE_TOP - 0.18, _g + PWS_TOWER_TOP - 0.08,
			PAL_WHITE_STONE, PWS_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(tower, _g + PWS_TOWER_TOP - 0.25, 0.25, PAL_PALE_CONCRETE, 0.18)
	for v: float in [26.1, 28.3, 31.9]:
		_ubox(20.23, 20.35, v, v + 0.16, _g + PWS_STAGE_TOP, _g + PWS_TOWER_TOP - 0.31, PAL_PALE_CONCRETE)


## Group the larger vents and duct runs by roof so each machine sits on the roof it serves.
func _powszechny_plant() -> void:
	var roof := _g + PWS_OFFICE_TOP
	var duct := PAL_ALUMINIUM.darkened(0.12)
	var housing := PAL_PALE_CONCRETE.darkened(0.09)
	# Twin housings behind the auditorium and the three feeds running towards the tower.
	_ubox(4.7, 19.2, 31.9, 33.7, roof, roof + 1.75, housing, M_STONE, duct)
	_ubox(4.7, 15.6, 34.0, 35.1, roof, roof + 1.52, duct)
	for u: float in [22.3, 29.1, 36.4]:
		_ubox(u, u + 1.45, 14.5, 22.0, roof, roof + 0.86, duct)
		_ubox(u - 0.2, u + 1.65, 13.6, 16.9, roof, roof + 1.53, housing)
	_ubox(22.3, 37.85, 22.0, 23.5, roof, roof + 1.04, duct)
	_ubox(24.5, 34.1, 23.35, 24.38, roof, roof + 1.18, duct)
	# The return duct follows the east and south roof edges around the open court.
	_ubox(37.1, 38.35, 49.4, 68.8, roof, roof + 0.92, duct)
	_ubox(12.1, 38.1, 67.65, 69.15, roof, roof + 1.16, duct)
	_ubox(11.25, 12.6, 64.2, 69.0, roof, roof + 0.82, duct)
	_ubox(23.4, 24.8, 64.0, 68.4, roof, roof + 0.77, housing)
	for v: float in [11.3, 29.6, 38.7, 46.2, 55.4, 61.0]:
		_ubox(39.0, 40.3, v, v + 1.3, roof, roof + 0.58, housing)
	# Local exhausts above the north annex, stage roof and west foyer.
	_ubox(26.8, 34.6, 6.2, 7.5, _g + PWS_ANNEX_TOP, _g + PWS_ANNEX_TOP + 0.52, duct)
	_ubox(33.8, 35.4, 3.7, 7.3, _g + PWS_ANNEX_TOP, _g + PWS_ANNEX_TOP + 0.83, housing)
	for u: float in [22.8, 27.1, 32.4]:
		_ubox(u, u + 1.0, 36.5, 37.8, _g + PWS_STAGE_TOP, _g + PWS_STAGE_TOP + 0.7, housing)
	_ubox(25.2, 34.84, 34.25, 35.35, _g + PWS_STAGE_TOP, _g + PWS_STAGE_TOP + 1.78, duct)
	for at: Vector2 in [Vector2(11.0, 44.0), Vector2(15.5, 50.1), Vector2(10.5, 57.3)]:
		_lbox(at.x, at.y, 0.45, 0.56, _g + 11.8, _g + 12.22, PAL_ROOF_PALE)
	_ubox(16.8, 19.3, 55.6, 56.5, _g + 11.8, _g + 12.36, duct)
	_ubox(18.4, 19.3, 56.4, 60.0, _g + 11.8, _g + 12.43, duct)
	_ubox(27.8, 30.2, 25.4, 31.2, _g + PWS_TOWER_TOP - 0.08, _g + PWS_TOWER_TOP + 0.73, housing)


# --- Centrum Praha (docs/landmarks/specs/centrum_praha.md) --------------------------------------

## Sandstone tones, piers, zinc mansard, glazing and roof membrane measured from refs/centrum_praha/.
const CP_NAME := "Centrum Praha"
const CP_STONE := Color("#d4c8b0")       # main pale sandstone
const CP_STONE_HI := Color("#d9ceb7")    # lighter sandstone fins and relief plaques
const CP_SHADOW := Color("#bfb39c")      # recessed sandstone shadow panels and carved features
const CP_PIER := Color("#6d6a66")        # dark grey ground-floor stone piers
const CP_SHOP_BACK := Color("#3a4246")   # recessed dark backing behind ground-floor glazing
const CP_SHOP_GLASS := Color("#5d6f74")  # ground-floor shopfront glass (M_PAVILION at night)
const CP_GLASS := Color("#4a5a63")       # upper window storey and mansard glazing
const CP_ZINC := Color("#6e7378")        # sloped grey zinc mansard and ridge cap
const CP_ROOF := Color("#5f6266")        # flat dark roof membrane inside the mansard
const CP_H_GROUND := 4.5
const CP_H_FRIEZE := 6.0
const CP_H_FRAMES := 12.0
const CP_H_WINDOWS := 14.8
const CP_H_TOP := 17.5
const CP_BAY := 6.5


## Finds Centrum Praha's OSM outline by name and registers a 0.5 m outward zone so the map's plain
## prism is replaced by the detailed sandstone block.
func _find_centrum_praha() -> void:
	var raw := _landmark(CP_NAME)
	if raw.size() < 3:
		push_error("centrum_praha: landmark outline '%s' is missing from centrum.json" % CP_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("centrum_praha", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "centrum_praha":
		sites[-1]["raw"] = raw


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _cp_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Builds Centrum Praha: glazed ground floor between dark stone piers, carved-faces sandstone
## frieze, deep two-storey stone frames over vertical fin panels, recessed square-window storey,
## cornice ring, sloped zinc mansard with tilted pale-framed windows, flat roof and collision.
func _build_centrum_praha(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _simplify(raw, 0.5)
	if ring.size() < 3:
		ring = raw
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Stacked body tiers: dark ground backing, frieze backing, recessed sandstone shadow panel,
	# and upper window storey wall. No vertical overlap so no wall planes z-fight.
	_prism(ring, g - 0.5, g + CP_H_GROUND, CP_SHOP_BACK, none, M_STONE)
	_prism(ring, g + CP_H_GROUND, g + CP_H_FRIEZE, CP_SHADOW, none, M_STONE)
	_prism(ring, g + CP_H_FRIEZE, g + CP_H_FRAMES, CP_SHADOW.darkened(0.12), none, M_STONE)
	_prism(ring, g + CP_H_FRAMES, g + CP_H_WINDOWS, CP_STONE, none, M_STONE)
	# Continuous sandstone frieze band wrapping all four corners cleanly (slightly darker recessed
	# ground so the carved lighter-stone portrait plaques read crisply from the isometric camera).
	kit_ledge_ring(ring, g + CP_H_GROUND, CP_H_FRIEZE - CP_H_GROUND, CP_SHADOW, 0.14)
	# Corner piers aligned to the block's primary edges so ground and upper frames turn cleanly.
	_cp_corners(ring, g)
	# Per-face facade dressing: shop bays, carved face reliefs, deep bay frames, fins, and windows.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if a.distance_to(b) >= 4.0:
			_cp_dress_face(a, b, out, g)
	# Main stone cornice right under the zinc mansard (top flush at g + 14.8 m).
	kit_cornice_ring(ring, g + CP_H_WINDOWS - 0.30, CP_STONE, 0.30, 0.36)
	# Sloped grey zinc mansard leaning 1.2 m inward with tilted windows, plus flat roof & plant.
	var top_ring := _inset_ring(ring, 1.2)
	_cp_mansard(ring, top_ring, g)
	_cp_roof(ring, top_ring, g)
	_collide(raw)
	_mode = M_STONE


## Places ground-floor dark piers and upper sandstone corner piers aligned to `ring`'s first edge.
func _cp_corners(ring: PackedVector2Array, g: float) -> void:
	var ua := (ring[1] - ring[0]).normalized()
	var vb := Vector2(-ua.y, ua.x)
	var r := 0.52
	for p in ring:
		var sq := PackedVector2Array([
			p - ua * r - vb * r,
			p + ua * r - vb * r,
			p + ua * r + vb * r,
			p - ua * r + vb * r,
		])
		_prism(sq, g - 0.5, g + CP_H_GROUND - 0.03, CP_PIER, CP_PIER.darkened(0.08), M_STONE, M_STONE)
		_prism(sq, g + CP_H_FRIEZE + 0.03, g + CP_H_WINDOWS - 0.32, CP_STONE, CP_STONE.darkened(0.06), M_STONE, M_STONE)


## Dresses one straight face of Centrum Praha with ground shopfronts, carved portrait reliefs in
## the frieze, deep two-storey sandstone frames with vertical fins, and the square-window storey.
func _cp_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := _cp_front_edge(a, b, out)
	var margin := 0.65
	var usable := w - 2.0 * margin
	if usable < 3.0:
		return
	var bays := maxi(1, roundi(usable / CP_BAY))
	var step := usable / float(bays)
	var keep := _mode
	# Horizontal frame sill (6.0 m) and mid beam (11.75 m) spanning between corner piers.
	kit_ledge(margin - 0.08, w - margin + 0.08, g + CP_H_FRIEZE + 0.04, 0.34, CP_STONE, 0.36)
	kit_ledge(margin - 0.08, w - margin + 0.08, g + CP_H_FRAMES - 0.25, 0.36, CP_STONE, 0.36)
	# Intermediate bay piers: dark ground piers, deep framed pilasters, and upper window piers.
	for k in range(1, bays):
		var pu := margin + float(k) * step
		_kbox(pu - 0.45, pu + 0.45, -0.04, 0.26, g - 0.5, g + CP_H_GROUND - 0.03, CP_PIER)
		kit_pilaster(pu, g + CP_H_FRIEZE + 0.40, g + CP_H_FRAMES - 0.28, CP_STONE, 0.70, 0.40)
		_kbox(pu - 0.35, pu + 0.35, -0.04, 0.40, g + CP_H_FRAMES + 0.14, g + CP_H_WINDOWS - 0.34, CP_STONE)
	# Per-bay openings, carved face relief, recessed sandstone fins, and paired square windows.
	var shop_hw := clampf((step - 1.15) * 0.5, 1.2, 2.7)
	var bay_clear := step - 0.85
	var win_hw := clampf((bay_clear - 0.65) * 0.25, 0.55, 1.15)
	for k in bays:
		var u0 := margin + float(k) * step
		var u1 := u0 + step
		var bc := (u0 + u1) * 0.5
		# Ground floor: glazed shopfront via kit_shop_bay + M_PAVILION night-glowing glass pane.
		kit_shop_bay(bc, g, g + CP_H_GROUND - 0.35, shop_hw, CP_PIER.lightened(0.08), CP_SHOP_GLASS)
		_mode = M_PAVILION
		_wall(_w(bc - shop_hw + 0.05, 0.08), _w(bc + shop_hw - 0.05, 0.08), g + 0.05, g + CP_H_GROUND - 0.38, _b, CP_SHOP_GLASS)
		_mode = M_STONE
		# Sculpted frieze: one carved portrait relief plaque per bay.
		_cp_relief(bc, g + CP_H_GROUND, 0.14)
		# Framed storeys (6.38-11.72 m): central projecting rib + vertical sandstone fin strips.
		var fin_y0 := g + CP_H_FRIEZE + 0.40
		var fin_y1 := g + CP_H_FRAMES - 0.28
		_kbox(bc - 0.18, bc + 0.18, -0.02, 0.24, fin_y0, fin_y1, CP_STONE_HI)
		var inner_lo := u0 + 0.48
		var inner_hi := u1 - 0.48
		var half_w := (bc - 0.24) - inner_lo
		if half_w > 0.7:
			for side_start: float in [inner_lo, bc + 0.24]:
				for s in 3:
					var fu := side_start + half_w * (float(s) + 0.5) / 3.0
					_wall(_w(fu - 0.12, 0.06), _w(fu + 0.12, 0.06), fin_y0 + 0.04, fin_y1 - 0.04, _b, CP_STONE_HI)
		# Window storey (12.12-14.48 m): two square windows per bay in thin stone surrounds.
		kit_window_grid(u0 + 0.45, u1 - 0.45, 2, [g + CP_H_FRAMES + 0.28], 1.85, Win.PLAIN, CP_STONE, CP_GLASS, win_hw)
		_wall(_w(bc - 0.10, 0.08), _w(bc + 0.10, 0.08), g + CP_H_FRAMES + 0.20, g + CP_H_WINDOWS - 0.42, _b, CP_STONE)
	_mode = keep


## Places one carved Praga portrait relief in the frieze at `u`: a bold sandstone portrait plaque
## standing proud of the frieze band, with a projecting 3D nose ridge and high-contrast shaded eye
## sockets and mouth relief sized to read clearly from the isometric camera.
func _cp_relief(u: float, frieze_y0: float, face_v: float) -> void:
	var cy := frieze_y0 + 0.75
	_kbox(u - 0.80, u + 0.80, face_v - 0.02, face_v + 0.16, cy - 0.56, cy + 0.56, CP_STONE_HI)
	var v_plaque := face_v + 0.16
	# Projecting nose ridge box in shaded sandstone.
	_kbox(u - 0.10, u + 0.10, v_plaque - 0.02, v_plaque + 0.10, cy - 0.16, cy + 0.18, CP_SHADOW.darkened(0.08))
	# Two recessed-tone eye sockets and a mouth shadow bar standing 3 cm proud of the plaque.
	var eye_col := CP_SHADOW.darkened(0.28)
	var v_feat := v_plaque + 0.03
	for s: float in [-1.0, 1.0]:
		_wall(_w(u + s * 0.28 - 0.12, v_feat), _w(u + s * 0.28 + 0.12, v_feat), cy + 0.14, cy + 0.30, _b, eye_col)
	_wall(_w(u - 0.20, v_feat), _w(u + 0.20, v_feat), cy - 0.36, cy - 0.24, _b, eye_col)


## Builds the sloped grey zinc mansard from g + 14.8 m to g + 17.5 m (leaning 1.2 m in) and sets
## two large tilted pale-framed windows per bay parallel to each sloped face.
func _cp_mansard(ring: PackedVector2Array, top_ring: PackedVector2Array, g: float) -> void:
	var y0 := g + CP_H_WINDOWS
	var y1 := g + CP_H_TOP
	_mode = M_STONE
	_slope(ring, ring, y0, top_ring, y1, CP_ZINC)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var a0 := ring[i]
		var b0 := ring[j]
		var a1 := top_ring[i]
		var b1 := top_ring[j]
		var ln := a0.distance_to(b0)
		if ln < 4.0:
			continue
		var p0 := Vector3(a0.x, y0, a0.y)
		var p1 := Vector3(b0.x, y0, b0.y)
		var p3 := Vector3(a1.x, y1, a1.y)
		var out := _out(ring, a0, b0)
		var nrm := (p1 - p0).cross(p3 - p0).normalized()
		if Vector2(nrm.x, nrm.z).dot(out) < 0.0:
			nrm = -nrm
		var margin := 0.85
		var usable := ln - 2.0 * margin
		var bays := maxi(1, roundi(usable / CP_BAY))
		var step := usable / float(bays)
		var win_w := minf(step * 0.38, 2.35)
		for k in bays:
			var bay_lo := margin + float(k) * step
			for w_idx in 2:
				var cu := bay_lo + step * (0.27 if w_idx == 0 else 0.73)
				var t0 := clampf((cu - win_w * 0.5) / ln, 0.03, 0.97)
				var t1 := clampf((cu + win_w * 0.5) / ln, 0.03, 0.97)
				# Pale stone frame quad (5 cm proud) and tilted dark glass pane (10 cm proud).
				_cp_slope_quad(a0, b0, a1, b1, y0, y1, t0, t1, 0.08, 0.92, nrm, 0.05, CP_STONE_HI)
				var inset_t := 0.16 / ln
				_cp_slope_quad(a0, b0, a1, b1, y0, y1, t0 + inset_t, t1 - inset_t, 0.16, 0.84, nrm, 0.10, CP_GLASS)


## Emits one quad on the sloped mansard face parameterized by horizontal t0..t1 and slope s0..s1.
func _cp_slope_quad(a0: Vector2, b0: Vector2, a1: Vector2, b1: Vector2, y0: float, y1: float,
		t0: float, t1: float, s0: float, s1: float, nrm: Vector3, proud: float, col: Color) -> void:
	var pt := func(t: float, s: float) -> Vector3:
		var bot := a0.lerp(b0, t)
		var top := a1.lerp(b1, t)
		var p2 := bot.lerp(top, s)
		return Vector3(p2.x, lerpf(y0, y1, s), p2.y) + nrm * proud
	_quad(pt.call(t0, s0), pt.call(t1, s0), pt.call(t1, s1), pt.call(t0, s1), nrm, col)


## Builds Centrum Praha's flat dark membrane roof at 17.5 m, a 0.5 m zinc ridge cap closing cleanly
## on both faces, and two low 2 x 4 m rooftop plant boxes.
func _cp_roof(ring: PackedVector2Array, top_ring: PackedVector2Array, g: float) -> void:
	var roof_y := g + CP_H_TOP
	_mode = M_STONE
	_cap(top_ring, roof_y, CP_ROOF)
	# 0.5 m zinc ridge cap round the mansard crest, with inner faces closed down to the membrane.
	kit_ledge_ring(top_ring, roof_y, 0.5, CP_ZINC.lightened(0.06), 0.12)
	for i in top_ring.size():
		var a := top_ring[i]
		var b := top_ring[(i + 1) % top_ring.size()]
		_wall(b, a, roof_y, roof_y + 0.5, -_out(top_ring, a, b), CP_ZINC.darkened(0.1))
	# Two low 2 x 4 m rooftop plant boxes aligned to the block's main axes.
	_o = _centre(top_ring)
	_a = (ring[1] - ring[0]).normalized()
	_b = Vector2(-_a.y, _a.x)
	_lbox(-7.5, -4.0, 2.0, 1.0, roof_y, roof_y + 1.25, CP_ZINC.lightened(0.12), M_STONE, CP_ROOF.lightened(0.08))
	_lbox(6.5, 5.5, 2.0, 1.0, roof_y, roof_y + 1.15, CP_ZINC.lightened(0.12), M_STONE, CP_ROOF.lightened(0.08))


# --- Pasaż Handlowy Targowa 33A (docs/landmarks/specs/targowa33a.md) ----------------------------

## Point well inside the 7.6 m trade podium and colours from refs/targowa33a/ and the spec.
const TG_NAME := "Pasaż Handlowy \"Targowa 33A\""
const TG_PODIUM_AT := Vector2(1090.0, -1780.0)
const TG_PODIUM_H := 7.6
const TG_BLOCK_H := 24.1
const TG_RENDER := Color("#d9d4c8")       # pale render walls
const TG_PLINTH := Color("#4b4d50")       # dark grey plinth
const TG_FRAME := Color("#3e4246")        # dark shopfront frames
const TG_SIGN_BAND := Color("#ecebe6")    # white sign band fascia
const TG_ROOF := Color("#8a8c8e")         # flat grey roof membrane
const TG_PARAPET := Color("#b9b8b3")      # light grey parapet & coping
const TG_SHOP_GLASS := Color("#50636b")   # ground-floor shop glass (M_PAVILION at night)
const TG_UPPER_GLASS := Color("#4a5a63")  # upper ribbon windows
const TG_SKY_GLASS := Color("#6f8590")    # skylight strip glazing
const TG_VENT := Color("#a8aaac")         # rooftop vent boxes
const TG_H_PLINTH := 0.4
const TG_H_GROUND := 3.6
const TG_H_ROOF := 7.0
const TG_H_TOP := 7.6
## Generic Polish shop words already present in neon_signs.gd (no real brands).
const TG_WORDS := ["APTEKA", "KEBAB 24H", "KANTOR", "PIEKARNIA", "KWIATY", "SPOŻYWCZAK", "PIZZA", "BAR"]
const TG_WORD_COLS := [Color("#2fd168"), Color("#ff6a2a"), Color("#ffb81f"), Color("#ffd27a"),
		Color("#ff527a"), Color("#3fb4ff"), Color("#ff4a3a"), Color("#ff8a2b")]


## Finds Targowa 33A's 7.6 m commercial podium building (cross-checked with the landmark outline)
## and every 24.1 m residential block that stands on or overlaps its 0.5 m zone, passing those
## blocks as `keep` so the flats stay drawn while the podium is rebuilt inside the block.
func _find_targowa33a() -> void:
	var lm := _landmark(TG_NAME)
	var podium := PackedVector2Array()
	for bld: Dictionary in data.get("buildings", []):
		if absf(float(bld["h"]) - TG_PODIUM_H) > 0.3:
			continue
		var q := _pts(bld["p"])
		if q.size() >= 3 and Geometry2D.is_point_in_polygon(TG_PODIUM_AT, q):
			podium = q
			break
	if podium.size() < 3 and lm.size() >= 3:
		podium = lm
	if podium.size() < 3:
		push_error("targowa33a: 7.6 m trade podium outline holding %s (and landmark '%s') is missing from centrum.json" % [TG_PODIUM_AT, TG_NAME])
		return
	if lm.size() >= 3 and _centre(podium).distance_to(_centre(lm)) > 5.0:
		push_error("targowa33a: 7.6 m building centre %s disagrees with landmark '%s' centre %s" % [_centre(podium), TG_NAME, _centre(lm)])
	var zone := _largest(Geometry2D.offset_polygon(podium, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = podium
	var zbox := _box_of([zone])
	var keep_blocks: Array[PackedVector2Array] = []
	for bld: Dictionary in data.get("buildings", []):
		if absf(float(bld["h"]) - TG_BLOCK_H) > 0.3:
			continue
		var q := _pts(bld["p"])
		if q.size() < 3 or not zbox.intersects(_box_of([q])):
			continue
		if not Geometry2D.intersect_polygons(zone, q).is_empty():
			keep_blocks.append(q)
	_add_site("targowa33a", [zone], keep_blocks)
	if not sites.is_empty() and sites[-1]["key"] == "targowa33a":
		sites[-1]["podium"] = podium
		sites[-1]["keep_blocks"] = keep_blocks


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _tg_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Merges consecutive collinear edges of `poly` (within ~3 deg) without moving any real sawtooth
## corner, so long straight arms get clean continuous bay spacing.
func _tg_merge_collinear(poly: PackedVector2Array) -> PackedVector2Array:
	var cur := poly
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < 0.05 or d1.length() < 0.05:
				changed = true
				continue
			if d0.normalized().dot(d1.normalized()) > 0.9985:
				changed = true
				continue
			next.append(p)
		cur = next
	return cur if cur.size() >= 3 else poly


## Clips `podium` against every kept 24.1 m residential block so nothing is built inside them.
func _tg_clip_blocks(podium: PackedVector2Array, keep_blocks: Array) -> Array[PackedVector2Array]:
	var parts: Array[PackedVector2Array] = [podium]
	for kb: PackedVector2Array in keep_blocks:
		var next: Array[PackedVector2Array] = []
		for p in parts:
			for q: PackedVector2Array in Geometry2D.clip_polygons(p, kb):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and absf(_area(q)) > 2.0:
					next.append(q)
		parts = next
	return parts


## Returns true if edge a->b (with outward normal `out`) abuts or faces straight into a kept block.
func _tg_touches_keep(a: Vector2, b: Vector2, out: Vector2, keep_blocks: Array) -> bool:
	var mid := (a + b) * 0.5
	var probe := mid + out * 0.45
	for kb: PackedVector2Array in keep_blocks:
		if Geometry2D.is_point_in_polygon(probe, kb) or _dist_to_ring(mid, kb) < 0.35:
			return true
	return false


## Builds Pasaż Handlowy Targowa 33A: clipped two-storey podium body over dark plinth, exposed
## edges dressed with shop bays, glowing sign band with generic words, upper ribbon windows, inset
## roof parapet with coping, and the flat grey roof with two pitched skylight strips and vent boxes.
func _build_targowa33a(site: Dictionary) -> void:
	var podium: PackedVector2Array = site.get("podium", PackedVector2Array())
	if podium.size() < 3:
		return
	var keep_blocks: Array = site.get("keep_blocks", [])
	var clipped := _tg_clip_blocks(podium, keep_blocks)
	if clipped.is_empty():
		return
	var g := _ground_under(podium)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var roof_y := g + TG_H_ROOF
	var top_y := g + TG_H_TOP
	var word_idx := 0
	var inner_roofs: Array[PackedVector2Array] = []
	for raw_piece in clipped:
		var piece := _tg_merge_collinear(raw_piece)
		# Podium shell: dark plinth (0-0.4 m), pale render body (0.4-7.0 m), outer parapet (7.0-7.6 m).
		_prism(piece, g - 0.5, g + TG_H_PLINTH, TG_PLINTH, none, M_STONE)
		_prism(piece, g + TG_H_PLINTH, roof_y, TG_RENDER, none, M_STONE)
		_prism(piece, roof_y, top_y, TG_PARAPET, none, M_STONE)
		# Inset roof membrane (0.35 m inside outline so parapet never pokes into kept 24.1 m flats).
		var inners: Array[PackedVector2Array] = []
		for q: PackedVector2Array in Geometry2D.offset_polygon(piece, -0.35, Geometry2D.JOIN_MITER):
			if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and absf(_area(q)) > 2.0:
				inners.append(q)
				inner_roofs.append(q)
		if inners.is_empty():
			_cap(piece, roof_y, TG_ROOF)
		else:
			for iq in inners:
				_cap(iq, roof_y, TG_ROOF)
				for i in iq.size():
					var ia := iq[i]
					var ib := iq[(i + 1) % iq.size()]
					_wall(ib, ia, roof_y, top_y, -_out(iq, ia, ib), TG_PARAPET.darkened(0.08))
			_cap_holes(piece, inners, top_y, TG_PARAPET.lightened(0.05))
		# Dress every exposed edge longer than 3 m with shop bays, sign band, ribbon windows, coping.
		for i in piece.size():
			var a := piece[i]
			var b := piece[(i + 1) % piece.size()]
			var ln := a.distance_to(b)
			if ln <= 3.0:
				continue
			var out := _out(piece, a, b)
			if _tg_touches_keep(a, b, out, keep_blocks):
				continue
			word_idx = _tg_dress_edge(a, b, out, g, word_idx)
		_collide(raw_piece)
	# Rooftop skylights and vents clipped strictly inside the inner roof polygons.
	if not inner_roofs.is_empty():
		_tg_roof_features(inner_roofs, roof_y)
	_mode = M_STONE


## Dresses one exposed edge (> 3 m) of Targowa 33A with ground-floor shop bays, white sign band
## and generic glowing shop words, upper ribbon windows, and parapet coping trim.
func _tg_dress_edge(a: Vector2, b: Vector2, out: Vector2, g: float, word_idx: int) -> int:
	var w := _tg_front_edge(a, b, out)
	var m := 0.35
	var usable := w - 2.0 * m
	if usable < 2.2:
		return word_idx
	var keep := _mode
	# White sign band (3.0-3.6 m) and light grey parapet trim (7.42-7.62 m) via kit_ledge.
	kit_ledge(m * 0.5, w - m * 0.5, g + 3.0, 0.60, TG_SIGN_BAND, 0.12)
	kit_ledge(m * 0.5, w - m * 0.5, g + TG_H_TOP - 0.16, 0.18, TG_PARAPET.lightened(0.06), 0.08)
	# Ground-floor shop bays every 4-5 m with glowing M_PAVILION glass and periodic shop signs.
	var shops := maxi(1, roundi(usable / 4.5))
	var step := usable / float(shops)
	var shop_hw := clampf((step - 0.65) * 0.5, 0.85, 2.0)
	for k in shops:
		var cu := m + (float(k) + 0.5) * step
		kit_shop_bay(cu, g + TG_H_PLINTH, g + 2.80, shop_hw, TG_FRAME, TG_SHOP_GLASS)
		_mode = M_PAVILION
		_wall(_w(cu - shop_hw + 0.04, 0.08), _w(cu + shop_hw - 0.04, 0.08), g + TG_H_PLINTH + 0.04, g + 2.76, _b, TG_SHOP_GLASS)
		_mode = M_STONE
		if k % 2 == 0 and step >= 3.2:
			var word: String = TG_WORDS[word_idx % TG_WORDS.size()]
			var col: Color = TG_WORD_COLS[word_idx % TG_WORD_COLS.size()]
			var sw := minf(step * 0.72, 3.0)
			# Coloured daytime fascia nameplate on the white sign band behind the night-lit neon word.
			_mode = M_STONE
			_wall(_w(cu - sw * 0.5, 0.15), _w(cu + sw * 0.5, 0.15), g + 3.09, g + 3.51, _b, col.darkened(0.28))
			_usign(word, cu, 0.19, g + 3.08, _b, sw, 0.46, col)
			word_idx += 1
	# Upper floor (3.6-7.0 m): continuous sill ledge and ribbon windows via kit_window_grid.
	kit_ledge(m, w - m, g + 4.48, 0.14, TG_PARAPET, 0.08)
	var upper_n := maxi(1, roundi(usable / 3.2))
	var upper_step := usable / float(upper_n)
	var win_hw := clampf((upper_step - 0.42) * 0.5, 0.65, 1.35)
	kit_window_grid(m, w - m, upper_n, [g + 4.65], 1.55, Win.PLAIN, TG_PARAPET, TG_UPPER_GLASS, win_hw)
	_mode = keep
	return word_idx


## Returns true if all corners and the centre of `poly` lie inside one of `roof_polys`.
func _tg_inside_roof(poly: PackedVector2Array, roof_polys: Array[PackedVector2Array]) -> bool:
	var c := _centre(poly)
	for rp in roof_polys:
		if not Geometry2D.is_point_in_polygon(c, rp):
			continue
		var ok := true
		for p in poly:
			if not Geometry2D.is_point_in_polygon(p, rp):
				ok = false
				break
		if ok:
			return true
	return false


## Populates Targowa 33A's flat grey roof (7.0 m) with two bold pitched skylight strips along its
## two longest arms, three pale-walled square rooftop shafts, and eight low vent boxes (matching
## the 3D Tiles top view).
func _tg_roof_features(roof_polys: Array[PackedVector2Array], roof_y: float) -> void:
	# Align local frame to the podium's NE (u) and SE (v) building axes.
	_o = Vector2(1089.3, -1778.8)
	_a = Vector2(0.6632, -0.7485).normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	# Two bold glazed skylight strips (3.2 m wide) along the NW arm (along u) and SE arm (along v).
	_tg_skylight_strip(-17.0, 13.0, -20.0, true, 6, roof_polys, roof_y)
	_tg_skylight_strip(7.0, 33.0, -2.0, false, 5, roof_polys, roof_y)
	# Three pale-walled square stairwell/lightwell shafts visible between the skylights in 3D Tiles.
	var shafts := [[7.5, -10.5], [9.5, 5.5], [4.5, 19.0]]
	for sh: Array in shafts:
		var su := float(sh[0])
		var sv := float(sh[1])
		var outer := _rect(su, sv, 1.8, 1.8)
		if _tg_inside_roof(outer, roof_polys):
			_prism(outer, roof_y, roof_y + 1.25, TG_SIGN_BAND.darkened(0.08), TG_PARAPET.lightened(0.06), M_STONE, M_STONE)
			var cap_in := _rect(su, sv, 1.25, 1.25)
			_cap(cap_in, roof_y + 1.29, TG_FRAME)
	# Eight rooftop vent boxes (1.0 x 1.5 m, 0.8 m tall) in pale grey with darker tops for contrast.
	var vents := [
		[12.0, 26.0, 0.75, 0.55, 0.85],
		[12.0, -26.0, 0.75, 0.55, 0.85],
		[14.0, -14.0, 0.55, 0.75, 0.85],
		[-18.0, -26.0, 0.75, 0.55, 0.85],
		[-16.0, 26.0, 0.55, 0.75, 0.85],
		[-8.0, -28.0, 0.75, 0.55, 0.85],
		[11.0, 15.0, 0.55, 0.75, 0.85],
		[-11.0, 16.0, 0.75, 0.55, 0.85],
	]
	for v: Array in vents:
		var poly := _rect(float(v[0]), float(v[1]), float(v[2]), float(v[3]))
		if _tg_inside_roof(poly, roof_polys):
			_prism(poly, roof_y, roof_y + float(v[4]), TG_PARAPET.lightened(0.08), TG_PLINTH.lightened(0.14), M_STONE, M_STONE)


## Builds one segmented pitched-glass skylight strip (3.2 m wide) on the podium roof, emitting only
## segments whose footprint lies completely inside `roof_polys`.
func _tg_skylight_strip(s0: float, s1: float, fixed: float, along_u: bool, segs: int,
		roof_polys: Array[PackedVector2Array], roof_y: float) -> void:
	var step := (s1 - s0) / float(segs)
	var hw := 1.6
	for k in segs:
		var mid := s0 + (float(k) + 0.5) * step
		var hl := step * 0.46
		var cu := mid if along_u else fixed
		var cv := fixed if along_u else mid
		var hu := hl if along_u else hw
		var hv := hw if along_u else hl
		var base := _rect(cu, cv, hu, hv)
		if not _tg_inside_roof(base, roof_polys):
			continue
		_prism(base, roof_y, roof_y + 0.35, TG_PARAPET.lightened(0.05), Color(0, 0, 0, 0), M_STONE)
		_pyramid(base, roof_y + 0.35, roof_y + 1.55, TG_SKY_GLASS)


# --- Praga by Okrzei and Targowa (docs/landmarks/specs/praga_okrzei_row.md) ---------------------

## Rainbow Center (Okrzei / Jagiellońska corner): seven-storey office block wrapped in horizontal
## colour bands from top down (red, orange, yellow, green, blue, blue) with continuous ribbon
## windows, a glazed ground floor, a set-back white top storey and plain cream rear faces.
## Colours from docs/landmarks/specs/praga_okrzei_row.md and refs/rainbow_center/.
const RC_NAME := "Rainbow Center"
const RC_BANDS: Array[Color] = [
	Color("#2d4f9e"),  # 1st floor: blue
	Color("#2d4f9e"),  # 2nd floor: blue
	Color("#3f9a4e"),  # 3rd floor: green
	Color("#f0c93a"),  # 4th floor: yellow
	Color("#e8862e"),  # 5th floor: orange
	Color("#d23c32"),  # 6th floor: red
]
const RC_RIBBON := Color("#3a4a58")        # continuous ribbon window glass
const RC_GROUND_GLASS := Color("#8fa0a8")  # glazed ground floor (M_PAVILION at night)
const RC_BASE := Color("#6b6d70")          # grey stone base plinth and ground piers
const RC_TOP := Color("#eeeeea")           # set-back white top storey
const RC_CREAM := Color("#e6cf92")         # plain cream side and rear faces
const RC_ROOF := Color("#8a8d90")          # flat grey roof membrane
const RC_H_GROUND := 4.5
const RC_H_BANDS := 24.0
const RC_H_TOP := 27.0

## Kamienica pod Sowami (Okrzei / Jagiellońska corner): five-storey white Art Nouveau corner
## tenement with rich window surrounds, iron balconies, a rounded corner bay rising to a small
## grey dome, a strong cornice, grey mansard with dormers and ground-floor café awnings.
const SOW_NAME := "Kamienica pod Sowami"
const SOW_WALL := Color("#ecebe6")         # white Art Nouveau plaster
const SOW_TRIM := Color("#dfd9cc")         # warm pale stone surrounds, cornice and ledges
const SOW_PLINTH := Color("#8e8a82")       # grey granite plinth
const SOW_MANSARD := Color("#6e7378")      # grey sheet-metal mansard and corner dome
const SOW_GLASS := Color("#323a40")        # upper tenement window glass
const SOW_SHOP_GLOW := Color("#c9b998")    # warm ground-floor café glazing (M_PAVILION)
const SOW_AWNING := Color("#555a5e")       # plain dark grey café awnings (no logos)
const SOW_H_GROUND := 4.5
const SOW_H_CORNICE := 19.5
const SOW_H_ATTIC := 20.5
const SOW_H_MANSARD := 24.0
const SOW_H_DOME := 26.8

## Manufaktura Praska (Stefana Okrzei): new seven-storey residential U-block with a dark grey
## structural frame grid, deep balconies with warm terracotta recesses and glass balustrades,
## dark grey glazed shopfronts at street level and a two-storey steep dark charcoal mansard roof
## matching the 3D Tiles and Street View views (the white neoclassical wing stands outside this
## OSM outline).
const MFP_NAME := "Manufaktura Praska"
const MFP_FRAME := Color("#3b3f44")        # dark grey structural frame grid and shop base
const MFP_TERRACOTTA := Color("#c98a64")   # warm terracotta recessed balcony walls
const MFP_COURT := Color("#e2e0da")        # pale plaster on courtyard and SW end walls
const MFP_GLASS := Color("#3a4a58")        # apartment window and balcony door glazing
const MFP_GLASS_RAIL := Color("#8fa9b6")   # balcony glass balustrades
const MFP_SHOP_GLOW := Color("#9fb2ba")    # ground-floor shopfront glass (M_PAVILION)
const MFP_MANSARD := Color("#43484e")      # dark charcoal zinc mansard roof
const MFP_ROOF := Color("#8a8d90")         # flat grey ridge cap membrane
const MFP_GREEN := Color("#6f8454")        # planted recessed roof terrace patches
const MFP_H_GROUND := 4.0
const MFP_H_FRAME := 16.8
const MFP_H_TOP := 24.0

## Na Okrzei (Stefana Okrzei / Kłopotowskiego): new six-to-seven-storey red-brick apartment block
## over a two-storey grey stone base, with rows of projecting glass-railed balconies, a dark grey
## set-back top storey and a flat roof with plant boxes (Street View is authority: 3D Tiles predates
## the building).
const NOK_NAME := "Na Okrzei"
const NOK_BRICK := Color("#9b4a35")        # red brick upper residential storeys
const NOK_BASE := Color("#7d7b77")         # two-storey grey stone base
const NOK_DARK := Color("#3b3f44")         # dark set-back top storey, bands and balcony edges
const NOK_GLASS := Color("#364552")        # apartment glazing
const NOK_GLASS_RAIL := Color("#8fa9b6")   # projecting balcony glass balustrades
const NOK_SHOP_GLOW := Color("#b5b8b4")    # ground-floor glazed base (M_PAVILION)
const NOK_ROOF := Color("#8a8d90")         # flat grey roof membrane
const NOK_H_BASE := 7.0
const NOK_H_BRICK := 20.0
const NOK_H_TOP := 23.0


## Shared finder for the four Okrzei/Targowa sites: fetches the named OSM outline, logs an error
## and skips if missing, registers a 0.5 m outward replacement zone covering the map's plain prism,
## and prints the primary street fronts once.
func _pr4_find(key: String, osm_name: String) -> void:
	var raw := _landmark(osm_name)
	if raw.size() < 3:
		push_error("%s: landmark outline '%s' is missing from centrum.json" % [key, osm_name])
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site(key, [zone])
	if not sites.is_empty() and sites[-1]["key"] == key:
		sites[-1]["raw"] = raw
		_pr4_log_fronts(key, raw)


## Prints the longest edges and outward directions derived from a site's outline once during find.
func _pr4_log_fronts(key: String, raw: PackedVector2Array) -> void:
	var ring := _pr4_clean_ring(raw, 0.9, 0.992)
	var summary: Array[String] = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln >= 10.0:
			var o := _out(ring, a, b)
			summary.append("%.1fm@(%.2f,%.2f)" % [ln, o.x, o.y])
	print("praga_okrzei_row: %s (%d pts -> %d clean) fronts: %s" % [key, raw.size(), ring.size(), ", ".join(summary)])


## Cleans an outline by removing tiny jitter edges (< min_edge) and near-collinear nodes
## (dot > col_dot), returning counter-clockwise winding.
func _pr4_clean_ring(raw: PackedVector2Array, min_edge: float, col_dot: float) -> PackedVector2Array:
	var cur := PackedVector2Array(raw)
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < min_edge:
				changed = true
				continue
			if d1.length() > 0.001 and d0.normalized().dot(d1.normalized()) > col_dot:
				changed = true
				continue
			next.append(p)
		cur = next
	if Geometry2D.is_polygon_clockwise(cur):
		cur.reverse()
	return cur if cur.size() >= 3 else raw


## Returns the unit edge direction of `ring` best aligned with `pref`, oriented along `pref`.
func _pr4_axis(ring: PackedVector2Array, pref: Vector2) -> Vector2:
	var best := pref.normalized()
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		var ln := e.length()
		if ln > longest and absf(e.normalized().dot(pref.normalized())) > 0.7:
			longest = ln
			best = e.normalized()
	if best.dot(pref) < 0.0:
		best = -best
	return best


# --- 1. Rainbow Center --------------------------------------------------------------------------

## Finds Rainbow Center's OSM outline and registers the `rainbow_center` site.
func _find_rainbow_center() -> void:
	_pr4_find("rainbow_center", RC_NAME)


## Returns true if an outward normal faces the plain cream SW rear courtyard (away from Jagiellońska,
## Okrzei and Kłopotowskiego).
func _rc_is_rear(out: Vector2) -> bool:
	return out.dot(Vector2(-0.80, 0.60).normalized()) > 0.78


## Builds Rainbow Center: glazed ground floor with dark grey base, six colour-banded storeys
## (blue, blue, green, yellow, orange, red from bottom to top) wrapping all street faces and the
## curved Okrzei corner with continuous ribbon windows, plain cream SW rear with punched windows,
## set-back white top storey with flat grey roof, rear penthouse spine and plant boxes, and collision.
func _build_rainbow_center(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	# Keep the curved SE Okrzei corner (col_dot 0.9985 preserves its arc segments) while dropping jitter.
	var ring := _pr4_clean_ring(raw, 0.9, 0.9985)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var band_h := (RC_H_BANDS - RC_H_GROUND) / float(RC_BANDS.size())
	# Draw the perimeter edge-by-edge so street edges carry the six rainbow colour bands cleanly
	# without coplanar overlap while the SW rear stays plain cream (with the 8 m SE corner return
	# wrapped in rainbow bands as seen in 3D Tiles h045).
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 0.1:
			continue
		var out := _out(ring, a, b)
		if _rc_is_rear(out) and ln > 12.0:
			_rc_dress_rear(a, b, out, g, band_h)
		else:
			_rc_dress_face(a, b, out, g, band_h)
	# Main roof deck at 24.0 m and thin perimeter red parapet rim.
	_mode = M_STONE
	_cap(ring, g + RC_H_BANDS, RC_ROOF)
	kit_ledge_ring(ring, g + RC_H_BANDS - 0.18, 0.36, RC_BANDS[-1].darkened(0.08), 0.12)
	# Set-back white top storey (24.0 - 27.0 m), rear white penthouse spine and grey plant boxes.
	_rc_top_block(ring, g)
	_collide(raw)
	_mode = M_STONE


## Builds one rainbow-banded street face (NE, curved SE or NW): grey stone base and glazed ground
## floor (M_PAVILION night glow), six stacked colour bands separated by crisp kit_ledge dividers,
## and continuous ribbon windows (kit_panes) in every band.
func _rc_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, band_h: float) -> void:
	var w := kit_front_out(a, b, out)
	var keep := _mode
	_mode = M_STONE
	# Ground floor backing: dark stone plinth + glazed ground storey.
	_wall(_w(0.0, 0.0), _w(w, 0.0), g - 0.5, g + 0.55, _b, RC_BASE)
	_wall(_w(0.0, 0.0), _w(w, 0.0), g + 0.55, g + RC_H_GROUND, _b, RC_BASE.darkened(0.28))
	# Stacked rainbow band wall strips (4.5 - 24.0 m) — strictly non-overlapping heights.
	for fl in RC_BANDS.size():
		var y0 := g + RC_H_GROUND + float(fl) * band_h
		var y1 := y0 + band_h
		_wall(_w(0.0, 0.0), _w(w, 0.0), y0, y1, _b, RC_BANDS[fl])
	if w >= 2.2:
		# Glazed ground-floor bays with soft night glow (M_PAVILION).
		var bays := maxi(1, roundi((w - 0.6) / 3.8))
		var step := (w - 0.6) / float(bays)
		var shop_hw := clampf((step - 0.45) * 0.5, 0.75, 1.75)
		for k in bays:
			var cu := 0.3 + (float(k) + 0.5) * step
			kit_shop_bay(cu, g + 0.55, g + RC_H_GROUND - 0.35, shop_hw, RC_BASE.lightened(0.08), RC_RIBBON)
			_mode = M_PAVILION
			_wall(_w(cu - shop_hw + 0.06, 0.08), _w(cu + shop_hw - 0.06, 0.08),
					g + 0.62, g + RC_H_GROUND - 0.42, _b, RC_GROUND_GLASS)
			_mode = M_STONE
		# Continuous ribbon windows across every band + thin band-edge sill ledges on long faces.
		var margin := 0.35 if w >= 8.0 else 0.12
		var span := w - 2.0 * margin
		var n_panes := maxi(1, roundi(span / 2.6))
		var cols := _spread(margin, w - margin, n_panes)
		var pane_w := maxf(span / float(n_panes) - 0.10, 0.6)
		var win_rows: Array[float] = []
		for fl in RC_BANDS.size():
			var fy := g + RC_H_GROUND + float(fl) * band_h
			if w >= 6.0:
				kit_ledge(0.05, w - 0.05, fy, 0.14, RC_BANDS[fl].lightened(0.12), 0.08)
			win_rows.append(fy + 1.48)
		kit_panes(cols, win_rows, pane_w, 1.48, RC_RIBBON, 0.06)
	_mode = keep


## Builds Rainbow Center's SW rear face: the ~8.5 m nearest the Okrzei SE corner wraps the rainbow
## bands (as seen in 3D Tiles h045), while the main rear stretch is plain cream (#e6cf92) with
## punched windows.
func _rc_dress_rear(a: Vector2, b: Vector2, out: Vector2, g: float, band_h: float) -> void:
	var w := kit_front_out(a, b, out)
	var keep := _mode
	_mode = M_STONE
	# Determine which end (u = 0 or u = w) is closer to the SE Okrzei corner (higher z = south).
	var p0 := _w(0.0, 0.0)
	var p1 := _w(w, 0.0)
	var wrap := minf(8.5, w * 0.25)
	var rb_u0 := 0.0 if p0.y > p1.y else w - wrap
	var rb_u1 := wrap if p0.y > p1.y else w
	var cr_u0 := wrap if p0.y > p1.y else 0.0
	var cr_u1 := w if p0.y > p1.y else w - wrap
	# Rainbow corner return strip.
	_wall(_w(rb_u0, 0.0), _w(rb_u1, 0.0), g - 0.5, g + RC_H_GROUND, _b, RC_CREAM.darkened(0.08))
	var rb_cols := _spread(rb_u0 + 0.4, rb_u1 - 0.4, 3)
	var rb_rows: Array[float] = []
	for fl in RC_BANDS.size():
		var y0 := g + RC_H_GROUND + float(fl) * band_h
		_wall(_w(rb_u0, 0.0), _w(rb_u1, 0.0), y0, y0 + band_h, _b, RC_BANDS[fl])
		rb_rows.append(y0 + 1.48)
	kit_panes(rb_cols, rb_rows, (wrap - 0.9) / 3.0 - 0.12, 1.48, RC_RIBBON, 0.06)
	# Plain cream rear wall with punched windows.
	_wall(_w(cr_u0, 0.0), _w(cr_u1, 0.0), g - 0.5, g + RC_H_BANDS, _b, RC_CREAM)
	var cr_len := cr_u1 - cr_u0
	var cols := _spread(cr_u0 + 2.5, cr_u1 - 2.5, maxi(4, roundi((cr_len - 5.0) / 5.2)))
	var rows: Array[float] = [g + 1.4]
	for fl in RC_BANDS.size():
		rows.append(g + RC_H_GROUND + float(fl) * band_h + 1.25)
	kit_panes(cols, rows, 1.45, 1.75, RC_RIBBON, 0.06)
	_mode = keep


## Builds Rainbow Center's set-back white top storey (24.0 - 27.0 m, inset 1.8 m), flat grey roof,
## narrow top-storey windows, raised white rear penthouse spine and rooftop HVAC plant boxes.
func _rc_top_block(ring: PackedVector2Array, g: float) -> void:
	var top_ring := _largest(Geometry2D.offset_polygon(ring, -1.8, Geometry2D.JOIN_MITER))
	if top_ring.size() < 3:
		return
	var y0 := g + RC_H_BANDS
	var y1 := g + RC_H_TOP
	_mode = M_STONE
	_prism(top_ring, y0, y1, RC_TOP, RC_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(top_ring, y1 - 0.22, 0.42, RC_TOP.darkened(0.06), 0.14)
	for i in top_ring.size():
		var a := top_ring[i]
		var b := top_ring[(i + 1) % top_ring.size()]
		var ln := a.distance_to(b)
		if ln < 4.0:
			continue
		var out := _out(top_ring, a, b)
		var w := kit_front_out(a, b, out)
		var cols := _spread(1.0, w - 1.0, maxi(2, roundi((w - 2.0) / 2.8)))
		kit_panes(cols, [y0 + 1.05], 1.15, 1.25, RC_RIBBON, 0.06)
	# Rear raised white mechanical penthouse spine hugging the SW roof edge (measured from top_ring)
	# and three grey HVAC plant boxes beside it (matching 3D Tiles top & h180).
	var ne_axis := _pr4_axis(ring, Vector2(0.60, 0.80))  # NW -> SE along Jagiellońska
	var sw_dir := Vector2(-ne_axis.y, ne_axis.x)
	if sw_dir.dot(Vector2(-0.80, 0.60)) < 0.0:
		sw_dir = -sw_dir
	_o = _centre(top_ring)
	_a = ne_axis
	_b = sw_dir
	var t_lo := Vector2(INF, INF)
	var t_hi := Vector2(-INF, -INF)
	for p in top_ring:
		var l := _local(p)
		t_lo = t_lo.min(l)
		t_hi = t_hi.max(l)
	# Stepped white rear penthouse spine (27.0 - 29.2 m) along the SW edge of top_ring.
	var p_u0 := t_lo.x + 1.2
	var p_u1 := t_hi.x - 10.0
	var p_v0 := t_hi.y - 5.4
	var p_v1 := t_hi.y - 0.6
	if p_u1 > p_u0 + 8.0 and p_v1 > p_v0 + 2.0:
		var pent := _urect(p_u0, p_u1, p_v0, p_v1)
		_prism(pent, y1, y1 + 2.1, RC_TOP, RC_ROOF.lightened(0.06), M_STONE, M_STONE)
		kit_ledge_ring(pent, y1 + 1.88, 0.24, RC_TOP.darkened(0.08), 0.10)
		# Projecting mid-spine stair/lift housing box visible in 3D Tiles top.
		var mid_u := (p_u0 + p_u1) * 0.5 + 2.0
		var bump := _urect(mid_u - 3.2, mid_u + 3.2, p_v0 - 2.6, p_v0 + 0.2)
		_prism(bump, y1, y1 + 1.95, RC_TOP, RC_ROOF.lightened(0.04), M_STONE, M_STONE)
	# Three grey HVAC plant boxes sitting on the roof clear of the penthouse spine.
	for box_spec: Array in [
		[p_u0 + 4.5, p_v0 - 2.6, 2.2, 1.3, 1.35],
		[p_u0 + 10.5, p_v0 - 2.4, 1.9, 1.1, 1.15],
		[p_u1 + 2.8, p_v0 + 1.8, 2.1, 1.2, 1.25],
	]:
		var bp := _rect(float(box_spec[0]), float(box_spec[1]), float(box_spec[2]), float(box_spec[3]))
		var inside := true
		for p in bp:
			if not Geometry2D.is_point_in_polygon(p, top_ring):
				inside = false
				break
		if inside:
			_prism(bp, y1, y1 + float(box_spec[4]), RC_ROOF.lightened(0.10), RC_ROOF.darkened(0.08), M_STONE, M_STONE)


# --- 2. Kamienica pod Sowami --------------------------------------------------------------------

## Finds Kamienica pod Sowami's OSM outline and registers the `pod_sowami` site.
func _find_pod_sowami() -> void:
	_pr4_find("pod_sowami", SOW_NAME)


## Builds Kamienica pod Sowami: five-storey white Art Nouveau corner tenement on Okrzei and
## Jagiellońska with glazed ground-floor cafés and plain awnings, rich upper window surrounds,
## iron balconies, strong cornice and attic frieze, rounded corner bay rising to a stepped grey
## dome (~26.8 m), grey mansard roof with dormers over the street wings, and full outline collision.
func _build_pod_sowami(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _pr4_clean_ring(raw, 1.6, 0.990)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Main five-storey white Art Nouveau body (0 - 19.5 m) and low attic parapet (19.5 - 20.5 m).
	_prism(ring, g - 0.5, g + SOW_H_GROUND, SOW_WALL.darkened(0.03), none, M_STONE)
	_prism(ring, g + SOW_H_GROUND, g + SOW_H_CORNICE, SOW_WALL, none, M_STONE)
	_prism(ring, g + SOW_H_CORNICE, g + SOW_H_ATTIC, SOW_WALL.darkened(0.02), SOW_MANSARD.darkened(0.18), M_STONE, M_STONE)
	# Plinth, ground-floor string course and attic coping (moderate proudness avoids concave mitre overlap).
	kit_ledge_ring(ring, g - 0.4, 1.05, SOW_PLINTH, 0.10)
	kit_ledge_ring(ring, g + SOW_H_GROUND - 0.16, 0.32, SOW_TRIM, 0.16)
	kit_ledge_ring(ring, g + SOW_H_ATTIC - 0.20, 0.22, SOW_TRIM, 0.16)
	# Identify the two street fronts: NW along Okrzei and NE along Jagiellońska, and their shared corner.
	var okrzei_i := _edge_facing(ring, Vector2(-0.59, -0.81).normalized(), 20.0)
	var jag_i := _edge_facing(ring, Vector2(0.82, -0.58).normalized(), 15.0)
	var corner := Vector2.ZERO
	var has_corner := false
	if okrzei_i >= 0 and jag_i >= 0:
		var oa := ring[okrzei_i]
		var ob := ring[(okrzei_i + 1) % ring.size()]
		var ja := ring[jag_i]
		var jb := ring[(jag_i + 1) % ring.size()]
		for p: Vector2 in [oa, ob]:
			if p.distance_to(ja) < 1.5 or p.distance_to(jb) < 1.5:
				corner = p
				has_corner = true
				break
	# Dress every face: street fronts get Art Nouveau surrounds, strong cornice, iron balconies & awnings.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 3.0:
			continue
		var out := _out(ring, a, b)
		if i == okrzei_i:
			_ps_dress_face(a, b, out, g, "okrzei", corner, has_corner)
		elif i == jag_i:
			_ps_dress_face(a, b, out, g, "jagiellonska", corner, has_corner)
		else:
			_ps_dress_face(a, b, out, g, "rear", corner, false)
	# Rounded corner bay rising from a corbel bowl at 3.8 m to a stepped grey metal dome (~26.8 m).
	if has_corner:
		var ok_out := _out(ring, ring[okrzei_i], ring[(okrzei_i + 1) % ring.size()])
		var jg_out := _out(ring, ring[jag_i], ring[(jag_i + 1) % ring.size()])
		_ps_corner_bay(corner, (ok_out + jg_out).normalized(), g)
	# Grey sheet-metal mansard roof (20.5 - 24.0 m) with dormers over both street wings.
	_ps_mansard(ring, okrzei_i, jag_i, g)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Kamienica pod Sowami: street fronts get glazed cafés with plain awnings,
## rich Art Nouveau window surrounds (pedimented/framed/sill), strong main cornice, iron balconies
## and attic windows; rear/courtyard walls get efficient kit_panes rows.
func _ps_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String,
		corner: Vector2, has_corner: bool) -> void:
	var w := kit_front_out(a, b, out)
	var sills := [g + 5.35, g + 8.95, g + 12.55, g + 16.05]
	var keep := _mode
	if kind == "rear":
		var bays := maxi(1, roundi((w - 1.6) / 3.6))
		var cols := _spread(1.1 if w >= 4.0 else w * 0.5, w - 1.1 if w >= 4.0 else w * 0.5, bays)
		kit_ledge(0.2, w - 0.2, g + SOW_H_CORNICE - 0.34, 0.34, SOW_TRIM, 0.24)
		kit_panes(cols, [g + 1.35, sills[0], sills[1], sills[2], sills[3]], 1.15, 2.05, SOW_GLASS, 0.06)
		_mode = keep
		return
	# Leave clear room at the rounded corner bay end (~3.2 m) so nothing collides with the turret.
	var u0 := 1.2
	var u1 := w - 1.2
	if has_corner:
		if _w(0.0, 0.0).distance_to(corner) < 2.0:
			u0 = 3.2
		elif _w(w, 0.0).distance_to(corner) < 2.0:
			u1 = w - 3.2
	var usable := u1 - u0
	if usable < 4.0:
		_mode = keep
		return
	# Strong projecting main cornice along the street front, stopping clear of the corner turret.
	var c0 := u0 - 0.8 if u0 > 2.0 else 0.55
	var c1 := u1 + 0.8 if u1 < w - 2.0 else w - 0.55
	kit_cornice(c0, c1, g + SOW_H_CORNICE - 0.48, SOW_TRIM, 0.48, 0.62)
	var bays := 8 if kind == "okrzei" else 5
	var centres := _spread(u0, u1, bays)
	var step := usable / float(bays)
	var mid_bay := bays / 2
	# Ground floor: arched entrance portal in the centre bay, glazed cafés with plain awnings flanking.
	for k in bays:
		var cu: float = centres[k]
		if k == mid_bay:
			kit_door(cu, g + 0.10, 3.55, 0.98, SOW_TRIM, PAL_OAK, true)
		else:
			var hw := clampf(step * 0.34, 0.85, 1.35)
			kit_shop_bay(cu, g + 0.55, g + 3.65, hw, SOW_TRIM, SOW_GLASS)
			_mode = M_PAVILION
			_wall(_w(cu - hw + 0.06, 0.08), _w(cu + hw - 0.06, 0.08), g + 0.62, g + 3.58, _b, SOW_SHOP_GLOW)
			_mode = M_STONE
			if k % 2 == 0:
				_ps_awning(cu, hw + 0.18, g + 3.45)
	# Four upper Art Nouveau storeys: pedimented centre + sill-head 1st floor, framed ledges above.
	for k in bays:
		var cu: float = centres[k]
		var st0 := Win.PEDIMENT if k == mid_bay else Win.SILL_HEAD
		kit_window(cu, float(sills[0]), 2.25, st0, SOW_TRIM, SOW_GLASS, 0.58)
	for fl_i: int in [1, 2, 3]:
		var sy: float = sills[fl_i]
		var wh := 2.15 if fl_i == 1 else (2.05 if fl_i == 2 else 1.95)
		kit_ledge(u0 - 0.4, u1 + 0.4, sy - 0.18, 0.14, SOW_TRIM, 0.12)
		if fl_i == 1:
			kit_ledge(u0 - 0.4, u1 + 0.4, sy + wh + 0.06, 0.16, SOW_TRIM, 0.14)
		kit_panes(centres, [sy], 1.12, wh, SOW_GLASS, 0.06)
	# Attic frieze strip small paired lights between cornice and mansard.
	kit_panes(centres, [g + SOW_H_CORNICE + 0.18], 0.95, 0.55, SOW_GLASS, 0.06)
	# Vertical pilasters framing the outer ends.
	kit_pilaster(u0 - 0.55, g + SOW_H_GROUND + 0.20, g + SOW_H_CORNICE - 0.95, SOW_TRIM, 0.54, 0.16)
	kit_pilaster(u1 + 0.55, g + SOW_H_GROUND + 0.20, g + SOW_H_CORNICE - 0.95, SOW_TRIM, 0.54, 0.16)
	# Iron balconies on 1st and 3rd floors (Street View shows stacked wrought-iron balconies).
	var bal_bays: Array[int] = [1, bays - 2]
	if bays < 5:
		bal_bays = [mid_bay]
	for bk: int in bal_bays:
		var bu: float = centres[bk]
		kit_balcony(bu, float(sills[0]), 0.82, Balcony.IRON, PAL_IRON, SOW_TRIM, 0.90)
		kit_balcony(bu, float(sills[2]), 0.82, Balcony.IRON, PAL_IRON, SOW_TRIM, 0.90)
	_mode = keep


## Draws a plain sloped café canvas awning (no logos or text) projecting 1.3 m over a shop bay.
func _ps_awning(cu: float, hw: float, y_top: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var y_lo := y_top - 0.55
	var p0 := _w(cu - hw, 0.06)
	var p1 := _w(cu + hw, 0.06)
	var q0 := _w(cu - hw, 1.36)
	var q1 := _w(cu + hw, 1.36)
	var n := (Vector3(_b.x, 0.0, _b.y) * 0.55 + Vector3.UP * 1.30).normalized()
	_quad(Vector3(p0.x, y_top, p0.y), Vector3(p1.x, y_top, p1.y),
			Vector3(q1.x, y_lo, q1.y), Vector3(q0.x, y_lo, q0.y), n, SOW_AWNING)
	_wall(q0, q1, y_lo - 0.18, y_lo, _b, SOW_AWNING.darkened(0.12))
	_mode = keep


## Builds Kamienica pod Sowami's signature rounded corner bay (5 m across, 12-sided drum) projecting
## over the Okrzei/Jagiellońska corner on a corbel bowl, with stone string bands, curved panes and
## a broad stepped grey metal dome topping out at 26.8 m (no thin spire).
func _ps_corner_bay(corner: Vector2, out_dir: Vector2, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var c := corner - out_dir * 0.45
	var r := 2.45
	var segs := 10
	var none := Color(0, 0, 0, 0)
	# Corbel bowl supporting the projecting turret above the ground floor (3.6 - 4.7 m).
	_frustum(_circle(c, r * 0.45, segs), g + 3.60, _circle(c, r, segs), g + 4.70, SOW_TRIM)
	# Rounded bay shaft (4.7 - 21.8 m) rising slightly above the main attic parapet.
	var shaft := _circle(c, r, segs)
	_prism(shaft, g + 4.70, g + 21.80, SOW_WALL, SOW_TRIM, M_STONE, M_STONE)
	# Horizontal stone bands and bold turret cornice (offset 12 cm above street cornice so tops never share a plane).
	for by: float in [8.55, 12.15, 15.75]:
		kit_ledge_ring(shaft, g + by, 0.22, SOW_TRIM, 0.16)
	kit_cornice_ring(shaft, g + 19.16, SOW_TRIM, 0.46, 0.40)
	kit_ledge_ring(shaft, g + 21.45, 0.35, SOW_TRIM, 0.26)
	# Curved turret windows on the outward-facing facets of all four upper floors.
	var sills := [g + 5.35, g + 8.95, g + 12.55, g + 16.05]
	for i in segs:
		var pa := shaft[i]
		var pb := shaft[(i + 1) % segs]
		var f_out := _out(shaft, pa, pb)
		if f_out.dot(out_dir) < 0.25:
			continue
		var fw := kit_front_out(pa, pb, f_out)
		kit_panes([fw * 0.5], sills, fw * 0.56, 1.95, SOW_GLASS, 0.06)
	# Broad stepped grey sheet-metal dome (21.8 - 26.8 m) with a sturdy cap (no thin spire).
	_mode = M_STONE
	var r_base := _circle(c, r + 0.18, segs)
	var r_mid1 := _circle(c, r * 0.88, segs)
	var r_mid2 := _circle(c, r * 0.56, segs)
	var r_top := _circle(c, r * 0.22, segs)
	_frustum(r_base, g + 21.80, r_mid1, g + 23.60, SOW_MANSARD)
	_frustum(r_mid1, g + 23.60, r_mid2, g + 25.40, SOW_MANSARD.lightened(0.05))
	_frustum(r_mid2, g + 25.40, r_top, g + SOW_H_DOME, SOW_MANSARD.lightened(0.10), SOW_MANSARD.lightened(0.12))
	_mode = keep


## Builds Kamienica pod Sowami's steep grey sheet-metal mansard (20.5 - 24.0 m) strictly inside the
## three wings of its U-plan (Okrzei bar, Jagiellońska wing, SW courtyard return) with kit_dormer
## rows along both street slopes (zero courtyard overhang).
func _ps_mansard(ring: PackedVector2Array, okrzei_i: int, jag_i: int, g: float) -> void:
	_mode = M_STONE
	var eave := g + SOW_H_ATTIC
	var top := g + SOW_H_MANSARD
	var rise := top - eave
	var inset := 1.9
	if okrzei_i >= 0:
		var oa := ring[okrzei_i]
		var ob := ring[(okrzei_i + 1) % ring.size()]
		var o_out := _out(ring, oa, ob)
		var w := kit_front_out(oa, ob, o_out)
		# Main NW Okrzei wing mansard (10.4 m deep, staying clear of the inner courtyard notch).
		var d := 10.4
		var base := _urect(0.35, w - 0.35, -d, -0.15)
		var cap_r := _urect(0.35 + inset, w - 0.35 - inset, -d + inset, -0.15 - inset)
		_frustum(base, eave, cap_r, top, SOW_MANSARD, SOW_MANSARD.darkened(0.12))
		# Four dormers along the Okrzei street slope.
		var d_y := eave + rise * 0.34
		for du: float in _spread(4.5, w - 4.5, 4):
			kit_dormer(_w(du, -0.15 - inset * 0.34), o_out, d_y, SOW_MANSARD.lightened(0.06), SOW_TRIM, SOW_GLASS)
		# SW courtyard return wing mansard (~7.1 m wide, extending SE from the SW end of Okrzei bar).
		var sw_u0 := 0.35 if _w(0.0, 0.0).x < _w(w, 0.0).x else w - 7.45
		var sw_u1 := sw_u0 + 7.1
		var sw_base := _urect(sw_u0, sw_u1, -23.6, -d + 1.5)
		var sw_cap := _urect(sw_u0 + 1.5, sw_u1 - 1.5, -23.6 + 1.5, -d + 1.5 - 1.5)
		_frustum(sw_base, eave, sw_cap, top - 0.14, SOW_MANSARD, SOW_MANSARD.darkened(0.12))
	if jag_i >= 0:
		var ja := ring[jag_i]
		var jb := ring[(jag_i + 1) % ring.size()]
		var j_out := _out(ring, ja, jb)
		var w := kit_front_out(ja, jb, j_out)
		# NE Jagiellońska wing mansard (10.2 m deep, staying clear of the inner courtyard notch).
		var d := 10.2
		var base := _urect(0.35, w - 0.35, -d, -0.15)
		var cap_r := _urect(0.35 + inset, w - 0.35 - inset, -d + inset, -0.15 - inset)
		_frustum(base, eave, cap_r, top - 0.08, SOW_MANSARD, SOW_MANSARD.darkened(0.12))
		# Three dormers along the Jagiellońska street slope.
		var d_y := eave + (rise - 0.08) * 0.34
		for du: float in _spread(4.5, w - 3.5, 3):
			kit_dormer(_w(du, -0.15 - inset * 0.34), j_out, d_y, SOW_MANSARD.lightened(0.06), SOW_TRIM, SOW_GLASS)


# --- 3. Manufaktura Praska ----------------------------------------------------------------------

## Finds Manufaktura Praska's OSM outline and registers the `manufaktura_praska` site, replacing
## the older photo front (`b6131`) that previously stood on this footprint.
func _find_manufaktura_praska() -> void:
	_pr4_find("manufaktura_praska", MFP_NAME)
	if not sites.is_empty() and sites[-1]["key"] == "manufaktura_praska":
		sites[-1]["replaces_photo_front"] = "b6131"


## Builds Manufaktura Praska: U-shaped seven-storey residential block on Okrzei with a dark grey
## glazed shopfront ground floor (no signs), four storeys of deep dark-charcoal structural frame
## grid enclosing warm terracotta balcony recesses with glass balustrades on the street fronts,
## pale plaster courtyard walls, and a steep two-storey dark charcoal zinc mansard roof with
## recessed dormer balconies and flat grey ridge cap (matching 3D Tiles and Street View).
func _build_manufaktura_praska(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _pr4_clean_ring(raw, 1.0, 0.992)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var ok_out_pref := Vector2(-0.59, -0.81).normalized()
	var ne_out_pref := Vector2(0.81, -0.59).normalized()
	var sw_out_pref := Vector2(-0.81, 0.59).normalized()
	# Build perimeter wall by wall so street faces get dark ground + terracotta recesses while
	# courtyard & SW flank walls get pale plaster (matching 3D Tiles h000 & h090).
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 0.2:
			continue
		var out := _out(ring, a, b)
		var is_street := out.dot(ok_out_pref) > 0.65 or out.dot(ne_out_pref) > 0.65
		var is_sw_end := out.dot(sw_out_pref) > 0.75
		if is_street and ln >= 5.0:
			_mp_dress_face(a, b, out, g, "street")
		elif is_street:
			_mp_dress_face(a, b, out, g, "street_corner")
		elif is_sw_end and ln >= 6.0:
			_mp_dress_face(a, b, out, g, "side_white")
		else:
			_mp_dress_face(a, b, out, g, "courtyard")
	# Attic deck cap at 16.8 m and crisp dark cornice ring under the two-storey mansard.
	_mode = M_STONE
	_cap(ring, g + MFP_H_FRAME, MFP_ROOF.darkened(0.18))
	kit_ledge_ring(ring, g + MFP_H_FRAME - 0.34, 0.38, MFP_FRAME, 0.24)
	# Two-storey steep dark charcoal mansard (16.8 - 24.0 m) around the U-plan with dormers.
	_mp_mansard(ring, g)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Manufaktura Praska: street faces get glazed dark-framed shopfronts, a 4-floor
## projecting dark grey structural grid (kit_pilaster + kit_ledge) around terracotta recesses,
## sliding balcony windows and glass-railed kit_balcony bays; courtyard and SW sides stay pale plaster.
func _mp_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := kit_front_out(a, b, out)
	var keep := _mode
	_mode = M_STONE
	if kind == "street":
		# Ground floor (0 - 4.0 m) dark grey frame backing; upper recessed walls (4.0 - 16.8 m) terracotta.
		_wall(_w(0.0, 0.0), _w(w, 0.0), g - 0.5, g + MFP_H_GROUND, _b, MFP_FRAME)
		_wall(_w(0.0, 0.0), _w(w, 0.0), g + MFP_H_GROUND, g + MFP_H_FRAME, _b, MFP_TERRACOTTA)
		var margin := 0.45
		var usable := w - 2.0 * margin
		var bays := maxi(1, roundi(usable / 5.2))
		var step := usable / float(bays)
		# Dark structural frame grid: continuous horizontal floor slabs (proud 1.04 m) and full-height
		# vertical piers (proud 1.08 m, clearing the horizontal slab face by 4 cm so nothing z-fights).
		for fl in 4:
			var fy := g + MFP_H_GROUND + float(fl) * 3.2
			kit_ledge(0.05, w - 0.05, fy - 0.22, 0.30, MFP_FRAME, 1.04)
		for k in bays + 1:
			var pu := margin + float(k) * step
			kit_pilaster(pu, g + MFP_H_GROUND + 0.08, g + MFP_H_FRAME - 0.36, MFP_FRAME, 0.42, 1.08)
		# Per-bay ground-floor shopfronts (M_PAVILION night glow, no signs) and 4 floors of deep
		# glass-railed balconies + wide dark balcony windows on the terracotta back wall.
		var shop_hw := clampf((step - 0.70) * 0.5, 0.9, 2.2)
		var bal_hw := clampf((step - 0.54) * 0.5, 0.9, 2.25)
		var cols: Array[float] = []
		for k in bays:
			var bc := margin + (float(k) + 0.5) * step
			cols.append(bc)
			kit_shop_bay(bc, g + 0.15, g + MFP_H_GROUND - 0.45, shop_hw, MFP_FRAME.lightened(0.08), MFP_GLASS)
			_mode = M_PAVILION
			_wall(_w(bc - shop_hw + 0.06, 0.08), _w(bc + shop_hw - 0.06, 0.08),
					g + 0.22, g + MFP_H_GROUND - 0.52, _b, MFP_SHOP_GLOW)
			_mode = M_STONE
			for fl in 4:
				var fy := g + MFP_H_GROUND + float(fl) * 3.2
				# Balcony slab tucked cleanly on top of the structural ledge (offset >= 4 cm in y and v).
				kit_balcony(bc, fy + 0.34, bal_hw, Balcony.PARAPET, MFP_GLASS_RAIL, MFP_FRAME, 0.96)
		var win_rows: Array[float] = []
		for fl in 4:
			win_rows.append(g + MFP_H_GROUND + float(fl) * 3.2 + 0.36)
		kit_panes(cols, win_rows, clampf(step * 0.66, 1.4, 3.2), 2.35, MFP_GLASS, 0.06)
	elif kind == "street_corner":
		# Short NE corner step edges: wrap seamlessly in dark charcoal frame + terracotta, no white slivers.
		_wall(_w(0.0, 0.0), _w(w, 0.0), g - 0.5, g + MFP_H_GROUND, _b, MFP_FRAME)
		_wall(_w(0.0, 0.0), _w(w, 0.0), g + MFP_H_GROUND, g + MFP_H_FRAME, _b, MFP_TERRACOTTA)
		for fl in 4:
			var fy := g + MFP_H_GROUND + float(fl) * 3.2
			kit_ledge(0.02, w - 0.02, fy - 0.22, 0.30, MFP_FRAME, 0.24)
	elif kind == "side_white":
		_wall(_w(0.0, 0.0), _w(w, 0.0), g - 0.5, g + MFP_H_GROUND, _b, MFP_FRAME)
		_wall(_w(0.0, 0.0), _w(w, 0.0), g + MFP_H_GROUND, g + MFP_H_FRAME, _b, MFP_COURT)
		if w >= 6.0:
			var bays := maxi(2, roundi((w - 2.0) / 4.2))
			var cols := _spread(1.4, w - 1.4, bays)
			var rows := [g + 4.5, g + 7.7, g + 10.9, g + 14.1]
			kit_panes(cols, rows, 1.45, 2.05, MFP_GLASS, 0.06)
	else:
		# Inner courtyard walls: pale plaster with clean balcony ledges and window bays.
		_wall(_w(0.0, 0.0), _w(w, 0.0), g - 0.5, g + MFP_H_GROUND, _b, MFP_COURT.darkened(0.08))
		_wall(_w(0.0, 0.0), _w(w, 0.0), g + MFP_H_GROUND, g + MFP_H_FRAME, _b, MFP_COURT)
		if w >= 4.0:
			var bays := maxi(1, roundi((w - 1.2) / 3.8))
			var cols := _spread(1.0, w - 1.0, bays)
			var rows := [g + 1.1, g + 4.4, g + 7.6, g + 10.8, g + 14.0]
			kit_panes(cols, rows, 1.55, 2.05, MFP_GLASS, 0.06)
			if w >= 8.0:
				for fl in 4:
					kit_ledge(0.4, w - 0.4, g + MFP_H_GROUND + float(fl) * 3.2, 0.22, MFP_FRAME, 0.65)
	_mode = keep


## Builds Manufaktura Praska's steep two-storey dark charcoal zinc mansard (16.8 - 24.0 m) fitted
## strictly inside each arm of its stepped U-plan (main NW Okrzei bar, stepped NE corner & wing,
## stepped SW wing), topped with a flat grey ridge cap, green terrace patches and dormers along
## the Okrzei and NE slopes (matching 3D Tiles top/h090/h180 with zero wing-tip overhang).
func _mp_mansard(ring: PackedVector2Array, g: float) -> void:
	_mode = M_STONE
	var eave := g + MFP_H_FRAME
	var top := g + MFP_H_TOP
	var ok_axis := _pr4_axis(ring, Vector2(0.81, -0.59))  # SW -> NE along Okrzei
	var se_dir := Vector2(-ok_axis.y, ok_axis.x)
	if se_dir.dot(Vector2(0.59, 0.81)) < 0.0:
		se_dir = -se_dir
	_o = _centre(ring)
	_a = ok_axis
	_b = se_dir
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	var inset := 2.3
	# 1. Main NW Okrzei bar mansard (stopping cleanly at the NE front step, ~40.5 m x 16.0 m).
	var m_u0 := lo.x + 0.40
	var m_u1 := lo.x + 40.9
	var m_v0 := lo.y + 0.40
	var m_v1 := lo.y + 16.4
	var mb := _urect(m_u0, m_u1, m_v0, m_v1)
	var mt := _urect(m_u0 + inset, m_u1 - inset, m_v0 + inset, m_v1 - inset)
	_frustum(mb, eave, mt, top, MFP_MANSARD, MFP_ROOF)
	# Two recessed green terrace patches on the main ridge cap (visible in 3D Tiles top & h000).
	var mid_u := (m_u0 + m_u1) * 0.5
	var mid_v := (m_v0 + m_v1) * 0.5
	for du: float in [-4.5, 4.5]:
		_lbox(mid_u + du, mid_v, 3.2, 2.2, top, top + 0.25, MFP_FRAME, M_STONE, MFP_GREEN)
	# 2. Stepped NE corner connector mansard (tucked 6 cm under main ridge, fitting the 1.7 m step).
	var c_u0 := m_u1 - 2.0
	var c_u1 := hi.x - 3.15
	var c_v0 := lo.y + 2.15
	var c_v1 := m_v1 - 0.18
	if c_u1 > c_u0 + 3.0:
		var cb := _urect(c_u0, c_u1, c_v0, c_v1)
		var ct := _urect(c_u0 + inset, c_u1 - inset, c_v0 + inset, c_v1 - inset)
		_frustum(cb, eave, ct, top - 0.06, MFP_MANSARD, MFP_ROOF)
	# 3. NE wing return mansard (strictly inside the NE wing walls, tucked 12 cm under main ridge).
	var ne_u0 := hi.x - 13.9
	var ne_u1 := hi.x - 0.40
	var ne_v0 := lo.y + 5.75
	var ne_v1 := hi.y - 0.45
	if ne_v1 > ne_v0 + 4.0:
		var nb := _urect(ne_u0, ne_u1, ne_v0, ne_v1)
		var nt := _urect(ne_u0 + inset, ne_u1 - inset, ne_v0 + inset, ne_v1 - inset)
		_frustum(nb, eave, nt, top - 0.12, MFP_MANSARD, MFP_ROOF)
	# 4. SW wing return mansard (inset 4.3 m from lo.x to fit strictly inside the stepped SW wing).
	var sw_u0 := lo.x + 4.45
	var sw_u1 := lo.x + 16.3
	var sw_v0 := m_v1 - 2.0
	var sw_v1 := hi.y - 4.75
	if sw_v1 > sw_v0 + 3.0:
		var sb := _urect(sw_u0, sw_u1, sw_v0, sw_v1)
		var st_r := _urect(sw_u0 + inset, sw_u1 - inset, sw_v0 + inset, sw_v1 - inset)
		_frustum(sb, eave, st_r, top - 0.18, MFP_MANSARD, MFP_ROOF)
	# Projecting mansard dormers (kit_dormer) on two storeys of the Okrzei NW slope + NE slope.
	var nw_out := -se_dir
	var rise := top - eave
	for du: float in _spread(m_u0 + 3.5, m_u1 - 3.5, 6):
		kit_dormer(_w(du, m_v0 + inset * 0.22), nw_out, eave + rise * 0.16, MFP_TERRACOTTA, MFP_FRAME, MFP_GLASS)
		kit_dormer(_w(du, m_v0 + inset * 0.62), nw_out, eave + rise * 0.58, MFP_TERRACOTTA, MFP_FRAME, MFP_GLASS)
	if ne_v1 > ne_v0 + 5.0:
		for dv: float in _spread(ne_v0 + 3.2, ne_v1 - 3.2, 3):
			kit_dormer(_w(ne_u1 - inset * 0.30, dv), ok_axis, eave + rise * 0.28, MFP_TERRACOTTA, MFP_FRAME, MFP_GLASS)


# --- 4. Na Okrzei -------------------------------------------------------------------------------

## Finds Na Okrzei's OSM outline and registers the `na_okrzei` site.
func _find_na_okrzei() -> void:
	_pr4_find("na_okrzei", NOK_NAME)


## Builds Na Okrzei: new six-to-seven-storey red-brick apartment block (7.0 - 20.0 m) on a
## two-storey grey stone base (0 - 7.0 m) with glazed ground openings, rows of projecting
## glass-railed balconies (kit_balcony PARAPET), a dark grey set-back top storey (20.0 - 23.0 m)
## with flat grey roof, parapet and rooftop plant boxes, and full outline collision.
func _build_na_okrzei(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _pr4_clean_ring(raw, 1.5, 0.990)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Two-storey grey stone base (0 - 7.0 m) and four-storey red-brick body (7.0 - 20.0 m).
	_prism(ring, g - 0.5, g + NOK_H_BASE, NOK_BASE, none, M_STONE)
	_prism(ring, g + NOK_H_BASE, g + NOK_H_BRICK, NOK_BRICK, NOK_ROOF, M_STONE, M_STONE)
	# Dark plinth lip, stone-to-brick transition band, and dark parapet cornice at 20.0 m.
	kit_ledge_ring(ring, g - 0.4, 0.75, NOK_BASE.darkened(0.16), 0.08)
	kit_ledge_ring(ring, g + NOK_H_BASE - 0.22, 0.32, NOK_DARK, 0.16)
	kit_ledge_ring(ring, g + NOK_H_BRICK - 0.28, 0.42, NOK_DARK, 0.16)
	# Dress every face of the block: SE Okrzei, NW Kłopotowskiego and SW/NE flanks.
	var ok_dir := Vector2(0.59, 0.81).normalized()
	var klop_dir := Vector2(-0.57, -0.82).normalized()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 6.0:
			continue
		var out := _out(ring, a, b)
		var is_street := out.dot(ok_dir) > 0.75 or out.dot(klop_dir) > 0.75
		_no_dress_face(a, b, out, g, is_street)
	# Dark set-back top storey (20.0 - 23.0 m) with flat grey roof and plant boxes.
	_no_top_block(ring, g)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Na Okrzei: grey stone base with rusticated courses (kit_bands), glazed
## ground shopfronts (M_PAVILION night glow, no signs) and 1st-floor panes, four red-brick storeys
## with dark horizontal floor string courses, tall French windows and projecting glass-railed
## balconies (kit_balcony PARAPET).
func _no_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, is_street: bool) -> void:
	var w := kit_front_out(a, b, out)
	var keep := _mode
	_mode = M_STONE
	var margin := 1.4
	var usable := w - 2.0 * margin
	if usable < 4.0:
		_mode = keep
		return
	var bays := maxi(3, roundi(usable / 5.0))
	var step := usable / float(bays)
	var cols := _spread(margin, w - margin, bays)
	# Ground floor (0 - 3.6 m): glazed base openings on street fronts (M_PAVILION glow at night)
	# and clean dark panes on side fronts; first floor (3.6 - 7.0 m) dark panes + stone bands.
	if is_street:
		var shop_hw := clampf((step - 1.05) * 0.5, 0.95, 1.85)
		for k in bays:
			var cu: float = cols[k]
			kit_shop_bay(cu, g + 0.35, g + 3.15, shop_hw, NOK_DARK, NOK_GLASS)
			_mode = M_PAVILION
			_wall(_w(cu - shop_hw + 0.06, 0.08), _w(cu + shop_hw - 0.06, 0.08),
					g + 0.42, g + 3.08, _b, NOK_SHOP_GLOW)
			_mode = M_STONE
	else:
		kit_panes(cols, [g + 1.05], clampf(step * 0.46, 1.2, 2.0), 2.15, NOK_GLASS, 0.06)
	kit_ledge(0.2, w - 0.2, g + 3.45, 0.20, NOK_DARK, 0.12)
	kit_panes(cols, [g + 4.15], clampf(step * 0.44, 1.2, 1.9), 2.20, NOK_GLASS, 0.06)
	# Four red-brick residential storeys (7.0 - 20.0 m): dark string courses, tall panes,
	# and rhythmic projecting balconies with dark slabs and pale glass balustrades.
	var sills := [g + 7.35, g + 10.55, g + 13.75, g + 16.95]
	for sy: float in sills:
		kit_ledge(0.2, w - 0.2, sy - 0.26, 0.16, NOK_DARK, 0.10)
	kit_panes(cols, sills, clampf(step * 0.44, 1.2, 1.9), 2.35, NOK_GLASS, 0.06)
	var bal_hw := clampf(step * 0.38, 1.20, 1.85)
	for k in bays:
		# Projecting balcony stacks on every other bay on long flanks, and dense pairs on street fronts.
		if not is_street and k % 2 == 1:
			continue
		if is_street and k % 3 == 2 and bays >= 5:
			continue
		var bu: float = cols[k]
		for sy: float in sills:
			kit_balcony(bu, sy + 0.04, bal_hw, Balcony.PARAPET, NOK_GLASS_RAIL, NOK_DARK, 1.15)
	_mode = keep


## Builds Na Okrzei's set-back dark grey top storey (20.0 - 23.4 m, inset 1.5 m), wide steel-glass
## glazing, crisp perimeter terrace glass rail, flat grey roof with coping and three plant boxes.
func _no_top_block(ring: PackedVector2Array, g: float) -> void:
	var top_ring := _largest(Geometry2D.offset_polygon(ring, -1.5, Geometry2D.JOIN_MITER))
	if top_ring.size() < 3:
		return
	var y0 := g + NOK_H_BRICK
	var y1 := g + NOK_H_TOP + 0.4
	_mode = M_STONE
	_prism(top_ring, y0, y1, NOK_DARK, NOK_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(top_ring, y1 - 0.20, 0.36, NOK_DARK.lightened(0.14), 0.16)
	# Perimeter rooftop glass terrace rail round the 20.0 m setback edge with dark coping rim.
	var rail_ring := _largest(Geometry2D.offset_polygon(ring, -0.25, Geometry2D.JOIN_MITER))
	if rail_ring.size() >= 3:
		_prism(rail_ring, y0 + 0.16, y0 + 0.92, NOK_GLASS_RAIL, Color(0, 0, 0, 0), M_STONE)
		kit_ledge_ring(rail_ring, y0 + 0.92, 0.08, NOK_DARK, 0.06)
	for i in top_ring.size():
		var a := top_ring[i]
		var b := top_ring[(i + 1) % top_ring.size()]
		var ln := a.distance_to(b)
		if ln < 5.0:
			continue
		var out := _out(top_ring, a, b)
		var w := kit_front_out(a, b, out)
		var cols := _spread(1.4, w - 1.4, maxi(3, roundi((w - 2.8) / 4.2)))
		kit_panes(cols, [y0 + 0.40], 2.25, 2.35, PAL_GLASS_STEEL, 0.06)
	# Three grey HVAC plant boxes on the flat roof.
	var axis := _pr4_axis(ring, Vector2(0.81, -0.59))
	_o = _centre(top_ring)
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	for spec: Array in [[-7.0, -5.0, 2.2, 1.3, 1.3], [6.5, -4.0, 2.0, 1.4, 1.2], [0.0, 6.0, 2.5, 1.5, 1.4]]:
		var bp := _rect(float(spec[0]), float(spec[1]), float(spec[2]), float(spec[3]))
		var inside := true
		for p in bp:
			if not Geometry2D.is_point_in_polygon(p, top_ring):
				inside = false
				break
		if inside:
			_prism(bp, y1, y1 + float(spec[4]), NOK_ROOF.darkened(0.10), NOK_ROOF.darkened(0.18), M_STONE, M_STONE)



# --- DOSiR "Prawy Brzeg" (docs/landmarks/specs/dosir.md) ---------------------------------------

const DOSIR_ORIGIN := Vector2(762.3, -1792.7)
const DOSIR_AXIS := Vector2(0.604, 0.797)
const DOSIR_PANEL := Color("#87888b")  # grey cladding at the northwest access
const DOSIR_ACCENT := Color("#9b483e")  # red arch fascia, access and dormers
const DOSIR_FRAME := Color("#c7ccca")
const DOSIR_GLASS := Color("#57847a")
const DOSIR_METAL := Color("#e2e2df")  # both pale barrel roofs in the top view
const DOSIR_SERVICE := Color("#b9bcba")
const DOSIR_FLAT := Color("#929392")
const DOSIR_HALL_EAVE := 14.8
const DOSIR_POOL_EAVE := 6.2
const DOSIR_HALL_END := 22.5
const DOSIR_POOL_END := 84.0
const DOSIR_POOL_SPAN := 23.0
const DOSIR_SERVICE_EDGES := [
	Vector2(22.38, -22.88), Vector2(84.0, -22.88), Vector2(84.0, -36.7),
	Vector2(76.7, -36.1), Vector2(72.0, -34.0), Vector2(60.0, -33.6),
	Vector2(49.8, -32.1), Vector2(45.4, -35.0), Vector2(39.2, -37.9),
	Vector2(31.7, -39.1), Vector2(22.38, -39.3),
]


## The large hall barrel runs at right angles to the long pool roof.
func _build_dosir(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(DOSIR_ORIGIN, DOSIR_ORIGIN + DOSIR_AXIS)
	var access := _w(15.0, -2.5)
	_g = map.terrain_height(access.x, access.y)
	var foot := _ground_under(outline) - 0.6
	_mode = M_STONE
	var hall := _lpoly([[-1.8, 0.0], [9.8, 0.0], [9.8, -2.5], [20.9, -2.5],
		[20.9, 0.0], [DOSIR_HALL_END, 0.0], [DOSIR_HALL_END, -39.5], [-1.8, -39.5]])
	var pool := _lrect(Rect2(22.38, -DOSIR_POOL_SPAN, DOSIR_POOL_END - 22.38, DOSIR_POOL_SPAN))
	var service := PackedVector2Array()
	for p: Vector2 in DOSIR_SERVICE_EDGES:
		service.append(_w(p.x, p.y))
	_prism(hall, foot, _g + 3.8, DOSIR_PANEL, Color.TRANSPARENT)
	var upper_hall := _lrect(Rect2(-1.8, -39.5, DOSIR_HALL_END + 1.8, 39.5))
	var canopy_soffit := _lrect(Rect2(9.8, -2.5, 11.1, 2.5))
	var soffit_y := _g + 3.8
	_quad(Vector3(canopy_soffit[0].x, soffit_y, canopy_soffit[0].y),
			Vector3(canopy_soffit[1].x, soffit_y, canopy_soffit[1].y),
			Vector3(canopy_soffit[2].x, soffit_y, canopy_soffit[2].y),
			Vector3(canopy_soffit[3].x, soffit_y, canopy_soffit[3].y), Vector3.DOWN, DOSIR_PANEL)
	_prism(upper_hall, _g + 3.8, _g + DOSIR_HALL_EAVE, DOSIR_PANEL, Color.TRANSPARENT)
	_prism(pool, foot, _g + DOSIR_POOL_EAVE, DOSIR_SERVICE, Color.TRANSPARENT)
	_prism(service, foot, _g + 8.4, DOSIR_SERVICE, DOSIR_FLAT)
	var upper_service := _lpoly([[22.42, -23.1], [47.0, -23.1], [47.0, -33.9],
			[45.4, -34.9], [39.2, -37.8], [31.7, -39.0], [22.42, -39.18]])
	_prism(upper_service, _g + 8.4, _g + 10.25, DOSIR_SERVICE, DOSIR_FLAT)
	var link_end := Vector2(49.8, -32.1).lerp(Vector2(60.0, -33.6), 0.65)
	var link := _lpoly([[49.8, -32.1], [link_end.x, link_end.y],
			[link_end.x, -23.2], [49.8, -23.2]])
	_prism(link, _g + 8.4, _g + 9.75, DOSIR_PANEL, DOSIR_GLASS)
	_dosir_barrel(_w(-1.8, 0.0), _w(DOSIR_HALL_END, 0.0), _b * -39.5,
			_g + DOSIR_HALL_EAVE, 4.2, DOSIR_GLASS, Vector2.ZERO)
	_dosir_barrel(_w(22.38, 0.0), _w(22.38, -DOSIR_POOL_SPAN), _a * (DOSIR_POOL_END - 22.38),
			_g + DOSIR_POOL_EAVE, 7.0, DOSIR_SERVICE, Vector2(0.52, 0.58))
	_dosir_roof_details()
	_dosir_elevations(hall, service)
	_collide(outline)


## Draw the curved metal in strips and close each high end above the eave.
func _dosir_barrel(a: Vector2, b: Vector2, axis: Vector2, eave: float, rise: float,
		end_color: Color, light: Vector2) -> void:
	var end_normal := Vector3(-axis.x, 0.0, -axis.y).normalized()
	var advance := Vector3(axis.x, 0.0, axis.y)
	var breaks: Array[float] = [0.0]
	if light != Vector2.ZERO:
		breaks.append(light.x)
		breaks.append(light.y)
	breaks.append(1.0)
	for i in 10:
		var t0 := float(i) / 10.0
		var t1 := float(i + 1) / 10.0
		var from := a.lerp(b, t0)
		var to := a.lerp(b, t1)
		var p := Vector3(from.x, eave + rise * sin(PI * t0), from.y)
		var q := Vector3(to.x, eave + rise * sin(PI * t1), to.y)
		var p0 := Vector3(from.x, eave, from.y)
		var q0 := Vector3(to.x, eave, to.y)
		var normal := (q - p).cross(advance).normalized()
		if normal.y < 0.0:
			normal = -normal
		for j in breaks.size() - 1:
			var start := advance * breaks[j]
			var end := advance * breaks[j + 1]
			var col := DOSIR_METAL if j != 1 else PAL_GLASS_PALE.lerp(PAL_TIMBER, 0.33)
			_quad(p + start, q + start, q + end, p + end, normal, col)
		for offset: Vector3 in [Vector3.ZERO, advance]:
			var outward := end_normal if offset == Vector3.ZERO else -end_normal
			if end_color == DOSIR_GLASS:
				var lip := Vector3.UP * 0.24
				var face := offset + outward * 0.04
				_quad(p + face - lip, q + face - lip, q + face, p + face, outward, DOSIR_ACCENT)
			if i > 0:
				_tri(p0 + offset, q0 + offset, p + offset, outward, end_color,
						Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
			if i < 9:
				_tri(q0 + offset, q + offset, p + offset, outward, end_color,
						Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


## Six red dormer faces project out of the pool barrel, leaving its ridge unbroken.
func _dosir_roof_details() -> void:
	var marks: Array[float] = [24.8, 35.6, 46.0, 56.0, 67.9, 78.7]
	var along := _a
	var across := _b
	var origin := _o
	for u in marks:
		kit_front(origin + along * u, origin + along * u + across)
		_lbox(-4.6, 0.0, 3.45, 1.62, _g + 6.15, _g + 10.65, DOSIR_ACCENT)
		_gable(-1.15, -8.12, 0.0, 1.7, _g + 10.65, 1.3, DOSIR_ACCENT, DOSIR_METAL, false)
	kit_front(origin, origin + along)
	for p: Vector2 in [Vector2(29, -29), Vector2(42, -31), Vector2(62, -29), Vector2(72, -30),
			Vector2(77, -25), Vector2(81, -33)]:
		var base := 10.25 if p.x < 48.0 else 8.4
		_lbox(p.x, p.y, 0.56, 0.48, _g + base, _g + base + 0.6, PAL_ALUMINIUM)


## Glaze the two hall ends and carry the recessed access under the panel field.
func _dosir_elevations(hall: PackedVector2Array, service: PackedVector2Array) -> void:
	var ends := PackedVector2Array([hall[0], hall[5], hall[6], hall[7]])
	for i in [0, 2]:
		var width := kit_front(ends[i], ends[i + 1])
		kit_flat(width + 0.1)
		kit_joints(0.10, width - 0.10, _g + 4.02, _g + 10.01, 2.0, 2.95, DOSIR_PANEL)
		kit_ribbon(0.27, width - 0.27, _g + 10.25, 1.65, width * 0.49,
				DOSIR_FRAME, DOSIR_GLASS)
		kit_ribbon(0.27, width - 0.27, _g + 12.22, 2.38, width * 0.49,
				DOSIR_FRAME, DOSIR_GLASS)
		_kquad(width * 0.5 - 0.11, width * 0.5 + 0.11, _g + 14.70, _g + 18.66,
				0.065, DOSIR_ACCENT)
		kit_shade(0.15, width - 0.15, _g + 3.76, 0.24, DOSIR_PANEL)
	var width := kit_front(hall[2], hall[3])
	var doors := kit_rhythm(0.0, width, [-1, 1, 1, -1])
	for entry in doors:
		kit_shopfront(entry, _g + 0.12, _g + 2.55, 1.15, DOSIR_ACCENT, PAL_GLASS_STEEL, DOSIR_PANEL)
		_kquad(entry - 0.73, entry + 0.26, _g + 1.9, _g + 2.4, 0.09, PAL_GLASS_PALE, M_PAVILION)
	kit_canopy(width * 0.5, _g + 3.76, 3.25, 2.8, DOSIR_FRAME, DOSIR_PANEL)

	width = kit_front(hall[7], hall[0])
	kit_joints(0.2, width - 0.2, _g + 3.95, _g + 14.6, 2.05, 2.55, DOSIR_PANEL)
	var entry := width * 0.68
	kit_shopfront(entry, _g + 0.04, _g + 2.5, 1.45, DOSIR_ACCENT, PAL_GLASS_STEEL, DOSIR_PANEL)
	kit_canopy(entry, _g + 3.7, 1.8, 1.7, DOSIR_ACCENT, DOSIR_PANEL)
	_kquad(entry - 0.83, entry + 0.32, _g + 1.90, _g + 2.4, 0.09, PAL_GLASS_PALE, M_PAVILION)
	kit_curtain(width * 0.78, width * 0.92, _g + 0.55, _g + 2.66, 1.3, 2.1,
			PAL_GLASS_STEEL, DOSIR_PANEL.darkened(0.14), DOSIR_FRAME)

	kit_front(DOSIR_ORIGIN, DOSIR_ORIGIN + DOSIR_AXIS)
	var pool_from := _w(DOSIR_HALL_END, 0.0)
	var pool_to := _w(DOSIR_POOL_END, 0.0)
	var pool_far := _w(DOSIR_POOL_END, -DOSIR_POOL_SPAN)
	width = kit_front(pool_from, pool_to)
	kit_flat(width + 0.1)
	var bays := kit_rhythm(0.0, width, [1.1, 1, 1, 1.1, 1, 1.2])
	for bay in bays:
		kit_ribbon(bay - 3.65, bay + 3.65, _g + 1.25, 1.18, 2.5, DOSIR_FRAME, PAL_GLASS_STEEL)
	kit_shade(0.2, width - 0.2, _g + 3.12, 0.18, DOSIR_SERVICE)
	width = kit_front(pool_to, pool_far)
	kit_curtain(1.1, width - 1.1, _g + 1.0, _g + 4.9, 2.6, 3.9,
			PAL_GLASS_STEEL, DOSIR_SERVICE.darkened(0.12), DOSIR_FRAME)

	for i in range(2, service.size() - 1):
		var a := service[i]
		var b := service[i + 1]
		width = kit_front_out(a, b, _out(service, a, b))
		var rhythm := [-0.18, 1, 1, -0.18] if width < 8.0 else [-0.16, 1, 1, -0.48, 1, -0.16]
		var cols := kit_rhythm(0.0, width, rhythm)
		kit_flat(width + 0.1)
		kit_casements(cols, [_g + 4.75], 1.77, 0.65, DOSIR_FRAME, PAL_GLASS_STEEL,
				Bars.MULLION, false)
	width = kit_front(service[5].lerp(service[6], 0.35), service[6])
	kit_curtain(0.12, width - 0.12, _g + 6.75, _g + 9.5, 1.25, 2.75,
			PAL_GLASS_PALE, DOSIR_GLASS, DOSIR_FRAME)


# --- Szpital Praski, Budynek A (docs/landmarks/specs/szpital_praski.md) -----------------------

const SP_WALL := Color("#e4e0d7")  # warm plaster seen at the Olszowa corner
const SP_BASE := Color("#696466")  # dark tile below the street's round-headed row
const SP_FRAME := Color("#f3f3ed")
const SP_TRIM := Color("#c1b7a7")
const SP_ROOF := Color("#bdc2c8")  # shallow silver-grey standing-seam hips
const SP_PLANT := Color("#b9bcba")
const SP_EAVE := 20.5
const SP_RIDGE := 23.0
const SP_STREET := [
	Vector2(285.4, -1951.6), Vector2(303.4, -1965.6), Vector2(312.1, -1959.0),
	Vector2(321.8, -1953.6), Vector2(332.0, -1949.6), Vector2(342.7, -1947.1),
	Vector2(345.4, -1946.75), Vector2(362.0, -1946.3), Vector2(370.2, -1947.4),
	Vector2(380.8, -1950.1), Vector2(391.0, -1954.3), Vector2(395.9, -1956.9),
	Vector2(409.6, -1938.5),
]
const SP_COURT := [
	Vector2(292.0, -1940.1), Vector2(304.4, -1946.0), Vector2(309.0, -1943.9),
	Vector2(319.0, -1939.0), Vector2(329.2, -1935.3), Vector2(340.2, -1932.8),
	Vector2(344.5, -1931.8), Vector2(360.7, -1932.1), Vector2(369.5, -1933.0),
	Vector2(379.2, -1934.9), Vector2(388.5, -1937.5), Vector2(392.6, -1937.4),
	Vector2(398.2, -1929.8),
]


const SP_STREET_BAYS := [
	[-0.20, 1, 1, 1, 1, 1, 1, -0.20],
	[1, 1, 1], [1, 1, 1], [1, 1, 1], [1, 1, 1], [1],
	[-0.15, 1, 1, 1, 1, 1, -0.15],
	[-0.18, 1, 1], [1, 1, 1], [1, 1, 1], [1, 1],
	[-0.20, 1, 1, 1, 1, 1, 1, -0.20],
]
const SP_COURT_BAYS := [5, 1, 3, 3, 3, 1, 4, 2, 3, 3, 1, 4]


## A curved bar between two opposing open spaces, with angled wings at both ends.
func _build_szpital_praski(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := PackedVector2Array(SP_STREET)
	var court := PackedVector2Array(SP_COURT)
	court.reverse()
	ring.append_array(court)
	var grade := SP_STREET[6].lerp(SP_STREET[7], 0.5)
	_g = map.terrain_height(grade.x, grade.y)
	var foot := _ground_under(outline) - 0.6
	_mode = M_STONE
	var base := _g + 4.4
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var plinth := SP_BASE if i < SP_STREET.size() or i == ring.size() - 1 else PAL_PALE_CONCRETE
		_wall(a, b, foot, base, out, plinth)
		_wall(a, b, base, _g + SP_EAVE, out, SP_WALL)
		var width := kit_front_out(a, b, out)
		kit_flat(width + 0.1)
		if i < SP_STREET_BAYS.size():
			_szpital_praski_street(width, i)
		elif i == SP_STREET_BAYS.size() or i == ring.size() - 1:
			_szpital_praski_regular(width, [-0.25, 1.0, 1.0, 1.0, 1.0, -0.25],
					i == SP_STREET_BAYS.size(), Bars.MULLION)
		else:
			_szpital_praski_court(width, ring.size() - 2 - i)
	kit_ledge_ring(ring, _g + SP_EAVE - 0.29, 0.29, SP_TRIM, 0.30)
	_szpital_praski_roof(ring)
	_collide(ring)


## Join the low hips along paired street and courtyard eaves.
func _szpital_praski_roof(ring: PackedVector2Array) -> void:
	var eaves := _ring_out(ring, 0.30)
	var n := SP_STREET.size()
	var ridge := PackedVector2Array()
	for i in n:
		ridge.append(eaves[i].lerp(eaves[-1 - i], 0.5))
	ridge[0] = ridge[0].move_toward(ridge[1], 5.5)
	ridge[-1] = ridge[-1].move_toward(ridge[-2], 5.5)
	var y := _g + SP_EAVE
	var top := _g + SP_RIDGE
	for i in n - 1:
		var hi := Vector3(ridge[i].x, top, ridge[i].y)
		var next_hi := Vector3(ridge[i + 1].x, top, ridge[i + 1].y)
		for p: Vector2i in [Vector2i(i, i + 1), Vector2i(-1 - i, -2 - i)]:
			var a := Vector3(eaves[p.x].x, y, eaves[p.x].y)
			var b := Vector3(eaves[p.y].x, y, eaves[p.y].y)
			var normal := (b - a).cross(hi - a).normalized()
			_quad(a, b, next_hi, hi, normal if normal.y > 0.0 else -normal, SP_ROOF)
	for i in [0, n - 1]:
		var a := Vector3(eaves[i].x, y, eaves[i].y)
		var b := Vector3(eaves[-1 - i].x, y, eaves[-1 - i].y)
		var c := Vector3(ridge[i].x, top, ridge[i].y)
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal if normal.y > 0.0 else -normal, SP_ROOF,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for i in range(1, 11):
		var p := ridge[i].lerp(ridge[i + 1], 0.27)
		kit_front(p, ridge[i + 1])
		kit_chimney(0.6, -2.3, y + 0.7, 2.4, PAL_GREY_STONE, 0.86)
	kit_front(ridge[0], ridge[1])
	_lbox(3.4, 0.5, 1.85, 1.4, y + 1.0, top + 1.45, SP_PLANT, M_STONE, SP_ROOF)


## Keep the five pointed axes between the runs of punched windows.
func _szpital_praski_street(width: float, edge: int) -> void:
	if edge != 6:
		var wing := edge == 0 or edge == SP_STREET_BAYS.size() - 1
		_szpital_praski_regular(width, SP_STREET_BAYS[edge], edge > 0,
				Bars.MULLION if wing else Bars.CROSS)
		return
	var bays := kit_rhythm(0.0, width, SP_STREET_BAYS[edge])
	var shade := SP_TRIM.darkened(0.22)
	for i in bays.size():
		var u := bays[i]
		var hw := 0.94
		_kquad(u - hw, u + hw, _g + 4.58, _g + 17.25, 0.03, shade)
		_ktri(u - hw, _g + 17.25, u + hw, _g + 17.25, u, _g + 19.02, 0.03, shade)
		kit_face(0.045)
		kit_casements([u], [_g + 9.05, _g + 12.72, _g + 15.95], 1.82, 0.62,
				SP_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
		if i != 2:
			kit_casement(u, _g + 5.31, 2.15, 0.63, SP_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
		kit_face(0.0)
		if i != 2:
			kit_casement(u, _g + 0.8, 2.1, 0.61, SP_FRAME, PAL_GLASS_STEEL, Bars.NONE, false)
	var entry := bays[2]
	kit_shopfront(entry, _g + 0.15, _g + 2.65, 0.99, PAL_DARK_STEEL, PAL_GLASS_STEEL, SP_BASE)
	_kquad(entry - 0.76, entry + 0.34, _g + 2.05, _g + 2.47, 0.09, PAL_GLASS_PALE, M_PAVILION)


## White sashes over the dark tiled base, with rounded heads on the crescent.
func _szpital_praski_regular(width: float, rhythm: Array, arched: bool, bars: int) -> void:
	var bays := kit_rhythm(0.0, width, rhythm)
	var half := 0.71 if width / bays.size() > 3.0 else 0.59
	kit_casements(bays, [_g + 0.81], 2.05, half, SP_FRAME, PAL_GLASS_STEEL, Bars.NONE, false)
	if arched:
		for u in bays:
			kit_tenement_window(u, _g + 5.29, 1.73, half, SP_FRAME, SP_TRIM,
					Head.ARCH, PAL_GLASS_STEEL, Bars.NONE)
	else:
		kit_casements(bays, [_g + 5.29], 2.27, half, SP_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
	kit_casements(bays, [_g + 9.35, _g + 12.98], 2.12, half,
			SP_FRAME, PAL_GLASS_STEEL, bars, false)
	kit_casements(bays, [_g + 16.53], 2.0, half, SP_FRAME, PAL_GLASS_STEEL,
			Bars.MULLION, false)
	kit_shade(0.04, width - 0.04, _g + SP_EAVE - 0.61, 0.16, SP_WALL)
	_kquad(0.025, width - 0.025, _g + 4.25, _g + 4.48, 0.055, SP_TRIM)


## Quiet ward rows and two lit admissions doors face the grounds.
func _szpital_praski_court(width: float, edge: int) -> void:
	var rhythm: Array = []
	rhythm.resize(SP_COURT_BAYS[edge])
	rhythm.fill(1.0)
	var bays := kit_rhythm(0.25, width - 0.25, rhythm)
	var pane_width := minf(1.47, width * 0.57 / bays.size())
	for sill: float in [5.3, 9.35, 12.98, 16.53]:
		var y := _g + sill
		var light := _lit_flat(width * 0.5, y)
		for u in bays:
			_kquad(u - pane_width * 0.5, u + pane_width * 0.5, y, y + 2.1,
					0.055, PAL_GLASS_STEEL, light)
	if edge in [3, 10]:
		var entry := width * 0.5
		kit_shopfront(entry, _g + 0.17, _g + 2.55, minf(1.22, width * 0.38),
				SP_FRAME, PAL_GLASS_STEEL, PAL_PALE_CONCRETE)
		kit_canopy(entry, _g + 3.79, minf(1.63, width * 0.45), 1.38, PAL_GLASS_PALE, SP_WALL)
		_kquad(entry - 0.53, entry + 0.28, _g + 1.95, _g + 2.4, 0.09, PAL_GLASS_PALE, M_PAVILION)


# --- Narodowe Centrum Sportu (docs/landmarks/specs/ncs.md) -----------------------------------

## The former sports pavilion sits on a bank, under one continuous flat deck.
func _build_ncs(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var wing: PackedVector2Array = site["zone"][1]
	_o = outline[4]
	_a = (outline[5] - _o).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(outline)
	_mode = M_STONE
	var wall := Color("#d2cec0")
	var roof := Color("#7b7d87")
	var plan := Rect2(0.0, 0.0, 15.15, 66.15)
	var lower := _simplify(outline, 0.13)
	var upper := _lrect(plan, -0.18)
	_prism(lower, _g - 0.65, _g + 6.9, wall, wall.darkened(0.12))
	_prism(upper, _g + 6.9, _g + 10.76, wall, Color.TRANSPARENT)
	var roof_y := _g + 11.1
	var eave := _lrect(plan, 0.25)
	var soffit_y := _g + 10.76
	var edge := Color("#484952")
	_prism(eave, soffit_y, roof_y, edge, roof)
	_quad(Vector3(eave[0].x, soffit_y, eave[0].y), Vector3(eave[1].x, soffit_y, eave[1].y),
			Vector3(eave[2].x, soffit_y, eave[2].y), Vector3(eave[3].x, soffit_y, eave[3].y), Vector3.DOWN, edge)
	var wing_ground := _ground_under(wing)
	_prism(wing, wing_ground - 0.6, wing_ground + 3.6, wall.darkened(0.09), Color("#829098"))

	# Small separate housings and a somewhat denser plant cluster at the southeast end.
	var zinc := Color("#bcbdc1")
	for unit: Vector4 in [
		Vector4(6.0, 6.4, 0.36, 0.55), Vector4(6.5, 13.2, 0.42, 0.75),
		Vector4(5.5, 19.8, 0.32, 0.6), Vector4(6.1, 27.1, 0.38, 0.65),
		Vector4(6.3, 38.8, 0.4, 0.65), Vector4(7.7, 47.4, 0.48, 0.8),
		Vector4(6.8, 53.8, 0.48, 0.75), Vector4(4.4, 57.9, 0.45, 0.65),
		Vector4(7.0, 61.2, 0.55, 0.85), Vector4(1.4, 62.4, 0.25, 1.1),
		Vector4(13.8, 62.5, 0.25, 1.25),
	]:
		_lbox(unit.x, unit.y, unit.z, unit.z, roof_y, roof_y + unit.w, zinc)
	_lbox(10.7, 53.7, 1.05, 0.72, roof_y, roof_y + 0.66, zinc)
	_lbox(5.8, 59.1, 1.35, 0.45, roof_y, roof_y + 0.55, zinc.darkened(0.13))

	_collide(outline)
	_collide(wing)
	_ncs_facades(PackedVector2Array([outline[4], outline[5], outline[6], outline[1]]), upper, wall)
	_g = wing_ground
	var wing_width := kit_front_out(wing[0], wing[1], _out(wing, wing[0], wing[1]))
	kit_night("office_rows", 3.6)
	var wing_bays := kit_rhythm(0.2, wing_width - 0.2, [-3.5, 1.0, 1.0, 1.0, -1.5])
	kit_casements(wing_bays, [_g + 1.38], 1.15, 0.59, Color("#f2f0e6"), Color("#4b5864"), Bars.NONE, false)


## Two long faces and the short ends have different window groups under the ceramic frieze.
func _ncs_facades(lower: PackedVector2Array, upper: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#f2f0e6")
	var glass := Color("#4b5864")
	var end_bays := [[-1.4, 1.0, 1.0, -1.1], [], [-1.2, 1.0, 1.0, 1.0, 1.0, -1.2], []]
	for edge in 4:
		var next := (edge + 1) % 4
		var width := kit_front_out(upper[edge], upper[next], _out(upper, upper[edge], upper[next]))
		kit_night("office_rows", 11.1)
		_ncs_frieze(width, 8 if edge % 2 == 1 else 2)
		kit_shade(0.12, width - 0.12, _g + 9.94, 0.14, wall)
		if edge % 2 == 1:
			# The upper storey is a long narrow ribbon between the end piers.
			var bands := kit_rhythm(0.1, width - 0.1, [-1.05, 8.5, -1.2])
			var half_span := (width - 0.2) * 0.5 * 8.5 / 10.75
			if edge == 1:
				kit_ribbon(bands[0] - half_span, bands[0] + half_span, _g + 7.42, 2.16,
						half_span * 2.0 / 36.0, frame.darkened(0.22), glass.darkened(0.1))
			else:
				# Narrow joints keep the three office runs reading as one ribbon in daylight.
				var start := _w(bands[0] - half_span, 0.0)
				var along := _a
				var span := 2.0 * half_span / 3.0
				for suite in 3:
					kit_front(start + along * (suite * span), start + along * ((suite + 1) * span))
					kit_night("office_rows", 11.1)
					kit_ribbon(0.08, span - 0.08, _g + 7.42, 2.16,
							(span - 0.16) / 12.0, frame.darkened(0.22), glass.darkened(0.1))
		else:
			kit_casements(kit_rhythm(0.15, width - 0.15, end_bays[edge]), [_g + 7.47],
					2.03, 0.82, frame, glass, Bars.MULLION, false)

		width = kit_front_out(lower[edge], lower[next], _out(lower, lower[edge], lower[next]))
		kit_night("office_rows", 11.1)
		match edge:
			1:
				# Nine punched window groups of six lights, from the southeast end by the wing.
				var rhythm := [-1.05, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, -1.05]
				_kquad(5.9, width - 5.9, _g + 3.97, _g + 6.66, 0.033, Color("#e6e1d6"))
				var start := _o
				var along := _a
				var half_span := (width - 0.4) * 0.44 / 11.1
				for u: float in kit_rhythm(0.2, width - 0.2, rhythm):
					# Each punched group is its own suite. After hours only a few stay occupied.
					kit_front(start + along * (u - half_span), start + along * (u + half_span))
					kit_night("office_rows", 11.1)
					kit_face(0.032)
					kit_ribbon(0.0, 2.0 * half_span, _g + 4.77, 1.54, half_span / 3.0, frame, glass)
				kit_front(start, start + along * width)
				kit_night("office_rows", 11.1)
				kit_face(0.032)
				kit_shade(5.9, width - 5.9, _g + 6.63, 0.23, wall)
				kit_face(0.0)
				var door := width * 0.22
				var lower_bays := kit_rhythm(0.3, width - 0.3, [1.0, -2.0, 1.5, 1.6, -1.35, 1.65, 1.7, 1.6, 1.0])
				kit_casements(lower_bays, [_g + 1.12], 1.20, 0.74, frame, glass, Bars.NONE, false)
				_kquad(door - 1.48, door + 1.48, _g + 0.12, _g + 2.94, 0.065, frame.darkened(0.34))
				kit_lobby(door - 1.33, door + 1.33, 2.83, Color("#837766"))
				_kquad(door - 0.045, door + 0.045, _g + 0.22, _g + 2.83, 0.15, frame)
				kit_canopy(door, _g + 3.02, 1.65, 1.15, Color("#635c55"), wall)
				var plinth := wall.darkened(0.25)
				_kquad(0.14, door - 1.5, _g + 0.03, _g + 0.23, 0.063, plinth)
				_kquad(door + 1.5, width - 0.14, _g + 0.03, _g + 0.23, 0.063, plinth)
			3:
				kit_shade(3.2, width - 3.2, _g + 6.75, 0.16, wall)
				var groups := [8, 9, 9]
				var rhythm := [-1.4]
				for count: int in groups:
					for i in count:
						rhythm.append(1.0)
				rhythm.append(-1.4)
				var all_bays := kit_rhythm(0.18, width - 0.18, rhythm)
				var start := _o
				var along := _a
				var first := 0
				for count: int in groups:
					var origin := all_bays[first]
					kit_front(start + along * origin, start + along * all_bays[first + count - 1])
					kit_night("office_rows", 11.1)
					var local_bays: Array[float] = []
					for i in count:
						local_bays.append(all_bays[first + i] - origin)
					kit_panes(local_bays, [_g + 4.55], 1.22, 1.16, glass, 0.08)
					first += count
			2:
				kit_casements(kit_rhythm(0.2, width - 0.2, [-2.0, 1.0, 1.0, 1.0, -1.0]),
						[_g + 4.25], 1.12, 0.58, frame, glass, Bars.NONE, false)


## The wraparound ceramic band uses raised angular figures and alternating fired-clay panels.
func _ncs_frieze(width: float, groups: int) -> void:
	var accent := Color("#78534b")
	_kquad(0.04, width - 0.04, _g + 9.98, _g + 10.71, 0.038, accent)
	for i in groups:
		var span := (width - 0.3) / float(groups)
		var u := 0.15 + span * (i + 0.5)
		var clay := accent.lerp(Color("#bc8a6b"), 0.44 if i % 2 == 0 else 0.66)
		_kquad(u - span * 0.44, u + span * 0.46, _g + 10.06, _g + 10.62, 0.066, clay)
		var stride := span * 0.22
		_ktri(u - stride, _g + 10.11, u + stride, _g + 10.16,
				u + stride * 0.18, _g + 10.57, 0.093, accent.darkened(0.2))
		_ktri(u - stride * 0.62, _g + 10.55, u + stride * 0.5, _g + 10.38,
				u + stride * 0.74, _g + 10.61, 0.117, Color("#d0a184"))


# --- Okrzei and Szpital Praski, row 44 -------------------------------------------------------

const REZ_SYMFONIA_WALL := Color("#d7d8d3")
const REZ_SYMFONIA_BRICK := Color("#a7624c")
const REZ_SYMFONIA_FRAME := Color("#4b4039")
const REZ_SYMFONIA_GLASS := Color("#657984")
const REZ_SYMFONIA_RAIL := Color("#4c555b")
const SYMFONIA_WALL := Color("#a16961")
const SYMFONIA_CONCRETE := Color("#d8d7ce")
const SYMFONIA_FRAME := Color("#929b9e")
const SYMFONIA_GLASS := Color("#546a7b")
const DIALIZ_WALL := Color("#dedbd2")
const DIALIZ_PLINTH := Color("#999b9d")
const DIALIZ_FRAME := Color("#f3f0e8")
const DIALIZ_STONE := Color("#b6ad9c")
const DIALIZ_GLASS := Color("#536676")

## The two Symfonia wings share a court. Each named outline owns its own OSM shell and LoD2 run.
func _find_okrzei44() -> void:
	for entry: Array in [
		["rez_symfonia", "Rezydencja Symfonia"],
		["symfonia", "Symfonia"],
		["stacja_dializ", "Stacja Dializ"],
	]:
		_add_site(entry[0], [_landmark(entry[1])])


## Okrzei 23: two pale residential ranges, a lower shoulder and the retained mill plinth.
func _build_rez_symfonia(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_o = outline[0]
	_a = (outline[1] - _o).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(outline)
	_mode = M_STONE
	var wall := REZ_SYMFONIA_WALL
	var deck := Color("#5c6168")
	var plant_deck := Color("#747b84")
	var mill := REZ_SYMFONIA_BRICK
	var ground := _g - 0.65
	var plinth := _g + 5.1
	var roof := _g + 23.5
	var shoulder := _g + 17.7
	# Keep the original surveyed corners at the shared office wall and the east forecourt.
	var main := PackedVector2Array([
		_w(7.3, 0.0), outline[1], outline[5], outline[6], outline[7],
		outline[10], outline[11], outline[12], _w(7.3, 13.7),
	])
	var west := PackedVector2Array([outline[0], main[0], main[-1], outline[15]])
	_prism(_simplify(outline, 0.16), ground, plinth, wall.darkened(0.11), deck)
	_prism(main, plinth, roof, wall, deck)
	_prism(west, plinth, shoulder, wall, deck)
	# The preserved masonry projects a little on both sides of the Okrzei corner.
	var brick := _lpoly([[19.4, 13.4], [41.9, 13.4], [42.12, 8.0], [42.12, 13.86], [19.4, 14.0]])
	_prism(brick, ground, plinth + 0.08, mill, deck)
	_lbox(33.4, 0.0, 4.2, 2.9, roof, _g + 26.4, wall, M_STONE, plant_deck)
	_lbox(9.35, 8.1, 1.7, 3.7, roof, _g + 24.8, wall, M_STONE, plant_deck)
	_lbox(33.5, -17.2, 2.5, 2.0, roof, _g + 24.9, wall, M_STONE, plant_deck)
	for unit: Vector2 in [Vector2(4.7, 7.3), Vector2(16.7, 8.6), Vector2(22.5, 3.1),
			Vector2(32.8, -8.2), Vector2(36.1, -10.5)]:
		var deck_y := shoulder if unit.x < 7.3 else roof
		_lbox(unit.x, unit.y, 0.48, 0.36, deck_y, deck_y + 0.45, deck.lightened(0.21))
	_rez_symfonia_fronts(main, west, brick, outline)
	_collide(outline)


## The two street fronts share the 3.02 m floor spacing. The west shoulder ends two rows early.
func _rez_symfonia_fronts(main: PackedVector2Array, west: PackedVector2Array,
		brick: PackedVector2Array, outline: PackedVector2Array) -> void:
	kit_front(west[3], west[2])
	_rez_symfonia_storeys([1.75, 1.25], [0, 1], 4, 17.7, 1.02)
	kit_front(main[8], main[7])
	_rez_symfonia_storeys([-0.5, 1, 2, 0.8, 2, 0.8, 2], [1, 3, 5], 6, 23.5, 1.54)
	var width := kit_front(main[7], main[6])
	kit_night("flats_warm", 23.5)
	kit_flat(6.0)
	kit_casements(kit_rhythm(0.68, width - 0.30, [0.9, 0.85]),
			[_g + 6.42, _g + 9.44, _g + 12.46, _g + 15.48, _g + 18.50, _g + 21.52],
			1.30, 0.48, REZ_SYMFONIA_FRAME, REZ_SYMFONIA_GLASS, Bars.NONE, false)
	kit_front(main[5], main[3])
	kit_face(0.08)
	_rez_symfonia_storeys([2, 0.7, 0.7, 2, 0.7, 0.7, 1.25], [0, 3, 6], 6, 23.5, 1.56)
	var base_width := _front_w
	for u: float in kit_rhythm(0.68, base_width - 0.45, [-0.6, 1, 1, 1, 1, -0.5]):
		kit_shopfront(u, _g + 0.35, _g + 3.36, 2.05, REZ_SYMFONIA_FRAME,
				REZ_SYMFONIA_GLASS, REZ_SYMFONIA_WALL.darkened(0.22))
	kit_shade(0.5, base_width - 0.4, _g + 4.45, 0.23, REZ_SYMFONIA_WALL)

	# Old mill wall and glazed approach occupy separate stretches of the ground facade.
	width = kit_front(brick[4], brick[3])
	var mortar := REZ_SYMFONIA_BRICK.lightened(0.23)
	var mill_bays := kit_rhythm(0.6, width - 0.60, [1, 1, 1, 1, 1, 1])
	for u: float in mill_bays:
		kit_tenement_window(u, _g + 1.08, 2.15, 0.61, REZ_SYMFONIA_FRAME,
				mortar, Head.ARCH, REZ_SYMFONIA_GLASS, Bars.MULLION)
	kit_panes(mill_bays, [_g + 0.24], 0.58, 0.38, REZ_SYMFONIA_FRAME, 0.05, false)
	kit_ledge(0.16, width - 0.16, _g + 4.80, 0.18, mortar, 0.15)
	width = kit_front(west[3], outline[12])
	kit_face(0.08)
	kit_night("retail_podium")
	kit_shopfront(3.30, _g + 0.37, _g + 3.18, 2.34, REZ_SYMFONIA_FRAME,
			REZ_SYMFONIA_GLASS, REZ_SYMFONIA_WALL.darkened(0.22))
	kit_gateway(14.95, _g + 0.1, 2.95, 1.63, REZ_SYMFONIA_FRAME, false)
	kit_lobby(13.63, 16.27, 2.93, Color("#b8a488"))
	kit_canopy(14.95, _g + 3.90, 2.0, 1.14, REZ_SYMFONIA_FRAME, REZ_SYMFONIA_WALL)

	# The two inner faces look into the common court. Light surfaces and smaller panes.
	width = kit_front(main[1], main[0])
	kit_night("flats_warm", 23.5)
	kit_flat(6.0)
	var rows := [_g + 6.32, _g + 9.34, _g + 12.36, _g + 15.38, _g + 18.4, _g + 21.42]
	kit_panes(_spread(0.7, width - 3.2, 5), rows, 1.23, 1.49, REZ_SYMFONIA_GLASS)
	kit_stair_strip(width - 1.4, _g + 2.9, _g + 22.9, 0.45,
			REZ_SYMFONIA_FRAME, Color("#92918b"), 2.84)
	kit_crown_band(_g + 6.01, _g + 6.73, Color("#ab9f8e"), width - 1.76, width - 1.04)
	width = kit_front(main[2], main[1])
	kit_night("flats_warm", 23.5)
	kit_flat(6.0)
	kit_panes(_spread(0.6, width - 0.6, 6), rows, 1.25, 1.49, REZ_SYMFONIA_GLASS)


## Each index names a balcony stack in the street rhythm. Narrow bays are punched windows.
func _rez_symfonia_storeys(rhythm: Array, stacks: Array, floors: int, top: float, balcony_half: float) -> void:
	kit_night("flats_warm", top)
	kit_flat(6.0)
	var width := _front_w
	var face := _face
	var bays := kit_rhythm(0.34, width - 0.34, rhythm)
	for floor_i in floors:
		var landing := _g + 5.36 + floor_i * 3.02
		for i in bays.size():
			var u := bays[i]
			if i in stacks:
				var hw := minf(balcony_half, minf(u - 0.29, width - u - 0.29))
				kit_lesenes(u - hw * 0.70, u + hw * 0.70, landing + 0.09, landing + 2.34,
						1, REZ_SYMFONIA_BRICK, hw * 1.40)
				kit_casement(u, landing + 0.12, 2.24, hw * 0.68, REZ_SYMFONIA_FRAME,
						REZ_SYMFONIA_GLASS, Bars.MULLION, false)
				kit_balcony_run(u - hw, u + hw, landing, Rail.SCREEN, REZ_SYMFONIA_RAIL,
						REZ_SYMFONIA_WALL.lightened(0.20), 1.14, REZ_SYMFONIA_WALL)
				kit_face(face + 1.16)
				kit_lesenes(u - hw + 0.08, u + hw - 0.08, landing + 0.16, landing + 0.97,
						4, REZ_SYMFONIA_RAIL.darkened(0.28), 0.045)
				kit_face(face)
			else:
				kit_casement(u, landing + 0.84, 1.35, 0.53, REZ_SYMFONIA_FRAME,
						REZ_SYMFONIA_GLASS, Bars.NONE, true)
	kit_shade(0.16, width - 0.16, _g + top - 0.13, 0.20, REZ_SYMFONIA_WALL)
	kit_ledge(0.09, width - 0.09, _g + top - 0.11, 0.11, REZ_SYMFONIA_WALL.lightened(0.23), 0.09)


## Kłopotowskiego 22: a lower western end and a long pale setback behind the office facade.
func _build_symfonia(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_o = outline[0]
	_a = (outline[3] - outline[2]).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(outline)
	_mode = M_STONE
	var wall := SYMFONIA_WALL
	var concrete := SYMFONIA_CONCRETE
	var deck := Color("#595f67")
	var upper_deck := Color("#737b85")
	var shoulder := _g + 19.9
	var roof := _g + 23.5
	var north_break := _w(7.2, -0.44)
	var court_break := _w(7.2, 15.75)
	var main := PackedVector2Array([
		north_break, outline[3], outline[4], outline[5], outline[6],
		outline[7], outline[9], court_break,
	])
	var west := PackedVector2Array([outline[11], north_break, court_break, outline[10]])
	_prism(west, _g - 0.65, shoulder, wall, deck)
	_prism(main, _g - 0.65, roof, wall, deck)
	_prism(_lrect(Rect2(0.15, 5.0, 7.05, 10.35)), shoulder, roof, concrete, deck)
	_lbox(24.0, 8.75, 12.0, 4.25, roof, _g + 26.7, concrete, M_STONE, upper_deck)
	_lbox(8.85, 12.5, 1.55, 2.6, roof, _g + 25.5, concrete, M_STONE, upper_deck)
	for unit: Vector2 in [Vector2(15.6, 8.1), Vector2(17.1, 8.1), Vector2(26.3, 8.4)]:
		_lbox(unit.x, unit.y, 0.52, 0.41, _g + 26.7, _g + 27.16, upper_deck.lightened(0.22))
	_symfonia_fronts(main, west)
	_collide(outline)


## Kłopotowskiego's wide bands wrap a shorter east face. A blank west shoulder breaks the rows.
func _symfonia_fronts(main: PackedVector2Array, west: PackedVector2Array) -> void:
	var width := kit_front(main[1], main[0])
	kit_night("office_rows", 23.5)
	# From the east looking back toward the west. The dark pier separates the two groups.
	var rhythm := [1.3, 1.1, 1, 1, 1, -0.55, 1, 1, 1.1, 1.1, 1, 1]
	var bays := kit_rhythm(0.55, width - 0.48, rhythm)
	var bay_widths := [1.3, 1.1, 1, 1, 1, 1, 1, 1.1, 1.1, 1, 1]
	var module := (width - 1.03) / 12.15
	for floor_i in 5:
		var sill := _g + 5.05 + 3.57 * floor_i
		for i in bays.size():
			var half := 0.47 * module * float(bay_widths[i]) - 0.08
			kit_ribbon(bays[i] - half, bays[i] + half, sill, 1.82, 1.17,
					SYMFONIA_FRAME, SYMFONIA_GLASS)
		kit_shade(0.30, width - 0.23, sill - 0.19, 0.13, SYMFONIA_WALL)
		kit_ledge(0.34, width - 0.30, sill - 0.13, 0.10, SYMFONIA_FRAME, 0.13)
	kit_shade(0.20, width - 0.20, _g + 23.37, 0.22, SYMFONIA_WALL)
	kit_ledge(0.25, width - 0.25, _g + 3.82, 0.25, SYMFONIA_CONCRETE, 0.16)
	for u: float in [bays[0], bays[1], bays[3]]:
		kit_shopfront(u, _g + 0.25, _g + 2.92, 0.96, SYMFONIA_FRAME, SYMFONIA_GLASS, SYMFONIA_CONCRETE)
	var door := width - 4.10
	kit_gateway(door, _g + 0.1, 2.74, 1.32, SYMFONIA_FRAME, false)
	kit_lobby(door - 1.06, door + 1.06, 2.85, Color("#b1a28e"), true)
	kit_canopy(door, _g + 3.70, 1.82, 1.19, SYMFONIA_CONCRETE, SYMFONIA_WALL)

	width = kit_front(main[2], main[1])
	kit_night("office_rows", 23.5)
	var east := kit_rhythm(0.45, width - 0.55, [-0.65, 1.25, 1.25, -0.5, 0.8])
	for i in 5:
		var sill := _g + 5.02 + i * 3.57
		for j in east.size():
			var half := 0.81 if j == 2 else 1.29
			kit_ribbon(east[j] - half, east[j] + half, sill, 2.08, 1.26,
					SYMFONIA_FRAME, SYMFONIA_GLASS)
	kit_shopfront(east[0], _g + 0.24, _g + 3.06, 1.19, SYMFONIA_FRAME, SYMFONIA_GLASS, SYMFONIA_CONCRETE)
	kit_shopfront(east[1], _g + 0.24, _g + 3.06, 1.19, SYMFONIA_FRAME, SYMFONIA_GLASS, SYMFONIA_CONCRETE)
	kit_shade(0.18, width - 0.18, _g + 23.34, 0.18, SYMFONIA_WALL)

	width = kit_front(main[7], main[6])
	kit_night("office_rows", 23.5)
	kit_lesenes(0.14, width - 0.14, _g + 4.2, _g + 23.22, 1,
			SYMFONIA_CONCRETE, width - 0.28)
	kit_casements(_spread(0.8, width - 0.8, 3), [_g + 5.5, _g + 9.07, _g + 12.64, _g + 16.21, _g + 19.78],
			1.75, 0.72, SYMFONIA_FRAME, SYMFONIA_GLASS, Bars.NONE, false)
	width = kit_front(west[3], west[2])
	kit_night("office_rows", 19.9)
	kit_stair_strip(width * 0.59, _g + 1.10, _g + 19.05, 0.72, SYMFONIA_FRAME, Color("#8e9295"), 3.0)
	width = kit_front(west[0], west[3])
	kit_night("office_rows", 19.9)
	kit_casements(kit_rhythm(0.60, width - 0.45, [-3.6, 1, 1, -0.7]),
			[_g + 5.5, _g + 9.07, _g + 12.64, _g + 16.21], 1.63, 0.60,
			SYMFONIA_FRAME, SYMFONIA_GLASS, Bars.MULLION, false)


## Building F: low wings with terracotta roofs under the rotated corner entrance gable.
func _build_stacja_dializ(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var wall := DIALIZ_WALL
	var plinth := DIALIZ_PLINTH
	var clay := Color("#a84f3f")
	var eave := _g + 6.8
	# The narrow north spur is below the wing eaves, near the separate red-roofed outbuilding.
	var spur := _simplify(outline.slice(17, 23), 0.27)
	var ring := _simplify(outline.slice(0, 18) + outline.slice(22), 0.62)
	_prism(ring, _g - 0.65, _g + 1.45, plinth, Color.TRANSPARENT)
	_prism(ring, _g + 1.45, eave, wall, clay.darkened(0.18))
	_prism(spur, _g - 0.65, _g + 3.8, wall, Color("#625e58"))

	# The low ranges follow the hospital wings. The short cross-gable faces Jasińskiego.
	_o = outline[14]
	_a = Vector2(0.585, 0.811).normalized()
	_b = Vector2(-_a.y, _a.x)
	_hip(6.1, -7.5, 6.35, 7.6, eave, 4.5, clay)
	_hip(14.1, -3.6, 6.25, 4.5, eave, 2.7, clay)
	_hip(28.5, 9.2, 5.7, 5.7, eave, 2.7, clay)
	_hip(24.4, 18.0, 12.35, 4.3, eave, 3.3, clay)
	kit_chimney(6.2, -8.0, _g + 10.74, 1.55, DIALIZ_WALL, 0.86)
	kit_chimney(15.9, -4.1, _g + 8.78, 1.44, DIALIZ_WALL, 0.80)
	kit_chimney(26.9, 18.0, _g + 9.63, 1.48, DIALIZ_WALL, 0.87)
	var wing_axis := _a
	_a = _b
	_b = -wing_axis
	var pharmacy := _lrect(Rect2(9.0, -37.5, 10.0, 8.7))
	_prism(pharmacy, eave - 0.35, eave + 0.5, wall, Color.TRANSPARENT)
	_gable(19.0, 9.0, -33.15, 4.35, eave + 0.5, 4.1, wall, clay)
	var pharmacy_a := _w(19.0, -28.8)
	var pharmacy_b := _w(19.0, -37.5)

	# The tall entrance is skew to both lower ranges. Its broad ridge crosses the corner.
	_o = Vector2(423.3, -1883.15)
	_a = (Vector2(440.05, -1880.45) - _o).normalized()
	_b = Vector2(-_a.y, _a.x)
	var hall := _lrect(Rect2(0.0, -4.25, 16.85, 8.5))
	var hall_eave := _g + 12.1
	_prism(hall, _g - 0.65, hall_eave, wall, Color.TRANSPARENT)
	_gable(16.85, 0.0, 0.0, 4.25, hall_eave, 3.0, wall, clay)
	kit_chimney(7.95, -1.95, _g + 13.51, 1.25, DIALIZ_WALL, 0.79)
	var hall_front_a := _w(16.85, 4.25)
	var hall_front_b := _w(16.85, -4.25)
	_dializ_entrance(hall_front_a, hall_front_b)
	_dializ_wing_fronts(outline, ring, pharmacy_a, pharmacy_b)
	_collide(outline)


## The formal corner entrance has a red double door, a tall transom and blind arched niches.
func _dializ_entrance(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark")
	var door := kit_rhythm(0.15, width - 0.15, [-1, 1.5, -1])[0]
	for u: float in [1.11, width - 1.11]:
		kit_gateway(u, _g + 6.77, 1.42, 0.49, DIALIZ_STONE.lightened(0.18))
	kit_lesenes(2.04, width - 2.04, _g + 1.51, _g + 10.35, 2, DIALIZ_STONE, 0.42)
	kit_door(door, _g + 1.46, 2.70, 1.33, DIALIZ_STONE, Color("#80312e"))
	kit_casement(door, _g + 4.66, 3.84, 1.16, DIALIZ_FRAME, DIALIZ_GLASS, Bars.CROSS, true)
	# The lobby is behind the door's two glazed leaves, above the external stair.
	var grade := _g
	_g += 2.02
	kit_lobby(door - 1.06, door - 0.085, 1.93, Color("#b6a18a"))
	kit_lobby(door + 0.085, door + 1.06, 1.93, Color("#b6a18a"))
	_g = grade
	kit_ledge(0.10, width - 0.10, _g + 10.52, 0.28, DIALIZ_STONE.lightened(0.30), 0.19)
	kit_ledge(0.02, width - 0.02, _g + 11.85, 0.25, DIALIZ_FRAME, 0.22)
	kit_pediment(door, 3.83, _g + 12.16, 2.68, DIALIZ_FRAME, DIALIZ_WALL, 0.12,
			DIALIZ_STONE.lightened(0.43))
	var hole := _w(door, 0.23)
	_disc(Vector3(hole.x, _g + 13.12, hole.y), Vector3(_b.x, 0.0, _b.y), 0.30, 12, DIALIZ_STONE)
	hole = _w(door, 0.27)
	_disc(Vector3(hole.x, _g + 13.12, hole.y), Vector3(_b.x, 0.0, _b.y), 0.22, 12, DIALIZ_GLASS)
	for i in 5:
		_kbox(door - 1.83, door + 1.83, 0.018, 2.10 - 0.36 * i,
				_g + 0.15 + i * 0.26, _g + 0.41 + i * 0.26, DIALIZ_PLINTH.darkened(0.12))


## Short grouped stone bays on the streets and simpler openings toward the hospital yard.
func _dializ_wing_fronts(outline: PackedVector2Array, ring: PackedVector2Array,
		pharmacy_a: Vector2, pharmacy_b: Vector2) -> void:
	for side: Array in [
		[26, 27, [1, 1, -0.7, 1, -0.8]],
		[48, 49, [-0.6, 1, 1, -0.7, 1]],
		[56, 0, [-0.55, 1, 1, 1, -0.65]],
	]:
		var a := outline[int(side[0])]
		var b := outline[int(side[1])]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var bays := kit_rhythm(0.37, width - 0.37, side[2])
		var hw := 0.25 if width < 5.0 else 0.58
		if width < 5.0:
			kit_casements(bays, [_g + 3.04], 2.32, hw, DIALIZ_FRAME, DIALIZ_GLASS, Bars.MULLION, false)
		else:
			for u: float in bays:
				kit_tenement_window(u, _g + 3.04, 2.47, hw, DIALIZ_FRAME,
						DIALIZ_STONE, Head.LINTEL, DIALIZ_GLASS, Bars.CROSS)
		kit_panes(bays, [_g + 0.49], hw * 1.46, 0.72, DIALIZ_GLASS, 0.075, false)
		kit_ledge(0.09, width - 0.09, _g + 1.46, 0.14, DIALIZ_STONE, 0.11)
		kit_shade(0.07, width - 0.07, _g + 6.64, 0.17, DIALIZ_WALL)

	var width := kit_front(pharmacy_a, pharmacy_b)
	kit_ledge(0.06, width - 0.06, _g + 7.08, 0.21, DIALIZ_FRAME, 0.15)
	var hole := _w(width * 0.5, 0.08)
	_disc(Vector3(hole.x, _g + 8.72, hole.y), Vector3(_b.x, 0.0, _b.y), 0.29, 12, DIALIZ_STONE)
	hole = _w(width * 0.5, 0.12)
	_disc(Vector3(hole.x, _g + 8.72, hole.y), Vector3(_b.x, 0.0, _b.y), 0.21, 12, DIALIZ_GLASS)

	for edge: Vector2i in [Vector2i(2, 4), Vector2i(4, 5), Vector2i(7, 11),
			Vector2i(13, 14), Vector2i(14, 22), Vector2i(33, 34), Vector2i(52, 53), Vector2i(53, 54)]:
		var a := outline[edge.x]
		var b := outline[edge.y]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var cols := _spread(0.58, width - 0.58, maxi(1, roundi(width / 3.45)))
		kit_casements(cols, [_g + 3.13], 2.02, 0.55, DIALIZ_FRAME,
				DIALIZ_GLASS, Bars.MULLION, true)
		kit_panes(cols, [_g + 0.46], 0.91, 0.65, DIALIZ_GLASS, 0.05, false)
		kit_shade(0.05, width - 0.05, _g + 6.64, 0.12, DIALIZ_WALL)
# --- Pracownia Sztuk Plastycznych (docs/landmarks/specs/pracownia_sztuk.md) --------------------

const PSP_ORIGIN := Vector2(1792.1, -346.0)
const PSP_WALL := Color("#dfdfd8")
const PSP_DECK := Color("#666e7b")
const PSP_HIP := Color("#596474")
const PSP_ACCENT := Color("#4b5055")
const PSP_FRAME := Color("#23282e")
const PSP_GLASS := Color("#536876")


## The tall Finlandzka block and its lower garden wing share a footprint and roof datum.
func _build_pracownia_sztuk(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(PSP_ORIGIN, PSP_ORIGIN + Vector2.RIGHT)
	var office := _lpoly([[0, 0], [12.3, 0], [12.3, -3.9], [21.5, -3.9],
		[21.5, 0], [28.6, 0], [28.6, 13.4], [0, 13.4]])
	var footprint := _lpoly([[0, 0], [12.3, 0], [12.3, -3.9], [21.5, -3.9],
		[21.5, 0], [28.6, 0], [28.6, -6.7], [31.8, -6.7], [39.0, -3.0],
		[39.1, 19.3], [26.7, 19.3], [26.7, 13.4], [0, 13.4]])
	var wing_deck := _lpoly([[28.6, -6.7], [31.8, -6.7], [39.0, -3.0],
		[39.1, 19.3], [26.7, 19.3], [26.7, 13.4], [28.6, 13.4]])
	var wing_y := _g + 6.8
	var office_y := _g + 18.5
	var foot := _g - 0.65
	# Emit the full-height face first so the shared wall cutter leaves its surface continuous.
	_prism(office, foot, office_y, PSP_WALL, PSP_DECK)
	_prism(footprint, foot, wing_y, PSP_WALL, Color.TRANSPARENT)
	_cap(wing_deck, wing_y, PSP_DECK)
	_lbox(16.9, -1.05, 3.6, 2.25, office_y, _g + 20.55, PSP_WALL, M_STONE, PSP_DECK)
	_prism(_rect(18.5, 6.8, 6.5, 5.3), office_y, _g + 21.4, PSP_HIP.darkened(0.12),
			Color.TRANSPARENT)
	_hip(18.5, 6.8, 6.5, 5.3, _g + 21.4, 1.0, PSP_HIP)
	_lbox(8.9, 6.8, 3.0, 4.8, office_y, _g + 18.9, Color("#656366"))
	for at: Vector2 in [Vector2(33.1, 0.1), Vector2(36.9, 2.1), Vector2(32.8, 6.1),
			Vector2(36.6, 9.5), Vector2(32.7, 13.1)]:
		_lbox(at.x, at.y, 0.72, 0.52, wing_y, wing_y + 0.28, PSP_WALL, M_STONE, Color("#b7c3c8"))
	_psp_finlandzka(office)
	_psp_office_faces(office)
	_psp_garden_faces(wing_deck)
	_collide(footprint)


## Four office floors read as two pairs above the recessed street entrance.
func _psp_finlandzka(office: PackedVector2Array) -> void:
	var width := kit_front_out(office[0], office[7], Vector2.LEFT)
	kit_night("office_rows", 18.5)
	var fields := kit_rhythm(0.55, width - 0.55, [1.2, -0.4, 1.2])
	for u: float in fields:
		for pair: Vector2 in [Vector2(3.85, 10.8), Vector2(11.11, 18.12)]:
			# A pair of lights is one office bay, with a dark mullion across its shared glass.
			kit_curtain(u - 2.35, u + 2.35, _g + pair.x, _g + pair.y, 4.7, 3.5,
					PSP_GLASS.darkened(0.12), PSP_ACCENT.darkened(0.17), PSP_FRAME)
			kit_face(0.08)
			kit_lesenes(u - 0.05, u + 0.05, _g + pair.x, _g + pair.y, 1, PSP_FRAME, 0.10)
			kit_face(0.0)
	kit_ledge(0.05, width - 0.05, _g + 10.84, 0.24, PSP_WALL, 0.13)
	kit_lesenes(width * 0.5 - 0.24, width * 0.5 + 0.24, _g + 3.88, _g + 10.74, 1, PSP_ACCENT, 0.48)
	kit_lesenes(width * 0.5 - 0.24, width * 0.5 + 0.24, _g + 11.15, _g + 18.07, 1, PSP_ACCENT, 0.48)
	kit_ledge(0.12, width - 0.12, _g - 0.18, 0.37, PSP_ACCENT, 0.10)
	var door := fields[1]
	kit_shopfront(fields[0], _g + 0.20, _g + 2.94, 2.30, PSP_FRAME, PSP_GLASS, PSP_ACCENT)
	kit_lobby(door - 1.22, door + 1.22, 2.90, Color("#96826d"))
	kit_face(0.16)
	kit_lesenes(door - 1.48, door + 1.48, _g + 0.10, _g + 2.98, 3, PSP_FRAME, 0.16)
	kit_face(0.0)
	kit_canopy(door, _g + 3.02, 1.88, 1.04, PSP_ACCENT, PSP_WALL)


## Four punched bays on the driveway, a narrow corner slit and a sheltered return.
func _psp_office_faces(office: PackedVector2Array) -> void:
	var width := kit_front_out(office[7], office[6], Vector2.DOWN)
	kit_night("office_rows", 18.5)
	var bays := kit_rhythm(1.0, width - 0.8, [-0.7, 1, 1, 1, 1])
	kit_casements(bays, [_g + 0.63, _g + 4.48, _g + 8.11, _g + 11.79, _g + 15.45],
			2.38, 1.29, PSP_FRAME, PSP_GLASS, Bars.MULLION, true, Color.TRANSPARENT,
			[Vector2i(3, 0)])
	kit_casements([2.92], [_g + 0.48, _g + 4.48], 2.10, 0.48, PSP_FRAME, PSP_GLASS, Bars.NONE, false)
	kit_shade(0.08, width - 0.08, _g + 10.96, 0.12, PSP_WALL)
	kit_shade(0.08, width - 0.08, _g + 18.41, 0.20, PSP_WALL)

	width = kit_front_out(office[1], office[0], Vector2.UP)
	kit_night("office_rows", 18.5)
	bays = kit_rhythm(0.56, width - 0.56, [-1.65, 1.0, -0.55])
	kit_casements(bays, [_g + 4.48, _g + 8.11, _g + 11.79, _g + 15.45],
			2.25, 0.96, PSP_FRAME, PSP_GLASS, Bars.MULLION, false)
	kit_front_out(office[5], office[6], Vector2.RIGHT)
	kit_lesenes(6.12, 6.36, _g + 6.82, _g + 12.72, 1, PSP_ACCENT, 0.17)
	kit_lesenes(6.48, 6.72, _g + 12.72, _g + 18.45, 1, PSP_ACCENT, 0.17)


## The wing is mostly opaque at its garden end, with two lights in the stack by the tall block.
func _psp_garden_faces(deck: PackedVector2Array) -> void:
	var width := kit_front_out(deck[4], deck[3], Vector2.DOWN)
	kit_night("office_rows", 6.8)
	var bays := kit_rhythm(0.35, width - 0.45, [1.0, -2.55])
	kit_casements(bays, [_g + 0.88, _g + 3.84], 1.82, 0.79, PSP_FRAME, PSP_GLASS, Bars.MULLION, false)
	kit_shade(0.10, width - 0.10, _g + 6.74, 0.20, PSP_WALL)
	width = kit_front_out(deck[2], deck[3], Vector2.RIGHT)
	kit_night("office_rows", 6.8)
	kit_panes(kit_rhythm(0.4, width - 0.4, [-1, 1, 1, -2, 1, 1, -1]),
			[_g + 1.0, _g + 3.94], 1.46, 1.56, PSP_GLASS)


# --- Komora Wodna (docs/landmarks/specs/usc_praga.md) -----------------------------------------

const USC_ORIGIN := Vector2(235.8, -1636.5)
const USC_AXIS := Vector2(0.8255, -0.5645)
const USC_WALL := Color("#ddd6c6")
const USC_DECK := Color("#67686b")
const USC_COPPER := Color("#78956d")
const USC_BASE := Color("#908370")
const USC_FRAME := Color("#514238")
const USC_GLASS := Color("#4b5354")
const USC_AMBER := Color("#d78b46")


## The taller gabled hall projects beyond the two flat-roofed colonnades.
func _build_usc_praga(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	kit_front(USC_ORIGIN, USC_ORIGIN + USC_AXIS)
	var street_mid := _w(25.975, 9.8)
	_g = map.terrain_height(street_mid.x, street_mid.y)
	_mode = M_STONE
	var backing := _lpoly([[0, 0], [16.4, 0], [16.4, -6.24], [35.55, -6.24],
		[35.55, 0], [52.05, 0], [52.05, 6.5], [35.55, 6.5], [35.55, 9.8],
		[16.4, 9.8], [16.4, 6.5], [0, 6.5]])
	var roofline := _lpoly([[0, 0], [16.4, 0], [16.4, -6.24], [35.55, -6.24],
		[35.55, 0], [52.05, 0], [52.05, 9.2], [35.55, 9.2], [35.55, 9.8],
		[16.4, 9.8], [16.4, 8.9], [0, 8.9]])
	var soffit_y := _g + 5.85
	var deck_y := _g + 7.0
	var eave_y := _g + 9.4
	var foot := minf(_g, _ground_under(outline)) - 0.65
	var hall := _lrect(Rect2(16.4, -6.24, 19.15, 16.04))
	_prism(hall, foot, eave_y, USC_WALL, Color.TRANSPARENT)
	_prism(backing, foot, soffit_y, USC_WALL, Color.TRANSPARENT)
	_prism(roofline, soffit_y, deck_y, USC_WALL, Color.TRANSPARENT)
	_soffit(_lrect(Rect2(0.0, 6.5, 16.4, 2.4)), soffit_y, USC_WALL)
	_soffit(_lrect(Rect2(35.55, 6.5, 16.5, 2.7)), soffit_y, USC_WALL)

	var west_deck := _lpoly([[16.4, 0], [0, 0], [0, 8.9], [16.4, 8.9]])
	var east_deck := _lpoly([[35.55, 9.2], [52.05, 9.2], [52.05, 0], [35.55, 0]])
	for deck: PackedVector2Array in [west_deck, east_deck]:
		_cap(deck, deck_y, USC_DECK)
		# Three free sides. The fourth meets the higher hall.
		for i in range(3):
			var a := deck[i]
			var b := deck[i + 1]
			_wall(a, b, deck_y, deck_y + 0.32, _out(deck, a, b), USC_WALL)
	for start: float in [0.0, 35.55]:
		for i in 5:
			kit_chimney(start + 2.72 + 2.72 * i, 4.3, deck_y, 0.58, USC_DECK.lightened(0.12), 1.05)

	var depth := kit_front(_w(25.975, -6.24), street_mid)
	_gable(depth, 0.0, 0.0, 9.575, eave_y, 3.8, USC_WALL, USC_COPPER)
	_usc_entrance_hall(hall)
	_usc_wings(soffit_y)
	_usc_courtyard(hall)
	_collide(backing)


## Three tall arches between masonry piers, with a shallow entrance stair.
func _usc_entrance_hall(hall: PackedVector2Array) -> void:
	var width := kit_front_out(hall[3], hall[2], (hall[3] - hall[0]).normalized())
	kit_night("public_dark", 9.4)
	var axes := kit_rhythm(0.24, width - 0.24, [-0.35, 1, 1, 1, -0.35])
	var trim := USC_WALL.lightened(0.10)
	_kbox(0.55, width - 0.55, -0.04, 0.92, _g - 0.34, _g + 0.20, USC_BASE)
	_kbox(0.65, width - 0.65, -0.07, 0.53, _g + 0.20, _g + 0.37, USC_BASE.lightened(0.09))
	for u: float in axes:
		kit_gateway(u, _g + 0.38, 4.87, 1.81, trim)
		_kquad(u - 1.11, u + 1.11, _g + 0.39, _g + 3.62, 0.13, USC_FRAME)
		kit_panes([u], [_g + 0.47], 1.98, 3.05, USC_GLASS.darkened(0.32), 0.17, false)
		kit_face(0.19)
		kit_lesenes(u - 0.06, u + 0.06, _g + 0.40, _g + 3.61, 1, USC_FRAME, 0.12)
		kit_face(0.0)
		for side: float in [-1.0, 1.0]:
			var c := u + side * 1.57
			kit_face(0.10)
			kit_lesenes(c - 0.21, c + 0.21, _g + 0.40, _g + 5.24, 1, trim, 0.42)
			kit_ledge(c - 0.36, c + 0.36, _g + 5.16, 0.21, trim, 0.24)
		kit_face(0.0)
	kit_ledge(0.0, width, _g + 9.14, 0.24, trim, 0.23)
	kit_shade(0.10, width - 0.10, _g + 9.14, 0.17, USC_WALL)
	_usc_relief(width * 0.5)


## Low-relief silhouette of the chariot, Poseidon and the paired sea horses.
func _usc_relief(mid: float) -> void:
	var y := _g + 10.05
	var stone := USC_WALL.darkened(0.14)
	var lit := USC_WALL.lightened(0.11)
	_kquad(mid - 0.72, mid + 0.92, y, y + 0.38, 0.05, stone)
	_kquad(mid - 0.24, mid + 0.22, y + 0.32, y + 1.30, 0.09, lit)
	_kquad(mid + 0.30, mid + 0.38, y + 0.53, y + 1.66, 0.09, stone)
	_kquad(mid + 0.13, mid + 0.55, y + 1.54, y + 1.62, 0.13, stone)
	for side: float in [-1.0, 1.0]:
		_ktri(mid + side * 0.85, y + 0.08, mid + side * 3.6, y + 0.19,
				mid + side * 1.92, y + 0.69, 0.09, stone)
		_ktri(mid + side * 1.55, y + 0.43, mid + side * 2.87, y + 0.85,
				mid + side * 2.37, y + 1.07, 0.13, lit)
		_ktri(mid + side * 2.34, y + 0.83, mid + side * 3.05, y + 1.04,
				mid + side * 2.64, y + 1.36, 0.09, stone)
		_ktri(mid + side * 2.80, y - 0.02, mid + side * 5.1, y + 0.04,
				mid + side * 3.79, y + 0.35, 0.05, lit)


## Independent open galleries and the amber fixtures inside their overhangs.
func _usc_wings(soffit_y: float) -> void:
	kit_front(USC_ORIGIN, USC_ORIGIN + USC_AXIS)
	kit_night("public_dark", 7.0)
	for i in 2:
		var start := 0.0 if i == 0 else 35.55
		var end := 16.4 if i == 0 else 52.05
		var edge := 8.9 if i == 0 else 9.2
		kit_face(edge)
		kit_ledge(start + 0.03, end - 0.03, _g + 6.58, 0.24, USC_WALL.lightened(0.10), 0.16)
		_kbox(start + 0.06, end - 0.06, 6.46, edge - 0.01, _g - 0.58, _g + 0.30, USC_BASE)
		kit_colonnade(start + 0.82, end - 0.82, 6, edge - 0.72, _g + 0.30, soffit_y, USC_WALL, 0.36)
		kit_face(6.5)
		for u: float in kit_rhythm(start, end, [-0.28, 1, 1, 1, 1, 1, -0.28]):
			kit_gateway(u, _g + 0.72, 2.43, 0.70, USC_WALL.darkened(0.06))
			kit_panes([u], [_g + 0.81], 1.13, 2.24, USC_GLASS, 0.10, false)
			# The light falls onto a small patch of the backing stone beneath the soffit.
			_kquad(u - 0.44, u + 0.44, _g + 4.57, _g + 5.00, 6.54, USC_WALL, M_STONE + FLOOD_WARM)
			kit_edge_line(Vector2(u - 0.23, _g + 4.98), Vector2(u + 0.23, _g + 4.98), USC_AMBER, 0.10)

	var width := kit_front_out(USC_ORIGIN, USC_ORIGIN + Vector2(-USC_AXIS.y, USC_AXIS.x) * 6.5, -USC_AXIS)
	var niche := kit_rhythm(0.16, width - 0.16, [-0.55, 1, -0.55])[0]
	kit_gateway(niche, _g + 0.22, 2.80, 0.82, USC_WALL.darkened(0.10))
	_kquad(niche - 0.43, niche + 0.43, _g + 3.88, _g + 4.28, 0.07, USC_WALL, M_STONE + FLOOD_WARM)
	kit_edge_line(Vector2(niche - 0.26, _g + 4.21), Vector2(niche + 0.26, _g + 4.21), USC_AMBER, 0.12)


## A quieter two-storey rear gable and simple river-side wing windows.
func _usc_courtyard(hall: PackedVector2Array) -> void:
	var width := kit_front_out(hall[0], hall[1], (hall[0] - hall[3]).normalized())
	kit_night("public_dark", 9.4)
	var bays := kit_rhythm(1.25, width - 1.25, [1, 1, 1, 1, 1])
	kit_panes(bays, [_g + 0.98], 1.26, 2.13, USC_GLASS, 0.05, false)
	for u: float in bays:
		kit_tenement_window(u, _g + 5.18, 2.14, 0.67, USC_FRAME, USC_WALL.lightened(0.08),
				Head.HOOD, USC_GLASS, Bars.TEE)
	kit_ledge(0.07, width - 0.07, _g + 4.28, 0.20, USC_WALL.darkened(0.16), 0.14)
	kit_ledge(0.01, width - 0.01, _g + 9.14, 0.20, USC_WALL, 0.16)

	var rear_normal := Vector2(USC_AXIS.y, -USC_AXIS.x)
	for start: float in [0.0, 35.55]:
		var corner := USC_ORIGIN + USC_AXIS * start
		width = kit_front_out(corner, corner + USC_AXIS * 16.4, rear_normal)
		kit_night("public_dark", 7.0)
		bays = kit_rhythm(0.72, width - 0.72, [1, 1, 1, 1, 1])
		kit_panes(bays, [_g + 1.12, _g + 3.92], 1.10, 1.48, USC_GLASS, 0.05, false)


# --- Wisełka (docs/landmarks/specs/wiselka.md) ------------------------------------------------

const WISELKA_WALL := Color("#cccac2")
const WISELKA_ACCENT := Color("#746158")
const WISELKA_FRAME := Color("#3c454d")
const WISELKA_GLASS := Color("#5b707c")
const WISELKA_ROOF := Color("#606873")
const WISELKA_WING_ROOF := Color("#50575d")
const WISELKA_COPING := Color("#a9a89f")
const WISELKA_RIM := 7.95
const WISELKA_RIDGE := 7.75
const WISELKA_RIDGE_V := 5.35


## The named L contains a two-storey roadside bar and a low wing that steps into the garden.
func _build_wiselka(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(outline[0], outline[1])
	var upper := _lpoly([[0.0, 0.0], [34.17, 0.0], [34.09, 10.03], [12.21, 10.03],
			[12.8, 14.25], [0.33, 14.15], [0.55, 12.88], [-0.17, 12.81]])
	var wing := _lpoly([[0.33, 14.15], [12.8, 14.25], [12.87, 16.79], [12.3, 16.84],
			[12.38, 20.53], [11.75, 20.66], [11.83, 24.35], [11.27, 24.41],
			[11.28, 28.17], [10.78, 28.15], [10.81, 32.05], [-2.11, 32.18]])
	var rim := _g + WISELKA_RIM
	_prism(upper, _g - 0.7, rim - 0.22, WISELKA_WALL, Color.TRANSPARENT)
	_prism(upper, rim - 0.22, rim, WISELKA_COPING, Color.TRANSPARENT)
	_prism(wing, _g - 0.7, _g + 4.2, WISELKA_WALL, WISELKA_WING_ROOF)
	_wiselka_roof(upper)
	var plant := Color("#c4c3ba")
	_lbox(2.7, 9.7, 0.75, 0.85, _g + 7.45, _g + 8.45, plant)
	_lbox(7.4, 6.4, 0.80, 0.66, _g + 7.52, _g + 8.6, plant)
	for vent: Vector3 in [Vector3(14.1, 5.8, 0.45), Vector3(20.2, 5.5, 0.26),
			Vector3(25.8, 6.7, 0.22)]:
		kit_chimney(vent.x, vent.y, _g + WISELKA_RIDGE - 0.15, vent.z + 0.12,
				WISELKA_COPING, 0.55)
	_wiselka_fronts(upper, wing)
	_collide(outline)


## The membrane falls shallowly to each side within the coping of the stepped upper plan.
func _wiselka_roof(upper: PackedVector2Array) -> void:
	var rim := _g + WISELKA_RIM
	var inside := _ring_out(upper, -0.38)
	_strip(inside, upper, rim, WISELKA_COPING)
	for i in inside.size():
		var a := inside[i]
		var b := inside[(i + 1) % inside.size()]
		_wall(a, b, _g + 7.15, rim, -_out(inside, a, b), WISELKA_COPING)
	for side: Rect2 in [Rect2(-1.0, -1.0, 37.0, WISELKA_RIDGE_V + 1.0),
			Rect2(-1.0, WISELKA_RIDGE_V, 37.0, 10.0)]:
		var grade := 0.11 if side.position.y < 0.0 else -0.052
		var normal := Vector3(-_b.x * grade, 1.0, -_b.y * grade).normalized()
		for panel: PackedVector2Array in Geometry2D.intersect_polygons(inside, _lrect(side)):
			var corners := PackedVector3Array()
			for at in panel:
				var rise := (_local(at).y - WISELKA_RIDGE_V) * grade
				corners.append(Vector3(at.x, _g + WISELKA_RIDGE + rise, at.y))
			var indices := Geometry2D.triangulate_polygon(panel)
			var uv := Vector2(-1.0, -1.0)
			for i in range(0, indices.size(), 3):
				_tri(corners[indices[i]], corners[indices[i + 1]], corners[indices[i + 2]],
						normal, WISELKA_ROOF, uv, uv, uv, -1.0)


## The ramp face reads as a ribbon over paired casements. The paved approach meets the north end.
func _wiselka_fronts(upper: PackedVector2Array, wing: PackedVector2Array) -> void:
	var width := kit_front_out(upper[0], upper[1], _out(upper, upper[0], upper[1]))
	kit_night("hotel_grid")
	var groups := kit_rhythm(0.77, width - 0.77, [12, 12])
	var half_run := (width - 1.54) * 0.25 - 0.14
	kit_lesenes(0.55, width - 0.55, _g + 3.71, _g + 7.37, 1, WISELKA_ACCENT, width - 1.1)
	kit_face(0.04)
	for centre: float in groups:
		kit_ribbon(centre - half_run, centre + half_run, _g + 4.41, 2.69,
				half_run / 6.0, WISELKA_FRAME, WISELKA_GLASS)
	kit_face(0.0)
	var bays := kit_rhythm(0.82, width - 0.82, [1, 1, -0.55, 1, 1, 1, 1, -0.45, 1])
	kit_casements(bays, [_g + 0.84], 1.53, 0.78, WISELKA_FRAME, WISELKA_GLASS, Bars.NONE)
	kit_face(0.13)
	for bay: float in bays:
		kit_lesenes(bay, bay, _g + 0.84, _g + 2.23, 1, WISELKA_FRAME, 0.14)
	kit_face(0.0)
	kit_shade(0.16, width - 0.16, _g + 7.68, 0.18, WISELKA_WALL)
	kit_shade(0.16, width - 0.16, _g + 0.31, 0.26, WISELKA_WALL)

	width = kit_front_out(upper[7], upper[0], _out(upper, upper[7], upper[0]))
	kit_night("hotel_grid")
	bays = kit_rhythm(0.45, width - 0.45, [-0.5, 1, 1, -1.5])
	kit_casements(bays, [_g + 4.52], 1.45, 0.57, WISELKA_FRAME, WISELKA_GLASS, Bars.MULLION)
	var entry := kit_rhythm(0.45, width - 0.45, [-1, 1, -0.5])[0]
	kit_face(0.035)
	kit_gateway(entry, _g + 0.04, 2.34, 1.12, WISELKA_FRAME, false)
	kit_face(0.0)
	kit_lobby(entry - 1.01, entry + 1.01, 2.27, Color("#c5a879"))
	kit_canopy(entry, _g + 2.76, 1.91, 1.05, WISELKA_ACCENT, WISELKA_WALL)
	kit_lesenes(entry - 2.25, entry + 2.25, _g + 3.0, _g + 3.91, 1, WISELKA_ACCENT, 4.5)
	kit_face(0.04)
	kit_letters("NAD WISŁĄ", entry, _g + 3.09, 0.65, Color("#e0c99b"), M_LAMP)

	for i: int in [1, 3, 5, 7, 9]:
		width = kit_front_out(wing[i], wing[i + 1], _out(wing, wing[i], wing[i + 1]))
		kit_night("hotel_grid")
		kit_casement(width * 0.5, _g + 0.83, 1.52, 0.68, WISELKA_FRAME, WISELKA_GLASS, Bars.MULLION)
	width = kit_front_out(wing[11], wing[0], _out(wing, wing[11], wing[0]))
	kit_night("hotel_grid")
	kit_panes(_spread(1.0, width - 1.0, 3), [_g + 0.92], 1.28, 1.36, WISELKA_GLASS)


# --- Jagiellońska 5 and Kłopotowskiego 30: separate sites in the Praga row ------------------

const PRAGA_EXCHANGE_WALL := Color("#a79b6e")
const PRAGA_EXCHANGE_BASE := Color("#d0c3a6")
const PRAGA_EXCHANGE_ROOF := Color("#515866")
const PRAGA_EXCHANGE_FRAME := Color("#eeece1")
const PRAGA_EXCHANGE_GLASS := Color("#606b71")
const ROZYCKI_PLASTER := Color("#d2bba4")
const ROZYCKI_BRICK := Color("#a7826d")
const ROZYCKI_ZINC := Color("#71808c")
const ROZYCKI_WING_ROOF := Color("#555e66")
const ROZYCKI_TRIM := Color("#eee4d1")
const ROZYCKI_FRAME := Color("#6f5143")
const ROZYCKI_GLASS := Color("#5e646c")
const ROZYCKI_IRON := Color("#3c3c3d")


func _find_prokuratura_praga(ring: PackedVector2Array) -> void:
	if ring.size() < 3:
		return
	_add_site("prokuratura_praga", [ring])
	sites[-1]["replaces_photo_front"] = "b914"


func _build_prokuratura_praga(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_front(Vector2(908.6, -1733.1), Vector2(919.7, -1718.4))
	var shell := _lpoly([[-9.3, 0.0], [27.8, 0.1], [27.6, 15.4], [3.1, 15.6],
		[3.4, 17.2], [-5.1, 19.1]])
	var cap := _lpoly([[-2.3, 7.7], [22.4, 7.4], [22.3, 8.0], [7.0, 8.6],
		[2.7, 9.0], [-1.5, 9.0]])
	_prism(shell, _g - 0.8, _g + 1.8, PRAGA_EXCHANGE_BASE, Color.TRANSPARENT)
	_prism(shell, _g + 1.8, _g + 12.9, PRAGA_EXCHANGE_WALL, Color.TRANSPARENT)
	_frustum(shell, _g + 12.9, cap, _g + 15.9, PRAGA_EXCHANGE_ROOF, PRAGA_EXCHANGE_ROOF)
	for u: float in [0.8, 8.7, 17.5, 22.3]:
		_lbox(u, 8.4, 0.45, 0.55, _g + 15.4, _g + 16.7, PRAGA_EXCHANGE_BASE)
	for u: float in [1.7, 7.8, 16.4, 21.2]:
		kit_chimney(u, 5.0, _g + 14.62, 0.83, PRAGA_EXCHANGE_BASE, 0.47)
	_praga_exchange_fronts(shell)
	_collide(raw)


## Two limestone stair fields split the Jagiellońska face into punched window groups.
func _praga_exchange_fronts(shell: PackedVector2Array) -> void:
	var width := kit_front_out(shell[0], shell[1], _out(shell, shell[0], shell[1]))
	kit_night("public_dark", 12.9)
	var bays := kit_rhythm(1.0, width - 1.0, [1, 0.8, 1, 1, 1, 1, 0.8, 1])
	for i in bays.size():
		var u: float = bays[i]
		if i in [1, 6]:
			kit_lesenes(u, u, _g + 1.96, _g + 12.47, 1, PRAGA_EXCHANGE_BASE, 1.76)
			kit_face(0.065)
			kit_stair_strip(u, _g + 2.17, _g + 11.75, 0.44, PRAGA_EXCHANGE_FRAME,
					PRAGA_EXCHANGE_GLASS, 3.15)
			kit_face(0.0)
			continue
		kit_casements([u], [_g + 2.34, _g + 5.94, _g + 9.57], 2.11, 0.71,
				PRAGA_EXCHANGE_FRAME, PRAGA_EXCHANGE_GLASS, Bars.CROSS)
		if i != 4:
			kit_casement(u, _g + 0.37, 0.93, 0.61, PRAGA_EXCHANGE_FRAME,
					PRAGA_EXCHANGE_GLASS, Bars.MULLION, false)
	var door: float = bays[4]
	kit_gateway(door, _g + 0.09, 2.05, 0.87, PRAGA_EXCHANGE_BASE, false)
	kit_lobby(door - 0.71, door + 0.71, 2.02, Color("#c5ad8d"), true)
	kit_shade(0.06, width - 0.06, _g + 12.86, 0.32, PRAGA_EXCHANGE_WALL)
	for edge: int in [1, 5]:
		var a := shell[edge]
		var b := shell[(edge + 1) % shell.size()]
		width = kit_front_out(a, b, _out(shell, a, b))
		kit_night("public_dark", 12.9)
		bays = kit_rhythm(0.39, width - 0.39, [0.85, 1, 1, 0.85])
		kit_casements(bays, [_g + 2.34, _g + 5.94, _g + 9.57], 1.88, 0.59,
				PRAGA_EXCHANGE_FRAME, PRAGA_EXCHANGE_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 0.37], 0.92, 0.54, PRAGA_EXCHANGE_FRAME,
				PRAGA_EXCHANGE_GLASS, Bars.NONE, false)
		kit_shade(0.07, width - 0.07, _g + 12.86, 0.29, PRAGA_EXCHANGE_WALL)
	width = kit_front_out(shell[2], shell[3], _out(shell, shell[2], shell[3]))
	kit_night("public_dark", 12.9)
	kit_panes(_spread(0.48, width - 0.48, 6), [_g + 2.34, _g + 5.94, _g + 9.57],
			1.12, 1.83, PRAGA_EXCHANGE_GLASS)


func _find_kamienica_rozyckiego(main: PackedVector2Array) -> void:
	var east := _outline_at(Vector2(693.0, -1892.0))
	var stub := _outline_at(Vector2(680.0, -1869.0))
	if main.size() < 3 or east.is_empty() or stub.is_empty():
		return
	_add_site("kamienica_rozyckiego", [main, east, stub])


func _build_kamienica_rozyckiego(site: Dictionary) -> void:
	var zone: Array = site["zone"]
	var raw: PackedVector2Array = zone[0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_front(Vector2(658.3, -1890.9), Vector2(683.5, -1908.4))
	var front := _lpoly([[0.0, 0.0], [30.7, 0.0], [30.6, 12.35], [0.45, 12.0]])
	var front_roof := _lpoly([[0.6, 6.0], [29.9, 6.0], [29.9, 6.5], [0.7, 6.5]])
	# The street face was restored. The blank side wall and inner wings retain the brick colour.
	var front_eave := _g + 12.8
	for i in front.size():
		var a := front[i]
		var b := front[(i + 1) % front.size()]
		_wall(a, b, _g - 0.85, front_eave, _out(front, a, b),
				ROZYCKI_PLASTER if i == 0 else ROZYCKI_BRICK)
	_frustum(front, front_eave, front_roof, _g + 15.8, ROZYCKI_ZINC, ROZYCKI_ZINC)
	for u: float in [3.3, 15.45, 27.55]:
		kit_chimney(u, 6.15, _g + 15.66, 0.85, ROZYCKI_BRICK, 0.71)
	var west := _lpoly([[0.4, 11.7], [6.15, 11.9], [6.2, 27.45], [0.75, 27.8]])
	_rozycki_wing(west, 10.6, 13.0)
	var east := PackedVector2Array([Vector2(690.30, -1898.20), Vector2(698.55, -1887.12),
		Vector2(693.98, -1883.83), Vector2(685.79, -1895.24)])
	_rozycki_wing(east, 10.6, 13.0)
	var stub := PackedVector2Array([Vector2(679.52, -1873.22), Vector2(682.87, -1867.95),
		Vector2(679.42, -1863.18), Vector2(674.93, -1869.42)])
	_rozycki_wing(stub, 7.4, 9.3)
	_rozycki_front(front)
	_rozycki_court_face(front, 2, 12.8, false)
	_rozycki_court_face(west, 1, 10.6, true)
	_rozycki_court_face(east, 3, 10.6, true)
	_rozycki_court_face(stub, 0, 7.4, false)
	for ring: PackedVector2Array in zone:
		_collide(ring)


func _rozycki_wing(ring: PackedVector2Array, eave: float, ridge: float) -> void:
	_prism(ring, _g - 0.85, _g + eave, ROZYCKI_BRICK, Color.TRANSPARENT)
	_frustum(ring, _g + eave, _ring_out(ring, -1.2), _g + ridge,
			ROZYCKI_WING_ROOF, ROZYCKI_WING_ROOF)


## A pale street front with a darker gate, iron balconies and graded stone heads.
func _rozycki_front(ring: PackedVector2Array) -> void:
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("flats_warm", 12.8)
	kit_flat(6.0)
	var bays := kit_rhythm(0.72, width - 0.72, [1, 1, 1.1, 1, 1, 1.1, 1, 1])
	var door: float = bays[3]
	kit_gateway(door, _g + 0.06, 2.34, 1.10, ROZYCKI_TRIM)
	kit_crown_band(_g + 2.48, _g + 2.73, Color("#c0a16f"), door - 0.78, door + 0.78)
	for i in bays.size():
		var u: float = bays[i]
		if i != 3:
			kit_tenement_window(u, _g + 0.87, 1.91, 0.61, ROZYCKI_FRAME, ROZYCKI_TRIM,
					Head.LINTEL, ROZYCKI_GLASS, Bars.CROSS)
		var first := _g + 4.16
		if i in [1, 3, 4, 6]:
			kit_tenement_window(u, first, 2.24, 0.7, ROZYCKI_FRAME, ROZYCKI_TRIM,
					Head.HOOD, ROZYCKI_GLASS, Bars.CROSS)
			kit_balcony_run(u - 1.13, u + 1.13, first - 0.03, Rail.SCREEN, ROZYCKI_IRON,
					ROZYCKI_TRIM, 0.68)
		else:
			kit_tenement_window(u, first + 0.22, 2.01, 0.62, ROZYCKI_FRAME,
					ROZYCKI_TRIM, Head.LINTEL, ROZYCKI_GLASS, Bars.CROSS)
		if i in [1, 6]:
			kit_french_balcony(u, _g + 7.36, 1.93, 0.63, ROZYCKI_FRAME, ROZYCKI_IRON,
					ROZYCKI_GLASS, ROZYCKI_TRIM)
		else:
			kit_casement(u, _g + 7.61, 1.68, 0.64, ROZYCKI_FRAME, ROZYCKI_GLASS,
					Bars.CROSS, true, ROZYCKI_TRIM)
		kit_casement(u, _g + 10.56, 1.51, 0.60, ROZYCKI_FRAME, ROZYCKI_GLASS,
				Bars.CROSS, true, ROZYCKI_TRIM)
	kit_ledge(0.10, width - 0.10, _g + 3.64, 0.16, ROZYCKI_TRIM)
	kit_shade(0.09, width - 0.09, _g + 12.73, 0.27, ROZYCKI_PLASTER)


## The two wing stairs face the court. Their landings stay lit through the night.
func _rozycki_court_face(ring: PackedVector2Array, edge: int, top: float, stair: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("flats_warm", top)
	kit_flat(6.0)
	var rows: Array = [_g + 1.20, _g + 4.40]
	if top > 8.0:
		rows.append(_g + 7.60)
	if top > 11.0:
		rows.append(_g + 10.52)
	var count := maxi(2, roundi(width / 3.6))
	var bays := _spread(0.42, width - 0.42, count)
	if stair:
		var stair_u: float = bays.pop_at(count / 2)
		kit_night("glass_lantern", top)
		kit_stair_strip(stair_u, _g + 0.76, _g + top - 0.52, 0.43,
				ROZYCKI_TRIM, Color("#756b60"), 3.2)
		kit_night("flats_warm", top)
	kit_panes(bays, rows, 1.12, 1.63, ROZYCKI_GLASS)


# --- Sobór św. Marii Magdaleny (docs/landmarks/specs/sobor_magdaleny.md) ------------------------

const SOBOR_ORIGIN := Vector2(630.6, -2301.0)
const SOBOR_AXIS := Vector2(0.850, -0.527)  # Porch to apse, along the OSM axis.
const SOBOR_WALL := Color("#dbc9a4")
const SOBOR_BASE := Color("#775b4f")
const SOBOR_FRAME := Color("#403631")
const SOBOR_GLASS := Color("#3b464e")
const SOBOR_ROOF := Color("#45545e")
const SOBOR_PATINA := Color("#3b6266")
const SOBOR_CROSS := Color("#c6a357")
const SOBOR_STEP := Color("#a49f96")
const SOBOR_EAVE := 11.2
const SOBOR_DRUM_RADIUS := 4.57
const SOBOR_TOWER_RADIUS := 2.17
const SOBOR_TOWERS := [
	Vector2(-8.75, -8.4), Vector2(-8.75, 8.4), Vector2(8.55, -8.4), Vector2(8.55, 8.4),
]
# Height and radius fractions, from the neck through the bulb to the foot of the cross.
const SOBOR_ONION := [
	Vector2(0.00, 0.73), Vector2(0.10, 0.91), Vector2(0.25, 1.00),
	Vector2(0.37, 0.96), Vector2(0.51, 0.73), Vector2(0.66, 0.43),
	Vector2(0.80, 0.19), Vector2(0.93, 0.06),
]


func _build_sobor_magdaleny(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_flood(FLOOD_WARM)
	kit_front(SOBOR_ORIGIN, SOBOR_ORIGIN + SOBOR_AXIS * 16.0)
	var shell := _lpoly([[-15.55, -5.2], [-11.2, -5.2], [-11.2, -10.9],
		[-5.6, -10.9], [-5.6, -14.0], [5.6, -14.0], [5.6, -10.9], [11.2, -10.9],
		[11.2, 10.9], [5.6, 10.9], [5.6, 14.0], [-5.6, 14.0], [-5.6, 10.9],
		[-11.2, 10.9], [-11.2, 5.2], [-15.55, 5.2]])
	_prism(shell, _g - 0.85, _g + 1.0, SOBOR_BASE, Color.TRANSPARENT)
	_prism(shell, _g + 1.0, _g + SOBOR_EAVE, SOBOR_WALL, SOBOR_ROOF)
	_collide(shell)
	var apse := _sobor_apse()

	# Four short barrels extend from the hipped crossing roof to their rounded end gables.
	_sobor_vault(_w(-15.58, 0.0), _a, 11.0, 5.2, SOBOR_EAVE, 5.5)
	_sobor_vault(_w(11.23, 0.0), -_a, 6.6, 5.35, SOBOR_EAVE, 5.4)
	_sobor_vault(_w(0.0, -14.03), _b, 9.4, 5.6, SOBOR_EAVE, 5.6)
	_sobor_vault(_w(0.0, 14.03), -_b, 9.4, 5.6, SOBOR_EAVE, 5.6)
	_frustum(_rect(0.0, 0.0, 8.5, 8.5), _g + SOBOR_EAVE,
			_rect(0.0, 0.0, 4.25, 4.25), _g + 18.3, SOBOR_ROOF, SOBOR_ROOF)

	# The short entrance hood projects below the west gable.
	var porch := _lrect(Rect2(-16.8, -3.1, 1.3, 6.2))
	_prism(porch, _g - 0.85, _g + 4.25, SOBOR_WALL, Color.TRANSPARENT)
	_collide(porch)
	_sobor_vault(_w(-16.83, 0.0), _a, 1.33, 3.1, 4.25, 1.65)
	for tread in 3:
		var y := _g + tread * 0.20
		_lbox(-17.9 + tread * 0.31, 0.0, 1.18 - tread * 0.31, 3.1 - tread * 0.08,
				y - (0.25 if tread == 0 else 0.0), y + 0.20, SOBOR_STEP)

	var towers: Array[Vector2] = []
	for position: Vector2 in SOBOR_TOWERS:
		var at := _wl(position)
		towers.append(at)
		var west := position.x < 0.0
		var drum_top := 22.0 if west else 21.7
		_frustum(_circle(at, 3.05, 8), _g + SOBOR_EAVE,
				_circle(at, SOBOR_TOWER_RADIUS, 8), _g + 15.35, SOBOR_ROOF)
		_sobor_drum(at, 15.35, drum_top, SOBOR_TOWER_RADIUS)
		_sobor_onion(at, drum_top, 2.20 if west else 2.06, 3.85, 12)
		_sobor_cross(at, drum_top + 3.85, 1.28)

	_sobor_drum(SOBOR_ORIGIN, 18.3, 27.7, SOBOR_DRUM_RADIUS)
	_sobor_onion(SOBOR_ORIGIN, 27.7, 5.35, 7.75, 24)
	_sobor_cross(SOBOR_ORIGIN, 35.45, 1.75)
	_sobor_facades(shell, porch, apse)
	_sobor_drum_register(SOBOR_ORIGIN, SOBOR_DRUM_RADIUS, true)
	for at in towers:
		_sobor_drum_register(at, SOBOR_TOWER_RADIUS, false)


## Rounded end gable and cylindrical metal roof. The inboard end meets the crossing.
func _sobor_vault(front: Vector2, inward: Vector2, depth: float, half: float,
		spring: float, rise: float) -> void:
	var right := Vector2(-inward.y, inward.x)
	var foot := Vector3(front.x, _g + spring, front.y)
	var back := Vector3(inward.x, 0.0, inward.y) * depth
	var out := -back.normalized()
	var previous := foot + Vector3(right.x * half, 0.0, right.y * half)
	for i in range(1, 9):
		var angle := PI * i / 8.0
		var across := half * cos(angle)
		var next := foot + Vector3(right.x * across, rise * sin(angle), right.y * across)
		var up := (next - previous).cross(back).normalized()
		_quad(previous, next, next + back, previous + back, up if up.y > 0.0 else -up, SOBOR_ROOF)
		_tri(foot, previous, next, out, SOBOR_WALL, Vector2(0.0, spring),
				Vector2(0.0, previous.y - _g), Vector2(0.0, next.y - _g), spring + rise)
		var rim := out * 0.035
		var inset := 0.92 if rise > 2.0 else 0.89
		_quad(foot.lerp(previous, 0.99) + rim, foot.lerp(next, 0.99) + rim, foot.lerp(next, inset) + rim,
				foot.lerp(previous, inset) + rim, out, SOBOR_BASE.lightened(0.28))
		previous = next


## The sanctuary projects past the east arm with a lower, round-ended roof.
func _sobor_apse() -> PackedVector2Array:
	var centre := _w(11.0, 0.0)
	var base := PackedVector2Array()
	for i in range(9):
		var angle := -PI * 0.5 + PI * i / 8.0
		base.append(centre + _a * (5.25 * cos(angle)) + _b * (5.1 * sin(angle)))
	_prism(base, _g - 0.85, _g + 1.0, SOBOR_BASE, Color.TRANSPARENT)
	_prism(base, _g + 1.0, _g + 9.7, SOBOR_WALL, Color.TRANSPARENT)
	_collide(base)
	var ring := base
	var y := _g + 9.7
	for tier: Vector2 in [Vector2(0.88, 1.7), Vector2(0.63, 3.0), Vector2(0.32, 3.8)]:
		var upper := PackedVector2Array()
		for p in base:
			upper.append(centre.lerp(p, tier.x))
		_frustum(ring, y, upper, _g + 9.7 + tier.y, SOBOR_ROOF)
		ring = upper
		y = _g + 9.7 + tier.y
	_pyramid(ring, y, _g + 13.82, SOBOR_ROOF)
	return base


## Octagonal drum with a short sloping cap below the onion's overhang.
func _sobor_drum(at: Vector2, foot: float, spring: float, radius: float) -> void:
	var ring := _circle(at, radius, 8)
	var cap := _circle(at, radius * 0.80, 8)
	var shoulder := _g + spring - 0.56
	_prism(ring, _g + foot, shoulder, SOBOR_WALL, Color.TRANSPARENT)
	_frustum(ring, shoulder, cap, _g + spring, SOBOR_ROOF)


func _sobor_onion(at: Vector2, spring: float, radius: float, rise: float, sides: int) -> void:
	var flood := _flood
	_flood = false  # The masonry takes the wash. The patinated bulbs above it stay dark.
	var ring := _circle(at, radius * SOBOR_ONION[0].y, sides)
	var y := _g + spring
	for i in range(1, SOBOR_ONION.size()):
		var sample: Vector2 = SOBOR_ONION[i]
		var upper := _circle(at, radius * sample.y, sides)
		var next := _g + spring + rise * sample.x
		_frustum(ring, y, upper, next, SOBOR_PATINA)
		ring = upper
		y = next
	_pyramid(ring, y, _g + spring + rise, SOBOR_PATINA)
	_flood = flood


## Three crossbars at different depths from the upright prevent coplanar faces.
func _sobor_cross(at: Vector2, foot: float, height: float) -> void:
	var p := _local(at)
	var y := _g + foot
	_lbox(p.x, p.y, height * 0.065, height * 0.068, y - 0.19, y + height, SOBOR_CROSS)
	for bar: Vector2 in [Vector2(0.30, 0.18), Vector2(0.57, 0.32), Vector2(0.80, 0.15)]:
		var mid := y + height * bar.x
		_lbox(p.x, p.y, height * 0.043, height * bar.y, mid - 0.055, mid + 0.055, SOBOR_CROSS)


## The paired nave bays and the single shoulder bays follow the exposed cross-plan faces.
func _sobor_facades(shell: PackedVector2Array, porch: PackedVector2Array, apse: PackedVector2Array) -> void:
	var trim := SOBOR_BASE.lightened(0.24)
	for i: int in [1, 2, 4, 6, 7, 8, 10, 12, 13, 15]:
		var a := shell[i]
		var b := shell[(i + 1) % shell.size()]
		var width := kit_front_out(a, b, _out(shell, a, b))
		kit_night("public_dark")
		if i == 7:
			var bays := kit_rhythm(0.65, width - 0.65, [1, -2, 1])
			kit_casements(bays, [_g + 5.05], 3.7, 0.62, SOBOR_FRAME, SOBOR_GLASS, Bars.TEE, true, trim)
			continue
		var paired := i in [4, 10, 15]
		var bays := kit_rhythm(0.45, width - 0.45, [-1, 1, 1, -1] if paired else [-1.25, 1, -1.25])
		for u in bays:
			kit_tenement_window(u, _g + (5.5 if paired else 4.8), 4.2 if paired else 3.6,
					0.73 if paired else 0.59, SOBOR_FRAME, trim, Head.ARCH, SOBOR_GLASS)
		kit_shade(0.23, width - 0.23, _g + 11.12, 0.26, SOBOR_WALL)
		if paired:
			kit_lesenes(0.34, width - 0.34, _g + 1.15, _g + 10.75, 2, trim, 0.42)
			kit_lesenes(width * 0.5 - 0.16, width * 0.5 + 0.16,
					_g + 5.30, _g + 10.68, 1, trim, 0.32)

	# Two narrow curved flank bays, with a blind span across the centre of the apse.
	for i: int in [1, 6]:
		var a := apse[i]
		var b := apse[i + 1]
		var width := kit_front_out(a, b, _out(apse, a, b))
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, width, [-1, 2, -1]), [_g + 4.75],
				2.9, 0.43, SOBOR_FRAME, SOBOR_GLASS, Bars.TEE, true, trim)

	var width := kit_front_out(porch[3], porch[0], _out(porch, porch[3], porch[0]))
	var portal := kit_rhythm(0.0, width, [-1, 2, -1])
	kit_gateway(portal[0], _g + 0.60, 2.25, 1.25, trim)
	kit_lesenes(0.42, width - 0.42, _g + 0.60, _g + 4.10, 2, trim, 0.53)


## One tall arched register around the middle drum, four bays on each corner drum.
func _sobor_drum_register(at: Vector2, radius: float, central: bool) -> void:
	var trim := SOBOR_BASE.lightened(0.19)
	var ring := _circle(at, radius, 8)
	var radial := (at - SOBOR_ORIGIN).normalized()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if not central and absf(out.dot(radial)) < 0.73:
			continue
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		var bays := kit_rhythm(0.0, width, [-1, 2, -1])
		if central:
			kit_tenement_window(bays[0], _g + 19.9, 4.08, 0.92, SOBOR_FRAME, trim, Head.ARCH, SOBOR_GLASS)
			_sobor_frieze(width)
		else:
			kit_tenement_window(bays[0], _g + 16.1, 3.54, 0.55, SOBOR_FRAME,
					trim, Head.ARCH, SOBOR_GLASS, Bars.MULLION)


## The alternating red-brown band under the central onion follows the eight drum faces.
func _sobor_frieze(width: float) -> void:
	for segment in 4:
		var u0 := width * segment * 0.25
		var u1 := width * (segment + 1) * 0.25
		var y0 := _g + (25.55 if segment % 2 == 0 else 26.38)
		var y1 := _g + (26.38 if segment % 2 == 0 else 25.55)
		_ktri(u0, y0, u1, y1, u1, y1 + 0.27, 0.065, SOBOR_BASE)
		_ktri(u0, y0, u1, y1 + 0.27, u0, y0 + 0.27, 0.065, SOBOR_BASE)
	kit_shade(0.05, width - 0.05, _g + 27.02, 0.18, SOBOR_WALL)
# --- Dworzec Wileński (docs/landmarks/specs/galeria_wilenska.md) ----------------------------

const WILENSKA_ORIGIN := Vector2(801.0, -2283.0)
const WILENSKA_AXIS := Vector2(0.8192, -0.5736)
# Limestone, blue-green office glass and the roof colours from the top and face references.
const WILENSKA_WALL := Color("#cabfa9")
const WILENSKA_OFFICE := Color("#465e65")
const WILENSKA_DECK := Color("#b8bfc5")
const WILENSKA_OFFICE_ROOF := Color("#878b91")
const WILENSKA_SHED := Color("#53575e")
const WILENSKA_METRO := Color("#32617a")
const WILENSKA_FRAME := Color("#edf1ee")
const WILENSKA_GLASS := Color("#395b63")
const WILENSKA_INK := Color("#314249")
const WILENSKA_RETURN := Color("#a3a5a6")
const WILENSKA_RAIL_WORD := "DWORZEC WILEŃSKI"  # Vilnius Station
const WILENSKA_MALL_WORD := "PRASKI PASAŻ"  # Praga Arcade
const WILENSKA_MALL_TOP := 15.7
const WILENSKA_WING_TOP := 22.6


func _build_galeria_wilenska(site: Dictionary) -> void:
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	# Keep the connected roof elevations on one datum, but sink the shell feet below the
	# lower ground along Solidarności and the service streets.
	_g = map.terrain_height(WILENSKA_ORIGIN.x, WILENSKA_ORIGIN.y)
	var foot := _ground_under(site["zone"][0]) - 0.8
	_mode = M_STONE
	_wilenska_mall(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_west_ranges(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_atrium(foot)
	kit_front(WILENSKA_ORIGIN, WILENSKA_ORIGIN + WILENSKA_AXIS)
	_wilenska_rail_shed(foot)
	_wilenska_metro()


## The low retail deck and the exposed parking gallery along Białostocka.
func _wilenska_mall(foot: float) -> void:
	var outline := _lpoly([[111.0, -15.4], [231.4, -15.0], [231.0, 116.7],
			[223.0, 116.7], [223.0, 119.0], [111.0, 118.8]])
	var base := _lpoly([[111.0, -15.4], [231.4, -15.0], [231.0, 109.7],
			[145.0, 109.7], [145.0, 118.8], [111.0, 118.8]])
	var parking_soffit := _g + 6.3
	var deck := _g + WILENSKA_MALL_TOP
	_prism(base, foot, parking_soffit, WILENSKA_WALL.darkened(0.13), Color.TRANSPARENT)
	_prism(outline, parking_soffit, deck, WILENSKA_WALL, WILENSKA_DECK)
	var overhang := _lpoly([[145.0, 109.7], [231.0, 109.7], [231.0, 116.7],
			[223.0, 116.7], [223.0, 119.0], [145.0, 118.8]])
	_soffit(overhang, parking_soffit, WILENSKA_WALL.darkened(0.20))
	_collide(base)
	for i in 12:
		var pier := _rect(146.5 + 7.45 * i, 117.3 if i < 11 else 115.9, 0.55, 0.65)
		_prism(pier, foot, parking_soffit, WILENSKA_WALL.lightened(0.07), Color.TRANSPARENT)
		_collide(pier)
	_prism(_lpoly([[147.0, 101.0], [230.7, 101.0], [230.5, 116.4],
			[222.6, 116.4], [222.6, 118.3], [147.0, 118.3]]), deck, _g + 18.9,
			WILENSKA_WALL, WILENSKA_DECK.darkened(0.06))
	# The large service yard and the sparse higher equipment blocks on the pale deck.
	_lbox(218.0, 91.0, 6.2, 5.0, deck, deck + 2.1, WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_SHED)
	for point: Vector2 in [Vector2(130, 20), Vector2(151, 13), Vector2(175, 27),
			Vector2(194, 34), Vector2(182, 67), Vector2(164, 72), Vector2(140, 90), Vector2(206, 78)]:
		_lbox(point.x, point.y, 1.2, 0.9, deck, deck + 1.25, WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_DECK)
	# Rooflights sit between the mechanical equipment and end before the raised parking range.
	for i in 7:
		for j in 8:
			if (i in [2, 4] and j in [1, 6]) or (i == 6 and j == 7):
				continue
			_cap_piece(_rect(119.0 + 16.7 * i, -7.2 + 14.1 * j, 0.88, 0.79),
					deck + 0.065, WILENSKA_OFFICE_ROOF.darkened(0.18))
	_wilenska_mall_fronts(outline, base)


## The Targowa prow wraps the open roof well. The taller return runs down to Białostocka.
func _wilenska_west_ranges(foot: float) -> void:
	var west := _lpoly([[3.8, 5.5], [12.0, -0.5], [46.0, -0.5], [70.3, -6.9],
			[70.3, 41.2], [3.9, 41.2]])
	var west_base := _lpoly([[3.8, 5.5], [12.0, -0.5], [46.0, -0.5], [70.3, -6.9],
			[70.3, 41.2], [3.9, 41.2], [3.9, 32.2], [8.3, 32.2], [8.3, 13.7], [3.8, 13.7]])
	var well := _rect(27.0, 12.2, 7.2, 9.0)
	var entrance_soffit := _g + 5.0
	_prism(west_base, foot, entrance_soffit, WILENSKA_WALL.darkened(0.13), Color.TRANSPARENT)
	_prism(west, entrance_soffit, _g + 16.6, WILENSKA_WALL, Color.TRANSPARENT)
	_soffit(_lrect(Rect2(3.86, 13.7, 4.44, 18.5)), entrance_soffit, WILENSKA_WALL.darkened(0.24))
	_cap(well, _g + 11.8, WILENSKA_SHED)
	_cap_holes(west, [well], _g + 16.6, WILENSKA_DECK)
	for i in well.size():
		var a := well[i]
		var b := well[(i + 1) % well.size()]
		_wall(a, b, _g + 11.8, _g + 16.6, -_out(well, a, b), WILENSKA_WALL.darkened(0.14))
	_collide(west_base)
	_prism(_lpoly([[6.4, 20.6], [39.0, 20.6], [39.0, 4.0], [68.8, 4.0],
			[68.8, 35.1], [6.4, 35.1]]), _g + 16.6, _g + 21.8,
			WILENSKA_WALL.lightened(0.08), WILENSKA_OFFICE_ROOF)
	var prow := _lpoly([[-0.6, 3.0], [-0.7, 0.7], [2.6, -2.3], [8.6, -5.8],
			[16.9, -8.7], [22.1, -9.3], [43.6, -8.7], [43.6, -12.2],
			[67.8, -12.2], [70.4, -7.3], [69.7, 2.9], [5.8, 3.8], [3.8, 5.4], [1.0, 4.5]])
	for i in prow.size():
		var a := prow[i]
		var b := prow[(i + 1) % prow.size()]
		var wall := WILENSKA_FRAME.darkened(0.05) if i < 4 or i >= 11 else WILENSKA_OFFICE
		_wall(a, b, foot, _g + 25.0, _out(prow, a, b), wall)
	_prism(prow, _g + 25.0, _g + 26.1, WILENSKA_DECK, WILENSKA_DECK.lightened(0.12))
	_collide(prow)
	_lbox(48.8, -2.5, 3.7, 2.4, _g + 26.1, _g + 27.4, WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_DECK)
	_prism(_rect(54.8, 16.5, 8.4, 5.2), _g + 21.8, _g + 23.4,
			WILENSKA_OFFICE, WILENSKA_GLASS, M_STONE, M_GLASS_ROOF + 0.75)

	var wing := _lpoly([[62.1, 29.0], [111.0, 29.0], [111.0, 118.8],
			[91.6, 118.8], [91.4, 115.3], [62.2, 118.4]])
	var upper := _lpoly([[63.5, 29.4], [106.9, 29.4], [106.9, 115.6],
			[93.4, 115.6], [93.2, 112.9], [63.5, 115.9]])
	_wilenska_office_shell(wing, foot, _g + 19.9)
	_wilenska_office_shell(upper, _g + 19.9, _g + WILENSKA_WING_TOP)
	_collide(wing)
	for point: Vector2 in [Vector2(84, 50), Vector2(96, 77), Vector2(81, 100)]:
		_prism(_rect(point.x, point.y, 3.8, 6.0), _g + WILENSKA_WING_TOP, _g + 24.1,
				WILENSKA_OFFICE, WILENSKA_GLASS, M_STONE, M_GLASS_ROOF + 0.75)
	for point: Vector2 in [Vector2(98, 41), Vector2(73, 66), Vector2(98, 90), Vector2(70, 110)]:
		_lbox(point.x, point.y, 2.2, 1.4, _g + WILENSKA_WING_TOP, _g + 24.5,
				WILENSKA_OFFICE_ROOF, M_STONE, WILENSKA_DECK)
	_wilenska_prow_glazing(prow)
	_wilenska_targowa(west, west_base)
	_wilenska_office_return(wing, upper)


## The exposed Białostocka ends are grey cladding; the courtyard walls are limestone.
func _wilenska_office_shell(ring: PackedVector2Array, y0: float, y1: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var colour := WILENSKA_RETURN if i in [2, 3, 4] else WILENSKA_WALL
		_wall(a, b, y0, y1, _out(ring, a, b), colour)
	_cap(ring, y1, WILENSKA_OFFICE_ROOF)


## The circular atrium roof behind the street portal and its tilted overhead bay.
func _wilenska_atrium(foot: float) -> void:
	var hall := _lpoly([[69.8, -7.5], [86.8, -16.5], [92.0, -15.6], [111.0, -15.4],
			[111.0, 29.0], [69.8, 29.0]])
	var base := _lpoly([[69.8, -3.2], [88.0, -11.2], [92.0, -15.6], [111.0, -15.4],
			[111.0, 29.0], [69.8, 29.0]])
	_prism(base, foot, _g + 6.0, WILENSKA_WALL.darkened(0.22), Color.TRANSPARENT)
	_prism(hall, _g + 6.0, _g + 14.2, WILENSKA_WALL, WILENSKA_OFFICE_ROOF)
	_soffit(hall, _g + 6.0, WILENSKA_WALL.darkened(0.25))
	_collide(base)
	var centre := _w(87.0, 10.0)
	var rim := _circle(centre, 13.5, 24)
	_prism(rim, _g + 14.2, _g + 15.0, WILENSKA_SHED, Color.TRANSPARENT)
	var shoulder := _circle(centre, 11.3, 24)
	var crown := _circle(centre, 6.0, 24)
	var dome := Color("#526c7b")
	_mode = M_GLASS_ROOF + 0.75
	_frustum(rim, _g + 15.0, shoulder, _g + 17.3, dome)
	_frustum(shoulder, _g + 17.3, crown, _g + 18.7, dome)
	_pyramid(crown, _g + 18.7, _g + 19.1, dome)
	_mode = M_STONE
	var entry := _rect(77.0, -9.0, 6.0, 3.0)
	_prism(entry, _g + 14.2, _g + 16.5, WILENSKA_WALL, Color.TRANSPARENT)
	_mode = M_GLASS_ROOF + 0.75
	_frustum(entry, _g + 16.5, _rect(77.6, -7.2, 5.5, 0.9), _g + 19.0,
			WILENSKA_GLASS, WILENSKA_GLASS.lightened(0.15))
	_mode = M_STONE
	_wilenska_station_entrance(hall, base, foot)


## Open platforms beneath the railway hall's shallow steel barrel roof.
func _wilenska_rail_shed(foot: float) -> void:
	const START := 231.2
	const END := 318.5
	const SIDE := -14.9
	const WIDTH := 40.8
	const SEGMENTS := 10
	var eave := _g + 13.8
	var rise := 2.5
	var opening := _g + 7.8
	var width := WIDTH / float(SEGMENTS)
	var along := Vector3(_a.x, 0.0, _a.y)
	var across := Vector3(_b.x, 0.0, _b.y)
	var start := Vector3(_o.x, 0.0, _o.y) + along * START
	var end := start + along * (END - START)
	for i in SEGMENTS:
		var v0 := SIDE + width * i
		var v1 := v0 + width
		var y0 := eave + rise * sin(PI * float(i) / SEGMENTS)
		var y1 := eave + rise * sin(PI * float(i + 1) / SEGMENTS)
		var a := start + across * v0 + Vector3.UP * y0
		var b := end + across * v0 + Vector3.UP * y0
		var c := end + across * v1 + Vector3.UP * y1
		var d := start + across * v1 + Vector3.UP * y1
		_quad(a, b, c, d, (c - a).cross(b - a).normalized(), WILENSKA_SHED)
		# The portal's dark end closes the barrel above the pale beam.
		_quad(end + across * v0 + Vector3.UP * (opening + 1.7),
				end + across * v1 + Vector3.UP * (opening + 1.7), c, b, along, WILENSKA_SHED.darkened(0.18))
	_soffit(_lrect(Rect2(START, SIDE, END - START, WIDTH)), eave - 0.10, WILENSKA_SHED.darkened(0.25))
	var pale := Color("#d6d6d2")
	var pier_top := _g + 5.1
	_lbox(END - 0.55, SIDE + WIDTH * 0.5, 0.55, WIDTH * 0.5 - 0.3,
			opening, opening + 1.7, pale, M_STONE, pale)
	for side: float in [SIDE + 0.85, SIDE + WIDTH - 0.85]:
		_lbox((START + END) * 0.5, side, (END - START) * 0.5 - 0.18, 0.85,
				pier_top, eave, pale.darkened(0.08), M_STONE, WILENSKA_SHED)
		for i in 9:
			var pier := _rect(START + 4.1 + i * 9.02, side, 0.62, 0.78)
			_prism(pier, foot, pier_top, pale, Color.TRANSPARENT)
			_collide(pier)
		var end_pier := _rect(END - 1.20, side, 1.18, 0.84)
		_prism(end_pier, foot, pier_top, pale, Color.TRANSPARENT)
		_collide(end_pier)
	for u: float in [235.8, 241.5]:
		for v: float in [1.3, 8.6]:
			var rise_at := rise * sin(PI * (v - SIDE) / WIDTH)
			_lbox(u, v, 1.25, 0.95, eave + rise_at - 0.3, eave + rise_at + 0.28,
					WILENSKA_SHED, M_STONE, WILENSKA_DECK.darkened(0.18))
	var portal_start := _w(END, SIDE + 0.3)
	var portal_end := _w(END, SIDE + WIDTH - 0.3)
	var portal_width := kit_front_out(portal_start, portal_end, _a)
	_kquad(4.0, portal_width - 4.0, opening + 0.18, opening + 1.52, 0.035, WILENSKA_INK)
	_wilenska_fascia_text(WILENSKA_RAIL_WORD, portal_width * 0.5, opening + 1.42, 0.125,
			Color("#e0e6eb"))


## The three street stair mouths beside the mall. Solid folded roof and side cheeks in Phase 1.
func _wilenska_metro() -> void:
	for entry: Array in [[Vector2(844.3, -2338.2), 2.17, 3.7],
			[Vector2(795.2, -2301.4), -1.01, 3.8], [Vector2(789.0, -2270.3), 0.61, 4.7]]:
		var at: Vector2 = entry[0]
		var yaw: float = entry[1]
		var length: float = entry[2]
		var ground: float = map.terrain_height(at.x, at.y)
		kit_front(at, at + Vector2(sin(yaw), cos(yaw)))
		for side: float in [-1.0, 1.0]:
			var cheek := _rect(0.0, side * 2.0, length, 0.28)
			_prism(cheek, ground - 0.25, ground + 1.0, WILENSKA_WALL, WILENSKA_DECK)
			_collide(cheek)
		var eaves := _lpoly([[-length, -2.28], [length, -2.28], [length, 2.28], [-length, 2.28]])
		var ridge := _lpoly([[-length + 0.3, -0.85], [length - 1.0, -0.85],
				[length - 1.0, 0.50], [-length + 0.3, 0.50]])
		_frustum(eaves, ground + 1.0, ridge, ground + 3.35, WILENSKA_METRO, WILENSKA_METRO.lightened(0.12))


## Pale retail wall above the Solidarności shop strip, with quiet loading slots around the back.
func _wilenska_mall_fronts(outline: PackedVector2Array, base: PackedVector2Array) -> void:
	var width := kit_front_out(outline[0], outline[1], _out(outline, outline[0], outline[1]))
	var groups := kit_rhythm(2.0, width - 2.0, [-1, 2, 2, 2, 2, -1, 3])
	var unit := (width - 4.0) / 13.0
	for i in groups.size():
		var half_run := unit * (1.5 if i == 4 else 1.0) - 0.4
		kit_night("industrial")
		kit_shop_band(groups[i] - half_run, groups[i] + half_run, _g - 0.6, _g + 3.75,
				unit * 0.5, WILENSKA_GLASS)
		kit_night("office_rows")
		kit_ribbon(groups[i] - half_run, groups[i] + half_run, _g + 4.20, 1.38,
				unit * 0.5, WILENSKA_FRAME, WILENSKA_OFFICE)
	kit_shade(0.5, width - 0.5, _g + 6.18, 0.28, WILENSKA_INK)

	# The south wall stands behind the existing piers. The two groups split at the blind stair bay.
	width = kit_front_out(base[2], base[3], _out(base, base[2], base[3]))
	kit_night("industrial")
	var parking := kit_rhythm(1.2, width - 1.2, [2, 2, 2, 2, 2, -1, 2, 2, 2, 2, 2, 2])
	for u: float in parking:
		kit_curtain(u - 2.78, u + 2.78, _g + 0.35, _g + 5.85, 5.56, 2.75,
				WILENSKA_INK, WILENSKA_INK.darkened(0.24), WILENSKA_FRAME.darkened(0.28))
	kit_shade(0.3, width - 0.3, _g + 6.18, 0.28, WILENSKA_INK)

	width = kit_front_out(outline[4], outline[5], _out(outline, outline[4], outline[5]))
	kit_night("office_rows")
	for u: float in kit_rhythm(2.0, width - 2.0, [3, -0.6, 3]):
		kit_ribbon(u - 15.0, u + 15.0, _g + 13.1, 1.24, 3.0, WILENSKA_FRAME, WILENSKA_GLASS)
	kit_lesenes(55.0, 55.0, _g + 6.3, _g + 15.55, 1, WILENSKA_INK.lightened(0.28), 2.3)

	width = kit_front_out(outline[1], outline[2], _out(outline, outline[1], outline[2]))
	kit_night("public_dark")
	kit_panes(_spread(3.0, width - 36.0, 8), [_g + 3.0, _g + 5.6], 3.3, 1.5, WILENSKA_INK, 0.05, false)


## The continuous white spandrels wrap the prow into six groups of blue-green office glass.
func _wilenska_prow_glazing(prow: PackedVector2Array) -> void:
	for i: int in [13, 0, 1, 2, 3, 4, 5, 6, 7, 8]:
		var a := prow[i]
		var b := prow[(i + 1) % prow.size()]
		var width := kit_front_out(a, b, _out(prow, a, b))
		kit_night("retail_podium", 25.0)
		if i < 4 or i == 13:
			for y: float in [2.3, 7.4, 12.0, 16.7, 22.6]:
				kit_ribbon(0.10, width - 0.10, _g + y, 1.22 if y < 22.0 else 1.68,
						minf(width, maxf(1.45, width * 0.60)), WILENSKA_FRAME, WILENSKA_GLASS)
		else:
			kit_night("office_rows", 25.0)
			var rhythm := [2, 2] if i in [5, 7] else [2]
			var half_run := (width - 0.22) / (2.0 * rhythm.size())
			for u: float in kit_rhythm(0.11, width - 0.11, rhythm):
				kit_curtain(u - half_run + 0.10, u + half_run - 0.10, _g + 3.15, _g + 24.70,
						2.65, 4.4, WILENSKA_GLASS, WILENSKA_OFFICE.darkened(0.18), WILENSKA_FRAME)
		for y: float in [7.12, 11.50, 15.82, 20.12]:
			kit_edge_line(Vector2(0.055, _g + y), Vector2(width - 0.055, _g + y), Color("#c6d4df"), 0.21)


## The actual Targowa entrance sits behind the sign wall in the deep rectangular cut.
func _wilenska_targowa(west: PackedVector2Array, base: PackedVector2Array) -> void:
	var width := kit_front_out(west[5], west[0], _out(west, west[5], west[0]))
	kit_night("retail_podium", 16.6)
	var signs_and_door := kit_rhythm(2.0, width - 1.0, [3, 1, 1, 1, 1])
	var fascia_centre := signs_and_door[0] + 2.8
	_kquad(fascia_centre - 8.2, fascia_centre + 8.2, _g + 8.15, _g + 10.65, 0.034, WILENSKA_INK)
	_wilenska_fascia_text(WILENSKA_MALL_WORD, fascia_centre, _g + 10.30, 0.21, Color("#f3ca94"))
	kit_ribbon(2.2, width - 1.0, _g + 13.55, 1.66, (width - 3.2) / 12.0, WILENSKA_FRAME, WILENSKA_GLASS)
	kit_shade(2.2, width - 1.0, _g + 15.72, 0.31, WILENSKA_INK)

	width = kit_front_out(base[7], base[8], _out(base, base[7], base[8]))
	kit_night("retail_podium")
	kit_lobby(0.4, width - 0.4, 4.20, Color("#c5ad8f"), true)
	kit_face(0.135)
	kit_lesenes(0.45, width - 0.45, _g + 0.1, _g + 4.30, 6, WILENSKA_FRAME.darkened(0.20), 0.12)
	kit_face(0.0)
	kit_shade(0.5, width - 0.5, _g + 4.80, 0.37, WILENSKA_INK)


## The grey office return has two horizontal bands over the pale service frontage.
func _wilenska_office_return(wing: PackedVector2Array, upper: PackedVector2Array) -> void:
	var width := kit_front_out(wing[5], wing[0], _out(wing, wing[5], wing[0]))
	kit_night("office_rows")
	for u: float in kit_rhythm(0.5, width - 0.5, [-1, 3, 3, -1]):
		for y: float in [10.8, 15.35]:
			kit_ribbon(u - 12.4, u + 12.4, _g + y, 1.42, 2.65, WILENSKA_FRAME, WILENSKA_GLASS)
	for edge: int in [2, 4]:
		var next := edge + 1
		width = kit_front_out(wing[edge], wing[next], _out(wing, wing[edge], wing[next]))
		kit_night("office_rows")
		kit_ribbon(0.8, width - 0.8, _g + 17.4, 1.17, 3.1, WILENSKA_FRAME, WILENSKA_GLASS)
		width = kit_front_out(upper[edge], upper[next], _out(upper, upper[edge], upper[next]))
		kit_night("office_rows")
		kit_ribbon(0.8, width - 0.8, _g + 20.45, 1.21, 2.25, WILENSKA_FRAME, WILENSKA_GLASS)


## The pale piers and the light behind them mark the passenger entrance along Solidarności.
func _wilenska_station_entrance(hall: PackedVector2Array, base: PackedVector2Array, foot: float) -> void:
	var width := kit_front_out(hall[0], hall[1], _out(hall, hall[0], hall[1]))
	var bays := kit_rhythm(0.3, width - 0.3, [-1, 3, -1, 2])
	for u: float in [2.05, 8.45, 15.1]:
		var pier := _rect(u, -1.0, 0.46, 0.52)
		_prism(pier, foot, _g + 6.0, WILENSKA_WALL.lightened(0.11), Color.TRANSPARENT)
		_collide(pier)
	_kquad(0.7, width - 0.7, _g + 7.24, _g + 8.80, 0.035, WILENSKA_INK)
	_wilenska_fascia_text(WILENSKA_RAIL_WORD, width * 0.5, _g + 8.57, 0.155, Color("#e0e6eb"))
	kit_night("retail_podium")
	kit_curtain(bays[1] - 2.0, bays[1] + 2.0, _g + 9.2, _g + 13.4, 1.3, 2.1,
			WILENSKA_GLASS, WILENSKA_OFFICE, WILENSKA_FRAME)

	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_night("retail_podium")
	kit_lobby(0.5, width - 0.5, 4.8, Color("#7b8d9c"))
	kit_face(0.135)
	kit_lesenes(0.55, width - 0.55, _g + 0.15, _g + 4.86, 8, WILENSKA_FRAME.darkened(0.24), 0.13)
	kit_face(0.0)
	kit_shade(0.5, width - 0.5, _g + 5.2, 0.45, WILENSKA_INK)


## Merge adjacent font pixels into rectangles so signs stay on the same city mesh as the fascia.
func _wilenska_fascia_text(word: String, centre: float, top: float, pixel: float, colour: Color) -> void:
	var width := PixelFont.width(word)
	var ink := PackedByteArray()
	ink.resize(width * PixelFont.ROWS)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void: ink[row * width + x] = 1)
	var left := centre - width * pixel * 0.5
	for row in PixelFont.ROWS:
		for x in width:
			if ink[row * width + x] == 0:
				continue
			var end := x + 1
			while end < width and ink[row * width + end] != 0:
				end += 1
			var bottom := row + 1
			while bottom < PixelFont.ROWS and _wilenska_ink_run(ink, bottom * width + x, bottom * width + end):
				bottom += 1
			for y in range(row, bottom):
				for col in range(x, end):
					ink[y * width + col] = 0
			_kquad(left + x * pixel, left + end * pixel, top - bottom * pixel, top - row * pixel,
					0.068, colour, M_LAMP)


func _wilenska_ink_run(ink: PackedByteArray, start: int, end: int) -> bool:
	for i in range(start, end):
		if ink[i] == 0:
			return false
	return true
# --- Koneser, the historic works (docs/landmarks/specs/koneser_works.md) ----------------------

enum KoneserBuilding { REKTYFIKACJA, DYREKCJA, SKARBOWY, FILTRACJA, STARY, WARSZTAT, NOWY }

# Interior points of the seven outlines in the north-east graft, in KoneserBuilding order.
const KONESER_ANCHORS := [
	Vector2(1494, -2387), Vector2(1346, -2291), Vector2(1391, -2308), Vector2(1458, -2317),
	Vector2(1441, -2384), Vector2(1317, -2434), Vector2(1471, -2443),
]
const KONESER_ORIGIN := Vector2(1400, -2350)
const KONESER_AXIS := Vector2(0.9686, -0.2486)
const KONESER_CROSS := Vector2(0.2486, 0.9686)
const KONESER_BRICK := Color("#a45b44")
const KONESER_ARCH_BRICK := Color("#ba775c")
const KONESER_STONE := Color("#c9aa91")
const KONESER_FRAME := Color("#3b3937")
const KONESER_GLASS := Color("#526976")
const KONESER_AMBER := Color("#edaa63")
const KONESER_SHOP := Color("#dfbc8b")
const KONESER_ZINC := Color("#65747c")
const KONESER_SLATE := Color("#56616b")
const KONESER_FLAT := Color("#484e53")


## Separate replacement rings drop the original LoD2 runs and OSM shells. On the old map
## the works lie beyond the north-east edge and the first probe has no outline.
func _find_koneser_works() -> void:
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in KONESER_ANCHORS:
		var outline := _outline_at(at)
		if outline.is_empty():
			return
		outlines.append(outline)
	_add_site("koneser_works", outlines)


func _build_koneser_works(site: Dictionary) -> void:
	var outlines: Array[PackedVector2Array] = site["zone"]
	_mode = M_STONE
	_koneser_rektyfikacja(outlines[KoneserBuilding.REKTYFIKACJA])
	_koneser_gate(outlines[KoneserBuilding.DYREKCJA])
	_koneser_street(outlines[KoneserBuilding.SKARBOWY], outlines[KoneserBuilding.FILTRACJA])
	_koneser_warehouses(outlines)
	for outline in outlines:
		_collide(outline)


## The pitched roof runs along the current frame's u-axis.
func _koneser_gabled_mass(plan: Rect2, eave: float, ridge: float, roof: Color) -> void:
	_prism(_lrect(plan), _g - 0.85, _g + eave, KONESER_BRICK, Color.TRANSPARENT)
	_gable(plan.position.x, plan.end.x, plan.get_center().y, plan.size.y * 0.5,
			_g + eave, ridge - eave, KONESER_BRICK, roof)


func _koneser_hipped_mass(plan: Rect2, eave: float, ridge: float, roof: Color) -> void:
	_prism(_lrect(plan), _g - 0.85, _g + eave, KONESER_BRICK, Color.TRANSPARENT)
	var centre := plan.get_center()
	_hip(centre.x, centre.y, plan.size.x * 0.5, plan.size.y * 0.5, _g + eave, ridge - eave, roof)


func _koneser_face(ring: PackedVector2Array, edge: int) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	kit_front_out(a, b, _out(ring, a, b))
	kit_night("public_dark")


## The arched brick openings take the dressed kit part. Screened returns keep the bay rhythm
## with bare panes, saving the frames and arch surrounds for the public sides.
func _koneser_bays(rhythm: Array, sills: Array, hw: float, height: float, arched := true) -> void:
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for sill: float in sills:
		if not arched:
			kit_panes(bays, [_g + sill], hw * 2.0, height, KONESER_GLASS)
			continue
		for u: float in bays:
			kit_tenement_window(u, _g + sill, height, hw, KONESER_FRAME, KONESER_ARCH_BRICK,
					Head.ARCH, KONESER_GLASS, Bars.MULLION)


func _koneser_courses(levels: Array, eave: float, plinth := 0.42) -> void:
	_kquad(0.04, _front_w - 0.04, _g + 0.04, _g + plinth, 0.055, KONESER_FRAME.lightened(0.09))
	for level: float in levels:
		_kquad(0.05, _front_w - 0.05, _g + level, _g + level + 0.20, 0.067, KONESER_STONE)
	kit_shade(0.05, _front_w - 0.05, _g + eave - 0.16, 0.18, KONESER_BRICK)
	_kquad(0.04, _front_w - 0.04, _g + eave - 0.16, _g + eave - 0.01, 0.065, KONESER_ARCH_BRICK)


## The tall cross-range sits between the low wings. The chimney has its own foot in the
## narrow service gap east of the boiler hall.
func _koneser_rektyfikacja(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	var core_plan := Rect2(87.9, -16.7, 24.0, 12.6)
	var core := _lrect(core_plan)
	# The first wall takes only the low wash. The shared wall builder clips this part out of the
	# mass behind it, leaving the upper brick and the service faces in ordinary stone.
	kit_flood(FLOOD_CREAM)
	_wall(core[3], core[0], _g - 0.85, _g + 4.56, -KONESER_AXIS, KONESER_BRICK)
	_flood = false
	_koneser_gabled_mass(core_plan, 20.2, 22.8, KONESER_ZINC)
	_lbox(99.9, -10.4, 7.5, 1.25, _g + 22.15, _g + 23.45, KONESER_SLATE)
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_CROSS)
	var receiving := _lrect(Rect2(-35.9, -112.0, 19.2, 24.0))
	_prism(receiving, _g - 0.85, _g + 9.5, KONESER_BRICK, Color.TRANSPARENT)
	_frustum(receiving, _g + 9.5, _rect(-26.3, -100.0, 7.5, 0.15), _g + 12.3, KONESER_ZINC, KONESER_ZINC)
	var boiler_plan := Rect2(-4.1, -111.8, 19.1, 23.9)
	var boiler := _lrect(boiler_plan)
	_koneser_gabled_mass(boiler_plan, 9.6, 13.3, KONESER_ZINC.lightened(0.06))
	_koneser_museum_fronts(core, receiving, boiler)

	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	var chimney_at := Vector2(1512.0, -2399.0)
	_g = map.terrain_height(chimney_at.x, chimney_at.y)
	var chimney_local := _local(chimney_at)
	var foot := _rect(chimney_local.x, chimney_local.y, 1.95, 1.95)
	var brick := Color("#814d3e")
	_prism(foot, _g - 0.85, _g + 3.3, brick, brick)
	_collide(foot)
	var base := _circle(chimney_at, 1.51, 8)
	var neck := _circle(chimney_at, 0.98, 8)
	_frustum(base, _g + 3.3, neck, _g + 34.1, brick)
	_frustum(neck, _g + 34.1, _circle(chimney_at, 1.08, 8), _g + 35.0,
			brick.darkened(0.10), brick.darkened(0.55))


func _koneser_museum_fronts(core: PackedVector2Array, receiving: PackedVector2Array,
		boiler: PackedVector2Array) -> void:
	_koneser_face(core, 3)
	_koneser_bays([1, 1], [5.0, 9.45, 14.05], 0.83, 2.65)
	kit_gateway(_front_w * 0.5, _g + 0.28, 2.20, 1.55, KONESER_ARCH_BRICK)
	_koneser_courses([4.36, 13.37], 20.2, 0.08)
	_koneser_face(core, 1)
	_koneser_bays([1, 1], [1.12, 5.0, 9.45, 14.05], 0.77, 2.65, false)
	_koneser_courses([4.36, 13.37], 20.2)
	for edge: int in [0, 2]:
		_koneser_face(core, edge)
		_koneser_bays([1, 1, 1.25, 1, 1], [10.32, 14.57], 0.75, 2.50, false)
		_koneser_courses([14.1], 20.2)

	_koneser_face(receiving, 2)
	_koneser_bays([1, 1, 1.12, 1, 1, 1.15, 1], [0.95, 5.02], 0.60, 2.15)
	_koneser_courses([4.18], 9.5)
	_koneser_face(boiler, 2)
	_koneser_bays([1.15, 1, 1, 1, 1.13], [1.03, 5.06], 0.71, 2.18)
	_koneser_courses([4.18], 9.6)
	for ring: PackedVector2Array in [receiving, boiler]:
		_koneser_face(ring, 0)
		_koneser_bays([1, 1, -0.95, 1, 1], [1.01, 5.1], 0.65, 2.18, false)
		_koneser_courses([4.18], 9.5)
	_koneser_face(receiving, 3)
	_koneser_bays([1, 1, 1.2, 1, 1], [1.03, 5.08], 0.67, 2.15, false)
	_koneser_courses([4.18], 9.5)

	# The tall window and its glazed entrance read as one axis on the southern gable.
	_koneser_face(boiler, 1)
	_koneser_bays([1, 1, -2, 1, 1], [1.03, 5.05], 0.71, 2.14)
	var centre := _front_w * 0.5
	kit_tenement_window(centre, _g + 0.34, 6.25, 1.72, KONESER_FRAME,
			KONESER_ARCH_BRICK, Head.ARCH, KONESER_GLASS, Bars.THIRDS)
	kit_face(0.07)
	kit_lobby(centre - 1.18, centre + 1.18, 2.88, KONESER_AMBER)
	_kquad(centre - 0.045, centre + 0.045, _g + 0.15, _g + 2.83, 0.217, KONESER_FRAME)
	kit_face(0.145)
	kit_shade(centre - 1.45, centre + 1.45, _g + 3.06, 0.15, KONESER_BRICK)
	kit_face(0.0)
	_koneser_courses([], 9.6, 0.08)


func _koneser_gate(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	var lodge_at := Vector2(1365, -2273)
	var range_axis := Vector2(-0.734, -0.679)
	kit_front(lodge_at, lodge_at + range_axis)
	var dyrekcja := Rect2(8.6, -2.8, 41.7, 14.6)
	var range_ring := _lrect(dyrekcja)
	_koneser_hipped_mass(dyrekcja, 10.0, 13.2, KONESER_SLATE)
	_lbox(31.0, 4.5, 12.0, 0.67, _g + 12.75, _g + 13.8, KONESER_ZINC)
	var lodge := Rect2(-4.1, -1.9, 13.0, 9.5)
	var lodge_ring := _lrect(lodge)
	_koneser_gabled_mass(lodge, 7.4, 10.7, KONESER_SLATE)
	# The steep roof behind the lodge's gable and the small corner turret.
	_hip(1.4, 3.1, 2.3, 2.8, _g + 8.9, 5.8, KONESER_SLATE)
	var turret_at := _w(-1.6, -1.55)
	var turret := _circle(turret_at, 1.08, 8)
	_prism(turret, _g - 0.85, _g + 6.4, KONESER_BRICK.darkened(0.08), Color.TRANSPARENT)
	_pyramid(turret, _g + 6.4, _g + 9.8, KONESER_SLATE)
	# A transverse gable above the administrative wing's west entrance.
	kit_front(lodge_at, lodge_at + Vector2(0.679, -0.734))
	_gable(-2.86, 4.5, -15.8, 4.45, _g + 10.0, 3.55, KONESER_BRICK, KONESER_SLATE, false)

	_koneser_gate_fronts(range_ring, lodge_ring)
	kit_front(Vector2(1370.3, -2271.4), Vector2(1370.3, -2271.4) + KONESER_AXIS)
	for u: float in [0.0, 9.4]:
		var pier := _rect(u, 0.0, 0.59, 0.66)
		_prism(pier, _g - 0.85, _g + 3.25, KONESER_BRICK.darkened(0.12), KONESER_SLATE)
		_collide(pier)
		_lbox(u, 0.0, 0.64, 0.71, _g + 2.83, _g + 3.00, KONESER_STONE)
		_lbox(u, 0.0, 0.13, 0.15, _g + 3.22, _g + 5.14, KONESER_FRAME)
		kit_face(0.66)
		_kquad(u - 0.24, u + 0.24, _g + 2.08, _g + 2.52, 0.73, KONESER_FRAME)
		kit_edge_line(Vector2(u - 0.16, _g + 2.30), Vector2(u + 0.16, _g + 2.30),
				KONESER_AMBER, 0.22)
	# The gate is open. Only its overhead ironwork and the lanterns span the entrance.
	for y: float in [3.84, 4.44, 5.07]:
		_lbox(4.7, 0.0, 4.7, 0.105, _g + y, _g + y + 0.10, KONESER_FRAME)
	for u: float in [0.84, 1.71, 2.58, 3.45, 4.32, 5.08, 5.95, 6.82, 7.69, 8.56]:
		_lbox(u, 0.0, 0.039, 0.08, _g + 3.94, _g + 5.07, KONESER_FRAME)


func _koneser_gate_fronts(range_ring: PackedVector2Array, lodge: PackedVector2Array) -> void:
	_koneser_face(range_ring, 0)
	_koneser_bays([1, 1, 1, 1, 1.12, 1, 1, 1, 1.65, 1],
			[1.35, 5.4], 0.64, 2.17)
	_koneser_courses([4.53, 9.03], 10.0)
	_koneser_face(range_ring, 2)
	_koneser_bays([1, 1, 1, 1, 1.15, 1, 1, 1, 1.25, 1], [1.38, 5.55], 0.69, 2.22, false)
	_koneser_courses([4.53], 10.0)
	_koneser_face(range_ring, 1)
	_koneser_bays([1, -0.75, 1, 1], [1.38, 5.55], 0.68, 2.12, false)
	_koneser_courses([4.53], 10.0)
	for edge: int in [0, 2]:
		_koneser_face(lodge, edge)
		_koneser_bays([1, 1, -0.72, 1], [1.32], 0.59, 1.83)
		_koneser_courses([4.7], 7.4)

	_koneser_face(lodge, 3)
	var bays := kit_rhythm(0.65, _front_w - 0.65, [-0.95, 2.1, 1.3])
	var door := bays[0]
	kit_gateway(door, _g + 0.30, 2.92, 1.11, KONESER_STONE, false)
	_ktri(door - 1.41, _g + 3.52, door + 1.41, _g + 3.52, door, _g + 5.24,
			0.03, KONESER_STONE)
	_ktri(door - 1.11, _g + 3.22, door + 1.11, _g + 3.22, door, _g + 4.91,
			0.055, KONESER_FRAME.darkened(0.36))
	_kquad(door - 0.035, door + 0.035, _g + 0.40, _g + 3.19, 0.104, KONESER_FRAME.lightened(0.24))
	kit_casement(bays[1], _g + 1.54, 1.59, 0.37, KONESER_FRAME,
			KONESER_GLASS, Bars.MULLION, true, KONESER_ARCH_BRICK)
	kit_shade(0.06, _front_w - 0.06, _g + 6.03, 0.15, KONESER_BRICK)
	kit_ledge(0.04, _front_w - 0.04, _g + 6.04, 0.23, KONESER_STONE, 0.15)
	_koneser_courses([], 7.4, 0.08)


func _koneser_street(skarbowy: PackedVector2Array, filtracja: PackedVector2Array) -> void:
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	_g = _ground_under(skarbowy)
	var west_yard := Rect2(-38.5, 19.3, 14.5, 20.8)
	var east_yard := Rect2(-5.0, 19.5, 14.7, 20.6)
	var west_hip := _lrect(west_yard)
	var east_hip := _lrect(east_yard)
	_koneser_hipped_mass(west_yard, 10.7, 14.3, KONESER_ZINC)
	_koneser_hipped_mass(east_yard, 10.7, 14.3, KONESER_ZINC)
	var connector := _lrect(Rect2(-24.0, 19.9, 19.0, 20.25))
	_prism(connector, _g - 0.85, _g + 10.5, KONESER_BRICK, Color("#827d74"))
	var street := _lpoly([[-38.7, 40.15], [15.25, 40.15], [15.02, 58.25], [-38.7, 58.25]])
	_prism(street, _g - 0.85, _g + 16.1, KONESER_BRICK.darkened(0.06), KONESER_FLAT)
	var attic := _ring_out(street, -1.5)
	_prism(attic, _g + 16.1, _g + 19.8, KONESER_FLAT, KONESER_FLAT)
	_koneser_hotel_fronts(street, attic, connector, west_hip, east_hip)

	_g = _ground_under(filtracja)
	var body := _simplify(filtracja, 0.22)
	_prism(body, _g - 0.85, _g + 17.8, KONESER_BRICK.darkened(0.11), Color("#73787a"))
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_AXIS)
	_lbox(43.5, 47.8, 22.7, 5.9, _g + 17.8, _g + 19.6, KONESER_FLAT)
	_koneser_filtracja_fronts(body)


func _koneser_hotel_fronts(street: PackedVector2Array, attic: PackedVector2Array,
		connector: PackedVector2Array, west_hip: PackedVector2Array, east_hip: PackedVector2Array) -> void:
	for shoulder: PackedVector2Array in [west_hip, east_hip]:
		_koneser_face(shoulder, 0)
		_koneser_bays([1, 1.4, 1], [1.0, 5.25], 0.72, 2.30)
		_koneser_courses([4.21, 9.25], 10.7)
	_koneser_face(west_hip, 3)
	_koneser_bays([1, 1, -0.75, 1, 1], [1.0, 5.25], 0.70, 2.15, false)
	_koneser_courses([4.21], 10.7)
	_koneser_face(east_hip, 1)
	_koneser_bays([1, 1, 1, 1], [1.0, 5.25], 0.70, 2.15, false)
	_koneser_courses([4.21], 10.7)
	_koneser_face(connector, 0)
	_koneser_bays([1, 1, 1.4, 1, 1], [1.15, 5.3], 0.64, 2.42, false)
	_koneser_courses([4.21], 10.5)

	_koneser_face(street, 2)
	kit_night("hotel_grid")
	var bays := kit_rhythm(2.1, _front_w - 1.35, [1, 1, 1.07, 1, -0.85, 1, 1, 1, 1.13])
	kit_casements(bays, [_g + 4.85, _g + 8.45, _g + 12.02], 2.34, 0.72,
			KONESER_FRAME, KONESER_GLASS, Bars.NONE, false)
	for u: float in bays:
		if absf(u - _front_w * 0.5) > 4.2:
			kit_shopfront(u, _g + 0.43, _g + 3.39, 1.14, KONESER_FRAME, KONESER_GLASS,
					KONESER_BRICK.darkened(0.12))
	var mid := _front_w * 0.5 - 1.4
	kit_gateway(mid, _g + 0.1, 3.38, 1.60, KONESER_FRAME, false)
	kit_lobby(mid - 1.32, mid + 1.32, 3.04, KONESER_AMBER)
	kit_shade(0.8, _front_w - 0.8, _g + 4.32, 0.17, KONESER_BRICK)
	_koneser_courses([], 16.1, 0.08)
	_koneser_face(street, 3)
	kit_night("hotel_grid")
	kit_casements(kit_rhythm(1.25, _front_w - 1.05, [1, -0.8, 1, 1, 1]),
			[_g + 4.85, _g + 8.45, _g + 12.02], 2.3, 0.64, KONESER_FRAME, KONESER_GLASS,
			Bars.NONE, false)
	_koneser_courses([], 16.1)

	for edge: int in [2, 3]:
		_koneser_face(attic, edge)
		kit_ribbon(0.55, _front_w - 0.55, _g + 16.68, 2.41, 2.17, KONESER_FRAME,
				KONESER_GLASS.darkened(0.23))


func _koneser_filtracja_fronts(body: PackedVector2Array) -> void:
	var street_edge := _edge_facing(body, KONESER_CROSS, 35.0)
	_koneser_face(body, street_edge)
	kit_night("office_rows")
	var bays := kit_rhythm(1.35, _front_w - 1.35,
			[1, 1, 1.1, 1, 1, -0.88, 1, 1, 1, 1.1, 1])
	kit_casements(bays, [_g + 5.1, _g + 8.87, _g + 12.64], 2.74, 0.95,
			KONESER_FRAME, KONESER_GLASS, Bars.NONE, false)
	for u: float in bays:
		kit_shopfront(u, _g + 0.45, _g + 3.53, 1.36, KONESER_FRAME, KONESER_GLASS,
				KONESER_BRICK.darkened(0.16))
	kit_shade(0.7, _front_w - 0.7, _g + 4.42, 0.18, KONESER_BRICK)
	_koneser_courses([4.36], 17.8)

	# The glazed return and the upper back sit next to the newer square buildings.
	_koneser_face(body, _edge_facing(body, KONESER_AXIS, 11.0))
	kit_night("office_rows")
	kit_curtain(1.1, _front_w - 1.1, _g + 4.88, _g + 15.62, 2.7, 3.57,
			KONESER_GLASS.darkened(0.12), KONESER_FLAT, KONESER_FRAME)
	_koneser_courses([4.36], 17.8)
	_koneser_face(body, _edge_facing(body, -KONESER_CROSS, 12.0))
	kit_night("office_rows")
	for y: float in [8.05, 13.85]:
		kit_ribbon(0.65, _front_w - 0.65, _g + y, 1.70, 3.6, KONESER_FRAME,
				KONESER_GLASS.darkened(0.14))


func _koneser_warehouses(outlines: Array[PackedVector2Array]) -> void:
	_g = _ground_under(outlines[KoneserBuilding.STARY])
	kit_front(KONESER_ORIGIN, KONESER_ORIGIN + KONESER_CROSS)
	var old_plan := Rect2(-36.5, -60.2, 28.6, 20.7)
	var old_hall := _lrect(old_plan)
	var old_side := _lrect(Rect2(-36.5, -39.5, 28.6, 5.5))
	_koneser_gabled_mass(old_plan, 8.6, 12.0, KONESER_ZINC)
	_prism(old_side, _g - 0.85, _g + 7.3,
			KONESER_BRICK, KONESER_ZINC.darkened(0.1))
	_koneser_old_store_fronts(old_hall, old_side)

	_g = _ground_under(outlines[KoneserBuilding.WARSZTAT])
	var workshop := Vector2(1317, -2434)
	kit_front(workshop, workshop + Vector2(0.821, -0.571))
	var shop_plan := Rect2(-13.4, -9.85, 26.85, 14.1)
	var shop := _lrect(shop_plan)
	var shop_spur := _lrect(Rect2(-1.5, 4.25, 5.1, 3.1))
	_koneser_gabled_mass(shop_plan, 5.1, 7.2, KONESER_SLATE)
	_prism(shop_spur, _g - 0.85, _g + 4.5, KONESER_BRICK, KONESER_SLATE)
	_koneser_face(shop, 2)
	_koneser_bays([1, 1, -2, 1, 1], [1.0], 0.92, 2.45)
	_koneser_courses([4.42], 5.1)
	_koneser_face(shop_spur, 2)
	kit_gateway(_front_w * 0.5, _g + 0.16, 2.52, 0.92, KONESER_ARCH_BRICK)
	_koneser_courses([], 4.5, 0.08)
	_koneser_face(shop, 0)
	_koneser_bays([1, 1, 1.2, 1, 1], [1.1], 0.84, 2.38, false)
	_koneser_courses([4.42], 5.1)
	for edge: int in [1, 3]:
		_koneser_face(shop, edge)
		_koneser_bays([1, -0.6, 1], [1.04], 0.85, 2.42)
		_koneser_courses([4.42], 5.1)

	_g = _ground_under(outlines[KoneserBuilding.NOWY])
	var warehouse := Vector2(1471, -2446)
	kit_front(warehouse, warehouse + Vector2(0.527, 0.850))
	var newer_plan := Rect2(-21.8, -13.5, 44.6, 21.0)
	var annex_plan := Rect2(-21.8, 7.5, 44.4, 7.5)
	var newer := _lrect(newer_plan)
	var annex := _lrect(annex_plan)
	_koneser_gabled_mass(newer_plan, 10.6, 15.0, KONESER_ZINC)
	_koneser_gabled_mass(annex_plan, 7.6, 9.0, KONESER_ZINC.darkened(0.08))
	_koneser_new_store_fronts(newer, annex)


func _koneser_old_store_fronts(hall: PackedVector2Array, side: PackedVector2Array) -> void:
	_koneser_face(hall, 0)
	var rhythm := [1, 1, 1.12, 1, 1, 1.15]
	_koneser_bays(rhythm, [4.38], 0.92, 2.29)
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for i in bays.size():
		var u: float = bays[i]
		if i == 1 or i == 4:
			kit_gateway(u, _g + 0.10, 2.46, 1.02, KONESER_ARCH_BRICK)
			kit_lobby(u - 0.76, u + 0.76, 2.40, KONESER_SHOP, true)
		else:
			kit_shopfront(u, _g + 0.43, _g + 2.95, 1.06, KONESER_FRAME,
					KONESER_GLASS, KONESER_BRICK)
	_koneser_courses([3.82], 8.6, 0.08)
	for edge: int in [1, 3]:
		_koneser_face(hall, edge)
		_koneser_bays([1, 1.74, 1], [0.91, 4.43], 0.77, 2.16)
		_koneser_courses([3.82], 8.6)
	_koneser_face(side, 2)
	_koneser_bays([1, 1, -0.75, 1, 1, 1], [1.02, 4.25], 0.68, 1.68, false)
	_koneser_courses([3.82], 7.3)


func _koneser_new_store_fronts(hall: PackedVector2Array, annex: PackedVector2Array) -> void:
	_koneser_face(annex, 2)
	var rhythm := [1, 1, 1, 1.25, 1, 1, 1, 1.15]
	_koneser_bays(rhythm, [4.18], 0.79, 1.88)
	var bays := kit_rhythm(0.48, _front_w - 0.48, rhythm)
	for i in bays.size():
		var u: float = bays[i]
		if i == 2 or i == 5:
			kit_gateway(u, _g + 0.12, 2.55, 0.95, KONESER_ARCH_BRICK)
			kit_lobby(u - 0.73, u + 0.73, 2.48, KONESER_SHOP, true)
		else:
			kit_tenement_window(u, _g + 0.52, 1.95, 0.75, KONESER_FRAME,
					KONESER_ARCH_BRICK, Head.ARCH, KONESER_GLASS, Bars.MULLION)
	_koneser_courses([3.76], 7.6, 0.08)
	_koneser_face(hall, 0)
	_koneser_bays([1, 1, 1, 1, -0.76, 1, 1, 1, 1], [1.08, 5.33], 0.73, 2.33, false)
	_koneser_courses([4.33, 9.71], 10.6)
	_koneser_face(hall, 1)
	_koneser_bays([1, 1.6, 1, 1], [1.02, 5.28], 0.84, 2.31)
	_koneser_courses([4.33, 9.71], 10.6)
	_koneser_face(hall, 3)
	_koneser_bays([1, 1.3, -1, 1, 1], [1.05, 5.31], 0.77, 2.32, false)
	_koneser_courses([4.33, 9.71], 10.6)
# --- Bazylika Najświętszego Serca Jezusowego (docs/landmarks/specs/bazylika_nsj.md) -----------

const NSJ_OSM_NAMES := ["Bazylika pw. Najświętszego Serca Jezusowego",
		"Bazylika Najświętszego Serca Jezusowego", "Bazylika Najświętszego Serca Jezusowego w Warszawie"]
const NSJ_ORIGIN := Vector2(2396.8, -2729.7)
const NSJ_AXIS := Vector2(0.904, -0.427)
const NSJ_CHAPEL := Rect2(39.5, -25.6, 16.8, 14.0)
const NSJ_SOUTH_RETURN := Rect2(41.65, 12.4, 17.15, 8.5)
const NSJ_TOWER := Rect2(32.3, 14.6, 9.4, 9.4)
const NSJ_WALL := Color("#d7cbab")
const NSJ_STONE := Color("#a18d70")
const NSJ_COPPER := Color("#91a78d")
const NSJ_DOME := Color("#6c9e95")
const NSJ_PORTICO_ROOF := Color("#545a60")
const NSJ_FRAME := Color("#484a44")
const NSJ_GLASS := Color("#566163")
const NSJ_CLERESTORY := [-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65]


## Register only on a map that has the church. The smaller zones cover the chapel and tower
## even if a map gives those their own parts. Each zone masks both OSM and LoD2 by run centre.
func _find_bazylika_nsj() -> void:
	for name: String in NSJ_OSM_NAMES:
		var outline := _landmark_near(name, Vector2(2426.0, -2747.0), 48.0)
		if outline.size() >= 3:
			kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
			_add_site("bazylika_nsj", [outline, _lrect(NSJ_CHAPEL), _lrect(NSJ_TOWER)])
			return


func _build_bazylika_nsj(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
	var nave := _lrect(Rect2(6.5, -8.2, 56.5, 16.4))
	for i in nave.size():
		var a := nave[i]
		var b := nave[(i + 1) % nave.size()]
		if i == 3:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, _g + 22.0, _out(nave, a, b), NSJ_WALL)
		_flood = false
	_gable(63.0, 6.5, 0.0, 8.2, _g + 22.0, 4.1, NSJ_WALL, NSJ_COPPER, false)
	_collide(nave)
	_nsj_aisle(-1.0, NSJ_COPPER.darkened(0.18).lerp(Color("#59676b"), 0.45))
	_nsj_aisle(1.0, NSJ_COPPER.darkened(0.09))

	var deck := _lrect(Rect2(0.0, -15.0, 6.9, 30.0))
	kit_flood(FLOOD_CREAM)
	_prism(deck, _g + 11.65, _g + 12.6, NSJ_WALL, NSJ_PORTICO_ROOF)
	_soffit(deck, _g + 11.65, NSJ_WALL.darkened(0.1))
	_flood = false
	for tier in 6:
		var front := -4.8 + 0.64 * tier
		var landing := _lrect(Rect2(front, -14.65, 6.5 - front, 29.3))
		var foot := _g - 0.68 if tier == 0 else _g + 0.58 + (tier - 1) * 0.404
		_prism(landing, foot, _g + 0.6 + tier * 0.404,
				NSJ_STONE, NSJ_STONE.lightened(0.08))
		if tier == 0:
			_collide_span(landing, _g - 0.68, _g + 0.6)
	kit_flood(FLOOD_CREAM)
	_nsj_entry(nave, deck)
	_flood = false
	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)

	var return_c := NSJ_SOUTH_RETURN.get_center()
	var has_return := Geometry2D.is_point_in_polygon(_wl(return_c), outline)
	if has_return:
		var return_ring := _lrect(NSJ_SOUTH_RETURN)
		_prism(return_ring, _g - 0.7, _g + 12.0, NSJ_WALL, Color.TRANSPARENT)
		_hip(return_c.x, return_c.y, NSJ_SOUTH_RETURN.size.x * 0.5, NSJ_SOUTH_RETURN.size.y * 0.5,
				_g + 12.0, 2.4, NSJ_COPPER)
		_collide(return_ring)
	_nsj_rear_apse(62.7, 0.0, 5.5, 15.8, 21.0)
	for side: float in [-1.0, 1.0]:
		_nsj_rear_apse(58.5, side * 10.7, 3.1, 10.5, 13.0)
	_nsj_chapel()
	_nsj_tower()
	_nsj_aisle_faces(has_return)


## The steps, colonnade and two-level composition on Otwocka.
func _nsj_entry(nave: PackedVector2Array, deck: PackedVector2Array) -> void:
	var west := _out(deck, deck[3], deck[0])
	var width := kit_front_out(deck[3], deck[0], west)
	kit_colonnade(1.45, width - 1.45, 10, -0.62, _g + 2.61, _g + 11.7,
			NSJ_WALL.lightened(0.07), 0.52, Order.CORINTHIAN)
	kit_shade(0.12, width - 0.12, _g + 12.36, 0.19, NSJ_WALL)

	width = kit_front_out(nave[3], nave[0], west)
	kit_night("public_dark")
	kit_pediment(width * 0.5, width * 0.5, _g + 22.0, 4.1, NSJ_WALL.lightened(0.08),
			NSJ_COPPER, 0.15, NSJ_WALL.lerp(NSJ_STONE, 0.28))
	kit_shade(0.2, width - 0.2, _g + 21.95, 0.3, NSJ_WALL)
	kit_shade(0.2, width - 0.2, _g + 12.08, 0.45, NSJ_WALL)
	var upper := kit_rhythm(0.0, width, [-1.4, 1, 1, 1, -1.4])
	kit_shade(upper[0] - 1.13, upper[2] + 1.13, _g + 20.0, 4.7, NSJ_WALL)
	kit_casements(upper, [_g + 15.55], 4.15, 0.89, NSJ_FRAME, NSJ_GLASS, Bars.MULLION)
	var stone := NSJ_WALL.lerp(NSJ_STONE, 0.45)
	kit_face(0.02)
	kit_lesenes(upper[0] + 1.06, upper[2] - 1.06, _g + 15.25, _g + 20.35, 2, stone, 0.45)
	kit_face(0.0)
	for u: float in kit_rhythm(3.0, width - 3.0, [1, 1.35, 1]):
		kit_gateway(u, _g + 2.63, 3.9, 1.04, NSJ_STONE, false)
		_kquad(u - 0.94, u + 0.94, _g + 2.68, _g + 6.45, 0.08, NSJ_FRAME.darkened(0.13))


func _nsj_aisle_faces(has_return: bool) -> void:
	for side: float in [-1.0, 1.0]:
		kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
		var out := _b * side
		var nave_start := _w(6.5, side * 8.2)
		var nave_end := _w(63.0, side * 8.2)
		var aisle_start := _w(6.7, side * 14.9)
		var aisle_end := _w(58.5, side * 14.9)
		var width := kit_front_out(nave_start, nave_end, out)
		kit_night("public_dark", 22.0)
		kit_shade(0.08, width - 0.08, _g + 21.94, 0.32, NSJ_WALL)
		var rhythm := NSJ_CLERESTORY.duplicate()
		if side < 0:
			rhythm.insert(rhythm.size() - 1, 1)
		for u: float in kit_rhythm(0.7, width - 0.7, rhythm):
			kit_round_window(_w(u, 0.0), _a, _b, _g + 16.23, _g + 19.28, 0.73,
					NSJ_WALL.lightened(0.11), NSJ_GLASS)
			if side > 0:
				_kquad(u - 0.065, u + 0.065, _g + 16.23, _g + 19.78, 0.13, NSJ_FRAME)

		width = kit_front_out(aisle_start, aisle_end, out)
		kit_night("public_dark", 11.8)
		var start := 1.4 if side > 0 else 12.1
		var end := 26.6 if side > 0 else width - 0.9
		var lower := [1, 1, 1, 1] if side > 0 else [1, 1, 1, 1, 1, 1]
		kit_shade(start, end, _g + 11.74, 0.3, NSJ_WALL)
		kit_shade(start, end, _g + 3.48, 0.18, NSJ_WALL)
		kit_lesenes(start, end, _g + 3.52, _g + 11.42, 7, NSJ_WALL.lerp(NSJ_STONE, 0.48), 0.66)
		for u: float in kit_rhythm(start, end, lower):
			_arch_panel(_w(u, 0.0), _a, _b, 0.72, _g + 0.78, _g + 1.94,
					NSJ_FRAME, 0.08, _lit(u, _g + 0.78))

	kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
	var rear := _lrect(Rect2(6.5, -8.2, 56.5, 16.4))
	var span := kit_front_out(rear[1], rear[2], _a)
	kit_night("public_dark", 26.1)
	kit_panes(kit_rhythm(span * 0.35, span * 0.65, [0.7, 1, 0.7]), [_g + 22.49],
			0.53, 1.06, NSJ_FRAME, 0.07, false)
	if has_return:
		kit_front(NSJ_ORIGIN, NSJ_ORIGIN + NSJ_AXIS)
		var ring := _lrect(NSJ_SOUTH_RETURN)
		span = kit_front_out(ring[2], ring[3], _b)
		kit_night("public_dark", 12.0)
		var bays := kit_rhythm(0.4, span - 0.4, [0.8, 1, 1, 1, 0.9])
		var sash := NSJ_WALL.lightened(0.28)
		kit_casements(bays, [_g + 0.78, _g + 8.64], 1.35, 0.49, sash,
				NSJ_GLASS, Bars.NONE, false)
		kit_casements(bays, [_g + 4.08], 2.2, 0.56, sash, NSJ_GLASS, Bars.NONE, false)


## Lower aisle walls and the single roof plane running up to the clerestory.
func _nsj_aisle(side: float, roof: Color) -> void:
	var outer := 14.9 * side
	var inner := 8.08 * side
	var front := 6.7
	var back := 58.5
	var edge := _lrect(Rect2(front, minf(inner, outer), back - front, absf(outer - inner)))
	var low := _g + 11.8
	var high := _g + 15.7
	_prism(edge, _g - 0.8, low, NSJ_WALL, Color.TRANSPARENT)
	_collide(edge)
	var a := _w(front, outer)
	var b := _w(back, outer)
	var c := _w(back, inner)
	var d := _w(front, inner)
	var pa := Vector3(a.x, low, a.y)
	var pb := Vector3(b.x, low, b.y)
	var pc := Vector3(c.x, high, c.y)
	var pd := Vector3(d.x, high, d.y)
	var norm := (Vector3(_b.x * side, 0.0, _b.y * side) * (high - low)
			+ Vector3.UP * absf(outer - inner)).normalized()
	_quad(pa, pb, pc, pd, norm, roof)
	var along := Vector3(_a.x, 0.0, _a.y)
	_tri(pa, Vector3(d.x, low, d.y), pd, -along, NSJ_WALL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	_tri(pb, Vector3(c.x, low, c.y), pc, along, NSJ_WALL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


## The sanctuary tapers to three semicircular volumes beneath the east gable.
func _nsj_rear_apse(u: float, v: float, radius: float, eave: float, peak: float) -> void:
	var ring := PackedVector2Array()
	for i in 9:
		var angle := -PI * 0.5 + i * PI / 8.0
		ring.append(_w(u + cos(angle) * radius, v + sin(angle) * radius))
	_prism(ring, _g - 0.7, _g + eave, NSJ_WALL, Color.TRANSPARENT)
	_collide(ring)
	var c := _w(u, v)
	var apex := Vector3(c.x, _g + peak, c.y)
	for i in 8:
		var a := Vector3(ring[i].x, _g + eave, ring[i].y)
		var b := Vector3(ring[i + 1].x, _g + eave, ring[i + 1].y)
		var normal := (b - a).cross(apex - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, apex, normal, NSJ_DOME, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


func _nsj_chapel() -> void:
	var shoulder := _lrect(NSJ_CHAPEL)
	var shoulder_c := NSJ_CHAPEL.get_center()
	var c := _w(47.9, -19.25)
	_prism(shoulder, _g - 0.7, _g + 15.2, NSJ_WALL, Color.TRANSPARENT)
	_hip(shoulder_c.x, shoulder_c.y, NSJ_CHAPEL.size.x * 0.5, NSJ_CHAPEL.size.y * 0.5,
			_g + 15.2, 1.55, NSJ_COPPER.darkened(0.09))
	_collide(shoulder)
	var drum := _circle(c, 6.1, 16)
	var drum_stone := NSJ_WALL.lightened(0.09).lerp(NSJ_DOME, 0.14)
	_prism(drum, _g + 15.2, _g + 22.3, drum_stone, Color.TRANSPARENT)
	kit_night("public_dark", 22.3)
	for i in range(0, drum.size(), 2):
		var a := drum[i]
		var b := drum[i + 1]
		kit_round_window((a + b) * 0.5, (b - a).normalized(), _out(drum, a, b),
				_g + 17.68, _g + 19.7, 0.56, drum_stone.lightened(0.13), NSJ_GLASS)
	var lower_curve := _circle(c, 5.75, 16)
	var upper_curve := _circle(c, 4.2, 16)
	var neck := _circle(c, 1.55, 16)
	_frustum(drum, _g + 22.3, lower_curve, _g + 24.1, NSJ_DOME)
	_frustum(lower_curve, _g + 24.1, upper_curve, _g + 26.6, NSJ_DOME)
	_frustum(upper_curve, _g + 26.6, neck, _g + 29.0, NSJ_DOME)
	_prism(neck, _g + 29.0, _g + 30.9, NSJ_DOME.darkened(0.18), Color.TRANSPARENT)
	_pyramid(neck, _g + 30.9, _g + 32.0, NSJ_DOME.darkened(0.12))

	var lobe := _circle(_w(47.9, -25.45), 3.7, 12)
	_prism(lobe, _g - 0.7, _g + 12.1, NSJ_WALL, Color.TRANSPARENT)
	_pyramid(lobe, _g + 12.1, _g + 14.8, NSJ_DOME)
	_collide(lobe)


func _nsj_tower() -> void:
	var c := NSJ_TOWER.get_center()
	_prism(_lrect(NSJ_TOWER), _g - 0.7, _g + 12.0, NSJ_WALL, NSJ_STONE)
	_lbox(c.x, c.y, 4.25, 4.25, _g + 12.0, _g + 34.8, NSJ_WALL)
	_lbox(c.x, c.y, 3.95, 3.95, _g + 34.8, _g + 43.0, NSJ_WALL.lightened(0.05))
	_lbox(c.x, c.y, 3.55, 3.55, _g + 43.0, _g + 48.8, NSJ_WALL.lightened(0.08))
	# Four structural piers frame the open belfry.
	for du: float in [-2.35, 2.35]:
		for dv: float in [-2.35, 2.35]:
			_lbox(c.x + du, c.y + dv, 0.9, 0.9, _g + 48.8, _g + 56.2, NSJ_WALL.lightened(0.08))
	_lbox(c.x, c.y, 3.45, 3.45, _g + 56.1, _g + 57.5, NSJ_WALL)
	var cupola := _circle(_wl(c), 2.05, 12)
	var cap := _circle(_wl(c), 0.9, 12)
	_frustum(_rect(c.x, c.y, 3.45, 3.45), _g + 57.5, _rect(c.x, c.y, 1.95, 1.95),
			_g + 59.0, NSJ_DOME, NSJ_DOME)
	_prism(cupola, _g + 59.0, _g + 61.6, NSJ_DOME.lerp(NSJ_WALL, 0.25), Color.TRANSPARENT)
	_frustum(cupola, _g + 61.6, cap, _g + 63.5, NSJ_DOME.darkened(0.21))
	_pyramid(cap, _g + 63.5, _g + 65.0, NSJ_DOME.darkened(0.25))
	var at := _wl(c)
	kit_aviation([Vector3(at.x, _g + 65.21, at.y)], 0.52)
	var base := _lrect(NSJ_TOWER)
	_collide(base)
	_nsj_campanile_faces(base, _rect(c.x, c.y, 4.25, 4.25),
			_rect(c.x, c.y, 3.95, 3.95), _rect(c.x, c.y, 3.55, 3.55),
			_rect(c.x, c.y, 3.25, 3.25), _a, _b)


## The finished tower’s arched stages, clock fields and stone belfry spandrels.
func _nsj_campanile_faces(base: PackedVector2Array, shaft: PackedVector2Array, upper: PackedVector2Array,
		clock: PackedVector2Array, belfry: PackedVector2Array, east: Vector2, street: Vector2) -> void:
	for i in shaft.size():
		var j := (i + 1) % shaft.size()
		var out := _out(shaft, shaft[i], shaft[j])
		var prominent := out.dot(street) > 0.7 or out.dot(east) > 0.7
		var width := kit_front_out(shaft[i], shaft[j], out)
		var mid := kit_rhythm(0.0, width, [-1, 1, -1])[0]
		var rows := [16.4, 26.7] if prominent else [26.7]
		for sill: float in rows:
			_arch_panel(_w(mid, 0.0), _a, _b, 0.99, _g + sill, _g + sill + 3.7,
					NSJ_FRAME, 0.08, M_STONE)
		for band: float in [24.95, 34.54]:
			kit_shade(0.09, width - 0.09, _g + band, 0.32, NSJ_STONE)

		width = kit_front_out(upper[i], upper[j], out)
		_arch_panel(_w(width * 0.5, 0.0), _a, _b, 1.07, _g + 35.68, _g + 41.1,
				NSJ_FRAME, 0.08, M_STONE)
		if prominent:
			kit_shade(0.09, width - 0.09, _g + 42.8, 0.26, NSJ_STONE)
			width = kit_front_out(clock[i], clock[j], out)
			var u := width * 0.5
			var at := _w(u, 0.08)
			var n := Vector3(_b.x, 0.0, _b.y)
			var y := _g + 46.35
			_disc(Vector3(at.x, y, at.y), n, 1.08, 8, Color("#a7b4b1"))
			_kquad(u - 0.045, u + 0.045, y, y + 0.72, 0.13, NSJ_FRAME)
			_kquad(u - 0.46, u, y - 0.045, y + 0.045, 0.13, NSJ_FRAME)

		# Set the frame slightly inboard so the arch has a positive outward local coordinate.
		width = kit_front_out(belfry[i] - out * 0.12, belfry[j] - out * 0.12, out)
		_arch(1.81, width - 1.81, 0.12, _g + 52.8, _g + 56.21, NSJ_WALL.lightened(0.08))

		if out.dot(street) > 0.7:
			width = kit_front_out(base[i], base[j], out)
			kit_gateway(width * 0.5, _g + 0.65, 3.72, 1.06, NSJ_STONE, false)
			kit_pediment(width * 0.5, 1.52, _g + 4.68, 0.66, NSJ_WALL, NSJ_STONE, 0.18)
# --- Ząbkowska, Targowa to Brzeska (docs/landmarks/specs/zabkowska_*.md) ----------------------------

const ZABKOWSKA_ORIGIN := Vector2(943.0, -2023.0)
const ZABKOWSKA_AXIS := Vector2(0.84, -0.5425864)
const ZABKOWSKA_BRICK := Color("#a47b69")
const ZABKOWSKA_SLATE := Color("#555962")
const ZABKOWSKA_ZINC := Color("#8d97a3")

## Interior anchors of the exact mapped ranges we replace, in street order by group.
const ZABKOWSKA_OUTLINES := {
	"zabkowska_north_targowa": [Vector2(995, -2081), Vector2(995, -2105), Vector2(974, -2105),
		Vector2(1012, -2096), Vector2(1006, -2113), Vector2(1015, -2116), Vector2(994, -2121),
		Vector2(1036, -2108), Vector2(1060, -2120)],
	"zabkowska_north_brzeska": [Vector2(1091, -2140), Vector2(1077, -2161), Vector2(1111, -2152),
		Vector2(1095, -2164), Vector2(1110, -2174), Vector2(1085, -2191)],
	"zabkowska_south_targowa": [Vector2(1008, -2050), Vector2(1024, -2060), Vector2(1036, -2054)],
	"zabkowska_south_brzeska": [Vector2(1089, -2099), Vector2(1110, -2080), Vector2(1100, -2062),
		Vector2(1108, -2117), Vector2(1136, -2121), Vector2(1153, -2105)],
}


func _find_zabkowska() -> void:
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
	for key: String in ZABKOWSKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for anchor: Vector2 in ZABKOWSKA_OUTLINES[key]:
			var ring := _outline_at(anchor)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != ZABKOWSKA_OUTLINES[key].size():
			continue
		var keep: Array[PackedVector2Array] = []
		if key == "zabkowska_north_brzeska":
			# The LoD2 run for no. 11's U-shaped wing is centred in its court.
			outlines.append(_lrect(Rect2(182.0, -42.0, 3.0, 2.0)))
		if key == "zabkowska_south_targowa":
			# The rear U at no. 6 has both its LoD2 centre and its OSM centre in the court.
			outlines.append(_lrect(Rect2(87.0, 25.0, 4.0, 7.0)))
			# No. 4 has a full mapped ring with a separate low court fixture.
			keep.append(_outline_at(Vector2(1011, -2037)))
		_add_site(key, outlines, keep)
		sites[-1]["quiet"] = true


func _build_zabkowska(key: String) -> void:
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
	_mode = M_STONE
	match key:
		"zabkowska_north_targowa":
			_zabkowska_north_targowa()
		"zabkowska_north_brzeska":
			_zabkowska_north_brzeska()
		"zabkowska_south_targowa":
			_zabkowska_south_targowa()
		"zabkowska_south_brzeska":
			_zabkowska_south_brzeska()


func _zabkowska_grade(u: float, v: float) -> void:
	var p := _w(u, v)
	_g = map.terrain_height(p.x, p.y)


## Each range has four corners in street coordinates, first edge along the ridge.
## A short hip fraction draws a long ridge. Flat volumes use a zero rise.
func _zabkowska_range(plan: Array, height: float, rise: float, wall: Color, roof: Color, hip := 0.17) -> void:
	var ring := _lpoly(plan)
	var eave := _g + height
	_prism(ring, _g - 1.1, eave, wall, roof if rise == 0.0 else Color.TRANSPARENT)
	if rise > 0.0:
		var start := ring[0].lerp(ring[3], 0.5)
		var end := ring[1].lerp(ring[2], 0.5)
		var ridge_start := start.lerp(end, hip)
		var ridge_end := end.lerp(start, hip)
		var narrow := (ring[3] - ring[0]).normalized() * 0.10
		var ridge := PackedVector2Array([ridge_start - narrow, ridge_end - narrow,
				ridge_end + narrow, ridge_start + narrow])
		_frustum(ring, eave, ridge, eave + rise, roof, roof.darkened(0.06))
	_collide(ring)


## Roof ring around a light court. Corresponding corners define the four roof ranges.
func _zabkowska_court(outer: Array, inner: Array, height: float, rise: float, wall: Color,
		roof: Color, brick_end := false) -> void:
	var shell := _lpoly(outer)
	var court := _lpoly(inner)
	var eave := _g + height
	var ridge := PackedVector3Array()
	for i in shell.size():
		var p := shell[i].lerp(court[i], 0.5)
		ridge.append(Vector3(p.x, eave + rise, p.y))
	for i in shell.size():
		var j := (i + 1) % shell.size()
		var side_colour := ZABKOWSKA_BRICK if brick_end and i == 1 else wall
		_wall(shell[i], shell[j], _g - 1.1, eave, _out(shell, shell[i], shell[j]), side_colour)
		_wall(court[i], court[j], _g - 1.1, eave, -_out(court, court[i], court[j]),
				ZABKOWSKA_BRICK.lerp(wall, 0.44))
		_zabkowska_pitch(shell[i], shell[j], eave, ridge[i], ridge[j], roof)
		_zabkowska_pitch(court[i], court[j], eave, ridge[i], ridge[j], roof.darkened(0.09))
		_zabkowska_yard(court[i], court[j], -_out(court, court[i], court[j]), height, i == 2)
	_collide(shell)
	_collide(court)


func _zabkowska_pitch(a: Vector2, b: Vector2, eave: float, ridge_a: Vector3, ridge_b: Vector3,
		roof: Color) -> void:
	var p := Vector3(a.x, eave, a.y)
	var q := Vector3(b.x, eave, b.y)
	_zabkowska_roof_triangle(p, q, ridge_b, roof)
	_zabkowska_roof_triangle(p, ridge_b, ridge_a, roof)


func _zabkowska_roof_triangle(a: Vector3, b: Vector3, c: Vector3, roof: Color) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1, -1)
	_tri(a, b, c, normal if normal.y > 0.0 else -normal, roof, uv, uv, uv, -1.0)


func _zabkowska_north_targowa() -> void:
	var plaster := Color("#bdb6a8")
	var light := Color("#d6c8b8")
	var yard := Color("#866353").lerp(plaster, 0.42)
	_zabkowska_grade(74.0, -10.0)
	# No. 3. Lower street house, narrow side range and a low transverse rear wing.
	_zabkowska_range([[64.2, -11.25], [86.46, -11.9], [84.94, -24.9], [62.7, -24.1]],
			10.9, 2.6, plaster, ZABKOWSKA_SLATE, 0.13)
	_zabkowska_range([[85.0, -24.95], [82.45, -49.5], [88.15, -50.05], [90.65, -25.5]],
			12.8, 2.3, yard, ZABKOWSKA_SLATE, 0.10)
	_zabkowska_range([[59.0, -50.5], [82.26, -51.4], [81.2, -59.25], [58.18, -57.0]],
			7.0, 1.65, yard, ZABKOWSKA_SLATE.lightened(0.14), 0.09)
	kit_chimney(74.0, -18.2, _g + 13.1, 0.90, yard, 0.9)
	kit_chimney(81.8, -18.4, _g + 12.8, 0.87, yard, 0.85)
	_zabkowska_street("3", Vector2(64.2, -11.25), Vector2(86.46, -11.9), Vector2.DOWN, 10.9, plaster)
	_zabkowska_yard(_w(85.0, -24.95), _w(82.45, -49.5), -_a, 12.8, true)
	_zabkowska_yard(_w(59.0, -50.5), _w(82.26, -51.4), _b, 7.0)

	_zabkowska_grade(97.0, -11.0)
	# No. 5. The pale front is deeper than the shallow sheet-metal crown.
	_zabkowska_range([[86.51, -11.91], [109.13, -12.37], [107.36, -28.9], [84.9, -28.32]],
			17.2, 0.0, light, Color("#737e80"))
	var crown := _lpoly([[88.6, -14.4], [106.9, -14.8], [105.9, -24.8], [87.6, -24.35]])
	_prism(crown, _g + 17.2, _g + 18.6, light.darkened(0.16), Color.TRANSPARENT)
	_frustum(crown, _g + 18.6, _ring_out(crown, -1.4), _g + 19.2, Color("#737e80"), Color("#737e80"))
	_zabkowska_range([[102.1, -28.9], [99.65, -51.72], [104.87, -52.45], [107.35, -29.05]],
			13.6, 1.7, yard, ZABKOWSKA_SLATE.lightened(0.18), 0.10)
	_zabkowska_range([[107.42, -28.8], [104.98, -52.57], [111.28, -53.02], [114.18, -27.77]],
			15.8, 1.8, yard, ZABKOWSKA_SLATE, 0.09)
	_zabkowska_range([[82.45, -51.55], [104.84, -52.55], [103.98, -61.39], [81.26, -59.3]],
			7.2, 1.4, yard, ZABKOWSKA_SLATE.lightened(0.15), 0.13)
	_zabkowska_street("5", Vector2(86.51, -11.91), Vector2(109.13, -12.37), Vector2.DOWN, 17.2, light)
	_zabkowska_yard(_w(84.9, -28.32), _w(107.36, -28.9), -_b, 17.2, true)
	_zabkowska_yard(_w(102.1, -28.9), _w(99.65, -51.72), -_a, 13.6)

	_zabkowska_grade(125.0, -11.1)
	_zabkowska_range([[109.23, -12.4], [140.17, -12.18], [139.05, -24.24], [107.84, -25.22]],
			15.8, 2.5, Color("#c4b9a8"), Color("#535660"), 0.12)
	kit_chimney(116.4, -18.55, _g + 17.96, 0.95, yard, 0.91)
	kit_chimney(129.0, -18.35, _g + 17.96, 0.95, yard, 0.91)
	_zabkowska_street("7", Vector2(109.23, -12.4), Vector2(140.17, -12.18),
			Vector2.DOWN, 15.8, Color("#c4b9a8"))
	_zabkowska_yard(_w(107.84, -25.22), _w(139.05, -24.24), -_b, 15.8)
	_zabkowska_grade(147.0, -11.0)
	_zabkowska_range([[140.23, -12.15], [154.05, -11.94], [154.22, -24.05], [139.12, -24.17]],
			9.8, 2.0, Color("#a48a76"), Color("#535660"), 0.21)
	_zabkowska_street("9", Vector2(140.23, -12.15), Vector2(154.05, -11.94),
			Vector2.DOWN, 9.8, Color("#a48a76"))


func _zabkowska_north_brzeska() -> void:
	var eleven := Color("#c6b8a4")
	var thirteen := Color("#b8ac93")
	var yard := Color("#82665b").lerp(eleven, 0.42)
	var grey := Color("#5e626c")
	_zabkowska_grade(185.0, -10.5)
	_zabkowska_range([[170.6, -11.55], [199.78, -11.24], [199.9, -24.28], [170.02, -24.37]],
			9.9, 2.2, eleven, grey, 0.12)
	_zabkowska_range([[170.0, -26.7], [168.61, -42.4], [175.95, -42.42], [176.34, -26.7]],
			11.4, 2.1, yard, grey, 0.13)
	_zabkowska_range([[193.55, -24.4], [193.87, -42.4], [200.03, -42.44], [199.91, -24.39]],
			11.4, 2.1, yard, grey, 0.13)
	_zabkowska_range([[168.61, -42.48], [200.02, -42.51], [200.01, -54.22], [168.53, -54.27]],
			12.0, 2.4, eleven.darkened(0.11), grey.lightened(0.08), 0.15)
	kit_chimney(181.0, -18.1, _g + 11.77, 0.75, yard, 0.95)
	kit_chimney(192.0, -18.1, _g + 11.78, 0.75, yard, 0.90)
	kit_chimney(181.5, -48.1, _g + 14.05, 0.75, yard, 0.94)
	_zabkowska_street("11", Vector2(170.6, -11.55), Vector2(199.78, -11.24),
			Vector2.DOWN, 9.9, eleven)
	_zabkowska_yard(_w(200.02, -42.51), _w(168.61, -42.48), _b, 12.0, true)
	_zabkowska_yard(_w(193.55, -24.4), _w(193.87, -42.4), -_a, 11.4)
	_zabkowska_yard(_w(175.95, -42.42), _w(176.34, -26.7), _a, 11.4)

	_zabkowska_grade(212.0, -9.8)
	_zabkowska_range([[199.87, -11.19], [225.45, -9.81], [225.93, -23.66], [199.97, -25.14]],
			7.3, 2.5, thirteen, Color("#575a62"), 0.16)
	_zabkowska_range([[200.14, -29.42], [200.19, -44.82], [206.95, -44.78], [205.61, -29.34]],
			6.4, 0.95, yard, grey, 0.13)
	_zabkowska_range([[219.66, -23.57], [218.75, -53.85], [226.44, -54.01], [225.98, -23.66]],
			5.5, 0.9, thirteen.darkened(0.12), grey, 0.10)
	_zabkowska_range([[211.48, -54.10], [226.48, -54.12], [226.56, -69.33], [211.05, -68.74]],
			12.7, 2.3, eleven.darkened(0.06), grey, 0.19)
	_zabkowska_range([[200.22, -61.75], [211.35, -62.16], [211.03, -68.76], [200.13, -68.32]],
			12.7, 1.7, eleven.darkened(0.06), grey, 0.18)
	kit_chimney(213.3, -17.3, _g + 9.5, 0.70, yard, 0.89)
	_zabkowska_street("13", Vector2(199.87, -11.19), Vector2(225.45, -9.81),
			Vector2.DOWN, 7.3, thirteen)
	_zabkowska_street("13_corner", Vector2(225.45, -9.81), Vector2(225.93, -23.66),
			Vector2.RIGHT, 7.3, thirteen)
	_zabkowska_street("13_service", Vector2(225.98, -23.66), Vector2(226.44, -54.01),
			Vector2.RIGHT, 5.5, thirteen.darkened(0.12))
	_zabkowska_yard(_w(211.48, -54.10), _w(226.48, -54.12), _b, 12.7)


func _zabkowska_south_targowa() -> void:
	_zabkowska_grade(64.0, 4.8)
	_zabkowska_court([[51.23, 5.2], [77.52, 4.5], [78.26, 38.58], [51.93, 37.01]],
			[[59.5, 19.3], [72.2, 19.6], [72.7, 30.7], [59.8, 30.3]],
			17.3, 2.9, Color("#bdb6a7"), Color("#62636b"))
	kit_chimney(63.3, 12.25, _g + 19.8, 0.88, ZABKOWSKA_BRICK, 0.91)
	kit_chimney(70.9, 12.2, _g + 19.8, 0.88, ZABKOWSKA_BRICK, 0.91)
	kit_chimney(64.2, 34.0, _g + 19.7, 0.90, ZABKOWSKA_BRICK, 0.91)
	_zabkowska_street("4", Vector2(51.23, 5.2), Vector2(77.52, 4.5),
			Vector2.UP, 17.3, Color("#bdb6a7"))

	_zabkowska_grade(89.5, 4.5)
	_zabkowska_court([[77.62, 4.38], [101.7, 4.0], [100.58, 39.23], [78.34, 38.62]],
			[[83.95, 16.9], [94.94, 18.5], [95.4, 32.05], [85.0, 33.1]],
			17.1, 3.1, Color("#bba894"), ZABKOWSKA_ZINC, true)
	kit_chimney(85.9, 10.7, _g + 19.84, 0.84, ZABKOWSKA_BRICK, 0.97)
	kit_chimney(94.0, 11.13, _g + 19.92, 0.85, ZABKOWSKA_BRICK, 0.98)
	kit_chimney(89.6, 35.6, _g + 19.8, 0.95, ZABKOWSKA_BRICK, 0.98)
	_zabkowska_street("6", Vector2(77.62, 4.38), Vector2(101.7, 4.0),
			Vector2.UP, 17.1, Color("#bba894"))


func _zabkowska_south_brzeska() -> void:
	var plaster := Color("#c0b5a4")
	var yard := Color("#906e60")
	var corner := Color("#c8c4b4")
	_zabkowska_grade(158.0, 5.25)
	_zabkowska_range([[143.42, 4.72], [178.55, 6.01], [178.22, 17.61], [142.95, 17.85]],
			15.6, 2.6, plaster, ZABKOWSKA_SLATE, 0.13)
	_zabkowska_range([[178.2, 17.68], [176.49, 59.31], [168.04, 59.24], [171.8, 17.72]],
			12.8, 2.25, yard.lerp(plaster, 0.45), ZABKOWSKA_SLATE, 0.14)
	_zabkowska_range([[141.93, 46.38], [169.11, 46.53], [167.99, 59.21], [141.49, 59.03]],
			8.6, 1.9, yard, ZABKOWSKA_SLATE.darkened(0.14), 0.17)
	kit_chimney(151.0, 11.36, _g + 17.80, 0.83, yard, 1.05)
	kit_chimney(164.0, 11.64, _g + 17.86, 0.89, yard, 0.97)
	kit_chimney(173.8, 37.0, _g + 14.67, 0.82, yard, 0.89)
	_zabkowska_street("12", Vector2(143.42, 4.72), Vector2(178.55, 6.01), Vector2.UP, 15.6, plaster)
	_zabkowska_yard(_w(142.95, 17.85), _w(178.22, 17.61), _b, 15.6)
	_zabkowska_yard(_w(168.04, 59.24), _w(171.8, 17.72), -_a, 12.8, true)
	_zabkowska_yard(_w(141.93, 46.38), _w(169.11, 46.53), -_b, 8.6)

	_zabkowska_grade(188.0, 7.0)
	_zabkowska_range([[178.61, 6.01], [198.82, 6.66], [198.38, 18.61], [178.2, 17.60]],
			4.4, 2.2, Color("#ccc2ae"), Color("#8396aa"), 0.10)
	_zabkowska_street("14", Vector2(178.61, 6.01), Vector2(198.82, 6.66),
			Vector2.UP, 4.4, Color("#ccc2ae"))

	_zabkowska_grade(214.0, 9.8)
	_zabkowska_brzeska_corner(corner)
	kit_chimney(207.3, 16.8, _g + 18.52, 0.88, yard, 0.95)
	kit_chimney(223.4, 38.5, _g + 18.57, 0.90, yard, 1.02)
	_zabkowska_street("29_street", Vector2(198.91, 8.63), Vector2(221.76, 11.64),
			Vector2.UP, 16.2, corner)
	_zabkowska_street("29_bevel", Vector2(224.52, 12.32), Vector2(226.41, 14.15),
			Vector2(1.0, -1.0), 16.2, corner)
	_zabkowska_street("29_return", Vector2(227.07, 16.74), Vector2(232.84, 53.64),
			Vector2.RIGHT, 16.2, corner)
	_zabkowska_yard(_w(219.34, 55.91), _w(214.72, 24.80), -_a, 16.2, true)


## The street and return share a ridge through the chamfered shoulder.
func _zabkowska_brzeska_corner(wall: Color) -> void:
	var roof := ZABKOWSKA_SLATE
	var eave := _g + 16.2
	var ring := _lpoly([[198.91, 8.63], [221.76, 11.64], [224.52, 12.32], [226.41, 14.15],
		[227.07, 16.74], [232.84, 53.64], [219.34, 55.91], [214.72, 24.80], [198.38, 21.85]])
	_prism(ring, _g - 1.1, eave, wall, Color.TRANSPARENT)
	var start := _w(203.1, 15.8)
	var bend := _w(220.1, 18.7)
	var end := _w(225.0, 49.0)
	var ridge_start := Vector3(start.x, eave + 2.8, start.y)
	var ridge_bend := Vector3(bend.x, eave + 2.8, bend.y)
	var ridge_end := Vector3(end.x, eave + 2.8, end.y)
	_zabkowska_pitch(ring[0], ring[1], eave, ridge_start, ridge_bend, roof)
	for i in range(1, 4):
		var a := ring[i]
		var b := ring[i + 1]
		_zabkowska_roof_triangle(Vector3(a.x, eave, a.y), Vector3(b.x, eave, b.y), ridge_bend, roof)
	_zabkowska_pitch(ring[4], ring[5], eave, ridge_bend, ridge_end, roof)
	_zabkowska_pitch(ring[6], ring[7], eave, ridge_end, ridge_bend, roof.darkened(0.07))
	_zabkowska_pitch(ring[7], ring[8], eave, ridge_bend, ridge_start, roof.darkened(0.07))
	_zabkowska_roof_triangle(Vector3(ring[5].x, eave, ring[5].y),
			Vector3(ring[6].x, eave, ring[6].y), ridge_end, roof)
	_zabkowska_roof_triangle(Vector3(ring[8].x, eave, ring[8].y),
			Vector3(ring[0].x, eave, ring[0].y), ridge_start, roof)
	_collide(ring)

const ZABKOWSKA_PALE_FRAME := Color("#ebe6dc")
const ZABKOWSKA_TIMBER := Color("#534841")
const ZABKOWSKA_IRON := Color("#413934")
const ZABKOWSKA_GLASS := Color("#576271")
const ZABKOWSKA_STAIR := Color("#b1a190")
const ZABKOWSKA_DISPLAY := Color("#8f7a64")

## Street elevations, read from Targowa to Brzeska and then along each return.
## Ground openings give their centre as a fraction of the frontage and their half-width in metres.
const ZABKOWSKA_FRONTS := {
	"3": {
		"rhythm": [1.14, 0.86, 1, 1, 1.14, 1, 1, 0.86, 1.14],
		"sills": [4.4, 7.75], "pane": Vector2(0.55, 1.72), "trim": Color("#8f8272"),
		"heads": {0: Head.LINTEL}, "shops": [Vector2(0.15, 1.0), Vector2(0.32, 1.17),
			Vector2(0.68, 1.03), Vector2(0.85, 1.1)], "gate": Vector2(0.50, 1.05),
	},
	"5": {
		"rhythm": [0.88, 0.92, 0.9, 1.08, 0.88, 1.06, 1, 0.96, 1.05, 0.9, 1.08, 0.88],
		"sills": [4.4, 7.42, 10.48, 13.53], "pane": Vector2(0.46, 2.08),
		"trim": Color("#986940"), "frame": Color("#5a473f"), "shop_frame": Color("#94633a"), "bars": Bars.MULLION,
		"shops": [Vector2(0.13, 1.45), Vector2(0.29, 1.54), Vector2(0.70, 1.55),
			Vector2(0.86, 1.55)], "gate": Vector2(0.48, 1.16), "square_gate": true,
	},
	"7": {
		"rhythm": [1.1, 0.9, 1, 1.1, 0.92, 1, -0.42, 1.08, 0.91, 1, 1.13, 0.89],
		"sills": [4.47, 7.98, 11.44], "pane": Vector2(0.64, 2.14), "trim": Color("#978571"),
		"heads": {0: Head.HOOD}, "balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
			Vector2i(5, 0), Vector2i(5, 1), Vector2i(8, 0), Vector2i(8, 1), Vector2i(8, 2)],
		"shops": [Vector2(0.12, 1.35), Vector2(0.28, 1.3), Vector2(0.43, 1.45),
			Vector2(0.70, 1.28), Vector2(0.86, 1.35)], "gate": Vector2(0.56, 1.2),
		"warm_shop": 0, "word": "BAR",
	},
	"9": {
		"rhythm": [0.97, 0.87, 1.11, 0.91, 1.05, 0.94, 1.06],
		"sills": [3.92, 6.63], "pane": Vector2(0.46, 1.53), "trim": Color("#786357"),
		"shops": [Vector2(0.17, 0.85), Vector2(0.38, 0.91), Vector2(0.62, 0.88), Vector2(0.84, 0.9)],
	},
	"11": {
		"rhythm": [1.08, 0.93, 1, 0.92, 1, 1.16, 1, 0.92, 1, 0.93, 1, 1.08],
		"sills": [4.23, 7.18], "pane": Vector2(0.48, 1.62), "trim": Color("#95816d"),
		"frame": Color("#6d473b"), "heads": {0: Head.LINTEL}, "balconies": [Vector2i(5, 0)],
		"shops": [Vector2(0.11, 1.13), Vector2(0.25, 1.21), Vector2(0.38, 1.25),
			Vector2(0.61, 1.28), Vector2(0.75, 1.12), Vector2(0.89, 1.14)], "gate": Vector2(0.51, 1.12),
	},
	"13": {
		"rhythm": [1.1, 0.9, 1.07, 0.91, 1.17, 1.11, 0.91, 1, 0.9, 1.1],
		"sills": [4.1], "pane": Vector2(0.55, 1.67), "trim": Color("#897665"),
		"frame": Color("#50483f"), "balconies": [Vector2i(4, 0)],
		"shops": [Vector2(0.13, 1.33), Vector2(0.30, 1.43), Vector2(0.52, 1.79),
			Vector2(0.74, 1.35), Vector2(0.87, 1.15)], "warm_shop": 2, "word": "KAWA",
	},
	"13_corner": {
		"rhythm": [0.9, 1.12, 1, -0.85, 1.08],
		"sills": [4.05], "pane": Vector2(0.49, 1.65), "trim": Color("#897665"), "frame": Color("#50483f"),
		"shops": [Vector2(0.22, 1.08), Vector2(0.50, 1.26)], "gate": Vector2(0.77, 0.86),
	},
	"13_service": {
		"rhythm": [1.06, 0.92, -1.1, 0.85, 1.15, -1.18, 1],
		"sills": [1.65], "pane": Vector2(0.58, 1.36), "trim": Color("#897665"),
		"frame": Color("#50483f"), "no_cornice": true,
	},
	"4": {
		"rhythm": [1.15, 0.83, 0.98, 1.02, 1.2, 0.86, 0.93, 1.14, 0.9, 1.05],
		"sills": [4.43, 7.55, 10.63, 13.74], "pane": Vector2(0.50, 1.90), "trim": Color("#958273"),
		"heads": {0: Head.HOOD}, "balconies": [Vector2i(2, 0), Vector2i(2, 1), Vector2i(7, 0), Vector2i(7, 1)],
		"shops": [Vector2(0.11, 1.02), Vector2(0.26, 1.36), Vector2(0.41, 1.0),
			Vector2(0.68, 1.28), Vector2(0.85, 1.27)], "gate": Vector2(0.54, 1.09),
		"warm_shop": 1, "word": "CHLEB",
	},
	"6": {
		"rhythm": [1.14, 0.95, 0.98, 1.16, 0.95, 0.91, 1.06],
		"sills": [4.42, 7.63, 10.76, 13.91], "pane": Vector2(0.58, 1.91), "trim": Color("#8a6b59"),
		"heads": {0: Head.LINTEL}, "balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
			Vector2i(5, 0), Vector2i(5, 1)],
		"shops": [Vector2(0.14, 1.29), Vector2(0.32, 1.45),
			Vector2(0.69, 1.35), Vector2(0.86, 1.28)], "gate": Vector2(0.50, 1.15),
	},
	"12": {
		"rhythm": [1.07, 0.92, 0.98, 1.12, 0.91, 1.04, 1.3, 0.96, 1, 1.03, 0.91, 1.09, 0.95],
		"sills": [4.24, 7.27, 10.22, 13.30], "pane": Vector2(0.51, 1.82), "trim": Color("#8d7c69"),
		"attic": true, "heads": {0: Head.LINTEL}, "balconies": [Vector2i(5, 0), Vector2i(7, 0)],
		"shops": [Vector2(0.11, 1.24), Vector2(0.23, 1.25), Vector2(0.37, 1.42),
			Vector2(0.67, 1.32), Vector2(0.82, 1.52)], "gate": Vector2(0.51, 1.27),
	},
	"14": {
		"rhythm": [1.28, 0.87, 1.04, -0.82, 1.08, 1.25],
		"trim": Color("#8d7966"), "frame": Color("#514942"), "shop_height": 2.66,
		"shops": [Vector2(0.11, 1.18), Vector2(0.27, 1.05), Vector2(0.42, 1.19),
			Vector2(0.72, 1.12), Vector2(0.88, 1.2)], "gate": Vector2(0.56, 0.86),
		"square_gate": true, "warm_shop": 3, "word": "SKLEP",
	},
	"29_street": {
		"rhythm": [1.12, 0.87, 1, 1.14, 0.91, 1, 0.88, 1.13],
		"sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.61, 1.80), "trim": Color("#958977"),
		"balconies": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(5, 0), Vector2i(5, 1)],
		"shops": [Vector2(0.13, 1.31), Vector2(0.29, 1.21), Vector2(0.45, 1.31),
			Vector2(0.64, 1.31), Vector2(0.83, 1.16)],
	},
	"29_bevel": {
		"rhythm": [1], "sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.53, 1.80),
		"trim": Color("#958977"), "no_cornice": true,
	},
	"29_return": {
		"rhythm": [1.08, 0.9, 1.1, 0.94, 1.08, 0.93, -0.64, 1.05, 0.91, 1.04],
		"sills": [4.19, 7.22, 10.21, 13.19], "pane": Vector2(0.60, 1.80), "trim": Color("#958977"),
		"balconies": [Vector2i(2, 0), Vector2i(2, 1), Vector2i(6, 0)],
		"shops": [Vector2(0.09, 1.23), Vector2(0.23, 1.15), Vector2(0.41, 1.17),
			Vector2(0.56, 1.15), Vector2(0.88, 0.96)], "gate": Vector2(0.72, 1.02), "square_gate": true,
	},
}


## Fit the facade to the existing wall. Keep bay indices in the surveyed street order.
func _zabkowska_street(id: String, a: Vector2, b: Vector2, out: Vector2, height: float, wall: Color) -> void:
	var look: Dictionary = ZABKOWSKA_FRONTS[id]
	var p := _wl(a)
	var q := _wl(b)
	var width := kit_front_out(p, q, _a * out.x + _b * out.y)
	var reversed := _o != p
	var rhythm: Array = (look["rhythm"] as Array).duplicate()
	if reversed:
		rhythm.reverse()
	var bays := kit_rhythm(0.60, width - 0.60, rhythm)
	if reversed:
		bays.reverse()
	var trim: Color = look["trim"]
	var frame: Color = look.get("frame", ZABKOWSKA_PALE_FRAME)
	var window: Vector2 = look.get("pane", Vector2.ZERO)
	var sills: Array = look.get("sills", [])
	var heads: Dictionary = look.get("heads", {})
	var bars: int = look.get("bars", Bars.CROSS)
	kit_night("flats_warm", height)
	kit_flat(6.0)
	for floor_i in sills.size():
		var sill := _g + float(sills[floor_i])
		var pane_height := 1.18 if look.get("attic", false) and floor_i == sills.size() - 1 else window.y
		if heads.has(floor_i):
			for u: float in bays:
				kit_tenement_window(u, sill, pane_height, window.x, frame, trim, heads[floor_i],
						ZABKOWSKA_GLASS, bars)
		else:
			kit_casements(bays, [sill], pane_height, window.x, frame, ZABKOWSKA_GLASS, bars, true)
	for balcony: Vector2i in look.get("balconies", []):
		var centre := bays[balcony.x]
		var slab := _g + float(sills[balcony.y]) - 0.31
		kit_balcony_run(centre - 0.89, centre + 0.89, slab, Rail.SCREEN, ZABKOWSKA_IRON, trim, 0.77)
		var shadow_top := slab - 0.18
		var fascia_top := _g + float(look.get("shop_height", 3.02)) + 0.73
		var shadow_height := minf(0.36, shadow_top - fascia_top)
		if shadow_height > 0.06:
			kit_shade(centre - 0.89, centre + 0.89, shadow_top, shadow_height, wall)
	if not look.get("no_cornice", false):
		kit_cornice(0.56, width - 0.56, _g + height - 0.30, trim.lightened(0.18), 0.27, 0.29)
		kit_shade(0.27, width - 0.27, _g + height - 0.70, 0.22, wall)
	_zabkowska_ground(look, width, reversed, height)
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)


func _zabkowska_ground(look: Dictionary, width: float, reversed: bool, height: float) -> void:
	var shops: Array = look.get("shops", [])
	if shops.is_empty():
		return
	var trim: Color = look["trim"]
	var timber: Color = look.get("shop_frame", ZABKOWSKA_TIMBER)
	var top := _g + float(look.get("shop_height", 3.02))
	var foot := _g + 0.22
	var gate: Vector2 = look.get("gate", Vector2.ZERO)
	var gate_u := width * (1.0 - gate.x if reversed else gate.x)
	var base := trim.darkened(0.26)
	if gate.y > 0.0:
		kit_ledge(0.08, gate_u - gate.y - 0.32, _g - 0.16, 0.34, base, 0.09)
		kit_ledge(gate_u + gate.y + 0.32, width - 0.08, _g - 0.16, 0.34, base, 0.09)
		var square: bool = look.get("square_gate", false)
		kit_gateway(gate_u, _g + 0.04, 2.62 if square else 2.24, gate.y, trim.lightened(0.18), not square)
	else:
		kit_ledge(0.08, width - 0.08, _g - 0.16, 0.34, base, 0.09)
	if top + 1.05 < _g + height - 0.70:
		kit_ledge(0.16, width - 0.16, top + 0.90, 0.15, trim, 0.13)
	var warm: int = look.get("warm_shop", -1)
	for i in shops.size():
		var shop: Vector2 = shops[i]
		var u := width * (1.0 - shop.x if reversed else shop.x)
		var hw := shop.y
		if gate.y > 0.0:
			hw = minf(hw, absf(u - gate_u) - gate.y - 0.48)
		var fascia := trim.darkened(0.32) if i == warm else trim.darkened(0.17 + 0.07 * (i % 2))
		kit_shopfront(u, foot, top, hw, timber, ZABKOWSKA_GLASS, fascia)
		# Overlay the kit's randomized panes so only the chosen display glows after dark.
		kit_panes([u + hw * 0.70 + 0.02], [foot + 0.05], hw * 0.6 - 0.12,
				top - foot - 0.13, ZABKOWSKA_GLASS, 0.09, false)
		if i == warm:
			var grade := _g
			_g = foot + 0.35
			kit_lobby(u - hw + 0.08, u + hw * 0.4 - 0.04, top - _g - 0.08, ZABKOWSKA_DISPLAY, true)
			_g = grade
			_zabkowska_fascia(look["word"], u - hw * 0.25, top + 0.17, hw * 1.34)
		else:
			kit_panes([u - hw * 0.30 + 0.02], [foot + 0.45], hw * 1.4 - 0.12,
					top - foot - 0.53, ZABKOWSKA_GLASS, 0.09, false)


## Painted lettering sits in the masonry surface and shares its material.
func _zabkowska_fascia(word: String, u: float, y: float, width: float) -> void:
	var pixels := PixelFont.width(word)
	var size := minf(width / float(pixels), 0.060)
	var start := u - float(pixels) * size * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var left := start + x * size
		var bottom := y + (6 - (row - PixelFont.BODY)) * size
		_kquad(left, left + size, bottom, bottom + size, 0.09, ZABKOWSKA_PALE_FRAME))


## Quiet court openings. A fractional centre selects the stair bay when it is visible.
func _zabkowska_yard(a: Vector2, b: Vector2, out: Vector2, height: float, stair := false) -> void:
	var width := kit_front_out(a, b, out)
	var count := clampi(roundi(width / 4.4), 2, 7)
	var bays := _spread(0.64, width - 0.64, count)
	var stair_at := 0.0
	if stair:
		stair_at = bays.pop_at(count / 2)
	var sills: Array = []
	for sill: float in [1.45, 4.47, 7.52, 10.55, 13.58]:
		if sill + 2.0 < height:
			sills.append(_g + sill)
	kit_night("flats_warm", height)
	kit_panes(bays, sills, 1.02, 1.46, ZABKOWSKA_GLASS)
	if stair:
		for y: float in sills:
			kit_crown_band(y + 0.38, y + 1.52, ZABKOWSKA_STAIR, stair_at - 0.32, stair_at + 0.32)
	kit_front(ZABKOWSKA_ORIGIN, ZABKOWSKA_ORIGIN + ZABKOWSKA_AXIS)
# --- Warsaw Zoo, Ratuszowa entrance (docs/landmarks/specs/zoo_brama.md) -------------------

const ZOO_BRAMA_ORIGIN := Vector2(-10.1, -2258.4)
const ZOO_BRAMA_AXIS := Vector2(0.815, -0.580)
const ZOO_BRAMA_TIMBER := Color("#56382e")
const ZOO_BRAMA_STONE := Color("#a99b84")
const ZOO_BRAMA_IRON := Color("#303531")
const ZOO_BRAMA_FRAME := Color("#272623")
const ZOO_BRAMA_GLASS := Color("#59676a")
const ZOO_BRAMA_LAMP := Color("#ffe4b5")


## Use the two Ratuszowa booths. The named ZOO outline is a different building inside the grounds.
func _find_zoo_brama() -> void:
	var west := _outline_at(Vector2(-18.0, -2254.0))
	var east := _outline_at(Vector2(-3.0, -2264.0))
	if west.size() < 3 or east.size() < 3:
		return
	_add_site("zoo_brama", [_grown(west, 0.6), _grown(east, 0.6)])
	sites[-1]["quiet"] = true


## The two roofs cover recessed timber rooms and open side passages.
func _build_zoo_brama() -> void:
	_id = 0
	_mode = M_STONE
	kit_front(ZOO_BRAMA_ORIGIN, ZOO_BRAMA_ORIGIN + ZOO_BRAMA_AXIS)
	var west_room := Rect2(-13.55, -3.15, 7.3, 6.2)
	var east_room := Rect2(5.3, -2.85, 7.6, 6.4)
	_zoo_brama_pavilion(Rect2(-14.65, -4.0, 10.3, 8.3), west_room,
			[Vector2(-4.95, -2.7), Vector2(-4.95, 3.4)], 3.0, 4.9, Color("#a36c54"))
	_zoo_brama_booth(west_room, 3.0, false)
	_zoo_brama_pavilion(Rect2(2.65, -3.55, 12.9, 8.4), east_room,
			[Vector2(3.25, -2.65), Vector2(3.25, 3.95), Vector2(14.48, -2.65), Vector2(14.48, 3.95)],
			3.15, 5.15, Color("#a2614f"))
	_zoo_brama_booth(east_room, 3.15, true)
	_zoo_brama_gate()
	_zoo_brama_perimeter()


## Thin, two-sided ironwork stays in the building mesh, with the place name painted on the leaf.
func _zoo_brama_gate() -> void:
	# The mapped short fence finishes the span from the last upright to the east booth.
	_g = _ground_under(_rect(-1.62, 1.9, 3.1, 0.1))
	for u: float in [-4.65, -1.62, 1.41]:
		_lbox(u, 1.90, 0.065, 0.07, _g - 0.20, _g + 1.90, ZOO_BRAMA_IRON)
	for h: float in [0.22, 1.76]:
		_lbox(-1.62, 1.90, 2.98, 0.04, _g + h, _g + h + 0.09, ZOO_BRAMA_IRON)
	for hinge: float in [-4.65, -1.62]:
		for u: float in _spread(hinge + 0.14, hinge + 2.89, 7):
			_zoo_brama_iron_strip(Rect2(u - 0.046, 0.28, 0.092, 1.51), 1.90)
	var plaque := -2.82
	_lbox(plaque, 1.91, 0.96, 0.08, _g + 1.21, _g + 1.93, ZOO_BRAMA_IRON.darkened(0.14))
	var pixel := 0.085
	var start := plaque - PixelFont.width("ZOO") * pixel * 0.5
	PixelFont.each_pixel("ZOO", 0, func(x: int, row: int) -> void:
		var left := start + x * pixel
		var top := _g + 1.87 - (row - PixelFont.BODY) * pixel
		_kquad(left, left + pixel, top - pixel, top, 2.02, Color("#e6deca")))


func _zoo_brama_iron_strip(rect: Rect2, v: float) -> void:
	var a := _w(rect.position.x, v)
	var b := _w(rect.end.x, v)
	_two_sided(Vector3(a.x, _g + rect.position.y, a.y), Vector3(b.x, _g + rect.position.y, b.y),
			Vector3(b.x, _g + rect.end.y, b.y), Vector3(a.x, _g + rect.end.y, a.y), ZOO_BRAMA_IRON)


## The mapped fence continues past the gate. Its first three bays show the taller iron crest.
func _zoo_brama_perimeter() -> void:
	_g = _ground_under(_rect(25.2, 8.7, 6.5, 0.23))
	_lbox(25.2, 8.7, 6.5, 0.23, _g - 0.25, _g + 0.42, ZOO_BRAMA_STONE.darkened(0.13))
	for u: float in [19.0, 23.1, 27.2, 31.3]:
		_lbox(u, 8.7, 0.24, 0.29, _g + 0.18, _g + 2.75, ZOO_BRAMA_STONE)
	_zoo_brama_iron_strip(Rect2(19.0, 2.28, 12.3, 0.095), 8.7)
	for pier: float in [19.0, 23.1, 27.2]:
		for u: float in _spread(pier + 0.30, pier + 3.80, 4):
			_zoo_brama_iron_strip(Rect2(u - 0.052, 0.40, 0.104, 1.94), 8.7)


func _zoo_brama_pavilion(roof: Rect2, room: Rect2, piers: Array[Vector2], eave: float,
		ridge: float, tiles: Color) -> void:
	var roof_ring := _lrect(roof)
	var room_ring := _lrect(room)
	_g = _ground_under(roof_ring)
	var underside := _g + eave - 0.14
	_prism(room_ring, _g - 0.35, underside, ZOO_BRAMA_TIMBER, Color.TRANSPARENT)
	_collide(room_ring)
	for at: Vector2 in piers:
		var pier := _rect(at.x, at.y, 0.22, 0.25)
		_prism(pier, _g - 0.35, underside, ZOO_BRAMA_STONE, Color.TRANSPARENT)
		_collide(pier)
	var soffit := ZOO_BRAMA_TIMBER.darkened(0.22)
	_prism(roof_ring, underside, _g + eave, soffit, Color.TRANSPARENT)
	_soffit(roof_ring, underside, soffit)
	var centre := roof.get_center()
	_hip(centre.x, centre.y, roof.size.x * 0.5, roof.size.y * 0.5, _g + eave, ridge - eave, tiles)
	kit_chimney(centre.x, centre.y, _g + ridge - 0.34, 0.75, tiles.darkened(0.18), 0.25)


## Street rhythms include the voids where the roofs extend beyond the timber rooms.
func _zoo_brama_booth(room: Rect2, eave: float, east: bool) -> void:
	kit_night("public_dark", eave)
	kit_face(room.end.y)
	var sill := _g + 1.04
	var bays: Array[float]
	if east:
		bays = kit_rhythm(2.95, 14.85, [-1.65, 1, 1.1, 1, -1.35])
		for i in bays.size():
			kit_casement(bays[i], sill, 0.96, 0.77 if i == 1 else 0.63,
					ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, Bars.MULLION)
		_kquad(12.05, 12.84, _g + 0.04, _g + 2.30, room.end.y + 0.055, ZOO_BRAMA_FRAME)
		kit_lobby(12.13, 12.76, 2.19, Color("#998470"), true)
	else:
		bays = kit_rhythm(-13.4, -4.55, [1, 1, 1, 1, 1.35, -1.65])
		kit_flat(8.85)  # public_dark: the four narrow panes light together in one ticket room.
		for i in 4:
			kit_casement(bays[i], sill, 0.86, 0.40, ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, Bars.MULLION)
		kit_shopfront(bays[4], _g + 0.12, _g + 1.92, 0.56,
				ZOO_BRAMA_FRAME, ZOO_BRAMA_GLASS, ZOO_BRAMA_TIMBER.darkened(0.14))
	kit_shade(room.position.x, room.end.x, _g + eave - 0.15, 0.16, ZOO_BRAMA_TIMBER)
	var board_end := 12.01 if east else bays[4] - 0.60
	kit_joints(room.position.x, board_end, _g + 0.27, _g + 0.98, 100.0, 0.24, ZOO_BRAMA_TIMBER)

	# Two short warm faces below each eave, over the outside bays and the covered walk-throughs.
	kit_face(4.70 if east else 4.15)
	for u: float in ([4.55, 13.95] if east else [-12.95, -5.35]):
		kit_edge_line(Vector2(u - 0.22, _g + eave - 0.26),
				Vector2(u + 0.22, _g + eave - 0.26), ZOO_BRAMA_LAMP, 0.19)

	var street := _b
	var inner_u := room.position.x if east else room.end.x
	var a := _w(inner_u, room.position.y)
	var b := _w(inner_u, room.end.y)
	var rear_a := _w(room.position.x, room.position.y)
	var rear_b := _w(room.end.x, room.position.y)
	var return_width := kit_front_out(a, b, -_a if east else _a)
	kit_night("public_dark", eave)
	kit_casement(return_width * 0.61, _g + 1.05, 0.88, 0.46, ZOO_BRAMA_FRAME,
			ZOO_BRAMA_GLASS, Bars.MULLION, false)
	var rear_width := kit_front_out(rear_a, rear_b, -street)
	kit_panes(_spread(0.75, rear_width - 0.75, 2), [_g + 1.12], 0.83, 0.75, ZOO_BRAMA_GLASS, 0.05, false)
	kit_front(ZOO_BRAMA_ORIGIN, ZOO_BRAMA_ORIGIN + ZOO_BRAMA_AXIS)


# --- Targowa east frontage (docs/landmarks/specs/targowa_east.md) -----------------------

const TARGOWA_EAST_ORIGIN := Vector2(858.8, -2143.0)
const TARGOWA_EAST_AXIS := Vector2(0.568, 0.82302855)
const TARGOWA_RAIL_WALL := Color("#c2af97")
const TARGOWA_RAIL_TILE := Color("#a8614c")
const TARGOWA_INFILL_WALL := Color("#8b6656")
const TARGOWA_INFILL_TILE := Color("#a05e51")
const TARGOWA_INFILL_BACK := Color("#53545a")
const TARGOWA_PAIR_WALL := Color("#aaa597")
const TARGOWA_PAIR_TILE := Color("#96685c")
const TARGOWA_PLAIN_WALL := Color("#b7ad9a")
const TARGOWA_PLAIN_ROOF := Color("#575a62")
const TARGOWA_GABLED_WALL := Color("#c5ad8b")
const TARGOWA_GABLED_ROOF := Color("#79828b")
const TARGOWA_RAIL_ACCENT := Color("#817064")
const TARGOWA_RAIL_FRAME := Color("#f0e8d7")
const TARGOWA_INFILL_ACCENT := Color("#524238")
const TARGOWA_INFILL_FRAME := Color("#e4dcd0")
const TARGOWA_PAIR_ACCENT := Color("#716e65")
const TARGOWA_PAIR_FRAME := Color("#e5e0d4")
const TARGOWA_PLAIN_ACCENT := Color("#66696a")
const TARGOWA_PLAIN_FRAME := Color("#ece6db")
const TARGOWA_GABLED_ACCENT := Color("#655348")
const TARGOWA_GABLED_FRAME := Color("#f2ead8")
const TARGOWA_GLASS := Color("#4d575d")
const TARGOWA_YARD_GLASS := Color("#666260")
const TARGOWA_SHOP_GLASS := Color("#796753")

## Interior points of the mapped parcels, from no. 70 down to the tenement at Ząbkowska.
const TARGOWA_EAST_OUTLINES := [
	Vector2(856, -2214), Vector2(830, -2196), Vector2(868, -2142),
	Vector2(893, -2123), Vector2(912, -2110), Vector2(931, -2099), Vector2(949, -2069),
]


func _find_targowa_east() -> void:
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in TARGOWA_EAST_OUTLINES:
		var ring := _outline_at(at)
		if ring.size() < 3 or ring in outlines:
			return
		outlines.append(ring)
	# No. 68's LoD2 run and its OSM vertex mean are just beyond the L's inside elbow.
	outlines.append(_square(Vector2(888.0, -2148.6), 1.8))
	# The south house at no. 66 bends away from its OSM vertex mean.
	outlines.append(_square(Vector2(909.8, -2111.6), 0.65))
	# The low shrine has its own outline inside no. 62's solid mapped shell.
	_add_site("targowa_east", outlines, [_square(Vector2(955.0, -2078.1), 1.5)])
	sites[-1]["quiet"] = true


func _build_targowa_east() -> void:
	_mode = M_STONE
	for part: Callable in [_targowa_railway, _targowa_infill, _targowa_pair, _targowa_courts, _targowa_court_facades]:
		kit_front(TARGOWA_EAST_ORIGIN, TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS)
		_b = -_b  # Local v runs inland from Targowa.
		part.call()


## One pitched range. The first edge is parallel to the ridge. For the 1990s block
## the first pitch is steeper and red, and the inward one is shallower and charcoal.
func _targowa_range(plan: Array, eave: float, rise: float, wall: Color, roof: Color,
		inward := Color.TRANSPARENT) -> void:
	var ring := _lpoly(plan)
	var eave_y := _g + eave
	_prism(ring, _g - 1.1, eave_y, wall, roof if rise == 0.0 else Color.TRANSPARENT)
	_collide(ring)
	if rise == 0.0:
		return
	var two_tone := inward.a > 0.0
	var across := 0.34 if two_tone else 0.5
	var start := ring[0].lerp(ring[3], across)
	var end := ring[1].lerp(ring[2], across)
	var along := end - start
	var hip := minf(0.25, ring[0].distance_to(ring[3]) * 0.42 / along.length())
	var a := start.lerp(end, hip)
	var b := end.lerp(start, hip)
	if not two_tone:
		var lip := (ring[3] - ring[0]).normalized() * 0.09
		var ridge := PackedVector2Array([a - lip, b - lip, b + lip, a + lip])
		_frustum(ring, eave_y, ridge, eave_y + rise, roof, roof)
		return
	var ridge_a := Vector3(a.x, eave_y + rise, a.y)
	var ridge_b := Vector3(b.x, eave_y + rise, b.y)
	var edge: Array[Vector3] = []
	for p: Vector2 in ring:
		edge.append(Vector3(p.x, eave_y, p.y))
	_targowa_roof_triangle(edge[0], edge[1], ridge_b, roof)
	_targowa_roof_triangle(edge[0], ridge_b, ridge_a, roof)
	_targowa_roof_triangle(edge[1], edge[2], ridge_b, roof.darkened(0.08))
	_targowa_roof_triangle(edge[2], edge[3], ridge_a, inward)
	_targowa_roof_triangle(edge[2], ridge_a, ridge_b, inward)
	_targowa_roof_triangle(edge[3], edge[0], ridge_a, roof.darkened(0.08))


func _targowa_roof_triangle(a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1.0, -1.0)
	_tri(a, b, c, n if n.y >= 0.0 else -n, colour, uv, uv, uv, -1.0)


func _targowa_railway() -> void:
	var pavement := _w(-59.0, 4.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# North, middle and Białostocka roofs run into the block. The crossbar sits
	# between the long outer ranges, behind the guardhouse and its front court.
	_targowa_range([[-92.2, 5.8], [-92.2, 84.0], [-79.2, 84.0], [-79.6, 5.8]],
			17.8, 4.3, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	_targowa_range([[-79.3, 29.4], [-40.3, 29.4], [-40.3, 41.6], [-79.3, 41.6]],
			17.8, 4.2, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	_targowa_range([[-66.2, 41.6], [-66.1, 67.4], [-53.4, 67.4], [-53.4, 41.6]],
			17.5, 3.9, TARGOWA_RAIL_WALL.darkened(0.06), TARGOWA_RAIL_TILE)
	_targowa_range([[-27.5, 2.5], [-27.3, 84.1], [-40.7, 84.1], [-40.2, 2.5]],
			18.0, 4.8, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE)
	for v: float in [40.5, 64.0]:
		_gable(-27.38, -33.8, v, 3.3, _g + 18.0, 3.6, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	for v: float in [29.0, 57.0]:
		_gable(-92.2, -86.1, v, 3.1, _g + 17.8, 3.4, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	_targowa_range([[-72.2, 4.5], [-47.6, 4.5], [-47.6, 13.6], [-72.2, 13.6]],
			6.2, 4.3, TARGOWA_RAIL_WALL.lightened(0.08), TARGOWA_RAIL_TILE)
	# The shallow street-facing gable sits within the guardhouse's larger hip.
	# The shared gable runs perpendicular to the guardhouse's long roof.
	var middle := _w(-59.9, 4.38)
	kit_front(middle, middle + _b)
	_gable(0.0, 3.3, 0.0, 2.8, _g + 6.2, 2.9, TARGOWA_RAIL_WALL, TARGOWA_RAIL_TILE, false)
	_targowa_rail_facades()


func _targowa_infill() -> void:
	var pavement := _w(14.0, 0.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# Recess the corner stack at street level, below the two wings' roof junction.
	_targowa_range([[-1.3, 2.8], [31.0, 0.0], [31.0, 12.1], [-1.3, 12.1]],
			20.3, 4.8, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, TARGOWA_INFILL_BACK)
	_targowa_range([[-1.45, 12.1], [-1.45, 55.6], [10.8, 55.6], [10.8, 12.1]],
			20.3, 4.5, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, TARGOWA_INFILL_BACK)
	_targowa_range([[-1.45, 55.6], [-1.55, 63.2], [9.6, 63.2], [10.8, 55.6]],
			23.5, 0.0, TARGOWA_INFILL_WALL, TARGOWA_INFILL_BACK.lightened(0.16))
	# Broad bays are masonry volumes. Their glazing follows the projecting faces.
	for centre: float in [9.0, 19.4, 27.2]:
		var face := lerpf(2.8, 0.0, (centre + 1.3) / 32.3)
		_lbox(centre, face + 0.35, 1.9, 1.10, _g + 3.85, _g + 20.3,
				TARGOWA_INFILL_WALL.lightened(0.04), M_STONE, TARGOWA_INFILL_TILE)
	for centre: float in [19.0, 31.5, 44.0]:
		_lbox(-1.15, centre, 1.03, 2.9, _g + 3.85, _g + 20.3,
				TARGOWA_INFILL_WALL.lightened(0.04), M_STONE, TARGOWA_INFILL_TILE)
		_gable(-1.7, 2.85, centre, 2.35, _g + 20.3, 2.7, TARGOWA_INFILL_WALL, TARGOWA_INFILL_TILE, false)
	_targowa_infill_facades()


func _targowa_pair() -> void:
	var pavement := _w(44.0, 0.0)
	_g = map.terrain_height(pavement.x, pavement.y)
	# No. 66's two street houses face one another across a seven-metre alley.
	_targowa_range([[31.05, -0.65], [43.55, -0.45], [43.45, 16.15], [31.05, 16.15]],
			17.9, 3.1, TARGOWA_PAIR_WALL, TARGOWA_PAIR_TILE)
	_targowa_range([[31.0, 16.15], [31.0, 47.05], [37.3, 47.05], [37.8, 16.15]],
			16.0, 3.3, TARGOWA_PAIR_WALL.darkened(0.07), TARGOWA_PAIR_TILE)
	_targowa_range([[50.75, 0.05], [63.45, 0.15], [63.10, 16.45], [50.45, 16.45]],
			18.0, 3.1, TARGOWA_PAIR_WALL.lightened(0.025), TARGOWA_PAIR_TILE.lightened(0.05))
	_targowa_range([[55.9, 16.45], [55.15, 47.75], [62.25, 48.15], [63.10, 16.45]],
			16.0, 3.4, TARGOWA_PAIR_WALL.darkened(0.07), TARGOWA_PAIR_TILE)
	_targowa_pair_facades()


func _targowa_courts() -> void:
	var pavement := _w(82.0, 2.4)
	_g = map.terrain_height(pavement.x, pavement.y)
	_targowa_range([[63.65, 0.24], [95.65, 4.43], [94.55, 18.7], [63.28, 16.0]],
			15.1, 3.5, TARGOWA_PLAIN_WALL, TARGOWA_PLAIN_ROOF)
	_targowa_range([[63.28, 16.0], [62.4, 52.0], [69.0, 52.0], [69.75, 16.56]],
			14.5, 2.5, TARGOWA_PLAIN_WALL.darkened(0.08), TARGOWA_PLAIN_ROOF)
	_targowa_range([[88.5, 18.18], [85.9, 52.0], [91.9, 52.0], [94.55, 18.7]],
			14.7, 2.9, TARGOWA_PLAIN_WALL.darkened(0.04), TARGOWA_PLAIN_ROOF)
	_targowa_range([[62.4, 52.0], [91.9, 52.0], [91.35, 62.6], [62.0, 61.6]],
			14.0, 3.0, TARGOWA_PLAIN_WALL.darkened(0.10), TARGOWA_PLAIN_ROOF.lightened(0.05))

	pavement = _w(109.5, 6.5)
	_g = map.terrain_height(pavement.x, pavement.y)
	_targowa_range([[95.75, 4.45], [128.15, 8.86], [127.0, 22.0], [94.55, 18.8]],
			15.5, 3.5, TARGOWA_GABLED_WALL, TARGOWA_GABLED_ROOF)
	_targowa_range([[94.55, 18.8], [91.7, 56.2], [99.3, 57.0], [101.0, 19.44]],
			14.2, 2.8, Color("#aa7e65"), TARGOWA_GABLED_ROOF.darkened(0.12))
	_targowa_range([[121.3, 21.43], [118.8, 59.0], [124.65, 59.6], [127.0, 22.0]],
			14.7, 3.0, TARGOWA_GABLED_WALL.darkened(0.05), TARGOWA_GABLED_ROOF)
	_targowa_range([[91.7, 56.2], [124.65, 59.6], [124.2, 64.2], [91.4, 59.6]],
			14.0, 3.0, Color("#aa7e65"), TARGOWA_GABLED_ROOF.lightened(0.05))

	# The three restored stepped street gables are solid roof-line volumes.
	var face_a := _w(95.75, 4.45)
	var face_b := _w(128.15, 8.86)
	var width := kit_front_out(face_a, face_b, -_b)
	for fraction: float in [0.12, 0.5, 0.88]:
		var u := width * fraction
		_lbox(u, -0.76, 2.45, 0.81, _g + 15.47, _g + 17.1, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 1.74, 0.79, _g + 17.1, _g + 18.0, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 1.02, 0.74, _g + 18.0, _g + 18.85, TARGOWA_GABLED_WALL)
		_lbox(u, -0.76, 0.43, 0.70, _g + 18.85, _g + 19.5, TARGOWA_GABLED_WALL)


## Convert the surveyed plan to world positions independently of the current facade.
func _targowa_point(at: Vector2) -> Vector2:
	var inland := Vector2(TARGOWA_EAST_AXIS.y, -TARGOWA_EAST_AXIS.x)
	return TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS * at.x + inland * at.y


func _targowa_front(a: Vector2, b: Vector2, outward := Vector2.UP) -> float:
	var out := _targowa_point(outward) - TARGOWA_EAST_ORIGIN
	var width := kit_front_out(_targowa_point(a), _targowa_point(b), out)
	kit_night("flats_warm")
	kit_flat(6.0)
	return width


func _targowa_sills(first: float, step: float, count: int) -> Array[float]:
	var rows: Array[float] = []
	for i in count:
		rows.append(_g + first + step * i)
	return rows


func _targowa_yard(a: Vector2, b: Vector2, outward: Vector2, floors: int, columns: int) -> void:
	var width := _targowa_front(a, b, outward)
	kit_panes(_spread(0.8, width - 0.8, columns), _targowa_sills(2.0, 3.2, floors),
			0.95, 1.42, TARGOWA_YARD_GLASS)


## The warm shop panes use the ground-floor schedule, leaving fewer bays lit late.
func _targowa_shops(bays: Array, half_width: float, frame: Color, fascia: Color) -> void:
	kit_night("public_dark")
	_face = 0.045
	for u: float in bays:
		kit_shopfront(u, _g + 0.22, _g + 2.88, half_width, frame, TARGOWA_SHOP_GLASS, fascia)
	_face = 0.0
	kit_night("flats_warm")


func _targowa_rail_facades() -> void:
	var width := _targowa_front(Vector2(-79.3, 29.4), Vector2(-40.3, 29.4))
	var centre := width * 0.5
	var rails := kit_rhythm(0.8, width - 0.8, [1, 1, 1, 1.2, 1, 1, 1])
	kit_casements(rails, _targowa_sills(5.25, 3.18, 4), 1.67, 0.72,
			TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.MULLION, true)
	_kquad(0.1, width - 0.1, _g, _g + 4.02, 0.027, Color("#a07b68"))
	kit_lobby(centre - 1.0, centre + 1.0, 3.4, Color("#c49d73"))
	kit_ledge(0.15, width - 0.15, _g + 4.01, 0.17, TARGOWA_RAIL_ACCENT, 0.17)
	kit_shade(0.12, width - 0.12, _g + 17.72, 0.43, TARGOWA_RAIL_WALL)
	kit_panes([3.4, 8.1, 13.4, width - 13.4, width - 8.1, width - 3.4],
			[_g + 1.2], 1.15, 1.62, TARGOWA_GLASS)

	for edge: Array in [[Vector2(-92.2, 5.8), Vector2(-79.6, 5.8)], [Vector2(-40.2, 2.5), Vector2(-27.5, 2.5)]]:
		width = _targowa_front(edge[0], edge[1])
		var bays := kit_rhythm(0.58, width - 0.58, [1, 1.2, 1])
		kit_casements(bays, _targowa_sills(5.0, 3.2, 4), 1.76, 0.76,
				TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.TEE, true, TARGOWA_RAIL_ACCENT)
		kit_casements(bays, [_g + 1.1], 2.12, 0.78, TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.MULLION)
		kit_ledge(0.1, width - 0.1, _g + 3.98, 0.21, TARGOWA_RAIL_ACCENT, 0.20)
		kit_ledge(0.1, width - 0.1, _g + 17.16, 0.27, TARGOWA_RAIL_FRAME, 0.22)
		kit_shade(0.1, width - 0.1, _g + 17.13, 0.32, TARGOWA_RAIL_WALL)
		kit_balcony_run(bays[1] - 1.23, bays[1] + 1.23, _g + 4.78, Rail.SCREEN,
				TARGOWA_RAIL_ACCENT, TARGOWA_RAIL_WALL, 0.78, TARGOWA_RAIL_WALL)

	var long_rhythm := [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1]
	for edge: Array in [
		[Vector2(-27.5, 2.5), Vector2(-27.3, 84.1), Vector2.RIGHT],
		[Vector2(-92.2, 5.8), Vector2(-92.2, 84.0), Vector2.LEFT],
	]:
		width = _targowa_front(edge[0], edge[1], edge[2])
		var bays := kit_rhythm(1.0, width - 1.0, long_rhythm)
		var street: bool = edge[2] == Vector2.RIGHT
		if street:
			kit_casements(bays, _targowa_sills(5.04, 3.23, 4), 1.7, 0.65,
					TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
			kit_panes(bays, [_g + 1.26], 1.25, 1.8, TARGOWA_GLASS)
		else:
			kit_panes(bays, _targowa_sills(1.38, 3.42, 5), 1.2, 1.68, TARGOWA_YARD_GLASS)
		kit_ledge(0.12, width - 0.12, _g + 4.05, 0.16, TARGOWA_RAIL_ACCENT, 0.16)
		kit_shade(0.12, width - 0.12, _g + 17.68, 0.43, TARGOWA_RAIL_WALL)

	_targowa_yard(Vector2(-79.6, 5.8), Vector2(-79.47, 29.4), Vector2.RIGHT, 4, 5)
	_targowa_yard(Vector2(-40.2, 2.5), Vector2(-40.36, 29.4), Vector2.LEFT, 4, 5)
	_targowa_yard(Vector2(-79.42, 45.0), Vector2(-79.2, 84.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(-40.34, 44.0), Vector2(-40.7, 84.1), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(-66.2, 41.6), Vector2(-66.1, 67.4), Vector2.LEFT, 4, 4)
	_targowa_yard(Vector2(-53.4, 41.6), Vector2(-53.4, 67.4), Vector2.RIGHT, 4, 4)
	_targowa_yard(Vector2(-66.1, 67.4), Vector2(-53.4, 67.4), Vector2.DOWN, 4, 2)
	_targowa_yard(Vector2(-79.2, 84.0), Vector2(-92.2, 84.0), Vector2.DOWN, 4, 3)
	_targowa_yard(Vector2(-40.7, 84.1), Vector2(-27.3, 84.1), Vector2.DOWN, 4, 3)

	width = _targowa_front(Vector2(-72.2, 4.5), Vector2(-47.6, 4.5))
	var guard := kit_rhythm(0.9, width - 1.15, [1, 1, 1.2, 1, 1, -0.45, 1])
	kit_ledge(0.12, width - 0.12, _g + 0.02, 0.38, TARGOWA_RAIL_ACCENT, 0.12)
	kit_ledge(0.12, width - 0.12, _g + 5.44, 0.35, TARGOWA_RAIL_ACCENT, 0.25)
	kit_shade(0.12, width - 0.12, _g + 5.43, 0.62, TARGOWA_RAIL_WALL)
	for i in guard.size():
		var u := guard[i]
		kit_tenement_window(u, _g + 0.94, 2.45, 0.66, TARGOWA_RAIL_FRAME,
				TARGOWA_RAIL_ACCENT, Head.ARCH, Color("#706458"), Bars.MULLION)
		_face = 0.085
		if i in [1, 5]:
			kit_lobby(u - 0.50, u + 0.50, 3.24, Color("#cba576"))
		elif i in [2, 3]:
			kit_crown_band(_g + 1.18, _g + 3.14, Color("#bd976a"), u - 0.49, u + 0.49)
		_face = 0.0
	_face = 0.13
	kit_casements(kit_rhythm(width * 0.5 - 2.05, width * 0.5 + 2.05, [1, 1.2, 1]),
			[_g + 6.39], 0.92, 0.32, TARGOWA_RAIL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
	_targowa_yard(Vector2(-72.2, 13.6), Vector2(-47.6, 13.6), Vector2.DOWN, 1, 5)

	_targowa_chimneys([
		Vector3(-85.7, 17, 21.5), Vector3(-85.7, 41, 21.6), Vector3(-85.7, 68, 21.6),
		Vector3(-34.0, 19, 22.0), Vector3(-34.0, 49, 22.1), Vector3(-34.0, 73, 22.1),
		Vector3(-60.0, 35.5, 21.1), Vector3(-59.8, 59.0, 20.7), Vector3(-53.0, 9.0, 9.8),
	], TARGOWA_RAIL_FRAME)


func _targowa_infill_facades() -> void:
	var a := Vector2(-1.3, 2.8)
	var b := Vector2(31.0, 0.0)
	var width := _targowa_front(a, b)
	var bays := kit_rhythm(1.9, width - 2.2, [1.6, 1, 0.7, 1.25, -1, 1.4, 1.25, 1.13])
	_kquad(0.12, width - 0.12, _g, _g + 3.79, 0.027, TARGOWA_INFILL_ACCENT)
	_targowa_shops(kit_rhythm(0.7, width - 0.7, [1.25, 1, 0.9, -0.85, 1.2, 1.2, 1.1]),
			1.15, TARGOWA_INFILL_ACCENT, Color("#6b4546"))
	kit_ledge(0.12, width - 0.12, _g + 3.78, 0.16, TARGOWA_INFILL_WALL.darkened(0.15), 0.18)
	var floors := _targowa_sills(4.0, 3.22, 5)
	for y: float in floors:
		kit_loggia(bays[0], y + 0.09, 2.64, 1.86, Rail.SOLID, TARGOWA_INFILL_ACCENT,
				TARGOWA_INFILL_WALL, TARGOWA_GLASS)
		kit_balcony_run(bays[0] - 2.12, bays[0] + 2.10, y, Rail.SOLID, TARGOWA_INFILL_ACCENT,
				TARGOWA_INFILL_WALL, 1.55)
	for i: int in [1, 3, 5]:
		kit_casements([bays[i]], _targowa_sills(4.85, 3.22, 5), 1.43, 0.56,
				TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	var dormers := [bays[1], bays[3], bays[5], bays[6]]
	for u: float in dormers:
		_kbox(u - 0.86, u + 0.86, -1.64, -0.65, _g + 19.96, _g + 22.10, TARGOWA_INFILL_WALL)
		_face = -0.65
		kit_casement(u, _g + 20.48, 1.03, 0.57, TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
		_face = 0.0

	for centre: float in [9.0, 19.4, 27.2]:
		var v := lerpf(2.8, 0.0, (centre + 1.3) / 32.3) - 0.75
		width = _targowa_front(Vector2(centre - 1.9, v), Vector2(centre + 1.9, v))
		kit_casements([width * 0.5], _targowa_sills(4.73, 3.22, 5), 1.48, 1.08,
				TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.THIRDS, false)

	# Białostocka's rhythm runs from the street corner towards the courtyard end.
	width = _targowa_front(Vector2(-1.45, 2.8), Vector2(-1.45, 63.2), Vector2.LEFT)
	var side_rhythm := [1.6, 1, 1, -0.45, 1, 1.1, 1, 1, -0.45, 1.15, 1, 1, 1, 0.85, 1.1, 1]
	side_rhythm.reverse()
	var side_bays := kit_rhythm(1.0, width - 0.8, side_rhythm)
	for i in side_bays.size():
		var u := side_bays[i]
		var v := 63.2 - u
		_face = 0.0
		for projection: float in [19.0, 31.5, 44.0]:
			if absf(v - projection) < 2.68:
				_face = 0.73
		if i == side_bays.size() - 1:
			for y: float in floors:
				kit_loggia(u, y, 2.52, 1.13, Rail.SOLID, TARGOWA_INFILL_ACCENT,
						TARGOWA_INFILL_WALL, TARGOWA_GLASS)
		else:
			kit_casements([u], _targowa_sills(4.84, 3.22, 5), 1.46,
					0.73 if _face > 0.1 else 0.56, TARGOWA_INFILL_FRAME, TARGOWA_GLASS, Bars.NONE, false)
	_face = 0.0
	_targowa_shops(kit_rhythm(width - 13.8, width - 0.85, [1, 1.1, 1.5]), 1.1,
			TARGOWA_INFILL_ACCENT, Color("#674341"))
	for depth: float in [19.0, 31.5, 44.0]:
		_face = 0.25
		kit_casement(63.2 - depth, _g + 20.5, 1.2, 0.63, TARGOWA_INFILL_FRAME,
				TARGOWA_GLASS, Bars.MULLION, false)
	_face = 0.0
	kit_shade(0.24, width - 0.24, _g + 20.15, 0.32, TARGOWA_INFILL_WALL)

	width = _targowa_front(Vector2(10.8, 12.1), Vector2(10.8, 55.6), Vector2.RIGHT)
	for u: float in _spread(1.3, width - 1.3, 4):
		kit_stair_strip(u, _g + 1.15, _g + 17.7, 0.40, TARGOWA_INFILL_FRAME, Color("#77706b"), 3.2)
		kit_panes([u - 2.5, u + 2.5], _targowa_sills(4.8, 3.2, 5), 1.1, 1.46, TARGOWA_YARD_GLASS)
	_targowa_yard(Vector2(11.1, 12.1), Vector2(31.0, 12.1), Vector2.DOWN, 6, 6)
	_targowa_yard(Vector2(-1.55, 63.2), Vector2(9.6, 63.2), Vector2.DOWN, 6, 3)


func _targowa_pair_facades() -> void:
	for edge: Array in [
		[Vector2(31.05, -0.65), Vector2(43.55, -0.45)],
		[Vector2(50.75, 0.05), Vector2(63.45, 0.15)],
	]:
		var width := _targowa_front(edge[0], edge[1])
		var bays := kit_rhythm(0.52, width - 0.52, [0.9, 1.15, 1.15, 0.9])
		kit_casements(bays, _targowa_sills(5.04, 3.22, 4), 1.76, 0.62,
				TARGOWA_PAIR_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
		_kquad(0.1, width - 0.1, _g, _g + 4.08, 0.028, TARGOWA_PAIR_ACCENT)
		_targowa_shops(kit_rhythm(0.55, width - 0.55, [0.95, 1.15, 0.95]), 1.35,
				TARGOWA_PAIR_ACCENT.darkened(0.25), Color("#695a4a"))
		kit_ledge(0.12, width - 0.12, _g + 3.95, 0.15, TARGOWA_PAIR_FRAME, 0.19)
		kit_ledge(0.12, width - 0.12, _g + 17.67, 0.21, TARGOWA_PAIR_ACCENT, 0.24)
		kit_shade(0.12, width - 0.12, _g + 17.59, 0.35, TARGOWA_PAIR_WALL)
		for y: float in _targowa_sills(4.65, 3.22, 4):
			kit_balcony_run(bays[1] - 0.8, bays[2] + 0.8, y, Rail.SCREEN,
					TARGOWA_PAIR_ACCENT, TARGOWA_PAIR_WALL, 0.94,
					TARGOWA_PAIR_WALL if y > _g + 5.0 else Color.TRANSPARENT)
		for y: float in _targowa_sills(7.16, 3.22, 3):
			kit_shade(0.12, width - 0.12, y, 0.085, TARGOWA_PAIR_WALL)

	_targowa_yard(Vector2(43.55, -0.45), Vector2(43.45, 16.15), Vector2.RIGHT, 5, 4)
	_targowa_yard(Vector2(50.75, 0.05), Vector2(50.45, 16.45), Vector2.LEFT, 5, 4)
	_targowa_yard(Vector2(37.8, 16.15), Vector2(37.3, 47.05), Vector2.RIGHT, 4, 7)
	_targowa_yard(Vector2(55.9, 16.45), Vector2(55.15, 47.75), Vector2.LEFT, 4, 7)
	_targowa_chimneys([Vector3(37.0, 8.0, 20.1), Vector3(56.7, 8.4, 20.2),
			Vector3(34.1, 36.0, 18.5), Vector3(59.3, 37.2, 18.5)], TARGOWA_PAIR_ACCENT)


func _targowa_court_facades() -> void:
	var pavement := _targowa_point(Vector2(82.0, 2.4))
	_g = map.terrain_height(pavement.x, pavement.y)
	var width := _targowa_front(Vector2(63.65, 0.24), Vector2(95.65, 4.43))
	var bays := kit_rhythm(0.67, width - 0.67, [0.8, 0.8, 1, 1.15, 1, 1.15, 1, 1.15, 1, 0.8, 0.8])
	for i in bays.size():
		var hw := 0.53 if i in [0, 1, 9, 10] else 0.68
		kit_tenement_window(bays[i], _g + 5.0, 1.68, hw, TARGOWA_PLAIN_FRAME,
				TARGOWA_PLAIN_WALL.darkened(0.21), Head.HOOD if i in [0, 1, 3, 7, 9, 10] else Head.LINTEL,
				TARGOWA_GLASS)
		kit_casements([bays[i]], _targowa_sills(8.35, 3.12, 2), 1.57, hw,
				TARGOWA_PLAIN_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	_kquad(0.1, width - 0.1, _g, _g + 4.07, 0.027, TARGOWA_PLAIN_ACCENT)
	var shops := kit_rhythm(0.6, width - 0.6, [1, 1, 1, 1, -1.15, 1, 1, 1])
	_targowa_shops(shops, 1.36, Color("#434958"), Color("#3f584c"))
	_face = 0.045
	kit_gateway(width * 0.549, _g + 0.04, 2.53, 1.18, Color("#a9a395"))
	_face = 0.0
	kit_ledge(0.12, width - 0.12, _g + 4.11, 0.18, TARGOWA_PLAIN_FRAME, 0.2)
	kit_ledge(0.12, width - 0.12, _g + 10.87, 0.17, Color("#998d79"), 0.18)
	kit_cornice(0.65, width - 0.65, _g + 14.82, Color("#978c79"), 0.22, 0.34)
	kit_shade(0.14, width - 0.14, _g + 14.34, 0.29, TARGOWA_PLAIN_WALL)
	for u: float in [bays[3], bays[7]]:
		for y: float in _targowa_sills(4.78, 3.35, 2):
			kit_balcony_run(u - 1.02, u + 1.02, y, Rail.SCREEN, TARGOWA_PLAIN_ACCENT,
					TARGOWA_PLAIN_WALL, 0.79, TARGOWA_PLAIN_WALL)
	_targowa_yard(Vector2(69.82, 16.57), Vector2(88.48, 18.18), Vector2.DOWN, 4, 5)
	_targowa_yard(Vector2(69.75, 16.56), Vector2(69.0, 52.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(88.5, 18.18), Vector2(85.9, 52.0), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(69.05, 52.0), Vector2(85.85, 52.0), Vector2.UP, 4, 3)
	_targowa_yard(Vector2(62.0, 61.6), Vector2(91.35, 62.6), Vector2.DOWN, 3, 5)
	_targowa_chimneys([Vector3(73.0, 9.6, 17.8), Vector3(87.0, 11.6, 17.9),
			Vector3(66.0, 36.0, 16.3)], Color("#8c7763"))

	pavement = _targowa_point(Vector2(109.5, 6.5))
	_g = map.terrain_height(pavement.x, pavement.y)
	width = _targowa_front(Vector2(95.75, 4.45), Vector2(128.15, 8.86))
	bays = kit_rhythm(0.52, width - 0.52,
			[0.85, 1.2, 0.85, 0.85, 0.85, 0.85, 1, 1.4, 1, 0.85, 0.85, 0.85, 0.85, 1.2, 0.85])
	var trim := TARGOWA_GABLED_WALL.darkened(0.24)
	for i in bays.size():
		var major := i in [1, 7, 13]
		var u := bays[i]
		kit_casements([u], _targowa_sills(5.05, 3.19, 2), 1.7, 0.70 if major else 0.46,
				TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, false, trim if major else Color.TRANSPARENT)
		kit_tenement_window(u, _g + 11.57, 1.28, 0.54 if major else 0.45,
				TARGOWA_GABLED_FRAME, trim, Head.ARCH if i in [0, 1, 2, 6, 7, 8, 12, 13, 14] else Head.LINTEL,
				TARGOWA_GLASS, Bars.MULLION)
	_kquad(0.08, width - 0.08, _g, _g + 4.11, 0.027, TARGOWA_GABLED_ACCENT)
	_targowa_shops(kit_rhythm(0.62, width - 0.62, [1, 1, 1.1, -1.2, 1.05, 1, 1, 1]),
			1.29, Color("#574c44"), Color("#655749"))
	_face = 0.045
	kit_gateway(width * 0.45, _g + 0.04, 2.45, 1.23, Color("#a48b72"))
	_face = 0.0
	kit_ledge(0.12, width - 0.12, _g + 4.09, 0.18, TARGOWA_GABLED_FRAME, 0.16)
	kit_ledge(0.12, width - 0.12, _g + 11.0, 0.14, trim, 0.16)
	kit_shade(0.12, width - 0.12, _g + 15.33, 0.30, TARGOWA_GABLED_WALL)
	for u: float in [bays[1], bays[7], bays[13]]:
		kit_balcony_run(u - 0.94, u + 0.94, _g + 8.01, Rail.SCREEN, TARGOWA_GABLED_ACCENT,
				TARGOWA_GABLED_WALL, 0.72, TARGOWA_GABLED_WALL)
	for fraction: float in [0.12, 0.5, 0.88]:
		_face = 0.05
		kit_tenement_window(width * fraction, _g + 15.76, 1.08, 0.57,
				TARGOWA_GABLED_FRAME, trim, Head.ARCH, TARGOWA_GLASS, Bars.MULLION)

	width = _targowa_front(Vector2(128.15, 8.86), Vector2(127.0, 22.0), Vector2.RIGHT)
	kit_casements(kit_rhythm(0.55, width - 0.4, [-1.7, 1, 1]), _targowa_sills(5.1, 3.22, 3), 1.69,
			0.64, TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, true)
	width = _targowa_front(Vector2(127.0, 22.0), Vector2(124.65, 59.6), Vector2.RIGHT)
	kit_casements(kit_rhythm(1.2, width - 1.1, [-1, 1, 1, 1, -0.8]), _targowa_sills(4.81, 3.18, 3), 1.54,
			0.63, TARGOWA_GABLED_FRAME, TARGOWA_GLASS, Bars.MULLION, false)
	_targowa_yard(Vector2(101.06, 19.45), Vector2(121.20, 21.43), Vector2.DOWN, 4, 5)
	_targowa_yard(Vector2(101.0, 19.44), Vector2(99.3, 57.0), Vector2.RIGHT, 4, 6)
	_targowa_yard(Vector2(121.3, 21.43), Vector2(118.8, 59.0), Vector2.LEFT, 4, 6)
	_targowa_yard(Vector2(99.36, 57.0), Vector2(118.73, 59.0), Vector2.UP, 4, 4)
	_targowa_yard(Vector2(91.4, 59.6), Vector2(124.2, 64.2), Vector2.DOWN, 3, 5)
	_targowa_chimneys([Vector3(104.0, 13.2, 18.0), Vector3(120.0, 15.1, 18.0)],
			Color("#977460"))


## Stacks are positioned in the surveyed plan. Their bases sit inside the pitched roof.
func _targowa_chimneys(stacks: Array, colour: Color) -> void:
	kit_front(TARGOWA_EAST_ORIGIN, TARGOWA_EAST_ORIGIN + TARGOWA_EAST_AXIS)
	for stack: Vector3 in stacks:
		kit_chimney(stack.x, -stack.y, _g + stack.z, 2.15, colour, 0.88)


# --- Ząbkowska, Brzeska to Markowska (docs/landmarks/specs/zabkowska_east_*.md) ---------------------

const ZABKOWSKA_EAST_ORIGIN := Vector2(1140.0, -2151.0)
const ZABKOWSKA_EAST_AXIS := Vector2(0.901, -0.4338)
const ZABKOWSKA_EAST_GREEN := Color("#698979")
const ZABKOWSKA_EAST_SLATE := Color("#60616a")

## Interior points select the same unnamed outlines from the full map and the sector index.
const ZABKOWSKA_EAST_OUTLINES := {
	"zabkowska_east_north": [Vector2(1179.48, -2188.87), Vector2(1199.83, -2234.19),
		Vector2(1218.29, -2241.97), Vector2(1238.48, -2246.14), Vector2(1240.95, -2231.79)],
	"zabkowska_east_south_brzeska": [Vector2(1191.96, -2156.04)],
	"zabkowska_east_south_middle": [Vector2(1256.80, -2185.04)],
	"zabkowska_east_south_markowska": [Vector2(1294.14, -2199.68), Vector2(1317.56, -2210.96),
		Vector2(1352.34, -2203.29), Vector2(1312.39, -2194.05), Vector2(1310.05, -2187.37)],
}

## Concave shells can have OSM or LoD2 centres in a yard. Suppress those centre points only.
const ZABKOWSKA_EAST_COURT_CENTRES := {
	"zabkowska_east_north": Rect2(1229.7, -2226.9, 2.0, 1.8),
	"zabkowska_east_south_brzeska": Rect2(1195.8, -2147.4, 2.0, 4.0),
	"zabkowska_east_south_middle": Rect2(1265.8, -2162.1, 1.8, 1.8),
}


func _find_zabkowska_east() -> void:
	for key: String in ZABKOWSKA_EAST_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		var anchors: Array = ZABKOWSKA_EAST_OUTLINES[key]
		for anchor: Vector2 in anchors:
			var ring := _outline_at(anchor)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != anchors.size():
			continue
		if ZABKOWSKA_EAST_COURT_CENTRES.has(key):
			var court: Rect2 = ZABKOWSKA_EAST_COURT_CENTRES[key]
			outlines.append(_pts([court.position.x, court.position.y, court.end.x, court.position.y,
				court.end.x, court.end.y, court.position.x, court.end.y]))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


func _build_zabkowska_east(site: Dictionary) -> void:
	kit_front(ZABKOWSKA_EAST_ORIGIN, ZABKOWSKA_EAST_ORIGIN + ZABKOWSKA_EAST_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	match site["key"]:
		"zabkowska_east_north":
			_zabkowska_east_north()
			_zabkowska_east_north_dress()
		"zabkowska_east_south_brzeska":
			_zabkowska_east_brzeska()
			_zabkowska_east_brzeska_dress()
		"zabkowska_east_south_middle":
			_zabkowska_east_middle(site["zone"][0])
			_zabkowska_east_middle_dress()
		"zabkowska_east_south_markowska":
			_zabkowska_east_markowska()
			_zabkowska_east_markowska_dress()


## Roof on four corners. The first edge runs along the ridge.
func _zabkowska_east_hip(ring: PackedVector2Array, eave: float, ridge_y: float, roof: Color,
		hip: float = 0.19, mansard := false) -> void:
	var start := ring[0].lerp(ring[3], 0.5)
	var end := ring[1].lerp(ring[2], 0.5)
	var left := start.lerp(end, hip)
	var right := end.lerp(start, hip)
	var half_ridge := (ring[3] - ring[0]).normalized() * 0.15
	var ridge := PackedVector2Array([left - half_ridge, right - half_ridge,
		right + half_ridge, left + half_ridge])
	var slope_foot := ring
	var slope_y := eave
	if mansard:
		var shoulder := PackedVector2Array()
		for i in ring.size():
			shoulder.append(ring[i].lerp(ridge[i], 0.37))
		slope_y = lerpf(eave, ridge_y, 0.68)
		_frustum(ring, _g + eave, shoulder, _g + slope_y, roof.darkened(0.08))
		slope_foot = shoulder
	_frustum(slope_foot, _g + slope_y, ridge, _g + ridge_y, roof, roof.darkened(0.07))


func _zabkowska_east_range(plan: Array, eave: float, ridge: float, wall: Color, roof: Color,
		hip: float = 0.19, mansard := false) -> void:
	var ring := _lpoly(plan)
	_prism(ring, _g - 1.0, _g + eave, wall, roof if ridge == eave else Color.TRANSPARENT)
	if ridge > eave:
		_zabkowska_east_hip(ring, eave, ridge, roof, hip, mansard)
	_collide(ring)


func _zabkowska_east_north() -> void:
	var wall := Color("#d2cdc1")
	var roof := ZABKOWSKA_EAST_GREEN
	var corner := _lpoly([[30.10, -11.30], [31.70, -11.18], [62.95, -12.52], [62.87, -23.85],
		[41.45, -22.26], [40.82, -38.27], [28.65, -38.19], [29.30, -15.00],
		[29.47, -12.65]])
	_prism(corner, _g - 1.0, _g + 17.5, wall, roof)
	_collide(corner)
	# Rounded street prow at Brzeska, above the recessed ground entrance.
	var prow := _lpoly([[29.65, -14.88], [35.2, -14.91], [35.22, -11.07], [34.23, -9.94],
		[32.32, -9.29], [30.54, -9.70], [29.32, -11.05], [29.02, -12.82]])
	_prism(prow, _g + 3.55, _g + 19.55, wall, Color.TRANSPARENT)
	_frustum(prow, _g + 19.55, _ring_out(prow, -0.42), _g + 20.45, roof, roof)
	_zabkowska_east_hip(_lpoly([[30.10, -11.30], [62.95, -12.52], [62.87, -23.85],
		[29.65, -22.30]]), 17.5, 21.1, roof, 0.19, true)
	_zabkowska_east_hip(_lpoly([[29.64, -22.41], [28.70, -38.18], [40.81, -38.26],
		[41.41, -22.43]]), 17.5, 20.7, roof, 0.19, true)
	_zabkowska_east_range([[33.25, -38.04], [63.52, -38.94], [62.87, -53.22], [33.11, -51.88]],
		18.0, 22.1, wall, roof, 0.19, true)

	# The rebuilt house fronts sit beneath the recessed mid levels and the continuous green crown.
	var street := _lpoly([[63.21, -12.62], [88.85, -12.17], [88.92, -14.18], [119.2, -14.52],
		[119.3, -13.71], [142.87, -12.71], [142.96, -10.93], [151.94, -10.65],
		[152.12, -23.62], [122.20, -24.45], [91.00, -24.99], [63.14, -23.88]])
	_prism(street, _g - 1.0, _g + 11.2, wall, Color.TRANSPARENT)
	_collide(street)
	var upper_street := _lpoly([[63.21, -12.62], [88.85, -12.17], [89.02, -12.03], [119.2, -12.30],
		[121.23, -11.70], [142.87, -12.71], [142.96, -10.93], [151.94, -10.65],
		[152.12, -23.62], [122.20, -24.45], [91.00, -24.99], [63.14, -23.88]])
	_prism(upper_street, _g + 11.2, _g + 18.5, wall, roof)
	_soffit(upper_street, _g + 11.2, wall.darkened(0.15))
	_zabkowska_east_range([[87.8, -12.25], [110.65, -12.42], [111.12, -15.9], [87.77, -15.83]],
		4.7, 6.7, Color("#c1b7a4"), Color("#73847b"))
	_zabkowska_east_range([[133.4, -11.12], [150.88, -10.53], [150.85, -14.62], [133.39, -14.83]],
		4.7, 6.5, Color("#c1b7a4"), Color("#73847b"))
	var west_crown := _lpoly([[63.21, -12.62], [91.00, -12.56], [90.94, -24.90], [63.14, -23.88]])
	var mid_crown := _lpoly([[91.08, -12.73], [121.18, -12.20], [121.25, -24.46], [91.05, -24.91]])
	var east_crown := _lpoly([[121.28, -12.25], [151.94, -10.65], [152.02, -23.59], [121.32, -24.46]])
	_prism(west_crown, _g + 18.49, _g + 19.5, wall, Color.TRANSPARENT)
	_prism(mid_crown, _g + 18.49, _g + 21.5, wall, Color.TRANSPARENT)
	_prism(east_crown, _g + 18.49, _g + 22.3, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(west_crown, 19.5, 23.2, roof, 0.13, true)
	_zabkowska_east_hip(mid_crown, 21.5, 25.1, roof, 0.12, true)
	_zabkowska_east_hip(east_crown, 22.3, 26.5, roof, 0.12, true)

	# The arc is broken into three roof ranges around the east court.
	_zabkowska_east_range([[151.95, -11.00], [156.21, -27.21], [148.07, -33.66], [141.19, -22.80]],
		21.6, 25.4, wall, roof, 0.19, true)
	_zabkowska_east_range([[156.3, -27.32], [166.77, -31.84], [163.69, -41.62], [148.14, -33.76]],
		22.0, 26.1, wall, roof)
	_zabkowska_east_range([[166.87, -31.94], [173.43, -11.85], [185.9, -11.48], [173.15, -42.91],
		[163.79, -41.73]], 22.3, 22.3, wall, roof)
	_zabkowska_east_hip(_lpoly([[173.14, -42.89], [185.86, -11.51], [173.47, -11.86],
		[163.81, -41.70]]), 22.3, 26.0, roof, 0.19, true)
	for head: Vector4 in [Vector4(35.7, -17.2, 18.0, 22.3), Vector4(52.5, -46.3, 18.5, 22.7),
			Vector4(69.2, -17.8, 20.0, 23.9), Vector4(115.1, -18.3, 21.9, 26.0),
			Vector4(140.2, -16.8, 23.0, 27.0), Vector4(169.9, -36.4, 22.9, 26.4)]:
		_prism(_lrect(Rect2(head.x - 2.45, head.y - 2.6, 4.9, 5.2)), _g + head.z,
			_g + head.w, wall, Color("#55575b"))

	# Two old grey-roofed houses end at the white link of the modern court wing.
	var brick := Color("#9b6752")
	var rear := Color("#b9ad9e")
	var slate := ZABKOWSKA_EAST_SLATE
	_zabkowska_east_range([[79.12, -54.49], [101.66, -55.47], [102.57, -42.40], [79.69, -41.31]],
		15.8, 19.0, rear, slate, 0.12)
	_zabkowska_east_range([[101.73, -55.49], [121.09, -54.40], [121.79, -41.06], [102.66, -42.42]],
		17.2, 20.2, brick, slate, 0.11)
	_zabkowska_east_range([[121.33, -53.16], [137.70, -52.52], [137.20, -34.76], [122.03, -35.10]],
		19.1, 23.0, wall, roof, 0.28, true)
	_zabkowska_east_range([[121.99, -35.03], [123.52, -24.53], [130.46, -24.26], [130.67, -34.91]],
		18.5, 21.4, wall, roof, 0.16, true)


func _zabkowska_east_brzeska() -> void:
	var blue := Color("#8a9aa2")
	var sage := Color("#91a096")
	var roof := Color("#555b65")
	var west := _lpoly([[12.28, 18.10], [15.90, 12.87], [37.75, 12.88], [37.75, 24.96],
		[27.25, 25.01], [32.76, 44.88], [20.15, 45.73]])
	_prism(west, _g - 1.0, _g + 22.6, blue, roof)
	_collide(west)
	_zabkowska_east_hip(_lpoly([[12.47, 18.15], [20.24, 45.51], [32.54, 44.78], [24.65, 17.79]]),
		22.6, 26.6, roof)
	_zabkowska_east_hip(_lpoly([[16.02, 12.92], [37.72, 12.92], [37.72, 24.82], [25.14, 24.90]]),
		22.6, 27.4, roof, 0.16)
	_zabkowska_east_range([[37.81, 12.91], [69.65, 12.92], [69.62, 24.83], [37.81, 24.98]],
		23.0, 28.2, sage, roof, 0.13)
	var east := _lpoly([[69.71, 12.93], [81.66, 12.93], [83.13, 14.30], [83.07, 43.63],
		[70.38, 43.09], [70.74, 24.84], [69.71, 24.88]])
	var yard_roof := Color("#746660")
	_prism(east, _g - 1.0, _g + 22.0, Color("#b5a08a"), yard_roof)
	_collide(east)
	_zabkowska_east_hip(_lpoly([[70.01, 14.0], [70.44, 42.97], [83.02, 43.53], [83.03, 14.32]]),
		22.0, 26.1, yard_roof)
	for head: Vector2 in [Vector2(23.5, 16.3), Vector2(49.2, 16.4), Vector2(65.7, 16.0)]:
		_prism(_lrect(Rect2(head.x - 2.46, head.y - 1.12, 4.92, 3.32)), _g + 22.4,
			_g + 27.8, blue, roof.darkened(0.05))


func _zabkowska_east_middle(outline: PackedVector2Array) -> void:
	var wall := Color("#d0c7b8")
	var roof := Color("#688b76")
	_prism(outline, _g - 1.0, _g + 21.0, wall, roof)
	_collide(outline)
	var west_tower := _lpoly([[94.1, 13.15], [99.4, 13.3], [100.12, 14.29], [100.08, 18.15],
		[93.97, 17.98]])
	_prism(west_tower, _g + 20.0, _g + 23.3, wall, Color.TRANSPARENT)
	_frustum(west_tower, _g + 23.3, _ring_out(west_tower, -0.92), _g + 25.65, roof, roof)
	var west_front := _lpoly([[93.95, 13.0], [122.14, 13.87], [122.14, 26.94], [104.10, 26.43],
		[102.13, 24.04], [93.59, 24.03]])
	_prism(west_front, _g + 20.99, _g + 21.2, wall, roof)
	_zabkowska_east_hip(_lpoly([[93.95, 13.0], [122.14, 13.87], [122.14, 24.79], [93.59, 24.03]]),
		21.2, 24.6, roof, 0.19, true)
	var east_front := _lpoly([[122.22, 13.87], [149.92, 14.80], [151.36, 27.91], [122.22, 26.94]])
	_prism(east_front, _g + 20.99, _g + 22.2, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(east_front, 22.2, 25.5, roof, 0.18, true)
	_zabkowska_east_hip(_lpoly([[136.52, 27.49], [135.84, 53.47], [142.93, 51.59], [143.71, 27.82]]),
		21.0, 24.1, roof, 0.19, true)

	var rear_bar := _lpoly([[83.85, 72.99], [143.69, 59.88], [142.92, 52.90], [82.31, 63.29]])
	_prism(rear_bar, _g + 20.72, _g + 22.0, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(rear_bar, 22.0, 25.5, roof, 0.13, true)
	var west_finger := _lpoly([[88.60, 72.01], [95.27, 103.34], [107.52, 100.73], [101.43, 73.36]])
	_prism(west_finger, _g + 20.96, _g + 21.8, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(west_finger, 21.8, 25.3, roof, 0.19, true)
	var east_finger := _lpoly([[132.18, 66.93], [138.12, 94.38], [150.48, 91.79], [143.96, 60.10]])
	_prism(east_finger, _g + 20.96, _g + 23.0, wall, Color.TRANSPARENT)
	_zabkowska_east_hip(east_finger, 23.0, 26.9, roof, 0.19, true)
	for head: Vector4 in [Vector4(127.0, 19.8, 22.25, 26.6), Vector4(112.4, 65.4, 22.15, 26.3),
			Vector4(99.0, 91.0, 22.0, 25.9), Vector4(141.7, 81.0, 23.4, 28.4)]:
		_prism(_lrect(Rect2(head.x - 2.35, head.y - 3.05, 4.7, 6.1)), _g + head.z,
			_g + head.w, wall, Color("#777377"))


func _zabkowska_east_markowska() -> void:
	var grey := Color("#b4aa96")
	var salmon := Color("#c3a38e")
	var wall := Color("#cbc9c3")
	var roof := Color("#777b7e")
	_zabkowska_east_range([[150.05, 14.85], [170.07, 15.29], [170.84, 30.43], [151.54, 28.15]],
		17.7, 20.9, grey, ZABKOWSKA_EAST_SLATE, 0.22)
	_zabkowska_east_range([[165.65, 30.60], [168.12, 50.83], [173.20, 51.88], [170.84, 30.55]],
		11.3, 13.1, grey.darkened(0.10), ZABKOWSKA_EAST_SLATE)
	_zabkowska_east_range([[170.14, 15.32], [201.84, 17.28], [202.59, 30.16], [170.90, 30.42]],
		17.6, 19.0, salmon, Color("#66666b"), 0.08)
	_zabkowska_east_range([[172.10, 31.10], [175.18, 30.46], [176.20, 42.03], [173.26, 42.90]],
		3.8, 3.8, grey, roof)

	# The 2024 corner was built after this area's LoD2 survey. The roofline follows the 2026 photos.
	var new_wing := _lpoly([[201.92, 17.28], [218.21, 18.15], [220.25, 19.93], [219.57, 85.82],
		[206.59, 88.43], [205.81, 84.63], [205.19, 72.63], [207.10, 71.99],
		[207.03, 30.44], [202.66, 30.19]])
	var attic := _ring_out(new_wing, -0.82)
	_prism(new_wing, _g - 1.0, _g + 3.5, Color("#555657"), Color.TRANSPARENT)
	_prism(new_wing, _g + 3.5, _g + 17.0, wall, roof)
	_prism(attic, _g + 17.0, _g + 20.2, wall.lightened(0.04), roof)
	_collide(new_wing)

	# The reconstructed wing and its two low links leave the street court open.
	var inner := _lpoly([[172.47, 43.15], [177.01, 42.50], [178.47, 43.66], [180.00, 42.01],
		[195.87, 39.96], [197.75, 41.32], [199.29, 39.14], [207.00, 38.57],
		[207.04, 50.99], [174.10, 55.51]])
	_prism(inner, _g - 1.0, _g + 17.1, wall.darkened(0.08), roof)
	_collide(inner)
	_zabkowska_east_hip(_lpoly([[174.02, 45.00], [206.96, 40.41], [206.94, 50.91], [174.10, 55.41]]),
		17.1, 18.5, roof)
	_zabkowska_east_range([[173.88, 55.61], [176.24, 74.34], [186.92, 72.14], [184.94, 53.87]],
		16.2, 17.7, wall.darkened(0.08), roof)
	var rear := _lpoly([[163.81, 76.88], [205.02, 68.71], [205.81, 84.63], [166.99, 92.29]])
	_prism(rear, _g - 1.0, _g + 18.0, wall.darkened(0.05), roof)
	_collide(rear)


const ZABKOWSKA_EAST_WALL := Color("#d2cdc1")
const ZABKOWSKA_EAST_FRAME := Color("#eeeae0")
const ZABKOWSKA_EAST_GLASS := Color("#59666c")
const ZABKOWSKA_EAST_RAIL := Color("#7d645d")
const ZABKOWSKA_EAST_SHOP := Color("#58514a")


## Set a street edge from the surveyed range coordinates. Bays below keep the order from a to b
## even when the kit turns the frame to face the pavement.
func _zabkowska_east_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var along := ZABKOWSKA_EAST_AXIS.normalized()
	var across := Vector2(-along.y, along.x)
	var from := ZABKOWSKA_EAST_ORIGIN + along * a.x + across * a.y
	var to := ZABKOWSKA_EAST_ORIGIN + along * b.x + across * b.y
	return kit_front_out(from, to, along * out.x + across * out.y)


func _zabkowska_east_face(a: Vector2, b: Vector2, out: Vector2, rhythm: Array, sills: Array,
		look: Dictionary = {}) -> void:
	var width := _zabkowska_east_edge(a, b, out)
	var forward := _a.dot((b - a).rotated(ZABKOWSKA_EAST_AXIS.angle())) > 0.0
	var ordered := rhythm.duplicate()
	if not forward:
		ordered.reverse()
	var margin := minf(0.48, width * 0.1)
	var bays := kit_rhythm(margin, width - margin, ordered)
	if not forward:
		bays.reverse()
	var wall: Color = look.get("wall", ZABKOWSKA_EAST_WALL)
	var frame: Color = look.get("frame", ZABKOWSKA_EAST_FRAME)
	var accent: Color = look.get("accent", ZABKOWSKA_EAST_RAIL)
	var hw: float = look.get("hw", 0.63)
	var pane_h: float = look.get("pane_h", 1.40)
	var runs: Array = look.get("runs", [])
	var loggias: Array = look.get("loggias", [])
	var oriels: Array = look.get("oriels", [])
	var head_row: int = look.get("head_row", -1)
	var rail: int = look.get("rail", Rail.SCREEN)
	var flat_top: bool = look.get("flat_top", false)
	kit_face(look.get("offset", 0.0))
	kit_night("flats_warm")
	kit_flat(6.0)
	for col in bays.size():
		var u := bays[col]
		for row in sills.size():
			var y := _g + float(sills[row])
			if col in oriels and row in [1, 2, 3, 4]:
				continue
			if col in loggias:
				var opening_h := pane_h + 0.74
				if row + 1 < sills.size():
					opening_h = minf(opening_h, float(sills[row + 1]) - float(sills[row]) - 0.10)
				kit_loggia(u, y - 0.52, opening_h, hw + 0.29, rail, accent, wall, ZABKOWSKA_EAST_GLASS)
			elif row == head_row:
				kit_tenement_window(u, y, pane_h, hw, frame, accent, Head.LINTEL, ZABKOWSKA_EAST_GLASS, Bars.MULLION)
			elif flat_top and row == sills.size() - 1:
				kit_panes([u], [y], hw * 2.0, pane_h, ZABKOWSKA_EAST_GLASS)
			else:
				var bars: int = look.get("base_bars", Bars.NONE) if row == 0 else Bars.NONE
				kit_casement(u, y, pane_h, hw, frame, ZABKOWSKA_EAST_GLASS, bars, bars != Bars.NONE)
			if col in runs:
				var half_run: float = look.get("half_run", 0.97)
				kit_balcony_run(u - half_run, u + half_run, y - 0.57, rail, accent, wall.lightened(0.04),
					look.get("depth", 0.9))
				kit_shade(u - half_run, u + half_run, y - 0.77, 0.25, wall)
		if col in oriels:
			kit_oriel(u, _g + 7.85, _g + 20.55, 0.94, wall.lightened(0.07), frame, ZABKOWSKA_EAST_GLASS, 3.17)
	if look.has("eave"):
		kit_shade(margin, width - margin, _g + float(look["eave"]), look.get("shade_h", 0.29), wall)
	if look.has("stair"):
		var pos: float = look["stair"]
		kit_night("glass_lantern")
		kit_stair_strip(width * (pos if forward else 1.0 - pos), _g + 4.15,
			_g + float(look.get("stair_top", 18.3)), 0.36, accent, Color("#7a8588"), 3.05)
	kit_night("office_rows")
	var shops: Array = look.get("shops", [])
	var shop_top: float = look.get("shop_top", 2.9)
	var shop_hw: float = look.get("shop_hw", 1.30)
	var shop_glass := Color("#536369")
	var warm_shop: int = look.get("warm", -1)
	for i in shops.size():
		var fraction: float = shops[i]
		var u := width * (fraction if forward else 1.0 - fraction)
		kit_shopfront(u, _g + 0.15, _g + shop_top, shop_hw,
			look.get("shop_frame", ZABKOWSKA_EAST_SHOP), shop_glass, accent.darkened(0.22))
		# The stock shopfront lights its door and display together. Keep the door and the other
		# shop displays dark so each site has one scheduled warm pane.
		kit_panes([u + shop_hw * 0.70 - 0.02], [_g + 0.20], shop_hw * 0.60 - 0.12,
			shop_top - 0.28, shop_glass, 0.09, false)
		if i == warm_shop:
			var grade := _g
			_g += 0.50
			kit_lobby(u - shop_hw + 0.08, u + shop_hw * 0.4 - 0.04, shop_top - 0.58,
				Color("#ac8f6d"), true)
			_g = grade
		else:
			kit_panes([u - shop_hw * 0.30 + 0.02], [_g + 0.60], shop_hw * 1.40 - 0.12,
				shop_top - 0.68, shop_glass, 0.09, false)
	if look.has("gate"):
		var fraction: float = look["gate"]
		kit_gateway(width * (fraction if forward else 1.0 - fraction), _g + 0.10,
			look.get("gate_h", 2.75), look.get("gate_hw", 1.22), accent, look.get("arched", false))


func _zabkowska_east_plain(a: Vector2, b: Vector2, out: Vector2, count: int, levels: Array,
		stair := false) -> void:
	var width := _zabkowska_east_edge(a, b, out)
	kit_night("flats_warm")
	kit_flat(6.0)
	var sills: Array = []
	for level: float in levels:
		sills.append(_g + level)
	kit_panes(_spread(0.85, width - 0.85, count), sills, 1.01, 1.33, ZABKOWSKA_EAST_GLASS)
	if stair:
		kit_night("glass_lantern")
		kit_stair_strip(width - 0.65, _g + 4.0, _g + 16.8, 0.25, Color("#7e776e"), Color("#737d82"), 3.2)


## Small roof dormers use the same shallow casement as the levels below. The body starts inside
## the steep pitch and the cap is inset, so the row reads at the overhead driving angle.
func _zabkowska_east_dormers(positions: Array, out: Vector2, roof: Color) -> void:
	for pos: Vector3 in positions:
		var centre := Vector2(pos.x, pos.y)
		_zabkowska_east_edge(centre - Vector2(0.59, 0), centre + Vector2(0.59, 0), out)
		var body := _lrect(Rect2(0.0, -1.16, 1.18, 1.16))
		var cap := _lrect(Rect2(0.12, -1.05, 0.94, 0.85))
		_prism(body, _g + pos.z - 0.95, _g + pos.z + 0.88, Color("#a7afa1"), Color.TRANSPARENT)
		_frustum(body, _g + pos.z + 0.88, cap, _g + pos.z + 1.26, roof, roof)
		kit_night("flats_warm")
		kit_casement(0.59, _g + pos.z + 0.10, 0.65, 0.36, ZABKOWSKA_EAST_FRAME,
			ZABKOWSKA_EAST_GLASS, Bars.NONE, false)


func _zabkowska_east_north_dress() -> void:
	var rows := [4.75, 7.83, 10.89, 13.98, 15.97]
	var upper := [5.2, 8.35, 11.5, 14.62, 17.75]
	_zabkowska_east_face(Vector2(28.72, -36.88), Vector2(29.30, -15.00), Vector2.LEFT,
		[1.3, 1, 0.9, 1.2, 1, 1.1, 1.5], rows, {"eave": 17.35, "pane_h": 1.22})
	_zabkowska_east_face(Vector2(30.54, -9.70), Vector2(32.32, -9.29), Vector2.DOWN,
		[1], rows, {"runs": [0], "half_run": 0.95, "hw": 0.60, "depth": 0.96, "rail": Rail.GLASS})
	_zabkowska_east_face(Vector2(31.70, -11.18), Vector2(62.95, -12.52), Vector2.DOWN,
		[1.7, 1, 1.05, 1, 0.85, 1.1, 1, 1.25, 1, 1.7], rows,
		{"loggias": [8], "flat_top": true, "accent": Color("#7a6c67"), "shops": [0.22, 0.39, 0.53, 0.67, 0.81],
			"warm": 2, "shop_frame": Color("#617664"), "shop_hw": 1.53, "pane_h": 1.22})
	_zabkowska_east_face(Vector2(63.21, -12.62), Vector2(88.85, -12.17), Vector2.DOWN,
		[1.4, 1, 1.1, 0.9, 1.15, 1, 1.1, 1.2, 1.45], upper,
		{"loggias": [0], "flat_top": true, "gate": 0.54, "gate_hw": 1.48,
			"shops": [0.12, 0.28, 0.72, 0.88], "shop_hw": 1.47})
	var narrow := [1.4, 1, 1.1, 1, 0.95, 1, -0.8, 1, 1.2, 1, 1.35]
	_zabkowska_east_face(Vector2(88.92, -14.18), Vector2(119.2, -14.52), Vector2.DOWN,
		narrow, [7.13, 9.33], {"wall": Color("#c1b7a4"), "pane_h": 1.18})
	_zabkowska_east_face(Vector2(89.02, -12.03), Vector2(119.2, -12.30), Vector2.DOWN,
		narrow, [12.23, 15.5], {"eave": 18.12})
	_zabkowska_east_face(Vector2(91.08, -12.73), Vector2(121.18, -12.20), Vector2.DOWN,
		narrow, [19.0], {"pane_h": 1.22})
	_zabkowska_east_face(Vector2(87.8, -12.25), Vector2(110.65, -12.42), Vector2.DOWN,
		[1.04, 1, 1.07, 0.9, 1.1, -1.08], [1.18],
		{"base_bars": Bars.MULLION, "frame": Color("#758776"), "accent": Color("#877d6b"),
			"pane_h": 2.25, "hw": 0.82, "gate": 0.89, "gate_hw": 0.67})
	_zabkowska_east_face(Vector2(133.4, -11.12), Vector2(150.88, -10.53), Vector2.DOWN,
		[1.2, 1, 0.9, 1, 1.25], [1.14],
		{"head_row": 0, "frame": Color("#798979"), "accent": Color("#9c9080"), "pane_h": 2.17, "hw": 0.73})
	_zabkowska_east_face(Vector2(121.23, -11.70), Vector2(142.87, -12.71), Vector2.DOWN,
		[1.45, 1, 0.95, 1.2, 1, 0.9, 1.1, 1.2], [12.02, 15.16, 17.82],
		{"loggias": [0, 7]})
	_zabkowska_east_face(Vector2(121.28, -12.25), Vector2(151.94, -10.65), Vector2.DOWN,
		[1.45, 1, 0.95, 1.2, 1, 0.9, 1.1, 1.2, 1.15, 1, 1.3], [20.10], {"flat_top": true})
	_zabkowska_east_face(Vector2(142.96, -10.93), Vector2(151.94, -10.65), Vector2.DOWN,
		[1.2, 1, 1.3], [7.42, 10.12, 12.98, 16.12], {"pane_h": 1.17})
	_zabkowska_east_face(Vector2(173.43, -11.85), Vector2(185.9, -11.48), Vector2.DOWN,
		[1.1, 1, 1.15, 1.3], [4.8, 7.86, 10.99, 14.13, 17.30, 20.40],
		{"loggias": [0], "eave": 22.26, "shade_h": 0.19})
	_zabkowska_east_face(Vector2(173.15, -42.91), Vector2(185.9, -11.48), Vector2.RIGHT,
		[1.4, 1, 1.15, 0.9, 1, 1.15, 1, 1.1], [4.8, 7.86, 10.99, 14.13, 17.30, 20.40],
		{"stair": 0.96, "eave": 22.26, "shade_h": 0.19})
	_zabkowska_east_plain(Vector2(64.1, -23.92), Vector2(90.94, -24.90), Vector2.UP,
		5, [5.2, 8.4, 11.55, 14.7, 17.77], true)
	_zabkowska_east_plain(Vector2(79.69, -41.31), Vector2(102.57, -42.40), Vector2.DOWN,
		4, [4.67, 7.93, 11.15, 14.15])
	_zabkowska_east_plain(Vector2(33.11, -51.88), Vector2(62.87, -53.22), Vector2.UP,
		4, [6.10, 9.25, 12.40])
	_zabkowska_east_face(Vector2(119.3, -13.71), Vector2(142.87, -12.71), Vector2.DOWN,
		[], [], {"shops": [0.19, 0.38], "shop_hw": 1.42})
	_zabkowska_east_dormers([Vector3(42.4, -13.14, 18.75), Vector3(51.0, -13.58, 18.8),
		Vector3(68.2, -14.0, 20.55), Vector3(98.8, -14.17, 22.62)], Vector2.DOWN, ZABKOWSKA_EAST_GREEN)


func _zabkowska_east_brzeska_dress() -> void:
	var blue := Color("#8a9aa2")
	var sage := Color("#91a096")
	var gold := Color("#a48259")
	var rows := [4.94, 8.07, 11.19, 14.30, 17.43, 20.42]
	_zabkowska_east_face(Vector2(15.90, 12.87), Vector2(37.75, 12.88), Vector2.UP,
		[1.4, 1, 1, 1.2, 1.4, 1, 0.95], rows,
		{"wall": blue, "accent": gold, "loggias": [4], "shops": [0.17, 0.36, 0.61, 0.83],
			"shop_hw": 1.60, "shop_frame": gold, "warm": 2, "base_bars": Bars.CROSS, "eave": 22.52})
	_zabkowska_east_face(Vector2(37.81, 12.91), Vector2(69.65, 12.92), Vector2.UP,
		[1.15, 1, 1.12, 0.92, 1.15, 1, 1.18, 0.95, 1.35], rows,
		{"wall": sage, "accent": Color("#6c796c"), "shops": [0.10, 0.24, 0.36, 0.72, 0.87],
			"gate": 0.53, "gate_hw": 1.85, "gate_h": 3.35, "base_bars": Bars.CROSS, "eave": 22.7})
	_zabkowska_east_face(Vector2(69.71, 12.93), Vector2(81.66, 12.93), Vector2.UP,
		[1.1, 1.3, 0.9, 1.05], rows, {"wall": Color("#b5a08a"), "shops": [0.20, 0.72], "eave": 21.8})
	_zabkowska_east_face(Vector2(12.28, 18.10), Vector2(20.15, 45.73), Vector2.LEFT,
		[1.45, 1, 1, 1.5, 1, 0.95, 1.2], rows,
		{"wall": blue, "accent": gold, "runs": [2], "base_bars": Bars.MULLION, "shop_hw": 1.45,
			"shops": [0.15, 0.36, 0.57, 0.82], "eave": 22.3})
	_zabkowska_east_face(Vector2(12.28, 18.10), Vector2(15.90, 12.87), Vector2.LEFT,
		[-1], [], {"stair": 0.5, "stair_top": 21.9, "accent": gold, "shops": [0.50], "shop_hw": 1.37})
	_zabkowska_east_plain(Vector2(37.81, 24.98), Vector2(69.62, 24.83), Vector2.DOWN,
		7, [5.1, 8.3, 11.4, 14.55, 17.75, 20.55])
	_zabkowska_east_plain(Vector2(27.25, 25.01), Vector2(32.76, 44.88), Vector2.RIGHT,
		4, [5.0, 8.2, 11.35, 14.5, 17.66])
	_zabkowska_east_plain(Vector2(70.74, 24.84), Vector2(70.38, 43.09), Vector2.LEFT,
		4, [5.1, 8.3, 11.4, 14.55, 17.75])
	_zabkowska_east_plain(Vector2(83.13, 14.30), Vector2(83.07, 43.63), Vector2.RIGHT,
		6, [5.1, 8.3, 11.4, 14.55, 17.75, 20.38])
	var width := _zabkowska_east_edge(Vector2(37.81, 12.91), Vector2(69.65, 12.92), Vector2.UP)
	kit_ledge(0.42, width - 0.42, _g + 22.72, 0.18, Color("#9c755d"), 0.19)
	_zabkowska_east_edge(Vector2(15.90, 12.87), Vector2(69.65, 12.92), Vector2.DOWN)
	for u: float in [12.2, 24.9, 31.0, 40.4, 50.8]:
		kit_chimney(u, 5.2, _g + 25.4, 1.35, Color("#8a807a"), 0.86)


func _zabkowska_east_middle_dress() -> void:
	var wall := Color("#d0c7b8")
	var ochre := Color("#988459")
	var rows := [4.70, 7.88, 11.06, 14.24, 17.42, 19.35]
	_zabkowska_east_face(Vector2(93.89, 12.91), Vector2(122.11, 13.80), Vector2.UP,
		[1.3, 1, 1.45, 1, 0.95, 1.4, 1, 1.2], rows,
		{"wall": wall, "accent": ochre, "oriels": [2, 5], "loggias": [0], "base_bars": Bars.MULLION,
			"shops": [0.13, 0.27, 0.43, 0.68, 0.87], "warm": 2, "shop_hw": 1.63})
	_zabkowska_east_face(Vector2(122.11, 13.80), Vector2(150.01, 14.84), Vector2.UP,
		[1, 1.48, 1, 1.05, 1.48, 1, 1.12, 1.48, 1, 1, 0.9, 1.45, 1.1], rows,
		{"wall": wall, "accent": ochre, "oriels": [1, 4, 7, 11], "hw": 0.53, "base_bars": Bars.MULLION,
			"shops": [0.13, 0.30, 0.69, 0.85], "gate": 0.49, "shop_hw": 1.53, "eave": 20.95})
	_zabkowska_east_face(Vector2(93.52, 24.05), Vector2(93.89, 12.91), Vector2.LEFT,
		[1.4, 1, -0.8, 1.15, 1.4], rows,
		{"wall": wall, "accent": ochre, "loggias": [0], "stair": 0.51, "stair_top": 19.5, "hw": 0.53})
	_zabkowska_east_plain(Vector2(103.1, 25.96), Vector2(136.51, 27.44), Vector2.DOWN,
		8, [4.8, 7.97, 11.1, 14.24, 17.4])
	_zabkowska_east_plain(Vector2(135.8, 48.96), Vector2(136.51, 27.44), Vector2.LEFT,
		5, [4.8, 7.97, 11.1, 14.24, 17.4], true)
	_zabkowska_east_plain(Vector2(83.2, 63.36), Vector2(135.70, 54.01), Vector2.UP,
		11, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(95.25, 103.46), Vector2(88.34, 72.17), Vector2.LEFT,
		6, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(150.58, 91.81), Vector2(144.02, 60.02), Vector2.RIGHT,
		6, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(101.96, 74.06), Vector2(107.64, 100.77), Vector2.RIGHT,
		5, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(122.11, 69.56), Vector2(101.96, 74.06), Vector2.DOWN,
		4, [4.9, 8.03, 11.2, 14.35, 17.55])
	_zabkowska_east_plain(Vector2(143.43, 38.65), Vector2(143.81, 27.73), Vector2.RIGHT,
		3, [4.8, 7.97, 11.1, 14.24, 17.4])
	_zabkowska_east_dormers([Vector3(105.1, 14.5, 22.5), Vector3(115.3, 14.8, 22.5),
		Vector3(132.4, 15.4, 23.45), Vector3(139.3, 15.55, 23.50), Vector3(145.1, 16.05, 23.38)],
		Vector2.UP, Color("#688b76"))
	_zabkowska_east_dormers([Vector3(110.2, 65.1, 23.9), Vector3(119.0, 63.16, 23.65),
		Vector3(127.1, 61.6, 23.62), Vector3(133.6, 60.35, 23.55)], Vector2.UP, Color("#688b76"))


func _zabkowska_east_markowska_dress() -> void:
	var old_rows := [4.94, 8.16, 11.37, 14.61]
	var new_rows := [4.24, 7.43, 10.64, 13.82]
	var dark := Color("#42484c")
	var grey := Color("#b4aa96")
	var salmon := Color("#c3a38e")
	var wall := Color("#cbc9c3")
	var return_rhythm := [1.1, 1, 1.05, 1, 1.16, 1.5, 1, 1.05, 1, 1, 1.18, 1.5, 1, 1, 1.15, 1, 1.1]
	var front_rhythm := [1, 1.18, 1.05, 1, 1.15, 1.1]
	_zabkowska_east_face(Vector2(150.05, 14.85), Vector2(170.07, 15.29), Vector2.UP,
		[1.05, 1, 1.3, 1, 1.15, 1.3, 0.95], old_rows,
		{"wall": grey, "accent": Color("#746a5e"), "head_row": 0, "runs": [3], "eave": 17.45,
			"shops": [0.14, 0.34, 0.67, 0.87], "gate": 0.50, "arched": true, "gate_h": 2.18})
	_zabkowska_east_face(Vector2(170.14, 15.32), Vector2(201.84, 17.28), Vector2.UP,
		[1.25, 0.9, 1, 1.05, 1.25, 1, 1, 1.25, 1, 0.95, 1.15, 1.2], old_rows,
		{"wall": salmon, "accent": Color("#796b5f"), "runs": [1, 5, 9], "base_bars": Bars.MULLION,
			"shops": [0.10, 0.23, 0.36, 0.53, 0.70, 0.87], "shop_hw": 1.42, "eave": 17.36})
	_zabkowska_east_face(Vector2(201.92, 17.28), Vector2(218.21, 18.15), Vector2.UP,
		front_rhythm, new_rows, {"wall": wall, "frame": dark, "accent": dark, "base_bars": Bars.MULLION,
			"shop_hw": 1.95, "shops": [0.20, 0.52, 0.82], "shop_top": 2.71})
	_zabkowska_east_face(Vector2(218.21, 18.15), Vector2(220.25, 19.93), Vector2.UP,
		[1], new_rows, {"wall": wall, "frame": dark, "accent": dark, "hw": 0.46})
	_zabkowska_east_face(Vector2(220.25, 19.93), Vector2(219.57, 85.82), Vector2.RIGHT,
		return_rhythm, new_rows, {"wall": wall, "frame": dark, "accent": dark, "loggias": [5, 11],
			"shops": [0.071, 0.145, 0.225, 0.30, 0.47, 0.56], "shop_hw": 2.08, "shop_top": 2.71,
			"warm": 2, "gate": 0.385, "gate_hw": 1.74, "gate_h": 3.10, "eave": 16.75,
			"base_bars": Bars.MULLION})
	_zabkowska_east_face(Vector2(201.92, 17.28), Vector2(218.21, 18.15), Vector2.UP,
		front_rhythm, [17.70], {"wall": wall, "frame": dark, "offset": -0.82, "pane_h": 1.42})
	_zabkowska_east_face(Vector2(220.25, 19.93), Vector2(219.57, 85.82), Vector2.RIGHT,
		return_rhythm, [17.70], {"wall": wall, "frame": dark, "offset": -0.82, "pane_h": 1.42})
	_zabkowska_east_plain(Vector2(174.10, 55.51), Vector2(207.04, 50.99), Vector2.DOWN,
		8, [4.7, 7.9, 11.0, 14.15], true)
	_zabkowska_east_plain(Vector2(170.90, 30.42), Vector2(202.59, 30.16), Vector2.DOWN,
		8, [4.7, 7.9, 11.0, 14.15])
	_zabkowska_east_plain(Vector2(166.99, 92.29), Vector2(205.81, 84.63), Vector2.DOWN,
		9, [4.7, 7.9, 11.0, 14.15])
	_zabkowska_east_plain(Vector2(174.94, 53.87), Vector2(176.24, 74.34), Vector2.LEFT,
		4, [4.6, 7.7, 10.8, 13.9])
	_zabkowska_east_edge(Vector2(150.05, 14.85), Vector2(170.07, 15.29), Vector2.DOWN)
	for chimney: Vector2 in [Vector2(3.3, 6.1), Vector2(8.5, 7.4), Vector2(15.2, 7.1),
			Vector2(25.7, 8.9), Vector2(31.3, 9.1), Vector2(39.4, 9.2), Vector2(47.4, 10.6)]:
		var height := 18.7 if chimney.x < 20.0 else 18.47
		kit_chimney(chimney.x, chimney.y, _g + height, 1.05, Color("#7f736c"), 0.83)
# --- Brzeska, from Ząbkowska to Kijowska (docs/landmarks/specs/brzeska_*.md) -----------------

const BRZESKA_ORIGIN := Vector2(1139.6, -2150.7)
const BRZESKA_AXIS := Vector2(0.672, 0.740)
const BRZESKA_SLATE := Color("#62646c")
const BRZESKA_ZINC := Color("#74777f")
const BRZESKA_BRICK := Color("#996953")
const BRZESKA_YARD := Color("#9f7460")
const BRZESKA_FRAME := Color("#ded8c6")
const BRZESKA_DARK_FRAME := Color("#44423c")
const BRZESKA_GLASS := Color("#5d6265")
const BRZESKA_IRON := Color("#454847")
const BRZESKA_LANDING := Color("#ab8b69")
const BRZESKA_WARM := Color("#b59971")

## Counts from the address photographs, in north-to-south street order. Gate
## and shop pairs give their position along the edge and their half width.
const BRZESKA_FRONTS := {
	"23": {"rhythm": [1, -0.55, 1.45, 1], "accent": Color("#504942"),
		"shop": Vector2(0.61, 2.0), "warm_shop": true, "shutters": [0.22, 0.82]},
	"21": {"rhythm": [1, 1, 1, 1, 1.2, 1, 1, 1, 1], "rows": [4.35, 7.38, 10.37],
		"accent": Color("#796051"), "gate": Vector2(0.53, 1.18), "overlight": true,
		"weathered": true, "brick": true, "stacks": [0.23, 0.78]},
	"19": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1], "rows": [4.30, 7.32, 10.35, 13.38],
		"accent": Color("#736451"), "gate": Vector2(0.51, 1.16), "overlight": true,
		"balconies": {2: [0, 1, 2], 5: [0, 1, 2]}, "stone": [2, 5], "weathered": true, "brick": true,
		"stacks": [0.25, 0.74]},
	"17A": {"rhythm": [1, 1, 1, 1.3, 1, 1, 1, 1], "rows": [4.62, 7.91, 11.18, 14.63],
		"accent": Color("#7f766c"), "gate": Vector2(0.48, 1.22), "square": true,
		"pane": Vector2(0.60, 1.73), "stacks": [0.31, 0.69]},
	"15/17": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1], "rows": [4.62, 7.76, 10.78],
		"accent": Color("#967261"), "gate": Vector2(0.51, 1.22),
		"balconies": {2: [0, 1, 2], 5: [0, 1]}, "stone": [0, 2, 5, 7],
		"weathered": true, "brick": true, "stacks": [0.26, 0.66]},
	"13": {"bars": Bars.NONE, "first_bars": Bars.MULLION, "rhythm": [1, 1, 1, 1, 1.3, 1, 1, 1, 1, 1], "rows": [4.26, 7.33, 10.45],
		"accent": Color("#805b4c"), "gate": Vector2(0.48, 1.19), "shutters": [0.15, 0.26, 0.69, 0.82],
		"balconies": {4: [1]}, "weathered": true, "brick": true, "stacks": [0.24, 0.72]},
	"11": {"rhythm": [1, 1, 1.2, 1, 1, 1.4, 1, 1, 1.2, 1, 1], "rows": [4.42, 7.52, 10.68],
		"accent": Color("#a48872"), "gate": Vector2(0.50, 1.14), "shutters": [0.15, 0.28, 0.68, 0.83],
		"balconies": {2: [0, 1, 2], 5: [0, 1], 8: [0, 1, 2]},
		"stone": [0, 2, 5, 8, 10], "weathered": true, "stacks": [0.31, 0.74]},
	"9": {"bars": Bars.NONE, "rhythm": [1, 1, 1.2, 1, 1.2, 1, 1], "rows": [4.41, 7.54, 10.62],
		"accent": Color("#a28976"), "profile": "public_dark", "gate": Vector2(0.48, 1.17),
		"shutters": [0.21, 0.77],
		"balconies": {2: [0, 1], 4: [0, 1]}, "stone": [0, 1, 2, 3, 4, 5, 6],
		"boarded": true, "weathered": true, "stacks": [0.29, 0.79]},
	"7": {"rhythm": [1, 1, 1.25, 1, 1, 1.25, 1, 1, 1], "rows": [4.92, 8.35, 11.60],
		"accent": Color("#886b56"), "gate": Vector2(0.49, 1.28), "shutters": [0.18, 0.79],
		"balconies": {2: [0, 1], 5: [0, 1], 7: [0]}, "stone": [2, 4, 5, 7],
		"weathered": true, "brick": true, "stacks": [0.23, 0.72]},
	"5": {"bars": Bars.MULLION, "rhythm": [1, 1, 1, 1, 1.3, 1, 1, 1, 1], "rows": [4.78, 8.0, 11.24, 14.46],
		"accent": Color("#9a7650"), "gate": Vector2(0.50, 1.35), "shutters": [0.18, 0.78],
		"balconies": {2: [0, 1], 6: [0, 1]}, "weathered": true, "brick": true, "stacks": [0.22, 0.78]},
	"K3_Brzeska": {"rhythm": [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.3], "rows": [4.61, 7.81, 11.2],
		"accent": Color("#a1835e"), "profile": "office_rows", "shutters": [0.21, 0.38, 0.67],
		"balconies": {2: [0, 1], 5: [0, 1]}, "stone": [0, 2, 5, 8], "cornice": true},
	"K3_Kijowska": {"rhythm": [1.3, 1, 1, 1, 1], "rows": [4.61, 7.81, 11.2],
		"accent": Color("#a1835e"), "profile": "office_rows", "lobby": Vector2(0.52, 0.88),
		"pane": Vector2(0.51, 1.66), "stone": [0, 2, 4], "cornice": true},
	"K3_podium": {"rhythm": [-0.6, 1, 1, 1.25, 1, 1, -0.6], "rows": [4.05, 7.18, 10.25],
		"accent": Color("#827863"), "profile": "office_rows", "pane": Vector2(1.13, 1.56)},
	"20": {"bars": Bars.MULLION, "rhythm": [1, 1.2, 1, 1, 1.15, 1, 1.2, 1], "rows": [4.30, 7.30, 10.30, 13.30, 16.25],
		"accent": Color("#786f59"), "gate": Vector2(0.52, 1.18), "square": true, "shutters": [0.16],
		"balconies": {1: [0, 1, 2, 3, 4], 4: [0, 1, 2, 3], 6: [1, 2, 3, 4]},
		"rail": Rail.SOLID, "stacks": [0.27, 0.73]},
	"18": {"rhythm": [1, 1, 1, 1.45, 1, 1, 1], "rows": [4.89, 8.20, 11.53, 14.77],
		"accent": Color("#94704b"), "gate": Vector2(0.51, 1.24), "shutters": [0.19, 0.81],
		"stone": [0, 2, 3, 4, 6], "head": Head.GABLE, "balconies": {2: [0, 1], 4: [0, 1]},
		"cornice": true, "stacks": [0.29, 0.78]},
	"16": {"rhythm": [-1, 1.8, 1], "accent": Color("#51483f"), "shop": Vector2(0.62, 1.58)},
	"14A": {"bars": Bars.NONE, "rhythm": [1, 1, 1, 1.25, 1, 1, 1, 1], "rows": [4.44, 7.62, 10.83],
		"accent": Color("#b49a7d"), "gate": Vector2(0.55, 1.19), "shutters": [0.19, 0.81],
		"stone": [1, 3, 6], "balconies": {2: [0], 5: [1]}, "weathered": true, "brick": true, "stacks": [0.22, 0.76]},
	"14": {"bars": Bars.NONE, "rhythm": [1, 1, 1, 1.2, 1, 1, 1, 1], "rows": [4.42, 7.6, 10.81],
		"accent": Color("#b1977c"), "gate": Vector2(0.48, 1.21), "shutters": [0.23],
		"stone": [0, 3, 7], "weathered": true, "brick": true, "stacks": [0.32, 0.78]},
	"12": {"rhythm": [1, 1, 1.1, 1.25, 1.1, 1, 1], "rows": [4.58, 8.49], "pane": Vector2(0.67, 1.92),
		"accent": Color("#9a764f"), "profile": "public_dark", "lobby": Vector2(0.51, 0.82),
		"stone": [0, 1, 2, 3, 4, 5, 6], "head": Head.ARCH, "cornice": true},
	"12_wing": {"bars": Bars.NONE, "rhythm": [1, 1, -0.7, 1, 1], "rows": [4.44, 7.74, 11.1],
		"accent": Color("#80735c"), "profile": "public_dark", "pane": Vector2(0.84, 1.58)},
	"10": {"rhythm": [1.3, 1, 1, -0.55, 1, 1.3], "rows": [3.96, 6.96, 9.96, 12.96, 15.96],
		"accent": Color("#606361"), "frame": BRZESKA_DARK_FRAME, "pane": Vector2(0.92, 1.72),
		"loggias": [0, 4], "gate": Vector2(0.51, 1.15), "square": true, "shutters": [0.19, 0.81]},
	"8": {"rhythm": [1, 1.2, 1, 1.2, 1], "rows": [4.90, 7.68, 10.36, 13.10, 15.81],
		"accent": Color("#686661"), "frame": BRZESKA_DARK_FRAME, "pane": Vector2(0.76, 1.61),
		"loggias": [1, 3], "gate": Vector2(0.36, 1.05), "square": true},
	"8_mill": {"rhythm": [1, -0.8, 1], "accent": Color("#6b4e3e"), "shutters": [0.24, 0.74]},
	"6": {"rhythm": [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1], "rows": [4.62, 7.78, 10.99, 14.18],
		"accent": Color("#796958"), "gate": Vector2(0.51, 1.10), "shop": Vector2(0.23, 1.50), "transom": true,
		"balconies": {2: [0, 1, 2], 6: [0, 1, 2]}, "rail": Rail.SOLID, "weathered": true, "brick": true,
		"stacks": [0.31, 0.78]},
	"4": {"rhythm": [1, 1.25, 1, 1, 1.15, 1, 1.25, 1], "rows": [4.27, 7.42, 10.59, 13.76],
		"accent": Color("#847361"), "gate": Vector2(0.43, 1.09), "shutters": [0.17, 0.76],
		"balconies": {1: [0, 1, 2], 6: [0, 1, 2, 3]}, "rail": Rail.SOLID, "weathered": true,
		"stacks": [0.26, 0.73]},
	"2_Brzeska": {"rhythm": [1, 1, 1.3, 1, 1, 1.3, 1, 1], "rows": [4.5, 7.85, 11.21, 14.59],
		"accent": Color("#536362"), "frame": BRZESKA_DARK_FRAME, "profile": "office_rows",
		"pane": Vector2(1.00, 1.95), "lobby": Vector2(0.77, 0.98)},
	"2_Kijowska": {"rhythm": [1, 1, 1, 1.3, 1, 1], "rows": [4.5, 7.85, 11.21, 14.59],
		"accent": Color("#536362"), "frame": BRZESKA_DARK_FRAME, "profile": "office_rows",
		"pane": Vector2(1.03, 2.12), "glass_corner": true},
	"5_Kijowska": {"rhythm": [1, 1, 1, 1, 1.25, 1, 1, 1, 1], "rows": [3.8, 7.0, 10.2, 13.5],
		"accent": Color("#997e61"), "frame": Color("#efdecb"), "profile": "office_rows",
		"pane": Vector2(0.61, 1.68), "stone": [0, 2, 4, 6, 8], "cornice": true},
}


## Turn each authored edge outward, then restore Brzeska's survey frame for the next range.
func _brzeska_faces(ring: PackedVector2Array, height: float, wall: Color, faces: Dictionary) -> void:
	for i: int in faces:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var id: String = faces[i]
		match id:
			"yard", "stairs", "ward", "party":
				_brzeska_rear(id, width, height, wall)
			"bridge":
				kit_night("office_rows", height)
				kit_curtain(0.22, width - 0.22, _g + 8.52, _g + 17.74, 1.36, 3.06,
						Color("#567775"), Color("#536462"), BRZESKA_DARK_FRAME)
			_:
				_brzeska_frontage(BRZESKA_FRONTS[id], width, height, wall, not _o.is_equal_approx(a))
	kit_front(BRZESKA_ORIGIN, BRZESKA_ORIGIN + BRZESKA_AXIS)
	_b = -_b


func _brzeska_frontage(look: Dictionary, width: float, height: float, wall: Color, reversed: bool) -> void:
	var rhythm: Array = look["rhythm"].duplicate()
	if reversed:
		rhythm.reverse()
	var bays := kit_rhythm(0.64, width - 0.64, rhythm)
	if reversed:
		bays.reverse()
	var frame: Color = look.get("frame", BRZESKA_FRAME)
	var accent: Color = look["accent"]
	var pane: Vector2 = look.get("pane", Vector2(0.57, 1.68))
	var rows: Array = look.get("rows", [])
	var stone: Array = look.get("stone", [])
	var loggias: Array = look.get("loggias", [])
	var balconies: Dictionary = look.get("balconies", {})
	var profile: String = look.get("profile", "flats_warm")
	kit_night(profile, height)
	if profile == "flats_warm":
		kit_flat(6.0)
	if look.get("glass_corner", false):
		kit_face(0.035)
		_kquad(0.14, width - 0.14, _g + 0.25, _g + height - 0.38, 0.027, accent.darkened(0.12))
	for floor_i in rows.size():
		var y := _g + float(rows[floor_i])
		for bay_i in bays.size():
			var u := bays[bay_i]
			if bay_i in loggias:
				kit_loggia(u, y - 0.54, 2.28, pane.x + 0.14, Rail.GLASS, accent, wall, BRZESKA_GLASS)
			elif floor_i == 0 and bay_i in stone:
				kit_tenement_window(u, y, pane.y, pane.x, frame, accent.lightened(0.18),
						look.get("head", Head.HOOD), BRZESKA_GLASS, Bars.MULLION)
			else:
				var bars: int = look.get("bars", Bars.MULLION if profile == "office_rows" else Bars.CROSS)
				if floor_i == 0:
					bars = look.get("first_bars", bars)
				kit_casement(u, y, pane.y, pane.x, frame, BRZESKA_GLASS, bars)
			if look.get("boarded", false):
				_kquad(u - pane.x - 0.015, u + pane.x + 0.015, y, y + pane.y,
						0.18, accent.lightened(0.16 if (bay_i + floor_i) % 3 == 0 else 0.04))
			if floor_i in balconies.get(bay_i, []):
				var bottom := y - 0.22
				kit_balcony_run(u - 0.90, u + 0.90, bottom, look.get("rail", Rail.SCREEN),
						BRZESKA_IRON, accent, 0.76)
				if floor_i > 0:
					kit_shade(u - 0.89, u + 0.89, bottom - 0.19, 0.18, wall)
	if look.get("cornice", false):
		kit_cornice(0.59, width - 0.59, _g + height - 0.25, accent.lightened(0.14), 0.23, 0.24)
	kit_shade(0.22, width - 0.22, _g + height - 0.45, 0.21, wall)
	if look.get("weathered", false):
		# Patch silhouettes stay on the solid spandrels between the taller windows.
		_brzeska_plaster(width * 0.14, _g + 3.37, width * 0.19, 0.63, Color("#b09a82").lerp(accent, 0.27))
		_brzeska_plaster(width * 0.70, _g + height - 1.34, width * 0.17, 0.58, Color("#9b8c7b"))
	if look.get("brick", false):
		_brzeska_courses(width * 0.05, _g + 2.63, minf(width * 0.14, 2.85), wall)
	_brzeska_base(look, width, accent, reversed)
	kit_face(0.0)


func _brzeska_base(look: Dictionary, width: float, accent: Color, reversed: bool) -> void:
	var gate: Vector2 = look.get("gate", Vector2.ZERO)
	var u := width * (1.0 - gate.x if reversed else gate.x)
	var base := accent.darkened(0.27)
	if gate.y > 0.0:
		kit_ledge(0.20, u - gate.y - 0.33, _g - 0.18, 0.31, base)
		kit_ledge(u + gate.y + 0.33, width - 0.20, _g - 0.18, 0.31, base)
		var arched: bool = not look.get("square", false)
		kit_gateway(u, _g + 0.04, 2.28 if arched else 2.71, gate.y, accent.lightened(0.14), arched)
		# Two timber leaves and the seam are confined to the rectangular part of the gate.
		_kquad(u - gate.y + 0.11, u - 0.035, _g + 0.12, _g + 2.14, _face + 0.083, BRZESKA_DARK_FRAME)
		_kquad(u + 0.035, u + gate.y - 0.11, _g + 0.12, _g + 2.14, _face + 0.083, BRZESKA_DARK_FRAME)
		if look.get("overlight", false):
			kit_crown_band(_g + 2.29, _g + 2.70, BRZESKA_WARM, u - 0.63, u + 0.63)
	else:
		kit_ledge(0.2, width - 0.2, _g - 0.18, 0.31, base)
	for position: float in look.get("shutters", []):
		var centre := width * (1.0 - position if reversed else position)
		var transition := minf(0.87, width * 0.10)
		kit_gateway(centre, _g + 0.16, 1.95, transition, accent.darkened(0.08), false)
		_kquad(centre - transition + 0.04, centre + transition - 0.04, _g + 0.23, _g + 2.00,
				_face + 0.083, accent.darkened(0.23))
	var lobby: Vector2 = look.get("lobby", Vector2.ZERO)
	if lobby.y > 0.0:
		var centre := width * (1.0 - lobby.x if reversed else lobby.x)
		kit_gateway(centre, _g + 0.03, 2.72, lobby.y + 0.16, accent.lightened(0.08), false)
		kit_lobby(centre - lobby.y, centre + lobby.y, 2.52, BRZESKA_WARM)
	var shop: Vector2 = look.get("shop", Vector2.ZERO)
	if shop.y > 0.0:
		var centre := width * (1.0 - shop.x if reversed else shop.x)
		var hw := shop.y
		kit_shopfront(centre, _g + 0.22, _g + 2.56, hw, BRZESKA_DARK_FRAME, BRZESKA_GLASS, accent)
		# The photographed openings are mostly dark. Cover the kit's random shop
		# panes, then light only the chosen small display or transom.
		var dark := pack_pane(1, 0.99, 0.74)
		_kquad(centre - hw + 0.04, centre + hw * 0.4 - 0.01, _g + 0.62, _g + 2.51,
				_face + 0.086, BRZESKA_GLASS, dark)
		_kquad(centre + hw * 0.4 + 0.01, centre + hw - 0.04, _g + 0.25, _g + 2.51,
				_face + 0.086, BRZESKA_GLASS, dark)
		if look.get("warm_shop", false):
			var ground := _g
			_g += 0.66
			kit_lobby(centre - hw + 0.19, centre + hw * 0.30, 1.69, BRZESKA_WARM, true)
			_g = ground
		elif look.get("transom", false):
			kit_crown_band(_g + 2.13, _g + 2.43, BRZESKA_WARM,
					centre - hw + 0.15, centre + hw * 0.32)


## Simple sash panes, exposed masonry and a narrow amber stair bay where the
## courtyard photos show one. Blank party walls only get weathering.
func _brzeska_rear(kind: String, width: float, height: float, wall: Color) -> void:
	if kind == "party":
		_brzeska_plaster(width * 0.12, _g + height * 0.42, width * 0.43, height * 0.24, Color("#a89780"))
		_brzeska_plaster(width * 0.54, _g + 1.08, width * 0.27, height * 0.19, Color("#ae9a7f"))
		return
	var wards := kind == "ward"
	var count := clampi(roundi(width / (6.0 if wards else 4.2)), 1, 7 if wards else 12)
	var bays := _spread(0.35, width - 0.35, count)
	var stair := 0.0
	if kind == "stairs":
		stair = bays.pop_at(count / 2)
	var rows: Array = []
	for sill: float in [1.33, 4.40, 7.50, 10.65, 13.78, 16.89]:
		if sill + 1.60 < height - 0.38 and (not wards or sill > 2.0):
			rows.append(_g + sill)
	kit_night("public_dark" if kind == "ward" else "flats_warm", height)
	kit_flat(6.0)
	kit_panes(bays, rows, 0.91 if kind != "ward" else 1.12, 1.42, BRZESKA_GLASS)
	kit_shade(0.18, width - 0.18, _g + height - 0.19, 0.19, wall)
	if kind != "ward":
		_brzeska_plaster(width * 0.18, _g + 3.18, width * 0.19, 0.81, Color("#b29a82"))
		_brzeska_plaster(width * 0.63, _g + height - 1.30, width * 0.17, 0.66, Color("#987f68"))
	if kind == "stairs":
		# Keep each landing mostly dark and light only a short amber pane.
		var bottom := _g + 3.94
		var top := _g + height - 1.20
		kit_night("public_dark", height)
		kit_stair_strip(stair, bottom, top, 0.29, BRZESKA_LANDING, BRZESKA_GLASS)
		var flights := maxi(1, roundi((top - bottom) / 2.8))
		var step := (top - bottom) / flights
		for i in range(0, flights, 2):
			var y := bottom + i * step + 0.46
			_kquad(stair - 0.24, stair + 0.24, y, y + 0.64, 0.09, BRZESKA_WARM,
					pack_pane(0, 0.0, 0.58))


## Ragged remnants of lime plaster over the shared brick-coloured stone surface.
func _brzeska_plaster(u: float, y: float, w: float, h: float, colour: Color) -> void:
	var outline := PackedVector2Array([Vector2(u, y + h * 0.25), Vector2(u + w * 0.37, y),
		Vector2(u + w * 0.54, y + h * 0.18), Vector2(u + w, y + h * 0.26),
		Vector2(u + w * 0.84, y + h * 0.67), Vector2(u + w * 0.62, y + h * 0.57),
		Vector2(u + w * 0.35, y + h), Vector2(u + w * 0.08, y + h * 0.71)])
	var triangles := Geometry2D.triangulate_polygon(outline)
	for i in range(0, triangles.size(), 3):
		var a := outline[triangles[i]]
		var b := outline[triangles[i + 1]]
		var c := outline[triangles[i + 2]]
		_ktri(a.x, a.y, b.x, b.y, c.x, c.y, 0.027, colour.darkened(0.03 * float((i / 3) % 3)))


## Surviving mortar lines in a small exposed brick panel near the pavement.
func _brzeska_courses(u: float, y: float, w: float, wall: Color) -> void:
	var joint := wall.lerp(Color("#a08d7a"), 0.48)
	for course in 4:
		var x := u + (course % 2) * 0.16
		var low := y + course * 0.125
		var right := x + w - (course % 3) * 0.24
		_kquad(x, right, low, low + 0.040, 0.028, joint)
		for fraction: float in [0.31, 0.68]:
			var cut := lerpf(x, right, fraction) + (course % 2) * 0.08
			_kquad(cut, cut + 0.032, low + 0.043, low + 0.123, 0.028, joint)


## Interior points of the individual plots. The Ząbkowska-addressed corner and
## Brzeska 29/31 keep their existing models. The market uses only no. 23's hall.
const BRZESKA_OUTLINES := {
	"brzeska_west_north": [Vector2(1206, -2054), Vector2(1226, -2030), Vector2(1181, -2022),
		Vector2(1240, -2014), Vector2(1209, -2006), Vector2(1257, -1996), Vector2(1218, -1978),
		Vector2(1269, -1982), Vector2(1242, -1951)],
	"brzeska_west_south": [Vector2(1265, -1943), Vector2(1310, -1937), Vector2(1285, -1934),
		Vector2(1304, -1917), Vector2(1309, -1903), Vector2(1343, -1901), Vector2(1363, -1879),
		Vector2(1346, -1879), Vector2(1349, -1850), Vector2(1334, -1840), Vector2(1382, -1858),
		Vector2(1366, -1842)],
	"brzeska_east_north": [Vector2(1193, -2112), Vector2(1214, -2097), Vector2(1218, -2081),
		Vector2(1248, -2051), Vector2(1259, -2039), Vector2(1280, -2017), Vector2(1335, -2069)],
	"brzeska_east_south": [Vector2(1309, -1984), Vector2(1333, -1956), Vector2(1362, -1927),
		Vector2(1380, -1906), Vector2(1410, -1873), Vector2(1434, -1891)],
}

## Vertex means of bent OSM plots and bounding-box centres of LoD2 runs
## can land in empty yards. Only those individual centres need extra cuts.
const BRZESKA_COURT_CUTS := {
	"brzeska_west_north": [Vector2(1210.19, -2027.13), Vector2(1207.78, -2025.42),
		Vector2(1244.40, -1991.13), Vector2(1262.87, -1975.03), Vector2(1259.70, -1971.70)],
	"brzeska_west_south": [Vector2(1334.18, -1897.34), Vector2(1331.45, -1897.83)],
	"brzeska_east_north": [Vector2(1200.88, -2118.08), Vector2(1253.38, -2063.98),
		Vector2(1249.44, -2061.76), Vector2(1268.67, -2038.95), Vector2(1331.65, -2043.62)],
	"brzeska_east_south": [Vector2(1316.83, -1995.29), Vector2(1367.11, -1934.57)],
}


func _find_brzeska() -> void:
	for key: String in BRZESKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in BRZESKA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != BRZESKA_OUTLINES[key].size():
			continue
		for at: Vector2 in BRZESKA_COURT_CUTS[key]:
			outlines.append(_square(at, 0.65))
		var keep: Array[PackedVector2Array] = []
		if key == "brzeska_west_south":
			# Freestanding fixture in no. 13's court.
			keep.append(_outline_at(Vector2(1274.8, -1946.3)))
		_add_site(key, outlines, keep)
		sites[-1]["quiet"] = true


func _build_brzeska(key: String) -> void:
	kit_front(BRZESKA_ORIGIN, BRZESKA_ORIGIN + BRZESKA_AXIS)
	_b = -_b  # Positive v goes east, positive u goes toward Kijowska.
	_mode = M_STONE
	match key:
		"brzeska_west_north":
			_brzeska_west_north()
		"brzeska_west_south":
			_brzeska_west_south()
		"brzeska_east_north":
			_brzeska_east_north()
		"brzeska_east_south":
			_brzeska_east_south()


func _brzeska_grade(u: float, v: float) -> void:
	var p := _w(u, v)
	_g = map.terrain_height(p.x, p.y)


## Four eave corners in street coordinates, with the first edge parallel to the ridge.
func _brzeska_range(plan: Array, height: float, rise: float, wall: Color,
		roof := BRZESKA_SLATE, rear_roof := Color.TRANSPARENT, faces := {}) -> void:
	var ring := _lpoly(plan)
	var eave := _g + height
	_prism(ring, _g - 1.4, eave, wall, Color.TRANSPARENT)
	_collide(ring)
	var start := ring[0].lerp(ring[3], 0.5)
	var end := ring[1].lerp(ring[2], 0.5)
	var hip := minf(0.24, ring[0].distance_to(ring[3]) * 0.42 / start.distance_to(end))
	var a := start.lerp(end, hip)
	var b := end.lerp(start, hip)
	var lip := (ring[3] - ring[0]).normalized() * 0.09
	var ridge := PackedVector2Array([a - lip, b - lip, b + lip, a + lip])
	var street: Dictionary = BRZESKA_FRONTS.get(faces.get(0, ""), {})
	for fraction: float in street.get("stacks", []):
		var stack := _local(a.lerp(b, fraction))
		kit_chimney(stack.x, stack.y, eave + rise - 0.34, 1.35, BRZESKA_BRICK.darkened(0.12))
	_brzeska_faces(ring, height, wall, faces)
	if rear_roof.a == 0.0:
		_frustum(ring, eave, ridge, eave + rise, roof, roof)
		return
	var peak := eave + rise
	var colours := [roof, rear_roof, rear_roof, rear_roof]
	for i in ring.size():
		var next := (i + 1) % ring.size()
		var low_a := Vector3(ring[i].x, eave, ring[i].y)
		var low_b := Vector3(ring[next].x, eave, ring[next].y)
		var high_a := Vector3(ridge[i].x, peak, ridge[i].y)
		var high_b := Vector3(ridge[next].x, peak, ridge[next].y)
		var normal := (low_b - low_a).cross(high_a - low_a).normalized()
		_quad(low_a, low_b, high_b, high_a, normal if normal.y > 0.0 else -normal, colours[i])
	_cap(ridge, peak, rear_roof)


## A flat range, a setback block or a raised connector. At grade it also carries the car walls.
func _brzeska_deck(plan: Array, height: float, wall: Color, roof: Color, base := -1.4, faces := {}) -> void:
	var ring := _lpoly(plan)
	_prism(ring, _g + base, _g + height, wall, roof)
	if base <= 0.0:
		_collide(ring)
	_brzeska_faces(ring, height, wall, faces)


func _brzeska_west_north() -> void:
	var putty := Color("#9c7560")
	var dark := Color("#886652")
	# No. 23's hall belongs to the frontage; the separate market stalls stay in the city.
	_brzeska_grade(113.0, -12.0)
	_brzeska_deck([[94.3, -10.3], [128.4, -10.3], [125.6, -21.4], [94.7, -21.4]],
			4.2, Color("#aaa299"), Color("#55565b"), -1.4,
			{0: "23"})
	# No. 21 has a long return at either side of the courtyard, with an open rear.
	_brzeska_grade(143.0, -11.0)
	_brzeska_range([[131.8, -10.3], [156.35, -10.4], [153.5, -23.5], [127.9, -23.5]],
			13.4, 2.1, putty, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "21", 2: "yard", 3: "party"})
	_brzeska_range([[127.8, -23.6], [120.6, -57.9], [125.3, -59.0], [134.7, -23.6]],
			12.2, 2.2, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "party", 2: "yard"})
	_brzeska_range([[147.5, -23.6], [143.3, -50.9], [149.4, -51.8], [153.45, -23.6]],
			12.5, 2.1, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# No. 19's street bar and narrow rear return.
	_brzeska_grade(166.5, -12.0)
	_brzeska_range([[156.3, -11.2], [177.36, -11.1], [174.9, -23.75], [153.6, -23.9]],
			16.0, 3.0, dark, BRZESKA_SLATE.darkened(0.09), Color.TRANSPARENT,
			{0: "19", 2: "stairs"})
	_brzeska_range([[153.5, -24.05], [149.55, -51.8], [156.05, -52.7], [159.2, -24.0]],
			15.5, 2.0, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# No. 17A: an open light court between the front and the substantial rear crosswing.
	_brzeska_grade(192.0, -11.0)
	_brzeska_range([[177.72, -10.5], [204.12, -10.64], [197.85, -23.6], [174.98, -23.72]],
			18.0, 3.1, Color("#bcb7ac"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "17A", 2: "yard"})
	_brzeska_range([[174.99, -23.84], [169.91, -47.86], [176.62, -48.67], [181.18, -23.84]],
			16.4, 2.7, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[198.0, -23.73], [195.76, -53.22], [189.52, -51.51], [194.76, -23.76]],
			16.4, 2.7, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[169.87, -48.0], [195.73, -53.4], [192.96, -67.42], [167.07, -62.0]],
			16.0, 3.5, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard", 2: "yard"})
	# No. 15/17: two lower wings and a short service tail.
	_brzeska_grade(216.0, -11.0)
	_brzeska_range([[204.5, -10.58], [226.88, -10.88], [224.92, -23.83], [202.0, -23.5]],
			14.0, 2.2, BRZESKA_BRICK, BRZESKA_SLATE.darkened(0.06), Color.TRANSPARENT,
			{0: "15/17", 2: "yard"})
	_brzeska_range([[202.0, -23.63], [196.52, -50.1], [202.7, -51.38], [208.05, -23.65]],
			13.5, 2.0, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[224.93, -23.98], [220.35, -53.25], [214.28, -52.08], [219.47, -23.97]],
			13.8, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_deck([[214.25, -52.25], [220.31, -53.4], [218.0, -66.25], [212.5, -65.75]],
			5.0, Color("#a08e7e"), BRZESKA_SLATE)


func _brzeska_west_south() -> void:
	var putty := Color("#ad9987")
	var pale := Color("#c2b39e")
	# No. 13's filled-in mapped polygon contains a wide, open light court.
	_brzeska_grade(242.0, -11.0)
	_brzeska_range([[227.3, -10.82], [257.02, -10.89], [255.92, -23.72], [225.3, -23.72]],
			13.8, 3.2, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "13", 2: "yard"})
	_brzeska_range([[225.24, -23.83], [219.18, -54.65], [226.3, -55.75], [232.05, -23.83]],
			14.6, 2.3, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[255.87, -23.87], [253.47, -53.45], [246.38, -54.7], [248.9, -23.87]],
			14.0, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[219.13, -54.81], [253.45, -53.62], [252.65, -65.79], [217.9, -66.47]],
			14.0, 2.8, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	# No. 11's opposite wings meet the lower range across the far end of the court.
	_brzeska_grade(270.0, -11.0)
	_brzeska_range([[257.13, -10.85], [286.0, -10.99], [286.35, -24.03], [256.12, -23.75]],
			14.0, 3.3, putty, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "11", 2: "yard"})
	_brzeska_range([[256.1, -23.94], [254.01, -50.88], [259.96, -51.43], [262.03, -23.94]],
			15.5, 2.1, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[286.33, -24.16], [286.98, -51.93], [280.77, -51.84], [280.07, -24.15]],
			15.0, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[254.28, -51.58], [280.64, -51.96], [280.81, -63.6], [253.57, -63.6]],
			14.0, 2.7, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# No. 9's compact front court and offset rear ranges.
	_brzeska_grade(296.0, -11.0)
	_brzeska_range([[286.52, -10.82], [306.74, -10.66], [306.98, -23.82], [286.59, -24.08]],
			13.8, 3.1, Color("#a0816e"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "9", 2: "yard"})
	_brzeska_range([[286.57, -24.2], [287.15, -51.89], [293.25, -52.0], [293.1, -24.2]],
			13.4, 2.4, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[306.97, -24.02], [307.5, -51.36], [301.44, -51.56], [301.19, -24.02]],
			13.6, 2.4, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[287.2, -52.16], [307.54, -51.58], [307.88, -59.07], [287.42, -59.6]],
			13.4, 1.9, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_range([[287.51, -64.84], [308.06, -64.34], [308.31, -70.52], [287.62, -71.01]],
			13.0, 1.6, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# No. 7's L and no. 5's deeper court with separate rear crosswing.
	_brzeska_grade(322.0, -11.0)
	_brzeska_range([[307.09, -10.55], [336.14, -10.6], [336.31, -23.8], [307.18, -23.88]],
			15.0, 2.8, Color("#92715d"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "7", 2: "stairs"})
	_brzeska_range([[307.18, -24.02], [307.73, -56.67], [314.81, -56.58], [313.3, -24.12]],
			13.6, 2.3, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard", 1: "party"})
	_brzeska_grade(351.0, -11.0)
	_brzeska_range([[336.64, -10.57], [366.52, -10.6], [366.5, -23.9], [336.5, -23.87]],
			18.0, 3.2, Color("#8f6751"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "5", 2: "yard"})
	_brzeska_range([[336.49, -24.01], [336.32, -53.98], [342.8, -53.9], [342.98, -23.98]],
			17.0, 2.4, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[366.55, -24.08], [367.01, -54.84], [360.24, -55.02], [360.25, -24.08]],
			16.4, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[336.34, -58.24], [367.0, -55.12], [367.29, -71.65], [336.22, -71.25]],
			17.5, 2.3, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# The reconstructed building and the stepped deck behind it are both on Kijowska 3.
	_brzeska_grade(386.0, -12.0)
	_brzeska_range([[366.62, -10.6], [400.96, -10.61], [401.03, -23.97], [366.64, -23.99]],
			14.8, 1.9, pale, BRZESKA_SLATE.darkened(0.1), Color.TRANSPARENT,
			{0: "K3_Brzeska", 1: "K3_Kijowska", 2: "ward"})
	_brzeska_deck([[366.7, -24.18], [393.75, -24.18], [393.82, -30.46], [396.12, -30.76],
		[393.91, -47.22], [390.04, -69.26], [387.76, -77.05], [373.71, -77.47],
		[373.59, -71.80], [367.44, -71.69]], 14.5, Color("#b6ab99"), Color("#908a7b"), -1.4,
			{4: "K3_podium"})
	_brzeska_deck([[370.0, -48.0], [375.1, -47.7], [387.15, -49.4], [384.15, -69.6], [370.2, -69.8]],
			21.0, Color("#aba59a"), BRZESKA_ZINC, 14.48)


func _brzeska_east_north() -> void:
	var old_red := Color("#a26953")
	var ochre := Color("#c99d63")
	# Nos. 20 and 18 each retain their own roof and courtyard profile.
	_brzeska_grade(63.0, 8.0)
	_brzeska_range([[49.66, 6.81], [76.46, 6.7], [78.9, 19.21], [52.45, 19.17]],
			19.2, 3.0, Color("#ada99f"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "20", 2: "yard"})
	_brzeska_range([[52.5, 19.32], [55.9, 34.23], [61.5, 33.1], [58.7, 19.31]],
			17.6, 2.0, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[73.05, 19.34], [74.1, 33.47], [79.62, 32.81], [78.93, 19.34]],
			17.6, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_grade(88.0, 8.0)
	_brzeska_range([[76.61, 6.72], [100.35, 6.74], [101.5, 20.38], [79.3, 20.22]],
			18.5, 3.2, ochre, BRZESKA_ZINC.darkened(0.09), Color.TRANSPARENT,
			{0: "18", 2: "yard"})
	_brzeska_range([[79.43, 20.43], [82.84, 43.72], [89.13, 42.28], [85.77, 20.47]],
			18.2, 2.6, Color("#a58065"), BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[101.52, 20.55], [103.85, 43.42], [97.12, 44.54], [95.9, 20.54]],
			17.6, 2.4, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	_brzeska_range([[82.94, 43.9], [104.02, 43.61], [104.21, 47.24], [84.01, 52.05]],
			17.8, 2.1, BRZESKA_YARD, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	# The broad gable is the one pronounced rise on the restored street crest.
	var gable := _lrect(Rect2(86.6, 6.6, 5.1, 2.65))
	var shoulder := _lrect(Rect2(87.28, 6.62, 3.74, 2.56))
	var crest := _lrect(Rect2(88.28, 6.66, 1.78, 2.41))
	_frustum(gable, _g + 18.4, shoulder, _g + 21.35, ochre)
	_frustum(shoulder, _g + 21.35, crest, _g + 22.35, ochre, BRZESKA_ZINC)
	_lbox(96.4, 16.1, 2.0, 1.1, _g + 19.5, _g + 21.7, BRZESKA_YARD)
	# One-storey pavilion at 16 and the two brick houses beyond the opening.
	_brzeska_grade(105.0, 8.0)
	_brzeska_deck([[100.52, 6.84], [107.12, 6.62], [108.83, 34.93], [103.15, 35.35]],
			4.0, Color("#9c9281"), Color("#565659"), -1.4,
			{0: "16"})
	_brzeska_grade(141.0, 8.0)
	_brzeska_range([[130.1, 6.81], [153.94, 6.35], [153.96, 19.62], [131.05, 20.0]],
			14.2, 2.7, old_red, BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "14A", 2: "yard", 3: "party"})
	_brzeska_range([[131.07, 20.17], [133.18, 45.19], [139.84, 44.65], [137.7, 20.04]],
			12.8, 2.4, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "party", 2: "yard"})
	_brzeska_grade(165.0, 8.0)
	_brzeska_range([[154.08, 6.35], [179.33, 6.42], [179.62, 19.68], [154.07, 19.63]],
			14.4, 2.5, old_red.lightened(0.08), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "14", 2: "yard"})
	_brzeska_range([[179.65, 19.79], [180.12, 33.13], [173.76, 33.26], [173.31, 19.81]],
			13.2, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# The former railway school fronts Brzeska. The later hospital spans the deep yard.
	_brzeska_grade(191.5, 8.0)
	_brzeska_range([[179.48, 6.4], [204.24, 6.11], [204.48, 21.63], [179.75, 21.98]],
			12.5, 3.1, Color("#baa17d"), Color("#a86750"), Color("#685650"),
			{0: "12", 2: "ward"})
	_brzeska_range([[204.34, 6.1], [221.65, 6.08], [222.01, 18.7], [204.53, 21.64]],
			14.8, 2.7, Color("#b2a89a"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "12_wing", 2: "ward"})
	_brzeska_deck([[206.62, 21.82], [216.1, 18.8], [220.94, 139.85], [210.11, 142.96]],
			14.0, Color("#b7afa2"), BRZESKA_SLATE, -1.4,
			{1: "ward"})
	_brzeska_range([[165.89, 46.72], [207.52, 45.61], [208.08, 61.65], [166.34, 62.35]],
			15.7, 2.9, Color("#bcb19f"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "ward", 2: "ward"})
	_brzeska_deck([[167.26, 82.02], [208.28, 80.78], [208.87, 97.31], [179.72, 97.55],
		[179.78, 106.83], [168.14, 107.26]], 15.5, Color("#c4b5a0"), BRZESKA_ZINC, -1.4,
			{0: "ward", 2: "ward"})
	_brzeska_deck([[209.21, 116.2], [218.91, 115.88], [219.58, 133.39], [209.73, 133.74]],
			16.0, Color("#b9b2a5"), BRZESKA_ZINC, 13.98)
	_brzeska_deck([[207.72, 26.6], [215.3, 26.31], [215.52, 32.31], [208.02, 32.51]],
			16.4, Color("#b9b2a5"), BRZESKA_ZINC, 13.97)
	_brzeska_deck([[209.52, 69.0], [217.08, 68.81], [217.14, 76.33], [209.81, 76.72]],
			16.6, Color("#b9b2a5"), BRZESKA_ZINC, 13.97)
	_brzeska_deck([[169.69, 85.08], [177.13, 84.82], [177.55, 103.37], [170.16, 103.83]],
			17.6, Color("#b9b2a5"), BRZESKA_ZINC, 15.47)


func _brzeska_east_south() -> void:
	var pale := Color("#cac6bc")
	var deck := Color("#858784")
	# The surveyed orbit predates these two infills. The finished walls and flat decks
	# use the later street evidence on the modern footprints.
	_brzeska_grade(234.0, 8.0)
	_brzeska_deck([[221.76, 6.1], [243.97, 6.21], [243.79, 44.36], [232.97, 44.24],
		[232.98, 19.18], [222.14, 18.84]], 19.2, pale, deck, -1.4,
			{0: "10", 1: "stairs", 3: "yard"})
	_brzeska_deck([[233.93, 21.26], [242.65, 21.19], [242.54, 40.24], [234.04, 40.21]],
			21.2, pale.darkened(0.09), deck, 19.18)
	_brzeska_grade(274.0, 8.0)
	_brzeska_deck([[268.11, 6.24], [285.39, 6.21], [285.65, 17.34], [277.15, 17.53],
		[277.43, 33.59], [265.49, 33.85], [265.01, 11.94], [268.23, 11.87]], 19.2, pale, deck, -1.4,
			{0: "8", 1: "stairs", 4: "yard"})
	_brzeska_deck([[269.8, 8.03], [283.78, 8.02], [283.87, 15.84], [275.5, 16.0],
		[275.78, 32.07], [267.11, 32.14], [266.87, 13.18], [269.84, 13.13]],
			21.4, pale.lightened(0.08), BRZESKA_ZINC, 19.18)
	_brzeska_deck([[277.18, 5.98], [285.31, 5.97], [285.31, 6.14], [277.18, 6.17]],
			4.4, BRZESKA_BRICK, BRZESKA_ZINC, -1.4,
			{0: "8_mill"})
	# Nos. 6 and 4 have separate low returns around their own courts.
	_brzeska_grade(312.0, 8.0)
	_brzeska_range([[299.42, 6.31], [325.04, 6.39], [325.41, 21.95], [299.77, 21.2]],
			17.8, 2.8, Color("#b4aa9b"), BRZESKA_SLATE, Color.TRANSPARENT,
			{0: "6", 2: "yard"})
	_brzeska_range([[299.79, 21.31], [299.92, 28.14], [306.72, 28.14], [306.68, 21.36]],
			16.5, 1.9, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[319.5, 22.0], [319.24, 29.5], [325.62, 29.25], [325.47, 22.04]],
			16.0, 2.0, BRZESKA_BRICK, BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "yard"})
	_brzeska_grade(338.0, 8.0)
	_brzeska_range([[325.22, 6.43], [351.45, 6.21], [351.57, 20.27], [325.58, 20.3]],
			17.0, 2.8, Color("#bdb4a7"), BRZESKA_ZINC, Color.TRANSPARENT,
			{0: "4", 2: "yard"})
	_brzeska_range([[325.6, 20.44], [325.93, 34.02], [331.53, 33.36], [330.87, 20.42]],
			15.3, 2.3, BRZESKA_BRICK, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "stairs"})
	_brzeska_range([[351.59, 20.42], [351.82, 33.73], [346.66, 33.69], [345.4, 20.42]],
			15.1, 2.2, BRZESKA_YARD, BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "yard"})
	# Brzeska 2's upper link clears the side street; the low collision starts at the corner body.
	_brzeska_grade(384.0, 8.0)
	var corner := Color("#b9b8b0")
	_brzeska_deck([[367.74, 6.62], [394.73, 6.88], [395.03, 25.24], [382.75, 25.18],
		[382.72, 18.64], [367.73, 19.53]], 19.0, corner, Color("#a5a5a0"), -1.4,
			{0: "2_Brzeska", 1: "2_Kijowska", 4: "ward"})
	var link := [[351.66, 10.12], [367.63, 10.06], [367.64, 19.5], [351.67, 19.48]]
	_brzeska_deck(link, 18.4, Color("#68777b"), deck, 8.2, {0: "bridge", 2: "bridge"})
	_soffit(_lpoly(link), _g + 8.2, Color("#6d7576"))
	_brzeska_deck([[381.21, 8.37], [392.41, 8.49], [392.52, 16.07], [381.23, 16.04]],
			21.0, corner, BRZESKA_ZINC, 18.98)
	_brzeska_range([[382.8, 25.35], [383.06, 59.73], [397.12, 59.64], [397.05, 25.4]],
			17.2, 3.1, Color("#c6baaa"), BRZESKA_SLATE, Color.TRANSPARENT,
			{2: "5_Kijowska", 0: "ward"})


# --- Wileńska and Inżynierska (docs/landmarks/specs/{wilenska,inzynierska}_*.md) ------------

enum PragaNorthRoof { FLAT, GABLE, GABLE_TURN, HIP, MANSARD, MANSARD_TURN }

## Plaster, exposed brick and roof tones from the street and 3D views.
const PRAGA_NORTH_CREAM := Color("#c9bfa8")
const PRAGA_NORTH_WHITE := Color("#d9d5c9")
const PRAGA_NORTH_SAND := Color("#b4a08a")
const PRAGA_NORTH_OCHRE := Color("#b89d73")
const PRAGA_NORTH_BRICK := Color("#986c58")
const PRAGA_NORTH_DARK_BRICK := Color("#8b6253")
const PRAGA_NORTH_PUTTY := Color("#a89f91")
const PRAGA_NORTH_CEMENT := Color("#afaea2")
const PRAGA_NORTH_PASTEL := Color("#c5c7a2")
const PRAGA_NORTH_ROSE := Color("#b79480")
const PRAGA_NORTH_SHED := Color("#968479")
const PRAGA_NORTH_ROOF_FELT := Color("#454850")
const PRAGA_NORTH_ROOF_GREY := Color("#5f6369")
const PRAGA_NORTH_ROOF_ZINC := Color("#7f8892")
const PRAGA_NORTH_ROOF_CLAY := Color("#a0513d")
const PRAGA_NORTH_ROOF_GREEN := Color("#487d70")
const PRAGA_NORTH_ROOF_OLIVE := Color("#767966")
const PRAGA_NORTH_ROOF_BLUE := Color("#617e91")
const PRAGA_NORTH_ROOF_RED := Color("#793e43")
const PRAGA_NORTH_ROOF_LIGHT := Color("#a6adad")
const PRAGA_NORTH_ROOF_RUST := Color("#685653")

const WILENSKA_STREET_ORIGIN := Vector2(700.0, -2385.0)
const WILENSKA_STREET_AXIS := Vector2(0.814, -0.581)
const INZYNIERSKA_STREET_ORIGIN := Vector2(903.0, -2519.0)
const INZYNIERSKA_STREET_AXIS := Vector2(-0.697, -0.717)

## Anchors identify the exact OSM parcels on the north-east map. Each range gives
## its parcel index, eave, rise, roof shape, wall and roof colours, and its plan in
## street metres. The separate bars leave the real courtyard voids in the old blocks.
const PRAGA_NORTH_FRONTAGES := {
	"wilenska_north_targowa": {
		"anchors": [
			Vector2(709.65, -2414.52), Vector2(729.10, -2426.59), Vector2(744.22, -2447.59), Vector2(764.75, -2468.19)
		],
		"ranges": [
			# Targowa 76 corner
			[0, 19.7, 3.3, PragaNorthRoof.MANSARD_TURN, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_ZINC,
				[31.52, -24.04, 31.15, -34.78, 34.12, -34.63, 34.25, -40.61, 18.64, -41.35, 17.80, -24.04]],
			# Targowa corner, Wileńska return
			[0, 19.7, 3.3, PragaNorthRoof.MANSARD, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_ZINC,
				[17.39, -13.31, 19.54, -11.04, 37.40, -10.66, 37.41, -17.04, 40.00, -17.04, 40.15, -23.74, 34.62, -23.96,
				 34.33, -22.54, 32.53, -22.46, 31.91, -21.77, 31.18, -22.55, 31.51, -23.96, 17.80, -23.96]],
			# Wileńska 3 street house
			[1, 11.6, 1.6, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[58.06, -23.76, 40.22, -23.74, 40.06, -16.97, 37.49, -16.97, 37.75, -10.71, 57.44, -10.49]],
			# Wileńska 3 rear wing
			[1, 18.0, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[58.69, -39.39, 51.84, -40.02, 51.64, -25.85, 53.76, -25.20, 53.77, -23.84, 58.06, -23.84]],
			# Wileńska 5 frontage
			[2, 18.4, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[58.12, -23.36, 57.69, -10.24, 86.37, -10.24, 86.47, -23.36]],
			# Wileńska 5 west yard wing
			[2, 17.2, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[59.29, -54.87, 58.12, -23.43, 66.77, -23.43, 66.77, -54.87]],
			# Wileńska 5 east yard wing
			[2, 15.0, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[86.82, -54.87, 79.53, -54.87, 79.53, -23.43, 86.47, -23.43]],
			# Wileńska 5 rear crosswing
			[2, 11.5, 1.6, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[86.91, -62.74, 83.50, -62.96, 83.55, -64.40, 59.65, -65.41, 59.29, -54.93, 86.82, -54.93]],
			# Wileńska 7 frontage
			[3, 19.0, 2.5, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[86.54, -23.96, 86.44, -10.24, 115.30, -9.98, 115.41, -23.96]],
			# Wileńska 7 west yard wing
			[3, 17.0, 2.7, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[86.54, -24.04, 94.47, -24.04, 94.47, -49.17, 86.83, -49.17]],
			# Wileńska 7 east yard wing
			[3, 17.8, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[115.61, -49.17, 107.94, -49.17, 107.94, -24.04, 115.41, -24.04]],
			# Wileńska 7 rear range
			[3, 17.2, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[115.73, -63.18, 110.17, -63.38, 110.53, -56.55, 112.09, -55.80, 112.13, -54.24, 109.14, -54.62, 107.61,
				 -56.08, 95.05, -57.20, 93.86, -55.70, 92.31, -56.93, 93.75, -58.76, 94.00, -64.06, 87.00, -64.31, 86.83,
				 -49.23, 115.61, -49.23]],
		],
	},
	"wilenska_north_inzynierska": {
		"anchors": [
			Vector2(778.74, -2498.45), Vector2(807.30, -2508.25), Vector2(845.72, -2508.53), Vector2(818.87, -2522.56),
			Vector2(836.28, -2535.74), Vector2(819.81, -2539.81)
		],
		"ranges": [
			# Wileńska 9 frontage
			[0, 16.3, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[115.37, -9.98, 143.90, -9.59, 144.07, -24.07, 115.48, -24.07]],
			# Wileńska 9 west yard wing
			[0, 15.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[115.49, -24.14, 123.47, -24.14, 123.47, -51.87, 115.71, -51.87]],
			# Wileńska 9 east yard wing
			[0, 16.0, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[144.41, -51.87, 137.34, -51.87, 137.34, -24.14, 144.07, -24.14]],
			# Wileńska 9 rear crosswing
			[0, 14.9, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[144.41, -51.93, 144.50, -62.17, 115.80, -63.17, 115.71, -51.93]],
			# Wileńska 11 frontage
			[1, 18.4, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[143.97, -9.59, 173.00, -9.22, 173.24, -24.16, 144.15, -24.16]],
			# Wileńska 11 west yard wing
			[1, 16.7, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[144.15, -24.23, 152.66, -24.23, 152.66, -44.37, 144.39, -44.37]],
			# Wileńska 11 east yard wing
			[1, 17.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[173.64, -44.37, 166.63, -44.37, 166.63, -24.23, 173.24, -24.23]],
			# Wileńska 11 rear crosswing
			[1, 15.3, 2.2, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[173.81, -52.80, 144.49, -52.77, 144.39, -44.43, 173.64, -44.43]],
			# Wileńska 13 street house
			[2, 17.8, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_FELT,
				[202.05, -22.32, 193.08, -22.47, 192.56, -23.46, 189.57, -23.52, 188.85, -22.69, 173.28, -22.88, 173.07,
				 -9.22, 201.95, -8.82]],
			# Wileńska 13 west court wing
			[3, 17.9, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[178.85, -52.64, 173.88, -52.80, 173.28, -22.95, 176.46, -22.85, 176.44, -25.07, 178.27, -25.01, 179.05,
				 -25.77, 179.05, -40.76, 179.79, -41.10, 179.92, -44.52, 179.19, -45.04]],
			# Wileńska 13 east court wing
			[4, 18.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[202.35, -52.34, 195.01, -52.46, 195.21, -25.59, 196.37, -24.52, 198.19, -24.46, 198.18, -22.38, 202.05,
				 -22.39]],
			# Wileńska 13 rear crosswing
			[5, 9.8, 1.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[202.50, -59.96, 174.08, -61.01, 173.88, -52.87, 178.85, -52.71, 179.05, -55.40, 181.91, -55.36, 182.43,
				 -52.29, 191.41, -52.23, 191.91, -54.82, 198.88, -54.68, 198.89, -52.46, 202.35, -52.41]],
		],
	},
	"wilenska_north_zaokopowa": {
		"anchors": [
			Vector2(906.20, -2550.63), Vector2(938.11, -2572.41), Vector2(961.29, -2589.31), Vector2(935.83, -2603.67)
		],
		"cuts": [Vector2(936.05, -2596.45)],
		"ranges": [
			# Wileńska 19 frontage
			[0, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[287.56, -18.95, 284.90, -19.10, 284.26, -20.78, 268.71, -20.19, 268.94, -20.96, 255.93, -20.96, 257.87,
				 -10.11, 259.95, -8.25, 290.50, -7.91, 291.61, -20.96, 287.68, -20.96]],
			# Wileńska 19 Inżynierska return
			[0, 16.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[268.98, -21.17, 268.34, -22.46, 268.99, -23.36, 267.54, -31.60, 254.44, -29.34, 255.92, -21.04]],
			# Wileńska 19 east court wing
			[0, 15.5, 1.7, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[291.62, -21.04, 292.52, -31.34, 285.99, -31.38, 285.23, -23.14, 287.76, -22.56, 287.68, -21.04]],
			# Wileńska 21 frontage
			[1, 19.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_LIGHT,
				[291.63, -20.35, 290.57, -7.91, 319.22, -7.69, 320.59, -22.12, 316.97, -22.29, 316.73, -19.02, 313.42, -19.13,
				 313.50, -20.79, 309.64, -21.00, 309.16, -20.49, 303.95, -20.48, 303.78, -21.10, 300.01, -21.25, 299.87,
				 -20.37]],
			# Wileńska 23 frontage
			[2, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[339.26, -21.16, 320.57, -20.96, 319.29, -7.69, 335.43, -7.31, 337.38, -9.20]],
			# Street gable at Wileńska 23, next to the corner.
			[2, 17.9, 1.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[332.9, -7.2, 335.1, -7.2, 335.1, -10.35, 332.9, -10.35], 15.9],
			# Wileńska 23 Zaokopowa wing
			[2, 16.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[339.27, -21.23, 342.36, -41.96, 322.80, -44.05, 322.15, -37.34, 331.08, -36.25, 328.71, -21.23]],
			# Wileńska 21–23 rear volume
			[3, 15.0, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[308.08, -45.46, 307.49, -38.84, 317.67, -37.96, 317.47, -36.07, 315.46, -35.66, 314.26, -23.19, 320.60,
				 -22.19, 322.73, -44.06]],
		],
	},
	"wilenska_north_konopacka": {
		"anchors": [
			Vector2(986.57, -2606.68), Vector2(1010.02, -2632.58), Vector2(1037.31, -2641.70), Vector2(1068.58,
			-2663.82), Vector2(1064.92, -2689.71)
		],
		"cuts": [Vector2(986.45, -2620.52), Vector2(987.42, -2617.71)],
		"ranges": [
			# Wileńska 25 corner
			[0, 16.1, 2.1, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[354.22, -9.27, 355.99, -7.16, 379.26, -6.61, 380.90, -19.00, 355.91, -19.46]],
			# Wileńska 25 Zaokopowa wing
			[0, 16.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[366.68, -20.99, 368.19, -21.38, 368.96, -23.94, 368.96, -39.58, 359.85, -40.70, 355.92, -19.54, 366.41,
				 -19.54]],
			# Wileńska 25 court returns
			[0, 14.9, 1.5, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[369.22, -24.49, 371.25, -36.53, 372.72, -36.25, 372.89, -32.70, 382.18, -31.19, 382.89, -37.98, 369.04,
				 -39.57]],
			# Wileńska 27 frontage
			[1, 19.6, 2.7, PragaNorthRoof.GABLE, PRAGA_NORTH_ROSE, PRAGA_NORTH_ROOF_RUST,
				[381.04, -19.66, 380.19, -6.61, 411.27, -6.36, 412.55, -19.66]],
			# The brick gables rise at both ends of the frontage of no. 27.
			[1, 20.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_RUST,
				[380.9, -6.43, 385.0, -6.43, 385.0, -11.2, 380.9, -11.2], 19.4],
			[1, 20.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_RUST,
				[406.7, -6.23, 410.8, -6.23, 410.8, -11.0, 406.7, -11.0], 19.4],
			# Wileńska 27 west wing
			[1, 18.6, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[382.00, -29.07, 381.05, -19.73, 388.56, -19.73, 388.56, -29.07]],
			# Wileńska 27 east wing
			[1, 18.9, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_LIGHT,
				[413.45, -29.07, 404.94, -29.07, 404.94, -19.73, 412.55, -19.73]],
			# Wileńska 27 rear crosswing
			[1, 18.3, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_LIGHT,
				[413.93, -34.13, 382.96, -37.97, 382.01, -29.14, 413.45, -29.14]],
			# Wileńska 29 frontage
			[2, 17.5, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[444.39, -19.46, 412.60, -19.46, 411.34, -6.36, 442.79, -6.11]],
			# Wileńska 29 court wings
			[2, 16.1, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[416.16, -19.54, 416.29, -21.83, 418.41, -21.68, 419.82, -22.97, 420.79, -33.41, 414.00, -34.12, 412.60,
				 -19.54]],
			# Wileńska 29 court wings
			[2, 16.1, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[440.18, -19.54, 444.40, -19.54, 445.69, -30.26, 438.94, -31.19, 437.90, -22.89, 438.60, -22.03, 440.08,
				 -21.84]],
			# Wileńska 31 frontage
			[3, 20.1, 3.1, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_RUST,
				[442.86, -6.11, 476.49, -5.78, 478.00, -6.88, 479.08, -19.16, 468.30, -19.16, 468.26, -17.88, 466.57, -17.82,
				 465.89, -19.16, 453.30, -19.16, 450.66, -18.53, 450.06, -16.49, 448.53, -16.68, 448.92, -19.16, 444.43,
				 -19.16]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[479.71, -25.76, 467.37, -27.48, 466.86, -20.78, 468.33, -20.10, 468.30, -19.23, 479.08, -19.23]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[444.44, -19.24, 450.09, -19.94, 451.06, -22.66, 451.77, -29.48, 445.76, -30.25]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[464.61, -19.27, 463.23, -19.34, 462.84, -19.99, 454.14, -19.24]],
			# Konopacka return off Wileńska 31
			[4, 20.7, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[484.12, -71.87, 471.15, -73.56, 466.58, -27.63, 479.75, -26.05]],
		],
	},
	"wilenska_north_srodkowa": {
		"anchors": [
			Vector2(1103.97, -2706.71), Vector2(1128.80, -2718.19), Vector2(1164.63, -2748.15), Vector2(1124.83,
			-2757.39), Vector2(1141.24, -2758.56)
		],
		"ranges": [
			# Wileńska 33 corner
			[0, 18.6, 5.2, PragaNorthRoof.MANSARD, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_GREEN,
				[507.04, -19.26, 529.98, -17.59, 530.91, -31.23, 522.57, -31.96, 507.90, -31.96]],
			# Wileńska 33 Konopacka return
			[0, 18.6, 4.4, PragaNorthRoof.MANSARD_TURN, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_GREEN,
				[523.44, -45.89, 508.89, -46.74, 507.90, -32.03, 522.54, -32.03]],
			# Wileńska 35 infill
			[1, 22.1, 3.4, PragaNorthRoof.MANSARD, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_RED,
				[549.46, -27.94, 530.80, -28.90, 529.96, -16.42, 548.95, -15.60]],
			# Wileńska 37/39 frontage
			[2, 23.0, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_FELT,
				[553.34, -27.42, 549.53, -27.94, 549.23, -21.22, 594.80, -19.24, 594.96, -20.82, 596.88, -22.65, 597.19,
				 -31.47, 553.56, -33.41]],
			# Wileńska 37/39 rear wing
			[3, 22.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_FELT,
				[553.64, -33.43, 568.23, -32.80, 568.89, -43.80, 567.59, -43.87, 567.70, -51.85, 569.06, -51.86, 569.54,
				 -66.93, 556.03, -67.52, 555.75, -59.37, 554.42, -59.58, 554.18, -52.95, 555.62, -52.90, 555.30, -41.02,
				 553.82, -40.85]],
			# Wileńska 37/39 court deck
			[4, 3.4, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CEMENT, PRAGA_NORTH_ROOF_GREY,
				[569.30, -59.77, 569.13, -51.79, 567.77, -51.78, 567.66, -43.94, 568.96, -43.87, 568.30, -32.79, 583.47,
				 -32.12, 584.67, -59.20]],
		],
	},
	"wilenska_south_west": {
		"anchors": [
			Vector2(898.66, -2480.90), Vector2(963.20, -2502.85), Vector2(1005.35, -2510.84)
		],
		"ranges": [
			# Wileńska 2 railway-side house
			[0, 15.1, 3.5, PragaNorthRoof.HIP, PRAGA_NORTH_OCHRE, PRAGA_NORTH_ROOF_OLIVE,
				[207.95, 22.88, 207.90, 27.19, 210.78, 27.28, 210.72, 41.19, 207.78, 41.18, 207.81, 45.55, 224.06, 45.41,
				 224.11, 23.03]],
			# Wileńska 6 short-end flat block
			[1, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[276.78, 80.78, 288.69, 80.85, 288.58, 29.61, 276.61, 29.62]],
			# Wileńska 6A parallel flat block
			[2, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[315.71, 80.80, 327.57, 80.96, 327.40, 29.80, 315.87, 29.87]],
		],
	},
	"wilenska_south_east": {
		"anchors": [
			Vector2(1055.14, -2587.20), Vector2(1101.15, -2579.47), Vector2(1127.59, -2597.58), Vector2(1189.10,
			-2678.65), Vector2(1166.64, -2673.61), Vector2(1072.70, -2563.85)
		],
		"ranges": [
			# Wileńska 10/10A slab
			[0, 16.8, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[413.79, 60.68, 413.99, 30.17, 401.27, 30.02, 401.21, 36.48, 397.96, 36.38, 397.89, 46.57, 400.97, 46.56,
				 400.94, 60.54]],
			# Wileńska 10/10A, southern end of the same slab
			[5, 16.4, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[400.94, 81.19, 413.44, 81.31, 413.48, 72.16, 413.57, 60.71, 401.08, 60.59, 401.05, 66.44]],
			# Wileńska 12 west slab
			[1, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[445.80, 30.88, 433.72, 30.69, 433.43, 81.28, 445.51, 81.47]],
			# Wileńska 12 east slab
			[2, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[465.47, 81.66, 477.47, 81.80, 477.75, 31.21, 465.76, 31.07]],
			# Wileńska 14 main range
			[3, 21.5, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[518.87, 25.96, 580.05, 25.96, 580.18, 12.67, 574.30, 12.65, 574.40, 7.68, 546.46, 7.34, 546.47, 12.14,
				 518.98, 11.93]],
			# Wileńska 14 east wing
			[3, 19.0, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[561.05, 26.04, 561.04, 56.70, 579.63, 56.92, 580.05, 26.04]],
			# Wileńska 14 west wing
			[3, 20.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[518.87, 26.04, 518.90, 36.25, 535.69, 36.37, 535.47, 26.04]],
			# Wileńska 14 planted rear terrace
			[3, 6.3, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CEMENT, PRAGA_NORTH_ROOF_OLIVE,
				[557.35, 35.63, 557.65, 56.66, 560.97, 56.70, 560.97, 35.60]],
			# Wileńska 14 lower podium
			[4, 3.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_ROSE, PRAGA_NORTH_ROOF_GREY,
				[518.83, 36.32, 518.79, 22.78, 513.64, 22.86, 513.57, 35.30, 518.84, 40.77, 539.17, 40.89, 539.14, 51.51,
				 518.82, 50.89, 518.73, 56.28, 557.58, 56.66, 557.28, 35.56, 561.36, 35.53, 560.97, 25.98, 535.54, 26.09,
				 535.76, 36.44]],
		],
	},
	"inzynierska_west_wilenska": {
		"anchors": [
			Vector2(868.91, -2525.42), Vector2(830.90, -2565.15), Vector2(811.14, -2586.38), Vector2(790.73, -2598.84)
		],
		"ranges": [
			# Inżynierska 1 long front
			[0, 19.0, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[21.40, -25.16, 19.56, -14.50, 21.84, -12.01, 70.45, -12.28, 73.25, -25.16, 44.92, -25.16, 43.17, -23.84,
				 35.64, -24.02, 34.56, -25.16]],
			# Inżynierska 1 Wileńska return
			[0, 18.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[34.44, -25.23, 33.61, -25.70, 33.88, -27.31, 35.57, -27.76, 37.00, -35.78, 23.68, -37.92, 21.42, -25.23]],
			# Inżynierska 1 inside wing
			[0, 17.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[73.26, -25.23, 74.15, -29.66, 65.57, -31.08, 64.85, -27.06, 62.16, -25.60, 47.71, -25.23]],
			# Inżynierska 3 tall house
			[1, 22.5, 4.0, PragaNorthRoof.HIP, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[93.71, -12.68, 96.46, -26.93, 87.56, -26.80, 87.61, -28.15, 85.70, -28.12, 85.72, -26.85, 73.62, -26.75,
				 70.94, -12.56]],
			# The two raised brick gables break the street slope at Inżynierska 3.
			[1, 24.25, 3.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[72.15, -12.35, 75.75, -12.35, 75.75, -17.3, 72.15, -17.3], 22.1],
			[1, 24.25, 3.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[88.2, -12.43, 91.8, -12.43, 91.8, -17.4, 88.2, -17.4], 22.1],
			# Inżynierska 5 brick front
			[2, 17.9, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[120.37, -12.70, 123.35, -25.33, 96.20, -25.44, 93.78, -12.68]],
			# Inżynierska 7 street range
			[3, 17.8, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[123.43, -25.33, 120.44, -12.70, 146.10, -12.92, 147.61, -25.66]],
			# Inżynierska 7 south yard wing
			[3, 16.8, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[129.10, -49.97, 123.52, -25.73, 134.77, -25.73, 134.77, -49.97]],
			# Inżynierska 7 north yard wing
			[3, 17.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[150.48, -49.97, 142.23, -49.97, 142.23, -25.73, 147.62, -25.73]],
			# Inżynierska 7 rear closing range
			[3, 16.8, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[150.52, -50.32, 151.78, -61.05, 151.37, -61.58, 130.82, -57.47, 129.12, -50.04]],
		],
	},
	"inzynierska_west_listopada": {
		"anchors": [
			Vector2(772.79, -2614.73), Vector2(763.27, -2635.18), Vector2(749.23, -2648.64)
		],
		"cuts": [Vector2(757.06, -2626.64), Vector2(761.35, -2627.82)],
		"ranges": [
			# Inżynierska 9 street house
			[0, 18.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[146.17, -12.92, 170.42, -13.12, 170.89, -25.57, 147.67, -25.57]],
			# Inżynierska 9 southeast arm
			[0, 16.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[147.67, -25.64, 154.97, -25.64, 154.97, -44.77, 149.94, -44.77]],
			# Inżynierska 9 northwest arm
			[0, 17.2, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[171.60, -44.54, 164.03, -44.76, 164.03, -25.64, 170.89, -25.64]],
			# Inżynierska 9 rear crosswing
			[0, 15.5, 2.1, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[171.61, -44.83, 171.70, -52.96, 166.74, -53.10, 166.64, -50.32, 168.09, -48.91, 167.29, -47.94, 161.32,
				 -49.55, 160.70, -48.91, 150.58, -50.25, 149.94, -44.83]],
			# Inżynierska 11 southeast range
			[1, 18.3, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[170.49, -13.12, 188.81, -13.24, 188.78, -24.77, 178.44, -24.96, 176.06, -24.44, 176.03, -24.96, 170.94,
				 -24.96]],
			# Inżynierska 11 southeast wing
			[1, 16.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[175.87, -27.62, 177.07, -27.99, 177.17, -31.39, 178.01, -31.41, 178.31, -40.55, 177.24, -41.03, 177.40,
				 -44.76, 171.67, -44.54, 170.94, -25.04, 176.03, -25.04]],
			# Inżynierska 11 corner range
			[2, 18.6, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[195.44, -24.37, 188.85, -24.77, 188.88, -13.24, 205.81, -13.34, 207.26, -13.99, 207.58, -15.60, 205.83,
				 -24.96, 195.41, -24.96]],
			# Inżynierska 11 Listopada return
			[2, 18.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[202.07, -46.17, 190.98, -45.03, 193.13, -32.09, 195.40, -25.04, 205.82, -25.04]],
		],
	},
	"inzynierska_east_wilenska": {
		"anchors": [
			Vector2(889.96, -2570.30), Vector2(912.03, -2604.96), Vector2(864.82, -2585.94), Vector2(897.34, -2633.59)
		],
		"ranges": [
			# Near Inżynierska, short low office
			[0, 9.3, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[58.39, 16.39, 36.13, 16.99, 36.39, 30.32, 35.25, 35.47, 53.61, 35.47]],
			# Lower office rear workshop
			[0, 7.7, 1.8, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SHED, PRAGA_NORTH_ROOF_GREY,
				[35.23, 35.53, 32.36, 54.96, 47.76, 58.83, 53.59, 35.53]],
			# Inżynierska depot entrance hall
			[1, 6.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[61.90, 78.14, 73.86, 30.31, 68.75, 28.82, 69.15, 27.25, 58.45, 16.43, 43.86, 72.83]],
			# Depot yard entrance lodge
			[2, 3.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_FELT,
				[76.76, 23.83, 78.96, 15.89, 63.96, 16.31, 63.51, 16.78, 71.75, 21.87]],
			# Inżynierska depot north shed
			[3, 5.2, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_BLUE,
				[91.28, 28.04, 87.13, 41.95, 88.33, 42.29, 87.44, 45.41, 86.23, 45.07, 83.75, 53.17, 84.95, 53.36, 84.06,
				 56.63, 82.85, 56.29, 81.90, 59.97, 99.86, 59.97, 108.18, 31.87, 94.80, 28.04]],
			# Inżynierska depot far shop
			[3, 6.9, 2.2, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[80.79, 64.25, 81.72, 64.59, 80.82, 67.71, 79.54, 67.30, 75.11, 82.15, 84.41, 85.06, 84.07, 86.27, 87.47,
				 87.34, 89.21, 90.71, 90.51, 91.17, 99.84, 60.03, 81.88, 60.03]],
		],
	},
	"inzynierska_east_listopada": {
		"anchors": [
			Vector2(847.31, -2608.64), Vector2(832.34, -2622.82), Vector2(809.65, -2645.17), Vector2(791.39, -2662.76)
		],
		"cuts": [Vector2(804.01, -2669.82)],
		"ranges": [
			# Inżynierska 6 stepped corner
			[0, 13.4, 3.3, PragaNorthRoof.HIP, PRAGA_NORTH_OCHRE, PRAGA_NORTH_ROOF_CLAY,
				[108.20, 31.80, 113.17, 14.98, 79.03, 15.89, 76.83, 23.85, 87.99, 27.35, 88.46, 26.14]],
			# Inżynierska 8 low infill
			[1, 6.5, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[133.84, 13.98, 113.25, 14.98, 109.22, 28.83, 121.97, 28.44, 125.07, 28.96, 125.56, 28.45, 132.08, 29.91,
				 136.19, 16.81, 136.25, 15.91]],
			# Inżynierska 10 frontage
			[2, 18.0, 2.6, PragaNorthRoof.HIP, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[146.52, 25.76, 171.76, 25.54, 175.44, 12.76, 152.03, 13.65, 149.81, 14.81]],
			# Inżynierska 10 back wing
			[2, 17.0, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[143.54, 35.71, 155.54, 39.06, 156.01, 36.99, 156.93, 37.34, 160.10, 26.78, 161.28, 25.84, 146.50, 25.84]],
			# Inżynierska 10 corner return
			[3, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[186.14, 26.96, 189.57, 15.70, 188.83, 13.34, 187.36, 12.73, 175.52, 12.76, 171.82, 25.55, 176.70, 26.96]],
			# 11 Listopada return wing
			[3, 16.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[176.92, 27.04, 179.28, 27.78, 176.08, 37.72, 169.48, 36.04, 165.29, 48.63, 169.41, 49.98, 167.45, 55.88,
				 176.47, 58.56, 186.12, 27.04]],
		],
	},
}



enum PragaNorthFace { BRICK, THIN, DRESSED, SLAB, INFILL, HALL }
enum PragaNorthHeads { NONE, LOWER, ARCH_TOP, ARCH_LOW, RIGHT_ARCH }

const PRAGA_NORTH_OLD_GLASS := Color("#4e555a")
const PRAGA_NORTH_STAIR_GLASS := Color("#7e7261")
const PRAGA_NORTH_ENTRY_GLASS := Color("#917052")
const PRAGA_NORTH_SHOP_GLASS := Color("#815746")
const PRAGA_NORTH_LETTERS := Color("#f5c796")

## Street rows give the signed range/edge, bay rhythm, upper floors and the
## photographed features. The yard rows give edge, columns, floors and stair
## position as a fraction of the wall. Chimneys use street survey coordinates.
const PRAGA_NORTH_DETAILS := {
	"wilenska_north_targowa": {
		"accent": Color("#514039"), "frame": Color("#e9e1d4"),
		"streets": [
			# Targowa 76, Targowa
			[Vector2i(0, 4), [1, 1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [1, 3]}],
			[Vector2i(1, 12), [1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [2], "shops": [Vector2(0.3, 1.12)]}],
			# Targowa 76, Wileńska
			[Vector2i(1, 1), [1.2, 1, 1, 1, 1, 1.1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [1, 4], "entry": 0.51, "shops": [Vector2(0.2, 1.28), Vector2(0.81, 1.27)]}],
			# 3, Wileńska
			[Vector2i(2, 4), [1, 1, 1, 0.8, 1, 1, 1], 2, PragaNorthFace.BRICK,
				{"base": 3.25, "entry": 0.51, "word": "SKLEP", "shops": [Vector2(0.2, 1.3), Vector2(0.78, 1.44)]}],
			# 5, Wileńska
			[Vector2i(4, 1), [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [2, 6], "gate": 0.53, "shops": [Vector2(0.16, 1.3), Vector2(0.82, 1.32)]}],
			# 7, Wileńska
			[Vector2i(8, 1), [1, 1, 1.12, 1, 1, 1, 1.12, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [1, 7], "gate": 0.51, "shops": [Vector2(0.24, 1.28), Vector2(0.83, 1.5)]}],
		],
		"yards": [
			[Vector2i(3, 1), 3, 4, 0], [Vector2i(4, 3), 5, 4, 0.48], [Vector2i(5, 2), 5, 4, 0],
			[Vector2i(6, 1), 5, 4, 0], [Vector2i(7, 4), 5, 2, 0], [Vector2i(8, 3), 5, 4, 0.53],
			[Vector2i(9, 1), 5, 4, 0], [Vector2i(10, 1), 5, 4, 0], [Vector2i(11, 13), 6, 4, 0],
		],
		"stacks": [Vector3(2, 47, -17), Vector3(4, 66, -17), Vector3(8, 106, -17)],
	},
	"wilenska_north_inzynierska": {
		"accent": Color("#56443d"), "frame": Color("#e7ded0"),
		"streets": [
			# 9, Wileńska
			[Vector2i(0, 0), [1, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.72, "bal": [2, 7], "gate": 0.46, "shops": [Vector2(0.16, 1.32), Vector2(0.82, 1.25)]}],
			# 11, Wileńska
			[Vector2i(4, 0), [1, 1, 1.3, 1, 1, 1.3, 1, 1.3, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [4], "gate": 0.5, "word": "CHLEB", "shops": [Vector2(0.18, 1.21), Vector2(0.8, 1.25)], "heads": PragaNorthHeads.RIGHT_ARCH}],
			# 13, Wileńska
			[Vector2i(8, 6), [1, 1, 1, 1.15, 1, 1, 1.15, 1, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.95, "bal": [1, 4, 7], "gate": 0.51, "shops": [Vector2(0.16, 1.55), Vector2(0.79, 1.45)], "heads": PragaNorthHeads.ARCH_TOP}],
		],
		"yards": [
			[Vector2i(0, 2), 5, 4, 0.46], [Vector2i(1, 1), 5, 4, 0], [Vector2i(2, 1), 5, 4, 0],
			[Vector2i(3, 3), 6, 4, 0], [Vector2i(4, 2), 5, 4, 0.51], [Vector2i(5, 1), 4, 4, 0],
			[Vector2i(6, 1), 4, 4, 0], [Vector2i(7, 2), 5, 3, 0], [Vector2i(8, 4), 3, 3, 0.48],
			[Vector2i(9, 6), 3, 4, 0], [Vector2i(10, 1), 5, 4, 0], [Vector2i(11, 6), 2, 2, 0],
		],
		"stacks": [Vector3(0, 138, -17), Vector3(4, 158, -17), Vector3(8, 182, -15)],
	},
	"wilenska_north_zaokopowa": {
		"accent": Color("#6b5750"), "frame": Color("#eeebe1"),
		"streets": [
			# 19, Wileńska
			[Vector2i(0, 7), [1, 1, 1, 1.1, 1, 1, 1, 1.2, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.55, "bal": [2, 6], "entry": 0.47, "shops": [Vector2(0.17, 1.38), Vector2(0.78, 1.4)]}],
			# 19, Inżynierska
			[Vector2i(0, 5), [1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.55, "bal": [1]}],
			[Vector2i(1, 4), [-0.8, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.3}],
			# 21, Wileńska
			[Vector2i(3, 1), [1, 1, 1.2, 1, 1.15, 1, 1.2, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [3, 6], "gate": 0.52, "word": "CHLEB", "shops": [Vector2(0.15, 1.19), Vector2(0.84, 1.46)]}],
			# 23, Wileńska
			[Vector2i(4, 2), [1, 1, 1.15, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [3], "entry": 0.49, "shops": [Vector2(0.18, 1.2), Vector2(0.79, 1.15)]}],
			# 23, Zaokopowa
			[Vector2i(4, 4), [1, 1, 1.1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [0]}],
			[Vector2i(6, 0), [1, -0.7, 1, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [2], "gate": 0.57, "shops": [Vector2(0.19, 1.3)]}],
		],
		"yards": [
			[Vector2i(0, 2), 3, 3, 0.56], [Vector2i(1, 2), 2, 3, 0], [Vector2i(2, 2), 2, 3, 0],
			[Vector2i(3, 13), 2, 4, 0.47], [Vector2i(6, 4), 3, 3, 0], [Vector2i(7, 6), 4, 3, 0],
		],
		"stacks": [Vector3(0, 276, -14), Vector3(4, 326, -14), Vector3(6, 334, -28)],
	},
	"wilenska_north_konopacka": {
		"accent": Color("#5a4b47"), "frame": Color("#ede4d7"),
		"streets": [
			# 25, Wileńska
			[Vector2i(0, 1), [1, 1, 1, 1.2, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [1, 5], "word": "KAWA", "shops": [Vector2(0.23, 1.57), Vector2(0.77, 1.43)]}],
			# 25, Zaokopowa
			[Vector2i(0, 4), [1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [1]}],
			[Vector2i(1, 4), [1, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [4], "gate": 0.57, "shops": [Vector2(0.22, 1.34)]}],
			# 27, Wileńska
			[Vector2i(3, 1), [1, 1, 1.15, 1, 1, 1, 1, 1.15, 1, 1], 5, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [3, 6], "gate": 0.5, "shops": [Vector2(0.15, 1.62), Vector2(0.83, 1.6)], "heads": PragaNorthHeads.LOWER}],
			# 29, Wileńska
			[Vector2i(9, 2), [1, 1, 1.15, 1, 1, 1.15, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.78, "bal": [2, 6], "gate": 0.56, "shops": [Vector2(0.19, 1.32), Vector2(0.82, 1.22)]}],
			# 31, Wileńska
			[Vector2i(12, 0), [1, 1, 1.15, 1, 1, 1, 1.15, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.75, "bal": [2, 6], "gate": 0.52, "shops": [Vector2(0.17, 1.45), Vector2(0.81, 1.47)]}],
			# 31, Konopacka
			[Vector2i(12, 2), [1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.75, "bal": [1]}],
			[Vector2i(13, 5), [-1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.65}],
			[Vector2i(16, 3), [1, 1, 1, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.72, "bal": [1, 4]}],
		],
		"yards": [
			[Vector2i(0, 3), 5, 4, 0.5], [Vector2i(1, 2), 3, 4, 0], [Vector2i(2, 6), 3, 3, 0],
			[Vector2i(3, 3), 5, 4, 0.51], [Vector2i(6, 2), 2, 4, 0], [Vector2i(7, 1), 2, 4, 0],
			[Vector2i(8, 2), 6, 4, 0], [Vector2i(9, 0), 6, 4, 0], [Vector2i(10, 3), 2, 4, 0],
			[Vector2i(11, 3), 2, 4, 0], [Vector2i(12, 7), 3, 4, 0], [Vector2i(16, 1), 7, 4, 0],
		],
		"stacks": [Vector3(0, 365, -13), Vector3(3, 397, -13), Vector3(9, 429, -13), Vector3(12, 461, -13)],
	},
	"wilenska_north_srodkowa": {
		"accent": Color("#64483f"), "frame": Color("#ebe9dd"),
		"streets": [
			# 33, Konopacka
			[Vector2i(0, 4), [1, 1, 1.5], 4, PragaNorthFace.INFILL,
				{"base": 4.1, "entry": 0.65, "shops": [Vector2(0.22, 1.29)]}],
			[Vector2i(1, 1), [1, 1, 0.8], 4, PragaNorthFace.INFILL,
				{"base": 4.1, "shops": [Vector2(0.35, 1.41)]}],
			# 33, Wileńska
			[Vector2i(0, 0), [1, 1, 1, 1.4, 1, 1, 1, 1, 0.85], 4, PragaNorthFace.INFILL,
				{"base": 4.15, "word": "SKLEP", "shops": [Vector2(0.2, 1.7), Vector2(0.77, 1.6)]}],
			# 35, Wileńska
			[Vector2i(2, 2), [1, 1.5, 1, 1.4, 1, -0.85, 1.4], 5, PragaNorthFace.INFILL,
				{"base": 3.85, "bal": [1, 3, 5], "entry": 0.57, "shops": [Vector2(0.22, 1.31)]}],
			# 37/39, Wileńska
			[Vector2i(3, 2), [1, 1.25, 1, 1.25, 1, 1.25, 1, -0.9, 1, 1.25, 1, 1.25], 5, PragaNorthFace.INFILL,
				{"base": 3.95, "bal": [1, 3, 5, 7, 9], "entry": 0.59, "shops": [Vector2(0.18, 1.63), Vector2(0.79, 1.7)]}],
		],
		"yards": [
			[Vector2i(0, 2), 2, 4, 0.54], [Vector2i(1, 3), 3, 4, 0], [Vector2i(2, 0), 4, 5, 0],
			[Vector2i(3, 6), 7, 5, 0.52], [Vector2i(4, 7), 2, 5, 0], [Vector2i(4, 13), 2, 5, 0],
		],
		"stacks": [Vector3(0, 519, -23), Vector3(2, 539, -23)],
	},
	"wilenska_south_west": {
		"accent": Color("#77746b"), "frame": Color("#f0ece2"),
		"streets": [
			# 2, Wileńska
			[Vector2i(0, 7), [1.1, 1.0, 1.3, 1.0, 1.1], 3, PragaNorthFace.DRESSED,
				{"base": 3.76, "entry": 0.51, "heads": PragaNorthHeads.LOWER}],
			# 6, Wileńska head
			[Vector2i(1, 2), [1, 1, -0.75, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 6A, Wileńska head
			[Vector2i(2, 2), [1, 1, -0.75, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 6, west long side
			[Vector2i(1, 3), [1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [1, 5, 9], "entry": 0.42, "stair": true}],
			# 6A, east long side
			[Vector2i(2, 1), [1, 1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [2, 6, 9], "entry": 0.44, "stair": true}],
		],
		"yards": [
			[Vector2i(0, 5), 4, 3, 0.48], [Vector2i(0, 6), 4, 3, 0], [Vector2i(1, 1), 11, 5, 0.47],
			[Vector2i(1, 0), 4, 4, 0], [Vector2i(2, 3), 11, 5, 0.51], [Vector2i(2, 0), 4, 4, 0],
		],
		"stacks": [Vector3(0, 218, 34)],
	},
	"wilenska_south_east": {
		"accent": Color("#596066"), "frame": Color("#f6f3eb"),
		"streets": [
			# 10/10A, Wileńska head
			[Vector2i(0, 1), [1, 1, -0.6, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1}],
			# 10/10A, west long side
			[Vector2i(0, 2), [1], 4, PragaNorthFace.SLAB,
				{"base": 3.1}],
			[Vector2i(0, 4), [1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [0]}],
			[Vector2i(0, 6), [1.4, 1, -0.8], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [0], "entry": 0.63}],
			[Vector2i(1, 5), [1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [1]}],
			# 12 west, Wileńska head
			[Vector2i(2, 0), [1, 1, -0.8, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 12 east, Wileńska head
			[Vector2i(3, 2), [1, 1, -0.8, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 12 west slab, outer long side
			[Vector2i(2, 1), [1, 1, 1.35, 1, 1, -0.8, 1, 1.35, 1, 1, 1.35, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [2, 6, 9], "entry": 0.47}],
			# 12 east slab, Konopacka
			[Vector2i(3, 1), [1, 1.35, 1, 1, 1.35, 1, -0.8, 1, 1, 1.35, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [1, 4, 8], "entry": 0.57}],
			# 14, Wileńska
			[Vector2i(4, 6), [1.35, 1, 1.35, 1, 1.35], 6, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2, 4], "shops": [Vector2(0.22, 2.03), Vector2(0.72, 2.03)]}],
			[Vector2i(4, 4), [1.35, 1, -0.7, 1.35, 1, 1.35], 6, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2, 4], "entry": 0.58, "word": "SKLEP", "shops": [Vector2(0.19, 1.86), Vector2(0.83, 1.7)]}],
			# 14, Konopacka return
			[Vector2i(4, 7), [1.3, 1, 1.3, -0.7, 1], 5, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2], "shops": [Vector2(0.25, 1.62)]}],
			[Vector2i(6, 0), [1.3, 1, 1.3], 5, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2], "entry": 0.51}],
		],
		"yards": [
			[Vector2i(0, 0), 7, 4, 0], [Vector2i(1, 1), 3, 4, 0], [Vector2i(1, 0), 3, 4, 0],
			[Vector2i(2, 3), 10, 5, 0], [Vector2i(2, 2), 4, 4, 0], [Vector2i(3, 3), 10, 5, 0],
			[Vector2i(3, 0), 4, 4, 0], [Vector2i(4, 0), 13, 5, 0.52], [Vector2i(5, 0), 6, 5, 0],
			[Vector2i(5, 1), 4, 4, 0], [Vector2i(6, 1), 4, 5, 0], [Vector2i(6, 2), 2, 4, 0],
		],
		"stacks": [],
	},
	"inzynierska_west_wilenska": {
		"accent": Color("#573d35"), "frame": Color("#e9ddd1"),
		"streets": [
			# 1, Wileńska
			[Vector2i(0, 0), [0.8, 0.8, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [2], "word": "BAR RYGIEL", "shops": [Vector2(0.69, 1.27)]}],
			[Vector2i(1, 5), [1.2, 1, 1, 0.8, 0.8], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [1], "shops": [Vector2(0.23, 1.04), Vector2(0.79, 1.14)]}],
			# 1, corner bevel
			[Vector2i(0, 1), [1.4], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [0]}],
			# 1, Inżynierska
			[Vector2i(0, 2), [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [0, 3, 10], "gate": 0.57, "shops": [Vector2(0.12, 1.71), Vector2(0.34, 1.55), Vector2(0.8, 1.34)]}],
			# 3, Inżynierska
			[Vector2i(3, 7), [1.2, 1, 1, 1, 1.3, 1, 1, 1, 1.2], 5, PragaNorthFace.DRESSED,
				{"base": 4.0, "gate": 0.5, "heads": PragaNorthHeads.ARCH_LOW}],
			# 5, Inżynierska
			[Vector2i(6, 3), [1, 1, 1, 1.15, 1, 1, 1, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.75, "bal": [2], "gate": 0.52, "shops": [Vector2(0.2, 1.32)]}],
			# 7, Inżynierska
			[Vector2i(7, 1), [1, 1, 1, 1.15, 1, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.65, "bal": [2, 5], "gate": 0.45, "entry": 0.68}],
		],
		"yards": [
			[Vector2i(0, 4), 5, 4, 0.41], [Vector2i(1, 3), 2, 4, 0], [Vector2i(2, 1), 2, 3, 0],
			[Vector2i(3, 1), 2, 5, 0], [Vector2i(3, 5), 3, 5, 0], [Vector2i(6, 1), 5, 4, 0.55],
			[Vector2i(7, 3), 5, 4, 0.53], [Vector2i(8, 2), 5, 4, 0], [Vector2i(9, 1), 5, 4, 0],
			[Vector2i(10, 4), 4, 4, 0],
		],
		"stacks": [Vector3(0, 38, -18), Vector3(3, 80, -19), Vector3(6, 107, -19), Vector3(7, 133, -20)],
	},
	"inzynierska_west_listopada": {
		"accent": Color("#62504b"), "frame": Color("#eee8da"),
		"streets": [
			# 9, Inżynierska
			[Vector2i(0, 0), [1, 1, 1.1, 1, 1, 1.1, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [1, 6], "gate": 0.5, "word": "SKLEP", "shops": [Vector2(0.17, 1.3), Vector2(0.82, 1.43)]}],
			# 11, Inżynierska
			[Vector2i(4, 0), [1, 1, 1.2, 1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [1, 4], "gate": 0.49, "shops": [Vector2(0.19, 1.4)]}],
			[Vector2i(6, 2), [1, 1, 1, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [1, 4], "entry": 0.59, "shops": [Vector2(0.22, 1.38)]}],
			# 11, 11 Listopada
			[Vector2i(6, 5), [1, 1, 1.15], 4, PragaNorthFace.DRESSED,
				{"base": 3.78, "bal": [1]}],
			[Vector2i(7, 4), [1, 1, 1, 1, 1.15, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1, 4], "gate": 0.56, "shops": [Vector2(0.2, 1.32)]}],
		],
		"yards": [
			[Vector2i(0, 2), 5, 4, 0.46], [Vector2i(1, 1), 4, 4, 0], [Vector2i(2, 1), 4, 4, 0],
			[Vector2i(3, 9), 5, 3, 0], [Vector2i(4, 2), 3, 4, 0.52], [Vector2i(5, 3), 2, 4, 0],
			[Vector2i(6, 6), 3, 4, 0], [Vector2i(7, 1), 3, 4, 0],
		],
		"stacks": [Vector3(0, 156, -18), Vector3(4, 181, -19), Vector3(6, 200, -18)],
	},
	"inzynierska_east_wilenska": {
		"accent": Color("#554a44"), "frame": Color("#cfc6b6"),
		"streets": [
			# Depot street lodge and doors
			[Vector2i(3, 1), [1.4, -0.8, 1.5, 1.5, 1], 1, PragaNorthFace.HALL,
				{"base": 1.45, "shops": [Vector2(0.76, 1.42)]}],
			# Workshop range facing the yard
			[Vector2i(2, 4), [1.2, 1.2, 1.2, -1.8, 1.5, 1.5], 1, PragaNorthFace.HALL,
				{"base": 2.77, "entry": 0.49, "shops": [Vector2(0.24, 2.22), Vector2(0.78, 2.15)]}],
			# Depot street lodge and doors
			[Vector2i(0, 0), [1.4, -0.8, 1.5, 1.5, 1], 1, PragaNorthFace.HALL,
				{"base": 3.35, "entry": 0.53}],
		],
		"yards": [
			[Vector2i(0, 3), 4, 2, 0], [Vector2i(1, 0), 4, 1, 0], [Vector2i(2, 3), 3, 1, 0],
			[Vector2i(4, 0), 3, 1, 0], [Vector2i(5, 3), 3, 1, 0],
		],
		"stacks": [],
	},
	"inzynierska_east_listopada": {
		"accent": Color("#624943"), "frame": Color("#eee4d1"),
		"streets": [
			# 6, Inżynierska
			[Vector2i(0, 1), [1, 1, 1.2, 1, 1.3, 1, 1.2, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [2, 6], "gate": 0.52, "word": "BAR ZAWIAS", "shops": [Vector2(0.18, 1.56), Vector2(0.79, 1.64)]}],
			# 6, Mała
			[Vector2i(0, 0), [1, 1, 1.2, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [2], "entry": 0.6, "shops": [Vector2(0.22, 1.22)], "heads": PragaNorthHeads.LOWER}],
			# 8, Inżynierska
			[Vector2i(1, 0), [1, 1.4, 1.4, 1, 1, 1], 1, PragaNorthFace.BRICK,
				{"base": 2.93, "gate": 0.52, "shops": [Vector2(0.24, 1.44), Vector2(0.78, 1.51)]}],
			# 10, Inżynierska
			[Vector2i(2, 2), [1, 1, 1.25, 1, 1, 1.25, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1, 4], "entry": 0.48, "shops": [Vector2(0.23, 1.27)]}],
			[Vector2i(4, 3), [1, 1.25, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.8, "bal": [1, 2], "entry": 0.54}],
			# 10, 11 Listopada
			[Vector2i(4, 0), [1, 1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1]}],
			[Vector2i(5, 7), [1, 1, 1, 1.2, 1, 1, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.82, "bal": [2, 6], "gate": 0.5, "shops": [Vector2(0.17, 1.57)]}],
		],
		"yards": [
			[Vector2i(0, 5), 5, 3, 0.5], [Vector2i(1, 2), 3, 1, 0], [Vector2i(2, 0), 5, 4, 0.52],
			[Vector2i(3, 5), 3, 4, 0], [Vector2i(4, 6), 2, 4, 0], [Vector2i(5, 3), 3, 4, 0],
		],
		"stacks": [Vector3(0, 98, 22), Vector3(2, 163, 19), Vector3(4, 181, 20)],
	},
}


## Suppress each original shell as a whole. Only centres which lie in their own
## courtyard need extra cuts, so the side-street and station blocks keep their runs.
func _find_praga_north_frontages() -> void:
	var anchors: Array[Vector2] = []
	for block: Dictionary in PRAGA_NORTH_FRONTAGES.values():
		anchors.append_array(block["anchors"])
	var by_anchor := {}
	var search := Rect2(660.0, -2780.0, 615.0, 450.0)
	for bld: Dictionary in data["buildings"]:
		var points: Array = bld["p"]
		if points.size() < 6 or not search.has_point(Vector2(points[0], points[1])) or float(bld["mh"]) >= 0.5:
			continue
		var ring := _pts(points)
		var bounds := _box_of([ring])
		for at: Vector2 in anchors:
			if not by_anchor.has(at) and bounds.has_point(at) and Geometry2D.is_point_in_polygon(at, ring):
				by_anchor[at] = ring
	for key: String in PRAGA_NORTH_FRONTAGES:
		var block: Dictionary = PRAGA_NORTH_FRONTAGES[key]
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in block["anchors"]:
			var ring: PackedVector2Array = by_anchor.get(at, PackedVector2Array())
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != block["anchors"].size():
			continue
		for at: Vector2 in block.get("cuts", []):
			outlines.append(_square(at, 0.24))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


func _build_praga_north_frontage(site: Dictionary) -> void:
	var key: String = site["key"]
	var block: Dictionary = PRAGA_NORTH_FRONTAGES[key]
	var zone: Array = site["zone"]
	var on_wilenska := key.begins_with("wilenska_")
	var origin := WILENSKA_STREET_ORIGIN if on_wilenska else INZYNIERSKA_STREET_ORIGIN
	var axis := WILENSKA_STREET_AXIS if on_wilenska else INZYNIERSKA_STREET_AXIS
	kit_front(origin, origin + axis)
	_mode = M_STONE
	var grades: Array[float] = []
	var rings: Array[PackedVector2Array] = []
	for i in block["anchors"].size():
		grades.append(_ground_under(zone[i]))
	for range_data: Array in block["ranges"]:
		_g = grades[int(range_data[0])]
		var plan := _pts(range_data[6])
		var ring := PackedVector2Array()
		for p: Vector2 in plan:
			ring.append(_wl(p))
		rings.append(ring)
		var eave := _g + float(range_data[1])
		var rise: float = range_data[2]
		var shape: int = range_data[3]
		var wall: Color = range_data[4]
		var roof: Color = range_data[5]
		var grounded := range_data.size() == 7
		var foot := _g - 1.2 if grounded else _g + float(range_data[7])
		_prism(ring, foot, eave, wall, roof if shape == PragaNorthRoof.FLAT else Color.TRANSPARENT)
		if grounded:
			_collide(ring)
		if shape != PragaNorthRoof.FLAT:
			_praga_north_roof(plan, eave, rise, shape, wall, roof)
	_praga_north_facades(key, block, rings, grades, origin, axis)


## A planar roof split into gable, hip or mansard slopes. Clip each slope to the
## same ring as the walls so chamfered corners and yard notches keep their shape.
func _praga_north_roof(plan: PackedVector2Array, eave: float, rise: float, shape: int,
		wall: Color, roof: Color, padding := 2.0) -> void:
	var bounds := _box_of([plan]).grow(padding - 2.0)
	var across := shape in [PragaNorthRoof.GABLE_TURN, PragaNorthRoof.MANSARD_TURN] 			or (shape == PragaNorthRoof.HIP and bounds.size.y > bounds.size.x)
	var along := Vector2.DOWN if across else Vector2.RIGHT
	var cross := Vector2.RIGHT if across else Vector2.DOWN
	var u0 := bounds.position.dot(along)
	var u1 := bounds.end.dot(along)
	var v0 := bounds.position.dot(cross)
	var v1 := bounds.end.dot(cross)
	var depth := v1 - v0
	var mid := (v0 + v1) * 0.5
	var p0 := along * u0 + cross * v0
	var p1 := along * u1 + cross * v0
	var p2 := along * u1 + cross * v1
	var p3 := along * u0 + cross * v1
	if shape == PragaNorthRoof.HIP:
		var hip := minf(depth * 0.5, (u1 - u0) * 0.37)
		var r0 := along * (u0 + hip) + cross * mid
		var r1 := along * (u1 - hip) + cross * mid
		_praga_north_slope(plan, PackedVector2Array([p0, p1, r1, r0]), eave, p0, cross * (rise * 2.0 / depth), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p2, p3, r0, r1]), eave, p2, -cross * (rise * 2.0 / depth), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p3, p0, r0]), eave, p0, along * (rise / hip), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p1, p2, r1]), eave, p1, -along * (rise / hip), wall, roof)
		return
	var profile := [Vector2(0.0, 0.0), Vector2(0.5, 1.0), Vector2(1.0, 0.0)]
	if shape in [PragaNorthRoof.MANSARD, PragaNorthRoof.MANSARD_TURN]:
		profile = [Vector2(0.0, 0.0), Vector2(0.18, 0.80), Vector2(0.5, 1.0),
			Vector2(0.82, 0.80), Vector2(1.0, 0.0)]
	for i in profile.size() - 1:
		var start: Vector2 = profile[i]
		var end: Vector2 = profile[i + 1]
		var a := along * u0 + cross * lerpf(v0, v1, start.x)
		var b := along * u1 + cross * lerpf(v0, v1, start.x)
		var inset := cross * depth * (end.x - start.x)
		var gradient := cross * ((end.y - start.y) * rise / inset.length())
		_praga_north_slope(plan, PackedVector2Array([a, b, b + inset, a + inset]),
			eave + start.y * rise, a, gradient, wall, roof, eave)


func _praga_north_slope(plan: PackedVector2Array, face: PackedVector2Array, y: float, origin: Vector2,
		gradient: Vector2, wall: Color, roof: Color, eave := -INF) -> void:
	var base := y if eave == -INF else eave
	var world_gradient := _a * gradient.x + _b * gradient.y
	var normal := Vector3(-world_gradient.x, 1.0, -world_gradient.y).normalized()
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(plan, face):
		var verts := PackedVector3Array()
		for p: Vector2 in piece:
			var at := _wl(p)
			verts.append(Vector3(at.x, y + (p - origin).dot(gradient), at.y))
		var indices := Geometry2D.triangulate_polygon(piece)
		for i in range(0, indices.size(), 3):
			var a := verts[indices[i]]
			var b := verts[indices[i + 1]]
			var c := verts[indices[i + 2]]
			if (b - a).cross(c - a).length_squared() > 0.00000001:
				_tri(a, b, c, normal, roof, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0)
		for i in piece.size():
			var j := (i + 1) % piece.size()
			var a := verts[i]
			var b := verts[j]
			if maxf(a.y, b.y) <= base + 0.008 or a.distance_to(b) < 0.02:
				continue
			# Close the roof where a sloping plane meets an outside wall.
			var midpoint := piece[i].lerp(piece[j], 0.5)
			var out := _out(piece, piece[i], piece[j])
			if Geometry2D.is_point_in_polygon(midpoint + out * 0.012, plan):
				continue
			var world_out := _a * out.x + _b * out.y
			var n := Vector3(world_out.x, 0.0, world_out.y)
			var foot_a := Vector3(a.x, base, a.z)
			var foot_b := Vector3(b.x, base, b.z)
			if a.y > base + 0.008:
				_tri(foot_a, b, a, n, wall, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0, false)
			if b.y > base + 0.008:
				_tri(foot_a, foot_b, b, n, wall, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0, false)


func _praga_north_facades(key: String, block: Dictionary, rings: Array[PackedVector2Array],
		grades: Array[float], origin: Vector2, axis: Vector2) -> void:
	var detail: Dictionary = PRAGA_NORTH_DETAILS[key]
	var accent: Color = detail["accent"]
	var frame: Color = detail["frame"]
	var profile: String = "industrial" if key == "inzynierska_east_wilenska" else "flats_warm"
	for front: Array in detail["streets"]:
		var edge: Vector2i = front[0]
		var range_data: Array = block["ranges"][edge.x]
		_g = grades[int(range_data[0])]
		var width := _praga_north_face(rings[edge.x], edge.y, profile, range_data[1])
		_praga_north_street(width, range_data[1], range_data[4], front, accent, frame)
	for yard: Array in detail["yards"]:
		var edge: Vector2i = yard[0]
		var range_data: Array = block["ranges"][edge.x]
		_g = grades[int(range_data[0])]
		var width := _praga_north_face(rings[edge.x], edge.y, profile, range_data[1])
		_praga_north_yard(width, range_data[1], yard, frame)
	kit_front(origin, origin + axis)
	for stack: Vector3 in detail["stacks"]:
		var range_data: Array = block["ranges"][int(stack.x)]
		_g = grades[int(range_data[0])]
		var eave := _g + float(range_data[1])
		kit_chimney(stack.y, stack.z, eave - 0.22, float(range_data[2]) + 0.95,
				PRAGA_NORTH_DARK_BRICK, 0.77)


## Set the facade frame from the signed range, including returns and bevels.
func _praga_north_face(ring: PackedVector2Array, edge: int, profile: String, height: float) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(0.03)
	kit_night(profile, height)
	if profile == "flats_warm":
		kit_flat(6.0) # Profile: flats_warm
	return width


func _praga_north_street(width: float, height: float, wall: Color, front: Array, accent: Color,
		frame: Color) -> void:
	var rhythm: Array = front[1]
	var floors: int = front[2]
	var style: int = front[3]
	var look: Dictionary = front[4]
	var ground := float(look.get("base", 3.7))
	var trim := wall.lerp(frame, 0.35)
	var bar := Bars.MULLION
	var sill := style != PragaNorthFace.SLAB and style != PragaNorthFace.INFILL
	if style == PragaNorthFace.DRESSED:
		bar = Bars.TEE
	elif style == PragaNorthFace.THIN or style == PragaNorthFace.HALL:
		bar = Bars.NONE
	# Split the old shop plaster from the upper brick or render. The raised kit
	# layers sit above that field and leave the old wall and roof undisturbed.
	var base_col := wall.lerp(accent, 0.30 if style == PragaNorthFace.DRESSED else 0.43)
	_kquad(0.10, width - 0.10, _g - 0.18, _g + ground - 0.12, 0.025, base_col)
	kit_shade(0.15, width - 0.15, _g + height - 0.05, 0.27, wall)
	kit_ledge(0.22, width - 0.22, _g + height - 0.10, 0.17, wall.lerp(trim, 0.45), 0.17)
	var inset := minf(0.50, width * 0.075)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var widths: Array[float] = []
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	for weight: float in rhythm:
		if weight > 0.0:
			widths.append((width - 2.0 * inset) * weight / total)
	_praga_north_upper(centres, widths, floors, height, ground, style, look, wall, trim, frame, accent, bar, sill)
	_praga_north_ground(width, height, ground, centres, widths, style, look, base_col, frame, accent)
	if look.has("stair"):
		var cursor := inset
		for weight: float in rhythm:
			var span := (width - 2.0 * inset) * absf(weight) / total
			if weight < 0.0:
				kit_stair_strip(cursor + span * 0.5, _g + ground + 0.32, _g + height - 0.74, 0.33,
						frame, PRAGA_NORTH_STAIR_GLASS, 3.25)
				break
			cursor += span


func _praga_north_upper(centres: Array[float], widths: Array[float], floors: int, height: float,
		ground: float, style: int, look: Dictionary, wall: Color, trim: Color, frame: Color,
		accent: Color, bar: Bars, sill: bool) -> void:
	var step := (height - ground - 0.45) / float(floors)
	var balconies: Array = look.get("bal", [])
	var heads: int = look.get("heads", PragaNorthHeads.NONE)
	var older := style in [PragaNorthFace.THIN, PragaNorthFace.BRICK, PragaNorthFace.DRESSED]
	var glass := PRAGA_NORTH_OLD_GLASS if older else PAL_GLASS_STEEL
	for row in floors:
		var floor_y := _g + ground + float(row) * step
		for i in centres.size():
			var u := centres[i]
			var slot := widths[i]
			var hw := minf(0.72 if older else 0.88, slot * 0.27)
			if style == PragaNorthFace.INFILL and i in balconies:
				kit_loggia(u, floor_y + 0.30, minf(step - 0.40, 2.54), minf(slot * 0.43, 1.26),
						Rail.GLASS, accent.lightened(0.22), wall, glass)
				continue
			var balcony := i in balconies and row < 2
			var y := floor_y + (0.26 if balcony else minf(0.88, step * 0.23))
			var h := minf(2.12 if older else 1.85, step - 0.92) + (0.15 if row == 0 else 0.0)
			if balcony:
				h += 0.30
			if row == floors - 1 and older:
				h -= 0.20
			var head := Head.NONE
			if heads == PragaNorthHeads.LOWER and row == 0:
				head = Head.HOOD
			elif ((heads == PragaNorthHeads.ARCH_TOP and row == floors - 1)
					or (heads == PragaNorthHeads.RIGHT_ARCH and row == floors - 1 and i >= centres.size() - 3)
					or (heads == PragaNorthHeads.ARCH_LOW and row < 2)):
				head = Head.ARCH
			var clearance := hw + 0.22 if head == Head.ARCH else 0.77
			h = clampf(h, 0.42, maxf(0.43, _g + height - y - clearance))
			if head != Head.NONE and row + 1 < floors:
				var next_sill := floor_y + step + (0.26 if balcony else minf(0.88, step * 0.23))
				h = minf(h, next_sill - y - maxf(clearance, 0.98))
			if head != Head.NONE and slot > 1.5:
				kit_tenement_window(u, y, h, hw, frame, trim, head, glass, bar)
			else:
				kit_casement(u, y, h, hw, frame, glass, bar, sill)
			if balcony:
				var half := minf(slot * 0.43, hw + 0.55)
				var rail := Rail.SOLID if style == PragaNorthFace.SLAB else Rail.SCREEN
				kit_balcony_run(u - half, u + half, y - 0.08, rail, accent, wall.darkened(0.18),
						0.76 if older else 0.95, Color.TRANSPARENT if row == 0 else wall)


func _praga_north_ground(width: float, height: float, ground: float, centres: Array[float],
		widths: Array[float], style: int, look: Dictionary, wall: Color, frame: Color, accent: Color) -> void:
	var gate := width * float(look.get("gate", 0.0))
	var entry := width * float(look.get("entry", 0.0))
	var gate_hw := minf(1.35, width * 0.09)
	var occupied: Array[Vector2] = []
	if gate > 0.0:
		var spring := minf(2.75, ground - gate_hw - 0.34)
		kit_gateway(gate, _g + 0.03, spring, gate_hw, wall.darkened(0.2))
		kit_crown_band(_g + spring - 0.24, _g + spring - 0.05, PRAGA_NORTH_ENTRY_GLASS,
				gate - gate_hw * 0.57, gate + gate_hw * 0.57)
		occupied.append(Vector2(gate, gate_hw + 0.36))
	if entry > 0.0:
		var hw := minf(0.89, width * 0.13)
		_kquad(entry - hw, entry + hw, _g + 0.06, _g + 2.62, 0.068, accent)
		kit_lobby(entry - hw + 0.10, entry + hw - 0.10, 2.52, PRAGA_NORTH_ENTRY_GLASS)
		occupied.append(Vector2(entry, hw + 0.08))
	var word: String = look.get("word", "")
	var shops: Array = look.get("shops", [])
	for k in shops.size():
		var bay: Vector2 = shops[k]
		var centre := bay.x * width
		var half := minf(bay.y, minf(centre, width - centre) - 0.25)
		for other: Vector2 in occupied:
			half = minf(half, absf(centre - other.x) - other.y - 0.18)
		if half < 0.38:
			continue
		var head := _g + clampf(ground - 0.78, 0.92, height - 1.02)
		var bottom := _g + 0.12
		var fascia := accent.lerp(wall, 0.12 + 0.26 * float(k % 2))
		var signed_shop := k == 0 and not word.is_empty()
		var awning := accent.lerp(PRAGA_NORTH_ROOF_RUST, 0.38) if signed_shop else Color.TRANSPARENT
		kit_shopfront(centre, bottom, head, half, accent, PRAGA_NORTH_SHOP_GLASS, fascia, awning)
		if signed_shop:
			var ground_y := _g
			_g = bottom + 0.27
			kit_lobby(centre - half + 0.10, centre + half * 0.40 - 0.06,
					head - _g - 0.12, PRAGA_NORTH_SHOP_GLASS, true)
			_g = ground_y
			_praga_north_fascia(word, centre, head, half)
		occupied.append(Vector2(centre, half + 0.15))
	if style == PragaNorthFace.HALL:
		return
	for i in centres.size():
		var u := centres[i]
		var half := minf(0.49, widths[i] * 0.24)
		if widths[i] < 1.15:
			continue
		var clear := true
		for slot: Vector2 in occupied:
			if absf(u - slot.x) < slot.y + half + 0.34:
				clear = false
				break
		if clear:
			kit_casement(u, _g + 1.04, minf(1.77, ground - 1.43), half, frame.darkened(0.09),
					PRAGA_NORTH_OLD_GLASS, Bars.MULLION, false)


## The original game words are shallow letter strokes in the shared lamp surface.
func _praga_north_fascia(word: String, centre: float, head: float, half: float) -> void:
	var pixels := PixelFont.width(word)
	var size := minf(0.067, (half * 2.0 - 0.20) / float(pixels))
	var start := centre - float(pixels) * size * 0.5
	var ink := PackedByteArray()
	ink.resize(pixels * PixelFont.ROWS)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void: ink[row * pixels + x] = 1)
	for row in PixelFont.ROWS:
		var x := 0
		while x < pixels:
			if ink[row * pixels + x] == 0:
				x += 1
				continue
			var left := x
			while x < pixels and ink[row * pixels + x] != 0:
				x += 1
			var top := head + 0.54 - (row - PixelFont.BODY) * size
			_kquad(start + float(left) * size, start + float(x) * size, top - size, top,
					_face + 0.13, PRAGA_NORTH_LETTERS, M_LAMP)
	kit_edge_line(Vector2(centre - half + 0.17, head + 0.63),
			Vector2(centre + half - 0.17, head + 0.63), PRAGA_NORTH_LETTERS, 0.045)


func _praga_north_yard(width: float, height: float, row: Array, frame: Color) -> void:
	var cols := _spread(0.5, width - 0.5, int(row[1]))
	var floors: int = row[2]
	var stair := width * float(row[3])
	var sills: Array[float] = []
	var step := (height - 1.1) / float(floors)
	for i in floors:
		sills.append(_g + 1.12 + float(i) * step)
	if stair > 0.0:
		var keep: Array[float] = []
		for u: float in cols:
			if absf(u - stair) > 1.15:
				keep.append(u)
		cols = keep
		kit_stair_strip(stair, _g + 1.02, _g + height - 0.76, 0.43, frame.darkened(0.22),
				PRAGA_NORTH_STAIR_GLASS, 3.28)
	kit_panes(cols, sills, minf(0.98, width / (int(row[1]) + 1.0) * 0.45),
			minf(1.68, step * 0.56), PRAGA_NORTH_OLD_GLASS)

# --- Kawęczyńska and the start of Radzymińska (N16) -----------------------------------------

## Mapped anchors own the old shells. Heights are measured above each building's ground.
## Each row is [anchor, eave, rise, wall, roof], with explicit plans for split roofs.
const N16_PLOTS := {
	"kaweczynska_west_south": [
		# Datyner front and courtyard wings.
		[Vector2(1798.5, -2366.0), 16.8, 3.4, Color("#aa9d8a"), Color("#58595d"), [
			[16.8, 3.4, [1777.5, -2370.4, 1806.2, -2384.4, 1811.7, -2373.5, 1783.2, -2359.5], false],
			[16.1, 3.1, [1783.25, -2359.4, 1790.8, -2363.0, 1795.0, -2352.5, 1788.3, -2349.1], false],
			[16.0, 2.9, [1805.75, -2370.55, 1811.7, -2373.45, 1816.7, -2363.4, 1811.1, -2360.6], false],
		]],
		# Datyner rear link.
		[Vector2(1814.0, -2355.0), 4.2, 0.0, Color("#a69583"), Color("#626062")],
		# Brick slot block east of no. 4.
		[Vector2(1821.0, -2366.0), 6.2, 0.0, Color("#ae7963"), Color("#59595c"), [], [
			[6.2, 19.2, Color("#59595c"), [1806.3, -2384.3, 1809.0, -2385.6,
				1809.6, -2384.45, 1811.15, -2385.2, 1810.55, -2386.35, 1813.65, -2387.86,
				1826.4, -2362.4, 1829.2, -2363.6, 1831.65, -2358.38, 1821.75, -2353.53]],
		]],
		# Courtyard infill by the east side street.
		[Vector2(1841.0, -2374.0), 15.2, 0.0, Color("#a87e6c"), Color("#656570"), [], [
			[15.2, 19.2, Color("#5e606c"), [1849.7, -2403.7, 1864.2, -2374.9, 1845.4, -2366.2, 1838.2, -2380.8, 1846.1, -2384.8, 1840.4, -2397.5]],
			[19.2, 21.5, Color("#6a6770"), [1852.2, -2382.5, 1856.0, -2384.3, 1858.3, -2379.1, 1854.6, -2377.3]],
		]],
	],
	"kaweczynska_west_north": [
		# No. 7.
		[Vector2(1834.0, -2436.5), 13.0, 3.8, Color("#956e5c"), Color("#595960")],
		# No. 9 former pasta works.
		[Vector2(1874.5, -2454.0), 9.0, 3.2, Color("#a66851"), Color("#5f626a")],
		# Low link behind the works and no. 15.
		[Vector2(1899.0, -2467.5), 4.8, 0.0, Color("#8e7e72"), Color("#646269")],
		# No. 15 street range.
		[Vector2(1917.5, -2469.0), 16.0, 3.4, Color("#b1967f"), Color("#5c5a61")],
		# No. 17 at Folwarczna.
		[Vector2(1937.5, -2476.5), 13.5, 3.4, Color("#b8a28c"), Color("#64646b")],
	],
	"kaweczynska_12": [
		# Former school at no. 12.
		[Vector2(1938.0, -2431.0), 17.8, 0.0, Color("#a37f6b"), Color("#676771")],
		# Low west entrance attachment.
		[Vector2(1927.0, -2437.5), 4.7, 0.0, Color("#a08475"), Color("#6e6868")],
	],
	"kaweczynska_depot_front": [
		# No. 16 tram depot administration and housing.
		[Vector2(2005.0, -2466.0), 15.5, 5.0, Color("#d4bd8a"), Color("#a05849"), [
			[15.5, 5.0, [1980.0, -2466.4, 2019.9, -2485.7, 2026.6, -2472.3, 1986.7, -2453.5], true],
			[14.9, 5.2, [1986.8, -2453.4, 1998.8, -2459.1, 2004.95, -2446.15, 1992.95, -2440.45], true],
		]],
		# No. 18.
		[Vector2(2033.5, -2481.0), 10.6, 3.2, Color("#8d6552"), Color("#64646c")],
		# Brick guardhouse at the entrance to the depot yard.
		[Vector2(1999.0, -2434.7), 4.3, 0.0, Color("#965f49"), Color("#77544b")],
	],
	"kaweczynska_east_south": [
		# Western plaster tenement.
		[Vector2(2077.5, -2502.5), 13.0, 3.8, Color("#a59f92"), Color("#5f6069")],
		# Brick tenement and gateway.
		[Vector2(2100.0, -2511.0), 10.0, 3.8, Color("#946a55"), Color("#5b5d66")],
		# Single-storey east connector.
		[Vector2(2110.0, -2520.0), 3.9, 0.6, Color("#8d7468"), Color("#68666a")],
		# Narrow north–south courtyard wing.
		[Vector2(2120.0, -2505.5), 15.4, 2.6, Color("#997663"), Color("#60616a")],
		# West yard return.
		[Vector2(2074.5, -2485.0), 7.0, 2.0, Color("#a0988c"), Color("#5c5e65")],
		# Detached rear range on the west plot.
		[Vector2(2063.0, -2479.5), 10.1, 3.6, Color("#a18c79"), Color("#66666b")],
		# Burke timber outbuilding.
		[Vector2(2130.5, -2516.5), 5.7, 1.2, Color("#6c4a3d"), Color("#58575b")],
		# Burke plot masonry range.
		[Vector2(2138.5, -2513.0), 12.8, 2.7, Color("#9b6b57"), Color("#646267")],
	],
	"kaweczynska_music_school": [
		# Music school at no. 23/25.
		[Vector2(2037.0, -2537.0), 15.0, 0.0, Color("#dbd5c6"), Color("#98594d"), [
			[15.0, 0.0, [2021.0, -2521.0, 2014.5, -2534.6, 2024.6, -2539.4,
				2022.25, -2544.5, 2039.8, -2552.8, 2042.25, -2547.7, 2052.8, -2552.7,
				2059.2, -2539.1], false],
		], [
			[15.0, 17.0, Color("#89574e"), [2025.6, -2533.4, 2046.2, -2543.2,
				2047.45, -2540.6, 2026.9, -2530.8]],
		]],
	],
	"kaweczynska_east_north": [
		# Eastern cream four-storey front.
		[Vector2(2167.5, -2591.5), 12.8, 3.0, Color("#ded7c7"), Color("#656771")],
		# Narrow brick courtyard return.
		[Vector2(2162.5, -2609.0), 10.0, 2.2, Color("#9a715f"), Color("#66666a")],
	],
	"radzyminska_corner": [
		# No. 2 corner tenement.
		[Vector2(1768.0, -2394.5), 18.4, 3.5, Color("#c4bdae"), Color("#555a64")],
		# Small east service link.
		[Vector2(1783.0, -2402.0), 3.7, 0.5, Color("#aaa297"), Color("#626166")],
		# No. 4 low street shops.
		[Vector2(1773.5, -2418.5), 3.8, 0.0, Color("#8d8276"), Color("#555865")],
		# Yard return behind the shops.
		[Vector2(1786.5, -2426.0), 3.8, 0.0, Color("#9d9384"), Color("#656972")],
		# Low yard shop footprint.
		[Vector2(1795.5, -2413.0), 3.4, 0.0, Color("#a49b8c"), Color("#62656a")],
	],
	"radzyminska_east_folwarczna": [
		# Southwest wing of the new Radzymińska building.
		[Vector2(1808.0, -2472.5), 19.3, 0.0, Color("#a98774"), Color("#686672")],
		# Main C-shaped infill south of Folwarczna.
		[Vector2(1834.0, -2468.0), 19.5, 0.0, Color("#a47d6e"), Color("#656977"), [], [
			[19.5, 20.8, Color("#747683"), [1811.6, -2502.2, 1816.1, -2499.7, 1813.7, -2495.1, 1809.3, -2497.6]],
			[19.5, 21.2, Color("#747683"), [1838.2, -2479.7, 1841.8, -2477.8, 1838.9, -2472.5, 1835.35, -2474.4]],
		]],
	],
	"radzyminska_wolominska": [
		# Radzymińska and Wołomińska infill.
		[Vector2(1888.0, -2606.5), 19.2, 0.0, Color("#ad896f"), Color("#5d6370")],
		# Joined Radzymińska infill range.
		[Vector2(1876.5, -2630.0), 19.0, 0.0, Color("#a99c8a"), Color("#5b626e")],
	],
	"radzyminska_east_north": [
		# South masonry tenement.
		[Vector2(1890.0, -2649.0), 10.8, 2.9, Color("#96745e"), Color("#5e6168")],
		# Middle housing range.
		[Vector2(1908.5, -2661.5), 16.0, 3.5, Color("#a79884"), Color("#5c5f66")],
		# Stepped white corner block.
		[Vector2(1919.0, -2698.0), 16.8, 0.0, Color("#ded8cc"), Color("#656a75"), [], [
			[16.8, 19.2, Color("#626973"), [1906.55, -2691.0, 1916.8, -2711.7, 1920.1, -2710.1, 1921.1, -2709.4, 1920.7, -2708.2, 1925.2, -2706.1, 1921.4, -2697.9, 1917.8, -2689.1, 1914.0, -2687.1]],
			[16.8, 25.6, Color("#526675"), [1924.0, -2704.4, 1936.1, -2716.6, 1942.0, -2705.1, 1928.65, -2698.55, 1927.7, -2700.5, 1922.95, -2698.2]],
			[25.6, 27.0, Color("#747780"), [1930.5, -2709.1, 1933.5, -2710.65, 1934.9, -2707.9, 1931.9, -2706.3]],
		]],
		# Rear podium at the white block.
		[Vector2(1928.0, -2693.0), 4.0, 0.0, Color("#916d60"), Color("#676a76")],
		# Blue-roof housing near the north edge.
		[Vector2(1953.5, -2687.0), 14.5, 1.5, Color("#b9a188"), Color("#4c6275")],
	],
	"radzyminska_west_north": [
		# South shop tenement.
		[Vector2(1860.5, -2678.5), 16.0, 2.5, Color("#b19c88"), Color("#646067")],
		# Second shop tenement.
		[Vector2(1865.5, -2689.5), 16.0, 2.8, Color("#9b8273"), Color("#585b64")],
		# Low arched corner shop.
		[Vector2(1871.5, -2699.0), 7.4, 2.1, Color("#a08c78"), Color("#65616a")],
		# South house of the north trio.
		[Vector2(1880.5, -2721.5), 14.5, 2.5, Color("#c4b7a5"), Color("#656671")],
		# Brick middle house of the north trio.
		[Vector2(1888.5, -2733.5), 16.2, 3.6, Color("#a17b69"), Color("#60616a")],
		# North house of the trio.
		[Vector2(1897.0, -2745.5), 16.2, 3.7, Color("#a39a8c"), Color("#66676e")],
	],
}


enum N16Face { PLASTER, BRICK, WORKS, INFILL, SCHOOL, RETAIL, TIMBER, DEPOT }

# A front has [range, outline edges, bay widths, upper floors, treatment, features].
# Edge runs on stepped plans use the same rhythm across their separate wall planes.
# Feature indices include the negative widths in the rhythm.
const N16_FRONTS := {
	"kaweczynska_west_south": {
		0: [[0, [0], [1, 1, 1.25, 1, 1, 1.25, 1, 1, 1], 4, N16Face.PLASTER,
			{"gate": 4, "lobby": 4, "stairs": 4, "rails": [2, 5], "shops": {1: "", 6: "CUKIERNIA", 7: ""}}]],
		2: [[0, [1], [-2, 1, -2], 0, N16Face.BRICK, {"gate": 1, "arch": true, "gate_width": 1.85}],
			[1, [0, 2, 4], [-2, 1, -2], 4, N16Face.BRICK, {}]],
		3: [[0, [10], [1, 2, 1, 1, 2, 1, 1], 4, N16Face.INFILL, {}],
			[1, [5], [1, 2, 1], 1, N16Face.INFILL, {}]],
	},
	"kaweczynska_west_north": {
		0: [[0, [1], [1, 1, 1.3, 1, 1, 1.3, 1, 1], 3, N16Face.BRICK,
			{"gate": 4, "rails": [2, 5], "shops": {1: ""}}]],
		1: [[0, [1], [1, 1, 1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1, 1], 1, N16Face.WORKS,
			{"gate": 6, "arch": true, "attic": true}]],
		3: [[0, [1, 3], [1, 1.2, 1, 1, 1.2, 1, 1, 1], 4, N16Face.PLASTER,
			{"gate": 4, "lobby": 4, "stairs": 4, "rails": [1, 5], "shops": {2: "", 6: ""}}]],
		4: [[0, [7], [1, 1, 1.2, 1, 1], 3, N16Face.PLASTER, {"rails": [2]}],
			[0, [5, 6], [1, 1, -1, 1], 3, N16Face.PLASTER, {}]],
	},
	"kaweczynska_12": {
		0: [[0, [3], [1, 1, 1, 1], 3, N16Face.SCHOOL, {}],
			[0, [0, 2], [1, 1, 1, -0.75, 1, 1, 1, 1], 3, N16Face.SCHOOL, {}]],
		1: [[0, [4], [1], 0, N16Face.SCHOOL, {"lobby": 0}]],
	},
	"kaweczynska_depot_front": {
		0: [[0, [0], [1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1, 1], 3, N16Face.DEPOT,
			{"lobby": 4, "stairs": 4, "dormers": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}],
			[0, [3], [1, 1, 1, 1, 1], 3, N16Face.DEPOT, {"dormers": [1, 3]}],
			[1, [3], [1, 1, -0.65, 1], 3, N16Face.DEPOT, {}]],
		1: [[0, [9], [1, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"gate": 2}]],
		2: [[0, [3], [1, 2, 1], 0, N16Face.BRICK, {"gate": 1, "lamp": true}]],
	},
	"kaweczynska_east_south": {
		0: [[0, [13], [1, 1, 1.25, 1, 1, 1], 3, N16Face.PLASTER,
			{"rails": [2, 4], "shops": {0: "", 1: "", 4: ""}}]],
		1: [[0, [1], [1, 1.6, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"gate": 1, "lobby": 1, "stairs": 1}]],
		2: [[0, [0], [-1, 1.3], 0, N16Face.BRICK, {"gate": 1}]],
		6: [[0, [3], [1, 1], 1, N16Face.TIMBER, {}]],
		7: [[0, [3], [1, -1, 1], 3, N16Face.BRICK, {}]],
	},
	"kaweczynska_music_school": {
		0: [[0, [7], [1, 1, 1, -0.5, 1, 1, 1, 1, 1, -0.5, 1, 1, 1], 3, N16Face.SCHOOL, {"lobby": 6}],
			[0, [0], [1, 1], 3, N16Face.SCHOOL, {}],
			[0, [6], [1, 1, 1], 3, N16Face.SCHOOL, {}]],
	},
	"kaweczynska_east_north": {
		0: [[0, [1], [1, 1.2, 1, 1.2, 1], 3, N16Face.PLASTER,
			{"rails": [1, 3], "lobby": 2, "shops": {0: "", 4: ""}}],
			[0, [2], [1, 1, -1, 1], 3, N16Face.PLASTER, {"stairs": 2}]],
	},
	"radzyminska_corner": {
		0: [[0, [14], [1, 1, 1.25, 1, 1, 1.25, 1, 1], 4, N16Face.PLASTER,
			{"rails": [2, 5], "shops": {0: "", 1: "", 3: "", 4: "", 6: ""}}],
			[0, [12], [1, 1.25, 1, 1, 1.25, 1, 1], 4, N16Face.PLASTER,
			{"rails": [1, 4], "shops": {0: "", 3: "", 6: ""}}],
			[0, [0], [1, -1, 1], 4, N16Face.PLASTER, {"gate": 1, "lobby": 1, "stairs": 1}]],
		2: [[0, [0], [1.35, 1.35, 1, 1.35], 0, N16Face.RETAIL, {"shops": {0: "", 1: "", 2: "", 3: ""}}]],
	},
	"radzyminska_east_folwarczna": {
		0: [[0, [5], [1, 2, 1, 2, 1], 5, N16Face.INFILL, {"lobby": 2, "stairs": 2, "shops": {0: "", 1: "SPOŻYWCZY", 4: ""}}],
			[0, [4], [-1.2, 1, 1, -1.2], 5, N16Face.INFILL, {}]],
		1: [[0, [0, 18], [1, 2, 1, 2, 1, 1], 5, N16Face.INFILL, {"shops": {0: "", 2: "", 4: "", 5: ""}}],
			[0, [11, 15, 17], [1, 2, 1, 1, 2, 1], 5, N16Face.INFILL, {}]],
	},
	"radzyminska_wolominska": {
		0: [[0, [25, 27, 29, 31], [1, 2, 1, 2, 1, 2, 1, 1], 5, N16Face.INFILL,
			{"lobby": 3, "stairs": 3, "rail": Rail.SCREEN, "shops": {0: "", 2: "", 5: ""}}],
			[0, [11, 13, 15], [1, 1, 2, 1, 1, 2, 1], 5, N16Face.INFILL, {"rail": Rail.SCREEN}]],
		1: [[0, [9, 13, 15, 17, 19, 25], [2, 1, 2, 1, 1, 2], 5, N16Face.INFILL, {"rail": Rail.SCREEN, "shops": {0: "", 3: ""}}]],
	},
	"radzyminska_east_north": {
		0: [[0, [0], [1, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"shops": {1: "", 4: ""}}]],
		1: [[0, [3], [1, 1, 1.3, 1, 1, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "shops": {1: "", 4: ""}}]],
		2: [[0, [14, 18, 22, 24], [1, 1, 1, -0.55, 1, 1, 1], 4, N16Face.INFILL,
			{"lobby": 3, "stairs": 3, "shops": {1: "", 4: "SPRZĘT AGD", 5: ""}}],
			[0, [39, 40], [1, 2, 1, 2, 1], 4, N16Face.INFILL, {}],
			[1, [0], [1, 1, 1, -0.55, 1, 1, 1], 1, N16Face.INFILL, {}],
			[2, [0], [1, 2, 1, 2, 1], 3, N16Face.INFILL, {}]],
		4: [[0, [1], [1, 2, 1, 1, 2, 1, 1], 4, N16Face.INFILL, {}]],
	},
	"radzyminska_west_north": {
		0: [[0, [0], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "shops": {0: "", 2: "", 4: ""}}]],
		1: [[0, [2], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "stairs": 1, "shops": {2: "", 4: ""}}]],
		2: [[0, [6], [1, 1, 1.4], 1, N16Face.RETAIL, {"shops": {0: "", 1: ""}, "gate": 2, "arch": true, "lobby": 2}]],
		3: [[0, [4], [1, 1, 1.2, 1, 1], 3, N16Face.PLASTER, {"shops": {1: "", 3: ""}}]],
		4: [[0, [4], [1, 1, 1.3, 1, 1, 1], 4, N16Face.BRICK, {"rails": [2], "shops": {1: "TAPICER", 3: ""}}]],
		5: [[0, [2], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"shops": {1: "", 3: ""}}]],
	},
}

const N16_FRAMES := [Color("#eee8d9"), Color("#e1d9ca"), Color("#444f43"), Color("#333d45"),
	Color("#eeeae0"), Color("#4d4943"), Color("#a7b29d"), Color("#f2ecdf")]
const N16_ACCENTS := [Color("#53483e"), Color("#715043"), Color("#704335"), Color("#625d58"),
	Color("#8c8477"), Color("#6f4a38"), Color("#907564"), Color("#a16f48")]
# Chimney pairs visible on the principal pre-war ridges. Low annexes and modern decks stay plain.
const N16_RIDGE_STACKS := {
	"kaweczynska_west_south": [0],
	"kaweczynska_west_north": [0, 1, 3, 4],
	"kaweczynska_depot_front": [0, 1],
	"kaweczynska_east_south": [0, 1, 7],
	"kaweczynska_east_north": [0],
	"radzyminska_corner": [0],
	"radzyminska_east_north": [0, 1],
	"radzyminska_west_north": [0, 1, 3, 4, 5],
}

const N16_AMBER := Color("#b67e41")
const N16_CREAM := Color("#ddc498")

# One bay of the parking hall, set behind the guardhouse where the yard tracks fan out.
# The ridged end is the part seen from the access street.
const N16_DEPOT_GABLE := [2014.0, -2425.0, 2025.0, -2430.3, 2048.0, -2382.6, 2037.0, -2377.3]


## Bent OSM footprints and LoD2 runs can have their centre in an open court.
## The small cuts suppress those runs without claiming the rest of the court.
const N16_COURT_CUTS := {
	"kaweczynska_west_south": [Vector2(1799.19, -2364.49), Vector2(1813.33, -2355.02), Vector2(1839.0, -2373.55)],
	"kaweczynska_west_north": [Vector2(1899.6, -2468.12)],
	"kaweczynska_depot_front": [Vector2(2003.69, -2463.01)],
	"radzyminska_east_folwarczna": [Vector2(1831.34, -2469.66)],
	"radzyminska_wolominska": [Vector2(1889.09, -2607.62)],
}


func _find_n16_streets() -> void:
	for key: String in N16_PLOTS:
		var outlines: Array[PackedVector2Array] = []
		for plot: Array in N16_PLOTS[key]:
			var outline := _outline_at(plot[0])
			if outline.size() < 3 or outline in outlines:
				break
			outlines.append(outline)
		if outlines.size() != N16_PLOTS[key].size():
			continue
		for centre: Vector2 in N16_COURT_CUTS.get(key, []):
			outlines.append(_square(centre, 0.32))
		if key == "kaweczynska_depot_front":
			outlines.append(_pts(N16_DEPOT_GABLE))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


## The street is built as whole ranges. Court cuts only select the old runs.
func _build_n16_street(site: Dictionary) -> void:
	_mode = M_STONE
	var key: String = site["key"]
	var plots: Array = N16_PLOTS[key]
	for i in plots.size():
		var plot: Array = plots[i]
		var outline: PackedVector2Array = site["zone"][i]
		var fronts: Array = N16_FRONTS[key].get(i, [])
		var stacks: bool = i in N16_RIDGE_STACKS.get(key, [])
		_g = _ground_under(outline)
		var ranges: Array = plot[5] if plot.size() > 5 else []
		var collision_ring := _pts(ranges[0][2]) if ranges.size() == 1 else outline
		_collide(_simplify(collision_ring, 0.25))
		if ranges.is_empty():
			var ring := _n16_wall_plan(outline)
			_n16_dress_range(ring, plot[1], plot[3], fronts, 0)
			_n16_range(ring, plot[1], plot[2], plot[3], plot[4], false, stacks)
		else:
			for j in ranges.size():
				var piece: Array = ranges[j]
				var ring := _n16_wall_plan(_pts(piece[2]))
				_n16_dress_range(ring, piece[0], plot[3], fronts, j)
				_n16_range(ring, piece[0], piece[1], plot[3], plot[4], piece[3], stacks and j == 0)
		if plot.size() > 6:
			for j in plot[6].size():
				var step: Array = plot[6][j]
				var deck := kit_ccw(_pts(step[3]))
				_n16_dress_range(deck, step[1], plot[3], fronts, j + maxi(1, ranges.size()), step[0])
				_prism(deck, _g + float(step[0]), _g + float(step[1]), plot[3], step[2])
	if key == "kaweczynska_depot_front":
		_n16_depot_hall(_pts(N16_DEPOT_GABLE))


## The slight party-wall clearance keeps adjoining ranges from sharing a face.
func _n16_wall_plan(outline: PackedVector2Array) -> PackedVector2Array:
	return kit_ccw(_ring_out(_simplify(outline, 0.30), -0.07))


func _n16_range(ring: PackedVector2Array, height: float, rise: float, wall: Color,
		roof: Color, mansard := false, stacks := false) -> void:
	var eave := _g + height
	_prism(ring, _g - 0.85, eave, wall, roof if rise <= 0.0 else Color.TRANSPARENT)
	if rise <= 0.0:
		return
	var direction := Vector2.ZERO
	for i in ring.size():
		var edge := ring[(i + 1) % ring.size()] - ring[i]
		if edge.length_squared() > direction.length_squared():
			direction = edge
	var along := direction.normalized()
	var across := Vector2(-along.y, along.x)
	var convex := Geometry2D.convex_hull(ring).size() == ring.size() + 1
	if stacks:
		var ridge_centre := _centre(ring) if convex else _box_of([ring]).get_center()
		for sign_side in [-1.0, 1.0]:
			var at := ridge_centre + along * float(sign_side) * minf(7.0, direction.length() * 0.20)
			if Geometry2D.is_point_in_polygon(at, ring):
				kit_front(at, at + along)
				kit_chimney(0.0, 0.0, eave + rise - 0.85, 1.93, wall.darkened(0.28), 0.88)
	if not convex:
		_n16_gable(ring, along, across, eave, rise, wall, roof)
		return
	var centre := _centre(ring)
	var ridge := PackedVector2Array()
	var shoulder := PackedVector2Array()
	for p: Vector2 in ring:
		var offset := p - centre
		var u := along * offset.dot(along)
		var v := across * offset.dot(across)
		ridge.append(centre + 0.78 * u + 0.07 * v)
		if mansard:
			shoulder.append(centre + 0.92 * u + 0.66 * v)
	if mansard:
		var shoulder_y := eave + rise * 0.68
		_frustum(ring, eave, shoulder, shoulder_y, roof)
		_frustum(shoulder, shoulder_y, ridge, eave + rise, roof.lightened(0.07), roof)
	else:
		_frustum(ring, eave, ridge, eave + rise, roof, roof)


## A ridge over a bent plan. Clipping both slopes to the building keeps recesses open.
func _n16_gable(ring: PackedVector2Array, along: Vector2, across: Vector2, eave: float,
		rise: float, wall: Color, roof: Color) -> void:
	var centre := _box_of([ring]).get_center()
	var span := _box_of([ring]).size.length()
	var roof_uv := Vector2(-1.0, -1.0)
	for side: float in [-1.0, 1.0]:
		var out := across * side
		var edge := 0.0
		for p: Vector2 in ring:
			edge = maxf(edge, (p - centre).dot(out))
		if edge < 0.1:
			continue
		var half := PackedVector2Array([centre - along * span, centre + along * span,
			centre + (along + out) * span, centre + (-along + out) * span])
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(ring, half):
			var plane := kit_ccw(_simplify(piece, 0.035))
			var points := PackedVector3Array()
			for p: Vector2 in plane:
				var height := rise * (1.0 - clampf((p - centre).dot(out) / edge, 0.0, 1.0))
				points.append(Vector3(p.x, eave + height, p.y))
			var roof_normal := Vector3(out.x * rise / edge, 1.0, out.y * rise / edge).normalized()
			var triangles := Geometry2D.triangulate_polygon(plane)
			for i in range(0, triangles.size(), 3):
				_tri(points[triangles[i]], points[triangles[i + 1]], points[triangles[i + 2]],
					roof_normal, roof, roof_uv, roof_uv, roof_uv, eave + rise - _g)
			for i in plane.size():
				var j := (i + 1) % plane.size()
				if absf((plane[i] - centre).dot(out)) < 0.02 and absf((plane[j] - centre).dot(out)) < 0.02:
					continue
				var a := Vector3(plane[i].x, eave, plane[i].y)
				var b := Vector3(plane[j].x, eave, plane[j].y)
				var normal := _out(plane, plane[i], plane[j])
				var wall_normal := Vector3(normal.x, 0.0, normal.y)
				if points[i].y - eave > 0.025:
					_tri(a, b, points[i], wall_normal, wall, roof_uv, roof_uv, roof_uv, eave + rise - _g)
				if points[j].y - eave > 0.025:
					_tri(points[i], b, points[j], wall_normal, wall, roof_uv, roof_uv, roof_uv, eave + rise - _g)


func _n16_dress_range(ring: PackedVector2Array, height: float, wall: Color, fronts: Array,
		range_id: int, bottom := 0.0) -> void:
	var street_edges: Array = []
	var school := false
	for front: Array in fronts:
		school = school or front[4] == N16Face.SCHOOL
		if front[0] != range_id:
			continue
		var edges: Array = front[1]
		street_edges.append_array(edges)
		_n16_dress_front(ring, height, bottom, wall, edges, front[2], front[3], front[4], front[5])
	# The yards have plainer sashes and open party walls. A roof step gets only its exposed street face.
	if height < 6.0 or bottom > 0.0:
		return
	var rear_edges := []
	for i in ring.size():
		var length := ring[i].distance_to(ring[(i + 1) % ring.size()])
		if i not in street_edges and length >= 8.0:
			rear_edges.append(Vector2(length, i))
	rear_edges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)
	for k in mini(2, rear_edges.size()):
		var i := int(rear_edges[k].y)
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark" if school else "flats_warm", height)
		kit_flat(6.0)
		var rows := []
		var levels := maxi(1, roundi(height / 3.5))
		for floor_index in levels:
			rows.append(_g + (floor_index + 0.43) * height / levels)
		kit_panes(_spread(1.1, width - 1.1, roundi(width / 5.3)), rows, 0.92, 1.22, PAL_GLASS_DARK, 0.05, not school)


## Set out the surveyed rhythm once, then transfer its openings to the actual wall segments.
func _n16_dress_front(ring: PackedVector2Array, height: float, bottom: float, wall: Color,
		edges: Array, rhythm: Array, floors: int, treatment: int, features: Dictionary) -> void:
	var total_width := 0.0
	for i: int in edges:
		total_width += ring[i].distance_to(ring[(i + 1) % ring.size()])
	var spans: Array[float] = []
	for weight: float in rhythm:
		spans.append(absf(weight))
	var centres := kit_rhythm(0.0, total_width, spans)
	var frame: Color = N16_FRAMES[treatment]
	var accent: Color = N16_ACCENTS[treatment]
	var commercial: Dictionary = features.get("shops", {})
	var school := treatment == N16Face.SCHOOL
	var modern := treatment == N16Face.INFILL
	var upper_only := bottom > 0.0
	var ground_height := 0.0 if upper_only else minf(height, minf(4.0, height / (floors + 1.0) + 0.32))
	var storey := (height - bottom - ground_height) / maxf(floors, 1.0)
	var gate: int = features.get("gate", -1)
	var lobby: int = features.get("lobby", -1)
	var stairs: int = features.get("stairs", -1)
	var rails: Array = features.get("rails", [])
	var dormers: Array = features.get("dormers", [])
	var loggia_rail: Rail = features.get("rail", Rail.GLASS)
	var industrial: bool = treatment == N16Face.WORKS or features.get("lamp", false)
	var base_panel := not upper_only and (modern or treatment == N16Face.DEPOT or not commercial.is_empty())
	var cursor := 0.0
	# kit_front_out reverses the counter-clockwise outline, so the edges are read from the other end.
	for part in range(edges.size() - 1, -1, -1):
		var i: int = edges[part]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		# Profile: flats_warm on housing, public_dark on the schools, industrial on the pasta works.
		kit_flat(6.0 if not school else 0.0)
		kit_night("public_dark" if school else ("industrial" if industrial else "flats_warm"), height)
		var edge_margin := minf(width * 0.12, 0.3)
		kit_shade(edge_margin, width - edge_margin, _g + height - 0.13, 0.22, wall)
		if not modern and not upper_only and width > 6.0:
			kit_ledge(edge_margin, width - edge_margin, _g + height - 0.12, 0.12, wall.lightened(0.19))
		if base_panel:
			var base := wall.darkened(0.20)
			if modern and ground_height > 2.0:
				base = accent.darkened(0.37)
			_kquad(edge_margin, width - edge_margin, _g + 0.06, _g + minf(ground_height - 0.25, height - 0.39), 0.035, base)
			if treatment == N16Face.DEPOT:
				for band: float in [0.67, 1.45, 2.23, 3.01]:
					_kquad(edge_margin, width - edge_margin, _g + band, _g + band + 0.055, 0.064, base.darkened(0.16))
			if ground_height < height - 0.6:
				kit_shade(edge_margin, width - edge_margin, _g + ground_height - 0.15, 0.09, wall)
		elif not upper_only and width > 5.0:
			kit_ledge(edge_margin, width - edge_margin, _g - 0.1, 0.38, wall.darkened(0.24))
		var local_bays: Array[int] = []
		var local_spans: Array[float] = []
		var local_weight := 0.0
		for bay in centres.size():
			if centres[bay] >= cursor and centres[bay] < cursor + width:
				local_bays.append(bay)
				local_spans.append(spans[bay])
				local_weight += spans[bay]
		cursor += width
		if local_bays.is_empty():
			continue
		var usable := width - edge_margin * 2.0
		var local_centres := kit_rhythm(edge_margin, width - edge_margin, local_spans)
		for j in local_bays.size():
			var bay := local_bays[j]
			var u := local_centres[j]
			var bay_width := usable * local_spans[j] / local_weight
			var hw := minf(bay_width * (0.35 if modern else 0.28), 1.2)
			var glass := Color("#46525a") if modern or school else PAL_GLASS_DARK
			var has_window: bool = rhythm[bay] > 0.0
			if not upper_only:
				kit_face(0.061 if base_panel else 0.0)
				_n16_street_level(u, bay, bay_width, ground_height, treatment, has_window, features)
				kit_face(0.0)
			for floor_index in floors:
				var floor_y := _g + bottom + ground_height + floor_index * storey
				if bay == stairs:
					# Earlier stairs show a separate tall landing window per floor.
					if not modern:
						kit_stair_strip(u, floor_y + 0.61, floor_y + minf(2.15, storey - 0.48),
							minf(hw, 0.49), frame, N16_CREAM.darkened(0.58))
						if floor_index == 0:
							kit_crown_band(floor_y + 0.87, floor_y + 1.39, N16_CREAM, u - hw * 0.57, u + hw * 0.57)
					continue
				if not has_window:
					continue
				var sill := floor_y + (0.60 if floor_index == 0 else 0.69)
				var pane_h := minf(storey * (0.56 if floor_index == floors - 1 else 0.62), 2.05)
				if modern and rhythm[bay] >= 1.75:
					kit_loggia(u, floor_y + 0.39, minf(storey - 0.87, 2.7), bay_width * 0.42,
						loggia_rail, accent, wall, glass)
				elif bay in rails:
					kit_casement(u, floor_y + 0.20, minf(storey * 0.78, 2.45), hw, frame, glass, Bars.TEE)
					var balcony_hw := minf(bay_width * 0.39, 1.14)
					kit_balcony_run(u - balcony_hw, u + balcony_hw, floor_y + 0.17,
						Rail.SCREEN, accent, wall.darkened(0.13), 0.79)
					kit_face(0.04)
					kit_shade(u - balcony_hw, u + balcony_hw, floor_y - 0.02, 0.21, wall)
					kit_face(0.0)
				elif (treatment == N16Face.DEPOT or treatment == N16Face.PLASTER) and hw >= 0.62:
					kit_tenement_window(u, sill, pane_h - 0.18, hw, frame, wall.darkened(0.19),
						Head.LINTEL if floor_index == 0 else Head.NONE, glass)
				else:
					var bars := Bars.TEE if school or treatment == N16Face.WORKS else Bars.MULLION
					kit_casement(u, sill, pane_h, hw, frame, glass, bars, not modern)
			if bay == stairs and modern:
				kit_stair_strip(u, _g + ground_height + 0.5, _g + height - 0.9,
					minf(hw, 0.46), frame, N16_CREAM.darkened(0.58), storey)
				kit_crown_band(_g + ground_height + 0.77, _g + ground_height + 1.31,
					N16_CREAM, u - minf(hw * 0.57, 0.4), u + minf(hw * 0.57, 0.4))
			if features.get("attic", false) and has_window:
				kit_casement(u, _g + height - 1.25, 0.41, 0.28, frame, glass, Bars.NONE, false)
			if bay in dormers:
				var body := Color("#55515b")
				var y := _g + height
				_frustum(_rect(u, -1.24, 0.74, 0.80), y + 0.26, _rect(u, -1.26, 0.70, 0.76),
					y + 2.14, body, body.darkened(0.12))
				kit_face(-0.48)
				kit_casement(u, y + 0.73, 1.13, 0.52, frame.darkened(0.17), PAL_GLASS_DARK, Bars.MULLION, false)
				kit_face(0.0)


func _n16_street_level(u: float, bay: int, bay_width: float, height: float, treatment: int,
		has_window: bool, features: Dictionary) -> void:
	var frame: Color = N16_FRAMES[treatment]
	var accent: Color = N16_ACCENTS[treatment]
	var glass := Color("#46525a") if treatment == N16Face.INFILL else PAL_GLASS_DARK
	var gate: int = features.get("gate", -1)
	var lobby: int = features.get("lobby", -1)
	var shops: Dictionary = features.get("shops", {})
	var hw := minf(bay_width * 0.39, 1.95)
	if bay == gate:
		var arched: bool = features.get("arch", false)
		var gate_hw: float = features.get("gate_width", hw)
		var spring := minf(height - (gate_hw + 0.51 if arched else 0.6), 2.85)
		kit_gateway(u, _g + 0.04, spring, gate_hw, accent, arched)
		if bay == lobby:
			kit_crown_band(_g + spring - 0.34, _g + spring - 0.09, N16_AMBER, u - gate_hw * 0.5, u + gate_hw * 0.5)
		if features.get("lamp", false):
			kit_edge_line(Vector2(u - 0.82, _g + spring - 0.22), Vector2(u + 0.82, _g + spring - 0.22),
				Color("#ffbd73"), 0.20)
	elif bay == lobby:
		var door_hw := minf(hw, 1.04)
		kit_gateway(u, _g + 0.05, minf(height - 0.57, 2.8), door_hw + 0.15, accent, false)
		kit_lobby(u - door_hw, u + door_hw, minf(height - 0.82, 2.55),
			N16_CREAM if treatment == N16Face.SCHOOL else N16_AMBER, treatment == N16Face.SCHOOL)
	elif bay in shops:
		var head := _g + height - 0.99
		kit_shopfront(u, _g + 0.15, head, hw, frame.darkened(0.29), glass, accent.darkened(0.2))
		var word: String = shops[bay]
		if not word.is_empty():
			var pixel := minf(0.083, hw * 1.8 / PixelFont.width(word))
			var x0 := u - PixelFont.width(word) * pixel * 0.5
			PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
				var left := x0 + x * pixel
				var top := head + 0.59 - (row - PixelFont.BODY) * pixel
				_kquad(left, left + pixel, top - pixel, top, _face + 0.06, Color("#f2e1bd"))
			)
	elif has_window and height > 2.45:
		var sill := _g + (0.81 if treatment == N16Face.WORKS or treatment == N16Face.SCHOOL else 0.66)
		var pane_h := minf(2.03, height - 1.22)
		var sash_hw := minf(bay_width * 0.27, 1.07)
		if treatment == N16Face.SCHOOL:
			# The whole classroom front is closed late. The entrance has its own closing schedule.
			var top := sill + pane_h
			_kquad(u - sash_hw - 0.08, u + sash_hw + 0.08, sill - 0.08, top + 0.08, _face + 0.035, frame)
			kit_panes([u], [sill], 2.0 * sash_hw, pane_h, glass, 0.067, false)
			kit_face(_face + 0.073)
			kit_shade(u - sash_hw, u + sash_hw, top, 0.12, glass)
			var transom := sill + pane_h * 0.65
			_kquad(u - sash_hw, u + sash_hw, transom - 0.03, transom + 0.03, _face + 0.03, frame)
			_kquad(u - 0.03, u + 0.03, sill, transom - 0.03, _face + 0.03, frame)
			kit_face(_face - 0.073)
		else:
			kit_casement(u, sill, pane_h, sash_hw, frame, glass, Bars.TEE, true)


func _n16_depot_hall(outline: PackedVector2Array) -> void:
	var ring := kit_ccw(outline)
	var wall := Color("#93634d")
	var roof := Color("#65666d")
	_g = _ground_under(ring)
	var eave := _g + 7.7
	_prism(ring, _g - 0.85, eave, wall, Color.TRANSPARENT)
	var a := ring[0]
	var b := ring[3]
	var across := (b - a).normalized()
	var along := Vector2(-across.y, across.x)
	_n16_gable(ring, along, across, eave, 3.2, wall, roof)
	var width := kit_front_out(a, b, _out(ring, b, a))
	kit_night("industrial", 10.9)
	kit_shade(0.3, width - 0.3, eave - 0.08, 0.26, wall)
	for u: float in kit_rhythm(1.0, width - 1.0, [1, 1, -0.65, 1, 1, 1, 1, 1]):
		kit_gateway(u, _g + 0.08, 4.3, 1.72, wall.darkened(0.23), false)
		kit_casement(u, _g + 5.35, 1.34, 1.42, Color("#4f534f"), PAL_GLASS_DARK, Bars.THIRDS, false)


# --- Jagiellońska and the west end of Białostocka (N17) --------------------------

const JAGIELLONSKA_OUTLINES := {
	"jagiellonska_lyceum": [Vector2(641.5, -2169.5), Vector2(701.3, -2222.9), Vector2(666.9, -2129.4)],
	"jagiellonska_tenements_west": [Vector2(588.5, -2121.5), Vector2(600.2, -2107.4),
		Vector2(621.1, -2094.4), Vector2(639.4, -2071.0)],
	"jagiellonska_tenements_east": [Vector2(658.5, -2114.5), Vector2(668.1, -2094.3),
		Vector2(703.8, -2088.0), Vector2(703.0, -2062.2), Vector2(672.8, -2116.0),
		Vector2(691.0, -2109.5), Vector2(703.1, -2116.5)],
	"jagiellonska_plebania": [Vector2(554.3, -2285.1)],
	"jagiellonska_praga_i": [Vector2(508.1, -2321.7), Vector2(461.9, -2394.0),
		Vector2(502.7, -2387.2), Vector2(473.1, -2432.4), Vector2(407.6, -2479.5)],
	"bialostocka_west": [Vector2(920.7, -2183.8), Vector2(944.1, -2192.8),
		Vector2(946.9, -2177.2), Vector2(961.4, -2210.5)],
	"bialostocka_school": [Vector2(1046.8, -2213.0), Vector2(1008.9, -2212.5),
		Vector2(1008.5, -2240.9), Vector2(1019.2, -2238.6)],
}
# The vertex means and LoD2 bounds centres of the two concave corner shells fall in their courts.
const JAGIELLONSKA_COURT_CUTS := {
	"jagiellonska_lyceum": [Vector2(643.8, -2167.9), Vector2(649.66, -2168.55)],
	"jagiellonska_tenements_west": [Vector2(586.4, -2124.9), Vector2(583.79, -2130.66)],
}
const JAGIELLONSKA_AXIS := Vector2(0.606, 0.795)
const JAGIELLONSKA_ASPHALT := Color("#5f636c")
const JAGIELLONSKA_ZINC := Color("#85858a")


enum JagiellonskaFront { PLAIN, DRESSED, ESTATE, LYCEUM, PUBLIC }

const JAGIELLONSKA_GLASS := Color("#56626a")
const JAGIELLONSKA_SHOP_GLASS := Color("#665e53")
const JAGIELLONSKA_ENTRY_GLASS := Color("#8a7154")
const JAGIELLONSKA_IVORY := Color("#eee8dc")


## Dress the actual shell edges. A front gives its measured bay rhythm, upper floor count,
## ground floor height and the ground/balcony details. Yard rhythms follow only the exposed edges.
func _jagiellonska_facades(ring: PackedVector2Array, height: float, wall: Color, accent: Color,
		style: int, fronts: Dictionary, yards: Array = [], frame := JAGIELLONSKA_IVORY) -> void:
	var origin := _o
	var axis := _a
	var public := style in [JagiellonskaFront.LYCEUM, JagiellonskaFront.PUBLIC]
	var profile := "public_dark" if public else ("panel_estate" if style == JagiellonskaFront.ESTATE else "flats_warm")
	for edge: int in fronts:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night(profile, height)
		if not public:
			kit_flat(5.8) # Profile: flats_warm / panel_estate.
		_jagiellonska_street(width, height, wall, accent, frame, style, fronts[edge])
	for edge: int in yards:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		if width < 3.0:
			continue
		kit_night(profile, height)
		if not public:
			kit_flat(5.8) # Profile: flats_warm / panel_estate.
		var rows: Array[float] = []
		var n := roundi(height / (3.7 if public else 3.25))
		for i in n:
			rows.append(_g + 1.05 + i * (height - 0.6) / n)
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.45))), rows,
				0.94, 1.42, JAGIELLONSKA_GLASS, 0.065, not public)
	kit_front(origin, origin + axis)


func _jagiellonska_street(width: float, height: float, wall: Color, accent: Color,
		frame: Color, style: int, front: Array) -> void:
	var rhythm: Array = front[0]
	var floor_count: int = front[1]
	var base: float = front[2]
	var detail: Dictionary = front[3] if front.size() > 3 else {}
	var verge := minf(width * 0.035, 0.52)
	var centres := kit_rhythm(verge, width - verge, rhythm)
	var weight := 0.0
	for value: float in rhythm:
		weight += absf(value)
	var bay := (width - 2.0 * verge) / weight
	var slots: Array[float] = []
	for value: float in rhythm:
		if value > 0.0:
			slots.append(value * bay)
	var step := (height - base - 0.52) / floor_count
	var lyceum := style == JagiellonskaFront.LYCEUM
	var public := lyceum or style == JagiellonskaFront.PUBLIC
	var estate := style == JagiellonskaFront.ESTATE
	var dressed := style == JagiellonskaFront.DRESSED
	var base_colour := wall.lerp(accent, 0.55)
	if lyceum:
		base_colour = Color("#aaa297")
		_kquad(0.13, width - 0.13, _g - 0.12, _g + 1.17, 0.026, base_colour)
	else:
		_kquad(0.12, width - 0.12, _g - 0.12, _g + base - 0.03, 0.026, base_colour)
	if estate:
		kit_joints(0.16, width - 0.16, _g + base, _g + height - 0.16, bay * 2.0, step, wall)
	kit_face(0.026)
	kit_shade(0.20, width - 0.20, _g + height - 0.12, 0.32, wall)
	if dressed or lyceum:
		kit_ledge(0.22, width - 0.22, _g + height - 0.29, 0.20, accent, 0.18)
		kit_ledge(0.25, width - 0.25, _g + base + 0.02, 0.12, accent, 0.12)

	var balconies: Array = detail.get("bal", [])
	var panels: Array = detail.get("panels", [])
	for i in centres.size():
		var half := minf(float(detail.get("window", 0.78)), slots[i] * (0.34 if lyceum else 0.30))
		var u: float = centres[i]
		if i in panels:
			_kquad(u - slots[i] * 0.43, u + slots[i] * 0.43, _g + base, _g + height - 0.36, 0.026,
					Color("#ba965f"))
		for row in floor_count:
			var sill := _g + base + step * row + minf(0.61, step * 0.21)
			if public:
				# Keep classroom glass above the public profile's ground-floor light band.
				sill = maxf(sill, _g + 4.56)
			var balcony := i in balconies and row < int(detail.get("bal_rows", floor_count))
			var pane_height := minf(float(detail.get("tall", 2.03 if dressed or lyceum else 1.62)),
					step - (0.94 if dressed or lyceum else 0.48))
			if estate and balcony:
				kit_loggia(u, sill - 0.32, pane_height + 0.52, minf(slots[i] * 0.43, 1.55),
						Rail.SOLID, accent, wall, JAGIELLONSKA_GLASS)
				continue
			if balcony:
				sill -= 0.32
				pane_height += 0.26
			if lyceum or dressed and row == 0:
				var head := Head.HOOD if dressed and detail.get("hood", false) else Head.LINTEL
				kit_tenement_window(u, sill, pane_height, half, frame, accent, head, JAGIELLONSKA_GLASS, Bars.TEE)
			else:
				var bars := Bars.NONE if estate else (Bars.CROSS if dressed else Bars.MULLION)
				kit_casement(u, sill, pane_height, half, frame, JAGIELLONSKA_GLASS, bars, dressed)
			if balcony:
				var rail := Rail.SOLID if i in panels else Rail.SCREEN
				var wing := minf(slots[i] * 0.44, 1.15)
				kit_balcony_run(u - wing, u + wing, sill - 0.17, rail, accent, wall.darkened(0.11), 0.79)
	_jagiellonska_ground(width, base, height, centres, slots, frame, accent, style, detail)


func _jagiellonska_ground(width: float, base: float, height: float, centres: Array, slots: Array,
		frame: Color, accent: Color, style: int, detail: Dictionary) -> void:
	var doors: Array = detail.get("doors", [])
	var shops: Array = detail.get("shops", [])
	var lobby := int(detail.get("lobby", -1))
	var lyceum := style == JagiellonskaFront.LYCEUM
	var public := lyceum or style == JagiellonskaFront.PUBLIC
	for i in centres.size():
		var u: float = centres[i]
		var slot: float = slots[i]
		if i in shops:
			kit_shopfront(u, _g + 0.12, _g + base - 0.76, slot * 0.43, accent.darkened(0.25),
					JAGIELLONSKA_SHOP_GLASS, accent, Color("#63564b") if i == int(shops[0]) else Color.TRANSPARENT)
		elif i in doors or i == lobby:
			var half := minf(slot * 0.34, 1.24)
			var arched: bool = detail.get("arched", style in [JagiellonskaFront.DRESSED, JagiellonskaFront.LYCEUM])
			var spring := minf(2.70, base - (half + 0.46 if arched else 0.54))
			kit_gateway(u, _g + 0.07, spring, half, accent, arched)
			if i == lobby:
				kit_lobby(u - half * 0.76, u + half * 0.76, spring - 0.16, JAGIELLONSKA_ENTRY_GLASS,
						detail.get("closes", true))
		elif not detail.get("blind_base", false):
			var tall := minf(base - 1.23, float(detail.get("base_tall", 1.63)))
			var sill := _g + (1.22 if lyceum else 0.83)
			var half := minf(0.78, slot * 0.30)
			if public:
				kit_lesenes(u - half, u + half, sill - 0.07, sill + tall + 0.07, 1, frame, 2.0 * half + 0.14)
				kit_panes([u - half * 0.5, u + half * 0.5], [sill], half - 0.032, tall,
						JAGIELLONSKA_GLASS, 0.105, false)
			else:
				kit_casement(u, sill, tall, half, frame, JAGIELLONSKA_GLASS, Bars.MULLION, false)
	for fraction: float in detail.get("stairs", []):
		var u := width * fraction
		kit_stair_strip(u, _g + base + 0.40, _g + height - 0.76, 0.26, frame, Color("#756954"), 3.0)
		# A single warm landing stays on when the other stair panes cycle.
		kit_crown_band(_g + base + 0.76, _g + base + 1.08, JAGIELLONSKA_ENTRY_GLASS, u - 0.23, u + 0.23)


func _find_jagiellonska() -> void:
	for key: String in JAGIELLONSKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in JAGIELLONSKA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != JAGIELLONSKA_OUTLINES[key].size():
			continue
		var zones := outlines.duplicate()
		for at: Vector2 in JAGIELLONSKA_COURT_CUTS.get(key, []):
			zones.append(_square(at, 0.7))
		_add_site(key, zones)
		sites[-1]["quiet"] = true


func _build_jagiellonska(site: Dictionary) -> void:
	var outlines: Array = site["zone"]
	_mode = M_STONE
	match site["key"]:
		"jagiellonska_lyceum":
			_jagiellonska_lyceum(outlines)
		"jagiellonska_tenements_west":
			_jagiellonska_west(outlines)
		"jagiellonska_tenements_east":
			_jagiellonska_east(outlines)
		"jagiellonska_plebania":
			_jagiellonska_plebania(outlines[0])
		"jagiellonska_praga_i":
			_jagiellonska_praga_i(outlines)
		"bialostocka_west":
			_jagiellonska_bialostocka(outlines)
		"bialostocka_school":
			_jagiellonska_bialostocka_school(outlines)


## A roof range whose first side follows the ridge. The narrow crest permits unequal
## end hips and trapezoidal plans without a zero-area top.
func _jagiellonska_range(plan: Array, eave: float, rise: float, wall: Color, roof: Color,
		hip := 0.58) -> PackedVector2Array:
	var ring := _lpoly(plan)
	var crest := PackedVector2Array()
	var a: Vector2 = ring[0]
	var b: Vector2 = ring[1]
	var c: Vector2 = ring[2]
	var d: Vector2 = ring[3]
	var inset := minf(0.43, hip * (a.distance_to(d) + b.distance_to(c)) * 0.25 / a.distance_to(b))
	var left := a.lerp(d, 0.48)
	var right := b.lerp(c, 0.48)
	crest.append(left.lerp(right, inset))
	crest.append(right.lerp(left, inset))
	left = a.lerp(d, 0.52)
	right = b.lerp(c, 0.52)
	crest.append(right.lerp(left, inset))
	crest.append(left.lerp(right, inset))
	_prism(ring, _g - 1.2, _g + eave, wall, Color.TRANSPARENT)
	_frustum(ring, _g + eave, crest, _g + eave + rise, roof, roof)
	_collide(ring)
	return ring


func _jagiellonska_deck(outline: PackedVector2Array, height: float, wall: Color,
		roof: Color) -> PackedVector2Array:
	var ring := _simplify(outline, 0.26)
	_prism(ring, _g - 1.2, _g + height, wall, roof)
	_collide(ring)
	return ring


func _jagiellonska_lyceum(outlines: Array) -> void:
	var origin := Vector2(609.0, -2174.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var brick := Color("#9b6248")
	var plaster := Color("#b89170")
	var stone := Color("#d5c8b2")
	var slate := Color("#575b62")
	var pavilion := _jagiellonska_range([[3.4, 2.8], [30.6, 3.9], [30.9, -16.2], [4.0, -12.1]],
		17.7, 7.2, brick, slate, 0.92)
	_jagiellonska_facades(pavilion, 17.7, brick, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1.12, 1, 1.35, 1, 1.12, 1], 3, 4.28, {"lobby": 3, "tall": 2.48}],
		3: [[1.15, 1, 1.15], 3, 4.28, {"tall": 2.48}],
	}, [2])
	# The court is open between the arms. The avenue wing turns under the pavilion's hip.
	var avenue_wall := brick.lightened(0.13)
	var avenue := _jagiellonska_range([[8.8, -12.2], [7.2, -82.3], [26.4, -81.5], [23.4, -19.9]],
		15.4, 3.9, avenue_wall, slate, 0.75)
	_jagiellonska_facades(avenue, 15.4, avenue_wall, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1], 3, 3.80],
	}, [2])
	var street := _jagiellonska_range([[30.7, 2.6], [65.6, 4.0], [66.35, -12.5], [31.15, -12.75]],
		14.9, 3.6, plaster, slate.lightened(0.10))
	_jagiellonska_facades(street, 14.9, plaster, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1, 1, 1, -0.6, 1, 1, 1, 1], 3, 3.65],
	}, [2])
	var end_wall := Color("#c8ad96")
	var end := _jagiellonska_range([[7.4, -82.45], [9.15, -114.4], [26.1, -113.65], [24.5, -81.9]],
		15.1, 3.9, end_wall, Color("#876758"))
	_jagiellonska_facades(end, 15.1, end_wall, stone.darkened(0.09), JagiellonskaFront.PUBLIC, {
		0: [[1, 1, 1, -0.55, 1, 1, 1, 1, 1], 3, 3.65],
	}, [2])
	var court := _jagiellonska_range([[66.28, -10.75], [67.75, -31.65], [73.8, -31.5], [72.75, -10.75]],
		8.8, 2.0, plaster.darkened(0.12), slate)
	_jagiellonska_facades(court, 8.8, plaster, stone, JagiellonskaFront.PUBLIC, {}, [0])
	for v: float in [-27.0, -38.0, -49.0, -60.0, -71.0, -77.0]:
		_lbox(16.8, v, 0.51, 0.42, _g + 18.15, _g + 20.2, brick)


func _jagiellonska_west(outlines: Array) -> void:
	var origin := Vector2(557.0, -2158.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	var corner := Color("#beb29c")
	var trim := Color("#7c7368")
	_g = _ground_under(outlines[0])
	var street := _jagiellonska_range([[20.9, -23.1], [55.8, -23.1], [55.0, -9.6], [20.5, -9.8]],
		23.6, 2.3, corner, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(street, 23.6, corner, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1, 1.2, 1, 1, -0.60, 1.2, 1, 1, 1], 6, 3.56,
			{"bal": [1, 4, 7], "bal_rows": 5, "panels": [1, 4, 7], "shops": [0, 2, 8],
			"doors": [4], "stairs": [0.55]}],
	}, [2])
	var end_wall := corner.lightened(0.10)
	var end := _jagiellonska_range([[20.6, -9.7], [19.2, 14.0], [32.7, 14.1], [33.9, -9.7]],
		23.4, 1.8, end_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(end, 23.4, end_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1, 1, -0.7, 1, 1, 1.15, 1, 1], 6, 3.55, {"doors": [3], "window": 0.69}],
	}, [1, 2])
	var inner := _jagiellonska_range([[49.95, -9.55], [48.15, 14.3], [53.7, 14.4], [54.95, -9.55]],
		21.0, 1.2, corner.darkened(0.10), JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(inner, 21.0, corner, trim, JagiellonskaFront.PLAIN, {}, [0])
	_g = _ground_under(outlines[1])
	_jagiellonska_ahrens_shell()
	_g = _ground_under(outlines[2])
	var sand := Color("#a59885")
	var no25 := _jagiellonska_range([[78.65, -22.96], [103.0, -22.9], [102.55, -10.48], [78.16, -10.5]],
		12.1, 3.8, sand, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no25, 12.1, sand, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.2, 1, 1, 1.1, 1], 2, 3.8, {"doors": [3], "bal": [1, 5], "bal_rows": 1}],
	}, [2])
	_g = _ground_under(outlines[3])
	var office := Color("#c9c0ac")
	var no23 := _jagiellonska_range([[107.76, -21.14], [127.3, -21.23], [127.07, -9.26], [107.6, -9.16]],
		8.0, 2.0, office, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no23, 8.0, office, trim, JagiellonskaFront.PUBLIC, {
		0: [[1, 1, 1.2, 1, 1], 1, 3.7, {"doors": [2]}],
		1: [[1, 1.1, 1], 1, 3.7],
	}, [2, 3])


func _jagiellonska_east(outlines: Array) -> void:
	var origin := Vector2(609.0, -2174.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var trim := Color("#867c6d")
	var tall_plaster := Color("#ccc0a6")
	var no36 := _jagiellonska_range([[65.83, 4.05], [88.43, 4.35], [89.12, -8.94], [66.6, -11.18]],
		21.0, 4.0, tall_plaster, Color("#796d62"))
	_jagiellonska_facades(no36, 21.0, tall_plaster, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1.14, 1, 1.20, -0.55, 1, 1.14, 1], 5, 3.9,
			{"shops": [0, 1, 5, 6], "doors": [3], "bal": [1, 3, 5],
			"bal_rows": 3, "hood": true, "stairs": [0.575]}],
	}, [2])
	_g = _ground_under(outlines[1])
	var low_plaster := Color("#bcae92")
	var no34 := _jagiellonska_deck(outlines[1], 12.7, low_plaster, JAGIELLONSKA_ASPHALT.lightened(0.12))
	_jagiellonska_facades(no34, 12.7, low_plaster, trim, JagiellonskaFront.PLAIN, {
		2: [[1], 2, 3.80, {"shops": [0]}], 4: [[1.35], 2, 3.80, {"doors": [0]}],
		9: [[1, 1], 2, 3.80, {"shops": [0]}], 11: [[1], 2, 3.80],
	}, [0])
	_g = _ground_under(outlines[2])
	var stern := Color("#d0c9b9")
	var no32 := _jagiellonska_range([[111.77, 4.43], [133.33, 4.36], [134.14, -12.95], [112.7, -13.24]],
		16.6, 3.1, stern, JAGIELLONSKA_ZINC.lightened(0.22))
	_jagiellonska_facades(no32, 16.6, stern, trim.lightened(0.14), JagiellonskaFront.DRESSED, {
		0: [[1.18, 1, 1, 1.3, 1, 1, 1.18], 4, 3.95, {"doors": [3], "bal": [0, 2, 4, 6], "bal_rows": 2}],
	}, [])
	var no32_yard := _jagiellonska_deck(_lpoly([[112.7, -13.24], [134.14, -12.95], [135.8, -41.1], [114.28, -41.15]]),
		16.7, stern.darkened(0.07), JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no32_yard, 16.7, stern, trim, JagiellonskaFront.PLAIN, {}, [1, 3])
	var no32_end := _jagiellonska_range([[114.29, -41.24], [115.38, -59.2], [136.94, -57.35], [135.81, -41.19]],
		16.7, 2.5, stern, JAGIELLONSKA_ZINC.lightened(0.14))
	_jagiellonska_facades(no32_end, 16.7, stern, trim, JagiellonskaFront.PLAIN, {}, [0, 1, 2])
	_g = _ground_under(outlines[3])
	var grey := Color("#bcb4a6")
	var no30 := _jagiellonska_range([[133.49, 4.33], [155.35, 4.33], [155.97, -7.85], [134.21, -7.95]],
		16.3, 2.8, grey, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no30, 16.3, grey, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.15, 1.25, 1.15, 1, 1], 4, 3.78,
			{"doors": [3], "bal": [1, 5], "bal_rows": 2}],
	}, [])
	_jagiellonska_deck(_lpoly([[140.01, -8.0], [150.15, -7.95], [150.15, -10.43], [140.02, -10.43]]),
		15.9, Color("#bcb4a6"), JAGIELLONSKA_ZINC)
	_g = _ground_under(outlines[4])
	var court_wall := Color("#b8b0a0")
	var no36_yard := _jagiellonska_range([[82.97, -9.25], [84.46, -33.5], [90.63, -33.16], [89.25, -9.37]],
		19.9, 3.3, court_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no36_yard, 19.9, court_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[5])
	var wing := _jagiellonska_range([[90.75, -33.15], [113.7, -31.96], [113.11, -20.79], [90.05, -22.07]],
		21.0, 3.2, court_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(wing, 21.0, court_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[6])
	_jagiellonska_deck(outlines[6], 12.5, Color("#a49a89"), JAGIELLONSKA_ASPHALT)


func _jagiellonska_plebania(outline: PackedVector2Array) -> void:
	var origin := Vector2(526.0, -2305.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outline)
	var sand := Color("#d3be98")
	var ochre := Color("#a78352")
	var tile := Color("#a35a52")
	var stone := Color("#aa7b55")
	var front := _jagiellonska_range([[16.35, 11.04], [46.32, 11.15], [46.46, 0.28], [16.53, 0.37]],
		8.5, 4.7, sand, ochre, 0.95)
	_jagiellonska_facades(front, 8.5, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1.1, 1, 1, 1.25, 1, 1, 1.1], 1, 3.9, {"tall": 2.45, "base_tall": 2.12, "hood": true}],
		1: [[1.12, 1, 1.10], 1, 3.9, {"tall": 2.45, "base_tall": 2.12, "hood": true}],
		3: [[1, 1.13, 1], 1, 3.9, {"tall": 2.45, "hood": true}],
	}, [2])
	var return_wall := _jagiellonska_range([[46.5, 0.26], [46.55, -14.9], [36.02, -14.75], [36.03, 0.27]],
		8.5, 4.0, sand, ochre, 0.7)
	_jagiellonska_facades(return_wall, 8.5, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1, 1.2, 1, 1.2], 1, 3.9, {"lobby": 2, "closes": false, "tall": 2.35}],
	}, [2])
	var court := _jagiellonska_range([[16.55, 0.27], [16.8, -20.62], [26.63, -20.36], [26.55, 0.27]],
		7.9, 3.9, sand.darkened(0.06), tile)
	_jagiellonska_facades(court, 7.9, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.2, 1, 1], 1, 3.70, {"doors": [2]}],
	}, [1, 2])
	var rear := _jagiellonska_range([[36.04, -14.85], [34.48, -36.82], [47.59, -36.62], [46.53, -14.88]],
		8.4, 4.4, sand, tile)
	_jagiellonska_facades(rear, 8.4, sand, stone, JagiellonskaFront.PLAIN, {
		2: [[1, 1.1, 1], 1, 3.70],
	}, [0, 1])
	var bay := _lpoly([[33.66, 0.20], [36.0, 0.20], [36.0, -7.18], [33.82, -7.18],
		[33.58, -4.26], [32.05, -3.7], [31.73, -2.2], [32.3, -0.86]])
	_jagiellonska_deck(bay, 8.4, sand, ochre)
	_pyramid(bay, _g + 8.42, _g + 11.4, ochre)


func _jagiellonska_praga_i(outlines: Array) -> void:
	var origin := Vector2(387.0, -2500.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var tower := Color("#d5d5d0")
	var core := _jagiellonska_deck(outlines[0], 36.8, tower, JAGIELLONSKA_ASPHALT)
	_lbox(215.3, 9.8, 4.3, 2.3, _g + 36.78, _g + 40.2, tower,
		M_STONE, JAGIELLONSKA_ASPHALT.lightened(0.17))
	var trim := Color("#797571")
	_jagiellonska_facades(core, 36.8, tower, trim, JagiellonskaFront.ESTATE, {
		13: [[1.25, 1.25, -0.65, 1], 10, 3.42, {"bal": [0, 1], "stairs": [0.68], "doors": [2]}],
		9: [[-1.3, 1, -0.55], 10, 3.42, {"doors": [0]}],
		0: [[1, 1.2], 10, 3.42, {"bal": [0, 1]}],
		2: [[1, 1.2], 10, 3.42, {"bal": [0, 1]}],
		6: [[1, 1, 1.2], 10, 3.42, {"bal": [1, 2]}],
	}, [3, 5])
	_g = _ground_under(outlines[1])
	var slab := Color("#c1b8a3")
	var no44 := _jagiellonska_deck(outlines[1], 14.8, slab, JAGIELLONSKA_ASPHALT)
	var module := [1.25, 1, 1, -0.55, 1, 1.25, 1, 1]
	_jagiellonska_facades(no44, 14.8, slab, trim, JagiellonskaFront.ESTATE, {
		38: [module + module + module + module, 3, 3.42,
			{"bal": [0, 4, 7, 11, 14, 18, 21, 25], "window": 1.15,
			"doors": [3, 10, 17, 24], "stairs": [0.108, 0.358, 0.608, 0.858]}],
		0: [[1, -1.15], 3, 3.42], 37: [[-1.1, 1], 3, 3.42],
	}, [3, 5, 7, 12, 14, 16, 21, 23, 26, 30, 32, 34])
	for i in 16:
		var u := 69.0 + 8.05 * i
		var v := lerpf(13.4, 2.2, float(i) / 15.0)
		_lbox(u, v, 0.6, 0.45, _g + 14.78, _g + 15.45, Color("#928e87"))
	for i in range(2, 5):
		_g = _ground_under(outlines[i])
		var height := 10.7 if i == 4 else 14.0
		var plaster := Color("#bd9a87") if i == 4 else Color("#c5bdad")
		var block := _jagiellonska_deck(outlines[i], height, plaster, JAGIELLONSKA_ASPHALT)
		if i == 4:
			_jagiellonska_facades(block, height, plaster, trim, JagiellonskaFront.ESTATE, {
				18: [[1, 1.25, 1, -0.6, 1, 1, 1.25, 1, -0.6, 1, 1.25, 1, 1], 2, 3.2,
					{"bal": [1, 5, 8], "doors": [3, 7], "window": 0.93}],
				0: [[1, 1.15], 2, 3.2],
			}, [1, 3, 5, 10, 12, 14])
		else:
			_jagiellonska_facades(block, height, plaster, trim, JagiellonskaFront.ESTATE, {
				7: [[1, 1, 1.2, -0.6, 1.2, 1, 1], 3, 3.25, {"bal": [1, 4], "doors": [3]}],
			}, [3, 4])


func _jagiellonska_bialostocka(outlines: Array) -> void:
	var origin := Vector2(909.0, -2183.0)
	kit_front(origin, origin + Vector2(0.813, -0.582))
	_g = _ground_under(outlines[0])
	var old_wall := Color("#b5ac9e")
	var rear_brick := Color("#8f6e5c")
	var trim := Color("#847365")
	var no4 := _jagiellonska_range([[-0.74, 2.05], [23.1, 2.22], [22.97, 13.35], [-0.98, 13.25]],
		16.0, 3.6, old_wall, JAGIELLONSKA_ASPHALT, 0.42)
	_jagiellonska_facades(no4, 16.0, old_wall, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1.1, 1, 1.35, -0.42, 1, 1.1, 1], 4, 3.65,
			{"doors": [3], "stairs": [0.585], "bal": [0, 2, 4, 6], "bal_rows": 3, "hood": true}],
	}, [2])
	var west_wing := _jagiellonska_range([[-1.02, 13.27], [-1.26, 35.24], [4.55, 35.27], [4.6, 13.33]],
		15.8, 2.9, rear_brick, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(west_wing, 15.8, rear_brick, trim, JagiellonskaFront.PLAIN, {}, [2])
	var east_wing := _jagiellonska_range([[17.51, 13.41], [17.28, 28.05], [22.8, 28.12], [22.92, 13.42]],
		15.8, 2.9, old_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(east_wing, 15.8, old_wall, trim, JagiellonskaFront.PLAIN, {}, [0])
	var back_wing := _jagiellonska_range([[4.61, 27.99], [22.79, 28.13], [22.64, 35.43], [4.57, 35.28]],
		15.8, 2.9, old_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(back_wing, 15.8, old_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[1])
	var no6_wall := Color("#cbc7bb")
	var no6 := _jagiellonska_range([[23.27, 2.24], [46.43, 2.84], [46.13, 15.88], [23.08, 15.74]],
		18.6, 2.4, no6_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no6, 18.6, no6_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1.2, 1, 1, 1.2, 1, 1], 5, 3.65,
			{"doors": [3], "bal": [0, 3, 6], "bal_rows": 4, "window": 0.75}],
	}, [2])
	_g = _ground_under(outlines[2])
	var return_wall := Color("#b6aea2")
	var no6_rear := _jagiellonska_range([[23.08, 18.25], [22.77, 35.43], [28.54, 35.61], [28.77, 18.29]],
		19.2, 1.3, return_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no6_rear, 19.2, return_wall, trim, JagiellonskaFront.PLAIN, {}, [2])
	_g = _ground_under(outlines[3])
	var no8_wall := Color("#c3bcb0")
	var no8 := _jagiellonska_range([[46.53, 2.83], [69.92, 3.24], [69.73, 15.11], [46.26, 14.57]],
		16.0, 1.8, no8_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no8, 16.0, no8_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1.2, 1, 1, 1.2, 1, 1], 4, 3.60, {"doors": [3], "bal": [1, 4], "bal_rows": 4}],
		1: [[1, 1.2, 1], 4, 3.60],
	}, [2])


func _jagiellonska_bialostocka_school(outlines: Array) -> void:
	var origin := Vector2(909.0, -2183.0)
	kit_front(origin, origin + Vector2(0.813, -0.582))
	_g = _ground_under(outlines[0])
	var school := Color("#b1a89a")
	var tile := Color("#a45653")
	var classroom := _jagiellonska_range([[114.9, 23.11], [118.4, 85.97], [134.67, 85.27], [131.0, 22.24]],
		12.1, 5.1, school, tile, 1.2)
	var school_trim := Color("#77716b")
	_jagiellonska_facades(classroom, 12.1, school, school_trim, JagiellonskaFront.PUBLIC, {
		3: [[1, 1.2, 1], 2, 3.86, {"window": 1.04}],
		1: [[1, 1.2, 1], 2, 3.86, {"window": 0.94}],
	}, [0])
	# A cross hip projects towards Brzeska, while the yard slope runs the full length.
	var crossing := _jagiellonska_range([[122.8, 44.62], [133.18, 44.44], [134.24, 62.94], [123.2, 63.17]],
		12.65, 5.35, school, tile, 0.48)
	_jagiellonska_facades(crossing, 12.65, school, school_trim, JagiellonskaFront.PUBLIC, {
		1: [[1, 1.2, 1.3, 1.2, 1], 2, 4.05, {"lobby": 2, "arched": false, "window": 1.02}],
	}, [])
	# The long Brzeska wall has classroom rows either side of the projecting centre.
	var a := classroom[2]
	var b := classroom[3]
	var out := _out(classroom, a, b)
	for span: Vector2 in [Vector2(0, 0.34), Vector2(0.67, 1.0)]:
		var width := kit_front_out(a.lerp(b, span.x), a.lerp(b, span.y), out)
		kit_night("public_dark", 12.1)
		_jagiellonska_street(width, 12.1, school, school_trim, JAGIELLONSKA_IVORY, JagiellonskaFront.PUBLIC,
				[[1, 1, 1, -0.55, 1, 1], 2, 3.86, {"window": 1.02}])
	kit_front(origin, origin + Vector2(0.813, -0.582))
	# The current hall is newer than the orbit capture. Its street annex steps up over the dark base.
	_g = _ground_under(outlines[1])
	var gym_wall := Color("#c7c3b5")
	var hall := _jagiellonska_deck(outlines[1], 11.8, gym_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(hall, 11.8, gym_wall, school_trim, JagiellonskaFront.PUBLIC, {}, [0, 1])
	_g = _ground_under(outlines[2])
	var annex := _simplify(outlines[2], 0.26)
	_prism(annex, _g - 1.2, _g + 2.9, Color("#62605d"), Color.TRANSPARENT)
	_prism(annex, _g + 2.9, _g + 12.6, gym_wall, JAGIELLONSKA_ASPHALT)
	_collide(annex)
	_jagiellonska_facades(annex, 12.6, gym_wall, Color("#62605d"), JagiellonskaFront.PUBLIC, {
		1: [[1.65, 1.65, 1, 0.8, 0.8], 2, 3.05, {"lobby": 3, "window": 1.62, "blind_base": true}],
		2: [[-1.6, 1, 1], 2, 3.05, {"window": 0.75, "blind_base": true}],
	}, [])
	_g = _ground_under(outlines[3])
	_jagiellonska_deck(outlines[3], 3.5, Color("#777773"), JAGIELLONSKA_ASPHALT)


## The Ahrens house in the 3D capture has an exposed interior. The two public
## elevations keep their surviving stonework and the yard walls show bare brick.
func _jagiellonska_ahrens_shell() -> void:
	var origin := _o
	var axis := _a
	var plan := _lpoly([[56.0, -23.2], [78.4, -23.0], [76.95, 14.6], [54.0, 14.4]])
	var eaves := [23.6, 22.1, 22.6, 21.9]
	var street: Array = [1, 1, 1.18, 1.34, 1.18, 1, 1]
	var side: Array = [-2.8, 1, 1, -0.8, 1, 1, -1.3]
	var rear: Array = [1, 1, 1.25, -0.6, 1.25, 1, 1]
	var rhythms: Array = [street, side, rear, []]
	var brick := Color("#a16f59")
	for edge in plan.size():
		var a := plan[edge]
		var b := plan[(edge + 1) % plan.size()]
		var out := _out(plan, a, b)
		var width := kit_front_out(a, b, out)
		var height: float = eaves[edge]
		var outer := Color("#c9c1b1") if edge == 0 else brick
		_jagiellonska_exposed_wall(width, height, outer, brick.darkened(0.26), rhythms[edge], edge == 0)
		if edge == 0:
			var stone := Color("#a79b8a")
			kit_ledge(0.09, width - 0.09, _g + 22.94, 0.31, stone, 0.21)
			kit_ledge(0.12, width - 0.12, _g + 4.16, 0.16, stone, 0.19)
			kit_ledge(0.12, width - 0.12, _g + 12.94, 0.13, stone, 0.16)
			for u: float in kit_rhythm(0.6, width - 0.6, street):
				kit_ledge(u - 0.69, u + 0.69, _g + 7.26, 0.14, stone, 0.17)
	_collide(plan)
	kit_front(origin, origin + axis)


## Lay masonry in courses around empty slots. The interior face and reveals
## give the surviving walls their thickness. Only the narrow wall heads are capped.
func _jagiellonska_exposed_wall(width: float, height: float, outer: Color, inner: Color,
		rhythm: Array, street: bool) -> void:
	var depth := 0.60
	var jamb := Vector3(-_a.x, 0, -_a.y)
	var rows := 6 if street else 5
	var centres := kit_rhythm(0.70, width - 0.70, rhythm)
	var floor_height := (height - 1.25) / rows
	var floor := -1.2
	var hw := 0.61 if street else 0.57
	for row in (rows if not centres.is_empty() else 0):
		var bottom := 1.00 + floor_height * row
		var top := bottom + (2.17 if street else 1.95)
		_jagiellonska_masonry(0.0, width, floor, bottom, depth, outer, inner)
		var left := 0.0
		for i in centres.size():
			var u := centres[i]
			var gate := street and row == 0 and i == 3
			var half := 1.08 if gate else hw
			_jagiellonska_masonry(left, u - half, bottom, top, depth, outer, inner)
			var s := u - half
			var t := u + half
			var b := _g + bottom
			var y := _g + top
			var a0 := _w(s, 0)
			var a1 := _w(s, -depth)
			var c0 := _w(t, 0)
			var c1 := _w(t, -depth)
			var reveal := inner.lightened(0.10)
			_quad(Vector3(a0.x, b, a0.y), Vector3(a1.x, b, a1.y),
					Vector3(a1.x, y, a1.y), Vector3(a0.x, y, a0.y), -jamb, reveal)
			_quad(Vector3(c0.x, b, c0.y), Vector3(c1.x, b, c1.y),
					Vector3(c1.x, y, c1.y), Vector3(c0.x, y, c0.y), jamb, reveal)
			_quad(Vector3(a0.x, b, a0.y), Vector3(a1.x, b, a1.y),
					Vector3(c1.x, b, c1.y), Vector3(c0.x, b, c0.y), Vector3.UP, reveal)
			_quad(Vector3(a0.x, y, a0.y), Vector3(a1.x, y, a1.y),
					Vector3(c1.x, y, c1.y), Vector3(c0.x, y, c0.y), Vector3.DOWN, reveal)
			left = t
		_jagiellonska_masonry(left, width, bottom, top, depth, outer, inner)
		floor = top
	_jagiellonska_masonry(0.0, width, floor, height, depth, outer, inner)
	var crown := PackedVector2Array([_w(0.01, 0.0), _w(width - 0.01, 0.0),
		_w(width - 0.01, -depth), _w(0.01, -depth)])
	_cap(crown, _g + height, inner.lightened(0.25))


func _jagiellonska_masonry(u0: float, u1: float, y0: float, y1: float, depth: float,
		outer: Color, inner: Color) -> void:
	var a := _w(u0, 0)
	var b := _w(u1, 0)
	_wall(a, b, _g + y0, _g + y1, _b, outer)
	_wall(a - _b * depth, b - _b * depth, _g + y0, _g + y1, -_b, inner)
# --- Stalowa, Konopacka and 11 Listopada (N18) ---------------------------------------------

## Each parcel has an OSM anchor and the wall volumes found in the reference survey.
## A volume records eave, rise, roof shape, ridge bearing, wall, roof, and its plan.
## The last value is the base above grade for an elevated roof volume.
const N18_FRONTAGES := {
	"stalowa_north": [
		# Stalowa 1.
		[Vector2(797.98, -2705.65), [
			[17.20, 3.30, PragaNorthRoof.HIP, -27.26, Color("#cec9b9"), Color("#525863"),
				[788.50, -2714.60, 780.30, -2703.80, 789.40, -2692.80, 812.10, -2704.80, 816.10, -2706.50,
				 810.70, -2717.20, 807.00, -2715.50, 804.80, -2716.10, 804.20, -2713.90, 794.30, -2708.80,
				 792.40, -2710.20, 793.00, -2710.90, 792.70, -2711.60], -1.25],
		]],
		# Stalowa 5.
		[Vector2(841.37, -2727.05), [
			[16.20, 1.50, PragaNorthRoof.GABLE, -27.26, Color("#b9ad91"), Color("#555961"),
				[847.90, -2737.50, 845.40, -2736.20, 844.70, -2736.40, 838.20, -2733.10, 837.90, -2732.40,
				 833.30, -2730.00, 832.90, -2730.30, 828.70, -2728.10, 835.40, -2716.30, 854.00, -2726.00], -1.25],
		]],
		# Stalowa 7.
		[Vector2(865.53, -2739.35), [
			[16.50, 2.10, PragaNorthRoof.GABLE, -27.26, Color("#c9bc9d"), Color("#555760"),
				[876.20, -2752.40, 851.20, -2740.00, 850.90, -2739.70, 851.10, -2739.00, 847.90, -2737.50,
				 854.00, -2726.00, 882.50, -2740.60], -1.25],
		]],
		# Stalowa 9.
		[Vector2(892.64, -2756.55), [
			[17.60, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a99a87"), Color("#54616e"),
				[898.11, -2764.15, 876.01, -2752.76, 882.50, -2740.40, 904.70, -2751.90], -1.25],
			[16.00, 1.90, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68f79"), Color("#59636c"),
				[878.30, -2754.60, 877.70, -2756.90, 874.70, -2755.20, 876.01, -2752.76, 879.24, -2754.43], -1.25],
			[15.20, 2.20, PragaNorthRoof.GABLE_TURN, -27.26, Color("#987c6d"), Color("#58606a"),
				[888.50, -2770.20, 891.20, -2765.50, 892.10, -2765.10, 893.00, -2765.50, 894.10, -2763.50,
				 893.50, -2762.50, 893.66, -2761.86, 898.11, -2764.15, 893.50, -2772.70], -1.25],
		]],
	],
	"stalowa_south_west": [
		# Stalowa 4.
		[Vector2(842.32, -2692.95), [
			[16.70, 2.50, PragaNorthRoof.GABLE, -27.26, Color("#c1ae82"), Color("#565c66"),
				[822.00, -2686.40, 825.75, -2679.24, 843.30, -2688.28, 842.50, -2689.30, 851.50, -2693.80,
				 851.70, -2692.61, 869.50, -2701.78, 865.90, -2708.80], -1.25],
			[15.60, 1.80, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a99177"), Color("#565c66"),
				[826.40, -2678.00, 831.10, -2680.30, 833.10, -2676.60, 845.60, -2682.80, 843.70, -2686.40,
				 843.30, -2688.28, 825.75, -2679.24], -1.25],
			[15.90, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#565c66"),
				[851.70, -2692.60, 852.80, -2691.50, 854.80, -2687.30, 867.40, -2693.60, 865.20, -2698.00,
				 870.10, -2700.60, 869.50, -2701.78], -1.25],
		]],
		# Setback court crosswing.
		[Vector2(827.22, -2670.90), [
			[13.20, 2.00, PragaNorthRoof.GABLE, -27.26, Color("#b6a787"), Color("#54565f"),
				[817.30, -2668.60, 819.90, -2663.40, 830.50, -2668.60, 830.60, -2669.10, 832.20, -2669.90,
				 833.00, -2671.90, 834.20, -2671.40, 836.10, -2667.70, 836.90, -2667.40, 842.10, -2670.40,
				 837.80, -2678.80], -1.25],
		]],
	],
	"stalowa_south_east": [
		# Stalowa 6.
		[Vector2(883.72, -2714.10), [
			[16.70, 2.50, PragaNorthRoof.GABLE, -27.26, Color("#b9b0a1"), Color("#505560"),
				[886.40, -2711.60, 894.90, -2716.00, 895.75, -2714.67, 910.77, -2722.41, 906.90, -2729.90,
				 865.90, -2708.80, 869.75, -2701.28, 887.05, -2710.19], -1.25],
			[15.50, 1.80, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a99177"), Color("#505560"),
				[877.20, -2698.50, 888.77, -2704.29, 886.01, -2709.66, 869.75, -2701.28, 870.10, -2700.60,
				 870.70, -2700.40, 875.10, -2702.60], -1.25],
			[15.60, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#505560"),
				[889.60, -2704.70, 887.05, -2710.19, 886.01, -2709.66, 888.77, -2704.29], -1.25],
			[15.60, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#505560"),
				[895.75, -2714.67, 898.90, -2709.20, 907.30, -2713.30, 906.20, -2715.20, 912.80, -2718.50,
				 910.77, -2722.41], -1.25],
		]],
		# Stalowa 8 / Mała 7.
		[Vector2(915.05, -2719.15), [
			[17.80, 2.70, PragaNorthRoof.GABLE, -27.26, Color("#a99c88"), Color("#575b65"),
				[917.50, -2718.40, 917.50, -2720.50, 919.60, -2721.60, 921.70, -2721.70, 922.80, -2723.10,
				 928.90, -2726.20, 929.10, -2726.70, 930.70, -2727.50, 931.40, -2726.10, 929.81, -2724.67,
				 934.90, -2727.30, 928.30, -2740.30, 906.90, -2729.90, 913.80, -2716.60], -1.25],
			[16.20, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a1826d"), Color("#555962"),
				[932.30, -2719.80, 935.10, -2719.70, 934.40, -2717.40, 928.70, -2715.00, 928.40, -2714.40,
				 921.50, -2710.80, 921.79, -2710.25, 939.20, -2719.22, 934.90, -2727.30, 929.81, -2724.67], -1.25],
			[17.00, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a18877"), Color("#575b65"),
				[927.50, -2699.20, 934.80, -2702.50, 944.80, -2707.90, 939.20, -2719.22, 921.79, -2710.25], -1.25],
		]],
		# Stalowa 10.
		[Vector2(943.76, -2741.45), [
			[17.60, 2.40, PragaNorthRoof.GABLE, -27.26, Color("#c0b4a0"), Color("#565c67"),
				[928.30, -2740.30, 934.90, -2727.30, 937.60, -2728.70, 936.50, -2730.80, 936.90, -2731.00,
				 936.70, -2731.40, 936.30, -2731.20, 934.80, -2734.20, 937.50, -2735.50, 939.00, -2732.60,
				 938.70, -2732.50, 938.90, -2732.00, 949.50, -2737.40, 949.20, -2738.10, 953.20, -2740.10,
				 953.40, -2739.60, 959.50, -2742.70, 959.60, -2743.10, 954.10, -2753.50, 953.50, -2753.60], -1.25],
		]],
		# Stalowa 12.
		[Vector2(967.22, -2755.30), [
			[18.50, 3.00, PragaNorthRoof.MANSARD, -27.26, Color("#a79a87"), Color("#525763"),
				[954.00, -2753.90, 958.77, -2744.76, 972.32, -2751.74, 972.00, -2752.30, 979.10, -2756.00,
				 979.55, -2755.46, 986.30, -2758.94, 981.30, -2768.10], -1.25],
			[17.10, 2.20, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a2917d"), Color("#5e626b"),
				[959.50, -2743.40, 962.00, -2744.70, 963.20, -2742.60, 963.80, -2742.90, 963.50, -2743.40,
				 968.60, -2746.10, 968.90, -2745.60, 970.10, -2746.30, 969.10, -2748.20, 971.60, -2749.50,
				 972.32, -2751.74, 958.77, -2744.76], -1.25],
			[17.30, 1.90, PragaNorthRoof.GABLE_TURN, -27.26, Color("#9b8572"), Color("#525763"),
				[981.10, -2755.10, 983.80, -2756.40, 984.90, -2754.50, 987.80, -2756.20, 986.30, -2758.94,
				 979.55, -2755.46], -1.25],
		]],
	],
	"listopada_east": [
		# 11 Listopada 18 / Stalowa 3.
		[Vector2(815.65, -2726.35), [
			[16.70, 2.60, PragaNorthRoof.GABLE, -55.26, Color("#c7b8a0"), Color("#555a63"),
				[800.40, -2731.60, 806.20, -2727.50, 807.60, -2727.50, 808.90, -2726.80, 810.48, -2723.64,
				 817.58, -2733.87, 817.30, -2734.30, 818.20, -2735.80, 818.85, -2735.71, 821.19, -2739.08,
				 810.80, -2746.30], -1.25],
			[16.60, 2.70, PragaNorthRoof.HIP, -27.26, Color("#cfc6b4"), Color("#565b65"),
				[812.70, -2719.20, 812.60, -2717.90, 810.80, -2716.80, 816.10, -2706.50, 835.40, -2716.30,
				 828.70, -2728.10, 824.80, -2726.20, 824.40, -2725.40, 822.40, -2724.40, 821.70, -2725.60,
				 822.20, -2726.50, 819.00, -2732.50, 818.20, -2732.90, 817.58, -2733.87, 810.48, -2723.64], -1.25],
		]],
		# 11 Listopada 18A.
		[Vector2(821.51, -2750.10), [
			[16.50, 2.00, PragaNorthRoof.GABLE, -55.26, Color("#c0aa8a"), Color("#53575f"),
				[821.10, -2761.00, 810.80, -2746.30, 821.60, -2738.80, 824.20, -2742.70, 823.80, -2743.00,
				 828.30, -2749.40, 828.80, -2749.10, 831.90, -2753.40], -1.25],
		]],
		# 11 Listopada 20.
		[Vector2(831.72, -2765.65), [
			[16.10, 1.80, PragaNorthRoof.GABLE, -55.26, Color("#c9c4b0"), Color("#585c65"),
				[822.90, -2763.70, 833.20, -2756.50, 836.20, -2760.70, 835.80, -2761.00, 840.80, -2768.00,
				 841.20, -2767.60, 844.30, -2771.80, 839.11, -2775.00, 831.13, -2775.00], -1.25],
		]],
	],
	"konopacka_west": [
		# Stalowa 14 lower return at the edge.
		[Vector2(1020.24, -2767.65), [
			[17.60, 2.10, PragaNorthRoof.GABLE, 59.92, Color("#bba99d"), Color("#5a6068"),
				[1012.00, -2769.70, 1016.70, -2760.20, 1018.20, -2760.10, 1028.50, -2765.60, 1023.56, -2775.00,
				 1021.96, -2775.00], -1.25],
		]],
		# Tall insert north of Mała.
		[Vector2(1025.84, -2757.15), [
			[24.40, 2.80, PragaNorthRoof.HIP, 59.92, Color("#d9c4b5"), Color("#a8b0b7"),
				[1017.40, -2759.60, 1019.80, -2755.30, 1019.30, -2753.50, 1019.90, -2752.20, 1021.70, -2751.70,
				 1023.40, -2748.50, 1032.00, -2753.10, 1033.00, -2757.30, 1028.50, -2765.60], -1.25],
			[26.40, 0.80, PragaNorthRoof.HIP, 59.92, Color("#c2c3c2"), Color("#aeb7c1"),
				[1028.77, -2756.08, 1024.79, -2753.77, 1022.24, -2758.18, 1026.22, -2760.49], 25.00],
		]],
		# Konopacka 9 / Mała 15 corner.
		[Vector2(1035.84, -2736.15), [
			[17.20, 2.40, PragaNorthRoof.GABLE, 59.92, Color("#aca99e"), Color("#525761"),
				[1033.58, -2727.08, 1033.10, -2728.40, 1035.10, -2729.50, 1036.10, -2727.50, 1035.80, -2727.30,
				 1040.70, -2718.60, 1052.00, -2724.70, 1052.10, -2725.20, 1042.00, -2742.80, 1039.70, -2743.40,
				 1027.76, -2737.14], -1.25],
			[17.20, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a9a396"), Color("#585b65"),
				[1019.20, -2717.60, 1028.40, -2722.20, 1028.30, -2722.50, 1033.80, -2725.40, 1033.58, -2727.08,
				 1027.76, -2737.14, 1013.00, -2729.40], -1.25],
		]],
	],
	"konopacka_east": [
		# Silver-roofed range north of the green corner.
		[Vector2(1087.91, -2732.10), [
			[17.90, 5.10, PragaNorthRoof.MANSARD, 59.92, Color("#cbbab2"), Color("#a9afb6"),
				[1075.40, -2736.60, 1086.30, -2718.20, 1097.90, -2725.53, 1087.11, -2744.16], -1.25],
			[17.90, 3.00, PragaNorthRoof.GABLE, -42.45, Color("#c2b3a7"), Color("#a9afb6"),
				[1091.70, -2742.10, 1089.50, -2745.70, 1087.11, -2744.16, 1089.22, -2740.51], -1.25],
			[17.90, 3.00, PragaNorthRoof.GABLE, -42.45, Color("#c2b3a7"), Color("#a9afb6"),
				[1098.00, -2725.60, 1096.00, -2729.00, 1096.10, -2730.00, 1098.20, -2731.40, 1096.50, -2734.00,
				 1094.40, -2732.80, 1093.52, -2733.09], -1.25],
		]],
		# Green-roofed Konopacka corner and return.
		[Vector2(1105.42, -2710.80), [
			[17.00, 6.40, PragaNorthRoof.MANSARD, 59.92, Color("#bec4a6"), Color("#3c7976"),
				[1099.40, -2726.50, 1087.00, -2718.70, 1101.50, -2695.20, 1113.51, -2702.52], -1.25],
			[17.00, 6.40, PragaNorthRoof.MANSARD, -42.45, Color("#bec4a6"), Color("#3c7976"),
				[1121.20, -2707.20, 1114.00, -2718.90, 1106.90, -2714.40, 1102.76, -2721.08, 1113.51, -2702.52], -1.25],
		]],
	],
}


## Match only the surveyed parcels so nearby Wileńska and Inżynierska keep their sites.
func _find_n18_frontages() -> void:
	var outlines := {}
	var anchors: Array[Vector2] = []
	for plots: Array in N18_FRONTAGES.values():
		for plot: Array in plots:
			anchors.append(plot[0])
	var search := Rect2(774.0, -2780.0, 354.0, 134.0)
	for building: Dictionary in data["buildings"]:
		var p: Array = building["p"]
		if p.size() < 6 or float(building["mh"]) > 0.1 or not search.has_point(Vector2(p[0], p[1])):
			continue
		var ring := _pts(p)
		var bounds := _box_of([ring])
		for anchor: Vector2 in anchors:
			if not outlines.has(anchor) and bounds.has_point(anchor) and Geometry2D.is_point_in_polygon(anchor, ring):
				outlines[anchor] = ring
	for key: String in N18_FRONTAGES:
		var plots: Array = N18_FRONTAGES[key]
		var zone: Array[PackedVector2Array] = []
		for plot: Array in plots:
			var ring: PackedVector2Array = outlines.get(plot[0], PackedVector2Array())
			if ring.is_empty() or ring in zone:
				break
			zone.append(ring)
		if zone.size() != plots.size():
			continue
		for i in plots.size():
			var ring := zone[i]
			var centre := _centre(ring)
			if not Geometry2D.is_point_in_polygon(centre, ring):
				# The OSM shell uses its vertex mean even when the mean is in an open court.
				zone.append(_square(centre, 0.26))
		if key == "stalowa_south_east":
			# The Stalowa 8 LoD2 run's bounding centre is inside its open court.
			zone.append(_square(Vector2(926.29, -2719.40), 0.26))
		_add_site(key, zone)
		sites[-1]["quiet"] = true


func _build_n18_frontage(site: Dictionary) -> void:
	var key: String = site["key"]
	var plots: Array = N18_FRONTAGES[key]
	_mode = M_STONE
	for i in plots.size():
		var plot: Array = plots[i]
		var anchor: Vector2 = plot[0]
		_g = _ground_under(site["zone"][i])
		for volume: Array in plot[1]:
			var ring := kit_ccw(_pts(volume[6]))
			var along := Vector2.from_angle(deg_to_rad(float(volume[3])))
			kit_front(anchor, anchor + along)
			_n18_roof_volume(ring, _g + float(volume[7]), _g + float(volume[0]),
				volume[1], volume[2], volume[4], volume[5])
			if float(volume[7]) < 0.0:
				_collide(ring)
		if key == "konopacka_east":
			_n18_konopacka_dormers(i)
	_n18_facades(key, plots, site["zone"])


func _n18_roof_volume(ring: PackedVector2Array, foot: float, eave: float, rise: float,
		shape: int, wall: Color, roof: Color) -> void:
	_prism(ring, foot, eave, wall, Color.TRANSPARENT)
	var plan := PackedVector2Array()
	for p: Vector2 in ring:
		plan.append(_local(p))
	_praga_north_roof(plan, eave, rise, shape, wall, roof, 0.02)


## The three attic rows use the signed dormer volumes and a lit sash in each face.
func _n18_konopacka_dormers(plot: int) -> void:
	if plot == 0:
		_n18_dormer_row(Vector2(1075.4, -2736.6), Vector2(1086.3, -2718.2),
			Vector2(-1.0, 0.5), 6, 17.9, Color("#cbbab2"), Color("#a9afb6"))
	else:
		_n18_dormer_row(Vector2(1087.0, -2718.7), Vector2(1101.5, -2695.2),
			Vector2(-1.0, 0.5), 7, 17.0, Color("#bec4a6"), Color("#3c7976"))
		_n18_dormer_row(Vector2(1101.5, -2695.2), Vector2(1121.2, -2707.2),
			Vector2(0.65, 0.75), 5, 17.0, Color("#bec4a6"), Color("#3c7976"))


func _n18_dormer_row(a: Vector2, b: Vector2, out: Vector2, count: int, eave: float,
		wall: Color, roof: Color) -> void:
	var width := kit_front_out(a, b, out)
	kit_flat(6.0) # Profile: flats_warm
	kit_night("flats_warm", eave + 4.0)
	for i in count:
		var centre := width * (float(i) + 1.0) / (float(count) + 1.0)
		var ring := _rect(centre, -1.32, 0.91, 1.55)
		_n18_roof_volume(ring, _g + eave - 0.25, _g + eave + 2.80, 1.18,
			PragaNorthRoof.GABLE_TURN, wall, roof)
		kit_face(0.23)
		kit_casement(centre, _g + eave + 0.87, 1.44, 0.51, Color("#f7f1de"), N18_GLASS, Bars.MULLION, true)


## Street rows use (parcel, volume, edge) in the signed plan, followed by the
## photo rhythm, upper floor count and ground-floor height above grade.
## Balcony entries index the occupied window bays. Negative widths leave space
## for a blind pier or a stair landing. The Mała and Wileńska turns span seams
## between two roof volumes, so their rhythms are written in two adjacent rows.
const N18_STREETS := {
	"stalowa_north": [
		[Vector3i(0, 0, 1), [1, 1, 1, 1], 4, 3.55, {"bal": [0, 3], "shop": [Vector2(0.31, 1.18)], "word": "SKLEP"}],
		[Vector3i(0, 0, 3), [1], 4, 3.55, {}],
		[Vector3i(0, 0, 2), [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1], 4, 3.55,
			{"bal": [2, 7], "entry": 0.48, "stack": [0.21, 0.76]}],
		[Vector3i(1, 0, 8), [1, 1.35, 1, -0.9, 1.35, 1, 1, 1], 4, 3.45,
			{"bal": [1, 4], "broad": true, "stair": true, "plain": true, "stack": [0.36, 0.77]}],
		[Vector3i(2, 0, 5), [1, 1, 1.4, 1, 1, -0.82, 1, 1.4, 1, 1, 1], 4, 3.48,
			{"bal": [2, 6, 9], "broad": true, "stair": true, "plain": true, "stack": [0.18, 0.52, 0.84]}],
		[Vector3i(3, 0, 2), [1, 1, 1.15, 1, 1, 1.15, 1, 1], 4, 3.84,
			{"bal": [1, 5], "head": Head.LINTEL, "gate": 0.53, "worn": true, "stack": [0.24, 0.71]}],
	],
	"stalowa_south_west": [
		[Vector3i(0, 0, 7), [1, 1, 1, 1.2, 1, 1, -0.68, 1, 1, 1, 1.2, 1, 1, 1, 1], 4, 3.84,
			{"bal": [3, 10], "gate": 0.46, "head": Head.LINTEL, "worn": true, "stack": [0.15, 0.34, 0.65, 0.86]}],
	],
	"stalowa_south_east": [
		[Vector3i(0, 0, 4), [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, 1], 4, 3.96,
			{"bal": [2, 6, 10], "gate": 0.51, "lean": true, "worn": true, "stack": [0.16, 0.45, 0.70, 0.88]}],
		[Vector3i(1, 0, 11), [1, 1, 1.2, 1, 1, 1, 1, 1], 4, 3.85,
			{"bal": [2, 5], "gate": 0.62, "shop": [Vector2(0.23, 1.27)], "worn": true, "stack": [0.28, 0.77]}],
		[Vector3i(1, 2, 0), [1, 1], 4, 3.68, {"worn": true, "lean": true, "entry": 0.58}],
		[Vector3i(1, 2, 1), [1.3, 1, 1, 1], 4, 3.68,
			{"bal": [1], "worn": true, "lean": true, "stack": [0.27, 0.75]}],
		[Vector3i(2, 0, 19), [1, 1.25, 1, 1, 1.25, 1, 1, 1], 4, 3.75,
			{"bal": [1, 4], "broad": true, "plain": true, "shop": [Vector2(0.24, 1.9), Vector2(0.65, 1.66)],
			 "word": "KAWA", "lit_sign": true, "stack": [0.22, 0.81]}],
		[Vector3i(3, 0, 7), [1, 1, 1, 1.25, 1, 1, 1, 1, 1], 4, 4.03,
			{"bal": [1, 4, 7], "head": Head.HOOD, "gate": 0.82, "worn": true, "stack": [0.18, 0.47, 0.74]}],
	],
	"listopada_east": [
		[Vector3i(0, 0, 10), [1.35, 1, 1, 1.35, 1, -0.72, 1, 1.35, 1, 1, 1.25], 4, 3.57,
			{"bal": [0, 3, 6, 9], "broad": true, "plain": true, "stair": true, "stack": [0.20, 0.74]}],
		[Vector3i(0, 1, 2), [1, 0.86, 1], 4, 3.45, {"plain": true}],
		[Vector3i(0, 1, 3), [1, 1.35, 1, 1, 1.35, 1, 1.12, 1], 4, 3.45,
			{"bal": [1, 6], "plain": true, "shop": [Vector2(0.29, 1.55)], "stack": [0.29, 0.72]}],
		[Vector3i(1, 0, 0), [1, 1.35, 1, -0.8, 1, 1.35, 1], 4, 3.42,
			{"bal": [1, 4], "broad": true, "plain": true, "stair": true, "stack": [0.25, 0.73]}],
		[Vector3i(2, 0, 8), [1.35, 1, 1, -0.8, 1.35, 1, 1], 4, 3.45,
			{"bal": [0, 3], "broad": true, "plain": true, "stair": true, "stack": [0.26, 0.62]}],
	],
	"konopacka_west": [
		[Vector3i(0, 0, 3), [1, 1, 1, 1], 4, 3.62, {"worn": true, "stack": [0.34]}],
		[Vector3i(1, 0, 7), [1.1, 1, 1, 1.1], 6, 3.51,
			{"plain": true, "mullion": true, "bal": [0], "lobby": 0.49, "stack": [0.29]}],
		[Vector3i(1, 0, 5), [1, 1.5, 1, 1], 6, 3.51,
			{"plain": true, "mullion": true, "bal": [2], "shop": [Vector2(0.68, 1.27)]}],
		[Vector3i(2, 0, 7), [1, 1.15, 1, 1, 1, 1.15], 4, 3.82,
			{"bal": [1, 4], "head": Head.LINTEL, "shop": [Vector2(0.32, 1.46)], "brick_base": true,
			 "stack": [0.23, 0.71]}],
		[Vector3i(2, 0, 9), [1, 1, 1.2, 1], 4, 3.82,
			{"bal": [1], "head": Head.LINTEL, "brick_base": true}],
		[Vector3i(2, 1, 5), [-0.8, 1, 1, 1, 1], 4, 3.82,
			{"bal": [2], "head": Head.LINTEL, "worn": true, "stair": true, "stack": [0.29, 0.72]}],
	],
	"konopacka_east": [
		[Vector3i(0, 0, 0), [1, 1, 1, 1.25, 1, 1, 1], 3, 4.18,
			{"bal": [1, 5], "head": Head.LINTEL, "lobby": 0.52, "stack": [0.23, 0.72], "depth": 6.8}],
		[Vector3i(1, 0, 1), [1, 1, 1, -0.72, 1, 1.2, 1, 1], 3, 4.08,
			{"bal": [1, 4], "head": Head.LINTEL, "stair": true, "stack": [0.22, 0.69], "depth": 7.0}],
		[Vector3i(1, 0, 2), [1, 1, 1, 1.2], 3, 4.08, {"bal": [2], "entry": 0.55}],
		[Vector3i(1, 1, 4), [1, 1], 3, 4.08, {"head": Head.LINTEL}],
	],
}

## Court and service elevations. These rear windows can use even spacing.
const N18_REARS := {
	"stalowa_north": [
		[Vector3i(0, 0, 0), 4, 4], [Vector3i(0, 0, 8), 3, 4], [Vector3i(1, 0, 2), 2, 4],
		[Vector3i(1, 0, 4), 2, 4], [Vector3i(2, 0, 0), 7, 5], [Vector3i(3, 0, 0), 6, 4], [Vector3i(3, 2, 7), 2, 4],
	],
	"stalowa_south_west": [
		[Vector3i(0, 0, 3), 3, 4],
		[Vector3i(0, 1, 2), 3, 4, 0.56], [Vector3i(0, 2, 2), 3, 4, 0.68],
		[Vector3i(0, 1, 3), 1, 4], [Vector3i(0, 2, 1), 1, 4], [Vector3i(1, 0, 10), 5, 4],
	],
	"stalowa_south_east": [
		[Vector3i(0, 0, 0), 3, 4], [Vector3i(0, 1, 0), 3, 4], [Vector3i(0, 3, 1), 2, 4],
		[Vector3i(1, 0, 12), 3, 4], [Vector3i(1, 1, 2), 2, 4, 0.61], [Vector3i(1, 2, 4), 0, 4, 0.91],
		[Vector3i(2, 0, 11), 3, 4], [Vector3i(2, 0, 15), 2, 4], [Vector3i(3, 1, 4), 2, 4], [Vector3i(3, 2, 2), 1, 4],
	],
	"listopada_east": [
		[Vector3i(0, 0, 4), 3, 4], [Vector3i(0, 1, 5), 1, 4], [Vector3i(0, 1, 10), 2, 4],
		[Vector3i(1, 0, 4), 2, 4], [Vector3i(1, 0, 6), 2, 4], [Vector3i(2, 0, 3), 3, 4], [Vector3i(2, 0, 5), 2, 4],
	],
	"konopacka_west": [
		[Vector3i(0, 0, 0), 2, 4, 0.42], [Vector3i(1, 0, 0), 1, 5],
		[Vector3i(2, 0, 5), 3, 4], [Vector3i(2, 1, 0), 3, 4], [Vector3i(2, 1, 6), 3, 4],
	],
	"konopacka_east": [
		[Vector3i(0, 0, 2), 5, 4], [Vector3i(0, 2, 6), 2, 4],
		[Vector3i(1, 0, 3), 5, 4], [Vector3i(1, 1, 0), 4, 4],
	],
}

## Accent and window-frame colours from the daylight survey. The plaster
## colours stay per volume in N18_FRONTAGES, including the later infill.
const N18_TRIM := {
	"stalowa_north": [Color("#6a5142"), Color("#fcf7e9")],
	"stalowa_south_west": [Color("#625b4b"), Color("#faf4e5")],
	"stalowa_south_east": [Color("#624b40"), Color("#fff5df")],
	"listopada_east": [Color("#695648"), Color("#fcf5e2")],
	"konopacka_west": [Color("#714c44"), Color("#f2e9d7")],
	"konopacka_east": [Color("#805345"), Color("#f7f1de")],
}
const N18_GLASS := Color("#58646b")
const N18_YARD_GLASS := Color("#58605e")
const N18_LOBBY := Color("#aa8057")
const N18_STAIR := Color("#978570")
const N18_BRICK := Color("#977360")


func _n18_facades(key: String, plots: Array, zone: Array) -> void:
	var palette: Array = N18_TRIM[key]
	for row: Array in N18_STREETS[key]:
		var edge: Vector3i = row[0]
		var volume: Array = plots[edge.x][1][edge.y]
		_g = _ground_under(zone[edge.x])
		var width := _n18_face(volume, edge.z)
		var look: Dictionary = row[4]
		_n18_street(width, volume[0], row[1], row[2], row[3], volume[4], palette, look)
		var depth: float = look.get("depth", 4.05)
		for at: float in look.get("stack", []):
			kit_chimney(width * at, -depth, _g + float(volume[0]) - 0.10,
				float(volume[1]) + 0.92, N18_BRICK.darkened(0.22), 0.73)
	for row: Array in N18_REARS[key]:
		var edge: Vector3i = row[0]
		var volume: Array = plots[edge.x][1][edge.y]
		_g = _ground_under(zone[edge.x])
		var width := _n18_face(volume, edge.z)
		var height: float = volume[0]
		if row.size() == 4:
			_n18_plaster(width, 0.35, height - 0.63, row[3], volume[4])
		var count: int = row[1]
		if count == 0:
			continue  # the exposed Mała party wall is blind
		var step := (height - 0.85) / float(row[2])
		var sills: Array[float] = []
		for floor_index in int(row[2]):
			sills.append(_g + 1.04 + step * float(floor_index))
		var cols := _spread(0.32, width - 0.32, count)
		kit_panes(cols, sills, minf(1.04, width / float(count) * 0.47), minf(1.64, step * 0.51),
			N18_YARD_GLASS.lerp(volume[4], 0.1))


func _n18_face(volume: Array, edge: int) -> float:
	var ring := _pts(volume[6])
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(0.034)
	kit_flat(6.0) # Profile: flats_warm
	kit_night("flats_warm", volume[0])
	return width


func _n18_street(width: float, eave: float, rhythm: Array, floors: int, base: float,
		wall: Color, palette: Array, look: Dictionary) -> void:
	var accent: Color = palette[0]
	var frame: Color = palette[1]
	var plaster := wall.lerp(accent, 0.23)
	var ground_wall_bottom := _g - 0.33
	if look.get("brick_base", false):
		var brick_top := _g + 2.12
		_kquad(0.09, width - 0.09, ground_wall_bottom, brick_top, _face, plaster.lerp(N18_BRICK, 0.77))
		ground_wall_bottom = brick_top
	_kquad(0.09, width - 0.09, ground_wall_bottom, _g + base - 0.16, _face, plaster)
	kit_ledge(0.11, width - 0.11, _g + 0.04, 0.42, plaster.darkened(0.27), 0.09)
	kit_shade(0.14, width - 0.14, _g + eave - 0.12, 0.24, wall)
	if not look.get("plain", false):
		kit_ledge(0.14, width - 0.14, _g + eave - 0.12, 0.12, wall.lightened(0.11), 0.15)
	if look.get("worn", false):
		_n18_plaster(width, base + 0.28, eave - 0.55, 0.25, wall)
	var inset := minf(0.43, width * 0.045)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var cursor := inset
	var bays: Array[float] = []
	var stair := -1.0
	for weight: float in rhythm:
		var span := (width - 2.0 * inset) * absf(weight) / total
		if weight > 0.0:
			bays.append(span)
		elif look.get("stair", false):
			stair = cursor + span * 0.5
		cursor += span
	_n18_upper(centres, bays, floors, eave, base, wall, frame, accent, look)
	if stair > 0.0:
		var step := (eave - base - 0.35) / float(floors)
		for floor_index in floors:
			var sill := _g + base + step * float(floor_index) + 0.92
			kit_stair_strip(stair, sill, sill + 1.16, 0.27, frame, N18_STAIR)
	_n18_ground(width, base, centres, bays, stair, wall, frame, accent, look)


func _n18_upper(centres: Array[float], widths: Array[float], floors: int, eave: float, base: float,
		wall: Color, frame: Color, accent: Color, look: Dictionary) -> void:
	var plain: bool = look.get("plain", false)
	var broad: bool = look.get("broad", false)
	var rails: Array = look.get("bal", [])
	var head: int = look.get("head", Head.NONE)
	var step := (eave - base - 0.36) / float(floors)
	var stone := wall.darkened(0.15)
	var sill := not plain and not bool(look.get("lean", false))
	for row in floors:
		for i in centres.size():
			var u := centres[i]
			var span := widths[i]
			var balcony := i in rails and (broad or row < 3)
			var floor_y := _g + base + float(row) * step
			var y := floor_y + (0.22 if balcony else 0.76)
			var hw := minf(0.80 if plain else 0.68, span * 0.27)
			var h := minf(1.95, step - 0.95) + (0.18 if row == 0 else 0.0)
			h += 0.22 if balcony else 0.0
			h -= 0.14 if row == floors - 1 else 0.0
			if row == 0 and head != Head.NONE and span >= 1.70 and not balcony:
				kit_tenement_window(u, y, h - 0.1, hw, frame, stone, head, N18_GLASS, Bars.MULLION)
			else:
				var bars := Bars.MULLION if not plain or span > 3.7 or look.get("mullion", false) else Bars.NONE
				kit_casement(u, y, h, hw, frame, N18_GLASS, bars, sill and not balcony)
			if not balcony:
				continue
			var half := minf(span * (0.66 if broad else 0.40), minf(u - 0.18, _front_w - u - 0.18))
			var rail := accent.darkened(0.45)
			var slab := wall.darkened(0.24)
			if broad:
				kit_balcony_run(u - half, u + half, floor_y + 0.14, Rail.SCREEN,
					rail, slab, 0.85, wall if row > 0 else Color.TRANSPARENT)
			else:
				# Keep the tenement rail open with flat ironwork over the shallow stone slab.
				var front := _face + 0.67
				var top := floor_y + 1.08
				var bottom := floor_y + 0.14
				kit_ledge(u - half, u + half, floor_y - 0.04, 0.18, slab, 0.67)
				_kquad(u - half, u + half, top - 0.08, top, front, rail)
				for side: float in [-1.0, 1.0]:
					var picket := u + side * half * 0.49
					_kquad(picket - 0.045, picket + 0.045, bottom, top - 0.08, front, rail)
					var edge := u + side * half
					_wall(_w(edge, _face + 0.02), _w(edge, front), top - 0.08, top, _a * side, rail)
			if row == 0 or not broad:
				kit_shade(u - half, u + half, floor_y - 0.04, 0.06 if row == 0 else 0.16, wall)


func _n18_ground(width: float, base: float, centres: Array[float], bays: Array[float], stair: float,
		wall: Color, frame: Color, accent: Color, look: Dictionary) -> void:
	var used: Array[Vector2] = []
	var gate := width * float(look.get("gate", 0.0))
	if gate > 0.0:
		var hw := minf(width * 0.11, 1.24)
		var spring := minf(base - hw - 0.38, 2.54)
		kit_gateway(gate, _g + 0.03, spring, hw, wall.darkened(0.22))
		kit_crown_band(_g + spring - 0.08, _g + spring + 0.22,
			N18_LOBBY, gate - hw * 0.57, gate + hw * 0.57)
		used.append(Vector2(gate, hw + 0.31))
	var entry := width * float(look.get("lobby", look.get("entry", 0.0)))
	if entry <= 0.0:
		entry = stair
	if entry > 0.0:
		var hw := minf(minf(entry, width - entry) - 0.16, 0.73)
		_kquad(entry - hw - 0.10, entry + hw + 0.10, _g + 0.07, _g + 2.52, _face + 0.061, accent.darkened(0.19))
		kit_lobby(entry - hw + 0.08, entry + hw - 0.08, 2.33, N18_LOBBY)
		used.append(Vector2(entry, hw + 0.16))
	var shops: Array = look.get("shop", [])
	for i in shops.size():
		var shop: Vector2 = shops[i]
		var u := shop.x * width
		var half := minf(shop.y, minf(u, width - u) - 0.32)
		for door: Vector2 in used:
			half = minf(half, absf(door.x - u) - door.y - 0.23)
		if half < 0.51:
			continue
		var head := _g + base - 0.91
		kit_shopfront(u, _g + 0.15, head, half, accent.darkened(0.16), N18_GLASS, accent)
		kit_shade(u - half, u + half, head + 0.795, 0.07, wall)
		used.append(Vector2(u, half + 0.13))
		var word: String = look.get("word", "")
		if i == 0 and not word.is_empty():
			var lit: bool = look.get("lit_sign", false)
			var pixel := minf(0.075, 1.64 * half / float(PixelFont.width(word)))
			var left := u - float(PixelFont.width(word)) * pixel * 0.5
			if lit:
				kit_crown_band(head + 0.08, head + 0.108, Color("#bd985d"), u - half * 0.78, u + half * 0.78, true)
			PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
				var at := left + float(x) * pixel
				var top := head + 0.65 - float(row - PixelFont.BODY) * pixel
				_kquad(at, at + pixel, top - pixel, top, _face + 0.16, Color("#ecd6aa"), M_LAMP if lit else M_STONE)
			)
	for i in centres.size():
		var u := centres[i]
		var half := minf(0.64, bays[i] * 0.24)
		var clear := true
		for opening: Vector2 in used:
			if absf(opening.x - u) < opening.y + half + 0.18:
				clear = false
				break
		if clear:
			kit_casement(u, _g + 1.05, minf(1.47, base - 1.56), half, frame.darkened(0.15),
				N18_GLASS, Bars.MULLION, false)


## Areas of stripped render leave brick showing through. Keep the fields large
## enough to read from the driving camera, with a few colour changes on the seams.
func _n18_plaster(width: float, bottom: float, top: float, amount: float, wall: Color) -> void:
	var v := _face + 0.008
	var left := maxf(0.15, width * (0.37 - amount * 0.35))
	var right := minf(width - 0.15, left + width * (0.19 + amount * 0.62))
	var y0 := _g + bottom
	var y1 := _g + lerpf(bottom, top, 0.19 + amount * 0.67)
	var brick := wall.lerp(N18_BRICK, 0.42 + amount * 0.54)
	_kquad(left, right, y0, y1, v, brick)
	_ktri(left, y1, right, y1, lerpf(left, right, 0.68), y1 + minf((top - bottom) * 0.08, 0.8), v, brick)
	if amount > 0.4:
		_kquad(left + 0.15, lerpf(left, right, 0.62), y0 + 0.35, y0 + 0.55, v + 0.021, brick.darkened(0.15))
		_kquad(lerpf(left, right, 0.28), right - 0.14, y1 - 0.44, y1 - 0.24, v + 0.021, brick.lightened(0.12))


# --- Ratuszowa south and Targowa west (N19) -------------------------------------

const RATUSZOWA_TARGOWA_OUTLINES := {
	"ratuszowa_10": [Vector2(445.74, -2542.85)],
	"ratuszowa_12_14": [Vector2(508.62, -2557.67), Vector2(510.15, -2580.27), Vector2(529.19, -2590.61)],
	"targowa_west_83": [Vector2(577.14, -2511.21)],
	"targowa_west_81": [Vector2(617.40, -2416.74), Vector2(615.20, -2435.18),
		Vector2(620.52, -2447.03), Vector2(602.20, -2433.45), Vector2(611.30, -2440.20)],
}
const RATUSZOWA_10_WALL := Color("#c7b8a2")
const RATUSZOWA_10_STAIR := Color("#a27365")
const RATUSZOWA_12_STONE := Color("#c9c1ad")
const RATUSZOWA_14_WALL := Color("#ba9c75")
const TARGOWA_83_WALL := Color("#c5b9a8")
const TARGOWA_83_STAIR := Color("#956d62")
const TARGOWA_81_WALL := Color("#dfddd1")
const N19_GLASS := Color("#607583")
const N19_ENTRY := Color("#977355")
const TARGOWA_83_STAIRS := [
	[Vector2(547.7, -2563.7), Vector2(549.9, -2561.0)],
	[Vector2(557.0, -2550.2), Vector2(558.8, -2547.1)],
	[Vector2(565.8, -2536.3), Vector2(567.4, -2533.4)],
	[Vector2(574.6, -2522.5), Vector2(576.2, -2519.6)],
	[Vector2(583.5, -2507.9), Vector2(584.9, -2504.8)],
	[Vector2(589.4, -2492.4), Vector2(591.1, -2489.5)],
	[Vector2(597.6, -2479.0), Vector2(599.5, -2476.1)],
	[Vector2(606.3, -2465.1), Vector2(608.2, -2462.4)],
]
const TARGOWA_83_RHYTHMS := [
	[1.5, 0.75, 1.35],
	[1.6, 0.75, 1.6, 0.75, 1.45],
	[1.6, 0.75, 1.55, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.4, 0.8, 1.25, 0.8],
]


## The original rings own LoD2 and OSM suppression on both city paths.
func _find_ratuszowa_targowa_west() -> void:
	for key: String in RATUSZOWA_TARGOWA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in RATUSZOWA_TARGOWA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() == RATUSZOWA_TARGOWA_OUTLINES[key].size():
			_add_site(key, outlines)
			sites[-1]["quiet"] = true


func _build_ratuszowa_targowa_west(site: Dictionary) -> void:
	var outlines: Array = site["zone"]
	_g = _ground_under(outlines[0])
	_mode = M_STONE
	match site["key"]:
		"ratuszowa_10":
			_ratuszowa_10_massing()
		"ratuszowa_12_14":
			_ratuszowa_12_14_massing(outlines)
		"targowa_west_83":
			_targowa_west_83_massing()
		"targowa_west_81":
			_targowa_west_81_massing(outlines)


func _ratuszowa_10_massing() -> void:
	kit_front(Vector2(417.8, -2524.1), Vector2(471.5, -2564.2))
	_b = -_b  # Positive v points out towards Ratuszowa.
	var roof := Color("#53555c")
	var body := _lpoly([[0, 0], [4.8, 0], [5.2, -0.79], [61.8, -0.79],
		[62.1, 0], [67.0, 0], [66.54, -9.50], [0.46, -9.58]])
	_prism(body, _g - 1.25, _g + 10.8, RATUSZOWA_10_WALL, roof)
	var coping := RATUSZOWA_10_WALL.lightened(0.22)
	_parapet(body, _g + 10.8, 0.48, coping)
	_strip(_ring_out(body, -0.32), body, _g + 11.28, coping)
	_collide(body)
	var stairs: Array[PackedVector2Array] = []
	for u: float in [6.9, 20.2, 33.7, 47.1, 60.1]:
		var stair := _lrect(Rect2(u - 1.54, -1.05, 3.08, 2.08))
		_prism(stair, _g - 1.25, _g + 10.1, RATUSZOWA_10_STAIR, roof.lightened(0.08))
		_collide(stair)
		stairs.append(stair)
		_lbox(u + 1.8, -4.8, 1.05, 0.52, _g + 10.8, _g + 11.62, roof.lightened(0.31))
		kit_chimney(u + 3.25, -5.28, _g + 10.8, 0.64, Color("#858079"), 0.65)
	_ratuszowa_10_fronts(body, stairs)


func _ratuszowa_12_14_massing(outlines: Array) -> void:
	kit_front(Vector2(496.4, -2561.0), Vector2(509.6, -2570.2))
	_b = -_b
	var roof := Color("#575658")
	var tower := _simplify(outlines[0], 0.36)
	var cornice := _ring_out(tower, 0.42)
	var deck := _ring_out(cornice, -0.48)
	_prism(tower, _g - 1.2, _g + 24.80, RATUSZOWA_12_STONE, Color.TRANSPARENT)
	_prism(cornice, _g + 24.80, _g + 25.55, Color("#756953"), Color.TRANSPARENT)
	_cap(deck, _g + 25.55, roof)
	_strip(deck, cornice, _g + 25.55, RATUSZOWA_12_STONE.lightened(0.18))
	_soffit(cornice, _g + 24.80, Color("#756953"))
	_lbox(8.1, -8.4, 5.65, 5.78, _g + 25.55, _g + 28.1, RATUSZOWA_12_STONE, M_STONE, roof)
	_lbox(10.1, -8.9, 0.78, 0.69, _g + 28.1, _g + 28.8, RATUSZOWA_12_STONE.darkened(0.23))
	_collide(tower)

	var porch := _lrect(Rect2(0.62, -18.8, 14.6, 5.9))
	_prism(porch, _g - 1.2, _g + 3.8, RATUSZOWA_12_STONE.darkened(0.16), roof)
	_collide(porch)
	_ratuszowa_12_fronts(tower, porch)

	var pavilion_rings := Geometry2D.merge_polygons(outlines[1], outlines[2])
	_g = _ground_under(outlines[1])
	for raw: PackedVector2Array in pavilion_rings:
		var pavilion := _simplify(raw, 0.22)
		_prism(pavilion, _g - 1.2, _g + 4.7, RATUSZOWA_14_WALL, Color("#4d4b4a"))
		_collide(pavilion)
		_ratuszowa_14_fronts(pavilion)


func _targowa_west_83_massing() -> void:
	kit_front(Vector2(543.3, -2569.0), Vector2(611.3, -2456.2))
	var roof := Color("#565961")
	# The OSM street edge has two shallow changes of bearing and eight stair tabs.
	# Separate the tabs so their solid tops sit below the continuous roof rim.
	var body := PackedVector2Array([
		Vector2(543.3, -2569.0), Vector2(546.8, -2565.4),
		Vector2(558.8, -2547.1), Vector2(576.2, -2519.6),
		Vector2(581.2, -2512.0), Vector2(585.5, -2503.2),
		Vector2(589.4, -2492.4), Vector2(600.5, -2474.6), Vector2(611.3, -2456.2),
		Vector2(604.9, -2452.1), Vector2(592.1, -2471.2), Vector2(583.1, -2486.7),
		Vector2(580.0, -2494.2), Vector2(576.3, -2504.0), Vector2(566.8, -2518.9),
		Vector2(552.5, -2539.7), Vector2(537.0, -2565.0),
	])
	var passage := _lrect(Rect2(49.8, -22.0, 5.4, 44.0))
	for base: PackedVector2Array in Geometry2D.clip_polygons(body, passage):
		_prism(base, _g - 1.2, _g + 2.65, TARGOWA_83_WALL, Color.TRANSPARENT)
		_collide(base)
	for opening: PackedVector2Array in Geometry2D.intersect_polygons(body, passage):
		_soffit(opening, _g + 2.65, TARGOWA_83_WALL.darkened(0.20))
	_prism(body, _g + 2.65, _g + 14.2, TARGOWA_83_WALL, roof)
	var coping := TARGOWA_83_WALL.lightened(0.18)
	_parapet(body, _g + 14.2, 0.50, coping)
	_strip(_ring_out(body, -0.34), body, _g + 14.7, coping)
	var pier := _lrect(Rect2(52.12, 0.05, 0.45, 0.45))
	_prism(pier, _g - 1.2, _g + 2.65, TARGOWA_83_STAIR, Color.TRANSPARENT)
	_collide(pier)
	for p: Vector2 in [Vector2(543.7, -2561.0), Vector2(551.4, -2549.7), Vector2(559.3, -2537.1),
			Vector2(567.7, -2524.1), Vector2(576.2, -2512.0), Vector2(583.7, -2496.4),
			Vector2(589.8, -2483.7), Vector2(598.0, -2470.0), Vector2(604.6, -2459.0)]:
		var at := _local(p)
		_lbox(at.x, at.y, 0.96, 0.55, _g + 14.2, _g + 14.92, roof.lightened(0.27))

	_targowa_83_street(body)
	_targowa_83_court(body)
	for span: Array in TARGOWA_83_STAIRS:
		var a: Vector2 = span[0]
		var b: Vector2 = span[1]
		var width := kit_front_out(a, b, Vector2(0.85, -0.52))
		var stair := _lrect(Rect2(0, -0.45, width, 2.16))
		_prism(stair, _g - 1.2, _g + 13.35, TARGOWA_83_STAIR, roof.lightened(0.08))
		_collide(stair)
		var edge := _edge_facing(stair, Vector2(0.52, 0.85), 1.8)
		var p := stair[edge]
		var q := stair[(edge + 1) % stair.size()]
		var run := kit_front_out(p, q, _out(stair, p, q))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		var frame := Color("#edece5")
		kit_door(run * 0.5, _g + 0.06, 1.95, 0.46, TARGOWA_83_STAIR, Color("#5a4d41"))
		kit_crown_band(_g + 2.32, _g + 2.75, N19_ENTRY, run * 0.5 - 0.40, run * 0.5 + 0.40)
		kit_stair_strip(run * 0.5, _g + 2.75, _g + 12.93, 0.40, frame, N19_GLASS, 1.27)


func _targowa_west_81_massing(outlines: Array) -> void:
	kit_front(Vector2(608.3, -2401.2), Vector2(640.8, -2425.2))
	var roof := Color("#585a62")
	var service_roof := Color("#48474b")
	var tower := _simplify(outlines[0], 0.18)
	_prism(tower, _g - 1.2, _g + 29.8, TARGOWA_81_WALL, roof)
	var coping := TARGOWA_81_WALL.darkened(0.11)
	_parapet(tower, _g + 29.8, 0.45, coping)
	_strip(_ring_out(tower, -0.29), tower, _g + 30.25, coping)
	_collide(tower)

	# The broad low room occupies the inland half of the top.
	_lbox(20.3, -10.5, 17.65, 4.15, _g + 29.8, _g + 32.0, TARGOWA_81_WALL.darkened(0.21), M_STONE, service_roof)
	_lbox(20.3, -4.2, 17.80, 1.70, _g + 29.8, _g + 30.58, roof, M_STONE, roof.lightened(0.12))

	var podium := _simplify(outlines[1], 0.18)
	var garage_head: PackedVector2Array = outlines[2]
	_prism(podium, _g - 1.2, _g + 4.1, TARGOWA_81_WALL.darkened(0.23), service_roof)
	_collide(podium)
	_prism(garage_head, _g - 1.2, _g + 5.7, TARGOWA_81_WALL.darkened(0.11), roof)
	_collide(garage_head)

	for i in [3, 4]:
		var cover: PackedVector2Array = outlines[i]
		var ground := _ground_under(cover)
		_prism(cover, ground - 0.8, ground + 0.32, TARGOWA_81_WALL.darkened(0.27), service_roof)
	_targowa_81_fronts(tower)


## The street groups stop at the projecting stairs. Glazing turns onto each stair's return.
func _ratuszowa_10_fronts(body: PackedVector2Array, stairs: Array[PackedVector2Array]) -> void:
	var frame := Color("#efede7")
	var rows := [_g + 1.25, _g + 4.41, _g + 7.53]
	kit_front(body[0], body[5])
	_b = -_b
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	var groups := [
		[0.7, 4.65, 0.0, [1.15]],
		[8.65, 18.55, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[21.95, 32.04, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[35.46, 45.45, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[48.87, 58.48, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[62.12, 66.65, 0.0, [1.1, 0.8, 1.1]],
	]
	for group: Array in groups:
		var rhythm: Array = group[3]
		kit_face(group[2])
		var centres := kit_rhythm(group[0], group[1], rhythm)
		for i in centres.size():
			var hw := 0.69 if rhythm[i] > 1.0 else 0.44
			for y: float in rows:
				kit_casement(centres[i], y, 1.38, hw, frame, N19_GLASS, Bars.MULLION)
		kit_shade(group[0], group[1], _g + 10.68, 0.32, RATUSZOWA_10_WALL)
		kit_shade(group[0], group[1], _g + 0.69, 0.67, RATUSZOWA_10_STAIR.darkened(0.23))

	var rear := kit_front_out(body[6], body[7], _out(body, body[6], body[7]))
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	kit_panes(_spread(1.1, rear - 1.1, 21), rows, 1.32, 1.29, N19_GLASS)
	kit_shade(0.10, rear - 0.10, _g + 10.68, 0.29, RATUSZOWA_10_WALL)

	var gable := kit_front_out(body[5], body[6], _out(body, body[5], body[6]))
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	kit_casements(kit_rhythm(1.45, gable - 1.65, [1.0, 0.85]), rows, 1.29, 0.56,
			frame, N19_GLASS, Bars.MULLION)
	kit_shade(0.10, gable - 0.10, _g + 0.69, 0.67, RATUSZOWA_10_STAIR.darkened(0.23))

	for stair: PackedVector2Array in stairs:
		var edge := _edge_facing(stair, Vector2(0.8, -0.6), 1.7)
		var a := stair[edge]
		var b := stair[(edge + 1) % stair.size()]
		var width := kit_front_out(a, b, _out(stair, a, b))
		kit_night("flats_warm", 10.1)
		kit_flat(6.0)
		kit_door(width * 0.49, _g + 0.06, 1.95, 0.4, RATUSZOWA_10_STAIR, Color("#5c4940"))
		kit_crown_band(_g + 2.27, _g + 2.61, N19_ENTRY, width * 0.49 - 0.43, width * 0.49 + 0.43)
		kit_stair_strip(width * 0.49, _g + 2.63, _g + 9.74, 0.43, frame, N19_GLASS, 1.20)


func _ratuszowa_12_fronts(tower: PackedVector2Array, porch: PackedVector2Array) -> void:
	var frame := Color("#eeece3")
	var rows: Array[float] = []
	for floor in 7:
		rows.append(_g + 4.55 + floor * 2.92)
	var west := Vector2(-0.81, 0.59)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var normal := _out(tower, a, b)
		var length := a.distance_to(b)
		if length < 7.0 and (length < 3.0 or normal.dot(west) < 0.96):
			continue
		var width := kit_front_out(a, b, normal)
		kit_night("flats_warm", 24.8)
		kit_flat(5.0)
		if normal.dot(Vector2(0.57, 0.82)) > 0.94:
			kit_panes(_spread(0.55, width * 0.66, 3), rows, 1.02, 1.48, N19_GLASS)
			kit_stair_strip(width * 0.85, _g + 4.88, _g + 22.6, 0.21, frame, N19_GLASS, 2.53)
			kit_crown_band(_g + 4.40, _g + 4.86, N19_ENTRY, width * 0.85 - 0.21, width * 0.85 + 0.21)
		else:
			var rhythm := [1, 1, 1, 1, 1]
			if normal.dot(west) > 0.96:
				rhythm = [1] if width < 5.0 else [0.8, 1.0, 1.0, 0.8]
			elif normal.dot(Vector2(0.81, -0.59)) > 0.96:
				rhythm = [-0.45, 1, 1, 1, 1, 1, -0.45]
			kit_casements(kit_rhythm(0.33, width - 0.33, rhythm), rows, 1.66, 0.47,
					frame, N19_GLASS, Bars.MULLION)
		kit_shade(0.10, width - 0.10, _g + 24.77, 0.55, RATUSZOWA_12_STONE)

	var edge := _edge_facing(porch, Vector2(0.57, 0.82), 8.0)
	var a := porch[edge]
	var b := porch[(edge + 1) % porch.size()]
	var width := kit_front_out(a, b, _out(porch, a, b))
	kit_shade(0.12, width - 0.12, _g + 3.68, 0.26, RATUSZOWA_12_STONE)
	var entrance := width * 0.48
	_kquad(entrance - 1.41, entrance + 1.41, _g + 0.05, _g + 2.69, 0.03, frame)
	kit_lobby(entrance - 1.31, entrance + 1.31, 2.61, N19_ENTRY)
	_kquad(entrance - 0.04, entrance + 0.04, _g + 0.12, _g + 2.61, 0.15, frame)
	for u: float in [width * 0.19, width * 0.78]:
		kit_door(u, _g + 0.05, 2.13, 0.48, RATUSZOWA_12_STONE, Color("#6e4e3d"))


func _ratuszowa_14_fronts(pavilion: PackedVector2Array) -> void:
	var street := _edge_facing(pavilion, Vector2(-0.58, -0.82), 24.0)
	var a := pavilion[street]
	var b := pavilion[(street + 1) % pavilion.size()]
	var width := kit_front_out(a, b, _out(pavilion, a, b))
	kit_night("industrial", 4.7)
	var rhythm := [-0.7, 1.15, 1, 1, 1, 1.15, 1, 1.15, 1, 0.85]
	var cols := kit_rhythm(0.75, width - 0.75, rhythm)
	var trim := Color("#9b9180")
	var fascia := Color("#77695b")
	for i in cols.size():
		var u := cols[i]
		if i in [1, 3, 6]:
			kit_shade(u - 1.12, u + 1.12, _g + 2.98, 1.35, trim)
		else:
			kit_shopfront(u, _g + 0.85, _g + 2.98, 1.13, trim, Color("#595a54"), fascia)
	kit_shade(0.19, width - 0.19, _g + 4.59, 0.33, RATUSZOWA_14_WALL)
	kit_shade(0.19, width - 0.19, _g + 0.53, 0.51, fascia)

	var end := _edge_facing(pavilion, Vector2(0.81, -0.59), 4.5)
	if end < 0:
		return
	a = pavilion[end]
	b = pavilion[(end + 1) % pavilion.size()]
	width = kit_front_out(a, b, _out(pavilion, a, b))
	var end_bays := kit_rhythm(0.43, width - 0.43, [1, 0.75, -1])
	kit_door(end_bays[0], _g + 0.06, 2.25, 0.48, trim, fascia)
	kit_shade(end_bays[1] - 0.47, end_bays[1] + 0.47, _g + 2.87, 1.17, trim)


## Count the groups between the shafts along the street, then put each bay on the exact wall plane.
func _targowa_83_street(body: PackedVector2Array) -> void:
	var origin := body[0]
	var along := (body[8] - origin).normalized()
	var frame := Color("#edece5")
	var placed: Array[Vector2] = []
	for group in TARGOWA_83_RHYTHMS.size():
		var left: Vector2 = origin if group == 0 else TARGOWA_83_STAIRS[group - 1][1]
		var right: Vector2 = body[8] if group == TARGOWA_83_STAIRS.size() else TARGOWA_83_STAIRS[group][0]
		var rhythm: Array = TARGOWA_83_RHYTHMS[group]
		var centres := kit_rhythm((left - origin).dot(along) + 0.28, (right - origin).dot(along) - 0.28, rhythm)
		for i in centres.size():
			placed.append(Vector2(centres[i], 0.45 if rhythm[i] < 1.0 else 1.18))

	for edge in 8:
		var a := body[edge]
		var b := body[edge + 1]
		var from := (a - origin).dot(along)
		var to := (b - origin).dot(along)
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		kit_shade(0.04, width - 0.04, _g + 14.06, 0.41, TARGOWA_83_WALL)
		if to < 49.8 or from > 55.2:
			kit_shade(0.05, width - 0.05, _g + 0.64, 0.61, TARGOWA_83_STAIR.darkened(0.30))
		var bays: Array[Vector2] = []
		for bay: Vector2 in placed:
			if bay.x >= from and bay.x < to:
				bays.append(bay)
		# At a kink, give each window its own strip of wall before fitting its frame.
		for i in bays.size():
			var bay := bays[i]
			var left := from if i == 0 else (bays[i - 1].x + bay.x) * 0.5
			var right := to if i + 1 == bays.size() else (bays[i + 1].x + bay.x) * 0.5
			var wall_scale := width / (to - from)
			var hw := minf(bay.y, (right - left) * wall_scale * 0.5 - 0.12)
			var inset := (hw + 0.12) / wall_scale
			var position := clampf(bay.x, left + inset, right - inset)
			var u := _local(a.lerp(b, (position - from) / (to - from))).x
			var bars := Bars.MULLION if bay.y < 0.5 else Bars.THIRDS
			for floor in 4:
				if floor == 0 and position + hw > 49.70 and position - hw < 55.30:
					continue
				kit_casement(u, _g + 1.06 + floor * 3.25, 1.50, hw, frame, N19_GLASS, bars, false)


func _targowa_83_court(body: PackedVector2Array) -> void:
	var along := (body[8] - body[0]).normalized()
	var rows := [_g + 1.11, _g + 4.36, _g + 7.61, _g + 10.86]
	for i in range(8, body.size()):
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		if i == 8 or i == body.size() - 1:
			kit_casements(kit_rhythm(0.8, width - 0.8, [1, 0.75, 1]), rows, 1.43, 0.47,
					Color("#edece5"), N19_GLASS, Bars.MULLION, false)
			continue
		for u: float in _spread(0.52, width - 0.52, maxi(1, roundi(width / 3.42))):
			var station := (_w(u, 0.0) - body[0]).dot(along)
			var sills := rows.slice(1) if station > 48.95 and station < 56.05 else rows
			kit_panes([u], sills, minf(1.50, width * 0.39), 1.43, N19_GLASS)


func _targowa_81_fronts(tower: PackedVector2Array) -> void:
	var pale := Color("#f9f7f0")
	var rail := Color("#807569")
	var rows: Array[float] = []
	for floor in 8:
		rows.append(_g + 4.85 + floor * 3.1)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var normal := _out(tower, a, b)
		var width := kit_front_out(a, b, normal)
		kit_night("panel_estate", 29.8)
		kit_flat(6.0)
		kit_shade(0.10, width - 0.10, _g + 29.71, 0.31, TARGOWA_81_WALL)
		if normal.dot(Vector2(0.59, 0.80)) > 0.96:
			_targowa_81_square(width, rows, pale, rail)
		elif normal.dot(Vector2(0.81, -0.59)) > 0.96:
			var stair := width * 0.47
			kit_stair_strip(stair, _g + 4.45, _g + 29.05, 0.32, pale, N19_GLASS, 3.07)
			kit_crown_band(_g + 3.91, _g + 4.43, Color("#657681"), stair - 0.31, stair + 0.31)
			kit_casements(kit_rhythm(0.55, width - 0.55, [1, 0.75, -1.5, 0.75, 1]),
					[_g + 0.88, _g + 3.92], 1.04, 0.54, pale, N19_GLASS, Bars.MULLION, false)
		elif normal.dot(Vector2(-0.81, 0.59)) > 0.96:
			var bays := kit_rhythm(0.35, width - 0.35, [-0.8, 1.4, 0.85, 1.4, -0.75])
			for y: float in rows:
				kit_casement(bays[0], y, 1.43, 0.86, pale, N19_GLASS, Bars.THIRDS)
				kit_loggia(bays[1], y - 0.73, 2.31, 0.78, Rail.SCREEN, rail, TARGOWA_81_WALL, N19_GLASS)
				kit_casement(bays[2], y, 1.43, 0.86, pale, N19_GLASS, Bars.THIRDS)
			kit_night("retail_podium", 3.2)
			var door := width * 0.40
			_targowa_81_shop(door, 2.55, 2.15, Color("#6a6357"), Color("#846e55"), Color("#584840"))
			_targowa_81_bistro_sign(door)
		else:
			kit_panes(_spread(1.15, width - 1.15, 15), rows, 1.49, 1.39, N19_GLASS)


func _targowa_81_square(width: float, rows: Array[float], frame: Color, rail: Color) -> void:
	var rhythm := [0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.15]
	var bays := kit_rhythm(0.28, width - 0.28, rhythm)
	for y: float in rows:
		for i in bays.size():
			if i % 2 == 0:
				kit_loggia(bays[i], y - 0.73, 2.31, 0.81, Rail.SCREEN, rail, TARGOWA_81_WALL, N19_GLASS)
			else:
				kit_casement(bays[i], y, 1.43, 1.02 if i < 13 else 0.87, frame, N19_GLASS, Bars.THIRDS)

	var frame_dark := Color("#665a4e")
	kit_shade(0.20, width - 0.20, _g + 4.1, 0.79, frame_dark)
	kit_ledge(0.20, width - 0.20, _g + 3.32, 0.13, frame_dark, 0.28)
	kit_night("retail_podium", 3.2)
	var shops := kit_rhythm(0.75, width - 5.28, [1.2, 0.85, 1.1, 0.8, 1.4, 0.85, 1.2])
	for i in shops.size():
		_targowa_81_shop(shops[i], 2.60, 1.53 if i in [1, 3, 5] else 2.0,
				frame_dark, Color("#88745b"), rail)

	var door := width - 2.65
	_kquad(door - 1.16, door + 1.16, _g + 0.08, _g + 2.76, 0.04, frame_dark)
	kit_lobby(door - 1.06, door + 1.06, 2.66, N19_ENTRY)
	_kquad(door - 0.04, door + 0.04, _g + 0.1, _g + 2.66, 0.15, frame)


## The deep shop glass follows closing hours while its residential neighbour stays lit.
func _targowa_81_shop(u: float, head: float, hw: float, frame: Color, glass: Color, fascia: Color) -> void:
	kit_shopfront(u, _g + 0.13, _g + head, hw, frame, glass, fascia)
	kit_lobby(u - hw + 0.08, u + hw * 0.4 - 0.04, head - 0.08, glass, true)
	kit_lobby(u + hw * 0.4 + 0.04, u + hw - 0.08, head - 0.08, glass, true)


## CHLUPKA (Little Slurp), a small painted restaurant fascia on Kameralna.
func _targowa_81_bistro_sign(u: float) -> void:
	var word := "CHLUPKA"
	var pixel := 0.071
	var start := u - PixelFont.width(word) * pixel * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var left := start + x * pixel
		var top := _g + 3.13 - (row - PixelFont.BODY) * pixel
		_kquad(left, left + pixel, top - pixel, top, 0.11, Color("#efd8b8")))
