extends RefCounted
## How much room a scanned tree has beside the houses (F 2026-12-31: "а чом дерево в стіні"). The laser
## scan and the hand-placed rows give a tree one round crown of its real reach; a real crown is flat
## towards a wall, ours went into it. So near a wall the drawn crown gets narrower and no deeper than
## DEPTH of its reach, and a tree with no room for a crown at its foot steps away from the wall, at most STEP.
## A tree that still has no room is left out, and so is one that stands in a lamp's pole, in a taller tree, in a
## stairwell or in a stop's shelter. A lamp beside the trunk but inside the crown pushes the tree SHY away and then
## narrows the crown to the pole; a trunk in a fence steps off it. `map_builder.gd` `_real_crown` asks for every tree, so a
## new tree gets the same rule; `check_tree_room.gd` measures the built city.

const ROWS := "res://data/tree_room.json"
const GAP := 0.4  # leaves to wall at the least: a sill, a cornice, a shop's frame
const BALCONY := 1.1  # and where the crown stays KEEP wide: a balcony, which no outline shows
const KEEP := 1.7  # a narrower crown steps away from the wall first
const LEAST := 1.1  # the narrowest crown the meshes are drawn at (`_build_trees` sxz 0.45)
const STEP := 1.8
const DEPTH := 4.0
const TRUNK := 0.45
const INSIDE := 2.5  # deeper in an outline than this: a yard's hole or a house that is gone
const CELL := 24.0
const POLE := 1.6  # a tree this near to a taller tree grows through it: the scan often splits one crown in two (Targowa)
const LAMP := 1.6  # nearer to a lamp's pole than this the two look grown together, by day and by night
const REACH := 12.0
const LEAF := 0.65  # leaves to a pole: Krakowskie's lamps carry baskets half a metre wide
const RAGGED := 1.05  # the share of the reach within which a pole counts
const WIDE := 0.6  # a crown keeps this share of its reach by a pole, if the tree can step away for it
const SHY := 1.2
const POLE_CELL := 8.0
const POLE_HIGH := 9.2  # the usual street lamp's: a crown that starts higher hangs over it
const RAIL := 0.42  # trunk's middle to a fence line
const IN_CROWN := 0.75  # a conifer this deep in a broad crown sticks its tip out of it
const TALL := 8.0  # how far a conifer looks for one

var _of: Array = []  # the buildings list this was made from (one sector's, or the whole map's)
var _grid := {}
var _polys: Array[PackedVector2Array] = []
var _tops := PackedFloat32Array()  # an outline's top over the ground (INF: LoD2, its height isn't stored)
var _lows := PackedFloat32Array()

var _rows := {}  # ROWS by the tree's centimetre: the reach the built city leaves it
var _gone := {}  # trees that stand in a lamp or in another tree
var _twins := {}
var _poles := {}  # street lamps by the metre
var _far_poles := {}  # and by POLE_CELL, for the crowns
var _rails := {}  # fence lines [a, b] by POLE_CELL
var _pits: Array[PackedVector2Array] = []
var _made := false


func _init() -> void:
	for row: Array in (JSON.parse_string(FileAccess.get_file_as_string(ROWS)) as Dictionary)["trees"]:
		_rows[_key(row[0], row[1])] = float(row[2])


static func _key(x: float, z: float) -> Vector2i:
	return Vector2i(roundi(x * 100.0), roundi(z * 100.0))


## The outlines of `buildings` and of the LoD2 houses, once for each list. `lines` are the map's walls and
## fences ({k, p}), `pits` the outlines nothing grows in (stairwells, shelters).
func use(buildings: Array, lod2: Array, lamps: Array, more_lamps: PackedFloat32Array, trees: Array,
		lines: Array = [], pits: Array[PackedVector2Array] = []) -> void:
	if _made and is_same(buildings, _of):
		return
	_made = true
	_of = buildings
	_poles = {}
	_far_poles = {}
	_pits = pits
	_fence(lines)
	for i in range(0, lamps.size() - 1, 2):
		_pole(float(lamps[i]), float(lamps[i + 1]))
	for i in range(0, more_lamps.size() - 2, 3):  # map_builder.gd _extra_lamps: x, z, yaw
		_pole(more_lamps[i], more_lamps[i + 1])
	_crowd(trees)
	_grid = {}
	_polys.clear()
	_tops.clear()
	_lows.clear()
	for b: Dictionary in buildings:
		var use_ := str(b.get("u", ""))
		if use_ != "none" and not b.has("br") and not b.has("cutd"):
			_add(b["p"], float(b["h"]), float(b.get("mh", 0.0)))
	for flat: Array in lod2:
		_add(flat, INF, 0.0)


## The trees that stand in a lamp's pole or in a taller tree (the scan split some crowns in two, and
## some rows were placed on a scanned tree). `trees` are trees3d rows of six, x, z and height first.
func _crowd(trees: Array) -> void:
	_gone = {}
	_twins = {}
	var by_foot := {}
	for i in range(0, trees.size() - 5, 6):
		var key := _key(trees[i], trees[i + 1])
		var previous: int = by_foot.get(key, -1)
		if previous == -1:
			by_foot[key] = i
		elif _better_scan(trees, i, previous):
			_twins[previous] = true
			by_foot[key] = i
		else:
			_twins[i] = true
	var scans := by_foot.values()
	var near := {}
	for i: int in scans:
		near.get_or_add(Vector2i(roundi(float(trees[i])), roundi(float(trees[i + 1]))), []).append(i)
		if _in_pole(Vector2(trees[i], trees[i + 1])):
			_gone[_key(trees[i], trees[i + 1])] = true
	_conifers(trees, scans)
	# Against every taller tree, dropped or not, so that the order of the rows changes nothing.
	var before := _gone.duplicate()
	for i: int in scans:
		var mine := Vector3(trees[i + 2], trees[i], trees[i + 1])
		if before.has(_key(mine.y, mine.z)):
			continue
		for j: int in _around(near, mine.y, mine.z, trees):
			var other := Vector3(trees[j + 2], trees[j], trees[j + 1])
			if other < mine:
				_gone[_key(other.y, other.z)] = true


## Prefer the tallest scan of the same foot, then its crown dimensions, kind and exact foot.
func _better_scan(trees: Array, candidate: int, previous: int) -> bool:
	for offset: int in [2, 3, 4, 5, 0, 1]:
		if trees[candidate + offset] != trees[previous + offset]:
			return float(trees[candidate + offset]) > float(trees[previous + offset])
	return false


## A conifer inside a broad crown: its dark tip stuck out of the yellow leaves (Rozbrat). The lower one goes.
func _conifers(trees: Array, scans: Array) -> void:
	var broad := {}
	for i: int in scans:
		if int(trees[i + 5]) != 1:
			broad.get_or_add(Vector2i(floori(float(trees[i]) / TALL), floori(float(trees[i + 1]) / TALL)), []).append(i)
	for i: int in scans:
		if int(trees[i + 5]) != 1:
			continue
		var at := Vector2(trees[i], trees[i + 1])
		var home := Vector2i((at / TALL).floor())
		for a in [-1, 0, 1]:
			for b in [-1, 0, 1]:
				for j: int in broad.get(home + Vector2i(a, b), []):
					if at.distance_to(Vector2(trees[j], trees[j + 1])) < maxf(float(trees[j + 3]), float(trees[i + 3])) * IN_CROWN:
						var low := i if float(trees[i + 2]) <= float(trees[j + 2]) else j
						_gone[_key(trees[low], trees[low + 1])] = true


func _fence(lines: Array) -> void:
	_rails = {}
	for l: Dictionary in lines:
		if str(l["k"]) == "platform" or str(l.get("ty", "")) == "removed":
			continue
		var flat: Array = l["p"]
		for i in range(0, flat.size() - 3, 2):
			var seg := PackedVector2Array([Vector2(flat[i], flat[i + 1]), Vector2(flat[i + 2], flat[i + 3])])
			var box := Rect2(seg[0], Vector2.ZERO).expand(seg[1]).grow(RAIL)
			for x in range(floori(box.position.x / POLE_CELL), floori(box.end.x / POLE_CELL) + 1):
				for z in range(floori(box.position.y / POLE_CELL), floori(box.end.y / POLE_CELL) + 1):
					_rails.get_or_add(Vector2i(x, z), []).append(seg)


## The step that takes a trunk at `at` off the nearest fence line, zero when it stands clear.
func off_rail(at: Vector2) -> Vector2:
	var best := RAIL
	var out := Vector2.ZERO
	for seg: PackedVector2Array in _rails.get(Vector2i((at / POLE_CELL).floor()), []):
		var c := Geometry2D.get_closest_point_to_segment(at, seg[0], seg[1])
		var d := c.distance_to(at)
		if d < best:
			best = d
			var way := (at - c) / d if d > 0.01 else (seg[1] - seg[0]).orthogonal().normalized()
			out = way * (RAIL + 0.02 - d)
	return out


## [metres from `at` to the nearest lamp's pole within `reach`, the way out from it].
func pole_near(at: Vector2, reach: float) -> Array:
	var best := reach
	var out := Vector2.ZERO
	var home := Vector2i((at / POLE_CELL).floor())
	for a in [-1, 0, 1]:
		for b in [-1, 0, 1]:
			for p: Vector2 in _far_poles.get(home + Vector2i(a, b), PackedVector2Array()):
				var d := p.distance_to(at)
				if d < best:
					best = d
					out = (at - p).normalized()
	return [best if out != Vector2.ZERO else INF, out]


func _in_pit(at: Vector2) -> bool:
	for ring in _pits:
		if Geometry2D.is_point_in_polygon(at, ring):
			return true
	return false


func _pole(x: float, z: float) -> void:
	var far := Vector2i(floori(x / POLE_CELL), floori(z / POLE_CELL))
	_far_poles.get_or_add(far, PackedVector2Array())
	_far_poles[far].append(Vector2(x, z))
	_poles.get_or_add(Vector2i(roundi(x), roundi(z)), PackedVector2Array())
	_poles[Vector2i(roundi(x), roundi(z))].append(Vector2(x, z))


func _in_pole(at: Vector2) -> bool:
	for a in range(-2, 3):
		for b in range(-2, 3):
			for p: Vector2 in _poles.get(Vector2i(roundi(at.x) + a, roundi(at.y) + b), PackedVector2Array()):
				if p.distance_to(at) < LAMP:
					return true
	return false


## Whether this row was superseded by another scan of the same foot.
func twin(i: int) -> bool:
	return _twins.has(i)


func _around(near: Dictionary, x: float, z: float, trees: Array) -> Array[int]:
	var out: Array[int] = []
	for a in range(-2, 3):
		for b in range(-2, 3):
			for j: int in near.get(Vector2i(roundi(x) + a, roundi(z) + b), []):
				if Vector2(float(trees[j]) - x, float(trees[j + 1]) - z).length() < POLE:
					out.append(j)
	return out


func _add(flat: Array, top: float, low: float) -> void:
	var poly := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		poly.append(Vector2(flat[i], flat[i + 1]))
	if poly.size() < 3:
		return
	var box := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		box = box.expand(p)
	box = box.grow(REACH)
	for i in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
		for j in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
			_grid.get_or_add(Vector2i(i, j), PackedInt32Array())
			_grid[Vector2i(i, j)].append(_polys.size())
	_polys.append(poly)
	_tops.append(top)
	_lows.append(low)


## [metres from `p` to the nearest wall that meets the heights `low` to `high` (below 0 inside a
## house), the way out from that wall]. An LoD2 outline counts beside a mapped house that counts.
func wall(p: Vector2, low: float, high: float) -> Array:
	var best := INF
	var out := Vector2.ZERO
	for lod in [false, true]:
		if lod and best > REACH:
			break
		for k: int in _grid.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), PackedInt32Array()):
			if (_tops[k] == INF) != lod or _tops[k] <= low or _lows[k] >= high:
				continue
			var poly := _polys[k]
			var near := INF
			var at := Vector2.ZERO
			var edge := Vector2.ZERO
			for i in poly.size():
				var a := poly[i - 1]
				var q := Geometry2D.get_closest_point_to_segment(p, a, poly[i])
				var d := q.distance_squared_to(p)
				if d < near:
					near = d
					at = q
					edge = poly[i] - a
			near = sqrt(near)
			if near > REACH:
				continue
			var inside := Geometry2D.is_point_in_polygon(p, poly)
			if inside and near > INSIDE:
				continue
			var d := -near if inside else near
			if d < best:
				best = d
				out = (at - p) if inside else (p - at)
				if near < 0.01:
					out = edge.orthogonal()
					if Geometry2D.is_point_in_polygon(p + out.normalized() * 0.1, poly):
						out = -out
	return [best, out.normalized()]


## `at` a small step off a fence line, and off a lamp that stands in the crown: only where that costs no room by a
## house and lands in no other lamp.
func _aside(at: Vector2, base: float, top: float, reach: float, lean: Vector2) -> Vector2:
	for turn in 2:
		var push := off_rail(at)
		if turn == 0 and base < POLE_HIGH:
			var pole := pole_near(at + lean, reach * RAGGED)
			push += (pole[1] as Vector2) * clampf(reach * WIDE + LEAF - float(pole[0]), 0.0, SHY) if pole[0] != INF else Vector2.ZERO
		if push == Vector2.ZERO:
			continue
		var to := at + push
		if _in_pole(to) or _in_pit(to) or float(wall(to, 0.0, 2.5)[0]) < TRUNK \
				or float(wall(to + lean, base, top)[0]) < minf(float(wall(at + lean, base, top)[0]), reach + BALCONY):
			continue
		at = to
	return at


## One tree beside the walls: [foot x, foot z, crown top, crown reach], or [] with no room for it.
## `base` and `top` are the crown's, over the ground; `lean` is how far the crown's middle stands off the foot.
func fit(foot: Vector2, base: float, top: float, reach: float, lean: Vector2) -> Array:
	var at := foot
	var held: float = _rows.get(_key(foot.x, foot.y), INF)
	if held <= 0.0 or _gone.has(_key(foot.x, foot.y)) or _in_pit(foot):
		return []
	reach = minf(reach, held)
	for turn in 3:
		var crown := wall(at + lean, base, top)
		var stem := wall(at, 0.0, 2.5)
		var room: float = crown[0] - GAP
		var short := minf(reach, KEEP) - room
		var push: Vector2 = crown[1] * maxf(short, 0.0)
		if stem[0] < TRUNK and TRUNK - float(stem[0]) > short:
			push = stem[1] * (TRUNK - float(stem[0]))
		if push.length() < 0.02:
			break
		at += push
	at = foot + (at - foot).limit_length(STEP)
	at = _aside(at, base, top, reach, lean)
	if float(wall(at, 0.0, 2.5)[0]) < TRUNK - 0.1 or (at != foot and _in_pole(at)):
		return []
	var clear: float = wall(at + lean, base, top)[0]
	var left := maxf(clear - BALCONY, minf(clear - GAP, KEEP))
	if left < minf(reach, LEAST) - 0.05:
		return []
	if base < POLE_HIGH:
		var pole: float = pole_near(at + lean, reach * RAGGED)[0]
		left = minf(left, maxf(pole - LEAF, LEAST))
	if left >= reach and held == INF:
		return [at.x, at.y, top, reach]
	left = minf(left, reach)
	return [at.x, at.y, minf(top, base + maxf(left * DEPTH, 1.5)), left]
