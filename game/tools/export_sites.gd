extends SceneTree
## The model tracker's view of the landmark sites (tools/model_tracker.py, docs/models/README.md):
## every site landmarks.gd finds on the committed map, and optionally each one's triangles for the
## 3D viewer. Built the way the turntable frames a site (site_cams.gd): the shared
## Fakes.BuilderMap and flat ground, one site at a time, so it runs headless and in seconds.
##   godot --headless --path game --script res://tools/export_sites.gd -- --list=PATH [--zones=PATH] [--dump=DIR] [--only=a,b]
## --list writes JSON, one line a site sorted by key: [{key, name, kind, x, z, w, d}] (kind: model, tower, skin,
##   block or quiet; x, z the box centre, w, d its size in metres). Keys that repeat (a street block
##   split in parts) are listed once with `parts`.
## --dump writes DIR/KEY.bin per site that builds triangles, for model_tracker.py to turn into GLB:
##   u32 vertex count N, then N x 3 f32 positions, N x 4 u8 colours (sRGB; alpha < 0.75 marks glass),
##   N x f32 material codes (UV2.x: building.gdshader's M_* codes or a house's style seed), N x 2 f32 UV
##   (metres along the wall and up; roofs -1) and N x f32 UV2.y (the wall's top): everything
##   building.gdshader draws windows, shop fronts and panes from, which the viewer runs as a port.
##   A site's LoD2 buildings are in its dump too, as the city draws them (lod2_runs): a kept skin's
##   buildings recoloured (map_builder._skin_run), the buildings a site keeps inside its zone, and the
##   measured roofs over a block that keeps them. Each building stands on the flat ground the
##   models are built on (its lowest vertex at 0); a last u32 counts their vertices (the tail). Without them a skin or photo front showed only
##   its trims, floating (F's shot of the Adwentyści church, 8 Dec).
## --ground=M puts the flat ground at M metres, --ground=map takes the real one from terrain.json: for sites whose heights are absolute (rynek_houses.gd).
## --zones writes PATH as JSON {key: [[x0, z0, x1, z1, ...], ...]}: every outline a site claims (all parts),
##   for tools/front_needs.py, which must test outlines, not boxes (a riverside site's box covers 2 km²).
## Prints `export_sites: N sites, M dumped` and exits 0; exit 1 when the map can't be read.

const MeshQuality := preload("res://tools/mesh_probe.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Fakes := preload("res://tools/fakes.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")


## The mesh check's recorder, keeping each vertex's colour too (the probe drops it).
class ColourRecorder extends MeshQuality.Recorder:
	var cols := PackedByteArray()
	var uvs := PackedFloat32Array()
	var tops := PackedFloat32Array()
	var _c := Color.WHITE
	var _uv := Vector2(-1.0, -1.0)
	var _top := 0.0

	func set_color(c: Color) -> void:
		_c = c

	func set_uv(uv: Vector2) -> void:
		_uv = uv

	func set_uv2(uv2: Vector2) -> void:
		super.set_uv2(uv2)
		_top = uv2.y

	func add_vertex(p: Vector3) -> void:
		super.add_vertex(p)
		cols.append(clampi(roundi(_c.r * 255.0), 0, 255))
		cols.append(clampi(roundi(_c.g * 255.0), 0, 255))
		cols.append(clampi(roundi(_c.b * 255.0), 0, 255))
		cols.append(clampi(roundi(_c.a * 255.0), 0, 255))
		uvs.append(_uv.x)
		uvs.append(_uv.y)
		tops.append(_top)

	func add_mesh(mesh: Mesh) -> void:
		super.add_mesh(mesh)
		# A finished mesh (the Palace's glb): its own vertex colours when it has them, else grey.
		for s in mesh.get_surface_count():
			var a := mesh.surface_get_arrays(s)
			var cc: Variant = a[Mesh.ARRAY_COLOR]
			var uu: Variant = a[Mesh.ARRAY_TEX_UV]
			var u2: Variant = a[Mesh.ARRAY_TEX_UV2]
			var idx: Variant = a[Mesh.ARRAY_INDEX]
			var n: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var count: int = (idx as PackedInt32Array).size() if idx != null else n
			for k in count:
				var i: int = (idx as PackedInt32Array)[k] if idx != null else k
				var c: Color = (cc as PackedColorArray)[i] if cc != null else Color(0.75, 0.73, 0.70)
				cols.append_array(PackedByteArray([roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0), roundi(c.a * 255.0)]))
				var t: Vector2 = (uu as PackedVector2Array)[i] if uu != null else Vector2(-1.0, -1.0)
				uvs.append(t.x)
				uvs.append(t.y)
				tops.append((u2 as PackedVector2Array)[i].y if u2 != null else 0.0)
		while cols.size() < pos.size() * 4:
			cols.append(190)
		while tops.size() < pos.size():
			uvs.append_array(PackedFloat32Array([-1.0, -1.0]))
			tops.append(0.0)


func _initialize() -> void:
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("export_sites: map/centrum.json missing or unreadable")
		quit(1)
		return
	var map := Fakes.BuilderMap.new()
	if str(args.get("ground", "")) == "map":
		map.hills = JSON.parse_string(FileAccess.get_file_as_string("res://map/terrain.json"))
	else:
		map.flat = float(args.get("ground", 0.0))
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var marks = Landmarks.new(map, data)
	var rows := site_rows(marks)
	if args.has("list"):
		# One line a site, sorted by key: two pull requests that each add a site touch different lines.
		var lines: PackedStringArray = []
		for r: Dictionary in rows:
			lines.append(JSON.stringify(r, "", false))
		lines.sort()
		var f := FileAccess.open(args["list"], FileAccess.WRITE)
		f.store_string("[\n" + ",\n".join(lines) + "\n]\n")
		f.close()
	if args.has("zones"):
		var zones := {}
		for s: Dictionary in marks.sites:
			var list: Array = zones.get(s["key"], [])
			for p: PackedVector2Array in s["zone"]:
				var flat: Array = []
				for q in p:
					flat.append(snappedf(q.x, 0.1))
					flat.append(snappedf(q.y, 0.1))
				list.append(flat)
			zones[s["key"]] = list
		var zf := FileAccess.open(args["zones"], FileAccess.WRITE)
		zf.store_string(JSON.stringify(zones))
		zf.close()
	var dumped := 0
	if args.has("dump"):
		var only: PackedStringArray = (args.get("only", "") as String).split(",", false)
		DirAccess.make_dir_recursive_absolute(args["dump"])
		var lod2 := lod2_runs(marks)
		for r: Dictionary in rows:
			if not only.is_empty() and not only.has(r["key"]):
				continue
			var rec := ColourRecorder.new()
			marks.build(rec, Rect2(), r["key"])
			var own := rec.pos.size()
			add_lod2(rec, lod2.get(r["key"], []))
			if rec.pos.is_empty():
				continue
			var head := PackedByteArray()
			head.resize(4)
			head.encode_u32(0, rec.pos.size())
			var flat := PackedFloat32Array()
			flat.resize(rec.pos.size() * 3)
			for i in rec.pos.size():
				var p: Vector3 = rec.pos[i]
				flat[i * 3] = p.x
				flat[i * 3 + 1] = p.y
				flat[i * 3 + 2] = p.z
			var out := FileAccess.open("%s/%s.bin" % [args["dump"], r["key"]], FileAccess.WRITE)
			out.store_buffer(head)
			out.store_buffer(flat.to_byte_array())
			out.store_buffer(rec.cols.slice(0, rec.pos.size() * 4))
			out.store_buffer(rec.codes.to_byte_array())
			out.store_buffer(rec.uvs.to_byte_array())
			out.store_buffer(rec.tops.to_byte_array())
			out.store_32(rec.pos.size() - own)
			out.close()
			dumped += 1
	map.free()
	print("export_sites: %d sites, %d dumped" % [rows.size(), dumped])
	quit(0)


## The LoD2 buildings each site shows in the city, from res://map/lod2.bin split the way
## map_builder.gd _build_lod2 splits it (one style seed (UV2.x) a building, within 300 m of its
## first vertex): {key: [{pos, nrm, col, uv, uv2}, ...]}, each building already recoloured and
## filtered the way the city draws it. {} when the map has no lod2.bin.
static func lod2_runs(marks) -> Dictionary:
	var out := {}
	if not FileAccess.file_exists("res://map/lod2.bin"):
		return out
	var bytes := FileAccess.get_file_as_bytes("res://map/lod2.bin")
	var count := bytes.decode_u32(0)
	var f := bytes.slice(4).to_float32_array()
	var o_n := count * 3
	var o_c := count * 6
	var o_u := count * 10
	var o_u2 := count * 12
	var skins: Array = []
	for s: Dictionary in marks.sites:
		if s.has("skin"):
			skins.append([s["skin"], s["key"]])
	var t0 := 0
	while t0 < count:
		var seed := f[o_u2 + t0 * 2]
		var first := Vector2(f[t0 * 3], f[t0 * 3 + 2])
		var lo := first
		var hi := first
		var t1 := t0
		while t1 < count and f[o_u2 + t1 * 2] == seed and Vector2(f[t1 * 3], f[t1 * 3 + 2]).distance_to(first) < 300.0:
			for k in 3:
				var q := Vector2(f[(t1 + k) * 3], f[(t1 + k) * 3 + 2])
				lo = lo.min(q)
				hi = hi.max(q)
			t1 += 3
		var box := Rect2(lo, hi - lo)
		var centre := box.get_center()
		var key := ""
		var skin: Dictionary = {}
		var roofs_only := false
		if marks.replaces(centre):
			# A modelled block on a LoD2 roof: the city keeps only the measured roof.
			if marks.keeps_lod2_roof(centre):
				key = _zone_site(marks, centre, true)
				roofs_only = true
		else:
			skin = marks.skin_at(box)
			if not skin.is_empty():
				for e: Array in skins:
					if is_same(e[0], skin):
						key = e[1]
						break
			else:
				# A building the site keeps in its zone (its `keep` outlines): drawn as LoD2.
				key = _zone_site(marks, centre, false)
		if key != "":
			var pos := PackedVector3Array()
			var nrm := PackedVector3Array()
			var col := PackedColorArray()
			var uv := PackedVector2Array()
			var uv2 := PackedVector2Array()
			var foot := INF
			for t in range(t0, t1):
				foot = minf(foot, f[t * 3 + 1])
			for t in range(t0, t1):
				pos.append(Vector3(f[t * 3], f[t * 3 + 1] - foot, f[t * 3 + 2]))
				nrm.append(Vector3(f[o_n + t * 3], f[o_n + t * 3 + 1], f[o_n + t * 3 + 2]))
				col.append(Color(f[o_c + t * 4], f[o_c + t * 4 + 1], f[o_c + t * 4 + 2], f[o_c + t * 4 + 3]))
				uv.append(Vector2(f[o_u + t * 2], f[o_u + t * 2 + 1]))
				uv2.append(Vector2(f[o_u2 + t * 2], f[o_u2 + t * 2 + 1]))
			var dropped := PackedByteArray()
			dropped.resize(pos.size() / 3)
			if roofs_only:
				for t in range(0, pos.size(), 3):
					if absf(nrm[t].y) < 0.3:
						dropped[t / 3] = 1
			elif not skin.is_empty():
				# The city's own recolouring (pos is shifted in y only: the skin tests plan points
				# and heights above the building's own foot).
				MapBuilder._skin_run(skin, pos, nrm, col, uv2, 0, pos.size(), dropped)
			var list: Array = out.get(key, [])
			list.append({"pos": pos, "nrm": nrm, "col": col, "uv": uv, "uv2": uv2, "dropped": dropped})
			out[key] = list
		t0 = t1
	return out


## The key of the (non-skin) site whose zone holds p: with `roof`, one that keeps LoD2's roof;
## without, one whose `keep` outlines hold p (a building the site leaves standing). "" when none.
static func _zone_site(marks, p: Vector2, roof: bool) -> String:
	for s: Dictionary in marks.sites:
		if s.has("skin") or not (s["box"] as Rect2).has_point(p):
			continue
		if roof and not s.has("lod2_roof"):
			continue
		var inside := false
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(p, z):
				inside = true
				break
		if not inside:
			continue
		if roof:
			return s["key"]
		for k: PackedVector2Array in s["keep"]:
			if Geometry2D.is_point_in_polygon(p, k):
				return s["key"]
	return ""


## Appends a site's LoD2 buildings (lod2_runs) to its recording, triangle by triangle, the
## dropped ones left out.
static func add_lod2(rec: ColourRecorder, runs: Array) -> void:
	for b: Dictionary in runs:
		var pos: PackedVector3Array = b["pos"]
		var col: PackedColorArray = b["col"]
		var uv: PackedVector2Array = b["uv"]
		var uv2: PackedVector2Array = b["uv2"]
		var dropped: PackedByteArray = b["dropped"]
		for t in range(0, pos.size(), 3):
			if dropped[t / 3]:
				continue
			for k in 3:
				rec.set_color(col[t + k])
				rec.set_uv(uv[t + k])
				rec.set_uv2(uv2[t + k])
				rec.add_vertex(pos[t + k])


## The site list --list writes (tools/model_tracker.py reads it): one row a site key, in site order.
static func site_rows(marks) -> Array:
	var cards := {}
	for c: Dictionary in marks.info:
		cards[c["key"]] = c
	var rows: Array = []
	var seen := {}
	for s: Dictionary in marks.sites:
		var key: String = s["key"]
		var box: Rect2 = s["box"]
		if seen.has(key):
			var r: Dictionary = rows[seen[key]]
			r["parts"] = int(r.get("parts", 1)) + 1
			continue
		var kind := "model"
		if s.has("skin"):
			kind = "skin"
		elif s.has("block"):
			kind = "block"
		elif s.has("quiet"):
			kind = "quiet"
		elif s.has("tower"):
			kind = "tower"
		var card: Dictionary = cards.get(key, {})
		seen[key] = rows.size()
		rows.append({"key": key, "name": card.get("name", ""), "kind": kind,
				"x": snappedf(box.get_center().x, 0.1), "z": snappedf(box.get_center().y, 0.1),
				"w": snappedf(box.size.x, 0.1), "d": snappedf(box.size.y, 0.1)})
	return rows
