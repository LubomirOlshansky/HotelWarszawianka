extends SceneTree
## Street details along the main line (street_details.gd, docs/design/street-details.md): the baked
## file loads, every kind is built, each 512 m cell's mesh is one surface within the triangle budget,
## the solids are only kiosks/stalls/carts, and the count is inside the budget. The placement
## against the map is tools/check_street_details.py (step `streetdetails`). No map needed (CI too).
##   godot --headless --path game --script res://tools/check_street_details.gd

const StreetDetails := preload("res://scripts/street_details.gd")
const Fakes := preload("res://tools/fakes.gd")
const MAX_TRIS_CELL := 25000
const KINDS := ["kiosk", "stall", "cafe", "planter", "column", "bollards", "ball_bollard", "cart", "post", "ticket", "bench", "heater", "shelter",
		"parking_sign", "meter"]

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


## How many sides of a drawn piece meet the ground inside its own outline instead of on it.
func _torn_sides(draw: Callable) -> int:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	draw.call(st)
	var v: PackedVector3Array = st.commit().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var feet := PackedVector2Array()
	var edges: Array[Vector2] = []
	for i in range(0, v.size(), 3):
		for k in 3:
			var a := v[i + k]
			var b := v[i + (k + 1) % 3]
			if a.y < 0.01:
				feet.append(Vector2(a.x, a.z))
				if b.y < 0.01 and v[i + (k + 2) % 3].y > 0.01:
					edges.append(Vector2(a.x + b.x, a.z + b.z) * 0.5)
	var outline := Geometry2D.convex_hull(feet)
	var torn := 0
	for mid in edges:
		var off := INF
		for k in outline.size() - 1:
			off = minf(off, mid.distance_to(Geometry2D.get_closest_point_to_segment(mid, outline[k], outline[k + 1])))
		if off > 0.01:
			torn += 1
	return torn if not edges.is_empty() else -1


func _init() -> void:
	var items := StreetDetails.load_items()
	_expect(items.size() > 0, "street_details.json has no items")
	_expect(items.size() <= StreetDetails.MAX_ITEMS, "%d items, over %d" % [items.size(), StreetDetails.MAX_ITEMS])
	for city in [Fakes.BuilderMap.new(), Fakes.PhoneMap.new()]:
		var details := StreetDetails.new()
		details.map = city
		details.build()
		# A bollard that falls is drawn in its sector instead (road_posts.gd).
		var here := items.filter(func(item: Array) -> bool: return not StreetDetails.RoadPosts.falls_apart(item[0], str(item[4])))
		_expect(details.count == here.size(), "street details build every item on the shared map without a roof grid")
		details.free()
		city.free()
	var seen := {}
	var cells := {}
	for item: Array in items:
		seen[item[0]] = true
		_expect(KINDS.has(item[0]), "unknown kind %s" % item[0])
		var key := Vector2i(int(floorf(float(item[1]) / StreetDetails.CELL)), int(floorf(float(item[2]) / StreetDetails.CELL)))
		cells[key] = int(cells.get(key, 0)) + 1
	for k: String in ["kiosk", "stall", "cafe", "planter", "post"]:
		_expect(seen.has(k), "no %s on the route" % k)
	for key: Vector2i in cells:
		_expect(int(cells[key]) <= StreetDetails.MAX_SECTOR, "cell %s holds %d items" % [key, cells[key]])
	# Build each kind once and count its triangles; a cell's total is items x that.
	var per_kind := {}
	for kind: String in KINDS:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		StreetDetails.add_item(st, kind, Transform3D.IDENTITY, "#e63946")
		var mesh := st.commit()
		_expect(mesh != null and mesh.get_surface_count() == 1, "%s is not one surface" % kind)
		if mesh != null and mesh.get_surface_count() > 0:
			per_kind[kind] = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() / 3
	_expect(_torn_sides(func(st: SurfaceTool) -> void: StreetDetails.add_item(st, "planter", Transform3D.IDENTITY, "#e63946")) == 0,
			"the round planter's sides run inside its own outline: boxes pushed through each other look torn from behind the car")
	_expect(_torn_sides(func(st: SurfaceTool) -> void:
		for size: Vector3 in [Vector3(1.2, 0.6, 0.62), Vector3(0.62, 0.6, 1.2)]:
			StreetDetails.Props.obox(st, Vector3(0, 0.3, 0), Basis.IDENTITY, size, Color.GRAY)) > 0, "two crossed boxes pass as one shell")
	var worst := {}
	for item: Array in items:
		var key := Vector2i(int(floorf(float(item[1]) / StreetDetails.CELL)), int(floorf(float(item[2]) / StreetDetails.CELL)))
		worst[key] = int(worst.get(key, 0)) + int(per_kind.get(item[0], 0))
	var max_tris := 0
	for key: Vector2i in worst:
		max_tris = maxi(max_tris, int(worst[key]))
		_expect(int(worst[key]) <= MAX_TRIS_CELL, "cell %s has %d triangles, over %d" % [key, worst[key], MAX_TRIS_CELL])
	print("street_details: %d items, %d cells, busiest cell %d triangles" % [items.size(), cells.size(), max_tris])
	if _problems > 0:
		print("street_details: FAIL (%d)" % _problems)
		quit(1)
	else:
		print("street_details: OK")
		quit(0)
