extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the railway: Warszawa
## Centralna, Ochota, Powiśle, Stadion, Wschodnia, Śródmieście and the WKD stops. Moved as it was
## from the one big file. landmarks.gd is the class the game makes; every file of
## game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd, then the areas
## in the order of landmarks.gd's `extends` chain), so code here may use this file, common.gd and
## the facade kit, never another area: a helper two areas need goes to common.gd.
## Warszawa Centralna (spec docs/landmarks/specs/centralna.md, 2026-10-31): OpenStreetMap maps
## the station in 3D, and the model is built from those parts: the glass hall (71 x 51 m, its
## mapped storey under it drawn as the hall's own ground floor), the lower side wings with
## their roof boxes, the entrance vestibules, the 28 pillars (two rows, 10 m apart) and the
## roof in two mapped tiers: the shell zone over the pillars (140 x 57 m, 15 to 16.5 m) and
## the flat slab over it, overhanging both long sides to 140 x 86 m (16.5 to 18 m).
const CENTRALNA := Vector2(-1420.0, 572.5)
const CENTRALNA_TURN := -19.4
func _find_centralna() -> void:
	var a := Vector2.from_angle(deg_to_rad(CENTRALNA_TURN))
	var b := Vector2(-a.y, a.x)
	var zone := PackedVector2Array()
	for q in [[-73.0, -45.5], [73.0, -45.5], [73.0, 46.5], [-73.0, 46.5]]:
		zone.append(CENTRALNA + a * float(q[0]) + b * float(q[1]))
	_add_site("centralna", [zone])
	if sites.is_empty() or sites[-1]["key"] != "centralna":
		return
	var site: Dictionary = sites[-1]
	var pillars: Array[Vector2] = []
	var hall: Array[PackedVector2Array] = []
	var wings: Array[Dictionary] = []
	var boxes: Array[Dictionary] = []
	var small: Array[PackedVector2Array] = []
	for bld in _parts_in(zone, func(b2: Dictionary) -> bool: return float(b2["h"]) > float(b2["mh"])):
		var q := _pts(bld["p"])
		var h := float(bld["h"])
		var mh := float(bld["mh"])
		var lo := q[0]
		var hi := q[0]
		for v in q:
			lo = lo.min(v)
			hi = hi.max(v)
		var area := absf(_area(q))
		if absf(h - 15.0) < 0.5 and mh < 0.5 and (hi - lo).length() < 3.0:
			pillars.append(_centre(q))
		elif mh >= 14.9:
			site["slab" if mh >= 16.4 else "shells"] = q  # the roof's two tiers
		elif mh >= 11.0:
			boxes.append(bld)  # the boxes on the wings' roofs
		elif h >= 14.5 and area > 1000.0:
			hall.append(q)
		elif h >= 11.0 and area > 300.0:
			wings.append(bld)
		elif h <= 3.5 and area < 500.0:
			small.append(q)  # the vestibules (the 87-point storey under the hall is the hall's)
	# The vestibules and pillars that stand clear of the hall and the wings (the rest are inside).
	var vest: Array[PackedVector2Array] = []
	for q in small:
		if not _in_any(_centre(q), hall, wings):
			vest.append(q)
	var free: Array[Vector2] = []
	for p in pillars:
		if not _in_any(p, hall, wings):
			free.append(p)
	site["pillars"] = free
	site["hall"] = hall
	site["wings"] = wings
	site["boxes"] = boxes
	site["vest"] = vest


func _in_any(p: Vector2, hall: Array[PackedVector2Array], wings: Array[Dictionary]) -> bool:
	for q in hall:
		if Geometry2D.is_point_in_polygon(p, q):
			return true
	for w in wings:
		if Geometry2D.is_point_in_polygon(p, _pts(w["p"])):
			return true
	return false


# --- Warszawa Centralna -----------------------------------------------------------------------

## Colours (spec centralna.md section 5).
const CEN_GLASS := Color("#7f9fb2")     # the hall's curtain wall, lit cool white at night
const CEN_WING := Color("#8d9aa2")      # the wings' glass in a light concrete grid
const CEN_STONE := Color("#bcbaab")     # mapped: the wings and their roof boxes
const CEN_DECK := Color("#9c9a90")      # the wings' and boxes' roofs
const CEN_DOOR := Color("#3f4c55")      # the vestibules' dark glass
const CEN_FASCIA := Color("#e4e2dc")    # mapped white: the slab's edge and the shells' fascia
const CEN_ROOF := Color("#8b9cb0")      # pale blue-grey sheet (the 2026 orthophoto)
const CEN_SOFFIT := Color("#9a968c")    # the shells' underside: the ceiling, lit at night
const CEN_PILLAR := Color("#bdb8ad")
## The shells' grid (local metres): the pillars stand on every other node along u (10 m apart
## from -65.4) on the rows v -20.5 and 21.2; the ends are the shell tier's mapped edges.
const CEN_SHELL_V := [-28.0, -20.5, -13.55, -6.6, 0.35, 7.3, 14.25, 21.2, 28.9]
const CEN_SHELL_ENDS := Vector2(-68.5, 68.7)
const CEN_LOW := 12.0    # the underside at the pillar rows: the pillars' heads (photo 1)
const CEN_APEX := 14.2   # the arch's crown between the rows, over the hall
const CEN_EDGE := 16.0   # the underside at the slab's long edges: the wing tips, 2 m thick
const CEN_HIGH := 16.5   # the hall's glass goes up into the roof to here
const CEN_STEPS := 6     # profile pieces per half bay
## The roof's four long planes, read off the orthophoto and the mapped outline: [v, west end, east
## end, height]. It falls from both long edges to a gutter over each pillar row and rises to a low
## ridge between them; the ends are widest at the gutters.
const CEN_FOLDS := [[-42.6, -65.7, 66.1, 18.0], [-20.6, -69.9, 70.2, 16.7], [0.4, -68.5, 68.7, 17.9],
		[21.2, -70.0, 70.1, 16.7], [43.2, -65.9, 66.1, 18.0]]
const CEN_VAULT := Color("#64896a")
## The six stairs of the passage under the avenue: middle, direction down, half length.
const CEN_VAULTS := [
	[Vector2(-1467.3, 672.8), Vector2(-0.9423, 0.3348), 7.0],
	[Vector2(-1463.4, 685.3), Vector2(-0.9423, 0.3348), 7.0],
	[Vector2(-1366.8, 639.5), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1363.8, 648.8), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1357.3, 669.2), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1469.4, 652.2), Vector2(-0.9423, 0.3348), 7.0],
]
const CEN_END := Color("#b9b7b0")  # the shells' end faces, grey under the white fascia

## The station hall's glass box under the flat overhanging slab, and under the slab the roof's
## shells: falling from the long edges to the pillar rows like wings and arching over the hall
## between them, the winged shape that shows at both ends. At night the hall glows cool white
## floor by floor, the shells' underside is lit, and lamps line the slab's edge.
func _build_centralna(site: Dictionary) -> void:
	_o = CENTRALNA
	_a = Vector2.from_angle(deg_to_rad(CENTRALNA_TURN))
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(_rect(0.0, 0.0, 70.0, 43.0))
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The glass hall, from the ground (the mapped storey under it is its ground floor) to the
	# slab: the shells meet its walls.
	for q: PackedVector2Array in site.get("hall", []):
		_prism(q, _ground_under(q) - 0.4, g + CEN_HIGH, CEN_GLASS, none, M_PAVILION + 0.5)
		_collide(q)
	# The lower wings either side, from the ground, and the boxes on their roofs.
	for w: Dictionary in site.get("wings", []):
		var q := _pts(w["p"])
		_prism(q, _ground_under(q) - 0.4, g + float(w["h"]), CEN_WING, CEN_DECK, M_SKIN + float(S_GRID) / 16.0, M_STONE)
		_collide(q)
	for bx: Dictionary in site.get("boxes", []):
		_prism(_pts(bx["p"]), g + float(bx["mh"]), g + float(bx["h"]), CEN_STONE, CEN_DECK, M_STONE, M_STONE)
	for q: PackedVector2Array in site.get("vest", []):
		_prism(q, _ground_under(q) - 0.4, g + 3.3, CEN_DOOR, CEN_DOOR.darkened(0.2), M_GLASS, M_STONE)
		_collide(q)
	# The pillars that stand clear of the hall and the wings (the ends), solid for the car too.
	for p: Vector2 in site.get("pillars", []):
		var l := _local(p)
		_lbox(l.x, l.y, 0.55, 0.55, g - 0.4, g + CEN_LOW + 0.3, CEN_PILLAR, M_STONE)
		_collide(_rect(l.x, l.y, 0.55, 0.55))
	# The slab: white edges down to the wing tips, and the folded sheet roof on top of it.
	var slab: PackedVector2Array = site.get("slab", _rect(0.0, 0.0, 70.0, 43.0))
	_centralna_shells(g, slab)
	_centralna_roof(g)
	_mode = M_STONE
	# The dusk loop (2026-10-31): small warm-white lamps along the slab's edge, every ~5 m,
	# 0.6 m under its top, 0.08 m proud of it (0.8 m: smaller ones were under a pixel from
	# the driving camera).
	_mode = M_LAMP
	var lamp := Color(1.0, 0.93, 0.78)
	for k in slab.size():
		var ea := slab[k]
		var eb := slab[(k + 1) % slab.size()]
		var eo := _out(slab, ea, eb)
		var along := (eb - ea).normalized()
		var count := roundi(ea.distance_to(eb) / 5.0)
		for n in count:
			var t := (float(n) + 0.5) / float(count)
			var p := ea.lerp(eb, t) + eo * 0.08
			var y := g + _centralna_roof_y(_local(p).y) - 0.6
			var l := along * 0.4
			_quad(Vector3(p.x - l.x, y - 0.4, p.y - l.y), Vector3(p.x + l.x, y - 0.4, p.y + l.y),
					Vector3(p.x + l.x, y + 0.4, p.y + l.y), Vector3(p.x - l.x, y + 0.4, p.y - l.y),
					Vector3(eo.x, 0.0, eo.y), lamp)
	_mode = M_STONE
	for row: Array in CEN_VAULTS:
		_centralna_vault(row[0], row[1], row[2])


## One of the green steel roofs over the stairs to the passage (orthophoto; street photos of May
## 2026): a barrel of ribbed sheet 14 m long on fat round posts, a low stone wall under the glass on
## three sides, posters towards the pavement. The middle of the plan, then the direction down the stair.
func _centralna_vault(at: Vector2, down: Vector2, half: float) -> void:
	const HW := 2.7
	var side := Vector2(-down.y, down.x)
	var foot := _ground_under(_oriented_box(at, down, side, half, HW))
	_mode = M_STONE
	# The barrel in five strips, drawn from both sides: players see it from above, drivers from below.
	var arc := [Vector2(-1.0, 3.1), Vector2(-0.72, 3.75), Vector2(-0.28, 4.1), Vector2(0.28, 4.1), Vector2(0.72, 3.75), Vector2(1.0, 3.1)]
	for k in 5:
		var p: Vector2 = arc[k]
		var q: Vector2 = arc[k + 1]
		var a := at + side * (p.x * (HW + 0.35))
		var b := at + side * (q.x * (HW + 0.35))
		var e := down * (half + 0.4)
		var n2 := side * (p.y - q.y) * -1.0
		var normal := Vector3(-n2.x, (q.x - p.x) * (HW + 0.35), -n2.y).normalized()
		var tone := CEN_VAULT.lightened([0.0, 0.05, 0.12, 0.07, 0.02][k])
		var v0 := Vector3(a.x - e.x, foot + p.y, a.y - e.y)
		var v1 := Vector3(a.x + e.x, foot + p.y, a.y + e.y)
		var v2 := Vector3(b.x + e.x, foot + q.y, b.y + e.y)
		var v3 := Vector3(b.x - e.x, foot + q.y, b.y - e.y)
		_quad(v0, v1, v2, v3, normal, tone)
		var drop := Vector3(0.0, -0.08, 0.0)
		_quad(v3 + drop, v2 + drop, v1 + drop, v0 + drop, -normal, CEN_VAULT.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		var edge := side * (s * HW)
		_prism(_oriented_box(at + edge, down, side, half, 0.16), foot - 0.3, foot + 0.75, CEN_STONE, CEN_STONE.lightened(0.08), M_STONE)
		_collide(_oriented_box(at + edge, down, side, half, 0.16))
		for u: float in [-0.92, -0.31, 0.31, 0.92]:
			_prism(_oriented_box(at + edge + down * (half * u), down, side, 0.12, 0.1), foot + 0.7, foot + 3.2, CEN_VAULT, CEN_VAULT, M_STONE)
		_prism(_oriented_box(at + edge, down, side, half, 0.07), foot + 2.45, foot + 2.62, CEN_VAULT, CEN_VAULT, M_STONE)
		for k in 3:  # posters behind glass in the bays
			var c := at + edge + down * (half * (k - 1) * 0.62)
			var face: Color = [Color("#2f77b8"), Color("#e6dfcf"), Color("#8fa9a6"), Color("#b8563f"), Color("#d8a63c")][(k + absi(int(at.x + at.y)) + (0 if s < 0.0 else 1)) % 5]
			_prism(_oriented_box(c, down, side, half * 0.24, 0.04), foot + 0.7, foot + 2.5, face, face, M_STONE)
	# The stair's dark mouth, and the wall across its deep end.
	var mouth := _oriented_box(at - down * 0.15, down, side, half - 0.3, HW - 0.3)
	_cap(mouth, foot + 0.05, Color("#3c3f42"))
	for k in 6:
		_cap(_oriented_box(at - down * (half * 0.86 - 0.75 * k), down, side, 0.17, HW - 0.4), foot + 0.09, CEN_STONE.darkened(0.08 * k))
	var end := _oriented_box(at + down * half, down, side, 0.16, HW)
	_prism(end, foot - 0.3, foot + 0.75, CEN_STONE, CEN_STONE.lightened(0.08), M_STONE)
	_collide(end)


## The roof's height over the ground at `v` across the hall.
func _centralna_roof_y(v: float) -> float:
	for k in CEN_FOLDS.size() - 1:
		if v <= CEN_FOLDS[k + 1][0]:
			return lerpf(CEN_FOLDS[k][3], CEN_FOLDS[k + 1][3], clampf(inverse_lerp(CEN_FOLDS[k][0], CEN_FOLDS[k + 1][0], v), 0.0, 1.0))
	return CEN_FOLDS[-1][3]


## The folded roof (orthophoto, 2026-12-25): four planes of pale sheet, the seams every ten metres
## with their rows of anchors, rust along the two gutters, two white hatches, and the white fascia
## that follows the folds round both ends.
func _centralna_roof(g: float) -> void:
	var seam := CEN_ROOF.darkened(0.2)
	var at := func(u: float, v: float, lift: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, g + _centralna_roof_y(v) + lift, p.y)
	# A flat strip on one plane, from (u0, v0) to (u1, v1), `half` metres to each side in u or v.
	var strip := func(u0: float, v0: float, u1: float, v1: float, across: Vector2, col: Color, lift: float) -> void:
		var a: Vector3 = at.call(u0 - across.x, v0 - across.y, lift)
		var b: Vector3 = at.call(u0 + across.x, v0 + across.y, lift)
		var c: Vector3 = at.call(u1 + across.x, v1 + across.y, lift)
		var d: Vector3 = at.call(u1 - across.x, v1 - across.y, lift)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, col)
	_mode = M_STONE
	for k in CEN_FOLDS.size() - 1:
		var f: Array = CEN_FOLDS[k]
		var e: Array = CEN_FOLDS[k + 1]
		var a: Vector3 = at.call(f[1], f[0], 0.0)
		var b: Vector3 = at.call(f[2], f[0], 0.0)
		var c: Vector3 = at.call(e[2], e[0], 0.0)
		var d: Vector3 = at.call(e[1], e[0], 0.0)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, CEN_ROOF.darkened(0.07) if k % 2 == 0 else CEN_ROOF.lightened(0.09))
		# The fascia round both ends of this plane.
		for side in 2:
			var p0: Vector3 = a if side == 0 else b
			var p1: Vector3 = d if side == 0 else c
			var foot0 := Vector3(p0.x, g + CEN_EDGE, p0.z)
			var foot1 := Vector3(p1.x, g + CEN_EDGE, p1.z)
			var out := (p1 - p0).cross(Vector3.UP).normalized()
			if out.dot(Vector3(_a.x, 0.0, _a.y)) * (-1.0 if side == 0 else 1.0) < 0.0:
				out = -out
			_quad(foot0, foot1, p1, p0, out, CEN_FASCIA)
		var v0: float = f[0] + 0.5
		var v1: float = e[0] - 0.5
		for i in 13:
			var u := -60.0 + 10.0 * i
			strip.call(u, v0, u, v1, Vector2(0.11, 0.0), seam, 0.05)
			for j in 3:  # the anchors along the seam
				var v := lerpf(v0, v1, (j + 0.5) / 3.0)
				strip.call(u - 0.45, v, u + 0.45, v, Vector2(0.0, 0.32), seam.darkened(0.28), 0.08)
	for end: Array in [CEN_FOLDS[0], CEN_FOLDS[-1]]:
		_wall(_w(end[1], end[0]), _w(end[2], end[0]), g + CEN_EDGE, g + float(end[3]), _b * signf(end[0]), CEN_FASCIA)
	# Rust along the gutters, and the two hatches on the ridge.
	for row: Array in [[-20.6, [-66.0, -44.0, -12.0, 60.0]], [21.2, [-64.0, -30.0, 12.0, 34.0, 57.0]]]:
		for u: float in row[1]:
			for side: float in [-1.0, 1.0]:
				var v: float = row[0] + side * 0.6
				strip.call(u - 5.0, v, u + 5.0, v, Vector2(0.0, 0.42), CEN_ROOF.lerp(Color("#8d6a5c"), 0.45), 0.11)
	for u: float in [-44.0, 42.0]:
		_ubox(u - 0.9, u + 0.9, -0.4, 1.2, g + 17.6, g + 18.5, Color("#f1efe9"), M_STONE)


## The roof's underside (photo check on the Mac, 2026-11-01, refs/centralna 1-3): seen from
## either end the shells are the station's face, a wide winged shape under the straight top.
## Across the roof (v) the underside falls from the slab's long edges (CEN_EDGE) to the pillar
## rows (CEN_LOW), curving like a wing, and rises between the rows in a shallow arch over the
## hall (CEN_APEX); along u it runs straight to the slab's (bowed) ends, where a grey end face
## fills from the curve up to the fascia. Lit at night, like the ceiling it is.
func _centralna_shells(g: float, slab: PackedVector2Array) -> void:
	var lo_v := INF
	var hi_v := -INF
	for p in slab:
		var l := _local(p)
		lo_v = minf(lo_v, l.y)
		hi_v = maxf(hi_v, l.y)
	var row0: float = CEN_SHELL_V[1]
	var row1: float = CEN_SHELL_V[7]
	var mid := (row0 + row1) * 0.5
	# The profile (v, height over the ground), wing tip to wing tip, CEN_STEPS pieces a bay.
	var prof: Array[Vector2] = []
	for k in CEN_STEPS + 1:
		var t := float(k) / CEN_STEPS
		prof.append(Vector2(lerpf(lo_v, row0, t), CEN_LOW + (CEN_EDGE - CEN_LOW) * pow(1.0 - t, 0.8)))
	for k in range(1, 2 * CEN_STEPS + 1):
		var t := float(k) / (2 * CEN_STEPS)
		var v := lerpf(row0, row1, t)
		var x := (v - mid) / (row1 - mid)
		prof.append(Vector2(v, CEN_LOW + (CEN_APEX - CEN_LOW) * (1.0 - x * x)))
	for k in range(1, CEN_STEPS + 1):
		var t := float(k) / CEN_STEPS
		prof.append(Vector2(lerpf(row1, hi_v, t), CEN_LOW + (CEN_EDGE - CEN_LOW) * pow(t, 0.8)))
	# The tips sit a hair inside the slab's long edges, where the end lines still cross it.
	prof[0].x += 0.05
	prof[-1].x -= 0.05
	var ends: Array[Vector2] = []
	for q in prof:
		ends.append(_tier_ends(slab, q.x))
	_mode = M_LAMP
	for k in prof.size() - 1:
		var p0 := _w(ends[k].x, prof[k].x)
		var p1 := _w(ends[k].y, prof[k].x)
		var p2 := _w(ends[k + 1].y, prof[k + 1].x)
		var p3 := _w(ends[k + 1].x, prof[k + 1].x)
		var y0 := g + prof[k].y
		var y1 := g + prof[k + 1].y
		var a0 := Vector3(p0.x, y0, p0.y)
		var a1 := Vector3(p1.x, y0, p1.y)
		var a2 := Vector3(p2.x, y1, p2.y)
		var a3 := Vector3(p3.x, y1, p3.y)
		var n := (a1 - a0).cross(a3 - a0).normalized()
		if n.y > 0.0:
			n = -n
		_quad(a0, a1, a2, a3, n, CEN_SOFFIT)
	# The end faces: from the curve up to the fascia's foot, at both ends.
	_mode = M_STONE
	for side in 2:
		var out := -_a if side == 0 else _a
		for k in prof.size() - 1:
			var e0 := _w(ends[k][side], prof[k].x)
			var e1 := _w(ends[k + 1][side], prof[k + 1].x)
			var top := g + CEN_EDGE
			var b0 := Vector3(e0.x, g + prof[k].y, e0.y)
			var b1 := Vector3(e1.x, g + prof[k + 1].y, e1.y)
			# The ends bow out: each piece faces square to its own run, outwards.
			var run := Vector2(e1.x - e0.x, e1.y - e0.y)
			var face := Vector2(run.y, -run.x).normalized()
			if face.dot(out) < 0.0:
				face = -face
			var n := Vector3(face.x, 0.0, face.y)
			var none := Vector2(-1, -1)
			if prof[k].y > CEN_EDGE - 0.01:  # a wing tip: a triangle
				_tri(b0, b1, Vector3(e1.x, top, e1.y), n, CEN_END, none, none, none, -1.0)
			elif prof[k + 1].y > CEN_EDGE - 0.01:
				_tri(b0, b1, Vector3(e0.x, top, e0.y), n, CEN_END, none, none, none, -1.0)
			else:
				_quad(b0, b1, Vector3(e1.x, top, e1.y), Vector3(e0.x, top, e0.y), n, CEN_END)


## Where the line v (the shell tier's local plan) crosses the tier's outline: its west and
## east ends (CEN_SHELL_ENDS when the outline is missing or the line misses it).
func _tier_ends(tier: PackedVector2Array, v: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for k in tier.size():
		var a := _local(tier[k])
		var b := _local(tier[(k + 1) % tier.size()])
		if (a.y - v) * (b.y - v) > 0.0 or is_equal_approx(a.y, b.y):
			continue
		var u := lerpf(a.x, b.x, (v - a.y) / (b.y - a.y))
		lo = minf(lo, u)
		hi = maxf(hi, u)
	return Vector2(lo, hi) if hi > lo else CEN_SHELL_ENDS


# --- Warszawa Ochota (S1 of docs/design/railway.md, 2026-11-01) --------------------------------

## The cross-city line's station by Plac Zawiszy (Arseniusz Romanowicz and Piotr Szymaniak,
## 1962-63; on the monuments register). A square glazed ticket hall, 17.25 m a side, on a deck
## at street level that reaches out over the railway cutting, under a thin concrete hyperbolic
## paraboloid: two opposite corners rise to 8.34 m, the other two sit low on hinged supports, one
## high corner on a sliding bearing; the shell's underside is a black-and-white striped mosaic,
## and a mosaic band runs along the glass by the floor. Stairs fold down to the island platform;
## a small kiosk (once a newsagent's) by the entrance. The hall's walls are glass up to the
## shell (a hyperbolic paraboloid's edges are straight, so each wall is a trapezoid). Built from
## the OSM outline and published descriptions (no photo in the cloud): spec
## docs/landmarks/specs/ochota.md; the Mac photo check sets the stripes, the supports and the
## stairs.
const OCH_OSM := "Warszawa Ochota"
const OCH_HIGH := 10.6         # the shell's two high corners over the deck (they shoot up)
const OCH_SAG := 1.1           # the saddle's middle sags this far under the straight rulings' surface
const OCH_LOW := 0.8           # its two low corners, down by the pavement on white wedges (Street View 2021)
const OCH_OVER := 1.4          # the shell's overhang past the hall
const OCH_SHELL := 0.16        # the shell's edge thickness
const OCH_GRID := 14           # rulings each way (the stripes underneath)
const OCH_DECK := 1.1          # the deck slab's depth
const OCH_STREET := 15.0       # the deck reaches this far (u) past the hall's street side
const OCH_SIDE := 4.0          # the paving past each side of the hall (v)
const OCH_SIDE_IN := 6.0       # and how far in from the street side (u) it reaches
const OCH_TICKETS := Color("#c8323a")
const OCH_WHITE := Color("#e9e7e1")
const OCH_TAN := Color("#c9b08c")     # the shell's top: sand mosaic
const OCH_STRIPE := Color("#4a4b4e")  # its dark grey stripes
const OCH_BLACK := Color("#2b2c2e")
const OCH_CONCRETE := Color("#b9b4aa")
const OCH_GLASS := Color("#6a7c86")
const OCH_FRAME := Color("#3a3f44")
const OCH_NEON := Color(0.2, 0.55, 1.0)
# Street View, 2016-2026 (S7 photos under refs/ochota_b/streetview): the platform has a long flat
# canopy on steel columns with a truss edge, a dark-blue name board "Warszawa Ochota" on two posts
# with a yellow edge line along the platform.
const OCH_CANOPY := Color("#4b4743")
const OCH_CANOPY_LEN := 44.0    # the canopy's length along the platform (-v) from the stairs' foot
const OCH_CANOPY_H := 3.4       # its underside over the platform

var _och_v := 1.0              # 1 or -1: which diagonal is high (the one whose far corner shows the stripes to the camera)


func _find_ochota() -> void:
	var q := _landmark(OCH_OSM)
	if q.size() < 3:
		return
	# The zone reaches over the stairs (along the tracks) and the deck to the street.
	var f := och_hall_frame(_simplify(q, 0.4), map.terrain_height)
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var zone := PackedVector2Array([_w(-hu - 3.0, -hv - 14.0), _w(hu + OCH_STREET, -hv - 14.0),
			_w(hu + OCH_STREET, hv + 14.0), _w(-hu - 3.0, hv + 14.0)])
	_add_site("ochota", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "ochota":
		sites[-1]["frame"] = f


## The hall's own frame: [centre, u axis (across the tracks, +u to the street), v axis (along
## the tracks), half u, half v]. The hall is square (17.25 m a side), so the outline's longest edge
## (_och_frame) says nothing about the tracks: it gave u along them, the "higher ground" test then
## compared two ends of the cutting, and the deck's level came out as the cutting's floor, so the
## hall stood on the rails (build 20 map row M2, F 2026-12-10: "in real life it stays on the level
## of the road and under it the tunnel"). Here +u is whichever of the box's four sides has the
## highest ground OCH_PROBE m out: Al. Jerozolimskie's pavement. Static, so check_rail_network
## asks the same question of the real terrain.
const OCH_PROBE := 25.0
static func och_hall_frame(poly: PackedVector2Array, ground: Callable) -> Array:
	var best := 0.0
	var a := Vector2.RIGHT
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > best:
			best = e.length()
			a = e.normalized()
	var b := Vector2(-a.y, a.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in poly:
		var l := Vector2(p.dot(a), p.dot(b))
		lo = Vector2(minf(lo.x, l.x), minf(lo.y, l.y))
		hi = Vector2(maxf(hi.x, l.x), maxf(hi.y, l.y))
	var c := a * (lo.x + hi.x) * 0.5 + b * (lo.y + hi.y) * 0.5
	var half := Vector2((hi.x - lo.x) * 0.5, (hi.y - lo.y) * 0.5)
	var top := -INF
	var u := a
	var hu := half.x
	var hv := half.y
	for k in 4:
		var d: Vector2 = [a, b, -a, -b][k]
		var reach: float = half.x if k % 2 == 0 else half.y
		var q := c + d * (reach + OCH_PROBE)
		var y: float = ground.call(q.x, q.y)
		if y > top:
			top = y
			u = d
			hu = reach
			hv = half.y if k % 2 == 0 else half.x
	return [c, u, Vector2(-u.y, u.x), hu, hv]


## The deck's level: the street on the rims of the cutting, the highest ground across the hall
## (along u, both ways, 5 m apart). Also the lowest: the cutting's floor under it.
static func och_deck_levels(f: Array, ground: Callable) -> Vector2:
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var g := -INF
	var low := INF
	for k in range(-10, 11):
		var p := o + u * (k * 5.0)
		var y: float = ground.call(p.x, p.y)
		g = maxf(g, y)
		low = minf(low, y)
	return Vector2(g, low)


## The hall's frame from its outline: [centre, u axis (across the tracks), v axis, half u,
## half v]. u runs along the outline's longest edge; +u is the side with the higher ground (the
## street the deck reaches; the cutting is on the other side).
func _och_frame(poly: PackedVector2Array) -> Array:
	var best := 0.0
	var a := Vector2.RIGHT
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > best:
			best = e.length()
			a = e.normalized()
	var b := Vector2(-a.y, a.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in poly:
		var l := Vector2(p.dot(a), p.dot(b))
		lo = Vector2(minf(lo.x, l.x), minf(lo.y, l.y))
		hi = Vector2(maxf(hi.x, l.x), maxf(hi.y, l.y))
	var c := a * (lo.x + hi.x) * 0.5 + b * (lo.y + hi.y) * 0.5
	var hu := (hi.x - lo.x) * 0.5
	if map.terrain_height(c.x - a.x * (hu + 25.0), c.y - a.y * (hu + 25.0)) > map.terrain_height(c.x + a.x * (hu + 25.0), c.y + a.y * (hu + 25.0)):
		a = -a
		b = -b
	return [c, a, b, hu, (hi.y - lo.y) * 0.5]


## The shell's height over the deck at local (u, v): a bilinear patch over the square of half
## size h, high at (-h, -h) and (h, h), low at the other two corners.
func _och_shell(u: float, v: float, h: float) -> float:
	var s := (u + h) / (2.0 * h)
	var t := (v * _och_v + h) / (2.0 * h)
	var diag := (1.0 - s) * (1.0 - t) + s * t
	var a := u / h
	var b := v / h
	return OCH_LOW + (OCH_HIGH - OCH_LOW) * diag - OCH_SAG * (1.0 - a * a) * (1.0 - b * b)


func _build_ochota(site: Dictionary) -> void:
	var f: Array = site["frame"]
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	# The deck's level: the street on both rims of the cutting (the highest ground across).
	var levels := och_deck_levels(f, map.terrain_height)
	var g := levels.x
	var low := levels.y
	_g = g
	var none := Color(0, 0, 0, 0)
	var h := maxf(hu, hv) + OCH_OVER
	# The high diagonal (F's Street View, 2021, from the pavement by Plac Zawiszy): the street-side
	# corner towards Plac Zawiszy (west) is low, down on a white wedge by the pavement, and so is
	# the opposite one; the two others shoot up. v points west where _b does.
	var west := 1.0 if _b.x < 0.0 else -1.0
	_och_v = -west
	# The deck: a slab from the street over the cutting, its edge beam, two piers in the cutting.
	_mode = M_STONE
	var deck := _rect((hu + OCH_STREET - h - 0.6) * 0.5, 0.0, (hu + OCH_STREET + h + 0.6) * 0.5, hv + 0.8)
	_prism(deck, g - OCH_DECK, g, OCH_CONCRETE.darkened(0.08), OCH_CONCRETE.lightened(0.05), M_STONE, M_STONE)
	_soffit(deck, g - OCH_DECK, OCH_CONCRETE.darkened(0.3))
	# The pavement round the hall's two sides by the street (F, build 20: a hole between the
	# footbridge's end and the road; Street View: paving up to the railings on both sides).
	for sv: float in [-1.0, 1.0]:
		var side := _rect((hu - OCH_SIDE_IN + hu + OCH_STREET) * 0.5, sv * (hv + 0.8 + OCH_SIDE * 0.5),
				(OCH_SIDE_IN + OCH_STREET) * 0.5, OCH_SIDE * 0.5)
		_prism(side, g - OCH_DECK, g, OCH_CONCRETE.darkened(0.08), OCH_CONCRETE.lightened(0.05), M_STONE, M_STONE)
		_soffit(side, g - OCH_DECK, OCH_CONCRETE.darkened(0.3))
	for pu in [-hu + 1.5, hu - 1.5]:
		_prism(_rect(pu, 0.0, 0.5, hv - 1.0), low - 1.0, g - OCH_DECK, OCH_CONCRETE.darkened(0.15), none, M_STONE)
	# The hall: glass walls up to the shell, a black-and-white mosaic band by the floor.
	var corners := [Vector2(-hu, -hv), Vector2(hu, -hv), Vector2(hu, hv), Vector2(-hu, hv)]
	var hall := PackedVector2Array()
	for c: Vector2 in corners:
		hall.append(_w(c.x, c.y))
	var keep := _mode
	_mode = M_PAVILION
	for i in 4:
		var c0: Vector2 = corners[i]
		var c1: Vector2 = corners[(i + 1) % 4]
		var a := hall[i]
		var b := hall[(i + 1) % 4]
		var o := _out(hall, a, b)
		var n := Vector3(o.x, 0.0, o.y)
		var t0 := g + _och_shell(c0.x, c0.y, h) - OCH_SHELL
		var t1 := g + _och_shell(c1.x, c1.y, h) - OCH_SHELL
		var y0 := g + 0.6
		var len := a.distance_to(b)
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, t1, b.y), Vector3(a.x, t0, a.y), n, OCH_GLASS,
				Vector2(0.0, 0.6), Vector2(len, 0.6), Vector2(len, t1 - g), Vector2(0.0, t0 - g), maxf(t0, t1) - g)
	_mode = M_STONE
	# Mullions every ~1.7 m, from the band to the shell.
	for i in 4:
		var c0: Vector2 = corners[i]
		var c1: Vector2 = corners[(i + 1) % 4]
		var a := hall[i]
		var b := hall[(i + 1) % 4]
		var o := _out(hall, a, b) * 0.06
		var n := maxi(1, roundi(a.distance_to(b) / 1.7))
		for k in range(0, n):
			var t := float(k) / n
			var cl: Vector2 = c0.lerp(c1, t)
			var p := a.lerp(b, t) + o
			var d := (b - a).normalized() * 0.06
			var top := g + _och_shell(cl.x, cl.y, h) - OCH_SHELL
			_quad(Vector3(p.x - d.x, g + 0.6, p.y - d.y), Vector3(p.x + d.x, g + 0.6, p.y + d.y),
					Vector3(p.x + d.x, top, p.y + d.y), Vector3(p.x - d.x, top, p.y - d.y), Vector3(o.x, 0.0, o.y).normalized(), OCH_FRAME)
		# The mosaic band: black and white tiles 0.6 m wide.
		var m := maxi(1, roundi(a.distance_to(b) / 0.6))
		for k in m:
			var p0 := a.lerp(b, float(k) / m) + o * 0.5
			var p1 := a.lerp(b, float(k + 1) / m) + o * 0.5
			_quad(Vector3(p0.x, g, p0.y), Vector3(p1.x, g, p1.y), Vector3(p1.x, g + 0.6, p1.y), Vector3(p0.x, g + 0.6, p0.y),
					Vector3(o.x, 0.0, o.y).normalized(), OCH_WHITE if k % 2 == 0 else OCH_BLACK)
	_mode = keep
	_och_roof(g, h)
	_och_supports(g, h)
	_och_stairs(g, hu, hv, low)
	_och_platform(g, hu, hv, low)
	# The ticket machine against the hall's street wall (Street View: a slim red box, no kiosk).
	_prism(_rect(hu + 0.35, -west * (hv - 3.0), 0.3, 0.45), g, g + 1.9, OCH_TICKETS, OCH_FRAME, M_STONE, M_STONE)
	_och_board(g, hu, hv, west)
	_collide_span(hall, low - 1.0, g + 4.0)


## The station's name board (F's Street View, 2021-09, build 20 M2): blue WARSZAWA OCHOTA letters
## in a grey frame on two posts, on the paving past the hall's east side, its street end by the
## pavement, the railing over the open cutting behind it; a blue hexagon over its street end (the
## operator's mark, left blank: no real brand). It faces west, back past the hall towards Plac
## Zawiszy. (It stood on a frame over the rails, then on the hall's glass, then squeezed against
## the footbridge's end on the west side: F, build 20.)
const OCH_BOARD_U := Vector2(-4.6, 0.6)   # its ends about the hall's street side (u - hu)
const OCH_BOARD_V := 2.6                  # past the hall's east side, over the paving's railing line
const OCH_BOARD_Y := Vector2(2.0, 2.9)    # the frame's foot and top over the deck
const OCH_BOARD_GREY := Color("#8e9296")
const OCH_HEX := Color("#2a4f9e")
func _och_board(g: float, hu: float, hv: float, west: float) -> void:
	var v := -west * (hv + OCH_BOARD_V)
	var u0 := hu + OCH_BOARD_U.x
	var u1 := hu + OCH_BOARD_U.y
	_mode = M_STONE
	for u: float in [u0 + 0.3, u1 - 0.3]:
		_prism(_rect(u, v, 0.07, 0.07), g, g + OCH_BOARD_Y.y + 0.1, OCH_FRAME, OCH_FRAME, M_STONE, M_STONE)
	_prism(_rect((u0 + u1) * 0.5, v, (u1 - u0) * 0.5, 0.06), g + OCH_BOARD_Y.x, g + OCH_BOARD_Y.y,
			OCH_BOARD_GREY, OCH_BOARD_GREY, M_STONE, M_STONE)
	var hx := u1 - 1.4
	_prism(_rect(hx, v, 0.7, 0.05), g + OCH_BOARD_Y.y + 0.05, g + OCH_BOARD_Y.y + 0.75, OCH_HEX, OCH_HEX, M_STONE, M_STONE)
	var out := _b * west
	var along := Vector2(-out.y, out.x)  # leftwards as read from the west (WARSZAWA left of OCHOTA)
	var text := "WARSZAWA OCHOTA"
	var k := minf(0.42, (u1 - u0 - 0.6) / maxf(Neon.length_of(text), 0.1))
	var mid := _w((u0 + u1) * 0.5, v) + out * 0.08
	for word: Array in [["WARSZAWA", 1.0], ["OCHOTA", -1.0]]:
		var w: String = word[0]
		var at := mid + along * (float(word[1]) * (Neon.length_of(w) * k * 0.5 + 0.2))
		signs.append([w, Vector3(at.x, g + OCH_BOARD_Y.x + 0.15, at.y), Vector3(out.x, 0.0, out.y), k, OCH_NEON])


## The shell: a ruled grid of OCH_GRID x OCH_GRID quads, white on top, the mosaic's black and
## white stripes underneath (one stripe per ruling), the thin edge round it.
func _och_roof(g: float, h: float) -> void:
	_mode = M_STONE
	var n := OCH_GRID
	var step := 2.0 * h / n
	for j in n:
		for i in n:
			var u0 := -h + i * step
			var u1 := u0 + step
			var v0 := -h + j * step
			var v1 := v0 + step
			var p00 := _w(u0, v0)
			var p10 := _w(u1, v0)
			var p11 := _w(u1, v1)
			var p01 := _w(u0, v1)
			var y00 := g + _och_shell(u0, v0, h)
			var y10 := g + _och_shell(u1, v0, h)
			var y11 := g + _och_shell(u1, v1, h)
			var y01 := g + _och_shell(u0, v1, h)
			var top: Array[Vector3] = [Vector3(p00.x, y00, p00.y), Vector3(p10.x, y10, p10.y), Vector3(p11.x, y11, p11.y), Vector3(p01.x, y01, p01.y)]
			var nt := (top[1] - top[0]).cross(top[3] - top[0]).normalized()
			if nt.y < 0.0:
				nt = -nt
			# The top: the sand-coloured mosaic with dark grey stripes along the rulings (F's Street
			# View, 2021: the stripes are on top, the underside is plain concrete).
			_quad(top[0], top[1], top[2], top[3], nt, OCH_TAN if i % 2 == 0 else OCH_STRIPE)
			var dn := Vector3(0.0, -OCH_SHELL, 0.0)
			var stripe := OCH_CONCRETE.lightened(0.08)
			var keep := _no_roof
			_no_roof = true
			_quad(top[0] + dn, top[1] + dn, top[2] + dn, top[3] + dn, -nt, stripe)
			_no_roof = keep
	# The edge, following the shell along each side.
	var cs := [Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]
	var ring := PackedVector2Array()
	for c: Vector2 in cs:
		ring.append(_w(c.x, c.y))
	for i in 4:
		var c0: Vector2 = cs[i]
		var c1: Vector2 = cs[(i + 1) % 4]
		var o := _out(ring, ring[i], ring[(i + 1) % 4])
		for k in n:
			var e0: Vector2 = c0.lerp(c1, float(k) / n)
			var e1: Vector2 = c0.lerp(c1, float(k + 1) / n)
			var a := _w(e0.x, e0.y)
			var b := _w(e1.x, e1.y)
			var t0 := g + _och_shell(e0.x, e0.y, h)
			var t1 := g + _och_shell(e1.x, e1.y, h)
			_quad(Vector3(a.x, t0 - OCH_SHELL, a.y), Vector3(b.x, t1 - OCH_SHELL, b.y), Vector3(b.x, t1, b.y), Vector3(a.x, t0, a.y),
					Vector3(o.x, 0.0, o.y), OCH_WHITE.darkened(0.05))


## The two low corners on white plastered wedges by the pavement (Street View 2021: the shell
## comes down to about knee height there), and one high corner on its sliding bearing: a slim
## column. The other high corner is free.
const OCH_WEDGE := Color("#e2e0da")
func _och_supports(g: float, h: float) -> void:
	for c: Vector2 in [Vector2(h, -h * _och_v), Vector2(-h, h * _och_v)]:
		var tip := c * 0.97
		var a := c * 0.97 - Vector2(signf(c.x), 0.0) * 3.0
		var b := c * 0.97 - Vector2(0.0, signf(c.y)) * 3.0
		var ring := PackedVector2Array([_w(tip.x, tip.y), _w(a.x, a.y), _w(b.x, b.y)])
		if Geometry2D.is_polygon_clockwise(ring):
			ring.reverse()
		var y := g + _och_shell(tip.x, tip.y, h) - OCH_SHELL
		_prism(ring, g, y, OCH_WEDGE, OCH_WEDGE, M_STONE, M_STONE)
	var hc := _w(h - 0.5, (h - 0.5) * _och_v)
	_beam(Vector3(hc.x, g, hc.y), Vector3(hc.x, g + _och_shell(h - 0.5, (h - 0.5) * _och_v, h) - OCH_SHELL - 0.3, hc.y), 0.32, OCH_FRAME)


## The island platform under the hall (OSM's, h 0.9): [centre line's u, its top, the side (+1 or
## -1 along v) where most of it lies, its half width], or [] where none passes under the hall. The
## centre line and width come from cutting the outline across at OCH_PLAT_AT m past the hall's
## edge (its corners lie far apart, 100 m and more along the tracks).
const OCH_PLAT_AT := 6.0
func _och_plat(hu: float, hv: float) -> Array:
	for a in data.get("platforms", []):
		if float(a["h"]) < 0.7:
			continue
		var q := _pts(a["p"])
		if q.size() < 3:
			continue
		var crosses := false
		for v: float in [-hv, 0.0, hv]:
			for u: float in [-hu * 0.5, 0.0, hu * 0.5]:
				crosses = crosses or Geometry2D.is_point_in_polygon(_w(u, v), q)
		if not crosses:
			continue
		var lo := INF
		var hi := -INF
		var ground := INF
		for p in q:
			var l := _local(p)
			lo = minf(lo, l.y)
			hi = maxf(hi, l.y)
			ground = minf(ground, map.terrain_height(p.x, p.y))
		var side := 1.0 if hi > -lo else -1.0
		var v := side * (hv + OCH_PLAT_AT)
		var umin := INF
		var umax := -INF
		for k in q.size():
			var p0 := _local(q[k])
			var p1 := _local(q[(k + 1) % q.size()])
			if (p0.y - v) * (p1.y - v) > 0.0 or is_equal_approx(p0.y, p1.y):
				continue
			var u := lerpf(p0.x, p1.x, (v - p0.y) / (p1.y - p0.y))
			umin = minf(umin, u)
			umax = maxf(umax, u)
		if umax <= umin:
			continue
		return [(umin + umax) * 0.5, ground + float(a["h"]) + 0.1, side, clampf((umax - umin) * 0.5 - 0.4, 2.0, 4.0)]
	return []


## The stairs from the hall's floor down to the island platform under it (Street View 2016-2026:
## the flight leaves the hall's track-side edge along the platform, under the platform's canopy):
## a flight of steps along the tracks, on the platform's centre line, between two concrete
## parapets. The deck is the street's level now, so the flight takes the whole drop (~5 m).
func _och_stairs(g: float, hu: float, hv: float, _low: float) -> void:
	var pl := _och_plat(hu, hv)
	if pl.is_empty():
		return
	var cu: float = pl[0]
	var floor_y: float = pl[1]
	var s: float = pl[2]
	var half := 1.6
	var drop := g - floor_y
	if drop < 1.0:
		return
	var steps := clampi(roundi(drop / 0.17), 6, 40)
	var run := 0.3
	for k in steps:
		var v0 := s * (hv + k * run + run * 0.5)
		var y := g - (k + 1) * drop / steps
		_prism(_rect(cu, v0, half, run * 0.5), y - 0.2, y + drop / steps, OCH_CONCRETE.lightened(0.04), OCH_CONCRETE.lightened(0.1), M_STONE, M_STONE)
	var len := steps * run
	for side in [-1.0, 1.0]:
		var su: float = cu + side * (half + 0.12)
		var p0 := _w(su, s * hv)
		var p1 := _w(su, s * (hv + len))
		_beam(Vector3(p0.x, g + 0.5, p0.y), Vector3(p1.x, floor_y + 0.5, p1.y), 0.24, OCH_CONCRETE.darkened(0.12))


## The platform canopy (Street View photos; Mapillary 2024-09 from x -2221: a long flat roof on
## steel beams and round columns): from the hall's track-side edge along the island platform under
## it (_och_plat), over the stairs and on, OCH_CANOPY_LEN long, its columns on the platform's centre
## line past the stairs' foot. The platform already has its dark-blue name board from the map, so
## none is added here. One stone material, no new draw call.
func _och_platform(g: float, hu: float, hv: float, _low: float) -> void:
	var pl := _och_plat(hu, hv)
	if pl.is_empty():
		return
	var cu: float = pl[0]
	var floor_y: float = pl[1]
	var s: float = pl[2]
	var half_w: float = pl[3]
	var top_y := floor_y + OCH_CANOPY_H
	if top_y > g - OCH_DECK - 0.1:
		top_y = g - OCH_DECK - 0.1  # under the deck's slab where the two meet
	var v0 := hv + 0.3
	var cv := s * (v0 + OCH_CANOPY_LEN * 0.5)
	var half_l := OCH_CANOPY_LEN * 0.5
	_prism(_rect(cu, cv, half_w, half_l), top_y, top_y + 0.28, OCH_CANOPY, OCH_CANOPY.lightened(0.08), M_STONE, M_STONE)
	for side in [-1.0, 1.0]:
		_prism(_rect(cu + side * (half_w - 0.1), cv, 0.1, half_l), top_y - 0.35, top_y, OCH_FRAME, OCH_FRAME, M_STONE, M_STONE)
	var stairs_end := hv + clampi(roundi((g - floor_y) / 0.17), 6, 40) * 0.3 + 1.0
	var n := roundi(OCH_CANOPY_LEN / 7.0)
	for k in n + 1:
		var v := v0 + k * (OCH_CANOPY_LEN / n)
		if v < stairs_end:
			continue
		_prism(_rect(cu, s * v, 0.15, 0.15), floor_y, top_y, OCH_FRAME, OCH_FRAME, M_STONE, M_STONE)


# --- Warszawa Powiśle (S2 of docs/design/railway.md, 2026-11-01) -------------------------------

## The cross-city line's station on the embankment between the tunnel's east mouth and the
## bridge (Romanowicz and Szymaniak, designed 1954-55, opened 1963). The upper pavilion, the
## ticket hall on the Aleje level at the edge of the escarpment over the tunnel's mouth: a roof
## stretched between two concrete arches, sagging between them into its own gutter ("a kite
## floating in the air"), glass under it. The lower pavilion at the platforms' east end by
## Kruczkowskiego: a glass drum under an inverted dome, a shallow saucer with its rim up (the
## "UFO"), since 2013 the café-club "Warszawa Powiśle" with the station's name in neon on the
## rim. The two side platforms between them under canopies on X-shaped steel supports. Built from
## the OSM outlines and published descriptions (no photo in the cloud): spec
## docs/landmarks/specs/powisle.md; the Mac photo check sets the arches, the saucer and the
## canopies' length.
const POW_OSM := "Dworzec PKP Powiśle"
# F (2026-11-13, a Street View still and Mapillary 2025-2026): the upper pavilion's roof is a
# hyperbolic paraboloid with straight edges, two opposite corners up and two down, so along the
# Aleje its long front rises in a straight line from low by the gate tower (east) to high at the
# far (west) end. It was a kite with both ends turned up. LoD2 2454 has its top 6.0-7.4 m.
const POW_HIGH := 6.9          # the roof over the hall's floor at its two west corners
const POW_EAVE := 3.8          # and along its low east edge
const POW_BLOCK := 5.5         # the flat-roofed block on the east side, west to east (3D top view)
const POW_BLOCK_H := 3.1
const POW_FASCIA := Color("#6e3a2c")   # the edge band's red-brown (F's still)
var _pow_west := Vector2.ZERO  # the entrance side in the frame's (u, v), a unit axis (_pow_upper)
# The 2026-12-22 pass against the 3D Tiles top view and the entrance photos: the roof is dark
# weathered membrane from above (it was white), its underside stays pale, and the west (entrance)
# edge sags between its corners while the south edge stays straight (F, 2026-11-13).
const POW_ROOF_TOP := Color("#7d736b")
const POW_ROOF_SAG := 1.0
const POW_FASCIA_R := 0.16
# The hall's night is one regular grid of panes, so a film can play them one by one
# (`powisle_lights`): columns of about POW_PANE_W, a door row and a clerestory row.
const POW_PANE_W := 1.8
const NO_UV := Vector2(-1, -1)
const POW_SIGN_SHIFT := 0.17     # of the face's length
const POW_SILL := 1.3           # the stone wall under the north and south glass
const POW_STONE_PALE := Color("#706c65")
const POW_DOOR_H := 2.45
const POW_DOORS := [0.36, 0.64]         # where the two doors stand along the entrance face
const POW_DOWNLIGHT_STEP := 2.4
const POW_HALL_LAMP := Color(1.0, 0.86, 0.60)
const POW_PLAT_LAMP := Color(1.0, 0.84, 0.56)
const POW_POST_STEP := 14.0             # the platform lamp posts beyond the canopy's ends
# The hall after dusk (`_pow_room`): M_LAMP's night-only param, glow = colour x 2.4.
const POW_NIGHT_ONLY := 0.125
const POW_ROOM_PROUD := 0.035
# Glow = colour x 2.4: brown at the floor, amber at the middle, cream under the roof.
const POW_FADE := [[0.0, 0.5, Color(0.36, 0.22, 0.09)], [0.5, 1.0, Color(0.48, 0.31, 0.13)],
		[1.0, 1.6, Color(0.62, 0.43, 0.18)], [1.6, 2.4, Color(0.74, 0.55, 0.27)],
		[2.4, 3.2, Color(0.80, 0.64, 0.36)], [3.2, 4.2, Color(0.84, 0.72, 0.46)],
		[4.2, 8.0, Color(0.86, 0.76, 0.54)]]
const POW_STRIP_Y := 3.05
const POW_ROOM_STRIP := Color(0.75, 0.68, 0.52)
const POW_ROOM_BOARD := Color(0.36, 0.22, 0.035)
const POW_ROOM_COUNTER := Color(0.07, 0.17, 0.10)
const POW_ROOM_SHADE := Color(0.075, 0.04, 0.025)
const POW_INSET := 1.6         # the glass hall's set-back under the roof's edges
const POW_GRID := 10
const POW_LOW_R := 8.6         # the saucer's true radius: OSM circle fit r=8.56 m (RMSE 0.08 m), confirmed on 3D Tiles top (was 10.6)
const POW_DRUM_H := 3.15
const POW_RIM := 4.40          # the saucer's rim over the floor (OSM h=4.3 m, street photos)
const POW_DISH := 0.92         # how far its middle dips under the rim
const POW_SIDES := 36
const POW_CANOPY := 72.0       # each platform's canopy length (middle of the platform)
const POW_BAY := 7.2           # supports' spacing
const POW_WHITE := Color("#e6e4dd")
const POW_GREY := Color("#8d9095")

const POW_GLASS := Color("#4e626c")
const POW_GRANITE := Color("#9b9c97")
## The tunnel's mouth under the upper pavilion (F's platform photo, 2026-11-13): a grey station
## block over two dark mouths, one per pair of tracks, a pier with a stair up from the platform
## between them. The frame: the line where Trains.TUNNEL_POWISLE cuts the rails (origin, +lat
## along it to the south, +out away from the tunnel); the tracks cross it at lat -6.9, -3.1,
## 5.8 and 9.3, the platform between the pairs at lat 0-3.
const POW_MOUTH_O := Vector2(178.52, 76.91)
const POW_MOUTH_LAT := Vector2(0.328, 0.945)
const POW_MOUTH_SPAN := Vector2(-10.6, 13.0)   # the headwall's ends (map_builder _build_rail_portals)
const POW_MOUTH_PIER := Vector2(-1.2, 3.6)     # the pier between the two mouths
const POW_MOUTH_H := 6.4                       # map_builder RAIL_MOUTH
const POW_CLAD := Color("#a3a49f")
const POW_SIGN := Color("#24489a")
const POW_BLUE := Color("#3380ff")         # the upper pavilion's letters over the doors
# The round pavilion remodelled from 3D Tiles, Mapillary, Street View and F's photos (2026-12-11):
# razor-thin silver-white knife edge, smooth dark weathered roofing dish (no radial spokes),
# rooftop drain & technical core, NW concrete embankment wing & stair, two-tone channel letters
# (dark petrol-slate metal cans with warm gold-yellow glowing faces), glazed drum with brushed
# aluminium doors & warm interior bar glow, ribbed concrete terrace planters and wooden garden boxes.
const POW_EDGE := 0.18         # the rim's crisp modernist knife edge (dusk_saucer.png, map_1623525347842490.jpg)
const POW_COPING := Color("#eeede8")       # bright silver-white metal flashing coping round the rim (top_crop.png, dusk_saucer.png)
const POW_DRAIN_R := 0.65      # the round central rainwater drain in the dish
# Channel letters on the rim (dusk_saucer.png, top_crop.png, map_181661557135006.jpg):
# ~1.18 m tall slender sans-serif capitals centred SE (+55 deg), dark petrol-teal metal returns,
# warm gold-yellow lit faces, slim steel mounting rail 0.14 m over the rim.
const POW_LETTER_H := 1.18
const POW_LETTER_D := 0.18
const POW_LETTER_GAP := 0.16
const POW_SPACE_W := 0.78
const POW_RAIL_H := 0.14       # low steel rail over the rim coping (dusk_saucer.png)
const POW_LETTER_ARC := 55.0   # centre of WARSZAWA POWIŚLE arc (degrees from +x to +z: SE, per top_crop.png)
const POW_CAN := Color("#263d46")          # dark petrol-slate channel-letter cans (dusk_saucer.png)
const POW_TUBE := Color("#f7d24f")         # glowing warm-gold letter faces (M_LAMP: dusk_saucer.png)
const POW_TOP := Color("#6a6966")          # weathered dark-grey roofing membrane (top_crop.png, h270_crop.png)
const POW_UNDER := Color("#efeee9")        # bright smooth off-white underside (dusk_saucer.png, street photos)
const POW_DOWNLIGHT := Color(1.0, 0.88, 0.66)   # pin-spots tucked under the rim and over the walkway
const POW_BAR_GLOW := Color(1.0, 0.78, 0.44)    # warm interior bar counter glow behind the drum glass
const POW_POSTER := [Color("#d9d3c5"), Color("#c8b698"), Color("#b86b58"), Color("#567085"), Color("#d6c47e")]
const POW_POSTS := [-25.0, 0.0, 35.0]      # festoon posts over the terrace (clear of cycle path, service aisle and chairs)
const POW_POST_R := 14.8                   # post radius from POW_LOW_C (verified clear of cycle strip & reel chairs)
const POW_SLING := Color("#e2622a")        # the deck chairs' orange canvas, a cream band across it
const POW_SLING_BAND := Color("#f1ece2")
const POW_TABLE_TOP := Color("#d8cfbe")
const POW_RED := Color("#bd362e")          # the café tables' frames
const POW_CHAIR := Color("#ecebe6")        # white folding chairs
const POW_PLANTER := Color("#a4a39c")      # fluted concrete planters along the cycle lane (Mapillary photos)
const POW_TIMBER := Color("#b88c5a")       # warm pine wooden bench-planters (map_542101730504644.jpg)
const POW_SHRUB := Color("#4c6e37")        # ornamental grasses & boxwoods in the planters and lawn
const POW_UMBRELLA := Color("#ebe3d2")     # warm canvas club umbrellas over the terrace tables
const POW_RISER := Color("#1f2024")
const POW_DECK := Color("#4c3c2e")
const POW_VALANCE := Color("#e9dfc8")
const POW_JAZZ := Color(1.0, 0.45, 0.85)   # the JAZZ neon on the valance
const POW_TRUSS := Color("#9da1a6")
const POW_PIANO := Color("#17171a")
const POW_KEYS := Color("#f2f0ea")
const POW_BASS := Color("#7a3e1d")
const POW_BRASS := Color("#c9a44a")
const PowisleTerrace := preload("res://scripts/promo_powisle_terrace.gd")
## Two new broadleaves on the lawn, authored as native trees3d records.
const POW_LAWN_TREES := [402.0, -31.5, 9.1, 3.2, 3.0, 0, 382.0, -9.5, 11.0, 3.6, 4.1, 0]
## Bank plantings use the same native broadleaf records as the lawn. The shorter records
## are low crowns at the edges, with the taller canopy uphill and behind the club.
const POW_BANK_TREES := [
	356.0, 10.0, 15.4, 4.8, 4.6, 0,
	360.0, 5.0, 17.7, 5.3, 5.3, 0,
	366.0, 1.0, 14.2, 4.6, 4.2, 0,
	371.0, 7.0, 13.8, 4.2, 4.1, 0,
	376.0, -1.0, 17.2, 5.2, 5.0, 0,
	381.0, -19.0, 3.4, 2.0, 0.4, 0,
	386.0, -20.0, 5.5, 2.5, 1.3, 0,
	384.0, -13.5, 8.0, 3.4, 2.6, 0,
	392.0, -26.0, 4.7, 2.3, 0.65, 0,
	391.0, -21.0, 7.1, 3.1, 2.3, 0,
	398.0, -30.0, 5.9, 2.6, 1.5, 0,
	397.0, -25.0, 8.1, 3.2, 2.7, 0,
	405.5, -35.5, 7.4, 3.0, 2.1, 0,
	405.0, -25.0, 12.0, 3.4, 3.5, 0,
	410.0, -37.0, 10.6, 3.6, 3.6, 0,
	411.0, -27.5, 10.8, 3.0, 3.2, 0,
	350.0, 10.5, 2.7, 1.6, 0.3, 0,
	366.0, 7.0, 2.4, 1.5, 0.2, 0,
	381.0, -2.0, 2.9, 1.7, 0.35, 0,
	388.0, -15.0, 2.6, 1.4, 0.25, 0,
	394.0, -19.5, 2.5, 1.5, 0.25, 0,
	412.0, -23.5, 2.8, 1.6, 0.3, 0,
]
## Downslope of the south platform's back edge, starting at the shortened east tip.
const POW_BANK_EDGE := [
	Vector2(367.2, -7.4), Vector2(364.6, -5.3), Vector2(349.6, 5.0),
	Vector2(335.9, 14.0), Vector2(326.0, 19.8),
]
const POW_BANK_SEGMENT := 1.5
const POW_BANK_CONCRETE := Color("#929393")


func _find_powisle() -> void:
	var q := _landmark(POW_OSM)
	if q.size() < 3:
		return
	var ring := PackedVector2Array()
	for k in POW_SIDES:
		ring.append(POW_LOW_C + Vector2.from_angle(TAU * k / POW_SIDES) * (POW_LOW_R + 1.5))
	_add_site("powisle", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER)), ring])
	tree_free.append([POW_LOW_C, POW_LOW_R + 1.2])
	## GUGiK's 17.6 m tree on the camera side obscured the WARSZAWA POWIŚLE rim lettering.
	tree_free.append([Vector2(399.9, 5.8), 0.75])
	# Open the view along the track above the bank. Keep the mature trees farther downhill.
	tree_free.append([Vector2(387.9, -28.3), 0.55])
	tree_set.append_array([
		[Vector2(376.2, -7.7), 0.55, 9.5, 3.6, 0],
		[Vector2(379.5, -14.5), 0.55, 7.8, 3.0, 1],
		[Vector2(391.7, -17.2), 0.55, 11.5, 3.5, 0],
		[Vector2(411.0, -32.6), 0.55, 12.2, 3.8, 1],
	])
	if sites.is_empty() or sites[-1]["key"] != "powisle":
		return
	sites[-1]["frame"] = _och_frame(_simplify(q, 0.4))
	# The two side platforms between the pavilions (their outlines, longest first).
	var plats: Array = []
	var mid := (_centre(q) + POW_LOW_C) * 0.5
	for pl in data.get("platforms", []):
		var p := _pts(pl["p"])
		if p.size() >= 3 and _centre(p).distance_to(mid) < 140.0:
			plats.append(_och_frame(_simplify(p, 0.3)))
	sites[-1]["platforms"] = plats


## The roof's height over the floor at local (u, v) of the roof's frame: high at both west
## corners, falling to a low east edge, the west edge sagging between them; north and south
## edges straight (3D Tiles and the entrance photo).
func _pow_roof(u: float, v: float, hu: float, hv: float) -> float:
	var s := clampf(u / hu, -1.0, 1.0)
	var t := clampf(v / hv, -1.0, 1.0)
	var near := 0.5 + 0.5 * (s * _pow_west.x + t * _pow_west.y)        # 1 on the entrance edge
	var along := t if absf(_pow_west.x) > 0.5 else s
	return lerpf(POW_EAVE, POW_HIGH, near) - POW_ROOF_SAG * (1.0 - along * along) * near * near


func _build_powisle(site: Dictionary) -> void:
	_pow_plantings()
	_pow_retaining_edge()
	_pow_upper(site["frame"])
	_pow_portal()
	_pow_lower()
	for f: Array in site.get("platforms", []):
		_pow_canopy(f)


## Add the lawn and bank to the runtime tree list. The map's native tree layer supplies
## seasonal crowns and trunks and builds each planting in its own sector.
func _pow_plantings() -> void:
	var sector: Dictionary = map.data
	var trees: Array = sector.get("trees3d", [])
	var crowns: Array = sector.get("trees3d_crown", [])
	for records: Array in [POW_LAWN_TREES, POW_BANK_TREES]:
		for i in range(0, records.size(), 6):
			var centre := Vector2(records[i], records[i + 1])
			if _near.has_area() and not _near.has_point(centre):
				continue
			while crowns.size() < trees.size() / 6:
				crowns.append(100)
			trees.append_array(records.slice(i, i + 6))
			crowns.append(100)
	sector["trees3d"] = trees
	sector["trees3d_crown"] = crowns


## A concrete strip following the bank grade. Shared cross-sections keep the cap and sides
## continuous around each bend. Bury the footing under the lower side at each cross-section.
func _pow_retaining_edge() -> void:
	var previous_mode := _mode
	_mode = M_STONE
	var sections: Array[PackedVector3Array] = []
	const HALF_WIDTH := 0.17
	for i in POW_BANK_EDGE.size() - 1:
		var a: Vector2 = POW_BANK_EDGE[i]
		var b: Vector2 = POW_BANK_EDGE[i + 1]
		var pieces := ceili(a.distance_to(b) / POW_BANK_SEGMENT)
		for j in pieces:
			var p := a.lerp(b, float(j) / pieces)
			sections.append(_pow_edge_section(p, HALF_WIDTH))
	sections.append(_pow_edge_section(POW_BANK_EDGE[-1], HALF_WIDTH))
	for i in sections.size() - 1:
		var a := sections[i]
		var b := sections[i + 1]
		var along := (b[0] - a[0]).slide(Vector3.UP).normalized()
		var side := along.cross(Vector3.UP)
		_quad(a[0], b[0], b[1], a[1], side, POW_BANK_CONCRETE)
		_quad(a[2], a[3], b[3], b[2], -side, POW_BANK_CONCRETE)
		var top := (b[1] - a[1]).cross(a[3] - a[1]).normalized()
		_quad(a[1], b[1], b[3], a[3], top, POW_BANK_CONCRETE.lightened(0.10))
	var first := sections[0]
	var last := sections[-1]
	var outward: Vector2 = (POW_BANK_EDGE[0] - POW_BANK_EDGE[-1]).normalized()
	var end := Vector3(outward.x, 0.0, outward.y)
	_quad(first[0], first[1], first[3], first[2], end, POW_BANK_CONCRETE)
	_quad(last[0], last[2], last[3], last[1], -end, POW_BANK_CONCRETE)
	_mode = previous_mode


## Build both faces of one cross-section from the terrain under the wall.
func _pow_edge_section(p: Vector2, half_width: float) -> PackedVector3Array:
	var side := Vector2(-0.55, -0.84) * half_width
	var a := p + side
	var b := p - side
	var ya: float = map.terrain_height(a.x, a.y)
	var yb: float = map.terrain_height(b.x, b.y)
	var bottom := minf(ya, yb) - 0.42
	var top := maxf(ya, yb) + 0.74
	return PackedVector3Array([
		Vector3(a.x, bottom, a.y), Vector3(a.x, top, a.y),
		Vector3(b.x, bottom, b.y), Vector3(b.x, top, b.y),
	])


## The station block over the tunnel's mouth, the pier between its two mouths and the stair from
## the platform into the pier (POW_MOUTH_*). Drawn in front of map_builder's headwall (its face
## on the cut line), after _pow_upper (_g is the pavilion's floor).
func _pow_portal() -> void:
	_o = POW_MOUTH_O
	_a = POW_MOUTH_LAT
	_b = Vector2(_a.y, -_a.x)   # out of the tunnel, east
	var rail: float = map.terrain_height(_w(-5.0, 4.0).x, _w(-5.0, 4.0).y)
	var top: float = maxf(_g + 0.6, rail + POW_MOUTH_H + 3.0)
	var lo := POW_MOUTH_SPAN.x
	var hi := POW_MOUTH_SPAN.y
	var mid := (lo + hi) * 0.5
	var half := (hi - lo) * 0.5
	var band: float = rail + POW_MOUTH_H
	# The block over the mouths: cladding, a dark ribbon of windows, a cornice.
	_lbox(mid, 0.6, half, 0.6, band, top, POW_CLAD, M_STONE, POW_GREY)
	var win: float = band + (top - band) * 0.35
	var n := maxi(4, roundi((hi - lo) / 2.2))
	for k in n:
		var u := lo + 0.6 + (hi - lo - 1.2) * (k + 0.5) / n
		_lbox(u, 1.22, (hi - lo - 1.2) / n * 0.5 - 0.12, 0.03, win, win + 1.3, POW_DARK, M_STONE)
	_lbox(mid, 0.7, half + 0.1, 0.7, top - 0.3, top, POW_GREY.lightened(0.15), M_STONE)
	_lbox(mid, 0.65, half + 0.05, 0.65, band - 0.35, band, POW_GREY, M_STONE)
	# The blue station boards under the block, one over each mouth.
	for u: float in [(lo + POW_MOUTH_PIER.x) * 0.5, (POW_MOUTH_PIER.y + hi) * 0.5]:
		_lbox(u, 1.25, 1.4, 0.05, band - 0.7, band, POW_SIGN, M_STONE)
		_lbox(u, 1.31, 1.2, 0.02, band - 0.55, band - 0.2, POW_WHITE, M_STONE)
	# The pier between the mouths, its doorway at the stair's head.
	var pm := (POW_MOUTH_PIER.x + POW_MOUTH_PIER.y) * 0.5
	var ph := (POW_MOUTH_PIER.y - POW_MOUTH_PIER.x) * 0.5
	_lbox(pm, 0.6, ph, 0.6, rail - 0.3, band, POW_CLAD.darkened(0.05), M_STONE)
	var deck: float = rail + 0.9          # the platform's top
	var head: float = rail + 3.6          # the stair's head, the doorway's sill
	_lbox(pm, 1.22, 1.0, 0.03, head, head + 2.4, POW_DARK, M_STONE)
	# The stair down the platform to the pier.
	var steps := 9
	var run := 0.75
	for k in steps:
		var y: float = deck + (head - deck) * (k + 1) / steps
		var o := 1.2 + (steps - 1 - k) * run
		_lbox(pm, o + run * 0.5, 1.0, run * 0.5, deck, y, POW_GRANITE.darkened(0.08 if k % 2 == 0 else 0.0), M_STONE)
	# A pair of bars on the front and underside of the lip above the stair landing.
	_mode = M_LAMP
	for u: float in [pm - 0.52, pm + 0.52]:
		_soffit(_rect(u, 1.28, 0.41, 0.07), band - 0.41, POW_CUT_LIGHT)
		_wall(_w(u - 0.41, 1.36), _w(u + 0.41, 1.36), band - 0.41, band - 0.26, _b, POW_CUT_LIGHT)
	_mode = M_STONE


func _pow_upper(full: Array) -> void:
	var g := _pow_set_frame(full)
	var hu: float = full[3]
	var hv: float = full[4]
	var none := Color(0, 0, 0, 0)
	# The base down to the ground on the escarpment's falling side: grey granite (F's street photo,
	# 2026-11-13: the glass hall stands on a granite plinth; the glazed base read as the tracks
	# running into a glass wall).
	_lbox(0.0, 0.0, hu, hv, g - 6.0, g, POW_GRANITE, M_STONE, POW_GREY.lightened(0.2))
	# The flat-roofed block along the east side (ticket office): grey walls, dark membrane, vents.
	var east := -_pow_west
	var sideways := absf(east.x) > 0.5
	var bu := east.x * (hu - POW_BLOCK * 0.5)
	var bv := east.y * (hv - POW_BLOCK * 0.5)
	var bhu := POW_BLOCK * 0.5 if sideways else hu - 0.6
	var bhv := hv - 0.6 if sideways else POW_BLOCK * 0.5
	_lbox(bu, bv, bhu, bhv, g, g + POW_BLOCK_H, POW_CLAD, M_STONE, POW_ROOF_TOP.darkened(0.15))
	for k: float in [-0.3, 0.2]:
		_lbox(bu + (0.0 if sideways else bhu * k), bv + (bhv * k if sideways else 0.0), 0.45, 0.45,
				g + POW_BLOCK_H, g + POW_BLOCK_H + 0.55, POW_GREY, M_STONE)
	var f := pow_roof_frame(full)
	g = _pow_set_frame(f)
	hu = f[3]
	hv = f[4]
	var hall := _pow_hall(f)
	# The pale stone wall the north and south glass stands on (its wedge closes to the east).
	for i: int in [0, 1, 2, 3]:
		var a := hall[i]
		var b := hall[(i + 1) % 4]
		var o := _out(hall, a, b)
		if absf(o.y) > 0.7:
			_wall(a + o * 0.04, b + o * 0.04, g, g + POW_SILL, o, POW_STONE_PALE)
	# The glass: one pane per cell of the light grid, lit whole (M_PANE, rank 0: on whenever
	# the city's lights are), between slender dark mullions and a transom over the doors.
	for pane: Dictionary in pow_panes(f, g):
		var q: PackedVector3Array = pane["quad"]
		var n: Vector3 = pane["normal"]
		# The day glass with its sky in it; after dusk the room is drawn just in front of it.
		_mode = M_PAVILION + 0.75
		var h0 := q[3].y - q[0].y
		var h1 := q[2].y - q[1].y
		_quad(q[0], q[1], q[2], q[3], n, POW_GLASS, Vector2(0.0, 0.0), Vector2(POW_PANE_W, 0.0),
				Vector2(POW_PANE_W, h1), Vector2(0.0, h0), maxf(h0, h1))
		_pow_room(pane)
		_mode = M_STONE
		var t := (q[1] - q[0]).normalized()
		var out := n * 0.13
		var frame := n * 0.16       # mullions stand proud of the sill and the transom
		if pane["row"] == 0:
			var up0 := Vector3(0.0, q[3].y - q[0].y, 0.0)
			_pow_bar(q[0] + frame, q[0] + up0 + frame, t, 0.045, n, POW_DARK)
			if pane["last"]:
				_pow_bar(q[1] + frame, q[1] + up0 + frame, t, 0.045, n, POW_DARK)
			if pane["door"]:
				for e: Vector3 in [q[0].lerp(q[1], 0.08), q[0].lerp(q[1], 0.5), q[0].lerp(q[1], 0.92)]:
					_pow_bar(e + out * 1.255, e + up0 + out * 1.255, t, 0.05, n, POW_WHITE)
				_quad(q[3] + out * 1.25, q[2] + out * 1.25, q[2] + out * 1.25 + Vector3.UP * 0.12, q[3] + out * 1.25 + Vector3.UP * 0.12, n, POW_WHITE)
			else:
				# The pale sill the panes stand on.
				_quad(q[0] + out, q[1] + out, q[1] + out + Vector3.UP * 0.22, q[0] + out + Vector3.UP * 0.22, n, POW_WHITE.darkened(0.12))
			_quad(q[3] + out, q[2] + out, q[2] + out + Vector3.UP * 0.1, q[3] + out + Vector3.UP * 0.1, n, POW_DARK)
		else:
			_pow_bar(q[0] + frame, q[3] + frame, t, 0.045, n, POW_DARK)
			if pane["last"]:
				_pow_bar(q[1] + frame, q[2] + frame, t, 0.045, n, POW_DARK)
	# The roof: a grid over the hypar, dark membrane on top, pale under.
	var n := POW_GRID
	for j in n:
		for i in n:
			var u0 := -hu + 2.0 * hu * i / n
			var u1 := -hu + 2.0 * hu * (i + 1) / n
			var v0 := -hv + 2.0 * hv * j / n
			var v1 := -hv + 2.0 * hv * (j + 1) / n
			var pts := [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]
			var top: Array[Vector3] = []
			for l: Vector2 in pts:
				var w := _w(l.x, l.y)
				top.append(Vector3(w.x, g + _pow_roof(l.x, l.y, hu, hv), w.y))
			var nt := (top[1] - top[0]).cross(top[3] - top[0]).normalized()
			if nt.y < 0.0:
				nt = -nt
			_mode = M_STONE
			_quad(top[0], top[1], top[2], top[3], nt, POW_ROOF_TOP)
			var dn := Vector3(0.0, -0.18, 0.0)
			var keep := _no_roof
			_no_roof = true
			_quad(top[0] + dn, top[1] + dn, top[2] + dn, top[3] + dn, -nt, POW_UNDER.darkened(0.08))
			_no_roof = keep
	# The thin red-brown edge band round all four sides, following the roof.
	for side in 4:
		var line: Array[Vector3] = []
		for k in 13:
			var s := -1.0 + 2.0 * k / 12.0
			var u: float = s * hu if side < 2 else (hu + 0.05) * (1.0 if side == 2 else -1.0)
			var v: float = (hv + 0.05) * (-1.0 if side == 0 else 1.0) if side < 2 else s * hv
			var w := _w(u, v)
			line.append(Vector3(w.x, g + _pow_roof(u, v, hu, hv) - 0.1, w.y))
		var across := _b if side < 2 else _a
		_pow_rib(line, Vector3(across.x, 0.0, across.y), POW_FASCIA_R, POW_FASCIA)
	# The white downlights tucked under the eaves (night photos 2020-06-22).
	_mode = M_LAMP
	for lamp: Dictionary in pow_downlights(f, g):
		var at: Vector3 = lamp["pos"]
		var p := Vector2(at.x, at.z)
		_soffit(_square(p, 0.16), at.y, POW_HALL_LAMP)
		var out: Vector2 = lamp["out"]
		var side2 := Vector2(-out.y, out.x) * 0.16
		_wall(p + out * 0.16 - side2, p + out * 0.16 + side2, at.y, at.y + 0.12, out, POW_HALL_LAMP)
	_mode = M_STONE
	_pow_names(f, g)
	var whole := PackedVector2Array()
	_pow_set_frame(full)
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		whole.append(_w(c.x * (float(full[3]) - POW_INSET), c.y * (float(full[4]) - POW_INSET)))
	_collide_span(whole, g - 6.0, g + 4.0)


## Every light of the station as data, for a film that plays them one by one: "panes"
## (`pow_panes`), "downlights" (`pow_downlights`) and "platforms" (one `pow_platform_lamps` list
## a platform). `site` is the "powisle" entry of `sites`; the same order on every run.
func powisle_lights(site: Dictionary) -> Dictionary:
	var f := pow_roof_frame(site["frame"])
	var g := _pow_set_frame(f)
	var platforms: Array = []
	for plat: Array in site.get("platforms", []):
		platforms.append(pow_platform_lamps(plat))
	return {"panes": pow_panes(f, g), "downlights": pow_downlights(f, g), "platforms": platforms}


## What the hall shows after dusk, pane by pane (the interior photo: a lit ceiling, yellow
## timetable stands, a green counter, people waiting): night-only surfaces a few centimetres
## in front of the day glass, so the room reads deep instead of one flat yellow sheet.
func _pow_room(pane: Dictionary) -> void:
	var q: PackedVector3Array = pane["quad"]
	var n: Vector3 = pane["normal"]
	var seed: int = pane["side"] * 37 + pane["col"] * 11 + pane["row"] * 5
	var lit := 0.72 + 0.42 * fposmod(seed * 0.6180339, 1.0)     # one brightness a pane
	if pane["face"] == "E":
		lit *= 0.24      # the narrow strip over the east block stays quiet
	_mode = M_LAMP + POW_NIGHT_ONLY
	# A fade in steps from the floor to the lit ceiling, in metres over the hall's floor.
	var base: float = q[0].y - _g
	for step: Array in POW_FADE:
		var lo: float = maxf(float(step[0]) - base, 0.0)
		var hi: float = float(step[1]) - base
		if hi > lo:
			_pow_band(q, n, 0.0, 1.0, lo, hi, (step[2] as Color) * lit)
	# The ceiling's long strip light, one line across the panes.
	var line := POW_STRIP_Y - base
	if line >= 0.0 and pane["row"] == 1:
		_pow_band(q, n, 0.0, 1.0, line, line + 0.09, POW_ROOM_STRIP, 0.03)
	if pane["row"] != 0:
		return
	if (int(pane["col"]) + 4) % 9 < 3:
		# The timetable wall far back: one long ochre band over three panes.
		_pow_band(q, n, 0.0, 1.0, maxf(1.15 - base, 0.0), 1.65 - base, POW_ROOM_BOARD * lit, 0.03)
	if seed % 9 == 4:
		_pow_band(q, n, 0.05, 0.95, 0.0, 1.0 - base, POW_ROOM_COUNTER * lit, 0.06)
	elif seed % 7 == 0:
		var u := 0.25 + 0.4 * fposmod(seed * 0.37, 1.0)
		var tall := 1.55 + 0.3 * fposmod(seed * 0.73, 1.0) - base
		_pow_band(q, n, u, u + 0.2, 0.0, tall - 0.34, POW_ROOM_SHADE, 0.065)
		_pow_band(q, n, u + 0.05, u + 0.16, tall - 0.3, tall, POW_ROOM_SHADE, 0.065)


## Part of a pane: `u0`..`u1` across it, `y0`..`y1` metres over its foot, cut by its sloped top.
func _pow_band(q: PackedVector3Array, n: Vector3, u0: float, u1: float, y0: float, y1: float,
		col: Color, proud := 0.0) -> void:
	var out := n * (POW_ROOM_PROUD + proud)
	var foot := q[0].y
	var l := q[0].lerp(q[1], u0)
	var r := q[0].lerp(q[1], u1)
	var tl := q[3].lerp(q[2], u0).y - foot
	var tr := q[3].lerp(q[2], u1).y - foot
	if y0 >= maxf(tl, tr):
		return
	var up := Vector3.UP
	var lo_l := l + up * minf(y0, tl) + out
	var lo_r := r + up * minf(y0, tr) + out
	var hi_r := r + up * minf(y1, tr) + out
	var hi_l := l + up * minf(y1, tl) + out
	# Under a sloped top one side may close up to a point: a triangle there, not a flat quad.
	if hi_l.y - lo_l.y < 0.005:
		_tri(lo_l, lo_r, hi_r, n, col, NO_UV, NO_UV, NO_UV, -1.0)
	elif hi_r.y - lo_r.y < 0.005:
		_tri(lo_l, lo_r, hi_l, n, col, NO_UV, NO_UV, NO_UV, -1.0)
	else:
		_quad(lo_l, lo_r, hi_r, hi_l, n, col)


## The part of the outline under the curved roof: all but the flat block on its east side.
func pow_roof_frame(f: Array) -> Array:
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var along_a := absf(a.x) > absf(b.x)
	var axis := a if along_a else b
	var west := axis if axis.x < 0.0 else -axis
	var cut := POW_BLOCK * 0.5
	return [(f[0] as Vector2) + west * cut, a, b, float(f[3]) - (cut if along_a else 0.0),
			float(f[4]) - (0.0 if along_a else cut)]


## The frame's origin and axes, the entrance side, and the floor height: what
## the model and the light grid both start from.
func _pow_set_frame(f: Array) -> float:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	# The entrance faces west, onto the forecourt (Street View and the Commons photo).
	_pow_west = Vector2.RIGHT
	var west := INF
	for d: Array in [[_a, Vector2(1, 0)], [-_a, Vector2(-1, 0)], [_b, Vector2(0, 1)], [-_b, Vector2(0, -1)]]:
		if (d[0] as Vector2).x < west:
			west = (d[0] as Vector2).x
			_pow_west = d[1]
	# The floor: the Aleje level (the highest ground under the outline).
	var g := -INF
	for k in range(-2, 3):
		for m in range(-2, 3):
			var p := _w(hu * k * 0.5, hv * m * 0.5)
			g = maxf(g, map.terrain_height(p.x, p.y))
	_g = g
	return g


## The glass hall's plan, set back under the roof.
func _pow_hall(f: Array) -> PackedVector2Array:
	var iu: float = f[3] - POW_INSET
	var iv: float = f[4] - POW_INSET
	return PackedVector2Array([_w(-iu, -iv), _w(iu, -iv), _w(iu, iv), _w(-iu, iv)])


## The hall's windows as data, in a fixed order (side, column, row): `quad` (bottom left, bottom
## right, top right, top left), `normal`, `face` ("N", "E", "S" or "W"), `door`. Row 0 is the
## door row, row 1 the clerestory under the roof. Call after `_pow_set_frame`.
func pow_panes(f: Array, g: float) -> Array[Dictionary]:
	var out_list: Array[Dictionary] = []
	var hu: float = f[3]
	var hv: float = f[4]
	var iu := hu - POW_INSET
	var iv := hv - POW_INSET
	var corners := [Vector2(-iu, -iv), Vector2(iu, -iv), Vector2(iu, iv), Vector2(-iu, iv)]
	var hall := _pow_hall(f)
	for i in 4:
		var c0: Vector2 = corners[i]
		var c1: Vector2 = corners[(i + 1) % 4]
		var a := hall[i]
		var b := hall[(i + 1) % 4]
		var o := _out(hall, a, b)
		var nrm := Vector3(o.x, 0.0, o.y)
		var mid := (c0 + c1) * 0.5
		var entrance := mid.normalized().dot(_pow_west) > 0.9
		var cols := maxi(2, roundi(a.distance_to(b) / POW_PANE_W))
		var doors: Array[int] = []
		if entrance:
			for t: float in POW_DOORS:
				doors.append(int(t * cols))
		for k in cols:
			var l0: Vector2 = c0.lerp(c1, float(k) / cols)
			var l1: Vector2 = c0.lerp(c1, float(k + 1) / cols)
			var p0 := a.lerp(b, float(k) / cols)
			var p1 := a.lerp(b, float(k + 1) / cols)
			var t0 := g + _pow_roof(l0.x, l0.y, hu, hv) - 0.2
			var t1 := g + _pow_roof(l1.x, l1.y, hu, hv) - 0.2
			var face := _pow_compass(o)
			var foot := POW_BLOCK_H if face == "E" else (POW_SILL if face == "N" or face == "S" else 0.0)
			for row in 2:
				if face == "E" and row == 0:
					continue
				var y0 := g + (foot if row == 0 else maxf(POW_DOOR_H + 0.1, foot))
				var h0 := minf(g + POW_DOOR_H, t0) if row == 0 else t0
				var h1 := minf(g + POW_DOOR_H, t1) if row == 0 else t1
				if maxf(h0, h1) - y0 < 0.25:
					continue
				out_list.append({"side": i, "col": k, "row": row, "door": row == 0 and doors.has(k),
						"face": face, "normal": nrm, "last": k == cols - 1,
						"quad": PackedVector3Array([Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y),
								Vector3(p1.x, maxf(h1, y0), p1.y), Vector3(p0.x, maxf(h0, y0), p0.y)])})
	return out_list


func _pow_compass(o: Vector2) -> String:
	if absf(o.x) > absf(o.y):
		return "E" if o.x > 0.0 else "W"
	return "S" if o.y > 0.0 else "N"


## The soffit downlights as data: `pos`, `out`, `side`, `col`, in the panes' side order.
func pow_downlights(f: Array, g: float) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var hu: float = f[3]
	var hv: float = f[4]
	var iu := hu - 0.7
	var iv := hv - 0.7
	var corners := [Vector2(-iu, -iv), Vector2(iu, -iv), Vector2(iu, iv), Vector2(-iu, iv)]
	for i in 4:
		var c0: Vector2 = corners[i]
		var c1: Vector2 = corners[(i + 1) % 4]
		var mid := (c0 + c1) * 0.5
		var out := _a * signf(mid.x) if absf(mid.x) > absf(mid.y) else _b * signf(mid.y)
		if out.x > 0.7:
			continue    # no eave on the east: the roof sits on the flat block there
		var cols := maxi(2, roundi(c0.distance_to(c1) / POW_DOWNLIGHT_STEP))
		for k in cols:
			var l := c0.lerp(c1, (k + 0.5) / cols)
			var w := _w(l.x, l.y)
			list.append({"side": i, "col": k, "out": out,
					"pos": Vector3(w.x, g + _pow_roof(l.x, l.y, hu, hv) - 0.34, w.y)})
	return list


## The station's name: over the doors on the entrance side as in the photos (with the blue
## hexagon board on its post), and on the side the game's camera sees.
func _pow_names(f: Array, g: float) -> void:
	var iu: float = f[3] - POW_INSET
	var iv: float = f[4] - POW_INSET
	var seen := -2.0
	var camera := Vector2.ZERO
	var reach := 0.0
	var entrance := Vector2.ZERO
	var deep := 0.0
	for d: Array in [[_a, iu, Vector2(1, 0)], [-_a, iu, Vector2(-1, 0)], [_b, iv, Vector2(0, 1)], [-_b, iv, Vector2(0, -1)]]:
		var dir: Vector2 = d[0]
		if dir.dot(BEHIND_FACE) > seen:
			seen = dir.dot(BEHIND_FACE)
			camera = dir
			reach = d[1]
		if d[2] == _pow_west:
			entrance = dir
			deep = d[1]
	for face: Array in [[camera, reach], [entrance, deep]]:
		var out: Vector2 = face[0]
		var along := Vector2(-out.y, out.x)
		var k := 0.36
		var shift := Vector2.ZERO
		if out != entrance:
			# Westward on the camera's face, so the gate tower does not cut the name.
			shift = entrance * (2.0 * (iu if absf(out.dot(_a)) < 0.5 else iv) * POW_SIGN_SHIFT)
		for word: Array in [["WARSZAWA", 1.0], ["POWIŚLE", -1.0]]:
			var w: String = word[0]
			var at := _o + shift + out * (float(face[1]) + 0.25) + along * (float(word[1]) * (Neon.length_of(w) * k * 0.5 + 0.3))
			signs.append([w, Vector3(at.x, g + 2.75, at.y), Vector3(out.x, 0.0, out.y), k, POW_BLUE])
	# The blue hexagon board at the left of the entrance letters.
	var side := Vector2(-entrance.y, entrance.x)
	var span := (Neon.length_of("WARSZAWA") * 0.36 + 1.6)
	var c := _o + entrance * (deep + 0.3) + side * span
	var mid3 := Vector3(c.x, g + 2.95, c.y)
	var s3 := Vector3(side.x, 0.0, side.y)
	var n3 := Vector3(entrance.x, 0.0, entrance.y)
	_mode = M_STONE
	var hex: Array[Vector3] = [s3 * -0.85, s3 * -0.5 + Vector3.UP * 0.42, s3 * 0.5 + Vector3.UP * 0.42,
			s3 * 0.85, s3 * 0.5 + Vector3.DOWN * 0.42, s3 * -0.5 + Vector3.DOWN * 0.42]
	_quad(mid3 + hex[0], mid3 + hex[1], mid3 + hex[2], mid3 + hex[3], n3, POW_SIGN)
	_quad(mid3 + hex[0], mid3 + hex[3], mid3 + hex[4], mid3 + hex[5], n3, POW_SIGN)
	_pow_bar(Vector3(c.x, g, c.y), Vector3(c.x, g + 2.55, c.y), s3, 0.05, n3, POW_GREY)


## A flat bar from `a` to `b`, `half` wide across `t`, facing `n`.
func _pow_bar(a: Vector3, b: Vector3, t: Vector3, half: float, n: Vector3, col: Color) -> void:
	var d := t * half
	_quad(a - d, a + d, b + d, b - d, n, col)


## A rib swept along `line`: square section 2r, `side` the horizontal axis across it.
func _pow_rib(line: Array[Vector3], side: Vector3, r: float, col: Color) -> void:
	_mode = M_STONE
	var ring: Array = []
	for k in line.size():
		var t := (line[mini(k + 1, line.size() - 1)] - line[maxi(k - 1, 0)]).normalized()
		var up := side.cross(t).normalized()
		if up.y < 0.0:
			up = -up
		ring.append([line[k] + up * r + side * r, line[k] + up * r - side * r, line[k] - up * r - side * r, line[k] - up * r + side * r])
	for k in line.size() - 1:
		var a: Array = ring[k]
		var b: Array = ring[k + 1]
		for f in 4:
			var p0: Vector3 = a[f]
			var p1: Vector3 = a[(f + 1) % 4]
			var q1: Vector3 = b[(f + 1) % 4]
			var q0: Vector3 = b[f]
			var mid := (p0 + p1 + q0 + q1) * 0.25 - (line[k] + line[k + 1]) * 0.5
			_quad(p0, p1, q1, q0, mid.normalized(), col)


## The round pavilion (Klubokawiarnia "Warszawa Powiśle", Romanowicz & Szymaniak 1963), remodelled
## from 3D Tiles, Mapillary, Street View and F's photos (2026-12-11): true OSM circle r 8.6 m at
## (401.3, -8.8), smooth weathered grey roof dish with pale metal rim coping and rooftop core,
## razor-thin white knife edge and curved bright white soffit with rim pin-lights, NW concrete
## embankment canopy wing and staircase, glazed drum with dark mullions, mid-transom, brushed
## aluminium double door, warm interior bar glow, posters and A-frame boards, two-tone 3D vector
## channel letters WARSZAWA POWIŚLE on the SE rim, terrace festoons, fluted concrete planters,
## wooden bench-planters, bollards, bike hoops, club umbrellas, café tables and jazz stage.
func _pow_lower() -> void:
	var c := POW_LOW_C
	var g := powisle_floor(map)
	_g = g
	var none := Color(0, 0, 0, 0)
	var drum := _pow_ring(c, POW_DRUM_R)
	var rim := _pow_ring(c, POW_LOW_R)
	# Solid low granite kickplate grounding the drum cleanly into the paving and rising NW bank.
	_prism(_pow_ring(c, POW_DRUM_R + 0.08), g - 0.6, g + 0.24, Color("#34373c"), Color("#4b4d50"), M_STONE, M_STONE)
	# Glazed bar drum (M_PAVILION glows warm amber at dusk and night) with slender dark steel
	# mullions, mid-height horizontal transom bar and top fascia meeting the white soffit.
	_prism(drum, g + 0.24, g + POW_DRUM_H, POW_GLASS, none, M_PAVILION)
	_mullions(drum, g + 0.24, g + POW_DRUM_H, 1.38, 0.045, POW_DARK)
	_prism(_pow_ring(c, POW_DRUM_R + 0.05), g + 2.24, g + 2.34, POW_DARK, none, M_STONE)
	_prism(_pow_ring(c, POW_DRUM_R + 0.06), g + POW_DRUM_H - 0.26, g + POW_DRUM_H, POW_DARK, none, M_STONE)
	# Warm interior pendant bar lights spaced cleanly inside the front/east upper glazing bays
	# (dusk_saucer.png, night_aerial.png) — reads as real hanging bar lamps by day and glows warm at night.
	_mode = M_LAMP
	for k in range(-3, 13):
		var a := deg_to_rad(float(k) * 12.0)
		var d := Vector2.from_angle(a)
		var p := c + d * (POW_DRUM_R + 0.03)
		var e := Vector2(-d.y, d.x) * 0.11
		_quad(Vector3(p.x - e.x, g + 2.52, p.y - e.y), Vector3(p.x + e.x, g + 2.52, p.y + e.y),
				Vector3(p.x + e.x, g + 2.74, p.y + e.y), Vector3(p.x - e.x, g + 2.74, p.y - e.y),
				Vector3(d.x, 0.0, d.y), POW_BAR_GLOW)
	# The saucer's top: smooth 4-ring weathered dark-grey roofing dish (no radial spokes; top_crop.png)
	# bordered by a crisp pale metal coping lip around the perimeter.
	var top_y := g + POW_RIM
	var rings := [0.0, 0.22, 0.55, 0.84, 0.965]
	var tones := [0.16, 0.10, 0.04, 0.0]
	_mode = M_STONE
	for r in range(rings.size() - 1):
		var r0: float = rings[r]
		var r1: float = rings[r + 1]
		var y0 := top_y - POW_DISH * (1.0 - r0 * r0)
		var y1 := top_y - POW_DISH * (1.0 - r1 * r1)
		var col := POW_TOP.darkened(float(tones[r]))
		for k in POW_SIDES:
			var a0 := Vector2.from_angle(TAU * k / POW_SIDES)
			var a1 := Vector2.from_angle(TAU * (k + 1) / POW_SIDES)
			var p00 := c + a0 * r0 * POW_LOW_R
			var p01 := c + a1 * r0 * POW_LOW_R
			var p10 := c + a0 * r1 * POW_LOW_R
			var p11 := c + a1 * r1 * POW_LOW_R
			var q: Array[Vector3] = [Vector3(p00.x, y0, p00.y), Vector3(p10.x, y1, p10.y),
					Vector3(p11.x, y1, p11.y), Vector3(p01.x, y0, p01.y)]
			var nt := (q[1] - q[0]).cross(q[3] - q[0])
			if nt.length_squared() < 1e-6:
				nt = (q[2] - q[0]).cross(q[1] - q[0])
			nt = nt.normalized()
			if nt.y < 0.0:
				nt = -nt
			if r0 == 0.0:
				_tri(q[0], q[1], q[2], nt, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			else:
				_quad(q[0], q[1], q[2], q[3], nt, col)
	# Crisp pale silver-white metal coping ring around the outer 0.30 m of the dish (top_crop.png).
	var rim_in := 0.965
	var y_in := top_y - POW_DISH * (1.0 - rim_in * rim_in)
	for k in POW_SIDES:
		var a0 := Vector2.from_angle(TAU * k / POW_SIDES)
		var a1 := Vector2.from_angle(TAU * (k + 1) / POW_SIDES)
		var i0 := c + a0 * (rim_in * POW_LOW_R)
		var i1 := c + a1 * (rim_in * POW_LOW_R)
		var o0 := c + a0 * POW_LOW_R
		var o1 := c + a1 * POW_LOW_R
		_quad(Vector3(i0.x, y_in, i0.y), Vector3(o0.x, top_y, o0.y),
				Vector3(o1.x, top_y, o1.y), Vector3(i1.x, y_in, i1.y), Vector3.UP, POW_COPING)
	# Central recessed rainwater drain and compact weathered rooftop ventilation cluster (top_crop.png, h315_crop.png).
	var dy := top_y - POW_DISH + 0.035
	var drain := PackedVector2Array()
	for k in 12:
		drain.append(c + Vector2.from_angle(TAU * k / 12.0) * POW_DRAIN_R)
	for k in 12:
		var a := drain[k]
		var b := drain[(k + 1) % 12]
		_tri(Vector3(c.x, dy, c.y), Vector3(a.x, dy, a.y), Vector3(b.x, dy, b.y), Vector3.UP, Color("#3a3b3e"),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	var nw := Vector2(-0.72, -0.69).normalized()
	var sw := Vector2(-nw.y, nw.x)
	_pow_box(c + nw * 1.45, nw, 0.65, 0.52, dy - 0.05, dy + 0.56, Color("#5a5c60"), Color("#727478"))
	_pow_box(c + nw * 0.70 + sw * 0.78, nw, 0.28, 0.28, dy - 0.05, dy + 0.44, Color("#84868a"), Color("#9a9c9f"))
	_pow_box(c + nw * 2.25 - sw * 0.45, nw, 0.24, 0.34, dy + 0.04, dy + 0.48, Color("#66686c"), Color("#7e8084"))
	# Razor-thin white modernist knife edge + subtle dark drip shadow strip underneath.
	_prism(rim, top_y - POW_EDGE, top_y, POW_COPING, none, M_STONE)
	# Curved bright white soffit rising smoothly in 4 bands from the drum top to the knife edge.
	var keep := _no_roof
	_no_roof = true
	var under := [[POW_DRUM_R, g + POW_DRUM_H]]
	for t: float in [0.25, 0.55, 0.82, 1.0]:
		under.append([lerpf(POW_DRUM_R, POW_LOW_R, t),
				g + POW_DRUM_H + (top_y - POW_EDGE - g - POW_DRUM_H) * (1.0 - (1.0 - t) * (1.0 - t))])
	for j in under.size() - 1:
		var ra: float = under[j][0]
		var ya: float = under[j][1]
		var rb: float = under[j + 1][0]
		var yb: float = under[j + 1][1]
		var soffit_col := POW_UNDER.darkened(0.11 - 0.03 * j)
		for k in POW_SIDES:
			var d0 := Vector2.from_angle(TAU * k / POW_SIDES)
			var d1 := Vector2.from_angle(TAU * (k + 1) / POW_SIDES)
			var a := c + d0 * rb
			var b := c + d1 * rb
			var a2 := c + d0 * ra
			var b2 := c + d1 * ra
			var mid := (d0 + d1).normalized()
			var nrm := Vector3(mid.x * (yb - ya), -(rb - ra), mid.y * (yb - ya)).normalized()
			_quad(Vector3(a.x, yb, a.y), Vector3(b.x, yb, b.y), Vector3(b2.x, ya, b2.y), Vector3(a2.x, ya, a2.y), nrm, soffit_col)
	_pow_wing(c, g, top_y)
	_pow_downlights(g, top_y)
	_pow_front(c, g)
	_pow_letters(top_y)
	_pow_bulbs(top_y - POW_EDGE)
	var plan := powisle_jazz_plan()
	if powisle_reel_terrace:
		var index: Dictionary = map.index_data
		var seating := PowisleTerrace.new(index if not index.is_empty() else map.data).seats()
		plan["tables"] = seating["tables"]
		plan["seats"] = seating["seats"]
		plan["chairs"] = []  # the reel places the occupied orange folding chairs.
	_pow_terrace(plan, g)
	_pow_stage(plan, g)
	_pow_garden(c, g)
	_no_roof = keep
	_collide(drum)
	_collide(plan["stage"])


## Rear NW embankment canopy wing and stepped concrete staircase connecting the saucer to the
## railway embankment (top_crop.png, h315_crop.png, night_aerial.png, sv5): a slender cantilevered
## concrete slab over a recessed dark service/stair core (keeping the saucer's UFO silhouette clean
## and light) with the stepped concrete flight and dark railing climbing its SW flank.
func _pow_wing(c: Vector2, g: float, top_y: float) -> void:
	var nw := Vector2(-0.72, -0.69).normalized()
	var side := Vector2(-nw.y, nw.x)   # +side = SW (stair side visible in sv5), -side = NE
	var roof_lo := top_y - 0.26
	# Slender cantilevered concrete canopy slab tucked cleanly beneath the saucer's NW rim and
	# extending out into the rising railway embankment (zero poke-through into the concave dish).
	var p0 := c + nw * 7.8 - side * 3.1
	var p1 := c + nw * 7.8 + side * 3.1
	var p2 := c + nw * 11.2 + side * 2.35
	var p3 := c + nw * 11.2 - side * 2.35
	var wing := PackedVector2Array([p0, p1, p2, p3])
	if Geometry2D.is_polygon_clockwise(wing):
		wing.reverse()
	var slab_bot := roof_lo - 0.36
	_prism(wing, slab_bot, roof_lo, POW_COPING.darkened(0.08), Color("#8c8d89"), M_STONE, M_STONE)
	_soffit(wing, slab_bot, POW_UNDER.darkened(0.16))
	# Recessed dark-grey concrete service/stair enclosure tucked cleanly underneath the canopy slab.
	var y_back: float = map.terrain_height((p2.x + p3.x) * 0.5, (p2.y + p3.y) * 0.5)
	_pow_box(c + nw * 8.4, nw, 2.2, 1.85, minf(g, y_back) - 0.6, slab_bot + 0.02, Color("#56585c"), Color("#56585c"))
	# Subtle low architectural stair-landing skylight curb back on the wing (behind the saucer rim; night_aerial.png).
	var hc := c + nw * 9.6
	_pow_box(hc, nw, 0.90, 1.40, roof_lo, roof_lo + 0.52, Color("#737579"), Color("#84868a"))
	_pow_box(hc - nw * 0.92, -nw, 0.025, 0.92, roof_lo + 0.09, roof_lo + 0.40, POW_BAR_GLOW, POW_BAR_GLOW, M_LAMP)
	# Stepped concrete embankment stair flight along the SW flank of the wing (visible on left of sv5).
	var stair_o := c + nw * 5.0 + side * 3.25
	var steps := 9
	var run := 0.65
	var stair_hw := 0.80
	var y_start := g + 0.15
	var y_end: float = maxf(y_start + 2.4, map.terrain_height((stair_o + nw * (steps * run)).x, (stair_o + nw * (steps * run)).y) + 0.15)
	for k in steps:
		var sp := stair_o + nw * ((float(k) + 0.5) * run)
		var sy := lerpf(y_start, y_end, float(k + 1) / float(steps))
		var base_y: float = minf(g, map.terrain_height(sp.x, sp.y)) - 0.5
		_pow_box(sp, nw, run * 0.52, stair_hw, base_y, sy, Color("#9a9a95"), Color("#b2b1ab") if k % 2 == 0 else Color("#a6a59f"))
	# Dark steel handrail along the outer SW stair edge (sv5).
	var r0 := stair_o + side * (stair_hw + 0.10)
	var r1 := stair_o + nw * (steps * run) + side * (stair_hw + 0.10)
	_beam(Vector3(r0.x, y_start + 0.92, r0.y), Vector3(r1.x, y_end + 0.92, r1.y), 0.055, POW_DARK, false)
	for k in [0, 3, 6, 9]:
		var t := float(k) / float(steps)
		var rp := r0.lerp(r1, t)
		var ry := lerpf(y_start, y_end, t)
		_beam(Vector3(rp.x, ry - 0.1, rp.y), Vector3(rp.x, ry + 0.92, rp.y), 0.045, POW_DARK, false)


## Pin-spots tucked cleanly inside the saucer's outer white lip (dusk_saucer.png) plus an inner
## ring of warm recessed downlights over the covered walkway around the drum.
func _pow_downlights(g: float, top_y: float) -> void:
	var c := POW_LOW_C
	var rise := top_y - POW_EDGE - g - POW_DRUM_H
	_mode = M_LAMP
	for ring: Array in [[0.38, 14, 0.11], [0.92, 28, 0.075]]:
		var t: float = ring[0]
		var n: int = ring[1]
		var h: float = ring[2]
		var r := lerpf(POW_DRUM_R, POW_LOW_R, t)
		var y := g + POW_DRUM_H + rise * (1.0 - (1.0 - t) * (1.0 - t)) - 0.04
		for k in n:
			var p := c + Vector2.from_angle(TAU * (k + 0.5) / n) * r
			_quad(Vector3(p.x - h, y, p.y + h), Vector3(p.x + h, y, p.y + h), Vector3(p.x + h, y, p.y - h),
					Vector3(p.x - h, y, p.y - h), Vector3.DOWN, POW_DOWNLIGHT)
	_mode = M_STONE


## The glazed drum's entrance and club details (map_330204685190571.jpg, dusk_saucer.png,
## night_aerial.png): brushed-aluminium framed double glass doors toward Kruczkowskiego, concert
## posters on the glass bays, two A-frame chalkboard menu boards outside the entrance, and the
## angled dark-framed NE bar annex panel tucked under the saucer.
func _pow_front(c: Vector2, g: float) -> void:
	# Brushed aluminium double entrance door facing ESE (+24 deg, map_330204685190571.jpg).
	var door := Vector2.from_angle(deg_to_rad(24.0))
	var de := Vector2(-door.y, door.x)
	_pow_box(c + door * (POW_DRUM_R + 0.05), door, 0.05, 1.05, g + 0.02, g + 2.32, PAL_ALUMINIUM, PAL_ALUMINIUM)
	_pow_box(c + door * (POW_DRUM_R + 0.09), door, 0.03, 0.88, g + 0.10, g + 2.18, Color("#242e36"), POW_DARK)
	# Centre mullion and horizontal aluminium push-bar across the double doors.
	_pow_box(c + door * (POW_DRUM_R + 0.125), door, 0.015, 0.04, g + 0.10, g + 2.18, PAL_ALUMINIUM, PAL_ALUMINIUM)
	_pow_box(c + door * (POW_DRUM_R + 0.13), door, 0.015, 0.84, g + 1.02, g + 1.09, PAL_ALUMINIUM, PAL_ALUMINIUM)
	# Subtle framed concert posters & club notices near the entrance bays (map_330204685190571.jpg),
	# leaving the tall glazed panes open so the drum glows cleanly as a warm lantern at night.
	var k := 0
	for deg: float in [44.0, 62.0, -2.0, -22.0, 118.0]:
		var d := Vector2.from_angle(deg_to_rad(deg))
		var col: Color = POW_POSTER[k % POW_POSTER.size()]
		_pow_box(c + d * (POW_DRUM_R + 0.03), d, 0.015, 0.24, g + 0.95, g + 1.62, col, col)
		k += 1
	# Two A-frame sidewalk chalkboard menu stands beside the entrance (map_330204685190571.jpg).
	for side_off: float in [-1.55, 1.65]:
		var ap := c + door * (POW_DRUM_R + 1.25) + de * side_off
		var ay: float = map.terrain_height(ap.x, ap.y)
		var ad := (door + de * (0.25 * signf(side_off))).normalized()
		var ae := Vector2(-ad.y, ad.x)
		for f: float in [-1.0, 1.0]:
			var foot := ap + ad * (f * 0.24)
			var q0 := Vector3(foot.x - ae.x * 0.28, ay, foot.y - ae.y * 0.28)
			var q1 := Vector3(foot.x + ae.x * 0.28, ay, foot.y + ae.y * 0.28)
			var q2 := Vector3(ap.x + ae.x * 0.28, ay + 0.92, ap.y + ae.y * 0.28)
			var q3 := Vector3(ap.x - ae.x * 0.28, ay + 0.92, ap.y - ae.y * 0.28)
			var fn := Vector3(ad.x * f, 0.26, ad.y * f).normalized()
			_quad(q0, q1, q2, q3, fn, Color("#242629"))
		_pow_box(ap, ad, 0.04, 0.29, ay + 0.88, ay + 0.95, POW_TIMBER, POW_TIMBER)
	# Angled glazed service/vestibule wing tucked under the NE saucer overhang (night_aerial.png right).
	var ne := Vector2.from_angle(deg_to_rad(-48.0))
	var nee := Vector2(-ne.y, ne.x)
	var wing_p := c + ne * (POW_DRUM_R + 1.1)
	_pow_box(wing_p, ne, 1.05, 1.15, g, g + 3.05, POW_GLASS.darkened(0.08), POW_DARK, M_PAVILION)
	# Code review 13 Dec: the glazed wing stands outside the drum's collider, so it stops a car too.
	_collide(PackedVector2Array([wing_p + ne * 1.15 + nee * 1.15, wing_p + ne * 1.15 - nee * 1.15,
			wing_p - ne * 1.15 - nee * 1.15, wing_p - ne * 1.15 + nee * 1.15]))
	_pow_box(wing_p + ne * 1.06, ne, 0.04, 1.18, g, g + 0.35, POW_DARK, POW_DARK)
	_pow_box(wing_p + ne * 1.06, ne, 0.04, 1.18, g + 2.85, g + 3.08, POW_DARK, POW_DARK)
	for s: float in [-1.0, 0.0, 1.0]:
		var mp := wing_p + ne * 1.08 + nee * (s * 1.10)
		_beam(Vector3(mp.x, g, mp.y), Vector3(mp.x, g + 3.05, mp.y), 0.06, POW_DARK, false)


func _pow_ring(c: Vector2, r: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for k in POW_SIDES:
		ring.append(c + Vector2.from_angle(TAU * k / POW_SIDES) * r)
	return ring


## Vector stroke definitions for the fifteen uppercase letters of WARSZAWA POWIŚLE
## (dusk_saucer.png, map_181661557135006.jpg): [width_norm, [[u0, v0, u1, v1], ...]] with clean
## non-overlapping butt-joints so channel-letter faces have zero coplanar z-fighting.
static func _pow_letter_strokes(ch: String) -> Array:
	match ch:
		"W":
			return [1.04, [[0.06, 1.0, 0.24, 0.0], [0.31, 0.16, 0.48, 0.90], [0.56, 0.90, 0.73, 0.16], [0.80, 0.0, 0.98, 1.0]]]
		"A":
			return [0.82, [[0.06, 0.0, 0.39, 1.0], [0.46, 0.85, 0.76, 0.0], [0.24, 0.34, 0.58, 0.34]]]
		"R":
			return [0.78, [[0.07, 0.0, 0.07, 1.0], [0.15, 0.94, 0.58, 0.94], [0.15, 0.48, 0.58, 0.48], [0.65, 0.54, 0.65, 0.88], [0.44, 0.40, 0.72, 0.0]]]
		"S":
			return [0.74, [[0.14, 0.94, 0.66, 0.94], [0.07, 0.56, 0.07, 0.88], [0.14, 0.50, 0.60, 0.50], [0.67, 0.12, 0.67, 0.44], [0.08, 0.06, 0.60, 0.06]]]
		"Ś":
			return [0.74, [[0.14, 0.94, 0.66, 0.94], [0.07, 0.56, 0.07, 0.88], [0.14, 0.50, 0.60, 0.50], [0.67, 0.12, 0.67, 0.44], [0.08, 0.06, 0.60, 0.06], [0.32, 1.06, 0.52, 1.24]]]
		"Z":
			return [0.76, [[0.04, 0.94, 0.72, 0.94], [0.04, 0.06, 0.72, 0.06], [0.66, 0.84, 0.10, 0.16]]]
		"P":
			return [0.74, [[0.07, 0.0, 0.07, 1.0], [0.15, 0.94, 0.58, 0.94], [0.15, 0.48, 0.58, 0.48], [0.65, 0.54, 0.65, 0.88]]]
		"O":
			return [0.80, [[0.07, 0.13, 0.07, 0.87], [0.73, 0.13, 0.73, 0.87], [0.15, 0.94, 0.65, 0.94], [0.15, 0.06, 0.65, 0.06]]]
		"I":
			return [0.22, [[0.11, 0.0, 0.11, 1.0]]]
		"L":
			return [0.68, [[0.07, 0.0, 0.07, 1.0], [0.15, 0.06, 0.66, 0.06]]]
		"E":
			return [0.72, [[0.07, 0.0, 0.07, 1.0], [0.15, 0.94, 0.70, 0.94], [0.15, 0.50, 0.60, 0.50], [0.15, 0.06, 0.70, 0.06]]]
	return [0.6, []]


## WARSZAWA POWIŚLE on the saucer's SE rim (dusk_saucer.png, top_crop.png, night_aerial.png):
## fifteen free-standing 3D vector channel letters on a low steel rail, dark petrol-slate metal
## returns with bright warm-gold lit front faces (M_LAMP), plus a matched neon glow per letter
## at night.
func _pow_letters(top_y: float) -> void:
	var c := POW_LOW_C
	var text := "WARSZAWA POWIŚLE"
	var r := POW_LOW_R - 0.42
	var widths: Array[float] = []
	var total := 0.0
	for i in text.length():
		var ch := text[i]
		if ch == " ":
			widths.append(POW_SPACE_W)
			total += POW_SPACE_W
		else:
			var w := float(_pow_letter_strokes(ch)[0]) * POW_LETTER_H
			widths.append(w)
			total += w
			if i + 1 < text.length() and text[i + 1] != " ":
				total += POW_LETTER_GAP
	var s := total * 0.5
	var base := deg_to_rad(POW_LETTER_ARC)
	var rail: Array[Vector3] = []
	var y0 := top_y + POW_RAIL_H
	var stroke_hw := 0.070
	for i in text.length():
		var ch := text[i]
		var w := widths[i]
		if ch == " ":
			s -= w
			continue
		var phi := base + (s - w * 0.5) / r
		s -= w + (POW_LETTER_GAP if i + 1 < text.length() and text[i + 1] != " " else 0.0)
		var d := Vector2.from_angle(phi)
		var p := c + d * r
		var right := Vector2(d.y, -d.x)  # reader's right when facing the saucer
		# Slim mounting legs from the saucer coping up to the low rail and letter base.
		var leg_off := minf(w * 0.30, 0.24)
		for side_s: float in ([-1.0, 1.0] if w > 0.4 else [0.0]):
			var lf := p + right * (side_s * leg_off)
			_beam(Vector3(lf.x, top_y - 0.04, lf.y), Vector3(lf.x, y0 + 0.06, lf.y), 0.038, POW_DARK, false)
		rail.append(Vector3(p.x, top_y + POW_RAIL_H * 0.55, p.y))
		# Vector strokes: dark petrol-slate channel can (M_STONE) + bright gold front face (M_LAMP).
		var spec: Array = _pow_letter_strokes(ch)
		var wn: float = spec[0]
		var segs: Array = spec[1]
		var face_c := p + d * (POW_LETTER_D * 0.5)
		for seg: Array in segs:
			var a2 := face_c + right * ((float(seg[0]) - wn * 0.5) * POW_LETTER_H)
			var b2 := face_c + right * ((float(seg[2]) - wn * 0.5) * POW_LETTER_H)
			var a3 := Vector3(a2.x, y0 + float(seg[1]) * POW_LETTER_H, a2.y)
			var b3 := Vector3(b2.x, y0 + float(seg[3]) * POW_LETTER_H, b2.y)
			_pow_tube(a3, b3, right, stroke_hw, Vector3(d.x, 0.0, d.y), d)
	for i in rail.size() - 1:
		_beam(rail[i], rail[i + 1], 0.065, POW_DARK, false)


## One 3D vector stroke of a channel letter from `a` to `b` on the front face plane: a dark
## petrol-slate metallic return box (`POW_LETTER_D` deep, M_STONE) with a glowing warm-gold front
## face (M_LAMP) matching F's dusk photo.
func _pow_tube(a: Vector3, b: Vector3, _right: Vector2, t: float, nrm: Vector3, _d: Vector2) -> void:
	var dir := b - a
	var length := dir.length()
	if length < 0.005:
		return
	dir /= length
	var perp := nrm.cross(dir).normalized()
	var p0 := a - dir * (t * 0.35)
	var p1 := b + dir * (t * 0.35)
	var f0 := p0 - perp * t
	var f1 := p1 - perp * t
	var f2 := p1 + perp * t
	var f3 := p0 + perp * t
	var back := -nrm * POW_LETTER_D
	var b0 := f0 + back
	var b1 := f1 + back
	var b2 := f2 + back
	var b3 := f3 + back
	# Front face: bright warm gold (M_LAMP: glows at dusk/night, vivid yellow-gold by day).
	_mode = M_LAMP
	_quad(f0, f1, f2, f3, nrm, POW_TUBE)
	# Metallic dark petrol-slate side returns, end caps and back (M_STONE, dusk_saucer.png).
	_mode = M_STONE
	var can_side := POW_CAN
	var can_dark := POW_CAN.darkened(0.14)
	_quad(b0, b1, f1, f0, -perp, can_side)
	_quad(f3, f2, b2, b3, perp, can_side)
	_quad(b3, b2, b1, b0, -nrm, can_dark)
	_quad(b0, f0, f3, b3, -dir, can_dark)
	_quad(f1, b1, b2, f2, dir, can_dark)


## Three graceful warm-bulb festoon strings from the saucer's rim out to slim dark-steel posts
## over the seating terrace (night_aerial.png). The rim itself stays razor-clean with tucked
## underside pin-lights (_pow_downlights), matching dusk_saucer.png.
func _pow_bulbs(edge_y: float) -> void:
	var c := POW_LOW_C
	for deg: float in POW_POSTS:
		var d := Vector2.from_angle(deg_to_rad(deg))
		var foot := c + d * POW_POST_R
		var y: float = map.terrain_height(foot.x, foot.y)
		_beam(Vector3(foot.x, y - 0.3, foot.y), Vector3(foot.x, y + 3.45, foot.y), 0.08, POW_DARK)
		var from := c + d * (POW_LOW_R + 0.04)
		_pow_terrace_string(Vector3(from.x, edge_y - 0.04, from.y), Vector3(foot.x, y + 3.38, foot.y), 0.45, 7)


## Compact warm-bulb festoon catenary string over the terrace (lighter, crisper bulbs than the
## barge helper).
func _pow_terrace_string(p: Vector3, q: Vector3, sag: float, n: int) -> void:
	var prev := p
	for k in range(1, n + 1):
		var t := float(k) / float(n)
		var at := p.lerp(q, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		_beam(prev, at, 0.024, POW_DARK, false)
		if k < n:
			var col := Color(1.0, 0.84, 0.48) if k % 2 == 0 else Color(1.0, 0.70, 0.36)
			var r := 0.055
			var sq := PackedVector2Array([Vector2(at.x - r, at.z - r), Vector2(at.x + r, at.z - r),
					Vector2(at.x + r, at.z + r), Vector2(at.x - r, at.z + r)])
			_prism(sq, at.y - 0.13, at.y - 0.01, col, col, M_LAMP, M_LAMP)
		prev = at


## The terrace furniture: striped deck chairs (normal game mode; reel places its own), café tables
## with slim frames, white folding chairs, and warm canvas club umbrellas over selected tables.
func _pow_terrace(plan: Dictionary, _g: float) -> void:
	for ch: Array in plan["chairs"]:
		var p: Vector2 = ch[0]
		var d: Vector2 = ch[1]   # towards the stage: the sitter faces it
		var e := Vector2(-d.y, d.x)
		var y: float = map.terrain_height(p.x, p.y)
		var front := 0.45
		var back := -0.45
		var lo := [p + d * front, 0.32]
		var mid := [p + d * 0.0, 0.48]
		var hi := [p + d * back, 0.95]
		var pieces := [[lo, mid, POW_SLING], [mid, [p + d * (back + 0.2), 0.78], POW_SLING_BAND], [[p + d * (back + 0.2), 0.78], hi, POW_SLING]]
		for pc: Array in pieces:
			var a: Vector2 = pc[0][0]
			var b: Vector2 = pc[1][0]
			var ya: float = y + float(pc[0][1])
			var yb: float = y + float(pc[1][1])
			var hw := 0.27
			var q0 := Vector3(a.x - e.x * hw, ya, a.y - e.y * hw)
			var q1 := Vector3(a.x + e.x * hw, ya, a.y + e.y * hw)
			var q2 := Vector3(b.x + e.x * hw, yb, b.y + e.y * hw)
			var q3 := Vector3(b.x - e.x * hw, yb, b.y - e.y * hw)
			var nrm := (q1 - q0).cross(q3 - q0).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			_quad(q0, q1, q2, q3, nrm, pc[2])
			_quad(q0, q1, q2, q3, -nrm, Color(pc[2]).darkened(0.2))
		for side: float in [-1.0, 1.0]:
			var s := e * (side * 0.3)
			var ff := p + d * (front + 0.1) + s
			var bt := p + d * back + s
			var bf := p + d * (back + 0.15) + s
			_beam(Vector3(ff.x, y, ff.y), Vector3(bt.x, y + 1.0, bt.y), 0.045, POW_TIMBER.darkened(0.2), false)
			_beam(Vector3(bf.x, y + 0.5, bf.y), Vector3(bf.x - d.x * 0.35, y, bf.y - d.y * 0.35), 0.045, POW_TIMBER.darkened(0.2), false)
		var fl := p + d * front - e * 0.3
		var fr := p + d * front + e * 0.3
		_beam(Vector3(fl.x, y + 0.32, fl.y), Vector3(fr.x, y + 0.32, fr.y), 0.045, POW_TIMBER.darkened(0.2), false)
	var tables: Array = plan["tables"]
	for idx in tables.size():
		var t: Array = tables[idx]
		var p: Vector2 = t[0]
		var d := Vector2.from_angle(float(t[1]))
		var y: float = map.terrain_height(p.x, p.y)
		_pow_box(p, d, 0.42, 0.42, y + 0.71, y + 0.75, POW_TABLE_TOP.darkened(0.1), POW_TABLE_TOP)
		_pow_box(p, d, 0.37, 0.37, y + 0.64, y + 0.71, POW_RED, Color(0, 0, 0, 0))
		var e := Vector2(-d.y, d.x)
		for corner: Vector2 in [d + e, d - e, -d + e, -d - e]:
			var f := p + corner * 0.33
			_beam(Vector3(f.x, y, f.y), Vector3(f.x, y + 0.65, f.y), 0.04, POW_RED, false)
		# Canvas club umbrellas over three north-east garden tables (no brand mark; warm cream/terracotta).
		if p.y < -13.0 and (idx == 4 or idx == 6 or idx == 8):
			_beam(Vector3(p.x, y + 0.75, p.y), Vector3(p.x, y + 2.38, p.y), 0.04, POW_DARK, false)
			var u_ring := _circle(p, 1.25, 8)
			var u_col := POW_UMBRELLA if idx != 6 else Color("#d99a6c")
			_pyramid(u_ring, y + 2.18, y + 2.58, u_col)
	for st: Array in plan["seats"]:
		var p: Vector2 = st[0]
		var to: Vector2 = st[2]   # towards the table
		var y: float = map.terrain_height(p.x, p.y)
		var back := p - to * 0.2
		_pow_box(p, to, 0.2, 0.2, y + 0.42, y + 0.46, POW_CHAIR, POW_CHAIR)
		_pow_box(back, to, 0.025, 0.2, y + 0.46, y + 0.88, POW_CHAIR, POW_CHAIR)
		var e := Vector2(-to.y, to.x)
		for side: float in [-1.0, 1.0]:
			var a := p + to * 0.18 + e * (side * 0.17)
			var b := p - to * 0.2 + e * (side * 0.17)
			_beam(Vector3(a.x, y, a.y), Vector3(b.x, y + 0.88, b.y), 0.032, POW_CHAIR.darkened(0.25), false)


## The jazz stage tucked under the saucer's east rim: low dark riser with warm timber deck and
## cream valance reading JAZZ, slim aluminium truss with warm/blue stage lamps, two black PA
## speakers, upright piano, double bass, drum kit and vibraphone.
func _pow_stage(plan: Dictionary, g: float) -> void:
	var sc: Vector2 = plan["centre"]
	var sd: Vector2 = plan["out"]
	var sv: Vector2 = plan["across"]
	var top := g + POW_STAGE_H
	_prism(plan["stage"], g - 0.3, top, POW_RISER, POW_DECK, M_STONE, M_STONE)
	# The valance on the stage's front: cream cloth, the JAZZ neon on it.
	var fc := sc + sd * (POW_STAGE_HU + 0.025)
	var n3 := Vector3(sd.x, 0.0, sd.y)
	var vl := fc - sv * (POW_STAGE_HV - 0.3)
	var vr := fc + sv * (POW_STAGE_HV - 0.3)
	_quad(Vector3(vl.x, g + 0.08, vl.y), Vector3(vr.x, g + 0.08, vr.y), Vector3(vr.x, top - 0.05, vr.y), Vector3(vl.x, top - 0.05, vl.y), n3, POW_VALANCE)
	var word := "JAZZ"
	var jw := fc + sd * 0.05
	var jk := 0.38 / (Neon.GLYPH_H * Neon.PIXEL)
	signs.append([word, Vector3(jw.x, g + 0.10 - Neon.PAD * Neon.PIXEL * jk, jw.y), n3, jk, POW_JAZZ])
	# Slim aluminium lighting truss at the stage's back with warm amber and blue stage cans.
	var back := sc - sd * (POW_STAGE_HU - 0.22)
	var tr_y := top + 2.55
	for s: float in [-1.0, 1.0]:
		var f := back + sv * (s * (POW_STAGE_HV - 0.2))
		_beam(Vector3(f.x, top, f.y), Vector3(f.x, tr_y + 0.15, f.y), 0.15, POW_TRUSS)
	var t0 := back - sv * (POW_STAGE_HV - 0.2)
	var t1 := back + sv * (POW_STAGE_HV - 0.2)
	_beam(Vector3(t0.x, tr_y, t0.y), Vector3(t1.x, tr_y, t1.y), 0.15, POW_TRUSS)
	for i in 6:
		var l := t0.lerp(t1, (i + 0.5) / 6.0) + sd * 0.14
		var warm := i % 2 == 0
		var col := Color(1.0, 0.66, 0.28) if warm else Color(0.32, 0.54, 0.92)
		var keep := _mode
		_prism(_box_poly(Rect2(l.x - 0.09, l.y - 0.09, 0.18, 0.18)), tr_y - 0.36, tr_y - 0.10, col, POW_DARK,
				M_LAMP if warm else M_LAMP + 0.5, M_STONE)
		_mode = keep
	# PA speakers at the stage's front corners.
	for s: float in [-1.0, 1.0]:
		var p := sc + sd * (POW_STAGE_HU - 0.28) + sv * (s * (POW_STAGE_HV + 0.42))
		_pow_box(p, sd, 0.28, 0.28, g, g + 1.38, POW_RISER, POW_DARK)
		_pow_box(p + sd * 0.29, sd, 0.015, 0.18, g + 0.82, g + 1.20, POW_DARK.darkened(0.3), Color(0, 0, 0, 0))
	# Band instruments (upright piano, double bass, drum kit, vibraphone, mic stands).
	var band: Array = plan["band"]
	var pp: Vector2 = band[1][0]
	_pow_box(pp - sd * 0.55, sd, 0.30, 0.72, top, top + 1.22, POW_PIANO, POW_PIANO.lightened(0.1))
	_pow_box(pp - sd * 0.22, sd, 0.09, 0.68, top + 0.68, top + 0.76, POW_KEYS, POW_KEYS)
	var bp: Vector2 = band[0][0] + sv * 0.42 + sd * 0.1
	_beam(Vector3(bp.x, top, bp.y), Vector3(bp.x, top + 0.18, bp.y), 0.04, POW_DARK, false)
	_pow_box(bp, sd, 0.12, 0.28, top + 0.15, top + 1.12, POW_BASS, POW_BASS.darkened(0.1))
	_beam(Vector3(bp.x, top + 1.08, bp.y), Vector3(bp.x, top + 1.80, bp.y), 0.06, POW_DARK, false)
	var dp: Vector2 = band[2][0]
	var bd := dp + sd * 0.65
	_g = top
	_disc(Vector3(bd.x, top + 0.3, bd.y) + n3 * 0.21, n3, 0.28, 10, POW_VALANCE)
	_pow_box(bd, sd, 0.19, 0.28, top, top + 0.58, POW_RED.darkened(0.3), POW_RED.darkened(0.3))
	_g = g
	var sn := dp + sd * 0.38 - sv * 0.38
	_pow_box(sn, sd, 0.17, 0.17, top + 0.48, top + 0.66, Color("#d9d6cf"), Color("#ecebe6"))
	for cy: Vector2 in [dp + sd * 0.46 + sv * 0.55, dp + sd * 0.28 - sv * 0.70]:
		_beam(Vector3(cy.x, top, cy.y), Vector3(cy.x, top + 1.06, cy.y), 0.038, POW_DARK, false)
		_pow_box(cy, sd, 0.23, 0.23, top + 1.06, top + 1.09, POW_BRASS, POW_BRASS)
	var vp: Vector2 = band[3][0] + sd * 0.52
	_pow_box(vp, sd, 0.28, 0.66, top + 0.76, top + 0.84, POW_BRASS, POW_BRASS.lightened(0.1))
	for s: float in [-1.0, 1.0]:
		var lg := vp + sv * (s * 0.56)
		_beam(Vector3(lg.x, top, lg.y), Vector3(lg.x, top + 0.76, lg.y), 0.045, POW_DARK, false)
	for m: Vector2 in [band[0][0] + sd * 0.42, band[3][0] + sd * 0.28 - sv * 0.66]:
		_beam(Vector3(m.x, top, m.y), Vector3(m.x, top + 1.40, m.y), 0.028, POW_DARK, false)


## The club's real street-level garden and terrace edge (Mapillary 2019-2021, sv1, top_crop.png):
## fluted concrete planters with grasses/boxwoods along the cycle path's west edge, warm pine
## wooden bench-planters, pale concrete mushroom bollards, dark steel inverted-U bike hoops, low
## embankment park railings and lush lawn shrub beds west/south-west of the saucer.
func _pow_garden(c: Vector2, _g: float) -> void:
	_mode = M_STONE
	# Five iconic tapered concrete planters (donice betonowe) along the west edge of the cycle lane
	# (map_330204685190571.jpg, map_1623525347842490.jpg), verified clear of cycle lane & service aisle.
	var along := Vector2(0.025, -1.0).normalized()
	for pos: Vector2 in [Vector2(416.25, -1.2), Vector2(416.30, -4.8), Vector2(416.55, -10.5),
			Vector2(416.65, -14.8), Vector2(416.65, -19.2)]:
		_pow_planter(pos, along, 0.78, 0.30)
	# Two warm pine timber bench-planters (map_542101730504644.jpg) framing the terrace ends.
	for tb: Array in [[Vector2(415.7, 2.2), Vector2(0.05, -1.0)], [Vector2(415.2, -23.4), Vector2(0.25, -0.97)]]:
		var p: Vector2 = tb[0]
		var d: Vector2 = (tb[1] as Vector2).normalized()
		var y: float = map.terrain_height(p.x, p.y)
		_pow_box(p, d, 0.95, 0.38, y - 0.1, y + 0.52, POW_TIMBER, POW_TIMBER.lightened(0.08))
		_pow_box(p, d, 0.85, 0.28, y + 0.52, y + 0.57, Color("#3b342b"), Color("#3b342b"))
		for s: float in [-0.45, 0.0, 0.45]:
			var sp := p + d * s
			var sr := _circle(sp, 0.30, 6)
			_pyramid(sr, y + 0.56, y + 1.05 + (0.12 if s == 0.0 else 0.0), POW_SHRUB.lightened(0.08 if s == 0.0 else 0.0))
	# Pale weathered concrete rounded bollards along the north-east paving perimeter (map_1013803719154663.jpg).
	for bp: Vector2 in [Vector2(416.6, -23.0), Vector2(416.4, 3.3), Vector2(412.2, 6.2)]:
		var by: float = map.terrain_height(bp.x, bp.y)
		_prism(_circle(bp, 0.19, 8), by - 0.1, by + 0.56, POW_PLANTER.lightened(0.08), POW_PLANTER.lightened(0.14), M_STONE, M_STONE)
	# Row of four dark-steel inverted-U bike hoops at the north edge of the paving (map_857264408473588.jpg).
	var hd := Vector2(0.75, -0.66).normalized()
	for k in 4:
		var hp := Vector2(408.2, -19.2) + hd * (float(k) * 0.95)
		var hy: float = map.terrain_height(hp.x, hp.y)
		var he := Vector2(-hd.y, hd.x)
		var a := hp - he * 0.34
		var b := hp + he * 0.34
		_beam(Vector3(a.x, hy - 0.05, a.y), Vector3(a.x, hy + 0.78, a.y), 0.045, POW_DARK, false)
		_beam(Vector3(b.x, hy - 0.05, b.y), Vector3(b.x, hy + 0.78, b.y), 0.045, POW_DARK, false)
		_beam(Vector3(a.x, hy + 0.78, a.y), Vector3(b.x, hy + 0.78, b.y), 0.045, POW_DARK, false)
	# Low Warsaw dark-iron embankment park fence bordering the north-east green bank (sv1, sv4).
	var fence_pts := [Vector2(406.5, -25.2), Vector2(411.5, -27.2), Vector2(416.5, -28.0)]
	for i in fence_pts.size() - 1:
		var fa: Vector2 = fence_pts[i]
		var fb: Vector2 = fence_pts[i + 1]
		var n_posts := maxi(2, roundi(fa.distance_to(fb) / 1.8))
		for k in n_posts + 1:
			if i > 0 and k == 0:
				continue
			var fp := fa.lerp(fb, float(k) / float(n_posts))
			var fy: float = map.terrain_height(fp.x, fp.y)
			_beam(Vector3(fp.x, fy - 0.1, fp.y), Vector3(fp.x, fy + 1.05, fp.y), 0.05, POW_DARK, false)
		var ya: float = map.terrain_height(fa.x, fa.y)
		var yb: float = map.terrain_height(fb.x, fb.y)
		_beam(Vector3(fa.x, ya + 0.98, fa.y), Vector3(fb.x, yb + 0.98, fb.y), 0.045, POW_DARK, false)
		_beam(Vector3(fa.x, ya + 0.25, fa.y), Vector3(fb.x, yb + 0.25, fb.y), 0.04, POW_DARK, false)
	# Lush green low-profile ornamental shrub clusters on the SW/W lawn beside the saucer (top_crop.png),
	# clear of the NW wing and embankment staircase.
	for sh: Array in [
			[c + Vector2(-9.8, 3.0), 1.35, 0.82, 0.0],
			[c + Vector2(-10.8, 0.6), 1.45, 0.92, -0.08],
			[c + Vector2(-8.6, 5.2), 1.10, 0.72, 0.06],
			[c + Vector2(-11.8, 4.4), 1.35, 0.86, -0.05]]:
		var sp: Vector2 = sh[0]
		var sr: float = sh[1]
		var shh: float = sh[2]
		var sy: float = map.terrain_height(sp.x, sp.y)
		var col := POW_SHRUB.lightened(float(sh[3])) if float(sh[3]) >= 0.0 else POW_SHRUB.darkened(-float(sh[3]))
		_prism(_circle(sp, sr * 0.85, 7), sy - 0.1, sy + shh * 0.45, col.darkened(0.08), Color(0, 0, 0, 0), M_STONE)
		_pyramid(_circle(sp, sr * 0.85, 7), sy + shh * 0.45, sy + shh, col)


## One fluted grey concrete Warsaw planter (gazon betonowy) with tapered concrete base, top rim,
## dark soil bed and three compact rounded boxwood/grass mounds (Mapillary 2019-2021).
func _pow_planter(p: Vector2, d: Vector2, hu: float, hv: float) -> void:
	var y: float = map.terrain_height(p.x, p.y)
	_pow_box(p, d, hu * 0.88, hv * 0.82, y - 0.08, y + 0.14, POW_PLANTER.darkened(0.14), Color(0, 0, 0, 0))
	_pow_box(p, d, hu, hv, y + 0.14, y + 0.48, POW_PLANTER, POW_PLANTER.lightened(0.08))
	_pow_box(p, d, hu - 0.08, hv - 0.07, y + 0.48, y + 0.51, Color("#3a332b"), Color("#3a332b"))
	for s: float in [-0.46, 0.0, 0.46]:
		var sp := p + d * (s * hu)
		var r := hv * (1.02 if s == 0.0 else 0.90)
		var h := 0.38 if s == 0.0 else 0.30
		var col := POW_SHRUB.lightened(0.08 if s == 0.0 else 0.0)
		_prism(_circle(sp, r, 6), y + 0.50, y + 0.50 + h * 0.55, col.darkened(0.06), Color(0, 0, 0, 0), M_STONE)
		_pyramid(_circle(sp, r, 6), y + 0.50 + h * 0.55, y + 0.50 + h, col)


## One platform's canopy: a thin slab on X-shaped steel supports along its middle.
func _pow_canopy(f: Array) -> void:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	if hu < 20.0 or hv > 8.0:
		return
	var len := minf(POW_CANOPY, hu * 2.0 - 10.0)
	var floor_y: float = map.terrain_height(_o.x, _o.y) + 0.9
	var top := floor_y + 3.6
	var half := minf(hv + 0.6, 2.4)
	_prism(_rect(0.0, 0.0, len * 0.5, half), top, top + 0.22, POW_WHITE.darkened(0.06), POW_GREY.darkened(0.1), M_STONE, M_STONE)
	_soffit(_rect(0.0, 0.0, len * 0.5, half), top, POW_GREY)
	var n := maxi(2, roundi(len / POW_BAY))
	for k in n + 1:
		var u := -len * 0.5 + len * k / n
		var w := 0.9
		for s in [-1.0, 1.0]:
			var p0 := _w(u, -s * w)
			var p1 := _w(u, s * w)
			# The foot goes down into the platform's slab (it stands on the map's platform).
			_beam(Vector3(p0.x, floor_y - 1.0, p0.y), Vector3(p1.x, top, p1.y), 0.16, POW_DARK)
	# The lamps (photos of the platforms): fittings under the canopy's edges, posts beyond its
	# ends.
	for lamp: Dictionary in pow_platform_lamps(f):
		var at: Vector3 = lamp["pos"]
		var p := Vector2(at.x, at.z)
		if lamp["post"]:
			_mode = M_STONE
			_beam(Vector3(p.x, floor_y - 1.0, p.y), Vector3(p.x, at.y, p.y), 0.1, POW_GREY, false)
		_mode = M_LAMP
		if lamp["post"]:
			_prism(_square(p, 0.24), at.y, at.y + 0.22, POW_PLAT_LAMP, POW_PLAT_LAMP, M_LAMP, M_LAMP)
		else:
			var out: Vector2 = lamp["out"]
			var side := Vector2(-out.y, out.x) * 0.45
			_wall(p - side, p + side, at.y - 0.18, at.y, out, POW_PLAT_LAMP)
	_mode = M_STONE


## A platform's lamps as data, west to east: `pos` (the fitting), `u` along the platform, `out`,
## `post` (on its own post, else under the canopy's edge).
func pow_platform_lamps(f: Array) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var o: Vector2 = f[0]
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	if hu < 20.0 or hv > 8.0:
		return list
	if a.x < 0.0:
		a = -a
	var len := minf(POW_CANOPY, hu * 2.0 - 10.0)
	var floor_y: float = map.terrain_height(o.x, o.y) + 0.9
	var half := minf(hv + 0.6, 2.4)
	var sgn: float = 1.0 if a.is_equal_approx(f[1]) else -1.0
	var n := maxi(2, roundi(len / POW_BAY))
	var spots: Array = []
	for k in n:
		spots.append([-len * 0.5 + len * (k + 0.5) / n, false])
	var u := len * 0.5 + POW_POST_STEP * 0.5
	while u < hu - 3.0:
		spots.append([u, true])
		spots.append([-u, true])
		u += POW_POST_STEP
	spots.sort_custom(func(x, y): return x[0] < y[0])
	for spot: Array in spots:
		var at: float = spot[0]
		var post: bool = spot[1]
		# The camera's side of the platform: south, as BEHIND_FACE.
		var out := b if b.dot(BEHIND_FACE) > 0.0 else -b
		var p: Vector2 = o + a * at + (Vector2.ZERO if post else out * (half + 0.03))
		list.append({"pos": Vector3(p.x, floor_y + (4.0 if post else 3.6), p.y), "u": at * sgn,
				"out": out, "post": post})
	return list


# Romanowicz and Szymaniak's stop of 1955-58 by the old stadium, renovated for Euro 2012: a low
# white ticket hall at street level south of the platforms, its platform-side end a curved white
# "sail", the passage under the tracks, and two long side platforms whose canopies have glazed
# wind walls over a red-and-white mosaic (the National Stadium's colours) and a perforated metal
# roof. Built from the hall's OSM outline and the two platforms' outlines; shapes from texts.


# --- Warszawa Stadion (the railway S3a, docs/landmarks/specs/stadion_pkp.md) ---------------

const STP_OSM := "Dworzec PKP Warszawa Stadion"
const STP_SAIL := Rect2(1385.5, -1322.5, 12.6, 4.2)   # where the hall's curved end lies (its OSM arc)
const STP_HALL_H := 3.9        # the glass walls' top over the plinth's foot
const STP_ROOF := 0.5          # the roof slab
const STP_EAVE := 0.8          # its overhang
const STP_SAIL_H := 8.2        # the sail's tips over the ground (over the roof's raised end)
const STP_RISE := 1.5          # how far the roof sweeps up towards the sail
var _stp_axis := Vector2.UP    # the hall's axis towards the sail (set by _stp_roof)
var _stp_lo := 0.0
var _stp_hi := 1.0
var _stp_g := 0.0
const STP_SAIL_DIP := 1.1      # how far its middle dips under the tips
const STP_SAIL_LEAN := 1.4     # how far its top leans out towards the platforms
const STP_CANOPY := 96.0       # each canopy's length from the platform's hall end
const STP_CANOPY_H := 3.8      # the canopy roof over the platform
const STP_PANEL := 2.0         # the mosaic's panels
const STP_WHITE := Color("#ecebe6")
const STP_GLASS := Color("#56707e")
const STP_RED := Color("#c4252b")
const STP_METAL := Color("#b3b7bb")
const STP_DARK := Color("#2d3034")
const STP_NEON := Color(1.0, 0.18, 0.22)


func _find_stadion_pkp() -> void:
	var q := _landmark(STP_OSM)
	if q.size() < 3:
		return
	_add_site("stadion_pkp", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if sites.is_empty() or sites[-1]["key"] != "stadion_pkp":
		return
	sites[-1]["hall"] = q
	# The two side platforms north of the hall (their frames, nearest end first).
	var c := _centre(q)
	var plats: Array = []
	for pl in data.get("platforms", []):
		var p := _pts(pl["p"])
		if p.size() < 3:
			continue
		var f := _och_frame(_simplify(p, 0.3))
		var hu: float = f[3]
		var near := minf((f[0] + f[1] * hu).distance_to(c), (f[0] - f[1] * hu).distance_to(c))
		if near < 60.0 and hu > 40.0:
			plats.append(f)
	sites[-1]["platforms"] = plats


func _build_stadion_pkp(site: Dictionary) -> void:
	var q: PackedVector2Array = site["hall"]
	var c := _centre(q)
	var g := INF
	for p in q:
		g = minf(g, map.terrain_height(p.x, p.y))
	_g = g
	var none := Color(0, 0, 0, 0)
	var hall := _simplify(q, 0.15)
	if Geometry2D.is_polygon_clockwise(hall):
		hall.reverse()
	# The plinth, the glass walls with their mullions, the white roof slab on its overhang.
	_prism(hall, g - 0.6, g + 0.5, STP_WHITE.darkened(0.2), none, M_STONE)
	var keep := _mode
	_prism(hall, g + 0.5, g + STP_HALL_H, STP_GLASS, none, M_PAVILION)
	_mode = keep
	_mullions(hall, g + 0.5, g + STP_HALL_H, 1.8, 0.05, STP_DARK)
	var roof := _largest(Geometry2D.offset_polygon(hall, STP_EAVE, Geometry2D.JOIN_MITER))
	_stp_roof(hall, roof, g)
	_stp_sail(q, g)
	# STADION in red neon standing on the roof's low end, facing the game's camera.
	var o := BEHIND_FACE.normalized()
	var k := 0.68
	var at := c + o * 4.0
	signs.append(["STADION", Vector3(at.x, _stp_roof_y(at) + 0.05, at.y), Vector3(o.x, 0.0, o.y), k, STP_NEON])
	_collide(hall)
	var plats: Array = site.get("platforms", [])
	var pair_mid := Vector2.ZERO
	for f: Array in plats:
		pair_mid += (f[0] as Vector2) / plats.size()
	for f: Array in plats:
		_stp_canopy(f, c, pair_mid)


## The hall's roof (Mac photo check 2026-11-01: the flat slab read as a plain white box): one
## white slab that sweeps up towards the sail's end, STP_RISE over its length (a parabola), so the
## hall and the sail read as one form lifting towards the platforms. The glass rises with it as a
## clerestory; the slab in 2 m cells clipped to the eaves' outline, a fascia round its edge and a
## grey soffit under it.
func _stp_roof(hall: PackedVector2Array, roof: PackedVector2Array, g: float) -> void:
	var c := _centre(hall)
	var sail := STP_SAIL.get_center()
	_stp_axis = (sail - c).normalized()
	_stp_lo = INF
	_stp_hi = -INF
	for p in roof:
		_stp_lo = minf(_stp_lo, p.dot(_stp_axis))
		_stp_hi = maxf(_stp_hi, p.dot(_stp_axis))
	_stp_g = g
	var side := Vector2(-_stp_axis.y, _stp_axis.x)
	var s_lo := INF
	var s_hi := -INF
	for p in roof:
		s_lo = minf(s_lo, p.dot(side))
		s_hi = maxf(s_hi, p.dot(side))
	var nu := maxi(2, ceili((_stp_hi - _stp_lo) / 3.0))
	var nv := maxi(1, ceili((s_hi - s_lo) / 7.0))
	var top_col := STP_WHITE
	var under := STP_WHITE.darkened(0.25)
	_mode = M_STONE
	for i in nu:
		for j in nv:
			var u0 := lerpf(_stp_lo, _stp_hi, float(i) / nu)
			var u1 := lerpf(_stp_lo, _stp_hi, float(i + 1) / nu)
			var v0 := lerpf(s_lo, s_hi, float(j) / nv)
			var v1 := lerpf(s_lo, s_hi, float(j + 1) / nv)
			var cell := PackedVector2Array([_stp_axis * u0 + side * v0, _stp_axis * u1 + side * v0,
					_stp_axis * u1 + side * v1, _stp_axis * u0 + side * v1])
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(cell, roof):
				var idx := Geometry2D.triangulate_polygon(piece)
				for t in range(0, idx.size() - 2, 3):
					var tri: Array[Vector3] = []
					for m in 3:
						var p := piece[idx[t + m]]
						tri.append(Vector3(p.x, _stp_roof_y(p), p.y))
					var nrm := (tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized()
					if nrm.y < 0.0:
						nrm = -nrm
					# Faint seams: every other cell a shade greyer, as the slab's panels read.
					var col := top_col if (i + j) % 2 == 0 else top_col.darkened(0.025)
					_tri(tri[0], tri[1], tri[2], nrm, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
					var d := Vector3.DOWN * STP_ROOF
					_tri(tri[0] + d, tri[1] + d, tri[2] + d, -nrm, under, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	# The fascia round the slab's edge and the clerestory glass from the walls' top up to it.
	for ring in [[roof, STP_ROOF, STP_WHITE.darkened(0.08), M_STONE], [hall, -1.0, STP_GLASS, M_PAVILION]]:
		var poly: PackedVector2Array = ring[0]
		_mode = ring[3]
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var e := b - a
			var n := maxi(1, ceili(e.length() / 3.0))
			var out := Vector2(e.y, -e.x).normalized()
			if out.dot((a + b) * 0.5 - c) < 0.0:
				out = -out
			for k in n:
				var p0 := a + e * (float(k) / n)
				var p1 := a + e * (float(k + 1) / n)
				var y0 := _stp_roof_y(p0)
				var y1 := _stp_roof_y(p1)
				var lo0: float = y0 - float(ring[1]) if float(ring[1]) > 0.0 else g + STP_HALL_H
				var lo1: float = y1 - float(ring[1]) if float(ring[1]) > 0.0 else g + STP_HALL_H
				var top0: float = y0 if float(ring[1]) > 0.0 else y0 - STP_ROOF
				var top1: float = y1 if float(ring[1]) > 0.0 else y1 - STP_ROOF
				if top0 - lo0 < 0.02 and top1 - lo1 < 0.02:
					continue
				_quad(Vector3(p0.x, lo0, p0.y), Vector3(p1.x, lo1, p1.y), Vector3(p1.x, top1, p1.y),
						Vector3(p0.x, top0, p0.y), Vector3(out.x, 0.0, out.y), ring[2])
	_mode = M_STONE


## The roof's top over a point: STP_HALL_H + STP_ROOF at its far end, STP_RISE more at the sail's.
func _stp_roof_y(p: Vector2) -> float:
	var t := clampf((p.dot(_stp_axis) - _stp_lo) / maxf(_stp_hi - _stp_lo, 0.1), 0.0, 1.0)
	return _stp_g + STP_HALL_H + STP_ROOF + STP_RISE * t * t


## The sail: a curved white wall along the hall's concave end, its tips high, its middle lower,
## its top leaning out over the forecourt towards the platforms; both faces and the top edge.
func _stp_sail(q: PackedVector2Array, g: float) -> void:
	var arc := PackedVector2Array()
	for p in q:
		if STP_SAIL.has_point(p):
			arc.append(p)
	if arc.size() < 3:
		return
	arc = _simplify(arc, 0.12) if arc.size() > 8 else arc
	var a0 := arc[0]
	var a1 := arc[arc.size() - 1]
	var chord := a1 - a0
	var out := Vector2(-chord.y, chord.x).normalized()
	var mid := (a0 + a1) * 0.5
	if (_centre(q) - mid).dot(out) > 0.0:
		out = -out
	var n := arc.size()
	var top := PackedVector3Array()
	var foot := PackedVector3Array()
	for i in n:
		var t := float(i) / (n - 1)
		var e := (2.0 * t - 1.0) * (2.0 * t - 1.0)
		var h := STP_SAIL_H - STP_SAIL_DIP * (1.0 - e)
		var lean := out * STP_SAIL_LEAN * (0.6 + 0.4 * (1.0 - e))
		foot.append(Vector3(arc[i].x, g - 0.3, arc[i].y))
		top.append(Vector3(arc[i].x + lean.x, g + h, arc[i].y + lean.y))
	var d := Vector3(out.x, 0.0, out.y) * 0.22
	_mode = M_STONE
	for i in n - 1:
		var nrm := (top[i + 1] - foot[i]).cross(foot[i + 1] - foot[i]).normalized()
		if Vector2(nrm.x, nrm.z).dot(out) < 0.0:
			nrm = -nrm
		_quad(foot[i], foot[i + 1], top[i + 1], top[i], nrm, STP_WHITE)
		_quad(foot[i] - d, foot[i + 1] - d, top[i + 1] - d, top[i] - d, -nrm, STP_WHITE.darkened(0.12))
		_quad(top[i], top[i + 1], top[i + 1] - d, top[i] - d, Vector3.UP, STP_WHITE.lightened(0.05))


## One platform's canopy from its hall end: posts along the outer edge, the wind wall there (the
## red-and-white mosaic below, glass above), the perforated metal roof over the whole width, and
## the stair head down to the passage under the tracks at the hall end.
func _stp_canopy(f: Array, hall_c: Vector2, pair_mid: Vector2) -> void:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	if hv > 9.0:
		return
	# u runs from the hall end (-hu) along the platform; v = +1 is the outer side.
	if (_o + _a * hu).distance_to(hall_c) < (_o - _a * hu).distance_to(hall_c):
		_a = -_a
		_b = -_b
	# The outer side: away from the tracks between the two side platforms (the side facing the
	# pair's middle is the inner one).
	var other := -1.0 if (_w(0.0, 1.0) - _o).dot(pair_mid - _o) > 0.0 else 1.0
	var len := minf(STP_CANOPY, hu * 2.0 - 4.0)
	var u0 := -hu + 1.0
	var u1 := u0 + len
	var floor_y: float = map.terrain_height(_o.x, _o.y) + 0.9
	var top := floor_y + STP_CANOPY_H
	var none := Color(0, 0, 0, 0)
	var half := hv + 0.3
	var slab := PackedVector2Array([_w(u0, -half), _w(u1, -half), _w(u1, half), _w(u0, half)])
	_prism(slab, top, top + 0.25, STP_METAL.darkened(0.1), STP_METAL, M_STONE, M_STONE)
	_soffit(slab, top, STP_METAL.darkened(0.35))
	var v := other * (hv - 0.35)
	var n := maxi(2, roundi(len / 8.0))
	for k in n + 1:
		var u := u0 + 0.4 + (len - 0.8) * k / n
		_prism(_rect(u, v, 0.14, 0.14), floor_y - 1.0, top, STP_DARK, none, M_STONE)
	# The wind wall just inside the posts: the mosaic panels (two rows, chequered) facing the
	# tracks and out, glass from 2.4 m up to the roof.
	var vin := v - other * 0.2
	var nin := Vector3(_b.x, 0.0, _b.y) * -other
	var m := maxi(1, roundi(len / STP_PANEL))
	var e0 := _w(u0, vin)
	var e1 := _w(u1, vin)
	for face in 2:
		var vv := vin + (other * 0.12 if face == 1 else 0.0)
		var nf := nin if face == 0 else -nin
		for row in 2:
			var y0 := floor_y + 1.2 * row - (1.0 if row == 0 else 0.0)
			var y1 := floor_y + 1.2 * (row + 1)
			for k in m:
				var p0 := _w(u0 + len * k / m, vv)
				var p1 := _w(u0 + len * (k + 1) / m, vv)
				var col := STP_RED if (k + row) % 2 == 0 else STP_WHITE
				_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), nf, col)
	_mode = M_STONE
	for s in [1.0, -1.0]:
		var nn: Vector3 = nin * float(s)
		_quad(Vector3(e0.x, floor_y + 2.4, e0.y), Vector3(e1.x, floor_y + 2.4, e1.y), Vector3(e1.x, top, e1.y), Vector3(e0.x, top, e0.y), nn, STP_GLASS.lightened(0.1))
	# The stair head at the hall end: a white box with a dark opening facing along the platform.
	var sh := _rect(u0 + 4.5, -other * 0.6, 3.5, 1.6)
	_prism(sh, floor_y - 1.0, floor_y + 2.6, STP_WHITE, STP_WHITE.darkened(0.05), M_STONE, M_STONE)
	var d0 := _w(u0 + 8.08, -other * 0.6 - 1.2)
	var d1 := _w(u0 + 8.08, -other * 0.6 + 1.2)
	var na := Vector3(_a.x, 0.0, _a.y)
	_quad(Vector3(d0.x, floor_y - 1.0, d0.y), Vector3(d1.x, floor_y - 1.0, d1.y), Vector3(d1.x, floor_y + 2.2, d1.y), Vector3(d0.x, floor_y + 2.2, d0.y), na, STP_DARK)
	_collide(sh)


# The main hall north of the tracks (1969, refitted for Euro 2012), from the Mac photo report
# docs/landmarks/photo-reports/wschodnia.md: a long glazed hall under a flat roof whose edge is a
# folded (zig-zag) concrete fascia, carried round the overhang on V-shaped steel struts, white-grey
# on the Kijowska front, pale green on the track side; WARSZAWA WSCHODNIA in white letters on the
# fascia. South-east of it the island platforms under long rust-brown roofs on a row of columns.
# Neither the hall nor its roofs were drawn before (no LoD2 model, OSM's outline is not a
# building): the corner was an empty forecourt by a bare yard. The hall's outline is OSM's; the
# heights are estimates from the photos (no LoD2 here).


# --- Warszawa Wschodnia (the railway S3e, docs/landmarks/specs/wschodnia.md) -----------------

const WSC_OSM := "Warszawa Wschodnia"
const WSC_UNDER := 9.8         # the roof's underside (the glass's top) over the plinth's foot
const WSC_TOP := 10.4          # the roof's top
# F's look check (2026-11-03): keep 10.4 m as the working roof edge, and make the folded eave and
# the repeated V supports more prominent: deeper, wider pleats that stand further out, thicker
# struts spread wider, one every 6 m.
const WSC_FOLD_DEEP := 2.3     # how far the folded fascia's points hang under the top
const WSC_FOLD := 3.6          # one pleat's width along the edge
const WSC_FOLD_OUT := 0.9      # how far each deep point stands out from the roof's edge
const WSC_EAVE := 3.2          # the overhang round the hall
const WSC_STRUT_STEP := 6.0    # one V every so many metres along a long front
const WSC_STRUT_W := 0.42      # a strut leg's thickness
const WSC_STRUT_SPREAD := 2.4  # how far each leg's head leans out along the front
const WSC_CANOPY_X := Vector2(1860.0, 2120.0)  # the platform roofs' run (the ortho)
## The two short suburban platforms east of the hall are roofed only part way (the ortho's
## rust roofs from about x 2020 to the frame's edge; F's look check: endpoints still to verify).
const WSC_SUBURBAN_X := Vector2(2020.0, 2160.0)
const WSC_EDGE_Z := -2043.0    # the map's cut on this side: no roof past it
const WSC_CANOPY_H := 4.4      # the platform roofs' top over the platform
const WSC_CANOPY_STEP := 6.0
const WSC_GLASS := Color("#5f7a88")
const WSC_FRAME := Color("#4a4f55")
const WSC_FASCIA := Color("#3b3e43")    # the dark roof edge the letters stand on
const WSC_ROOF := Color("#8f9296")
const WSC_SOFFIT := Color("#c9c7c0")
const WSC_GRANITE := Color("#8d8b86")
const WSC_STRUT_N := Color("#d9dcdc")   # white-grey (the Kijowska front, photo 1)
const WSC_STRUT_S := Color("#9cc38e")   # pale green (the track side, photo 4)
const WSC_RUST := Color("#8e5a44")      # the platform roofs (the ortho)
const WSC_POST := Color("#55524f")
const WSC_SIGN := Color(0.95, 0.96, 1.0)


func _find_wschodnia() -> void:
	var q := _landmark(WSC_OSM)
	if q.size() < 3:
		return
	var hall := _simplify(q, 0.6)
	if Geometry2D.is_polygon_clockwise(hall):
		hall.reverse()
	_add_site("wschodnia", [_largest(Geometry2D.offset_polygon(hall, WSC_EAVE + 0.8, Geometry2D.JOIN_MITER))])
	if sites.is_empty() or sites[-1]["key"] != "wschodnia":
		return
	sites[-1]["hall"] = hall
	# The long island platforms beside it, and the two short suburban ones further east, roofed
	# part way (F's look check, 2026-11-03).
	var near := Rect2(1650.0, -2070.0, 560.0, 300.0)
	var plats: Array = []
	for pl in data.get("platforms", []):
		if float(pl["h"]) < 0.5:
			continue
		var p := _pts(pl["p"])
		if p.size() < 4 or not near.intersects(_box_of([p])):
			continue
		var f := _och_frame(_simplify(p, 0.3))
		if float(f[3]) > 150.0:
			plats.append([p, f, WSC_CANOPY_X])
		elif float(f[3]) > 80.0 and _centre(p).x > WSC_SUBURBAN_X.x - 60.0:
			plats.append([p, f, WSC_SUBURBAN_X])
	sites[-1]["platforms"] = plats


func _build_wschodnia(site: Dictionary) -> void:
	var hall: PackedVector2Array = site["hall"]
	var g := _ground_under(hall)
	_g = g
	var none := Color(0, 0, 0, 0)
	var under := g + WSC_UNDER
	var top := g + WSC_TOP
	# The granite plinth, the glass walls lit from inside at night, their mullions and the
	# mezzanine's band.
	_prism(hall, g - 0.6, g + 0.4, WSC_GRANITE, none, M_STONE)
	var keep := _mode
	_prism(hall, g + 0.4, under, WSC_GLASS, none, M_PAVILION + 0.5)
	_mode = keep
	_mullions(hall, g + 0.4, under, 2.4, 0.05, WSC_FRAME)
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		if a.distance_to(b) < 1.0:
			continue
		var o := _out(hall, a, b) * 0.07
		_quad(Vector3(a.x + o.x, g + 4.4, a.y + o.y), Vector3(b.x + o.x, g + 4.4, b.y + o.y),
				Vector3(b.x + o.x, g + 4.75, b.y + o.y), Vector3(a.x + o.x, g + 4.75, a.y + o.y),
				Vector3(o.x, 0.0, o.y).normalized(), WSC_FRAME)
	# The roof: its top, the soffit under the overhang, the folded fascia round its edge.
	var roof := _simplify(_largest(Geometry2D.offset_polygon(hall, WSC_EAVE, Geometry2D.JOIN_MITER)), 0.8)
	if Geometry2D.is_polygon_clockwise(roof):
		roof.reverse()
	_mode = M_STONE
	_cap(roof, top, WSC_ROOF)
	_soffit(roof, under, WSC_SOFFIT)
	_wsc_fascia(roof, under, top)
	_wsc_roof_kit(hall, top)
	# The V struts round the overhang, and the letters on the track side's long front.
	var best := 0.0
	var front := Vector4.ZERO
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		var len := a.distance_to(b)
		var o := _out(hall, a, b)
		if len < 14.0:
			continue
		var col := WSC_STRUT_S if o.y > 0.0 else WSC_STRUT_N
		var d := (b - a) / len
		var n := maxi(1, floori(len / WSC_STRUT_STEP))
		for k in n:
			var c := a + d * len * (k + 0.5) / n + o * (WSC_EAVE - 0.9)
			# Each leg from its own foot (two legs from one point would share a face plane there).
			for s in [-1.0, 1.0]:
				var f0: Vector2 = c + d * 0.3 * float(s)
				var t: Vector2 = c + d * WSC_STRUT_SPREAD * float(s)
				_beam(Vector3(f0.x, g - 0.2, f0.y), Vector3(t.x, under + 0.05, t.y), WSC_STRUT_W, col)
			_prism(PackedVector2Array([c - d * 0.5 - o * 0.45, c + d * 0.5 - o * 0.45, c + d * 0.5 + o * 0.45,
					c - d * 0.5 + o * 0.45]), g - 0.3, g + 0.45, WSC_GRANITE, WSC_GRANITE.lightened(0.05), M_STONE, M_STONE)
		# The sign goes on the longest front facing the camera's side (south).
		if o.dot(BEHIND_FACE) > 0.3 and len > best:
			best = len
			front = Vector4(a.x, a.y, b.x, b.y)
	if best > 0.0:
		var a := Vector2(front.x, front.y)
		var b := Vector2(front.z, front.w)
		var o := _out(hall, a, b)
		var d := (b - a).normalized()
		var mid := (a + b) * 0.5 + o * (WSC_EAVE + 0.05)
		var k := 0.55
		var gap := 0.6
		var la: float = Neon.length_of("WARSZAWA") * k
		var lb: float = Neon.length_of("WSCHODNIA") * k
		var left := -(la + gap + lb) * 0.5
		# Text reads left to right from outside: +right is (out.z, -out.x) in plan.
		var right := Vector2(o.y, -o.x)
		if right.dot(d) < 0.0:
			d = -d
		# A flat board over the pleats for the letters (the real ones stand on a plain band).
		var y := top - 1.4
		var half := (la + gap + lb) * 0.5 + 1.0
		var bo := mid + o * (WSC_FOLD_OUT + 0.08 - 0.05)
		_prism(PackedVector2Array([bo - right * half, bo + right * half, bo + right * half + o * 0.12,
				bo - right * half + o * 0.12]), top - WSC_FOLD_DEEP - 0.1, top + 0.05, WSC_FASCIA.darkened(0.15), WSC_FASCIA, M_STONE, M_STONE)
		mid = bo + o * 0.12
		var pa := mid + right * (left + la * 0.5)
		var pb := mid + right * (left + la + gap + lb * 0.5)
		signs.append(["WARSZAWA", Vector3(pa.x, y, pa.y), Vector3(o.x, 0.0, o.y), k, WSC_SIGN])
		signs.append(["WSCHODNIA", Vector3(pb.x, y, pb.y), Vector3(o.x, 0.0, o.y), k, WSC_SIGN])
	_collide(hall)
	for pf: Array in site.get("platforms", []):
		_wsc_canopy(pf[0], pf[1], pf[2])


## The folded fascia: round the roof's edge a vertical plate whose foot zig-zags, its deep points
## standing WSC_FOLD_OUT out, so the edge reads as concrete pleats (photo 1); both faces, and the
## roof's top carried out over the pleats.
func _wsc_fascia(roof: PackedVector2Array, under: float, top: float) -> void:
	_mode = M_STONE
	for i in roof.size():
		var a := roof[i]
		var b := roof[(i + 1) % roof.size()]
		var len := a.distance_to(b)
		if len < 0.3:
			continue
		var d := (b - a) / len
		var o := _out(roof, a, b)
		var n := maxi(2, roundi(len / WSC_FOLD))
		if n % 2 == 1:
			n += 1  # both corners shallow, so neighbouring edges meet
		var pts: Array[Vector2] = []
		var bots: Array[float] = []
		var base: Array[Vector2] = []
		for k in n + 1:
			var p := a + d * len * k / n
			var deep := k % 2 == 1
			base.append(p)
			pts.append(p + o * (WSC_FOLD_OUT if deep else 0.0))
			bots.append(top - (WSC_FOLD_DEEP if deep else (top - under)))
		for k in n:
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			var v0 := Vector3(p0.x, bots[k], p0.y)
			var v1 := Vector3(p1.x, bots[k + 1], p1.y)
			var t0 := Vector3(p0.x, top, p0.y)
			var t1 := Vector3(p1.x, top, p1.y)
			var e := p1 - p0
			var nrm := Vector2(e.y, -e.x).normalized()
			if nrm.dot(o) < 0.0:
				nrm = -nrm
			var n3 := Vector3(nrm.x, 0.0, nrm.y)
			# Alternate pleats a shade apart, as the folds catch the light.
			var col := WSC_FASCIA if k % 2 == 0 else WSC_FASCIA.lightened(0.22)
			_quad(v0, v1, t1, t0, n3, col)
			_quad(v0, v1, t1, t0, -n3, WSC_SOFFIT.darkened(0.15))
			# The top over the pleat, out from the roof's edge.
			var b0: Vector2 = base[k]
			var b1: Vector2 = base[k + 1]
			if p0.distance_to(b0) > 0.01:
				_tri(Vector3(b0.x, top, b0.y), Vector3(b1.x, top, b1.y), t0, Vector3.UP, WSC_ROOF,
						Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			if p1.distance_to(b1) > 0.01:
				_tri(Vector3(b0.x, top, b0.y), Vector3(b1.x, top, b1.y), t1, Vector3.UP, WSC_ROOF,
						Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The roof's kit: three glazed ridge lights along the hall (the lattice roof's glazed strips
## seen from inside, photos 2-3) and a few plant boxes.
func _wsc_roof_kit(hall: PackedVector2Array, top: float) -> void:
	var f := _och_frame(hall)
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var none := Color(0, 0, 0, 0)
	var inner := _largest(Geometry2D.offset_polygon(hall, -3.0))
	if inner.size() < 3:
		inner = hall
	for v in [-0.35, 0.0, 0.35]:
		var strip := _rect(0.0, hv * float(v), hu - 8.0, 1.1)
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(strip, inner):
			if absf(_area(piece)) < 12.0:
				continue
			var keep := _mode
			_prism(piece, top, top + 0.7, WSC_GLASS.lightened(0.15), WSC_GLASS.lightened(0.3), M_PAVILION + 0.5, M_STONE)
			_mode = keep
	for u in [-0.55, -0.15, 0.3, 0.6]:
		var c := _w(hu * float(u), hv * 0.62)
		if Geometry2D.is_point_in_polygon(c, hall):
			_prism(_rect(hu * float(u), hv * 0.62, 1.8, 1.2), top, top + 1.4, Color("#a9acaf"), Color("#b8babc"), M_STONE, M_STONE)


## One island platform's roof over its run inside `run_x` (WSC_CANOPY_X, WSC_SUBURBAN_X): a rust-brown slab following the
## platform's edges (cross-sections every WSC_CANOPY_STEP m), on a row of columns down its middle,
## a lamp strip under it.
func _wsc_canopy(p: PackedVector2Array, f: Array, run_x: Vector2) -> void:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var floor_y: float = map.terrain_height(_o.x, _o.y) + 0.9
	var top := floor_y + WSC_CANOPY_H
	var low := top - 0.35
	# The cross-sections: the platform's v extent at each step (none where it is too narrow or
	# outside the roofs' run).
	var secs: Array = []
	var u := -hu + 2.0
	while u <= hu - 2.0:
		var strip := _rect(u, 0.0, 0.4, hv + 6.0)
		var lo := INF
		var hi := -INF
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(strip, p):
			for q in piece:
				var l := _local(q)
				lo = minf(lo, l.y)
				hi = maxf(hi, l.y)
		var mid := _w(u, (lo + hi) * 0.5)
		if hi - lo > 3.5 and hi - lo < 16.0 and mid.x >= run_x.x and mid.x <= run_x.y and mid.y > WSC_EDGE_Z:
			secs.append(Vector3(u, lo + 0.35, hi - 0.35))
		else:
			secs.append(Vector3.INF)
		u += WSC_CANOPY_STEP
	var under := WSC_RUST.lightened(0.35)
	var edge := WSC_RUST.darkened(0.2)
	var n_post := 0
	_mode = M_STONE
	for k in secs.size() - 1:
		if not _wsc_on(secs, k) or not _wsc_on(secs, k + 1):
			continue
		var s0: Vector3 = secs[k]
		var s1: Vector3 = secs[k + 1]
		var a0 := _w(s0.x, s0.y)
		var a1 := _w(s1.x, s1.y)
		var b0 := _w(s0.x, s0.z)
		var b1 := _w(s1.x, s1.z)
		# The top: two shallow slopes from a ridge down the middle, so the roof catches the light.
		var r0 := _w(s0.x, (s0.y + s0.z) * 0.5)
		var r1 := _w(s1.x, (s1.y + s1.z) * 0.5)
		var ry := top + 0.25
		for side in [[a0, a1, WSC_RUST], [b0, b1, WSC_RUST.darkened(0.12)]]:
			var e0: Vector2 = side[0]
			var e1: Vector2 = side[1]
			var q0 := Vector3(e0.x, top, e0.y)
			var q1 := Vector3(e1.x, top, e1.y)
			var q2 := Vector3(r1.x, ry, r1.y)
			var q3 := Vector3(r0.x, ry, r0.y)
			var nrm := (q1 - q0).cross(q3 - q0).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			_quad(q0, q1, q2, q3, nrm, side[2])
		_quad(Vector3(a0.x, low, a0.y), Vector3(a1.x, low, a1.y), Vector3(b1.x, low, b1.y), Vector3(b0.x, low, b0.y), Vector3.DOWN, under)
		var nb := Vector3(_b.x, 0.0, _b.y)
		_quad(Vector3(a0.x, low, a0.y), Vector3(a1.x, low, a1.y), Vector3(a1.x, top, a1.y), Vector3(a0.x, top, a0.y), -nb, edge)
		_quad(Vector3(b0.x, low, b0.y), Vector3(b1.x, low, b1.y), Vector3(b1.x, top, b1.y), Vector3(b0.x, top, b0.y), nb, edge)
		# The run's ends.
		var na := Vector3(_a.x, 0.0, _a.y)
		if not _wsc_on(secs, k - 1):
			_quad(Vector3(a0.x, low, a0.y), Vector3(b0.x, low, b0.y), Vector3(b0.x, top, b0.y), Vector3(a0.x, top, a0.y), -na, edge)
		if not _wsc_on(secs, k + 2):
			_quad(Vector3(a1.x, low, a1.y), Vector3(b1.x, low, b1.y), Vector3(b1.x, top, b1.y), Vector3(a1.x, top, a1.y), na, edge)
		# The lamp strip down the middle (glows at night) and a column every other step.
		var m0 := (s0.y + s0.z) * 0.5
		var m1 := (s1.y + s1.z) * 0.5
		var keep := _mode
		_mode = M_LAMP
		var l0 := _w(s0.x + 0.5, m0 - 0.15)
		var l1 := _w(s1.x - 0.5, m1 - 0.15)
		var l2 := _w(s1.x - 0.5, m1 + 0.15)
		var l3 := _w(s0.x + 0.5, m0 + 0.15)
		var ly := low - 0.03
		_quad(Vector3(l0.x, ly, l0.y), Vector3(l1.x, ly, l1.y), Vector3(l2.x, ly, l2.y), Vector3(l3.x, ly, l3.y), Vector3.DOWN, Color(1.0, 0.93, 0.78))
		_mode = keep
		if n_post % 2 == 0:
			_prism(_rect(s0.x + WSC_CANOPY_STEP * 0.5, (m0 + m1) * 0.5, 0.2, 0.2), floor_y - 0.3, low, WSC_POST, Color(0, 0, 0, 0), M_STONE)
		n_post += 1


## Whether cross-section k of a platform roof exists (inside the list and under the roof's run).
func _wsc_on(secs: Array, k: int) -> bool:
	return k >= 0 and k < secs.size() and (secs[k] as Vector3).is_finite()


# OpenStreetMap maps the bar barges moored along the Vistula boulevards as buildings of kind
# "boat" (and the houseboats in the harbour on the right bank as "houseboat"), with no height:
# the builder drew them as 14 m office blocks standing in the water. Here each becomes a moored
# barge on its outline's oriented box: a steel hull with raked ends and an antifouling band, a
# timber deck behind a low bulwark, a glazed deckhouse with a sun terrace on its roof, bars,
# umbrellas over tables, festoons of warm bulbs on posts, a flag, and a gangway to the bank. The
# signed ones carry parody names in neon (no real venue's name on a sign or a card).


# --- Warszawa Śródmieście and Luzik (specs srodmiescie.md and lussi.md) ---------------------

const SRD_OSM := "PKP Warszawa Śródmieście"
const SRD_STREET := Vector2(0.9455, -0.3256)  # east along the Aleje
const SRD_ROOF := 5.60
const SRD_PLINTH := 0.35
const SRD_HEAD := 4.70
const SRD_CORNICE := 5.24
const SRD_PIER := 1.10
const SRD_RECESS := -1.50
const SRD_LIMESTONE := Color("#ad9f8f")
const SRD_SLABS := [Color("#bfb3a2"), Color("#b8ac9c"), Color("#b4a99c")]
const SRD_GRANITE := Color("#73706a")
const SRD_IRON := Color("#292d2d")
const SRD_GLASS := Color("#515a54")
const SRD_EAST_FRAME := Color("#d7d5c9")
const SRD_EAST_GLASS := Color("#a1b1ad")
const SRD_GLAZING := M_PAVILION + 0.75
const SRD_NAME := "ŚRÓDMIEŚCIE"
const LUSSI_OSM := "Lussi"
const LUSSI_AT := Vector2(-1108.5, 525.1)
const LUSSI_HALF := Vector2(3.0, 1.4)
const LUSSI_ROOF := 2.80


func _find_srodmiescie() -> void:
	var halls: Array = []
	var zones: Array = []
	for landmark: Dictionary in data.get("landmarks", []):
		if landmark["name"] != SRD_OSM:
			continue
		var ring := _simplify(_pts(landmark["p"]), 0.3)
		if ring.size() < 3:
			continue
		zones.append(_largest(Geometry2D.offset_polygon(ring, 1.5, Geometry2D.JOIN_MITER)))
		# The mapped edges follow each reveal. Fit the parallel outer faces of the two halls.
		_o = ring[0]
		_a = SRD_STREET.normalized()
		_b = Vector2(-_a.y, _a.x)
		var lo := Vector2.INF
		var hi := -Vector2.INF
		for p: Vector2 in ring:
			var q := _local(p)
			lo = lo.min(q)
			hi = hi.max(q)
		halls.append([_w((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5), (hi - lo) * 0.5])
	if halls.is_empty():
		return
	_add_site("srodmiescie", zones)
	sites[-1]["halls"] = halls


func _build_srodmiescie(site: Dictionary) -> void:
	for hall: Array in site["halls"]:
		_o = hall[0]
		_a = SRD_STREET.normalized()
		_b = Vector2(-_a.y, _a.x)
		var half: Vector2 = hall[1]
		var ring := _rect(0.0, 0.0, half.x, half.y)
		var base := INF
		for p: Vector2 in ring:
			base = minf(base, map.terrain_height(p.x, p.y))
		_g = base
		_lbox(0.0, 0.0, half.x, half.y, base - 0.6, base + SRD_PLINTH, SRD_GRANITE)
		var shadow := _rect(0.0, 0.0, half.x + 0.08, half.y + 0.08)
		var cornice := _rect(0.0, 0.0, half.x + 0.36, half.y + 0.36)
		_prism(shadow, base + SRD_HEAD, base + 4.84, SRD_GRANITE, Color.TRANSPARENT, M_STONE)
		_soffit(shadow, base + SRD_HEAD, SRD_LIMESTONE.darkened(0.35))
		_prism(cornice, base + 4.84, base + SRD_CORNICE, SRD_SLABS[1], SRD_GRANITE, M_STONE, M_STONE)
		_soffit(cornice, base + 4.84, SRD_LIMESTONE.darkened(0.22))
		_lbox(0.0, 0.0, half.x - 0.22, half.y - 0.22, base + SRD_CORNICE, base + SRD_ROOF,
				SRD_LIMESTONE, M_STONE, PAL_ROOF_GREY)
		_lbox(0.0, 0.0, 0.8, half.y - 5.8, base + SRD_ROOF, base + SRD_ROOF + 0.36,
				PAL_ROOF_GREY, M_STONE, PAL_ROOF_GREY)
		for side: float in [-1.0, 1.0]:
			_lbox(0.0, side * (half.y - 8.1), 0.67, 2.0, base + SRD_ROOF + 0.36,
					base + SRD_ROOF + 0.49, PAL_ROOF_DARK, M_STONE, PAL_ROOF_DARK)
		_srd_fronts(ring, _a, _b, (hall[0] as Vector2).x > LUSSI_AT.x)
		_collide(ring)
	_build_srd_plaza()


## Both pavilions have five bays on their long faces. Clad the east faces and the Aleje ends.
func _srd_fronts(ring: PackedVector2Array, east: Vector2, streetward: Vector2, shop: bool) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if absf(out.dot(east)) > 0.9:
			_srd_arcade(width, out.dot(east) > 0.9)
		else:
			var aleje := out.dot(streetward) > 0.9
			_srd_portal(width, aleje, aleje and shop)


## Stone cheeks and the two shaded returns to the recessed ironwork.
func _srd_cheeks(width: float, left: float, right: float, recess: float, clad: bool) -> void:
	var foot := _g + SRD_PLINTH
	var head := _g + SRD_HEAD
	kit_wall(0.0, left, foot, head, SRD_LIMESTONE, 0.0)
	kit_wall(right, width, foot, head, SRD_LIMESTONE, 0.0)
	if clad:
		kit_slab_cladding(0.0, left, foot, head, 0.9, 3.6, SRD_SLABS)
		kit_slab_cladding(right, width, foot, head, 0.9, 3.6, SRD_SLABS)
	for u: float in [left, right]:
		var normal := _a if u == left else -_a
		_wall(_w(u, recess), _w(u, 0.0), foot, head, normal, SRD_LIMESTONE.darkened(0.22))


## Four square piers stop short of the window wall, keeping the side reveals open.
func _srd_arcade(width: float, lane_side: bool) -> void:
	var left := width * 0.18
	var right := width - left
	var pitch := (right - left + SRD_PIER) / 5.0
	var foot := _g + SRD_PLINTH
	var head := _g + SRD_HEAD
	_srd_cheeks(width, left, right, SRD_RECESS - 0.05, lane_side)
	var frame := SRD_EAST_FRAME if lane_side else SRD_IRON
	var glass := SRD_EAST_GLASS if lane_side else SRD_GLASS
	_kquad(left, right, foot, head, SRD_RECESS - 0.05, frame)
	for bay in 5:
		var u0 := left + pitch * bay
		var u1 := u0 + pitch - SRD_PIER
		if bay < 4:
			var pier := _rect(u1 + SRD_PIER * 0.5, -SRD_PIER * 0.5, SRD_PIER * 0.5, SRD_PIER * 0.5)
			_prism(pier, foot, head, SRD_LIMESTONE, Color.TRANSPARENT, M_STONE)
			if lane_side:
				kit_slab_cladding(u1, u1 + SRD_PIER, foot, head, 0.9, 3.1, SRD_SLABS)
		var mid := (u0 + u1) * 0.5
		var v := SRD_RECESS
		if lane_side:
			_srd_panes(u0 + 0.12, u1 - 0.12, _g + 2.62, _g + 3.49, v, 2, glass, 0.12)
		var upper_sill := _g + (3.61 if lane_side else 2.58)
		_srd_panes(u0 + 0.12, u1 - 0.12, upper_sill, head - 0.15, v, 2, glass)
		if bay in [1, 3]:
			var door_half := 1.10 if lane_side else 0.95
			var door_sill := foot + (0.14 if lane_side else 0.24)
			var door_head := _g + (2.38 if lane_side else 2.40)
			var side_sill := foot + (0.38 if lane_side else 0.14)
			_srd_panes(mid - door_half, mid + door_half, door_sill, door_head, v + 0.037, 2, glass)
			_srd_panes(u0 + 0.12, mid - door_half - 0.09, side_sill, _g + 2.48, v, 1, glass)
			_srd_panes(mid + door_half + 0.09, u1 - 0.12, side_sill, _g + 2.48, v, 1, glass)
			if lane_side:
				for side: float in [-1.0, 1.0]:
					var handle := mid + side * 0.29
					_kquad(handle - 0.045, handle + 0.045, _g + 1.14, _g + 1.53, v + 0.08, SRD_IRON)
		else:
			_srd_panes(u0 + 0.12, u1 - 0.12, foot + 0.30, _g + 2.48, v, 2, glass)
		if lane_side:
			if bay == 2:
				_srd_timetable(mid - 1.02, v, Color("#e9bf38"))
				_srd_timetable(mid + 1.02, v, Color("#f4f0e5"))
			elif bay in [0, 4]:
				_srd_poster(mid - 0.55, v, 1 if bay == 0 else 4)
	if lane_side:
		_srd_east_letters(width * 0.5)


## Size the glass inside each real iron opening. The gaps expose the dark frame.
func _srd_panes(left: float, right: float, y0: float, y1: float, v: float, count: int,
		glass := SRD_GLASS, gap := 0.075) -> void:
	var pitch := (right - left + gap) / count
	for i in count:
		var u := left + i * pitch
		_kquad(u, u + pitch - gap, y0, y1, v, glass, SRD_GLAZING)


## Yellow departures and white arrivals, with large ruled rows visible through the arcade.
func _srd_timetable(u: float, v: float, paper: Color) -> void:
	var foot := _g + 1.03
	_kquad(u - 0.94, u + 0.94, foot, foot + 1.40, v + 0.045, SRD_IRON)
	_kquad(u - 0.86, u + 0.86, foot + 0.08, foot + 1.32, v + 0.079, paper)
	_kquad(u - 0.73, u + 0.73, foot + 1.01, foot + 1.21, v + 0.112, SRD_IRON)
	for row in 3:
		var y := foot + 0.23 + row * 0.24
		_kquad(u - 0.72, u - 0.45, y, y + 0.075, v + 0.112, SRD_IRON)
		_kquad(u - 0.28, u + 0.70, y, y + 0.075, v + 0.112, SRD_IRON)


func _srd_poster(u: float, v: float, motif: int) -> void:
	var foot := _g + 0.84
	var paper := Color("#eee1c1")
	_kquad(u - 0.79, u + 0.79, foot, foot + 1.62, v + 0.045, SRD_IRON)
	_kquad(u - 0.71, u + 0.71, foot + 0.08, foot + 1.54, v + 0.079, paper)
	MeasuredGroundKit.on(self)._gf_poster(u - 0.68, u + 0.68, foot + 0.10, foot + 1.52,
			v + 0.083, paper, motif)


## The street portal has a stone frame, a pane grid, and a single wide granite step.
func _srd_portal(width: float, aleje: bool, shop: bool) -> void:
	var u := width * 0.5
	var hw := width * 0.225
	var left := u - hw
	var right := u + hw
	var foot := _g + (0.46 if aleje else SRD_PLINTH)
	var head := _g + SRD_HEAD
	var recess := -0.66
	_srd_cheeks(width, left, right, recess - 0.05, aleje)
	_kquad(left, right, foot, head, recess - 0.05, SRD_IRON)
	if aleje:
		var stone: Color = SRD_SLABS[1]
		_kbox(left - 0.01, left + 0.22, -0.34, 0.07, foot, head, stone)
		_kbox(right - 0.22, right + 0.01, -0.34, 0.07, foot, head, stone)
		_kbox(left + 0.22, right - 0.22, -0.34, 0.07, head - 0.21, head, stone)
		var step := _lrect(Rect2(left - 0.24, -0.80, right - left + 0.48, 1.61))
		_prism(step, _g - 0.18, foot, SRD_GRANITE, SRD_GRANITE.darkened(0.1), M_STONE, M_STONE)
		_collide_span(step, _g - 0.18, foot)
		_srd_roof_letters(u)
	var rows := 4 if aleje else 1
	var columns := 5 if aleje else 1
	var pitch := (head - foot - 0.31) / rows
	for row in rows:
		var y := foot + 0.12 + pitch * row
		_srd_panes(left + 0.27, right - 0.27, y, y + pitch - 0.07, recess, columns)
	if shop:
		_kbox(left + 0.28, right - 0.28, -0.57, -0.29, _g + 2.32, _g + 3.12, Color("#a32728"))
		kit_face(-0.29)
		kit_letters("LUZIK", u, _g + 2.46, 0.50, Color("#fff0c6"))


## Raised cut faces on a rail, in front of the pale cornice on the westbound approach.
func _srd_east_letters(u: float) -> void:
	const HEIGHT := 0.90
	var span := PixelFont.width(SRD_NAME) * HEIGHT / 7.0
	var foot := _g + 4.74
	_kbox(u - span * 0.5, u + span * 0.5, 0.04, 0.46, foot - 0.045, foot, SRD_GRANITE)
	kit_face(0.40)
	kit_letters(SRD_NAME, u, foot, HEIGHT, Color("#263741"), M_LAMP + 0.5)
	kit_face(0.0)


## Cut metal letters on a rail, with the lit faces in the shared building material.
func _srd_roof_letters(u: float) -> void:
	const PIXEL := 0.117
	const INK := Color("#324e5f")
	var span := PixelFont.width(SRD_NAME) * PIXEL
	_kbox(u - span * 0.5 - 0.10, u + span * 0.5 + 0.10, -0.17, 0.01,
			_g + SRD_CORNICE, _g + SRD_CORNICE + 0.10, SRD_IRON)
	var left := _w(u - span * 0.5, -0.01)
	var normal := Vector3(_b.x, 0.0, _b.y)
	var origin := Vector3(left.x, _g + SRD_CORNICE + 0.10 + PixelFont.ROWS * PIXEL - PIXEL, left.y)
	var back := -normal * 0.10
	var right := Vector3(_a.x, 0.0, _a.y) * PIXEL
	var down := Vector3.DOWN * PIXEL
	for r in PixelFont.rects(SRD_NAME):
		var a := origin + right * r.position.x + down * r.position.y
		var b := right * r.size.x
		var c := down * r.size.y
		_mode = M_LAMP + 0.5
		_quad(a, a + b, a + b + c, a + c, normal, INK)
		_mode = M_STONE
		_quad(a + back, a + b + back, a + b + c + back, a + c + back, -normal, INK)

	var pixels: Dictionary[Vector2i, bool] = {}
	PixelFont.each_pixel(SRD_NAME, 0, func(x: int, y: int) -> void: pixels[Vector2i(x, y)] = true)
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var along := Vector2i(absi(side.y), absi(side.x))
		var edge_normal := (right * side.x + down * side.y).normalized()
		var offset := Vector2i(maxi(0, side.x), maxi(0, side.y))
		for p: Vector2i in pixels:
			if pixels.has(p + side) or (pixels.has(p - along) and not pixels.has(p - along + side)):
				continue
			var end := p + along
			while pixels.has(end) and not pixels.has(end + side):
				end += along
			var a := origin + right * (p.x + offset.x) + down * (p.y + offset.y)
			var b := origin + right * (end.x + offset.x) + down * (end.y + offset.y)
			_quad(a, b, b + back, a + back, edge_normal, INK.darkened(0.16))


## The mapped beds and the compass are surface decoration, with no roof or tap cells.
func _build_srd_plaza() -> void:
	var keep_id := _id
	var keep_roof := _no_roof
	var keep_mode := _mode
	_id = 0
	_no_roof = true
	_mode = M_STONE
	var pale_gold := PAL_OCHRE
	var burgundy := Color("#842e44")
	for at: Vector2 in [Vector2(-1130.5, 512.1), Vector2(-1107.8, 504.4)]:
		var y: float = map.terrain_height(at.x, at.y)
		var rim := PackedVector2Array()
		for k in 8:
			rim.append(at + Vector2.from_angle(TAU * k / 8.0 + 0.08) * 6.62)
		_prism(rim, y - 0.25, y + 0.17, PAL_GREY_GRANITE, PAL_WARM_GRANITE, M_STONE, M_STONE)
		var c := Vector3(at.x, y + 0.20, at.y)
		for k in rim.size():
			var p := at.lerp(rim[k], 0.96)
			var q := at.lerp(rim[(k + 1) % rim.size()], 0.96)
			var a := Vector3(p.x, c.y, p.y)
			var b := Vector3(q.x, c.y, q.y)
			var p0 := a.lerp(b, 0.39)
			var p1 := a.lerp(b, 0.57)
			var edge := pale_gold if k in [1, 5, 7] else burgundy.lightened(0.10)
			_tri(c, a, p0, Vector3.UP, burgundy, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
			_tri(c, p0, p1, Vector3.UP, edge, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
			_tri(c, p1, b, Vector3.UP, burgundy.darkened(0.2), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	var at := Vector2(-1131.1, 475.2)
	var centre := _srd_paving_point(at)
	for k in 16:
		var d0 := Vector2.from_angle(TAU * k / 16.0)
		var d1 := Vector2.from_angle(TAU * (k + 1) / 16.0)
		var a := _srd_paving_point(at + d0 * 3.87)
		var b := _srd_paving_point(at + d1 * 3.87)
		var outer_a := _srd_paving_point(at + d0 * 4.85)
		var outer_b := _srd_paving_point(at + d1 * 4.85)
		_tri(centre, a, b, Vector3.UP, PAL_DARK_STEEL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
		_tri(a, outer_a, outer_b, Vector3.UP, PAL_SANDSTONE, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
		_tri(a, outer_b, b, Vector3.UP, PAL_SANDSTONE, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
		var tip := _srd_paving_point(at + d0 * (3.10 if k % 4 == 0 else 1.92), 0.035)
		var notch := _srd_paving_point(at + d1 * 0.60, 0.035)
		if k % 2 == 0:
			var left := _srd_paving_point(at + d1.rotated(-TAU / 8.0) * 0.60, 0.035)
			var c := centre + Vector3.UP * 0.035
			_tri(c, left, tip, Vector3.UP, pale_gold, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
			_tri(c, tip, notch, Vector3.UP, PAL_WARM_GRANITE, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	_mode = keep_mode
	_no_roof = keep_roof
	_id = keep_id


func _srd_paving_point(p: Vector2, lift := 0.0) -> Vector3:
	# The footway under the inlay draws at Y_PATH + 0.10 (0.14 m).
	return Vector3(p.x, map.terrain_height(p.x, p.y) + 0.18 + lift, p.y)


func _find_lussi() -> void:
	for landmark: Dictionary in data.get("landmarks", []):
		if landmark["name"] == LUSSI_OSM:
			var ring := _pts(landmark["p"])
			_add_site("lussi", [_largest(Geometry2D.offset_polygon(ring, 0.6, Geometry2D.JOIN_MITER))])
			return


func _build_lussi(_site: Dictionary) -> void:
	_o = LUSSI_AT
	_a = SRD_STREET.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(_o.x, _o.y)
	var ring := _rect(0.0, 0.0, LUSSI_HALF.x, LUSSI_HALF.y)
	_lbox(0.0, 0.0, LUSSI_HALF.x, LUSSI_HALF.y, _g - 0.25, _g + LUSSI_ROOF - 0.18, PAL_DARK_DOOR)
	_lbox(0.0, 0.0, LUSSI_HALF.x + 0.10, LUSSI_HALF.y + 0.12, _g + LUSSI_ROOF - 0.18,
			_g + LUSSI_ROOF, PAL_ROOF_DARK, M_STONE, PAL_ROOF_DARK)
	_collide_span(ring, _g - 0.35, _g + LUSSI_ROOF)
	var streetward := _b
	var east := _a
	var w := kit_front_out(ring[3], ring[2], streetward)
	kit_night("glass_lantern")
	var bays := kit_rhythm(0.62, w - 0.50, [2, 1, -1])
	var hatch := bays[0]
	kit_ribbon(hatch - 1.18, hatch + 1.18, _g + 1.00, 0.95, 1.18, PAL_ALUMINIUM, PAL_GLASS_STEEL)
	kit_ledge(hatch - 1.29, hatch + 1.29, _g + 0.91, 0.10, PAL_ROOF_PALE, 0.23)
	kit_ledge(bays[1] - 0.48, bays[1] + 0.48, _g + 1.06, 0.80, PAL_IRON, 0.04)
	kit_face(0.04)
	for row in 4:
		kit_shade(bays[1] - 0.36, bays[1] + 0.24, _g + 1.72 - row * 0.14, 0.04, PAL_ROOF_PALE)
	kit_face(0.0)
	kit_ledge(0.02, w - 0.02, _g + 2.02, 0.62, PAL_IRON, 0.09)
	for u: float in [0.18, w - 0.51]:
		kit_face(0.01)
		kit_lesenes(u, u + 0.33, _g + 0.14, _g + 2.00, 1, PAL_SIGNAL_RED, 0.33)
		kit_face(0.095)
		kit_lesenes(u, u + 0.33, _g + 2.045, _g + 2.615, 1, PAL_SIGNAL_RED, 0.33)
	_usign("LUZIK", 2.57, -0.27, _g + 2.185, streetward, 2.8, 0.50, Color.WHITE)
	_usign("ZAPIEKANKI", 2.57, -0.27, _g + 2.015, streetward, 2.8, 0.27, Color.WHITE)
	# The approach first sees the short east end of the stall.
	w = kit_front_out(ring[1], ring[2], east)
	_kquad(0.06, w - 0.06, _g + 0.12, _g + 1.98, 0.028, Color("#a32728"))
	_kquad(0.06, w - 0.06, _g + 1.98, _g + 2.62, 0.028, PAL_IRON)
	kit_face(0.028)
	# Bias the word towards the street end of the fascia, clear of the foreground post in j4.
	kit_letters("LUZIK", w * 0.41, _g + 2.08, 0.46, Color("#fff0c6"), M_LAMP)


## The WKD commuter line's two stops on the map, built from F's Mac photo gather (Commons photos
## and the GUGiK orthophoto, 2026-11-02). Śródmieście WKD, the terminus in an open cutting by the
## Aleje: above ground only two free-standing concrete "propellers", two long tapering wings on
## one raked wedge pier and a slim post, over the stairs down; a white parapet box round each
## stair, the name board on the west one. Ochota WKD, in the cross-city cutting by Plac Zawiszy:
## a heavy concrete slab on V-shaped legs over the island platform (OpenStreetMap maps the slab
## as a 5 m "retail" box, which the site replaces), blue benches, a stair up at the west end.
## The board shows the place name, and the logo is two plain arrows: no operator's brand.


# --- The WKD stations (the railway S3c-e, docs/landmarks/photo-reports/wkd_*.md) -------------

## The propellers' pier spots and which side the cutting lies on (+1: the frame's +v, south).
const WKD_SRD := [[Vector2(-1722.0, 728.0), 1.0], [Vector2(-1632.0, 711.0), -1.0]]
const WKD_SRD_A := Vector2(0.945, -0.327)  # along the cutting (its rails), east-north-east
const WKD_WING := 9.6           # the hub to a wing's tip
const WKD_WING_S := [0.0, 0.2, 0.4, 0.6, 0.75, 0.88, 0.96, 1.0]   # sections along a wing (of WKD_WING)
const WKD_WING_HW := [2.0, 1.75, 1.5, 1.25, 1.05, 0.85, 0.6, 0.25]  # their half widths: a rounded tip
const WKD_SLAB_Y := 4.0         # the slab's top over the walk at the hub; the tips rise 0.45 m
const WKD_CONCRETE := Color("#a39a8d")
const WKD_UNDER := Color("#7e766b")
const WKD_EDGE := Color("#b9b1a4")
const WKD_PARAPET := Color("#e6e4df")
const WKD_STAIR := Color("#3c3d3f")
const WKD_BOARD := Color("#3a3c40")
const WKD_RED := Color("#d22a2f")
const WKD_BLUE := Color("#2a4f9e")
const WKD_SIGN := Color(0.92, 0.95, 1.0)
## Ochota WKD: the slab's frame along the platform (OSM's island platform between the two tracks).
const WKD_OCH_O := Vector2(-2355.1, 951.2)
const WKD_OCH_A := Vector2(0.9455, -0.3253)
const WKD_OCH_HU := 24.5        # the slab's half length
const WKD_OCH_HV := 3.3         # its half width (the platform is 5.4 m wide)
const WKD_OCH_CLEAR := 3.5      # the platform's top to the slab's underside
const WKD_OCH_SLAB := 0.65
const WKD_OCH_GREY := Color("#9e9a92")
const WKD_OCH_TOP := Color("#857866")   # brown on the orthophoto
const WKD_OCH_EDGE := Color("#8b4a3a")  # the platform's red-brown edge strip
const WKD_OCH_BENCH := Color("#2f5e9e")


func _find_wkd() -> void:
	var zones: Array = []
	for p: Array in WKD_SRD:
		_wkd_srd_frame(p)
		zones.append(_rect(0.0, 0.0, WKD_WING + 0.6, 3.2))
	_add_site("wkd_srodmiescie", zones)
	_wkd_och_frame()
	# The zone holds the mapped slab's middle (the 5 m box over the platform) and the stair.
	_add_site("wkd_ochota", [_rect(-2.0, 0.0, WKD_OCH_HU + 10.0, WKD_OCH_HV + 0.5)])


## A propeller's frame: the pier spot, u along the cutting, +v towards the cutting.
func _wkd_srd_frame(p: Array) -> void:
	_o = p[0]
	_a = WKD_SRD_A
	_b = Vector2(-_a.y, _a.x) * float(p[1])


func _wkd_och_frame() -> void:
	_o = WKD_OCH_O
	_a = WKD_OCH_A
	_b = Vector2(-_a.y, _a.x)


func _build_wkd_srodmiescie(_site: Dictionary) -> void:
	var none := Color(0, 0, 0, 0)
	for k in WKD_SRD.size():
		var p: Array = WKD_SRD[k]
		_wkd_srd_frame(p)
		var g := -INF
		for q in [_w(-2.0, -2.5), _w(2.0, -2.5), _w(0.0, 0.0)]:
			g = maxf(g, map.terrain_height(q.x, q.y))
		_g = g
		var top := g + WKD_SLAB_Y
		# The parapet box round the stair: white, waist high, open at the east end where the
		# stair starts; the dark well inside with its steps.
		var hu := 3.6
		var hv := 1.7
		_lbox(-hu, 0.0, 0.12, hv, g - 0.5, g + 1.05, WKD_PARAPET, M_STONE, WKD_PARAPET)
		_lbox(0.0, -hv, hu, 0.12, g - 0.5, g + 1.05, WKD_PARAPET, M_STONE, WKD_PARAPET)
		_lbox(0.0, hv, hu, 0.12, g - 0.5, g + 1.05, WKD_PARAPET, M_STONE, WKD_PARAPET)
		_mode = M_STONE
		_cap(_rect(0.0, 0.0, hu - 0.12, hv - 0.12), g + 0.04, WKD_STAIR)
		for s in 6:
			var u := hu - 0.9 - s * 1.05
			_cap(_rect(u, 0.0, 0.08, hv - 0.2), g + 0.06, WKD_STAIR.lightened(0.25))
		_collide(_rect(0.0, 0.0, hu + 0.12, hv + 0.12))
		# The raked wedge pier on the far side from the cutting, wider at the top, and the slim
		# post under the other wing.
		var foot := _rect(-1.5, -2.5, 0.3, 0.3)
		var head := _rect(-1.0, -2.5, 0.95, 0.3)
		_mode = M_STONE
		_frustum(foot, g - 0.5, head, top - 0.4, WKD_CONCRETE.darkened(0.06))
		_prism(_circle(_w(6.2, -0.6 + 0.5 * 6.2 / WKD_WING), 0.13, 6), g - 0.5, top - 0.3, WKD_EDGE, none, M_STONE)
		_collide(_rect(-1.25, -2.5, 0.6, 0.35))
		_wkd_wings(top)
		# The logo on the pier's walk side: a white octagon, a red arrow over a blue one.
		_wkd_logo(_w(-1.25, -2.5) - _b * 0.33, g + 2.5, -_b, 0.5)
		# The west one carries the name board, on its slab on the side the camera sees.
		if k == 0:
			var face := _b if _b.dot(BEHIND_FACE) > 0.0 else -_b
			var sv := 0.3 * signf(face.dot(_b))
			var word := "ŚRÓDMIEŚCIE"
			_lbox(-4.3, sv, 3.6, 0.08, top - 0.05, top + 0.75, WKD_BOARD, M_STONE, WKD_BOARD)
			var at := _w(-4.3, sv) + face * 0.1
			var size := minf(0.32, 6.6 / Neon.length_of(word))
			signs.append([word, Vector3(at.x, top + 0.12, at.y), Vector3(face.x, 0.0, face.y), size, WKD_SIGN])


## The two wings as one slab: tapering to rounded tips, the tips raised, thin at the edge and
## thicker at the hub; the wings set off the axis in opposite ways (a propeller in plan).
func _wkd_wings(top: float) -> void:
	var secs: Array = []   # [u, v centre, half width, top y, bottom y]
	var n: int = WKD_WING_S.size()
	for i in range(n - 1, -1, -1):
		secs.append(_wkd_sec(-1.0, i, top))
	for i in range(1, n):
		secs.append(_wkd_sec(1.0, i, top))
	var keep := _mode
	_mode = M_STONE
	var corner := func(s: Array, side: float, up: bool) -> Vector3:
		var q := _w(float(s[0]), float(s[1]) + float(s[2]) * side)
		return Vector3(q.x, float(s[3]) if up else float(s[4]), q.y)
	for i in secs.size() - 1:
		var s0: Array = secs[i]
		var s1: Array = secs[i + 1]
		var l0: Vector3 = corner.call(s0, -1.0, true)
		var r0: Vector3 = corner.call(s0, 1.0, true)
		var l1: Vector3 = corner.call(s1, -1.0, true)
		var r1: Vector3 = corner.call(s1, 1.0, true)
		var lb0: Vector3 = corner.call(s0, -1.0, false)
		var rb0: Vector3 = corner.call(s0, 1.0, false)
		var lb1: Vector3 = corner.call(s1, -1.0, false)
		var rb1: Vector3 = corner.call(s1, 1.0, false)
		_wkd_face(l0, r0, r1, l1, Vector3.UP, WKD_CONCRETE)
		_wkd_face(lb0, rb0, rb1, lb1, Vector3.DOWN, WKD_UNDER)
		var mid := (l0 + r0 + l1 + r1) * 0.25
		_wkd_face(l0, l1, lb1, lb0, l0 - mid, WKD_EDGE)
		_wkd_face(r0, r1, rb1, rb0, r0 - mid, WKD_EDGE)
	for e in [0, secs.size() - 1]:
		var s: Array = secs[e]
		var out := _a * signf(float(s[0]))
		_wkd_face(corner.call(s, -1.0, true), corner.call(s, 1.0, true), corner.call(s, 1.0, false),
				corner.call(s, -1.0, false), Vector3(out.x, 0.0, out.y), WKD_EDGE)
	_mode = keep


## A wing's section i on the side `dir` (-1 west, +1 east).
func _wkd_sec(dir: float, i: int, top: float) -> Array:
	var s: float = WKD_WING_S[i]
	var y := top + 0.45 * s * s
	return [dir * s * WKD_WING, -0.6 + 0.5 * s * dir, float(WKD_WING_HW[i]), y, y - lerpf(0.55, 0.2, s)]


## A quad whose normal is its own geometry's, turned to the side `toward` points to.
func _wkd_face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3, col: Color) -> void:
	var n := (c - a).cross(d - b)
	if n.length() < 1e-6:
		return
	n = n.normalized()
	if n.dot(toward) < 0.0:
		n = -n
	_quad(a, b, c, d, n, col)


## The logo plate: a white octagon of radius r facing `out` with its middle at (c, y), a red arrow
## pointing one way over a blue one pointing back.
func _wkd_logo(c: Vector2, y: float, out: Vector2, r: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var n := Vector3(out.x, 0.0, out.y).normalized()
	var side := Vector3(-n.z, 0.0, n.x)
	var o := Vector3(c.x, y, c.y) + n * 0.03
	var at := func(x: float, h: float, lift: float) -> Vector3:
		return o + side * x + Vector3.UP * h + n * lift
	var ring: Array[Vector3] = []
	for k in 8:
		var t := TAU * (k + 0.5) / 8.0
		ring.append(at.call(cos(t) * r, sin(t) * r, 0.0))
	for k in range(1, 7):
		_tri(ring[0], ring[k], ring[k + 1], n, Color.WHITE, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	for arrow: Array in [[1.0, 0.28, WKD_RED], [-1.0, -0.28, WKD_BLUE]]:
		var d: float = arrow[0]
		var h: float = float(arrow[1]) * r
		var col: Color = arrow[2]
		var w := 0.09 * r
		_quad(at.call(-0.55 * r * d, h - w, 0.02), at.call(0.15 * r * d, h - w, 0.02),
				at.call(0.15 * r * d, h + w, 0.02), at.call(-0.55 * r * d, h + w, 0.02), n, col)
		_tri(at.call(0.15 * r * d, h - 0.22 * r, 0.02), at.call(0.6 * r * d, h, 0.02), at.call(0.15 * r * d, h + 0.22 * r, 0.02),
				n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	_mode = keep


func _build_wkd_ochota(_site: Dictionary) -> void:
	_wkd_och_frame()
	# The platform's top as map_builder draws it (its lowest corner + 0.9 + 0.1).
	var ground := INF
	for a in data.get("platforms", []):
		var q := _pts(a["p"])
		if q.size() >= 3 and Geometry2D.is_point_in_polygon(_o, q):
			for p in q:
				ground = minf(ground, map.terrain_height(p.x, p.y))
	if ground == INF:
		ground = _ground_under(_rect(0.0, 0.0, 20.0, 2.0))
	_g = ground
	var pt := ground + 1.0
	# The slab's top is the street's pavement (build 20, F 2026-12-10, "and this pasaż handlowy
	# nearby"; the 2026-12-06 Ochota findings: dashcam 2026-02 and Street View 2021): the row of
	# kiosks OSM maps as the 5 m "retail" box stands on it at Al. Jerozolimskie's level, over the
	# platform. It hung 0.8 m under the street, bare. The street: the higher rim beside the slab.
	var street_y := -INF
	for v: float in [-(WKD_OCH_HV + 6.0), WKD_OCH_HV + 6.0]:
		for u: float in [-12.0, 0.0, 12.0]:
			var q := _w(u, v)
			street_y = maxf(street_y, map.terrain_height(q.x, q.y))
	var top := maxf(street_y, pt + WKD_OCH_CLEAR + WKD_OCH_SLAB)
	var under := top - WKD_OCH_SLAB
	var none := Color(0, 0, 0, 0)
	# The slab: rough grey edges, brown on top, darker underneath. It reaches from the platform's
	# far edge over the south track to the pavement (F 2026-12-10: the kiosks stand by the road,
	# up on the street's level, not across an open track from it).
	var sv := _wkd_och_street_side()
	var v0 := -sv * WKD_OCH_HV
	var v1 := sv * WKD_OCH_REACH
	var slab := _rect(0.0, (v0 + v1) * 0.5, WKD_OCH_HU, absf(v1 - v0) * 0.5)
	_prism(slab, under, top, WKD_OCH_GREY, WKD_OCH_TOP, M_STONE, M_STONE)
	_soffit(slab, under, WKD_OCH_GREY.darkened(0.3))
	_wkd_och_kiosks(top, sv)
	# The V legs along the platform's middle every 8 m: two raked legs meeting at the floor
	# (their feet down in the platform, so they stand on its ground).
	var u := -20.0
	while u <= 20.5:
		for d: float in [-1.0, 1.0]:
			_mode = M_STONE
			_frustum(_rect(u + d * 0.12, 0.0, 0.14, 0.2), ground, _rect(u + d * 0.78, 0.0, 0.17, 0.22), under,
					WKD_OCH_GREY.lightened(0.05))
		u += 8.0
	# The red-brown edge strips down both sides of the platform, blue benches between the legs.
	_mode = M_STONE
	for v: float in [-2.35, 2.35]:
		_cap(_rect(0.0, v, 25.0, 0.2), pt + 0.03, WKD_OCH_EDGE)
	for b: float in [-16.0, -8.0, 0.0, 8.0, 16.0]:
		_lbox(b, 0.0, 0.9, 0.22, ground, pt + 0.45, WKD_OCH_BENCH, M_STONE, WKD_OCH_BENCH.lightened(0.1))
	# The blue timetable board on two posts.
	_lbox(4.0, 0.0, 0.6, 0.05, pt + 1.0, pt + 2.1, WKD_OCH_BENCH, M_STONE, WKD_OCH_BENCH)
	for s: float in [-0.5, 0.5]:
		_lbox(4.0 + s, 0.0, 0.04, 0.04, ground, pt + 1.0, WKD_BOARD, M_STONE, none)
	# The stair up from the platform's west end to Al. Jerozolimskie and Towarowa: a flight of
	# 0.17 m steps between two low walls, rising west under the slab. It ends short of Towarowa's
	# kerb: a flight that started at the platform's end stood in the carriageway (2027-01-01).
	var street: float = map.terrain_height(_w(-36.0, 3.0).x, _w(-36.0, 3.0).y)
	var rise := maxf(street - pt, 1.0)
	var steps := clampi(ceili(rise / 0.17), 6, 40)
	var tread := 0.3
	var u1 := -WKD_OCH_HU - 1.5
	var u0 := u1 + steps * tread
	for s in steps:
		var y1 := pt + rise * float(s + 1) / steps
		var ua := u0 - s * tread
		var ring := PackedVector2Array([_w(ua, -1.2), _w(ua - tread, -1.2), _w(ua - tread, 1.2), _w(ua, 1.2)])
		y1 = minf(y1, under - 0.05)
		_prism(ring, ground, y1, WKD_OCH_GREY.darkened(0.15), WKD_OCH_GREY.lightened(0.1), M_STONE, M_STONE)
	for v: float in [-1.35, 1.35]:
		var wall := PackedVector2Array([_w(u0, v - 0.15), _w(u1, v - 0.15), _w(u1, v + 0.15), _w(u0, v + 0.15)])
		_prism(wall, ground, under - 0.05, WKD_OCH_GREY, WKD_OCH_GREY.lightened(0.08), M_STONE, M_STONE)
	# A totem with the logo at the stair head.
	_lbox(u1 - 0.4, -0.95, 0.12, 0.12, ground, pt + rise + 2.6, WKD_BOARD, M_STONE, WKD_BOARD)
	var face := _b if _b.dot(BEHIND_FACE) > 0.0 else -_b
	_wkd_logo(_w(u1 - 0.4, -0.95) + face * 0.12, pt + rise + 2.1, face, 0.45)


## The kiosk row on the slab (the 2026-12-06 photo notes: dark flat roofs, glass shopfronts, white
## awnings; F's 3D view 2026-12-10: one long brown roof): glazed fronts under a light fascia and
## a brown roof, cut into WKD_OCH_KIOSKS shops by thin dark piers, a white awning over each front
## on the street side. One stone material and the pavilion glass, no new draw call.
const WKD_OCH_KIOSKS := 9
## The slab's street-side edge (local v, from the platform's middle): the pavement's edge over
## the south track (OSM: the track at 4.0, the footways from 6.1, the kerb at 14.6).
const WKD_OCH_REACH := 7.6
## The kiosks' middle and half width across: over the south track, their back to the platform.
const WKD_OCH_KIOSK_V := 3.9
const WKD_OCH_KIOSK_HV := 3.3
const WKD_OCH_SHOP_H := 2.8
const WKD_OCH_FASCIA := Color("#d9d4c8")
const WKD_OCH_ROOF := Color("#6b4b3c")
const WKD_OCH_AWNING := Color("#eeeeea")
func _wkd_och_kiosks(top: float, sv: float) -> void:
	var hu := WKD_OCH_HU - 0.6
	var hv := WKD_OCH_KIOSK_HV
	var cv := sv * WKD_OCH_KIOSK_V
	var body := _rect(0.0, cv, hu, hv)
	var keep := _mode
	_mode = M_PAVILION
	_prism(body, top, top + WKD_OCH_SHOP_H, OCH_GLASS, Color(0, 0, 0, 0), M_PAVILION, M_STONE)
	_mode = M_STONE
	_prism(_rect(0.0, cv, hu + 0.15, hv + 0.15), top + WKD_OCH_SHOP_H, top + WKD_OCH_SHOP_H + 0.7,
			WKD_OCH_FASCIA, WKD_OCH_ROOF, M_STONE, M_STONE)
	for k in WKD_OCH_KIOSKS + 1:
		var u := -hu + 2.0 * hu * float(k) / WKD_OCH_KIOSKS
		_prism(_rect(u, cv, 0.12, hv + 0.05), top, top + WKD_OCH_SHOP_H, OCH_FRAME, OCH_FRAME, M_STONE, M_STONE)
	for k in WKD_OCH_KIOSKS:
		var u := -hu + 2.0 * hu * (float(k) + 0.5) / WKD_OCH_KIOSKS
		_prism(_rect(u, cv + sv * (hv + 0.6), hu / WKD_OCH_KIOSKS - 0.35, 0.6), top + 2.3, top + 2.42,
				WKD_OCH_AWNING, WKD_OCH_AWNING, M_STONE, M_STONE)
	_mode = keep
	_collide_span(body, top, top + WKD_OCH_SHOP_H)


## +1 or -1: the side (local v) where the street lies, the higher ground beside the slab.
func _wkd_och_street_side() -> float:
	var a := _w(0.0, -(WKD_OCH_HV + 8.0))
	var b := _w(0.0, WKD_OCH_HV + 8.0)
	return -1.0 if map.terrain_height(a.x, a.y) > map.terrain_height(b.x, b.y) else 1.0


# --- Warszawa Wschodnia suburban hall (docs/landmarks/specs/wschodnia_podm.md) -----------------

## The Lubelska hall and its service rooms sit south of the tracks, below the main station site.
func _build_wschodnia_podm(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_o = Vector2(1946.3, -1866.7)  # rear wall's west end, beside Koleje Mazowieckie
	_a = (Vector2(1980.9, -1884.3) - _o).normalized()
	_b = Vector2(-_a.y, _a.x)
	var street := _w(18.5, 23.3)
	_g = map.terrain_height(street.x, street.y)
	_mode = M_STONE

	var stone := Color("#b8ada0")
	var flat_roof := Color("#6e6863")
	var rear := _lrect(Rect2(0.0, 0.0, 34.35, 8.8))
	var east := _lpoly([[34.35, 0.0], [38.82, 0.0], [38.94, 9.03], [34.35, 9.05]])
	var rear_projection := _lpoly([[8.45, -6.69], [15.43, -6.51], [15.34, 0.06], [8.5, 0.06]])
	var hall := _lpoly([[2.59, 8.8], [34.34, 8.8], [32.87, 18.97], [4.25, 18.99]])
	_prism(rear, _ground_under(rear) - 0.6, _g + 4.3, stone, flat_roof)
	_prism(east, _ground_under(east) - 0.6, _g + 3.8, stone, Color("#807268"))
	_prism(rear_projection, _ground_under(rear_projection) - 0.6, _g + 3.4, stone.darkened(0.12), flat_roof.darkened(0.18))
	_prism(hall, _g - 0.5, _g + 4.48, stone.darkened(0.18), Color.TRANSPARENT)

	# The forecourt rises under a canopy whose fascia stays level across all nine folds.
	for step in 3:
		var reach := 4.4 - step * 1.25
		var stair := _lrect(Rect2(3.95 + step * 0.17, 18.78, 29.25 - step * 0.34, reach))
		var y0 := _g - 0.25 if step == 0 else _g + step * 0.23
		_prism(stair, y0, _g + (step + 1) * 0.23, stone.darkened(0.12), stone)
	_wschodnia_podm_roof()
	_lbox(11.6, 3.5, 3.5, 1.15, _g + 4.3, _g + 5.05, stone.darkened(0.08), M_STONE, Color("#89766a"))
	_lbox(5.9, 3.3, 0.95, 0.57, _g + 4.3, _g + 4.9, stone)
	_lbox(28.8, 3.4, 1.15, 0.8, _g + 4.3, _g + 4.78, flat_roof.lightened(0.16))

	_collide(outline)
	_collide(rear_projection)
	_wschodnia_podm_facades(hall, east, stone)


## Each fold has a long rising back and a smaller front peak. Their height break forms
## a triangular face above the front slope, while both slopes taper into the same valleys.
func _wschodnia_podm_roof() -> void:
	var eave := _g + 4.8
	var soffit_y := _g + 4.48
	# The orthophoto confirms the taper from the service bar to the street.
	var slab := _lpoly([[2.1, 6.4], [35.0, 6.4], [31.9, 25.9], [5.1, 25.9]])
	var concrete := Color("#8c867a")
	var fascia := Color("#4b4842")
	_prism(slab, soffit_y, eave, fascia, Color.TRANSPARENT)
	_quad(Vector3(slab[0].x, soffit_y, slab[0].y), Vector3(slab[1].x, soffit_y, slab[1].y),
			Vector3(slab[2].x, soffit_y, slab[2].y), Vector3(slab[3].x, soffit_y, slab[3].y),
			Vector3.DOWN, concrete.lightened(0.16))

	var ridge := (18.8 - 6.4) / (25.9 - 6.4)
	var south := Vector3(_b.x, 0.0, _b.y)
	var roof_uv := Vector2(-10, -10)
	for bay in 9:
		var start := float(bay) / 9.0
		var end := float(bay + 1) / 9.0
		var back_left := slab[0].lerp(slab[1], start)
		var back_right := slab[0].lerp(slab[1], end)
		var front_left := slab[3].lerp(slab[2], start)
		var front_right := slab[3].lerp(slab[2], end)
		var lo := back_left.lerp(front_left, ridge)
		var hi := back_right.lerp(front_right, ridge)
		var peak := (lo + hi) * 0.5
		var l := Vector3(lo.x, eave, lo.y)
		var r := Vector3(hi.x, eave, hi.y)
		var tall := Vector3(peak.x, _g + 7.1, peak.y)
		var low := Vector3(peak.x, _g + 5.85, peak.y)
		var a := Vector3(back_left.x, eave, back_left.y)
		var b := Vector3(back_right.x, eave, back_right.y)
		var c := Vector3(front_right.x, eave, front_right.y)
		var d := Vector3(front_left.x, eave, front_left.y)
		for tri: Array in [[a, b, tall], [a, tall, l], [b, r, tall], [l, low, d], [r, c, low], [d, low, c]]:
			var p: Vector3 = tri[0]
			var q: Vector3 = tri[1]
			var s: Vector3 = tri[2]
			var normal := (q - p).cross(s - p).normalized()
			if normal.y < 0.0:
				normal = -normal
			_tri(p, q, s, normal, concrete, roof_uv, roof_uv, roof_uv, -1.0)
		var ridge_face := Color("#bcbfb5")
		_tri(l, low, tall, south, ridge_face, roof_uv, roof_uv, roof_uv, -1.0)
		_tri(tall, low, r, south, ridge_face, roof_uv, roof_uv, roof_uv, -1.0)


## Full-height concourse glazing under the cantilever, with the diagonal supports outboard.
func _wschodnia_podm_facades(hall: PackedVector2Array, east: PackedVector2Array, stone: Color) -> void:
	var canopy_a := _w(5.1, 25.9)
	var canopy_b := _w(31.9, 25.9)
	var steel := Color("#4b4842")
	var mullion := Color("#777e68")
	var glass := Color("#626c6b")
	var concourse := Color("#82766a")
	var width := kit_front_out(hall[2], hall[3], _out(hall, hall[2], hall[3]))
	kit_night("glass_lantern", 4.8)
	kit_face(-0.075)
	kit_lobby(0.16, width - 0.16, 4.33, concourse)
	kit_face(0.0)
	_kquad(0.13, width - 0.13, _g + 0.1, _g + 0.83, 0.085, steel)
	_kquad(0.13, width - 0.13, _g + 2.48, _g + 2.59, 0.095, mullion)
	kit_shade(0.12, width - 0.12, _g + 4.47, 0.12, stone)
	var rhythm := [1.0, 1.0, 1.0, 1.2, 1.35, 1.2, 1.0, 1.0, 1.0]
	var bays := kit_rhythm(0.18, width - 0.18, rhythm)
	var unit := (width - 0.36) / 9.75
	kit_face(0.102)
	for i in bays.size():
		var u := bays[i]
		var band := unit * float(rhythm[i])
		var divisions := 4 if i in [3, 4, 5] else 5
		var left := u - band * 0.5
		for light in divisions:
			var m := left + band * float(light) / divisions
			kit_lesenes(m, m, _g + 0.8, _g + 4.35, 1, mullion, 0.095)
		for side: float in [-1.0, 1.0]:
			var foot := _w(u + side * 0.13, 0.5)
			var head := _w(u + side * band * 0.43, 0.86)
			_beam(Vector3(foot.x, _g + 0.665, foot.y), Vector3(head.x, _g + 4.53, head.y), 0.19, steel, false)
	kit_lesenes(width - 0.18, width - 0.18, _g + 0.8, _g + 4.35, 1, mullion, 0.095)

	# The short returns have a raised stone apron below eight panes. The remainder is blank.
	for edge in [1, 3]:
		var next: int = (edge + 1) % 4
		width = kit_front_out(hall[edge], hall[next], _out(hall, hall[edge], hall[next]))
		kit_night("glass_lantern", 4.8)
		var weights := [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, -2.0] if edge == 1 else [
				-2.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
		var lights := kit_rhythm(0.12, width - 0.12, weights)
		var pane := (width - 0.24) / 10.0
		kit_curtain(lights[0] - pane * 0.5, lights[-1] + pane * 0.5,
				_g + 1.26, _g + 4.33, pane, 3.07, glass, mullion.darkened(0.2), steel)
		kit_shade(0.12, width - 0.12, _g + 4.46, 0.12, stone)

	for edge in [1, 2]:
		var next: int = edge + 1
		width = kit_front_out(east[edge], east[next], _out(east, east[edge], east[next]))
		kit_joints(0.14, width - 0.14, _g + 0.12, _g + 3.67, width, 1.05, stone)

	width = kit_front(canopy_a, canopy_b)
	kit_face(-0.095)
	kit_edge_line(Vector2(width * 0.32, _g + 4.44), Vector2(width * 0.68, _g + 4.44),
			Color("#fff0d3"), 0.085)
	_wschodnia_podm_letters(width)


## Merge contiguous pixels of the common font into flat, softly lit letters on the roof edge.
func _wschodnia_podm_letters(width: float) -> void:
	var name_line := "WARSZAWA WSCHODNIA"
	var pixel_w := 0.16
	var pixel_h := 0.094
	var start := (width - PixelFont.width(name_line) * pixel_w) * 0.5
	var top := _g + 4.81 + 7.0 * pixel_h
	var colour := Color("#eceae3")
	for ch: String in name_line:
		var pixels: Array[Vector2i] = PixelFont.pixels(ch)
		while not pixels.is_empty():
			var p := pixels[0]
			var w := 1
			while pixels.has(p + Vector2i(w, 0)):
				w += 1
			var h := 1
			while range(w).all(func(x: int) -> bool: return pixels.has(p + Vector2i(x, h))):
				h += 1
			for y in h:
				for x in w:
					pixels.erase(p + Vector2i(x, y))
			var y1 := top - (p.y - PixelFont.BODY) * pixel_h
			_kquad(start + p.x * pixel_w, start + (p.x + w) * pixel_w,
					y1 - h * pixel_h, y1, -0.035, colour, M_LAMP)
		start += (PixelFont.char_width(ch) + PixelFont.GAP) * pixel_w
