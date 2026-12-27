extends Node3D
## What stands around the 3D padel court, and the light on it. A venue extends this and overrides
## style() (court colours), make_environment(), make_lights() and dress() (everything else).
## Metres, y up, the court inside |x| < 5 and |z| < 10; the player's camera sits at +z looking to -z
## (and the other way round after a change of ends), so both ends are seen.
## Budget for dress(): 40 draw calls and 90k triangles with nothing closer than |x| 5.6 / |z| 10.6.

const MeshKit := preload("res://scripts/padel3d/mesh_kit.gd")
const Court := preload("res://scripts/padel3d/court.gd")
const SKY := preload("res://shaders/padel3d_sky.gdshader")
const Metrics := preload("res://scripts/padel3d/metrics.gd")


## 0 low, 1 medium, 2 high and above: what dress() may leave out.
var quality := 2
var metrics: Metrics


func _ready() -> void:
	var started := Time.get_ticks_usec()
	make_lights()
	if metrics != null:
		metrics.mark("lights", started)
	dress()


## Values for the court's variables of the same names.
func style() -> Dictionary:
	return {}


func make_environment() -> Environment:
	var env := Environment.new()
	var mat := ShaderMaterial.new()
	mat.shader = SKY
	mat.set_shader_parameter("noise", Court.grain())
	var sky := Sky.new()
	sky.sky_material = mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b3b6c6")
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 4.0
	return env


func make_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#ffc382")
	sun.light_energy = 2.3
	sun.rotation_degrees = Vector3(-22.0, 201.0, 0.0)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.4
	# Evening light comes from the whole sky: shade on the court stays blue, never black.
	sun.shadow_opacity = 0.78
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 46.0
	add_child(sun)


func dress() -> void:
	var ground := PlaneMesh.new()
	ground.size = Vector2(120.0, 120.0)
	var n := MeshInstance3D.new()
	n.mesh = ground
	n.position.y = -0.02
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#a59c8e")
	mat.roughness = 0.95
	n.material_override = mat
	add_child(n)


## Fixed lettering from tools/make_padel3d_signs.py on a flat sign, in metres.
func sign_board(label: String, texture: Texture2D, size: Vector2) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = texture
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Anisotropic only with clamp: the anisotropic repeat sampler is past the A13's 16 (black court).
	m.texture_repeat = false
	m.roughness = 0.7
	var n := MeshInstance3D.new()
	n.name = label
	n.mesh = q
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
