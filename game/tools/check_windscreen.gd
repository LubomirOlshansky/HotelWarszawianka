extends SceneTree
## Exercise the case the renderer cannot replay for us: every point's latest
## rubber contact must agree with a sampled history, even after a cadence change.

const Windscreen := preload("res://scripts/windscreen.gd")
const EyeView := preload("res://scripts/eye_view.gd")
const Cabin := preload("res://scripts/cabin.gd")
const Car := preload("res://scripts/car.gd")
const Main := preload("res://scripts/main.gd")
const Weather := preload("res://scripts/weather.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Access := preload("res://scripts/access.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

const NEVER := -1000000.0
const SAMPLE_STEP := 0.0008
const FRAME := 1.0 / 37.0
var _failures := 0
var _comparisons := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_shader_contract()
	_cadence()
	for id: String in Cabin.Models.PLAYER_BODIES:
		_expect(Windscreen.FITS.has(id), id + ": every player cabin has a pane")
		if not Windscreen.FITS.has(id):
			continue
		var cabin := Cabin.new()
		cabin.fit(id, Color.RED, Color.WHITE, true, true)
		var pane := Windscreen.new()
		pane.fit(cabin, id)
		cabin.add_child(pane)
		_geometry(cabin, pane, id)
		cabin.fit(id, Color.RED, Color.WHITE, true, false)
		_geometry(cabin, pane, id + " Low")
		_history(id, pane)
		cabin.free()
	await _camera()
	if _failures == 0:
		print("check_windscreen: OK (%d cabins, %d sampled contacts, tiers and camera lifecycle)" % [Cabin.Models.PLAYER_BODIES.size(), _comparisons])
	quit(int(_failures > 0))


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		if _failures <= 30:
			print("check_windscreen: FAIL · " + message)


## Hold the expressions of the shader twin in place. The same model-space
## pivots, radii, angles, widths and times come from the live pane uniforms.
func _shader_contract() -> void:
	var code := (load(Windscreen.FULL) as Shader).code
	for expression: String in [
		"acos(1.0 - 2.0 * clamp(x, 0.0, 1.0)) / PI",
		"mod(atan(d.y, d.x + 0.000001) - middle + PI, TAU) - PI + middle",
		"x = (phi - angles.x) / span",
		"band = asin(min(1.0, width / max(r, 0.000001)))",
		"h = band / abs(span)",
		"a = inverse_stroke(x - h)", "b = inverse_stroke(x + h)",
		"enter = stroke.x + stroke.y * a",
		"stroke.z - stroke.w * a, step(0.001, stroke.w)",
		"min(rain.x, stroke.x + stroke.y * b), step(enter, rain.x)",
		"radial = min(r - blade.z, blade.w - r)",
		"step(0.0, radial) * step(x - h, 1.0) * step(0.0, x + h)",
		"across = (band - abs(phi - angles.z)) * r",
		"max(first.x, second.x)", "smoothstep(0.04, rewet, max(0.0, rain.y - last))",
		"POSITION.z -= PROJECTION_MATRIX[3].z * depth_setback",
	]:
		_expect(code.contains(expression), "shader twin changed: " + expression)
	_expect(code.contains("depth_draw_never") and not code.contains("depth_test_disabled"),
			"the pane receives opaque depth without writing depth")
	_expect(code.count("textureLod(scene_colour,") == 1 and not code.contains("hint_depth_texture"),
			"the full glass reads the screen once and never the depth (three reads cost 0.36 ms on the A56)")


func _last(p: Vector2, blade: Vector4, angles: Vector3, time: float, stroke: Vector4, width: float) -> float:
	var d := p - Vector2(blade.x, blade.y)
	var r := d.length()
	var middle := (angles.x + angles.y) * 0.5
	var phi := fposmod(atan2(d.y, d.x + 0.000001) - middle + PI, TAU) - PI + middle
	var span := angles.y - angles.x
	var x := (phi - angles.x) / span
	var h := asin(minf(1.0, width / maxf(r, 0.000001))) / absf(span)
	if r < blade.z or r > blade.w or x - h > 1.0 or x + h < 0.0:
		return NEVER
	var a := acos(1.0 - 2.0 * clampf(x - h, 0.0, 1.0)) / PI
	var b := acos(1.0 - 2.0 * clampf(x + h, 0.0, 1.0)) / PI
	if time >= stroke.x + stroke.y * a:
		return minf(time, stroke.x + stroke.y * b)
	return stroke.z - stroke.w * a if stroke.w >= 0.001 else NEVER


## Replay the rubber by its forward angle, with no inverse or stored half-stroke
## shortcut. The cross product is the distance to the radial blade centreline.
func _record_hits(points: PackedVector2Array, hits: PackedFloat64Array, blades: Array[Vector4],
		angles: Array[Vector2], time: float, half: Vector4, width: float) -> void:
	var u := clampf((time - half.x) / half.y, 0.0, 1.0)
	var fraction := (1.0 - cos(PI * u)) * 0.5
	if half.z > 0.0:
		fraction = 1.0 - fraction
	for i in 2:
		var blade := blades[i]
		var heading := Vector2.from_angle(lerpf(angles[i].x, angles[i].y, fraction))
		var pivot := Vector2(blade.x - 0.000001, blade.y)
		for k in points.size():
			var d := points[k] - pivot
			var radius := points[k].distance_to(Vector2(blade.x, blade.y))
			if radius >= blade.z and radius <= blade.w and d.dot(heading) >= 0.0 and absf(d.cross(heading)) <= width:
				hits[k] = time


func _history(id: String, pane: Windscreen) -> void:
	var points := PackedVector2Array()
	for i in 2:
		var blade := pane._rubber[i]
		var range_rad := pane._sweeps[i]
		for r: float in [blade.z - 0.005, blade.z + 0.004, 0.24, blade.w - 0.003, blade.w + 0.005]:
			for fraction: float in [-0.025, 0.0, 0.18, 0.40, 0.67, 0.9, 1.0, 1.025]:
				points.append(Vector2(blade.x, blade.y) + Vector2.from_angle(lerpf(range_rad.x, range_rad.y, fraction)) * r)
	var hits := PackedFloat64Array()
	hits.resize(points.size())
	hits.fill(NEVER)
	# Long drizzle rest, unrestricted rain, interrupted final cycle, then dry.
	var replay_from := 0.0
	var half := Vector4(0.0, 0.0, 0.0, 0.0)
	for section: Vector2 in [Vector2(0.18, 4.0), Vector2(0.9, 1.1), Vector2(0.0, 0.7), Vector2(0.63, 2.0), Vector2(0.0, 2.4)]:
		for i in roundi(section.y / FRAME):
			pane.drive(FRAME, section.x, 13.5, "noblades")
			var material := pane.material_override as ShaderMaterial
			if not pane.visible:
				continue
			var rain: Vector4 = material.get_shader_parameter("rain")
			var stroke: Vector4 = material.get_shader_parameter("stroke")
			var one: Vector3 = material.get_shader_parameter("angles_one")
			var two: Vector3 = material.get_shader_parameter("angles_two")
			var width: float = material.get_shader_parameter("rubber_width")
			if half.y > 0.0 and stroke.x != half.x:
				_replay(points, hits, pane, half, width, replay_from, stroke.x)
				replay_from = stroke.x
			half = Vector4(stroke.x, stroke.y, float(one.x > one.y), 0.0)
			_replay(points, hits, pane, half, width, replay_from, rain.x)
			replay_from = rain.x
			for k in points.size():
				var last := maxf(_last(points[k], pane._rubber[0], one, rain.x, stroke, width),
						_last(points[k], pane._rubber[1], two, rain.x, stroke, width))
				_comparisons += 1
				if absf(last - hits[k]) > SAMPLE_STEP + 0.00005:
					_expect(false, "%s: contact at %s at %.4f s, shader %.5f, replay %.5f" % [id, points[k], rain.x, last, hits[k]])
	_expect(not pane.visible, id + ": residual film and parked rubber hide when dry")
	_expect(not bool((pane.material_override as ShaderMaterial).get_shader_parameter("draw_blades")),
			id + ": the replay cleaned with noblades")
	pane.drive(FRAME, 0.0, 0.0, "debug")
	_expect(pane.visible and (pane.material_override as ShaderMaterial).get_shader_parameter("debug_pane"),
			id + ": debug shows the fitted opening even before rain")


func _replay(points: PackedVector2Array, hits: PackedFloat64Array, pane: Windscreen, half: Vector4,
		width: float, from: float, to: float) -> void:
	# Parking retains the return's exit times until the next outbound stroke.
	to = minf(to, half.x + half.y)
	if from > to:
		return
	var count := maxi(1, ceili((to - from) / SAMPLE_STEP))
	for i in count + 1:
		_record_hits(points, hits, pane._rubber, pane._sweeps, lerpf(from, to, float(i) / count), half, width)


func _cadence() -> void:
	var state := Windscreen.Stroke.new()
	state.advance(FRAME, 0.15)
	var first := state.duration
	_expect(state.travel() == 0.0, "a wet entry starts parked")
	state.advance(0.2, 0.98)
	_expect(state.duration == first, "a change of rain cannot change the active half's duration")
	for i in 100:
		if state.phase != Windscreen.Stroke.OUT:
			break
		state.advance(FRAME, 0.15)
	_expect(state.returning and state.previous_duration == first and is_equal_approx(state.duration, lerpf(0.65, 0.34, 0.15)),
			"the return starts at the outbound endpoint and takes the new cadence")
	for i in 100:
		if state.phase != Windscreen.Stroke.BACK:
			break
		state.advance(FRAME, 0.15)
	var return_at := state.start + state.duration
	var return_length := state.duration
	for i in 60:
		state.advance(FRAME, 0.15)
	_expect(state.phase == Windscreen.Stroke.REST and state.previous_duration == first and state.travel() == 1.0,
			"drizzle rests at park and retains the return record")
	for i in 150:
		if state.phase != Windscreen.Stroke.REST:
			break
		state.advance(FRAME, 0.15)
	_expect(is_equal_approx(state.start, return_at + 4.0 * pow(0.85, 3.0)),
			"the drizzle gap starts on the exact return endpoint")
	_expect(state.previous_duration == return_length and state.previous_end == return_at, "the next stroke remembers the last return")
	state.advance(0.14, 0.15)
	var stopped := state.time
	state.advance(FRAME, 0.0)
	_expect(state.last_pending and state.stopped == stopped, "rain stopping mid-stroke queues one full final cycle")
	for i in 100:
		if not state.last_pending:
			break
		state.advance(FRAME, 0.0)
	var final_at := state.start
	_expect(state.phase == Windscreen.Stroke.OUT and state.returning == false and final_at > stopped,
			"the interrupted cycle returns before the final outward stroke")
	for i in 100:
		if state.phase == Windscreen.Stroke.PARKED:
			break
		state.advance(FRAME, 0.0)
	_expect(is_equal_approx(state.parked_at, final_at + 2.0 * state.duration) and state.travel() == 1.0,
			"the final cycle completes both halves and then parks")
	for i in 50:
		state.advance(FRAME, 0.0)
	_expect(state.film() == 0.0, "the unwiped film fades after the final park")
	state.advance(FRAME, 1.0)
	state.advance(FRAME, 0.0)
	state.advance(FRAME, 1.0)
	_expect(not state.last_pending and state.stopped < 0.0, "rain returning cancels a queued stop")
	for i in 99:
		state.advance(FRAME, 1.0)
		_expect(state.phase in [Windscreen.Stroke.OUT, Windscreen.Stroke.BACK], "a downpour has no parked gap")


## Test the fitted triangles against the cabin's real glass corners and header,
## then sample both radial envelopes including room for two internal pixels.
func _geometry(cabin: Cabin, pane: Windscreen, id: String) -> void:
	var arrays := pane.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var low := cabin.glass_low
	var high := cabin.glass_high
	var slope := Vector3(0.0, high.y - low.y, high.z - low.z)
	var plane := Plane(Vector3.RIGHT.cross(slope).normalized(), Vector3(0.0, low.y, low.z))
	_expect(pane.mesh.get_surface_count() == 1 and pane.material_override.render_priority == 3,
			id + ": one glass draw at priority three")
	for i in vertices.size():
		var p := vertices[i]
		var t := uv[i].y / slope.length()
		_expect(absf(plane.distance_to(p)) < 0.00001 and absf(uv[i].x - p.x) < 0.00001
				and absf(uv[i].y - Vector2(p.y - low.y, p.z - low.z).length()) < 0.00001,
				id + ": pane triangles keep metre coordinates on the glass plane")
		_expect(t > 0.0 and t < 1.0 and absf(p.x) < lerpf(low.x, high.x, t), id + ": the pane fits inside the frame")
		_under_header(cabin, p, id)
	for i in 2:
		var blade := pane._rubber[i]
		var sweep := pane._sweeps[i]
		for step in 97:
			var theta := lerpf(sweep.x, sweep.y, step / 96.0)
			for r: float in [blade.z - 0.004, (blade.z + blade.w) * 0.5, blade.w + 0.004]:
				var band := asin((Windscreen.HALF_WIDTH + 0.004) / r)
				for a: float in [theta - band, theta, theta + band]:
					var p := Vector2(blade.x, blade.y) + Vector2.from_angle(a) * r
					_expect(_in_pane(p, uv), "%s: blade %d sweep leaves the glass at %s" % [id, i + 1, p])
	var depth_setback: float = (pane.material_override as ShaderMaterial).get_shader_parameter("depth_setback")
	var head_pose := cabin._head.basis
	for i in 17:
		var tilt := Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * (i - 1) / 16.0) * Cabin.TRAVEL
		cabin._head.basis = Basis.from_euler(Vector3(deg_to_rad(tilt.x), 0.0, deg_to_rad(tilt.y))) * head_pose
		_expect(_in_front(cabin.eye, cabin._head, plane, pane, uv, depth_setback),
				"%s: boar crosses the wet opening at tilt %s" % [id, tilt])
	cabin._head.basis = head_pose
	for part: MeshInstance3D in [cabin._wheel, cabin._needle]:
		_expect(_in_front(cabin.eye, part, plane, pane, uv, depth_setback), id + ": wheel or hand crosses the wet opening")
	_shell_in_front(cabin, plane, cabin.gauge_face.get_center(), id + ": dash")
	# The roadster's mirror stands above its screen, where there is no pane.
	if cabin.mirror.y < cabin.glass_high.y:
		_shell_in_front(cabin, plane, cabin.mirror, id + ": mirror")
	else:
		_expect(id.begins_with("mjata"), id + ": the mirror is above the windscreen")
	var shelf: Variant = plane.intersects_segment(cabin.glass_shelf[0], cabin.glass_shelf[1])
	if shelf is Vector3:
		_expect(not _in_pane(Vector2(shelf.x, (shelf - pane.foot).dot(pane.up)), uv), id + ": dash/glass crossing is trimmed out")


func _under_header(cabin: Cabin, p: Vector3, id: String) -> void:
	var stations := cabin.glass_opening
	if stations.is_empty():
		return
	var ray := p - cabin.eye
	var h := cabin.eye + ray * ((stations[0].z - cabin.eye.z) / ray.z)
	for i in range(1, stations.size()):
		var a := stations[i - 1]
		var b := stations[i]
		# At the two outboard seams the header stops. The adjacent section
		# shares the seam itself, which covers zero screen area.
		if h.x >= a.x and h.x <= b.x and h.x > stations[0].x + 0.00001 and h.x < stations[-1].x - 0.00001:
			_expect(h.y < lerpf(a.y, b.y, inverse_lerp(a.x, b.x, h.x)) - 0.001,
					"%s: water at %s crosses the projected header" % [id, h])


func _in_pane(p: Vector2, triangles: PackedVector2Array) -> bool:
	for i in range(0, triangles.size(), 3):
		if Geometry2D.point_is_inside_triangle(p, triangles[i], triangles[i + 1], triangles[i + 2]):
			return true
	return false


func _in_front(eye: Vector3, part: MeshInstance3D, glass: Plane, pane: Windscreen,
		uv: PackedVector2Array, depth_setback: float) -> bool:
	var faces := part.mesh.get_faces()
	var to_local := part.transform.affine_inverse()
	var local_eye := to_local * eye
	for p in faces:
		var end := part.transform * p
		# The shader keeps XY fixed and scales only the eye distance of the
		# depth test. Pull this opaque point towards the eye to test that ray.
		var hit: Variant = glass.intersects_segment(eye, end.lerp(eye, depth_setback))
		if hit is Vector3 and _in_pane(Vector2(hit.x, (hit - pane.foot).dot(pane.up)), uv):
			var tested_depth: Vector3 = eye + (hit - eye) / (1.0 - depth_setback)
			if not _mesh_hit(faces, local_eye, to_local * tested_depth):
				return false
	return true

func _mesh_hit(faces: PackedVector3Array, from: Vector3, to: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(from, to, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


func _shell_in_front(cabin: Cabin, glass: Plane, target: Vector3, label: String) -> void:
	var faces := cabin._shell.mesh.get_faces()
	var beyond := target + (target - cabin.eye).normalized() * 0.005
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(cabin.eye, beyond, faces[i], faces[i + 1], faces[i + 2])
		if hit is Vector3 and glass.distance_to(hit) > 0.0:
			return
	_expect(false, label + " has no opaque cabin face before the glass")


## Call the same final camera handoff as Main. A release followed by placement
## in one frame does not count as a real exit.
func _camera() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1280, 720)
	root.add_child(view)
	var cam := Camera3D.new()
	var sun := DirectionalLight3D.new()
	var car := Car.new()
	for node: Node in [cam, sun, car]:
		view.add_child(node)
	car.set_physics_process(false)
	car.set_model("bolonez")
	var eyes := EyeView.new()
	var motion: Array[Vector3] = []
	eyes.wiper_motion.connect(func(duration: float, elapsed: float, knock: bool) -> void:
		motion.append(Vector3(duration, elapsed, float(knock))))
	var weather := Weather.new()
	weather.amount = 0.65
	var post := ShaderMaterial.new()
	post.shader = preload("res://shaders/post.gdshader")
	LoadYield.warm_view = view
	await eyes.prepare_cabin(cam, car, null)
	LoadYield.warm_view = null
	var pane := eyes._pane
	_expect(pane.warmed and not pane.visible and not eyes._cabin.visible and view.get_camera_3d() == cam,
			"the covered preview readies both variants and hands back a dry picture")
	_expect(motion.is_empty(), "warming the pane is silent")
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(pane.visible and pane._stroke.travel() == 0.0, "first rain in Inside starts parked")
	_expect(motion.size() == 1 and motion[0].is_equal_approx(Vector3(pane._stroke.duration, 0.0, 0.0)),
			"starting rain relays the first half's duration without a knock")
	_frame(eyes, cam, sun, car, post, weather, 0.16)
	var live_time := pane._stroke.time
	var live_angle: Vector3 = (pane.material_override as ShaderMaterial).get_shader_parameter("angles_one")
	_expect(live_time > 0.0 and live_angle.z > live_angle.x, "steady Inside updates water before the cached-shell return")
	_frame(eyes, cam, sun, car, post, weather, 0.28)
	_expect(pane._stroke.time == live_time and (pane.material_override as ShaderMaterial).get_shader_parameter("angles_one") == live_angle,
			"a hitch over 0.25 s does not jump the blade")
	paused = true
	_frame(eyes, cam, sun, car, post, weather, 0.18)
	_expect(pane._stroke.time == live_time, "paused game time does not move wet glass")
	paused = false
	var live_material := pane.material_override
	eyes._draw_cabin(cam, car, false)
	_expect(eyes._preview != null and not pane.visible, "a later garage preview hides existing water")
	await process_frame
	await process_frame
	_expect(pane._stroke.time == live_time and pane.material_override == live_material and pane.visible,
			"a covered preview preserves the current stroke when Inside resumes")
	_expect(motion.size() == 1, "hitches, pause and covered previews emit no extra rubs")
	_tiers(eyes, cam, sun, car, post, weather)
	_frame(eyes, cam, sun, car, post, weather, 0.18)
	var back := Vector3(pane._stroke.duration, pane._stroke.time - pane._stroke.start, 1.0)
	_expect(motion.size() == 2 and motion.back().is_equal_approx(back) and pane._stroke.returning,
			"the turn relays a new rub and a knock at the return endpoint")
	eyes.release(cam, sun, true)
	eyes.finish_frame(post, weather)
	_expect(not pane.visible and pane._stroke.time == 0.0, "leaving Inside hides and resets the glass")
	_expect(motion.size() == 3 and motion.back() == Vector3.ZERO, "leaving Inside stops the wipers without a knock")
	_frame(eyes, cam, sun, car, post, weather, 0.20, FollowCamera.VIEW_HIGH)
	_expect(not pane.visible and pane._stroke.strength == 0.0, "Behind does no windscreen work")
	_expect(motion.size() == 3, "Behind stays silent after the handoff")
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(pane.visible and pane._stroke.previous_duration == 0.0 and pane._stroke.travel() == 0.0, "returning Inside starts a fresh parked stroke")
	weather.season = Weather.SEASON_WINTER
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(not pane.visible and pane._stroke.strength == 0.0, "switching to falling snow removes liquid rain immediately")
	car.set_model("ogorek")
	weather.season = Weather.SEASON_SUMMER
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(eyes._pane == null, "unsupported cabins have no pane")
	eyes.glass_mode = "off"
	car.set_model("mjata")
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(eyes._pane == null, "the off flag skips the pane for a supported cabin too")
	weather.free()
	view.free()


func _frame(eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car, post: ShaderMaterial,
		weather: Weather, dt: float, mode := FollowCamera.VIEW_CABIN) -> void:
	eyes.release(cam, sun, true)
	eyes.place(cam, sun, car, mode, 0.0, Tiers.level, dt)
	eyes.finish_frame(post, weather)


func _tiers(eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car, post: ShaderMaterial, weather: Weather) -> void:
	var saved := Tiers.level
	var saved_blocks := Tiers.blocks
	var calm := Access.calm
	var pane := eyes._pane
	Tiers.level = Tiers.LOW
	Tiers.blocks = false
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(pane.material_override == pane._simple and not pane._simple.get_shader_parameter("blocks"), "Low uses one painted layer")
	Tiers.blocks = true
	_frame(eyes, cam, sun, car, post, weather, FRAME)
	_expect(pane.material_override == pane._simple and pane._simple.get_shader_parameter("blocks"), "Blocks explicitly uses sparse beads")
	Tiers.level = Tiers.MEDIUM
	Tiers.blocks = false
	Access.calm = true
	car.forward_speed = 40.0
	var before := pane._stroke.time
	_frame(eyes, cam, sun, car, post, weather, 0.19)
	var motion: Vector4 = pane._full.get_shader_parameter("motion")
	_expect(pane.material_override == pane._full and float(pane._full.get_shader_parameter("stretch")) == 0.0
			and motion.w < 0.0 and motion.w > Windscreen.FLOW_Y.x and pane._stroke.time > before,
			"Medium switches to full, Calm slows the runs and the wipers keep going")
	Tiers.level = saved
	Tiers.blocks = saved_blocks
	Access.calm = calm
	var game := Main.new()
	game.flags.m = game
	game.flags.parse_with(PackedStringArray(["--glass=off", "--glass=debug", "--glass=unknown"]))
	_expect(game.flags.glass == "debug", "the last valid diagnostic mode wins")
	game.free()
