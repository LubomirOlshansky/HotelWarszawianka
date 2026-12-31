extends SceneTree
## Rank entrances against the rendered city's pavement. CI exercises only controlled fixtures.
##   godot --headless --path game --script res://tools/check_entrances.gd --quit-after 60000 -- --nosave --report=DIR
##   godot --headless --path game --script res://tools/check_entrances.gd --quit-after 60000 -- --nosave --gate
##   godot --headless --path game --script res://tools/check_entrances.gd --quit-after 60000 -- --nosave --without=km_
## --without=km_ keeps the corrected cinema entrance and rebuilds nearby sectors without those floors.

## --dump=FILE writes every measured opening (id, class, buried, floating, width, x, z), --stand-all raises every hand-built
## site first: tools/pick_stand_sites.py compares the two lists.
const Probe := preload("res://tools/entrance_probe.gd")
const Builder := preload("res://scripts/map_builder.gd")
const Marks := preload("res://scripts/landmarks.gd")
const Kit := preload("res://scripts/facade_kit.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const Muranow := preload("res://scripts/landmarks/muranow.gd")
const FrontKit := preload("res://scripts/front_kit.gd")
const Catalogue := preload("res://scripts/chain_catalogue.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")
const Graph := preload("res://scripts/lane_graph.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const MAP := "res://map/centrum.json"
const INDEX := "res://map/index.json"
const PREBUILT_INDEX := "res://map/index.res"
const TERRAIN := "res://map/terrain.json"
const SECTORS := "res://map/sectors/"
const ROAD_REACH := 32.0
const LIMITS: Array[String] = [
	"Plain LoD2/OSM walls and shader-only doors or shop glass have no individual opening geometry.",
	"Untagged opaque/custom or irregular openings, interiors, temporary places and live sign-only storefronts need manual inspection.",
	"Mesh-derived glazing needs a recognizable ground-floor pane or gateway. Landmark floor bands without an authored height are estimates.",
	"Sign-only chain rows need matching host geometry. Kebab delivery rings and removed stands are excluded.",
	"Pavement comes from the ground batch, mapped deck tops and horizontal treads in flight footprints. Unmapped platforms may be missed.",
	"Half-basements and split levels are inferred from a drawn landing and a separately mapped street level. Layouts and ranks are leads for visual review.",
]

class FacadeRecorder extends MeshProbe.Recorder:
	var colors := PackedColorArray()
	var _color := Color.WHITE

	func set_color(color: Color) -> void:
		_color = color

	func add_vertex(p: Vector3) -> void:
		super.add_vertex(p)
		colors.append(_color)


var _map: Builder
var _graph: Graph
var _entries: Array[Dictionary] = []
var _facades: Array[Dictionary] = []
var _probe := Probe.new()
var _strips: Dictionary[String, Array] = {}
var _facade_points: Dictionary[String, Array] = {}
var _sectors: Dictionary[Vector2i, bool] = {}
var _flight_cells: Dictionary[Vector2i, Array] = {}
var _street: Dictionary[String, String] = {}
var _hosts: Dictionary[int, bool] = {}
var _address_cells: Dictionary[Vector2i, Array] = {}
var _openings: Dictionary[Vector4i, bool] = {}
var _counts := {"map_buildings": 0, "mapped_houses_skipped": 0, "landmark_sites_without_openings": 0,
		"street_front_houses_without_openings": 0, "chain_rows_skipped": 0, "kebab_stands_skipped": 0}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if "--gate" in args or "--selftest" in args:
		quit(0 if _selftest() else 1)
	else:
		quit(_scan(args))


## Run headless against the prebuilt city, or reconstruct the Kino negative case in memory only.
func _scan(args: PackedStringArray) -> int:
	var report := ""
	var dump := ""
	var without := ""
	for arg in args:
		if arg.begins_with("--report="):
			report = arg.trim_prefix("--report=")
		elif arg.begins_with("--dump="):
			dump = arg.trim_prefix("--dump=")
		elif arg.begins_with("--without="):
			without = arg.trim_prefix("--without=")
	if without != "" and without != "km_":
		return _failure("the real-map counterexample supports --without=km_")
	if not FileAccess.file_exists(INDEX) or not FileAccess.file_exists(TERRAIN):
		return _failure("missing derived map/index.json or map/terrain.json. Copy the city bake before running the survey.")
	if without == "" and (not ResourceLoader.exists("res://map/shared/ground.res") or not ResourceLoader.exists(PREBUILT_INDEX)):
		return _failure("missing prebuilt map/index.res or map/shared/ground.res. Copy the city bake before running the survey.")
	var index: Dictionary = _json(INDEX)
	var city: Dictionary = _json(MAP)
	if index.is_empty() or city.is_empty():
		return _failure("could not read the split index or centrum.json")
	_map = Builder.new()
	var building := ShaderMaterial.new()
	building.shader = preload("res://shaders/building.gdshader")
	var ground := ShaderMaterial.new()
	ground.shader = preload("res://shaders/ground.gdshader")
	_map.setup_streamed(index, building, ground)
	root.add_child(_map)
	_graph = Graph.new(index["graph"], _map, index)
	_index_flights(city)
	if "--stand-all" in args:
		Marks.stand_every_site((_map._marks as Marks).sites)
	if without == "":
		if not _discover(city):
			return 1
	else:
		var recorder := FacadeRecorder.new()
		(_map._marks as Marks).build(recorder, Rect2(), "kino_muranow")
		_add_kino(recorder)
		if _entries.is_empty():
			return _failure("could not read the Kino Muranów door from the built cinema")
		_drop_floors(_map, without)
		# The grid's sub-cell and corner caches were frozen before the mutation.
		_map._fine_ready = false
		_map._fine_index()
	if _entries.is_empty():
		return _failure("no openings were discovered")
	_request_samples()
	print("check_entrances: %d openings, %d pavement points, %d sectors" % [_entries.size(), _probe.points().size(), _sectors.size()])
	if not _read_sectors(index, without != ""):
		return 1
	var entries := _rank()
	if dump != "":
		var list := FileAccess.open(dump, FileAccess.WRITE)
		for row: Dictionary in entries:
			list.store_csv_line(PackedStringArray([row["id"], row["class"], str(row["buried_m"]), str(row["floating_m"]), str(row["width_m"]),
					str(row["x"]), str(row["z"])]), "\t")
	var findings := _per_building(entries)
	_collect_facade_samples()
	var result := {"version": 1, "city": "Around Warsaw", "without": without, "coverage": _counts,
			"limitations": LIMITS, "entries": entries, "findings": findings, "facades": _facades}
	if report != "" and not _write_report(report, result):
		return 1
	print("check_entrances: %d openings, %d facade runs, %d ranked deviations, %d mapped houses skipped" % [
			entries.size(), _facades.size(), findings.size(), _counts["mapped_houses_skipped"]])
	print("| ID | Place | X, Z | Class | Depth / gap (m) | Visible GF (m) | Score |")
	for row: Dictionary in findings.slice(0, 15):
		print(_line(row))
	if without != "" and (findings.is_empty() or findings[0]["class"] != "buried"):
		return _failure("removing km_ did not expose the buried cinema doors")
	return 0


## Coverage uses the builder's own landmark sites and street-front outlines. A street-front floor
## origin is the same low point the facade kit uses, before measuring any outside pavement.
func _discover(city: Dictionary) -> bool:
	var index := ResourceLoader.load(PREBUILT_INDEX, "PackedScene") as PackedScene
	if index == null:
		_failure("could not read the prebuilt city index")
		return false
	var baked := index.instantiate() as Builder
	var roof := baked._roof
	baked.free()
	for poi: Dictionary in city.get("pois", []):
		if poi.get("k") != "address" or not poi.has("door"):
			continue
		var key := Vector2i((Vector2(poi["x"], poi["z"]) / 32.0).floor())
		if not _address_cells.has(key):
			_address_cells[key] = []
		_address_cells[key].append(poi)
	var marks: Marks = _map._marks
	for doc: Dictionary in marks._run(&"_sf_docs"):
		for house: Dictionary in doc.get("houses", []):
			var key := str(house.get("card", "sf_" + str(house["id"])))
			_street[key] = str(house.get("street", ""))
	for site: Dictionary in marks.sites:
		var key := str(site["key"])
		var street_front := bool(site.get("street_front", false))
		var parts: Array = site.get("parts", [])
		var info: Array = Marks.INFO.get(key, [])
		var name := str(info[0]) if not info.is_empty() else str(site.get("name", _street.get(key, key)))
		var base := INF
		var outlines: Array[PackedVector2Array] = []
		var raw_look: Variant = site.get("look", {})  # some landmark sites keep an Array there
		var look: Dictionary = raw_look if raw_look is Dictionary else {}
		# Sites keep their parts as map dictionaries or as bare rings, by the module that added them.
		for part: Variant in parts:
			var ring := PackedVector2Array()
			var ground_ring := PackedVector2Array()
			var mh := 0.0
			if part is PackedVector2Array:
				ring = part
				ground_ring = ring
			elif part is Dictionary and (part as Dictionary).has("p"):
				ring = marks._mf_outline(part, look) if street_front else marks._pts(part["p"])
				ground_ring = marks._pts(part["p"])
				mh = float(part.get("mh", 0.0))
			if ring.size() >= 3:
				outlines.append(ring)
				if mh <= 6.0:
					base = minf(base, marks._ground_under(ground_ring))
		if is_inf(base):
			var mid: Vector2 = (site["box"] as Rect2).get_center()
			base = _map.terrain_height(mid.x, mid.y)
		if not outlines.is_empty():
			_facade_runs(key, name, outlines)
		var rec := FacadeRecorder.new()
		var first := _entries.size()
		var flights := marks.kit_flights.size()
		marks.build(rec, Rect2(), key)
		_map._solids.clear()
		for flight: Dictionary in marks.kit_flights.slice(flights):
			_index_flight(flight["plan"])
		if key == "kino_muranow":
			_add_kino(rec)
		_site_openings(key, name, look, rec, base)
		if first == _entries.size():
			var counter := "street_front_houses_without_openings" if street_front else "landmark_sites_without_openings"
			_counts[counter] += 1
	_chain_openings(city)
	_garages(city)
	# Jobs uses roof clearance to choose a kerb. Restore the shipped roof grid after
	# the isolated model builds so the kerb placement sees ordinary houses too.
	_map._roof = roof
	_kebabs(city)
	var buildings: Array = city.get("buildings", [])
	_counts["map_buildings"] = buildings.size()
	for i in buildings.size():
		var bld: Dictionary = buildings[i]
		if not marks.keeps_building(bld):
			continue
		if not _hosts.has(i):
			_counts["mapped_houses_skipped"] += 1
			continue
		var outline := marks._pts(bld["p"])
		if outline.size() >= 3:
			var rings: Array[PackedVector2Array] = [outline]
			var id := "osm_%d" % i
			_facade_runs(id, str(bld.get("name", id)), rings)
	return true


## Facade samples are separate from the ranking. Even blank exterior faces and courts can show
## a change of pavement level, but a wall without an identifiable opening has no threshold.
func _facade_runs(key: String, name: String, rings: Array[PackedVector2Array]) -> void:
	for ring_index in rings.size():
		var ring := rings[ring_index]
		for edge in ring.size():
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			if a.distance_to(b) < 0.15:
				continue
			var along := (b - a).normalized()
			var out := Vector2(along.y, -along.x)
			var mid := (a + b) * 0.5
			if Geometry2D.is_point_in_polygon(mid + out * 0.1, ring):
				out = -out
			var id := "%s/facade-%d-%d" % [key, ring_index, edge]
			var samples: Array[Probe.Sample] = []
			var n := maxi(1, ceili(a.distance_to(b) / 2.0))
			for i in n + 1:
				var at := a.lerp(b, lerpf(0.04, 0.96, float(i) / n)) + out * 0.3
				var inside := false
				for other in rings.size():
					if other != ring_index and Geometry2D.is_point_in_polygon(at, rings[other]):
						inside = true
						break
				if not inside:
					samples.append(_probe.point(at))
			if not samples.is_empty():
				_facade_points[id] = samples
				_facades.append({"id": id, "name": name, "a": [a.x, a.y], "b": [b.x, b.y],
						"heading_deg": rad_to_deg(atan2(out.x, out.y))})


## A kit pane or door leaf is emitted as a pair of adjacent vertical triangles. Keep actual bottom
## and top vertices, without interpreting shader-only windows or counting transoms and fanlights.
func _site_openings(key: String, name: String, look: Dictionary, rec: FacadeRecorder, base: float) -> void:
	var floor_h := maxf(float(look.get("ground", 0.0)), 2.65)
	var source := "street_fronts" if _street.has(key) else "landmark_mesh"
	var i := 0
	while i + 5 < rec.pos.size():
		var k := i
		i += 3
		var code := int(rec.codes[k])
		var col := rec.colors[k]
		var door := col.is_equal_approx(Kit.PAL_OAK) or col.is_equal_approx(Kit.KIT_SHADE.lightened(0.04))
		if not door and code not in [int(Kit.M_PANE), int(Kit.M_PAVILION), int(Kit.M_GLASS)]:
			continue
		var n := rec.norms[k]
		if absf(n.y) > 0.08 or not n.is_equal_approx(rec.norms[k + 3]) or rec.codes[k] != rec.codes[k + 3] or col != rec.colors[k + 3]:
			continue
		var a := rec.pos[k]
		var lo := a
		var hi := a
		var shared := 0
		for j in range(k + 3, k + 6):
			var p := rec.pos[j]
			if absf((p - a).dot(n)) > 0.015:
				break
			if p == a or p == rec.pos[k + 1] or p == rec.pos[k + 2]:
				shared += 1
		if shared != 2:
			continue
		for j in range(k + 1, k + 6):
			lo = lo.min(rec.pos[j])
			hi = hi.max(rec.pos[j])
		var height := hi.y - lo.y
		var width := Vector2(hi.x - lo.x, hi.z - lo.z).length()
		if width < 0.55 or height < (1.65 if door else 0.85) or height > 6.5:
			continue
		var mid := (lo + hi) * 0.5
		var at := Vector2(mid.x, mid.z)
		if key == "kino_muranow" and at.distance_to(Muranow.KM_O) < 2.5:
			continue
		var local_base := base
		var local_height := floor_h
		if source == "street_fronts":
			for face: Dictionary in look.get("facades", []):
				if face.has("at") and _v2(face["at"]).distance_to(at) < 14.0:
					local_height = maxf(local_height, float(face.get("ground", 0.0)))
		else:
			var near := at + Vector2(n.x, n.z) * 0.35
			var terrain := _map.terrain_height(near.x, near.y)
			if lo.y > base + floor_h + 0.1 and lo.y < terrain + 1.45:
				local_base = lo.y if door else minf(lo.y, terrain)
		var lift := lo.y - local_base
		if lift < -0.5 or lift > minf(local_height - 0.4, 2.0):
			continue
		i += 3
		var id := "%s/%d" % [key, k / 3]
		var floor_y := lo.y if door else minf(lo.y, local_base)
		_add(id, source, name, "door" if door else "shop_window", at, Vector2(n.x, n.z), width,
				lo.y, hi.y, floor_y, maxf(hi.y, local_base + local_height),
				{"address": _street.get(key, ""), "site": key, "threshold_basis": "built opening mesh"})


## Read the single glazed panel covering the four leaves, using the same door line as siteground.
func _add_kino(rec: FacadeRecorder) -> void:
	var sill := INF
	var head := -INF
	for i in rec.pos.size():
		if rec.codes[i] != Kit.M_PAVILION:
			continue
		var p := rec.pos[i]
		var q := Vector2(p.x, p.z) - Muranow.KM_O
		if absf(q.dot(Muranow.KM_V) - 0.06) < 0.015 and absf(q.dot(Muranow.KM_U)) < 2.41:
			sill = minf(sill, p.y)
			head = maxf(head, p.y)
	if sill < head:
		_add("kino_muranow/doors", "landmark_mesh", "Kino Muranów", "door",
				Muranow.KM_O + Muranow.KM_V * 0.06, Muranow.KM_V, 4.8, sill, head, sill, head,
				{"site": "kino_muranow", "threshold_basis": "built cinema glazing"})


## The placed store table supplies the wall frame. Read the same FrontKit mesh the city emits;
## for a sign-only card use a measured host pane at the sidewalk wall or count the row as skipped.
func _chain_openings(city: Dictionary) -> void:
	var hosts: Array = _entries.duplicate()
	var buildings: Array = city.get("buildings", [])
	for row: Dictionary in _map._chain_stores:
		var a := _v2(row["a"])
		var b := _v2(row["b"])
		var n := _v2(row["n"]).normalized()
		var centre := (a + b) * 0.5
		var fit: Dictionary = row["fit"]
		var drawn: Dictionary = row.get("drawn", {})
		var name := str(fit.get("name", Catalogue.sign(str(row["chain"]))))
		var id := str(row["id"])
		var host := int(row.get("host", -1))
		var address := ""
		if host >= 0 and host < buildings.size():
			var house: Dictionary = buildings[host]
			address = _address_at(centre, _map._pts(house["p"]))
			if address == "":
				address = str(house.get("name", ""))
		var hints := {"address": address, "arcade": drawn.get("kind") == "arcade", "host": host,
				"threshold_basis": "FrontKit opening geometry"}
		var base := centre + n * float(row["proud"])
		var foot := base + n * Builder.CHAIN_FOOT
		var y := _map.ground_height(base.x, base.y)
		var street_y := _map.ground_height(foot.x, foot.y)
		if absf(y - street_y) > 1.0:
			y = street_y
		var xf := _wall_frame(base + n * 0.02, n, y)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		FrontKit.add_chain_front(st, xf, str(row["chain"]), a.distance_to(b), fit)
		var own := _glass(st.commit(), xf, a.distance_to(b), float(fit.get("top", FrontKit.GLASS_TOP)), id,
				"chain_stores", name, hints)
		if own > 0:
			_hosts[host] = true
		if not bool(fit.get("dress", false)):
			if own == 0:
				_counts["chain_rows_skipped"] += 1
			continue
		var matched := false
		var wall := centre + n * float(drawn.get("walk", row["proud"]))
		var along := Vector2(n.y, -n.x)
		for opening: Dictionary in hosts:
			var p := Vector2(opening["x"], opening["z"]) - wall
			if absf(p.dot(along)) > a.distance_to(b) * 0.5 or absf(p.dot(n)) > 1.5 or _heading(opening).dot(n) < 0.85:
				continue
			opening["chain_store"] = id
			opening["shop_name"] = name
			if address != "":
				opening["address"] = address
			opening["arcade"] = bool(opening.get("arcade", false)) or hints["arcade"]
			matched = true
		if matched:
			_hosts[host] = true
		elif own == 0:
			_counts["chain_rows_skipped"] += 1
	for row: Dictionary in _json("res://data/chain_stores.json").get("stores", []):
		if row.get("state") != "placed":
			_counts["chain_rows_skipped"] += 1


## Attach an actual address only when its building point lies in the host's footprint. The POI
## "door" is a road anchor and provides a tie-break for hosts with more than one address.
func _address_at(at: Vector2, ring: PackedVector2Array) -> String:
	var best := INF
	var name := ""
	var lo := at
	var hi := at
	for p in ring:
		lo = lo.min(p)
		hi = hi.max(p)
	for x in range(floori(lo.x / 32.0), floori(hi.x / 32.0) + 1):
		for z in range(floori(lo.y / 32.0), floori(hi.y / 32.0) + 1):
			for poi: Dictionary in _address_cells.get(Vector2i(x, z), []):
				if not Geometry2D.is_point_in_polygon(Vector2(poi["x"], poi["z"]), ring):
					continue
				var distance := _v2(poi["door"]).distance_squared_to(at)
				if distance < best:
					best = distance
					name = str(poi["name"])
	return name


## The map gives garage doors an explicit sill. Its two modelled ramp mouths use the SUNKEN
## floor for placement. This height positions the opening; the approach is sampled from meshes.
func _garages(city: Dictionary) -> void:
	for row: Dictionary in city.get("garage_doors", []):
		var p := _v2(row["c"])
		if _map._in_ramp_ring(p):
			continue
		var d := _v2(row["d"]).normalized()
		var at := p + d * 0.525
		var y := float(row["y"])
		_add("garage/%s_%s" % [p.x, p.y], "map.garage_doors", "Garage shutter", "door", at, -d,
				float(row["w"]), y, y + 2.4, y, y + 2.9, {"threshold_basis": "baked door sill"})
	for row: Dictionary in Builder.GARAGE_MOUTHS:
		var p: Vector2 = row["c"]
		var d: Vector2 = (row["d"] as Vector2).normalized()
		var y := _map.terrain_height(p.x, p.y)
		_add("garage/mouth_%s_%s" % [p.x, p.y], "map.GARAGE_MOUTHS", "Car park ramp", "door", p, -d,
				float(row["w"]), y, y + Builder.MOUTH_OPEN, y, y + Builder.MOUTH_OPEN + 0.45,
				{"threshold_basis": "modelled ramp mouth"})


## FrontKit glass is tagged per surface triangle. Use forward-facing panes only, with their built
## extents. A door's floor-height leaf is distinct from the higher display and serving windows.
func _glass(mesh: Mesh, xf: Transform3D, width: float, top: float, id: String,
		source: String, name: String, hints: Dictionary) -> int:
	if mesh == null:
		return 0
	var first := _entries.size()
	var inv := xf.affine_inverse()
	var n := Vector2(xf.basis.z.x, xf.basis.z.z)
	# The chain shader tags its boxes in UV.x, unlike the landmark shader's UV2.x.
	var arrays: Array = mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in range(0, pos.size() - 5, 3):
		if int(uv[i].x) != FrontKit.LIT_WINDOW or norms[i].dot(xf.basis.z) < 0.95:
			continue
		if uv[i].x != uv[i + 3].x or norms[i] != norms[i + 3] or pos[i] != pos[i + 3]:
			continue
		var a := inv * pos[i]
		var lo := a
		var hi := a
		for j in range(i + 1, i + 6):
			var p := inv * pos[j]
			lo = lo.min(p)
			hi = hi.max(p)
		if hi.z - lo.z > 0.012 or hi.x - lo.x < 0.55 or hi.y - lo.y < 0.8:
			continue
		if lo.y < -0.02 or lo.y > 1.2 or absf((hi.x + lo.x) * 0.5) > width * 0.5:
			continue
		var door := lo.y < 0.08 and hi.y - lo.y >= 1.8
		var mid := xf * ((lo + hi) * 0.5)
		_add("%s/%d" % [id, i / 3], source, name, "door" if door else "shop_window", Vector2(mid.x, mid.z),
				n, hi.x - lo.x, xf.origin.y + lo.y, xf.origin.y + hi.y, xf.origin.y, xf.origin.y + maxf(top, hi.y), hints)
	return _entries.size() - first


## Resolve kiosk positions with Jobs' real kerb placement and stands rules. Named chain fronts were
## measured above. Carts and kiosks are emitted after sectors load, so carry their frames to shots.
func _kebabs(city: Dictionary) -> void:
	var jobs := Jobs.new()
	jobs.map = _map
	jobs.graph = _graph
	var origin: Array = city["origin"]
	var rules := Jobs.stand_rules(origin)
	var fronts := Jobs.stand_fronts()
	var names: Dictionary = {}
	for raw: Dictionary in _json(Jobs.STANDS_PATH).get("new", []):
		names[raw["id"]] = raw.get("street", "")
	var pois: Array = (city.get("pois", []) as Array).duplicate()
	pois.append_array(rules["new"])
	for poi: Dictionary in pois:
		if poi["k"] != "kebab":
			continue
		var at := Vector2(poi["x"], poi["z"])
		if Zaglebie.replaces(origin, at):
			continue
		var row := Jobs.stand_poi(poi, rules, fronts)
		if row["gone"]:
			_counts["kebab_stands_skipped"] += 1
			continue
		var front: Dictionary = row["front"]
		var id := "kebab/%s" % str(row.get("id", "%d_%d" % [roundi(at.x), roundi(at.y)]))
		var name := str(front.get("name", row.get("name", "Kebab")))
		var look := str(front.get("look", "red"))
		var address := str(names.get(row.get("id", ""), ""))
		if front.has("at") and not row.has("cart"):
			continue
		var hit := jobs._kerb(_v2(row["door"]), at, float(row.get("w", 7.0)) * 0.5, [2.4, 1.6, 3.4, 4.4])
		if hit.is_empty():
			_counts["kebab_stands_skipped"] += 1
			continue
		if row.has("cart"):
			var p: Vector2 = row["cart"]
			var yaw := deg_to_rad(FollowCamera.DEFAULT_YAW)
			var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _map.ground_height(p.x, p.y), p.y))
			var glass := xf * Vector3(0.0, 1.02, 0.07)
			# The counter projects past the glass, so measure the walk just beyond its lip.
			var out := Vector2(xf.basis.z.x, xf.basis.z.z)
			_add(id + "/cart", "kebab_stands", name, "serving_window", Vector2(glass.x, glass.z), out, 1.43,
					glass.y, glass.y + 0.92, xf.origin.y, xf.origin.y + 2.13,
					{"address": address, "threshold_basis": "FrontKit serving window and counter",
					"pavement_offset_m": 0.405, "prop": _prop("cart", xf, name, look)})
		else:
			var p: Vector2 = hit["spot"]
			var side: Vector2 = hit["side"]
			var y := _map.terrain_height(p.x, p.y)
			var body := _wall_frame(p, side, y)
			var xf := _wall_frame(p - side * FrontKit.BOOTH.z * 0.5, -side, y)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			FrontKit.add_kebab_front(st, xf, FrontKit.BOOTH.x, {"look": look, "name": name, "top": 2.6, "room": 2.0})
			_glass(st.commit(), xf, FrontKit.BOOTH.x, 2.6, id, "kebab_stands", name,
					{"address": address, "threshold_basis": "built kiosk opening", "prop": _prop("booth", body, name, look)})
	jobs.free()


func _prop(kind: String, xf: Transform3D, name: String, look: String) -> Dictionary:
	return {"kind": kind, "at": [xf.origin.x, xf.origin.y, xf.origin.z], "yaw": xf.basis.get_euler().y,
			"name": name, "look": look}


func _add(id: String, source: String, name: String, kind: String, at: Vector2, out: Vector2, width: float,
		sill: float, head: float, floor_y: float, floor_top: float, hints: Dictionary) -> void:
	var key := Vector4i(roundi(at.x * 8.0), roundi(at.y * 8.0), roundi(sill * 8.0), roundi(atan2(out.x, out.y) * 8.0))
	if _openings.has(key):
		return
	_openings[key] = true
	_entries.append({"id": id, "source": source, "name": name, "kind": kind, "x": at.x, "z": at.y,
			"heading_deg": rad_to_deg(atan2(out.x, out.y)), "width_m": width, "sill_y": sill,
			"opening_head_y": head, "floor_y": floor_y, "ground_floor_top_y": floor_top}.merged(hints))


## Run near the left/right jambs and at regular intervals along wide glazing, from the face out
## past the kerb. Keeping a separate profile at each position preserves uneven burial.
func _request_samples() -> void:
	for row in _entries:
		var out := _heading(row)
		var along := Vector2(out.y, -out.x)
		var width := float(row["width_m"])
		var count := maxi(2, ceili(width / 1.5))
		var strips: Array = []
		for i in count + 1:
			var edge := (float(i) / count - 0.5) * maxf(0.0, width - 0.1)
			var p := Vector2(row["x"], row["z"]) + along * edge + out * float(row.get("pavement_offset_m", 0.0))
			var strip: Array[Probe.Sample] = []
			for run in Probe.RUNS:
				strip.append(_probe.point(p + out * run))
			strips.append(strip)
		_strips[row["id"]] = strips
	for sample in _probe.points():
		var cell := Vector2i((sample.at / 32.0).floor())
		for ring: PackedVector2Array in _flight_cells.get(cell, []):
			if Geometry2D.is_point_in_polygon(sample.at, ring):
				sample.flight = true
				break
		sample.bridge = _map._decks_at(sample.at.x, sample.at.y, null, true)
		# Triangles are filed by centre, so include a neighbour at the seam.
		for a in [-16.0, 16.0]:
			for b in [-16.0, 16.0]:
				_sectors[Vector2i(((sample.at + Vector2(a, b)) / Builder.SECTOR).floor())] = true


func _index_flights(city: Dictionary) -> void:
	for plans: Array in Builder.SITE_FLIGHTS.values():
		for plan: Array in plans:
			_index_flight(PackedVector2Array(plan))
	for step: Dictionary in city.get("steps", []):
		var line := _map._pts(step["p"])
		if line.size() < 2 or int(step.get("cv", 0)) == 1 or _map._stair_skipped(line):
			continue
		var hw := clampf(float(step.get("w", 2.4)), 1.0, 30.0) * 0.5
		for i in line.size() - 1:
			var a := line[i]
			var b := line[i + 1]
			var dir := (b - a).normalized()
			if dir == Vector2.ZERO:
				continue
			var side := Vector2(dir.y, -dir.x) * hw
			_index_flight(PackedVector2Array([a + side, b + side, b - side, a - side]))


func _index_flight(ring: PackedVector2Array) -> void:
	if ring.size() < 3:
		return
	var lo := ring[0]
	var hi := lo
	for p in ring:
		lo = lo.min(p)
		hi = hi.max(p)
	for x in range(floori(lo.x / 32.0), floori(hi.x / 32.0) + 1):
		for z in range(floori(lo.y / 32.0), floori(hi.y / 32.0) + 1):
			var cell := Vector2i(x, z)
			if not _flight_cells.has(cell):
				_flight_cells[cell] = []
			_flight_cells[cell].append(ring)


## Load one sector at a time. Use world-space mesh transforms and the same material owners as
## bake_city. A missing sector is an incomplete survey, so it must not yield a partial ranking.
func _read_sectors(index: Dictionary, runtime: bool) -> bool:
	var read := 0
	for raw: Array in index.get("sectors", {}).get("keys", []):
		var key := Vector2i(int(raw[0]), int(raw[1]))
		if not _sectors.has(key):
			continue
		var sector: Node3D
		if runtime:
			if not FileAccess.file_exists(SECTORS + "%d_%d.json" % [key.x, key.y]):
				_failure("missing runtime sector %s" % Builder.sector_name(key))
				return false
			sector = _map.build_sector(key, false, false)
		else:
			var path := SECTORS + Builder.sector_name(key) + ".scn"
			var packed := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene if ResourceLoader.exists(path) else null
			if packed == null:
				_failure("missing prebuilt sector %s" % Builder.sector_name(key))
				return false
			sector = packed.instantiate() as Node3D
		_read_meshes(sector, Transform3D.IDENTITY)
		sector.free()
		read += 1
		if read % 10 == 0:
			print("check_entrances: sampled %d sectors" % read)
	if read == 0:
		_failure("no sectors intersect the requested facade samples")
	return read > 0


func _read_meshes(node: Node, parent: Transform3D) -> void:
	var xf := parent
	if node is Node3D:
		if not (node as Node3D).visible:
			return
		xf = parent * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var material := mi.material_override
		if mi.mesh != null and material != null:
			if material == _map.flat_material or material.resource_path == "res://map/shared/ground.res":
				_probe.mesh(mi.mesh, xf, true)
			elif (material == _map.building_material or material.resource_path == "res://map/shared/building.res") and not mi.is_in_group(Builder.XMAS_SET):
				_probe.mesh(mi.mesh, xf, false)
	for child in node.get_children():
		_read_meshes(child, xf)


## Read road proximity from the driving graph. Prefer the road on the opening's walking level
## when a bridge, tunnel or retaining wall puts another lane closer in plan.
func _rank() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_counts["openings_without_complete_ground"] = 0
	for row in _entries:
		var p := Vector2(row["x"], row["z"])
		var floor_y := float(row["floor_y"])
		var profiles: Array = []
		for strip: Array in _strips[row["id"]]:
			profiles.append(Probe.profile(strip, floor_y, float(row["opening_head_y"])))
		var flat_road := _graph.snap(p, ROAD_REACH)
		var road := _graph.snap(p, ROAD_REACH, Vector2.ZERO, false, false, false, false, floor_y)
		var gap := 0.0
		if not flat_road.is_empty():
			gap = _lane_y(flat_road) - floor_y
		if not road.is_empty() and absf(_lane_y(road) - floor_y) > 1.1:
			# Narrow the graph's 3 m layer window on the side away from the other street.
			road = _graph.snap(p, ROAD_REACH, Vector2.ZERO, false, false, false, false,
					floor_y - signf(_lane_y(road) - floor_y) * 1.9)
			if not road.is_empty() and absf(_lane_y(road) - floor_y) > 1.1:
				road = []
		var road_name := ""
		var road_y: Variant = null
		var distance := INF
		if not road.is_empty():
			var e := int(road[0])
			var s := float(road[2])
			distance = _graph.point_at(e, s, _graph.lane_offset(e, int(road[1]))).distance_to(p)
			road_y = _graph.height(e, s)
			road_name = str(_graph.e_name[e])
		var split: bool = absf(gap) > 1.1 and not road.is_empty() and flat_road[0] != road[0]
		var centre: Array = profiles[profiles.size() / 2]
		var lower_landing := true
		for sample: Dictionary in centre.slice(0, 4):
			if sample["y"] == null or absf(float(sample["y"]) - floor_y) > Probe.EVEN_TOL:
				lower_landing = false
		var out_dir := _heading(row)
		var sunken := _map.sunk_floor(p.x + out_dir.x * 0.4, p.y + out_dir.y * 0.4)
		# A lower pedestrian approach need not have a road of its own.
		row["half_basement"] = gap >= 0.8 and gap < 2.2 and lower_landing and absf(sunken - floor_y) < Probe.EVEN_TOL
		row["split_level"] = split or row["half_basement"]
		row["nearest_road_height_delta_m"] = gap if not flat_road.is_empty() else null
		row.merge(Probe.judge(row, profiles, distance))
		if row["class"] == "unmeasured":
			_counts["openings_without_complete_ground"] += 1
		# Every opening's layered profiles together outgrow 15 GB: keep them for findings only.
		if float(row["score"]) <= 0.0:
			row.erase("ground_samples")
		_strips.erase(row["id"])
		row["street"] = road_name
		row["street_y"] = road_y
		row["street_distance_m"] = distance if is_finite(distance) else null
		out.append(row)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["id"]) < str(b["id"]) if a["score"] == b["score"] else float(a["score"]) > float(b["score"]))
	return out


## One finding per building and class, on its worst opening, sunken ones before floating ones:
## a row per pane buries the list under one house's windows.
static func _per_building(entries: Array[Dictionary]) -> Array[Dictionary]:
	var worst: Dictionary[String, Dictionary] = {}
	for row: Dictionary in entries:
		if float(row["score"]) <= 0.0:
			continue
		var key := "%s|%s" % [row.get("site", str(row["id"]).get_slice("/", 0) if not str(row["id"]).begins_with("kebab/")
				and not str(row["id"]).begins_with("garage/") else str(row["id"])), row["class"]]
		if not worst.has(key):
			worst[key] = row
			row["openings"] = 0
		worst[key]["openings"] = int(worst[key]["openings"]) + 1
	var out: Array[Dictionary] = []
	out.assign(worst.values())
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["class"] != b["class"]:
			return a["class"] == "buried"
		return str(a["id"]) < str(b["id"]) if a["score"] == b["score"] else float(a["score"]) > float(b["score"]))
	for i in out.size():
		out[i]["rank"] = i + 1
		out[i]["frame"] = "%03d.png" % (i + 1)
	return out


func _lane_y(hit: Array) -> float:
	return _graph.height(int(hit[0]), float(hit[2]))


func _collect_facade_samples() -> void:
	var misses := 0
	for face in _facades:
		var samples: Array[Dictionary] = []
		for p: Probe.Sample in _facade_points[face["id"]]:
			var heights: Array[float] = []
			for i in p.heights.size():
				heights.append(p.heights[i])
			heights.sort()
			if heights.is_empty():
				misses += 1
			samples.append({"x": p.at.x, "z": p.at.y, "levels_y": heights})
		face["ground_samples"] = samples
	_counts["facade_samples_without_pavement"] = misses


func _line(row: Dictionary) -> String:
	var place := str(row.get("shop_name", row["name"]))
	var address := str(row.get("address", ""))
	if address == "":
		address = str(row.get("street", ""))
	if address != "" and address != place:
		place += " · " + address
	return "| %s | %s | %.1f, %.1f | %s | %.2f | %.2f | %.2f |" % [
			_md(str(row["id"])), _md(place), row["x"], row["z"], row["class"],
			maxf(float(row["buried_m"]), float(row["floating_m"])), row["visible_ground_floor_height"], row["score"]]


func _write_report(dir: String, result: Dictionary) -> bool:
	var target := ProjectSettings.globalize_path(dir)
	if not target.is_absolute_path():
		target = OS.get_environment("PWD").path_join(target)
	if DirAccess.make_dir_recursive_absolute(target) != OK:
		_failure("could not create the report directory")
		return false
	var data := FileAccess.open(target.path_join("entrances.json"), FileAccess.WRITE)
	var md := FileAccess.open(target.path_join("entrances.md"), FileAccess.WRITE)
	if data == null or md == null:
		_failure("could not open both report files")
		return false
	# The shot script and a reader need the findings; all openings and facade strips run to 350 MB.
	var slim := result.duplicate()
	slim.erase("entries")
	slim.erase("facades")
	data.store_string(JSON.stringify(slim) + "\n")
	md.store_line("# Entrance survey\n")
	if result["without"] != "":
		md.store_line("Kino Muranów counterexample with `km_*` floors removed from the pavement build.\n")
	md.store_line("%d openings and %d facade runs measured. %d mapped building records had no identifiable opening.\n" % [
			_entries.size(), _facades.size(), _counts["mapped_houses_skipped"]])
	md.store_line("| Rank | ID | Place | X, Z | Class | Depth / gap (m) | Visible GF (m) | Score | Openings | Frame |")
	md.store_line("| ---: | --- | --- | --- | --- | ---: | ---: | ---: | ---: | --- |")
	for row: Dictionary in result["findings"]:
		md.store_line("| %d %s %d | [PNG](frames/%s) |" % [row["rank"], _line(row), row["openings"], row["frame"]])
	if result["findings"].is_empty():
		md.store_line("\nNo ranked deviations.")
	md.store_line("\n## Coverage\n")
	for key: String in _counts:
		md.store_line("- %s — %d" % [key.replace("_", " "), _counts[key]])
	for limit in LIMITS:
		md.store_line("- " + limit)
	md.store_line("\nThe JSON holds each finding with its ground profiles. Frames are kept for the top ones only.")
	var ok := data.get_error() == OK and md.get_error() == OK
	data.close()
	md.close()
	if not ok:
		_failure("writing the report failed")
	return ok


static func _md(value: String) -> String:
	return value.replace("|", "\\|").replace("\n", " ")


static func _v2(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


static func _heading(row: Dictionary) -> Vector2:
	var angle := deg_to_rad(float(row["heading_deg"]))
	return Vector2(sin(angle), cos(angle))


static func _wall_frame(at: Vector2, n: Vector2, y: float) -> Transform3D:
	return Transform3D(Basis(Vector3(n.y, 0.0, -n.x), Vector3.UP, Vector3(n.x, 0.0, n.y)), Vector3(at.x, y, at.y))


static func _json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func _drop_floors(map: Builder, prefix: String) -> void:
	var kept: Array[Dictionary] = []
	for row: Dictionary in map._sunk:
		if not str(row["key"]).begins_with(prefix):
			kept.append(row)
	map._sunk = kept
	map._index_sunk()


static func _failure(why: String) -> int:
	print("check_entrances: " + why)
	return 1


## Use the real Kino door emitter and the real SUNKEN ring on a small 10 m grid. Its constant high
## nodes reproduce the documented 2.1 m obstruction. Both sides pass through _build_ground and
## the report's triangle sampler. This gate needs no derived assets or live defect allowlist.
func _selftest() -> bool:
	var map := Builder.new()
	var origin := (Muranow.KM_O / 10.0).floor() * 10.0 - Vector2.ONE * 20.0
	map._terrain = {"x0": origin.x, "z0": origin.y, "nx": 6, "nz": 6, "step": 10.0}
	map.bounds = Rect2(origin, Vector2.ONE * 50.0)
	map._t_h.resize(36)
	var spec := Builder.sunk_spec("km_fore_doors")
	var y := float(spec["hb"])
	map._t_h.fill(y + 2.1)
	map._load_sunken()
	var model := Muranow.new()
	model._no_roof = true
	var rec := FacadeRecorder.new()
	model.st = rec
	model._km_cinema_front(y, y + 4.0)
	_add_kino(rec)
	if _entries.size() != 1:
		map.free()
		return _failure("fixture could not extract the cinema door") == 0
	var row := _entries[0]
	var kino_ok := true
	for without in [false, true]:
		if without:
			_drop_floors(map, "km_")
			map._fine_ready = false
		var ground := MeshProbe.Recorder.new()
		map._build_ground(ground)
		var probe := Probe.new()
		var points := _fixture_points(probe, Vector2(row["x"], row["z"]), _heading(row))
		for i in range(0, ground.pos.size() - 2, 3):
			probe.triangle(ground.pos[i], ground.pos[i + 1], ground.pos[i + 2], true)
		var result := Probe.judge(row, [Probe.profile(points, y, float(row["opening_head_y"]))], 8.0)
		var passed: bool = result["class"] == "buried" and float(result["buried_m"]) > 1.8 if without else str(result["class"]).begins_with("legal:")
		if not passed:
			print("check_entrances: fixture Kino %s gave %s (buried %s)" % ["without km_" if without else "with km_", result["class"], result["buried_m"]])
			kino_ok = false
	map.free()
	var ok := _front_fixture() and _mesh_fixture() and kino_ok
	for kind in ["stairs", "ramp", "arcade", "bridge", "half-basement", "floating"]:
		ok = _layout_fixture(kind) and ok
	if ok:
		print("check_entrances: OK")
	return ok


## Check the actual model tags on both generic chain glass and the smaller kebab openings.
func _front_fixture() -> bool:
	for chain in ["frogs", "kebab"]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var xf := _wall_frame(Vector2(10.0, 20.0), Vector2(0.8, 0.6), 2.0)
		FrontKit.add_chain_front(st, xf, chain, 6.0, {})
		var first := _entries.size()
		_glass(st.commit(), xf, 6.0, 3.0, "fixture/" + chain, "chain_stores", chain, {})
		var doors := 0
		var windows := 0
		for row: Dictionary in _entries.slice(first):
			if row["kind"] == "door" and absf(float(row["sill_y"]) - 2.0) < 0.01:
				doors += 1
			if row["kind"] == "shop_window":
				windows += 1
		if doors != 1 or windows == 0:
			print("check_entrances: %s FrontKit fixture gave %d doors and %d windows" % [chain, doors, windows])
			return false
	return true


## Re-read indexed Mesh arrays with a non-identity transform, as a sector instance would.
## The high surface must carry through to depth, hidden fraction and the street-distance rank.
static func _mesh_fixture() -> bool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector3 in [Vector3(-2, 0, 0), Vector3(2, 0, 0), Vector3(2, 0, 7),
			Vector3(-2, 0, 0), Vector3(2, 0, 7), Vector3(-2, 0, 7)]:
		st.add_vertex(p)
	st.index()
	var probe := Probe.new()
	var points := _fixture_points(probe, Vector2(10, 15), Vector2.DOWN)
	probe.mesh(st.commit(), Transform3D(Basis.IDENTITY, Vector3(10, 1, 15)), true)
	var profile := Probe.profile(points, 0.0, 2.0)
	var row := {"sill_y": 0.0, "opening_head_y": 2.0, "floor_y": 0.0, "ground_floor_top_y": 3.0}
	var near := Probe.judge(row, [profile], 5.0)
	var far := Probe.judge(row, [profile], 25.0)
	if near["class"] != "buried" or not is_equal_approx(float(near["buried_m"]), 1.0) or (
			not is_equal_approx(float(near["hidden_fraction"]), 0.5)) or near["score"] <= far["score"]:
		print("check_entrances: indexed pavement or street weighting fixture failed")
		return false
	return true


static func _fixture_points(probe: Probe, at: Vector2, out: Vector2) -> Array[Probe.Sample]:
	var points: Array[Probe.Sample] = []
	for run: float in Probe.RUNS:
		points.append(probe.point(at + out * run))
	return points


## The synthetic legal cases draw their own walking planes, overhead slab or steps. A floating
## door beside a flat walk guards against giving every positive sill gap a legal label.
static func _layout_fixture(kind: String) -> bool:
	var probe := Probe.new()
	var points := _fixture_points(probe, Vector2.ZERO, Vector2.DOWN)
	match kind:
		"stairs":
			_fixture_strip(probe, 0.0, 7.0, -0.52, -0.52)
			for p in points:
				p.flight = true
			for i in 3:
				_fixture_strip(probe, i * 0.5, (i + 1) * 0.5, -i * 0.17, -i * 0.17, false)
		"ramp":
			_fixture_strip(probe, 0.0, 6.5, 0.0, -0.78)
		"arcade":
			_fixture_strip(probe, 0.0, 7.0, 0.0, 0.0)
			_fixture_strip(probe, 0.0, 3.5, 3.3, 3.3, false, true)
		"bridge":
			for p in points:
				p.bridge = PackedFloat32Array([4.0])
			_fixture_strip(probe, 0.0, 7.0, 0.0, 0.0)
			_fixture_strip(probe, 0.0, 7.0, 4.0, 4.0)
		"half-basement":
			_fixture_strip(probe, 0.0, 3.0, 0.0, 0.0)
			_fixture_strip(probe, 3.0, 7.0, 1.5, 1.5)
		"floating":
			_fixture_strip(probe, 0.0, 7.0, -1.0, -1.0)
	var row := {"sill_y": 0.0, "opening_head_y": 2.6, "floor_y": 0.0, "ground_floor_top_y": 3.2, "kind": "door",
			"half_basement": kind == "half-basement"}
	var result := Probe.judge(row, [Probe.profile(points, 0.0, 2.6)], 8.0)
	var expected := kind if kind == "floating" else "legal: " + kind
	if result["class"] != expected:
		print("check_entrances: fixture %s gave %s" % [kind, result["class"]])
		return false
	return true


static func _fixture_strip(probe: Probe, z0: float, z1: float, y0: float, y1: float,
		pavement := true, underside := false) -> void:
	var a := Vector3(-2.0, y0, z0)
	var b := Vector3(2.0, y0, z0)
	var c := Vector3(2.0, y1, z1)
	var d := Vector3(-2.0, y1, z1)
	probe.triangle(a, c if underside else b, b if underside else c, pavement)
	probe.triangle(a, d if underside else c, c if underside else d, pavement)
