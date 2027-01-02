extends "res://scripts/facade_kit.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, what two or more areas share
## (and the core's site helpers): the site list and the map data, the ground, the colliders and the
## small parts every area calls. Moved as it was from the one big file. Since 2026-12-06 (the
## Android crash at launch) the chain is short: facade_kit.gd, common.gd, landmarks/shared.gd, then
## each area file (a part) or landmarks.gd itself, never deeper; landmarks.gd loads the parts one
## at a time and calls into them (`_run`). Code here may use this file and the facade kit; a name
## two areas need goes to shared.gd.
const TarasyScreen := preload("res://scripts/tarasy_screen.gd")  # the screen block over the entrance
const Neon := preload("res://scripts/neon_signs.gd")  # the dusk loop: sign sizes

const GOLD := Color("#e8b632")

const MeasuredGroundKit := preload("res://scripts/ground_kit.gd")
var data: Dictionary
## Replaced zones: {"key", "zone": Array[PackedVector2Array] (drop what stands inside),
## "keep": Array[PackedVector2Array] (but not inside these), "box": Rect2}.
var sites: Array[Dictionary] = []

## The landmarks loop: big signs on the landmarks for map_builder's _build_landmark_signs:
## [word (neon_signs.gd LANDMARK_WORDS), bottom middle, outward normal, scale, tube colour].
## A sixth value of Neon.LANTERN_PANEL puts a square backlit letter panel flush at the anchor.
var signs: Array = []
## The Christmas set: its own surface while map_builder builds the city (null: a site drawn alone, a
## check: the pieces go to `st` like any other), and the signs that belong to it.
var xmas_st = null
var xmas_signs: Array = []
## What `_xmas_begin` set aside: the city's surface, how many signs there were, the picking grid.
var _xm_st = null
var _xm_signs := 0
var _xm_pick := PackedByteArray()
## Collision outlines a site hands to map_builder's `_bridge_pockets`, so the slits and notches
## between it and the kept buildings next door get the same low collider walls as two kept
## buildings would (Jabłkowski's corner by the glass block on the Chmielna square, PT-7). Opt-in:
## a site appends its own ring; filled anew by each `build`.
var pocket_rings: Array[PackedVector2Array] = []
## Circles ([centre, radius]) no tree may grow in: a landmark's overhang (Powiśle's saucer).
var tree_free: Array = []
## Laser-scanned trees a landmark re-sizes ([centre, near, top, radius, kind], world x, z, metres
## over the ground): the one tree within `near` of `centre` takes this height, crown radius and
## kind, and turns the latest of its kind in autumn. The oak on Plac Zamkowy in its stone bench,
## which the 2023 scan caught as a 15 m tree with a 4 m crown (F's photo, 2026-11-26).
var tree_set: Array = []
## Plans ([ring, its box], world x, z) no parked car stands in: a market or a fair on a car park
## (Jarmark Warszawski on Plac Defilad), read by map_builder's parked cars on both city paths.
var parked_free: Array = []
## Plans ([ring, its box], world x, z) where mapped street furniture would be inside a new wall.
var prop_free: Array = []
## Mapped tram islands whose road-side railings belong to a landmark, keyed by the
## first vertex of the unchanged platform outline.
var platform_railings: Dictionary[Vector2, bool] = {}
## Plans ([ring, its box], world x, z) a landmark has taken over from a mapped building site or plot: no
## fence, wall or hedge line stands inside one (city_barriers.gd `_site_gaps` opens the line there) and no
## building-site dirt lies there (map_builder.gd `_build_surfaces`). Mirek's workshop stands on a plot
## OpenStreetMap maps as a fenced building site: its fence ran right across the forecourt (F, 2026-12-21).
var site_free: Array = []
## Plans ([ring, its box], world x, z) a landmark has paved over: map_builder.gd `_build_roads` draws no
## service lane inside one. Asphalt is drawn nearer than it lies (its depth bias), so a lane under a
## petrol station's forecourt crossed the paving as a dark strip (landmarks/fuel.gd).
var lane_free: Array = []
## F's look check (2026-11-03): kept LoD2 parts a model replaces above a height, for map_builder
## `_top_lod2`: [ring (world x, z), metres over the ground at `at`, at]. Set while finding the
## sites, so the LoD2 pass (before `build`) sees them.
var lod2_tops: Array = []
## The measured roofs over modelled street blocks in this build (block_fit.gd), filled by
## map_builder.gd's LoD2 pass before `build`, read by `_build_block`. Null: a site built alone.
var block_fit: BlockFit = null


func _pts(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out


## The landmarks loop: the outline of the tallest building (or part) standing on `at`, for a
## tower OpenStreetMap leaves unnamed (The Warsaw HUB).
func _tallest_at(at: Vector2) -> PackedVector2Array:
	var best := PackedVector2Array()
	var top := 0.0
	for b in data.get("buildings", []):
		if float(b["h"]) <= top:
			continue
		var q := _pts(b["p"])
		# The box first: is_point_in_polygon says yes to a far outline when its test ray runs through a
		# corner (2026-12-24: a point of the Mirów market "stood in" a house 1.7 km away).
		if q.size() >= 3 and _box_of([q]).has_point(at) and Geometry2D.is_point_in_polygon(at, q):
			best = q
			top = float(b["h"])
	return best


## The map's own rows under `key` ("roads", "carriage", "surfaces", "paths"). In the streamed city the
## landmarks' `data` holds only what setup_streamed hands over; the rest is in the sector being built
## (map.data). Read from `data` it was silently empty: the square by the Rotunda was paved across
## Nowogrodzka and the Spire's fountain had no basin, in the game only (2027-01-01).
func _mapped(key: String) -> Array:
	return data[key] if data.has(key) else map.data.get(key, [])


func _landmark(name: String) -> PackedVector2Array:
	for l in data.get("landmarks", []):
		if l["name"] == name:
			return _pts(l["p"])
	return PackedVector2Array()


func _box_of(polys: Array) -> Rect2:
	var box := Rect2()
	var first := true
	for poly: PackedVector2Array in polys:
		for q in poly:
			if first:
				box = Rect2(q, Vector2.ZERO)
				first = false
			else:
				box = box.expand(q)
	return box.grow(2.0)


func _add_site(key: String, zone: Array, keep: Array = []) -> void:
	var z: Array[PackedVector2Array] = []
	for p: PackedVector2Array in zone:
		if p.size() >= 3:
			z.append(p)
	if z.is_empty():
		return
	var k: Array[PackedVector2Array] = []
	for p: PackedVector2Array in keep:
		if p.size() >= 3:
			k.append(p)
	sites.append({"key": key, "zone": z, "keep": k, "box": _box_of(z)})


## OpenStreetMap buildings (or parts) whose centre lies inside `poly` and that `test` accepts.
func _parts_in(poly: PackedVector2Array, test: Callable) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var box := _box_of([poly])
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		# A bent footprint (Equator II's curve) can have its centroid outside itself: the outline's own building still counts.
		var own := q.size() == poly.size() and q[0].is_equal_approx(poly[0])
		if (own or box.has_point(c) and Geometry2D.is_point_in_polygon(c, poly)) and test.call(bld):
			out.append(bld)
	return out


# --- emitting ----------------------------------------------------------------------------

## Everything built from here to `_xmas_end` stands only at Christmas (weather.gd `xmas`): its faces,
## colliders, signs, roof heights and tap cells are filed apart, so map_builder.gd can take them away.
func _xmas_begin() -> void:
	if xmas_st == null:
		return
	_xm_st = st
	st = xmas_st
	_xm_signs = signs.size()
	_xm_pick = _pick
	_pick = PackedByteArray()
	_pick.resize(_xm_pick.size())
	map.xmas_open()


## Ends the Christmas part; `box` holds all of it (in plan).
func _xmas_end(box: Rect2) -> void:
	if xmas_st == null:
		return
	st = _xm_st
	_xm_st = null
	xmas_signs.append_array(signs.slice(_xm_signs))
	signs.resize(_xm_signs)
	_pick = map.xmas_close(box, _pick, _xm_pick)
	_xm_pick = PackedByteArray()


## Car collision along a ring at street level (like map_builder's buildings). A
## shared party wall can be left open by walking its exterior from seam to seam.
func _collide(ring: PackedVector2Array, closed := true) -> void:
	if closed:
		_solids.append(ring)
		if _close_low and not _over_tunnel(ring):
			_collide_tall(ring)  # a raised house stands on a slope: straight from corner to corner misses its middle
			return
	for i in ring.size() if closed else ring.size() - 1:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		# An edge over a tunnel goes in 4 m pieces, each foot kept out of the traffic below.
		var steps := 1
		var n := ceili(a.distance_to(b) / 4.0)
		for k in range(1, n):
			if not is_nan(map.tunnel_floor_under(lerpf(a.x, b.x, float(k) / n), lerpf(a.y, b.y, float(k) / n))):
				steps = n
				break
		var p0 := a
		var g0: float = _collide_foot(a)
		# So does an edge whose ground dips under the straight line between its feet: a car drove in below the wall
		# (the seminary's garden front on the escarpment, check_colliders.gd kind T, 2026-12-27).
		var g_end: float = _collide_foot(b)
		for k in range(1, n):
			if steps == n:
				break
			var mid := a.lerp(b, float(k) / n)
			if map.terrain_height(mid.x, mid.y) < lerpf(g0, g_end, float(k) / n):
				steps = n
		for k in range(1, steps + 1):
			var p1 := a.lerp(b, float(k) / steps)
			var g1: float = _collide_foot(p1)
			map._solid(&"landmark", [Vector3(p0.x, g0, p0.y), Vector3(p1.x, g1, p1.y), Vector3(p1.x, g1 + 6.0, p1.y),
					Vector3(p0.x, g0, p0.y), Vector3(p1.x, g1 + 6.0, p1.y), Vector3(p0.x, g0 + 6.0, p0.y)], _r2)
			p0 = p1
			g0 = g1


## Trace the measured retail row along the piers and the recessed glass.
func _measured_shop_row(left: float, right: float, foot: float, top: float, levels: Array[float],
		spec: Dictionary) -> void:
	var kit := MeasuredGroundKit.on(self)
	var records: Array[Dictionary] = kit.kit_ground_row(left, right, foot, top, levels, spec)
	var wall := PackedVector2Array([_w(left, 0.0)])
	for opening: Dictionary in records:
		var span: Vector2 = opening.u
		wall.append_array(PackedVector2Array([_w(span.x, 0.0), _w(span.x, -0.32),
			_w(span.y, -0.32), _w(span.y, 0.0)]))
	wall.append(_w(right, 0.0))
	_collide(wall, false)


## Set each modern bay's threshold at its own pavement sample in the current facade frame.
func _pavement_shop_row(left: float, right: float, top: float, spec: Dictionary) -> Array[Dictionary]:
	var kit := MeasuredGroundKit.on(self)
	var units: Array[Dictionary] = kit.kit_ground_units(right - left, spec)
	var levels: Array[float] = []
	var x := left
	var foot := _ground_under(PackedVector2Array([_w(left, _face), _w(right, _face)]))
	for unit: Dictionary in units:
		var width := float(unit.w)
		var at := _w(x + width * 0.5, _face)
		var y: float = map.terrain_height(at.x, at.y)
		levels.append(y)
		foot = minf(foot, y)
		x += width
	return kit.kit_ground_row(left, right, foot - 0.4, top, levels, spec.merged({"units": units}, true))


## The foot of a landmark's collision ring: a metre under the ground, but never down into a
## tunnel's traffic (the Copernicus Science Centre stands over Tunel Wisłostrady: its ring's
## edges from the river side's lower ground reached the buses' roofs, check_drive 2026-11-01).
func _collide_foot(p: Vector2) -> float:
	var foot: float = map.terrain_height(p.x, p.y) - 1.0
	var floor_y: float = map.tunnel_floor_under(p.x, p.y)
	return foot if is_nan(floor_y) else maxf(foot, floor_y + 4.6)


## Loop 3b: car collision along a ring between two heights.
func _collide_span(ring: PackedVector2Array, y0: float, y1: float, closed := true) -> void:
	if closed:
		_solids.append(ring)
	for i in ring.size() if closed else ring.size() - 1:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		map._solid(&"landmark", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], _r2)


## Car collision in front of a part that stands out from the current front (`_w` frame) by `v`: a balcony or
## an awning from `y0` to `y1`. The outline's collider stands on the wall, so a car would drive into the part;
## where its height over the ground meets a car (rising ground brings an upper part down to one), it is solid.
func _collide_proud(u0: float, u1: float, v: float, y0: float, y1: float) -> void:
	if v < 0.5:
		return
	var ground := -INF
	for u: float in [u0, (u0 + u1) * 0.5, u1]:
		var p := _w(u, v)
		ground = maxf(ground, map.terrain_height(p.x, p.y))
	if y0 > ground + 1.25 or y1 < ground + 0.35:
		return
	var path := PackedVector2Array([_w(u0, 0.0), _w(u0, v), _w(u1, v), _w(u1, 0.0)])
	for i in 3:
		var a := path[i]
		var b := path[i + 1]
		var low_a := _collide_foot(a)
		var low_b := _collide_foot(b)
		map._solid(&"landmark", [Vector3(a.x, low_a, a.y), Vector3(b.x, low_b, b.y), Vector3(b.x, y1, b.y),
				Vector3(a.x, low_a, a.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], _r2)


## Car collision round a tall house on uneven ground: one wall from under the lowest ground along the ring
## to 6 m over the highest. `_collide` runs straight between the ground at an edge's two ends, and where
## that differs by metres (Arkadka's plaza, 7 m over the avenue) the wall passes over or under a car midway.
func _collide_tall(ring: PackedVector2Array) -> void:
	var low := INF
	var high := -INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var n := maxi(1, ceili(a.distance_to(b) / 4.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var y: float = map.terrain_height(p.x, p.y)
			low = minf(low, y)
			high = maxf(high, y)
	_collide_span(ring, low - 1.0, high + 6.0)


func _over_tunnel(ring: PackedVector2Array) -> bool:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var n := maxi(1, ceili(a.distance_to(b) / 4.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			if not is_nan(map.tunnel_floor_under(p.x, p.y)):
				return true
	return false


## Car collision round something low (a bed, a table with its benches, a stone animal): up to `h` over the
## ground under it, so nothing invisible stands above it.
func _collide_low(ring: PackedVector2Array, h: float) -> void:
	var y := _ground_under(ring)
	_collide_span(ring, y - 1.0, y + h)


func _ground_under(poly: PackedVector2Array) -> float:
	var at := _stood_ground(poly, str(_r2.get("site", "")))
	if at.y > 0.0:
		_plinths.append([poly, at.x, at.x + at.y])
	return at.x + at.y


## The lowest ground under `poly` and how far over it the site `key` stands. It builds nothing and takes the site by
## name: a question asked between sites (landmarks.gd `_eaves_of`) got the last built site's rule, so walls depended
## on which sector was built before (check_sector_order.gd, 2027-01-01).
func _stood_ground(poly: PackedVector2Array, key: String) -> Vector2:
	var g := INF
	for q in poly:
		g = minf(g, map.terrain_height(q.x, q.y))
	if g == INF:
		return Vector2.ZERO
	return Vector2(g, _stand_lift(poly, Vector2.ZERO, g) if stand_sites().has(key) else 0.0)


## The hand-built sites that stand on their pavement instead of the lowest corner of their outline ({key: true},
## game/data/stand_sites.json, chosen by tools/pick_stand_sites.py from what check_entrances.gd measures): on a slope
## their ground floor lay in the ground (2026-12-31). The outlines of the site being built that were raised wait in
## `_plinths` ([outline, lowest ground, new level]) for `_build_plinths`, which closes the low side under them.
static var _stand_sites: Dictionary = {}
static var _stand_read := false
const CLOSE_SPAN := 0.8  ## the shortest piece of a low wall that counts
const CLOSE_SITES: Array[String] = ["palac_blekitny", "karowa_14_16", "wielopolskich", "ambasada_wegier", "church_barbara",
		"urzad_miasta", "spire", "prezydencki", "jablonowskich",
		"jagiellonska_lyceum", "inflancka_pools", "the_form"]
var _plinths: Array = []
## Ground datums of hand-built walls carrying sheets from street_ads.json.
var ad_wall_ground: Dictionary = {}
## The closed rings a car can't enter in the site being built: a foot is laid under these alone.
var _solids: Array[PackedVector2Array] = []


static func stand_sites() -> Dictionary:
	if not _stand_read:
		_stand_read = true
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/stand_sites.json"))
		if parsed is Dictionary:
			for key: String in parsed["sites"]:
				_stand_sites[key] = true
	return _stand_sites


## Raises every hand-built site: how tools/pick_stand_sites.py finds out which of them it helps. The rows of
## street_fronts.json and the photo fronts have their own rule (`_mf_site`, fronts.gd).
static func stand_every_site(all: Array) -> void:
	stand_sites()
	for site: Dictionary in all:
		var key := str(site["key"])
		if not (key.begins_with("sf_") or key.begins_with("blk_") or key.begins_with("pf_")):
			_stand_sites[key] = true


## A stone foot under every raised outline of the site just built, a hand's breadth inside its walls. Some sites
## take their level from their whole plot: there the foot stands under the houses alone, since one under the yard
## was a slab that a car drove into from its high side (asbud, 85 m of it, 2026-12-31).
func _build_plinths() -> void:
	var done := {}
	for p: Array in _plinths:
		var poly: PackedVector2Array = p[0]
		if poly.size() < 3 or done.has(poly[0]):
			continue
		done[poly[0]] = true
		var held := 0.0
		var houses: Array[PackedVector2Array] = []
		for ring in _solids:
			for piece in Geometry2D.intersect_polygons(ring, poly):
				var area := absf(_ring_area2(piece))
				if area > 4.0:
					held += area
					houses.append(piece)
		if held >= 0.8 * absf(_ring_area2(poly)):
			houses = [poly]
		for house in houses:
			_build_foot(house, float(p[1]), float(p[2]))
	_plinths.clear()
	if _close_low:
		_close_low_walls()
	_solids.clear()


func _build_foot(house: PackedVector2Array, low: float, level: float) -> void:
	var foot := Geometry2D.offset_polygon(house, -0.08)
	if foot.size() != 1:
		return
	_mode = M_STONE
	_prism(kit_ccw(foot[0]), low - 0.8, level + 0.02, STAND_STONE, STAND_STONE)
	# Under an arcade or a wall on posts the foot stands free: where any side of it is higher than a kerb (asked every
	# 4 m), a car stops at all of it, since from its flush side it would drive on into the slab.
	var ring: PackedVector2Array = foot[0]
	for i in ring.size():
		var from := ring[i]
		var to := ring[(i + 1) % ring.size()]
		var n := maxi(1, ceili(from.distance_to(to) / 4.0))
		for k in n + 1:
			var at := from.lerp(to, float(k) / n)
			if level - float(map.terrain_height(at.x, at.y)) > 0.35:
				_collide_span(ring, low - 0.8, level + 1.0)
				return
	# Or where the ground dips inside it, in a court the outline closes.
	var box := Rect2(ring[0], Vector2.ZERO)
	for at in ring:
		box = box.expand(at)
	for i in ceili(box.size.x / 4.0):
		for j in ceili(box.size.y / 4.0):
			var at := box.position + Vector2(i + 0.5, j + 0.5) * 4.0
			if level - float(map.terrain_height(at.x, at.y)) > 0.35 and Geometry2D.is_point_in_polygon(at, ring):
				_collide_span(ring, low - 0.8, level + 1.0)
				return


## Sites whose drawn low walls stop a car wherever they stand outside the site's own colliders: a pedestal, a terrace,
## a stair's cheek. The raised sites are all among them, since the lift brings such pieces out of the ground.
static func closes_low_walls(key: String) -> bool:
	stand_sites()
	return _stand_sites.has(key) or CLOSE_SITES.has(key)


## The upright triangles between a kerb and a bumper that lie outside every ring in `_solids`, made solid as drawn.
func _close_low_walls() -> void:
	var out := PackedVector3Array()
	for i in range(0, _low_walls.size(), 3):
		var a := _low_walls[i]
		var b := _low_walls[i + 1]
		var c := _low_walls[i + 2]
		var low := minf(a.y, minf(b.y, c.y))
		var high := maxf(a.y, maxf(b.y, c.y))
		var free := false
		for edge: Array in [[a, b], [b, c], [c, a]]:
			var from := Vector2(edge[0].x, edge[0].z)
			var to := Vector2(edge[1].x, edge[1].z)
			var length := from.distance_to(to)
			if free or length < CLOSE_SPAN:
				continue  # a post, a pot, a letter
			# Every 4 m: a long wall's middle can be over other ground, or inside, where its ends are not.
			var n := ceili(length / 4.0)
			for k in n:
				var at := from.lerp(to, (k + 0.5) / n)
				var ground: float = map.terrain_height(at.x, at.y)
				if low < ground + 1.2 and high > ground + 0.35 and not _held(at):
					free = true
					break
		if free:
			out.append_array([a, b, c])
	if not out.is_empty():
		map._solid(&"landmark", out, _r2)
	_low_walls.clear()


## Whether a point is behind a collider ring of this site, or so near it that the ring stops the car.
func _held(at: Vector2) -> bool:
	for ring in _solids:
		if Geometry2D.is_point_in_polygon(at, ring) or _ring_gap(at, ring) < 0.5:
			return true
	return false


static func _ring_gap(at: Vector2, ring: PackedVector2Array) -> float:
	var gap := INF
	for i in ring.size():
		gap = minf(gap, at.distance_to(Geometry2D.get_closest_point_to_segment(at, ring[i], ring[(i + 1) % ring.size()])))
	return gap


static func _ring_area2(ring: PackedVector2Array) -> float:
	var sum := 0.0
	for i in ring.size():
		sum += ring[i].cross(ring[(i + 1) % ring.size()])
	return sum * 0.5


const STAND_STONE := Color("#8d8a84")


## The least a house has to stand under its pavement before it is lifted (m), and the most it may be.
const STAND_LEAST := 0.15
const STAND_MOST := 5.0


## How far over `_g` (a house's lowest corner) its pavement lies along `line` (plan points in order): the level
## that 85 % of the line's length is at or under, as map_builder.gd `_pavement_levels` has it for the plain
## houses. `out` is the side the street is on; without it `line` is a whole outline and its outside counts. 0 where the two agree, and
## where they differ by more than a storey and a half (a house over a cutting).
func _stand_lift(line: PackedVector2Array, out := Vector2.ZERO, low := _g) -> float:
	var samples: Array[Vector2] = []
	var total := 0.0
	var ring := out == Vector2.ZERO
	for i in line.size() if ring else line.size() - 1:
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		var length := a.distance_to(b)
		if length < 0.3:
			continue
		var t := (b - a) / length
		var side := Vector2(-t.y, t.x) if ring else out
		if ring and Geometry2D.is_point_in_polygon((a + b) * 0.5 + side * 0.2, line):
			side = -side
		var steps := maxi(1, ceili(length / 4.0))
		for k in steps:
			var p := a.lerp(b, (k + 0.5) / steps) + side * 1.2
			samples.append(Vector2(map.terrain_height(p.x, p.y), length / steps))
			total += length / steps
	samples.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	var sum := 0.0
	for q in samples:
		sum += q.y
		if sum >= total * 0.85:
			var lift := q.x - low
			return lift if lift >= STAND_LEAST and lift <= STAND_MOST else 0.0
	return 0.0


# --- The Palace's venues (F, 2026-11-07: "add the entertainment the Palace has, Bar Studio and the others")

## A clock dial facing `n` (plan, unit) centred at plan point c, height y: a cream disc
## with a gold rim and hour marks (it lights up at night). Loop 1: the hands are drawn by
## building.gdshader from the disc's UV (the point on the dial in radii, x to the right as
## seen from outside, y up, both minus 10 so the shader takes it for a roof) and show the
## time in Warsaw (main.gd sets `clock_hands` once a minute).
func _dial(c: Vector2, y: float, n: Vector2, r: float, face := Color("#f4ecd6"), ink := Color("#26232a")) -> void:
	var side := Vector2(-n.y, n.x)
	var n3 := Vector3(n.x, 0.0, n.y)
	var centre := Vector3(c.x, y, c.y) + n3 * 0.05
	var seg := 20
	_mode = M_GOLD
	for k in seg:
		var t0 := TAU * k / seg
		var t1 := TAU * (k + 1) / seg
		var e0 := Vector3(side.x * cos(t0), sin(t0), side.y * cos(t0))
		var e1 := Vector3(side.x * cos(t1), sin(t1), side.y * cos(t1))
		_quad(centre + e0 * r * 1.12, centre + e1 * r * 1.12, centre + e1 * r, centre + e0 * r, n3, GOLD)
	_mode = M_DIAL
	var disc := centre + n3 * 0.04
	# `side` points to the left of someone looking at the dial from outside.
	for k in seg:
		var t0 := TAU * k / seg
		var t1 := TAU * (k + 1) / seg
		_tri(disc, disc + Vector3(side.x * cos(t0), sin(t0), side.y * cos(t0)) * r,
				disc + Vector3(side.x * cos(t1), sin(t1), side.y * cos(t1)) * r, n3, face,
				Vector2(-10, -10), Vector2(-cos(t0) - 10.0, sin(t0) - 10.0), Vector2(-cos(t1) - 10.0, sin(t1) - 10.0), -1.0)
	_mode = M_STONE
	var front := disc + n3 * 0.05
	for k in 12:
		var t := TAU * k / 12.0
		var dir := Vector3(side.x * cos(t), sin(t), side.y * cos(t))
		var across := Vector3(side.x * -sin(t), cos(t), side.y * -sin(t)) * (0.16 if k % 3 == 0 else 0.09)
		var p0 := front + dir * r * 0.78
		var p1 := front + dir * r * 0.93
		_quad(p0 - across, p1 - across, p1 + across, p0 + across, n3, ink)


# --- Złote Tarasy -----------------------------------------------------------------------------

## The mean ground height under a plan outline's corners.
func _mean_ground(poly: PackedVector2Array) -> float:
	var sum := 0.0
	for q in poly:
		sum += map.terrain_height(q.x, q.y)
	return sum / maxf(poly.size(), 1.0)


# --- Varso Place (Krajobraz K3, docs/landmarks/specs/varso_place.md) -----------------------------

const VARSO_LEAF := Color("#5f7f45")

const VARSO_DECK := Color("#a58a69")

const VARSO_TRUNK := Color("#5b4b3d")


## A small tree with a round crown (the hawthorns' spheres): a trunk, then two six-sided frusta
## widening to the crown's waist and closing over it.
func _varso_tree(p: Vector2, y: float, h: float, r: float) -> void:
	_prism(_square(p, 0.12), y, y + h * 0.42, VARSO_TRUNK, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	_frustum(_circle(p, r * 0.3, 6), y + h * 0.32, _circle(p, r, 6), y + h * 0.62, VARSO_LEAF.darkened(0.12))
	_frustum(_circle(p, r, 6), y + h * 0.62, _circle(p, r * 0.4, 6), y + h, VARSO_LEAF, VARSO_LEAF.lightened(0.08))


# --- Q22 and Rondo 1 (the top-50 photo pass, 2026-11-08) ---------------------------------------

func _dist_to_ring(p: Vector2, ring: PackedVector2Array) -> float:
	var best := INF
	for i in ring.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
	return best


const DUSK_RED := Color(1.0, 0.12, 0.1)


## Every landmark head enters the same registry for halos and automatic roof-lamp exclusion.
func _register_aviation(at: Vector3) -> bool:
	for prior in aviation:
		if prior.distance_to(at) < 1.0:
			return false
	aviation.append(at)
	return true


## Night plan C1 (2026-11-29): a red aviation lamp, the box `poly` from y0 to y1 lit at night,
## its middle noted in `aviation` so map_builder puts a red halo there (in the lamp halos'
## MultiMesh, no draw call of its own) and gives the tower no second set of lamps.
## A lamp where this build already put one (two OSM parts on one mast) is left out.
func _red_lamp(poly: PackedVector2Array, y0: float, y1: float) -> void:
	var c := _centre(poly)
	var at := Vector3(c.x, (y0 + y1) * 0.5, c.y)
	if _register_aviation(at):
		_prism(poly, y0, y1, DUSK_RED, DUSK_RED, M_LAMP, M_LAMP)


# --- Centrum LIM's podium (F's night photos, 2026-11-06) ----------------------------------------

## The dusk loop: a lit name on the two faces of `poly` that face the camera most, south and
## east, centred `drop` m under `top_y`, the word spanning `share` of the face's width. Only
## the long faces count (at least half the longest edge), so a corner chamfer never carries one.
func _crown_signs(poly: PackedVector2Array, top_y: float, word: String, colour: Color, drop := 3.0, share := 0.7,
		vertical := false) -> void:
	var longest := 0.0
	for i in poly.size():
		longest = maxf(longest, poly[i].distance_to(poly[(i + 1) % poly.size()]))
	var picked: Array[int] = []
	for d: Vector2 in [Vector2(0, 1), Vector2(1, 0)]:
		var best := -1
		var best_dot := 0.3
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if a.distance_to(b) < longest * 0.5:
				continue
			var dot := _out(poly, a, b).dot(d)
			if dot > best_dot:
				best_dot = dot
				best = i
		if best >= 0 and not picked.has(best):
			picked.append(best)
	for i in picked:
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var mid := (a + b) * 0.5
		if vertical:
			# One letter per sign, stacked: each 1.8 m glyph box grown by k, `drop` under the top.
			var kv := 3.2
			var step := Neon.ROW_H * Neon.PIXEL * kv
			for n in word.length():
				var top := top_y - drop - step * n
				signs.append([word[n], Vector3(mid.x, top - step, mid.y), Vector3(o.x, 0.0, o.y), kv, colour])
			continue
		var k := share * a.distance_to(b) / Neon.length_of(word)
		var base_y := top_y - drop - Neon.ROW_H * Neon.PIXEL * k * 0.5
		signs.append([word, Vector3(mid.x, base_y, mid.y), Vector3(o.x, 0.0, o.y), k, colour])


## The dusk loop: red aviation lights, 0.7 m lamp boxes, on a roof's outline at the south-west,
## south-east and north-east corners of its bounding box (each clamped into the outline, then
## drawn in a little); three, to keep to 30 triangles. `roof_y` gives the roof's height at a point.
func _aviation(poly: PackedVector2Array, roof_y: Callable) -> void:
	var lo := poly[0]
	var hi := poly[0]
	for q in poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var c := _centre(poly)
	for corner: Vector2 in [Vector2(lo.x, hi.y), hi, Vector2(hi.x, lo.y)]:
		var p := corner
		if not Geometry2D.is_point_in_polygon(p, poly):
			var near := p
			var best := INF
			for i in poly.size():
				var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
				if q.distance_to(p) < best:
					best = q.distance_to(p)
					near = q
			p = near
		p += (c - p).normalized() * minf(0.8, p.distance_to(c))
		var y: float = roof_y.call(p)
		_red_lamp(_square(p, 0.35), y, y + 0.7)


# --- the low-rise landmarks (the landmarks loop) -----------------------------------------------

## Buildings kept as LoD2 draws them (their real massing) but in their own stone, brick and roof
## colours (like the museum, `skin_at`), each with a card: what a player passes most, from the
## theatre and the castle to the churches on the royal route. `mode` M_MONUMENT draws tall
## windows between piers (plastered and stone fronts), M_STONE a plain wall (brick, the science
## centre's dark slabs). Colours from photographs, a step paler than life.
const ZAMEK_WALL := "#cf9580"  # salmon plaster (was #c87560: it read brick-red and loud)
const ZAMEK_ROOF := "#a9534a"  # tile, a coral red (fix round 1; was #ad5c3f, read orange)


# --- Rynek Starego Miasta and its Syrenka (F, 2026-11-01) -------------------------------------

const RYNEK_FOUNTAIN := Vector2(-806.5, -1745.5)

const RYNEK_FENCE := Color("#4f3424")

const RYNEK_STONE_HI := Color("#e0dac8")
const RYNEK_TABLE := Color("#ece6d8")
const RYNEK_CHAIR := Color("#5a3b26")


## One café set: a round-ish table on a pole, two chairs, a square umbrella 3.4 m across on
## the pole (its canopy a low pyramid in `col`). 52 triangles; with `fence`, the garden's low
## dark-wood fence on the square's side (12 more).
func _umbrella(p: Vector2, yaw: float, y: float, col: Color, fence := false) -> void:
	_o = p
	_a = Vector2(sin(yaw), cos(yaw))
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	if fence:
		# The garden's fence, 1.9 m out towards the fountain, one umbrella's length.
		var v := 1.9 if _b.dot(RYNEK_FOUNTAIN - p) > 0.0 else -1.9
		_lbox(0.0, v, 1.6, 0.05, y, y + 0.85, RYNEK_FENCE, M_STONE, RYNEK_FENCE.lightened(0.15))
	_lbox(0.0, 0.0, 0.04, 0.04, y, y + 2.75, RYNEK_STONE_HI.darkened(0.45), M_STONE)
	_lbox(0.0, 0.0, 0.4, 0.4, y + 0.72, y + 0.77, RYNEK_TABLE, M_STONE)
	for v: float in [-0.8, 0.8]:
		_lbox(0.0, v, 0.2, 0.2, y, y + 0.45, RYNEK_CHAIR, M_STONE)
	_pyramid(_rect(0.0, 0.0, 1.7, 1.7), y + 2.25, y + 2.9, col)


# --- Muzeum Narodowe and Plac Piłsudskiego (the museum and Plac loop, 2026-10-31) ----------------

## A closed outline with the steps under `tol` metres dropped (Douglas-Peucker), so walls run
## straight between the mapped corners (the museum's outline has 481 points: every pier).
func _simplify(ring: PackedVector2Array, tol: float) -> PackedVector2Array:
	var far := 0
	for i in ring.size():
		if ring[i].distance_squared_to(ring[0]) > ring[far].distance_squared_to(ring[0]):
			far = i
	if far == 0:
		return ring
	var back := ring.slice(far)
	back.append(ring[0])
	var out := _dp(ring.slice(0, far + 1), tol)
	out.resize(out.size() - 1)
	var rest := _dp(back, tol)
	rest.resize(rest.size() - 1)
	out.append_array(rest)
	return out if out.size() >= 3 else ring


func _dp(pts: PackedVector2Array, tol: float) -> PackedVector2Array:
	var best := -1.0
	var at := 0
	for i in range(1, pts.size() - 1):
		var d := pts[i].distance_to(Geometry2D.get_closest_point_to_segment(pts[i], pts[0], pts[-1]))
		if d > best:
			best = d
			at = i
	if best <= tol:
		return PackedVector2Array([pts[0], pts[-1]])
	var out := _dp(pts.slice(0, at + 1), tol)
	out.resize(out.size() - 1)
	out.append_array(_dp(pts.slice(at), tol))
	return out


# --- Behind the Eastern Wall: the re-clad tower and the 1960s slabs ---------------------------

## Faces the game's camera sees most (south and east): signs face the one nearest this.
const BEHIND_FACE := Vector2(0.349, 0.937)


## The OpenStreetMap outline standing at a point (the first outline holding it).
func _outline_at(at: Vector2) -> PackedVector2Array:
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() >= 3 and float(bld["mh"]) < 0.5 and _box_of([q]).has_point(at) and Geometry2D.is_point_in_polygon(at, q):
			return q
	return PackedVector2Array()


## The edge of `poly` whose outward normal is nearest `want`, among the longer edges.
func _edge_facing(poly: PackedVector2Array, want: Vector2, min_len: float) -> int:
	var best := -1
	var score := -INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if a.distance_to(b) < min_len:
			continue
		var sc := _out(poly, a, b).dot(want)
		if sc > score:
			score = sc
			best = i
	return best


# --- TR Warszawa's building site ----------------------------------------------------------

## A round arch's spandrel in the plane v = `v` of the local frame: the wall between y_spring
## and y_top from u0 to u1, less a half circle over the opening (six steps).
func _arch(u0: float, u1: float, v: float, y_spring: float, y_top: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var r := (u1 - u0) * 0.5
	var cu := (u0 + u1) * 0.5
	var n2 := _b * signf(v)
	var n := Vector3(n2.x, 0.0, n2.y)
	var steps := 6
	var at := func(u: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	var uv := func(u: float, y: float) -> Vector2: return Vector2(u - u0, y - _g)
	var top := y_top - _g
	var prev := Vector2(u0, y_spring)
	for k in range(1, steps + 1):
		var ang := PI - PI * k / steps
		var cur := Vector2(cu + cos(ang) * r, y_spring + sin(ang) * r)
		var corner := Vector2(u0 if k * 2 <= steps else u1, y_top)
		_tri(at.call(corner.x, corner.y), at.call(prev.x, prev.y), at.call(cur.x, cur.y), n, col,
				uv.call(corner.x, corner.y), uv.call(prev.x, prev.y), uv.call(cur.x, cur.y), top)
		prev = cur
	_tri(at.call(u0, y_top), at.call(cu, y_spring + r), at.call(u1, y_top), n, col,
			uv.call(u0, y_top), uv.call(cu, y_spring + r), uv.call(u1, y_top), top)
	_mode = keep


# --- Plac Piłsudskiego, part 2 (2026-10-31) ---------------------------------------------------

const LOR_NAME := "Puro Warszawa Centrum"
const LOR_HEIGHT := 27.4  # OSM's height of the hotel, its street block's `cap`


## LORETKA's terrace plan, read by this model and by crowds.gd's couples (one source, so they
## sit on its poufs): from HOTEL PIURE's outline in `data` (empty without it, or under 15 m) the
## frame (`o` a corner of the longest front, `a` along it, `b` inwards), the hotel's height `h`
## over its lowest ground, the deck's span (`u0`..`u1` along, `v0`..`v1` across), the tables
## (local [u, v]) and the seats [world point, yaw facing the table], two to a table, table by table.
static func loretka_plan(data: Dictionary) -> Dictionary:
	var outline := PackedVector2Array()
	for l: Dictionary in data.get("landmarks", []):
		if str(l.get("name", "")) == LOR_NAME:
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				outline.append(Vector2(float(flat[i]), float(flat[i + 1])))
	if outline.size() < 3:
		return {}
	var n := outline.size()
	var best := 0
	var longest := 0.0
	var c := Vector2.ZERO
	for i in n:
		c += outline[i]
		var l := outline[i].distance_to(outline[(i + 1) % n])
		if l > longest:
			longest = l
			best = i
	c /= float(n)
	var o := outline[best]
	var a := (outline[(best + 1) % n] - o).normalized()
	var b := Vector2(-a.y, a.x)
	if (c - o).dot(b) < 0.0:
		b = -b
	# The hotel's height: its tallest mapped part whose middle is inside the outline (the
	# streamed city's index has the parts as `site_parts` only: bake_sectors.py SITE_NAMES).
	var h := 0.0
	for bld: Dictionary in data.get("buildings", data.get("site_parts", [])):
		var flat: Array = bld["p"]
		if flat.size() < 6:
			continue
		var m := Vector2.ZERO
		for i in range(0, flat.size() - 1, 2):
			m += Vector2(float(flat[i]), float(flat[i + 1]))
		m /= float(flat.size() / 2)
		if m.distance_to(c) < longest and Geometry2D.is_point_in_polygon(m, outline):
			h = maxf(h, float(bld["h"]))
	if h <= 0.0 and not data.has("buildings") and not data.has("site_parts"):
		# The prebuilt city's index (map/index.res) carries neither: the hotel's mapped height, which
		# is also its street block's roof (street_blocks/index.json `cap`), so the terrace and its
		# couples are there on both city paths.
		h = LOR_HEIGHT
	if h < 15.0:
		return {}
	# The deck on the front's first half, as deep as the slab is where it is thinnest there.
	var u0 := 1.4
	var u1 := minf(26.0, longest * 0.55)
	var depth := INF
	for u: float in [u0 + 0.5, (u0 + u1) * 0.5, u1 - 0.5]:
		var from := o + a * u + b * 0.05
		for i in n:
			if i == best:
				continue
			var hit: Variant = Geometry2D.segment_intersects_segment(from, from + b * 60.0, outline[i], outline[(i + 1) % n])
			if hit != null:
				depth = minf(depth, from.distance_to(hit) + 0.05)
	if depth == INF or depth < 8.0:
		return {}
	var v0 := 1.3
	var v1 := depth - 1.3
	var tables: Array = []
	var seats: Array = []
	var cols := 4
	for k in cols:
		var u := lerpf(u0 + 2.6, u1 - 4.6, float(k) / float(cols - 1))
		for v: float in [lerpf(v0, v1, 0.3), lerpf(v0, v1, 0.72)]:
			tables.append(Vector2(u, v))
			for side: float in [-1.0, 1.0]:
				var p := o + a * (u + side * 0.8) + b * v
				var face := -a * side
				seats.append([p, atan2(-face.x, -face.y)])
	return {"o": o, "a": a, "b": b, "h": h, "outline": outline, "u0": u0, "u1": u1, "v0": v0, "v1": v1,
			"tables": tables, "seats": seats}


func _box_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


# --- Plac Małachowskiego and the Presidential Palace (2026-10-31) ------------------------------

const MIROWSKA_TRIM := Color("#d6ccb4")

const MIROWSKA_GLASS := Color("#323a40")


## A round-headed window: a cream surround behind a dark glass pane.
func _arch_win(at: Vector2, along: Vector2, out: Vector2, hw: float, y0: float, spring: float,
		glass := MIROWSKA_GLASS) -> void:
	_arch_panel(at, along, out, hw + 0.3, y0 - 0.25, spring, MIROWSKA_TRIM, 0.04, M_STONE)
	_arch_panel(at, along, out, hw, y0, spring, glass, 0.08, M_GLASS)


const ZAMEK_VISTULA := Color("#ede6d8")   # the Vistula (Saxon) front, a warm cream-white (Fable 2026-11-26)

## The Clock Tower (Wieża Zegarowa) in the middle of the west front, and the front's way north.
const ZAMEK_CLOCK := Vector2(-671.0, -1519.3)
const ZAMEK_FRONT := Vector2(0.0605, -0.9982)


# --- Arkady Kubickiego and the castle gardens ---------------------------------------------------

## A pointed (equilateral) panel on a wall: a rectangle to the spring line and a lancet head of
## two arcs meeting at the apex, three steps a side. `at` is the foot centre in plan, `along` the
## wall's direction, `out` its outward normal, `proud` how far it stands off the wall.
func _lancet_panel(at: Vector2, along: Vector2, out: Vector2, hw: float, y0: float, spring: float, col: Color,
		proud: float, mode: float) -> void:
	var keep := _mode
	_mode = mode
	var p := at + out * proud
	_wall(p - along * hw, p + along * hw, y0, spring, out, col)
	var n := Vector3(out.x, 0.0, out.y)
	var t := Vector3(along.x, 0.0, along.y)
	var c := Vector3(p.x, spring, p.y)
	var r := hw * 2.0
	var steps := 3
	for s: float in [-1.0, 1.0]:
		# the arc on this side is centred at the other spring point
		var prev: Vector3 = c + t * (hw * s)
		for k in range(1, steps + 1):
			var ang: float = PI / 3.0 * k / steps
			var q: Vector3 = c + t * (s * (r * cos(ang) - hw)) + Vector3.UP * (r * sin(ang))
			_tri(c, prev, q, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			prev = q
	_mode = keep


## A thin square post at world point c (a finial).
func _lbox_at(c: Vector2, half: float, y0: float, y1: float, col: Color) -> void:
	_prism(_circle(c, half, 4), y0, y1, col, col, M_STONE, M_STONE)


# --- Filharmonia Narodowa and Teatr Polski ----------------------------------------------------

const ZB_LAMP := Color("#ffe9bd")


# --- The Cepelia pavilion and Zodiak (F's photos, 2026-11-08) ---------------------------------

## Puts the local frame on a pavilion: _o the outline's centre, _a along `along`, _b turned to
## `front`. Returns the outline's extent in (u, v).
func _pav_frame(outline: PackedVector2Array, along: Vector2, front: Vector2) -> Rect2:
	var c := Vector2.ZERO
	for q in outline:
		c += q
	_o = c / outline.size()
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	if _b.dot(front) < 0.0:
		_b = -_b
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in outline:
		var l := _local(q)
		lo = lo.min(l)
		hi = hi.max(l)
	return Rect2(lo, hi - lo)


## A box between u0..u1 and v0..v1 in the local frame.
func _ubox(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float, col: Color, mode := M_STONE,
		top_col := Color(0, 0, 0, 0)) -> void:
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, y0, y1, col, mode, top_col)


func _urect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _rect((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5)


## A sign word at local (u, v), height y, facing `face` (a plan direction), about `w` m long.
func _usign(word: String, u: float, v: float, y: float, face: Vector2, w: float, h: float, col: Color) -> void:
	var p := _w(u, v)
	var k := minf(w / Neon.length_of(word), h / (Neon.ROW_H * Neon.PIXEL))
	signs.append([word, Vector3(p.x, y, p.y), Vector3(face.x, 0.0, face.y), k, col])


# --- Warszawa Powiśle (S2 of docs/design/railway.md, 2026-11-01) -------------------------------

const POW_DARK := Color("#2f3236")


## A box on the ground plan: centre `p`, its u axis `d` (unit), half sizes hu along and hv across.
func _pow_box(p: Vector2, d: Vector2, hu: float, hv: float, y0: float, y1: float, wall: Color, top: Color, mode := M_STONE) -> void:
	var e := Vector2(-d.y, d.x)
	var poly := PackedVector2Array([p - d * hu - e * hv, p + d * hu - e * hv, p + d * hu + e * hv, p - d * hu + e * hv])
	_prism(poly, y0, y1, wall, top, mode, mode)


## A letter's lit pixels (x, row; rows as PixelFont's, the body from row BODY): the neon atlas's
## own font where it has the letter (so the glow at night sits on the tubes), else PixelFont's.
static func _pow_glyph(ch: String) -> Array[Vector2i]:
	if not Neon.FONT.has(ch):
		return PixelFont.pixels(ch)
	var out: Array[Vector2i] = []
	var rows: Array = Neon.FONT[ch]
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			if line[x] == "#":
				out.append(Vector2i(x, PixelFont.BODY + y))
	return out


static func _pow_glyph_w(ch: String) -> int:
	return (Neon.FONT[ch][0] as String).length() if Neon.FONT.has(ch) else PixelFont.char_width(ch)


## Sagging string and its bulbs. The club can tag its bulbs for the reel's daylight switch.
func _pow_festoon(p: Vector3, q: Vector3, sag: float, n: int, lamp_mode := M_LAMP) -> void:
	var prev := p
	for k in range(1, n + 1):
		var t := float(k) / n
		var at := p.lerp(q, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		_beam(prev, at, 0.03, POW_DARK, false)
		var col := BARGE_BULB if k % 2 == 0 else BARGE_BULB_2
		var sq := PackedVector2Array([Vector2(at.x - 0.1, at.z - 0.1), Vector2(at.x + 0.1, at.z - 0.1),
				Vector2(at.x + 0.1, at.z + 0.1), Vector2(at.x - 0.1, at.z + 0.1)])
		_prism(sq, at.y - 0.22, at.y - 0.02, col, col, lamp_mode, lamp_mode)
		prev = at


# --- The river's barges (2026-11-01, docs/landmarks/specs/barki.md) ---------------------------

const BARGE_BULB := Color(1.0, 0.78, 0.42)
const BARGE_BULB_2 := Color(1.0, 0.55, 0.3)
const BARGE_POST := Color("#2b2c2f")


## A café umbrella over a small table at a local spot: the table, the pole, an eight-sided canopy.
func _barge_umbrella(u: float, v: float, y: float, r: float, col: Color) -> void:
	var none := Color(0, 0, 0, 0)
	_lbox(u, v, 0.35, 0.35, y, y + 0.75, Color("#3a3029"), M_STONE, Color("#5a4a3c"))
	_prism(_rect(u, v, 0.04, 0.04), y + 0.75, y + 2.3, BARGE_POST, none, M_STONE)
	_mode = M_STONE
	var ring := _circle(_w(u, v), r, 8)
	_pyramid(ring, y + 2.15, y + 2.6, col)


# --- The brick works: Norblin, Browary Warszawskie, Hala Koszyki, Elektrownia Powiśle -------------

## The landmark `name` whose outline lies near `at` (OSM repeats a name elsewhere in the city).
func _landmark_near(name: String, at: Vector2, reach: float) -> PackedVector2Array:
	for l in data.get("landmarks", []):
		if l["name"] == name:
			var q := _pts(l["p"])
			if q.size() >= 3 and _centre(q).distance_to(at) < reach:
				return q
	return PackedVector2Array()


## A ring grown by `d` (shrunk when negative): its largest piece, or empty.
func _grown(ring: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := Geometry2D.offset_polygon(ring, d, Geometry2D.JOIN_MITER)
	var best := PackedVector2Array()
	var a := 0.0
	for q: PackedVector2Array in out:
		var s := absf(_area(q))
		if s > a and not Geometry2D.is_polygon_clockwise(q):
			a = s
			best = q
	return best


# --- Krakowskie Przedmieście from photos (2026-11-02; first pass K1-K5 2026-11-01) -------------

const KP_GOLD := Color("#c9a24a")
const KP_DARK := Color("#3a3d40")

const KP_WOOD := Color("#4a3328")


## A balustrade in the local frame from (u0, v0) to (u1, v1): a plinth, a rail and a die every
## `step` metres (the balusters themselves are too small to read from the game's camera).
func _kp_balustrade(u0: float, v0: float, u1: float, v1: float, y: float, h: float, col: Color, step: float) -> void:
	var cu := (u0 + u1) * 0.5
	var cv := (v0 + v1) * 0.5
	var hu := maxf(absf(u1 - u0) * 0.5, 0.12)
	var hv := maxf(absf(v1 - v0) * 0.5, 0.12)
	_lbox(cu, cv, hu, hv, y, y + 0.18, col.darkened(0.06), M_STONE, col)
	_lbox(cu, cv, hu, hv, y + h - 0.16, y + h, col, M_STONE, col.lightened(0.04))
	var n := maxi(int(round(maxf(absf(u1 - u0), absf(v1 - v0)) / step)), 1)
	for k in n + 1:
		var t := float(k) / n
		_lbox(lerpf(u0, u1, t), lerpf(v0, v1, t), 0.14, 0.14, y + 0.18, y + h - 0.16, col, M_STONE, col)


## A standing figure on the local spot (cu, cv) from y, h tall, facing +v: the coat, the chest,
## the head a little forward.
func _kp_figure(cu: float, cv: float, y: float, h: float, col: Color) -> void:
	var c := _w(cu, cv)
	_frustum(_circle(c, h * 0.13, 8), y, _circle(c, h * 0.1, 8), y + h * 0.56, col)
	_frustum(_circle(c, h * 0.1, 8), y + h * 0.56, _circle(c, h * 0.075, 8), y + h * 0.84, col, col)
	_prism(_circle(_w(cu, cv + h * 0.012), h * 0.05, 8), y + h * 0.84, y + h, col, col, M_STONE, M_STONE)


## A round-headed opening drawn on a face at v (facing +_b): a rectangle up to the spring, a half
## disc over it.
func _kp_arch_open(cu: float, v: float, y0: float, y_spring: float, hw: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var n := Vector3(_b.x, 0.0, _b.y)
	var at := func(u: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	var top := y_spring + hw - _g
	var none := Vector2(-1, -1)
	_quad(at.call(cu - hw, y0), at.call(cu + hw, y0), at.call(cu + hw, y_spring), at.call(cu - hw, y_spring), n, col,
			none, none, none, none, top)
	var centre: Vector3 = at.call(cu, y_spring)
	for k in 6:
		var a0 := PI * k / 6.0
		var a1 := PI * (k + 1) / 6.0
		_tri(centre, at.call(cu + cos(a0) * hw, y_spring + sin(a0) * hw), at.call(cu + cos(a1) * hw, y_spring + sin(a1) * hw),
				n, col, none, none, none, top)
	_mode = keep


# --- Old Town hotels -----------------------------------------------------------------------

const HOTEL_LAMP := Color("#ffd9a0")


## The ring pushed in by `d` metres at every vertex (a mitre; out when d < 0), same vertex count.
func _inset_ring(ring: PackedVector2Array, d: float) -> PackedVector2Array:
	var n := ring.size()
	var out := PackedVector2Array()
	for i in n:
		var a := ring[(i + n - 1) % n]
		var p := ring[i]
		var b := ring[(i + 1) % n]
		var n0 := _out(ring, a, p)
		var n1 := _out(ring, p, b)
		var den := maxf(1.0 + n0.dot(n1), 0.5)
		out.append(p - (n0 + n1) * (d / den))
	return out


## A pitched roof between two same-count rings (m0 at y0 up to m1 at y1), each face turned out of
## `ring` by its own edge, so an L-shaped plan keeps all its faces lit (`_frustum` turns them by
## the centre, which a concave plan fools).
func _slope(ring: PackedVector2Array, m0: PackedVector2Array, y0: float, m1: PackedVector2Array, y1: float, col: Color) -> void:
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var out := _out(ring, ring[i], ring[j])
		var p0 := Vector3(m0[i].x, y0, m0[i].y)
		var p1 := Vector3(m0[j].x, y0, m0[j].y)
		var p2 := Vector3(m1[j].x, y1, m1[j].y)
		var p3 := Vector3(m1[i].x, y1, m1[i].y)
		var nrm := (p1 - p0).cross(p3 - p0).normalized()
		if Vector2(nrm.x, nrm.z).dot(out) < 0.0:
			nrm = -nrm
		var l := m0[i].distance_to(m0[j])
		_quad(p0, p1, p2, p3, nrm, col, Vector2(0, y0 - _g), Vector2(l, y0 - _g), Vector2(l, y1 - _g), Vector2(0, y1 - _g), y1 - _g)


# --- The Vistula boulevards' dressing (2026-11-02, docs/landmarks/specs/bulwary.md) -----------

## A quad seen from both sides (canvas, a flap, a leg): its own normal and the reverse.
func _two_sided(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n := (b - a).cross(d - a).normalized()
	_quad(a, b, c, d, n, col)
	_quad(a, b, c, d, -n, col.darkened(0.12))


## A leżak, the striped deck chair of the boulevards, at a local spot on height y, facing +v
## (the river) or -v (face -1): a canvas sling from the foot rail to the raised back, a back leg.
func _bulwar_lezak(u: float, v: float, y: float, col: Color, face := 1.0) -> void:
	var hw := 0.28
	var foot := v + face * 0.55
	var mid := v
	var back := v - face * 0.6
	var p := func(du: float, dv: float, h: float) -> Vector3:
		var w := _w(u + du, dv)
		return Vector3(w.x, y + h, w.y)
	_two_sided(p.call(-hw, foot, 0.38), p.call(hw, foot, 0.38), p.call(hw, mid, 0.22), p.call(-hw, mid, 0.22), col)
	_two_sided(p.call(-hw, mid, 0.22), p.call(hw, mid, 0.22), p.call(hw, back, 0.86), p.call(-hw, back, 0.86), col)
	_two_sided(p.call(-hw, back, 0.86), p.call(hw, back, 0.86), p.call(hw, back - face * 0.3, 0.0), p.call(-hw, back - face * 0.3, 0.0),
			Color("#7a5a3e"))


# --- Bracka and Plac Trzech Krzyży: Vitkac, Jabłkowski's, the Sheraton (photo reports, 2026-11-03) ---

## The car's walls along a site's mapped outline (not the simplified ring the model is drawn
## from: a straightened edge would open a slit along a shared party wall), and the outline handed
## to the pocket bridging.
func _collide_raw(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", site["ring"])
	_collide(raw)
	pocket_rings.append(raw)


# --- Plac Centralny (F's photos, 2026-11-05; the tribune and the field's place, 2026-11-08) ---------

## The new square in front of the Palace of Culture (2024-25): the old parade tribune (`trybuna`),
## and before it, towards Marszałkowska, the striped field (granite slabs with grass joints) round a
## pale paved heart, the red WARSZAWA letters, the green deckchairs and the lamps. The trees, beds and
## benches are tools/plac_centralny.py's (map data); the lawns, plazas and the pool are
## OpenStreetMap's. Spec docs/landmarks/specs/plac_centralny.md. The frame: local u north, v east,
## from the square's axis (Marszałkowska's frame s 64, t -130; first_scene.gd FRAME_*).
## 2026-11-08 (F's photos of the tribune and the aerial render): the 2026-11-05 build had the field
## west of the tribune and the tribune itself as a low "seat-wall" 38 m further west; OSM's walls on
## its real spot were drawn as low grey walls and a ramp. The field now lies east of the tribune.
const PCZ_O := Vector2(-937.0 + 64.0 * -0.34917 + -130.0 * 0.93706, 210.1 + 64.0 * -0.93706 + -130.0 * -0.34917)
const PCZ_N := Vector2(-0.34917, -0.93706)
const PCZ_E := Vector2(0.93706, -0.34917)

## The striped field (u0, u1, v0, v1) and its pale heart: from the tribune's east face to the
## cross path, between the two rows of trees along the axis (tools/plac_centralny.py ROWS).
const PCZ_FIELD := Rect2(-15.0, 10.4, 34.0, 37.6)

## The lamps, [s, t] in Marszałkowska's frame (tools/plac_centralny.py keeps its trees off them).
const PCZ_LAMPS := [[64.0, -205.0], [64.0, -190.0], [64.0, -76.0], [64.0, -64.0], [42.0, -200.0], [86.0, -200.0],
		[42.0, -120.0], [86.0, -120.0], [42.0, -160.0], [86.0, -160.0]]


func _pcz_frame() -> void:
	_o = PCZ_O
	_a = PCZ_N
	_b = PCZ_E
	_g = map.terrain_height(PCZ_O.x, PCZ_O.y)


func _pcz_world(s: float, t: float) -> Vector2:
	return PCZ_O + PCZ_N * (s - 64.0) + PCZ_E * (t + 130.0)


# --- Built letters: serif capitals and a wave mark (Muzeum Narodowe's roof sign, 2026-11-26) -----

## Serif capitals drawn as strokes, for a lit roof sign of built letters (the neon atlas has only a
## 5×7 sans font). Each glyph: [width, strokes], width in cap heights, a stroke [x0, y0, x1, y1,
## weight] in cap heights (y up), weight 1 a stem, 0.55 a hairline (the bars, the diagonals'
## thin side, the serifs). The serifs are short hairlines across a stem's ends. Only the letters a
## sign needs so far; add more as signs need them.
const SERIF_GLYPHS := {
	"M": [0.92, [[0.0, 0.0, 0.0, 1.0, 0.55], [0.92, 0.0, 0.92, 1.0, 1.0], [0.0, 1.0, 0.46, 0.08, 1.0],
			[0.46, 0.08, 0.92, 1.0, 0.55], [-0.13, 0.0, 0.13, 0.0, 0.55], [0.79, 0.0, 1.05, 0.0, 0.55],
			[-0.1, 1.0, 0.04, 1.0, 0.55], [0.88, 1.0, 1.02, 1.0, 0.55]]],
	"U": [0.76, [[0.0, 1.0, 0.0, 0.26, 1.0], [0.76, 1.0, 0.76, 0.22, 0.55], [0.0, 0.26, 0.17, 0.03, 1.0],
			[0.17, 0.03, 0.58, 0.03, 0.75], [0.58, 0.03, 0.76, 0.22, 0.55], [-0.13, 1.0, 0.13, 1.0, 0.55],
			[0.65, 1.0, 0.87, 1.0, 0.55]]],
	"Z": [0.7, [[0.0, 1.0, 0.7, 1.0, 0.55], [0.7, 1.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.7, 0.0, 0.55],
			[0.0, 1.0, 0.0, 0.84, 0.55], [0.7, 0.0, 0.7, 0.18, 0.55]]],
	"E": [0.66, [[0.0, 0.0, 0.0, 1.0, 1.0], [0.0, 1.0, 0.64, 1.0, 0.55], [0.0, 0.52, 0.48, 0.52, 0.55],
			[0.0, 0.0, 0.66, 0.0, 0.55], [0.64, 1.0, 0.64, 0.84, 0.55], [0.66, 0.0, 0.66, 0.18, 0.55],
			[0.46, 0.44, 0.46, 0.6, 0.55], [-0.13, 0.0, 0.0, 0.0, 0.55], [-0.13, 1.0, 0.0, 1.0, 0.55]]],
	"O": [0.86, [[0.26, 0.0, 0.6, 0.0, 0.55], [0.6, 0.0, 0.86, 0.26, 0.75], [0.86, 0.26, 0.86, 0.74, 1.0],
			[0.86, 0.74, 0.6, 1.0, 0.75], [0.6, 1.0, 0.26, 1.0, 0.55], [0.26, 1.0, 0.0, 0.74, 0.75],
			[0.0, 0.74, 0.0, 0.26, 1.0], [0.0, 0.26, 0.26, 0.0, 0.75]]],
	"N": [0.8, [[0.0, 0.0, 0.0, 1.0, 0.55], [0.8, 0.0, 0.8, 1.0, 0.55], [0.0, 1.0, 0.8, 0.0, 1.0],
			[-0.13, 0.0, 0.13, 0.0, 0.55], [-0.1, 1.0, 0.04, 1.0, 0.55], [0.67, 1.0, 0.93, 1.0, 0.55]]],
	"A": [0.86, [[0.0, 0.0, 0.43, 1.0, 0.55], [0.43, 1.0, 0.86, 0.0, 1.0], [0.2, 0.34, 0.66, 0.34, 0.55],
			[-0.12, 0.0, 0.12, 0.0, 0.55], [0.72, 0.0, 1.0, 0.0, 0.55]]],
	"R": [0.76, [[0.0, 0.0, 0.0, 1.0, 1.0], [0.0, 1.0, 0.52, 1.0, 0.55], [0.52, 1.0, 0.7, 0.86, 0.75],
			[0.7, 0.86, 0.7, 0.66, 1.0], [0.7, 0.66, 0.52, 0.52, 0.75], [0.52, 0.52, 0.0, 0.52, 0.55],
			[0.34, 0.52, 0.76, 0.0, 1.0], [-0.13, 0.0, 0.13, 0.0, 0.55], [-0.13, 1.0, 0.0, 1.0, 0.55],
			[0.66, 0.0, 0.88, 0.0, 0.55]]],
	"D": [0.82, [[0.0, 0.0, 0.0, 1.0, 1.0], [0.0, 1.0, 0.46, 1.0, 0.55], [0.46, 1.0, 0.82, 0.7, 0.75],
			[0.82, 0.7, 0.82, 0.3, 1.0], [0.82, 0.3, 0.46, 0.0, 0.75], [0.46, 0.0, 0.0, 0.0, 0.55],
			[-0.13, 0.0, 0.0, 0.0, 0.55], [-0.13, 1.0, 0.0, 1.0, 0.55]]],
	"W": [1.12, [[0.0, 1.0, 0.26, 0.0, 1.0], [0.26, 0.0, 0.56, 0.86, 0.55], [0.56, 0.86, 0.86, 0.0, 1.0],
			[0.86, 0.0, 1.12, 1.0, 0.55], [-0.12, 1.0, 0.12, 1.0, 0.55], [1.0, 1.0, 1.24, 1.0, 0.55]]],
}
const SERIF_GAP := 0.22    # between letters, in cap heights
const SERIF_SPACE := 0.5   # a word space
const SERIF_STEM := 0.13   # a stem's width, in cap heights


## How wide `word` is in cap heights (SERIF_GLYPHS; an unknown letter counts as a space).
func _serif_width(word: String) -> float:
	var w := 0.0
	for i in word.length():
		if i > 0:
			w += SERIF_GAP
		var g: Array = SERIF_GLYPHS.get(word[i], [])
		w += SERIF_SPACE if g.is_empty() else float(g[0])
	return w


## A word of built serif capitals standing on a vertical plane: `at` the bottom of its first letter,
## `right` the reading direction (unit, level), cap height `h` m, strokes `h` × SERIF_STEM wide and
## as deep. Each stroke is a beam in `mode` (M_LAMP: its colour by day, glowing at night), out of
## the roof grid. Returns the word's length in metres.
func _serif_word(word: String, at: Vector3, right: Vector3, h: float, col: Color, mode := M_LAMP) -> float:
	var x := 0.0
	# Strokes that meet would share a face's plane and flicker: every other stroke stands 7.5 cm
	# deeper and 2.5 cm higher. The step clears the gaps between the three stroke widths' faces
	# (2.1, 2.7 and 4.8 cm), so no two faces of meeting strokes come within check_mesh_quality's 2 cm.
	var depth := right.cross(Vector3.UP).normalized() * 0.075
	var k := 0
	for i in word.length():
		if i > 0:
			x += SERIF_GAP
		var g: Array = SERIF_GLYPHS.get(word[i], [])
		if g.is_empty():
			x += SERIF_SPACE
			continue
		for s: Array in g[1]:
			var nudge := (depth + Vector3.UP * 0.025) * float(k % 2)
			k += 1
			var p0 := at + right * (x + float(s[0])) * h + Vector3.UP * float(s[1]) * h + nudge
			var p1 := at + right * (x + float(s[2])) * h + Vector3.UP * float(s[3]) * h + nudge
			_beam(p0, p1, h * SERIF_STEM * float(s[4]), col, false, mode)
		x += float(g[0])
	return x * h

# --- Modern flats and street fronts by a `look` (moved from muranow.gd, 2026-12-05) ------------

## One builder for the blocks of flats of 2005-2012 north of Muranów, written by the facade recipe
## (docs/design/facade-kit.md section 9). A site is its mapped parts; each part is lofted to its
## own height and every wall is dressed by a `look`:
##   wall, frame, accent (the balcony fronts), roof: colours;  rail: `Rail` kind of the balconies
##   floor: storey height;  ground: the shop floor's height (0: flats to the ground)
##   unit, unit_w: the bay rhythm as a `kit_rhythm` list repeated every unit_w metres; a bay of
##       1.5 is a loggia bay, any other a window
##   bands: true draws one balcony band across each street face on every floor instead of loggias
##   bars: the windows' glazing bars
##   fronts: [outward plan direction, style] of the faces the player sees from a street:
##       "full" dressed windows with loggias or the balcony band, "windows" dressed windows only,
##       "stacks" the loggia stacks (or bands) alone on the tower skin. Every other face is the
##       punched-window tower skin with no parts (recipe: triangles go where the eye lands)
##       "blank" a plain party wall with no window at all
##   plant (optional): false leaves the flat roof without its long plant room
##   eaves (optional): [overhang m, depth m, "#rrggbb"]: a flat roof slab that stands out past the walls
##       (a post-war block's sheet roof, a deep MDM cornice) in place of the parapet
##   flues (optional): how many ventilation stacks stand on the roof, in rows along it
##   skylight (optional): [x, z, half size]: a square glass pyramid on the flat roof (Warecka 11)
##   skin_over (optional): parts this tall or taller are all skin (a tower shaft)
##   panel (optional): [colour, first floor, last floor]: a field of another material (brick)
##       across the "full" fronts on those floors, behind the windows
##   win (optional): [half width, height, sill over the floor] of the windows, default
##       [0.8, 1.5, 0.95] (a tenement's tall windows: [0.6, 1.9, 0.9])
##   balc (optional): the bays of `unit` (indexes) that carry a balcony slab on every floor from
##       balc_from (default 1) to balc_to (default the top); balc_d its depth (default 1.1)
##   roof_shape (optional): "flat" (default: a flat roof, parapet and plant room) or "mansard":
##       the street fronts slope in roof_in m (default 2.4) over roof_rise m (default 3.0) and the
##       other walls rise straight to the flat top, so the roof closes onto every wall (street-fronts
##       integrity: no gap at the eaves, nothing standing off the mass); or "pitched": a part with
##       `eave`, `ridge` and `open` (tools/front_set.py roofs, from the LoD2 model) stops its walls at
##       the eave and slopes up from its open edges to the ridge, straight gables on party walls
##   roof_in (optional, pitched): how far the slopes run in from the eaves (default 1.43 x the rise);
##       near half the house's depth it is a low gable with a ridge (Muranów's felt roofs)
##   roof_under (optional): [eave height, colour]: flat roofs of this colour on volumes at or
##       below that height, where a lower wing or terrace has a different finish from the main roof
##   course (optional): a colour: a flat band at every floor line of the dressed faces
##   vents (optional): [metres apart, colour]: low chimney slabs lying across the roof behind each long wall
##   huts (optional): [[x, z, half along, half across, height]]: lift houses on the roof, square to the longest wall
##   Optional tenement dress:
##   base: [colour, height]: the ground floor in another stone, closed by a ledge
##   trim: a colour: a surround round every window; heads: a colour: a bar over every upper window
##   cornice: [proud, height, colour] under the roof's edge; a fourth entry sets it that many metres lower
##   fins: [colour, proud]: upright slabs between the windows of the upper floors
##   awning: a colour: an awning over every bay of the ground floor
##   gable: [fraction, half width, height, x?, z?]: curved eave ornament, optionally near a point
##   dormers: metres between the dormers of a sloped street roof
##   party: colour for non-open, undressed faces under a pitched roof
##   facades: [{at: [x,z], ...}] matches a mapped edge within 0.85 m of its anchor:
##       bays: [{at: fraction, width, from, to, depth, balcony, bowed}]: projecting window bays,
##       flat by default or bowed with three casements per storey
##       gable: one crown or an array of crowns {at, width, rise, run, windows, depth, color, rim, shape, scrolled};
##       shape can be "triangle"
##       arched and pediments index floors (-1 is top); flat_windows uses two planes per casement
##       win2: [floor indexes, half width, height, sill]; pair: windows per bay; rhythm: bay widths
##       rustication: [course spacing, height, groove color]; pilasters: {at: [fractions], width, base, top, depth, color}
##       stacks: [{at, width, from, to, depth, color, slab, every, phase}]: balcony runs by floor;
##       recess uses the lean kit loggia with a shaded back and solid rail, stone: true the bracketed stone balcony
##       loggias: like stacks, with share, slab thickness and parapet height; relief offsets the storey wall
##       panel_loggias: [{at, width, depth, color}] recessed columns through all the upper storeys
##       stair: [face fraction, half width] for an independently lit stair window strip
##       shops: {widths: [relative widths], color, awning, arches, signs, span, lettering}: deep shop bays with signs;
##           signs goes by bay: text starting with "#" is a fascia colour, other text is a word from the sign
##           atlas, null or "" keeps the default band; span is [start fraction, end fraction] with regular
##           ground windows outside it.
##       shops.shallow: continuous fascia with lit display windows and optional lit_letters by bay
##       solid_base: skip the default retail ribbon where an attached pavilion fronts the wall
##       shops mesh_signs: true uses luminous kit lettering in the building surface.
##       firewall: {color, stripes, above, mural, patches}: blind wall with flues, painted polygons
##           (face fractions) or render repairs
##       lean: two-plane casements, with optional mullion; folds: [count, color, color] for metal panels
##       duct: shaft at a face fraction; band: [start fraction, end fraction, depth] for a window ribbon
##       ribbon: [start fraction, end fraction, pane pitch] for a lean strip of glazing; give the
##       adjacent punched bays separately in rhythm. stairs: [[face fraction, width]] for stair
##       glazing in blind bays. night: a kit night profile for that face's upper glazing.
##       shops.flush puts the lean kit shop band over a continuous plinth
##       strip: [start fraction, end fraction, pane height, bay pitch]: window ribbon in place of the
##       storey's bays; stair_strips: [[face fraction, half width]]: lit stair strips, bays make way
##       course_depth: projecting storey band; wall: paint override; ground_window: one at centre
##       floor, ground: override storey and shop heights on the face; panes: single lit quads.
##       yard: [start fraction, end fraction, glazing?] for upright windows; [] for a blank wall. glazing is
##       "sash" (simple sash frames) or "bare" (panes without a frame)
##       grooves: [course spacing, height, upper?]. Set upper to continue above the ground floor.
##       gate: [half width, spring height] frames a gateway on this face.
##       cornice_brackets: pitch in metres under the cornice. parapet: height above the eave.
##       roof_panels: [[start, end, near, far, color]] in fractions of the eave and pitch.
##       retail: ground-floor shop panes follow the retail clock, with the upper floors on their own profile.
##       stair: [face fraction, half width]. Stacks may set curved: true for shallow curved
##       iron balconies. A chamfer is a face and takes its own profile.
##   night: kit lighting profile for the house; a facade can override it with its own night key.
##       panels: [[centre fraction, width, sill, height, color, arch?]] for doors and other
##           shallow face panels, measured from the building's foot; arch adds a rounded head.
##       dress is window surround projection in m.
##       hoods: {straight, triangular}, floor indexes for deep lintels and pediments on dressed windows.
##       columns: {span: [left fraction, right fraction], count, radius, depth, color, round, drop}
##       pediment: {at: fraction, width, rise, run, depth, rim, oculus}; run is the depth of its roof.
##       shops.fixed uses widths once. shops.portals maps bay index to [half width, spring height, arched].
##   yard: true makes unmatched faces blank. upper_glass: cladding height on styled faces.
##   curtain_wall: [bay pitch, sill above foot, head below eave, glass, spandrel] for a glazed face.
##   outline_step: simplification in metres; corners: [[x, z, tangent length]]; corner_rail: [x, z, reach]
##       A fourth value "chamfer" clips a corner to one straight face rather than a rounded arc.
##   wrap: [drop, height, projection, color, repeat interval?]; setbacks: [[inset, height, glass or stone]]
##       A fourth entry [[x,z], ...] in a setback row moves only the edges at those anchors.
##   setback_min: minimum part height for setbacks. A cut can supply a wall colour and a front a look override.
##   attic: {rise, inset, step, width, height, color, rows, style, return, hip, all, sag, closed, well}.
##       Face dormers override attic; belt puts them on the eave. closed makes a solid round or gabled dormer.
##   shop_band: false for a separately modelled foot. flat_width: 0 gives the kit separate panes.
##   skin_use sets the occupancy of the punched skin on unmodeled sides.
##       skip lists zero-based dormer positions to leave free for larger gables.
##       flat_windows uses the dormer face as the window frame, with a single pane.
##       well is a flat [x, z, ...] outline inside the ridge ring for a court recessed to eave height.
##       deck paints a flat ridge deck separately from the sloping roof faces.
##   roof_step: [[dx, dz], strip depth, strip rise, strip color]: a shallow lean-to on one
##       side of a roof, below the main deck at the surveyed ridge or the roof's attic.rise.
##       Dormers take at_fractions in place of step and style pavilion for a hipped cap.
##       attic.finish: zinc seams, tile, or worn tile; finish_pitch: [width, course depth] in m.
##       attic.slopes overrides the sloped edges by [{at: [x,z]}]. roof_parts: [{at, color, attic}] by volume.
##   rooflights: [{at: [x,z], groups: [count per group], width, length, gap?}]
##   volume_looks: [{at: [x, z], roof: color, floor: metres}] overrides either or both
##       values on the mapped volume containing the point, after cuts.
##   rooftop: [[kind, x, z, half length, half depth, height, color?, cap color or heading?]].
##       The eighth value is a cap colour when it is text and a heading when it is a number, in degrees
##       from +x toward +z; without a heading the piece stands parallel to the longest edge.
##       Boxes, lifts and chimneys use 60% of their reserved length. chimneys: [count, color, height].
##       For a "ring" roof exit, half length and half depth give the outer and inner radii.
##       A "monitor" has four gables with dark vents; cap color paints its folded roof.
## A part may supply its own `roof` colour for a separately roofed wing.
##   Rondo Waszyngtona parts can supply `rondo` for the five landmarks' bands, boards and masts.
##   villa (optional): photo-built villas and one-storey cafés (docs/design/villa-kit.md).
##       faces: [{at: [x,z], cols: [window centre fractions], ...}]; u runs in kit_front_out's frame.
##           stair: {u, width, from, to, style, proud, above, color}, style ladder, block or strip.
##           ribbon, porthole: [{span or u, width, from, to, sill, height}]; corner windows use joined
##           ribbons with span reaching 0 or 1 on both sides. A stair or special window reserves its bay.
##           loggia: [{span, from, to, depth, projection, slab, parapet, color, pipes, top_pipe, cheeks, pane}].
##           ground: {shops, canopy, awnings, door}; plinth: [height, color, basement centre fractions].
##           ivy: [start fraction, end fraction, lower m, upper m, color].
##       sills: false omits the projecting sill strips on the ordinary casements.
##       balconies: [{at: [x,z], u, arc, radius, depth, segments, from, to, slab, pipes, color}].
##           Half-round uses u on a face; quarter and three-quarter use a corner anchor.
##       curves: [[x,z,reach]] dresses the short chords of existing corners or a mapped curve.
##       roof: {hip, inset, eaves, thickness, fascia, rails, hut, pergola, drum, upper, upper_frame, metal, upper_band}.
##           rails: true or edge anchors; hut/pergola: [x,z,half length,half depth,height].
##           parapet_edges and setback_edges anchor solid guards on the first and intermediate terraces.
##           drum: [x,z,half length,half depth,rise,shoulder,kind?,heading?]; kind is half-drum or barrel.
##           upper: wall colour of the setback storey; metal adds seams, upper_band sets ribbon height.
##           seams: flat roof seam spacing; fixtures: [[x,z,half length,half depth,height,color,kind?,heading?]].
##           Use kind "skylight" for a glazed top.
##       pavilion: {base, eaves, pane, color}; the mapped ring (including any corners) is glazed.
##       Villa floor 0 starts look.ground metres above grade, or 0.6 m up for flats at grade.
##       Floor ranges are inclusive; every and phase optionally stagger balcony rows.
##       Solar rows append the panel count and use the kit's photovoltaic rack on a flat roof.
##   night: the kit's room lighting profile for a street front.
##       party_stack runs across the longest edge and has a projecting cap.
## Builds every part of a modern-flats site by `look`; `_g` is left at the site's ground.
func _mf_site(site: Dictionary, look: Dictionary, build_part := Callable()) -> void:
	var parts: Array = site["parts"]
	_g = INF
	for bld in parts:
		_g = minf(_g, _ground_under(_pts(bld["p"])))
	var g := _g
	var masses := _mf_masses(site, look)
	_fp_local = ""
	_fp_face_auto = false
	_fp_shift = 0.0
	_mf_begin_faces(site, look, masses)
	for part: Array in masses:
		var poly: PackedVector2Array = part[0]
		var foot: float = part[1]
		var y0 := g + (foot if foot > 6.0 else 0.0)
		for vol: Array in part[2]:
			if build_part.is_valid():
				build_part.call(vol[0], g, y0, g + float(vol[1]), vol[2], vol[3])
			else:
				_mf_part(vol[0], g, y0, g + float(vol[1]), vol[2], vol[3])
		_collide(poly)
		if foot < 0.5:
			pocket_rings.append(poly)  # its notches and the slits to its neighbours are closed for a sliding car (PT-7)
	_mode = M_STONE


## Resolve the same volumes for the facade survey and the build, including measured roof cuts.
## Each part holds its outline, mapped foot and resolved volumes (ring, height, look and roof).
func _mf_masses(site: Dictionary, look: Dictionary) -> Array[Array]:
	var masses: Array[Array] = []
	for bld: Dictionary in site["parts"]:
		var poly := _mf_outline(bld, look)
		if poly.size() < 3:
			continue
		var foot := float(bld.get("mh", 0.0))
		var h := float(bld["h"])
		var roof := {}
		var rise := float(bld.get("ridge", 0.0)) - float(bld.get("eave", 0.0))
		if look.get("roof_shape", "flat") == "pitched" and float(bld.get("eave", 0.0)) > 2.5 and rise >= 1.5 and rise <= 6.0:
			h = float(bld["eave"])   # the walls stop at LoD2's eave; the roof rises to its ridge
			roof = {"rise": rise, "open": bld.get("open", [])}
		var part_look := look
		if bld.has("roof"):
			part_look = part_look.merged({"roof": Color(bld["roof"])}, true)
		if bld.has("rondo") and site["key"].begins_with("sf_rondo_waszyngtona_"):
			part_look = part_look.merged({"rondo": bld["rondo"]}, true)
		var lower: Array = look.get("roof_under", [])
		var volumes: Array[Array] = []
		for vol: Array in _mf_volumes(poly, h, part_look):
			var height := float(vol[1])
			var finish := part_look if vol.size() < 3 else part_look.merged({"wall": vol[2]}, true)
			var vol_roof := roof
			if not lower.is_empty() and height <= float(lower[0]):
				finish = finish.merged({"roof": lower[1], "roof_shape": "flat", "attic": {}}, true)
				vol_roof = {}
			volumes.append([vol[0], height, finish, vol_roof])
		masses.append([poly, foot, volumes])
	return masses


const FP_PAVEMENT_CLEAR := 0.45
const FP_SHOP_ROOM := 2.6
const FP_GRADE_EPS := 0.005

var _fp_first := NAN
var _fp_face_auto := false
var _fp_shift := 0.0


## Ground openings emitted by street fronts, including their built levels and pavement samples.
var fp_openings: Array[Dictionary] = []
## The first storey datum and full storey count on each automatically graded face.
var fp_storeys: Array[Dictionary] = []


## The new emitters preserve openings within the street-front survey's burial tolerance.
const FP_BURIED := 0.25
## Match S_PUNCHED's row and frame in both building shaders.
const FP_PUNCHED_PITCH := 2.95
const FP_PUNCHED_SILL := FP_PUNCHED_PITCH * 0.3
const FP_PUNCHED_RIM := FP_PUNCHED_PITCH * 0.27
const FP_PUNCHED_HEAD := FP_PUNCHED_PITCH * 0.775

var _fp_local := ""


func _mf_street_front() -> bool:
	return str(_r2.get("site", "")).begins_with("sf_")


func _fp_shop_first(pavement: float, head_drop: float) -> float:
	return pavement + FP_SHOP_ROOM + head_drop


func _fp_first_over_sill(pavement: float, sill_above_first: float) -> float:
	return pavement + FP_PAVEMENT_CLEAR - sill_above_first


func _fp_portal_first(nominal: float, pavement: float, spring: float) -> float:
	return nominal + pavement - _g + maxf(0.0, 2.05 - spring)


func _fp_gate_pavement(width: float, half: float) -> float:
	var mid := width * 0.5
	return float(_fp_pavement(Vector2(mid - half, mid + half)).max())


func _fp_on_grade() -> bool:
	return _fp_face_auto and not is_nan(_fp_first)


func _fp_storey_record(first: float, floors: int, top: float) -> void:
	fp_storeys.append({"site": _r2["site"], "first": first, "floors": floors, "has_line": first < top - 0.01})


func _fp_pavement(span: Vector2, intervals := 2) -> Array[float]:
	var samples: Array[float] = []
	for i in intervals + 1:
		var u := (span.x + span.y) * 0.5 if intervals == 2 and i == 1 else lerpf(span.x, span.y, float(i) / intervals)
		var p := _w(u, 0.5)
		samples.append(map.terrain_height(p.x, p.y))
	return samples


## The pilot's opening record, with the finished glass or clear portal span for generated units.
func _fp_record(span: Vector2, kind: String, samples: Array[float], threshold: float, sill: float,
		head: float, clear_head: float, first: float, source := "") -> void:
	fp_openings.append({"site": _r2["site"], "u": span, "kind": kind, "threshold": threshold, "sill": sill,
			"head": head, "clear_head": clear_head, "first": first, "face": PackedVector2Array([_o, _w(_front_w, 0.0)]),
			"samples": samples, "auto": true, "source": source})


func _fp_sill_sampler(ground_row: bool, first: float) -> Callable:
	return _fp_grade_sill.bind(first) if ground_row else Callable()


func _fp_grade_sill(span: Vector2, nominal: float, head: float, first: float) -> float:
	return _fp_unit_sill(span, nominal, head, first, "window", FP_PAVEMENT_CLEAR)


func _fp_band_sill(span: Vector2, nominal: float, head: float, first: float) -> float:
	return _fp_unit_sill(span, nominal, head, first, "shop", 0.0)


func _fp_unit_sill(span: Vector2, nominal: float, head: float, first: float, kind: String, clearance: float) -> float:
	var samples := _fp_pavement(span)
	var pavement: float = samples.max()
	var sill := _fp_lift_sill(nominal, pavement, clearance)
	if kind == "shop" or head > sill or kind == "door":
		_fp_record(span, kind, samples, pavement, sill, head, head, first, _fp_local)
	return sill


func _fp_lift_sill(nominal: float, pavement: float, clearance: float) -> float:
	var buried := not _fp_local.is_empty() and pavement > nominal + FP_BURIED
	return maxf(nominal, pavement + clearance) if _fp_on_grade() or buried else nominal


## Keep the spring level with its trim and let the feet reach their own pavement.
func _fp_gateway(mid: float, g: float, spring: float, half: float, bottom: float, first: float,
		top: float, arched := true) -> Array[float]:
	var threshold := g
	# A walker passes under the middle half of an arch, which stands this far over its springing.
	var crown := half * 0.866 if arched else 0.0
	if _fp_face_auto:
		var span := Vector2(mid - half, mid + half)
		var samples := _fp_pavement(span)
		threshold = _fp_lift_sill(g, float(samples.max()), 0.0) if not _fp_on_grade() else float(samples.max())
		if _fp_on_grade() or threshold > g:
			spring = minf(top - (half + 0.35 if arched else 0.31), maxf(spring, threshold + 2.05 - crown))
			_fp_threshold_step(span, bottom, threshold, samples.min())
		_fp_record(span, "portal", samples, threshold, threshold, spring + (half if arched else 0.0), spring + crown, first, _fp_local)
	return [threshold, spring]


## A dark stone tread reaches the pavement sample line. Its skirt runs down into the terrain.
func _fp_threshold_step(span: Vector2, bottom: float, threshold: float, low: float) -> void:
	if threshold - low < 0.005:
		return
	var foot := minf(bottom, low - 0.10)
	var stone := PAL_GREY_STONE   # a dark step read as a hole under the door
	_fp_deck(span.x, span.y, 0.0, 0.5, threshold, stone, Vector3.UP)
	_wall(_w(span.x, 0.5), _w(span.y, 0.5), foot, threshold, _b, stone)
	_wall(_w(span.x, 0), _w(span.x, 0.5), foot, threshold, -_a, stone)
	_wall(_w(span.y, 0.5), _w(span.y, 0), foot, threshold, _a, stone)


func _fp_deck(u0: float, u1: float, v0: float, v1: float, y: float, color: Color, normal: Vector3, far_y := INF) -> void:
	var y1 := y if far_y == INF else far_y
	_quad(_fp_point(u0, v0, y), _fp_point(u1, v0, y), _fp_point(u1, v1, y1), _fp_point(u0, v1, y1), normal, color)


func _fp_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Survey the legacy dressed faces before drawing them, using the same datum and room as
## the profiled fronts. Wait for a buried unit before moving the house's first storey.
func _mf_begin_faces(_site: Dictionary, look: Dictionary, masses: Array[Array]) -> void:
	_fp_first = NAN
	if not _mf_street_front() or look.has("villa"):
		return
	var first := -INF
	var buried := false
	for part: Array in masses:
		if float(part[1]) > 6.0:
			continue
		for vol: Array in part[2]:
			var ring: PackedVector2Array = vol[0]
			var height: float = vol[1]
			for i in ring.size():
				var a := ring[i]
				var b := ring[(i + 1) % ring.size()]
				var width := a.distance_to(b)
				if width < 2.6:
					continue
				var out := _out(ring, a, b)
				var dress := _mf_face_look(a, b, out, height, vol[2], vol[3])
				var style: String = dress[0]
				if style in ["", "blank"]:
					continue
				kit_front_out(a, b, out)
				var levels := _mf_legacy_levels(width, height, dress[1], style)
				first = maxf(first, levels.x)
				buried = buried or levels.y > FP_BURIED
	if buried:
		_fp_first = first


func _mf_legacy_levels(width: float, height: float, look: Dictionary, style: String) -> Vector2:
	var ground: float = look["ground"]
	var nominal := _g + (ground if ground > 0.0 else 0.6)
	var first := nominal
	var depth := 0.0
	var gate: Array = look.get("gate", [])
	if not gate.is_empty():
		var pavement := _fp_gate_pavement(width, float(gate[0]))
		depth = maxf(depth, pavement - _g)
		first = maxf(first, _fp_portal_first(nominal, pavement, float(gate[1])))
	for span: Vector2 in _mf_legacy_shops(width, ground, look, gate):
		if span.y - span.x < 1.5:
			continue
		var pavement: float = _fp_pavement(span, ceili((span.y - span.x) / 0.5)).max()
		if pavement > _g + 0.4 + FP_BURIED:
			depth = maxf(depth, pavement - (_g + 0.4))
			first = maxf(first, _fp_shop_first(pavement, 0.8))
	if height < nominal - _g + float(look["floor"]) + 0.5:
		return Vector2(first, depth)
	var widths := _mf_units(width - 0.8, float(look["unit_w"]), look["unit"])
	var cols := kit_rhythm(0.4, width - 0.4, widths)
	var win: Array = look.get("win", [0.8, 1.5, 0.95])
	for i in cols.size():
		var loggia := is_equal_approx(float(widths[i]), 1.5) and style != "windows"
		if not loggia and style == "stacks":
			continue
		var half := 1.5 * 0.62 if loggia else float(win[0])
		var sill := 0.15 if loggia else float(win[2])
		var pavement: float = _fp_pavement(Vector2(cols[i] - half, cols[i] + half)).max()
		if pavement > nominal + sill + FP_BURIED:
			depth = maxf(depth, pavement - (nominal + sill))
			first = maxf(first, _fp_first_over_sill(pavement, sill))
	return Vector2(first, depth)


func _mf_legacy_shops(width: float, ground: float, look: Dictionary, gate: Array) -> Array[Vector2]:
	if ground <= 0.0 or width < 8.0 or not look.get("shop_band", true):
		return []
	if gate.is_empty():
		return [Vector2(0.3, width - 0.3)]
	var mid := width * 0.5
	return [Vector2(0.3, mid - float(gate[0]) - 0.6), Vector2(mid + float(gate[0]) + 0.6, width - 0.3)]


func _mf_outline(part: Dictionary, look: Dictionary) -> PackedVector2Array:
	var poly := kit_ccw(_simplify(_pts(part["p"]), float(look.get("outline_step", 1.0))))
	var corners: Array = look.get("corners", [])
	if corners.is_empty():
		return poly
	var ring := PackedVector2Array()
	for i in poly.size():
		var p := poly[i]
		var found := false
		for row: Array in corners:
			if p.distance_to(Vector2(row[0], row[1])) > 0.18:
				continue
			var a := p.move_toward(poly[posmod(i - 1, poly.size())], minf(float(row[2]), p.distance_to(poly[posmod(i - 1, poly.size())]) * 0.42))
			var b := p.move_toward(poly[(i + 1) % poly.size()], minf(float(row[2]), p.distance_to(poly[(i + 1) % poly.size()]) * 0.42))
			if row.size() > 3 and row[3] == "chamfer":
				ring.append(a)
				ring.append(b)
			else:
				for j in 5:
					var t := j * 0.25
					ring.append(a.lerp(p, t).lerp(p.lerp(b, t), t))
			found = true
			break
		if not found:
			ring.append(p)
	return ring


## A mapped part as the volumes the LoD2 roofs and the 3D view show: [[ring, height]].
## One outline is often a block with a tower on its end, and the map's one height is the
## tower's (or the block's): the look's "cuts" ([[four corners, height]], measured by
## tools/massing_parts.py --heights) are taken out of the part in turn, each at its own height,
## and the rest stands at the part's height or at the look's "rest" ([[a point in the part,
## height]]) for it.
func _mf_volumes(poly: PackedVector2Array, h: float, look: Dictionary) -> Array:
	for rest: Array in look.get("rest", []):
		if Geometry2D.is_point_in_polygon(rest[0], poly):
			h = float(rest[1])
	var out: Array = []
	var left: Array = [poly]
	for cut: Array in look.get("cuts", []):
		var rect := PackedVector2Array(cut[0])
		var next: Array = []
		for piece: PackedVector2Array in left:
			for hit: PackedVector2Array in Geometry2D.intersect_polygons(piece, rect):
				if not Geometry2D.is_polygon_clockwise(hit) and _area(hit) > 12.0:
					out.append([kit_ccw(_simplify(hit, 0.5)), float(cut[1])] + cut.slice(2))
			for rem: PackedVector2Array in Geometry2D.clip_polygons(piece, rect):
				if not Geometry2D.is_polygon_clockwise(rem) and _area(rem) > 12.0:
					next.append(kit_ccw(_simplify(rem, 0.5)))
		left = next
	for piece: PackedVector2Array in left:
		out.append([piece, h])
	return out


## The style and look the wall emitter and pavement survey use for the same edge.
func _mf_face_look(a: Vector2, b: Vector2, out: Vector2, height: float, look: Dictionary, roof: Dictionary) -> Array:
	var style := ""
	var face_look := look
	for f: Array in look["fronts"]:
		if out.dot(f[0]) > 0.6:
			style = f[1]
			face_look = look.merged(f[2], true) if f.size() > 2 else look
	if height >= float(look.get("skin_over", INF)) or height < float(look.get("skin_under", 0.0)):
		style = ""   # a tower shaft stays all skin, and so does a low podium
	var wall: Color = look["wall"]
	if style == "" and look.has("party") and not roof.is_empty() and not _mf_open(a, b, roof["open"]):
		style = "blank"
		wall = look["party"]
	return [style, face_look, wall]


## One part: walls from `y0` (over the ground `g` for a part that bridges a gate) to `top`, the
## faces dressed by `look`, a roof with a parapet and a plant room; or, with `roof` ({"rise": m,
## "open": [[x0, z0, x1, z1]] the outline edges that face a street or court, front_set.py roofs),
## LoD2's pitched roof: slopes up from the open edges, straight gables on the party walls.
func _mf_part(poly: PackedVector2Array, g: float, y0: float, top: float, look: Dictionary, roof := {}) -> void:
	var bridged := y0 > g + 0.5
	var n := poly.size()
	var slope: Array[bool] = []   # per edge: a street front (a mansard slopes over it)
	slope.resize(n)
	slope.fill(false)
	var rondo: Dictionary = look.get("rondo", {})
	if top - g < float(rondo.get("min_height", 0.0)):
		rondo = {}
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		if a.distance_to(b) < 0.05:
			continue
		var out := _out(poly, a, b)
		var width := kit_front_out(a, b, out)
		_fp_local = ""
		if not rondo.is_empty() and _mf_rondo_face(width, g, top, look, rondo, bridged):
			continue
		var dress := _mf_face_look(a, b, out, top - g, look, roof)
		var style: String = dress[0]
		var face_look: Dictionary = dress[1]
		var face_wall: Color = dress[2]
		slope[i] = style not in ["", "blank"]
		if look.has("profiled") and _mf_profile_face(width, g, y0, top, face_look, style, bridged):
			continue
		var field := Vector2.ZERO   # the panel's band on this face (y from, y to)
		var dressed := style not in ["", "blank"] and width >= 2.6
		if dressed:
			_fp_face_auto = _mf_street_front() and not bridged and not look.has("profiled")
			_fp_local = "legacy" if _fp_face_auto else ""
			field = _mf_face(width, g, y0, top, face_look, style, bridged)
			_fp_face_auto = false
			_fp_local = ""
			_mf_trimmings(width, g, top, face_look, bridged)
		# Faces off the street carry no parts: the punched-window tower skin draws their floors.
		_mode = M_STONE if style in ["full", "windows", "blank"] else skin_use(
				S_PUNCHED, int(look.get("skin_use", Use.LEGACY)))
		var base := y0 - (0.0 if bridged else 0.4)
		if dressed and not bridged and face_look.has("base"):   # the ground floor's own stone
			var stone_top := minf(g + float(face_look["base"][1]), top - 1.0)
			_mf_skin_wall(width, base, stone_top, face_look["base"][0])
			base = stone_top
		if field.y > field.x:
			_mf_skin_wall(width, base, field.x, face_wall)
			_mf_skin_wall(width, field.x, field.y, look["panel"][0])
			_mf_skin_wall(width, field.y, top, face_wall)
		else:
			_mf_skin_wall(width, base, top, face_wall)
	_mode = M_STONE
	_mf_part_top(poly, slope, g, y0, top, look, roof, bridged)
	if not rondo.is_empty() and look.has("huts"):
		_mf_roofscape(poly, top + 0.2, 0.0, look)
	if rondo.has("crown"):
		_mf_rondo_crown(top + 0.2, rondo["crown"])


## Keep the punched skin's upper rhythm. Close only rows that the pavement buries, using
## plain wall on the same surface below the first complete row above the pavement.
func _mf_skin_wall(width: float, bottom: float, top: float, wall: Color) -> void:
	var end := _w(width, 0.0)
	if _mf_street_front() and int(_mode) == int(M_SKIN) and width > 0.6 and top > bottom:
		var relative := bottom - _g
		var row := floorf(relative / FP_PUNCHED_PITCH) * FP_PUNCHED_PITCH
		if relative >= row + FP_PUNCHED_HEAD:
			row += FP_PUNCHED_PITCH
		var sill := _g + maxf(relative, row + FP_PUNCHED_SILL)
		if sill < top:
			var span := Vector2(0.0, width)
			var samples := _fp_pavement(span, maxi(2, ceili(width / 0.5)))
			var pavement: float = samples.max()
			if pavement > sill:
				row = ceili((pavement - _g - FP_PUNCHED_RIM) / FP_PUNCHED_PITCH) * FP_PUNCHED_PITCH
				sill = _g + row + FP_PUNCHED_SILL
				var skin := _mode
				var original := bottom
				_mode = M_STONE
				bottom = minf(top, _g + row + FP_PUNCHED_RIM)
				_wall(_o, end, original, bottom, _b, wall)
				_mode = skin
			if sill < top:
				_fp_record(span, "shader window", samples, pavement, sill, top, top, top, "skin")
	_wall(_o, end, bottom, top, _b, wall)


## Rondo's billboards and continuous fronts are anchored to an edge before ordinary facades.
func _mf_rondo_row(width: float, details: Dictionary) -> Dictionary:
	var end := _w(width, 0.0)
	for row: Dictionary in details.get("faces", []):
		var at: Array = row["at"]
		var anchor := Vector2(at[0], at[1])
		if anchor.distance_to(Geometry2D.get_closest_point_to_segment(anchor, _o, end)) <= 0.32:
			return row
	return {}


func _mf_rondo_inner(arc: Dictionary) -> bool:
	var street: Array = arc["street"]
	return _b.dot(Vector2(street[0], street[1])) >= 0.0


func _mf_rondo_grade(first: float, _pitch: float, floors: int, _top: float, _bridged: bool) -> Dictionary:
	return {"first": first, "floors": floors}


## The arc blocks have shops on the inner curve and flats over entrances on the outer curve.
func _mf_rondo_face(width: float, g: float, top: float, look: Dictionary, details: Dictionary, bridged: bool) -> bool:
	var end := _w(width, 0.0)
	var wall: Color = look["wall"]
	var frame: Color = look["frame"]
	_mode = M_STONE
	var row := _mf_rondo_row(width, details)
	if not row.is_empty():
		if row.has("board"):
			_wall(_o, end, g - 0.4, top, _b, Color(row.get("wall", wall)))
			_mf_rondo_board(width, g, row["board"])
		elif row.has("gallery"):
			_mf_rondo_gallery(width, g, top, look, row["gallery"], bridged)
		elif row.has("ribbon"):
			_mf_rondo_slab(width, g, top, look, row["ribbon"], bridged)
		elif row.has("return"):
			_wall(_o, end, g - 0.4, top, _b, wall)
			var side: Array = row["return"]
			var grade := _mf_rondo_grade(g + 5.03, 2.73, 6, top, bridged)
			_mf_rondo_returns(g + (float(grade["first"]) - (g + 5.03)), top, look, float(side[0]), float(side[1]))
		else:
			_wall(_o, end, g - 0.4, top, _b, Color(row.get("wall", wall)))
		return true
	if not details.has("arc"):
		return false
	var arc: Dictionary = details["arc"]
	if not _mf_rondo_inner(arc):
		_mf_rondo_arc_flats(width, g, top, look, arc, bridged)
		return true
	var original := g + float(look["ground"])
	var pitch := (top - original - 0.45) * 0.5
	var grade := _mf_rondo_grade(original, pitch, 2, top, bridged)
	var ground: float = grade["first"]
	var base := Color(arc["base"])
	_wall(_o, end, g - 0.4, ground, _b, base)
	if width > 0.6:
		kit_shop_band(0.1, width - 0.1, g + 0.46, ground - 0.68, 3.6, PAL_GLASS_STEEL, -1.0,
				grade.get("shop", Callable()))
		var street: Array = arc["street"]
		if width > 2.2 and _b.dot(Vector2(street[0], street[1])) > 0.25:
			var awning := Color(arc["awning"]).lightened(fposmod(_o.x * 0.73, 0.14))
			kit_ledge(0.23, width - 0.23, ground - 0.6, 0.19, awning, 0.76)
			_collide_proud(0.23, width - 0.23, 0.76, original - 0.6, original - 0.41)
	_mode = M_STONE
	var foot := ground
	for k in int(grade["floors"]):
		var sill := ground + k * pitch + 0.83
		var head := sill + 1.54
		_wall(_o, end, foot, sill, _b, Color(arc["band"]))
		_wall(_o, end, sill, head, _b, PAL_GLASS_DARK)
		var bays := maxi(1, roundi(width / 1.28))
		for bay in bays:
			var u := width * (bay + 0.5) / bays
			var half := minf(width * 0.13, 0.075 if bay % 3 else 0.135)
			_kquad(u - half, u + half, sill, head, 0.045, frame)
		foot = head
	_wall(_o, end, foot, top, _b, wall)
	return true


## The outer crescent's thin white piers and slab edges form a grid around the flats.
func _mf_rondo_arc_flats(width: float, g: float, top: float, look: Dictionary, arc: Dictionary, bridged: bool) -> void:
	var frame := Color(arc["grid"])
	var panels: Array = arc["panels"]
	var original := g + 2.66
	var pitch := (top - original - 0.24) / 3.0
	var grade := _mf_rondo_grade(original, pitch, 3, top, bridged)
	var first: float = grade["first"]
	var door_levels: Callable = grade.get("door", Callable())
	_wall(_o, _w(width, 0.0), g - 0.4, first, _b, Color(arc["back_base"]))
	_wall(_o, _w(width, 0.0), first, top, _b, frame)
	if width < 0.86:
		return
	kit_flat(5.5)
	var bays := maxi(1, roundi(width / 3.45))
	var step := width / bays
	var seed := absi(roundi(_o.x * 2.0 + _o.y * 3.0))
	for bay in bays:
		var u := step * (bay + 0.5)
		var half := step * 0.5 - 0.12
		var pattern := (seed + bay) % 5
		if pattern < 3 and step > 1.45:
			var garage := pattern == 0 and step > 2.6
			var door := minf(half - 0.08, 1.13 if garage else 0.49)
			var sill := g + 0.08
			var door_top := g + (2.13 if garage else 2.24)
			if door_levels.is_valid():
				var opening: Array[float] = door_levels.call(Vector2(u - door, u + door), sill, door_top, g - 0.4)
				sill = opening[0]
				door_top = opening[1]
			_kquad(u - door - 0.08, u + door + 0.08, sill - 0.01, door_top + 0.1, 0.033, frame.darkened(0.15))
			_kquad(u - door, u + door, sill, door_top, 0.067, Color(arc["doors"]))
		var reach := (0.74 if pattern < 3 else 0.42) if step > 1.7 else 0.0
		for level in int(grade["floors"]):
			var y := first + level * pitch
			var sill := y + 0.59
			var head := y + pitch - 0.22
			_kquad(u - half, u + half, y + 0.17, head, 0.027, frame.darkened(0.37))
			if step > 2.65:
				kit_casement(u, sill, head - sill - 0.08, minf(half - 0.13, 1.06), frame,
						PAL_GLASS_DARK, Bars.MULLION, false)
			else:
				_kquad(u - half + 0.07, u + half - 0.07, sill, head, 0.065, PAL_GLASS_DARK, _lit_flat(u, sill))
			var color := Color(panels[(seed + bay + (1 if level == 2 else 0)) % panels.size()])
			if reach > 0.0:
				kit_ledge(u - half, u + half, y + 0.18, 0.18, frame, reach)
				_collide_proud(u - half, u + half, reach, original + level * pitch + 0.18, original + level * pitch + 1.03)
				_kbox(u - half + 0.04, u + half - 0.04, reach - 0.11, reach - 0.015,
						y + 0.18, y + 1.03, color)
			else:
				_kquad(u - half, u + half, y + 0.16, y + 0.56, 0.071, color)


## Printed abstract art on a shallow billboard so the end still reads as a blank concrete wall.
func _mf_rondo_board(width: float, g: float, board: Array) -> void:
	var half := minf(width * 0.5 - 0.22, float(board[0]) * 0.5)
	var mid := width * 0.5
	var low := g + float(board[1])
	var high := low + float(board[2])
	var ink := Color(board[3])
	var paper := Color(board[4])
	_kbox(mid - half, mid + half, -0.04, 0.18, low, high, Color("#d4d0c7"))
	_kquad(mid - half + 0.14, mid + half - 0.14, low + 0.14, high - 0.14, 0.215, paper)
	var h := high - low
	_ktri(mid - half * 0.79, low + h * 0.2, mid + half * 0.78, low + h * 0.36,
			mid + half * 0.1, low + h * 0.85, 0.25, ink)
	_ktri(mid - half * 0.22, low + h * 0.30, mid + half * 0.8, low + h * 0.50,
			mid + half * 0.65, low + h * 0.79, 0.286, ink.lightened(0.27))
	_kquad(mid - half * 0.68, mid + half * 0.67, low + h * 0.11, low + h * 0.15, 0.25, ink.darkened(0.12))


## Continuous balcony slabs with alternating solid and open panels, shifted by a bay each floor.
func _mf_rondo_gallery(width: float, g: float, top: float, look: Dictionary, spec: Array, bridged: bool) -> void:
	var wall: Color = look["wall"]
	var dark := wall.darkened(0.60)
	var rail := Color("#414345")
	var grade := _mf_rondo_grade(g + 1.65, 2.73, 5, top, bridged)
	var first: float = grade["first"]
	var shift := first - (g + 1.65)
	var ground_sill: Callable = grade.get("window", Callable())
	_wall(_o, _w(width, 0), g - 0.4, g + 1.55 + shift, _b, wall.darkened(0.29))
	_wall(_o, _w(width, 0), g + 1.55 + shift, top, _b, dark)
	var count := int(spec[0])
	var phase := int(spec[1])
	var bay := (width - 0.44) / count
	var edge := 1.23
	kit_flat(6.0)
	for k in int(grade["floors"]):
		var y := first + 2.73 * k
		_kbox(0.16, width - 0.16, -0.03, edge, y - 0.19, y, wall)
		_collide_proud(0.16, width - 0.16, edge, y - shift - 0.19, y - shift + 0.92)
		for i in count:
			var left := 0.22 + i * bay
			var right := left + bay
			var centre := (left + right) * 0.5
			var sill := y + 0.21
			var height := 1.92
			if k == 0 and ground_sill.is_valid():
				var adjusted := float(ground_sill.call(Vector2(centre - bay * 0.4, centre + bay * 0.4), sill, sill + height))
				height -= adjusted - sill
				sill = adjusted
			kit_casement(centre, sill, height, bay * 0.4, look["frame"], PAL_GLASS_DARK, Bars.THIRDS, false)
			if (i + k + phase) % 2 == 0:
				_kquad(left, right, y, y + 0.92, edge, wall)
			else:
				_kquad(left, right, y + 0.86, y + 0.92, edge, rail)
				var pickets := maxi(3, roundi(bay / 0.31))
				for j in pickets:
					var u := lerpf(left, right, (j + 0.5) / pickets)
					_kquad(u - 0.024, u + 0.024, y, y + 0.86, edge, rail)
		for u: float in [0.2, width - 0.2]:
			var normal := -_a if u < 1.0 else _a
			_wall(_w(u, 0.02), _w(u, edge), y, y + 0.91, normal, wall.darkened(0.11))


## Francuska's other slab has warm infill between wide windows and stacked concrete end balconies.
func _mf_rondo_slab(width: float, g: float, top: float, look: Dictionary, spec: Array, bridged: bool) -> void:
	var wall: Color = look["wall"]
	var left := float(spec[0])
	var right := float(spec[1])
	var bays := int(spec[2])
	var grade := _mf_rondo_grade(g + 5.03, 2.73, 6, top, bridged)
	var first: float = grade["first"]
	var shift := first - (g + 5.03)
	_wall(_o, _w(width, 0), g - 0.4, g + 1.43 + shift, _b, Color("#505051"))
	_wall(_o, _w(width, 0), g + 1.43 + shift, top, _b, wall)
	if width > 4.0:
		kit_shop_band(0.28, width - 0.28, g + 1.61, g + 4.47 + shift, 2.6, PAL_GLASS_STEEL, -1.0,
				grade.get("shop", Callable()))
		kit_ledge(0.10, width - 0.10, g + 1.2 + shift, 0.21, Color("#535456"), 0.48)
	kit_flat(6.0)
	for k in int(grade["floors"]):
		var y := first + 2.73 * k
		var pitch := (right - left) / bays
		_kquad(left, right, y + 0.67, y + 2.08, 0.045, look["accent"])
		kit_face(0.065)
		for j in bays:
			kit_casement(left + (j + 0.5) * pitch, y + 0.69, 1.36, pitch * 0.39,
					look["frame"], PAL_GLASS_DARK, Bars.THIRDS, false)
		kit_face(0.0)
	if left > 1.6:
		_mf_rondo_returns(g + shift, top, look, 0.14, left - 0.14)
	if width - right > 1.6:
		_mf_rondo_returns(g + shift, top, look, right + 0.14, width - 0.14)


func _mf_rondo_returns(g: float, top: float, look: Dictionary, left: float, right: float) -> void:
	for k in 6:
		var y := g + 5.2 + 2.73 * k
		if y + 1.1 < top:
			kit_balcony_run(left, right, y, Rail.SOLID, look["wall"], look["wall"], 1.16)


func _mf_rondo_crown(y: float, crown: Dictionary) -> void:
	var steel := Color("#484b4e")
	var rail: Array = crown["rail"]
	var ring := _circle(Vector2(rail[0], rail[1]), float(rail[2]), 16)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_ledge(0.04, width - 0.04, y + 0.86, 0.09, steel, 0.05)
		kit_ledge(0.04, width - 0.04, y + 0.39, 0.07, steel, 0.05)
		var u := width * 0.5
		_kbox(u - 0.04, u + 0.04, -0.04, 0.05, y, y + 0.86, steel)
	for mast: Array in crown["masts"]:
		var foot := Vector3(mast[0], y, mast[1])
		var tip := foot + Vector3.UP * float(mast[2])
		_beam(foot, tip, 0.17, steel, false, M_STONE)
		var arm := Vector3(float(mast[3]), 0.0, float(mast[4]))
		_beam(tip - arm - Vector3.UP * 0.26, tip + arm - Vector3.UP * 0.26, 0.11, steel, false, M_STONE)


func _mf_profile_face(_width: float, _ground: float, _foot: float, _top: float, _look: Dictionary, _style: String, _bridged: bool) -> bool:
	return false


func _mf_part_top(poly: PackedVector2Array, slope: Array[bool], g: float, y0: float, top: float,
		look: Dictionary, roof: Dictionary, bridged: bool) -> void:
	var wall: Color = look["wall"]
	var n := poly.size()
	var pitched := false
	if not roof.is_empty():
		var open: Array[bool] = []
		for i in n:
			open.append(_mf_open(poly[i], poly[(i + 1) % n], roof["open"]))
		var rise := float(roof["rise"])
		pitched = _mf_slopes(poly, open, top, rise, float(look.get("roof_in", rise * 1.43)), look)   # 35 degrees, steeper where the part is narrow
	elif look.get("roof_shape", "flat") == "mansard":
		pitched = _mf_slopes(poly, slope, top, float(look.get("roof_rise", 3.0)), float(look.get("roof_in", 2.4)), look)
	if not pitched:
		_cap(poly, top, look["roof"])
	elif look.has("dormers"):
		_mf_dormers(poly, slope, top, look)
	if bridged:
		_soffit(poly, y0, wall.darkened(0.3))
	if look.has("flues"):
		_mf_flues(poly, top + (float(roof["rise"]) if pitched and not roof.is_empty() else 0.25), int(look["flues"]), look)
	_mf_roofscape(poly, top, float(roof["rise"]) if pitched and not roof.is_empty() else 0.0, look)
	if pitched:
		return
	if look.has("eaves"):
		var edge: Array = look["eaves"]
		_ring_slab(poly, top - float(edge[1]), top + 0.2, float(edge[0]), edge[2])
		_cap(poly, top + 0.2, look["roof"])
		for i in n:
			var a := poly[i]
			var b := poly[(i + 1) % n]
			if a.distance_to(b) > 0.5:
				_mf_low_rail(0.0, kit_front_out(a, b, _out(poly, a, b)), top - float(edge[1]), top + 0.2, float(edge[0]))
	else:
		_parapet(poly, top, 0.7, wall)
	if look.has("skylight") and Geometry2D.is_point_in_polygon(look["skylight"][0], poly):
		_mf_skylight(poly, look["skylight"][0], look["skylight"][1], top)
	if not look.get("plant", true):
		return
	var plant := Geometry2D.offset_polygon(poly, -3.2)
	if plant.size() == 1 and _area(plant[0]) > 30.0 and top - g >= 12.0:   # no plant room on a podium
		_prism(_simplify(plant[0], 0.8), top, top + 2.6, wall.darkened(0.14), (look["roof"] as Color).darkened(0.1), M_STONE, M_STONE)


## Each setback removes a storey from the base and offsets the previous ring inwards.
## A narrow part that cannot hold the full sequence keeps its original roof.
func _mf_tiers(poly: PackedVector2Array, height: float, look: Dictionary) -> Array:
	var rows: Array = look.get("setbacks", [])
	if rows.is_empty() or height < float(look.get("setback_min", 0.0)):
		return []
	var low := height
	for row: Array in rows:
		low -= float(row[1])
	if low < 3.0:
		return []
	var tiers: Array = []
	var ring := poly
	for row: Array in rows:
		var rings := Geometry2D.offset_polygon(ring, -float(row[0]), Geometry2D.JOIN_MITER)
		if row.size() > 3:
			var selected: Array[bool] = []
			for i in ring.size():
				selected.append(_mf_edge_at(ring[i], ring[(i + 1) % ring.size()], row[3]))
			if not selected.has(true):
				return []
			rings = [_mf_top_ring(ring, selected, float(row[0]))]
		if rings.size() != 1 or _area(rings[0]) < 6.0:
			return []
		ring = kit_ccw(_simplify(rings[0], 0.25))
		var high := low + float(row[1])
		tiers.append([ring, low, high, row[2]])
		low = high
	return tiers


## A data anchor on an edge, away from its ends so it selects a single face.
func _mf_edge_at(a: Vector2, b: Vector2, anchors: Array) -> bool:
	for at: Array in anchors:
		var p := Vector2(at[0], at[1])
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= 0.55:
			return true
	return false


## The look's tenement dress on the current face (`_mf_site`: base, cornice, gable).
func _mf_trimmings(width: float, g: float, top: float, look: Dictionary, bridged: bool) -> void:
	if look.has("base") and not bridged:
		kit_ledge(0.0, width, g + float(look["base"][1]) - 0.1, 0.24, (look["base"][0] as Color).darkened(0.1), 0.12)
	if look.has("cornice"):
		var c: Array = look["cornice"]
		var drop := float(c[3]) if c.size() > 3 else 0.0
		kit_ledge(0.0, width, top - drop - float(c[1]) - 0.06, float(c[1]), c[2], float(c[0]))
	if look.has("gable"):
		var spec: Array = look["gable"]
		var hw := float(spec[1])
		var u := clampf(width * float(spec[0]), hw, maxf(hw, width - hw))
		var here := spec.size() < 5 or _w(width * 0.5, 0.0).distance_to(Vector2(float(spec[3]), float(spec[4]))) < 4.0
		if here and width >= hw * 2.0:
			_mf_gable(u, hw, top - 0.3, float(spec[2]) + 0.3, look["wall"])


## A round-topped gable on the current face from `y`, `h` high in the middle: ten strips under half
## an ellipse on low shoulders, half a metre thick, with a front, a back and a top.
func _mf_gable(u: float, hw: float, y: float, h: float, wall: Color) -> void:
	var strips := 10
	var last := Vector2.ZERO
	var at := func(p: Vector2, v: float) -> Vector3:
		var q := _w(p.x, v)
		return Vector3(q.x, p.y, q.y)
	var out := Vector3(_b.x, 0.0, _b.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	for k in strips + 1:
		var t := -1.0 + 2.0 * k / strips
		var p := Vector2(u + hw * t, y + h * (0.3 + 0.7 * sqrt(maxf(0.0, 1.0 - t * t))))
		if k > 0:
			var foot0 := Vector2(last.x, y)
			var foot1 := Vector2(p.x, y)
			for side: Array in [[_face + 0.1, out], [_face - 0.5, -out]]:
				_quad(at.call(foot0, side[0]), at.call(foot1, side[0]), at.call(p, side[0]), at.call(last, side[0]), side[1], wall,
						Vector2(foot0.x, y - _g), Vector2(foot1.x, y - _g), Vector2(p.x, p.y - _g), Vector2(last.x, last.y - _g), p.y - _g)
			var up := (Vector3.UP * (p.x - last.x) - along * (p.y - last.y)).normalized()
			_quad(at.call(last, _face + 0.1), at.call(p, _face + 0.1), at.call(p, _face - 0.5), at.call(last, _face - 0.5), up, wall.lightened(0.15))
		last = p
	_kbox(u - hw - 0.02, u - hw + 0.04, _face - 0.46, _face + 0.06, y + 0.02, y + h * 0.3 - 0.02, wall)
	_kbox(u + hw - 0.04, u + hw + 0.02, _face - 0.46, _face + 0.06, y + 0.02, y + h * 0.3 - 0.02, wall)


## Dormers over the street faces of a sloped roof, about `dormers` metres apart, set back from the eave.
func _mf_dormers(poly: PackedVector2Array, slope: Array[bool], top: float, look: Dictionary) -> void:
	var step := float(look["dormers"])
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var width := a.distance_to(b)
		if not slope[i] or width < 4.0:
			continue
		var out := _out(poly, a, b)
		var count := maxi(1, roundi(width / step))
		for k in count:
			kit_dormer(a.lerp(b, (k + 0.5) / count) - out * 1.3, out, top + 0.75, (look["roof"] as Color).darkened(0.12), look["frame"])


## Ventilation stacks on a roof at `top`: `count` low brick boxes under dark lids in two rows along the
## part's longest wall, as every pre-1970 Warsaw block carries.
func _mf_flues(poly: PackedVector2Array, top: float, count: int, look: Dictionary) -> void:
	var along := Vector2.RIGHT
	var best := 0.0
	for i in poly.size():
		var d := poly[(i + 1) % poly.size()] - poly[i]
		if d.length() > best:
			best = d.length()
			along = d.normalized()
	var side := Vector2(-along.y, along.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in poly:
		var q := Vector2(p.dot(along), p.dot(side))
		lo = lo.min(q)
		hi = hi.max(q)
	var room := Geometry2D.offset_polygon(poly, -1.6)
	if room.is_empty():
		return
	var rows := maxi(2, floori((hi.y - lo.y) / 6.0))
	var steps := maxi(1, ceili(float(count) / rows))
	var stack := (look["wall"] as Color).darkened(0.12)
	var body := Vector2(0.95, 0.42)
	for k in steps * rows:
		var at := Vector2(lerpf(lo.x, hi.x, (k / rows + 0.5 + 0.22 * (k % 2)) / steps), lerpf(lo.y, hi.y, (k % rows + 0.5) / rows))
		var spot := along * at.x + side * at.y
		if not room.any(func(r: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(spot, r)):
			continue
		var turn := along if k % 3 else side
		var across := Vector2(-turn.y, turn.x)
		var box := PackedVector2Array()
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			box.append(spot + turn * c.x * body.x + across * c.y * body.y)
		_prism(box, top - 0.6, top + 0.75, stack, Color("#565b61"), M_STONE, M_STONE)


## The look's `vents` and `huts` on a part's roof: `top` the eave, `rise` the ridge over it.
func _mf_roofscape(poly: PackedVector2Array, top: float, rise: float, look: Dictionary) -> void:
	var col := Color.WHITE
	var pitch := 0.0
	if look.has("vents"):
		pitch = float(look["vents"][0])
		col = look["vents"][1]
	var keep := [_o, _a, _b]
	var longest := Vector2.ZERO
	var placed: Array[Vector2] = []
	for i in poly.size():
		var a := poly[i]
		var d := poly[(i + 1) % poly.size()] - a
		if d.length() > longest.length():
			longest = d
		if pitch <= 0.0 or d.length() < 14.0:
			continue
		_a = d.normalized()
		_b = -_out(poly, a, a + d)
		var count := maxi(1, roundi(d.length() / pitch))
		for k in count:
			# Slabs of two lengths, a little off the even step, so the rows don't read as a pattern.
			_o = a + _a * d.length() * (k + (0.38 if (k + i) % 3 == 0 else 0.55)) / count + _b * 3.3
			var half := 1.3 if (k + i) % 2 == 0 else 0.7
			var free := Geometry2D.is_point_in_polygon(_w(0.0, half + 0.5), poly) and Geometry2D.is_point_in_polygon(_w(0.0, -half - 0.5), poly)
			for q in placed:
				free = free and q.distance_to(_o) > 3.6
			if free:
				placed.append(_o)
				_lbox(0.0, 0.0, 0.3, half, top - 0.1, top + rise * 0.75 + 0.6, col, M_STONE, col.darkened(0.22))
	_a = longest.normalized()
	_b = Vector2(-_a.y, _a.x)
	for hut: Array in look.get("huts", []):
		_o = Vector2(hut[0], hut[1])
		if Geometry2D.is_point_in_polygon(_o, poly):
			_lbox(0.0, 0.0, float(hut[2]), float(hut[3]), top - 0.1, top + rise + float(hut[4]), look["wall"], M_STONE, look["roof"])
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]
	_mode = M_STONE


## A square glass pyramid on a flat roof at `top`, set square to the part's longest wall: a pale
## kerb, four panes a fifth as high as they are wide, pale ribs on the hips and across each pane.
func _mf_skylight(poly: PackedVector2Array, at: Vector2, half: float, top: float) -> void:
	var along := Vector2.RIGHT
	var best := 0.0
	for i in poly.size():
		var d := poly[(i + 1) % poly.size()] - poly[i]
		if d.length() > best:
			best = d.length()
			along = d.normalized()
	var side := Vector2(-along.y, along.x)
	var ring := PackedVector2Array()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		ring.append(at + (along * c.x + side * c.y) * half)
	var pale := Color("#d9dcdb")
	_mode = M_STONE
	_prism(Geometry2D.offset_polygon(ring, 0.5, Geometry2D.JOIN_MITER)[0], top, top + 0.5, pale, pale, M_STONE, M_STONE)
	var y := top + 0.55
	var tip := Vector3(at.x, y + half * 0.4, at.y)
	for i in 4:
		var p := Vector3(ring[i].x, y, ring[i].y)
		var q := Vector3(ring[(i + 1) % 4].x, y, ring[(i + 1) % 4].y)
		var n := (q - p).cross(tip - p).normalized()
		if n.y < 0.0:
			n = -n
		_mode = M_GLASS
		_tri(p, q, tip, n, Color("#4f7597"), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_mode = M_STONE
		_beam(p + Vector3.UP * 0.05, tip + Vector3.UP * 0.05, 0.14, pale)
		for t: float in [0.33, 0.66]:
			_beam(p.lerp(tip, t) + n * 0.05, q.lerp(tip, t) + n * 0.05, 0.09, pale)
			_beam(p.lerp(q, t) + n * 0.05, tip.lerp(p.lerp(q, 0.5), 0.05) + n * 0.05, 0.09, pale)


## Sloped roof faces over `poly` from the eaves at `top` up `rise` m: every edge flagged in `slope`
## moves in `inset` m, the rest stay put (party walls, or a mansard's back), and each edge's quad
## joins the eave ring to that top ring (a slope in the roof colour, or a straight wall where the
## edge stayed), closed by a flat top. One ring to another, so the roof meets every wall with no
## gap. Where the top ring would fold over itself (a narrow part) the inset is tried smaller twice
## (a steeper roof); then false, nothing drawn, and the caller roofs it flat.
func _mf_slopes(poly: PackedVector2Array, slope: Array[bool], top: float, rise: float, inset: float, look: Dictionary) -> bool:
	var ring := _mf_slope_ring(poly, slope, inset)
	if ring.is_empty():
		return false
	_mf_roof_faces(poly, ring, slope, top, top + rise, look)
	return true


func _mf_slope_ring(poly: PackedVector2Array, slope: Array[bool], inset: float) -> PackedVector2Array:
	if not slope.has(true):
		return PackedVector2Array()
	for k in 3:
		var ring := _mf_top_ring(poly, slope, inset * pow(0.6, k))
		if not ring.is_empty():
			return ring
	return PackedVector2Array()


## Height of the closed roof at a point inside its outline, including its inclined faces.
func _mf_roof_y(p: Vector2, poly: PackedVector2Array, ring: PackedVector2Array, top: float, rise: float) -> float:
	if rise == 0.0 or Geometry2D.is_point_in_polygon(p, ring):
		return top + rise
	for i in poly.size():
		var j := (i + 1) % poly.size()
		var a := poly[i]
		var out := _out(poly, a, poly[j])
		var d := (a - ring[i]).dot(out)
		if d > 0.04 and Geometry2D.is_point_in_polygon(p, PackedVector2Array([a, poly[j], ring[j], ring[i]])):
			return top + rise * clampf((a - p).dot(out) / d, 0.0, 1.0)
	return top


## True when the edge a-b lies along one of `open` ([x0, z0, x1, z1] segments, within 0.8 m).
func _mf_open(a: Vector2, b: Vector2, open: Array) -> bool:
	var mid := (a + b) * 0.5
	for e: Array in open:
		if Geometry2D.get_closest_point_to_segment(mid, Vector2(e[0], e[1]), Vector2(e[2], e[3])).distance_to(mid) < 0.8:
			return true
	return false


## The top ring of `_mf_slopes`, or empty where it would fold over itself.
func _mf_top_ring(poly: PackedVector2Array, slope: Array[bool], inset: float) -> PackedVector2Array:
	var n := poly.size()
	var ring := PackedVector2Array()
	ring.resize(n)
	for i in n:
		var j := (i + n - 1) % n   # the edge into corner i
		var a0 := poly[j]
		var a1 := poly[i]
		var b0 := poly[i]
		var b1 := poly[(i + 1) % n]
		var na := _out(poly, a0, a1) * (inset if slope[j] else 0.0)
		var nb := _out(poly, b0, b1) * (inset if slope[i] else 0.0)
		var hit = Geometry2D.line_intersects_line(a1 - na, a1 - a0, b0 - nb, b1 - b0)
		if hit == null:   # the two edges run on in one line
			hit = poly[i] - (na if slope[j] else nb)
		ring[i] = hit
	# The top ring must keep the outline's turn and every edge's direction, inside the outline.
	if Geometry2D.is_polygon_clockwise(ring) != Geometry2D.is_polygon_clockwise(poly) or _area(ring) < 4.0:
		return PackedVector2Array()
	for i in n:
		var k := (i + 1) % n
		if (ring[k] - ring[i]).dot(poly[k] - poly[i]) <= 0.0:
			return PackedVector2Array()
		if not Geometry2D.is_point_in_polygon(ring[i], poly) and poly[i].distance_to(ring[i]) > 0.01:
			return PackedVector2Array()
	return ring


## The faces of `_mf_slopes`: a quad per edge from the eave ring at `top` to `ring` at `y1`, and the top.
func _mf_roof_faces(poly: PackedVector2Array, ring: PackedVector2Array, slope: Array[bool], top: float,
		y1: float, look: Dictionary, cap := true) -> void:
	var n := poly.size()
	var wall: Color = look["wall"]
	var roof: Color = look["roof"]
	var keep := _mode
	_mode = M_STONE
	for i in n:
		var k := (i + 1) % n
		if poly[i].distance_to(poly[k]) < 0.05:
			continue
		var p0 := Vector3(poly[i].x, top, poly[i].y)
		var p1 := Vector3(poly[k].x, top, poly[k].y)
		var q1 := Vector3(ring[k].x, y1, ring[k].y)
		var q0 := Vector3(ring[i].x, y1, ring[i].y)
		var out := _out(poly, poly[i], poly[k])
		var nrm := (p1 - p0).cross(q0 - p0).normalized()
		if nrm.dot(Vector3(out.x, 0.0, out.y)) < 0.0:
			nrm = -nrm
		var col: Color = roof if slope[i] else look.get("party", wall)
		var u0 := Vector2(0.0, top - _g)
		var u1 := Vector2(poly[i].distance_to(poly[k]), top - _g)
		_quad(p0, p1, q1, q0, nrm, col, u0, u1, Vector2(u1.x, y1 - _g), Vector2(0.0, y1 - _g), y1 - _g)
	if cap:
		_cap(ring, y1, roof.darkened(0.06))
	_mode = keep


## One face on the current front in `style` (see `fronts`): the shop floor's glazing on a part
## that stands on the ground, then every floor in the look's rhythm. Returns the look's panel
## band on this face (y from, y to) for the wall behind, or zero.
func _mf_face(width: float, g: float, y0: float, top: float, look: Dictionary, style: String, bridged: bool) -> Vector2:
	var wall: Color = look["wall"]
	var floor_h: float = look["floor"]
	var ground: float = look["ground"]
	var nominal := y0 + 0.3 if bridged else g + (ground if ground > 0.0 else 0.6)
	var first := maxf(nominal, _fp_first) if _fp_on_grade() else nominal
	var shift := first - nominal
	# `gate` [half width, height to the springing]: an arched gateway (brama) in the middle of the
	# street face, the shop band either side of it and no window over its head (Wilcza 35's wing).
	var gate: Array = look.get("gate", []) if not bridged else []
	var gate_top := -INF
	var mid := width * 0.5
	if not gate.is_empty():
		var spring := float(gate[1])
		var half := float(gate[0])
		var portal := _fp_gateway(mid, g, g + spring + shift, half, y0 - 0.4, first, top)
		var height := portal[1] - portal[0] if _fp_on_grade() or portal[0] > g else spring
		kit_gateway(mid, portal[0], height, half, wall.darkened(0.12))
		gate_top = g + spring + half + 0.3
	if not bridged:
		var sampler := _fp_band_sill.bind(first) if _fp_face_auto else Callable()
		for span: Vector2 in _mf_legacy_shops(width, ground, look, gate):
			if span.y - span.x >= 1.5:
				kit_shop_band(span.x, span.y, g + 0.4, g + ground - 0.8 + shift, 3.3, PAL_GLASS_STEEL, -1.0, sampler)
				kit_ledge(span.x + 0.15, span.y - 0.15, g + ground - 0.55 + shift, 0.3, wall.darkened(0.12), 0.1)
	var widths := _mf_units(width - 0.8, float(look["unit_w"]), look["unit"])
	var cols := kit_rhythm(0.4, width - 0.4, widths)
	var floors := floori((top - 0.5 - first) / floor_h)
	if floors < 1 or cols.is_empty():
		return Vector2.ZERO
	var trim: Color = look.get("trim", Color(0, 0, 0, 0))
	if look.has("fins"):
		for c in cols.size() + 1:
			var u := clampf((cols[c - 1] + cols[c]) * 0.5 if c > 0 and c < cols.size() else (0.2 if c == 0 else width - 0.2), 0.2, width - 0.2)
			_kbox(u - 0.14, u + 0.14, _face - 0.04, _face + float(look["fins"][1]), first, top - 0.5, look["fins"][0])
	if look.has("awning") and ground > 0.0 and not bridged:
		for c in cols.size():
			var hw := minf(1.5, width / cols.size() * 0.42)
			_kbox(cols[c] - hw, cols[c] + hw, _face - 0.04, _face + 0.95, g + ground - 1.15 + shift, g + ground - 0.95 + shift, look["awning"])
	var band := Vector2.ZERO
	kit_flat(float(look.get("flat_width", float(look["unit_w"]) * 0.67)))
	var bands: bool = look["bands"] and style != "windows" and width >= 6.0
	var rail: Rail = look["rail"]
	if style == "full" and look.has("panel") and floors > int(look["panel"][2]) + 1:
		var field: Array = look["panel"]
		band = Vector2(first + floor_h * int(field[1]), first + floor_h * (int(field[2]) + 1))
	var win: Array = look.get("win", [0.8, 1.5, 0.95])
	var balc: Array = look.get("balc", [])
	var unit_n: int = (look["unit"] as Array).size()
	var in_unit := width - 0.8 >= float(look["unit_w"]) * 0.85   # `_mf_units` repeated the unit
	var span := 0.0
	for w in widths:
		span += float(w)
	for k in floors:
		var y := first + floor_h * k
		var old_y := nominal + floor_h * k
		var sampler := _fp_sill_sampler(_fp_face_auto and k == 0, first)
		if look.get("course") is Color:
			_kquad(0.0, width, y - 0.22, y + 0.05, _face + 0.045, look["course"])
		if bands:
			kit_balcony_run(0.25, width - 0.25, y + 0.1, rail, look["accent"], wall.darkened(0.08), 1.1, wall)
			_mf_low_rail(0.25, width - 0.25, old_y - 0.08, old_y + 1.1, 1.1)
		var balc_floor := not balc.is_empty() and in_unit and style == "full" and k >= int(look.get("balc_from", 1)) \
				and k <= int(look.get("balc_to", floors - 1))
		for c in cols.size():
			if balc_floor and balc.has(c % unit_n):
				var hw := minf(1.8, float(widths[c]) / span * (width - 0.8) * 0.5 - 0.15)
				if hw > 0.6:
					kit_balcony_run(cols[c] - hw, cols[c] + hw, y + 0.1, rail, look["accent"], wall.darkened(0.08),
							float(look.get("balc_d", 1.1)), wall)
					_mf_low_rail(cols[c] - hw, cols[c] + hw, old_y - 0.08, old_y + 1.1, float(look.get("balc_d", 1.1)))
			if is_equal_approx(float(widths[c]), 1.5) and style != "windows":
				kit_loggia(cols[c], y + 0.1, floor_h - 0.35, 1.5, rail, look["accent"], wall,
						PAL_GLASS_DARK, 0.42, true, sampler)
			elif style != "stacks" and not (not gate.is_empty() and absf(cols[c] - mid) < float(gate[0]) + 0.6 \
					and y + float(win[2]) < gate_top):
				var sill := y + float(win[2])
				var tall := float(win[1])
				var half := float(win[0])
				if sampler.is_valid():
					var adjusted := _fp_grade_sill(Vector2(cols[c] - half, cols[c] + half), sill, sill + tall, first)
					tall -= adjusted - sill
					sill = adjusted
				if tall > 0.0:
					kit_casement(cols[c], sill, tall, half, look["frame"], PAL_GLASS_DARK, look["bars"], false, trim)
				if look.has("heads"):
					_kquad(cols[c] - float(win[0]) - 0.22, cols[c] + float(win[0]) + 0.22, y + float(win[2]) + float(win[1]) + 0.1,
							y + float(win[2]) + float(win[1]) + 0.36, _face + 0.13, look["heads"])
	kit_shade(0.0, width, top - 0.05, 0.4, wall)
	return band


## What stands `depth` out of the wall and its collider between the heights `low` and `high` (a balcony, an
## awning, a front drawn forward) stops the car where it is at bumper height. A house's own ground is the
## lowest under it, so on a slope an upper balcony can meet the street: the ground is read in front of every
## 4 m piece.
func _mf_low_rail(u0: float, u1: float, low: float, high: float, depth: float) -> void:
	const BUMPER := 1.2
	const KERB := 0.4
	var v := _face + depth
	var n := maxi(1, ceili((u1 - u0) / 4.0))
	for k in n:
		var a := lerpf(u0, u1, float(k) / n)
		var b := lerpf(u0, u1, float(k + 1) / n)
		for u: float in [a, (a + b) * 0.5, b]:
			var p := _w(u, v + 0.3)
			var ground: float = map.terrain_height(p.x, p.y)
			if low < ground + BUMPER and high > ground + KERB:
				_collide(PackedVector2Array([_w(a, 0.0), _w(a, v), _w(b, v), _w(b, 0.0)]), false)
				break


## `unit` (a `kit_rhythm` list) repeated as often as `length` holds units `unit_w` metres wide;
## a face too short for one unit gets plain bays about 3.4 m wide.
func _mf_units(length: float, unit_w: float, unit: Array) -> Array:
	var out: Array = []
	if length < unit_w * 0.85:
		for k in maxi(1, floori(length / 3.4)):
			out.append(1)
		return out
	for k in maxi(1, roundi(length / unit_w)):
		out.append_array(unit)
	return out


# --- plain houses drawn whole: helpers of mdm_houses.gd and zbawiciela_houses.gd ------------------

const MH_CLEAR := Color(0, 0, 0, 0)
const MH_GLASS := Color("#47535d")
const MH_WHITE := Color("#eeebe3")
const MH_ZINC := Color("#a9b2b8")
const MH_FELT := Color("#4b4e54")


## One site over the mapped outlines that hold the anchors. The map drops its own house by the mean
## of its corners and the measured roof by the middle of its box; a bent outline can leave either
## point outside, so a small square on each joins the zone.
func _mh_find(key: String, anchors: Array, rings: Array) -> bool:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return false
		zones.append(ring)
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			# Even a middle just inside counts: the measured outline differs by half a metre.
			zones.append(_square(middle, 1.2))
	_add_site(key, zones)
	if not rings.is_empty():
		sites[-1]["box"] = sites[-1]["box"].grow(1.5)
		var picks: Array[PackedVector2Array] = []
		picks.assign(rings)
		sites[-1]["pick_rings"] = picks
	return true


func _mh_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var width := kit_front_out(ring[edge], ring[(edge + 1) % ring.size()], _out(ring, ring[edge], ring[(edge + 1) % ring.size()]))
	kit_night(profile)
	return width


## A seamed sheet slope between plan points in world metres: the eave a-b, the ridge d-c.
func _mh_slope(a: Vector2, b: Vector2, c: Vector2, d: Vector2, ya: float, yb: float, yc: float, yd: float, colour: Color, step := 1.4) -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	kit_seamed_pitch(Vector3(a.x, _g + ya, a.y), Vector3(b.x, _g + yb, b.y), Vector3(d.x, _g + yd, d.y), Vector3(c.x, _g + yc, c.y), colour, step)


## A flat roof behind a kerb: walls to `top`, the felt 0.45 m lower.
func _mh_flat(ring: PackedVector2Array, foot: float, top: float, wall: Color, felt: Color, kerb: Color) -> void:
	_prism(ring, _g + foot, _g + top, wall, MH_CLEAR, M_STONE)
	_mode = M_STONE
	_cap(ring, _g + top - 0.45, felt)
	var inner := _ring_out(ring, -0.4)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_wall(inner[j], inner[i], _g + top - 0.45, _g + top, -_out(ring, ring[i], ring[j]), kerb.darkened(0.15))
	_strip(inner, ring, _g + top, kerb)


## A box in world metres on a roof, its long side along `along`.
func _mh_box(at: Vector2, along: Vector2, half: Vector2, y0: float, y1: float, colour: Color, top := MH_CLEAR) -> void:
	_o = at
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	_lbox(0.0, 0.0, half.x, half.y, _g + y0, _g + y1, colour, M_STONE, top)
