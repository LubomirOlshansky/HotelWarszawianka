extends SceneTree
## Where the DRAWN ground floor stands at each front spot (fronts study, 2026-12-11). The map's
## outline is not where a modelled site draws its wall: at MDM and Nowowiejska the shop glass is
## 1 to 3 m off the outline, so a front placed on the outline vanishes inside the building or floats
## in front of it. This tool loads the prebuilt sectors (map/sectors, made by bake_city.gd), reads
## their triangles, and shoots level rays from the street at each spot of tools/front_slots.py's
## survey (slots.json): along the wall every STEP m and at each height in HEIGHTS, it records how
## far the first drawn surface stands from the outline (+ proud of it, - set back) and the part
## code it hit (Models: 12 shop glass, 14 shop frame, 5 lit window...).
## From the profile it names the ground floor: "wall" (one face near the outline), "arcade"
## (set back at walking height, flush above), "bays" (piers and openings alternate), "none"
## (nothing drawn within REACH behind the outline). Writes walls.json next to slots.json.
##   godot --headless --path game --script res://tools/front_walls.gd -- --slots=PATH [--out=PATH]

var HEIGHTS := [0.9, 1.7, 2.6, 3.6, 5.2]   ## --heights=a,b,... for a vertical scan (the summary reads the 2nd and 5th)
const STEP := 0.5
const OUT := 5.0      ## the rays start this far in front of the outline (less where the pavement is narrower)
const REACH := 9.0    ## and look this far behind it
const CELL := 4.0
## Glass in building.gdshader's codes (facade_kit.gd): M_PAVILION lit glass, M_GLASS curtain wall,
## M_PANE a modelled block's pane. The host's ground-floor glass is what a front must line up with.
const GLASS_CODES := [8, 12, 15]
const BAY_STEP := 0.05   ## the bay scan along the wall at walking height
const BAY_REACH := 1.5   ## and this far past each end, so a bay cut by the spot's end is whole
const SECTOR := 512.0

var _pos := PackedVector3Array()
var _code := PackedFloat32Array()   ## one per triangle
var _src := PackedInt32Array()      ## one per triangle: index into _srcs
var _srcs: Array[String] = []       ## what drew it: node name and material
var _grid := {}   ## Vector2i cell -> Array of triangle indexes (Arrays: a packed array in a Dictionary is copied)
var _gpos := PackedVector3Array()   ## ground triangles (the terrain is not flat: Śródmieście lies 8-11 m up)
var _ggrid := {}


func _initialize() -> void:
	var slots_path := ""
	var out_path := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--slots="):
			slots_path = a.trim_prefix("--slots=")
		elif a.begins_with("--heights="):
			HEIGHTS = Array(a.trim_prefix("--heights=").split(",")).map(func(v: String) -> float: return float(v))
		elif a.begins_with("--out="):
			out_path = a.trim_prefix("--out=")
	var slots: Variant = JSON.parse_string(FileAccess.get_file_as_string(slots_path))
	if not slots is Dictionary:
		print("front_walls: no slots file (--slots=PATH)")
		quit(1)
		return
	if out_path == "":
		out_path = slots_path.get_base_dir().path_join("walls.json")
	var spots: Array = slots.spots
	var keys := {}
	for s: Dictionary in spots:
		var at: Array = s.at
		for dx: float in [-20.0, 20.0]:
			for dz: float in [-20.0, 20.0]:
				keys[Vector2i(floori((at[0] + dx) / SECTOR), floori((at[1] + dz) / SECTOR))] = true
	for k: Vector2i in keys:
		_load_sector(k)
	print("front_walls: %d sectors, %d triangles, %d ground, keys %s, near %d" % [keys.size(), _code.size(), _gpos.size() / 3, str(keys.keys()), _tris_near(Vector2(spots[0].at[0], spots[0].at[1]), 10.0).size()])
	var rows := []
	var kinds := {}
	for s: Dictionary in spots:
		var r := _probe(s)
		rows.append(r)
		kinds[r.kind] = kinds.get(r.kind, 0) + 1
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"heights": HEIGHTS, "step": STEP, "spots": rows}, " "))
	f.close()
	print("front_walls: %s -> %s" % [str(kinds), out_path])
	quit(0)


func _load_sector(k: Vector2i) -> void:
	var path := "res://map/sectors/s_%d_%d.scn" % [k.x, k.y]
	if not ResourceLoader.exists(path):
		return
	var root: Node = (load(path) as PackedScene).instantiate()
	_collect(root, Transform3D.IDENTITY)
	root.free()


func _collect(n: Node, parent: Transform3D) -> void:
	var xf := parent
	if n is Node3D:
		xf = parent * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m := (n as MeshInstance3D).mesh
		var mat: Material = (n as MeshInstance3D).material_override
		if String(n.name).begins_with("ChainFronts") or (mat != null and mat.resource_path.get_file() == "chain_front.res"):
			pass   # the chain stores' own fronts (map_builder `_build_chain_fronts`): measure the host, never them
		elif mat != null and str(mat).contains("ground.res"):
			_add_ground(m, xf)
		else:
			_srcs.append("%s %s" % [n.name, (mat.resource_path.get_file() if mat != null else "surf:" + (str(m.surface_get_material(0).resource_path.get_file()) if m.surface_get_material(0) != null else "none"))])
			_add_mesh(m, xf)
	elif n is MultiMeshInstance3D and String(n.name) == "Panels":
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm != null and mm.mesh != null:
			_srcs.append("Panels")
			for i in mm.instance_count:
				_add_mesh(mm.mesh, xf * mm.get_instance_transform(i))
	for c in n.get_children():
		_collect(c, xf)


func _add_mesh(mesh: Mesh, xf: Transform3D) -> void:
	for si in mesh.get_surface_count():
		if mesh.surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr := mesh.surface_get_arrays(si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var uv2: Variant = arr[Mesh.ARRAY_TEX_UV2]
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		var n_tri := (idx as PackedInt32Array).size() / 3 if idx != null else v.size() / 3
		for t in n_tri:
			var i0 := t * 3
			var a: int = (idx as PackedInt32Array)[i0] if idx != null else i0
			var b: int = (idx as PackedInt32Array)[i0 + 1] if idx != null else i0 + 1
			var c: int = (idx as PackedInt32Array)[i0 + 2] if idx != null else i0 + 2
			var pa := xf * v[a]
			var pb := xf * v[b]
			var pc := xf * v[c]
			if minf(pa.y, minf(pb.y, pc.y)) > 25.0:
				continue   # high above any ground floor (the ground lies 8-11 m up)
			var ti := _code.size()
			_pos.append(pa)
			_pos.append(pb)
			_pos.append(pc)
			var code := -1.0
			if uv2 != null and (uv2 as PackedVector2Array).size() > a:
				code = (uv2 as PackedVector2Array)[a].x
			_code.append(code)
			_src.append(_srcs.size() - 1)
			var x0 := floori(minf(pa.x, minf(pb.x, pc.x)) / CELL)
			var x1 := floori(maxf(pa.x, maxf(pb.x, pc.x)) / CELL)
			var z0 := floori(minf(pa.z, minf(pb.z, pc.z)) / CELL)
			var z1 := floori(maxf(pa.z, maxf(pb.z, pc.z)) / CELL)
			if (x1 - x0 + 1) * (z1 - z0 + 1) > 400:
				continue   # a huge ground sheet: never a wall
			for gx in range(x0, x1 + 1):
				for gz in range(z0, z1 + 1):
					var key := Vector2i(gx, gz)
					if not _grid.has(key):
						_grid[key] = []
					(_grid[key] as Array).append(ti)


func _add_ground(mesh: Mesh, xf: Transform3D) -> void:
	var faces := mesh.get_faces()
	for i in range(0, faces.size(), 3):
		var pa := xf * faces[i]
		var pb := xf * faces[i + 1]
		var pc := xf * faces[i + 2]
		var ti := _gpos.size() / 3
		_gpos.append(pa)
		_gpos.append(pb)
		_gpos.append(pc)
		var x0 := floori(minf(pa.x, minf(pb.x, pc.x)) / CELL)
		var x1 := floori(maxf(pa.x, maxf(pb.x, pc.x)) / CELL)
		var z0 := floori(minf(pa.z, minf(pb.z, pc.z)) / CELL)
		var z1 := floori(maxf(pa.z, maxf(pb.z, pc.z)) / CELL)
		if (x1 - x0 + 1) * (z1 - z0 + 1) > 400:
			continue
		for gx in range(x0, x1 + 1):
			for gz in range(z0, z1 + 1):
				var k := Vector2i(gx, gz)
				if not _ggrid.has(k):
					_ggrid[k] = []
				(_ggrid[k] as Array).append(ti)


## The drawn ground's height under a plan point (the highest ground triangle above y -50).
func _ground_y(p: Vector2) -> float:
	var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	var best := -INF
	for ti: int in _ggrid.get(key, []):
		var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(p.x, 200.0, p.y), Vector3.DOWN, _gpos[ti * 3], _gpos[ti * 3 + 1], _gpos[ti * 3 + 2])
		if hit != null:
			best = maxf(best, (hit as Vector3).y)
	return best if best > -INF else 0.0


func _tris_near(at: Vector2, r: float) -> PackedInt32Array:
	var seen := {}
	var out := PackedInt32Array()
	for gx in range(floori((at.x - r) / CELL), floori((at.x + r) / CELL) + 1):
		for gz in range(floori((at.y - r) / CELL), floori((at.y + r) / CELL) + 1):
			var key := Vector2i(gx, gz)
			if not _grid.has(key):
				continue
			for ti: int in _grid[key]:
				if not seen.has(ti):
					seen[ti] = true
					out.append(ti)
	return out


func _probe(s: Dictionary) -> Dictionary:
	var at := Vector2(s.at[0], s.at[1])
	var n := Vector2(s.n[0], s.n[1]).normalized()
	var t := Vector2(-n.y, n.x)
	var length: float = s.len
	var out := clampf(float(s.get("depth", OUT)) - 0.4, 1.0, OUT)
	var tris := _tris_near(at, length * 0.5 + OUT + REACH + 2.0)
	var profile := {}   # height -> Array of [u, d, code] (d null = nothing)
	var u := -length * 0.5 + 0.3
	var us := []
	while u <= length * 0.5 - 0.3 + 0.001:
		us.append(snappedf(u, 0.01))
		u += STEP
	if us.is_empty():
		us.append(0.0)
	var gy := _ground_y(at + n * out)
	for h: float in HEIGHTS:
		var row := []
		var y := gy + h
		var band := PackedInt32Array()
		for ti: int in tris:
			var y0 := minf(_pos[ti * 3].y, minf(_pos[ti * 3 + 1].y, _pos[ti * 3 + 2].y))
			var y1 := maxf(_pos[ti * 3].y, maxf(_pos[ti * 3 + 1].y, _pos[ti * 3 + 2].y))
			if y0 <= y and y1 >= y:
				band.append(ti)
		for uu: float in us:
			var p := at + t * uu + n * out
			var o := Vector3(p.x, y, p.y)
			var dir := Vector3(-n.x, 0.0, -n.y)
			var best := INF
			var best_code := -1.0
			var best_src := -1
			for ti: int in band:
				var hit: Variant = Geometry3D.ray_intersects_triangle(o, dir, _pos[ti * 3], _pos[ti * 3 + 1], _pos[ti * 3 + 2])
				if hit != null:
					var dist := o.distance_to(hit)
					if dist < best:
						best = dist
						best_code = _code[ti]
						best_src = _src[ti]
			if best <= out + REACH:
				row.append([uu, snappedf(out - best, 0.01), int(best_code), _srcs[best_src]])
			else:
				row.append([uu, null, -1, ""])
		profile[str(h)] = row
	var r := _summarise(s, us, profile)
	r["ground"] = snappedf(gy, 0.01)
	if r.walk != null:
		r.merge(_ground_floor(at, n, t, length, out, gy, tris, float(r.walk)))
	return r


## The first drawn hit of a level ray from the street at (u along the wall, h over the ground):
## [offset from the outline, code] or [] when nothing is within reach.
func _hit(at: Vector2, n: Vector2, t: Vector2, out: float, gy: float, tris: PackedInt32Array, u: float, h: float) -> Array:
	var p := at + t * u + n * out
	var o := Vector3(p.x, gy + h, p.y)
	var dir := Vector3(-n.x, 0.0, -n.y)
	var best := INF
	var code := -1
	for ti: int in tris:
		var hit: Variant = Geometry3D.ray_intersects_triangle(o, dir, _pos[ti * 3], _pos[ti * 3 + 1], _pos[ti * 3 + 2])
		if hit != null:
			var dist := o.distance_to(hit)
			if dist < best:
				best = dist
				code = int(_code[ti])
	return [out - best, code] if best <= out + REACH else []


## The host's ground floor, read from what it draws: the glass bays at walking height (runs of
## glass codes along the wall within 0.4 m of the drawn wall, u from the spot's middle) and how high
## that glass goes (its top and sill, the median over the bays' middles). A front then spans whole
## bays and hangs its sign and awning at the glass top, not at a fixed 3 m.
func _ground_floor(at: Vector2, n: Vector2, t: Vector2, length: float, out: float, gy: float, tris: PackedInt32Array, walk: float) -> Dictionary:
	var near := PackedInt32Array()
	for ti: int in tris:
		var y0 := minf(_pos[ti * 3].y, minf(_pos[ti * 3 + 1].y, _pos[ti * 3 + 2].y))
		var y1 := maxf(_pos[ti * 3].y, maxf(_pos[ti * 3 + 1].y, _pos[ti * 3 + 2].y))
		if y1 >= gy + 0.2 and y0 <= gy + 9.0:
			near.append(ti)
	var bays := []
	var run_start := INF
	var u := -length * 0.5 - BAY_REACH
	var last_glass := -INF
	while u <= length * 0.5 + BAY_REACH:
		var h := _hit(at, n, t, out, gy, near, u, 1.7)
		var glass := not h.is_empty() and GLASS_CODES.has(h[1]) and absf(float(h[0]) - walk) < 0.4
		if glass:
			if run_start == INF:
				run_start = u
			last_glass = u
		elif run_start != INF:
			bays.append([snappedf(run_start, 0.01), snappedf(last_glass, 0.01)])
			run_start = INF
		u += BAY_STEP
	if run_start != INF:
		bays.append([snappedf(run_start, 0.01), snappedf(last_glass, 0.01)])
	bays = bays.filter(func(b: Array) -> bool: return float(b[1]) - float(b[0]) >= 0.5)
	var tops: Array[float] = []
	var sills: Array[float] = []
	for b: Array in bays:
		var mid := (float(b[0]) + float(b[1])) * 0.5
		var top := 1.7
		while top < 8.5:
			var h := _hit(at, n, t, out, gy, near, mid, top + 0.1)
			if h.is_empty() or not GLASS_CODES.has(h[1]) or absf(float(h[0]) - walk) > 0.4:
				break
			top += 0.1
		tops.append(top)
		var sill := 1.7
		while sill > 0.1:
			var h := _hit(at, n, t, out, gy, near, mid, sill - 0.1)
			if h.is_empty() or not GLASS_CODES.has(h[1]) or absf(float(h[0]) - walk) > 0.4:
				break
			sill -= 0.1
		sills.append(sill)
	tops.sort()
	sills.sort()
	return {"bays": bays,
		"glass_top": snappedf(tops[tops.size() / 2], 0.05) if not tops.is_empty() else null,
		"sill": snappedf(sills[sills.size() / 2], 0.05) if not sills.is_empty() else null}


func _summarise(s: Dictionary, us: Array, profile: Dictionary) -> Dictionary:
	var med := {}
	var hit_share := {}
	for h: float in HEIGHTS:
		var ds: Array[float] = []
		for cell: Array in profile[str(h)]:
			if cell[1] != null:
				ds.append(float(cell[1]))
		ds.sort()
		hit_share[str(h)] = snappedf(float(ds.size()) / maxf(1.0, us.size()), 0.01)
		med[str(h)] = ds[ds.size() / 2] if not ds.is_empty() else null
	var walk: Variant = med[str(HEIGHTS[1])]
	var upper: Variant = med[str(HEIGHTS[4])]
	# piers and openings at walking height: a jump > 1.2 m between neighbours is an edge
	var edges := 0
	var prev: Variant = null
	for cell: Array in profile[str(HEIGHTS[1])]:
		if cell[1] != null and prev != null and absf(float(cell[1]) - float(prev)) > 1.2:
			edges += 1
		prev = cell[1]
	var kind := "wall"
	if walk == null:
		kind = "none"
	elif upper != null and float(upper) - float(walk) > 1.5:
		kind = "arcade"
	elif edges >= 4:
		kind = "bays"
	var codes := {}
	for cell: Array in profile[str(HEIGHTS[1])]:
		if cell[1] != null:
			codes[str(cell[2])] = codes.get(str(cell[2]), 0) + 1
	return {"b": s.get("b"), "at": s.at, "n": s.n, "len": s.len, "host": s.get("host", ""),
		"situation": s.get("situation", ""), "kind": kind, "walk": walk, "upper": upper,
		"edges": edges, "median": med, "hit": hit_share, "codes": codes, "profile": profile}
