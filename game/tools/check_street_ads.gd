extends SceneTree
## The parody ads (street_ads.gd, game/data/street_ads.json, tools/ads_atlas.py): every ad is one of the
## atlas's posters, sheets and cases keep their sizes and their distances, no word on a poster is a real
## brand, and what is built is one mesh a sector with every face turned to the side it is seen from and
## a collider for every case. Run: godot --headless --path game --script res://tools/check_street_ads.gd

const StreetAds := preload("res://scripts/street_ads.gd")
const Fakes := preload("res://tools/fakes.gd")
const PropRoom := preload("res://scripts/prop_room.gd")
const Centre := preload("res://scripts/landmarks/centre.gd")
const Kit := preload("res://scripts/facade_kit.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const CASE_APART := 60.0
const CASES_MOST := 260
const SHEET_APART := 40.0
const SHEET_WIDEST := 12.0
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
	var solids := 0

	func platform_top(_x: float, _z: float, _raised_only := false, _group := -1) -> float:
		return NAN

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
	var wheres: Array[String] = []
	for s: Dictionary in sheets:
		var a := Vector2(s["a"][0], s["a"][1])
		var b := Vector2(s["b"][0], s["b"][1])
		var w := a.distance_to(b)
		_expect(w >= (3.5 if "front" in str(s.get("where", "")) else 5.0) and w <= SHEET_WIDEST, "sheet %s: %.1f m wide" % [s.get("where", "?"), w])
		_expect(float(s["y0"]) >= 3.5, "sheet %s: its foot %.1f m hides the ground floor" % [s.get("where", "?"), s["y0"]])
		_expect(int(s["ad"]) >= 0 and int(s["ad"]) < StreetAds.POSTERS, "sheet %s: poster %s" % [s.get("where", "?"), s["ad"]])
		for k in mids.size():
			# A tower's blank podium carries a row of them, as in Warsaw: neighbours on one wall with other ads.
			var row: bool = wheres[k] == str(s.get("where", "?")) and mids[k].distance_to((a + b) * 0.5) > w \
					and int(sheets[k]["ad"]) != int(s["ad"])
			_expect(row or mids[k].distance_to((a + b) * 0.5) >= SHEET_APART, "sheet %s stands by another" % s.get("where", "?"))
		mids.append((a + b) * 0.5)
		wheres.append(str(s.get("where", "?")))
	var wall_ground := _mounted_sheets(sheets)
	_expect((load(StreetAds.ATLAS) as Texture2D).get_size() == StreetAds.ATLAS_SIZE,
			"the atlas is not %s" % StreetAds.ATLAS_SIZE)
	_words()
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
