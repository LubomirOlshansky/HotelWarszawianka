extends Node3D
## The people along the quay: one mesh a pose, drawn once for everyone near the boat. `river_life.gdshader`
## moves them, and each has a beat and a coat of their own.

const Life := preload("res://scripts/river/river_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
## Pose, seated. The order is the pose's number in `add`.
const POSES := [["cheer", false], ["wave", false], ["clap", false], ["shout", false], ["dance", false],
		["phone", false], ["towel", false], ["drink", false], ["wave", true], ["clap", true]]
const REFILL := 8.0

var _rows: Array[PackedFloat32Array] = []  ## per pose, 16 floats a person
var _places: Array[PackedFloat32Array] = []  ## per pose, the distance along the bank of each
var _batches: Array[MultiMeshInstance3D] = []
var _shown := INF
var count := 0


func _init() -> void:
	for i in POSES.size():
		_rows.append(PackedFloat32Array())
		_places.append(PackedFloat32Array())


## People must be added in order along the bank.
func add(pose: int, frame: Transform3D, along: float) -> void:
	count += 1
	var tall := 0.93 + 0.17 * fposmod(count * 0.618, 1.0)
	var b := frame.basis.scaled(Vector3.ONE * tall)
	var o := frame.origin
	var coat := Color(str(Life.COATS[(count * 7 + pose) % Life.COATS.size()]))
	_rows[pose].append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y,
			b.x.z, b.y.z, b.z.z, o.z, fposmod(count * 0.381, 1.0), coat.r, coat.g, coat.b]))
	_places[pose].append(along)


func finish() -> void:
	for i in POSES.size():
		var sheet := Life.new()
		sheet.person(Transform3D.IDENTITY, i * 7 + 2, POSES[i][0], POSES[i][1], "#ff00ff")
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = sheet.finish()
		mm.custom_aabb = AABB(Vector3(-2000, -60, -2000), Vector3(4000, 120, 4000))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(node)
		_batches.append(node)


## Shows who stands between two distances along the bank. Nothing is sent until the window has moved on.
func window(from: float, to: float) -> void:
	if absf(from - _shown) < REFILL:
		return
	_shown = from
	for i in POSES.size():
		var places := _places[i]
		var first := places.bsearch(from - REFILL)
		var last := places.bsearch(to + REFILL)
		_batches[i].visible = last > first
		if last <= first:
			continue
		var mm := _batches[i].multimesh
		if mm.instance_count != last - first:
			mm.instance_count = last - first
		InstanceBuffers.send(mm.get_rid(), _rows[i].slice(first * 16, last * 16))
