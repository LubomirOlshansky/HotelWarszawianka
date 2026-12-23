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
static var _buildings := {}   ## the made copies: Vector2i(lite, Walls) -> Shader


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


## The buildings' shader for this GPU and level: building.gdshader, or a copy made once from the same
## code, so they never drift apart: lite (old Adreno), without a level's unused switches (Walls), or both.
static func building_shader(walls := Walls.FULL) -> Shader:
	# TEST ONLY (A56 cost of the rooms, 23 Dec): --walls-test=N draws the city with shaders/walls_test/wN.
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--walls-test="):
			print("walls test: ", arg)
			return load("res://shaders/walls_test/w%s.gdshader" % arg.get_slice("=", 1))
	var full := load(BUILDING) as Shader
	if not lite() and walls == Walls.FULL:
		return full
	var key := Vector2i(int(lite()), walls)
	if not _buildings.has(key):
		var code := lite_code(full.code) if lite() else full.code
		var made := Shader.new()
		made.code = walls_code(code, walls)
		_buildings[key] = made
	return _buildings[key]


## Give the city's walls their shader for the level, at launch, on the prebuilt city's baked material
## and when the level changes (main.gd). A material with another shader (the solo looks) is left alone.
static func apply_building_shader(material: ShaderMaterial, walls := Walls.FULL) -> void:
	if material == null or material.shader == null:
		return
	if material.shader.resource_path != BUILDING and not material.shader.resource_path.contains("walls_test") and not _buildings.values().has(material.shader):
		return
	var want := building_shader(walls)
	if material.shader != want:
		material.shader = want


## The unused switches as constants. The lite copy has no glass_mode left to replace.
static func walls_code(code: String, walls: Walls) -> String:
	var lines: Dictionary = {} if walls == Walls.FULL else BUILDING_NO_ROOMS if walls == Walls.NO_ROOMS else BUILDING_PLAIN
	for line: String in lines:
		code = code.replace(line, lines[line])
	return code


## Keep the lite render mode and strip the full-only glass blocks before shader compilation.
static func lite_code(code: String) -> String:
	if not code.contains(BUILDING_MODE):
		push_error("gpu_quirks: no \"%s\" in %s" % [BUILDING_MODE, BUILDING])
		return code
	var full_glass := RegEx.create_from_string("(?ms)^#ifndef BUILDING_LITE\\n.*?^#endif\\n")
	return full_glass.sub(code.replace(BUILDING_MODE, BUILDING_LITE_MODE), "", true)
