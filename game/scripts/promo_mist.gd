extends MeshInstance3D
## A light low mist for reels and still shots (F 2026-12-22, after the Młotek light reel: "it lies
## well"): one full-screen quad, shaders/promo_mist.gdshader. Any run gets it with
## --mist=AMOUNT[,day][,ground=Y][,depth=M][,loop=S][,back=N]:
## AMOUNT per cent (45 is the Młotek reel's; over 60 it washes the colours out), `day` a pale daylight mist instead of the
## night's, `ground` the height it lies on (else the terrain in the middle of the picture), `depth`
## the metres it thins out over (9), `loop` the seconds after which its drift repeats (10; a looped
## clip needs its own length), `back` how much what stands behind the picture's middle sinks into it
## (100). A reel's own rig makes it with `build` and drives `phase`, `city` and `lamp` itself.
## The game's camera is always orthographic; the shader counts on that. Nothing here runs without the flag.

const SHADER := preload("res://shaders/promo_mist.gdshader")
const DEPTH := 9.0

var mat: ShaderMaterial
var _loop := 0.0
var _clock := 0.0
var _find_ground := false
var _map: Node3D


## The mist for the --mist flag, on its own clock.
static func make(words: PackedStringArray, map: Node3D, world: Node3D) -> void:
	var amount := float(words[0]) / 100.0
	if amount <= 0.0:
		return
	var mist := build(world, amount, Vector3.ZERO)
	mist._map = map
	mist._loop = 10.0
	mist._find_ground = true
	for word in words.slice(1):
		var value := float(word.get_slice("=", 1))
		match word.get_slice("=", 0):
			"day":
				mist.mat.set_shader_parameter(&"moonlit", Vector3(0.46, 0.51, 0.57))
				mist.mat.set_shader_parameter(&"city", 0.0)
				mist.mat.set_shader_parameter(&"halo", 0.08)
				mist.mat.set_shader_parameter(&"veil_gain", 0.0)
				mist.mat.set_shader_parameter(&"amount", amount * 0.6)
			"ground":
				mist.mat.set_shader_parameter(&"ground", value)
				mist._find_ground = false
			"depth":
				mist.mat.set_shader_parameter(&"depth_m", maxf(value, 0.5))
			"loop":
				mist._loop = maxf(value, 1.0)
			"back":
				mist.mat.set_shader_parameter(&"back", value / 100.0)
	mist.set_process(true)


## The mist lying at the height of `at`; what is behind `at` stands deeper in it. The caller drives it.
static func build(parent: Node3D, amount: float, at: Vector3) -> MeshInstance3D:
	var mist: MeshInstance3D = (load("res://scripts/promo_mist.gd") as GDScript).new()
	mist.name = "PromoMist"
	var noise := FastNoiseLite.new()
	noise.seed = 8
	noise.frequency = 0.012
	noise.fractal_octaves = 4
	# Made here and now: a NoiseTexture2D is filled by a thread, too late for a still's first frame.
	var image := noise.get_seamless_image(256, 256)
	image.generate_mipmaps()
	mist.mat = ShaderMaterial.new()
	mist.mat.shader = SHADER
	mist.mat.render_priority = 2   # over the post-process quad and a rig's own glows
	mist.mat.set_shader_parameter(&"noise_tex", ImageTexture.create_from_image(image))
	mist.mat.set_shader_parameter(&"amount", amount)
	mist.mat.set_shader_parameter(&"depth_m", DEPTH)
	mist.lie_at(at)
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	mist.mesh = quad
	mist.material_override = mist.mat
	mist.extra_cull_margin = 16384.0
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mist)
	mist.set_process(false)
	return mist


func lie_at(at: Vector3) -> void:
	mat.set_shader_parameter(&"ground", at.y)
	mat.set_shader_parameter(&"subject", at)


func _process(dt: float) -> void:
	_clock = fposmod(_clock + dt, _loop)
	mat.set_shader_parameter(&"phase", _clock / _loop)
	# What the picture's middle looks at, followed as the camera moves.
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var from := cam.global_position
	var ahead := -cam.global_basis.z
	var at := from + ahead * 100.0
	if ahead.y < -0.05:
		var h := 0.0
		for i in 3:
			at = from + ahead * ((h - from.y) / ahead.y)
			h = _map.terrain_height(at.x, at.z)
		at.y = h
	mat.set_shader_parameter(&"subject", at)
	if _find_ground:
		mat.set_shader_parameter(&"ground", at.y)
		_find_ground = false
