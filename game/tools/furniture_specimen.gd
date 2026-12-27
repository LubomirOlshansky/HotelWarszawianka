extends RefCounted
## The turntable and closeup tools frame the same mesh that the dev harness draws.

const Models := preload("res://scripts/furniture_models.gd")
const NightLook := preload("res://scripts/night_look.gd")


static func box_for(kind: String) -> Dictionary:
	var mesh := Models.make(kind)
	if mesh == null:
		return {}
	var box := mesh.get_aabb()
	return {"min": box.position, "max": box.end, "tris": mesh.surface_get_array_len(0) / 3}


static func build(kind: String, look: String) -> MultiMeshInstance3D:
	var mesh := Models.make(kind)
	if mesh == null:
		return null
	var material := Models.fixture_material()
	if look != "lit":
		material.shader = preload("res://shaders/solo.gdshader")
		material.set_shader_parameter("look", 1 if look == "sil" else 0)
	var glow := NightLook.WARM_GLOW
	match kind:
		"lamp.kp": glow = NightLook.LED_GLOW
		"lamp.candelabra": glow = Models.CANDELABRA_GLOW
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = mesh
	batch.instance_count = 1
	batch.set_instance_transform(0, Transform3D.IDENTITY)
	# The normal time-of-day clock drives the fixture shader's lights_on global.
	batch.set_instance_custom_data(0, glow)
	var specimen := MultiMeshInstance3D.new()
	specimen.multimesh = batch
	specimen.material_override = material
	specimen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if look == "lit":
		_add_head_halos(specimen, Models.head_sockets(kind), glow)
	return specimen


## The LED lens faces down. The city's billboard shader keeps the glow visible from above and
## uses the same lights_on global as the fixture. A smaller sprite suits the specimen framing.
static func _add_head_halos(specimen: Node3D, heads: Array[Vector3], glow: Color) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(1.2, 1.2)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = quad
	batch.instance_count = heads.size()
	for i in heads.size():
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, heads[i]))
		batch.set_instance_color(i, glow)
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/glow.gdshader")
	material.set_shader_parameter("billboard", true)
	material.set_shader_parameter("radial", true)
	material.set_shader_parameter("lift", 0.5)
	material.render_priority = 1  # Draw after the screen pass, as the city's halos do.
	var halos := MultiMeshInstance3D.new()
	halos.name = "LampHalos"
	halos.add_to_group("night_lights")
	halos.multimesh = batch
	halos.material_override = material
	halos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	specimen.add_child(halos)
