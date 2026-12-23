extends Node3D
## Shader probe for old Adrenos (test only, never ships): each city shader alone on a small mesh, one at a
## time, and whether anything was drawn. Every line starts with PROBE; engine errors land between them.

const NAMES: Array[String] = [
	"ground_7c", "building_7c", "ground_99", "building_99", "ground_fx", "building_fx",
	"ground_a_fx52", "ground_b_7c72", "ground_c_noskid", "ground_d_uniform", "ground_e_nokarowa",
	"building_a_rooms", "building_b_lived", "building_c_both", "building_d_uniform"]
const BACK := Color(1.0, 0.0, 1.0)
const WAIT_S := 12.0  ## the exact version may compile after the general one, so look again until then

var _quad: MeshInstance3D
var _label: Label
var _text := ""


func _ready() -> void:
	RenderingServer.set_default_clear_color(BACK)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = BACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b6c6db")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.rotation_degrees = Vector3(-50.0, -20.0, 0.0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 12.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 30.0, 30.0), Vector3.ZERO)
	_quad = MeshInstance3D.new()
	add_child(_quad)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 8)
	_label.position = Vector2(60.0, 10.0)
	add_child(_label)
	_say("%s | %s | Godot %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), Engine.get_version_info()["string"]])
	for msaa: int in [Viewport.MSAA_DISABLED]:
		get_viewport().msaa_3d = msaa as Viewport.MSAA
		for n in NAMES:
			await _try(n, msaa)
	_say("DONE")


func _try(n: String, msaa: int) -> void:
	print("PROBE start %s msaa %d" % [n, msaa])
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/%s.gdshader" % n)
	mat.set_shader_parameter("fade_radius", 0.0)  # the car's hole in the houses, off
	_quad.mesh = _mesh(n.begins_with("ground"))
	_quad.material_override = mat
	var spec := Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)
	var t0 := Time.get_ticks_msec()
	var first := -1
	while Time.get_ticks_msec() - t0 < int(WAIT_S * 1000.0):
		await RenderingServer.frame_post_draw
		if _drawn() > 0.5:
			first = Time.get_ticks_msec() - t0
			break
		await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(3.0).timeout
	await RenderingServer.frame_post_draw
	var share := _drawn()
	_say("%s msaa %d: %s, %d %% of the mesh, first seen after %d ms, exact versions asked %d" % [n, msaa,
			"DRAWN" if share > 0.5 else "BLANK", roundi(share * 100.0), first,
			int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION) - spec)])
	_quad.material_override = null
	_quad.mesh = null
	await get_tree().process_frame


## The share of points on the mesh that are not the background's magenta.
func _drawn() -> float:
	var img := get_viewport().get_texture().get_image()
	var c := Vector2i(img.get_width() / 2, img.get_height() / 2)
	var step := img.get_height() / 40
	var hit := 0
	for x in range(-4, 5):
		for y in range(-4, 5):
			var p := img.get_pixel(c.x + x * step, c.y + y * step)
			hit += int(absf(p.r - BACK.r) + p.g + absf(p.b - BACK.b) > 0.15)
	return hit / 81.0


## A sheet facing the camera with the city meshes' vertex format: normal, colour, UV, UV2.
func _mesh(ground: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: Vector2 in [Vector2(-5, -5), Vector2(5, -5), Vector2(5, 5), Vector2(-5, -5), Vector2(5, 5), Vector2(-5, 5)]:
		st.set_color(Color(0.5, 0.5, 0.5))
		if ground:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, 6.0))
			st.set_uv2(q)
			st.add_vertex(Vector3(q.x, 0.0, q.y))
		else:
			st.set_normal(Vector3.BACK)
			st.set_uv(Vector2(q.x + 5.0, q.y + 6.0))
			st.set_uv2(Vector2(0.4, 12.0))
			st.add_vertex(Vector3(q.x, q.y, 0.0))
	st.index()
	return st.commit()


func _say(s: String) -> void:
	print("PROBE ", s)
	_text += s + "\n"
	_label.text = _text
