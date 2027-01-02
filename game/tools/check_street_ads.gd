extends SceneTree
## The parody ads (street_ads.gd, game/data/street_ads.json, tools/ads_atlas.py): every ad is one of the
## atlas's posters, sheets and cases keep their sizes and their distances, no word on a poster is a real
## brand, and what is built is one mesh a sector with every face turned to the side it is seen from and
## a collider for every case. Run: godot --headless --path game --script res://tools/check_street_ads.gd

const StreetAds := preload("res://scripts/street_ads.gd")
const Builder := preload("res://scripts/map_builder.gd")
const FurnitureModels := preload("res://scripts/furniture_models.gd")
const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Fakes := preload("res://tools/fakes.gd")
const PropRoom := preload("res://scripts/prop_room.gd")
const Centre := preload("res://scripts/landmarks/centre.gd")
const Kit := preload("res://scripts/facade_kit.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const CASE_APART := 60.0
const CASES_MOST := 260
const SHEET_APART := 40.0
const SHEET_WIDEST := 13.5
const TRIANGLES_MOST := 20000
const WALL_CLEAR := 0.4
const WALL_PLANE_TOL := 0.06
const SHEET_SITES := {"central_point": "central_point", "Junior": "dtc", "Sawa": "dtc", "Wars": "dtc"}


class AdsMap extends Fakes.FlatMap:
	var _in_sector := false
	var _sector := Vector2i.ZERO
	var _shared := {"street_ads": StandardMaterial3D.new()}
	var _out: Node3D = self
	var _prop_room := PropRoom.new()
	var _ad_cases: Array = []
	var shelter_offset := Vector3.ZERO
	var solids := 0

	func platform_top(_x: float, _z: float, _raised_only := false, _group := -1) -> float:
		return NAN

	func shelter_transform(x: float, z: float, yaw: float) -> Transform3D:
		return Transform3D(Basis(Vector3.UP, yaw), Vector3(x, terrain_height(x, z), z) + shelter_offset)

	func _solid(_cls: StringName, _faces: PackedVector3Array, _drawn := {}) -> void:
		solids += 1


var _fails := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("check_street_ads: FAIL: " + what)


func _initialize() -> void:
	var data: Dictionary = StreetAds.rows()
	var cases: Array = data.get("cases", [])
	var sheets: Array = data.get("sheets", [])
	_expect(cases.size() > 0 and cases.size() <= CASES_MOST, "%d cases" % cases.size())
	for i in cases.size():
		var c: Array = cases[i]
		_expect(int(c[3]) >= 0 and int(c[3]) < StreetAds.POSTERS, "case %d: poster %s" % [i, c[3]])
		for j in i:
			var d := Vector2(c[0], c[1]).distance_to(Vector2(cases[j][0], cases[j][1]))
			_expect(d >= CASE_APART, "cases at %s,%s and %s,%s are %.0f m apart" % [c[0], c[1], cases[j][0], cases[j][1], d])
	var mids: Array[Vector2] = []
	var seen := RegEx.create_from_string("20(1[9]|2\\d)")
	for s: Dictionary in sheets:
		var a := Vector2(s["a"][0], s["a"][1])
		var b := Vector2(s["b"][0], s["b"][1])
		var w := a.distance_to(b)
		var street_front := str(s.get("wall", "")) in ["Junior", "Sawa", "Wars"]
		_expect(w >= (3.5 if street_front else 5.0) and w <= SHEET_WIDEST, "sheet %s: %.1f m wide" % [s.get("where", "?"), w])
		# F 2027-01-01: big ads only where one really hangs, so each names the dated photos that show it.
		_expect(seen.search(str(s.get("seen", ""))) != null, "sheet %s names no dated photo of a real ad there" % s.get("where", "?"))
		_expect(float(s["y0"]) >= 3.5, "sheet %s: its foot %.1f m hides the ground floor" % [s.get("where", "?"), s["y0"]])
		_expect(int(s["ad"]) >= 0 and int(s["ad"]) < StreetAds.POSTERS, "sheet %s: poster %s" % [s.get("where", "?"), s["ad"]])
		for k in mids.size():
			if _same_wall(s, sheets[k]):
				var axis := a.direction_to(b)
				var start := Vector2(sheets[k].a[0], sheets[k].a[1])
				var end := Vector2(sheets[k].b[0], sheets[k].b[1])
				var q := Vector2((start - a).dot(axis), (end - a).dot(axis))
				var frames := 2.0 * StreetAds.SHEET_FRAME
				_expect(maxf(q.x, q.y) <= 0.02 - frames or minf(q.x, q.y) >= w + frames - 0.02,
						"sheet %s has overlapping frames (%s and %s)" % [s.where, s.ad, sheets[k].ad])
				_expect(int(sheets[k].ad) != int(s.ad) or mids[k].distance_to((a + b) * 0.5) >= SHEET_APART,
						"sheet %s repeats a nearby poster" % s.where)
			else:
				_expect(mids[k].distance_to((a + b) * 0.5) >= SHEET_APART,
						"sheet %s stands by another" % s.get("where", "?"))
		mids.append((a + b) * 0.5)
	var wall_ground := _mounted_sheets(sheets)
	_expect((load(StreetAds.ATLAS) as Texture2D).get_size() == StreetAds.ATLAS_SIZE,
			"the atlas is not %s" % StreetAds.ATLAS_SIZE)
	_words()
	_shelter_faces()
	_tram_shelter_case()
	_shelter_placement()
	var map := AdsMap.new()
	map._prop_room.post(Vector2(cases[0][0], cases[0][1]), 0.2)
	_expect(StreetAds.settle(map).size() == cases.size() - 1, "a case in a trunk is left out, the others stand")
	map._prop_room = PropRoom.new()
	map._ad_cases = StreetAds.settle(map)
	_expect(map._prop_room.taken(PropRoom.corners(Vector2(cases[0][0], cases[0][1]), 0.0, PropRoom.HALF[&"bin"])),
			"a case holds its place against a bin")
	StreetAds.build(map, [10.0, 20.0, 0.7, -900.0, 30.0, -2.0], wall_ground)
	var keys := {}
	var triangles := 0
	for n in map.get_children():
		var arrays := (n as MeshInstance3D).mesh.surface_get_arrays(0)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var turned := 0
		for i in range(0, v.size(), 3):
			if (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).dot(nr[i]) <= 0.0:
				turned += 1
		_expect(turned == 0, "%s: %d triangles face away from their normal" % [n.name, turned])
		_expect(not keys.has(n.name), "two meshes named %s" % n.name)
		keys[n.name] = true
		triangles += v.size() / 3
	_expect(map.solids == cases.size() * 4, "%d collider faces for %d cases" % [map.solids, cases.size()])
	_expect(triangles <= TRIANGLES_MOST, "%d triangles" % triangles)
	map.free()
	if _fails == 0:
		print("check_street_ads: OK (%d cases, %d sheets, %d triangles, %d sectors)" % [cases.size(), sheets.size(), triangles, keys.size()])
	quit(1 if _fails > 0 else 0)


## Both atlas faces must clear and cover all the lit layers of the shared shelter mesh.
func _shelter_faces() -> void:
	var arrays := FurnitureModels.shelter(Builder.SHELTER_POSTER).surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var tile := StreetAds.Tile.new()
	StreetAds.shelter_pictures(tile, Transform3D.IDENTITY)
	for side: float in [1.0, -1.0]:
		var lit_edge := -INF
		var lit_rect := Rect2()
		for i in vertices.size():
			if uv[i].x > 0.5:
				var yz := Vector2(vertices[i].y, vertices[i].z)
				lit_rect = lit_rect.expand(yz) if is_finite(lit_edge) else Rect2(yz, Vector2.ZERO)
				lit_edge = maxf(lit_edge, side * vertices[i].x)
		var nearest := INF
		var farthest := -INF
		var picture_rect := Rect2()
		for i in tile.verts.size():
			if tile.norms[i].x * side > 0.5:
				var p := tile.verts[i]
				var yz := Vector2(p.y, p.z)
				picture_rect = picture_rect.expand(yz) if is_finite(nearest) else Rect2(yz, Vector2.ZERO)
				nearest = minf(nearest, side * p.x)
				farthest = maxf(farthest, side * p.x)
		var min_gap := nearest - lit_edge
		var max_gap := farthest - lit_edge
		_expect(min_gap >= 0.005 and max_gap <= 0.010,
				"shelter poster side %+.0f clears its lit case by %.1f to %.1f mm (want 5 to 10)" % [side, min_gap * 1000.0, max_gap * 1000.0])
		_expect(lit_rect.has_area() and picture_rect.encloses(lit_rect),
				"shelter poster side %+.0f covers its lit face" % side)


## The case emitted into the street-prop mesh must glow in its painted colours without an atlas.
func _tram_shelter_case() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.add_tram_shelter(st, Transform3D.IDENTITY)
	var arrays := st.commit().surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var case_vertices := 0
	var wrong_tag := 0
	for i in colours.size():
		for paint: Color in Builder.SHELTER_POSTER:
			if colours[i].is_equal_approx(paint):
				case_vertices += 1
				wrong_tag += int(uv[i].x != Models.LIT_SIGN)
				break
	_expect(case_vertices > 0 and wrong_tag == 0,
			"add_tram_shelter must tag its case LIT_SIGN (%d of %d case vertices have another tag)" % [wrong_tag, case_vertices])


## When a shelter is moved onto a platform, its posters follow it even across a sector edge.
func _shelter_placement() -> void:
	var map := AdsMap.new()
	map._in_sector = true
	map._sector = Vector2i(4, 12)
	map.shelter_offset = Vector3(2.0, 1.0, -0.5)
	StreetAds.build(map, [2047.0, 6200.0, 0.7])
	var ads := map.get_node_or_null("StreetAds") as MeshInstance3D
	_expect(ads != null, "the destination sector draws posters for a shelter moved onto its platform")
	if ads != null:
		var arrays := ads.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var center := map.shelter_transform(2047.0, 6200.0, 0.7) * StreetAds.SHELTER_AT
		_expect(ads.mesh.get_aabb().get_center().distance_to(center) < 0.001 and vertices.size() == 12,
				"the moved shelter's two posters are centred on its case")
		var original := StreetAds.Tile.new()
		StreetAds.shelter_pictures(original, Transform3D(Basis.IDENTITY, Vector3(2047.0, 0.0, 6200.0)))
		_expect(arrays[Mesh.ARRAY_TEX_UV] == original.uvs, "a moved shelter keeps its original atlas pictures")
	map.free()


## Only one real ad made of several posters can waive the spacing: the same `where`,
## on the same wall plane and facing the same way.
func _same_wall(s: Dictionary, other: Dictionary) -> bool:
	if str(s.get("where", "")).is_empty() or s.where != other.get("where", "") or s.get("wall", "") != other.get("wall", ""):
		return false
	var a := Vector2(s.a[0], s.a[1])
	var axis := a.direction_to(Vector2(s.b[0], s.b[1]))
	var c := Vector2(other.a[0], other.a[1])
	var d := Vector2(other.b[0], other.b[1])
	return axis.dot(c.direction_to(d)) > 0.995 \
			and maxf(absf(axis.cross(c - a)), absf(axis.cross(d - a))) <= WALL_PLANE_TOL


## Landmark sheets are checked against the emitted walls and banner backgrounds.
func _mounted_sheets(sheets: Array) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		_expect(false, "the landmark sheet check needs map/centrum.json")
		return {}
	var map := Fakes.BuilderMap.new()
	var centre := Centre.new()
	centre.map = map
	centre.data = data
	centre._find_dtc()
	centre._find_central_point(centre._landmark("Central Point"))
	var models := {}
	for site: Dictionary in centre.sites:
		var rec := MeshProbe.Recorder.new()
		centre.st = rec
		centre._r2 = {"site": site.key}
		if site.key == "dtc":
			centre._build_dtc(site)
		else:
			centre._build_central_point(site)
		models[site.key] = rec
	var grounds := centre.ad_wall_ground
	for s: Dictionary in sheets:
		var wall := str(s.get("wall", ""))
		if wall.is_empty():
			_expect(not ("street front" in s.where or "Central Point" in s.where),
					"%s sheet %s needs its wall datum" % [s.where, s.ad])
			continue
		if not grounds.has(wall) or not SHEET_SITES.has(wall):
			_expect(false, "%s sheet %s names an unknown wall" % [s.where, s.ad])
			continue
		_sheet_wall(s, grounds[wall], models[SHEET_SITES[wall]])
	map.free()
	return grounds


func _sheet_wall(s: Dictionary, ground: float, mesh: MeshProbe.Recorder) -> void:
	var a := Vector3(s.a[0], 0.0, s.a[1])
	var b := Vector3(s.b[0], 0.0, s.b[1])
	var axis := a.direction_to(b)
	var normal := axis.cross(Vector3.UP)
	var width := a.distance_to(b)
	var low := ground + float(s.y0)
	var high := low + width * StreetAds.SHEET_SHAPE
	var frame := StreetAds.SHEET_FRAME
	var margin := frame + WALL_CLEAR
	var face := Rect2(-margin, low - frame, width + 2.0 * margin, high - low + 2.0 * frame)
	var walls: Array[PackedVector2Array] = []
	var banner := false
	for i in range(0, mesh.pos.size(), 3):
		if mesh.norms[i].dot(normal) < 0.995:
			continue
		var p := PackedVector2Array()
		var depth := 0.0
		for j in range(i, i + 3):
			var delta := mesh.pos[j] - a
			p.append(Vector2(delta.dot(axis), delta.y))
			depth = maxf(depth, absf(delta.dot(normal)))
		var box := Rect2(p[0], Vector2.ZERO).expand(p[1]).expand(p[2])
		if not box.intersects(face, true):
			continue
		if is_equal_approx(mesh.codes[i], Kit.M_MEMBRANE + 0.5) and depth < 0.4:
			banner = true
		if depth <= WALL_PLANE_TOL:
			walls.append(p)
	_expect(not banner, "%s sheet %s crowds a banner" % [s.where, s.ad])
	# Sample the frame, both margins and the interior. A projected wall from farther back
	# cannot pass, even when it lines up with the sheet in the view from the road.
	var cols := maxi(1, ceili(face.size.x / 0.4))
	var rows := maxi(1, ceili(face.size.y / 0.4))
	for x in cols + 1:
		for y in rows + 1:
			var p := face.position + face.size * Vector2(float(x) / cols, float(y) / rows)
			if not walls.any(func(t: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, t)):
				_expect(false, "%s sheet %s has no wall behind its frame at %s" % [s.where, s.ad, p])
				return


## No quoted word of the atlas tool is a real brand (data/brand_denylist.json).
func _words() -> void:
	var source := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../tools/ads_atlas.py"))
	var from := source.find("POSTERS = [")
	var block := source.substr(from, source.find("\n]", from) - from).to_lower()
	_expect(block.length() > 100, "tools/ads_atlas.py has no POSTERS table")
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var word := RegEx.new()
	for name: String in deny.get("names", []) + deny.get("rejected", []):
		word.compile("(?<![\\p{L}\\p{N}])\\Q" + name + "\\E(?![\\p{L}\\p{N}])")
		_expect(word.search(block) == null, "a poster says %s" % name)
