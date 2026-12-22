extends SceneTree
## RF4's roof shapes (scripts/osm_roofs.gd, docs/design/roofs.md): a plain rectangle gets a
## gable (two slopes, two vertical ends), a square a hip, a trapezoid a hip; a concave, big,
## tall, narrow or flat-kind footprint stays flat; every slope faces up, the ridge is the rise,
## the eave is 0, and the slopes and ends together cover the footprint exactly once.
##   godot --headless --path game --script res://tools/check_osm_roofs.gd

var failed := 0


func _initialize() -> void:
	var rect := PackedVector2Array([Vector2(0, 0), Vector2(16, 0), Vector2(16, 8), Vector2(0, 8)])
	var g := OsmRoofs.shape(rect, 9.0, "yes")
	_expect(not g.is_empty(), "rectangle takes a roof")
	_expect((g["gables"] as Array).size() == 2, "rectangle: two gable ends, got %d" % (g["gables"] as Array).size())
	_expect((g["roof"] as Array).size() == 4, "rectangle: two slopes of two triangles, got %d" % (g["roof"] as Array).size())
	_cover(g, rect, "rectangle")
	var square := PackedVector2Array([Vector2(0, 0), Vector2(9, 0), Vector2(9, 9), Vector2(0, 9)])
	var s := OsmRoofs.shape(square, 7.0, "house")
	_expect(not s.is_empty() and (s["gables"] as Array).is_empty(), "square is a hip, no gable ends")
	_cover(s, square, "square")
	var trap := PackedVector2Array([Vector2(0, 0), Vector2(18, 0), Vector2(15, 9), Vector2(3, 9)])
	var t := OsmRoofs.shape(trap, 8.0, "apartments")
	_expect(not t.is_empty(), "trapezoid takes a roof")
	_cover(t, trap, "trapezoid")
	# The H03 footprint from the map (translated to the origin) used to put a ridge outside.
	var skewed := PackedVector2Array([Vector2.ZERO, Vector2(12.1, -2.0), Vector2(17.8, 11.8), Vector2(6.8, 16.3)])
	var fixed := OsmRoofs.shape(skewed, 10.9, "apartments", true)
	_expect(not fixed.is_empty() and fixed["gables"].is_empty(), "skewed four-sided plan takes a hip")
	_cover(fixed, skewed, "H03 skewed footprint")
	_expect(_ridge_inside(fixed, skewed), "skewed roof ridge is inside the footprint")
	_pilot_gate(skewed)
	for plain: PackedVector2Array in [rect, square]:
		_cover(OsmRoofs.shape(plain, 9.0, "yes", true), plain, "fitted rectangle")
	var ell := PackedVector2Array([Vector2(0, 0), Vector2(16, 0), Vector2(16, 6), Vector2(6, 6), Vector2(6, 14), Vector2(0, 14)])
	_expect(OsmRoofs.shape(ell, 9.0, "yes").is_empty(), "an L stays flat")
	var big := PackedVector2Array([Vector2(0, 0), Vector2(40, 0), Vector2(40, 20), Vector2(0, 20)])
	_expect(OsmRoofs.shape(big, 9.0, "yes").is_empty(), "a big footprint stays flat")
	_expect(OsmRoofs.shape(rect, 30.0, "yes").is_empty(), "a tall one stays flat")
	_expect(OsmRoofs.shape(rect, 2.5, "yes").is_empty(), "a low one stays flat")
	_expect(OsmRoofs.shape(rect, 9.0, "office").is_empty(), "an office stays flat")
	var flat := OsmRoofs.shape(rect, 20.0, "apartments")
	_expect(not flat.has("roof") and not flat.has("gables") and not flat.has("rise"),
			"a flat pilot tenement has no ridge or slope geometry")
	var thin := PackedVector2Array([Vector2(0, 0), Vector2(30, 0), Vector2(30, 3), Vector2(0, 3)])
	_expect(OsmRoofs.shape(thin, 9.0, "yes").is_empty(), "a passage stays flat")
	var low := OsmRoofs.shape(rect, 4.0, "yes")
	_expect(not low.is_empty() and float(low["rise"]) <= 4.0 - OsmRoofs.MIN_EAVE + 0.001, "the eave keeps its height")
	if failed == 0:
		print("check_osm_roofs: OK")
	quit(0 if failed == 0 else 1)


## The slopes and ends cover the footprint once (their plan areas add up), the slopes face up
## and the ridge is `rise` high.
func _cover(shape: Dictionary, poly: PackedVector2Array, what: String) -> void:
	var rise := float(shape["rise"])
	var top := 0.0
	var plan := 0.0
	for tri: Array in shape["roof"]:
		var n := ((tri[1] - tri[0]) as Vector3).cross((tri[2] - tri[0]) as Vector3)
		if n.length() > 0.0001:
			n = n.normalized()
			if n.y < 0.0:
				n = -n
			_expect(n.y > 0.3, what + ": a slope faces up")
			_expect(n.y < 0.9999, what + ": a ridge is backed by a pitched surface")
		for k in 3:
			var v: Vector3 = tri[k]
			top = maxf(top, v.y)
			_expect(v.y > -0.001, what + ": nothing under the eave")
		plan += absf(Vector2((tri[1] - tri[0]).x, (tri[1] - tri[0]).z).cross(Vector2((tri[2] - tri[0]).x, (tri[2] - tri[0]).z))) * 0.5
	_expect(absf(top - rise) < 0.001, what + ": the ridge is the rise")
	var area := absf(OsmRoofs._area(poly))
	_expect(absf(plan - area) < area * 0.01, what + ": slopes cover the footprint (%.1f of %.1f)" % [plan, area])


## H03 is keyed to the houses pilot: the same outline is fitted when it stands in the district,
## and outside keeps the ordinary roof, its ridge the whole length of the least-area box (the
## overhang H03 reported).
func _pilot_gate(poly: PackedVector2Array) -> void:
	var inside := _moved(poly, Vector2(-740, 980))
	var outside := _moved(poly, Vector2(2088.7, -94.4))  # where the map has it
	_expect(not HouseTypes.district_at(HouseTypes.outline_bounds(inside).get_center()).is_empty(), "the test spot is in the pilot")
	_expect(HouseTypes.district_at(HouseTypes.outline_bounds(outside).get_center()).is_empty(), "the map's spot is outside the pilot")
	var fitted := OsmRoofs.mapped(inside, 10.9, "apartments")
	_expect(fitted == OsmRoofs.shape(inside, 10.9, "apartments", true) and (fitted["gables"] as Array).is_empty()
			and _ridge_inside(fitted, inside), "in the pilot a skewed plan takes the fitted hip")
	var legacy := OsmRoofs.mapped(outside, 10.9, "apartments")
	_expect(legacy == OsmRoofs.shape(outside, 10.9, "apartments"), "outside the pilot the roof is the ordinary one")
	var box := OsmRoofs._box(outside)
	var reach := 0.0
	for tri: Array in legacy["roof"] + legacy["gables"]:
		for v: Vector3 in tri:
			if v.y > 0.0:
				reach = maxf(reach, Vector2(v.x, v.z).distance_to(box["centre"]))
	_expect(absf(reach - float(box["length"]) * 0.5) < 0.01, "outside the pilot the ridge is not clamped")
	_expect(not _ridge_inside(legacy, outside), "outside the pilot the ridge keeps its old overhang")


func _moved(poly: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in poly:
		out.append(q + by)
	return out


func _ridge_inside(shape: Dictionary, poly: PackedVector2Array) -> bool:
	for tri: Array in shape["roof"] + shape["gables"]:
		for v: Vector3 in tri:
			if v.y <= 0.0:
				continue
			var at := Vector2(v.x, v.z)
			var inside := Geometry2D.is_point_in_polygon(at, poly)
			for i in poly.size():
				inside = inside or at.distance_to(Geometry2D.get_closest_point_to_segment(
						at, poly[i], poly[(i + 1) % poly.size()])) <= 0.01
			if not inside:
				return false
	return true


func _expect(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		if failed <= 10:
			print("check_osm_roofs: FAIL: ", what)
