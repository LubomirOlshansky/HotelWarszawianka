extends RefCounted
## Shared, read-only after construction. Station indices wrap and interpolated lanes cross the seam.
## Each lap has the same three candidates, with additional constraints for the second copier and inspection.

const Rules := preload("res://scripts/chair3d/cup_rules.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const Furniture := preload("res://scripts/chair3d/furniture.gd")
const COUNT := 512
const MASK := COUNT - 1
const EDGE := 3.93
const SLOPE := .30
const CLEARANCE := .348 + .20
const OFFSETS := [-1.55, 0.0, 1.55]
const BOARD_LEFT := .2
const BOARD_RIGHT := 1.4
const INSPECTION_OUTSIDE := -2.65
const RAMP_LANE := 3.54
const PANTRY_CLEAR := 2.45
const COPIER_LEFT := Rules.COPIER_FIRST_X - 1.65
const COPIER_RIGHT := Rules.COPIER_FIRST_X + 1.65
const COPIER_SECOND_RIGHT := Rules.COPIER_SECOND_X + 1.65

static var _shared: RefCounted

var _track: Track
var _spacing: float
var _apex := PackedFloat32Array()
var _straight := PackedByteArray()
var _clear_straight := PackedByteArray()
var _bend_ahead := PackedFloat32Array()
var _left := PackedFloat32Array()
var _right := PackedFloat32Array()
var _routes: Array[PackedFloat32Array] = []


static func get_shared() -> RefCounted:
	if _shared == null:
		_shared = new()
	return _shared


func _init() -> void:
	_track = Track.get_shared()
	_spacing = _track.length / COUNT
	_apex.resize(COUNT)
	_straight.resize(COUNT)
	_clear_straight.resize(COUNT)
	_bend_ahead.resize(COUNT)
	_left.resize(COUNT)
	_right.resize(COUNT)
	_left.fill(-EDGE)
	_right.fill(EDGE)
	for i in COUNT:
		var s := i * _spacing
		var k: float = _track.bend(s)
		_apex[i] = clampf(22.0 * k - 10.0 * _track.bend(s + 8.0) - 4.0 * _track.bend(s + 16.0), -2.2, 2.2)
		_straight[i] = int(maxf(maxf(absf(k), absf(_track.bend(s + 4.0))),
			maxf(absf(_track.bend(s + 8.0)), absf(_track.bend(s + 12.0)))) < .025)
	_build_road()
	for id in OFFSETS.size():
		var line := PackedFloat32Array()
		line.resize(COUNT)
		for i in COUNT:
			line[i] = clampf(_apex[i] + OFFSETS[id], -EDGE, EDGE)
		for pass_index in 2:
			var src := line.duplicate()
			for i in COUNT:
				line[i] = (src[(i - 2) & MASK] + 2.0 * src[(i - 1) & MASK] + 3.0 * src[i]
					+ 2.0 * src[(i + 1) & MASK] + src[(i + 2) & MASK]) / 9.0
		# Cap both signs of the slope before projecting into the equally slope-limited road.
		_limit(line, 1.0)
		_routes.append(_constrain(line, id, false))
		_routes.append(_constrain(line, id, true))
	for i in COUNT:
		var clear := true
		for j in range(ceili(12.0 / _spacing) + 2):
			if not _straight[(i + j) & MASK]:
				clear = false
				break
		_clear_straight[i] = int(clear)
	var distance := INF
	for i in range(COUNT * 2 - 1, -1, -1):
		var n := i & MASK
		distance = 0.0 if absf(_track.bend(n * _spacing)) > .034 else distance + _spacing
		_bend_ahead[n] = distance
	_routes.make_read_only()
	var error := validation_error()
	assert(error.is_empty(), error)


## Propagate the tighter bound in both directions; the second circuit covers the wrapped edge.
func _limit(values: PackedFloat32Array, direction: float) -> void:
	var step := _spacing * SLOPE
	for i in range(1, COUNT * 2):
		var n := i & MASK
		values[n] = direction * minf(direction * values[n], direction * values[(n - 1) & MASK] + step)
	for i in range(COUNT * 2 - 2, -1, -1):
		var n := i & MASK
		values[n] = direction * minf(direction * values[n], direction * values[(n + 1) & MASK] + step)


func _build_road() -> void:
	for p: Furniture.Body in Furniture.create():
		if not p.fixed:
			continue
		var reach := 2.0 + p.w + p.d
		for i in range(floori((p.s - reach) / _spacing), ceili((p.s + reach) / _spacing) + 1):
			var s := i * _spacing
			var outer := signf(p.x) * EDGE
			# Include both segments incident to the station, with a little clearance for interpolation.
			# A gate can be wholly inside the edge, and a rotated cable can straddle centre.
			var side := signf(outer)
			while side * outer > -EDGE and not _hits(p, s, outer):
				outer -= side * .12
			if side * outer <= -EDGE:
				continue
			var inner := -side * EDGE
			assert(not _hits(p, s, inner))
			for j in 12:
				var mid := (inner + outer) * .5
				if _hits(p, s, mid):
					outer = mid
				else:
					inner = mid
			if p.x < 0.0:
				_left[i & MASK] = maxf(_left[i & MASK], inner + .04)
			else:
				_right[i & MASK] = minf(_right[i & MASK], inner - .04)
	_limit(_left, -1.0)
	_limit(_right, 1.0)


func _hits(p: Furniture.Body, s: float, x: float) -> bool:
	return Furniture.sweep(_track, p, _track.at(s - _spacing, x), _track.at(s + _spacing, x), CLEARANCE) != null


func _constrain(src: PackedFloat32Array, id: int, later_lap: bool) -> PackedFloat32Array:
	var low := _left.duplicate()
	var high := _right.duplicate()
	var goal := src.duplicate()
	for i in COUNT:
		var s := i * _spacing
		if id == 0 and s >= Rules.WOOD_START and s < Rules.WOOD_END:
			goal[i] = -3.53
		if absf(s - Rules.COPIER_FIRST) <= 1.0 + _spacing:
			if id == 0 and not later_lap:
				high[i] = minf(high[i], COPIER_LEFT)
			else:
				low[i] = maxf(low[i], COPIER_RIGHT)
		if later_lap and absf(s - Rules.COPIER_SECOND) <= _spacing:
			low[i] = maxf(low[i], COPIER_SECOND_RIGHT)
		if id == 2 and s >= Rules.RAMP_START - _spacing and s <= Rules.RAMP_END + _spacing:
			low[i] = maxf(low[i], RAMP_LANE)
			high[i] = minf(high[i], RAMP_LANE)
		if absf(s - Rules.PANTRY_S) <= PANTRY_CLEAR + _spacing:
			if id == 2:
				low[i] = maxf(low[i], Rules.PANTRY_X + PANTRY_CLEAR + .38)
			else:
				high[i] = minf(high[i], Rules.PANTRY_X - PANTRY_CLEAR - .38)
		if s >= Rules.BOARD_DOOR - _spacing and s <= Rules.BOARD_END + _spacing:
			if id == 2:
				low[i] = maxf(low[i], BOARD_RIGHT + .30)
			else:
				high[i] = minf(high[i], BOARD_LEFT - .30)
		if later_lap and id == 0 and s >= Rules.INSPECTION_COAST - _spacing and s <= Rules.INSPECTION_END + _spacing:
			high[i] = minf(high[i], INSPECTION_OUTSIDE - .35)
	_limit(goal, 1.0)
	_limit(low, -1.0)
	_limit(high, 1.0)
	for i in COUNT:
		assert(low[i] <= high[i] + .00001, "Infeasible candidate %d at station %d" % [id, i])
		goal[i] = clampf(goal[i], low[i], high[i])
	return goal


func station(s: float) -> float:
	return s / _spacing


func _sample(values: PackedFloat32Array, f: float) -> float:
	var i := floori(f)
	return lerpf(values[i & MASK], values[(i + 1) & MASK], f - i)


func lane(id: int, lap: int, f: float) -> float:
	return _sample(_routes[id * 2 + int(lap > 1)], f)


func apex(f: float) -> float:
	return _sample(_apex, f)


func clamp_road(f: float, x: float, inset := 0.0) -> float:
	return clampf(x, _sample(_left, f) + inset, _sample(_right, f) - inset)


func straight(f: float) -> bool:
	return _straight[floori(f) & MASK] != 0


func kick_clear(f: float) -> bool:
	return _clear_straight[floori(f) & MASK] != 0


func bend_ahead(f: float) -> float:
	var next := ceili(f)
	return _bend_ahead[next & MASK] + (next - f) * _spacing


func static_bytes() -> int:
	return COUNT * (4 * (4 + _routes.size()) + 2)


## The same swept geometry used by the race, including the last-to-first segment.
func validation_error() -> String:
	var fixed: Array[Furniture.Body] = []
	for p: Furniture.Body in Furniture.create():
		if p.fixed:
			fixed.append(p)
	for id in _routes.size():
		var path := _routes[id]
		if path.size() != COUNT:
			return "Candidate %d has no feasible continuous route" % id
		for i in COUNT:
			var s := i * _spacing
			var x := path[i]
			var next := path[(i + 1) & MASK]
			if absf(x) > EDGE + .00001 or absf(next - x) > _spacing * SLOPE + .00001:
				return "Candidate %d has an invalid lane or slope at %.3f m" % [id, s]
			for p in fixed:
				if absf(_track.diff(p.s, s)) > p.w + p.d + 3.0:
					continue
				var a: PackedFloat64Array = _track.at(s, x)
				var b: PackedFloat64Array = _track.at(s + _spacing, next)
				if Furniture.sweep(_track, p, a, b, CLEARANCE) != null:
					return "Candidate %d at %.3f m intersects %s %d" % [id, s, p.type, p.id]
	return ""
