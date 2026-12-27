extends SceneTree
## Built geometry, before frustum/occlusion culling, for both venues and all five graphics tiers.
## --detail prints every batch. --measure --venue=deska --tier=2 repeats one visit for A/B timings.
##   godot --headless --path game --quit-after 30000 --script res://tools/check_padel3d_budget.gd -- --nosave

const Door := preload("res://scripts/padel_door.gd")
const Art := preload("res://scripts/threaded_art.gd")
const Metrics := preload("res://scripts/padel3d/metrics.gd")
const Crowd := preload("res://scripts/padel3d/crowd.gd")

# Columns correspond to COUNTS. The side variants reuse the same four scene
# instances, and the side geometry in play covers both walls.
# 2026-12-22: +1 surface, +56 triangles, +1 material for the spot a swipe aims at, drawn only while a finger swipes.
# 2026-12-24: +1 surface, +1 material for the ball's trail and sparks (fx3d.gd, one draw while something flies, none
# otherwise); the players wear hats, glasses and buns, part of their own surface: up to 13,000 more triangles.
# 2026-12-25: block players and block people in the stands (cube_cast.gd, crowd.gd): half the triangles, a tenth of
# the casters' in the hall, no cloth textures; +1 material for the boar family (guest3d.gd, one draw while they are in).
const BASELINE := {
	"deska": [
		[42, 72000, 31, 55200, 11, 35800, 35, 0, 5, 474112],
		[42, 85000, 31, 68200, 11, 48000, 35, 0, 5, 474112],
		[42, 85000, 31, 68200, 11, 48000, 35, 0, 5, 474112],
		[42, 85000, 31, 68200, 11, 48000, 35, 0, 5, 474112],
		[42, 85000, 31, 68200, 11, 48000, 35, 0, 5, 474112],
	],
	"palety": [
		[46, 68200, 35, 51400, 10, 11400, 36, 0, 8, 802816],
		[46, 87800, 35, 71000, 10, 12000, 36, 0, 8, 802816],
		[46, 106800, 35, 90000, 10, 12000, 36, 0, 8, 802816],
		[46, 106800, 35, 90000, 10, 12000, 36, 0, 8, 802816],
		[46, 106800, 35, 90000, 10, 12000, 36, 0, 8, 802816],
	],
}
## The cup round whose pair has the most triangles (Seba and Mati).
const HEAVIEST := 1
const STATIC_SIGNS := {"deska": 3, "palety": 7}
const FAR_FOLIAGE_HIGH := 16297 # At least 20% below the 3a 20,372 triangle batch.
const COUNTS := ["surfaces", "triangles", "visible_surfaces", "visible_triangles",
	"casters", "caster_triangles", "materials", "sign_viewports", "textures", "texture_texels"]

var _bad := 0
var _detail := false
var _measure := false
var _materials := {}
var _textures := {}
var _counts := {}
var _grain: Texture2D
var _leaf_checked := false
var _leaf_mip_bytes := 0
var _sign_textures := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var venue_filter := ""
	var tier_filter := -1
	for arg in OS.get_cmdline_user_args():
		if arg == "--detail":
			_detail = true
		elif arg == "--measure":
			_measure = true
		elif arg.begins_with("--venue="):
			venue_filter = arg.get_slice("=", 1)
		elif arg.begins_with("--tier="):
			tier_filter = int(arg.get_slice("=", 1))
	if (venue_filter != "" and venue_filter not in ["deska", "palety"]) or tier_filter < -1 or tier_filter > 4:
		push_error("padel3d budget: invalid venue or tier")
		quit(1)
		return
	root.size = Vector2i(1280, 592)
	# Headless CI can parse the scripts on the main thread. The separate measurement mode
	# keeps the production cold loader, including its work before construction.
	var script: GDScript
	if not _measure and DisplayServer.get_name() == "headless":
		script = load(Door.COURT3D) as GDScript
	var load_started := Time.get_ticks_usec()
	var before_load := Metrics.pipelines()
	Art.request(Door.ART_3D)
	while not Art.ready(Door.ART_3D):
		Art.poll(Door.ART_3D)
		await process_frame
	if _measure:
		print("padel3d budget: art ready %.3f ms pipelines %s" % [
			(Time.get_ticks_usec() - load_started) / 1000.0, Metrics.pipeline_delta(before_load)])
	script = Art.take(Door.COURT3D) as GDScript
	if script == null or not script.can_instantiate():
		push_error("padel3d budget: no match script")
		quit(1)
		return
	print("padel3d budget: columns ", COUNTS)
	var visits: Array[Array] = []
	for tier in 5:
		for venue: String in ["deska", "palety"]:
			if (venue_filter.is_empty() or venue == venue_filter) and (tier_filter < 0 or tier == tier_filter):
				visits.append([venue, tier])
	if not _measure and venue_filter.is_empty() and tier_filter < 0:
		visits.append_array([["deska", 2], ["palety", 2]])
	for entry: Array in visits:
		var venue: String = entry[0]
		var tier: int = entry[1]
		for visit in (6 if _measure else 1):
			var before_build := Metrics.pipelines()
			var match_node: CanvasLayer = script.new()
			root.add_child(match_node)
			match_node.enter({"quality": tier, "seed": 3, "indoor": venue == "palety",
				"mode": &"cup", "cup": {"round": HEAVIEST}, "auto_play": true, "stay_on": true, "measure": _measure,
				"settings": {"sound": _measure, "voices": _measure}})
			if _measure:
				print("padel3d budget: %s/%d visit %d construction_ms %s build_pipelines %s" % [
					venue, tier, visit, match_node.metrics.stages, Metrics.pipeline_delta(before_build)])
			for frame in (6 if _measure else 1):
				await process_frame
			if _measure:
				var render: Dictionary = match_node.render_sample()
				print("padel3d budget: %s/%d visit %d render %s total_pipelines %s" % [
					venue, tier, visit, render if not render.is_empty() else "unavailable", Metrics.pipeline_delta(before_build)])
			if visit == 0:
				_check(match_node.get("_view"), venue, tier)
			match_node.queue_free()
			await process_frame
	if Art.main_loads != 0:
		_fail("art used %d main-thread fallback loads" % Art.main_loads)
	var motion := load("res://scripts/padel3d/motion.gd") as GDScript
	var moves: RefCounted = motion.new()
	if moves.swing(&"volley+1") != motion.new().swing(&"volley+1"):
		_fail("motion table was reparsed between builds")
	if _grain == null:
		_fail("the built court has no grain texture")
	if _bad > 0:
		quit(1)
		return
	var sign_bytes := 0
	for t: Texture2D in _sign_textures:
		var image := t.get_image()
		if image == null or not image.has_mipmaps():
			_fail("no mip chain on %s" % t.resource_path)
		else:
			sign_bytes += image.get_data_size()
	var retained: int = sign_bytes + _leaf_mip_bytes + moves.pose_data_bytes() + _check_audio()
	retained += _grain.get_image().get_data_size()
	print("padel3d budget: %d static sign textures (%d bytes with mips), %d bytes of retained payloads" % [
		_sign_textures.size(), sign_bytes, retained])
	if retained > 3 * 1024 * 1024:
		_fail("retained construction payloads exceed 3 MiB")
	if _measure:
		# Let audio finish its mix callback after the last match is freed.
		await create_timer(0.1).timeout
	if _bad == 0:
		print("padel3d budget: OK")
	quit(0 if _bad == 0 else 1)


func _check_audio() -> int:
	var sound := load("res://scripts/padel3d/sound3d.gd") as GDScript
	var clips: Array = [sound.HALL_BED, sound.COURT_BED]
	clips.append_array(sound.BIRDS)
	for group: Array in sound.CLIPS.values():
		clips.append_array(group)
	var bytes := 0
	for clip: AudioStream in clips:
		if clip is AudioStreamWAV or clip is AudioStreamMP3:
			bytes += clip.data.size()
	return bytes


func _check(view: SubViewport, venue: String, tier: int) -> void:
	_counts.clear()
	_materials.clear()
	_textures.clear()
	for count: String in COUNTS:
		_counts[count] = 0
	_counts.static_signs = 0
	_counts.crowd_triangles = 0
	_counts.far_foliage_triangles = 0
	_walk(view)
	_counts.materials = _materials.size()
	_counts.textures = _textures.size()
	var actual := []
	for count: String in COUNTS:
		actual.append(_counts[count])
	print("padel3d budget: %s/%d %s" % [venue, tier, actual])
	var baseline: Array = BASELINE[venue][tier]
	for i in COUNTS.size():
		var ceiling: int = baseline[i]
		if actual[i] > ceiling:
			_fail("%s/%d %s %d > %d" % [venue, tier, COUNTS[i], actual[i], ceiling])
	if _counts.surfaces == 0 or _counts.visible_triangles == 0:
		_fail("%s/%d has no scene geometry" % [venue, tier])
	if venue == "deska" and not _leaf_checked:
		_fail("DESKA has no leaf texture")
	if venue == "palety":
		print("padel3d budget: PALETY/%d crowd triangles %d" % [tier, _counts.crowd_triangles])
		if tier >= 2 and (_counts.crowd_triangles < 40000 or _counts.crowd_triangles > 60000):
			_fail("PALETY High crowd is outside 40,000–60,000 triangles")
	if venue == "deska" and tier >= 2 and (_counts.far_foliage_triangles <= 0 or _counts.far_foliage_triangles > FAR_FOLIAGE_HIGH):
		_fail("DESKA High far foliage must use at most %d triangles" % FAR_FOLIAGE_HIGH)
	if _counts.sign_viewports > 0 or _counts.static_signs < STATIC_SIGNS[venue]:
		_fail("%s/%d did not put all fixed signs in static textures" % [venue, tier])


func _fail(message: String) -> void:
	_bad += 1
	print("padel3d budget: FAIL ", message)


func _walk(node: Node) -> void:
	if node is SubViewport and (node as SubViewport).disable_3d:
		_counts.sign_viewports += 1
		if _detail:
			print("  sign ", node.get_path(), " ", (node as SubViewport).size)
	elif node is WorldEnvironment:
		var env := (node as WorldEnvironment).environment
		if env != null and env.sky != null:
			_material(env.sky.sky_material)
	elif node is MeshInstance3D:
		_mesh(node, (node as MeshInstance3D).mesh, 1, 1)
	elif node is MultiMeshInstance3D:
		var multi := (node as MultiMeshInstance3D).multimesh
		if multi != null:
			var visible := multi.instance_count if multi.visible_instance_count < 0 else multi.visible_instance_count
			_mesh(node, multi.mesh, multi.instance_count, visible)
	for child in node.get_children():
		_walk(child)


func _mesh(node: GeometryInstance3D, mesh: Mesh, instances: int, visible_instances: int) -> void:
	if mesh == null or instances == 0:
		return
	var visible := node.is_visible_in_tree() and visible_instances > 0
	var caster := node.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var surfaces := mesh.get_surface_count()
	var triangles := 0
	for i in surfaces:
		var arrays := mesh.surface_get_arrays(i)
		if not mesh is ArrayMesh or (mesh as ArrayMesh).surface_get_primitive_type(i) == Mesh.PRIMITIVE_TRIANGLES:
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			triangles += (indices.size() if not indices.is_empty() else arrays[Mesh.ARRAY_VERTEX].size()) / 3
		var material := node.material_override
		if material == null and node is MeshInstance3D:
			material = (node as MeshInstance3D).get_active_material(i)
		elif material == null:
			material = mesh.surface_get_material(i)
		_material(material)
	_material(node.material_overlay)
	_counts.surfaces += surfaces
	_counts.triangles += triangles * instances
	if node.get_parent() is Crowd:
		_counts.crowd_triangles += triangles * instances
	if node.name == &"FarFoliage":
		_counts.far_foliage_triangles += triangles * instances
	if visible:
		if node.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			_counts.visible_surfaces += surfaces
			_counts.visible_triangles += triangles * visible_instances
		if caster:
			_counts.casters += 1
			_counts.caster_triangles += triangles * visible_instances
	if _detail:
		print("  %s surfaces=%d triangles=%d instances=%d visible=%s caster=%s layers=0x%x material=%s" % [
			node.get_path(), surfaces, triangles * instances, instances, visible, caster, node.layers, node.material_override])


func _material(material: Material) -> void:
	if material == null or _materials.has(material):
		return
	_materials[material] = true
	_material(material.next_pass)
	for property in material.get_property_list():
		var key: String = property.name
		if String(property.class_name) != "Texture2D" and not key.begins_with("shader_parameter/"):
			continue
		var value: Variant = material.get(key)
		if not value is Texture2D or _textures.has(value):
			continue
		var texture: Texture2D = value
		_textures[texture] = true
		_counts.texture_texels += texture.get_width() * texture.get_height()
		if texture.resource_path.begins_with("res://art/padel3d/signs/"):
			_counts.static_signs += 1
			_sign_textures[texture] = true
		if key in ["shader_parameter/grain", "shader_parameter/noise"]:
			if _grain == null:
				_grain = texture
			elif texture != _grain:
				_fail("the padel builds did not share the same grain texture")
		if key == "shader_parameter/cluster" and not _leaf_checked:
			_leaf_checked = true
			_check_leaf_mips(texture)
		if _detail:
			print("  texture %s %dx%d %s" % [key, texture.get_width(), texture.get_height(), texture.resource_path])


func _check_leaf_mips(texture: Texture2D) -> void:
	var source := texture.get_image()
	if source == null or source.get_mipmap_count() < 8:
		_fail("leaf texture is missing its mip chain")
		return
	source.convert(Image.FORMAT_RGBA8)
	var data := source.get_data()
	_leaf_mip_bytes = data.size() - 256 * 256 * 4
	var reference := _coverage(Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, data.slice(0, 256 * 256 * 4)))
	# At 1x1 a cutout has only 0% or 100% coverage.
	for mip in range(1, 8):
		var size := 256 >> mip
		var offset := source.get_mipmap_offset(mip)
		var image := Image.create_from_data(size, size, false, Image.FORMAT_RGBA8, data.slice(offset, offset + size * size * 4))
		var coverage := _coverage(image)
		if absf(coverage - reference) > 0.10 * reference:
			_fail("leaf mip %dx%d opacity coverage %.1f%% vs base %.1f%%" % [size, size, 100.0 * coverage, 100.0 * reference])


func _coverage(image: Image) -> float:
	image.resize(256, 256, Image.INTERPOLATE_BILINEAR)
	var data := image.get_data()
	var occupied := 0
	for i in range(3, data.size(), 4):
		occupied += int(data[i] >= ceili(255.0 * 0.42))
	return float(occupied) / (256 * 256)
