extends SceneTree
## Verify the parody chain catalogue (game/data/chains.json: every sign denylist-clean, uppercase,
## in the pixel font and the neon atlas; the baked pois' chain ids known to it) and the chain-front
## data, name and font rules, and spacing against the storefront owner's city picks.

const Storefronts := preload("res://scripts/storefronts.gd")
const Notebook := preload("res://scripts/notebook.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")
const CheckPlaces := preload("res://tools/check_places.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const ChainCatalogue := preload("res://scripts/chain_catalogue.gd")
const EASTERN_SHOPS := "res://data/eastern_wall_shops.json"

const CHAIN_GAP := 40.0
const SITE_GAP := 25.0
const REQUIRED := ["id", "chain", "street", "real", "road", "bld", "width"]
const CHAIN_KEYS := ["name", "en", "kinds", "fascia", "interior", "tube", "about"]
const KINDS := ["convenience", "shop", "food", "money", "fuel", "locker"]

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
	_check_catalogue(names)
	_check_eastern_shops(names)
	_check_baked(city)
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


## The landmark uses the catalogue too, and puts its own words on the shared pixel font.
func _check_eastern_shops(deny: Array[String]) -> void:
	var data: Variant = _json(EASTERN_SHOPS)
	if not data is Dictionary or not data.get("stores") is Dictionary:
		problems.append("Eastern Wall shop data is missing or invalid")
		return
	for store: String in data["stores"]:
		var row: Dictionary = data["stores"][store]
		var run_ends := {}
		for banner: Dictionary in row.get("banners", []):
			if banner.get("lines", []).is_empty() and banner.get("emblem", "") not in ["pierogi", "aperture"]:
				problems.append("%s has a blank banner on its %s face" % [store, banner["face"]])
		for front: Dictionary in row.get("fronts", []) + row.get("banners", []):
			var lines: Array = front.get("lines", [])
			if front.has("chain"):
				var chain := str(front["chain"])
				if not ChainCatalogue.has(chain):
					problems.append("%s names unknown chain %s" % [store, chain])
				lines = [ChainCatalogue.sign(chain)]
			for word: String in lines:
				var neon_font := front.has("bg") and Storefronts.Neon.own_font(word)
				if word.is_empty() or word != word.to_upper() or CheckPlaces._deny_hit(word, deny) != "" \
						or (not neon_font and not PixelFont.missing(word).is_empty()):
					problems.append("%s has an invalid sign %s" % [store, word])
				if front.has("run") and word.length() > 12:
					problems.append("%s has a shop sign longer than 12 characters: %s" % [store, word])
			if front.has("run"):
				var side := str(front.get("face", "west"))
				var run: Array = front["run"]
				if run.size() != 2 or float(run[0]) < float(run_ends.get(side, 0.0)) or float(run[1]) <= float(run[0]):
					problems.append("%s has overlapping or invalid runs on its %s face" % [store, side])
					continue
				run_ends[side] = float(run[1])


func _check_rows(fronts: Array, deny: Array[String]) -> void:
	var ids := {}
	var table: Variant = _json(Storefronts.CHAIN_STORES_PATH)
	var table_chains: Array = table.get("chains", []) if table is Dictionary else []
	if table_chains.is_empty():
		problems.append("the store table names no chains")
	for i in fronts.size():
		var row: Variant = fronts[i]
		if not row is Dictionary or not row.has_all(REQUIRED):
			problems.append("front %d is missing required keys" % i)
			continue
		var id := str(row["id"])
		if not row["id"] is String or id.is_empty() or ids.has(id):
			problems.append("front %d has an empty or duplicate id (%s)" % [i, id])
		ids[id] = true
		if not row["chain"] is String or not ChainCatalogue.has(str(row["chain"])):
			problems.append("%s names no catalogue chain (%s)" % [id, row["chain"]])
		if not (row["street"] is String
				and not row["street"].is_empty() and row["real"] is bool and _point_ok(row["road"])
				and _point_ok(row["bld"]) and _number(row["width"]) and row["width"] >= 5.0
				and row["width"] <= 9.0):
			problems.append("%s has invalid placement, gloss, street, real flag or width" % id)
		elif _point(row["road"]).distance_to(_point(row["bld"])) < 0.5:
			problems.append("%s has no building direction" % id)
		if row.has("relief") and (not _number(row["relief"]) or row["relief"] < 0.0):
			problems.append("%s has invalid facade relief" % id)
		if row.has("landmark"):
			problems.append("%s has an unexpected host landmark" % id)
		# one owner per chain: a chain the store table builds (every real store from its OSM row) is
		# never hand-placed here too, or a store would stand twice (ROSOMAK Rondo 1, HEJ BEJBE Jer 11, 21 Dec)
		if table_chains.has(str(row["chain"])):
			problems.append("%s hand-places %s, a chain the store table (chain_stores.json) already builds" % [id, row["chain"]])


## Every catalogue chain: all keys, a known kind, a denylist-clean sign and gloss that fit the
## uppercase neon atlas in pixel glyphs, colours that parse, an interior 0-2. Two chains never share a sign.
func _check_catalogue(deny: Array[String]) -> void:
	var rows := ChainCatalogue.rows()
	if rows.size() < 4:
		problems.append("the chain catalogue is missing or nearly empty")
		return
	var signs := {}
	for id: String in rows:
		var row: Variant = rows[id]
		if not row is Dictionary or not row.has_all(CHAIN_KEYS):
			problems.append("chain %s is missing keys" % id)
			continue
		var name := str(row["name"])
		for text: String in [name, str(row["en"])]:
			var hit := CheckPlaces._deny_hit(text, deny)
			if hit != "":
				problems.append("chain %s uses a denylisted name (%s)" % [id, hit])
		if signs.has(name):
			problems.append("chains %s and %s share the sign %s" % [signs[name], id, name])
		signs[name] = id
		if name.is_empty() or name != name.to_upper() or Storefronts.line_px(name) > Storefronts.Neon.ATLAS_W:
			problems.append("chain %s does not fit the uppercase neon atlas" % id)
		for ch in name:
			if ch != " " and not PixelFont.GLYPHS.has(ch) and not PixelFont.MARKED.has(ch):
				problems.append("chain %s has no pixel glyph for %s" % [id, ch])
		if not (row["kinds"] is Array and not row["kinds"].is_empty()):
			problems.append("chain %s has no kinds" % id)
		else:
			for k in row["kinds"]:
				if not KINDS.has(k):
					problems.append("chain %s has an unknown kind %s" % [id, k])
		for key in ["fascia", "tube"]:
			if not (row[key] is String and Color.html_is_valid(row[key])):
				problems.append("chain %s has an invalid %s colour" % [id, key])
		if not (_number(row["interior"]) and int(row["interior"]) in [0, 1, 2]):
			problems.append("chain %s has an invalid interior" % id)


## The baked pois (centrum.json) name only catalogue chains, of a kind the chain allows.
func _check_baked(city: Dictionary) -> void:
	var rows := ChainCatalogue.rows()
	var bad := {}
	for p: Dictionary in city.get("pois", []):
		if not p.has("c"):
			continue
		var c := str(p["c"])
		if not rows.has(c) or not (rows[c]["kinds"] as Array).has(str(p["k"])):
			bad["%s on a %s" % [c, p["k"]]] = true
	for b: String in bad:
		problems.append("a baked poi names chain %s, which the catalogue lacks or doesn't allow" % b)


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
