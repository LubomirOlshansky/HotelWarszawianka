extends SceneTree
## House types (scripts/house_types.gd, game/data/house_types.json, docs/design/house-types.md):
## the JSON is sound (every zone a polygon inside the map, every mix names known types with
## positive weights, every palette colour parses and is not loud), the rules hold on made-up
## houses (tall floors read pre-war, low floors post-war, an office stays an office, a tall
## square post-war block is a point block, a grey OSM tag gives way and a coloured one stays),
## and the photo fronts (game/data/photo_fronts.json, drawn from F's photos) score at least
## MIN_CLASSIC (share of "classic" fronts landing in a pre-war type) and MIN_MODERN (share of
## "fins" and "ribbon" fronts landing in a post-war or office type), each on its own so always
## answering one family cannot pass. Prints an estimate of the typed houses per zone by the OSM
## rule (the game's own count is the build's `house types:` line).
##   godot --headless --path game --script res://tools/check_house_types.gd

const MapBuilder := preload("res://scripts/map_builder.gd")
const FacadeKit := preload("res://scripts/facade_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Neon := preload("res://scripts/neon_signs.gd")
const Storefronts := preload("res://scripts/storefronts.gd")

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
		_expect(str(t.get("family", "")) in ["prewar", "postwar", "office"], "type %s has a family" % key)
		for c in t.get("walls", []):
			var col := Color.from_string(str(c), Color(0, 0, 0, 0))
			_expect(col.a > 0.0, "type %s colour %s parses" % [key, c])
			_expect(col.s <= MAX_SATURATION, "type %s colour %s is not loud (s %.2f)" % [key, c, col.s])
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
		for k in mix:
			_expect(types.has(str(k)) and float(mix[k]) > 0.0, "zone %s mixes known type %s" % [id, k])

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
	for t in [1, 4, 8, 15]:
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
				_expect(rows.size() == 16 and rows[int(key)] == row,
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
		_photo_score(map, types)
		_keep_looks(map)
		_census(map)
		_wall_roles(map)
		_pilot_facades(map, types)
	_overlap_examples()
	_district_examples()
	if failed == 0:
		print("check_house_types: OK")
	quit(1 if failed > 0 else 0)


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
	mb.free()


## One made-up LoD2 run (a 6 m wall square round `at`, `h` tall, colour `c`, seed 0.3) through
## MapBuilder._typed_lod2: [its first wall colour, its UV2.x].
func _typed_run(mb: Node3D, at: Vector2, h: float, c: Color) -> Array:
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv2 := PackedVector2Array()
	var corners := [Vector2(-3, -3), Vector2(3, -3), Vector2(3, 3), Vector2(-3, 3)]
	for i in 4:
		var a: Vector2 = at + corners[i]
		var b: Vector2 = at + corners[(i + 1) % 4]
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
	var out: Array = mb._typed_lod2(pos, nrm, col, PackedVector2Array(), uv2, runs, painted)
	return [(out[0] as PackedColorArray)[0], (out[1] as PackedVector2Array)[0].x]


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
## by the city, then feed the measured MDM front through the LoD2 wall path with its own UVs.
func _pilot_facades(map: Dictionary, types: Dictionary) -> void:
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
			var type := mb._osm_house_type(bld, poly, h, centre, hsh, roles, bool(record[1]))
			_expect(type == 5, "the 20.8 m apartment block uses the MDM shader row")
			var row: Array = types["5"]["facade"]
			var seed := fposmod(hsh * 0.6180339887, 1.0)
			var run := 0.0
			var fronts := 0
			for i in poly.size():
				var a := poly[i]
				var b := poly[(i + 1) % poly.size()]
				var length := a.distance_to(b)
				if length < 0.05:
					continue
				if HouseTypes.street_wall(int(roles[i])) and length >= 8.0:
					fronts += 1
					_balcony_grid(surface, a, b, h, -0.4, h, run, seed, row)
					_lod2_balcony_grid(mb, a, b, h, _plan_normal(a, b), poly, roles, district, row)
				run += length
			_expect(fronts > 0, "the MDM block has a frontage wide enough for a balcony stack")
	_expect(rear_found and mdm_found, "both pilot apartment footprints are present")
	mb.free()


func _plan_normal(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(b.y - a.y, a.x - b.x).normalized()


func _lod2_balcony_grid(mb: Node3D, a: Vector2, b: Vector2, h: float, outward: Vector2,
		plan: PackedVector2Array, roles: String, district: Dictionary, row: Array) -> void:
	var mesh := _lod2_wall_arrays()
	var seed := 0.41
	var ground := 4.0
	_append_lod2_wall(mesh, a, b, outward, ground, h, HouseTypes.encode(5, seed))
	var matches: Dictionary = mb._district_lod2_faces(mesh[0], mesh[1], mesh[2], mesh[4],
			Vector3i(0, 6, 0), PackedByteArray([0, 0]), plan, roles, district)
	var surface := Chunked.new()
	mb._district_lod2_walls(surface, mesh[0], mesh[2], mesh[3], mesh[4], matches, 5)
	var tangent := Vector2(-outward.y, outward.x)
	_balcony_grid(surface, a, b, ground + h, ground, h, a.dot(tangent), seed, row)


## Read the slab tops back from the emitted triangles. Check their floor and bay against the
## shader formula using the original wall's UV origin, including the OSM perimeter offset.
func _balcony_grid(surface: RefCounted, a: Vector2, b: Vector2, top: float, base: float,
		uv_height: float, u0: float, seed: float, row: Array) -> void:
	var g := float(row[0]) + 0.4 * (fposmod(seed * 7.13, 1.0) - 0.5)
	var floor_h := float(row[1]) * (1.0 + 0.08 * (fposmod(seed * 3.31, 1.0) - 0.5))
	var bay := float(row[2]) * (1.0 + 0.16 * (fposmod(seed * 5.71, 1.0) - 0.5))
	var along := (b - a).normalized()
	var outward := _plan_normal(a, b)
	var floors := {}
	for batch: ArrayMesh in surface.meshes():
		var arrays := batch.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for t in range(0, verts.size(), 3):
			var y := verts[t].y
			if normals[t].y < 0.99 or y > top - 1.0:
				continue
			var mid := (verts[t] + verts[t + 1] + verts[t + 2]) / 3.0
			var p := Vector2(mid.x, mid.z) - a
			if p.dot(outward) < 0.15 or p.dot(outward) > 0.65 or p.dot(along) < 0.0 or p.dot(along) > a.distance_to(b):
				continue
			var lo := INF
			var hi := -INF
			for k in range(t, t + 3):
				var u := (Vector2(verts[k].x, verts[k].z) - a).dot(along)
				lo = minf(lo, u)
				hi = maxf(hi, u)
			if absf(hi - lo - 2.9) > 0.01:
				continue
			var shader_y := (y - base) * uv_height / (top - base)
			var floor_index := (shader_y - g) / floor_h
			var axis := (u0 + (hi + lo) * 0.5) / bay
			_expect(floor_index >= -0.001 and absf(floor_index - roundf(floor_index)) < 0.001,
					"balcony slab is on an upper shader floor line")
			_expect(absf(fposmod(axis, 1.0) - 0.5) < 0.001, "balcony slab is centred on a shader bay")
			floors[roundi(floor_index)] = true
	# A wall too short for the one-and-a-half-bay end margins carries no stack at all; any stack it
	# does carry starts above the shop floor and runs up three or more storeys.
	_expect(floors.is_empty() or (floors.has(0) and floors.size() >= 3),
			"the MDM balcony stack starts above the ground shop floor")


func _district_examples() -> void:
	var front := HouseTypes.WallRole.STREET_FRONT
	var party := HouseTypes.WallRole.PARTY_WALL
	var yard := HouseTypes.WallRole.COURTYARD
	var corner := HouseTypes.WallRole.CORNER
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
	var wall_end := Vector2(18, 0)  # long enough for a stack and a loggia 1.5 bays from either end
	for role in [front, corner, yard, party]:
		for type in [1, 3]:
			var surface := Chunked.new()
			FacadeKit.new().district_wall(surface, a, wall_end, out, 0.0, 22.0, Color.BEIGE, role, type,
					Rect2(0, 0, 18, 22), HouseTypes.encode(type, 0.3))
			var count: int = surface.vertex_count / 3
			if HouseTypes.street_wall(role):
				_expect(count >= 150 and count <= 400, "street or corner wall emits 150–400 triangles, got %d" % count)
				# The cornice stops a bay short; stacks keep relief_end_bays (tools/check_house_relief.py).
				var bay := HouseTypes.facade_grid(HouseTypes.encode(type, 0.3)).z
				for batch: ArrayMesh in surface.meshes():
					for v: Vector3 in batch.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
						_expect(v.x >= bay - 0.001 and v.x <= wall_end.x - bay + 0.001,
								"every relief vertex clears both corners by a shader bay")
			elif role == yard:
				_expect(count > 0 and count <= 24, "courtyard emits only a stair strip (%d triangles)" % count)
			else:
				_expect(count == 0, "party wall emits no facade relief")
	_closed_court()
	_boundary_run()
	_occupied_bays()
	_free_span()


## Relief stops where a neighbouring house touches the wall, as it does at a corner.
func _free_span() -> void:
	var a := Vector2.ZERO
	var b := Vector2(20, 0)
	var out := Vector2.UP
	var open := HouseTypes.free_span([], a, b, out)
	_expect(is_equal_approx(open.x, 0.0) and is_equal_approx(open.y, 1.0), "an open wall is free end to end")
	var next := PackedVector2Array([Vector2(14, 0), Vector2(30, 0), Vector2(30, -4), Vector2(14, -4)])
	var span := HouseTypes.free_span([next], a, b, out)
	_expect(is_equal_approx(span.x, 0.0) and span.y > 0.6 and span.y < 0.72,
			"a neighbour on the east end cuts the free stretch short of it (%s)" % [span])
	var all := PackedVector2Array([Vector2(-2, 0), Vector2(22, 0), Vector2(22, -4), Vector2(-2, -4)])
	var shut := HouseTypes.free_span([all], a, b, out)
	_expect(shut.y - shut.x < 0.01, "a wall with a neighbour along all of it has no free stretch")


func _occupied_bays() -> void:
	var mb := MapBuilder.new()
	var style := HouseTypes.encode(1, 0.3)
	var wall := [Vector2.ZERO, Vector2(20, 0), Vector2.UP, 0.0, 25.0, Color.BEIGE,
			HouseTypes.WallRole.STREET_FRONT, 1, Rect2(0, 0, 20, 25), style]
	var hotel := Neon.place("HOTEL", Vector3(10, 2.7, 0), Vector3.FORWARD)
	var occupied: Array[AABB] = [FacadeKit.wall_sign_bounds(hotel)]
	mb._out = mb
	mb._build_district_facades([wall], [])
	var relief := mb.get_node_or_null("DistrictRelief")
	_expect(relief != null and relief is MeshInstance3D and relief.get_child_count() == 0,
			"relief is one merged mesh, not a node per part")
	_expect(relief != null and (relief.get_meta(&"relief_parts") as Array).size() == 2,
			"an open wall takes a balcony stack and cornice")
	if relief != null:
		var storefronts := Storefronts.new()
		storefronts._wall_occupants[Vector2i(0, -1)] = occupied
		storefronts._clear_relief_bays(mb, Vector2i.ZERO)
		_expect((relief.get_meta(&"relief_parts") as Array).size() == 1,
				"a sign resolved by an adjacent storefront sector clears its bay")
		storefronts.free()
		relief.free()
	mb._build_district_facades([wall], occupied)
	relief = mb.get_node_or_null("DistrictRelief")
	_expect(relief != null and (relief.get_meta(&"relief_parts") as Array).size() == 1,
			"the baked HOTEL sign reserves its whole bay")
	mb.free()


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
	var surface := Chunked.new()
	var styles: PackedVector2Array = mesh[4]
	mb._district_lod2_walls(surface, mesh[0], mesh[2], mesh[3], styles, faces, 1)
	for style: Vector2 in styles:
		_expect(style.x == FacadeKit.M_COURT_GRID, "closed courtyard UV2 selects the lit window shader")
	_expect(surface.vertex_count > 0, "closed courtyard emits its staircase strips")
	for batch: ArrayMesh in surface.meshes():
		for v: Vector3 in batch.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			_expect(Vector2(v.x, v.z).clamp(Vector2.ONE * 0.02, Vector2.ONE * 15.98).is_equal_approx(
					Vector2(v.x, v.z)), "stair strip projects into the closed court")
	mb.free()


## One garage host in two merged runs, with their centres on opposite sides of the boundary.
## The matched wall wholly inside the pilot takes the garage's stone finish in both runs.
func _boundary_run() -> void:
	var mb := MapBuilder.new()
	var outline := [-8, -8, 22, -8, 22, 8, -8, 8]
	var plan := HouseTypes._ring(outline)
	var boundary := PackedVector2Array([Vector2(-10, -20), Vector2(12, -20), Vector2(12, 20), Vector2(-10, 20)])
	mb.data = {"buildings": [{"kind": "garage", "h": 6.0, "p": outline}]}
	var runs: Array[Vector3i] = [Vector3i(0, 24, 0)]
	var painted := PackedByteArray()
	painted.resize(8)
	var districts := HouseTypes._districts
	HouseTypes._districts = [{"p": boundary, "box": HouseTypes.outline_bounds(boundary),
			"courts": [], "walls": {HouseTypes.footprint_key(plan): ["4444", 0]}}]
	for outer_x: float in [22.0, 52.0]:
		var mesh := _lod2_wall_arrays()
		_append_lod2_wall(mesh, plan[0], Vector2(1, -8), Vector2.UP, 0.0, 6.0, 0.3)
		_append_lod2_wall(mesh, Vector2(2, 8), Vector2(18, 8), Vector2.DOWN, 0.0, 6.0, 0.3)
		_append_lod2_wall(mesh, Vector2(-5, 3), Vector2(0, 3), Vector2.UP, 0.0, 6.0, 0.3)
		_append_lod2_wall(mesh, Vector2(outer_x, -8), Vector2(outer_x, 8), Vector2.RIGHT, 0.0, 6.0, 0.3)
		var result: Array = mb._typed_lod2(mesh[0], mesh[1], mesh[2], mesh[3], mesh[4], runs, painted)
		var styles: PackedVector2Array = result[1]
		for i in styles.size():
			var expected := FacadeKit.M_STONE if i < 6 else 0.3
			_expect(is_equal_approx(styles[i].x, expected), "merged run changes only the eligible wall (vertex %d)" % i)
	var exposed := _lod2_wall_arrays()
	_append_lod2_wall(exposed, Vector2(0, -8), Vector2(10, -8), Vector2.UP, 0.0, 8.0, 0.3)
	var roles := "3444"
	var matches := mb._district_lod2_faces(exposed[0], exposed[1], exposed[2], exposed[4], Vector3i(0, 6, 0),
			painted, plan, roles, HouseTypes._districts[0])
	var styles: PackedVector2Array = exposed[4]
	mb._district_lod2_walls(null, exposed[0], exposed[2], exposed[3], styles, matches, HouseTypes.ServiceType.ANNEX)
	for style: Vector2 in styles:
		_expect(style.x == FacadeKit.M_COURT_GRID, "an exposed annex rear wall keeps the lit window grid")
	HouseTypes._districts = districts
	mb.free()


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
