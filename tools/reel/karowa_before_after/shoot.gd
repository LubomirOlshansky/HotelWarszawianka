extends SceneTree
## Loads the game and holds one camera: F's Karowa frame. AW_STILL=path saves a still at AW_AT frames.
var n := 0
var lock: Node
class Lock extends Node:
	var main: Node
	func _process(_dt: float) -> void:
		var cam: Camera3D = main.get("cam")
		if cam == null or OS.get_environment("AW_NOCAM") != "":
			return
		var basis := Basis.from_euler(Vector3(deg_to_rad(-25.5), deg_to_rad(79.82), 0.0))
		cam.size = 167.5
		_no_see_through()
		var sv: Variant = main.get("sv")
		if sv != null and OS.get_environment("AW_SS") != "":
			sv.scaling_3d_scale = float(OS.get_environment("AW_SS"))
		cam.global_transform = Transform3D(basis, Vector3(-401.43, 2.14, -938.58) + basis.z * 268.0)
		for k in ["car", "heli"]:
			var v = main.get(k)
			if v != null:
				v.visible = false
		for c in main.find_children("*", "CanvasLayer", true, false):
			if not _holds_picture(c):
				c.visible = false
	## No see-through hole round the hidden car. The oldest version has no --no-ghost flag, so the
	## values are cleared here, after the game has set them, in every version alike.
	func _no_see_through() -> void:
		var map: Variant = main.get("map")
		var mats: Array = [main.get("building_mat"), main.get("post_mat")]
		if map != null:
			mats.append(map.get("flat_material"))
			var fading: Variant = map.get("fade_materials")
			if fading != null:
				mats.append_array(fading)
		if main.has_method("_neon_materials"):
			mats.append_array(main.call("_neon_materials"))
		for m in mats:
			if m is ShaderMaterial:
				m.set_shader_parameter("fade_radius", 0.0)
				m.set_shader_parameter("occlusion_radius", 0.0)
	## The layer that carries the game's picture to the window must stay.
	func _holds_picture(c: Node) -> bool:
		return not c.find_children("*", "SubViewportContainer", true, false).is_empty() \
				or not c.find_children("*", "TextureRect", true, false).filter(func(t): return t.texture is ViewportTexture).is_empty()
func _initialize() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	lock = Lock.new()
	lock.main = main
	lock.process_priority = 1000000
	lock.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(lock)
var k := 0
func _process(_dt: float) -> bool:
	var f: Variant = lock.main.get("frame")
	if f == null or int(f) < int(OS.get_environment("AW_AT")):
		return false
	var out := OS.get_environment("AW_STILL")
	if out != "":
		root.get_texture().get_image().save_png(out)
		return true
	var img := root.get_texture().get_image()
	if k == 0:
		print("shoot: image %dx%d" % [img.get_width(), img.get_height()])
	img.save_png("%s/%04d.png" % [OS.get_environment("AW_SEQ"), k])
	k += 1
	if k == int(OS.get_environment("AW_N")):
		print("shoot: done %d" % k)
	return k >= int(OS.get_environment("AW_N"))
