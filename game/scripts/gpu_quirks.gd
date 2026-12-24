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
## building is build 21's: 7c27f613's drew with link errors and houses missing (2026-12-24).
const OLD_GROUND := "res://shaders/old_adreno/ground.gdshader"
const OLD_BUILDING := "res://shaders/old_adreno/building.gdshader"
const GROUND := "res://shaders/ground.gdshader"
const BUILDING_LITE_MODE := "render_mode cull_disabled, specular_disabled;"

static var forced := false   ## --lite-shaders: the lite copies on any GPU (Mac shots of the look)
static var _lite := -1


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
	if HouseCycle.seconds > 0.0:
		HouseCycle.start((Engine.get_main_loop() as SceneTree).root, building)
	if lite() and building.shader != null and building.shader.resource_path == BUILDING:
		building.shader = building_shader()
	if lite() and ground != null and ground.shader != null and ground.shader.resource_path == GROUND:
		ground.shader = ground_shader()


## The ground's shader for this GPU.
static func ground_shader() -> Shader:
	return load(OLD_GROUND if lite() else GROUND) as Shader


## The buildings' shader for this GPU.
static func building_shader() -> Shader:
	return load(OLD_BUILDING if lite() else BUILDING) as Shader


## Today's building.gdshader as a lite copy: not drawn while OLD_BUILDING is, but kept within the budget
## by check_shader_budget.gd, so an old Adreno can move to it once its driver links it again.
## Keep the lite render mode and strip the full-only blocks before shader compilation.
static func lite_code(code: String) -> String:
	if not code.contains(BUILDING_MODE):
		push_error("gpu_quirks: no \"%s\" in %s" % [BUILDING_MODE, BUILDING])
		return code
	var full_only := RegEx.create_from_string("(?ms)^#ifndef BUILDING_LITE\\n.*?^#endif\\n")
	return full_only.sub(code.replace(BUILDING_MODE, BUILDING_LITE_MODE + "\n#define BUILDING_LITE"), "", true)
