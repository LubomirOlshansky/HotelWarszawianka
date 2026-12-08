extends SceneTree
## Verify chain-front data, name and font rules, and spacing against the storefront owner's city picks.

const Storefronts := preload("res://scripts/storefronts.gd")
const Notebook := preload("res://scripts/notebook.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")
const CheckPlaces := preload("res://tools/check_places.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const CHAIN_GAP := 40.0
const SITE_GAP := 25.0
const REQUIRED := ["id", "name", "en", "street", "real", "road", "bld", "width"]

var problems: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var data: Variant = _json(Storefronts.CHAIN_FRONTS_PATH)
	var deny: Variant = _json("res://data/brand_denylist.json")
	var city: Variant = _json("res://map/centrum.json")
	if not (data is Dictionary and data.get("_about") is String and data.get("fronts") is Array
			and not data["fronts"].is_empty() and deny is Dictionary and deny.get("names") is Array
			and deny.get("rejected") is Array and city is Dictionary):
		print("check_chain_fronts: invalid storefront, denylist or city data")
		quit(1)
		return
	var names: Array[String] = []
	names.assign(deny["names"] + deny["rejected"])
	var fronts: Array = data["fronts"]
	_check_rows(fronts, names)
	if problems.is_empty():
		await _check_spacing(fronts, city)
	if problems.is_empty():
		print("check_chain_fronts: OK")
	else:
		for problem in problems:
			print("  problem: ", problem)
		print("check_chain_fronts: %d problems" % problems.size())
	quit(0 if problems.is_empty() else 1)


func _check_rows(fronts: Array, deny: Array[String]) -> void:
	var ids := {}
	for i in fronts.size():
		var row: Variant = fronts[i]
		if not row is Dictionary or not row.has_all(REQUIRED):
			problems.append("front %d is missing required keys" % i)
			continue
		var id := str(row["id"])
		if not row["id"] is String or id.is_empty() or ids.has(id):
			problems.append("front %d has an empty or duplicate id (%s)" % [i, id])
		ids[id] = true
		var name := str(row["name"])
		var hit := CheckPlaces._deny_hit(name, deny)
		if hit != "":
			problems.append("%s uses a denylisted name (%s)" % [id, hit])
		if not row["name"] is String or not Storefronts.CHAIN_STYLES.has(name):
			problems.append("%s has no chain style for %s" % [id, name])
		if name != name.to_upper() or Storefronts.line_px(name) > Storefronts.Neon.ATLAS_W:
			problems.append("%s does not fit the uppercase neon atlas" % id)
		for ch in name:
			if ch != " " and not PixelFont.GLYPHS.has(ch):
				problems.append("%s has no pixel glyph for %s" % [id, ch])
		if not (row["en"] is String and not row["en"].is_empty() and row["street"] is String
				and not row["street"].is_empty() and row["real"] is bool and _point_ok(row["road"])
				and _point_ok(row["bld"]) and _number(row["width"]) and row["width"] >= 5.0
				and row["width"] <= 9.0):
			problems.append("%s has invalid placement, gloss, street, real flag or width" % id)
		elif _point(row["road"]).distance_to(_point(row["bld"])) < 0.5:
			problems.append("%s has no building direction" % id)
		if row.has("relief") and (not _number(row["relief"]) or row["relief"] < 0.0):
			problems.append("%s has invalid facade relief" % id)
		if row.has("landmark") and (id != "rosomak_rondo_1" or not row["real"] or row["landmark"] != "Rondo 1"):
			problems.append("%s has an unexpected host landmark" % id)


func _check_spacing(fronts: Array, city: Dictionary) -> void:
	var book := Notebook.new()
	var map := Fakes.FlatMap.new()
	var sf := Storefronts.new()
	root.add_child(book)
	root.add_child(map)
	root.add_child(sf)
	if not book.setup(city):
		problems.append("the existing city places do not load")
		return
	sf.map = map
	sf.graph = LaneGraph.new(city["graph"], map)
	await sf.setup(city, book.places)
	var host: Array = city["landmarks"].filter(func(site: Dictionary) -> bool: return site["name"] == "Rondo 1")
	var landmark_index := Storefronts.landmark_index(city["landmarks"])
	var other_landmarks := Storefronts.landmark_index(city["landmarks"].filter(
			func(site: Dictionary) -> bool: return site["name"] != "Rondo 1"))
	for i in fronts.size():
		var row: Dictionary = fronts[i]
		var road := _point(row["road"])
		var bld := _point(row["bld"])
		var hosted := row.has("landmark")
		if hosted and not Storefronts.on_landmark(Storefronts.landmark_index(host), bld):
			problems.append("%s does not aim at Rondo 1" % row["id"])
		var landmarks: Array = (other_landmarks if hosted else landmark_index)["polys"]
		for j in i:
			var other: Dictionary = fronts[j]
			if road.distance_to(_point(other["road"])) < CHAIN_GAP or bld.distance_to(_point(other["bld"])) < CHAIN_GAP:
				problems.append("%s and %s are less than 40 m apart" % [row["id"], other["id"]])
		for p in [road, bld]:
			for site: Dictionary in sf.venues + sf.shops:
				if p.distance_to(site["road"]) < SITE_GAP or p.distance_to(site["bld"]) < SITE_GAP:
					problems.append("%s is within 25 m of %s at %s" % [
							row["id"], site.get("id", "Frogs"), site["road"]])
					break
			for poly: PackedVector2Array in landmarks:
				if _near_footprint(p, poly):
					problems.append("%s is within 25 m of a landmark" % row["id"])
					break


func _near_footprint(p: Vector2, poly: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(p, poly):
		return true
	for i in poly.size():
		var nearest := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		if p.distance_to(nearest) < SITE_GAP:
			return true
	return false


func _json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))


func _point_ok(value: Variant) -> bool:
	return value is Array and value.size() == 2 and _number(value[0]) and _number(value[1])


func _point(value: Array) -> Vector2:
	return Vector2(value[0], value[1])
