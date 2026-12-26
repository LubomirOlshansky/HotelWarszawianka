extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the skyline's towers (TOWERS,
## Varso, Varso Place, the Rondo Daszyńskiego towers, Centrum LIM), Wola's office blocks, Arkadia
## and the north. Moved as it was from the one big file. landmarks.gd is the class the game makes;
## every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd,
## then the areas in the order of landmarks.gd's `extends` chain), so code here may use this file,
## common.gd and the facade kit, never another area: a helper two areas need goes to common.gd.


# --- Varso Tower ------------------------------------------------------------------------------

## Rebuilt 2026-11-15 from photos (refs/varso: seven Commons photos and F's seven in top-50 T01;
## spec docs/landmarks/specs/varso.md). The mapped parts give the massing: a parallelogram plan
## in three slabs stepping 177 / 205 / 230 m from Chmielna to the tracks, the 230 m top an L that
## wraps the sky garden on the 205 m roof, silver-grey piers at the steps rising past the roofs,
## and the crown strips (193-234 m) round the L's outer edges. Built over them: deep blue glass in
## a proud grey frame (a post every ~4.6 m, a transom every two storeys, 8.3 m, over the 12 m
## lobby), the crown's silver louvre bands with a glass band between, the glass parapets, the lit
## observation box at the far end of the top, the lobby's warm glass under its dark canopy, and the
## spire: a lattice mast from the crown with four round dish platforms, a pole to 310 m with its
## ring and lamp, floodlit white at night (the platforms glow).
const VARSO_GLASS := Color("#435f6b")
const VARSO_FRAME := Color("#2b3033")
const VARSO_PIER := Color("#6b6763")
const VARSO_LOUVRE := Color("#a9aca9")
const VARSO_ROOF := Color("#5d6369")
const VARSO_LOBBY_ROOF := Color("#cdc9c2")
const VARSO_STEEL := Color("#b9c0c8")
const VARSO_DISH := Color("#dfe4e9")
const VARSO_LOBBY := 12.0
const VARSO_STOREY2 := 12.45    # the frame's transom: every three storeys
const VARSO_BAY := 7.2         # the frame's posts
const VARSO_SPIRE_TOP := 310.0


func _build_varso(site: Dictionary) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	var g := _g
	var spire := Vector2.INF
	var spire_h := 0.0
	var parts := _parts_in(zone, func(_b: Dictionary) -> bool: return true)
	var glass: Array[Dictionary] = []   # {"p": ring, "y0", "y1"} the blue curtain-wall masses
	var piers: Array[Dictionary] = []
	var crowns: Array[Dictionary] = []
	var low: Array[Dictionary] = []      # the lobby and the parapets
	for b in parts:
		var poly := _pts(b["p"])
		var lo := poly[0]
		var hi := poly[0]
		for q in poly:
			lo = lo.min(q)
			hi = hi.max(q)
		var h := float(b["h"])
		var mh := float(b["mh"])
		if (hi - lo).length() < 8.0 and h >= 230.0:
			# A piece of the spire or one of its rings: the tallest one marks where it stands.
			if h > spire_h:
				spire_h = h
				spire = _centre(poly)
			continue
		if h < 3.0:
			continue
		var ring := _varso_clean(poly)
		var item := {"p": ring, "y0": g + mh, "y1": g + h}
		if str(b["c"]).to_lower() == "#3f4140" and mh < 0.5 and h > 100.0:
			piers.append(item)
		elif mh >= 190.0 and mh < 200.0:
			crowns.append(item)
		elif h - mh > 20.0 and h > 100.0:
			# The small mapped slabs inside the facade (4 by 7 m) stay glass with no frame of their own.
			item["framed"] = _area(ring) > 80.0
			glass.append(item)
		else:
			low.append(item)
		if mh < 0.5 and h > 30.0:
			_collide(poly)
	# The piers first (drawn first, their faces win where a slab's wall shares the plane).
	for p: Dictionary in piers:
		_prism(p["p"], p["y0"] - 0.4, p["y1"], VARSO_PIER, VARSO_PIER.darkened(0.15), M_STONE, M_STONE)
		_varso_pier_light(p["p"], _centre(zone), p["y0"], p["y1"])
	# The crown strips: inside the slabs' outline, so only their screen over the top roof shows
	# (the louvre bands on the faces under it are the frame's, `_varso_crown_face`).
	var roof_top := 0.0
	for m: Dictionary in glass:
		roof_top = maxf(roof_top, float(m["y1"]))
	for c: Dictionary in crowns:
		var top: float = c["y1"]
		if top - roof_top > 0.5:
			_prism(c["p"], roof_top - 0.3, top, VARSO_LOUVRE, VARSO_LOUVRE.darkened(0.12), M_STONE, M_STONE)
			_mullions(c["p"], roof_top, top - 0.3, 1.2, 0.03, VARSO_LOUVRE.darkened(0.28))
	# The glass masses and their frame.
	for m: Dictionary in glass:
		_prism(m["p"], float(m["y0"]) - (0.4 if float(m["y0"]) - g < 0.5 else 0.0), m["y1"], VARSO_GLASS, VARSO_ROOF, kit_glass_mode(GlassProfiles.VARSO_SHAFT), M_STONE)
	for m: Dictionary in glass:
		if m["framed"]:
			_varso_frame(m, glass, crowns)
	_varso_edge_lights(glass, piers, g)
	# The lobby (warm glass under a dark canopy) and the glass parapets on the roofs.
	for l: Dictionary in low:
		var y0: float = l["y0"]
		var y1: float = l["y1"]
		if y0 - g < 0.5 and y1 - g > 8.0:
			_prism(l["p"], y0 - 0.4, y1, VARSO_GLASS.lightened(0.15), VARSO_LOBBY_ROOF, M_PAVILION, M_STONE)
			kit_ledge_ring(l["p"], y1 - 0.5, 0.7, PAL_IRON, 1.4)
		elif y0 - g < 0.5:
			_prism(l["p"], y0 - 0.4, y1, PAL_DARK_STEEL, PAL_DARK_STEEL.darkened(0.1), M_STONE, M_STONE)
		else:
			_prism(l["p"], y0, y1, VARSO_GLASS.lightened(0.3), VARSO_ROOF if y0 - g > 20.0 else VARSO_LOBBY_ROOF, M_STONE, M_STONE)
		if y1 - g > 8.0 and y0 - g < 20.0:
			# The lobby's folded metal roof (orthophoto): pale ribs a metre apart along Chmielna.
			_varso_lines(kit_ccw(l["p"]), y1 + 0.03, Vector2(0.94, -0.34), 1.1, 0.3, VARSO_LOBBY_ROOF.darkened(0.2))
	# Krajobraz K3: the sky garden on the 205 m roof, round the 230 m top (varso_place.md G1-G4).
	for b in parts:
		if float(b["mh"]) < 0.5 and absf(float(b["h"]) - VARSO_GARDEN_H) < 0.5:
			for piece in _varso_open_roof(b, parts):
				_varso_garden(piece, g + VARSO_GARDEN_H, VARSO_GARDEN)
	_varso_tower_roofs(parts, g)
	if spire == Vector2.INF:
		return
	_varso_deck(spire, glass, g)
	_varso_spire(spire, g)


## The tower's two other roofs (orthophoto): pale slabs with dark planter benches and a rail on the
## 177 m terrace, the window-cleaning cradle and plant on the 230 m top.
func _varso_tower_roofs(parts: Array[Dictionary], g: float) -> void:
	var keep := _no_roof
	_no_roof = true
	for b in parts:
		var h := float(b["h"])
		if (h != 177.0 and h != 230.0) or absf(_area(_pts(b["p"]))) < 200.0:
			continue
		var ring := _varso_clean(kit_ccw(_pts(b["p"])))
		for deck in Geometry2D.offset_polygon(ring, -0.6, Geometry2D.JOIN_MITER):
			if not Geometry2D.is_polygon_clockwise(deck):
				_mode = M_STONE
				_cap(deck, g + h + 0.1, VARSO_SLAB)
		var i := _edge_facing(ring, Vector2(-0.35, -0.94) if h < 200.0 else Vector2(0.35, 0.94), 22.0)
		if i < 0:
			continue
		var w := kit_front_out(ring[i], ring[(i + 1) % ring.size()], _out(ring, ring[i], ring[(i + 1) % ring.size()]))
		for k in 4:
			var u := w * (0.18 + 0.2 * k)
			_kbox(u - 1.7, u + 1.7, -5.2, -3.4, g + h, g + h + 0.7, VARSO_FRAME.lightened(0.12) if h < 200.0 or k % 2 == 0 else VARSO_WHITE)
			if h < 200.0:
				_varso_bed(kit_ccw(PackedVector2Array([_w(u - 1.4, -4.9), _w(u + 1.4, -4.9), _w(u + 1.4, -3.7), _w(u - 1.4, -3.7)])), g + h + 0.4, true)
				kit_front_out(ring[i], ring[(i + 1) % ring.size()], _out(ring, ring[i], ring[(i + 1) % ring.size()]))
	_no_roof = keep


## A mapped outline without its small notches (Visvalingam: a corner whose triangle with its
## neighbours is under 3 m² goes), so the glass reads as the photos' clean planes and the frame
## runs straight along them.
func _varso_clean(poly: PackedVector2Array) -> PackedVector2Array:
	var pts := poly.duplicate()
	while pts.size() > 4:
		var best := -1
		var least := 3.0
		for i in pts.size():
			var a := pts[(i + pts.size() - 1) % pts.size()]
			var b := pts[i]
			var c := pts[(i + 1) % pts.size()]
			var area := absf((b - a).cross(c - a)) * 0.5
			if area < least:
				least = area
				best = i
		if best < 0:
			break
		pts.remove_at(best)
	return pts


## The grey frame over one glass mass: a post every ~VARSO_BAY m and at each corner, a transom
## every two storeys over the lobby, on every face (and every stretch of height) no other part of
## the tower stands in front of.
func _varso_frame(m: Dictionary, all: Array[Dictionary], crowns: Array[Dictionary]) -> void:
	var ring: PackedVector2Array = m["p"]
	var y0: float = m["y0"]
	var y1: float = m["y1"]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 2.0:
			continue
		var out := _out(ring, a, b)
		# The heights of this face something else covers: a slab in front of it, or a crown strip
		# on it (the strips hug the outline just inside it), which dresses that stretch instead.
		var probe := (a + b) * 0.5 + out * 0.6
		var inner: Array[Vector2] = []
		for t: float in [0.25, 0.5, 0.75]:
			for depth: float in [0.3, 0.6, 1.0, 1.6]:
				inner.append(a.lerp(b, t) - out * depth)
		var spans: Array[Vector2] = [Vector2(y0, y1)]
		var crowned: Array[Vector2] = []
		for o: Dictionary in all + crowns:
			if o == m:
				continue
			var c0: float = o["y0"]
			var c1: float = o["y1"]
			if not Geometry2D.is_point_in_polygon(probe, o["p"]):
				if not crowns.has(o) or not inner.any(func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, o["p"])):
					continue
				if minf(c1, y1) - maxf(c0, y0) > 0.5:
					crowned.append(Vector2(maxf(c0, y0), minf(c1, y1)))
			var next: Array[Vector2] = []
			for s in spans:
				if c1 <= s.x or c0 >= s.y:
					next.append(s)
					continue
				if c0 > s.x:
					next.append(Vector2(s.x, c0))
				if c1 < s.y:
					next.append(Vector2(c1, s.y))
			spans = next
		# The west face under the 230 m top wears the same bands beside the mast (F's aerial from the
		# west); the map has no crown strip behind it.
		var bands := maxf(_g + 193.0, y0)
		var behind := (a + b) * 0.5 - out * 1.0
		var tall := all.any(func(o: Dictionary) -> bool:
				return float(o["y1"]) - _g > 220.0 and Geometry2D.is_point_in_polygon(behind, o["p"]))
		if crowned.is_empty() and tall and y1 > bands and out.dot(Vector2(-0.78, 0.62)) > 0.9:
			crowned.append(Vector2(bands, y1))
			var under: Array[Vector2] = []
			for s in spans:
				if s.x < bands:
					under.append(Vector2(s.x, minf(s.y, bands)))
			spans = under
		var d := (b - a) / length
		if Vector2(-d.y, d.x).dot(out) > 0.0:
			kit_front(a, b)
		else:
			kit_front(b, a)
		var n := maxi(1, roundi(length / VARSO_BAY))
		var keep := _mode
		_mode = M_STONE
		for s in spans:
			if s.y - s.x < 2.0:
				continue
			for k in n:
				_varso_post(length * float(k) / float(n), s.x, s.y)
			var y := _g + VARSO_LOBBY
			while y < s.y - 1.0:
				if y > s.x + 0.5:
					_varso_transom(length, y)
				y += VARSO_STOREY2
		for c in crowned:
			_varso_crown_face(length, c.x, c.y)
		_mode = keep


## One post of the frame at u on the current front: its face 0.34 m out, 0.8 m wide, and its
## two sides (no back, no top: the glass and the transoms close it).
func _varso_post(u: float, y0: float, y1: float) -> void:
	_wall(_w(u - 0.4, 0.34), _w(u + 0.4, 0.34), y0, y1, _b, VARSO_FRAME)
	_wall(_w(u - 0.4, -0.02), _w(u - 0.4, 0.34), y0, y1, -_a, VARSO_FRAME.darkened(0.12))
	_wall(_w(u + 0.4, 0.34), _w(u + 0.4, -0.02), y0, y1, _a, VARSO_FRAME.darkened(0.12))


## A transom of the frame across the current front at height y: its face 0.26 m out and 0.8 m
## tall (no top: two slabs' ends in one plane would give two tops in one place).
func _varso_transom(length: float, y: float) -> void:
	_wall(_w(0.0, 0.26), _w(length, 0.26), y - 0.4, y + 0.4, _b, VARSO_FRAME)


## The crown on the current front between y0 and y1 (absolute): the photos' silver louvre bands
## (193-204 m and 213.5 m to the top) as plates 0.12 m out with a rib every 1.2 m, the glass band
## between them left to the slab's own glass.
func _varso_crown_face(length: float, y0: float, y1: float) -> void:
	for band: Vector2 in [Vector2(_g + 193.0, _g + 204.0), Vector2(_g + 213.5, _g + 240.0)]:
		var b0 := maxf(band.x, y0)
		var b1 := minf(band.y, y1)
		if b1 - b0 < 0.5:
			continue
		_wall(_w(0.0, 0.12), _w(length, 0.12), b0, b1, _b, VARSO_LOUVRE)
		var n := maxi(1, roundi(length / 1.2))
		for k in range(1, n):
			var u := length * float(k) / float(n)
			_wall(_w(u - 0.07, 0.16), _w(u + 0.07, 0.16), b0 + 0.3, b1 - 0.3, _b, VARSO_LOUVRE.darkened(0.28))
		# The plate's ends and top.
		_wall(_w(0.0, -0.02), _w(0.0, 0.12), b0, b1, -_a, VARSO_LOUVRE.darkened(0.1))
		_wall(_w(length, 0.12), _w(length, -0.02), b0, b1, _a, VARSO_LOUVRE.darkened(0.1))


## The piers carry vertical red LED lines at night (F's night photos 2026-11-28): a thin strip
## (0.42 m half-width, M_LAMP + 0.75: grey pier metal by day, glowing crisp red at night) centred
## on the pier's outer end, standing 0.08 m proud.
func _varso_pier_light(ring: PackedVector2Array, mid: Vector2, y0: float, y1: float) -> void:
	var best := -1
	var far := -1.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) > 2.5:
			continue
		var d := ((a + b) * 0.5).distance_to(mid)
		if d > far:
			far = d
			best = i
	if best < 0:
		return
	var a := ring[best]
	var b := ring[(best + 1) % ring.size()]
	var out := _out(ring, a, b)
	var c := (a + b) * 0.5
	var along := (b - a).normalized()
	var hw := minf(a.distance_to(b) * 0.48, 0.42)
	var keep := _mode
	_mode = M_LAMP + 0.75
	_wall(c - along * hw + out * 0.08, c + along * hw + out * 0.08, y0 + 3.0, y1 - 0.3, out, VARSO_PIER)
	_mode = keep


## Thin vertical red LED strips on Varso's main outer corner edges (F's night photos 2026-11-28):
## finds the convex-hull corners of the framed glass slabs that stand away from the piers, and runs
## a two-face V-angle M_LAMP + 0.75 strip (VARSO_FRAME grey by day, bright red at night; 0.55 m
## per wing, 0.44 m out along the bisector, clearing `_varso_post` at 0.34 m) from the lobby roof
## to each slab's top so the red edge lines read full height from every compass side at night while
## keeping Varso's grey daytime look unchanged.
func _varso_edge_lights(glass: Array[Dictionary], piers: Array[Dictionary], g: float) -> void:
	var pier_pts: Array[Vector2] = []
	for p: Dictionary in piers:
		for q in (p["p"] as PackedVector2Array):
			pier_pts.append(q)
	var corners: Array[Dictionary] = []
	for m: Dictionary in glass:
		if not m.get("framed", false):
			continue
		var hull := Geometry2D.convex_hull(m["p"])
		var n := hull.size()
		if n < 3:
			continue
		var mid := _centre(hull)
		for i in n:
			var prev := hull[(i - 1 + n) % n]
			var curr := hull[i]
			var next := hull[(i + 1) % n]
			var e1 := (curr - prev).normalized()
			var e2 := (curr - next).normalized()
			if e1.dot(e2) < -0.75:
				continue
			var out := (e1 + e2).normalized()
			if out.dot(curr - mid) < 0.0:
				out = -out
			var near_pier := false
			for pp in pier_pts:
				if curr.distance_to(pp) < 4.5:
					near_pier = true
					break
			if near_pier:
				continue
			var merged := false
			for c: Dictionary in corners:
				if (c["p"] as Vector2).distance_to(curr) < 5.0:
					if float(m["y1"]) > float(c["y1"]):
						c["p"] = curr
						c["o"] = out
						c["e1"] = -e1
						c["e2"] = -e2
						c["y1"] = float(m["y1"])
					merged = true
					break
			if not merged:
				corners.append({"p": curr, "o": out, "e1": -e1, "e2": -e2, "y1": float(m["y1"])})
	var keep := _mode
	_mode = M_LAMP + 0.75
	for c: Dictionary in corners:
		var p: Vector2 = c["p"]
		var o: Vector2 = c["o"]
		var d1: Vector2 = c["e1"]
		var d2: Vector2 = c["e2"]
		var spine := p + o * 0.44
		var p1 := spine + d1 * 0.55
		var p2 := spine + d2 * 0.55
		var n1 := Vector2(-d1.y, d1.x)
		if n1.dot(o) < 0.0:
			n1 = -n1
		var n2 := Vector2(-d2.y, d2.x)
		if n2.dot(o) < 0.0:
			n2 = -n2
		var y0 := g + VARSO_LOBBY
		var y1 := float(c["y1"]) - 0.3
		_wall(p1, spine, y0, y1, n1, VARSO_FRAME)
		_wall(spine, p2, y0, y1, n2, VARSO_FRAME)
	_mode = keep


## The observation box at the far end of the top from the spire (F's photos: a glass room at the
## crown, lit cool at night): 5 by 5 m on the 230 m roof, 6 m tall, a dark lid.
func _varso_deck(spire: Vector2, glass: Array[Dictionary], g: float) -> void:
	var top: Dictionary = {}
	for m: Dictionary in glass:
		if top.is_empty() or float(m["y1"]) > float(top["y1"]):
			top = m
	if top.is_empty():
		return
	var ring: PackedVector2Array = top["p"]
	var far := 0
	for i in ring.size():
		if ring[i].distance_to(spire) > ring[far].distance_to(spire):
			far = i
	var p := ring[far]
	var e1 := (ring[(far + 1) % ring.size()] - p).normalized()
	var e2 := (ring[(far + ring.size() - 1) % ring.size()] - p).normalized()
	var box := PackedVector2Array([p + e1 * 1.2 + e2 * 1.2, p + e1 * 6.2 + e2 * 1.2, p + e1 * 6.2 + e2 * 6.2, p + e1 * 1.2 + e2 * 6.2])
	var y: float = top["y1"]
	_prism(box, y, y + 6.0, VARSO_GLASS.lightened(0.35), Color(0, 0, 0, 0), M_PAVILION + 0.5)
	_prism(_ring_out(box, 0.15), y + 6.0, y + 6.5, PAL_IRON, PAL_IRON, M_STONE, M_STONE)


## The spire (photos 2, 4, 7 and F's night shot): a square lattice mast from the crown to 274 m,
## its four legs and a zigzag brace on each face, round dish platforms at the mapped rings (240,
## 250, 260, 274 m) that glow white at night, a pole on to the top with a small ring at 294 m, the
## red aviation lamp.
func _varso_spire(at: Vector2, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var foot := g + 228.0
	var head := g + 274.0
	var corners := func(y: float) -> Array:
		var r := lerpf(1.5, 0.95, (y - foot) / (head - foot))
		var out := []
		for k in 4:
			var q := at + Vector2.from_angle(TAU * k / 4.0 + PI * 0.25) * r * 1.41
			out.append(Vector3(q.x, y, q.y))
		return out
	var lo: Array = corners.call(foot)
	var hi: Array = corners.call(head)
	# Legs, zigzag braces and upper pole use M_LAMP + 0.75 in VARSO_STEEL: plain steel grey by day,
	# glowing red at night between the warm-white dish rings (F's night photos 2026-11-28).
	for k in 4:
		_beam(lo[k], hi[k], 0.4, VARSO_STEEL, true, M_LAMP + 0.75)
	var panels := 11
	for j in panels:
		var ya := lerpf(foot, head, float(j) / panels)
		var yb := lerpf(foot, head, float(j + 1) / panels)
		var ca: Array = corners.call(ya)
		var cb: Array = corners.call(yb)
		for k in 4:
			var k2 := (k + 1) % 4
			if j % 2 == 0:
				_beam(ca[k], cb[k2], 0.2, VARSO_STEEL, true, M_LAMP + 0.75)
			else:
				_beam(ca[k2], cb[k], 0.2, VARSO_STEEL, true, M_LAMP + 0.75)
	for h: float in [240.0, 250.0, 260.0, 274.0]:
		var dish := _circle(at, 3.0 if h < 270.0 else 2.6, 12)
		_prism(dish, g + h - 0.7, g + h, VARSO_DISH, VARSO_DISH.darkened(0.08), M_LAMP, M_LAMP)
		_soffit(dish, g + h - 0.7, VARSO_DISH.darkened(0.25))
	_mode = M_LAMP + 0.75
	_frustum(_circle(at, 0.45, 8), head, _circle(at, 0.2, 8), g + VARSO_SPIRE_TOP - 4.0, VARSO_STEEL)
	_prism(_circle(at, 1.1, 10), g + 293.5, g + 294.0, VARSO_DISH, VARSO_DISH, M_LAMP, M_STONE)
	_prism(_square(at, 0.34), g + VARSO_SPIRE_TOP - 4.0, g + VARSO_SPIRE_TOP - 1.2, Color("#ff3b30"), Color("#ff6a5c"), M_LAMP, M_LAMP)
	# The dusk loop: the aviation light on the spire's very top.
	_red_lamp(_square(at, 0.28), g + VARSO_SPIRE_TOP - 1.2, g + VARSO_SPIRE_TOP)
	_mode = keep


# --- Varso Place (Krajobraz K3, docs/landmarks/specs/varso_place.md) -----------------------------

## Chmielna 69-73: the planting is RS Architektura Krajobrazu's (ZinCo: ~4,000 m² of green on the
## garage slabs and the roofs). The sky garden is on the tower's 205 m roof (16 hawthorns up to
## 6 m, perennials, dwarf pines, timber benches; HB Reavis, 2021); Varso 2 has green terraces and
## Varso 1 a roof terrace; a 60 t glacial erratic from the dig stands by the tower's entrance.
## The tower's garden is built with the tower (its card); the rest is the site `varso_place`, a
## 0.2 m zone at the erratic (nothing stands there) with a box over the three buildings, so Varso
## I and II stay the map's own extrusions and a sector that holds any of it builds it.
const VARSO_GARDEN_H := 205.0
const VARSO_BOX := Rect2(-1822.0, 530.0, 236.0, 178.0)
const VARSO_ROCK_AT := Vector2(-1600.5, 541.5)
const VARSO_SIGN_AT := Vector2(-1597.5, 553.5)
const VARSO_SIGN_ALONG := Vector2(0.35, 0.94)   # parallel to Al. Jana Pawła II, the letters face it

const VARSO_PINE := Color("#3d5b3b")
const VARSO_BEDS: Array[Color] = [Color("#7b8c4e"), Color("#6c8f4f"), Color("#8a8a58")]  # perennials, lawn, grasses

const VARSO_GRANITE := Color("#8e8a82")

const VARSO_RAIL := Color("#c9dcdc")
const VARSO_ROCK := Color("#867f74")
const VARSO_SIGN := Color(0.97, 0.94, 0.86)
## Each roof's planting: trees (at most), their height and crown radius, dwarf pines, benches,
## whether the edge has planters (the terrace kind) or one big bed (the garden kind).
const VARSO_GARDEN := {"trees": 16, "h": 5.8, "r": 2.0, "pines": 10, "benches": 4, "step": 4.6}


func _find_varso_place() -> void:
	if _landmark("Varso I").size() < 3 or _landmark("Varso II").size() < 3:
		return
	_add_site("varso_place", [_landmark("Varso I"), _landmark("Varso II")])
	sites[-1]["box"] = VARSO_BOX


## The plaza's sign and the erratic (P1, P2), then the roof terraces on Varso 1 and 2 (T1-T3). No
## card: off the picking grid, a tap on the roofs finds what it found before.
func _build_varso_place(_site: Dictionary) -> void:
	_id = 0
	_varso_wings()
	_varso_hedges()
	_varso_sign()
	_varso_rock()


# --- Varso 1 and 2 (rebuilt 2026-12-24 from F's drone photos and the city orthophoto; spec varso_place.md) ---

## Varso 1 and 2 (HB Reavis, Foster + Partners, 2020-22): each a dark glass tower with a black
## plant crown, on a lower office wing in a cream stone frame. The towers' masses are the mapped
## parts; OpenStreetMap does not map the wings, so the outline's area that no part covers is the
## wing. The wings' levels, penthouses, atria and planted beds are laid out as the top-down photo
## (Varso 2) and the orthophoto (Varso 1) show them, fitted to the outlines (within 1.6 m).
const VARSO_WING_STONE := Color("#ddd6c9")   # the pale stone frame
const VARSO_WING_GLASS := Color("#26323a")   # the deep windows' dark blue-grey glass
const VARSO_WING_ROOF := Color("#cfcfca")    # the penthouses' pale membrane roofs
const VARSO_WING_TOP := Color("#24292d")     # their dark walls
const VARSO_COPING := Color("#30343b")       # the dark metal coping round every roof
const VARSO_DECKING := Color("#8d7467")      # the terraces' red-brown decking
const VARSO_ATRIUM := Color("#2f6f9e")       # the atria's deep blue glass
const VARSO_BLOCK_GLASS := Color("#47605f")  # the towers' green-black glass
const VARSO_BLOCK_BAND := Color("#1f2528")   # their black floor bands and posts
const VARSO_CROWN := Color("#24292d")        # the plant crowns' black panels
const VARSO_PLANT := Color("#8b9498")        # the grey grating over the plant
const VARSO_WHITE := Color("#e6e7e4")
const VARSO_SLAB := Color("#9b9fa1")         # the tower terraces' pale slabs
const VARSO_WING_GF := 5.0      # the glazed ground floor
const VARSO_WING_FH := 3.9      # each office storey
const VARSO_WING_FLOORS := 8    # ground + 7 (the photos count eight rows of windows)
const VARSO_WING_BAY := 3.3     # pier to pier
const VARSO_BLOCK_BAY := 6.2    # a tower's posts
const VARSO_SHRUBS: Array[Color] = [Color("#6d8a3f"), Color("#8a9448"), Color("#56743c"), Color("#a08f45")]
const VARSO_SEDUM := Color("#7d8653")

## Per wing: `levels` [storeys, ring] cut from the wing in turn (what is left has VARSO_WING_FLOORS),
## the `atrium` ring, `pents` [ring] and `beds` [ring], `seats` (white garden tables) and the
## crown's `sign` with the plan direction it faces.
const VARSO_WINGS := {
	"Varso I": {
		"levels": [
			[8, [-1686.4, 583.7, -1669.0, 577.3, -1650.0, 570.3, -1636.0, 600.0, -1690.0, 644.0, -1705.5, 618.0, -1694.0, 605.0, -1683.0, 604.0, -1679.0, 597.0]],
			[6, [-1712.6, 584.9, -1698.6, 579.6, -1690.5, 601.1, -1704.5, 606.4]],
			[7, [-1740.0, 560.0, -1640.0, 560.0, -1640.0, 660.0, -1740.0, 660.0]]],
		"atrium": [-1720.0, 602.0, -1696.0, 592.4, -1692.5, 603.5, -1704.0, 616.0],
		"pents": [
			[-1676.1, 591.3, -1662.6, 586.3, -1656.1, 594.7, -1679.6, 611.7, -1683.0, 604.7, -1674.6, 598.6],
			[-1691.9, 614.0, -1686.5, 609.4, -1681.5, 615.1, -1687.2, 619.7]],
		"beds": [
			[-1676.1, 612.4, -1655.0, 598.2, -1656.5, 596.0, -1677.2, 610.9],
			[-1666.1, 582.1, -1664.2, 581.7, -1653.4, 594.0, -1655.3, 595.5],
			[-1681.1, 586.7, -1665.3, 580.9, -1664.5, 582.8, -1680.3, 588.6],
			[-1693.0, 577.8, -1686.9, 574.0, -1680.7, 574.7, -1686.1, 580.1, -1688.4, 585.5, -1691.5, 581.7],
			[-1683.0, 573.2, -1675.3, 570.5, -1674.5, 572.6, -1682.0, 575.6],
			[-1688.8, 587.4, -1684.9, 587.4, -1684.9, 592.8, -1688.4, 592.4],
			[-1712.2, 586.3, -1707.6, 585.5, -1706.1, 587.8, -1706.9, 590.1, -1712.2, 592.5],
			[-1698.4, 614.7, -1694.2, 613.2, -1690.3, 620.1, -1693.0, 622.8]],
		"seats": [-1708.5, 582.2, -1705.6, 581.4, -1702.8, 580.4, -1696.0, 589.0],
		"sign": ["NIKS", 0.62, 0.78]},
	"Varso II": {
		"levels": [
			[7, [-1808.9, 629.8, -1776.3, 716.9, -1800.0, 725.0, -1835.0, 640.0]],
			[9, [-1775.6, 673.2, -1768.0, 696.0, -1730.0, 690.0, -1730.0, 640.0, -1756.0, 654.0]]],
		"atrium": [-1788.3, 638.8, -1766.0, 628.0, -1750.0, 652.0, -1756.3, 654.8, -1775.6, 673.2],
		"pents": [
			[-1807.0, 629.4, -1787.9, 621.4, -1781.5, 629.7, -1803.5, 639.4],
			[-1800.2, 652.4, -1789.8, 647.6, -1779.6, 675.2, -1790.2, 680.1]],
		"beds": [
			[-1808.0, 624.6, -1801.6, 621.8, -1800.6, 624.0, -1807.0, 626.8],
			[-1797.7, 619.6, -1788.6, 616.0, -1789.3, 618.4, -1796.7, 621.4],
			[-1802.0, 640.6, -1777.7, 630.0, -1776.3, 633.3, -1788.3, 638.6, -1786.5, 643.5, -1789.3, 646.5, -1801.0, 643.0],
			[-1803.5, 645.0, -1798.5, 645.6, -1794.5, 649.0, -1801.5, 651.8],
			[-1789.6, 680.9, -1780.8, 676.9, -1777.3, 681.6, -1785.6, 691.9],
			[-1781.7, 691.9, -1775.3, 684.6, -1772.4, 687.8, -1779.0, 695.0],
			[-1773.8, 674.2, -1755.6, 658.9, -1754.6, 660.2, -1764.3, 672.3, -1760.3, 683.0, -1768.1, 689.0],
			[-1761.1, 672.9, -1754.6, 666.5, -1752.5, 672.4, -1758.9, 678.8],
			[-1753.4, 665.9, -1752.0, 663.2, -1748.0, 668.6, -1751.2, 671.0],
			[-1813.2, 634.6, -1808.9, 633.0, -1805.6, 641.3, -1807.6, 642.2],
			[-1809.2, 646.7, -1805.1, 645.4, -1802.2, 651.0, -1806.2, 653.0],
			[-1801.6, 658.8, -1798.6, 657.6, -1796.0, 664.8, -1799.4, 666.0],
			[-1799.4, 668.9, -1795.0, 667.5, -1790.2, 680.5, -1794.0, 682.2],
			[-1793.5, 685.6, -1789.2, 684.2, -1785.5, 694.0, -1789.4, 695.6],
			[-1788.4, 648.2, -1786.4, 647.6, -1776.4, 672.9, -1778.2, 673.9]],
		"seats": [-1776.5, 679.0, -1777.5, 695.2, -1772.5, 667.0],
		"sign": ["GROSIK", 0.62, 0.78, Vector2(-0.78, 0.62)]},
}
## The towers' own planted terraces, by the mapped part's height: [centre x, z, half length, half
## width, shrubs (else flat sedum)], the length along the tower.
const VARSO_BLOCK_BEDS := {
	71: [[-1725.6, 606.0, 4.8, 3.6, true], [-1700.0, 626.4, 5.0, 2.2, false], [-1709.5, 614.0, 4.0, 1.8, true]],
	72: [[-1746.5, 657.0, 5.0, 2.0, true]],
	80: [[-1765.6, 620.6, 5.6, 4.8, true], [-1756.2, 642.0, 8.0, 2.2, false]],
}


func _varso_ring(flat: Array) -> PackedVector2Array:
	return kit_ccw(_pts(flat))


## What of `ring` lies inside (`inside`) or outside every ring of `by`, counter-clockwise, 2 m² or more.
func _varso_cut(rings: Array[PackedVector2Array], by: PackedVector2Array, inside: bool) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for ring in rings:
		for r in (Geometry2D.intersect_polygons(ring, by) if inside else Geometry2D.clip_polygons(ring, by)):
			if r.size() >= 3 and not Geometry2D.is_polygon_clockwise(r) and absf(_area(r)) >= 2.0:
				out.append(r)
	return out


## Both buildings: the towers and the link from the mapped parts, the wings from the rest.
func _varso_wings() -> void:
	for name: String in VARSO_WINGS:
		var look: Dictionary = VARSO_WINGS[name]
		var outline := _landmark(name)
		if outline.size() < 3:
			continue
		outline = kit_ccw(outline)
		var parts := _parts_in(outline, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
		var g := _ground_under(outline)
		var open: Array[PackedVector2Array] = [outline]
		for b in parts:
			if float(b["mh"]) < 1.0:
				var grown := _grown(_pts(b["p"]), 0.05)
				if grown.size() >= 3:
					open = _varso_cut(open, grown, false)
		for b in parts:
			_varso_block(b, parts, outline, look, g)
		for piece in open:
			if absf(_area(piece)) < 150.0:
				continue
			for body in _varso_opened(kit_ccw(piece), 0.6):
				if _area(body) >= 150.0:
					_varso_wing(_simplify(body, 1.6), look, parts, g)


## A ring taken `d` in and out again: the thread-thin spikes left where two outlines almost meet go.
func _varso_opened(ring: PackedVector2Array, d: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for core in Geometry2D.offset_polygon(ring, -d, Geometry2D.JOIN_MITER):
		for body in Geometry2D.offset_polygon(core, d, Geometry2D.JOIN_MITER):
			out.append(kit_ccw(body))
	return out


## A mapped part of a tower: the 10 m link (glass between two bands), a dark glass mass in its
## black grid with its terrace, or the plant crown.
func _varso_block(b: Dictionary, parts: Array[Dictionary], outline: PackedVector2Array, look: Dictionary, g: float) -> void:
	kit_use(Use.OFFICE)
	_g = g
	var ring := _varso_clean(kit_ccw(_pts(b["p"])))
	var y0 := g + float(b["mh"])
	var y1 := g + float(b["h"])
	if float(b["mh"]) > 1.0:
		_varso_plant_crown(ring, y0, y1, look["sign"])
		return
	_collide(_pts(b["p"]))
	if float(b["h"]) < 15.0:
		_prism(ring, y0 - 0.4, y1, VARSO_BLOCK_GLASS, VARSO_COPING, M_PAVILION + 0.5, M_STONE)
		ring = _simplify(ring, 1.6)
		# The link is two mapped halves side by side: the west one's bands sit 3 cm higher.
		var lift := 0.03 if _centre(ring).x < -1734.0 else 0.0
		_ring_slab(ring, y1 - 1.6 + lift, y1 + 0.5 + lift, 0.25, VARSO_BLOCK_BAND)
		_ring_slab(ring, g + 4.6 + lift, g + 5.3 + lift, 0.15, VARSO_BLOCK_BAND)
		return
	var profile := GlassProfiles.VARSO_II_OFFICES if float(b["h"]) > 71.5 else GlassProfiles.VARSO_I_OFFICES
	_prism(ring, y0 - 0.4, y1, VARSO_BLOCK_GLASS, VARSO_DECKING, kit_glass_mode(profile), M_STONE)
	for i in ring.size():
		var a := ring[i]
		var c := ring[(i + 1) % ring.size()]
		var length := a.distance_to(c)
		var out := _out(ring, a, c)
		# From the ground, or from the roof of what stands against this face.
		var probe := (a + c) * 0.5 + out * 1.0
		var from := y0
		if Geometry2D.is_point_in_polygon(probe, outline):
			from = g + VARSO_WING_GF + VARSO_WING_FH * 5.0 - 1.5
			for o in parts:
				if o != b and float(o["mh"]) < 1.0 and Geometry2D.is_point_in_polygon(probe, _pts(o["p"])):
					from = g + float(o["h"])
		if y1 - from < 1.0 or length < 0.8:
			continue
		kit_front_out(a, c, out)
		_mode = M_STONE
		var y := g + VARSO_WING_FH + 1.1
		while y < y1 - 1.5:
			if y > from:
				_wall(_w(0.0, 0.1), _w(length, 0.1), y, y + 0.95, _b, VARSO_BLOCK_BAND)
			y += VARSO_WING_FH
		var n := maxi(1, roundi(length / VARSO_BLOCK_BAY))
		# Where two masses meet, the lower one's corner posts keep 5 cm off the other's.
		var inset := 0.05 if float(b["h"]) < 75.0 else 0.0
		for k in n + 1:
			_varso_post_of(clampf(length * k / n, 0.2 + inset, length - 0.2 - inset), 0.2, 0.32, from, y1, VARSO_BLOCK_BAND)
	_ring_slab(ring, y1 - 0.9, y1 + 0.55, 0.36, VARSO_BLOCK_BAND)
	# The terrace: decking (the body's top), its rail and its planted beds.
	for piece in _varso_open_roof(b, parts):
		_varso_rail(piece, y1)
	var t := (ring[_edge_facing(ring, Vector2(-0.78, 0.62), 10.0)] - ring[(_edge_facing(ring, Vector2(-0.78, 0.62), 10.0) + 1) % ring.size()]).normalized()
	for bed: Array in VARSO_BLOCK_BEDS.get(roundi(float(b["h"])), []):
		var c := Vector2(bed[0], bed[1])
		var s := Vector2(-t.y, t.x)
		var hl: float = bed[2]
		var hw: float = bed[3]
		_varso_bed(kit_ccw(PackedVector2Array([c - t * hl - s * hw, c + t * hl - s * hw, c + t * hl + s * hw, c - t * hl + s * hw])), y1, bed[4])


## A post on the current front at u: its face `d` out, `half` either side, and its two sides.
func _varso_post_of(u: float, half: float, d: float, y0: float, y1: float, col: Color) -> void:
	_wall(_w(u - half, d), _w(u + half, d), y0, y1, _b, col)
	_wall(_w(u - half, -0.02), _w(u - half, d), y0, y1, -_a, col.lightened(0.05))
	_wall(_w(u + half, d), _w(u + half, -0.02), y0, y1, _a, col.lightened(0.05))


## The black plant crown (photos 0, 2): a blind screen with panel joints, inside it the grey
## grating, four white fans in a row, ducts, the white window-cleaning rail, and its sign.
func _varso_plant_crown(ring: PackedVector2Array, y0: float, y1: float, word: Array) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(ring, y0, y1, VARSO_CROWN, none, M_STONE)
	_mullions(ring, y0 + 0.4, y1 - 0.4, 2.4, 0.04, VARSO_CROWN.darkened(0.35))
	var keep := _no_roof
	var inner := kit_ccw(_ring_out(ring, -0.45))
	_strip(inner, ring, y1, VARSO_COPING)
	_varso_inside(inner, y1 - 1.3, y1, VARSO_CROWN.lightened(0.08))
	_mode = M_STONE
	_cap(inner, y1 - 1.3, VARSO_PLANT)
	_no_roof = true
	var i := _edge_facing(ring, Vector2(-0.78, 0.62), 10.0)
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var t := (b - a).normalized()
	if t.y < 0.0:
		t = -t
	var s := Vector2(-t.y, t.x)
	var c := _centre(ring)
	_varso_lines(inner, y1 - 1.27, s, 2.2, 0.14, VARSO_PLANT.darkened(0.3))
	_o = c
	_a = t
	_b = s
	for k in 4:
		var u := 1.0 + 4.6 * (k / 2)
		var v := -2.3 if k % 2 == 0 else 2.3
		_lbox(u, v, 2.0, 2.0, y1 - 1.3, y1 + 0.1, VARSO_WHITE, M_STONE)
		_cap(_circle(_w(u, v), 1.6, 10), y1 + 0.13, VARSO_CROWN.lightened(0.12))
		_cap(_circle(_w(u, v), 0.5, 6), y1 + 0.17, VARSO_WHITE)
	_lbox(-8.0, 1.0, 3.4, 1.6, y1 - 1.3, y1 + 0.5, VARSO_PLANT.lightened(0.2), M_STONE)
	_lbox(-3.4, -1.4, 1.2, 2.4, y1 - 1.3, y1 - 0.1, VARSO_PLANT.darkened(0.2), M_STONE)
	_lbox(-3.0, 3.4, 5.0, 0.45, y1 - 1.3, y1 - 0.4, VARSO_WHITE, M_STONE)
	_no_roof = keep
	# The sign on the short end over the car park; a smaller one at that end of the long wall where
	# the word asks for it (its fourth value: the wall's outward x, z).
	var f := _edge_facing(ring, Vector2(word[1], word[2]), 6.0)
	if word.size() > 3 and f >= 0:
		var p := ring[f]
		var q := ring[(f + 1) % ring.size()]
		var corner := p if p.dot(word[3]) > q.dot(word[3]) else q
		var o := (corner - (p + q) * 0.5).normalized()
		var k := 0.4 * p.distance_to(q) / Neon.length_of(word[0])
		var m := corner - _out(ring, p, q) * (0.2 * p.distance_to(q) + 2.0)
		signs.append([word[0], Vector3(m.x, y1 - 2.4 - Neon.ROW_H * Neon.PIXEL * k, m.y), Vector3(o.x, 0.0, o.y), k, VARSO_SIGN])
	if f >= 0:
		var p := ring[f]
		var q := ring[(f + 1) % ring.size()]
		var o := _out(ring, p, q)
		var m := (p + q) * 0.5
		var k := 0.62 * p.distance_to(q) / Neon.length_of(word[0])
		signs.append([word[0], Vector3(m.x, y1 - 2.0 - Neon.ROW_H * Neon.PIXEL * k, m.y), Vector3(o.x, 0.0, o.y), k, VARSO_SIGN])


## A ring's walls seen from inside (a parapet's back).
func _varso_inside(ring: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, y0, y1, -_out(ring, a, b), col)


## Flat strips `w` wide along `dir` every `step` metres over `ring`, at height y: a roof's ribs or
## a grating's joints.
func _varso_lines(ring: PackedVector2Array, y: float, dir: Vector2, step: float, w: float, col: Color) -> void:
	var s := Vector2(-dir.y, dir.x)
	var lo := INF
	var hi := -INF
	for q in ring:
		lo = minf(lo, q.dot(s))
		hi = maxf(hi, q.dot(s))
	var mid := _centre(ring).dot(dir)
	_mode = M_STONE
	var v := lo + step * 0.5
	while v < hi:
		var c := dir * mid + s * v
		var bar := PackedVector2Array([c - dir * 80.0 - s * w * 0.5, c + dir * 80.0 - s * w * 0.5, c + dir * 80.0 + s * w * 0.5, c - dir * 80.0 + s * w * 0.5])
		for r in Geometry2D.intersect_polygons(ring, bar):
			if r.size() >= 3 and not Geometry2D.is_polygon_clockwise(r):
				_cap(r, y, col)
		v += step


## The thin black rail round a terrace, 0.8 m in from its edge.
func _varso_rail(roof: PackedVector2Array, y: float) -> void:
	_mode = M_STONE
	for rim in Geometry2D.offset_polygon(roof, -0.8, Geometry2D.JOIN_MITER):
		if rim.size() < 3 or Geometry2D.is_polygon_clockwise(rim):
			continue
		var ring := _simplify(rim, 0.4)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var t := (b - a).normalized()
			var spans: Array = [[a, b, y + 1.0, y + 1.12]]
			var n := floori(a.distance_to(b) / 3.0)
			for k in n:
				var p := a + (b - a) * (k + 0.5) / n
				spans.append([p - t * 0.05, p + t * 0.05, y, y + 1.0])
			for s: Array in spans:
				_wall(s[0], s[1], s[2], s[3], out, VARSO_COPING)
				_wall(s[1], s[0], s[2], s[3], -out, VARSO_COPING)


## A planted bed: a low red-brown timber edge, green on top, and with `shrubs` round clumps in the
## photos' greens and ochres, a small tree here and there.
func _varso_bed(ring: PackedVector2Array, y: float, shrubs: bool) -> void:
	var keep := _no_roof
	_no_roof = true
	_mode = M_STONE
	_prism(ring, y, y + 0.45, VARSO_DECKING.darkened(0.25), VARSO_SEDUM if not shrubs else VARSO_SHRUBS[2], M_STONE, M_STONE)
	if shrubs:
		var lo := ring[0]
		var hi := ring[0]
		for q in ring:
			lo = lo.min(q)
			hi = hi.max(q)
		var step := 2.3
		for iz in ceili((hi.y - lo.y) / step):
			for ix in ceili((hi.x - lo.x) / step):
				var h1 := fposmod(sin((lo.x + ix) * 12.9898 + (lo.y + iz) * 78.233) * 43758.5453, 1.0)
				var h2 := fposmod(h1 * 57.31, 1.0)
				var p := lo + Vector2(ix + 0.2 + h1 * 0.6, iz + 0.2 + h2 * 0.6) * step
				if not Geometry2D.is_point_in_polygon(p, ring) or _dist_to_ring(p, ring) < 0.45:
					continue
				if h2 > 0.9:
					_varso_tree(p, y + 0.45, 3.6 + h1, 1.4)
					continue
				var r := 0.75 + 0.6 * h1
				var col := VARSO_SHRUBS[int(h2 * 40.0) % VARSO_SHRUBS.size()]
				_frustum(_circle(p, r, 5), y + 0.4, _circle(p, r * 0.55, 5), y + 0.8 + h2 * 1.1, col, col.lightened(0.1))
	_no_roof = keep


## One wing: its levels (each a glass body in the stone frame with its deck, coping and rail), the
## atrium's glass roof, the penthouses, the beds and the garden tables.
func _varso_wing(piece: PackedVector2Array, look: Dictionary, parts: Array[Dictionary], g: float) -> void:
	kit_use(Use.OFFICE)
	_g = g
	piece = kit_ccw(piece)
	var atrium := _varso_ring(look["atrium"])
	var rest := _varso_cut([piece] as Array[PackedVector2Array], atrium, false)
	var blocks: Array = []   # [ring, height over the ground]
	for level: Array in look["levels"]:
		var cutter := _varso_ring(level[1])
		for r in _varso_cut(rest, cutter, true):
			for body in _varso_opened(kit_ccw(r), 0.3):
				blocks.append([_simplify(body, 1.2), VARSO_WING_GF + VARSO_WING_FH * (int(level[0]) - 1)])
		rest = _varso_cut(rest, cutter, false)
	for r in rest:
		for body in _varso_opened(kit_ccw(r), 0.3):
			blocks.append([_simplify(body, 1.2), VARSO_WING_GF + VARSO_WING_FH * (VARSO_WING_FLOORS - 1)])
	for block: Array in blocks:
		_varso_level(block[0], block[1], blocks, atrium, parts)
	# The atrium: a low blue pyramid a storey under the lowest roof round it.
	for r in _varso_cut([piece] as Array[PackedVector2Array], atrium, true):
		var c := _centre(r)
		var tip := PackedVector2Array()
		for q in r:
			tip.append(c + (q - c) * 0.03)
		_mode = kit_glass_mode(GlassProfiles.VARSO_SHAFT)
		_frustum(r, g + 22.0, tip, g + 26.5, VARSO_ATRIUM, VARSO_ATRIUM)
		_mode = M_STONE
		for q in r:
			_beam(Vector3(q.x, g + 22.1, q.y), Vector3(c.x, g + 26.6, c.y), 0.35, VARSO_COPING, false)
	var keep := _no_roof
	for flat: Array in look["pents"]:
		var ring := _varso_ring(flat)
		var y := g + _varso_level_at(_centre(ring), blocks)
		_prism(ring, y, y + 4.2, VARSO_WING_TOP, VARSO_WING_ROOF, M_STONE, M_STONE)
		_no_roof = true
		_ring_slab(ring, y + 4.0, y + 4.35, 0.12, VARSO_WHITE)
		# Its plant along the longest side: a duct, two units.
		var i := _edge_facing(ring, Vector2(-0.9, 0.35), 4.0)
		if i >= 0 and _area(ring) > 150.0:
			var w := kit_front_out(ring[i], ring[(i + 1) % ring.size()], _out(ring, ring[i], ring[(i + 1) % ring.size()]))
			_kbox(w * 0.45, w * 0.92, -2.6, -1.2, y + 4.2, y + 5.0, VARSO_PLANT.lightened(0.15))
			_kbox(w * 0.2, w * 0.3, -4.4, -2.2, y + 4.2, y + 5.5, VARSO_PLANT)
		_no_roof = keep
	for flat: Array in look["beds"]:
		var ring := _varso_ring(flat)
		var c := _centre(ring)
		for block: Array in blocks:
			if not Geometry2D.is_point_in_polygon(c, block[0]):
				continue
			for room in Geometry2D.offset_polygon(block[0], -1.0, Geometry2D.JOIN_MITER):
				for r in _varso_cut([ring] as Array[PackedVector2Array], room, true):
					_varso_bed(r, g + float(block[1]), true)
	_no_roof = true
	var seats: Array = look["seats"]
	for k in range(0, seats.size(), 2):
		var p := Vector2(seats[k], seats[k + 1])
		var y := g + _varso_level_at(p, blocks)
		_prism(_square(p, 0.8), y, y + 0.75, VARSO_WHITE, VARSO_WHITE, M_STONE, M_STONE)
		for e: Vector2 in [Vector2(1.3, 0.2), Vector2(-1.3, -0.2)]:
			_prism(_square(p + e, 0.35), y, y + 0.5, VARSO_WHITE.darkened(0.15), VARSO_WHITE.darkened(0.08), M_STONE, M_STONE)
	_no_roof = keep


func _varso_level_at(p: Vector2, blocks: Array) -> float:
	for block: Array in blocks:
		if Geometry2D.is_point_in_polygon(p, block[0]):
			return block[1]
	return VARSO_WING_GF + VARSO_WING_FH * (VARSO_WING_FLOORS - 1)


## One level of a wing: dark glass (lit bays at night) behind a band at every floor and piers on
## each face that shows, the red-brown deck, a dark coping and a black rail.
func _varso_level(body: PackedVector2Array, h: float, blocks: Array, atrium: PackedVector2Array, parts: Array[Dictionary]) -> void:
	var g := _g
	var own := 0   # the level's place in the wing: its ledges sit 10 cm off its neighbours'
	for k in blocks.size():
		if blocks[k][0] == body:
			own = k % 3
	_prism(body, g - 0.4, g + h, VARSO_WING_GLASS, VARSO_DECKING, M_SKIN + float(S_DARK) / 16.0, M_STONE)
	_collide(body)
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var length := a.distance_to(b)
		if length < 0.3:
			continue
		var out := _out(body, a, b)
		var probe := (a + b) * 0.5 + out * 0.9
		var hidden := 0.0
		if Geometry2D.is_point_in_polygon(probe, atrium):
			continue  # the atrium's faces are plain dark glass
		for o in parts:
			if float(o["mh"]) < 1.0 and Geometry2D.is_point_in_polygon(probe, _pts(o["p"])):
				hidden = maxf(hidden, float(o["h"]))
		for block: Array in blocks:
			if Geometry2D.is_point_in_polygon(probe, block[0]):
				hidden = maxf(hidden, float(block[1]))
		if hidden >= h - 0.5:
			continue
		var floor0 := 1
		while VARSO_WING_GF + VARSO_WING_FH * (floor0 - 1) < hidden:
			floor0 += 1
		_mode = M_STONE
		var p := a + out * 0.4
		var q := b + out * 0.4
		var y := VARSO_WING_GF + VARSO_WING_FH * (floor0 - 1)
		# Neighbouring faces' ledges cross at the corners: 3 cm apart in height, so none flickers.
		var lift := 0.8 + 0.1 * own + (0.06 if i == body.size() - 1 else 0.03 * (i % 2))
		while y < h - 1.0:
			_wall(p, q, g + y - 0.45, g + y + lift, out, VARSO_WING_STONE)
			_strip_quad(a, b, q, p, g + y + lift, VARSO_WING_STONE.lightened(0.04))
			y += VARSO_WING_FH
		if length > 2.0:
			var prev := body[(i + body.size() - 1) % body.size()]
			_varso_piers(a, b, out, g + hidden, g + h - 0.45, _out(body, prev, a).dot(out) > 0.95)
	_prism(_ring_out(body, 0.5), g + h - 0.45, g + h + 0.35, VARSO_WING_STONE, Color(0, 0, 0, 0), M_STONE)
	var inner := _ring_out(body, -0.35)
	_strip(inner, _ring_out(body, 0.5), g + h + 0.35, VARSO_COPING)
	_varso_inside(inner, g + h, g + h + 0.35, VARSO_COPING)
	_varso_rail(body, g + h)


## A flat quad a-b-c-d at height y.
func _strip_quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, y: float, col: Color) -> void:
	var flat := Vector2(-1, -1)
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), Vector3.UP, col, flat, flat, flat, flat, -1.0)


## One face's piers from a to b (`out` its outward normal): square, 0.9 m wide and 0.45 m proud
## (the bands are 0.4), one every bay or so from y0 to y1, the ends at the corners; `straight`
## leaves out the first where the last face runs on in line (its own end pier stands there).
func _varso_piers(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float, straight: bool) -> void:
	var length := a.distance_to(b)
	var t := (b - a) / length
	var n := maxi(1, roundi(length / VARSO_WING_BAY))
	var last := -INF
	for k in n + 1:
		var c := clampf(length * k / n, 0.45, length - 0.45)
		if (k == 0 and straight) or c - last < 0.95:
			continue
		last = c
		_varso_box(a + t * (c - 0.45), a + t * (c + 0.45), out, 0.45, y0, y1)


## A pier standing on a face: from p to q along it, `depth` out, y0 to y1; its front and its two
## sides (the back is the wall, its head is under the parapet, its foot never shows).
func _varso_box(p: Vector2, q: Vector2, out: Vector2, depth: float, y0: float, y1: float) -> void:
	_mode = M_STONE
	var col := VARSO_WING_STONE
	var p1 := p + out * depth
	var q1 := q + out * depth
	var t := (q - p).normalized()
	var w := p.distance_to(q)
	var hy0 := y0 - _g
	var hy1 := y1 - _g
	var side := col.darkened(0.08)
	for f: Array in [[p1, q1, out, col, w], [p, p1, -t, side, depth], [q1, q, t, side, depth]]:
		var u: Vector2 = f[0]
		var v: Vector2 = f[1]
		var nn: Vector2 = f[2]
		var len_f: float = f[4]
		_quad(Vector3(u.x, y0, u.y), Vector3(v.x, y0, v.y), Vector3(v.x, y1, v.y), Vector3(u.x, y1, u.y), Vector3(nn.x, 0.0, nn.y), f[3],
				Vector2(0, hy0), Vector2(len_f, hy0), Vector2(len_f, hy1), Vector2(0, hy1), hy1)


## The part of a flat roof nothing taller stands on or rises through (every part that starts
## no more than a metre above it and ends higher is cut away), as pieces of at least 60 m².
func _varso_open_roof(roof: Dictionary, parts: Array) -> Array[PackedVector2Array]:
	var h := float(roof["h"])
	var out: Array[PackedVector2Array] = [_pts(roof["p"])]
	for b: Dictionary in parts:
		if b == roof or float(b["mh"]) > h + 1.0 or float(b["h"]) <= h + 0.5:
			continue
		var over := _pts(b["p"])
		var next: Array[PackedVector2Array] = []
		for piece in out:
			for q in Geometry2D.clip_polygons(piece, over):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
					next.append(q)
		out = next
	return out.filter(func(q: PackedVector2Array) -> bool: return _area(q) >= 60.0)


## A planted roof (G1-G4, T1-T3): a timber deck inside a glass balustrade, a raised bed of
## perennials and lawn 2.5 m in from the edge, trees with round crowns in it on a grid, dwarf
## pines between them, timber benches along the bed. Out of the roof grid (the helicopter and the
## crowds keep reading the roof itself).
func _varso_garden(roof: PackedVector2Array, y: float, look: Dictionary) -> void:
	var rims := Geometry2D.offset_polygon(roof, -0.5)
	if rims.is_empty():
		return
	var none := Color(0, 0, 0, 0)
	var keep := _no_roof
	_no_roof = true
	_mode = M_STONE
	for rim: PackedVector2Array in rims:
		if rim.size() < 3 or Geometry2D.is_polygon_clockwise(rim):
			continue
		var rev := PackedVector2Array(rim)
		rev.reverse()
		_cap(rim, y + 0.12, VARSO_DECK)
		_prism(rim, y, y + 1.1, VARSO_RAIL, none, M_PAVILION + 0.5)
		_prism(rev, y, y + 1.1, VARSO_RAIL, none, M_PAVILION + 0.5)
	var trees := 0
	var pines := 0
	var benches := 0
	var step: float = look["step"]
	var k := 0
	for bed: PackedVector2Array in Geometry2D.offset_polygon(roof, -2.5):
		if bed.size() < 3 or Geometry2D.is_polygon_clockwise(bed) or _area(bed) < 12.0:
			continue
		_prism(bed, y + 0.12, y + 0.55, VARSO_GRANITE, VARSO_BEDS[k % VARSO_BEDS.size()], M_STONE, M_STONE)
		k += 1
		# Benches: timber seats on the deck along the bed's longest edges.
		var edges: Array = []
		for i in bed.size():
			edges.append([bed[i].distance_to(bed[(i + 1) % bed.size()]), i])
		edges.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		for e: Array in edges:
			if benches >= int(look["benches"]) or float(e[0]) < 4.0:
				break
			var a := bed[int(e[1])]
			var b := bed[(int(e[1]) + 1) % bed.size()]
			var t := (b - a).normalized()
			var o := _out(bed, a, b)
			var m := (a + b) * 0.5 + o * 0.75
			_prism(PackedVector2Array([m - t * 1.0 - o * 0.25, m + t * 1.0 - o * 0.25, m + t * 1.0 + o * 0.25, m - t * 1.0 + o * 0.25]),
					y + 0.12, y + 0.55, VARSO_DECK.darkened(0.25), VARSO_DECK, M_STONE, M_STONE)
			benches += 1
		# The trees on a grid inside the bed (a metre in), then pines in the gaps.
		var inner := Geometry2D.offset_polygon(bed, -1.0)
		if inner.is_empty():
			continue
		var area: PackedVector2Array = inner[0]
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in area:
			lo = lo.min(q)
			hi = hi.max(q)
		var spots: Array[Vector2] = []
		var gaps: Array[Vector2] = []
		var nx := floori((hi.x - lo.x) / step) + 1
		var nz := floori((hi.y - lo.y) / step) + 1
		var off := (hi - lo - Vector2(nx - 1, nz - 1) * step) * 0.5
		for iz in nz:
			for ix in nx:
				var p := lo + off + Vector2(ix, iz) * step
				if Geometry2D.is_point_in_polygon(p, area):
					spots.append(p)
				var q := p + Vector2(step, step) * 0.5
				if Geometry2D.is_point_in_polygon(q, area):
					gaps.append(q)
		for p in spots:
			if trees >= int(look["trees"]):
				break
			var j := 0.9 + 0.2 * fposmod(sin(p.x * 12.9898 + p.y * 78.233) * 43758.5453, 1.0)
			_varso_tree(p, y + 0.55, float(look["h"]) * j, float(look["r"]) * j)
			trees += 1
		for p in gaps:
			if pines >= int(look["pines"]):
				break
			_pyramid(_circle(p, 0.7, 5), y + 0.55, y + 1.9, VARSO_PINE)
			pines += 1
	_no_roof = keep


## The clipped hedges between Varso and the car park (orthophoto, F's photo 2): along Varso 1's and
## 2's south fronts with gaps at the doors, and the ragged one along the lot's east edge.
const VARSO_HEDGES := [
	[1.0, 1.3, -1677.6, 620.2, -1668.4, 612.0, -1656.6, 604.2, -1650.6, 600.6],
	[1.0, 1.1, -1647.8, 602.2, -1637.0, 598.6, -1626.4, 596.2],
	[1.0, 1.2, -1791.4, 706.2, -1774.0, 697.4, -1762.0, 688.2, -1748.6, 677.0],
	[1.0, 1.2, -1741.0, 671.4, -1729.6, 662.4],
	[0.9, 1.2, -1714.6, 649.6, -1704.0, 641.6, -1694.0, 633.4],
	[0.55, 0.9, -1693.4, 632.6, -1678.6, 620.8],
	[1.2, 1.9, -1567.8, 667.2, -1571.6, 657.8, -1576.4, 646.0],
	[0.9, 1.4, -1577.4, 643.6, -1583.4, 628.8],
	[1.3, 2.1, -1584.0, 627.2, -1592.0, 607.4],
]


func _varso_hedges() -> void:
	_mode = M_STONE
	for h: Array in VARSO_HEDGES:
		var hw: float = h[0]
		for k in range(2, h.size() - 2, 2):
			var a := Vector2(h[k], h[k + 1])
			var b := Vector2(h[k + 2], h[k + 3])
			var length := kit_front(a, b)
			_g = map.terrain_height((a.x + b.x) * 0.5, (a.y + b.y) * 0.5)
			var n := maxi(1, roundi(length / 3.5))
			for j in n:
				var r := fposmod(sin(a.x * 12.9898 + j * 78.233) * 43758.5453, 1.0)
				_kbox(length * j / n, length * (j + 1) / n, -hw, hw, _g - 0.3, _g + float(h[1]) + 0.35 * r,
						VARSO_SHRUBS[2].lightened(0.12 * r))
			# A thick clipped hedge stops the car, like the Powiśle ones.
			var side := (b - a).normalized().orthogonal() * hw
			_collide_span(PackedVector2Array([a - side, b - side, b + side, a + side]), _g, _g + float(h[1]))


## P1 the plaza's name sign: a granite plinth along Al. Jana Pawła II by the tower's north-east
## corner, VERSO PLACE (the parody name, never the real mark) in 0.7 m letters on its avenue face.
func _varso_sign() -> void:
	var c := VARSO_SIGN_AT
	var t := VARSO_SIGN_ALONG.normalized()
	var o := Vector2(t.y, -t.x)  # out of the face, towards the avenue (east-north-east)
	_g = map.terrain_height(c.x, c.y)
	var word := "VERSO PLACE"
	var k := 0.7 / (Neon.ROW_H * Neon.PIXEL)  # 0.7 m letters
	var half := 0.5 * k * Neon.length_of(word) + 0.5
	var plinth := PackedVector2Array([c - t * half - o * 0.45, c + t * half - o * 0.45, c + t * half + o * 0.45, c - t * half + o * 0.45])
	_prism(plinth, _g - 0.3, _g + 1.2, VARSO_GRANITE, VARSO_GRANITE.lightened(0.08), M_STONE, M_STONE)
	_collide(plinth)
	# map_builder sets the letters 0.4 m out from this point: 2 cm off the plinth's face.
	var at := c + o * 0.07
	signs.append([word, Vector3(at.x, _g + 0.25, at.y), Vector3(o.x, 0.0, o.y), k, VARSO_SIGN])


## P2 the glacial erratic: about 60 t (some 22 m³), a rounded grey block 4.2 x 3.2 x 2.1 m on the
## plaza by the tower's north-east corner; the car stops at it.
func _varso_rock() -> void:
	var c := VARSO_ROCK_AT
	_g = map.terrain_height(c.x, c.y)
	var ring := PackedVector2Array()
	for i in 8:
		var a := TAU * i / 8.0 + 0.3
		ring.append(c + Vector2(cos(a) * 2.1, sin(a) * 1.6).rotated(0.5))
	var mid := PackedVector2Array()
	var top := PackedVector2Array()
	for q in ring:
		mid.append(c + (q - c) * 0.92)
		top.append(c + (q - c) * 0.5)
	_mode = M_STONE
	_frustum(ring, _g - 0.2, mid, _g + 1.2, VARSO_ROCK)
	_frustum(mid, _g + 1.2, top, _g + 2.1, VARSO_ROCK.lightened(0.06), VARSO_ROCK.lightened(0.1))
	_collide(ring)


func _osm(value, fallback: Color) -> Color:
	var s := str(value).strip_edges().to_lower()
	if s == "":
		return fallback
	var c := Color.from_string(s, Color(0, 0, 0, 0))
	return fallback if c.a == 0.0 else c


# --- the skyline's towers (the landmarks loop) ------------------------------------------------

## A tower from its mapped parts, in its skin (TOWERS). The outline itself (named like the
## tower, or the one part that holds all the others) is left out when parts are mapped; a part
## that starts in the air with nothing mapped under it stands on the ground.
func _build_tower(site: Dictionary) -> void:
	var spec: Dictionary = site["tower"]
	var use := USES.find(spec["use"])
	assert(use > Use.LEGACY, "Tower needs a use: " + str(spec["key"]))
	if use > Use.LEGACY and use < Use.MIXED and spec["key"] != "zlota44":
		kit_use(use)
	var zone: PackedVector2Array = site["zone"][0]
	if spec.get("novotel", false):
		_build_novotel(zone)
		return
	if spec["key"] == "plater49":
		_build_interkonti(zone, spec)
		return
	if spec["key"] == "mennica":
		_build_mennica(zone, spec)
		return
	if spec["key"] == "wcf":
		_build_wcf(zone, spec)
		return
	if spec["key"] == "cosmopolitan":
		_build_cosmopolitan(zone, spec)
		return
	if spec["key"] == "q22":
		_build_q22(zone, spec)
		return
	if spec["key"] == "rondo1":
		_build_rondo1(zone, spec)
		return
	if spec["key"] == "spektrum":
		_build_spektrum(zone, spec)
		return
	if spec["key"] == "widok":
		_build_widok(zone)
		return
	if spec["key"] == "ilmet":
		_build_ilmet(zone, spec)
		return
	if spec["key"] == "atlas_tower":
		_build_atlas_tower(zone, spec)
		return
	_g = _ground_under(zone)
	var g := _g
	if spec.has("on_block"):
		# A modelled street block draws the body (check_sites: no second model of one building);
		# the tower keeps its card, its tap cells (landmarks.gd build marks its zone) and the sign.
		_dusk_details(spec, zone, g, float(spec["on_block"]))
		return
	var glass := Color(spec["glass"])
	var roof := Color(spec["roof"])
	var skin := M_SKIN + float(spec["style"]) / 16.0
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	if parts.is_empty() and spec.has("h"):
		# An office the LoD2 data covers is no longer in the OSM building list: the outline itself, at `h`.
		var flat: Array = []
		for q in zone:
			flat.append(q.x)
			flat.append(q.y)
		parts.append({"p": flat, "h": float(spec["h"]), "mh": 0.0, "c": "", "rc": "", "kind": "office", "name": str(spec.get("osm", ""))})
	if spec["key"] == "lim":
		# Centrum LIM: the podium is built from F's photos (_lim_podium), not in the tower's glass
		# (its ground floor is the part named like the outline, so before the filter below).
		parts = _lim_parts(parts, g)
	if parts.size() > 1:
		parts = parts.filter(func(b: Dictionary) -> bool: return str(b.get("name", "")) != spec.get("osm", ""))
	var boxes: Array[Rect2] = []
	var top_h := 0.0
	var top_poly := PackedVector2Array()
	var sign_poly := PackedVector2Array()
	var sign_h := 0.0
	for b in parts:
		boxes.append(_box_of([_pts(b["p"])]))
		if float(b["h"]) > top_h:
			top_h = float(b["h"])
			top_poly = _pts(b["p"])
	# RD-1 the taper (Warsaw Unit): every part from `taper.x` up is narrowed towards the shaft's
	# centre, linearly to `taper.z` at `taper.y` and held there above it (the crown).
	var tp: Vector3 = spec.get("taper", Vector3.ZERO)
	var taper_c := Vector2.ZERO
	for b in parts:
		if tp.z > 0.0 and absf(float(b["mh"]) - tp.x) < 0.5 and float(b["h"]) > tp.y - 0.5:
			taper_c = _centre(_pts(b["p"]))
	var shrink := func(y: float) -> float:
		return 1.0 if tp.z <= 0.0 else lerpf(1.0, tp.z, clampf((y - g - tp.x) / (tp.y - tp.x), 0.0, 1.0))
	var lifted: Array[PackedVector2Array] = []
	var lift_h := 0.0
	if spec["key"] == "zlota44":
		# Złota 44: the tower is lofted (_zlota_sail); only the podium is built from its parts,
		# with its roof garden.
		_zlota_sail(g, skin)
		_zlota_garden(parts, g)
		_zlota_pool(parts, g)
		_zlota_foot(parts, g)
	elif spec["key"] == "spire":
		# Warsaw Spire: the leaf-shaped tower lofted and tapering (_spire); the two lower
		# office buildings beside it are built from their parts.
		var masts: Array = []
		for b in parts:
			if float(b["h"]) >= 200.0:
				masts.append(_centre(_pts(b["p"])))
		_spire(zone, g, glass, roof, skin, masts)
		for w in range(1, (site["zone"] as Array).size()):
			_spire_wing(site["zone"][w])
		_g = g
	var blek_vault: Array[PackedVector2Array] = []
	for k in parts.size():
		var b: Dictionary = parts[k]
		var poly := _pts(b["p"])
		var h := float(b["h"])
		var mh := float(b["mh"])
		if spec["key"] == "jp2_21" and str(b.get("c", "")).to_lower() == "#99b6b3":
			if mh < 0.5:
				_westin_tube(g, glass)  # both mapped rings are one tube of glass, wider at its foot
				_collide(_circle(WESTIN_TUBE_C, (WESTIN_RADII[0] as Vector2).y, 20))  # the drawn foot, not the narrower mapped ring
			continue
		if spec["key"] == "blekitny" and str(b.get("c", "")) == "darkslategray":
			blek_vault.append(poly)  # the glass barrel-vaulted hall, built whole (_blekitny_vault)
			_collide(poly)  # the strips stand on the ground: they stop cars as before
			continue
		if spec["key"] == "zlota44" and h > 40.0 or spec["key"] == "spire" and h > 100.0:
			continue
		if mh > 0.5:
			var held := false
			for j in parts.size():
				if j != k and float(parts[j]["mh"]) < mh - 0.5 and float(parts[j]["h"]) >= mh - 1.5 \
						and boxes[j].grow(-0.5).intersects(boxes[k].grow(-0.5)):
					held = true
					break
			if not held:
				if spec.has("hall") and mh < 15.0:
					lifted.append(poly)  # RD-1: a wing lifted over the gate's glass hall
					lift_h = mh
				else:
					mh = 0.0
		var small := boxes[k].size.length() < 9.0
		var base := g + mh - (0.4 if mh < 0.5 else 0.0)
		if small and spec.has("hall"):
			base = g - 0.4  # Unit's gate posts stand on the ground
		if small and spec["key"] == "wtt" and h > 200.0:
			_wtt_mast(poly, g + mh, g + h)  # stands in front of the crown's flat face from its mapped foot
			continue
		if small:
			# A mast, a spire's piece or a ring: plain painted steel in its mapped colour. It starts on
			# the roof of the part it stands on (Skyliner's mast on its crown block: no faces inside).
			var foot := _centre(poly)
			for j in parts.size():
				if j != k and not boxes[j].size.length() < 9.0 and boxes[j].has_point(foot) \
						and Geometry2D.is_point_in_polygon(foot, _pts(parts[j]["p"])) and float(parts[j]["h"]) < h:
					base = maxf(base, g + float(parts[j]["h"]) - 0.4)
			var c := _osm(b["c"], roof)
			_prism(poly, base, g + h, c, c.lightened(0.1), M_STONE, M_STONE)
			continue
		if spec.has("top"):
			h = minf(h, float(spec["top"]))
		var wall := glass
		var part_skin := skin
		if spec["key"] == "lim" and h > 100.0:
			part_skin = kit_glass_mode(GlassProfiles.LIM_OFFICES)
		var mapped_colour := str(b.get("c", "")).to_lower()
		if spec.get("mapped", false):
			wall = _osm(b["c"], glass)  # mapped in its own colours (Chałubińskiego 8's white ribs)
		elif h < top_h * 0.3 and h < 40.0:
			# The podium: the tower's glass, a step warmer and darker (Unit's: dark sloped glass).
			wall = Color(spec["podium"]) if spec.has("podium") \
					else glass.darkened(0.12).lerp(Color("#b8a88c"), 0.0 if spec.get("cool", false) else 0.15)
			if spec.has("podium_style"):
				part_skin = M_SKIN + float(spec["podium_style"]) / 16.0
		if spec.has("skins") and (spec["skins"] as Dictionary).has(mapped_colour):
			# A part's own cladding by its mapped colour (WTT's stone slab and dark glass).
			var sk: Array = spec["skins"][mapped_colour]
			wall = Color(sk[1])
			part_skin = M_SKIN + float(sk[0]) / 16.0
		if spec.has("scales") and mapped_colour in UNIT_SKIN_COLOURS:
			# Warsaw UNIT's Dragon Skin (F's photos, 2026-11-19): the podium box from the first floor
			# up wears the plate skin; the mapped piece under it is the glazed ground floor.
			wall = Color(spec["scales"]) if mh >= 8.5 else glass
			part_skin = M_SKIN + float(S_SCALES) / 16.0 if mh >= 8.5 else skin
		elif spec.has("scales") and mh > 20.0 and h - mh < 3.0:
			# the thin slab between the podium and the shaft: a silver fascia (Street View)
			wall = UNIT_FASCIA
			part_skin = M_STONE
		## Resolve opaque cladding after the mapped skins. WTT's drum has a real glass ring
		## from 162 to 171 m, at the same base height as the silver service cover.
		var wtt_glass: bool = spec["key"] == "wtt" and mapped_colour == "#2e404e"
		var crown_candidate := spec.has("crown_from") and mh >= float(spec["crown_from"]) - 0.5
		var crown := crown_candidate and not wtt_glass
		if crown:
			wall = Color(spec["crown"])
			## WTT's neutral S_TILE keeps its silver wash. Equal red and blue select
			## the blank tile face, with neither the warm slits nor the cool panes.
			part_skin = M_SKIN + float(S_TILE) / 16.0 if spec["key"] == "wtt" else M_STONE
		if not crown and part_skin == skin:
			if spec["key"] == "skyliner" and h >= 100.0:
				part_skin = kit_glass_mode(GlassProfiles.SKYLINER)
			elif spec["key"] == "unit" and mh >= tp.x - 0.5:
				part_skin = kit_glass_mode(GlassProfiles.UNIT)
		if not crown and spec["key"] != "zlota44" and int(part_skin) == int(M_SKIN):
			var part_use := use
			if spec["key"] == "babka":
				part_use = Use.FLAT
			elif spec["key"] == "lim":
				part_use = Use.SERVICE if mh >= 15.0 else Use.RETAIL
			elif spec["key"] == "jm":
				# Bright mapped pilasters are trim. The shaft spans both tenancies.
				part_use = Use.SERVICE if mapped_colour == "#bfbfc4" else (Use.MIXED if h > 40.0 else Use.LOBBY)
			part_skin = skin_use(roundi((part_skin - M_SKIN) * 16.0), part_use)
		if crown_candidate:
			## Keep the existing 6 cm offset where crown-level walls run on from the shaft.
			var proud := Geometry2D.offset_polygon(poly, 0.06)
			if proud.size() == 1:
				poly = proud[0]
		if tp.z > 0.0 and mh >= tp.x - 0.5:
			var s0: float = shrink.call(g + mh)
			var s1: float = shrink.call(g + h)
			if absf(s0 - s1) < 0.0005:
				poly = _scaled(poly, taper_c, s0)
			else:
				var p0 := _scaled(poly, taper_c, s0)
				var p1 := _scaled(poly, taper_c, s1)
				var keep_m := _mode
				_mode = part_skin
				var reference := poly if part_skin == kit_glass_mode(GlassProfiles.UNIT) else PackedVector2Array()
				_frustum(p0, base, p1, g + h, wall, Color.TRANSPARENT, reference)
				_mode = keep_m
				_cap(p1, g + h, roof)
				if spec.has("strips") and not crown and h >= 100.0:
					_tower_strips(poly, base + 2.0, g + h, Color(spec["strips"]), taper_c, s0, s1)
				continue
		if spec["key"] == "blekitny" and mh < 0.5 and h < 20.0:
			# Podium ground floor (0..4.6 m) is recessed behind the white stone colonnade & portals
			# (_blekitny_base): lift the blue S_GRID glass to 4.6 m and build a dark recessed core.
			base = g + 4.6
			_soffit(poly, g + 4.6, PAL_IRON)
			var core := Geometry2D.offset_polygon(poly, -1.45)
			if core.size() >= 1:
				for cp: PackedVector2Array in core:
					_prism(cp, g - 0.5, g + 4.6, PAL_IRON, Color(0, 0, 0, 0), M_STONE, M_STONE)
		elif spec["key"] == "blekitny" and mh > 2.5 and mh < 4.5 and h < 12.0:
			# Stepped west glass podium bays sit cleanly atop the 4.66 m ground canopy/colonnade.
			base = g + 4.70
			_soffit(poly, g + 4.70, PAL_IRON)
		if spec.get("crest", "") == "slope" and h >= top_h - 0.5:
			_sloped(poly, base, g + h, g + h - 24.0, wall, roof, skin)
		elif spec.has("slope_to") and not crown and h >= 100.0:
			_tower_cut(poly, base, g + h, spec, wall, roof, part_skin)
		else:
			_prism(poly, base, g + h, wall, roof, part_skin, M_STONE if crown else M_SKIN)
			if crown and spec.get("crown_sign", false) and h > sign_h and not small:
				sign_poly = poly  # the crown block's highest part (Skyliner's mast is taller)
				sign_h = h
			if spec.has("strips") and not crown and h >= 100.0:
				_tower_strips(poly, base + 2.0, g + h, Color(spec["strips"]))
			if spec.has("band") and h >= top_h - 0.5:
				_tower_band(poly, g + 8.5, g + 11.5, Color(spec["band"]))
				if spec.has("band_signs"):
					_ring_signs(poly, g, spec["band_signs"])
			if spec.get("crest", "") == "frame" and h >= top_h - 0.5:
				# Rondo 1: an open frame round the top, from the roof to 192 m.
				_prism(poly, g + h, g + 192.0, wall, Color(0, 0, 0, 0), M_SKIN + float(S_FRAME) / 16.0)
			if spec.get("chamfer", false) and h >= top_h - 0.5:
				_chamfered_top(poly, g + h, wall)
			if spec.has("patches") and h >= 100.0:
				_tower_patches(poly, base, g + h, Color(spec["patches"]))
			if spec.has("roof_plant") and h >= 60.0 and not crown:
				var roof_y := g + h
				_roof_plant(poly, func(_q: Vector2) -> float: return roof_y, int(spec["roof_plant"]))
			if spec.has("parapet") and h >= minf(top_h, float(spec.get("top", INF))) - 0.5:
				_tower_roof(poly, g + h, Color(spec["parapet"]), spec.get("plant", Vector2.ZERO),
						float(spec.get("screen", 0.0)), wall)
			if spec.get("the_roof", false) and h >= top_h - 0.5:
				_the_roof(poly, g + h)
		if mh < 2.0:
			_collide(poly)
	if spec.has("top"):
		top_h = minf(top_h, float(spec["top"]))
	if tp.z > 0.0:
		top_poly = _scaled(top_poly, taper_c, shrink.call(g + top_h))
	if not lifted.is_empty():
		_gate_hall(lifted, g, lift_h, float(spec["hall"]), Color("#2e4560"))
	if spec.has("skylight"):
		_podium_skylight(spec["skylight"][0], float(spec["skylight"][1]))
	for t: Array in site.get("terraces", []):
		_roof_terrace(t[0], float(t[1]), t[2])
	if spec["key"] == "wtt":
		_wtt_crown_slits(parts, g)
	if spec.has("scales"):
		_unit_skin_dress(parts, g)
	if spec.has("shops"):
		_shop_signs(parts, g, spec["shops"], spec.get("shops_dir", Vector2.ZERO))
	if sign_poly.size() >= 3:
		# The sign on the crown block, not on the shaft (_dusk_details skips it); a name of two
		# words on a narrow block goes in two rows, so the letters stay readable from the street.
		var words := str(spec["sign"]).split(" ")
		var narrow := _box_of([sign_poly]).size.length() < 40.0
		if words.size() > 1 and narrow:
			for n in words.size():
				_crown_signs(sign_poly, g + sign_h, words[n], spec.get("sign_col", DUSK_WARM), 4.0 + 7.0 * n, 0.85)
		else:
			_crown_signs(sign_poly, g + sign_h, str(spec["sign"]), spec.get("sign_col", DUSK_WARM), 4.0, 0.8)
	if spec["key"] == "blekitny":
		_blekitny_base(g)
		_blekitny_vault(blek_vault, g)
		_blekitny_roof(top_poly, g + top_h)
	if spec.get("babka", false) and (site["zone"] as Array).size() > 1:
		_babka_block(site["zone"][1], top_poly)
		_babka_gallery()
		_g = g
	_dusk_details(spec, top_poly, g, top_h)


# --- Mennica Legacy Tower (docs/landmarks/specs/mennica.md, 2026-12-22) ------------------------

## The bank's tower at Prosta 18, rebuilt from photos (Google's 3D view still shows the pit). Two
## L-shaped glass blades wrap a stepped body: the south-west one turns a round corner from the
## passage to Prosta and is the taller, the north-east one turns a round corner from the lane to
## the low wing. Where they pass each other, at the south-east and north-west corners, a recess of
## green glass runs up the whole height. Both blades' tops slope: 140 m at the south-east tip,
## 110 m at the north-west. Every bay of the wall is turned a little, so its edge stands out as a
## silver fin (the saw-tooth facade), and the south face steps out over every third floor towards
## its tip. A blade is (x, z, top over the ground), its plan the mapped outline.
const MN_SW := [Vector3(-2134.5, 101.5, 110.0), Vector3(-2128.5, 123.5, 120.0), Vector3(-2123.6, 141.5, 129.5),
		Vector3(-2121.9, 147.3, 131.0), Vector3(-2119.9, 150.3, 131.7), Vector3(-2117.0, 153.0, 132.2),
		Vector3(-2113.7, 154.8, 133.0), Vector3(-2109.2, 156.0, 134.0), Vector3(-2104.8, 156.6, 135.2),
		Vector3(-2100.3, 155.8, 136.8), Vector3(-2091.2, 152.8, 140.0)]
const MN_NE := [Vector3(-2088.9, 145.6, 133.0), Vector3(-2099.8, 104.6, 120.0), Vector3(-2101.4, 101.3, 118.6),
		Vector3(-2103.5, 98.6, 117.6), Vector3(-2107.1, 96.2, 116.3), Vector3(-2111.3, 94.6, 114.8),
		Vector3(-2117.0, 93.6, 112.8), Vector3(-2126.7, 92.2, 109.3), Vector3(-2134.3, 91.8, 106.5)]
const MN_SE_RECESS := [Vector2(-2093.9, 152.6), Vector2(-2095.2, 147.4)]
const MN_NW_RECESS := [Vector2(-2130.3, 100.4)]
## The glazed lobby under the shaft: its passage side is the copper-red stone wall, set in behind
## the columns; its lane side stands under the shaft's face.
const MN_LOBBY := [Vector2(-2129.3, 92.1), Vector2(-2128.0, 97.6), Vector2(-2126.1, 104.8), Vector2(-2126.6, 106.2),
		Vector2(-2116.3, 143.0), Vector2(-2113.9, 145.6), Vector2(-2111.5, 147.7), Vector2(-2108.0, 149.4),
		Vector2(-2104.7, 149.7), Vector2(-2102.0, 149.4), Vector2(-2092.8, 146.9), Vector2(-2089.3, 145.7),
		Vector2(-2100.1, 105.0), Vector2(-2103.5, 98.6), Vector2(-2107.1, 96.2), Vector2(-2111.3, 94.6),
		Vector2(-2117.0, 93.6), Vector2(-2126.7, 92.2)]
## The low north wing's free sides, from the shaft's north-west tip round to its north-east curve.
const MN_WING := [Vector2(-2129.3, 92.1), Vector2(-2129.8, 87.9), Vector2(-2130.2, 82.4), Vector2(-2130.1, 75.9),
		Vector2(-2129.5, 69.4), Vector2(-2111.5, 64.6), Vector2(-2099.8, 104.6)]
const MN_FLOOR := 3.72
const MN_BASE := 13.0       ## the shaft's underside
const MN_TIER := 11.16      ## three floors: the south face's step
const MN_TIERS := 10        ## under the crown
const MN_WING_TOP := 20.4
const MN_BAY := 2.7
const MN_TOOTH := 0.42      ## how far a bay's edge stands out
const MN_TOOTH_SOUTH := 0.2 ## the south face's shallower turn
const MN_STRIP := 0.5       ## a fin's width on the flat faces
const MN_STEP := 0.45       ## how far each tier's tip steps out over the one below
const MN_FIN := Color("#c6ced4")
const MN_CROWN := Color("#55718c")      ## the screens over the last floor: the glass with sky behind it
const MN_RECESS := Color("#2f6664")
const MN_SCREEN := Color("#8b949b")     ## the crown screens' backs
const MN_DECK := Color("#b9bdbd")
const MN_DRUM := Color("#7c858d")


func _build_mennica(zone: PackedVector2Array, spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var glass := Color(spec["glass"])
	var skin := skin_use(int(spec["style"]), Use.OFFICE)
	var keep := _mode
	var plan := PackedVector2Array()
	for row: Vector3 in MN_SW:
		plan.append(Vector2(row.x, row.y))
	for q: Vector2 in MN_SE_RECESS:
		plan.append(q)
	for row: Vector3 in MN_NE:
		plan.append(Vector2(row.x, row.y))
	for q: Vector2 in MN_NW_RECESS:
		plan.append(q)
	_mn_blade(MN_SW, true, glass, skin)
	_mn_blade(MN_NE, false, glass, skin)
	_mn_recess([_mn_at(MN_SW, 10), MN_SE_RECESS[0], MN_SE_RECESS[1], _mn_at(MN_NE, 0)], 130.0, skin)
	_mn_recess([_mn_at(MN_NE, 8), MN_NW_RECESS[0], _mn_at(MN_SW, 0)], 106.5, skin)
	_mode = M_STONE
	_soffit(plan, _g + MN_BASE, Color("#8d9296"))
	_mn_decks(plan)
	_mn_base(spec)
	_mn_wing(glass, skin)
	_mn_signs(str(spec["sign"]), spec["sign_col"])
	for lamp: Vector3 in [Vector3(-2092.6, 152.6, 139.6), Vector3(-2090.4, 144.0, 132.2), Vector3(-2132.8, 93.0, 106.0)]:
		_red_lamp(_square(Vector2(lamp.x, lamp.y), 0.35), _g + lamp.z, _g + lamp.z + 1.0)
	_mode = keep


func _mn_at(blade: Array, i: int) -> Vector2:
	return Vector2(blade[i].x, blade[i].y)


## The blade cut into even bays: [plan point, top], `n + 1` of them.
func _mn_bays(blade: Array) -> Array[Vector3]:
	var total := 0.0
	for i in blade.size() - 1:
		total += _mn_at(blade, i).distance_to(_mn_at(blade, i + 1))
	var n := roundi(total / MN_BAY)
	var out: Array[Vector3] = []
	var seg := 0
	var done := 0.0
	for k in n + 1:
		var want := total * k / n
		var l := _mn_at(blade, seg).distance_to(_mn_at(blade, seg + 1))
		while seg < blade.size() - 2 and done + l < want - 0.001:
			done += l
			seg += 1
			l = _mn_at(blade, seg).distance_to(_mn_at(blade, seg + 1))
		out.append((blade[seg] as Vector3).lerp(blade[seg + 1], clampf((want - done) / l, 0.0, 1.0)))
	return out


## One glass blade, bay by bay. A bay is one flat pane whose one edge stands MN_TOOTH out and a
## silver return at that edge; the round corner's bays lie flush. On the south face (`steps`) the
## bays are cut at every third floor and each tier leans further out towards the tip.
func _mn_blade(blade: Array, steps: bool, glass: Color, skin: float) -> void:
	var bays := _mn_bays(blade)
	var n := bays.size() - 1
	for k in n:
		var a := Vector2(bays[k].x, bays[k].y)
		var b := Vector2(bays[k + 1].x, bays[k + 1].y)
		var top := (bays[k].z + bays[k + 1].z) * 0.5
		var along := (b - a).normalized()
		var out := Vector2(-along.y, along.x)
		# The south face: how far along it towards the tip (0 to 1); the west face's fins look south.
		var south := clampf(inverse_lerp(-2113.7, -2091.2, a.x), 0.0, 1.0) if steps else 0.0
		var south_b := clampf(inverse_lerp(-2113.7, -2091.2, b.x), 0.0, 1.0) if steps else 0.0
		var on_curve := (steps and a.y > 140.5 and a.x < -2111.0) or (not steps and a.y < 104.0 and a.x > -2108.0)
		var tooth := 0.0 if on_curve else (MN_TOOTH_SOUTH if south_b > 0.0 else MN_TOOTH)
		var fin_ahead := steps and a.y < 141.5
		var u := k * MN_BAY
		var cuts: Array[float] = [MN_BASE]
		if south_b > 0.0:
			for t in range(1, MN_TIERS + 1):
				cuts.append(MN_BASE + MN_TIER * t)
		cuts.append(top)
		# Over the last whole floor the blade is an open screen: no rooms, so no lit windows.
		var screen := minf(MN_BASE + MN_FLOOR * floorf((top - 3.2 - MN_BASE) / MN_FLOOR), MN_BASE + MN_TIER * MN_TIERS)
		for t in cuts.size() - 1:
			var pa := a + out * (MN_STEP * t * south + (0.0 if fin_ahead else tooth))
			var pb := b + out * (MN_STEP * t * south_b + (tooth if fin_ahead else 0.0))
			if cuts[t] < screen - 0.1:
				_mn_skin_face(pa, pb, cuts[t], minf(cuts[t + 1], screen), out, glass, skin, u, top)
			if cuts[t + 1] > screen + 0.1:
				_mode = M_STONE
				_mn_plain(pa, pb, maxf(cuts[t], screen), cuts[t + 1], out, MN_CROWN)
			var e := pb if fin_ahead else pa
			var foot := e - out * tooth
			# The fin's own face, a silver strip on the pane's outer edge up to the blade's top.
			var strip := MN_STRIP * (0.45 if on_curve or south_b > 0.0 else 1.0)
			var inward := (pa - pb).normalized() * strip if fin_ahead else (pb - pa).normalized() * strip
			_mode = M_STONE
			_mn_plain(e + out * 0.04, e + inward + out * 0.04, cuts[t], cuts[t + 1], out, MN_FIN)
			if tooth > 0.0:
				_mode = M_STONE
				_mn_plain(foot, e, cuts[t], cuts[t + 1], along if fin_ahead else -along, MN_FIN)
			if t > 0:
				# The tier's underside where it overhangs the one below: a silver lip.
				_mode = M_STONE
				var lip := MN_STEP + 0.12
				_mn_plain(pa + out * 0.1, pb + out * 0.1, cuts[t], cuts[t] + 0.45, out, MN_FIN)
				var inner := _v3(pb - out * lip * south_b, cuts[t])
				if south > 0.0:
					_quad(_v3(pa, cuts[t]), _v3(pb, cuts[t]), inner, _v3(pa - out * lip * south, cuts[t]), Vector3.DOWN, MN_FIN)
				else:
					_tri(_v3(pa, cuts[t]), _v3(pb, cuts[t]), inner, Vector3.DOWN, MN_FIN,
							Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		# The screen's back, seen from above over the roof decks.
		var tier := MN_STEP * float(cuts.size() - 2)
		_mode = M_STONE
		_mn_plain(a + out * (tier * south - 0.15), b + out * (tier * south_b - 0.15), _mn_deck_at((a + b) * 0.5), top, -out, MN_SCREEN)
		if south_b > 0.99:
			# The tip's own edge: the blade is a thin screen past the recess.
			for t in cuts.size() - 1:
				var edge := b + out * MN_STEP * t
				_mn_plain(edge, edge - out * (MN_STEP * t + 0.6), cuts[t], cuts[t + 1], along, MN_FIN)


func _v3(p: Vector2, h: float) -> Vector3:
	return Vector3(p.x, _g + h, p.y)


## One flat face of the shaft in the tower skin, which draws the floors and mullions itself. The skin's
## floors are 3.8 m, so the face's height is scaled from the shaft's foot to this tower's 3.72 m, and
## the skin's hairline mullion falls twice in a bay.
func _mn_skin_face(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, col: Color, mode: float, u: float, top: float) -> void:
	var u0 := u * 2.4 / 1.35
	var bays := a.distance_to(b) / MN_BAY
	var u1 := u0 + 4.79 * (1.0 if absf(bays - 1.0) < 0.1 else bays)  # a whole bay ends before its neighbour's line
	var s := 3.8 / MN_FLOOR
	var v0 := (y0 - MN_BASE) * s + 11.4
	var v1 := (y1 - MN_BASE) * s + 11.4
	_mode = mode
	_quad(_v3(a, y0), _v3(b, y0), _v3(b, y1), _v3(a, y1), Vector3(out.x, 0.0, out.y), col,
			Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), top)


func _mn_plain(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, col: Color) -> void:
	_quad(_v3(a, y0), _v3(b, y0), _v3(b, y1), _v3(a, y1), Vector3(out.x, 0.0, out.y).normalized(), col)


## A corner recess: green glass from the shaft's foot to `top`, `pts` running with the plan ring.
func _mn_recess(pts: Array, top: float, skin: float) -> void:
	var u := 0.0
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var along := (b - a).normalized()
		_mn_skin_face(a, b, MN_BASE, top, Vector2(-along.y, along.x), MN_RECESS, skin, u, top)
		u += a.distance_to(b)


## How far south of the north-west corner a point lies, along the shaft's long side.
func _mn_south(p: Vector2) -> float:
	return (p - Vector2(-2134.5, 101.5)).dot(Vector2(0.263, 0.965))


const MN_DECKS := [[-20.0, 102.3], [-1.5, 106.0], [10.0, 109.7], [18.5, 113.4], [41.0, 126.0]]


func _mn_deck_at(p: Vector2) -> float:
	var h: float = MN_DECKS[0][1]
	for d: Array in MN_DECKS:
		if _mn_south(p) > float(d[0]) - 2.0:
			h = d[1]
	return h - 4.0


## The roof: the floors step up to the south behind the sloping screens, and the plant stands in
## two nested ovals with sloping rims.
func _mn_decks(plan: PackedVector2Array) -> void:
	_mode = M_STONE
	var u := Vector2(0.263, 0.965)
	var w := Vector2(0.965, -0.263)
	var o := Vector2(-2134.5, 101.5)
	for i in MN_DECKS.size():
		var s0: float = MN_DECKS[i][0]
		var s1: float = MN_DECKS[i + 1][0] if i + 1 < MN_DECKS.size() else 90.0
		var h: float = MN_DECKS[i][1]
		# Each step's edge bends south towards the round north-east corner.
		var band := PackedVector2Array([o + u * s0 - w * 20.0, o + u * s0 + w * 19.0, o + u * (s0 + 3.0) + w * 26.0,
				o + u * (s0 + 9.0) + w * 32.0, o + u * (s0 + 9.0) + w * 60.0, o + u * (s1 + 9.0) + w * 60.0,
				o + u * (s1 + 9.0) + w * 32.0, o + u * (s1 + 3.0) + w * 26.0, o + u * s1 + w * 19.0, o + u * s1 - w * 20.0])
		for piece in Geometry2D.intersect_polygons(plan, band):
			_cap(piece, _g + h, MN_DECK)
		if i == 0:
			continue
		var edge := Geometry2D.intersect_polyline_with_polygon(band.slice(0, 5), plan)
		for line in edge:
			for k in line.size() - 1:
				var d := (line[k + 1] - line[k]).normalized()
				var n := Vector2(d.y, -d.x)
				_mn_plain(line[k], line[k + 1], float(MN_DECKS[i - 1][1]), h, n if n.dot(u) < 0.0 else -n, MN_SCREEN)
	var rim := func(p: Vector2, lift: float) -> float:
		return minf(116.0 + (_mn_south(p) - 14.5) * 0.36 + ((p - o).dot(w) - 3.0) * 0.2, 131.5) + lift
	var outer := _mn_oval(o + u * 33.5 + w * 16.2, u, w, 19.0, 13.0, 11.0)
	var inner := _mn_oval(o + u * 34.0 + w * 15.6, u, w, 13.0, 7.6, 7.0)
	var c := _centre(inner)
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var ia := inner[i]
		var ib := inner[(i + 1) % inner.size()]
		var out := _out(outer, a, b)
		var n := Vector3(out.x, 0.0, out.y)
		_quad(_v3(a, 105.0), _v3(b, 105.0), _v3(b, rim.call(b, 0.0)), _v3(a, rim.call(a, 0.0)), n, MN_DRUM)
		_quad(_v3(a, rim.call(a, 0.0)), _v3(b, rim.call(b, 0.0)), _v3(ib, rim.call(ib, 0.0)), _v3(ia, rim.call(ia, 0.0)),
				Vector3.UP, MN_DRUM.lightened(0.28))
		_quad(_v3(ia, rim.call(ia, 0.0)), _v3(ib, rim.call(ib, 0.0)), _v3(ib, rim.call(ib, 3.4)), _v3(ia, rim.call(ia, 3.4)), n, MN_DRUM)
		_quad(_v3(ia, rim.call(ia, 0.4)), _v3(ib, rim.call(ib, 0.4)), _v3(ib, rim.call(ib, 3.4)), _v3(ia, rim.call(ia, 3.4)), -n, MN_SCREEN)
		_tri(_v3(ia, rim.call(ia, 0.4)), _v3(ib, rim.call(ib, 0.4)), _v3(c, rim.call(c, 0.4)), Vector3.UP, MN_DRUM.darkened(0.2),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# The plant between the rims: coolers and air units in rows across the oval.
	for unit: Vector3 in [Vector3(-8.0, 0.0, 1.6), Vector3(-3.0, 0.5, 1.2), Vector3(2.0, 0.0, 1.4), Vector3(7.0, 0.0, 1.0)]:
		var p := c + u * unit.x + w * unit.y
		var box := PackedVector2Array([p - w * 4.6 - u * 1.3, p + w * 4.6 - u * 1.3, p + w * 4.6 + u * 1.3, p - w * 4.6 + u * 1.3])
		var y: float = rim.call(p, 0.0)
		_prism(box, _g + y - 0.8, _g + y + 0.4 + unit.z, MN_FIN.darkened(0.15), MN_FIN, M_STONE, M_STONE)


## A rounded rectangle, long side along `u`, three points to a corner.
func _mn_oval(c: Vector2, u: Vector2, w: Vector2, half_u: float, half_w: float, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in 4:
		var su := 1.0 if q < 2 else -1.0
		var sw := 1.0 if q == 0 or q == 3 else -1.0
		for k in 4:
			var ang := PI * 0.5 * (q + k / 3.0)
			out.append(c + u * (su * (half_u - r)) + w * (sw * (half_w - r)) + (w * cos(ang) + u * sin(ang)) * r)
	return out


## The ground: the lobby under the shaft, the round steel columns along the passage and Prosta.
func _mn_base(spec: Dictionary) -> void:
	var lobby := _ic_ring(MN_LOBBY)
	var copper := Color(spec["lobby"])
	var run := 0.0
	for i in lobby.size():
		var a := lobby[i]
		var b := lobby[(i + 1) % lobby.size()]
		var out := _out(lobby, a, b)
		if i < 12:  # the north side stands against the low wing
			var stone := out.x < -0.5
			_mode = M_STONE if stone else M_PAVILION
			if stone:
				kit_flood(FLOOD_WARM)
			_wall(a, b, _g - 0.4, _g + MN_BASE, out, copper if stone else Color("#5b7383"), run)
			_flood = false
		run += a.distance_to(b)
	_collide(lobby)
	_mode = M_LAMP
	# The line of light where the copper wall meets the soffit.
	_wall(MN_LOBBY[3] + Vector2(-0.1, 0.03), MN_LOBBY[4] + Vector2(-0.1, 0.03), _g + 12.3, _g + 12.6,
			_out(lobby, MN_LOBBY[3], MN_LOBBY[4]), Color("#ffd9a0"))
	var steel := Color(spec["columns"])
	for b: Dictionary in _parts_in(_mn_zone(), func(q: Dictionary) -> bool: return absf(float(q["h"]) - MN_BASE) < 0.5):
		var poly := _pts(b["p"])
		if _box_of([poly]).size.length() < 9.0:
			var post := _circle(_centre(poly), 0.6, 8)
			_prism(post, _g - 0.4, _g + MN_BASE, steel, Color(0, 0, 0, 0), M_STONE, M_STONE)
			_collide(post)


func _mn_zone() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-2136.0, 90.0), Vector2(-2086.0, 90.0), Vector2(-2086.0, 160.0), Vector2(-2136.0, 160.0)])


## The five-storey wing towards Pereca: glass to the ground, the lane and Pereca sides saw-toothed
## like the shaft, a garden on its roof with a small white pavilion.
func _mn_wing(glass: Color, skin: float) -> void:
	var run := 0.0
	for i in MN_WING.size() - 1:
		var a: Vector2 = MN_WING[i]
		var b: Vector2 = MN_WING[i + 1]
		var l := a.distance_to(b)
		var along := (b - a) / l
		var out := Vector2(along.y, -along.x)
		var n := maxi(1, roundi(l / MN_BAY)) if i >= 4 else 1
		var tooth := MN_TOOTH if i >= 4 else 0.0
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			# The fins look south on the lane side and west on Pereca's.
			var ahead := i == 5
			var pa := p + out * (0.0 if ahead else tooth)
			var pb := q + out * (tooth if ahead else 0.0)
			_mn_skin_face(pa, pb, -0.4, MN_WING_TOP + 1.0, out, glass, skin, run, MN_WING_TOP + 1.0)
			_mode = M_STONE
			if tooth > 0.0:
				var e := pb if ahead else pa
				_mn_plain(e - out * tooth, e, -0.4, MN_WING_TOP + 1.0, along if ahead else -along, MN_FIN)
			run += MN_BAY
		_mode = M_STONE
		_mn_plain(a - out * 0.15, b - out * 0.15, MN_WING_TOP, MN_WING_TOP + 1.0, -out, MN_SCREEN)
	var roof := _ic_ring(MN_WING)
	for k in range(1, 7):
		roof.append(_mn_at(MN_NE, k))
	_mode = M_STONE
	_cap(roof, _g + MN_WING_TOP, MN_DECK.lightened(0.15))
	_collide(roof)
	# The roof garden's beds and pavilion (orthophoto), as [centre, half length, half depth].
	var u := Vector2(-0.966, 0.258)
	var w := Vector2(0.281, 0.960)
	for bed: Array in [[Vector2(-2126.6, 74.5), 1.9, 4.0], [Vector2(-2120.5, 80.5), 3.4, 2.0], [Vector2(-2111.6, 83.4), 3.6, 2.6],
			[Vector2(-2126.8, 87.6), 1.8, 2.2], [Vector2(-2110.3, 71.4), 1.4, 3.0], [Vector2(-2105.4, 91.0), 1.3, 3.6]]:
		var at: Vector2 = bed[0]
		var hu: float = bed[1]
		var hw: float = bed[2]
		var box := PackedVector2Array([at - u * hu - w * hw, at + u * hu - w * hw, at + u * hu + w * hw, at - u * hu + w * hw])
		_prism(box, _g + MN_WING_TOP, _g + MN_WING_TOP + 0.7, Color("#6d7462"), Color("#5f7a43"), M_STONE, M_STONE)
	var pav := Vector2(-2117.4, 70.6)
	_prism(PackedVector2Array([pav - u * 4.0 - w * 1.8, pav + u * 4.0 - w * 1.8, pav + u * 4.0 + w * 1.8, pav - u * 4.0 + w * 1.8]),
			_g + MN_WING_TOP, _g + MN_WING_TOP + 3.0, Color("#c9cdca"), Color("#e4e6e4"), M_STONE, M_STONE)


## The bank's white name on both blades' crowns by the south-east corner: [left end, right end,
## how far each end's glass stands out over the plan, the letters' foot].
func _mn_signs(word: String, col: Color) -> void:
	for row: Array in [[Vector2(-2106.4, 156.5), Vector2(-2093.4, 153.5), 2.5, 5.2, 128.4], [Vector2(-2090.0, 141.6), Vector2(-2092.7, 131.3), 0.0, 0.0, 122.6]]:
		var d := ((row[1] as Vector2) - (row[0] as Vector2)).normalized()
		var out := Vector2(-d.y, d.x)
		var a: Vector2 = (row[0] as Vector2) + out * (float(row[2]) + MN_TOOTH)
		var b: Vector2 = (row[1] as Vector2) + out * (float(row[3]) + MN_TOOTH)
		d = (b - a).normalized()
		out = Vector2(-d.y, d.x)
		var p := (a + b) * 0.5
		signs.append([word, Vector3(p.x, _g + float(row[4]), p.y), Vector3(out.x, 0.0, out.y), a.distance_to(b) / Neon.length_of(word), col])


# --- InterContinental and the Warsaw Financial Centre (F's photos, 2026-11-08) ---------------

## Emilii Plater 49. The mapped diagonal void opens off the Plater and north faces;
## the same line reappears above the flat crown as a tapered, freestanding fin.
const IC_SHAFT := [Vector2(-1455.3, 157.9), Vector2(-1444.6, 186.8),
		Vector2(-1474.6, 198.4), Vector2(-1485.5, 169.0)]
const IC_CUT_NORTH := Vector2(-1471.2, 163.7)
const IC_VOID_FLOOR := 16.5
const IC_VOID_CEILING := 69.3
const IC_DECK := 153.2
const IC_RIM := 154.0
const IC_TOP := 164.0
const IC_GLASS := Color("#74958f")     ## vision glass, Commons 1 and Palace-side 3D views
const IC_PANEL := Color("#abc0ba")     ## pale mint opaque cladding between paired windows
const IC_FRAME := Color("#d6dbd6")     ## silver cladding and transoms
const IC_STONE := Color("#c3b9a6")     ## beige podium stone and terrace upstands
const IC_BACK := Color("#c4c3b8")      ## pale stone inside the notch
const IC_SOFFIT := Color("#626963")   ## deep shade under the cantilever
const IC_RECESS := Color("#465451")   ## shadow behind the crown and in the transfer grille
const IC_DECK_COL := Color("#a6a49a") ## weathered roof membrane, ortho and LoD2
const IC_LOBBY_GLASS := Color("#527d75")


func _ic_ring(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(q)
	return out


func _build_interkonti(zone: PackedVector2Array, spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var shaft := _ic_ring(IC_SHAFT)
	var cut_south := shaft[1].move_toward(shaft[2], 2.0)
	var cut_north := Geometry2D.get_closest_point_to_segment(IC_CUT_NORTH, shaft[3], shaft[0])
	var column_east := shaft[0].move_toward(shaft[1], 5.2)
	var column_north := shaft[0].move_toward(shaft[3], 4.8)
	_ic_podium(kit_ccw(zone), shaft)
	_ic_shaft(shaft, cut_north, cut_south, column_east, column_north)
	_ic_roof(shaft, str(spec["sign"]))
	_ic_gap(shaft, cut_north, cut_south, column_east, column_north)


## Continuous register on the four faces. The lower cuts inherit the bay origin from
## the full face above so the panels stay aligned across the transfer level.
func _ic_shaft(shaft: PackedVector2Array, cut_north: Vector2, cut_south: Vector2,
		column_east: Vector2, column_north: Vector2) -> void:
	var g := _g
	for i in shaft.size():
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var w := kit_front_out(a, b, _out(shaft, a, b))
		var lo := 0.0
		var hi := w
		match i:
			0:
				_ic_clad_strip(_local(column_east).x, w, IC_VOID_FLOOR, IC_VOID_CEILING, IC_PANEL)
				hi = 0.0
			1:
				hi = _local(cut_south).x
			3:
				lo = _local(cut_north).x
				_ic_clad_strip(0.0, _local(column_north).x, IC_VOID_FLOOR, IC_VOID_CEILING, IC_PANEL)
		if i == 2:
			_ic_rear_shaft(w, IC_VOID_FLOOR, IC_VOID_CEILING)
			_ic_rear_shaft(w, 74.1, 142.5)
		else:
			if hi > lo:
				kit_hotel_curtain(lo, hi, g + IC_VOID_FLOOR, g + IC_VOID_CEILING, 8, IC_GLASS, IC_PANEL, IC_FRAME)
			var glazed := w * 0.77 if i == 0 else w
			kit_hotel_curtain(0.0, glazed, g + 74.1, g + 142.5, 8, IC_GLASS, IC_PANEL, IC_FRAME)
			if i == 0:
				_ic_clad_strip(glazed, w, 74.1, 142.5, IC_PANEL)
		# Pale transfer storey with a narrow mechanical slot. Its pale fascia over
		# the opening continues around the occupied faces.
		_kquad(0.0, w, g + IC_VOID_CEILING, g + 74.1, 0.0, IC_FRAME)
		_kquad(0.65, w - 0.65, g + 72.25, g + 73.55, 0.06, IC_RECESS, skin_use(S_DARK, Use.SERVICE))
		if i in [0, 3]:
			kit_face(-0.08)
			kit_edge_line(Vector2(0.25, g + 69.68), Vector2(w - 0.25, g + 69.68),
					Color("#d4b58c"), 0.25, M_NIGHT_LAMP)


## The west service wall has shallow continuous sill lines and only three
## stacks of windows, with the narrow stair stack at the centre.
func _ic_rear_shaft(w: float, low: float, high: float) -> void:
	var y0 := _g + low
	var y1 := _g + high
	_kquad(0.0, w, y0, y1, 0.0, IC_PANEL.darkened(0.16))
	var sills: Array[float] = []
	for floor_index in range(ceili((low - IC_VOID_FLOOR - 0.7) / 3.8), ceili((high - IC_VOID_FLOOR - 1.95) / 3.8)):
		var sill := _g + IC_VOID_FLOOR + 3.8 * floor_index + 0.7
		sills.append(sill)
		_kquad(0.15, w - 0.15, sill - 0.3, sill - 0.05, 0.06, IC_FRAME.darkened(0.1))
	kit_panes([w * 0.095, w * 0.905], sills, 2.25, 1.25, IC_GLASS.darkened(0.32), 0.06)
	kit_panes([w * 0.5], sills, 1.05, 1.25, IC_GLASS.darkened(0.42), 0.06)


## Solid cladding on the three sides of the pier and the blind vertical
## strip above it on the Plater elevation.
func _ic_clad_strip(u0: float, u1: float, low: float, high: float, colour: Color) -> void:
	_kquad(u0, u1, _g + low, _g + high, 0.0, colour)
	var rows := ceili((high - low - 0.95) / 3.8)
	for row in rows:
		var sill := _g + low + 3.8 * row
		_kquad(u0, u1, sill + 0.7, sill + 0.95, 0.06, IC_FRAME)


## The base tiers are all within the hotel plot. Keep the lower deck under the
## void and put the higher terraces around the occupied part of the shaft.
func _ic_podium(zone: PackedVector2Array, shaft: PackedVector2Array) -> void:
	var g := _g
	_prism(zone, g - 0.55, g + IC_VOID_FLOOR, IC_STONE, IC_DECK_COL.darkened(0.15), M_STONE, M_STONE)
	_collide(zone)
	kit_front(shaft[1], shaft[0])
	var west := _lrect(Rect2(-7.4, -40.0, 39.6, 7.6))
	var south := _lrect(Rect2(-7.4, -31.8, 7.2, 23.4))
	_prism(west, g + IC_VOID_FLOOR, g + 19.6, IC_STONE, IC_DECK_COL)
	_prism(south, g + IC_VOID_FLOOR, g + 23.5, IC_STONE, PAL_ROOF_GRAVEL)
	kit_terrace_rail(west, g + 19.6, 1.0, IC_PANEL, IC_FRAME, 0.28)
	kit_terrace_rail(south, g + 23.5, 1.0, IC_PANEL, IC_FRAME, 0.28)
	_lbox(20.5, -35.9, 9.0, 2.2, g + 19.6, g + 21.25, PAL_ROOF_GREY)
	for u: float in [14.0, 18.0, 22.0, 26.0]:
		_lbox(u, -35.9, 1.15, 1.42, g + 21.25, g + 21.75, PAL_ALUMINIUM)
	_lbox(-4.8, -23.0, 1.0, 4.3, g + 23.5, g + 24.65, IC_DECK_COL)
	# A glazed upper corner volume wraps the lower terrace at the Plater jog.
	var corner := _lrect(Rect2(-7.0, -8.0, 7.7, 7.5))
	_prism(corner, g + IC_VOID_FLOOR, g + 20.0, IC_PANEL, PAL_ROOF_PALE)
	for i in [0, 1, 2]:
		var a := corner[i]
		var b := corner[i + 1]
		var w := kit_front_out(a, b, _out(corner, a, b))
		kit_curtain_grid(0.25, w - 0.25, [g + 16.75, g + 19.65], 4, IC_LOBBY_GLASS,
				IC_FRAME, [], M_PAVILION, 0.25, 0.25)
	kit_front(shaft[1], shaft[0])
	_lbox(-5.45, -2.92, 1.2, 1.3, g + 20.0, g + 22.1, IC_PANEL, M_GLASS, PAL_ROOF_PALE)
	for i in zone.size():
		var a := zone[i]
		var b := zone[(i + 1) % zone.size()]
		var out := _out(zone, a, b)
		var w := kit_front_out(a, b, out)
		_ic_street_face(w, out)


func _ic_street_face(w: float, out: Vector2) -> void:
	var g := _g
	var north := out.y < -0.65 and w >= 10.0
	var south := out.y > 0.65 and w >= 10.0
	if not north and not south:
		_kquad(0.05, w - 0.05, g - 0.5, g + 1.0, 0.125, PAL_DARK_GRANITE)
	if w < 10.0:
		kit_curtain_grid(0.35, w - 0.35, [g + 0.8, g + 4.65, g + 8.45, g + 12.25, g + 16.15],
				3, IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.25, 0.25)
		return
	# Glass between the stone piers at the pavement, with a different ground
	# floor on each street elevation.
	if out.x > 0.65:
		kit_curtain_grid(3.25, w - 3.0, [g + 0.85, g + 4.8, g + 8.7, g + 12.7, g + 15.85],
				12, IC_LOBBY_GLASS, IC_PANEL, [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
					Vector2i(9, 1), Vector2i(10, 1)], M_PAVILION, 0.25, 0.26)
		kit_pleated_canopy(3.25, w - 3.0, g + 15.1, 5, 2.2, 1.55, IC_PANEL, IC_FRAME)
		kit_face(-0.12)
		kit_canopy(w * 0.43, g + 4.4, 2.85, 2.7, IC_PANEL, IC_STONE)
		return
	if north:
		var entry := w * 0.45
		_kquad(0.05, entry - 4.7, g - 0.5, g + 1.0, 0.125, PAL_DARK_GRANITE)
		_kquad(entry + 4.7, w - 0.05, g - 0.5, g + 1.0, 0.125, PAL_DARK_GRANITE)
		kit_canopy(entry, g + 4.4, 5.5, 3.2, IC_FRAME, IC_STONE)
		kit_face(0.06)
		kit_curtain_grid(entry - 4.7, entry + 4.7, [g + 0.12, g + 3.0, g + 6.05], 5,
				IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.25, 0.25, true)
		kit_face(0.0)
		kit_curtain_grid(entry + 6.3, w - 1.2, [g + 0.75, g + 4.8], 5,
				IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.25)
		kit_curtain_grid(1.25, w - 1.25, [g + 7.25, g + 11.25, g + 15.0],
				12, IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.25, 0.26)
		return
	if out.x < -0.65:
		kit_slab_cladding(0.6, 11.0, g + 5.0, g + 15.6, 2.8, 4.0, [IC_STONE, PAL_WARM_GRANITE])
		kit_curtain_grid(12.0, w - 1.25, [g + 0.8, g + 4.7, g + 8.5, g + 12.4, g + 15.9],
				5, IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.28, 0.32)
		kit_shop_pane(6.1, g + 0.6, g + 3.8, 2.5, PAL_GREY_GRANITE, IC_LOBBY_GLASS)
		return
	# The south elevation carries service shutters below the tall louvred
	# panel. Clear glass is confined to the end beside Plater.
	var loading := w * 0.51
	_kquad(0.05, loading - 4.3, g - 0.5, g + 1.0, 0.125, PAL_DARK_GRANITE)
	_kquad(loading + 4.3, w - 0.05, g - 0.5, g + 1.0, 0.125, PAL_DARK_GRANITE)
	kit_door(loading, g, 5.0, 4.3, PAL_GREY_GRANITE, PAL_DARK_DOOR)
	_kquad(w * 0.29, w - 0.8, g + 6.5, g + 13.4, 0.06, IC_RECESS, skin_use(S_DARK, Use.SERVICE))
	for sill: float in [7.3, 8.55, 9.8, 11.05, 12.3]:
		_kquad(w * 0.30, w - 0.9, g + sill, g + sill + 0.27, 0.12, IC_PANEL)
	kit_curtain_grid(0.7, w * 0.26, [g + 0.8, g + 4.95, g + 9.0, g + 13.05, g + 16.2],
			4, IC_LOBBY_GLASS, IC_FRAME, [], M_PAVILION, 0.25, 0.28)


## The roof line is level. Only the diagonal blade rises to the mapped 164 m.
## The dark top openings are two inset mechanical runs and the adjacent tall glass.
func _ic_roof(shaft: PackedVector2Array, word: String) -> void:
	var g := _g
	var technical := _ring_out(shaft, -0.68)
	_strip(technical, shaft, g + 142.5, IC_PANEL)
	_prism(technical, g + 142.5, g + IC_DECK, IC_RECESS, Color.TRANSPARENT)
	for i in shaft.size():
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var w := kit_front_out(a, b, _out(shaft, a, b))
		for y: float in [142.5, 146.1, 150.1]:
			kit_ledge(0.2, w - 0.2, g + y, 0.45, IC_PANEL, 0.28)
		kit_curtain_grid(w * 0.46, w - 0.6, [g + 146.6, g + 150.1, g + IC_DECK], 8,
				IC_LOBBY_GLASS, IC_PANEL, [], M_PAVILION, 0.25, 0.25)
		for k in 8:
			var u := w * 0.46 * (k + 0.5) / 8.0
			_kquad(u - 0.15, u + 0.15, g + 146.55, g + IC_DECK, 0.06, IC_PANEL)
		for y: float in [147.4, 148.35, 149.3, 151.0, 151.9, 152.8]:
			_kquad(0.45, w * 0.46 - 0.25, g + y, g + y + 0.28, -0.35, PAL_DARK_STEEL)
		if i in [0, 1]:
			kit_face(0.10)
			kit_letters(word, w * 0.5, g + 143.15, 2.05, Color("#e3c492"), M_LAMP)
			kit_face(-0.08)
			kit_edge_line(Vector2(0.6, g + 153.68), Vector2(w - 0.6, g + 153.68),
					Color("#d6a97d"), 0.25, M_NIGHT_LAMP)
	kit_front(shaft[1], shaft[0])
	_cap(shaft, g + IC_DECK, IC_DECK_COL)
	# The low roof edge sits over the face. The dark walking strip runs inside the rim.
	_prism(shaft, g + IC_DECK, g + IC_RIM, IC_FRAME, Color.TRANSPARENT)
	var inboard := _ring_out(shaft, -0.6)
	_strip(inboard, shaft, g + IC_RIM, IC_FRAME)
	for i in inboard.size():
		var a := inboard[i]
		var b := inboard[(i + 1) % inboard.size()]
		_wall(a, b, g + IC_DECK, g + IC_RIM, -_out(inboard, a, b), IC_PANEL)
	_lbox(21.5, -21.4, 7.6, 4.25, g + IC_DECK, g + 157.0, PAL_ROOF_GREY, M_STONE, PAL_ROOF_PALE)
	_lbox(22.5, -23.4, 4.45, 1.25, g + 157.0, g + 158.0, PAL_ALUMINIUM)
	_lbox(8.5, -23.4, 4.0, 5.8, g + IC_DECK, g + 154.7, PAL_ROOF_GREY)
	for u: float in [6.1, 8.5, 10.9]:
		_lbox(u, -23.4, 1.02, 4.8, g + 154.7, g + 155.3, PAL_ALUMINIUM)
		for v: float in [-27.0, -24.6, -22.2, -19.8]:
			_cap_piece(_circle(_w(u, v), 0.83, 6), g + 155.36, IC_RECESS)
	_lbox(20.0, -3.35, 8.2, 0.6, g + IC_DECK, g + 153.65, PAL_ROOF_DARK)
	# Cradle and outreach jib on the Plater side.
	_lbox(24.7, -3.35, 1.6, 0.5, g + 153.65, g + 154.15, PAL_ALUMINIUM)
	_lbox(26.5, -4.3, 0.32, 0.32, g + 153.65, g + 155.3, PAL_DARK_STEEL)
	_lbox(26.5, -2.9, 0.32, 1.72, g + 155.25, g + 155.6, PAL_ALUMINIUM)
	var rail_width := kit_front(_w(12.5, -5.8), _w(28.5, -5.8))
	kit_edge_line(Vector2(0.0, g + 154.35), Vector2(rail_width, g + 154.35), PAL_ALUMINIUM, 0.25, M_STONE)
	kit_face(-0.06)
	for u: float in [0.2, 4.0, 8.0, 12.0, 15.8]:
		kit_edge_line(Vector2(u, g + IC_DECK), Vector2(u, g + 154.35), PAL_ALUMINIUM, 0.25, M_STONE)
	# Diagonal blade. The lower edge starts on the roof deck, while its high end
	# is at the near corner of the crown beside the signs.
	var foot := Vector2(-1465.9, 169.2)
	var tip := shaft[1].lerp(_centre(shaft), 0.065)
	var across := (tip - foot).orthogonal().normalized() * 0.26
	var at := _v3(foot, g + IC_DECK)
	var low := _v3(tip, g + IC_DECK)
	var high := _v3(tip, g + IC_TOP)
	var offset := Vector3(across.x, 0.0, across.y)
	var normal := offset.normalized()
	_tri(at + offset, low + offset, high + offset, normal, IC_FRAME, Vector2(-1, -1),
			Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(at - offset, high - offset, low - offset, -normal, IC_PANEL, Vector2(-1, -1),
			Vector2(-1, -1), Vector2(-1, -1), -1.0)
	var n := (high - at).cross(offset).normalized()
	_quad(at - offset, at + offset, high + offset, high - offset, n if n.y > 0.0 else -n, PAL_ALUMINIUM)
	_quad(low - offset, high - offset, high + offset, low + offset,
			_v3((tip - foot).normalized(), 0.0), IC_RECESS)
	kit_aviation([high + Vector3.UP * 0.25, _v3(shaft[0].lerp(_centre(shaft), 0.035), g + IC_RIM + 0.25),
			_v3(shaft[2].lerp(_centre(shaft), 0.035), g + IC_RIM + 0.25)], 0.5)


## The real negative space: a stone shear wall across the diagonal, a separate
## clad corner support and a coffered underside. Nothing spans the open sides.
func _ic_gap(shaft: PackedVector2Array, cut_north: Vector2, cut_south: Vector2,
		column_east: Vector2, column_north: Vector2) -> void:
	var g := _g
	var y := g + IC_VOID_CEILING
	var backing := (shaft[0] - cut_north).normalized()
	var w := kit_front_out(cut_north, cut_south, backing)
	# A soft wash on the stone, kept below the letters and the warm fixtures.
	kit_flood(FLOOD_SOFT)
	kit_flood_wall(IC_VOID_CEILING)
	_kquad(0.0, w, g + IC_VOID_FLOOR, y, 0.0, IC_BACK)
	kit_slab_cladding(0.08, w - 0.08, g + IC_VOID_FLOOR + 0.2, y - 0.12, 5.7, 8.5,
			[IC_BACK, IC_BACK.darkened(0.08), IC_BACK.lightened(0.08)])
	_flood = false
	kit_flood_wall(0.0)
	var slots: Array[float] = []
	for row in 13:
		slots.append(g + IC_VOID_FLOOR + 3.0 + row * 3.8)
	kit_panes([1.65, w - 1.65], slots, 1.1, 1.55, IC_RECESS, 0.09, false)
	var col_out := _centre(shaft) - (column_east + column_north) * 0.5
	var cw := kit_front_out(column_east, column_north, col_out)
	_ic_clad_strip(0.0, cw, IC_VOID_FLOOR, IC_VOID_CEILING, IC_PANEL.darkened(0.16))
	var gap := PackedVector2Array([column_north, column_east, shaft[1], cut_south, cut_north])
	_soffit(gap, y, IC_SOFFIT)
	for t: float in [0.28, 0.45, 0.62, 0.79, 0.94]:
		var a := shaft[0].lerp(shaft[1], t)
		var b := cut_north.lerp(cut_south, t)
		_beam(_v3(a.move_toward(b, 0.3), y - 0.12), _v3(b.move_toward(a, 0.3), y - 0.12),
				0.32, IC_SOFFIT.darkened(0.23), false)
		kit_front(a, b)
		var fixture := _rect(a.distance_to(b) * 0.36, 0.48, 1.18, 0.18)
		_mode = M_NIGHT_LAMP
		_soffit(fixture, y - 0.05, Color("#bca482"))
		_mode = M_STONE
	for t: float in [0.24, 0.48, 0.72]:
		var a := shaft[0].lerp(cut_north, t).move_toward(shaft[1], 3.9)
		var b := shaft[1].lerp(cut_south, t).move_toward(a, 0.35)
		_beam(_v3(a, y - 0.20), _v3(b, y - 0.20), 0.25, IC_SOFFIT.darkened(0.1), false)


## Warsaw Financial Centre (Emilii Plater 53, 1998, 144 m), rebuilt from F's five photos (the
## whole tower from Varso, its crown, the street elevation, the corner from Emilii Plater; spec
## docs/landmarks/specs/wcf.md). Two slabs on a stone-and-glass podium, split on a curve: the
## taller north-west slab (144 m) in white cladding with punched windows, its concave face turned
## south-east; the lower south-east slab (130 m) in ribbon glazing, dark teal glass between white
## bands, a dark set-back top storey. On the white slab's roof the plant behind a parapet and the
## red-and-white mast.
const WCF_HIGH := [Vector2(-1501.2, 38.5), Vector2(-1502.0, 41.0), Vector2(-1504.5, 46.1), Vector2(-1507.3, 50.9),
		Vector2(-1510.3, 55.1), Vector2(-1514.7, 60.7), Vector2(-1519.1, 65.2), Vector2(-1523.3, 69.1),
		Vector2(-1528.5, 73.2), Vector2(-1531.9, 75.7), Vector2(-1535.8, 78.1), Vector2(-1543.1, 81.4),
		Vector2(-1554.4, 85.4), Vector2(-1562.9, 60.3), Vector2(-1545.1, 54.6), Vector2(-1546.0, 52.0),
		Vector2(-1500.8, 37.0)]
const WCF_PODIUM := 19.8
const WCF_HIGH_ROOF := 144.0
const WCF_LOW_ROOF := 130.0
const WCF_WHITE := Color("#d8d9d4")        ## the white slab's cladding (photos 2, 3)
const WCF_RIBBON := Color("#2f5d60")       ## the south-east slab's teal glass (photos 1, 3)
const WCF_STONE := Color("#bba595")        ## the podium's pink-beige granite (photos 1, 3)
const WCF_PODIUM_GLASS := Color("#7ea29e") ## the podium's green glass (photo 4)


func _build_wcf(zone: PackedVector2Array, _spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var high := _ic_ring(WCF_HIGH)
	var low := _ic_ring(WCF_LOW)
	var base := _largest(Geometry2D.merge_polygons(high, low))
	# The podium: green glass in a fine grid over a granite ground floor 0.2 m proud.
	_prism(base, g - 0.4, g + WCF_PODIUM, WCF_PODIUM_GLASS, Color("#9a9f9c"), skin_use(S_GRID, Use.OFFICE), M_STONE)
	var plinth := Geometry2D.offset_polygon(base, 0.2, Geometry2D.JOIN_MITER)
	if plinth.size() == 1:
		_prism(plinth[0], g - 0.4, g + 5.2, WCF_STONE, WCF_STONE.lightened(0.1), M_STONE, M_STONE)
		_prism(plinth[0], g + WCF_PODIUM - 1.2, g + WCF_PODIUM + 0.3, WCF_STONE, WCF_STONE.lightened(0.1), M_STONE, M_STONE)
	_collide(base)
	_wcf_street(base, g)
	_wcf_terrace(low, g + WCF_LOW_ROOF - 3.6)
	# The ribbon slab first (its curved face is inside the white slab), then the white slab.
	_prism(low, g + WCF_PODIUM + 0.3, g + WCF_LOW_ROOF - 3.6, WCF_RIBBON, none, skin_use(S_RIBBON, Use.OFFICE))
	var top_floor := Geometry2D.offset_polygon(low, -1.6, Geometry2D.JOIN_MITER)
	_prism(low, g + WCF_LOW_ROOF - 3.6, g + WCF_LOW_ROOF - 3.3, WCF_WHITE, Color("#a9adab"), M_STONE, M_STONE)
	if top_floor.size() == 1:
		_prism(top_floor[0], g + WCF_LOW_ROOF - 3.3, g + WCF_LOW_ROOF, WCF_RIBBON.darkened(0.3), Color("#a9adab"), skin_use(S_DARK, Use.OFFICE), M_STONE)
	_prism(high, g + WCF_PODIUM + 0.3, g + WCF_HIGH_ROOF, WCF_WHITE, none, skin_use(S_PUNCHED, Use.OFFICE))
	_tower_roof(high, g + WCF_HIGH_ROOF, Color("#cfd1cf"), Vector2.ZERO)
	# The plant (photo 2): two grey blocks on the roof's straight west half, clear of the curve.
	var y := g + WCF_HIGH_ROOF
	var west: Vector2 = WCF_HIGH[13]
	var north: Vector2 = WCF_HIGH[16]
	for t: float in [0.3, 0.55]:
		var p := west.lerp(north, t).lerp(_centre(high), 0.5)
		_prism(_square(p, 4.0), y, y + 4.2, Color("#a4a9ad"), Color("#8f9599"), M_STONE, M_STONE)
	# The mast: red and white segments on the roof's west half, a red lamp on top.
	var foot := west.lerp(_centre(high), 0.35)
	for k in 6:
		var c := Color("#c8302a") if k % 2 == 0 else Color("#ecebe6")
		var w := 0.9 - 0.1 * k
		_prism(_square(foot, w), y + 4.0 * k, y + 4.0 * (k + 1), c, c, M_STONE, M_STONE)
	_red_lamp(_square(foot, 0.3), y + 24.0, y + 24.8)
	var roof_hi := func(_q: Vector2) -> float: return g + WCF_HIGH_ROOF + 1.5
	_aviation(high, roof_hi)
	var roof_lo := func(_q: Vector2) -> float: return g + WCF_LOW_ROOF
	_aviation(low, roof_lo)


# --- Spektrum Tower and the rooftop club (F's photos, 2026-11-13) ------------------------------

## Spektrum Tower (Twarda 18, 2003, 128 m), rebuilt from F's eleven photos (spec
## docs/landmarks/specs/spektrum.md). The mapped parts give the shape: the round drum (122 m)
## between the dark square-grid slabs (106 and 118 m), the podium round its foot (12 to 36 m).
## On top of that, from the photos: the drum ends in a ring of tall glass screens with a blue
## LED rail, and inside the ring stands the rooftop club (here THE WJU, the parody of the real
## one): a lower grey deck, then a round raised deck behind a glass railing, its edge a lit
## ring at night, full of white lounge chairs, poufs and cube tables round a white bar, with
## palms in white pots and white parasols. Up the drum's south face, in the notch between the
## grid slab and the banded volume, the slanted glass fin: wide over the podium, it leans in
## and meets the drum near the top. The podium: a glazed ground floor, grey ribbon storeys and
## a white roof edge. Every piece is in the city's one building surface (no new draw call).
const SPEKTRUM_DRUM_COL := Color("#5f86a3")
const SPEKTRUM_SLAB_COL := Color("#26384a")
const SPEKTRUM_ROOF := Color("#7c878c")
const SPEKTRUM_SCREEN := Color("#a8cbcb")      ## the crown's glass screens (the mapped #A2B5AF ring)
const SPEKTRUM_DECK := Color("#5c6469")        ## the lower deck round the club, dark grey
const SPEKTRUM_CLUB_WALL := Color("#a3a9ad")   ## the club drum's grey metal wall
const SPEKTRUM_CLUB_DECK := Color("#cfd1cd")
const SPEKTRUM_RAIL := Color("#c3dad9")        ## glass railing, read as pale glass
const SPEKTRUM_WHITE := Color("#f1eee6")       ## the lounge furniture's white leather
const SPEKTRUM_CUBE := Color("#fff3dc")        ## the cube tables, white by day and lit from inside at night
const SPEKTRUM_FIN := Color("#9cc6c2")
const SPEKTRUM_PODIUM := Color("#8a959b")
const SPEKTRUM_HALL := Color("#9cb8c4")
const SPEKTRUM_EDGE := Color("#e9ecec")
const SPEKTRUM_SCREEN_TOP := 2.4     ## the screens stand this far over the drum's roof (the club peeks over them)
const SPEKTRUM_FIN_FOOT := Vector2(-1672.9, -55.5)  ## the fin's outer foot, on the podium roof
const SPEKTRUM_FIN_LOW := 32.0       ## the podium roof under it
const SPEKTRUM_FIN_TOP := 117.0      ## where it meets the drum
const SPEKTRUM_FIN_HALF := 1.25       ## half its thickness
const SPEKTRUM_SIGN := "SPEKTRAL"    ## the tower's name on the crown, as a parody
const SPEKTRUM_CLUB := "THE WJU"     ## the club's name, the parody of the real one (F OK'd, 2026-11-13)


func _build_spektrum(zone: PackedVector2Array, spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var bands := skin_use(S_BANDS, Use.OFFICE)
	var grid := skin_use(S_GRID, Use.OFFICE)
	var ribbon := skin_use(S_RIBBON, Use.OFFICE)
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	if parts.size() > 1:
		parts = parts.filter(func(b: Dictionary) -> bool: return str(b.get("name", "")) != spec.get("osm", ""))
	var drum := PackedVector2Array()
	var drum_h := 0.0
	for b in parts:
		var poly := _pts(b["p"])
		var h := float(b["h"])
		var mh := float(b["mh"])
		var col := str(b.get("c", "")).to_lower()
		if mh > 100.0:
			continue  # the mapped crown ring and roof box: the screens and the club stand there now
		var y0 := g + mh if mh > 0.5 else g - 0.4
		if h > 40.0:
			if col == "#274754":
				_prism(poly, y0, g + h, SPEKTRUM_SLAB_COL, SPEKTRUM_ROOF, grid, M_STONE)
			else:
				_prism(poly, y0, g + h, SPEKTRUM_DRUM_COL, SPEKTRUM_ROOF, bands, M_STONE)
				if h > drum_h:
					drum_h = h
					drum = poly
		else:
			_spektrum_podium(poly, y0, g + h, mh < 0.5, ribbon, grid)
		if mh < 0.5:
			_collide(poly)
	if drum.size() < 3:
		push_warning("landmarks: Spektrum's mapped drum is missing")
		return
	var c := _centre(drum)
	var r := 0.0
	for q in drum:
		r += q.distance_to(c)
	r /= float(drum.size())
	var top := g + drum_h
	_spektrum_fin(c, r, g)
	_spektrum_crown(c, r, top)
	_spektrum_club(c, r * 0.72, top + SPEKTRUM_CLUB_UP)
	_spektrum_signs(c, r, top)


## A podium part: a glazed ground floor, grey ribbon storeys over it and a white roof edge.
func _spektrum_podium(poly: PackedVector2Array, y0: float, y1: float, ground: bool, ribbon: float, grid: float) -> void:
	var none := Color(0, 0, 0, 0)
	var hall := y0 + 5.4 if ground else y0
	if ground and y1 - y0 <= 7.0:
		_prism(poly, y0, y1, SPEKTRUM_HALL, SPEKTRUM_ROOF, grid, M_STONE)
		return
	if hall > y0:
		_prism(poly, y0, hall, SPEKTRUM_HALL, none, grid)
	_prism(poly, hall, y1 - 1.1, SPEKTRUM_PODIUM, none, ribbon)
	_prism(poly, y1 - 1.1, y1, SPEKTRUM_EDGE, SPEKTRUM_ROOF.lightened(0.08), M_STONE, M_STONE)


## The slanted glass fin: a wedge in the notch on the drum's south face, from the podium roof at
## its outer foot up and in to the drum at SPEKTRUM_FIN_TOP; a pale lit edge up its slope.
func _spektrum_fin(c: Vector2, r: float, g: float) -> void:
	var foot := SPEKTRUM_FIN_FOOT
	var u := Vector2(0.0, signf(foot.y - c.y))
	var v := Vector2(-u.y, u.x)
	# Where the fin's plane meets the drum, 0.6 m inside it.
	var dx := foot.x - c.x
	var inner_t := sqrt(maxf(r * r - dx * dx, 0.0)) - 0.6
	var inner := Vector2(foot.x, c.y + u.y * inner_t)
	var y_lo := g + SPEKTRUM_FIN_LOW
	var y_hi := g + SPEKTRUM_FIN_TOP
	var keep := _mode
	_mode = kit_glass_mode(GlassProfiles.SPEKTRUM_FIN)
	for s: float in [-1.0, 1.0]:
		var o := v * SPEKTRUM_FIN_HALF * s
		var a := Vector3(inner.x + o.x, y_lo, inner.y + o.y)
		var b := Vector3(foot.x + o.x, y_lo, foot.y + o.y)
		var t := Vector3(inner.x + o.x, y_hi, inner.y + o.y)
		var l := inner.distance_to(foot)
		_tri(a, b, t, Vector3(v.x * s, 0.0, v.y * s), SPEKTRUM_FIN, Vector2(0.0, SPEKTRUM_FIN_LOW), Vector2(l, SPEKTRUM_FIN_LOW),
				Vector2(0.0, SPEKTRUM_FIN_TOP), SPEKTRUM_FIN_TOP)
	# The sloping outer face.
	var slope := Vector3(inner.x - foot.x, y_hi - y_lo, inner.y - foot.y)
	var side := Vector3(v.x, 0.0, v.y)
	var n := slope.cross(side).normalized()
	if n.dot(Vector3(u.x, 0.0, u.y)) < 0.0:
		n = -n
	var w := SPEKTRUM_FIN_HALF
	var len3 := slope.length()
	_quad(Vector3(foot.x - v.x * w, y_lo, foot.y - v.y * w), Vector3(foot.x + v.x * w, y_lo, foot.y + v.y * w),
			Vector3(inner.x + v.x * w, y_hi, inner.y + v.y * w), Vector3(inner.x - v.x * w, y_hi, inner.y - v.y * w), n,
			SPEKTRUM_FIN.lightened(0.08), Vector2(0.0, 0.0), Vector2(w * 2.0, 0.0), Vector2(w * 2.0, len3), Vector2(0.0, len3), SPEKTRUM_FIN_TOP)
	_mode = keep
	# The lit edge: a thin pale tube up the slope (glows at night).
	var lift := n * 0.12
	_beam(Vector3(foot.x, y_lo, foot.y) + lift, Vector3(inner.x, y_hi, inner.y) + lift, 0.22, Color("#d6f1ff"), false, M_LAMP)


## The crown: the grey deck on the drum's roof, then the ring of tall glass screens round its
## edge (both faces, as the camera looks down into the ring), a steel post every few metres,
## the top rail lit blue at night and the red aviation lamps on it.
func _spektrum_crown(c: Vector2, r: float, top: float) -> void:
	var n := 32
	var rs := r + 0.2
	var outer := _circle(c, rs, n)
	var inner := _circle(c, rs - 0.15, n)
	var y0 := top - 3.2
	var y1 := top + SPEKTRUM_SCREEN_TOP
	var keep := _mode
	_mode = kit_glass_mode(GlassProfiles.SPEKTRUM_FIN)
	var run := 0.0
	for k in n:
		var k1 := (k + 1) % n
		var mid := (outer[k] + outer[k1]) * 0.5
		_wall(outer[k], outer[k1], y0, y1, mid - c, SPEKTRUM_SCREEN, run)
		_wall(inner[k1], inner[k], top, y1, c - mid, SPEKTRUM_SCREEN.darkened(0.18), run)
		run += outer[k].distance_to(outer[k1])
	_mode = M_STONE
	# The screen's ring top, the deck inside it.
	_cap_holes(outer, [inner], y1, Color("#c9ced2"))
	_cap(_circle(c, rs - 0.16, n), top + 0.05, SPEKTRUM_DECK)
	# Posts every second panel, proud of the glass, and the lit rail on top.
	for k in range(0, n, 2):
		var p := c + Vector2.from_angle(TAU * float(k) / float(n)) * (rs + 0.12)
		_beam(Vector3(p.x, y0, p.y), Vector3(p.x, y1 + 0.1, p.y), 0.16, Color("#b9bfc4"), false)
	var rail_o := _circle(c, rs + 0.06, n)
	var rail_i := _circle(c, rs - 0.21, n)
	_mode = M_LAMP + 0.5
	for k in n:
		var k1 := (k + 1) % n
		var mid := (rail_o[k] + rail_o[k1]) * 0.5
		_wall(rail_o[k], rail_o[k1], y1 + 0.1, y1 + 0.35, mid - c, Color("#c7d4de"))
	_cap_holes(rail_o, [rail_i], y1 + 0.35, Color("#c7d4de"))
	_mode = keep
	# Three red aviation lamps on the rail (south-west, south-east, north-east, as _aviation).
	for d: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
		var p := c + d.normalized() * (rs - 0.08)
		_red_lamp(_square(p, 0.3), y1 + 0.35, y1 + 0.95)


## The club: a round grey drum on the deck, its top edge a lit band (the ring F sees at night),
## a pale deck behind a glass railing, and the white lounge on it.
func _spektrum_club(c: Vector2, rc: float, deck: float) -> void:
	var n := 28
	var base := deck - SPEKTRUM_CLUB_UP + 0.05
	var ring := _circle(c, rc, n)
	_prism(ring, base, deck - 0.55, SPEKTRUM_CLUB_WALL, Color(0, 0, 0, 0), M_STONE)
	_prism(ring, deck - 0.55, deck, Color("#ffe6b0"), SPEKTRUM_CLUB_DECK, M_LAMP, M_STONE)
	# The glass railing (both faces) and its steel top rail.
	var ro := _circle(c, rc - 0.15, n)
	var keep := _mode
	_mode = M_STONE
	for k in n:
		var k1 := (k + 1) % n
		var mid := (ro[k] + ro[k1]) * 0.5
		_wall(ro[k], ro[k1], deck, deck + 1.1, mid - c, SPEKTRUM_RAIL)
		_wall(ro[k1], ro[k], deck, deck + 1.1, c - mid, SPEKTRUM_RAIL.darkened(0.1))
	_cap_holes(_circle(c, rc - 0.1, n), [_circle(c, rc - 0.2, n)], deck + 1.15, Color("#b5bbc0"))
	# The round bar in the middle: a white counter ring round the barmen's dark floor.
	var bar_o := _circle(c, 2.2, 12)
	var bar_i := _circle(c, 1.5, 12)
	_prism(bar_o, deck, deck + 1.1, SPEKTRUM_WHITE, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	for k in bar_i.size():
		var k1 := (k + 1) % bar_i.size()
		_wall(bar_i[k1], bar_i[k], deck, deck + 1.1, c - (bar_i[k] + bar_i[k1]) * 0.5, SPEKTRUM_WHITE.darkened(0.1))
	_cap_holes(bar_o, [bar_i], deck + 1.1, Color("#3a3f43"))
	_mode = keep
	# The lounge (spektrum_layout, shared with the crowd that sits in it): armchairs round a cube
	# table and curved sofas by turns, the DJ's booth to the north, palms, parasols.
	var lay := spektrum_layout(c, rc)
	for gr: Array in lay["groups"]:
		if int(gr[2]) == 0:
			_spektrum_chairs(gr[0], float(gr[1]), deck)
		else:
			_spektrum_sofa(gr[0], float(gr[1]), deck, c)
	_spektrum_dj(lay["dj"], lay["dj_face"], deck)
	var k := 0
	for pp: Vector2 in lay["palms"]:
		_spektrum_palm(pp, deck, k)
		k += 1
	for p: Vector2 in lay["parasols"]:
		_prism(_circle(p, 0.06, 4), deck, deck + 2.3, Color("#c9ced2"), Color(0, 0, 0, 0), M_STONE)
		_mode = M_STONE
		_pyramid(_circle(p, 1.5, 8), deck + 1.95, deck + 2.55, SPEKTRUM_WHITE.lightened(0.04))
		_mode = keep


## The DJ's booth: a black desk with a lit front panel towards the dance floor, a speaker stack
## at each end and a lit truss bar over it on two posts.
func _spektrum_dj(p: Vector2, face: Vector2, deck: float) -> void:
	_o = p + face * 0.75
	_a = face
	_b = Vector2(-face.y, face.x)
	_lbox(0.0, 0.0, 0.35, 1.0, deck, deck + 1.0, Color("#1c1d20"), M_STONE, Color("#2a2c30"))
	_lbox(0.37, 0.0, 0.02, 0.95, deck + 0.15, deck + 0.9, Color("#ff3fb4"), M_LAMP)
	for v: float in [-1.45, 1.45]:
		_lbox(0.0, v, 0.32, 0.32, deck, deck + 1.7, Color("#161719"), M_STONE)
	for v: float in [-1.45, 1.45]:
		_lbox(-0.6, v, 0.06, 0.06, deck, deck + 2.8, Color("#9aa0a5"), M_STONE)
	_lbox(-0.6, 0.0, 0.08, 1.55, deck + 2.8, deck + 2.95, Color("#9fe8ff"), M_LAMP)


## Four white armchairs round a white cube table that glows at night (the photos' lounge
## corners), turned by `t`.
func _spektrum_chairs(p: Vector2, t: float, deck: float) -> void:
	_o = p
	_a = Vector2.from_angle(t)
	_b = Vector2(-_a.y, _a.x)
	_prism(_rect(0.0, 0.0, 0.32, 0.32), deck, deck + 0.5, SPEKTRUM_CUBE, SPEKTRUM_CUBE, M_LAMP, M_LAMP)
	for s in 4:
		var d := Vector2.from_angle(t + TAU * float(s) / 4.0)
		_o = p + d * 0.95
		_a = d
		_b = Vector2(-d.y, d.x)
		_lbox(0.0, 0.0, 0.36, 0.36, deck, deck + 0.42, SPEKTRUM_WHITE, M_STONE)
		_lbox(0.3, 0.0, 0.1, 0.36, deck + 0.42, deck + 0.82, SPEKTRUM_WHITE.darkened(0.04), M_STONE)


## A curved white sofa: five segments on an arc round a cube table and two poufs, its open side
## towards the bar.
func _spektrum_sofa(p: Vector2, t: float, deck: float, c: Vector2) -> void:
	var face := (c - p).normalized()
	var keep := _mode
	for s in 5:
		var ang := face.angle() + PI + (float(s) - 2.0) * 0.45
		var at := p + Vector2.from_angle(ang) * 1.25
		_o = at
		_a = Vector2.from_angle(ang)
		_b = Vector2(-_a.y, _a.x)
		_lbox(0.0, 0.0, 0.32, 0.26, deck, deck + 0.42, SPEKTRUM_WHITE, M_STONE)
		_lbox(0.27, 0.0, 0.1, 0.26, deck + 0.42, deck + 0.8, SPEKTRUM_WHITE.darkened(0.04), M_STONE)
	_prism(_circle(p, 0.3, 4), deck, deck + 0.48, SPEKTRUM_CUBE, SPEKTRUM_CUBE, M_LAMP, M_LAMP)
	for s: float in [-1.0, 1.0]:
		var q := p + face * 0.7 + Vector2(-face.y, face.x) * 0.55 * s
		_prism(_circle(q, 0.25, 6), deck, deck + 0.4, SPEKTRUM_WHITE, SPEKTRUM_WHITE, M_STONE, M_STONE)
	_mode = keep


## A palm in a tall white pot (the photos' terrace palms): a slim trunk and seven fronds.
func _spektrum_palm(p: Vector2, deck: float, k: int) -> void:
	var keep := _mode
	_mode = M_STONE
	_frustum(_circle(p, 0.42, 8), deck, _circle(p, 0.55, 8), deck + 0.95, Color("#efede6"), Color("#4a3a2c"))
	var h := 3.0 + 0.4 * float(k % 3)
	var lean := Vector2.from_angle(float(k) * 1.7) * 0.25
	var crown := Vector3(p.x + lean.x, deck + h, p.y + lean.y)
	_beam(Vector3(p.x, deck + 0.9, p.y), crown, 0.24, Color("#6b5a44"))
	for f in 7:  # odd: two opposite fronds would share a side plane and flicker
		var a := TAU * float(f) / 7.0 + float(k) * 0.5
		var tip := crown + Vector3(cos(a) * 1.5, -0.6 - 0.15 * float(f % 2), sin(a) * 1.5)
		_beam(crown, tip, 0.38, Color("#4f7a3a").lightened(0.05 * float(f % 3)))
	_mode = keep


## The names: the tower's (parody) on the crown's screens to the south and north, the club's on
## the screens to the east and west, the neon lit at night.
func _spektrum_signs(c: Vector2, r: float, top: float) -> void:
	var rs := r + 0.45
	var mid_y := top + SPEKTRUM_SCREEN_TOP * 0.5 - 0.2
	for d: Vector2 in [Vector2(0, 1), Vector2(0, -1)]:
		var k := 10.0 / Neon.length_of(SPEKTRUM_SIGN)
		var y := mid_y - Neon.ROW_H * Neon.PIXEL * k * 0.5
		var at := c + d * rs
		signs.append([SPEKTRUM_SIGN, Vector3(at.x, y, at.y), Vector3(d.x, 0.0, d.y), k, Color(0.88, 0.97, 1.0)])
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0)]:
		var k := 7.0 / Neon.length_of(SPEKTRUM_CLUB)
		var y := mid_y - Neon.ROW_H * Neon.PIXEL * k * 0.5
		var at := c + d * rs
		signs.append([SPEKTRUM_CLUB, Vector3(at.x, y, at.y), Vector3(d.x, 0.0, d.y), k, Color(1.0, 0.35, 0.8)])


# --- Q22 and Rondo 1 (the top-50 photo pass, 2026-11-08) ---------------------------------------

## Q22 (Al. Jana Pawła II 22, 2016, 155 m), rebuilt from the top-50 photo set (T02: the tower
## from Rondo ONZ, two views from Varso, its crown close, the skyline from the west; spec
## docs/landmarks/specs/q22.md). The mapped parts: the shaft (the five-sided outline, 155 m), the
## 60 m wing on its south-east side, a two-storey glass base and the roof's mast. The shaft is
## dark green glass in fine floor bands; its top four storeys (141 to 155 m) are a solid
## graphite crown 0.15 m proud of the glass, with the tenant's name (the parody DELOJT) on it in
## white. The wing's roof is one sloping glass plane, high against the shaft and 9 m lower at its
## south-east edge. On the roof the plant behind a parapet, a grey lattice mast (155 to 172 m)
## and over it the red-and-white antenna to 195 m.
const Q22_SHAFT_H := 155.0
const Q22_CROWN := 14.0             ## the graphite crown's height (T02-02, about four storeys)
const Q22_WING_H := 60.0
const Q22_WING_DROP := 9.0          ## the wing's glass roof falls this much away from the shaft
const Q22_LATTICE := 172.0          ## the lattice mast's top (T02-02)
const Q22_ANTENNA := 195.0          ## the antenna's tip (OSM)
const Q22_GLASS := Color("#3f5e5c")     ## dark green glass, a step paler than the photos
const Q22_CROWN_COL := Color("#40464b") ## the crown's graphite panels (T02-02)
const Q22_BASE_GLASS := Color("#526a6c")
const Q22_ROOF := Color("#9ea4a6")
const Q22_WING_ROOF := Color("#33464c") ## the wing's glass roof, dark (T02-01, T02-06)
const Q22_SIGN := Color(0.96, 0.97, 1.0)


func _build_q22(zone: PackedVector2Array, spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var bands := skin_use(S_BANDS, Use.OFFICE)
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	var shaft := PackedVector2Array()
	var wing := PackedVector2Array()
	var mast_at := Vector2.INF
	for b in parts:
		var poly := _pts(b["p"])
		var h := float(b["h"])
		var small := _box_of([poly]).size.length() < 9.0
		if small:
			# The mast's mapped pieces: only where it stands is used (the lattice's footprint).
			if absf(h - 159.0) < 0.5 and float(b["mh"]) > 150.0:
				mast_at = _centre(poly)
			continue
		if absf(h - Q22_SHAFT_H) < 0.5:
			shaft = poly
		elif absf(h - Q22_WING_H) < 0.5:
			wing = poly
		elif h < 12.0:
			# The glass base: one or two storeys round the shaft and the wing.
			_prism(poly, g - 0.4, g + h, Q22_BASE_GLASS, Q22_ROOF, bands, M_STONE)
			_collide(poly)
	if shaft.size() < 3 or wing.size() < 3:
		push_warning("landmarks: Q22's mapped shaft or wing is missing")
		return
	# The wing: glass to a roof that slopes away from the shaft (the high side `slope_to`).
	var to_shaft := (_centre(shaft) - _centre(wing)).normalized()
	var curtain := kit_glass_mode(GlassProfiles.Q22)
	_tower_cut(wing, g - 0.4, g + Q22_WING_H, {"slope_to": to_shaft, "cut_drop": Q22_WING_DROP},
			Q22_GLASS, Q22_WING_ROOF, curtain)
	_collide(wing)
	# The shaft: glass to the crown, the crown proud of it, the roof and its parapet.
	var top := g + Q22_SHAFT_H
	_prism(shaft, g - 0.4, top - Q22_CROWN, Q22_GLASS, none, curtain)
	var proud := Geometry2D.offset_polygon(shaft, 0.15, Geometry2D.JOIN_MITER)
	var crown: PackedVector2Array = proud[0] if proud.size() == 1 else shaft
	## The graphite service crown is opaque, so only its sign and lamps light up.
	_prism(crown, top - Q22_CROWN, top, Q22_CROWN_COL, Q22_ROOF, M_STONE, M_STONE)
	_collide(shaft)
	_tower_roof(crown, top, Q22_CROWN_COL.lightened(0.1), Vector2.ZERO)
	# The plant: a low grey box on the roof's middle, under the mast.
	var plant := Geometry2D.offset_polygon(shaft, -6.0)
	if plant.size() == 1:
		_prism(plant[0], top, top + 3.5, Color("#8d9396"), Color("#a3a8aa"), M_STONE, M_STONE)
	# The mast: the grey lattice (an open frame on a 3.6 m square) and the antenna in red and white.
	if mast_at == Vector2.INF:
		mast_at = _centre(shaft)
	_prism(_square(mast_at, 1.8), top + 3.5, g + Q22_LATTICE, Color("#9aa0a4"), none, M_SKIN + float(S_FRAME) / 16.0)
	_prism(_square(mast_at, 1.8), g + Q22_LATTICE, g + Q22_LATTICE + 0.4, Color("#9aa0a4"), Color("#9aa0a4"), M_STONE, M_STONE)
	var seg := (Q22_ANTENNA - Q22_LATTICE - 0.4) / 5.0
	for k in 5:
		var c := Color("#c8302a") if k % 2 == 0 else Color("#ecebe6")
		var y0 := g + Q22_LATTICE + 0.4 + seg * k
		_prism(_square(mast_at, 0.45 - 0.05 * k), y0, y0 + seg, c, c, M_STONE, M_STONE)
	_red_lamp(_square(mast_at, 0.3), g + Q22_ANTENNA, g + Q22_ANTENNA + 0.8)
	# The name in white on the crown, on the faces seen from Rondo ONZ and from Varso.
	_crown_signs(crown, top, str(spec["sign"]), Q22_SIGN, 4.0, 0.6)
	var roof_y := func(_q: Vector2) -> float: return top + 1.5
	_aviation(shaft, roof_y)


## Rondo 1 (Rondo ONZ 1, 2006, 159 m, 192 m to the antenna), rebuilt from the top-50 photo set
## (T03: the tower from Rondo ONZ by day and by night, two views from Varso, the stepped back
## from Śliska, the roof from the Palace; spec docs/landmarks/specs/rondo1.md). The long slab
## with its rounded north end, towards the roundabout, is silver-blue glass in floor bands; its
## glass runs on over the roof as a screen of open framing, 12 m tall over the rounded end and
## 4 m at the south end. The narrow west block is a graphite slab, flat-topped at 159 m, the
## tenant's name (the parody EJ under a yellow stroke) on its north and south faces. Behind it
## the glass steps down to the south-west (146, 125 and 80 m). On the roof the plant, a lattice
## and the red-and-white antenna to 192 m.
const R1_TOP := 159.0
const R1_ANTENNA := 192.0
const R1_SCREEN_HI := 12.0     ## the screen over the rounded north end (T03-05)
const R1_SCREEN_LO := 4.0      ## and over the south end
const R1_GLASS := Color("#434947")     ## grey-green glass with fine floor lines (3D Tiles from both sides, 2026-12-24)
const R1_SLAB := Color("#6c6561")      ## the west block's grey-brown metal (T03-02, T03-05, 3D Tiles)
const R1_LOUVRE := Color("#8d8a88")    ## its pale louvre at every storey
const R1_COPPER := Color("#5c7f75")    ## the low annexe's green roof (3D Tiles)
const R1_SCREEN := Color("#6d7778")    ## the screen's silver framing
const R1_ROOF := Color("#8b8f8e")
const R1_BASE := Color("#4e6266")
const R1_STROKE := Color(1.0, 0.86, 0.1)


func _build_rondo1(zone: PackedVector2Array, spec: Dictionary) -> void:
	kit_use(Use.OFFICE)
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var bands := skin_use(S_BANDS, Use.OFFICE)
	var sheet := kit_glass_mode(GlassProfiles.UNIT)
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	parts = parts.filter(func(b: Dictionary) -> bool: return str(b.get("name", "")) != spec.get("osm", ""))
	var main := PackedVector2Array()
	var slab := PackedVector2Array()
	for b in parts:
		var poly := _pts(b["p"])
		var h := float(b["h"])
		var mh := float(b["mh"])
		if _box_of([poly]).size.length() < 9.0:
			continue  # the roof's mapped bits (the mast is built below)
		if absf(h - R1_TOP) < 0.5:
			# The three parts at 159 m: the slab with the rounded end (the largest), the west block,
			# and a white sliver along the block's north face (taken into the block's cladding).
			var area := absf(_area(poly))
			if area > 600.0:
				main = poly
			elif area > 40.0:
				slab = poly
			continue
		var base := g + mh - (0.4 if mh < 0.5 else 0.0)
		if h >= 40.0:
			# The steps down to the south-west: the slab's glass, a parapet on each roof.
			_prism(poly, base, g + h, R1_GLASS, R1_ROOF, sheet, M_STONE)
			_tower_roof(poly, g + h, R1_ROOF.darkened(0.1), Vector2.ZERO)
		else:
			# The base and the neighbours in the outline, in their mapped colours where mapped
			# (the car park's teal); Rondo 1's own base a darker glass.
			var col := R1_BASE if str(b.get("c", "")).to_upper() == "#87CEEB" else _osm(b["c"], R1_BASE)
			var teal := str(b.get("c", "")).to_upper() == "#5D918F"
			_prism(poly, base, g + h, col, R1_COPPER if teal else R1_ROOF, bands, M_STONE)
			if teal and h > 30.0:
				var y := g + h
				_roof_plant(poly, func(_q: Vector2) -> float: return y, 33, 3.0)
		if mh < 2.0:
			_collide(poly)
	if main.size() < 3 or slab.size() < 3:
		push_warning("landmarks: Rondo 1's mapped slab or west block is missing")
		return
	var top := g + R1_TOP
	# The slab: glass to the roof, then the screen of open framing over its edge, falling from the
	# rounded north end to the south end (the high side `slope_to`, along the slab).
	_prism(main, g - 0.4, top, R1_GLASS, R1_ROOF, sheet, M_STONE)
	_collide(main)
	var north := Vector2(0.0, -1.0)
	_tower_cut(main, top, top + R1_SCREEN_HI, {"slope_to": north, "cut_drop": R1_SCREEN_HI - R1_SCREEN_LO},
			R1_SCREEN, none, M_SKIN + float(S_FRAME) / 16.0)
	# The roof is a long well full of plant inside a pale walk (3D Tiles).
	var plant := Geometry2D.offset_polygon(main, -4.0)
	if plant.size() >= 1:
		_prism(plant[0], top, top + 0.4, Color("#6f6a63"), Color("#6b655d"), M_STONE, M_STONE)
		_roof_plant(plant[0], func(_q: Vector2) -> float: return top + 0.4, 31, 0.5)
	# The west block: graphite, 0.15 m proud where it meets the slab's glass.
	var proud := Geometry2D.offset_polygon(slab, 0.15, Geometry2D.JOIN_MITER)
	var block: PackedVector2Array = proud[0] if proud.size() == 1 else slab
	## The west block is solid graphite cladding beside the separately glazed slab.
	_prism(block, g - 0.4, top + 1.0, R1_SLAB, R1_SLAB.lightened(0.15), M_STONE, M_STONE)
	_louvres(block, g + 6.0, top - 14.0, 3.0, 0.4, R1_LOUVRE)
	_roof_plant(block, func(_q: Vector2) -> float: return top + 1.0, 32, 1.0)
	_collide(slab)
	# The name on the block's north and south faces: EJ, a yellow stroke over it.
	for i in block.size():
		var a := block[i]
		var b := block[(i + 1) % block.size()]
		var o := _out(block, a, b)
		if absf(o.y) < 0.7 or a.distance_to(b) < 6.0:
			continue
		_face_sign(a, b, o, top - 9.0, "EJ", Color(0.95, 0.95, 0.93), 0.55)
		_face_sign(a, b, o, top - 3.0, "--", R1_STROKE, 0.4)
	# The mast: a lattice on the plant, then the antenna in red and white to 192 m; it stands on
	# the slab's middle, a little south of the centre (T03-02).
	var c := _centre(main)
	var foot := c + (c - _centre(PackedVector2Array([main[0], main[main.size() - 1]]))).normalized() * 6.0
	if not Geometry2D.is_point_in_polygon(foot, main):
		foot = c
	_prism(_square(foot, 1.5), top + 3.0, top + 12.0, Color("#9aa0a4"), none, M_SKIN + float(S_FRAME) / 16.0)
	var seg := (g + R1_ANTENNA - top - 12.0) / 6.0
	for k in 6:
		var col := Color("#c8302a") if k % 2 == 0 else Color("#ecebe6")
		_prism(_square(foot, 0.5 - 0.05 * k), top + 12.0 + seg * k, top + 12.0 + seg * (k + 1), col, col, M_STONE, M_STONE)
	_red_lamp(_square(foot, 0.3), g + R1_ANTENNA, g + R1_ANTENNA + 0.8)
	# The clinic's name over the ground floor (kept from the tower table).
	if spec.has("base_sign"):
		_crown_signs(main, g + 5.2, str(spec["base_sign"]), Color(0.75, 1.0, 0.95), 0.0, 0.3)
	var roof_y := func(_q: Vector2) -> float: return top + 3.0
	_aviation(main, roof_y)


## A sign on one face (a→b, outward `o`), its letters' middle `y`, as wide as `share` of the face.
func _face_sign(a: Vector2, b: Vector2, o: Vector2, y: float, word: String, colour: Color, share: float) -> void:
	var mid := (a + b) * 0.5
	var k := share * a.distance_to(b) / Neon.length_of(word)
	signs.append([word, Vector3(mid.x, y - Neon.ROW_H * Neon.PIXEL * k * 0.5, mid.y), Vector3(o.x, 0.0, o.y), k, colour])
const WCF_STEEL := Color("#b9bdc1")
const WCF_BLACK := Color("#1d1d20")
const WCF_GOLD := Color("#e2bf7a")


func _wcf_street(base: PackedVector2Array, g: float) -> void:
	# The base band: black granite 0.8 m, just proud of the plinth.
	var band := Geometry2D.offset_polygon(base, 0.35, Geometry2D.JOIN_MITER)
	if band.size() == 1:
		_prism(band[0], g - 0.4, g + 0.8, WCF_BLACK, WCF_BLACK, M_STONE, M_STONE)
	# Granite bands over the podium's glass, a thin fin over each glass ribbon.
	var skin := Geometry2D.offset_polygon(base, 0.25, Geometry2D.JOIN_MITER)
	var fin := Geometry2D.offset_polygon(base, 1.1, Geometry2D.JOIN_MITER)
	if skin.size() == 1 and fin.size() == 1:
		for b: Vector2 in [Vector2(8.4, 10.6), Vector2(13.6, 15.8)]:
			_prism(skin[0], g + b.x, g + b.y, WCF_STONE, WCF_STONE.lightened(0.1), M_STONE, M_STONE)
		for y: float in [5.4, 10.8, 16.0]:
			_prism(fin[0], g + y, g + y + 0.16, WCF_STEEL, WCF_STEEL, M_STONE, M_STONE)
	# The east face (to Emilii Plater) and the north face (to Świętokrzyska): granite piers.
	var a0: Vector2 = WCF_LOW[0]
	var a1: Vector2 = WCF_LOW[1]
	var n := _out(base, a0, a1)
	var t_len := a0.distance_to(a1)
	var along := (a1 - a0) / t_len
	_o = a0
	_a = n
	_b = along
	for k in int(t_len / 4.6):
		if absf((2.3 + 4.6 * k) / t_len - WCF_DOOR_T) < 0.16:
			continue  # the portico's opening
		_lbox(0.55, 2.3 + 4.6 * k, 0.6, 0.6, g - 0.4, g + 5.2, WCF_STONE.lightened(0.04), M_STONE)
	var b0: Vector2 = WCF_HIGH[15]
	var b1: Vector2 = WCF_HIGH[16]
	var nb := _out(base, b0, b1)
	var b_len := b0.distance_to(b1)
	_o = b0
	_a = nb
	_b = (b1 - b0) / b_len
	for k in int(b_len / 4.6):
		_lbox(0.55, 2.3 + 4.6 * k, 0.6, 0.6, g - 0.4, g + 5.2, WCF_STONE.lightened(0.04), M_STONE)
	# The porte-cochère.
	var door := a0.lerp(a1, WCF_DOOR_T)
	_o = door
	_a = n
	_b = along
	# The canopy: 0.5 m thick at 5.6 m, 7 m out, its front a shallow curve (photo 13).
	var canopy := PackedVector2Array([_w(0.0, -4.8), _w(0.0, 4.8)])
	for k in 9:
		var s := 1.0 - 2.0 * k / 8.0
		canopy.append(_w(6.2 + 0.8 * (1.0 - s * s), 4.8 * s))
	_prism(canopy, g + 5.6, g + 6.1, WCF_STEEL, WCF_STEEL.lightened(0.08), M_STONE, M_STONE)
	# Its soffit's downlights, lit at night.
	for u: float in [1.5, 3.5, 5.5]:
		for v: float in [-2.8, 0.0, 2.8]:
			_lbox(u, v, 0.12, 0.12, g + 5.5, g + 5.6, Color("#fff1c8"), M_LAMP)
	# The round steel column with its black foot, under the canopy's middle.
	var col := _w(4.6, 0.0)
	_prism(_circle(col, 0.42, 10), g - 0.4, g + 0.9, WCF_BLACK, WCF_BLACK, M_STONE, M_STONE)
	_prism(_circle(col, 0.36, 10), g + 0.9, g + 5.6, WCF_STEEL, WCF_STEEL, M_STONE, M_STONE)
	_collide(_circle(col, 0.5, 6))
	# The revolving door: a lit glass drum and its steel cap, glass doors either side.
	var drum := _w(0.9, 0.0)
	_prism(_circle(drum, 1.5, 12), g, g + 2.7, Color("#a8c4c8"), Color(0, 0, 0, 0), M_PAVILION + 0.5)
	_prism(_circle(drum, 1.6, 12), g + 2.7, g + 3.0, WCF_STEEL, WCF_STEEL, M_STONE, M_STONE)
	for v: float in [-3.0, 3.0]:
		_lbox(0.35, v, 0.12, 1.0, g, g + 2.6, Color("#a8c4c8"), M_PAVILION + 0.5)
	# The plinth with the address (photo 13): black granite right of the door, silver letters.
	_lbox(0.45, 4.4, 0.25, 1.2, g, g + 1.4, WCF_BLACK, M_STONE)
	var plate := _w(0.72, 4.4)
	signs.append(["EMILII PLATER 53", Vector3(plate.x, g + 0.9, plate.y), Vector3(n.x, 0.0, n.y), 0.06, Color("#d8dade")])
	# The lounge's name in gold on the canopy's fascia, and the coffee shop on the glass left of the door.
	var fascia := _w(7.05, 0.0)
	signs.append(["SENATOREK", Vector3(fascia.x, g + 5.63, fascia.y), Vector3(n.x, 0.0, n.y), 0.21, WCF_GOLD])
	var cafe := _w(0.45, -6.4)
	signs.append(["COFFEECHAIR", Vector3(cafe.x, g + 3.6, cafe.y), Vector3(n.x, 0.0, n.y), 0.12, Color("#e9f2ea")])


## The lounge's roof terrace on the glass slab's set-back (F's photos 1, 4 and 10: lit
## setbacks, a glass balustrade, the Palace beyond): a glass rail round the ledge and warm lamps
## along it, lit at night.
func _wcf_terrace(low: PackedVector2Array, y: float) -> void:
	for i in low.size():
		var a := low[i]
		var b := low[(i + 1) % low.size()]
		var length := a.distance_to(b)
		if length < 2.0:
			continue
		var n := _out(low, a, b)
		var rail := PackedVector2Array([a - n * 0.05, b - n * 0.05, b - n * 0.18, a - n * 0.18])
		_prism(rail, y + 0.3, y + 1.4, Color("#9fc0c4"), Color(0, 0, 0, 0), M_PAVILION + 0.5)
		for k in int(length / 6.0):
			var p := a.lerp(b, (k + 0.5) * 6.0 / length) - n * 0.9
			_prism(_square(p, 0.14), y + 0.3, y + 0.9, Color("#ffd89a"), Color("#ffd89a"), M_LAMP, M_LAMP)


## Skyliner's cut roof (the photo report, 2026-11-03): the shaft's top falls 24 m from the side
## `slope_to` points at to the far side, and a glass fin stands on the high edge, rising 20 m over
## it. Walls from `y0`; the roof is the sloped plane.
func _tower_cut(poly: PackedVector2Array, y0: float, hi: float, spec: Dictionary, wall: Color, roof: Color, skin: float) -> void:
	var axis: Vector2 = (spec["slope_to"] as Vector2).normalized()
	var c := _centre(poly)
	var lo_d := INF
	var hi_d := -INF
	for q in poly:
		lo_d = minf(lo_d, (q - c).dot(axis))
		hi_d = maxf(hi_d, (q - c).dot(axis))
	var drop: float = spec.get("cut_drop", 24.0)
	var top := func(q: Vector2) -> float:
		return lerpf(hi - drop, hi, inverse_lerp(lo_d, hi_d, (q - c).dot(axis)))
	var keep := _mode
	_mode = skin
	var run := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var ta: float = top.call(a)
		var tb: float = top.call(b)
		var n := _out(poly, a, b)
		var nv := Vector3(n.x, 0.0, n.y)
		var l := a.distance_to(b)
		# The straight part through _wall (it clips what the site's other walls already cover in
		# the plane: the mast's and the crown's), the sloped strip over it as one triangle or two.
		var low := minf(ta, tb)
		_wall(a, b, y0, low, n, wall, run)
		if absf(ta - tb) > 0.01:
			if ta > tb:
				_tri(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(a.x, ta, a.y), nv, wall,
						Vector2(run, low - _g), Vector2(run + l, low - _g), Vector2(run, ta - _g), ta - _g)
			else:
				_tri(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, tb, b.y), nv, wall,
						Vector2(run, low - _g), Vector2(run + l, low - _g), Vector2(run + l, tb - _g), tb - _g)
		run += l
	_mode = M_STONE
	# The sloped roof over the outline, untangled first (a mapped outline that doubles back would
	# triangulate into overlapping triangles: _cap does the same). A clear roof colour leaves it
	# open (Rondo 1's screen: walls only).
	if roof.a > 0.0:
		for flat in Geometry2D.merge_polygons(poly, PackedVector2Array()):
			if flat.size() >= 3 and not Geometry2D.is_polygon_clockwise(flat):
				_cut_roof(flat, top, roof)
				if spec.has("roof_plant"):
					_roof_plant(flat, top, int(spec["roof_plant"]))
	if spec.has("fin"):
		_cut_fin(poly, c, axis, hi, top, Color(spec["fin"]))
	_mode = keep


func _cut_roof(poly: PackedVector2Array, top: Callable, roof: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	for i in range(0, idx.size(), 3):
		var p0 := poly[idx[i]]
		var p1 := poly[idx[i + 1]]
		var p2 := poly[idx[i + 2]]
		var v0 := Vector3(p0.x, top.call(p0), p0.y)
		var v1 := Vector3(p1.x, top.call(p1), p1.y)
		var v2 := Vector3(p2.x, top.call(p2), p2.y)
		var nrm := (v1 - v0).cross(v2 - v0).normalized()
		if nrm.y < 0.0:
			nrm = -nrm
		_tri(v0, v1, v2, nrm, roof, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Skyliner's glass fin: a plate along the cut's high edge, 0.6 m thick, 20 m over the cut.
func _cut_fin(poly: PackedVector2Array, c: Vector2, axis: Vector2, hi: float, top: Callable, col: Color) -> void:
	var best := 0
	var best_dot := -INF
	for i in poly.size():
		var d := ((poly[i] + poly[(i + 1) % poly.size()]) * 0.5 - c).dot(axis)
		if d > best_dot and poly[i].distance_to(poly[(i + 1) % poly.size()]) > 10.0:
			best_dot = d
			best = i
	var a := poly[best]
	var b := poly[(best + 1) % poly.size()]
	var inward := -_out(poly, a, b)
	# 0.1 m in from the face, so the plate never shares the shaft's plane.
	var f0 := a.lerp(b, 0.15) + inward * 0.1
	var f1 := a.lerp(b, 0.6) + inward * 0.1
	var fin := PackedVector2Array([f0, f1, f1 + inward * 0.6, f0 + inward * 0.6])
	_prism(fin, minf(top.call(f0), top.call(f1)) - 1.0, hi + 20.0, col, col.lightened(0.2), M_PAVILION + 0.96875, M_STONE)


## Warsaw Unit's black strips (the photo report): a 4.5 m strip at each end and in the middle of
## every long face, 0.15 m proud of the glass. Solid cladding has no occupied panes on either path.
func _tower_strips(poly: PackedVector2Array, y0: float, y1: float, col: Color, c := Vector2.ZERO, s0 := 1.0, s1 := 1.0) -> void:
	var longest := 0.0
	for i in poly.size():
		longest = maxf(longest, poly[i].distance_to(poly[(i + 1) % poly.size()]))
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var l := a.distance_to(b)
		if l < longest * 0.5 or l < 20.0:
			continue
		var e := (b - a) / l
		var o := _out(poly, a, b) * 0.15
		for t: float in [0.0, 0.5 * l - 2.25, l - 4.5]:
			var p0 := a + e * t
			var p1 := a + e * (t + 4.5)
			var strip := PackedVector2Array([p0, p1, p1 + o, p0 + o])
			if absf(s0 - 1.0) < 0.0005 and absf(s1 - 1.0) < 0.0005:
				_prism(strip, y0, y1, col, col, M_STONE, M_STONE)
			else:
				# RD-1: on the tapering shaft the strip leans in with the glass.
				var keep := _mode
				_mode = M_STONE
				_frustum(_scaled(strip, c, s0), y0, _scaled(strip, c, s1), y1, col)
				_mode = keep


## Warsaw UNIT's Dragon Skin box: the OpenStreetMap colours of its parts (the box and its corner
## piece), the silver fascia over it, the green wall's leaves and the box's tenant sign.
const UNIT_SKIN_COLOURS := ["#485477", "#647481"]
const UNIT_FASCIA := Color("#c3c8cd")
const UNIT_LEAVES: Array[Color] = [Color("#3f6b34"), Color("#557d3a"), Color("#2f5a2e"), Color("#6b8a45")]
const UNIT_TENANT := "MODERATO"   ## the red name on the skin's top (a parody of the tenant's logo)
const UNIT_TENANT_COL := Color(1.0, 0.16, 0.14)


## Warsaw UNIT's Dragon Skin box (F's photos and notes, Mapillary 2020-26, 2026-11-19): the plates
## are the skin (building.gdshader S_SCALES); here the green wall, a planted strip 4.5 m wide in a
## recess at the south end of the box's east face (the night photo, the notes' third picture),
## its leaves in clumps, and the tenant's red name across the top of that face.
func _unit_skin_dress(parts: Array, g: float) -> void:
	var box := PackedVector2Array()
	var top := 0.0
	for b: Dictionary in parts:
		if str(b.get("c", "")).to_lower() == UNIT_SKIN_COLOURS[0] and float(b["mh"]) >= 8.5:
			box = _pts(b["p"])
			top = float(b["h"])
	if box.size() < 3:
		return
	# the east face: the longest edge whose outward normal points most to +x
	var best := -1
	var score := -INF
	for i in box.size():
		var a := box[i]
		var b := box[(i + 1) % box.size()]
		var l := a.distance_to(b)
		var sc := _out(box, a, b).x * l
		if l > 12.0 and sc > score:
			score = sc
			best = i
	if best < 0:
		return
	var a := box[best]
	var b := box[(best + 1) % box.size()]
	var o := _out(box, a, b)
	var e := (b - a).normalized()
	var l := a.distance_to(b)
	# the south end of the face (the larger z)
	var t0 := l - 6.0 if b.y > a.y else 1.5
	var p0 := a + e * t0
	var p1 := a + e * (t0 + 4.5)
	var y0 := g + 9.6
	var y1 := g + top - 0.4
	var keep := _mode
	_mode = M_STONE
	# the planted panel, 0.25 m proud, then the clumps on it (a fixed hash picks size and green)
	_prism(PackedVector2Array([p0, p1, p1 + o * 0.25, p0 + o * 0.25]), y0, y1, UNIT_LEAVES[2], UNIT_LEAVES[0], M_STONE, M_STONE)
	var rows := int((y1 - y0) / 1.3)
	for r in rows:
		for c in 3:
			var hsh := hash(Vector2i(r, c + 31))
			var w := 0.9 + 0.5 * float(hsh % 7) / 6.0
			var at := 0.4 + c * 1.45 + float(hsh % 5) * 0.08
			var q0 := p0 + e * at
			var q1 := p0 + e * minf(at + w, 4.4)
			var y := y0 + r * 1.3 + float(hsh % 3) * 0.2
			var col: Color = UNIT_LEAVES[hsh % UNIT_LEAVES.size()]
			_prism(PackedVector2Array([q0, q1, q1 + o * 0.6, q0 + o * 0.6]), y, minf(y + 1.1, y1), col, col.lightened(0.12), M_STONE, M_STONE)
	_mode = keep
	# the tenant's name: centred on the rest of the face, 3 m letters a little under the top
	var mid := a + e * ((l - 6.0) * 0.5 if b.y > a.y else 6.0 + (l - 6.0) * 0.5) + o * 0.05
	var k := 3.0 / (Neon.ROW_H * Neon.PIXEL)
	signs.append([UNIT_TENANT, Vector3(mid.x, y1 - 3.4, mid.y), Vector3(o.x, 0.0, o.y), k, UNIT_TENANT_COL])


## The Rondo Daszyńskiego towers' shop signs (F, 2026-11-19: "signs to bring life"): each entry
## [word, colour, t, inset] goes on the ground-floor face of the site that looks most towards the
## Rondo (or along `dir`, where the Rondo-facing face looks into a narrow gap), `t` of the way along it, `inset` m in (Mennica's lobby stands behind its columns): a dark
## fascia board 0.12 m proud with the lit word 0.9 m tall on it, 3.4 m over the pavement.
const RONDO_D := Vector2(-2697.0, 406.0)


func _shop_signs(parts: Array, g: float, shops: Array, dir := Vector2.ZERO) -> void:
	var best_a := Vector2.ZERO
	var best_b := Vector2.ZERO
	var best_o := Vector2.ZERO
	var score := -INF
	for b: Dictionary in parts:
		if float(b["mh"]) > 0.5 or float(b["h"]) < 5.0:
			continue
		var poly := _pts(b["p"])
		for i in poly.size():
			var a := poly[i]
			var c := poly[(i + 1) % poly.size()]
			var l := a.distance_to(c)
			if l < 10.0:
				continue
			var o := _out(poly, a, c)
			var to := dir if dir != Vector2.ZERO else (RONDO_D - (a + c) * 0.5).normalized()
			var sc := o.dot(to) * minf(l, 30.0)
			if sc > score:
				score = sc
				best_a = a
				best_b = c
				best_o = o
	if score <= 0.0:
		return
	var e := (best_b - best_a).normalized()
	var keep := _mode
	_mode = M_STONE
	for s: Array in shops:
		var word := str(s[0])
		var inset := float(s[3]) if s.size() > 3 else 0.0
		var y := g + (float(s[4]) if s.size() > 4 else 3.2)  # the board's foot over the ground
		var tall := float(s[5]) if s.size() > 5 else 0.9  # the letters' height
		var k := tall / (Neon.ROW_H * Neon.PIXEL)
		var mid := best_a.lerp(best_b, float(s[2])) - best_o * inset
		var half := 0.5 * k * Neon.length_of(word) + 0.4
		var board := PackedVector2Array([mid - e * half, mid + e * half, mid + e * half + best_o * 0.12, mid - e * half + best_o * 0.12])
		_prism(board, y, y + tall + 0.4, SHOP_BOARD, SHOP_BOARD, M_STONE, M_STONE)
		var at := mid + best_o * (0.12 - 0.38)  # map_builder puts the letters 0.4 m out: 2 cm off the board
		signs.append([word, Vector3(at.x, y + 0.2, at.y), Vector3(best_o.x, 0.0, best_o.y), k, Color(str(s[1]))])
	_mode = keep


const SHOP_BOARD := Color("#23272c")


## The hotel's dark band over its glazed ground floors (the HUB photo report), 0.2 m proud.
func _tower_band(poly: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	var wide := Geometry2D.offset_polygon(poly, 0.2)
	if wide.size() == 1:
		_prism(wide[0], y0, y1, col, col, M_STONE, M_STONE)


## A plan scaled by `k` about `c` (RD-1's taper).
func _scaled(poly: PackedVector2Array, c: Vector2, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in poly:
		out.append(c + (q - c) * k)
	return out


## RD-1 Warsaw Unit's gate (the report, street photos 2026-11-06): the base wings lifted 9 m stand
## over a glass hall set `inset` in, lit cool at night, under the wings' dark soffit.
func _gate_hall(lifted: Array[PackedVector2Array], g: float, lift: float, inset: float, col: Color) -> void:
	# The wings overlap (OpenStreetMap maps the base twice): one outline, their union's outer ring.
	var acc := lifted[0]
	for i in range(1, lifted.size()):
		acc = _largest(Geometry2D.merge_polygons(acc, lifted[i]))
	for m: PackedVector2Array in [acc]:
		_soffit(m, g + lift, col.darkened(0.35))
		var hall := Geometry2D.offset_polygon(m, -inset)
		for h in hall:
			if not Geometry2D.is_polygon_clockwise(h):
				_prism(h, g - 0.4, g + lift, Color("#9fb9cc"), Color(0, 0, 0, 0), M_PAVILION + 0.5, M_STONE)
		_collide(m)


## Generation Park Y's dark storeys (F's photos of 2026-11 and 2026-12-24 from the Rondo, both sides): the
## plant floors, two storeys tall, cross the whole grid as black louvres at a third and two thirds of
## the height, and the two top storeys the same under a pale parapet. The first version scattered
## black squares over the glass; from the air they read as holes.
func _tower_patches(poly: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	const STOREY := 3.9
	var keep := _mode
	_mode = M_STONE
	var rise := y1 - y0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var a1 := a + o * 0.1
		var b1 := b + o * 0.1
		for share: float in [0.34, 0.67]:
			var y := y0 + roundf(rise * share / STOREY) * STOREY
			_wall(a1, b1, y + 0.4, y + STOREY - 0.4, o, col)
		_wall(a1, b1, y1 - STOREY * 2.0, y1 - 1.2, o, col)
		_wall(a1, b1, y1 - 1.2, y1 + 0.3, o, GPY_PARAPET)
	_mode = keep


const GPY_PARAPET := Color("#b9bcbc")


## RD-4 the HUB's roofs (the report's ortho): a 1.5 m parapet with a silver edge, its inner face
## too, and a grey plant block of `plant` metres (along the longest edge, across) in the middle.
## With `screen` (F's HUB photos, 2026-11-19) the curtain wall runs on that far over the roof in the
## tower's own glass, hiding the plant, under a dark crown band and a silver coping.
func _tower_roof(poly: PackedVector2Array, y: float, col: Color, plant: Vector2, screen := 0.0,
		glass := Color.WHITE) -> void:
	var keep := _mode
	_mode = M_STONE
	var top := y + (screen if screen > 0.0 else 1.5)
	if screen > 0.0:
		# plain glass: the skin would light rooms in it at night, and there are none up there
		_prism(poly, y, top, glass.darkened(0.08), Color(0, 0, 0, 0), M_STONE)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var o := _out(poly, a, b)
			_wall(a + o * 0.08, b + o * 0.08, top - 1.8, top - 0.4, o, HUB_CROWN)
			_wall(a + o * 0.1, b + o * 0.1, top - 0.4, top, o, col)  # the silver coping
	else:
		_prism(poly, y, top, col, Color(0, 0, 0, 0), M_STONE)
		# The deck inside the parapet: without it the tower's top was an open box (F, 2026-11-24:
		# Cosmopolitan and the Warsaw Financial Centre showed the podium through their roofs).
		_cap(poly, y - 0.05, col.darkened(0.05))
	var inner := Geometry2D.offset_polygon(poly, -0.3)
	if inner.size() == 1:
		var r := inner[0]
		for i in r.size():
			var a := r[i]
			var b := r[(i + 1) % r.size()]
			_wall(a, b, y, top, -_out(r, a, b), col.darkened(0.15))
	if plant.x > 0.0:
		var c := _centre(poly)
		var e := Vector2.RIGHT
		var longest := 0.0
		for i in poly.size():
			var d := poly[(i + 1) % poly.size()] - poly[i]
			if d.length() > longest:
				longest = d.length()
				e = d.normalized()
		var n := Vector2(-e.y, e.x)
		var hx := e * plant.x * 0.5
		var hz := n * plant.y * 0.5
		var box := PackedVector2Array([c - hx - hz, c + hx - hz, c + hx + hz, c - hx + hz])
		_prism(box, y, y + 4.5, Color("#a4a9ad"), Color("#8f9599"), M_STONE, M_STONE)
		for k in 3:
			# fan units along the block's long side
			var f := c - hx * 0.6 + hx * 0.6 * k + n * (plant.y * 0.5 + 2.0)
			_prism(_square(f, 1.1), y, y + 1.6, Color("#9aa0a4"), Color("#5f6569"), M_STONE, M_STONE)
	_mode = keep


const HUB_CROWN := Color("#1f252c")
const ROOF_RAIL := Color("#c9dbe2")
const ROOF_DECK := Color("#8a7a6c")
const ROOF_STEEL := Color("#cfd1cc")
const ROOF_SOFA := Color("#3e4044")
const ROOF_TABLE := Color("#d9d3c7")
const ROOF_CYPRESS := Color("#2f4a2c")


## The Roof, the bar on the HUB hotel's top (F's photo, 2026-11-19; the hotel's own pages): a
## pale glass screen round the edge, grey timber decking, a glazed lounge lit warm on the half
## away from the Rondo, and on the Rondo's round end an open pale steel pergola strung with
## festoon lights over pale tables and dark wicker sofas, olives and cypresses along the rail. The bar's name, "NA DACHU" ("on
## the roof"), sits over the lounge's door; the hotel's (a parody) on the screen's long side.
func _the_roof(poly: PackedVector2Array, y: float) -> void:
	var none := Color(0, 0, 0, 0)
	var keep := _mode
	_mode = M_STONE
	var rail := 2.4
	_prism(poly, y, y + rail, ROOF_RAIL, none, M_STONE)
	var inner := Geometry2D.offset_polygon(poly, -0.15)
	if inner.size() != 1:
		_mode = keep
		return
	var r := inner[0]
	for i in r.size():
		var a := r[i]
		var b := r[(i + 1) % r.size()]
		_wall(a, b, y, y + rail, -_out(r, a, b), ROOF_RAIL.darkened(0.2))
	_prism(r, y, y + 0.25, ROOF_DECK, ROOF_DECK.lightened(0.1), M_STONE, M_STONE)
	var d := y + 0.25
	# The plan's long axis (the two points furthest apart: the round ends' tips), its middle and
	# half-width; the round end nearer the Rondo carries the pergola, the other the lounge.
	var p0 := poly[0]
	var p1 := poly[0]
	for a in poly:
		for b in poly:
			if a.distance_squared_to(b) > p0.distance_squared_to(p1):
				p0 = a
				p1 = b
	var c := (p0 + p1) * 0.5
	var ax := (p1 - p0).normalized()
	if ax.dot(RONDO_D - c) < 0.0:
		ax = -ax
	var side := Vector2(-ax.y, ax.x)
	var half_l := 0.5 * p0.distance_to(p1)
	var half_w := 0.0
	for a in poly:
		half_w = maxf(half_w, absf((a - c).dot(side)))
	# the lounge: the far half, 2.5 m in from the rail, 4 m of warm-lit glass under a dark roof
	var far := PackedVector2Array([c - ax * (half_l + 5.0) - side * (half_w + 5.0), c - ax * (half_l + 5.0) + side * (half_w + 5.0),
			c - ax * 2.0 + side * (half_w + 5.0), c - ax * 2.0 - side * (half_w + 5.0)])
	var shrunk := Geometry2D.offset_polygon(poly, -2.5)
	if shrunk.size() == 1:
		for lounge in Geometry2D.intersect_polygons(shrunk[0], far):
			if Geometry2D.is_polygon_clockwise(lounge):
				continue
			_prism(lounge, d, d + 3.8, Color("#e4cfa6"), Color("#7f8388"), M_PAVILION, M_STONE)
			_mode = M_STONE
			var door := c - ax * 2.0
			signs.append(["NA DACHU", Vector3(door.x, d + 2.6, door.y) + Vector3(ax.x, 0.0, ax.y) * -0.3,
					Vector3(ax.x, 0.0, ax.y), 0.95 / (Neon.ROW_H * Neon.PIXEL), Color("#ffb46b")])
	# the pergola: posts on a 5 m by 6.5 m grid over the near end, beams both ways at 3 m
	var xs := [-10.0, -5.0, 0.0, 5.0, 10.0]
	var zs := [4.0, 10.5, 17.0]
	var ph := 3.0
	var at := func(u: float, v: float) -> Vector2: return c + side * u + ax * v
	for u: float in xs:
		for v: float in zs:
			_prism(_square(at.call(u, v), 0.12), d, d + ph, ROOF_STEEL, ROOF_STEEL, M_STONE, M_STONE)
	for v: float in zs:
		var p: Vector2 = at.call(xs[0], v)
		var q: Vector2 = at.call(xs[-1], v)
		_beam(Vector3(p.x, d + ph, p.y), Vector3(q.x, d + ph, q.y), 0.22, ROOF_STEEL)
	for u: float in xs:
		var p: Vector2 = at.call(u, zs[0])
		var q: Vector2 = at.call(u, zs[-1])
		_beam(Vector3(p.x, d + ph + 0.2, p.y), Vector3(q.x, d + ph + 0.2, q.y), 0.14, ROOF_STEEL)
	# festoons zig-zag under the beams, a bulb every metre or so
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var p: Vector2 = at.call(xs[i], zs[j] if i % 2 == 0 else zs[j + 1])
			var q: Vector2 = at.call(xs[i + 1], zs[j + 1] if i % 2 == 0 else zs[j])
			_pow_festoon(Vector3(p.x, d + ph - 0.1, p.y), Vector3(q.x, d + ph - 0.1, q.y), 0.45, 6)
	_mode = M_STONE
	# pale tables with two dark wicker sofas each, in the pergola's bays
	for u: float in [-7.5, -2.5, 2.5, 7.5]:
		for v: float in [7.25, 13.75]:
			var t: Vector2 = at.call(u, v)
			_prism(_square(t, 0.45), d, d + 0.75, ROOF_TABLE.darkened(0.2), ROOF_TABLE, M_STONE, M_STONE)
			for sd: float in [-1.3, 1.3]:
				var sofa := PackedVector2Array([t + side * (sd - 0.4) - ax * 0.9, t + side * (sd + 0.4) - ax * 0.9,
						t + side * (sd + 0.4) + ax * 0.9, t + side * (sd - 0.4) + ax * 0.9])
				_prism(sofa, d, d + 0.55, ROOF_SOFA, ROOF_SOFA.lightened(0.15), M_STONE, M_STONE)
	# olives and cypresses in planters 2 m in from the rail, every 5 m round the near end
	var ring := Geometry2D.offset_polygon(poly, -2.0)
	if ring.size() == 1:
		var last := Vector2(INF, INF)
		var n := 0
		for p: Vector2 in ring[0]:
			if (p - c).dot(ax) < 3.0 or p.distance_to(last) < 5.0:
				continue
			last = p
			_prism(_square(p, 0.5), d, d + 0.7, Color("#8b8f90"), Color("#5a4a3c"), M_STONE, M_STONE)
			if n % 2 == 0:
				_varso_tree(p, d + 0.7, 2.8, 1.0)
			else:
				_mode = M_STONE
				_frustum(_circle(p, 0.55, 6), d + 0.7, _circle(p, 0.08, 6), d + 4.2, ROOF_CYPRESS, ROOF_CYPRESS)
			n += 1
	_mode = keep
	# the hotel's name on the screen's long side, as on the real one
	_crown_signs(poly, y + rail, "KORONA PLAZA", Color(0.94, 0.95, 1.0), 1.2, 0.45)


## Letters on a round tower's band with no board (the HUB hotel's grey band, F's street photo):
## each [word, colour, direction, height over the ground, letter height] stands where the outline
## reaches furthest that way, square to that direction, so a round end carries a name too.
func _ring_signs(poly: PackedVector2Array, g: float, list: Array) -> void:
	for s: Array in list:
		var dir := (s[2] as Vector2).normalized()
		var far := poly[0]
		for q in poly:
			if q.dot(dir) > far.dot(dir):
				far = q
		var k := float(s[4]) / (Neon.ROW_H * Neon.PIXEL)
		# the band stands 0.2 m proud; map_builder puts letters 0.4 m out from this point
		var at := far + dir * 0.3  # clear of a round end's curve under the word's ends
		signs.append([str(s[0]), Vector3(at.x, g + float(s[3]), at.y), Vector3(dir.x, 0.0, dir.y), k, Color(str(s[1]))])


## RD-4 the HUB podium's skylight (the report's ortho): a glazed ridge over a steel kerb on the
## 10.9 m podium between the two towers, lit cool at night, and green plant strips either side.
func _podium_skylight(r: Rect2, podium_h: float) -> void:
	var ring := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var gy := _ground_under(ring)
	var y := gy + podium_h
	_prism(ring, y, y + 0.6, Color("#3a3f44"), Color("#3a3f44"), M_STONE, M_STONE)
	var cx := r.get_center().x
	var ridge := PackedVector2Array([Vector2(cx - 0.15, r.position.y + 0.8), Vector2(cx + 0.15, r.position.y + 0.8),
			Vector2(cx + 0.15, r.end.y - 0.8), Vector2(cx - 0.15, r.end.y - 0.8)])
	var keep := _mode
	_mode = M_PAVILION + 0.5
	_frustum(ring, y + 0.6, ridge, y + 2.6, Color("#9fc3d6"), Color("#9fc3d6"))
	_mode = keep
	for side: float in [-1.0, 1.0]:
		var x0 := (r.position.x - 4.0) if side < 0.0 else (r.end.x + 2.0)
		var strip := PackedVector2Array([Vector2(x0, r.position.y), Vector2(x0 + 2.0, r.position.y),
				Vector2(x0 + 2.0, r.end.y), Vector2(x0, r.end.y)])
		_prism(strip, y, y + 0.45, Color("#6c7a5c"), Color("#6f8f4e"), M_STONE, M_STONE)


## RD-3 the terraces' roofs, found once with the whole map (a sector's build sees only its own
## buildings): for each (x, roof height, z) the outline at that height holding the point, and the
## higher blocks standing on it.
func _find_terraces(points: Array) -> Array:
	var out: Array = []
	for t: Vector3 in points:
		var at := Vector2(t.x, t.z)
		var roof := PackedVector2Array()
		var over: Array[PackedVector2Array] = []
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() >= 3 and absf(float(bld["h"]) - t.y) < 0.3 and Geometry2D.is_point_in_polygon(at, q):
				roof = q
		if roof.size() < 3:
			push_warning("landmarks: no %.1f m roof at %s for a terrace" % [t.y, at])
			continue
		# Only blocks whose middle stands on this roof (the parts bake_sectors.py keeps for the
		# wing's named outline, so both city paths find the same).
		var box := _box_of([roof])
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() < 3 or float(bld["h"]) <= t.y + 1.0 or float(bld["mh"]) >= t.y + 1.0:
				continue
			var c := _centre(q)
			if box.has_point(c) and Geometry2D.is_point_in_polygon(c, roof):
				over.append(q)
		out.append([roof, t.y, over])
	return out


## RD-3 a decked roof terrace on one of Generation Park's low wings (the report, ortho_wide): on
## the roof at `h` that holds `at`, timber decking 1.5 m in from the edge, red café tables and
## small trees in planters, none where a higher block stands on the roof.
func _roof_terrace(roof: PackedVector2Array, h: float, over: Array) -> void:
	var gy := _ground_under(roof)
	var y := gy + h
	var deck := Geometry2D.offset_polygon(roof, -1.5)
	if deck.size() != 1:
		return
	var keep := _mode
	_mode = M_STONE
	_prism(deck[0], y, y + 0.2, Color("#7a5c44"), Color("#9a7556"), M_STONE, M_STONE)
	var box := _box_of([deck[0]])
	var n := 0
	var x := box.position.x + 3.0
	while x < box.end.x - 2.0:
		var z := box.position.y + 3.0
		while z < box.end.y - 2.0:
			var p := Vector2(x, z)
			var free := Geometry2D.is_point_in_polygon(p, deck[0])
			for q in over:
				if free and Geometry2D.is_point_in_polygon(p, q) or free and _dist_to_ring(p, q) < 2.5:
					free = false
			if free:
				if (n % 2) == 0:
					_prism(_square(p, 0.6), y + 0.2, y + 0.75, Color("#6a6f72"), Color("#5a6b3e"), M_STONE, M_STONE)
					_varso_tree(p, y + 0.75, 3.6, 1.3)
				else:
					_prism(_square(p, 0.45), y + 0.2, y + 0.95, Color("#b5342c"), Color("#c23c32"), M_STONE, M_STONE)
				n += 1
			z += 9.0
		x += 9.0
	_mode = keep


## Novotel's cut-off top (the Rondo photos): the shaft ends in two setbacks, 1.4 m in and 2.8 m
## in, each 2.2 m tall, so the corners read chamfered from the street, in the shaft's white.
func _chamfered_top(poly: PackedVector2Array, roof_y: float, wall: Color) -> void:
	var y := roof_y
	for inset: float in [1.4, 2.8]:
		var shrunk := Geometry2D.offset_polygon(poly, -inset)
		if shrunk.is_empty():
			return
		_prism(shrunk[0], y, y + 2.2, wall, wall.darkened(0.1), skin_use(S_TILE, Use.SERVICE), M_STONE)
		y += 2.2


## The dusk loop (2026-10-31): what lights up a tower's crown after dark. The tallest part
## `poly` (roof at g + top_h): the Marriott's bands and mast, a hotel's name, and red
## aviation lights on a roof of 100 m or more (the Spire and Złota 44 do theirs in their own
## builders).
func _dusk_details(spec: Dictionary, poly: PackedVector2Array, g: float, top_h: float) -> void:
	if poly.size() < 3:
		return
	if spec.get("marriott", false):
		_marriott(poly, g, top_h)
	if spec.get("babka", false):
		_babka(poly, g, top_h)
	if spec.has("sign") and not spec.get("crown_sign", false):
		_crown_signs(poly, g + top_h, str(spec["sign"]), spec.get("sign_col", DUSK_WARM), 3.0,
				0.75 if spec.get("marriott", false) else 0.7)
	if spec.has("base_sign"):
		# A shop's name over the ground floor on the south and east faces (Rondo 1's clinic).
		_crown_signs(poly, g + 5.2, str(spec["base_sign"]), Color(0.75, 1.0, 0.95), 0.0, 0.3)
	if spec.has("vsign"):
		_crown_signs(poly, g + top_h, str(spec["vsign"]), VSIGN_BLUE, 5.0, 0.5, true)
		_vsign_tail(poly, g + top_h - 5.0 - 7.04 * str(spec["vsign"]).length())
	if top_h >= 100.0 and spec["key"] != "zlota44" and spec["key"] != "spire":
		var roof_y := func(_q: Vector2) -> float: return g + top_h
		if spec.get("crest", "") == "slope":
			roof_y = _slope_roof(poly, g + top_h, g + top_h - 24.0)
		_aviation(poly, roof_y)


const DUSK_WARM := Color(1.0, 0.95, 0.86)

## NOWOTEL's name: blue neon, letter over letter down the shaft (the Rondo photos).
const VSIGN_BLUE := Color(0.18, 0.42, 1.0)


## The Nowotel's tail under its stacked name (the Rondo night photos): an orange rule, the
## chain's parody line (ACORN over HOTELS) in the same blue, on the faces the name is on.
func _vsign_tail(poly: PackedVector2Array, y: float) -> void:
	_crown_signs(poly, y - 1.0, "--", Color(1.0, 0.5, 0.15), 0.0, 0.3)
	_crown_signs(poly, y - 3.5, "ACORN", VSIGN_BLUE, 0.0, 0.3)
	_crown_signs(poly, y - 6.5, "HOTELS", VSIGN_BLUE, 0.0, 0.26)


## Centrum LIM's tower, the Presidential hotel (docs/landmarks/specs/lim.md, 2026-11-15 from 25
## photos): the mapped 140 m square with its corners cut 3 m back. The cut corners are white
## panelled piers with grooves, each glass face ends in a white edge strip with a thin light up
## it at night; two dark bands on the glass faces only (the top 7 m under the hotel's name, 4 m
## at 62% under the electronics maker's parody SAMSONG), a white parapet, a plant box and a red
## and white lattice mast to 170 m with two platforms. The glass itself is the parts loop's
## (M_GLASS). The name on the crown goes up with the `sign` key (_dusk_details).
const LIM_PIER := Color("#e4e6e3")
const LIM_DARK_BAND := Color("#14191c")
const LIM_MAST_RED := Color("#c8322b")
const LIM_MAST_WHITE := Color("#e8e8e4")
const LIM_TOWER_FOOT := 15.0   ## the podium's roof, where the tower's white piers start


func _marriott(poly: PackedVector2Array, g: float, h: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var y0 := g + LIM_TOWER_FOOT
	var roof := g + h
	var mid := g + 0.62 * h
	var along := Vector2.RIGHT
	var longest := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := kit_front(a, b)
		if _b.dot(_out(poly, a, b)) < 0.0:
			length = kit_front(b, a)
		if length > longest:
			longest = length
			along = _a
		if length < 6.0:
			# A corner pier's face: white panels 4 cm proud, two grooves.
			_wall(_w(0.0, 0.04), _w(length, 0.04), y0, roof, _b, LIM_PIER)
			for k in range(1, 3):
				var u := length * float(k) / 3.0
				_wall(_w(u - 0.04, 0.08), _w(u + 0.04, 0.08), y0, roof - 0.3, _b, LIM_PIER.darkened(0.22))
			continue
		# A glass face: a white edge strip at each end, 0.5 m wide and 0.12 m proud.
		for e: Vector2 in [Vector2(0.0, 0.5), Vector2(length - 0.5, length)]:
			_wall(_w(e.x, 0.12), _w(e.y, 0.12), y0, roof, _b, LIM_PIER)
			_wall(_w(e.x, -0.02), _w(e.x, 0.12), y0, roof, -_a, LIM_PIER.darkened(0.1))
			_wall(_w(e.y, 0.12), _w(e.y, -0.02), y0, roof, _a, LIM_PIER.darkened(0.1))
		# The night light up the corner (F's night photos), on the strip at the face's start.
		_mode = M_LAMP
		_wall(_w(0.12, 0.16), _w(0.32, 0.16), y0 + 1.0, roof - 0.5, _b, LIM_PIER)
		_mode = M_STONE
		# The two dark bands between the strips, 0.15 m proud, with their tops and undersides.
		for band: Vector2 in [Vector2(roof - 7.0, roof), Vector2(mid - 2.0, mid + 2.0)]:
			_wall(_w(0.5, 0.15), _w(length - 0.5, 0.15), band.x, band.y, _b, LIM_DARK_BAND)
			var p0 := _w(0.5, 0.0)
			var p1 := _w(length - 0.5, 0.0)
			var q0 := _w(0.5, 0.15)
			var q1 := _w(length - 0.5, 0.15)
			_quad(Vector3(p0.x, band.y, p0.y), Vector3(q0.x, band.y, q0.y), Vector3(q1.x, band.y, q1.y),
					Vector3(p1.x, band.y, p1.y), Vector3.UP, LIM_DARK_BAND.lightened(0.1))
			_quad(Vector3(p1.x, band.x, p1.y), Vector3(q1.x, band.x, q1.y), Vector3(q0.x, band.x, q0.y),
					Vector3(p0.x, band.x, p0.y), Vector3.DOWN, LIM_DARK_BAND)
	_tower_roof(poly, roof, LIM_PIER, Vector2.ZERO)
	var c := _centre(poly)
	var side := Vector2(-along.y, along.x)
	var sq := func(r: float) -> PackedVector2Array:
		return PackedVector2Array([c + (along + side) * r, c + (-along + side) * r, c + (-along - side) * r, c + (along - side) * r])
	_prism(sq.call(4.0), roof, roof + 3.0, Color("#4a4f53"), Color("#3e4245"), M_STONE, M_STONE)
	_lim_mast(c, along, side, roof + 3.0, g + 170.0)
	_crown_signs(poly, mid, "SAMSONG", DUSK_WARM, 0.0, 0.75)
	_mode = keep


## The mast (photos 1 and 3): a square lattice 2.4 m wide at the foot and 1.2 m at the head, in
## eight panels painted red and white by turns, two platforms, a pole and the red lamp.
func _lim_mast(c: Vector2, along: Vector2, side: Vector2, foot: float, head: float) -> void:
	var corners := func(y: float) -> Array:
		var r := lerpf(1.2, 0.6, (y - foot) / (head - foot))
		var out := []
		for q: Vector2 in [along + side, -along + side, -along - side, along - side]:
			var p := c + q * r
			out.append(Vector3(p.x, y, p.y))
		return out
	var panels := 8
	for j in panels:
		var ya := lerpf(foot, head, float(j) / panels)
		var yb := lerpf(foot, head, float(j + 1) / panels)
		var col := LIM_MAST_RED if j % 2 == 0 else LIM_MAST_WHITE
		var ca: Array = corners.call(ya)
		var cb: Array = corners.call(yb)
		for k in 4:
			var k2 := (k + 1) % 4
			_beam(ca[k], cb[k], 0.25, col)
			if j % 2 == 0:
				_beam(ca[k], cb[k2], 0.12, col)
			else:
				_beam(ca[k2], cb[k], 0.12, col)
	var steel := Color("#8a8f93")
	for y: float in [foot + 9.0, foot + 18.0]:
		var r := lerpf(1.2, 0.6, (y - foot) / (head - foot)) + 0.6
		var deck := PackedVector2Array([c + (along + side) * r, c + (-along + side) * r, c + (-along - side) * r, c + (along - side) * r])
		_prism(deck, y - 0.4, y, steel, steel.lightened(0.1), M_STONE, M_STONE)
		_soffit(deck, y - 0.4, steel.darkened(0.25))
	_frustum(_circle(c, 0.2, 6), head, _circle(c, 0.08, 6), head + 1.6, steel)
	_red_lamp(_square(c, 0.25), head + 1.6, head + 2.2)


# --- Babka Tower (Rondo Babka; spec docs/landmarks/specs/babka.md) ---------------------------

## v3, 2026-11-28 (the facade recipe, docs/design/facade-kit.md section 9; 3D Tiles and Street
## View): the stone tower keeps the punched skin on its shaft and gets what the eye lands on as
## real parts: the glazed loggia stack on both long faces, the roof plant, the mast. The mapped
## 34 m outline round its foot is really three buildings, and each street face is now dressed as
## its own: the grey office block by the roundabout (square coffered windows over green shop
## fronts), the cream flats wing on the west (balcony stacks, white top floors) and the white
## flats on the east and south. Courtyard faces keep the skin.
const BABKA_LOGGIA := Color("#a9b8c4")
const BABKA_STONE := Color("#d9d8d3")
const BABKA_ROOF := Color("#a9a59e")     # pale gravel (3D Tiles, 2026-12-23)
const BABKA_GREEN := Color("#5f7f45")
const BABKA_RED := Color("#c8322b")
const BABKA_OFFICE := Color("#b3b6b5")   # the office block's grey stone (3D Tiles face 073)
const BABKA_COFFER := Color("#878c8f")   # the darker square each office window sits in
const BABKA_CREAM := Color("#e3d3ad")    # the west flats wing's plaster (Street View, 2024)
const BABKA_WHITE := Color("#ecebe5")    # the east and south flats, the cream wing's top floors
const BABKA_SHOP := Color("#2f9a4a")     # the green shop fascia under the office block
const BABKA_BLOCK_TOP := 34.0
const BABKA_GROUND := 4.6                # the shop floor's height
const BABKA_FLOOR := 3.2


func _babka(poly: PackedVector2Array, g: float, h: float) -> void:
	var keep := _mode
	var roof := g + h
	_mode = M_STONE
	# The glazed loggia stack: three wide loggias a floor down the middle of both long faces,
	# from over the block's roof to under the name's floor.
	var n := poly.size()
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var length := kit_front_out(a, b, _out(poly, a, b))
		if length < 20.0:
			continue
		kit_face(0.05)
		kit_flat(5.0)
		var y := g + BABKA_BLOCK_TOP + 1.4
		while y + BABKA_FLOOR < roof - 6.4:
			for k: float in [-1.0, 0.0, 1.0]:
				kit_loggia(length * 0.5 + k * 5.0, y, 2.75, 2.3, Rail.GLASS, BABKA_LOGGIA, BABKA_STONE, PAL_GLASS_STEEL)
			y += BABKA_FLOOR
		kit_face(0.0)
	_mode = M_STONE
	# The string course where the block's roof meets the tower.
	var course := Geometry2D.offset_polygon(poly, 0.3)
	if course.size() == 1:
		_prism(course[0], g + BABKA_BLOCK_TOP + 0.6, g + BABKA_BLOCK_TOP + 1.2, BABKA_STONE, BABKA_STONE, M_STONE, M_STONE)
		_soffit(course[0], g + BABKA_BLOCK_TOP + 0.6, BABKA_STONE.darkened(0.3))
	# The top two floors, 0.1 m proud in the same stone: the name goes on them.
	var crown := Geometry2D.offset_polygon(poly, 0.1)
	if crown.size() == 1:
		_prism(crown[0], roof - 6.4, roof, BABKA_STONE, Color(0, 0, 0, 0), M_STONE)
	# The roof: a parapet, the plant room in the middle and four cooling units round it.
	_parapet(poly, roof, 1.1, BABKA_STONE)
	var c := _centre(poly)
	var plant := Geometry2D.offset_polygon(poly, -6.5)
	if plant.size() == 1:
		_prism(plant[0], roof, roof + 3.0, BABKA_STONE.darkened(0.12), BABKA_ROOF, M_STONE, M_STONE)
	for q: Vector2 in [poly[3], poly[4], poly[11], poly[12]] if n == 15 else []:
		var at := q + (c - q).normalized() * 5.0
		_prism(_square(at, 1.6), roof, roof + 1.5, PAL_ALUMINIUM.darkened(0.15), PAL_DARK_STEEL, M_STONE, M_STONE)
	# White walls between the plant's wells, tanks in them.
	if plant.size() == 1:
		_parapet(plant[0], roof + 3.0, 0.9, BABKA_WHITE)
		for k in 5:
			var well := c + Vector2.from_angle(k * TAU / 5.0 + 0.4) * 4.2
			_prism(_square(well, 1.25), roof + 3.0, roof + 4.0, PAL_DARK_STEEL.lightened(0.25 * (k % 2)), PAL_DARK_STEEL.lightened(0.1), M_STONE, M_STONE)
	# The red lattice mast on the plant room, a lamp on top.
	var m := c + (poly[0] - c).normalized() * 3.0
	_prism(_square(m, 0.32), roof + 3.0, roof + 15.0, BABKA_RED, BABKA_RED, M_STONE, M_STONE)
	_prism(_square(m, 0.36), roof + 7.0, roof + 8.0, BABKA_STONE, BABKA_STONE, M_STONE, M_STONE)
	_prism(_square(m, 0.36), roof + 11.5, roof + 12.5, BABKA_STONE, BABKA_STONE, M_STONE, M_STONE)
	_red_lamp(_square(m, 0.2), roof + 15.0, roof + 15.4)
	_mode = keep


## The three buildings round the tower's foot (one mapped outline, 34 m): every wall is drawn
## by what stands there. A face that looks into the yard (or lies on the tower) keeps the punched
## skin; a street face is the office block (west of the tower, within 16 m of it), the cream
## flats (the rest of the west) or the white flats (east and south), each with its own windows.
func _babka_block(block: PackedVector2Array, tower: PackedVector2Array) -> void:
	var g := _ground_under(block)
	_g = g
	var top := g + BABKA_BLOCK_TOP
	var tc := _centre(tower)
	var n := block.size()
	for i in n:
		var a := block[i]
		var b := block[(i + 1) % n]
		if a.distance_to(b) < 0.05:
			continue
		var out := _out(block, a, b)
		var mid := (a + b) * 0.5
		var near := _babka_gap(mid, tower)
		if near < 0.6:
			continue  # the wall lies on the tower's own
		var kind := 2  # 0 yard, 1 office, 2 white flats, 3 cream flats
		if _babka_into_yard(mid, out, block):
			kind = 0
		elif near < 16.0 and mid.x < tc.x:
			kind = 1
		elif out.x < -0.7:
			kind = 3
		var width := kit_front_out(a, b, out)
		var from := _w(0.0, 0.0)
		var to := _w(width, 0.0)
		match kind:
			0:
				_mode = M_SKIN + float(S_PUNCHED) / 16.0
				_wall(from, to, g - 0.4, top, _b, BABKA_WHITE.darkened(0.06))
			1:
				_babka_office(width, g, top)
				_mode = M_STONE
				_wall(from, to, g - 0.4, top, _b, BABKA_OFFICE)
			_:
				var cream := kind == 3
				_babka_flats(width, g, top, cream)
				_mode = M_STONE
				var split := top - 2.0 * BABKA_FLOOR - 0.6 if cream else top
				_wall(from, to, g - 0.4, split, _b, BABKA_CREAM if cream else BABKA_WHITE)
				if cream:
					_wall(from, to, split, top, _b, BABKA_WHITE)
	_mode = M_STONE
	_cap(block, top, BABKA_ROOF)
	_parapet(block, top, 0.6, BABKA_STONE)
	_collide(block)
	# Planters 3 m out from the tower's corners, where that lands on the block's roof.
	for q in tower:
		var at := q + (q - tc).normalized() * 3.0
		if Geometry2D.is_point_in_polygon(at, block) and not Geometry2D.is_point_in_polygon(at, tower):
			_prism(_square(at, 0.9), top, top + 1.4, BABKA_GREEN.darkened(0.2), BABKA_GREEN, M_STONE, M_STONE)


## What stands on the flats' roofs and the row of balconies on the avenue (3D Tiles, 2026-12-23): the
## balcony row is mapped as a house of its own, 27 m tall on a two-storey colonnade; the office corner
## carries a lawn behind its parapet, the flats a long grey sheet roof and scattered plant.
func _babka_gallery() -> void:
	var g := _g
	_mode = M_STONE
	var row: PackedVector2Array = [Vector2(-2726.2, -2173.7), Vector2(-2729.4, -2172.7), Vector2(-2746.2, -2226.3), Vector2(-2743.0, -2227.3)]
	_prism(row, g + 7.4, g + 27.4, BABKA_CREAM, BABKA_ROOF, M_STONE, M_STONE)
	_soffit(row, g + 7.4, BABKA_CREAM.darkened(0.3))
	_collide(row)
	_parapet(row, g + 27.4, 1.0, BABKA_WHITE)
	var width := kit_front_out(row[1], row[2], Vector2(-1.0, 0.31))
	var bays := 9
	var bay := width / bays
	for k in bays + 1:
		var u := clampf(bay * k, 0.4, width - 0.4)
		_kbox(u - 0.4, u + 0.4, -0.9, 0.0, g - 0.5, g + 7.4, BABKA_CREAM.darkened(0.06))
	kit_flat(bay)
	for f in 6:
		var y := g + 7.7 + BABKA_FLOOR * f
		for k in bays:
			var u := bay * (k + 0.5)
			if k % 3 == 1:
				kit_casements([u - 1.4, u + 1.4], [y + 0.9], 1.5, 0.65, BABKA_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
			else:
				kit_loggia(u, y, 2.75, 2.35, Rail.SOLID, BABKA_WHITE, BABKA_CREAM)
		kit_ledge(0.0, width, y - 0.25, 0.2, BABKA_WHITE, 0.12)
	var top := g + BABKA_BLOCK_TOP
	var lawn: PackedVector2Array = [Vector2(-2743.3, -2245.6), Vector2(-2741.2, -2264.4), Vector2(-2736.6, -2266.0), Vector2(-2729.0, -2242.6),
			Vector2(-2733.4, -2241.2), Vector2(-2734.4, -2237.4), Vector2(-2737.4, -2236.6), Vector2(-2740.0, -2245.6)]
	_cap(lawn, top + 0.08, BABKA_GREEN)
	# The sheet roof: a shallow vault in four slopes, 9 m wide, down the middle of the west wing.
	var from := Vector2(-2727.6, -2189.0)
	var to := Vector2(-2737.6, -2221.0)
	var length := kit_front(from, to)
	var shape: Array = [Vector2(-4.2, 0.0), Vector2(-4.2, 2.0), Vector2(-1.6, 3.1), Vector2(1.6, 3.1), Vector2(4.2, 2.0), Vector2(4.2, 0.0)]
	var metal := Color("#9aa6af")
	for i in shape.size() - 1:
		var p: Vector2 = shape[i]
		var q: Vector2 = shape[i + 1]
		kit_seamed_pitch(Vector3(0.0, top + p.y, p.x), Vector3(length, top + p.y, p.x), Vector3(0.0, top + q.y, q.x),
				Vector3(length, top + q.y, q.x), metal, 2.2)
	for end: float in [0.0, length]:
		_kbox(end - 0.1, end + 0.1, -4.2, 4.2, top, top + 2.1, metal.darkened(0.12))
	_mode = M_STONE
	for at: Vector2 in [Vector2(-2736.0, -2229.0), Vector2(-2732.4, -2227.6), Vector2(-2738.6, -2231.2), Vector2(-2722.0, -2181.0), Vector2(-2716.0, -2181.6),
			Vector2(-2706.5, -2184.4), Vector2(-2699.0, -2188.0), Vector2(-2692.0, -2190.6), Vector2(-2684.0, -2189.0), Vector2(-2676.0, -2191.6),
			Vector2(-2668.0, -2193.6), Vector2(-2672.0, -2203.0), Vector2(-2676.4, -2216.0), Vector2(-2680.6, -2229.0)]:
		var h := _hash01(at.x, at.y)
		_prism(_square(at, 0.8 + 0.9 * h), top, top + 1.1 + 1.4 * h, BABKA_WHITE.darkened(0.08), BABKA_ROOF.lightened(0.15), M_STONE, M_STONE)


## How far a plan point is from the nearest edge of `ring`.
func _babka_gap(p: Vector2, ring: PackedVector2Array) -> float:
	var best := INF
	for i in ring.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
	return best


## True when a wall at `mid` facing `out` looks into the block's own yard: walking out of it
## meets the block again within 70 m.
func _babka_into_yard(mid: Vector2, out: Vector2, block: PackedVector2Array) -> bool:
	var d := 3.0
	while d < 70.0:
		if Geometry2D.is_point_in_polygon(mid + out * d, block):
			return true
		d += 3.0
	return false


## The office block's street face on the current front: green shop fronts, nine floors of
## square windows each in its darker coffer (3D Tiles face 073: six to a 22 m face), a parapet band.
func _babka_office(width: float, g: float, top: float) -> void:
	kit_use(Use.OFFICE)
	if width < 3.0:
		return
	kit_shop_band(0.3, width - 0.3, g + 0.4, g + BABKA_GROUND - 0.9, 3.7, PAL_GLASS_NAVY)
	kit_ledge(0.0, width, g + BABKA_GROUND - 0.8, 0.6, BABKA_SHOP, 0.12)
	var cols := kit_rhythm(0.5, width - 0.5, _babka_units(width - 1.0, 3.7, [1]))
	var rows: Array = []
	for k in 9:
		rows.append(g + BABKA_GROUND + 0.75 + BABKA_FLOOR * k)
	kit_casements(cols, rows, 1.7, 0.9, PAL_DARK_STEEL, PAL_GLASS_NAVY, Bars.NONE, false, BABKA_COFFER)
	kit_shade(0.0, width, top - 0.05, 0.4, BABKA_OFFICE)


## A flats wing's street face on the current front: a glazed shop floor between piers, then nine
## floors in units of a balcony bay and two window bays (Street View: the stacks repeat every
## 10 m or so), white-framed two-leaf windows; `cream` gives the west wing its plaster, solid
## cream balcony fronts and the two white top floors, else white walls and screen railings.
func _babka_flats(width: float, g: float, top: float, cream: bool) -> void:
	kit_use(Use.FLAT)
	if width < 3.0:
		return
	var wall := BABKA_CREAM if cream else BABKA_WHITE
	kit_shop_band(0.3, width - 0.3, g + 0.4, g + BABKA_GROUND - 0.7, 3.4, PAL_GLASS_STEEL)
	kit_ledge(0.0, width, g + BABKA_GROUND - 0.5, 0.3, BABKA_WHITE.darkened(0.1), 0.1)
	kit_flat(6.8)
	var unit: Array = [1.5, 1, 1]
	var widths := _babka_units(width - 1.0, 10.2, unit)
	var cols := kit_rhythm(0.5, width - 0.5, widths)
	var frame := BABKA_WHITE if cream else PAL_ALUMINIUM
	for k in 9:
		var y := g + BABKA_GROUND + BABKA_FLOOR * k
		var high := cream and k >= 7
		for c in cols.size():
			if is_equal_approx(float(widths[c]), 1.5):
				kit_loggia(cols[c], y + 0.1, 2.7, 1.55, Rail.SOLID if cream else Rail.SCREEN,
						(BABKA_WHITE if high else BABKA_CREAM.darkened(0.08)) if cream else PAL_DARK_STEEL,
						BABKA_WHITE if high else wall)
			else:
				kit_casement(cols[c], y + 0.95, 1.55, 0.75, frame, PAL_GLASS_DARK, Bars.MULLION if cream else Bars.NONE, false)
	if cream:
		kit_ledge(0.0, width, top - 2.0 * BABKA_FLOOR - 0.6, 0.18, BABKA_WHITE, 0.19)
	kit_shade(0.0, width, top - 0.05, 0.4, BABKA_WHITE if cream else wall)


## `unit` (a `kit_rhythm` list) repeated as often as `length` holds units `unit_w` metres wide
## (a face too short for one unit gets plain bays 3.6 m wide).
func _babka_units(length: float, unit_w: float, unit: Array) -> Array:
	var out: Array = []
	if length < unit_w * 0.85:
		for k in maxi(1, floori(length / 3.6)):
			out.append(1)
		return out
	for k in maxi(1, roundi(length / unit_w)):
		out.append_array(unit)
	return out


# --- Warsaw Trade Tower (Chłodna 51; spec docs/landmarks/specs/wtt.md) ------------------------

## Reworked 2026-11-15 from photos (refs/wtt: three Commons photos and the ortho; F's T05 set).
## The mapped parts carry the massing and their own claddings (TOWERS `skins`): the dark glass
## drum in floor bands, the beige stone slab, the silver crown with its flat west screen. Here: the
## crown's horizontal slits round its curved side, and the mast standing in front of the screen
## from its mapped foot (137 m) to 208 m, grey with red and white bands at the top.
const WTT_SLIT := Color("#3a4248")
const WTT_MAST := Color("#8e959b")
const WTT_RED := Color("#c8322b")
const WTT_WHITE := Color("#e8e8e4")


## Four dark slits, 0.6 m tall and 14 cm proud of the crown's cladding, round the crown's curved
## side (the flat west screen, where the name and the mast are, stays plain).
func _wtt_crown_slits(parts: Array[Dictionary], g: float) -> void:
	var crown := PackedVector2Array()
	var best := 0.0
	for b in parts:
		if str(b.get("c", "")).to_lower() != "#839099" or float(b["mh"]) < 160.0:
			continue
		var q := _pts(b["p"])
		var size := _box_of([q]).size.length()
		if size > best:
			best = size
			crown = q
	if crown.size() < 3:
		return
	var ring := Geometry2D.offset_polygon(crown, 0.2)  # the crown block is clad 6 cm proud (crown_from)
	if ring.size() != 1:
		return
	var p: PackedVector2Array = ring[0]
	# The flat face: the crown's longest straight edge.
	var flat := Vector2.ZERO
	var longest := 0.0
	for i in p.size():
		var e := p[(i + 1) % p.size()] - p[i]
		if e.length() > longest:
			longest = e.length()
			flat = e.normalized()
	var keep := _mode
	_mode = M_STONE
	for y in [170.5, 173.5, 176.5, 179.5]:
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			if a.distance_to(b) < 0.05 or absf((b - a).normalized().dot(flat)) > 0.97:
				continue
			_wall(a, b, g + y, g + y + 0.6, _out(p, a, b), WTT_SLIT)
	_mode = keep


## The mast: a grey steel shaft from its mapped foot, the top 14 m in red and white bands, the
## red lamp on top.
func _wtt_mast(poly: PackedVector2Array, y0: float, y1: float) -> void:
	var c := _centre(poly)
	var band := y1 - 14.0
	_prism(_square(c, 0.6), y0, band, WTT_MAST, WTT_MAST, M_STONE, M_STONE)
	var y := band
	var red := true
	while y < y1 - 0.1:
		var top := minf(y + 3.5, y1)
		var col := WTT_RED if red else WTT_WHITE
		_prism(_square(c, 0.45), y, top, col, col, M_STONE, M_STONE)
		y = top
		red = not red
	_red_lamp(_square(c, 0.2), y1, y1 + 0.4)


# --- Błękitny Wieżowiec (Plac Bankowy 2; spec docs/landmarks/specs/blekitny.md) ---------------

## Rebuilt 2026-11-15 from photos (refs/blekitny: three Commons photos and the ortho; F's three
## in top-50 T21). The tower and its stepped podium stay the mapped parts, in the silver-blue
## mirror glass (M_GLASS). The glass hall on the podium's east side is mapped as seven strips:
## it is a barrel vault (the ortho's glass tube, the arched glass end in the photo down the side
## street), built whole here. On the roof: the white plant box with the helipad's H inside a dark
## steel screen, and the antennas (two red and white, one grey) at the back.
const BLEK_VAULT_GLASS := Color("#3d5f80")
const BLEK_RIB := Color("#c9d2d8")
const BLEK_BOX := Color("#e6e8e6")
const BLEK_SCREEN := Color("#2c3136")
const BLEK_RED := Color("#c8322b")
const BLEK_WHITE := Color("#ececea")
const BLEK_O := Vector2(-1505.9, -1140.0)   # NW podium corner
const BLEK_A := Vector2(0.454, 0.891)       # NNW -> SSE along Plac Bankowy (92.2 m)
const BLEK_B := Vector2(-0.891, 0.454)      # outward WSW toward Plac Bankowy & M1 metro
const BLEK_WARM := Color("#ffe2a8")
const BLEK_AMBER := Color("#f2b244")


## Ground-level remodel of Błękitny Wieżowiec (docs/landmarks/specs/blekitny.md, 2026-12-15):
## crisp white stone colonnade arcades & framed portals, monumental 2.5-storey white entrance
## portals at both ends of the arched glass vault (Plac Bankowy & ul. Tłomackie), dark horizontal
## canopy fascia, and warm-lit recessed cafés/grill/shops (unbranded/parody only).
func _blekitny_base(g: float) -> void:
	_o = BLEK_O
	_a = BLEK_A
	_b = BLEK_B
	_g = g
	var y_beam0 := g + 4.12
	var y_beam1 := g + 4.66
	var y_port0 := g + 8.65
	var y_port1 := g + 10.85
	var none := Color(0, 0, 0, 0)
	# --- 1. Monumental 2.5-storey white stone entrance portals (west Plac Bankowy & east Tłomackie) ---
	for pv_cfg: Array in [
		[-1.15, 0.45, -0.78, 1.0],     # West portal facing Plac Bankowy
		[-35.45, -33.85, -34.22, -1.0], # East portal facing ul. Tłomackie
	]:
		var pv0: float = pv_cfg[0]
		var pv1: float = pv_cfg[1]
		var gl_v: float = pv_cfg[2]
		var sgn: float = pv_cfg[3]
		var pmid := (pv0 + pv1) * 0.5
		var phd := (pv1 - pv0) * 0.5
		# Left & right white stone piers (u 70.6..71.75 & 76.55..77.7, y g-0.5..y_port0)
		_lbox(71.175, pmid, 0.575, phd, g - 0.5, y_port0, PAL_WHITE_STONE, M_STONE, none)
		_lbox(77.125, pmid, 0.575, phd, g - 0.5, y_port0, PAL_WHITE_STONE, M_STONE, none)
		# Deep monumental white header beam spanning atop the piers (y_port0..y_port1)
		_lbox(74.15, pmid, 3.55, phd, y_port0, y_port1, PAL_WHITE_STONE, M_STONE, PAL_PALE_CONCRETE)
		# Recessed warm-lit tall entrance lobby glazing + dark vestibule framing inside portal
		var p_l := _w(71.75, gl_v)
		var p_r := _w(76.55, gl_v)
		var pout := BLEK_B * sgn
		var lw := kit_front_out(p_l, p_r, pout)
		_kquad(0.05, lw - 0.05, g + 0.12, y_port0 - 0.12, 0.0, BLEK_WARM, M_PAVILION)
		# Dark horizontal transoms (0.06) & vertical door mullions (0.11) strictly separated
		for ty: float in [g + 2.85, g + 5.75]:
			_kquad(0.05, lw - 0.05, ty - 0.07, ty + 0.07, 0.06, PAL_IRON)
		for kx: float in [0.08, lw * 0.34, lw * 0.66, lw - 0.08]:
			_kquad(kx - 0.06, kx + 0.06, g + 0.12, y_port0 - 0.12, 0.11, PAL_IRON)
		# Restore podium frame after kit_front_out before next portal / colonnade
		_o = BLEK_O
		_a = BLEK_A
		_b = BLEK_B
	# --- 2. West Plac Bankowy white stone colonnade, framed portals & recessed cafés/shops ---
	# Dark horizontal steel canopy soffit fascia north and south of main portal (v -1.42..+0.16)
	_lbox(35.25, -0.63, 35.25, 0.79, y_beam0, y_beam1 - 0.06, PAL_IRON, M_STONE, PAL_IRON)
	_lbox(84.8, -0.63, 7.0, 0.79, y_beam0, y_beam1 - 0.06, PAL_IRON, M_STONE, PAL_IRON)
	# South podium wing: 4-bay white square-column colonnade (VpgRst64tw3Wf7RmuCnb7w_h026.jpg)
	for cu: float in [78.3, 81.6, 84.9, 88.2, 91.4]:
		_lbox(cu, 0.56, 0.34, 0.34, g - 0.5, y_beam0, PAL_WHITE_STONE, M_STONE, none)
	_lbox(84.85, 0.56, 6.95, 0.36, y_beam0, y_beam1, PAL_WHITE_STONE, M_STONE, PAL_PALE_CONCRETE)
	# North-central white double-bay arcade portal frames (21Q77j..._h113.jpg & VpgRst..._h026.jpg)
	for frame_cfg: Array in [
		[38.0, 55.2, [38.35, 43.95, 49.55, 54.85]],
		[57.8, 69.6, [58.15, 63.7, 69.25]],
	]:
		var fu0: float = frame_cfg[0]
		var fu1: float = frame_cfg[1]
		for cu: float in frame_cfg[2]:
			_lbox(cu, 0.56, 0.34, 0.34, g - 0.5, y_beam0, PAL_WHITE_STONE, M_STONE, none)
		_lbox((fu0 + fu1) * 0.5, 0.56, (fu1 - fu0) * 0.5, 0.36, y_beam0, y_beam1, PAL_WHITE_STONE, M_STONE, PAL_PALE_CONCRETE)
	# NW podium thick white cylindrical/octagonal columns along the recessed grill & café terrace
	for cu: float in [2.2, 10.0, 17.8, 25.6, 33.4]:
		_prism(_circle(_w(cu, 0.48), 0.38, 8), g - 0.5, y_beam0, PAL_WHITE_STONE, none, M_STONE, M_STONE)
	# Recessed west ground cafés, grill bar & shops (at face -1.36, 9 cm proud of -1.45 core)
	var ww := kit_front_out(BLEK_O, _w(92.0, 0.0), BLEK_B)
	kit_night("office_rows")
	kit_flat(0.0)  # Profile: office_rows
	kit_face(-1.36)
	kit_shop_band(1.2, 36.2, g + 0.15, g + 3.45, 3.2, BLEK_WARM, 0.90)
	kit_shop_band(38.8, 69.2, g + 0.15, g + 3.45, 3.2, BLEK_WARM, 0.85)
	kit_shop_band(78.6, 90.8, g + 0.15, g + 3.45, 3.0, BLEK_WARM, 0.85)
	# Generic unbranded/parody warm amber fascia signs on the dark steel transom (zero real brands)
	kit_face(0.18)
	kit_letters("GRILL BAR", 17.8, g + 4.18, 0.38, BLEK_AMBER, M_LAMP)
	kit_face(0.92)
	kit_letters("KAWIARNIA", 46.7, g + 4.18, 0.38, BLEK_AMBER, M_LAMP)
	kit_face(0.0)
	# --- 3. North Al. Solidarności ground grill/café front (iWll_TciCrl7pnF9Lqsu_Q_h176.jpg) ---
	_o = BLEK_O
	_a = BLEK_A
	_b = BLEK_B
	_lbox(-1.65, -18.0, 0.55, 17.0, y_beam0, y_beam1 - 0.06, PAL_IRON, M_STONE, PAL_IRON)
	for cv: float in [-2.2, -10.4, -18.6, -26.8, -34.6]:
		_prism(_circle(_w(-1.72, cv), 0.36, 8), g - 0.5, y_beam0, PAL_WHITE_STONE, none, M_STONE, M_STONE)
	var nw := kit_front_out(_w(-1.3, -34.8), _w(-1.3, -1.5), -BLEK_A)
	kit_night("office_rows")
	kit_flat(0.0)  # Profile: office_rows
	kit_face(-1.36)
	kit_shop_band(1.2, nw - 1.2, g + 0.15, g + 3.45, 3.2, BLEK_WARM, 0.88)
	kit_face(0.92)
	kit_letters("GRILL BAR", nw * 0.52, g + 4.18, 0.38, BLEK_AMBER, M_LAMP)
	kit_face(0.0)
	# --- 4. East ul. Tłomackie ground colonnade & shops (GSjQnPeOsURKUPaqosEXiA_h259.jpg) ---
	_o = BLEK_O
	_a = BLEK_A
	_b = BLEK_B
	for cu: float in [78.3, 82.6, 86.9, 91.2]:
		_lbox(cu, -35.65, 0.34, 0.34, g - 0.5, y_beam0, PAL_WHITE_STONE, M_STONE, none)
	_lbox(84.75, -35.65, 6.85, 0.36, y_beam0, y_beam1, PAL_WHITE_STONE, M_STONE, PAL_PALE_CONCRETE)
	var ew_s := kit_front_out(_w(91.5, -35.2), _w(77.8, -35.2), -BLEK_B)
	kit_night("office_rows")
	kit_flat(0.0)  # Profile: office_rows
	kit_face(-1.36)
	kit_shop_band(0.8, ew_s - 0.8, g + 0.15, g + 3.45, 3.2, BLEK_WARM, 0.82)
	_o = BLEK_O
	_a = BLEK_A
	_b = BLEK_B
	var ew_n := kit_front_out(_w(70.5, -36.2), _w(1.0, -36.2), -BLEK_B)
	kit_night("office_rows")
	kit_flat(0.0)  # Profile: office_rows
	kit_face(-1.36)
	kit_shop_band(1.2, ew_n - 1.2, g + 0.15, g + 3.45, 3.6, BLEK_WARM, 0.72)
	kit_face(0.0)


## The barrel vault over the mapped strips: its axis across the strips, glass walls from the
## ground to the springing and glass ends with the arch, a half cylinder of eight glass panels
## on top with a light rib over every joint, to the strips' height (27.4 m).
func _blekitny_vault(strips: Array[PackedVector2Array], g: float) -> void:
	if strips.is_empty():
		return
	# The strips run across the hall: their long edge gives the cross direction.
	var s0 := strips[0]
	var across := Vector2.ZERO
	var best := 0.0
	for i in s0.size():
		var e := s0[(i + 1) % s0.size()] - s0[i]
		if e.length() > best:
			best = e.length()
			across = e.normalized()
	var axis := Vector2(across.y, -across.x)
	var pts: Array[Vector2] = []
	for s in strips:
		for q in s:
			pts.append(q)
	var c := Vector2.ZERO
	for q in pts:
		c += q
	c /= float(pts.size())
	var u0 := INF
	var u1 := -INF
	var v0 := INF
	var v1 := -INF
	for q in pts:
		u0 = minf(u0, (q - c).dot(axis))
		u1 = maxf(u1, (q - c).dot(axis))
		v0 = minf(v0, (q - c).dot(across))
		v1 = maxf(v1, (q - c).dot(across))
	var length := kit_front(c + axis * u0 + across * v0, c + axis * u1 + across * v0)
	# kit_front's _b is left of the axis; keep v running towards `across`.
	var sv := 1.0 if _b.dot(across) > 0.0 else -1.0
	var width := v1 - v0
	var r := width * 0.5
	var top := g + 27.4
	var spring := top - r
	var keep := _mode
	_mode = M_GLASS
	var p := func(u: float, v: float, y: float) -> Vector3:
		var q := _w(u, v * sv)
		return Vector3(q.x, y, q.y)
	# The long walls above the podium (it closes them below 17 m).
	_wall(_w(length, 0.0), _w(0.0, 0.0), g + 17.0, spring, -_b * sv, BLEK_VAULT_GLASS)
	_wall(_w(0.0, width * sv), _w(length, width * sv), g + 17.0, spring, _b * sv, BLEK_VAULT_GLASS)
	# The half cylinder.
	var n := 8
	for k in n:
		var a0 := PI * float(k) / n
		var a1 := PI * float(k + 1) / n
		var va := r - r * cos(a0)
		var vb := r - r * cos(a1)
		var ya := spring + r * sin(a0)
		var yb := spring + r * sin(a1)
		var mid := (a0 + a1) * 0.5
		var nn := Vector3(0, sin(mid), 0) + Vector3(-_b.x, 0, -_b.y) * sv * cos(mid)
		_quad(p.call(0.0, va, ya), p.call(length, va, ya), p.call(length, vb, yb), p.call(0.0, vb, yb), nn.normalized(), BLEK_VAULT_GLASS)
	# The arched ends, from the ground: a rectangle to the springing and a fan over it.
	for e: Array in [[0.0, Vector3(-_a.x, 0, -_a.y)], [length, Vector3(_a.x, 0, _a.y)]]:
		var u: float = e[0]
		var en: Vector3 = e[1]
		_quad(p.call(u, 0.0, g - 0.4), p.call(u, width, g - 0.4), p.call(u, width, spring), p.call(u, 0.0, spring), en, BLEK_VAULT_GLASS)
		var hub: Vector3 = p.call(u, r, spring)
		for k in n:
			var a0 := PI * float(k) / n
			var a1 := PI * float(k + 1) / n
			_tri(hub, p.call(u, r - r * cos(a0), spring + r * sin(a0)), p.call(u, r - r * cos(a1), spring + r * sin(a1)), en, BLEK_VAULT_GLASS,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = M_STONE
	# Arched glass end grid mullions across the exposed 6.0 m vault mouth above the 10.8 m white portals
	var mv0 := maxf(0.3, r - 2.95)
	var mv1 := minf(width - 0.3, r + 2.95)
	for eu_cfg: Array in [[0.0, -1.0], [length, 1.0]]:
		var eu_h: float = float(eu_cfg[0]) + float(eu_cfg[1]) * 0.14
		var eu_v: float = float(eu_cfg[0]) + float(eu_cfg[1]) * 0.28
		for hy: float in [g + 13.8, g + 17.2, spring]:
			_beam(p.call(eu_h, mv0, hy), p.call(eu_h, mv1, hy), 0.09, BLEK_RIB)
		for kv: int in [1, 2, 3]:
			var mv := lerpf(mv0, mv1, float(kv) / 4.0)
			var dx := absf(mv - r)
			var arch_y := spring + sqrt(maxf(0.0, r * r - dx * dx))
			_beam(p.call(eu_v, mv, g + 10.95), p.call(eu_v, mv, arch_y - 0.15), 0.09, BLEK_RIB)
	# Light ribs over the joints, 0.12 m proud, every 3 m along the hall.
	var ribs := maxi(2, roundi(length / 3.0))
	for j in range(1, ribs):
		var u := length * float(j) / ribs
		for k in n:
			var a0 := PI * float(k) / n
			var a1 := PI * float(k + 1) / n
			var ra := r + 0.12
			var qa: Vector3 = p.call(u, r - ra * cos(a0), spring + ra * sin(a0))
			var qb: Vector3 = p.call(u, r - ra * cos(a1), spring + ra * sin(a1))
			_beam(qa, qb, 0.18, BLEK_RIB)
	_mode = keep


## The roof (the ortho): a white plant box with the helipad's H on it, a dark steel screen round
## the roof's edge, and the antennas at the box's back (photos: two red and white lattice masts,
## about 20 m, and a thinner grey one).
func _blekitny_roof(poly: PackedVector2Array, roof: float) -> void:
	if poly.size() < 3:
		return
	var keep := _mode
	_mode = M_STONE
	_prism(poly, roof, roof + 2.2, BLEK_SCREEN, Color(0, 0, 0, 0), M_SKIN + float(S_FRAME) / 16.0)
	var inner := Geometry2D.offset_polygon(poly, -0.25)
	if inner.size() == 1:
		var ring: PackedVector2Array = inner[0]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			_wall(a, b, roof, roof + 2.2, -_out(ring, a, b), BLEK_SCREEN.darkened(0.2))
	# The long axis of the roof.
	var along := Vector2.RIGHT
	var longest := 0.0
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > longest:
			longest = e.length()
			along = e.normalized()
	var side := Vector2(-along.y, along.x)
	var c := _centre(poly)
	var box := func(cc: Vector2, hu: float, hv: float) -> PackedVector2Array:
		return PackedVector2Array([cc + along * hu + side * hv, cc - along * hu + side * hv, cc - along * hu - side * hv, cc + along * hu - side * hv])
	_prism(box.call(c, 9.0, 5.5), roof, roof + 4.0, BLEK_BOX, BLEK_BOX.darkened(0.05), M_STONE, M_STONE)
	# The H, two posts and a bar 8 cm over the box's roof.
	var y := roof + 4.08
	for r: Rect2 in [Rect2(-2.0, -2.2, 0.7, 4.4), Rect2(1.3, -2.2, 0.7, 4.4), Rect2(-1.3, -0.35, 2.6, 0.7)]:
		var q0 := c + along * r.position.x + side * r.position.y
		var q1 := c + along * r.end.x + side * r.position.y
		var q2 := c + along * r.end.x + side * r.end.y
		var q3 := c + along * r.position.x + side * r.end.y
		_quad(Vector3(q0.x, y, q0.y), Vector3(q1.x, y, q1.y), Vector3(q2.x, y, q2.y), Vector3(q3.x, y, q3.y), Vector3.UP, BLEK_SCREEN)
	for m: Array in [[Vector2(7.0, 3.5), 22.0, true], [Vector2(4.5, 3.8), 17.0, true], [Vector2(-6.0, 3.6), 12.0, false]]:
		var at: Vector2 = c + along * m[0].x + side * m[0].y
		_blekitny_mast(at, roof + 4.0, roof + 4.0 + float(m[1]), m[2])
	_mode = keep


## One antenna: a slim square lattice painted red and white by turns (or a grey pole) and a red
## lamp on top.
func _blekitny_mast(at: Vector2, y0: float, y1: float, painted: bool) -> void:
	if not painted:
		_frustum(_circle(at, 0.18, 6), y0, _circle(at, 0.08, 6), y1, Color("#9aa0a4"))
		return
	var bands := 6
	for j in bands:
		var ya := lerpf(y0, y1, float(j) / bands)
		var yb := lerpf(y0, y1, float(j + 1) / bands)
		var col := BLEK_RED if j % 2 == 0 else BLEK_WHITE
		_prism(_square(at, 0.35 - 0.03 * j), ya, yb, col, col, M_STONE, M_STONE)
	_red_lamp(_square(at, 0.18), y1, y1 + 0.5)


# --- Centrum LIM's podium (F's night photos, 2026-11-06) ----------------------------------------

## Centrum LIM's podium on Aleje Jerozolimskie 65/79 (1989), opposite Warszawa Centralna, rebuilt
## from F's six night photos (docs/landmarks/specs/lim-podium.md). Until now it was the tower's
## dark glass in three boxes. Base to top: the ground floor's shop glass behind an arcade of round
## columns (the map's ground-floor part stands 5-9 m in from the upper floors); a band of
## silver-white panels (LIM_GROUND to LIM_BAND_A); a glazed gallery floor 2 m in
## (restaurants: warm, a pink-lit stretch west of the tower, green glass at the east end); a
## second panel band with a dark ribbon window; the top band with the tenants' signs (parodies,
## LIM_SIGNS); on the west roof the black louvred plant screen (the map's 15-18 m part). Two LED
## screens stand on the roof and one hangs on the tower's north face (LIM_SCREENS).
const LIM_PANEL := Color("#d9d8d1")
const LIM_SHOP := Color("#8fa2a6")
const LIM_GALLERY_GLASS := Color("#4f8f8a")
const LIM_RIBBON_GLASS := Color("#2c6a67")
const LIM_LOUVRE := Color("#1b1d20")
const LIM_ROOF := Color("#9a9c9c")
const LIM_COLUMN := Color("#e4e2dc")
const LIM_GROUND := 4.6     # the ground floor's top: the first panel band's underside
const LIM_BAND_A := 7.6     # the first panel band's top: the gallery's floor
const LIM_GALLERY := 10.6   # the gallery's top
const LIM_RIBBON := Vector2(12.2, 13.1)  # the dark window strip under the top band
const LIM_TOP := 15.0       # the roof (the map's upper part)
const LIM_LOUVRE_TOP := 18.0
## Colours of the parodied signs (lit at night; F's photos).
const LIM_GOLD := Color(1.0, 0.8, 0.42)
const LIM_WHITE := Color(1.0, 0.98, 0.94)
const LIM_RED := Color(1.0, 0.12, 0.1)
const LIM_ORANGE := Color(1.0, 0.42, 0.08)
## The tenants' signs on the north (street) face, east to west in F's photos: the hotel's name
## with its crown at both ends, the casino chain, the airline, the clinic, the bank with its bison,
## the frozen-food maker, the small casino, then the shops' names lower down. Each row: word, u
## (metres from the face's west end), band ("top" 13.1-15 m, "mid" the band under the ribbon,
## "a" the first panel band, "gf" the shop glass), letter-row height (m), colour, extra.
const LIM_SIGNS := [
	["PREZYDENT", 16.0, "top", 1.5, LIM_GOLD, "crown"],
	["WAWKA", 31.0, "top", 1.2, LIM_RED, "box"],
	["KASYNKO", 41.0, "top", 1.3, LIM_WHITE, "redbox"],
	["MROSTA", 57.0, "top", 1.5, Color(0.3, 0.42, 1.0), ""],
	["PEPEO ŻUBR", 78.0, "top", 1.4, LIM_WHITE, "bison"],
	["LINIE LODOWE", 93.0, "top", 0.9, LIM_WHITE, ""],
	["LOD", 104.0, "top", 1.9, LIM_WHITE, ""],
	["LUZMED", 97.0, "mid", 1.3, Color(0.3, 1.0, 0.35), "plus"],
	["KASYNOS", 119.0, "top", 1.5, Color(0.25, 0.45, 1.0), "chip"],
	["PREZYDENT", 138.0, "top", 1.5, LIM_GOLD, "crown"],
	["TYGRYS", 70.0, "a", 1.3, LIM_WHITE, "kopenhaga"],
	["ROSZMAN", 88.0, "gf", 0.9, LIM_RED, ""],
	["MILENIUSZ", 116.0, "gf", 0.9, Color(0.9, 0.2, 0.45), ""],
]
## The LED screens: [u (m from the face's west end), metres back from the face, width, height,
## panel colour, the advert's word, its colour, "louvre" (stands on the plant screen) / "roof" /
## "tower" (hangs on the tower's north face)]. The adverts are the game's own parodies of those
## in the photos (a fashion chain, a box of pretzel sticks, a car).
const LIM_SCREENS := [
	[48.0, 7.0, 12.0, 7.5, Color("#e8661a"), "PALUSZKI", LIM_WHITE, "louvre"],
	[90.0, 8.0, 11.0, 7.5, Color("#6a3fc4"), "HYM", LIM_WHITE, "roof"],
	[0.0, 0.0, 11.0, 8.5, Color("#c8284a"), "LEKSUS", LIM_WHITE, "tower"],
]
## The flat lit marks beside the words (x along the wall, y up, metres; drawn centred).
const LIM_CROWN := [Vector2(-0.8, 0.0), Vector2(0.8, 0.0), Vector2(0.8, 0.9), Vector2(0.45, 0.45), Vector2(0.0, 1.1),
		Vector2(-0.45, 0.45), Vector2(-0.8, 0.9)]
## The clinic's plus, one outline (two crossed bars would overlap in one plane).
const LIM_PLUS := [Vector2(-0.18, 0.0), Vector2(0.18, 0.0), Vector2(0.18, 0.42), Vector2(0.6, 0.42), Vector2(0.6, 0.78),
		Vector2(0.18, 0.78), Vector2(0.18, 1.2), Vector2(-0.18, 1.2), Vector2(-0.18, 0.78), Vector2(-0.6, 0.78), Vector2(-0.6, 0.42),
		Vector2(-0.18, 0.42)]
## The bison, facing west (left, seen from the street): head low with its beard, the hump, a horn.
const LIM_BISON := [Vector2(0.0, 0.3), Vector2(0.05, 0.2), Vector2(0.18, 0.12), Vector2(0.28, 0.25), Vector2(0.32, 0.03),
		Vector2(0.4, 0.03), Vector2(0.43, 0.3), Vector2(1.03, 0.3), Vector2(1.07, 0.03), Vector2(1.15, 0.03), Vector2(1.2, 0.45),
		Vector2(1.22, 0.62), Vector2(1.05, 0.72), Vector2(0.7, 0.8), Vector2(0.45, 0.98), Vector2(0.25, 0.88), Vector2(0.14, 0.72),
		Vector2(0.1, 0.8), Vector2(0.07, 0.66), Vector2(0.02, 0.55)]


## The podium (see LIM_PANEL): `outer` the upper floors' outline (5-15 m), `ground` the ground
## floor's, `louvre` the plant screen's (15-18 m), `tower` the hotel tower's, from the map's parts.
func _lim_podium(outer: PackedVector2Array, ground: PackedVector2Array, louvre: PackedVector2Array,
		tower: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var panels := M_STONE
	_prism(ground, g - 0.4, g + LIM_GROUND, LIM_SHOP, none, M_PAVILION)
	# The arcade's columns: 0.9 m round, about every 7.5 m, 1.1 m in from the panel bands' face,
	# from the pavement up through the gallery floor.
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var l := a.distance_to(b)
		if l < 6.0:
			continue
		var o := _out(outer, a, b)
		var n := maxi(1, roundi(l / 7.5))
		for k in n:
			var c := a.lerp(b, (k + 0.5) / n) - o * 1.1
			if Geometry2D.is_point_in_polygon(c, ground) or Geometry2D.is_point_in_polygon(c, tower):
				continue
			_prism(_circle(c, 0.45, 8), g - 0.4, g + LIM_GALLERY, LIM_COLUMN, none, M_STONE)
	_prism(outer, g + LIM_GROUND, g + LIM_BAND_A, LIM_PANEL, none, panels)
	_mode = M_STONE
	_cap(outer, g + LIM_BAND_A, LIM_PANEL.darkened(0.2))
	var gallery := _largest(Geometry2D.offset_polygon(outer, -2.0, Geometry2D.JOIN_MITER))
	_prism(gallery, g + LIM_BAND_A, g + LIM_GALLERY, LIM_GALLERY_GLASS, none, M_PAVILION)
	_prism(outer, g + LIM_GALLERY, g + LIM_RIBBON.x, LIM_PANEL, none, panels)
	_mode = M_STONE
	_cap(outer, g + LIM_RIBBON.x, LIM_PANEL.darkened(0.2))
	var ribbon := _largest(Geometry2D.offset_polygon(outer, -0.3, Geometry2D.JOIN_MITER))
	_prism(ribbon, g + LIM_RIBBON.x, g + LIM_RIBBON.y, LIM_RIBBON_GLASS, none, skin_use(S_DARK, Use.RETAIL))
	_prism(outer, g + LIM_RIBBON.y, g + LIM_TOP, LIM_PANEL, LIM_ROOF, panels, M_STONE)
	if louvre.size() >= 3:
		_prism(louvre, g + LIM_TOP, g + LIM_LOUVRE_TOP, LIM_LOUVRE, Color("#5c5f62"), skin_use(S_FINS, Use.SERVICE), M_STONE)
	# Chillers, ducts and plant boxes cover the podium's roof (orthophoto of Centralna, its corner).
	for part: PackedVector2Array in Geometry2D.clip_polygons(outer, _largest(Geometry2D.offset_polygon(louvre if louvre.size() >= 3 else tower, 1.5))):
		for bare: PackedVector2Array in Geometry2D.clip_polygons(part, _largest(Geometry2D.offset_polygon(tower, 1.5))):
			if not Geometry2D.is_polygon_clockwise(bare) == Geometry2D.is_polygon_clockwise(outer) or absf(_area(bare)) < 60.0:
				continue
			_roof_plant(bare, func(_q: Vector2) -> float: return g + LIM_TOP, 65, 1.6, 3)
	if louvre.size() >= 3:
		_roof_plant(louvre, func(_q: Vector2) -> float: return g + LIM_LOUVRE_TOP, 79, 1.6, 3)
	_collide(outer)
	# The street face: the longest edge facing north-west to north (Aleje Jerozolimskie), measured
	# from its west end.
	var fi := _edge_facing(outer, Vector2(-0.33, -0.94), 40.0)
	if fi < 0:
		return
	var fa := outer[fi]
	var fb := outer[(fi + 1) % outer.size()]
	var n := _out(outer, fa, fb)
	var d := (fb - fa).normalized()
	var west := fa
	if d.x < 0.0:
		d = -d
		west = fb
	var span := fa.distance_to(fb) + 6.0  # the short stretch round the corner runs on in line
	_lim_gallery_tints(west, d, n, g)
	for s: Array in LIM_SIGNS:
		_lim_sign(s, west, d, n, minf(float(s[1]), span - 3.0), ground, g)
	# The hotel's name on the east (Emilii Plater) face's top band too.
	var ei := _edge_facing(outer, Vector2(0.94, -0.33), 30.0)
	if ei >= 0 and ei != fi:
		var ea := outer[ei]
		var eb := outer[(ei + 1) % outer.size()]
		var en := _out(outer, ea, eb)
		# Near the corner with the street face (F's photo from the corner), the crown towards it.
		var corner := west + d * span
		var near := ea if ea.distance_to(corner) < eb.distance_to(corner) else eb
		var far := eb if near == ea else ea
		_lim_sign(["PREZYDENT", 0.0, "top", 1.5, LIM_GOLD, "crown"], near.lerp(far, 0.35), (near - far).normalized(), en, 0.0,
				ground, g)
	for sc: Array in LIM_SCREENS:
		if sc[7] == "tower":
			var ti := _edge_facing(tower, n, 15.0)
			if ti < 0:
				continue
			var ta := tower[ti]
			var tb := tower[(ti + 1) % tower.size()]
			var tn := _out(tower, ta, tb)
			var td := (tb - ta).normalized()
			if td.dot(d) < 0.0:
				td = -td
			var at := (ta + tb) * 0.5 + td * 0.18 * ta.distance_to(tb) + tn * 0.65
			_lim_screen(at, td, tn, float(sc[2]), float(sc[3]), g + LIM_TOP + 2.5, g + LIM_TOP + 2.5, sc[4], sc[5], sc[6])
		else:
			var foot := g + (LIM_LOUVRE_TOP if sc[7] == "louvre" else LIM_TOP)
			var at := west + d * float(sc[0]) - n * float(sc[1])
			_lim_screen(at, d, n, float(sc[2]), float(sc[3]), foot, foot + 0.8, sc[4], sc[5], sc[6])


## Centrum LIM's parts: builds the podium from the upper floors' part (5-15 m), the ground
## floor's and the plant screen's (15-18 m), and gives back the rest (the tower, the small boxes).
func _lim_parts(parts: Array[Dictionary], g: float) -> Array[Dictionary]:
	var outer := PackedVector2Array()
	var ground := PackedVector2Array()
	var louvre := PackedVector2Array()
	var tower := PackedVector2Array()
	var rest: Array[Dictionary] = []
	for b in parts:
		var q := _pts(b["p"])
		var h := float(b["h"])
		var mh := float(b["mh"])
		var big := _box_of([q]).size.length() > 60.0
		if big and mh > 3.0 and h < 17.0:
			outer = q
		elif big and mh < 0.5 and h < 10.0:
			ground = q
		elif big and mh > 13.0 and h < 25.0:
			louvre = q
		else:
			if h > 100.0:
				tower = q
			rest.append(b)
	if outer.size() < 3 or ground.size() < 3:
		return parts
	_lim_podium(outer, ground, louvre, tower, g)
	return rest


## The gallery's tints on the street face (F's photos): a pink-lit restaurant west of the tower
## and green-grey glass at the east end, panels 6 cm out from the gallery glass.
func _lim_gallery_tints(west: Vector2, d: Vector2, n: Vector2, g: float) -> void:
	var keep := _mode
	for t: Array in [[80.0, 103.0, Color("#8a5a72"), M_LAMP], [124.0, 146.0, Color("#5f7c74"), M_STONE]]:
		var p0 := west + d * float(t[0]) - n * 1.94
		var p1 := west + d * float(t[1]) - n * 1.94
		_mode = float(t[3])
		_quad(Vector3(p0.x, g + LIM_BAND_A + 0.3, p0.y), Vector3(p1.x, g + LIM_BAND_A + 0.3, p1.y),
				Vector3(p1.x, g + LIM_GALLERY - 0.3, p1.y), Vector3(p0.x, g + LIM_GALLERY - 0.3, p0.y), Vector3(n.x, 0.0, n.y), t[2])
	_mode = keep


## One of LIM_SIGNS at `u` m along the face from `west` (direction `d`, outward `n`), with its mark.
func _lim_sign(s: Array, west: Vector2, d: Vector2, n: Vector2, u: float, ground: PackedVector2Array, g: float) -> void:
	var word := str(s[0])
	var tall := float(s[3])
	var col: Color = s[4]
	var mark := str(s[5])
	var at := west + d * u
	var y := 0.0
	match str(s[2]):
		"top":
			y = LIM_RIBBON.y + 0.5 * (LIM_TOP - LIM_RIBBON.y) - 0.5 * tall
		"mid":
			y = LIM_GALLERY + 0.5 * (LIM_RIBBON.x - LIM_GALLERY) - 0.5 * tall
		"a":
			y = LIM_GROUND + 0.62 * (LIM_BAND_A - LIM_GROUND) - 0.5 * tall
		"gf":
			# Over the shop doors on the glass, back under the arcade: walk in to the ground floor.
			var best := INF
			for i in ground.size():
				var hit: Variant = Geometry2D.segment_intersects_segment(at, at - n * 15.0, ground[i], ground[(i + 1) % ground.size()])
				if hit != null and at.distance_to(hit) < best:
					best = at.distance_to(hit)
			if best == INF:
				return
			at -= n * (best - 0.08)
			y = LIM_GROUND - 0.35 - tall
	var k := tall / (Neon.ROW_H * Neon.PIXEL)
	var half := 0.5 * k * Neon.length_of(word)
	var p := at + n * 0.08
	if mark == "box" or mark == "redbox":
		# A lit panel behind the word: white for the small casino's red name, red for its white one.
		var box := LIM_WHITE if mark == "box" else LIM_RED.darkened(0.3)
		_lim_flat(PackedVector2Array([Vector2(-half - 0.3, -0.1), Vector2(half + 0.3, -0.1), Vector2(half + 0.3, tall + 0.1),
				Vector2(-half - 0.3, tall + 0.1)]), at, d, n, g + y, box, 0.05)
		p = at + n * 0.12
	signs.append([word, Vector3(p.x, g + y, p.y), Vector3(n.x, 0.0, n.y), k, col])
	# Marks: on the east side of the word (larger u) unless said otherwise.
	match mark:
		"crown":
			_lim_flat(_shape(LIM_CROWN, 0.9), at + d * (half + 1.0), d, n, g + y + 0.15 * tall, col)
		"bison":
			var bison := _shape(LIM_BISON, 1.25)
			for i in bison.size():
				bison[i] -= Vector2(0.75, 0.0)
			_lim_flat(bison, at + d * (half + 1.2), d, n, g + y, LIM_ORANGE)
			# The bank's red-orange rule under its name.
			_lim_flat(PackedVector2Array([Vector2(-half, 0.0), Vector2(half + 2.0, 0.0), Vector2(half + 2.0, 0.14),
					Vector2(-half, 0.14)]), at + d * 0.9, d, n, g + y - 0.3, LIM_RED)
		"plus":
			_lim_flat(_shape(LIM_PLUS, 1.0), at + d * (half + 0.9), d, n, g + y, Color(0.1, 0.8, 0.9))
		"chip":
			# The casino chain's red emblem: a disc with a light rim, to the word's east.
			_lim_flat(_circle(Vector2(0.0, 0.75), 0.75, 12), at + d * (half + 1.1), d, n, g + y, LIM_RED)
			_lim_flat(PackedVector2Array([Vector2(-half, -0.25), Vector2(half, -0.25), Vector2(half, -0.12), Vector2(-half, -0.12)]),
					at, d, n, g + y, LIM_RED)
		"kopenhaga":
			var k2 := 0.55 / (Neon.ROW_H * Neon.PIXEL)
			signs.append(["KOPENHAGA", Vector3(p.x, g + y - 0.6, p.y), Vector3(n.x, 0.0, n.y), k2, col])


## `pts` scaled by `k`, as a polygon.
func _shape(pts: Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(q * k)
	return out


## A flat lit shape on a wall: `shape` (x along `d`, y up, metres) round `at`, `off` m out along
## `n`, from height `y`. Drawn in M_LAMP: its colour by day, glowing at night.
func _lim_flat(shape: PackedVector2Array, at: Vector2, d: Vector2, n: Vector2, y: float, col: Color, off := 0.08) -> void:
	var tris := Geometry2D.triangulate_polygon(shape)
	var n3 := Vector3(n.x, 0.0, n.y)
	var keep := _mode
	_mode = M_LAMP
	var base := at + n * off
	for i in range(0, tris.size(), 3):
		var v: Array[Vector3] = []
		for j in 3:
			var q := shape[tris[i + j]]
			var p := base + d * q.x
			v.append(Vector3(p.x, y + q.y, p.y))
		_tri(v[0], v[1], v[2], n3, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	_mode = keep


## An LED screen: a dark box `w` × `h` × 0.6 m from `y0` with its lit face towards `n` and the
## advert's word on it, on two legs down to `foot` when it stands above it.
func _lim_screen(c: Vector2, d: Vector2, n: Vector2, w: float, h: float, foot: float, y0: float, panel: Color, word: String,
		ink: Color) -> void:
	var frame := Color("#1a1c1f")
	var l := c - d * w * 0.5
	var r := c + d * w * 0.5
	_prism(PackedVector2Array([l, r, r - n * 0.6, l - n * 0.6]), y0, y0 + h, frame, frame, M_STONE, M_STONE)
	if y0 > foot + 0.1:
		for s: float in [-0.3, 0.3]:
			_prism(_square(c + d * w * s - n * 0.3, 0.2), foot, y0, frame, frame, M_STONE, M_STONE)
	var f0 := c - d * (w * 0.5 - 0.25) + n * 0.06
	var f1 := c + d * (w * 0.5 - 0.25) + n * 0.06
	var keep := _mode
	_mode = M_LAMP
	_quad(Vector3(f0.x, y0 + 0.25, f0.y), Vector3(f1.x, y0 + 0.25, f1.y), Vector3(f1.x, y0 + h - 0.25, f1.y),
			Vector3(f0.x, y0 + h - 0.25, f0.y), Vector3(n.x, 0.0, n.y), panel)
	_mode = keep
	var k := minf(0.85 * (w - 0.5) / Neon.length_of(word), 0.6 * h / (Neon.ROW_H * Neon.PIXEL))
	var rh := Neon.ROW_H * Neon.PIXEL * k
	var p := c + n * 0.12
	signs.append([word, Vector3(p.x, y0 + 0.5 * h - 0.5 * rh, p.y), Vector3(n.x, 0.0, n.y), k, ink])


## The roof height of a part cut on a slope (_sloped): `hi` at the north end of its longest
## axis, `lo` at the other.
func _slope_roof(poly: PackedVector2Array, hi: float, lo: float) -> Callable:
	var c := _centre(poly)
	var axis := Vector2.ZERO
	var reach := 0.0
	for q in poly:
		if (q - c).length() > reach:
			reach = (q - c).length()
			axis = (q - c).normalized()
	if axis.y > 0.0:
		axis = -axis
	var lo_d := INF
	var hi_d := -INF
	for q in poly:
		lo_d = minf(lo_d, (q - c).dot(axis))
		hi_d = maxf(hi_d, (q - c).dot(axis))
	return func(q: Vector2) -> float: return lerpf(lo, hi, inverse_lerp(lo_d, hi_d, (q - c).dot(axis)))


## Złota 44 (outline measured from the 3D view 2026-12-25; spec docs/landmarks/specs/zlota44.md).
## Libeskind's 192 m "sail" (Żagiel) is TWO volumes with TWO contrasting skins (both in S_SAIL,
## picked by the glass colour so no new skin code or draw call is needed):
##   1. The BACK BLOCK (`_zlota_back_block`): straight west and north faces to a slanting parapet
##      (183 m south, 187 m north-west), clad in blue glass with vertical white strips. From 33 m up
##      it hangs 4 m out over its own foot on the west; its south face leans in to 90 m and out again.
##   2. The SAIL (`_zlota_sail`): a slab standing proud of the block on the east side, which faces the
##      Palace, clad in horizontal white bands. The whole east face is one curve: out at the top, in
##      by 9 m at 115 m, out again by 9 m at the foot, where it ends in the air over the podium's
##      garden. It folds round the south (from 90 m up) and the north, and is cut by one slope from
##      the 192 m tip down to 157 m at the north-east and 143 m round the corner.
##   3. Under the fold (0 to 90 m) the south side is a leaning face of vertical strips
##      (`_zlota_leg`), with a triangle of plain glass between it and the slab.
##   4. The podium's roof garden, pool, south entrance and granite plinth (`_zlota_garden`,
##      `_zlota_pool`, `_zlota_foot`) sit at the base.
## Every edge below is a list of (height, metres east, metres north) from ZLOTA_AT.
const ZLOTA_AT := Vector2(-1470.0, 313.0)
const ZLOTA_TIP := 192.4
const ZLOTA_FOLD := 90.0                  # the sail's south fold starts here, the leg ends here
const ZLOTA_SKIRT := 33.0                 # the back block's underside on the west
const ZLOTA_DECK := 180.5                 # the roof floor inside the parapet
## The crease over the south-east corner, from the slab's foot to the tip.
const ZLOTA_CREASE: Array[Vector3] = [
	Vector3(38.5, 6.7, -4.5), Vector3(50, 4.2, -6.0), Vector3(60, 2.1, -7.3), Vector3(70, 0.4, -8.6),
	Vector3(80, -0.9, -9.7), Vector3(90, -2.1, -10.9), Vector3(100, -2.7, -11.4), Vector3(110, -2.8, -12.1),
	Vector3(120, -2.8, -12.8), Vector3(130, -2.5, -13.2), Vector3(140, -1.6, -13.5), Vector3(150, -0.7, -13.9),
	Vector3(160, 0.4, -14.3), Vector3(170, 2.1, -14.7), Vector3(180, 4.2, -15.0), Vector3(192.4, 6.6, -15.1)]
const ZLOTA_NORTH_EAST: Array[Vector3] = [
	Vector3(36.4, 6.7, 26.0), Vector3(50, 3.6, 25.1), Vector3(60, 0.9, 24.5), Vector3(70, -0.7, 24.2),
	Vector3(80, -2.1, 23.9), Vector3(90, -3.3, 23.7), Vector3(100, -3.9, 23.9), Vector3(110, -4.3, 24.1),
	Vector3(120, -4.2, 24.4), Vector3(130, -3.8, 24.9), Vector3(140, -3.3, 25.3), Vector3(150, -2.3, 26.0),
	Vector3(157, -1.9, 26.5)]
## Where the bands stop on the north side and on the south side.
const ZLOTA_NORTH_END: Array[Vector3] = [
	Vector3(36.4, -5.0, 22.8), Vector3(50, -7.1, 22.9), Vector3(60, -8.8, 22.4), Vector3(70, -15.3, 20.7),
	Vector3(78, -21.4, 19.2), Vector3(110, -22.5, 18.9), Vector3(130, -21.2, 19.2), Vector3(143, -20.1, 19.6)]
const ZLOTA_SOUTH_END: Array[Vector3] = [
	Vector3(90, -16.6, -15.6), Vector3(100, -17.7, -17.0), Vector3(110, -18.6, -18.0), Vector3(120, -19.0, -18.6),
	Vector3(130, -19.0, -18.9), Vector3(140, -18.7, -19.2), Vector3(150, -17.9, -19.4), Vector3(160, -16.7, -19.5),
	Vector3(175, -15.1, -20.0)]
## The leaning strip face under the fold: its south-east and south-west edges, and the inner edge
## of the slab's thickness beside it.
const ZLOTA_LEG_EAST: Array[Vector3] = [
	Vector3(0, 7.6, -13.2), Vector3(33, 5.3, -13.5), Vector3(40, 4.0, -13.6), Vector3(50, 1.6, -13.3),
	Vector3(60, 0.0, -12.9), Vector3(70, -1.7, -12.6), Vector3(80, -3.5, -12.2), Vector3(90, -5.6, -11.9)]
const ZLOTA_LEG_WEST: Array[Vector3] = [
	Vector3(0, -12.7, -20.3), Vector3(33, -13.9, -20.2), Vector3(40, -15.0, -20.3), Vector3(50, -16.3, -19.6),
	Vector3(60, -17.9, -19.2), Vector3(70, -19.3, -18.8), Vector3(80, -20.2, -18.0), Vector3(90, -20.9, -17.3)]
const ZLOTA_SLAB_INNER: Array[Vector3] = [
	Vector3(38.5, 4.9, -6.2), Vector3(50, 2.4, -7.6), Vector3(60, 0.5, -8.9), Vector3(70, -1.3, -10.0),
	Vector3(80, -3.2, -11.1), Vector3(90, -5.6, -11.9)]
## The back block's south-west corner and its parapet (height, east, north), clockwise from there:
## south-west, north-west, north-east, then the diagonal behind the sail's tip.
const ZLOTA_SOUTH_WEST: Array[Vector3] = [
	Vector3(33, -23.4, -20.7), Vector3(50, -23.4, -19.8), Vector3(90, -24.0, -17.7), Vector3(120, -23.7, -19.3),
	Vector3(155, -23.3, -21.1), Vector3(183, -22.6, -22.4)]
const ZLOTA_PARAPET: Array[Vector3] = [
	Vector3(183, -22.6, -22.4), Vector3(186.7, -35.6, 14.5), Vector3(184.9, -4.0, 22.5),
	Vector3(183.3, 1.2, -4.6), Vector3(183, -5.1, -16.3)]
const ZLOTA_SLOT := -20.8                 # the back block's dark slot starts here, metres east
const ZLOTA_SOUTH_SLOPE := 0.35           # the south face runs 0.35 m north for each metre east
## The foot under the block (the mapped core), from its south-west corner to its north-east one.
const ZLOTA_BASE: Array[Vector2] = [Vector2(-18.5, -21.6), Vector2(-31.1, 14.5), Vector2(0.5, 21.2)]
## Heights shared by every face that meets the crease, so that no edge opens.
const ZLOTA_RINGS: Array[float] = [38.5, 50, 60, 70, 80, 90, 105, 120, 135, 150, 165, 180, 192.4]
const ZLOTA_FOLD_RING := 5                # the index of ZLOTA_FOLD in ZLOTA_RINGS
# Two S_SAIL glass colours: neutral pale silver selects horizontal bands (sail), mid sky blue-grey
# (b - r > 0.10 in linear) selects irregular vertical white strips (back block); bright in flat look too.
const ZLOTA_SAIL_GLASS := Color("#c6c8ca")
const ZLOTA_BACK_GLASS := Color("#48627e")
const ZLOTA_DARK_GLASS := Color("#4f6578")
const ZLOTA_SHADE := Color("#66747f")     # the returns and ledges beside the slot
const ZLOTA_SLOPE_GLASS := Color("#8fb2d3")
const ZLOTA_LAWN := Color("#8fae4e")
const ZLOTA_COPING := Color("#d4dce2")
const ZLOTA_LOBBY_AT := 9.8               # z26_lobby: metres along the south face from its east end
const ZLOTA_LOBBY_W := 12.0
const ZLOTA_LOBBY_H := 8.1                # the portal head sits on it (8.1-8.7), over the blade at 8.0-8.5
const ZLOTA_BLADE_LEN := 18.0
const ZLOTA_BLADE_OUT := 3.0
const ZLOTA_PLINTH_H := 4.2
## The red LED outline on the crease and the sloped top edges (crop_from_palace.jpg): M_LAMP + 0.75
## with a silver-white day colour, so the thin strips read as aluminium trim by day and glow
## crimson-red round the sail's prow and top at night.
const ZLOTA_EDGE := Color("#d4dade")
const ZLOTA_EDGE_W := 0.38
const ZLOTA_EDGE_OUT := 0.28
## The podium's roof garden: smaller trees than Varso's sky garden, a lawn bed, a few benches.
const ZLOTA_TERRACE := {"trees": 10, "h": 4.8, "r": 1.7, "pines": 6, "benches": 3, "step": 4.8}


## A point of the tower's plan (metres east and north of ZLOTA_AT) in the world.
func _zlota_plan(east: float, north: float) -> Vector2:
	return ZLOTA_AT + Vector2(east, -north)


## The edge `line` at height h (its end points beyond them), h kept as the point's height over g.
func _zlota_at(line: Array[Vector3], h: float, g: float) -> Vector3:
	var p := line[0] if h <= line[0].x else line[-1]
	for i in line.size() - 1:
		if h >= line[i].x and h <= line[i + 1].x:
			p = line[i].lerp(line[i + 1], (h - line[i].x) / (line[i + 1].x - line[i].x))
			break
	var q := _zlota_plan(p.y, p.z)
	return Vector3(q.x, g + h, q.y)


## `line` sampled where the crease has its rings `from`..`to`, stretched over the line's own height
## (the sail's edges end at different heights on the slope and at the foot).
func _zlota_edge(line: Array[Vector3], g: float, from := 0, to := 12) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for k in range(from, to + 1):
		var f := (ZLOTA_RINGS[k] - ZLOTA_RINGS[from]) / (ZLOTA_RINGS[to] - ZLOTA_RINGS[from])
		out.append(_zlota_at(line, lerpf(line[0].x, line[-1].x, f), g))
	return out


## The back block's wall point on its south face, `east` metres east, `back` metres behind it.
func _zlota_south(east: float, h: float, g: float) -> Vector3:
	var c := _zlota_at(ZLOTA_SOUTH_WEST, h, g)
	var run := east - (c.x - ZLOTA_AT.x)
	return c + Vector3(run, 0.0, -run * ZLOTA_SOUTH_SLOPE)


## The back block's north face at `east` metres east, at height y.
func _zlota_north(east: float, y: float) -> Vector3:
	var a := ZLOTA_PARAPET[1]
	var b := ZLOTA_PARAPET[2]
	var q := _zlota_plan(east, lerpf(a.z, b.z, (east - a.y) / (b.y - a.y)))
	return Vector3(q.x, y, q.y)


## A face between two edges of equal length, in `cols` columns, facing away from the tower's axis
## (`inward` turns it round). u runs from u0 at `left` to u1 at `right`, v is the height.
func _zlota_loft(left: Array[Vector3], right: Array[Vector3], cols: int, col: Color, u0: float, u1: float,
		inward := false) -> void:
	var axis := Vector3(ZLOTA_AT.x - 14.0, 0.0, ZLOTA_AT.y)
	for k in left.size() - 1:
		for i in cols:
			var t0 := float(i) / cols
			var t1 := float(i + 1) / cols
			var a := left[k].lerp(right[k], t0)
			var b := left[k].lerp(right[k], t1)
			var c := left[k + 1].lerp(right[k + 1], t1)
			var d := left[k + 1].lerp(right[k + 1], t0)
			var n := (c - a).cross(d - b).normalized()
			var away := (a + c) * 0.5 - axis
			away.y = 0.0
			if (n.dot(away) < 0.0) != inward:
				n = -n
			var ua := lerpf(u0, u1, t0)
			var ub := lerpf(u0, u1, t1)
			if d.distance_to(c) < 0.05:  # the edges meet here: one triangle, not a flat second one
				_tri(a, b, c, n, col, Vector2(ua, a.y - _g), Vector2(ub, b.y - _g), Vector2(ub, c.y - _g), ZLOTA_TIP)
				continue
			_quad(a, b, c, d, n, col, Vector2(ua, a.y - _g), Vector2(ub, b.y - _g), Vector2(ub, c.y - _g),
					Vector2(ua, d.y - _g), ZLOTA_TIP)


## The narrow return between a proud edge and the wall behind it: plain shaded metal.
func _zlota_return(edge: Array[Vector3], wall: Array[Vector3]) -> void:
	var keep := _mode
	_mode = M_STONE
	for k in edge.size() - 1:
		var n := (edge[k + 1] - edge[k]).cross(wall[k] - edge[k]).normalized()
		# Both returns look west, away from the sail.
		if n.x > 0.0:
			n = -n
		_quad(edge[k], wall[k], wall[k + 1], edge[k + 1], n, ZLOTA_SHADE)
	_mode = keep


## A lamp strip along `line`, one ribbon towards each of the two faces that meet there.
func _zlota_led(line: Array[Vector3], side_a: Array[Vector3], side_b: Array[Vector3]) -> void:
	var keep := _mode
	_mode = M_LAMP + 0.75
	var none := Vector2(-1, -1)
	for side in [side_a, side_b]:
		for k in line.size() - 1:
			var p: Array[Vector3] = []
			for i in [k, k + 1]:
				var to_a := (side_a[i] - line[i]).normalized()
				var to_b := (side_b[i] - line[i]).normalized()
				var spine := line[i] - (to_a + to_b).normalized() * ZLOTA_EDGE_OUT
				p.append(spine)
				p.append(spine + (side[i] - line[i]).normalized() * ZLOTA_EDGE_W)
			var n := (p[2] - p[0]).cross(p[1] - p[0]).normalized()
			var out := p[0] - line[k]
			if n.dot(out) < 0.0:
				n = -n
			_tri(p[0], p[1], p[3], n, ZLOTA_EDGE, none, none, none, -1.0, false)
			_tri(p[0], p[3], p[2], n, ZLOTA_EDGE, none, none, none, -1.0, false)
	_mode = keep


## The tower's outer plan at the podium's height or at the ground, from the south face's east end
## (the entrance side is its first edge): what `_zlota_garden`, `_zlota_pool`, `_zlota_foot` and the
## collider use. At the podium's roof it takes in the slab, which hangs over the lawn.
func _zlota_ring(h: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for line: Array[Vector3] in [ZLOTA_LEG_EAST, ZLOTA_LEG_WEST]:
		var p := _zlota_at(line, h, 0.0)
		ring.append(Vector2(p.x, p.z))
	ring.append(_zlota_plan(ZLOTA_LEG_WEST[0].y, ZLOTA_BASE[0].y + (ZLOTA_LEG_WEST[0].y - ZLOTA_BASE[0].x) * ZLOTA_SOUTH_SLOPE))
	for q in ZLOTA_BASE:
		ring.append(_zlota_plan(q.x, q.y))
	if h > 20.0:
		ring.append(_zlota_plan(ZLOTA_NORTH_EAST[0].y, ZLOTA_NORTH_EAST[0].z))
		ring.append(_zlota_plan(ZLOTA_CREASE[0].y, ZLOTA_CREASE[0].z))
	return ring


func _zlota_sail(g: float, skin: float) -> void:
	var keep := _mode
	_zlota_back_block(g, skin)
	_zlota_leg(g, skin)
	_mode = skin
	var crease := _zlota_edge(ZLOTA_CREASE, g)
	var north_east := _zlota_edge(ZLOTA_NORTH_EAST, g)
	var north_end := _zlota_edge(ZLOTA_NORTH_END, g)
	var fold := crease.slice(ZLOTA_FOLD_RING)
	var south_end := _zlota_edge(ZLOTA_SOUTH_END, g, ZLOTA_FOLD_RING)
	# The east face, the fold round the north, the fold round the south, the slab's thickness.
	_zlota_loft(crease, north_east, 4, ZLOTA_SAIL_GLASS, 0.0, 37.0)
	_zlota_loft(north_east, north_end, 2, ZLOTA_SAIL_GLASS, 37.0, 55.0)
	_zlota_loft(fold, south_end, 2, ZLOTA_SAIL_GLASS, 0.0, 17.0)
	var inner := _zlota_edge(ZLOTA_SLAB_INNER, g, 0, ZLOTA_FOLD_RING)
	_zlota_loft(crease.slice(0, ZLOTA_FOLD_RING + 1), inner, 1, ZLOTA_SAIL_GLASS, 0.0, 2.4)
	var north_wall: Array[Vector3] = []
	for p in north_end:
		north_wall.append(_zlota_north(p.x - ZLOTA_AT.x, p.y))
	_zlota_return(north_end, north_wall)
	var south_wall: Array[Vector3] = []
	for p in south_end:
		south_wall.append(_zlota_south(p.x - ZLOTA_AT.x, p.y - g, g))
	_zlota_return(south_end, south_wall)
	# The cut: one glazed slope from the tip down both ways, back to the block's walls. Behind the
	# tip it meets the parapet's diagonal.
	_mode = M_SKIN
	var tip := crease[-1]
	var ne := north_east[-1]
	var diagonal: Array[Vector3] = []
	for i in [3, 4]:
		var q := _zlota_plan(ZLOTA_PARAPET[i].y, ZLOTA_PARAPET[i].z)
		diagonal.append(Vector3(q.x, g + ZLOTA_PARAPET[i].x, q.y))
	var ne_in := _zlota_north(ZLOTA_PARAPET[2].y, ne.y)
	for t: Array in [[south_end[-1], tip, diagonal[1]], [south_end[-1], diagonal[1], south_wall[-1]],
			[tip, diagonal[0], diagonal[1]], [tip, ne, ne_in], [tip, ne_in, diagonal[0]],
			[ne, north_end[-1], north_wall[-1]], [ne, north_wall[-1], ne_in]]:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var n := (b - a).cross(c - a).normalized()
		_tri(a, b, c, n if n.y > 0.0 else -n, ZLOTA_SLOPE_GLASS, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# The slab's underside over the podium's garden.
	_mode = M_STONE
	var under := Color("#aeb6bd")
	_quad(inner[0], crease[0], north_east[0], north_end[0], Vector3.DOWN, under)
	# LED lines: the crease, and the cut's two edges.
	var south_side := inner.slice(0, ZLOTA_FOLD_RING)
	south_side.append_array(south_end)
	_zlota_led(crease, north_east, south_side)
	var low := Vector3(0.0, -4.0, 0.0)
	_zlota_led([tip, ne, north_end[-1]], [tip + low, ne + low, north_end[-1] + low], [diagonal[0], ne_in, north_wall[-1]])
	_zlota_led([tip, south_end[-1]], [tip + low, south_end[-1] + low], [diagonal[1], south_wall[-1]])
	var lamp := Vector2(tip.x, tip.z).lerp(Vector2(diagonal[0].x, diagonal[0].z), 0.12)
	_red_lamp(_square(lamp, 0.35), tip.y - 1.4, tip.y + 0.55)
	_mode = keep
	_collide(_zlota_ring(0.0))


## The leaning face of vertical strips under the south fold, the plain glass between it and the
## slab, and the glazed storey under the slab.
func _zlota_leg(g: float, skin: float) -> void:
	var keep := _mode
	_mode = skin
	var east: Array[Vector3] = []
	var west: Array[Vector3] = []
	var wall: Array[Vector3] = []
	for i in ZLOTA_LEG_EAST.size():
		var h := ZLOTA_LEG_EAST[i].x
		east.append(_zlota_at(ZLOTA_LEG_EAST, h, g if i > 0 else g - 0.4))
		west.append(_zlota_at(ZLOTA_LEG_WEST, h, g if i > 0 else g - 0.4))
		wall.append(_zlota_south(ZLOTA_LEG_WEST[i].y, maxf(h, ZLOTA_SKIRT), g))
		wall[i].y = west[i].y
	_zlota_loft(east, west, 1, ZLOTA_BACK_GLASS, 0.0, 18.0)
	_zlota_return(west, wall)
	# Its top, a short slope back to the block's wall under the bands.
	var end := _zlota_at(ZLOTA_SOUTH_END, ZLOTA_FOLD, g)
	var lift := Vector3(0.0, 5.0, 0.0)
	_mode = M_STONE
	var up := Vector3(0.0, 0.4, 0.9).normalized()
	_quad(west[-1], end, _zlota_south(end.x - ZLOTA_AT.x, ZLOTA_FOLD, g) + lift,
			_zlota_south(west[-1].x - ZLOTA_AT.x, ZLOTA_FOLD, g) + lift, up, ZLOTA_SHADE)
	# The leg leans away from the podium's wall: the sliver between them, in the podium's skin.
	_mode = M_SKIN + float(S_BANDS) / 16.0
	var foot := _zlota_plan(7.95, -12.9)
	_zlota_loft([east[0], east[1]], [Vector3(foot.x, east[0].y, foot.y), Vector3(foot.x, east[1].y - 1.0, foot.y)], 1,
			ZLOTA_BACK_GLASS, 0.0, 2.6)
	_mode = M_SKIN + float(S_GRID) / 16.0
	var glass := Color("#6d8496")
	var inner := _zlota_edge(ZLOTA_SLAB_INNER, g, 0, ZLOTA_FOLD_RING)
	var beside: Array[Vector3] = []
	for p in inner:
		beside.append(_zlota_at(ZLOTA_LEG_EAST, p.y - g, g))
	_zlota_loft(beside, inner, 1, glass, 0.0, 9.0)
	var far := _zlota_north(-2.7, g + ZLOTA_SKIRT - 1.2)
	var south := _zlota_at(ZLOTA_LEG_EAST, 32.0, g)
	south.y = far.y
	_zlota_loft([south, _zlota_at(ZLOTA_LEG_EAST, 38.5, g)], [far, far + Vector3(0.0, 5.0, 0.0)], 1, glass, 0.0, 36.0)
	_mode = keep


## The back block: strips on the west, south and north faces and on the east face over the cut, the
## parapet round a sunken roof full of plant, the underside over the west pavement, the foot.
func _zlota_back_block(g: float, skin: float) -> void:
	var keep := _mode
	_mode = skin
	var south_west: Array[Vector3] = []
	var north_west: Array[Vector3] = []
	var north_east: Array[Vector3] = []
	var south_in: Array[Vector3] = []
	var nw := ZLOTA_PARAPET[1]
	for p in ZLOTA_SOUTH_WEST:
		var f := (p.x - ZLOTA_SKIRT) / (183.0 - ZLOTA_SKIRT)
		south_west.append(_zlota_at(ZLOTA_SOUTH_WEST, p.x, g))
		north_west.append(_zlota_north(nw.y, g + lerpf(ZLOTA_SKIRT, nw.x, f)))
		north_east.append(_zlota_north(ZLOTA_PARAPET[2].y, g + lerpf(ZLOTA_SKIRT, ZLOTA_PARAPET[2].x, f)))
		south_in.append(_zlota_south(ZLOTA_PARAPET[4].y if p.x > 150.0 else -8.0, p.x, g))
	_zlota_loft(south_west, north_west, 1, ZLOTA_BACK_GLASS, 0.0, 39.0)
	_zlota_loft([north_west[0], north_west[-1]], [north_east[0], north_east[-1]], 1, ZLOTA_BACK_GLASS, 39.0, 71.6)
	# The south face: strips at the corner, then a tall slot of dark glass that sets the sail off.
	var slot: Array[Vector3] = []
	for p in ZLOTA_SOUTH_WEST:
		slot.append(_zlota_south(ZLOTA_SLOT, p.x, g))
	_zlota_loft(slot, south_west, 1, ZLOTA_BACK_GLASS, 105.0, 108.0)
	_mode = M_SKIN + float(S_DARK) / 16.0
	_zlota_loft(south_in, slot, 1, ZLOTA_DARK_GLASS, 91.0, 105.0)
	_mode = skin
	var top: Array[Vector3] = []
	for p in ZLOTA_PARAPET:
		var q := _zlota_plan(p.y, p.z)
		top.append(Vector3(q.x, g + p.x, q.y))
	_zlota_loft([Vector3(top[2].x, g + 154.0, top[2].z), top[2]], [top[3] - Vector3(0.0, 1.0, 0.0), top[3]], 1,
			ZLOTA_BACK_GLASS, 71.6, 99.2)
	# The parapet: a pale coping and its inner side, down to the deck.
	_mode = M_STONE
	var plan := PackedVector2Array()
	for p in top:
		plan.append(Vector2(p.x, p.z))
	var inside := _ring_out(plan, -0.6)
	for i in top.size():
		var j := (i + 1) % top.size()
		var a := Vector3(inside[i].x, top[i].y, inside[i].y)
		var b := Vector3(inside[j].x, top[j].y, inside[j].y)
		_quad(top[i], top[j], b, a, Vector3.UP, ZLOTA_COPING)
		var o := -_out(plan, plan[i], plan[j])
		_quad(Vector3(a.x, g + ZLOTA_DECK, a.z), Vector3(b.x, g + ZLOTA_DECK, b.z), b, a, Vector3(o.x, 0.0, o.y),
				Color("#aab4bd"))
	_cap(inside, g + ZLOTA_DECK, Color("#7d8790"))
	_zlota_well(inside, g)
	for i in 3:
		var lamp := inside[i]
		_red_lamp(_square(lamp, 0.35), top[i].y, top[i].y + 0.85)
	# The foot: the mapped core up to the skirt, and the block's underside round it.
	_mode = M_STONE
	var ring := _zlota_ring(0.0)
	var foot_top := g + ZLOTA_SKIRT - 1.0
	_mode = M_SKIN + float(S_BANDS) / 16.0
	for i in range(2, 5):
		_wall(ring[i], ring[i + 1], g - 0.4, foot_top, _out(ring, ring[i], ring[i + 1]), ZLOTA_BACK_GLASS)
	_mode = M_STONE
	# The lid follows the leaning leg's outline at that height, and covers the sliver beside it.
	var lid := PackedVector2Array([_zlota_plan(7.9, -12.7)])
	for line: Array[Vector3] in [ZLOTA_LEG_EAST, ZLOTA_LEG_WEST]:
		var p := _zlota_at(line, ZLOTA_SKIRT - 1.0, 0.0)
		lid.append(Vector2(p.x, p.z - 0.3))
	lid.append_array(ring.slice(2))
	_cap(lid, foot_top, Color("#6d757c"))
	_quad(south_west[0], north_west[0], north_east[0], south_in[0], Vector3.DOWN, Color("#9aa4ae"))
	_mode = keep


## The podium's roof garden (the aerial photo: lawn, trees and benches on the low block in front
## of the east face): every low part of the site (20 to 40 m, from the ground), its roof less
## what the tower covers.
func _zlota_garden(parts: Array, g: float) -> void:
	for b: Dictionary in parts:
		var h := float(b["h"])
		if h < 20.0 or h > 40.0 or float(b["mh"]) > 0.5:
			continue
		var grown := Geometry2D.offset_polygon(_zlota_ring(h), 0.6)
		var pieces: Array[PackedVector2Array] = [_pts(b["p"])]
		if not grown.is_empty():
			pieces = []
			for q in Geometry2D.clip_polygons(_pts(b["p"]), grown[0]):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _area(q) >= 60.0:
					pieces.append(q)
		for piece in pieces:
			_varso_garden(piece, g + h, ZLOTA_TERRACE)
		# The lawn runs on under the slab, with no trees there.
		var keep := _mode
		_mode = M_STONE
		for q in Geometry2D.intersect_polygons(_pts(b["p"]), _zlota_ring(h)):
			for bare in Geometry2D.clip_polygons(q, _zlota_ring(0.0)):
				if bare.size() >= 3 and not Geometry2D.is_polygon_clockwise(bare) and _area(bare) >= 8.0:
					_cap(bare, g + h + 0.12, ZLOTA_LAWN)
		_mode = keep


## The roof's plant inside the parapet (the top view): a tall block in the middle and a ring of
## ducts round it, on the deck.
func _zlota_well(box: PackedVector2Array, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var deck := g + ZLOTA_DECK
	var axis := (box[1] - box[0]).normalized()
	var side := Vector2(-axis.y, axis.x)
	var c := (box[0] + box[1] + box[2] + box[3]) * 0.25
	var hx := axis * 8.0
	var hy := side * 4.0
	_prism(PackedVector2Array([c - hx - hy, c + hx - hy, c + hx + hy, c - hx + hy]), deck, deck + 5.6,
			Color("#8a8f93"), Color("#a89c90"), M_STONE, M_STONE)
	# Two rows of pale air handling units along the west and the north-east parapet.
	for row: Array in [[box[0].lerp(box[1], 0.22), box[0].lerp(box[1], 0.8)], [box[2].lerp(box[3], 0.12), box[2].lerp(box[3], 0.6)]]:
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var into := (b - a).normalized().orthogonal()
		if into.dot(c - a) < 0.0:
			into = -into
		_prism(PackedVector2Array([a + into * 1.6, b + into * 1.6, b + into * 3.8, a + into * 3.8]), deck, deck + 2.4,
				PAL_ALUMINIUM, PAL_ALUMINIUM.lightened(0.15), M_STONE, M_STONE)
	# The long runs cover the corners; the end runs stop at their inner faces (no overlap).
	var ex := axis * 9.5
	var ey := side * 7.0
	var corner := axis * 10.0
	var inner := side * 6.5
	var lines: Array[PackedVector2Array] = [
		PackedVector2Array([c - corner - ey, c + corner - ey]), PackedVector2Array([c - corner + ey, c + corner + ey]),
		PackedVector2Array([c - ex - inner, c - ex + inner]), PackedVector2Array([c + ex - inner, c + ex + inner])]
	for room in Geometry2D.offset_polygon(box, -1.5):
		for line in lines:
			for seg in Geometry2D.intersect_polyline_with_polygon(line, room):
				for k in seg.size() - 1:
					_beam(Vector3(seg[k].x, deck + 0.53, seg[k].y),
							Vector3(seg[k + 1].x, deck + 0.53, seg[k + 1].y), 0.9, PAL_ALUMINIUM)
	_mode = keep


## Samples [point, outward normal] along the open run ring[i0..i1] from arc distance s0 to s1:
## both ends and every ring vertex between them (normals blended at the vertices).
func _zlota_run(ring: PackedVector2Array, i0: int, i1: int, s0: float, s1: float) -> Array:
	var cnt := i1 - i0
	var arcs := PackedFloat32Array([0.0])
	for k in cnt:
		arcs.append(arcs[k] + ring[i0 + k].distance_to(ring[i0 + k + 1]))
	var vn: Array[Vector2] = []
	for k in cnt + 1:
		var n := Vector2.ZERO
		if k > 0:
			n += _out(ring, ring[i0 + k - 1], ring[i0 + k])
		if k < cnt:
			n += _out(ring, ring[i0 + k], ring[i0 + k + 1])
		vn.append(n.normalized())
	var stops: Array[float] = [s0]
	for k in range(1, cnt):
		if arcs[k] > s0 + 0.3 and arcs[k] < s1 - 0.3:
			stops.append(arcs[k])
	if s1 > s0:
		stops.append(s1)
	var out: Array = []
	for s in stops:
		var k := 0
		while k < cnt - 1 and s > arcs[k + 1]:
			k += 1
		var t := clampf((s - arcs[k]) / maxf(arcs[k + 1] - arcs[k], 0.001), 0.0, 1.0)
		out.append([ring[i0 + k].lerp(ring[i0 + k + 1], t), vn[k].lerp(vn[k + 1], t).normalized()])
	return out


## z26_lobby, z26_portal, z26_blade, z26_plinth: the south entrance on Złota and the dark foot.
## All on the foot ring (`_zlota_ring(0.0)`); the south face is its first edge, from
## the east.
func _zlota_foot(parts: Array, g: float) -> void:
	var keep := _mode
	var none := Vector2(-1, -1)
	var ring := _zlota_ring(0.0)
	var i0 := 0
	var i1 := 1
	var sc := ZLOTA_LOBBY_AT
	var l0 := sc - ZLOTA_LOBBY_W * 0.5
	var l1 := sc + ZLOTA_LOBBY_W * 0.5
	# z26_lobby: a dark double-height glass quad, 0.08 m out of the skin (warm at night).
	_mode = M_PAVILION
	var run := _zlota_run(ring, i0, i1, l0, l1)
	for k in run.size() - 1:
		var a: Array = run[k]
		var b: Array = run[k + 1]
		var pa: Vector2 = (a[0] as Vector2) + (a[1] as Vector2) * 0.08
		var pb: Vector2 = (b[0] as Vector2) + (b[1] as Vector2) * 0.08
		var n: Vector2 = ((a[1] as Vector2) + (b[1] as Vector2)).normalized()
		_quad(Vector3(pa.x, g, pa.y), Vector3(pb.x, g, pb.y), Vector3(pb.x, g + ZLOTA_LOBBY_H, pb.y),
				Vector3(pa.x, g + ZLOTA_LOBBY_H, pa.y), Vector3(n.x, 0.0, n.y), Color("#2c3a44"))
	# z26_portal: two jambs and a head, 0.6 m, black, 0.25 m proud of the skin.
	for s in [l0 - 0.3, l1 + 0.3]:
		var at: Array = _zlota_run(ring, i0, i1, s, s)[0]
		var p: Vector2 = (at[0] as Vector2) - (at[1] as Vector2) * 0.05
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + ZLOTA_LOBBY_H + 0.3, p.y), 0.6, PAL_IRON)
	var head := _zlota_run(ring, i0, i1, l0 - 0.6, l1 + 0.6)
	for k in head.size() - 1:
		var a: Array = head[k]
		var b: Array = head[k + 1]
		var pa: Vector2 = (a[0] as Vector2) - (a[1] as Vector2) * 0.05
		var pb: Vector2 = (b[0] as Vector2) - (b[1] as Vector2) * 0.05
		_beam(Vector3(pa.x, g + ZLOTA_LOBBY_H + 0.3, pa.y), Vector3(pb.x, g + ZLOTA_LOBBY_H + 0.3, pb.y), 0.6, PAL_IRON)
	# z26_blade: a thin white canopy at 8 m, 18 m along the face from the SE corner, 3 m out, its
	# east end cut at 45 degrees; under its front edge a warm strip (lit at night).
	var plan := PackedVector2Array()
	for s: Array in _zlota_run(ring, i0, i1, 0.0, ZLOTA_BLADE_LEN):
		plan.append((s[0] as Vector2) + (s[1] as Vector2) * 0.1)
	var front: Array = []
	var cut := ZLOTA_BLADE_OUT - 0.1
	for s in [ZLOTA_BLADE_LEN, (cut + ZLOTA_BLADE_LEN) * 0.5, cut]:
		var at: Array = _zlota_run(ring, i0, i1, s, s)[0]
		front.append(at)
		plan.append((at[0] as Vector2) + (at[1] as Vector2) * ZLOTA_BLADE_OUT)
	var blade := Color("#e9ecee")
	_prism(plan, g + 8.0, g + 8.5, blade, blade, M_STONE, M_STONE)
	_soffit(plan, g + 8.0, blade.darkened(0.15))
	for k in front.size() - 1:
		var fa: Array = front[k]
		var fb: Array = front[k + 1]
		var a2: Vector2 = (fa[0] as Vector2) + (fa[1] as Vector2) * ZLOTA_BLADE_OUT
		var b2: Vector2 = (fb[0] as Vector2) + (fb[1] as Vector2) * ZLOTA_BLADE_OUT
		_prism(PackedVector2Array([a2, b2, b2 - (fb[1] as Vector2) * 0.15, a2 - (fa[1] as Vector2) * 0.15]),
				g + 7.85, g + 8.0, Color("#f6e7c2"), Color(0, 0, 0, 0), M_LAMP, M_LAMP)
	# z26_plinth: 4.6 m of dark granite panels (diagonal joints) on every foot-ring edge whose
	# front is not the podium's, except across the lobby.
	_mode = M_STONE
	var podium: Array[PackedVector2Array] = []
	for b: Dictionary in parts:
		var h := float(b["h"])
		if h >= 20.0 and h <= 40.0 and float(b["mh"]) <= 0.5:
			podium.append(_pts(b["p"]))
	var outer := _ring_out(ring, 0.25)
	var dark := PAL_DARK_GRANITE
	var arc := 0.0
	var y0 := g - 0.4
	var y1 := g + ZLOTA_PLINTH_H
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var length := a.distance_to(b)
		var s_mid := arc + length * 0.5
		if i >= i0 and i < i1:
			arc += length
		var o := _out(ring, a, b)
		var skip := i >= i0 and i < i1 and s_mid > l0 and s_mid < l1
		for q in podium:
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + o * 0.3, q):
				skip = true
		if skip:
			continue
		var nrm := Vector3(o.x, 0.0, o.y)
		var cnt := maxi(1, ceili(length / 4.5))
		for q in cnt:
			var p0 := outer[i].lerp(outer[j], float(q) / cnt)
			var p1 := outer[i].lerp(outer[j], float(q + 1) / cnt)
			var v00 := Vector3(p0.x, y0, p0.y)
			var v10 := Vector3(p1.x, y0, p1.y)
			var v11 := Vector3(p1.x, y1, p1.y)
			var v01 := Vector3(p0.x, y1, p0.y)
			_tri(v00, v10, v11, nrm, dark, none, none, none, -1.0)
			_tri(v00, v11, v01, nrm, dark.lightened(0.06), none, none, none, -1.0)
		_quad(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(outer[j].x, y1, outer[j].y),
				Vector3(outer[i].x, y1, outer[i].y), Vector3.UP, dark.lightened(0.12))
	_mode = keep


## z26_pool and z26_path on the 32 m podium's roof garden, after its deck (out of the roof grid):
## a small pool with a pale coping and a diagonal paved path across the lawn. The deck top is
## 0.12 m over the part's roof (`_varso_garden`).
func _zlota_pool(parts: Array, g: float) -> void:
	var at := Vector2(-1457.0, 288.2)  # spec 289.0, moved north out of the lawn bed (F: option a)
	var keep := _mode
	var keep_roof := _no_roof
	_no_roof = true
	for b: Dictionary in parts:
		var h := float(b["h"])
		if h < 20.0 or h > 40.0 or float(b["mh"]) > 0.5:
			continue
		var poly := _pts(b["p"])
		if not Geometry2D.is_point_in_polygon(at, poly):
			continue
		var pieces: Array[PackedVector2Array] = [poly]
		var grown := Geometry2D.offset_polygon(_zlota_ring(h), 0.6)
		if not grown.is_empty():
			pieces = []
			for q in Geometry2D.clip_polygons(poly, grown[0]):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _area(q) >= 60.0:
					pieces.append(q)
		var deck := g + h + 0.12
		for piece in pieces:
			for rim: PackedVector2Array in Geometry2D.offset_polygon(piece, -0.5):
				if rim.size() < 3 or Geometry2D.is_polygon_clockwise(rim) or not Geometry2D.is_point_in_polygon(at, rim):
					continue
				# The pool: 5.0 x 3.6 m, long side east-west.
				var pool := PackedVector2Array([at + Vector2(-2.5, -1.8), at + Vector2(2.5, -1.8),
						at + Vector2(2.5, 1.8), at + Vector2(-2.5, 1.8)])
				var edge := _ring_out(pool, 0.25)
				# Raised 0.43 m: the lawn bed's top is that high over the deck, and would bury the pool.
				var top := deck + 0.43 + 0.3
				var wet := deck + 0.43 + 0.05
				_mode = M_STONE
				_prism(edge, deck, top, PAL_PALE_CONCRETE, Color(0, 0, 0, 0), M_STONE)
				_strip(pool, edge, top, PAL_PALE_CONCRETE.darkened(0.1))
				for i in 4:
					var a := pool[i]
					var c := pool[(i + 1) % 4]
					var o := -_out(pool, a, c)
					_quad(Vector3(a.x, wet, a.y), Vector3(c.x, wet, c.y), Vector3(c.x, top, c.y),
							Vector3(a.x, top, a.y), Vector3(o.x, 0.0, o.y), PAL_PALE_CONCRETE.darkened(0.2))
				_mode = M_LAMP + 0.5
				_cap(pool, wet, Color("#7fc4c0"))
				# The path: 2 m wide, over the deck, under any bed it crosses.
				var from := Vector2(-1455.0, 292.0)
				var to := Vector2(-1450.0, 322.0)
				var across := (to - from).normalized().orthogonal()
				var strip := PackedVector2Array([from - across, from + across, to + across, to - across])
				_mode = M_STONE
				for q in Geometry2D.intersect_polygons(strip, rim):
					if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _area(q) > 1.0:
						_cap(q, deck + 0.04, PAL_PALE_CONCRETE)
				break
	_no_roof = keep_roof
	_mode = keep


## Warsaw Spire & Plac Europejski (rebuilt 2026-12-19 from 3D Tiles, ortho, Commons and Street
## View; spec docs/landmarks/specs/spire.md).
## The 180 m glass tower sits on its mapped egg outline rotated ~26 deg E of N, lofted through
## SPIRE_RINGS with SpireMotion.k_at (concave flare to 180 m, open steel saddle crown, two-tier
## ribbed roof drum, two aviation masts). The mirrored steel entrance canopy and curved glass
## vestibule sit at the SOUTH-SOUTH-WEST tip (-axis, facing the Towarowa/Łucka forecourt); the
## north-north-east end facing Plac Europejski has no canopy (fin runs down to 10 m). Spire B
## (east) and Spire C (NW) are the two 55 m curved glass wings (`_spire_wing`). Around the tower
## and wings, Plac Europejski and the forecourt are paved in terrain-draped pale granite slabs cut
## by sinuous low clipped-shrub beds, dark-granite wave paths, granite-kerbed water pools, pebble
## channel, curved and red benches, black bollards, the white glass pavilion, the big round grass
## mound, rows of trees, and the north-east round green garden (`_spire_plaza`, `_spire_water`).
const SpireMotion := preload("res://scripts/spire_motion.gd")
const SPIRE_TOP := SpireMotion.ROOF
const SPIRE_LOBBY := 10.0
## Ring heights: spire_motion.gd's, so its LED band and lines of light lie on the glass.
const SPIRE_RINGS := SpireMotion.RINGS
const SPIRE_CROWN := Vector2(6.0, 12.0)  # the crown's open steel ring over the roof: at the wide faces, extra up the horns
const SPIRE_LOBBY_GLASS := Color("#2c4656")
const SPIRE_STEEL := Color("#c3ccd3")      # polished steel (M_GOLD + 0.5: no warm glow)
const SPIRE_MIRROR := Color("#d3dde4")     # the canopy's top
const SPIRE_MIRROR_UNDER := Color("#8e9aa3")  # its underside, mirroring the forecourt
const SPIRE_CANOPY_GLOW := Color("#7ca2bd")   # cool night glow under the entrance canopy
const SPIRE_SPINE := Color("#9fbfd8")      # the fins' pale glass
const SPIRE_MAST_RED := Color("#c8322c")
const SPIRE_DRUM := Color("#d9dcdc")       # the roof drum's pale ribbed cladding (IMG_7351)
const SPIRE_WING_GLASS := Color("#36485c")
const SPIRE_WING_LOBBY := Color("#28404e")
const SPIRE_WING_CROWN := Color("#c4b69c")  # the top storey's pale stone panels (IMG_7331)
const SPIRE_WING_EAVE := Color("#dfe4e7")   # the thin white roof edge (IMG_7330)
const SPIRE_WING_STONE := Color("#aab4ba")
const SPIRE_WING_DECK := Color("#788087")   # darker roof membrane inside the eave (3D Tiles top)
const SPIRE_PAVING := Color("#cfcdc6")      # pale grey-beige granite slabs (Street View, ortho)
const SPIRE_PAVE_DARK := Color("#8d8b85")   # sinuous darker granite wave inlays (3D Tiles top)
const SPIRE_GRANITE := Color("#a2a09a")     # granite kerbs round pools, mounds, planters
const SPIRE_POOL := Color("#4f8498")        # turquoise-blue fountain pool water
const SPIRE_CHANNEL := Color("#6f8f95")     # clear shallow water over pebbles (IMG_7330)
const SPIRE_SOIL := Color("#545b3e")
const SPIRE_SHRUB := Color("#3d612d")       # clipped dark-green shrubs in sinuous beds (Street View)
const SPIRE_LAWN := Color("#5d8139")        # round grass mound and north-east round garden
const SPIRE_LOCUST := Color("#8daa48")      # honey locusts, light yellow-green (IMG_7330)
const SPIRE_CYPRESS := Color("#5f7f36")     # the slim conical swamp cypresses (IMG_7330, 7332)
const SPIRE_TRUNK := Color("#4a3f35")
const SPIRE_PAV_ROOF := Color("#eceee9")    # white glass pavilion roof (3D Tiles h180, h225)
const SPIRE_BENCH_RED := PAL_SIGNAL_RED     # red benches on Plac Europejski & SW edge


func _spire(outline: PackedVector2Array, g: float, glass: Color, roof: Color, skin: float, masts: Array) -> void:
	var base := SpireMotion.plan(outline)
	if base.size() < 3:
		return
	var c := SpireMotion.centre(base)
	# The long axis, pointing NNE toward Plac Europejski; -axis points SSW toward the entrance canopy.
	var axis := SpireMotion.axis_of(base)
	var keep := _mode
	var cw := Geometry2D.is_polygon_clockwise(base)
	# The lobby: dark lit glass standing back under the shaft.
	var foot := SpireMotion.ring(base, SPIRE_LOBBY)
	var lobby := PackedVector2Array()
	for q in foot:
		lobby.append(c + (q - c) * 0.9)
	_prism(lobby, g - 0.4, g + SPIRE_LOBBY, SPIRE_LOBBY_GLASS, Color(0, 0, 0, 0), M_PAVILION, M_STONE)
	## Reference the base perimeter at every ring so windows and their night ranks line up.
	var perimeter := PackedFloat32Array([0.0])
	for i in base.size():
		perimeter.append(perimeter[i] + base[i].distance_to(base[(i + 1) % base.size()]))
	_mode = kit_glass_mode(GlassProfiles.SPIRE_SHAFT)
	for s in SPIRE_RINGS.size() - 1:
		var h0: float = SPIRE_RINGS[s]
		var h1: float = SPIRE_RINGS[s + 1]
		var r0 := SpireMotion.ring(base, h0)
		var r1 := SpireMotion.ring(base, h1)
		for i in base.size():
			var j := (i + 1) % base.size()
			var a := Vector3(r0[i].x, g + h0, r0[i].y)
			var b := Vector3(r0[j].x, g + h0, r0[j].y)
			var d := Vector3(r1[i].x, g + h1, r1[i].y)
			var e := Vector3(r1[j].x, g + h1, r1[j].y)
			## The loft's taper changes the actual face normal at each band.
			var normal := (b - a).cross(d - a).normalized()
			_quad(a, b, e, d, normal if cw else -normal, glass, Vector2(perimeter[i], h0),
					Vector2(perimeter[i + 1], h0), Vector2(perimeter[i + 1], h1), Vector2(perimeter[i], h1), SPIRE_TOP)
	_mode = keep
	_spire_fins(base, c, axis, g)
	_spire_crown(base, c, axis, g, glass, skin)
	var top := SpireMotion.ring(base, SPIRE_TOP)
	# The roof inside the ring (IMG_7351): a gravel walk, then a pale ribbed drum in two tiers with
	# the plant on top, the masts rising from it.
	_cap(top, g + SPIRE_TOP, roof)
	var drum := PackedVector2Array()
	var drum2 := PackedVector2Array()
	for q in top:
		drum.append(c + (q - c) * 0.74)
		drum2.append(c + (q - c) * 0.5)
	var ribs := M_SKIN + float(S_FINS) / 16.0
	_prism(drum, g + SPIRE_TOP, g + SPIRE_TOP + 7.0, SPIRE_DRUM, Color("#b4ab98"), ribs, M_STONE)
	_prism(drum2, g + SPIRE_TOP + 7.0, g + SPIRE_TOP + 11.0, SPIRE_DRUM, roof, ribs, M_STONE)
	_prism(_square(c + axis * 3.0, 3.5), g + SPIRE_TOP + 11.0, g + SPIRE_TOP + 13.0, Color("#c9cdd0"), Color("#dfe2e4"), M_STONE, M_STONE)
	_prism(_square(c - axis * 4.0, 3.0), g + SPIRE_TOP + 11.0, g + SPIRE_TOP + 12.6, Color("#c9cdd0"), Color("#dfe2e4"), M_STONE, M_STONE)
	# The masts (the two OSM parts' spots), the beacons' posts.
	for m: Vector2 in masts:
		var post := PackedVector2Array([m + Vector2(-0.5, -0.5), m + Vector2(0.5, -0.5), m + Vector2(0.5, 0.5), m + Vector2(-0.5, 0.5)])
		# white with a red tip in aviation bands (F's night photos: the two masts' red tips), a
		# red lamp on top that glows at night
		_prism(post, g + SPIRE_TOP + 11.0, g + 212.0, Color("#d5dade"), Color("#e8ecef"), M_STONE, M_STONE)
		for k in 4:
			var tip := SPIRE_MAST_RED if k % 2 == 0 else Color("#e8ecef")
			_prism(post, g + 212.0 + k * 2.0, g + 214.0 + k * 2.0, tip, tip, M_STONE, M_STONE)
		_red_lamp(_square(m, 0.45), g + 220.0, g + 221.0)
	_collide(foot)
	_aviation(top, func(_q: Vector2) -> float: return g + SPIRE_TOP + SPIRE_CROWN.x)  # the dusk loop
	_spire_columns(foot, c, g)
	# Canopy and entrance vestibule sit on the SOUTH-SOUTH-WEST tip (-axis), facing Towarowa/Łucka.
	_spire_canopy(foot, c, -axis, g)
	_spire_plaza()
	_spire_water()


## The fins (F's night photos IMG_7977, 7979, IMG_7352 and Street View): a glass blade stands out
## of each narrow end and runs on past the roof into the crown's horns. On the SSW (-axis) end it
## starts over the canopy (FIN_FROM = 19 m); on the NNE (+axis, plaza) end there is no canopy so
## it runs down to the bottom of the shaft (10 m).
func _spire_fins(base: PackedVector2Array, c: Vector2, axis: Vector2, g: float) -> void:
	var keep := _mode
	for d: Vector2 in [axis, -axis]:
		var side := Vector2(-d.y, d.x) * 0.3
		var y_from := SPIRE_LOBBY if d == axis else SpireMotion.FIN_FROM
		var hs: Array[float] = [y_from]
		for r: float in SPIRE_RINGS:
			if r > y_from:
				hs.append(r)
		hs.append(SpireMotion.FIN_TOP)
		for s in hs.size() - 1:
			var h0 := hs[s]
			var h1 := hs[s + 1]
			var e0 := SpireMotion.fin_edge(base, d, h0)
			var e1 := SpireMotion.fin_edge(base, d, h1)
			# the blade's root a little inside the glass so no seam shows
			var b0 := e0 - d * (SpireMotion.FIN_OUT + 0.3)
			var b1 := e1 - d * (SpireMotion.FIN_OUT + 0.3)
			var uv := [Vector2(0, h0), Vector2(SpireMotion.FIN_OUT, h0), Vector2(SpireMotion.FIN_OUT, h1), Vector2(0, h1)]
			_mode = M_PAVILION + 0.5
			for sg in [-1.0, 1.0]:
				var o: Vector2 = side * sg
				_quad(Vector3(b0.x + o.x, g + h0, b0.y + o.y), Vector3(e0.x + o.x, g + h0, e0.y + o.y),
						Vector3(e1.x + o.x, g + h1, e1.y + o.y), Vector3(b1.x + o.x, g + h1, b1.y + o.y),
						Vector3(o.x, 0.0, o.y).normalized(), SPIRE_SPINE, uv[0], uv[1], uv[2], uv[3], SPIRE_TOP)
			_mode = M_STONE
			_quad(Vector3(e0.x - side.x, g + h0, e0.y - side.y), Vector3(e0.x + side.x, g + h0, e0.y + side.y),
					Vector3(e1.x + side.x, g + h1, e1.y + side.y), Vector3(e1.x - side.x, g + h1, e1.y - side.y),
					Vector3(d.x, 0.0, d.y), SPIRE_STEEL)
			if h0 >= SPIRE_TOP:
				# over the roof the blade's back is in the air
				_quad(Vector3(b0.x - side.x, g + h0, b0.y - side.y), Vector3(b0.x + side.x, g + h0, b0.y + side.y),
						Vector3(b1.x + side.x, g + h1, b1.y + side.y), Vector3(b1.x - side.x, g + h1, b1.y - side.y),
						Vector3(-d.x, 0.0, -d.y), SPIRE_STEEL.darkened(0.1))
		# the blade's top and its foot
		for at: Array in [[hs[hs.size() - 1], Vector3.UP], [hs[0], Vector3.DOWN]]:
			var h: float = at[0]
			var e := SpireMotion.fin_edge(base, d, h)
			var bb := e - d * (SpireMotion.FIN_OUT + 0.3)
			_mode = M_STONE
			_quad(Vector3(bb.x - side.x, g + h, bb.y - side.y), Vector3(e.x - side.x, g + h, e.y - side.y),
					Vector3(e.x + side.x, g + h, e.y + side.y), Vector3(bb.x + side.x, g + h, bb.y + side.y), at[1], SPIRE_STEEL)
	_mode = keep


## The crown: an open steel ring standing on the roof's rim (IMG_7351), low over the wide faces and
## rising to a horn at each narrow end (IMG_7349, 7352), seen from both sides.
func _spire_crown(base: PackedVector2Array, c: Vector2, axis: Vector2, g: float, glass: Color, skin: float) -> void:
	var top := SpireMotion.ring(base, SPIRE_TOP)
	var y0 := g + SPIRE_TOP
	var hi := func(q: Vector2) -> float:
		var w := absf((q - c).normalized().dot(axis))
		return y0 + SPIRE_CROWN.x + SPIRE_CROWN.y * pow(w, 10.0)
	var keep := _mode
	var cw := Geometry2D.is_polygon_clockwise(base)
	var run := 0.0
	for i in top.size():
		var j := (i + 1) % top.size()
		var a := top[i]
		var b := top[j]
		var e := (b - a).normalized()
		var o := Vector2(e.y, -e.x) if cw else Vector2(-e.y, e.x)
		var ya: float = hi.call(a)
		var yb: float = hi.call(b)
		var length := a.distance_to(b)
		_mode = M_SKIN + float(S_FRAME) / 16.0
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), Vector3(o.x, 0.0, o.y), SPIRE_STEEL,
				Vector2(run, SPIRE_TOP), Vector2(run + length, SPIRE_TOP), Vector2(run + length, yb - g), Vector2(run, ya - g), SPIRE_TOP + SPIRE_CROWN.y)
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), Vector3(-o.x, 0.0, -o.y), SPIRE_STEEL.darkened(0.15),
				Vector2(run, SPIRE_TOP), Vector2(run + length, SPIRE_TOP), Vector2(run + length, yb - g), Vector2(run, ya - g), SPIRE_TOP + SPIRE_CROWN.y)
		_mode = M_STONE
		# the top edge: a steel coping
		var ca := Vector3(a.x, ya, a.y)
		var cb := Vector3(b.x, yb, b.y)
		var cd := Vector3(a.x + o.x * 0.3, ya + 0.25, a.y + o.y * 0.3)
		var cn := (cb - ca).cross(cd - ca).normalized()
		if cn.dot(Vector3(o.x, 1.0, o.y)) < 0.0:
			cn = -cn
		_quad(ca, cb, Vector3(b.x + o.x * 0.3, yb + 0.25, b.y + o.y * 0.3), cd, cn, SPIRE_STEEL)
		run += length
	_mode = keep


## The ring of polished steel columns round the lobby (IMG_7337): pairs leaning together into a
## Λ, their heads meeting under the shaft's edge at 10 m, about every 6 m round.
func _spire_columns(foot: PackedVector2Array, c: Vector2, g: float) -> void:
	var cum: Array[float] = [0.0]
	for i in foot.size():
		cum.append(cum[-1] + foot[i].distance_to(foot[(i + 1) % foot.size()]))
	var total: float = cum[-1]
	var at := func(s: float) -> Vector2:
		s = fposmod(s, total)
		for i in foot.size():
			if s <= cum[i + 1]:
				var t := (s - cum[i]) / maxf(cum[i + 1] - cum[i], 0.001)
				return foot[i].lerp(foot[(i + 1) % foot.size()], t)
		return foot[0]
	var pairs := maxi(8, int(round(total / 6.0)))
	for k in pairs:
		var s := total * (k + 0.5) / pairs
		var head: Vector2 = at.call(s)
		head = head + (c - head).normalized() * 0.4
		for side in [-1.0, 1.0]:
			var f: Vector2 = at.call(s + side * 2.4)
			f = f + (f - c).normalized() * 0.6
			_beam(Vector3(f.x, g - 0.2, f.y), Vector3(head.x, g + SPIRE_LOBBY, head.y), 0.75, SPIRE_STEEL, true, M_STEEL)


## The mirrored entrance canopy at the SOUTH-SOUTH-WEST tip (1.jpg, 3.jpg, ortho.jpg, Street View
## WriVKoastzZ_h031/071, efkRyOR_h000): a sculptural swept-wing bow of polished steel growing out of
## the shaft's SSW beak at 10.5 m (~13 m wide at the glass, flaring to ~26 m at its sharp upswept
## tips at 17.8 m, reaching ~15 m out over the forecourt), carried on angled chrome steel columns
## over a curved 1-storey cool-lit glass entrance vestibule with revolving doors and silver bollards.
func _spire_canopy(foot: PackedVector2Array, c: Vector2, dir: Vector2, g: float) -> void:
	var tip := foot[0]
	for q in foot:
		if (q - c).dot(dir) > (tip - c).dot(dir):
			tip = q
	var side := Vector2(-dir.y, dir.x)
	var root := tip - dir * 1.5
	var nu := 6
	var nv := 2
	var pt := func(u: float, v: float, under: bool) -> Vector3:
		var w := lerpf(6.5, 13.0, v)
		var out := v * 15.0 * (1.0 - 0.35 * u * u)
		var p := root + side * u * w + dir * out
		var thick := lerpf(0.95, 0.42, v)
		var y := g + 10.5 + v * (2.1 + 5.2 * pow(absf(u), 2.4)) - (thick if under else 0.0)
		return Vector3(p.x, y, p.y)
	var keep := _mode
	_mode = M_STEEL
	for iu in nu:
		for iv in nv:
			var u0 := -1.0 + 2.0 * iu / nu
			var u1 := -1.0 + 2.0 * (iu + 1) / nu
			var v0 := float(iv) / nv
			var v1 := float(iv + 1) / nv
			for under in [false, true]:
				var a: Vector3 = pt.call(u0, v0, under)
				var b: Vector3 = pt.call(u1, v0, under)
				var cc: Vector3 = pt.call(u1, v1, under)
				var d: Vector3 = pt.call(u0, v1, under)
				var n := (cc - a).cross(d - b).normalized()
				if (n.y < 0.0) != under:
					n = -n
				_quad(a, b, cc, d, n, SPIRE_MIRROR_UNDER if under else SPIRE_MIRROR)
	# Cool-lit recessed underside soffit panels so the canopy belly reads lit cool at night.
	_mode = M_PAVILION + 0.5
	for iu in range(1, nu - 1):
		var u0 := -1.0 + 2.0 * iu / nu
		var u1 := -1.0 + 2.0 * (iu + 1) / nu
		var a: Vector3 = pt.call(u0, 0.15, true) - Vector3(0, 0.04, 0)
		var b: Vector3 = pt.call(u1, 0.15, true) - Vector3(0, 0.04, 0)
		var cc: Vector3 = pt.call(u1, 0.72, true) - Vector3(0, 0.04, 0)
		var d: Vector3 = pt.call(u0, 0.72, true) - Vector3(0, 0.04, 0)
		var n := (cc - a).cross(d - b).normalized()
		if n.y > 0.0:
			n = -n
		_quad(a, b, cc, d, n, SPIRE_CANOPY_GLOW)
	# Crisp white/silver tapered rim round the outer bow edge and the two flanks.
	var edge: Array[Vector2] = []
	edge.append(Vector2(-1.0, 0.0))
	for iu in nu + 1:
		edge.append(Vector2(-1.0 + 2.0 * iu / nu, 1.0))
	edge.append(Vector2(1.0, 0.0))
	_mode = M_STONE
	for k in edge.size() - 1:
		var a: Vector3 = pt.call(edge[k].x, edge[k].y, false)
		var b: Vector3 = pt.call(edge[k + 1].x, edge[k + 1].y, false)
		var a2: Vector3 = pt.call(edge[k].x, edge[k].y, true)
		var b2: Vector3 = pt.call(edge[k + 1].x, edge[k + 1].y, true)
		var mid := Vector2((a.x + b.x) * 0.5, (a.z + b.z) * 0.5) - root
		var n := (b2 - a2).cross(a - a2).normalized()
		if n.dot(Vector3(mid.x, 0.0, mid.y)) < 0.0:
			n = -n
		_quad(a2, b2, b, a, n, Color("#f0f3f4"))
	# Curved 1-storey glass entrance vestibule under the canopy (3.jpg, efkRyOR_h000): dark cool-lit
	# glass drum with revolving door portals and steel transom cap.
	var v_ring := PackedVector2Array()
	var v_c := tip - dir * 3.8
	for k in 9:
		var ang := lerpf(-1.15, 1.15, float(k) / 8.0)
		v_ring.append(v_c + dir * cos(ang) * 5.6 + side * sin(ang) * 7.8)
	v_ring.append(v_c - dir * 1.2 + side * 6.4)
	v_ring.append(v_c - dir * 1.2 - side * 6.4)
	var vg: float = map.terrain_height(tip.x, tip.y)
	_prism(v_ring, vg - 0.3, vg + 6.4, SPIRE_LOBBY_GLASS, Color("#3a454d"), M_PAVILION + 0.5, M_STONE)
	# Revolving door portals on the SSW nose (dark steel frames proud of the vestibule glass).
	for su: float in [-2.6, 0.0, 2.6]:
		var dp: Vector2 = v_c + dir * (5.55 - 0.06 * su * su) + side * su
		_prism(_oriented_box(dp, side, dir, 0.95, 0.25), vg - 0.1, vg + 3.0, PAL_IRON, PAL_DARK_STEEL, M_STONE, M_STONE)
	# Silver cylindrical bollards standing directly in front of the entrance doors (3.jpg, efkRyOR_h000).
	_no_roof = true
	for k in 5:
		var ang := lerpf(-0.9, 0.9, float(k) / 4.0)
		var bp := v_c + dir * cos(ang) * 7.8 + side * sin(ang) * 9.8
		var by: float = map.terrain_height(bp.x, bp.y)
		_prism(_square(bp, 0.14), by - 0.05, by + 0.92, SPIRE_STEEL, SPIRE_MIRROR, M_STONE, M_STONE)
	_no_roof = false
	_mode = keep
	# Four stout angled polished chrome columns (two sculptural V pairs, 3.jpg, WriVKoastzZ_h031)
	# rising from the entrance drum up into the canopy's belly.
	for su: float in [-1.0, 1.0]:
		for u: float in [0.22, 0.56]:
			var head: Vector3 = pt.call(su * u, 0.48, true)
			var f: Vector2 = Vector2(head.x, head.z) - dir * 3.6 + side * su * 0.5
			var fg: float = map.terrain_height(f.x, f.y)
			_beam(Vector3(f.x, fg - 0.2, f.y), head, 0.68, SPIRE_STEEL, true, M_STEEL)


## Spire B and C (1.jpg, IMG_7330, 7331, 7334, Street View Ox0rdEGsur_*, CAoSFk_*): the mapped
## 55 m crescents in dark blue-steel mirror glass over a recessed lit ground floor behind round
## chrome columns with a cantilevered plaza entrance canopy; pale stone top storey; thin white
## projecting roof eave; darker roof membrane and ribbed plant screen.
func _spire_wing(poly: PackedVector2Array) -> void:
	var p := PackedVector2Array()
	for q in poly:
		if p.is_empty() or (q.distance_to(p[-1]) > 1.8 and q.distance_to(p[0]) > 1.8):
			p.append(q)
	if p.size() < 3:
		return
	var g := _ground_under(p)
	_g = g
	var none := Color(0, 0, 0, 0)
	# Recessed ground floor behind round chrome perimeter columns (Street View Ox0rdEGsur_h180, CAoSFk_h270).
	var gf_inset := Geometry2D.offset_polygon(p, -0.85)
	var gf_poly: PackedVector2Array = gf_inset[0] if not gf_inset.is_empty() else p
	_prism(gf_poly, g - 0.4, g + 5.2, SPIRE_WING_LOBBY, none, M_PAVILION + 0.5, M_STONE)
	var col_ring := Geometry2D.offset_polygon(p, -0.35)
	var cr: PackedVector2Array = col_ring[0] if not col_ring.is_empty() else p
	var acc := 0.0
	for i in cr.size():
		var a := cr[i]
		var b := cr[(i + 1) % cr.size()]
		var d := a.distance_to(b)
		var step := 11.5
		while acc < d:
			var cp := a.lerp(b, acc / maxf(d, 0.001))
			_prism(_circle(cp, 0.32, 4), g - 0.2, g + 5.2, SPIRE_STEEL, none, M_STEEL, M_STONE)
			acc += step
		acc -= d
	# Main blue curtain-wall shaft, pale top storey, thin white eave, darker roof deck & plant screen.
	_prism(p, g + 5.2, g + 51.0, SPIRE_WING_GLASS, none, M_SKIN + float(S_MIRROR) / 16.0, M_SKIN)
	_prism(p, g + 51.0, g + 55.0, SPIRE_WING_CROWN, SPIRE_WING_DECK, M_SKIN + float(S_FINS) / 16.0, M_STONE)
	var eave := Geometry2D.offset_polygon(p, 1.0)
	if not eave.is_empty():
		_prism(eave[0], g + 55.0, g + 55.45, SPIRE_WING_EAVE, SPIRE_WING_DECK, M_STONE, M_STONE)
	var inner := Geometry2D.offset_polygon(p, -3.5)
	if not inner.is_empty():
		_prism(inner[0], g + 55.45, g + 58.2, SPIRE_WING_STONE, SPIRE_WING_STONE.lightened(0.06), M_SKIN + float(S_FINS) / 16.0, M_STONE)
		_roof_plant(inner[0], func(_q: Vector2) -> float: return g + 58.2, int(absf(p[0].x)) % 97, 1.0)
	# Plaza-facing cantilevered glass entrance canopy (Ox0rdEGsur_h000/090, CAoSFk_h000/270).
	_spire_wing_canopy(p, g)
	_collide(p)


## Cantilevered glass entrance canopy on the concave plaza side of Spire B (facing WNW) or Spire C
## (facing ESE), matching Street View Ox0rdEGsur_h000/090 and CAoSFk_h000/270.
func _spire_wing_canopy(p: PackedVector2Array, g: float) -> void:
	var c := _centre(p)
	# Spire B sits east of the plaza (x > -2700), so its plaza entrance faces WNW toward (-2700, 175);
	# Spire C sits NW of the plaza (x < -2700), so its plaza entrance faces ESE toward (-2700, 165).
	var plaza_pt := Vector2(-2702.0, 176.0) if c.x > -2700.0 else Vector2(-2702.0, 162.0)
	var best_i := 0
	var best_d := INF
	for i in p.size():
		var d := p[i].distance_to(plaza_pt)
		if d < best_d:
			best_d = d
			best_i = i
	var anchor := p[best_i]
	var out := (plaza_pt - anchor).normalized()
	var along := Vector2(-out.y, out.x)
	var base_box := _oriented_box(anchor + out * 1.6, along, out, 5.5, 1.8)
	var cg: float = map.terrain_height(anchor.x, anchor.y)
	_prism(base_box, cg + 5.1, cg + 5.38, SPIRE_STEEL, Color("#b8cdd8"), M_STONE, M_PAVILION + 0.5)


## Continuous outer boundary of the pale granite paving covering the SSW entrance forecourt, west
## promenade, east passage, central fountain plaza, north Plac Europejski (over the brown OSM
## construction patches) and the north-east round garden apron. Traced from 3D Tiles top view
## (spire_area_top.png) so it meets Towarowa, Łucka and Wronia kerbs without overlapping roads or
## neighbouring buildings (The Bridge, Bellona, Kamienica Gawłowiczów, Bar a Boo, east office).
const SPIRE_PAVE_RING := [
	# SSW entrance forecourt along Towarowa & Łucka kerbs
	Vector2(-2765.0, 218.0),
	Vector2(-2757.0, 238.0),
	Vector2(-2750.0, 250.0),
	# then along the north edge of the service road and its parking bays by Łucka (the bays and
	# the lay-by stay asphalt: the paving stops at the service road, 2026-12-19 top-shot check)
	Vector2(-2736.0, 247.5),
	Vector2(-2729.8, 242.0),
	Vector2(-2694.7, 232.0),
	Vector2(-2686.0, 240.5),
	Vector2(-2660.0, 233.5),
	# East flank along Spire B & east service edge
	Vector2(-2652.0, 218.0),
	Vector2(-2654.0, 185.0),
	Vector2(-2657.0, 155.0),
	# Around Bar a Boo's west/north plaza edge
	Vector2(-2657.0, 134.0),
	Vector2(-2647.0, 126.0),
	Vector2(-2647.0, 108.0),
	Vector2(-2655.0, 95.0),
	# Connector & apron for the North-East Round Garden (centre -2651, 70, r 13.5)
	Vector2(-2642.0, 82.0),
	Vector2(-2637.5, 73.0),
	Vector2(-2638.5, 62.5),
	Vector2(-2646.0, 56.5),
	Vector2(-2657.0, 57.0),
	Vector2(-2664.0, 65.0),
	Vector2(-2665.5, 74.0),
	# North edge of Plac Europejski (covering the brown construction patch, south of Kamienica)
	Vector2(-2697.0, 78.5),
	Vector2(-2726.0, 88.5),
	Vector2(-2733.0, 105.0),
	Vector2(-2734.0, 118.0),
	# Courtyard north-west of Spire C (clear of The Bridge & Bellona) & out to Towarowa west promenade
	Vector2(-2747.0, 126.0),
	Vector2(-2762.0, 148.0),
	Vector2(-2776.0, 174.0),
	Vector2(-2783.0, 182.0),
	Vector2(-2775.0, 200.0),
]

## Sinuous dark-granite wave ribbons sweeping across Plac Europejski (visible in spire_area_top.png
## and h180/h225): polylines expanded into 2.4 m wide terrain-draped strips 3 cm over the pale paving.
const SPIRE_WAVE_PATHS := [
	[Vector2(-2690.0, 132.0), Vector2(-2684.0, 124.0), Vector2(-2674.0, 123.0), Vector2(-2666.0, 118.0), Vector2(-2666.0, 109.0)],
	[Vector2(-2672.0, 138.0), Vector2(-2679.0, 132.0), Vector2(-2686.0, 136.0)],
	[Vector2(-2678.0, 92.0), Vector2(-2675.0, 100.0), Vector2(-2667.0, 106.0), Vector2(-2662.0, 99.0)],
]

## Additional low clipped-shrub beds visible in ortho.jpg and Street View where OSM has no park tag
## (hugging the west flank of the tower, Spire C's south edge, and around the north pavilion).
## Each entry: [centre, rx, rz, angle_rad].
const SPIRE_EXTRA_BEDS := [
	[Vector2(-2745.0, 189.0), 4.8, 2.5, 0.35],
	[Vector2(-2749.0, 204.0), 5.2, 2.4, -0.25],
	[Vector2(-2744.0, 175.0), 4.6, 2.2, 0.55],
	[Vector2(-2763.0, 182.0), 4.5, 2.3, -0.4],
	[Vector2(-2685.0, 224.0), 3.6, 2.1, 0.3],
	[Vector2(-2675.0, 125.0), 5.8, 2.1, -0.2],
	[Vector2(-2670.0, 97.0), 4.6, 2.2, 0.7],
	[Vector2(-2717.0, 105.0), 4.4, 2.3, 0.4],
]

## Red benches on Plac Europejski and the SW edge (Street View CAoSF0_h000, 2.jpg, 3D Tiles).
## Each entry: [pos, yaw_rad].
const SPIRE_RED_BENCHES := [
	[Vector2(-2747.0, 247.0), 0.55],   # SW forecourt edge by Towarowa (CAoSF0_h000)
	[Vector2(-2709.0, 152.0), -0.3],   # west of big pool
	[Vector2(-2681.0, 156.0), 1.3],    # east of big pool
	[Vector2(-2695.0, 128.0), 0.15],   # between pools and round lawn mound
	[Vector2(-2674.0, 114.0), -0.75],  # beside white pavilion
	[Vector2(-2662.0, 74.0), 1.45],    # NE round garden walk
	[Vector2(-2640.0, 68.0), -1.4],    # NE round garden east walk
]

## Rows of trees along Plac Europejski's north edge, around the pavilion, and along Towarowa
## (2.jpg, spire_area_h180/225, phgXMDNP5bkFbuT6xQe2nQ_h180). Each: [pos, height, radius, slim].
const SPIRE_PLAZA_TREES := [
	# North edge row (south of Kamienica Gawłowiczów)
	[Vector2(-2722.0, 93.0), 8.5, 2.7, false],
	[Vector2(-2714.0, 91.0), 9.2, 2.9, false],
	[Vector2(-2706.0, 89.0), 8.8, 2.8, false],
	[Vector2(-2698.0, 87.0), 9.0, 2.8, false],
	[Vector2(-2689.0, 86.0), 8.2, 2.6, false],
	[Vector2(-2680.0, 85.0), 8.6, 2.7, false],
	# Clusters around the north plaza & pavilion
	[Vector2(-2726.0, 104.0), 8.0, 2.5, false],
	[Vector2(-2716.0, 105.0), 7.8, 2.4, false],
	[Vector2(-2668.0, 98.0), 8.4, 2.6, false],
	[Vector2(-2664.0, 107.0), 7.6, 2.4, false],
	[Vector2(-2669.0, 124.0), 7.5, 2.4, false],
	# Young street trees along the Towarowa west promenade edge
	[Vector2(-2776.0, 194.0), 8.5, 2.6, false],
	[Vector2(-2768.0, 212.0), 8.2, 2.5, false],
	[Vector2(-2760.0, 230.0), 7.8, 2.4, false],
]


## The whole ground of Warsaw Spire & Plac Europejski: continuous terrain-draped pale granite
## paving, dark wave inlays, black street-edge bollards, bike stands, red benches, curved fountain
## bench, white glass pavilion, big round grass mound, north-east round green garden, extra shrub
## beds and plaza tree rows.
func _spire_plaza() -> void:
	var keep := _mode
	_mode = M_STONE
	_no_roof = true
	# 1. Continuous terrain-draped pale granite slab paving (+0.17 m beats construction/paths, stays
	#    cleanly under roads at 0.36 m and under check_mesh_quality's 0.20 m float threshold),
	#    with the three mapped water pools clipped out so paving never pokes through sloped water.
	var pool_holes: Array[PackedVector2Array] = []
	for a in data.get("areas", []):
		if str(a.get("k", "")) == "water":
			var wp := _pts(a["p"])
			if SPIRE_PLAZA_BOX.has_point(_centre(wp)):
				if Geometry2D.is_polygon_clockwise(wp):
					wp.reverse()
				pool_holes.append(wp)
	var ring := PackedVector2Array(SPIRE_PAVE_RING)
	_spire_drape_ring(ring, 0.17, SPIRE_PAVING, 14.0, pool_holes)
	# 2. Sinuous darker granite wave ribbons curving across Plac Europejski (+0.195 m).
	for path: Array in SPIRE_WAVE_PATHS:
		_spire_wave_strip(path, 2.2, 0.195, SPIRE_PAVE_DARK)
	# 3. Extra sinuous clipped shrub beds not tagged in OSM.
	for bed: Array in SPIRE_EXTRA_BEDS:
		_spire_shrub_ellipse(bed[0], float(bed[1]), float(bed[2]), float(bed[3]))
	# 4. Black bollards along Towarowa and Łucka street edges (WriVKoastzZ_h031/071, efkRyOR_*).
	_spire_bollard_row(Vector2(-2764.0, 220.0), Vector2(-2750.5, 251.0), 5)
	# along the paving's edge by the service road (its bays stay asphalt) and clear of the two
	# service stubs at x -2672 and -2660
	_spire_bollard_row(Vector2(-2747.5, 249.2), Vector2(-2737.0, 246.8), 3)
	_spire_bollard_row(Vector2(-2729.0, 241.0), Vector2(-2696.0, 231.6), 5)
	_spire_bollard_row(Vector2(-2685.0, 239.2), Vector2(-2677.0, 237.0), 3)
	# 5. Bike/scooter stand hoops near the SW forecourt corner (WriVKoastzZ_h031).
	for k in 4:
		var bp := Vector2(-2753.0, 241.0) + Vector2(1.1, 2.2).normalized() * (k * 1.4)
		var by: float = map.terrain_height(bp.x, bp.y)
		_prism(_oriented_box(bp, Vector2(0.89, -0.45), Vector2(0.45, 0.89), 0.42, 0.06), by + 0.12, by + 0.88, PAL_DARK_STEEL, PAL_DARK_STEEL, M_STONE, M_STONE)
	# 6. Red benches and curved granite bench beside the big fountain pool (2.jpg, CAoSF0_h000).
	for b: Array in SPIRE_RED_BENCHES:
		_spire_red_bench(b[0], float(b[1]))
	_spire_curved_bench(Vector2(-2693.7, 150.4), 13.8, 11.2, -0.55, 0.55)
	# 7. Big round grass mound southwest of the white pavilion (3D Tiles h180, h225).
	_spire_round_mound(Vector2(-2701.5, 117.5), 8.5)
	# 8. North-east round green garden (3D Tiles top, h135, h270).
	_spire_round_garden(Vector2(-2651.0, 70.0), 9.8)
	# 9. Rows of trees along the north plaza, pavilion and Towarowa.
	for tr: Array in SPIRE_PLAZA_TREES:
		var p: Vector2 = tr[0]
		_spire_tree(p, map.terrain_height(p.x, p.y) + 0.14, float(tr[1]), float(tr[2]), bool(tr[3]))
	_no_roof = false
	# 10. White glass pavilion on Plac Europejski north (with roof grid & collider).
	_spire_pavilion(Vector2(-2685.5, 106.5), 18.5, 11.5, 0.77)
	_mode = keep


## Drapes a large plaza polygon onto the terrain by clipping it to a `cell`-metre grid (minus any
## `holes` such as water pools) and sampling `map.terrain_height(x, z) + dy` at every vertex.
func _spire_drape_ring(ring: PackedVector2Array, dy: float, col: Color, cell := 14.0, holes: Array[PackedVector2Array] = []) -> void:
	if ring.size() < 3:
		return
	var poly := PackedVector2Array(ring)
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var bx0 := INF
	var bz0 := INF
	var bx1 := -INF
	var bz1 := -INF
	for q in poly:
		bx0 = minf(bx0, q.x)
		bz0 = minf(bz0, q.y)
		bx1 = maxf(bx1, q.x)
		bz1 = maxf(bz1, q.y)
	var nx := maxi(1, ceili((bx1 - bx0) / cell))
	var nz := maxi(1, ceili((bz1 - bz0) / cell))
	for ix in nx:
		var x0 := bx0 + ix * cell
		var x1 := minf(x0 + cell, bx1 + 0.01)
		for iz in nz:
			var z0 := bz0 + iz * cell
			var z1 := minf(z0 + cell, bz1 + 0.01)
			var box := PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])
			var pieces: Array[PackedVector2Array] = []
			for pc in Geometry2D.intersect_polygons(poly, box):
				if pc.size() >= 3 and not Geometry2D.is_polygon_clockwise(pc):
					pieces.append(pc)
			for h in holes:
				var next_p: Array[PackedVector2Array] = []
				var hc := _centre(h)
				for pc in pieces:
					var cuts := Geometry2D.clip_polygons(pc, h)
					var has_hole := false
					for cut in cuts:
						if cut.size() >= 3 and Geometry2D.is_polygon_clockwise(cut):
							has_hole = true
							break
					if not has_hole:
						for cut in cuts:
							if cut.size() >= 3:
								next_p.append(cut)
					else:
						# Split cell vertically through the hole's centre so both halves clip cleanly.
						var left_half := PackedVector2Array([Vector2(x0, z0), Vector2(hc.x, z0), Vector2(hc.x, z1), Vector2(x0, z1)])
						var right_half := PackedVector2Array([Vector2(hc.x, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(hc.x, z1)])
						for half in [left_half, right_half]:
							for sp in Geometry2D.intersect_polygons(pc, half):
								if sp.size() < 3 or Geometry2D.is_polygon_clockwise(sp):
									continue
								for cut in Geometry2D.clip_polygons(sp, h):
									if cut.size() >= 3 and not Geometry2D.is_polygon_clockwise(cut):
										next_p.append(cut)
				pieces = next_p
			for pc in pieces:
				var idx := Geometry2D.triangulate_polygon(pc)
				if idx.is_empty():
					idx = Geometry2D.triangulate_delaunay(pc)
				for i in range(0, idx.size(), 3):
					var a := pc[idx[i]]
					var b := pc[idx[i + 1]]
					var cc := pc[idx[i + 2]]
					if absf((b - a).cross(cc - a)) < 0.05:
						continue
					var va := Vector3(a.x, map.terrain_height(a.x, a.y) + dy, a.y)
					var vb := Vector3(b.x, map.terrain_height(b.x, b.y) + dy, b.y)
					var vc := Vector3(cc.x, map.terrain_height(cc.x, cc.y) + dy, cc.y)
					var n := (vb - va).cross(vc - va).normalized()
					if n.y < 0.0:
						n = -n
					_tri(va, vb, vc, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)


## Sinuous dark-granite wave ribbon draped along a polyline on Plac Europejski.
func _spire_wave_strip(pts: Array, width: float, dy: float, col: Color) -> void:
	if pts.size() < 2:
		return
	var hw := width * 0.5
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	for i in pts.size():
		var p: Vector2 = pts[i]
		var prev: Vector2 = pts[maxi(i - 1, 0)]
		var nxt: Vector2 = pts[mini(i + 1, pts.size() - 1)]
		var d := (nxt - prev).normalized()
		var n := Vector2(-d.y, d.x) * hw
		left.append(p + n)
		right.append(p - n)
	for i in pts.size() - 1:
		var a := left[i]
		var b := right[i]
		var cc := right[i + 1]
		var d := left[i + 1]
		var va := Vector3(a.x, map.terrain_height(a.x, a.y) + dy, a.y)
		var vb := Vector3(b.x, map.terrain_height(b.x, b.y) + dy, b.y)
		var vc := Vector3(cc.x, map.terrain_height(cc.x, cc.y) + dy, cc.y)
		var vd := Vector3(d.x, map.terrain_height(d.x, d.y) + dy, d.y)
		var n1 := (vb - va).cross(vc - va).normalized()
		if n1.y < 0.0:
			n1 = -n1
		_tri(va, vb, vc, n1, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
		_tri(va, vc, vd, n1, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)


## A row of low black street-edge bollards, each sampled on its own terrain height.
func _spire_bollard_row(a: Vector2, b: Vector2, count: int) -> void:
	for k in count:
		var t := float(k) / maxf(count - 1, 1)
		var p := a.lerp(b, t)
		var y: float = map.terrain_height(p.x, p.y)
		_prism(_square(p, 0.11), y + 0.05, y + 0.88, PAL_IRON, PAL_DARK_STEEL, M_STONE, M_STONE)


## Red street bench on Plac Europejski (PAL_SIGNAL_RED seat on dark steel legs).
func _spire_red_bench(p: Vector2, yaw: float) -> void:
	var u := Vector2(cos(yaw), sin(yaw))
	var v := Vector2(-u.y, u.x)
	var y: float = map.terrain_height(p.x, p.y)
	_prism(_oriented_box(p, u, v, 1.35, 0.36), y + 0.42, y + 0.56, SPIRE_BENCH_RED, SPIRE_BENCH_RED.lightened(0.08), M_STONE, M_STONE)
	for s in [-0.95, 0.95]:
		_prism(_oriented_box(p + u * s, u, v, 0.08, 0.28), y + 0.08, y + 0.42, PAL_IRON, Color(0, 0, 0, 0), M_STONE, M_STONE)


## Long curved granite bench beside the big fountain pool (2.jpg right foreground).
func _spire_curved_bench(centre: Vector2, rx: float, rz: float, a0: float, a1: float) -> void:
	var segs := 6
	for k in segs:
		var ang0 := lerpf(a0, a1, float(k) / segs)
		var ang1 := lerpf(a0, a1, float(k + 1) / segs)
		var p0 := centre + Vector2(cos(ang0) * rx, sin(ang0) * rz)
		var p1 := centre + Vector2(cos(ang1) * rx, sin(ang1) * rz)
		var mid := (p0 + p1) * 0.5
		var y: float = map.terrain_height(mid.x, mid.y)
		var d := (p1 - p0).normalized()
		var n := Vector2(-d.y, d.x)
		_prism(_oriented_box(mid, d, n, p0.distance_to(p1) * 0.48, 0.36), y + 0.05, y + 0.52,
				SPIRE_GRANITE.darkened(0.06), SPIRE_GRANITE.lightened(0.14), M_STONE, M_STONE)


## A low sinuous clipped-shrub bed from an OSM polygon (simplified to ~6-8 corners so each bed
## stays lean): subtle soil/granite foot anchored into the paving + lush dark-green shrub mound.
func _spire_shrub_bed(poly: PackedVector2Array, y: float) -> void:
	var simp := PackedVector2Array()
	for q in poly:
		if simp.is_empty() or (q.distance_to(simp[-1]) > 3.2 and q.distance_to(simp[0]) > 3.2):
			simp.append(q)
	if simp.size() < 4:
		return
	if Geometry2D.is_polygon_clockwise(simp):
		simp.reverse()
	var c := _centre(simp)
	var top := PackedVector2Array()
	for q in simp:
		top.append(c + (q - c) * 0.72)
	var shade := SPIRE_SHRUB.darkened(0.07 * fposmod(c.x * 0.3 + c.y * 0.7, 2.0))
	_mode = M_STONE
	_frustum(simp, y + 0.12, top, y + 0.92, shade.darkened(0.14), shade.lightened(0.08))


## Oval clipped-shrub bed for unmapped planting islands visible in ortho.jpg and Street View.
func _spire_shrub_ellipse(c: Vector2, rx: float, rz: float, ang: float) -> void:
	var u := Vector2(cos(ang), sin(ang))
	var v := Vector2(-u.y, u.x)
	var ring := PackedVector2Array()
	for k in 6:
		var a := TAU * float(k) / 6.0
		ring.append(c + u * cos(a) * rx + v * sin(a) * rz)
	_spire_shrub_bed(ring, map.terrain_height(c.x, c.y))


## Big round granite-kerbed grass mound on Plac Europejski north (3D Tiles top, h180, h225).
func _spire_round_mound(c: Vector2, r: float) -> void:
	var y: float = map.terrain_height(c.x, c.y)
	var outer := _circle(c, r, 12)
	var inner := _circle(c, r - 0.45, 12)
	var mid := _circle(c, r * 0.52, 12)
	var crest := _circle(c, r * 0.18, 12)
	_prism(outer, y - 0.15, y + 0.48, SPIRE_GRANITE, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_cap_holes(outer, [inner], y + 0.48, SPIRE_GRANITE.lightened(0.12))
	_frustum(inner, y + 0.44, mid, y + 1.15, SPIRE_LAWN.darkened(0.06), Color(0, 0, 0, 0))
	_frustum(mid, y + 1.15, crest, y + 1.42, SPIRE_LAWN, SPIRE_LAWN.lightened(0.08))
	_collide(outer)


## North-east round green garden at the north end of Plac Europejski (3D Tiles top, h135, h270):
## circular granite kerb enclosing a green lawn and a ring of park trees + central shrubs.
func _spire_round_garden(c: Vector2, r: float) -> void:
	var y: float = map.terrain_height(c.x, c.y)
	var outer := _circle(c, r, 12)
	var inner := _circle(c, r - 0.45, 12)
	var dome := _circle(c, r * 0.5, 12)
	_prism(outer, y - 0.15, y + 0.45, SPIRE_GRANITE, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_cap_holes(outer, [inner], y + 0.45, SPIRE_GRANITE.lightened(0.12))
	_frustum(inner, y + 0.42, dome, y + 0.68, SPIRE_LAWN, SPIRE_LAWN.lightened(0.05))
	_collide(outer)
	for k in 6:
		var ang := TAU * float(k) / 6.0 + 0.35
		var tp := c + Vector2(cos(ang), sin(ang)) * (r * 0.62)
		_spire_tree(tp, map.terrain_height(tp.x, tp.y) + 0.45, 8.2 + float(k % 3) * 0.9, 2.7, false)
	_spire_shrub_ellipse(c, 3.0, 2.5, 0.4)


## White glass pavilion on Plac Europejski north (3D Tiles top, h135, h180, h225, h270): pale
## granite plinth, glazed walls lit at night, crisp white perimeter posts and a shallow-pitched
## white roof canopy overhanging the glazing.
func _spire_pavilion(c: Vector2, length: float, width: float, yaw: float) -> void:
	var u := Vector2(cos(yaw), sin(yaw))
	var v := Vector2(-u.y, u.x)
	var y: float = map.terrain_height(c.x, c.y)
	var hl := length * 0.5
	var hw := width * 0.5
	var plinth := _oriented_box(c, u, v, hl + 0.35, hw + 0.35)
	var glass := _oriented_box(c, u, v, hl, hw)
	var eave := _oriented_box(c, u, v, hl + 0.75, hw + 0.75)
	_prism(plinth, y - 0.25, y + 0.25, SPIRE_GRANITE, SPIRE_GRANITE.lightened(0.08), M_STONE, M_STONE)
	_prism(glass, y + 0.25, y + 4.1, SPIRE_LOBBY_GLASS, Color(0, 0, 0, 0), M_PAVILION + 0.5, M_STONE)
	# Crisp white steel posts along the long glazed fronts (proud of the glass by 8 cm).
	for sv: float in [-1.0, 1.0]:
		for k in 5:
			var tu := lerpf(-hl, hl, float(k) / 4.0)
			var pp: Vector2 = c + u * tu + v * sv * (hw + 0.08)
			_prism(_oriented_box(pp, u, v, 0.14, 0.10), y + 0.25, y + 4.1, SPIRE_PAV_ROOF, Color(0, 0, 0, 0), M_STONE, M_STONE)
	# Overhanging white fascia and shallow-pitched white gable roof (4.1 -> 5.45 m).
	_prism(eave, y + 4.05, y + 4.38, SPIRE_PAV_ROOF.darkened(0.04), Color(0, 0, 0, 0), M_STONE, M_STONE)
	var ridge_a := c - u * (hl + 0.75)
	var ridge_b := c + u * (hl + 0.75)
	var e0 := c - u * (hl + 0.75) - v * (hw + 0.75)
	var e1 := c + u * (hl + 0.75) - v * (hw + 0.75)
	var e2 := c + u * (hl + 0.75) + v * (hw + 0.75)
	var e3 := c - u * (hl + 0.75) + v * (hw + 0.75)
	var ye := y + 4.38
	var yr := y + 5.45
	_mode = M_STONE
	var ra := Vector3(ridge_a.x, yr, ridge_a.y)
	var rb := Vector3(ridge_b.x, yr, ridge_b.y)
	var s0 := Vector3(e0.x, ye, e0.y)
	var s1 := Vector3(e1.x, ye, e1.y)
	var s2 := Vector3(e2.x, ye, e2.y)
	var s3 := Vector3(e3.x, ye, e3.y)
	var n_south := (s1 - s0).cross(ra - s0).normalized()
	if n_south.y < 0.0:
		n_south = -n_south
	_quad(s0, s1, rb, ra, n_south, SPIRE_PAV_ROOF)
	var n_north := (s3 - s2).cross(rb - s2).normalized()
	if n_north.y < 0.0:
		n_north = -n_north
	_quad(s2, s3, ra, rb, n_north, SPIRE_PAV_ROOF.darkened(0.03))
	# Gable end triangles
	_tri(s0, ra, s3, Vector3(-u.x, 0.0, -u.y), SPIRE_PAV_ROOF.darkened(0.06), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(s1, s2, rb, Vector3(u.x, 0.0, u.y), SPIRE_PAV_ROOF.darkened(0.06), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_collide(plinth)


## The plaza's water, shrub beds and trees (F's photos IMG_7330, 7332, 7334, 2.jpg, Street View):
## granite kerbs + water fill for the mapped pools and central fountain basin, three round planted
## islands in the big pool, the pebble channel down Spire B's west face, clipped low shrub beds on
## the mapped tower-flank planters (with honey locusts on the north plaza beds only, matching Street
## View where the tower flanks carry low shrubs, not tall trees) and slim swamp cypresses by the
## big pool. The animated jets are spire_motion.gd's.
const SPIRE_ISLANDS := [Vector2(-2702.5, 151.5), Vector2(-2687.0, 147.5), Vector2(-2696.5, 155.8)]
const SPIRE_CYPRESSES := [Vector2(-2678.5, 140.5), Vector2(-2677.0, 147.0), Vector2(-2678.5, 153.5),
		Vector2(-2711.5, 131.0), Vector2(-2710.0, 125.0)]
const SPIRE_PLAZA_BOX := Rect2(-2768.0, 110.0, 112.0, 128.0)


func _spire_water() -> void:
	_no_roof = true
	for a in data.get("areas", []) + data.get("surfaces", []):
		var k := str(a.get("k", ""))
		if k != "water" and k != "fountain" and k != "park":
			continue
		var poly := _pts(a["p"])
		var c := _centre(poly)
		if not SPIRE_PLAZA_BOX.has_point(c):
			continue
		var y: float = map.terrain_height(c.x, c.y)
		if k == "park":
			if _area(poly) < 75.0:
				_spire_shrub_bed(poly, y)
				# North fountain plaza planters (z < 168) also carry honey locust trees (2.jpg,
				# b2YgpvCahELf0S_h000); beds hugging the tower's east/west/south flanks stay low shrubs.
				if c.y < 168.0:
					_spire_tree(c, y + 0.65, 6.8 + fposmod(c.x * 1.7, 2.0), 2.5, false)
			continue
		# Water surface draped per vertex (paving is clipped out under the pools so water never
		# competes with paving on slopes; raised central fountain basin sits +0.20 m inside its 0.58 m kerb).
		var water_poly := PackedVector2Array(poly)
		if Geometry2D.is_polygon_clockwise(water_poly):
			water_poly.reverse()
		_mode = M_STONE
		var wy := 0.21 if k == "fountain" else 0.16
		_spire_drape_ring(water_poly, wy, SPIRE_POOL if k == "water" else SPIRE_POOL.lightened(0.08), 8.0)
		_spire_kerb(poly, 0.58 if k == "fountain" else 0.44)
		if k == "water":
			tree_free.append([poly, 0.0, _box_of([poly])])
	for p: Vector2 in SPIRE_ISLANDS:
		var y: float = map.terrain_height(p.x, p.y)
		var ring := _circle(p, 1.8, 10)
		_prism(ring, y - 0.15, y + 0.48, SPIRE_GRANITE, SPIRE_SOIL, M_STONE, M_STONE)
		_spire_tree(p, y + 0.48, 7.5, 2.6, false)
	for p: Vector2 in SPIRE_CYPRESSES:
		_spire_tree(p, map.terrain_height(p.x, p.y) + 0.14, 11.0, 1.9, true)
	# The pebble channel: draped water over pebbles (+0.19 m) and terrain-following granite kerb.
	var line := SpireMotion.channel_line()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in line.size():
		var d := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var n := Vector2(-d.y, d.x) * SpireMotion.CHANNEL_W * 0.5
		left.append(line[i] + n)
		right.append(line[i] - n)
	right.reverse()
	var chan := left + right
	_mode = M_STONE
	_spire_drape_ring(chan, 0.195, SPIRE_CHANNEL, 8.0)
	_spire_kerb(chan, 0.40)
	_no_roof = false


## A terrain-following granite kerb `h` high and 0.45 m wide round a pool or channel so every
## edge stays crisp above the draped paving even across a 0.2-0.4 m plaza slope.
func _spire_kerb(poly: PackedVector2Array, h: float) -> void:
	var inn := PackedVector2Array(poly)
	if Geometry2D.is_polygon_clockwise(inn):
		inn.reverse()
	var n := inn.size()
	if n < 3:
		return
	var out := PackedVector2Array()
	for i in n:
		var prev := inn[(i - 1 + n) % n]
		var cur := inn[i]
		var nxt := inn[(i + 1) % n]
		var e0 := (cur - prev).normalized()
		var e1 := (nxt - cur).normalized()
		var n0 := Vector2(-e0.y, e0.x)
		var n1 := Vector2(-e1.y, e1.x)
		var bis := (n0 + n1)
		var bl := bis.length()
		var dir := (bis / bl) if bl > 0.05 else n0
		var miter := minf(0.45 / maxf(dir.dot(n0), 0.45), 0.85)
		out.append(cur + dir * miter)
	_mode = M_STONE
	var col_out := SPIRE_GRANITE
	var col_in := SPIRE_GRANITE.darkened(0.12)
	var col_top := SPIRE_GRANITE.lightened(0.12)
	for i in n:
		var j := (i + 1) % n
		var i0 := inn[i]
		var i1 := inn[j]
		var o0 := out[i]
		var o1 := out[j]
		var yi0: float = map.terrain_height(i0.x, i0.y)
		var yi1: float = map.terrain_height(i1.x, i1.y)
		var yo0: float = map.terrain_height(o0.x, o0.y)
		var yo1: float = map.terrain_height(o1.x, o1.y)
		var eo := (o1 - o0).normalized()
		var no := Vector3(-eo.y, 0.0, eo.x)
		# Outer wall
		_quad(Vector3(o0.x, yo0 - 0.15, o0.y), Vector3(o1.x, yo1 - 0.15, o1.y),
				Vector3(o1.x, yo1 + h, o1.y), Vector3(o0.x, yo0 + h, o0.y), no, col_out)
		# Inner wall
		_quad(Vector3(i1.x, yi1 - 0.15, i1.y), Vector3(i0.x, yi0 - 0.15, i0.y),
				Vector3(i0.x, yi0 + h, i0.y), Vector3(i1.x, yi1 + h, i1.y), -no, col_in)
		# Top coping
		var t0 := Vector3(o0.x, yo0 + h, o0.y)
		var t1 := Vector3(o1.x, yo1 + h, o1.y)
		var t2 := Vector3(i1.x, yi1 + h, i1.y)
		var t3 := Vector3(i0.x, yi0 + h, i0.y)
		var nt := (t1 - t0).cross(t3 - t0).normalized()
		if nt.y < 0.0:
			nt = -nt
		_quad(t0, t1, t2, t3, nt, col_top)
	_collide(out)


## A plaza tree: a honey locust (a rounded crown of two cones) or a swamp cypress (`slim`: one
## tall narrow cone).
func _spire_tree(p: Vector2, y: float, h: float, r: float, slim: bool) -> void:
	_prism(_square(p, 0.14), y - 0.05, y + h * 0.4, SPIRE_TRUNK, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	if slim:
		_frustum(_circle(p, r, 5), y + h * 0.18, _circle(p, 0.15, 5), y + h, SPIRE_CYPRESS, SPIRE_CYPRESS.lightened(0.05))
		return
	var leaf := SPIRE_LOCUST.darkened(0.08 * fposmod(p.x + p.y, 2.0))
	_frustum(_circle(p, r * 0.35, 5), y + h * 0.36, _circle(p, r, 5), y + h * 0.66, leaf.darkened(0.12))
	_frustum(_circle(p, r, 5), y + h * 0.66, _circle(p, r * 0.4, 5), y + h, leaf, leaf.lightened(0.08))


## A tower's top cut on a slope: the walls rise to `hi` at the outline's far end (its longest
## axis, towards the north) and fall to `lo` at the other, and a sloping roof closes it.
func _sloped(poly: PackedVector2Array, y0: float, hi: float, lo: float, wall: Color, roof: Color, skin: float) -> void:
	var c := _centre(poly)
	var axis := Vector2.ZERO
	var reach := 0.0
	for q in poly:
		if (q - c).length() > reach:
			reach = (q - c).length()
			axis = (q - c).normalized()
	if axis.y > 0.0:
		axis = -axis  # the high end towards the north (-z)
	var lo_d := INF
	var hi_d := -INF
	for q in poly:
		lo_d = minf(lo_d, (q - c).dot(axis))
		hi_d = maxf(hi_d, (q - c).dot(axis))
	var top := func(q: Vector2) -> float:
		return lerpf(lo, hi, inverse_lerp(lo_d, hi_d, (q - c).dot(axis)))
	var keep := _mode
	_mode = skin
	var run := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := a.distance_to(b)
		if length < 0.02:
			continue
		var o := _out(poly, a, b)
		var n := Vector3(o.x, 0.0, o.y).normalized()
		var ta: float = top.call(a)
		var tb: float = top.call(b)
		# The rectangle up to the lower end goes through _wall (so a podium wall flush with it
		# is cut back, not drawn over it); the wedge above it is a triangle.
		var lowest := minf(ta, tb)
		_wall(a, b, y0, lowest, o, wall, run)
		if absf(ta - tb) > 0.01:
			var a_high := ta > tb
			var p_hi := (a if a_high else b)
			var p_lo := (b if a_high else a)
			var t_hi := maxf(ta, tb)
			var r_hi := run if a_high else run + length
			var r_lo := run + length if a_high else run
			_tri(Vector3(p_lo.x, lowest, p_lo.y), Vector3(p_hi.x, lowest, p_hi.y), Vector3(p_hi.x, t_hi, p_hi.y), n, wall,
					Vector2(r_lo, lowest - _g), Vector2(r_hi, lowest - _g), Vector2(r_hi, t_hi - _g), t_hi - _g)
		run += length
	_mode = M_SKIN
	var idx := Geometry2D.triangulate_polygon(poly)
	if idx.is_empty():
		idx = Geometry2D.triangulate_delaunay(poly)
	var up := Vector3(-axis.x * (hi - lo), absf(hi_d - lo_d), -axis.y * (hi - lo)).normalized()
	for i in range(0, idx.size(), 3):
		var a := poly[idx[i]]
		var b := poly[idx[i + 1]]
		var d := poly[idx[i + 2]]
		# Glazed like the walls: a pale slab tilted to the camera blew out (the landmarks loop).
		_tri(Vector3(a.x, top.call(a), a.y), Vector3(b.x, top.call(b), b.y), Vector3(d.x, top.call(d), d.y), up,
				wall.lerp(roof, 0.3), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep


# --- Map north: Arkadia, the Forest tower, Rondo Radosława's flag (the landmarks loop) -----------

## Arkadia (2004), the city's biggest mall, by Rondo Radosława, rebuilt from F's ten photos
## (2026-11-03, spec docs/landmarks/specs/arkadia.md): the round fountain plaza in front of the
## south-west entrance; the square sign tower with ZACHODNIE POLE on its crown, the shops' logo
## panels and a big screen; the glass entrance between four stone piers with canopies and the fan
## of glass gables behind it; the dark glass office wing on the left; the brick and render wing
## with the rotunda corner and its yellow café awnings on the right; the roof car park; the big
## letter sign by the lawns. All names are parodies (ZACHODNIE POLE is "Westfield" in Polish).
const ARKADIA_TOWER := Vector2(-2779.0, -2466.0)
const ARKADIA_R := 29.5                                # the entrance arc round the plaza (OSM)
const ARKADIA_ARC := Vector2(-104.0, 4.0)             # its ends, degrees round the fountain
const ARKADIA_FOUNTAIN := Vector2(-2761.0, -2443.0)   # OSM's fountain, the plaza's middle
const ARKADIA_ROTUNDA := Vector2(-2705.0, -2413.0)
const ARKADIA_SIGN := Vector2(-2797.0, -2361.0)       # the big letters on the lawns' flowerbed, towards the rondo
const ARKADIA_TOP := 21.0
const ARKADIA_SHOP := 5.6
const ARKADIA_PANEL := Color("#dcdbd5")
const ARKADIA_STONE := Color("#cbb38e")
const ARKADIA_BRICK := Color("#a9583c")
const ARKADIA_RENDER := Color("#dcc9a6")
const ARKADIA_DARK := Color("#2d3a44")
const ARKADIA_YELLOW := Color("#f2c230")
const ARKADIA_STRIP_GAP := 70.0
const ARKADIA_DECK_REACH := 200.0
const ARKADIA_CARS_MAX := 1500
const ARKADIA_ROOF := Color("#77797a")
const ARKADIA_RED := Color(1.0, 0.18, 0.22)
const ARKADIA_WHITE := Color(0.97, 0.97, 1.0)
func _find_arkadia() -> void:
	var outline := _landmark("Westfield Arkadia")
	if outline.size() >= 3:
		_add_site("arkadia", [outline])
		# The letter sign stands on the lawns 40 m off the outline: the box reaches it, so the
		# sector that holds the sign builds the site.
		var box: Rect2 = sites[-1]["box"]
		sites[-1]["box"] = box.expand(ARKADIA_SIGN + Vector2(8.0, 8.0)).expand(ARKADIA_SIGN - Vector2(8.0, 8.0))


func _build_arkadia(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	# The plaza: the mapped outline wraps round it; nothing of the mall stands inside its circle.
	var court := _circle(ARKADIA_FOUNTAIN, ARKADIA_R, 48)
	var poly := _arkadia_cut(_simplify(raw, 1.5), court)
	_g = _ground_under(poly)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# Three masses: the office wing (west, along Jana Pawła II), the brick wing with the rotunda
	# (the south-east face), and the main block behind them.
	var office_box := _box_poly(Rect2(-2860.0, -2600.0, 64.0, 160.0))
	var sd := (Vector2(-2545.0, -2517.0) - Vector2(-2700.0, -2404.0)).normalized()
	var r0 := Vector2(-2700.0, -2404.0)
	var sn := Vector2(-sd.y, sd.x)
	if sn.dot(Vector2(-2690.0, -2570.0) - r0) < 0.0:
		sn = -sn  # into the mall
	# (Deeper at its west end: the low stair block between the rotunda and the entrance.)
	var wing_strip := PackedVector2Array([r0 - sd * 45.0 - sn * 12.0, r0 + sd * 210.0 - sn * 12.0,
			r0 + sd * 210.0 + sn * 26.0, r0 + sd * 12.0 + sn * 26.0, r0 - sd * 45.0 + sn * 52.0])
	var office: Array = Geometry2D.intersect_polygons(poly, office_box)
	var wing: Array = Geometry2D.intersect_polygons(poly, wing_strip)
	var main: Array = [poly]
	for cut: PackedVector2Array in [office_box, wing_strip]:
		var next: Array = []
		for p: PackedVector2Array in main:
			next.append_array(Geometry2D.clip_polygons(p, cut))
		main = next
	var deck := poly
	var deck_area := -1.0
	# The main block: lit shop glass, pale panels with a row of windows, a grey cornice, the deck.
	for p: PackedVector2Array in main:
		if Geometry2D.is_polygon_clockwise(p) != Geometry2D.is_polygon_clockwise(poly):
			continue  # a hole piece
		_prism(p, g - 0.5, g + ARKADIA_SHOP, Color("#a9c6d2"), none, M_PAVILION)
		_prism(p, g + ARKADIA_SHOP, g + ARKADIA_TOP - 1.0, ARKADIA_PANEL, none, M_SKIN + S_PUNCHED / 16.0)
		_prism(p, g + ARKADIA_TOP - 1.0, g + ARKADIA_TOP, Color("#b9bab6"), ARKADIA_ROOF, M_STONE, M_STONE)
		_arkadia_parapet(p, g)
		if absf(_area(p)) > deck_area:
			deck_area = absf(_area(p))
			deck = p
	# The roof car park keeps off the entrance hall's glass gables.
	deck = _arkadia_cut(deck, _arkadia_sector(0.0, 66.0, ARKADIA_ARC.x - 8.0, ARKADIA_ARC.y + 8.0))
	for p: PackedVector2Array in office:
		_arkadia_office(p, g)
	for p: PackedVector2Array in wing:
		_arkadia_wing(p, g, r0, sd, sn)
	var c := _centre(poly)
	var sxx := 0.0
	var szz := 0.0
	var sxz := 0.0
	for q in poly:
		sxx += (q.x - c.x) * (q.x - c.x)
		szz += (q.y - c.y) * (q.y - c.y)
		sxz += (q.x - c.x) * (q.y - c.y)
	var axis := Vector2.from_angle(0.5 * atan2(2.0 * sxz, sxx - szz))
	var across := Vector2(-axis.y, axis.x)
	# The malls' glass roofs: three long skylights over the deck, each a row of glass pyramids.
	for k: int in [-1, 0, 1]:
		var m := c + across * (k * ARKADIA_STRIP_GAP)
		var strip := PackedVector2Array([m - axis * 200.0 - across * 5.0, m + axis * 200.0 - across * 5.0,
				m + axis * 200.0 + across * 5.0, m - axis * 200.0 + across * 5.0])
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(strip, deck):
			var inner := PackedVector2Array()
			var pc := _centre(piece)
			for q in piece:
				inner.append(q + (pc - q).normalized() * 6.0)  # off the deck's edge
			_prism(inner, g + ARKADIA_TOP, g + ARKADIA_TOP + 0.8, Color("#9fc0cf"), Color("#8fb3c4"), M_PAVILION, M_GLASS_ROOF)
			var ic := _centre(inner)
			var n_pyr := maxi(int(_span(inner, axis) / 18.0), 1)
			for i in n_pyr:
				var t := (i + 0.5) / n_pyr - 0.5
				var pm := ic + axis * (t * _span(inner, axis))
				if Geometry2D.is_point_in_polygon(pm, inner):
					var ring := PackedVector2Array([pm - axis * 7.0 - across * 3.6, pm + axis * 7.0 - across * 3.6,
							pm + axis * 7.0 + across * 3.6, pm - axis * 7.0 + across * 3.6])
					_mode = M_GLASS_ROOF
					_pyramid(ring, g + ARKADIA_TOP + 0.8, g + ARKADIA_TOP + 4.6, Color("#a7c8d6"))
	# The roof car park (the deck holds the city's biggest car park): cars in back-to-back rows.
	_mode = M_STONE
	_arkadia_cars(deck, g, c, axis, across)
	# Four stair and lift cores at the deck's corners and a mast of floodlights every 45 m.
	_arkadia_cores(deck, g, c)
	_arkadia_hall_roof(g, main)
	_arkadia_entrance(g)
	_arkadia_tower(g)
	_arkadia_rotunda(g)
	_arkadia_plaza(g)
	# The car stops at the mapped outline less the forecourt, the tower and the rotunda.
	_collide(_arkadia_cut(raw, court))
	_collide(_circle(ARKADIA_ROTUNDA, 13.0, 12))


## `poly` less `cut`, the biggest piece (the outline stays one ring).
func _arkadia_cut(poly: PackedVector2Array, cut: PackedVector2Array) -> PackedVector2Array:
	var best := poly
	var area := -1.0
	for p: PackedVector2Array in Geometry2D.clip_polygons(poly, cut):
		if Geometry2D.is_polygon_clockwise(p) != Geometry2D.is_polygon_clockwise(poly):
			continue
		var a := absf(_area(p))
		if a > area:
			area = a
			best = p
	return best


## The office wing (photos 3, 9): four storeys of dark glass to 18 m along Jana Pawła II, pale
## floor slabs showing at each storey, a dark cornice; its south face lined with cypresses (OSM).
func _arkadia_office(p: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(p, g - 0.5, g + 18.0, ARKADIA_DARK, none, M_SKIN + S_DARK / 16.0)
	var out := Geometry2D.offset_polygon(p, 0.35, Geometry2D.JOIN_MITER)
	if out.size() == 1:
		for y: float in [4.6, 9.0, 13.4]:
			_prism(out[0], g + y, g + y + 0.35, Color("#c9ccce"), none, M_STONE)
		_prism(out[0], g + 18.0, g + 18.9, Color("#22292f"), Color("#5f6468"), M_STONE, M_STONE)


## The brick and render wing on the south-east face (photos 4, 8): shop glass, terracotta brick
## boxes between pale render pilasters every 22 m, a pale cornice at 13 m, under the main deck.
func _arkadia_wing(p: PackedVector2Array, g: float, r0: Vector2, sd: Vector2, sn: Vector2) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(p, g - 0.5, g + 4.8, Color("#b7cbd2"), none, M_PAVILION)
	_prism(p, g + 4.8, g + 12.6, ARKADIA_BRICK, none, M_STONE)
	_prism(p, g + 12.6, g + 13.6, ARKADIA_RENDER, Color("#8d8f8e"), M_STONE, M_STONE)
	_arkadia_parapet_at(p, g + 13.6, 0.9)
	# On the street face's long edges: render pilasters every 22 m between the brick boxes, and
	# yellow awnings over the shop fronts nearest the rotunda.
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		var on := _out(p, a, b)
		var elen := a.distance_to(b)
		if on.dot(-sn) < 0.9 or elen < 12.0:
			continue
		var e := (b - a) / elen
		var s := 8.0
		while s < elen - 4.0:
			var at := a + e * s + on * 0.35
			_prism(PackedVector2Array([at - e * 2.2, at + e * 2.2, at + e * 2.2 - on * 1.2, at - e * 2.2 - on * 1.2]),
					g, g + 13.9, ARKADIA_RENDER, ARKADIA_RENDER, M_STONE, M_STONE)
			var mid := a + e * (s + 11.0)
			var dr := mid.distance_to(ARKADIA_ROTUNDA)
			if dr > 15.0 and dr < 60.0 and s + 15.0 < elen:
				_arkadia_awning(mid + on * 0.2, e, on, 7.6, g + 4.2)
			s += 22.0


## A sloped café awning: `w` wide along `along`, 3 m out along `out` from `at`, dropping 0.9 m.
func _arkadia_awning(at: Vector2, along: Vector2, out: Vector2, w: float, y: float) -> void:
	var a := at - along * (w * 0.5)
	var b := at + along * (w * 0.5)
	var c := b + out * 3.0
	var d := a + out * 3.0
	var up := Vector3(out.x * 0.3, 1.0, out.y * 0.3).normalized()
	_mode = M_STONE
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y - 0.9, c.y), Vector3(d.x, y - 0.9, d.y), up, ARKADIA_YELLOW)
	_quad(Vector3(a.x, y - 0.05, a.y), Vector3(b.x, y - 0.05, b.y), Vector3(c.x, y - 0.95, c.y), Vector3(d.x, y - 0.95, d.y), -up, ARKADIA_YELLOW.darkened(0.25))
	_quad(Vector3(d.x, y - 0.9, d.y), Vector3(c.x, y - 0.9, c.y), Vector3(c.x, y - 1.3, c.y), Vector3(d.x, y - 1.3, d.y),
			Vector3(out.x, 0.0, out.y), ARKADIA_YELLOW.darkened(0.08))


## A ring sector round the fountain: radii r0..r1, angles d0..d1 (degrees, plan).
func _arkadia_sector(r0: float, r1: float, d0: float, d1: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := maxi(int((d1 - d0) / 6.0), 2)
	for i in n + 1:
		out.append(ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(lerpf(d0, d1, float(i) / n))) * r1)
	if r0 <= 0.01:
		out.append(ARKADIA_FOUNTAIN)
		return out
	for i in n + 1:
		out.append(ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(lerpf(d1, d0, float(i) / n))) * r0)
	return out


## The main entrance (photos 4, 6, 10): a curved glass wall round the plaza between four stone
## piers, three bays, each with a low canopy (planted on top) at 5 m and a deep pale cornice at
## 19 m; the name over the middle bay; behind it six glass gables fanning back over the mall.
func _arkadia_entrance(g: float) -> void:
	var r := ARKADIA_R
	var d0 := ARKADIA_ARC.x
	var d1 := ARKADIA_ARC.y
	_prism(_arkadia_sector(r - 0.4, r + 2.0, d0, d1), g - 0.5, g + 20.0, Color("#a3c2cf"), Color("#8d9090"), M_PAVILION, M_STONE)
	var bay := (d1 - d0) / 3.0
	for k in 4:
		var dk := d0 + k * bay
		var w := rad_to_deg(1.5 / r)
		_prism(_arkadia_sector(r - 1.2, r + 2.4, dk - w, dk + w), g - 0.5, g + 21.6, ARKADIA_STONE, ARKADIA_STONE.darkened(0.1), M_STONE, M_STONE)
	for k in 3:
		var a0 := d0 + k * bay + 3.5
		var a1 := d0 + (k + 1) * bay - 3.5
		_prism(_arkadia_sector(r - 4.6, r, a0, a1), g + 5.0, g + 5.6, Color("#3a3f44"), Color("#6f9a4a"), M_STONE, M_STONE)
		_prism(_arkadia_sector(r - 5.0, r, a0, a1), g + 18.4, g + 19.6, Color("#ece9e1"), Color("#c9c7c0"), M_STONE, M_STONE)
	var mid := Vector2.from_angle(deg_to_rad((d0 + d1) * 0.5))
	var at := ARKADIA_FOUNTAIN + mid * (r - 0.15)
	# (Two words: the neon atlas holds about eleven letters a word.)
	signs.append(["ZACHODNIE", Vector3(at.x, g + 14.0, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.62, ARKADIA_RED])
	signs.append(["POLE", Vector3(at.x, g + 12.4, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.62, ARKADIA_RED])
	signs.append(["ARKADKA", Vector3(at.x, g + 11.0, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.42, ARKADIA_WHITE])
	# The glass gables over the entrance hall, radial like a fan.
	for k in 6:
		var d := Vector2.from_angle(deg_to_rad(d0 + 10.0 + k * (d1 - d0 - 20.0) / 5.0))
		_arkadia_gable(ARKADIA_FOUNTAIN + d * (r + 5.0), ARKADIA_FOUNTAIN + d * (r + 45.0), Vector2(-d.y, d.x), 2.3, g + ARKADIA_TOP + 0.1, 2.4)


## The entrance hall's roof (3D Tiles, 2026-12-23): a pale ribbed fan under the glass gables, and
## behind the sign tower a round glass dome with the plant that stands about it.
func _arkadia_hall_roof(g: float, main: Array) -> void:
	var y := g + ARKADIA_TOP
	var pale := Color("#b4b2aa")
	for p: PackedVector2Array in main:
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(p, _arkadia_sector(ARKADIA_R + 2.2, 78.0, ARKADIA_ARC.x, ARKADIA_ARC.y)):
			_mode = M_STONE
			_cap(piece, y + 0.05, pale)
	for k in 17:
		var d := Vector2.from_angle(deg_to_rad(lerpf(ARKADIA_ARC.x + 2.0, ARKADIA_ARC.y - 2.0, k / 16.0)))
		var a := ARKADIA_FOUNTAIN + d * 33.0
		var b := ARKADIA_FOUNTAIN + d * 77.0
		_beam(Vector3(a.x, y + 0.12, a.y), Vector3(b.x, y + 0.12, b.y), 0.22, pale.darkened(0.16))
	var dome := Vector2(-2770.0, -2514.0)
	_prism(_circle(dome, 12.2, 20), y, y + 3.4, Color("#c9ccc9"), Color("#c9ccc9"), M_STONE, M_STONE)
	_frustum(_circle(dome, 11.4, 20), y + 3.4, _circle(dome, 7.4, 20), y + 5.8, Color("#3d6886"))
	_mode = M_STONE
	_cap(_circle(dome, 7.4, 20), y + 5.8, Color("#c4c5c0"))
	_prism(_circle(dome, 1.2, 10), y + 5.8, y + 7.0, Color("#8d9297"), Color("#9ba0a4"), M_STONE, M_STONE)
	for i in 90:
		_o = dome  # `_hash01` adds the current front's corner: without this, the house built before moves the plant
		var at := Vector2(-2808.0 + 130.0 * _hash01(i, 1.7), -2570.0 + 82.0 * _hash01(i, 5.3))
		var far := at.distance_to(ARKADIA_FOUNTAIN)
		if at.distance_to(dome) < 15.5 or at.distance_to(ARKADIA_TOWER) < 11.0 or far < 80.0 and at.x > -2774.0 or far < 36.0:
			continue
		if not main.any(func(q: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(at, q)):
			continue
		_o = at
		_a = Vector2.RIGHT
		_b = Vector2.DOWN
		_lbox(0.0, 0.0, 1.1 + 2.2 * _hash01(i, 2.1), 0.9 + 1.2 * _hash01(i, 3.9), y, y + 1.2 + 1.6 * _hash01(i, 8.2),
				Color("#c2c5c4").darkened(0.15 * _hash01(i, 6.6)), M_STONE)


## A pitched glass roof: ridge from p0 to p1 at y + h, eaves `hw` out each side along `side`.
func _arkadia_gable(p0: Vector2, p1: Vector2, side: Vector2, hw: float, y: float, h: float) -> void:
	var l0 := p0 - side * hw
	var r0 := p0 + side * hw
	var l1 := p1 - side * hw
	var r1 := p1 + side * hw
	# Dark blue panes, painted: M_GLASS_ROOF ignores the colour and reads as pale lattice from above.
	var glass := Color("#35607f")
	_mode = M_STONE
	var nl := Vector3(-side.x, 1.4, -side.y).normalized()
	var nr := Vector3(side.x, 1.4, side.y).normalized()
	_quad(Vector3(l0.x, y, l0.y), Vector3(l1.x, y, l1.y), Vector3(p1.x, y + h, p1.y), Vector3(p0.x, y + h, p0.y), nl, glass)
	_quad(Vector3(r0.x, y, r0.y), Vector3(p0.x, y + h, p0.y), Vector3(p1.x, y + h, p1.y), Vector3(r1.x, y, r1.y), nr, glass.darkened(0.08))
	for k in range(1, 12):
		var m := p0.lerp(p1, k / 12.0)
		for s: float in [-1.0, 1.0]:
			var e := m + side * hw * s
			_beam(Vector3(e.x, y + 0.05, e.y), Vector3(m.x, y + h + 0.05, m.y), 0.14, Color("#8fa6b3"))
	_mode = M_STONE
	var f := (p0 - p1).normalized()
	_tri(Vector3(l0.x, y, l0.y), Vector3(r0.x, y, r0.y), Vector3(p0.x, y + h, p0.y), Vector3(f.x, 0.0, f.y), Color("#ece9e1"),
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(Vector3(l1.x, y, l1.y), Vector3(r1.x, y, r1.y), Vector3(p1.x, y + h, p1.y), Vector3(-f.x, 0.0, -f.y), Color("#ece9e1"),
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The sign tower (photos 2, 4, 10): a pale rendered base with the big screen, a shaft of grey
## corner piers round dark louvres carrying the shops' logo panels, and the sign box on top with
## ZACHODNIE POLE over ARKADKA on all four faces, 49 m up. Square to the office wing.
func _arkadia_tower(g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var t := ARKADIA_TOWER
	_o = t
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	_lbox(0.0, 0.0, 6.0, 6.0, g - 0.5, g + 14.0, Color("#c8c9c6"), M_STONE, Color("#a9aba8"))
	_lbox(0.0, 0.0, 5.3, 5.3, g + 14.0, g + 41.0, Color("#30353a"), M_SKIN + S_FINS / 16.0, Color("#555a5e"))
	for cu: float in [-5.3, 5.3]:
		for cv: float in [-5.3, 5.3]:
			_lbox(cu, cv, 0.75, 0.75, g + 14.0, g + 41.0, Color("#9a9da0"), M_STONE, Color("#8a8d90"))
	for cu: float in [-5.0, 5.0]:
		for cv: float in [-5.0, 5.0]:
			_lbox(cu, cv, 0.25, 0.25, g + 41.0, g + 42.6, Color("#6d7174"), M_STONE)
	_lbox(0.0, 0.0, 7.6, 7.6, g + 42.6, g + 49.4, Color("#d7d8d6"), M_STONE, Color("#bfc1c0"))
	for d: Vector2 in [Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(-1.0, 0.0)]:
		var at := t + d * 7.7
		var n3 := Vector3(d.x, 0.0, d.y)
		signs.append(["ZACHODNIE", Vector3(at.x, g + 46.3, at.y), n3, 0.72, ARKADIA_RED])
		signs.append(["POLE", Vector3(at.x, g + 44.6, at.y), n3, 0.72, ARKADIA_RED])
		signs.append(["ARKADKA", Vector3(at.x, g + 43.2, at.y), n3, 0.5, ARKADIA_WHITE])
	# Logo panels on the plaza (south) and entrance (east) faces: KARFUREK (the hypermarket's
	# parody), then where the real tower has the DIY store's green roof and the cinema's name (F's
	# night photos, 2026-11-21), the GeoBent mark over its name and the NOSE AGENCY's blue word.
	for d: Vector2 in [Vector2(0.0, 1.0), Vector2(1.0, 0.0)]:
		var n3 := Vector3(d.x, 0.0, d.y)
		var side := Vector2(-d.y, d.x)
		var at := t + d * 5.6
		var pan := PackedVector2Array([at - side * 4.4, at + side * 4.4, at + side * 4.4 + d * 0.3, at - side * 4.4 + d * 0.3])
		_prism(pan, g + 33.0, g + 37.6, Color("#f4f4f2"), Color("#f4f4f2"), M_STONE, M_STONE)
		var lo := at + d * 0.32
		signs.append(["KARFUREK", Vector3(lo.x, g + 34.6, lo.y), n3, 0.55, Color(0.15, 0.35, 1.0)])
		_arkadia_geobent(at + d * 0.35, side, n3, g + 29.2)
		signs.append(["GEOBENT", Vector3(lo.x, g + 25.4, lo.y), n3, 0.5, SpireMotion.GEO_BLUE])
		signs.append(["NOSE AGENCY", Vector3(lo.x, g + 20.4, lo.y), n3, 0.5, Color(0.3, 0.55, 1.0)])
	# The big screen on the base's plaza face: a dark box the screen hangs on; the screen itself,
	# the game's AROUND WARSAW promo, is arkadia_screen.gd (its own shader, built at runtime).
	# On the plaza's own ground (the mall's `g` is the lowest point under its whole outline, metres
	# below the plaza), the ground arkadia_screen.gd stands the screen on.
	var sc := t + Vector2(1.2, 6.2)
	var gs: float = map.ground_height(sc.x, sc.y + 0.65)
	_prism(PackedVector2Array([sc + Vector2(-6.7, 0.0), sc + Vector2(6.7, 0.0), sc + Vector2(6.7, 0.6), sc + Vector2(-6.7, 0.6)]),
			gs + 4.4, gs + 12.9, Color("#1c1d24"), Color("#333333"), M_STONE, M_STONE)
	_collide(_rect(0.0, 0.0, 6.0, 6.0))


## The GeoBent mark in lit panels (spire_motion.gd's LOGO, F's screenshot of geobent.pl): a flat
## open diamond, orange on its upper left and navy on its right, over an orange chevron and a navy
## one, the three layers of a stack; `at` its middle, `side` along the face, 6 m across.
func _arkadia_geobent(at: Vector2, side: Vector2, n3: Vector3, y: float) -> void:
	var orange := SpireMotion.GEO_ORANGE
	var navy := SpireMotion.GEO_BLUE
	var none := Vector2(-1, -1)
	_mode = M_LAMP
	var pt := func(u: float, v: float) -> Vector3:
		var q := at + side * u
		return Vector3(q.x, y + v, q.y)
	# The diamond: a top half (orange left, navy right) and the front half in navy.
	_tri(pt.call(-3.0, 0.0), pt.call(0.0, 0.0), pt.call(0.0, 1.6), n3, orange, none, none, none, -1.0, false)
	_tri(pt.call(0.0, 0.0), pt.call(3.0, 0.0), pt.call(0.0, 1.6), n3, navy, none, none, none, -1.0, false)
	_tri(pt.call(-3.0, 0.0), pt.call(0.0, -1.2), pt.call(0.0, 0.0), n3, navy, none, none, none, -1.0, false)
	_tri(pt.call(0.0, -1.2), pt.call(3.0, 0.0), pt.call(0.0, 0.0), n3, navy.darkened(0.2), none, none, none, -1.0, false)
	# The two chevrons under it, each a band 0.4 m thick.
	for k in 2:
		var v0 := -1.7 - k * 0.75
		var col := orange if k == 0 else navy
		_tri(pt.call(-3.0, v0 + 1.2), pt.call(0.0, v0), pt.call(-3.0, v0 + 0.8), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(-3.0, v0 + 0.8), pt.call(0.0, v0), pt.call(0.0, v0 - 0.4), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(0.0, v0), pt.call(3.0, v0 + 1.2), pt.call(3.0, v0 + 0.8), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(0.0, v0), pt.call(3.0, v0 + 0.8), pt.call(0.0, v0 - 0.4), n3, col, none, none, none, -1.0, false)


## The rotunda on the brick wing's corner (photos 4, 8): a glass ground floor under yellow café
## awnings, a rendered drum with windows, a pale cornice ring and a parapet round its roof plant.
func _arkadia_rotunda(g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var r := ARKADIA_ROTUNDA
	_prism(_circle(r, 13.0, 20), g - 0.5, g + 4.6, Color("#b7cbd2"), none, M_PAVILION)
	_prism(_circle(r, 13.0, 20), g + 4.6, g + 12.4, ARKADIA_RENDER, none, M_SKIN + S_PUNCHED / 16.0)
	_prism(_circle(r, 13.7, 20), g + 12.4, g + 13.4, Color("#ece6d8"), Color("#9a9c9b"), M_STONE, M_STONE)
	_arkadia_parapet_at(_circle(r, 13.6, 20), g + 13.4, 1.0)
	_prism(_circle(r, 6.0, 12), g + 13.4, g + 15.6, Color("#c9cbc9"), Color("#b0b2b1"), M_STONE, M_STONE)
	# Awnings on the faces towards the plaza and the street (west round to south-east).
	for k in 6:
		var ang := deg_to_rad(40.0 + k * 30.0)
		var d := Vector2(cos(ang), sin(ang))
		_arkadia_awning(r + d * 13.05, Vector2(-d.y, d.x), d, 6.4, g + 4.3)


## The plaza (photos 4, 5): jets in the paved fountain and the big letter sign on its plinth by
## the lawns (ZACHODNIE POLE in red over ARKADKA in white).
func _arkadia_plaza(g: float) -> void:
	# Fountain jets: a ring of eight and one in the middle.
	var f := ARKADIA_FOUNTAIN
	var fg: float = map.terrain_height(f.x, f.y)
	for k in 9:
		var p := f if k == 8 else f + Vector2.from_angle(TAU * k / 8.0) * 6.5
		_prism(_circle(p, 0.3, 6), fg, fg + (3.2 if k == 8 else 1.8), Color("#e6f3fa"), Color("#f4fbff"), M_STONE, M_STONE)
	# The letter sign: a grey plinth square to the way to the rondo.
	var s := ARKADIA_SIGN
	var sg: float = map.terrain_height(s.x, s.y)
	var face := (Vector2(-2850.0, -2295.0) - s).normalized()
	var side := Vector2(-face.y, face.x)
	var plinth := PackedVector2Array([s - side * 5.2 - face * 1.0, s + side * 5.2 - face * 1.0,
			s + side * 5.2 + face * 1.0, s - side * 5.2 + face * 1.0])
	_prism(plinth, sg - 0.3, sg + 1.9, Color("#5b5f63"), Color("#6a6e72"), M_STONE, M_STONE)
	var right := Vector2(face.y, -face.x)  # neon_signs.gd place(): the word's left-to-right
	var w1 := s + right * -1.6 + face * 0.2
	var w2 := s + right * 3.05 + face * 0.2
	signs.append(["ZACHODNIE", Vector3(w1.x, sg + 1.9, w1.y), Vector3(face.x, 0.0, face.y), 0.48, ARKADIA_RED])
	signs.append(["POLE", Vector3(w2.x, sg + 1.9, w2.y), Vector3(face.x, 0.0, face.y), 0.48, ARKADIA_RED])
	var low := s + face * 1.05
	signs.append(["ARKADKA", Vector3(low.x, sg + 0.35, low.y), Vector3(face.x, 0.0, face.y), 0.34, ARKADIA_WHITE])
	_collide(plinth)


## Arkadia's width of a plan polygon along `dir`.
func _span(poly: PackedVector2Array, dir: Vector2) -> float:
	var lo := INF
	var hi := -INF
	for q in poly:
		var d := q.dot(dir)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	return hi - lo


## The roof deck's parapet: a 1.1 m wall round it, seen from the street and from above.
func _arkadia_parapet(poly: PackedVector2Array, g: float) -> void:
	var inset := Geometry2D.offset_polygon(poly, -0.4)
	if inset.size() != 1:
		return
	var inner: PackedVector2Array = inset[0]
	var rev := PackedVector2Array(inner)
	rev.reverse()
	_arkadia_ring(poly, inner, rev, g + ARKADIA_TOP, 1.1)


## A parapet `h` high round `poly` standing on height `y` (the lower wings' roofs).
func _arkadia_parapet_at(poly: PackedVector2Array, y: float, h: float) -> void:
	var inset := Geometry2D.offset_polygon(poly, -0.4)
	if inset.size() != 1:
		return
	var inner: PackedVector2Array = inset[0]
	var rev := PackedVector2Array(inner)
	rev.reverse()
	_arkadia_ring(poly, inner, rev, y, h)


func _arkadia_ring(poly: PackedVector2Array, inner: PackedVector2Array, rev: PackedVector2Array, y: float, h: float) -> void:
	_prism(poly, y, y + h, Color("#e9e4d8"), Color(0, 0, 0, 0), M_STONE)
	_prism(rev, y, y + h, Color("#d6d1c4"), Color(0, 0, 0, 0), M_STONE)
	_cap_holes(poly, [inner], y + h, Color("#f2eee4"))


## Parked cars on the deck: back-to-back rows of bays 2.7 m wide, 4.6 m long, a 5.9 m drive aisle
## between each pair, a seeded half of the bays filled in muted colours. Straight into the mesh
## (not the roof grid): `_prism` would test every car against all walls.
func _arkadia_cars(poly: PackedVector2Array, g: float, c: Vector2, axis: Vector2, across: Vector2) -> void:
	var inset := Geometry2D.offset_polygon(poly, -5.0)
	if inset.is_empty():
		return
	var deck: PackedVector2Array = inset[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2004
	var paints: Array[Color] = [Color("#c9ccd0"), Color("#2f3438"), Color("#e6e6e2"), Color("#6c7a8a"), Color("#8f2f2f"),
			Color("#394a63"), Color("#a9a49a"), Color("#4d5a4a")]
	_no_roof = true
	var y := g + ARKADIA_TOP
	var made := 0
	var s := -ARKADIA_DECK_REACH
	while s < ARKADIA_DECK_REACH and made < ARKADIA_CARS_MAX:
		var blk := -ARKADIA_DECK_REACH
		while blk < ARKADIA_DECK_REACH:
			for row in 2:
				var v := blk + 2.4 + row * 4.8
				var near_strip := false
				for k: int in [-1, 0, 1]:
					if absf(v - k * ARKADIA_STRIP_GAP) < 9.0:
						near_strip = true
				var p := c + axis * s + across * v
				if not near_strip and rng.randf() < 0.55 and Geometry2D.is_point_in_polygon(p, deck) \
						and p.distance_to(ARKADIA_TOWER) > 16.0 and p.distance_to(ARKADIA_FOUNTAIN) > 128.0 and made < ARKADIA_CARS_MAX:
					_car(p, axis, across, y, paints[rng.randi() % paints.size()])
					made += 1
			blk += 15.5
		s += 2.7
	_no_roof = false


## A parked car: a 1.8 x 4.2 m box, 1.45 m high, its long side along `across`, cabin a darker lid.
func _car(p: Vector2, axis: Vector2, across: Vector2, y: float, col: Color) -> void:
	var hw := axis * 0.9
	var hl := across * 2.1
	var q := [p - hw - hl, p + hw - hl, p + hw + hl, p - hw + hl]
	for i in 4:
		var a: Vector2 = q[i]
		var b: Vector2 = q[(i + 1) % 4]
		var mid := (a + b) * 0.5
		var n2 := (mid - p).normalized()
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 1.45, b.y), Vector3(a.x, y + 1.45, a.y),
				Vector3(n2.x, 0.0, n2.y), col)
	_quad(Vector3(q[0].x, y + 1.45, q[0].y), Vector3(q[1].x, y + 1.45, q[1].y), Vector3(q[2].x, y + 1.45, q[2].y),
			Vector3(q[3].x, y + 1.45, q[3].y), Vector3.UP, col.darkened(0.25))


## Four cores (stair and lift boxes, 8 x 8 m, 3.6 m over the deck) pulled in from the deck's extreme
## corners, and floodlight masts (6.5 m, a lit head) on a 45 m grid along the deck.
func _arkadia_cores(poly: PackedVector2Array, g: float, c: Vector2) -> void:
	var inset := Geometry2D.offset_polygon(poly, -14.0)
	if inset.is_empty():
		return
	var deck: PackedVector2Array = inset[0]
	var y := g + ARKADIA_TOP
	var picks: Array[Vector2] = []
	for dir: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var best := deck[0]
		for q in deck:
			if q.dot(dir) > best.dot(dir):
				best = q
		picks.append(best)
	for p in picks:
		if p.distance_to(ARKADIA_TOWER) > 24.0:
			_prism(PackedVector2Array([p + Vector2(-4, -4), p + Vector2(4, -4), p + Vector2(4, 4), p + Vector2(-4, 4)]),
					y, y + 3.6, Color("#e2ddd0"), Color("#9b9d9e"), M_STONE, M_STONE)
	var gx := floorf(_span(deck, Vector2.RIGHT) / 45.0)
	var lo := Vector2(INF, INF)
	for q in deck:
		lo = lo.min(q)
	_no_roof = true
	var n := 0
	for ix in int(gx) + 1:
		for iz in int(floorf(_span(deck, Vector2.DOWN) / 45.0)) + 1:
			var p := lo + Vector2(ix * 45.0, iz * 45.0)
			if Geometry2D.is_point_in_polygon(p, deck) and p.distance_to(ARKADIA_TOWER) > 20.0 and n < 40:
				_prism(_circle(p, 0.14, 4), y, y + 6.5, Color("#8d9296"), Color("#8d9296"), M_STONE, M_STONE)
				_prism(PackedVector2Array([p + Vector2(-0.7, -0.25), p + Vector2(0.7, -0.25), p + Vector2(0.7, 0.25), p + Vector2(-0.7, 0.25)]),
						y + 6.5, y + 6.8, Color("#fff4d6"), Color("#fff4d6"), M_LAMP, M_LAMP)
				n += 1
	_no_roof = false


# --- Prosta 32, Prosta 28 and Łucka City (F's photos, 2026-11-06) ---------------------------

## Prosta 32 (2012; spec docs/landmarks/specs/prosta32.md), from F's photos: a 74 m office tower
## of deep blue glass whose Prosta front wears a white concrete diamond lattice. The lattice's
## members swell out from the glass and back again up the height, so the face's edge waves in
## profile; its lowest diamonds open as arches onto the pavement. MARZYPOL (the developer's red
## roof letters as a parody) stands on the roof edge over the lattice and over the east face; a
## four-storey glass podium joins it on the east. The lattice is triangles in the one landmark
## mesh: three faces a member (front and two sides), no new draw call.
const P32_H := 74.0
const P32_ROOF := Color("#8e979e")
const P32_LATTICE := Color("#e9e7e1")
const P32_PODIUM := Color("#6f8ea6")
const P32_RED := Color(0.92, 0.12, 0.12)
const P32_DIAMONDS := 7     # whole diamonds across the front (photos: seven, half ones at the ends)
const P32_ROW := 4.6        # one diamond's height (sixteen up the 74 m)
const P32_MEMBER := 1.0     # a member's width on the face (white about half the front, as the photos)
const P32_WAVE := 26.0      # the lattice swells out and back every 26 m of height


func _find_prosta32() -> void:
	var outline := _landmark("Prosta Tower")
	if outline.size() < 3:
		return
	var parts := _parts_in(outline, func(b: Dictionary) -> bool: return float(b["h"]) >= 10.0)
	_add_site("prosta32", [outline])
	if not sites.is_empty() and sites[-1]["key"] == "prosta32":
		sites[-1]["parts"] = parts
		sites[-1]["ring"] = outline


func _build_prosta32(site: Dictionary) -> void:
	var tower := PackedVector2Array()
	var low: Array[PackedVector2Array] = []
	for bld: Dictionary in site["parts"]:
		var q := _pts(bld["p"])
		if float(bld["h"]) >= 40.0:
			tower = q
		else:
			low.append(q)
	if tower.size() < 3:
		return
	_g = _ground_under(site["ring"])
	var g := _g
	# The podium: four storeys of glass in floor bands, a plain grey roof.
	for q in low:
		_prism(q, g - 0.5, g + 14.2, P32_PODIUM, P32_ROOF, skin_use(S_BANDS, Use.OFFICE), M_STONE)
		_parapet(q, g + 14.2, 0.8, P32_ROOF.lightened(0.2))
	# The tower: blue mirror glass all round, a grey roof with a parapet and a plant box.
	_prism(tower, g - 0.5, g + P32_H, P32_GLASS, P32_ROOF, skin_use(S_MIRROR, Use.OFFICE), M_STONE)
	_parapet(tower, g + P32_H, 1.1, P32_ROOF.lightened(0.25))
	_no_roof = true
	var c := _centre(tower)
	_prism(_square(c + Vector2(-2.0, -1.5), 3.0), g + P32_H, g + P32_H + 2.6, Color("#6c7277"), Color("#7a8085"), M_STONE, M_STONE)
	_no_roof = false
	# The front: the tower's edge that faces Prosta (south, +z) the most, by its length.
	var fa := Vector2.ZERO
	var fb := Vector2.ZERO
	var best := -INF
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var score := _out(tower, a, b).y * a.distance_to(b)
		if score > best:
			best = score
			fa = a
			fb = b
	var out := _out(tower, fa, fb)
	_p32_lattice(fa, fb, out, g, g + P32_H)
	# MARZYPOL on the roof edge: over the lattice (south), and over the east face.
	var mid := (fa + fb) * 0.5 + out * 0.4
	signs.append(["MARZYPOL", Vector3(mid.x, g + P32_H + 0.6, mid.y), Vector3(out.x, 0.0, out.y), 1.4, P32_RED])
	var ea := Vector2.ZERO
	var eb := Vector2.ZERO
	best = -INF
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var score := _out(tower, a, b).x * a.distance_to(b)
		if score > best:
			best = score
			ea = a
			eb = b
	var eo := _out(tower, ea, eb)
	var em := (ea + eb) * 0.5 + eo * 0.4
	signs.append(["MARZYPOL", Vector3(em.x, g + P32_H + 0.6, em.y), Vector3(eo.x, 0.0, eo.y), 0.95, P32_RED])
	for q in low:
		_collide(q)
		pocket_rings.append(q)
	_collide(tower)
	pocket_rings.append(tower)


## How far the lattice stands out of the glass at height h over the ground (0.45 to 1.3 m).
func _p32_proud(h: float) -> float:
	return 0.45 + 0.85 * (0.5 + 0.5 * sin(TAU * h / P32_WAVE + 0.6))


## The diamond lattice over the front a→b: nodes every half-diamond across and up, two families
## of diagonal members between them (the "\" family 6 cm proud of the "/", so their crossings
## don't z-fight), a white band along the top.
func _p32_lattice(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float) -> void:
	var length := a.distance_to(b)
	if length < 4.0:
		return
	var e := (b - a) / length
	var cols := 2 * P32_DIAMONDS
	var hw := length / float(cols)
	var hh := P32_ROW * 0.5
	var rows := floori((y1 - y0 - 0.8) / hh)
	var keep := _mode
	_mode = M_STONE
	for j in rows:
		for i in range(0, cols + 1):
			if (i + j) % 2 != 0:
				continue
			for s: int in [-1, 1]:
				var k := i + s
				if k < 0 or k > cols:
					continue
				var lift := 0.06 if s < 0 else 0.0
				_p32_member(a + e * (i * hw), j * hh, a + e * (k * hw), (j + 1) * hh, e, out, y0, lift)
	# The top band: the lattice's head, over its last row of nodes.
	var top_h := rows * hh
	var p := _p32_proud(top_h) + 0.06
	var ta := a + out * p
	var tb := b + out * p
	_wall(ta, tb, y0 + top_h - 0.5, y1, out, P32_LATTICE)
	_mode = keep


## One member from (p, h0) to (q, h1) on the face (plan points on the glass, heights over y0):
## its front `lift` metres further out, its two sides back to the glass.
func _p32_member(p: Vector2, h0: float, q: Vector2, h1: float, e: Vector2, out: Vector2, y0: float, lift: float) -> void:
	var o3 := Vector3(out.x, 0.0, out.y)
	var e3 := Vector3(e.x, 0.0, e.y)
	var d2 := Vector2((q - p).dot(e), h1 - h0).normalized()
	var w3 := (e3 * -d2.y + Vector3.UP * d2.x) * (P32_MEMBER * 0.5)
	var pp := _p32_proud(h0) + lift
	var pq := _p32_proud(h1) + lift
	var fp := Vector3(p.x, y0 + h0, p.y) + o3 * pp
	var fq := Vector3(q.x, y0 + h1, q.y) + o3 * pq
	var bp := Vector3(p.x, y0 + h0, p.y) + o3 * 0.05
	var bq := Vector3(q.x, y0 + h1, q.y) + o3 * 0.05
	if h0 <= 0.0:
		# A foot on the pavement: no arm under the ground.
		fp.y = y0 - 0.3
		bp.y = y0 - 0.3
	var front := (fq - fp).cross(w3).normalized()
	if front.dot(o3) < 0.0:
		front = -front
	_quad(fp - w3, fq - w3, fq + w3, fp + w3, front, P32_LATTICE)
	for sd: float in [-1.0, 1.0]:
		var n := w3.normalized() * sd
		_quad(fp + w3 * sd, fq + w3 * sd, bq + w3 * sd, bp + w3 * sd, n, P32_LATTICE.darkened(0.08))
const LUCKA_GREY := Color("#62676b")
const LUCKA_ROOF := Color("#c4c6c6")
const LUCKA_BLUE := Color("#1d4b96")
const LUCKA_TOWER_H := 100.0   # the tower's roof (LoD2 97.6 m, OSM 103.3 with the sign)
const LUCKA_GREY_FROM := 83.0  # the dark top storeys (photos: about the top sixth)
## The low east part of the complex (Łucka 15; docs/landmarks/specs/lucka_hall.md): a garden podium, a
## stone annexe with a bowed south front, a south terrace. Frame: u north along the lane wall from
## LUH_O to LUH_N, +v out to the lane (the building lies at v 0 to -14.6).
const LUH_AT := Vector2(-2446.0, 232.0)   # a point only this outline holds
const LUH_O := Vector2(-2431.8, 264.8)
const LUH_N := Vector2(-2449.2, 205.0)
const LUH_STONE := Color("#bdb1a3")   # pale beige-grey rock-faced stone (garden photo)
const LUH_RENDER := Color("#a4a69e")  # podium walls, inferred from the 3D views
const LUH_TRIM := Color("#dedbd3")    # strips, copings, piers (photo)
const LUH_RED := Color("#94625c")     # the bowed front, inferred from the 3D views only
const LUH_PANEL := Color("#4b5058")   # the dark panels of the lane wall, inferred
const LUH_FRAME := Color("#45291f")   # garden window frames (photo)
const LUH_ROOF := Color("#7d7274")    # annexe roof felt
const LUH_LAWN := Color("#5f7a45")
const LUH_PATH := Color("#b2a798")    # path and gravel (photo)
const LUH_SHRUB := Color("#44583c")


func _find_lucka() -> void:
	var outline := _landmark("Łucka City")
	if outline.size() < 3:
		return
	var parts := _parts_in(outline, func(b: Dictionary) -> bool: return float(b["h"]) >= 20.0)
	_add_site("lucka", [outline])
	if not sites.is_empty() and sites[-1]["key"] == "lucka":
		sites[-1]["parts"] = parts
		sites[-1]["ring"] = outline
		sites[-1]["hall"] = _outline_at(LUH_AT)


func _build_lucka(site: Dictionary) -> void:
	_g = _ground_under(site["ring"])
	var g := _g
	var none := Color(0, 0, 0, 0)
	for bld: Dictionary in site["parts"]:
		var q := _pts(bld["p"])
		var h := float(bld["h"])
		if h >= 95.0:
			_prism(q, g - 0.5, g + LUCKA_GREY_FROM, LUCKA_WHITE, none, skin_use(S_PUNCHED, Use.FLAT))
			_prism(q, g + LUCKA_GREY_FROM, g + LUCKA_TOWER_H, LUCKA_GREY, LUCKA_ROOF, skin_use(S_PUNCHED, Use.FLAT), M_STONE)
			_parapet(q, g + LUCKA_TOWER_H, 1.0, LUCKA_GREY.lightened(0.15))
			_lucka_sign(q, g + LUCKA_TOWER_H)
		else:
			_prism(q, g - 0.5, g + h, LUCKA_WHITE, LUCKA_ROOF, skin_use(S_PUNCHED, Use.FLAT), M_STONE)
			_parapet(q, g + h, 1.0, LUCKA_WHITE)
		_collide(q)
		pocket_rings.append(q)
	var hall: PackedVector2Array = site.get("hall", PackedVector2Array())
	if hall.size() >= 3:
		_build_lucka_hall(hall)


## The low east part of Łucka City (spec lucka_hall.md): the garden podium (deck 7.9 m, lawn, path,
## shrubs), the 19 m stone annexe with its bowed south front and the hero garden wall, the south
## terrace. Heights are over the outline's ground. One frame (`kit_front(LUH_O, LUH_N)`) holds every plan
## ring; the other fronts' end points are taken with `_w` before a front changes the frame.
func _build_lucka_hall(ring: PackedVector2Array) -> void:
	var keep_g := _g
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	kit_front(LUH_O, LUH_N)
	var fa := _a
	var deck := g + 7.9
	var podium := kit_ccw(_lpoly([[23.9, 0.0], [62.3, 0.0], [62.3, -11.2], [62.4, -14.6], [47.4, -14.6], [23.9, -14.5]]))
	var bow: Array = [[8.9, -13.2], [8.1, -11.0], [7.6, -8.8], [7.4, -6.6], [7.6, -4.4], [8.1, -2.2], [9.0, 0.0]]
	var annexe_pts: Array = [[9.0, 0.0], [23.9, 0.0], [23.9, -14.5], [22.8, -14.5], [22.8, -13.2]]
	annexe_pts.append_array(bow.slice(0, 6))
	var annexe := kit_ccw(_lpoly(annexe_pts))
	var terrace := kit_ccw(_lpoly([[0.0, 0.0], [9.0, 0.0], [8.9, -13.2], [2.0, -13.2], [2.0, -14.5], [0.1, -14.6]]))
	_prism(podium, g - 1.0, deck, LUH_RENDER, LUH_LAWN, M_STONE, M_STONE)
	_prism(annexe, g - 1.0, g + 19.0, LUH_STONE, LUH_ROOF, M_STONE, M_STONE)
	_prism(terrace, g - 1.0, deck, LUH_RENDER, PAL_ROOF_DARK, M_STONE, M_STONE)
	# the bow's facets, as world end points, before the frame changes
	var facets: Array = []
	for i in 6:
		facets.append([_w(bow[i][0], bow[i][1]), _w(bow[i + 1][0], bow[i + 1][1])])
	var south := -_a
	var porch_at := _w(23.9, -14.5)
	var north_to := _w(23.9, 0.0)
	# --- the lane wall: the podium's strips and dark panels, the annexe's east wall (main frame)
	kit_night("flats_warm")  # Profile: flats_warm (spec lucka_hall.md section 7; no light element rows)
	for c: float in [31.5, 36.4, 43.1, 50.5, 57.6, 62.0]:
		kit_lesenes(c - 0.2, c + 0.2, g, deck, 1, LUH_TRIM, 0.4)
	for bay: Array in [[24.3, 31.1], [36.8, 42.7], [43.5, 50.1], [50.9, 57.2]]:
		kit_panes([(bay[0] + bay[1]) * 0.5], [g + 1.2], bay[1] - bay[0], 6.0, LUH_PANEL, 0.05, false)
	for st: Array in [[0.4, 0.8], [3.0, 0.5], [9.1, 0.5], [14.5, 0.8]]:
		var c: float = 9.0 + st[0]
		kit_lesenes(c - st[1] * 0.5, c + st[1] * 0.5, g, g + 18.6, 1, LUH_TRIM, st[1])
	kit_joints(12.3, 17.8, deck, g + 18.6, 1.1, 0.9, LUH_STONE)
	kit_joints(18.4, 23.1, deck, g + 18.6, 1.1, 0.9, LUH_STONE)
	kit_panes([15.0, 21.0], [g + 11.4], 0.8, 0.9, PAL_GLASS_DARK)
	kit_ledge(12.3, 17.8, g + 14.0, 0.25, LUH_STONE.darkened(0.35), 0.08)  # 0.08, not 0.04: at 0.04 it is coplanar with a joint line
	# --- the main-frame boxes: the garden parapets, the porch, the bow's white pier
	for pr: Array in [[23.9, 62.3, -0.3, 0.0], [0.0, 9.0, -0.3, 0.0], [62.0, 62.3, -14.5, 0.0], [0.0, 0.3, -14.5, 0.0]]:
		_ubox(pr[0], pr[1], pr[2], pr[3], deck, g + 8.7, LUH_TRIM)
	_ubox(23.9, 26.1, -14.5, -12.3, deck, g + 10.3, PAL_GLASS_DARK)
	_ubox(8.7, 9.5, -0.8, 0.12, deck, g + 18.6, LUH_TRIM)
	# the roof: the pale edge and two vents
	kit_ledge_ring(annexe, g + 18.6, 0.45, LUH_TRIM, 0.1)
	for vc: float in [22.2, 19.9]:
		_ubox(vc - 0.45, vc + 0.45, -1.45, -0.55, g + 19.0, g + 20.3, LUH_TRIM)
	# --- the garden: path, gravel, four shrub beds
	_lucka_path([[55.0, -14.5], [54.6, -11.6], [53.8, -9.6], [51.9, -8.1], [48.8, -5.8], [46.1, -3.8], [42.4, -2.0]], 1.4, deck, LUH_PATH)
	_prism(kit_ccw(_lpoly([[54.8, -7.8], [55.9, -5.8], [57.3, -3.3], [55.9, -0.9], [53.3, -1.7], [53.8, -4.4]])),
			deck, deck + 0.05, LUH_PATH, LUH_PATH, M_STONE, M_STONE)
	for bed: Array in [
		[[59.7, -10.8], [59.2, -4.9], [55.9, -6.9], [56.2, -11.0]],
		[[60.2, -2.5], [59.7, -0.5], [57.9, -0.5], [57.8, -2.9]],
		[[52.9, -5.9], [52.3, -3.2], [45.5, -0.7], [47.6, -2.9]],
		[[52.2, -11.1], [50.6, -9.0], [46.6, -6.4], [45.9, -9.5]]]:
		var r0 := kit_ccw(_lpoly(bed))
		var c0 := _centre(r0)
		var r1 := PackedVector2Array()
		for p: Vector2 in r0:
			r1.append(p + (c0 - p).normalized() * 0.4)
		_frustum(r0, deck, r1, deck + 0.8, LUH_SHRUB, LUH_SHRUB)
	# --- the tower's garden door canopy (faces +v)
	kit_front(_w(54.7, -14.6), _w(59.9, -14.6))
	kit_night("flats_warm")
	kit_face(0.03)  # the tower's wall stands on this line: its shade stands 3 cm out, or it z-fights
	kit_canopy(2.6, g + 10.2, 2.6, 2.6, LUH_TRIM, LUCKA_WHITE)
	# --- the annexe's garden wall (hero), facing north
	kit_front(north_to, porch_at)
	kit_night("flats_warm")
	var top := g + 18.6
	kit_lesenes(0.0, 0.8, deck, top, 1, LUH_TRIM, 0.8)
	kit_lesenes(6.3, 7.3, deck, top, 1, LUH_TRIM, 1.0)
	kit_joints(0.9, 6.2, deck, top, 1.1, 0.9, LUH_STONE)
	kit_joints(7.4, 14.4, deck, top, 1.1, 0.9, LUH_STONE)
	for wu: float in [2.4, 4.5, 8.8, 10.9]:
		for sill: float in [8.3, 11.0]:
			kit_casement(wu, g + sill, 1.1, 0.6, LUH_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_panes([10.9], [g + 13.2], 1.2, 0.4, LUH_PANEL, 0.05, false)
	kit_canopy(13.3, g + 10.3, 1.2, 2.4, LUH_TRIM, LUH_STONE)
	# --- the bowed south front: six facets
	for f: Array in facets:
		var a: Vector2 = f[0]
		var b: Vector2 = f[1]
		var w := kit_front_out(a, b, south)
		kit_night("flats_warm")
		kit_panes([w * 0.5], [g + 8.0], w, 4.7, PAL_GLASS_DARK)
		kit_ledge(0.0, w, g + 12.8, 5.7, LUH_RED, 0.1)
		kit_face(0.1)
		kit_ribbon(0.0, w, g + 14.6, 1.8, 1.1, PAL_DARK_STEEL)
		kit_face(0.0)
	_collide(ring)
	pocket_rings.append(ring)
	_g = keep_g


## A strip `width` wide along a polyline of local (u, v) points, a thin slab on the deck: the garden path.
func _lucka_path(pts: Array, width: float, y: float, col: Color) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in pts.size():
		var p := Vector2(pts[i][0], pts[i][1])
		var d := Vector2.ZERO
		if i > 0:
			d += (p - Vector2(pts[i - 1][0], pts[i - 1][1])).normalized()
		if i < pts.size() - 1:
			d += (Vector2(pts[i + 1][0], pts[i + 1][1]) - p).normalized()
		d = d.normalized()
		var n := Vector2(-d.y, d.x) * (width * 0.5)
		left.append(p + n)
		right.append(p - n)
	right.reverse()
	left.append_array(right)
	var q := PackedVector2Array()
	for p: Vector2 in left:
		q.append(_w(p.x, p.y))
	_prism(kit_ccw(q), y, y + 0.06, col, col, M_STONE, M_STONE)


## The roof sign: the tower's long axis by its outline's spread; the board stands across it on
## steel legs, INTERBRUK on both faces (south to Prosta, north to Łucka), a red-and-white lattice
## mast at each end.
func _lucka_sign(q: PackedVector2Array, top: float) -> void:
	var c := _centre(q)
	var sxx := 0.0
	var szz := 0.0
	var sxz := 0.0
	for p in q:
		var d := p - c
		sxx += d.x * d.x
		szz += d.y * d.y
		sxz += d.x * d.y
	var ang := 0.5 * atan2(2.0 * sxz, sxx - szz)
	var long := Vector2(cos(ang), sin(ang))
	var across := Vector2(-long.y, long.x)
	_no_roof = true
	var half := 7.0
	for s: float in [-1.0, 1.0]:
		var leg := c + across * (half - 1.0) * s
		_prism(_square(leg, 0.2), top, top + 1.2, Color("#4a4f54"), Color("#4a4f54"), M_STONE, M_STONE)
	var board := PackedVector2Array([c - across * half - long * 0.3, c + across * half - long * 0.3,
			c + across * half + long * 0.3, c - across * half + long * 0.3])
	_prism(board, top + 1.2, top + 4.4, LUCKA_BLUE, LUCKA_BLUE.lightened(0.1), M_STONE, M_STONE)
	for s: float in [-1.0, 1.0]:
		var face := c + long * (0.3 * s)
		signs.append(["INTERBRUK", Vector3(face.x, top + 1.7, face.y), Vector3(long.x * s, 0.0, long.y * s), 0.95, Color(1.0, 1.0, 1.0)])
		# The masts: red with white bands, as the photos' two lattice masts either side.
		var m := c + across * (half + 2.5) * s
		for k in 4:
			var col := Color("#c8312b") if k % 2 == 0 else Color("#eeeeea")
			_beam(Vector3(m.x, top + k * 3.0, m.y), Vector3(m.x, top + (k + 1) * 3.0, m.y), 0.5, col, false)
	_no_roof = false


## Prosta 28 (finished 2025; spec docs/landmarks/specs/prosta28.md), from F's photos: a green
## glass office tower on Prosta, about 92 m to its crown (OSM still has it at 80 m), standing on a
## double-height base of dark steel columns with silver X braces; a grey stone-clad stack on its
## west end; its top stepping down to the north in terraces planted with trees, under a pale stone
## crown; PROSTO (a tenant's small red logo as a parody) high on the east face; a 41 m green glass
## annex towards Łucka with stepped planted terraces, and 24 m wings.
const P28_BOX := Rect2(-2410.0, 160.0, 65.0, 105.0)
const P28_ANNEX := Color("#4f7c78")
const P28_STONE := Color("#8f8a84")
const P28_CROWN := Color("#c9bca5")
const P28_STEEL := Color("#2c3034")
const P28_BRACE := Color("#c4c8cc")
const P28_LOBBY := Color("#33424a")
const P28_ROOF := Color("#8c9294")
const P28_GREEN := Color("#5f8f45")
const P28_LEAF: Array[Color] = [Color("#6f9a45"), Color("#5f8a3c"), Color("#86a94e")]
const P28_BASE := 13.2       # the X-braced base (OSM's tower part starts there)
const P28_LOW := 82.0        # the north terrace's level (OSM 73.6, scaled to the photos)
const P28_HIGH := 89.0       # the main glass top (OSM 80.2)
const P28_TOP := 93.5        # the stone crown
const P28_STACK := [76.0, 72.0]  # the stone stack's inner and outer steps
const P28_ANNEX_H := 40.6
## The low glass block joined to the tower's west side (spec docs/landmarks/specs/prosta28_piece.md): OSM
## part 12127 (199 m2, under the wings' 300 m2 rule), its centre, and the glass front's end points.
const P28_GATE_AT := Vector2(-2382.9, 258.0)
const P28_GATE_W := Vector2(-2389.8, 266.5)
const P28_GATE_E := Vector2(-2373.7, 261.9)


func _find_prosta28() -> void:
	var zone: Array = []
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() >= 3 and P28_BOX.has_point(_centre(q)) and float(bld["h"]) >= 3.0:
			zone.append(q)
			parts.append(bld)
	_add_site("prosta28", zone)
	if not sites.is_empty() and sites[-1]["key"] == "prosta28":
		sites[-1]["parts"] = parts


func _p28_area(q: PackedVector2Array) -> float:
	var s := 0.0
	for i in q.size():
		s += q[i].cross(q[(i + 1) % q.size()])
	return absf(s) * 0.5


func _build_prosta28(site: Dictionary) -> void:
	var tower := PackedVector2Array()
	var upper := PackedVector2Array()
	var annex := PackedVector2Array()
	var wings: Array[PackedVector2Array] = []
	var gate := PackedVector2Array()
	for bld: Dictionary in site["parts"]:
		var q := _pts(bld["p"])
		var h := float(bld["h"])
		var area := _p28_area(q)
		if _centre(q).distance_to(P28_GATE_AT) < 1.5 and h >= 20.0 and h < 30.0 and area > 150.0:
			gate = q
		elif h >= 70.0 and h < 76.0 and area > 800.0:
			tower = q
		elif h >= 78.0 and float(bld["mh"]) < 75.0 and area > 400.0:
			upper = q
		elif h >= 38.0 and h < 45.0 and area > 800.0:
			annex = q
		elif h >= 20.0 and h < 30.0 and area > 300.0 and bld.get("kind", "") != "roof":
			wings.append(q)
	if tower.size() < 3:
		return
	var g := INF
	for bld: Dictionary in site["parts"]:
		g = minf(g, _ground_under(_pts(bld["p"])))
	_g = g
	var none := Color(0, 0, 0, 0)
	# The tower's frame: u along the Prosta face (its southmost long edge), v into the block.
	var fa := Vector2.ZERO
	var fb := Vector2.ZERO
	var best := -INF
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var score := _out(tower, a, b).y * a.distance_to(b)
		if score > best:
			best = score
			fa = a
			fb = b
	var u := (fb - fa).normalized()
	if u.x < 0.0:
		u = -u
		var t := fa
		fa = fb
		fb = t
	# fa is the face's west end: the stone stack lies west of it.
	var north := -_out(tower, fa, fb)
	var far := 200.0
	var west_half := PackedVector2Array([fa - u * far - north * far, fa - north * far, fa + north * far, fa - u * far + north * far])
	var stack := _largest(Geometry2D.intersect_polygons(tower, west_half))
	var glass := _largest(Geometry2D.clip_polygons(tower, west_half))
	if glass.size() < 3:
		glass = tower
		stack = PackedVector2Array()
	# The base: the lobby's dark glass 1.2 m in, the columns and X braces on the line of the glass above.
	var lobby := _largest(Geometry2D.offset_polygon(tower, -1.2, Geometry2D.JOIN_MITER))
	_prism(lobby, g - 0.5, g + P28_BASE, P28_LOBBY, none, skin_use(S_DARK, Use.LOBBY))
	_p28_base(glass, g)
	# The glass shaft: to the north terrace's level all round, the upper part (OSM's) on to the top.
	var u_ring := _largest(Geometry2D.intersect_polygons(upper, glass)) if upper.size() >= 3 else PackedVector2Array()
	_prism(glass, g + P28_BASE, g + P28_LOW, P28_GLASS, P28_ROOF, skin_use(S_FINS, Use.OFFICE), M_STONE)
	if u_ring.size() >= 3:
		_prism(u_ring, g + P28_LOW, g + P28_HIGH, P28_GLASS, P28_ROOF, skin_use(S_FINS, Use.OFFICE), M_STONE)
		_p28_terrace(glass, u_ring, g + P28_LOW)
		# The stone crown, set back 3 m on the north (a second planted step) and 1.5 m elsewhere.
		var crown := _largest(Geometry2D.offset_polygon(u_ring, -1.5, Geometry2D.JOIN_MITER))
		var keep_south := PackedVector2Array([fa - u * far - north * far, fb + u * far - north * far, fb + u * far + north * 24.0,
				fa - u * far + north * 24.0])
		crown = _largest(Geometry2D.intersect_polygons(crown, keep_south))
		if crown.size() >= 3:
			_prism(crown, g + P28_HIGH, g + P28_TOP, P28_CROWN, P28_ROOF.lightened(0.1), M_STONE, M_STONE)
			_p28_terrace(u_ring, crown, g + P28_HIGH)
	else:
		_prism(glass, g + P28_LOW, g + P28_HIGH, P28_GLASS, P28_ROOF, skin_use(S_FINS, Use.OFFICE), M_STONE)
	_parapet(glass, g + P28_LOW, 1.1, Color("#c9dcdc"))
	# The stone stack on the west end, in two steps (the outer one lower).
	if stack.size() >= 3:
		_prism(stack, g + P28_BASE, g + float(P28_STACK[1]), P28_STONE, P28_ROOF, skin_use(S_PUNCHED, Use.OFFICE), M_STONE)
		var inner := _largest(Geometry2D.intersect_polygons(stack, PackedVector2Array([fa - u * 4.5 - north * far,
				fa - north * far, fa + north * far, fa - u * 4.5 + north * far])))
		if inner.size() >= 3:
			_prism(inner, g + float(P28_STACK[1]), g + float(P28_STACK[0]), P28_STONE, P28_ROOF, skin_use(S_PUNCHED, Use.OFFICE), M_STONE)
	# PROSTO, small and red, high on the east face.
	var ea := Vector2.ZERO
	var eb := Vector2.ZERO
	best = -INF
	for i in glass.size():
		var a := glass[i]
		var b := glass[(i + 1) % glass.size()]
		var score := _out(glass, a, b).x * a.distance_to(b)
		if score > best:
			best = score
			ea = a
			eb = b
	var eo := _out(glass, ea, eb)
	var em := ea.lerp(eb, 0.3)
	signs.append(["PROSTO", Vector3(em.x, g + P28_LOW - 4.0, em.y), Vector3(eo.x, 0.0, eo.y), 0.6, Color(0.92, 0.12, 0.14)])
	# The annex towards Łucka: green glass to 34 m, then two planted steps.
	if annex.size() >= 3:
		var body := _largest(Geometry2D.clip_polygons(annex, tower))
		if body.size() >= 3:
			_prism(body, g - 0.5, g + P28_ANNEX_H - 6.6, P28_ANNEX, P28_GREEN, M_SKIN + float(S_BANDS) / 16.0, M_STONE)
			var step1 := _largest(Geometry2D.offset_polygon(body, -3.5, Geometry2D.JOIN_MITER))
			if step1.size() >= 3:
				_prism(step1, g + P28_ANNEX_H - 6.6, g + P28_ANNEX_H - 3.3, P28_ANNEX, P28_GREEN, M_SKIN + float(S_BANDS) / 16.0, M_STONE)
				_p28_hedge(body, g + P28_ANNEX_H - 6.6)
				var step2 := _largest(Geometry2D.offset_polygon(step1, -3.5, Geometry2D.JOIN_MITER))
				if step2.size() >= 3:
					_prism(step2, g + P28_ANNEX_H - 3.3, g + P28_ANNEX_H, P28_ANNEX, P28_ROOF, M_SKIN + float(S_BANDS) / 16.0, M_STONE)
					_p28_hedge(step1, g + P28_ANNEX_H - 3.3)
					_no_roof = true
					var c := _centre(step2)
					_prism(_square(c, 2.5), g + P28_ANNEX_H, g + P28_ANNEX_H + 2.2, Color("#7a8085"), Color("#868c90"), M_STONE, M_STONE)
					_no_roof = false
			_collide(body)
			pocket_rings.append(body)
	# The 24 m wings: what of them the tower and the annex don't already stand on.
	for w in wings:
		var rest := _largest(Geometry2D.clip_polygons(w, tower))
		if annex.size() >= 3 and rest.size() >= 3:
			rest = _largest(Geometry2D.clip_polygons(rest, annex))
		if rest.size() < 3 or _p28_area(rest) < 60.0:
			continue
		_prism(rest, g - 0.5, g + 24.1, P28_ANNEX.lightened(0.08), P28_GREEN.darkened(0.05), M_SKIN + float(S_BANDS) / 16.0, M_STONE)
		_parapet(rest, g + 24.1, 1.0, Color("#c9dcdc"))
		_collide(rest)
		pocket_rings.append(rest)
	_collide(tower)
	pocket_rings.append(tower)
	if gate.size() >= 3:
		_p28_gate_block(gate)


## The low glass block on Prosta, west of the tower (spec prosta28_piece.md): five office floors of
## glass over an open car gate (west half) and a glazed lobby (east half), a grey fin on its west
## edge. Heights are over the block's own ground (about 1.2 m above the site's `g`). The gate is a
## mapped service road: the fin, lobby and pier are collided one by one, never the whole outline,
## and the ring is not added to `pocket_rings`.
func _p28_gate_block(ring: PackedVector2Array) -> void:
	var keep_g := _g
	_g = _ground_under(ring)
	var gh := _g
	var none := Color(0, 0, 0, 0)
	kit_front(P28_GATE_W, P28_GATE_E)
	kit_night("office_rows")  # Profile: office_rows (spec prosta28_piece.md section 7)
	var upper := kit_ccw(_lpoly([[0.0, 0.0], [16.74, 0.0], [16.74, -10.19], [12.38, -10.19], [12.38, -12.5], [0.0, -12.5]]))
	var fin := kit_ccw(_lpoly([[-0.65, 0.75], [0.0, 0.75], [0.0, -12.5], [-0.65, -12.5]]))
	var lobby := kit_ccw(_lpoly([[8.35, -0.3], [16.74, -0.3], [16.74, -10.19], [12.38, -10.19], [12.38, -12.5], [8.35, -12.5]]))
	var pier := _urect(5.8, 6.6, -2.0, -1.2)
	_prism(upper, gh + 6.8, gh + 26.0, P28_STONE, P28_ROOF, M_STONE, M_STONE)
	_parapet(upper, gh + 26.0, 0.3, PAL_ALUMINIUM)
	_prism(fin, gh - 0.5, gh + 26.8, P28_STONE, P28_ROOF, M_STONE, M_STONE)
	_prism(lobby, gh - 0.5, gh + 6.8, P28_STONE, none, M_STONE, M_STONE)
	_prism(pier, gh - 0.5, gh + 6.8, P28_STONE, none, M_STONE, M_STONE)
	# The gate: a dark ceiling, and a back wall on the east half only (the west half stays open to the lane).
	var y := gh + 6.8
	_quad(_p28_at(0.0, 0.0, y), _p28_at(0.0, -12.5, y), _p28_at(8.35, -12.5, y), _p28_at(8.35, 0.0, y), Vector3.DOWN,
			P28_STONE.darkened(0.45))
	_wall(_w(4.5, -12.3), _w(8.35, -12.3), gh, y, _b, P28_STONE.darkened(0.7))
	# The glass front: a dark field for the mullions and floor lines, twelve panes a floor.
	kit_face(0.0)
	kit_lesenes(0.35, 16.4, gh + 7.15, gh + 25.95, 1, P28_STEEL, 16.05)
	var cols: Array = []
	for k in 12:
		cols.append(1.019 + 1.3375 * k)
	kit_panes(cols, [gh + 7.2], 1.25, 0.65, P28_GLASS, 0.07, false)
	for row: Array in [[7.95, 3.35], [11.5, 3.5], [15.2, 3.45], [18.8, 3.5], [22.5, 3.4]]:
		kit_panes(cols, [gh + float(row[0])], 1.25, float(row[1]), P28_GLASS, 0.07)
	# The lobby front, set 0.3 m back between two grey cheeks.
	for c: Array in [[8.35, 8.7], [16.04, 16.74]]:
		_prism(_urect(c[0], c[1], -0.3, 0.0), gh - 0.5, gh + 6.8, P28_STONE, none, M_STONE, M_STONE)
	kit_face(-0.3)
	kit_lesenes(8.7, 16.04, gh + 0.1, gh + 6.7, 1, P28_STEEL, 7.34)
	var lcols: Array = []
	for k in 6:
		lcols.append(9.312 + 1.223 * k)
	kit_panes(lcols, [gh + 3.4], 1.13, 3.25, P28_LOBBY, 0.07)
	var low: Array = lcols.duplicate()
	low.remove_at(4)
	kit_panes(low, [gh + 0.2], 1.13, 3.1, P28_LOBBY, 0.07)
	kit_casement(14.205, gh + 0.1, 2.45, 0.45, P28_STONE, P28_LOBBY, Bars.NONE, false)
	kit_panes([14.205], [gh + 2.75], 1.13, 0.55, P28_LOBBY, 0.07)
	kit_face(0.0)
	_collide(fin)
	_collide(lobby)
	_collide(pier)
	_g = keep_g


## The frame's local (u, v) at height y as a world point.
func _p28_at(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## The base's frame on the glass shaft's line: dark steel columns about every 4.8 m on the faces
## to the street (south and east), a silver X brace in each bay, a dark beam over them.
func _p28_base(ring: PackedVector2Array, g: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var o := _out(ring, a, b)
		var length := a.distance_to(b)
		if length < 6.0 or (o.y < 0.5 and o.x < 0.5):
			continue
		var n := maxi(1, roundi(length / 4.8))
		var e := (b - a) / length
		for k in n + 1:
			var p := a + e * (length * k / n) + o * 0.05
			_prism(_square(p - o * 0.35, 0.4), g - 0.3, g + P28_BASE, P28_STEEL, Color(0, 0, 0, 0), M_STONE)
			if k == n:
				break
			var p1 := a + e * (length * (k + 1) / n) + o * 0.05
			var lo := g + 0.4
			var hi := g + P28_BASE - 0.8
			_beam(Vector3(p.x, lo, p.y), Vector3(p1.x, hi, p1.y), 0.3, P28_BRACE, false)
			var q0 := p + o * 0.12
			var q1 := p1 + o * 0.12
			_beam(Vector3(q1.x, lo, q1.y), Vector3(q0.x, hi, q0.y), 0.3, P28_BRACE, false)
		_wall(a + o * 0.1, b + o * 0.1, g + P28_BASE - 0.8, g + P28_BASE, o, P28_STEEL)


## A planted terrace on `lower` round the foot of `upper` at y: a glass balustrade on its edge,
## a hedge of planters and a small tree every ~6 m along the open edge.
func _p28_terrace(lower: PackedVector2Array, upper: PackedVector2Array, y: float) -> void:
	_no_roof = true
	_p28_hedge(lower, y)
	var rim := _largest(Geometry2D.offset_polygon(lower, -1.4, Geometry2D.JOIN_MITER))
	if rim.size() < 3:
		_no_roof = false
		return
	var grown := Geometry2D.offset_polygon(upper, 0.8, Geometry2D.JOIN_MITER)
	var block: PackedVector2Array = grown[0] if not grown.is_empty() else upper
	var n := 0
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var length := a.distance_to(b)
		var steps := floori(length / 6.0)
		for k in steps:
			var p := a.lerp(b, (k + 0.5) / steps)
			if Geometry2D.is_point_in_polygon(p, block):
				continue
			var leaf: Color = P28_LEAF[n % P28_LEAF.size()]
			n += 1
			_prism(_square(p, 0.6), y, y + 0.7, Color("#6d6a64"), P28_GREEN, M_STONE, M_STONE)
			_prism(_square(p, 0.08), y + 0.7, y + 2.0, Color("#6b5a48"), Color(0, 0, 0, 0), M_STONE)
			_mode = M_STONE
			_frustum(_circle(p, 0.6, 5), y + 1.6, _circle(p, 1.3, 5), y + 2.6, leaf.darkened(0.1))
			_pyramid(_circle(p, 1.3, 5), y + 2.6, y + 4.0, leaf)
	_no_roof = false


## A low planter hedge just inside a ring's edge at y (the terraces' green line) and a glass rail.
func _p28_hedge(ring: PackedVector2Array, y: float) -> void:
	var keep := _no_roof
	_no_roof = true
	var hedge := _largest(Geometry2D.offset_polygon(ring, -0.5, Geometry2D.JOIN_MITER))
	if hedge.size() >= 3:
		_prism(hedge, y, y + 0.7, P28_GREEN.darkened(0.12), Color(0, 0, 0, 0), M_STONE, M_STONE)
	_no_roof = keep


## The Forest (HRA Architekci, 2022; spec docs/landmarks/specs/forest.md), rebuilt from F's seven
## photos (2026-11-03): a 120 m tower of dark green-black glass in three slabs that step up to
## the east, each topped by a dark crown band, the east slab hung with orange, red and green
## vertical fins and wearing PEPEO ŻUBR (F's parody) in its crown; low wings of glass behind the
## same multicoloured fins, a black-clad top storey set back over a planted ledge, roof gardens
## with corten planters, timber decks and copper-clad stair houses; and between the wings an open
## courtyard of young trees, curved grass steps (an amphitheatre) and a corten pavilion.
## Built from the mapped parts (bake_sectors.py SITE_AREAS has the box).
const FOREST_BOX := Rect2(-3105.0, -2455.0, 185.0, 120.0)
const FOREST_GLASS := Color("#35504a")      # the tower's dark green-black glass
const FOREST_LOW := Color("#55707a")        # the wings' blue-green glass
const FOREST_BLACK := Color("#2b2d2f")      # the black-clad top storeys
const FOREST_CROWN_COL := Color("#2e2925")  # the slabs' crown bands, dark with a brown cast
const FOREST_GREEN := Color("#5d8f45")
const FOREST_CORTEN := Color("#8e4a24")
const FOREST_BANK := Color(1.0, 0.97, 0.9)  # PEPEO ŻUBR in white, as the photos' crown letters
const FOREST_TIMBER := Color("#a98457")
## The fins' colours from the photos, orange most of all, then red, green, mustard and brown.
const FOREST_FINS: Array[Color] = [Color("#e07a2a"), Color("#d0601f"), Color("#e8923a"), Color("#b8322a"),
		Color("#c4452a"), Color("#6f8f3a"), Color("#86a046"), Color("#d9a32b"), Color("#7a4a2a"), Color("#e07a2a")]
## The tower's frame: u along its south face west to east, v north to south (metres from the
## south-west corner). The mapped outline's east end steps out twice (u 44.6, 47.8, 51.5): three
## slabs side by side, split at v -22.2 and -12, their tops stepping 110, 115.5 and 120 m from
## north to south, so the tallest faces Rondo Radosława.
const FOREST_O := Vector2(-2990.2, -2350.9)
const FOREST_U := Vector2(0.99633, 0.08562)
const FOREST_SLABS := [[-40.0, -22.2, 110.0], [-22.2, -12.0, 115.5], [-12.0, 5.0, 120.0]]
const FOREST_CROWN := 6.0   # the dark crown band on each slab
## The low wings' height from F's photos (F, 2026-11-03: "estimate it from the photos"): eight
## storeys, seven of glass over the lobby and the black top one, about 31 m where OSM says 20.8.
## The 27.4 m wing keeps OSM's height: its terrace crowd stands at 27.4 (crowds.gd DECKS).
const FOREST_WING_H := 31.0
## The courtyard, from the mapped paths and grass (clear of both by 1.8 m): the amphitheatre's
## centre (its steps open to the east, to the fountain), the pavilion, the young trees.
const FOREST_AMPH := Vector2(-3051.0, -2403.5)
const FOREST_PAVILION := Vector2(-2973.5, -2398.5)
const FOREST_TREES := [Vector2(-3034.5, -2390.5), Vector2(-2967.5, -2404.5), Vector2(-2992.5, -2392.5), Vector2(-2992.5, -2400.5),
		Vector2(-2997.5, -2405.5), Vector2(-2978.5, -2404.5), Vector2(-3055.5, -2394.5), Vector2(-3026.5, -2392.5),
		Vector2(-2976.5, -2391.5), Vector2(-2998.5, -2395.5), Vector2(-3054.5, -2412.5), Vector2(-2988.5, -2381.5),
		Vector2(-3016.5, -2386.5), Vector2(-3005.5, -2406.5), Vector2(-3040.5, -2397.5), Vector2(-3043.5, -2387.5),
		Vector2(-2985.5, -2404.5), Vector2(-3041.5, -2403.5), Vector2(-3034.5, -2412.5), Vector2(-2965.5, -2395.5),
		Vector2(-3022.5, -2407.5), Vector2(-3026.5, -2385.5), Vector2(-3060.5, -2403.5), Vector2(-3062.5, -2410.5),
		Vector2(-2986.5, -2397.5), Vector2(-3012.5, -2394.5), Vector2(-3012.5, -2400.5), Vector2(-3046.5, -2394.5),
		Vector2(-3005.5, -2388.5), Vector2(-2974.5, -2384.5), Vector2(-3010.5, -2383.5), Vector2(-2980.5, -2380.5),
		Vector2(-2979.5, -2398.5), Vector2(-3045.5, -2411.5), Vector2(-3030.5, -2407.5), Vector2(-2995.5, -2385.5),
		Vector2(-2969.5, -2390.5), Vector2(-2991.5, -2407.5), Vector2(-3019.5, -2392.5), Vector2(-2985.5, -2389.5),
		Vector2(-3018.5, -2400.5), Vector2(-3041.5, -2416.5), Vector2(-3032.5, -2384.5)]
const FOREST_LEAF: Array[Color] = [Color("#6f9a45"), Color("#5f8a3c"), Color("#86a94e"), Color("#7aa048")]
func _find_forest() -> void:
	var zone: Array = []
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() >= 3 and FOREST_BOX.has_point(_centre(q)) and float(bld["h"]) >= 20.0:
			zone.append(q)
			# The U-shaped west wing's centre falls in the courtyard: its hull, so the plain
			# block (or LoD2's) under it goes too (Piano House's pitfall).
			zone.append(Geometry2D.convex_hull(q))
			parts.append(bld)
	_add_site("forest", zone)
	if not sites.is_empty() and sites[-1]["key"] == "forest":
		sites[-1]["parts"] = parts


func _build_forest(site: Dictionary) -> void:
	var parts: Array = site["parts"]
	var tallest := 0.0
	for bld in parts:
		tallest = maxf(tallest, float(bld["h"]))
	_g = INF
	for bld in parts:
		_g = minf(_g, _ground_under(_pts(bld["p"])))
	var g := _g
	for bld in parts:
		var poly := _pts(bld["p"])
		var h := float(bld["h"])
		if h >= tallest - 0.5:
			_forest_tower(poly, g)
		else:
			_forest_wing(poly, g, FOREST_WING_H if h < 25.0 else h, h >= 25.0)
		# The car's walls on the mapped outline, handed to the pocket bridging too.
		_collide(poly)
		pocket_rings.append(poly)
	_forest_courtyard()


## Strip fins: one flat coloured blade every `step` m, `proud` out of each face of `ring` from y0
## to y1, `w` wide, its colour by a hash of where it stands (the photos' irregular rhythm). One
## quad each: from the street the blades read as the facade's colour stripes.
func _forest_fins(ring: PackedVector2Array, y0: float, y1: float, step: float, w: float, proud: float, salt: float) -> void:
	var keep := _mode
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < step:
			continue
		var e := (b - a) / length
		var out := _out(ring, a, b)
		var n := floori(length / step)
		var pad := (length - (n - 1) * step) * 0.5
		for k in n:
			var p := a + e * (pad + k * step) + out * proud
			var hsh := fposmod(sin(p.x * 12.9898 + p.y * 78.233 + salt) * 43758.5453, 1.0)
			var col: Color = FOREST_FINS[int(hsh * FOREST_FINS.size()) % FOREST_FINS.size()]
			_wall(p - e * w * 0.5, p + e * w * 0.5, y0, y1, out, col)
	_mode = keep


## The tower: three slabs of the mapped outline, each glass to its crown band, then the band.
func _forest_tower(poly: PackedVector2Array, g: float) -> void:
	var v := Vector2(-FOREST_U.y, FOREST_U.x)
	for s: Array in FOREST_SLABS:
		var strip := PackedVector2Array([FOREST_O - FOREST_U * 5.0 + v * float(s[0]), FOREST_O + FOREST_U * 60.0 + v * float(s[0]),
				FOREST_O + FOREST_U * 60.0 + v * float(s[1]), FOREST_O - FOREST_U * 5.0 + v * float(s[1])])
		var slab := _largest(Geometry2D.intersect_polygons(poly, strip))
		if slab.size() < 3:
			continue
		var top := g + float(s[2])
		_prism(slab, g, top - FOREST_CROWN, FOREST_GLASS, Color(0, 0, 0, 0), skin_use(S_DARK, Use.OFFICE), M_STONE)
		_prism(slab, top - FOREST_CROWN, top, FOREST_CROWN_COL, FOREST_BLACK.lightened(0.08), M_STONE, M_STONE)
		if float(s[2]) >= 119.0:
			# The south slab: the colour fins on all its faces, then the name in its crown.
			_forest_fins(slab, g + 4.5, top - FOREST_CROWN, 1.25, 0.32, 0.12, 7.0)
			_forest_sign(slab, top)
		else:
			# The lower slabs: a sparser run of fins (the photos' faint colour in the dark glass).
			_forest_fins(slab, g + 4.5, top - FOREST_CROWN, 3.6, 0.26, 0.12, float(s[2]))
		# A roof plant box on each slab (the photos' crown kit), out of the roof grid.
		var c := _centre(slab)
		_no_roof = true
		_prism(_square(c, 2.2), top, top + 2.4, Color("#5b5f60"), Color("#6a6e6f"), M_STONE, M_STONE)
		_no_roof = false
		if float(s[2]) >= 119.0:
			_forest_boat(slab, c, top)


## PEPEO ŻUBR (F, 2026-11-03), F's parody of the tenant's name, in the south slab's crown band:
## big on its long south face (towards Rondo Radosława), smaller on its narrow east end (towards
## Aleja Jana Pawła II), as the photos show it over the narrow face. Placed in the tower's frame
## on the slab's own faces (the outline's steps make a ray from the centre miss them).
func _forest_sign(slab: PackedVector2Array, top: float) -> void:
	var v := Vector2(-FOREST_U.y, FOREST_U.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in slab:
		var l := Vector2((q - FOREST_O).dot(FOREST_U), (q - FOREST_O).dot(v))
		lo = lo.min(l)
		hi = hi.max(l)
	var y := top - FOREST_CROWN + 0.6
	# The south face: centred on the east half, 1.9 (about 23 m of letters).
	var south := FOREST_O + FOREST_U * lerpf(lo.x, hi.x, 0.62) + v * (hi.y + 0.1)
	signs.append(["PEPEO ŻUBR", Vector3(south.x, y, south.y), Vector3(v.x, 0.0, v.y), 1.9, FOREST_BANK])
	# The east end: 0.85 (about 10 m), on the slab's own 12 m end.
	var east := FOREST_O + FOREST_U * (hi.x + 0.1) + v * ((lo.y + hi.y) * 0.5)
	signs.append(["PEPEO ŻUBR", Vector3(east.x, y + 1.2, east.y), Vector3(FOREST_U.x, 0.0, FOREST_U.y), 0.85, FOREST_BANK])


## F's joke (2026-11-06): a cobalt-blue motor bowrider on a cradle on the tallest slab's roof, well
## clear of the crown band that carries PEPEO ŻUBR and of the plant box. Ten metres long, white
## hull with a cobalt sheer and stripe, a swept windshield, bow and stern seats, a sun pad over
## the engine, a chrome rail. Two metres beside the slab's axis and turned 25 degrees, as if it
## were being lifted.
const FOREST_BOAT_BLUE := Color("#0b3d91")
func _forest_boat(slab: PackedVector2Array, c: Vector2, top: float) -> void:
	var none := Color(0, 0, 0, 0)
	var a := Vector2(FOREST_U.x, FOREST_U.y).rotated(deg_to_rad(25.0))
	var b := Vector2(-a.y, a.x)
	var m := c + FOREST_U * 9.0
	var hl := 5.0
	var hb := 1.35
	var hull := PackedVector2Array([m + a * hl, m + a * hl * 0.4 + b * hb * 0.85, m - a * hl * 0.85 + b * hb,
			m - a * hl + b * hb * 0.9, m - a * hl - b * hb * 0.9, m - a * hl * 0.85 - b * hb, m + a * hl * 0.4 - b * hb * 0.85])
	for q in hull:
		if not Geometry2D.is_point_in_polygon(q, slab):
			return
	_no_roof = true
	_mode = M_STONE
	# Cradle: two steel skids and a keel block.
	for sd: float in [-0.9, 0.9]:
		_prism(PackedVector2Array([m - a * 3.6 + b * (sd - 0.12), m + a * 3.2 + b * (sd - 0.12), m + a * 3.2 + b * (sd + 0.12),
				m - a * 3.6 + b * (sd + 0.12)]), top, top + 0.55, Color("#4a4f54"), Color("#4a4f54"), M_STONE, M_STONE)
	var y := top + 0.55
	_prism(hull, y, y + 0.55, FOREST_BOAT_BLUE, none, M_STONE)
	_prism(hull, y + 0.55, y + 1.0, Color("#f4f5f2"), none, M_STONE)
	var sheer := _largest(Geometry2D.offset_polygon(hull, -0.12, Geometry2D.JOIN_MITER))
	if sheer.size() >= 3:
		_prism(sheer, y + 1.0, y + 1.12, FOREST_BOAT_BLUE, Color("#e8dcc0"), M_STONE, M_STONE)
	var d := y + 1.12
	# Bow seat, dash console, stern bench and the engine-cover sun pad.
	_prism(PackedVector2Array([m + a * 3.3 + b * 0.9, m + a * 2.2 + b * 1.0, m + a * 2.2 - b * 1.0, m + a * 3.3 - b * 0.9]),
			d, d + 0.35, Color("#f1efe8"), Color("#f1efe8"), M_STONE, M_STONE)
	_prism(PackedVector2Array([m + a * 1.0 + b * 1.0, m + a * 0.3 + b * 1.0, m + a * 0.3 - b * 1.0, m + a * 1.0 - b * 1.0]),
			d, d + 0.8, Color("#e9e8e2"), Color("#2b2d2f"), M_STONE, M_STONE)
	_prism(PackedVector2Array([m - a * 2.0 + b * 1.15, m - a * 3.0 + b * 1.15, m - a * 3.0 - b * 1.15, m - a * 2.0 - b * 1.15]),
			d, d + 0.4, Color("#f1efe8"), Color("#f1efe8"), M_STONE, M_STONE)
	_prism(PackedVector2Array([m - a * 3.2 + b * 1.2, m - a * 4.3 + b * 1.2, m - a * 4.3 - b * 1.2, m - a * 3.2 - b * 1.2]),
			d, d + 0.45, Color("#0b3d91"), Color("#f1efe8"), M_STONE, M_STONE)
	# Windshield: a tinted glass quad, leaning back.
	var w0 := m + a * 1.1 + b * 0.95
	var w1 := m + a * 1.1 - b * 0.95
	var t0 := m + a * 0.4 + b * 0.95
	var t1 := m + a * 0.4 - b * 0.95
	_mode = M_PAVILION
	_quad(Vector3(w0.x, d + 0.8, w0.y), Vector3(w1.x, d + 0.8, w1.y), Vector3(t1.x, d + 1.5, t1.y), Vector3(t0.x, d + 1.5, t0.y),
			Vector3(a.x, 0.5, a.y).normalized(), Color("#6b8794"))
	_mode = M_STONE
	# Chrome rail round the bow and a flag staff at the stern.
	var bow := m + a * 4.6
	_beam(Vector3(bow.x, d, bow.y), Vector3(bow.x, d + 0.5, bow.y), 0.05, Color("#c9ced2"), false)
	var st := m - a * 4.6
	_beam(Vector3(st.x, d, st.y), Vector3(st.x, d + 1.6, st.y), 0.05, Color("#c9ced2"), false)
	_no_roof = false


## A wing: glass behind the colour fins up to a planted ledge, the black-clad top storey set
## back 1.6 m, and on its roof the garden (or, on the 27.4 m wing, the terrace with its crowd).
func _forest_wing(poly: PackedVector2Array, g: float, h: float, terrace: bool) -> void:
	var glass_top := g + h - 4.0
	_prism(poly, g, glass_top, FOREST_LOW, FOREST_GREEN.darkened(0.1), kit_glass_mode(GlassProfiles.FOREST_WINGS), M_STONE)
	_forest_fins(poly, g + 4.0, glass_top, 1.5, 0.34, 0.12, h)
	var top_ring := _largest(Geometry2D.offset_polygon(poly, -1.6, Geometry2D.JOIN_MITER))
	if top_ring.size() < 3:
		return
	_prism(top_ring, glass_top, g + h, FOREST_BLACK, FOREST_GREEN, M_STONE, M_STONE)
	# The planted ledge's hedge along the glass edge (the photos' green line over the fins).
	_no_roof = true
	var hedge := _largest(Geometry2D.offset_polygon(poly, -0.5, Geometry2D.JOIN_MITER))
	if hedge.size() >= 3:
		# The ledge is a low carpet of sedum and white flowers (the photos), not a hedge.
		_prism(hedge, glass_top, glass_top + 0.25, Color("#8fae6c"), Color("#a9c27f"), M_STONE, M_STONE)
	_no_roof = false
	if terrace:
		_forest_terrace(top_ring, g + h)
	else:
		_forest_garden(top_ring, g + h)


## The roof gardens as they are (F, 2026-11-15, four photos of the public green roof): over the
## black louvred top storey a black railing with corten posts runs round the edge; inside it a
## lawn, a dark paved walk along the railing, long wavy beds of clipped shrub in corten edging
## (silver-green and deep green) with young trees, and corten pavilions with a glass front, a dark
## coping and a gravel roof. The terrace wing adds a grey deck, a white stretch tent, patio
## heaters and high tables. Spec docs/landmarks/specs/forest.md section 4.
const FOREST_LAWN := Color("#6fa04a")
const FOREST_PATH := Color("#5b5e61")
const FOREST_SAGE := Color("#a3b592")
const FOREST_SHRUB := Color("#5f8f43")
const FOREST_GRAVEL := Color("#908c85")
const FOREST_TENT := Color("#f1efe8")
const FOREST_DECK := Color("#756f68")


## The black railing round a roof edge: corten posts every `post` m, a black top rail and a black
## foot, each one flat face towards the street (single quads, the photos' dark band of balusters).
func _forest_rail(ring: PackedVector2Array, y: float, post := 4.0) -> void:
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 1.0:
			continue
		var e := (b - a) / length
		var out := _out(ring, a, b)
		_wall(a, b, y + 1.0, y + 1.1, out, FOREST_BLACK)
		_wall(a, b, y, y + 0.14, out, FOREST_BLACK)
		var n := maxi(1, floori(length / post))
		for k in n + 1:
			var p := a + e * (length * float(k) / float(n))
			_wall(p - e * 0.05, p + e * 0.05, y, y + 1.1, out, FOREST_CORTEN.darkened(0.25))


## Long wavy beds of clipped shrub in corten edging along the edges of `ring` (itself already
## inside the roof by `inset`), 1.7 m wide, a sage and a deep-green one in turn, a young tree
## every ~9 m. `bound` is the roof's inner outline: a bed that would leave it is dropped.
func _forest_beds(ring: PackedVector2Array, bound: PackedVector2Array, y: float, salt: float) -> void:
	var idx := 0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 12.0:
			continue
		var e := (b - a) / length
		var inward := -_out(ring, a, b)
		var pad := 2.5
		var run := length - pad * 2.0
		var n := maxi(3, roundi(run / 4.0))
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for k in n + 1:
			var t := float(k) / float(n)
			var base := a + e * (pad + run * t)
			var amp := 0.9 * sin(t * run / 7.0 + salt + float(i))
			base += inward * amp
			left.append(base + inward * 0.85)
			right.append(base - inward * 0.85)
		right.reverse()
		var bed := left + right
		var ok := true
		for q in bed:
			if not Geometry2D.is_point_in_polygon(q, bound):
				ok = false
				break
		if not ok:
			continue
		var sage := (idx % 2 == 0)
		_prism(bed, y + 0.1, y + 0.6, FOREST_CORTEN, FOREST_CORTEN.darkened(0.2), M_STONE, M_STONE)
		var top := _largest(Geometry2D.offset_polygon(bed, -0.2, Geometry2D.JOIN_MITER))
		if top.size() >= 3:
			_prism(top, y + 0.6, y + 1.3, FOREST_SAGE if sage else FOREST_SHRUB, (FOREST_SAGE if sage else FOREST_SHRUB).lightened(0.12), M_STONE, M_STONE)
		var q := 1
		while q < n:
			if (q + idx) % 2 == 0:
				var t2 := float(q) / float(n)
				var p := a + e * (pad + run * t2) + inward * 0.9 * sin(t2 * run / 7.0 + salt + float(i))
				_mode = M_STONE
				_pyramid(_circle(p, 0.9, 6), y + 1.2, y + 4.0, FOREST_LEAF[(q + idx) % FOREST_LEAF.size()])
			q += 2
		idx += 1


## A corten pavilion, `c` its centre, `d` its long axis: 5.6 x 3.6 m, 3.2 m high, a dark coping
## round a gravel roof and a glass front on one long side (the photos' pavilions).
func _forest_pavilion(c: Vector2, d: Vector2, y: float, bound: PackedVector2Array) -> void:
	var n := Vector2(-d.y, d.x)
	var box := PackedVector2Array([c - d * 2.8 - n * 1.8, c + d * 2.8 - n * 1.8, c + d * 2.8 + n * 1.8, c - d * 2.8 + n * 1.8])
	for q in box:
		if not Geometry2D.is_point_in_polygon(q, bound):
			return
	_prism(box, y + 0.1, y + 3.3, FOREST_CORTEN, FOREST_BLACK, M_STONE, M_STONE)
	var gr := _largest(Geometry2D.offset_polygon(box, -0.4, Geometry2D.JOIN_MITER))
	if gr.size() >= 3:
		_cap(gr, y + 3.36, FOREST_GRAVEL)
	var f0 := c - d * 2.2 + n * 1.84
	var f1 := c + d * 2.2 + n * 1.84
	_mode = M_PAVILION
	_quad(Vector3(f0.x, y + 0.2, f0.y), Vector3(f1.x, y + 0.2, f1.y), Vector3(f1.x, y + 3.0, f1.y), Vector3(f0.x, y + 3.0, f0.y),
			Vector3(n.x, 0.0, n.y), Color("#6b8794"))
	_mode = M_STONE


## The longest edge's direction of a ring (the wing's long axis).
func _forest_axis(ring: PackedVector2Array) -> Vector2:
	var best := 0.0
	var d := Vector2.RIGHT
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) > best:
			best = a.distance_to(b)
			d = (b - a).normalized()
	return d


## The interior pieces of a roof (the ring pulled in `in_m`), the biggest first, at most `most`.
func _forest_pieces(ring: PackedVector2Array, in_m: float, most: int) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = []
	for pc in Geometry2D.offset_polygon(ring, -in_m, Geometry2D.JOIN_MITER):
		if absf(_area(pc)) >= 60.0:
			pieces.append(pc)
	pieces.sort_custom(func(p: PackedVector2Array, q: PackedVector2Array) -> bool: return absf(_area(p)) > absf(_area(q)))
	return pieces.slice(0, most)


## A roof garden on a wing: the lawn, the paved walk along the railing, the wavy corten beds, the
## railing and a corten pavilion in the middle of each wide piece.
func _forest_garden(ring: PackedVector2Array, y: float) -> void:
	var lawn := _largest(Geometry2D.offset_polygon(ring, -0.6, Geometry2D.JOIN_MITER))
	if lawn.size() < 3:
		return
	_no_roof = true
	_mode = M_STONE
	_cap(lawn, y + 0.1, FOREST_LAWN)
	var walk := _largest(Geometry2D.offset_polygon(ring, -1.7, Geometry2D.JOIN_MITER))
	if walk.size() >= 3:
		for i in walk.size():
			var a := walk[i]
			var b := walk[(i + 1) % walk.size()]
			var e := (b - a).normalized()
			var nn := Vector2(-e.y, e.x) * 0.9
			_cap(PackedVector2Array([a - nn, b - nn, b + nn, a + nn]), y + 0.16, FOREST_PATH)
	var beds := _largest(Geometry2D.offset_polygon(ring, -4.2, Geometry2D.JOIN_MITER))
	if beds.size() >= 3:
		_forest_beds(beds, lawn, y, y * 0.37)
	# A second run of beds through the middle of a wide roof (the photos' swirling hedges).
	var mid_beds := _largest(Geometry2D.offset_polygon(ring, -9.5, Geometry2D.JOIN_MITER))
	if mid_beds.size() >= 3:
		_forest_beds(mid_beds, lawn, y, y * 0.61 + 2.0)
	_forest_rail(_largest(Geometry2D.offset_polygon(ring, -0.25, Geometry2D.JOIN_MITER)), y)
	for pc in _forest_pieces(ring, 6.5, 2):
		_forest_pavilion(_centre(pc), _forest_axis(pc), y, lawn)
	_no_roof = false


## The Forest's public roof terrace (F, 2026-11-01; the green roof of the photos, 2026-11-15), on
## the 27 m wing: a grey deck inside the black railing, wavy corten beds along it, a corten
## pavilion with a glass front at the south end, a white stretch tent over high tables and patio
## heaters at the north end, a strip of lawn between. All of it out of the roof grid, so the
## crowd's spots (crowds.gd DECKS `forest_terrace`) still read the block's roof.
func _forest_terrace(poly: PackedVector2Array, y: float) -> void:
	var none := Color(0, 0, 0, 0)
	var rim := _largest(Geometry2D.offset_polygon(poly, -0.5, Geometry2D.JOIN_MITER))
	if rim.size() < 3:
		return
	_no_roof = true
	_mode = M_STONE
	_cap(rim, y + 0.1, FOREST_DECK)
	var beds := _largest(Geometry2D.offset_polygon(poly, -3.4, Geometry2D.JOIN_MITER))
	if beds.size() >= 3:
		_forest_beds(beds, rim, y, 2.1)
	_forest_rail(_largest(Geometry2D.offset_polygon(poly, -0.25, Geometry2D.JOIN_MITER)), y)
	var pieces := _forest_pieces(poly, 6.0, 1)
	if not pieces.is_empty():
		var pc := pieces[0]
		var d := _forest_axis(poly)
		var n := Vector2(-d.y, d.x)
		var lo := INF
		var hi := -INF
		for q in pc:
			lo = minf(lo, q.dot(d))
			hi = maxf(hi, q.dot(d))
		var mid := _centre(pc)
		var mid_s := mid.dot(d)
		# Lawn strip in the middle, between the deck's two ends.
		var lawn := PackedVector2Array([mid - d * 3.0 - n * 40.0, mid + d * 3.0 - n * 40.0, mid + d * 3.0 + n * 40.0, mid - d * 3.0 + n * 40.0])
		var cut := Geometry2D.intersect_polygons(lawn, pc)
		if not cut.is_empty():
			_cap(cut[0], y + 0.16, FOREST_LAWN)
		var ends: Array[float] = [lo + 5.0, hi - 5.0]
		var south := mid + d * (ends[0] - mid_s)
		var north := mid + d * (ends[1] - mid_s)
		# Pavilion (long side across the roof's width) at one end.
		_forest_pavilion(south, n, y, rim)
		# The tent: two peaks over high tables and heaters at the other end.
		for k in 2:
			var tc := north + n * (float(k) * 7.0 - 3.5)
			var sq := PackedVector2Array([tc + (d + n) * 3.5, tc + (d - n) * 3.5, tc - (d + n) * 3.5, tc - (d - n) * 3.5])
			var inside := true
			for q in sq:
				if not Geometry2D.is_point_in_polygon(q, rim):
					inside = false
			if not inside:
				continue
			_mode = M_STONE
			_pyramid(sq, y + 2.7, y + 4.5, FOREST_TENT)
			for q in sq:
				_prism(_circle(q, 0.05, 4), y + 0.1, y + 2.7, Color("#c9cdd0"), none, M_STONE)
			var tp := tc + d * 0.5
			_prism(_circle(tp, 0.35, 6), y + 0.1, y + 1.1, Color("#25272a"), Color("#25272a"), M_STONE, M_STONE)
		# Patio heaters (a pole and a round hood) scattered down the deck.
		for k in 6:
			var hp := mid + d * (lerpf(lo + 4.0, hi - 4.0, float(k) / 5.0) - mid_s) + n * (3.0 if k % 2 == 0 else -3.0)
			if not Geometry2D.is_point_in_polygon(hp, rim):
				continue
			_prism(_circle(hp, 0.05, 4), y + 0.1, y + 2.3, Color("#c9cdd0"), none, M_STONE)
			_prism(_circle(hp, 0.4, 6), y + 2.3, y + 2.4, Color("#d9d3c6"), Color("#d9d3c6"), M_STONE, M_STONE)
	_no_roof = false


## The courtyard between the wings (F's photo from above): the grass amphitheatre, four curved
## steps with timber edges opening east to the paved circle and the fountain, benches on the
## circle, a round corten pavilion with a planted roof, and young trees with slim crowns.
func _forest_courtyard() -> void:
	_no_roof = true
	var ga: float = map.terrain_height(FOREST_AMPH.x, FOREST_AMPH.y)
	_g = ga
	# Steps: arcs from 110 to 250 degrees (the west half; east = 0), each 1.2 m deep, 0.4 m up.
	for i in 4:
		var r0 := 4.0 + i * 1.2
		var r1 := r0 + 1.2
		var band := PackedVector2Array()
		for k in 11:
			band.append(FOREST_AMPH + Vector2.from_angle(deg_to_rad(110.0 + 14.0 * k)) * r1)
		for k in range(10, -1, -1):
			band.append(FOREST_AMPH + Vector2.from_angle(deg_to_rad(110.0 + 14.0 * k)) * r0)
		_prism(band, ga - 0.3, ga + 0.4 * (i + 1), FOREST_TIMBER.darkened(0.1), FOREST_GREEN.lightened(0.04 * i), M_STONE, M_STONE)
		if i == 3:
			_collide(band)
	# Benches on the circle in front, facing the steps.
	for k in 3:
		var p := FOREST_AMPH + Vector2.from_angle(deg_to_rad(160.0 + 20.0 * k)) * 2.2
		var t := Vector2.from_angle(deg_to_rad(250.0 + 20.0 * k))
		var o := Vector2(t.y, -t.x)
		_prism(PackedVector2Array([p - t * 0.9 - o * 0.25, p + t * 0.9 - o * 0.25, p + t * 0.9 + o * 0.25, p - t * 0.9 + o * 0.25]),
				ga, ga + 0.45, Color("#7a5a3a"), FOREST_TIMBER, M_STONE, M_STONE)
	# The pavilion: eight corten sides, a planted roof.
	var gp: float = map.terrain_height(FOREST_PAVILION.x, FOREST_PAVILION.y)
	_g = gp
	var pav := _circle(FOREST_PAVILION, 3.2, 8)
	_prism(pav, gp - 0.3, gp + 3.2, FOREST_CORTEN, FOREST_GREEN, M_STONE, M_STONE)
	_collide(pav)
	# The young trees: a slim trunk, a crown of a widening frustum and a pointed top.
	for i in FOREST_TREES.size():
		var p: Vector2 = FOREST_TREES[i]
		var gt: float = map.terrain_height(p.x, p.y)
		_g = gt
		var hsh := fposmod(sin(p.x * 3.17 + p.y * 7.31) * 43758.5453, 1.0)
		var h := 5.0 + hsh * 2.5
		var r := 1.3 + hsh * 0.6
		var leaf: Color = FOREST_LEAF[i % FOREST_LEAF.size()]
		_prism(_square(p, 0.1), gt - 0.2, gt + h * 0.4, Color("#6b5a48"), Color(0, 0, 0, 0), M_STONE)
		_mode = M_STONE
		_frustum(_circle(p, r * 0.45, 5), gt + h * 0.3, _circle(p, r, 5), gt + h * 0.6, leaf.darkened(0.1))
		_pyramid(_circle(p, r, 5), gt + h * 0.6, gt + h, leaf)
		_collide(_square(p, 0.15))
	_no_roof = false


## Gdański Business Center (Inflancka, by Dworzec Gdański; spec docs/landmarks/specs/gbc.md).
## Version 3, 2026-11-28: every volume read from the 3D view (refs/gbc, the spec's volumes table),
## not from the four mapped outlines, which merge volumes and carry OpenStreetMap height tags only
## (no LoD2 here). What the view shows and this builds:
## - the tower: two glass volumes with flat roofs, a 74 m L and a 54 m west wing with a
##   terracotta roof terrace (no slanted crown: version 2 invented it);
## - the stone house south of it (two volumes of pale sandstone, tall dark windows two floors
##   high between piers, a set-back upper stage, a dark plant box): not a glass block;
## - the four glass bars west and south, all 38 m: pale slab bands and uprights round dark teal
##   glass, a dark top stage set back 2 m, and a lower link with a roof terrace between two bars.
## The volumes are constants in map metres, cut from the mapped corners along the lines the top
## view shows; the mapped parts still give the zone and the car collision.
const GBC_BOX := Rect2(-2175.0, -2520.0, 230.0, 185.0)
const GBC_BLOCK := Color("#3f5f63")    # the bars' glass
const GBC_FRAME := Color("#d5d8d4")    # the bars' pale slab bands and uprights
const GBC_STONE := Color("#d8c3a0")    # the stone house
const GBC_WINDOW := Color("#3a4046")   # its tall dark windows
const GBC_TERRACE := Color("#9a6a58")  # terracotta roof terraces
const GBC_FLOOR := 3.7
const GBC_BAY := 6.0
const GBC_DARK := Color("#3a3d44")
const GBC_ROOF := Color("#9ba1a5")
const GBC_TOWER_TALL: Array[Vector2] = [Vector2(-2026.9, -2478.2), Vector2(-2039.1, -2499.5), Vector2(-2020.4, -2510.0),
	Vector2(-2012.8, -2514.2), Vector2(-2010.3, -2512.4), Vector2(-1992.1, -2498.8), Vector2(-1978.2, -2474.6),
	Vector2(-1999.6, -2462.5), Vector2(-2012.9, -2486.1), Vector2(-2016.9, -2483.9)]
const GBC_TOWER_LOW: Array[Vector2] = [Vector2(-2032.3, -2475.2), Vector2(-2028.5, -2468.5), Vector2(-2043.0, -2460.2),
	Vector2(-2059.1, -2488.3), Vector2(-2039.1, -2499.5), Vector2(-2026.9, -2478.2)]
const GBC_STONE_W: Array[Vector2] = [Vector2(-2010.4, -2453.5), Vector2(-2032.6, -2440.9), Vector2(-2007.8, -2397.2),
	Vector2(-1985.5, -2409.7)]
const GBC_STONE_E: Array[Vector2] = [Vector2(-1965.0, -2452.5), Vector2(-1952.3, -2430.1), Vector2(-1975.0, -2417.4),
	Vector2(-1987.7, -2439.8)]
## The lower joint between the stone house's two volumes, under a terracotta roof.
const GBC_STONE_LINK: Array[Vector2] = [Vector2(-1987.7, -2439.8), Vector2(-1975.0, -2417.4), Vector2(-1986.3, -2411.1),
	Vector2(-1999.0, -2433.2), Vector2(-1996.2, -2434.8)]
const GBC_STONE_LINK_H := 30.0
## The four stone pylons on the plaza by the stone house's west face.
const GBC_PYLONS := Vector2(-2029.0, -2409.5)
const GBC_PYLON_STEP := Vector2(2.4, 1.1)
const GBC_BARS: Array = [
	[Vector2(-2076.7, -2477.7), Vector2(-2064.1, -2455.7), Vector2(-2115.2, -2426.7), Vector2(-2127.9, -2448.7)],
	[Vector2(-2116.9, -2388.8), Vector2(-2139.1, -2376.2), Vector2(-2167.3, -2425.9), Vector2(-2145.1, -2438.3)],
	[Vector2(-2054.8, -2422.9), Vector2(-2042.4, -2400.6), Vector2(-2071.2, -2384.3), Vector2(-2067.8, -2378.2),
		Vector2(-2061.5, -2367.0), Vector2(-2109.3, -2340.2), Vector2(-2121.9, -2362.2), Vector2(-2086.9, -2382.1),
		Vector2(-2088.0, -2384.1), Vector2(-2090.4, -2382.6), Vector2(-2101.3, -2402.0), Vector2(-2079.2, -2414.5),
		Vector2(-2076.9, -2410.6), Vector2(-2072.1, -2413.1)],
]
const GBC_LINK: Array[Vector2] = [Vector2(-2133.5, -2417.9), Vector2(-2117.0, -2427.3), Vector2(-2096.0, -2437.6),
	Vector2(-2089.8, -2433.2), Vector2(-2079.2, -2414.5), Vector2(-2101.3, -2402.0), Vector2(-2103.3, -2405.7),
	Vector2(-2120.7, -2395.9)]
const GBC_TOWER_H := 74.0
const GBC_WING_H := 54.0
const GBC_BAR_H := 38.0      # 31 m of glass floors and a 7 m dark top stage
const GBC_LINK_H := 27.0
const GBC_STONE_H := 36.0    # the stone body; the upper stage ends at 42.5, the plant box at 46.5
func _find_gbc() -> void:
	var zone: Array = []
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() >= 3 and GBC_BOX.has_point(_centre(q)) and float(bld["h"]) >= 25.0:
			zone.append(q)
			parts.append(bld)
	_add_site("gbc", zone)
	if not sites.is_empty() and sites[-1]["key"] == "gbc":
		sites[-1]["parts"] = parts


func _build_gbc(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var parts: Array = site["parts"]
	_g = INF
	for bld in parts:
		_g = minf(_g, _ground_under(_pts(bld["p"])))
		_collide(_pts(bld["p"]))
	var g := _g
	var none := Color(0, 0, 0, 0)
	var tall := PackedVector2Array(GBC_TOWER_TALL)
	var low := PackedVector2Array(GBC_TOWER_LOW)
	# The tower: two glass volumes in a fine grid, flat roofs, a plant box on the tall one and
	# the terracotta terrace on the west wing.
	for vol: Array in [[tall, GBC_TOWER_H, GBC_ROOF], [low, GBC_WING_H, GBC_TERRACE]]:
		var ring: PackedVector2Array = vol[0]
		var top: float = g + float(vol[1])
		_prism(ring, g - 0.4, g + 5.0, GBC_GLASS.lightened(0.15), none, M_PAVILION)
		_prism(ring, g + 5.0, top - 1.2, GBC_GLASS, none, skin_use(S_GRID, Use.OFFICE))
		_prism(ring, top - 1.2, top, GBC_DARK, vol[2], M_STONE, M_STONE)
	for piece: PackedVector2Array in Geometry2D.offset_polygon(tall, -5.0):
		if _area(piece) > 80.0:
			_prism(_simplify(piece, 1.0), g + GBC_TOWER_H, g + GBC_TOWER_H + 3.0, GBC_DARK.lightened(0.2), GBC_ROOF.darkened(0.15), M_STONE, M_STONE)
	_crown_signs(tall, g + GBC_TOWER_H, "AWIWA", Color(0.96, 0.97, 1.0), 3.2, 0.45)
	# The stone house: sandstone, dark windows two floors tall between piers in an uneven
	# rhythm, a terracotta ledge where the upper stage steps back, a dark plant box.
	var stone_w := PackedVector2Array(GBC_STONE_W)
	var stone_e := PackedVector2Array(GBC_STONE_E)
	var stone_link := PackedVector2Array(GBC_STONE_LINK)
	_prism(stone_link, g - 0.4, g + GBC_STONE_LINK_H, GBC_STONE, GBC_TERRACE, M_STONE, M_STONE)
	var link_rows: Array = []
	for k in 4:
		link_rows.append(g + 0.9 + GBC_STONE_H / 5.0 * k)
	_gbc_stone_faces(stone_link, [stone_w, stone_e], link_rows, GBC_STONE_H / 5.0 - 1.1)
	for k in 4:
		_prism(_square(GBC_PYLONS + GBC_PYLON_STEP * k, 0.55), g - 0.4, g + 14.0, GBC_STONE.lightened(0.08), GBC_STONE, M_STONE, M_STONE)
	for ring: PackedVector2Array in [stone_w, stone_e]:
		var other: Array = [stone_link]
		var body := g + GBC_STONE_H
		_prism(ring, g - 0.4, body, GBC_STONE, GBC_TERRACE, M_STONE, M_STONE)
		var rows: Array = []
		for k in 5:
			rows.append(g + 0.9 + GBC_STONE_H / 5.0 * k)
		_gbc_stone_faces(ring, other, rows, GBC_STONE_H / 5.0 - 1.1)
		for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -2.0):
			_prism(piece, body, body + 6.5, GBC_STONE, GBC_ROOF, M_STONE, M_STONE)
			_gbc_stone_faces(piece, [], [body + 0.7], 5.2)
		for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -4.5):
			_prism(piece, body + 6.5, body + 10.5, GBC_DARK, GBC_ROOF.darkened(0.1), M_STONE, M_STONE)
	# The glass bars and their lower link.
	var link := PackedVector2Array(GBC_LINK)
	var vols: Array = [[link, GBC_LINK_H, false]]
	for bar: Array in GBC_BARS:
		vols.append([PackedVector2Array(bar), GBC_BAR_H, true])
	for vol: Array in vols:
		var ring: PackedVector2Array = kit_ccw(vol[0])
		var crowned: bool = vol[2]
		var glass_top := g + float(vol[1]) - (7.0 if crowned else 0.0)
		_prism(ring, g - 0.4, g + 5.0, GBC_BLOCK.lightened(0.2), none, M_PAVILION)
		_prism(ring, g + 5.0, glass_top, GBC_FRAME, GBC_ROOF if crowned else GBC_TERRACE, M_STONE, M_STONE)
		var even: Array = []
		var odd: Array = []
		for k in floori((glass_top - g - 5.2) / GBC_FLOOR):
			(even if k % 2 == 0 else odd).append(g + 5.5 + GBC_FLOOR * k)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var probe := (a + b) * 0.5 + out * 1.0
			var hidden := false
			for other: Array in vols:
				if other[0] != vol[0] and Geometry2D.is_point_in_polygon(probe, other[0]):
					hidden = true
			if hidden:
				continue
			var width := kit_front_out(a, b, out)
			# The uprights do not line up floor to floor: 6 m bays on even floors, 4 m on odd.
			for pair: Array in [[even, GBC_BAY], [odd, 4.0]]:
				var bays := floori((width - 0.6) / float(pair[1]))
				if bays < 1:
					continue
				var step := (width - 0.6) / bays
				var cols: Array = []
				for k in bays:
					cols.append(0.3 + step * (k + 0.5))
				kit_panes(cols, pair[0], step - 0.4, GBC_FLOOR - 0.75, GBC_BLOCK)
		_mode = M_STONE
		if crowned:
			for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -2.0):
				_prism(piece, glass_top, g + float(vol[1]), GBC_DARK, GBC_ROOF, M_STONE, M_STONE)
	_crown_signs(PackedVector2Array(GBC_BARS[2]), g + GBC_BAR_H, "NIELZEN", Color(0.9, 0.96, 1.0), 3.5, 0.3)


## The stone house's windows on every outward face of `ring` (a face against one of `others`
## is inside the building): `kit_pier_windows` at each of `rows`, `h` tall.
func _gbc_stone_faces(ring: PackedVector2Array, others: Array, rows: Array, h: float) -> void:
	var ccw := kit_ccw(ring)
	for i in ccw.size():
		var a := ccw[i]
		var b := ccw[(i + 1) % ccw.size()]
		var out := _out(ccw, a, b)
		var hidden := false
		for other: PackedVector2Array in others:
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out, other):
				hidden = true
		if not hidden:
			kit_pier_windows(kit_front_out(a, b, out), rows, h, GBC_WINDOW)
	_mode = M_STONE


## Rondo Radosława's flag (not in OpenStreetMap; the surface model's 57.8 m column in the
## island's west part): a braced white mast and a white-and-red flag in a light wind.
const FLAG_MAST := Vector2(-2850.0, -2295.0)
const FLAG_HEIGHT := 57.8
const FLAG_W := 11.0
const FLAG_H := 6.9
const FLAG_ARMS: Array[Vector2] = [Vector2(-11.5, -17.2), Vector2(-20.0, 4.7)]
const FLAG_STEEL := Color("#eef0f0")
const FLAG_STONE := Color("#dedcd6")


func _find_flag() -> void:
	_add_site("flaga", [_circle(FLAG_MAST, 2.5, 8)])
	sites[-1]["box"] = sites[-1]["box"].grow(24.0)


func _build_flag(_site: Dictionary) -> void:
	var c := FLAG_MAST
	_g = _ground_under(_circle(c, 1.5, 6))
	var g := _g
	# The monument itself: a white mast at the point of a white V on the grass, with a braced strut
	# from each arm (the 3D view and 2026 street photos).
	_mode = M_STONE
	_frustum(_circle(c, 0.75, 10), g - 0.3, _circle(c, 0.24, 10), g + FLAG_HEIGHT, FLAG_STEEL, FLAG_STEEL)
	_prism(_circle(c, 1.7, 8), g - 0.3, g + 0.9, FLAG_STONE, FLAG_STONE, M_STONE, M_STONE)
	for arm: Vector2 in FLAG_ARMS:
		var along := arm.normalized()
		var side := along.orthogonal()
		var foot: PackedVector2Array = [c - side * 1.5, c + side * 1.5, c + arm + side * 0.9, c + arm - side * 0.9]
		_prism(foot, g - 0.5, g + 0.9, FLAG_STONE, FLAG_STONE.lightened(0.05), M_STONE, M_STONE)
		_collide(foot)
		var toe := c + arm * 0.93
		var low := Vector3(toe.x, g + 0.8, toe.y)
		for lean: float in [-0.7, 0.7]:
			var from := low + Vector3(side.x, 0.0, side.y) * lean
			_beam(from, Vector3(c.x, g + 20.5, c.y), 0.42, FLAG_STEEL)
		_beam(low, Vector3(c.x, g + 8.5, c.y), 0.34, FLAG_STEEL)
		for t: float in [0.3, 0.52, 0.74]:
			var up := low.lerp(Vector3(c.x, g + 20.5, c.y), t)
			_beam(up, low.lerp(Vector3(c.x, g + 8.5, c.y), t), 0.24, FLAG_STEEL)
			_beam(low.lerp(Vector3(c.x, g + 8.5, c.y), t), Vector3(up.x, g + 0.8, up.z), 0.2, FLAG_STEEL)
	# The flag flies east from the mast in folds: strips across, each turned a little.
	var top := g + FLAG_HEIGHT - 0.6
	var strips := 8
	for k in strips:
		var x0 := 0.25 + FLAG_W * k / strips
		var x1 := 0.25 + FLAG_W * (k + 1) / strips
		var z0 := sin(k * 1.1) * 0.7 * k / strips
		var z1 := sin((k + 1) * 1.1) * 0.7 * (k + 1) / strips
		var a := Vector2(c.x + x0, c.y + z0)
		var b := Vector2(c.x + x1, c.y + z1)
		var droop0 := 0.35 * k / strips
		var droop1 := 0.35 * (k + 1) / strips
		var n := Vector3(-(b - a).y, 0.0, (b - a).x).normalized()
		for side: Vector3 in [n, -n]:
			_quad(Vector3(a.x, top - FLAG_H * 0.5 - droop0, a.y), Vector3(b.x, top - FLAG_H * 0.5 - droop1, b.y),
					Vector3(b.x, top - droop1, b.y), Vector3(a.x, top - droop0, a.y), side, Color("#f4f4f2"))
			_quad(Vector3(a.x, top - FLAG_H - droop0, a.y), Vector3(b.x, top - FLAG_H - droop1, b.y),
					Vector3(b.x, top - FLAG_H * 0.5 - droop1, b.y), Vector3(a.x, top - FLAG_H * 0.5 - droop0, a.y), side, Color("#d4213d"))
	_collide(_circle(c, 1.7, 8))


# --- Novotel Warszawa Centrum (the 1974 Forum hotel) --------------------------------------------

## F's five photos (2026-11-07: by day from the rondo, the entrance, three at night) over the mapped
## outlines (centrum.json: the tower part and the podium) and the LoD2 heights (the map pack: the
## podium's roof 8.8 m, the shaft's 92.2 m, the sign's frame to about 100 m). A white tiled slab
## 55.8 x 15.6 m, its long faces in nine 6.2 m bays of paired small windows (S_TILE's cool
## variant) with a blank strip in the middle (the lift core), its narrow ends blank round a
## projecting core bay that carries the name in blue neon, letter over letter, an orange rule and
## the chain's line under it (parodies: NOWOTEL, ACORN HOTELS); the top storey's blue glass band
## at the north end; on the roof a dark plant room and two white light boxes, one over each long
## face, with the name and the chain's line. Under it the two-storey glazed podium out to
## Marszałkowska with its canopies and lit fascia, and on the east face the entrance: a long
## cream canopy, the bowed two-step bay over the revolving door, the blue board with the name,
## a stone pier and two box planters. Local frame: u along the shaft (north, Al. Jerozolimskie,
## to south), v out of the east face; the shaft's centre is the origin.
const NV_O := Vector2(-726.0028, 509.8392)
const NV_A := Vector2(0.3328, 0.94292)
const NV_HU := 27.9          # the long faces' half length: nine bays of 6.2 m
const NV_HV := 7.8           # the shaft's half depth
const NV_PODIUM := 8.8       # LoD2: the podium's roof over the pavement
const NV_ROOF := 92.2        # LoD2: the shaft's roof (31 floors of 2.95 m from the pavement, no row cut)
const NV_DOOR := 9.0         # the entrance's middle along the east face (u)
const NV_WALL := Color("#d9dcdf")    # cool: S_TILE draws the punched windows
const NV_BLANK := Color("#dcdcdc")   # neutral: the same tiles, no windows
const NV_COPING := Color("#e9e9e6")
const NV_GLASS := Color("#5b6a73")
const NV_FASCIA := Color("#d6d4cd")
const NV_ROOF_COL := Color("#6b6e70")
const NV_PLANT := Color("#4e5357")
const NV_BOX := Color("#eef0f1")
const NV_CREAM := Color("#e4dccb")
const NV_BOARD := Color("#1d3a80")
const NV_STONE := Color("#cdbd9f")
const NV_TOP_BAND := Color("#3d6eae")
const NV_GLOW := Color("#f1e3c4")
## The shaft's plan: the slab with a core bay on each narrow end, its corners cut (the tower part).
const NV_SHAFT := [Vector2(-27.9, -7.8), Vector2(27.9, -7.8), Vector2(27.9, -6.6), Vector2(31.0, -4.3), Vector2(31.0, 4.3),
		Vector2(27.9, 6.6), Vector2(27.9, 7.8), Vector2(-27.9, 7.8), Vector2(-27.9, 6.6), Vector2(-31.0, 4.3), Vector2(-31.0, -4.3),
		Vector2(-27.9, -6.6)]
## The podium's plan (the mapped part, straightened), round the shaft's foot.
const NV_PODIUM_RING := [Vector2(-38.0, -35.1), Vector2(-38.0, -5.3), Vector2(-39.2, -5.3), Vector2(-39.2, 10.3),
		Vector2(-30.3, 10.3), Vector2(-30.3, 9.0), Vector2(-2.8, 9.0), Vector2(-2.8, 7.8), Vector2(26.2, 7.8), Vector2(26.2, 7.2),
		Vector2(31.0, 7.2), Vector2(31.0, -6.0), Vector2(30.0, -8.0), Vector2(30.0, -50.6), Vector2(-10.5, -50.4),
		Vector2(-10.5, -47.5), Vector2(-24.8, -47.9)]


func _nv_ring(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(_w(q.x, q.y))
	return out


func _build_novotel(zone: PackedVector2Array) -> void:
	_o = NV_O
	_a = NV_A
	_b = Vector2(_a.y, -_a.x)   # out of the east face
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var skin := skin_use(S_TILE, Use.HOTEL)
	var y0 := g + NV_PODIUM
	var top := g + NV_ROOF
	# The shaft: the long faces in three pieces (windows, the core's blank 6.2 m strip, windows),
	# their run counted from the north corner so the bays line up; every other edge blank.
	var shaft := _nv_ring(NV_SHAFT)
	_mode = skin
	for side: float in [-1.0, 1.0]:
		var v := NV_HV * side
		for piece: Vector3 in [Vector3(-NV_HU, -3.1, 1.0), Vector3(-3.1, 3.1, 0.0), Vector3(3.1, NV_HU, 1.0)]:
			_wall(_w(piece.x, v), _w(piece.y, v), y0, top, _b * side, NV_WALL if piece.z > 0.5 else NV_BLANK, piece.x + NV_HU)
	_prism(shaft, y0, top, NV_BLANK, none, skin, M_STONE)
	# The top storey's blue glass band over the north end's three bays (lit cool at night), and
	# the pale coping round the roof.
	for side: float in [-1.0, 1.0]:
		var v := (NV_HV + 0.08) * side
		_mode = M_PAVILION + 0.5
		_wall(_w(-NV_HU + 0.6, v), _w(-9.3, v), top - 2.85, top - 1.55, _b * side, NV_TOP_BAND)
	_mode = M_STONE
	var coping := Geometry2D.offset_polygon(shaft, 0.12, Geometry2D.JOIN_MITER)
	if coping.size() == 1:
		_prism(coping[0], top - 0.3, top + 0.35, NV_COPING, NV_ROOF_COL, M_STONE, M_STONE)
	# The roof: the dark plant room, a lift head, the two light boxes with the name.
	_lbox(0.0, 0.0, 12.0, 4.4, top + 0.35, top + 4.6, NV_PLANT, M_STONE, NV_PLANT.darkened(0.1))
	_lbox(-17.0, 1.5, 2.6, 2.2, top + 0.35, top + 3.2, NV_PLANT, M_STONE, NV_PLANT.darkened(0.1))
	for side: float in [-1.0, 1.0]:
		var vf := (NV_HV - 0.7) * side
		_lbox(0.0, vf - 0.18 * side, 13.0, 0.18, top + 0.35, top + 8.4, NV_BOX, M_STONE, NV_BOX.darkened(0.08))
		var n := _b * side
		var n3 := Vector3(n.x, 0.0, n.y)
		var right := Vector2(n.y, -n.x)   # the way the text reads from outside
		var c := _w(0.0, vf)
		var k := 22.0 / Neon.length_of("NOWOTEL")
		signs.append(["NOWOTEL", Vector3(c.x, top + 2.6, c.y), n3, k, VSIGN_BLUE])
		var small := 0.62
		for w: Array in [["ACORN", -3.0], ["HOTELS", 2.9]]:
			var p: Vector2 = c + right * float(w[1])
			signs.append([w[0], Vector3(p.x, top + 0.9, p.y), n3, small, VSIGN_BLUE])
	# The name down each narrow end's core bay, letter over letter from two floors under the roof;
	# the orange rule and the chain's line under it (F's night photos).
	for end: float in [-1.0, 1.0]:
		var n := _a * end
		var n3 := Vector3(n.x, 0.0, n.y)
		var c := _w(31.0 * end, 0.0)
		var kv := 2.5
		var step := Neon.ROW_H * Neon.PIXEL * kv
		var y := top - 3.0
		for letter in "NOWOTEL":
			y -= step
			signs.append([letter, Vector3(c.x, y, c.y), n3, kv, VSIGN_BLUE])
		signs.append(["--", Vector3(c.x, y - 1.3, c.y), n3, 1.1, Color(1.0, 0.35, 0.15)])
		signs.append(["ACORN", Vector3(c.x, y - 3.6, c.y), n3, 0.85, VSIGN_BLUE])
		signs.append(["HOTELS", Vector3(c.x, y - 5.6, c.y), n3, 0.62, VSIGN_BLUE])
	# The podium: two glazed storeys under a pale fascia with a lit strip, its roof and plant.
	var podium := _nv_ring(NV_PODIUM_RING)
	_prism(podium, g - 0.6, y0, NV_GLASS, none, M_GLASS, M_STONE)
	var wide := Geometry2D.offset_polygon(podium, 0.2, Geometry2D.JOIN_MITER)
	if wide.size() == 1:
		_prism(wide[0], y0 - 1.1, y0 + 0.5, NV_FASCIA, NV_ROOF_COL, M_STONE, M_STONE)
		var lit := Geometry2D.offset_polygon(podium, 0.27, Geometry2D.JOIN_MITER)
		if lit.size() == 1:
			_prism(lit[0], y0 - 1.3, y0 - 1.15, NV_GLOW, none, M_LAMP)
	_mode = M_STONE
	for box: Rect2 in [Rect2(-5.9, -16.9, 14.4, 2.2), Rect2(-17.6, -22.7, 4.7, 6.9), Rect2(-31.0, -28.0, 5.0, 4.0),
			Rect2(-26.0, -41.0, 4.0, 4.0), Rect2(10.0, -42.0, 4.5, 3.5), Rect2(15.5, -12.5, 4.0, 3.5)]:
		_prism(_lrect(box), y0 + 0.5, y0 + 2.4, NV_PLANT.lightened(0.2), NV_PLANT, M_STONE, M_STONE)
	# The canopies along Marszałkowska, Al. Jerozolimskie and the south side (1.3 m, the mapped
	# roofs), and the long cream one down the east face, broken by the entrance's.
	for r: Rect2 in [Rect2(-10.5, -51.9, 40.5, 1.3), Rect2(-39.9, -35.0, 0.7, 29.7), Rect2(30.0, -50.6, 1.0, 42.6)]:
		_prism(_lrect(r), g + 4.2, g + 4.6, NV_CREAM, NV_FASCIA, M_STONE, M_STONE)
	for span: Vector2 in [Vector2(-30.3, NV_DOOR - 7.6), Vector2(NV_DOOR + 7.6, 31.0)]:
		_prism(_lrect(Rect2(span.x, NV_HV, span.y - span.x, 10.3 - NV_HV)), g + 3.9, g + 4.25, NV_CREAM, NV_FASCIA, M_STONE, M_STONE)
	# The entrance: the stone pier on its north side, the revolving door, the bowed bay over it in
	# two cream steps, the flat canopy and the blue board with the name in white, two planters.
	var fv := NV_HV
	_lbox(NV_DOOR - 6.3, fv + 0.55, 1.5, 0.55, g - 0.3, g + 4.6, NV_STONE, M_STONE, NV_STONE.darkened(0.08))
	var door := _w(NV_DOOR, fv + 0.9)
	_prism(_circle(door, 1.6, 10), g - 0.2, g + 3.0, Color("#8ea2ad"), NV_CREAM, M_PAVILION, M_STONE)
	var arcs: Array = [[Vector2(4.6, 2.9), 3.0, 3.75], [Vector2(5.8, 3.9), 3.75, 4.55]]
	for arc: Array in arcs:
		var r: Vector2 = arc[0]
		var bay := PackedVector2Array()
		for i in 9:
			var t := PI * float(i) / 8.0
			bay.append(_w(NV_DOOR + r.x * cos(t), fv + 0.05 + r.y * sin(t)))
		_prism(bay, g + float(arc[1]), g + float(arc[2]), NV_CREAM, NV_CREAM.darkened(0.04), M_STONE, M_STONE)
	_lbox(NV_DOOR, fv + 2.6, 7.6, 2.6, g + 4.55, g + 4.95, NV_CREAM, M_STONE, NV_FASCIA)
	_lbox(NV_DOOR, fv + 5.05, 7.6, 0.15, g + 4.75, g + 7.0, NV_BOARD, M_STONE, NV_BOARD.darkened(0.1))
	var bp := _w(NV_DOOR, fv + 5.2)
	var bk := 6.4 / Neon.length_of("NOWOTEL")
	signs.append(["NOWOTEL", Vector3(bp.x, g + 5.25, bp.y), Vector3(_b.x, 0.0, _b.y), bk, Color(0.96, 0.97, 1.0)])
	for u: float in [NV_DOOR - 4.2, NV_DOOR + 4.2]:
		_lbox(u, fv + 2.4, 0.5, 0.5, g - 0.2, g + 0.8, Color("#c3c4c2"), M_STONE, Color("#c3c4c2"))
		_lbox(u, fv + 2.4, 0.42, 0.42, g + 0.8, g + 1.55, Color("#3f5a34"), M_STONE, Color("#4b6a3c"))
	_nv_rondo_front(g)
	_nv_slant_band(g, y0)
	_mode = M_STONE
	_collide(_simplify(zone, 0.3))


## The podium's upper storey leans out (F 2026-12-01, the Google 3D view: "it has some angle"): along
## Marszałkowska, the corner cut to the rondo and the Jerozolimskie side, a band from the ground
## floor's head (4.2 m) up to the fascia, its top 1.3 m out, in pale horizontal cladding stripes;
## the glazed ground floor stays back under it.
const NV_SLANT := Color("#c9cbc7")
const NV_SLANT_DARK := Color("#b9bcb8")
func _nv_slant_band(g: float, top: float) -> void:
	var faces := [[Vector2(-38.0, -5.3), Vector2(-38.0, -35.1)], [Vector2(-38.0, -35.1), Vector2(-24.8, -47.9)],
			[Vector2(-24.8, -47.9), Vector2(-10.5, -47.5)], [Vector2(-10.5, -50.4), Vector2(29.8, -50.6)]]
	var y_lo := g + 5.6   # the glass takes most of the storey (F's Street View, 2026-12-01)
	var y_hi := top - 1.1
	var lean := 0.8
	var rows := 3
	for f: Array in faces:
		var a: Vector2 = _w(f[0].x, f[0].y)
		var b: Vector2 = _w(f[1].x, f[1].y)
		var along := (b - a).normalized()
		var out := Vector2(along.y, -along.x)
		# Outward: away from the shaft's centre (the frame's origin).
		if out.dot((a + b) * 0.5 - NV_O) < 0.0:
			out = -out
		var n := Vector3(out.x, lean / (y_hi - y_lo), out.y).normalized()
		for r in rows:
			var t0 := float(r) / float(rows)
			var t1 := float(r + 1) / float(rows)
			var ya := lerpf(y_lo, y_hi, t0)
			var yb := lerpf(y_lo, y_hi, t1)
			var oa := out * (0.25 + lean * t0)
			var ob := out * (0.25 + lean * t1)
			var col: Color = NV_SLANT if r % 2 == 0 else NV_SLANT_DARK
			_quad(Vector3(a.x + oa.x, ya, a.y + oa.y), Vector3(b.x + oa.x, ya, b.y + oa.y),
					Vector3(b.x + ob.x, yb, b.y + ob.y), Vector3(a.x + ob.x, yb, a.y + ob.y), n, col)
			_quad(Vector3(a.x + ob.x, yb, a.y + ob.y), Vector3(b.x + ob.x, yb, b.y + ob.y),
					Vector3(b.x + oa.x, ya, b.y + oa.y), Vector3(a.x + oa.x, ya, a.y + oa.y), -n, col)
		# The underside, from the wall to the band's foot.
		var foot := out * 0.25
		_quad(Vector3(a.x, y_lo, a.y), Vector3(b.x, y_lo, b.y), Vector3(b.x + foot.x, y_lo, b.y + foot.y),
				Vector3(a.x + foot.x, y_lo, a.y + foot.y), Vector3.DOWN, NV_SLANT_DARK.darkened(0.2))


## The podium's front onto Rondo Dmowskiego (F's two Street Views, 2026-12-01: "adjust the Novotel's
## first floor"): not a dark band but the real glazed shopfront, pale aluminium mullions every
## 2.5 m and a transom, backlit poster cases and the ATM in the ground floor, and at its east end
## the hotel's rondo entrance: a glass vestibule under a white canopy with a rounded front, the
## name in big blue letters standing on it, and the round advertising column beside it. Local
## frame as _build_novotel's: the face is u = -38.0 (v -35.1 to -5.3) and u = -39.2 (v -5.3 to
## 10.3), out of it is -u.
const NV_ALU := Color("#c9ced2")
const NV_SHOP := Color("#6f9a8c")   # green-tinted glass (F's Street View, Apr 2026)
const NV_POSTER := [Color("#e0b44a"), Color("#c2463c"), Color("#3e6fb0"), Color("#7a4a9a")]
const NV_BLUE := Color(0.18, 0.32, 0.92)
func _nv_rondo_front(g: float) -> void:
	_mode = M_STONE
	# Lighter shop glass a hand in front of the dark podium glazing, both storeys.
	for f: Vector3 in [Vector3(-38.0, -34.9, -5.5), Vector3(-39.2, -5.1, 1.0)]:
		_prism(_lrect(Rect2(f.x - 0.12, f.y, 0.1, f.z - f.y)), g - 0.1, g + 5.5, NV_SHOP, NV_SHOP, M_PAVILION, M_STONE)
		# Mullions every 2.5 m and the transom between the storeys.
		var v := f.y
		while v <= f.z + 0.01:
			_prism(_lrect(Rect2(f.x - 0.3, v - 0.07, 0.3, 0.14)), g - 0.1, g + 5.6, NV_ALU, NV_ALU, M_STONE, M_STONE)
			v += 2.5
		_prism(_lrect(Rect2(f.x - 0.3, f.y, 0.3, f.z - f.y)), g + 3.6, g + 3.9, NV_ALU, NV_ALU, M_STONE, M_STONE)
	# Backlit poster cases behind the glass and the ATM by the entrance.
	for i in 4:
		var pv := -31.0 + 6.2 * float(i)
		_prism(_lrect(Rect2(-38.35, pv, 0.1, 1.8)), g + 0.4, g + 2.9, NV_POSTER[i], NV_POSTER[i], M_LAMP, M_STONE)
	_prism(_lrect(Rect2(-39.9, -8.4, 0.7, 1.0)), g - 0.1, g + 2.1, Color("#3b3f44"), Color("#2a2d31"), M_STONE, M_STONE)
	_prism(_lrect(Rect2(-40.0, -8.2, 0.12, 0.6)), g + 1.2, g + 1.6, Color("#9ec8e8"), Color("#9ec8e8"), M_LAMP, M_STONE)
	# The vestibule: a glass box out from the face under the canopy.
	_prism(_lrect(Rect2(-42.0, 2.0, 2.8, 6.0)), g - 0.1, g + 3.3, Color("#9fb4bb"), NV_CREAM, M_PAVILION, M_STONE)
	# The canopy: a white slab with a rounded front, 4.6 m out, 11 m wide.
	var can := PackedVector2Array()
	can.append(_w(-39.2, -0.5))
	for i in 13:
		var t := PI * float(i) / 12.0
		can.append(_w(-41.0 - 2.8 * sin(t), 5.0 - 5.5 * cos(t)))
	can.append(_w(-39.2, 10.5))
	if Geometry2D.is_polygon_clockwise(can):
		can.reverse()
	_prism(can, g + 3.6, g + 4.25, Color("#f2f2ef"), Color("#e6e6e2"), M_STONE, M_STONE)
	# The name stands on the canopy's front in big blue letters, facing the rondo.
	var np := _w(-43.2, 5.0)
	var nk := 9.0 / Neon.length_of("NOWOTEL")
	signs.append(["NOWOTEL", Vector3(np.x, g + 4.35, np.y), Vector3(-_a.x, 0.0, -_a.y), nk, NV_BLUE])
	# The round advertising column on the east side of the entrance.
	var cp := _w(-41.5, 12.0)
	_prism(_circle(cp, 0.75, 12), g - 0.1, g + 3.4, Color("#e5b24a"), Color("#4a4f55"), M_STONE, M_STONE)
	_prism(_circle(cp, 0.85, 12), g + 3.4, g + 3.7, Color("#4a4f55"), Color("#4a4f55"), M_STONE, M_STONE)
	# Low granite planters along the front, as in the street views.
	for pv: float in [-28.0, -20.0, -12.0]:
		_lbox(-41.2, pv, 0.6, 1.6, g - 0.1, g + 0.55, Color("#b8b6b0"), M_STONE, Color("#4f6b3c"))


# --- Cosmopolitan (Twarda 2/4; F's photos, 2026-11-08) ---------------------------------------

## Helmut Jahn's 160 m tower (2014) on Twarda, rebuilt from F's photos (refs/cosmopolitan, report
## docs/landmarks/photo-reports/cosmopolitan.md): a square shaft of dark blue-black glass in a fine
## storey grid with bronze fins at its corners; the north-west strip of it overhangs the street
## from 44 m up, and the overhang's underside is cherry red (the tower's signature, photos 2 and 4);
## under and beside it a glass podium of four storeys with a terrace roof, a long glass canopy over
## the east wing's forecourt, and a glass box set back on the overhang's corner; the top three storeys
## are an open louvred screen over the glass, with plant and a small crane on the roof.
## The plan is OpenStreetMap's: the shaft (3968), the overhanging strip (5563, 44-160 m) and the
## podium (outline and the east wing).
const CS_SHAFT := [Vector2(-1537.4, -144.5), Vector2(-1548.1, -175.5), Vector2(-1523.5, -183.9), Vector2(-1512.8, -152.8)]
## The strip that hangs out over the street, 44 m up.
const CS_STRIP := [Vector2(-1512.8, -152.8), Vector2(-1511.1, -148.2), Vector2(-1508.8, -141.2),
		Vector2(-1533.4, -132.9), Vector2(-1533.7, -134.0), Vector2(-1537.4, -144.5)]
const CS_PODIUM := 17.5     ## the podium's roof (4 storeys, OSM)
const CS_SOFFIT := 44.0     ## the overhang's red underside (OSM)
const CS_TOP := 160.0
const CS_CROWN := 13.5      ## the louvred top storeys
const CS_GLASS := Color("#3c566e")      ## dark blue-black float glass (photos 1, 2, 4)
const CS_FIN := Color("#8d7a58")        ## the bronze corner fins (photo 2, 4)
const CS_RED := Color("#c8102e")        ## the overhang's soffit: flat bright red, lit at night (F-IMG_7537, 7538)
const CS_PODIUM_GLASS := Color("#6f8d89")  ## the podium's green-grey glass, dark mullions (photos 2, 4)
const CS_LOUVRE := Color("#58564f")     ## the crown's louvres (photo 3)
const CS_CANOPY := Color("#a9c4c4")     ## the canopy's pale glass (photo 2)


func _build_cosmopolitan(zone: PackedVector2Array, spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var bands := skin_use(S_BANDS, Use.RETAIL)
	var dark := skin_use(S_DARK, Use.SERVICE)
	var frame := M_SKIN + float(S_FRAME) / 16.0
	var ribbon := skin_use(S_RIBBON, Use.SERVICE)
	var shaft := _ic_ring(CS_SHAFT)
	var strip := _ic_ring(CS_STRIP)
	# The podium: the whole mapped plot and the east wing, four glass storeys in bands, a pale terrace roof.
	_prism(zone, g - 0.4, g + CS_PODIUM, CS_PODIUM_GLASS, Color("#b6bbb9"), bands, M_STONE)
	_collide(zone)
	# The podium roof's glass parapet, 1.1 m (F-IMG_7537).
	for i in zone.size():
		var pa := zone[i]
		var pb := zone[(i + 1) % zone.size()]
		if pa.distance_to(pb) > 2.0:
			_wall(pa, pb, g + CS_PODIUM, g + CS_PODIUM + 1.1, _out(zone, pa, pb), CS_CANOPY)
	# The glass box on the terrace under the overhang, set back from the podium's edge.
	var box := Geometry2D.offset_polygon(strip, -1.4)
	if box.size() == 1:
		_prism(box[0], g + CS_PODIUM, g + CS_PODIUM + 5.0, Color("#7e9a98"), Color("#b6bbb9"), M_PAVILION + 0.5, M_STONE)
	# The shaft over the podium and the strip over the street, one glass skin; the strip's red soffit.
	var curtain := kit_glass_mode(GlassProfiles.COSMOPOLITAN_SHAFT)
	_prism(shaft, g + CS_PODIUM, g + CS_TOP - CS_CROWN, CS_GLASS, none, curtain, M_STONE)
	# The strip's first corner is the shaft's fourth. Continue the exterior run there.
	var strip_run := 0.0
	for i in range(1, shaft.size()):
		strip_run += shaft[i - 1].distance_to(shaft[i])
	_prism(strip, g + CS_SOFFIT, g + CS_TOP - CS_CROWN, CS_GLASS, none, curtain, M_STONE, strip_run)
	# The shaft and the overhang are solid to the helicopter as well; the collision faces want the same
	# winding as the mapped outline's.
	for pair: Array in [[shaft, g], [strip, g + CS_SOFFIT]]:
		var ring: PackedVector2Array = pair[0]
		if Geometry2D.is_polygon_clockwise(ring) != Geometry2D.is_polygon_clockwise(zone):
			ring = PackedVector2Array(Array(ring).duplicate()); ring.reverse()
		_collide_span(ring, float(pair[1]), g + CS_TOP)
	_mode = M_LAMP
	_soffit(strip, g + CS_SOFFIT - 0.02, CS_RED)
	# A dark spandrel band at the soffit so the red reads as a deep underside, not a floor.
	var rim := Geometry2D.offset_polygon(strip, 0.08, Geometry2D.JOIN_MITER)
	if rim.size() == 1:
		_prism(rim[0], g + CS_SOFFIT, g + CS_SOFFIT + 3.4, Color("#1d2630"), none, dark, M_STONE)
	# Bronze fin pairs up the long south-west face, every 2.5 m (F-IMG_7536: gold-edged strips between black bands).
	var fa: Vector2 = CS_SHAFT[1]
	var fb: Vector2 = CS_SHAFT[2]
	var fl := fa.distance_to(fb)
	var fo := _out(shaft, fa, fb)
	var fe := (fb - fa) / fl
	for t in range(1, int(fl / 2.5)):
		var fc := fa + fe * (t * 2.5) + fo * 0.15
		_prism(_square(fc, 0.12), g + CS_PODIUM, g + CS_TOP - CS_CROWN, CS_FIN, CS_FIN, dark, M_STONE)
	# The crown: three storeys of pale silver glass, and on the east face only an open louvre cage (F-IMG_7536).
	var crown_poly := PackedVector2Array(_poly_union_box(shaft, strip))
	_prism(crown_poly, g + CS_TOP - CS_CROWN, g + CS_TOP, CS_CANOPY.lightened(0.15), none, ribbon, M_STONE)
	var ea: Vector2 = CS_SHAFT[2]
	var eb: Vector2 = CS_SHAFT[3]
	var eo := _out(shaft, ea, eb)
	var cage := PackedVector2Array([ea + eo * 0.12, eb + eo * 0.12, eb + eo * 0.6, ea + eo * 0.6])
	_prism(cage, g + CS_TOP - 6.0, g + CS_TOP, CS_LOUVRE, CS_LOUVRE, dark, M_STONE)
	_tower_roof(crown_poly, g + CS_TOP, CS_LOUVRE.lightened(0.15), Vector2(10.0, 6.0))
	# The roof's window-cleaning crane: a short mast and an arm (photo 3).
	var rc := _centre(shaft)
	_prism(_square(rc + Vector2(-3.0, 2.0), 0.4), g + CS_TOP + 1.5, g + CS_TOP + 4.2, Color("#9aa0a4"), Color("#9aa0a4"), M_STONE, M_STONE)
	_prism(PackedVector2Array([rc + Vector2(-3.4, 1.8), rc + Vector2(3.6, 1.8), rc + Vector2(3.6, 2.2), rc + Vector2(-3.4, 2.2)]),
			g + CS_TOP + 4.2, g + CS_TOP + 4.6, Color("#9aa0a4"), Color("#9aa0a4"), M_STONE, M_STONE)
	_dusk_details(spec, shaft, g, CS_TOP)


## The crown's outline: the shaft and the strip together (their shared edge is the shaft's north side).
func _poly_union_box(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var u := Geometry2D.merge_polygons(a, b)
	return u[0] if u.size() >= 1 else a


## Widok Towers, Al. Jerozolimskie 44. The finished west elevation shows a nearly continuous
## roofline over the two angled slabs, with one taller glazing row and a recessed central slot.
## The plant sits low behind thin silver copings. See docs/landmarks/specs/widok.md.
const WIDOK_HIGH := 95.0
const WIDOK_LOW := 94.5
const WIDOK_CORE := 94.0
const WIDOK_LIFT := 7.0
const WIDOK_COPING := 0.55
const WIDOK_GLASS := Color("#365461")
const WIDOK_CORE_GLASS := Color("#617883")
const WIDOK_ROOF := Color("#bbb8b0")
const WIDOK_BASE := Color("#596d72")
const WIDOK_PODIUM := Color("#56656e")
const WIDOK_GREEN := Color("#5d7247")
const WIDOK_TERRACE := Color("#81785a")
## The slot's two edges on the map (the outline's notches, east and west).
const WIDOK_SLOT_N := [Vector2(-750.2, 372.4), Vector2(-768.9, 378.5)]
const WIDOK_SLOT_S := [Vector2(-749.4, 378.5), Vector2(-767.0, 383.3)]


func _build_widok(zone: PackedVector2Array) -> void:
	kit_use(Use.OFFICE)
	_g = _ground_under(zone)
	var g := _g
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	var body := PackedVector2Array()
	var base := PackedVector2Array()
	var east_bay := PackedVector2Array()
	var east_top := 0.0
	for b in parts:
		var poly := _pts(b["p"])
		var h := float(b["h"])
		if h > 90.0:
			if float(b["mh"]) < 0.5:
				base = poly
			body = poly if body.is_empty() else _widok_merge(body, poly)
			continue
		if h > 20.0:
			east_bay = poly
			east_top = h
			continue
		if _box_of([poly]).size.length() < 3.0:
			# the canopy's slim posts along the front
			_prism(_circle(_centre(poly), 0.25, 8), g - 0.4, g + h, WIDOK_ROOF, WIDOK_ROOF, M_STONE, M_STONE)
			continue
		var top := WIDOK_GREEN if h > 14.0 else WIDOK_ROOF.darkened(0.2)
		var mode := M_STONE if str(b.get("kind", "")) == "service" else skin_use(S_DARK, Use.OFFICE)
		_prism(poly, g + float(b["mh"]) - (0.4 if float(b["mh"]) < 0.5 else 0.0), g + h, WIDOK_PODIUM, top, mode, M_STONE)
		_collide(poly)
	if body.size() < 3:
		push_warning("landmarks: Widok Towers' mapped tower is missing")
		return
	# The lit, framed shopfront runs are a metre back under the overhang.
	if base.size() >= 3:
		var lobby := Geometry2D.offset_polygon(base, -1.0)
		var ring := lobby[0] if lobby.size() == 1 else base
		_prism(ring, g - 0.4, g + WIDOK_LIFT, WIDOK_BASE, Color.TRANSPARENT, M_PAVILION)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			if a.distance_to(b) < 4.0:
				continue
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_face(0.03)
			kit_curtain_grid(0.0, width, [g + 0.1, g + 3.7, g + WIDOK_LIFT], roundi(width / 2.8),
					WIDOK_BASE, PAL_ALUMINIUM, [], M_PAVILION, 0.28, 0.3, true, M_PAVILION, 0.03)
		_collide(base)
	var n_side := _widok_half(WIDOK_SLOT_N[0], WIDOK_SLOT_N[1], true)
	var s_side := _widok_half(WIDOK_SLOT_S[0], WIDOK_SLOT_S[1], false)
	var high := _simplify(_widok_cut(body, n_side), 0.25)
	var low := _simplify(_widok_cut(body, s_side), 0.25)
	var core := _widok_cut(_widok_cut(body, _widok_half(WIDOK_SLOT_N[0], WIDOK_SLOT_N[1], false)),
			_widok_half(WIDOK_SLOT_S[0], WIDOK_SLOT_S[1], true))
	_soffit(body, g + WIDOK_LIFT, PAL_ALUMINIUM.darkened(0.28))
	_widok_shaft(high, WIDOK_HIGH, true)
	_widok_shaft(low, WIDOK_LOW, false)
	if core.size() >= 3:
		# Inset the two exposed ends of the slot and keep it joined to both slabs.
		var inset := Geometry2D.offset_polygon(body, -1.2, Geometry2D.JOIN_MITER)
		var c := _widok_cut(core, inset[0]) if inset.size() == 1 else core
		_prism(c, g + WIDOK_LIFT, g + WIDOK_CORE, WIDOK_CORE_GLASS, WIDOK_ROOF, skin_use(S_BANDS, Use.OFFICE), M_STONE)
	if east_bay.size() >= 3:
		_prism(east_bay, g + 14.5, g + east_top - 0.4, WIDOK_GLASS, Color.TRANSPARENT, skin_use(S_GRID, Use.OFFICE))
		_prism(east_bay, g + east_top - 0.4, g + east_top, PAL_ALUMINIUM, WIDOK_ROOF, M_STONE, M_STONE)
	_collide(body)
	if high.size() >= 3:
		var roof_y := func(_q: Vector2) -> float: return g + WIDOK_HIGH - WIDOK_COPING
		_aviation(high, roof_y)


## The measured broad fronts have separate bay counts. The short stepped returns each carry
## one or two panes, and the internal faces of the slot continue the taller crown course.
func _widok_shaft(poly: PackedVector2Array, height: float, north: bool) -> void:
	if poly.size() < 3:
		return
	var deck := _g + height - WIDOK_COPING
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := _out(poly, a, b)
		var width := kit_front_out(a, b, out)
		var bays := 1 if width < 2.8 else 2
		if width > 10.0:
			if absf(out.x) > 0.72:
				bays = (12 if north else 14) if out.x < 0.0 else (13 if north else 14)
			else:
				bays = (16 if north else 13) if (out.y < 0.0) == north else 12
		kit_grid_skin(0.0, width, _g + WIDOK_LIFT, deck, bays, 24, 5.4, WIDOK_GLASS, 95.0)
		if width > 10.0 and absf(out.x) <= 0.72 and (out.y < 0.0) == north:
			var bay := width / bays
			var middle := floorf(bays * 0.5)
			var y := _g + WIDOK_LIFT + (deck - _g - WIDOK_LIFT - 5.4) * (16.0 / 24.0)
			kit_shade(bay * (middle - 1.0), bay * (middle + 1.0), y, 4.6, PAL_DARK_STEEL, 0.06)
	_cap(poly, deck, WIDOK_ROOF)
	var inner := _largest(Geometry2D.offset_polygon(poly, -0.3, Geometry2D.JOIN_MITER))
	if inner.size() >= 3:
		kit_roof_parapet_ring(poly, inner, deck, deck, _g + height,
				PAL_ALUMINIUM, PAL_ALUMINIUM.lightened(0.12))
	_widok_plant(north, deck)


## Low gravel-topped housings, rectangular duct runs and dark fan rows in the orthophoto.
func _widok_plant(north: bool, deck: float) -> void:
	var centre := Vector2(-764.2, 363.5) if north else Vector2(-756.8, 390.7)
	var axis := Vector2(0.37, 0.93) if north else Vector2(0.24, 0.97)
	kit_front(centre, centre + axis)
	if north:
		_lbox(-0.6, -2.1, 4.5, 2.6, deck, deck + 1.55, PAL_ALUMINIUM, M_STONE, WIDOK_ROOF.lightened(0.08))
		_lbox(0.2, 3.6, 5.5, 1.3, deck, deck + 0.95, PAL_ROOF_PALE)
		_lbox(-1.1, -5.4, 3.4, 0.85, deck, deck + 1.0, Color("#477884"))
		for u: float in [-6.7, 5.4]:
			_lbox(u, -1.8, 0.85, 3.5, deck, deck + 0.65, PAL_ROOF_PALE)
			for v: float in [-4.2, -2.6, -1.0, 0.6]:
				_cap(_circle(_w(u, v), 0.57, 8), deck + 0.71, PAL_DARK_STEEL)
	else:
		_lbox(-0.8, 0.0, 3.7, 3.3, deck, deck + 1.5, PAL_ALUMINIUM, M_STONE, WIDOK_ROOF.lightened(0.10))
		_lbox(-5.3, 0.3, 0.6, 3.7, deck, deck + 0.8, PAL_ROOF_PALE)
		_lbox(0.1, 4.2, 4.0, 0.6, deck, deck + 0.8, PAL_ROOF_PALE)
		_cap(_rect(5.5, 0.0, 2.0, 5.8), deck + 0.06, WIDOK_TERRACE)
		for u: float in [-2.6, -1.0, 0.6, 2.2]:
			_cap(_circle(_w(u, -4.2), 0.60, 8), deck + 0.06, PAL_DARK_STEEL)


## The two outlines joined (the tower's mapped part and its overhanging strips).
func _widok_merge(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var m := Geometry2D.merge_polygons(Geometry2D.offset_polygon(a, 0.05)[0], Geometry2D.offset_polygon(b, 0.05)[0])
	var best := a
	var area := 0.0
	for r in m:
		if not Geometry2D.is_polygon_clockwise(r) or m.size() == 1:
			var ar := absf(_area(r))
			if ar > area:
				area = ar
				best = r
	return best


## A big square on one side of the line a-b: `north` the side towards -z.
func _widok_half(a: Vector2, b: Vector2, north: bool) -> PackedVector2Array:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	if (n.y < 0.0) != north:
		n = -n
	return PackedVector2Array([a - d * 200.0, b + d * 200.0, b + d * 200.0 + n * 200.0, a - d * 200.0 + n * 200.0])


## `poly` clipped to `half`, the largest piece.
func _widok_cut(poly: PackedVector2Array, half: PackedVector2Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var area := 0.0
	for r in Geometry2D.intersect_polygons(poly, half):
		var ar := absf(_area(r))
		if ar > area:
			area = ar
			best = r
	return best


# --- SwedeCenter (docs/landmarks/specs/swedecenter.md) ---------------------------------------

const SWEDECENTER_ORIGIN := Vector2(-1926.5, 770.5)
const SWEDECENTER_AXIS := Vector2(0.945, -0.328)
const SWEDECENTER_WALL := Color("#b7b4a8")
const SWEDECENTER_ROOF := Color("#77716a")
const SWEDECENTER_CLAD := Color("#40536a")   # the plant rooms' blue metal cladding
const SWEDECENTER_SKYLIGHT := Color("#c9d6da")
const SWEDECENTER_GLASS := Color("#60798a")
const SWEDECENTER_FRAME := Color("#333b42")


func _find_swedecenter() -> void:
	var outline := _landmark("SwedeCenter")
	if outline.size() >= 3:
		_add_site("swedecenter", [outline])


## A recessed shop level under three roof masses. The centre drains toward the rail side.
func _build_swedecenter(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(SWEDECENTER_ORIGIN, SWEDECENTER_ORIGIN + SWEDECENTER_AXIS)
	var upper_foot := _g + 3.7
	var base := _lpoly([[0.0, 0.0], [127.6, 0.0], [127.6, 36.6], [131.9, 36.6],
			[131.9, 40.6], [96.5, 40.6], [96.5, 38.6], [30.5, 38.6],
			[30.5, 42.5], [0.0, 42.4]])
	_prism(base, _g - 0.8, upper_foot, SWEDECENTER_WALL.darkened(0.15), Color.TRANSPARENT)
	_collide(base)
	var slab := _lrect(Rect2(0.0, 0.0, 132.5, 42.5))
	_soffit(slab, upper_foot, SWEDECENTER_WALL.darkened(0.23))

	_prism(_lrect(Rect2(0.0, 0.0, 18.6, 42.5)), upper_foot, _g + 14.7,
			SWEDECENTER_WALL, SWEDECENTER_ROOF.lightened(0.07))
	_prism(_lrect(Rect2(114.3, 0.0, 18.2, 42.5)), upper_foot, _g + 14.3,
			SWEDECENTER_WALL, SWEDECENTER_ROOF.lightened(0.05))
	var centre := _lrect(Rect2(18.6, 0.0, 95.7, 42.5))
	var roof := PackedVector3Array()
	for at: Vector2 in centre:
		var height := lerpf(10.4, 14.6, _local(at).y / 42.5)
		roof.append(Vector3(at.x, _g + height, at.y))
	for i in centre.size():
		var j := (i + 1) % centre.size()
		var a := centre[i]
		var b := centre[j]
		var out := _out(centre, a, b)
		_quad(Vector3(a.x, upper_foot, a.y), Vector3(b.x, upper_foot, b.y),
				roof[j], roof[i], Vector3(out.x, 0.0, out.y), SWEDECENTER_WALL)
	var normal := (roof[1] - roof[0]).cross(roof[2] - roof[0]).normalized()
	_quad(roof[0], roof[1], roof[2], roof[3], normal if normal.y > 0.0 else -normal, SWEDECENTER_ROOF)

	_swedecenter_roof()
	_swedecenter_facades(slab, base)


## The roof as the aerial photos show it (refs/varso 6): a stepped row of white sawtooth
## skylights down the middle, single ones beside it, the blue-clad plant rooms, ducts, the black
## screens round the corner plant and the pale parapet.
func _swedecenter_roof() -> void:
	var at := func(u: float, v: float) -> float:
		return _g + (lerpf(10.4, 14.6, v / 42.5) if u > 18.6 and u < 114.3 else 14.7 if u < 20.0 else 14.3)
	for row: Array in [[24.0, 22.5, 6], [60.0, 24.5, 5], [84.5, 26.0, 6]]:
		for k in int(row[2]):
			_swedecenter_skylight(float(row[0]) + 4.9 * k, float(row[1]) + 0.35 * k, 4.6, 7.0, at)
	for one: Vector2 in [Vector2(25.0, 15.5), Vector2(47.0, 16.0), Vector2(55.0, 19.5), Vector2(66.0, 17.0),
			Vector2(92.0, 18.5), Vector2(109.0, 20.0)]:
		_swedecenter_skylight(one.x, one.y, 4.0, 6.2, at)
	var steel := Color("#a5a9a8")
	for box: Array in [[72.0, 7.6, 12.5, 5.6, 3.4, SWEDECENTER_CLAD], [38.5, 36.0, 4.2, 2.0, 1.6, SWEDECENTER_CLAD],
			[46.0, 37.6, 4.0, 2.0, 1.6, SWEDECENTER_CLAD], [9.4, 11.0, 8.4, 9.5, 2.6, SWEDECENTER_CLAD]]:
		var y: float = at.call(box[0], box[1])
		_lbox(box[0], box[1], box[2], box[3], y - 1.2, y + float(box[4]), box[5], M_STONE, SWEDECENTER_ROOF.lightened(0.04))
	for box: Array in [[68.0, 6.5, 1.6, 1.2, 5.2], [74.0, 8.5, 4.2, 0.6, 4.4], [79.5, 6.0, 1.0, 2.6, 4.6], [82.0, 36.5, 6.5, 0.5, 0.9],
			[90.5, 35.6, 1.4, 1.2, 1.6], [97.0, 36.2, 1.2, 1.0, 1.3], [7.0, 7.0, 2.4, 0.7, 4.2], [11.5, 14.0, 0.8, 3.2, 3.9],
			[55.0, 34.0, 1.3, 0.9, 1.0], [30.0, 8.0, 1.3, 0.9, 1.0], [124.0, 26.0, 2.4, 0.8, 1.2]]:
		var y: float = at.call(box[0], box[1])
		_lbox(box[0], box[1], box[2], box[3], y - 0.8, y + float(box[4]), steel)
	# Chillers behind black screens at the north-east corner.
	for k in 3:
		_lbox(120.5 + 3.4 * k, 6.0, 1.3, 3.0, _g + 14.3, _g + 15.9, steel.lightened(0.15))
	for wall: Array in [[124.0, 1.6, 6.4, 0.12], [124.0, 10.6, 6.4, 0.12], [117.6, 6.1, 0.12, 4.5]]:
		_lbox(wall[0], wall[1], wall[2], wall[3], _g + 14.3, _g + 16.6, SWEDECENTER_FRAME)
	# The advert frames along the west edge, seen from behind, and the parapets.
	_lbox(0.4, 14.0, 0.15, 11.0, _g + 14.7, _g + 18.0, SWEDECENTER_FRAME)
	_lbox(0.4, 34.0, 0.15, 7.0, _g + 14.7, _g + 18.0, SWEDECENTER_FRAME)
	for rim: Array in [[9.6, 42.15, 9.3, 14.7], [66.5, 42.15, 47.6, 14.6], [123.35, 42.15, 9.1, 14.3], [132.15, 21.2, 0.3, 14.3]]:
		_lbox(rim[0], rim[1], rim[2], 21.2 if rim[2] < 1.0 else 0.3, _g + float(rim[3]) - 0.2, _g + float(rim[3]) + 0.5, SWEDECENTER_WALL.lightened(0.25))


## One sawtooth skylight: a pale glass pane rising towards the west end, its white cheeks and back.
func _swedecenter_skylight(u: float, v: float, lu: float, lv: float, at: Callable) -> void:
	var low: float = at.call(u, v) - 0.4
	var hi: float = at.call(u, v + lv)
	var a := _w(u, v)
	var b := _w(u + lu, v)
	var c := _w(u + lu, v + lv)
	var d := _w(u, v + lv)
	var ya := hi + 1.7
	var yb := hi + 0.35
	var white := Color("#e4e6e3")
	var n := (Vector3(b.x, yb, b.y) - Vector3(a.x, ya, a.y)).cross(Vector3(d.x, ya, d.y) - Vector3(a.x, ya, a.y)).normalized()
	_quad(Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3(c.x, yb, c.y), Vector3(d.x, ya, d.y), n if n.y > 0.0 else -n, SWEDECENTER_SKYLIGHT)
	_quad(Vector3(d.x, low, d.y), Vector3(c.x, low, c.y), Vector3(c.x, yb, c.y), Vector3(d.x, ya, d.y), Vector3(_b.x, 0.0, _b.y), white)
	_quad(Vector3(b.x, low, b.y), Vector3(a.x, low, a.y), Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3(-_b.x, 0.0, -_b.y), white.darkened(0.2))
	_wall(d, a, low, ya, -_a, white.darkened(0.1))
	_wall(b, c, low, yb, _a, white.darkened(0.05))


## The big banner on the car park's side: a pale sheet with an ochre bar and a dark car, drawn in
## flat shapes; no real brand.
func _swedecenter_banner(width: float) -> void:
	_mode = M_STONE
	var u1 := width - 1.0
	_kbox(5.5, u1, 0.0, 0.5, _g + 3.9, _g + 14.0, Color("#d0c8c2"))
	_kbox(u1 - 11.0, u1 - 1.5, 0.5, 0.53, _g + 10.6, _g + 12.8, Color("#c9a546"))
	_kbox(6.0, 15.0, 0.5, 0.53, _g + 4.4, _g + 9.8, Color("#5a5049"))
	var dark := Color("#23272d")
	_kbox(18.0, 32.0, 0.5, 0.56, _g + 5.6, _g + 7.8, dark)
	_kbox(21.0, 29.0, 0.5, 0.56, _g + 7.8, _g + 9.6, dark)
	_kbox(22.0, 28.0, 0.56, 0.58, _g + 8.0, _g + 9.2, SWEDECENTER_GLASS)
	for u: float in [20.6, 29.4]:
		_kbox(u - 1.0, u + 1.0, 0.56, 0.6, _g + 4.8, _g + 6.6, Color("#101214"))


## Long paired glazed fields above the recessed avenue shops and the two end elevations.
func _swedecenter_facades(slab: PackedVector2Array, base: PackedVector2Array) -> void:
	var avenue := kit_front_out(slab[2], slab[3], _out(slab, slab[2], slab[3]))
	_swedecenter_office_bays(avenue, [1.6, 1.6, -0.5, 1, 1, 1, 1, 1, 1, 1, 1,
			1, 1, 1, 1, 1, 1, 1, 1, -0.5, 1.5, 1.5], 4.35, 8.45)
	kit_shade(0.15, avenue - 0.15, _g + 14.28, 0.28, SWEDECENTER_WALL)

	var west := kit_front_out(slab[3], slab[0], _out(slab, slab[3], slab[0]))
	_swedecenter_office_bays(west, [1.4, 1, 1, -0.55, 1, 1, 1.4], 4.35, 8.45)
	var east := kit_front_out(slab[1], slab[2], _out(slab, slab[1], slab[2]))
	_swedecenter_office_bays(east, [1.2, 1, 1, -0.55, 1, 1, 1.2], 4.35, 8.45)
	_swedecenter_banner(east)
	var rear := kit_front_out(slab[0], slab[1], _out(slab, slab[0], slab[1]))
	kit_night("office_rows")
	for y: float in [4.35, 7.45]:
		for range_pair: Vector2 in [Vector2(1.4, 18.0), Vector2(19.3, 53.0),
				Vector2(55.1, 89.8), Vector2(91.6, 113.5), Vector2(115.0, rear - 1.3)]:
			kit_ribbon(range_pair.x, range_pair.y, _g + y, 2.18, 3.0, SWEDECENTER_FRAME, SWEDECENTER_GLASS)

	for edge: int in [4, 6, 8, 9, 1]:
		var next := (edge + 1) % base.size()
		var width := kit_front_out(base[edge], base[next], _out(base, base[edge], base[next]))
		var rhythm: Array = [1, 1, 1, 1, 1]
		if edge == 6:
			rhythm = [1, 1, 1, 1, 1, -1.15, 1, 1, 1, 1, 1]
		var cols := kit_rhythm(0.7, width - 0.7, rhythm)
		kit_night("retail_podium")
		for u: float in cols:
			kit_shopfront(u, _g + 0.22, _g + 2.5, width / (rhythm.size() * 2.65),
					SWEDECENTER_FRAME, SWEDECENTER_GLASS.darkened(0.07), SWEDECENTER_FRAME)
		kit_shade(0.2, width - 0.2, _g + 3.61, 0.37, SWEDECENTER_WALL)
		if edge == 6:
			kit_lobby(width * 0.457, width * 0.543, 3.1, Color("#92816c"))
			kit_face(2.48)
			for u: float in [6.3, 11.7, 17.4, 22.8, 28.6, 34.9, 41.2, 47.9, 53.3, 59.2]:
				kit_pilaster(u, _g - 0.18, _g + 3.70, SWEDECENTER_WALL, 0.78, 1.08)
		elif edge == 1:
			kit_face(2.81)
			for u: float in [3.0, 8.7, 14.4, 20.1, 25.8, 31.5]:
				kit_pilaster(u, _g - 0.18, _g + 3.70, SWEDECENTER_WALL, 0.76, 0.95)


func _swedecenter_office_bays(width: float, rhythm: Array, first: float, second: float) -> void:
	kit_night("office_rows")
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var step := (width - 1.8) / total
	var cols := kit_rhythm(0.9, width - 0.9, rhythm)
	var k := 0
	for weight: float in rhythm:
		if weight <= 0.0:
			continue
		var u := cols[k]
		var half := step * weight * 0.5 - 0.27
		kit_ribbon(u - half, u + half, _g + first, 3.0, step * 0.42, SWEDECENTER_FRAME, SWEDECENTER_GLASS)
		kit_ribbon(u - half, u + half, _g + second, 4.12, step * 0.42, SWEDECENTER_FRAME,
				SWEDECENTER_GLASS.lightened(0.08))
		k += 1
# --- Mirów hotel and avenue offices (row 208) -------------------------------------


func _build_holiday_inn(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-2033.2, 477.4)
	kit_front(origin, origin + Vector2(0.361, 0.933))
	var wall := Color("#dce0e0")
	var base_colour := Color("#4d5051")
	var roof := Color("#555a60")
	var plant := Color("#94989b")

	# All three tiers share the rounded tip. Their north ends step back on both flanks.
	var tip := [[32.2, -0.2], [33.7, -0.8], [35.1, -2.0], [36.1, -3.5],
		[36.4, -4.9], [36.0, -6.5], [35.1, -8.1], [33.1, -10.4]]
	var lower := _lpoly([[0.0, 0.0]] + tip + [[12.4, -30.3], [3.1, -20.5],
		[7.0, -16.7], [6.9, -16.0], [0.1, -16.1]])
	var middle := _lpoly([[3.5, -0.04]] + tip + [[12.4, -30.3], [6.0, -23.6],
		[8.5, -21.3], [6.9, -19.6], [7.0, -16.7], [6.9, -16.0], [3.4, -16.1]])
	var upper := _lpoly([[7.0, -0.08]] + tip + [[14.8, -27.8], [8.5, -21.3],
		[6.9, -19.6], [7.0, -16.7]])
	var base := _lpoly([[0.0, -1.6], [30.6, -1.7], [32.2, -2.5], [33.15, -3.6],
		[33.65, -5.1], [33.5, -6.35], [33.0, -7.5], [12.5, -28.8], [3.4, -19.8],
		[7.1, -16.2], [0.1, -16.1]])
	var base_top := _g + 6.6
	var middle_foot := _g + 30.7
	var upper_foot := _g + 47.2
	var top := _g + 57.1
	_prism(base, _g - 1.0, base_top, base_colour, Color.TRANSPARENT)
	_prism(lower, base_top, middle_foot, wall, roof)
	_soffit(lower, base_top, base_colour)
	_prism(middle, middle_foot, upper_foot, wall, roof)
	_prism(upper, upper_foot, top, wall, roof)
	_parapet(upper, top, 0.52, wall.darkened(0.10))
	_collide(base)

	var rear := _lpoly([[0.0, -16.1], [0.1, -17.45], [3.1, -20.5],
		[7.0, -16.7], [6.85, -16.1]])
	var service := _lpoly([[-3.6, -10.2], [-3.7, -17.2], [0.05, -17.25], [0.05, -10.2]])
	_prism(rear, _g - 1.0, _g + 10.9, base_colour, roof)
	_prism(service, _g - 1.0, _g + 4.3, base_colour, roof)
	_collide(rear)
	_collide(service)

	# Room, long service strip and fan groups are visible inside the parapet in the top view.
	var core := _lpoly([[8.0, -15.7], [11.6, -19.1], [16.8, -14.2], [19.5, -14.2],
		[22.5, -11.1], [26.7, -11.1], [26.7, -6.0], [11.2, -6.0], [11.2, -9.2], [8.0, -9.2]])
	_prism(core, top, _g + 60.4, plant.darkened(0.18), plant)
	_lbox(19.0, -3.55, 9.8, 1.25, top, top + 1.4, plant, M_STONE, plant.lightened(0.13))
	_lbox(15.0, -23.1, 1.8, 1.35, top, top + 1.5, Color("#566c7c"))
	for at: Vector2 in [Vector2(18.1, -19.8), Vector2(24.1, -14.4)]:
		_lbox(at.x, at.y, 1.85, 1.24, top, top + 0.9, plant, M_STONE, Color("#6e7479"))
	_lbox(31.9, -4.6, 1.2, 1.45, top, top + 1.2, plant)
	var beacon_a := _w(10.4, -16.1)
	var beacon_b := _w(23.9, -8.0)
	kit_aviation([Vector3(beacon_a.x, _g + 60.64, beacon_a.y),
		Vector3(beacon_b.x, _g + 60.64, beacon_b.y)], 0.48)
	_holiday_inn_fronts([lower, middle, upper], base, base_colour)


func _holiday_inn_fronts(tiers: Array, base: PackedVector2Array, plinth: Color) -> void:
	var frame := Color("#23303b")
	var glass := Color("#567185")
	var sign_col := Color("#68d8ae")
	var bottom := [6.6, 30.7, 47.2]
	var levels := [7, 5, 3]
	var floor_pitch := [3.37, 3.22, 3.17]
	var west := [0.75, 1, 1.1, 1, 1, 1.12, 1, 1.1, 1.3]
	var east := [0.75, 1, 1, 1.08, 0.95, 1.1, 1.1, 1.15, 1.05]
	for tier in tiers.size():
		var ring: PackedVector2Array = tiers[tier]
		var rows: Array = []
		for r in levels[tier]:
			rows.append(_g + bottom[tier] + 0.38 + floor_pitch[tier] * r)
		for edge: Array in [[0, west], [8, east]]:
			var i: int = edge[0]
			var pattern: Array = edge[1]
			var a := ring[i]
			var b := ring[i + 1]
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_night("hotel_grid")
			# The setback takes the last bay at the Sienna end of each run. Adjacent tiers
			# offset the remaining vertical seams by shifting the margins along the face.
			pattern = pattern.slice(0, pattern.size() - tier)
			if _o.is_equal_approx(a) == (i == 0):
				pattern.reverse()
			var edge_inset := 0.42 + 0.20 * tier
			var slots := kit_rhythm(edge_inset, width - 0.58, pattern)
			var pane_height := 2.16 if tier == 2 else 2.50
			for u: float in slots:
				kit_lesenes(u, u, float(rows[0]) - 0.18, float(rows[-1]) + pane_height + 0.20,
						1, frame, 0.70)
			if tier == 0:
				kit_casements(slots, rows, 2.50, 0.32, frame, glass, Bars.NONE, false)
			else:
				kit_panes(slots, rows, 0.55, pane_height, glass, 0.07)
			if tier == 2 and i == 8:
				kit_letters("VISTULA STOP", width * 0.72, _g + 56.40, 0.62, sign_col, M_LAMP)

		# Three axes follow the convex point. The broad north panels retain their blind fields.
		for i: int in [2, 4, 6]:
			var a := ring[i]
			var b := ring[i + 1]
			var width := kit_front_out(a, b, _out(ring, a, b))
			kit_night("hotel_grid")
			var slots := kit_rhythm(0.08, width - 0.08, [1])
			var u: float = slots[0]
			kit_lesenes(u, u, float(rows[0]) - 0.18, float(rows[-1]) + 2.70, 1, frame, 0.63)
			kit_casements(slots, rows, 2.45, 0.28, frame, glass, Bars.NONE, false)
		for i in range(9, ring.size()):
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			if width < 4.0:
				continue
			kit_night("hotel_grid")
			var slots := kit_rhythm(0.2, width - 0.2, [-2, 0.7, -2, 0.7, -2])
			for u: float in slots:
				kit_lesenes(u, u, float(rows[0]), float(rows[-1]) + 2.50, 1, frame, 0.53)
			kit_panes(slots, rows, 0.43, 2.35, glass, 0.07)

	for i: int in [0, 2, 3, 4, 5, 6]:
		var a := base[i]
		var b := base[i + 1]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("hotel_grid")
		if i in [0, 6]:
			var pattern := [1, 1, 1, 1, -0.75, 1, 1, 1] if i == 6 else [-1.8, 1, 1, 1, 1, 1, 1]
			for u: float in kit_rhythm(0.65, width - 0.65, pattern):
				kit_lobby(u - 1.42, u + 1.42, 4.85, Color("#85827c"))
			kit_shade(0.22, width - 0.22, _g + 6.50, 0.68, plinth)
			if i == 6:
				kit_letters("VISTULA STOP", width * 0.54, _g + 5.05, 0.75, sign_col, M_LAMP)
		else:
			kit_lobby(0.16, width - 0.16, 4.85, Color("#85827c"))


func _build_wise_point(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1851.0, -24.0)
	kit_front(origin, origin + Vector2(0.966, -0.259))
	var wall := Color("#a8aaa8")
	var nose_colour := Color("#426175")
	var roof := Color("#565b60")
	var crown_wall := Color("#8e9293")
	var crown_roof := Color("#c4c7c8")

	var shaft := _lpoly([[0.0, 0.0], [29.0, 0.1], [28.9, 34.4], [27.5, 34.4],
		[27.5, 47.8], [16.8, 48.4], [3.2, 49.0], [1.6, 25.2]])
	var wing := _lpoly([[-14.9, 20.2], [-4.1, 19.9], [-3.8, 25.4],
		[1.9, 25.2], [2.6, 36.5], [-13.9, 37.4]])
	var top := _g + 55.0
	var underside := _g + 13.2
	var upper_glass := Color("#72848e")
	_prism(shaft, _g - 1.0, _g + 29.3, wall, Color.TRANSPARENT)
	_prism(shaft, _g + 29.3, top, upper_glass, roof)
	_prism(wing, _g - 1.0, _g + 20.8, wall.darkened(0.19), roof)
	_collide(shaft)
	_collide(wing)

	var nose := _lpoly([[27.46, 47.65], [27.5, 50.4], [27.2, 53.0], [26.6, 55.4],
		[25.7, 57.5], [24.7, 59.3], [22.4, 63.3], [20.9, 65.3], [18.5, 68.1],
		[17.0, 50.8], [16.75, 48.34]])
	_prism(nose, underside, top - 0.13, nose_colour, roof.darkened(0.11))
	_soffit(nose, underside, nose_colour.darkened(0.26))
	for at: Vector2 in [Vector2(25.0, 56.3), Vector2(18.8, 64.0), Vector2(18.3, 56.9)]:
		var post := _circle(_w(at.x, at.y), 0.58, 10)
		_prism(post, _g - 1.0, underside, wall.lightened(0.12), Color.TRANSPARENT)
		_collide(post)

	var crown := _lpoly([[3.8, 6.1], [25.8, 5.9], [26.3, 47.0], [6.0, 47.9]])
	var crown_top := _g + 60.0
	var well := _lrect(Rect2(20.05, 7.43, 4.9, 4.44))
	_prism(crown, top, crown_top, crown_wall, Color.TRANSPARENT)
	_cap_holes(crown, [well], crown_top, crown_roof)
	_cap(well, crown_top - 1.2, roof.darkened(0.32))
	for i in well.size():
		var a := well[i]
		var b := well[(i + 1) % well.size()]
		_wall(a, b, crown_top - 1.2, crown_top, -_out(well, a, b), crown_wall)
	_lbox(17.1, 27.5, 5.4, 10.3, crown_top, crown_top + 0.48, roof)
	_lbox(8.4, 27.2, 1.6, 9.0, crown_top, crown_top + 0.38, roof.lightened(0.10))
	_lbox(12.5, 7.8, 8.15, 0.75, crown_top, crown_top + 0.35, roof)
	var beacon_a := _w(5.15, 6.95)
	var beacon_b := _w(24.95, 45.95)
	kit_aviation([Vector3(beacon_a.x, crown_top + 0.25, beacon_a.y),
		Vector3(beacon_b.x, crown_top + 0.25, beacon_b.y)], 0.50)
	_wise_point_fronts(shaft, nose, wing)


func _wise_point_fronts(shaft: PackedVector2Array, nose: PackedVector2Array,
		wing: PackedVector2Array) -> void:
	var frame := Color("#30383a")
	var glass := Color("#587687")
	var glass_bands := Color("#687f8a")
	var nose_glass := Color("#486781")
	var pale_spandrel := Color("#929c9d")
	var lobby := Color("#858279")
	var upper_rows: Array = []
	var lower_rows: Array = []
	for i in 6:
		lower_rows.append(_g + 6.20 + 3.71 * i)
	for i in 7:
		upper_rows.append(_g + 30.2 + 3.48 * i)
	var fronts := {
		0: [1, 1.2, 1.2, 1, 1, -0.7, 1.2, 1.2, 1],
		1: [1.1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 0.8],
		3: [1, 1.1, 0.8],
		5: [1.1, 1, 1, 1, 0.8],
		6: [1, 1, 1, 1],
		7: [1, 1, 1, 1, 1, 1, 1],
	}
	for i: int in fronts:
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_night("office_rows")
		var cols := kit_rhythm(0.55, width - 0.55, fronts[i])
		if i in [0, 1, 3]:
			var half_pane := minf(1.12, width * 0.34 / cols.size())
			kit_casements(cols, lower_rows.slice(0, 4), 1.37, half_pane,
					frame, glass, Bars.NONE, false)
			kit_panes(cols, lower_rows.slice(4), half_pane * 2.0, 1.37, glass)
			for u: float in kit_rhythm(0.65, width - 0.65, fronts[i]):
				var half := minf(1.40, width * 0.31 / cols.size())
				kit_lobby(u - half, u + half, 4.15, lobby)
			kit_shade(0.30, width - 0.30, _g + 5.05, 0.36, pale_spandrel)
		else:
			var exposed := lower_rows if i != 6 else lower_rows.slice(4)
			kit_panes(cols, exposed, width * 0.64 / cols.size(), 1.33, glass)
		if i in [0, 1, 3]:
			for y: float in upper_rows:
				kit_ribbon(0.44, width - 0.44, y, 1.65, width / cols.size(),
						pale_spandrel.darkened(0.19), glass_bands)
		else:
			kit_panes(cols, upper_rows, width * 0.87 / cols.size(), 1.65, glass_bands)

	# The avenue side of the lifted nose is curved ribbon glass, with a dark plaza-side web.
	for i in range(8):
		var a := nose[i]
		var b := nose[i + 1]
		var width := kit_front_out(a, b, _out(nose, a, b))
		kit_night("office_rows")
		var rhythm: Array = [0.75, 1] if i in [0, 6] else [1.0]
		var breaks := kit_rhythm(0.20, width - 0.20, rhythm)
		kit_curtain(0.12, width - 0.12, _g + 13.25, _g + 54.75,
				(width - 0.24) / breaks.size(), 3.54, nose_glass,
				pale_spandrel, frame)
	for i: int in [0, 4, 5]:
		var a := wing[i]
		var b := wing[(i + 1) % wing.size()]
		var width := kit_front_out(a, b, _out(wing, a, b))
		kit_night("office_rows")
		for r in 5:
			kit_ribbon(0.52, width - 0.52, _g + 2.3 + 3.56 * r, 1.40,
					2.45, frame, glass)


func _build_life_building(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1942.8, -358.2)
	kit_front(origin, origin + Vector2(0.970, -0.243))
	var wall := Color("#b7a596")
	var podium_wall := Color("#81645b")
	var shell_wall := Color("#465868")
	var roof := Color("#575b5e")
	var plant := Color("#acaeae")

	var podium := _lpoly([[0.0, 0.0], [28.6, 0.0], [28.6, 14.1], [31.8, 17.2],
		[34.4, 21.0], [35.2, 24.5], [35.2, 42.9], [34.1, 42.9], [34.1, 47.9], [0.2, 48.0]])
	var podium_top := _g + 8.7
	_prism(podium, _g - 1.0, podium_top, podium_wall, roof)
	_prism(_lrect(Rect2(0.35, 43.02, 33.55, 4.72)), podium_top, _g + 12.0, podium_wall, roof)
	_collide(podium)

	var shaft := _lpoly([[5.2, 24.3], [35.2, 24.3], [35.2, 42.85], [5.2, 43.0]])
	var shaft_top := _g + 48.1
	_prism(shaft, podium_top, shaft_top, wall, roof)
	var wing := _lrect(Rect2(5.0, 10.1, 15.85, 14.42))
	_prism(wing, podium_top, _g + 34.0, wall, roof)
	var shell := _lpoly([[9.6, 24.5], [9.8, 21.5], [11.1, 19.1], [13.2, 16.6], [16.5, 14.3],
		[20.3, 13.3], [23.9, 13.7], [27.3, 14.9], [30.1, 16.8], [32.4, 19.1],
		[34.1, 21.9], [35.1, 24.5], [34.9, 26.0], [9.5, 26.0]])
	_prism(shell, podium_top, _g + 46.8, shell_wall, roof.darkened(0.1))
	var west_strip := _lrect(Rect2(2.9, 24.55, 2.65, 10.45))
	var south_wall := _lrect(Rect2(13.0, 42.72, 16.2, 2.2))
	_prism(west_strip, podium_top, _g + 42.3, shell_wall, roof)
	_prism(south_wall, _g + 12.0, shaft_top + 0.12,
			shell_wall, roof.darkened(0.08))

	var lift := _lrect(Rect2(34.9, 29.4, 3.6, 6.25))
	_prism(lift, _g - 1.0, _g + 51.8, wall, plant)
	_collide(lift)
	var crown := _lrect(Rect2(10.9, 22.75, 19.65, 19.65))
	var crown_top := _g + 53.1
	_prism(crown, shaft_top, crown_top, plant.darkened(0.16), plant)
	_lbox(16.5, 30.1, 3.8, 3.2, crown_top, _g + 55.5, plant, M_STONE, plant.lightened(0.12))
	for at: Vector2 in [Vector2(22.5, 38.8), Vector2(27.8, 38.1)]:
		_lbox(at.x, at.y, 1.48, 2.15, crown_top, crown_top + 0.95, plant, M_STONE, roof)
	_lbox(25.6, 27.2, 1.7, 1.5, crown_top, crown_top + 1.7, plant)
	_lbox(7.4, 35.7, 1.2, 2.05, shaft_top, shaft_top + 0.85, plant)
	var beacon_a := _w(13.7, 27.7)
	var beacon_b := _w(19.3, 32.5)
	kit_aviation([Vector3(beacon_a.x, _g + 55.72, beacon_a.y),
		Vector3(beacon_b.x, _g + 55.72, beacon_b.y)], 0.44)
	_life_building_fronts(podium, shaft, wing, shell, lift, west_strip, south_wall, podium_wall)


func _life_building_fronts(podium: PackedVector2Array, shaft: PackedVector2Array,
		wing: PackedVector2Array, shell: PackedVector2Array, lift: PackedVector2Array,
		west_strip: PackedVector2Array, south_wall: PackedVector2Array, plinth: Color) -> void:
	var frame := Color("#383431")
	var glass := Color("#567187")
	var spandrel := Color("#465868")
	var bronze := Color("#a18a79")
	var rows: Array = []
	for r in 10:
		rows.append(_g + 10.3 + r * 3.68)

	# The stone piers on each side of the south glass, and the shorter block on Ciepła.
	var stone_sides := [[shaft, 2, [1, 1, -4.9, 1, 1], 10],
		[shaft, 3, [1.0, 1, -4.2, 1.0], 10],
		[shaft, 1, [1, 1, -2.9, 1, 1], 10],
		[wing, 0, [1, 1, 1, 1, 1], 6], [wing, 3, [1, 1, 1, 1, 1], 6]]
	for face: Array in stone_sides:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows")
		var pattern: Array = face[2]
		if i == 3 and ring == shaft and not _o.is_equal_approx(a):
			pattern = [1.0, -4.2, 1.0, 1.0]
		var columns := kit_rhythm(0.58, width - 0.58, pattern)
		kit_casements(columns, rows.slice(0, face[3]), 1.33, 0.56, frame, glass, Bars.NONE, false)

	var glass_sides := [[south_wall, 2, 12.35, 48.05, 8], [west_strip, 3, 9.05, 42.05, 5],
		[lift, 1, 9.10, 49.35, 3], [lift, 0, 9.10, 49.35, 1],
		[lift, 2, 9.10, 49.35, 1]]
	for face: Array in glass_sides:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows")
		var bay := (width - 0.28) / float(face[4])
		kit_curtain(0.14, width - 0.14, _g + float(face[2]), _g + float(face[3]),
				bay, 3.68, glass, spandrel, bronze)

	# Facet widths follow the bronze uprights. The stone wing screens the low west facets.
	var shell_bays := [1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1]
	for i in shell_bays.size():
		var a := shell[i]
		var b := shell[i + 1]
		var width := kit_front_out(a, b, _out(shell, a, b))
		kit_night("office_rows")
		var view_bottom := 34.15 if i < 5 else 9.0
		var columns := kit_rhythm(0.12, width - 0.12, [1, 1] if shell_bays[i] == 2 else [1])
		kit_curtain(0.12, width - 0.12, _g + view_bottom, _g + 46.65,
				(width - 0.24) / columns.size(), 3.70, glass, spandrel, bronze)
		if i in [5, 10]:
			var u := width - 0.32
			kit_edge_line(Vector2(u, _g + 9.10), Vector2(u, _g + 46.55),
					Color("#efe2bc"), 0.32)

	for i: int in [0, 1, 2, 3, 4, 5, 7, 8, 9]:
		var a := podium[i]
		var b := podium[(i + 1) % podium.size()]
		var width := kit_front_out(a, b, _out(podium, a, b))
		kit_night("office_rows")
		if i in [2, 3, 4, 5]:
			kit_lobby(0.16, width - 0.16, 5.30, Color("#8a8479"))
			kit_crown_band(_g + 8.37, _g + 8.62, Color("#6e9ed3"), 0.07, width - 0.07, true)
		else:
			var pattern: Array = [1, 1, 1, 1, 1, -0.8, 1, 1, 1, 1] if i == 9 else [1, 1, 1, 1, 1, 1]
			if width < 10.0:
				pattern = [1, 1]
			for u: float in kit_rhythm(0.4, width - 0.4, pattern):
				kit_shopfront(u, _g + 0.25, _g + 4.55,
						minf(1.65, width * 0.36 / pattern.size()), frame, glass, plinth.darkened(0.23))
			kit_shade(0.22, width - 0.22, _g + 8.55, 0.34, plinth)


# --- Ilmet (Al. Jana Pawła II 15, 103 m; docs/landmarks/specs/ilmet.md) ----------------------

const ILMET_TERRA := Color("#c6907d")       ## tower flat terracotta brick wall, muted pinkish-brown (SV h247, 3D face341)
const ILMET_SPANDREL := Color("#c29282")    ## curved cylinder spandrel bands & north attic screen, muted pinkish-tan terracotta (SV h287)
const ILMET_BEIGE := Color("#e5d6c0")       ## east podium & north portico warm sand-beige stone (SV h247, h207)
const ILMET_CREAM := Color("#e8e2d6")       ## south vertical stripe, crown box & SW podium walls (3D face341, h000)
const ILMET_GLASS := Color("#8fa7b8")       ## tower curved ribbon & east podium blue-grey glass (SV h287, Mapillary 1455288591656310)
const ILMET_POD_GLASS := Color("#98b4c8")   ## north/NW podium curtain wall & upper vertical glass bay (Mapillary 2076091583196125)
const ILMET_FRAME := Color("#dad8d0")       ## pale silver-grey frames, ledges & copings (SV h247)
const ILMET_MULLION := Color("#b6bcc2")     ## medium-pale metallic mullions on cylinder & lobby (SV h287, Mapillary 1413430733862787)
const ILMET_PIER := Color("#6b6863")        ## east podium 2-storey dark-grey corner pier & neighbour seam (Mapillary 1408529587770294)
const ILMET_ROOF := Color("#969088")        ## flat roof membrane / gravel (3D top)
const ILMET_LOBBY := Color("#6b655c")       ## curved & east recessed lobby glass: mid-toned by day, warm white at night (M_PAVILION)
const ILMET_CENTRE := Vector2(-1766.8, 190.2)


func _ilmet_pt(e: float, n: float) -> Vector2:
	var a := deg_to_rad(10.0)
	var ax_e := Vector2(cos(a), sin(a))
	var ax_n := Vector2(sin(a), -cos(a))
	return ILMET_CENTRE + ax_e * e + ax_n * n


func _ilmet_arc(ce: float, cn: float, r: float, segs: int, a0 := 0.0, a1 := PI) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in segs + 1:
		var ang := lerpf(a0, a1, float(k) / float(segs))
		pts.append(_ilmet_pt(ce + cos(ang) * r, cn + sin(ang) * r))
	return pts


## Ilmet (Al. Jana Pawła II 15, 1997, 22 storeys, 84 m main roof / 97.5 m crown): rebuilt from
## Google 3D Tiles, Street View 2026-05 (h207/h247/h287) and Mapillary 2022-2026 (spec ilmet.md).
## Splits the mapped 38-corner outline into:
##   1. 6-storey west podium (22.8 m) with silver-blue north/NW curtain wall, two projecting
##      4-storey beige-stone colonnaded portico boxes, stepped terracotta/cream roof attic screen
##      close to the north edge, two louver banks, and an elongated octagonal glazed atrium skylight;
##   2. East beige-stone podium wing along Al. Jana Pawła II (6 storeys / 22.8 m south stepping
##      to 5 storeys / 19.2 m north) with recessed glazed entrance lobby, 2-storey dark-grey corner
##      pier, 5 tall 1st-floor windows (2+3), paired square upper windows (10/8/6 bays), 3-window
##      top south strip, and diagonal terracotta ribbon step-in;
##   3. 22-storey terracotta tower (+10 deg CW from North): 22.4 x 16.4 m rear shaft (0-84 m) in
##      office-lit S_PUNCHED muted terracotta with wide pale cream south central stripe, 8-facet
##      semicircular NE cylinder (r 11.4 m, 0-61 m) with flush double-height curved glazed lobby
##      (no canopy) and 15 terracotta spandrel bands / 14 blue-grey glass ribbons up to the 61 m
##      shoulder, 6-storey set-back curved upper drum (61-84 m) with slim NE vertical glass bay
##      (61-89.5 m), stepped roof & pale cream mechanical crown (84-97.5 m), and red aviation beacons.
func _build_ilmet(zone: PackedVector2Array, _spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var punched_off := skin_use(S_PUNCHED, Use.OFFICE)
	var bay_off := skin_use(S_BANDS, Use.OFFICE)
	var base := g - 0.4
	_collide(zone)

	# Key mapped footprint points (from centrum.json 38-corner outline, verified against ilmet_top.png).
	var p_nw := Vector2(-1823.5, 192.9)   # zone[33]: NW corner of west podium
	var p_n_junc := Vector2(-1778.9, 183.4)  # zone[1]: north podium meets tower NW
	var p_w_prow := Vector2(-1832.2, 211.2)  # zone[32]: west chamfered prow
	var p_sw_in := Vector2(-1825.7, 221.6)   # zone[31]: SW notch inner
	var p_sw_w := Vector2(-1832.1, 225.7)    # zone[30]: SW notch outer
	var p_sw := Vector2(-1830.5, 230.4)      # zone[29]: SW corner
	var p_s_mid := Vector2(-1797.0, 218.9)   # zone[25]: south podium courtyard corner
	var p_e_n := Vector2(-1755.5, 180.4)     # zone[19]: east wing meets NE curve
	var p_e_s := Vector2(-1738.9, 198.7)     # zone[22]: SE corner on Al. Jana Pawła II
	var p_se_b := Vector2(-1751.7, 203.2)    # zone[23]: SE back edge

	# Tower rear shaft corners (22.4 m E-W x 16.4 m N-S, strictly inside zone; +10 deg CW from North).
	var tw_sw := _ilmet_pt(-11.5, -12.2)
	var tw_se := _ilmet_pt(10.9, -12.2)
	var tw_nw := _ilmet_pt(-11.5, 4.2)
	var tw_ne := _ilmet_pt(10.9, 4.2)
	# Courtyard recess between west podium and tower SW (ilmet_top / ilmet_h000).
	var p_court_w := Vector2(-1795.0, 210.5)
	var p_court_e := _ilmet_pt(-11.1, -10.2)

	# --- 1. West Podium (0 to 22.8 m, 6 storeys) ---
	var wp_h := 22.8
	var wp_top := g + wp_h
	var wp_ring := kit_ccw(PackedVector2Array([
		p_nw, p_w_prow, p_sw_in, p_sw_w, p_sw, p_s_mid,
		p_court_w, p_court_e, _ilmet_pt(-11.1, 4.1), p_n_junc
	]))
	_prism(wp_ring, base, wp_top, ILMET_CREAM, ILMET_ROOF, M_STONE, M_STONE)
	_parapet(wp_ring, wp_top, 0.65, ILMET_FRAME)
	# The curtain wall's piers stand up to ~1 m proud of the mapped edge: a thin solid strip along the north front (check_colliders kind T).
	var wn_edge := (p_n_junc - p_nw).normalized()
	var wn_prud := Vector2(wn_edge.y, -wn_edge.x)
	if wn_prud.y > 0.0:
		wn_prud = -wn_prud
	_collide(kit_ccw(PackedVector2Array([p_nw, p_n_junc, p_n_junc + wn_prud * 1.0, p_nw + wn_prud * 1.0])))

	# West podium north front (Prosta / Rondo ONZ, hero): 6-storey silver-blue glass curtain wall.
	var wn_dir := (p_n_junc - p_nw).normalized()
	var wn_out := Vector2(wn_dir.y, -wn_dir.x)
	if wn_out.y > 0.0:
		wn_out = -wn_out
	var wn_in := -wn_out
	var wn_w := kit_front_out(p_nw, p_n_junc, wn_out)
	kit_flat(0.0)  # Profile: office_late
	kit_night("office_late", wp_h)
	kit_curtain(0.3, wn_w - 0.3, g + 0.2, wp_top - 0.35, 2.3, 3.70,
			ILMET_POD_GLASS, ILMET_FRAME.darkened(0.06), ILMET_FRAME)

	# Two projecting 4-storey beige-stone portico boxes on the north front (ilmet_h135/h180, Mapillary 2076091583196125).
	var port_depth := 2.4
	var port_pier_top := g + 7.6
	var port_top := g + 15.2
	for bx: Array in [[12.5, 23.5], [28.5, 39.5]]:
		var u0: float = bx[0]
		var u1: float = bx[1]
		var bw := u1 - u0
		# The box stands proud of the mapped outline: its footprint is solid too (check_colliders kind T).
		_collide(kit_ccw(PackedVector2Array([
			p_nw + wn_dir * u0 + wn_out * 0.04, p_nw + wn_dir * u1 + wn_out * 0.04,
			p_nw + wn_dir * u1 + wn_out * port_depth, p_nw + wn_dir * u0 + wn_out * port_depth])))
		kit_face(0.0)
		kit_pier_slots([u0 + 0.55, (u0 + u1) * 0.5, u1 - 0.55], base, port_pier_top,
				1.15, port_depth, ILMET_BEIGE, false)
		_kbox(u0, u1, 0.04, port_depth, port_pier_top, port_top, ILMET_BEIGE)
		_soffit(_rect((u0 + u1) * 0.5, port_depth * 0.5 + 0.02, bw * 0.5, port_depth * 0.5 - 0.02),
				port_pier_top, ILMET_BEIGE.darkened(0.24))
		kit_face(port_depth)
		kit_ledge(u0 - 0.08, u1 + 0.08, port_top - 0.28, 0.32, ILMET_FRAME, 0.10)
		var pcols := kit_rhythm(u0 + 0.8, u1 - 0.8, [1, 1, 1, 1])
		kit_casements(pcols, [g + 8.4, g + 11.7], 2.0, 0.72, ILMET_FRAME, ILMET_GLASS,
				Bars.NONE, true)
		kit_face(0.0)

	# West chamfered prow (p_nw -> p_w_prow): silver-blue curtain wall with corner piers (ilmet_h135).
	var ww_e := (p_w_prow - p_nw).normalized()
	var ww_out := Vector2(ww_e.y, -ww_e.x)
	if ww_out.x > 0.0:
		ww_out = -ww_out
	var ww_w := kit_front_out(p_nw, p_w_prow, ww_out)
	kit_flat(0.0)  # Profile: office_late
	kit_night("office_late", wp_h)
	kit_curtain(0.3, ww_w - 0.3, g + 0.2, wp_top - 0.35, 2.4, 3.70,
			ILMET_POD_GLASS, ILMET_FRAME.darkened(0.06), ILMET_FRAME)

	# West podium back faces (non-hero; 3D views ilmet_h000 / ilmet_h045 show cream walls + banded court glass).
	var ws_e := (p_s_mid - p_sw).normalized()
	var ws_out := Vector2(ws_e.y, -ws_e.x)
	if ws_out.y < 0.0:
		ws_out = -ws_out
	var ws_w := kit_front_out(p_sw, p_s_mid, ws_out)
	kit_flat(0.0)  # Profile: office_late
	kit_night("office_late", wp_h)
	var scols := kit_rhythm(1.2, ws_w - 1.2, [1, 1, 1, 1, -1.5, 1, 1, 1, 1])
	kit_panes(scols, [g + 11.4, g + 15.0, g + 18.6], 1.5, 1.8, ILMET_GLASS)
	# Courtyard glass ribbon wall adjacent to tower with pale cream spandrels (ilmet_h000).
	var wc_e := (p_court_e - p_court_w).normalized()
	var wc_out := Vector2(wc_e.y, -wc_e.x)
	if wc_out.y < 0.0:
		wc_out = -wc_out
	var wc_w := kit_front_out(p_court_w, p_court_e, wc_out)
	kit_flat(0.0)  # Profile: office_late
	kit_night("office_late", wp_h)
	kit_curtain(0.3, wc_w - 0.3, g + 4.0, wp_top - 0.35, 2.6, 3.70,
			ILMET_POD_GLASS, ILMET_CREAM, ILMET_FRAME)

	# Stepped terracotta-north / cream-south rooftop attic screen close to north edge (Mapillary 1455288591656310, 3D h135/h180).
	var attic_specs := [
		[7.5, 15.5, 2.4, 8.2, 26.8],
		[15.5, 25.0, 1.6, 8.0, 28.0],
		[25.0, 34.5, 1.2, 7.6, 28.8],
		[34.5, 42.5, 2.0, 7.2, 27.4],
	]
	for sp: Array in attic_specs:
		var a0 := p_nw + wn_dir * float(sp[0]) + wn_in * float(sp[2])
		var a1 := p_nw + wn_dir * float(sp[1]) + wn_in * float(sp[2])
		var a2 := p_nw + wn_dir * float(sp[1]) + wn_in * float(sp[3])
		var a3 := p_nw + wn_dir * float(sp[0]) + wn_in * float(sp[3])
		var aring := kit_ccw(PackedVector2Array([a0, a1, a2, a3]))
		_prism(aring, wp_top, g + float(sp[4]), ILMET_CREAM, ILMET_ROOF.lightened(0.06), M_STONE, M_STONE)
		var aw := kit_front_out(a0, a1, wn_out)
		_kquad(0.0, aw, wp_top, g + float(sp[4]), 0.04, ILMET_SPANDREL)
		kit_ledge(-0.04, aw + 0.04, g + float(sp[4]) - 0.22, 0.24, ILMET_FRAME, 0.08)
	# Two cooling louver / skylight banks between the attic screen and the tower (ilmet_top.png).
	for lx: float in [29.5, 37.0]:
		var l0 := p_nw + wn_dir * lx + wn_in * 8.4
		var l1 := p_nw + wn_dir * (lx + 6.4) + wn_in * 8.4
		var l2 := p_nw + wn_dir * (lx + 6.4) + wn_in * 15.2
		var l3 := p_nw + wn_dir * lx + wn_in * 15.2
		var lring := kit_ccw(PackedVector2Array([l0, l1, l2, l3]))
		_prism(lring, wp_top, wp_top + 1.35, ILMET_FRAME.darkened(0.12), ILMET_PIER, M_STONE, M_STONE)

	# Elongated octagonal glazed atrium skylight on west podium roof (ilmet_top, ilmet_h045, ilmet_h090).
	var sky_c := p_nw + wn_dir * 13.5 + wn_in * 16.8
	var sky_oct := PackedVector2Array()
	for k in 8:
		var ang := TAU * (float(k) + 0.5) / 8.0
		sky_oct.append(sky_c + wn_dir * (cos(ang) * 6.2) + wn_in * (sin(ang) * 4.4))
	sky_oct = kit_ccw(sky_oct)
	_prism(sky_oct, wp_top, wp_top + 1.0, ILMET_CREAM, none, M_STONE)
	var sky_top := PackedVector2Array()
	for q: Vector2 in sky_oct:
		sky_top.append(sky_c.lerp(q, 0.26))
	_mode = M_GLASS_ROOF + 0.75
	_frustum(sky_oct, wp_top + 1.0, sky_top, wp_top + 2.6, ILMET_POD_GLASS, ILMET_POD_GLASS.lightened(0.08))
	_mode = M_STONE
	for k in 8:
		var a := sky_oct[k]
		var b := sky_top[k]
		_beam(Vector3(a.x, wp_top + 1.02, a.y), Vector3(b.x, wp_top + 2.62, b.y), 0.13, ILMET_FRAME, false)

	# --- 2. East Podium Wing along Al. Jana Pawła II (6 storeys south / 22.8 m stepping to 5 north / 19.2 m) ---
	var ep_lo_h := 19.2
	var ep_hi_h := 22.8
	var ep_lo_top := g + ep_lo_h
	var ep_hi_top := g + ep_hi_h
	var ep_ring := kit_ccw(PackedVector2Array([
		p_e_n, p_e_s, p_se_b, _ilmet_pt(10.5, -12.0), _ilmet_pt(10.5, 4.1)
	]))
	_prism(ep_ring, base, ep_lo_top, ILMET_BEIGE, ILMET_ROOF, M_STONE, M_STONE)
	# 6th-storey beige step on the south 58% of the east podium (SV h247, h207, 3D h225).
	var p_e_step := p_e_s.lerp(p_e_n, 0.58)
	var ep_hi_ring := kit_ccw(PackedVector2Array([
		p_e_step, p_e_s, p_se_b, _ilmet_pt(10.5, -12.0), _ilmet_pt(10.5, -2.2)
	]))
	_prism(ep_hi_ring, ep_lo_top, ep_hi_top, ILMET_BEIGE, ILMET_ROOF, M_STONE, M_STONE)
	_parapet(ep_hi_ring, ep_hi_top, 0.65, ILMET_FRAME)
	# North 5th-storey terracotta step recessed slightly behind the 5-storey beige edge (SV h247, 3D h225).
	var ep_n_ter := kit_ccw(PackedVector2Array([
		p_e_n, p_e_step, _ilmet_pt(10.5, -2.2), _ilmet_pt(10.5, 4.1)
	]))
	_prism(ep_n_ter, ep_lo_top, g + 22.2, ILMET_SPANDREL, ILMET_ROOF, M_STONE, M_STONE)

	# Hero east facade along Al. Jana Pawła II (Street View h247, h207, Mapillary 1028155143346613).
	var ep_e := (p_e_s - p_e_n).normalized()
	var ep_out := Vector2(ep_e.y, -ep_e.x)
	if ep_out.x < 0.0:
		ep_out = -ep_out
	var ep_w := kit_front_out(p_e_n, p_e_s, ep_out)
	var north_left := _o.distance_to(p_e_n) < _o.distance_to(p_e_s)
	var step_u := ep_w * 0.42 if north_left else ep_w * 0.58
	kit_flat(0.0)  # Profile: office_late
	kit_night("office_late", ep_hi_h)
	# Vertical dark-grey stone shadow seam beside the blue-glass south neighbour.
	var seam_u := ep_w - 0.55 if north_left else 0.55
	_kquad(seam_u - 0.45, seam_u + 0.45, g, ep_hi_top, 0.03, ILMET_PIER)
	# Tall 2-storey dark-grey smooth stone corner pier near the NE curve (SV h247, Mapillary 1408529587770294).
	var pier_u0 := 0.4 if north_left else ep_w - 4.4
	var pier_u1 := 4.4 if north_left else ep_w - 0.4
	_kquad(pier_u0, pier_u1, g, g + 7.8, 0.035, ILMET_PIER)
	_kquad(pier_u0, pier_u1, g + 7.6, g + 7.8, 0.06, KIT_SHADE)
	# South body range (between the dark-grey pier and the south neighbour seam).
	var sb0 := (pier_u1 + 0.5) if north_left else 1.2
	var sb1 := (ep_w - 1.2) if north_left else (pier_u0 - 0.5)
	# Ground floor: 2 narrow south bays + wide recessed glazed entrance lobby next to the dark pier (SV h247, Mapillary 1028155143346613).
	var ent_u0 := sb0 if north_left else lerpf(sb0, sb1, 0.36)
	var ent_u1 := lerpf(sb0, sb1, 0.64) if north_left else sb1
	var shp_u0 := lerpf(sb0, sb1, 0.68) if north_left else sb0
	var shp_u1 := sb1 if north_left else lerpf(sb0, sb1, 0.32)
	kit_lobby(ent_u0 + 0.15, ent_u1 - 0.15, 3.65, ILMET_LOBBY, false)
	for k in 5:
		var mu := lerpf(ent_u0 + 0.15, ent_u1 - 0.15, float(k) / 4.0)
		_kquad(mu - 0.06, mu + 0.06, g + 0.1, g + 3.54, 0.15, ILMET_PIER)
	_kquad(ent_u0, ent_u1, g + 3.55, g + 3.85, 0.15, KIT_SHADE)
	kit_shop_band(shp_u0, shp_u1, g + 0.2, g + 3.7, 2.6, ILMET_GLASS)
	# 1st floor: 5 tall rectangular windows grouped 2 + 3 (SV h247, h207).
	var r1_pat := [1, 1, 1, -0.45, 1, 1] if north_left else [1, 1, -0.45, 1, 1, 1]
	var r1_cols := kit_rhythm(sb0 + 0.3, sb1 - 0.3, r1_pat)
	kit_casements(r1_cols, [g + 4.35], 3.05, 0.88, ILMET_PIER, ILMET_GLASS, Bars.MULLION, true)
	# 2nd, 3rd, 4th floors: paired square punched windows (10 / 8 / 6 bays across, SV h247 & h207).
	var sq_rows := [
		[8.6, 0.4, [1, 1, -0.42, 1, 1, -0.42, 1, 1, -0.42, 1, 1, -0.42, 1, 1]],
		[12.1, 5.2, [1, 1, -0.42, 1, 1, -0.42, 1, 1, -0.42, 1, 1]],
		[15.6, 9.2, [1, 1, -0.42, 1, 1, -0.42, 1, 1]],
	]
	for sr: Array in sq_rows:
		var cut_n: float = sr[1]
		var r0 := maxf(cut_n + 0.35, 0.5) if north_left else 1.2
		var r1 := (ep_w - 1.2) if north_left else minf(ep_w - cut_n - 0.35, ep_w - 0.5)
		var rcols := kit_rhythm(r0, r1, sr[2])
		kit_casements(rcols, [g + float(sr[0])], 1.95, 0.62, ILMET_FRAME, ILMET_GLASS, Bars.NONE, true)
	# Subtle horizontal sandstone course ledges between storeys (SV h247).
	for ly: float in [8.0, 11.5, 15.0, 18.6]:
		var l0 := 0.2 if north_left else 1.15
		var l1 := (ep_w - 1.15) if north_left else (ep_w - 0.2)
		kit_ledge(l0, l1, g + ly, 0.15, ILMET_BEIGE.lightened(0.08), 0.05)
	# Diagonal terracotta ribbon step-in at the north end of floors 3-5 (SV h247, 3D h225).
	var diag_runs := [
		[0.0, 5.0, 11.8, 3.0],
		[0.0, 9.0, 15.3, 3.0],
	]
	for dr: Array in diag_runs:
		var d0 := float(dr[0]) if north_left else ep_w - float(dr[1])
		var d1 := float(dr[1]) if north_left else ep_w - float(dr[0])
		_kquad(d0, d1, g + float(dr[2]), g + float(dr[2]) + float(dr[3]), 0.03, ILMET_SPANDREL)
		kit_face(0.04)
		kit_ribbon(d0 + 0.2, d1 - 0.2, g + float(dr[2]) + 0.85, 1.85, 2.0, ILMET_MULLION, ILMET_GLASS)
		kit_face(0.0)
	# Floor 5 north terracotta ribbon directly on the stepped ep_n_ter prism (19.2..22.2 m).
	var r5_0 := 0.2 if north_left else step_u + 0.2
	var r5_1 := step_u - 0.2 if north_left else ep_w - 0.2
	kit_ribbon(r5_0, r5_1, g + 19.95, 1.85, 2.0, ILMET_MULLION, ILMET_GLASS)
	# 5th floor far-south 3-window strip on the 6-storey beige step (SV h247, h207).
	var top_u0 := (ep_w - 6.6) if north_left else 1.3
	var top_u1 := (ep_w - 1.3) if north_left else 6.6
	var top_cols := kit_rhythm(top_u0, top_u1, [1, 1, 1])
	kit_casements(top_cols, [g + 19.7], 1.85, 0.65, ILMET_PIER, ILMET_GLASS, Bars.NONE, true)

	# --- 3. Tower Rear Rectangular Shaft (0 to 84.0 m, 22 storeys) ---
	var sh_y := g + 61.0   # 16th-storey cylinder shoulder
	var tw_top := g + 84.0 # 22nd-storey main terracotta parapet
	var tw_rear := kit_ccw(PackedVector2Array([tw_sw, tw_se, tw_ne, tw_nw]))
	# Flat west, south and east walls in office-lit muted terracotta punched-window skin (3D face071, face341, SV h247).
	_prism(tw_rear, base, tw_top, ILMET_TERRA, ILMET_ROOF, punched_off, M_STONE)
	_parapet(tw_rear, tw_top, 0.85, ILMET_TERRA)

	# South face pale cream-beige vertical central stripe (3D face341, h000): ~1/3 width, rises continuously into crown.
	var s_stripe := kit_ccw(PackedVector2Array([
		_ilmet_pt(-4.2, -12.35), _ilmet_pt(3.6, -12.35),
		_ilmet_pt(3.6, -11.8), _ilmet_pt(-4.2, -11.8)
	]))
	_prism(s_stripe, base, tw_top, ILMET_CREAM, none, punched_off)

	# --- 4. Tower Semicircular NE Cylinder (0 to 61.0 m, 16 storeys) ---
	var cyl_arc := _ilmet_arc(-0.3, 4.2, 11.4, 8, 0.0, PI)  # east (0) through north (PI/2) to west (PI)
	var cyl_poly := PackedVector2Array(cyl_arc)
	cyl_poly.append(_ilmet_pt(-11.7, 4.0))
	cyl_poly.append(_ilmet_pt(11.1, 4.0))
	cyl_poly = kit_ccw(cyl_poly)
	_prism(cyl_poly, base, sh_y, ILMET_SPANDREL, ILMET_ROOF, M_STONE, M_STONE)
	# Crisp shoulder parapet & pale coping ring at 61 m.
	kit_ledge_ring(cyl_poly, sh_y - 0.15, 0.70, ILMET_SPANDREL, 0.14)
	kit_ledge_ring(cyl_poly, sh_y + 0.55, 0.18, ILMET_FRAME, 0.18)

	# Dress each of the 8 curved NE facets: flush double-height glazed lobby + 14 glass ribbons / 15 terracotta bands.
	var cyl_c := _ilmet_pt(-0.3, 4.2)
	for i in 8:
		var a := cyl_arc[i]
		var b := cyl_arc[i + 1]
		var out := ((a + b) * 0.5 - cyl_c).normalized()
		var fw := kit_front_out(a, b, out)
		kit_flat(0.0)  # Profile: office_late
		kit_night("office_late", 61.0)
		# Ground floor (0 to 3.9 m): warm-white curved entrance lobby glass (M_PAVILION, all night) with metallic mullions.
		kit_lobby(0.06, fw - 0.06, 3.84, ILMET_LOBBY, false)
		for mu: float in [0.06, fw * 0.34, fw * 0.66, fw - 0.06]:
			_kquad(mu - 0.06, mu + 0.06, g + 0.1, g + 3.84, 0.15, ILMET_MULLION)
		# Mid transom bar between ground lobby and 1st-floor mezzanine glazing (no projecting canopy per photos).
		_kquad(0.0, fw, g + 3.86, g + 4.16, 0.15, ILMET_MULLION)
		# 1st floor mezzanine curved glass (4.18 to 7.65 m): flush curtain ribbon aligned to lobby mullions.
		kit_ribbon(0.05, fw - 0.05, g + 4.25, 3.30, fw / 3.0, ILMET_MULLION, ILMET_GLASS)
		# Storeys 2..15 (7.8 to 60.8 m, 14 glass ribbons / 15 terracotta spandrel bands, ~50/50 ratio per SV h287 & Mapillary 1413430733862787).
		var band_step := (sh_y - 0.2 - (g + 7.8)) / 14.0
		for fl in 14:
			var ry := g + 7.8 + float(fl) * band_step + band_step * 0.44
			var rstep := fw * 0.5 if fl < 4 else fw * 1.1
			kit_ribbon(0.03, fw - 0.03, ry, band_step * 0.52, rstep, ILMET_MULLION, ILMET_GLASS)

	# --- 5. Upper Stepped Curved Drum (61.0 to 84.0 m, 6 storeys) & Slim Vertical Glass Bay (61.0 to 89.5 m) ---
	var up_arc := _ilmet_arc(0.5, 4.2, 8.2, 6, 0.0, PI)
	var up_poly := PackedVector2Array(up_arc)
	up_poly.append(_ilmet_pt(-7.7, 3.9))
	up_poly.append(_ilmet_pt(8.7, 3.9))
	up_poly = kit_ccw(up_poly)
	_prism(up_poly, sh_y, tw_top, ILMET_SPANDREL, ILMET_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(up_poly, tw_top - 0.1, 0.85, ILMET_SPANDREL, 0.12)
	var up_c := _ilmet_pt(0.5, 4.2)
	for i in 6:
		var a := up_arc[i]
		var b := up_arc[i + 1]
		var out := ((a + b) * 0.5 - up_c).normalized()
		var fw := kit_front_out(a, b, out)
		kit_flat(0.0)  # Profile: office_late
		kit_night("office_late", 84.0)
		var u_step := (tw_top - 0.2 - (sh_y + 0.25)) / 6.0
		for fl in 6:
			var ry := sh_y + 0.25 + float(fl) * u_step + u_step * 0.42
			kit_ribbon(0.03, fw - 0.03, ry, u_step * 0.52, fw * 1.1, ILMET_MULLION, ILMET_GLASS)

	# Slim projecting vertical blue-grey glass bay on the upper NE nose (61.0 to 89.5 m; SV h247, 3D face161).
	var vbay := kit_ccw(PackedVector2Array([
		_ilmet_pt(-0.4, 4.5), _ilmet_pt(2.8, 4.5),
		_ilmet_pt(2.8, 13.4), _ilmet_pt(-0.4, 13.4)
	]))
	_prism(vbay, sh_y, g + 89.5, ILMET_POD_GLASS, ILMET_ROOF, bay_off, M_STONE)

	# --- 6. Tower Roof Step, Pale Mechanical Crown (84.0 to 97.5 m) & Aviation Beacons ---
	# Slight east-half roof deck step (ilmet_top.png).
	var e_deck := kit_ccw(PackedVector2Array([
		_ilmet_pt(-0.6, -11.8), _ilmet_pt(10.5, -11.8),
		_ilmet_pt(10.5, 4.1), _ilmet_pt(-0.6, 4.1)
	]))
	_prism(e_deck, tw_top, tw_top + 1.2, ILMET_TERRA, ILMET_ROOF.lightened(0.05), M_STONE, M_STONE)
	# Main pale cream-beige mechanical crown continuing the south stripe up to 95.0 m (3D face341, face071, face161).
	var ph_main := kit_ccw(PackedVector2Array([
		_ilmet_pt(-4.2, -12.35), _ilmet_pt(3.8, -12.35),
		_ilmet_pt(3.8, 4.2), _ilmet_pt(-4.2, 4.2)
	]))
	_prism(ph_main, tw_top, g + 95.0, ILMET_CREAM, ILMET_ROOF.lightened(0.06), M_STONE, M_STONE)
	# Central-south stepped mechanical / former star plinth box to 97.5 m + smaller north rooftop plant box (ilmet_top.png, face341).
	var ph_hi := kit_ccw(PackedVector2Array([
		_ilmet_pt(-3.3, -10.8), _ilmet_pt(2.9, -10.8),
		_ilmet_pt(2.9, -1.6), _ilmet_pt(-3.3, -1.6)
	]))
	_prism(ph_hi, g + 95.0, g + 97.5, ILMET_CREAM.darkened(0.06), ILMET_PIER, M_STONE, M_STONE)
	var ph_plant := kit_ccw(PackedVector2Array([
		_ilmet_pt(-2.4, 0.6), _ilmet_pt(2.2, 0.6),
		_ilmet_pt(2.2, 3.6), _ilmet_pt(-2.4, 3.6)
	]))
	_prism(ph_plant, g + 95.0, g + 96.8, ILMET_FRAME.darkened(0.08), ILMET_ROOF, M_STONE, M_STONE)
	# North grey-beige mechanical fin extension meeting the vertical glass bay (3D face161, ilmet_top).
	var ph_n_box := kit_ccw(PackedVector2Array([
		_ilmet_pt(-3.0, 4.2), _ilmet_pt(3.0, 4.2),
		_ilmet_pt(3.0, 9.2), _ilmet_pt(-3.0, 9.2)
	]))
	_prism(ph_n_box, tw_top, g + 92.2, ILMET_FRAME.darkened(0.10), ILMET_ROOF, M_STONE, M_STONE)

	# Steady red aviation beacons seated on the crown and main roof corners (all night, M_LAMP).
	var av_pts := [
		Vector3(_ilmet_pt(-3.0, -10.4).x, g + 97.78, _ilmet_pt(-3.0, -10.4).y),
		Vector3(_ilmet_pt(2.6, -10.4).x, g + 97.78, _ilmet_pt(2.6, -10.4).y),
		Vector3(_ilmet_pt(3.3, 3.8).x, g + 95.28, _ilmet_pt(3.3, 3.8).y),
		Vector3(_ilmet_pt(-10.8, -11.6).x, tw_top + 0.28, _ilmet_pt(-10.8, -11.6).y),
	]
	kit_aviation(av_pts, 0.58)


# --- Atlas Tower (Al. Jerozolimskie 123A, 1999, 116 m) ----------------------------------------

## Rebuilt 2026-12-20 from Street View, Mapillary, Commons, fotopolska and GUGiK orthophoto
## (spec docs/landmarks/specs/atlas-tower.md). White ceramic-tiled podium with a proud flat
## mirror-blue entrance bay and recessed 2-storey glazed ground/first floor curving at the NE
## corner; 112 m main shaft with a dark mirror-blue NNW cylinder topped by three overhanging
## white ring spandrels, a wide west curtain wall framed by white piers, a symmetric south face,
## and a stepped 116 m east wing with three slim north slots and one wide south bay. The 112 m
## NNW roof and 112-116 m crown drum stay exact for `level26_club`.
const ATLAS_WHITE := Color("#e7e9e5")        # ceramic tile piers and podium walls (commons_2019, SV h154)
const ATLAS_CURTAIN := Color("#244b86")      # west/south curtain walls and east wide bay (S_DARK grid)
const ATLAS_MIRROR := Color("#1d3c6e")       # NNW mirror-blue cylinder and slim dark slots (commons_2026)
const ATLAS_ENTRANCE := Color("#2b62b0")     # proud bright-blue avenue entrance glass (SV h154)
const ATLAS_SHOP := Color("#2a4d70")         # 2-storey podium ground-floor glazing (SV h154, h114)
const ATLAS_STEEL := Color("#252c35")        # ATLAS TOWER lettering and entrance gable frame (SV h154)
const ATLAS_PLINTH := Color("#555a60")       # podium dark granite base plinth on side/back walls
const ATLAS_ROOF_GRAVEL := Color("#5a5d5f")  # 112 m shaft gravel roof (ortho.jpg)
const ATLAS_ROOF_EAST := Color("#9ea2a4")    # 116 m east plant roof membrane (ortho.jpg)
const ATLAS_DRUM_ROOF := Color("#d8dad7")    # 116 m club drum pale flat roof (ortho.jpg)
const ATLAS_PODIUM_H := 16.5
const ATLAS_PODIUM_SHOP_H := 7.0             # 2-storey recessed glazed ground+first floor (SV h154, h114)
const ATLAS_RING_Y0 := 101.0                 # 3 overhanging white rings + 2 dark bands, 101..112 m
const ATLAS_SHAFT_H := 112.0
const ATLAS_EAST_H := 116.0


func _atlas_clean_ring(poly: PackedVector2Array, min_edge: float) -> PackedVector2Array:
	var src := kit_ccw(poly)
	if src.size() <= 4:
		return src
	var out := PackedVector2Array()
	for p in src:
		if out.is_empty() or out[-1].distance_to(p) >= min_edge:
			out.append(p)
	if out.size() > 3 and out[0].distance_to(out[-1]) < min_edge * 0.6:
		out.remove_at(out.size() - 1)
	return kit_ccw(out)


## Builds the north Al. Jerozolimskie podium frontage, recessed 2-storey glazed base with
## curved NE corner column, square tile joints, proud flat mirror-blue entrance bay, dark
## triangular peaked canopy, and ATLAS TOWER entrance fascia (SV h154, h114, h194, Mapillary).
func _atlas_podium(pod_ring: PackedVector2Array, g: float) -> void:
	var keep := _mode
	var lobby_mode := M_PAVILION + 0.5
	var shop_y := g + ATLAS_PODIUM_SHOP_H
	var pod_top := g + ATLAS_PODIUM_H
	# Upper podium: white ceramic-tiled walls from y = 7.0 to 16.5 m round the whole outline,
	# plus full-height white wall down to ground on the west neighbour side and south back.
	var inset := Geometry2D.offset_polygon(pod_ring, -1.4, Geometry2D.JOIN_MITER)
	var shop_ring: PackedVector2Array = kit_ccw(inset[0]) if inset.size() == 1 else pod_ring
	# Upper white box (7.0..16.5 m) and roof cap at 16.5 m.
	_prism(pod_ring, shop_y, pod_top, ATLAS_WHITE, ATLAS_ROOF_EAST, M_STONE, M_STONE)
	# Recessed 2-storey glazed base (0..7.0 m) on the inset ring, with a mid-height transom band.
	for i in shop_ring.size():
		var a := shop_ring[i]
		var b := shop_ring[(i + 1) % shop_ring.size()]
		var out := _out(shop_ring, a, b)
		var is_street := out.y < 0.25 or out.x > 0.35
		_mode = lobby_mode if is_street else M_STONE
		_wall(a, b, g - 0.4, shop_y, out, ATLAS_SHOP if is_street else ATLAS_WHITE)
		if is_street:
			# Crisp dark horizontal transom between ground and first floor (~3.6 m) and top soffit shade.
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			_kquad(0.0, w, g + 3.45, g + 3.85, 0.04, ATLAS_STEEL)
			_kquad(0.0, w, shop_y - 0.35, shop_y, 0.04, ATLAS_STEEL)
		else:
			# West/south podium side/back wall: dark granite plinth strip at pavement level.
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			_kquad(0.0, w, g, g + 0.8, 0.04, ATLAS_PLINTH)
	# Soffit under the cantilevered upper white podium: exact non-overlapping difference pod_ring \ shop_ring.
	_mode = M_STONE
	var soffit_col := ATLAS_WHITE.darkened(0.26)
	for piece: PackedVector2Array in Geometry2D.clip_polygons(pod_ring, shop_ring):
		if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
			continue
		var idx := Geometry2D.triangulate_polygon(piece)
		for k in range(0, idx.size(), 3):
			var p0 := piece[idx[k]]
			var p1 := piece[idx[k + 1]]
			var p2 := piece[idx[k + 2]]
			_tri(Vector3(p0.x, shop_y, p0.y), Vector3(p2.x, shop_y, p2.y), Vector3(p1.x, shop_y, p1.y),
					Vector3.DOWN, soffit_col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	# Low white roof parapet around the 16.5 m podium roof rim.
	kit_ledge_ring(pod_ring, pod_top, 0.55, ATLAS_WHITE, 0.06)
	# Straight north avenue front: (-2256.9, 999.0) -> (-2230.4, 990.0), ~28.0 m facing NNW.
	var nw_pt := Vector2(-2256.9, 999.0)
	var ne_pt := Vector2(-2230.4, 990.0)
	var ave_out := Vector2(-0.324, -0.946).normalized()
	var ave_w := kit_front_out(nw_pt, ne_pt, ave_out)
	kit_face(0.0)
	# Ensure local u=0 is NW (west end, by Jerozolimskie 125) and u=ave_w is NE (curved corner).
	var flipped := _o.distance_to(ne_pt) < _o.distance_to(nw_pt)
	# Entrance bay sits centred at u ~ 13.8 m (width 6.6 m: 10.5..17.1 m from NW corner).
	var e0 := ave_w - 17.1 if flipped else 10.5
	var e1 := ave_w - 10.5 if flipped else 17.1
	var em := (e0 + e1) * 0.5
	# Square ceramic tile grid on both upper white podium wings flanking the entrance bay.
	kit_joints(0.2, e0 - 0.1, shop_y + 0.1, pod_top - 0.1, 1.65, 1.65, ATLAS_WHITE)
	kit_joints(e1 + 0.1, ave_w - 0.2, shop_y + 0.1, pod_top - 0.1, 1.65, 1.65, ATLAS_WHITE)
	# Freestanding white square corner column tucked cleanly under the NE overhang soffit (SV h114, h154).
	var col_u := 1.0 if flipped else ave_w - 1.0
	_kbox(col_u - 0.50, col_u + 0.50, -1.30, -0.25, g - 0.4, shop_y, ATLAS_WHITE)
	# Proud flat mirror-blue entrance bay (v = 0..0.75 m, y = 5.3..17.5 m, 1 m taller than podium).
	var bay_top := g + 17.5
	var fascia_y0 := g + 4.0
	var fascia_y1 := g + 5.3
	_kbox(e0, e1, -1.45, 0.75, fascia_y1, bay_top, ATLAS_ENTRANCE, M_STONE)
	# Front face of the blue entrance bay: 4x4 bright reflective blue curtain grid (dark reflective
	# glass at night with two cool-lit atrium panes so the night ladder stays clean over the lit lobby).
	kit_face(0.75)
	kit_curtain_grid(e0 + 0.08, e1 - 0.08,
			[fascia_y1 + 0.08, g + 8.3, g + 11.35, g + 14.4, bay_top - 0.08],
			4, ATLAS_ENTRANCE, ATLAS_STEEL, [Vector2i(1, 0), Vector2i(2, 0)],
			M_PAVILION + 0.9375, 0.09, 0.10, false, M_PAVILION + 0.96875)
	# White horizontal entrance fascia (y = 4.0..5.3 m) + flanking white portal piers (y = 0..4.0 m).
	kit_face(0.0)
	_kbox(e0, e1, -1.45, 0.75, fascia_y0, fascia_y1, ATLAS_WHITE)
	_kbox(e0, e0 + 0.9, -1.45, 0.75, g - 0.4, fascia_y0, ATLAS_WHITE)
	_kbox(e1 - 0.9, e1, -1.45, 0.75, g - 0.4, fascia_y0, ATLAS_WHITE)
	# ATLAS TOWER dark steel lettering on the white entrance fascia.
	kit_face(0.75)
	kit_letters("ATLAS TOWER", em, fascia_y0 + 0.25, 0.80, ATLAS_STEEL, M_STONE, true)
	# Dark triangular peaked glass canopy sitting over the entrance fascia (SV h154, Mapillary).
	var p_l := _w(e0 + 0.7, 0.75 + 0.45)
	var p_r := _w(e1 - 0.7, 0.75 + 0.45)
	var p_t := _w(em, 0.75 + 0.45)
	var b_l := _w(e0 + 0.7, 0.75)
	var b_r := _w(e1 - 0.7, 0.75)
	var b_t := _w(em, 0.75)
	var peak_y := fascia_y1 + 2.2
	var nf := Vector3(_b.x, 0.0, _b.y)
	_mode = M_STONE
	_tri(Vector3(p_l.x, fascia_y1, p_l.y), Vector3(p_r.x, fascia_y1, p_r.y),
			Vector3(p_t.x, peak_y, p_t.y), nf, ATLAS_STEEL,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# Two sloped roof cheeks closing the triangular peak back to the blue entrance glass.
	var sl_n := (Vector3(p_t.x - p_l.x, peak_y - fascia_y1, p_t.y - p_l.y).cross(Vector3(b_l.x - p_l.x, 0.0, b_l.y - p_l.y))).normalized()
	if sl_n.y < 0.0:
		sl_n = -sl_n
	_quad(Vector3(p_l.x, fascia_y1, p_l.y), Vector3(p_t.x, peak_y, p_t.y),
			Vector3(b_t.x, peak_y, b_t.y), Vector3(b_l.x, fascia_y1, b_l.y), sl_n, ATLAS_STEEL)
	var sr_n := (Vector3(p_r.x - p_t.x, fascia_y1 - peak_y, p_r.y - p_t.y).cross(Vector3(b_t.x - p_t.x, 0.0, b_t.y - p_t.y))).normalized()
	if sr_n.y < 0.0:
		sr_n = -sr_n
	_quad(Vector3(p_t.x, peak_y, p_t.y), Vector3(p_r.x, fascia_y1, p_r.y),
			Vector3(b_r.x, fascia_y1, b_r.y), Vector3(b_t.x, peak_y, b_t.y), sr_n, ATLAS_STEEL)
	# Recessed entrance lobby doors (cool lit M_PAVILION + 0.5) inside the portal.
	kit_face(0.0)
	kit_lobby(e0 + 0.9, e1 - 0.9, ATLAS_PODIUM_SHOP_H - 3.0, ATLAS_SHOP)
	_mode = keep


## Rooftop plant boxes, chiller rows and aviation lamps (ortho.jpg, commons_2026.jpg), keeping the
## NNW 112 m terrace completely clear for `level26_club`.
func _atlas_roof_plant(g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	# Two compact plant boxes on the south half of the 112 m roof (z ~ 1031..1040, behind the drum).
	var y112 := g + ATLAS_SHAFT_H
	var south_dir := Vector2(-0.324, -0.946).normalized()
	kit_front_out(Vector2(-2237.5, 1036.0), Vector2(-2227.5, 1039.2), south_dir)
	_kbox(0.5, 3.8, -3.5, -0.5, y112, y112 + 2.8, Color("#c8cbc7"))
	_kbox(4.8, 8.2, -3.0, -0.5, y112, y112 + 2.2, Color("#989c9e"))
	# Two rows of rooftop chiller units on the 116 m east block roof (ortho.jpg).
	var y116 := g + ATLAS_EAST_H
	var east_out := Vector2(0.942, 0.335).normalized()
	kit_front_out(Vector2(-2212.5, 1012.0), Vector2(-2208.0, 1025.0), east_out)
	for k in 3:
		var u0 := 1.2 + float(k) * 3.8
		_kbox(u0, u0 + 3.0, -4.6, -2.8, y116, y116 + 1.9, Color("#7c8186"))
		_kbox(u0, u0 + 3.0, -7.4, -5.6, y116, y116 + 1.9, Color("#8a8f94"))
	# Steady red aviation warning lamps seated at the two outer corners of the 116 m east block.
	kit_aviation([Vector3(-2211.1, y116 + 0.30, 1007.8), Vector3(-2205.8, y116 + 0.30, 1027.3)], 0.55)
	_mode = keep


func _build_atlas_tower(zone: PackedVector2Array, _spec: Dictionary) -> void:
	_g = _ground_under(zone)
	var g := _g
	var parts := _parts_in(zone, func(b: Dictionary) -> bool: return float(b["h"]) > float(b["mh"]) + 0.5)
	var podium := PackedVector2Array()
	var shaft := PackedVector2Array()
	var east := PackedVector2Array()
	var drum := PackedVector2Array()
	var best_p := 0.0
	var best_s := 0.0
	var best_e := 0.0
	var best_d := 0.0
	for b in parts:
		var poly := _pts(b["p"])
		if poly.size() < 3:
			continue
		var a := absf(_area(poly))
		var h := float(b["h"])
		var mh := float(b["mh"])
		if mh < 1.0 and h < 30.0 and a > best_p:
			best_p = a
			podium = poly
		elif mh >= 60.0 and h >= 114.0 and a > best_d:
			best_d = a
			drum = poly
		elif mh < 30.0 and h >= 110.0 and h < 114.0 and a > best_s:
			best_s = a
			shaft = poly
		elif mh < 30.0 and h >= 114.0 and a > best_e:
			best_e = a
			east = poly
	if podium.size() < 3 or shaft.size() < 3 or east.size() < 3:
		push_warning("landmarks: Atlas Tower mapped parts missing")
		return
	var pod_ring := _atlas_clean_ring(podium, 1.8)
	var shaft_ccw := kit_ccw(shaft)
	var east_ccw := kit_ccw(east)
	var drum_ccw := kit_ccw(drum) if drum.size() >= 3 else PackedVector2Array()
	var drum_c := _centre(drum_ccw) if drum_ccw.size() >= 3 else Vector2(-2230.2, 1016.5)
	var drum_r := 0.0
	for q in drum_ccw:
		drum_r = maxf(drum_r, q.distance_to(drum_c))
	var cyl_c := Vector2(-2235.8, 1007.4)
	var mirror_skin := M_SKIN + float(S_MIRROR) / 16.0
	var grid_skin := M_SKIN + float(S_DARK) / 16.0
	var pod_top := g + ATLAS_PODIUM_H
	var shaft_top := g + ATLAS_SHAFT_H
	var east_top := g + ATLAS_EAST_H
	# Colliders on the podium and shaft footprints as the map had them.
	_collide(pod_ring)
	_collide(shaft_ccw)
	# Profile: skin (dark glass shaft with shader office lights; podium lobby M_PAVILION + 0.5).
	# 1. Podium: white ceramic-tiled upper block over recessed 2-storey glazed base + proud entrance bay.
	_atlas_podium(pod_ring, g)
	# 2. Main 112 m shaft: walk outer perimeter edges, classifying each face from its geometry.
	var cyl_pts := PackedVector2Array()
	var run_cyl := 0.0
	var keep := _mode
	for i in shaft_ccw.size():
		var a := shaft_ccw[i]
		var b := shaft_ccw[(i + 1) % shaft_ccw.size()]
		var mid := (a + b) * 0.5
		if mid.distance_to(drum_c) < drum_r + 0.8:
			continue  # internal concave arc hugging the crown drum
		var out := _out(shaft_ccw, a, b)
		if Geometry2D.is_point_in_polygon(mid + out * 0.6, east_ccw):
			continue  # internal seam shared with the 116 m east block
		var el := a.distance_to(b)
		# A. Round NNW mirror-blue glass cylinder arc (16.5..101.0 m, topped by 3 white rings).
		var is_cyl := mid.y < 1005.6 and (mid - cyl_c).length() > 11.5 and (mid - cyl_c).length() < 16.5 and out.y < 0.25
		if is_cyl:
			_mode = mirror_skin
			_wall(a, b, pod_top, g + ATLAS_RING_Y0, out, ATLAS_MIRROR, run_cyl)
			run_cyl += el
			if cyl_pts.is_empty():
				cyl_pts.append(a)
			elif cyl_pts[-1].distance_to(a) > 0.05:
				cyl_pts.append(a)
			cyl_pts.append(b)
			continue
		# B. West face (facing WSW, out.x < -0.7):
		if out.x < -0.7:
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			if el > 20.0:
				# WSW 26.2 m wide blue curtain wall framed by 3.5 m white piers & 3.8 m header (commons_2019).
				kit_slotted_wall(0.0, w, pod_top, shaft_top, [[3.5, w - 3.5]],
						ATLAS_WHITE, ATLAS_CURTAIN, grid_skin, 3.8, 0.0, 0.45)
			elif el > 9.0:
				# Wide NW blank white pier carrying ATLAS TOWER in dark steel capitals (commons_2019).
				_mode = M_STONE
				_wall(a, b, pod_top, shaft_top, out, ATLAS_WHITE)
				kit_letters("ATLAS", w * 0.5, g + 89.5, 3.0, ATLAS_STEEL, M_STONE, false)
				kit_letters("TOWER", w * 0.5, g + 85.0, 2.4, ATLAS_STEEL, M_STONE, false)
			elif el > 2.8 and el < 4.5:
				# Deep recessed narrow vertical dark-glass slot between the two west piers (commons_2019).
				kit_slotted_wall(0.0, w, pod_top, shaft_top, [[0.15, w - 0.15]],
						ATLAS_WHITE, ATLAS_MIRROR, mirror_skin, 3.8, 0.0, 0.25)
			else:
				_mode = M_STONE
				_wall(a, b, pod_top, shaft_top, out, ATLAS_WHITE)
			continue
		# C. South face (facing SSE, out.y > 0.7 and z > 1036):
		if out.y > 0.7 and mid.y > 1036.0:
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			if el > 7.5:
				# Central 9.3 m medium-wide blue curtain wall (SV h339, fotopolska_307737).
				kit_slotted_wall(0.0, w, pod_top, shaft_top, [[0.5, w - 0.5]],
						ATLAS_WHITE, ATLAS_CURTAIN, grid_skin, 3.8, 0.0, 0.42)
			elif el > 2.52 and el < 4.2 and mid.x < -2231.0:
				# Left (SW) slim full-height dark vertical slot (SV h339, h299).
				kit_slotted_wall(0.0, w, pod_top, shaft_top, [[0.4, w - 0.4]],
						ATLAS_WHITE, ATLAS_MIRROR, mirror_skin, 3.8, 0.0, 0.35)
			elif el > 2.52 and el < 3.2 and mid.x > -2215.0:
				# Right (SE) slim full-height dark vertical slot (SV h339, h019).
				kit_slotted_wall(0.0, w, pod_top, shaft_top, [[0.35, w - 0.35]],
						ATLAS_WHITE, ATLAS_MIRROR, mirror_skin, 3.8, 0.0, 0.35)
			else:
				_mode = M_STONE
				_wall(a, b, pod_top, shaft_top, out, ATLAS_WHITE)
			continue
		# D. SE white return pier (facing ENE, z > 1030, L ~ 7.34 m): blank white with slim dark lower slot (SV h305).
		if out.x > 0.7 and mid.y > 1030.0 and el > 5.0:
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			_mode = M_STONE
			_wall(a, b, pod_top, shaft_top, out, ATLAS_WHITE)
			_kquad(w * 0.42, w * 0.56, pod_top, g + 46.0, 0.04, ATLAS_MIRROR, mirror_skin)
			continue
		# All other shaft return/pier edges (incl. east pier beside cylinder): crisp blank white M_STONE.
		_mode = M_STONE
		_wall(a, b, pod_top, shaft_top, out, ATLAS_WHITE)
	_mode = M_STONE
	_cap(shaft_ccw, shaft_top, ATLAS_ROOF_GRAVEL)
	# Three overhanging white ring spandrels on the top 11 m of the NNW cylinder (101 to 112 m).
	if cyl_pts.size() >= 2:
		kit_ring_spandrels(cyl_pts, cyl_c, g + ATLAS_RING_Y0, shaft_top, 3, 2.0,
				ATLAS_WHITE, 0.45, ATLAS_MIRROR, mirror_skin)
	# 3. East 116 m stepped block: two stepped ENE bays + white return walls + 112..116 m step above main roof.
	for i in east_ccw.size():
		var a := east_ccw[i]
		var b := east_ccw[(i + 1) % east_ccw.size()]
		var mid := (a + b) * 0.5
		var out := _out(east_ccw, a, b)
		if mid.distance_to(drum_c) < drum_r + 0.8:
			continue  # internal seam hugging the crown drum
		var el := a.distance_to(b)
		var over_shaft := Geometry2D.is_point_in_polygon(mid + out * 0.6, shaft_ccw)
		if over_shaft:
			_mode = M_STONE
			_wall(a, b, shaft_top, east_top, out, ATLAS_WHITE)
			continue
		# Northern stepped east bay (L ~ 8.5 m, z ~ 1007..1015): 3 slim full-height dark slots (commons_2026).
		if out.x > 0.7 and el > 7.5 and el < 9.5 and mid.y < 1016.0:
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			kit_slotted_wall(0.0, w, pod_top, east_top, [[1.3, 2.5], [3.5, 4.7], [5.7, 6.9]],
					ATLAS_WHITE, ATLAS_MIRROR, mirror_skin, 6.5, 0.0, 0.42)
			continue
		# Southern stepped east bay (L ~ 10.25 m, z ~ 1018..1027): 1 wide glass bay + ATLAS TOWER header + flared lower pier (commons_2026).
		if out.x > 0.7 and el > 9.5 and mid.y > 1016.0:
			var w := kit_front_out(a, b, out)
			kit_face(0.0)
			kit_slotted_wall(0.0, w, pod_top, east_top, [[2.6, w - 2.6]],
					ATLAS_WHITE, ATLAS_CURTAIN, grid_skin, 7.5, 0.0, 0.45)
			# Dark steel ATLAS TOWER letters on the 7.5 m white top header (v = 0.45 proud face).
			kit_face(0.45)
			kit_letters("ATLAS", w * 0.5, east_top - 3.5, 2.2, ATLAS_STEEL, M_STONE, false)
			kit_letters("TOWER", w * 0.5, east_top - 6.3, 1.8, ATLAS_STEEL, M_STONE, false)
			# Subtle flared/raked lower-base white pier apron along the south edge (commons_2026, SV h305).
			var south_end := _o.distance_to(Vector2(-2205.5, 1027.4)) < _o.distance_to(Vector2(-2209.1, 1017.8))
			var su0 := 2.6 if south_end else w - 2.6
			var su1 := 4.4 if south_end else w - 4.4
			var nf := Vector3(_b.x, 0.0, _b.y)
			var qa := _w(su0, 0.46)
			var qb := _w(su1, 0.46)
			_mode = M_STONE
			_tri(Vector3(qa.x, pod_top, qa.y), Vector3(qb.x, pod_top, qb.y),
					Vector3(qa.x, pod_top + 18.0, qa.y), nf, ATLAS_WHITE,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			continue
		_mode = M_STONE
		_wall(a, b, pod_top, east_top, out, ATLAS_WHITE)
	_mode = M_STONE
	_cap(east_ccw, east_top, ATLAS_ROOF_EAST)
	# 4. Crown drum (112 to 116 m): plain prism from mapped polygon so level26_club overlays cleanly.
	if drum_ccw.size() >= 3:
		var gd := _ground_under(drum_ccw)
		_prism(drum_ccw, shaft_top, gd + ATLAS_EAST_H, Color("#273a5f"), ATLAS_DRUM_ROOF, M_GLASS, M_STONE)
	# 5. Rooftop plant boxes, chiller rows and aviation lamps (keeping NNW terrace clear for Level 26).
	_atlas_roof_plant(g)
	_mode = keep


## The Westin's lift tube (3D Tiles 2026-12-24): dark green glass, flaring towards the ground, its
## top cut on a slant that rises to the hotel's side.
const WESTIN_TUBE_C := Vector2(-1870.0, -164.6)
const WESTIN_RADII := [Vector2(0.0, 12.0), Vector2(10.0, 10.8), Vector2(24.0, 9.5), Vector2(42.0, 8.5), Vector2(80.0, 8.0)]
const WESTIN_RISE := Vector2(-0.77, 0.64)
func _westin_tube(g: float, glass: Color) -> void:
	const SIDES := 20
	var circle := func(r: float) -> PackedVector2Array:
		return _circle(WESTIN_TUBE_C, r, SIDES)
	for k in WESTIN_RADII.size() - 1:
		var lo: Vector2 = WESTIN_RADII[k]
		var hi: Vector2 = WESTIN_RADII[k + 1]
		_mode = kit_glass_mode(GlassProfiles.UNIT)
		_frustum(circle.call(lo.y), g + lo.x - (0.4 if k == 0 else 0.0), circle.call(hi.y), g + hi.x, glass, Color.TRANSPARENT)
		_mode = M_STONE
		_louvres(circle.call(hi.y + 0.05), g + hi.x - 0.2, g + hi.x + 0.9, 1.0, 0.3, glass.lightened(0.25))
	var rim: PackedVector2Array = circle.call(WESTIN_RADII[-1].y)
	var top := func(q: Vector2) -> float:
		return g + 90.0 + (q - WESTIN_TUBE_C).dot(WESTIN_RISE) * 0.75
	_mode = kit_glass_mode(GlassProfiles.UNIT)
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var o := _out(rim, a, b)
		var ya: float = top.call(a)
		var yb: float = top.call(b)
		_quad(Vector3(a.x, g + 80.0, a.y), Vector3(b.x, g + 80.0, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), Vector3(o.x, 0.0, o.y), glass)
	_mode = M_STONE
	_cut_roof(rim, top, glass.lightened(0.16))
