extends SceneTree
## The ground floors the building shader draws start at the pavement (F, 2026-12-31, Hoża: "the ground floor is
## sunk into the ground; find out why, and it must happen nowhere any more"). Doors, shops and windows are drawn up
## from UV.y = 0, so on every wall that faces a street the height of that line is held against the pavement 1.2 m in
## front of it, in metres of wall, for the plain houses, the modelled street blocks and the photo fronts alike.
## Openings with a mesh of their own are check_entrances.gd's and check_site_ground.gd's.
##   godot --headless --path game --script res://tools/check_floor_level.gd [-- --only=X,Z] [--list=FILE]
## The same walk over the meshes counts the open wedges in the asphalt: at a gentle bend the pieces of a street's strip
## left a gap on its outer side, a thin pale line across the street from behind the car (map_builder.gd _bend_wedge).
## Reads the prebuilt sectors (tools/bake_city.gd). --list writes the worst walls, one row a wall.
## BURIED_SHARE may only fall: on a slope the uphill end of a level floor always lies a little under its street.

const MapBuilder := preload("res://scripts/map_builder.gd")
const INDEX_PATH := "res://map/index.json"
const SECTORS := "res://map/sectors/"
const DEEP := 0.35           # m under the pavement: a door loses its foot
const LOST := 1.0            # m: the door is a hatch
const BURIED_SHARE := 0.04
const LOST_SHARE := 0.012
const OPEN_BENDS := 0        # bends of the streets with a gap, may only fall
const L_ROAD := 6.0
const PLAIN_STONE := 3.0     # facade_kit.gd M_STONE: a plinth or a pier; nothing is drawn on it, so it may go down
const PANE := 15.0           # M_PANE: glass with a mesh of its own (check_entrances.gd)
const STREET := 24.0         # a street this near in front makes the wall a street wall

var map: Node3D
var roads := {}
var total := 0.0
var bins := PackedFloat64Array()   # metres of wall by 0.1 m of burial, from -3 to 3
var walls: Array = []
var bends: Dictionary[Vector2i, Array] = {}   # 4 m cells: the middle of each bend's outer gap still without asphalt
var bend_count := 0


func _initialize() -> void:
	map = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH)), ShaderMaterial.new(), ShaderMaterial.new())
	bins.resize(61)


func _process(_dt: float) -> bool:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	for r: Dictionary in data["roads"]:
		if r["k"] in ["service", "track"]:
			continue
		var p: Array = r["p"]
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			for k in int(a.distance_to(b) / 3.0) + 1:
				roads[Vector2i((a.move_toward(b, k * 3.0) / 4.0).floor())] = true
			if i > 0 and not r.has("wv") and not r.has("hide") and not r.get("bridge", false):
				_bend(Vector2(p[i - 2], p[i - 1]), a, b, float(r["w"]) * 0.5)
	var only := ""
	var list := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			only = "s_%s_%s.scn" % Array(arg.trim_prefix("--only=").split(","))
		if arg.begins_with("--list="):
			list = arg.trim_prefix("--list=")
	var files := 0
	for file in DirAccess.get_files_at(SECTORS):
		if not file.begins_with("s_") or not file.ends_with(".scn") or (only != "" and file != only):
			continue
		var scene := load(SECTORS + file) as PackedScene
		if scene == null:
			continue
		files += 1
		var n := scene.instantiate()
		_scan(n, Transform3D.IDENTITY)
		n.free()
	var deep := 0.0
	var lost := 0.0
	var line := ""
	for i in bins.size():
		var at := (i - 30) * 0.1
		deep += bins[i] if at >= DEEP else 0.0
		lost += bins[i] if at >= LOST else 0.0
		if i % 5 == 0:
			var sum := 0.0
			for k in range(i, mini(i + 5, bins.size())):
				sum += bins[k]
			line += " %+.1f:%.1f%%" % [at, 100.0 * sum / maxf(total, 1.0)]
	print("floor level: %d sectors, %.1f km of street walls; m under the pavement%s" % [files, total / 1000.0, line])
	print("floor level: over %.2f m under it %.2f %% (at most %.1f), over %.1f m %.2f %% (at most %.1f)" % [
			DEEP, 100.0 * deep / maxf(total, 1.0), 100.0 * BURIED_SHARE, LOST, 100.0 * lost / maxf(total, 1.0), 100.0 * LOST_SHARE])
	var open := 0
	for cell: Array in bends.values():
		open += cell.size()
	print("floor level: %d of %d gentle bends with a gap in the asphalt (at most %d)" % [open, bend_count, OPEN_BENDS])
	if list != "":
		var gaps := FileAccess.open(list + ".bends", FileAccess.WRITE)
		for cell: Array in bends.values():
			for q: Vector2 in cell:
				gaps.store_line("%.1f\t%.1f" % [q.x, q.y])
		walls.sort_custom(func(a: Array, b: Array) -> bool: return a[0] * a[1] > b[0] * b[1])
		var f := FileAccess.open(list, FileAccess.WRITE)
		for w: Array in walls:
			f.store_line("%.2f\t%.1f\t%.1f\t%.1f\t%.3f" % w)
	var ok := files > 0 and total > 0.0 and deep <= total * BURIED_SHARE and lost <= total * LOST_SHARE \
			and (open <= OPEN_BENDS or only != "")
	print("check_floor_level: %s" % ("OK" if ok else "FAILED (run with --list=FILE for the walls)"))
	quit(0 if ok else 1)
	return true


func _scan(n: Node, up: Transform3D) -> void:
	var at := up * (n as Node3D).transform if n is Node3D else up
	if n is MeshInstance3D and (n as MeshInstance3D).mesh is ArrayMesh:
		var mesh := (n as MeshInstance3D).mesh as ArrayMesh
		for s in mesh.get_surface_count():
			if mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES or not mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_TEX_UV2:
				continue
			var a := mesh.surface_get_arrays(s)
			_asphalt(at, a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array())
			_walls(at, a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_TEX_UV2],
					a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array())
	for c in n.get_children():
		_scan(c, at)


## Notes the middle of the gap a square joint at `b` leaves on the outside of a gentle bend (over 3 cm wide).
func _bend(a: Vector2, b: Vector2, c: Vector2, half: float) -> void:
	var d0 := (b - a).normalized()
	var d1 := (c - b).normalized()
	if absf(d0.angle_to(d1)) > 0.12 or (d0 - d1).length() * half < 0.03:
		return
	var at := b + (d0 - d1).normalized() * half * 0.9
	bend_count += 1
	(bends.get_or_add(Vector2i((at / 4.0).floor()), []) as Array).append(at)


## Takes the bends an asphalt triangle covers off the list.
func _asphalt(at: Transform3D, v: PackedVector3Array, uv: PackedVector2Array, index: PackedInt32Array) -> void:
	for t in range(0, (index.size() if not index.is_empty() else v.size()) - 2, 3):
		var i := index[t] if not index.is_empty() else t
		if uv[i].y != L_ROAD:
			continue
		var tri := PackedVector2Array()
		for k in 3:
			var q := at * v[index[t + k] if not index.is_empty() else t + k]
			tri.append(Vector2(q.x, q.z))
		var box := Rect2(tri[0], Vector2.ZERO).expand(tri[1]).expand(tri[2])
		for x in range(floori(box.position.x / 4.0), floori(box.end.x / 4.0) + 1):
			for y in range(floori(box.position.y / 4.0), floori(box.end.y / 4.0) + 1):
				var cell: Array = bends.get(Vector2i(x, y), [])
				for k in range(cell.size() - 1, -1, -1):
					if Geometry2D.point_is_inside_triangle(cell[k], tri[0], tri[1], tri[2]):
						cell.remove_at(k)


## The lower edges of the drawn walls (UV2.y is a wall's top; 0 where the shader draws nothing).
func _walls(at: Transform3D, v: PackedVector3Array, nrm: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array,
		index: PackedInt32Array) -> void:
	for t in range(0, (index.size() if not index.is_empty() else v.size()) - 2, 3):
		var q := [index[t], index[t + 1], index[t + 2]] if not index.is_empty() else [t, t + 1, t + 2]
		var kind := uv2[q[0]].x
		if kind == PLAIN_STONE or kind >= PANE and kind < PANE + 1.0:
			continue
		if uv2[q[0]].y < 3.0 or absf(nrm[q[0]].y) > 0.2 or uv[q[0]].x < -0.5 and uv[q[0]].y < -0.5:
			continue
		var edge := floor_segment(v, uv, q)
		if edge.size() != 2:
			continue
		var a := at * edge[0]
		var b := at * edge[1]
		var length := Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
		if length < 0.03:
			continue
		var n := at.basis * nrm[q[0]]
		var out := Vector2(n.x, n.z).normalized()
		var line := _floor_line(at, v, uv, q)
		var mid := Vector2(a.x + b.x, a.z + b.z) * 0.5
		var street := false
		for d in range(4, int(STREET), 3):
			street = street or roads.has(Vector2i(((mid + out * d) / 4.0).floor()))
		if not street:
			continue
		var steps := maxi(1, ceili(length / 4.0))
		var worst := 0.0
		for i in steps:
			var p := Vector2(a.x, a.z).lerp(Vector2(b.x, b.z), (i + 0.5) / steps) + out * 1.2
			var under: float = map.terrain_height(p.x, p.y) - line
			total += length / steps
			bins[clampi(roundi(under * 10.0) + 30, 0, 60)] += length / steps
			worst = maxf(worst, under)
		if worst >= DEEP:
			walls.append([worst, length, mid.x, mid.y, uv2[q[0]].x])


## Height of UV.y = 0. A house cut out of a long wall fits its storeys by stretching UV.y (facade_sections.gd
## uv_height), so a corner's height less its UV.y is off by that stretch: the triangle's own scale carries it down.
static func _floor_line(at: Transform3D, v: PackedVector3Array, uv: PackedVector2Array, tri: Array) -> float:
	var low: int = tri[0]
	var high: int = tri[0]
	for i: int in tri:
		low = i if uv[i].y < uv[low].y else low
		high = i if uv[i].y > uv[high].y else high
	var y0 := (at * v[low]).y
	var rise := uv[high].y - uv[low].y
	return y0 - uv[low].y * (((at * v[high]).y - y0) / rise if rise > 0.01 else 1.0)


## Intersect the drawn triangles with the inherited UV.y = 0 line. Clipping a facade
## can leave only one foot vertex on an individual triangle. Use both crossings so the
## check counts the full floor line, including the pieces at section boundaries.
static func floor_segment(v: PackedVector3Array, uv: PackedVector2Array, tri: Array) -> PackedVector3Array:
	var edge := PackedVector3Array()
	var high := maxf(uv[tri[0]].y, maxf(uv[tri[1]].y, uv[tri[2]].y))
	if high <= 0.0:
		return edge
	var low := minf(uv[tri[0]].y, minf(uv[tri[1]].y, uv[tri[2]].y))
	if low > 1.0:
		return edge
	var y := maxf(low, 0.0)
	for i in 3:
		var a: int = tri[i]
		var b: int = tri[(i + 1) % 3]
		var ya := uv[a].y
		var yb := uv[b].y
		if ya == y:
			edge.append(v[a])
		elif (ya < y and yb > y) or (ya > y and yb < y):
			edge.append(v[a].lerp(v[b], (y - ya) / (yb - ya)))
	return edge
