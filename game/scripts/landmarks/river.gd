extends "res://scripts/landmarks/railway.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the Vistula: the bridges'
## towers, Most Świętokrzyski, the boulevards and their dressing, the barges, the marina and Port
## Czerniakowski. Moved as it was from the one big file. landmarks.gd is the class the game makes;
## every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd,
## then the areas in the order of landmarks.gd's `extends` chain), so code here may use this file,
## common.gd and the facade kit, never another area: a helper two areas need goes to common.gd.
## Most Poniatowskiego's four towers, two at each end of the river span: OpenStreetMap
## maps their outlines (no heights), each twice. Loop 3b (R7): the bake seats them
## (tools/bake_structures.py `towers`: the outline by the deck, trimmed clear of the road
## corridors and lanes, base at the boulevard, deck height from the solved profile, and a
## zone of both outlines grown 6 m, so the second outline is no longer drawn as a building
## fused into the tower); the search below is the fallback for a map baked before that.
func _find_towers() -> void:
	var seated: Array = data.get("towers", [])
	if seated.size() == 4:
		var zones: Array = []
		for t: Dictionary in seated:
			zones.append(_pts(t["zone"]))
		_add_site("poniatowski", zones)
		sites[-1]["towers"] = seated
		return
	var found: Array[PackedVector2Array] = []
	for area in [Rect2(910, -165, 40, 60), Rect2(1398, -332, 45, 65)]:
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() < 3 or not area.has_point(_centre(q)):
				continue
			var lo := q[0]
			var hi := q[0]
			for v in q:
				lo = lo.min(v)
				hi = hi.max(v)
			var span := (hi - lo).length()
			if span < 7.0 or span > 24.0:
				continue
			var same := false
			for f in found:
				if _centre(f).distance_to(_centre(q)) < 9.0:
					same = true
					break
			if not same:
				found.append(q)
	if found.size() == 4:
		var zone: Array = []
		for f in found:
			zone.append(Geometry2D.offset_polygon(f, 3.0)[0])
		_add_site("poniatowski", zone)


# --- The Powiśle boulevards: the riverside Syrenka, Dworzec Wodny, Kaskada (2026-11-01) -----------

## The Powiśle Syrenka (spec docs/landmarks/specs/syrenka_powisle.md; rebuilt 2026-11-20 from F's
## photos, the GUGiK orthophoto and the monument's record): she stands at the edge of the upper
## boulevard by Centrum Nauki Kopernik, over Tunel Wisłostrady, where the ground drops to the
## lower boulevard by the river, 17 m north-west of the metro's stair. Ludwika Nitschowa's 2.75 m
## bronze on a pedestal of three sandstone blocks in a sandstone fountain basin (6 m in all); the
## basin's front is a sandstone wall down the slope with three bronze spouts in arched niches
## that pour into a dark water strip at its foot, cobbled slopes either side. Measured on the
## orthophoto (52.24027 N, 21.03209 E) and OSM's basin (the mapped `water` ring and its stone
## wall, 10.2 x 4.8 m: the frame below is that ring's centre and axes, so the basin covers the map's
## pond); she faces down the slope, to the river and the bridge. Until 2026-11-20 she stood 48 m
## east on the lower promenade, where the bake's guessed point (OSM maps no artwork there) had
## put her egg.
const POWISLE_SYRENKA := Vector2(550.8, -692.0)
## Down the slope (u: to the lower boulevard and the river) and along the edge (v: her right).
const POWISLE_SYRENKA_FWD := Vector2(0.755, -0.656)
const POWISLE_SYRENKA_YAW := -0.855  # atan2(-fwd.x, -fwd.y), as eggs.gd turns her node
const POWISLE_SAND := Color("#cdb48a")
const POWISLE_SAND_HI := Color("#dcc8a2")
const POWISLE_SAND_LO := Color("#b39a73")
const POWISLE_JOINT := Color("#9a8462")
const POWISLE_SETTS := Color("#5d5f63")
const POWISLE_WATER := Color("#3f6f86")
const POWISLE_SPILL := Color("#bfe6f2")
## The basin (u from the back to the front wall's face, v half width) and the wall's foot.
const POWISLE_BASIN_U0 := -2.45
const POWISLE_BASIN_U1 := 2.45
const POWISLE_HALF_V := 5.15
const POWISLE_FRONT_U := 3.7
const WODNY_REACH := 60.0
const WODNY_AT := Vector2(632.0, -680.0)
const KASKADA_AT := Vector2(755.0, -521.0)
const BOAT_TIMBER := Color("#8e6b47")
const BOAT_TIMBER_HI := Color("#a98259")
const BOAT_GLASS := Color("#9dc0cc")


func _find_bulwary() -> void:
	_o = POWISLE_SYRENKA
	_a = POWISLE_SYRENKA_FWD
	_b = Vector2(-_a.y, _a.x)
	_add_site("syrenka_powisle", [_rect((POWISLE_BASIN_U0 + POWISLE_FRONT_U + 2.6) * 0.5, 0.0,
			(POWISLE_FRONT_U + 2.6 - POWISLE_BASIN_U0) * 0.5, POWISLE_HALF_V + 3.6)])
	var wodny := _landmark_near("Dworzec Wodny", WODNY_AT, WODNY_REACH)
	if wodny.size() >= 3:
		_add_site("dworzec_wodny", [wodny])
	var kaskada := _landmark_near("Kaskada", KASKADA_AT, WODNY_REACH)
	if kaskada.size() >= 3:
		_add_site("kaskada", [kaskada])


## The monument: the basin on the upper level (sandstone rim, water lit cool at night), the three
## pedestal blocks and the bronze, the front wall down to the lower ground with its spouts and
## the water strip, and the cobbled slopes either side draped on the ground.
func _build_syrenka_powisle(_site: Dictionary) -> void:
	_o = POWISLE_SYRENKA
	_a = POWISLE_SYRENKA_FWD
	_b = Vector2(-_a.y, _a.x)
	_walls.clear()
	_caps.clear()
	var at := func(u: float, v: float) -> float:
		var p := _w(u, v)
		return map.terrain_height(p.x, p.y)
	# The upper boulevard's height behind the basin, the lower one at the wall's foot.
	var g: float = maxf(at.call(POWISLE_BASIN_U0 - 0.6, 0.0), at.call(0.0, 0.0))
	var foot: float = minf(at.call(POWISLE_FRONT_U + 0.4, 0.0), g - 0.9)
	_g = g
	var hv := POWISLE_HALF_V
	var water := g + 0.18
	var rim := g + 0.5
	_mode = M_STONE
	# The basin: a sandstone body under the water (it hides the ground's slope), the rim round it.
	var bu0 := POWISLE_BASIN_U0
	var bu1 := POWISLE_BASIN_U1
	var bc := (bu0 + bu1) * 0.5
	var bh := (bu1 - bu0) * 0.5
	_lbox(bc, 0.0, bh, hv, foot - 0.3, water, POWISLE_SAND_LO, M_STONE, POWISLE_WATER)
	_lbox(bu0 + 0.2, 0.0, 0.2, hv, water - 0.05, rim, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	for s: float in [-1.0, 1.0]:
		_lbox(bc, s * (hv - 0.2), bh - 0.4, 0.2, water - 0.05, rim, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	# The front: a lower sandstone ledge (the basin spills over it), then the wall down to the foot.
	var fu := POWISLE_FRONT_U
	var ledge := g - 0.35
	_lbox((bu1 + fu) * 0.5, 0.0, (fu - bu1) * 0.5, hv, foot - 0.3, ledge, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	_lbox(bu1 + 0.15, 0.0, 0.15, hv, ledge, rim - 0.12, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	# The ashlar courses on the wall's face, a hair proud of it.
	var face := Vector2(_a.x, _a.y)
	var y := foot + 0.45
	var course := 0
	while y < ledge - 0.1:
		var off := 0.0 if course % 2 == 0 else 0.6
		_wall(_w(fu + 0.012, -hv), _w(fu + 0.012, hv), y - 0.025, y + 0.025, face, POWISLE_JOINT)
		for k in range(0, 10):
			var vv := -hv + 0.6 + off + k * 1.2
			if vv < hv - 0.1:
				_wall(_w(fu + 0.012, vv - 0.02), _w(fu + 0.012, vv + 0.02), y + 0.025, minf(y + 0.45, ledge), face, POWISLE_JOINT)
		y += 0.47
		course += 1
	# Three arched niches with a bronze spout each, the water pouring into the strip below (lit at
	# night, as the spouts are). A thin sill caps the wall.
	_lbox(fu + 0.06, 0.0, 0.08, hv + 0.06, ledge - 0.1, ledge + 0.02, POWISLE_SAND_HI)
	for k in 3:
		var vv := -2.6 + k * 2.6
		var n0 := foot + 0.1
		var n1 := minf(foot + 1.0, ledge - 0.2)
		_wall(_w(fu + 0.02, vv - 0.32), _w(fu + 0.02, vv + 0.32), n0, n1, face, POWISLE_SAND_LO.darkened(0.45))
		_wall(_w(fu + 0.02, vv - 0.22), _w(fu + 0.02, vv + 0.22), n1, n1 + 0.14, face, POWISLE_SAND_LO.darkened(0.45))
		var lip := n1 - 0.12
		_beam(Vector3(_w(fu, vv).x, lip, _w(fu, vv).y), Vector3(_w(fu + 0.3, vv).x, lip - 0.03, _w(fu + 0.3, vv).y), 0.1, RYNEK_BRONZE_SHADE)
		var spill := _w(fu + 0.42, vv)
		_beam(Vector3(spill.x, lip - 0.05, spill.y), Vector3(_w(fu + 0.55, vv).x, foot + 0.06, _w(fu + 0.55, vv).y), 0.12, POWISLE_SPILL, false, M_LAMP)
	# The water strip at the foot: dark wet granite with a cool sheen, draped on the ground.
	_no_roof = true
	_drape(fu, fu + 2.4, -hv, hv, 0.035, POWISLE_WATER.darkened(0.35), 0.6, 0.0)
	# The cobbled slopes either side of the wall, from the hedges at the basin's ends down to the lower boulevard.
	for s: float in [-1.0, 1.0]:
		_drape(-0.8, fu + 2.4, s * hv, s * (hv + 3.4), 0.05, POWISLE_SETTS, 0.5, 0.08)
	_no_roof = false
	# The pedestal: a footing, the tall block, the cap; then the bronze rock with its waves.
	var pu := -0.3
	_lbox(pu, 0.0, 1.4, 1.2, water - 0.05, g + 1.0, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	_lbox(pu, 0.0, 0.95, 0.8, g + 1.0, g + 2.55, POWISLE_SAND_HI, M_STONE, POWISLE_SAND_HI)
	_lbox(pu, 0.0, 1.1, 0.95, g + 2.55, g + 2.85, POWISLE_SAND, M_STONE, POWISLE_SAND_HI.lightened(0.04))
	_lbox(pu, 0.0, 0.88, 0.68, g + 2.85, g + 3.3, RYNEK_BRONZE_SHADE, M_STONE, RYNEK_BRONZE)
	for k in 3:
		var wu := pu + 0.89
		_beam(Vector3(_w(wu, -0.6 + k * 0.6).x, g + 2.95 + k * 0.08, _w(wu, -0.6 + k * 0.6).y),
				Vector3(_w(wu, -0.3 + k * 0.6).x, g + 3.12, _w(wu, -0.3 + k * 0.6).y), 0.05, RYNEK_BRONZE_HI)
	# The basin's ring of small jets round the footing (Google Maps photo at dusk, 2023): short
	# white plumes out of the water, lit at night as the spouts are.
	for k in 12:
		var ang := TAU * float(k) / 12.0
		var jp := _w(pu + 1.9 * cos(ang), 3.4 * sin(ang))
		_beam(Vector3(jp.x, water, jp.y), Vector3(jp.x, water + 0.45 + 0.15 * float(k % 2), jp.y), 0.07, POWISLE_SPILL, false, M_LAMP)
	var keep_o := _o
	_o = _w(pu, 0.0)
	_syrenka_powisle_figure(g + 3.3)
	_o = keep_o
	_collide(_rect((bu0 + fu) * 0.5, 0.0, (fu - bu0) * 0.5, hv))


## A sheet laid on the ground over the local box u0..u1 x v0..v1, `lift` m over it, in 1 m cells:
## `col`, every other cell's shade `chk` darker (setts) and, when `rows` > 0, a lighter joint
## line along v every `rows` of a cell. Not solid, not in the roof grid (the caller sets _no_roof).
func _drape(u0: float, u1: float, v0: float, v1: float, lift: float, col: Color, cell: float, chk: float) -> void:
	var nu := maxi(1, ceili(absf(u1 - u0) / cell))
	var nv := maxi(1, ceili(absf(v1 - v0) / cell))
	var keep := _mode
	_mode = M_STONE
	for i in nu:
		for j in nv:
			var ua := lerpf(u0, u1, float(i) / nu)
			var ub := lerpf(u0, u1, float(i + 1) / nu)
			var va := lerpf(v0, v1, float(j) / nv)
			var vb := lerpf(v0, v1, float(j + 1) / nv)
			var q: Array[Vector3] = []
			for uv: Vector2 in [Vector2(ua, va), Vector2(ub, va), Vector2(ub, vb), Vector2(ua, vb)]:
				var p := _w(uv.x, uv.y)
				q.append(Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y))
			var shade := col if (i + j) % 2 == 0 else col.darkened(chk)
			var n := (q[1] - q[0]).cross(q[3] - q[0]).normalized()
			if n.y < 0.0:
				n = -n
			_quad(q[0], q[1], q[2], q[3], n, shade)
	_mode = keep


## The bronze, 2.75 m as cast, drawn 1.15 times so she reads from the camera: kneeling on her
## scaled tail on the wave rock, the tail sweeping round to her left and up behind into a broad
## fan; the round shield (the eagle in its face) on her left forearm before her hip; the right arm
## raised with the broad straight sword held level over her head, the blade to her left; the hair
## in a bun at the nape. `y` is the rock's top; the frame is _o/_a/_b (u forward, v her right).
func _syrenka_powisle_figure(y: float) -> void:
	var bz := RYNEK_BRONZE
	var sh := RYNEK_BRONZE_SHADE
	var dp := RYNEK_BRONZE_DEEP
	var hi := RYNEK_BRONZE_HI
	var none := Color(0, 0, 0, 0)
	var k := 1.15
	var pt := func(u: float, v: float, h: float) -> Vector3:
		var w := _w(u * k, v * k)
		return Vector3(w.x, y + h * k, w.y)
	# The fish body: from the hips down and forward onto the rock, then round her left side and
	# up behind her into the fan.
	_beam(pt.call(0.0, 0.0, 0.95), pt.call(0.18, 0.05, 0.45), 0.5 * k, sh)
	_beam(pt.call(0.18, 0.05, 0.45), pt.call(0.12, -0.15, 0.12), 0.46 * k, bz)
	_beam(pt.call(0.12, -0.15, 0.12), pt.call(-0.25, -0.45, 0.12), 0.38 * k, sh)
	_beam(pt.call(-0.25, -0.45, 0.12), pt.call(-0.5, -0.45, 0.55), 0.3 * k, bz)
	_beam(pt.call(-0.5, -0.45, 0.55), pt.call(-0.55, -0.35, 1.0), 0.22 * k, sh)
	# The fan: ribbed fins spread up and out from the tail's end.
	var root: Vector3 = pt.call(-0.55, -0.35, 1.0)
	for f in 5:
		var t := float(f) / 4.0
		_beam(root, pt.call(-0.75 + 0.1 * t, -0.75 + 0.7 * t, 1.55 - 0.15 * absf(t - 0.5)), 0.1 * k, hi if f % 2 == 0 else bz)
	# Scales: a few lighter bands across the fish body.
	for s in 3:
		var hs := 0.3 + s * 0.2
		_beam(pt.call(0.08, -0.3, hs), pt.call(0.08, 0.28, hs), 0.04 * k, hi)
	# Hips, waist, chest and shoulders.
	_mode = M_STONE
	var fr := func(cu: float, cv: float, hu: float, hv: float) -> PackedVector2Array:
		return _rect(cu * k, cv * k, hu * k, hv * k)
	_frustum(fr.call(0.0, 0.0, 0.17, 0.24), y + 0.9 * k, fr.call(0.0, 0.0, 0.14, 0.19), y + 1.3 * k, bz)
	_frustum(fr.call(0.0, 0.0, 0.14, 0.19), y + 1.3 * k, fr.call(0.01, 0.0, 0.16, 0.23), y + 1.72 * k, bz.lightened(0.04), bz)
	_frustum(fr.call(0.01, 0.0, 0.16, 0.23), y + 1.72 * k, fr.call(0.0, 0.0, 0.12, 0.26), y + 1.88 * k, bz, bz)
	# Breasts, a touch of shade under them.
	for s: float in [-0.1, 0.1]:
		_beam(pt.call(0.12, s, 1.6), pt.call(0.2, s, 1.58), 0.11 * k, bz.lightened(0.06))
	# Neck, head, the bun at her nape.
	_prism(fr.call(0.0, 0.0, 0.05, 0.05), y + 1.88 * k, y + 1.98 * k, bz, none, M_STONE)
	_prism(fr.call(0.02, 0.0, 0.1, 0.09), y + 1.98 * k, y + 2.24 * k, bz.lightened(0.05), dp, M_STONE, M_STONE)
	_beam(pt.call(-0.1, 0.0, 2.04), pt.call(-0.16, 0.0, 2.16), 0.13 * k, dp)
	# The right arm: up past her head to the fist; the sword level over her head, blade to her left.
	var fist: Vector3 = pt.call(-0.02, 0.12, 2.62)
	_beam(pt.call(0.0, 0.26, 1.84), pt.call(-0.04, 0.36, 2.2), 0.1 * k, bz)
	_beam(pt.call(-0.04, 0.36, 2.2), fist, 0.09 * k, bz)
	_beam(fist + Vector3.UP * 0.02, pt.call(-0.02, -0.95, 2.66), 0.1 * k, hi)
	_beam(fist, pt.call(-0.02, 0.28, 2.6), 0.05 * k, sh)
	# The left arm down to the shield, held before her left hip, the face turned out.
	var hand: Vector3 = pt.call(0.22, -0.3, 1.3)
	_beam(pt.call(0.0, -0.26, 1.84), pt.call(0.08, -0.36, 1.5), 0.1 * k, bz)
	_beam(pt.call(0.08, -0.36, 1.5), hand, 0.09 * k, bz)
	var out := (Vector3(_a.x, 0.0, _a.y) * 0.9 - Vector3(_b.x, 0.0, _b.y) * 0.35).normalized()
	_disc(hand + out * 0.04, out, 0.46 * k, 14, sh)
	_disc(hand + out * 0.07, out, 0.38 * k, 14, bz)
	_disc(hand + out * 0.09, out, 0.14 * k, 8, hi)


## A mapped outline's long axis: the local frame (_o centre, _a along the long side, _b across)
## and the half sizes (x along, y across), from its principal axis, so a rotated strip builds
## square to itself.
func _long_frame(poly: PackedVector2Array) -> Vector2:
	var c := _centre(poly)
	var best := 0.0
	var dir := Vector2.RIGHT
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > best:
			best = e.length()
			dir = e.normalized()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var perp := Vector2(-dir.y, dir.x)
	for q in poly:
		var d := q - c
		lo = Vector2(minf(lo.x, d.dot(dir)), minf(lo.y, d.dot(perp)))
		hi = Vector2(maxf(hi.x, d.dot(dir)), maxf(hi.y, d.dot(perp)))
	_o = c + dir * (lo.x + hi.x) * 0.5 + perp * (lo.y + hi.y) * 0.5
	_a = dir
	_b = perp
	return (hi - lo) * 0.5


## Dworzec Wodny: the Vistula's water station, a low glass-and-timber pavilion on its landing
## stage. The mapped outline (about 40 x 11 m) is the stage: a timber deck on a dark skirt, the
## glass hall on it with timber ends, posts along the water side, a flat timber-edged roof that
## overhangs, a railing round the open deck.
func _build_dworzec_wodny(site: Dictionary) -> void:
	var poly: PackedVector2Array = site["zone"][0]
	_g = _ground_under(poly)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var half := _long_frame(poly)
	var hu := half.x - 0.3
	var hv := half.y - 0.3
	_mode = M_STONE
	_prism(poly, g - 1.5, g + 0.5, Color("#4c5559"), BOAT_TIMBER, M_STONE, M_STONE)
	# The hall, a little off the middle towards the land (+v): glass between timber ends.
	var hall_u := hu - 4.5
	_lbox(0.0, 0.6, hall_u - 0.6, hv - 3.2, g + 0.5, g + 3.5, BOAT_GLASS, M_PAVILION, none)
	for s in [-1.0, 1.0]:
		_lbox(s * (hall_u - 0.3), 0.6, 0.35, hv - 3.1, g + 0.5, g + 3.55, BOAT_TIMBER, M_STONE, BOAT_TIMBER_HI)
	# The posts of the waterside front (-v) and the mullions of the hall.
	for k in 7:
		var u := lerpf(-hall_u + 0.6, hall_u - 0.6, k / 6.0)
		_lbox(u, -hv + 2.6, 0.12, 0.12, g + 0.5, g + 3.55, BOAT_TIMBER_HI, M_STONE, none)
	# The flat roof, overhanging to the water, a timber fascia, a dark membrane.
	_lbox(0.0, -0.4, hall_u + 1.2, hv - 1.4, g + 3.5, g + 3.85, BOAT_TIMBER, M_STONE, Color("#808a89"))
	# The deck's railing round its open edge (the water side and both ends), a post every 4 m.
	for s in [-1.0, 1.0]:
		_lbox(s * (hu - 0.15), 0.0, 0.05, hv, g + 0.5, g + 1.2, Color("#c9ccc9"), M_STONE, none)
	_lbox(0.0, -hv + 0.15, hu, 0.05, g + 0.5, g + 1.2, Color("#c9ccc9"), M_STONE, none)
	for k in 9:
		_lbox(lerpf(-hu, hu, k / 8.0), -hv + 0.15, 0.06, 0.06, g + 0.5, g + 1.25, BOAT_TIMBER_HI, M_STONE, none)
	_collide(poly)


## Kaskada: a vessel moored along the boulevard. The mapped outline (about 46 x 10 m, round at
## both ends) is the hull: a dark skirt under a white top strake, a timber deck, a glazed
## lounge amidships inside a rail, a flat roof with a sun deck and its awning on posts.
func _build_kaskada(site: Dictionary) -> void:
	var poly: PackedVector2Array = site["zone"][0]
	_g = _ground_under(poly)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var half := _long_frame(poly)
	_mode = M_STONE
	_prism(poly, g - 1.6, g + 0.55, Color("#2c3d4f"), none, M_STONE)
	_prism(poly, g + 0.55, g + 1.5, Color("#e5e6e2"), BOAT_TIMBER, M_STONE, M_STONE)
	var deck := Geometry2D.offset_polygon(poly, -0.9, Geometry2D.JOIN_MITER)
	if deck.is_empty():
		_collide(poly)
		return
	var lounge: PackedVector2Array = deck[0]
	var inner := Geometry2D.offset_polygon(lounge, -2.2, Geometry2D.JOIN_MITER)
	if not inner.is_empty():
		lounge = inner[0]
	_prism(lounge, g + 1.5, g + 4.4, BOAT_GLASS, none, M_PAVILION)
	_prism(Geometry2D.offset_polygon(lounge, 0.5, Geometry2D.JOIN_MITER)[0], g + 4.4, g + 4.7, Color("#e5e6e2"), Color("#6a716f"), M_STONE, M_STONE)
	# The sun deck's posts and awning over the stern half, its rail along the roof's edge.
	var hv := minf(half.y - 2.6, 3.0)
	for s in [-1.0, 1.0]:
		for k in 3:
			_lbox(-6.0 - k * 4.0, s * (hv - 0.4), 0.07, 0.07, g + 4.7, g + 6.9, BOAT_TIMBER_HI, M_STONE, none)
	_lbox(-10.0, 0.0, 6.4, hv, g + 6.9, g + 7.05, Color("#f0ede4"), M_STONE, Color("#c8282a"))
	# The bow's mast and the deck's rail posts.
	_lbox(9.0, 0.0, 0.1, 0.1, g + 4.7, g + 9.0, Color("#c9ccc9"), M_STONE, none)
	_collide(poly)


# --- Most Świętokrzyski (the landmarks loop, the user's ask 2026-10-31) --------------------------

## The cable-stayed bridge (2000): one concrete pylon on the Praga bank, in the 2.6 m median
## between the carriageways, leaning back east, and its stays in one plane along the median: a
## fan of 12 over the main span west across the river and 9 back to the east. The decks are
## map_builder's; the deck's height along the axis is its profile from the bake (a parabola
## through its crown, within about a metre). The site is the median strip under the stays, so
## every sector they cross builds them.
const SWIETO_PYLON := Vector2(737.5, -898.4)
const SWIETO_WEST := Vector2(-0.8142, 0.5806)  # along the deck, towards the Old Town bank
const SWIETO_TOP := 70.0                       # the pylon's top (map y)
const SWIETO_LEAN := 7.0                       # its top stands this far back east
const SWIETO_GREY := Color("#cfcdc6")
const SWIETO_STAY := Color("#eef0f0")
func _find_swieto() -> void:
	var across := Vector2(-SWIETO_WEST.y, SWIETO_WEST.x)
	var a := SWIETO_PYLON - SWIETO_WEST * 120.0
	var b := SWIETO_PYLON + SWIETO_WEST * 175.0
	_add_site("swieto", [PackedVector2Array([a - across * 1.2, b - across * 1.2, b + across * 1.2, a + across * 1.2])])


## The deck's top on the median at `s` metres west of the pylon.
func _swieto_deck(s: float) -> float:
	return -7.89 - 0.00007 * (s - 72.0) * (s - 72.0)


func _build_swieto(_site: Dictionary) -> void:
	var w := SWIETO_WEST
	var across := Vector2(-w.y, w.x)
	var deck := _swieto_deck(0.0)
	_g = _ground_under(_circle(SWIETO_PYLON, 2.0, 6))
	# Night plan C8: at night the pylon stands washed in cool white LED from below and the stays
	# glow as white lines (the bridge's own lighting); by day both keep their grey and white.
	kit_flood(FLOOD_COOL)
	# The pylon: a tapering shaft from the ground through the deck to its top, leaning east.
	var ring := func(at: Vector2, half_along: float, half_across: float) -> PackedVector2Array:
		return PackedVector2Array([at - w * half_along - across * half_across, at + w * half_along - across * half_across,
				at + w * half_along + across * half_across, at - w * half_along + across * half_across])
	var foot: PackedVector2Array = ring.call(SWIETO_PYLON, 3.6, 1.15)
	_prism(foot, _g - 1.0, deck, SWIETO_GREY, Color(0, 0, 0, 0), M_STONE)
	var top_at := SWIETO_PYLON - w * SWIETO_LEAN
	_mode = M_STONE
	_frustum(foot, deck, ring.call(top_at, 2.0, 0.85), SWIETO_TOP, SWIETO_GREY, SWIETO_GREY.darkened(0.1))
	# The aviation light on its top, red at night.
	_prism(_circle(top_at, 0.35, 6), SWIETO_TOP, SWIETO_TOP + 0.6, Color(1.0, 0.15, 0.1), Color(1.0, 0.15, 0.1), M_LAMP, M_LAMP)
	# Solid from the ground to the top for the car under the deck, on it and the helicopter: one
	# column round the foot and the leaning top together.
	_collide_span(ring.call(SWIETO_PYLON.lerp(top_at, 0.5), 3.6 + SWIETO_LEAN * 0.5, 1.15), _g - 1.0, SWIETO_TOP)
	# The stays: anchored up the pylon's top 30 m, landing along the median.
	var shaft := func(y: float) -> Vector3:
		var t := (y - deck) / (SWIETO_TOP - deck)
		var p := SWIETO_PYLON.lerp(top_at, t)
		return Vector3(p.x, y, p.y)
	for k in 12:
		var s := 30.0 + k * 11.5
		var land := SWIETO_PYLON + w * s
		# Each stay sits a few cm to the side of the others (z-fighting fix: stays in one plane
		# share their side faces where they cross near the top).
		var off := Vector3(across.x, 0.0, across.y) * (((k * 5) % 13 - 6) * 0.035)
		_beam(shaft.call(SWIETO_TOP - 3.0 - k * 2.3) + off, Vector3(land.x, _swieto_deck(s) + 1.0, land.y) + off, 0.22, SWIETO_STAY, false, M_LAMP)
	for k in 9:
		var s := -(22.0 + k * 10.5)
		var land := SWIETO_PYLON + w * s
		var off := Vector3(across.x, 0.0, across.y) * (((k * 5 + 4) % 13 - 6) * 0.035)
		_beam(shaft.call(SWIETO_TOP - 4.0 - k * 2.6) + off, Vector3(land.x, _swieto_deck(s) + 1.0, land.y) + off, 0.26, SWIETO_STAY, false, M_LAMP)


# --- Most Poniatowskiego's towers ---------------------------------------------------------------

## Built from the Mac photo set (refs/poniatowski, report docs/landmarks/photo-reports/
## poniatowski.md; spec docs/landmarks/specs/poniatowski.md). Each of the four groups on the
## abutments: a crenellated arcaded pavilion along the deck's outer edge (the bake's seat, ~15 x
## 4-5 m), a square shaft at its land end standing out over the lower road, and on the south
## groups a stair turret. Heights over the deck walk: the pavilion's merlons 7.5 m, the shaft's
## cornice 16 m, the belfry's crown 19 m, the corner balls 20 m; below the deck the stone base
## runs down to the boulevard (~9.6 m).
const PT_CREAM := Color("#e8dfc8")
const PT_SHADE := Color("#cfc4a8")
const PT_BASE := Color("#b9b2a2")
const PT_DARK := Color("#3a3640")
const PT_GLASS := Color("#4a5560")
const PT_ROOF := Color("#8f8a80")
## F (2026-11-21, a night photo of the Praga-side tower): the towers' cream walls floodlit warm
## at night (the floodlit-wall mode: lit well up the facade), plain cream by day.
const PT_LIT := M_MEMBRANE + 0.5
## The shaft: half size, and how far its centre stands landwards past the pavilion's land end
## (along) and out from its deck-side face (across). check_roads.py C10 mirrors these.
const PT_SHAFT := 3.5
const PT_SHAFT_U := 0.5
const PT_SHAFT_V := 3.5
## The south groups' stair turret: centre in the seat's frame (land +u, out +v), radius.
const PT_TURRET := Vector3(3.5, 9.5, 2.5)
## The north groups' switchback stair down to the boulevard (OpenStreetMap maps it on both:
## the steps out from the walk, the walls round the stair with their rounded end at v ~11.5,
## the steps back to the shaft's foot; the report's "curved ramp/stair"): a straight flight from
## the pavilion's outer face out to PT_RAMP_C.y, a ramp turning round a half circle (centre
## PT_RAMP_C, radii PT_RAMP_R, the flights as wide as the ring) and a short flight back to
## v = PT_RAMP_END by the shaft, inside parapets PT_RAMP_WALL thick that take in the mapped
## walls. check_roads.py C10 mirrors its collider (PT_RAMP_BOX: u0, u1, v1; v0 = hv).
const PT_RAMP_C := Vector2(3.0, 8.2)
const PT_RAMP_R := Vector2(0.3, 2.95)
const PT_RAMP_WALL := 0.6
const PT_RAMP_END := 5.6
const PT_RAMP_BOX := Vector3(-0.6, 6.6, 11.8)


func _build_towers(site: Dictionary) -> void:
	var seats: Array = site.get("towers", [])
	var count: int = seats.size() if not seats.is_empty() else (site["zone"] as Array).size()
	var cs: Array[Vector2] = []
	var axes: Array[Vector2] = []
	var hus: Array[float] = []
	var hvs: Array[float] = []
	var gs: Array[float] = []
	var decks: Array[float] = []
	for n in count:
		if not seats.is_empty():
			# Loop 3b (R7): the bake's seat.
			var t: Dictionary = seats[n]
			cs.append(Vector2(float(t["c"][0]), float(t["c"][1])))
			axes.append(Vector2(float(t["a"][0]), float(t["a"][1])))
			hus.append(float(t["hu"]))
			hvs.append(float(t["hv"]))
			gs.append(float(t["base"]))
			decks.append(float(t["deck"]))
			continue
		var poly: PackedVector2Array = Geometry2D.offset_polygon(site["zone"][n], -3.0)[0]
		var c := _centre(poly)
		var best := 0.0
		var ax := Vector2.RIGHT
		for i in poly.size():
			var e := poly[(i + 1) % poly.size()] - poly[i]
			if e.length() > best:
				best = e.length()
				ax = e.normalized()
		var hu := 0.0
		var hv := 0.0
		for q in poly:
			hu = maxf(hu, absf((q - c).dot(ax)))
			hv = maxf(hv, absf((q - c).dot(Vector2(-ax.y, ax.x))))
		var deck: float = map.terrain_height(c.x, c.y)
		for d in [Vector2(14, 0), Vector2(-14, 0), Vector2(0, 14), Vector2(0, -14)]:
			deck = maxf(deck, map.ground_height(c.x + d.x, c.y + d.y))
		cs.append(c)
		axes.append(ax)
		hus.append(minf(hu, 8.0))
		hvs.append(minf(hv, 3.0))
		gs.append(map.terrain_height(c.x, c.y))
		decks.append(deck)
	var mid := Vector2.ZERO
	for c in cs:
		mid += c / maxf(cs.size(), 1)
	for n in count:
		var c: Vector2 = cs[n]
		# The frame: +u towards the land, +v out away from the deck (from the pair's middle).
		var pair := c
		var near := INF
		for m in count:
			if m != n and cs[m].distance_to(c) < near:
				near = cs[m].distance_to(c)
				pair = (cs[m] + c) * 0.5
		_a = axes[n] * (1.0 if (c - mid).dot(axes[n]) > 0.0 else -1.0)
		_b = Vector2(-_a.y, _a.x)
		if (c - pair).dot(_b) < 0.0:
			_b = -_b
		_o = c
		_g = gs[n]
		_pt_group(hus[n], hvs[n], gs[n], decks[n], c.y > pair.y)


## One tower group in the frame _pt_group's caller set: the pavilion u -hu..hu, v -hv..hv
## (v = -hv the deck side), the shaft and, on a south group, the stair turret.
func _pt_group(hu: float, hv: float, g: float, deck: float, south: bool) -> void:
	var d := deck
	# The pavilion: grey stone base to the deck, cream walls, a string course, merlons to 7.5 m.
	_lbox(0.0, 0.0, hu + 0.3, hv + 0.3, g - 0.5, d, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, hu, hv, d, d + 5.6, PT_CREAM, PT_LIT, PT_ROOF)
	_lbox(0.0, 0.0, hu + 0.15, hv + 0.15, d + 4.5, d + 4.9, PT_SHADE, PT_LIT)
	_attic(_rect(0.0, 0.0, hu, hv), d + 5.6, 1.9, PT_CREAM)
	# The arcade: round arches on short columns open to the walk; glazed arched windows to the river.
	# F's look check (2026-11-03): "strengthen the pavilion arcades": the bays read flat, so each
	# bay now stands between piers 0.35 m proud on both faces (photo 14's square piers), the walk's
	# arches open taller and wider with a keystone, and an impost band and a plinth run along.
	var bays := maxi(3, roundi(2.0 * hu / 3.0))
	var bay := 2.0 * hu / bays
	for k in bays:
		var u := -hu + (k + 0.5) * bay
		_arch_panel(_w(u, -hv), _a, -_b, bay * 0.4, d, d + 3.7 - bay * 0.4, PT_DARK, 0.04, M_STONE)
		_arch_panel(_w(u, hv), _a, _b, bay * 0.32, d + 0.9, d + 3.5 - bay * 0.32, PT_GLASS, 0.04, M_PAVILION)
		for side: float in [-1.0, 1.0]:
			_lbox(u, side * (hv + 0.12), 0.18, 0.12, d + 3.55, d + 4.15, PT_SHADE, PT_LIT)
	for k in bays + 1:
		var u := -hu + k * bay
		for side: float in [-1.0, 1.0]:
			_lbox(u, side * (hv + 0.17), 0.3, 0.17, d, d + 4.5, PT_SHADE, PT_LIT)
	_lbox(0.0, 0.0, hu + 0.12, hv + 0.12, d, d + 0.45, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, hu + 0.08, hv + 0.08, d + 2.95, d + 3.15, PT_SHADE, PT_LIT)
	for k in 2:
		var u := hu * (1.0 if k == 0 else -1.0)
		var o := _a * (1.0 if k == 0 else -1.0)
		_arch_panel(_w(u, 0.0), _b, o, minf(hv * 0.5, 1.2), d + 0.9, d + 2.8, PT_GLASS, 0.04, M_PAVILION)
	# The shaft at the land end: stone base with an arched portal to the lower road, the cream
	# shaft with small arched windows and a cornice at 16 m, the belfry with three slits a face,
	# its merlon crown to 19 m and corner balls to 20 m.
	var su := hu + PT_SHAFT_U
	var sv := -hv + PT_SHAFT_V
	var r := PT_SHAFT
	_lbox(su, sv, r + 0.3, r + 0.3, g - 0.5, d + 0.4, PT_BASE, M_STONE)
	_lbox(su, sv, r, r, d + 0.4, d + 15.3, PT_CREAM, PT_LIT)
	# F's look check (2026-11-03): "strengthen the shafts". Corner piers 0.25 m proud the whole
	# height, two string courses, a corbel table under the cornice, a taller belfry and crown.
	for cu: float in [-1.0, 1.0]:
		for cv: float in [-1.0, 1.0]:
			_lbox(su + cu * (r - 0.3), sv + cv * (r - 0.3), 0.55, 0.55, d + 0.4, d + 15.3, PT_SHADE, PT_LIT)
	for y: float in [d + 6.6, d + 10.9]:
		_lbox(su, sv, r + 0.32, r + 0.32, y, y + 0.35, PT_SHADE, PT_LIT)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		for k in 4:
			var a := -r + 1.3 + k * (2.0 * r - 2.6) / 3.0
			var cu := su + nu * (r + 0.18) + absf(nv) * a
			var cv := sv + nv * (r + 0.18) + absf(nu) * a
			_lbox(cu, cv, 0.3, 0.3, d + 14.55, d + 15.3, PT_SHADE, PT_LIT)
	_lbox(su, sv, r + 0.45, r + 0.45, d + 15.3, d + 16.0, PT_SHADE, PT_LIT, PT_ROOF)
	_lbox(su, sv, r - 0.5, r - 0.5, d + 16.0, d + 18.3, PT_CREAM, PT_LIT, PT_ROOF)
	_attic(_rect(su, sv, r - 0.5, r - 0.5), d + 18.3, 1.3, PT_CREAM)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		var out := _a * nu + _b * nv
		var along := Vector2(-out.y, out.x)
		var face := _w(su + nu * r, sv + nv * r)
		var belfry := _w(su + nu * (r - 0.5), sv + nv * (r - 0.5))
		for k in 3:
			_arch_panel(belfry + along * (k - 1) * 1.6, along, out, 0.36, d + 16.25, d + 17.6, PT_DARK, 0.04, M_STONE)
		_arch_panel(face, along, out, 0.7, d + 7.4, d + 9.8, PT_DARK, 0.04, M_STONE)
		for k in [-1.0, 1.0]:
			_arch_panel(face + along * k * 0.85, along, out, 0.36, d + 11.6, d + 13.0, PT_DARK, 0.04, M_STONE)
		if nv >= 0.0 and nu >= 0.0:
			_arch_panel(face, along, out, 0.42, d + 3.0, d + 4.6, PT_DARK, 0.04, M_STONE)
		if nv > 0.0 or nu > 0.0:
			# The portals under the deck, to the boulevard.
			_arch_panel(_w(su + nu * (r + 0.3), sv + nv * (r + 0.3)), along, out, 1.5, g, g + 3.0, PT_DARK, 0.04, M_STONE)
		for side in [-1.0, 1.0]:
			if f < 2:
				var ball := _w(su + nu * (r - 0.5), sv + side * (r - 0.5))
				_prism(_circle(ball, 0.32, 4), d + 19.3, d + 19.8, PT_CREAM, PT_CREAM, PT_LIT, M_STONE)
				_mode = M_STONE
				_pyramid(_circle(ball, 0.32, 4), d + 19.8, d + 20.4, PT_CREAM)
	# The iron lantern on the shaft's walk-side face.
	var lamp := _w(su, sv - r - 0.4)
	_prism(_circle(lamp, 0.22, 4), d + 3.2, d + 3.8, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)
	if south:
		# The stair turret at the foot of the flight down to the lower road.
		var tc := _w(PT_TURRET.x, PT_TURRET.y)
		_prism(_circle(tc, PT_TURRET.z, 8), g - 0.5, d + 2.0, PT_CREAM, PT_ROOF, M_STONE, M_STONE)
		_attic(_circle(tc, PT_TURRET.z, 8), d + 2.0, 1.0, PT_CREAM)
		# An iron lantern on a post on the turret's crown, over the stair's turn.
		_prism(_circle(tc, 0.1, 4), d + 2.0, d + 3.6, Color("#1e1e22"), Color("#1e1e22"), M_STONE, M_STONE)
		_prism(_circle(tc, 0.24, 4), d + 3.6, d + 4.2, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)
		# The flight from the pavilion's outer face out to the turret (its walls and landing).
		_prism(_rect(PT_TURRET.x, (hv + PT_TURRET.y - PT_TURRET.z) * 0.5, 2.5,
				(PT_TURRET.y - PT_TURRET.z - hv) * 0.5), g - 0.5, d - 0.4, PT_BASE, PT_SHADE, M_STONE, M_STONE)
	if not south:
		_pt_ramp(hv, g, d)
	# Solid from the boulevard to over the deck (a car on either level stops at it).
	_collide_span(_rect(0.0, 0.0, hu + 0.6, hv + 0.6), g - 1.0, d + 6.0)
	_collide_span(_rect(su, sv, r + 0.3, r + 0.3), g - 1.0, d + 6.0)
	if south:
		_collide_span(_circle(_w(PT_TURRET.x, PT_TURRET.y), PT_TURRET.z, 8), g - 1.0, d + 3.0)


## A north group's switchback stair (PT_RAMP_*), in the frame _pt_group's caller set: grey stone
## treads stepping down from the walk (d) to the boulevard (g) evenly along the way, cream
## parapets a metre over them on the outer sides and a cream wall between the two flights, solid.
func _pt_ramp(hv: float, g: float, d: float) -> void:
	var c := PT_RAMP_C
	var r0 := PT_RAMP_R.x
	var r1 := PT_RAMP_R.y
	var pw := PT_RAMP_WALL * 0.5
	var w := (r1 - r0) * 0.5
	var first := c.y - hv
	var turn := PI * (r0 + r1) * 0.5
	var last := c.y - PT_RAMP_END
	var total := first + turn + last
	var drop := d - g
	# The first flight, out from the walk.
	var n1 := 8
	for k in n1:
		var v0 := hv + first * k / n1
		var v1 := hv + first * (k + 1) / n1
		var top := d - drop * (first * (k + 0.5) / n1) / total
		_prism(_rect(c.x - r0 - w, (v0 + v1) * 0.5, w, (v1 - v0) * 0.5), g - 0.5, top, PT_BASE, PT_SHADE, M_STONE, M_STONE)
		_prism(_rect(c.x - r1 - pw, (v0 + v1) * 0.5, pw, (v1 - v0) * 0.5), g - 0.5, top + 1.0, PT_CREAM, PT_SHADE, M_STONE, M_STONE)
	# The turn: a ramp round the half circle, its outer parapet following it.
	var n2 := 10
	for k in n2:
		var a0 := PI * (1.0 - float(k) / n2)
		var a1 := PI * (1.0 - float(k + 1) / n2)
		var top := d - drop * (first + turn * (k + 0.5) / n2) / total
		for ring in [[r0, r1, top, PT_BASE], [r1, r1 + PT_RAMP_WALL, top + 1.0, PT_CREAM]]:
			var ri: float = ring[0]
			var ro: float = ring[1]
			_prism(PackedVector2Array([_w(c.x + cos(a0) * ri, c.y + sin(a0) * ri), _w(c.x + cos(a0) * ro, c.y + sin(a0) * ro),
					_w(c.x + cos(a1) * ro, c.y + sin(a1) * ro), _w(c.x + cos(a1) * ri, c.y + sin(a1) * ri)]),
					g - 0.5, ring[2], ring[3], PT_SHADE, M_STONE, M_STONE)
	# The last flight, back towards the shaft's foot.
	var n3 := 4
	for k in n3:
		var v0 := c.y - last * k / n3
		var v1 := c.y - last * (k + 1) / n3
		var top := d - drop * (first + turn + last * (k + 0.5) / n3) / total
		_prism(_rect(c.x + r0 + w, (v0 + v1) * 0.5, w, (v0 - v1) * 0.5), g - 0.5, top, PT_BASE, PT_SHADE, M_STONE, M_STONE)
		_prism(_rect(c.x + r1 + pw, (v0 + v1) * 0.5, pw, (v0 - v1) * 0.5), g - 0.5, top + 1.0, PT_CREAM, PT_SHADE, M_STONE, M_STONE)
	# The wall between the flights, from the walk's height down to the turn.
	_prism(_rect(c.x, (hv + c.y) * 0.5, r0, (c.y - hv) * 0.5), g - 0.5, d - drop * first / total + 1.0, PT_CREAM, PT_SHADE, M_STONE, M_STONE)
	# Two iron lanterns light the way down (photos 14, 25: black bracket lamps on the stonework):
	# on posts on the parapet at the turn's outermost point and at the foot of the last flight.
	var apex := d - drop * (first + turn * 0.5) / total + 1.0
	var foot := d - drop * (first + turn + last) / total + 1.0
	for at in [Vector3(c.x, c.y + r1 + pw, apex), Vector3(c.x + r1 + pw, PT_RAMP_END + 0.3, foot)]:
		var lp := _w(at.x, at.y)
		_prism(_circle(lp, 0.08, 4), at.z, at.z + 1.6, Color("#1e1e22"), Color("#1e1e22"), M_STONE, M_STONE)
		_prism(_circle(lp, 0.2, 4), at.z + 1.6, at.z + 2.1, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)
	_collide_span(_rect((PT_RAMP_BOX.x + PT_RAMP_BOX.y) * 0.5, (hv + PT_RAMP_BOX.z) * 0.5,
			(PT_RAMP_BOX.y - PT_RAMP_BOX.x) * 0.5, (PT_RAMP_BOX.z - hv) * 0.5), g - 1.0, d + 1.2)


# --- Most Poniatowskiego's towers over the railway at Warszawa Powiśle -------------------------

## The viaduct's second set of gate towers (1904-1914, the same neo-Renaissance hand as the
## river towers), where Al. Jerozolimskie starts over the cross-city line's cutting by
## Warszawa Powiśle. Built from street-level photos (Mapillary 2025-2026, refs/powisle_towers,
## refs/powisle_stw, refs/powisle_kiosk; F's Google views 2026-11-13) and GUGiK LoD2 for the
## places and heights (the footprints and tops of LoD2 2454, 2995-2997, 3318; the models drew
## them as plain blocks with flat windows). North of the deck: a slender tower by the station's
## glass pavilion and, on the square west of it, the little toilet kiosk with a Baroque scroll
## gable. South: a tower with a crenellated arcade pavilion along the walk to its west and a
## crenellated stone wing running south down the escarpment. Over the walk: the arcade's
## merlons 6.4 m, the towers' crown 16.6 m (LoD2: 19.6-19.9 m over a walk at ~3.1 m).
const PWT_AXIS := Vector2(0.947, -0.321)   # along the deck, east (towards the river)
## A tower: centre, +1 south of the deck (-1 north), half width. The north one sits 1.1 m off its
## LoD2 footprint, away from the Aleje: there the footprint reached into the kerb lane (check_drive).
const PWT_TOWERS := [[Vector2(181.94, 96.83), -1.0, 2.6], [Vector2(190.4, 124.4), 1.0, 2.8]]
const PWT_RISE := 16.6       # the crown's top over the walk
const PWT_ARCADE := Vector2(181.25, 127.3)   # centre
const PWT_ARCADE_HALF := Vector2(6.3, 2.3)    # half length (along the walk), half depth
const PWT_ARCADE_H := 5.2    # its walls over the walk (the merlons on top to PWT_ARCADE_H + 1.2)
const PWT_WING := Vector2(194.3, 136.4)      # centre
const PWT_WING_HALF := Vector2(9.4, 2.3)     # half length (south), half width
const PWT_WING_H := 6.2      # the wing's parapet over the walk (LoD2 10.1-10.8 m)
const PWT_KIOSK := Vector2(142.4, 77.7)
const PWT_KIOSK_R := 1.75    # its half width; walls to 3.6 m, the scroll gable to 5.4 m
const PWT_NEON := Color(1.0, 0.3, 0.75)   # the club's sign on the south tower ("WIEŻYCZKA", a parody)


func _find_powisle_towers() -> void:
	var zone: Array = []
	_o = Vector2.ZERO
	_a = PWT_AXIS
	_b = Vector2(-_a.y, _a.x)
	for t: Array in PWT_TOWERS:
		_o = t[0]
		zone.append(_rect(0.0, 0.0, float(t[2]) + 0.6, float(t[2]) + 0.6))
	_o = PWT_ARCADE
	zone.append(_rect(0.0, 0.0, PWT_ARCADE_HALF.x + 0.6, PWT_ARCADE_HALF.y + 0.6))
	_o = PWT_WING
	zone.append(_rect(0.0, 0.0, PWT_WING_HALF.y + 0.6, PWT_WING_HALF.x + 0.6))
	zone.append(_circle(PWT_KIOSK, PWT_KIOSK_R + 1.2, 8))
	_add_site("powisle_towers", zone)


## The walk's height by a tower or pavilion: the highest ground or deck a few metres from it
## towards the road (side = +1 when the road lies north of it).
func _pwt_walk(c: Vector2, side: float, reach: float) -> float:
	var across := Vector2(-PWT_AXIS.y, PWT_AXIS.x)   # south
	var d := -INF
	for k: float in [-1.0, 0.0, 1.0]:
		var p := c - across * side * (reach + 1.5) + PWT_AXIS * k * 2.0
		d = maxf(d, map.ground_height(p.x, p.y))
	return d


func _build_powisle_towers(_site: Dictionary) -> void:
	var south_d := 0.0
	for t: Array in PWT_TOWERS:
		var c: Vector2 = t[0]
		var side: float = t[1]
		var r: float = t[2]
		_o = c
		_a = PWT_AXIS
		# +v away from the deck.
		_b = Vector2(-_a.y, _a.x) * side
		_g = map.terrain_height(c.x, c.y)
		var d := _pwt_walk(c, side, r)
		if side > 0.0:
			south_d = d
		_pwt_tower(r, _g, d, side > 0.0)
	# The south arcade pavilion, west of the tower along the walk.
	_o = PWT_ARCADE
	_a = PWT_AXIS
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(_rect(0.0, 0.0, PWT_ARCADE_HALF.x, PWT_ARCADE_HALF.y))
	_pwt_arcade(PWT_ARCADE_HALF.x, PWT_ARCADE_HALF.y, _g, south_d)
	# The wing down the escarpment: its own frame, +u south, +v west.
	_o = PWT_WING
	_a = Vector2(-PWT_AXIS.y, PWT_AXIS.x)
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(_rect(0.0, 0.0, PWT_WING_HALF.x, PWT_WING_HALF.y))
	_pwt_wing(PWT_WING_HALF.x, PWT_WING_HALF.y, _g, south_d)
	_pwt_kiosk()


## One gate tower in the frame set by the caller (+v away from the deck): a stone base from the
## ground to the walk, the cream shaft with corner piers, an arched lattice portal on the walk,
## a small window, two string courses, a corbelled cornice, the belfry with three slit arches a
## face and the crown of merlons between four corner pinnacles (the photos).
func _pwt_tower(r: float, g: float, d: float, club: bool) -> void:
	var top := d + PWT_RISE
	var cor := top - 3.6      # the cornice's underside
	_lbox(0.0, 0.0, r + 0.25, r + 0.25, g - 0.5, d + 0.5, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, r, r, d + 0.5, cor, PT_CREAM, M_STONE)
	for cu: float in [-1.0, 1.0]:
		for cv: float in [-1.0, 1.0]:
			_lbox(cu * (r - 0.25), cv * (r - 0.25), 0.45, 0.45, d + 0.5, cor, PT_SHADE, M_STONE)
	for y: float in [d + 5.2, d + 9.0]:
		_lbox(0.0, 0.0, r + 0.22, r + 0.22, y, y + 0.3, PT_SHADE, M_STONE)
	# The cornice on a corbel table, the belfry stage set in, its merlon crown and pinnacles.
	_lbox(0.0, 0.0, r + 0.4, r + 0.4, cor, cor + 0.55, PT_SHADE, M_STONE, PT_ROOF)
	_lbox(0.0, 0.0, r - 0.3, r - 0.3, cor + 0.55, top - 1.0, PT_CREAM, M_STONE, PT_ROOF)
	_attic(_rect(0.0, 0.0, r - 0.3, r - 0.3), top - 1.0, 1.0, PT_CREAM)
	for cu: float in [-1.0, 1.0]:
		for cv: float in [-1.0, 1.0]:
			_pinnacle(cu * (r - 0.3), cv * (r - 0.3), 0.55, top - 1.0, 1.6, PT_CREAM)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		var out := _a * nu + _b * nv
		var along := Vector2(-out.y, out.x)
		var face := _w(nu * r, nv * r)
		var belfry := _w(nu * (r - 0.3), nv * (r - 0.3))
		for k in 3:
			_arch_panel(belfry + along * (k - 1) * 1.15, along, out, 0.26, cor + 1.0, cor + 2.1, PT_DARK, 0.04, M_STONE)
		# The corbels under the cornice.
		for k in 4:
			var a := -r + 0.9 + k * (2.0 * r - 1.8) / 3.0
			_lbox(nu * (r + 0.15) + absf(nv) * a, nv * (r + 0.15) + absf(nu) * a, 0.18, 0.18, cor - 0.45, cor, PT_SHADE, M_STONE)
		# A small window over the portal stage and an arched one under the cornice.
		_lbox(nu * (r + 0.02), nv * (r + 0.02), 0.3 if nu == 0.0 else 0.04, 0.04 if nu == 0.0 else 0.3,
				d + 6.4, d + 7.6, PT_DARK, M_STONE)
		_arch_panel(face, along, out, 0.35, d + 10.4, d + 11.6, PT_DARK, 0.04, M_STONE)
		if nv < 0.0 or nu != 0.0:
			# The arched portals with their iron lattice, on the walk and through the tower.
			_arch_panel(face, along, out, minf(1.0, r - 0.9), d, d + 3.3, PT_DARK, 0.04, M_STONE)
			_arch_panel(face + out * 0.01, along, out, minf(1.0, r - 0.9) - 0.12, d + 0.03, d + 3.25, Color("#55525a"), 0.06, M_STONE)
	# Two iron lanterns on the walk face, either side of the portal, set against the wall.
	for cu: float in [-1.0, 1.0]:
		var lamp := _w(cu * (r - 0.5), -r - 0.15)
		_prism(_circle(lamp, 0.2, 4), d + 4.3, d + 4.9, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)
	if club:
		# The club in the tower: its pink sign over the walk's portal.
		var at := _w(0.0, -r - 0.12)
		signs.append(["WIEŻYCZKA", Vector3(at.x, d + 4.2, at.y), Vector3(-_b.x, 0.0, -_b.y), 0.22, PWT_NEON])
	# The walk side's collider stops at the shaft (the base's plinth is 0.25 m proud): a bus in the
	# Aleje's kerb lane brushes the plinth's line by the north tower (check_drive).
	_collide_span(_rect(0.0, 0.15, r + 0.3, r + 0.15), g - 1.0, d + 6.0)


## The south arcade pavilion (+u along the walk, +v away from it): a stone base down to the
## ground, five round arches with dark lattice between square piers on the walk side, blind
## arches behind, an impost band, a cornice and the crenellation on top.
func _pwt_arcade(hu: float, hv: float, g: float, d: float) -> void:
	var h := d + PWT_ARCADE_H
	_lbox(0.0, 0.0, hu + 0.2, hv + 0.2, g - 0.5, d + 0.4, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, hu, hv, d + 0.4, h, PT_CREAM, M_STONE, PT_ROOF)
	_lbox(0.0, 0.0, hu + 0.18, hv + 0.18, h - 0.55, h - 0.15, PT_SHADE, M_STONE)
	_attic(_rect(0.0, 0.0, hu + 0.1, hv + 0.1), h, 1.2, PT_CREAM)
	var bays := 5
	var bay := 2.0 * hu / bays
	for k in bays:
		var u := -hu + (k + 0.5) * bay
		_arch_panel(_w(u, -hv), _a, -_b, bay * 0.33, d + 0.6, d + 3.6 - bay * 0.33, PT_DARK, 0.04, M_STONE)
		_arch_panel(_w(u, hv), _a, _b, bay * 0.3, d + 1.0, d + 3.4 - bay * 0.3, PT_GLASS, 0.04, M_PAVILION)
	for k in bays + 1:
		var u := -hu + k * bay
		for side: float in [-1.0, 1.0]:
			_lbox(u, side * (hv + 0.14), 0.28, 0.14, d + 0.4, h - 0.55, PT_SHADE, M_STONE)
	_lbox(0.0, 0.0, hu + 0.08, hv + 0.08, d + 2.85, d + 3.05, PT_SHADE, M_STONE)
	_collide_span(_rect(0.0, 0.0, hu + 0.4, hv + 0.4), g - 1.0, d + 6.0)


## The wing down the escarpment along the station's cutting (+u south, away from the deck): a
## cream stone block from the ground to PWT_WING_H over the walk, arched windows in two rows
## on its long faces, string courses and the crenellation.
func _pwt_wing(hu: float, hv: float, g: float, d: float) -> void:
	var h := d + PWT_WING_H
	_lbox(0.0, 0.0, hu, hv, g - 0.5, h, PT_CREAM, M_STONE, PT_ROOF)
	_lbox(0.0, 0.0, hu + 0.15, hv + 0.15, g - 0.5, g + 1.2, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, hu + 0.15, hv + 0.15, h - 0.5, h - 0.15, PT_SHADE, M_STONE)
	_attic(_rect(0.0, 0.0, hu + 0.05, hv + 0.05), h, 1.0, PT_CREAM)
	var n := maxi(3, roundi(2.0 * hu / 3.2))
	var bay := 2.0 * hu / n
	for k in n:
		var u := -hu + (k + 0.5) * bay
		for side: float in [-1.0, 1.0]:
			var out := _b * side
			_arch_panel(_w(u, side * hv), _a, out, 0.55, d + 0.8, d + 3.0, PT_DARK, 0.04, M_STONE)
			if d - g > 5.0:
				_arch_panel(_w(u, side * hv), _a, out, 0.45, g + 2.2, g + 3.8, PT_DARK, 0.04, M_STONE)
	_collide_span(_rect(0.0, 0.0, hu + 0.3, hv + 0.3), g - 1.0, d + 6.0)


## The toilet kiosk on the square west of the station (Mapillary 2025): a cream cube with an
## arched doorway, a cornice and a Baroque scroll gable on its two street faces with a
## cartouche on top.
func _pwt_kiosk() -> void:
	_o = PWT_KIOSK
	_a = PWT_AXIS
	_b = Vector2(-_a.y, _a.x)
	var r := PWT_KIOSK_R
	_g = _ground_under(_circle(PWT_KIOSK, r, 8))
	var g := _g
	_lbox(0.0, 0.0, r + 0.1, r + 0.1, g - 0.3, g + 0.4, PT_BASE, M_STONE)
	_lbox(0.0, 0.0, r, r, g + 0.4, g + 3.4, PT_CREAM, M_STONE, PT_ROOF)
	_lbox(0.0, 0.0, r + 0.22, r + 0.22, g + 3.4, g + 3.75, PT_SHADE, M_STONE, PT_ROOF)
	for cu: float in [-1.0, 1.0]:
		for cv: float in [-1.0, 1.0]:
			_lbox(cu * (r - 0.15), cv * (r - 0.15), 0.25, 0.25, g + 0.4, g + 3.4, PT_SHADE, M_STONE)
	# The scroll gables: a stepped curve of three slabs, the cartouche and a ball on top.
	for f in 2:
		var nv: float = -1.0 if f == 0 else 1.0
		for s in 3:
			var hw := r * (0.95 - s * 0.27)
			var y0 := g + 3.75 + s * 0.45
			_lbox(0.0, nv * (r - 0.15), hw, 0.15, y0, y0 + 0.45, PT_CREAM, M_STONE)
		_lbox(0.0, nv * (r - 0.05), 0.42, 0.06, g + 3.9, g + 4.6, PT_SHADE, M_STONE)
		var out := _b * nv
		_arch_panel(_w(0.0, nv * r), _a, out, 0.55, g + 0.4, g + 2.4, PT_DARK, 0.04, M_STONE)
	_lbox(0.0, 0.0, r - 0.3, r - 0.3, g + 3.75, g + 4.1, PT_ROOF, M_STONE)
	var ball := _w(0.0, 0.0)
	_lbox(0.0, 0.0, 0.1, 0.1, g + 4.1, g + 5.1, PT_SHADE, M_STONE)   # the ball's stem
	_prism(_circle(ball, 0.2, 4), g + 5.1, g + 5.4, PT_CREAM, PT_CREAM, M_STONE, M_STONE)
	_collide(_rect(0.0, 0.0, r + 0.1, r + 0.1))


# --- The river's barges (2026-11-01, docs/landmarks/specs/barki.md) ---------------------------

## OSM name (or "" for the unnamed one) -> site key; the unnamed white barge is told apart by
## where it lies (the northernmost "boat" by the Old Town, at river km 512).
const BARGE_NAMES := {"Wieczór nad Wisłą": "barka_wieczor", "Marina Warszawa": "barka_marina", "Kaskada": "barka_kaskada"}
const BARGE_WHITE_AT := Vector2(-465.0, -1848.0)
## Per barge: hull, antifouling band, deck timber, the deckhouse's frame, its glass, the roof,
## the umbrellas, the neon word and tube, where the deckhouse sits along the hull (u0, u1 as
## fractions of the length from the -u end), and whether its roof is a terrace with umbrellas.
const BARGE_STYLE := {
	"barka_wieczor": {"hull": Color("#1f2f4a"), "band": Color("#7a2a22"), "deck": Color("#9a7451"),
			"frame": Color("#eef0ee"), "glass": Color("#5d7f8f"), "roof": Color("#b48a62"),
			"brella": Color("#efe6cf"), "word": "WIECZOREK", "tube": Color(1.0, 0.62, 0.25),
			"house": Vector2(0.38, 0.86), "terrace": true, "stalls": 0},
	"barka_biala": {"hull": Color("#ecebe6"), "band": Color("#3c4148"), "deck": Color("#a07a55"),
			"frame": Color("#f4f4f1"), "glass": Color("#6a8894"), "roof": Color("#d8d6cf"),
			"brella": Color("#ffffff"), "word": "BARKA", "tube": Color(0.25, 0.85, 1.0),
			"house": Vector2(0.70, 0.95), "terrace": true, "stalls": 3},
	# The two-deck white party barge below Most Świętokrzyski (F's photo, 2026-11-02): a white
	# lower storey with warm windows, an open upper deck behind a railing under a canopy, bulbs.
	"barka_marina": {"hull": Color("#f1f2ef"), "band": Color("#1d3557"), "deck": Color("#b08a60"),
			"frame": Color("#f5f4ee"), "glass": Color("#b9805a"), "roof": Color("#e9e7e1"),
			"brella": Color("#22406b"), "word": "MARINKA", "tube": Color(1.0, 0.55, 0.3),
			"house": Vector2(0.14, 0.92), "terrace": true, "stalls": 0, "canopy": true},
	# Majami Wawa's floating pontoon (F's photos, 2026-11-07): a white two-storey pontoon, glass
	# below, an open upper deck with navy planks behind a white tube railing, orange lifebuoys.
	"port_majami": {"hull": Color("#f3f3f0"), "band": Color("#1d2f52"), "deck": Color("#23324f"),
			"frame": Color("#f7f7f4"), "glass": Color("#7d98a4"), "roof": Color("#24345a"),
			"brella": Color("#f2f0ea"), "word": "MAJAMI", "tube": Color(1.0, 0.45, 0.35),
			"house": Vector2(0.12, 0.78), "terrace": true, "stalls": 0},
	"barka_kaskada": {"hull": Color("#1c1d1f"), "band": Color("#5b2320"), "deck": Color("#6f5a46"),
			"frame": Color("#e6e6e2"), "glass": Color("#3d4f58"), "roof": Color("#2a2b2e"),
			"brella": Color("#26272a"), "word": "KASKADKA", "tube": Color(1.0, 1.0, 1.0),
			"house": Vector2(0.08, 0.72), "terrace": false, "stalls": 0},
}
const BARGE_FREEBOARD := 1.0   # the deck over the water
const BARGE_DRAFT := 0.5       # the hull's bottom under the water (into the river bed's drape)
const BARGE_BAND := 0.3        # the antifouling band's top over the water
const BARGE_HOUSE_H := 2.8     # the deckhouse's glass storey
const BARGE_ROOF := 0.25       # its roof slab
const BARGE_RAIL := 1.0        # bulwarks and railings
const BARGE_GANG_W := 1.4      # the gangway's width

const BARGE_FLAG_W := Color("#f2f2f2")
const BARGE_FLAG_R := Color("#d4213d")
const BARGE_STALLS := [Color("#e8b431"), Color("#d4483b"), Color("#3f9a76")]
## The houseboats' cabins: painted timber.
const HOUSEBOAT_WALLS := [Color("#6e4f3a"), Color("#4b6b7a"), Color("#c9c1ad"), Color("#7b8a5e"), Color("#9a4d3c")]


func _find_barges() -> void:
	var homes: Array[PackedVector2Array] = []
	var white_d := INF
	var white := PackedVector2Array()
	var named := {}
	for bld in data.get("buildings", []):
		var kind := str(bld.get("kind", ""))
		if kind != "boat" and kind != "houseboat":
			continue
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		if kind == "houseboat":
			homes.append(q)
			continue
		var name := str(bld.get("name", ""))
		if BARGE_NAMES.has(name):
			named[BARGE_NAMES[name]] = q
		elif name == "" and _centre(q).distance_to(BARGE_WHITE_AT) < white_d:
			white_d = _centre(q).distance_to(BARGE_WHITE_AT)
			white = q
	if white_d < 30.0:
		named["barka_biala"] = white
	for key: String in ["barka_wieczor", "barka_biala", "barka_marina", "barka_kaskada"]:
		if not named.has(key):
			continue
		var q: PackedVector2Array = named[key]
		_add_site(key, [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == key:
			sites[-1]["frame"] = _barge_frame(q)
	if not homes.is_empty():
		var zone: Array = []
		var frames: Array = []
		for q in homes:
			zone.append(_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER)))
			frames.append(_barge_frame(q))
		_add_site("houseboats", zone)
		if not sites.is_empty() and sites[-1]["key"] == "houseboats":
			sites[-1]["frames"] = frames


## An outline's smallest oriented box: [centre, u axis (the long one), v axis, half u, half v].
static func _barge_frame(poly: PackedVector2Array) -> Array:
	var best := INF
	var out: Array = []
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() < 0.5:
			continue
		var a := e.normalized()
		var b := Vector2(-a.y, a.x)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for p in poly:
			var l := Vector2(p.dot(a), p.dot(b))
			lo = Vector2(minf(lo.x, l.x), minf(lo.y, l.y))
			hi = Vector2(maxf(hi.x, l.x), maxf(hi.y, l.y))
		var size := hi - lo
		if size.x * size.y >= best:
			continue
		best = size.x * size.y
		var c := a * (lo.x + hi.x) * 0.5 + b * (lo.y + hi.y) * 0.5
		if size.x >= size.y:
			out = [c, a, b, size.x * 0.5, size.y * 0.5]
		else:
			out = [c, b, -a, size.y * 0.5, size.x * 0.5]
	return out


## Set the local frame from a barge's box and return the water's level under it (the lowest
## ground under its corners and centre: the river's drape, not the bank's).
func _barge_set(f: Array) -> float:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var g := INF
	for p in [_w(0.0, 0.0), _w(-hu, -hv), _w(hu, -hv), _w(hu, hv), _w(-hu, hv)]:
		g = minf(g, map.terrain_height(p.x, p.y))
	_g = g
	return g


## The hull's plan: the box with its ends raked (chamfered corners).
func _barge_hull(hu: float, hv: float, r: float) -> PackedVector2Array:
	return PackedVector2Array([_w(-hu, -hv + r), _w(-hu + r, -hv), _w(hu - r, -hv), _w(hu, -hv + r),
			_w(hu, hv - r), _w(hu - r, hv), _w(-hu + r, hv), _w(-hu, hv - r)])


## Which long side faces the bank (+1 or -1): the side whose points lie less far into the water.
func _barge_shore_side(hu: float, hv: float) -> float:
	if not map.has_method("shore_distance"):
		return 1.0
	var plus := 0.0
	var minus := 0.0
	for u in [-hu * 0.5, 0.0, hu * 0.5]:
		var p := _w(u, hv + 4.0)
		var m := _w(u, -hv - 4.0)
		plus += map.shore_distance(p.x, p.y)
		minus += map.shore_distance(m.x, m.y)
	return 1.0 if plus <= minus else -1.0


## A low wall (a bulwark, a railing) round a local rectangle, `t` thick, with a gap from gu0 to
## gu1 on the side v = gs * v1 (gs 0: none). The long sides run the whole length, the ends fit
## between them, so no two tops overlap.
func _barge_rail(u0: float, u1: float, v0: float, v1: float, y: float, h: float, t: float, col: Color,
		gs := 0.0, gu0 := 0.0, gu1 := 0.0) -> void:
	var top := col.lightened(0.1)
	for side: float in [-1.0, 1.0]:
		var vc := (v1 - t * 0.5) if side > 0.0 else (v0 + t * 0.5)
		if gs != 0.0 and signf(gs) == side and gu1 > gu0:
			if gu0 - u0 > 0.3:
				_lbox((u0 + gu0) * 0.5, vc, (gu0 - u0) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
			if u1 - gu1 > 0.3:
				_lbox((gu1 + u1) * 0.5, vc, (u1 - gu1) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
		else:
			_lbox((u0 + u1) * 0.5, vc, (u1 - u0) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
	for end: float in [-1.0, 1.0]:
		var uc := (u1 - t * 0.5) if end > 0.0 else (u0 + t * 0.5)
		_lbox(uc, (v0 + v1) * 0.5, t * 0.5, (v1 - v0) * 0.5 - t, y, y + h, col, M_STONE, top)


## A bar counter at a local spot (half sizes hu, hv): dark timber under a light top.
func _barge_bar(u: float, v: float, hu: float, hv: float, y: float, wood: Color) -> void:
	_lbox(u, v, hu, hv, y, y + 1.1, wood.darkened(0.35), M_STONE, wood.lightened(0.25))


## A festoon of warm bulbs from p to q, sagging `sag` in the middle: the wire in short pieces
## and a bulb at every joint (they glow at night: M_LAMP).
func _barge_festoon(p: Vector3, q: Vector3, sag: float, n: int) -> void:
	var prev := p
	for k in range(1, n + 1):
		var t := float(k) / n
		var at := p.lerp(q, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		_beam(prev, at, 0.03, BARGE_POST, false)
		if k < n:
			var keep := _mode
			_mode = M_LAMP
			var col := BARGE_BULB if k % 2 == 0 else BARGE_BULB_2
			var sq := PackedVector2Array([Vector2(at.x - 0.07, at.z - 0.07), Vector2(at.x + 0.07, at.z - 0.07),
					Vector2(at.x + 0.07, at.z + 0.07), Vector2(at.x - 0.07, at.z + 0.07)])
			_prism(sq, at.y - 0.16, at.y - 0.02, col, col, M_LAMP, M_LAMP)
			_mode = keep
		prev = at


## A post for the festoons at a local spot, from y up h.
func _barge_post(u: float, v: float, y: float, h: float) -> Vector3:
	_prism(_rect(u, v, 0.05, 0.05), y, y + h, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var p := _w(u, v)
	return Vector3(p.x, y + h, p.y)


## The gangway from the deck's edge at u on side s out to the bank: a timber ramp with two
## handrails, from the first dry point the water map knows (4 m when it knows none).
func _barge_gangway(u: float, s: float, hv: float, deck: float) -> void:
	var reach := 4.0
	var bank := deck
	if map.has_method("shore_distance"):
		var t := 0.5
		while t <= 24.0:
			var p := _w(u, s * (hv + t))
			if map.shore_distance(p.x, p.y) <= 0.05:
				reach = t + 1.0
				var e := _w(u, s * (hv + reach))
				bank = clampf(map.terrain_height(e.x, e.y) + 0.05, deck - 1.5, deck + 2.5)
				break
			t += 0.5
	var w := BARGE_GANG_W * 0.5
	var a0 := _w(u - w, s * hv)
	var a1 := _w(u + w, s * hv)
	var b0 := _w(u - w, s * (hv + reach))
	var b1 := _w(u + w, s * (hv + reach))
	var p0 := Vector3(a0.x, deck + 0.05, a0.y)
	var p1 := Vector3(a1.x, deck + 0.05, a1.y)
	var q0 := Vector3(b0.x, bank, b0.y)
	var q1 := Vector3(b1.x, bank, b1.y)
	var up := (q0 - p0).cross(p1 - p0).normalized()
	if up.y < 0.0:
		up = -up
	var down := Vector3.UP * 0.18
	var wood := Color("#8a6a4c")
	_mode = M_STONE
	_quad(p0, p1, q1, q0, up, wood)
	var side := Vector3(_a.x, 0.0, _a.y)
	_quad(p0 - down, q0 - down, q0, p0, -side, wood.darkened(0.3))
	_quad(p1 - down, q1 - down, q1, p1, side, wood.darkened(0.3))
	for e: Array in [[p0, q0], [p1, q1]]:
		var ps: Vector3 = e[0]
		var qs: Vector3 = e[1]
		_beam(ps, ps + Vector3.UP * 1.0, 0.05, BARGE_POST)
		_beam(qs, qs + Vector3.UP * 1.0, 0.05, BARGE_POST)
		_beam(ps + Vector3.UP * 1.0, qs + Vector3.UP * 1.0, 0.05, Color("#c9ccd0"))


func _build_barge(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var sty: Dictionary = BARGE_STYLE[site["key"]]
	var g := _barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var none := Color(0, 0, 0, 0)
	var deck := g + BARGE_FREEBOARD
	var r := minf(1.6, hv * 0.4)
	# The hull: the antifouling band at the waterline, the hull's paint, the timber deck.
	var hull := _barge_hull(hu, hv, r)
	_prism(hull, g - BARGE_DRAFT, g + BARGE_BAND, sty["band"], none, M_STONE)
	_prism(hull, g + BARGE_BAND, deck, sty["hull"], sty["deck"], M_STONE, M_STONE)
	_collide(hull)
	var s := _barge_shore_side(hu, hv)
	# The deckhouse: glass between the frame's mullions, the roof slab on a small overhang.
	var hs: Vector2 = sty["house"]
	var u0 := -hu + 2.0 * hu * hs.x
	var u1 := -hu + 2.0 * hu * hs.y
	var hvh := hv - 0.8
	var house := _rect((u0 + u1) * 0.5, 0.0, (u1 - u0) * 0.5, hvh)
	var top := deck + BARGE_HOUSE_H
	_prism(house, deck, top, sty["glass"], none, M_PAVILION)
	_mode = M_STONE
	_mullions(house, deck, top, 1.8, 0.05, sty["frame"])
	var roof := _rect((u0 + u1) * 0.5, 0.0, (u1 - u0) * 0.5 + 0.25, hvh + 0.25)
	_prism(roof, top, top + BARGE_ROOF, sty["frame"], sty["roof"], M_STONE, M_STONE)
	var terr := top + BARGE_ROOF
	# The open deck's bulwark round the hull, a gap for the gangway on the bank's side.
	var gu := (-hu + r + u0) * 0.5 if u0 + hu > 5.0 else (u1 + hu - r) * 0.5
	var gw := BARGE_GANG_W * 0.5 + 0.1
	var rail: Color = (sty["hull"] as Color).lightened(0.06) if (sty["hull"] as Color).v < 0.5 else sty["band"]
	_barge_rail(-hu + r, hu - r, -hv + 0.05, hv - 0.05, deck, BARGE_RAIL, 0.12, rail,
			s, gu - gw, gu + gw)
	_barge_gangway(gu, s, hv, deck)
	# The open decks either side of the deckhouse: tables under umbrellas, a bar on the longer one.
	var fore := Vector2(-hu + r + 0.6, u0 - 0.5)
	var aft := Vector2(u1 + 0.5, hu - r - 0.6)
	var big := fore if fore.y - fore.x >= aft.y - aft.x else aft
	for span: Vector2 in [fore, aft]:
		var length := span.y - span.x
		if length < 3.5:
			continue
		var stalls: int = sty["stalls"] if span == big else 0
		if span == big:
			# The bar across the open deck's house end, its back to the deckhouse.
			var bu := span.y - 0.8 if span == fore else span.x + 0.8
			_barge_bar(bu, 0.0, 0.35, minf(hv - 1.6, 2.4), deck, sty["deck"])
		# Food stalls along the bank's side (the white barge): coloured kiosks with a lit hatch.
		for k in stalls:
			var su := span.x + 1.6 + k * 3.6
			if su + 1.4 > span.y - 2.0:
				break
			var col: Color = BARGE_STALLS[k % BARGE_STALLS.size()]
			_lbox(su, -s * (hv - 1.4), 1.3, 0.9, deck, deck + 2.4, col, M_STONE, col.darkened(0.15))
			var h0 := _w(su - 0.8, -s * (hv - 2.35))
			var h1 := _w(su + 0.8, -s * (hv - 2.35))
			var keep := _mode
			_mode = M_LAMP
			_quad(Vector3(h0.x, deck + 1.0, h0.y), Vector3(h1.x, deck + 1.0, h1.y), Vector3(h1.x, deck + 1.9, h1.y),
					Vector3(h0.x, deck + 1.9, h0.y), Vector3(_b.x, 0.0, _b.y) * s, BARGE_BULB)
			_mode = keep
		# Tables under umbrellas in a row or two.
		var start := span.x + (1.6 + stalls * 3.6 if stalls > 0 else 1.6)
		var stop := span.y - (2.2 if span == big else 1.4)
		var rows: Array = [0.0] if hv < 4.0 else [-hv * 0.45, hv * 0.45]
		if stalls > 0:
			rows = [s * hv * 0.3]
		var u := start
		while u <= stop:
			for v: float in rows:
				_barge_umbrella(u, v, deck, minf(1.3, hv * 0.38), sty["brella"])
			u += 3.2
		# The festoons over this deck: posts at its outer corners, strings to the deckhouse.
		var outer := span.x + 0.3 if span == fore else span.y - 0.3
		var inner := span.y if span == fore else span.x
		var pa := _barge_post(outer, -hv + 0.35, deck + BARGE_RAIL, 2.2)
		var pb := _barge_post(outer, hv - 0.35, deck + BARGE_RAIL, 2.2)
		var ia := _w(inner, -hvh)
		var ib := _w(inner, hvh)
		_barge_festoon(pa, pb, 0.35, 6)
		_barge_festoon(pa, Vector3(ib.x, top - 0.1, ib.y), 0.5, 7)
		_barge_festoon(pb, Vector3(ia.x, top - 0.1, ia.y), 0.5, 7)
	# The roof: a sun terrace behind a railing (umbrellas and a bar), or a plain roof with the
	# festoons strung over it on four posts.
	var tu0 := u0 - 0.15
	var tu1 := u1 + 0.15
	var tv := hvh + 0.15
	var canopy_top := terr
	if sty["terrace"]:
		_barge_rail(tu0, tu1, -tv, tv, terr, BARGE_RAIL, 0.08, sty["frame"])
		_barge_bar(tu1 - 1.0, 0.0, 0.3, minf(tv - 1.0, 2.0), terr, sty["deck"])
		var u := tu0 + 1.8
		while u <= tu1 - 2.8 and not sty.get("canopy", false):
			for v: float in ([0.0] if hv < 4.0 else [-tv * 0.5, tv * 0.5]):
				_barge_umbrella(u, v, terr, minf(1.2, tv * 0.42), sty["brella"])
			u += 3.4
		if sty.get("canopy", false):
			# The upper deck's canopy: slim posts every 2.6 m along both long sides, a pale roof
			# slab with a small overhang, and bulbs strung along its eaves; tables under it.
			var ch := 2.6
			canopy_top = terr + ch + 0.2
			var pu := tu0 + 0.4
			while pu <= tu1 - 0.3:
				for sd: float in [-1.0, 1.0]:
					_prism(_rect(pu, sd * (tv - 0.12), 0.05, 0.05), terr, terr + ch, sty["frame"], sty["frame"], M_STONE, M_STONE)
				pu += 2.6
			_prism(_rect((tu0 + tu1) * 0.5, 0.0, (tu1 - tu0) * 0.5 + 0.4, tv + 0.3), terr + ch, canopy_top,
					sty["frame"], sty["roof"], M_STONE, M_STONE)
			for sd: float in [-1.0, 1.0]:
				_barge_festoon(Vector3(_w(tu0, sd * (tv + 0.2)).x, terr + ch - 0.05, _w(tu0, sd * (tv + 0.2)).y),
						Vector3(_w(tu1, sd * (tv + 0.2)).x, terr + ch - 0.05, _w(tu1, sd * (tv + 0.2)).y), 0.3, maxi(6, roundi((tu1 - tu0) / 1.8)))
			var tu := tu0 + 2.0
			while tu <= tu1 - 3.2:
				for v: float in [-tv * 0.5, tv * 0.5]:
					_lbox(tu, v, 0.45, 0.45, terr, terr + 0.75, Color("#3a3029"), M_STONE, Color("#5a4a3c"))
				tu += 2.8
	if not sty.get("canopy", false):
		var posts: Array[Vector3] = []
		for c: Vector2 in [Vector2(tu0 + 0.3, -tv + 0.3), Vector2(tu1 - 0.3, -tv + 0.3), Vector2(tu1 - 0.3, tv - 0.3), Vector2(tu0 + 0.3, tv - 0.3)]:
			posts.append(_barge_post(c.x, c.y, terr, 2.6))
		var n := maxi(5, roundi((tu1 - tu0) / 2.5))
		_barge_festoon(posts[0], posts[1], 0.45, n)
		_barge_festoon(posts[3], posts[2], 0.45, n)
		_barge_festoon(posts[0], posts[2], 0.6, n + 1)
	# A flagpole at the -u end with the white-and-red flag.
	var fp := _barge_post(-hu + r + 0.4, 0.0, deck, 4.2)
	var fd := Vector3(_b.x, 0.0, _b.y) * 1.2
	_mode = M_STONE
	var nf := Vector3(_a.x, 0.0, _a.y)
	_quad(fp - Vector3.UP * 0.4, fp - Vector3.UP * 0.4 + fd, fp + fd, fp, nf, BARGE_FLAG_W)
	_quad(fp - Vector3.UP * 0.8, fp - Vector3.UP * 0.8 + fd, fp - Vector3.UP * 0.4 + fd, fp - Vector3.UP * 0.4, nf, BARGE_FLAG_R)
	# The name in neon standing on the roof's edge, on the face the game's camera sees most
	# (BEHIND_FACE, as the other landmarks' signs): on the river's north-south run that is the
	# deckhouse's southern end, read by whoever drives up the boulevard.
	var word: String = sty["word"]
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(u1 + 0.11, 0.0), 2.0 * hvh], [-_a, _w(u0 - 0.11, 0.0), 2.0 * hvh],
			[_b, _w((u0 + u1) * 0.5, hvh + 0.11), u1 - u0], [-_b, _w((u0 + u1) * 0.5, -hvh - 0.11), u1 - u0]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var k := minf(0.5, (room - 1.0) / Neon.length_of(word))
	var nrm := Vector3(out.x, 0.0, out.y)
	var base := canopy_top + 0.3 if sty.get("canopy", false) else terr + (BARGE_RAIL if sty["terrace"] else 0.0)
	signs.append([word, Vector3(at.x, base + 0.02, at.y), nrm, k, sty["tube"]])


## The houseboats: a short steel hull, a timber cabin with a band of windows and a flat roof on a
## small overhang, a railing round the open deck at one end.
func _build_houseboats(site: Dictionary) -> void:
	var none := Color(0, 0, 0, 0)
	var i := 0
	for f: Array in site["frames"]:
		var g := _barge_set(f)
		_walls.clear()
		_caps.clear()
		var hu: float = f[3]
		var hv: float = f[4]
		var deck := g + 0.6
		var r := minf(0.9, hv * 0.35)
		var hull := _barge_hull(hu, hv, r)
		_prism(hull, g - 0.4, g + 0.15, Color("#3a2b26"), none, M_STONE)
		_prism(hull, g + 0.15, deck, Color("#2d3238"), Color("#8f7255"), M_STONE, M_STONE)
		_collide(hull)
		var wall: Color = HOUSEBOAT_WALLS[i % HOUSEBOAT_WALLS.size()]
		i += 1
		var c0 := -hu + r + maxf(1.5, hu * 0.5)
		var c1 := hu - r * 0.5
		var cv := hv - 0.35
		var cab := _rect((c0 + c1) * 0.5, 0.0, (c1 - c0) * 0.5, cv)
		_prism(cab, deck, deck + 2.5, wall, none, M_STONE)
		# The windows: a glass band proud of the long walls (lit at night).
		for sd: float in [-1.0, 1.0]:
			var w0 := _w(c0 + 0.6, sd * (cv + 0.03))
			var w1 := _w(c1 - 0.6, sd * (cv + 0.03))
			var keep := _mode
			_mode = M_PAVILION
			_quad(Vector3(w0.x, deck + 0.9, w0.y), Vector3(w1.x, deck + 0.9, w1.y), Vector3(w1.x, deck + 2.0, w1.y),
					Vector3(w0.x, deck + 2.0, w0.y), Vector3(_b.x, 0.0, _b.y) * sd, Color("#6b8794"))
			_mode = keep
		_prism(_rect((c0 + c1) * 0.5, 0.0, (c1 - c0) * 0.5 + 0.3, cv + 0.3), deck + 2.5, deck + 2.7,
				wall.darkened(0.3), Color("#3b3f44"), M_STONE, M_STONE)
		_barge_rail(-hu + r, c0 - 0.05, -hv + 0.05, hv - 0.05, deck, 0.9, 0.06, Color("#c9ccd0"))


# --- The sailing marina in Port Czerniakowski (2026-11-02, spec docs/landmarks/specs/przystan.md) ---

## F's ask: the "przystań dla żaglówek" at the harbour on the Czerniakowska bank. OpenStreetMap
## maps its club house as an unnamed 14 m "building" standing in the water at the dam's west end,
## and the finger piers of the small south basin only as footpaths. The model: the club house on
## its outline (white walls, a glazed upper floor, a red hipped roof, a flagpole, a neon name),
## lit pier-end lamps, sailboats berthed between the fingers and along the dam, and more on
## buoys in the big basin, all bows to the wind. Built from the map's own outline and the water
## map (no photos in the cloud: the Mac check settles colours and the berth count).
const MARINA_AT := Vector2(1588.5, 1589.0)  # inside the unnamed club house
const MARINA_BOX := Rect2(1535.0, 1480.0, 130.0, 215.0)
## Berths between the fingers: centre z of each slip, and the x of its boats' centres.
const MARINA_SLIPS := [[1641.2, [1601.0, 1611.5]], [1647.2, [1601.0, 1611.0]], [1652.8, [1601.5, 1610.5]], [1658.5, [1601.5, 1608.0]]]
## Boats lying along the dam's north face (z, x) and on buoys in the basin (x, z).
const MARINA_DAM := [Vector2(1593.0, 1614.2), Vector2(1604.5, 1614.2), Vector2(1616.0, 1614.2), Vector2(1627.5, 1614.2), Vector2(1639.0, 1614.4)]
const MARINA_BUOYS := [Vector2(1618.0, 1470.0), Vector2(1640.0, 1492.0), Vector2(1620.0, 1515.0), Vector2(1645.0, 1535.0),
		Vector2(1624.0, 1556.0), Vector2(1598.0, 1530.0), Vector2(1636.0, 1572.0), Vector2(1604.0, 1580.0)]
const MARINA_LAMPS := [Vector2(1621.0, 1638.6), Vector2(1620.0, 1644.8), Vector2(1615.0, 1650.1), Vector2(1617.0, 1655.9), Vector2(1611.0, 1661.7)]
const MARINA_HULLS := [Color("#f2f2ee"), Color("#1f3a5f"), Color("#f2f2ee"), Color("#a3262a"), Color("#e8e0c8"), Color("#2e6e6a"), Color("#f2f2ee"), Color("#3b3f46")]
const MARINA_WALL := Color("#efeee8")
const MARINA_ROOF := Color("#a4412e")
const MARINA_TRIM := Color("#1f3a5f")
const MARINA_NEON := Color(0.3, 0.75, 1.0)
const MARINA_WIND := Vector2(0.45, -0.89)  # the boats' bows: into the wind from the north-north-east


func _find_marina() -> void:
	var q := _tallest_at(MARINA_AT)
	if q.size() < 3:
		return
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))]
	# Tiny zones at the corners of the marina's extent keep the site's box over every boat (a
	# site's zone drops what stands in it, and nothing's centre stands in a 0.2 m square).
	for c: Vector2 in [MARINA_BOX.position, MARINA_BOX.end, Vector2(MARINA_BOX.position.x, MARINA_BOX.end.y),
			Vector2(MARINA_BOX.end.x, MARINA_BOX.position.y)]:
		zone.append(PackedVector2Array([c, c + Vector2(0.2, 0.0), c + Vector2(0.2, 0.2), c + Vector2(0.0, 0.2)]))
	_add_site("marina", zone)
	if not sites.is_empty() and sites[-1]["key"] == "marina":
		sites[-1]["club"] = q


# --- Port Czerniakowski (docs/landmarks/specs/port_*.md) ------------------------------------

const PORT_TIP := Vector2(1404.0, 687.0)
const PORT_WTW := Vector2(1420.0, 794.0)
const PORT_WTW_ANNEX := Vector2(1420.0, 807.0)
const PORT_WTW_WALL := Color("#f0efe8")
const PORT_WTW_ROOF := Color("#416993")
const PORT_WTW_BLUE := Color("#2457a0")
const PORT_WTW_GATE := Vector2(1437.5, 789.0)
const PORT_WTW_ALONG := Vector2(0.43, 0.90)
const PORT_FRAME := Color("#343c43")
const PORT_GLASS := Color("#748993")
const PORT_KAYAK_BLUE := Color("#315e94")

enum PortHall { KAYAK, WORKSHOP, LINK, BLUE, SOUTHWEST, NORTHEAST }

## The six outlines in order from the roof survey. The last column is rise above the eaves.
const PORT_HALLS := [
	[Vector2(1395, 755), 4.0, Color("#ecece4"), Color("#edece7"), 0.9],
	[Vector2(1425, 835), 7.4, Color("#969590"), Color("#424952"), 0.0],
	[Vector2(1429, 825), 3.4, Color("#807e78"), Color("#54575b"), 0.0],
	[Vector2(1450, 864), 4.2, Color("#c6c4b9"), Color("#a7c1d1"), 0.8],
	[Vector2(1456, 890), 3.5, Color("#88684f"), Color("#858c94"), 1.0],
	[Vector2(1468, 883), 3.7, Color("#95938a"), Color("#bac3c9"), 0.8],
]
const PORT_YARD_AXIS := Vector2(0.083, 0.997)
const PORT_YARD_OFFICE := Vector2(1315, 774.3)
const PORT_YARD_SHED := Vector2(1312.9, 757.5)
const PORT_YARD_LEAN := Vector2(1304.6, 755.5)
const PORT_BASIN_Z := Vector2(718.0, 905.0)
const PORT_BASIN_X := Vector2(1338.0, 1420.0)
const PORT_TIMBER := Color("#8a6a4c")
const PORT_DECK := Color("#4e3a2c")
const PORT_TENT_RED := Color("#c64d37")
const PORT_TENT_BEIGE := Color("#cbb99e")
const PORT_STRAW := Color("#c9a764")
const PORT_HOUSEBOATS := [Color("#3a3d42"), Color("#8f969c"), Color("#2c2f33")]
const PORT_COPPER := Color("#b26a3a")


func _find_port() -> void:
	var tip := _tallest_at(PORT_TIP)
	if tip.size() >= 3:
		_add_site("port_majami", [_ring_out(tip, 0.8)])
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(45.0)
	var wtw := _tallest_at(PORT_WTW)
	var annex := _tallest_at(PORT_WTW_ANNEX)
	if wtw.size() >= 3:
		_add_site("port_wtw", [_ring_out(wtw, 0.8), _ring_out(annex, 0.8)])
		sites[-1]["hall"] = wtw
		sites[-1]["annex"] = annex
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(15.0)
	var zone: Array = []
	var halls := {}
	for i in PORT_HALLS.size():
		var q := _tallest_at(PORT_HALLS[i][0])
		if q.size() >= 3:
			zone.append(_ring_out(q, 0.8))
			halls[i] = q
	if not zone.is_empty():
		_add_site("port_halls", zone)
		sites[-1]["halls"] = halls
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(21.0)
	var yard := [
		_port_yard_ring(PORT_YARD_OFFICE, 5.1, 8.0),
		_port_yard_ring(PORT_YARD_SHED, 11.9, 5.8),
		_port_yard_ring(PORT_YARD_LEAN, 8.8, 2.50),
	]
	_add_site("port_boatyard", yard)
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).expand(Vector2(1301, 711)).expand(Vector2(1334, 788))
	var b := Rect2(PORT_BASIN_X.x, PORT_BASIN_Z.x,
			PORT_BASIN_X.y - PORT_BASIN_X.x, PORT_BASIN_Z.y - PORT_BASIN_Z.x)
	# Tiny rings set the culling box, while leaving the quay and bank to the city.
	var corners: Array = []
	for c: Vector2 in [b.position, b.end, Vector2(b.position.x, b.end.y), Vector2(b.end.x, b.position.y)]:
		corners.append(PackedVector2Array([c, c + Vector2(0.2, 0), c + Vector2(0.2, 0.2), c + Vector2(0, 0.2)]))
	_add_site("port_basin", corners)


func _port_yard_ring(c: Vector2, along: float, across: float) -> PackedVector2Array:
	var a := PORT_YARD_AXIS * along
	var b := Vector2(PORT_YARD_AXIS.y, -PORT_YARD_AXIS.x) * across
	return PackedVector2Array([c - a - b, c + a - b, c + a + b, c - a + b])


## Start walls below the lowest corner and set the eaves from the floor's mean grade.
func _port_hall(q: PackedVector2Array, h: float, wall: Color, roof: Color, rise: float) -> float:
	if q.size() < 3:
		return 0.0
	_g = _mean_ground(q)
	var eave := _g + h
	_prism(kit_ccw(q), _ground_under(q) - 0.22, eave, wall, roof if rise == 0.0 else Color.TRANSPARENT, M_STONE, M_STONE)
	_collide(q)
	if rise > 0.0:
		var f := _barge_frame(q)
		_o = f[0]
		_a = f[1]
		_b = f[2]
		var hu: float = f[3]
		var hv: float = f[4]
		_gable(hu + 0.12, -hu - 0.12, 0.0, hv + 0.11, eave, rise, wall, roof)
	return eave


## Short high strips on the sheds and a two-tier window rhythm on the taller workshop.
func _port_hall_facades(q: PackedVector2Array, hall: int, wall: Color) -> void:
	for i in q.size():
		var a := q[i]
		var b := q[(i + 1) % q.size()]
		var out := _out(q, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")  # Profile: industrial
		match hall:
			PortHall.KAYAK:
				if width < 14.0 and out.y > 0.0:
					var doors := kit_rhythm(0.8, width - 0.8, [2, 2])
					for u: float in doors:
						kit_gateway(u, _g + 0.12, 2.9, 2.05, PORT_KAYAK_BLUE, false)
						for level: float in [0.9, 1.7, 2.5]:
							_kquad(u - 2.0, u + 2.0, _g + level, _g + level + 0.06, 0.085, PORT_KAYAK_BLUE)
					kit_edge_line(Vector2(width * 0.5 - 0.6, _g + 3.46),
							Vector2(width * 0.5 + 0.6, _g + 3.46), Color("#ffdfab"), 0.16)
				elif width > 20.0 and out.x > 0.0:
					for u: float in kit_rhythm(1.4, width - 1.4, [1, 1, -1, 1, 1]):
						kit_ribbon(u - 1.45, u + 1.45, _g + 2.68, 0.6, 1.0, PORT_FRAME, PORT_GLASS)
			PortHall.WORKSHOP:
				if width >= 9.0:
					var cols := kit_rhythm(0.5, width - 0.5, [1, 1, -0.7, 1, 1])
					kit_casements(cols, [_g + 4.45], 1.32, minf(width * 0.06, 0.83), PORT_FRAME, PORT_GLASS, Bars.MULLION, true)
					if width > 19.0:
						for u: float in [cols[0], cols[3]]:
							kit_gateway(u, _g + 0.15, 2.65, 1.45, PORT_FRAME, false)
						kit_shade(0.6, width - 0.6, _g + 3.72, 0.22, wall)
			PortHall.LINK:
				if width > 14.0 and out.x > 0.0:
					kit_panes(kit_rhythm(1.0, width - 1.0, [1, -1, 1, 1]), [_g + 2.1], 1.05, 0.63, PORT_GLASS)
			_:
				if width < 14.0 and out.y < 0.0:
					var bays := kit_rhythm(0.72, width - 0.72, [-0.55, 2, 1])
					kit_gateway(bays[0], _g + 0.1, 2.6, minf(width * 0.20, 2.35), PORT_FRAME, false)
					kit_casement(bays[1], _g + 1.1, 1.1, 0.51, PORT_FRAME, PORT_GLASS, Bars.MULLION)
				elif width > 14.0 and out.x > 0.0:
					for u: float in kit_rhythm(0.9, width - 0.9, [1, 1, -0.6, 1, 1]):
						kit_casement(u, _g + 2.0, 0.82, 0.64, PORT_FRAME, PORT_GLASS, Bars.NONE, false)


## The timber rigging apron and three simple A-frames of stacked shells.
func _port_kayak_yard() -> void:
	_o = Vector2(1408.2, 749.4)
	_a = Vector2(0.345, 0.939)
	_b = Vector2(_a.y, -_a.x)
	var apron := _rect(0.0, 0.0, 12.0, 4.8)
	var y := _mean_ground(apron) + 0.16
	_g = y
	_prism(apron, _ground_under(apron) - 0.12, y, PORT_TIMBER.darkened(0.24), Color("#ab9980"), M_STONE, M_STONE)
	for u: float in [-8.3, 0.7, 8.6]:
		for du: float in [-0.95, 0.95]:
			_lbox(u + du, 2.7, 0.055, 0.26, y, y + 1.48, PORT_FRAME)
		for k in 3:
			var level := y + 0.42 + 0.46 * k
			_lbox(u, 2.7, 1.03, 0.32, level - 0.10, level, PORT_FRAME)
			var hull := _lpoly([[u - 2.6, 2.7], [u - 1.4, 2.46], [u + 1.3, 2.46],
					[u + 2.7, 2.7], [u + 1.3, 2.94], [u - 1.4, 2.94]])
			var col: Color = [Color("#e5ddc8"), Color("#c59352"), Color("#c9d2d3")][k]
			_prism(hull, level - 0.025, level + 0.14, col.darkened(0.18), col, M_STONE, M_STONE)


## The fascia is a continuous blue band with a shallow arched plate at the basin entrance.
func _port_wtw_front(q: PackedVector2Array, eave: float) -> void:
	var front := kit_front_out(q[0], q[1], _out(q, q[0], q[1]))
	var bays := kit_rhythm(0.9, front - 0.9, [1, 1, 1, 1, 2, 1, 1, 1, 1])
	var mid := bays[4]
	kit_night("industrial")  # Profile: industrial
	kit_shade(0.25, front - 0.25, eave - 0.34, 0.22, PORT_WTW_WALL)
	_kbox(0.0, front, 0.04, 0.25, eave - 0.35, eave + 0.49, PORT_WTW_BLUE)
	var n := Vector3(_b.x, 0, _b.y)
	var y := eave + 0.49
	for k in 12:
		var a := PI * float(k) / 12.0
		var b := PI * float(k + 1) / 12.0
		var ua := mid + 3.08 * cos(a)
		var ub := mid + 3.08 * cos(b)
		_ktri(mid, y, ua, y + 1.14 * sin(a), ub, y + 1.14 * sin(b), 0.25, PORT_WTW_BLUE)
	for i in bays.size():
		if i != 4:
			kit_casement(bays[i], _g + 1.1, 1.2, 0.78, PORT_FRAME, PORT_GLASS, Bars.MULLION)
	kit_gateway(mid, _g + 0.1, 2.65, 1.5, PORT_FRAME, false)
	kit_lobby(mid - 1.2, mid + 1.2, 2.46, Color("#b9a17e"), true)
	var lettering := _w(mid, 0.31)
	signs.append(["WTW", Vector3(lettering.x, eave + 0.69, lettering.y), n, 0.38, Color("#e1e7ed")])


func _port_wtw_gate() -> void:
	_o = PORT_WTW_GATE
	_a = PORT_WTW_ALONG
	_b = Vector2(_a.y, -_a.x)
	var g: float = map.terrain_height(_o.x, _o.y)
	_g = g
	for k in 14:
		_lbox(-4.45 + k * 0.69, 0.0, 0.045, 0.045, g - 0.05, g + 1.9, PORT_WTW_BLUE)
	for y: float in [0.18, 1.73]:
		_lbox(0, 0.015, 4.65, 0.065, g + y, g + y + 0.12, PORT_WTW_BLUE)
	var u := -6.75
	for du: float in [-0.8, 0.8]:
		_lbox(u + du, 0.0, 0.065, 0.07, g, g + 2.45, PORT_WTW_BLUE)
	var p := _w(u, 0.13)
	var n := Vector3(_b.x, 0.0, _b.y)
	var sign_centre := Vector3(p.x, g + 1.82, p.y)
	_disc(sign_centre, n, 1.55, 6, Color("#f2f1e8"))
	_disc(sign_centre + n * 0.055, n, 1.12, 6, PORT_WTW_BLUE)
	_kquad(u - 0.23, u + 0.23, g + 0.87, g + 1.97, 0.215, Color("#f2f1e8"))
	signs.append(["WTW", sign_centre + Vector3.UP * 0.08 + n * 0.13, n, 0.38, Color("#eceff0")])
	for anchor: float in [-8.7, 5.7]:
		_lbox(anchor, 0.9, 0.7, 0.48, g - 0.08, g + 0.17, Color("#a9a49a"))
		_lbox(anchor, 0.9, 0.10, 0.10, g + 0.15, g + 1.9, PORT_WTW_BLUE)
		_lbox(anchor, 0.93, 0.59, 0.08, g + 1.61, g + 1.74, PORT_WTW_BLUE)
		for side: float in [-1.0, 1.0]:
			var foot := _w(anchor, 0.9)
			var tip := _w(anchor + side * 0.64, 0.9)
			_beam(Vector3(foot.x, g + 0.25, foot.y), Vector3(tip.x, g + 0.77, tip.y), 0.12, PORT_WTW_BLUE)


func _build_port_halls(site: Dictionary) -> void:
	for i: int in site["halls"]:
		var h: Array = PORT_HALLS[i]
		var q: PackedVector2Array = site["halls"][i]
		var eave := _port_hall(q, h[1], h[2], h[3], h[4])
		if i == PortHall.KAYAK:
			var f := _barge_frame(q)
			_lbox(0.0, 0.0, float(f[3]) + 0.12, 0.15, eave + 0.90, eave + 0.98, PORT_KAYAK_BLUE)
		_port_hall_facades(q, i, h[2])
	if site["halls"].has(PortHall.KAYAK):
		_port_kayak_yard()


func _build_port_wtw(site: Dictionary) -> void:
	var q: PackedVector2Array = site["hall"]
	var eave := _port_hall(q, 4.0, PORT_WTW_WALL, PORT_WTW_ROOF, 0.85)
	_port_wtw_front(q, eave)
	var side := kit_front_out(q[1], q[2], _out(q, q[1], q[2]))
	kit_night("industrial")
	var side_bays := kit_rhythm(0.8, side - 0.8, [2, -0.5, 1])
	kit_gateway(side_bays[0], _g + 0.10, 2.7, 1.9, PORT_WTW_BLUE, false)
	kit_casement(side_bays[1], _g + 1.56, 1.12, 0.57, PORT_FRAME, PORT_GLASS, Bars.MULLION)
	var annex: PackedVector2Array = site["annex"]
	_port_hall(annex, 3.0, Color("#d9dbd7"), Color("#637786"), 0.0)
	for i in annex.size():
		var a := annex[i]
		var b := annex[(i + 1) % annex.size()]
		if a.distance_to(b) > 9.0 and _out(annex, a, b).y > 0.0:
			var width := kit_front_out(a, b, _out(annex, a, b))
			kit_night("industrial")
			kit_panes(kit_rhythm(0.7, width - 0.7, [1, 1, -0.6, 1]), [_g + 1.56], 1.08, 0.71, PORT_GLASS)
	_port_wtw_gate()


func _build_port_boatyard(site: Dictionary) -> void:
	var q: Array = site["zone"]
	_port_hall(q[0], 7.4, Color("#81909a"), Color("#45484b"), 0.0)
	_port_hall(q[1], 4.3, Color("#b8b9b2"), Color("#9fb6c3"), 0.9)
	_port_hall(q[2], 2.75, Color("#939b9c"), Color("#747d84"), 0.0)
	_port_boatyard_facades(q[0], q[1])
	_port_dry_storage()


func _port_boatyard_facades(office: PackedVector2Array, shed: PackedVector2Array) -> void:
	_g = _mean_ground(office)
	for i in office.size():
		var a := office[i]
		var b := office[(i + 1) % office.size()]
		var out := _out(office, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")  # Profile: industrial
		if out.x < -0.8:
			_kquad(0.55, width - 0.55, _g + 0.29, _g + 5.65, 0.025, Color("#356477"))
			_ktri(0.58, _g + 0.3, width - 0.55, _g + 0.3, 1.2, _g + 5.45, 0.055, Color("#bd945c"))
			kit_panes(kit_rhythm(0.75, width - 0.75, [2, 1, 1, 1, -1, 2]), [_g + 5.89], 0.92, 0.76, PORT_GLASS)
		else:
			var cols := kit_rhythm(0.65, width - 0.65, [2, 1, 1, 1, -0.6, 2])
			kit_casements(cols, [_g + 4.75], 1.02, minf(width * 0.037, 0.64), PORT_FRAME, PORT_GLASS, Bars.MULLION, false)
			if out.x > 0.8:
				kit_gateway(cols.back(), _g + 0.1, 2.42, 0.88, PORT_FRAME, false)
	_g = _mean_ground(shed)
	for i in shed.size():
		var a := shed[i]
		var b := shed[(i + 1) % shed.size()]
		var out := _out(shed, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")
		if out.x > 0.8:
			var bays := kit_rhythm(1.05, width - 1.05, [2, 2, -1, 1])
			for u: float in [bays[0], bays[1]]:
				kit_gateway(u, _g + 0.1, 3.10, 2.7, Color("#506169"), false)
				for h: float in [0.9, 1.8, 2.7]:
					_kquad(u - 2.65, u + 2.65, _g + h, _g + h + 0.06, 0.09, Color("#728086"))
			kit_gateway(bays[2], _g + 0.1, 2.18, 0.8, PORT_FRAME, false)
			kit_edge_line(Vector2(bays[2] - 0.54, _g + 2.61),
					Vector2(bays[2] + 0.54, _g + 2.61), Color("#ffdba6"), 0.15)
		elif width > 20.0:
			kit_panes(kit_rhythm(1.2, width - 1.2, [1, 1, 1, -2, 1, 1]), [_g + 2.85], 1.53, 0.65, PORT_GLASS)
		elif out.y < 0.0:
			kit_gateway(width * 0.5, _g + 0.12, 2.85, 2.0, Color("#506169"), false)


func _port_dry_storage() -> void:
	var i := 0
	for row: Array in [
		[Vector2(1307, 716), Vector2(0.34, 4.5), 6, Vector2(0.99, -0.14)],
		[Vector2(1315.4, 720), Vector2(0.38, 4.3), 5, Vector2(0.96, -0.27)],
		[Vector2(1328.4, 733.5), Vector2(0.20, 6.1), 4, Vector2(-0.08, -0.997)],
	]:
		for k in row[2]:
			var centre: Vector2 = row[0] + row[1] * k
			var bow: Vector2 = row[3]
			var length := 3.8 + 0.48 * ((i * 7) % 5)
			var grade: float = map.terrain_height(centre.x, centre.y)
			_o = centre
			_a = bow.normalized()
			_b = Vector2(_a.y, -_a.x)
			_g = grade
			_lbox(0.2, 0.0, length * 0.45, 0.25, grade + 0.22, grade + 0.50, Color("#747d80"))
			if i % 3 == 2:
				for u: float in [-0.94, 0.97]:
					_lbox(u, 0.0, 0.18, 0.70, grade - 0.05, grade + 0.46, PORT_TIMBER.darkened(0.22))
			else:
				for side: float in [-1.0, 1.0]:
					_lbox(-0.58, side * 0.65, 0.28, 0.16, grade - 0.06, grade + 0.52, Color("#31363a"))
			_port_motorboat(centre, bow, length, i, grade + 0.70)
			i += 1


## The open deck runs north of the service cabin, with the smaller kiosk tucked to the east.
const PORT_MAJAMI_AXIS := Vector2(0.40, 0.9165)
const PORT_MAJAMI_DECK := Vector2(1404.4, 680.6)
const PORT_MAJAMI_WALL := Color("#584335")


func _build_port_majami(_site: Dictionary) -> void:
	var d := Vector2(cos(deg_to_rad(-35.0)), sin(deg_to_rad(-35.0)))
	_build_barge({"key": "port_majami", "frame": [Vector2(1441, 661), Vector2(-d.y, d.x), d, 7.0, 2.8]})
	_o = PORT_MAJAMI_DECK
	_a = PORT_MAJAMI_AXIS
	_b = Vector2(_a.y, -_a.x)
	var terrace := _rect(0.0, 0.0, 8.5, 5.0)
	var deck := _mean_ground(terrace) + 0.45
	_g = deck - 0.45
	_prism(terrace, _ground_under(terrace) - 0.15, deck, PORT_DECK.darkened(0.18), PORT_DECK, M_STONE, M_STONE)
	var cabin := _rect(9.4, -1.2, 3.0, 4.6)
	var kiosk := _rect(9.8, 5.4, 1.8, 1.65)
	_port_hall(kiosk, 2.55, PORT_MAJAMI_WALL.lightened(0.12), Color("#545450"), 0.0)
	_port_hall(cabin, 3.0, PORT_MAJAMI_WALL, Color("#414748"), 0.42)
	var front := kit_front_out(cabin[3], cabin[0], _out(cabin, cabin[3], cabin[0]))
	kit_night("public_dark")  # Profile: public_dark
	var bays := kit_rhythm(0.55, front - 0.55, [2, -1, 1])
	kit_gateway(bays[1], _g + 0.12, 2.01, 0.51, Color("#332d29"), false)
	kit_shopfront(bays[0], _g + 0.15, _g + 1.92, 1.48, Color("#332d29"), Color("#807861"), Color("#a47c4f"))
	kit_face(0.03)
	kit_lobby(bays[0] - 1.28, bays[0] + 0.38, 1.83, Color("#c99963"), true)
	kit_face(0.0)
	_port_majami_terrace(terrace, deck)


func _port_majami_terrace(terrace: PackedVector2Array, deck: float) -> void:
	_o = PORT_MAJAMI_DECK
	_a = PORT_MAJAMI_AXIS
	_b = Vector2(_a.y, -_a.x)
	_g = deck - 0.45
	_barge_rail(-8.4, 8.38, -4.9, 4.9, deck, 0.88, 0.12, Color("#624a37"), 1.0, -1.35, 1.35)
	# Alternating high and low corners approximate the tensioned canvas over the open deck.
	var posts: Array[Vector3] = []
	for sail: Array in [[-4.35, PORT_TENT_BEIGE], [3.85, PORT_TENT_RED]]:
		var u: float = sail[0]
		var col: Color = sail[1]
		var points: Array[Vector3] = []
		var k := 0
		for corner: Vector2 in [Vector2(u - 3.2, -3.55), Vector2(u + 3.2, -3.55),
				Vector2(u + 3.2, 2.05), Vector2(u - 3.2, 2.05)]:
			var h := 3.45 if k % 2 == 0 else 2.55
			var point := _barge_post(corner.x, corner.y, deck, h)
			points.append(point)
			k += 1
		var mid := _w(u, -0.65)
		var centre := Vector3(mid.x, deck + 2.85, mid.y)
		_mode = M_STONE
		for i in points.size():
			var p0 := points[i]
			var p1 := points[(i + 1) % points.size()]
			var n := (p1 - p0).cross(centre - p0).normalized()
			if n.y < 0.0:
				n = -n
			_tri(p0, p1, centre, n, col, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, centre.y - _g)
			var lip := Vector3.DOWN * 0.035
			_tri(p0 + lip, p1 + lip, centre + lip, -n, col.darkened(0.16),
					Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, centre.y - _g)
		posts.append_array(points)
		for du: float in [-1.8, 1.65]:
			_lbox(u + du, -0.95, 0.49, 0.36, deck, deck + 0.71, Color("#604e3d"), M_STONE, Color("#96785a"))
	_barge_umbrella(-4.55, 3.12, deck, 1.14, PORT_STRAW)
	_barge_umbrella(3.9, 3.25, deck, 1.14, PORT_STRAW)
	for u: float in [-6.8, 1.7]:
		var fp := _w(u, 7.0)
		var fg: float = map.terrain_height(fp.x, fp.y)
		_g = fg
		_prism(_circle(fp, 0.45, 8), fg - 0.02, fg + 0.40, Color("#2e2b28"), Color("#2e2b28"), M_STONE, M_STONE)
		for side: float in [-1.0, 1.0]:
			var ch := fp + _a * side * 1.27
			var grade: float = map.terrain_height(ch.x, ch.y)
			_prism(_circle(ch, 0.32, 6), grade, grade + 0.42, Color("#6d5744"), Color("#987b5a"), M_STONE, M_STONE)
	_collide(terrace)
	_port_majami_lights(posts, deck)


## Festoons follow the high sides of the two sails. The sign faces the approach along the tip.
func _port_majami_lights(posts: Array[Vector3], deck: float) -> void:
	for pair: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3),
			Vector2i(4, 5), Vector2i(5, 6), Vector2i(6, 7), Vector2i(1, 4)]:
		_barge_festoon(posts[pair.x] - Vector3.UP * 0.12, posts[pair.y] - Vector3.UP * 0.12, 0.27, 6)
	for u: float in [-6.8, 1.7]:
		var fp := _w(u, 7.0)
		var fg: float = map.terrain_height(fp.x, fp.y)
		_g = fg
		var ember := Color("#f98139")
		_prism(_circle(fp, 0.29, 6), fg + 0.38, fg + 0.47, ember, ember, M_LAMP, M_LAMP)
	var at := _w(4.9, 4.96)
	signs.append(["MAJAMI WAWA", Vector3(at.x, deck + 0.91, at.y), Vector3(_b.x, 0, _b.y), 0.36, Color("#fa806a")])


## West quay's long rows of short stern-to berths. The gaps hold three larger houseboats.
const PORT_WEST_RUNS := [
	[Vector2(1342.3, 719.0), Vector2(1342.7, 736.8)],
	[Vector2(1343.3, 756.0), Vector2(1344.0, 803.8)],
	[Vector2(1345.4, 822.0), Vector2(1356.2, 866.0)],
	[Vector2(1362.6, 883.0), Vector2(1367.8, 904.0)],
]
const PORT_EAST_PIERS := [
	[Vector2(1380.6, 787.6), Vector2(1370.7, 790.1), Vector2(1370.1, 784.7), Vector2(1372.1, 800.5)],
	[Vector2(1385.8, 812.6), Vector2(1376.7, 815.6), Vector2(1375.9, 811.1), Vector2(1382.5, 843.0)],
	[Vector2(1404.4, 874.1), Vector2(1396.4, 876.8), Vector2(1393.8, 867.5), Vector2(1403.7, 899.1)],
]


func _build_port_basin(_site: Dictionary) -> void:
	var index := 0
	for run: Array in PORT_WEST_RUNS:
		var start: Vector2 = run[0]
		var end: Vector2 = run[1]
		var along := (end - start).normalized()
		var into := Vector2(along.y, -along.x)
		_port_finger(start, end, 0.66)
		var berths := floori(start.distance_to(end) / 3.1)
		for k in berths:
			if index in [7, 27]:
				index += 1
				continue
			var quay := start.lerp(end, (float(k) + 0.5) / berths)
			var length := 4.2 + float((index * 7) % 8) * 0.45
			var bow := into.rotated(0.035 * float(index % 5 - 2))
			_port_motorboat(quay + bow * (1.15 + length * 0.5), bow, length, index)
			index += 1
	_port_houseboat(Vector2(1346.8, 746.5), Vector2(0.04, 1).normalized(), 0)
	_port_houseboat(Vector2(1350.5, 812.3), Vector2(0.12, 1).normalized(), 1)
	_port_houseboat(Vector2(1364.0, 875.0), Vector2(0.30, 1).normalized(), 2)
	_port_motorboat(Vector2(1370.5, 753.0), Vector2(-0.1, -1).normalized(), 10.6, 6)
	for i in PORT_EAST_PIERS.size():
		var pier: Array = PORT_EAST_PIERS[i]
		var shore: Vector2 = pier[0]
		var junction: Vector2 = pier[1]
		var start: Vector2 = pier[2]
		var end: Vector2 = pier[3]
		_port_finger(shore, junction, 1.48, true, 0.08)
		var deck := _port_finger(start, end, 1.30, true)
		var along := (end - start).normalized()
		var into := Vector2(-along.y, along.x)
		var positions: Array = [[0.20, 0.83], [0.39, 0.57, 0.79], [0.15, 0.37, 0.61]][i]
		for t: float in positions:
			var length := 5.0 + 0.47 * float((index * 5) % 6)
			_port_motorboat(start.lerp(end, t) + into * (1.1 + length * 0.5), into, length, index)
			index += 1
		var at := end - along * 0.44
		_o = at
		_a = along
		_b = into
		_g = deck - 0.42
		_lbox(0, 0, 0.16, 0.16, deck - 0.10, deck + 0.41, PORT_FRAME)
		var lamp := Color("#ffda9b")
		_prism(_rect(0, 0, 0.17, 0.17), deck + 0.40, deck + 0.59, lamp, lamp, M_LAMP, M_LAMP)


## The basin's water follows the game's terrain grid. Follow it under the long boardwalks, with
## a level cross-section and a slope up each gangway. Larger east piers carry edge collision.
func _port_finger(a: Vector2, b: Vector2, width: float, solid := false, lift := 0.0) -> float:
	var side := (b - a).normalized().orthogonal()
	var across := side * width * 0.5
	var steps := ceili(a.distance_to(b) / 4.0)
	var inner := PORT_TIMBER.darkened(0.38)
	_mode = M_STONE
	var previous_left := Vector3.ZERO
	var previous_right := Vector3.ZERO
	for i in range(steps + 1):
		var p := a.lerp(b, float(i) / steps)
		var left := p - across
		var right := p + across
		var deck := maxf(map.terrain_height(left.x, left.y), map.terrain_height(right.x, right.y)) + 0.42 + lift
		var next_left := Vector3(left.x, deck, left.y)
		var next_right := Vector3(right.x, deck, right.y)
		_g = deck - 0.42
		if i > 0:
			var n := (next_left - previous_left).cross(previous_right - previous_left).normalized()
			_quad(previous_left, next_left, next_right, previous_right, n if n.y > 0.0 else -n, PORT_TIMBER)
			var down := Vector3.DOWN * 0.35
			var out := Vector3(side.x, 0, side.y)
			_quad(previous_left + down, next_left + down, next_left, previous_left, -out, inner)
			_quad(previous_right + down, next_right + down, next_right, previous_right, out, inner)
		previous_left = next_left
		previous_right = next_right
	if solid:
		_collide(PackedVector2Array([a - across, b - across, b + across, a + across]))
	return previous_left.y


## Small motorboat with a tapered hull, pale deck and a screen. The height is shared for
## boats on the basin and lifted by the trailer's height for boats in the dry yard.
func _port_motorboat(c: Vector2, d: Vector2, length: float, i: int, base := INF) -> void:
	var a := d.normalized()
	var b := Vector2(-a.y, a.x)
	var hl := length * 0.5
	var hb := minf(length * 0.155, 1.24)
	var hull := PackedVector2Array([c + a * hl, c + a * hl * 0.4 + b * hb, c - a * hl + b * hb * 0.9,
			c - a * hl - b * hb * 0.9, c + a * hl * 0.4 - b * hb])
	var g := base
	if base == INF:
		g = map.terrain_height(c.x, c.y)
		for p in hull:
			g = maxf(g, map.terrain_height(p.x, p.y))
	_g = g
	var col: Color = MARINA_HULLS[(i * 3) % MARINA_HULLS.size()]
	_prism(hull, g - 0.3, g + 0.16, Color("#2b2f36"), Color.TRANSPARENT, M_STONE)
	_prism(hull, g + 0.16, g + 0.62, col, Color("#e4ded0"), M_STONE, M_STONE)
	var cs := c + a * hl * 0.05
	var con := PackedVector2Array([cs + a * 0.5 + b * hb * 0.55, cs - a * 0.6 + b * hb * 0.55,
			cs - a * 0.6 - b * hb * 0.55, cs + a * 0.5 - b * hb * 0.55])
	_prism(con, g + 0.61, g + 0.97, Color("#e9e8e2"), Color("#d6d4cc"), M_STONE, M_STONE)
	var w0 := cs + a * 0.47 + b * hb * 0.54
	var w1 := cs + a * 0.47 - b * hb * 0.54
	var rake := Vector3(-a.x, 0, -a.y) * 0.14
	_quad(Vector3(w0.x, g + 0.955, w0.y), Vector3(w1.x, g + 0.955, w1.y),
			Vector3(w1.x, g + 1.28, w1.y) + rake, Vector3(w0.x, g + 1.28, w0.y) + rake,
			Vector3(a.x, 0.42, a.y).normalized(), Color("#4b6470"))
	if i % 2 == 1:
		var cover := PackedVector2Array([c - a * hl * 0.35 + b * hb * 0.78, c - a * hl * 0.9 + b * hb * 0.72,
				c - a * hl * 0.9 - b * hb * 0.72, c - a * hl * 0.35 - b * hb * 0.78])
		var canvas: Color = [Color("#26476a"), Color("#606e70"), Color("#a99c81")][i % 3]
		_prism(cover, g + 0.60, g + 0.88, canvas.darkened(0.27), canvas, M_STONE, M_STONE)


## The three different houseboat roofs from the winter photos, with glazing on the basin side.
func _port_houseboat(c: Vector2, d: Vector2, i: int) -> void:
	_o = c
	_a = d
	_b = Vector2(d.y, -d.x)
	var hu := 5.75 + float(i % 2) * 1.05
	var hv := 2.12
	var col: Color = PORT_HOUSEBOATS[i]
	var hull := _rect(0, 0, hu, hv)
	var water := _mean_ground(hull)
	_g = water
	var cabin := _rect(-0.35, 0, hu - 1.45, hv - 0.29)
	_prism(hull, water - 0.36, water + 0.55, Color("#3b3e43"), Color("#6c5a48"), M_STONE, M_STONE)
	_prism(cabin, water + 0.53, water + 2.91, col, Color.TRANSPARENT, M_STONE)
	if i == 2:
		_gable(hu - 1.78, -hu + 1.08, 0.0, hv - 0.25, water + 2.91, 1.04, col, PORT_COPPER)
	else:
		_prism(_rect(-0.35, 0, hu - 1.4, hv - 0.23), water + 2.9, water + 3.09,
				col.lightened(0.1), col.darkened(0.15), M_STONE, M_STONE)
		if i == 1:
			_barge_rail(-hu + 1.1, hu - 1.8, -hv + 0.33, hv - 0.33, water + 3.08, 0.64, 0.06, Color("#c9ccd0"))
	_collide(hull)
	var width := kit_front_out(cabin[2], cabin[3], Vector2(d.y, -d.x))
	kit_night("hotel_grid")  # Profile: hotel_grid keeps the houseboat glazing pale warm.
	kit_flat(width)
	for u: float in kit_rhythm(0.4, width - 0.4, [-0.6, 2, 2, -0.45]):
		kit_casement(u, water + 1.11, 1.24, minf(width * 0.154, 1.40), Color("#30373a"), Color("#798d91"), Bars.MULLION, false)


## Monkey Love's garden at Bulwar Flotylli Pińskiej 1A, south of Most Łazienkowski (F, 2026-11-07,
## his photos IMG_7476-7477), as the parody "Małpi Love": dark vertical-board timber cabins under
## low black metal gables, one end wall painted yolk yellow, a grey-roofed kiosk, and between them a
## gravel garden of plank tables and benches under white market umbrellas, with festoons. The OSM
## outline (one block, 4.3 m) is the whole garden: the cabins take its two ends and its two bumps.
const MONKEY_AT := Vector2(1736.0, 1320.0)
const MONKEY_WALL := Color("#5c3d28")
const MONKEY_BATTEN := Color("#3f291b")
const MONKEY_ROOF := Color("#2a2d30")
const MONKEY_KIOSK_ROOF := Color("#8b9095")
const MONKEY_YELLOW := Color("#f0ac1c")
const MONKEY_GRAVEL := Color("#cdc3ae")
const MONKEY_UMBRELLA := Color("#ecebe4")
const MONKEY_PLANK := Color("#9a7552")


func _find_monkey() -> void:
	var q := _tallest_at(MONKEY_AT)
	if q.size() < 3:
		return
	_add_site("monkey_love", [_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "monkey_love":
		sites[-1]["garden"] = q


## A timber cabin at a local spot: board walls (dark battens every 0.6 m on the long sides), a
## low gable along u with an overhang, and its ring for the cars. Returns the eaves height.
func _monkey_cabin(cu: float, cv: float, hu: float, hv: float, g: float, h: float, roof: Color) -> float:
	var none := Color(0, 0, 0, 0)
	var eave := g + h
	_prism(_rect(cu, cv, hu, hv), g - 0.3, eave, MONKEY_WALL, none, M_STONE)
	_collide(_rect(cu, cv, hu, hv))
	for sd: float in [-1.0, 1.0]:
		var k := 0
		var u := cu - hu + 0.3
		while u < cu + hu - 0.2:
			if k % 2 == 1:
				_lbox(u, cv + sd * (hv + 0.03), 0.04, 0.03, g, eave - 0.05, MONKEY_BATTEN, M_STONE)
			u += 0.6
			k += 1
	var keep := _o
	_o = _w(cu, cv)
	_gable(hu + 0.4, -hu - 0.4, 0.0, hv + 0.45, eave, minf(0.9, hv * 0.3), MONKEY_WALL, roof)
	_o = keep
	return eave


func _build_monkey_love(site: Dictionary) -> void:
	var q: PackedVector2Array = site["garden"]
	var f := _barge_frame(q)
	if f.is_empty():
		return
	_barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var g := INF
	for p in q:
		g = minf(g, map.terrain_height(p.x, p.y))
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# The gravel garden over the strip between the cabins.
	var mid := minf(7.5, hu * 0.45)
	_prism(_rect(0.0, 0.0, mid, hv - 0.3), g - 0.3, g + 0.05, MONKEY_GRAVEL.darkened(0.2), MONKEY_GRAVEL, M_STONE, M_STONE)
	# The cabins at both ends of the strip (the north one with the yellow end wall and door).
	var cab := minf(4.0, (hu - mid) * 0.5 + 0.3)
	var n_u := -hu + cab + 0.3
	var s_u := hu - cab - 0.3
	var cv := minf(4.5, hv - 0.6)
	var eave := _monkey_cabin(n_u, 0.0, cab, cv, g, 3.0, MONKEY_ROOF)
	_monkey_cabin(s_u, 0.0, cab, cv, g, 2.8, MONKEY_ROOF)
	# The yellow bay on the north cabin's garden end: the painted wall and a dark door in it.
	_lbox(n_u + cab + 0.04, -cv * 0.35, 0.04, cv * 0.45, g, eave - 0.1, MONKEY_YELLOW, M_STONE)
	_lbox(n_u + cab + 0.08, -cv * 0.35, 0.03, 0.55, g, g + 2.1, Color("#2c2620"), M_STONE)
	# The kiosk on the river-side bump (grey roof, as behind the cabins in IMG_7476) and the bar
	# hut on the land-side bump, if the outline has them (the strip is half as wide as the box).
	if hv > 8.0:
		var bump := hv - 5.6
		_monkey_cabin(3.6, -hv + bump * 0.5 + 0.2, 2.9, bump * 0.45, g, 2.6, MONKEY_KIOSK_ROOF)
		_monkey_cabin(-3.7, hv - bump * 0.5 - 0.2, 2.9, bump * 0.45, g, 2.6, MONKEY_ROOF)
	# Plank tables with two benches each, under white market umbrellas: two rows down the garden.
	var k := 0
	for row: float in [-1.0, 1.0]:
		var uu := -mid + 2.4
		while uu <= mid - 2.0:
			var v := row * minf(2.6, hv * 0.3)
			_lbox(uu, v, 0.9, 0.4, g, g + 0.75, MONKEY_PLANK.darkened(0.2), M_STONE, MONKEY_PLANK)
			for sd: float in [-1.0, 1.0]:
				_lbox(uu, v + sd * 0.75, 0.9, 0.16, g, g + 0.45, MONKEY_PLANK.darkened(0.3), M_STONE, MONKEY_PLANK.darkened(0.1))
			if k % 2 == 0:
				_prism(_rect(uu, v, 0.04, 0.04), g + 0.75, g + 2.4, BARGE_POST, none, M_STONE)
				_mode = M_STONE
				_pyramid(_circle(_w(uu, v), 1.7, 8), g + 2.25, g + 2.75, MONKEY_UMBRELLA)
			uu += 3.4
			k += 1
	# Festoons between the cabins' garden corners over the tables.
	var posts: Array[Vector3] = []
	for c: Vector2 in [Vector2(n_u + cab, -cv), Vector2(s_u - cab, -cv), Vector2(s_u - cab, cv), Vector2(n_u + cab, cv)]:
		posts.append(_barge_post(c.x, c.y, g, 3.1))
	_barge_festoon(posts[0], posts[1], 0.6, 9)
	_barge_festoon(posts[3], posts[2], 0.6, 9)
	_barge_festoon(posts[0], posts[2], 0.8, 10)
	# The name on the north cabin's garden end, above the yellow bay, in warm neon.
	var at := _w(n_u + cab + 0.12, cv * 0.3)
	signs.append(["MAŁPI LOVE", Vector3(at.x, eave - 0.55, at.y), Vector3(_a.x, 0.0, _a.y), 0.34, Color(1.0, 0.72, 0.3)])
	_g = g


## True where the water map says there is open water (a boat's centre wants a metre of it).
func _marina_wet(p: Vector2, margin: float) -> bool:
	return not map.has_method("shore_distance") or map.shore_distance(p.x, p.y) > margin


func _build_marina(site: Dictionary) -> void:
	_marina_club(site["club"])
	var n := 0
	# Berths: boats along x with the bow to the east, two to a slip where the water goes on.
	for slip: Array in MARINA_SLIPS:
		for x: float in slip[1]:
			var c := Vector2(x, slip[0])
			if _marina_wet(c, 1.2) and _marina_wet(c + Vector2(4.0, 0.0), 0.6) and _marina_wet(c - Vector2(4.0, 0.0), 0.6):
				_sailboat(c, Vector2.RIGHT, 8.4 + 0.3 * (n % 3), n)
				n += 1
	# Alongside the dam, bows to the west, the head of the harbour.
	for c: Vector2 in MARINA_DAM:
		if _marina_wet(c, 0.8):
			_sailboat(c, Vector2.LEFT, 9.0 + 0.4 * (n % 3), n)
			n += 1
	# On buoys in the big basin, all bows into the wind, each a little off the next.
	for c: Vector2 in MARINA_BUOYS:
		if _marina_wet(c, 8.0):
			var d := MARINA_WIND.rotated(0.18 * float(n % 5 - 2)).normalized()
			_sailboat(c, d, 8.6 + 0.8 * (n % 4), n)
			_marina_buoy(c + d * 7.5)
			n += 1
	for c: Vector2 in MARINA_LAMPS:
		_marina_lamp(c)


## One sailboat on the water at `c`, bow towards `d`: a hull with a dark sheer band and a deck, a
## doghouse, a mast with a forestay and a furled sail on the boom.
func _sailboat(c: Vector2, d: Vector2, length: float, i: int) -> void:
	var g: float = map.terrain_height(c.x, c.y)
	_g = g
	var none := Color(0, 0, 0, 0)
	var a := d.normalized()
	var b := Vector2(-a.y, a.x)
	var hl := length * 0.5
	var hb := length * 0.15
	var hull := PackedVector2Array([c + a * hl, c + a * hl * 0.45 + b * hb, c - a * hl * 0.8 + b * hb, c - a * hl + b * hb * 0.7,
			c - a * hl - b * hb * 0.7, c - a * hl * 0.8 - b * hb, c + a * hl * 0.45 - b * hb])
	var col: Color = MARINA_HULLS[i % MARINA_HULLS.size()]
	_prism(hull, g - 0.35, g + 0.35, col.darkened(0.25), none, M_STONE)
	_prism(hull, g + 0.35, g + 0.85, col, Color("#c9a77a"), M_STONE, M_STONE)
	var cab := PackedVector2Array([c + a * hl * 0.15 + b * hb * 0.6, c - a * hl * 0.5 + b * hb * 0.6,
			c - a * hl * 0.5 - b * hb * 0.6, c + a * hl * 0.15 - b * hb * 0.6])
	_prism(cab, g + 0.85, g + 1.35, Color("#e9e8e2"), Color("#d9d8d0"), M_STONE, M_STONE)
	var m0 := c + a * hl * 0.12
	var top := Vector3(m0.x, g + length * 1.15, m0.y)
	_beam(Vector3(m0.x, g + 0.85, m0.y), top, 0.1, Color("#c9ced2"))
	var bow := c + a * hl * 0.92
	_beam(Vector3(bow.x, g + 0.85, bow.y), top, 0.03, Color("#8a9096"), false)
	var boom_end := c - a * hl * 0.85
	_beam(Vector3(m0.x, g + 1.5, m0.y), Vector3(boom_end.x, g + 1.55, boom_end.y), 0.1, Color("#c9ced2"))
	_beam(Vector3(m0.x, g + 1.75, m0.y), Vector3(boom_end.x, g + 1.75, boom_end.y), 0.34, Color("#f0eadb"))


## A mooring buoy: a small red drum on the water.
func _marina_buoy(p: Vector2) -> void:
	_g = map.terrain_height(p.x, p.y)
	var ring := _circle(p, 0.35, 6)
	_prism(ring, _g - 0.1, _g + 0.35, Color("#d4483b"), Color("#d4483b"), M_STONE, M_STONE)


## A pier-end lamp: a post with a warm lantern (it glows at night).
func _marina_lamp(p: Vector2) -> void:
	var g: float = map.terrain_height(p.x, p.y)
	_g = g
	var sq := PackedVector2Array([p + Vector2(-0.05, -0.05), p + Vector2(0.05, -0.05), p + Vector2(0.05, 0.05), p + Vector2(-0.05, 0.05)])
	_prism(sq, g, g + 2.2, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var lan := PackedVector2Array([p + Vector2(-0.14, -0.14), p + Vector2(0.14, -0.14), p + Vector2(0.14, 0.14), p + Vector2(-0.14, 0.14)])
	var keep := _mode
	_mode = M_LAMP
	_prism(lan, g + 2.2, g + 2.55, BARGE_BULB, BARGE_BULB, M_LAMP, M_LAMP)
	_mode = keep


## The club house on its mapped outline: piles into the water, white walls with a glazed upper
## band, a red hipped roof, a flagpole, and the name in neon on the face the camera sees.
func _marina_club(outline: PackedVector2Array) -> void:
	var none := Color(0, 0, 0, 0)
	var f := _barge_frame(outline)
	if f.is_empty():
		return
	_barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var low := INF
	var quay := -INF
	for p in outline:
		var h: float = map.terrain_height(p.x, p.y)
		low = minf(low, h)
		quay = maxf(quay, h)
	quay = maxf(quay, low + 0.8)
	_g = low
	_prism(outline, low - 0.8, quay, Color("#5b5650"), Color("#8a7a62"), M_STONE, M_STONE)
	var walls := _largest(Geometry2D.offset_polygon(outline, -0.3, Geometry2D.JOIN_MITER))
	if walls.size() < 3:
		walls = outline
	var eave := quay + 5.4
	_prism(walls, quay, quay + 2.7, MARINA_WALL, none, M_STONE)
	_prism(walls, quay + 2.7, eave, Color("#6e8a96"), none, M_PAVILION)
	_mullions(walls, quay + 2.7, eave, 1.6, 0.05, MARINA_WALL)
	_mode = M_STONE
	_prism(_rect(0.0, 0.0, hu + 0.5, hv + 0.5), eave, eave + 0.25, MARINA_TRIM, MARINA_ROOF, M_STONE, M_STONE)
	_hip(0.0, 0.0, hu + 0.45, hv + 0.45, eave + 0.25, 2.6, MARINA_ROOF)
	var fp := _w(-hu + 0.8, -hv + 0.8)
	var base := Vector3(fp.x, quay + 0.2, fp.y)
	_beam(base, base + Vector3.UP * 9.0, 0.12, Color("#c9ced2"))
	var nf := Vector3(_a.x, 0.0, _a.y)
	var fd := Vector3(_b.x, 0.0, _b.y) * 1.5
	_quad(base + Vector3.UP * 8.0, base + Vector3.UP * 8.0 + fd, base + Vector3.UP * 9.0 + fd, base + Vector3.UP * 9.0, nf, BARGE_FLAG_W)
	_quad(base + Vector3.UP * 7.0, base + Vector3.UP * 7.0 + fd, base + Vector3.UP * 8.0 + fd, base + Vector3.UP * 8.0, nf, BARGE_FLAG_R)
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(hu + 0.55, 0.0), 2.0 * hv], [-_a, _w(-hu - 0.55, 0.0), 2.0 * hv],
			[_b, _w(0.0, hv + 0.55), 2.0 * hu], [-_b, _w(0.0, -hv - 0.55), 2.0 * hu]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var word := "PRZYSTAŃ"
	var k := minf(0.5, (room - 1.0) / Neon.length_of(word))
	signs.append([word, Vector3(at.x, quay + 3.0, at.y), Vector3(out.x, 0.0, out.y), k, MARINA_NEON])
	_collide(outline)


# The cross-city line's underground station by the Palace (1963): above ground only two long
# pavilions by Romanowicz and Szymaniak, "oversized shelters" over the stairs down to the
# platforms. Built from their two OSM outlines as glass halls under a deep light fascia and a
# thin roof, the station's name on the side the camera sees.


# --- The Vistula boulevards' dressing (2026-11-02, docs/landmarks/specs/bulwary.md) -----------

## Where each group's outlines lie (the bake's buildings, found by position and kind).
const BULWAR_PAW_BOX := Rect2(-270.0, -1510.0, 250.0, 250.0)
const BULWAR_BAR_BOXES := [Rect2(25.0, -1110.0, 40.0, 45.0), Rect2(195.0, -1068.0, 50.0, 43.0), Rect2(670.0, -575.0, 42.0, 50.0)]
## Roughly towards the river on the left bank's run past Powiśle (plan).
const BULWAR_RIVER := Vector2(0.747, -0.665)
## The timber deck strips by the water: centre x, z and the shore's direction there (measured
## from the bake's shore runs, 4.5 m in from the edge, clear of buildings, steps, roads and
## the children's pool at BULWARY_POOL).
const BULWAR_DECKS := [
	[-457.4, -1814.1, -0.532, -0.847], [-427.2, -1766.0, -0.532, -0.847], [-349.3, -1645.1, -0.552, -0.834],
	[-315.1, -1596.7, -0.579, -0.815], [28.2, -1237.2, -0.772, -0.635],
	[84.1, -1191.1, -0.762, -0.647], [127.1, -1154.6, -0.762, -0.647], [206.9, -1086.5, -0.749, -0.662],
	[283.7, -1018.6, -0.742, -0.671], [339.4, -968.2, -0.742, -0.671], [388.0, -921.8, -0.680, -0.733],
	[640.1, -645.1, -0.621, -0.784], [696.9, -572.0, -0.593, -0.805], [761.4, -483.3, -0.582, -0.814],
	[808.8, -416.6, -0.575, -0.818], [840.4, -369.3, -0.583, -0.812], [880.5, -308.8, -0.573, -0.819],
]
const BULWAR_DECK_HU := 5.0    # a strip's half length along the shore
const BULWAR_DECK_HV := 1.6    # its half depth
const BULWAR_DECK_H := 0.25    # its top over the ground
const BULWAR_CONCRETE := Color("#c3c0b8")
const BULWAR_TIMBER := Color("#a37a52")
const BULWAR_GREEN := Color("#6d8b4b")
const BULWAR_GLASS := Color("#6f8c96")
const BULWAR_PAW_H := 3.6
## Per pavilion, north-west to south-east: its neon word ("" none), the umbrellas' canvas, and
## whether it is open (a lit glass front and a terrace) or shuttered for the season.
const BULWAR_PAWS := [
	["CUDAK", Color("#f2efe6"), true],
	["", Color("#2f6fb0"), true],
	["POMOSTEK", Color("#e9b23c"), true],
	["", Color("#d9483b"), false],
	["RZECZKA", Color("#3f9a76"), true],
	["BAR", Color("#efe6cf"), true],
]
## The containers' paint, in turn.
const BULWAR_BOXES := [Color("#2f6f8f"), Color("#c8452f"), Color("#e2b23a"), Color("#3f7a4f"), Color("#e8e4da"), Color("#38404a")]
## Per group (BULWAR_BAR_BOXES order): the neon word on its first box.
## Groups 3 to 7 are the extra kiosks of the row before Pawilon Tańca (TN_KIOSK_WORDS).
const BULWAR_BAR_WORDS := ["PIWO", "LEMONIADA", "ZAPIEKANKI", "GOFRY", "LODY", "PIWO", "ZAPIEKANKI", "KAWA"]
## Per group: which side of the boxes the chairs go, +1 the river's, -1 inland (measured in
## the shots: Karowa's containers stand in the park, the others with the road behind them).
const BULWAR_BAR_FRONT := [-1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
## The deck chairs' canvas, in turn.
const BULWAR_CANVAS := [Color("#2f6fb0"), Color("#ece6d4"), Color("#d9483b"), Color("#f0b429"), Color("#3f9a76")]


func _find_bulwar_dress() -> void:
	var paws: Array = []
	var bars: Array = []
	for bld in data.get("buildings", []):
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		var kind := str(bld.get("kind", ""))
		if kind == "pavilion" and BULWAR_PAW_BOX.has_point(c):
			paws.append(q)
			continue
		for i in BULWAR_BAR_BOXES.size():
			if (BULWAR_BAR_BOXES[i] as Rect2).has_point(c) and kind in ["pavilion", "service", "yes"]:
				bars.append([i, q])
				break
	# North-west to south-east along the river, so each keeps its style on both city paths.
	var along := func(a: PackedVector2Array, b: PackedVector2Array) -> bool:
		return _centre(a).dot(Vector2(0.665, 0.747)) < _centre(b).dot(Vector2(0.665, 0.747))
	paws.sort_custom(along)
	bars.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else along.call(a[1], b[1]))
	if not paws.is_empty():
		var zone: Array = []
		var frames: Array = []
		for q: PackedVector2Array in paws:
			zone.append(_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER)))
			frames.append(_barge_frame(q))
		_add_site("bulwary_pawilony", zone)
		if not sites.is_empty() and sites[-1]["key"] == "bulwary_pawilony":
			sites[-1]["frames"] = frames
	if not bars.is_empty():
		var zone: Array = []
		var items: Array = []
		for e: Array in bars:
			zone.append(_largest(Geometry2D.offset_polygon(e[1], 0.8, Geometry2D.JOIN_MITER)))
			items.append([e[0], _barge_frame(e[1])])
		# Phase C (2026-11-19, F's aerial photo of the Pawilon: ~10 dark kiosks in a row): five
		# more containers on the line of the mapped ones, each its own group (word, dark paint).
		var dir := TN_KIOSK_DIR.normalized()
		for k in TN_KIOSK_WORDS.size():
			var kc := TN_KIOSK_FROM + TN_KIOSK_DIR * (TN_KIOSK_STEP * float(k + 1) + 0.8)
			var kb := Vector2(-dir.y, dir.x)
			zone.append(PackedVector2Array([kc - dir * (TN_KIOSK_HU + 0.8) - kb * (TN_KIOSK_HV + 0.8), kc + dir * (TN_KIOSK_HU + 0.8) - kb * (TN_KIOSK_HV + 0.8),
					kc + dir * (TN_KIOSK_HU + 0.8) + kb * (TN_KIOSK_HV + 0.8), kc - dir * (TN_KIOSK_HU + 0.8) + kb * (TN_KIOSK_HV + 0.8)]))
			items.append([3 + k, [kc, dir, kb, TN_KIOSK_HU, TN_KIOSK_HV]])
		_add_site("bulwary_bary", zone)
		if not sites.is_empty() and sites[-1]["key"] == "bulwary_bary":
			sites[-1]["items"] = items
	# The deck strips: no building stands there, the zone is just their own plan.
	var decks: Array = []
	for d: Array in BULWAR_DECKS:
		var c := Vector2(d[0], d[1])
		var t := Vector2(d[2], d[3])
		var n := Vector2(-t.y, t.x)
		decks.append(PackedVector2Array([c - t * BULWAR_DECK_HU - n * BULWAR_DECK_HV, c + t * BULWAR_DECK_HU - n * BULWAR_DECK_HV,
				c + t * BULWAR_DECK_HU + n * BULWAR_DECK_HV, c - t * BULWAR_DECK_HU + n * BULWAR_DECK_HV]))
	_add_site("bulwary_pomosty", decks)


## Set the local frame on an outline's box (u along it, v across) with its v axis turned so
## +v points to the river; returns the ground (the lowest under the box).
func _bulwar_set(f: Array) -> float:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	if _b.dot(BULWAR_RIVER) < 0.0:
		_a = -_a
		_b = -_b
	var hu: float = f[3]
	var hv: float = f[4]
	_g = _ground_under(PackedVector2Array([_w(-hu, -hv), _w(hu, -hv), _w(hu, hv), _w(-hu, hv)]))
	return _g


func _build_bulwar_pavilions(site: Dictionary) -> void:
	var i := 0
	for f: Array in site["frames"]:
		var g := _bulwar_set(f)
		_walls.clear()
		_caps.clear()
		var sty: Array = BULWAR_PAWS[i % BULWAR_PAWS.size()]
		i += 1
		var hu: float = f[3]
		var hv: float = f[4]
		var top := g + BULWAR_PAW_H
		var body := _rect(0.0, 0.0, hu, hv)
		# The concrete box, its roof a lawn behind a low concrete rim.
		_prism(body, g, top, BULWAR_CONCRETE, BULWAR_GREEN, M_STONE, M_STONE)
		_collide(body)
		_barge_rail(-hu, hu, -hv, hv, top, 0.35, 0.25, BULWAR_CONCRETE.lightened(0.05))
		# The river front: a glass band between concrete ends, mullions every 2.4 m; lit warm
		# at night when the bar is open, dark grey shutters when it is not.
		var open: bool = sty[2]
		var gu := hu - 1.2
		var fy0 := g + 0.3
		var fy1 := top - 0.45
		var fv := hv + 0.04
		var a0 := _w(-gu, fv)
		var a1 := _w(gu, fv)
		var nr := Vector3(_b.x, 0.0, _b.y)
		_mode = M_PAVILION if open else M_STONE
		_quad(Vector3(a0.x, fy0, a0.y), Vector3(a1.x, fy0, a1.y), Vector3(a1.x, fy1, a1.y), Vector3(a0.x, fy1, a0.y), nr,
				BULWAR_GLASS if open else Color("#5d6166"))
		_mode = M_STONE
		var n := maxi(2, roundi(2.0 * gu / 2.4))
		for k in range(0, n + 1):
			var m0 := _w(-gu + 2.0 * gu * k / n - 0.06, fv + 0.05)
			var m1 := _w(-gu + 2.0 * gu * k / n + 0.06, fv + 0.05)
			_quad(Vector3(m0.x, fy0, m0.y), Vector3(m1.x, fy0, m1.y), Vector3(m1.x, fy1, m1.y), Vector3(m0.x, fy1, m0.y), nr, Color("#3b3f44"))
		# The back (the embankment's side): timber slats over the concrete, a dark door.
		var b0 := _w(-gu, -hv - 0.04)
		var b1 := _w(gu, -hv - 0.04)
		_quad(Vector3(b0.x, fy0, b0.y), Vector3(b1.x, fy0, b1.y), Vector3(b1.x, fy1, b1.y), Vector3(b0.x, fy1, b0.y), -nr, BULWAR_TIMBER)
		_lbox(gu * 0.5, -hv - 0.1, 0.6, 0.05, g, g + 2.3, Color("#2e2f31"))
		if not open:
			continue
		# The terrace before the glass: a timber deck, tables under umbrellas, deck chairs at
		# its ends, bulbs strung along the eave.
		var dv := 1.6
		_lbox(0.0, hv + dv, gu, dv - 0.05, g, g + 0.2, BULWAR_TIMBER, M_STONE, BULWAR_TIMBER.lightened(0.08))
		var u := -gu + 2.4
		var k := 0
		while u <= gu - 2.4:
			if k % 3 == 2:
				_bulwar_lezak(u - 0.4, hv + dv, g + 0.2, BULWAR_CANVAS[(i + k) % BULWAR_CANVAS.size()])
				_bulwar_lezak(u + 0.4, hv + dv, g + 0.2, BULWAR_CANVAS[(i + k + 1) % BULWAR_CANVAS.size()])
			else:
				_barge_umbrella(u, hv + dv, g + 0.2, 1.2, sty[1])
			u += 3.8
			k += 1
		var e0 := _w(-gu, hv + 0.15)
		var e1 := _w(gu, hv + 0.15)
		var pieces := maxi(1, roundi(2.0 * gu / 12.0))
		for p in pieces:
			var t0 := float(p) / pieces
			var t1 := float(p + 1) / pieces
			_barge_festoon(Vector3(lerpf(e0.x, e1.x, t0), top - 0.3, lerpf(e0.y, e1.y, t0)),
					Vector3(lerpf(e0.x, e1.x, t1), top - 0.3, lerpf(e0.y, e1.y, t1)), 0.35, 5)
		# The bar's name in neon on its rim, on the face the game's camera sees most.
		var word: String = sty[0]
		if word != "":
			_bulwar_sign(word, hu, hv, top + 0.35, Neon.colour_for(word, float(i) / 7.0))


## A neon word standing on a box's top edge (half sizes hu, hv in the current frame), on the
## face that looks most towards the game's camera (BEHIND_FACE), sized to fit that face.
func _bulwar_sign(word: String, hu: float, hv: float, y: float, tube: Color) -> void:
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(hu + 0.05, 0.0), 2.0 * hv], [-_a, _w(-hu - 0.05, 0.0), 2.0 * hv],
			[_b, _w(0.0, hv + 0.05), 2.0 * hu], [-_b, _w(0.0, -hv - 0.05), 2.0 * hu]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var k := minf(0.4, maxf(0.15, (room - 0.6) / Neon.length_of(word)))
	signs.append([word, Vector3(at.x, y + 0.02, at.y), Vector3(out.x, 0.0, out.y), k, tube])


func _build_bulwar_bars(site: Dictionary) -> void:
	var i := 0
	var signed := {}
	for e: Array in site["items"]:
		var grp: int = e[0]
		var f: Array = e[1]
		var g := _bulwar_set(f)
		_walls.clear()
		_caps.clear()
		var hu: float = f[3]
		var hv: float = f[4]
		var col: Color = BULWAR_BOXES[i % BULWAR_BOXES.size()] if grp < 3 else TN_KIOSK_COLS[(grp - 3) % TN_KIOSK_COLS.size()]
		i += 1
		var body := _rect(0.0, 0.0, hu, hv)
		var shipping := hv < 1.6
		# Neighbours side by side sit 6 cm apart in height so their roofs never share a plane.
		var top := g + (2.6 if shipping else 2.8) + 0.06 * (i % 2)
		if shipping:
			# A shipping container: corrugated sides (ribs every 0.45 m), a darker top rail.
			_prism(body, g, top, col, col.darkened(0.15), M_STONE, M_STONE)
			_mullions(body, g + 0.12, top - 0.12, 0.45, 0.04, col.darkened(0.2))
		else:
			# A timber kiosk under a flat roof on a small overhang.
			_prism(body, g, top, BULWAR_TIMBER.darkened(0.1), Color(0, 0, 0, 0), M_STONE)
			_prism(_rect(0.0, 0.0, hu + 0.3, hv + 0.3), top, top + 0.2, col, col.darkened(0.1), M_STONE, M_STONE)
		_collide(body)
		# The hatch on the long face the camera sees most: lit inside, a flap propped over it, a
		# counter under it, a stool or two; deck chairs and an umbrella out in front.
		var s := 1.0 if _b.dot(BEHIND_FACE) >= 0.0 else -1.0
		var long_u := hu >= hv
		var hw := (hu if long_u else hv) * 0.6
		var depth := hv if long_u else hu
		var fn := (_b if long_u else _a) * s
		var side := (_a if long_u else _b)
		var c := _o + fn * (depth + 0.08)
		var h0 := c - side * hw
		var h1 := c + side * hw
		var nrm := Vector3(fn.x, 0.0, fn.y)
		_mode = M_LAMP
		_quad(Vector3(h0.x, g + 1.05, h0.y), Vector3(h1.x, g + 1.05, h1.y), Vector3(h1.x, g + 2.0, h1.y), Vector3(h0.x, g + 2.0, h0.y),
				nrm, Color(1.0, 0.82, 0.55))
		_mode = M_STONE
		var f0 := h0 + fn * 0.9
		var f1 := h1 + fn * 0.9
		_two_sided(Vector3(h0.x, g + 2.1, h0.y), Vector3(h1.x, g + 2.1, h1.y), Vector3(f1.x, g + 2.45, f1.y), Vector3(f0.x, g + 2.45, f0.y),
				col.lightened(0.1))
		var cc := _o + fn * (depth + 0.18)
		_prism(PackedVector2Array([cc - side * hw - fn * 0.15, cc + side * hw - fn * 0.15, cc + side * hw + fn * 0.15, cc - side * hw + fn * 0.15]),
				g, g + 1.0, col.darkened(0.3), BULWAR_TIMBER.lightened(0.1), M_STONE, M_STONE)
		# Out on the promenade's side (BULWAR_BAR_FRONT: the river's side or the park's, away
		# from the roads), at every other box: one umbrella and two deck chairs facing the box
		# (side by side boxes would share the spot).
		var sign_now := not signed.has(grp)
		if i % 2 == 0 and not sign_now:
			continue
		var ps: float = BULWAR_BAR_FRONT[grp]
		var fr := f[0] as Vector2 + _b * ps * (hv + 2.8)
		var keep_a := _a
		var keep_b := _b
		_o = fr
		_b = keep_b * ps
		_a = Vector2(-_b.y, _b.x)
		_barge_umbrella(-1.2, 0.0, g, 1.1, BULWAR_CANVAS[i % BULWAR_CANVAS.size()])
		_bulwar_lezak(0.5, 0.2, g, BULWAR_CANVAS[(i + 1) % BULWAR_CANVAS.size()], -1.0)
		_bulwar_lezak(1.3, 0.2, g, BULWAR_CANVAS[(i + 2) % BULWAR_CANVAS.size()], -1.0)
		_o = f[0]
		_a = keep_a
		_b = keep_b
		if sign_now:
			signed[grp] = true
			_bulwar_sign(BULWAR_BAR_WORDS[grp], hu, hv, top + (0.0 if shipping else 0.2), Neon.colour_for(BULWAR_BAR_WORDS[grp], float(grp) / 3.0))


## The deck strips: a low timber platform on the boulevard's edge, leżaki in a row facing the
## water, an umbrella at one end of every other strip.
func _build_bulwar_decks(site: Dictionary) -> void:
	var k := 0
	for q: PackedVector2Array in site["zone"]:
		_walls.clear()
		_caps.clear()
		_o = (q[0] + q[2]) * 0.5
		_a = (q[1] - q[0]).normalized()
		_b = (q[3] - q[0]).normalized()
		if _b.dot(BULWAR_RIVER) < 0.0:
			_b = -_b
			_a = -_a
		var g := _ground_under(q)
		_g = g
		var y := g + BULWAR_DECK_H
		_lbox(0.0, 0.0, BULWAR_DECK_HU, BULWAR_DECK_HV, g, y, BULWAR_TIMBER.darkened(0.25), M_STONE, BULWAR_TIMBER)
		var n := 4 if k % 3 != 1 else 3
		for c in n:
			var u := -BULWAR_DECK_HU + 1.2 + c * 1.5
			_bulwar_lezak(u, 0.05, y, BULWAR_CANVAS[(k + c) % BULWAR_CANVAS.size()])
		if k % 2 == 0:
			_barge_umbrella(BULWAR_DECK_HU - 1.6, 0.0, y, 1.2, BULWAR_CANVAS[(k + 3) % BULWAR_CANVAS.size()])
		k += 1


# --- Bulwary Wiślane, stage 2: the splash pool and the fish (K7) ---------------------------------

## Krajobraz places K7 (docs/design/krajobraz-places.md, 2026-11-02; spec docs/landmarks/specs/bulwary_basen.md).
## The 2017 stage of the boulevards has a children's corner by the plaza between the third and
## fourth bar pavilions: a splash pool with jets and Vistula fish sculptures. (The pavilions
## themselves are `bulwary_pawilony`, the boulevard dressing lane.) Built here: the pool, its
## paving and three fish (sturgeon, pike, perch) leaping from stone plinths. No building
## stands there, so the site is its own paving. No photo in the cloud: the Mac look check
## settles the exact spot and colours. No new draw call (the city's one surface).
const BULWARY_POOL := Vector2(-124.0, -1365.0)
const BULWARY_AXIS := Vector2(0.665, 0.747)  # along the boulevard there
const BULWARY_POOL_HALF := Vector2(4.2, 2.6)
const BULWARY_STONE := Color("#8d8f8c")
const BULWARY_WATER := Color("#2fb3dd")
const BULWARY_JET := Color("#e3f6fa")
const BULWARY_PAVING := Color("#cfc7b2")
const BULWARY_FISH := [Color("#a97a45"), Color("#8fa2ab"), Color("#6f9a8a")]


func _find_bulwary_pool() -> void:
	var pa := BULWARY_AXIS
	var pb := Vector2(-pa.y, pa.x)
	_add_site("bulwary_basen", [PackedVector2Array([BULWARY_POOL - pa * 6.4 - pb * 4.6, BULWARY_POOL + pa * 6.4 - pb * 4.6,
			BULWARY_POOL + pa * 6.4 + pb * 4.6, BULWARY_POOL - pa * 6.4 + pb * 4.6])])


## The splash pool: a paved apron, a low granite rim, shallow water, a row of jets, and three
## Vistula fish leaping on plinths round it (the children's corner of the 2017 stage).
func _build_bulwary_pool(_site: Dictionary) -> void:
	var axis := BULWARY_AXIS
	_o = BULWARY_POOL
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	_walls.clear()
	_caps.clear()
	var ring := _rect(0.0, 0.0, 6.4, 4.6)
	_g = _ground_under(ring)
	var g := _g
	_mode = M_STONE
	_cap(ring, g + 0.04, BULWARY_PAVING)
	var hp := BULWARY_POOL_HALF
	var rim := _rect(0.0, 0.0, hp.x + 0.4, hp.y + 0.4)
	# The rim is four boxes round the water (a solid slab would cover it).
	var rl := BULWARY_STONE.lightened(0.1)
	_lbox(0.0, -hp.y - 0.2, hp.x + 0.4, 0.2, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(0.0, hp.y + 0.2, hp.x + 0.4, 0.2, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(-hp.x - 0.2, 0.0, 0.2, hp.y, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(hp.x + 0.2, 0.0, 0.2, hp.y, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_prism(_rect(0.0, 0.0, hp.x, hp.y), g - 0.2, g + 0.2, BULWARY_WATER, BULWARY_WATER, M_STONE, M_STONE)
	for k in 7:
		var u := lerpf(-hp.x + 0.9, hp.x - 0.9, float(k) / 6.0)
		for v: float in [-0.9, 0.9]:
			var j := _w(u, v)
			var jh := 0.7 + 0.5 * float((k + (1 if v > 0.0 else 0)) % 3) / 2.0
			_beam(Vector3(j.x, g + 0.2, j.y), Vector3(j.x, g + 0.2 + jh, j.y), 0.07, BULWARY_JET)
	_collide(rim)
	# The fish: a leaping sturgeon at the east end, a pike and a perch at the other corners.
	_bulwary_fish(-(hp.x + 1.9), 0.0, 3.4, 0.0, BULWARY_FISH[0], g)
	_bulwary_fish(hp.x + 1.7, 0.9, 2.2, PI, BULWARY_FISH[1], g)
	_bulwary_fish(0.4, hp.y + 1.6, 1.7, -PI * 0.5, BULWARY_FISH[2], g)


## One fish leaping from a stone plinth at a local spot: a beam chain along an arc, thick at
## the shoulder, a head, a forked tail and a dorsal fin. `len` its length, `yaw` where it heads
## (0 is local +u), the arc rising over its first half and falling.
func _bulwary_fish(u: float, v: float, flen: float, yaw: float, col: Color, g: float) -> void:
	_lbox(u, v, 0.45, 0.45, g - 0.2, g + 0.55, BULWARY_STONE, M_STONE, BULWARY_STONE.lightened(0.1))
	var dir := _a * cos(yaw) + _b * sin(yaw)
	var pt := func(t: float) -> Vector3:
		var w := _w(u, v) + dir * (t - 0.5) * flen
		var rise := sin(t * PI) * flen * 0.28 + (1.0 - t) * flen * 0.05
		return Vector3(w.x, g + 1.05 + rise, w.y)
	# A stem from the plinth to the belly, so the leap rests on its stand.
	var belly: Vector3 = pt.call(0.45)
	_beam(Vector3(belly.x, g + 0.55, belly.z), belly, 0.1 * flen, BULWARY_STONE)
	var width := [0.12, 0.34, 0.42, 0.34, 0.2, 0.1]
	for k in 5:
		_beam(pt.call(float(k) / 5.0), pt.call(float(k + 1) / 5.0), width[k] * flen * 0.8, col if k % 2 == 0 else col.darkened(0.12))
	# The head, a blunt snout past the last joint, and the tail's two flukes.
	var head: Vector3 = pt.call(1.0)
	var fore: Vector3 = pt.call(0.92)
	_beam(fore, head + (head - fore) * 0.9, 0.1 * flen, col.lightened(0.1))
	var tail: Vector3 = pt.call(0.0)
	var side := Vector3(-dir.y, 0.0, dir.x)
	var back: Vector3 = (tail - (pt.call(0.1) as Vector3)).normalized()
	for sd: float in [-1.0, 1.0]:
		_beam(tail, tail + back * flen * 0.16 + side * sd * flen * 0.1 + Vector3.UP * flen * 0.06 * sd, 0.035 * flen, col.darkened(0.08))
	# The dorsal fin over the shoulder, a small raised sail.
	var sh: Vector3 = pt.call(0.4)
	_beam(sh + Vector3.UP * flen * 0.06, sh + Vector3.UP * flen * 0.2 + (tail - head).normalized() * flen * 0.05, 0.025 * flen, col.darkened(0.15))


# --- Schodki nad Wisłą: the concrete seating steps along the left bank (2026-11-19) ---------------

## Spec docs/landmarks/specs/schodki_wisla.md, plan /schodki/PLAN.md. The ground is map_builder.gd's SUNKEN
## entries `schodki_wisla` (east of the shore's turn at u -36) and `schodki_wisla_w` (west of it): their floor
## is the plane from the top edge (`a`) to the quay (`b`), `rows` treads over it. This site draws what stands
## on it, all in the city's one stone material (no draw call of its own): the seat steps, the walking stairs
## cut into them, the timber seat boards, the coping and lamps on the top edge, the granite quay.
## The corners of the band's box (a tiny square each, as `_find_sunken`: nothing mapped is replaced).
const SCHODKI_BOX := [Vector2(371.0, -936.0), Vector2(526.0, -781.0)]
## The OSM walking flights inside the band (centrum.json `steps`, the two ends of each, measured 2026-11-19),
## frozen here so the builder and the crowd's seats plan (static, no map) cut the same gaps.
const SCHODKI_FLIGHTS := [
	[Vector2(475.1, -842.5), Vector2(468.6, -830.2)], [Vector2(382.5, -929.6), Vector2(374.6, -923.1)],
	[Vector2(443.5, -874.5), Vector2(434.2, -865.4)], [Vector2(503.4, -814.0), Vector2(499.4, -808.4)],
	[Vector2(492.8, -824.5), Vector2(488.3, -819.9)], [Vector2(484.1, -833.4), Vector2(473.6, -825.2)],
	[Vector2(463.0, -854.6), Vector2(456.5, -842.7)], [Vector2(452.7, -865.0), Vector2(441.4, -858.1)],
	[Vector2(512.6, -803.6), Vector2(499.4, -798.0)], [Vector2(488.3, -819.9), Vector2(483.3, -815.1)],
	[Vector2(499.4, -808.4), Vector2(495.3, -802.4)], [Vector2(521.2, -794.3), Vector2(510.4, -786.3)],
]
const SCHODKI_CUT_W := 2.4     # a walking stair's width
const SCHODKI_CUT_RISE := 0.15
const SCHODKI_LAMP_GAP := 25.0
const SCHODKI_SEAT := Color("#b9b6ae")
const SCHODKI_RISER := Color("#a29f98")
const SCHODKI_NOSE := Color("#cdcac2")
const SCHODKI_BOARD := Color("#a37a52")
const SCHODKI_QUAY := Color("#a9a59c")
const SCHODKI_CUT := Color("#a7a49d")
const SCHODKI_CUT_RISER := Color("#8f8c86")
const SCHODKI_COPING := Color("#c4c1b9")
const SCHODKI_POST := Color("#4a4e53")


func _find_schodki_wisla() -> void:
	if map._sunk.is_empty():
		return
	var zone: Array = []
	for a: Vector2 in SCHODKI_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("schodki_wisla", zone)


## The walking stairs' outlines: each OSM flight a 2.4 m wide strip along its line, 3 m past both ends,
## flights that overlap (a concrete foot and a wooden top) merged into one.
static func schodki_cuts() -> Array[PackedVector2Array]:
	var merged: Array[PackedVector2Array] = []
	for f: Array in SCHODKI_FLIGHTS:
		var p0: Vector2 = f[0]
		var p1: Vector2 = f[1]
		var d := (p1 - p0).normalized()
		var half := Vector2(-d.y, d.x) * SCHODKI_CUT_W * 0.5
		var a := p0 - d * 3.0
		var b := p1 + d * 3.0
		var cur := PackedVector2Array([a - half, b - half, b + half, a + half])
		var rest: Array[PackedVector2Array] = []
		for m: PackedVector2Array in merged:
			var u := Geometry2D.merge_polygons(cur, m)
			if u.size() == 1 and not Geometry2D.is_polygon_clockwise(u[0]):
				cur = u[0]
			else:
				rest.append(m)
		rest.append(cur)
		merged = rest
	return merged


static func _schodki_area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in poly.size():
		s += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(s) * 0.5


## `poly` less every cut, as polygons (slivers dropped).
static func _schodki_minus(poly: PackedVector2Array, cuts: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = [poly]
	for c: PackedVector2Array in cuts:
		var next: Array[PackedVector2Array] = []
		for pc: PackedVector2Array in pieces:
			for q: PackedVector2Array in Geometry2D.clip_polygons(pc, c):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _schodki_area(q) > 0.3:
					next.append(q)
		pieces = next
	return pieces


## `a` ∩ `b` as polygons (holes and slivers dropped).
static func _schodki_meet(a: PackedVector2Array, b: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for q: PackedVector2Array in Geometry2D.intersect_polygons(a, b):
		if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _schodki_area(q) > 0.05:
			out.append(q)
	return out


## The band's frame for one SUNKEN entry: a, d (the way down, a to b), side, the ring's lateral reach.
static func _schodki_frame(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Dictionary:
	var d := (b - a).normalized()
	var side := Vector2(-d.y, d.x)
	var lo := INF
	var hi := -INF
	for q in ring:
		lo = minf(lo, (q - a).dot(side))
		hi = maxf(hi, (q - a).dot(side))
	return {"a": a, "d": d, "side": side, "lo": lo - 2.0, "hi": hi + 2.0, "reach": a.distance_to(b)}


## The strip of the band between `s0` and `s1` metres down from `a` (all its width).
static func _schodki_strip(f: Dictionary, s0: float, s1: float) -> PackedVector2Array:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	return PackedVector2Array([a + d * s0 + side * float(f["lo"]), a + d * s1 + side * float(f["lo"]),
			a + d * s1 + side * float(f["hi"]), a + d * s0 + side * float(f["hi"])])


func _build_schodki_wisla(_site: Dictionary) -> void:
	_no_roof = true
	_mode = M_STONE
	var cuts := schodki_cuts()
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "")) == "schodki_wisla":
			_schodki_band(sk, cuts)
	_no_roof = false


## One entry's band: the quay, the coping and lamps along the top, then each tread row between the
## walking stairs, each stair as small steps.
func _schodki_band(sk: Dictionary, cuts: Array[PackedVector2Array]) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var f := _schodki_frame(ring, sk["a"], sk["b"])
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var length: float = f["reach"]
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	var n := int(sk["rows"])
	var tread := length / n
	# The quay: the ring past the foot line, flat at the floor's end.
	for q in _schodki_meet(_schodki_strip(f, length, length + 40.0), ring):
		var c := _centre(q)
		var g := minf(_ground_under(q), map.terrain_height(c.x, c.y))
		_schodki_slab(q, minf(hb - 0.3, g - 0.05), hb, SCHODKI_QUAY.darkened(0.12), SCHODKI_QUAY)
	_schodki_top(ring, f, ha)
	var count := 0
	for k in n:
		var s0 := -1.5 if k == 0 else tread * k
		var s1 := tread * (k + 1)
		var top := lerpf(ha, hb, float(k) / n)
		for poly in _schodki_meet(_schodki_strip(f, s0, s1), ring):
			for piece in _schodki_minus(poly, cuts):
				_schodki_row(piece, f, top, s1)
				if k in [2, 3, 5, 6] and count % 3 == 0:
					_schodki_boards(piece, f, top, s1, count)
				count += 1
	# The walking stairs: small steps over the same depth, a shade darker.
	var m := maxi(4, roundi((ha - hb) / SCHODKI_CUT_RISE))
	for c: PackedVector2Array in cuts:
		for cp in _schodki_meet(c, ring):
			for j in m:
				var s0 := -1.5 if j == 0 else length * j / m
				var s1 := length * (j + 1) / m
				var y0 := lerpf(ha, hb, float(j) / m)
				var y1 := lerpf(ha, hb, float(j + 1) / m)
				for tp in _schodki_meet(_schodki_strip(f, s0, s1), cp):
					_cap_piece(tp, y0, SCHODKI_CUT)
				var line := PackedVector2Array([a + d * s1 + side * float(f["lo"]), a + d * s1 + side * float(f["hi"])])
				for h: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(line, cp):
					if h.size() >= 2:
						var p := h[0]
						var q := h[h.size() - 1]
						_quad(Vector3(p.x, y1, p.y), Vector3(q.x, y1, q.y), Vector3(q.x, y0, q.y), Vector3(p.x, y0, p.y),
								Vector3(d.x, 0.0, d.y), SCHODKI_CUT_RISER)


## A tread block: walls (the riser face a shade darker) from the ground up to `top`, the tread's top
## with a lighter nosing along its front (s = `s_front` down from `a`).
func _schodki_row(piece: PackedVector2Array, f: Dictionary, top: float, s_front: float) -> void:
	var c := _centre(piece)
	var g := minf(_ground_under(piece), map.terrain_height(c.x, c.y))
	_schodki_slab(piece, minf(top - 0.5, g - 0.05), top, SCHODKI_RISER, Color(0, 0, 0, 0))
	for q in _schodki_meet(piece, _schodki_strip(f, s_front - 0.14, s_front + 2.0)):
		_cap_piece(q, top, SCHODKI_NOSE)
	for q in _schodki_meet(piece, _schodki_strip(f, s_front - 40.0, s_front - 0.14)):
		_cap_piece(q, top, SCHODKI_SEAT)


## A timber seat board, 0.45 m deep and 0.06 m thick, along 6-8 m of the tread's front.
func _schodki_boards(piece: PackedVector2Array, f: Dictionary, top: float, s_front: float, count: int) -> void:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var lo := INF
	var hi := -INF
	for q in piece:
		lo = minf(lo, (q - a).dot(side))
		hi = maxf(hi, (q - a).dot(side))
	if hi - lo < 3.0:
		return
	var span := minf(6.0 + float(count % 3), hi - lo - 1.0)
	var mid := lerpf(lo + span * 0.5 + 0.5, hi - span * 0.5 - 0.5, fposmod(count * 0.37, 1.0))
	var s0 := s_front - 0.57
	var s1 := s_front - 0.12
	var w := PackedVector2Array([a + d * s0 + side * (mid - span * 0.5), a + d * s1 + side * (mid - span * 0.5),
			a + d * s1 + side * (mid + span * 0.5), a + d * s0 + side * (mid + span * 0.5)])
	for q in _schodki_meet(w, piece):
		_schodki_slab(q, top, top + 0.06, SCHODKI_BOARD.darkened(0.12), SCHODKI_BOARD)


## Walls round `poly` from y0 to y1, then a flat top (when `top_col` has alpha).
func _schodki_slab(poly: PackedVector2Array, y0: float, y1: float, wall: Color, top_col: Color) -> void:
	if y1 <= y0:
		return
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		if p.distance_to(q) < 0.02:
			continue
		var o := _out(poly, p, q)
		_quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y),
				Vector3(o.x, 0.0, o.y).normalized(), wall)
	if top_col.a > 0.0:
		_cap_piece(poly, y1, top_col)


## The top edge: a 0.5 m coping along it and a low lamp post every ~25 m just behind it.
func _schodki_top(ring: PackedVector2Array, f: Dictionary, ha: float) -> void:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	# The two corners nearest the promenade (least way down), west to east along the band.
	var order: Array = []
	for q in ring:
		order.append(q)
	order.sort_custom(func(p: Vector2, q: Vector2) -> bool: return (p - a).dot(d) < (q - a).dot(d))
	var t0: Vector2 = order[0]
	var t1: Vector2 = order[1]
	if (t0 - a).dot(side) > (t1 - a).dot(side):
		var sw := t0
		t0 = t1
		t1 = sw
	var coping := PackedVector2Array([t0, t1, t1 - d * 0.5, t0 - d * 0.5])
	var g := minf(_ground_under(coping), ha - 0.4)
	_schodki_slab(coping, g - 0.05, ha + 0.12, SCHODKI_COPING.darkened(0.1), SCHODKI_COPING)
	var span := t0.distance_to(t1)
	var lamps := maxi(1, roundi(span / SCHODKI_LAMP_GAP))
	for i in lamps:
		var p := t0.lerp(t1, (i + 0.5) / lamps) - d * 1.0
		var y: float = map.terrain_height(p.x, p.y)
		var head := p + d * 0.7
		_mode = M_STONE
		_beam(Vector3(p.x, y - 0.1, p.y), Vector3(p.x, y + 3.5, p.y), 0.12, SCHODKI_POST)
		_beam(Vector3(p.x, y + 3.45, p.y), Vector3(head.x, y + 3.45, head.y), 0.07, SCHODKI_POST)
		_prism(_circle(head, 0.2, 4), y + 3.2, y + 3.45, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)


## The seats plan for crowds.gd, one SUNKEN entry (`schodki_wisla`, `schodki_wisla_w`): {"seats": [[point, yaw,
## tread k, group]], "standing": [[point, yaw]] on the quay, "centre", "stair": key, "n": rows, "guitar": a seat
## on a middle row}. Groups of 2-7 about 0.6 m apart with 1-3 m between them on every tread row, none within
## 1 m of a walking stair, facing the water; tread k's top is lerp(ha, hb, k / n) (`_schodki_band`).
static func schodki_plan(e: Dictionary) -> Dictionary:
	if e.is_empty():
		return {"seats": [], "standing": [], "centre": Vector2.ZERO, "stair": "", "n": 1, "guitar": Vector2.ZERO}
	var ring := PackedVector2Array(e["ring"])
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var f := _schodki_frame(ring, a, b)
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var length: float = f["reach"]
	var n := int(e["rows"])
	var tread := length / n
	var yaw := atan2(-d.x, -d.y)
	var grown: Array[PackedVector2Array] = []
	for c: PackedVector2Array in schodki_cuts():
		var g := Geometry2D.offset_polygon(c, 1.0, Geometry2D.JOIN_MITER)
		grown.append(g[0] if not g.is_empty() else c)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1968 + int(absf(a.x))
	var seats: Array = []
	var gid := 0
	for k in n:
		var line := PackedVector2Array([a + d * ((k + 0.62) * tread) + side * float(f["lo"]),
				a + d * ((k + 0.62) * tread) + side * float(f["hi"])])
		for run: Array in _schodki_runs(line, ring, grown):
			var origin: Vector2 = run[0]
			var way: Vector2 = (run[1] as Vector2) - origin
			var reach := way.length()
			way /= maxf(reach, 0.001)
			var x := rng.randf_range(0.3, 1.5)
			while x < reach - 0.6:
				var size := mini([2, 2, 3, 3, 4, 4, 5, 6, 7][rng.randi() % 9], int((reach - x) / 0.6))
				if size < 2:
					break
				if rng.randf() < 0.7:
					for i in size:
						var p := origin + way * (x + i * 0.6) + d * rng.randf_range(-0.08, 0.08)
						seats.append([p, yaw + rng.randf_range(-0.4, 0.4), k, gid])
					gid += 1
				x += size * 0.6 + rng.randf_range(1.0, 3.0)
	# The quay: small standing groups 1.1 m past the foot line.
	var standing: Array = []
	var qline := PackedVector2Array([a + d * (length + 1.1) + side * float(f["lo"]), a + d * (length + 1.1) + side * float(f["hi"])])
	for run: Array in _schodki_runs(qline, ring, grown):
		var origin: Vector2 = run[0]
		var way: Vector2 = (run[1] as Vector2) - origin
		var reach := way.length()
		way /= maxf(reach, 0.001)
		var x := rng.randf_range(0.5, 3.0)
		while x < reach - 0.7:
			var size := mini(rng.randi_range(2, 5), int((reach - x) / 0.7))
			if size < 2:
				break
			for i in size:
				standing.append([origin + way * (x + i * 0.7), yaw + rng.randf_range(-0.4, 0.4)])
			x += size * 0.7 + rng.randf_range(3.0, 8.0)
	# The guitarist: on the fifth row, a few metres along from the axis, clear of a stair.
	var guitar := a + d * (4.62 * tread)
	for x: float in [2.0, 3.0, 4.0, 5.0, 6.0, -3.0, -4.0, -5.0, 8.0, 10.0]:
		var cand := a + d * (4.62 * tread) + side * x
		var clear := Geometry2D.is_point_in_polygon(cand, ring)
		for c: PackedVector2Array in grown:
			if Geometry2D.is_point_in_polygon(cand, c):
				clear = false
		if clear:
			guitar = cand
			break
	return {"seats": seats, "standing": standing, "centre": (a + b) * 0.5, "stair": str(e["key"]), "n": n, "guitar": guitar}


## The parts of `line` inside `ring` and outside every cut, as [from, to] pairs of at least 1 m.
static func _schodki_runs(line: PackedVector2Array, ring: PackedVector2Array, cuts: Array[PackedVector2Array]) -> Array:
	var runs: Array = []
	var inside: Array = Geometry2D.intersect_polyline_with_polygon(line, ring)
	for seg: PackedVector2Array in inside:
		var pieces: Array = [seg]
		for c: PackedVector2Array in cuts:
			var next: Array = []
			for pc: PackedVector2Array in pieces:
				next.append_array(Geometry2D.clip_polyline_with_polygon(pc, c))
			pieces = next
		for pc: PackedVector2Array in pieces:
			if pc.size() >= 2 and pc[0].distance_to(pc[pc.size() - 1]) >= 1.0:
				runs.append([pc[0], pc[pc.size() - 1]])
	return runs
# --- The boulevards, phase C (2026-11-19, docs/landmarks/specs/pawilon_tanca.md, zachodni_brzezek.md,
# --- barki_bary.md): the dance pavilion with Palomka, the bar barges, the kiosk row -----------------

const BBC_BASE := Color("#b9b5ab")
const BBC_TIMBER_DARK := Color("#5a4535")
const BBC_SAND := Color("#d9c493")
const BBC_LEAF := Color("#4f8a46")
const BBC_BARREL := Color("#7a583a")
const BBC_SAIL := Color("#f8f6ee")
const BBC_CHAIR := Color("#f1efe8")

## Pawilon Tańca i Innych Sztuk Performatywnych (Wybrzeże Kościuszkowskie 22): OSM's `Pawilon
## Tańca` outline, a 57 x 20 m box. Its height is F's aerial photo (~8 m), not the bake's 14 m.
const TN_H := 10.5  # F 2026-11-20, the photos: a tall white box, people about a sixth of it (was 8 m)
const TN_BODY := Color("#f2f1ec")
const TN_UNITS := [[-8.0, -2.0, 3.0, 1.6, 1.3], [4.0, 2.5, 2.2, 1.5, 1.8], [15.0, -3.0, 1.4, 1.1, 2.4],
		[-20.0, 3.0, 1.6, 1.0, 1.1], [22.0, 2.0, 1.2, 1.2, 1.6]]
## The extra kiosks of the row before the pavilion, from the last mapped one (group 2 of
## BULWAR_BAR_BOXES) on, along the boulevard: their words, and their dark paint.
const TN_KIOSK_FROM := Vector2(236.0, -1033.0)
const TN_KIOSK_DIR := Vector2(0.783, 0.622)
const TN_KIOSK_STEP := 9.0
const TN_KIOSK_HU := 4.0
const TN_KIOSK_HV := 1.3
const TN_KIOSK_WORDS := ["GOFRY", "LODY", "PIWO", "ZAPIEKANKI", "KAWA"]
## Black boxes and timber-clad ones with closed shutters, alternating (F's photo of the row).
const TN_KIOSK_COLS := [Color("#1d1f22"), Color("#8b6140"), Color("#25282c"), Color("#7f5736"), Color("#1b1d20")]

## The six barge bars. Each: where it lies (snapped to the river's bank), length, width, hull,
## antifouling band, deck, the hall (its span as fractions of the length, height, wall, roof,
## glass), umbrellas, tables, seats, the neon word and tube, the round logo, and flags: sand (a
## floating beach), canopy, stages, pallets (pallet sofas), lez (leżaki), lamps (industrial lamps),
## plants (potted palms).
const BBC_BARGES := {
	# F's aerial photo of the Pawilon: a long dark hall under a flat roof, a sand-coloured deck
	# full of white umbrellas and tables (Nowa Fala and Marina's neighbour, here the parody).
	"barka_nowa_falka": {"at": Vector2(231.0, -1089.0), "len": 70.0, "wid": 12.0, "hull": Color("#2d3136"), "band": Color("#6b2a24"),
			"deck": BBC_SAND, "hall": Vector2(0.05, 0.60), "hall_h": 3.4, "wall": Color("#2b2f34"), "roof": Color("#23262a"),
			"glass": Color("#5a7480"), "brella": Color("#f4f2ea"), "top": Color("#4b3a2e"), "seat": Color("#3a3029"),
			"word": "NOWA FALKA", "tube": Color(1.0, 0.8, 0.45), "logo": Color(1.0, 0.82, 0.5), "plants": 6, "sand": true},
	# Barka Wynurzenie: a canopied floating bar by a gangplank, pallet sofas, lanterns.
	"barka_zanurzenie": {"at": Vector2(470.0, -800.0), "len": 22.0, "wid": 7.4, "hull": Color("#3b3027"), "band": Color("#2a2f2a"),
			"deck": Color("#8a6a4c"), "hall": Vector2(0.0, 0.26), "hall_h": 2.8, "wall": Color("#4a3a2e"), "roof": Color("#3a2f27"),
			"glass": Color("#c79a5c"), "brella": Color("#d9d2bd"), "top": Color("#5a4535"), "seat": Color("#8a6a4c"),
			"word": "ZANURZENIE", "tube": Color(0.45, 1.0, 0.75), "logo": Color(0.45, 1.0, 0.75), "canopy": true, "pallets": true, "plants": 2},
	# WIR: a minimal timber platform, pallet furniture, leżaki and industrial lamps.
	"barka_wirek": {"at": Vector2(455.0, -880.0), "len": 26.0, "wid": 8.6, "hull": Color("#4a4f55"), "band": Color("#2f3338"),
			"deck": Color("#a37a52"), "hall": Vector2(0.0, 0.20), "hall_h": 2.7, "wall": Color("#3b3f44"), "roof": Color("#2a2d31"),
			"glass": Color("#d6a35c"), "brella": Color("#c8452f"), "top": Color("#7a5b3e"), "seat": Color("#c8a574"),
			"word": "WIREK", "tube": Color(1.0, 0.6, 0.25), "logo": Color(1.0, 0.6, 0.25), "pallets": true, "lez": true, "lamps": true, "plants": 0},
	# Kalima: a floating beach by Dworzec Wodny, sand underfoot, loungers, a raw whitewashed bar.
	"barka_kalmar": {"at": Vector2(592.0, -712.0), "len": 38.0, "wid": 12.0, "hull": Color("#868b90"), "band": Color("#4a4f55"),
			"deck": Color("#dcc79a"), "hall": Vector2(0.40, 0.58), "hall_h": 2.9, "wall": Color("#e8e1cf"), "roof": Color("#a37a52"),
			"glass": Color("#a8c4cc"), "brella": Color("#2f6fb0"), "top": Color("#a37a52"), "seat": Color("#ece6d4"),
			"word": "KALMAR", "tube": Color(1.0, 0.55, 0.35), "logo": Color(1.0, 0.55, 0.35), "sand": true, "lez": true, "plants": 5},
	# BarKa: the white flat-topped barge with two stages and a lounge, beside Kaskada.
	"barka_barkas": {"at": Vector2(705.0, -562.0), "len": 42.0, "wid": 10.0, "hull": Color("#f1f2ef"), "band": Color("#1d3557"),
			"deck": Color("#cdbb99"), "hall": Vector2(0.30, 0.76), "hall_h": 3.0, "wall": Color("#f4f4f1"), "roof": Color("#f4f4f1"),
			"glass": Color("#7d98a4"), "brella": Color("#f2f0ea"), "top": Color("#5a4535"), "seat": Color("#1d3557"),
			"word": "BARKAS", "tube": Color(0.3, 0.85, 1.0), "logo": Color(0.3, 0.85, 1.0), "stages": true, "plants": 4},
}

var _bbc_ring := PackedVector2Array()


## A two-sided triangle (sails, fronds): the normal from the winding, the back a shade darker.
func _bbc_tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	_tri(a, b, c, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(a, b, c, -n, col.darkened(0.1), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## An upright quad on a plan segment p0-p1 from y0 to y1, facing the plan direction n.
func _bbc_face(p0: Vector2, p1: Vector2, y0: float, y1: float, n: Vector2, col: Color) -> void:
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
			Vector3(n.x, 0.0, n.y), col)


## Pixel letters (the font's own pixels, runs of a row as one face) on a wall face standing at local
## v, reading from outside (`side` +1: the face looks along +v). Centred on u_c, `px` wide and
## `py` tall a pixel, the top row at y_top. In the current mode (M_LAMP: lit at night).
func _bbc_letters(word: String, u_c: float, v: float, y_top: float, px: float, py: float, side: float, col: Color) -> void:
	var rows := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	var half := PixelFont.width(word) * px * 0.5
	var n := Vector2(_b.x, _b.y) * side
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
			var ua := u_c + side * (-half + s0 * px)
			var ub := u_c + side * (-half + (prev + 1) * px)
			_bbc_face(_w(ua, v), _w(ub, v), y - py, y, n, col)
			s0 = x
			prev = x


## Solid pixel letters (Phase D): every run of a row a box `depth` deep, lit (M_LAMP) on the side faces, readable from the side `side` (+1: looking along -v from the +v side), centred on u_c at local v,
## the top row at y_top, each pixel `px` square. `on_end`: along local v at u = `v` (an end face, reading towards +v).
func _bbc_letters3d(word: String, u_c: float, v: float, y_top: float, px: float, depth: float, side: float, col: Color, on_end := false) -> void:
	var rows := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	var half := PixelFont.width(word) * px * 0.5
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
			var y := y_top - float(row - PixelFont.BODY + 1) * px
			var ua := u_c + side * (-half + s0 * px)
			var ub := u_c + side * (-half + (prev + 1) * px)
			if on_end:
				# On an end face (u fixed at `v`): the run along local v, reading towards +v from outside the -u end.
				_lbox(v, (ua + ub) * 0.5, depth * 0.5, absf(ub - ua) * 0.5, y - px, y, col, M_LAMP, col)
			else:
				_lbox((ua + ub) * 0.5, v, absf(ub - ua) * 0.5, depth * 0.5, y - px, y, col, M_LAMP, col)
			s0 = x
			prev = x


## A wall for the pavilion's line murals: [is_end, the fixed local coordinate, side]. A long face
## stands at local v (c runs along u), an end face at local u (c runs along v); `side` is where it faces.
func _bbc_wp(wall: Array, c: float, off: float) -> Vector2:
	var s: float = wall[2]
	if wall[0]:
		return _w(float(wall[1]) + s * off, c)
	return _w(c, float(wall[1]) + s * off)


func _bbc_wn(wall: Array) -> Vector3:
	var n: Vector2 = (_a if wall[0] else _b) * float(wall[2])
	return Vector3(n.x, 0.0, n.y)


var _bbc_lvl := 0
## The murals' heights are drawn for an 8 m wall; `_bbc_murals` stretches them up the taller box.
var _bbc_ys := 1.0


## A polyline of paint on a wall, `w` thick, `pts` as (c, height over g). Each polyline stands at
## one of twelve depths (3 to 26 cm proud, the probe's coplanar window is 2 cm), so crossing lines of the net murals never share a plane.
func _bbc_poly(wall: Array, g: float, pts: Array, w: float, col: Color) -> void:
	_mode = M_STONE
	_bbc_lvl += 1
	var off := 0.03 + 0.021 * float(_bbc_lvl % 12)
	var n := _bbc_wn(wall)
	# One ribbon: the points joined with mitres (so the pieces share their edges and never overlap).
	var p: Array[Vector2] = []
	for q: Vector2 in pts:
		var qs := Vector2(q.x, q.y * _bbc_ys)
		if p.is_empty() or qs.distance_to(p[p.size() - 1]) >= 0.02:
			p.append(qs)
	if p.size() < 2:
		return
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	var last := p.size() - 1
	var closed := p.size() > 3 and p[0].distance_to(p[last]) < 0.02
	for i in p.size():
		var d0 := (p[i] - p[i - 1]).normalized() if i > 0 else ((p[last] - p[last - 1]).normalized() if closed else (p[1] - p[0]).normalized())
		var d1 := (p[i + 1] - p[i]).normalized() if i < last else ((p[1] - p[0]).normalized() if closed else d0)
		var n0 := Vector2(-d0.y, d0.x)
		var n1 := Vector2(-d1.y, d1.x)
		var m := (n0 + n1)
		m = m.normalized() * (w * 0.5) / maxf(m.normalized().dot(n1), 0.45) if m.length() > 0.01 else n1 * (w * 0.5)
		left.append(p[i] + m)
		right.append(p[i] - m)
	for i in range(p.size() - 1):
		var wa := _bbc_wp(wall, left[i].x, off)
		var wb := _bbc_wp(wall, left[i + 1].x, off)
		var wc := _bbc_wp(wall, right[i + 1].x, off)
		var wd := _bbc_wp(wall, right[i].x, off)
		_quad(Vector3(wa.x, g + left[i].y, wa.y), Vector3(wb.x, g + left[i + 1].y, wb.y), Vector3(wc.x, g + right[i + 1].y, wc.y),
				Vector3(wd.x, g + right[i].y, wd.y), n, col)


## An ellipse arc (centre cc, cy; radii rc, ry; from a0 to a1; turned by rot) as points.
func _bbc_ell(cc: float, cy: float, rc: float, ry: float, a0: float, a1: float, segs: int, rot := 0.0) -> Array:
	var out: Array = []
	for i in range(segs + 1):
		var t := lerpf(a0, a1, float(i) / float(segs))
		var x := rc * cos(t)
		var y := ry * sin(t)
		out.append(Vector2(cc + x * cos(rot) - y * sin(rot), cy + x * sin(rot) + y * cos(rot)))
	return out


## A spring: a sine along a line from (c0, y0) to (c1, y1), `turns` crests, ending in a round head.
func _bbc_coil(wall: Array, g: float, c0: float, y0: float, c1: float, y1: float, amp: float, turns: float, w: float, col: Color) -> void:
	var pts: Array = []
	var n := int(turns * 4.0)
	var d := Vector2(c1 - c0, y1 - y0)
	var nrm := Vector2(-d.y, d.x).normalized()
	for i in range(n + 1):
		var t := float(i) / float(n)
		var p := Vector2(c0, y0) + d * t + nrm * amp * sin(TAU * turns * t)
		pts.append(p)
	_bbc_poly(wall, g, pts, w, col)
	_bbc_poly(wall, g, _bbc_ell(c1, y1, 0.22 + amp * 0.5, 0.22 + amp * 0.5, 0.0, TAU, 7), w * 1.3, col)


## A net cone: two sides meeting at the apex, rungs across and two diagonals.
func _bbc_cone(wall: Array, g: float, cc: float, y_apex: float, y_top: float, half: float, w: float, col: Color, col2: Color) -> void:
	_bbc_poly(wall, g, [Vector2(cc - half, y_top), Vector2(cc, y_apex)], w * 1.3, col)
	_bbc_poly(wall, g, [Vector2(cc, y_apex), Vector2(cc + half, y_top)], w * 1.3, col)
	for k in range(1, 4):
		var f := float(k) / 4.0
		var yy := lerpf(y_apex, y_top, f)
		_bbc_poly(wall, g, [Vector2(cc - half * f, yy), Vector2(cc + half * f, yy)], w, col2)
	_bbc_poly(wall, g, [Vector2(cc - half, y_top), Vector2(cc + half * 0.25, y_apex + (y_top - y_apex) * 0.25)], w, col2)
	_bbc_poly(wall, g, [Vector2(cc + half, y_top), Vector2(cc - half * 0.25, y_apex + (y_top - y_apex) * 0.25)], w, col2)


## The black flower: seven petals round a ring, `r` the petal ring's radius, lines `w` thick.
func _bbc_flower(wall: Array, g: float, cc: float, cy: float, r: float, col: Color, w := 0.24) -> void:
	for k in 7:
		var ang := TAU * float(k) / 7.0
		var pc := cc + cos(ang) * r * 0.9
		var py := cy + sin(ang) * r * 0.9
		_bbc_poly(wall, g, _bbc_ell(pc, py, r * 0.8, r * 0.4, 0.0, TAU, 7, ang), w, col)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, r * 0.35, r * 0.35, 0.0, TAU, 6), w, col)


## The starfish of the long river face, `k` times the first size: spiky red arms, a teal and red core;
## arms' tips kept between y 1.4 and 7.4.
func _bbc_starfish(wall: Array, g: float, cc: float, cy: float, k := 1.0) -> void:
	var red := Color("#cf3340")
	var teal := Color("#2a9aa3")
	for i in 9:
		var ang := TAU * float(i) / 9.0 + 0.3
		var len := (2.2 + 1.5 * float(i % 3) / 2.0) * k
		var tip := Vector2(cc + cos(ang) * len * 1.5, clampf(cy + sin(ang) * len * 0.9, 1.4 + 0.12 * float(i), 7.4 - 0.12 * float(i)))
		var b1 := Vector2(cc + cos(ang - 1.7) * 0.4 * k, cy + sin(ang - 1.7) * 0.4 * k)
		var b2 := Vector2(cc + cos(ang + 1.7) * 0.4 * k, cy + sin(ang + 1.7) * 0.4 * k)
		# One ribbon per arm, base - tip - base (the arms' levels 1..9, the core's 10 and 11: none shared).
		_bbc_poly(wall, g, [b1, tip, b2], 0.22, red if i % 3 != 2 else teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, 1.1 * k, 0.8 * k, 0.0, TAU, 12), 0.3, red)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, 0.65 * k, 0.5 * k, 0.0, TAU, 10), 0.3, teal)


## The teal wire globe: an outline, two meridians and two parallels.
func _bbc_globe(wall: Array, g: float, cc: float, cy: float, rc: float, ry: float) -> void:
	var teal := Color("#2a9aa3")
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc, ry, 0.0, TAU, 24), 0.35, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc * 0.4, ry, 0.0, TAU, 16), 0.22, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc * 0.75, ry, 0.0, TAU, 16), 0.22, Color("#d63a45"))
	_bbc_poly(wall, g, _bbc_ell(cc, cy + ry * 0.45, rc * 0.9, ry * 0.15, 0.0, TAU, 14), 0.22, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy - ry * 0.45, rc * 0.9, ry * 0.15, 0.0, TAU, 14), 0.22, teal)


## The three painted faces of the pavilion, bold calligraphic lines (F's photos; Phase D scaled them up to
## cover 60-70 % of each wall, lines 0.22-0.35 m): the river long face has the starfish, the wire globe, a
## red cone and the black flower; the street long face blue springs, a red circle, a net cone and a flower;
## the end face (Palomka's) springs, a red circle and a blue and red net cone. Windows are painted round.
func _bbc_murals(g: float, hu: float, hv: float) -> void:
	_bbc_ys = TN_H / 8.0
	_bbc_murals_drawn(g, hu, hv)
	_bbc_ys = 1.0


func _bbc_murals_drawn(g: float, hu: float, hv: float) -> void:
	var blue := Color("#2c4f9c")
	var red := Color("#cf3340")
	var black := Color("#1e1f22")
	var river: Array = [false, hv, 1.0]
	_bbc_starfish(river, g, 3.0, 4.6, 1.75)
	_bbc_lvl += 2  # the globe sits right of the starfish arms: levels apart from the arms that reach it
	_bbc_globe(river, g, 15.5, 4.8, 3.3, 3.0)
	_bbc_cone(river, g, 24.0, 1.8, 7.4, 2.0, 0.26, red, Color("#d98080"))
	_bbc_flower(river, g, -21.0, 4.6, 2.3, black)
	_bbc_coil(river, g, -27.0, 7.0, -12.0, 4.4, 0.7, 6.0, 0.3, blue)
	_bbc_coil(river, g, -26.0, 3.4, -13.0, 2.6, 0.45, 5.0, 0.24, blue)
	for k in 5:
		_bbc_poly(river, g, [Vector2(-9.0 + 2.6 * float(k), 7.2 - 0.9 * float(k % 2)), Vector2(-8.2 + 2.6 * float(k), 6.5 - 0.9 * float(k % 2))], 0.26, red)
	var street: Array = [false, -hv, -1.0]
	_bbc_coil(street, g, -27.0, 7.0, -10.0, 4.8, 0.75, 7.0, 0.3, blue)
	_bbc_coil(street, g, -25.0, 4.0, -9.0, 3.0, 0.55, 6.0, 0.26, blue)
	_bbc_poly(street, g, _bbc_ell(6.0, 4.6, 3.2, 2.8, 0.0, TAU, 22), 0.32, red)
	_bbc_poly(street, g, _bbc_ell(6.0, 4.6, 2.2, 1.9, 0.0, TAU, 18), 0.24, red)
	_bbc_cone(street, g, 17.0, 1.7, 7.4, 2.6, 0.26, blue, red)
	_bbc_flower(street, g, 25.0, 4.6, 2.0, black)
	var end: Array = [true, -hu, -1.0]
	_bbc_coil(end, g, -9.0, 7.0, 3.0, 4.8, 0.7, 6.0, 0.3, blue)
	_bbc_coil(end, g, -9.0, 5.0, -1.0, 3.8, 0.5, 5.0, 0.26, blue)
	_bbc_poly(end, g, _bbc_ell(-4.5, 6.0, 2.3, 1.6, 0.0, TAU, 16), 0.3, red)
	_bbc_cone(end, g, 6.0, 3.4, 7.4, 3.0, 0.26, blue, red)
	# The north-west end (away from the bridge) is a plain wall with its own murals (the photo's end above the
	# café is the south-east one, Palomka's).
	var end2: Array = [true, hu, 1.0]
	_bbc_coil(end2, g, -9.0, 6.6, 3.0, 4.4, 0.7, 6.0, 0.3, blue)
	_bbc_poly(end2, g, _bbc_ell(4.5, 4.6, 2.6, 2.2, 0.0, TAU, 18), 0.3, red)
	_bbc_cone(end2, g, -3.0, 1.8, 7.0, 2.8, 0.26, blue, red)


## A table with two benches (cushioned) and, when `brella` is set, a parasol through it.
func _bbc_set(u: float, v: float, y: float, top: Color, seat: Color, brella := Color(0, 0, 0, 0)) -> void:
	if brella.a > 0.0:
		_barge_umbrella(u, v, y, 1.25, brella)
	else:
		_prism(_rect(u, v, 0.05, 0.05), y, y + 0.72, BBC_TIMBER_DARK, BBC_TIMBER_DARK, M_STONE, M_STONE)
	_lbox(u, v, 0.45, 0.4, y + 0.76, y + 0.82, top.darkened(0.12), M_STONE, top)
	for sd: float in [-1.0, 1.0]:
		_lbox(u, v + sd * 0.78, 0.42, 0.17, y, y + 0.44, BBC_TIMBER_DARK, M_STONE, seat)


## A potted palm: a barrel planter, a slim trunk, six drooping fronds.
func _bbc_palm(u: float, v: float, y: float, h := 2.3) -> void:
	var p := _w(u, v)
	_prism(_circle(p, 0.42, 6), y, y + 0.7, BBC_BARREL, BBC_BARREL.darkened(0.3), M_STONE, M_STONE)
	_prism(_rect(u, v, 0.07, 0.07), y + 0.7, y + h, Color("#6b5a47"), Color(0, 0, 0, 0), M_STONE)
	var top := Vector3(p.x, y + h, p.y)
	for k in 6:
		var ang := TAU * float(k) / 6.0 + 0.4
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-d.z, 0.0, d.x)
		var col := BBC_LEAF if k % 2 == 0 else BBC_LEAF.lightened(0.1)
		var m := top + d * 0.75 + Vector3.UP * 0.12
		var tip := top + d * 1.45 - Vector3.UP * 0.4
		_bbc_tri(top, m + side * 0.3, tip, col)
		_bbc_tri(top, tip, m - side * 0.3, col)


## A potted plant on a rail or deck: a pot and a bush.
func _bbc_pot(u: float, v: float, y: float) -> void:
	var p := _w(u, v)
	_prism(_circle(p, 0.26, 5), y, y + 0.4, Color("#9a5a3c"), Color("#6b4a32"), M_STONE, M_STONE)
	_pyramid(_circle(p, 0.5, 5), y + 0.4, y + 1.15, BBC_LEAF)


## A round lit logo on a short pole at a local spot, facing the plan direction n: dark rim, a lit
## disc (M_LAMP), a dark inner ring and a small lit eye.
func _bbc_logo(u: float, v: float, y: float, n: Vector2, r: float, col: Color) -> void:
	var p := _w(u, v)
	_prism(_rect(u, v, 0.05, 0.05), y, y + 1.6, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var nrm := Vector3(n.x, 0.0, n.y)
	var c := Vector3(p.x, y + 1.6 + r, p.y)
	_mode = M_STONE
	_disc(c, nrm, r + 0.12, 10, BARGE_POST)
	_disc(c - nrm * 0.05, -nrm, r + 0.12, 10, BARGE_POST)
	_mode = M_LAMP
	_disc(c + nrm * 0.04, nrm, r, 10, col)
	_mode = M_STONE
	_disc(c + nrm * 0.07, nrm, r * 0.6, 10, BARGE_POST)
	_mode = M_LAMP
	_disc(c + nrm * 0.10, nrm, r * 0.32, 8, col)
	_mode = M_STONE


## The direction among the current frame's four that looks most towards the game's camera.
func _bbc_cam_dir() -> Vector2:
	var best := -INF
	var out := _a
	for d: Vector2 in [_a, -_a, _b, -_b]:
		var k := d.dot(BEHIND_FACE)
		if k > best:
			best = k
			out = d
	return out


# --- Pawilon Tańca and Palomka --------------------------------------------------------------

func _find_pawilon_tanca() -> void:
	var q := _landmark("Pawilon Tańca")
	if q.size() < 3:
		return
	var f := _barge_frame(q)
	if f.is_empty():
		return
	var o: Vector2 = f[0]
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	if b.dot(BULWAR_RIVER) < 0.0:
		a = -a
		b = -b
	var hu: float = f[3]
	var hv: float = f[4]
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER))]
	# Palomka's terrace: the end face at the south-east (-u) and the river face's first 12 m.
	zone.append(PackedVector2Array([o + a * (-hu - 8.2) + b * (-hv + 0.8), o + a * (-hu - 0.2) + b * (-hv + 0.8),
			o + a * (-hu - 0.2) + b * (hv + 6.2), o + a * (-hu - 8.2) + b * (hv + 6.2)]))
	zone.append(PackedVector2Array([o + a * (-hu - 0.2) + b * (hv + 0.2), o + a * (-hu + 12.2) + b * (hv + 0.2),
			o + a * (-hu + 12.2) + b * (hv + 6.2), o + a * (-hu - 0.2) + b * (hv + 6.2)]))
	_add_site("pawilon_tanca", zone)
	if not sites.is_empty() and sites[-1]["key"] == "pawilon_tanca":
		sites[-1]["frame"] = f


func _build_pawilon_tanca(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var g := _bulwar_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var top := g + TN_H
	var body := _rect(0.0, 0.0, hu, hv)
	# The pure white box on a pale plinth band, a grey flat roof behind a low white parapet.
	_prism(body, g - 0.4, top, TN_BODY, PAL_ROOF_PALE, M_STONE, M_STONE)
	_collide(body)
	_barge_rail(-hu - 0.08, hu + 0.08, -hv - 0.08, hv + 0.08, g + 0.9, 0.25, 0.08, BBC_BASE)
	_barge_rail(-hu, hu, -hv, hv, top, 0.5, 0.3, TN_BODY)
	# The roof's small units (plant, lift head, stair head) and two skylights.
	for r: Array in TN_UNITS:
		_lbox(r[0], r[1], r[2], r[3], top, top + float(r[4]), PAL_ROOF_GREY if int(r[0]) % 2 == 0 else PAL_ALUMINIUM)
	for sk: float in [-14.0, 9.0]:
		_prism(_rect(sk, -1.5, 2.2, 1.0), top, top + 0.7, PAL_GLASS_STEEL, PAL_GLASS_STEEL, M_PAVILION, M_PAVILION)
	# The murals, thin lines on the three faces F's photos show.
	_bbc_murals(g, hu, hv)
	# Ground floor, river face: four small dark square windows and a glazed door in a dark frame.
	_mode = M_STONE
	var wn := Vector3(_b.x, 0.0, _b.y)
	for wu: float in [-9.0, -4.0, 14.0, 19.0]:
		_bbc_dark_quad(wu - 0.45, wu + 0.45, g + 1.6, g + 2.5, hv + 0.03, 1.0, PAL_IRON)
	_bbc_door(6.0, hv, 1.0, g)
	# Street face: the dark door and two small windows.
	for wu: float in [-6.0, 6.0]:
		_bbc_dark_quad(wu - 0.45, wu + 0.45, g + 1.6, g + 2.5, -hv - 0.03, -1.0, PAL_IRON)
	_lbox(0.0, -hv - 0.1, 1.1, 0.06, g, g + 2.8, PAL_DARK_DOOR)
	# End face (Palomka's): the cafe's two big windows, warm lit at night, with a door between.
	for wv: Vector2 in [Vector2(-7.0, -1.4), Vector2(1.4, 7.0)]:
		_mode = M_PAVILION
		var e0 := _w(-hu - 0.04, wv.x)
		var e1 := _w(-hu - 0.04, wv.y)
		_quad(Vector3(e0.x, g + 0.5, e0.y), Vector3(e1.x, g + 0.5, e1.y), Vector3(e1.x, g + 3.0, e1.y), Vector3(e0.x, g + 3.0, e0.y),
				Vector3(-_a.x, 0.0, -_a.y), PAL_GLASS_NAVY)
		_mode = M_STONE
		var nm := roundi((wv.y - wv.x) / 1.8)
		for k in range(0, nm + 1):
			_lbox(-hu - 0.07, wv.x + (wv.y - wv.x) * float(k) / float(nm), 0.04, 0.06, g + 0.5, g + 3.0, PAL_IRON)
	_lbox(-hu - 0.06, 0.0, 0.04, 0.9, g, g + 2.6, PAL_DARK_DOOR)
	_lbox(-hu - 0.5, 0.0, 0.5, 1.5, g + 3.1, g + 3.3, TN_BODY)
	# MUZEUM (Phase D, F's photo f_3: the letters stand over the SHORT end face above Palomka's terrace, the
	# bridge beyond): 2.6 m solid letters, 0.25 m deep, centred on that end face (-u), on a steel frame
	# standing 0.9 m over the roof, reading from outside the end, lit cool white at night (M_LAMP).
	var py := 2.6 / 7.0
	var half := PixelFont.width("MUZEUM") * py * 0.5
	var fy := top + 0.9
	var ue := -hu + 2.5
	_mode = M_STONE
	# The frame: a rail under the letters and a lower rail 0.45 m below it, posts to the roof every ~3 m,
	# an X brace in each bay (dark steel).
	_lbox(ue, 0.0, 0.06, half + 0.3, fy - 0.12, fy - 0.02, PAL_IRON)
	_lbox(ue, 0.0, 0.05, half + 0.3, top + 0.35, top + 0.43, PAL_IRON)
	var bays := ceili((2.0 * half + 0.6) / 3.0)
	var pv0 := -half - 0.3
	var span := (2.0 * half + 0.6) / float(bays)
	for k in range(bays + 1):
		_lbox(ue, pv0 + span * float(k), 0.05, 0.05, top, fy - 0.02, PAL_IRON)
	for k in bays:
		var q0 := _w(ue, pv0 + span * float(k))
		var q1 := _w(ue, pv0 + span * float(k + 1))
		_beam(Vector3(q0.x, top + 0.43, q0.y), Vector3(q1.x, fy - 0.12, q1.y), 0.03, BARGE_POST, false)
		_beam(Vector3(q1.x, top + 0.43, q1.y), Vector3(q0.x, fy - 0.12, q0.y), 0.03, BARGE_POST, false)
	_bbc_letters3d("MUZEUM", 0.0, ue, fy + 8.0 * py, py, 0.25, 1.0, Color(0.9, 0.96, 1.0), true)
	_mode = M_STONE
	_bbc_palomka(g, hu, hv)


## Two short drop wires from a wire at height `yw` to a bar hung 0.27 m below, at two local spots.
func _bbc_drops(u0: float, v0: float, u1: float, v1: float, yw: float) -> void:
	for pt: Vector2 in [Vector2(u0, v0), Vector2(u1, v1)]:
		var w := _w(pt.x, pt.y)
		_beam(Vector3(w.x, yw - 0.27, w.y), Vector3(w.x, yw, w.y), 0.02, BARGE_POST, false)


## A small dark pane on a long face at local v (facing `side`), from u0 to u1.
func _bbc_dark_quad(u0: float, u1: float, y0: float, y1: float, v: float, side: float, col: Color) -> void:
	var p0 := _w(u0, v)
	var p1 := _w(u1, v)
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
			Vector3(_b.x, 0.0, _b.y) * side, col)


## A glazed door on the river face: a dark frame and a pane of glass in it.
func _bbc_door(u: float, hv: float, side: float, g: float) -> void:
	_lbox(u, hv + 0.03, 1.0, 0.03, g, g + 2.8, PAL_IRON)
	_mode = M_PAVILION
	_bbc_dark_quad(u - 0.8, u + 0.8, g + 0.1, g + 2.65, hv + 0.10, side, PAL_GLASS_NAVY)
	_mode = M_STONE
	_lbox(u, hv + 0.12, 0.04, 0.02, g + 0.1, g + 2.65, PAL_IRON)


## A white metal chair: a seat block and a thin back on the side away from the table.
func _bbc_chair(u: float, v: float, y: float, away: float) -> void:
	_lbox(u, v, 0.19, 0.19, y, y + 0.46, BBC_CHAIR)
	_lbox(u, v + away * 0.17, 0.19, 0.025, y + 0.46, y + 0.86, BBC_CHAIR)


## A small white table with two chairs.
func _bbc_cafe_set(u: float, v: float, y: float) -> void:
	_prism(_rect(u, v, 0.04, 0.04), y, y + 0.72, BBC_CHAIR, BBC_CHAIR, M_STONE, M_STONE)
	_lbox(u, v, 0.4, 0.4, y + 0.72, y + 0.77, BBC_CHAIR)
	_bbc_chair(u, v - 0.75, y, -1.0)
	_bbc_chair(u, v + 0.75, y, 1.0)


## Palomka: the raised light-timber terrace at the pavilion's end face (and 12 m along the river
## face), white metal chairs and small tables, LED light bars hung on wires between tall dark
## poles, two or three low sails, a small wooden bar counter at one corner.
func _bbc_palomka(g: float, hu: float, hv: float) -> void:
	var corners := PackedVector2Array([_w(-hu - 8.0, -hv + 1.0), _w(-hu - 0.4, -hv + 1.0), _w(-hu - 0.4, hv + 6.0),
			_w(-hu - 8.0, hv + 6.0), _w(-hu + 12.0, hv + 0.4), _w(-hu + 12.0, hv + 6.0)])
	var tg := g
	for c in corners:
		tg = maxf(tg, map.terrain_height(c.x, c.y))
	var y := tg + 0.3
	var deck := Color("#cfae80")
	# Deck A at the end face, deck B along the river face: the same height, side by side.
	_lbox(-hu - 4.2, 3.5, 3.8, hv + 2.5, tg - 0.4, y, BBC_TIMBER_DARK, M_STONE, deck)
	_lbox(-hu + 5.8, hv + 3.2, 6.2, 2.8, tg - 0.4, y, BBC_TIMBER_DARK, M_STONE, deck)
	# Café sets: three columns by three rows on the end deck (the door's row left clear), five on the river deck.
	for cu: float in [-hu - 2.2, -hu - 4.7, -hu - 7.0]:
		for cv: float in [-5.0, 0.0, 5.0]:
			if cv == 0.0 and cu > -hu - 3.0:
				continue
			_bbc_cafe_set(cu, cv, y)
	for k in 5:
		_bbc_cafe_set(-hu + 1.5 + 2.3 * float(k), hv + 3.0, y)
	# Tall dark poles with LED bars hung on wires between them (M_LAMP bars, cool white).
	var pole_h := 3.6
	var pu: Array = [-hu - 7.7, -hu - 3.4]
	var pv: Array = [-7.0, -2.5, 2.5, 7.0]
	var tops := {}
	for iu in 2:
		for iv in 4:
			tops[Vector2i(iu, iv)] = _barge_post(pu[iu], pv[iv], y, pole_h)
	var led := Color(0.85, 0.95, 1.0)
	for iu in 2:
		for iv in 4:
			var p0: Vector3 = tops[Vector2i(iu, iv)]
			if iv < 3:
				var p1: Vector3 = tops[Vector2i(iu, iv + 1)]
				_beam(p0, p1, 0.02, BARGE_POST, false)
				_lbox(pu[iu], (pv[iv] + pv[iv + 1]) * 0.5, 0.04, 1.2, y + pole_h - 0.35, y + pole_h - 0.27, led, M_LAMP)
				_bbc_drops(pu[iu], (pv[iv] + pv[iv + 1]) * 0.5 - 1.1, pu[iu], (pv[iv] + pv[iv + 1]) * 0.5 + 1.1, y + pole_h)
			if iu == 0:
				var p2: Vector3 = tops[Vector2i(1, iv)]
				_beam(p0, p2, 0.02, BARGE_POST, false)
				_lbox((pu[0] + pu[1]) * 0.5, pv[iv], 1.2, 0.04, y + pole_h - 0.35, y + pole_h - 0.27, led, M_LAMP)
				_bbc_drops((pu[0] + pu[1]) * 0.5 - 1.1, pv[iv], (pu[0] + pu[1]) * 0.5 + 1.1, pv[iv], y + pole_h)
	# Two or three low sails on the river deck's masts.
	var pts := {"a": Vector3(-hu + 2.0, hv + 1.0, 3.0), "b": Vector3(-hu + 6.2, hv + 1.0, 2.4), "c": Vector3(-hu + 10.4, hv + 1.0, 3.0),
			"d": Vector3(-hu + 4.0, hv + 5.2, 2.6), "e": Vector3(-hu + 8.4, hv + 5.2, 2.6)}
	var world := {}
	for k: String in pts:
		var m: Vector3 = pts[k]
		var w := _w(m.x, m.y)
		world[k] = Vector3(w.x, y + m.z, w.y)
		_prism(_rect(m.x, m.y, 0.05, 0.05), y, y + m.z, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	for s: String in ["abd", "bce", "bde"]:
		_bbc_tri(world[s[0]], world[s[1]], world[s[2]], BBC_SAIL)
	# The bar: a small timber counter with a slatted back at the end deck's river corner, a chalk board.
	_barge_bar(-hu - 5.5, hv + 4.8, 1.8, 0.45, y, Color("#a37a52"))
	_lbox(-hu - 5.5, hv + 5.4, 1.8, 0.06, y, y + 2.2, Color("#7a583a"))
	_lbox(-hu - 0.9, -3.6, 0.45, 0.06, y, y + 1.0, Color("#26282a"), M_STONE, Color("#26282a"))
	# PALOMKA on a short post at the terrace's south-east edge, facing the camera.
	var post := _barge_post(-hu - 7.9, hv + 2.0, y, 3.0)
	var nrm := Vector3(-_a.x, 0.0, -_a.y)
	signs.append(["PALOMKA", post + Vector3(0.0, 0.05, 0.0), nrm, 0.4, Color(1.0, 0.92, 0.7)])


# --- The bar barges (Nowa Falka, Zanurzenie, Wirek, Kalmar, BarKas) -----------------------------

## The river's outline: the largest water area of the map.
func _bbc_river() -> PackedVector2Array:
	if _bbc_ring.size() == 0:
		_bbc_ring = bbc_river_of(data)
	return _bbc_ring


## The largest water area of a map's data (static: the seat plans use it too).
static func bbc_river_of(map_data: Dictionary) -> PackedVector2Array:
	var best := 0
	var ring := PackedVector2Array()
	for ar in map_data.get("areas", []):
		if str(ar.get("k", "")) != "water":
			continue
		var q := PackedVector2Array()
		var flat: Array = ar["p"]
		for i in range(0, flat.size() - 1, 2):
			q.append(Vector2(flat[i], flat[i + 1]))
		if q.size() > best:
			best = q.size()
			ring = q
	return ring


## The bank's edge near `at`: [the point on the bank's chord level with `at`, the bank's direction
## (smoothed over 20 m each way), the direction into the water], or [] when the map has no river.
func _bbc_shore(at: Vector2) -> Array:
	return bbc_shore_in(_bbc_river(), at)


## `_bbc_shore` on a given river ring (static: the seat plans of phase D run it from the map data).
static func bbc_shore_in(ring: PackedVector2Array, at: Vector2) -> Array:
	var n := ring.size()
	if n < 8:
		return []
	var bi := 0
	var bd := INF
	for i in n:
		var d := ring[i].distance_squared_to(at)
		if d < bd:
			bd = d
			bi = i
	var fwd := bi
	var acc := 0.0
	while acc < 20.0:
		var nx := (fwd + 1) % n
		acc += ring[fwd].distance_to(ring[nx])
		fwd = nx
		if fwd == bi:
			break
	var back := bi
	acc = 0.0
	while acc < 20.0:
		var pv := (back - 1 + n) % n
		acc += ring[back].distance_to(ring[pv])
		back = pv
		if back == bi:
			break
	var t := (ring[fwd] - ring[back]).normalized()
	var pt := ring[back] + t * (at - ring[back]).dot(t)
	var nrm := Vector2(-t.y, t.x)
	if not Geometry2D.is_point_in_polygon(pt + nrm * 4.0, ring):
		nrm = -nrm
	return [pt, t, nrm]


func _find_bbc_barges() -> void:
	for key: String in BBC_BARGES:
		var sty: Dictionary = BBC_BARGES[key]
		var shore := _bbc_shore(sty["at"])
		if shore.is_empty():
			continue
		var t: Vector2 = shore[1]
		var nrm: Vector2 = shore[2]
		var hu: float = float(sty["len"]) * 0.5
		var hv: float = float(sty["wid"]) * 0.5
		var a := t if t.dot(Vector2(0.665, 0.747)) >= 0.0 else -t
		var b := Vector2(-a.y, a.x)
		var c: Vector2 = (shore[0] as Vector2) + nrm * (hv + 1.5)
		var q := PackedVector2Array([c - a * hu - b * hv, c + a * hu - b * hv, c + a * hu + b * hv, c - a * hu + b * hv])
		_add_site(key, [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == key:
			sites[-1]["frame"] = [c, a, b, hu, hv]


## One bar barge: hull, deck (timber or sand), a hall (long dark, a hut or a bar), the bulwark with
## a gangway to the bank, tables under parasols or leżaki or pallet sofas on the open side, bulbs,
## potted plants, a round lit logo and the name in neon on the hall's roof edge.
func _build_bbc_barge(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var key: String = site["key"]
	var sty: Dictionary = BBC_BARGES[key]
	var g := _barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var none := Color(0, 0, 0, 0)
	var deck := g + BARGE_FREEBOARD
	var r := minf(1.6, hv * 0.4)
	_mode = M_STONE
	var hull := _barge_hull(hu, hv, r)
	_prism(hull, g - BARGE_DRAFT, g + BARGE_BAND, sty["band"], none, M_STONE)
	_prism(hull, g + BARGE_BAND, deck, sty["hull"], sty["deck"], M_STONE, M_STONE)
	_collide(hull)
	var s := _barge_shore_side(hu, hv)
	var y := deck
	if sty.get("sand", false):
		var sand: Color = sty["deck"]
		_prism(_rect(0.0, 0.0, hu - r - 0.3, hv - 0.5), deck, deck + 0.12, sand, sand.lightened(0.04), M_STONE, M_STONE)
		y = deck + 0.12
	# The hall, on the river's side of the deck.
	var hs: Vector2 = sty["hall"]
	var h0 := maxf(-hu + 2.0 * hu * hs.x, -hu + r + 0.2)
	var h1 := minf(-hu + 2.0 * hu * hs.y, hu - r - 0.2)
	var hall_h: float = sty["hall_h"]
	var hh := hv * 0.38
	var vc := -s * (hv - 0.5 - hh)
	var uc := (h0 + h1) * 0.5
	var hhu := (h1 - h0) * 0.5
	var hall_top := y + hall_h
	_prism(_rect(uc, vc, hhu, hh), y, hall_top, sty["wall"], sty["roof"], M_STONE, M_STONE)
	_prism(_rect(uc, vc, hhu + 0.4, hh + 0.4), hall_top, hall_top + 0.25, (sty["roof"] as Color).lightened(0.06), sty["roof"], M_STONE, M_STONE)
	var roof_y := hall_top + 0.25
	for sd: float in [-1.0, 1.0]:
		var vv := vc + sd * (hh + 0.03)
		var q0 := _w(h0 + 0.8, vv)
		var q1 := _w(h1 - 0.8, vv)
		var nrm := Vector3(_b.x, 0.0, _b.y) * sd
		_mode = M_PAVILION
		_quad(Vector3(q0.x, y + 0.5, q0.y), Vector3(q1.x, y + 0.5, q1.y), Vector3(q1.x, hall_top - 0.5, q1.y), Vector3(q0.x, hall_top - 0.5, q0.y),
				nrm, sty["glass"])
		_mode = M_STONE
		var nm := maxi(2, roundi((h1 - h0 - 1.6) / 2.5))
		for k in range(0, nm + 1):
			var mu := h0 + 0.8 + (h1 - h0 - 1.6) * float(k) / float(nm)
			_bbc_face(_w(mu - 0.05, vv + sd * 0.04), _w(mu + 0.05, vv + sd * 0.04), y + 0.5, hall_top - 0.5, Vector2(_b.x, _b.y) * sd, BARGE_POST)
	# The bar's counter against the hall's open-deck face: dark timber under a light top.
	_barge_bar(uc, -s * (hv - 0.5 - 2.0 * hh) + s * 0.45, minf(hhu - 0.6, 3.5), 0.3, y, sty["top"])
	# The open deck: the gangway at the middle of the longer free span, the bulwark round the hull.
	var left := Vector2(-hu + r + 0.8, h0 - 0.6)
	var right := Vector2(h1 + 0.6, hu - r - 0.8)
	var longer := left if left.y - left.x >= right.y - right.x else right
	var gu := (longer.x + longer.y) * 0.5 if longer.y - longer.x >= 2.5 else hu * 0.3
	var gw := BARGE_GANG_W * 0.5 + 0.1
	var hull_col: Color = sty["hull"]
	var rail: Color = hull_col.lightened(0.06) if hull_col.v < 0.5 else sty["band"]
	_barge_rail(-hu + r, hu - r, -hv + 0.05, hv - 0.05, deck, BARGE_RAIL * 0.9, 0.1, rail, s, gu - gw, gu + gw)
	_barge_gangway(gu, s, hv, deck)
	var w_max := hv - 0.5
	var w_min := -(hv - 0.5 - 2.0 * hh - 0.6)
	var w1 := w_max - 1.7
	var rows: Array = [w1]
	if w1 - 3.1 - 0.95 >= w_min:
		rows.append(w1 - 3.1)
	var canopy: bool = sty.get("canopy", false)
	var lez: bool = sty.get("lez", false)
	var pallets: bool = sty.get("pallets", false)
	var umb: Color = sty["brella"]
	var u := -hu + r + 1.6
	var k := 0
	var ustop := hu - r - 1.6
	if sty.get("stages", false):
		u += 3.5
		ustop -= 3.5
	while u <= ustop:
		for wr: float in rows:
			if absf(u - gu) < 1.7 and wr == rows[0]:
				continue
			var v := s * wr
			if lez and (k + rows.find(wr)) % 2 == 1:
				var cv := Color("#2f6fb0") if k % 3 == 0 else (Color("#ece6d4") if k % 3 == 1 else Color("#d9483b"))
				_bulwar_lezak(u - 0.45, v, y, cv, -s)
				_bulwar_lezak(u + 0.45, v, y, cv.lightened(0.1), -s)
			elif pallets and (k + rows.find(wr)) % 2 == 1:
				_lbox(u, v, 1.0, 0.45, y, y + 0.32, sty["top"], M_STONE, (sty["top"] as Color).lightened(0.1))
				_lbox(u, v - s * 0.4, 1.0, 0.08, y + 0.32, y + 0.95, sty["top"], M_STONE, (sty["top"] as Color).lightened(0.1))
				_lbox(u, v + s * 0.06, 0.9, 0.32, y + 0.32, y + 0.52, sty["seat"], M_STONE, (sty["seat"] as Color).lightened(0.1))
			else:
				var br := none if canopy else (umb if (k + rows.find(wr)) % 3 != 2 or key != "barka_kalmar" else Color("#f4f2ea"))
				_bbc_set(u, v, y, sty["top"], sty["seat"] if not (key == "barka_nowa_falka") else Color("#6a7f8c"), br)
		u += 3.6
		k += 1
	# A canopy over the open deck (Zanurzenie): slim posts, a pale fabric roof, bulbs under it.
	if canopy:
		var cu0 := longer.x if longer == left else h1 + 0.4
		var cu1 := h0 - 0.4 if longer == left else longer.y
		var cu0b := minf(cu0, cu1)
		var cu1b := maxf(cu0, cu1)
		var wc0 := maxf(w_min, 0.4)
		var cw := (w_max + wc0) * 0.5
		var chw := (w_max - wc0) * 0.5 + 0.2
		var ch := 2.8
		_prism(_rect((cu0b + cu1b) * 0.5, s * cw, (cu1b - cu0b) * 0.5 + 0.3, chw), y + ch, y + ch + 0.2, umb, umb.darkened(0.1), M_STONE, M_STONE)
		var ps: Array[Vector3] = []
		for pu: float in [cu0b + 0.3, cu1b - 0.3]:
			for pw: float in [wc0 + 0.2, w_max - 0.2]:
				ps.append(_barge_post(pu, s * pw, y, ch))
		_barge_festoon(ps[0], ps[1], 0.3, 4)
		_barge_festoon(ps[2], ps[3], 0.3, 4)
		_barge_festoon(ps[0], ps[2], 0.4, 5)
		_barge_festoon(ps[1], ps[3], 0.4, 5)
	elif not sty.get("stages", false) and not sty.get("lamps", false):
		# Bulbs on posts along the bank's side, a string between each pair.
		var posts: Array[Vector3] = []
		var pu := -hu + r + 1.0
		var step := maxf(8.0, (2.0 * hu - 2.0 * r - 2.0) / 7.0)
		while pu <= hu - r - 0.9:
			posts.append(_barge_post(pu, s * (w_max - 0.2), deck, BARGE_RAIL + 1.6))
			pu += step
		for i in range(1, posts.size()):
			_barge_festoon(posts[i - 1], posts[i], 0.35, 4)
	if sty.get("lamps", false):
		# Industrial lamps (Wirek): black posts with a cone shade, lit warm.
		var lu := -hu + r + 2.0
		while lu < hu - r - 1.0:
			var lp := _w(lu, s * (w_max - 0.2))
			_prism(_rect(lu, s * (w_max - 0.2), 0.04, 0.04), deck, deck + 2.7, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
			_mode = M_LAMP
			_frustum(_circle(lp, 0.34, 6), deck + 2.55, _circle(lp, 0.08, 6), deck + 2.95, BARGE_BULB)
			_mode = M_STONE
			lu += 5.5
	if sty.get("stages", false):
		# Two stages at the ends: a low dark platform, a backdrop wall with a lit LED panel.
		for eu: float in [-1.0, 1.0]:
			var su := eu * (hu - r - 2.4)
			_lbox(su, 0.0, 2.0, hv - 1.3, y, y + 0.5, Color("#2a2d31"), M_STONE, Color("#3a3d42"))
			var bu := eu * (hu - r - 0.6)
			_lbox(bu, 0.0, 0.12, hv - 1.5, y + 0.5, y + 3.3, Color("#26282b"))
			var p0 := _w(bu - eu * 0.16, -hv + 1.8)
			var p1 := _w(bu - eu * 0.16, hv - 1.8)
			_mode = M_LAMP
			_quad(Vector3(p0.x, y + 1.0, p0.y), Vector3(p1.x, y + 1.0, p1.y), Vector3(p1.x, y + 3.0, p1.y), Vector3(p0.x, y + 3.0, p0.y),
					Vector3(_a.x, 0.0, _a.y) * -eu, sty["logo"])
			_mode = M_STONE
	# Plants along the bank's rail.
	var np: int = sty.get("plants", 0)
	for i in np:
		var pu2 := lerpf(-hu + r + 1.4, hu - r - 1.4, (float(i) + 0.5) / float(np))
		if absf(pu2 - gu) < 1.6:
			pu2 += 2.0
		if sty.get("sand", false):
			_bbc_palm(pu2, s * (w_max - 0.5), y)
		else:
			_bbc_pot(pu2, s * (w_max - 0.4), deck)
	# The round lit logo on the roof's corner nearest the camera; the name in neon on the roof edge.
	var cd := _bbc_cam_dir()
	var end_face := absf(cd.dot(_a)) > absf(cd.dot(_b))
	var lu_pos := (h1 - 0.7 if cd.dot(_a) > 0.0 else h0 + 0.7) if end_face else uc
	var lv_pos := vc if end_face else vc + signf(cd.dot(_b)) * (hh - 0.3)
	_bbc_logo(lu_pos, lv_pos, roof_y, cd, minf(0.9, hv * 0.12 + 0.3), sty["logo"])
	var word: String = sty["word"]
	var at := _w(h1 + 0.45 if cd.dot(_a) > 0.0 else h0 - 0.45, vc) if end_face else _w(uc, vc + signf(cd.dot(_b)) * (hh + 0.45))
	var room := 2.0 * hh if end_face else 2.0 * hhu
	var kk := clampf((room - 1.0) / Neon.length_of(word), 0.25, 0.5)
	signs.append([word, Vector3(at.x, hall_top + 0.27, at.y), Vector3(cd.x, 0.0, cd.y), kk, sty["tube"]])


# --- Zachodni Brzeżek (a parody of Zachodni Brzeg) -----------------------------------------------

## The bar on the river side of the rowing club's block (Wioślarska; OSM `Warszawskie Towarzystwo
## Wioślarska` is the glass block by The Tides): a grey concrete ground floor with big white letters
## on its fascia, glass doors between concrete piers, a glass balustrade on its roof terrace, a wide
## timber deck before it with dark tables, blue-cushioned benches and palms in wooden barrels (F's
## photo). The place is not sure (the inventory says "ground floor of The Tides"): the block's
## river face is the nearest real wall to the pin, spec docs/landmarks/specs/zachodni_brzezek.md.
const ZBZ_NAME := "Warszawskie Towarzystwo Wioślarskie"
const ZBZ_RIVER := Vector2(0.86, -0.51)
const ZBZ_CONCRETE := Color("#a9a79f")
const ZBZ_LETTER := Color("#f6f5ef")
const ZBZ_H := 4.2
const ZBZ_DEPTH := 4.3
const ZBZ_DECK_D := 8.4


func _find_zachodni_brzezek() -> void:
	var q := _landmark(ZBZ_NAME)
	if q.size() < 3:
		return
	var i := _edge_facing(q, ZBZ_RIVER, 15.0)
	if i < 0:
		return
	var p0 := q[i]
	var p1 := q[(i + 1) % q.size()]
	var b := _out(q, p0, p1)
	var a := Vector2(b.y, -b.x)
	var mid := (p0 + p1) * 0.5
	var hu := p0.distance_to(p1) * 0.5 - 0.3
	var zone := PackedVector2Array([mid - a * (hu + 1.5) + b * 0.1, mid + a * (hu + 1.5) + b * 0.1,
			mid + a * (hu + 1.5) + b * (ZBZ_DEPTH + ZBZ_DECK_D + 0.3), mid - a * (hu + 1.5) + b * (ZBZ_DEPTH + ZBZ_DECK_D + 0.3)])
	_add_site("zachodni_brzezek", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "zachodni_brzezek":
		sites[-1]["frame"] = [mid, a, b, hu, 0.0]


func _build_zachodni_brzezek(site: Dictionary) -> void:
	var f: Array = site["frame"]
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var g := _ground_under(_rect(0.0, ZBZ_DEPTH * 0.5, hu, ZBZ_DEPTH * 0.5 + 3.0))
	_g = g
	_mode = M_STONE
	var top := g + ZBZ_H
	var v0 := 0.2
	var cv := (v0 + ZBZ_DEPTH) * 0.5
	var chv := (ZBZ_DEPTH - v0) * 0.5
	# The ground floor: a grey concrete box, its roof a timber terrace.
	_prism(_rect(0.0, cv, hu, chv), g - 0.4, top, ZBZ_CONCRETE, PAL_TIMBER.darkened(0.1), M_STONE, M_STONE)
	_collide(_rect(0.0, cv, hu, chv))
	# Glass doors between concrete piers (five bays), lit warm at night; a dark sill and a pale
	# fascia band over them for the letters.
	var bays := 5
	var vf := ZBZ_DEPTH + 0.04
	var nr := Vector3(_b.x, 0.0, _b.y)
	for k in bays:
		var u0 := -hu + (2.0 * hu) * float(k) / float(bays) + 0.7
		var u1 := -hu + (2.0 * hu) * float(k + 1) / float(bays) - 0.7
		var w0 := _w(u0, vf)
		var w1 := _w(u1, vf)
		_mode = M_PAVILION
		_quad(Vector3(w0.x, g + 0.3, w0.y), Vector3(w1.x, g + 0.3, w1.y), Vector3(w1.x, g + 2.5, w1.y), Vector3(w0.x, g + 2.5, w0.y), nr, PAL_GLASS_DARK)
		_mode = M_STONE
		_lbox((u0 + u1) * 0.5, vf + 0.06, (u1 - u0) * 0.5, 0.03, g + 1.4, g + 1.46, PAL_IRON)
		_lbox((u0 + u1) * 0.5, vf + 0.06, 0.04, 0.03, g + 0.3, g + 2.5, PAL_IRON)
	_lbox(0.0, ZBZ_DEPTH + 0.05, hu, 0.05, g + 2.5, top - 0.15, ZBZ_CONCRETE.lightened(0.08))
	# ZACHODNI BRZEŻEK in big white letters on the fascia (lit at night).
	_mode = M_LAMP
	_bbc_letters("ZACHODNI BRZEŻEK", 0.0, ZBZ_DEPTH + 0.14, top - 0.35, 0.24, 0.2, 1.0, ZBZ_LETTER)
	_mode = M_STONE
	# The roof terrace's glass balustrade on the front and the two returns, a rail and posts.
	var gy0 := top
	var gy1 := top + 1.1
	var gv := ZBZ_DEPTH - 0.1
	var a0 := _w(-hu + 0.1, gv)
	var a1 := _w(hu - 0.1, gv)
	_mode = M_PAVILION
	_two_sided(Vector3(a0.x, gy0, a0.y), Vector3(a1.x, gy0, a1.y), Vector3(a1.x, gy1, a1.y), Vector3(a0.x, gy1, a0.y), PAL_GLASS_PALE)
	for sd: float in [-1.0, 1.0]:
		var r0 := _w(sd * (hu - 0.1), v0 + 0.1)
		var r1 := _w(sd * (hu - 0.1), gv)
		_two_sided(Vector3(r0.x, gy0, r0.y), Vector3(r1.x, gy0, r1.y), Vector3(r1.x, gy1, r1.y), Vector3(r0.x, gy1, r0.y), PAL_GLASS_PALE)
	_mode = M_STONE
	_lbox(0.0, gv, hu, 0.04, gy1, gy1 + 0.06, PAL_ALUMINIUM)
	var pu := -hu + 0.1
	while pu <= hu - 0.05:
		_lbox(pu, gv, 0.04, 0.04, gy0, gy1 + 0.06, PAL_ALUMINIUM)
		pu += 3.0
	# On the roof: four tables and two palms.
	for k in 4:
		_bbc_set(-hu + 4.0 + float(k) * (2.0 * hu - 8.0) / 3.0, ZBZ_DEPTH * 0.55, top, Color("#4b3a2e"), Color("#2f6fb0"))
	_bbc_palm(-hu + 1.0, v0 + 1.0, top, 2.0)
	_bbc_palm(hu - 1.0, v0 + 1.0, top, 2.0)
	# The deck before it: timber boards, two rows of dark tables with blue-cushioned benches, palms
	# in barrels along its edge and at the ends, bulbs on posts.
	var dv0 := ZBZ_DEPTH
	var dv1 := ZBZ_DEPTH + ZBZ_DECK_D
	var y := g + 0.25
	_lbox(0.0, (dv0 + dv1) * 0.5, hu + 1.0, ZBZ_DECK_D * 0.5, g - 0.3, y, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
	var tu := -hu + 2.5
	while tu <= hu - 2.0:
		for tv: float in [dv0 + 2.4, dv0 + 5.6]:
			_bbc_set(tu, tv, y, Color("#4b3a2e"), Color("#2f6fb0"))
		tu += 4.4
	var pk := 0
	var pp := -hu + 1.2
	while pp <= hu + 0.5:
		_bbc_palm(pp, dv1 - 0.7, y, 2.2 + 0.25 * float(pk % 3))
		pp += 4.0
		pk += 1
	_bbc_palm(-hu - 0.4, dv0 + 3.2, y, 2.1)
	_bbc_palm(hu + 0.4, dv0 + 3.2, y, 2.4)
	var posts: Array[Vector3] = []
	for fu: float in [-hu + 0.4, 0.0, hu - 0.4]:
		posts.append(_barge_post(fu, dv1 - 0.3, y, 3.1))
	_barge_festoon(posts[0], posts[1], 0.4, 6)
	_barge_festoon(posts[1], posts[2], 0.4, 6)


# --- Płyta Desantu: the beach bars by Most Poniatowskiego -----------------------------------------

## The sand below the Poniatowski bridge's left bank: three beach bars (the inventory's Pomost 511,
## Fala and Grunt i Woda, here POMOST 411, FALKA and WODNIK): each a timber bar hut with a lit
## hatch and its name in neon, a plank deck, tables under parasols and leżaki on the sand, bulbs;
## the first also has a floating dock. Placed by the inventory's pins, snapped to the river's bank.
const PLYTA_BARS := [[Vector2(1344.0, 559.0), "POMOST 411", true], [Vector2(1330.0, 500.0), "FALKA", false],
		[Vector2(1246.0, 357.0), "WODNIK", false]]
const PLYTA_HUT := Color("#5a4333")
const PLYTA_ROOFS := [Color("#d9483b"), Color("#2f6fb0"), Color("#e9b23c")]


func _find_plyta_desantu() -> void:
	var zone: Array = []
	var items: Array = []
	for e: Array in PLYTA_BARS:
		var shore := _bbc_shore(e[0])
		if shore.is_empty():
			continue
		var b: Vector2 = shore[2]
		var a := Vector2(b.y, -b.x)
		var o: Vector2 = shore[0]
		zone.append(PackedVector2Array([o - a * 10.0 - b * 18.0, o + a * 10.0 - b * 18.0, o + a * 10.0 + b * (14.0 if e[2] else 3.0),
				o - a * 10.0 + b * (14.0 if e[2] else 3.0)]))
		items.append([o, a, b, e[1], e[2]])
	_add_site("plyta_desantu", zone)
	if not sites.is_empty() and sites[-1]["key"] == "plyta_desantu":
		sites[-1]["items"] = items


func _build_plyta_desantu(site: Dictionary) -> void:
	var n := 0
	for it: Array in site["items"]:
		_o = it[0]
		_a = it[1]
		_b = it[2]
		_walls.clear()
		_caps.clear()
		_mode = M_STONE
		var word: String = it[3]
		var g := _ground_under(_rect(0.0, -11.0, 9.0, 6.0))
		_g = g
		var roof_col: Color = PLYTA_ROOFS[n % PLYTA_ROOFS.size()]
		n += 1
		# The bar hut: dark timber, a flat roof on an overhang, a lit hatch towards the water with a
		# counter and a flap; a plank deck before it.
		var hv := -14.0
		_prism(_rect(0.0, hv, 2.8, 1.7), g - 0.3, g + 2.9, PLYTA_HUT, Color(0, 0, 0, 0), M_STONE)
		_prism(_rect(0.0, hv, 3.2, 2.1), g + 2.9, g + 3.1, roof_col, roof_col.darkened(0.12), M_STONE, M_STONE)
		_collide(_rect(0.0, hv, 2.8, 1.7))
		var hf := hv + 1.78
		var h0 := _w(-2.0, hf)
		var h1 := _w(2.0, hf)
		var nr := Vector3(_b.x, 0.0, _b.y)
		_mode = M_LAMP
		_quad(Vector3(h0.x, g + 1.05, h0.y), Vector3(h1.x, g + 1.05, h1.y), Vector3(h1.x, g + 2.1, h1.y), Vector3(h0.x, g + 2.1, h0.y), nr, Color(1.0, 0.82, 0.55))
		_mode = M_STONE
		_lbox(0.0, hf + 0.45, 2.2, 0.35, g, g + 1.0, PLYTA_HUT.darkened(0.2), M_STONE, PAL_TIMBER)
		_lbox(0.0, hv + 3.5, 4.6, 1.8, g - 0.2, g + 0.2, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
		for sd: float in [-1.0, 1.0]:
			_lbox(sd * 1.0, hf + 1.4, 0.3, 0.3, g + 0.2, g + 0.8, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
		# Tables under parasols, then leżaki in two rows facing the river.
		for k in 3:
			_bbc_set(-5.0 + 5.0 * float(k), hv + 7.5, g, PAL_TIMBER, BBC_CHAIR if k % 2 == 0 else Color("#2f6fb0"), BULWAR_CANVAS[(n + k) % BULWAR_CANVAS.size()])
		for k in 5:
			_bulwar_lezak(-6.0 + 3.0 * float(k), hv + 10.5, g, BULWAR_CANVAS[(n + k) % BULWAR_CANVAS.size()], 1.0)
		for k in 4:
			_bulwar_lezak(-4.5 + 3.0 * float(k), hv + 12.3, g, BULWAR_CANVAS[(n + k + 2) % BULWAR_CANVAS.size()], 1.0)
		var p0 := _barge_post(-5.2, hv + 5.0, g, 3.0)
		var p1 := _barge_post(5.2, hv + 5.0, g, 3.0)
		var r0 := Vector3(_w(-3.0, hv + 1.7).x, g + 2.9, _w(-3.0, hv + 1.7).y)
		var r1 := Vector3(_w(3.0, hv + 1.7).x, g + 2.9, _w(3.0, hv + 1.7).y)
		_barge_festoon(p0, r0, 0.4, 4)
		_barge_festoon(p1, r1, 0.4, 4)
		# The name in neon on the roof's edge on the camera's side.
		var cd := _bbc_cam_dir()
		var end_face := absf(cd.dot(_a)) > absf(cd.dot(_b))
		var at := _w(signf(cd.dot(_a)) * 3.3, hv) if end_face else _w(0.0, hv + signf(cd.dot(_b)) * 2.2)
		var room := 4.2 if end_face else 6.4
		signs.append([word, Vector3(at.x, g + 3.12, at.y), Vector3(cd.x, 0.0, cd.y), clampf((room - 1.0) / Neon.length_of(word), 0.25, 0.5),
				Neon.colour_for(word, float(n) / 4.0)])
		if it[4]:
			# The floating dock: a timber pontoon out over the water, a bollard at its end.
			var wv := _ground_under(_rect(0.0, 9.0, 1.7, 3.0))
			var dy := wv + 0.55
			_lbox(0.0, 5.0, 1.7, 7.0, wv - 0.4, dy, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
			_lbox(0.0, 11.4, 0.15, 0.15, dy, dy + 0.5, BARGE_POST)
			_bbc_set(0.0, 7.5, dy, PAL_TIMBER, Color("#2f6fb0"), Color("#f4f2ea"))


# --- Phase D (2026-11-19): who sits where on the terraces, decks and barges ----------------------------
# One static plan per builder above, for crowds.gd (kind "bar"): the same layout the builder lays, as
# seat points [point, yaw, height] (a sitter on his chair, facing his table), standing guests and the
# bar staff. Static and from the map data alone (the prebuilt city has no builder at run time).

## The seat heights of the Phase C furniture: a café chair's seat, a bench's cushion, a leżak, a pallet sofa.
const BAR_CHAIR_H := 0.46
const BAR_BENCH_H := 0.44
const BAR_LEZAK_H := 0.28
const BAR_SOFA_H := 0.52


## A seat at local (u, v) of frame `f` ([origin, u axis, v axis]) at height `y`, facing local (du, dv).
static func _bar_seat(f: Array, u: float, v: float, y: float, du: float, dv: float) -> Array:
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var face := a * du + b * dv
	return [(f[0] as Vector2) + a * u + b * v, atan2(-face.x, -face.y), y]


## The lowest ground (`ground` Callable (x, z) -> metres) under local points of the frame.
static func _bar_low(f: Array, pts: Array, ground: Callable) -> float:
	var g := INF
	for l: Vector2 in pts:
		var p: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * l.x + (f[2] as Vector2) * l.y
		g = minf(g, float(ground.call(p.x, p.y)))
	return g if g < INF else 0.0


static func _bar_corners(cu: float, cv: float, hu: float, hv: float) -> Array:
	return [Vector2(cu - hu, cv - hv), Vector2(cu + hu, cv - hv), Vector2(cu + hu, cv + hv), Vector2(cu - hu, cv + hv)]


## The four sitters of a table with two cushioned benches (`_bbc_set`): two on each bench facing the table.
static func _bar_bench_seats(f: Array, u: float, v: float, y: float, out: Array) -> void:
	for du: float in [-0.22, 0.22]:
		out.append(_bar_seat(f, u + du, v - 0.78, y + BAR_BENCH_H, 0.0, 1.0))
		out.append(_bar_seat(f, u + du, v + 0.78, y + BAR_BENCH_H, 0.0, -1.0))


## An empty plan: seats, standing guests, staff (each [point, yaw, height]) and the site's centre.
static func _bar_plan(f: Array, seats: Array, standing: Array, staff: Array) -> Dictionary:
	return {"seats": seats, "standing": standing, "staff": staff, "centre": f[0]}


## Palomka's plan (`_bbc_palomka`): the 13 café sets (a chair each side of the table), guests at the
## counter, one barman behind it. Frame: the pavilion's box, v towards the river.
static func palomka_plan(data: Dictionary, ground: Callable) -> Dictionary:
	var q := PackedVector2Array()
	for l in data.get("landmarks", []):
		if l["name"] == "Pawilon Tańca":
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				q.append(Vector2(flat[i], flat[i + 1]))
			break
	if q.size() < 3:
		return {}
	var bf := _barge_frame(q)
	if bf.is_empty():
		return {}
	var a: Vector2 = bf[1]
	var b: Vector2 = bf[2]
	if b.dot(BULWAR_RIVER) < 0.0:
		a = -a
		b = -b
	var f: Array = [bf[0], a, b]
	var hu: float = bf[3]
	var hv: float = bf[4]
	var tg := _bar_low(f, _bar_corners(0.0, 0.0, hu, hv), ground)
	for c: Vector2 in [Vector2(-hu - 8.0, -hv + 1.0), Vector2(-hu - 0.4, -hv + 1.0), Vector2(-hu - 0.4, hv + 6.0),
			Vector2(-hu - 8.0, hv + 6.0), Vector2(-hu + 12.0, hv + 0.4), Vector2(-hu + 12.0, hv + 6.0)]:
		var p: Vector2 = (f[0] as Vector2) + a * c.x + b * c.y
		tg = maxf(tg, float(ground.call(p.x, p.y)))
	var y := tg + 0.3
	var seats: Array = []
	var sets: Array[Vector2] = []
	for cu: float in [-hu - 2.2, -hu - 4.7, -hu - 7.0]:
		for cv: float in [-5.0, 0.0, 5.0]:
			if cv == 0.0 and cu > -hu - 3.0:
				continue
			sets.append(Vector2(cu, cv))
	for k in 5:
		sets.append(Vector2(-hu + 1.5 + 2.3 * float(k), hv + 3.0))
	for st: Vector2 in sets:
		seats.append(_bar_seat(f, st.x, st.y - 0.75, y + BAR_CHAIR_H, 0.0, 1.0))
		seats.append(_bar_seat(f, st.x, st.y + 0.75, y + BAR_CHAIR_H, 0.0, -1.0))
	var standing: Array = [_bar_seat(f, -hu - 6.4, hv + 3.7, y, 0.0, 1.0), _bar_seat(f, -hu - 4.6, hv + 3.7, y, 0.0, 1.0)]
	var staff: Array = [_bar_seat(f, -hu - 5.5, hv + 4.8, y, 0.0, -1.0)]
	return _bar_plan(f, seats, standing, staff)


## Zachodni Brzeżek's plan (`_build_zachodni_brzezek`): the deck's tables with their benches, the four
## tables of the roof terrace, a waiter on the deck. Frame: the club's river face.
static func zachodni_plan(data: Dictionary, ground: Callable) -> Dictionary:
	var q := PackedVector2Array()
	for l in data.get("landmarks", []):
		if l["name"] == ZBZ_NAME:
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				q.append(Vector2(flat[i], flat[i + 1]))
			break
	if q.size() < 3:
		return {}
	var best := -1
	var score := -INF
	var cw := Geometry2D.is_polygon_clockwise(q)
	var outs: Array[Vector2] = []
	for i in q.size():
		var p0 := q[i]
		var p1 := q[(i + 1) % q.size()]
		var e := (p1 - p0).normalized()
		var n := Vector2(e.y, -e.x)
		outs.append(-n if cw else n)
		if p0.distance_to(p1) < 15.0:
			continue
		var sc := outs[i].dot(ZBZ_RIVER)
		if sc > score:
			score = sc
			best = i
	if best < 0:
		return {}
	var p0 := q[best]
	var p1 := q[(best + 1) % q.size()]
	var b := outs[best]
	var a := Vector2(b.y, -b.x)
	var hu := p0.distance_to(p1) * 0.5 - 0.3
	var f: Array = [(p0 + p1) * 0.5, a, b]
	var g := _bar_low(f, _bar_corners(0.0, ZBZ_DEPTH * 0.5 + 0.0, hu, ZBZ_DEPTH * 0.5 + 3.0), ground)
	var seats: Array = []
	var y := g + 0.25
	var tu := -hu + 2.5
	while tu <= hu - 2.0:
		for tv: float in [ZBZ_DEPTH + 2.4, ZBZ_DEPTH + 5.6]:
			_bar_bench_seats(f, tu, tv, y, seats)
		tu += 4.4
	for k in 4:
		_bar_bench_seats(f, -hu + 4.0 + float(k) * (2.0 * hu - 8.0) / 3.0, ZBZ_DEPTH * 0.55, g + ZBZ_H, seats)
	var standing: Array = [_bar_seat(f, -hu * 0.4, ZBZ_DEPTH + 1.0, y, 0.0, -1.0), _bar_seat(f, hu * 0.3, ZBZ_DEPTH + 1.0, y, 0.0, -1.0)]
	var staff: Array = [_bar_seat(f, 0.0, ZBZ_DEPTH + 0.8, y, 0.0, 1.0)]
	return _bar_plan(f, seats, standing, staff)


## One bar barge's plan (`_build_bbc_barge`, `_find_bbc_barges`): the barge's frame from the bank, its
## tables' benches, leżaki, pallet sofas, guests at the counter and the barmen behind it. `shore` is a
## Callable (x, z) -> metres to the shore (invalid: the +v side is the bank's).
static func bbc_barge_plan(key: String, ring: PackedVector2Array, ground: Callable, shore: Callable) -> Dictionary:
	var sty: Dictionary = BBC_BARGES[key]
	var sh := bbc_shore_in(ring, sty["at"])
	if sh.is_empty():
		return {}
	var t: Vector2 = sh[1]
	var nrm: Vector2 = sh[2]
	var hu: float = float(sty["len"]) * 0.5
	var hv: float = float(sty["wid"]) * 0.5
	var a := t if t.dot(Vector2(0.665, 0.747)) >= 0.0 else -t
	var b := Vector2(-a.y, a.x)
	var c: Vector2 = (sh[0] as Vector2) + nrm * (hv + 1.5)
	var f: Array = [c, a, b]
	var g := _bar_low(f, [Vector2(0.0, 0.0), Vector2(-hu, -hv), Vector2(hu, -hv), Vector2(hu, hv), Vector2(-hu, hv)], ground)
	var deck := g + BARGE_FREEBOARD
	var s := 1.0
	if shore.is_valid():
		var plus := 0.0
		var minus := 0.0
		for u: float in [-hu * 0.5, 0.0, hu * 0.5]:
			var p := c + a * u + b * (hv + 4.0)
			var m := c + a * u - b * (hv + 4.0)
			plus += float(shore.call(p.x, p.y))
			minus += float(shore.call(m.x, m.y))
		s = 1.0 if plus <= minus else -1.0
	var y := deck + (0.12 if sty.get("sand", false) else 0.0)
	var r := minf(1.6, hv * 0.4)
	var hs: Vector2 = sty["hall"]
	var h0 := maxf(-hu + 2.0 * hu * hs.x, -hu + r + 0.2)
	var h1 := minf(-hu + 2.0 * hu * hs.y, hu - r - 0.2)
	var hh := hv * 0.38
	var uc := (h0 + h1) * 0.5
	var hhu := (h1 - h0) * 0.5
	var left := Vector2(-hu + r + 0.8, h0 - 0.6)
	var right := Vector2(h1 + 0.6, hu - r - 0.8)
	var longer := left if left.y - left.x >= right.y - right.x else right
	var gu := (longer.x + longer.y) * 0.5 if longer.y - longer.x >= 2.5 else hu * 0.3
	var w_max := hv - 0.5
	var w_min := -(hv - 0.5 - 2.0 * hh - 0.6)
	var w1 := w_max - 1.7
	var rows: Array = [w1]
	if w1 - 3.1 - 0.95 >= w_min:
		rows.append(w1 - 3.1)
	var lez: bool = sty.get("lez", false)
	var pallets: bool = sty.get("pallets", false)
	var seats: Array = []
	var u := -hu + r + 1.6
	var ustop := hu - r - 1.6
	if sty.get("stages", false):
		u += 3.5
		ustop -= 3.5
	var k := 0
	while u <= ustop:
		for wr: float in rows:
			if absf(u - gu) < 1.7 and wr == rows[0]:
				continue
			var v := s * wr
			var odd := (k + rows.find(wr)) % 2 == 1
			if lez and odd:
				for du: float in [-0.45, 0.45]:
					seats.append(_bar_seat(f, u + du, v, y + BAR_LEZAK_H, 0.0, -s))
			elif pallets and odd:
				for du: float in [-0.4, 0.4]:
					seats.append(_bar_seat(f, u + du, v + s * 0.1, y + BAR_SOFA_H, 0.0, s))
			else:
				_bar_bench_seats(f, u, v, y, seats)
		u += 3.6
		k += 1
	var cv := -s * (hv - 0.5 - 2.0 * hh) + s * 0.45
	var cw := minf(hhu - 0.6, 3.5)
	var standing: Array = []
	for du: float in [-cw * 0.6, cw * 0.1, cw * 0.7]:
		standing.append(_bar_seat(f, uc + du, cv + s * 1.0, y, 0.0, -s))
	var staff: Array = [_bar_seat(f, uc - cw * 0.3, cv - s * 0.05, y, 0.0, s), _bar_seat(f, uc + cw * 0.4, cv - s * 0.05, y, 0.0, s)]
	return _bar_plan(f, seats, standing, staff)


## The three beach bars of Płyta Desantu (`_find_plyta_desantu`, `_build_plyta_desantu`): [plan, ...], one
## each, leżaki facing the river, the tables' benches, the hatch's barman, and the first one's dock.
static func plyta_plans(ring: PackedVector2Array, ground: Callable) -> Array:
	var out: Array = []
	for e: Array in PLYTA_BARS:
		var sh := bbc_shore_in(ring, e[0])
		if sh.is_empty():
			continue
		var b: Vector2 = sh[2]
		var f: Array = [sh[0], Vector2(b.y, -b.x), b]
		var g := _bar_low(f, _bar_corners(0.0, -11.0, 9.0, 6.0), ground)
		var seats: Array = []
		var hv := -14.0
		var hf := hv + 1.78
		for k in 3:
			_bar_bench_seats(f, -5.0 + 5.0 * float(k), hv + 7.5, g, seats)
		for k in 5:
			seats.append(_bar_seat(f, -6.0 + 3.0 * float(k), hv + 10.5, g + BAR_LEZAK_H, 0.0, 1.0))
		for k in 4:
			seats.append(_bar_seat(f, -4.5 + 3.0 * float(k), hv + 12.3, g + BAR_LEZAK_H, 0.0, 1.0))
		if e[2]:
			var wv := _bar_low(f, _bar_corners(0.0, 9.0, 1.7, 3.0), ground)
			_bar_bench_seats(f, 0.0, 7.5, wv + 0.55, seats)
		var standing: Array = [_bar_seat(f, -1.0, hf + 1.6, g, 0.0, -1.0), _bar_seat(f, 1.2, hf + 1.7, g, 0.0, -1.0)]
		var staff: Array = [_bar_seat(f, 0.0, hf + 0.3, g, 0.0, 1.0)]
		var plan := _bar_plan(f, seats, standing, staff)
		plan["id"] = "plyta_%d" % out.size()
		out.append(plan)
	return out


## Every terrace, deck and barge plan of the boulevards, by site id: {"palomka", "zachodni_brzezek",
## "barka_*", "plyta_0..2"} -> {"seats", "standing", "staff", "centre"}. `shore` may be an invalid Callable.
static func bulwar_bar_plans(data: Dictionary, ground: Callable, shore: Callable) -> Dictionary:
	var out := {}
	var p := palomka_plan(data, ground)
	if not p.is_empty():
		out["palomka"] = p
	var z := zachodni_plan(data, ground)
	if not z.is_empty():
		out["zachodni_brzezek"] = z
	var ring := bbc_river_of(data)
	if ring.size() >= 8:
		for key: String in BBC_BARGES:
			var bp := bbc_barge_plan(key, ring, ground, shore)
			if not bp.is_empty():
				out[key] = bp
		for pp: Dictionary in plyta_plans(ring, ground):
			out[str(pp["id"])] = pp
	return out
