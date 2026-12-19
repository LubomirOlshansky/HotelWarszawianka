extends Node3D
## What stands around the 3D padel court, and the light on it. A venue extends this and overrides
## style() (court colours), make_environment(), make_lights() and dress() (everything else).
## Metres, y up, the court inside |x| < 5 and |z| < 10; the player's camera sits at +z looking to -z
## (and the other way round after a change of ends), so both ends are seen.
## Budget for dress(): 40 draw calls and 90k triangles with nothing closer than |x| 5.6 / |z| 10.6.

const MeshKit := preload("res://scripts/padel3d/mesh_kit.gd")
const Court := preload("res://scripts/padel3d/court.gd")
const SKY := preload("res://shaders/padel3d_sky.gdshader")
const Kit := preload("res://scripts/ui_kit.gd")


## The signs' font: the game's own IBM Plex (UiKit), its heaviest file; heavier sign weights are
## emboldened (`heavy`).
static func sign_font() -> Font:
	return Kit.font_for(600)

## 0 low, 1 medium, 2 high and above: what dress() may leave out.
var quality := 2


func _ready() -> void:
	make_lights()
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


## The largest letters that keep `text` within `width` pixels. Measured once, small: every size tried
## leaves a sheet of letters in the font's cache (trying them one by one kept 170 MB).
static func fitting(font: Font, text: String, width: float) -> int:
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x / 32.0
	return maxi(8, int(width / maxf(wide, 0.01)))


## A flat sign drawn once into a texture: text in the club's font, width and height in metres.
## Plex stops at 600: a sign asked for 700 to 900 is drawn bolder by that much.
static func heavy(weight: int) -> float:
	return clampf((weight - 600) / 300.0, 0.0, 1.0) * 0.9


func sign_board(text: String, size: Vector2, back: Color, ink: Color, weight := 800, small := "") -> MeshInstance3D:
	var px := Vector2i(roundi(512.0 * size.x / maxf(size.x, size.y)), roundi(512.0 * size.y / maxf(size.x, size.y)))
	var v := SubViewport.new()
	v.size = px
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	var bg := ColorRect.new()
	bg.color = back
	bg.size = px
	v.add_child(bg)
	var font := FontVariation.new()
	font.base_font = sign_font()
	font.variation_embolden = heavy(weight)
	for part: Array in [[text, 0.5 if small == "" else 0.42, 0.0], [small, 0.17, 0.62]]:
		if part[0] == "":
			continue
		var l := Label.new()
		l.text = part[0]
		l.add_theme_font_override("font", font)
		var fs := int(px.y * float(part[1]))
		fs = mini(fs, fitting(font, l.text, px.x * 0.88))
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", ink)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size = Vector2(px.x, px.y * (1.0 if small == "" else (0.66 if part[2] == 0.0 else 0.26)))
		l.position.y = px.y * float(part[2])
		v.add_child(l)
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = v.get_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Anisotropic only with clamp: the anisotropic repeat sampler is past the A13's 16 (black court).
	m.texture_repeat = false
	m.roughness = 0.7
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
