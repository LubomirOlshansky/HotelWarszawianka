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
const POST := "res://shaders/post.gdshader"
const POST_TYPE := "shader_type spatial;"

static var forced := false   ## --lite-shaders: the lite copies on any GPU (Mac shots of the look)
static var _lite := -1
static var _building: Shader
static var _post: Shader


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


## The buildings' shader for this GPU: building.gdshader, or its lite copy (made once from the
## same code, so the two never drift apart).
## The prebuilt city's baked material keeps its surfaces; only its shader follows the adapter
## (the lite copy on the GPUs that need it). main.gd calls this when it opens the streamed city.
static func apply_prebuilt_building_shader(material: ShaderMaterial) -> void:
	if lite() and material.shader != null and material.shader.resource_path == BUILDING:
		material.shader = building_shader()


static func building_shader() -> Shader:
	var full := load(BUILDING) as Shader
	if not lite():
		return full
	if _building == null:
		_building = Shader.new()
		_building.code = lite_code(full.code)
	return _building


## The full-screen pass for this GPU: post.gdshader, or on an old Adreno its copy compiled with POST_LITE
## (the DEV looks, the mirror's refinement and lens variant left out), a smaller pipeline for the driver.
static func post_shader() -> Shader:
	var full := load(POST) as Shader
	if not lite():
		return full
	if _post == null:
		_post = Shader.new()
		_post.code = post_lite_code(full.code)
	return _post


static func post_lite_code(code: String) -> String:
	return code.replace(POST_TYPE, POST_TYPE + "\n#define POST_LITE")


## Keep the lite render mode and strip the full-only glass blocks before shader compilation.
static func lite_code(code: String) -> String:
	if not code.contains(BUILDING_MODE):
		push_error("gpu_quirks: no \"%s\" in %s" % [BUILDING_MODE, BUILDING])
		return code
	var full_glass := RegEx.create_from_string("(?ms)^#ifndef BUILDING_LITE\\n.*?^#endif\\n")
	return full_glass.sub(code.replace(BUILDING_MODE, BUILDING_LITE_MODE), "", true)
