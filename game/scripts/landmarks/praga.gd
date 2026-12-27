extends "res://scripts/landmarks/shared.gd"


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
	# OpenStreetMap's metre-high parapets of the four sunken courts (a `steps` part from 5 to 6 m over a
	# podium the map draws flat) lay across the promenade as dark bars: the site takes their place.
	var zones: Array[PackedVector2Array] = [zone, arka_zone]
	for b: Dictionary in data["buildings"]:
		if str(b.get("kind", "")) == "steps" and absf(float(b["h"]) - 6.0) < 0.1 and absf(float(b["mh"]) - 5.0) < 0.1:
			var bar := _pts(b["p"])
			if bar[0].distance_to(centre) < 200.0:
				zones.append(Geometry2D.convex_hull(bar))
	_add_site("stadium", zones)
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
## quilted membrane ringing the open middle, two tiers of red seats round
## a striped pitch, and the needle with the folded roof hanging over the centre on its cables.
## The outline at every angle comes from the mapped masts; heights from the mapped parts
## (roof rim 44-46.2 m, mast tips 60 m, upper tier 19-38.5 m, hub 37-43 m, folded roof
## 55-63 m, needle 30-100 m, over the street round it).
## The promenade's inner and outer edges, in inner-mast radii (the concourse glass is at 0.935).
const PROM_FROM := 0.955
## The roof's opening, half sizes along and across the pitch (the polycarbonate band's inner edge in
## the 3D Tiles top view, 2026-11-28), and the band's width.
const STADIUM_OPEN := Vector2(62.0, 46.0)
const STADIUM_BAND := 5.0
const STADIUM_TIP := Color(0.96, 0.97, 1.0)
## The halo round a mast tip: a third of the tip's own light. At full strength the 72 halos ran
## together into a string of beads over the bowl (F, 2026-12-26); the night photos show small points.
const STADIUM_TIP_HALO := Color(0.30, 0.32, 0.36)
## Night-only gold lines on the stairs and the promenade's edge (F's drone photo), hidden by day.
const STADIUM_GOLD := Color("#b5641f")
const M_GOLD_LINE := M_LAMP + 0.125
## Floodlit seats and grass: plain by day, lit in their own colour at night.
const M_BOWL_LIT := M_MEMBRANE + 0.5
## The roof and pale concrete from the open ortho and h092. The red gate heads,
## blue lettering, grey compression struts and dark glazing are clearest in 3.jpg.
const STADIUM_CLOTH := Color("#eef3fa")
const STADIUM_GLAZE := Color("#46525c")
const STADIUM_GATE := Color("#e7343a")
const STADIUM_SIGN := Color("#233960")
const STADIUM_PROP := Color("#a7afb9")
const STADIUM_GLASS := Color("#293644")
const STADIUM_WIRE := Color("#697481")
## The frozen Adreno shader measures a cell in these UV units. Both shaders see
## two cells per surveyed bay and ten rows regardless of local terrain height.
const STADIUM_BAY_U := 2.0 * 3.2
const STADIUM_HEIGHT_V := 10.0 * 1.6
const STADIUM_LAMP := Color("#fff1cf")
## The stairs' light lines (pale sand by day, warm at night), on the mapped stairs within STAIR_REACH m of the centre.
const STADIUM_STAIR := Color("#c5bfb2")
const STAIR_REACH := 270.0
## The stairs' light lines: one per step (F's drone photo, 2026-11-21).
const STAIR_STEP := 0.6
## The handrail light: its height over the treads and its bright warm white (F's night photo).
const STAIR_RAIL := 0.95
const STADIUM_RAIL := Color("#ded6c4")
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
## The Arka (F's photos, 2026-11-21): the entrance under the stadium's east plaza, between its
## two stair blocks (service road 2082). The mouth's centre, the way out (east), the front
## wall's half width and top, the opening's half width and the springing of its arch.
const ARKA_AT := Vector2(1650.0, -703.5)
const ARKA_OUT := Vector2(0.86, -0.51)
const ARKA_HALF := 9.0
const ARKA_TOP := 10.5
const ARKA_OPEN := 6.5
const ARKA_RIM := 0.9
const ARKA_DEPTH := 1.5
## Where the headwall stands: this far back along the cut from ARKA_AT (the terrain rises there).
const ARKA_BACK := 25.5
const ARKA_SPRING := 3.3
const ARKA_RISE := 2.7
const ARKA_GRANITE := Color("#6e655a")
const ARKA_WHITE := Color("#e9e6df")
const PROM_TO := 1.04
## The promenade's kerb is solid where it is higher than this over the ground (m).
const PROM_STEP := 0.35


func _build_stadium(site: Dictionary) -> void:
	var inner: Array[Vector2] = site["inner"]
	var outer: Array[Vector2] = site["outer"]
	var c: Vector2 = site["centre"]
	var n := inner.size()
	var street := INF
	for v in outer:
		var q: Vector2 = c + ((v as Vector2) - c) * 1.25
		street = minf(street, map.terrain_height(q.x, q.y))
	_g = street
	var pitch: float = map.terrain_height(c.x, c.y)
	var roof_y := street + 44.0
	var skin_top := roof_y - 0.45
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
		inset.append(vi.lerp(vo, 0.64))
		foot.append(map.terrain_height(vi.x, vi.y) + 6.0)
	# The opening (3D Tiles top view, 2026-11-28): the polycarbonate band's inner edge lies 62 m
	# along and 46 m across from the centre, not 70 x 54 (the band's outer edge plus 3 m).
	var hole: PackedVector2Array = oblong.call(STADIUM_OPEN.x, STADIUM_OPEN.y, 4.0)
	## Count panels in the two bands together. The bottom follows the original crest,
	## so a cut in the bank never clips a row or introduces a seam between bays.
	_mode = M_WEAVE
	for k in n:
		var k1 := (k + 1) % n
		var u := STADIUM_BAY_U * k
		var u1 := STADIUM_BAY_U * (k + 1)
		var split := 0.45 * STADIUM_HEIGHT_V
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
		_quad(p0, p1, m1, m0, nrm, Color.WHITE, Vector2(u, 0), Vector2(u1, 0),
				Vector2(u1, split), Vector2(u, split), STADIUM_HEIGHT_V)
		_quad(m0, m1, t1, t0, (nrm + Vector3(0, -0.25, 0)).normalized(), Color.WHITE,
				Vector2(u, split), Vector2(u1, split), Vector2(u1, STADIUM_HEIGHT_V),
				Vector2(u, STADIUM_HEIGHT_V), STADIUM_HEIGHT_V)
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
		# The kerb stops a car wherever it stands higher than a step (rule R2).
		if maxf(deck[k] - ka, deck[k1] - kb) > PROM_STEP + 0.3:
			map._solid(&"landmark", [Vector3(a1.x, ka, a1.y), Vector3(b1.x, kb, b1.y), Vector3(b1.x, deck[k1], b1.y),
					Vector3(a1.x, ka, a1.y), Vector3(b1.x, deck[k1], b1.y), Vector3(a1.x, deck[k], a1.y)], _r2)
	## Centre the three-bay sign and its stair on the Arka, independent of the
	## starting index in the survey. The second entrance is half a turn away.
	var arka_bay := 0
	var best := -INF
	for k in n:
		var alignment := (dirs[k] + dirs[(k + 1) % n]).normalized().dot(ARKA_OUT)
		if alignment > best:
			best = alignment
			arka_bay = k
	## The lower gallery behind the steel: warm light at the gates, dark glass between
	## them, so the red and white basket floats over a dark gap as it does at night.
	var glass: PackedVector2Array = scaled.call(0.935)
	kit_night("glass_lantern")
	for k in n:
		var k1 := (k + 1) % n
		var bay := posmod(k - arka_bay, n / 2)
		var span := kit_front_out(glass[k], glass[k1], dirs[k])
		kit_flat(0.0)  # Profile: glass_lantern
		var low := minf(foot[k], foot[k1]) - 7.5
		var high := maxf(foot[k], foot[k1]) + 0.5
		var gate_y := (deck[k] + deck[k1]) * 0.5 + 2.85
		# The arcade is dark in the night photos; only the gates are lit.
		_kquad(0.0, span, low, gate_y, 0.0, STADIUM_GLASS, M_PAVILION + (0.75 if bay % 4 == 1 else 0.96875))
		_kquad(0.0, span, gate_y, high, 0.0, STADIUM_GLASS, M_PAVILION + 0.96875)
		var vi: Vector2 = inner[k]
		_beam(Vector3(vi.x, deck[k] - 0.25, vi.y), Vector3(base[k].x, foot[k], base[k].y),
				0.68, STADIUM_PROP)
		_collide_span(_circle(vi, 0.7, 4), deck[k] - 0.3, deck[k] + 1.3)
		if bay % 4 == 1:
			kit_canopy(span * 0.5, gate_y, span * 0.41, 2.35, STADIUM_GATE, STADIUM_GLASS, true)
		## The cross flights are visible through the open arcade on the two signed
		## fronts and at the southern gate. Their upper ends enter the basket.
		if bay in [0, 4, 8, n / 2 - 4] or k == (arka_bay + 13) % n:
			var bottom := _w(span + 0.5, 3.85)
			var landing := _w(-0.5, 3.85)
			var y0 := minf(deck[k], deck[k1]) - 0.12
			var y1 := y0 + 6.1
			kit_stair_flight(bottom, landing, y0, y1, 2.4, 34, PORTAL_CONCRETE)
			var low_end := PackedVector2Array([_w(span + 0.5, 2.5), _w(span - 2.0, 2.5), _w(span - 2.0, 5.2), _w(span + 0.5, 5.2)])
			_collide_span(low_end, y0 - 0.3, y0 + 1.3)
			for depth: float in [2.65, 5.05]:
				var start := _w(span + 0.5, depth)
				var end := _w(-0.5, depth)
				_beam(Vector3(start.x, y0 - 0.08, start.y), Vector3(end.x, y1 - 0.08, end.y),
						0.46, STADIUM_PROP)
	_mode = M_STONE
	# F's night photos (2026-11-21): lamp posts round the promenade's outer edge, one every
	# other mast, and lines of warm light across the mapped stairs down the embankment.
	for k in range(0, n, 2):
		var lp: Vector2 = c + ((inner[k] as Vector2) - c) * (PROM_TO - 0.008)
		_prism(_circle(lp, 0.12, 4), deck[k], deck[k] + 4.6, Color("#3a3c40"), Color("#3a3c40"), M_STONE, M_STONE)
		_prism(_circle(lp, 0.32, 4), deck[k] + 4.6, deck[k] + 5.0, STADIUM_LAMP, STADIUM_LAMP, M_LAMP, M_LAMP)
	## Pale stone in h092, washed warm in the drone view, including after each portal.
	_mode = M_STONE_LIT
	for k in n:
		var k1 := (k + 1) % n
		var ea: Vector2 = c + ((inner[k] as Vector2) - c) * PROM_TO
		var eb: Vector2 = c + ((inner[k1] as Vector2) - c) * PROM_TO
		var ia: Vector2 = c + ((inner[k] as Vector2) - c) * (PROM_TO - 0.006)
		var ib: Vector2 = c + ((inner[k1] as Vector2) - c) * (PROM_TO - 0.006)
		_quad(Vector3(ia.x, deck[k] + 0.025, ia.y), Vector3(ib.x, deck[k1] + 0.025, ib.y),
				Vector3(eb.x, deck[k1] + 0.025, eb.y), Vector3(ea.x, deck[k] + 0.025, ea.y), Vector3.UP, STADIUM_STAIR)
		# No higher than this: on the low kerbs 4 cm more is bumper height (check_colliders --through).
		_mode = M_GOLD_LINE
		_quad(Vector3(ia.x, deck[k] + 0.05, ia.y), Vector3(ib.x, deck[k1] + 0.05, ib.y),
				Vector3(eb.x, deck[k1] + 0.05, eb.y), Vector3(ea.x, deck[k] + 0.05, ea.y), Vector3.UP, STADIUM_GOLD)
		_mode = M_STONE_LIT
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
		## The paired courts have short mapped links (1.9–2.6 m). They
		## cross the paving and do not carry the bank flights' lit rails.
		if run_len < 3.0:
			continue
		var e := (s1 - s0) / run_len
		var side := Vector2(-e.y, e.x)
		var half := side * w * 0.47
		# F's drone photo (2026-11-21): every step's nosing glows, so a flight reads as a
		# block of gold lines from the air; a lit strip runs down both of its edges.
		var t := 0.3
		var gold := false
		while t < run_len - 0.2:
			# Every other nosing is a gold line that only shows at night; the pale ones stay by day.
			_mode = M_GOLD_LINE if gold else M_STONE_LIT
			var tone := STADIUM_GOLD if gold else STADIUM_STAIR
			gold = not gold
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
							Vector3(m1.x + g1.x, y1, m1.y + g1.y), Vector3(m1.x + g0.x, y1, m1.y + g0.y), Vector3.UP, tone)
			else:
				_quad(Vector3(m0.x - half.x, y0, m0.y - half.y), Vector3(m0.x + half.x, y0, m0.y + half.y),
						Vector3(m1.x + half.x, y1, m1.y + half.y), Vector3(m1.x - half.x, y1, m1.y - half.y), Vector3.UP, tone)
			t += STAIR_STEP
		_mode = M_STONE_LIT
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
				# The gold runs on the treads just inside the rail: at rail height it would be one more
				# drawn thing a car drives through (check_colliders --through).
				_mode = M_GOLD_LINE
				var o2: Vector2 = side * (w * 0.5 - 0.85) * sgn
				_quad(Vector3(q0.x + o1.x, h0 + 0.04, q0.y + o1.y), Vector3(q0.x + o2.x, h0 + 0.04, q0.y + o2.y),
						Vector3(q1.x + o2.x, h1 + 0.04, q1.y + o2.y), Vector3(q1.x + o1.x, h1 + 0.04, q1.y + o1.y), Vector3.UP, STADIUM_GOLD)
				_mode = M_STONE_LIT
				k = k2
		if w >= PORTAL_STAIR_W and run_len >= PORTAL_MIN_RUN:
			_stadium_portal(s0, s1, w)
			_mode = M_STONE_LIT
	_mode = M_STONE
	_stadium_arka()

	## The orthophoto shows eight concentric rows. Each bay shares its two
	## straight valley edges with its neighbours, right up to the open throat.
	var hole_y := roof_y - 3.5
	var valleys := PackedVector3Array()
	var tips := PackedVector3Array()
	for k in n:
		var vo: Vector2 = outer[k]
		valleys.append(Vector3(inset[k].x, roof_y, inset[k].y))
		tips.append(Vector3(vo.x, street + 60.0, vo.y))
	for k in n:
		var k1 := (k + 1) % n
		var a := valleys[k]
		var b := valleys[k1]
		var ia := Vector3(hole[k].x, hole_y, hole[k].y)
		var ib := Vector3(hole[k1].x, hole_y, hole[k1].y)
		var peak := kit_tensile_bay(a, b, ia, ib, 8, STADIUM_BAND, STADIUM_CLOTH, STADIUM_GLAZE)
		## A shallow scalloped soffit closes the skin. The railing shows sky
		## and membrane between its posts instead of an opaque grey fascia.
		var sa := Vector3(top[k].x, skin_top, top[k].y)
		var sb := Vector3(top[k1].x, skin_top, top[k1].y)
		var uv := Vector2(-1, -1)
		var apron: Array[Vector3] = [a, sa, sb, b]
		for j in 3:
			var normal := (apron[j] - peak).cross(apron[j + 1] - peak).normalized()
			_tri(peak, apron[j], apron[j + 1], normal if normal.y < 0 else -normal, STADIUM_PROP, uv, uv, uv, -1.0)
		var span := kit_front_out(top[k], top[k1], dirs[k])
		kit_railing(0, span, skin_top, roof_y + 1.85, STADIUM_WIRE, span / 3.0, 0.11, true)
		## The prop bears on the cable valley, inboard of the through column.
		## The ties in 3.jpg cross between neighbouring heads and rim nodes.
		var vi: Vector2 = inner[k]
		var tip := tips[k]
		_beam(Vector3(vi.x, deck[k] - 0.3, vi.y), tip, 0.46, Color("#e4e6ea"))
		_beam(a.move_toward(ia, 7.8), tip, 1.22, STADIUM_PROP, true, M_STONE, false, 0.26)
		var facing := Vector3(dirs[k].x, 0.46, dirs[k].y)
		kit_stay(tip, tips[k1], facing, 0.11, STADIUM_WIRE)
		kit_stay(tip, b, facing, 0.13, STADIUM_WIRE)
		kit_stay(tips[k1], a, facing, 0.13, STADIUM_WIRE)
		var lamp := tip + Vector3.UP * 0.24
		kit_aviation([lamp], 0.68, STADIUM_TIP)
		aviation_colours[lamp] = STADIUM_TIP_HALO
	## Two narrow carriers span four masts. Place the letters on the outward
	## side of the curve so the intermediate columns never cut through a glyph.
	for index: int in [arka_bay, (arka_bay + n / 2) % n]:
		var left := posmod(index - 1, n)
		var right := (index + 2) % n
		var span := kit_front_out(outer[left], outer[right], dirs[index])
		var y := street + 49.0
		var h := 4.2
		var word := "NARODOWY"
		var centres := kit_rhythm(0, span, [1, 1, 1, 1, 1, 1, 1, 1])
		for level: float in [y + 0.16, y + h - 0.16]:
			var start := _w(0, 0.35)
			var end := _w(span, 0.35)
			_beam(Vector3(start.x, level, start.y), Vector3(end.x, level, end.y), 0.18, STADIUM_PROP)
			for j: int in [left, right]:
				var vi: Vector2 = inner[j]
				var anchor := Vector3(vi.x, deck[j] - 0.3, vi.y)
				var mount := anchor.lerp(tips[j], (level - anchor.y) / (tips[j].y - anchor.y))
				var point := start if start.distance_squared_to(vi) < end.distance_squared_to(vi) else end
				_beam(mount, Vector3(point.x, level, point.y), 0.15, STADIUM_PROP)
		for j in word.length():
			kit_face(0.44)
			kit_letters(word[j], centres[j], y, h, STADIUM_SIGN, M_STONE, true)
			kit_face(0.50)
			kit_letters(word[j], centres[j], y, h, STADIUM_TIP, M_NIGHT_LAMP, true)
	# The bowl, from the pitch out: advertising boards, the lower tier of red seats, a grey
	# gangway, the dark glass of the boxes, then the upper tier up under the roof. Every
	# second seam has a narrow concrete aisle.
	_mode = M_BOWL_LIT  # the stands and the pitch are floodlit after dusk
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
			## Split the tier itself, measuring the same width on both edges.
			## A whole light wedge used to widen to several metres at the back.
			if k % 2 == 0 and col == seat:
				var front := p0.move_toward(p1, 1.2)
				var back := p3.move_toward(p2, 1.2)
				_quad(p0, front, back, p3, nr, PORTAL_CONCRETE)
				p0 = front
				p3 = back
			_quad(p0, p1, p2, p3, nr, col)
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
	_mode = M_STONE
	## The stored roof gathers into the spindle above the suspended hub.
	var steel := Color("#f1f1ee")
	var spindle := func(radius: float) -> PackedVector2Array:
		var ring := PackedVector2Array()
		for k in 12:
			ring.append(c + Vector2.from_angle(TAU * k / 12.0) * radius)
		return ring
	_frustum(spindle.call(0.6), street + 30.0, spindle.call(1.0), street + 37.0, steel)
	_prism(_circle(c, 7.8, 10), street + 37.0, street + 43.0, Color("#2c2d31"), Color("#3a3b40"), M_STONE, M_STONE)
	_frustum(spindle.call(1.0), street + 43.0, spindle.call(1.2), street + 51.5, steel)
	## Alternate pleat crests and recesses. Pull the folds in at the neck,
	## then spread them under the shallow round cap visible in the ortho.
	var pleats: Array[PackedVector2Array] = []
	## At each join put the odd vertices halfway along a shaft edge to seal
	## the 24-point fabric against the twelve sides of the spindle.
	var chord := cos(PI / 12.0)
	for profile: Vector2 in [Vector2(1.2, 1.2 * chord), Vector2(4.4, 3.2), Vector2(8.6, 6.1),
			Vector2(10.5, 8.8), Vector2(10.5, 10.5), Vector2(1.05, 1.05 * chord)]:
		var ring := PackedVector2Array()
		for j in 24:
			ring.append(c + Vector2.from_angle(TAU * j / 24.0) * profile[j % 2])
		pleats.append(ring)
	var levels: Array[float] = [51.5, 53.2, 56.7, 60.4, 61.5, 63.5]
	for j in levels.size() - 1:
		_frustum(pleats[j], street + levels[j], pleats[j + 1], street + levels[j + 1], STADIUM_CLOTH)
	var red := Color("#be2535")
	for j in 5:
		_frustum(spindle.call(1.05 - 0.15 * j), street + 63.5 + j * 7.1,
				spindle.call(0.90 - 0.15 * j), street + 63.5 + (j + 1) * 7.1, red if j % 2 == 0 else steel)
	kit_bicolour_flag(Vector3(c.x, street + 98.9, c.y), Vector2(7.5, 2.8), 4.5, steel, red)
	_prism(_circle(c, 0.45, 10), street + 99.0, street + 100.5, Color("#ff3b30"), Color("#ff6a5c"), M_LAMP, M_LAMP)
	## In the open ortho a radial runs out to each seam. Start at the hub
	## wall so the ribbons do not overlap in the middle of the pitch.
	var hub := Vector3(c.x, street + 40.0, c.y)
	var keep_id := _id
	_id = 0
	# The cables catch the floodlight too: unlit they broke up into dark dots over the bright pitch.
	for k in n:
		var anchor := Vector3(hole[k].x, hole_y, hole[k].y)
		kit_stay(hub.move_toward(anchor, 7.3), anchor, Vector3.UP, 0.16, STADIUM_WIRE, M_BOWL_LIT)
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
	[Vector2(380.9, -1582.1), "latarnia_frame"],  # Latarnia, Okrzei / Wybrzeże Szczecińskie (2016)
	[Vector2(417.7, -1611.9), "okrzei2"],   # Port, Okrzei 2 (2016)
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
	var own: Array = []   # houses with a look of their own, built after the shared rows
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
			"latarnia_frame", "okrzei2":
				own.append([raw, look, g])
				continue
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
	for o: Array in own:
		_g = o[2]
		if o[1] == "latarnia_frame":
			_pp_latarnia(_g)
		else:
			_pp_okrzei2(_g)
		_collide(o[0])
		pocket_rings.append(o[0])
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


# The corner tower of Port Praski and its neighbour on Okrzei (2026-12-24, the footbridge reel;
# from the 3D Tiles orbits refs/kl_corner and street photos refs/kl_brick). Both are drawn on
# their own outline corners.
const PP_LAT := [Vector2(369.1, -1586.2), Vector2(385.3, -1590.1), Vector2(388.8, -1576.2), Vector2(372.6, -1572.1)]  # NW, NE, SE, SW
const PP_LAT_BRICK := Color("#785549")
const PP_LAT_DARK := Color("#2b2521")
const PP_LAT_WOOD := Color("#8a3f2c")
const PP_LAT_PANE := Color("#2c363c")
const PP_LAT_ROOF := Color("#4b4a49")
const PP_LAT_BASE := 4.6
const PP_LAT_STOREY := 3.1
const PP_LAT_FLOORS := 7
const PP_LAT_TOP := 30.0

const PP_O2 := [Vector2(390.0, -1602.1), Vector2(396.0, -1606.9), Vector2(420.9, -1625.7), Vector2(431.5, -1633.8),
		Vector2(437.4, -1626.2), Vector2(447.7, -1612.9), Vector2(436.4, -1604.2), Vector2(427.7, -1615.5),
		Vector2(426.2, -1614.4), Vector2(393.9, -1589.8), Vector2(386.5, -1599.4)]
const PP_O2_WHITE := Color("#d9d6ce")
const PP_O2_BAND := Color("#a6a6a3")
const PP_O2_ORANGE := Color("#a75636")
const PP_O2_BASE := Color("#4a4441")
const PP_O2_PANE := Color("#30383e")
const PP_O2_ROOF := Color("#b7b1a5")
const PP_O2_GLASS := Color("#8fa6ae")
const PP_O2_BASE_H := 3.8
const PP_O2_STOREY := 3.37


## The outward normal of a-b on `ring`, whichever way round the two ends are given.
func _pp_out(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	var e := (b - a).normalized()
	var n := Vector2(e.y, -e.x)
	return -n if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.2, ring) else n


## A front from a to b of an outline: the frame's v points out; returns the local u of a and b.
func _pp_front(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	kit_front_out(a, b, _pp_out(ring, a, b))
	return Vector2(_local(a).x, _local(b).x)


## The brown brick tower on the corner: a tall dark windows' brick shaft, balconies cut into
## its south-west corner and a crown of open brick piers and beams with plant inside.
func _pp_latarnia(g: float) -> void:
	var nw: Vector2 = PP_LAT[0]
	var ne: Vector2 = PP_LAT[1]
	var se: Vector2 = PP_LAT[2]
	var sw: Vector2 = PP_LAT[3]
	var full := kit_ccw(PackedVector2Array(PP_LAT))
	var cut_e := sw + (se - sw).normalized() * 4.8
	var cut_n := sw + (nw - sw).normalized() * 4.0
	var inner := cut_e + (cut_n - sw)
	var notched := kit_ccw(PackedVector2Array([nw, ne, se, cut_e, inner, cut_n]))
	var base := g + PP_LAT_BASE
	var body := base + PP_LAT_STOREY * PP_LAT_FLOORS
	_mode = M_STONE
	_prism(notched, g - 0.4, base, PP_LAT_BRICK.darkened(0.25), Color(0, 0, 0, 0), M_STONE)
	_prism(notched, base, body, PP_LAT_BRICK, Color(0, 0, 0, 0), M_STONE)
	_cap(notched, body, PP_LAT_ROOF)
	# The entrance under the corner: dark red timber slats and the name.
	_pp_front(notched, inner, cut_e)
	_kquad(0.0, _front_w, g, base - 0.3, 0.03, PP_LAT_WOOD)
	_pp_front(notched, cut_n, inner)
	_kquad(0.0, _front_w, g, base - 0.3, 0.03, PP_LAT_WOOD.darkened(0.15))
	# The balconies cut into the corner: a slab, a timber back wall, a glass front on two sides.
	for j in PP_LAT_FLOORS:
		var y := base + PP_LAT_STOREY * j
		var slab := kit_ccw(PackedVector2Array([sw, cut_e, inner, cut_n]))
		_mode = M_STONE
		_prism(slab, y - 0.3, y, PP_LAT_BRICK, PP_LAT_DARK.lightened(0.15), M_STONE, M_STONE)
		var glass_on: Array = [[sw, cut_e], [cut_n, sw]]
		for e: Array in glass_on:
			_wall(e[0], e[1], y, y + 1.0, _pp_out(full, e[0], e[1]), PP_O2_GLASS)
		kit_flat(5.0)
		for e: Array in [[inner, cut_e], [cut_n, inner]]:
			_pp_front(notched, e[0], e[1])
			kit_panes([_front_w * 0.5], [y + 0.1], _front_w - 1.2, 2.5, PP_LAT_PANE, 0.05)
	# The top floor of the corner is closed by the last slab.
	_mode = M_STONE
	_prism(kit_ccw(PackedVector2Array([sw, cut_e, inner, cut_n])), body - 0.3, body, PP_LAT_BRICK, PP_LAT_ROOF, M_STONE, M_STONE)
	# Tall dark windows with dark frames, floor on floor.
	var rows: Array = []
	for r in PP_LAT_FLOORS:
		rows.append(base + PP_LAT_STOREY * r + 0.3)
	for f: Array in [[cut_e, se, 4], [ne, se, 5], [nw, ne, 6], [cut_n, nw, 4]]:
		var u := _pp_front(notched, f[0], f[1])
		var count: int = f[2]
		var cols: Array = []
		for k in count:
			var t := (float(k) + 0.5) / count
			cols.append(lerpf(u.x, u.y, t) + (0.22 if k % 2 == 0 else -0.22))
		kit_flat(u.y - u.x)
		kit_casements(cols, rows, 2.35, 0.55, PP_LAT_DARK, PP_LAT_PANE, Bars.NONE, false)
		# A soldier course of darker brick between the floors.
		for j in range(1, PP_LAT_FLOORS):
			var y := base + PP_LAT_STOREY * j
			_kquad(minf(u.x, u.y), maxf(u.x, u.y), y - 0.12, y + 0.08, 0.03, PP_LAT_BRICK.darkened(0.2))
	# The open crown: brick piers on the outline and a beam round the top.
	var top := g + PP_LAT_TOP
	_mode = M_STONE
	for i in full.size():
		var a := full[i]
		var b := full[(i + 1) % full.size()]
		var out := _pp_out(full, a, b)
		var n := maxi(3, roundi(a.distance_to(b) / 2.7))
		for k in n:
			var p := a.lerp(b, float(k) / n) - out * 0.42
			_prism(_square(p, 0.4), body, top - 0.45, PP_LAT_BRICK, Color(0, 0, 0, 0), M_STONE)
		var t := (b - a).normalized()
		_prism(kit_ccw(PackedVector2Array([a, b, b - out * 0.55 - t * 0.02, a - out * 0.55 + t * 0.02])), top - 0.45, top,
				PP_LAT_BRICK, PP_LAT_BRICK.lightened(0.05), M_STONE, M_STONE)
		# The strip of white light under the beam: the corner's brightest thing after dark.
		_mode = M_PAVILION
		_wall(a - out * 0.9 + t, b - out * 0.9 - t, top - 0.9, top - 0.5, out, Color("#e9e6dc"))
		_mode = M_STONE
		# A dark rail panel low in the frame.
		_wall(a - out * 0.3, b - out * 0.3, body, body + 1.0, out, PP_LAT_DARK)
	# Plant inside the frame.
	var c := _centre(full)
	for s: Array in [[Vector2(-3.0, -2.0), 2.2, 2.4], [Vector2(2.8, -0.8), 2.3, 1.9], [Vector2(-0.8, 3.2), 1.7, 2.7],
			[Vector2(3.4, 3.4), 1.1, 1.4]]:
		_prism(_square(c + s[0], s[1]), body, body + s[2], Color("#9b9a94"), Color("#b3b2ab"), M_STONE, M_STONE)


## Port, Okrzei 2: eight storeys, white panels with grey floor bands on the street, orange-brown
## walls in the court corner and the north wing's top, balconies, a set-back terrace and many roof
## units.
func _pp_okrzei2(g: float) -> void:
	var pts := PackedVector2Array(PP_O2)
	var ring := kit_ccw(pts)
	var base := g + PP_O2_BASE_H
	var top := base + PP_O2_STOREY * 7
	var low := top - PP_O2_STOREY   # the set-back terrace's deck at the south-west end
	# The south-west 7 m of the long wing sits a floor lower (a terrace).
	var p0: Vector2 = PP_O2[0]
	var p10: Vector2 = PP_O2[10]
	var along: Vector2 = (PP_O2[2] - PP_O2[1]).normalized()
	var s0: Vector2 = p0 + along * 7.0
	var s9: Vector2 = PP_O2[9] + along * 7.0
	var high := kit_ccw(PackedVector2Array([s0, PP_O2[1], PP_O2[2], PP_O2[3], PP_O2[4], PP_O2[5], PP_O2[6], PP_O2[7], PP_O2[8], s9]))
	_mode = M_STONE
	_prism(ring, g - 0.4, base, PP_O2_BASE, Color(0, 0, 0, 0), M_STONE)
	_prism(ring, base, low, PP_O2_WHITE, Color(0, 0, 0, 0), M_STONE)
	_cap(kit_ccw(PackedVector2Array([p0, s0, s9, PP_O2[9], p10])), low, PP_O2_ROOF.darkened(0.12))
	_prism(high, low, top, PP_O2_WHITE, Color(0, 0, 0, 0), M_STONE)
	_cap(high, top, PP_O2_ROOF)
	var rows: Array = []
	for r in 7:
		rows.append(base + PP_O2_STOREY * r + 0.55)
	# Faces as [from corner, to corner, floors shown, street bands].
	var faces: Array = [[0, 1, 6, true], [1, 2, 7, true], [2, 3, 7, true], [3, 4, 7, false], [4, 5, 7, false],
			[5, 6, 7, false], [6, 7, 7, false], [8, 9, 7, false], [9, 10, 6, false], [10, 0, 6, false]]
	for f: Array in faces:
		var a: Vector2 = PP_O2[f[0]]
		var b: Vector2 = PP_O2[f[1]]
		var u := _pp_front(ring, a, b)
		var len := absf(u.y - u.x)
		if len < 2.5:
			continue
		var lo := minf(u.x, u.y)
		var n := maxi(1, roundi(len / 2.5))
		var cols: Array = []
		for k in n:
			cols.append(lo + len * (float(k) + 0.5) / n)
		kit_flat(len / maxf(1.0, roundf(len / 7.5)))
		kit_panes(cols, rows.slice(0, int(f[2])), 1.15, 2.15, PP_O2_PANE, 0.09)
		if f[3]:
			for j in range(0, int(f[2]) + 1):
				var y := base + PP_O2_STOREY * j
				_kquad(lo, lo + len, y - 0.14, y + 0.16, 0.13, PP_O2_BAND)
		# The ground floor's dark glazing.
		kit_panes(cols, [g + 0.4], 1.7, 2.8, Color("#232a2e"), 0.09, false)
	# The orange-brown walls: the north wing's top two floors, the court corner, the street's
	# north half.
	var orange: Array = [[3, 4, 0.0, 1.0, 2], [4, 5, 0.0, 1.0, 2], [5, 6, 0.0, 1.0, 2], [6, 7, 0.0, 1.0, 1],
			[2, 3, 0.0, 1.0, 2], [1, 2, 0.45, 1.0, 2], [8, 9, 0.0, 0.4, 2], [7, 8, 0.0, 1.0, 6]]
	for o: Array in orange:
		var a: Vector2 = PP_O2[o[0]]
		var b: Vector2 = PP_O2[o[1]]
		var u := _pp_front(ring, a, b)
		var from := lerpf(u.x, u.y, o[2])
		var to := lerpf(u.x, u.y, o[3])
		var y := top - PP_O2_STOREY * int(o[4])
		_kquad(minf(from, to), maxf(from, to), y, top, 0.045, PP_O2_ORANGE)
	# The court side's orange strip by the inner corner, floors two to seven.
	var cu := _pp_front(ring, PP_O2[8], PP_O2[9])
	var near := lerpf(cu.x, cu.y, 0.0)
	var far := lerpf(cu.x, cu.y, 0.13)
	_kquad(minf(near, far), maxf(near, far), base + PP_O2_STOREY, top - PP_O2_STOREY * 2, 0.045, PP_O2_ORANGE)
	# Balconies: stacks of white slabs with a glass front, on the court side and both ends.
	for b: Array in [[8, 9, [0.28, 0.5, 0.74, 0.93], 6], [9, 10, [0.5], 6], [4, 5, [0.3, 0.75], 6], [6, 7, [0.5], 6]]:
		var u := _pp_front(ring, PP_O2[b[0]], PP_O2[b[1]])
		var stack := 0
		for t: float in b[2]:
			var at := lerpf(u.x, u.y, t)
			for r in range(1, int(b[3])):
				if (r + stack) % 4 == 3:
					continue
				var y := base + PP_O2_STOREY * r
				_kquad(at - 1.6, at + 1.6, y - 0.22, y + 0.02, 1.23, PP_O2_WHITE.lightened(0.04))
				_mode = M_STONE
				_prism(kit_ccw(PackedVector2Array([_w(at - 1.6, 0.0), _w(at + 1.6, 0.0), _w(at + 1.6, 1.19), _w(at - 1.6, 1.19)])),
						y - 0.22, y, PP_O2_WHITE, PP_O2_BAND, M_STONE, M_STONE)
				_kquad(at - 1.6, at + 1.6, y + 0.02, y + 0.95, 1.23, PP_O2_GLASS)
			stack += 1
	# The parapets and the roof's many units.
	_mode = M_STONE
	_parapet(high, top, 0.55, PP_O2_WHITE)
	var box := _box_of([high])
	var made := 0
	for k in 90:
		var p := box.position + Vector2(_pp_rand(box.position + Vector2(k, 1.0), 11) * box.size.x,
				_pp_rand(box.position + Vector2(1.0, k), 12) * box.size.y)
		if made >= 26 or not Geometry2D.is_point_in_polygon(p, high) or _dist_to_ring(p, high) < 1.6:
			continue
		var half := 0.35 + 0.55 * _pp_rand(p, 13)
		_prism(_square(p, half), top, top + 0.4 + 0.7 * _pp_rand(p, 14), Color("#a9aaa6"), Color("#c3c4c0"), M_STONE, M_STONE)
		made += 1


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
const KOSC_PLAZA := [Vector2(396.4, -1548.0), Vector2(427.3, -1528.9), Vector2(475.8, -1541.0), Vector2(466.0, -1576.6),
		Vector2(407.5, -1562.9), Vector2(410.4, -1551.8)]
const KOSC_BAND := 3.0   # half the width (m) of the grey band from the monument to the river
const KOSC_GRID := 5.0   # between the paving's dark lines along the axis (m)
const KOSC_ROWS := 4.2   # between those across it, broader: in the real paving each is a pair (m)
const KOSC_LINE := Color("#77736d")
const KOSC_LEDGES := [[11.0, -7.5, 5.0, 0.45], [11.0, 7.5, 5.0, 0.45], [24.0, 0.0, 3.5, 0.45]]


func _find_kosciuszkowcy() -> void:
	_add_site("kosciuszkowcy", [PackedVector2Array(KOSC_PLINTH)])


## Pomnik Kościuszkowców (Andrzej Kasten and Bogusław Chyliński, 1985), from the Mapillary
## photos from the bridge ramp (refs/kosciuszkowcy): a 12 m bronze soldier on a dark granite
## plinth 1.4 m high (3D view, 2026-12-24), striding west to the river, his left arm flung up and
## out with the hand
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
	_frustum(_rect(0.0, 0.0, 6.4, 3.0), g + 0.35, _rect(0.0, 0.0, 6.2, 2.86), g + 1.25, KOSC_GRANITE, KOSC_GRANITE.lightened(0.05))
	_lbox(0.0, 0.0, 6.25, 2.9, g + 1.15, g + 1.4, KOSC_GRANITE.darkened(0.12), M_STONE, KOSC_GRANITE.lightened(0.05))
	# he stands at the slab's west end, the slab runs on behind him (3D view)
	_mon_frame(KOSC_AT + KOSC_A.normalized() * 2.0, KOSC_A)
	var y := g + 1.4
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
	_mon_frame(KOSC_AT, KOSC_A)
	# the skaters' ledges: low granite blocks on the plaza in front of him
	for l: Array in KOSC_LEDGES:
		var lu: float = l[0]
		var lv: float = l[1]
		var lg: float = map.terrain_height(_w(lu, lv).x, _w(lu, lv).y)
		_lbox(lu, lv, float(l[2]), float(l[3]), lg - 0.2, lg + 0.45, KOSC_GRANITE.lightened(0.12), M_STONE, KOSC_GRANITE.lightened(0.2))
		_collide(_rect(lu, lv, float(l[2]), float(l[3])))
	_collide(_rect(0.0, 0.0, 6.4, 3.0))
	_mode = M_STONE
	_kosc_paving()


## The plaza's paving (3D view of the reel's camera, 2026-12-24): dark lines in a grid along the monument's
## axis and a grey band from its foot to the river, laid on the ground.
func _kosc_paving() -> void:
	var plaza := PackedVector2Array()
	for p: Vector2 in KOSC_PLAZA:
		plaza.append(_local(p))
	for k in range(-6, 7):
		if absf(k * KOSC_GRID) > KOSC_BAND:
			_kosc_line(Vector2(-12.0, k * KOSC_GRID), Vector2(76.0, k * KOSC_GRID), 0.16, KOSC_LINE, 0.15, plaza)
	for k in range(2, 19):
		# 4 cm over the lengthwise lines, so the crossings don't flicker
		for s: float in [-1.0, 1.0]:
			_kosc_line(Vector2(k * KOSC_ROWS, s * KOSC_BAND), Vector2(k * KOSC_ROWS, s * 34.0), 0.26, KOSC_LINE, 0.19, plaza)
	_kosc_line(Vector2(7.6, 0.0), Vector2(76.0, 0.0), KOSC_BAND, KOSC_PAVING.darkened(0.2), 0.16, plaza)


## One strip of paving from a to b ([u, v] of the monument), `half` wide to each side, cut to the plaza.
func _kosc_line(a: Vector2, b: Vector2, half: float, col: Color, up: float, plaza: PackedVector2Array) -> void:
	for run: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), plaza):
		var from := run[0]
		var to := run[run.size() - 1]
		var n := maxi(1, ceili(from.distance_to(to) / 4.0))
		var side := (to - from).normalized().orthogonal() * half
		for i in n:
			var p := from.lerp(to, float(i) / n)
			var q := from.lerp(to, float(i + 1) / n)
			var c: Array[Vector3] = []
			for at: Vector2 in [p - side, q - side, q + side, p + side]:
				var w := _w(at.x, at.y)
				c.append(Vector3(w.x, map.ground_height(w.x, w.y) + up, w.y))
			_quad(c[0], c[1], c[2], c[3], Vector3.UP, col)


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
	## Keep the doorway dimmer than the warm header over the glass.
	var f := s0 - e * 0.46
	var o := side * 0.78
	var top := foot + minf(head - foot - 0.7, 4.2)
	var span := kit_front_out(f - o, f + o, -e)
	_kquad(0.0, span, foot, top, 0.0, STADIUM_GLASS, M_PAVILION)
	_mode = M_LAMP
	_quad(Vector3(f.x - side.x, top + 0.35, f.y - side.y), Vector3(f.x + side.x, top + 0.35, f.y + side.y),
			Vector3(f.x + side.x, top + 0.5, f.y + side.y), Vector3(f.x - side.x, top + 0.5, f.y - side.y), Vector3(-e.x, 0.0, -e.y), PORTAL_GLOW)
	_mode = M_STONE


## The Arka (F's photos, 2026-11-21): the stadium's east pedestrian entrance, a granite headwall at the
## foot of the embankment, at the end of the sunken service road that runs down the cut,
## with a shallow white-rimmed arch and lit glass doors, the stair flights running up on both sides.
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
	## The night front shows a light stone arch in shadow around bright glass.
	_mode = M_STONE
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
	## Carry the same glazing grid through the spring line into the fanlight.
	_mode = M_PAVILION
	var rise := ARKA_SPRING + ARKA_RISE
	var sill := Vector2(ARKA_OPEN, 0.0)
	var left := Vector2(0, ARKA_SPRING)
	var right := Vector2(2.0 * ARKA_OPEN, ARKA_SPRING)
	_quad(at.call(-ARKA_OPEN, 0.0, 1.2), at.call(ARKA_OPEN, 0.0, 1.2), at.call(ARKA_OPEN, ARKA_SPRING, 1.2),
			at.call(-ARKA_OPEN, ARKA_SPRING, 1.2), n3, STADIUM_GLASS, Vector2.ZERO, Vector2(right.x, 0), right, left, rise)
	for i in segs:
		var j0: Vector2 = arch[i]
		var j1: Vector2 = arch[i + 1]
		var uv0 := j0 + sill
		var uv1 := j1 + sill
		if i < segs - 1:
			_tri(at.call(j0.x, ARKA_SPRING, 1.2), at.call(j1.x, ARKA_SPRING, 1.2), at.call(j1.x, j1.y, 1.2), n3, STADIUM_GLASS,
					Vector2(uv0.x, ARKA_SPRING), Vector2(uv1.x, ARKA_SPRING), uv1, rise)
		if i > 0:
			_tri(at.call(j0.x, ARKA_SPRING, 1.2), at.call(j1.x, j1.y, 1.2), at.call(j0.x, j0.y, 1.2), n3, STADIUM_GLASS,
					Vector2(uv0.x, ARKA_SPRING), uv1, uv0, rise)
	## Let the mapped service road and plaza meet. A second 10 m asphalt strip
	## left two dark shoulders beside the narrower carriageway in the cut.
	_mode = M_STONE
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
const TG_H_PLINTH := 0.4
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
const SP_ROOF := Color("#c3d0de")  # shallow silver-grey standing-seam hips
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


# --- Padel hall on the Błonia: PALETY PADEL (docs/landmarks/specs/padel_blonia.md) -----------

## Spec footprint corners in game metres (+x east, +z south), 36 x 58 m, bearing 164 deg (the
## finished 2026 hall: the north part of the older 3D Tiles frame, see the spec's Massing).
const PB_NW := Vector2(1645.5, -943.3)
const PB_NE := Vector2(1680.1, -953.2)
const PB_SE := Vector2(1696.1, -897.5)
const PB_SW := Vector2(1661.5, -887.6)
const PB_EAVE := 6.0
const PB_RIDGE := 12.8
## Lower clear glazing top (~45 % of eave, measured on 44cq h096, 53nu h131, KkLF h032).
const PB_BAND_Y := 2.70
## Portal frame bays on each long side (E1UY h260, 44cq h096) and each gable end (53nu h131, KkLF h032).
const PB_BAYS := 18
const PB_GABLE_BAYS := 6
const PB_OVERHANG := 0.25
## Measured from Street View 2026-09 (refs/rakiety/photos/) and spec section 5.
const PB_WALL_UPPER := Color("#e6e9ec")
const PB_VALANCE := Color("#f1f3f5")
const PB_GLASS := Color("#3f5c80")
const PB_COURT_BLUE := Color("#2f63b8")
const PB_ALUM := Color("#9aa0a6")
const PB_ROOF := Color("#f2f4f5")
const PB_SEAM := Color("#dcdfe2")
const PB_KERB := Color("#9c9a94")
const PB_FENCE := Color("#2b332e")
const PB_CLUB_NAVY := Color("#1c3766")
const PB_CLUB_FASCIA := Color("#14264a")
const PB_KIOSK_RED := Color("#b82927")
const PB_KIOSK_WALL := Color("#d8dad6")
const PB_SIGN_NAVY := Color("#1f1d3d")
const PB_SIGN_RED := Color("#d9312b")
const PB_SIGN_WHITE := Color("#f5f8ff")


## No OSM outline exists yet (hall built 2026): declare the site from the spec's four corners.
func _find_padel_blonia() -> void:
	var zone := kit_ccw(PackedVector2Array([PB_NW, PB_NE, PB_SE, PB_SW]))
	_add_site("padel_blonia", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "padel_blonia":
		# Grow box to enclose the east fence (2 m), south clubhouse (5.3 m) and NW kiosk (8.5 m).
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(10.0)


## PALETY PADEL: a 36 x 58 m gabled membrane padel hall with south navy clubhouse and NW kiosk.
func _build_padel_blonia(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var n_mid := (PB_NW + PB_NE) * 0.5
	var s_mid := (PB_SW + PB_SE) * 0.5
	var length := n_mid.distance_to(s_mid)
	var half_w := PB_NW.distance_to(PB_NE) * 0.5
	var along := (s_mid - n_mid).normalized()  # north -> south (bearing 164 deg)
	var west := Vector2(-along.y, along.x)     # east -> west
	_o = n_mid
	_a = along
	_b = west
	_g = _ground_under(outline)
	_mode = M_STONE
	# Low concrete base grounded on the lowest footprint terrain so variation never floats.
	var kerb := _ring_out(outline, 0.14)
	_prism(kerb, _g - 0.6, _g + 0.12, PB_KERB, PB_KERB)
	# Main wall body up to 6.0 m eave; gable roof and facade bands sit over this envelope.
	_prism(outline, _g + 0.12, _g + PB_EAVE, PB_WALL_UPPER, Color.TRANSPARENT)
	_pb_roof(length, half_w)
	# Facades: east and west long walls (18 bays, 19 legs), north and south gable ends (6 bays, 5 inner posts).
	_pb_long_wall(PB_NE, PB_SE, -west)
	_pb_long_wall(PB_SW, PB_NW, west)
	_pb_gable_wall(PB_NW, PB_NE, -along, true)
	_pb_gable_wall(PB_SE, PB_SW, along, false)
	# Ground structures: east mesh fence, south navy clubhouse with parody sign, and NW red-and-white kiosk.
	_pb_fence(PB_NE, PB_SE, -west)
	_pb_clubhouse(PB_SW, -west, along)
	_pb_kiosk(PB_NW, -west, -along)
	_collide(outline)


## Symmetric gable roof (eave 6.0 m, ridge 12.8 m, ~21 deg pitch) with 0.25 m overhang and 17 inner seams.
func _pb_roof(length: float, half_w: float) -> void:
	var eave_y := _g + PB_EAVE
	var ridge_y := _g + PB_RIDGE
	var rise := PB_RIDGE - PB_EAVE
	var oh := PB_OVERHANG
	var slope_drop := oh * rise / half_w
	var edge_y := eave_y - slope_drop
	var hw_out := half_w + oh
	var u0 := -oh
	var u1 := length + oh
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	# Gable end triangles at u = 0 (north, facing -_a) and u = length (south, facing +_a).
	var n_north := Vector3(-_a.x, 0.0, -_a.y)
	var n_south := Vector3(_a.x, 0.0, _a.y)
	var top_h := PB_RIDGE
	_tri(at.call(0.0, -half_w, eave_y), at.call(0.0, half_w, eave_y), at.call(0.0, 0.0, ridge_y),
			n_north, PB_WALL_UPPER, Vector2(0.0, PB_EAVE), Vector2(half_w * 2.0, PB_EAVE),
			Vector2(half_w, top_h), top_h)
	_tri(at.call(length, -half_w, eave_y), at.call(length, half_w, eave_y), at.call(length, 0.0, ridge_y),
			n_south, PB_WALL_UPPER, Vector2(0.0, PB_EAVE), Vector2(half_w * 2.0, PB_EAVE),
			Vector2(half_w, top_h), top_h)
	var thick := Vector3.DOWN * 0.14
	var bay_step := length / float(PB_BAYS)
	# Roof slopes (top membrane + underside soffit + inner seams) for east (-1) and west (+1).
	for side: float in [-1.0, 1.0]:
		var n_top := (Vector3(_b.x, 0.0, _b.y) * side * rise + Vector3.UP * half_w).normalized()
		var p_n_eave: Vector3 = at.call(u0, side * hw_out, edge_y)
		var p_s_eave: Vector3 = at.call(u1, side * hw_out, edge_y)
		var p_s_ridge: Vector3 = at.call(u1, 0.0, ridge_y)
		var p_n_ridge: Vector3 = at.call(u0, 0.0, ridge_y)
		_quad(p_n_eave, p_s_eave, p_s_ridge, p_n_ridge, n_top, PB_ROOF)
		# Underside overhang strip so the 0.25 m overhang never looks hollow from below.
		var p_n_in: Vector3 = at.call(0.0, side * half_w, eave_y)
		var p_s_in: Vector3 = at.call(length, side * half_w, eave_y)
		_quad(p_n_eave + thick, p_s_eave + thick, p_s_in + thick, p_n_in + thick, -n_top, PB_VALANCE)
		# Crisp white eave fascia along each long side (44cq h096).
		var n_out := Vector3(_b.x * side, 0.0, _b.y * side)
		_quad(p_n_eave + thick, p_s_eave + thick, p_s_eave, p_n_eave, n_out, PB_VALANCE)
		# Gable verge fascia and overhang soffit at north and south ends.
		_quad(p_n_eave + thick, p_n_ridge + thick, p_n_ridge, p_n_eave, n_north, PB_VALANCE)
		_quad(p_s_eave + thick, p_s_ridge + thick, p_s_ridge, p_s_eave, n_south, PB_VALANCE)
		_quad(p_n_eave + thick, p_n_ridge + thick, at.call(0.0, 0.0, ridge_y) + thick, p_n_in + thick,
				-n_top, PB_VALANCE)
		_quad(p_s_eave + thick, p_s_ridge + thick, at.call(length, 0.0, ridge_y) + thick, p_s_in + thick,
				-n_top, PB_VALANCE)
		# Membrane panel seams across the slope at every inner frame line, 3.5 cm proud.
		var lift := n_top * 0.035
		for i in range(1, PB_BAYS):
			var u := float(i) * bay_step
			var e0: Vector3 = at.call(u - 0.075, side * hw_out, edge_y) + lift
			var e1: Vector3 = at.call(u + 0.075, side * hw_out, edge_y) + lift
			var r1: Vector3 = at.call(u + 0.075, 0.0, ridge_y) + lift
			var r0: Vector3 = at.call(u - 0.075, 0.0, ridge_y) + lift
			_quad(e0, e1, r1, r0, n_top, PB_SEAM)
	# Ridge cap along the full roof length.
	var cap_y := ridge_y + 0.045
	_quad(at.call(u0, -0.10, cap_y), at.call(u1, -0.10, cap_y),
			at.call(u1, 0.10, cap_y), at.call(u0, 0.10, cap_y), Vector3.UP, PB_SEAM)


## One 58 m long wall: 18 equal bays, 45 % clear lower band, white valance hem, 55 % white upper band, 19 legs.
func _pb_long_wall(a: Vector2, b: Vector2, out: Vector2) -> void:
	var width := kit_front_out(a, b, out)
	# Profile: glass_lantern
	kit_night("glass_lantern", PB_RIDGE)
	var step := width / float(PB_BAYS)
	# Clear lower band (45 % of wall, lit dusk to 24:00) with blue court turf strip and white bottom PVC skirt.
	kit_face(-0.08)  # places kit_lobby quad at v = +0.04 (4 cm proud of wall, recessed behind legs)
	kit_lobby(0.10, width - 0.10, PB_BAND_Y, PB_GLASS, true)
	_kquad(0.10, width - 0.10, _g + 0.24, _g + 0.62, 0.07, PB_COURT_BLUE)
	_kquad(0.10, width - 0.10, _g + 0.12, _g + 0.24, 0.07, PB_VALANCE)
	# White horizontal valance / rolled curtain hem along the band joint (44cq h096).
	kit_face(0.0)
	kit_ledge(0.0, width, _g + PB_BAND_Y - 0.04, 0.22, PB_VALANCE, 0.09)
	kit_shade(0.0, width, _g + PB_EAVE, 0.22, PB_WALL_UPPER)
	# Aluminium portal frame leg at every frame line (0.18 m wide, 0.14 m proud of wall).
	for i in PB_BAYS + 1:
		var u := clampf(float(i) * step, 0.09, width - 0.09)
		_kbox(u - 0.09, u + 0.09, 0.0, 0.14, _g + 0.12, _g + PB_EAVE, PB_ALUM)


## One 36 m gable wall: 6 bays (5 intermediate posts, centre post to ridge), matching wall bands and north door.
func _pb_gable_wall(a: Vector2, b: Vector2, out: Vector2, has_door: bool) -> void:
	var width := kit_front_out(a, b, out)
	# Profile: glass_lantern
	kit_night("glass_lantern", PB_RIDGE)
	# On the north gable (53nu h131), the open entrance sits in bay 2 from the east corner.
	var door_u := width * (1.5 / float(PB_GABLE_BAYS))
	var door_hw := 1.4
	var door_pad := door_hw + 0.14
	kit_face(-0.08)
	if has_door:
		kit_lobby(0.10, door_u - door_pad, PB_BAND_Y, PB_GLASS, true)
		kit_lobby(door_u + door_pad, width - 0.10, PB_BAND_Y, PB_GLASS, true)
		_kquad(0.10, door_u - door_pad, _g + 0.24, _g + 0.62, 0.07, PB_COURT_BLUE)
		_kquad(door_u + door_pad, width - 0.10, _g + 0.24, _g + 0.62, 0.07, PB_COURT_BLUE)
		_kquad(0.10, door_u - door_pad, _g + 0.12, _g + 0.24, 0.07, PB_VALANCE)
		_kquad(door_u + door_pad, width - 0.10, _g + 0.12, _g + 0.24, 0.07, PB_VALANCE)
	else:
		kit_lobby(0.10, width - 0.10, PB_BAND_Y, PB_GLASS, true)
		_kquad(0.10, width - 0.10, _g + 0.24, _g + 0.62, 0.07, PB_COURT_BLUE)
		_kquad(0.10, width - 0.10, _g + 0.12, _g + 0.24, 0.07, PB_VALANCE)
	kit_face(0.0)
	if has_door:
		kit_ledge(0.0, door_u - door_pad, _g + PB_BAND_Y - 0.04, 0.22, PB_VALANCE, 0.09)
		kit_ledge(door_u + door_pad, width, _g + PB_BAND_Y - 0.04, 0.22, PB_VALANCE, 0.09)
		_pb_door(door_u, door_hw, PB_BAND_Y)
	else:
		kit_ledge(0.0, width, _g + PB_BAND_Y - 0.04, 0.22, PB_VALANCE, 0.09)
	# Five intermediate gable posts splitting the 36 m gable into 6 equal bays up to the roof slope.
	var rise := PB_RIDGE - PB_EAVE
	for i in range(1, PB_GABLE_BAYS):
		var frac := float(i) / float(PB_GABLE_BAYS)
		var u := width * frac
		var dist_from_mid := absf(frac - 0.5) * 2.0
		var post_top := _g + PB_EAVE + rise * (1.0 - dist_from_mid)
		_kbox(u - 0.09, u + 0.09, 0.0, 0.14, _g + 0.12, post_top, PB_ALUM)


## Glass double door in an aluminium frame, lit dusk to 24:00 (closes = true).
func _pb_door(u_mid: float, hw: float, h: float) -> void:
	kit_face(-0.05)
	kit_lobby(u_mid - hw, u_mid + hw, h, PB_GLASS.lightened(0.08), true)
	kit_face(0.0)
	_kbox(u_mid - hw - 0.14, u_mid - hw, 0.0, 0.16, _g + 0.12, _g + h + 0.14, PB_ALUM)
	_kbox(u_mid + hw, u_mid + hw + 0.14, 0.0, 0.16, _g + 0.12, _g + h + 0.14, PB_ALUM)
	_kbox(u_mid - hw, u_mid + hw, 0.0, 0.16, _g + h, _g + h + 0.14, PB_ALUM)
	_kbox(u_mid - 0.04, u_mid + 0.04, 0.07, 0.14, _g + 0.12, _g + h, PB_ALUM)


## Open dark green-black mesh fence 2 m east of the east wall, grounded per post on terrain.
func _pb_fence(ne: Vector2, se: Vector2, east: Vector2) -> void:
	var p0 := ne + east * 2.0
	var p1 := se + east * 2.0
	var posts := 24  # one every ~2.5 m along the 58 m wall
	var along := (p1 - p0).normalized()
	_o = p0
	_a = along
	_b = east
	_mode = M_STONE
	var length := p0.distance_to(p1)
	for i in posts:
		var u := length * float(i) / float(posts - 1)
		var q := p0 + along * u
		var gq: float = map.terrain_height(q.x, q.y)
		_lbox(u, 0.0, 0.04, 0.04, gq - 0.35, gq + 2.0, PB_FENCE)
	# Four horizontal rails across terrain-following spans so the glazed hall stays visible through it.
	var spans := 8
	for s in spans:
		var a := p0.lerp(p1, float(s) / float(spans))
		var b := p0.lerp(p1, float(s + 1) / float(spans))
		var ga: float = map.terrain_height(a.x, a.y)
		var gb: float = map.terrain_height(b.x, b.y)
		for ry: float in [0.15, 0.75, 1.38, 1.96]:
			_beam(Vector3(a.x, ga + ry, a.y), Vector3(b.x, gb + ry, b.y), 0.045, PB_FENCE, false)


## Navy modular clubhouse block along the south gable (KkLF h032): 24 x 5 m, 3.2 m tall, AC units,
## east-end service door, and west-end sign panel (KORTY DO PADLA / PALETY PADEL) facing the service road.
func _pb_clubhouse(sw: Vector2, east: Vector2, south: Vector2) -> void:
	var x0 := 3.5
	var len_e := 24.0
	var gap := 0.3
	var depth := 5.0
	var h := 3.2
	var c0 := sw + east * x0 + south * gap
	var c1 := c0 + east * len_e
	var c2 := c1 + south * depth
	var c3 := c0 + south * depth
	var ring := kit_ccw(PackedVector2Array([c0, c1, c2, c3]))
	var gc := _ground_under(ring)
	var keep_g := _g
	_g = gc
	_mode = M_STONE
	# Main corrugated navy modular container body and flat roof fascia cap.
	_prism(ring, gc - 0.5, gc + h - 0.14, PB_CLUB_NAVY, PAL_ROOF_DARK)
	var cap := _ring_out(ring, 0.06)
	_prism(cap, gc + h - 0.16, gc + h, PB_CLUB_FASCIA, PAL_ROOF_DARK)
	# South long face (facing stadium approach): 4 container joints, 3 pale-grey AC units, east service door.
	var s_w := kit_front_out(c2, c3, south)
	# Profile: glass_lantern
	kit_night("glass_lantern", h)
	for i in range(1, 4):
		var u := s_w * float(i) / 4.0
		_kquad(u - 0.04, u + 0.04, gc + 0.05, gc + h - 0.18, 0.035, PB_CLUB_FASCIA)
	# Three wall-mounted pale-grey AC condensers along the upper south face (KkLF h032).
	for frac: float in [0.16, 0.48, 0.78]:
		var au := s_w * (1.0 - frac)  # u runs west -> east on south face
		_kbox(au - 0.42, au + 0.42, 0.0, 0.38, gc + 2.15, gc + 2.75, PAL_PALE_CONCRETE)
	# Service door near east end of south face (under easternmost AC unit, KkLF h032).
	_kquad(s_w - 3.3, s_w - 2.3, gc + 0.02, gc + 2.10, 0.04, PB_CLUB_FASCIA)
	_kquad(s_w - 3.18, s_w - 2.42, gc + 0.08, gc + 2.02, 0.07, PAL_DARK_DOOR)
	# West short face (facing service road): dark indigo sign board with KORTY DO PADLA + PALETY PADEL.
	var w_w := kit_front_out(c3, c0, -east)
	# Profile: glass_lantern
	kit_night("glass_lantern", h)
	var mid_u := w_w * 0.5
	# Dark indigo backing panel on upper-mid west wall (leaving navy base and fascia visible).
	_kquad(0.35, w_w - 0.35, gc + 0.65, gc + h - 0.25, 0.04, PB_SIGN_NAVY)
	# Stylized white info / QR code block on lower right of sign panel (KkLF h032).
	_kquad(mid_u + 0.55, mid_u + 1.35, gc + 0.90, gc + 1.65, 0.075, PB_SIGN_WHITE)
	_kquad(0.65, mid_u + 0.25, gc + 1.48, gc + 1.56, 0.075, PB_SIGN_WHITE.darkened(0.2))
	_kquad(0.65, mid_u + 0.10, gc + 1.24, gc + 1.32, 0.075, PB_SIGN_WHITE.darkened(0.2))
	# Red racket arc (M_LAMP, 6 cm proud of sign panel) on lower-left beside parody name.
	var wn3 := Vector3(-east.x, 0.0, -east.y)
	var arc_v := 0.10
	var arc_cu := 0.92
	var arc_cy := gc + 1.04
	var keep_mode := _mode
	_mode = M_LAMP
	for i in 6:
		var a0 := lerpf(-2.1, 2.1, float(i) / 6.0)
		var a1 := lerpf(-2.1, 2.1, float(i + 1) / 6.0)
		var p0_in := _w(arc_cu + cos(a0) * 0.17, arc_v)
		var p0_out := _w(arc_cu + cos(a0) * 0.24, arc_v)
		var p1_out := _w(arc_cu + cos(a1) * 0.24, arc_v)
		var p1_in := _w(arc_cu + cos(a1) * 0.17, arc_v)
		_quad(Vector3(p0_in.x, arc_cy + sin(a0) * 0.21, p0_in.y),
				Vector3(p0_out.x, arc_cy + sin(a0) * 0.28, p0_out.y),
				Vector3(p1_out.x, arc_cy + sin(a1) * 0.28, p1_out.y),
				Vector3(p1_in.x, arc_cy + sin(a1) * 0.21, p1_in.y), wn3, PB_SIGN_RED)
	_mode = keep_mode
	# Neon words on west clubhouse face: KORTY DO PADLA (generic header from photo) + PALETY / PADEL parody.
	# MapBuilder shifts landmark signs +0.40 m along normal, so anchor -0.32 m from sign panel (+0.08 m proud).
	var head_at := _w(mid_u, 0.04 - 0.32)
	var name_at := _w(mid_u - 0.10, 0.04 - 0.32)
	signs.append(["KORTY DO PADLA", Vector3(head_at.x, gc + 2.38, head_at.y), wn3, 0.20, PB_SIGN_WHITE])
	signs.append(["PALETY", Vector3(name_at.x, gc + 1.72, name_at.y), wn3, 0.19, PB_SIGN_WHITE])
	signs.append(["PADEL", Vector3(name_at.x, gc + 1.04, name_at.y), wn3, 0.19, PB_SIGN_WHITE])
	# Lit glazed clubhouse reception window on the east short end (dusk to 24:00).
	var e_w := kit_front_out(c1, c2, east)
	kit_night("glass_lantern", h)
	kit_face(-0.08)
	kit_lobby(0.7, e_w - 0.7, 2.3, PB_GLASS.lightened(0.1), true)
	kit_face(0.0)
	_collide(ring)
	_g = keep_g


## Red-and-white modular kiosk container near the north-west corner (53nu h131): 3.0 x 3.0 x 2.65 m,
## thick signal-red outer steel frame, pale off-white corrugated panels, north and west windows.
func _pb_kiosk(nw: Vector2, east: Vector2, north: Vector2) -> void:
	var size := 3.0
	var h := 2.65
	var k0 := nw + east * 4.5 + north * 5.2
	var k1 := k0 + east * size
	var k2 := k1 + north * size
	var k3 := k0 + north * size
	var ring := kit_ccw(PackedVector2Array([k0, k1, k2, k3]))
	var gk := _ground_under(ring)
	var keep_g := _g
	_g = gk
	_mode = M_STONE
	# Concrete corner pad and signal-red steel container frame.
	var pad := _ring_out(ring, 0.08)
	_prism(pad, gk - 0.4, gk + 0.10, PB_KERB, PB_KERB)
	_prism(ring, gk + 0.10, gk + h, PB_KIOSK_RED, PAL_ROOF_PALE)
	# Recessed pale off-white panels inside the 0.22 m red frame on all four faces.
	var faces := [[k3, k2, north], [k0, k3, -east], [k1, k0, -north], [k2, k1, east]]
	for fi in faces.size():
		var f: Array = faces[fi]
		var fw := kit_front_out(f[0], f[1], f[2])
		# Profile: glass_lantern
		kit_night("glass_lantern", h)
		_kquad(0.22, fw - 0.22, gk + 0.30, gk + h - 0.22, 0.03, PB_KIOSK_WALL)
		if fi == 0:
			# North face: single vertical window in white PVC frame (53nu h131).
			_kquad(1.02, 1.98, gk + 1.05, gk + 2.25, 0.06, PB_VALANCE)
			kit_face(-0.03)  # quad at v = +0.09 (3 cm proud of white frame)
			_kquad(1.12, 1.88, gk + 1.15, gk + 2.15, 0.09, PB_GLASS, pack_pane(0, 0.25, 0.8))
			kit_face(0.0)
		elif fi == 1:
			# West face (service road): wider ticket/service window with white frame and hatch bars.
			_kquad(0.85, 2.15, gk + 1.05, gk + 2.25, 0.06, PB_VALANCE)
			_kquad(0.95, 2.05, gk + 1.15, gk + 2.15, 0.09, PB_GLASS, pack_pane(0, 0.25, 0.8))
			_kquad(0.95, 2.05, gk + 1.56, gk + 1.64, 0.12, PB_VALANCE)
			_kquad(1.46, 1.54, gk + 1.15, gk + 1.60, 0.12, PB_VALANCE)
	_collide(ring)
	_g = keep_g


# --- Small buildings around Stadion Narodowy (docs/landmarks/specs/nar_*.md) ----------------

## The unnamed OSM parts also ride in the prebuilt site's index (bake_sectors.py SITE_AREAS).
## Points are inside the parts, so finding them works in both builds without array indices.
const NAR_SMALL_SITES := {
	"nar_wybrzeze": [Vector2(1482.3, -133.0), Vector2(1465.2, -135.2), Vector2(1438.9, -172.8),
			Vector2(1428.7, -159.3)],
	"nar_toalety": [Vector2(1294.3, -413.2), Vector2(1273.8, -445.2)],
	"nar_pawilon": [Vector2(1650.0, -439.9), Vector2(1667.1, -429.9)],
	"nar_wentylatornia": [Vector2(1711.8, -458.4), Vector2(1690.6, -446.7)],
	"nar_brama": [Vector2(1443.4, -407.1), Vector2(1288.1, -670.7)],
}
## Daylight colours from nar_small3, nar_small4 and nar_pav3d. Keep joinery apart from plaster.
const NAR_PLASTER := Color("#e2ded6")
const NAR_PINK := Color("#d3c0b6")
const NAR_BRICK := Color("#90503f")
const NAR_FRAME := Color("#efeee5")
const NAR_DOOR := Color("#497795")
const NAR_GLASS := Color("#414c54")
const NAR_ROOF := Color("#5b5e64")
const NAR_METAL := Color("#707578")
const NAR_WOOD := Color("#423534")
const NAR_DECK := Color("#ad8963")
const NAR_CONCRETE := Color("#b9b8b1")


## Centroid matching distinguishes the garage strips from larger podium footprints above them.
func _find_nar_small_sites() -> void:
	var anchors: Dictionary[Vector2i, Vector2] = {}
	var outlines_at: Dictionary[Vector2i, PackedVector2Array] = {}
	for points: Array in NAR_SMALL_SITES.values():
		for p: Vector2 in points:
			anchors[Vector2i(p.round())] = p
	var bounds := Rect2(1250.0, -720.0, 490.0, 620.0)
	for building: Dictionary in data["buildings"]:
		var flat: Array = building["p"]
		if flat.size() < 6 or not bounds.has_point(Vector2(float(flat[0]), float(flat[1]))):
			continue
		var ring := _pts(flat)
		var centre := _centre(ring)
		var cell := Vector2i(centre.round())
		if anchors.has(cell) and centre.distance_squared_to(anchors[cell]) < 0.04:
			outlines_at[cell] = ring
	for key: String in NAR_SMALL_SITES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in NAR_SMALL_SITES[key]:
			outlines.append(outlines_at.get(Vector2i(at.round()), PackedVector2Array()))
		# A partial map keeps its generic parts until the whole replacement can be built.
		if outlines.any(func(ring: PackedVector2Array) -> bool: return ring.size() < 3):
			continue
		_add_site(key, outlines)
		sites[-1]["quiet"] = true
		# The steps, yards and returns reach past the suppressed outlines.
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(18.0)


## Keep the low service hall at road grade, with the deeper exposed base toward the river.
func _build_nar_wybrzeze(site: Dictionary) -> void:
	var hall: PackedVector2Array = site["zone"][0]
	kit_front(hall[8], hall[9])
	var road_a := _o
	var road_b: Vector2 = hall[9]
	var road_out := -_b
	_g = (map.terrain_height(road_a.x, road_a.y) + map.terrain_height(road_b.x, road_b.y)) * 0.5
	_mode = M_STONE
	var foot := _ground_under(hall) - 0.36
	_prism(hall, foot, _g + 3.72, NAR_PLASTER, Color.TRANSPARENT)
	_collide_span(hall, foot, _g + 4.58)
	# The stepped north-west outline and the higher south-east roof read separately from above.
	for zone: Vector4 in [Vector4(-0.3, 7.85, 3.99, 0.07),
			Vector4(7.85, 35.25, 4.25, 0.0), Vector4(35.25, 50.8, 4.58, 0.16)]:
		var clip := _lrect(Rect2(zone.x, -0.3, zone.y - zone.x, 14.0))
		for roof: PackedVector2Array in Geometry2D.intersect_polygons(hall, clip):
			# Roof skirts meet at the height steps. Interior end faces are omitted.
			_cap(roof, _g + zone.z, NAR_ROOF.lightened(zone.w))
			for i in roof.size():
				var a := roof[i]
				var b := roof[(i + 1) % roof.size()]
				var u0 := _local(a).x
				var u1 := _local(b).x
				if absf(u0 - u1) > 0.04 or u0 < 7.8 or u0 > 35.3:
					_wall(a, b, _g + 3.72, _g + zone.z, _out(roof, a, b), NAR_ROOF)
	for step: Vector4 in [Vector4(7.85, 13.44, 3.99, 4.25), Vector4(35.25, 10.37, 4.25, 4.58)]:
		_wall(_w(step.x, 0.0), _w(step.x, step.y), _g + step.z, _g + step.w, -_a, NAR_ROOF)
	for at: Vector2 in [Vector2(18.7, 3.0), Vector2(21.8, 6.75), Vector2(25.9, 4.6),
			Vector2(28.5, 1.6), Vector2(31.5, 6.3), Vector2(41.0, 5.9), Vector2(47.0, 2.3)]:
		var roof_y := _g + (4.25 if at.x < 35.25 else 4.58)
		_lbox(at.x, at.y, 0.38, 0.34, roof_y - 0.07, roof_y + 0.42, NAR_METAL)
	var board_a := _w(1.95, 0.42)
	var board_b := _w(1.95, 9.42)
	var rear_door := _w(43.8, 10.38)
	var rear_stair_foot := _w(40.3, 17.6)
	_nar_retail_street(road_a, road_b, road_out)
	var end_width := kit_front_out(hall[7], hall[8], -(road_b - road_a).normalized())
	_kquad(0.02, end_width - 0.02, _g + 0.05, _g + 3.72, 0.04, NAR_BRICK)
	kit_face(0.04)
	kit_night("retail_podium", 4.6)
	kit_casements(kit_rhythm(0.6, end_width - 0.65, [1, 1, 1, 1, 1]), [_g + 0.83],
			1.86, 0.45, NAR_FRAME, NAR_GLASS, Bars.NONE, false)
	# The cropped corner photo shows a full sill band and a raised white centre above it.
	kit_ledge(0.04, end_width - 0.04, _g + 3.66, 0.42, NAR_PLASTER, 0.15)
	kit_ledge(1.25, end_width - 1.64, _g + 4.08, 0.57, NAR_FRAME, 0.22)
	var rear_width := kit_front_out(hall[0], hall[2], -road_out)
	kit_night("retail_podium", 4.6)
	var door_u := _local(rear_door).x
	var rear_bays := kit_rhythm(1.0, rear_width - 1.0, [1, 1, 1, 1, 1, -0.6, 1, 1, 1, 1])
	kit_casements(rear_bays.filter(func(u: float) -> bool: return absf(u - door_u) > 1.36),
			[_g + 1.52], 1.32, 0.50, NAR_FRAME, NAR_GLASS, Bars.NONE, false, Color.TRANSPARENT, [], false)
	_nar_billboard(board_a, board_b)
	kit_front(hall[8], hall[9])
	# The second board opens the V towards drivers who come up from the south.
	var board_c := _w(8.2, 7.4)
	var board_d := _w(2.6, 1.0)
	_nar_billboard(board_c, board_d, false)
	_nar_retail_stair(hall[0], hall[2], -road_out, rear_door, rear_stair_foot)
	_nar_retail_yard(site["zone"][1])


## The river-side flight rises to a narrow reddish shelter and door at the glazed end.
func _nar_retail_stair(a: Vector2, b: Vector2, out: Vector2, door: Vector2, rear_stair_foot: Vector2) -> void:
	kit_front_out(a, b, out)
	var u := _local(door).x
	var rear_stair_top := _w(u, 1.62)
	var stair_foot: float = map.terrain_height(rear_stair_foot.x, rear_stair_foot.y)
	var landing := maxf(_g + 0.08, stair_foot + 0.9)
	var flank := (rear_stair_top - rear_stair_foot).normalized().orthogonal() * 0.8
	if flank.dot(_a) < 0.0:
		flank = -flank
	var platform := PackedVector2Array([_w(u - 0.98, 0.025), _w(u + 0.98, 0.025),
			rear_stair_top + flank, rear_stair_top - flank])
	_prism(platform, landing - 0.18, landing, NAR_METAL, NAR_CONCRETE)
	_collide_span(platform, landing - 0.18, landing)
	for t: float in [-0.84, 0.84]:
		var support := _square(rear_stair_top + flank * t - out * 0.18, 0.079)
		var ground := _ground_under(support)
		if ground < landing - 0.15:
			_prism(support, ground - 0.16, landing - 0.16, NAR_METAL, Color.TRANSPARENT)
			_collide_span(support, ground - 0.16, landing - 0.16)
	kit_door(u, landing - 0.04, 1.93, 0.58, NAR_FRAME, NAR_WOOD)
	kit_canopy(u, landing + 2.24, 1.05, 1.39, NAR_BRICK, NAR_PLASTER, true)
	var flight := kit_stair_flight(rear_stair_foot, rear_stair_top, stair_foot, landing, 1.6,
			ceili((landing - stair_foot) / 0.17), NAR_METAL, StairSide.CLOSED, StairSide.CLOSED,
			0.9, NAR_METAL, stair_foot - 0.12)
	var treads: Array = flight["treads"]
	var direction: Vector2 = flight["dir"]
	var intervals := mini(6, treads.size() - 1)
	for side: float in [-0.79, 0.79]:
		var start := rear_stair_foot + direction.orthogonal() * side
		var last := Vector3.ZERO
		for i in intervals + 1:
			var tread: Array = treads[roundi(float(i) * (treads.size() - 1) / intervals)]
			var at := start + direction * (float(tread[0]) + float(tread[1])) * 0.5
			var top := Vector3(at.x, float(tread[2]) + 0.9, at.y)
			_beam(top - Vector3.UP * 0.94, top, 0.044, NAR_METAL)
			if i > 0:
				_beam(last, top, 0.048, NAR_METAL)
			last = top
	_collide_span(flight["plan"], stair_foot - 0.14, stair_foot + 1.15)


## Road height windows run in short groups, with the taller blue doors beyond the strip.
func _nar_retail_street(a: Vector2, b: Vector2, out: Vector2) -> void:
	var width := kit_front_out(a, b, out)
	# This frame runs from the south-east towards the north-west along the roadside.
	kit_night("retail_podium", 4.6)
	_kquad(14.0, 37.8, _g - 0.28, _g + 3.67, 0.04, NAR_PINK)
	kit_face(0.04)
	kit_casements(kit_rhythm(17.3, 36.7, [-1.0, 1, 1, -0.65, 1, 1, -0.65, 1, 1, 1, -1]),
			[_g + 2.03], 1.08, 0.80, NAR_FRAME, NAR_GLASS, Bars.NONE, true)
	kit_face(0.04)
	kit_door(15.7, _g - 0.04, 2.8, 1.30, NAR_FRAME, NAR_DOOR)
	kit_face(0.0)
	kit_door(12.5, _g - 0.04, 2.65, 1.28, NAR_FRAME, NAR_DOOR.darkened(0.14))
	kit_casements(kit_rhythm(1.6, 10.6, [1, 1, 1, 1]), [_g + 0.85], 2.0, 0.85,
			NAR_FRAME, NAR_GLASS, Bars.MULLION, false)
	_kquad(width - 4.15, width - 0.02, _g + 0.04, _g + 3.72, 0.04, NAR_BRICK)
	kit_face(0.04)
	kit_casement(width - 2.05, _g + 0.84, 1.88, 0.67, NAR_FRAME, NAR_GLASS, Bars.MULLION, false)
	kit_face(0.0)
	kit_casement(width - 9.25, _g + 1.50, 1.20, 1.22, NAR_FRAME, NAR_GLASS, Bars.MULLION, false)


## The bridge approach sees a single panel above the brick corner. Its back exposes the lattice.
func _nar_billboard(a: Vector2, b: Vector2, braced := true) -> void:
	var width := kit_front(a, b)
	var base := _g + 3.93
	var bottom := _g + 5.69
	var top := bottom + 4.0
	var steel := NAR_FRAME.darkened(0.13)
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	_lbox(width * 0.5, 0.0, width * 0.5, 0.065, bottom, top, NAR_METAL)
	_kquad(0.12, width - 0.12, bottom + 0.12, top - 0.12, 0.10, Color("#292a39"))
	for u: float in [0.27, width * 0.5, width - 0.27]:
		_beam(at.call(u, -0.14, base), at.call(u, -0.14, top - 0.16), 0.15, steel)
		if braced:
			_beam(at.call(u, -3.38, base), at.call(u, -0.18, bottom + 1.05), 0.14, steel)
	if braced:
		_beam(at.call(0.24, -3.21, base + 0.17), at.call(width - 0.24, -3.21, base + 0.17), 0.11, steel)
	for y: float in [base + 0.33, bottom + 0.27, top - 0.24]:
		_beam(at.call(0.24, -0.18, y), at.call(width - 0.24, -0.18, y), 0.11, steel)
	for u: float in [0.28, width * 0.5]:
		var next := u + width * 0.5 - 0.27
		_beam(at.call(u, -0.22, base + 0.36), at.call(next, -0.22, bottom + 0.27), 0.085, steel)
		_beam(at.call(next, -0.33, base + 0.36), at.call(u, -0.33, bottom + 0.27), 0.085, steel)
	kit_face(0.10)
	# Two lines allow full-size characters on a 9 m panel, lit after dusk. The comma has a descender.
	var headline := "KEBAB FM"
	var headline_height := 7.0 * 8.30 / PixelFont.width(headline)
	kit_letters(headline, width * 0.5, bottom + 2.12, headline_height, NAR_FRAME, M_LAMP, true)
	kit_letters("87,3", width * 0.5, bottom + 0.36, 1.62, Color("#ffc66b"), M_LAMP)


## The mapped canopy retains its footprint. Yard pieces use the service lane's frame with
## positive v towards the river, which keeps both the redrawn plots and the deck off the lane.
func _nar_retail_yard(canopy: PackedVector2Array) -> void:
	var length := kit_front(canopy[0], canopy[1])
	var width := _local(canopy[2]).y
	_g = _ground_under(canopy)
	_lbox(length * 0.5, width * 0.5, length * 0.5 + 0.12, width * 0.5 + 0.10,
			_g + 2.47, _g + 2.64, NAR_ROOF.darkened(0.15))
	_gable(-0.12, length + 0.12, width * 0.5, width * 0.5 + 0.10, _g + 2.64, 0.42, NAR_METAL, NAR_ROOF)
	for u: float in [0.40, length * 0.35, length * 0.66, length - 0.40]:
		for v: float in [0.23, width - 0.23]:
			var support := _rect(u, v, 0.09, 0.09)
			var ground := _ground_under(support)
			_prism(support, ground - 0.18, _g + 2.48, NAR_METAL, Color.TRANSPARENT)
			_collide_span(support, ground - 0.18, _g + 2.48)
	kit_front(Vector2(1428.0, -190.0), Vector2(1470.0, -120.0))
	var tent := _rect(30.0, -4.25, 4.20, 2.00)
	var terrace := _rect(49.05, -4.06, 3.02, 2.60)
	var container_at := _local(Vector2(1433.8, -159.8))
	var container := _rect(container_at.x, container_at.y, 2.70, 0.85)
	var deck := _rect(39.75, -4.12, 4.90, 1.88)
	var hedge := _rect(39.50, -1.90, 4.35, 0.19)
	var fence_from := _w(26.15, -10.0)
	var fence_gap_a := _w(42.20, -10.0)
	var fence_gap_b := _w(45.15, -10.0)
	var fence_to := _w(52.10, -10.0)
	var strings: Array[Vector2] = [_w(35.08, -2.57), _w(44.39, -2.57), _w(35.08, -5.63), _w(44.39, -5.63)]
	_nar_yard_hut(container, 2.44, NAR_FRAME)
	_pp_drape(terrace, NAR_CONCRETE.lightened(0.25), 0.09)
	_nar_forecourt()
	_nar_club_tent(tent)
	kit_front(Vector2(1428.0, -190.0), Vector2(1470.0, -120.0))
	var deck_y := -INF
	for p in deck:
		deck_y = maxf(deck_y, map.terrain_height(p.x, p.y))
	deck_y += 0.13
	var deck_foot := _ground_under(deck) - 0.23
	_prism(deck, deck_foot, deck_y, NAR_DECK.darkened(0.25), NAR_DECK)
	_collide_span(deck, deck_foot, deck_y)
	kit_front(deck[0], deck[1])
	# Long dark seams keep the deck legible above the small tables and canopy fabric.
	for v: float in [0.57, 1.23, 1.89, 2.55, 3.21]:
		_cap(_lrect(Rect2(0.06, v, _front_w - 0.12, 0.055)), deck_y + 0.033, NAR_DECK.darkened(0.19))
	_nar_patio_table(_w(2.23, 1.88), deck_y, Color("#f1e4ce"))
	_nar_patio_table(_w(7.40, 1.88), deck_y, Color("#e4e1d6"))
	var hedge_y := _mean_ground(hedge)
	var leaf := Color("#48543c")
	_frustum(hedge, _ground_under(hedge) - 0.10, _ring_out(hedge, -0.075), hedge_y + 0.67, leaf, leaf.lightened(0.14))
	_collide_span(hedge, _ground_under(hedge) - 0.10, hedge_y + 0.67)
	_nar_patio_string(strings[0], strings[1], deck_y)
	_nar_patio_string(strings[2], strings[3], deck_y)
	_nar_forecourt_fence(fence_from, fence_gap_a)
	_nar_forecourt_fence(fence_gap_b, fence_to)


## The small flat-roofed container by the service lane, on its own terrain.
func _nar_yard_hut(ring: PackedVector2Array, h: float, wall: Color) -> void:
	var g := _mean_ground(ring)
	var foot := _ground_under(ring) - 0.27
	_prism(ring, foot, g + h - 0.15, wall, Color.TRANSPARENT)
	_prism(_ring_out(ring, 0.10), g + h - 0.15, g + h, NAR_FRAME.darkened(0.05), NAR_FRAME.lightened(0.10))
	_collide_span(ring, foot, g + h)
	var width := kit_front_out(ring[0], ring[3], (ring[0] - ring[1]).normalized())
	kit_door(width * 0.50, g + 0.10, 1.89, 0.61, NAR_METAL, wall.darkened(0.15))


## The club's white marquee: low cloth walls, a shallow ridge and clear panes towards the deck.
func _nar_club_tent(ring: PackedVector2Array) -> void:
	var length := kit_front(ring[0], ring[1])
	var depth := _local(ring[2]).y
	_g = _mean_ground(ring)
	var foot := _ground_under(ring) - 0.20
	_prism(ring, foot, _g + 2.15, NAR_FRAME, Color.TRANSPARENT)
	_gable(-0.10, length + 0.10, depth * 0.5, absf(depth) * 0.5 + 0.10, _g + 2.15, 0.85,
			NAR_FRAME, NAR_FRAME.lightened(0.12))
	_collide_span(ring, foot, _g + 2.15)
	var g := _g
	var middle := _centre(ring)
	for edge: int in [0, 1, 2]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, (a + b) * 0.5 - middle)
		var bays := roundi(width / 2.1)
		for i in bays:
			kit_shop_pane(width * (float(i) + 0.5) / bays, g + 0.45, g + 1.85,
					width / (2.7 * bays), NAR_FRAME, NAR_GLASS)


## The pale car park above the club. The mapped stone wall (centrum.json `lines`) holds its edge, with
## three small ad panels standing against it.
func _nar_forecourt() -> void:
	kit_front(Vector2(1465.0, -189.0), Vector2(1475.0, -177.0))   # along the kerb
	_nar_drape_cells(PackedVector2Array([Vector2(1439.9, -191.6), Vector2(1434.1, -185.4),
			Vector2(1451.9, -168.1), Vector2(1467.9, -150.9), Vector2(1475.7, -156.6),
			Vector2(1481.0, -157.2), Vector2(1449.8, -195.0)]), Color("#b9b6ae"), 0.07)
	var length := kit_front(Vector2(1451.7, -168.1), Vector2(1467.8, -150.8))
	for i in 3:
		var u := length * (0.18 + 0.28 * i)
		var at := _w(u, 0.0)
		var g: float = map.terrain_height(at.x, at.y)
		var face: Color = [Color("#b8b9b4"), Color("#8f3f4c"), Color("#3f5f78")][i]
		_lbox(u, 0.0, 0.07, 0.07, g - 0.15, g + 2.1, NAR_METAL)
		_lbox(u, 0.0, 1.55, 0.09, g + 2.05, g + 3.15, face)


## A broad tabletop and sail mark each seating group when the camera looks down on the deck.
func _nar_patio_table(centre: Vector2, deck_y: float, fabric: Color) -> void:
	var g: float = maxf(map.terrain_height(centre.x, centre.y), deck_y)
	var pole := _square(centre, 0.052)
	var table := _circle(centre, 0.68, 8)
	_prism(pole, g - 0.10, g + 2.44, NAR_METAL, Color.TRANSPARENT)
	_prism(table, g + 0.68, g + 0.78, NAR_DECK.darkened(0.27), NAR_DECK.lightened(0.12))
	var cover := _circle(centre, 1.24, 8)
	_pyramid(cover, g + 2.07, g + 2.45, fabric)
	_collide_span(table, g + 0.56, g + 0.78)
	_collide_span(pole, g - 0.12, g + 2.44)


## The sagging wires ride on separate posts. The shared lamp's night-only setting hides the bulbs by day.
func _nar_patio_string(a: Vector2, b: Vector2, deck_y: float) -> void:
	var width := kit_front(a, b)
	kit_face(-0.125)
	var y0: float = maxf(map.terrain_height(a.x, a.y), deck_y)
	var y1: float = maxf(map.terrain_height(b.x, b.y), deck_y)
	for u: float in [0.0, width]:
		var ground := y0 if is_zero_approx(u) else y1
		var post := _rect(u, 0.0, 0.065, 0.065)
		_prism(post, ground - 0.17, ground + 3.24, NAR_WOOD, NAR_WOOD)
		_collide_span(post, ground - 0.17, ground + 3.24)
	var previous := Vector3(a.x, y0 + 3.16, a.y)
	for i in range(1, 11):
		var t := float(i) / 10.0
		var p := a.lerp(b, t)
		var h := lerpf(y0, y1, t) + 3.16 - 0.37 * sin(PI * t)
		var next := Vector3(p.x, h, p.y)
		kit_stay(previous, next, Vector3.UP, 0.035, NAR_WOOD)
		if i < 10:
			kit_edge_line(Vector2(width * t - 0.055, h - 0.054), Vector2(width * t + 0.055, h - 0.054),
					Color("#d5a46a"), 0.11, M_NIGHT_LAMP)
		previous = next


## The light timber fence separates the forecourt without closing the service lane or yard entrance.
func _nar_forecourt_fence(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	var spans := ceili(width / 2.8)
	var wood := NAR_DECK.darkened(0.12)
	var prev := Vector3.ZERO
	for i in spans + 1:
		var u := width * float(i) / spans
		var p := _w(u, 0.0)
		var g: float = map.terrain_height(p.x, p.y)
		var at := Vector3(p.x, g, p.y)
		_prism(_square(p, 0.074), g - 0.15, g + 1.20, wood.darkened(0.15), wood)
		if i > 0:
			for h: float in [0.32, 0.88]:
				_beam(prev + Vector3.UP * h, at + Vector3.UP * h, 0.088, wood)
			for t: float in [0.2, 0.4, 0.6, 0.8]:
				var tab := prev.lerp(at, t) + Vector3(_b.x, 0.0, _b.y) * 0.084
				tab.y = map.terrain_height(tab.x, tab.z)
				kit_stay(tab + Vector3.UP * 0.10, tab + Vector3.UP * 1.08,
						Vector3(_b.x, 0.0, _b.y), 0.27, wood.lightened(0.12))
			map._solid(&"landmark", [prev - Vector3.UP * 0.15, at - Vector3.UP * 0.15,
					at + Vector3.UP * 1.20, prev - Vector3.UP * 0.15, at + Vector3.UP * 1.20,
					prev + Vector3.UP * 1.20], _r2)
		prev = at

## The plain back faces follow the pitches and colours seen above the river path.
func _build_nar_toalety(site: Dictionary) -> void:
	_mode = M_STONE
	for ring: PackedVector2Array in site["zone"]:
		var length := kit_front(ring[1], ring[2])
		var width := absf(_local(ring[3]).y)
		if ring.size() > 4:
			width = absf(_local(ring[4]).y)
		var half := width * 0.5
		_g = _ground_under(ring)
		var body := _rect(length * 0.5, half, length * 0.5, half)
		_prism(body, _g - 0.28, _g + 2.56, NAR_WOOD, Color.TRANSPARENT)
		_collide_low(body, 2.56)
		_lbox(length * 0.5, half, length * 0.5 + 0.23, half + 0.23,
				_g + 2.56, _g + 2.70, NAR_ROOF.darkened(0.36))
		_gable(-0.23, length + 0.23, half, half + 0.23, _g + 2.70, 1.38,
				NAR_FRAME, NAR_ROOF.darkened(0.36))
		var far_end := _w(0.0, width)
		var near_end := _w(0.0, 0.0)
		# Shallow joints read as timber in the road view without dressing the wooded wall.
		var road_a := _w(length, 0.0)
		var road_b := _w(0.0, 0.0)
		kit_front(road_a, road_b)
		kit_joints(0.20, length - 0.20, _g + 0.06, _g + 2.49, 0.76, 8.0, NAR_WOOD)
		var end := kit_front(near_end, far_end)
		_kquad(0.08, end - 0.08, _g + 0.10, _g + 2.53, 0.04, NAR_FRAME)


## The pavilion's glass end is tall in the middle because the side roofs stop a storey below it.
func _build_nar_pawilon(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	var annex: PackedVector2Array = site["zone"][1]
	var length := kit_front(ring[0], ring[1])
	var width := _local(ring[4]).y
	_g = _mean_ground(ring)
	_mode = M_STONE
	var wall := NAR_PLASTER.darkened(0.05)
	var roof := Color("#777c7d")
	var base := _ground_under(ring) - 0.30
	_prism(ring, base, _g + 2.95, wall, roof)
	_collide_span(ring, base, _g + 3.0)
	var middle := _lrect(Rect2(0.12, 4.65, length - 0.22, width - 10.15))
	_prism(middle, _g + 2.90, _g + 5.43, wall.lightened(0.10), roof.lightened(0.10))
	# The white plant on the low west strip and dark vents on the raised centre break the plan.
	_lbox(16.0, width - 2.85, 2.1, 1.17, _g + 2.88, _g + 3.90, NAR_PLASTER)
	_lbox(15.6, width - 2.60, 0.85, 0.73, _g + 3.84, _g + 4.54, NAR_FRAME)
	_lbox(19.30, width - 2.85, 0.62, 0.91, _g + 2.90, _g + 3.45, NAR_METAL)
	for at: Vector2 in [Vector2(9.8, 13.6), Vector2(12.2, 10.5), Vector2(13.5, 11.8), Vector2(18.5, 6.0)]:
		_lbox(at.x, at.y, 0.25, 0.24, _g + 5.38, _g + 5.76, NAR_METAL)
	var length_out := _a
	var side_out := _b
	var lower_south_a := _w(length, 4.65)
	var lower_south_b := _w(length, width - 5.50)
	var lower_north_a := _w(0.12, 4.65)
	var lower_north_b := _w(0.12, width - 5.50)
	for edge: int in [0, 2]:
		var a := middle[edge]
		var b := middle[edge + 1]
		var front := kit_front_out(a, b, -side_out if edge == 0 else side_out)
		var cols: Array[float] = []
		for bay in 11:
			cols.append(lerpf(1.65, front - 1.65, float(bay) / 10.0))
		kit_casements(cols, [_g + 3.54], 0.96, 0.61, NAR_FRAME, NAR_GLASS, Bars.NONE,
				false, Color.TRANSPARENT, [], false)
	var north := kit_front_out(lower_north_a, lower_north_b, -length_out)
	kit_casements(kit_rhythm(0.4, north - 0.4, [-0.45, 1, 1, 1, 1, 1, 1, -0.45]),
			[_g + 3.54], 1.03, 0.67, NAR_FRAME, NAR_GLASS, Bars.NONE, false, Color.TRANSPARENT, [], false)
	# The lower wall is a few centimetres ahead of the monitor at its ends.
	kit_face(0.15)
	kit_casements(kit_rhythm(0.4, north - 0.4, [-0.45, 1, 1, 1, 1, 1, 1, -0.45]),
			[_g + 1.12], 1.03, 0.67, NAR_FRAME, NAR_GLASS, Bars.NONE, false, Color.TRANSPARENT, [], false)
	var south := kit_front_out(lower_south_a, lower_south_b, length_out)
	kit_night("public_dark", 5.43)
	var lit: Array[Vector2i] = []
	for bay in 10:
		lit.append(Vector2i(bay, 0))
	kit_curtain_grid(0.18, south - 0.18, [_g + 0.31, _g + 2.91, _g + 5.18], 10,
			NAR_GLASS, NAR_FRAME, lit, pack_pane(0, 0.25, 0.7), 0.12, 0.16)
	_g = _ground_under(annex)
	_prism(annex, _g - 0.25, _g + 1.75, wall, NAR_CONCRETE.lightened(0.18))
	_collide_low(annex, 1.75)


## The technical plant reads as equipment on a court. Keep the empty square visible from above.
func _build_nar_wentylatornia(site: Dictionary) -> void:
	var main: PackedVector2Array = site["zone"][0]
	var west: PackedVector2Array = site["zone"][1]
	kit_front(main[0], main[1])
	_mode = M_STONE
	var court := _lrect(Rect2(-3.2, -2.3, 28.7, 30.8))
	var square := _rect(8.4, 17.7, 5.15, 4.25)
	_nar_drape_cells(court, Color("#b8b0a2"), 0.055)
	_nar_drape_cells(square, Color("#918b83"), 0.125)
	var south := _rect(21.0, 6.62, 2.40, 5.55)
	_nar_plant_pad(main, _centre(main), false)
	_nar_plant_pad(south, _centre(south), true)
	_g = _ground_under(west)
	_prism(west, _g - 0.30, _g + 2.30, NAR_PLASTER, NAR_PLASTER.lightened(0.16))
	_collide_low(west, 2.30)
	var gates: Array[PackedVector2Array] = [
		PackedVector2Array([_w(25.5, 15.0), _w(25.5, -2.3), _w(-3.2, -2.3), _w(-3.2, 28.5), _w(7.4, 28.5)]),
		PackedVector2Array([_w(21.0, 28.5), _w(25.5, 28.5), _w(25.5, 21.0)]),
	]
	for line in gates:
		_nar_plant_fence(line)


## Lays paving on uneven ground in cells of about 4 m along the current front's axes. One big sheet
## cuts through the ground's humps.
func _nar_drape_cells(ring: PackedVector2Array, colour: Color, lift: float) -> void:
	var box := Rect2(_local(ring[0]), Vector2.ZERO)
	for p in ring:
		box = box.expand(_local(p))
	var nu := ceili(box.size.x / 4.0)
	var nv := ceili(box.size.y / 4.0)
	var cell := box.size / Vector2(nu, nv)
	for i in nu:
		for k in nv:
			var square := _lrect(Rect2(box.position + cell * Vector2(i, k), cell))
			for part: PackedVector2Array in Geometry2D.intersect_polygons(square, ring):
				_pp_drape(part, colour, lift)


## The highest ground under a rectangle in the current front's axes, sampled about every 2 m.
func _nar_ground_top(ring: PackedVector2Array) -> float:
	var box := Rect2(_local(ring[0]), Vector2.ZERO)
	for p in ring:
		box = box.expand(_local(p))
	var top := -INF
	var nu := ceili(box.size.x / 2.0)
	var nv := ceili(box.size.y / 2.0)
	for i in nu + 1:
		for k in nv + 1:
			var p := _w(box.position.x + box.size.x * i / nu, box.position.y + box.size.y * k / nv)
			top = maxf(top, map.terrain_height(p.x, p.y))
	return top


## The two raised pads have red perimeter paving and separately seated equipment.
func _nar_plant_pad(pad: PackedVector2Array, centre: Vector2, small: bool) -> void:
	var red := Color("#ae756e")
	var base := _ground_under(pad)
	var deck := maxf(_mean_ground(pad) + 0.19, _nar_ground_top(pad) + 0.12)
	_prism(pad, base - 0.26, deck, NAR_CONCRETE, NAR_CONCRETE.lightened(0.15))
	if deck - base > 0.4:
		_collide_span(pad, base - 0.35, deck)  # on the slope's low side the pad is a wall
	_pp_drape(_ring_out(pad, 0.61), red, 0.112)
	var c := _local(centre)
	var units: Array[Vector4] = [Vector4(-4.0, -3.4, 1.16, 1.02), Vector4(-1.1, -3.4, 1.16, 1.02),
		Vector4(1.8, -3.4, 1.16, 1.02), Vector4(4.7, -3.4, 1.16, 1.02),
		Vector4(3.6, 2.5, 1.89, 1.50), Vector4(-2.6, 1.2, 1.95, 0.65)]
	if small:
		units = [Vector4(0.0, -3.15, 1.43, 1.26), Vector4(0.0, 0.0, 1.43, 1.26),
				Vector4(0.0, 3.15, 1.43, 1.26)]
	for i in units.size():
		var unit := units[i]
		var footprint := _rect(c.x + unit.x, c.y + unit.y, unit.z, unit.w)
		var pos := _centre(footprint)
		var foot: float = maxf(deck, map.terrain_height(pos.x, pos.y) + 0.12)
		var h := 0.48 if small or i < 4 else (1.62 if i == 4 else 0.89)
		_prism(footprint, minf(deck, foot) - 0.04, foot + h, NAR_PLASTER,
				NAR_METAL if i == 4 else NAR_PLASTER.darkened(0.12))
		_collide_span(footprint, minf(deck, foot) - 0.35, foot + h)
		if not small and i >= 4:
			_lbox(c.x + unit.x + 0.38, c.y + unit.y, 0.33, 0.38,
					foot + h - 0.06, foot + h + 0.43, NAR_METAL.darkened(0.25))


## Open fence: the rails run between each pair of surveyed feet and leave the driveway gap clear.
func _nar_plant_fence(line: PackedVector2Array) -> void:
	var rail := Color("#545e57")
	for edge in line.size() - 1:
		var from := line[edge]
		var to := line[edge + 1]
		var along := (to - from).normalized()
		var facing := Vector3(along.y, 0.0, -along.x)
		var spans := ceili(from.distance_to(to) / 3.7)
		var a := from
		var ga: float = map.terrain_height(a.x, a.y)
		for i in spans + 1:
			var b := from.lerp(to, float(i) / spans)
			var gb: float = map.terrain_height(b.x, b.y)
			var is_corner := i == 0 or i == spans
			if i < spans or edge == line.size() - 2:
				if is_corner:
					_prism(_square(b, 0.059), gb - 0.18, gb + 1.92, rail, rail)
				else:
					kit_stay(Vector3(b.x, gb - 0.10, b.y), Vector3(b.x, gb + 1.90, b.y),
							facing, 0.11, rail)
			if i > 0:
				for y: float in [0.22, 1.85]:
					kit_stay(Vector3(a.x, ga + y, a.y), Vector3(b.x, gb + y, b.y),
							Vector3.UP, 0.070, rail)
				var mid := a.lerp(b, 0.5)
				var gm: float = map.terrain_height(mid.x, mid.y)
				kit_stay(Vector3(mid.x, gm - 0.07, mid.y), Vector3(mid.x, gm + 1.85, mid.y),
						facing, 0.045, rail)
				var wall := [Vector3(a.x, ga - 0.12, a.y), Vector3(b.x, gb - 0.12, b.y),
						Vector3(b.x, gb + 1.92, b.y), Vector3(a.x, ga + 1.92, a.y)]
				map._solid(&"landmark", [wall[0], wall[1], wall[2], wall[0], wall[2], wall[3]], _r2)
			a = b
			ga = gb


## The two outer deck strips keep their mapped curves. Their closed ends return into the podium.
func _build_nar_brama(site: Dictionary) -> void:
	_mode = M_STONE
	var south: PackedVector2Array = site["zone"][0]
	var west: PackedVector2Array = site["zone"][1]
	_nar_garage_strip(south, [5, 4, 3, 2, 1], [7, 8, 9, 10, 11],
			Vector2(1477.0, -430.4), Vector3(5.0, 0.60, 0.94))
	_nar_garage_strip(west, [6, 5, 4, 3, 2], [8, 9, 10, 11, 0],
			Vector2(1338.7, -686.8), Vector3(7.0, 0.22, 0.59))


## The strips' walls reach this far under the ground at their corners (m): it dips between two of them.
const NAR_STRIP_FOOT := 2.5


## The driveway edge gains a parapet over its bands, the opposite edge and the low end a plain coping.
func _nar_garage_strip(ring: PackedVector2Array, drive: Array[int], bank: Array[int], back: Vector2,
		mouth: Vector3) -> void:
	_g = _ground_under(ring)
	var prev: Array[Vector3] = []
	# The bank bulges between two corners: both ends of a bay stand over its highest ground, or the
	# ground comes through the deck and a car rolls over the coping.
	var ground := PackedFloat32Array()
	ground.resize(drive.size())
	ground.fill(-INF)
	for i in drive.size() - 1:
		for q in 9:
			var d := ring[drive[i]].lerp(ring[drive[i + 1]], q / 8.0)
			var e := ring[bank[i]].lerp(ring[bank[i + 1]], q / 8.0)
			for r in 5:
				var at := d.lerp(e, r / 4.0)
				var h: float = map.terrain_height(at.x, at.y)
				ground[i] = maxf(ground[i], h)
				ground[i + 1] = maxf(ground[i + 1], h)
	for i in drive.size():
		var a := ring[drive[i]]
		var b := ring[bank[i]]
		var drive_ground: float = map.terrain_height(a.x, a.y)
		var bank_ground: float = map.terrain_height(b.x, b.y)
		var y := maxf(ground[i] + 0.15, _g + lerpf(0.32, 4.75, float(i) / (drive.size() - 1)))
		var now: Array[Vector3] = [Vector3(a.x, y, a.y), Vector3(b.x, y, b.y),
				Vector3(a.x, drive_ground - NAR_STRIP_FOOT, a.y), Vector3(b.x, bank_ground - NAR_STRIP_FOOT, b.y)]
		if not prev.is_empty():
			var out := (prev[0] - prev[1]).slide(Vector3.UP).normalized()
			_quad(prev[0], now[0], now[1], prev[1], Vector3.UP, NAR_ROOF)
			_quad(prev[2], now[2], now[0], prev[0], out, NAR_CONCRETE)
			_quad(prev[3], now[3], now[1], prev[1], -out, NAR_CONCRETE.darkened(0.12))
			_beam(prev[0] - out * 0.14 + Vector3.UP * 0.29,
					now[0] - out * 0.14 + Vector3.UP * 0.29, 0.57, NAR_CONCRETE.lightened(0.15))
			kit_front_out(Vector2(prev[0].x, prev[0].z), a, Vector2(out.x, out.z))
			var top := minf(prev[0].y, now[0].y)
			kit_bands(0.14, _front_w - 0.14, maxf(now[2].y, prev[2].y) + NAR_STRIP_FOOT - 0.32, top - 0.05, 0.58,
					NAR_CONCRETE, true)
			map._solid(&"landmark", [prev[2], now[2], now[0] + Vector3.UP * 0.58, prev[2],
					now[0] + Vector3.UP * 0.58, prev[0] + Vector3.UP * 0.58], _r2)
			# The bank stands almost level with the deck, so its coping is what keeps a car off the ramp.
			_beam(prev[1] + out * 0.14 + Vector3.UP * 0.29,
					now[1] + out * 0.14 + Vector3.UP * 0.29, 0.57, NAR_CONCRETE.lightened(0.08))
			map._solid(&"landmark", [prev[3], now[3], now[1] + Vector3.UP * 0.58, prev[3],
					now[1] + Vector3.UP * 0.58, prev[1] + Vector3.UP * 0.58], _r2)
		else:
			_quad(now[3], now[2], now[0], now[1],
					Vector3(now[0].z - now[1].z, 0.0, now[1].x - now[0].x).normalized(), NAR_CONCRETE)
			_beam(now[1] + Vector3.UP * 0.29, now[0] + Vector3.UP * 0.29, 0.57, NAR_CONCRETE.lightened(0.15))
			map._solid(&"landmark", [now[3], now[2], now[0] + Vector3.UP * 0.58, now[3],
					now[0] + Vector3.UP * 0.58, now[1] + Vector3.UP * 0.58], _r2)
		prev = now
	var end := Vector2(prev[0].x, prev[0].z)
	_nar_garage_portal(end, back, ring[drive[-2]] - end, prev[0].y, mouth)
	_quad(prev[2], prev[3], prev[1], prev[0],
			Vector3(prev[1].z - prev[0].z, 0.0, prev[0].x - prev[1].x).normalized(), NAR_CONCRETE)
	_beam(prev[0] + Vector3.UP * 0.29, prev[1] + Vector3.UP * 0.29, 0.57, NAR_CONCRETE.lightened(0.08))
	map._solid(&"landmark", [prev[2], prev[3], prev[1] + Vector3.UP * 0.58, prev[2],
			prev[1] + Vector3.UP * 0.58, prev[0] + Vector3.UP * 0.58], _r2)


## The deck covers a short return. Set the face forward over the low portion of the mapped apron,
## and leave the bank under the two approach lanes at its own level.
func _nar_garage_portal(a: Vector2, b: Vector2, out: Vector2, top: float, mouth: Vector3) -> void:
	var width := kit_front_out(a, b, out)
	var from_outer := _o.is_equal_approx(a)
	var left := width * (mouth.y if from_outer else 1.0 - mouth.z)
	var right := width * (mouth.z if from_outer else 1.0 - mouth.y)
	var centre := (left + right) * 0.5
	var ground := -INF
	for i in 5:
		var at := _w(lerpf(left, right, float(i) / 4.0), mouth.x)
		ground = maxf(ground, map.terrain_height(at.x, at.y))
	var clear := minf(ground + 3.35, top - 0.55)
	# The far end stops where the bank rises over the roof, or a car would roll from the bank through it.
	var near := 0.05
	var far := width - 0.05
	while far - near > right - left + 1.0:
		var bank := -INF
		for i in 5:
			var at := _w(far if from_outer else near, mouth.x * i / 4.0)
			bank = maxf(bank, map.terrain_height(at.x, at.y))
		if bank <= top:
			break
		if from_outer:
			far -= 0.5
		else:
			near += 0.5
	var cap := _lrect(Rect2(near, -0.06, far - near, mouth.x + 0.29))
	_prism(cap, clear, top + 0.24, NAR_CONCRETE, NAR_ROOF)
	_soffit(cap, clear, NAR_CONCRETE.darkened(0.45))
	# The bank behind lies level with the roof: a coping on its three inner sides keeps a car off it.
	for i in cap.size():
		var p := cap[i]
		var q := cap[(i + 1) % cap.size()]
		if ((p + q) * 0.5 - _o).dot(_b) * signf((_w(0.0, 1.0) - _o).dot(_b)) < mouth.x:
			# Each a hand lower than the last, and short of the ledge, so no two tops share a plane.
			var y := top + 0.52 - 0.05 * i
			var trim := (q - p).normalized() * 0.4
			_beam(Vector3(p.x + trim.x, y, p.y + trim.y), Vector3(q.x - trim.x, y, q.y - trim.y), 0.52 - 0.02 * i, NAR_CONCRETE.lightened(0.08))
	_collide_span(cap, clear, top + 0.76)
	for run: Vector2 in [Vector2(near, left), Vector2(centre - 0.30, centre + 0.30), Vector2(right, far)]:
		# The outer two run back to the deck: nothing stands open behind the doors.
		var depth := 2.4 if run.x > near and run.y < far else mouth.x + 0.06
		var pier := _lrect(Rect2(run.x, mouth.x - depth, run.y - run.x, depth))
		var foot := minf(clear - 0.25, _ground_under(pier) - NAR_STRIP_FOOT)
		_prism(pier, foot, clear, NAR_CONCRETE, Color.TRANSPARENT)
		_collide_span(pier, foot, clear)
	# No mapped lane goes in, so each opening ends in a dark door that stops a car.
	var door := _lrect(Rect2(left - 0.1, mouth.x - 2.2, right - left + 0.2, 0.2))
	var sill := minf(clear - 0.25, _ground_under(door) - 0.29)
	_prism(door, sill, clear, NAR_CONCRETE.darkened(0.72), Color.TRANSPARENT)
	_collide_span(door, sill, clear)
	kit_face(mouth.x + 0.08)
	kit_ledge(near + 0.07, far - 0.07, top + 0.24, 0.34, NAR_CONCRETE.lightened(0.18), 0.10)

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


# --- Allegro, Grochowska 357 (docs/landmarks/specs/allegro_bliska.md) ---

const ALLEGRO_ORIGIN := Vector2(2133.0, -1376.0)
const ALLEGRO_AXIS := Vector2(0.99484, 0.10147)
const ALLEGRO_WALL := Color("#e0d9c9")
const ALLEGRO_TERRACE := Color("#928477")
const ALLEGRO_TILE := Color("#a65b4a")
const ALLEGRO_ACCENT := Color("#a18d77")
const ALLEGRO_FRAME := Color("#545453")
const ALLEGRO_STAIR_FRAME := Color("#d5ccbc")
const ALLEGRO_STAIR_GLASS := Color("#a59880")
const ALLEGRO_GLASS := Color("#65727d")
const ALLEGRO_NORTH_STAIRS := [14.9, 30.04, 45.2]
const ALLEGRO_WEST_STAIRS := [30.0, 47.55]
const ALLEGRO_NORTH_DORMERS := [9.5, 20.7, 26.3, 36.0, 41.3, 51.1]
const ALLEGRO_COURT_DORMERS := [18.1, 24.5, 30.9, 37.4, 43.8]
const ALLEGRO_WEST_DORMERS := [12.7, 20.4, 37.9, 54.0]


func _build_allegro(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(ALLEGRO_ORIGIN, ALLEGRO_ORIGIN + ALLEGRO_AXIS)
	var frame := Transform2D(_a, _b, _o)
	var eaves := _g + 22.4
	# The two shoulders are pulled back from the street. The west one clears a separate service roof.
	var tiled_wings := _lpoly([[0.35, 7.7], [7.2, 7.7], [7.2, 0.85], [52.8, 0.85],
		[52.8, 7.7], [59.55, 7.7], [59.55, 14.8], [13.9, 14.8], [13.9, 56.7], [0.35, 56.7]])
	_prism(tiled_wings, _g - 1.25, eaves, ALLEGRO_WALL, Color.TRANSPARENT)
	var ridge := _lpoly([[6.65, 10.55], [10.0, 10.55], [10.0, 7.65], [50.1, 7.65],
		[50.1, 10.55], [53.1, 10.55], [53.1, 11.1], [7.65, 11.1], [7.65, 51.1], [6.65, 51.1]])
	_frustum(tiled_wings, eaves, ridge, _g + 27.7, ALLEGRO_TILE, ALLEGRO_TILE.darkened(0.10))

	# The east arm has successively shorter decks toward the lake.
	var east_arm := _lrect(Rect2(45.95, 14.8, 13.6, 30.6))
	_prism(east_arm, _g - 1.25, _g + 19.2, ALLEGRO_WALL.darkened(0.07), ALLEGRO_TERRACE)
	_lbox(52.9, 26.95, 6.18, 12.15, _g + 19.2, eaves, ALLEGRO_WALL.darkened(0.07), M_STONE,
			ALLEGRO_TERRACE)
	_lbox(52.7, 20.95, 5.4, 6.15, eaves, _g + 25.6, ALLEGRO_WALL, M_STONE, ALLEGRO_TERRACE)
	_parapet(east_arm, _g + 19.2, 0.29, Color("#d2c6b6"))

	# Stair towers rise through the eaves. Lower dormers sit between and behind them.
	var stair_wall := Color("#c1ac97")
	var dormer_wall := Color("#d3bba5")
	for u: float in ALLEGRO_NORTH_STAIRS:
		_lbox(u, 1.55, 1.66, 2.05, _g - 1.25, _g + 26.6, stair_wall, M_STONE, Color("#b68474"))
	for v: float in ALLEGRO_WEST_STAIRS:
		_lbox(1.32, v, 1.98, 2.75, _g - 1.25, _g + 26.5, stair_wall, M_STONE, Color("#b68474"))
	for u: float in ALLEGRO_NORTH_DORMERS:
		_lbox(u, 3.5, 1.42, 1.37, eaves, _g + 25.4, dormer_wall, M_STONE, ALLEGRO_TILE)
	for u: float in ALLEGRO_COURT_DORMERS:
		_lbox(u, 12.0, 1.48, 1.28, eaves, _g + 25.15, dormer_wall, M_STONE, ALLEGRO_TILE)
	for v: float in ALLEGRO_WEST_DORMERS:
		_lbox(2.7, v, 1.22, 1.41, eaves, _g + 25.3, dormer_wall, M_STONE, ALLEGRO_TILE)
	_collide(tiled_wings)
	_collide(east_arm)
	_allegro_fronts(frame, tiled_wings, east_arm)


func _allegro_fronts(frame: Transform2D, wings: PackedVector2Array, east: PackedVector2Array) -> void:
	# North rhythm is written in kit order (east to west). The five blind bays have separate stair faces.
	_allegro_street(wings[3], wings[2], [1, 1, -0.8, 1, 1, 1, -0.8, 1, 1, 1, -0.8, 1, 1], 6)
	_allegro_street(wings[0], wings[9], [1, 1, 1.15, 1.25, -1.13, 1.2, 1.27, -1.10, 1.20], 6)
	_allegro_street(east[2], east[1], [1, 1, -0.8, 1, 1], 5)
	for face: Array in [[wings[9], wings[8], [1.4, 1, 1.4], 6], [east[3], east[2], [1, 1.4, 1], 5]]:
		_allegro_street(face[0], face[1], face[2], face[3])
		for level in range(1, face[3]):
			kit_balcony_run(1.05, _front_w - 1.05, _g + level * 3.2, Rail.GLASS, ALLEGRO_ACCENT,
					ALLEGRO_WALL, 1.05, ALLEGRO_WALL)
	# Lake-facing flats in seven stacks on the bar. The returns have long shared runs.
	var width := kit_front(wings[7], frame * Vector2(45.95, 14.8))
	kit_night("flats_warm", 22.4)
	kit_flat(6.0)
	var bays := kit_rhythm(0.72, width - 0.72, [1, 0.92, 1.2, 0.88, 1.2, 0.92, 1])
	for level in range(1, 7):
		for u: float in bays:
			kit_loggia(u, _g + level * 3.2, 2.57, 1.69, Rail.GLASS, ALLEGRO_ACCENT, ALLEGRO_WALL, ALLEGRO_GLASS)
	_allegro_court(wings[8], wings[7], 7, 6)
	_allegro_court(east[0], east[3], 5, 5)
	# The exposed west and east faces of the second terrace, and its lake end.
	_allegro_street(frame * Vector2(46.72, 14.8), frame * Vector2(46.72, 39.1), [1, 1.15, 1, 1], 1, 19.2)
	_allegro_street(frame * Vector2(59.08, 39.1), frame * Vector2(59.08, 14.8), [1, 1, -0.8, 1, 1], 1, 19.2)
	_allegro_street(frame * Vector2(46.72, 39.1), frame * Vector2(59.08, 39.1), [1, 1.4, 1], 1, 19.2)
	_allegro_street(frame * Vector2(47.3, 27.1), frame * Vector2(58.1, 27.1), [1, 1.4, 1], 1, 22.4)
	for u: float in ALLEGRO_NORTH_STAIRS:
		_allegro_stair(frame * Vector2(u + 1.66, -0.50), frame * Vector2(u - 1.66, -0.50), u == 30.04)
	for v: float in ALLEGRO_WEST_STAIRS:
		_allegro_stair(frame * Vector2(-0.66, v - 2.75), frame * Vector2(-0.66, v + 2.75), false)
	for u: float in ALLEGRO_NORTH_DORMERS:
		kit_front(frame * Vector2(u + 1.42, 2.13), frame * Vector2(u - 1.42, 2.13))
		kit_night("flats_warm", 25.4)
		kit_casement(1.42, _g + 24.45, 0.72, 0.71, ALLEGRO_FRAME, ALLEGRO_GLASS, Bars.MULLION, false)
	for u: float in ALLEGRO_COURT_DORMERS:
		kit_front(frame * Vector2(u - 1.48, 13.28), frame * Vector2(u + 1.48, 13.28))
		kit_night("flats_warm", 25.15)
		kit_casement(1.48, _g + 24.22, 0.72, 0.72, ALLEGRO_FRAME, ALLEGRO_GLASS, Bars.MULLION, false)
	for v: float in ALLEGRO_WEST_DORMERS:
		kit_front(frame * Vector2(1.48, v - 1.41), frame * Vector2(1.48, v + 1.41))
		kit_night("flats_warm", 25.3)
		kit_casement(1.41, _g + 24.26, 0.74, 0.70, ALLEGRO_FRAME, ALLEGRO_GLASS, Bars.MULLION, false)


func _allegro_street(a: Vector2, b: Vector2, rhythm: Array, count: int, base := 3.2) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm", base + count * 3.2)
	kit_flat(6.0)
	var bays := kit_rhythm(0.46, width - 0.46, rhythm)
	for level in count:
		var sill := _g + base + 0.83 + level * 3.2
		var height := 1.35 if count == 6 and level == 5 else 1.70
		for u: float in bays:
			kit_casement(u, sill, height, 0.77, ALLEGRO_FRAME, ALLEGRO_GLASS, Bars.MULLION, false)
	kit_shade(0.12, width - 0.12, _g + base + count * 3.2 - 0.11, 0.21, ALLEGRO_WALL)


func _allegro_court(a: Vector2, b: Vector2, count: int, floors: int) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm", (floors + 1) * 3.2)
	kit_flat(6.0)
	var bays := _spread(0.75, width - 0.75, count)
	for level in range(1, floors + 1):
		var y := _g + level * 3.2
		kit_panes(bays, [y + 0.28], 1.42, 2.10, ALLEGRO_GLASS)
		kit_balcony_run(0.75, width - 0.75, y, Rail.GLASS, ALLEGRO_ACCENT, ALLEGRO_WALL, 1.08, ALLEGRO_WALL)


func _allegro_stair(a: Vector2, b: Vector2, main_entry: bool) -> void:
	var centre := kit_front(a, b) * 0.5
	# The kit's fixed cream pane palette keeps the common stairs lit after the flats dim.
	kit_night("palace_warm", 26.5)
	kit_stair_strip(centre, _g + 3.15, _g + 21.82, 0.65, ALLEGRO_STAIR_FRAME, ALLEGRO_STAIR_GLASS, 1.58)
	kit_crown_band(_g + 22.45, _g + 25.77, ALLEGRO_STAIR_GLASS, centre - 0.65, centre + 0.65)
	kit_gateway(centre, _g + 0.1, 2.67, 0.81, ALLEGRO_ACCENT, false)
	kit_lobby(centre - 0.70, centre + 0.70, 2.55, Color("#cbb697") if main_entry else Color("#9a8e7a"))
# --- Warsaw Zoo pavilions (row 220) ------------------------------------------------------------

## The one-storey enclosure wraps the double-height octagonal elephant hall.
func _build_zoo_sloniarnia(site: Dictionary) -> void:
	var base := kit_ccw(site["zone"][0])
	_g = _ground_under(base)
	_mode = M_STONE
	var wall := Color("#d3c9b3")
	var deck := Color("#4c5057")
	_prism(base, _g - 1.0, _g + 4.9, wall, deck)
	_collide(base)
	var origin := Vector2(-49.3, -2636.0)
	kit_front(origin, origin + Vector2(-0.57755, -0.81635))
	_prism(_lpoly([[-17.8, 0.15], [-0.25, 0.15], [-0.4, 8.9], [-5.0, 13.2],
			[-20.0, 8.48], [-18.2, 8.55]]), _g + 4.9, _g + 6.0, wall, deck.lightened(0.11))
	# The octagon follows the north edge of the enclosure instead of the world axes.
	var roof_frame := Transform2D(deg_to_rad(10.0), Vector2(-20.0, -2641.2))
	var drum := roof_frame * _circle(Vector2.ZERO, 15.8, 8)
	var eave := roof_frame * _circle(Vector2.ZERO, 16.5, 8)
	var slope := roof_frame * _circle(Vector2.ZERO, 15.0, 8)
	var shoulder := roof_frame * _circle(Vector2.ZERO, 4.0, 8)
	_prism(drum, _g + 4.9, _g + 7.1, wall, Color.TRANSPARENT)
	_frustum(eave, _g + 7.1, slope, _g + 8.0, deck)
	_frustum(slope, _g + 8.0, shoulder, _g + 13.2, Color("#83959d"))
	var collar := roof_frame * _circle(Vector2.ZERO, 2.65, 8)
	_frustum(shoulder, _g + 13.2, collar, _g + 14.2, Color("#596e68"))
	_pyramid(collar, _g + 14.2, _g + 15.7, Color("#a8c2b7"))
	_zoo_sloniarnia_rooflights(base)
	_zoo_sloniarnia_facades(base, drum, wall)


## The octagonal flight hall stands over the western deck. The two main roofs flank a grass slot.
func _build_zoo_ptaszarnia(site: Dictionary) -> void:
	var base := kit_ccw(site["zone"][0])
	_g = _ground_under(base)
	_mode = M_STONE
	var wall := Color("#c6c2b8")
	var deck := Color("#4e535c")
	_prism(base, _g - 1.0, _g + 3.7, wall, Color("#555960"))
	_collide(base)
	var origin := Vector2(88.1, -2543.5)
	kit_front(origin, origin + Vector2(0.56956, 0.82195))
	var main := _lpoly([[-8.2, 10.2], [23.9, 10.2], [23.9, 38.2], [18.0, 44.1],
			[10.1, 44.4], [7.8, 46.5], [-6.9, 46.5], [-6.9, 42.7], [-9.6, 42.6],
			[-9.6, 20.6], [-8.2, 20.6]])
	_prism(main, _g + 3.7, _g + 4.8, wall, deck)
	_prism(_lpoly([[0.1, -18.1], [4.85, -18.1], [4.85, -11.3], [23.75, -11.5],
			[23.75, -0.2], [0.1, -0.2]]), _g + 3.7, _g + 4.5, wall, deck)
	_lbox(26.2, 14.1, 1.9, 13.8, _g + 3.7, _g + 4.05, Color("#66727b"))
	var centre := _w(12.7, 34.3)
	var shoulder := _largest(Geometry2D.intersect_polygons(main, _circle(centre, 13.9, 8)))
	_prism(shoulder, _g + 4.8, _g + 5.65, deck, deck.lightened(0.12))
	var drum := _circle(centre, 11.1, 8)
	var roof := _circle(centre, 11.65, 8)
	_prism(drum, _g + 4.8, _g + 8.0, wall, Color.TRANSPARENT)
	var crown := Vector3(centre.x, _g + 10.0, centre.y)
	var slate := Color("#a9b0b6")
	var putty := Color("#858279")
	var roof_uv := Vector2(-1.0, -1.0)
	for i in roof.size():
		var a := Vector3(roof[i].x, _g + 8.0, roof[i].y)
		var next := roof[(i + 1) % roof.size()]
		var b := Vector3(next.x, a.y, next.y)
		var normal := (crown - a).cross(b - a).normalized()
		_tri(a, b, crown, normal, slate if i % 2 == 0 else putty, roof_uv, roof_uv, roof_uv, -1.0)
	_zoo_ptaszarnia_facades(base, drum, wall)


## Two lower viewing wings project from the spine toward the zoo's planted enclosures.
func _build_zoo_malpy(site: Dictionary) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	_mode = M_STONE
	var wall := Color("#d7d3c9")
	var roof := Color("#545860")
	var glass_roof := Color("#8a9ba4")
	var origin := Vector2(162.1, -2634.5)
	kit_front(origin, origin + Vector2(0.79852, -0.60196))
	var spine := _lrect(Rect2(-19.75, -14.68, 19.75, 35.76))
	var north := _lrect(Rect2(-31.0, -15.55, 11.25, 15.62))
	var south := _lrect(Rect2(-30.9, 6.36, 11.15, 15.58))
	_prism(spine, _g - 1.0, _g + 8.1, wall, roof)
	_prism(north, _g - 1.0, _g + 7.1, wall, roof)
	_prism(south, _g - 1.0, _g + 7.1, wall, roof)
	_parapet(spine, _g + 8.1, 0.23, wall)
	_parapet(north, _g + 7.1, 0.19, wall)
	_parapet(south, _g + 7.1, 0.19, wall)
	_strip(_ring_out(spine, -0.38), spine, _g + 8.33, wall)
	_strip(_ring_out(north, -0.38), north, _g + 7.29, wall)
	_strip(_ring_out(south, -0.38), south, _g + 7.29, wall)
	var north_lobby := _lrect(Rect2(-15.3, -17.55, 7.0, 2.87))
	var south_lobby := _lrect(Rect2(-15.4, 21.08, 8.0, 3.17))
	_prism(north_lobby, _g - 0.65, _g + 3.0, wall.darkened(0.21), Color.TRANSPARENT)
	_prism(south_lobby, _g - 0.65, _g + 3.2, wall.darkened(0.21), Color.TRANSPARENT)
	_frustum(north_lobby, _g + 3.0, _lrect(Rect2(-15.2, -16.08, 6.8, 1.4)),
			_g + 3.6, glass_roof, glass_roof)
	_frustum(south_lobby, _g + 3.2, _lrect(Rect2(-15.3, 21.08, 7.8, 1.55)),
			_g + 3.8, glass_roof, glass_roof)
	_lbox(-21.0, -5.5, 1.1, 5.25, _g + 7.1, _g + 7.5, glass_roof)
	_lbox(-21.0, 11.7, 1.1, 4.9, _g + 7.1, _g + 7.5, glass_roof)
	var rooflight := Color("#b9bec0")
	for local: Vector2 in [Vector2(-9.0, -8.0), Vector2(-10.4, 2.0), Vector2(-9.6, 13.0)]:
		_frustum(_circle(_wl(local), 1.28, 8), _g + 8.1,
				_circle(_wl(local), 0.63, 8), _g + 8.62, rooflight, rooflight)
	for v: float in [-9.9, -6.55, 12.35, 15.7]:
		var centre := _w(-26.0, v)
		_frustum(_circle(centre, 1.15, 8), _g + 7.1,
				_circle(centre, 0.57, 8), _g + 7.52, rooflight, rooflight)
	_collide(zone)
	_zoo_malpy_facades(spine, north, south, north_lobby, south_lobby, wall)


## The historic aquarium has a long clipped hip and a low cap at each end.
func _build_zoo_akwarium(site: Dictionary) -> void:
	var base := kit_ccw(site["zone"][0])
	_g = _ground_under(base)
	_mode = M_STONE
	var wall := Color("#d9d3c5")
	var metal := Color("#a0aaba")
	_prism(base, _g - 1.0, _g + 3.8, wall, Color("#575a5e"))
	_collide(base)
	var origin := Vector2(200.9, -2394.1)
	kit_front(origin, origin + Vector2(0.58379, 0.81191))
	var eave := _lrect(Rect2(-36.6, 0.18, 32.4, 10.04))
	_prism(eave, _g + 3.8, _g + 4.2, wall, Color.TRANSPARENT)
	var crown := _lrect(Rect2(-33.7, 1.95, 26.6, 6.55))
	_frustum(eave, _g + 4.2, crown, _g + 6.4, metal, Color("#c6cbd0"))
	for u: float in [-31.6, -7.75]:
		var bay := _lrect(Rect2(u - 2.05, 9.95, 4.1, 2.75))
		_prism(bay, _g + 3.8, _g + 4.18, wall, Color.TRANSPARENT)
		_hip(u, 11.32, 2.05, 1.38, _g + 4.18, 1.52, metal)
	_zoo_akwarium_facades(base, wall)


## The garden floor stays full width. The second storey leaves a terrace on two sides.
func _build_zoo_zabinscy(site: Dictionary) -> void:
	var base := kit_ccw(site["zone"][0])
	_g = _ground_under(base)
	_mode = M_STONE
	var wall := Color("#e2dfd3")
	_prism(base, _g - 0.8, _g + 3.5, wall, Color("#a3a297"))
	_collide(base)
	var origin := Vector2(0.3, -2387.0)
	kit_front(origin, origin + Vector2(0.54325, 0.83957))
	var upper := _lpoly([[0.0, 0.0], [12.3, 0.0], [12.3, 10.95],
			[4.35, 10.95], [4.35, 13.53], [-0.03, 13.53]])
	_prism(upper, _g + 3.5, _g + 6.8, wall, Color("#595c62"))
	_lbox(5.2, 6.4, 0.63, 0.44, _g + 6.8, _g + 7.7, wall.lightened(0.07))
	_zoo_zabinscy_facades(base, upper, wall)


## Small square rooflights follow the staggered rings on the flat enclosure roof.
func _zoo_sloniarnia_rooflights(base: PackedVector2Array) -> void:
	var centre := Vector2(-20.0, -2641.2)
	for row in 3:
		var radius := 18.75 + row * 3.25
		for bay in 12:
			var bearing := deg_to_rad(-146.0 + bay * 13.75 + (row % 2) * 5.5)
			var at := centre + Vector2.from_angle(bearing) * radius
			var tile := Transform2D(deg_to_rad(-35.0), at) * _square(Vector2.ZERO, 0.62)
			if not Array(tile).all(func(point: Vector2) -> bool:
				return Geometry2D.is_point_in_polygon(point, base)):
				continue
			_prism(tile, _g + 4.9, _g + 5.13, Color("#747e80"), Color("#c1c7c7"))


## The visitor front carries the broad green sash above the sheltered lobby.
func _zoo_sloniarnia_facades(base: PackedVector2Array, drum: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#2e5448")
	var accent := Color("#ab8a5e")
	var glass := Color("#466762")
	var width := kit_front_out(base[20], base[0], _out(base, base[20], base[0]))
	kit_night("public_dark", 6.0)
	var u: float = kit_rhythm(1.0, width - 1.0, [-1.0, 2.5, -0.8])[0]
	# The mapped frontage and upper visitor block share this line within the eave depth.
	kit_curtain(u - 4.3, u + 4.3, _g + 3.15, _g + 4.75, 1.25, 2.1, glass, accent, frame)
	kit_gateway(u, _g + 0.06, 2.16, 1.8, frame, false)
	kit_lobby(u - 1.61, u + 1.61, 2.06, Color("#938266"))
	kit_face(0.12)
	kit_lesenes(u - 1.58, u + 1.58, _g + 0.14, _g + 2.05, 3, frame, 0.09)
	kit_face(0.0)
	kit_canopy(u, _g + 3.03, 4.18, 0.72, accent, wall)
	for i: int in [1, 2, 3, 4, 5]:
		var a := drum[i]
		var b := drum[(i + 1) % drum.size()]
		width = kit_front_out(a, b, _out(drum, a, b))
		kit_night("public_dark", 7.1)
		var bays := kit_rhythm(0.55, width - 0.55, [1.4, 1.4, 0.75, -0.6])
		for k in bays.size():
			var half := 1.47 if k < 2 else 0.89
			if i in [2, 3] and k < 2:
				kit_tenement_window(bays[k], _g + 5.05, 0.79, 1.08,
						frame, frame.lightened(0.12), Head.GABLE, glass, Bars.MULLION)
			else:
				kit_tenement_window(bays[k], _g + 5.16, 1.10, half,
						frame, accent, Head.NONE, glass, Bars.MULLION)
		kit_shade(0.1, width - 0.1, _g + 7.04, 0.16, wall)
	for i: int in [5, 7, 11, 12]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark", 4.9)
		for door in kit_rhythm(0.6, width - 0.6, [-2, 1.4, -1.3, 1.4, -2]):
			kit_gateway(door, _g + 0.07, 2.44, 0.87, accent, false)
		kit_shade(0.22, width - 0.22, _g + 4.78, 0.12, wall)


## Tall rust-brown mullions pick out the facets above the court and service wings.
func _zoo_ptaszarnia_facades(base: PackedVector2Array, drum: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#754436")
	var accent := Color("#746859")
	var glass := Color("#4d6968")
	for i in drum.size():
		var a := drum[i]
		var b := drum[(i + 1) % drum.size()]
		var width := kit_front_out(a, b, _out(drum, a, b))
		kit_night("public_dark", 8.0)
		var bays := kit_rhythm(0.35, width - 0.35, [0.8, 1.2, 0.8])
		for j in bays.size():
			var half := 1.43 if j == 1 else 0.97
			kit_curtain(bays[j] - half, bays[j] + half, _g + 5.67, _g + 7.76,
					0.85, 2.35, glass, accent, frame)
		kit_shade(0.11, width - 0.11, _g + 7.97, 0.14, wall)

	# The two flight-hall faces seen from the visitor paths are glazed below the drum.
	for i: int in [34, 35]:
		var a := base[i]
		var b := base[i + 1]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark", 8.0)
		var bays := kit_rhythm(0.44, width - 0.44, [0.8, 1.2, 0.8])
		for j in bays.size():
			var half := 1.19 if j == 1 else 0.82
			kit_curtain(bays[j] - half, bays[j] + half, _g + 0.63, _g + 3.43,
					1.16, 3.0, glass, accent, frame)

	for face: Array in [[42, [0.7, 1, 1, -1.4, 0.8, 0.8]], [46, [1, 1, -1, 1, 1]],
			[5, [1, 1, -1.3, 1, 1]], [53, [1, -0.8, 1.3]]]:
		var i: int = face[0]
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark", 3.7)
		kit_casements(kit_rhythm(0.45, width - 0.45, face[1]), [_g + 1.35],
				1.16, 0.56, frame, glass, Bars.MULLION, false)
		kit_shade(0.15, width - 0.15, _g + 3.57, 0.14, wall)

	var width := kit_front_out(base[54], base[0], _out(base, base[54], base[0]))
	kit_night("public_dark", 3.7)
	var bays := kit_rhythm(1.0, width - 1.0, [1.4, 1.4, -0.65, 1.8, -0.65, 1.4, 1.4])
	for i in [0, 1, 3, 4]:
		kit_curtain(bays[i] - 1.08, bays[i] + 1.08, _g + 0.43, _g + 3.2,
				0.9, 3.1, glass, accent, frame)
	var door: float = bays[2]
	kit_gateway(door, _g + 0.08, 2.34, 1.38, accent, false)
	kit_lobby(door - 1.05, door + 1.05, 2.18, Color("#9c8b70"))
	kit_face(0.14)
	kit_lesenes(door - 1.02, door + 1.02, _g + 0.12, _g + 2.15, 2, frame, 0.1)
	kit_face(0.0)
	kit_canopy(door, _g + 3.25, 1.83, 0.68, frame, wall)


## The wing windows face the moats. Small slots are confined to the exposed short returns.
func _zoo_malpy_facades(spine: PackedVector2Array, north: PackedVector2Array, south: PackedVector2Array,
		north_lobby: PackedVector2Array, south_lobby: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#4d5155")
	var accent := Color("#934e45")
	var glass := Color("#3e5158")
	for wing: PackedVector2Array in [north, south]:
		var width := kit_front_out(wing[3], wing[0], _out(wing, wing[3], wing[0]))
		kit_night("public_dark", 7.1)
		var view_bays := kit_rhythm(0.55, width - 0.55, [0.8, 2.5, 1.2, -0.75])
		kit_curtain(view_bays[1] - 2.58, view_bays[1] + 2.58, _g + 1.66,
				_g + 5.62, 1.07, 4.1, glass, accent.darkened(0.42), frame)
		for j: int in [0, 2]:
			kit_casement(view_bays[j], _g + 2.48, 1.72, 0.56, frame, glass, Bars.MULLION, false)
		kit_shade(0.25, width - 0.25, _g + 6.94, 0.18, wall)

	for face: Array in [[north, 0, [0.7, 0.7, 0.7, 0.7, -1.5]], [south, 2, [-1.5, 0.7, 0.7, 0.7, 0.7]],
			[spine, 0, [1, -2.8, 1, 1]], [spine, 2, [1, 1, -2.8, 1]]]:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 8.1)
		var rows := [_g + 5.16] if ring != spine else [_g + 1.55, _g + 4.65]
		kit_casements(kit_rhythm(0.4, width - 0.4, face[2]), rows,
				0.72, 0.37, frame, glass, Bars.NONE, false)

	var width := kit_front_out(spine[1], spine[2], _out(spine, spine[1], spine[2]))
	kit_night("public_dark", 8.1)
	var street := kit_rhythm(0.9, width - 0.9, [-1.4, 1, 1, 1, -0.8, 1, 1, 1, -1.4])
	for i: int in [0, 3]:
		kit_ribbon(street[i] - 1.45, street[i + 2] + 1.45, _g + 3.26,
				1.16, 1.48, accent, glass)
	kit_shade(0.3, width - 0.3, _g + 7.92, 0.18, wall)

	for entry: Array in [[north_lobby, 0], [south_lobby, 2]]:
		var ring: PackedVector2Array = entry[0]
		var i: int = entry[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 3.8)
		if i == 2:
			kit_lobby(0.42, width - 0.42, 2.73, Color("#9b886a"))
			kit_face(0.12)
			kit_lesenes(0.42, width - 0.42, _g + 0.13, _g + 2.72, 5, frame, 0.09)
		else:
			kit_curtain(0.42, width - 0.42, _g + 0.11, _g + 2.82, 1.12, 3.1, glass, accent, frame)


## The aquarium has two broad garden bays and four tall sashes between them.
func _zoo_akwarium_facades(base: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#f6f0df")
	var accent := Color("#82877c")
	var glass := Color("#536b66")
	var width := kit_front_out(base[8], base[9], _out(base, base[8], base[9]))
	kit_night("public_dark", 4.2)
	var bays := kit_rhythm(1.0, width - 1.0, [1, 1, 1, 1])
	kit_casements(bays, [_g + 0.78], 2.13, 0.85, frame, glass, Bars.CROSS, true)
	kit_shade(0.19, width - 0.19, _g + 3.63, 0.14, wall)
	for i: int in [5, 11]:
		var a := base[i]
		var b := base[i + 1]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark", 4.18)
		kit_curtain(0.32, width - 0.32, _g + 0.28, _g + 3.5, 1.0, 3.5, glass, accent, frame)
		kit_shade(0.16, width - 0.16, _g + 3.67, 0.12, wall)
	width = kit_front_out(base[6], base[7], _out(base, base[6], base[7]))
	kit_night("public_dark", 3.8)
	kit_gateway(width * 0.5, _g + 0.08, 2.62, 0.62, accent, false)
	kit_lobby(width * 0.5 - 0.51, width * 0.5 + 0.51, 2.35, Color("#94836a"))
	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_night("public_dark", 3.8)
	kit_casements(kit_rhythm(0.8, width - 0.8, [0.75, 1, 0.75]), [_g + 0.81],
			1.56, 0.52, frame, glass, Bars.MULLION)
	width = kit_front_out(base[21], base[0], _out(base, base[21], base[0]))
	kit_night("public_dark", 4.2)
	kit_casements(kit_rhythm(2.5, width - 2.5, [-2, 1, -1, 1, 1, -2, 1, -2]),
			[_g + 1.24], 1.1, 0.52, frame, glass, Bars.NONE, false)


## The villa's broad garden sashes contrast with the narrower return windows.
func _zoo_zabinscy_facades(base: PackedVector2Array, upper: PackedVector2Array, wall: Color) -> void:
	var frame := Color("#9da99f")
	var accent := Color("#81746a")
	var glass := Color("#53615e")
	var width := kit_front_out(base[2], base[4], _out(base, base[2], base[4]))
	kit_night("public_dark", 3.5)
	# The mapped garden wall has a shallow kink. Keep the continuous sash line proud of it.
	kit_face(0.045)
	var garden := kit_rhythm(0.31, width - 0.31, [0.7, 1.1, 1.6, 1.6, 1.6])
	kit_casement(garden[0], _g + 0.81, 1.65, 0.37, frame, glass, Bars.MULLION)
	for i: int in [2, 3, 4]:
		kit_casement(garden[i], _g + 0.86, 1.65, 1.02, frame, glass, Bars.GRID)
	var door: float = garden[1]
	kit_gateway(door, _g + 0.07, 2.6, 0.73, accent.darkened(0.23), false)
	kit_lobby(door - 0.49, door + 0.49, 2.28, Color("#94806a"))
	kit_shade(0.13, width - 0.13, _g + 3.48, 0.15, wall)
	kit_face(0.08)
	kit_shade(0.12, door - 1.05, _g + 0.57, 0.17, accent)
	kit_shade(door + 1.05, width - 0.12, _g + 0.57, 0.17, accent)
	kit_face(0.0)

	for face: Array in [[base, 1, [1.0, 0.9, 0.8, -1.3], 0.96, 1.6, 0.55],
			[base, 4, [-1.8, 1, 1, -0.8], 1.14, 1.48, 0.52],
			[base, 0, [1, -1.8, 1, 1], 1.00, 1.42, 0.51],
			[upper, 4, [0.8, -1.2], 4.43, 1.62, 0.40],
			[upper, 2, [-0.65, 1.1, 0.9, -0.8], 4.49, 1.6, 0.54],
			[upper, 0, [1, -1.6, 1], 4.42, 1.53, 0.53],
			[upper, 1, [1, 1, -1.5], 4.42, 1.57, 0.55],
			[upper, 5, [-1.2, 1, 1], 4.54, 1.43, 0.51]]:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", 6.8)
		kit_casements(kit_rhythm(0.43, width - 0.43, face[2]), [_g + float(face[3])],
				face[4], face[5], frame, glass, Bars.MULLION, false)
# --- Row 221: Praga offices, housing and courtyard buildings -----------------------------

const GIS_WALL := Color("#9c9185")
const GIS_BASE := Color("#575651")
const GIS_ROOF := Color("#aaa49a")
const POCZTA_PRAGA_WALL := Color("#c5c2b8")
const POCZTA_PRAGA_BASE := Color("#80605b")
const POCZTA_PRAGA_ROOF := Color("#756360")
const BRECHTA_WALL := Color("#b8a68f")
const BRECHTA_ATTIC := Color("#d1c9b6")
const BRECHTA_ROOF := Color("#555b62")
const ARTE_PRAGA_WALL := Color("#d4d0c7")
const ARTE_PRAGA_BASE := Color("#626065")
const ARTE_PRAGA_ROOF := Color("#b5ada1")
const BURKE_WALL := Color("#584941")
const BURKE_ROOF := Color("#65636a")
const MEDYCZNA_WALL := Color("#d0cdc0")
const MEDYCZNA_BASE := Color("#505359")
const MEDYCZNA_ROOF := Color("#656a74")

const GIS_ACCENT := Color("#a45036")
const GIS_FRAME := Color("#363638")
const GIS_GLASS := Color("#777d81")
const POCZTA_PRAGA_FRAME := Color("#373c44")
const POCZTA_PRAGA_GLASS := Color("#637384")
const BRECHTA_ACCENT := Color("#72807a")
const BRECHTA_FRAME := Color("#474d49")
const BRECHTA_GLASS := Color("#7c8b91")
const ARTE_PRAGA_ACCENT := Color("#89566b")
const ARTE_PRAGA_FRAME := Color("#38373d")
const ARTE_PRAGA_GLASS := Color("#737e85")
const BURKE_ACCENT := Color("#8d6753")
const BURKE_FRAME := Color("#c6bdae")
const MEDYCZNA_FRAME := Color("#697480")
const MEDYCZNA_GLASS := Color("#657681")


func _find_praga_row221() -> void:
	var gis := _landmark("Główny Inspektorat Sanitarny")
	if gis.size() >= 3:
		# The OSM vertex mean and the bounds centre both sit in the U's open court.
		_add_site("gis", [gis, _square(Vector2(783.8, -2115.6), 0.45),
			_square(Vector2(780.3, -2114.9), 0.45)])
	_add_site("poczta_praga", [_landmark("Poczta Polska")])
	_add_site("urzad_marszalkowski", [_landmark("Urząd Marszałkowski Województwa Mazowieckiego")])
	_add_site("arte_praga", [_landmark("Arte Praga")])
	_add_site("burke", [_landmark("Oficyna Burkego")])
	_add_site("medyczna", [_landmark("Policealna Warszawska Szkoła Medyczna")])


func _build_gis(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof := _g + 24.1
	_prism(ring, _g - 0.9, _g + 3.4, GIS_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 3.4, roof, GIS_WALL, GIS_ROOF)
	_parapet(ring, roof, 0.42, GIS_WALL.lightened(0.19))
	kit_front(Vector2(750.0, -2107.4), Vector2(798.5, -2139.7))
	var plant := Color("#c6cac9")
	_lbox(10.3, 17.5, 4.45, 1.45, roof, roof + 1.4, plant, M_STONE, plant)
	_lbox(51.0, 16.3, 3.55, 1.32, roof, roof + 1.25, plant, M_STONE, plant)
	_lbox(30.9, 16.9, 2.05, 1.2, roof, roof + 1.6, plant.darkened(0.10))
	for at: Vector2 in [Vector2(5.6, 5.9), Vector2(10.5, 8.8), Vector2(14.6, 15.4),
			Vector2(22.0, 17.6), Vector2(37.6, 18.25), Vector2(43.6, 17.35),
			Vector2(51.7, 6.7), Vector2(54.3, 9.6)]:
		_lbox(at.x, at.y, 0.76, 0.55, roof, roof + 0.68, plant.darkened(0.20))
	_gis_facades(site["zone"][0])
	_collide(ring)


func _build_poczta_praga(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(Vector2(724.1, -2248.7), Vector2(751.9, -2208.0))
	var hall := _g + 8.6
	var street := kit_ccw(_lpoly([[0.0, 0.0], [63.18, 0.05], [63.16, 9.3],
		[8.9, 9.3], [8.9, 22.13], [-0.22, 22.13]]))
	_prism(ring, _g - 0.75, _g + 2.9, POCZTA_PRAGA_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 2.9, hall, POCZTA_PRAGA_WALL, POCZTA_PRAGA_ROOF)
	_prism(street, hall, _g + 11.3, POCZTA_PRAGA_WALL, POCZTA_PRAGA_ROOF.darkened(0.13))
	_lbox(29.0, 10.05, 12.2, 0.75, hall, hall + 1.2, Color("#c3ba9d"))
	for at: Vector2 in [Vector2(11.7, 13.0), Vector2(16.0, 13.6), Vector2(21.0, 14.4),
			Vector2(26.0, 14.6), Vector2(31.2, 14.7), Vector2(36.2, 14.8),
			Vector2(41.3, 15.0), Vector2(46.5, 15.0), Vector2(52.0, 15.0),
			Vector2(57.4, 14.7), Vector2(44.0, 22.4), Vector2(49.1, 22.4),
			Vector2(54.2, 22.4), Vector2(59.3, 22.0)]:
		var centre := _w(at.x, at.y)
		_frustum(_circle(centre, 1.29, 8), hall, _circle(centre, 0.90, 8),
			hall + 0.78, Color("#9e9b93"), Color("#d0ccc3"))
	for at: Vector2 in [Vector2(14.8, 19.4), Vector2(23.5, 21.2), Vector2(30.6, 21.0)]:
		_lbox(at.x, at.y, 2.1, 1.15, hall, hall + 0.64, POCZTA_PRAGA_BASE)
	_poczta_praga_facades(site["zone"][0])
	_collide(ring)


func _build_urzad_marszalkowski(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof := _g + 23.9
	var attic := _ring_out(ring, -0.42)
	# Borowskiego's wash follows the street face on both levels. The court stays in shade.
	kit_flood(FLOOD_CREAM)
	var run := 0.0
	var attic_run := 0.0
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_flood = i == 4
		_wall(ring[i], ring[j], _g - 0.9, _g + 20.45,
			_out(ring, ring[i], ring[j]), BRECHTA_WALL, run)
		_wall(attic[i], attic[j], _g + 20.45, roof,
			_out(attic, attic[i], attic[j]), BRECHTA_ATTIC, attic_run)
		run += ring[i].distance_to(ring[j])
		attic_run += attic[i].distance_to(attic[j])
	_flood = false
	_cap(kit_ccw(ring), _g + 20.45, BRECHTA_ATTIC)
	_cap(kit_ccw(attic), roof, BRECHTA_ROOF)
	_parapet(attic, roof, 0.22, BRECHTA_ATTIC)
	kit_front(Vector2(329.5, -2729.3), Vector2(370.6, -2758.5))
	_lbox(18.3, -7.0, 1.9, 1.6, roof, roof + 1.7, Color("#b0b3ad"))
	for at: Vector2 in [Vector2(10.5, -8.3), Vector2(27.5, -8.7), Vector2(33.4, -9.5),
			Vector2(40.2, -8.9), Vector2(46.7, -9.6)]:
		_lbox(at.x, at.y, 0.54, 2.05, roof, roof + 0.63,
			BRECHTA_ROOF.lightened(0.21))
	_lbox(37.3, -4.1, 2.5, 1.1, roof, roof + 0.46, BRECHTA_ROOF.lightened(0.13))
	_brechta_facades(ring, attic)
	_collide(kit_ccw(ring))


func _build_arte_praga(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof := _g + 25.7
	_prism(_ring_out(ring, -0.30), _g - 0.85, _g + 3.2, ARTE_PRAGA_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 3.2, roof, ARTE_PRAGA_WALL, ARTE_PRAGA_ROOF)
	_soffit(ring, _g + 3.2, ARTE_PRAGA_WALL.darkened(0.17))
	_parapet(ring, roof, 0.42, ARTE_PRAGA_WALL)
	kit_front(Vector2(1429.7, -2148.7), Vector2(1450.9, -2163.1))
	_lbox(12.9, 9.75, 1.5, 1.5, roof, roof + 1.5, Color("#77777a"), M_STONE,
		ARTE_PRAGA_ROOF.darkened(0.06))
	for at: Vector2 in [Vector2(4.1, 3.45), Vector2(5.0, 6.9), Vector2(6.4, 10.3),
			Vector2(8.35, 5.3), Vector2(9.5, 12.4), Vector2(12.1, 4.0),
			Vector2(15.8, 5.2), Vector2(18.0, 8.3), Vector2(19.7, 12.45),
			Vector2(21.1, 4.9), Vector2(22.6, 8.7)]:
		_lbox(at.x, at.y, 0.44, 0.37, roof, roof + 0.64, Color("#777375"))
	_arte_praga_facades(site["zone"][0])
	_collide(ring)


func _build_burke(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_front(Vector2(2122.5, -2526.5), Vector2(2133.9, -2504.0))
	# The party wall is a city building along v = -5.8. The timber wing's roof rises to it.
	var shell := _lrect(Rect2(0.0, -5.8, 25.23, 5.8))
	var low := _g + 5.7
	var high := _g + 7.5
	_prism(shell, _g - 0.65, _g + 0.42, BURKE_ACCENT, Color.TRANSPARENT)
	_prism(shell, _g + 0.42, low, BURKE_WALL, Color.TRANSPARENT)
	var near_edge := _w(0.0, -5.8)
	var far_edge := _w(25.23, -5.8)
	var far_eave := _w(25.23, 0.0)
	_wall(near_edge, far_edge, low, high, -_b, BURKE_WALL)
	var a := Vector3(near_edge.x, high, near_edge.y)
	var b := Vector3(far_edge.x, high, far_edge.y)
	var c := Vector3(far_eave.x, low, far_eave.y)
	var d := Vector3(_o.x, low, _o.y)
	var n := Vector3(_a.x, 0.0, _a.y)
	_quad(a, b, c, d, (c - a).cross(b - a).normalized(), BURKE_ROOF)
	_tri(a, d, Vector3(a.x, low, a.z), -n, BURKE_WALL,
		Vector2.ZERO, Vector2.RIGHT, Vector2.UP, 7.5)
	_tri(b, c, Vector3(b.x, low, b.z), n, BURKE_WALL,
		Vector2.ZERO, Vector2.RIGHT, Vector2.UP, 7.5)
	_lbox(19.8, -2.1, 0.24, 0.29, _g + 6.21, _g + 6.97, Color("#9d948b"))
	_burke_facades()
	_collide(shell)


func _build_medyczna(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof := _g + 8.25
	_prism(_ring_out(ring, -0.27), _g - 0.85, _g + 1.25, MEDYCZNA_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 1.25, roof, MEDYCZNA_WALL, MEDYCZNA_ROOF)
	_soffit(ring, _g + 1.25, MEDYCZNA_WALL.darkened(0.14))
	_parapet(ring, roof, 0.34, MEDYCZNA_WALL)
	kit_front(Vector2(1640.4, -2246.4), Vector2(1661.8, -2256.5))
	for at: Vector2 in [Vector2(3.0, 10.1), Vector2(4.05, 13.1), Vector2(8.3, 11.0),
			Vector2(9.3, 12.6), Vector2(10.4, 14.1), Vector2(18.9, 10.6),
			Vector2(19.1, 12.9)]:
		_lbox(at.x, at.y, 0.78, 0.47, roof, roof + 0.85, Color("#9a9a98"))
	for at: Vector2 in [Vector2(2.0, 2.5), Vector2(5.2, 4.3), Vector2(11.9, 2.1),
			Vector2(12.9, 13.3), Vector2(13.1, 18.0), Vector2(17.8, 5.15),
			Vector2(20.7, 16.1), Vector2(22.0, 7.3)]:
		_lbox(at.x, at.y, 0.35, 0.40, roof, roof + 0.53, Color("#74747b"))
	_medyczna_facades(site["zone"][0])
	_collide(ring)


## Terracotta spandrels at the two exposed ends and recessed office panes around the court.
func _gis_facades(outline: PackedVector2Array) -> void:
	var rows := [_g + 4.4, _g + 7.68, _g + 10.98, _g + 14.28, _g + 17.58, _g + 20.88]
	var width := kit_front(outline[11], outline[8])
	kit_night("office_rows", 24.1)
	var bays := kit_rhythm(0.46, width - 0.48, [-1.4, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.57, 0.49, GIS_FRAME, GIS_GLASS, Bars.NONE, true)
	for y: float in rows:
		kit_casement(1.82, y + 0.36, 0.69, 0.33, GIS_FRAME, GIS_GLASS, Bars.NONE, false)
	for y: float in [4.08, 10.45, 17.02]:
		kit_lesenes(3.5, width - 0.12, _g + y - 0.82, _g + y, 1, GIS_ACCENT, width - 3.62)
	kit_shade(0.1, width - 0.12, _g + 23.72, 0.28, GIS_WALL)
	kit_ribbon(4.0, width - 0.55, _g + 0.72, 1.72, 1.62, GIS_FRAME, GIS_GLASS)

	# Targowa is broken by two shallow cladding joints in the mapped front.
	for i: int in [4, 2, 0]:
		var a := outline[i]
		var b := outline[i + 1]
		width = kit_front_out(a, b, _out(outline, a, b))
		kit_night("office_rows", 24.1)
		var rhythm: Array = [1, 1, 1, 1] if i == 2 else ([1, 1] if i == 4 else [1.45])
		bays = kit_rhythm(0.32, width - 0.32, rhythm)
		kit_casements(bays, rows, 1.54, 0.55, GIS_FRAME, GIS_GLASS, Bars.NONE, true)
		for y: float in [4.10, 7.22, 10.52]:
			kit_lesenes(0.18, width - 0.14, _g + y - 0.65, _g + y, 1, GIS_ACCENT, width - 0.32)
		kit_shade(0.14, width - 0.14, _g + 23.68, 0.27, GIS_WALL)
		if i == 2:
			var door := width * 0.5
			kit_lobby(door - 1.52, door + 1.52, 2.69, Color("#d4bb96"), true)
			kit_canopy(door, _g + 2.95, 1.87, 0.83, GIS_FRAME, GIS_BASE)
			kit_letters("INSPEKCJA SANITARNA", door, _g + 3.0, 0.36, GIS_WALL)
			kit_face(0.14)
			kit_lesenes(door, door, _g + 0.1, _g + 2.69, 1, GIS_FRAME, 0.14)

	for i: int in [11, 12, 13, 14, 15]:
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		width = kit_front_out(a, b, _out(outline, a, b))
		kit_night("office_rows", 24.1)
		if i in [11, 15]:
			for y: float in [4.08, 10.45, 17.02]:
				kit_lesenes(0.2, width - 0.2, _g + y - 0.8, _g + y, 1, GIS_ACCENT, width - 0.4)
		else:
			kit_panes(_spread(0.92, width - 0.92, 12 if i == 13 else 5), rows,
				1.0, 1.53, GIS_GLASS.darkened(0.16))


## Large postal grilles above a narrow ribbon, and plainer opening groups in the service yard.
func _poczta_praga_facades(outline: PackedVector2Array) -> void:
	var width := kit_front(outline[2], outline[12])
	# The long frame bridges the shallow joints in the mapped street wall.
	kit_face(0.08)
	kit_night("retail_podium", 11.3)
	var grilles := kit_rhythm(0.9, width - 1.2, [1.25, -1.25, 2.2, -2.8, 2.2, -2.6, 2.2])
	var strip := (width - 2.1) / 14.5
	for i in grilles.size():
		var u: float = grilles[i]
		var half := strip * (0.53 if i == 0 else 0.98)
		kit_curtain(u - half, u + half, _g + 7.3, _g + 10.7,
			half * 0.41, 3.3, POCZTA_PRAGA_GLASS, POCZTA_PRAGA_FRAME, POCZTA_PRAGA_FRAME)
	# Service windows thin out late. A short street display beside the entry stays lit.
	kit_night("industrial", 11.3)
	kit_ribbon(1.15, width - 1.18, _g + 4.45, 1.34, 2.26,
		POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
	kit_lesenes(0.88, width - 0.68, _g + 2.74, _g + 4.22, 1,
		POCZTA_PRAGA_BASE, width - 1.56)
	var door := grilles[1]
	kit_ribbon(2.7, door - 2.55, _g + 0.59, 1.78, 2.85, POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
	kit_ribbon(door + 9.36, width - 1.32, _g + 0.59, 1.78, 2.85, POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
	kit_night("retail_podium", 11.3)  # Profile: retail_podium at the public display.
	kit_ribbon(door + 2.55, door + 9.1, _g + 0.59, 1.78, 2.85, POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
	kit_lobby(door - 2.2, door + 2.2, 2.53, Color("#d1b590"), true)
	kit_shade(0.85, width - 0.65, _g + 10.98, 0.21, POCZTA_PRAGA_WALL)
	kit_face(0.13)
	kit_letters("POCZTA PRASKA", door, _g + 3.08, 0.64, Color("#f0d9b4"), M_LAMP)
	kit_face(0.21)
	kit_lesenes(door - 0.76, door + 0.76, _g + 0.1, _g + 2.53, 2, POCZTA_PRAGA_FRAME, 0.13)

	width = kit_front(outline[12], outline[11])
	kit_night("industrial", 11.3)
	grilles = kit_rhythm(0.72, width - 0.68, [-1.6, 2, 2, -1.25])
	for u: float in grilles:
		kit_ribbon(u - 2.15, u + 2.15, _g + 3.28, 3.15, 0.96,
			POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
		kit_ribbon(u - 2.15, u + 2.15, _g + 7.62, 1.52, 0.96,
			POCZTA_PRAGA_FRAME, POCZTA_PRAGA_GLASS)
	kit_shade(0.35, width - 0.4, _g + 3.02, 0.31, POCZTA_PRAGA_WALL)

	for i: int in [5, 6, 8, 10]:
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		width = kit_front_out(a, b, _out(outline, a, b))
		kit_night("industrial", 8.6)
		kit_panes(_spread(0.83, width - 0.83, maxi(2, roundi(width / 1.72))),
			[_g + 3.84, _g + 6.17], 0.86, 1.47, POCZTA_PRAGA_GLASS)


## Five banks of three sandstone bays on Borowskiego, with the shorter row in the attic.
func _brechta_facades(outline: PackedVector2Array, attic: PackedVector2Array) -> void:
	var rows := [_g + 5.38, _g + 8.98, _g + 12.58, _g + 16.2]
	var rhythm := [1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1]
	var width := kit_front_out(outline[4], outline[5], _out(outline, outline[4], outline[5]))
	kit_night("public_dark", 20.45)
	var bays := kit_rhythm(1.12, width - 1.12, rhythm)
	var door := bays[7]
	kit_casements(bays, rows, 1.63, 0.69, BRECHTA_FRAME, BRECHTA_GLASS, Bars.MULLION, true)
	for i in bays.size():
		var u: float = bays[i]
		if absi(i - 7) > 1:
			kit_lesenes(u, u, _g + 0.44, _g + 4.65, 1, BRECHTA_ACCENT, 1.65)
			kit_casement(u, _g + 0.73, 3.43, 0.59, BRECHTA_FRAME, BRECHTA_GLASS, Bars.TEE, false)
		if i in [2, 5, 8, 11]:
			var pier := (u + bays[i + 1]) * 0.5
			kit_lesenes(pier, pier, _g + 0.32, _g + 19.8, 1, BRECHTA_WALL.darkened(0.12), 0.39)
	kit_lobby(door - 1.82, door + 1.82, 2.84, Color("#d6c4a8"), true)
	kit_canopy(door, _g + 3.2, 2.36, 1.12, BRECHTA_FRAME, BRECHTA_WALL)
	kit_letters("URZĄD MAZOWIECKI", door, _g + 3.58, 0.33, BRECHTA_FRAME)
	kit_shade(0.21, width - 0.21, _g + 20.23, 0.36, BRECHTA_WALL)
	kit_face(0.14)
	kit_lesenes(door, door, _g + 0.1, _g + 2.84, 1, BRECHTA_FRAME, 0.14)
	width = kit_front_out(attic[4], attic[5], _out(attic, attic[4], attic[5]))
	kit_night("public_dark", 23.9)
	bays = kit_rhythm(1.07, width - 1.07, rhythm)
	kit_casements(bays, [_g + 21.2], 1.24, 0.54, BRECHTA_FRAME, BRECHTA_GLASS, Bars.MULLION, false)
	for i: int in [1, 7]:
		var a := outline[i]
		var b := outline[i + 1]
		width = kit_front_out(a, b, _out(outline, a, b))
		kit_night("public_dark", 20.45)
		bays = kit_rhythm(0.71, width - 0.71, [1, 1, 1])
		kit_casements(bays, rows, 1.62, 0.66, BRECHTA_FRAME, BRECHTA_GLASS, Bars.MULLION, true)
		kit_casements(bays, [_g + 0.8], 3.26, 0.63, BRECHTA_FRAME, BRECHTA_GLASS, Bars.TEE, false)
		width = kit_front_out(attic[i], attic[i + 1], _out(attic, attic[i], attic[i + 1]))
		kit_night("public_dark", 23.9)
		bays = kit_rhythm(0.56, width - 0.56, [1, 1, 1])
		kit_casements(bays, [_g + 21.2], 1.23, 0.54, BRECHTA_FRAME, BRECHTA_GLASS, Bars.MULLION, false)
	for i: int in [0, 9]:
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		width = kit_front_out(a, b, _out(outline, a, b))
		kit_night("public_dark", 20.45)
		kit_panes(_spread(0.9, width - 0.9, 12 if i == 0 else 3),
			rows + [_g + 1.0], 1.27, 1.54, BRECHTA_GLASS)
		width = kit_front_out(attic[i], attic[(i + 1) % attic.size()], _out(attic, attic[i], attic[(i + 1) % attic.size()]))
		kit_night("public_dark", 23.9)
		kit_panes(_spread(0.8, width - 0.8, 12 if i == 0 else 3), [_g + 21.22], 1.05, 1.16, BRECHTA_GLASS)


## The jogs in the outline separate balcony stacks, plum panels and the Markowska stair.
func _arte_praga_facades(outline: PackedVector2Array) -> void:
	var fronts := [
		# Edge, bay widths in front order, balcony bays, plum bays, loggia bays.
		[6, [0.85, 1.0, 0.85], [0], [], []],
		[2, [-1.0], [], [], []],  # Markowska stair and door below it.
		[0, [1.5], [0], [], []],
		[19, [1, 1.5, 1.5], [1, 2], [], []],
		[15, [0.9, 0.9, 1.5], [2], [], []],
		[14, [0.7, 1, 1, 1.4], [3], [], []],
		[13, [0.7, 1.4, 1], [1], [0], []],
		[9, [1.4, 1.4], [1], [0], [1]],
	]
	for face: Array in fronts:
		var i: int = face[0]
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("flats_warm", 25.7)
		kit_flat(4.8)
		var bays := kit_rhythm(0.36, width - 0.36, face[1])
		if i == 2:
			var stair := width * 0.5
			kit_lesenes(stair, stair, _g + 3.23, _g + 25.62, 1, ARTE_PRAGA_ACCENT, width - 0.1)
			kit_night("glass_lantern")
			kit_face(0.045)
			kit_stair_strip(stair, _g + 4.22, _g + 25.0, 0.28, ARTE_PRAGA_FRAME, Color("#c8bba2"), 3.1)
			continue
		for j in bays.size():
			var u: float = bays[j]
			if j in face[3]:
				kit_lesenes(u, u, _g + 3.23, _g + 25.62, 1, ARTE_PRAGA_ACCENT, 1.45)
			for floor in 7:
				var y := _g + 3.45 + 3.14 * floor
				if j in face[4]:
					kit_loggia(u, y + 0.03, 2.39, 0.98, Rail.SOLID,
						ARTE_PRAGA_WALL, ARTE_PRAGA_ACCENT, ARTE_PRAGA_GLASS)
				elif j in face[2]:
					var half := minf(1.42, minf(u, width - u) - 0.17)
					kit_balcony_run(u - half, u + half, y, Rail.SOLID,
						ARTE_PRAGA_WALL.lightened(0.11), ARTE_PRAGA_WALL, 1.0 if i == 6 else 1.22)
					kit_casement(u, y + 0.22, 2.08, minf(0.65, half - 0.14),
						ARTE_PRAGA_FRAME, ARTE_PRAGA_GLASS, Bars.MULLION, false)
				else:
					kit_casement(u, y + 0.58, 1.48, 0.40,
						ARTE_PRAGA_FRAME, ARTE_PRAGA_GLASS, Bars.NONE, false)

	var base := _ring_out(outline, -0.3)
	for i: int in [6, 0]:
		var width := kit_front_out(base[i], base[i + 1], _out(base, base[i], base[i + 1]))
		kit_night("retail_podium", 3.2)
		for u: float in kit_rhythm(0.27, width - 0.27, [1, 1] if i == 6 else [1]):
			kit_shopfront(u, _g + 0.14, _g + 2.22, minf(0.91, width * 0.23),
				ARTE_PRAGA_FRAME, ARTE_PRAGA_GLASS, ARTE_PRAGA_BASE)
		if i == 6:
			kit_letters("PRACOWNIA", width * 0.5, _g + 2.56, 0.26, ARTE_PRAGA_WALL)
	var entry := kit_front_out(base[2], base[3], _out(base, base[2], base[3])) * 0.5
	kit_lobby(entry - 0.64, entry + 0.64, 2.3, Color("#d1bfa0"))
	kit_edge_line(Vector2(entry - 0.68, _g + 2.45), Vector2(entry + 0.68, _g + 2.45),
		Color("#f0d7ae"), 0.095)


## Shallow board courses and sparse sashes on the timber wing's exposed faces.
func _burke_facades() -> void:
	var court_a := _w(0.0, 0.0)
	var court_b := _w(25.23, 0.0)
	var end_b := _w(0.0, -5.8)
	var width := kit_front(court_a, court_b)
	kit_night("flats_warm", 5.7)
	kit_flat(5.2)
	var bays := kit_rhythm(0.65, width - 0.65, [1, 1, 1.1, -0.9, 1, 1, 1])
	var glass := Color("#645f59")
	kit_casements(bays, [_g + 0.96, _g + 3.51], 1.38, 0.56, BURKE_FRAME, glass, Bars.CROSS, true)
	var door := (bays[2] + bays[3]) * 0.5
	kit_face(0.04)
	kit_gateway(door, _g + 0.1, 2.16, 0.58, BURKE_ACCENT, false)
	kit_face(0.0)
	for y: float in [0.75, 1.6, 2.46, 3.32, 4.18, 5.04, 5.66]:
		kit_shade(0.12, width - 0.12, _g + y, 0.075, BURKE_WALL)
	width = kit_front(end_b, court_a)
	kit_night("flats_warm", 7.5)
	bays = kit_rhythm(0.31, width - 0.31, [-1.2, 0.8, -1.2])
	kit_casements(bays, [_g + 4.19], 1.02, 0.31, BURKE_FRAME, glass, Bars.MULLION, true)
	kit_letters("26", width * 0.29, _g + 2.45, 0.24, BURKE_FRAME)


## The school has four groups of divided classroom lights and a quiet stair on the end wall.
func _medyczna_facades(outline: PackedVector2Array) -> void:
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		kit_night("public_dark", 8.25)
		kit_shade(0.12, width - 0.12, _g + 8.21, 0.18, MEDYCZNA_WALL)
		if i in [1, 3]:
			var bays := kit_rhythm(0.76, width - 0.76, [1.3, 1.3, -0.55, 1.3, 1.3])
			var half := (width - 1.52) * 0.091
			for u: float in bays:
				var low := _g + 2.08
				if i == 3 and u > width * 0.5 and u < width * 0.78:
					low = _g + 3.15
				kit_ribbon(u - half, u + half, low, 1.45, half * 0.37, MEDYCZNA_FRAME, MEDYCZNA_GLASS)
				kit_ribbon(u - half, u + half, _g + 5.44, 1.6, half * 0.37, MEDYCZNA_FRAME, MEDYCZNA_GLASS)
			if i == 3:
				var door := width * 0.51
				kit_lobby(door - 0.91, door + 0.91, 2.38, Color("#cdbfa7"), true)
				kit_canopy(door, _g + 2.67, 1.36, 0.92, MEDYCZNA_FRAME, MEDYCZNA_WALL)
				kit_letters("SZKOŁA MEDYCZNA", door, _g + 3.62, 0.32, MEDYCZNA_BASE)
				kit_face(0.14)
				kit_lesenes(door, door, _g + 0.1, _g + 2.38, 1, MEDYCZNA_BASE, 0.13)
		else:
			var rhythm := [-1.2, 1, -1.1, 1, 1, 0.8] if i == 0 else [-1, 0.9, -1.1, 0.9, 0.8, -1]
			var bays := kit_rhythm(0.6, width - 0.6, rhythm)
			kit_casements(bays, [_g + 2.31, _g + 5.58], 1.35, 0.65,
				MEDYCZNA_FRAME, MEDYCZNA_GLASS, Bars.CROSS, false)
			var stair := (bays[0] + bays[1]) * 0.5
			kit_stair_strip(stair, _g + 3.05, _g + 7.13, 0.54, MEDYCZNA_FRAME, MEDYCZNA_GLASS, 1.36)
			kit_face(0.04)
			kit_gateway(stair, _g + 0.34, 2.12, 0.62, MEDYCZNA_BASE, false)
			kit_face(0.0)
			if i == 0:
				kit_canopy(stair, _g + 2.61, 1.13, 0.75, MEDYCZNA_FRAME, MEDYCZNA_WALL)
