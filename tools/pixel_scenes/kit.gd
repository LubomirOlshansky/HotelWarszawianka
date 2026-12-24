extends RefCounted
## What a pixel scene's script works with (skill `pixel-scene`): the city drawn once without the actors, the
## actors alone on nothing from the same camera, small helpers for moves. Pictures are twice the scene's
## 768 x 352 each way; pixels.py turns them into pixel art.
const Models := preload("res://scripts/models.gd")
const PF := preload("res://scripts/pixel_font.gd")
const W := 1536
const H := 704


static func setup(tree: SceneTree, m) -> Dictionary:
	for mt in m.mats + m.map.cut_materials + m.map.ghost_extras():
		mt.set_shader_parameter("fade_radius", 0.0)
	RenderingServer.global_shader_parameter_set("tree_season", Vector4.ZERO)
	for n in ["PX", "BG", "AC"]:
		var o := tree.root.get_node_or_null(n)
		if o:
			tree.root.remove_child(o)
			o.free()
	var bg := SubViewport.new()
	bg.name = "BG"
	bg.size = Vector2i(W, H)
	bg.world_3d = tree.root.world_3d
	bg.transparent_bg = true
	bg.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(bg)
	var cb := Camera3D.new()
	bg.add_child(cb)
	cb.far = 9000
	cb.near = 0.3
	cb.current = true
	var set_ := Node3D.new()
	bg.add_child(set_)
	var ac := SubViewport.new()
	ac.name = "AC"
	ac.size = Vector2i(W, H)
	ac.own_world_3d = true
	ac.transparent_bg = true
	ac.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(ac)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#b9c4e0")
	e.ambient_light_energy = 0.8
	we.environment = e
	ac.add_child(we)
	var key := DirectionalLight3D.new()
	key.light_color = Color("#ffe8c8")
	key.light_energy = 1.15
	ac.add_child(key)
	m.sun.light_energy = 0.95
	var ca := Camera3D.new()
	ac.add_child(ca)
	ca.near = 0.3
	ca.far = 500
	ca.current = true
	return {"bg": bg, "cb": cb, "set": set_, "ac": ac, "ca": ca, "key": key, "tree": tree, "m": m}


static func aim(k: Dictionary, eye: Vector3, to: Vector3, fov: float, sun_dir: Vector3) -> void:
	for c: Camera3D in [k.cb, k.ca]:
		c.fov = fov
		c.look_at_from_position(eye, to)
	k.m.sun.look_at_from_position(Vector3.ZERO, sun_dir)
	k.key.look_at_from_position(Vector3.ZERO, sun_dir)


static func shoot(k: Dictionary, vp: SubViewport, path: String) -> void:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(path)


## the background with `cast` (nodes) giving shadows only
static func background(k: Dictionary, cast: Array, path: String) -> void:
	var shadows := []
	for n: Node3D in cast:
		var d: Node3D = n.duplicate()
		k.set.add_child(d)
		d.global_transform = n.global_transform
		shadows.append(d)
		for g in d.find_children("*", "MeshInstance3D", true, false):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for i in 2:
		k.bg.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
	await shoot(k, k.bg, path)
	for d in shadows:
		d.free()


## Nothing of the actors shows below height `y`: they are drawn alone, so the ground can't hide what sinks into it.
## pixels.py takes this colour away.
static func mask_below(parent: Node3D, y: float) -> void:
	var m := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(20, 20)
	m.mesh = plane
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color.MAGENTA
	m.material_override = paint
	m.position.y = y
	parent.add_child(m)


static func mesh(s, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = s.mesh()
	mi.material_override = Models.material()
	parent.add_child(mi)
	return mi


static func text(parent: Node3D, t: String, centre: Vector3, px: float, col: Color) -> void:
	var s = Models.Shape.new()
	var w := PF.width(t)
	PF.each_pixel(
		t,
		0,
		func(px_: int, row: int) -> void:
			s.box(
				centre + Vector3((px_ - w * 0.5 + 0.5) * px, (3.5 - row) * px, 0),
				Vector3(px, px, 0.03),
				Models.fin(col),
				true
			)
	)
	mesh(s, parent)


static func key(t: float, k: Array) -> Variant:
	if t <= k[0][0]:
		return k[0][1]
	for i in range(1, k.size()):
		if t < k[i][0]:
			var u := smoothstep(0.0, 1.0, (t - k[i - 1][0]) / (k[i][0] - k[i - 1][0]))
			return lerp(k[i - 1][1], k[i][1], u)
	return k[-1][1]


## a walk at phase a (radians)
static func walk(p: Dictionary, a: float, amount := 1.0) -> void:
	var s := sin(a) * 0.55 * amount
	p.ll[0].rotation.x = -s
	p.rl[0].rotation.x = s
	p.ll[1].rotation.x = maxf(0.0, s) * 1.1
	p.rl[1].rotation.x = maxf(0.0, -s) * 1.1
	p.hip.position.y = 0.82 - 0.03 * absf(sin(a)) * amount
