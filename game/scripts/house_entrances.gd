class_name HouseEntrances
extends RefCounted
## What stands out of an ordinary house's ground floor (F, 2026-12-31: "the typical houses have to be nice at the
## bottom too"): a step and a canopy at each stairwell door, a cloth awning over some of the shops. building.gdshader
## house_facade() paints the doors and shops themselves; this picks the same axes from the same UVs (`_axis_pick`,
## `axis_seed`), by house type, so nothing is placed by hand. From behind the car only what stands out of a wall reads.
## Pure geometry in the walls' own meshes (map_builder.gd `_add_dress`, `_emit_roof_dress`): no draw call, no collider
## (a step is 0.12 m, the rest hangs over 2 m).

const STEP_H := 0.12
const AWNING_SHARE := 0.28      ## of the shops of an old house: more, and a street reads as one row of the same cloths
const AWNING_SHARE_POSTWAR := 0.15
const AWNING_DROP := 0.70       ## from the wall down to the hem
const AWNING_CLEAR := 2.10      ## the hem hangs at least this over the pavement at both ends and the middle, or no awning
const CLOTHS: Array[Color] = [Color("#9b3a32"), Color("#2f5a4c"), Color("#c9a24a"), Color("#35506e"), Color("#d8cfb8")]
const EDGE := 0.002  ## a pick this near its limit may fall the other way in the shader's 32 bits: no canopy there
const COVER_POSTWAR := 0.16  ## how thick a door's cover is
const COVER_OLD := 0.2
const CONCRETE := Color("#a7a49d")
const STONE := Color("#b9b1a1")


## building.gdshader axis_pick().
static func _axis_pick(axis: float, k: float) -> float:
	var x := fposmod(axis * 0.7548777 + k, 1.0)
	return fposmod(x * (x + 3.0) * 5.0, 1.0)


## The seed a wall's doors and shops are picked with: the facade's, rounded as the shader rounds it, so that a phone's last
## bits can't put a door on another axis than its canopy.
static func axis_seed(style: float) -> float:
	return (floorf(HouseTypes.facade_seed(style) * 512.0) + 0.5) / 512.0


## Whether house_facade() paints a stairwell door on axis `bay`.
static func is_door(bay: float, seed: float, row: Array, margin := EDGE) -> bool:
	var postwar := absf(float(row[15]) - 1.0) < 0.5
	if float(row[9]) > 0.5 or float(row[8]) + float(row[18]) + float(postwar) < 0.001:
		return false
	var run_n := 6.0 if postwar else 4.0
	var run_i := floorf(bay / run_n)
	var pick := _axis_pick(run_i, seed * 53.0) * run_n
	return (margin == 0.0 or absf(pick - roundf(pick)) > margin * run_n) \
			and is_equal_approx(bay - run_i * run_n, floorf(pick))


## The parts of one flat stretch of wall: from `a` along `dir` for `length` m, facing `n`, its floors counted from
## `level` (the pavement), the shader's UV.x being `fit.x` at `a` and growing by `fit.y` a metre, UV2.x `style`, its top at `top`.
## `ground` gives the pavement height. `allowed` can reject a whole fixture by its centre and half-width.
static func wall(a: Vector2, dir: Vector2, length: float, n: Vector2, level: float, fit: Vector2, style: float, top: float,
		ground: Callable, allowed := Callable()) -> Dictionary:
	var awning_spans: Array[Vector2] = []
	var out := {"pos": [], "nrm": [], "col": [], "awning_spans": awning_spans}
	style = HouseTypes.typed_style(style)
	var row: Array = HouseTypes.facade_row(style)
	if row.size() < 19 or fit.y <= 0.0 or top - level < 5.0:
		return out
	var grid := HouseTypes.facade_grid(style)
	var seed := axis_seed(style)
	var postwar := absf(float(row[15]) - 1.0) < 0.5
	var old := float(row[3]) > 0.5
	var pitch := grid.z / fit.y
	var first := ceili(fit.x / grid.z - 0.05)
	var bays := floori((fit.x + length * fit.y) / grid.z + 0.05) - first
	for k in bays:
		var bay := float(first + k)
		var at := a + dir * (((bay + 0.5) * grid.z - fit.x) / fit.y)
		var front := at + n * 0.6
		var y: float = ground.call(front.x, front.y)
		if absf(y - level) > 0.45:
			continue  # the wall stands in a slope here: no way in
		if is_door(bay, seed, row):
			if not allowed.is_valid() or allowed.call(at, 1.25 if postwar else 1.09):
				_door(out, at, dir, n, level, y, old, postwar)
		elif is_shop(bay, seed, row):
			var pair := floorf(bay * 0.5)
			if _axis_pick(pair + 21.7, seed * 77.0) > (AWNING_SHARE_POSTWAR if postwar else AWNING_SHARE):
				continue
			# Two axes are one shop: one awning over both, from its first axis.
			var second := fposmod(bay, 2.0) > 0.5
			var both := k + 1 < bays and not second and is_shop(bay + 1.0, seed, row) and not is_door(bay + 1.0, seed, row)
			if second and k > 0 and is_shop(bay - 1.0, seed, row) and not is_door(bay - 1.0, seed, row):
				continue
			var half := pitch * (0.96 if both else 0.46)
			var mid := at + dir * (pitch * 0.5 if both else 0.0)
			if allowed.is_valid() and not allowed.call(mid, half):
				continue
			var hem_at := level + grid.x - 0.68 - AWNING_DROP
			var clear := INF
			for side: float in [-1.0, 0.0, 1.0]:
				var under := mid + dir * (half * side) + n * 0.95
				clear = minf(clear, hem_at - float(ground.call(under.x, under.y)))
			if clear < AWNING_CLEAR:
				continue  # a low ground floor (the panel blocks): the cloth would hang at a walker's chest
			var along := (mid - a).dot(dir)
			awning_spans.append(Vector2(along - half - 0.15, along + half + 0.15))
			_awning(out, mid, dir, n, half, hem_at + AWNING_DROP, CLOTHS[int(_axis_pick(pair + 5.3, seed * 77.0) * 4.999)])
	return out


## Whether the shader's shop pick is safely inside its threshold. Stair doors take precedence.
static func is_shop(bay: float, seed: float, row: Array) -> bool:
	return _axis_pick(bay, seed * 77.0) <= float(row[8]) - EDGE


## How high over the pavement the cover of a door hangs: its foot, and the top of the thickest one on this type of house.
static func _cover_foot(old: bool) -> float:
	return (2.75 if old else 2.35) + 0.28


static func cover_top(style: float) -> float:
	var row: Array = HouseTypes.facade_row(HouseTypes.typed_style(style))
	return _cover_foot(row.size() > 3 and float(row[3]) > 0.5) + maxf(COVER_POSTWAR, COVER_OLD)


## A step at the door and a cover over it: a concrete slab on a post-war block, a stone hood on an old house.
static func _door(out: Dictionary, at: Vector2, dir: Vector2, n: Vector2, level: float, ground: float, old: bool, postwar: bool) -> void:
	var half := 0.75 if old else 0.62
	var over := level + _cover_foot(old)
	_box(out, at, dir, n, half + 0.3, 0.5, minf(ground, level) - 0.15, level + STEP_H, CONCRETE if postwar else STONE, false)
	if postwar:
		_box(out, at, dir, n, half + 0.5, 1.05, over, over + COVER_POSTWAR, CONCRETE.lightened(0.12), true)
	else:
		_box(out, at, dir, n, half + 0.34, 0.42, over, over + COVER_OLD, STONE.lightened(0.1), true)


## A cloth on a slope, 0.95 m out and 0.5 m down, with a short valance.
static func _awning(out: Dictionary, at: Vector2, dir: Vector2, n: Vector2, half: float, top: float, cloth: Color) -> void:
	var inside := _p(at - n * 1.0, top - 3.0)
	var w0 := _p(at - dir * half + n * 0.03, top)
	var w1 := _p(at + dir * half + n * 0.03, top)
	var drop := Vector3(n.x * 0.95, -0.5, n.y * 0.95)
	var e0 := w0 + drop
	var e1 := w1 + drop
	var hem := Vector3.DOWN * (AWNING_DROP - 0.5)
	var shade := cloth.darkened(0.12)
	_quad(out, w0, w1, e1, e0, cloth, inside)
	_quad(out, e0, e1, e1 + hem, e0 + hem, cloth.lightened(0.12), inside)
	RoofDress._tri2(out, w0, e0, w0 + Vector3.DOWN * 0.5, shade, shade, shade, (w0 + w1) * 0.5)
	RoofDress._tri2(out, w1, e1, w1 + Vector3.DOWN * 0.5, shade, shade, shade, (w0 + w1) * 0.5)


## A box on the wall: front, top, both ends and, when it hangs, its underside.
static func _box(out: Dictionary, at: Vector2, dir: Vector2, n: Vector2, half: float, depth: float, y0: float, y1: float,
		col: Color, hangs: bool) -> void:
	var c := [at - dir * half, at + dir * half, at + dir * half + n * depth, at - dir * half + n * depth]
	var inside := _p(at + n * depth * 0.5, (y0 + y1) * 0.5)
	for e: Array in [[3, 2], [0, 3], [1, 2]]:
		_quad(out, _p(c[e[0]], y0), _p(c[e[1]], y0), _p(c[e[1]], y1), _p(c[e[0]], y1), col, inside)
	var up := col.lightened(0.06)
	_quad(out, _p(c[0], y1), _p(c[1], y1), _p(c[2], y1), _p(c[3], y1), up, inside)
	if hangs:
		_quad(out, _p(c[0], y0), _p(c[1], y0), _p(c[2], y0), _p(c[3], y0), col.darkened(0.35), inside)


static func _p(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x, y, at.y)


static func _quad(out: Dictionary, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, inside: Vector3) -> void:
	RoofDress._tri2(out, a, b, c, col, col, col, inside)
	RoofDress._tri2(out, a, c, d, col, col, col, inside)
