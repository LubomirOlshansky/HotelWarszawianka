extends SceneTree
## The petrol stations' layouts (game/data/fuel_stations.json) and what fuel.gd builds from them:
##  - each row names a fuel poi of the map and that poi's chain, and draws only invented words;
##  - columns and pumps stand on an island under a canopy a van can pass under;
##  - nothing solid stands in a street, and no gap between two solids is one a car noses into and jams;
##  - every column, pump, pylon and shop wall is really solid once built, and a car driven along
##    the row's routes, both sides of every pump, touches nothing: no wall under the open canopy.
##
##   godot --headless --path game --script res://tools/check_fuel_stations.gd

const Landmarks := preload("res://scripts/landmarks.gd")
const Fuel := preload("res://scripts/landmarks/fuel.gd")
const Catalogue := preload("res://scripts/chain_catalogue.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const CheckPlaces := preload("res://tools/check_places.gd")
const Fakes := preload("res://tools/fakes.gd")

const KEYS := ["poi", "chain", "address", "state", "origin", "east", "replace", "forecourt", "canopies", "columns",
		"islands", "pylons", "prices", "routes"]
const STREETS := ["primary", "secondary", "tertiary", "residential", "unclassified", "living_street", "trunk"]
const CLEARANCE := 4.0  # under a canopy, metres
const CAR := Vector2(4.0, 1.8)  # car.gd's collision box: length, width
const GAP := 0.3  # room the car keeps on every side
const CAR_TOP := 1.4
const STEP := 0.5
## A gap a car's nose enters but the car can't leave: the first play test wedged between two planters
## 2 m apart and was towed (PR #1930). Narrower stops the bumper, wider lets the car through.
const TRAP := Vector2(1.7, 2.4)
const PUMP_REACH := 4.0  # from a pump to the middle of the lane beside it (two cars fit between islands)

var problems: Array[String] = []


## Takes a site's triangles and drops them: only the colliders matter here.
class Sink extends RefCounted:
	func set_color(_c: Color) -> void: pass
	func set_normal(_n: Vector3) -> void: pass
	func set_uv(_u: Vector2) -> void: pass
	func set_uv2(_u: Vector2) -> void: pass
	func add_vertex(_v: Vector3) -> void: pass


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var city: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var deny: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var rows := Fuel.fuel_rows()
	if not (city is Dictionary and deny is Dictionary) or rows.is_empty():
		print("check_fuel_stations: no map, denylist or stations to read")
		quit(1)
		return
	var names: Array[String] = []
	names.assign(deny["names"] + deny["rejected"])
	var map := Fakes.BuilderMap.new()
	var marks = Landmarks.new(map, city)
	var routes := 0
	for key: String in rows:
		var row: Dictionary = rows[key]
		var missing := KEYS.filter(func(k: String) -> bool: return not row.has(k))
		if not missing.is_empty():
			_fail(key, "lacks %s" % ", ".join(missing))
			continue
		_check_identity(key, row, city, names)
		_check_layout(key, row)
		_check_streets(key, row, city)
		map._wall_faces = PackedVector3Array()
		marks.build(Sink.new(), Rect2(), key)
		_check_built(key, row, _footprints(row, map._wall_faces))
		routes += (row["routes"] as Array).size()
	map.free()
	for p in problems:
		print("  problem: ", p)
	if problems.is_empty():
		print("check_fuel_stations: OK (%d stations, %d routes driven)" % [rows.size(), routes])
	else:
		print("check_fuel_stations: %d problems" % problems.size())
	quit(0 if problems.is_empty() else 1)


func _fail(key: String, what: String) -> void:
	problems.append("%s: %s" % [key, what])


func _check_identity(key: String, row: Dictionary, city: Dictionary, names: Array[String]) -> void:
	var chain := str(row["chain"])
	var pois: Array = (city["pois"] as Array).filter(func(p: Dictionary) -> bool: return p["k"] == "fuel" and str(p.get("id")) == str(row["poi"]))
	if pois.size() != 1:
		_fail(key, "poi %s is no fuel poi of the map" % row["poi"])
	elif str(pois[0].get("c")) != chain:
		_fail(key, "is drawn as %s, but its poi is %s" % [chain, pois[0].get("c")])
	elif Fuel.fuel_world(row, Vector2.ZERO).distance_to(Vector2(pois[0]["x"], pois[0]["z"])) > 60.0:
		_fail(key, "stands more than 60 m from its poi")
	if not Catalogue.has(chain):
		_fail(key, "names no catalogue chain (%s)" % chain)
	var words: Array[String] = []
	for p: Array in row["prices"]:
		words.append_array([str(p[0]), str(p[1])])
	for c: Dictionary in row["columns"]:
		words.append(str(c["bay"]))
	for side: Array in (row.get("shop", {}) as Dictionary).get("sides", {}).values():
		for part: Array in side:
			if part[0] == "board":
				words.append_array([str(part[5]), str(part[6])])
	for w in words:
		if PixelFont.missing(w) != "":
			_fail(key, "the sign font lacks a letter of '%s'" % w)
		if CheckPlaces._deny_hit(w, names) != "":
			_fail(key, "'%s' carries a real name" % w)


func _check_layout(key: String, row: Dictionary) -> void:
	for k: Dictionary in row["canopies"]:
		if float(k["soffit"]) < CLEARANCE or float(k["top"]) <= float(k["soffit"]):
			_fail(key, "a canopy at %.1f m leaves less than %.1f m under it" % [k["soffit"], CLEARANCE])
	var solids := Fuel.fuel_solids(row)
	for i in solids.size():
		var ring: PackedVector2Array = solids[i][1]
		if solids[i][0] in ["column", "pump"]:
			if not (row["canopies"] as Array).any(func(k: Dictionary) -> bool: return _inside(ring, k["rect"])):
				_fail(key, "a %s at %s stands outside every canopy" % [solids[i][0], _mid(ring)])
			if not (row["islands"] as Array).any(func(k: Dictionary) -> bool: return _inside(ring, _island_rect(k))):
				_fail(key, "a %s at %s stands off its island" % [solids[i][0], _mid(ring)])
		for j in range(i + 1, solids.size()):
			if not Geometry2D.intersect_polygons(ring, solids[j][1]).is_empty():
				_fail(key, "a %s and a %s overlap at %s" % [solids[i][0], solids[j][0], _mid(ring)])
			var span := _gap(ring, solids[j][1])
			var gap := span[0].distance_to(span[1])
			if gap > TRAP.x and gap < TRAP.y and not _filled(span, solids, [i, j]):
				_fail(key, "the %.1f m gap between a %s and a %s at %s traps a car" % [gap, solids[i][0], solids[j][0], _mid(ring)])
	# Every pump has a driven lane on both sides.
	for isle: Dictionary in row["islands"]:
		var along := Vector2(1, 0) if isle["along"] == "u" else Vector2(0, 1)
		for d: float in isle["pumps"]:
			var at: Vector2 = Vector2(isle["at"][0], isle["at"][1]) + along * d
			var served := {}
			for route: Array in row["routes"]:
				for n in route.size() - 1:
					var a := Vector2(route[n][0], route[n][1])
					var b := Vector2(route[n + 1][0], route[n + 1][1])
					var q := Geometry2D.get_closest_point_to_segment(at, a, b)
					if absf((b - a).normalized().dot(along)) > 0.9 and q.distance_to(at) < PUMP_REACH:
						served[signf((q - at).dot(along.orthogonal()))] = true
			if served.size() < 2:
				_fail(key, "the pump at %s has a route on %d of its 2 sides" % [at, served.size()])


func _check_streets(key: String, row: Dictionary, city: Dictionary) -> void:
	var rings := []
	for s: Array in Fuel.fuel_solids(row):
		var ring := PackedVector2Array()
		for p: Vector2 in s[1]:
			ring.append(Fuel.fuel_world(row, p))
		rings.append([s[0], ring])
	var near := Rect2(Fuel.fuel_world(row, Vector2.ZERO), Vector2.ZERO).grow(120.0)
	for road: Dictionary in city["roads"]:
		if not str(road["k"]) in STREETS:
			continue
		var p: Array = road["p"]
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			if not near.intersects(Rect2(a, Vector2.ZERO).expand(b).grow(1.0)) or a.distance_to(b) < 0.01:
				continue
			var side := (b - a).normalized().orthogonal() * float(road["w"]) * 0.5
			var strip := PackedVector2Array([a - side, b - side, b + side, a + side])
			for r: Array in rings:
				if not Geometry2D.intersect_polygons(strip, r[1]).is_empty():
					_fail(key, "a %s stands in the street %s" % [r[0], road["name"]])


## The built colliders a car can touch, as segments of the row's frame.
func _footprints(row: Dictionary, faces: PackedVector3Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var o := Fuel.fuel_world(row, Vector2.ZERO)
	var a := Fuel.fuel_world(row, Vector2(1, 0)) - o
	var b := Fuel.fuel_world(row, Vector2(0, 1)) - o
	for i in range(0, faces.size() - 2, 3):
		var low := minf(faces[i].y, minf(faces[i + 1].y, faces[i + 2].y))
		var high := maxf(faces[i].y, maxf(faces[i + 1].y, faces[i + 2].y))
		if low > CAR_TOP or high < 0.2:
			continue
		var pts := PackedVector2Array()
		for k in 3:
			var d := Vector2(faces[i + k].x, faces[i + k].z) - o
			pts.append(Vector2(d.dot(a), d.dot(b)))
		for e: Array in [[0, 1], [1, 2]]:
			if pts[e[0]].distance_to(pts[e[1]]) > 0.01:
				out.append(PackedVector2Array([pts[e[0]], pts[e[1]]]))
	return out


func _check_built(key: String, row: Dictionary, walls: Array[PackedVector2Array]) -> void:
	# A car driven straight at each solid from every side meets its wall.
	for s: Array in Fuel.fuel_solids(row):
		var ring: PackedVector2Array = s[1]
		for i in ring.size():
			var m := (ring[i] + ring[(i + 1) % ring.size()]) * 0.5
			var inward := (_mid(ring) - m).normalized() * 0.1
			if not walls.any(func(w: PackedVector2Array) -> bool: return Geometry2D.segment_intersects_segment(m - inward, m + inward, w[0], w[1]) != null):
				_fail(key, "the %s at %s is not solid" % [s[0], _mid(ring)])
				break
	for n in (row["routes"] as Array).size():
		var hit := _drive(row["routes"][n], walls)
		if hit != Vector2.INF:
			_fail(key, "a car on route %d hits something at %s" % [n, hit])


## Drives the car box along a route; where it first touches a wall, or INF.
func _drive(route: Array, walls: Array[PackedVector2Array]) -> Vector2:
	for i in route.size() - 1:
		var a := Vector2(route[i][0], route[i][1])
		var b := Vector2(route[i + 1][0], route[i + 1][1])
		var d := (b - a).normalized()
		var e := d.orthogonal() * (CAR.y * 0.5 + GAP)
		var l := d * (CAR.x * 0.5 + GAP)
		for k in ceili(a.distance_to(b) / STEP) + 1:
			var c := a.move_toward(b, k * STEP)
			var box := PackedVector2Array([c - l - e, c + l - e, c + l + e, c - l + e])
			for w in walls:
				if Geometry2D.is_point_in_polygon(w[0], box) or not Geometry2D.intersect_polyline_with_polygon(w, box).is_empty():
					return c
	return Vector2.INF


## The shortest line between two rings.
static func _gap(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var best := PackedVector2Array([Vector2.ZERO, Vector2.INF])
	for pair: Array in [[a, b], [b, a]]:
		for p: Vector2 in pair[0]:
			for i in (pair[1] as PackedVector2Array).size():
				var q := Geometry2D.get_closest_point_to_segment(p, pair[1][i], pair[1][(i + 1) % pair[1].size()])
				if p.distance_to(q) < best[0].distance_to(best[1]):
					best = PackedVector2Array([p, q])
	return best


## Whether a third solid stands in that gap (the pump between a column and the bar at its island's end).
static func _filled(span: PackedVector2Array, solids: Array, ends: Array) -> bool:
	for k in solids.size():
		if k in ends:
			continue
		for wide in Geometry2D.offset_polygon(solids[k][1], 0.4):
			if not Geometry2D.intersect_polyline_with_polygon(span, wide).is_empty():
				return true
	return false


static func _island_rect(isle: Dictionary) -> Array:
	var half := Vector2(isle["length"], isle["width"]) * 0.5
	if isle["along"] != "u":
		half = Vector2(half.y, half.x)
	return [isle["at"][0] - half.x, isle["at"][0] + half.x, isle["at"][1] - half.y, isle["at"][1] + half.y]


static func _inside(ring: PackedVector2Array, r: Array) -> bool:
	for p in ring:
		if p.x < r[0] or p.x > r[1] or p.y < r[2] or p.y > r[3]:
			return false
	return true


static func _mid(ring: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for p in ring:
		c += p
	return (c / ring.size()).snappedf(0.1)
