class_name HouseTypes
extends RefCounted
## House types (docs/design/house-types.md, PR 1): the one owner of what an ordinary house is
## (a Warsaw type: kamienica, Praga brick, MDM, Muranów, a panel slab, an insulated block ...),
## which drawn facade rhythm it takes today, and its wall colour. Pure and static: the map
## builder asks at load time, the same on both city paths, every pick seeded by the house's
## place. Zones, types and palettes live in game/data/house_types.json.
##
## Precedence (who colours a wall): a landmark's skin and the photo fronts (their own builders),
## then the street lists still in map_builder.gd (the Old Town, Nowy Świat, Powiśle and Tamka,
## Aleja Jana Pawła II; tech-debt TD-37 moves them here), then the zone's type palette. A real
## OpenStreetMap colour tag beats the palette; an empty or grey one gives way to it.

const PATH := "res://data/house_types.json"
## Roof dress classes (roof_dress.gd's `kind`: 1 tenement chimneys, 2 slab, 3 office coping).
const RHYTHM_GENERIC := 0
const RHYTHM_TENEMENT := 1
const RHYTHM_SLAB := 2
const RHYTHM_OFFICE := 3
## Rows of building.gdshader's HOUSE_* tables: a typed wall's UV2.x is 1 + (T + 0.96 seed) / ROWS.
const ROWS := 16
## The Old Town and New Town (map_builder _tenement_facades), drawn by the shader's own function.
const OLD_TOWN := 4
## A low house (low_type): plain walls, windows in white frames, never a shop front. It takes the
## tables' row 0 (no other wall can carry it: type 0 keeps its seed), so its number is ROWS.
const LOW_HOUSE := 16
## Under this height (m) a building of a LOW_KINDS kind is a low house, unless R4 types it.
const LOW_MAX := 10.0
## The same for a kind the zone's own "low" list names (Jazdów's brick ward is 11 m to its ridge).
const LISTED_MAX := 14.0
## The OpenStreetMap kinds that are homes, sheds or public houses, never shops. "yes", retail,
## service and the like stay with the seed's look: a low pavilion can be a shop.
const LOW_KINDS := ["house", "detached", "semidetached_house", "bungalow", "cabin", "hut", "residential",
		"apartments", "shed", "outbuilding", "garage", "garages", "guardhouse", "school", "kindergarten", "hospital"]
## Positively identified modern offices. Only MapBuilder's footprint checks may assign it.
const MODERN_GLASS_OFFICE := 14
## map_builder's R4 kinds (_building_type: 1 tenement, 2 slab, 3 office) as types, for the houses
## the street lists still type (TD-37).
const FROM_R4 := {1: 1, 2: 8, 3: 11, 4: OLD_TOWN}

## Role digits baked by tools/house_wall_roles.py, in source outline edge order.
enum WallRole { NONE, STREET_FRONT, COURTYARD, REAR_WING, PARTY_WALL, CORNER }
## Build-time types for plain service buildings. They use the kit's stone finish, without a shader row.
enum ServiceType { ANNEX = ROWS + 1, GARAGE, WORKSHOP, REAR_WING }

static var _districts: Array[Dictionary] = []
static var _data: Dictionary = {}
static var _zones: Array = []  # [id, PackedVector2Array, Rect2, mix Dictionary, grey_override, parked, low]
static var _keep: PackedVector2Array = PackedVector2Array()  # keep_look points
static var _modern_offices := {}  # full baked OSM outline -> verified office part


## The JSON, read once.
static func data() -> Dictionary:
	if _data.is_empty():
		# Built in locals and assigned last, so a reader never sees the data without its zones.
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		var d: Dictionary = parsed if parsed is Dictionary else {"types": {}, "zones": []}
		var zones: Array = []
		for z: Dictionary in d.get("zones", []):
			var p: Array = z.get("p", [])
			var poly := PackedVector2Array()
			for i in range(0, p.size() - 1, 2):
				poly.append(Vector2(float(p[i]), float(p[i + 1])))
			if poly.size() < 3:
				continue  # check_house_types reports it
			var box := Rect2(poly[0], Vector2.ZERO)
			for q in poly:
				box = box.expand(q)
			zones.append([str(z["id"]), poly, box, z.get("mix", {}), bool(z.get("grey_override", true)),
					clampf(float(z.get("parked", 1.0)), 0.0, 1.0), z.get("low", {})])
		var keep := PackedVector2Array()
		for k: Dictionary in d.get("keep_look", []):
			var at: Array = k.get("at", [])
			if at.size() == 2:
				keep.append(Vector2(float(at[0]), float(at[1])))
		var districts: Array[Dictionary] = []
		for district: Dictionary in d.get("districts", {}).values():
			var courts: Array[PackedVector2Array] = []
			for court: Array in district["courts"]:
				courts.append(_ring(court))
			var boundary := _ring(district["p"])
			districts.append({"p": boundary, "box": outline_bounds(boundary), "walls": district["walls"], "courts": courts})
		_districts = districts
		var offices := {}
		for entry: Dictionary in d.get("modern_offices", []):
			var office := entry.duplicate()
			var bounds: Array = office.get("lod2", [])
			if bounds.size() == 4:
				var lo := Vector2(bounds[0], bounds[1])
				var hi := Vector2(bounds[2], bounds[3])
				office["bounds"] = Rect2(lo, hi - lo)
			offices[office["p"]] = office
		_zones = zones
		_keep = keep
		_modern_offices = offices
		_data = d
	return _data


## The source outline's bounding box, shared by the builder and the OSM census.
static func outline_bounds(poly: PackedVector2Array) -> Rect2:
	if poly.is_empty():
		return Rect2()
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	return box


static func _ring(values: Array) -> PackedVector2Array:
	var poly := PackedVector2Array()
	for i in range(0, values.size() - 1, 2):
		poly.append(Vector2(values[i], values[i + 1]))
	return poly


## The district opts plain houses in through its authored boundary and baked footprint keys.
static func district_at(at: Vector2) -> Dictionary:
	data()
	for district in _districts:
		if (district["box"] as Rect2).has_point(at) and Geometry2D.is_point_in_polygon(at, district["p"]):
			return district
	return {}


static func wall_record(district: Dictionary, poly: PackedVector2Array) -> Array:
	if district.is_empty() or poly.size() < 3:
		return ["", 0]
	var record: Array = district["walls"].get(footprint_key(poly), [])
	if record.size() == 2 and str(record[0]).length() == poly.size():
		return record
	return ["", 0]


static func footprint_key(poly: PackedVector2Array) -> String:
	var key := 2166136261
	for q in poly:
		key = ((key ^ roundi(q.x * 10)) * 16777619) & 0xffffffff
		key = ((key ^ roundi(q.y * 10)) * 16777619) & 0xffffffff
	return str(key)


static func street_wall(role: int) -> bool:
	return role == WallRole.STREET_FRONT or role == WallRole.CORNER


## Use evidence wins. A low anonymous footprint needs an enclosed-yard wall before it is an annex.
## 0 leaves the legacy pick (including unknown) in place.
static func service_type(bld: Dictionary, roles: String, h: float, court_host: bool) -> int:
	if roles.is_empty() or bld.has("u") or bld.has("cut") or bld.has("pil") or float(bld.get("mh", 0.0)) >= 1.0:
		return 0
	var kind := str(bld["kind"])
	if h <= 8.0 and kind in ["garage", "garages", "carport"]:
		return ServiceType.GARAGE
	if h <= 14.0 and kind in ["industrial", "warehouse", "workshop"]:
		return ServiceType.WORKSHOP
	var street := roles.contains(str(WallRole.STREET_FRONT)) or roles.contains(str(WallRole.CORNER))
	if street:
		return 0
	var yard := court_host or roles.contains(str(WallRole.COURTYARD))
	if h <= 8.0 and (kind in ["outbuilding", "shed", "service", "retail"]
			or (yard and kind in ["yes", "apartments", "residential", "house", "government", "commercial"])):
		return ServiceType.ANNEX
	if h <= 24.0 and kind in ["yes", "apartments", "residential", "house"] and yard:
		return ServiceType.REAR_WING
	return 0


## Match a drawn LoD2 wall or roof edge to a baked wall facing the same way. Require its midpoint
## and any supplied span to project onto the outline segment.
static func edge_role(poly: PackedVector2Array, roles: String, mid: Vector2, outward: Vector2, half_span := 0.0) -> int:
	var nearest := 2.0
	var role: int = WallRole.NONE
	for i in poly.size():
		var a := poly[i]
		var ab := poly[(i + 1) % poly.size()] - a
		var length := ab.length()
		if length < 0.05:
			continue
		var dir := ab / length
		var along := (mid - a).dot(dir)
		var across := (mid - a).dot(outward)
		if along - half_span < -0.15 or along + half_span > length + 0.15 or absf(across) >= nearest:
			continue
		if Vector2(dir.y, -dir.x).dot(outward) < 0.93:
			continue
		nearest = absf(across)
		role = int(roles[i])
	return role


## A role applies to a whole wall only when its segment lies inside the pilot.
static func contains_wall(boundary: PackedVector2Array, a: Vector2, b: Vector2) -> bool:
	if not Geometry2D.is_point_in_polygon(a, boundary) or not Geometry2D.is_point_in_polygon(b, boundary):
		return false
	for i in boundary.size():
		if Geometry2D.segment_intersects_segment(a, b, boundary[i], boundary[(i + 1) % boundary.size()]) != null:
			return false
	return true


## The traced LoD2 courts supply inner walls that the OSM outer ring has no edge for.
## Survey normals can point away from the court on a closed ring.
static func court_normal(courts: Array, a: Vector2, b: Vector2, normal: Vector2) -> Vector2:
	for court: PackedVector2Array in courts:
		for side: Vector2 in [normal, -normal]:
			var hits := 0
			for f: float in [0.2, 0.5, 0.8]:
				var p := a.lerp(b, f)
				if Geometry2D.is_point_in_polygon(p + side * 1.5, court) \
						and not Geometry2D.is_point_in_polygon(p - side * 1.2, court):
					hits += 1
			if hits == 3:
				return side
	return Vector2.ZERO


static func osm_pick(kind_is_office: bool, poly: PackedVector2Array, h: float, centre: Vector2) -> int:
	var zone := zone_at(centre)
	var fp := footprint(poly)
	var fam := family(kind_is_office, h, 0.0, fp.x, fp.y, false, zone_family(zone))
	return pick(zone, fam, h, fp.x, fp.y, position_seed(centre))


static func position_seed(centre: Vector2) -> float:
	return fposmod(centre.x * 0.0731 + centre.y * 0.0417, 1.0)


## The zone a point stands in (first match in the file's order), or -1 for the default.
static func zone_at(at: Vector2) -> int:
	data()
	for i in _zones.size():
		if (_zones[i][2] as Rect2).has_point(at) and Geometry2D.is_point_in_polygon(at, _zones[i][1]):
			return i
	return -1


## The share of the bake's parked cars kept at `at` (the zone's "parked", 1 outside the zones):
## the estates stay full, the office belt runs thin.
static func parked_keep(at: Vector2) -> float:
	var z := zone_at(at)
	return 1.0 if z < 0 else float(_zones[z][5])


## Whether the parked car at `at` stays: a hash of its place (half a metre) against the zone's
## share, so both city paths and every sector keep the same cars.
static func keeps_parked(at: Vector2) -> bool:
	var keep := parked_keep(at)
	if keep >= 1.0:
		return true
	var h := (roundi(at.x * 2.0) * 73856093) ^ (roundi(at.y * 2.0) * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	h ^= h >> 16
	return float(h & 0xFFFFFF) / 16777216.0 < keep


## Whether the house with footprint `poly` keeps its look from before the house types (2026-12-13,
## F: "restore what was"): a house named in the JSON's keep_look (a point inside its outline) takes
## no zone type and no palette, only its R4 rhythm (FROM_R4) and the bake's own wall colour, on both
## city paths. A plain house has no builder of its own, so this list is its record: the zones can
## never repaint a look F has kept (check_house_types builds each one and fails if they do).
static func keeps_look(poly: PackedVector2Array) -> bool:
	data()
	for at in _keep:
		if Geometry2D.is_point_in_polygon(at, poly):
			return true
	return false


## The keep_look points (check_house_types).
static func keep_points() -> PackedVector2Array:
	data()
	return _keep


## A verified office part at this path's height. A generic building:part keeps its baked
## kind only when the catalogue ties that exact outline to an OSM office building.
static func modern_office(bld: Dictionary, h: float) -> Dictionary:
	if h < 25.0 or h > 55.0:
		return {}
	data()
	var office: Dictionary = _modern_offices.get(bld["p"], {})
	if office.is_empty() or bld["kind"] != office.get("kind", "office"):
		return {}
	for key in ["historic", "heritage", "protect_class"]:
		if str(bld.get(key, "")).to_lower() not in ["", "no", "0"]:
			return {}
	for key in ["start_date", "construction:year"]:
		var year := str(bld.get(key, "")).left(4)
		if year.is_valid_int() and int(year) < 1990:
			return {}
	return office


## A zone index's id from the JSON ("default" for -1).
static func zone_id(zone: int) -> String:
	return "default" if zone < 0 else str(_zones[zone][0])


## The house's family from what it shows: floor height (metres per storey, 0 unknown), height,
## footprint (`long`, `short`: its least-area box), a courtyard next to it, and the zone's own
## family (`zone_fam`, zone_family()). "" = no evidence. Floor height decides when known; shape
## is weak evidence: in a pre-war zone a long frontage is a row of kamienice, not a slab, so
## there only a very tall house reads post-war.
static func family(kind_office: bool, h: float, floor_h: float, long: float, short: float, court: bool,
		zone_fam: String = "") -> String:
	if kind_office:
		return "office"
	var d := data()
	if floor_h > 0.0:
		if floor_h >= float(d.get("floor_prewar", 3.6)):
			return "prewar"
		if floor_h <= float(d.get("floor_postwar", 3.05)):
			return "postwar"
	if zone_fam == "prewar":
		return "postwar" if h >= 40.0 else ""
	if h >= 30.0 or (long >= 45.0 and short <= 16.0 and h >= 14.0):
		return "postwar"
	if court and floor_h <= 0.0:
		return "prewar"
	return ""


## The family most of a zone's mix belongs to (by weight).
static func zone_family(zone: int) -> String:
	var d := data()
	var types: Dictionary = d.get("types", {})
	var mix: Dictionary = d.get("default_mix", {}) if zone < 0 else _zones[zone][3]
	var w := {}
	for key in mix:
		var f := str(types.get(str(key), {}).get("family", ""))
		w[f] = float(w.get(f, 0.0)) + float(mix[key])
	var best := ""
	for f in w:
		if best == "" or float(w[f]) > float(w[best]):
			best = f
	return best


## A house's type (1..15, the keys of "types"; 0 none) in zone `zone`, given its family evidence
## and a seed from its place (0..1). The zone's mix decides; evidence narrows the mix to that
## family, or falls back to the family's default where the zone has none of it.
static func pick(zone: int, fam: String, h: float, long: float, short: float, seed: float) -> int:
	var d := data()
	var types: Dictionary = d.get("types", {})
	var mix: Dictionary = d.get("default_mix", {}) if zone < 0 else _zones[zone][3]
	var total := 0.0
	var allowed: Array = []
	for key in mix:
		var t: Dictionary = types.get(str(key), {})
		if t.is_empty() or int(key) == MODERN_GLASS_OFFICE:
			continue
		if fam != "" and str(t.get("family", "")) != fam:
			continue
		allowed.append([int(key), float(mix[key])])
		total += float(mix[key])
	var picked := 0
	if allowed.is_empty() or total <= 0.0:
		var fallback: Dictionary = d.get("family_default", {})
		picked = int(fallback.get(fam if fam != "" else "prewar", "1"))
		if picked == MODERN_GLASS_OFFICE:
			picked = 11 if fam == "office" else 1
	else:
		var r := seed * total
		picked = int(allowed[-1][0])
		for a in allowed:
			r -= float(a[1])
			if r < 0.0:
				picked = int(a[0])
				break
	# A tall near-square post-war block is a point block.
	if types.has("10") and str(types.get(str(picked), {}).get("family", "")) == "postwar" and picked != 13 \
			and h >= 40.0 and long > 0.0 and long / maxf(short, 1.0) < 1.7:
		picked = 10
	return picked


## LOW_HOUSE for a building of OSM `kind`, `h` metres tall, in `zone`, 0 when it is none. Asked
## only for a building R4 leaves untyped: without a type its ground floor is drawn as shop windows
## with neon, which made shops of Jazdów's timber houses, of sheds, garages and low schools (F,
## 2026-12-22). A zone's "low" list may add kinds of its own.
static func low_type(zone: int, kind: String, h: float) -> int:
	data()
	var listed := zone >= 0 and (_zones[zone][6] as Dictionary).has(kind)
	return LOW_HOUSE if (listed and h < LISTED_MAX) or (h < LOW_MAX and LOW_KINDS.has(kind)) else 0


## A low house's wall colour from its zone's list for its kind, alpha 0 where the zone has none
## (it keeps its own colour).
static func low_wall(zone: int, kind: String, seed: float) -> Color:
	data()
	var walls: Array = (_zones[zone][6] as Dictionary).get(kind, []) if zone >= 0 else []
	if walls.is_empty():
		return Color(0, 0, 0, 0)
	return Color(str(walls[int(fposmod(seed * 7.31, 1.0) * walls.size()) % walls.size()]))


## A wall's UV2.x for type `type` (1..16) and seed 0..1, the shader's encoding (16, LOW_HOUSE, is
## row 0); 0 keeps the seed.
static func encode(type: int, seed: float) -> float:
	if type <= 0 or type > ROWS:
		return seed
	# Row 0 starts off the edge: an interpolated 1.0 can land under it and read as untyped.
	return 1.0 + (float(type % ROWS) + 0.96 * clampf(seed, 0.02 if type == ROWS else 0.0, 0.999)) / float(ROWS)


## The type a UV2.x carries (0 untyped, a landmark code or out of range).
static func decode(x: float) -> int:
	if x < 1.0 or x >= 2.0:
		return 0
	var row := clampi(int((x - 1.0) * ROWS), 0, ROWS - 1)
	return LOW_HOUSE if row == 0 else row


static func facade_seed(style: float) -> float:
	return clampf(((style - 1.0) * ROWS - decode(style) % ROWS) / 0.96, 0.0, 0.999)


## Ground storey, upper storey and bay spacing from house_facade() in building.gdshader.
static func facade_grid(style: float) -> Vector3:
	var type := decode(style)
	var row: Array = data().get("types", {}).get(str(type), {}).get("facade", [])
	if row.size() < 3:
		return Vector3.ZERO
	var seed := facade_seed(style)
	return Vector3(float(row[0]) + 0.4 * (fposmod(seed * 7.13, 1.0) - 0.5),
			float(row[1]) * (1.0 + 0.08 * (fposmod(seed * 3.31, 1.0) - 0.5)),
			float(row[2]) * (1.0 + 0.16 * (fposmod(seed * 5.71, 1.0) - 0.5)))


## The width of one window axis on a wall with this UV2.x, as house_facade() and old_town_facade() in
## building.gdshader draw it (an untyped wall as type 3, an office's part as 12). 0 where the wall has no axes.
static func bay_width(style: float) -> float:
	if style >= 2.0 or style < -1.0:
		return 0.0
	style = typed_style(style)
	if int((style - 1.0) * ROWS) == OLD_TOWN_ROW:
		return 2.2 + 0.6 * fposmod(fposmod(facade_seed(style) * 2.0, 1.0) * 5.71, 1.0)
	return facade_grid(style).z


## A wall's UV2.x as the shader reads it: one with no type is a plain house (type 3), an office's part type 12.
static func typed_style(style: float) -> float:
	if style >= 1.0:
		return style
	return 1.0 + ((12 if style <= -0.0001 else 3) + fposmod(absf(style), 1.0) * 0.95) / float(ROWS)


## The 20 numbers of house_facade()'s tables for a typed wall ([] where another function draws it).
static func facade_row(style: float) -> Array:
	if style < 1.0 or style >= 2.0 or int((style - 1.0) * ROWS) == OLD_TOWN_ROW:
		return []
	return data().get("types", {}).get(str(decode(style)), {}).get("facade", [])


## The row old_town_facade() draws (building.gdshader T_OLDTOWN).
const OLD_TOWN_ROW := 4


## The roof dress class of a type (0 generic, 1 tenement, 2 slab, 3 office).
static func rhythm(type: int) -> int:
	return int(data().get("types", {}).get(str(type), {}).get("rhythm", RHYTHM_GENERIC))


## A type's short name from the JSON ("generic" for none).
static func type_name(type: int) -> String:
	match type:
		ServiceType.ANNEX:
			return "annex"
		ServiceType.GARAGE:
			return "garage"
		ServiceType.WORKSHOP:
			return "workshop"
		ServiceType.REAR_WING:
			return "rear_wing"
	return str(data().get("types", {}).get(str(type), {}).get("name", "generic"))


## The type's wall colour for a house with seed `seed` (0..1), as linear-free sRGB Color.
static func wall(type: int, seed: float) -> Color:
	var walls: Array = data().get("types", {}).get(str(type), {}).get("walls", [])
	if walls.is_empty():
		return Color(0, 0, 0, 0)
	return Color(str(walls[int(fposmod(seed * 7.31, 1.0) * walls.size()) % walls.size()]))


## Whether an OpenStreetMap colour tag should give way to the zone's palette: empty, or a mid
## grey (the map's usual `#666666`, `gray`, `#999999`) where the zone allows the override. White
## and black tags are someone's real reading of the house and stay.
static func replaces_osm(zone: int, value: Variant) -> bool:
	var s := str(value).strip_edges().to_lower().replace("grey", "gray")
	if s == "":
		return true
	var c := Color.from_string(s, Color(0, 0, 0, 0))
	if c.a == 0.0:
		return true
	var grey_ok: bool = true if zone < 0 else bool(_zones[zone][4])
	return grey_ok and c.s < 0.12 and c.v >= 0.25 and c.v <= 0.85


## The least-area box of a footprint along one of its own edges: Vector2(long, short).
static func footprint(poly: PackedVector2Array) -> Vector2:
	var best := Vector2(INF, INF)
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() < 2.0:
			continue
		var dn := e.normalized()
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in poly:
			var r := Vector2(q.dot(dn), q.dot(Vector2(-dn.y, dn.x)))
			lo = lo.min(r)
			hi = hi.max(r)
		var size := hi - lo
		if size.x * size.y < best.x * best.y:
			best = size
	if best.x == INF:
		return Vector2.ZERO
	return Vector2(maxf(best.x, best.y), minf(best.x, best.y))


## Storeys from a baked height: tools/bake_osm.py writes h = levels * 3.3 + 1 when OSM has no
## height tag; 0 when h is not on that grid (a measured height says nothing about storeys).
static func levels_from_h(h: float) -> int:
	var lv := (h - 1.0) / 3.3
	var n := roundi(lv)
	return n if n >= 1 and absf(lv - n) < 0.02 else 0
