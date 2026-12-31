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
	fails.append_array(_check_ground_lift())
	fails.append_array(_check_glass_transport())
	if not fails.is_empty():
		for line in fails:
			print("check_shader_ids: " + line)
		print("check_shader_ids: FAIL (%d)" % fails.size())
		quit(1)
		return
	print("check_shader_ids: OK (%d shaders)" % n)
	quit(0)


## The old Adreno's and Blocks' ground lift one layer over another as the city's own does: with a lift of their own the
## road was drawn over the wheels behind the car on those phones alone (2026-12-26).
func _check_ground_lift() -> PackedStringArray:
	var lines := {}
	for f: String in ["ground.gdshader", "old_adreno/ground.gdshader", "blocks/ground.gdshader"]:
		var lift := ""
		for line in FileAccess.get_file_as_string(DIR + f).split("\n"):
			if line.contains("POSITION.z *=") or line.contains("const float LENS_LIFT"):
				lift += line.strip_edges()
		lines[lift] = f
	return [] if lines.size() == 1 and not lines.has("") else PackedStringArray(["the three ground shaders lift their layers differently under a lens: %s" % [lines.values()]])


func _check_glass_transport() -> PackedStringArray:
	var code := FileAccess.get_file_as_string(GpuQuirks.BUILDING)
	if not code.contains("varying flat float style_x;") or not code.contains("style_x = UV2.x;") \
			or not code.contains("float scaled = fract(style_x) * 128.0;") or not code.contains("int id = int(round(scaled));") \
			or not code.contains("id > 0, id < GLASS_PROFILE_COUNT, scaled == float(id)"):
		return ["building.gdshader: glass tags must decode from flat UV2.x in the valid ID range"]
	# The modelled homes' rooms (M_PANE, Smolna 10) show on every level: the city's switch
	# (gpu_quirks.gd ROOMS_OFF) must not take them away.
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
	loaded.free()
	# The copy with the rooms compiles, with their switch as its one more input. The view behind the car has its own
	# copy of each; a level change finds its way back from it, and Auto's steps in a drive compile nothing.
	var plain := material.shader
	var steps: Array = [[true, false, true], [false, true, true], [false, false, false]]  # rooms, keep, rooms' copy then
	for behind in [false, true]:
		for step: Array in steps:
			if behind and not "#define STREET_LENS" in material.shader.code:
				material.shader = GpuQuirks.street_shader(material.shader)
			var before := material.shader
			GpuQuirks.apply_rooms(material, step[0], step[1])
			var want := GpuQuirks.building_shader(step[2])
			if material.shader != want and not (step[1] and material.shader == before):
				return ["a level change left the walls the wrong shader (gpu_quirks.gd apply_rooms %s, behind %s)" % [step, behind]]
			if step[0]:
				var names := material.shader.get_shader_uniform_list().map(func(u: Dictionary) -> String: return u.name)
				names.erase("lived_in")
				if names != full_uniforms.map(func(u: Dictionary) -> String: return u.name) or material.shader == plain:
					return ["the building shader's copy with the rooms did not compile with the shader's own inputs"]
	if GpuQuirks.street_shader(GpuQuirks.building_shader(true)) == GpuQuirks.street_shader(plain):
		return ["the view behind the car draws the levels with and without rooms with one shader (gpu_quirks.gd street_shader)"]
	if not old_paths or ground_uniforms.is_empty() or ground.shader.get_shader_uniform_list() != ground_uniforms:
		return ["an old Adreno must draw shaders/old_adreno's ground and building, with today's material inputs (gpu_quirks.gd)"]
	if lite_uniforms != Array(full_uniforms):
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
