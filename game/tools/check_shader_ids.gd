extends SceneTree
## Material ids read through `int()` stay exact on every camera (2026-12-08, the castle's
## street-level shot for an X reply). building.gdshader packs a mode and its parameter in UV2.x
## (M_DIAL = 5, M_GOLD = 4, M_LAMP = 10, + a fraction) and its fragment decodes it with int().
## The value is the same on a triangle's three corners, so the orthographic game camera read it
## exactly; a perspective camera's interpolation rounded 5.0 to 4.9999995 on some pixels, int()
## took the next mode down and the Clock Tower's dials and the Bazyliszek's gold speckled.
##
## No map needed. In source, in every shader under res://shaders, a varying that the vertex stage
## fills from UV2 and the fragment stage passes to int() must be declared `flat`. `-- --selftest`
## runs the rule on the old building.gdshader lines (must fail) and on the fixed ones (must pass).
## Curtain IDs also pass through the city surface, a compressed scene and main.gd's lite swap.
## Both building sources must compile in the headless shader parser with the same material inputs.
## Prints `check_shader_ids: OK`, else the offending shader and varying, exit 1.
##   godot --headless --path game --script res://tools/check_shader_ids.gd

const DIR := "res://shaders/"
const Kit := preload("res://scripts/facade_kit.gd")
const ChunkedSurface := preload("res://scripts/chunked_surface.gd")
const SAVED := "user://check_shader_ids_glass.scn"

## The old building.gdshader (smooth `style`, int(style.x)): the rule must flag it.
const OLD := "varying vec2 style;\nvoid vertex() {\n\tstyle = UV2;\n}\nvoid fragment() {\n\tint mode = style.x >= 2.0 ? int(style.x) : 0;\n}\n"
## The fixed one: the id read from a flat varying.
const NEW := "varying vec2 style;\nvarying flat float style_x;\nvoid vertex() {\n\tstyle = UV2;\n\tstyle_x = UV2.x;\n}\nvoid fragment() {\n\tint mode = style_x >= 2.0 ? int(style_x) : 0;\n}\n"

var _varying := RegEx.create_from_string("(?m)^\\s*varying\\s+(flat\\s+|smooth\\s+)?(?:highp\\s+|mediump\\s+|lowp\\s+)?[a-z0-9]+\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*;")


func _initialize() -> void:
	if "--selftest" in OS.get_cmdline_user_args():
		var bad := _offenders(OLD)
		var good := _offenders(NEW)
		if bad.is_empty() or not good.is_empty():
			print("check_shader_ids: FAIL selftest (old flagged %s, fixed flagged %s)" % [bad, good])
			quit(1)
			return
		print("check_shader_ids: selftest OK (old flagged %s)" % [bad])
	var fails: PackedStringArray = []
	var n := 0
	for f in DirAccess.get_files_at(DIR):
		if not (f.ends_with(".gdshader") or f.ends_with(".gdshaderinc")):
			continue
		n += 1
		for v in _offenders(FileAccess.get_file_as_string(DIR + f)):
			fails.append("%s: varying `%s` comes from UV2 and goes through int(): declare it `flat`" % [f, v])
	fails.append_array(_check_glass_transport())
	if not fails.is_empty():
		for line in fails:
			print("check_shader_ids: " + line)
		print("check_shader_ids: FAIL (%d)" % fails.size())
		quit(1)
		return
	print("check_shader_ids: OK (%d shaders)" % n)
	quit(0)


func _check_glass_transport() -> PackedStringArray:
	var code := FileAccess.get_file_as_string(GpuQuirks.BUILDING)
	if not code.contains("varying flat float style_x;") or not code.contains("style_x = UV2.x;") \
			or not code.contains("float scaled = fract(style_x) * 128.0;") or not code.contains("int id = int(round(scaled));") \
			or not code.contains("id > 0, id < GLASS_PROFILE_COUNT, scaled == float(id)"):
		return ["building.gdshader: glass tags must decode from flat UV2.x in the valid ID range"]
	# The modelled homes' rooms (M_PANE, Smolna 10) show on every level: the copies without the city's
	# rooms (gpu_quirks.gd Walls) must not take them away.
	if not code.get_slice("mode == M_PANE) {", 1).get_slice("mode == M_ICE", 0).contains("behind = PACK_BEHIND(") \
			or not code.contains("if (behind_zw.y > 0.0) {"):
		return ["building.gdshader: a modelled home's room must not depend on lived_in"]
	var surface := ChunkedSurface.new()
	var kit := Kit.new()
	kit.st = surface
	kit._no_roof = true
	kit._g = 10.0
	for id in Kit.GlassProfiles.COUNT:
		var x := float(id) * 2.0
		kit._mode = Kit.kit_glass_mode(id)
		kit._wall(Vector2(x, 0.0), Vector2(x + 1.0, 0.0), 11.0, 14.0, Vector2.DOWN, Color.WHITE)
	var meshes := surface.meshes()
	if meshes.size() != 1:
		return ["glass transport fixture expected one city mesh"]
	var mesh := meshes[0]
	var arrays := mesh.surface_get_arrays(0)
	if not _glass_ids_match(arrays):
		return ["runtime curtain tags did not round-trip"]
	var instance := MeshInstance3D.new()
	var material := ShaderMaterial.new()
	material.shader = load(GpuQuirks.BUILDING) as Shader
	var full_uniforms := material.shader.get_shader_uniform_list()
	if full_uniforms.is_empty():
		instance.free()
		return ["full building shader did not compile in the headless shader parser"]
	mesh.surface_set_material(0, material)
	instance.mesh = mesh
	var packed := PackedScene.new()
	var err := packed.pack(instance)
	instance.free()
	if err == OK:
		err = ResourceSaver.save(packed, SAVED, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		return ["could not save the curtain transport fixture: " + error_string(err)]
	var saved := ResourceLoader.load(SAVED, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if saved == null:
		return ["could not load the curtain transport fixture"]
	var loaded := saved.instantiate() as MeshInstance3D
	var baked_mat := loaded.mesh.surface_get_material(0) as ShaderMaterial
	var forced := GpuQuirks.forced
	GpuQuirks.forced = true
	var ground := ShaderMaterial.new()
	ground.shader = load(GpuQuirks.GROUND) as Shader
	var ground_uniforms := ground.shader.get_shader_uniform_list()
	GpuQuirks.apply_prebuilt_shaders(baked_mat, ground)
	var old_paths := baked_mat.shader.resource_path == GpuQuirks.OLD_BUILDING and ground.shader.resource_path == GpuQuirks.OLD_GROUND
	GpuQuirks.forced = forced
	var baked := loaded.mesh.surface_get_arrays(0)
	var swapped := baked_mat.shader.code.contains(GpuQuirks.BUILDING_LITE_MODE)
	# The old copy's one extra: the house rows, uniforms there and never empty (give_building).
	var lite_uniforms: Array = []
	for input: Dictionary in baked_mat.shader.get_shader_uniform_list():
		if not str(input["name"]).begins_with("HOUSE_"):
			lite_uniforms.append(input)
			continue
		var rows: Variant = baked_mat.get_shader_parameter(input["name"])
		if not rows is PackedVector4Array or (rows as PackedVector4Array).size() != 16:
			return ["an old Adreno's building material has no rows in %s (gpu_quirks.gd give_building)" % input["name"]]
	# Low's plain copy and Medium's without rooms compile too, with every input but the switches they
	# turn into constants, and a level change brings the full shader back.
	var copies := {GpuQuirks.Walls.PLAIN: ["lived_in", "clutter"], GpuQuirks.Walls.NO_ROOMS: ["lived_in"]}
	var copy_problems := PackedStringArray()
	for walls: GpuQuirks.Walls in copies:
		GpuQuirks.apply_building_shader(material, walls)
		var names := material.shader.get_shader_uniform_list().map(func(u: Dictionary) -> String: return u.name)
		var wanted := full_uniforms.map(func(u: Dictionary) -> String: return u.name).filter(
				func(n: String) -> bool: return n not in copies[walls])
		if names != wanted:
			copy_problems.append("the building shader's copy %d did not compile with the full shader's other material inputs" % walls)
	GpuQuirks.apply_building_shader(material)
	loaded.free()
	if not copy_problems.is_empty():
		return copy_problems
	if material.shader != GpuQuirks.building_shader():
		return ["the full building shader did not come back after its copies"]
	if not old_paths or ground_uniforms.is_empty() or ground.shader.get_shader_uniform_list() != ground_uniforms:
		return ["an old Adreno must draw shaders/old_adreno's ground and building, with today's material inputs (gpu_quirks.gd)"]
	# The rooms' switch is the one input the frozen copy lacks: old Adrenos draw none.
	if lite_uniforms != Array(full_uniforms).filter(func(u: Dictionary) -> bool: return u.name != "lived_in"):
		return ["lite building shader did not compile with the full shader's material inputs"]
	if not swapped or baked != arrays or not _glass_ids_match(baked):
		return ["curtain tags, UVs or normals changed through the saved scene and lite swap"]
	print("check_shader_ids: curtain tags 0–63 survived the city mesh, compressed scene and lite swap")
	return []


func _glass_ids_match(arrays: Array) -> bool:
	var tags: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if tags.size() != Kit.GlassProfiles.COUNT * 6:
		return false
	for i in tags.size():
		var tag := tags[i].x
		var scaled := fposmod(tag, 1.0) * 128.0
		var id := roundi(scaled)
		if int(tag) != int(Kit.M_GLASS) or scaled != float(id) or id != floori(positions[i].x / 2.0):
			return false
	return true


## The smooth varyings filled from UV2 that the code passes to int() (directly or a component).
func _offenders(code: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for m in _varying.search_all(code):
		if m.get_string(1).strip_edges() == "flat":
			continue
		var name := m.get_string(2)
		var fed := RegEx.create_from_string("\\b%s\\s*=\\s*UV2\\b" % name)
		var read := RegEx.create_from_string("\\bint\\s*\\(\\s*%s\\b" % name)
		if fed.search(code) != null and read.search(code) != null:
			out.append(name)
	return out
