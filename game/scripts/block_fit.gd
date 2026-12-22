class_name BlockFit
extends RefCounted
## Fits a modelled street block's walls to the measured roof drawn over them (F 2026-12-22, Emilii
## Plater by Wilcza from the helicopter: "the walls come out from behind the roof, they stick out at
## the sides"). The walls come from the block's model (game/data/street_blocks), the roof from
## GUGiK's LoD2, and the two sources disagree about heights: map_builder.gd `_lift_block_roof` moves
## a roof as one piece to where most of its walls end, so some walls still stand over it like the
## side of an open box and others end under it with a gap below the eave.
## The roof is the measured one, so the walls follow it:
##   - `cap(p, y)`: a wall point over the roof comes down to it (a flat roof keeps a parapet of
##     PARAPET m, a pitched one none), and a wall well inside the roof ends under it. Points
##     move, no triangle is cut, so a closed model stays closed;
##   - `skirts(...)`: LoD2's own walls where they stand higher than the model's (a gable, a step
##     between two roofs, a low front) close the gap from the model's top to the roof.
##   - `close_open(...)`: a wing LoD2 has no roof over, and whose model has none either, gets a flat
##     lid at its walls' height (before: a shaft open to the ground).
## landmarks.gd holds one while a sector (or the whole city) is built: `_build_lod2` adds each
## replaced run whose roof is kept, `_build_block` asks for its block's. Same on both city paths.
## No new draw call: the pieces join the block's own surface.

const CELL := 4.0
## How far (plan, m) from a wall point its roof may lie: LoD2's walls stand up to a metre off the
## model's outline, and a cornice reaches past both.
const REACH := 1.6
## A roof this much higher within STEP_REACH is a taller part's own (a tower's wall over a low wing).
const STEP := 1.0
const STEP_REACH := 1.0
const FLAT_Y := 0.97       ## a roof's normal over this is flat: it may keep a parapet
const PARAPET := 0.6       ## m, EAVE_GAP of map_builder's lift
const LIP := 0.04          ## m, a capped wall's top over a pitched roof (no shared plane, no rim)
const INNER := 0.7         ## m, a wall this far in from every edge of its roof is under it
const SINK := 0.3          ## m, how far under the roof such a wall ends
## m, a model standing more than this over the roof there is a taller part LoD2 doesn't have (a
## tower built since, over its podium): it keeps its height.
const TOWER := 6.5
const GAP := 0.15          ## m, a gap under the roof smaller than this stays
const OPEN_MIN := 6.0      ## m2, an outline's part with no roof smaller than this is an edge, not a wing
const LID_OVER := 0.6      ## m, a lid reaches this far past the outline
const PIECE := 1.0         ## m, the shortest piece a skirt is split into

var _roofs := PackedVector3Array()   ## three per triangle, after the lift
var _flat := PackedByteArray()       ## one per triangle
var _walls := PackedVector3Array()   ## LoD2's own walls of the same runs, lifted with their roofs
var _wall_n := PackedVector3Array()  ## one per triangle, pointing out


func add_roof(a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	_roofs.append(a)
	_roofs.append(b)
	_roofs.append(c)
	_flat.append(1 if absf(n.y) > FLAT_Y else 0)


func add_wall(a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	_walls.append(a)
	_walls.append(b)
	_walls.append(c)
	_wall_n.append(n)


## The part of it over (and under) one block: a fit for `zone` (the block's outline, a little grown),
## or null when LoD2 has no roof there (the model stays as it is).
func block(zone: PackedVector2Array) -> Block:
	var b := Block.new()
	for t in _flat.size():
		var p := _roofs[t * 3]
		var q := _roofs[t * 3 + 1]
		var r := _roofs[t * 3 + 2]
		if Geometry2D.is_point_in_polygon(Vector2(p.x + q.x + r.x, p.z + q.z + r.z) / 3.0, zone):
			b.add(p, q, r, _flat[t] == 1)
	if b.tris.is_empty():
		return null
	for t in _wall_n.size():
		var n := Vector2(_wall_n[t].x, _wall_n[t].z)
		if n.length() < 0.1:
			continue
		# By the middle of its longest side in plan, which both halves of a wall share: by its own
		# centre one half was the block's and the other nobody's, and half a wall was drawn.
		var m := Vector2.ZERO
		var longest := -1.0
		for i in 3:
			var p := Vector2(_walls[t * 3 + i].x, _walls[t * 3 + i].z)
			var q := Vector2(_walls[t * 3 + (i + 1) % 3].x, _walls[t * 3 + (i + 1) % 3].z)
			if p.distance_to(q) > longest + 0.001:
				longest = p.distance_to(q)
				m = (p + q) * 0.5
		if Geometry2D.is_point_in_polygon(m - n.normalized(), zone):
			b.walls.append(t)
	b.of = self
	return b


## One block's roof, and its model's wall tops as they are drawn.
class Block:
	var tris: Array[Array] = []   ## [a, b, c (plan), a.y, b.y, c.y, flat]
	var walls := PackedInt32Array()
	var of: BlockFit
	var _grid := {}               ## cell -> triangle indexes within REACH
	var _tops := {}               ## cell -> [[a, b (plan), a.y, b.y], ...]: the model's drawn wall tops

	var _model := {}              ## the same for the model as it comes

	func add(a: Vector3, b: Vector3, c: Vector3, flat: bool) -> void:
		var pa := Vector2(a.x, a.z)
		var pb := Vector2(b.x, b.z)
		var pc := Vector2(c.x, c.z)
		if absf((pb - pa).cross(pc - pa)) < 0.01:
			return
		_put(_grid, [pa, pb, pc], tris.size(), REACH)
		tris.append([pa, pb, pc, a.y, b.y, c.y, flat])

	static func _put(grid: Dictionary, pts: Array, what: Variant, grow: float) -> void:
		var box := Rect2(pts[0], Vector2.ZERO)
		for q: Vector2 in pts:
			box = box.expand(q)
		box = box.grow(grow)
		for i in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
			for j in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
				var key := Vector2i(i, j)
				if not grid.has(key):
					grid[key] = []
				(grid[key] as Array).append(what)

	## The roof at plan point `p`: Vector2(its height, how far over it a wall may stand), or
	## (NAN, 0) with no roof within REACH.
	func roof_at(p: Vector2) -> Vector2:
		var best := INF
		var y := NAN
		var flat := false
		var near: Array[Vector2] = []   # (height, flat) of each roof within STEP_REACH
		for k: int in _grid.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
			var t: Array = tris[k]
			var q := _closest(p, t)
			var d := p.distance_to(q)
			if d > REACH:
				continue
			var h := _height(q, t)
			if d <= STEP_REACH:
				near.append(Vector2(h, 1.0 if t[6] else 0.0))
			# At a shared edge the higher: two planes that meet there give the same height.
			if d < best - 0.001 or (d < best + 0.001 and h > y):
				best = minf(best, d)
				y = h
				flat = t[6]
		if is_nan(y):
			return Vector2(NAN, 0.0)
		var under := _under(p, y)
		if not is_nan(under):
			return Vector2(under, -SINK)
		var top := y
		for v in near:
			if v.x > y + STEP and v.x > top:
				top = v.x
				flat = v.y > 0.5
		return Vector2(top, PARAPET if flat else LIP)

	## The lowest roof round `p` when it lies well inside one (roof on every side within INNER, no step
	## between them), else NAN: an attic wall or a wall between two houses there ends under the roof.
	func _under(p: Vector2, y: float) -> float:
		var low := y
		for d: Vector2 in [Vector2.ZERO, Vector2(INNER, 0), Vector2(-INNER, 0), Vector2(0, INNER), Vector2(0, -INNER)]:
			var h := -INF
			var q := p + d
			for k: int in _grid.get(Vector2i(floori(q.x / CELL), floori(q.y / CELL)), []):
				var t: Array = tris[k]
				if Geometry2D.point_is_inside_triangle(q, t[0], t[1], t[2]):
					h = maxf(h, _height(q, t))
			if absf(h - y) > STEP:
				return NAN
			low = minf(low, h)
		return low

	## The model's triangles before they are fitted: `up` its walls' ([a, b, c, normal]), `lids` its own
	## roof pieces' (plan rings). Any part of the outline `ring` that neither LoD2 nor the model
	## covers, with the model's walls facing out of it (facing in, it is a yard), is a wing without a
	## roof: a flat lid joins the block's roof there. Returns the lids' triangles, to be drawn.
	func close_open(ring: PackedVector2Array, up: Array, lids: Array[PackedVector2Array]) -> Array:
		var open: Array[PackedVector2Array] = [ring]
		var covers: Array[PackedVector2Array] = lids.duplicate()
		for t in tris:
			covers.append(PackedVector2Array([t[0], t[1], t[2]]))
		for c in covers:
			# Grown a little, so the seams between two roof triangles leave no slivers.
			var grown := Geometry2D.offset_polygon(c, 0.3, Geometry2D.JOIN_MITER)
			if grown.is_empty():
				continue
			var next: Array[PackedVector2Array] = []
			for o in open:
				if not _box(o).intersects(_box(grown[0])):
					next.append(o)
					continue
				var hole := false
				var parts := Geometry2D.clip_polygons(o, grown[0])
				for q in parts:
					hole = hole or Geometry2D.is_polygon_clockwise(q) != Geometry2D.is_polygon_clockwise(parts[0])
				if hole:
					next.append(o)  # a roof in the middle of an open part: the lid runs under it
					continue
				for q in parts:
					if _area(q) > 1.0:
						next.append(q)
			open = next
		var out: Array = []
		for part in open:
			var o := part
			var core := Geometry2D.offset_polygon(o, -0.9, Geometry2D.JOIN_MITER)
			if core.is_empty() or _area(core[0]) < OPEN_MIN:
				continue
			var heights: Array[float] = []
			var facing := 0.0
			for w: Array in up:
				var a: Vector3 = w[0]
				var b: Vector3 = w[1]
				var c: Vector3 = w[2]
				var mid := Vector2(a.x + b.x + c.x, a.z + b.z + c.z) / 3.0
				var n := Vector2(w[3].x, w[3].z)
				var size := (b - a).cross(c - a).length()
				if size < 4.0 or n.length() < 0.5:
					continue
				var inside := Geometry2D.is_point_in_polygon(mid - n * 1.2, o)
				var outside := Geometry2D.is_point_in_polygon(mid + n * 1.2, o)
				if inside == outside:
					continue
				facing += size if inside else -size
				if inside:
					heights.append(maxf(a.y, maxf(b.y, c.y)))
			if facing <= 0.0 or heights.is_empty():
				continue
			heights.sort()
			var y := heights[heights.size() / 2]
			# Out to the walls: the outline runs a little inside them.
			var wide := Geometry2D.offset_polygon(o, LID_OVER, Geometry2D.JOIN_MITER)
			if not wide.is_empty():
				o = wide[0]
			var idx := Geometry2D.triangulate_polygon(o)
			for i in range(0, idx.size(), 3):
				var q: Array[Vector3] = []
				for k in 3:
					q.append(Vector3(o[idx[i + k]].x, y, o[idx[i + k]].y))
				add(q[0], q[1], q[2], true)
				out.append(q)
		return out

	static func _area(q: PackedVector2Array) -> float:
		var a := 0.0
		for i in q.size():
			a += q[i].cross(q[(i + 1) % q.size()])
		return absf(a) * 0.5

	static func _box(q: PackedVector2Array) -> Rect2:
		var r := Rect2(q[0], Vector2.ZERO)
		for p in q:
			r = r.expand(p)
		return r

	## `y`, or the height a wall point there comes down to.
	func cap(v: Vector3) -> float:
		var p := Vector2(v.x, v.z)
		var r := roof_at(p)
		if is_nan(r.x) or v.y <= r.x + r.y or tower_at(p):
			return v.y
		return r.x + r.y

	## Whether the model has a taller part at `p` that LoD2's roof doesn't know (TOWER).
	func tower_at(p: Vector2) -> bool:
		return _top_in(_model, p) > roof_at(p).x + TOWER

	## The model as it comes (before anything is fitted): what `cap` tells a tower by.
	func note(q: Array[Vector3]) -> void:
		_edges(_model, q)

	static func _closest(p: Vector2, t: Array) -> Vector2:
		if Geometry2D.point_is_inside_triangle(p, t[0], t[1], t[2]):
			return p
		var out: Vector2 = t[0]
		var d := INF
		for i in 3:
			var q := Geometry2D.get_closest_point_to_segment(p, t[i], t[(i + 1) % 3])
			if q.distance_squared_to(p) < d:
				d = q.distance_squared_to(p)
				out = q
		return out

	static func _height(q: Vector2, t: Array) -> float:
		var a: Vector2 = t[0]
		var e: Vector2 = t[1] - a
		var f: Vector2 = t[2] - a
		var den := e.cross(f)
		var u := (q - a).cross(f) / den
		var v := e.cross(q - a) / den
		return float(t[3]) + u * (float(t[4]) - float(t[3])) + v * (float(t[5]) - float(t[3]))

	## A wall triangle of the model as it is drawn: its top edge counts as standing there.
	func drawn(q: Array[Vector3]) -> void:
		_edges(_tops, q)

	static func _edges(grid: Dictionary, q: Array[Vector3]) -> void:
		for i in 3:
			var a := q[i]
			var b := q[(i + 1) % 3]
			var pa := Vector2(a.x, a.z)
			var pb := Vector2(b.x, b.z)
			_put(grid, [pa, pb], [pa, pb, a.y, b.y], STEP_REACH)

	## The model's wall top at `p`, or -INF.
	func _top_at(p: Vector2) -> float:
		return _top_in(_tops, p)

	static func _top_in(grid: Dictionary, p: Vector2) -> float:
		var top := -INF
		for s: Array in grid.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
			var a: Vector2 = s[0]
			var b: Vector2 = s[1]
			var ab := b - a
			var l2 := ab.length_squared()
			var k := clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 1e-6 else (1.0 if s[3] > s[2] else 0.0)
			if a.lerp(b, k).distance_to(p) < STEP_REACH:
				top = maxf(top, lerpf(s[2], s[3], k))
		return top

	## LoD2's walls that stand more than `out` m past the outline `ring`: three points each. Something is
	## drawn at each, the model's own wall or, where it has none, the measured one (`skirts`).
	func out_walls(ring: PackedVector2Array, out: float) -> Array[PackedVector3Array]:
		var found: Array[PackedVector3Array] = []
		for t in walls:
			var q := of._walls.slice(t * 3, t * 3 + 3)
			for v in q:
				var p := Vector2(v.x, v.z)
				if Geometry2D.is_point_in_polygon(p, ring):
					continue
				var d := INF
				for i in ring.size():
					d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
				if d > out:
					found.append(q)
					break
		return found

	## What LoD2's walls stand over the model's: [[a, b, c, normal], ...], from the model's top (or
	## the wall's own foot, on a step between two roofs) up to the roof.
	func skirts() -> Array:
		var out: Array = []
		for t in walls:
			var n := of._wall_n[t]
			_skirt([of._walls[t * 3], of._walls[t * 3 + 1], of._walls[t * 3 + 2]], n, out, 0)
		return out

	func _skirt(q: Array[Vector3], n: Vector3, out: Array, depth: int) -> void:
		var foot := PackedFloat32Array()
		var over := 0.0
		for v in q:
			var f := _top_at(Vector2(v.x, v.z))
			foot.append(f)
			over = maxf(over, v.y - f)
		# The longest side in plan, split while the model's top changes along it.
		var long := 0
		var length := 0.0
		for i in 3:
			var d := Vector2(q[i].x - q[(i + 1) % 3].x, q[i].z - q[(i + 1) % 3].z).length()
			if d > length:
				length = d
				long = i
		var a := q[long]
		var b := q[(long + 1) % 3]
		var c := q[(long + 2) % 3]
		var mid := (a + b) * 0.5
		var fm := _top_at(Vector2(mid.x, mid.z))
		var even := absf(foot[0] - foot[1]) < 0.3 and absf(foot[1] - foot[2]) < 0.3 \
				and absf(fm - foot[0]) < 0.3 or (is_inf(foot[0]) and is_inf(foot[1]) and is_inf(foot[2]) and is_inf(fm))
		if length > PIECE * 2.0 and depth < 6 and (not even or length > 8.0):
			_skirt([a, mid, c], n, out, depth + 1)
			_skirt([mid, b, c], n, out, depth + 1)
			return
		if over < GAP:
			return
		var p: Array[Vector3] = []
		for i in 3:
			p.append(Vector3(q[i].x, maxf(q[i].y, foot[i]), q[i].z))
		if (p[1] - p[0]).cross(p[2] - p[0]).length() < 0.05:
			return
		out.append([p[0], p[1], p[2], n])
