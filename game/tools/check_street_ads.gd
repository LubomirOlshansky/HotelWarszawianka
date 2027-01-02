extends SceneTree
## The parody ads (street_ads.gd, game/data/street_ads.json, tools/ads_atlas.py): every ad is one of the
## atlas's posters, sheets and cases keep their sizes and their distances, no word on a poster is a real
## brand, and what is built is one mesh a sector with every face turned to the side it is seen from and
## a collider for every case. Run: godot --headless --path game --script res://tools/check_street_ads.gd

const StreetAds := preload("res://scripts/street_ads.gd")
const Builder := preload("res://scripts/map_builder.gd")
const Fakes := preload("res://tools/fakes.gd")
const PropRoom := preload("res://scripts/prop_room.gd")
const CASE_APART := 60.0
const CASES_MOST := 260
const SHEET_APART := 40.0
const TRIANGLES_MOST := 20000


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
	for s: Dictionary in sheets:
		var a := Vector2(s["a"][0], s["a"][1])
		var b := Vector2(s["b"][0], s["b"][1])
		var w := a.distance_to(b)
		_expect(w >= 5.0 and w <= 9.5, "sheet %s: %.1f m wide" % [s.get("where", "?"), w])
		_expect(float(s["y0"]) >= 3.5, "sheet %s: its foot %.1f m hides the ground floor" % [s.get("where", "?"), s["y0"]])
		_expect(int(s["ad"]) >= 0 and int(s["ad"]) < StreetAds.POSTERS, "sheet %s: poster %s" % [s.get("where", "?"), s["ad"]])
		for m in mids:
			_expect(m.distance_to((a + b) * 0.5) >= SHEET_APART, "sheet %s stands by another" % s.get("where", "?"))
		mids.append((a + b) * 0.5)
	_expect((load(StreetAds.ATLAS) as Texture2D).get_width() == int(StreetAds.ATLAS_SIZE),
			"the atlas is not %d wide" % int(StreetAds.ATLAS_SIZE))
	_words()
	_shelter_faces()
	var map := AdsMap.new()
	map._prop_room.post(Vector2(cases[0][0], cases[0][1]), 0.2)
	_expect(StreetAds.settle(map).size() == cases.size() - 1, "a case in a trunk is left out, the others stand")
	map._prop_room = PropRoom.new()
	map._ad_cases = StreetAds.settle(map)
	_expect(map._prop_room.taken(PropRoom.corners(Vector2(cases[0][0], cases[0][1]), 0.0, PropRoom.HALF[&"bin"])),
			"a case holds its place against a bin")
	StreetAds.build(map, [10.0, 20.0, 0.7, -900.0, 30.0, -2.0])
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


## The drawn poster must clear the whole lightbox on both faces, including its raised strips.
func _shelter_faces() -> void:
	var builder := Builder.new()
	builder._make_shared()
	var shelter: ArrayMesh = builder._shared["shelter"]
	var arrays := shelter.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var tile := StreetAds.Tile.new()
	StreetAds.shelter_pictures(tile, Transform3D.IDENTITY)
	for side: float in [1.0, -1.0]:
		var lit_edge := -INF
		var lit_rect := Rect2()
		for i in vertices.size():
			if uv[i].x > 0.5:
				lit_edge = maxf(lit_edge, side * (vertices[i].x - StreetAds.SHELTER_AT.x))
				var yz := Vector2(vertices[i].y, vertices[i].z)
				lit_rect = Rect2(yz, Vector2.ZERO) if lit_rect == Rect2() else lit_rect.expand(yz)
		var front := -INF
		var picture_rect := Rect2()
		for i in tile.verts.size():
			if tile.norms[i].x * side > 0.5:
				front = maxf(front, side * (tile.verts[i].x - StreetAds.SHELTER_AT.x))
				var yz := Vector2(tile.verts[i].y, tile.verts[i].z)
				picture_rect = Rect2(yz, Vector2.ZERO) if picture_rect == Rect2() else picture_rect.expand(yz)
		_expect(is_finite(lit_edge) and front - lit_edge >= 0.005,
				"shelter poster side %+.0f clears its lit strips by %.3f m" % [side, front - lit_edge])
		_expect(lit_rect.has_area() and picture_rect.encloses(lit_rect),
				"shelter poster side %+.0f covers its lit face" % side)
	builder.free()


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
