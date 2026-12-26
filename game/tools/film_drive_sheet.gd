extends SceneTree
## Five vertical cabin setups and one landscape standing study.
##
## godot --path game --quit-after 20000 --script res://tools/film_drive_sheet.gd -- --nosave
##     [--out=DIR] [--shot=NAME | --seq=NAME --frames=N] [--sunglasses]
##
## Defaults to one PNG per shot. A sequence writes NAME_0000.png onward, with the same lamp pass
## and camera drift on every run. The standing sequence orbits from front three-quarter to side.
## Use --headless with --check to build the set and step the requested takes without drawing.

const FilmDriveSet := preload("res://scripts/film_drive_set.gd")

const SIZE := Vector2i(1080, 1920)
const WIDE_SIZE := Vector2i(1920, 1080)
const SHOTS := {
	"windscreen": [Vector3(-0.312, 1.135, -1.985), Vector3(-0.255, 1.075, -0.130), 38.5],
	"shoulder": [Vector3(0.270, 1.285, 0.840), Vector3(-0.325, 1.014, 0.227), 34.0],
	"phone": [Vector3(0.264, 1.116, -0.205), Vector3(0.029, 0.968, -0.643), 33.0],
	"kebab": [Vector3(0.135, 1.008, -0.364), Vector3(0.367, 0.714, 0.083), 38.0],
	"arm": [Vector3(0.250, 1.095, -0.895), Vector3(0.323, 0.828, 0.055), 56.0],
	"standing": [Vector3(3.44, 1.33, -4.40), Vector3(0, 0.89, 0), 26.0],
}
const DUSK := """
shader_type sky;

void sky() {
	float height = smoothstep(-0.045, 0.37, EYEDIR.y);
	vec3 horizon = vec3(0.135, 0.043, 0.083);
	vec3 zenith = vec3(0.008, 0.063, 0.079);
	vec3 dark = vec3(0.018, 0.022, 0.041);
	vec3 twilight = mix(horizon, zenith, height);
	COLOR = mix(dark, twilight, smoothstep(-0.24, -0.035, EYEDIR.y));
}
"""

var _viewport: SubViewport
var _camera: Camera3D
var _set: Node3D
var _standing_stage: Node3D
var _cabin_lights: Node3D
var _street: SpotLight3D
var _screen_fill: OmniLight3D
var _windscreen_fill: OmniLight3D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "res://../shots/film_drive"
	var shot := ""
	var sequence := ""
	var frame_count := 48
	var check := false
	var sunglasses := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--shot="):
			shot = a.trim_prefix("--shot=")
			if not SHOTS.has(shot):
				_fail("unknown shot '%s' (choose %s)" % [shot, ", ".join(SHOTS.keys())])
				return
		elif a.begins_with("--seq="):
			sequence = a.trim_prefix("--seq=")
			if not SHOTS.has(sequence):
				_fail("unknown sequence '%s' (choose %s)" % [sequence, ", ".join(SHOTS.keys())])
				return
		elif a.begins_with("--frames="):
			var count := a.trim_prefix("--frames=")
			if not count.is_valid_int() or int(count) < 1:
				_fail("--frames needs a positive integer")
				return
			frame_count = int(count)
		elif a == "--check":
			check = true
		elif a == "--sunglasses":
			sunglasses = true
		elif a != "--nosave":
			_fail("unknown argument '%s'" % a)
			return
	if shot != "" and sequence != "":
		_fail("choose one of --shot and --seq")
		return
	if out.is_empty():
		_fail("--out needs a directory")
		return
	if DisplayServer.get_name() == "headless" and not check:
		_fail("PNG capture needs a renderer. Use --check to run headless.")
		return
	var names := PackedStringArray(SHOTS.keys())
	if shot != "":
		names = PackedStringArray([shot])
	elif sequence != "":
		names = PackedStringArray([sequence])

	var folder := ProjectSettings.globalize_path(out).simplify_path()
	if not check:
		var err := DirAccess.make_dir_recursive_absolute(folder)
		if err != OK:
			_fail("cannot create %s (%s)" % [out, error_string(err)])
			return
	_build(sunglasses)
	if check:
		for name in names:
			_pose(name, _still_time(name))
			if name == sequence and frame_count > 1:
				_pose(name, 0.0)
				_pose(name, 1.0)
			print("film_drive_sheet: %s ready (%d frame%s)" % [
				name, frame_count if name == sequence else 1, "s" if name == sequence and frame_count > 1 else ""])
		quit(0)
		return

	for name in names:
		var frames := frame_count if name == sequence else 1
		for i in frames:
			var t := float(i) / float(frames - 1) if frames > 1 else _still_time(name)
			_pose(name, t)
			await process_frame
			await RenderingServer.frame_post_draw
			var file := "%s_%04d.png" % [name, i] if name == sequence else name + ".png"
			var image := _viewport.get_texture().get_image()
			if image == null or image.is_empty():
				_fail("could not read render for %s" % file)
				return
			var err := image.save_png(folder.path_join(file))
			if err != OK:
				_fail("cannot write %s (%s)" % [out.path_join(file), error_string(err)])
				return
		print("film_drive_sheet: %s (%d PNG)" % [out.path_join(name), frames])
	quit(0)


func _build(sunglasses: bool) -> void:
	_viewport = SubViewport.new()
	_viewport.size = SIZE
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_set = FilmDriveSet.make(sunglasses)
	_viewport.add_child(_set)
	_build_standing_stage()

	var sky_shader := Shader.new()
	sky_shader.code = DUSK
	var sky_material := ShaderMaterial.new()
	sky_material.shader = sky_shader
	var sky := Sky.new()
	sky.sky_material = sky_material
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#557a83")
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = env
	_viewport.add_child(world)

	_cabin_lights = Node3D.new()
	_viewport.add_child(_cabin_lights)
	_omni(Vector3(-0.69, 1.17, -0.24), Color("#46a4aa"), 0.66, 1.32)
	_omni(Vector3(0.67, 1.16, -0.19), Color("#62bec0"), 0.76, 1.22)
	_omni(Vector3(0.19, 1.29, 0.77), Color("#e9a691"), 0.76, 1.35)
	_screen_fill = _omni(Vector3(0.060, 1.013, -0.577), Color("#86f2cf"), 0.20, 0.31)
	_windscreen_fill = _omni(Vector3(-0.42, 1.24, -0.57), Color("#e8a591"), 0.54, 1.30)
	_street = SpotLight3D.new()
	_street.spot_range = 3.7
	_street.spot_angle = 29.0
	_street.spot_angle_attenuation = 1.55
	_street.shadow_enabled = true
	_street.shadow_bias = 0.025
	_street.shadow_normal_bias = 0.15
	_cabin_lights.add_child(_street)

	_camera = Camera3D.new()
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.near = 0.025
	_camera.far = 85.0
	_viewport.add_child(_camera)
	_camera.make_current()


func _pose(shot: String, t: float) -> void:
	var standing := shot == "standing"
	_viewport.size = WIDE_SIZE if standing else SIZE
	_set.visible = not standing
	_cabin_lights.visible = not standing
	_standing_stage.visible = standing
	var v: Array = SHOTS[shot]
	var from: Vector3 = v[0]
	var aim: Vector3 = v[1]
	_camera.fov = float(v[2])
	if standing:
		var turn := Basis(Vector3.UP, -deg_to_rad(52.0) * t)
		_camera.look_at_from_position(turn * from, aim)
		return
	var pan := t - 0.43
	var track := Vector3(0.039 * pan, 0.007 * sin(TAU * pan), 0.016 * pan)
	_camera.look_at_from_position(from + track, aim + track * 0.26)
	var call := shot in ["windscreen", "shoulder", "phone"]
	_set.pose(call, shot == "arm", shot != "phone", shot == "phone")
	_screen_fill.visible = call
	_windscreen_fill.visible = shot == "windscreen"
	_set.set_city_travel(pan * 8.4)

	var lamp := Vector3(lerpf(-1.22, 0.96, t), 1.48, lerpf(-1.20, -0.49, t))
	var reach := Vector3(lerpf(-0.75, 0.57, t), 0.99, 0.086)
	_street.look_at_from_position(lamp, reach)
	_street.light_color = Color("#ff9b59").lerp(Color("#f4769f"), smoothstep(0.19, 0.80, t))
	_street.light_energy = 1.1 + 4.0 * exp(-pow((t - 0.45) / 0.29, 2.0))


func _build_standing_stage() -> void:
	_standing_stage = Node3D.new()
	_standing_stage.name = "StandingStage"
	_viewport.add_child(_standing_stage)
	_standing_stage.add_child(FilmDriveSet.make_standing())

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	ground.mesh = plane
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color("#3b3948")
	asphalt.roughness = 0.91
	ground.material_override = asphalt
	_standing_stage.add_child(ground)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-36, -147, 0)
	key.light_color = Color("#ffd0a8")
	key.light_energy = 1.8
	key.shadow_enabled = true
	_standing_stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-21, 38, 0)
	rim.light_color = Color("#75ccd2")
	rim.light_energy = 1.17
	_standing_stage.add_child(rim)


static func _still_time(shot: String) -> float:
	return 0.0 if shot == "standing" else 0.43


func _omni(at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	_cabin_lights.add_child(light)
	return light


func _fail(message: String) -> void:
	printerr("film_drive_sheet: ", message)
	quit(1)
