extends SceneTree
## Trees thread (F, 2026-11-15, Fable's review F13): the trees' kinds, their table and the season
## rule, without building the city (the quick group: only the committed centrum.json).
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
##   godot --headless --path game --script res://tools/check_trees.gd

const MapBuilder := preload("res://scripts/map_builder.gd")
const Tiers := preload("res://scripts/tiers.gd")
const MAP_PATH := "res://map/centrum.json"
const POPLAR_MAX := 0.04
const BIRCH_MAX := 0.08


func _initialize() -> void:
	var problems: Array[String] = []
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
	await process_frame
	root.add_child(map)
	_check_props(map, problems)
	map.free()
	for p in problems:
		print("check_trees: PROBLEM " + p)
	if problems.is_empty():
		print("check_trees: OK")
	quit(0 if problems.is_empty() else 1)


## Exercise the real batch writer with one transform per kind, including a protected fine
## prop like the Chopin bench. A late tile follows both zoom and budget, in either order.
func _check_props(map: MapBuilder, problems: Array[String]) -> void:
	map._out = map
	var mesh := BoxMesh.new()
	var spots: Array[Transform3D] = [Transform3D.IDENTITY]
	var batches: Array[Node3D] = []
	for detail in range(MapBuilder.STREET_GROUPS.size() + 1):
		map._props(mesh, null, [], 0.0, [], true, [], spots, &"prop", detail)
		batches.append(map.get_child(-1) as Node3D)
	for detail: int in [2, 1, 0, 3]:
		map.update_fine(80.0, detail)
		for i in batches.size():
			var batch := batches[i]
			if batch.visible != (i <= detail):
				problems.append("street batch %d at detail %d" % [i, detail])
			batch.visible = true
			map.apply_fine(batch)
			if batch.visible != (i <= detail):
				problems.append("new sector batch %d at detail %d" % [i, detail])
	map.update_fine(MapBuilder.FINE_VIEW + 1.0)
	if map.has_street_props(3, 0) or batches[0].visible:
		problems.append("wide view still spends a governor step on hidden batches")
	if not map.has_loaded_street_props(2, 1):
		problems.append("a hidden rack batch vanished from the inherited detail budget")
	map.update_fine(80.0, 2)
	if not batches[0].visible or batches[3].visible or not map.has_street_props(2, 1):
		problems.append("narrow Low lost a protected prop or restored the bins")
