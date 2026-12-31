extends SceneTree
## The chain stores' fronts in the real city (chain-shops plan v2, PR 1, 2026-12-20): every placed row
## of game/data/chain_stores.json is built on BOTH city paths. The prebuilt sectors (the phone's path,
## bake_city.gd) each hold one `ChainFronts` mesh, without sun shadow, on the shared chain_front.res
## material, whose bounds reach every placed front of the sector (within REACH m of its middle, at
## its wall); the runtime path (MapBuilder.build_sector, here for the SAMPLE sectors with the most
## stores) builds the same triangles. A front costs at most TRIS_FRONT triangles (a modelled store
## TRIS_MODEL). tools/chain_stores.py check holds the table itself (ids, hosts, overlaps).
## Blocks loads the same sectors through the streamer and must still draw each placed front.
## Each open house stand's cart sign must be in view from the driving camera's starting diagonal.
## --fixtures-only checks lettering at all four stops, tier material binding and the first cart's
## trunk clearance when the sector split is available.
## Needs the sector split and the prebuilt city (tools/setup_map.sh, bake_city.gd). Prints
## `check_chain_stores: OK`, else the problems and exit 1.
##   godot --headless --path game --script res://tools/check_chain_stores.gd

const MapBuilder := preload("res://scripts/map_builder.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const GPU_QUIRKS := preload("res://scripts/gpu_quirks.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Jobs := preload("res://scripts/jobs.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")
const TABLE := "res://data/chain_stores.json"
const FrontKit := preload("res://scripts/front_kit.gd")
const INDEX_JSON := "res://map/index.json"
const REACH := 1.5
## The front kit's budget per store (Astra's plan review: ~1,000 for a marked, dressed BIEDRONIX).
const TRIS_FRONT := 1600
const TRIS_MODEL := 4000
## How many of the densest sectors the runtime path builds (each ~10-20 s).
const SAMPLE := 2

var problems: Array[String] = []


## How near a neon word may come to a store's front on the plan (m); the words hang 0.14 m off their wall.
const NEON_CLEAR := 0.5
var neon_seen := 0
## How far a front's foot may be from the pavement in front of it (m): one set by the ground under its wall hung
## 12 m over Solec, on the viaduct's bank (2026-12-22). Store id -> the lowest point of its front.
const FOOT_TOL := 1.3
var feet := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_cart_and_material_fixtures()
	if "--fixtures-only" in OS.get_cmdline_user_args():
		if FileAccess.file_exists(INDEX_JSON):
			var map := MapBuilder.new()
			root.add_child(map)
			map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
			_start_cart_clearance(map)
			map.free()
		_finish()
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if not parsed is Dictionary:
		print("check_chain_stores: %s missing or broken" % TABLE)
		quit(1)
		return
	var by_sector := {}
	for r: Dictionary in parsed["stores"]:
		if str(r["state"]) != "placed":
			continue
		var k := Vector2i(int(r["sector"][0]), int(r["sector"][1]))
		if not by_sector.has(k):
			by_sector[k] = []
		(by_sector[k] as Array).append(r)
	if by_sector.is_empty():
		print("check_chain_stores: no placed store")
		quit(1)
		return
	var prebuilt := {}
	for k: Vector2i in by_sector:
		prebuilt[k] = _prebuilt_tris(k, by_sector[k])
	_blocks_fronts(by_sector)
	_driving_carts()
	# the runtime path: the densest sectors built as the streamer builds them, same triangles
	if not FileAccess.file_exists(INDEX_JSON):
		problems.append("no map/index.json: run tools/setup_map.sh")
	else:
		var map: Node3D = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
		_start_cart_clearance(map)
		for k: Vector2i in by_sector:
			for r: Dictionary in by_sector[k]:
				if feet.has(r["id"]):
					var foot := _mid(r) + Vector2(r["n"][0], r["n"][1]) * MapBuilder.CHAIN_FOOT
					var off: float = feet[r["id"]] - map.ground_height(foot.x, foot.y)
					var fit: Dictionary = r["fit"]
					# a dressed host keeps its own glass: its front may begin at the sign
					var top := maxf(float(fit.get("top", 3.0)), 3.0) if bool(fit.get("dress", false)) else 0.0
					if off < -FOOT_TOL or off > top + FOOT_TOL:
						problems.append("%s: store %s's front stands %.1f m off the pavement" % [k, r["id"], off])
		var keys: Array = by_sector.keys()
		keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			var na: int = (by_sector[a] as Array).size()
			var nb: int = (by_sector[b] as Array).size()
			return na > nb or (na == nb and (a.x < b.x or (a.x == b.x and a.y < b.y))))
		for k: Vector2i in keys.slice(0, SAMPLE):
			var sector: Node3D = map.build_sector(k)
			var fronts := _fronts(sector)
			var tris := 0
			for mi in fronts:
				tris += _tris(mi.mesh)
				# OP21-F1: the fronts are on the material main.gd's ghost feeds, a shader the ghost cuts
				if mi.material_override != map.get("chain_front_material") or not _ghosted(mi.material_override):
					problems.append("runtime %s: the chain fronts are not on map.chain_front_material with the occlusion ghost" % k)
			if fronts.size() != 1:
				problems.append("runtime %s: %d ChainFronts meshes, 1 wanted" % [k, fronts.size()])
			if tris != int(prebuilt.get(k, -1)):
				problems.append("runtime %s: %d triangles, the prebuilt sector %d (re-run bake_city.gd)" % [k, tris, int(prebuilt.get(k, -1))])
			else:
				print("check_chain_stores: %s runtime = prebuilt, %d triangles, %d stores" % [k, tris, (by_sector[k] as Array).size()])
			BlockCity.convert(sector, map.building_material)
			_visible_fronts(sector, by_sector[k], "runtime Blocks %s" % k)
			sector.free()
		map.free()
	_index_material()
	_signs()
	if neon_seen == 0:
		problems.append("no neon word read from any prebuilt sector: the neon check sees nothing")
	var n := 0
	for k: Vector2i in by_sector:
		n += (by_sector[k] as Array).size()
	print("check_chain_stores: %d stores in %d sectors, %d neon words clear of them or named above" % [n, by_sector.size(), neon_seen])
	_finish()


func _finish() -> void:
	for p in problems:
		print("  " + p)
	print("check_chain_stores: " + ("OK" if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)


## The prebuilt sector's chain fronts: one mesh, no shadow, the shared material, reaching every front.
func _prebuilt_tris(k: Vector2i, rows: Array) -> int:
	var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(k)
	if not ResourceLoader.exists(path):
		problems.append("%s: no prebuilt sector (run bake_city.gd)" % path)
		return -1
	var sector: Node = (load(path) as PackedScene).instantiate()
	var fronts := _fronts(sector)
	var tris := 0
	if fronts.size() != 1:
		problems.append("prebuilt %s: %d ChainFronts meshes, 1 wanted (stale city: re-run bake_city.gd)" % [k, fronts.size()])
	_neon_clear(sector, rows, "prebuilt %s" % k)
	for mi in fronts:
		tris += _tris(mi.mesh)
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			problems.append("prebuilt %s: the chain fronts cast a sun shadow" % k)
		if mi.material_override == null or mi.material_override.resource_path.get_file() != "chain_front.res":
			problems.append("prebuilt %s: the chain fronts are not on shared/chain_front.res" % k)
		elif not _ghosted(mi.material_override):
			problems.append("prebuilt %s: the chain fronts' shader has no occlusion ghost (OP21-F1)" % k)
		var box := mi.global_transform * mi.mesh.get_aabb() if mi.is_inside_tree() else mi.transform * mi.mesh.get_aabb()
		for r: Dictionary in rows:
			var mid := _mid(r)
			if mid.x < box.position.x - REACH or mid.x > box.end.x + REACH or mid.y < box.position.z - REACH or mid.y > box.end.z + REACH:
				problems.append("prebuilt %s: store %s's front (%.0f, %.0f) is outside its sector's chain fronts" % [k, r["id"], mid.x, mid.y])
		var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for r: Dictionary in rows:
			var mid := _mid(r)
			var low := INF
			for v in verts:
				if absf(v.x - mid.x) < 2.0 and absf(v.z - mid.y) < 2.0:
					low = minf(low, v.y)
			if low < INF:
				feet[r["id"]] = low
	var cap := 0
	for r: Dictionary in rows:
		cap += TRIS_MODEL if str((r["fit"] as Dictionary).get("model", "")) != "" or bool((r["fit"] as Dictionary).get("pavilion", false)) else TRIS_FRONT
	if tris > cap:
		problems.append("prebuilt %s: %d triangles for %d stores (cap %d: simplify the kit)" % [k, tris, rows.size(), cap])
	sector.free()
	return tris


## The middle of a store's front on the plan, on its drawn wall.
func _mid(r: Dictionary) -> Vector2:
	return (Vector2(r["a"][0], r["a"][1]) + Vector2(r["b"][0], r["b"][1])) * 0.5 + Vector2(r["n"][0], r["n"][1]) * float(r["proud"])


func _fronts(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for c in n.find_children("ChainFronts*", "MeshInstance3D", true, false):
		out.append(c as MeshInstance3D)
	return out


## Use the shipping loader, including the saved block meshes that come with the storefronts.
func _blocks_fronts(by_sector: Dictionary) -> void:
	if not ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		return  # _index_material reports the missing bake.
	var scene := load(SectorStreamer.INDEX_SCENE) as PackedScene
	if scene == null:
		problems.append("Blocks: cannot load map/index.res")
		return
	var map := scene.instantiate() as MapBuilder
	var streamer := SectorStreamer.new()
	streamer.map = map
	streamer.prebuilt = true
	var before := Tiers.blocks
	Tiers.blocks = true
	var materials: Array[ShaderMaterial] = [map.building_material, map.flat_material, map.chain_front_material]
	var shaders: Array[Shader] = []
	for mat in materials:
		shaders.append(mat.shader if mat != null else null)
	GPU_QUIRKS.apply_prebuilt_shaders(map.building_material, map.flat_material, map.chain_front_material)
	var checked := 0
	for k: Vector2i in by_sector:
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(k)
		if not ResourceLoader.exists(path):
			continue  # _prebuilt_tris reports the missing sector.
		streamer._make(k)
		var sector: Node3D = streamer._task_root
		streamer._task_root = null
		if sector == null:
			problems.append("Blocks %s: cannot load the sector" % k)
			continue
		var where := "Blocks %s" % k
		for front in _fronts(sector):
			_check_blocks_material(front, where)
		checked += _visible_fronts(sector, by_sector[k], where)
		sector.free()
	for i in materials.size():
		if materials[i] != null:
			materials[i].shader = shaders[i]
	Tiers.blocks = before
	streamer.free()
	map.free()
	print("check_chain_stores: %d placed fronts checked after Blocks conversion" % checked)


## A batch's AABB can cover several addresses even when only one shop has triangles. Look for
## actual geometry at each wall, including the sign of every kebab shop, on a drawable node.
func _visible_fronts(sector: Node3D, rows: Array, where: String) -> int:
	var vertices := PackedVector3Array()
	var parts := PackedVector2Array()
	for mi in _fronts(sector):
		if not sector.visible or not mi.visible or mi.layers == 0 or mi.mesh == null or mi.material_override == null:
			continue
		for surface in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(surface)
			if arrays[Mesh.ARRAY_VERTEX] != null and arrays[Mesh.ARRAY_TEX_UV] != null:
				vertices.append_array(mi.transform * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
				parts.append_array(arrays[Mesh.ARRAY_TEX_UV])
	var found := 0
	for r: Dictionary in rows:
		var mid := _mid(r)
		var out := Vector2(r["n"][0], r["n"][1]).normalized()
		var along := Vector2(-out.y, out.x)
		var half := Vector2(r["a"][0], r["a"][1]).distance_to(Vector2(r["b"][0], r["b"][1])) * 0.5
		var kebab := str(r["chain"]) == "kebab"
		var visible := false
		for i in vertices.size():
			var delta := Vector2(vertices[i].x, vertices[i].z) - mid
			if absf(delta.dot(along)) > half + 0.5 or absf(delta.dot(out)) > REACH:
				continue
			if not kebab or roundi(parts[i].x) == FrontKit.LIT_SIGN:
				visible = true
				break
		if visible:
			found += 1
		else:
			problems.append("%s: %s %s at %s has no drawable front" % [where, r["chain"], r["id"], mid])
	return found


## Call the same job setup stages as the game, then inspect the mesh and solid box it actually
## created beside each ring. The prebuilt index gives _kerb its real heights and roof grid.
func _driving_carts() -> void:
	if not ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		return  # _index_material reports the missing bake.
	var scene := load(SectorStreamer.INDEX_SCENE) as PackedScene
	if scene == null:
		return
	var map := scene.instantiate() as MapBuilder
	var world := Node3D.new()
	root.add_child(map)
	root.add_child(world)
	SectorStreamer.ready_prebuilt(map)
	var jobs := Jobs.new()
	jobs.map = map
	var data := map.index_data
	jobs.graph = LaneGraph.new(data["graph"], map, data)
	var origin: Array = data["origin"]
	var rules := Jobs.stand_rules(origin)
	var fronts := Jobs.stand_fronts()
	for p: Dictionary in data["pois"] + rules["new"]:
		if p["k"] == "kebab" and not Zaglebie.replaces(origin, Vector2(p["x"], p["z"])):
			jobs._add_stand(Jobs.stand_poi(p, rules, fronts), null, world)
	jobs._build_cart_tiles(world)
	var camera := FollowCamera.free_view(Vector3.ZERO, FollowCamera.DEFAULT_YAW,
			-FollowCamera.DEFAULT_PITCH, 1.0, FollowCamera.CAMERA_DISTANCE)
	var saved := {}
	var checked := 0
	for stand: Dictionary in jobs.get("_stands"):
		if not stand["open"] or not stand["pav"]:
			if stand.has("cart"):
				problems.append("%s: a stand without an open house front has a cart" % stand["name"])
			continue
		var ring: Vector3 = stand["ring"]
		if not stand.has("cart"):
			problems.append("%s at (%.1f, %.1f): open ring with no pavement cart" % [stand["name"], ring.x, ring.z])
			continue
		var point: Vector2 = stand["cart"]
		var base := Vector3(point.x, map.ground_height(point.x, point.y), point.y)
		var sign_at := base + Vector3.UP * FrontKit.CART_SIGN_Y
		var approach := _cart_view_focus(stand, sign_at, camera.basis, jobs.graph)
		if approach == Vector3.INF:
			problems.append("%s: cart at %s and its ring never share the starting view on approach" % [stand["name"], point])
		elif approach != ring:
			print("check_chain_stores: %s shares the starting view with its ring from (%.1f, %.1f)" % [
					stand["name"], approach.x, approach.z])
		var signs := _cart_signs(jobs, base, camera.basis.z)
		if signs.is_empty():
			problems.append("%s: cart at %s has no camera-facing sign and solid box" % [stand["name"], point])
			continue
		var walls := _camera_walls(base, camera.origin, map.building_material, saved)
		var counter := base + Vector3.UP * 1.45
		if _wall_blocks(counter + camera.origin, counter, walls):
			problems.append("%s: a building hides the cart at %s from the driving camera" % [stand["name"], point])
		for point_on_sign in signs:
			if _wall_blocks(point_on_sign + camera.origin, point_on_sign, walls):
				problems.append("%s: a building hides the cart sign at %s from the driving camera" % [stand["name"], point])
				break
		checked += 1
	for item: Array in saved.values():
		if item[0] != null:
			(item[0] as Node3D).free()
	jobs.free()
	world.free()
	map.free()
	print("check_chain_stores: %d open house stands checked from the driving camera" % checked)


## Also try positions on the approach road when a corner hides all the closer pavement.
## The ring and the whole sign must fit in the iPhone's starting view together.
func _cart_view_focus(stand: Dictionary, sign_at: Vector3, basis: Basis, graph: LaneGraph) -> Vector3:
	var ring: Vector3 = stand["ring"]
	if _in_cart_frame(sign_at - ring, basis):
		return ring
	var at := Vector2(ring.x, ring.z)
	for d: float in [8.0, 16.0, 24.0, 32.0]:
		for step in 8:
			var probe := at + (stand["heading"] as Vector2).rotated(step * TAU / 8.0) * d
			var hit := graph.snap(probe, 6.0)
			if hit.is_empty():
				continue
			var p := graph.point_at(hit[0], hit[2])
			var focus := Vector3(p.x, graph.surface(hit[0], p), p.y)
			if absf(focus.y - ring.y) < 2.0 and _in_cart_frame(ring - focus, basis) and _in_cart_frame(sign_at - focus, basis):
				return focus
	return Vector3.INF


func _in_cart_frame(delta: Vector3, basis: Basis) -> bool:
	const HALF := FollowCamera.START_VIEW * 0.5
	const ASPECT := 2532.0 / 1170.0
	return absf(basis.x.dot(delta)) <= HALF * ASPECT - 1.0 and absf(basis.y.dot(delta)) <= HALF - 1.0


## The broad sign triangles from the cart's actual batch, sampled at their centres.
func _cart_signs(jobs: Jobs, base: Vector3, toward_camera: Vector3) -> PackedVector3Array:
	var points := PackedVector3Array()
	for tile: StaticBody3D in jobs.get("_cart_tiles"):
		for child in tile.get_children():
			var box := child as CollisionShape3D
			if box == null or box.disabled or not (box.shape is BoxShape3D):
				continue
			if not box.position.is_equal_approx(base + Vector3.UP * FrontKit.CART.y * 0.5):
				continue
			var draw := tile.get_child(-1) as MeshInstance3D
			if draw == null or not draw.is_visible_in_tree() or draw.layers == 0 or draw.mesh == null:
				return points
			var arrays := draw.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var parts: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			for i in range(0, verts.size(), 3):
				var a := verts[i]
				if roundi(parts[i].x) != FrontKit.SIGN_FACE or Vector2(a.x - base.x, a.z - base.z).length() > FrontKit.CART_SIGN_WIDTH * 0.5 + 0.2:
					continue
				var b := verts[i + 1]
				var c := verts[i + 2]
				if (c - a).cross(b - a).dot(toward_camera) > 0.5:
					points.append((a + b + c) / 3.0)
			return points
	return points


## Build a real store front and a job cart using the whole-city builder's material setup. Also
## round-trip the front as a packed scene and apply the same shader swap as the streamed city.
func _cart_and_material_fixtures() -> void:
	var before := Tiers.blocks
	for packed: bool in [false, true]:
		Tiers.blocks = not packed
		var map := MapBuilder.new()
		map._out = map
		map.building_material = ShaderMaterial.new()
		map._make_shared()
		map._chain_stores = [{"sector": [0, 0], "chain": "biedronix", "a": [-4.5, 0.0],
			"b": [4.5, 0.0], "n": [0.0, 1.0], "proud": 0.0, "fit": {"room": 3.0, "top": 3.4}}]
		map._build_chain_fronts()
		if packed:
			var scene := PackedScene.new()
			map.get_node("ChainFronts").owner = map
			if scene.pack(map) != OK:
				problems.append("packed Blocks fixture: could not pack the front")
				map.free()
				continue
			map.free()
			map = scene.instantiate() as MapBuilder
			Tiers.blocks = true
			GPU_QUIRKS.apply_prebuilt_shaders(map.building_material, null, map.chain_front_material)
		root.add_child(map)
		var where := "packed Blocks" if packed else "whole-city Blocks"
		var front := map.get_node("ChainFronts") as MeshInstance3D
		_check_blocks_material(front, where + " front")
		_check_blocks_ghost(front, where)
		var jobs := Jobs.new()
		jobs.map = map
		jobs._stands.append({"cart": Vector2.ZERO, "name": "PÓŁ NA PÓŁ", "look": "red"})
		jobs._build_cart_tiles(map)
		var cart := (jobs._cart_tiles[0] as Node).get_child(-1) as MeshInstance3D
		_check_blocks_material(cart, where + " cart")
		var cart_material := cart.material_override as ShaderMaterial
		if float(cart_material.get_shader_parameter("occlusion_radius")) != 0.0:
			problems.append(where + " cart opts in to the ghost")
		if not packed:
			_cart_lettering(cart.mesh)
		jobs.free()
		map.free()
	Tiers.blocks = before


func _check_blocks_material(draw: MeshInstance3D, where: String) -> void:
	var mat := draw.material_override as ShaderMaterial
	if mat == null or mat.shader == null or not mat.shader.code.contains("\n" + GPU_QUIRKS.BLOCKS_FRONT_DEFINE + "\n"):
		problems.append("%s has no unshaded Blocks storefront shader on the mesh" % where)


## In the core, a storefront 1.5 m toward the camera gets half-depth fade. At that
## depth the shared threshold alone leaves six Bayer positions that the wall cuts.
func _check_blocks_ghost(draw: MeshInstance3D, where: String) -> void:
	var material := draw.material_override as ShaderMaterial
	var wall := FileAccess.get_file_as_string(GPU_QUIRKS.BLOCKS_BUILDING)
	var shared := FileAccess.get_file_as_string("res://shaders/ghost.gdshaderinc")
	var near_wall := shared.contains("(up < 0.5 && dot(delta, delta) < 6.25)) && ghost_region(view_xy) > dither")
	var wall_cuts := near_wall and wall.contains("block_wall_ghost(VERTEX.xy, world_pos.xz, n.y, !FRONT_FACING, dither)")
	var front_cuts := near_wall and material.shader.code.contains("block_wall_ghost(VERTEX.xy, world_pos.xz, n.y, false, dither)")
	var mismatched := 0
	for i in 16:
		var dither := (i + 0.5) / 16.0
		var depth_fade := smoothstep(1.0, 2.0, 1.5) * 1.2
		if dither >= depth_fade and wall_cuts != front_cuts:
			mismatched += 1
	if not wall_cuts or mismatched != 0:
		problems.append("%s front differs from its near wall at %d of 16 ghost dither positions" % [where, mismatched])
	else:
		print("check_chain_stores: %s wall and front clear all 16 near-wall dither positions" % where)


## Count only the visible, clockwise-wound glyph triangles. The spit uses LIT_SIGN too but sits
## above the cart sign's centre. The distinct ink colours split the title from the shop name.
func _cart_lettering(mesh: Mesh) -> void:
	var a := mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var parts: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var ink := Color(FrontKit.KEBAB_LOOKS["red"]["ink"]).to_html(false)
	var area := [0.0, 0.0]
	var projected: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	var eyes: Array[Vector3] = []
	for step in projected.size():
		eyes.append(FollowCamera.free_view(Vector3.ZERO, FollowCamera.DEFAULT_YAW + step * 90.0,
				-FollowCamera.DEFAULT_PITCH, 1.0, FollowCamera.CAMERA_DISTANCE).basis.z)
	var title_bottom := INF
	var name_top := -INF
	var half_width := 0.0
	for i in range(0, vertices.size(), 3):
		if roundi(parts[i].x) != FrontKit.LIT_SIGN or vertices[i].y > FrontKit.CART_SIGN_Y:
			continue
		var glyph := 0 if colours[i].to_html(false) == ink else 1
		var normal := (vertices[i + 2] - vertices[i]).cross(vertices[i + 1] - vertices[i]) * 0.5
		area[glyph] += normal.length()
		var along := Vector3.UP.cross(normal).normalized()
		for p in [vertices[i], vertices[i + 1], vertices[i + 2]]:
			half_width = maxf(half_width, absf(along.dot(p)))
			if glyph == 0:
				title_bottom = minf(title_bottom, p.y)
			else:
				name_top = maxf(name_top, p.y)
		for step in projected.size():
			projected[step][glyph] += maxf(0.0, normal.dot(eyes[step]))
	for step in projected.size():
		if area[0] <= 0.0 or area[1] <= 0.0 or projected[step].x < area[0] * 0.2 or projected[step].y < area[1] * 0.2:
			problems.append("cart lettering is edge-on or missing at %.0f degrees" % (FollowCamera.DEFAULT_YAW + step * 90.0))
	if half_width > FrontKit.CART_SIGN_WIDTH * 0.5:
		problems.append("cart glyphs overhang the board by %.2f m" % (half_width - FrontKit.CART_SIGN_WIDTH * 0.5))
	if title_bottom < name_top:
		problems.append("cart title overlaps the accented shop name by %.2f m" % (name_top - title_bottom))


## Test the first route's cart against drawn trunk instances, including the positions a packed
## scene stores in the renderer's buffer. Runtime sectors expose their transforms through note_solids.
func _start_cart_clearance(map: MapBuilder) -> void:
	var rules := Jobs.stand_rules(map.index_data["origin"])
	var row: Array = rules["carts"].get("k_marszalkowska_start", [])
	if row.size() != 2:
		problems.append("first delivery: surveyed cart point missing")
		return
	var point := Vector2(row[0], row[1])
	var key := MapBuilder.sector_of(point.x, point.y)
	var before := map.note_solids
	map.note_solids = true
	var runtime := map.build_sector(key)
	map.note_solids = before
	var world := Node3D.new()
	root.add_child(world)
	var jobs := Jobs.new()
	jobs.map = map
	jobs._stands.append({"cart": point, "name": "ZDZICH NA START", "look": "red"})
	jobs._build_cart_tiles(world)
	var cart := jobs._cart_tiles[0].get_child(0) as CollisionShape3D
	_probe_trunks(cart, runtime, map._shared["trunk_mat"], "runtime")
	runtime.free()
	var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
	if ResourceLoader.exists(path) and ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		var packed := (load(path) as PackedScene).instantiate() as Node3D
		var baked := (load(SectorStreamer.INDEX_SCENE) as PackedScene).instantiate() as MapBuilder
		root.add_child(baked)
		SectorStreamer.ready_prebuilt(baked)
		cart.position.y = baked.ground_height(point.x, point.y) + (cart.shape as BoxShape3D).size.y * 0.5
		_probe_trunks(cart, packed, load("res://map/shared/trunk_mat.res") as Material, "packed")
		packed.free()
		baked.free()
	jobs.free()
	world.free()


func _probe_trunks(cart: CollisionShape3D, sector: Node3D, material: Material, where: String) -> void:
	var to_cart := cart.transform.affine_inverse()
	var size := (cart.shape as BoxShape3D).size
	var box := AABB(-size * 0.5, size)
	var checked := 0
	for child in sector.get_children():
		var mmi := child as MultiMeshInstance3D
		if mmi == null or mmi.material_override != material:
			continue
		var mm := mmi.multimesh
		var spots: Array = mmi.get_meta(&"r2_spots", [])
		var buf := mm.buffer
		var stride := buf.size() / maxi(1, mm.instance_count)
		if spots.is_empty() and stride >= 12:
			for i in mm.instance_count:
				var o := i * stride
				spots.append(Transform3D(Vector3(buf[o], buf[o + 4], buf[o + 8]),
						Vector3(buf[o + 1], buf[o + 5], buf[o + 9]), Vector3(buf[o + 2], buf[o + 6], buf[o + 10]),
						Vector3(buf[o + 3], buf[o + 7], buf[o + 11])))
		var local_bounds := mm.mesh.get_aabb()
		for spot: Transform3D in spots:
			checked += 1
			var trunk := mmi.transform * spot
			if box.intersects(to_cart * trunk * local_bounds):
				problems.append("%s: first delivery cart overlaps a trunk at (%.1f, %.1f)" % [where, trunk.origin.x, trunk.origin.z])
	if checked == 0:
		problems.append("%s: no trunk transforms found in the first delivery cart's sector" % where)


## Load sectors along the orthographic ray and their neighbours for mesh overhang.
## Keep the meshes alive so _wall_blocks only decodes a candidate mesh once.
func _camera_walls(at: Vector3, offset: Vector3, building: Material, saved: Dictionary) -> Dictionary:
	var walls := {}
	var sector_size := float(MapBuilder.SECTOR)
	var low := MapBuilder.sector_of(minf(at.x, at.x + offset.x) - sector_size, minf(at.z, at.z + offset.z) - sector_size)
	var high := MapBuilder.sector_of(maxf(at.x, at.x + offset.x) + sector_size, maxf(at.z, at.z + offset.z) + sector_size)
	for x in range(low.x, high.x + 1):
		for z in range(low.y, high.y + 1):
			var key := Vector2i(x, z)
			if not saved.has(key):
				var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
				var scene := load(path) as PackedScene if ResourceLoader.exists(path) else null
				var sector := scene.instantiate() as Node3D if scene != null else null
				var sector_walls := {}
				if sector != null:
					for child in sector.get_children():
						var mesh := child as MeshInstance3D
						if BlockCity.is_building(mesh, building) and mesh.visible:
							sector_walls[mesh] = [mesh.transform * mesh.mesh.get_aabb(), PackedVector3Array()]
				saved[key] = [sector, sector_walls]
			walls.merge(saved[key][1])
	return walls


func _wall_blocks(eye: Vector3, target: Vector3, walls: Dictionary) -> bool:
	for mi: MeshInstance3D in walls:
		var wall: Array = walls[mi]
		if (wall[0] as AABB).intersects_segment(eye, target) == null:
			continue
		var faces: PackedVector3Array = wall[1]
		if faces.is_empty():
			faces = mi.transform * mi.mesh.get_faces()
			wall[1] = faces
		for i in range(0, faces.size(), 3):
			var a := faces[i]
			var b := faces[i + 1]
			var c := faces[i + 2]
			if maxf(a.y, maxf(b.y, c.y)) < target.y or minf(a.y, minf(b.y, c.y)) > eye.y:
				continue
			var hit: Variant = Geometry3D.segment_intersects_triangle(eye, target, a, b, c)
			if hit != null and (hit as Vector3).distance_squared_to(target) > 0.000225:
				return true
	return false


func _tris(m: Mesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var idx: Variant = a[Mesh.ARRAY_INDEX]
		t += (idx.size() if idx != null and idx.size() > 0 else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t


## OP21-F1: a front's material whose shader the occlusion ghost cuts (ghost.gdshaderinc's ghost_fade,
## as the building's), so the front thins with the wall it hangs on when the car is behind it.
func _ghosted(m: Material) -> bool:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null:
		return false
	var code := sm.shader.code
	return code.contains("ghost.gdshaderinc") and code.contains("ghost_fade(") and code.contains("discard")


## No generic neon word (map_builder.gd _build_neon, a third of the city's street walls) hangs across a
## store's front: at night it glowed over the MIDL hall's sign (found 2026-12-21).
func _neon_clear(sector: Node, rows: Array, where: String) -> void:
	var holder := sector.find_child("Neon", true, false)
	if holder == null:
		return
	for c in holder.get_children():
		var mmi := c as MultiMeshInstance3D
		if mmi == null:
			continue
		# the saved buffer, not get_instance_transform(): without a renderer that one returns zeros and
		# the check saw nothing. A row of 4 floats an axis: basis x, y, z and the origin.
		var buf := mmi.multimesh.buffer
		var n := mmi.multimesh.instance_count
		var stride := buf.size() / maxi(1, n)
		for i in n:
			var o := i * stride
			if stride < 12:
				break
			var t := mmi.transform * Transform3D(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]),
					Vector3(buf[o + 2], buf[o + 6], buf[o + 10]), Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
			if t.basis.x.length() > 0.5:
				neon_seen += 1
			var half := Vector2(t.basis.x.x, t.basis.x.z) * 0.5
			var mid := Vector2(t.origin.x, t.origin.z)
			for r: Dictionary in rows:
				var pts := Geometry2D.get_closest_points_between_segments(mid - half, mid + half,
						Vector2(r["a"][0], r["a"][1]), Vector2(r["b"][0], r["b"][1]))
				if pts[0].distance_to(pts[1]) < NEON_CLEAR:
					problems.append("%s: a generic neon word hangs across store %s's front" % [where, r["id"]])


## The prebuilt index hands main.gd the very material the sectors draw with. If its chain_front_material
## were null or another instance, the ghost's values would never reach the fronts on the phone.
func _index_material() -> void:
	if not ResourceLoader.exists("res://map/index.res"):
		problems.append("no map/index.res (run bake_city.gd)")
		return
	var index := (load("res://map/index.res") as PackedScene).instantiate()
	var m: Material = index.get("chain_front_material")
	if m == null or m != load("res://map/shared/chain_front.res"):
		problems.append("map/index.res: chain_front_material is not the sectors' shared/chain_front.res, so the ghost cannot reach the fronts (stale city: re-run bake_city.gd)")
	index.free()


## Every chain's sign as the kit builds it: the face is lit at night in its own colour (it went mud
## brown on BIEDRONIX, out-V.md V-3), and the cube sign stands clear of the word (it covered the end of
## HEJ BEJBE, V-4). A 9 m front with room for a cube, the narrowest that gets one is 8 m.
func _signs() -> void:
	for chain in ["biedronix", "frogs", "midl", "rosomak", "hej_bejbe"]:
		for w: float in [8.0, 9.0, 14.0]:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var built := FrontKit.add_chain_front(st, Transform3D.IDENTITY, chain, w, {"room": 3.0, "top": 3.4})
			var a := st.commit_to_arrays()
			var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			var dull := 0
			var face := 0
			var word_end := -INF
			for i in at.size():
				if absf(at[i].z - 0.255) < 0.001:   # the sign face's front
					face += 1
					dull += int(roundi(uv[i].x) != FrontKit.SIGN_FACE)
				elif absf(at[i].z - 0.275) < 0.001:   # the word's pixels
					word_end = maxf(word_end, at[i].x)
			if face == 0 or word_end == -INF or not built.has("cube sign"):
				problems.append("kit %s %.0f m: no sign face, word or cube found, so this check sees nothing" % [chain, w])
			if dull > 0:
				problems.append("kit %s %.0f m: the sign face is not lit at night (part SIGN_FACE)" % [chain, w])
			if word_end > w * 0.5 - 1.05:   # the cube is 0.9 m wide, its middle 0.6 m from the end
				problems.append("kit %s %.0f m: the cube sign covers %.2f m of the word" % [chain, w, word_end - w * 0.5 + 1.05])
