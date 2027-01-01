extends Node3D
## The player's first kebab on the Museum of Modern Art: a banner on its north wall, over Marszałkowska, with the time of
## the delivery (F 2027-01-01). It drops in museum_reveal.gd's shot and then hangs in the city for good: jobs.gd keeps the
## seconds in `wallet.keep` (EXHIBIT_KEY) with the museum's pay, and hangs it again when the game starts.
##
## Two surfaces: the cloth (one quad, cut shorter while it unrolls) and the roll at its foot, gone once it is down.
## Its picture: tools/pixel_scenes/banner.py.

const PICTURE := "res://art/scenes/museum_banner.png"
const CLOTH := Vector2i(104, 144)
const DIGITS := "0123456789:"
## The museum's north wall (landmarks/centre.gd MSN: its middle, its long axis, half its length), and the cloth on it:
## how far along the wall, its top over the ground, its size.
const MIDDLE := Vector2(-1022.4, 100.15)
const AXIS := Vector2(0.3445, 0.9388)
const HALF := 51.85
const ALONG := 2.0
const TOP := 25.4
const SIZE := Vector2(16.0, 22.2)
const OFF := 0.45
const ROLL := 0.8

var _cloth := MeshInstance3D.new()
var _roll := MeshInstance3D.new()
var _down := -1.0


static func wall() -> Vector2:
	var a := AXIS.normalized()
	return MIDDLE - a * (HALF + OFF) + Vector2(-a.y, a.x) * ALONG


static func out() -> Vector2:
	return -AXIS.normalized()


func hang(ground: float, seconds: int) -> void:
	name = "MuseumBanner"
	var at := wall()
	var n := out()
	global_transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(at.x, ground + TOP, at.y))
	var paint := StandardMaterial3D.new()
	var picture := _dated(seconds)
	if picture != null:
		paint.albedo_texture = picture
		paint.emission_enabled = true  # the museum's wall is floodlit
		paint.emission_texture = picture
		paint.emission_energy_multiplier = 0.5
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	paint.roughness = 1.0
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cloth.material_override = paint
	_cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tube := CylinderMesh.new()
	tube.top_radius = ROLL
	tube.bottom_radius = ROLL
	tube.height = SIZE.x
	tube.radial_segments = 8
	tube.rings = 0
	_roll.mesh = tube
	_roll.rotation.z = PI * 0.5
	var back := StandardMaterial3D.new()
	back.albedo_color = Color("#e3b23a")
	_roll.material_override = back
	_roll.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_cloth)
	add_child(_roll)
	unroll(1.0)


## `down` 0 rolled up at the top, 1 all of it hanging.
func unroll(down: float) -> void:
	if is_equal_approx(down, _down):
		return
	_down = down
	_roll.visible = down < 1.0
	_roll.scale = Vector3.ONE * lerpf(1.0, 0.35, down)
	_roll.position = Vector3(0.0, -SIZE.y * down, ROLL * 0.6)
	var w := SIZE.x * 0.5
	var low := -SIZE.y * maxf(down, 0.01)
	var v := maxf(down, 0.01) * CLOTH.y / float(CLOTH.y + 16)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, low, 0), Vector3(-w, low, 0)])
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, v), Vector2(0, v)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_cloth.mesh = mesh


## The picture with the delivery's time written on it in the picture's own digits.
static func _dated(seconds: int) -> ImageTexture:
	var source := load(PICTURE) as Texture2D
	if source == null:
		return null
	var im := source.get_image()
	if im.is_compressed():
		im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	var x := 58
	for ch in clock(seconds):
		var i := DIGITS.find(ch)
		var wide := 2 if ch == ":" else 5
		im.blend_rect(im, Rect2i(i * 8, CLOTH.y + 4, wide, 7), Vector2i(x, 133))
		x += wide + 1
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func clock(seconds: int) -> String:
	var s := clampi(seconds, 0, 99 * 60 + 59)
	return "%d:%02d" % [s / 60, s % 60]
