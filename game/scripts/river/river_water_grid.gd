extends RefCounted
## Bank-frame geometry, surveyed terrain and the city's shoreline for the race sheet.

const Sim := preload("res://scripts/river/river_sim.gd")
const Shared := preload("res://scripts/landmarks/shared.gd")
const ROW := 2.0
const HEIGHT_ROW := 4.0
const CROSS_MIN := -128.0
const CROSS_MAX := 512.0
const DENSE_END := 56.0
const DENSE_COUNT := int(DENSE_END / 4.0)
const HEIGHT_COLUMNS := DENSE_COUNT + int((440.0 - DENSE_END) / 8.0) + 1
const MARGIN := 0.06
const COLUMNS := [6, 8, 30, 22]
## The still level bends with the mapped river: it is the highest bed under the lane, smoothed over this many rows.
const LEVEL_ROWS := 12
const LEVEL_SPAN := 8.0
const SNAP := 32.0

var origin: Vector2
var along: Vector2
var across: Vector2
var start: float
var _profile := PackedVector4Array()
var _heights := PackedFloat32Array()
var _height_rows: int
var _levels := PackedFloat32Array()
var _shore_rows: Array[PackedFloat32Array] = []


func build(sim: Sim, map: Node3D, level: float, material: ShaderMaterial) -> void:
	var frame: Array = sim.data["bank_frame"]
	origin = Vector2(frame[0], frame[1])
	along = Vector2(frame[2], frame[3]).normalized()
	across = Vector2(-along.y, along.x)
	start = float(frame[4])
	var west: Array = sim.data["left_edge"]
	var east: Array = sim.data["right_edge"]
	_profile.resize(1 + (west.size() - 1) * 2)
	for i in _profile.size():
		var j := i / 2
		var k := mini(j + 1, west.size() - 1)
		var blend := (i % 2) * 0.5
		var a := _vector(west[j]).lerp(_vector(west[k]), blend)
		var b := _vector(east[j]).lerp(_vector(east[k]), blend)
		_profile[i] = Vector4(local(a).x, local(b).x, INF, -INF)
	for i: int in sim.data["line"].size():
		var s := i * sim.spacing
		if s >= sim.length:
			break
		var next := minf(s + sim.spacing, sim.length)
		var w := sim.widths(s)
		var v := sim.widths(next)
		var a := local(sim.point(s, -w.x))
		var b := local(sim.point(next, -v.x))
		var c := local(sim.point(s, w.y))
		var d := local(sim.point(next, v.y))
		_cut(a, b)
		_cut(c, d)
		_cut(a, c)
		_cut(b, d)
	var profile_bytes := PackedByteArray()
	profile_bytes.resize(_profile.size() * 12)
	_survey_levels(map, level)
	for i in _profile.size():
		var cut := _profile[i]
		if is_inf(cut.z):
			cut.z = minf(cut.x + 36.0, cut.y)
			cut.w = cut.z
		else:
			cut.z = clampf(cut.z - MARGIN, cut.x, cut.y)
			cut.w = clampf(cut.w + MARGIN, cut.x, cut.y)
		for channel in 4:
			cut[channel] = _encode(profile_bytes, i * 4 + channel % 2 * 2 + channel / 2 * _profile.size() * 4,
					cut[channel], CROSS_MIN, CROSS_MAX - CROSS_MIN)
		_profile[i] = cut
		_levels[i] = _encode(profile_bytes, (i + _profile.size() * 2) * 4, _levels[i], LEVEL_SPAN * -0.5, LEVEL_SPAN)
	var profile := Image.create_from_data(_profile.size(), 3, false, Image.FORMAT_RGBA8, profile_bytes)
	material.set_shader_parameter("bank_profile", ImageTexture.create_from_image(profile))
	material.set_shader_parameter("bank_frame", Vector4(origin.x, origin.y, along.x, along.y))
	material.set_shader_parameter("bank_span", Vector3(start, 1.0 / (_profile.size() * ROW), 0.5 / _profile.size()))
	_shoreline(map, material)
	_terrain(map, level, west.size(), sim.data.get("hulls", []), material)


## The city's river bed isn't flat: under the lane it differs by a metre and a half over the course. The sheet
## lies just over it everywhere, so no patch of the city's own water shows through.
func _survey_levels(map: Node3D, level: float) -> void:
	var rough := PackedFloat32Array()
	rough.resize(_profile.size())
	_levels.resize(_profile.size())
	for i in rough.size():
		var cut := _profile[i]
		var from := cut.z if not is_inf(cut.z) else cut.x + 12.0
		var to := cut.w if not is_inf(cut.z) else cut.x + 30.0
		var top := -INF
		for k in 5:
			var p := world(Vector2(lerpf(from, to, k * 0.25), start + i * ROW))
			top = maxf(top, map.terrain_height(p.x, p.y) - level)
		rough[i] = clampf(top, -2.0, 1.4)
	for i in rough.size():
		var top := -INF
		for k in range(maxi(0, i - LEVEL_ROWS), mini(rough.size(), i + LEVEL_ROWS + 1)):
			top = maxf(top, rough[k])
		_levels[i] = top
	var soft := _levels.duplicate()
	for i in rough.size():
		var sum := 0.0
		for k in range(-LEVEL_ROWS, LEVEL_ROWS + 1):
			sum += soft[clampi(i + k, 0, rough.size() - 1)]
		_levels[i] = sum / (LEVEL_ROWS * 2 + 1)


## The still level at a distance along the bank, over the height the sheet was built at.
func still(z: float) -> float:
	var at := clampf((z - start) / ROW, 0.0, _levels.size() - 1.0)
	return lerpf(_levels[floori(at)], _levels[mini(floori(at) + 1, _levels.size() - 1)], at - floorf(at))


func still_at(p: Vector2) -> float:
	return still((p - origin).dot(along))


func _vector(row: Array) -> Vector2:
	return Vector2(row[0], row[1])


func local(p: Vector2) -> Vector2:
	var delta := p - origin
	return Vector2(delta.dot(across), delta.dot(along))


func world(p: Vector2) -> Vector2:
	return origin + p.x * across + p.y * along


## Each sheet row covers the boom chords in both adjoining strips. At the
## hairpins a chord can turn entirely between rows, so include its clipped ends.
func _cut(a: Vector2, b: Vector2) -> void:
	var low := minf(a.y, b.y)
	var high := maxf(a.y, b.y)
	var first := maxi(0, ceili((low - start) / ROW) - 1)
	var last := mini(_profile.size() - 1, floori((high - start) / ROW) + 1)
	for i in range(first, last + 1):
		var z := start + i * ROW
		var west := minf(a.x, b.x)
		var east := maxf(a.x, b.x)
		if high - low > 0.0001:
			var x0 := lerpf(a.x, b.x, (maxf(low, z - ROW) - a.y) / (b.y - a.y))
			var x1 := lerpf(a.x, b.x, (minf(high, z + ROW) - a.y) / (b.y - a.y))
			west = minf(x0, x1)
			east = maxf(x0, x1)
		var cut := _profile[i]
		cut.z = minf(cut.z, west)
		cut.w = maxf(cut.w, east)
		_profile[i] = cut


func _encode(bytes: PackedByteArray, i: int, value: float, low: float, span: float) -> float:
	var raw := roundi(clampf((value - low) / span, 0.0, 1.0) * 65535.0)
	bytes[i] = raw >> 8
	bytes[i + 1] = raw & 255
	return low + span * raw / 65535.0


func _shoreline(map: Node3D, material: ShaderMaterial) -> void:
	var data: Dictionary = map.index_data if "index_data" in map else {}
	if data.is_empty() and "data" in map:
		data = map.data
	var ring := Shared.bbc_river_of(data)
	var rows := int((_profile.size() - 1) * ROW) + 1
	var width := int(CROSS_MAX - CROSS_MIN) + 1
	_shore_rows.resize(rows)
	for i in ring.size():
		var a := local(ring[i - 1])
		var b := local(ring[i])
		var first := maxi(0, ceili(minf(a.y, b.y) - start))
		var end := mini(rows, ceili(maxf(a.y, b.y) - start))
		for j in range(first, end):
			_shore_rows[j].append(lerpf(a.x, b.x, (start + j - a.y) / (b.y - a.y)))
	var mask := PackedByteArray()
	mask.resize(width * rows)
	for j in rows:
		if ring.is_empty() or _shore_rows[j].size() < 2:
			var edge := cuts(start + j)
			_shore_rows[j] = PackedFloat32Array([edge.x, edge.y])
		var hits := _shore_rows[j]
		hits.sort()
		for i in range(0, hits.size() - 1, 2):
			var first := maxi(0, ceili(hits[i] - CROSS_MIN))
			var end := mini(width, floori(hits[i + 1] - CROSS_MIN) + 1)
			for x in range(first, end):
				mask[j * width + x] = 255
	var image := Image.create_from_data(width, rows, false, Image.FORMAT_R8, mask)
	material.set_shader_parameter("shore_mask", ImageTexture.create_from_image(image))
	material.set_shader_parameter("shore_uv", Vector4(1.0 / width, 1.0 / rows,
			(0.5 - CROSS_MIN) / width, (0.5 - start) / rows))


func _wet_sample(x: float, edge: Vector4, shore: PackedFloat32Array) -> float:
	var clamped := clampf(x, maxf(edge.x, shore[0]), minf(edge.y, shore[-1]))
	for i in range(1, shore.size() - 1, 2):
		if clamped > shore[i] and clamped < shore[i + 1]:
			return shore[i] if clamped - shore[i] < shore[i + 1] - clamped else shore[i + 1]
	return clamped


func _terrain(map: Node3D, level: float, rows: int, hulls: Array, material: ShaderMaterial) -> void:
	_height_rows = rows
	var bytes := PackedByteArray()
	bytes.resize(rows * HEIGHT_COLUMNS * 4)
	_heights.resize(rows * HEIGHT_COLUMNS)
	for j in rows:
		var z := start + j * HEIGHT_ROW
		var edge := cuts(z)
		var shore := _shore_rows[roundi(z - start)]
		for i in HEIGHT_COLUMNS:
			var x := mini(i, DENSE_COUNT) * 4.0 + maxi(0, i - DENSE_COUNT) * 8.0
			var p := world(Vector2(_wet_sample(edge.x + x, edge, shore), z))
			var diff: float = map.terrain_height(p.x, p.y) - level - still(z)
			var gain := _mooring_gain(world(Vector2(edge.x + x, z)), hulls)
			var index := j * HEIGHT_COLUMNS + i
			_heights[index] = _encode(bytes, index * 4, lerpf(minf(diff, -0.12), diff, gain), -16.0, 32.0)
			bytes[index * 4 + 2] = roundi(gain * 255.0)
			bytes[index * 4 + 3] = 255
	var image := Image.create_from_data(HEIGHT_COLUMNS, rows, false, Image.FORMAT_RGBA8, bytes)
	material.set_shader_parameter("bank_height", ImageTexture.create_from_image(image))
	material.set_shader_parameter("height_uv", Vector4(1.0 / HEIGHT_COLUMNS, 1.0 / rows,
			0.5 / HEIGHT_COLUMNS, 0.5 / rows))


## Leave room for interpolation between samples around a moored hull.
static func _mooring_gain(p: Vector2, hulls: Array) -> float:
	var distance := 12.0
	for row: Array in hulls:
		var d := p - Vector2(row[2], row[3])
		var axis := Vector2(row[4], row[5])
		var outside := Vector2(absf(d.dot(axis)) - float(row[6]), absf(d.cross(axis)) - float(row[7]))
		distance = minf(distance, outside.length() if outside.x > 0.0 and outside.y > 0.0 else maxf(outside.x, outside.y))
	return smoothstep(8.0, 12.0, distance)


func cuts(z: float) -> Vector4:
	var at := clampf((z - start) / ROW, 0.0, _profile.size() - 1.0)
	var row := floori(at)
	return _profile[row].lerp(_profile[mini(row + 1, _profile.size() - 1)], at - row)


## The same linear height lookup and edge fade used at each sheet vertex.
func extra_height(p: Vector2) -> float:
	var edge := cuts(p.y)
	var outside := maxf(edge.z - p.x, p.x - edge.w)
	var has_lane := edge.w - edge.z > 0.019
	if has_lane and outside <= 0.0:
		return 0.0
	var shore := maxf(0.0, p.x - edge.x)
	var x := minf(shore, DENSE_END) * 0.25 + maxf(shore - DENSE_END, 0.0) * 0.125
	var at := Vector2(x, (p.y - start) / HEIGHT_ROW)
	return maxf(0.0, _height(at) + 0.12) * (smoothstep(0.0, 0.85, outside) if has_lane else 1.0)


func _height(at: Vector2) -> float:
	var x := clampf(at.x, 0.0, HEIGHT_COLUMNS - 1.0)
	var y := clampf(at.y, 0.0, _height_rows - 1.0)
	var i := floori(x)
	var j := floori(y)
	var k := mini(i + 1, HEIGHT_COLUMNS - 1)
	var n := mini(j + 1, _height_rows - 1)
	var a := lerpf(_heights[j * HEIGHT_COLUMNS + i], _heights[j * HEIGHT_COLUMNS + k], x - i)
	var b := lerpf(_heights[n * HEIGHT_COLUMNS + i], _heights[n * HEIGHT_COLUMNS + k], x - i)
	return lerpf(a, b, y - j)


func _cross_at(column: int, edge: Vector4) -> float:
	var wall := edge.x - 0.48
	var toe := maxf(edge.z - 0.85, edge.x)
	var inner_shore := minf(edge.x + 12.0, toe)
	return lerpf(wall, edge.x, clampf(column, 0.0, 1.0)) \
			+ (inner_shore - edge.x) * clampf((column - 1.0) / 5.0, 0.0, 1.0) \
			+ (toe - inner_shore) * clampf((column - 6.0) / 7.0, 0.0, 1.0) \
			+ (edge.z - toe) * clampf(column - 13.0, 0.0, 1.0) \
			+ (edge.w - edge.z) * clampf((column - 14.0) / 30.0, 0.0, 1.0) \
			+ (edge.y + 0.25 - edge.w) * pow(clampf((column - 44.0) / 22.0, 0.0, 1.0), 1.7)


## Interpolate the vertices of the near sheet using its actual triangle diagonal.
func sheet_extra_height(p: Vector2) -> float:
	var z := floorf(p.y / ROW) * ROW
	var t := (p.y - z) / ROW
	var low := cuts(z)
	var high := cuts(z + ROW)
	var mid := low.lerp(high, t)
	if p.x >= mid.z and p.x <= mid.w and low.w - low.z > 0.019 and high.w - high.z > 0.019:
		return 0.0
	var column := 14 if p.x < mid.z else 66
	while column > 0 and _cross_at(column, mid) > p.x:
		column -= 1
	column = mini(column, 65)
	var a := Vector2(_cross_at(column, low), z)
	var b := Vector2(_cross_at(column + 1, low), z)
	var c := Vector2(_cross_at(column + 1, high), z + ROW)
	var d := Vector2(_cross_at(column, high), z + ROW)
	var split := a.lerp(c, t)
	var from := split
	var to := b.lerp(c, t)
	var a_height := extra_height(a)
	var c_height := extra_height(c)
	var from_height := lerpf(a_height, c_height, t)
	var to_height := lerpf(extra_height(b), c_height, t)
	if p.x < split.x:
		from = a.lerp(d, t)
		to = split
		to_height = from_height
		from_height = lerpf(a_height, extra_height(d), t)
	return lerpf(from_height, to_height, clampf((p.x - from.x) / maxf(0.00001, to.x - from.x), 0.0, 1.0))


## One-metre rows in view, coarser rows towards the horizon. Columns 14 and 44
## are the outer boom cuts, so lifted vertices never interpolate into the lane.
func mesh() -> ArrayMesh:
	var rows := PackedFloat32Array()
	var z := -576
	while z < 576:
		rows.append(z)
		var outer := maxi(absi(z + 1), absi(z))
		var distance := outer - int(z < 0)
		z += 1 if distance < 72 else (2 if distance < 136 else (4 if distance < 200 else (8 if distance < 336 else 16)))
	rows.append(576)
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var columns := 1 + int(COLUMNS[0]) + int(COLUMNS[1]) + int(COLUMNS[2]) + int(COLUMNS[3])
	vertices.resize(rows.size() * columns)
	indices.resize((rows.size() - 1) * (columns - 1) * 6)
	var out := 0
	for j in rows.size():
		for i in columns:
			var id := j * columns + i
			vertices[id] = Vector3(i, 0, rows[j])
			if j < rows.size() - 1 and i < columns - 1:
				indices[out] = id
				indices[out + 1] = id + 1
				indices[out + 2] = id + columns + 1
				indices[out + 3] = id
				indices[out + 4] = id + columns + 1
				indices[out + 5] = id + columns
				out += 6
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var sheet := ArrayMesh.new()
	sheet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return sheet
