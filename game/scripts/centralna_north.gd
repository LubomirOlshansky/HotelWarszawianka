extends "res://scripts/place.gd"
## Dworzec Centralny's north bus terminus: two orange canopies and their furniture on the map's
## islands. The daytime geometry shares the sector's actors mesh. One night mesh holds the
## edge strips and displays, switched by the city clock. All dressing is drive-through.

const Props := preload("res://scripts/props.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const SEARCH_AREA := Rect2(-1500.0, 495.0, 150.0, 65.0)
const STEEL := Color("#d4782a")
const GLASS := Color("#b9c7cc")
const PANEL := Color("#2d3236")
const PAPER := Color("#e8eaeb")
const BENCH_WOOD := Color("#8a6a48")
const BIN := Color("#3a3e42")
const YELLOW := Color("#f1c40f")
const RED := Color("#c0392b")
const STRIP := Color("#e6f0ff")
const POST_GAP := 6.5
const POST_END_MARGIN := 1.25
const WEST_INSET := 12.0
const EAST_INSET := 10.0
const ROOF_TOP := 3.6
const ROOF_FALL := 0.01
const EDGE_HEIGHT := 3.5
const EDGE_DEPTH := 0.35

## Twelve world positions at platform height, ordered north island then south, west to east.
var WAIT_POINTS: Array[Vector3] = []


class Island:
	var centroid: Vector2
	var direction: Vector2
	var centre: Vector2
	var west: float
	var east: float
	var curb_height: float
	var top: float

	func at(distance: float) -> Vector3:
		var point := centre + direction * distance
		return Vector3(point.x, top, point.y)


func build() -> void:
	var islands: Array[Island] = []
	var data: Dictionary = ctx.get("data", {})
	for platform: Dictionary in data.get("platforms", []):
		var island := _survey(platform)
		if island != null:
			islands.append(island)
	islands.sort_custom(func(a: Island, b: Island) -> bool: return a.centroid.y < b.centroid.y)
	var solid := SurfaceTool.new()
	solid.begin(Mesh.PRIMITIVE_TRIANGLES)
	var night := SurfaceTool.new()
	night.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Use the engine's octagonal cylinder as the template for all steel poles.
	var cylinder := CylinderMesh.new()
	cylinder.radial_segments = 8
	cylinder.rings = 0
	cylinder.height = 1.0
	var pole: Array = cylinder.get_mesh_arrays()
	for i in islands.size():
		var island := islands[i]
		var point := island.centre
		island.top = map.ground_height(point.x, point.y) + island.curb_height
		# The drawn platform is a level slab with an extra top layer. Use its finished height
		# where available so the furniture and waiting points sit flush on the actual surface.
		var slab: float = map.platform_top(point.x, point.y)
		if not is_nan(slab):
			island.top = slab
		_build_island(solid, night, pole, island, i == 1)
	if not islands.is_empty():
		# The roof crosses the sector boundary. Its north-east end shares the station's
		# existing shadow-casting batch, so the day dressing adds no draw item.
		var north := islands[0]
		var end := north.at(north.east - EAST_INSET)
		pour(solid.commit(), true, "CentralnaNorthDressing", Vector2(end.x, end.z))
		var lights := MeshInstance3D.new()
		lights.name = "CentralnaNorthLights"
		lights.mesh = night.commit()
		lights.material_override = _Models.material()
		lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lights.visible = false
		lights.add_to_group(&"night_lights")
		part(lights)
	tris = total_triangles()
	print("centralna_north: %d pieces, %d tris" % [count, tris])


## Area centroid for selection. The principal direction of the edge vectors is dominated by
## the two long sides, so rounded tips and extra survey points do not steer the canopy.
static func _survey(platform: Dictionary) -> Island:
	var flat: Array = platform["p"]
	if flat.size() < 6:
		return null
	var origin := Vector2(flat[0], flat[1])
	var points := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		points.append(Vector2(flat[i], flat[i + 1]) - origin)
	var area_twice := 0.0
	var moment := Vector2.ZERO
	var xx := 0.0
	var xz := 0.0
	var zz := 0.0
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var cross := a.cross(b)
		area_twice += cross
		moment += (a + b) * cross
		var edge := b - a
		xx += edge.x * edge.x
		xz += edge.x * edge.y
		zz += edge.y * edge.y
	if is_zero_approx(area_twice):
		return null
	var area_centre := moment / (3.0 * area_twice)
	if not SEARCH_AREA.has_point(origin + area_centre):
		return null
	var angle := 0.5 * atan2(2.0 * xz, xx - zz)
	var axis := Vector2.from_angle(angle)
	var across := axis.orthogonal()
	var west := INF
	var east := -INF
	var side_min := INF
	var side_max := -INF
	for i in points.size():
		var a := points[i] - area_centre
		var b := points[(i + 1) % points.size()] - area_centre
		var along_a := a.dot(axis)
		var along_b := b.dot(axis)
		west = minf(west, along_a)
		east = maxf(east, along_a)
		# Find both edges where the perpendicular through the centroid crosses the polygon.
		if (along_a <= 0.0) != (along_b <= 0.0):
			var side := a.lerp(b, -along_a / (along_b - along_a)).dot(across)
			side_min = minf(side_min, side)
			side_max = maxf(side_max, side)
	if east - west <= 100.0:
		return null
	var island := Island.new()
	island.centroid = origin + area_centre
	island.centre = island.centroid + across * ((side_min + side_max) * 0.5)
	island.direction = axis
	island.west = west
	island.east = east
	island.curb_height = float(platform["h"])
	return island


## A continuous roof over a centred row of 6.5 m bays. Both islands face the carriageway between
## them, with benches in front of the centre posts and waiting points across from the benches.
func _build_island(solid: SurfaceTool, night: SurfaceTool, pole: Array, island: Island, southern: bool) -> void:
	var start := island.west + WEST_INSET
	var finish := island.east - EAST_INSET
	var length := finish - start
	var width := 5.6 if southern else 4.6
	var east := Vector3(island.direction.x, 0.0, island.direction.y)
	var road := east.cross(Vector3.UP) * (-1.0 if southern else 1.0)
	var sign_basis := Basis(Vector3.UP.cross(road), Vector3.UP, road)
	var bench_basis := sign_basis.rotated(Vector3.UP, PI)

	_roof(solid, night, island.at(start), island.at(finish), road, width)

	# Keep the end posts and their timetable faces away from the curved platform tips.
	var posts := floori((length - 2.0 * POST_END_MARGIN) / POST_GAP) + 1
	var first := start + (length - (posts - 1) * POST_GAP) * 0.5
	var arm := width * 0.5 - 0.1
	var rise := arm * tan(deg_to_rad(8.0))
	for i in posts:
		var foot := island.at(first + i * POST_GAP)
		_pole(solid, pole, foot, 0.25, 3.4, STEEL)
		var centre := foot + Vector3.UP * (EDGE_HEIGHT - rise - 0.08 - arm * ROOF_FALL)
		for side: float in [-1.0, 1.0]:
			var end := centre + road * (arm * side) + Vector3.UP * rise
			Props.beam(solid, centre, end, 0.2, 0.3, STEEL)
		count += 3
		if i % 2 == 0:
			_timetable(solid, night, pole, foot + east * 0.55, sign_basis)

	for i in 3:
		var post := 3 + i * 5
		var foot := island.at(first + post * POST_GAP) + road * 0.52
		Props.add_stop_bench(solid, Transform3D(bench_basis, foot), BENCH_WOOD)
		count += 1
	for i in [1, posts - 2]:
		var foot := island.at(first + (float(i) + 0.5) * POST_GAP)
		_bin(solid, foot, sign_basis)
	for i in 6:
		WAIT_POINTS.append(island.at(first + (1.5 + i * 3.0) * POST_GAP) - road * 0.65)
	_stop_sign(solid, pole, island.at(island.west + 4.5), sign_basis)
	if southern:
		_ticket_machine(solid, night, island.at(island.west + 8.0), sign_basis)


## The glass sits between the fascia beams, falling 1% toward the road. The strip's emitting
## face tilts out and down from the bottom of the fascia so it reads from street level.
func _roof(solid: SurfaceTool, night: SurfaceTool, west: Vector3, east: Vector3, road: Vector3, width: float) -> void:
	var glass_edges := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		var fall := (width - 0.2) * ROOF_FALL if side > 0.0 else 0.0
		var outward := road * side
		var glass_offset := outward * (width * 0.5 - 0.1) + Vector3.UP * (ROOF_TOP - fall)
		glass_edges.append(west + glass_offset)
		glass_edges.append(east + glass_offset)
		var soffit := outward * (width * 0.5 - 0.1) + Vector3.UP * (EDGE_HEIGHT - fall)
		Props.beam(solid, west + soffit, east + soffit, 0.2, EDGE_DEPTH, STEEL)
		var upper := soffit + outward * 0.085 - Vector3.UP * (EDGE_DEPTH * 0.5 + 0.005)
		var lower := upper - (outward + Vector3.UP).normalized() * 0.15
		_quad(night, west + upper, east + upper, east + lower, west + lower,
				(outward - Vector3.UP).normalized(), STRIP, Props.LIT_SIGN)
	var normal := (Vector3.UP + road * ROOF_FALL).normalized()
	_quad(solid, glass_edges[0], glass_edges[1], glass_edges[3], glass_edges[2], normal, GLASS)
	_quad(solid, glass_edges[0], glass_edges[1], glass_edges[3], glass_edges[2], -normal, GLASS)
	count += 5


## The sign's pale face has a separate emissive surface shared with the strips.
func _timetable(solid: SurfaceTool, night: SurfaceTool, pole: Array, foot: Vector3, basis: Basis) -> void:
	var centre := foot + Vector3.UP * 1.55
	_pole(solid, pole, foot, 0.1, 1.2, PANEL)
	Props.obox(solid, centre - basis.z * 0.0125, basis, Vector3(0.6, 1.2, 0.055), PANEL)
	Props.obox(solid, centre + basis.z * 0.0275, basis, Vector3(0.54, 1.12, 0.025), PAPER)
	_face(night, centre + basis.z * 0.043, basis, 0.54, 1.12, PAPER, Props.LIT_SIGN)
	count += 1


## Four box sections leave a slot in the front of the bin, with a dark face behind it.
func _bin(st: SurfaceTool, foot: Vector3, basis: Basis) -> void:
	Props.obox(st, foot + Vector3.UP * 0.315, basis, Vector3(0.4, 0.63, 0.4), BIN)
	Props.obox(st, foot + Vector3.UP * 0.76, basis, Vector3(0.4, 0.08, 0.4), BIN)
	var slot := foot + Vector3.UP * 0.675
	for side: float in [-1.0, 1.0]:
		Props.obox(st, slot + basis.x * (0.175 * side), basis, Vector3(0.05, 0.09, 0.4), BIN)
	_face(st, slot - basis.z * 0.15, basis, 0.3, 0.09, BIN.darkened(0.58))
	count += 1


## Yellow plate, red name band, and a plain white A marker, all in the shared mesh font.
func _stop_sign(st: SurfaceTool, pole: Array, foot: Vector3, basis: Basis) -> void:
	_pole(st, pole, foot, 0.08, 2.6, RED)
	var plate := foot + Vector3.UP * 2.4 + basis.z * 0.03
	Props.obox(st, plate + Vector3.UP * 0.08, basis, Vector3(0.5, 0.24, 0.06), YELLOW)
	Props.obox(st, plate - Vector3.UP * 0.12, basis, Vector3(0.5, 0.16, 0.06), RED)
	var front := plate + basis.z * 0.03
	_sign_text(st, "A", front + Vector3.UP * 0.16, basis, 0.024)
	_sign_text(st, "Dworzec", front - Vector3.UP * 0.049, basis, 0.009)
	_sign_text(st, "Centralny", front - Vector3.UP * 0.119, basis, 0.009)
	count += 1


## The wider island has a ticket machine by its west head, with a screen lit all night.
func _ticket_machine(solid: SurfaceTool, night: SurfaceTool, foot: Vector3, basis: Basis) -> void:
	Props.obox(solid, foot + Vector3.UP * 0.8 - basis.z * 0.014, basis, Vector3(0.6, 1.6, 0.372), PANEL)
	var front := foot + basis.z * 0.186
	Props.obox(solid, front + Vector3.UP * 1.46, basis, Vector3(0.6, 0.17, 0.028), YELLOW)
	Props.obox(solid, front + Vector3.UP * 1.19, basis, Vector3(0.38, 0.28, 0.028), PANEL.lightened(0.3))
	_face(night, front + basis.z * 0.017 + Vector3.UP * 1.19, basis, 0.38, 0.28, STRIP, Props.LIT_SIGN)
	count += 1


## Copy the engine primitive into the actors mesh with a vertex colour and the fixed part code.
static func _pole(st: SurfaceTool, primitive: Array, foot: Vector3, diameter: float, height: float, colour: Color) -> void:
	var points: PackedVector3Array = primitive[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = primitive[Mesh.ARRAY_NORMAL]
	var size := Vector3(diameter, height, diameter)
	var centre := foot + Vector3.UP * (height * 0.5)
	for index: int in primitive[Mesh.ARRAY_INDEX]:
		st.set_color(colour)
		st.set_normal(normals[index])
		st.set_uv(Vector2(Props.FIXED, 0.0))
		st.add_vertex(centre + points[index] * size)


## A rectangular face for a light or the back of the bin opening.
static func _face(st: SurfaceTool, centre: Vector3, basis: Basis, width: float, height: float, colour: Color, part_code := Props.FIXED) -> void:
	var right := basis.x * (width * 0.5)
	var up := basis.y * (height * 0.5)
	_quad(st, centre - right - up, centre + right - up, centre + right + up, centre - right + up, basis.z, colour, part_code)


## A single-coloured quad, wound by the shared triangle helper for its outward normal.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, colour: Color, part_code := Props.FIXED) -> void:
	Props.tri(st, a, b, c, normal, colour, part_code)
	Props.tri(st, a, c, d, normal, colour, part_code)


## Centred lettering on the road-facing stop plate.
static func _sign_text(st: SurfaceTool, word: String, top: Vector3, basis: Basis, pixel: float) -> void:
	var capitals := word.to_upper()
	var left := top - basis.x * (PixelFont.width(capitals) * pixel * 0.5)
	PixelFont.add_quads(st, capitals, left, basis.x, Vector3.DOWN, pixel, Color.WHITE, Props.FIXED)
