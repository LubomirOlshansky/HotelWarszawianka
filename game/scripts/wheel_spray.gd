extends MultiMeshInstance3D
## One pool for four pairs of wheels and the player's two wet tail-light marks. Only births
## write puff transforms. The shader ages the cards between births, even on a fast display.

const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const CityMaps := preload("res://scripts/city_maps.gd")
const Tiers := preload("res://scripts/tiers.gd")
## Loaded with the node, under the loading screen: a shader preloaded with the script stays an object at exit (boot-run counts them).
const SHADER := "res://shaders/wheel_spray.gdshader"

const TICK := 1.0 / 30.0
const LIFE := 0.62  # seconds; shorter where the ring is small
const SLOW := 2.0
const FULL := 22.0
const WET_ONSET := 0.08
const NEAR := 35.0
const OTHERS := 3
const REFLECTIONS := 2
const MIN_CAP := REFLECTIONS + OTHERS + 1
const JUMP_PAD := 3.0
const MAX_FRAME := 0.20

## A slot keeps its last pose until that car leaves the nearest set or is recycled by traffic.
class Emitter:
	var driver: Traffic.Driver
	var generation := -1
	var pose := Transform3D.IDENTITY
	var speed := 0.0
	var used := 0
	var next := 0
	var primed := false


var _cap := 0
var _clock := 0.0
var _ticks := 0
var _shown := 0
var _reflecting := false
## Until the first driven frame one empty card is drawn, so the loading screen pays for the
## pipeline and not the first metres in rain (167-233 ms on the Nothing Phone).
var _warming := true
var _mat := ShaderMaterial.new()
var _emitters: Array[Emitter] = [Emitter.new(), Emitter.new(), Emitter.new(), Emitter.new()]
var _nearest: Array[Traffic.Driver] = [null, null, null]
var _distance := PackedFloat32Array([INF, INF, INF])


func _init() -> void:
	name = "WheelSpray"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # births are already in render time
	custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = int(Tiers.QUALITY[Tiers.HIGH]["wheel_spray"])
	mm.visible_instance_count = 1
	multimesh = mm
	_mat.shader = load(SHADER)
	_mat.render_priority = 2  # over the post pass and lamp pools, under Inside's pane and wipers
	material_override = _mat


## Change the submitted budget without reallocating the MultiMesh or invalidating its storage.
func set_cap(cap: int) -> void:
	var next := mini(cap, multimesh.instance_count) if cap >= MIN_CAP else 0
	if next != _cap:
		if not _warming:  # the level is set during the loading, before the warming draw
			clear()
		_cap = next
		if _cap > 0:
			var both := 2.0 if _cap >= 48 else 1.0
			_mat.set_shader_parameter(&"join", 0.32 / both)
			_mat.set_shader_parameter(&"life_top", minf(LIFE, minf(_span(0) * TICK / both, _span(1) * TICK * 2.0)))


## Shared early-out for the weather owner, before reading poses or looking up any road texels.
static func eligible(street: bool, rain: float, wet: float, cap: int, car: Car) -> bool:
	return street and cap >= MIN_CAP and rain > 0.0 and wet > WET_ONSET and car != null \
			and car.vel.length_squared() > SLOW * SLOW and car.tyres_down()


## Road and tunnel queries use the same sector surface and portal rules as the rest of the city.
func drive(dt: float, car: Car, traffic: Traffic, map: Node3D, wet: float, night: float) -> void:
	var city: CityMaps = map.city_maps
	var pose := car.get_global_transform_interpolated()
	var feet := pose.origin
	if city == null or not _open_road(city, map, feet):
		clear()
		return
	var speed := Vector2(car.vel.x, car.vel.z).length()
	if speed <= SLOW or dt > MAX_FRAME:
		clear()
		return
	var hero := _emitters[0]
	if _jumped(hero, feet, speed, dt):
		clear()
		hero.pose = pose
		hero.speed = speed
		hero.primed = true
		return

	# Compute births from an integer tick index. Only the interpolation uses this frame's dt.
	var last := _clock
	_clock += dt
	var before := _ticks
	_ticks = floori((_clock + 0.000001) / TICK)
	_mat.set_shader_parameter(&"clock", _clock)
	var water := smoothstep(WET_ONSET, 1.0, wet)
	var way := feet - hero.pose.origin if hero.primed else Vector3.ZERO
	_advance(0, pose, speed, car.half, water, night * (1.0 if car.brakes_on else 0.42), last, before)
	_reflections(pose, car.tail_starts, water * night, car.brakes_on, way, city)
	_nearby(traffic, feet, city, map)
	_follow_traffic(water, night, last, before)
	if multimesh.visible_instance_count != _shown:
		multimesh.visible_instance_count = _shown
	if _shown > 0 and not visible:
		show()


## Fixed-size insertion into the three nearest places. Ties keep traffic's existing order.
func _nearby(traffic: Traffic, feet: Vector3, city: CityMaps, map: Node3D) -> void:
	_nearest.fill(null)
	_distance.fill(NEAR * NEAR)
	if traffic == null:
		return
	for d: Traffic.Driver in traffic._active:
		if d.ghost or not d.visible or d.parked or d.kind == Traffic.Kind.BIKE or d.v <= SLOW:
			continue
		var at := d.pos + d.hit_shift
		var d2 := feet.distance_squared_to(at)
		if d2 >= _distance[OTHERS - 1] or not _open_road(city, map, at):
			continue
		var i := OTHERS - 1
		while i > 0 and d2 < _distance[i - 1]:
			_distance[i] = _distance[i - 1]
			_nearest[i] = _nearest[i - 1]
			i -= 1
		_distance[i] = d2
		_nearest[i] = d


## The baked road can run under a raised grass median or over one on a separate deck.
static func _open_road(city: CityMaps, map: Node3D, at: Vector3) -> bool:
	if not city.road_at(Vector2(at.x, at.z)) or map.in_tunnel(at.x, at.z, at.y):
		return false
	var raise: float = map.raise_at(at.x, at.z)
	return raise <= 0.0 or at.y > float(map.terrain_height(at.x, at.z)) + raise + 0.4


## Keep the same ring when two cars swap ranks. A new car starts with only its own pose.
func _follow_traffic(water: float, night: float, last: float, before: int) -> void:
	for i in range(1, OTHERS + 1):
		var e := _emitters[i]
		if e.driver != null and (e.generation != e.driver.generation or not _nearest.has(e.driver)):
			_drop(i)
	for d: Traffic.Driver in _nearest:
		if d == null:
			break
		var slot := 0
		for i in range(1, OTHERS + 1):
			if _emitters[i].driver == d:
				slot = i
				break
			if slot == 0 and _emitters[i].driver == null:
				slot = i
		var e := _emitters[slot]
		var at := d.pos + d.hit_shift
		if _jumped(e, at, d.v, _clock - last):
			_drop(slot)
		e.driver = d
		e.generation = d.generation
		var pose := Transform3D(Basis(Vector3.UP, d.yaw + d.hit_yaw), at)
		var red := 0.0 if d.road_lights_off else night * (0.7 if d.brake_lamp else 0.25)
		_advance(slot, pose, d.v, Vector2(d.size.x, d.size.z) * 0.5, water * 0.46, red, last, before)


## Check displacement against the distance a driven frame could cover, including a hitch.
static func _jumped(e: Emitter, at: Vector3, speed: float, dt: float) -> bool:
	var reach := JUMP_PAD + maxf(e.speed, speed) * dt * 1.5
	return e.primed and at.distance_squared_to(e.pose.origin) > reach * reach


## Interpolate wheel poses at each birth so low render rates cannot leave a row of clumps.
func _advance(i: int, pose: Transform3D, speed: float, half: Vector2, wet: float, red: float, last: float, before: int) -> void:
	var e := _emitters[i]
	if not e.primed:
		e.pose = pose
		e.speed = speed
		e.primed = true
	for tick in range(before + 1, _ticks + 1):
		if i > 0 and tick % 2 != 0:
			continue
		var when := tick * TICK
		var t := clampf((when - last) / (_clock - last), 0.0, 1.0)
		var at := e.pose.interpolate_with(pose, t)
		var pace := smoothstep(SLOW, FULL, lerpf(e.speed, speed, t))
		var side_tick := tick if i == 0 else tick >> 1
		var side := -1.0 if side_tick % 2 == 0 else 1.0
		_puff(i, at, half, when, pace, wet, red, side, tick)
		if i == 0 and _cap >= 48:
			_puff(i, at, half, when, pace, wet, red, -side, tick)
	e.pose = pose
	e.speed = speed


## Give each emitter its own part of the ring, with the larger share reserved for the player.
func _span(i: int) -> int:
	return _cap / 2 - REFLECTIONS if i == 0 else _cap / (2 * OTHERS)


func _start(i: int) -> int:
	return REFLECTIONS if i == 0 else _cap / 2 + (i - 1) * _span(i)


func _puff(i: int, pose: Transform3D, half: Vector2, when: float, pace: float, wet: float, red: float, side: float, tick: int) -> void:
	var e := _emitters[i]
	var slot := _start(i) + e.next
	var seed := fposmod(float(tick) * 0.618034 + side * 0.19 + i * 0.31, 1.0)
	# Off the wheel's line and off the tick's own metre by the seed: an even row of puffs reads as rungs.
	var loose := fposmod(seed * 7.13, 1.0) - 0.5
	var at := pose * Vector3(half.x * 0.83 * side + loose * 0.22, 0.14, half.y * 0.71 + (seed - 0.5) * 0.7 * pace)
	# Fast puffs carry a little of the car's forward momentum and still fall behind it.
	var basis := Basis(pose.basis.x * side, Vector3.UP, -pose.basis.z * lerpf(0.4, 5.0, pace))
	_put(slot, Transform3D(basis, at), Color(when, wet * pace, red, seed))
	e.next = (e.next + 1) % _span(i)
	e.used = mini(e.used + 1, _span(i))


## Two low horizontal cards follow the lamps. A sloping road gets the pitch of the wheel path.
func _reflections(pose: Transform3D, lamps: Array[Vector3], light: float, braking: bool, way: Vector3, city: CityMaps) -> void:
	if light <= 0.0 or lamps.is_empty():
		if _reflecting:
			for i in REFLECTIONS:
				multimesh.set_instance_custom_data(i, Color(0, 0, 0, 0))
			_reflecting = false
		return
	var reach := 2.4 if braking else 1.7
	var gain := light * (0.46 if braking else 0.16)
	var rear := pose.basis.z
	if way.length_squared() > 0.0001:
		var direction := way.normalized()
		rear.y = clampf(direction.dot(rear) * direction.y, -0.18, 0.18)
	var basis := Basis(pose.basis.x * 0.8, Vector3.UP, rear * reach)
	for i in REFLECTIONS:
		if i >= lamps.size():
			multimesh.set_instance_custom_data(i, Color(0, 0, 0, 0))
			continue
		var lamp := lamps[i]
		var at := pose * Vector3(lamp.x, 0.035, lamp.z)
		var road := city.road_at(Vector2(at.x, at.z))
		_put(i, Transform3D(basis, at), Color(0.0, gain if road else 0.0, 0.0, -1.0))
	_reflecting = true


func _put(slot: int, pose: Transform3D, data: Color) -> void:
	multimesh.set_instance_transform(slot, pose)
	multimesh.set_instance_custom_data(slot, data)
	_shown = maxi(_shown, slot + 1)


## Blanking only the used range lets the other cars' puffs outlive a change of nearest car.
func _drop(i: int) -> void:
	var e := _emitters[i]
	for j in e.used:
		multimesh.set_instance_custom_data(_start(i) + j, Color(0, 0, 0, 0))
	e.next = 0
	e.used = 0
	e.primed = false
	e.driver = null


## One hide on entry into an inactive state, then no buffer writes until the next wet drive.
func clear() -> void:
	if _warming:
		_warming = false
		multimesh.visible_instance_count = 0
		hide()
	if not _emitters[0].primed:
		return
	for i in _emitters.size():
		_drop(i)
	if _reflecting:
		for i in REFLECTIONS:
			multimesh.set_instance_custom_data(i, Color(0, 0, 0, 0))
		_reflecting = false
	_clock = 0.0
	_ticks = 0
	_shown = 0
	multimesh.visible_instance_count = 0
	hide()
