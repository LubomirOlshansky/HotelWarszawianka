extends SceneTree
## The snow-clearing loan on flat ground: fit, drive, plough and return the player's own car.

const Car := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const Models := preload("res://scripts/models.gd")
const STEP := 1.0 / 60.0

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_failures += 1
		print("FAIL: " + what)


func _run() -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var car := Car.new()
	map.add_child(car)
	car.set_physics_process(false)
	car.ground_height = func(x: float, z: float, _y: float) -> float: return map.ground_height(x, z)
	car.set_model("tt")
	car.set_character(Car.REALNIE_AT, true)
	car.set_feel({"note": 1.13, "turn": 1.08})
	car.set_tuning(1.2, 1.4, 1.1, 1.2, 1.15)
	car.nitro_owned = true
	car.set_looks(true, true)
	var own_top := car.top_speed()
	var own_turn := Vector2(car.turn_cap, car.turn_pull)
	var own_grip := car.grip
	var own_mesh := car._body_mesh.mesh.surface_get_arrays(0)
	_expect(car.blade_segment().is_empty(), "the player's car has no snow contact edge")
	_expect(not ResourceLoader.has_cached("res://scripts/tractor.gd"), "the garage car leaves the tractor unloaded")

	car.set_model("tractor")
	_expect(car.model == "tractor" and car.borrowed() and not car.nitro_fitted() and not car._neon_pad.visible,
			"tractor loan fits without the player's nitro and underglow")
	_expect(car.engine_note < Car.BUS_NOTE, "the tractor has a lower engine note than the bus")
	_expect(absf(car.top_speed() * 3.6 - 28.0) < 0.5, "the tuned garage car lends no speed to the tractor")
	_expect(car.half.x > Car.HALF.x and Vector2(car._box.size.x, car._box.size.z).is_equal_approx(car.half * 2.0),
			"the fitted collision box covers the wider plough")
	_check_meshes(car)
	_check_blade(car)
	_drive(car)

	car.set_model("tt")
	_expect(car.model == "tt" and not car.borrowed() and car.nitro_fitted() and car._neon_pad.visible,
			"returning the loan restores the player's equipment")
	_expect(car._body_mesh.mesh.surface_get_arrays(0) == own_mesh and car._box.size.is_equal_approx(Vector3(Car.HALF.x * 2, 1.2, Car.HALF.y * 2)),
			"the original mesh and collision box return")
	_expect(is_equal_approx(car.top_speed(), own_top) and Vector2(car.turn_cap, car.turn_pull).is_equal_approx(own_turn)
			and is_equal_approx(car.grip, own_grip) and is_equal_approx(car.engine_note, 1.13),
			"the player's tuning and engine note return")
	_expect(car.blade_segment().is_empty(), "the returned car has no blade")
	map.free()
	print("check_tractor: OK" if _failures == 0 else "check_tractor: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


## The visible cutting edge and beacon belong to the cached body. Only the two lamp pairs draw separately.
func _check_meshes(car: Car) -> void:
	var parts := Models.tractor_meshes()
	var triangles := 0
	for i in parts.size():
		var instance := car.inside().get_child(i) as MeshInstance3D
		_expect(instance.mesh == parts[i] and parts[i].get_surface_count() == 1, "fitted tractor part %d is one cached surface" % i)
		triangles += int(parts[i].surface_get_array_index_len(0) / 3.0)
	_expect(parts.size() == 3 and triangles <= 1000, "body and lamps fit the three-surface, 1000-triangle budget")
	var coat := Models.fin(Color.BLUE, Models.HERO)
	_expect(Models.player_meshes(coat, coat, "player_tractor", false, false) == parts, "paint and detail leave the tractor livery cached")
	var body := parts[0]
	var bounds := body.get_aabb()
	_expect(bounds.position.x >= -car.half.x - 0.001 and bounds.end.x <= car.half.x + 0.001
			and bounds.position.z >= -car.half.y - 0.001 and bounds.end.z <= car.half.y + 0.001,
			"the visible plough fits the collision footprint")
	var arrays := body.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var tractor := car._tractor
	_expect(vertices.has(tractor.BLADE_LEFT) and vertices.has(tractor.BLADE_RIGHT), "the blade sockets are vertices of the cutting edge")
	_expect(uv.has(Vector2(Models.BLINK, 0)), "the beacon uses the shared actor flash")
	print("tractor model: %d triangles across %d surfaces" % [triangles, parts.size()])


## A quarter turn under a rotated parent tests both the travel-relative ordering and world coordinates.
func _check_blade(car: Car) -> void:
	var parent := car.get_parent() as Node3D
	parent.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(13.0, 2.0, -7.0))
	car.transform = Transform3D(Basis.IDENTITY, Vector3(2.0, 0.0, 4.0))
	var edge := car.blade_segment()
	var packed := car.blade_edge()
	var centre := Vector2(17.0, -9.0)
	var expected := centre + Vector2(-car.half.y, 0.0)
	_expect(edge.size() == 2 and edge[0].is_equal_approx(expected + Vector2(0, 1.5))
			and edge[1].is_equal_approx(expected - Vector2(0, 1.5)), "blade reports both ends, left first, on the world X/Z plane")
	_expect(Vector2(packed.x, packed.y) == edge[0] and Vector2(packed.z, packed.w) == edge[1],
			"the allocation-free blade edge agrees with the array interface")
	parent.transform = Transform3D.IDENTITY
	car.relocate(Transform3D.IDENTITY)


## Full throttle on snow must reach ploughing speed, and at a crawl full lock must turn inside the car park.
func _drive(car: Car) -> void:
	car.snow = 1.0
	car.throttle = 1.0
	car.nitro_fire()
	car._physics_process(STEP)
	_expect(car.forward_speed < 0.12, "the tractor pulls away gently on snow")
	for i in 360:
		car._physics_process(STEP)
	_expect(car.forward_speed * 3.6 > 26.0 and car.forward_speed * 3.6 <= 28.1 and not car.nitro_on,
			"full throttle on snow reaches the tractor's limited speed without nitro")
	car.relocate(Transform3D.IDENTITY)
	car.throttle = 0.42
	car.steer = 1.0
	for i in 120:
		car._physics_process(STEP)
		if car.rotation.y >= PI * 0.5:
			break
	_expect(car.rotation.y >= PI * 0.5 and car.position.length() < 4.0,
			"full lock at ploughing speed turns %.0f° within %.1f m" % [rad_to_deg(car.rotation.y), car.position.length()])
