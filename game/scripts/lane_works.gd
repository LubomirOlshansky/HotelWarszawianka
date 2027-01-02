extends Node3D
## Fits a whole roadworks site before it takes the kerb lane. The scheduler owns when it is due.

const Kit := preload("res://scripts/works_kit.gd")
const Graph := preload("res://scripts/lane_graph.gd")
const Buses := preload("res://scripts/buses.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")

const SHORTEST := 32.0
const LONGEST := 40.0
## The crossed-out dashes and the warning sign stand this far before the barriers (m).
const BEFORE := 21.0
const TRAM_CLEAR := 1.3
const STOP_BEFORE := 30.0
const STOP_AFTER := 15.0
const ENTRANCE_CLEAR := 35.0
const PASSED := 150.0
## This far from all of it, whichever way he went, he has turned off or gone back: it goes too.
const LEFT := 450.0
## Heights of the digger's arm that must be clear of a crown (m).
const ARM_HEIGHTS: Array[float] = [2.6, 3.4, 4.2]
const CELL := 48.0
const STEP := 2.0
const BUILD_USEC := 1000
const LAMP_ARM := 1.4

var graph: Graph
var map: Node3D
var traffic: Traffic
var walkers: Node3D
var soft: Node
var sfx: Node
var entrance_near: Callable

var kit: Kit
var site := {}
var _prepared := {}
var _track_cells := {}
var _stop_cells := {}
var _lines: Array
var _shelters: Array
var _line := 0
var _segment := 0
var _shelter := 0
var _bay_ready := false
var _mesh_ready := false
var _box := BoxShape3D.new()
var _query := PhysicsShapeQueryParameters3D.new()


func setup(city: Dictionary, draw := true) -> void:
	_lines = city.get("trams", [])
	_shelters = city.get("shelter_footprints", city.get("shelters", []))
	_query.shape = _box
	_mesh_ready = not draw
	if draw:
		kit = Kit.new(true)
		add_child(kit)
		kit.hammered.connect(_hammered)


## Build only when a works scene is due. Index the same alignments and shelters the transit owners use.
func warm() -> bool:
	if not _mesh_ready:
		_mesh_ready = kit.warm()
		return false
	if not _bay_ready:
		for bay: Dictionary in Buses.hub_bays(graph):
			var at: Vector3 = bay["at"]
			_add_stop(Vector2(at.x, at.z), bay["e"], Vector2(float(bay["s"]) - 13.0, bay["s"]))
		_bay_ready = true
		return false
	var until := Time.get_ticks_usec() + BUILD_USEC
	while _line < _lines.size():
		var flat: Variant = _lines[_line]["p"]
		if _segment + 3 < flat.size():
			var a := Vector2(flat[_segment], flat[_segment + 1])
			var b := Vector2(flat[_segment + 2], flat[_segment + 3])
			_index(_track_cells, Rect2(a, Vector2.ZERO).expand(b).grow(0.01), Vector4(a.x, a.y, b.x, b.y))
			_segment += 2
		else:
			_line += 1
			_segment = 0
		if Time.get_ticks_usec() >= until:
			return false
	while _shelter + 2 < _shelters.size():
		var p := Vector2(_shelters[_shelter], _shelters[_shelter + 1])
		var stop := Buses.stop_from(graph, p)
		var s := graph.project(int(stop["e"]), p) if not stop.is_empty() else 0.0
		_add_stop(p, int(stop.get("e", -1)), Vector2(s - 8.0, s + 8.0))
		_shelter += 3
		if Time.get_ticks_usec() >= until:
			return false
	return true


func _add_stop(p: Vector2, e: int, span: Vector2) -> void:
	_index(_stop_cells, Rect2(p, Vector2.ONE), {"at": p, "e": e, "span": span})


static func _cells(bounds: Rect2) -> Rect2i:
	var lo := Vector2i((bounds.position / CELL).floor())
	return Rect2i(lo, Vector2i((bounds.end / CELL).floor()) - lo + Vector2i.ONE)


static func _index(grid: Dictionary, bounds: Rect2, value: Variant) -> void:
	var cells := _cells(bounds)
	for x in range(cells.position.x, cells.end.x):
		for z in range(cells.position.y, cells.end.y):
			var key := Vector2i(x, z)
			if not grid.has(key):
				grid[key] = []
			(grid[key] as Array).append(value)


## The starting station is the taper. The crossed-out dashes extend behind it.
func find(e: int, s: float, length := SHORTEST) -> Dictionary:
	var end := s + length
	if length < SHORTEST or length > LONGEST or not graph.works_fit(e, s, end) or graph.e_stub[e] != 0:
		return {}
	var lane := graph.e_lanes[e] - 1
	var kerb := graph.lane_offset(e, lane) + graph.e_lw[e] * 0.5
	if not graph.in_play(graph.point_at(e, s - BEFORE, kerb)) or not graph.in_play(graph.point_at(e, end, kerb)):
		return {}
	var bounds := Rect2(graph.point_at(e, s - STOP_BEFORE, kerb), Vector2.ZERO)
	var steps := ceili((length + STOP_BEFORE + STOP_AFTER) / STEP)
	for i in range(1, steps + 1):
		var station := lerpf(s - STOP_BEFORE, end + STOP_AFTER, float(i) / steps)
		bounds = bounds.expand(graph.point_at(e, station, kerb))
	var lay := {"e": e, "lane": lane, "s0": s, "span": length, "kerb": kerb,
			"mid": graph.point_at(e, s + length * 0.5, graph.lane_offset(e, lane)), "bounds": bounds, "lane_works": true}
	if not off_entrances(lay) or not off_transit(lay):
		return {}
	return lay


## Sample overlapping circles that cover the whole strip and its furniture, including the ends.
func off_entrances(lay: Dictionary) -> bool:
	if not entrance_near.is_valid():
		return true
	var e: int = lay["e"]
	var s: float = lay["s0"]
	var width := maxf(graph.e_lw[e], Kit.DEEP + 0.65)
	var side := float(lay["kerb"]) + (2.2 - width) * 0.5
	var reach := ENTRANCE_CLEAR + Vector2(3.0, (2.2 + width) * 0.5).length() + 0.35
	var steps := ceili((float(lay["span"]) + BEFORE + 1.0) / 6.0)
	for i in range(steps + 1):
		var at := lerpf(s - BEFORE, s + float(lay["span"]) + 1.0, float(i) / steps)
		if entrance_near.call(graph.point_at(e, at, side), reach):
			return false
	return true


func off_transit(lay: Dictionary) -> bool:
	var e: int = lay["e"]
	var s: float = lay["s0"]
	var end := s + float(lay["span"])
	var kerb: float = lay["kerb"]
	var cells := _cells((lay["bounds"] as Rect2).grow(12.0))
	var tracks := {}
	for x in range(cells.position.x, cells.end.x):
		for z in range(cells.position.y, cells.end.y):
			var key := Vector2i(x, z)
			for stop: Dictionary in _stop_cells.get(key, []):
				var span: Vector2 = stop["span"]
				if int(stop["e"]) == e and span.x <= end + STOP_AFTER and span.y >= s - STOP_BEFORE:
					return false
				var p: Vector2 = stop["at"]
				var at := graph.project(e, p)
				if at >= s - STOP_BEFORE - 2.0 and at <= end + STOP_AFTER + 2.0:
					var along := graph.direction(e, at)
					var delta := p - graph.point_at(e, at, kerb)
					var off := along.cross(delta)
					if off >= -graph.e_lw[e] - 1.4 and off <= 9.0 and absf(delta.dot(along)) < 2.0:
						return false
			for line: Vector4 in _track_cells.get(key, []):
				tracks[line] = true
	if tracks.is_empty():
		return true
	var width := maxf(graph.e_lw[e], Kit.DEEP + 0.65)
	var strip := _strip(e, s - BEFORE, end, kerb, width)
	for line: Vector4 in tracks:
		var a := Vector2(line.x, line.y)
		var b := Vector2(line.z, line.w)
		for quad: PackedVector2Array in strip:
			if Geometry2D.is_point_in_polygon(a, quad) or Geometry2D.is_point_in_polygon(b, quad):
				return false
			for k in 4:
				var nearest := Geometry2D.get_closest_points_between_segments(a, b, quad[k], quad[(k + 1) % 4])
				if nearest[0].distance_squared_to(nearest[1]) < TRAM_CLEAR * TRAM_CLEAR:
					return false
	return true


## Include the road's vertices so the strip stays full width on bends.
func _stations(e: int, start: float, end: float) -> PackedFloat32Array:
	var out := PackedFloat32Array([start])
	var first := graph.seek(e, start, graph.e_first[e])
	var last := graph.e_first[e] + graph.e_count[e]
	for i in range(first + 1, last):
		var s := graph.cum[i]
		if s >= end:
			break
		if s > start:
			out.append(s)
	out.append(end)
	return out


func _strip(e: int, start: float, end: float, kerb: float, width: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var stations := _stations(e, start, end)
	for i in range(1, stations.size()):
		var a := stations[i - 1]
		var b := stations[i]
		out.append(PackedVector2Array([graph.point_at(e, a, kerb), graph.point_at(e, b, kerb),
				graph.point_at(e, b, kerb - width), graph.point_at(e, a, kerb - width)]))
	return out


## Both placement and clearing use the same bounds, including the highest arm pose.
func shown(lay: Dictionary, sees: Callable) -> bool:
	var e: int = lay["e"]
	var s: float = lay["s0"]
	var length: float = lay["span"]
	var kerb: float = lay["kerb"]
	var stations := ceili((length + BEFORE + 1.0) / STEP)
	# The digger stands with the yard; until that is fitted, anywhere the yard may slide to.
	var fitted: float = lay.get("yard", -1.0)
	var tall := Vector2(maxf(fitted, Kit.YARD_AT) - 3.6, maxf(fitted if fitted >= 0.0 else length - Kit.YARD_ROOM, Kit.YARD_AT) + 8.4)
	for i in range(stations + 1):
		var at := lerpf(-BEFORE, length + 1.0, float(i) / stations)
		for side: float in [-maxf(graph.e_lw[e], Kit.DEEP + 0.65), -1.0, 2.2]:
			var p := graph.point_at(e, s + at, kerb + side)
			var high := 5.2 if at >= tall.x and at <= tall.y else 2.6
			if sees.call(_ground(p), high):
				return true
	return false


func passed(player: Vector2) -> bool:
	var e: int = site["e"]
	var end: float = float(site["s0"]) + float(site["span"])
	var p := graph.point_at(e, end)
	var away := player - p
	if player.distance_to(site["mid"]) >= LEFT:
		return true
	return away.length_squared() >= PASSED * PASSED and away.dot(graph.direction(e, end)) > 0.0


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, map.ground_height(p.x, p.y), p.y)


## The lane must be empty for a full merge run-up, and any bus already committed to this edge must pass.
func traffic_clear(lay: Dictionary) -> bool:
	var e: int = lay["e"]
	var lane: int = lay["lane"]
	var s: float = lay["s0"]
	var end := s + float(lay["span"])
	for bus: Traffic.Driver in traffic.buses():
		if (bus.edge == e and bus.s - bus.length * 0.5 <= end) or (bus.in_conn and bus.next_edge == e):
			return false
	return traffic.lane_free(e, lane, s - Graph.WORKS_ROOM, end, 0.0) \
			and traffic.lane_free(e, lane - 1, s - 10.0, end, 0.0)


## Cover the lane in small boxes that follow the curve and the road's rise.
func _road_clear(lay: Dictionary) -> bool:
	var e: int = lay["e"]
	var s: float = lay["s0"]
	var length: float = lay["span"]
	var width := graph.e_lw[e]
	var kerb: float = lay["kerb"]
	var stations := _stations(e, s, s + length)
	for i in range(1, stations.size()):
		var start := stations[i - 1]
		var end := stations[i]
		var steps := ceili((end - start) / 3.0)
		for k in steps:
			var a := graph.point_at(e, lerpf(start, end, float(k) / steps), kerb - width * 0.5)
			var b := graph.point_at(e, lerpf(start, end, float(k + 1) / steps), kerb - width * 0.5)
			if not _free(a.lerp(b, 0.5), (b - a).normalized(), Vector3(width, 2.6, a.distance_to(b) + 0.28), true):
				return false
	return true


func _free(p: Vector2, along: Vector2, size: Vector3, road := false) -> bool:
	var sectors := map.get_node_or_null("Sectors")
	if sectors != null:
		var sector := sectors.get_node_or_null(MapBuilder.sector_name(MapBuilder.sector_of(p.x, p.y))) as Node3D
		if sector == null or not sector.visible:
			return false
	var pose := Transform3D(Basis(Vector3.UP, atan2(-along.x, -along.y)),
			_ground(p) + Vector3.UP * (size.y * 0.5 + 0.12))
	if soft != null and (soft.overlaps_car_box(pose, size) or soft.overlaps_soft_line(pose, size)):
		return false
	if road and traffic.overlaps_car_box(pose, size):
		return false
	_box.size = size
	_query.transform = pose
	return map.get_world_3d().direct_space_state.intersect_shape(_query, 1).is_empty()


## The prop batches carry their origin bounds in both city paths. No instance buffer readback.
func _street_furniture(near: Rect2) -> Array[AABB]:
	var out: Array[AABB] = []
	for batch: MultiMeshInstance3D in get_tree().get_nodes_in_group(MapBuilder.FINE_GROUP):
		if not map.is_ancestor_of(batch) or not batch.multimesh.custom_aabb.has_volume():
			continue
		var origins := batch.multimesh.custom_aabb.grow(-MapBuilder.INSTANCE_PAD)
		var mesh := batch.multimesh.mesh.get_aabb()
		var reach := mesh.position.abs().max(mesh.end.abs())
		var radius := Vector2(reach.x, reach.z).length()
		var box := batch.global_transform * AABB(origins.position + Vector3(-radius, mesh.position.y, -radius),
				origins.size + Vector3(2.0 * radius, mesh.size.y, 2.0 * radius))
		if near.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)):
			out.append(box)
	return out


func _fitting(lay: Dictionary, at: Vector2, size: Vector3) -> bool:
	var e: int = lay["e"]
	var s := float(lay["s0"]) + at.x
	return _free(graph.point_at(e, s, float(lay["kerb"]) + at.y), graph.direction(e, s), size)


## What stands in the yard depends on the place: the yard slides along the site to where the digger's arm is clear
## of the trees. Under trees all the way it is a site without a digger. (Lamps hang over twice the arm's height.)
func _fittings(lay: Dictionary) -> Dictionary:
	var room := float(lay["span"]) - Kit.YARD_ROOM
	for digger: bool in [true, false]:
		var yard := Kit.YARD_AT
		while yard <= maxf(room, Kit.YARD_AT):
			if not digger or _arm_clear(lay, yard):
				var crew := _crew_places(lay, yard)
				if not crew.is_empty():
					return _furniture(lay, yard, digger, crew)
			yard += STEP
	return {}


func _arm_clear(lay: Dictionary, yard: float) -> bool:
	for a: float in [-1.6, 0.0, 1.5, 3.0, 4.5, 6.0, 7.5, 9.3]:
		var s := float(lay["s0"]) + yard + a
		for side: float in [-2.1, -0.85, 0.5]:
			var p := graph.point_at(int(lay["e"]), s, float(lay["kerb"]) + side)
			for up: float in ARM_HEIGHTS:
				if map.crown_covers(p.x, map.ground_height(p.x, p.y) + up, p.y):
					return false
	return true


## Where each of the crew stands (INF: no room for him); empty when the man with the hammer or most others have none.
func _crew_places(lay: Dictionary, yard: float) -> Array[Vector2]:
	var marks := Kit.crew_marks(yard)
	var places: Array[Vector2] = []
	var occupied: Array[Vector2] = []
	for i in marks.size():
		var at := Vector2.INF
		for shift: float in ([0.0] if i == 0 else [0.0, -0.8, 0.8, -1.6, 1.6]):
			var test := marks[i] + Vector2(shift, 0.0)
			if not occupied.any(func(other: Vector2) -> bool: return other.distance_to(test) < 0.73) \
					and _fitting(lay, test, Vector3(0.74, 1.9, 0.74)):
				at = test
				occupied.append(at)
				break
		if i == 0 and not at.is_finite():
			return []
		places.append(at)
	if occupied.size() < 4:
		return []
	return places


func _furniture(lay: Dictionary, yard: float, digger: bool, crew: Array[Vector2]) -> Dictionary:
	var skip: Array[float] = []
	var a := 2.5
	while a + Kit.PANEL < float(lay["span"]) - 1.0:
		var mid := Vector2(a + Kit.PANEL * 0.5, Kit.FENCE_AT)
		if not _fitting(lay, mid, Vector3(0.4, 2.0, Kit.PANEL + 0.1)):
			skip.append(a)
		a += Kit.PANEL + 0.06
	return {"yard": yard, "digger": digger, "crew": crew, "skip_fence": skip,
			"skip_sign": not _fitting(lay, Kit.SIGN_AT, Vector3(0.9, 2.7, 0.65)),
			"skip_arrow": not _fitting(lay, Kit.ARROW_AT, Vector3(1.9, 2.9, 1.1)),
			"skip_toilet": not _fitting(lay, Vector2(yard + 3.6, 0.95), Vector3(1.35, 2.5, 1.35))}


## Lay the kit out still hidden. Nothing owns the lane until commit.
func prepare(lay: Dictionary, seed_value: int) -> bool:
	if not traffic_clear(lay) or not _road_clear(lay):
		return false
	var fittings := _fittings(lay)
	if fittings.is_empty():
		return false
	var e: int = lay["e"]
	var s: float = lay["s0"]
	var end := s + float(lay["span"])
	var line := PackedVector2Array()
	var stations := _stations(e, s - BEFORE, end)
	for at: float in stations:
		line.append(graph.point_at(e, at, lay["kerb"]))
	lay["yard"] = fittings["yard"]
	_prepared = lay
	fittings["stations"] = stations
	fittings["origin"] = s
	kit.place(line, lay["span"], seed_value, map.ground_height, false, fittings, true)
	return true


func layout_ready() -> bool:
	return not _prepared.is_empty() and kit.prepared()


func commit() -> bool:
	var lay := _prepared
	if not layout_ready() or not graph.works_fit(lay["e"], lay["s0"], float(lay["s0"]) + float(lay["span"])) \
			or not off_entrances(lay) or not traffic_clear(lay) or not _road_clear(lay) \
			or not graph.close_lane(lay["e"], lay["lane"], lay["s0"], float(lay["s0"]) + float(lay["span"])):
		clear()
		return false
	site = lay
	_prepared = {}
	kit.show_site()
	for i in Kit.CREW:
		if kit.crew[i].is_finite():
			_figure(i, kit.crew[i], kit.crew_yaw[i], 0.0, Pedestrians.POSE_STILL, Kit.VESTS[i])
	return true


func animate(dt: float, player: Vector3) -> void:
	kit.step(dt, player, _figure)


func lead() -> Vector3:
	return kit.crew[0] if not site.is_empty() else Vector3.INF


func figure(i: int) -> Vector3:
	return kit.crew[i] if not site.is_empty() else Vector3.INF


func speaker(turn: int) -> int:
	var present := PackedInt32Array()
	for i in Kit.CREW:
		if kit.crew[i].is_finite():
			present.append(i)
	return present[turn % present.size()]


func _figure(i: int, at: Vector3, yaw: float, hop: float, pose: int, vest: Color) -> void:
	if walkers != null:
		walkers.set_scene(i, at + Vector3.UP * hop, yaw, vest, Pedestrians.pose_alpha(0.24 + i * 0.09, pose))


func _hammered(at: Vector3) -> void:
	if sfx != null:
		sfx.play_at("jackhammer", at)


func clear() -> void:
	if not site.is_empty():
		graph.reopen_lane(site["e"], site["lane"], site["s0"], float(site["s0"]) + float(site["span"]))
		if is_instance_valid(walkers):
			for i in Kit.CREW:
				walkers.clear_scene(i)
		site = {}
	_prepared = {}
	if is_instance_valid(kit):
		kit.clear()


func _exit_tree() -> void:
	clear()
