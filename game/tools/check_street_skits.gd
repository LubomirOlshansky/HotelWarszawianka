extends SceneTree
## Exercise the authored cast and the crash owner's ordinary placement and cleanup paths.
## Use both kerbs and mirrors, and inspect the visible boxes throughout each clip and dodge.
## godot --headless --path game --quit-after 4200 --fixed-fps 60 --script res://tools/check_street_skits.gd -- --nosave

const Skits := preload("res://scripts/street_skits.gd")
const Crashes := preload("res://scripts/crash_scenes.gd")
const Cast := preload("res://scripts/scene_cast.gd")
const Props := preload("res://scripts/scene_props.gd")
const Models := preload("res://scripts/models.gd")
const Pavement := preload("res://scripts/pavement_scenes.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Fakes := preload("res://tools/fakes.gd")
const DT := 1.0 / 30.0

var problems := {}
var _bind_times := PackedInt32Array()
var _activate_times := PackedInt32Array()
var _model_bounds := {}
var _person_points := {}
var _map := Fakes.FlatMap.new()
var _cam := Camera3D.new()
var _traffic := Traffic.new()
var _crashes := Crashes.new()
var _graph: LaneGraph
var _player := [Vector3(359, 0, 0), 36.0, false]


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	root.size = Vector2i(960, 540)
	await _fixture()
	var catalogue: Dictionary = Skits.catalog()["kinds"]
	var expected := ["pizza_car", "kebab_car", "pierog_car", "three_couriers", "minute_van", "locker",
			"melons", "sofa", "inspector", "tow_owner", "film_set", "scooter_spot"]
	_expect(catalogue.size() == expected.size() and expected.all(func(id: String) -> bool: return catalogue.has(id)), "catalogue fixtures")
	_check_words(catalogue)
	for kind: String in catalogue:
		_check_hours_and_bags(kind, catalogue[kind])
		await _check_cast(kind, catalogue[kind])
	_check_switches()
	_check_owner(expected)
	_check_preparation()
	_check_rollback()
	for problem: String in problems.values():
		print("check_street_skits: ", problem)
	if problems.is_empty():
		_bind_times.sort()
		_activate_times.sort()
		print("check_street_skits: OK (%d kinds, both kerbs and mirrors, 50 rebinds each; bind/wake p95 %d µs, max %d µs; activation max %d µs)"
				% [catalogue.size(), _bind_times[floori(_bind_times.size() * .95)], _bind_times[-1], _activate_times[-1]])
	quit(0 if problems.is_empty() else 1)


func _fixture() -> void:
	root.add_child(_map)
	_graph = LaneGraph.new({"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0], "k": "primary", "n": 1,
				"lw": 3.25, "o": 0.0, "v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"}]}, _map)
	root.add_child(_cam)
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_cam.make_current()
	root.add_child(_traffic)
	_traffic.setup(_graph, _map, _cam, {})
	_traffic.spawning = false
	_traffic.player_on_road = false
	_traffic.set_process(false)
	_traffic.set_physics_process(false)
	var walkers := Pedestrians.new()
	root.add_child(walkers)
	walkers.set_process(false)
	await walkers.setup(_map, null, null, {"paths": [
			{"k": "foot", "w": 0.5, "p": [0.0, 8.1, 340.0, 8.1]},
			{"k": "foot", "w": 0.5, "p": [0.0, -8.1, 340.0, -8.1]},
			{"k": "foot", "w": 0.5, "p": [345.0, 9.1, 1200.0, 9.1]},
			{"k": "foot", "w": 0.5, "p": [345.0, -9.1, 1200.0, -9.1]}]})
	var soft := SoftThings.new()
	root.add_child(soft)
	soft.set_physics_process(false)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var dialogue := Fakes.Dialogue.new()
	root.add_child(dialogue)
	dialogue.bubbles = Fakes.Bubbles.new()
	root.add_child(dialogue.bubbles)
	_crashes.traffic = _traffic
	_crashes.graph = _graph
	_crashes.map = _map
	_crashes.walkers = walkers
	_crashes.hud = hud
	_crashes.dialogue = dialogue
	_crashes.vehicle = func() -> Array: return _player
	_crashes.pavement.graph = _graph
	_crashes.pavement.map = _map
	_crashes.pavement.join(walkers, soft, null, _traffic, null, func(_at: Vector3, _from: Vector3) -> bool: return true)
	root.add_child(_crashes)
	_crashes.set_process(false)
	_crashes.setup(2012)
	await physics_frame


func _check_hours_and_bags(kind: String, spec: Dictionary) -> void:
	var hours: Array = spec["hours"]
	_expect(Skits.open(kind, hours[0]) and Skits.open(kind, hours[0] + 24.0), kind + " opening")
	var always: bool = hours[0] == 0 and hours[1] == 24
	_expect(Skits.open(kind, hours[1]) == always, kind + " closing")
	_expect(Skits.open(kind, 0.0) == (hours[0] == 0 or hours[1] < hours[0]), kind + " midnight")
	var skits := _crashes.skits
	var last := -1
	for cycle in 4:
		var seen := {}
		for i in spec["endings"].size():
			var index := skits.next_ending(kind)
			_expect(index == skits.next_ending(kind), kind + " unseen ending was spent")
			_expect(not seen.has(index) and index != last, kind + " repeated ending")
			seen[index] = true
			last = index
			skits.witnessed(kind, index)


func _check_words(catalogue: Dictionary) -> void:
	var file: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var brand: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var tags := {}
	for line: Array in file[Skits.LINES]:
		_expect(line.size() == 3 and line[0] != "" and line[1] != "" and line[0].length() <= 70
				and line[1].length() <= 70, "word pair " + str(line))
		tags[line[2]["only"]] = true
		var s: String = (line[0] + " " + line[1]).to_lower()
		var boundary := RegEx.new()
		for blocked: String in brand["names"] + brand["rejected"]:
			boundary.compile("(?<![\\p{L}\\p{N}])" + blocked.replace(".", "\\.") + "(?![\\p{L}\\p{N}])")
			_expect(boundary.search(s) == null, "brand " + blocked)
	for spec: Dictionary in catalogue.values():
		for end: Dictionary in spec["endings"]:
			for cue: Array in end["talk"]:
				_expect(tags.has(cue[2]), "%s/%s has no bilingual line" % [spec["id"], cue[2]])


func _check_cast(kind: String, spec: Dictionary) -> void:
	var skits := _crashes.skits
	for i in spec["endings"].size():
		for left: bool in [false, true]:
			for mirror: bool in [false, true]:
				var lay := _strip(kind, _test_metres(kind), left)
				_expect(_crashes.pavement.is_free(lay), kind + " does not fit the surveyed kerb")
				var basis := Skits.axes(lay, mirror)
				_expect(Vector2(basis.z.x, basis.z.z).dot(lay["out"]) < -0.99, "across points into the wall")
				_expect(Vector2(basis.x.x, basis.x.z).dot(lay["along"]) * (-1.0 if mirror else 1.0) > 0.99,
						"mirror changes the axis towards the road")
				var drivers := skits.acquire(kind, i, lay, mirror, _traffic, 0, 0, _map.ground_height)
				_expect(drivers.size() == spec["cars"].size(), kind + " acquire cast cars")
				skits.bind(kind, i, lay, mirror, _map.ground_height, drivers)
				_expect(skits.cast._people.multimesh.mesh.get_surface_count() == 1 						and skits.cast._things.multimesh.mesh.get_surface_count() == 1, kind + " batches")
				for phase in [Cast.Clip.LOOP, Cast.Clip.ACT]:
					if phase == Cast.Clip.ACT:
						skits.cast.play(Cast.Clip.ACT)
					for frame in ceili(skits.cast.length() / DT) + 1:
						if phase == Cast.Clip.ACT:
							skits.move_cars(_traffic, drivers)
						_swept(skits.cast, lay, drivers)
						skits.cast.pose(DT)
				# Cross the cast with a fast car to exercise both the jump and the walk back.
				skits.cast.wake()
				var spot := skits.cast.at(spec["cast"][0]["id"])
				var dir := basis.x * 12.0
				var car_at := spot - dir * .3
				_expect(skits.cast.dodge(car_at, Vector2(dir.x, dir.z)) > 0, kind + " cast does not dodge")
				for frame in 90:
					if frame == 27:
						skits.cast.dodge(car_at + dir * 3.0, Vector2.ZERO)
					skits.cast.pose(DT)
					_swept(skits.cast, lay, drivers)
				for member in skits.cast._escape.size():
					for landing: Vector2 in skits.cast._escape[member]:
						skits.cast.wake()
						skits.cast._leap(member, landing)
						for frame in 12:
							skits.cast.pose(DT)
							_swept(skits.cast, lay, drivers)
				for d: Traffic.Driver in drivers:
					_traffic.drop_parked(d)
				skits.clear(null)
	# Exercise reuse at a new origin and level. Keep the exact same nodes and drawing/solid resources.
	var nodes := get_node_count()
	var resources := []
	for i in 50:
		if i % 5 == 0:
			await process_frame
		var lay := _strip(kind, 390.0 + i, i % 2 == 0)
		var begin := Time.get_ticks_usec()
		skits.bind(kind, 0, lay, i % 3 == 0, func(_x: float, _z: float) -> float: return i * 0.2, [])
		_bind_times.append(Time.get_ticks_usec() - begin)
		var cast := skits.cast
		var used := [cast._people.multimesh.get_rid(), cast._things.multimesh.get_rid(),
				cast._body.get_rid() if cast._body != null else RID()]
		if i == 0:
			resources = used
		_expect(resources == used and cast.leaps == 0 and cast.clock == 0.0
				and cast.clip == Cast.Clip.LOOP and absf(cast.middle.y - i * 0.2) < .001, kind + " bind state")
		_expect(cast._people.multimesh.custom_aabb.has_point(cast.middle), kind + " stale drawing bounds")
		var body := cast._body
		_expect(body == null or (body.collision_layer == 1 and body.position.distance_to(cast.middle) < 4.0), kind + " dead solid")
		cast.play(Cast.Clip.ACT)
		cast.pose(.25)
		skits.clear(null)
		_expect(get_node_count() == nodes and not cast.visible and (body == null or body.collision_layer == 0),
				kind + " leaked nodes, poses or collision")


func _swept(cast: Cast, lay: Dictionary, drivers: Array) -> void:
	var members: Array = cast.spec["cast"]
	for i in members.size():
		var row: Dictionary = members[i]
		var person := not row.has("thing")
		var buf := cast._people_buf if person else cast._things_buf
		var b := cast._slot[i] * 16
		var from := Transform3D(Basis(Vector3(buf[b], buf[b+4], buf[b+8]), Vector3(buf[b+1], buf[b+5], buf[b+9]),
				Vector3(buf[b+2], buf[b+6], buf[b+10])), Vector3(buf[b+3], buf[b+7], buf[b+11]))
		if from.basis.x.length_squared() < .001:
			continue
		var id: String = row.get("thing", "person")
		var bounds := _bounds(id, int(cast._pose[i]))
		_box(cast.spec["id"], row["id"], bounds, from, lay,
				_person_points[clampi(int(cast._pose[i]), 0, 3)] if person else PackedVector3Array())
	if cast._body != null:
		var box: BoxShape3D = cast._body.get_child(0).shape
		_box(cast.spec["id"], "solid", AABB(-box.size * .5, box.size), cast._body.transform, lay)
	for i in drivers.size():
		var d: Traffic.Driver = drivers[i]
		var from := Transform3D(Basis(Vector3.UP, d.yaw), d.pos)
		var box := AABB(Vector3(-d.size.x / 2, 0.0, -d.size.z / 2), d.size)
		_box(cast.spec["id"], cast.spec["cars"][i]["role"], box, from, lay)
		_expect(d.parked and d.reg < 0 and d.near_occupant >= 0, "traffic car in a lane")


func _bounds(id: String, pose: int) -> AABB:
	var key := "%s/%d" % [id, pose]
	if not _model_bounds.has(key):
		var b := AABB()
		if id == "person":
			var poses := [{}, Props.SKIT_ARMS_UP, Props.SKIT_POINT, Models.PERSON_SIT]
			var shape := Models.person_shape(poses[clampi(pose, 0, 3)])
			_person_points[clampi(pose, 0, 3)] = shape.pos
			b = AABB(shape.pos[0], Vector3.ZERO)
			for v: Vector3 in shape.pos:
				b = b.expand(v)
		else:
			for box: Array in Props.boxes(id):
				var part := AABB(box[0] - box[1] * .5, box[1])
				b = b.merge(part) if b.has_volume() else part
		_model_bounds[key] = b
	return _model_bounds[key]


func _box(kind: String, id: String, bounds: AABB, from: Transform3D, lay: Dictionary,
		points := PackedVector3Array()) -> void:
	for i in 8:
		if _outside(from * bounds.get_endpoint(i), lay):
			if not points.is_empty():
				# A rotated bounding box can stick out where there is no arm or leg.
				for point: Vector3 in points:
					if _outside(from * point, lay):
						_overhang(kind, id, from * point, lay)
						return
			else:
				_overhang(kind, id, from * bounds.get_endpoint(i), lay)
			return


func _outside(p: Vector3, lay: Dictionary) -> bool:
	var room: Vector2 = lay["room"]
	var middle: Vector2 = lay["mid"]
	var rel := Vector2(p.x, p.z) - middle
	return absf(rel.dot(lay["along"])) > room.x * .5 - .04 or absf(rel.dot(lay["out"])) > room.y * .5 - .04 \
			or p.y > lay["height"] + .001


func _overhang(kind: String, id: String, p: Vector3, lay: Dictionary) -> void:
	var middle: Vector2 = lay["mid"]
	var rel := Vector2(p.x, p.z) - middle
	_expect(false, "%s/%s leaves strip at x %.2f out %.2f height %.2f" % [kind, id,
			rel.dot(lay["along"]), rel.dot(lay["out"]), p.y], kind + "/" + id)


func _test_metres(kind: String) -> float:
	return 280.0 if Skits.room(kind).y < 4.2 else 400.0


func _strip(kind: String, s: float, left: bool) -> Dictionary:
	var lay := Pavement.strip(_graph, 0, s, left, Skits.room(kind))
	lay["height"] = Skits.entry(kind)["height"]
	return lay


func _check_switches() -> void:
	var data := Skits.catalog()
	var spec := Skits.entry("pizza_car")
	var share: float = spec["share"]
	spec["share"] = 0.0
	_expect(not _crashes.skits.enabled("pizza_car") and _crashes.skits.enabled("kebab_car"), "zero share switch")
	spec["share"] = share
	data["on"] = false
	_expect(not _crashes.skits.enabled("pizza_car") and not _crashes.skits.enabled("kebab_car"), "master switch")
	data["on"] = true


func _check_owner(kinds: Array) -> void:
	var from := Vector2(359, 0)
	_crashes.hour = func() -> float: return 12.0
	_expect(_crashes._small_shares().has("locker"), "daytime skit is not eligible")
	_crashes.hour = func() -> float: return 2.5
	_expect(not _crashes._small_shares().has("locker"), "closed skit is eligible")
	_crashes.hour = func() -> float: return 12.0
	for kind: String in kinds:
		var metres := _test_metres(kind)
		for flag: String in [kind, "%s,%d,0" % [kind, metres]]:
			_crashes.test_flag(flag, Vector2(metres - 41.0, 0), Vector2.RIGHT)
			_expect(not _crashes.scene.is_empty(), flag + " did not place")
			if not _crashes.scene.is_empty():
				_expect(_crashes.scene["kind"] == kind and _traffic.scene_hint.edge == -1 and _crashes.hud.scene_mark == Vector2.INF,
						kind + " has a crash marker or a lane hint")
				if flag.contains(","):
					_expect(absf(float(_crashes.scene["mid"].x) - metres) < .01, kind + " missed coordinates")
			_crashes.clear()
		var lay := _strip(kind, metres, false)
		var spot := {"e": 0, "lane": 0, "s0": metres - Crashes.scene_span(kind) * 0.5,
				"ending": _crashes.skits.next_ending(kind), "mirror": false, "lay": lay}
		var begin := Time.get_ticks_usec()
		_expect(_crashes._place_prepared(spot, from, kind), kind + " activation")
		_activate_times.append(Time.get_ticks_usec() - begin)
		_crashes.clear()
	var lay := _strip("film_set", 400.0, false)
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.rotation = Vector3(0, -PI * .5, 0)
	_cam.position = Vector3(350.0, 6.5, 0)
	_cam.reset_physics_interpolation()
	_traffic._update_view()
	_expect(not Skits.hidden(lay, _cam, _map), "open skit in the lens was hidden")
	_cam.rotate_y(PI)
	_cam.reset_physics_interpolation()
	_expect(Skits.hidden(lay, _cam, _map), "skit behind the lens was visible")
	_cam.fov = 50.0
	_cam.near = 2.5
	_cam.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-17.0), -PI * .5, 0.0)), Vector3(347.5, 6.5, 0.0))
	_cam.reset_physics_interpolation()
	_traffic._update_view()
	_crashes.entrance_near = func(q: Vector2, reach: float) -> bool: return q.distance_to(Vector2(436.0, 0)) < reach
	_expect(not _crashes._skit_off_entrances(lay), "footprint can cross the entrance buffer")
	_crashes.entrance_near = Callable()
	_crashes.test_flag("film_set,400,0", from, Vector2.RIGHT)
	if _crashes.scene.is_empty():
		_expect(false, "film take did not stage")
		return
	_crashes._heading = Vector2.RIGHT
	for i in 12:
		_crashes._skit_step(DT)
	_expect(_crashes.scene["skit_beat"] == Crashes.SkitBeat.SETUP, "act before 40 m")
	_player[0] = Vector3(362, 0, 0)
	for i in 95:
		_crashes._skit_step(DT)
	_expect(_crashes.scene["skit_beat"] == Crashes.SkitBeat.HOLD and not _crashes._recency.needs_observation(),
			"film take did not reach and register its held payoff")
	_expect(_crashes.dialogue.count(Skits.LINES, "film_stop") + _crashes.dialogue.count(Skits.LINES, "film_yes") == 1,
			"the director's take did not deliver exactly one speech cue")
	_crashes.hushed = func() -> bool: return true
	_crashes._skit_step(DT)
	_crashes.step(.5)
	_expect(not _crashes.scene.is_empty() and _crashes.scene["skit_beat"] == Crashes.SkitBeat.HUSHED
			and _crashes.skits.mouths.is_empty(), "hush must stop the take and hold visible obstruction")
	_cam.rotate_y(PI)
	_cam.reset_physics_interpolation()
	_traffic._update_view()
	_crashes.step(.5)
	_expect(_crashes.scene.is_empty(), "hushed skit did not clear out of view")
	_crashes.hushed = Callable()


func _check_preparation() -> void:
	_player[0] = Vector3(410.0, 0.0, 0.0)
	_crashes._heading = Vector2.RIGHT
	_crashes._last_at = Vector2(405.0, 0.0)
	_crashes.wait = INF
	_crashes.small_wait = 0.0
	_crashes._retry_at[false] = 0.0
	_crashes._recency = Crashes.Rules.Recency.new()
	_crashes._next_kind[false] = "film_set"
	_crashes.step(.5)
	_expect(_crashes.scene.is_empty() and not _crashes._pending.is_empty(), "one-lane schedule did not prepare a skit")
	if _crashes._pending.is_empty():
		return
	var at: Vector2 = _crashes._pending["lay"]["mid"]
	_crashes.entrance_near = func(q: Vector2, reach: float) -> bool: return q.distance_to(at) < reach
	_crashes.step(.5)
	_expect(_crashes.scene.is_empty() and _crashes._pending.is_empty(), "a new target did not cancel the prepared skit")
	_crashes.entrance_near = Callable()
	_crashes._retry_at[false] = 0.0
	_crashes._next_kind[false] = "film_set"
	_crashes.step(.5)
	_crashes.hour = func() -> float: return 23.0
	_crashes.step(.5)
	_expect(_crashes.scene.is_empty() and _crashes._pending.is_empty(), "closed hours did not cancel the prepared skit")
	_crashes.hour = func() -> float: return 12.0


func _check_rollback() -> void:
	var lay := _strip("tow_owner", 400.0, false)
	var vans: Array[Traffic.Driver] = []
	while true:
		var d := _traffic.add_parked_car(0, 600.0, Vector3(600, 0, 0), 0, 0, 0, Color.WHITE, Traffic.Kind.VAN)
		if d == null:
			break
		vans.append(d)
	var cars_free := _traffic._free_slots[Traffic.Kind.CAR].size()
	var blocked := _crashes.skits.acquire("tow_owner", 0, lay, false, _traffic, 0, 0, _map.ground_height)
	_expect(blocked.is_empty() and _traffic._free_slots[Traffic.Kind.CAR].size() == cars_free, "first pool failure")
	for d: Traffic.Driver in vans:
		_traffic.drop_parked(d)
	var cars: Array[Traffic.Driver] = []
	while true:
		var d := _traffic.add_parked_car(0, 600.0, Vector3(600, 0, 0), 0, 0, 0, Color.WHITE)
		if d == null:
			break
		cars.append(d)
	var vans_free := _traffic._free_slots[Traffic.Kind.VAN].size()
	_crashes.test_flag("tow_owner,400,0", Vector2(359, 0), Vector2.RIGHT)
	_expect(_crashes.scene.is_empty() and _crashes.skits.cast == null and _traffic._free_slots[Traffic.Kind.VAN].size() == vans_free,
			"later pool failure leaked the tow truck or the cast")
	for d: Traffic.Driver in cars:
		_traffic.drop_parked(d)


func _expect(ok: bool, problem: String, key := "") -> void:
	if not ok:
		var id := problem if key.is_empty() else key
		if not problems.has(id):
			problems[id] = problem
