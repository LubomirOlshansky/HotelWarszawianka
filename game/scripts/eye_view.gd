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
## Under a deck too low for it (its slab DECK_SLAB m thick, DECK_ROOM m clear over the camera) it comes
## down to the low camera's place, at DUCK_RATE (1/s): the decks are not solid, so the walls' ray can't
## tell it. A deck under DECK_LEAST m over the car is the road it drives on. Asked every DECK_EVERY frames.
const DUCK_RATE := 5.0
const DECK_SLAB := 1.6
const DECK_ROOM := 0.8
const DECK_LEAST := 2.5
const DECK_EVERY := 4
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
const WALLS: Array[StringName] = [&"building", &"lod2", &"small_building", &"landmark", &"tunnel", &"portal", &"pier", &"struct_wall", &"pocket", &"garage_door"]
## The camera's gap to such a wall, its least distance from the car, and how fast it backs off again (m/s).
const WALL_GAP := 0.4
const LEAST_BACK := 2.2
const BACK_OFF := 5.0
## The chase camera's height follows the car's at this rate (1/s): a kerb doesn't jolt the picture.
const HEIGHT_RATE := 9.0

## Whether the lens is on the camera now.
var on := false
var _mode := -1
var _back := 1.0  ## the share of the way back to its place the camera stands at
var _low := false  ## a deck too low for the high camera stands over it or the car
var _asked := 0
var _cleared := false
var _dressed := false
var _own := {}  ## material -> its shader for the view from above
var _prepared := {}  ## overhead shader -> lean shader readied by `prepare`
var _lean := false  ## the current picture uses the prepared shaders
var _fading: Array[ShaderMaterial] = []  ## the city's crowns, trunks, lamps and benches
var _duck := 0.0  ## 0 the high camera at its height, 1 down at the low one's place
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


func boar_visible() -> bool:
	return _sheltered and _cabin._head.visible


func lean_active() -> bool:
	return on and _lean


## The rally car can use a chase lens. The job vehicles and unsupported cabins use the view from above.
static func supports(mode: int, model: String) -> bool:
	return Models.PLAYER_BODIES.has(model) or (model == "rajdowka" and mode != FollowCamera.VIEW_CABIN)


## Enter on approach from either direction. Keep the cutaway until the car and both sides of it
## have cleared the covered corridor, including when reversing at a portal.
func tunnel_fallback(map: Object, at: Vector3, heading: float, dt: float, force := false) -> bool:
	var held := _tunnel_hold > 0.0
	_tunnel_hold = maxf(_tunnel_hold - dt, 0.0)
	if force or _tunnel_asked % DECK_EVERY == 0 or (held and _tunnel_hold == 0.0):
		var away := Vector3(sin(heading), 0.0, cos(heading)) * HIGH_BACK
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
func place(cam: Camera3D, sun: DirectionalLight3D, car: Node3D, mode: int, yaw: float, quality: int, dt: float, map: Object = null) -> void:
	_mode = mode
	_lens(cam, sun, quality)
	var high := mode == FollowCamera.VIEW_HIGH
	if high and map != null:
		if _asked % DECK_EVERY == 0:
			_low = _low_deck(map, car.global_position, yaw)
		_asked += 1
	_duck = lerpf(_duck, float(_low), 1.0 - exp(-DUCK_RATE * dt)) if high else 1.0
	var fast := clampf(absf(car.forward_speed) / maxf(car.max_speed * car.top_mult, 1.0), 0.0, 1.0)
	if mode == FollowCamera.VIEW_CABIN and Models.PLAYER_BODIES.has(car.model):
		_place_inside(cam, car, fast, dt, quality)
	else:
		_place_behind(cam, car, yaw, fast, high, dt)


## A venue places its own pose on the same lens the city uses. Its car is a proxy, with no cabin.
func venue_lens(cam: Camera3D, sun: DirectionalLight3D, quality: int, pose: Transform3D, fov: float) -> void:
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


## The trees and street lamps between the camera behind the car and the car go whole (foliage.gdshader and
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


## The ground and the houses take their shaders for this view once those are ready, and give them back with the lens.
func _dress(map: Object) -> void:
	if _prepared.is_empty() or on == _dressed:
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
	var away := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw))) * HIGH_BACK
	for k: float in [0.0, 0.5, 1.0]:
		var p := at + away * k
		for top: float in map._decks_at(p.x, p.z):
			if top > at.y + DECK_LEAST and top - DECK_SLAB < at.y + HIGH_UP + DECK_ROOM:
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


func _place_behind(cam: Camera3D, car: Node3D, yaw: float, fast: float, high: bool, dt: float) -> void:
	_light(car)
	cam.global_transform = _behind_pose(cam, car, yaw, dt)
	cam.near = _high_near if high else 0.3
	cam.fov = HIGH_FOV if high else lerpf(CHASE_FOV.x, CHASE_FOV.y, fast)


var _high_near := HIGH_NEAR


func _behind_pose(cam: Camera3D, car: Node3D, yaw: float, dt: float) -> Transform3D:
	var at := car.get_global_transform_interpolated().origin
	_y = at.y if absf(at.y - _y) > 3.0 else lerpf(_y, at.y, 1.0 - exp(-HEIGHT_RATE * dt))
	at.y = _y
	var basis := Basis.from_euler(Vector3(deg_to_rad(-lerpf(HIGH_DOWN, DOWN, _duck)), deg_to_rad(yaw), 0.0))
	var away := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	var from := at + Vector3.UP * 1.3
	var back := lerpf(HIGH_BACK, BACK, _duck)
	var reach := away * back + Vector3.UP * (lerpf(HIGH_UP, UP, _duck) - 1.3)
	var room := _room(cam, car, from, reach, back)
	_back = minf(room, move_toward(_back, room, BACK_OFF / back * dt))
	_high_near = clampf(reach.length() * _back - HIGH_CLEAR, 0.3, HIGH_NEAR)
	return Transform3D(basis, from + reach * _back)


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
			var share := from.distance_to(hit["position"]) / reach.length()
			return clampf(share - WALL_GAP / back, LEAST_BACK / back, 1.0)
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


func _place_inside(cam: Camera3D, car: Node3D, fast: float, dt := 0.0, quality := Tiers.level) -> void:
	_show_seat(car, quality, dt)
	cam.near = 0.06
	cam.fov = lerpf(CABIN_FOV.x, CABIN_FOV.y, fast)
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
	# Sample the whole sprung body. Its local pose alone is the latest physics
	# tick, up to a full kerb bounce ahead of the interpolated chassis.
	_cabin.global_transform = _inside.get_global_transform_interpolated()


func _show_seat(car: Node3D, quality: int, dt: float) -> void:
	_fit_seat(car, quality)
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
func switch_view(f: FollowCamera, cam: Camera3D, sun: DirectionalLight3D, car: Node3D,
		quality: int, dt: float, map: Object, stream: Node) -> void:
	var at := car.get_global_transform_interpolated().origin
	var top := cam.global_transform
	var size := cam.size
	var far := cam.far
	var yaw := f.street_yaw
	_low = _low_deck(map, at, yaw)
	_duck = float(_low)
	var high := _behind_pose(cam, car, yaw, dt)
	var fast := clampf(absf(car.forward_speed) / maxf(car.max_speed * car.top_mult, 1.0), 0.0, 1.0)
	var fov := lerpf(CABIN_FOV.x, CABIN_FOV.y, fast)
	var to_seat := f.destination == f.INSIDE
	# Title and garage normally prepared this already. A direct debug start
	# needs the same fitted eye before the destination frustum is tested.
	var seat := Transform3D.IDENTITY
	if maxf(f.travel, f.destination) > f.BEHIND:
		_fit_seat(car, quality)
		seat = _seat()
	var ready := true
	if stream != null:
		if f.destination > 0.0:
			cam.set_perspective(fov if to_seat else HIGH_FOV, 0.06 if to_seat else _high_near,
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
			inside = f.enter(cam, high, seat, fov, _high_near)
		if _safe_frame(cam, car, map, at, stream):
			if inside:
				_mode = FollowCamera.VIEW_CABIN
				_show_seat(car, quality, dt)
			elif on:
				_light(car)
			return
		# A turn into a wall or an unloaded corner cuts to the checked end.
		release(cam, sun, true)
		_flight_depth = 0.0
		cam.global_transform = top
		cam.size = size
		cam.far = far
	var show := f.mode if ready else f.origin_view
	f.travel = f.stop_at(show)
	if ready:
		f.switching = false
	if show == FollowCamera.VIEW_HIGH:
		_install_high(cam, sun, car, quality, high)
	elif show == FollowCamera.VIEW_CABIN:
		place(cam, sun, car, show, yaw, quality, dt, map)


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
func _safe_frame(cam: Camera3D, car: Node3D, map: Object, at: Vector3, stream: Node) -> bool:
	if stream != null and not stream.resident(cam.get_frustum()):
		return false
	var reach := cam.global_position - (at + Vector3.UP * 1.3)
	if not on:
		reach = reach.limit_length(24.0)
	var back := Vector2(reach.x, reach.z).length()
	if back < 1.0:
		return true
	if _room(cam, car, at + Vector3.UP * 1.3, reach, back) < 0.999:
		return false
	for k: float in [0.25, 0.5, 0.75, 1.0]:
		var p := at + reach * k
		if map.in_tunnel(p.x, p.z, at.y):
			return false
		for deck: float in map._decks_at(p.x, p.z):
			if deck > at.y + DECK_LEAST and deck < p.y + 1.3 + DECK_SLAB + DECK_ROOM:
				return false
	return true


## Resolve the same final shot, tilt and yaw for the button, lens and statistics.
## A bidirectional tunnel probe also protects an Above driver about to tap.
func owner(m: Node, aim: Vector3, shot: Vector4, base: float, pitch: float, yaw: float, dt: float) -> String:
	if m._opening_on or (m.moments != null and m.moments.playing()):
		return "mission"
	if m.flying or (m.boat_race != null and m.boat_race.boating()):
		reset_tunnel()
		return "vehicle"
	if not Vector3(shot.x, shot.y, shot.z).is_equal_approx(aim) or not is_equal_approx(shot.w, 1.0) \
			or not is_equal_approx(pitch, base) or not is_zero_approx(wrapf(yaw - m.cam_yaw, -180.0, 180.0)):
		return "mission"
	var model: String = m.car.model
	if (m.car.borrowed() and not (m._view_lent and model == "rajdowka")) or not supports(m.fcam.mode, model):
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
	var mode := FollowCamera.cycle(m.fcam.mode, m.settings.camera_above)
	m._set_view(mode, true, true, "hud")
	m.hud.highlight_view(1 if mode == FollowCamera.VIEW_HIGH else 2 if mode == FollowCamera.VIEW_CABIN else 0)
	if m.hints != null:
		m.hints.acknowledge_view(m.wallet)


func may_cycle(m: Node) -> bool:
	if m.car.in_water or m.hud.race_view or not supports(FollowCamera.VIEW_CABIN, m.car.model):
		return false
	var aim: Vector3 = m.car.get_global_transform_interpolated().origin + Vector3.UP * m.flags.cam_lift
	var pitch: float = m._view_pitch(false)
	return owner(m, aim, m.activities.close_shot(aim), pitch, m.activities.tilted(pitch),
			m.activities.turned(m.cam_yaw, m.top_down), 0.0) == "player"


## A lens tracks the car independently of Fixed's saved diagonal. Keep the
## chase turn rate independent of the overhead follow calculation as well.
var _street_turn := 0.0

func drive(f: FollowCamera, cam: Camera3D, sun: DirectionalLight3D, car: Node3D,
		quality: int, dt: float, map: Object, stream: Node) -> void:
	if f.switching and car.model != f.origin_model:
		f.cancel()
	var heading := rad_to_deg(car.get_global_transform_interpolated().basis.get_euler().y)
	if f.street_yaw == INF or (not f.switching and f.mode == FollowCamera.VIEW_CABIN):
		f.street_yaw = heading
		_street_turn = 0.0
	else:
		var turn := f.turn
		f.turn = _street_turn
		f.street_yaw = f.follow_yaw(f.street_yaw, heading, absf(car.forward_speed), false, false, 0.0, 0.0, dt)
		_street_turn = f.turn
		f.turn = turn
	if f.switching:
		switch_view(f, cam, sun, car, quality, dt, map, stream)
	else:
		f.street_yaw = yaw_now(f.mode, f.street_yaw, heading)
		place(cam, sun, car, f.mode, f.street_yaw, quality, dt, map)
