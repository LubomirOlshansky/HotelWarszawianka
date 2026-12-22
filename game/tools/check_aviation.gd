extends SceneTree
## Night plan C1 (docs/changes/2026-11-29-aviation-lamps.md): every tower of MapBuilder.AVIATION_H
## metres or more carries red aviation lamps at night (map_builder.gd `_aviation_lamps`), once.
##
## Builds every sector that holds a part that tall, from its file (the runtime path; the prebuilt
## sectors are baked by the same code), and takes the aviation halos each sector keeps in its own
## tile (the halos' MultiMesh drops the rest). Checks: every tower (its parts clustered as the
## builder does, over the whole map) has a lamp over its plan; no two lamps stand within 1 m (a
## site's own lamps and the generic set never both); every lamp is lifted at least 20 m; the
## count stays under MAX_LAMPS; glow.gdshader keeps a billboard instance's scale.
## Needs the sector split (tools/bake_sectors.py); no window (it reads the builder, not the MultiMesh).
##   godot --headless --path game --script res://tools/check_aviation.gd [-- --verbose]
## Prints `check_aviation: OK` (exit 0) or the problems (exit 1).

const MapBuilder := preload("res://scripts/map_builder.gd")
const MAX_LAMPS := 800
const Fakes := preload("res://tools/fakes.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")


class KitProbe extends "res://scripts/landmarks/common.gd":
	var drawn := PackedVector3Array()

	## Read the actual lamp geometry passed to the prism emitter.
	func _prism(poly: PackedVector2Array, y0: float, y1: float, _wall: Color, _roof: Color,
			_wall_mode := -1.0, _roof_mode := -1.0, _run := 0.0) -> void:
		var centre := (poly[0] + poly[2]) * 0.5
		drawn.append(Vector3(centre.x, (y0 + y1) * 0.5, centre.y))


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var verbose := "--verbose" in OS.get_cmdline_user_args()
	var bad: Array[String] = []
	_check_kit_registration(bad)
	_check_warsaw_towers(bad)
	if not FileAccess.file_exists("res://map/index.json"):
		for b in bad:
			print("  " + b)
		print("check_aviation: FAIL (no map/index.json: run tools/bake_sectors.py)")
		quit(1)
		return
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	# The tall parts of the whole map (a sector file also holds its neighbours' edges: dedupe).
	var parts := {}  # first corner -> [poly, box]
	var wanted: Array[Vector2i] = []
	for k: Array in index["sectors"]["keys"]:
		var key := Vector2i(int(k[0]), int(k[1]))
		var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(MapBuilder.SECTOR_DIR + "%d_%d.json" % [key.x, key.y]))
		if not file is Dictionary:
			continue
		var tall := false
		for bld: Dictionary in (file as Dictionary).get("buildings", []):
			var flat: Array = bld["p"]
			if float(bld["h"]) < MapBuilder.AVIATION_H or flat.size() < 6 or bld.has("br") or str(bld.get("u", "")) == "none":
				continue
			var poly := PackedVector2Array()
			for i in range(0, flat.size() - 1, 2):
				poly.append(Vector2(flat[i], flat[i + 1]))
			parts[Vector2(flat[0], flat[1])] = [poly, MapBuilder._poly_box(poly)]
			tall = true
		if tall:
			wanted.append(key)
	var builder: Node3D = MapBuilder.new()
	root.add_child(builder)
	builder.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var lamps: Array[Vector3] = []
	var site_lamps := 0
	for key in wanted:
		var sector: Node3D = builder.build_sector(key)
		sector.free()
		var tile := Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2(MapBuilder.SECTOR, MapBuilder.SECTOR))
		var heads := {}
		for t: Transform3D in builder._av_heads:
			var o := t.origin
			heads[o] = int(heads.get(o, 0)) + 1
			if tile.has_point(Vector2(o.x, o.z)):
				lamps.append(o)
		for p: Vector3 in builder._marks.aviation_for_halos():
			if tile.has_point(Vector2(p.x, p.z)):
				if heads.get(p, 0) != 1:
					bad.append("site lamp at %s needs one halo in sector %s" % [p, key])
				site_lamps += 1
	# The towers: the parts clustered as `_aviation_lamps` does (boxes grown by AVIATION_GAP).
	var list: Array = parts.values()
	var up := range(list.size())
	var find := func(i: int) -> int:
		while up[i] != i:
			i = up[i]
		return i
	for i in list.size():
		var bi: Rect2 = (list[i][1] as Rect2).grow(MapBuilder.AVIATION_GAP)
		for j in range(i + 1, list.size()):
			if bi.intersects(list[j][1] as Rect2):
				var ri: int = find.call(i)
				var rj: int = find.call(j)
				if ri != rj:
					up[maxi(ri, rj)] = mini(ri, rj)
	var towers := {}
	for i in list.size():
		var r: int = find.call(i)
		towers[r] = (towers[r] as Rect2).merge(list[i][1]) if towers.has(r) else list[i][1]
	var dark := 0
	for r: int in towers:
		var reach: Rect2 = (towers[r] as Rect2).grow(20.0)
		var found := false
		for o in lamps:
			if reach.has_point(Vector2(o.x, o.z)):
				found = true
				break
		if not found:
			dark += 1
			if verbose or dark <= 10:
				bad.append("a tower at %s (%.0f x %.0f m) has no aviation lamp" % [(towers[r] as Rect2).get_center().round(),
						(towers[r] as Rect2).size.x, (towers[r] as Rect2).size.y])
	for i in lamps.size():
		var o := lamps[i]
		if o.y - builder.terrain_height(o.x, o.z) < 20.0:
			bad.append("a lamp at %s stands %.1f m over the ground" % [o.round(), o.y - builder.terrain_height(o.x, o.z)])
		for j in range(i + 1, lamps.size()):
			if Vector2(o.x, o.z).distance_to(Vector2(lamps[j].x, lamps[j].z)) < 1.0 and absf(o.y - lamps[j].y) < 3.0:
				bad.append("two lamps at %s" % o.round())
	if lamps.size() > MAX_LAMPS:
		bad.append("%d lamps, over %d" % [lamps.size(), MAX_LAMPS])
	var glow := FileAccess.get_file_as_string("res://shaders/glow.gdshader")
	if not glow.contains("small_px"):
		bad.append("glow.gdshader no longer keeps a billboard's scale (the aviation halos would be street-lamp size)")
	builder.free()
	print("aviation lamps: %d towers of %.0f m or more, %d lamps (%d of them the sites' own), %d sectors built" % [towers.size(),
			MapBuilder.AVIATION_H, lamps.size(), site_lamps, wanted.size()])
	if bad.is_empty():
		print("check_aviation: OK")
		quit(0)
	else:
		for b in bad:
			print("  " + b)
		print("check_aviation: FAIL")
		quit(1)


## Every kit lamp has one halo at the drawn centre, including across repeated kit calls.
func _check_kit_registration(bad: Array[String]) -> void:
	var kit := KitProbe.new()
	var points: Array[Vector3] = [Vector3(20, 60, 40), Vector3(30, 65, 40)]
	kit.kit_aviation(points, 0.55)
	kit.kit_aviation([points[0]], 0.5)
	var a := Vector2(points[0].x, points[0].z)
	kit._red_lamp(PackedVector2Array([a + Vector2(-1, -1), a + Vector2(1, -1),
			a + Vector2(1, 1), a + Vector2(-1, 1)]), 59.5, 60.5)
	if kit.drawn.size() != points.size() or kit.aviation.size() != points.size():
		bad.append("aviation kit must draw and register each distinct lamp once")
	var builder := MapBuilder.new()
	builder.data = {"buildings": [{"p": [16.0, 36.0, 24.0, 36.0, 24.0, 44.0, 16.0, 44.0], "h": 62.0}]}
	builder._aviation_lamps(PackedVector3Array())
	if builder._av_heads.size() != 1 or not Vector2(builder._av_heads[0].origin.x, builder._av_heads[0].origin.z).is_equal_approx(a):
		bad.append("expected a fallback head at the fixture tower")
	builder._aviation_lamps(kit.aviation)
	if builder._av_heads.size() != kit.drawn.size():
		bad.append("an automatic head survived next to registered kit heads")
	for centre in kit.drawn:
		var matches := 0
		for head: Transform3D in builder._av_heads:
			if head.origin.distance_to(centre) < 0.001:
				matches += 1
		if matches != 1:
			bad.append("kit lamp at %s has %d halos" % [centre, matches])
	builder.free()


## Warsaw Towers' mesh lamps are registered for accounting. Its baseline automatic head path
## must see the same input it had before the kit heads were registered.
func _check_warsaw_towers(bad: Array[String]) -> void:
	var map := Fakes.BuilderMap.new()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if data is Dictionary:
		var marks: RefCounted = load("res://scripts/landmarks.gd").new(map, data)
		marks.build(MeshProbe.Recorder.new(), Rect2(), "warsaw_towers")
		if marks.aviation.size() != 2 or not marks.aviation_for_halos().is_empty():
			bad.append("Warsaw Towers must record both kit heads and retain its automatic halo inputs")
	else:
		bad.append("missing centrum.json for Warsaw Towers aviation")
	map.free()
