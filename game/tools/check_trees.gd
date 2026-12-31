extends SceneTree
## Trees thread (F, 2026-11-15, Fable's review F13): the trees' kinds, their table and the season
## rule, using the committed centrum.json. When sector assets are available, also checks the
## Royal Route's street props through the runtime and prebuilt streamer paths.
##
## 1. Every TreeKind has a TREE_LOOK row (two colours, fall start and length in 0-1, the share
##    kept in 0-1), there are at most 16 (the shader's table is 16 wide), and foliage.gdshader's
##    silhouette arrays hold one entry per broadleaf kind (TreeKind.SPRUCE of them).
## 2. Nothing seasonal goes into the instance data: a tree's custom data and colour are the same
##    whatever `season` the builder has, so the prebuilt sectors follow the game's date
##    (`tree_season`, a shader global in project.godot).
## 3. The guessed kinds over the map's scanned trees: every broadleaf kind in the pool shows up,
##    poplars at most 4 % and birches at most 8 % (Fable: shape rules over-claimed; the scan's
##    radius turned out to follow the height, so the guess is by place), and the
##    same tree gets the same kind twice (the runtime and prebuilt paths build from one function).
##
## Prints the kinds' shares and `check_trees: OK`; else the problems and exit 1.
##   godot --headless --path game --quit-after 120 --script res://tools/check_trees.gd -- --nosave
## Add --street-props after --nosave to require both the sector split and a fresh prebuilt bake.

const MapBuilder := preload("res://scripts/map_builder.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Tiers := preload("res://scripts/tiers.gd")
const MAP_PATH := "res://map/centrum.json"
const POPLAR_MAX := 0.04
const BIRCH_MAX := 0.08
const PROP_SECTOR := Vector2i(-1, 0)
const PROP_MESHES := ["bench_chopin", "bench", "rack", "bin"]
const PROP_GROUPS := [&"ordinary_benches", &"bike_racks", &"bins"]


# The runtime fixture retains real transforms, even on the dummy renderer.
# Use that independent edge for the same batch loaded from disk.
var _bench_edge := Vector3.INF


func _initialize() -> void:
	var problems: Array[String] = []
	_check_blocks_crown(problems)
	var map := MapBuilder.new()
	var kinds: Dictionary = MapBuilder.TreeKind
	# 1. The table.
	if kinds.size() > 16:
		problems.append("%d tree kinds, the shader's table holds 16" % kinds.size())
	for name: String in kinds:
		var kind: int = kinds[name]
		if not MapBuilder.TREE_LOOK.has(kind):
			problems.append("TreeKind.%s has no TREE_LOOK row" % name)
			continue
		var row: Array = MapBuilder.TREE_LOOK[kind]
		if row.size() != 5 or Color.from_string(String(row[0]), Color(0, 0, 0, 0)).a == 0.0 \
				or Color.from_string(String(row[1]), Color(0, 0, 0, 0)).a == 0.0:
			problems.append("TreeKind.%s: TREE_LOOK row %s" % [name, row])
			continue
		for k in [2, 3, 4]:
			if float(row[k]) < 0.0 or float(row[k]) > 1.0:
				problems.append("TreeKind.%s: TREE_LOOK value %s outside 0-1" % [name, row[k]])
	var shader := FileAccess.get_file_as_string("res://shaders/foliage.gdshader")
	for arr in ["S_LOW", "S_HIGH", "S_TAPER", "S_WIDE", "S_DROOP", "S_LUMPY"]:
		var want := "const float %s[%d]" % [arr, MapBuilder.TreeKind.SPRUCE]
		if not shader.contains(want):
			problems.append("foliage.gdshader has no `%s` (one per broadleaf kind)" % want)
	# The winter snow is the trees' (and trunks'): a parked car (sway 0, tint 1) keeps its paint.
	if not shader.contains("tree_season.w > 0.001 && (sway > 0.0 || distance(tint, vec3(1.0)) > 0.001)"):
		problems.append("foliage.gdshader's winter snow block must skip parked cars (sway 0, tint 1): its 0.35 m cells flicker on a car roof")
	if not ProjectSettings.has_setting("shader_globals/tree_season"):
		problems.append("project.godot has no shader global tree_season")
	# 2. No season in the instance data.
	for i in 50:
		var h := fposmod(i * 0.6180339, 1.0)
		map.season = "autumn"
		var a := [map._tree_custom(i % 11, h), map._tree_colour(h)]
		map.season = "summer"
		var b := [map._tree_custom(i % 11, h), map._tree_colour(h)]
		if a != b:
			problems.append("a tree's instance data changes with the season: %s / %s" % [a, b])
			break
	# 3. The guessed kinds on the map's trees.
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	var real: Array = (data as Dictionary).get("trees3d", []) if data is Dictionary else []
	if real.is_empty():
		problems.append("no trees3d in " + MAP_PATH)
	var count := {}
	var broad := 0
	for i in range(0, real.size() - 5, 6):
		var x := float(real[i])
		var z := float(real[i + 1])
		var top := float(real[i + 2])
		var base := minf(float(real[i + 4]), top - 1.5)
		var needle := int(real[i + 5]) == 1
		var kind: int = map._tree_kind(x, z, top, float(real[i + 3]), base, needle)
		if kind != map._tree_kind(x, z, top, float(real[i + 3]), base, needle):
			problems.append("the kind at %.1f, %.1f is not the same twice" % [x, z])
		count[kind] = int(count.get(kind, 0)) + 1
		if kind < MapBuilder.TreeKind.SPRUCE:
			broad += 1
	var shares: Array[String] = []
	for name: String in kinds:
		var n: int = count.get(kinds[name], 0)
		shares.append("%s %d" % [name.to_lower(), n])
	print("check_trees: %d trees: %s" % [real.size() / 6, ", ".join(shares)])
	for row: Array in MapBuilder.TREE_POOL:
		if int(count.get(int(row[0]), 0)) == 0:
			problems.append("no tree of pool kind %d on the map" % int(row[0]))
	if broad > 0:
		var poplar := float(count.get(MapBuilder.TreeKind.POPLAR, 0)) / broad
		var birch := float(count.get(MapBuilder.TreeKind.BIRCH, 0)) / broad
		if poplar > POPLAR_MAX:
			problems.append("poplars are %.1f %% of the broadleaf trees (at most %.0f %%)" % [poplar * 100.0, POPLAR_MAX * 100.0])
		if birch > BIRCH_MAX:
			problems.append("birches are %.1f %% of the broadleaf trees (at most %.0f %%)" % [birch * 100.0, BIRCH_MAX * 100.0])
	# Change the surface in place. A sector holding the original mesh must follow both
	# directions across the Low/Medium boundary, even though neither uses fine crowns.
	var shared: ArrayMesh = map._broadleaf_mesh()
	map.broadleaf_mesh = shared
	for q: int in [Tiers.LOW, Tiers.MEDIUM, Tiers.EXPERIMENTAL, Tiers.LOW]:
		map.set_tree_detail(bool(Tiers.value(q, "fine_trees", false)), bool(Tiers.value(q, "tree_limbs", true)))
		var faces := 20 if q == Tiers.LOW else (116 if q == Tiers.EXPERIMENTAL else 56)
		if map.broadleaf_mesh != shared or shared.get_surface_count() != 1 or shared.surface_get_array_len(0) != faces * 3:
			problems.append("%s: shared broadleaf no longer submits %d faces" % [Tiers.NAMES[q], faces])
	map.free()
	await process_frame
	var require_props := "--street-props" in OS.get_cmdline_user_args()
	for prebuilt in [false, true]:
		var path := SectorStreamer.INDEX_SCENE if prebuilt else SectorStreamer.INDEX_JSON
		var available := ResourceLoader.exists(path) if prebuilt else FileAccess.file_exists(path)
		if available:
			_check_props(prebuilt, problems)
		elif require_props:
			problems.append("street prop check needs " + path)
		else:
			print("check_trees: missing %s, skipping its street prop check" % path)
	for p in problems:
		print("check_trees: PROBLEM " + p)
	if problems.is_empty():
		print("check_trees: OK")
	quit(0 if problems.is_empty() else 1)


## A street camera can see the underside. Check the faces through their winding as well as their normals.
func _check_blocks_crown(problems: Array[String]) -> void:
	var crown := BlockCity.crown()
	var vertices: PackedVector3Array = crown[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = crown[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = crown[Mesh.ARRAY_INDEX]
	var bottom := INF
	for vertex in vertices:
		bottom = minf(bottom, vertex.y)
	var area := 0.0
	for i in range(0, indices.size(), 3):
		var a := vertices[indices[i]]
		var b := vertices[indices[i + 1]]
		var c := vertices[indices[i + 2]]
		if is_equal_approx(a.y, bottom) and is_equal_approx(b.y, bottom) and is_equal_approx(c.y, bottom):
			var face := (b - a).cross(c - a)
			if face.y > 0.0 and normals[indices[i]].is_equal_approx(Vector3.DOWN):
				area += face.y * 0.5
	if indices.size() != 32 * 3 or not is_equal_approx(area, 25.0):
		problems.append("Blocks crown needs its 5 × 5 m underside, facing down, within 32 triangles")


## Build or deserialize the real sector through the streamer, after the view and budget
## have already been set. Identify each batch by its mesh, independently of its groups.
func _check_props(prebuilt: bool, problems: Array[String]) -> void:
	var label := "prebuilt" if prebuilt else "runtime"
	var streamer := SectorStreamer.new()
	streamer.prebuilt = prebuilt
	var map: MapBuilder
	if prebuilt:
		map = (load(SectorStreamer.INDEX_SCENE) as PackedScene).instantiate() as MapBuilder
	else:
		map = MapBuilder.new()
		var building := ShaderMaterial.new()
		building.shader = preload("res://shaders/building.gdshader")
		var ground := ShaderMaterial.new()
		ground.shader = preload("res://shaders/ground.gdshader")
		var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SectorStreamer.INDEX_JSON))
		map.setup_streamed(index, building, ground)
		map.note_solids = true
	streamer.map = map
	streamer.add_child(map)
	root.add_child(streamer)
	if prebuilt:
		SectorStreamer.ready_prebuilt(map)
	streamer.keys.append(PROP_SECTOR)
	streamer._sectors = Node3D.new()
	map.add_child(streamer._sectors)
	map.open_maps(streamer.keys, 1)
	map.set_city_experiments(PackedStringArray(["wholeminimap"]))
	map.update_fine(80.0, 1)
	var batches := _load_prop_batches(streamer)
	for i in PROP_MESHES.size():
		var kind: String = PROP_MESHES[i]
		var batch := batches.get(kind) as MultiMeshInstance3D
		if batch == null or batch.multimesh.instance_count == 0:
			problems.append("%s sector is missing the %s batch" % [label, kind])
			continue
		if not batch.is_in_group(&"fine_detail"):
			problems.append("%s %s is missing fine_detail" % [label, kind])
		for g in PROP_GROUPS.size():
			if batch.is_in_group(PROP_GROUPS[g]) != (i == g + 1):
				problems.append("%s %s has wrong membership of %s" % [label, kind, PROP_GROUPS[g]])
	_expect_visibility(batches, 1, label + " on arrival", problems)
	for detail: int in [2, 0, 3]:
		map.update_fine(80.0, detail)
		_expect_visibility(batches, detail, label, problems)
	var benches := batches.get("bench") as MultiMeshInstance3D
	if benches != null:
		if not prebuilt:
			var shape := benches.multimesh.mesh.get_aabb()
			for spot: Transform3D in benches.get_meta(&"r2_spots", []):
				var box := benches.global_transform * spot * shape
				if _bench_edge == Vector3.INF or box.end.x > _bench_edge.x:
					_bench_edge = Vector3(box.end.x, box.get_center().y, box.get_center().z)
		if _bench_edge == Vector3.INF:
			problems.append(label + " missing runtime bench transforms")
			streamer.free()
			return
		var edge := _bench_edge
		map.lens_benches(edge + Vector3.RIGHT * 24.9, 25.0)
		if not benches.visible:
			problems.append(label + " Blocks hid the outermost bench too soon")
		map.lens_benches(edge + Vector3.RIGHT * 26.0, 25.0)
		if benches.visible:
			problems.append(label + " Blocks kept the tree padding around benches")
		map.lens_benches(edge, 40.0)
		map.lens_benches(edge + Vector3.RIGHT * 41.0, 40.0)
		if benches.visible or not batches["bench_chopin"].visible:
			problems.append(label + " lens range hid the wrong benches")
		else:
			print("check_trees: %s sector %s, outside the lens range one batch of %d ordinary benches is hidden" % [
					label, PROP_SECTOR, benches.multimesh.instance_count])
		map.lens_benches(edge + Vector3.RIGHT * 38.0, 40.0)
		if benches.visible:
			problems.append(label + " a bench flickered inside the return margin")
		map.lens_benches(edge + Vector3.RIGHT * 35.0, 40.0)
		if not benches.visible:
			problems.append(label + " the near edge of a bench batch did not come back")
		map.lens_benches(edge + Vector3.RIGHT * 35.0, 25.0)
		if benches.visible:
			problems.append(label + " a new tier left the old range")
		map.update_fine(80.0, 0)
		map.lens_benches(edge, 25.0)
		if benches.visible:
			problems.append(label + " distance overrode the governor")
		map.update_fine(80.0, 3)
		map.lens_benches(edge + Vector3.RIGHT * 60.0, 25.0)
		map.lens_benches(Vector3.INF, 0.0)
		_expect_visibility(batches, 3, label + " back above", problems)
	map.update_fine(MapBuilder.FINE_VIEW + 1.0)
	_expect_visibility(batches, -1, label + " wide", problems)
	if map.has_street_props(3, 0):
		problems.append(label + " wide view still spends a governor step on hidden batches")
	if not map.has_loaded_street_props(2, 1):
		problems.append(label + " hidden rack vanished from the inherited detail budget")
	map.update_fine(80.0, 2)
	_expect_visibility(batches, 2, label + " narrow again", problems)
	if not map.has_street_props(2, 1):
		problems.append(label + " visible racks do not count for the governor")
	map.update_fine(80.0, 3)
	for batch: MultiMeshInstance3D in batches.values():
		batch.reparent(map)
	map.apply_city_experiments(PackedStringArray(["noprops"]))
	map.update_fine(80.0, 2)
	_expect_visibility(batches, -1, label + " noprops after Medium to Low", problems)
	if prebuilt:
		streamer._unload(PROP_SECTOR)
		_expect_visibility(_load_prop_batches(streamer), -1, label + " noprops on arrival", problems)
	streamer.free()


func _load_prop_batches(streamer: SectorStreamer) -> Dictionary:
	streamer._state[PROP_SECTOR] = {"s": SectorStreamer.QUEUED}
	streamer._load_now(PROP_SECTOR)
	var sector := streamer._state[PROP_SECTOR].get("root") as Node3D
	var batches := {}
	if sector == null:
		return batches
	for batch: MultiMeshInstance3D in sector.find_children("*", "MultiMeshInstance3D", true, false):
		if batch.multimesh == null or batch.multimesh.mesh == null:
			continue
		var mesh := batch.multimesh.mesh
		for kind: String in PROP_MESHES:
			if (streamer.prebuilt and mesh.resource_path == "res://map/shared/%s.res" % kind) \
					or (not streamer.prebuilt and mesh == streamer.map._shared.get(kind)):
				batches[kind] = batch
	return batches


func _expect_visibility(batches: Dictionary, detail: int, label: String, problems: Array[String]) -> void:
	for i in PROP_MESHES.size():
		var kind: String = PROP_MESHES[i]
		var batch := batches.get(kind) as MultiMeshInstance3D
		if batch == null or batch.is_visible_in_tree() != (i <= detail):
			problems.append("%s %s at detail %d" % [label, kind, detail])
