extends Node3D
## Powiśle's 12 s take. All moving cast is posed from the same clock once the city is up.
## FollowCamera.free_view gives camera right as (cos(yaw), 0, -sin(yaw)): at 46.3° the
## Kruczkowskiego cars go northward and the deck bus and train go eastward on screen.

const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Trains := preload("res://scripts/trains.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Props := preload("res://scripts/props.gd")
const ParkLife := preload("res://scripts/park_props_life.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Terrace := preload("res://scripts/promo_powisle_terrace.gd")

const LENGTH := 12.0
const CAR_SPEED := 10.0  ## 36 km/h
const TAXI_DELAY := 3.1
const BUS_SPEED := 9.5
const BUS_CENTRE_TIME := 4.8
## The SKM rolls through left to right without stopping (F 2026-12-11: the platform ends at the
## frame's left edge, so a stop here would be on open track). TRAIN_LEAD m before the left edge.
const TRAIN_SPEED := 10.5
const TRAIN_LEAD := 14.0
const TRAIN_HEAD_START := Vector2(365.8, -16.42)

## The lower street through the big arch. The screen asks for the reverse of this
## one-way carriageway's traffic, so both picture cars take the same through lane backwards.
const LOWER_START := Vector2(453.4, 63.8)
const LOWER_UPSTREAM := [Vector2(426.2, -30.8), Vector2(418.3, -50.4)]
const LOWER_LANE := 1
const DECK_GATE := Vector2(449.1, 30.6)
## Bring the westbound Kadilak past the bus around the middle of the take.
const DECK_WEST_PASS := Vector2(424.0, 25.0)
const KADILAK_PASS_TIME := 4.5
## Successive ends of the eastbound station track, including where it joins deck 36.
const RAIL_ENDS := [Vector2(338.3, 2.4), Vector2(349.2, -4.8), Vector2(400.6, -41.8), Vector2(440.0, -71.2)]
## The footway west of the lower carriageway, from the south approach into the arch.
const FOOT_FROM := Vector2(436.7, 40.9)
const FOOT_TO := Vector2(426.9, 12.2)
const DOG_STARTS := [1.0, 8.0]
## The deck footway on the terrace side of the road.
const DECK_WALK_FROM := Vector2(486.2, -0.3)
const DECK_WALK_TO := Vector2(184.8, 100.1)
const DECK_WALK_CUE := Vector2(437.0, 16.0)
const DECK_WALK_STARTS := [-13.0, -5.0, 8.0]
## F 2026-12-11: people with dogs at the lower crossings by the east house instead of bikes:
## [x, z, facing x, facing z, dog (1) or a person (0)] standing, and one walker with a dog on the
## grey walk between the two crossings.
const WAITING := [[455.5, 55.7, -0.95, 0.31, 0], [455.9, 54.7, -0.95, 0.31, 0], [456.5, 55.9, -0.95, 0.31, 0],
		[455.0, 54.9, -0.95, 0.31, 1], [478.0, 48.4, 0.95, -0.31, 0], [477.5, 47.3, 0.95, -0.31, 0],
		[478.4, 47.0, 0.95, -0.31, 1]]
const WALK2_FROM := Vector2(479.2, 47.5)
const WALK2_TO := Vector2(455.0, 55.3)
const CYCLE_FROM := Vector2(418.7, 7.9)
const CYCLE_START := 7.5
const WAITER_SLOT := 3
const DANCE_SLOT := 4
const VISITOR_SLOT := 6
const VISITOR_COUNT := 3
const PIGEON_CUE := 3.5
## The snowy take: where on the westbound deck lane the bump stands (share of its length), and
## how far past the frame's right edge the eastbound-reversed train starts (rail metres).
const BUMP_AT := 0.42
const TRAIN_BACK_LEAD := 95.0
const PIGEON_HOME := [Vector2(402.8, 6.3), Vector2(404.4, 5.7), Vector2(405.5, 7.4), Vector2(406.6, 6.4)]

var _main: Node
var _start := 0.0
var _elapsed := 0.0
var _rolling := false
var _road := Curve3D.new()
var _deck := Curve3D.new()
var _deck_west := Curve3D.new()
var _rail := Curve3D.new()
var _foot := Curve3D.new()
var _deck_walk := Curve3D.new()
var _cycle := Curve3D.new()
var _service := Curve3D.new()
var _approach := Curve3D.new()
var _train_start := 0.0
var _deck_walk_cue := 0.0
var _roadster: Node3D
var _taxi: Node3D
var _bus: Node3D
var _kadilak: Node3D
var _train: Array[Node3D] = []
var _walkers: MultiMesh
var _walk2 := Curve3D.new()
var _walk2_man: MultiMesh
var _walk2_dog: MultiMesh
var _dogs: MultiMesh
var _riders: MultiMesh
var _posed_last := false   # the final pose is drawn; the rig then only holds the clock
var _guests: MultiMesh
var _tray: Node3D
var _dance_floor: Vector3
var _pigeon_homes: Array[Vector3] = []
var _pigeons_ground: MultiMesh
var _pigeons_air: MultiMesh
## The snowy take (--reel=powisle,START,snow; F 2026-12-12): closed winter cars instead of the
## two open ones, no terrace, concert or cyclist, the train from the other side, and a small
## fender-bender on the deck.
var _snow := false
var _cars: MultiMesh            # the winter cars that replace the roadster and the Kadilak
var _bump: MultiMesh            # the two cars of the bump on the deck, and their drivers
var _bump_people: MultiMesh
var _bump_s := 0.0              # where the bump stands on the westbound deck lane


## Build the cast with the same graph and map data used by city traffic.
func setup(reel: PackedStringArray, map: Node3D, graph: LaneGraph, data: Dictionary, main: Node) -> void:
	_main = main
	if reel.size() >= 2 and reel[1].is_valid_float():
		_start = maxf(0.0, float(reel[1]))
	_snow = reel.size() >= 3 and reel[2] == "snow"
	_build_roads(graph)
	_build_rail(map, data.get("rails", []))
	_build_paths(map, data.get("paths", []))
	var terrace := Terrace.new(data)
	if not _snow:
		_check_posts(terrace)
	_build_terrace(map, terrace)
	_build_cast()
	_build_terrace_cast()
	if not _snow:
		_build_terrace_props(map, terrace)
	else:
		_build_winter_cars()
	_build_waiting(map)
	CityLife.no_riders = true
	_pose(0.0)


## Closed cars in winter colours where the summer take has the open roadster and the Kadilak,
## and the bump: two cars stopped askew on the westbound deck lane, their drivers beside them.
func _build_winter_cars() -> void:
	_roadster.visible = false
	_kadilak.visible = false
	_cars = _instances(self, Models.traffic_mesh(0), 2, Models.material())
	_cars.set_instance_custom_data(0, Color(0.16, 0.22, 0.34, 0.0))   # navy hatchback, under the arch
	_cars.set_instance_custom_data(1, Color(0.62, 0.64, 0.66, 2.0))   # silver estate, on the deck
	_bump = _instances(self, Models.traffic_mesh(0), 2, Models.material())
	_bump_people = _instances(self, Models.person_mesh(), 2, Models.material())
	if _deck_west.point_count < 2:
		return
	var s := _deck_west.get_baked_length() * BUMP_AT
	_bump_s = s
	var a := _pose_between(_deck_west.sample_baked(s + 1.4), _deck_west.sample_baked(s - 1.4))
	var b := _pose_between(_deck_west.sample_baked(s + 5.6), _deck_west.sample_baked(s + 2.8))
	a.basis = a.basis.rotated(Vector3.UP, 0.32)
	a.origin += a.basis.x * 0.4
	b.basis = b.basis.rotated(Vector3.UP, -0.12)
	_bump.set_instance_transform(0, a)
	_bump.set_instance_transform(1, b)
	_bump.set_instance_custom_data(0, Color(0.7, 0.12, 0.1, 1.0))    # red saloon behind
	_bump.set_instance_custom_data(1, Color(0.93, 0.92, 0.88, 3.0))  # white SUV it nudged
	var side := b.basis.x * -2.0
	_bump_people.set_instance_transform(0, Transform3D(Basis(Vector3.UP, 0.9), (a.origin + b.origin) * 0.5 + side))
	_bump_people.set_instance_transform(1, Transform3D(Basis(Vector3.UP, -2.4), (a.origin + b.origin) * 0.5 + side + b.basis.z * -1.2))
	_bump_people.set_instance_custom_data(0, Color(0.2, 0.2, 0.22, 0.5))
	_bump_people.set_instance_custom_data(1, Color(0.55, 0.15, 0.2, 0.3))


## The people and dogs standing at the lower crossings, and the walk between them (F 2026-12-11).
func _build_waiting(map: Node3D) -> void:
	var people := 0
	for w: Array in WAITING:
		people += 1 - int(w[4])
	var men := _instances(self, Models.person_mesh(), people, Models.material())
	var dogs := _instances(self, CityLife.dog_mesh(), WAITING.size() - people, Models.material())
	var clothes: Array[Color] = [Color(0.22, 0.3, 0.45, 0.41), Color(0.78, 0.62, 0.4, 0.27),
			Color(0.55, 0.2, 0.24, 0.66), Color(0.3, 0.52, 0.4, 0.35), Color(0.9, 0.88, 0.82, 0.52)]
	var i := 0
	var j := 0
	for w: Array in WAITING:
		var at := _surface_at(map, Vector2(w[0], w[1]), -1, 0.06)
		var basis := Basis(Vector3.UP, atan2(-float(w[2]), -float(w[3])))   # the meshes face -z
		if int(w[4]) == 1:
			dogs.set_instance_transform(j, Transform3D(basis.scaled(Vector3.ONE * CityLife.DOG_SCALE), at))
			dogs.set_instance_custom_data(j, [Color(0.35, 0.25, 0.18, 1.0), Color(0.96, 0.94, 0.9, 2.0)][j % 2])
			j += 1
		else:
			men.set_instance_transform(i, Transform3D(basis, at))
			men.set_instance_custom_data(i, clothes[i % clothes.size()])
			i += 1
	_append_way(_walk2, map, [WALK2_FROM.x, WALK2_FROM.y, WALK2_TO.x, WALK2_TO.y], -1, 0.06)
	var walk_mat := Models.material().duplicate() as ShaderMaterial
	walk_mat.set_shader_parameter("walk", 0.16)
	_walk2_man = _instances(self, Models.person_mesh(), 1, walk_mat)
	_walk2_man.set_instance_custom_data(0, Color(0.85, 0.45, 0.3, 0.3))
	_walk2_dog = _instances(self, CityLife.dog_mesh(), 1, Models.material())
	_walk2_dog.set_instance_custom_data(0, Color(0.1, 0.1, 0.1, 1.0))


## Bake the graph's lane offsets and surface elevations into two distance-sampled paths.
func _build_roads(graph: LaneGraph) -> void:
	# Snap at the lane's start in traffic's direction, then walk the same edges backwards.
	var lower := graph.snap(Vector2(450.0, 57.0), 5.0, Vector2(0.3, 0.95))
	if not lower.is_empty():
		var e := int(lower[0])
		var from := graph.project(e, LOWER_START)
		for node: Vector2 in LOWER_UPSTREAM:
			var upstream := -1
			for prev: int in graph.node_in[graph.e_a[e]]:
				if graph.node_pos[graph.e_a[prev]].is_equal_approx(node):
					upstream = prev
					break
			if upstream < 0:
				break
			_append_lane(_road, graph, e, LOWER_LANE, from, graph.e_s0[e])
			var join := graph.connector(upstream, LOWER_LANE, e, LOWER_LANE)
			for i in range(7, 0, -1):
				var p := LaneGraph.bezier(join, float(i) / 8.0)
				_road.add_point(Vector3(p.x, graph.surface(e, p) + 0.035, p.y))
			e = upstream
			from = graph.e_s1[e]
		_append_lane(_road, graph, e, LOWER_LANE, from, 0.0)
	var upper := graph.snap(DECK_GATE, 4.0, Vector2(0.95, -0.32))
	if not upper.is_empty() and graph.e_dk[int(upper[0])] >= 0:
		var e := int(upper[0])
		var s := graph.project(e, DECK_GATE)
		_append_lane(_deck, graph, e, 0, s - BUS_SPEED * BUS_CENTRE_TIME, s + 80.0)
	var west := graph.snap(DECK_WEST_PASS, 4.0, Vector2(-0.95, 0.32))
	if not west.is_empty() and graph.e_dk[int(west[0])] >= 0:
		var e := int(west[0])
		var s := graph.project(e, DECK_WEST_PASS)
		_append_lane(_deck_west, graph, e, graph.e_lanes[e] - 1, s - CAR_SPEED * KADILAK_PASS_TIME, s + 80.0)


## The graph supplies the lane's true offset and the surface under that offset.
func _append_lane(curve: Curve3D, graph: LaneGraph, edge: int, lane: int, from: float, to: float) -> void:
	var segments := maxi(1, ceili(absf(to - from)))
	var offset := graph.lane_offset(edge, lane)
	for i in segments + 1:
		var p := graph.point_at(edge, lerpf(from, to, float(i) / segments), offset)
		curve.add_point(Vector3(p.x, graph.surface(edge, p) + 0.035, p.y))


## Follow the baked station track through its ground and deck pieces, with room for the tail.
func _build_rail(map: Node3D, rails: Array) -> void:
	for end: Vector2 in RAIL_ENDS:
		for piece: Dictionary in rails:
			var points: Array = piece["p"]
			if not Vector2(points[-2], points[-1]).is_equal_approx(end):
				continue
			_append_way(_rail, map, points, int(piece.get("dk", -1)), 0.15)
			break
	if _rail.point_count >= 2:
		# Run the line on 60 m straight past its last piece so the head can leave the frame.
		var last := _rail.get_point_position(_rail.point_count - 1)
		var run := (last - _rail.get_point_position(_rail.point_count - 2)).normalized()
		_rail.add_point(last + run * 60.0)
		_train_start = _rail.get_closest_offset(_surface_at(map, TRAIN_HEAD_START, -1, 0.15))
		print("powisle reel: rail %.0f m, head from %.0f m" % [_rail.get_baked_length(), _train_start - TRAIN_LEAD])


## The dogs use the lower footway. The other walkers and cyclists each have their own level.
func _build_paths(map: Node3D, paths: Array) -> void:
	for path: Dictionary in paths:
		var points: Array = path["p"]
		var from := Vector2(points[0], points[1])
		var to := Vector2(points[-2], points[-1])
		var deck := int(path.get("dk", -1))
		if path["k"] == "cycle" and from.is_equal_approx(CYCLE_FROM):
			_append_way(_cycle, map, points.slice(0, 26), deck, 0.045)
		if path["k"] == "foot" and from.is_equal_approx(FOOT_FROM) and to.is_equal_approx(FOOT_TO):
			_append_way(_foot, map, points, deck, 0.06)
		if path["k"] == "foot" and from.is_equal_approx(DECK_WALK_FROM) and to.is_equal_approx(DECK_WALK_TO):
			var reversed: Array = []
			for i in range(points.size() - 2, -1, -2):
				reversed.append_array([points[i], points[i + 1]])
			_append_way(_deck_walk, map, reversed, deck, 0.06)
	_deck_walk_cue = _deck_walk.get_closest_offset(_surface_at(map, DECK_WALK_CUE, 3, 0.06))


## The server and the arrivals move along the two cleared aisles in the crowd plan.
func _build_terrace(map: Node3D, terrace: Terrace) -> void:
	var plan := Landmarks.powisle_jazz_plan()
	if terrace.clear_walk(Terrace.SERVICE):
		for p: Vector2 in Terrace.SERVICE:
			_service.add_point(_surface_at(map, p, -1, 0.06))
	if terrace.clear_walk(Terrace.WALK, 0.44):
		for p: Vector2 in Terrace.WALK:
			_approach.add_point(_surface_at(map, p, -1, 0.06))
	print("powisle terrace: mapped clearance, service %.1f m, approach %.1f m" %
			[_service.get_baked_length(), _approach.get_baked_length()])
	_dance_floor = _surface_at(map, Crowds.powisle_dance_point(plan), -1, 0.06)
	for p: Vector2 in PIGEON_HOME:
		_pigeon_homes.append(_surface_at(map, p, -1, 0.035))


## Festival furniture uses the deckchair, dock, scooter, column, lamp and barrier kits.
func _build_terrace_props(map: Node3D, terrace: Terrace) -> void:
	var deckchairs: Array = []
	var plan := Landmarks.powisle_jazz_plan()
	var stage: Vector2 = plan["centre"]
	var dance := Crowds.powisle_dance_point(plan)
	var spots := terrace.deckchairs(dance)
	for i in spots.size():
		var p := spots[i]
		var toward := stage - p
		var at := _surface_at(map, p, -1, 0.06)
		deckchairs.append([p.x, p.y, atan2(toward.x, toward.y), at.y, int(Terrace.chair_occupied(i))])
	_mesh_actor("OrangeDeckchairs", Props.deckchairs(deckchairs, 1955, Color("#d75732")))
	_build_seated_guests(map, terrace, plan, spots)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.add_ad_column(st, Transform3D(Basis.IDENTITY, _surface_at(map, Terrace.COLUMN, -1, 0.08)), Color("#3f4355"))
	Props.add_park_lamp(st, Transform3D(Basis.IDENTITY, _surface_at(map, Terrace.LAMP, -1, 0.08)))
	for p: Vector2 in Terrace.DOCKS:
		Props.add_bike_dock(st, Transform3D(Basis(Vector3.UP, PI * 0.5), _surface_at(map, p, -1, 0.08)))
	_mesh_actor("TerraceStreetFurniture", st.commit())
	var scooters := _instances(self, Props.lezak(), Terrace.SCOOTERS.size(), Models.material())
	for i in Terrace.SCOOTERS.size():
		scooters.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 2.1), _surface_at(map, Terrace.SCOOTERS[i], -1, 0.08)))
	var barriers := _instances(self, CityLife.dog_mesh(), Terrace.BARRIERS.size(), Models.material())
	for i in Terrace.BARRIERS.size():
		barriers.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.3), _surface_at(map, Terrace.BARRIERS[i], -1, 0.08)))
		barriers.set_instance_custom_data(i, Color(0.72, 0.28, 0.22, CityLife.BARRIER))


## Use the park kit's bent-leg poses for this take, including the sitters on the barrier tops.
func _build_seated_guests(map: Node3D, terrace: Terrace, plan: Dictionary, chairs: Array[Vector2]) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seating := terrace.seats()
	var index := 0
	for seat: Array in seating["seats"]:
		var p: Vector2 = seat[0]
		var xf := Transform3D(Basis(Vector3.UP, float(seat[1])), _surface_at(map, p, -1, 0.04))
		ParkLife.add_seated(st, xf, Color(Terrace.SHIRTS[index % Terrace.SHIRTS.size()]))
		index += 1
	for guest: Array in terrace.audience(plan, chairs, seating["tables"]):
		if not bool(guest[3]):
			continue
		var p: Vector2 = guest[0]
		var xf := Transform3D(Basis(Vector3.UP, float(guest[1])), _surface_at(map, p, -1, 0.06))
		if guest.size() > 4:
			ParkLife.add_seated(st, xf, Color(guest[2]), float(guest[4]))
		else:
			ParkLife.add_ground_sitter(st, xf, Color(guest[2]))
	_mesh_actor("SeatedTerraceGuests", st.commit())


## The map's terrain or the named deck surface plus the kit's ground clearance.
static func _surface_at(map: Node3D, p: Vector2, deck: int, lift: float) -> Vector3:
	return Vector3(p.x, map.deck_height(deck, p.x, p.y) + lift, p.y)


## Sample ground or deck at intervals along a map polyline, including on its grades.
func _append_way(curve: Curve3D, map: Node3D, points: Array, deck: int, lift: float) -> void:
	for i in range(0, points.size() - 2, 2):
		var a := Vector2(points[i], points[i + 1])
		var b := Vector2(points[i + 2], points[i + 3])
		var segments := maxi(1, ceili(a.distance_to(b) / 2.0))
		for j in segments + 1:
			var p := a.lerp(b, float(j) / segments)
			var at := _surface_at(map, p, deck, lift)
			if curve.point_count == 0 or not curve.get_point_position(curve.point_count - 1).is_equal_approx(at):
				curve.add_point(at)


## Reuse the player roadster, traffic models, rail cars and the city-life walker/dog meshes.
func _build_cast() -> void:
	var red := Models.fin(Color("#d72b29"), Models.HERO, 1.0)
	var trim := Models.fin(Color("#f2efe6"), Models.HERO, 0.3)
	_roadster = _player_car("MadzaMjata", "player_mjata", red, trim)
	_kadilak = _player_car("Kadilak", "player_kadilak", Models.fin(Color("#875273"), Models.HERO, 1.0), trim)
	_taxi = Node3D.new()
	_taxi.name = "CityTaxi"
	add_child(_taxi)
	var taxi := _instances(_taxi, Models.traffic_mesh(1), 1, Models.material())
	taxi.set_instance_transform(0, Transform3D.IDENTITY)
	taxi.set_instance_custom_data(0, Color(0.97, 0.96, 0.93, Models.TAXI_CITY))
	_bus = _mesh_actor("CityBus", Models.bus_shape(Models.BUS_SOLO).mesh())
	var skim: Dictionary = Trains.KINDS[1]
	for i in int(skim["cars"]):
		var tail := i == int(skim["cars"]) - 1
		var role := 1 if i > 0 and not tail else 0
		var car := _mesh_actor("SKiM%d" % (i + 1), Trains.car_mesh(skim, role, tail))
		if tail:
			(car.get_child(0) as Node3D).rotation.y = PI
		_train.append(car)
	var walk_mat := Models.material().duplicate() as ShaderMaterial
	walk_mat.set_shader_parameter("walk", 0.16)
	_walkers = _instances(self, Models.person_mesh(), DOG_STARTS.size(), walk_mat)
	_guests = _instances(self, Models.person_mesh(), VISITOR_SLOT + VISITOR_COUNT, walk_mat)
	_dogs = _instances(self, CityLife.dog_mesh(), DOG_STARTS.size(), Models.material())
	_riders = _instances(self, CityLife.bike_mesh(), 1, Models.material())
	for i in DOG_STARTS.size():
		_walkers.set_instance_custom_data(i, [Color(0.28, 0.62, 0.71, 0.28), Color(0.87, 0.31, 0.22, 0.62)][i])
		_dogs.set_instance_custom_data(i, [Color(0.97, 0.85, 0.68, 2.0), Color(0.88, 0.66, 0.44, 1.0)][i])
	_riders.set_instance_custom_data(0, Color(0.91, 0.65, 0.23, 0.0))


## The deck walkers and terrace performers share the pedestrian kit. The tray and pigeons
## use the existing lounge and Old Town props.
func _build_terrace_cast() -> void:
	var clothes: Array[Color] = [Color(0.71, 0.34, 0.25, 0.4), Color(0.28, 0.52, 0.77, 0.72),
			Color(0.83, 0.69, 0.37, 0.32), Color(0.95, 0.93, 0.88, 0.29),
			Color(0.71, 0.21, 0.33, 2.72), Color(0.28, 0.46, 0.65, 2.31),
			Color(0.85, 0.74, 0.63, 0.23), Color(0.34, 0.72, 0.72, 0.71), Color(0.48, 0.28, 0.38, 0.36)]
	for i in clothes.size():
		_guests.set_instance_custom_data(i, clothes[i])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.serving_tray(st, Vector3.ZERO)
	_tray = _mesh_actor("ServingTray", st.commit())
	_tray.get_child(0).scale = Vector3(1.6, 1.0, 1.6)
	_pigeons_ground = _instances(self, Props.pigeon(false), _pigeon_homes.size(), Models.material())
	_pigeons_air = _instances(self, Props.pigeon(true), _pigeon_homes.size(), Models.material())


## A rigid actor with the standard vehicle material.
func _mesh_actor(label: String, mesh: ArrayMesh) -> Node3D:
	var actor := Node3D.new()
	actor.name = label
	add_child(actor)
	_add_mesh(actor, mesh)
	return actor


## The shop cars' body and the matching headlamp and tail meshes.
func _player_car(label: String, kind: String, paint: Array, trim: Array) -> Node3D:
	var meshes := Models.player_meshes(paint, trim, kind)
	var actor := _mesh_actor(label, meshes[0])
	_add_mesh(actor, meshes[1])
	_add_mesh(actor, meshes[2])
	return actor


## Attach a mesh part at its model origin.
func _add_mesh(actor: Node3D, mesh: ArrayMesh) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = Models.material()
	actor.add_child(part)


## The traffic and city-life materials read paint, shape and clothing from instance data.
func _instances(parent: Node3D, mesh: ArrayMesh, count: int, mat: ShaderMaterial) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	var drawable := MultiMeshInstance3D.new()
	drawable.multimesh = mm
	drawable.material_override = mat
	parent.add_child(drawable)
	return mm


## The pose at a distance, facing local -Z and pitched between the wheels or bogies.
static func _pose_between(front: Vector3, rear: Vector3) -> Transform3D:
	var dir := (front - rear).normalized()
	return Transform3D(Basis.looking_at(dir), (front + rear) * 0.5)


## Cars enter at speed and leave the cast after reaching the far end of their paths.
func _road_pose(actor: Node3D, path: Curve3D, s: float, half_wheelbase: float) -> void:
	var length := path.get_baked_length()
	actor.visible = s >= 0.0 and s < length
	if actor.visible:
		var axle_pose := _pose_between(path.sample_baked(s + half_wheelbase), path.sample_baked(s - half_wheelbase))
		actor.transform = Transform3D(axle_pose.basis, path.sample_baked(s))


## A consist's section sits on the chord between the front and rear of its part of the track.
func _pose_consist(cars: Array[Node3D], track: Curve3D, head: float, car_length: float, gap: float) -> void:
	if track.point_count < 2:
		return
	for i in cars.size():
		var front := head - i * (car_length + gap)
		cars[i].transform = _pose_between(track.sample_baked(front), track.sample_baked(front - car_length))


## The same as _road_pose for one MultiMesh car (hidden off its path).
func _multi_road_pose(mm: MultiMesh, i: int, path: Curve3D, s: float, half_wheelbase: float) -> void:
	if path.point_count < 2 or s < 0.0 or s >= path.get_baked_length():
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
		return
	var axle := _pose_between(path.sample_baked(s + half_wheelbase), path.sample_baked(s - half_wheelbase))
	mm.set_instance_transform(i, Transform3D(axle.basis, path.sample_baked(s)))


## A consist running back down the track: the head at the lowest offset, facing down it.
func _pose_consist_back(cars: Array[Node3D], track: Curve3D, head: float, car_length: float, gap: float) -> void:
	if track.point_count < 2:
		return
	for i in cars.size():
		var front := head + i * (car_length + gap)
		cars[i].transform = _pose_between(track.sample_baked(front), track.sample_baked(front + car_length))


## A pedalled or walking actor follows the path tangent, keeping the body upright.
static func _upright_pose(path: Curve3D, s: float, direction := 1.0) -> Transform3D:
	var d := (path.sample_baked(s + 0.4) - path.sample_baked(s - 0.4)) * direction
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), path.sample_baked(s))


## The waiter turns back at the end of the service aisle. The dancing pair step and sway
## towards one another in a small turning hold, in front of the band.
func _pose_guests(t: float) -> void:
	for i in DECK_WALK_STARTS.size():
		var s := _deck_walk_cue + float(DECK_WALK_STARTS[i]) + t * 1.28
		_guests.set_instance_transform(i, _upright_pose(_deck_walk, s))
	if _snow:
		_tray.visible = false
		for i in range(DECK_WALK_STARTS.size(), _guests.instance_count):
			_guests.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
		return
	_tray.visible = _service.point_count >= 2
	if _tray.visible:
		var server := _walk_aisle(_service, 0.65 + t * 1.05)
		_guests.set_instance_transform(WAITER_SLOT, server)
		_tray.transform = server * Transform3D(Basis.IDENTITY, Vector3(0.29, 1.10, -0.29))
	if _approach.point_count >= 2:
		for i in VISITOR_COUNT:
			var visitor := _walk_aisle(_approach, 3.5 * i + t)
			visitor.origin += visitor.basis.x * 0.19
			_guests.set_instance_transform(VISITOR_SLOT + i, visitor)
	var beat := t * TAU * 1.65
	var turn := Basis(Vector3.UP, 0.2 + t * 0.9)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var at := _dance_floor + turn.z * side * (0.44 + sin(beat) * 0.06)
		at += turn.x * (sin(beat * 0.5) * 0.22 + side * cos(beat) * 0.08)
		at.y += absf(sin(beat)) * 0.08
		var face := turn.rotated(Vector3.UP, PI * i) * Basis(Vector3.FORWARD, sin(beat * 0.5) * 0.13)
		_guests.set_instance_transform(DANCE_SLOT + i, Transform3D(face, at))


## Walk an aisle in both directions, leaving half a metre at its turning points.
static func _walk_aisle(path: Curve3D, distance: float) -> Transform3D:
	var aisle := path.get_baked_length() - 1.0
	var direction := -1.0 if fposmod(distance, aisle * 2.0) >= aisle else 1.0
	return _upright_pose(path, 0.5 + pingpong(distance, aisle), direction)


## Peck on the terrace, then scatter across the front of the saucer as the train enters.
func _pose_pigeons(t: float) -> void:
	for i in _pigeon_homes.size():
		var home := _pigeon_homes[i]
		var elapsed := t - PIGEON_CUE - i * 0.14
		var heading := Basis(Vector3.UP, -1.75 + i * 0.29)
		var hidden := Transform3D(Basis.from_scale(Vector3.ZERO), home)
		if elapsed <= 0.0:
			var peck := maxf(0.0, sin(t * 5.0 + i * 2.0)) * 0.45
			_pigeons_ground.set_instance_transform(i, Transform3D(heading * Basis(Vector3.RIGHT, -peck), home))
			_pigeons_air.set_instance_transform(i, hidden)
		else:
			var speed := 3.1 + i * 0.4
			var climb := 2.9 + i * 0.3
			var at := home - heading.z * elapsed * speed
			at.y += elapsed * climb
			var flap := 0.5 + 0.5 * absf(sin(elapsed * 15.0 + i))
			# Nose along the flight path (F 2026-12-11: a level body climbing at 45° read as
			# flying sideways): look down the velocity, which pitches the bird up its climb.
			var flight := Basis.looking_at(-heading.z * speed + Vector3.UP * climb)
			_pigeons_ground.set_instance_transform(i, hidden)
			_pigeons_air.set_instance_transform(i, Transform3D(flight.scaled_local(Vector3(flap, 1.0, 1.0)), at))


## Guard (F 2026-12-11, a festoon post stood in the cycle lane): the terrace's posts and lamp
## keep the same margin from cycle and crossing strips as the seated guests.
func _check_posts(terrace: Terrace) -> void:
	var rail_site := preload("res://scripts/landmarks/railway.gd")
	var feet: Array[Vector2] = [Terrace.LAMP]
	for deg: float in rail_site.POW_POSTS:
		feet.append(rail_site.POW_LOW_C + Vector2.from_angle(deg_to_rad(deg)) * rail_site.POW_POST_R)
	for foot: Vector2 in feet:
		if not terrace.clear(foot, 0.1):
			push_error("powisle reel: post at %s stands on a cycle or crossing strip" % foot)


## Put the entire cast at a single time.
func _pose(t: float) -> void:
	_road_pose(_taxi, _road, (t - TAXI_DELAY) * CAR_SPEED, 1.4)
	_road_pose(_bus, _deck, t * BUS_SPEED, 3.0)
	if _snow:
		_multi_road_pose(_cars, 0, _road, t * CAR_SPEED, 1.2)
		# The silver estate rolls up and waits behind the bump.
		_multi_road_pose(_cars, 1, _deck_west, minf((t - 1.0) * CAR_SPEED * 0.7, _bump_s - 9.5), 1.4)
		# The train comes from the other side (F 2026-12-12): its head runs back down the track.
		var back := _train_start - TRAIN_LEAD + TRAIN_BACK_LEAD - TRAIN_SPEED * t
		_pose_consist_back(_train, _rail, back, Trains.CAR, Trains.GAP)
		_riders.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	else:
		_road_pose(_roadster, _road, t * CAR_SPEED, 1.15)
		_road_pose(_kadilak, _deck_west, t * CAR_SPEED, 1.55)
		var head := _train_start - TRAIN_LEAD + TRAIN_SPEED * t
		_pose_consist(_train, _rail, head, Trains.CAR, Trains.GAP)
		if _cycle.point_count > 1:
			_riders.set_instance_transform(0, _upright_pose(_cycle, CYCLE_START + t * 4.25))
	_pose_guests(t)
	_pose_pigeons(t)
	if _walk2.point_count > 1:
		var s2 := 2.0 + t * 1.0
		var at2 := _walk2.sample_baked(s2)
		var lead2 := _walk2.sample_baked(s2 + CityLife.LEAD)
		var b2 := Basis(Vector3.UP, atan2(at2.x - lead2.x, at2.z - lead2.z))
		_walk2_man.set_instance_transform(0, Transform3D(b2, at2))
		_walk2_dog.set_instance_transform(0, Transform3D(b2.scaled(Vector3.ONE * CityLife.DOG_SCALE), lead2 + b2.x * 0.35))
	if _foot.point_count > 1:
		for i in DOG_STARTS.size():
			var s := float(DOG_STARTS[i]) + t * 1.08
			var at := _foot.sample_baked(s)
			var lead := _foot.sample_baked(s + CityLife.LEAD)
			var yaw := atan2(at.x - lead.x, at.z - lead.z)
			var basis := Basis(Vector3.UP, yaw)
			_walkers.set_instance_transform(i, Transform3D(basis, at))
			_dogs.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * CityLife.DOG_SCALE), lead + basis.x * 0.35))


## The sun holds still through the take, so no shadow moves (F 2026-12-11: "fix the time"): the
## game clock stays at F's 13:25 and its golden light (dev_flags._powisle_shot).
func _hold_clock() -> void:
	var tod: Object = _main.get("tod")
	if tod != null:
		tod.set("speed", 0.0)
		tod.set("hold_speed", 0.0)


## The everyday riders come back if the scene goes on without the reel (tests, a reload).
func _exit_tree() -> void:
	CityLife.no_riders = false


## START delays the clock after loading. Hold the final pose when the 12 s take ends (the clock
## stays held after it too).
func _process(dt: float) -> void:
	_hold_clock()
	if not bool(_main.get("_started")):
		return
	if not _rolling and _elapsed >= _start:
		_rolling = true
		print("reel: powisle t 0 at game frame %d" % int(_main.get("frame")))
	var t := _elapsed - _start
	if not _posed_last:
		_pose(clampf(t, 0.0, LENGTH))
		_posed_last = t >= LENGTH
	_elapsed += dt
