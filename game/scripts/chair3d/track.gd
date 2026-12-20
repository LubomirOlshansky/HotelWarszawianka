extends RefCounted
## Circle Back's closed office circuit (docs/design/chair3d-spec.md §1): a centripetal Catmull–Rom loop
## through 19 floor points, reparameterised by arc length (L ≈ 396.328 m), looked up at 4096 even
## stations. One instance is built once and shared (`get_shared`): the race rules, the floor's art, the
## panels and the camera all place things with `at(s, lane)`, so what you see and what you hit agree.
##
## Coordinates: s metres along the centre line (never reset by a lap in the race, wrapped here),
## lane metres to the right of it. World x, z are the floor plan; the race scene maps them to Godot as
## (x, 0, z).

const POINTS: Array[Vector2] = [Vector2(0, 0), Vector2(0, -36), Vector2(6, -53), Vector2(24, -62), Vector2(47, -59),
	Vector2(66, -67), Vector2(89, -66), Vector2(101, -56), Vector2(99, -43), Vector2(83, -30), Vector2(86, -16),
	Vector2(98, -4), Vector2(95, 12), Vector2(82, 25), Vector2(74, 42), Vector2(55, 52), Vector2(28, 52), Vector2(9, 46),
	Vector2(0, 30)]
const ARCS := 4000
const STATIONS := 4096
const CURVES := 2048
## Half the driving width; a chair's centre stops 0.41 m inside it.
const HALF_WIDTH := 5.0
const EDGE := 4.59

static var _shared: RefCounted = null

var length := 0.0
## Per segment and axis: the cubic's four coefficients (b, m, p, q).
var _coef := PackedFloat64Array()
var _sx := PackedFloat64Array()
var _sz := PackedFloat64Array()
var _sdx := PackedFloat64Array()
var _sdz := PackedFloat64Array()
## Curvature table at 2.4 m, single precision as in the original (spec §1.3).
var bends := PackedFloat32Array()


static func get_shared() -> RefCounted:
	if _shared == null:
		_shared = load("res://scripts/chair3d/track.gd").new()
	return _shared


func _init() -> void:
	var n := POINTS.size()
	var widths := PackedFloat64Array()
	widths.resize(n)
	for i in n:
		var a: Vector2 = POINTS[i]
		var b: Vector2 = POINTS[(i + 1) % n]
		var d2: float = (float(a.x) - float(b.x)) ** 2 + (float(a.y) - float(b.y)) ** 2
		widths[i] = pow(d2, 0.25)
	_coef.resize(n * 8)
	for i in n:
		for axis in 2:
			var v := PackedFloat64Array()
			for k in [-1, 0, 1, 2]:
				var pt: Vector2 = POINTS[(n + i + k) % n]
				v.append(float(pt.x) if axis == 0 else float(pt.y))
			var u: float = widths[(n + i - 1) % n]
			var vv: float = widths[i % n]
			var w: float = widths[(i + 1) % n]
			var a0: float = v[0]
			var b0: float = v[1]
			var c0: float = v[2]
			var d0: float = v[3]
			var m: float = ((b0 - a0) / u - (c0 - a0) / (u + vv) + (c0 - b0) / vv) * vv
			var nn: float = ((c0 - b0) / vv - (d0 - b0) / (vv + w) + (d0 - c0) / w) * vv
			var p: float = -3.0 * b0 + 3.0 * c0 - 2.0 * m - nn
			var q: float = 2.0 * b0 - 2.0 * c0 + m + nn
			var o := (i * 2 + axis) * 4
			_coef[o] = b0
			_coef[o + 1] = m
			_coef[o + 2] = p
			_coef[o + 3] = q
	var lengths := PackedFloat64Array()
	lengths.resize(ARCS + 1)
	lengths[0] = 0.0
	var prev := _point(0.0)
	for i in range(1, ARCS + 1):
		var cur := _point(float(i) / ARCS)
		lengths[i] = lengths[i - 1] + sqrt((cur[0] - prev[0]) ** 2 + (cur[1] - prev[1]) ** 2)
		prev = cur
	length = lengths[ARCS]
	_sx.resize(STATIONS + 1)
	_sz.resize(STATIONS + 1)
	_sdx.resize(STATIONS + 1)
	_sdz.resize(STATIONS + 1)
	var j := 0
	for i in STATIONS + 1:
		var s: float = i * length / STATIONS
		while j < ARCS - 1 and lengths[j + 1] < s:
			j += 1
		var u: float = (j + (s - lengths[j]) / (lengths[j + 1] - lengths[j])) / ARCS
		var a := _point(maxf(0.0, u - 0.0001))
		var b := _point(minf(1.0, u + 0.0001))
		var dx: float = b[0] - a[0]
		var dz: float = b[1] - a[1]
		var scale: float = 1.0 / sqrt(dx * dx + dz * dz)
		var here := _point(u)
		_sx[i] = here[0]
		_sz[i] = here[1]
		_sdx[i] = dx * scale
		_sdz[i] = dz * scale
	bends.resize(CURVES)
	for i in CURVES:
		bends[i] = curve_at(i * length / CURVES, 2.4)


## (x, z) on the loop at parameter u in [0, 1].
func _point(u: float) -> PackedFloat64Array:
	var n := POINTS.size()
	var t: float = u * n
	var i := int(floor(t))
	var f: float = t - i
	var seg := i % n
	var out := PackedFloat64Array([0.0, 0.0])
	for axis in 2:
		var o := (seg * 2 + axis) * 4
		out[axis] = _coef[o] + _coef[o + 1] * f + _coef[o + 2] * (f * f) + _coef[o + 3] * (f * f * f)
	return out


func wrap_s(s: float) -> float:
	return fmod(fmod(s, length) + length, length)


## Signed shortest distance from b to a along the loop.
func diff(a: float, b: float) -> float:
	return wrap_s(a - b + length * 0.5) - length * 0.5


## The floor point `lane` metres right of the centre at `s`: [x, z, dx, dz, yaw].
## A caller sampling many points can pass a five-element scratch array to reuse.
func at(s: float, lane := 0.0, sample := PackedFloat64Array()) -> PackedFloat64Array:
	var f: float = wrap_s(s) * STATIONS / length
	var i := int(floor(f))
	var a: float = f - i
	var dx: float = _sdx[i] + (_sdx[i + 1] - _sdx[i]) * a
	var dz: float = _sdz[i] + (_sdz[i + 1] - _sdz[i]) * a
	var x: float = _sx[i] + (_sx[i + 1] - _sx[i]) * a - lane * dz
	var z: float = _sz[i] + (_sz[i + 1] - _sz[i]) * a + lane * dx
	if sample.is_empty():
		return PackedFloat64Array([x, z, dx, dz, atan2(-dx, -dz)])
	sample[0] = x
	sample[1] = z
	sample[2] = dx
	sample[3] = dz
	sample[4] = atan2(-dx, -dz)
	return sample


## Signed curvature at s from the tangents d metres either side (1/m, positive turning right in the
## original's floor plan).
func curve_at(s: float, d := 3.0) -> float:
	var a := at(s - d)
	var b := at(s + d)
	return atan2(a[2] * b[3] - a[3] * b[2], a[2] * b[2] + a[3] * b[3]) / (2.0 * d)


## The rules' curvature: the single-precision table, interpolated.
func bend(s: float) -> float:
	var x: float = wrap_s(s) * CURVES / length
	var i := int(x)
	return float(bends[i]) + (float(bends[(i + 1) % CURVES]) - float(bends[i])) * (x - i)


## Godot position of a floor point at height y.
func world(s: float, lane := 0.0, y := 0.0) -> Vector3:
	var p := at(s, lane)
	return Vector3(p[0], y, p[1])
