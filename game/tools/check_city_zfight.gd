extends SceneTree
## PT-82 (F 2026-12-03, the flicker by KEBAB U KEMALA): no two OpenStreetMap building faces the
## city draws lie in one plane facing the same way (the depth test then picks a winner per pixel, a
## different one every frame, and the windows blink). OpenStreetMap maps a stepped block as parts
## that each stand from the ground, so map_builder.gd's `_emit_osm_walls` gives a stretch two walls
## share to one of them and `_emit_osm_roofs` sinks a roof under another at its height.
##
## Two parts:
##   1. pure: three parts of a stepped block (7.6, 14.2 and 20.8 m, one street front, the shape at
##      Kemal's) through `_emit_osm_walls`: no two pieces share a plane and their union is the
##      front exactly (no hole, nothing drawn twice);
##   2. the map: the sectors in SECTORS (or `-- --all`, the whole map, or `-- --sectors=i_j,...`)
##      built on the runtime path with the builder's face log on; every pair of logged walls
##      within PLANE of one plane, facing the same way, overlapping more than AREA m², and every
##      pair of logged flat roofs within PLANE in height overlapping more than AREA, fails.
## `-- --old` builds with the sharing off (every face whole, as before the fix): it must FAIL,
## which shows the check sees the bug.
## Needs a renderer and the sector split (tools/bake_sectors.py): a window opens.
##   godot --path game --resolution 320x180 --script res://tools/check_city_zfight.gd [-- --all|--sectors=..|--old]
## Prints `check_city_zfight: OK` (exit 0) or the faces that fight (exit 1).

const MapBuilder := preload("res://scripts/map_builder.gd")
## Kemal's sector (Aleje Jerozolimskie by Żelazna) first, then the busiest sectors of OSM buildings
## in the centre, Wola, Mokotów and Praga (measured 2026-12-03).
const SECTORS := ["-4_1", "-1_0", "-1_-1", "-2_0", "-3_1", "-2_1", "0_0", "-3_0"]
## A face this close to another's plane shares it (MeshProbe.ZFIGHT_PLANE; an ortho depth
## buffer tells 2 cm apart at any distance the camera draws).
const PLANE := 0.02
const FACING := 0.9995
## m² of overlap that flickers (MeshProbe.ZFIGHT_AREA).
const AREA := 0.01
const CELL := 16.0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var bad := _pure()
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var keys: Array = []
	if "--all" in args:
		for k: Array in index["sectors"]["keys"]:
			keys.append("%d_%d" % [int(k[0]), int(k[1])])
	else:
		keys = SECTORS.duplicate()
	for a in args:
		if a.begins_with("--sectors="):
			keys = Array(a.trim_prefix("--sectors=").split(","))
	var parts: Node3D = MapBuilder.new()
	root.add_child(parts)
	parts.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	parts.log_osm_faces = true
	parts.share_osm_planes = not "--old" in args
	var walls_n := 0
	var roofs_n := 0
	for key: String in keys:
		var ij := key.split("_")
		parts.osm_wall_log.clear()
		parts.osm_roof_log.clear()
		var sector: Node3D = parts.build_sector(Vector2i(int(ij[0]), int(ij[1])))
		walls_n += parts.osm_wall_log.size()
		roofs_n += parts.osm_roof_log.size()
		var w := _wall_fights(parts.osm_wall_log)
		var r := _roof_fights(parts.osm_roof_log)
		if w.size() + r.size() > 0:
			bad += w.size() + r.size()
			print("  sector %s: %d walls and %d roofs share a plane, first at %s" % [key, w.size(), r.size(), str((w + r)[0])])
		sector.free()
	parts.free()
	if bad == 0:
		print("check_city_zfight: OK (the stepped block's three parts; %d sectors: %d wall pieces, %d roofs, none in another's plane)" % [keys.size(), walls_n, roofs_n])
		quit(0)
	else:
		print("check_city_zfight: FAIL (%d faces share a plane with another)" % bad)
		quit(1)


## Part 1: the stepped block's front, by hand.
func _pure() -> int:
	var mb: Node3D = MapBuilder.new()
	mb.log_osm_faces = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := Vector3(0.0, 0.0, 1.0)
	var walls: Array[MapBuilder.OsmWall] = []
	# One front along z = 0, x 0..60: the 20.8 m part over x 10..60, the 14.2 m one over 0..40 and
	# the 7.6 m one over 0..60 (the shapes at Kemal's, all from the ground).
	for spec: Array in [[10.0, 60.0, 20.8], [0.0, 40.0, 14.2], [0.0, 60.0, 7.6]]:
		walls.append(MapBuilder.OsmWall.new(Vector2(spec[0], 0.0), Vector2(spec[1], 0.0), n, -0.4, spec[2],
				Color.GRAY, Color.WHITE, Vector2(0.0, 0.0), Vector2(spec[1] - spec[0], spec[2]), Vector2(0.3, spec[2])))
	mb._emit_osm_walls(st, walls)
	var bad := 0
	var fights := _wall_fights(mb.osm_wall_log)
	if not fights.is_empty():
		print("  pure: the stepped front's pieces share a plane at %s" % str(fights[0]))
		bad += 1
	var area := 0.0
	for w: Array in mb.osm_wall_log:
		area += (w[1] as Vector2).distance_to(w[0]) * (float(w[4]) - float(w[3]))
	# The union: 0..10 up to 14.2, 10..60 up to 20.8 (from -0.4).
	var want := 10.0 * 14.6 + 50.0 * 21.2
	if absf(area - want) > 0.01:
		print("  pure: the stepped front's pieces cover %.2f m², the front is %.2f m² (a hole or a double)" % [area, want])
		bad += 1
	# A whole wall nobody shares is drawn exactly as before (two triangles, its own corners).
	var lone := SurfaceTool.new()
	lone.begin(Mesh.PRIMITIVE_TRIANGLES)
	mb.osm_wall_log.clear()
	mb._emit_osm_walls(lone, [walls[0]] as Array[MapBuilder.OsmWall])
	if mb.osm_wall_log.size() != 1 or mb.osm_wall_log[0][0] != walls[0].a or mb.osm_wall_log[0][1] != walls[0].b:
		print("  pure: a lone wall was not drawn whole")
		bad += 1
	# Three roofs at one height, overlapping in a chain: no two left in one plane.
	mb.osm_roof_log.clear()
	var sq := func(x: float) -> PackedVector2Array:
		return PackedVector2Array([Vector2(x, 0), Vector2(x + 10, 0), Vector2(x + 10, 10), Vector2(x, 10)])
	mb._emit_osm_roofs(st, [[sq.call(0.0), 20.8, 0.0, Color.RED, Vector2(0.3, -1)],
			[sq.call(5.0), 20.8, 6.6, Color.RED, Vector2(0.3, -1)], [sq.call(9.0), 20.8, 6.6, Color.RED, Vector2(0.3, -1)]])
	var rf := _roof_fights(mb.osm_roof_log)
	if not rf.is_empty():
		print("  pure: chained roofs at one height still share a plane at %s" % str(rf[0]))
		bad += 1
	mb.free()
	return bad


## Pairs of logged wall pieces in one plane, facing the same way, overlapping > AREA: their spots.
func _wall_fights(log: Array) -> Array:
	var grid := {}
	var out := []
	for k in log.size():
		var w: Array = log[k]
		var a: Vector2 = w[0]
		var b: Vector2 = w[1]
		var box := Rect2(a, Vector2.ZERO).expand(b)
		var seen := {}
		for ix in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
			for iz in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
				var c := Vector2i(ix, iz)
				for j: int in grid.get(c, []):
					if seen.has(j):
						continue
					seen[j] = true
					var o: Array = log[j]
					var nn: Vector2 = w[2]
					if nn.dot(o[2]) < FACING:
						continue
					if absf(((o[0] as Vector2) - a).dot(nn)) > PLANE or absf(((o[1] as Vector2) - a).dot(nn)) > PLANE:
						continue
					var length := a.distance_to(b)
					if length < 0.001:
						continue
					var dir := (b - a) / length
					var s0 := maxf(0.0, minf(((o[0] as Vector2) - a).dot(dir), ((o[1] as Vector2) - a).dot(dir)))
					var s1 := minf(length, maxf(((o[0] as Vector2) - a).dot(dir), ((o[1] as Vector2) - a).dot(dir)))
					var hgt := minf(float(w[4]), float(o[4])) - maxf(float(w[3]), float(o[3]))
					if s1 - s0 > 0.0 and hgt > 0.0 and (s1 - s0) * hgt > AREA:
						if OS.get_cmdline_user_args().has("--verbose"):
							print("    wall ", w, " vs ", o)
						out.append(Vector3((a.x + b.x) * 0.5, maxf(float(w[3]), float(o[3])), (a.y + b.y) * 0.5))
				if not grid.has(c):
					grid[c] = []
				(grid[c] as Array).append(k)
	return out


## Pairs of logged roofs within PLANE in height overlapping > AREA: their spots.
func _roof_fights(log: Array) -> Array:
	var grid := {}
	var out := []
	for k in log.size():
		var poly: PackedVector2Array = log[k][0]
		var y := float(log[k][1])
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		var seen := {}
		for ix in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
			for iz in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
				var c := Vector2i(ix, iz)
				for j: int in grid.get(c, []):
					if seen.has(j) or absf(float(log[j][1]) - y) > PLANE:
						continue
					seen[j] = true
					var area := 0.0
					for piece in Geometry2D.intersect_polygons(poly, log[j][0]):
						area += absf(MapBuilder._poly_area(piece))
					if area > AREA:
						if OS.get_cmdline_user_args().has("--verbose"):
							print("    roof ", log[k], " vs ", log[j], " area ", area)
						out.append(Vector3(box.get_center().x, y, box.get_center().y))
				if not grid.has(c):
					grid[c] = []
				(grid[c] as Array).append(k)
	return out
