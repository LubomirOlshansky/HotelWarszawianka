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
## --ground=M puts the flat ground at M metres, --ground=map takes the real one from terrain.json: for sites whose heights are absolute (rynek_houses.gd).
## --zones writes PATH as JSON {key: [[x0, z0, x1, z1, ...], ...]}: every outline a site claims (all parts),
##   for tools/front_needs.py, which must test outlines, not boxes (a riverside site's box covers 2 km²).
## Prints `export_sites: N sites, M dumped` and exits 0; exit 1 when the map can't be read.

const MeshQuality := preload("res://tools/mesh_probe.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Fakes := preload("res://tools/fakes.gd")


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
		for r: Dictionary in rows:
			if not only.is_empty() and not only.has(r["key"]):
				continue
			var rec := ColourRecorder.new()
			marks.build(rec, Rect2(), r["key"])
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
			out.close()
			dumped += 1
	map.free()
	print("export_sites: %d sites, %d dumped" % [rows.size(), dumped])
	quit(0)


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
