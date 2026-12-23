extends RefCounted
## The street-level cameras (DEV → "Widok z ulicy (test)", F 2026-12-22, an experiment): a low chase
## camera behind the car (follow_camera.gd VIEW_CHASE) and the driver's own eyes (VIEW_CABIN), both
## through a perspective lens on the game's one camera.
##
## main.gd's `_update_camera` runs the follow camera as ever (its yaw, focus and view size feed the
## traffic, the streamer, the sound and the minimap); while the player drives, `place` then puts the
## lens on that camera, and `release` takes it off at the start of the next frame. Whatever shows
## another picture (a cinematic look, the helicopter, a venue, Fotka) therefore finds the orthographic
## camera it knows. The shaders tell the two apart by the projection matrix itself, so nothing is set
## on a material here: post.gdshader draws the outlines and the haze for a lens, ground.gdshader lifts
## its layers by depth alone.

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Models := preload("res://scripts/models.gd")
const Cabin := preload("res://scripts/cabin.gd")
const Tiers := preload("res://scripts/tiers.gd")

## The chase camera: metres behind the car and over it, degrees down, the lens (vertical degrees) at a
## crawl and flat out.
const BACK := 7.2
const UP := 3.1
const DOWN := 12.0
const CHASE_FOV := Vector2(50.0, 62.0)
## The driver's lens and how far it looks down.
const CABIN_FOV := Vector2(56.0, 64.0)
const CABIN_DOWN := 4.0
## How far the lens sees (m), by quality (tiers.gd LOW .. EXPERIMENTAL). post.gdshader fades the last
## half of it into the sky, so nothing is seen cut off.
const SIGHT: Array[float] = [260.0, 340.0, 480.0, 600.0, 680.0]
## The sun's shadow map covers this far from the lens (the follow camera's covers its whole depth).
const SHADOW_FAR := 110.0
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
var _back := BACK
var _y := INF
var _far_shadow := 900.0
var _cabin: Cabin
var _inside: Node3D
var _car: Node3D
var _before := FollowCamera.VIEW_NORMAL
var _ray := PhysicsRayQueryParameters3D.new()


## The camera view for the DEV row's `choice` (0 off, 1 chase, 2 cabin); off goes back to the view
## the player had (`now`: the one set).
func pick(choice: int, now: int) -> int:
	if now < FollowCamera.VIEW_CHASE:
		_before = now
	return _before if choice <= 0 else mini(FollowCamera.VIEW_CHASE + choice - 1, FollowCamera.VIEW_CABIN)


## The follow camera's yaw this frame (degrees): the driver looks where the car points, and a view just
## chosen starts right behind the car.
func yaw_now(mode: int, yaw: float, heading: float) -> float:
	var fresh := mode != _mode
	_mode = mode
	return heading if mode == FollowCamera.VIEW_CABIN or (fresh and mode == FollowCamera.VIEW_CHASE) else yaw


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
func release(cam: Camera3D, sun: DirectionalLight3D) -> void:
	if not on:
		return
	on = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 1.0
	sun.directional_shadow_max_distance = _far_shadow
	if _cabin != null and _cabin.visible:
		_cabin.visible = false
		_car.hide_body(false)


## The lens for this frame. `yaw`: the follow camera's (degrees). `quality`: the tier's index.
func place(cam: Camera3D, sun: DirectionalLight3D, car: Node3D, mode: int, yaw: float, quality: int, dt: float) -> void:
	on = true
	_far_shadow = sun.directional_shadow_max_distance
	sun.directional_shadow_max_distance = SHADOW_FAR
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.far = SIGHT[clampi(quality, 0, SIGHT.size() - 1)]
	var fast := clampf(absf(car.forward_speed) / maxf(car.max_speed * car.top_mult, 1.0), 0.0, 1.0)
	# The ROWERILO bike has no cabin: the rider is seen from behind.
	if mode == FollowCamera.VIEW_CABIN and car.model != "bike":
		_place_inside(cam, car, fast)
	else:
		_place_behind(cam, car, yaw, fast, dt)


func _place_behind(cam: Camera3D, car: Node3D, yaw: float, fast: float, dt: float) -> void:
	var at := car.get_global_transform_interpolated().origin
	_y = at.y if absf(at.y - _y) > 3.0 else lerpf(_y, at.y, 1.0 - exp(-HEIGHT_RATE * dt))
	at.y = _y
	var basis := Basis.from_euler(Vector3(deg_to_rad(-DOWN), deg_to_rad(yaw), 0.0))
	var away := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	var from := at + Vector3.UP * 1.3
	var reach := away * BACK + Vector3.UP * (UP - 1.3)
	var room := _room(cam, car, from, reach)
	_back = minf(room, move_toward(_back, room, BACK_OFF * dt))
	cam.near = 0.3
	cam.fov = lerpf(CHASE_FOV.x, CHASE_FOV.y, fast)
	cam.global_transform = Transform3D(basis, from + reach * (_back / BACK))


## How far back (m, of BACK) the camera can stand before a wall.
func _room(cam: Camera3D, car: Node3D, from: Vector3, reach: Vector3) -> float:
	var space := cam.get_world_3d().direct_space_state
	var skip: Array[RID] = [(car as CollisionObject3D).get_rid()]
	_ray.from = from
	_ray.to = from + reach * ((BACK + WALL_GAP) / BACK)
	for i in 6:
		_ray.exclude = skip
		var hit := space.intersect_ray(_ray)
		if hit.is_empty():
			break
		if StringName(str((hit["collider"] as Object).get_meta("solid", ""))) in WALLS:
			var share := from.distance_to(hit["position"]) / reach.length()
			return clampf(share * BACK - WALL_GAP, LEAST_BACK, BACK)
		skip.append(hit["rid"])
	return BACK


func _place_inside(cam: Camera3D, car: Node3D, fast: float) -> void:
	if _cabin == null:
		_cabin = Cabin.new()
		_car = car
		_inside = car.inside()
		_inside.add_child(_cabin)
	_cabin.fit(car.model, car.paint, car.stripe)
	car.hide_body(true)
	_cabin.turn_wheel(car.steer_now)
	_cabin.visible = true
	# The seat is the body's: it leans and dips with it.
	var xf := car.get_global_transform_interpolated() * _inside.transform
	cam.near = 0.06
	cam.fov = lerpf(CABIN_FOV.x, CABIN_FOV.y, fast)
	cam.global_transform = xf * Transform3D(Basis.from_euler(Vector3(deg_to_rad(-CABIN_DOWN), 0.0, 0.0)), _cabin.eye)
