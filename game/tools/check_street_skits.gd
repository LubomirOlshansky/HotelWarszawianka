extends SceneTree
## Exercise the authored cast and the crash owner's ordinary placement and cleanup paths.
## Use both kerbs and mirrors. Check the approach sightline, then the swept boxes through the clips and dodges.
## godot --headless --path game --quit-after 4200 --fixed-fps 60 --script res://tools/check_street_skits.gd -- --nosave

const Skits := preload("res://scripts/street_skits.gd")
const Crashes := preload("res://scripts/crash_scenes.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Cast := preload("res://scripts/scene_cast.gd")
const Props := preload("res://scripts/scene_props.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Models := preload("res://scripts/models.gd")
const Pavement := preload("res://scripts/pavement_scenes.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Fakes := preload("res://tools/fakes.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const SAMPLE_COUNT := 1684
const CITY_CENTRE := Rect2(-1850, -1600, 2550, 3100)
const DT := 1.0 / 30.0

var problems := {}
var _bind_times := PackedInt32Array()
var _activate_times := PackedInt32Array()
var _model_bounds := {}
var _person_points := {}
var _prop_points := {}
var _map := Fakes.FlatMap.new()
var _cam := Camera3D.new()
var _traffic := Traffic.new()
var _crashes := Crashes.new()
var _graph: LaneGraph
var _player := [Vector3(358, 0, 0), 36.0, false]


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_street_skits")
	_go.call_deferred()


func _go() -> void:
	# The flag's probe takes itself away after two frames; the node counts below must not include it.
	for i in 4:
		await process_frame
	root.size = Vector2i(960, 540)
	await _fixture()
	var catalogue: Dictionary = Skits.catalog()["kinds"]
	for style: Array in ScenePeople.ROLES.values():
		_expect(int(style[0]) >= 0 and int(style[0]) < (1 << ScenePeople.LOOK_COUNT), "person look exceeds its bits")
	var expected := ["pizza_car", "kebab_car", "pierog_car", "three_couriers", "minute_van", "locker",
			"melons", "sofa", "inspector", "tow_owner", "film_set", "scooter_spot"]
	_expect(catalogue.size() == expected.size() and expected.all(func(id: String) -> bool: return catalogue.has(id)), "catalogue fixtures")
	_check_words(catalogue)
	var enabled := []
	for kind: String in catalogue:
		for row: Dictionary in catalogue[kind]["cast"]:
			_expect(row.has("thing") or ScenePeople.ROLES.has(row.get("role", "")), "%s/%s has no person role" % [kind, row["id"]])
		if Skits.weight(kind) > 0.0:
			var room := Skits.room(kind)
			_expect(room.x <= Pavement.ALONG * 2.0 + .001 and room.y <= Pavement.STRIP + .001, kind + " exceeds old kerb strip")
			enabled.append(kind)
			_check_hours_and_bags(kind, catalogue[kind])
			await _check_cast(kind, catalogue[kind])
	_expect(expected.slice(0, 5).all(func(id: String) -> bool: return enabled.has(id)), "a priority skit was disabled")
	_check_switches()
	_check_owner(enabled)
	_check_preparation()
	_check_kemal_after_just_drive()
	_check_rollback()
	await _check_city_fit(enabled)
	for problem: String in problems.values():
		print("check_street_skits: ", problem)
	if problems.is_empty():
		_bind_times.sort()
		_activate_times.sort()
		print("check_street_skits: OK (%d kinds, both kerbs and mirrors, 50 rebinds each; bind/wake p95 %d µs, max %d µs; activation max %d µs)"
				% [enabled.size(), _bind_times[floori(_bind_times.size() * .95)], _bind_times[-1], _activate_times[-1]])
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
			{"k": "foot", "w": 0.5, "p": [0.0, 5.0, 1200.0, 5.0]},
			{"k": "foot", "w": 0.5, "p": [0.0, -5.0, 1200.0, -5.0]}]})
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
		var short := Dialogue.caption(line, true)
		_expect(short.all(func(text: String) -> bool: return not text.is_empty() and text.length() <= 28 and not text.contains("\n")),
				"driving line > 28 characters or more than one line " + str(short))
		var s: String = (line[0] + " " + line[1] + " " + short[0] + " " + short[1]).to_lower()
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
				var lay := _strip(kind, 400.0, left)
				_expect(_crashes.pavement.is_free(lay), kind + " does not fit the surveyed kerb")
				var end_on := bool(spec.get("end_on", false))
				var basis := Skits.axes(lay, mirror, end_on)
				var across_sign := 1.0 if mirror and end_on else -1.0
				var along_sign := -1.0 if mirror and not end_on else 1.0
				_expect(Vector2(basis.z.x, basis.z.z).dot(lay["out"]) * across_sign > .99, "wrong kerb axis")
				_expect(Vector2(basis.x.x, basis.x.z).dot(lay["along"]) * along_sign > .99, "wrong driving axis")
				var drivers := skits.acquire(kind, i, lay, mirror, _traffic, 0, 0, _map.ground_height)
				_expect(drivers.size() == spec["cars"].size(), kind + " acquire cast cars")
				skits.bind(kind, i, lay, mirror, _map.ground_height, drivers)
				_check_approach(skits.cast, lay)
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


## Inspect the transforms that reach the two batches. The backing face of a worn bag
## is local +Z, while roof signs and locker doors are local -Z.
func _check_approach(cast: Cast, lay: Dictionary) -> void:
	var kind: String = cast.spec["id"]
	var names: Array = ["roof"] if kind in ["pizza_car", "kebab_car", "pierog_car"] else []
	if kind == "locker":
		names = ["wall"]
	elif kind == "three_couriers":
		names = ["bag_1", "bag_2", "bag_3"]
	if names.is_empty():
		return
	var along: Vector2 = lay["along"]
	var out: Vector2 = lay["out"]
	var start: Vector2 = lay["mid"] - along * 20.0 - out * (Pavement.STRIP * .5 + 1.625)
	var eye := Vector3(start.x, 6.5, start.y)
	var driving := Vector3(along.x, 0, along.y)
	var members: Array = cast.spec["cast"]
	var people := []
	for i in members.size():
		if cast._is_person[i] != 0:
			var look := int(cast._outfit[i] / 16.0)
			people.append([_bounds("person", cast._pose[i], look), _draw_transform(cast, i).affine_inverse()])
	for name: String in names:
		var i: int = cast._ids[name]
		var pose := _draw_transform(cast, i)
		var rear := kind == "three_couriers"
		var normal := pose.basis.z.normalized() * (1.0 if rear else -1.0)
		_expect(normal.dot(-driving) > .98, "%s/%s faces away from the approach" % [kind, name])
		# Test the actual panels and toppings, including the curved outline.
		var face := Vector3.BACK if rear else Vector3.FORWARD
		var panels: PackedVector3Array = Props.skit_geometry(members[i]["thing"], face)[1]
		_expect(not panels.is_empty(), "%s/%s has no panel facing the approach" % [kind, name])
		for point: Vector3 in panels:
			var p := pose * point
			for person: Array in people:
				var bounds: AABB = person[0]
				var inverse: Transform3D = person[1]
				_expect(bounds.intersects_segment(inverse * eye, inverse * p) == null,
						"%s/%s is covered from 20 m on the driving approach" % [kind, name])


func _draw_transform(cast: Cast, i: int) -> Transform3D:
	var buf := cast._people_buf if cast._is_person[i] != 0 else cast._things_buf
	var b := cast._slot[i] * 16
	return Transform3D(Basis(Vector3(buf[b], buf[b+4], buf[b+8]), Vector3(buf[b+1], buf[b+5], buf[b+9]),
			Vector3(buf[b+2], buf[b+6], buf[b+10])), Vector3(buf[b+3], buf[b+7], buf[b+11]))


func _swept(cast: Cast, lay: Dictionary, drivers: Array) -> void:
	var members: Array = cast.spec["cast"]
	for i in members.size():
		var row: Dictionary = members[i]
		var person := not row.has("thing")
		var from := _draw_transform(cast, i)
		if from.basis.x.length_squared() < .001:
			continue
		var id: String = row.get("thing", "person")
		var pose := int(cast._pose[i])
		var look := int(cast._outfit[i] / 16.0) if person else 0
		var bounds := _bounds(id, pose, look)
		var roof_extra := float(cast.spec.get("roof_overhang", 0.0)) if row["id"] == "roof" else 0.0
		var points: PackedVector3Array = _person_points[Vector2i(pose, look)] if person else _prop_points[id]
		_box(cast.spec["id"], row["id"], bounds, from, lay, points, roof_extra)
	if cast._body != null:
		var box: BoxShape3D = cast._body.get_child(0).shape
		_box(cast.spec["id"], "solid", AABB(-box.size * .5, box.size), cast._body.transform, lay)
	for i in drivers.size():
		var d: Traffic.Driver = drivers[i]
		var from := Transform3D(Basis(Vector3.UP, d.yaw), d.pos)
		var box := AABB(Vector3(-d.size.x / 2, 0.0, -d.size.z / 2), d.size)
		_box(cast.spec["id"], cast.spec["cars"][i]["role"], box, from, lay)
		_expect(d.parked and d.reg < 0 and d.near_occupant >= 0, "traffic car in a lane")
		_expect(d.size.x <= 1.601 and absf(Vector2(from.basis.z.x, from.basis.z.z).dot(lay["along"])) > .999,
				"parked skit car is wide or points across the kerb")


func _bounds(id: String, pose: int, look := 0) -> AABB:
	var key := "%s/%d/%d" % [id, pose, look]
	if not _model_bounds.has(key):
		var b := AABB()
		if id == "person":
			var shape := ScenePeople.shape(ScenePeople.POSES[ScenePeople.Family.SKIT][clampi(pose, 0, 3)])
			var visible_points := PackedVector3Array()
			for i in shape.pos.size():
				if ScenePeople.shows(shape.uv[i], look):
					visible_points.append(shape.pos[i])
			_person_points[Vector2i(pose, look)] = visible_points
			b = AABB(visible_points[0], Vector3.ZERO)
			for v: Vector3 in visible_points:
				b = b.expand(v)
		else:
			var points: PackedVector3Array = Props.skit_geometry(id)[0]
			_expect(not points.is_empty(), id + " has no prop geometry")
			if not points.is_empty():
				b = AABB(points[0], Vector3.ZERO)
				for point: Vector3 in points:
					b = b.expand(point)
			_prop_points[id] = points
		_model_bounds[key] = b
	return _model_bounds[key]


func _box(kind: String, id: String, bounds: AABB, from: Transform3D, lay: Dictionary,
		points := PackedVector3Array(), roof_extra := 0.0) -> void:
	for i in 8:
		if _outside(from * bounds.get_endpoint(i), lay, roof_extra):
			if not points.is_empty():
				# A rotated bounding box can stick out where there is no arm or leg.
				for point: Vector3 in points:
					if _outside(from * point, lay, roof_extra):
						_overhang(kind, id, from * point, lay)
						return
			else:
				_overhang(kind, id, from * bounds.get_endpoint(i), lay)
			return


func _outside(p: Vector3, lay: Dictionary, roof_extra: float) -> bool:
	var room: Vector2 = lay["skit_room"]
	var middle: Vector2 = lay["mid"]
	var rel := Vector2(p.x, p.z) - middle
	var cross_limit := room.y * .5 - .04 + (roof_extra if p.y >= 1.6 else 0.0)
	return absf(rel.dot(lay["along"])) > room.x * .5 - .04 or absf(rel.dot(lay["out"])) > cross_limit \
			or p.y > lay["height"] + .001


func _overhang(kind: String, id: String, p: Vector3, lay: Dictionary) -> void:
	var middle: Vector2 = lay["mid"]
	var rel := Vector2(p.x, p.z) - middle
	_expect(false, "%s/%s leaves strip at x %.2f out %.2f height %.2f" % [kind, id,
			rel.dot(lay["along"]), rel.dot(lay["out"]), p.y], kind + "/" + id)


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
	_expect(_crashes._small_shares().has("melons"), "daytime skit is not eligible")
	_crashes.hour = func() -> float: return 2.5
	_expect(not _crashes._small_shares().has("melons"), "closed skit is eligible")
	_crashes.hour = func() -> float: return 12.0
	for kind: String in kinds:
		var metres := 400.0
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
	var skits := _crashes.skits
	skits.bind("film_set", 0, lay, false, _map.ground_height, [])
	var dialogue := Fakes.Dialogue.new()
	skits.say(dialogue, "actor_a", "")
	var anchor: Callable = dialogue.anchors[0]
	var mouth: Vector3 = anchor.call()
	var feet := skits.cast.at("actor_a")
	_expect(mouth.y - feet.y >= 1.5 and mouth.y - feet.y <= 2.5, "skit speech anchor should be at the actor's head")
	skits.clear(dialogue)
	dialogue.free()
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
	_player[0] = Vector3(393, 0, 0)
	for i in 75:
		_crashes._skit_step(DT)
	_expect(not _crashes.scene["skit_spoke"], "the director spoke beside the car")
	_crashes.clear()
	_crashes._recency = Crashes.Rules.Recency.new()
	_crashes.test_flag("film_set,400,0", from, Vector2.RIGHT)
	_player[0] = Vector3(353, 0, 0)
	_player[1] = 70.0
	for i in 31:
		_crashes._skit_step(DT)
	_expect(_crashes.scene["skit_beat"] == Crashes.SkitBeat.ACT and not _crashes.scene["skit_spoke"],
			"the director spoke before 45 m")
	_player[0] = Vector3(362, 0, 0)
	_player[1] = 36.0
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
	_crashes._next_kind[false] = "three_couriers"
	_crashes.hour = func() -> float: return 1.99
	_crashes.step(.5)
	_expect(_crashes._pending.get("kind", "") == "three_couriers", "three couriers did not prepare just before closing")
	_crashes.hour = func() -> float: return 2.0
	_crashes.step(.5)
	_expect(_crashes.scene.is_empty() and _crashes._pending.is_empty(), "closed hours did not cancel the prepared skit")
	_crashes.hour = func() -> float: return 12.0
	_check_promise()


## A mission's sure scene (tajny_klient.gd): it doesn't wait for the draw's clock, outlives one nobody saw, and ends
## with the first one that was seen.
func _check_promise() -> void:
	var told := [0]
	_crashes._retry_at[false] = 0.0
	_crashes.small_wait = INF
	_crashes._next_kind[false] = "film_set"
	_crashes.promise(["crash", "pizza_car"], func() -> void: told[0] += 1)
	var request := _crashes._active_promise()
	_expect(request != null and request.kinds == ["pizza_car"], "a mission may ask for a small scene only")
	_crashes.step(.5)
	_expect(_crashes._pending.get("kind", "") == "pizza_car", "a promised scene waited for the draw: %s" % [_crashes._pending.get("kind", "")])
	_crashes._cancel_prepared()
	_expect(_crashes._active_promise() == request and told[0] == 0, "a promised scene nobody saw was forgotten")
	_crashes.test_flag("pizza_car,400,0", Vector2(359, 0), Vector2.RIGHT)
	_crashes._recency.reset_action()
	for i in 20:
		_crashes._observe(true, 0.1)
	_expect(_crashes._active_promise() == null and told[0] == 1, "a promised scene that was seen is asked for again (%d told)" % told[0])
	_crashes.clear()
	_crashes.promise(["pizza_car"])
	_expect(_crashes._due_kind(false) != "pizza_car" and _crashes._active_promise() == null, "the same scene promised twice within its rest")
	# One that finds no room gives its turn to the next, and the van waits for one round only.
	_crashes._recency = Crashes.Rules.Recency.new()
	_crashes.promise(["pizza_car", "film_set"])
	request = _crashes._active_promise()
	var first: String = request.kinds[0]
	_expect(bool(_crashes.moment_status()["small_owed"]), "the others are not told of a promised scene")
	_crashes.entrance_near = func(_at: Vector2, _far: float) -> bool: return true  # no room anywhere
	for i in 2:
		_expect(request.misses == i, "the van goes before every promised scene had its try")
		_crashes._slide = Pavement.SLIDES.size() - 1
		_crashes._retry_at[false] = 0.0
		_crashes.step(.5)
		_expect((request.kinds[0] == first) == (i == 1), "a promised scene without room is tried first again")
	_crashes.entrance_near = Callable()
	_crashes.promise([])
	_expect(not bool(_crashes.moment_status()["small_owed"]), "a request taken back is still owed")
	_check_cancel_promise()


## An ended mission takes its placement and callback with it even while Just drive is still owed.
func _check_cancel_promise() -> void:
	_crashes._recency = Crashes.Rules.Recency.new()
	_crashes._retry_at[false] = 0.0
	_crashes.promise(Tajny.TREAT, Callable(), Tajny.DRIVE_TREAT_OWNER)
	var told := [0]
	var tell := func() -> void: told[0] += 1
	_crashes.promise(["three_couriers"], tell, Tajny.PALM_TREAT_OWNER)
	_crashes.step(.5)
	_expect(_crashes._pending.get("kind", "") == "three_couriers", "the Palm promise prepares before the Just drive scene")
	_crashes.cancel_promise(Tajny.PALM_TREAT_OWNER)
	var remaining := _crashes._active_promise()
	_expect(_crashes._pending.is_empty() and remaining != null and remaining.owner == Tajny.DRIVE_TREAT_OWNER,
			"quitting clears the Palm preparation and leaves the Just drive scene queued")
	_crashes.promise(["three_couriers"], tell, Tajny.PALM_TREAT_OWNER)
	_crashes.test_flag("three_couriers,400,0", Vector2(359, 0), Vector2.RIGHT)
	_expect(not _crashes.scene.is_empty(), "the Palm promise places a scene before the player sees it")
	_crashes.cancel_promise(Tajny.PALM_TREAT_OWNER)
	_expect(_crashes.scene.is_empty() and told[0] == 0, "quitting takes the placed Palm scene and its callback with it")
	_crashes.cancel_promise(Tajny.DRIVE_TREAT_OWNER)


func _check_kemal_after_just_drive() -> void:
	_crashes._recency = Crashes.Rules.Recency.new()
	_crashes.promise(Tajny.TREAT, Callable(), Tajny.DRIVE_TREAT_OWNER)
	_crashes.test_flag("pizza_car,400,0", Vector2(359, 0), Vector2.RIGHT)
	_expect(not _crashes.scene.is_empty(), "Just drive did not place a roof-food skit")
	if _crashes.scene.is_empty():
		return
	_crashes._recency.reset_action()
	_crashes._observe(true, 2.0)
	_expect(not _crashes._recency.rested(&"roof_food"), "the seen Just drive scene did not put roof food to rest")
	_crashes.clear()
	var tajny := Tajny.new()
	root.add_child(tajny)
	tajny.set_process(false)
	tajny.phase = Tajny.Phase.RUN
	tajny.stage = Tajny.Stage.TO_SHOP
	tajny._treat_due = true
	_crashes.add_to_group(Crashes.SCENES_GROUP)
	tajny._dare_tick(1.0, 60.0, false)
	var next := _crashes._due_kind(false)
	_expect(next != "" and Skits.family(next) != &"roof_food" and bool(_crashes.moment_status()["small_owed"]),
			"the Kemal drive loses its promised scene while the Just drive roof food rests")
	if next != "":
		_expect(_crashes.place(Vector2(359, 0), Vector2.RIGHT, true, Vector2(400, 0), next), "the alternative Kemal scene did not place")
		if not _crashes.scene.is_empty():
			_crashes._observe(true, 2.0)
			_expect(_crashes._active_promise() == null and tajny._dare_say.is_empty(), "an alternative fulfills the scene without a line about roof food")
			_crashes.clear()
	_crashes.cancel_promise(Tajny.SHOP_TREAT_OWNER)
	_crashes.remove_from_group(Crashes.SCENES_GROUP)
	tajny.free()


func _check_rollback() -> void:
	# Two compact cars cannot share an authored strip. Exhaust the second pool with two
	# fixture roles so the real acquisition path still has to return the first car.
	var spec := Skits.entry("pizza_car")
	var original: Array = spec["cars"]
	var van: Dictionary = original[0].duplicate()
	van["kind"] = Traffic.Kind.VAN
	van["role"] = "fixture_van"
	spec["cars"] = [original[0], van]
	var lay := _strip("pizza_car", 400.0, false)
	var vans: Array[Traffic.Driver] = []
	while true:
		var d := _traffic.add_parked_car(0, 600.0, Vector3(600, 0, 0), 0, 0, 0, Color.WHITE, Traffic.Kind.VAN)
		if d == null:
			break
		vans.append(d)
	var cars_free := _traffic._free_slots[Traffic.Kind.CAR].size()
	var blocked := _crashes.skits.acquire("pizza_car", 0, lay, false, _traffic, 0, 0, _map.ground_height)
	_expect(blocked.is_empty() and _traffic._free_slots[Traffic.Kind.CAR].size() == cars_free, "later pool failure leaked a compact car")
	for d: Traffic.Driver in vans:
		_traffic.drop_parked(d)
	spec["cars"] = original
	var ordinary := _traffic.add_parked_car(0, 600.0, Vector3(600, 0, 0), 0, 0, 0, Color.WHITE)
	_expect(ordinary.width_scale == 1.0 and is_equal_approx(ordinary.size.x, Models.TRAFFIC[0][0]["size"].x), "compact width leaked into traffic")
	_traffic.drop_parked(ordinary)


func _expect(ok: bool, problem: String, key := "") -> void:
	if not ok:
		var id := problem if key.is_empty() else key
		if not problems.has(id):
			problems[id] = problem


## Survey the real road and footway graph against mapped static obstacles. This builds only a
## small spatial index from the committed map. Vehicle traffic and cameras vary between drives.
func _check_city_fit(kinds: Array) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var city := SurveyMap.new()
	root.add_child(city)
	city.index(data)
	var graph := LaneGraph.new(data["graph"], city)
	var paths := []
	for row: Dictionary in data["paths"]:
		if row["k"] != "foot":
			continue
		var points := city._points(row["p"])
		if points.size() >= 2 and CITY_CENTRE.grow(30.0).intersects(city._bounds(points).grow(.01)):
			paths.append(row)
	var walkers := Pedestrians.new()
	await walkers.setup(city, null, null, {"paths": paths})
	var pavement := Pavement.new()
	pavement.graph = graph
	pavement.map = city
	pavement.soft = city
	pavement.lamps = city
	pavement.walkers = walkers
	var candidates: Array[Vector2] = []
	var inset := Pavement.END_ROOM + Pavement.ALONG
	for edge in graph.e_a.size():
		if graph.e_bridge[edge] != 0 or graph.e_dk[edge] >= 0 or graph.e_tn[edge] >= 0:
			continue
		var s := graph.e_s0[edge] + inset
		while s <= graph.e_s1[edge] - inset:
			if CITY_CENTRE.has_point(graph.point_at(edge, s)):
				candidates.append(Vector2(edge, s))
			s += 10.0
	var samples := mini(SAMPLE_COUNT, candidates.size())
	_expect(samples == SAMPLE_COUNT, "too few central streets to survey")
	var baseline := 0
	var hits := {}
	for kind: String in kinds:
		hits[kind] = 0
	for i in samples:
		var point := candidates[floori((float(i) + .5) * candidates.size() / samples)]
		baseline += int(not pavement.find(int(point.x), point.y, "dig").is_empty())
		var seen := {}
		for kind: String in kinds:
			var room := Skits.room(kind)
			var height := float(Skits.entry(kind)["height"])
			var key := Vector3(room.x, room.y, height)
			if not seen.has(key):
				var accept := func(lay: Dictionary) -> bool:
					lay["height"] = height
					return true
				seen[key] = not pavement.find(int(point.x), point.y, kind, room, false, true, accept).is_empty()
			hits[kind] += int(seen[key])
	_expect(baseline > 0, "no baseline dig sites in city survey")
	print("street skit fit (mapped static survey, %d sites): dig %.1f%%" % [samples, 100.0 * baseline / maxi(1, samples)])
	for kind: String in kinds:
		var share: float = float(hits[kind]) / maxi(1, samples)
		print("street skit fit: %s %.1f%% (%d/%d)" % [kind, share * 100.0, hits[kind], samples])
		_expect(share >= .1, kind + " fits fewer than 10% of surveyed kerbs")
	walkers.free()
	city.free()


class SurveyMap extends Fakes.FlatMap:
	## Separate 16 m bins for things that take the strip and for parked cars.
	const BIN := 16.0
	const CROWN_CELL := 4.0
	var boxes := true  # Satisfies Pavement.find's soft-object dependency.
	var _obstacles := {}
	var _parked := {}
	var _lamps := {}
	var _crowns := {}

	func index(data: Dictionary) -> void:
		for row: Dictionary in data["buildings"]:
			if float(row.get("mh", 0.0)) < 4.2:
				_add(_obstacles, _points(row["p"]))
		for row: Dictionary in data["lines"]:
			var line := _points(row["p"])
			for i in line.size() - 1:
				_add(_obstacles, PackedVector2Array([line[i], line[i + 1]]))
		var cars: Array = data["parked"]
		for i in range(0, cars.size(), 4):
			var at := Vector2(cars[i], cars[i + 1])
			if CITY_CENTRE.grow(16.0).has_point(at):
				var yaw := float(cars[i + 2])
				_add(_parked, _rect(at, Vector2(sin(yaw), cos(yaw)), Vector2(2.1, .9)))
		var lamps: Array = data["lamps"]
		for i in range(0, lamps.size() - 1, 2):
			var at := Vector2(lamps[i], lamps[i + 1])
			if CITY_CENTRE.grow(16.0).has_point(at):
				_add(_lamps, PackedVector2Array([at]))
		var trees: Array = data["trees3d"]
		var crowns: Array = data["trees3d_crown"]
		for i in range(0, trees.size(), 6):
			var at := Vector2(trees[i], trees[i + 1])
			if not CITY_CENTRE.grow(16.0).has_point(at):
				continue
			var r := float(trees[i + 3]) * MapBuilder.CROWN_REACH * (float(crowns[i / 6]) / 100.0 if i / 6 < crowns.size() else 1.0)
			var lo := Vector2i(((at - Vector2.ONE * r) / CROWN_CELL).floor())
			var hi := Vector2i(((at + Vector2.ONE * r) / CROWN_CELL).floor())
			for x in range(lo.x, hi.x + 1):
				for z in range(lo.y, hi.y + 1):
					var cell := Rect2(Vector2(x, z) * CROWN_CELL, Vector2.ONE * CROWN_CELL)
					if at.distance_to(at.clamp(cell.position, cell.end)) <= r:
						_crowns[Vector2i(x, z)] = true

	func crown_over(x: float, z: float) -> bool:
		return _crowns.has(Vector2i((Vector2(x, z) / CROWN_CELL).floor()))

	func overlaps_car_box(pose: Transform3D, size: Vector3) -> bool:
		return _meets(_parked, Vector2(pose.origin.x, pose.origin.z), Vector2(pose.basis.z.x, pose.basis.z.z), Vector2(size.z, size.x) * .5)

	func overlaps_soft_line(pose: Transform3D, size: Vector3) -> bool:
		return _meets(_obstacles, Vector2(pose.origin.x, pose.origin.z), Vector2(pose.basis.z.x, pose.basis.z.z), Vector2(size.z, size.x) * .5)

	func lamp_over(middle: Vector2, dir: Vector2, half: Vector2) -> bool:
		return _meets(_lamps, middle, dir, half)

	func _meets(indexed: Dictionary, mid: Vector2, dir: Vector2, half: Vector2) -> bool:
		var box := _rect(mid, dir, half)
		var bounds := _bounds(box)
		var lo := Vector2i((bounds.position / BIN).floor())
		var hi := Vector2i((bounds.end / BIN).floor())
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				for points: PackedVector2Array in indexed.get(Vector2i(x, z), []):
					if _overlap(box, points):
						return true
		return false

	func _overlap(box: PackedVector2Array, points: PackedVector2Array) -> bool:
		if Geometry2D.is_point_in_polygon(points[0], box):
			return true
		if points.size() > 2 and Geometry2D.is_point_in_polygon(box[0], points):
			return true
		for i in points.size() if points.size() > 2 else points.size() - 1:
			for j in 4:
				if Geometry2D.segment_intersects_segment(points[i], points[(i + 1) % points.size()], box[j], box[(j + 1) % 4]) != null:
					return true
		return false

	func _add(indexed: Dictionary, points: PackedVector2Array) -> void:
		if points.is_empty():
			return
		var bounds := _bounds(points)
		if not bounds.grow(.01).intersects(CITY_CENTRE.grow(16.0)):
			return
		var lo := Vector2i((bounds.position / BIN).floor())
		var hi := Vector2i((bounds.end / BIN).floor())
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				var cell := Vector2i(x, z)
				if not indexed.has(cell):
					indexed[cell] = []
				indexed[cell].append(points)

	func _bounds(points: PackedVector2Array) -> Rect2:
		var bounds := Rect2(points[0], Vector2.ZERO)
		for p: Vector2 in points:
			bounds = bounds.expand(p)
		return bounds

	func _rect(mid: Vector2, dir: Vector2, half: Vector2) -> PackedVector2Array:
		var x := dir * half.x
		var z := Vector2(-dir.y, dir.x) * half.y
		return PackedVector2Array([mid - x - z, mid + x - z, mid + x + z, mid - x + z])

	func _points(coords: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in range(0, coords.size() - 1, 2):
			out.append(Vector2(coords[i], coords[i + 1]))
		return out
