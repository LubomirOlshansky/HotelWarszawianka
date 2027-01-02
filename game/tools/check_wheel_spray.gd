extends SceneTree
## Drive the production weather and spray owners against two tiny sector slices. Read writes at
## the MultiMesh boundary because the headless renderer need not retain instance transforms.

const Weather := preload("res://scripts/weather.gd")
const Fakes := preload("res://tools/fakes.gd")
const WheelSpray := preload("res://scripts/wheel_spray.gd")
const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const CityMaps := preload("res://scripts/city_maps.gd")
const Tiers := preload("res://scripts/tiers.gd")


class TestCar extends Car:
	func _ready() -> void:
		set_physics_process(false)
		set_process(false)

	func _apply_brake_lights() -> void:
		pass


class TestMap extends Fakes.FlatMap:
	var city_maps := CityMaps.new()
	var tunnel := false
	var median := 0.0

	func in_tunnel(_x: float, _z: float, _y: float) -> bool:
		return tunnel

	func raise_at(_x: float, _z: float, _include_trams := true) -> float:
		return median


class Night extends Node:
	var lights_on := 1.0

	func set_weather(_amount: float) -> void:
		pass


class RecordedSpray extends WheelSpray:
	var births: Array[Vector4] = []
	var reflection := 0.0

	func _put(slot: int, pose: Transform3D, data: Color) -> void:
		if data.a >= 0.0:
			var p := pose.origin
			births.append(Vector4(p.x, p.y, p.z, data.r))
		else:
			reflection = data.g
		super._put(slot, pose, data)


var _map := TestMap.new()
var _weather := Weather.new()
var _car := TestCar.new()
var _traffic := Traffic.new()
var _night := Night.new()
var _cam := Camera3D.new()
var _spray := RecordedSpray.new()
var _problems: PackedStringArray = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.add_child(_map)
	root.add_child(_car)
	root.add_child(_cam)
	root.add_child(_night)
	root.add_child(_weather)
	_weather.tod = _night
	var fresh := WheelSpray.new()
	fresh.set_cap(96)
	_expect(fresh.visible and fresh.multimesh.visible_instance_count == 1, "the loading screen draws one empty card")
	fresh.clear()
	_expect(not fresh.visible and fresh.multimesh.visible_instance_count == 0, "the first dry frame puts the empty card away")
	fresh.free()
	_weather.spray_world = _map
	_weather._spray = _spray
	_map.add_child(_spray)
	_car.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_car.road_contact_y = 0.0
	_car.vel = Vector3.FORWARD * 12.0
	_car.tail_starts = [Vector3(-0.7, 0.15, 2.0), Vector3(0.7, 0.15, 2.0)]
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_make_road()

	_weather.apply_level(Tiers.HIGH)
	_off("dry")
	_weather.amount = 1.0
	_off("rain on a dry road")
	_weather.wet = 0.8
	var vel := _car.vel
	_car.vel = Vector3.ZERO
	_off("stopped")
	_car.vel = vel
	_car.position.y = 2.0
	_off("airborne")
	_car.position.y = 0.0
	_off("from above", false)
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_off("orthographic projection even during a lens handoff")
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_weather.season = Weather.SEASON_WINTER
	_off("snowing with wetness held")
	_weather.season = Weather.SEASON_SUMMER
	_weather.snow = 1.0
	_off("snow on the road with wetness held")
	_weather.snow = 0.0
	_map.tunnel = true
	_off("in a tunnel")
	_map.tunnel = false
	_car.position.x = 42.0
	_off("on grass")
	_car.position.x = 12.0
	_map.median = 0.2
	_off("on a raised median in a road texel")
	_map.median = 0.0
	_weather._rain_look = "nospray"
	_off("nospray flag")
	_weather._rain_look = "flat"
	_off("flat flag")
	_weather._rain_look = ""
	Tiers.blocks = true
	_weather.apply_level(Tiers.LOW)
	_off("Blocks")
	Tiers.blocks = false
	Tiers.overrides["wheel_spray"] = WheelSpray.MIN_CAP - 1
	_weather.apply_level(Tiers.LOW)
	_off("graphics override below the smallest usable ring")
	Tiers.overrides.erase("wheel_spray")

	var fastest := PackedInt32Array()
	for quality in [Tiers.LOW, Tiers.MEDIUM, Tiers.HIGH, Tiers.ULTRA, Tiers.EXPERIMENTAL]:
		fastest.append(_budget(quality))
	_weather.apply_level(Tiers.HIGH)
	var at_30 := _drive(30)
	var at_120 := _drive(120)
	_expect(at_30.size() > 0 and at_30.size() == at_120.size(), "30 and 120 fps have the same nonzero birth count")
	for i in mini(at_30.size(), at_120.size()):
		_expect(at_30[i].is_equal_approx(at_120[i]), "birth %d stays at the same place and tick at 30 and 120 fps" % i)

	_weather.amount = 0.0
	_weather.wet = 0.67
	var drying := _drive(60)
	_expect(not drying.is_empty() and _spray._reflecting, "a drying road still makes spray and tail marks after the rain")
	_weather.wet = WheelSpray.WET_ONSET * 0.5
	_off("drying below the wetness onset")
	_weather.amount = 1.0
	_weather.wet = 0.8

	_traffic_checks()
	_spray.clear()
	_spray.births.clear()
	_car.position = Vector3(12.0, 0.0, 100.0)
	_frame()
	_frame()
	_car.position.z += 530.0
	_spray.births.clear()
	_frame()
	_expect(_spray.births.is_empty() and not _spray.visible, "teleport clears the old cards and writes no trail")
	_frame()
	_expect(not _spray.births.is_empty(), "spray resumes once driving on the destination sector")
	for p in _spray.births:
		_expect(absf(p.z - _car.position.z) < 2.0, "each new puff stays by the destination's rear wheels")
	_car.vel = Vector3.ZERO
	_off("stopping with live puffs")
	_traffic.free()
	if _problems.is_empty():
		print("check_wheel_spray: OK (gates, tier caps %s, %d matching births at 30/120 fps, traffic, tail marks, teleport)" % [str(fastest), at_30.size()])
	else:
		for problem in _problems:
			print("check_wheel_spray: FAIL · " + problem)
	quit(0 if _problems.is_empty() else 1)


## The green strip and the road use the same packed channel as the production bake.
func _make_road() -> void:
	var keys: Array[Vector2i] = [Vector2i.ZERO, Vector2i(0, 1)]
	var grid := Vector4(0.0, 0.0, 2.0, 0.0)
	var city := _map.city_maps
	city.setup(keys, grid, grid, keys.size())
	var n := CityMaps.slice_texels(grid.z)
	var ao := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var light := Image.create_empty(n, n, false, Image.FORMAT_RG8)
	var surface := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	surface.fill_rect(Rect2i(2, 0, 14, n), Color8(0, 0, 128))
	for key in keys:
		city.attach(key, [ao, light, surface])
		city.show(key)


func _frame(dt := WheelSpray.TICK, street := true) -> void:
	_weather.drive_view(dt, _cam, _car.position, street, street, _car, _traffic, _map, true)


func _off(label: String, street := true) -> void:
	var births := _spray.births.size()
	for i in 4:
		_frame(WheelSpray.TICK, street)
	_expect(_spray.births.size() == births and not _spray.visible and _spray._shown == 0, "%s produces no spray or tail marks" % label)


func _budget(quality: int) -> int:
	_weather.apply_level(quality)
	_car.position = Vector3(12.0, 0.0, 100.0)
	_add_traffic()
	var cap := int(Tiers.value(quality, "wheel_spray"))
	var peak := 0
	for step in 120:
		_frame()
		peak = maxi(peak, _spray._shown)
	_expect(peak > WheelSpray.REFLECTIONS and peak <= cap, "quality %d stays within its visible instance cap" % quality)
	_expect(_spray.multimesh.instance_count == int(Tiers.value(Tiers.HIGH, "wheel_spray")), "quality changes keep the same instance storage")
	_traffic._active.clear()
	_spray.clear()
	return cap


func _drive(fps: int) -> Array[Vector4]:
	_spray.clear()
	_spray.births.clear()
	var speed := 12.0
	var dt := 1.0 / float(fps)
	var offset := 1.0 / 240.0  # Put the tick between samples even at 30 fps.
	for i in range(fps + 1):
		var time := offset + float(i) * dt
		_car.position = Vector3(12.0, 0.0, 200.0 - speed * time)
		_car.rotation.y = 0.25 * time
		_frame(offset if i == 0 else dt)
	_car.rotation.y = 0.0
	return _spray.births.duplicate()


func _add_traffic() -> void:
	# Unsorted on purpose, with four moving cars, one out of range, and one stopped.
	for z in [70.0, 102.0, 92.0, 85.0, 135.5, 99.0]:
		var d := Traffic.Driver.new()
		d.v = 0.0 if z == 99.0 else 9.0
		d.pos = Vector3(13.0, 0.0, z)
		d.visible = true
		_traffic._active.append(d)


func _traffic_checks() -> void:
	_spray.clear()
	_car.position = Vector3(12.0, 0.0, 100.0)
	_add_traffic()
	_frame()
	var selected := _spray._nearest
	_expect(selected[0] == _traffic._active[1] and selected[1] == _traffic._active[2]
			and selected[2] == _traffic._active[3], "only the three nearest moving cars within 35 m are selected")
	_spray.births.clear()
	for i in 12:
		_frame()
	var driver: Traffic.Driver = selected[1]
	var left := false
	var right := false
	for p: Vector4 in _spray.births:
		if absf(p.z - driver.pos.z) < 3.0:
			left = left or p.x < driver.pos.x
			right = right or p.x > driver.pos.x
	_expect(left and right, "a moving traffic car sprays from both wheels on its half-rate ticks")
	var tail := _spray.reflection
	_car.brakes_on = true
	_frame()
	_expect(tail > 0.0 and _spray.reflection > tail, "brakes brighten the wet tail marks out of the same pool")
	_night.lights_on = 0.0
	_frame()
	_expect(not _spray._reflecting, "the tail marks go out by day")
	_car.brakes_on = false
	_traffic._active.clear()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems.append(what)
