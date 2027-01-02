extends SceneTree
## Builds the city once, sector by sector (loop 3c), so the exported game streams it instead of
## generating every mesh on the phone:
##   map/sectors/s_<i>_<j>.scn   each 512 m sector in full detail (map_builder.gd build_sector)
##   map/proxies.scn             one low-detail mesh per sector (sector_proxies.gd)
##   map/index.res               the global index: the map node with its heights, decks, tunnels,
##                               water test, roof and picking grids, kerbs, the game's data
##   map/shared/*.res            the materials, textures and meshes every sector shares (saved
##                               once; the sector scenes refer to them by path)
## Reads map/index.json and map/sectors/<i>_<j>.json (tools/bake_sectors.py), and checks the
## landmark sites found from the index's `site_parts` against the whole map's (centrum.json).
## Run with a real renderer (not --headless, which drops MultiMesh and texture data):
##   godot --path game --resolution 320x180 --script res://tools/bake_city.gd --quit-after 36000 -- --nosave [--barriers=typed|panels]
## (W2 of the walls look: the barriers in that look; by default the palette's barrier_look, panels
## since the switch-on of 2026-12-05 (`--barriers=classic` bakes the drawing before it).
## W4: under panels each sector's light fences are its `Panels` MultiMesh, saved as one of its
## pieces; the line prints each sector's panel pieces and the end their total.)
## Loop 3d-1: everything it writes is derived and not committed (tools/setup_map.sh makes it on a
## fresh clone). It ends by writing map/sectors/city.stamp: the split's digest (sectors/split.stamp)
## and the SHA-256 of every input in CITY_INPUTS, so tools/check_map_data.py tells stale prebuilt
## sectors by content, not by file times.

const MapBuilder := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Proxies := preload("res://scripts/sector_proxies.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const BarrierRules := preload("res://scripts/barrier_rules.gd")
const FenceAnswers := preload("res://scripts/fence_answers.gd")
const Solidity := preload("res://scripts/solidity.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const CityPack := preload("res://tools/city_pack.gd")
const SHARED := "res://map/shared/"
## index.json keys used by the builder. The FurnitureDressing Place still reads
## furniture_signs, furniture_payloads and furniture_kinds from the exported index.
const BUILDER_ONLY := ["site_parts", "kerbs", "medians", "islands", "shore", "fills", "aprons", "lod2_cuts",
		"lod2_open", "towers", "garages", "dips", "lot_entries"]

## Loop 3d-1: what the prebuilt sectors are built from besides the split (index.json and the
## sector files, covered by split.stamp's digest): the baked maps and the scripts the builder
## runs. The tangent pass records the shader sources it inspects in the stamp separately.
## tools/check_map_data.py CITY_INPUTS is the same list, in the same order (--inputs checks both).
const CITY_INPUTS := ["map/lod2.bin", "map/terrain.json", "map/ao.bin", "map/grounds.bin", "map/lots.json", "map/lights.bin", "map/water.bin",
		"scripts/map_builder.gd", "scripts/tram_look.gd", "scripts/tram_beds.gd", "data/tram_beds.json", "scripts/street_trees.gd", "scripts/road_posts.gd", "scripts/tree_room.gd", "scripts/prop_room.gd", "data/street_plates.json", "scripts/ground_kit.gd", "scripts/shop_dress.gd", "data/shopfronts.json", "data/tree_room.json", "data/places/nowy_swiat_street.json", "data/stand_sites.json", "data/street_details.json", "data/street_bollards.json", "data/powisle_bollards.json", "scripts/furniture_models.gd", "data/street_furniture.json", "scripts/furniture_dressing.gd", "scripts/chunked_surface.gd", "scripts/neon_signs.gd", "scripts/landmarks.gd",
		"scripts/sector_proxies.gd", "scripts/models.gd", "scripts/light_people.gd", "scripts/ogorek.gd", "scripts/fleet_looks.gd", "scripts/lorry_model.gd", "scripts/roof_loads.gd", "scripts/pixel_font.gd", "scripts/fine_parts.gd", "scripts/index_pack.gd",
		"scripts/city_maps.gd", "tools/bake_city.gd", "tools/city_pack.gd", "data/courts.json", "scripts/solidity.gd", "data/object_palette.json",
		"scripts/city_barriers.gd", "scripts/barrier_rules.gd", "scripts/facade_kit.gd", "scripts/mlotek_lights.gd", "scripts/panel_rule.gd", "scripts/barrier_cull.gd", "scripts/house_types.gd", "scripts/house_entrances.gd", "scripts/blank_walls.gd", "scripts/blank_wall_murals.gd", "data/blank_walls.json", "data/venue_signs.json", "scripts/house_relief.gd", "scripts/facade_sections.gd", "scripts/block_fit.gd", "scripts/block_city.gd", "scripts/tiers.gd",
		"scripts/fence_answers.gd", "data/fence_answers.json",
		"data/house_types.json", "scripts/glass_profiles.gd", "data/glass_profiles.json",
		# 2026-12-01: the scripts the bake reaches that the list missed, and the data files they
		# read (tools/check_map_data.py --inputs fails when another one is missing).
		"scripts/edge_roadworks.gd", "scripts/first_scene.gd", "scripts/fountain_jets.gd", "scripts/palace_basins.gd", "scripts/gpu_quirks.gd", "scripts/instance_buffers.gd",
		"scripts/access.gd", "scripts/gamepad.gd", "scripts/haptics.gd",
		"scripts/lang.gd", "scripts/load_yield.gd", "scripts/map_edge.gd", "scripts/night_look.gd",
		"scripts/old_town_roofs.gd", "scripts/osm_roofs.gd", "scripts/place.gd", "scripts/powisle_houses.gd",
		"scripts/props.gd", "scripts/rail_cut.gd", "scripts/rail_yard.gd", "scripts/ratusz_hub.gd",
		"scripts/roof_dress.gd", "scripts/sector_streamer.gd", "scripts/small_buildings.gd", "scripts/spire_motion.gd",
		"scripts/station_lines.gd", "scripts/tamka.gd", "scripts/tarasy_screen.gd", "scripts/tenement_trim.gd",
		"scripts/trains.gd", "scripts/wall_marks.gd", "data/eastern_wall_shops.json", "data/photo_fronts.json",
		"data/ground_poc.json", "data/ground_classes.json", "data/pkin_grounds.json", "data/road_objects.json", "data/wall_marks.json",
		# 2026-12-20 (chain-shops PR 1): the chain stores' fronts, built with the street
		"scripts/front_kit.gd", "scripts/chain_catalogue.gd", "data/chains.json", "data/chain_stores.json", "data/fuel_stations.json", "data/street_benches.json", "data/street_cars.json",
		"data/shopfronts.json", "data/stand_sites.json", "scripts/ground_kit.gd", "scripts/shop_dress.gd", "scripts/ordinary_shop_dress.gd", "scripts/street_ads.gd", "data/street_ads.json",
		"scripts/street_rows.gd", "scripts/street_row_meta.gd", "data/kebab_stands.json"]
## TD-10 (2026-11-15): and every file of landmarks.gd's base chain (`scripts/landmarks/*.gd`, by name).
const CITY_INPUT_DIRS := ["scripts/landmarks", "data/street_fronts", "data/street_blocks", "data/street_rows"]


## Set at the end of _bake: a script error (a builder that doesn't compile) ends _bake early
## with its default return value, 0, which reads as OK; without this the bake reported OK in
## 49 ms having written nothing (found merging loop 3c).
var _finished := false
var _tangent_shaders := {}
const SHADER_VARIANTS := ["old_adreno", "blocks"]


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	# W2 of the walls look: `-- --barriers=classic|typed` bakes the barriers in that look over the
	# palette's barrier_look; the look baked goes into map/sectors/city.stamp.
	var args := OS.get_cmdline_user_args()
	Solidity.barrier_look_from(args)
	for arg: String in args:
		if arg.begins_with(FenceAnswers.FLAG):
			FenceAnswers.set_override(arg.trim_prefix(FenceAnswers.FLAG))
	CityBarriers.fence_v2 = "--fence-v2" in args
	print("bake_city: barriers %s" % Solidity.barrier_look())
	var err := _bake()
	if err == OK and not _finished:
		push_error("bake_city: the bake stopped on a script error (see above); nothing complete was written")
		err = FAILED
	print("bake_city: %s in %d ms" % [error_string(err), Time.get_ticks_msec() - t0])
	quit(0 if err == OK else 1)


func _bake() -> Error:
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	if not index is Dictionary:
		push_error("bake_city: no map/index.json: run tools/bake_sectors.py first")
		return ERR_FILE_NOT_FOUND
	if CityBarriers.fence_v2 and int((index.get("barrier_tiers", {}) as Dictionary).get("rules", 0)) != BarrierRules.VERSION:
		push_error("bake_city: split has an old fence rule version; run tools/barrier_tiers.py and tools/bake_sectors.py")
		return ERR_INVALID_DATA
	var building_mat := ShaderMaterial.new()
	building_mat.shader = load("res://shaders/building.gdshader")
	var flat_mat := ShaderMaterial.new()
	flat_mat.shader = load("res://shaders/ground.gdshader")
	var map: Node3D = MapBuilder.new()
	map.name = "City"
	map.setup_streamed(index, building_mat, flat_mat)
	if not _same_sites(map):
		map.free()
		return ERR_INVALID_DATA
	# A failed or interrupted bake must leave no stamp for partially replaced files.
	const STAMP := "res://map/sectors/city.stamp"
	if FileAccess.file_exists(STAMP):
		var remove_err := DirAccess.remove_absolute(STAMP)
		if remove_err != OK:
			map.free()
			return remove_err
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SHARED))
	var err := _save_shared(map)
	if err != OK:
		map.free()
		return err
	for f in DirAccess.get_files_at("res://map/sectors/"):
		if f.ends_with(".scn"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("res://map/sectors/" + f))
	for d in DirAccess.get_directories_at("res://map/sectors/"):
		if d.begins_with("s_"):
			_remove_dir("res://map/sectors/" + d)
	var keys: Array[Vector2i] = []
	for k: Array in index["sectors"]["keys"]:
		keys.append(Vector2i(int(k[0]), int(k[1])))
	var total := 0
	var panel_total := 0
	# PR-E (sector weight ratchet): the numbers of each sector's line below, also as
	# map/sectors/weights.json for tools/check_sector_weight.py (derived, cached with the sectors).
	# The byte counts are from ResourceSaver's 4 KiB blocks, before the final packing pass.
	var weights := {}
	# The loading fix: the sectors' builds note each roof-grid cell's roof and wall colours, for the
	# proxies (sector_proxies.gd); the grids aren't saved.
	map.proxy_colours = true
	for key in keys:
		var t := Time.get_ticks_msec()
		var root: Node3D = map.build_sector(key)
		_own(root, root)
		# The city objects plan, step 1: the colliders go into the scene one body per solid class,
		# `Solid_<class>` with its "solid" meta, saved with the scene (game/tools/check_solids.gd
		# compares them with the runtime build).
		for body in root.find_children("*", "StaticBody3D", true, false):
			if not body.has_meta(&"solid"):
				push_error("bake_city: %s: collider body %s has no solid class" % [MapBuilder.sector_name(key), body.name])
				root.free()
				map.free()
				return FAILED
		var pieces := _save_pieces(root, key, map.building_material)
		if pieces < 0:
			root.free()
			map.free()
			return FAILED
		map.sector_pieces[key] = pieces
		var packed := PackedScene.new()
		err = packed.pack(root)
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if err == OK:
			err = ResourceSaver.save(packed, path, ResourceSaver.FLAG_COMPRESS)
		var size := FileAccess.get_file_as_bytes(path).size() if err == OK else 0
		size += _dir_bytes("res://map/sectors/%s/" % MapBuilder.sector_name(key))
		total += size
		var panel_node := root.get_node_or_null("Panels")
		var panel_n := int(panel_node.get_meta(&"panel_pieces", 0)) if panel_node != null else 0
		panel_total += panel_n
		weights[MapBuilder.sector_name(key)] = {"nodes": _count(root), "pieces": pieces, "bytes": size}
		print("  %s: %d nodes, %d pieces, %.2f MB, %d ms%s" % [path.get_file(), _count(root), pieces, size / 1048576.0,
				Time.get_ticks_msec() - t, ", %d panel pieces" % panel_n if panel_n > 0 else ""])
		root.free()
		if err != OK:
			push_error("bake_city: %s: %s" % [path, error_string(err)])
			map.free()
			return err
	map.measure_sectors()
	var proxies := Proxies.build_all(map, keys)
	_own(proxies, proxies)
	_strip_city_tangents(proxies, _tangent_shaders)
	var packed_proxies := PackedScene.new()
	err = packed_proxies.pack(proxies)
	if err == OK:
		err = ResourceSaver.save(packed_proxies, "res://map/proxies.scn", ResourceSaver.FLAG_COMPRESS)
	var proxy_tris := 0
	for c in proxies.get_children():
		var m := (c as MeshInstance3D).mesh
		if m.get_surface_count() > 0:  # loop 3d-2a: a sector with nothing to show has an empty proxy
			proxy_tris = maxi(proxy_tris, m.surface_get_array_index_len(0) / 3)
	proxies.free()
	if err != OK:
		map.free()
		return err
	# The exported game keeps only the game's part of the index: what the builder alone reads (its
	# derived grids are in the map node by now) stays in index.json for the runtime path.
	var game_data: Dictionary = map.index_data.duplicate()
	# The rooftop clubs' crowds (crowds.gd, landmarks level26_plan and spektrum_plan) read their
	# towers' parts in the game too: those few stay, as `plan_parts`.
	game_data["plan_parts"] = Landmarks.plan_parts(game_data)
	for k in BUILDER_ONLY:
		game_data.erase(k)
	# The memory loop: saved with its coordinates packed (scripts/index_pack.gd).
	IndexPack.pack(game_data)
	map.index_data = game_data
	_own(map, map)
	var packed_index := PackedScene.new()
	err = packed_index.pack(map)
	if err == OK:
		err = ResourceSaver.save(packed_index, "res://map/index.res", ResourceSaver.FLAG_COMPRESS)
	if err == OK and not _same_heights(map):
		err = FAILED
	map.free()
	print("bake_city: %d sector scenes %.1f MB, index.res %.1f MB, proxies.scn %.2f MB (at most %d triangles a sector)" % [
			keys.size(), total / 1048576.0, FileAccess.get_file_as_bytes("res://map/index.res").size() / 1048576.0,
			FileAccess.get_file_as_bytes("res://map/proxies.scn").size() / 1048576.0, proxy_tris])
	if panel_total > 0:
		print("bake_city: %d panel pieces in the sectors (barriers %s)" % [panel_total, Solidity.barrier_look()])
	if err == OK:
		err = _write_weights(weights)
	if err == OK:
		err = CityPack.pack_files(CityPack.city_files())
	if err == OK:
		err = _write_stamp()
	_finished = true
	return err


## Loop 3d-2b: the sector's own meshes, MultiMeshes and collider patches (not the shared ones
## under map/shared/) saved one per file, map/sectors/s_<i>_<j>/<n>.res, the scene referring to them by path: the
## streamer's worker loads them one a frame (sector_streamer.gd _make), so the renderer makes
## their GPU buffers and the physics server their shapes a piece a frame instead of all of them
## in the frame the sector's load ends (BACKLOG "From loop G0+": 25-65 ms on the iPhone 11, one
## frame per load; on the Mac the collider, built on the main thread, was most of it). The number
## saved, or -1 on an error. The houses' meshes are saved a second time as blocks, for the Blocks level
## (block_city.gd); the scene doesn't refer to those.
func _save_pieces(root: Node3D, key: Vector2i, building: Material) -> int:
	_strip_city_tangents(root, _tangent_shaders)
	var dir := "res://map/sectors/%s/" % MapBuilder.sector_name(key)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var n := 0
	for node in root.find_children("*", "", true, false):
		var res: Resource = null
		if node is MeshInstance3D:
			res = (node as MeshInstance3D).mesh
		elif node is MultiMeshInstance3D:
			res = (node as MultiMeshInstance3D).multimesh
		elif node is CollisionShape3D:
			res = (node as CollisionShape3D).shape  # the collider's patches (map_builder.gd COLLIDER_CHUNK)
		if res == null or res.resource_path != "":
			continue  # shared (map/shared/) or saved already
		# The temporary OLD comparison is an optional asset, outside the normal piece gate.
		# Keep it off the scene's dependency list so default phone startup allocates no OLD mesh.
		if node.is_in_group(MapBuilder.TRAM_LOOK_OLD):
			var optional := dir + String(node.name) + ".res"
			var save_err := ResourceSaver.save(res, optional, ResourceSaver.FLAG_COMPRESS)
			if save_err != OK:
				push_error("bake_city: %s: %s" % [optional, error_string(save_err)])
				return -1
			node.set_meta(MapBuilder.TRAM_LOOK_MESH, optional)
			(node as MeshInstance3D).mesh = null
			continue
		var path := dir + "%d.res" % n
		var err := ResourceSaver.save(res, path, ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("bake_city: %s: %s" % [path, error_string(err)])
			return -1
		res.take_over_path(path)
		if node is MeshInstance3D and BlockCity.is_building(node as MeshInstance3D, building):
			var blocks := BlockCity.pack(res as Mesh)
			if blocks != null:
				err = ResourceSaver.save(blocks, BlockCity.piece_path(path), ResourceSaver.FLAG_COMPRESS)
				if err != OK:
					push_error("bake_city: %s: %s" % [BlockCity.piece_path(path), error_string(err)])
					return -1
		n += 1
	return n


## Collect all draws of each city-owned mesh before changing it. A mesh can be used by
## several nodes with different overrides, including as the mesh inside a MultiMesh.
static func mesh_tangent_uses(root: Node3D, shaders: Dictionary = {}) -> Dictionary:
	var uses := {}
	for node in root.find_children("*", "GeometryInstance3D", true, false):
		var geometry := node as GeometryInstance3D
		var mesh: ArrayMesh
		if geometry is MeshInstance3D:
			mesh = geometry.mesh as ArrayMesh
		elif geometry is MultiMeshInstance3D and geometry.multimesh != null:
			mesh = geometry.multimesh.mesh as ArrayMesh
		if mesh == null:
			continue
		var path := mesh.resource_path
		if not (path.is_empty() or path.begins_with("res://map/sectors/") or path.begins_with("res://map/proxies.scn::")):
			continue
		var keep: PackedByteArray = uses.get(mesh, PackedByteArray())
		keep.resize(mesh.get_surface_count())
		var overlay := _material_needs_tangents(geometry.material_overlay, shaders)
		for i in mesh.get_surface_count():
			var active := geometry.material_override
			if active == null:
				active = geometry.get_active_material(i) if geometry is MeshInstance3D else mesh.surface_get_material(i)
			if overlay or _material_needs_tangents(active, shaders):
				keep[i] = 1
		uses[mesh] = keep
	return uses


static func _material_needs_tangents(material: Material, shaders: Dictionary) -> bool:
	while material != null:
		if material is BaseMaterial3D and (material.normal_enabled or material.anisotropy_enabled):
			return true
		if material is ShaderMaterial and material.shader != null:
			var shader: Shader = material.shader
			if _shader_needs_tangents(shader.resource_path, shader.code, shaders):
				return true
			# What the game swaps the city's shaders for on some phones (gpu_quirks.gd).
			for folder: String in SHADER_VARIANTS:
				var other := shader.resource_path.get_base_dir().path_join(folder).path_join(shader.resource_path.get_file())
				if FileAccess.file_exists(other) and _shader_needs_tangents(other, FileAccess.get_file_as_string(other), shaders):
					return true
		material = material.next_pass
	return false


## The cached result and source digest also cover includes. A shader edit can change the
## saved vertex layout even though the scene refers to the shader by path.
static func _shader_needs_tangents(path: String, code: String, shaders: Dictionary) -> bool:
	if shaders.has(path):
		return shaders[path][0]
	var needs := code.contains("NORMAL_MAP") or code.contains("TANGENT") or code.contains("BINORMAL")
	if not path.is_empty():
		# Enter before following includes so a repeated include cannot recurse indefinitely.
		shaders[path] = [needs, FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""]
	if not needs and code.contains("#include"):
		for line in code.split("\n"):
			if not line.strip_edges().begins_with("#include"):
				continue
			var include := line.get_slice("\"", 1)
			if not include.begins_with("res://"):
				include = path.get_base_dir().path_join(include).simplify_path()
			if not FileAccess.file_exists(include) or _shader_needs_tangents(include, FileAccess.get_file_as_string(include), shaders):
				needs = true
				break
	if not path.is_empty():
		shaders[path][0] = needs
	return needs


## The uncompressed 3D layout is 12 bytes per position, then 4 bytes each for the
## interleaved normals and tangents. Keep the rest of each serialized surface intact.
static func _strip_city_tangents(root: Node3D, shaders: Dictionary = {}) -> void:
	var uses := mesh_tangent_uses(root, shaders)
	for mesh: ArrayMesh in uses:
		if not mesh.resource_path.is_empty() or mesh.get_blend_shape_count() > 0:
			continue
		var keep: PackedByteArray = uses[mesh]
		var surfaces: Array = mesh.get("_surfaces")
		var changed := false
		for i in surfaces.size():
			var surface: Dictionary = surfaces[i]
			var format := int(surface.format)
			var required := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_TANGENT
			var unsupported := Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | Mesh.ARRAY_FLAG_USE_2D_VERTICES
			if keep[i] or (format & required) != required or (format & unsupported) != 0 or surface.has("blend_shapes"):
				continue
			var vertices := int(surface.vertex_count)
			var data: PackedByteArray = surface.vertex_data
			if data.size() != vertices * 20:
				continue
			var positions_end := vertices * 12
			var slim := data.slice(0, positions_end)
			slim.resize(vertices * 16)
			for v in vertices:
				slim.encode_u32(positions_end + v * 4, data.decode_u32(positions_end + v * 8))
			surface.vertex_data = slim
			surface.format = format & ~Mesh.ARRAY_FORMAT_TANGENT
			changed = true
		if changed:
			mesh.set("_surfaces", surfaces)


func _dir_bytes(dir: String) -> int:
	var total := 0
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			if f.ends_with("b.res"):
				continue  # a house mesh's blocks: read in its place, never with it
			total += FileAccess.get_file_as_bytes(dir + f).size()
	return total


func _remove_dir(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join(f)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))


## CITY_INPUTS and the .gd, .json and .bin files of each CITY_INPUT_DIRS folder (tools/check_map_data.py city_inputs;
## data/street_fronts holds the street-front houses as data, so a data edit makes the prebuilt city stale).
static func city_inputs() -> Array[String]:
	var out: Array[String] = []
	out.assign(CITY_INPUTS)
	for d: String in CITY_INPUT_DIRS:
		var names := Array(DirAccess.get_files_at("res://" + d))
		names.sort()
		for f: String in names:
			if f.ends_with(".gd") or f.ends_with(".json") or f.ends_with(".bin"):
				out.append(d + "/" + f)
	return out


## Loop 3d-1: map/sectors/city.stamp (see CITY_INPUTS).
func _write_stamp() -> Error:
	var split: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/sectors/split.stamp"))
	var inputs := {}
	for p: String in city_inputs():
		inputs[p] = FileAccess.get_sha256("res://" + p) if FileAccess.file_exists("res://" + p) else ""
	var shaders := {}
	for path: String in _tangent_shaders:
		var digest: String = _tangent_shaders[path][1]
		if not digest.is_empty():
			shaders[path.trim_prefix("res://")] = digest
	var stamp := {"split": (split as Dictionary).get("digest", "") if split is Dictionary else "", "inputs": inputs,
			"barrier_look": str(Solidity.barrier_look()), "tangent_shaders": shaders,
			FenceAnswers.STAMP_KEY: FenceAnswers.enabled(),
			BarrierRules.STAMP_KEY: BarrierRules.version(CityBarriers.fence_v2)}
	if CityBarriers.fence_v2:
		stamp[CityBarriers.HARD_LOOK_STAMP] = CityBarriers.HARD_LOOK_VERSION
	var f := FileAccess.open("res://map/sectors/city.stamp", FileAccess.WRITE)
	if f == null:
		push_error("bake_city: can't write map/sectors/city.stamp")
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(stamp, " ", true))
	f.close()
	return OK


## PR-E: each sector's nodes, saved pieces and bytes on disk (the scene and its pieces' folder), the
## numbers its bake line prints, for tools/check_sector_weight.py (the CI ratchet on sector weight).
func _write_weights(weights: Dictionary) -> Error:
	var f := FileAccess.open("res://map/sectors/weights.json", FileAccess.WRITE)
	if f == null:
		push_error("bake_city: can't write map/sectors/weights.json")
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(weights, " ", true))
	f.close()
	return OK


## The heights the game reads at play time (`terrain_height`, `ground_height`: the car, the people,
## the props and colliders the places build) are the same on the saved prebuilt index, opened as the
## game opens it (SectorStreamer.ready_prebuilt), as on the map it was saved from, every HEIGHT_STEP m
## over the map. A height made in map_builder's `_setup` and neither saved nor made again there
## (2026-11-15: the sunken floors, the rail cut and yard, 685 samples up to 7 m off) fails here.
const HEIGHT_STEP := 10.0


func _same_heights(map: Node3D) -> bool:
	var pre: Node3D = (load("res://map/index.res") as PackedScene).instantiate()
	root.add_child(pre)
	(load("res://scripts/sector_streamer.gd") as GDScript).call("ready_prebuilt", pre)
	var b: Rect2 = map.get("bounds")
	var n := 0
	var off := 0
	# TD-31: the stores themselves, whole, before any read (a lazy fallback could otherwise make one again
	# and pass): what a 10 m grid can step over (a platform's lift, a joint).
	for v: StringName in [&"_sunk", &"_sunk_box", &"_deck_cells", &"_deck_any", &"_deck_joints", &"_deck_feet",
			&"_cut_deck_cells", &"_cut_landings", &"_fine_cells", &"_fine_ready", &"_library_ring", &"_buw_looked",
			&"_plat_index", &"_plat_polys", &"_plat_tops", &"_plat_profiles", &"_plat_decks", &"_plat_parts", &"_plat_ready",
			&"_seams", &"_seam_cells", &"_lid_from", &"heights_version", &"_rail_state", &"_crown",
			&"_tram_support", &"_tram_support_cells", &"_tram_kerb_start", &"tram_height_profiles"]:
		# JSON text, not var_to_str: a saved typed Array comes back untyped (the same values).
		if JSON.stringify(map.get(v), "", true, true) != JSON.stringify(pre.get(v), "", true, true):
			push_error("bake_city: the prebuilt index's %s is not the map's (TD-31: saved with @export_storage, made in _freeze_heights)" % v)
			off += 1
	if JSON.stringify((map.get("_yard") as Object).get("lifts"), "", true, true) != JSON.stringify((pre.get("_yard") as Object).get("lifts"), "", true, true):
		push_error("bake_city: the prebuilt index's island platform lifts are not the map's (map_builder.gd hydrate_heights)")
		off += 1
	var worst := 0.0
	var at := Vector2.ZERO
	var z := b.position.y
	while z < b.end.y:
		var x := b.position.x
		while x < b.end.x:
			# TD-31: the car's height (from the ground) and the drawn ground too, not only the two tops.
			for f: StringName in [&"terrain_height", &"ground_height", &"drive_height", &"_drawn_height"]:
				var d := 0.0
				if f == &"drive_height":
					var g := float(map.call(&"terrain_height", x, z))
					d = absf(float(map.call(f, x, z, g)) - float(pre.call(f, x, z, g)))
				else:
					d = absf(float(map.call(f, x, z)) - float(pre.call(f, x, z)))
				if d > 0.01 or is_nan(d):
					off += 1
					if d > worst:
						worst = d
						at = Vector2(x, z)
			n += 1
			x += HEIGHT_STEP
		z += HEIGHT_STEP
	pre.free()
	if off > 0:
		push_error("bake_city: the prebuilt index's heights differ from the map's at %d of %d samples (up to %.2f m at %.0f, %.0f): a height store map_builder makes at setup is not @export_storage (TD-31: _freeze_heights)" % [
				off, n * 4, worst, at.x, at.y])
		return false
	print("bake_city: the prebuilt index's heights are the map's at %d samples every %.0f m (4 reads each) and its height stores are the map's" % [n, HEIGHT_STEP])
	return true


## The landmark sites found from the index's `site_parts` must be the whole map's (a landmark
## searching where tools/bake_sectors.py SITE_NAMES / SITE_AREAS don't look fails here).
func _same_sites(map: Node3D) -> bool:
	var whole: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	map.trim_powisle_platforms(whole.get("platforms", []))
	var full = Landmarks.new(map, whole)
	var mine: Array = map.get("_marks").sites
	var ok: bool = full.sites.size() == mine.size()
	for k in mini(full.sites.size(), mine.size()):
		if var_to_str(full.sites[k]) != var_to_str(mine[k]):
			ok = false
			push_error("bake_city: landmark site %s differs from the whole map's (tools/bake_sectors.py SITE_NAMES / SITE_AREAS)" % full.sites[k]["key"])
	if ok:
		print("bake_city: %d landmark sites, the same as the whole map's" % mine.size())
	return ok


## Saves what the sectors share once under map/shared/, so every sector scene refers to the
## same materials, textures and meshes (one copy in memory, per-frame updates reach them all).
## Loop 3d-2b: the AO, lamp-light and surface maps are not among them any more: each sector
## scene carries its slices (map_builder.gd map_slices, city_maps.gd); the whole maps' old files
## go (the web's zstd streams with them: the web's sector packs carry the slices too).
func _save_shared(map: Node3D) -> Error:
	var shared: Dictionary = map.get("_shared")
	for old in ["ao_map.res", "light_map.res", "surface_map.res", "ao_map.zst", "light_map.zst"]:
		if FileAccess.file_exists(SHARED + old):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SHARED + old))
	var items := [
		["ground", map.flat_material],
		["building", map.building_material],
		["leaves", map.leaf_material],
	]
	for name: String in shared:
		items.append([name, shared[name]])
	for item: Array in items:
		var res: Resource = item[1]
		if res == null:
			continue
		var path: String = SHARED + String(item[0]) + ".res"
		var err := ResourceSaver.save(res, path, ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("bake_city: %s: %s" % [path, error_string(err)])
			return err
		# From now on the scenes saved refer to it by this path instead of carrying a copy.
		res.take_over_path(path)
	return OK


func _own(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		_own(child, owner)


func _count(node: Node) -> int:
	var n := node.get_child_count()
	for c in node.get_children():
		n += _count(c)
	return n
