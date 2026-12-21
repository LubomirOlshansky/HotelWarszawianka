## How the athletes move: poses fitted to recordings of the original's joints, as plain numbers.
## A pose is 36 numbers in body space (origin at the feet, facing -z, in the model's own size):
##   0 pelvis place, 3 pelvis turn, 6 lumbar turn, 9 chest turn (turns are rotation vectors), then for
##   the racket hand (12) and the free hand (24): place 3, x axis 3, z axis 3, elbow 3.
## A stroke's pose is linear in the contact point, the running pose in 13 movement features.
extends RefCounted

const SIZE := 36
const FEATURES := 13
const PATH := "res://data/padel3d_motion.json"
## Strokes too rare in the recordings borrow the nearest one.
const NEAREST := {"drive": "lob", "drop": "slice", "vibora": "bandeja", "smash": "bandeja", "bandeja": "smash"}


class Swing:
	var curve: PackedFloat32Array
	var contact: Vector3
	var low: Vector3
	var high: Vector3
	## Right foot x, z, left foot x, z, right foot turn, left foot turn.
	var stance: PackedFloat32Array


static var _run: PackedFloat32Array
static var _from: float
static var _step: float
static var _rows: int
static var _swings: Dictionary[StringName, Swing] = {}


## The easy stance before a match, racket held out to the right.
var waiting: PackedFloat32Array:
	get: return _waiting

static var _waiting: PackedFloat32Array


## Packed data only, for the construction cache budget.
func pose_data_bytes() -> int:
	var count := _run.size() + _waiting.size()
	for data: Swing in _swings.values():
		count += data.stance.size() + data.curve.size()
	return count * 4


func _init() -> void:
	if not _swings.is_empty():
		return
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	_from = d["from"]
	_step = d["step"]
	_waiting = PackedFloat32Array(d["wait"])
	for row: Array in d["run"]:
		_run.append_array(PackedFloat32Array(row))
	for key: String in d["strokes"]:
		var one: Dictionary = d["strokes"][key]
		var s := Swing.new()
		for row: Array in one["curve"]:
			s.curve.append_array(PackedFloat32Array(row))
		_rows = (one["curve"] as Array).size()
		s.contact = _vec(one["contact"])
		s.low = _vec(one["low"])
		s.high = _vec(one["high"])
		s.stance = PackedFloat32Array(one["stance"])
		_swings[StringName(key)] = s


static func _vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## The recorded swing for a stroke played on the right (hand 1) or the left (-1).
func find(kind: StringName, hand: int) -> StringName:
	var tail := "+1" if hand > 0 else "-1"
	for name: String in [String(kind), NEAREST.get(String(kind), "drive"), "volley"]:
		if _swings.has(StringName(name + tail)):
			return StringName(name + tail)
	return &"volley+1"


func swing(key: StringName) -> Swing:
	return _swings[key]


func running(features: PackedFloat32Array, out: PackedFloat32Array) -> PackedFloat32Array:
	var at := 0
	for i in SIZE:
		var sum := 0.0
		for k in FEATURES:
			sum += _run[at + k] * features[k]
		out[i] = sum
		at += FEATURES
	return out


## The pose `ticks` after contact (negative before) for a ball met at `contact`.
func striking(key: StringName, ticks: float, contact: Vector3, out: PackedFloat32Array) -> PackedFloat32Array:
	var s: Swing = _swings[key]
	var c := contact.clamp(s.low, s.high) - s.contact
	var row := clampf((ticks - _from) / _step, 0.0, _rows - 1.001)
	var i := int(row)
	var u := row - i
	var a := i * SIZE * 4
	var b := a + SIZE * 4
	var t := s.curve
	for n in SIZE:
		var p := t[a] + t[a + 1] * c.x + t[a + 2] * c.y + t[a + 3] * c.z
		var q := t[b] + t[b + 1] * c.x + t[b + 2] * c.y + t[b + 3] * c.z
		out[n] = p + (q - p) * u
		a += 4
		b += 4
	return out
