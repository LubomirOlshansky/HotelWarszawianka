extends SceneTree
## Writes one small material for every shader the launch draws with, so that tools/bake_shaders.py can have
## Godot translate them at the export instead of on the player's phone (docs/changes/2026-12-31-ready-shaders.md).
##
## It starts the game as a player does (title and all), waits for the city and walks everything that is there:
## most of our materials are made in code, so Godot's own shader baker, which only looks into files, finds few
## of them. The shaders another phone draws the same things with (an old Adreno, the Blocks level, the view
## from behind the car) are added by gpu_quirks.gd's own functions, so one run serves every phone.
##
##   godot --headless --path game --script res://tools/shader_set.gd -- --nosave --title --prebuilt --set-out=DIR

const GpuQuirks := preload("res://scripts/gpu_quirks.gd")
const Tiers := preload("res://scripts/tiers.gd")
## Property types that change the shader a built-in material makes; its colours and pictures don't.
const MODES := [TYPE_BOOL, TYPE_INT]
const NO_MODE: Array[StringName] = [&"render_priority", &"resource_local_to_scene"]

var _out := ""
var _made := {}
var _visited := {}
var _failed := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--set-out="):
			_out = arg.trim_prefix("--set-out=")
	if _out.is_empty() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		push_error("shader_set: give a folder with --set-out=DIR")
		quit(1)
		return
	change_scene_to_file("res://main.tscn")


func _process(_delta: float) -> bool:
	var main := root.get_node_or_null("Main")
	if _out.is_empty() or main == null or not bool(main.get("_started")):
		return false
	_walk(root)
	_other_phones()
	print("shader_set: %d materials%s" % [_made.size(), "" if _failed == 0 else ", %d not written" % _failed])
	if _failed > 0 or _made.is_empty():
		quit(1)
	return true


func _walk(node: Node) -> void:
	for p in node.get_property_list():
		if p["type"] == TYPE_OBJECT and p["usage"] & PROPERTY_USAGE_STORAGE:
			_take(node.get(p["name"]))
	for child in node.get_children(true):
		_walk(child)


## The materials in `thing`: itself, a mesh's, a sky's, or what a script holds in reserve.
func _take(thing: Variant) -> void:
	if not (thing is Resource) or _visited.has(thing):
		return
	_visited[thing] = true
	if thing is ShaderMaterial:
		_keep_shader((thing as ShaderMaterial).shader)
	elif thing is Material:
		_keep_built_in(thing as Material)
	if thing is Material:
		_take((thing as Material).next_pass)
	elif thing is Mesh:
		for i in (thing as Mesh).get_surface_count():
			_take((thing as Mesh).surface_get_material(i))
	elif thing is MultiMesh:
		_take((thing as MultiMesh).mesh)
	elif thing is Environment:
		_take((thing as Environment).sky)
	elif thing is Sky:
		_take((thing as Sky).sky_material)


## The ground, houses and shop fronts of every kind of phone, from above and from behind the car.
func _other_phones() -> void:
	var blocks := Tiers.blocks
	for lite: bool in [false, true]:
		GpuQuirks.forced = lite
		GpuQuirks._lite = 1 if lite else 0
		for low: bool in [false, true]:
			Tiers.blocks = low
			_keep_shader(GpuQuirks.chain_front_shader())
			for shader: Shader in [GpuQuirks.building_shader(), GpuQuirks.ground_shader()]:
				_keep_shader(shader)
				if not low:  # Blocks draws both views with the same shaders (eye_view.gd prepare)
					_keep_shader(GpuQuirks.street_shader(shader))
	Tiers.blocks = blocks


func _keep_shader(shader: Shader) -> void:
	if shader == null or shader.code.is_empty():
		return
	var material := ShaderMaterial.new()
	material.shader = shader
	_save(material, "shader " + shader.code)


## A built-in material's shader comes from its switches alone, so a copy with the same ones makes the same.
func _keep_built_in(from: Material) -> void:
	var material := ClassDB.instantiate(from.get_class()) as Material
	var key := from.get_class()
	for p in from.get_property_list():
		if p["type"] in MODES and p["usage"] & PROPERTY_USAGE_STORAGE and StringName(p["name"]) not in NO_MODE:
			material.set(p["name"], from.get(p["name"]))
			key += " %s=%s" % [p["name"], from.get(p["name"])]
	_save(material, key)


func _save(material: Material, key: String) -> void:
	var id := key.sha1_text().left(16)
	if _made.has(id):
		return
	_made[id] = true
	if ResourceSaver.save(material, "%s/%s.tres" % [_out, id]) != OK:
		_failed += 1
