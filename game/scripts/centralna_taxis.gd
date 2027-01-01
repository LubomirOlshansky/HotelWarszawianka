extends "res://scripts/place.gd"
## Warszawa Centralna's taxi ranks and the drivers waiting for a fare.

const Props := preload("res://scripts/props.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Chatter := preload("res://scripts/chatter.gd")

## Both ranks are estimates from the map, without a current photo. South follows the station
## front between its two service aisles on the hall side of parked row 165–180, north of the
## story drop at (-1400.5, 640). East follows the west side of the parking loop by spots 1157–1167,
## clear of the junction at the loop's south end. These are the first cars' centres, in X/Z.
const SOUTH_HEAD := Vector2(-1391.43, 606.97)
const EAST_HEAD := Vector2(-1330.11, 567.35)
const SOUTH_YAW := deg_to_rad(-70.6)
const EAST_YAW := deg_to_rad(-160.6)
const TAXI_SPACING := 5.1
const STOP_RADIUS := 12.0
const STOP_KMH := 1.0
const TALK_GAP_MS := 40_000
const TROUSERS := Color("#282c35")

var _vehicle: Callable
var _dialogue: Dialogue
var _speakers: Array[Vector3] = []
var _driver_feet := PackedVector3Array()
var _spoken_at := -1
var _next_line_ms := 0
var _next_pass_ms := 0


func build() -> void:
	var taxis: Array[Transform3D] = []
	_rank(taxis, SOUTH_HEAD, SOUTH_YAW, 6)
	_rank(taxis, EAST_HEAD, EAST_YAW, 4)
	var parked: Callable = ctx.get("parked", Callable())
	if parked.is_valid():
		parked.call(taxis, _Models.parked_taxi_mesh(), _Models.material())

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# South: one at the head, two talking across the second roof, one at a door
	# with a cigarette and one bent forward against a bonnet.
	_speakers.append(_driver(st, taxis[0], Vector2(1.55, -2.65), -0.2, Color("#3c647c")))
	_driver(st, taxis[1], Vector2(-1.32, 0.15), -PI / 2.0, Color("#9b533a"))
	_driver(st, taxis[1], Vector2(1.32, 0.15), PI / 2.0, Color("#547354"))
	_driver(st, taxis[3], Vector2(1.32, -0.35), -PI / 2.0, Color("#58455e"), true)
	_driver(st, taxis[4], Vector2(0.5, -2.62), PI, Color("#a07d55"), false, -0.23)
	pour(st, true, "CentralnaSouthDrivers")

	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_speakers.append(_driver(st, taxis[6], Vector2(-1.55, -2.25), 0.2, Color("#915046")))
	_driver(st, taxis[8], Vector2(-1.37, -0.45), PI / 2.0, Color("#4e695c"))
	pour(st, true, "CentralnaEastDrivers")

	_vehicle = ctx.get("vehicle", Callable())
	_dialogue = ctx.get("dialogue")
	if _dialogue != null and _vehicle.is_valid():
		var timer := Timer.new()
		timer.wait_time = 0.5
		timer.autostart = true
		timer.timeout.connect(_speak_at_stop)
		add_child(timer)


func _rank(taxis: Array[Transform3D], head: Vector2, yaw: float, length: int) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for i in length:
		var at := head + Vector2(basis.z.x, basis.z.z) * (float(i) * TAXI_SPACING)
		taxis.append(Transform3D(basis, Vector3(at.x, map.terrain_height(at.x, at.y), at.y)))


func _driver(st: SurfaceTool, taxi: Transform3D, offset: Vector2, yaw: float,
		shirt: Color, smoking := false, lean := 0.0) -> Vector3:
	var foot := taxi * Vector3(offset.x, 0.0, offset.y)
	foot.y = map.terrain_height(foot.x, foot.z) + 0.02
	if OS.is_debug_build() and Exposure.active != null and Exposure.active.place_mode:
		_driver_feet.append(foot)
	var basis := taxi.basis * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean)
	Props.add_person(st, Transform3D(basis, foot), shirt, TROUSERS, false, smoking)
	return foot


## The feet of the poured drivers, recorded only for a destination census.
func exposure_points() -> PackedVector3Array:
	return _driver_feet if is_visible_in_tree() else PackedVector3Array()


## One line per stop, with a shared gap across both ranks. A line declined by the chatter budget
## can still be said during this stop when the budget frees up.
func _speak_at_stop() -> void:
	var vehicle: Array = _vehicle.call()
	var at: Vector3 = vehicle[0]
	if not vehicle[2] and float(vehicle[1]) <= STOP_KMH:
		for i in _speakers.size():
			var head := SOUTH_HEAD if i == 0 else EAST_HEAD
			var speaker := _speakers[i]
			if Vector2(at.x, at.z).distance_squared_to(head) > STOP_RADIUS * STOP_RADIUS or absf(at.y - speaker.y) > 2.5:
				continue
			if _spoken_at != i and Time.get_ticks_msec() >= _next_line_ms:
				var anchor := _driver_mouth(speaker) if _dialogue.street_speech() \
						else func() -> Vector3: return speaker + Vector3.UP * 2.05
				if not _dialogue.say_ambient(anchor, "", "taxi_rank").is_empty():
					_spoken_at = i
					_next_line_ms = Time.get_ticks_msec() + TALK_GAP_MS
			return
	_spoken_at = -1
	if not vehicle[2] and float(vehicle[1]) > Chatter.STREET_KMH and float(vehicle[1]) <= Chatter.MUTE_KMH:
		_speak_on_pass(at)


## The same two drivers get a separate opportunity on the rank timer.
func _speak_on_pass(at: Vector3) -> void:
	var now := Time.get_ticks_msec()
	if now < _next_pass_ms or not is_visible_in_tree() or not _dialogue.passing_street():
		return
	for speaker in _speakers:
		if at.distance_squared_to(speaker) > Chatter.PASS_RANGE * Chatter.PASS_RANGE:
			continue
		if not _dialogue.say_ambient(_driver_mouth(speaker), "", "taxi_rank").is_empty():
			_next_pass_ms = now + TALK_GAP_MS
			return


func _driver_mouth(speaker: Vector3) -> Callable:
	return func() -> Vector3: return speaker + Vector3.UP * 2.05 if is_visible_in_tree() else Vector3.INF
