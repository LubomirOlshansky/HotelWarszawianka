extends MultiMeshInstance3D
## One pool of wind-stretched, double-sided splash facets for the entire heat.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const CAPACITY := 768
const REACH := 78.0
const GRAVITY := 26.0

var _start := PackedVector3Array()
var _velocity := PackedVector3Array()
var _age := PackedFloat32Array()
var _life := PackedFloat32Array()
var _size := PackedFloat32Array()
var _buffer := PackedFloat32Array()
var _next := 0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	var shape := Models.Shape.new()
	var ink := Models.fin(Color.WHITE, 0.0)
	for side: float in [-1.0, 1.0]:
		shape.tri(Vector3(-0.55, 0, -0.44), Vector3(0.48, 0, -0.29), Vector3(0.19, 0, 0.94),
				ink, Vector3.UP * side)
		shape.tri(Vector3(0, -0.34, -0.24), Vector3(0, 0.32, -0.42), Vector3(0, 0.05, 0.87),
				ink, Vector3.RIGHT * side)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = shape.mesh()
	mm.instance_count = CAPACITY
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-REACH, -5, -REACH), Vector3(2.0 * REACH, 14.0, 2.0 * REACH))
	multimesh = mm
	material_override = Models.material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_start.resize(CAPACITY)
	_velocity.resize(CAPACITY)
	_age.resize(CAPACITY)
	_life.resize(CAPACITY)
	_size.resize(CAPACITY)
	_buffer.resize(CAPACITY * 16)
	_rng.seed = 261226
	visible = false


func rand(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


func emit(at: Vector3, velocity: Vector3, spread: float, duration: float) -> void:
	var i := _next
	_next = (i + 1) % CAPACITY
	_start[i] = at
	_velocity[i] = velocity
	_age[i] = 0.0
	_life[i] = duration
	_size[i] = spread


func burst(at: Vector3, drift: Vector3, forward: Vector3, count: int) -> void:
	var side := Vector3.UP.cross(forward)
	for i in count:
		var edge := -1.0 if i % 2 == 0 else 1.0
		var out := side * edge
		var origin := at + out * rand(0.4, 1.2) + forward * rand(-2.5, 2.0)
		var velocity := drift + out * rand(3.2, 8.0) + forward * rand(-4.0, 1.0)
		emit(origin, velocity + Vector3.UP * rand(2.8, 7.3), rand(0.06, 0.16), rand(0.24, 0.46))


## Compact visible facets into one upload. The last fifth of life grows into the wash and sinks.
func step(dt: float, centre: Vector3, water_level: float) -> void:
	position = centre
	var live := 0
	for i in CAPACITY:
		if _age[i] >= _life[i]:
			continue
		var age := _age[i] + dt
		_age[i] = age
		var phase := age / _life[i]
		if phase >= 1.0:
			continue
		var p := _start[i] + _velocity[i] * age - Vector3.UP * (0.5 * GRAVITY * age * age + smoothstep(0.7, 1.0, phase) * 0.45) - centre
		if p.y + centre.y < water_level or absf(p.x) > REACH or absf(p.z) > REACH:
			_age[i] = _life[i]
			continue
		var v := _velocity[i] - Vector3.UP * (GRAVITY * age)
		var along := v.normalized()
		var across := Vector3.UP.cross(along).normalized()
		var w := _size[i] * (0.82 + phase * 0.18)
		var frame := Basis(across * w, along.cross(across) * w, along * w * 0.83)
		var b := live * 16
		_buffer[b] = frame.x.x
		_buffer[b + 1] = frame.y.x
		_buffer[b + 2] = frame.z.x
		_buffer[b + 3] = p.x
		_buffer[b + 4] = frame.x.y
		_buffer[b + 5] = frame.y.y
		_buffer[b + 6] = frame.z.y
		_buffer[b + 7] = p.y
		_buffer[b + 8] = frame.x.z
		_buffer[b + 9] = frame.y.z
		_buffer[b + 10] = frame.z.z
		_buffer[b + 11] = p.z
		_buffer[b + 12] = lerpf(0.97, 0.72, phase)
		_buffer[b + 13] = lerpf(0.99, 0.87, phase)
		_buffer[b + 14] = 1.0
		live += 1
	multimesh.visible_instance_count = live
	visible = live > 0
	if visible and is_inside_tree():
		InstanceBuffers.send(multimesh.get_rid(), _buffer)
