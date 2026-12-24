extends Node3D
## New Year's Eve on the square (F 2026-12-24: "add people having fun"): the party of a --reel=night take,
## videos only. A take's "party" is {"people": [[who, x, z, face x, face z, change], ...], "clear": [[x, z, radius],
## ...], "paper": [x, z, radius, height, count],
## "snow": how many flakes fall round the lens, "lights": [[x, z, height, range, energy, colour], ...]}: who comes from cast_models.gd CAST (`change` as in
## film_cast.json), "clear" keeps the game's own walkers out, "paper" is confetti in the air. Everyone
## with a "stick" holds a burning sparkler: its star is film_party.gdshader's, its light a lamp.

const CastModels := preload("res://scripts/cast_models.gd")
const FilmCast := preload("res://scripts/film_cast.gd")
const SHADER := preload("res://shaders/film_party.gdshader")
const PAPER: Array[Color] = [Color("#e8b93c"), Color("#d8324a"), Color("#e9e4d8"), Color("#3f8fd0"), Color("#d86ab0")]
## A sparkler's lamp lights the faces next to it, not the square.
const LAMP_REACH := 3.6

var _sparks: Array[Dictionary] = []
var _paper: ShaderMaterial
var _snow: ShaderMaterial
var _time := 0.0


static func make(spec: Dictionary, map: Node, m: Node, to: Node3D) -> Node3D:
	var r := new()
	r.name = "FilmParty"
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	to.add_child(r)
	r._build(spec, map)
	# film_cast.gd already knows how to keep the game's walkers out of a scene.
	var guard := FilmCast.new()
	guard._main = m
	guard._clear = spec.get("clear", [])
	guard.process_priority = 1400
	r.add_child(guard)
	return r


func _build(spec: Dictionary, map: Node) -> void:
	var n := 0
	for p: Array in spec.get("people", []):
		var who := str(p[0])
		var change: Dictionary = p[5] if p.size() > 5 else {}
		var phase := fposmod(n * 0.618, 1.0)
		var beat := CastModels.beat_of(who, change)
		var mi := MeshInstance3D.new()
		mi.mesh = CastModels.mesh(who, change, phase)
		mi.material_override = CastModels.material(beat)
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var at := Vector2(p[1], p[2])
		var to := Vector2(p[3], p[4]) - at
		mi.position = Vector3(at.x, float(map.call("ground_height", at.x, at.y)) + float(change.get("up", 0.0)), at.y)
		mi.rotation.y = atan2(-to.x, -to.y)
		add_child(mi)
		var under := shade(Vector2(1.0, 0.9), 0.55)
		under.position = mi.position + Vector3.UP * 0.03
		add_child(under)
		if change.get("stick", CastModels.CAST[who].get("stick", false)):
			_sparks.append({"on": mi, "who": who, "change": change, "phase": phase, "beat": beat, "star": _star(n), "lamp": _lamp()})
		n += 1
	for q: Array in spec.get("lights", []):
		var l := _lamp()
		l.position = Vector3(q[0], float(map.call("ground_height", q[0], q[1])) + float(q[2]), q[1])
		l.omni_range = q[3]
		l.light_energy = q[4]
		l.light_color = Color(q[5])
	if spec.has("snow"):
		_flakes(int(spec["snow"]))
	if spec.has("paper"):
		_confetti(spec["paper"], map)


func _star(n: int) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.render_priority = 5  # over the post pass, as the fireworks
	mat.set_shader_parameter(&"seed", float(n) * 7.3)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mi.extra_cull_margin = 2.0
	add_child(mi)
	return mi


func _lamp() -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color("#ffd08a")
	l.omni_range = LAMP_REACH
	l.light_specular = 0.0
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(l)
	return l


func _confetti(q: Array, map: Node) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var bit := QuadMesh.new()
	bit.size = Vector2(0.045, 0.03)
	mm.mesh = bit
	mm.instance_count = int(q[4])
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var floor_y := float(map.call("ground_height", q[0], q[1]))
	for i in mm.instance_count:
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * float(q[2])
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(float(q[0]) + cos(a) * d, floor_y, float(q[1]) + sin(a) * d)))
		mm.set_instance_color(i, PAPER[i % PAPER.size()])
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	_paper = ShaderMaterial.new()
	_paper.shader = SHADER
	_paper.set_shader_parameter(&"paper", 1.0)
	_paper.set_shader_parameter(&"height", float(q[3]))
	_paper.render_priority = 5
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _paper
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	add_child(mi)


## Snow falling through the picture, wherever the camera goes.
func _flakes(count: int) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var card := QuadMesh.new()
	mm.mesh = card
	mm.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for i in count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	_snow = ShaderMaterial.new()
	_snow.shader = SHADER
	_snow.set_shader_parameter(&"snow", 1.0)
	_snow.render_priority = 6
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _snow
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	add_child(mi)


## A soft dark patch where something stands: the night's own lamps throw none under a figure.
static func shade(size: Vector2, dark: float) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter(&"shade", dark)
	mat.render_priority = 3
	var q := PlaneMesh.new()
	q.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return mi


func _process(dt: float) -> void:
	_time += dt
	for s: Dictionary in _sparks:
		var on: MeshInstance3D = s["on"]
		var at := on.global_transform * CastModels.spark_at(s["who"], s["change"], s["phase"], _time * float(s["beat"]))
		var star: MeshInstance3D = s["star"]
		star.global_position = at
		(star.mesh as QuadMesh).material.set("shader_parameter/clock", _time)
		var lamp: OmniLight3D = s["lamp"]
		lamp.global_position = at + Vector3.UP * 0.1
		lamp.light_energy = 1.5 + 0.5 * sin(_time * 47.0 + float(s["phase"]) * 20.0)
	if _snow != null:
		_snow.set_shader_parameter(&"clock", _time)
	if _paper != null:
		_paper.set_shader_parameter(&"clock", _time)
