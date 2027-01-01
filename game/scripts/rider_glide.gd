extends RefCounted
## The riders' drawing between two steps (F 2026-12-26: "they fly about too sharply"). City life moves its
## cyclists, couriers and scooters 15 times a second; drawn only then, a rider at 25 km/h jumped half a metre
## at a time beside a car that moves every frame. This keeps the last two written buffers of one MultiMesh and
## slides each row from the one to the other over the step, so what is drawn runs one step (67 ms) behind.
## Rows are the caller's slots: one that jumps more than SNAP m was given to someone else and is put, not slid.
## Drawing only: nobody reads a position from here.

const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

## Further than this in one step (m) is another rider in the slot, never the same one riding.
const SNAP := 3.0
const ROLL_ELEMENTS: PackedInt32Array = [1, 4, 5, 6, 9]
const STRAIGHT: PackedVector2Array = []

var _mm: MultiMesh
var _to := PackedFloat32Array()
var _shown := PackedFloat32Array()
## Where each sliding row starts and how far it goes; the rows that turn, and those that lean (a bump, a wheelie).
var _rows := PackedInt32Array()
var _from := PackedVector3Array()
var _by := PackedVector3Array()
var _curves := PackedInt32Array()
var _bend := PackedVector3Array()
var _curve_n := 0
var _turning := PackedInt32Array()
var _rolling := PackedInt32Array()
var _back := PackedFloat32Array()
var _t := 0.0
var _span := 0.0
var _n := 0


func _init(mm: MultiMesh) -> void:
	_mm = mm


## The rows in `buf` are where everyone is after a step. A gang also supplies its end velocity,
## so the drawing keeps the speed continuous through both ends of the step.
func to(buf: PackedFloat32Array, n: int, span: float, first := -1, velocity: PackedVector2Array = STRAIGHT) -> void:
	_rows.clear()
	_from.clear()
	_by.clear()
	_curve_n = 0
	if _curves.size() < velocity.size():
		_curves.resize(velocity.size())
		_bend.resize(velocity.size())
	var max_bend := 1.5 * span * span
	_turning.clear()
	_rolling.clear()
	_back = _to
	# A packed array is handed over by reference and the caller writes on in his: keep copies.
	_to = buf.duplicate()
	_t = 0.0
	for i in mini(n, _n):
		var b := i * 16
		var from := Vector3(_back[b + 3], _back[b + 7], _back[b + 11])
		var by := Vector3(buf[b + 3], buf[b + 7], buf[b + 11]) - from
		if by.length_squared() > SNAP * SNAP:
			continue
		if by != Vector3.ZERO:
			_rows.append(i)
			_from.append(from)
			_by.append(by)
			var slot := i - first
			if slot >= 0 and slot < velocity.size() and velocity[slot].is_finite():
				var v := velocity[slot]
				var bend := Vector3(v.x * span - by.x, 0.0, v.y * span - by.z)
				# If the occupant changed, use the established slot transition for that one step.
				if bend.length_squared() <= max_bend * max_bend:
					_curves[_curve_n] = i
					_bend[_curve_n] = bend
					_curve_n += 1
		if buf[b] != _back[b] or buf[b + 2] != _back[b + 2] or buf[b + 8] != _back[b + 8] or buf[b + 10] != _back[b + 10]:
			_turning.append(i)
		if buf[b + 1] != _back[b + 1] or buf[b + 5] != _back[b + 5] or buf[b + 9] != _back[b + 9]:
			_rolling.append(i)
	_n = n
	if _rows.is_empty() and _turning.is_empty() and _rolling.is_empty():
		# Parked bikes, waiting riders and new slots already have their final pose.
		_span = 0.0
		_shown = _to
	else:
		_span = span
		_shown = _to.duplicate()
	_place(0.0)


## Every frame, `dt` s after the last. Returns true when a pose was sent to the renderer.
func frame(dt: float) -> bool:
	if _t >= _span:
		return false
	_t += dt
	_place(minf(_t / _span, 1.0))
	return true


## The rows as they are on the screen now (the check's look at them).
func shown() -> PackedFloat32Array:
	return _shown


func _place(f: float) -> void:
	for k in _rows.size():
		var p := _from[k] + _by[k] * f
		var b := _rows[k] * 16
		_shown[b + 3] = p.x
		_shown[b + 7] = p.y
		_shown[b + 11] = p.z
	var curve := f * (f - 1.0)
	for j in _curve_n:
		var b := _curves[j] * 16
		_shown[b + 3] += curve * _bend[j].x
		_shown[b + 11] += curve * _bend[j].z
	for i in _turning:
		var b := i * 16
		_shown[b] = lerpf(_back[b], _to[b], f)
		_shown[b + 2] = lerpf(_back[b + 2], _to[b + 2], f)
		_shown[b + 8] = lerpf(_back[b + 8], _to[b + 8], f)
		_shown[b + 10] = lerpf(_back[b + 10], _to[b + 10], f)
	for i in _rolling:
		var b := i * 16
		for c in ROLL_ELEMENTS:
			_shown[b + c] = lerpf(_back[b + c], _to[b + c], f)
	InstanceBuffers.send(_mm.get_rid(), _shown)
