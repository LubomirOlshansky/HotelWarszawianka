class_name FilmSplash
extends Node3D
## The filming splash (F 2026-12-22, "light splashes on the puddles, for the video"):
## --film-splash[=HOW MUCH[,PARTS]], for reel takes at Max on the Mac, beside --film-rain. Never made
## without the flag, so a player's game neither loads nor draws any of it.
##
## What the wheels do on a wet street: a low light spray on any wet road, a stronger one with waves
## where the surface map holds standing water (the same water ground.gdshader darkens, so a splash
## is only where a puddle is seen), mist behind the wheels, and a wet track that fades. For the
## car the shot is about (a reel rig's posed "ReelCar", else the player's) and, lighter, for the
## traffic near it. Speed comes from how far a car moved, not from its physics.
##
## Water is born at fixed ticks of the take's own clock, placed between two frames, and
## film_splash.gdshader moves it by its age alone: 30 or 240 frames a second look the same.

const SHADER := preload("res://shaders/film_splash.gdshader")
const DROP_TICK := 1.0 / 120.0
const MIST_TICK := 1.0 / 40.0
## Drops on one card, and the cards kept: the longest life times the births a second, with room.
const DROPS := 56
const DROP_CARDS := 1400
const MIST_CARDS := 700
const TRACK_CARDS := 2400
const TRACK_STEP := 0.3
## Half the drawn strip's width: the tyre's band and the waves beside it.
const TRACK_HALF := 0.62
## Below this speed (m/s) a wheel throws nothing; over JUMP it was a cut, not a drive.
const SLOW := 2.0
const JUMP := 75.0
## Metres from the car's middle to its wheels; `tail`: the bumper behind the rear axle.
const HERO := {"track": 0.7, "front": 1.3, "rear": 1.3, "tail": 0.85}
## Traffic this near the car (m) throws water too, this many cars at most, at this share.
const NEAR := 60.0
const OTHERS := 14
const OTHERS_SHARE := 0.55
const BIKE := 5  # traffic.gd Kind.BIKE: two wheels, not four

## 0..1.5; 1 is the reel's light splash.
var amount := 1.0
## The parts drawn: d drops, m mist, t tracks, o the other cars.
var parts := "dmto"
var born := {"d": 0, "m": 0, "t": 0}
var _main: Node
var _clock := 0.0
var _mats: Array[ShaderMaterial] = []
var _pools := {}  # part -> [MultiMesh, next]
var _movers := {}  # car -> its last frame
var _water := PackedByteArray()
var _grid := Vector4.ZERO  # x0, z0, metres a texel, texels a row
var _rows := 0
var _rng := RandomNumberGenerator.new()


static func make(m: Node, world: Node3D, spec: String) -> Node3D:
	var r := new()
	r.name = "FilmSplash"
	r._main = m
	var v := spec.split(",")
	if v[0] != "":
		r.amount = clampf(float(v[0]), 0.0, 1.5)
	if v.size() > 1:
		r.parts = v[1]
	world.add_child(r)
	return r


func _ready() -> void:
	process_priority = 2000  # after the rig moved its car
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rng.seed = 87
	_read_water()
	_pool("t", 2, 1, TRACK_CARDS, 0.0, 2)
	_pool("m", 1, 1, MIST_CARDS, MIST_TICK, 3)
	_pool("d", 0, DROPS, DROP_CARDS, DROP_TICK, 4)


func _pool(part: String, mode: int, cards: int, count: int, tick: float, order: int) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter(&"mode", mode)
	mat.set_shader_parameter(&"tick", tick)
	mat.set_shader_parameter(&"strength", {"d": 0.8, "m": 0.15, "t": 1.0}[part])
	mat.render_priority = order  # over the post pass and the wet streaks
	_mats.append(mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _cards(cards)
	mm.instance_count = count
	for i in count:
		mm.set_instance_custom_data(i, Color(-100.0, 0.0, 0.0, 0.0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	n.visible = parts.contains(part)
	add_child(n)
	_pools[part] = [mm, 0]


## `count` quads whose vertices carry random numbers instead of a place.
func _cards(count: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in count:
		var s := Vector3(g.randf(), g.randf(), g.randf())
		var more := Vector2(g.randf(), g.randf())
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(s)
			uv.append(c)
			uv2.append(more)
		var o := i * 4
		idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv2
	a[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh


## The surface map (tools/bake_water.py), whole: the prebuilt city keeps only slices on the GPU.
func _read_water() -> void:
	var bytes := FileAccess.get_file_as_bytes("res://map/water.bin")
	if bytes.size() < 20:
		push_warning("film splash: no map/water.bin, so no puddles; the spray stays light")
		return
	_grid = Vector4(bytes.decode_float(8), bytes.decode_float(12), bytes.decode_float(16), bytes.decode_u32(0))
	_rows = bytes.decode_u32(4)
	_water = bytes.slice(20)


## city_maps.gdshaderinc `city_standing_water` at a place: 0..1.
func pool_at(x: float, z: float, wet: float) -> float:
	if _water.is_empty() or wet <= 0.25:
		return 0.0
	var u := (x - _grid.x) / _grid.z - 0.5
	var v := (z - _grid.y) / _grid.z - 0.5
	var i := floori(u)
	var j := floori(v)
	if i < 0 or j < 0 or i + 1 >= int(_grid.w) or j + 1 >= _rows:
		return 0.0
	var s := Vector4.ZERO
	for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		var o := ((j + k.y) * int(_grid.w) + i + k.x) * 4
		var share := absf(1.0 - k.x - (u - i)) * absf(1.0 - k.y - (v - j))
		s += Vector4(_water[o], _water[o + 1], _water[o + 2], _water[o + 3]) * share / 255.0
	if s.x > 0.0 or s.w > 0.0 or s.z < 0.2 or s.z > 0.6 or s.y < 0.004:
		return 0.0
	var t := lerpf(0.8, 0.36, smoothstep(0.25, 0.9, wet))
	return smoothstep(t - 0.06, t + 0.06, s.y) * smoothstep(0.25, 0.4, wet)


func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	_clock += dt
	for mat in _mats:
		mat.set_shader_parameter(&"clock", _clock)
	var weather: Node = _main.get("weather")
	var wet := float(weather.get("wet")) if weather != null else 0.0
	if wet < 0.25:
		_movers.clear()
		return
	var seen := {}
	var hero := _hero()
	if hero != null:
		seen[hero] = true
		var g := hero.global_transform
		_step(hero, g.origin, -g.basis.z, HERO, amount, wet, dt)
	var traffic: Node = _main.get("traffic")
	if parts.contains("o") and traffic != null and hero != null:
		var near := []
		for d: Object in traffic.get("_active"):
			var p: Vector3 = d.get("pos")
			var off := p.distance_squared_to(hero.global_position)
			if off < NEAR * NEAR and int(d.get("kind")) != BIKE:
				near.append([off, d])
		near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for k: Array in near.slice(0, OTHERS):
			seen[k[1]] = true
			var big: Vector3 = (k[1] as Object).get("size")
			_step(k[1], (k[1] as Object).get("pos"), Vector3.ZERO, {"track": big.x * 0.4, "front": big.z * 0.3,
					"rear": big.z * 0.3, "tail": big.z * 0.2}, amount * OTHERS_SHARE, wet, dt)
	for m: Variant in _movers.keys():
		if not seen.has(m):
			_movers.erase(m)


## The car the shot is about: a reel rig's posed one, else the player's.
func _hero() -> Node3D:
	var reel := get_parent().find_child("ReelCar", true, false) as Node3D
	return reel if reel != null else _main.get("car") as Node3D


## One car from its last frame to this one. A ZERO `face` means "the way it moves" (traffic).
func _step(who: Object, at: Vector3, face: Vector3, size: Dictionary, share: float, wet: float, dt: float) -> void:
	var last: Dictionary = _movers.get(who, {})
	var now := {"at": at, "face": face, "drop": 0.0, "mist": 0.0, "feet": [], "gone": 0.0}
	var vel: Vector3 = (at - (last["at"] as Vector3)) / dt if not last.is_empty() else Vector3.ZERO
	vel.y = 0.0
	var v := vel.length()
	if face == Vector3.ZERO:
		now["face"] = vel / v if v > 0.5 else last.get("face", Vector3.FORWARD)
	if last.is_empty() or v > JUMP or (last["face"] as Vector3) == Vector3.ZERO:
		_movers[who] = now
		return
	now["drop"] = float(last["drop"]) + dt
	now["mist"] = float(last["mist"]) + dt
	now["feet"] = last["feet"]
	now["gone"] = float(last["gone"]) + v * dt
	_movers[who] = now
	# Light at town speed, nothing while it crawls.
	var pace := smoothstep(SLOW, 13.0, v)
	while float(now["drop"]) >= DROP_TICK:
		now["drop"] = float(now["drop"]) - DROP_TICK
		_throw("d", last, now, vel, size, share * pace, wet, float(now["drop"]), dt)
	while float(now["mist"]) >= MIST_TICK:
		now["mist"] = float(now["mist"]) - MIST_TICK
		_throw("m", last, now, vel, size, share * pace, wet, float(now["mist"]), dt)
	if v > 0.3:
		_press(now, size, share, wet)


## Four wheels' water, born `ago` seconds before this frame.
func _throw(part: String, last: Dictionary, now: Dictionary, vel: Vector3, size: Dictionary, share: float,
		wet: float, ago: float, dt: float) -> void:
	if share < 0.01 or not parts.contains(part):
		return
	var u := clampf(ago / dt, 0.0, 1.0)
	var at := (now["at"] as Vector3).lerp(last["at"], u)
	var face := (now["face"] as Vector3).lerp(last["face"], u).normalized()
	var right := face.cross(Vector3.UP).normalized()
	for front: float in [1.0, 0.0]:
		for side: float in [-1.0, 1.0]:
			var p := at + right * side * float(size["track"]) + face * (float(size["front"]) if front > 0.5 else -float(size["rear"]))
			var pool := pool_at(p.x, p.z, wet)
			# The film on a wet road is never even: the spray comes and goes along the street.
			var film := 0.12 + 0.22 * (0.5 + 0.5 * sin(p.x * 0.61 + p.z * 0.37) * sin(p.z * 0.83 - p.x * 0.29 + 1.0))
			var strong := share * lerpf(film * wet, 1.0, pool)
			if part == "m" and front > 0.5:
				strong = share * pool * 0.8  # only the sheet a puddle gives
				if pool < 0.05:
					continue
			var behind := float(size["tail"]) + (float(size["front"]) + float(size["rear"]) if front > 0.5 else 0.0)
			_put(part, Transform3D(right * side, vel, Vector3(pool, front, behind), p), strong, _clock - ago)


## The wet track: a strip from where each rear wheel stood to where it is, every TRACK_STEP metres.
func _press(now: Dictionary, size: Dictionary, share: float, wet: float) -> void:
	if not parts.contains("t"):
		return
	var face: Vector3 = now["face"]
	var right := face.cross(Vector3.UP).normalized()
	var feet: Array = []
	for side: float in [-1.0, 1.0]:
		feet.append((now["at"] as Vector3) - face * float(size["rear"]) + right * side * float(size["track"]))
	var old: Array = now["feet"]
	if old.is_empty():
		now["feet"] = feet
		return
	var gap := (feet[0] as Vector3).distance_to(old[0])
	if gap < TRACK_STEP:
		return
	# Whole steps only; the rest of the way waits for the next frame.
	var n := floori(gap / TRACK_STEP)
	var one := TRACK_STEP / gap
	for i in 2:
		for k in n:
			var a := (old[i] as Vector3).lerp(feet[i], k * one)
			var b := (old[i] as Vector3).lerp(feet[i], (k + 1) * one)
			var pool := pool_at(b.x, b.z, wet)
			_put("t", Transform3D(right * TRACK_HALF, b - a, Vector3(pool, float(now["gone"]) - gap * (1.0 - k * one), 0.0), a),
					minf(share, 1.0) * wet, _clock)
	now["feet"] = [(old[0] as Vector3).lerp(feet[0], n * one), (old[1] as Vector3).lerp(feet[1], n * one)]


func _put(part: String, t: Transform3D, strong: float, when: float) -> void:
	var p: Array = _pools[part]
	var mm: MultiMesh = p[0]
	mm.set_instance_transform(p[1], t)
	mm.set_instance_custom_data(p[1], Color(when, strong, _rng.randf(), 1.0))
	p[1] = (int(p[1]) + 1) % mm.instance_count
	born[part] = int(born[part]) + 1
