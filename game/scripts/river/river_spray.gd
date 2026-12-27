extends MultiMeshInstance3D
## One pool of wind-stretched, double-sided splash facets for the entire heat.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const REACH := 78.0
const GRAVITY := 26.0

var capacity := 640
var _start := PackedVector3Array()
var _velocity := PackedVector3Array()
var _age := PackedFloat32Array()
var _life := PackedFloat32Array()
var _size := PackedFloat32Array()
var _ink := PackedVector3Array()
var _buffer := PackedFloat32Array()
var _next := 0
var _rng := RandomNumberGenerator.new()


func _init(drops: int) -> void:
	capacity = drops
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
	mm.instance_count = capacity
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-REACH, -5, -REACH), Vector3(2.0 * REACH, 14.0, 2.0 * REACH))
	multimesh = mm
	material_override = Models.material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_start.resize(capacity)
	_velocity.resize(capacity)
	_age.resize(capacity)
	_life.resize(capacity)
	_size.resize(capacity)
	_ink.resize(capacity)
	_buffer.resize(capacity * 16)
	_rng.seed = 261226
	visible = false


func rand(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


func emit(at: Vector3, velocity: Vector3, spread: float, duration: float, ink := Vector3.ONE) -> void:
	var i := _next
	_next = (i + 1) % capacity
	_start[i] = at
	_velocity[i] = velocity
	_age[i] = 0.0
	_life[i] = duration
	_size[i] = spread
	_ink[i] = ink


func burst(at: Vector3, drift: Vector3, forward: Vector3, count: int, ink := Vector3.ONE) -> void:
	var side := Vector3.UP.cross(forward)
	for i in count:
		var edge := -1.0 if i % 2 == 0 else 1.0
		var out := side * edge
		var origin := at + out * rand(0.4, 1.2) + forward * rand(-2.5, 2.0)
		var velocity := drift + out * rand(3.2, 8.0) + forward * rand(-4.0, 1.0)
		emit(origin, velocity + Vector3.UP * rand(2.8, 7.3), rand(0.08, 0.2), rand(0.28, 0.6), ink)


## Two tall walls of water, one off each side of a hull that comes down hard.
func fans(at: Vector3, drift: Vector3, forward: Vector3, count: int, ink: Vector3, force: float) -> void:
	var side := Vector3.UP.cross(forward)
	for i in count:
		var edge := -1.0 if i % 2 == 0 else 1.0
		var along := (i / 2) / maxf(1.0, count * 0.5 - 1.0)
		var up := rand(6.5, 11.0) * force * (1.0 - 0.45 * absf(along - 0.45))
		emit(at + side * edge * 1.3 + forward * lerpf(2.2, -2.8, along), drift + side * edge * rand(3.6, 6.4) * force + Vector3.UP * up,
				rand(0.2, 0.42), rand(0.36, 0.62), ink)


## A crown of drops all round, for a hull that comes down and for a caught sprat.
func ring(at: Vector3, drift: Vector3, count: int, ink: Vector3, force: float) -> void:
	for i in count:
		var turn := TAU * i / count + rand(-0.2, 0.2)
		var out := Vector3(cos(turn), 0.0, sin(turn))
		emit(at + out * rand(0.8, 1.7), drift + out * rand(3.0, 7.5) * force + Vector3.UP * rand(3.5, 8.0) * force,
				rand(0.09, 0.22), rand(0.32, 0.7), ink)


## Compact visible facets into one upload. The last fifth of life grows into the wash and sinks.
func step(dt: float, centre: Vector3, water_level: float) -> void:
	position = centre
	var live := 0
	for i in capacity:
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
		var ink := _ink[i]
		_buffer[b + 12] = ink.x * lerpf(1.0, 0.76, phase)
		_buffer[b + 13] = ink.y * lerpf(1.0, 0.88, phase)
		_buffer[b + 14] = ink.z
		live += 1
	multimesh.visible_instance_count = live
	visible = live > 0
	if visible and is_inside_tree():
		InstanceBuffers.send(multimesh.get_rid(), _buffer)
