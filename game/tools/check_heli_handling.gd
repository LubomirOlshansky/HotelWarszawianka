extends SceneTree
## The helicopter is easy to fly (F, 2026-12-07: "people say it's hard to go with the heli"), on a
## flat synthetic world with one tower, no map:
##  1. full stick at a 120 m tower from the cruise height: it lifts over by itself, never stops dead
##     (never `blocked`, never under MIN_SHARE of top speed), and is back at its own height after;
##  2. the same with a car on the sling (the rope and the car hang under it);
##  3. the stick let go at full speed: it stops within STOP_LIMIT m (LOADED_STOP with a car on the
##     sling); full stick to a quarter slows to it within EASE_LIMIT s; a 90° turn of the stick is
##     flown within EASE_LIMIT s;
##  4. full stick reversed at full speed: 90 % of top speed the other way within TURN_LIMIT s;
##  5. sinking on purpose towards a low roof ahead: no lift fights it;
##  6. hovering next to the tower: no lift;
##  7. stick pushed sideways into the tower from a standstill: it climbs over, not stuck;
##  9. with `auto_lift` off (check_landmarks.gd's flights) the tower still stops it: the roof grid
##     stays a wall to prove;
##  8. the camera (follow_camera.gd `heli_yaw`) holds still while the stick is held, so a held way
##     stays where the thumb is on the screen, and stays put after the release too (F 2026-12-14);
##     the body faces the stick within FACE_LIMIT s and keeps its heading once the stick is let go.
## 10. a disabled searchlight skips the ground query while the navigation lights keep working.
## Prints "check_heli_handling: OK" or the problems.
##   godot --headless --path game --script res://tools/check_heli_handling.gd
const Heli := preload("res://scripts/heli.gd")
const DT := 1.0 / 60.0
const MIN_SHARE := 0.35
const FollowCamera := preload("res://scripts/follow_camera.gd")
## The stop from full speed, as seconds of that speed (14 m and 18 m at the old 35 m/s top; build 20
## made the top 50 m/s, so the limit is the time it takes, not a fixed distance).
const STOP_LIMIT := 0.4
const LOADED_STOP := 0.69
const EASE_LIMIT := 1.2
const FACE_LIMIT := 0.4
const TURN_LIMIT := 1.8
const BACK_LIMIT := 10.0
## The tower: x 200..230, z -15..15, TOWER m tall; a low roof (LOW m) at x 120..150.
const TOWER := 120.0
const LOW := 20.0

var bad: Array[String] = []


func _init() -> void:
	_run.call_deferred()


static func _top(x: float, z: float, r: float, low := false) -> float:
	var h := 0.0
	if x + r >= 200.0 and x - r <= 230.0 and z + r >= -15.0 and z - r <= 15.0:
		h = TOWER
	if low and x + r >= 120.0 and x - r <= 150.0 and z + r >= -15.0 and z - r <= 15.0:
		h = maxf(h, LOW)
	return h


func _heli(low := false) -> Heli:
	var h := Heli.new()
	root.add_child(h)
	h.top_height = func(x: float, z: float, r: float) -> float: return _top(x, z, r, low)
	h.tallest_near = func(x: float, z: float, r: float) -> float: return _top(x, z, r, low)
	h.bounds = Rect2(-2000, -2000, 4000, 4000)
	return h


func _run() -> void:
	await process_frame
	for sling in [0.0, 1.0]:
		await _over_tower(sling)
	for sling in [0.0, 1.0]:
		await _stop(sling)
	await _quarter_and_turn()
	await _reverse()
	await _sink_onto_low_roof()
	await _hover_beside()
	await _push_into_wall()
	await _no_lift()
	_camera()
	_check_searchlight()
	if bad.is_empty():
		print("check_heli_handling: OK")
		quit(0)
	else:
		for b in bad:
			print("check_heli_handling: " + b)
		quit(1)


## Count surface queries at night to keep the hidden beam from costing work each frame.
func _check_searchlight() -> void:
	var h := _heli()
	var queries: Array[Vector2] = []
	h.top_height = func(x: float, z: float, _r: float) -> float:
		queries.append(Vector2(x, z))
		return 0.0
	h.add_nav_lights()
	h.lights = 1.0
	h.searchlight = false
	h._update_lights(DT, 0.0, 0.0)
	if not queries.is_empty() or h._search.visible or h._search_beam.visible:
		bad.append("the disabled searchlight queried the surface or showed its beam")
	if h._nav[0].emission_energy_multiplier <= 0.0 or h._beacon.emission_energy_multiplier <= 0.0:
		bad.append("the navigation lights went out with the searchlight")
	h.searchlight = true
	h._update_lights(DT, 0.0, 0.0)
	if queries.is_empty() or not h._search.visible or not h._search_beam.visible:
		bad.append("the enabled searchlight must follow the surface and show its beam")
	h.free()


func _cruise(h: Heli, at: Vector3, speed: float) -> void:
	h.place(at, -PI * 0.5, Heli.CRUISE)
	h._launching = false
	h.vel = Vector3(speed, 0, 0)
	await process_frame


## 1, 2: from x 0 at full speed towards the tower, cruise height, until x 400.
func _over_tower(sling: float) -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(0, Heli.CRUISE, 0), Heli.MAX_SPEED * (1.0 - Heli.LOAD_SLOW * sling))
	h.sling = sling
	h.input_dir = Vector3(1, 0, 0)
	var t := 0.0
	var slowest := INF
	var blocked := 0
	var top_y := 0.0
	var low_clear := INF
	var frames := 0
	h.spent_usec = 0
	while h.global_position.x < 400.0 and t < 40.0:
		h._physics_process(DT)
		frames += 1
		t += DT
		if h.blocked:
			blocked += 1
		slowest = minf(slowest, h.speed())
		top_y = maxf(top_y, h.global_position.y)
		if h.global_position.x > 195.0 and h.global_position.x < 235.0:
			low_clear = minf(low_clear, h.global_position.y - TOWER)
	var top := Heli.MAX_SPEED * (1.0 - Heli.LOAD_SLOW * sling)
	var tag := "tower (sling %.0f)" % sling
	print("check_heli_handling: %s: %.1f s to x 400, slowest %.1f m/s, blocked %d frames, clearance %.1f m, top %.0f m, %.1f µs a frame" % [
			tag, t, slowest, blocked, low_clear, top_y, float(h.spent_usec) / maxf(frames, 1)])
	if h.global_position.x < 400.0:
		bad.append("%s: never got past (x %.0f after %.0f s)" % [tag, h.global_position.x, t])
	if blocked > 0:
		bad.append("%s: stopped by the tower for %d frames" % [tag, blocked])
	if slowest < MIN_SHARE * top:
		bad.append("%s: slowed to %.1f m/s (min %.1f)" % [tag, slowest, MIN_SHARE * top])
	var need := 2.0 + (Heli.LIFT_ROPE if sling > 0.0 else 0.0)
	if low_clear < need:
		bad.append("%s: crossed the roof %.1f m over it (need %.1f)" % [tag, low_clear, need])
	# 7 of the header's list, the after: back at its own height.
	var back := 0.0
	while back < BACK_LIMIT and absf(h.above_ground - Heli.CRUISE) > 3.0:
		h._physics_process(DT)
		back += DT
	if absf(h.above_ground - Heli.CRUISE) > 3.0:
		bad.append("%s: still %.0f m up %.0f s after the tower (own height %.0f)" % [tag, h.above_ground, BACK_LIMIT, Heli.CRUISE])
	h.free()


## 3: let go at full speed in the open.
func _stop(sling: float) -> void:
	var h := _heli()
	await process_frame
	var top := Heli.MAX_SPEED * (1.0 - Heli.LOAD_SLOW * sling)
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), top)
	h.sling = sling
	h.input_dir = Vector3.ZERO
	var x0 := h.global_position.x
	var t := 0.0
	while h.speed() > 0.5 and t < 10.0:
		h._physics_process(DT)
		t += DT
	var d := h.global_position.x - x0
	var limit := (STOP_LIMIT if sling == 0.0 else LOADED_STOP) * Heli.MAX_SPEED * (1.0 - Heli.LOAD_SLOW * sling)
	print("check_heli_handling: stop from full speed (sling %.0f): %.1f m, %.2f s" % [sling, d, t])
	if d > limit:
		bad.append("stop from full speed (sling %.0f) took %.1f m (limit %.1f)" % [sling, d, limit])
	h.free()


## 3: full stick to a quarter, and full stick turned 90°.
func _quarter_and_turn() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), Heli.MAX_SPEED)
	h.input_dir = Vector3(0.25, 0, 0)
	var t := 0.0
	while h.speed() > 0.25 * Heli.MAX_SPEED + 1.5 and t < 10.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: full to a quarter stick: %.2f s" % t)
	if t > EASE_LIMIT:
		bad.append("full to a quarter stick took %.2f s (limit %.2f)" % [t, EASE_LIMIT])
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), Heli.MAX_SPEED)
	h.input_dir = Vector3(0, 0, 1)
	t = 0.0
	while rad_to_deg(Vector2(h.vel.x, h.vel.z).angle_to(Vector2(0, 1))) > 10.0 and t < 10.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: a 90 degree turn to within 10 degrees: %.2f s" % t)
	if t > EASE_LIMIT:
		bad.append("a 90 degree turn took %.2f s (limit %.2f)" % [t, EASE_LIMIT])
	# F 2026-12-14: the body points where the stick does at once (within FACE_LIMIT s to 10°, was ~1 s),
	# and let go it holds that heading while it slows (it used to keep turning after the velocity).
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), Heli.MAX_SPEED)
	h.input_dir = Vector3(0, 0, 1)
	t = 0.0
	while absf(angle_difference(h.rotation.y, atan2(0.0, -1.0))) > deg_to_rad(10.0) and t < 5.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: the body faces a 90 degree stick within 10 degrees in %.2f s" % t)
	if t > FACE_LIMIT:
		bad.append("the body took %.2f s to face a 90 degree stick (limit %.2f)" % [t, FACE_LIMIT])
	for i in 60:
		h._physics_process(DT)
	var settled := h.rotation.y
	h.input_dir = Vector3(1, 0, 0)
	for i in 6:  # a 0.1 s flick of the stick, then let go
		h._physics_process(DT)
	h.input_dir = Vector3.ZERO
	var at_release := h.rotation.y
	for i in 180:
		h._physics_process(DT)
	if absf(angle_difference(h.rotation.y, at_release)) > deg_to_rad(1.0) or is_equal_approx(settled, at_release):
		bad.append("let go, the body kept turning %.0f degrees (or a flick didn't turn it)" % rad_to_deg(absf(angle_difference(h.rotation.y, at_release))))
	h.free()


## 4: full stick the other way at full speed.
func _reverse() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), Heli.MAX_SPEED)
	h.input_dir = Vector3(-1, 0, 0)
	var t := 0.0
	var zero := -1.0
	while h.vel.x > -0.9 * Heli.MAX_SPEED and t < 10.0:
		h._physics_process(DT)
		t += DT
		if zero < 0.0 and h.vel.x <= 0.0:
			zero = t
	print("check_heli_handling: reverse: stopped at %.2f s, 90 %% the other way at %.2f s" % [zero, t])
	if t > TURN_LIMIT:
		bad.append("reversing to 90 %% of top speed took %.2f s (limit %.2f)" % [t, TURN_LIMIT])
	h.free()


## 5: slow at 30 m towards the 20 m roof at x 120..150, sinking from x 112: it may come down onto it.
func _sink_onto_low_roof() -> void:
	var h := _heli(true)
	await process_frame
	h.place(Vector3(60, 30.0, 0), -PI * 0.5, 30.0)
	h._launching = false
	h.vel = Vector3(8.0, 0, 0)
	await process_frame
	h.input_dir = Vector3(0.25, 0, 0)
	var t := 0.0
	var over := INF
	while h.global_position.x < 145.0 and t < 30.0:
		h.climb = -1.0 if h.global_position.x > 112.0 else 0.0
		h._physics_process(DT)
		t += DT
		if h.global_position.x > 135.0:
			over = minf(over, h.global_position.y - LOW)
	print("check_heli_handling: sinking onto a low roof: %.1f m over it near its far side" % over)
	if over > 4.0:
		bad.append("sinking onto a %.0f m roof: still %.1f m over it (a lift fought the sink)" % [LOW, over])
	h.free()


## 6: hovering 20 m from the tower's side: the height stays the player's.
func _hover_beside() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(180, Heli.CRUISE, 0), 0.0)
	var t := 0.0
	while t < 5.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: hovering by the tower: %.1f m up" % h.above_ground)
	if absf(h.above_ground - Heli.CRUISE) > 2.0:
		bad.append("hovering by the tower moved it to %.1f m (own height %.0f)" % [h.above_ground, Heli.CRUISE])
	h.free()


## 7: from a hover 10 m south of the tower's side, the stick pushes north into it.
func _push_into_wall() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(215, Heli.CRUISE, 22), 0.0)
	h.input_dir = Vector3(0, 0, -1)
	var t := 0.0
	while h.global_position.z > -30.0 and t < 20.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: pushed into the tower from a hover: across in %.1f s" % t)
	if h.global_position.z > -30.0:
		bad.append("pushed into the tower from a hover: still stuck after %.0f s (z %.0f)" % [t, h.global_position.z])
	h.free()


## 8: the camera 90° off the heading: held 3 s it stays; let go, it stays too (F 2026-12-14: the
## view swinging round after a stop read as the helicopter still turning); only flown ahead it turns.
func _camera() -> void:
	var cam := FollowCamera.new()
	var yaw := 0.0
	var t := 0.0
	while t < 3.0:
		yaw = cam.heli_yaw(yaw, 90.0, true, 0.0, DT)
		t += DT
	var held := yaw
	if absf(held) > 0.5:
		bad.append("the camera turned %.0f degrees under a held stick" % held)
	var since := 0.0
	while since < 4.0:
		since += DT
		yaw = cam.heli_yaw(yaw, 90.0, false, since, DT)
	print("check_heli_handling: camera: held %.1f deg, 4 s after the release %.1f deg (heading 90)" % [held, yaw])
	if absf(yaw - held) > 0.5:
		bad.append("the camera swung %.0f degrees by itself after the release" % absf(yaw - held))
	# Build 20 (B20-14): held ahead (the stick in the screen's top half) the camera comes round as the
	# helicopter turns; held sideways it still waits (ADR-0026's spiral); a thumb resting in the dead
	# zone is no hold.
	yaw = 0.0
	t = 0.0
	while t < 4.0:
		yaw = cam.heli_yaw(yaw, 45.0, true, 0.0, DT, FollowCamera.aims_ahead(Vector2(0.7, -0.7)))
		t += DT
	print("check_heli_handling: camera: held ahead 4 s, %.1f deg (heading 45)" % yaw)
	if absf(45.0 - yaw) > 5.0:
		bad.append("held ahead, the camera was %.0f degrees off a 45 degree turn after 4 s" % absf(45.0 - yaw))
	yaw = 0.0
	for i in 180:
		yaw = cam.heli_yaw(yaw, 90.0, true, 0.0, DT, FollowCamera.aims_ahead(Vector2(1.0, 0.0)))
	if absf(yaw) > 0.5:
		bad.append("held sideways, the camera turned %.0f degrees" % yaw)
	if FollowCamera.aims_ahead(Vector2.ZERO) or FollowCamera.aims_ahead(Vector2(0.0, 1.0)):
		bad.append("no aim, or one down the screen, counts as flying ahead")
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("_heli_held = aim != Vector2.ZERO"):
		bad.append("main.gd's held is not the aim that steers (a resting thumb holds the camera)")


## 9: auto_lift off: the tower stops it at its height, as check_landmarks.gd needs.
func _no_lift() -> void:
	var h := _heli()
	h.auto_lift = false
	await process_frame
	await _cruise(h, Vector3(0, Heli.CRUISE, 0), Heli.MAX_SPEED)
	h.input_dir = Vector3(1, 0, 0)
	var blocked := false
	for f in 900:
		h._physics_process(DT)
		blocked = blocked or h.blocked
	print("check_heli_handling: lift off: blocked %s, x %.0f, %.0f m up" % [blocked, h.global_position.x, h.above_ground])
	if not blocked or h.global_position.x > 200.0:
		bad.append("with auto_lift off the tower did not stop it (x %.0f)" % h.global_position.x)
	h.free()
