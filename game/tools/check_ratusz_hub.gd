extends SceneTree
## The four Metro Ratusz-Arsenał tram islands, the well house, metro entrances
## and tram passengers against the committed map, without a renderer or sector bake.
##   godot --headless --path game --script res://tools/check_ratusz_hub.gd

const RatuszHub := preload("res://scripts/ratusz_hub.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Fakes := preload("res://tools/fakes.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const Stops := preload("res://scripts/landmarks/ratusz_stops.gd")
const Pavilion := preload("res://scripts/landmarks/bar_a_boo.gd")

const MAP := "res://map/centrum.json"
## The well house and its railings, still one runtime mesh.
const MAX_TRIS := 2500
## One entrance form, at most.
const MAX_FORM_TRIS := 1200
## The tower's wall to the nearest track's centre line, at least (a tram is 2.4 m wide).
const TOWER_CLEAR := 1.7
const SHELTERS := [Vector2(-1583.1, -1217.2), Vector2(-1576.7, -1183.8),
		Vector2(-1611.3, -1255.6), Vector2(-1483.2, -1169.6), Vector2(-1492.0, -1186.0)]
## A tram car's passengers, at most (6 triangles each).
const MAX_PASSENGER_TRIS := 400

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _tris(mesh: ArrayMesh) -> int:
	if mesh == null or mesh.get_surface_count() == 0:
		return 0
	return mesh.surface_get_array_len(0) / 3


func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP))
	var platforms := _check_platforms(data)
	var hub := RatuszHub.new()
	hub.ctx = {"data": data}
	hub.build()
	_expect(hub.triangles > 0 and hub.triangles <= MAX_TRIS, "%d well-house triangles (budget %d)" % [hub.triangles, MAX_TRIS])
	var meshes := 0
	for ch in hub.get_children():
		if ch is MeshInstance3D:
			meshes += 1
	_expect(meshes == 1, "%d meshes (one draw call wanted)" % meshes)
	var hub_tris := hub.triangles
	hub.free()
	# The tower and its railings against the tracks.
	var near := RatuszHub._track_segments(data, RatuszHub.TOWER, 40.0)
	var clear := INF
	for sg: Array in near:
		clear = minf(clear, Geometry2D.get_closest_point_to_segment(RatuszHub.TOWER, sg[0], sg[1]).distance_to(RatuszHub.TOWER))
	_expect(clear - RatuszHub.TOWER_R - 0.22 >= TOWER_CLEAR, "the tower stands %.2f m from a track" % (clear - RatuszHub.TOWER_R - 0.22))
	# The entrances: the station's take the Ratusz forms, each form builds within its budget.
	var forms := {}
	for p: Dictionary in data.get("pois", []):
		if str(p.get("k", "")) == "subway_entrance" and str(p.get("st", "")) == RatuszHub.STATION:
			forms[Storefronts.metro_form(str(p["st"]), str(p.get("f", "canopy")))] = true
	for f: String in ["pavilion", "stone", "stone_steps"]:
		_expect(forms.has(f), "no %s entrance at the station" % f)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Props.add_metro_entrance(st, Transform3D.IDENTITY, f, false)
		var t := _tris(st.commit())
		_expect(t > 100 and t <= MAX_FORM_TRIS, "form %s: %d triangles" % [f, t])
	_expect(Storefronts.metro_form("Centrum", "canopy") == "tube", "Centrum lost its tubes")
	# The trams' passengers.
	var s := Models.Shape.new()
	var face := [Vector3(1.2, 1.1, -5.0), Vector3(1.2, 1.1, 5.0), Vector3(1.15, 3.2, 5.0), Vector3(1.15, 3.2, -5.0), Vector3(1, 0, 0)]
	Models.passengers(s, face, 0.1, 0.9, 0.27, 0.78, 3)
	var pt := _tris(s.mesh())
	_expect(pt > 0 and pt <= MAX_PASSENGER_TRIS, "%d passenger triangles on a 8 m band" % pt)
	print("ratusz_hub: %d platforms, %d well-house triangles, %d entrance forms, %d passenger triangles a band" %
			[platforms, hub_tris, forms.size(), pt])
	if _problems > 0:
		print("ratusz_hub: FAIL (%d)" % _problems)
		quit(1)
	else:
		print("ratusz_hub: OK")
		quit(0)


func _check_platforms(data: Dictionary) -> int:
	var map := Fakes.BuilderMap.new()
	var marks := Landmarks.new(map, data)
	var islands: Array[Dictionary] = marks.sites.filter(func(site: Dictionary) -> bool:
		return site.key == "ratusz_stops")
	_expect(islands.size() == 1, "expected one Ratusz stops site")
	if islands.is_empty():
		map.free()
		return 0
	var platforms: Array = islands[0].platforms
	_expect(platforms.size() == 4, "%d platforms found" % platforms.size())
	var mesh := MeshProbe.Recorder.new()
	marks.build(mesh, Rect2(), "ratusz_stops")
	var vaults := 0
	for p: Dictionary in platforms:
		vaults += int(p.vault)
		_expect(not Geometry2D.is_point_in_polygon(RatuszHub.TOWER, p.poly), "the well house stands on a platform")
		_expect(marks.platform_railings.has(p.poly[0]), "clear the replaced road railing at %s" % p.origin)
		if p.vault:
			_check_vault_edge(p, mesh.pos)
	_expect(vaults == 2, "%d vaulted roofs" % vaults)
	var keep := MapBuilder._open_prop_rows(data.shelters, marks.prop_free)
	for at: Vector2 in SHELTERS:
		var found := false
		for i in range(0, keep.size() - 2, 3):
			if Vector2(keep[i], keep[i + 1]).is_equal_approx(at):
				found = true
				break
		_expect(not found, "generic shelter at %s still stands" % at)
	# The sector index carries full platform outlines and landmark names, independent of the
	# sector's clipped prop set. Both paths should claim the same islands and pavilion.
	var indexed := Stops.new()
	indexed.data = {"platforms": data.platforms}
	indexed._find_ratusz_stops()
	_expect(indexed.platform_railings == marks.platform_railings, "sector index claims different platforms")
	var exported := Pavilion.new()
	exported.data = {"landmarks": data.landmarks}
	exported._find_bar_a_boo()
	var pavilion := Vector2(-2644, 146)
	_expect(marks.replaces(pavilion) and exported.sites.size() == 1
			and Geometry2D.is_point_in_polygon(pavilion, exported.sites[0].zone[0]), "the pavilion outline was not claimed")
	map.free()
	return platforms.size()


## Check the built free edge including the steel section, not just rib centres.
func _check_vault_edge(platform: Dictionary, vertices: PackedVector3Array) -> void:
	var tested := 0
	var inset := INF
	var headroom := INF
	var poly: PackedVector2Array = platform.poly
	var hall: Dictionary = Stops.RS_VAULTS[platform.stop]
	var lines := Stops.new()
	for vertex in vertices:
		var at := Vector2(vertex.x, vertex.z)
		var rel := at - (platform.origin as Vector2)
		var u := rel.dot(platform.axis)
		var v := rel.dot(platform.inward)
		if u < hall.front[0].x - 0.13 or u > hall.front[-1].x + 0.13 or vertex.y < 2.5 \
				or absf(v - lines._rs_line_at(hall.front, u)) > 0.5:
			continue
		headroom = minf(headroom, vertex.y - float(platform.h) - 0.1)
		tested += 1
		if not Geometry2D.is_point_in_polygon(at, poly):
			inset = 0.0
			break
		for i in poly.size():
			var closest := Geometry2D.get_closest_point_to_segment(at, poly[i], poly[(i + 1) % poly.size()])
			inset = minf(inset, at.distance_to(closest))
	_expect(tested > 0 and inset >= 0.35 and headroom >= 2.6,
			"vault edge at %s has %.2f m inset and %.2f m headroom" % [platform.origin, inset, headroom])
