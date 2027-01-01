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

const FloorCheck := preload("res://tools/check_floor_level.gd")
const FacadeSections := preload("res://scripts/facade_sections.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const FacadeKit := preload("res://scripts/facade_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const HouseRelief := preload("res://scripts/house_relief.gd")

## Accuracy targets in basis points. The majority-host audit found 22/34 modern fronts
## (64.7059%) at the current baseline. Coverage is reported separately.
const MIN_CLASSIC := 6000
const MIN_MODERN := 6470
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
	_expect(HouseTypes.encode(HouseTypes.ServiceType.ANNEX, 0.3) == 0.3, "the pilot annex has no shader row")
	_expect(is_equal_approx(HouseTypes.facade_seed(HouseTypes.encode(HouseTypes.LOW_HOUSE, 0.5)), 0.5),
			"the low-house row retains its facade seed")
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
		_wall_roles(map)
		_pilot_facades(map)
	_overlap_examples()
	_district_examples()
	_house_relief()
	_sections()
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
## Match against the actual host footprint. MAX overlap uses the strongest geometry match
## even when that host is untyped. A front without a majority host is counted separately.
func _photo_score(map: Dictionary, types: Dictionary) -> void:
	var fronts: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/photo_fronts.json"))
	_expect(fronts is Array, "photo fronts load")
	if not fronts is Array:
		return
	var houses: Array = []
	for bld: Dictionary in map.get("buildings", []):
		var poly := HouseTypes._ring(bld["p"])
		if poly.size() >= 3:
			houses.append([poly, HouseTypes.outline_bounds(poly), bld])
	var judged := {"classic": 0, "modern": 0}
	var right := {"classic": 0, "modern": 0}
	var unmatched := 0
	var untyped := {"classic": 0, "modern": 0}
	for f: Dictionary in fronts:
		var style := str(f.get("style", ""))
		if style not in ["classic", "fins", "ribbon"]:
			continue
		var outline := HouseTypes._ring(f.get("outline", []))
		var host := _overlap_host(outline, houses)
		if host.is_empty():
			unmatched += 1
			continue
		var t := _osm_type(host[2], host[0], (host[1] as Rect2).get_center())
		var cls := "classic" if style == "classic" else "modern"
		if t == 0:
			untyped[cls] += 1
			continue
		var got := str(types.get(str(t), {}).get("family", ""))
		judged[cls] += 1
		if (cls == "classic" and got == "prewar") or (cls == "modern" and got in ["postwar", "office"]):
			right[cls] += 1
	print("house types: photo fronts classic %d of %d pre-war, modern %d of %d post-war or office, %d unmatched, %d matched untyped" %
			[right["classic"], judged["classic"], right["modern"], judged["modern"], unmatched, untyped["classic"] + untyped["modern"]])
	for cls: String in judged:
		var target := MIN_CLASSIC if cls == "classic" else MIN_MODERN
		_expect(judged[cls] > untyped[cls], "the OSM rule classifies most matched %s fronts" % cls)
		_expect(_meets_photo_target(right[cls], judged[cls], target), "%s photo fronts %.2f%% at least %.2f%%" %
				[cls, 100.0 * right[cls] / maxf(judged[cls], 1.0), target / 100.0])


func _meets_photo_target(right: int, judged: int, target: int) -> bool:
	return judged > 0 and 10000 * right >= target * judged


func _overlap_host(outline: PackedVector2Array, houses: Array) -> Array:
	var area := absf(MapBuilder._poly_area(outline))
	if area < 0.1:
		return []
	var box := HouseTypes.outline_bounds(outline)
	var best := area * 0.5
	var answer: Array = []
	var tied := false
	for row: Array in houses:
		if not box.intersects(row[1]):
			continue
		var signed_overlap := 0.0
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(outline, row[0]):
			signed_overlap += MapBuilder._poly_area(piece)
		var overlap := absf(signed_overlap)
		if overlap <= area * 0.5:
			continue
		if absf(overlap - best) <= 0.02:
			tied = true
		elif overlap > best:
			best = overlap
			answer = row
			tied = false
	return [] if tied else answer


func _overlap_examples() -> void:
	_expect(not _meets_photo_target(22, 34, 6500), "64.7059% falls short of 65%")
	_expect(_meets_photo_target(22, 34, MIN_MODERN), "the modern baseline passes")
	_expect(not _meets_photo_target(21, 34, MIN_MODERN), "losing one modern hit fails")
	# The L-shaped host's box centre is in the small square, and its vertex mean is outside.
	var host := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 2),
			Vector2(2, 2), Vector2(2, 10), Vector2(0, 10)])
	var neighbour := PackedVector2Array([Vector2(2, 2), Vector2(8, 2), Vector2(8, 8), Vector2(2, 8)])
	var box := HouseTypes.outline_bounds(host)
	var rows := [[neighbour, HouseTypes.outline_bounds(neighbour), {"kind": "apartments"}],
			[host, box, {"kind": "office"}]]
	_expect(box.get_center() == Vector2(5, 5), "uses the builder's bounds centre")
	var matched := _overlap_host(host, rows)
	_expect(not matched.is_empty() and matched[2]["kind"] == "office", "photo outline matches the L-shaped host by area")
	_expect(_overlap_host(host, rows.slice(0, 1)).is_empty(), "no overlap stays unmatched")
	_expect(_overlap_host(host, [rows[1], rows[1]]).is_empty(), "tied host overlap stays unmatched")
	_expect(_osm_type({"kind": "office", "h": 11.0}, host, box.get_center()) == 0, "11 m office is untyped in the census")
	_expect(_osm_type({"kind": "office", "h": 12.0}, host, box.get_center()) > 0, "12 m office is eligible in the census")


func _osm_type(bld: Dictionary, poly: PackedVector2Array, centre: Vector2) -> int:
	var kind := str(bld.get("kind", ""))
	var h := float(bld.get("h", 0.0))
	if MapBuilder._building_type(kind, poly, h) == 0:
		return 0
	return HouseTypes.osm_pick(kind in MapBuilder.TYPED_OFFICES, poly, h, centre)


## Typed houses per zone by the ordinary OSM rule (the LoD2 run adds measured floor heights).
func _census(map: Dictionary) -> void:
	var per := {}
	for bld: Dictionary in map.get("buildings", []):
		var poly := HouseTypes._ring(bld["p"])
		if poly.size() < 3:
			continue
		var centre := HouseTypes.outline_bounds(poly).get_center()
		var t := _osm_type(bld, poly, centre)
		if t == 0:
			continue
		var zid := HouseTypes.zone_id(HouseTypes.zone_at(centre))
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


func _wall_roles(map: Dictionary) -> void:
	var seen := {}
	for bld: Dictionary in map.get("buildings", []):
		var poly := HouseTypes._ring(bld["p"])
		if poly.size() < 3:
			continue
		var district := HouseTypes.district_at(HouseTypes.outline_bounds(poly).get_center())
		if district.is_empty():
			continue
		var roles: String = HouseTypes.wall_record(district, poly)[0]
		_expect(roles.length() == poly.size(), "every district wall has a role at %s" % [poly[0]])
		for digit in roles:
			var role := int(digit)
			_expect(role >= HouseTypes.WallRole.STREET_FRONT and role <= HouseTypes.WallRole.CORNER,
					"wall role is in the baked vocabulary at %s" % [poly[0]])
			seen[role] = true
	for role in [HouseTypes.WallRole.STREET_FRONT, HouseTypes.WallRole.REAR_WING, HouseTypes.WallRole.PARTY_WALL, HouseTypes.WallRole.CORNER]:
		_expect(seen.has(role), "the pilot exercises wall role %d" % role)


## Two real apartment footprints. Render the ordinary OSM walls into the same mesh batch used
## by the city; the MDM block keeps its shader row and a street frontage.
func _pilot_facades(map: Dictionary) -> void:
	var mb := MapBuilder.new()
	var marks := MapBuilder.Landmarks.new(mb, map)
	var rear_found := false
	var mdm_found := false
	for bld: Dictionary in map["buildings"]:
		var poly := HouseTypes._ring(bld["p"])
		var centre := HouseTypes.outline_bounds(poly).get_center()
		var rear := centre.distance_to(Vector2(-769.1, 1015.85)) < 0.05
		var mdm := centre.distance_to(Vector2(-795.55, 1024.85)) < 0.05
		if not rear and not mdm:
			continue
		mb.data = {"buildings": [bld], "roads": map["roads"]}
		var surface := Chunked.new()
		mb._build_buildings(surface, [], marks)
		if rear:
			rear_found = true
			var area := 0.0
			var windowed := 0.0
			var blind := 0.0
			for batch: ArrayMesh in surface.meshes():
				var arrays := batch.surface_get_arrays(0)
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var styles: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
				for t in range(0, verts.size(), 3):
					if styles[t].y <= 0.0:
						continue
					var triangle := (verts[t + 1] - verts[t]).cross(verts[t + 2] - verts[t]).length() * 0.5
					area += triangle
					if styles[t].x == FacadeKit.M_COURT_GRID:
						windowed += triangle
					elif styles[t].x == FacadeKit.M_STONE:
						blind += triangle
			_expect(area > 0.0 and windowed > 0.65 * area and blind > 0.0,
					"exposed walls of the interior apartment block keep windows and party walls stay blind")
		else:
			mdm_found = true
			var district := HouseTypes.district_at(centre)
			var record := HouseTypes.wall_record(district, poly)
			var roles: String = record[0]
			_expect(roles.length() == poly.size(), "the MDM block has a baked role for each wall")
			if roles.is_empty():
				continue
			var hsh := absi(int(poly[0].x * 73.0 + poly[0].y * 31.0))
			var h := float(bld["h"])
			var type := mb._osm_house_type(bld, poly, h, centre, hsh, marks, roles, bool(record[1]))
			_expect(type == 5, "the 20.8 m apartment block uses the MDM shader row")
			var fronts := 0
			for i in poly.size():
				if HouseTypes.street_wall(int(roles[i])) and poly[i].distance_to(poly[(i + 1) % poly.size()]) >= 8.0:
					fronts += 1
			_expect(fronts > 0, "the MDM block has a street frontage")
	_expect(rear_found and mdm_found, "both pilot apartment footprints are present")
	mb.free()


func _district_examples() -> void:
	var front := HouseTypes.WallRole.STREET_FRONT
	var party := HouseTypes.WallRole.PARTY_WALL
	var yard := HouseTypes.WallRole.COURTYARD
	var a := Vector2.ZERO
	var b := Vector2(15, 0)
	var out := Vector2(0, -1)
	var poly := PackedVector2Array([a, b, Vector2(15, 8), Vector2(0, 8)])
	_expect(HouseTypes.edge_role(poly, "1343", (a + b) * 0.5, out) == front, "LoD2 wall matches nearby outline edge")
	_expect(HouseTypes.edge_role(poly, "1343", (a + b) * 0.5, -out) == 0, "opposite-facing LoD2 wall cannot steal a role")
	_expect(FacadeKit.district_wall_style(party, 1.1) == FacadeKit.M_STONE, "party wall stays blind")
	_expect(FacadeKit.district_wall_style(yard, 1.1) == FacadeKit.M_COURT_GRID, "courtyard windows have no shop band")
	_expect(FacadeKit.district_wall_style(front, 1.1) == 1.1, "street wall keeps its facade pattern")
	_expect(FacadeKit.district_wall_style(0, 0.5) == 0.5, "outside the pilot the legacy pattern stays")
	_expect(HouseTypes.service_type({"kind": "garage"}, "3434", 4.3, false) == HouseTypes.ServiceType.GARAGE, "tagged garage is typed")
	_expect(HouseTypes.service_type({"kind": "industrial"}, "3434", 6.0, false) == HouseTypes.ServiceType.WORKSHOP, "small industrial outline is a workshop")
	_expect(HouseTypes.service_type({"kind": "retail"}, "3434", 7.6, false) == HouseTypes.ServiceType.ANNEX, "low interior retail is an annex")
	_expect(HouseTypes.service_type({"kind": "apartments"}, "3434", 18.0, true) == HouseTypes.ServiceType.REAR_WING,
			"inner court plus zero frontages types a rear wing")
	_expect(HouseTypes.service_type({"kind": "yes"}, "3333", 4.3, false) == 0, "unknown stays unknown without yard evidence")
	_expect(HouseTypes.service_type({"kind": "garage"}, "", 4.3, false) == 0, "garage classification stays in the district")
	_closed_court()
	_awnings()
	_whole_windows()
	_boundary_run()


## The survey normal points away from the centre of a closed ring, into the building.
func _closed_court() -> void:
	var mb := MapBuilder.new()
	var plan := PackedVector2Array([Vector2(-8, -8), Vector2(24, -8), Vector2(24, 24), Vector2(-8, 24)])
	var court := PackedVector2Array([Vector2.ZERO, Vector2(16, 0), Vector2(16, 16), Vector2(0, 16)])
	var district := {"p": plan, "courts": [court]}
	var mesh := _lod2_wall_arrays()
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var baked := Vector2(b.y - a.y, a.x - b.x).normalized()
		_expect(HouseTypes.court_normal([court], a, b, baked) == -baked, "closed-ring wall points into court")
		_expect(HouseTypes.court_normal([court], a, b, -baked) == -baked, "court-facing normal stays court-facing")
		_append_lod2_wall(mesh, a, b, baked, 0.0, 18.0, HouseTypes.encode(1, 0.3))
	var painted := PackedByteArray()
	painted.resize(8)
	var faces := mb._district_lod2_faces(mesh[0], mesh[1], mesh[2], mesh[4], Vector3i(0, 24, 0),
			painted, plan, "3333", district)
	_expect(faces.size() == 8, "all four closed-court walls match the traced void")
	var styles: PackedVector2Array = mesh[4]
	mb._district_lod2_walls(mesh[0], styles, faces, 1)
	for style: Vector2 in styles:
		_expect(style.x == FacadeKit.M_COURT_GRID, "closed courtyard UV2 selects the lit window shader")
	mb.free()


## A garage or carport host in two merged runs, with their centres on opposite sides of the boundary.
## The matched wall takes the pilot's stone finish. Other walls keep the ordinary city's style.
func _boundary_run() -> void:
	var mb := MapBuilder.new()
	var outline := [-8, -8, 22, -8, 22, 8, -8, 8]
	var plan := HouseTypes._ring(outline)
	var boundary := PackedVector2Array([Vector2(-10, -20), Vector2(12, -20), Vector2(12, 20), Vector2(-10, 20)])
	var runs: Array[Vector3i] = [Vector3i(0, 24, 0)]
	var painted := PackedByteArray()
	painted.resize(8)
	var districts := HouseTypes._districts
	HouseTypes._districts = [{"p": boundary, "box": HouseTypes.outline_bounds(boundary),
			"courts": [], "walls": {HouseTypes.footprint_key(plan): ["4444", 0]}}]
	for kind in ["garage", "carport"]:
		mb.data = {"buildings": [{"kind": kind, "h": 6.0, "p": outline}]}
		var ordinary := HouseTypes.encode(HouseTypes.LOW_HOUSE, 0.3) if kind == "garage" else 0.3
		for outer_x: float in [22.0, 52.0]:
			var mesh := _lod2_wall_arrays()
			_append_lod2_wall(mesh, plan[0], Vector2(1, -8), Vector2.UP, 0.0, 6.0, 0.3)
			_append_lod2_wall(mesh, Vector2(2, 8), Vector2(18, 8), Vector2.DOWN, 0.0, 6.0, 0.3)
			_append_lod2_wall(mesh, Vector2(-5, 3), Vector2(0, 3), Vector2.UP, 0.0, 6.0, 0.3)
			_append_lod2_wall(mesh, Vector2(outer_x, -8), Vector2(outer_x, 8), Vector2.RIGHT, 0.0, 6.0, 0.3)
			var result: Array = mb._typed_lod2(mesh[0], mesh[1], mesh[2], mesh[4], runs, painted)
			_expect((result[2] as Dictionary).get(0, {}).has("pilot") == (outer_x == 22.0),
					"only a run centred in the pilot takes its roof rules")
			var styles: PackedVector2Array = result[1]
			for i in styles.size():
				var expected := FacadeKit.M_STONE if i < 6 else ordinary
				_expect(is_equal_approx(styles[i].x, expected), "%s changes only the eligible wall (vertex %d)" % [kind, i])
	var exposed := _lod2_wall_arrays()
	_append_lod2_wall(exposed, Vector2(0, -8), Vector2(10, -8), Vector2.UP, 0.0, 8.0, 0.3)
	var roles := "3444"
	var matches := mb._district_lod2_faces(exposed[0], exposed[1], exposed[2], exposed[4], Vector3i(0, 6, 0),
			painted, plan, roles, HouseTypes._districts[0])
	var styles: PackedVector2Array = exposed[4]
	mb._district_lod2_walls(exposed[0], styles, matches, HouseTypes.ServiceType.ANNEX)
	for style: Vector2 in styles:
		_expect(style.x == FacadeKit.M_COURT_GRID, "an exposed annex rear wall keeps the lit window grid")
	HouseTypes._districts = districts
	mb.free()


## No awning hangs lower than 2.10 m over the pavement (house_entrances.gd): a panel block's low ground floor gets none,
## an old house's shops keep some. Flat ground, every type, 200 walls each.
func _awnings() -> void:
	var with_cloth := {}
	for type in HouseTypes.ROWS:
		for i in 200:
			var style := HouseTypes.encode(type, (i + 0.5) / 200.0)
			var parts := HouseEntrances.wall(Vector2.ZERO, Vector2.RIGHT, 60.0, Vector2.DOWN, 0.0, Vector2(0.0, 1.0), style, 20.0,
					func(_x: float, _z: float) -> float: return 0.0)
			for at: int in (parts["pos"] as Array).size():
				if not HouseEntrances.CLOTHS.has(parts["col"][at]):
					continue
				with_cloth[type] = true
				_expect((parts["pos"][at] as Vector3).y >= HouseEntrances.AWNING_CLEAR, "type %d: an awning hangs at %.2f m" % [
						type, (parts["pos"][at] as Vector3).y])
	_expect(not with_cloth.has(8), "a panel block's low shops have awnings")
	_expect(not with_cloth.is_empty(), "no type has an awning at all")


## A house wall that bends a little between its two triangles keeps one row of windows (with two, the slanted edge cut
## them into wedges), and a car parked through a fence moves off it or its bay stays empty.
func _whole_windows() -> void:
	var mb: Node3D = MapBuilder.new()
	mb.data = {}
	var q: Array[Vector3] = [Vector3(0, 0, 0), Vector3(10.7, 0, 0.2), Vector3(10.7, 18, 0.6), Vector3(0, 18, -0.5)]
	var pos := PackedVector3Array([q[0], q[1], q[2], q[2], q[3], q[0]])
	var nrm := PackedVector3Array()
	for t in [0, 3]:
		var n := (pos[t + 1] - pos[t]).cross(pos[t + 2] - pos[t]).normalized()
		nrm.append_array([n, n, n])
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	for p in pos:
		uv.append(Vector2(p.x, p.y))
		uv2.append(Vector2(1.2026, 18.0))
		col.append(Color.BEIGE)
	uv = mb._fit_lod2_bays(null, pos, nrm, col, uv, uv2, PackedByteArray([0, 0]), Vector2i(0, 6), {}, Vector2.ZERO)
	_expect(is_equal_approx(uv[0].x, uv[5].x) and is_equal_approx(uv[2].x, uv[3].x), "a bent wall keeps one row of windows across its slanted edge")
	# A return too narrow for a window axis shows no slice of one (Wilcza: two shop fronts' edges on 1.7 m of wall).
	var code := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	var front := code.get_slice("float front = step(ax, ", 1).to_float()  # how far a shop's painted front goes, in axes
	_expect(front > 0.4 and front < 0.5, "the shader's shop front is found (%.2f of an axis)" % front)
	for bay: float in [2.2, 3.0, 4.2]:
		for length: float in [0.2, 0.8, bay * 0.64]:
			var fit := MapBuilder._bay_fit(471.3, length, bay)
			var from := fposmod(fit.x, bay)
			_expect(from > 0.04 and from + length * fit.y < bay * (0.5 - front) and fit.y > 0.0,
					"a %.1f m return with %.1f m axes stays blank" % [length, bay])
	_block_corner(mb)
	mb.free()
	for row: Array in [[3.0, 0.0], [1.9, -0.35], [-1.9, 0.35], [0.5, NAN]]:
		var fence := {Vector2i.ZERO: [PackedVector2Array([Vector2(-3, row[0]), Vector2(3, row[0])])]}
		var slide: float = MapBuilder._off_fence(fence, Vector2.ZERO, 0.0)
		_expect(is_nan(slide) if is_nan(row[1]) else absf(slide - float(row[1])) < 0.01, "a car %.1f m from a fence slides %.2f m, not %.2f" % [row[0], row[1], slide])
	var placed: Array = []
	var cells := {}
	for row: Array in [[0.0, false], [1.0, true], [2.4, false]]:
		var inside: bool = MapBuilder._on_other_car(placed, cells, Vector2(row[0], 0.0), 0.0)
		_expect(inside == bool(row[1]), "a car %.1f m beside another: inside it %s" % [row[0], inside])
		if not inside:
			placed.append(Transform3D(Basis.IDENTITY, Vector3(row[0], 0.0, 0.0)))
	# A neon word hangs over the door covers of its house on every type of wall, and under the first floor's windows
	# where the ground floor is high enough to leave a strip there.
	for type in range(1, 17):
		var style := HouseTypes.encode(type, 0.5)
		var storey := HouseTypes.facade_grid(style).x
		var foot: float = MapBuilder.sign_foot(storey, HouseEntrances.cover_top(style))
		_expect(foot > HouseEntrances.cover_top(style) and (storey < 3.7 or foot < storey), "type %d: the neon's foot is at %.2f m, its ground floor %.2f m high" % [type, foot, storey])
	# A bench across a car's side reaches into it with its end; the same bench along the side stays clear.
	for row: Array in [[0.0, true], [PI / 2.0, false]]:
		var posts := {Vector2i.ZERO: MapBuilder._bench_points(Vector2(1.5, 0.0), row[0])}
		_expect(MapBuilder._post_in_car(posts, Vector2.ZERO, 0.0) == bool(row[1]), "a bench 1.5 m from a car's middle, turned %.1f: in the car %s" % row)


## A modelled street block's walls counted their windows along the map's grid, so a corner cut through a window and
## it went on round it (F's picture, 2027-01-01). Each wall starts and ends between two windows.
func _block_corner(mb: Node3D) -> void:
	var at := Vector2(-2772.8, 1532.2)  # away from the map's middle, where a grid's phase is anything
	var corners: Array[Vector2] = [Vector2(0.0, 7.9), Vector2(0.0, 0.0), Vector2(11.3, 0.0)]
	var bytes := PackedByteArray()
	var ends: Array[Vector2] = []
	for w in 2:
		var a := corners[w]
		var b := corners[w + 1]
		for v: Vector3 in [Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(b.x, 15, b.y), Vector3(b.x, 15, b.y), Vector3(a.x, 15, a.y), Vector3(a.x, 0, a.y)]:
			for part: float in [v.x, v.y, v.z]:
				bytes.resize(bytes.size() + 2)
				bytes.encode_s16(bytes.size() - 2, roundi(part * 100.0))
		ends.append_array([a + at, b + at])
	var marks: Object = load("res://scripts/landmarks/fronts.gd").new()
	marks.map = mb
	for bay: float in [2.6, 3.0, 3.4]:
		var axes: Dictionary = marks._block_axes({"ox": at.x, "oz": at.y, "groups": [{"role": "facade", "n": 4}]}, bytes, 0, {}, bay)
		for t in 4:
			var axis: Array = axes.get(t, [])
			_expect(not axis.is_empty(), "a block's facade triangle %d has window axes" % t)
			for end in 2 if not axis.is_empty() else 0:
				var u: float = (axis[1] + ends[t / 2 * 2 + end].dot(axis[0]) * axis[2]) / bay
				_expect(absf(u - roundf(u)) < 0.18, "a block's wall ends in the pier between two windows, not %.2f along one" % fposmod(u, 1.0))


## Exercise the window-carrying faces on both UV directions and the cheap budget on each
## frontage. The eave fixture includes a gable tip and the drive-by clearance follows a slope.
func _house_relief() -> void:
	var eave := MapBuilder._relief_eave(PackedVector2Array([
		Vector2(0, 0), Vector2(21, 0), Vector2(21, 16),
		Vector2(0, 0), Vector2(21, 16), Vector2(0, 16),
		Vector2(0, 16), Vector2(10, 23), Vector2(21, 16),
	]))
	_expect(is_equal_approx(eave, 16.0), "relief eave follows the whole wall below a gable tip")
	var outwards := Vector3.BACK
	var terrain := func(x: float, z: float) -> float: return 0.015 * x + 0.02 * z
	var total := Vector4i.ZERO
	var sb := 0
	var old_balconies := 0
	var hoods := 0
	var pilasters := 0
	for type in range(1, 17):
		for site in range(16):
			var style := HouseTypes.encode(type, (site + 0.5) / 16.0)
			var window := HouseTypes.facade_grid(style)
			var row := HouseTypes.facade_row(style)
			var length := [6.1, 20.0, 37.6, 51.2][site % 4] as float
			var start := Vector2(3.1 * site, 0.0)
			var house_at := start + Vector2(length * 0.5, -3.0)
			var fit := MapBuilder._bay_fit(3.1 * site, length, window.z)
			var regular := HouseRelief.wall(start, Vector2.RIGHT, length, Vector2.DOWN, 0.0, fit, style,
					eave, Color.BEIGE, house_at, terrain, [], 0.12)
			var reversed := HouseRelief.wall(start + Vector2.RIGHT * length, Vector2.LEFT, length, Vector2.DOWN, 0.0,
					Vector2(fit.x + length * fit.y, -fit.y), style, eave, Color.BEIGE, house_at, terrain, [], 0.12)
			var mirrored := HouseRelief.wall(start + Vector2.RIGHT * length, Vector2.LEFT, length, Vector2.DOWN,
					0.0, fit, style, eave, Color.BEIGE, house_at, terrain, [], 0.12)
			var counts: Vector4i = regular["counts"]
			total += counts
			if type >= 6 and type <= 10:
				sb += counts.z
			else:
				old_balconies += counts.z
			_expect(counts == reversed["counts"], "opposite u directions keep the same layout")
			for parts: Dictionary in [regular, reversed, mirrored]:
				var pos: Array = parts["pos"]
				var nrm: Array = parts["nrm"]
				var uv: Array = parts["uv"]
				var uv2: Array = parts["uv2"]
				var built: Vector4i = parts["counts"]
				_expect(built.w <= maxi(48, floori(length * HouseRelief.TRIS_PER_METRE) + 10), "relief fits the local frontage triangle allowance")
				if type == 4 or type >= 11:
					_expect(built == Vector4i.ZERO, "type %d gets no relief" % type)
				_expect(built.w * 3 == pos.size() and pos.size() == nrm.size() and pos.size() == uv.size()
						and pos.size() == uv2.size(), "relief has complete per-vertex channels")
				for t in range(0, pos.size(), 3):
					var a: Vector3 = pos[t]
					var b: Vector3 = pos[t + 1]
					var c: Vector3 = pos[t + 2]
					var normal: Vector3 = nrm[t]
					var front_z := maxf(a.z, maxf(b.z, c.z))
					var is_hood := type <= 5 and is_equal_approx(front_z, 0.31)
					var is_pilaster := type <= 5 and is_equal_approx(front_z, 0.24)
					hoods += int(is_hood)
					pilasters += int(is_pilaster)
					if is_hood:
						var lintel := window.x + float(row[6]) + float(row[5]) + float(row[7])
						_expect(minf(a.y, minf(b.y, c.y)) > lintel, "hood is above the first-floor surround")
					_expect((c - a).cross(b - a).normalized().dot(normal) > 0.999, "relief draws clockwise for either u direction")
					var windowed := (uv2[t] as Vector2).x >= 1.0
					if windowed:
						_expect(normal.dot(outwards) > 0.999, "relief windows face the street for either u direction")
						if type <= 5:
							var new_width := absf((uv[t + 1] as Vector2).x - (uv[t + 2] as Vector2).x)
							new_width = maxf(new_width, absf((uv[t] as Vector2).x - (uv[t + 1] as Vector2).x))
							var width_axes := (maxf(a.x, maxf(b.x, c.x)) - minf(a.x, minf(b.x, c.x))) * fit.y / window.z
							_expect(absf(width_axes - roundf(width_axes)) < 0.001 and width_axes >= 1.999 and width_axes <= 3.001,
									"the projecting bay is two or three whole host axes wide")
							_expect(new_width < (width_axes - 0.65) * window.z,
									"the bay's windows have a different spacing from the wall's")
					for k in range(t, t + 3):
						var p: Vector3 = pos[k]
						_expect(p.y >= float(terrain.call(p.x, p.z)) + 2.9 and p.y <= eave, "relief clears the pavement and eave")
						if not windowed:
							_expect(uv[k] == Vector2(-1.0, -1.0) and uv2[k] == Vector2(0.5, -1.0), "returns keep solid dress UVs")
						if is_pilaster or windowed and type <= 5:
							var distance := p.x - start.x
							var u := fit.x + (length - distance if is_same(parts, mirrored) else distance) * fit.y
							var half := minf(float(row[4]), window.z * 0.45)
							_expect(absf(fposmod(u, window.z) - window.z * 0.5) > half + float(row[7]),
									"bay edge or pilaster meets plaster between windows and their surrounds")
							if windowed:
								_expect(absf(u / window.z - roundf(u / window.z)) < 0.001,
										"each bay edge is at the middle of a drawn pier")
								_expect((window.z * 0.5 - half - maxf(float(row[7]), 0.15)) / fit.y >= 0.20 - 0.001
										and window.z * 0.5 - half >= 0.72 + 0.01 - 0.001,
										"the bay has a 20 cm plaster margin and clears the painted unit")
	_expect(total.x > 0 and total.y > 0 and sb > 0 and old_balconies > 0, "fixtures cover bays, strips and both balcony styles")
	_expect(hoods > 0 and pilasters > 0, "fixtures exercise both hoods and pilasters")
	_relief_neon()
	print("house relief fixtures: %d bays, %d strips, %d balconies, %d triangles" % [total.x, total.y, total.z, total.w])


## One sign should only lift the pieces over its width. The belt and first-floor pieces
## alongside it can remain below the top edge of the sign.
func _relief_neon() -> void:
	var style := HouseTypes.encode(3, 0.15)
	var grid := HouseTypes.facade_grid(style)
	var fit := MapBuilder._bay_fit(7.0, 26.0, grid.z)
	var terrain := func(_x: float, _z: float) -> float: return 0.0
	var sign := Vector3(0.0, 7.0, 4.9)
	var parts := HouseRelief.wall(Vector2.ZERO, Vector2.RIGHT, 26.0, Vector2.DOWN, 0.0, fit, style, 17.0,
			Color.BEIGE, Vector2(11.0, 0.0), terrain, [sign])
	var pos: Array = parts["pos"]
	var beside := false
	for t in range(0, pos.size(), 3):
		var a: Vector3 = pos[t]
		var b: Vector3 = pos[t + 1]
		var c: Vector3 = pos[t + 2]
		var y := minf(a.y, minf(b.y, c.y))
		var left := minf(a.x, minf(b.x, c.x))
		var right := maxf(a.x, maxf(b.x, c.x))
		if left < sign.y - 0.001 and right > sign.x + 0.001:
			_expect(y >= sign.z + HouseRelief.NEON_GAP - 0.001, "relief over the sign clears its top")
		elif y < sign.z:
			beside = true
	_expect(beside, "a sign leaves adjacent first-floor relief at its ordinary height")


## A sloping, two-triangle survey wall keeps its area, floor coordinates and shared
## edge positions when a new facade cuts across the diagonal.
func _sections() -> void:
	var mb := MapBuilder.new()
	var f := MapBuilder.FacadeFront.new()
	f.a = Vector2(11.0, 4.0)
	f.dir = Vector2.RIGHT
	f.n = Vector2.DOWN
	f.length = 57.0
	f.top = 19.0
	f.street = true
	f.style = 0.48  # the shader's ordinary untyped wall
	f.paint = Color("#c0ae94")
	f.fit = MapBuilder._bay_fit(12.0, f.length, HouseTypes.bay_width(f.style))
	mb._plan_facade(f, PackedFloat32Array([16.0, 30.7]), Color.TRANSPARENT, false)
	_expect(f.sections.size() >= 3, "a long untyped facade is sectioned")
	var previous: FacadeSections.Section
	for section in f.sections:
		var grid := HouseTypes.facade_grid(section.style)
		var width := section.span.y - section.span.x
		_expect(width >= 10.99 and width <= 20.01, "section lengths fit the frontage")
		_expect(absf(section.fit.x / grid.z - roundf(section.fit.x / grid.z)) < 0.001 and
				absf(width * section.fit.y / grid.z - roundf(width * section.fit.y / grid.z)) < 0.001,
				"each section starts and ends between whole windows")
		if previous != null:
			_expect(FacadeSections.distinct(section.paint, previous.paint), "adjacent sections have visibly different plaster")
			_expect(not is_equal_approx(section.style, previous.style), "neighbours have a different window seed")
		previous = section
	var a := _wall_corner(Vector3(0.0, -0.4, 0.0), f.paint.darkened(0.12))
	var b := _wall_corner(Vector3(f.length, 0.0, 0.2), f.paint.darkened(0.12))
	var c := _wall_corner(Vector3(f.length, 16.0, 0.02), f.paint)
	var d := _wall_corner(Vector3(0.0, 19.0, 0.0), f.paint)
	var area := (b.pos - a.pos).cross(c.pos - a.pos).length() + (c.pos - a.pos).cross(d.pos - a.pos).length()
	var clipped := 0.0
	var floor_length := 0.0
	var diagonals: Array[Dictionary] = []
	for pair: Array in [[a, c, b], [a, d, c]]:
		var tris: Array[FacadeSections.WallVertex] = []
		tris.assign(pair)
		var pieces := FacadeSections.pieces(tris, f.sections, f.paint)
		var seam := {}
		for t in range(0, pieces.size(), 3):
			var pa: Vector3 = pieces[t][0]
			var pb: Vector3 = pieces[t + 1][0]
			var pc: Vector3 = pieces[t + 2][0]
			clipped += (pb - pa).cross(pc - pa).length()
			var floor_segment := FloorCheck.floor_segment(PackedVector3Array([pa, pb, pc]),
					PackedVector2Array([pieces[t][3], pieces[t + 1][3], pieces[t + 2][3]]), [0, 1, 2])
			if floor_segment.size() == 2:
				floor_length += floor_segment[0].distance_to(floor_segment[1])
			for i in range(t, t + 3):
				var p: Vector3 = pieces[i][0]
				_expect(is_equal_approx((pieces[i][3] as Vector2).y, p.y), "section clipping keeps the original ground line")
				if p.x > 0.01 and p.x < f.length - 0.01 and p.distance_to(a.pos.lerp(c.pos, p.x / f.length)) < 0.001:
					seam[p] = true
		diagonals.append(seam)
	_expect(absf(clipped - area) < 0.001 and diagonals[0] == diagonals[1] and not diagonals[0].is_empty(),
			"the two source triangles cover the same area and have identical intersections on the diagonal")
	_expect(absf(floor_length - f.length) < 0.01, "floor checker measures the continuous pavement line across the new pieces")

	f.sections.clear()
	mb._plan_facade(f, PackedFloat32Array(), Color.TRANSPARENT, true)
	_expect(f.sections.is_empty(), "keep_look frontages stay single")
	f.length = 91.0
	f.style = HouseTypes.encode(9, 0.53)
	f.house_at = Vector2(800, -350)
	f.fit = MapBuilder._bay_fit(18.0, f.length, HouseTypes.bay_width(f.style))
	mb._plan_facade(f, PackedFloat32Array(), Color.TRANSPARENT, false)
	var palette := {}
	var last := Color.TRANSPARENT
	for section in f.sections:
		palette[section.paint] = true
		_expect(is_equal_approx(section.style, f.style) and is_equal_approx(section.fit.x, f.fit.x + section.span.x * f.fit.y)
				and is_equal_approx(section.fit.y, f.fit.y), "a post-war block retains its stair axes across paint fields")
		_expect(last.a == 0.0 or absf(section.paint.v - last.v) >= 0.14 * maxf(section.paint.v, last.v),
				"adjacent panel paint fields differ in value by at least 14 percent")
		last = section.paint
	_expect(palette.size() >= 2 and palette.size() <= 3, "one muted panel palette serves the whole block")
	f.sections.clear()
	f.length = 17.0
	f.fit = MapBuilder._bay_fit(18.0, f.length, HouseTypes.bay_width(f.style))
	mb._plan_facade(f, PackedFloat32Array(), Color.TRANSPARENT, false)
	_expect(f.sections.size() >= 2, "a shorter panel block can still have more than one stair section")
	f.sections.clear()
	f.style = HouseTypes.encode(3, 0.15)
	mb._plan_facade(f, PackedFloat32Array(), Color.TRANSPARENT, false)
	_expect(f.sections.is_empty(), "a short ordinary street wall remains single")
	_wide_balcony_fixture()
	var original := Color("#a38571")
	var style := HouseTypes.encode(3, 0.15)
	var anchor := FacadeSections.paint_for(style, original, true, 0, 0.4, Color.TRANSPARENT)
	var ink := FacadeSections.paint_for(style, original, true, 1, 0.4, anchor)
	_expect(anchor == original and absf(ink.h - original.h) <= 0.056 and absf(ink.v - original.v) <= original.v * 0.12001,
			"one section keeps the mapped plaster and the other stays within the hue and value allowance")
	var grid := HouseTypes.facade_grid(style)
	var length := 43.0
	var fit := MapBuilder._bay_fit(7.0, length, grid.z)
	var cuts := FacadeSections.boundaries(length, fit, style, Vector2.ZERO, PackedFloat32Array(), [Vector2(12.0, 19.0)])
	_expect(cuts.size() > 2, "a shop can move the cut without preventing sections")
	for j in range(1, cuts.size() - 1):
		var axis := (fit.x + fit.y * cuts[j]) / grid.z
		_expect((cuts[j] <= 12.0 or cuts[j] >= 19.0) and absf(axis - roundf(axis)) < 0.001,
				"kept awnings lie inside one section and cut lines stay on their nearest clear piers")
	_section_shop_band()
	_section_cornices(original)
	_bent_sections(mb, original)
	var ground := func(_x: float, _z: float) -> float: return 0.0
	var plain := HouseRelief.wall(Vector2.ZERO, Vector2.RIGHT, f.length, Vector2.DOWN, 0.0,
			MapBuilder._bay_fit(7.0, f.length, HouseTypes.bay_width(0.48)), 0.48, 10.0, original, Vector2.ZERO, ground, [])
	_expect(not (plain["pos"] as Array).is_empty(), "untyped ordinary walls receive first-floor relief")
	var light := Color("#dad4c7")
	var joint := HouseRelief.joint(Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, 2.9, 12.0, 0.0, original, light)
	var pipe: Array = joint["pos"]
	_expect(pipe.size() == 18 and is_equal_approx((pipe[0] as Vector3).z, 0.08)
			and is_equal_approx(absf((pipe[1] as Vector3).x - (pipe[0] as Vector3).x), 0.10)
			and is_equal_approx((joint["col"][0] as Color).v, light.v * 0.75),
			"the pipe is 10 cm wide, 8 cm proud and shaded from the lighter plaster")
	for pos: Vector3 in pipe:
		_expect(pos.y >= 2.9 - 0.001 and pos.y <= 12.0, "boundary trim stays between pavement clearance and eave")

	mb.free()


## Match the slab to window centers including the frame, and check the rail and
## leaf mesh in the same real-metre coordinates as a surveyed wall.
func _wide_balcony_fixture() -> void:
	var f := HouseRelief.Front.new()
	f.style = HouseTypes.encode(1, 0.35)
	f.row = HouseTypes.facade_row(f.style)
	f.grid = HouseTypes.facade_grid(f.style)
	f.pitch = f.grid.z
	f.window_half = HouseRelief.opening_half(f.pitch, f.row)
	f.length = f.pitch * 7.0
	f.fit = Vector2(0.0, 1.0)
	f.foot = HouseRelief.CLEARANCE
	var span := HouseRelief._historic_stack(f, Vector2i(0, 7))
	var frame: float = f.row[7]
	var center := (span.x + span.y) * 0.5
	var left := center - f.pitch * 0.5
	var right := center + f.pitch * 0.5
	_expect(absf(center / f.pitch - roundf(center / f.pitch)) < 0.001 and
			absf(left - f.window_half - frame - span.x - 0.35) < 0.001 and
			absf(span.y - right - f.window_half - frame - 0.35) < 0.001,
			"double slabs contain two whole windows with 35 cm of clearance on each side")
	var single := HouseRelief.balcony_span(f.axis(3.5), f.pitch, f.window_half + frame, 1)
	_expect(is_equal_approx(single.x + single.y, 2.0 * f.axis(3.5)) and single.y - single.x >= 1.7 and single.y - single.x <= 2.0,
			"single slabs are centered on the window, within the requested width")
	_expect(HouseRelief.balcony_span(2.8, 1.4, 0.65, 2) == Vector2.ZERO,
			"a double slab is rejected when it would cut the next window")
	var leaves := PackedFloat32Array([left, right])
	var balcony := HouseRelief.measured_balcony(Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, span, 4.0, 2.9,
			leaves, f.window_half, 4.55, Color.BEIGE, 0.8)
	var solid := HouseRelief.measured_balcony(Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, span, 4.0, 2.9,
			leaves, f.window_half, 4.55, Color.BEIGE, 0.2)
	var bars := Vector2i.ZERO
	var lower_rails := 0
	var panes := 0
	var pos: Array = balcony["pos"]
	for t in range(0, pos.size(), 3):
		var a: Vector3 = pos[t]
		var b: Vector3 = pos[t + 1]
		var c: Vector3 = pos[t + 2]
		var n: Vector3 = balcony["nrm"][t]
		var height := maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y))
		var bottom := minf(a.y, minf(b.y, c.y))
		if balcony["col"][t] == HouseRelief.RAIL:
			if absf(n.x) > 0.99 and height > 0.6:
				var side_width := maxf(a.z, maxf(b.z, c.z)) - minf(a.z, minf(b.z, c.z))
				_expect(side_width >= 0.05, "side bars have physical width")
				if n.x < 0.0:
					bars.x += 1
				else:
					bars.y += 1
			elif absf(height - 0.05) < 0.001 and absf(bottom - 4.02) < 0.001:
				lower_rails += 1
		if balcony["col"][t] == HouseRelief.LEAF_GLASS:
			panes += 1
			_expect(absf(a.z - 0.32) < 0.001 and absf(bottom - 4.0) < 0.001 and absf(height - 0.55) < 0.001,
					"glazed door leaves sit just in front of the wall and end at the sill")
	_expect(bars == Vector2i(4, 4) and lower_rails == 6, "each return has two bars and all three sides have a bottom rail")
	_expect(panes == 4 and solid["pos"].size() < pos.size(), "each opening has a glazed leaf and parapets save triangles")
	var capped := 0
	for k in solid["pos"].size():
		var p: Vector3 = solid["pos"][k]
		var tint: Color = solid["col"][k]
		if tint == HouseRelief.RAIL:
			_expect(p.y < 4.55, "the glazed leaves extend above the parapet and its handrail")
		if is_equal_approx(p.z, 1.32) and is_equal_approx(tint.v, minf(Color.BEIGE.v * 1.12, 1.0)) and p.y > 4.0:
			capped += 1
	_expect(capped > 0, "the parapet faces are lighter plaster")


## Two measured planes can be a single long street front, while a short return
## at a real corner keeps its own axes.
func _bent_sections(mb: Node3D, paint: Color) -> void:
	var fronts: Array[MapBuilder.FacadeFront] = []
	var start := Vector2.ZERO
	for dir: Vector2 in [Vector2.RIGHT, Vector2.RIGHT.rotated(0.12), Vector2.DOWN]:
		var front := MapBuilder.FacadeFront.new()
		front.a = start
		front.dir = dir
		front.n = Vector2(-dir.y, dir.x)
		front.length = 13.0
		front.style = 0.41
		front.paint = paint
		front.eave = 15.0
		front.fit = MapBuilder._bay_fit(7.0, front.length, HouseTypes.bay_width(front.style))
		fronts.append(front)
		start += dir * front.length
	mb._bent_facade_sections(fronts)
	_expect(fronts[0].sections.size() == 1 and fronts[1].sections.size() == 1 and fronts[2].sections.is_empty(),
			"shallow bends split a 26 m frontage and leave a true corner to the short return")
	if not fronts[0].sections.is_empty() and not fronts[1].sections.is_empty():
		_expect(FacadeSections.distinct(fronts[0].sections[0].paint, fronts[1].sections[0].paint),
				"two sections meeting at a shallow bend change plaster family")


## The retained ground-floor band uses its original paint and window coordinates.
## The horizontal clip and the seams above still cover the original face exactly.
func _section_shop_band() -> void:
	var paint := Color("#c4aa93")
	var first := FacadeSections.full(10.0, Vector2(13.0, 1.0), 1.2, Color.BEIGE)
	var second := FacadeSections.Section.new(Vector2(10.0, 20.0), Vector2(20.0, 1.0), 1.4, Color.ROSY_BROWN)
	var a := _wall_corner(Vector3.ZERO, paint.darkened(0.12))
	var b := _wall_corner(Vector3(20.0, 0.0, 0.0), paint.darkened(0.12))
	var c := _wall_corner(Vector3(20.0, 10.0, 0.0), paint)
	var pieces := FacadeSections.pieces([a, c, b], [first, second], paint, 3.2)
	var area := 0.0
	var ground_seams := 0
	for t in range(0, pieces.size(), 3):
		var p: Vector3 = pieces[t][0]
		var q: Vector3 = pieces[t + 1][0]
		var r: Vector3 = pieces[t + 2][0]
		area += (q - p).cross(r - p).length() * 0.5
		for j in range(t, t + 3):
			var at: Vector3 = pieces[j][0]
			if at.is_equal_approx(Vector3(10.0, 3.2, 0.0)):
				ground_seams += 1
			if at.y < 3.199:
				_expect(is_equal_approx((pieces[j][3] as Vector2).x, at.x) and is_equal_approx((pieces[j][4] as Vector2).x, 0.48),
						"the kept shop vertices retain their original UVs")
	_expect(absf(area - 100.0) < 0.001 and ground_seams >= 4, "the shop band covers the original wall and meets both seams")


func _section_cornices(paint: Color) -> void:
	var eave_wall := MapBuilder.FacadeFront.new()
	eave_wall.a = Vector2.ZERO
	eave_wall.dir = Vector2.RIGHT
	eave_wall.n = Vector2.DOWN
	eave_wall.eave = 15.0
	eave_wall.length = 12.0
	var edge := PackedVector3Array([Vector3(2.0, 15.0, 0.0), Vector3(9.0, 15.0, 0.0), Vector3(9.0, 15.5, 0.0)])
	var inset := PackedVector3Array([Vector3(2.0, 15.0, -2.0), Vector3(9.0, 15.0, -2.0), Vector3(9.0, 15.5, -2.0)])
	_expect(not MapBuilder._free_eave(eave_wall, edge) and MapBuilder._free_eave(eave_wall, inset),
			"a roof parapet keeps its eave clear but roof detail set back from it allows a cornice")
	for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		for stone: bool in [false, true]:
			var trim := HouseRelief.section_cornice(Vector2.ZERO, dir, Vector2.DOWN, 12.0, 15.0, 0.0, paint, stone)
			var pos: Array = trim["pos"]
			var bottom := INF
			var top := -INF
			var near_end := INF
			var far_end := -INF
			for t in range(0, pos.size(), 3):
				for j in range(t, t + 3):
					var p: Vector3 = pos[j]
					bottom = minf(bottom, p.y)
					top = maxf(top, p.y)
					near_end = minf(near_end, p.x * dir.x)
					far_end = maxf(far_end, p.x * dir.x)
				var a: Vector3 = pos[t]
				var b: Vector3 = pos[t + 1]
				var c: Vector3 = pos[t + 2]
				_expect((c - a).cross(b - a).dot(trim["nrm"][t]) > 0.0, "cornice winding matches the outward normals")
			_expect(pos.size() == 18 and absf(top - 14.96) < 0.001 and absf(top - bottom - (0.45 if stone else 0.25)) < 0.001,
					"both cornice heights use the same eave and six triangles")
			_expect(is_zero_approx(near_end) and is_equal_approx(far_end, eave_wall.length),
					"the cornice meets both section ends")


func _wall_corner(p: Vector3, c: Color) -> FacadeSections.WallVertex:
	return FacadeSections.WallVertex.new(p, Vector3.BACK, Vector2(p.x, p.y), Vector2(0.48, 19.0), c, p.x)


func _lod2_wall_arrays() -> Array:
	return [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array()]


func _append_lod2_wall(mesh: Array, a: Vector2, b: Vector2, normal: Vector2, base: float, h: float, style: float) -> void:
	var tangent := Vector2(-normal.y, normal.x)
	for p: Vector3 in [Vector3(a.x, base, a.y), Vector3(b.x, base, b.y), Vector3(a.x, base + h, a.y),
			Vector3(b.x, base, b.y), Vector3(b.x, base + h, b.y), Vector3(a.x, base + h, a.y)]:
		mesh[0].append(p)
		mesh[1].append(Vector3(normal.x, 0, normal.y))
		mesh[2].append(Color.BEIGE)
		mesh[3].append(Vector2(Vector2(p.x, p.z).dot(tangent), p.y - base))
		mesh[4].append(Vector2(style, h))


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
