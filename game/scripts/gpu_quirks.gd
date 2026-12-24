class_name GpuQuirks
## Workarounds for one GPU family's driver, decided once from the adapter's name.
##
## Adreno 6xx (the Nothing Phone 1's 642L, Vulkan driver 1.1.128 of 2024): the driver fails to link
## a pipeline ("Failed to link shaders", VkResult -13) once the fragment stage's control flow grows
## past a limit (each branch, short-circuit && / ||, function call and early return counts, Godot's
## own lighting code included), and the mesh then doesn't draw at all: on main b3297b1e the ground,
## roads and buildings were missing. common.gdshaderinc (macros) and the all()/any() conditions
## bring ground.gdshader under it everywhere; building.gdshader is still over, so on these GPUs it
## runs as a "lite" copy: Godot's specular lobe off (the walls are rough, roughness 0.95, so it is
## barely seen), which frees enough of the budget. Every other GPU keeps the shader as it is.
## tools/check_shader_budget.gd keeps both under the limit (docs/archive/DEVELOPMENT-full.md,
## "Adreno 6xx shader budget").

const BUILDING := "res://shaders/building.gdshader"
## The line the lite copy changes (building.gdshader's first render_mode); the check asserts it.
const BUILDING_MODE := "render_mode cull_disabled;"
## What an old Adreno draws the city with: copies of the last versions its driver links (2026-12-23: after
## #1904 the ground and after #1966 the lite building failed on the Nothing Phone 1, each by itself). The
## building is build 21's: 7c27f613's drew with link errors and houses missing (2026-12-24). Its number
## tables come as uniforms (`give_building`): indexed const tables link there and draw no house.
const OLD_GROUND := "res://shaders/old_adreno/ground.gdshader"
const OLD_BUILDING := "res://shaders/old_adreno/building.gdshader"
const GROUND := "res://shaders/ground.gdshader"
const BUILDING_LITE_MODE := "render_mode cull_disabled, specular_disabled;"
## The copies for levels that don't use a switch (A56 at Low, 2026-12-23: the rooms' code cost about
## 0.7 ms of GPU with the rooms switched off): the switch becomes the constant it would have been set
## to, so the driver drops the code behind it. Same picture. tiers.gd `walls` picks one by level.
enum Walls { FULL, NO_ROOMS, PLAIN }
const BUILDING_NO_ROOMS := {"uniform float lived_in = 0.0;": "const float lived_in = 0.0;"}
const BUILDING_PLAIN := {
	"uniform float lived_in = 0.0;": "const float lived_in = 0.0;",
	"global uniform int glass_mode;": "const int glass_mode = 0;",
	"uniform float clutter = 1.0;": "const float clutter = 0.0;",
}

static var forced := false   ## --lite-shaders: the lite copies on any GPU (Mac shots of the look)
static var _lite := -1
static var _buildings := {}   ## the made copies: Walls -> Shader


## Whether this GPU needs the lite shaders: an Adreno numbered below 700 (5xx and 6xx share the
## compiler generation), or `forced`.
static func lite() -> bool:
	if forced:
		return true
	if _lite < 0:
		_lite = 1 if is_old_adreno(RenderingServer.get_video_adapter_name()) else 0
	return _lite == 1


## W4 of the walls look (docs/design/walls-true-to-life.md 9): whether this GPU draws the light
## fences as panels (panel.gdshader) when the barrier look is `panels`. Not on the GPUs that take
## the lite shaders (or with --lite-shaders): nobody has seen panel.gdshader link on an Adreno 6xx
## yet, and a pipeline that fails to link draws nothing, so there the builder draws those fences
## typed (city_barriers.gd rail_lite_along): panels are never the only way a fence is drawn. This
## is read where a city is built (the runtime path); a prebuilt city is the look it was baked in.
static func panels() -> bool:
	return not lite()


## "Adreno (TM) 642L" and the like, model 300 to 699, in any case (quality audit 2026-12-04: a
## lower-case "adreno (tm) 642l" missed this and the lite shaders).
static func is_old_adreno(adapter: String) -> bool:
	var m := RegEx.create_from_string("(?i)adreno[^0-9]*([0-9])[0-9][0-9]").search(adapter)
	return m != null and int(m.get_string(1)) < 7


## The prebuilt city's baked materials keep their surfaces; only their shaders follow the adapter
## (the old copies on the GPUs that need them). main.gd calls this when it opens the streamed city.
static func apply_prebuilt_shaders(building: ShaderMaterial, ground: ShaderMaterial = null) -> void:
	if lite() and building.shader != null and building.shader.resource_path == BUILDING:
		give_building(building)
	if lite() and ground != null and ground.shader != null and ground.shader.resource_path == GROUND:
		ground.shader = ground_shader()


## The ground's shader for this GPU.
static func ground_shader() -> Shader:
	return load(OLD_GROUND if lite() else GROUND) as Shader


## The buildings' shader for this GPU and level: the frozen copy on an old Adreno, whatever the level, and
## elsewhere building.gdshader or a copy made once from the same code without a level's unused switches.
static func building_shader(walls := Walls.FULL) -> Shader:
	if lite():
		return load(OLD_BUILDING) as Shader
	var full := load(BUILDING) as Shader
	if walls == Walls.FULL:
		return full
	if not _buildings.has(walls):
		var made := Shader.new()
		made.code = walls_code(full.code, walls)
		_buildings[walls] = made
	return _buildings[walls]


## Give the city's walls their shader for the level, on the prebuilt city's baked material and when the
## level changes (tiers.gd apply_walls). A material with another shader (the solo looks) is left alone.
static func apply_building_shader(material: ShaderMaterial, walls := Walls.FULL) -> void:
	if material == null or material.shader == null:
		return
	if material.shader.resource_path not in [BUILDING, OLD_BUILDING] and not _buildings.values().has(material.shader):
		return
	if material.shader != building_shader(walls):
		give_building(material, walls)


## The unused switches as constants.
static func walls_code(code: String, walls: Walls) -> String:
	var lines: Dictionary = {} if walls == Walls.FULL else BUILDING_NO_ROOMS if walls == Walls.NO_ROOMS else BUILDING_PLAIN
	for line: String in lines:
		code = code.replace(line, lines[line])
	return code


## Gives `material` the buildings' shader for this GPU, and the old copy its house rows: that one takes
## them as uniforms, because the driver draws nothing when a pixel indexes a const table (2026-12-24).
static func give_building(material: ShaderMaterial, walls := Walls.FULL) -> void:
	material.shader = building_shader(walls)
	if lite():
		var rows := house_rows((load(BUILDING) as Shader).code)
		for table: String in rows:
			material.set_shader_parameter(table, rows[table])


## The HOUSE_* tables written in `code` (tools/house_zones.py writes them to building.gdshader): name -> rows.
static func house_rows(code: String) -> Dictionary:
	var out := {}
	var line := RegEx.create_from_string("(?m)^const vec4 (HOUSE_[A-Z]+)\\[\\d+\\] = vec4\\[\\d+\\]\\((.*)\\);")
	var row := RegEx.create_from_string("vec4\\(([^)]*)\\)")
	for table in line.search_all(code):
		var rows := PackedVector4Array()
		for found in row.search_all(table.get_string(2)):
			var n := found.get_string(1).split_floats(",")
			rows.append(Vector4(n[0], n[1], n[2], n[3]))
		out[table.get_string(1)] = rows
	if out.is_empty():
		push_error("gpu_quirks: no HOUSE_* tables in %s" % BUILDING)
	return out


## Today's building.gdshader as a lite copy: not drawn while OLD_BUILDING is, but kept within the budget
## by check_shader_budget.gd, so an old Adreno can move to it once its driver links it again.
## Keep the lite render mode and strip the full-only blocks before shader compilation.
static func lite_code(code: String) -> String:
	if not code.contains(BUILDING_MODE):
		push_error("gpu_quirks: no \"%s\" in %s" % [BUILDING_MODE, BUILDING])
		return code
	var full_only := RegEx.create_from_string("(?ms)^#ifndef BUILDING_LITE\\n.*?^#endif\\n")
	return full_only.sub(code.replace(BUILDING_MODE, BUILDING_LITE_MODE + "\n#define BUILDING_LITE"), "", true)
