extends RefCounted
## Faceted people for the existing actor material. The box rig still supplies the joints and UV marks.

const Models := preload("res://scripts/models.gd")

const FOUR: Array[Vector2] = [Vector2(-0.78, -1), Vector2(0.78, -1), Vector2(1, 1), Vector2(-1, 1)]
const FIVE: Array[Vector2] = [Vector2(-0.72, -1), Vector2(0.72, -1), Vector2(1, 0.38), Vector2(0, 1), Vector2(-1, 0.38)]
const SIX: Array[Vector2] = [Vector2(-0.55, -1), Vector2(0.55, -1), Vector2(1, 0), Vector2(0.55, 1), Vector2(-0.55, 1), Vector2(-1, 0)]


## Build the facets once. Rigid turns keep their winding, UVs and normals in the same vertex slots.
static func shapes(poses: Array[Dictionary]) -> Array[Models.Shape]:
	var rest := Models.Shape.new()
	var starts := PackedInt32Array()
	for row: Array in Models.PERSON:
		starts.append(rest.pos.size())
		_part(rest, row[0], Models.fin(row[3], row[4], row[5]))
	starts.append(rest.pos.size())
	var result: Array[Models.Shape] = []
	for pose: Dictionary in poses:
		result.append(rest if pose.is_empty() else _posed(rest, starts, pose))
	return result


static func _posed(rest: Models.Shape, starts: PackedInt32Array, pose: Dictionary) -> Models.Shape:
	var shape := Models.Shape.new()
	shape.pos = rest.pos.duplicate()
	shape.nrm = rest.nrm.duplicate()
	shape.col = rest.col
	shape.uv = rest.uv
	shape.flip = rest.flip
	shape.solid = rest.solid
	var root := Transform3D(Basis.IDENTITY, Vector3.DOWN * float(pose.get("drop", 0.0)))
	var upper := root * Models._about(Models.PERSON_HIP, pose.get("upper", Vector3.ZERO))
	var frames: Array[Transform3D] = []
	for i in Models.PERSON.size():
		var row: Array = Models.PERSON[i]
		var parent: int = row[6]
		var frame := root if parent < 0 else frames[parent]
		if row[0] == "torso":
			frame = upper
		frame *= Models._about(row[7], pose.get(row[0], Vector3.ZERO))
		frames.append(frame)
		for j in range(starts[i], starts[i + 1]):
			shape.pos[j] = frame * rest.pos[j]
			shape.nrm[j] = frame.basis * rest.nrm[j]
	return shape


static func _part(s: Models.Shape, name: String, finish: Array) -> void:
	match name:
		"thigh_l", "thigh_r", "shin_l", "shin_r", "shoe_l", "shoe_r":
			_leg(s, name, finish)
		"torso":
			var hem := _ring(FIVE, Vector3(0, 0.83, 0), 0.193, 0.124)
			var shoulder := _ring(FIVE, Vector3(0, 1.38, 0), 0.248, 0.141)
			var collar := _ring(FIVE, Vector3(0, 1.468, -0.008), 0.067, 0.061)
			_band(s, hem, shoulder, finish)
			_band(s, shoulder, collar, finish)
		"upper_l", "upper_r":
			var side := -1.0 if name == "upper_l" else 1.0
			var inner := Vector3(side * 0.15, 1.43, 0.012)
			var outer := Vector3(side * 0.292, 1.372, 0.022)
			_ridge(s, _elbow(side), inner if side > 0 else outer, outer if side > 0 else inner,
					[0, 1, 1, 0], finish)
		"fore_l", "fore_r", "phone_fore":
			_forearm(s, name, finish)
		"head":
			var neck := _ring(SIX, Vector3(0, 1.45, -0.004), 0.092, 0.084)
			_band(s, neck, _hairline(), finish)
		"hair":
			_ridge(s, _hairline(), Vector3(-0.082, 1.765, 0.06), Vector3(0.082, 1.765, 0.05),
					[0, 1, 1, 1, 0, 0], finish)
		"bag":
			var base := _ring(FOUR, Vector3(0.305, 0.53, 0.006), 0.045, 0.143)
			_ridge(s, base, Vector3(0.306, 0.856, -0.052), Vector3(0.306, 0.856, 0.064),
					[0, 0, 1, 1], finish)
		"pack":
			_pack(s, finish)
		"long_hair":
			var top := _ring(FOUR, Vector3(0, 1.645, 0.059), 0.115, 0.053)
			var ends := _ring(FOUR, Vector3(0, 1.322, 0.122), 0.126, 0.05)
			_band(s, ends, top, finish, 1)
		"coat":
			var waist := _ring(FIVE, Vector3(0, 0.87, 0), 0.2, 0.14)
			var skirt := _ring(FIVE, Vector3(0, 0.53, 0.004), 0.23, 0.205)
			_band(s, skirt, waist, finish)


## Both trouser sections meet at the old knee. The shoe flares at the sole to point out the toe.
static func _leg(s: Models.Shape, name: String, finish: Array) -> void:
	var x := -0.1 if name.ends_with("_l") else 0.1
	var knee := _ring(FOUR, Vector3(x, 0.45, -0.015), 0.073, 0.089)
	var ankle := _ring(FOUR, Vector3(x, 0.077, 0.024), 0.052, 0.067)
	if name.begins_with("thigh"):
		var hip := _ring(FOUR, Vector3(x, Models.PERSON_HIP.y, 0), 0.078, 0.052)
		_band(s, knee, hip, finish)
	elif name.begins_with("shin"):
		_band(s, ankle, knee, finish)
	else:
		var sole := _ring(FOUR, Vector3(x, 0, -0.037), 0.074, 0.143)
		_band(s, sole, ankle, finish)


static func _elbow(side: float) -> PackedVector3Array:
	return _ring(FOUR, Vector3(side * 0.295, 1.12, 0.015), 0.053, 0.058)


## The hand is the end of the sleeve. Both carry the same bit so the umbrella and phone still fold it.
static func _forearm(s: Models.Shape, name: String, finish: Array) -> void:
	var side := -1.0 if name == "fore_l" else 1.0
	var wrist_at := Vector3(side * 0.306, 0.921, 0.013)
	var fingers := Vector3(side * 0.307, 0.83, -0.012)
	if name == "phone_fore":
		wrist_at = Vector3(0.241, 1.373, -0.07)
		fingers = Models.umbrella_hand() + Vector3(0, 0.034, -0.012)
	var wrist := _ring(FOUR, wrist_at, 0.043, 0.050)
	_band(s, _elbow(side), wrist, finish)
	var part: Vector2 = finish[1]
	_ridge(s, wrist, fingers - Vector3.RIGHT * 0.025, fingers + Vector3.RIGHT * 0.025,
			[0, 1, 1, 0], Models.fin(Models.SKIN, Models.FIXED, part.y))


## The lower hairline at the back gives the head a readable cap from above and behind.
static func _hairline() -> PackedVector3Array:
	var rim := _ring(SIX, Vector3(0, 1.67, 0.026), 0.131, 0.137)
	for i in [2, 5]:
		rim[i].y = 1.63
	for i in [3, 4]:
		rim[i].y = 1.575
	return rim


## The back of the pack is inside the jacket. Bevels give the exposed panel some depth.
static func _pack(s: Models.Shape, finish: Array) -> void:
	var top := Vector3(0, 1.37, 0.09)
	var foot := Vector3(0, 0.95, 0.09)
	var a := Vector3(-0.136, 1.315, 0.247)
	var b := Vector3(0.136, 1.315, 0.247)
	var c := Vector3(0.148, 1.015, 0.28)
	var d := Vector3(-0.148, 1.015, 0.28)
	s.quad_flat(a, b, c, d, finish, Vector3.BACK)
	s.tri(top, a, b, finish, Vector3.UP)
	s.tri(foot, d, c, finish, Vector3.DOWN)
	s.quad_flat(foot, top, a, d, finish, Vector3.LEFT)
	s.quad_flat(foot, top, b, c, finish, Vector3.RIGHT)


static func _ring(profile: Array[Vector2], at: Vector3, width: float, depth: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for corner: Vector2 in profile:
		ring.append(at + Vector3(corner.x * width, 0, corner.y * depth))
	return ring


## One normal per facet lets the index share the two triangles along the diagonal.
static func _band(s: Models.Shape, a: PackedVector3Array, b: PackedVector3Array, finish: Array, first := 0) -> void:
	for i in range(first, a.size()):
		var j := (i + 1) % a.size()
		s.quad_flat(a[i], a[j], b[j], b[i], finish, Vector3.UP.cross(a[j] - a[i]))


## Two end points round off the hand or crown without a second ring and a separate cap.
static func _ridge(s: Models.Shape, rim: PackedVector3Array, a: Vector3, b: Vector3, ends: Array[int], finish: Array) -> void:
	var tips: Array[Vector3] = [a, b]
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var out := Vector3.UP.cross(rim[j] - rim[i])
		if ends[i] == ends[j]:
			s.tri(rim[i], rim[j], tips[ends[i]], finish, out)
		else:
			s.quad_flat(rim[i], rim[j], tips[ends[j]], tips[ends[i]], finish, out)
