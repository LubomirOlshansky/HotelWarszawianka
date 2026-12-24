extends SceneTree
## Monuments and plaques (monuments.gd, tools/bake_monuments.py): the baked file loads, every kind is
## known and builds as one surface, the count is within its limit, and a 512 m cell with the park
## pieces and the monuments together stays within park_details' triangle budget. Generic
## monuments also stay out of hand-built landmark zones on the committed map.
##   godot --headless --path game --quit-after 600 --script res://tools/check_monuments.gd -- --nosave

const Fakes := preload("res://tools/fakes.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Monuments := preload("res://scripts/monuments.gd")
const ParkDetails := preload("res://scripts/park_details.gd")
const PlacPieciuRogow := preload("res://scripts/plac_pieciu_rogow.gd")
const MAX_TRIS_CELL := 60000
## Wall plaques are fixtures on the host building. tools/check_monuments.py checks their wall fit.
const SITE_ALLOWED_KINDS := ["plaque"]
## Generic statues that stand in a church or block zone but have no hand-built twin (checked
## 2026-12-20: the landmark scripts model no statue at these spots). Add a name only after that check.
const SITE_ALLOWED_NAMES := ["Jan Paweł II", "Św. Faustyna", "Melchior Wańkowicz", "Sokrates Starynkiewicz", "Broń Polski Podziemnej", "Demonstracja 13 listopada 1904 r."]

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _tris(kind: String, monument: bool) -> int:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if monument:
		Monuments.add_item(st, kind, Transform3D.IDENTITY, "#4a4f46")
	else:
		ParkDetails.add_item(st, kind, Transform3D.IDENTITY, "#c8282a")
	var mesh := st.commit()
	_expect(mesh != null and mesh.get_surface_count() == 1, "%s is not one surface" % kind)
	if mesh == null or mesh.get_surface_count() == 0:
		return 0
	return mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() / 3


## Use the runtime's own site polygons so changes to a site's footprint reach this check.
func _check_ownership(items: Array) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	_expect(data is Dictionary, "map/centrum.json missing or unreadable")
	if not data is Dictionary:
		return
	var map := Fakes.BuilderMap.new()
	var bounds: Array = data["bounds"]
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var marks := Landmarks.new(map, data)
	_expect(not marks.sites.is_empty(), "no landmark sites on the map")
	for item: Array in items:
		if item.size() != 6 or item[0] in SITE_ALLOWED_KINDS or item[5] in SITE_ALLOWED_NAMES:
			continue
		var p := Vector2(float(item[1]), float(item[2]))
		for site: Dictionary in marks.sites:
			if not (site["box"] as Rect2).has_point(p):
				continue
			for zone: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(p, zone):
					_expect(false, "%s at %s is in landmark zone %s" % [item[5], p, site["key"]])
					break
		# The hand-built egg is a runtime place prop with its own collider.
		for prop: Array in PlacPieciuRogow.ITEMS:
			if prop[0] == "egg":
				var egg := Vector2(float(prop[1]), float(prop[2]))
				_expect(p.distance_to(egg) > 1.0, "%s at %s overlaps the Pięciu Rogów egg" % [item[5], p])
	map.free()  # a Node3D stand-in (fakes.gd BuilderMap), not in the tree: free it or the run leaks 3 objects


func _initialize() -> void:
	var items := Monuments.load_items()
	_expect(items.size() > 0, "monuments.json has no items")
	_expect(items.size() <= Monuments.MAX_ITEMS, "%d items, over %d" % [items.size(), Monuments.MAX_ITEMS])
	_check_ownership(items)
	var per_kind := {}
	for kind: String in Monuments.KINDS:
		per_kind[kind] = _tris(kind, true)
	var park_kinds: Array = ParkDetails.WATER_KINDS + ParkDetails.PLAY_KINDS + ParkDetails.LIFE_KINDS
	var park_tris := {}
	for kind: String in park_kinds:
		park_tris[kind] = _tris(kind, false)
	var cells := {}
	var counts := {}
	for item: Array in items:
		_expect(item.size() == 6, "item %s is not [kind, x, z, yaw, colour, name]" % [item])
		_expect(Monuments.known(item[0]), "unknown kind %s" % item[0])
		counts[item[0]] = int(counts.get(item[0], 0)) + 1
		var key := Vector2i(int(floorf(float(item[1]) / ParkDetails.CELL)), int(floorf(float(item[2]) / ParkDetails.CELL)))
		cells[key] = int(cells.get(key, 0)) + int(per_kind.get(item[0], 0))
	for item: Array in ParkDetails.load_items():
		var key := Vector2i(int(floorf(float(item[1]) / ParkDetails.CELL)), int(floorf(float(item[2]) / ParkDetails.CELL)))
		cells[key] = int(cells.get(key, 0)) + int(park_tris.get(item[0], 0))
	var max_tris := 0
	for key: Vector2i in cells:
		max_tris = maxi(max_tris, int(cells[key]))
		_expect(int(cells[key]) <= MAX_TRIS_CELL, "cell %s has %d triangles, over %d" % [key, cells[key], MAX_TRIS_CELL])
	print("monuments: %d items %s, %d cells, busiest cell %d triangles (with the park pieces)" % [items.size(), counts, cells.size(), max_tris])
	if _problems > 0:
		print("monuments: FAIL (%d)" % _problems)
		quit(1)
	else:
		print("monuments: OK")
		quit(0)
