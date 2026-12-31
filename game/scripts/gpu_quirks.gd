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
## The Blocks level's (tiers.gd `blocks`), on any GPU.
const BLOCKS_BUILDING := "res://shaders/blocks/building.gdshader"
const BLOCKS_GROUND := "res://shaders/blocks/ground.gdshader"
const CHAIN_FRONT := "res://shaders/chain_front.gdshader"
const BLOCKS_FRONT_DEFINE := "#define BLOCKS_FRONT"
const Tiers := preload("res://scripts/tiers.gd")
const GROUND := "res://shaders/ground.gdshader"
const BUILDING_LITE_MODE := "render_mode cull_disabled, specular_disabled;"
## The rooms behind the city's windows (Ultra and Max, tiers.gd `lived_in`). building.gdshader holds the switch as
## the constant 0, so the driver drops the rooms' code: on the A56 it cost 0.7 to 2 ms at High even where no room was
## drawn (2026-12-23). The levels with rooms take a copy with the switch as an input; the others compile nothing new.
const ROOMS_OFF := "const float lived_in = 0.0;"
const ROOMS_ON := "uniform float lived_in = 0.0;"

static var forced := false   ## --lite-shaders: the lite copies on any GPU (Mac shots of the look)
static var _lite := -1
static var _rooms: Shader   ## the copy with the rooms
static var _blocks_front: Shader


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
static func apply_prebuilt_shaders(building: ShaderMaterial, ground: ShaderMaterial = null, fronts: ShaderMaterial = null) -> void:
	if fronts != null:
		fronts.shader = chain_front_shader()
	if Tiers.blocks:
		give_building(building)
		if ground != null:
			ground.shader = ground_shader()
		return
	if lite() and building.shader != null and building.shader.resource_path == BUILDING:
		give_building(building)
	if lite() and ground != null and ground.shader != null and ground.shader.resource_path == GROUND:
		ground.shader = ground_shader()


## The same tier shader for freshly built and packed storefronts and their carts.
static func chain_front_shader() -> Shader:
	var shader := load(CHAIN_FRONT) as Shader
	if not Tiers.blocks:
		return shader
	if _blocks_front == null:
		_blocks_front = Shader.new()
		_blocks_front.code = shader.code.replace(SPATIAL, SPATIAL + "\n" + BLOCKS_FRONT_DEFINE)
	return _blocks_front


## The ground's shader for this GPU.
static func ground_shader() -> Shader:
	return load(BLOCKS_GROUND if Tiers.blocks else (OLD_GROUND if lite() else GROUND)) as Shader


## The buildings' shader for this GPU, or its copy with the rooms (`rooms`); an old Adreno and Blocks draw none.
static func building_shader(rooms := false) -> Shader:
	if Tiers.blocks or lite() or not rooms:
		return load(BLOCKS_BUILDING if Tiers.blocks else (OLD_BUILDING if lite() else BUILDING)) as Shader
	if _rooms == null:
		_rooms = Shader.new()
		_rooms.code = rooms_code((load(BUILDING) as Shader).code)
	return _rooms


static func rooms_code(code: String) -> String:
	return code.replace(ROOMS_OFF, ROOMS_ON)


## Gives the city's walls the shader with or without the rooms, on the prebuilt city's material and when the level
## changes (tiers.gd apply_walls). `keep`: a step of Auto's in the middle of a drive leaves the rooms' copy in place
## (their switch is 0 then), because compiling another stops the picture. Any other shader (the solo looks) stays.
static func apply_rooms(material: ShaderMaterial, rooms: bool, keep := false) -> void:
	if Tiers.blocks or lite() or material.shader == null:
		return
	var now: Shader = _street_of.get(material.shader, material.shader)
	var has := now == _rooms and _rooms != null
	if has == rooms or (has and keep) or not (has or now.resource_path == BUILDING):
		return
	material.shader = building_shader(rooms)  # behind the car too: that view's copy of it isn't compiled


## `shader` (the ground's or the buildings', either GPU's) for the camera behind the car: without the see-through
## holes, the ghost and the tunnel's cut, which that view never opens but every pixel of the city paid for.
## `solid` (a test): without the landmarks' openings either, so nothing in it discards.
static func street_shader(shader: Shader, solid := false) -> Shader:
	# The copy with the rooms has no path.
	var key := (shader.resource_path if shader.resource_path != "" else str(shader.get_instance_id())) + ("+" if solid else "")
	if not _street.has(key):
		var made := Shader.new()
		made.code = shader.code.replace(SPATIAL, SPATIAL + "\n#define STREET_LENS" + ("\n#define STREET_LENS_SOLID" if solid else ""))
		_street[key] = made
		_street_of[made] = shader
	return _street[key]


const SPATIAL := "shader_type spatial;"
static var _street := {}
static var _street_of := {}   ## a street copy -> the shader it was made from


## Gives `material` the buildings' shader for this GPU, and the old copy its house rows: that one takes
## them as uniforms, because the driver draws nothing when a pixel indexes a const table (2026-12-24).
static func give_building(material: ShaderMaterial, rooms := false) -> void:
	material.shader = building_shader(rooms)
	if lite() and not Tiers.blocks:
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
