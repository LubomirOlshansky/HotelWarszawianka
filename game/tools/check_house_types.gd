extends SceneTree
## House types (scripts/house_types.gd, game/data/house_types.json, docs/design/house-types.md):
## the JSON is sound (every zone a polygon inside the map, every mix names known types with
## positive weights, every palette colour parses and is not loud), the rules hold on made-up
## houses (tall floors read pre-war, low floors post-war, an office stays an office, a tall
## square post-war block is a point block, a grey OSM tag gives way and a coloured one stays),
## and the photo fronts (game/data/photo_fronts.json, drawn from F's photos) score at least
## MIN_CLASSIC (share of "classic" fronts landing in a pre-war type) and MIN_MODERN (share of
## "fins" and "ribbon" fronts landing in a post-war or office type), each on its own so always
## answering one family cannot pass. Low homes, sheds, garages and schools carry the low house type
## (no shop windows) and Jazdów's houses their dark timber, on both paths. Prints an estimate of the typed houses per zone by the OSM
## rule (the game's own count is the build's `house types:` line).
##   godot --headless --path game --script res://tools/check_house_types.gd

## The photo-front scores recorded 2026-11-26 (PR 1), by the OSM rule (no floor heights).
const MIN_CLASSIC := 0.6
const MIN_MODERN := 0.65
## The most saturated a palette colour may be (HSV), so the city never reads as a toy.
const MAX_SATURATION := 0.62

var failed := 0


func _initialize() -> void:
	var d := HouseTypes.data()
	var types: Dictionary = d.get("types", {})
	_expect(not types.is_empty(), "types listed")
	for key in types:
		var t: Dictionary = types[key]
		_expect(int(t.get("rhythm", -1)) in [0, 1, 2, 3], "type %s has a drawn rhythm 0-3" % key)
		_expect(str(t.get("family", "")) in ["prewar", "postwar", "office", "low"], "type %s has a family" % key)
		for c in t.get("walls", []):
			var col := Color.from_string(str(c), Color(0, 0, 0, 0))
			_expect(col.a > 0.0, "type %s colour %s parses" % [key, c])
			_expect(col.s <= MAX_SATURATION, "type %s colour %s is not loud (s %.2f)" % [key, c, col.s])
	var office: Dictionary = types.get("14", {})
	_expect(office.get("name") == "modern_glass_office" and office.get("family") == "office"
			and HouseTypes.rhythm(14) == HouseTypes.RHYTHM_OFFICE, "type 14 is a modern office with office coping")
	_expect(office.get("facade") == [4.5, 3.7, 1.5, 0.0, 0.70, 2.65, 0.65, 0.0, 0.65, 1.0, 0.0, 0.0,
			0.0, 0.0, 0.42, 2.0, 1.0, 1.0, 0.0, 0.0], "type 14 uses the approved ribbon and work schedule")
	_expect(office.get("walls") == ["#425765", "#506975", "#485e61"], "type 14 uses the three glass office colours")
	for key in ["11", "12"]:
		var legacy: Dictionary = types[key]
		_expect(legacy["facade"].slice(16) == [1.0, 1.0, 0.0, 0.0]
				and HouseTypes.rhythm(int(key)) == HouseTypes.RHYTHM_OFFICE, "type %s keeps office hours and roof rhythm" % key)
	_expect(not d["default_mix"].has("14") and "14" not in d["family_default"].values(),
			"type 14 is excluded from fallback zoning")
	var map = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var bounds := Rect2(-4000, -4000, 8000, 8000)
	if map is Dictionary and map.has("bounds"):
		var b: Array = map["bounds"]
		bounds = Rect2(Vector2(b[0], b[1]), Vector2(b[2] - b[0], b[3] - b[1])).grow(400.0)
	var ids := {}
	for z: Dictionary in d.get("zones", []):
		var id := str(z.get("id", ""))
		_expect(id != "" and not ids.has(id), "zone id %s is unique" % id)
		ids[id] = true
		var p: Array = z.get("p", [])
		_expect(p.size() >= 6 and p.size() % 2 == 0, "zone %s is a polygon" % id)
		for i in range(0, p.size() - 1, 2):
			_expect(bounds.has_point(Vector2(p[i], p[i + 1])), "zone %s inside the map" % id)
		var mix: Dictionary = z.get("mix", {})
		_expect(not mix.is_empty(), "zone %s has a mix" % id)
		_expect(not mix.has("14"), "zone %s cannot assign type 14" % id)
		for k in mix:
			_expect(types.has(str(k)) and float(mix[k]) > 0.0, "zone %s mixes known type %s" % [id, k])
			_expect(int(k) != HouseTypes.LOW_HOUSE, "zone %s mixes no low houses (low_type gives them)" % id)
		var low: Dictionary = z.get("low", {})
		for k in low:
			_expect(not (low[k] as Array).is_empty(), "zone %s low kind %s has colours" % [id, k])
			for c in low[k]:
				var col := Color.from_string(str(c), Color(0, 0, 0, 0))
				_expect(col.a > 0.0 and col.s <= MAX_SATURATION, "zone %s low colour %s parses and is not loud" % [id, c])

	# The rules on made-up houses.
	_expect(HouseTypes.family(false, 18.0, 3.9, 30.0, 14.0, false) == "prewar", "3.9 m floors read pre-war")
	_expect(HouseTypes.family(false, 18.0, 2.8, 30.0, 14.0, false) == "postwar", "2.8 m floors read post-war")
	_expect(HouseTypes.family(true, 18.0, 3.9, 30.0, 14.0, false) == "office", "an office stays an office")
	_expect(HouseTypes.family(false, 18.0, 0.0, 30.0, 14.0, true) == "prewar", "beside a courtyard reads pre-war")
	_expect(HouseTypes.family(false, 40.0, 0.0, 30.0, 14.0, false) == "postwar", "40 m with unknown floors reads post-war")
	for seed in [0.05, 0.35, 0.65, 0.95]:
		var t := HouseTypes.pick(-1, "postwar", 50.0, 24.0, 20.0, seed)
		_expect(t == 10 or t == 13, "a tall square post-war block is a point block (or a new build), got %d" % t)
		var pre := HouseTypes.pick(-1, "prewar", 18.0, 30.0, 14.0, seed)
		_expect(str(types.get(str(pre), {}).get("family", "")) == "prewar", "a pre-war pick stays pre-war, got %d" % pre)
	_expect(HouseTypes.replaces_osm(-1, ""), "no colour gives way")
	_expect(HouseTypes.replaces_osm(-1, "#666666"), "a grey colour gives way")
	_expect(HouseTypes.replaces_osm(-1, "gray"), "the word grey gives way")
	_expect(not HouseTypes.replaces_osm(-1, "#c8733f"), "a real colour stays")
	_expect(not HouseTypes.replaces_osm(-1, "white"), "a white tag stays")
	_expect(not HouseTypes.replaces_osm(-1, "#111111"), "a black tag stays")
	_expect(HouseTypes.levels_from_h(5 * 3.3 + 1.0) == 5, "5 storeys from the bake's height")
	_expect(HouseTypes.levels_from_h(17.4) == 0, "a measured height gives no storeys")
	# PR 2a: the shader's encoding and its tables.
	for t in [1, 4, 8, 11, 12, 14, 15, HouseTypes.LOW_HOUSE]:
		for sd in [0.0, 0.5, 0.999]:
			_expect(HouseTypes.decode(HouseTypes.encode(t, sd)) == t, "type %d seed %.3f round-trips" % [t, sd])
			# Half precision (the mesh's UV2 may be stored as 16-bit floats) keeps the type.
			var half := snappedf(HouseTypes.encode(t, sd), 1.0 / 1024.0)
			_expect(HouseTypes.decode(half) == t, "type %d seed %.3f survives half precision" % [t, sd])
	_expect(HouseTypes.encode(0, 0.3) == 0.3, "untyped keeps its seed")
	_expect(HouseTypes.decode(2.5) == 0 and HouseTypes.decode(0.5) == 0, "landmarks and seeds decode as untyped")
	var shader := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	for key in types:
		var f: Array = types[key].get("facade", [])
		_expect(f.size() == 20, "type %s has 20 facade numbers (A-D and the night row N)" % key)
		if f.size() == 20:
			for i in 5:
				var row := ", ".join(f.slice(i * 4, i * 4 + 4).map(func(v): return _g(float(v))))
				var rows := _table(shader, "ABCDN"[i])
				_expect(rows.size() == 16 and rows[int(key) % HouseTypes.ROWS] == row,
						"building.gdshader HOUSE_%s row %s is type %s's (run tools/house_zones.py)" % ["ABCDN"[i], key, key])
	var muranow := HouseTypes.zone_at(Vector2(-2099, -1262))
	_expect(HouseTypes.zone_id(muranow) == "muranow", "Nowolipki is in Muranów (got %s)" % HouseTypes.zone_id(muranow))

	# Parked cars by zone: every share in 0..1, the estates full, the office belt thinner, and the
	# pick a pure function of the place (both city paths keep the same cars).
	for z: Dictionary in d.get("zones", []):
		var share := float(z.get("parked", 1.0))
		_expect(share >= 0.0 and share <= 1.0, "zone %s parks a share in 0..1 (%s)" % [z.get("id"), share])
	_expect(is_equal_approx(HouseTypes.parked_keep(Vector2(-2099, -1262)), 1.0), "Muranów keeps all its parked cars")
	var kept := 0
	var wola := Vector2(-2400, 450)
	var share_w := HouseTypes.parked_keep(wola)
	_expect(share_w < 1.0, "the Wola office belt parks thinner (%.2f)" % share_w)
	for i in 2000:
		var at := wola + Vector2(fmod(i * 7.31, 150.0), fmod(i * 3.17, 90.0))
		if HouseTypes.keeps_parked(at):
			kept += 1
		_expect(HouseTypes.keeps_parked(at) == HouseTypes.keeps_parked(at), "keeps_parked is the same twice")
	_expect(absf(kept / 2000.0 - share_w) < 0.06, "Wola keeps about its share of parked cars (%.2f of %.2f)" % [kept / 2000.0, share_w])

	# The photo fronts and the census, from the baked map.
	_expect(map is Dictionary, "res://map/centrum.json loads (run tools/setup_map.sh)")
	if map is Dictionary:
		_low_houses(map, types)
		_photo_score(map, types)
		_keep_looks(map)
		_modern_offices(map)
		_census(map)
	if failed == 0:
		print("check_house_types: OK")
	quit(1 if failed > 0 else 0)


## No shop fronts on low homes, sheds, garages and schools (F, 2026-12-22: Jazdów's timber houses
## looked like a row of shops). An untyped wall's ground floor is shop windows in the shader, so
## every such building in the map must get a type, on both paths, and that type must have none.
func _low_houses(map: Dictionary, types: Dictionary) -> void:
	var row: Array = types.get(str(HouseTypes.LOW_HOUSE), {}).get("facade", [])
	_expect(row.size() == 20 and float(row[8]) == 0.0, "the low house has no shop windows")
	_expect(HouseTypes.low_type(-1, "retail", 5.0) == 0 and HouseTypes.low_type(-1, "yes", 5.0) == 0, "a low shop stays a shop")
	_expect(HouseTypes.low_type(-1, "school", 14.0) == 0, "a tall school is no low house")
	var Builder: GDScript = load("res://scripts/map_builder.gd")
	var mb: Node3D = Builder.new()
	var jazdow := 0
	var low := 0
	for bld: Dictionary in map.get("buildings", []):
		var kind := str(bld["kind"])
		var h := float(bld.get("h", 0.0))
		var p: Array = bld.get("p", [])
		if p.size() < 6 or h >= 8.0 or not HouseTypes.LOW_KINDS.has(kind):
			continue
		var poly := PackedVector2Array()
		var box := Rect2(Vector2(p[0], p[1]), Vector2.ZERO)
		for i in range(0, p.size() - 1, 2):
			poly.append(Vector2(p[i], p[i + 1]))
			box = box.expand(poly[-1])
		var at := box.get_center()
		low += 1
		if mb._osm_house_type(bld, poly, h, at, 7) != HouseTypes.LOW_HOUSE:
			_expect(false, "the low %s at %s is typed on the OSM path" % [kind, at])
		if HouseTypes.zone_id(HouseTypes.zone_at(at)) != "jazdow" or kind != "detached":
			continue
		jazdow += 1
		_expect(mb._osm_house_colour.a > 0.0 and mb._osm_house_colour.v < 0.4, "the Jazdów house at %s is dark timber" % at)
		if Geometry2D.is_point_in_polygon(at, poly):
			mb.data = {"buildings": [bld]}
			var run := _typed_run(mb, at, h, Color(0.8, 0.8, 0.8))
			_expect(HouseTypes.decode(run[1]) == HouseTypes.LOW_HOUSE and (run[0] as Color).v < 0.4,
					"the Jazdów house at %s is dark timber on the LoD2 path" % at)
	_expect(jazdow > 0, "Jazdów has its houses")
	print("low houses: %d with no shop front, %d timber houses in Jazdów" % [low, jazdow])
	mb.free()


## The looks F kept (house_types.json keep_look, 2026-12-13: Smolna 23 lost its grey look to the
## zone palette on 26 Nov). Each point stands in one typed OpenStreetMap house, and the house types
## leave that house alone on both paths: a made-up LoD2 run on it keeps its bake colour and takes
## its R4 type (MapBuilder._typed_lod2), and the OSM path paints no palette (_osm_house_type).
## The same run with the list emptied must be repainted, so the check can fail.
func _keep_looks(map: Dictionary) -> void:
	var keep := HouseTypes.keep_points()
	_expect(keep.size() == (HouseTypes.data().get("keep_look", []) as Array).size(), "every keep_look row has a point")
	var Builder: GDScript = load("res://scripts/map_builder.gd")
	var mb: Node3D = Builder.new()
	mb.data = map
	for at in keep:
		var hits: Array[Dictionary] = []
		for bld: Dictionary in map.get("buildings", []):
			var p: Array = bld.get("p", [])
			if p.size() < 6 or not (str(bld["kind"]) in Builder.TYPED_HOMES or str(bld["kind"]) in Builder.TYPED_OFFICES):
				continue
			var poly := PackedVector2Array()
			for i in range(0, p.size() - 1, 2):
				poly.append(Vector2(p[i], p[i + 1]))
			if Geometry2D.is_point_in_polygon(at, poly):
				hits.append({"poly": poly, "bld": bld})
		_expect(hits.size() == 1, "keep_look %s stands in one ordinary house (%d)" % [at, hits.size()])
		if hits.size() != 1:
			continue
		var poly: PackedVector2Array = hits[0]["poly"]
		var bld: Dictionary = hits[0]["bld"]
		var h := float(bld.get("h", 20.0))
		var old: int = Builder._building_type(str(bld["kind"]), poly, h)
		_expect(old > 0, "keep_look %s is a typed house" % at)
		var grey := Color(0.725, 0.745, 0.769, 1.0)  # the bake's #b9bec4
		var kept := _typed_run(mb, at, h, grey)
		_expect(kept[0] == grey, "keep_look %s keeps its bake colour (got %s)" % [at, kept[0]])
		_expect(HouseTypes.decode(kept[1]) == int(HouseTypes.FROM_R4.get(old, 0)),
				"keep_look %s keeps its R4 type %d (got %d)" % [at, old, HouseTypes.decode(kept[1])])
		mb._osm_house_type(bld, poly, h, at, 7)
		_expect(mb._osm_house_colour.a == 0.0, "keep_look %s takes no palette on the OSM path" % at)
	# Negative control: without the list the zones repaint the first house.
	if not keep.is_empty():
		var saved := HouseTypes._keep
		HouseTypes._keep = PackedVector2Array()
		var grey := Color(0.725, 0.745, 0.769, 1.0)
		var painted := _typed_run(mb, keep[0], 24.0, grey)
		HouseTypes._keep = saved
		_expect(painted[0] != grey, "without keep_look the zone palette repaints %s (the check can fail)" % keep[0])
	# A paint zone's wall colour outlives the house types and the boulevard plasters (2026-12-24: the
	# cream tenements of ul. Sienna by al. Jana Pawła II came out tan).
	var zone_at := Vector2(-1600.0, 290.0)
	var cream := Color("#e2dac6")
	var zone_marks = Builder.Landmarks.new(mb, map)
	_expect(_typed_run(mb, zone_at, 18.0, Color("#b0885c"), zone_marks, Rect2(), true)[0] == cream,
			"the paint zone at %s keeps its wall colour" % zone_at)
	_expect(_typed_run(mb, zone_at, 18.0, Color("#b0885c"), zone_marks)[0] != cream,
			"without the zone the house types repaint %s (the check can fail)" % zone_at)
	mb.free()


## One made-up LoD2 run (a 6 m wall square round `at`, `h` tall, colour `c`, seed 0.3) through
## MapBuilder._typed_lod2, or with `whole` through every repaint: [its first wall colour, its UV2.x].
func _typed_run(mb: Node3D, at: Vector2, h: float, c: Color, marks = null, bounds := Rect2(), whole := false) -> Array:
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv2 := PackedVector2Array()
	var box := bounds if bounds.has_area() else Rect2(at - Vector2(3, 3), Vector2(6, 6))
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var n := Vector3(b.y - a.y, 0.0, a.x - b.x).normalized()
		for q in [Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(b.x, h, b.y),
				Vector3(a.x, 0, a.y), Vector3(b.x, h, b.y), Vector3(a.x, h, a.y)]:
			pos.append(q)
			nrm.append(n)
			col.append(c)
			uv2.append(Vector2(0.3, h))
	var runs: Array[Vector3i] = [Vector3i(0, pos.size(), 0)]
	var painted := PackedByteArray()
	painted.resize(pos.size() / 3)
	var out: Array = mb._repaint_lod2(marks, pos, nrm, col, uv2, painted, runs, painted) if whole \
			else mb._typed_lod2(pos, nrm, col, uv2, runs, painted, marks)
	return [(out[0] as PackedColorArray)[0], (out[1] as PackedVector2Array)[0].x]


func _modern_offices(map: Dictionary) -> void:
	# The LoD2 survey is the map pack (derived, not in a plain CI checkout): like
	# check_front_bodies, say it skipped instead of failing when it is absent.
	if not FileAccess.file_exists("res://map/lod2.json") or not FileAccess.file_exists("res://map/lod2.bin"):
		print("check_house_types: modern offices skipped (no map/lod2.*; tools/map_pack.py fetch)")
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://map/lod2.json"))
	if not parsed is Dictionary:
		_expect(false, "modern office evidence needs a readable LoD2 survey")
		return
	var lod2: Dictionary = parsed
	var Builder: GDScript = load("res://scripts/map_builder.gd")
	var mb: Node3D = Builder.new()
	mb.data = map
	mb._in_sector = true
	var marks = Builder.Landmarks.new(mb, map)
	var selected: Array = HouseTypes.data().get("modern_offices", [])
	_expect(not selected.is_empty(), "type 14 has positively identified offices")
	var rule_counts := {"a": 0, "b": 0, "c": 0}
	var outlines := {}
	for entry: Dictionary in selected:
		var outline: Array = entry["p"]
		_expect(not outlines.has(outline), "modern office %s has a unique footprint" % entry["id"])
		outlines[outline] = entry
	var fallback := {}
	for idx: Variant in lod2["keep_osm"]:
		fallback[int(idx)] = true
	var found := {}
	var office_types := {}
	for index in map["buildings"].size():
		var bld: Dictionary = map["buildings"][index]
		var p: Array = bld["p"]
		var kind := str(bld["kind"])
		if p.size() < 6:
			continue
		var poly: PackedVector2Array = mb._pts(p)
		var box: Rect2 = mb._box_of_pts(poly)
		var at := box.get_center()
		var h := float(bld["h"])
		var hsh := absi(int(poly[0].x * 73.0 + poly[0].y * 31.0))
		var picked: int = mb._osm_house_type(bld, poly, h, at, hsh, marks)
		_expect((picked == 14) == (outlines.has(p) and h >= 25.0 and h <= 55.0),
				"OSM type 14 requires a selected, unowned footprint at the right height at %s" % at)
		if not outlines.has(p):
			if kind in Builder.TYPED_OFFICES:
				office_types[picked] = true
			continue
		var entry: Dictionary = outlines[p]
		_expect(not found.has(entry["id"]), "modern office %s matches one footprint" % entry["id"])
		found[entry["id"]] = true
		_expect(mb._unowned_office(poly, marks), "modern office %s has no other facade owner" % entry["id"])
		_office_evidence(mb, map, bld, poly, entry)
		rule_counts[entry["rule"]] += 1
		var grey := Color("#b9bec4")
		var measured := _office_survey(mb, entry)
		var run_box: Rect2 = measured[0]
		var run_h: float = measured[1]
		if run_box.has_area():
			var typed := _typed_run(mb, run_box.get_center(), run_h, grey, marks, run_box)
			_expect(HouseTypes.decode(typed[1]) == 14, "the surveyed run takes type 14 on %s" % entry["id"])
			var replace := HouseTypes.replaces_osm(HouseTypes.zone_at(run_box.get_center()), bld.get("c", ""))
			_expect((typed[0] != grey) == replace, "%s takes its palette only where the OSM colour gives way" % entry["id"])
			var unrelated := _typed_run(mb, run_box.get_center(), run_h, grey, marks)
			_expect(HouseTypes.decode(unrelated[1]) != 14, "another run over %s keeps its own type" % entry["id"])
		else:
			_expect(fallback.has(index) and picked == 14, "OSM-only office %s survives LoD2 suppression" % entry["id"])
		var homes := bld.duplicate()
		homes["kind"] = "apartments"
		var test_height := run_h if run_box.has_area() else h
		_expect(mb._osm_house_type(homes, poly, test_height, at, hsh, marks) != 14, "housing at %s cannot get type 14" % at)
		for veto in [{"heritage": "2"}, {"historic": "yes"}, {"protect_class": "3"}, {"start_date": "1989"}]:
			var protected := bld.duplicate()
			protected.merge(veto)
			_expect(mb._osm_house_type(protected, poly, test_height, at, hsh, marks) != 14,
					"historic or protected metadata excludes %s" % entry["id"])
		for other_height in [24.9, 55.1]:
			_expect(mb._osm_house_type(bld, poly, other_height, at, hsh, marks) != 14,
					"%s at %.1f m stays outside type 14" % [entry["id"], other_height])
		var kept_looks := HouseTypes._keep
		HouseTypes._keep = kept_looks.duplicate()
		var triangles := Geometry2D.triangulate_polygon(poly)
		var interior := (poly[triangles[0]] + poly[triangles[1]] + poly[triangles[2]]) / 3.0
		HouseTypes._keep.append(interior)
		_expect(mb._osm_house_type(bld, poly, test_height, at, hsh, marks) != 14, "kept look excludes type 14 on OSM")
		if run_box.has_area():
			var kept := _typed_run(mb, run_box.get_center(), run_h, grey, marks, run_box)
			_expect(HouseTypes.decode(kept[1]) != 14, "kept look excludes type 14 on LoD2")
		HouseTypes._keep = kept_looks
		# Exercise the same ownership checks that protect the existing landmark, photo and block sites.
		for owner in ["palace", "zlota44", "warsaw_towers", "asbud", "pf_test", "blk_test"]:
			marks.sites.append({"key": owner, "box": box, "zone": [poly]})
			_expect(mb._osm_house_type(bld, poly, test_height, at, hsh, marks) != 14, "%s excludes type 14 on OSM" % owner)
			if run_box.has_area():
				var owned := _typed_run(mb, run_box.get_center(), run_h, grey, marks, run_box)
				_expect(HouseTypes.decode(owned[1]) != 14, "%s excludes type 14 on LoD2" % owner)
			marks.sites.pop_back()
	_expect(found.size() == selected.size(), "each selected office exists in the map and takes type 14")
	_expect(office_types.has(11) and office_types.has(12), "unselected offices still take both legacy types")
	print("house types: %d verified modern office footprints (a %d, b %d, c %d)" %
			[found.size(), rule_counts["a"], rule_counts["b"], rule_counts["c"]])
	_regression_boxes(mb, marks, map["buildings"])
	mb.free()


func _office_evidence(mb: Node3D, map: Dictionary, bld: Dictionary, poly: PackedVector2Array, entry: Dictionary) -> void:
	var name := str(bld["name"])
	if entry.has("parent"):
		var parent := str(entry["parent"])
		var enclosed := false
		for landmark: Dictionary in map["landmarks"]:
			if landmark["name"] != parent:
				continue
			var bounds: PackedVector2Array = mb._pts(landmark["p"])
			for ring: PackedVector2Array in Geometry2D.offset_polygon(bounds, 0.25):
				if Array(poly).all(func(q): return Geometry2D.is_point_in_polygon(q, ring)):
					enclosed = true
					break
		_expect(enclosed and int(entry.get("osm_way", 0)) > 0, "%s belongs to its mapped office parent" % entry["id"])
		name = parent
	else:
		_expect(str(bld["kind"]) in ["office", "commercial"], "%s has a mapped office or commercial use" % entry["id"])
	match entry["rule"]:
		"a":
			_expect(int(entry["year"]) >= 1990 and str(entry["source"]).begins_with("https://"),
					"%s has a documented modern construction year" % entry["id"])
		"b":
			var words := RegEx.create_from_string(HouseTypes.data()["modern_office_name"])
			_expect(words.search(name) != null, "%s has an office-centre name on its OSM building" % entry["id"])
		"c":
			var district: Array = HouseTypes.data()["modern_office_districts"][entry["district"]]
			var ring: PackedVector2Array = mb._pts(district)
			_expect(Array(poly).all(func(q): return Geometry2D.is_point_in_polygon(q, ring)),
					"%s lies inside its surveyed office corridor" % entry["id"])


## Check the surveyed bounds and height from the actual LoD2 run. B and C also require a
## predominantly flat roof by projected area, so vertical walls and plant boxes cannot
## dominate the check. A dated OSM-only office has no surveyed run.
func _office_survey(mb: Node3D, entry: Dictionary) -> Array:
	if not entry.has("lod2_vertices"):
		_expect(entry["rule"] == "a", "%s requires a LoD2 roof for its evidence rule" % entry["id"])
		return [Rect2(), 0.0]
	var sample: Array = mb._read_lod2_runs(entry["lod2_vertices"])
	var count: int = sample[0]
	var f: PackedFloat32Array = sample[1]
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for i in count:
		var p := Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
		lo = lo.min(p)
		hi = hi.max(p)
	var run: Array = entry["lod2"]
	var a := Vector2(run[0], run[1])
	var b := Vector2(run[2], run[3])
	_expect(a.distance_to(Vector2(lo.x, lo.z)) <= 0.08 and b.distance_to(Vector2(hi.x, hi.z)) <= 0.08,
			"%s matches the surveyed LoD2 run" % entry["id"])
	var height := hi.y - lo.y
	_expect(height >= 25.0 and height <= 55.0, "%s has a surveyed height of 25–55 m" % entry["id"])
	if entry["rule"] in ["b", "c"]:
		var flat := 0.0
		var roof := 0.0
		for i in range(0, count, 3):
			var ny := f[count * 3 + i * 3 + 1]
			if ny <= 0.3 or f[count * 12 + i * 2 + 1] >= 0.0:
				continue
			var j := i * 3
			var p0 := Vector2(f[j], f[j + 2])
			var p1 := Vector2(f[j + 3], f[j + 5])
			var p2 := Vector2(f[j + 6], f[j + 8])
			var area := absf((p1 - p0).cross(p2 - p0)) * 0.5
			roof += area
			if ny >= 0.97:
				flat += area
		_expect(roof > 0.0 and flat >= roof * 0.9, "%s has a predominantly flat LoD2 roof" % entry["id"])
	return [Rect2(a, b - a), height]


## The six shot boxes in docs/design/house-types.md also have a CPU guard. Compare their
## type and palette output with the modern office table enabled and empty.
func _regression_boxes(mb: Node3D, marks, buildings: Array) -> void:
	var boxes := {
		"A Hoża/Wilcza": Vector2(-740, 980), "B Muranów": Vector2(-2099, -1262),
		"C Za Żelazną Bramą": Vector2(-1720, -340), "D Plac Konstytucji": Vector2(-553, 1330),
		"E Ząbkowska": Vector2(1335, -2243), "F Tamka": Vector2(208, -405),
	}
	var saved := HouseTypes._modern_offices
	for key: String in boxes:
		var box := Rect2((boxes[key] as Vector2) - Vector2(100, 100), Vector2(200, 200))
		var tested := false
		for bld: Dictionary in buildings:
			var p: Array = bld["p"]
			if p.size() < 6 or not box.has_point(Vector2(p[0], p[1])):
				continue
			var poly: PackedVector2Array = mb._pts(p)
			var at: Vector2 = mb._box_of_pts(poly).get_center()
			var h := float(bld["h"])
			var hsh := absi(int(poly[0].x * 73.0 + poly[0].y * 31.0))
			var actual: int = mb._osm_house_type(bld, poly, h, at, hsh, marks)
			var colour: Color = mb._osm_house_colour
			HouseTypes._modern_offices = {}
			var legacy: int = mb._osm_house_type(bld, poly, h, at, hsh, marks)
			HouseTypes._modern_offices = saved
			_expect(actual == legacy and colour == mb._osm_house_colour, "%s keeps its OSM type and palette at %s" % [key, at])
			# Sample a real footprint's LoD2 classification for each box using its mapped height.
			if not tested and actual > 0 and Geometry2D.is_point_in_polygon(at, poly):
				var grey := Color("#b9bec4")
				var with_offices := _typed_run(mb, at, h, grey, marks)
				HouseTypes._modern_offices = {}
				var without_offices := _typed_run(mb, at, h, grey, marks)
				HouseTypes._modern_offices = saved
				_expect(with_offices == without_offices, "%s keeps its LoD2 type and palette" % key)
				tested = true
		_expect(tested, "%s contains a typed building" % key)
		if tested:
			print("house types: regression box %s checked" % key)


## Each judged photo front: its family from the OSM house under it, as the OSM path decides
## (zone and shape; floor heights need the LoD2 run, which this check does not load).
func _photo_score(map: Dictionary, types: Dictionary) -> void:
	var fronts = JSON.parse_string(FileAccess.get_file_as_string("res://data/photo_fronts.json"))
	if not fronts is Array:
		return
	var houses: Array = map.get("buildings", [])
	var judged := {"classic": 0, "modern": 0}
	var right := {"classic": 0, "modern": 0}
	for f: Dictionary in fronts:
		var want := ""
		match str(f.get("style", "")):
			"classic":
				want = "prewar"
			"fins", "ribbon":
				want = "postwar/office"
		if want == "":
			continue
		var o: Array = f.get("outline", [])
		var poly := PackedVector2Array()
		for i in range(0, o.size() - 1, 2):
			poly.append(Vector2(o[i], o[i + 1]))
		if poly.size() < 3:
			continue
		var centre := Vector2.ZERO
		for q in poly:
			centre += q
		centre /= poly.size()
		var h := 0.0
		var kind := "yes"
		for bld: Dictionary in houses:
			var p: Array = bld["p"]
			if absf(float(p[0]) - centre.x) > 200.0 or absf(float(p[1]) - centre.y) > 200.0:
				continue
			var bp := PackedVector2Array()
			for i in range(0, p.size() - 1, 2):
				bp.append(Vector2(p[i], p[i + 1]))
			if Geometry2D.is_point_in_polygon(centre, bp):
				h = float(bld.get("h", 0.0))
				kind = str(bld.get("kind", "yes"))
				break
		var zone := HouseTypes.zone_at(centre)
		var fp := HouseTypes.footprint(poly)
		var fam := HouseTypes.family(kind in ["office", "commercial", "government", "hotel"], h, 0.0, fp.x, fp.y, false, HouseTypes.zone_family(zone))
		var t := HouseTypes.pick(zone, fam, h, fp.x, fp.y, fposmod(centre.x * 0.0731 + centre.y * 0.0417, 1.0))
		var got := str(types.get(str(t), {}).get("family", ""))
		var cls := "classic" if want == "prewar" else "modern"
		judged[cls] += 1
		if (want == "prewar" and got == "prewar") or (want == "postwar/office" and got in ["postwar", "office"]):
			right[cls] += 1
	var classic := float(right["classic"]) / maxf(judged["classic"], 1.0)
	var modern := float(right["modern"]) / maxf(judged["modern"], 1.0)
	print("house types: photo fronts classic %d of %d pre-war, modern %d of %d post-war or office" % [right["classic"],
			judged["classic"], right["modern"], judged["modern"]])
	_expect(classic >= MIN_CLASSIC, "classic photo fronts %.2f at least %.2f" % [classic, MIN_CLASSIC])
	_expect(modern >= MIN_MODERN, "modern photo fronts %.2f at least %.2f" % [modern, MIN_MODERN])


## Typed houses per zone and type by the OSM path's rule (zone and shape; the LoD2 runs add
## floor heights at build time and print their own census, `house types:`): the PR's table.
func _census(map: Dictionary) -> void:
	var per := {}
	for bld: Dictionary in map.get("buildings", []):
		var p: Array = bld["p"]
		var kind := str(bld.get("kind", ""))
		var h := float(bld.get("h", 0.0))
		if p.size() < 6 or h < 10.0 or not kind in ["yes", "apartments", "residential", "house", "retail", "office", "commercial", "government", "hotel"]:
			continue
		var poly := PackedVector2Array()
		for i in range(0, p.size() - 1, 2):
			poly.append(Vector2(p[i], p[i + 1]))
		var centre := Vector2.ZERO
		for q in poly:
			centre += q
		centre /= poly.size()
		var zone := HouseTypes.zone_at(centre)
		var fp := HouseTypes.footprint(poly)
		var fam := HouseTypes.family(kind in ["office", "commercial", "government", "hotel"], h, 0.0, fp.x, fp.y, false, HouseTypes.zone_family(zone))
		var t := HouseTypes.pick(zone, fam, h, fp.x, fp.y, fposmod(centre.x * 0.0731 + centre.y * 0.0417, 1.0))
		var zid := HouseTypes.zone_id(zone)
		if not per.has(zid):
			per[zid] = {}
		per[zid][HouseTypes.type_name(t)] = int(per[zid].get(HouseTypes.type_name(t), 0)) + 1
	var zones := per.keys()
	zones.sort()
	for z in zones:
		var row: Dictionary = per[z]
		var names := row.keys()
		names.sort_custom(func(a, b): return row[a] > row[b])
		print("  %-22s %s" % [z, ", ".join(names.map(func(n): return "%s %d" % [n, row[n]]))])


## The rows of building.gdshader's `const vec4 HOUSE_<name>[16]`, each as its numbers' text.
func _table(shader: String, name: String) -> PackedStringArray:
	var at := shader.find("const vec4 HOUSE_%s[16] = vec4[16](vec4(" % name)
	if at < 0:
		return PackedStringArray()
	var line := shader.substr(at, shader.find("\n", at) - at)
	line = line.substr(line.find("(vec4(") + 6)
	line = line.substr(0, line.rfind("));"))
	return line.split("), vec4(")


## A number as Python's "%g" writes it (house_zones.py's shader rows).
func _g(v: float) -> String:
	return str(int(v)) if v == floorf(v) else String.num(v, 6)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		print("FAIL: ", what)
