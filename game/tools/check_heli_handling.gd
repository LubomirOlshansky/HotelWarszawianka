extends SceneTree
## The helicopter is easy to fly (F, 2026-12-07: "people say it's hard to go with the heli"), on a
## flat synthetic world with one tower, no map:
##  1. full stick at a 120 m tower from the cruise height: it lifts over by itself, never stops dead
##     (never `blocked`, never under MIN_SHARE of top speed), and is back at its own height after;
##  2. the same with a car on the sling (the rope and the car hang under it);
##  3. letting go at full speed stops within the limit, and dropping to a quarter stick slows;
##  4. back stick brakes forward flight before slow reverse, with fine control near centre;
##  5. sinking on purpose onto a low roof: no lift fights it or raises it after contact;
##  6. hovering next to the tower: no lift;
##  7. forward flight into the tower from a standstill climbs over it;
##  8. held left keeps turning with the camera behind it, release settles the camera, and up
##     alone flies straight;
##  9. with auto_lift off the tower still stops it, as check_landmarks.gd needs, also when it
##     flies in over a roof just above its own height (no lift clearance is added over it);
## 10. a disabled searchlight skips the ground query while the navigation lights keep working;
## 11. lifted over the tower and let go over its roof, it hovers clear of the roof (a car on the
##     sling too) instead of settling onto it, and ▼ still sets it down there;
## 12. both bodies (the boxes, heli_body.gd on High and above) stand on the same skids with the
##     rope's way down clear, the rich one costs no more draw calls, and a new quality shows at the
##     next take-off, never in flight.
## Prints "check_heli_handling: OK" or the problems.
##   godot --headless --path game --script res://tools/check_heli_handling.gd
const Heli := preload("res://scripts/heli.gd")
const DT := 1.0 / 60.0
const MIN_SHARE := 0.35
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
## The stop from full speed, as seconds of that speed (14 m and 18 m at the old 35 m/s top; build 20
## made the top 50 m/s, so the limit is the time it takes, not a fixed distance).
const STOP_LIMIT := 0.4
const LOADED_STOP := 0.69
const EASE_LIMIT := 1.2
const BACK_LIMIT := 10.0
## The tower: x 200..230, z -15..15, TOWER m tall; a low roof (LOW m) at x 120..190.
const TOWER := 120.0
const LOW := 20.0

var bad: Array[String] = []


func _init() -> void:
	_run.call_deferred()


static func _top(x: float, z: float, r: float, low := false) -> float:
	var h := 0.0
	if x + r >= 200.0 and x - r <= 230.0 and z + r >= -15.0 and z - r <= 15.0:
		h = TOWER
	if low and x + r >= 120.0 and x - r <= 190.0 and z + r >= 85.0 and z - r <= 115.0:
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
	await _quarter()
	await _sink_onto_low_roof()
	await _hover_beside()
	for sling in [0.0, 1.0]:
		await _linger_over_roof(sling)
	await _push_into_wall()
	await _no_lift()
	_heading_steering()
	_reverse()
	_lift_speed()
	_shadow_heading()
	_check_searchlight()
	_bodies()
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


## 3: full forward speed to a quarter stick.
func _quarter() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(-1000, Heli.CRUISE, 500), Heli.MAX_SPEED)
	h.steer(Vector2(0.0, -0.25))
	var t := 0.0
	while h.speed() > 0.25 * Heli.MAX_SPEED + 1.5 and t < 10.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: full to a quarter stick: %.2f s" % t)
	if t > EASE_LIMIT:
		bad.append("full to a quarter stick took %.2f s (limit %.2f)" % [t, EASE_LIMIT])
	h.free()


## 5: already descending as the skids reach the roof, then staying down while moving.
func _sink_onto_low_roof() -> void:
	var h := _heli(true)
	await process_frame
	h.place(Vector3(120, LOW + 0.15, 100), -PI * 0.5, LOW + 0.15)
	h._launching = false
	h.vel = Vector3(8.0, 0, 0)
	h.vy = -11.0
	h.steer(Vector2(0.0, -0.25))
	h.climb = -1.0
	h._physics_process(DT)
	if h.surface != LOW or h.height_above > 0.001:
		bad.append("holding down did not set the skids on the low roof")
	else:
		var start_x := h.global_position.x
		var rise := 0.0
		for i in 180:
			h._physics_process(DT)
			rise = maxf(rise, h.height_above)
		if h.surface != LOW or h.global_position.x - start_x < 10.0 or rise > 0.05:
			bad.append("holding down while sliding over the roof: rose %.2f m after contact" % rise)
	h.free()


## Lift may slow a small stick input near a tower, but may never speed it up.
func _lift_speed() -> void:
	var h := _heli()
	var p := Vector3(190, Heli.CRUISE, 0)
	var want := Vector3.RIGHT * (Heli.LIFT_MOVING + Heli.LIFT_SLOWEST * Heli.MAX_SPEED) * 0.5
	h._lift_step(p, want, DT)
	var slowed := h._lift_slow(p, want, Heli.MAX_SPEED)
	if h.lift_y <= p.y or h._lift_hit == INF or slowed.length() > want.length() + 0.01:
		bad.append("lift near a tower: asked for %.2f m/s, got %.2f m/s" % [want.length(), slowed.length()])
	h.free()


func _shadow_heading() -> void:
	var h := _heli()
	for yaw in [0.0, PI * 0.5]:
		h.place(Vector3(0, Heli.CRUISE, 0), yaw, Heli.CRUISE)
		h._update_shadow(0.0, 0.0)
		var shadow := h._shadow.global_transform.basis
		if shadow.z.length() <= shadow.x.length() or not shadow.z.normalized().is_equal_approx(h.basis.z):
			bad.append("the shadow's long axis did not follow the nose at yaw %.0f" % rad_to_deg(yaw))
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


## 11: lifted over the tower, let go above its roof and linger (F, build 21: "if you linger in the
## helicopter it keeps wanting to land"): it hovers clear of the roof instead of settling onto it
## once the lift lets go; ▼ held still sets it down on the roof (a rescue), and it stays there
## when ▼ is let go.
func _linger_over_roof(sling: float) -> void:
	var h := _heli()
	await process_frame
	var top := Heli.MAX_SPEED * (1.0 - Heli.LOAD_SLOW * sling)
	await _cruise(h, Vector3(60, Heli.CRUISE, 0), top * 0.5)
	h.sling = sling
	h.steer(Vector2(0.0, -0.5))
	var t := 0.0
	while h.global_position.x < 200.0 and t < 20.0:
		h._physics_process(DT)
		t += DT
	h.steer(Vector2.ZERO)
	var low := INF
	t = 0.0
	while t < 8.0:
		h._physics_process(DT)
		t += DT
		if t > 1.0 and h.surface >= TOWER - 0.5:
			low = minf(low, h.height_above)
	var need := Heli.LIFT_CLEAR - 1.5 + (Heli.LIFT_ROPE if sling > 0.0 else 0.0)
	var tag := "lingering over the tower's roof (sling %.0f)" % sling
	print("check_heli_handling: %s: lowest %.1f m over it, still %s" % [tag, low, "landing" if h.landing else "hovering"])
	if low == INF:
		bad.append("%s: never stopped over the roof (x %.0f)" % [tag, h.global_position.x])
	elif low < need:
		bad.append("%s: sank to %.1f m over the roof on its own (keep %.1f)" % [tag, low, need])
	if sling == 0.0:
		t = 0.0
		h.climb = -1.0
		while t < 6.0 and h.height_above > 0.05:
			h._physics_process(DT)
			t += DT
		h.climb = 0.0
		var sat := h.height_above
		t = 0.0
		while t < 3.0:
			h._physics_process(DT)
			t += DT
		print("check_heli_handling: %s: ▼ set it %.2f m over the roof, %.2f m after letting go" % [tag, sat, h.height_above])
		if sat > 0.5 or h.height_above > 0.5:
			bad.append("%s: ▼ must still set it down on the roof and leave it there (%.2f, then %.2f m)" % [tag, sat, h.height_above])
	h.free()


## 7: from a hover south of the tower, fly forward into it.
func _push_into_wall() -> void:
	var h := _heli()
	await process_frame
	await _cruise(h, Vector3(215, Heli.CRUISE, 22), 0.0)
	h.rotation.y = 0.0
	h.steer(Vector2.UP)
	var t := 0.0
	while h.global_position.z > -30.0 and t < 20.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_handling: pushed into the tower from a hover: across in %.1f s" % t)
	if h.global_position.z > -30.0:
		bad.append("pushed into the tower from a hover: still stuck after %.0f s (z %.0f)" % [t, h.global_position.z])
	h.free()


## 8: drive Main's player input path and the same follow-camera path used in flight.
func _heading_steering() -> void:
	var game := Main.new()
	game.hud = Hud.new()
	var h := _heli()
	game.heli = h
	h.place(Vector3(0, Heli.CRUISE, 500), 0.0, Heli.CRUISE)
	game.cam_yaw = 0.0
	var heading := 0.0
	var turned := 0.0
	var continuous := true
	for i in 180:
		game._read_heli_input(true, false, false, false)
		h._physics_process(DT)
		var step := angle_difference(heading, h.rotation.y)
		continuous = continuous and step > 0.0
		turned += step
		heading = h.rotation.y
		game.cam_yaw = game.fcam.follow_heli(game.cam_yaw, rad_to_deg(heading), rad_to_deg(h.yaw_rate), DT)
	var held_error := absf(wrapf(rad_to_deg(heading) - game.cam_yaw, -180.0, 180.0))
	print("check_heli_handling: left 3 s: %.1f deg turned, camera %.1f deg off heading" % [rad_to_deg(turned), held_error])
	if not continuous or rad_to_deg(turned) <= 120.0 or held_error > 20.0:
		bad.append("holding left must keep turning past 120 degrees with the camera within 20 degrees")
	for i in 120:
		game._read_heli_input(false, false, false, false)
		h._physics_process(DT)
		game.cam_yaw = game.fcam.follow_heli(game.cam_yaw, rad_to_deg(h.rotation.y), rad_to_deg(h.yaw_rate), DT)
	var release_error := absf(wrapf(rad_to_deg(h.rotation.y) - game.cam_yaw, -180.0, 180.0))
	print("check_heli_handling: release 2 s: camera %.1f deg off heading" % release_error)
	if release_error > 2.0 or absf(angle_difference(heading, h.rotation.y)) > deg_to_rad(1.0):
		bad.append("on release the heading must hold and the camera must settle behind it")
	game.cam_yaw += 90.0  # Forward input must use heading even with the camera to one side.
	var forward := Vector3(-sin(heading), 0.0, -cos(heading))
	var start := h.global_position
	var heading_change := 0.0
	for i in 300:
		game._read_heli_input(false, false, true, false)
		h._physics_process(DT)
		heading_change = maxf(heading_change, absf(angle_difference(heading, h.rotation.y)))
	var travel := h.global_position - start
	print("check_heli_handling: up 5 s: %.1f m forward, %.2f deg heading change" % [travel.dot(forward), rad_to_deg(heading_change)])
	if rad_to_deg(heading_change) >= 2.0 or travel.dot(forward) < 100.0 or travel.cross(forward).length() > 0.1:
		bad.append("up alone must fly straight along the helicopter's heading")
	var initial_course := Vector2(h.vel.x, h.vel.z)
	Input.action_press("pad_up", 0.8)
	Input.action_press("pad_right", 0.8)
	for i in 120:
		game._read_heli_input(false, false, false, false)
		h._physics_process(DT)
	Input.action_release("pad_right")
	Input.action_release("pad_up")
	var course_turn := rad_to_deg(initial_course.angle_to(Vector2(h.vel.x, h.vel.z)))
	print("check_heli_handling: pad up-right 2 s: flight path turned %.1f deg right" % course_turn)
	if course_turn < 45.0:
		bad.append("gamepad right while flying forward must bend the flight path to the right")
	h.free()
	game.hud.free()
	game.free()


## 4: brake from full speed, then reverse. Read a small analogue input from rest.
func _reverse() -> void:
	var game := Main.new()
	game.hud = Hud.new()
	var h := _heli()
	game.heli = h
	h.place(Vector3(0, Heli.CRUISE, 500), 0.0, Heli.CRUISE)
	h.vel = Vector3.FORWARD * Heli.MAX_SPEED
	game._read_heli_input(false, false, false, true)
	h._physics_process(DT)
	if h.input_dir != Vector3.ZERO or -h.vel.z >= Heli.MAX_SPEED - 1.0:
		bad.append("full back stick at speed must brake before asking for reverse")
	for i in 300:
		h._physics_process(DT)
	var full_reverse := h.vel.z
	if full_reverse < 9.0 or full_reverse > 10.1:
		bad.append("full back stick must settle at 10 m/s in reverse")
	h.place(h.global_position, 0.0, Heli.CRUISE)
	var start_z := h.global_position.z
	game.hud.stick = Vector2(0.0, 0.3)
	game._read_heli_input(false, false, false, false)
	var peak := 0.0
	for i in 300:
		h._physics_process(DT)
		peak = maxf(peak, h.speed())
	var back := h.global_position.z - start_z
	print("check_heli_handling: reverse: full %.2f m/s, small stick %.2f m/s and %.2f m back" % [full_reverse, peak, back])
	if back <= 0.0 or peak >= 3.0:
		bad.append("a small back stick from rest must move backwards below 3 m/s")
	h.free()
	game.hud.free()
	game.free()


## 12: the two bodies.
func _bodies() -> void:
	var before := Heli.Models.rich_road
	var pieces := {}
	for rich: bool in [false, true]:
		Heli.Models.rich_road = rich
		var h := _heli()
		var parts := h._parts.find_children("*", "MeshInstance3D", true, false)
		pieces[rich] = parts.size()
		var low := INF
		var high := -INF
		var reach := 0.0
		var in_rope := 0
		for mi: MeshInstance3D in parts:
			var at := h.global_transform.affine_inverse() * mi.global_transform
			for i in mi.mesh.get_surface_count():
				for v: Vector3 in mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
					var p := at * v
					low = minf(low, p.y)
					high = maxf(high, p.y)
					reach = maxf(reach, Vector2(p.x, p.z + 0.2).length() if h._rotor.is_ancestor_of(mi) or mi == h._rotor else 0.0)
					# The rope leaves 0.2 m above the skids (ev_tow.gd).
					if p.y < 0.2 and Vector2(p.x, p.z).length() < 0.8:
						in_rope += 1
		print("check_heli_handling: %s body: %d pieces, %.2f to %.2f m, blades reach %.2f m" % ["rich" if rich else "plain", parts.size(), low, high, reach])
		if h.rich != rich:
			bad.append("the helicopter did not take the body of its quality")
		if absf(low) > 0.03 or in_rope > 0:
			bad.append("a body's skids must stand at height 0 with nothing where the rope hangs (lowest %.2f m, %d points)" % [low, in_rope])
		if absf(reach - Heli.HeliBody.BLADE_REACH) > 0.15:
			bad.append("the blades reach %.2f m, not %.2f" % [reach, Heli.HeliBody.BLADE_REACH])
		Heli.Models.rich_road = not rich
		h._physics_process(DT)
		if h.rich != rich:
			bad.append("the body changed in flight")
		h.place(Vector3(0, Heli.CRUISE, 0), 0.0, Heli.CRUISE)
		if h.rich == rich or h._rotor == null or not is_instance_valid(h._rotor):
			bad.append("a new quality did not show at the take-off")
		h.free()
	Heli.Models.rich_road = before
	# The fin holds the whole duct: an edge nearer the fan than its lip folds the fin's side over.
	var fin: Array = Heli.HeliBody.FIN
	var hub := Vector2(Heli.HeliBody.FAN_AT.z, Heli.HeliBody.FAN_AT.y)
	for i in fin.size():
		var a := Vector2(fin[i][0], fin[i][1])
		var b := Vector2(fin[(i + 1) % fin.size()][0], fin[(i + 1) % fin.size()][1])
		if Geometry2D.get_closest_point_to_segment(hub, a, b).distance_to(hub) < Heli.HeliBody.FAN_RADIUS + 0.1:
			bad.append("the fin's edge %d cuts into the tail fan's duct" % i)
	if pieces[true] > pieces[false]:
		bad.append("the rich body costs more draw calls (%d) than the boxes (%d)" % [pieces[true], pieces[false]])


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
	# Over the low roof with the wanted height 1 m under it (the ground dropped away): it may rest on
	# that roof, never climb LIFT_CLEAR over it (#1825 did, and flew over two landmarks' walls).
	h = _heli(true)
	h.auto_lift = false
	await process_frame
	h.place(Vector3(135, LOW, 100), 0.0, LOW - 1.0)
	var high := 0.0
	for f in 180:
		h._physics_process(DT)
		high = maxf(high, h.height_above)
	print("check_heli_handling: lift off over a roof above its height: at most %.1f m over it" % high)
	if high > Heli.STEP:
		bad.append("with auto_lift off it climbed %.1f m over a roof above its height" % high)
	h.free()
