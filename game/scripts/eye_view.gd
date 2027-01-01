extends RefCounted
## The street-level cameras (DEV → "Widok z ulicy (test)", F 2026-12-22, an experiment; the high one is also the closed races'): a low chase
## camera behind the car (follow_camera.gd VIEW_CHASE), the driver's own eyes (VIEW_CABIN) and a high
## camera behind the car that looks down the road (VIEW_HIGH, F 2026-12-23, after the game #DRIVE), all
## through a perspective lens on the game's one camera.
##
## main.gd's `_update_camera` runs the follow camera as ever (its yaw, focus and view size feed the
## traffic, the streamer, the sound and the minimap); while the player drives, `place` then puts the
## lens on that camera, and `release` takes it off at the start of the next frame. Whatever shows
## another picture (a cinematic look, the helicopter, a venue, Fotka) therefore finds the orthographic
## camera it knows. The projection matrix distinguishes lenses. Only Inside also shelters the near
## geometry from the post pass's rain and snow.

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Car := preload("res://scripts/car.gd")
const ViewSteady := preload("res://scripts/view_steady.gd")
const Models := preload("res://scripts/models.gd")
const Cabin := preload("res://scripts/cabin.gd")
const Windscreen := preload("res://scripts/windscreen.gd")
const Weather := preload("res://scripts/weather.gd")
const Tiers := preload("res://scripts/tiers.gd")

## Relay the winning pane's motion even when the driver's car changes.
signal wiper_motion(duration: float, elapsed: float, knock: bool)

## The chase camera: metres behind the car and over it, degrees down, the lens (vertical degrees) at a
## crawl and flat out.
const BACK := 7.2
const UP := 3.1
const DOWN := 12.0
const CHASE_FOV := Vector2(50.0, 62.0)
## The high camera, measured on a #DRIVE frame: the car 1/6 of the picture's height wide, two thirds of
## the way down, the horizon near the top. Its lens never widens: nothing pulls away from the car.
const HIGH_BACK := 11.5
const HIGH_UP := 6.5
const HIGH_DOWN := 17.0
const HIGH_FOV := 50.0
## Its place while the car backs up (F, 2026-12-31): x metres behind, y over it, z degrees down. The usual one shows
## 2 m of road behind the bumper, this one about 6. It takes REVERSE_AFTER s of backing up on the brake pedal faster
## than REVERSE_FROM m/s, so a bounce off a wall doesn't move the lens, and it ends REVERSE_END s after the car goes forward (a knock from
## behind is shorter).
const REVERSE := Vector3(16.0, 8.0, 23.0)
const REVERSE_FROM := 1.0
const REVERSE_AFTER := 0.5
const REVERSE_END := 0.2
const REVERSE_TOP := 11.5  ## metres over the car's middle where the lens would stand with no room behind at all
const REVERSE_ASIDE := 4.0  ## metres it wants to a wall beside it, where the house would be a blank half of the picture
const REVERSE_RATE := 5.0  ## how fast the lens goes there and back: about 1 s
## Under a deck too low for it (its slab DECK_SLAB m thick, DECK_ROOM m clear over the camera) it comes
## down to the low camera's place. The decks are not solid, so the walls' ray can't tell it.
## A deck under DECK_LEAST m over the car is the road it drives on.
const DUCK_TIME := 0.8
const DECK_PROBE := 0.07
const DECK_LOOK := 0.6
const DECK_HOLD := 0.3
const DECK_CLEAR := 0.01
const DECK_SLAB := 1.6
const DECK_ROOM := 0.8
const DECK_LEAST := 2.5
const TUNNEL_EVERY := 4
## What stands nearer to the high camera than this (m) is not drawn: a lamp's arm or a tram's cross beam hangs
## at its height. Never within HIGH_CLEAR m of the car, when a wall or a ceiling brings the camera in.
const HIGH_NEAR := 2.5
const HIGH_CLEAR := 3.5
## The shaders with a `lens_fade`.
const FADING := ["foliage.gdshader", "fixture.gdshader"]
## The driver's lens and how far it looks down.
const CABIN_FOV := Vector2(56.0, 64.0)
const CABIN_DOWN := 4.0
const CABIN_TILT := Basis(Vector3.RIGHT, deg_to_rad(-CABIN_DOWN))
## Hold the overhead cutaway briefly after both ends of the car's camera corridor clear a tunnel.
const TUNNEL_EXIT_S := 0.35
## The solid classes (solidity.gd) that push the chase camera in: what the eye can't stand inside. A
## fence, a lamp or a parked car in between only passes by.
const PAST_SIDE := 3.0  ## _past_houses: how far beside the car (m) the picture is kept free
const PAST_CAR := 4.0  ## and how near the car (m) it always draws
const PAST_GAP := 1.0
const PAST_FOV := 90.0  ## the widest lens (degrees) it may take to stand past the house
const WALLS: Array[StringName] = [&"building", &"lod2", &"small_building", &"landmark", &"tunnel", &"portal", &"pier", &"struct_wall", &"pocket", &"garage_door"]
## The camera's gap to a wall and how fast it backs off again (m/s).
const WALL_GAP := 0.4
const BACK_OFF := 5.0
const WALL_LOOK := [0.2, 0.4, 0.6]
const WALL_LEAD := 0.1
const WALL_MIN_TIME := 0.05
const WALL_ACCEL := 60.0
const WALL_PLANE_TOLERANCE := 0.02
const TURN_PROBE := 1.0  ## degrees per second; ignore numerical yaw noise
const RAY_HEIGHT := 1.3
const LENS_GAP := 0.2
const CABIN_NEAR := FollowCamera.ENTRY_NEAR
const PANE_EDGE := 0.7  ## tan of half the widest view, up and down
const PANE_SPARE := 0.03
const OPEN_REAR := 0.758  ## Mjata cockpit lip at the start of the folded roof
## The chase camera's height follows the car's at this rate (1/s): a kerb doesn't jolt the picture.
const HEIGHT_RATE := 9.0

## Whether the lens is on the camera now.
var on := false
var _mode := -1
var _back := 1.0  ## the share of the way back to its place the camera stands at
var _low := false  ## a deck too low for the high camera stands over it or the car
var _deck_due := 0.0
var _deck_hold := 0.0
var _duck_time := DUCK_TIME
var _duck_span := DUCK_TIME
var _duck_start := 0.0
var _duck_speed := 0.0
var _duck_initial_speed := 0.0
var _back_rate := 0.0
var _last_yaw := INF
var _driver: Car
var _driver_model := ""
var _driver_mode := -1
var _fresh := true
var _last_driver_us := 0
var _seat_clock := false
var _steady := ViewSteady.new()
var _entry_mesh: Mesh
var _entry := Vector3.ZERO  ## local roof height, tail Z and rear glass Z
var _body_pose := Transform3D.IDENTITY
var _cleared := false
var _dressed := false
var _own := {}  ## material -> its shader for the view from above
var _prepared := {}  ## overhead shader -> lean shader readied by `prepare`
var _lean := false  ## the current picture uses the prepared shaders
var _fading: Array[ShaderMaterial] = []  ## the city's crowns, trunks, lamps and benches
var _duck := 0.0  ## 0 the high camera at its height, 1 down at the low one's place
var _backing := 0.0  ## seconds the car has been backing up
var _onward := 0.0  ## seconds it has been going forward
var _reverse := 0.0  ## 0 the high camera's usual place, 1 at REVERSE
var _reverse_speed := 0.0
var _climb := 1.0  ## the share of its climb over a wall that a roof over the car leaves it
var _aside := Vector3.ZERO  ## how far it stands off that wall meanwhile
var _y := INF
var _far_shadow := 900.0
var _cabin: Cabin
## Parsed once by DevFlags, before the covered draw.
var glass_mode := ""
var _pane: Windscreen
var _pane_model := ""
var _pane_dt := 0.0
var _post: ShaderMaterial
var _sheltered := false
var _shelter_shell: Mesh
var _preview: Camera3D
var _preview_inside := false
var _inside: Node3D
var _car: Node3D
var _lit: Node3D  ## the car whose light on the road is laid higher for this view
var _before := FollowCamera.VIEW_NORMAL
var _ray := PhysicsRayQueryParameters3D.new()
var _wall_plane := Plane()
var _last_depth := 0.0
var _flight_depth := 0.0
var _tunnel_hold := 0.0
var _tunnel_asked := 0


## The camera view for the DEV row's `choice` (0 off, 1 chase, 2 cabin, 3 high); off goes back to the view
## the player had (`now`: the one set).
func pick(choice: int, now: int) -> int:
	if now < FollowCamera.VIEW_CHASE:
		_before = now
	return _before if choice <= 0 else mini(FollowCamera.VIEW_CHASE + choice - 1, FollowCamera.VIEW_HIGH)


## The follow camera's yaw this frame (degrees): the driver looks where the car points, and a view just
## chosen starts right behind the car.
func yaw_now(mode: int, yaw: float, heading: float) -> float:
	var fresh := mode != _mode
	_mode = mode
	return heading if mode == FollowCamera.VIEW_CABIN or (fresh and mode >= FollowCamera.VIEW_CHASE) else yaw


## Public driving lenses only. A venue can borrow the same camera.
func street() -> bool:
	return on and (_mode == FollowCamera.VIEW_HIGH or _mode == FollowCamera.VIEW_CABIN)


## Statistics describe the picture on screen even during a loan or a cutaway.
func effective(f: FollowCamera) -> int:
	if on:
		return _mode
	return f.overhead_view()


func inside() -> bool:
	return _sheltered


## The front edge of the dash meets the glass here. Project it only while
## laying out a street line, so cabin lean and the rendered lens move it together.
func street_dash() -> Vector3:
	if not inside() or not is_instance_valid(_cabin) or _cabin.glass_shelf.is_empty():
		return Vector3.INF
	var front: Vector3 = _cabin.glass_shelf[0]
	front.x = _cabin.eye.x
	return _cabin.global_transform * front


## Perspective can place a point in the viewport even when it is behind a
## pillar or the roof liner. Use the fitted glass dimensions at the eye.
func street_through_glass(world: Vector3) -> bool:
	var low := _cabin.glass_low
	var high := _cabin.glass_high
	var glass := Plane(Vector3.RIGHT.cross(high - low).normalized(), Vector3(0.0, low.y, low.z))
	var hit: Variant = glass.intersects_segment(_cabin.eye, _cabin.to_local(world))
	if not hit is Vector3:
		return false
	var rise := inverse_lerp(low.y, high.y, hit.y)
	return rise > 0.02 and rise < 0.98 and absf(hit.x) < lerpf(low.x, high.x, rise) - 0.035


func boar_visible() -> bool:
	return _sheltered and _cabin._head.visible


func lean_active() -> bool:
	return on and _lean


## The rally car and tractor have exterior lenses. Only garage cars have fitted cabins.
static func supports(mode: int, model: String) -> bool:
	return Models.PLAYER_BODIES.has(model) or (model in ["rajdowka", "tractor"] and mode != FollowCamera.VIEW_CABIN)


## A saved Inside or Behind view uses the high Behind lens during the tractor loan: the low one stood the cab
## between the driver and the blade. The choice comes back with the player's car.
static func _vehicle_mode(mode: int, model: String) -> int:
	return FollowCamera.VIEW_HIGH if model == "tractor" and (mode == FollowCamera.VIEW_CABIN or mode == FollowCamera.VIEW_CHASE) else mode


## Enter on approach from either direction. Keep the cutaway until the car and both sides of it
## have cleared the covered corridor, including when reversing at a portal.
func tunnel_fallback(map: Object, at: Vector3, heading: float, dt: float, force := false) -> bool:
	var held := _tunnel_hold > 0.0
	_tunnel_hold = maxf(_tunnel_hold - dt, 0.0)
	if force or _tunnel_asked % TUNNEL_EVERY == 0 or (held and _tunnel_hold == 0.0):
		var away := Vector3(sin(heading), 0.0, cos(heading)) * _place_now().x
		for k: float in [0.0, 0.5, -0.5, 1.0, -1.0]:
			var p := at + away * k
			if map.in_tunnel(p.x, p.z, at.y):
				_tunnel_hold = TUNNEL_EXIT_S
				break
	_tunnel_asked += 1
	return _tunnel_hold > 0.0


## A temporary picture can carry the car across a portal between probes.
## Keep any exit hold, but inspect the road on the very first frame back.
func recheck_tunnel() -> void:
	_tunnel_asked = 0


func reset_tunnel() -> void:
	_tunnel_asked = 0
	_tunnel_hold = 0.0


## A point's place in the camera's picture. A lens mirrors what lies behind it into the picture: that
## goes out past the edge on its own side, so the HUD's arrows still point the right way.
func spot(cam: Camera3D, p: Vector3) -> Vector2:
	var at := cam.unproject_position(p)
	if not on or not cam.is_position_behind(p):
		return at
	var size := cam.get_viewport().get_visible_rect().size
	var off := size * 0.5 - at
	return size * 0.5 + (off.normalized() if off.length_squared() > 0.01 else Vector2.DOWN) * size.length() * 2.0


## The orthographic camera back (the start of every camera update).
func release(cam: Camera3D, sun: DirectionalLight3D, replacing := false) -> void:
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		cam.near = 1.0  # the flight's first part moves it (FollowCamera.approach); left there it would cut tall houses
	if not on:
		return
	on = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 1.0
	sun.directional_shadow_max_distance = _far_shadow
	if not replacing:
		finish_frame(_post)


## Once the camera owner has decided (including an early return to a venue),
## undo the cabin only on a real exit. A single camera update never draws twice.
func finish_frame(post: ShaderMaterial, weather: Weather = null) -> void:
	_seat_clock = on and _seat_clock
	if post != null and (_flight_depth > 0.0 or post != _post or _last_depth > 0.0):
		post.set_shader_parameter("flight_depth", _flight_depth)
		_last_depth = _flight_depth
	_flight_depth = 0.0
	var inside := on and _mode == FollowCamera.VIEW_CABIN and is_instance_valid(_cabin) and _cabin.visible
	if not inside:
		_leave_seat()
	elif weather != null and _preview == null:
		_drive_pane(weather)
	_pane_dt = 0.0
	if post == null:
		return
	var post_changed := post != _post
	if post_changed or inside != _sheltered:
		post.set_shader_parameter("cabin_active", inside)
		_post = post
		_sheltered = inside
		if not inside:
			_shelter_shell = null
	if not inside:
		return
	var shell := _cabin._shell.mesh
	if not post_changed and shell == _shelter_shell:
		return
	# The seat and the bounds ride with the same body. Their relative pose is fixed
	# until the cabin is fitted again, even when the car leans or the lens widens.
	var bounds := shell.get_aabb().grow(0.03)
	post.set_shader_parameter("view_to_cabin", Transform3D(CABIN_TILT, _cabin.eye - bounds.get_center()))
	post.set_shader_parameter("cabin_half_size", bounds.size * 0.5)
	_shelter_shell = shell


## The live pane only sees the winning Inside camera. A preview can fit it
## independently while ordinary frame updates and the simulation are paused.
func _drive_pane(weather: Weather) -> void:
	_fit_pane()
	if _pane == null:
		return
	if weather.season == Weather.SEASON_WINTER:
		_pane.leave()
	elif not _cabin.get_tree().paused:
		_pane.drive(_pane_dt, weather.rain_amount(), _car.forward_speed, glass_mode)


func _fit_pane() -> void:
	var model: String = _car.model
	if model == _pane_model:
		return
	_pane_model = model
	if is_instance_valid(_pane):
		_pane.leave()
		_pane.queue_free()
		_pane = null
	if glass_mode != "off" and Windscreen.FITS.has(model):
		_pane = Windscreen.new()
		_pane.wiper_motion.connect(wiper_motion.emit)
		_pane.fit(_cabin, model)
		_cabin.add_child(_pane)


func _leave_seat() -> void:
	if is_instance_valid(_cabin) and _cabin.visible:
		if is_instance_valid(_pane):
			_pane.leave()
		_cabin.hide()
		if is_instance_valid(_car):
			_car.hide_body(false)


## Detail changes use the same warmed actor pipeline and vertex layout.
func refit_detail() -> void:
	if is_instance_valid(_cabin) and Models.PLAYER_BODIES.has(_car.model):
		_cabin.fit(_car.model, _car.paint, _car.stripe, _car.dashboard_boar)


## The lens for this frame. `yaw`: the follow camera's (degrees). `quality`: the tier's index.
## `map`: map_builder.gd, for the decks overhead (null: none).
func place(cam: Camera3D, sun: DirectionalLight3D, car: Car, mode: int, yaw: float, quality: int, dt: float, map: Object = null) -> void:
	_seed(car, mode, dt)
	_place(cam, sun, car, mode, yaw, quality, dt, map)


func _place(cam: Camera3D, sun: DirectionalLight3D, car: Car, mode: int, yaw: float, quality: int, dt: float, map: Object) -> void:
	_mode = mode
	_lens(cam, sun, quality)
	var fast := _speed_share(car)
	if mode == FollowCamera.VIEW_CABIN and Models.PLAYER_BODIES.has(car.model):
		_last_yaw = INF
		_show_seat(car, quality, dt)
		_install_seat(cam, _steady.zoom(lerpf(CABIN_FOV.x, CABIN_FOV.y, fast), dt))
	else:
		_seat_clock = false
		var high := mode == FollowCamera.VIEW_HIGH
		_light(car)
		cam.global_transform = _behind_pose(cam, car, yaw, dt, high, map)
		cam.near = _high_near if high else 0.3
		cam.fov = HIGH_FOV if high else lerpf(CHASE_FOV.x, CHASE_FOV.y, fast)
	_fresh = false


static func _speed_share(car: Car) -> float:
	return clampf(absf(car.forward_speed) / maxf(car.max_speed * car.top_mult, 1.0), 0.0, 1.0)


## A venue, a long gap or a genuine cut must not leave a camera easing from its old street.
func _seed(car: Car, mode: int, dt: float, cut := false) -> void:
	var now := Time.get_ticks_usec()
	var changed := car != _driver or car.model != _driver_model
	if changed or cut or mode != _driver_mode or dt > LENS_GAP or now - _last_driver_us > LENS_GAP * 1000000.0:
		_reset_picture()
	if car != _driver:
		if is_instance_valid(_driver):
			_driver.relocated.disconnect(_reset_picture)
			var tree := _driver.get_tree()
			if tree != null and tree.physics_frame.is_connected(_before_physics):
				tree.physics_frame.disconnect(_before_physics)
		_driver = car
		car.relocated.connect(_reset_picture)
		if not car.get_tree().physics_frame.is_connected(_before_physics):
			car.get_tree().physics_frame.connect(_before_physics)
	_driver_model = car.model
	_driver_mode = mode
	_last_driver_us = now


func _reset_picture() -> void:
	_fresh = true
	_last_yaw = INF
	_steady.reset()


func _before_physics() -> void:
	if _seat_clock and not _fresh and is_instance_valid(_driver) and _driver.is_inside_tree():
		_sample_seat(Engine.get_physics_frames() - 1)


func _sample_seat(tick: int) -> void:
	var period := 1.0 / Engine.physics_ticks_per_second
	_steady.sample(tick, _driver.global_transform, _driver.kicks, _driver.unsticks, _driver._bounce,
			_driver.yaw_rate * period, period)


## A venue places its own pose on the same lens the city uses. Its car is a proxy, with no cabin.
func venue_lens(cam: Camera3D, sun: DirectionalLight3D, quality: int, pose: Transform3D, fov: float) -> void:
	_seat_clock = false
	_mode = FollowCamera.VIEW_CHASE
	_light(null)
	_lens(cam, sun, quality)
	cam.near = 0.3
	cam.fov = fov
	cam.global_transform = pose


func _lens(cam: Camera3D, sun: DirectionalLight3D, quality: int) -> void:
	on = true
	_far_shadow = sun.directional_shadow_max_distance
	sun.directional_shadow_max_distance = float(Tiers.value(quality, "lens_shadow"))
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.far = float(Tiers.value(quality, "lens_sight"))


## The trees in the way of the camera behind the car and the street lamps before it go whole (lens_clear.gdshaderinc and
## fixture.gdshader `lens_fade`): `map`'s crowns, trunks and lamps, `car_view` the car in the camera's own space. Every frame; back as they were once
## the lens is off.
func clear_trees(map: Object, car_view: Vector3) -> void:
	_dress(map)
	if not on:
		_mode = -1
	if not on or _mode == FollowCamera.VIEW_CABIN:
		_light(null)
	var clear := on and _mode != FollowCamera.VIEW_CABIN
	if not clear and not _cleared:
		return
	_cleared = clear
	if _fading.is_empty():
		for m: ShaderMaterial in map.cut_materials:
			var paint: bool = m in map.fade_materials and m != map.leaf_material  # the parked cars'
			if not paint and m.shader.resource_path.get_file() in FADING:
				_fading.append(m)
	for m in _fading:
		m.set_shader_parameter("lens_fade", float(clear))
		m.set_shader_parameter("car_view", car_view if clear else Vector3(0.0, 0.0, -100000.0))


## This view's shaders for the ground and the houses, compiled behind the loading bar: main.gd at the end of
## the city's build. Compiled at the switch they stopped the Galaxy A56 for 7.7 s, once per install, and in the
## background they still hold every worker thread, which the engine's culling waits for in each frame. They cost
## that phone 5.6 s of loading on a later launch too, so only a launch that starts in a street-level view
## (`starts_low`: the saved one) waits for them; a switch in any other session, a race's too, draws with the
## shaders from above, which are ready. A frame for each of the two, so the bar moves between them.
func prepare(map: Object, starts_low: bool) -> void:
	var plain := int(Tiers.value(Tiers.level, "lens_plain", 1))
	if Tiers.blocks or LoadYield.warm_view == null or plain == 0 or not (starts_low or Tiers.overrides.has("lens_plain")):
		return
	var t0 := Time.get_ticks_msec()
	for m: ShaderMaterial in [map.building_material, map.flat_material]:
		var own := m.shader
		var lean := GpuQuirks.street_shader(own, plain > 1)
		m.shader = lean
		await LoadYield.step("the view from behind")
		m.shader = own
		_prepared[own] = lean
	print("view from behind: shaders ready in %d ms" % (Time.get_ticks_msec() - t0))


## A first launch asks for them early too, as the warm-up starts: the workers then compile them while the build
## goes on, and `prepare` at its end finds them done. At the end alone they were two frames of 7.2 and 5.3 s on
## the Nothing Phone and 6.1 and 5.2 s on the A56 (2026-12-31). The first frame asks for the shaders from above.
func prepare_beside(map: Object, starts_low: bool) -> void:
	if LoadYield.beside():
		await LoadYield.step("the first look")
		await prepare(map, starts_low)


## The ground and the houses take their shaders for this view once those are ready, and give them back with the lens.
func _dress(map: Object) -> void:
	if _prepared.is_empty() or on == _dressed or (on and not LoadYield.settled()):
		return
	_dressed = on
	var changed := 0
	for m: ShaderMaterial in [map.building_material, map.flat_material]:
		if on:
			var lean: Shader = _prepared.get(m.shader)
			if lean != null:
				_own[m] = m.shader
				m.shader = lean
				changed += 1
		elif _own.has(m):
			m.shader = _own[m]
			_own.erase(m)
	_lean = changed == 2


## Whether a deck over the car, over the high camera or between them is too low for the camera.
func _low_deck(map: Object, at: Vector3, yaw: float) -> bool:
	var stand := _place_now()
	var away := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw))) * stand.x
	for k: float in [0.0, 0.5, 1.0]:
		var p := at + away * k
		for top: float in map._decks_at(p.x, p.z):
			if top > at.y + DECK_LEAST and top - DECK_SLAB < at.y + stand.y + DECK_ROOM:
				return true
	return false


## The light on the road lies higher for `car` alone (null: for none). Each change builds the car's light mesh anew, so
## `release`, which every frame starts with, leaves it: the end of the frame (`clear_trees`) knows whether the lens stayed on.
func _light(car: Node3D) -> void:
	if car == _lit:
		return
	if _lit != null and is_instance_valid(_lit):
		_lit.lift_beams(false)
	_lit = car if car != null and car.has_method("lift_beams") else null
	if _lit != null:
		_lit.lift_beams(true)


## A cubic leg carries its current velocity through a reversal. Limit the
## tangent's reach near an endpoint so a reversal stays between high and low.
func _step_duck(low: bool, dt: float, fresh: bool) -> void:
	if fresh:
		_low = low
		_duck = float(low)
		_duck_start = _duck
		_duck_speed = 0.0
		_duck_initial_speed = 0.0
		_duck_time = _duck_span
		return
	if low != _low:
		_low = low
		_duck_start = _duck
		_duck_initial_speed = _duck_speed
		_duck_time = 0.0
		_duck_span = DUCK_TIME
		if not is_zero_approx(_duck_speed):
			var edge := 1.0 - _duck if _duck_speed > 0.0 else _duck
			_duck_span = minf(DUCK_TIME, edge / ((4.0 / 27.0) * absf(_duck_speed)))
	_duck_time = minf(_duck_time + dt, _duck_span)
	if _duck_time >= _duck_span:
		_duck = float(low)
		_duck_speed = 0.0
		return
	var t := _duck_time / _duck_span
	var travel := float(low) - _duck_start
	_duck = _duck_start + travel * smoothstep(0.0, 1.0, t) + _duck_initial_speed * _duck_span * t * (1.0 - t) ** 2
	_duck_speed = travel * 6.0 * t * (1.0 - t) / _duck_span + _duck_initial_speed * (1.0 - t) * (1.0 - 3.0 * t)


func _update_duck(map: Object, at: Vector3, yaw: float, turn: float, velocity: Vector3, dt: float, fresh: bool) -> void:
	_deck_due -= dt
	_deck_hold = 0.0 if fresh else maxf(_deck_hold - dt, 0.0)
	if map != null and (_deck_due <= dt or fresh):
		if _low_deck(map, at, yaw) or _low_deck(map, at + velocity * DECK_LOOK, yaw + turn):
			_deck_hold = DECK_HOLD
		_deck_due = DECK_PROBE
	_step_duck(_deck_hold > 0.0, dt, fresh)


## Where the high camera wants to stand now: metres behind the car, over it, and degrees down.
func _place_now() -> Vector3:
	return Vector3(HIGH_BACK, HIGH_UP, HIGH_DOWN).lerp(REVERSE, _reverse)


## Moves the high camera towards REVERSE while the car backs up. Standing still keeps the view it has. A critically damped
## spring, so turning round halfway has no jerk. Under a low deck the lens is down behind the car already.
func _step_reverse(car: Car, dt: float, fresh: bool) -> void:
	_onward = _onward + dt if car.forward_speed > 0.3 else 0.0
	if fresh or _onward > REVERSE_END:
		_backing = 0.0
	elif car.forward_speed < -REVERSE_FROM and car.braking and car.backing():
		_backing += dt
	elif _backing < REVERSE_AFTER:
		_backing = 0.0
	if fresh:
		_reverse = 0.0
		_reverse_speed = 0.0
		return
	var goal := float(_backing >= REVERSE_AFTER and not _low)
	var off := _reverse - goal
	var pull := (_reverse_speed + REVERSE_RATE * off) * dt
	var fade := exp(-REVERSE_RATE * dt)
	_reverse_speed = (_reverse_speed - REVERSE_RATE * pull) * fade
	_reverse = clampf(goal + (off + pull) * fade, 0.0, 1.0)


var _high_near := HIGH_NEAR


func _behind_pose(cam: Camera3D, car: Car, yaw: float, dt: float, high: bool, map: Object) -> Transform3D:
	var at := car.get_global_transform_interpolated().origin
	var fresh := _last_yaw == INF
	var rate := rad_to_deg(angle_difference(deg_to_rad(_last_yaw), deg_to_rad(yaw))) / dt if not fresh and dt > 0.0 else 0.0
	_last_yaw = yaw
	# The chase turns towards the car's heading and stops there. A turn drawn on past it met walls the lens
	# never reaches: after every crash the picture drew in half a metre and let go again.
	var left := rad_to_deg(angle_difference(deg_to_rad(yaw), car.get_global_transform_interpolated().basis.get_euler().y))
	var spin := rad_to_deg(car.yaw_rate)
	if high:
		_step_reverse(car, dt, fresh)
		_update_duck(map, at, yaw, _turn_ahead(rate, left, spin, DECK_LOOK), car.vel, dt, fresh)
	else:
		_duck = 1.0
	var stand := _place_now()
	_y = at.y if fresh else lerpf(_y, at.y, 1.0 - exp(-HEIGHT_RATE * dt))
	var from := Vector3(at.x, _y + RAY_HEIGHT, at.z)
	var back := lerpf(stand.x, BACK, _duck)
	var lift := lerpf(stand.y, UP, _duck) - RAY_HEIGHT
	var reach := _chase_reach(yaw, back, lift)
	var room := _room(cam, car, from, reach, back)
	if fresh:
		_back = room
		_back_rate = 0.0
	else:
		var need := 0.0
		if car.forward_speed < 0.0 or absf(rate) > TURN_PROBE:
			for time: float in WALL_LOOK:
				var future := _room(cam, car, from + car.vel * time, _chase_reach(yaw + _turn_ahead(rate, left, spin, time), back, lift), back)
				if future < _back and _wall_plane.normal != Vector3.ZERO:
					# A face that already covers the current ray closes room
					# continuously. Only a face newly entering the ray needs lead.
					var plane_hit: Variant = _wall_plane.intersects_ray(from, reach)
					var plane_room := INF if plane_hit == null else from.distance_to(plane_hit) * back / reach.length() - WALL_GAP
					if absf(rate) > TURN_PROBE or plane_hit == null or plane_room < room * back - WALL_PLANE_TOLERANCE:
						need = maxf(need, (_back - future) * back / maxf(time - WALL_LEAD, WALL_MIN_TIME))
		_back_rate = minf(need, _back_rate + WALL_ACCEL * dt)
		if need > 0.0:
			_back -= _back_rate * dt / back
		else:
			_back = move_toward(_back, room, BACK_OFF / back * dt)
		_back = clampf(_back, 0.0, room)
	var path := reach * _back
	var tilt := 0.0
	if high and _reverse > 0.0 and _back < 1.0:
		# A wall behind the car: the lens climbs instead of coming down on the roof, which hid what the car backs up to.
		var up := path + Vector3.UP * (1.0 - _back) * REVERSE_TOP * _reverse
		var turn := up
		# Beside a wall it stands off, sideways only: what is behind the car stays in sight.
		var side := Vector3(cos(deg_to_rad(yaw)), 0.0, -sin(deg_to_rad(yaw)))
		var off := side * side.dot(_wall_plane.normal) * clampf(REVERSE_ASIDE - _wall_plane.distance_to(from + up), 0.0, REVERSE_ASIDE)
		_aside = _aside.lerp(off, 1.0 - exp(-REVERSE_RATE * dt))
		up += _aside * minf((1.0 - _back) * 2.0, 1.0) * _reverse
		_climb = move_toward(_climb, float(_room(cam, car, from, up, maxf(up.length(), 1.0)) >= 1.0), dt * 2.0)
		up = path.lerp(up, _climb)
		turn = path.lerp(turn, _climb)
		tilt = atan2(turn.y, Vector2(turn.x, turn.z).length()) - atan2(reach.y, Vector2(reach.x, reach.z).length())
		path = up
	else:
		_climb = 1.0
		_aside = Vector3.ZERO
	var lens := from + path
	if high and map != null:
		# Test the lens itself every frame. A missed probe, low slab or hitch
		# can demand more clearance than the easing has had time to give.
		for top: float in map._decks_at(lens.x, lens.z):
			if top > at.y + DECK_LEAST:
				lens.y = minf(lens.y, top - DECK_SLAB - DECK_CLEAR)
		if lens.y < from.y + path.y:
			# The lowered sight line can meet a wall the higher ray cleared.
			var lowered := lens - from
			var clear := _room(cam, car, from, lowered, back * _back) if _back > 0.0 else 1.0
			_back *= clear
			var ceiling := lens.y
			lens = from + lowered * clear
			lens.y = minf(lens.y, ceiling)
	_high_near = clampf(lens.distance_to(from) - HIGH_CLEAR, 0.3, HIGH_NEAR)
	if tilt > 0.0:
		# High over the car beside a house, a cut-off near side would open the house up.
		_high_near = lerpf(_high_near, 0.3, minf(tilt * 2.0, 1.0))
	var basis := Basis.from_euler(Vector3(deg_to_rad(-lerpf(stand.z, DOWN, _duck)) - tilt, deg_to_rad(yaw), 0.0))
	return Transform3D(basis, lens)


## Degrees the chase turns in `time` s at its `rate`: never past the car's own heading, `left` away now and
## turning at `spin`.
static func _turn_ahead(rate: float, left: float, spin: float, time: float) -> float:
	var stop := left + spin * time
	return clampf(rate * time, minf(stop, 0.0), maxf(stop, 0.0))


static func _chase_reach(yaw: float, back: float, lift: float) -> Vector3:
	var angle := deg_to_rad(yaw)
	return Vector3(sin(angle) * back, lift, cos(angle) * back)


## The share of `reach` (`back` m along the ground) the camera can stand at before a wall.
func _room(cam: Camera3D, car: Node3D, from: Vector3, reach: Vector3, back: float) -> float:
	var space := cam.get_world_3d().direct_space_state
	var skip: Array[RID] = [(car as CollisionObject3D).get_rid()]
	_ray.from = from
	_ray.to = from + reach * ((back + WALL_GAP) / back)
	for i in 6:
		_ray.exclude = skip
		var hit := space.intersect_ray(_ray)
		if hit.is_empty():
			break
		if StringName(str((hit["collider"] as Object).get_meta("solid", ""))) in WALLS:
			var point: Vector3 = hit["position"]
			var normal: Vector3 = hit["normal"]
			_wall_plane = Plane(normal, point)
			return clampf(from.distance_to(point) / reach.length() - WALL_GAP / back, 0.0, 1.0)
		skip.append(hit["rid"])
	return 1.0


## Both covers pause Main. Draw the actual fitted meshes through the active
## viewport before handing it back. The temporary short sight reaches the
## bonnet without changing the streamer's camera or loading another sector.
func prepare_cabin(cam: Camera3D, car: Node3D, garage: Node) -> void:
	if LoadYield.warm_view == null or not bool(Tiers.value(Tiers.level, "lens_cabin", true)):
		return
	if garage != null:
		var changed := _garage_look.bind(cam, car, garage)
		garage.painted.connect(changed)
		garage.upgraded.connect(changed)
		garage.closed.connect(_finish_preview.bind(cam))
	LoadYield.warm_look()
	await _draw_cabin(cam, car, true)


func _garage_look(_id: String, cam: Camera3D, car: Node3D, garage: Node) -> void:
	if not garage.is_open() or (is_instance_valid(_cabin) and _cabin.fitted(car.model, car.paint, car.stripe, car.dashboard_boar)):
		return
	garage.cabin_pending = true
	await _draw_cabin(cam, car, false)
	if is_instance_valid(garage) and _preview == null:
		garage.cabin_pending = false


func _draw_cabin(cam: Camera3D, car: Node3D, loading: bool) -> void:
	if not Models.PLAYER_BODIES.has(car.model):
		return
	# Two look changes may arrive before the previous preview drew.
	_finish_preview(cam)
	var view := cam.get_viewport() as SubViewport
	var preview := Camera3D.new()
	_preview = preview
	preview.far = 4.0
	preview.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.add_child(preview)
	_preview_inside = is_instance_valid(_cabin) and _cabin.visible
	_place_inside(preview, car, 0.0)
	preview.make_current()
	_fit_pane()
	if loading:
		view.scaling_3d_scale = 1.0
	var warm := _pane != null and not _pane.warmed
	if _pane != null:
		_pane.begin_preview()
	if warm:
		_pane.warm_preview(false)
	await _preview_frame(view, loading)
	if _preview != preview:
		return
	if warm:
		_pane.warm_preview(true)
		await _preview_frame(view, loading)
		if _preview != preview:
			return
		_pane.warmed = true
	_finish_preview(cam)


func _preview_frame(view: SubViewport, loading: bool) -> void:
	if loading:
		await LoadYield.step("the driver's seat")
	else:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		if DisplayServer.get_name() == "headless":
			await view.get_tree().process_frame
		else:
			await RenderingServer.frame_post_draw


## A later paint or equipment change can supersede a pending preview.
## Return the viewport to the same owner before starting the next draw.
func _finish_preview(cam: Camera3D) -> void:
	if not is_instance_valid(_preview):
		return
	cam.make_current()
	_preview.queue_free()
	_preview = null
	if is_instance_valid(_pane):
		_pane.finish_preview()
	if not _preview_inside:
		_leave_seat()


func _place_inside(cam: Camera3D, car: Node3D, fast: float) -> void:
	_fit_seat(car, Tiers.level)
	_reveal_seat(car, 0.0)
	_install_seat(cam, lerpf(CABIN_FOV.x, CABIN_FOV.y, fast))


func _install_seat(cam: Camera3D, fov: float) -> void:
	cam.near = CABIN_NEAR
	cam.fov = fov
	cam.global_transform = _seat()


func _fit_seat(car: Node3D, quality: int) -> void:
	if not is_instance_valid(_cabin) or car != _car:
		if is_instance_valid(_cabin):
			_leave_seat()
			_cabin.queue_free()
		_pane = null
		_pane_model = ""
		_cabin = Cabin.new()
		# The shell, wheel and instruments are placed at render rate like the camera.
		# Keep the car as lifetime owner without interpolating this pose a second time.
		_cabin.top_level = true
		_cabin.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_car = car
		_inside = car.inside()
		_cabin.hide()
		_inside.add_child(_cabin)
		car.relocated.connect(_cabin.reset_motion)
	_cabin.fit(car.model, car.paint, car.stripe, car.dashboard_boar, Cabin.detailed(quality))
	_body_pose = _inside.get_global_transform_interpolated()
	_cabin.global_transform = _body_pose


func _pose_seat(car: Car, quality: int) -> void:
	_fit_seat(car, quality)
	_seat_clock = true
	_sample_seat(Engine.get_physics_frames())
	var chassis := car.get_global_transform_interpolated()
	var bounce := 0.0 if car.in_water else _body_pose.origin.y - chassis.origin.y
	_cabin.global_transform = _steady.pose(_body_pose, chassis, bounce,
			Engine.get_physics_interpolation_fraction(), 1.0 / Engine.physics_ticks_per_second)


func _show_seat(car: Car, quality: int, dt: float) -> void:
	_pose_seat(car, quality)
	_reveal_seat(car, dt)


func _reveal_seat(car: Node3D, dt: float) -> void:
	if not _cabin.visible:
		car.hide_body(true)
		_cabin.show()
	_cabin.drive(car.steer_now, car.forward_speed, car.brakes_on, dt)
	_pane_dt = dt


## The seat is the body's: it leans and dips with it.
func _seat() -> Transform3D:
	return _cabin.global_transform * Transform3D(CABIN_TILT, _cabin.eye)


## Both ends are poses, never extra viewports. Ask for just the destination
## each frame so a turn while waiting cannot commit yesterday's clear road.
func switch_view(f: FollowCamera, cam: Camera3D, sun: DirectionalLight3D, car: Car,
		quality: int, dt: float, map: Object, stream: Node) -> void:
	var at := car.get_global_transform_interpolated().origin
	var top := cam.global_transform
	var size := cam.size
	var far := cam.far
	var yaw := f.street_yaw
	if f.cut and f.wait_seconds == 0.0:
		_last_yaw = INF
	var high := _behind_pose(cam, car, yaw, dt, true, map)
	var to_seat := f.destination == f.INSIDE
	# Title and garage normally prepared this already. A direct debug start
	# needs the same fitted eye before the destination frustum is tested.
	var seat := Transform3D.IDENTITY
	var fov := CABIN_FOV.x
	if maxf(f.travel, f.destination) > f.BEHIND:
		_pose_seat(car, quality)
		seat = _seat()
		fov = _steady.zoom(lerpf(CABIN_FOV.x, CABIN_FOV.y, _speed_share(car)), dt)
	_fresh = false
	var ready := true
	if stream != null:
		if f.destination > 0.0:
			cam.set_perspective(fov if to_seat else HIGH_FOV, CABIN_NEAR if to_seat else _high_near,
					float(Tiers.value(quality, "lens_sight")))
			cam.global_transform = seat if to_seat else high
		var planes := cam.get_frustum()
		if f.destination > 0.0:
			cam.set_orthogonal(size, 1.0, far)
			cam.global_transform = top
		ready = stream.prepare_switch(planes)
	if not ready:
		f.wait_seconds += dt
		if f.wait_seconds >= f.MAX_VIEW_WAIT:
			# End at the original driving view without overwriting the
			# saved choice. The next tap can retry from the visible view.
			f.set_mode(f.origin_view, f.overhead_view())
			f.cancel()
	var blocked := _low or _back < 0.999 or dt > 0.1
	# The scenery came in while the view stood still: the flight starts now, where it used to be skipped for a jump.
	if ready and f.held and not blocked and not f.at_once:
		f.cut = false
	f.held = not ready and f.travel == f.stop_at(f.origin_view)
	if blocked or not ready:
		f.cut = true
	# A turn can expose another destination sector after the handoff.
	# Hold the current framing relative to the car while it is still safe.
	if ready:
		f.travel = f.destination if f.cut else move_toward(f.travel, f.destination, dt)
	if not blocked and f.travel != f.destination and f.travelling():
		_mode = FollowCamera.VIEW_HIGH
		if f.travel >= f.HANDOFF:
			_lens(cam, sun, quality)
		var inside := false
		if f.travel <= f.BEHIND:
			f.approach(cam, at, high, HIGH_FOV, _high_near)
			if on:
				_flight_depth = maxf(0.0, (cam.global_position - high.origin).dot(cam.global_basis.z))
				cam.far += _flight_depth
				sun.directional_shadow_max_distance += _flight_depth
		else:
			_rear_entry(car)
			inside = f.enter(cam, high, seat, _body_pose, _cabin.eye, _entry, fov, _high_near)
		if _safe_frame(cam, car, map, at, stream, clampf(inverse_lerp(f.BEHIND, f.HANDOFF, f.travel), -1.0, 1.0)):
			if inside:
				_mode = FollowCamera.VIEW_CABIN
				_reveal_seat(car, dt)
			elif on:
				_light(car)
			return
		# A turn into a wall or an unloaded corner cuts to the checked end.
		f.cut = true
		release(cam, sun, true)
		_flight_depth = 0.0
		cam.global_transform = top
		cam.size = size
		cam.far = far
	var show := f.mode if ready else f.origin_view
	f.travel = f.stop_at(show)
	if ready:
		f.switching = false
	if f.cut and ready:
		_reset_picture()
		f.cut = false
	if show == FollowCamera.VIEW_HIGH:
		_seat_clock = false
		_install_high(cam, sun, car, quality, high)
	elif show == FollowCamera.VIEW_CABIN:
		_mode = show
		_lens(cam, sun, quality)
		if _fresh:
			_pose_seat(car, quality)
			fov = _steady.zoom(lerpf(CABIN_FOV.x, CABIN_FOV.y, _speed_share(car)), dt)
		_reveal_seat(car, dt)
		_install_seat(cam, fov)
		if ready:
			_fresh = false


## Cast out from the eye so the rear glass wins over anything farther back,
## such as a spoiler. Read each fitted mesh once for its own glass angle.
## The open Mjata instead crosses the back of the open cockpit.
func _rear_entry(car: Car) -> void:
	var mesh := car._body_mesh.mesh
	if mesh == _entry_mesh:
		return
	_entry_mesh = mesh
	var bounds := mesh.get_aabb().end
	var glass := OPEN_REAR
	if car.model != "mjata":
		var eye := _cabin.eye
		var finish := Vector3(eye.x, eye.y, bounds.z + 1.0)
		glass = INF
		var lean := Vector3.BACK
		var faces := mesh.get_faces()
		for i in range(0, faces.size(), 3):
			var a := faces[i]
			var b := faces[i + 1]
			var c := faces[i + 2]
			if minf(a.z, minf(b.z, c.z)) > glass or minf(a.y, minf(b.y, c.y)) > eye.y or maxf(a.y, maxf(b.y, c.y)) < eye.y:
				continue
			var hit: Variant = Geometry3D.segment_intersects_triangle(eye, finish, a, b, c)
			if hit != null and (hit as Vector3).z < glass:
				glass = (hit as Vector3).z
				lean = (c - a).cross(b - a).normalized()
		if glass == INF:
			glass = eye.z
		else:
			# The low edge of the picture is cut at the near plane, and a leaning glass is met there first:
			# the car has to be gone before that edge is through it, or one frame shows its hollow shell.
			glass += CABIN_NEAR * (1.0 + PANE_EDGE * absf(lean.y / lean.z)) + PANE_SPARE
	_entry = Vector3(bounds.y, bounds.z, glass)


## Use the exact pose whose sectors were checked. A second ray and height
## step here could move the lens past the boundary of the resident view.
func _install_high(cam: Camera3D, sun: DirectionalLight3D, car: Node3D, quality: int, high: Transform3D) -> void:
	_mode = FollowCamera.VIEW_HIGH
	_lens(cam, sun, quality)
	_light(car)
	cam.global_transform = high
	cam.near = _high_near
	cam.fov = HIGH_FOV


## Test the actual swept direction as well as the ordinary chase ray.
## `left`: how much of the lens's way down to Behind is still ahead (1 to 0), below 0 on the way into the cabin.
func _safe_frame(cam: Camera3D, car: Node3D, map: Object, at: Vector3, stream: Node, left: float) -> bool:
	if stream != null and not stream.resident(cam.get_frustum()):
		return false
	var reach := cam.global_position - (at + Vector3.UP * RAY_HEIGHT)
	if not on:
		reach = reach.limit_length(24.0)
	var back := Vector2(reach.x, reach.z).length()
	if back < 1.0:
		return true
	# Above the handoff the far camera draws nothing nearer than FollowCamera.HANDOFF_CLEAR, so no house is in its way.
	if on:
		var room := _room(cam, car, at + Vector3.UP * RAY_HEIGHT, reach, back)
		if room < 0.999 and left < 0.0:
			return false
		if left >= 0.0:
			_past_houses(cam, map, reach, reach.length() * (1.0 - room) if room < 0.999 else 0.0, smoothstep(0.0, 0.4, left))
	for k: float in [0.25, 0.5, 0.75, 1.0]:
		var p := at + reach * k
		if map.in_tunnel(p.x, p.z, at.y):
			return false
		for deck: float in map._decks_at(p.x, p.z):
			if deck > at.y + DECK_LEAST and deck < p.y + RAY_HEIGHT + DECK_SLAB + DECK_ROOM:
				return false
	return true


## On a narrow street the lens comes down through a house: draw only what stands past that house, seen from the lens. Where
## the flight was cut instead, 16 of 100 street spots in the centre ended it with a jump (1 January 2027). The physics
## wall is lower than the house, so the roofs say where it ends; three lines, or a slanting wall hides half the car.
func _past_houses(cam: Camera3D, map: Object, reach: Vector3, wall: float, share: float) -> void:
	var far := reach.length()
	var past := wall
	if map.has_method(&"roof_height"):
		for side: float in [-PAST_SIDE, 0.0, PAST_SIDE]:
			var from := cam.global_position + cam.global_basis.x * side
			var d := far - PAST_CAR
			while d > past:
				var p := from - reach * (d / far)
				if map.roof_height(p.x, p.z) > p.y:
					past = d
					break
				d -= 1.0
	if past <= 0.0:
		return
	# Step past the house and widen the lens, so that the car keeps its size: a near plane alone also cut the street
	# under the picture, and a strip of sky showed there. What is left beyond the widest lens goes by the near plane.
	# The roof cells are coarse and the last pose is a free one: hand over to it gently.
	past = minf(past + PAST_GAP, far - PAST_CAR) * share
	var half := far * tan(deg_to_rad(cam.fov) * 0.5)
	var step := clampf(past, 0.0, maxf(far - half / tan(deg_to_rad(PAST_FOV) * 0.5), 0.0))
	cam.global_position -= reach * (step / far)
	cam.fov = rad_to_deg(2.0 * atan(half / (far - step)))
	cam.near = maxf(minf(cam.near, 1.0), past - step)


## Resolve the same final shot, tilt and yaw for the button, lens and statistics.
## A bidirectional tunnel probe also protects an Above driver about to tap.
func owner(m: Node, aim: Vector3, shot: Vector4, base: float, pitch: float, yaw: float, dt: float) -> String:
	if (m._opening_on or (m.moments != null and m.moments.playing())) and not (m.moments != null and m.moments.on_street()):
		return "mission"
	if m.flying or (m.boat_race != null and m.boat_race.boating()):
		reset_tunnel()
		return "vehicle"
	if not Vector3(shot.x, shot.y, shot.z).is_equal_approx(aim) or not is_equal_approx(shot.w, 1.0) \
			or not is_equal_approx(pitch, base) or not is_zero_approx(wrapf(yaw - m.cam_yaw, -180.0, 180.0)):
		return "mission"
	var model: String = m.car.model
	var mode := _vehicle_mode(m.fcam.mode, model)
	if (m.car.borrowed() and model != "tractor" and not (m._view_lent and model == "rajdowka")) or not supports(mode, model):
		return "vehicle"
	if m.title != null and m.garage == null and m.fcam.mode == FollowCamera.VIEW_CABIN:
		return "vehicle"
	var covered := tunnel_fallback(m.map, m.car.global_position, m.car.rotation.y, dt, m.fcam.switching or dt == 0.0)
	if m._view_lent:
		return "race"
	return "vehicle" if covered else "player"


## The loan stays with the race even when a tunnel forces its overhead picture.
func allows_lens(source: String) -> bool:
	return _tunnel_hold <= 0.0 and source in ["player", "race"]


## A press can arrive between a loan or relocation and the next camera frame.
func cycle(m: Node) -> void:
	if not m._city_commands_available() or not m.hud.view_available() or m._camera_source != "player" or m._view_lent:
		return
	if not may_cycle(m):
		return
	var model: String = m.car.model
	var mode := FollowCamera.cycle(_vehicle_mode(m.fcam.mode, model), m.settings.camera_above)
	if model == "tractor" and mode == FollowCamera.VIEW_CABIN:
		mode = FollowCamera.above(m.settings.camera_above)
	m._set_view(mode, true, true, "hud")
	m.hud.highlight_view(1 if mode == FollowCamera.VIEW_HIGH else 2 if mode == FollowCamera.VIEW_CABIN else 0)
	if m.hints != null:
		m.hints.acknowledge_view(m.wallet)


func may_cycle(m: Node) -> bool:
	if m.car.in_water or m.hud.race_view or (m.car.model != "tractor" and not supports(FollowCamera.VIEW_CABIN, m.car.model)):
		return false
	var aim: Vector3 = m.car.get_global_transform_interpolated().origin + Vector3.UP * m.flags.cam_lift
	var pitch: float = m._view_pitch(false)
	return owner(m, aim, m.activities.close_shot(aim), pitch, m.activities.tilted(pitch),
			m.activities.turned(m.cam_yaw, m.top_down), 0.0) == "player"


## A lens tracks the car independently of Fixed's saved diagonal. Keep the
## chase turn rate independent of the overhead follow calculation as well.
var _street_turn := 0.0

func drive(f: FollowCamera, cam: Camera3D, sun: DirectionalLight3D, car: Car,
		quality: int, dt: float, map: Object, stream: Node) -> float:
	var mode := _vehicle_mode(f.mode, car.model)
	if f.switching and (car.model != f.origin_model or mode != f.mode or not supports(f.origin_view, car.model)):
		f.cancel()
		if not f.eyed():
			return rad_to_deg(cam.global_basis.get_euler().y)
	var heading := rad_to_deg(car.get_global_transform_interpolated().basis.get_euler().y)
	var start := f.street_yaw == INF
	if f.switching and not start:
		_driver_mode = mode  # retargeting the same path keeps its picture state
	_seed(car, mode, dt, start or f.cut and not f.switching)
	if not f.switching:
		f.cut = false
	if _fresh or (not f.switching and mode == FollowCamera.VIEW_CABIN):
		f.street_yaw = heading
		_street_turn = 0.0
	else:
		var turn := f.turn
		f.turn = _street_turn
		f.street_yaw = f.follow_street(f.street_yaw, heading,
				rad_to_deg(car.yaw_rate) if car.forward_speed > 0.0 else 0.0, dt)  # backing up, the calm old turn
		_street_turn = f.turn
		f.turn = turn
	if f.switching:
		switch_view(f, cam, sun, car, quality, dt, map, stream)
	else:
		f.street_yaw = yaw_now(mode, f.street_yaw, heading)
		_place(cam, sun, car, mode, f.street_yaw, quality, dt, map)
	if not f.switching and mode == FollowCamera.VIEW_CABIN:
		return heading
	return rad_to_deg(cam.global_basis.get_euler().y)
