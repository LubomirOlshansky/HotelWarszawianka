extends SceneTree
## ADR-0036: the street lamps' streaks on the wet streets at night (scripts/wet_streaks.gd, one
## MultiMesh fed by every loaded sector's "wet_lamps" meta). This check keeps its bookkeeping and its
## bounds right, with no map and no renderer (CI quick):
##   1. a sector added twice counts once, appears when it finishes loading and drops its lamps on exit;
##   2. the cap goes to lamps nearest the view's ground footprint, including from a helicopter;
##   3. the node is hidden on dry or slightly damp streets and in daylight;
##   4. the culling box holds every shown card's mirror point (where the shader moves it) at the
##      camera's pitch of 10, 30 and 90 degrees, for any yaw;
##   5. the shader keeps the land mask and mirror formula; rain changes the dash speed smoothly.
##   6. the streaks use the halo's tunnel test and receive the cut when it opens and closes.
## Prints `check_wet_streaks: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_wet_streaks.gd

const Main := preload("res://scripts/main.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Weather := preload("res://scripts/weather.gd")

var _fails: PackedStringArray = []


func _initialize() -> void:
	_run.call_deferred()


## After the first frame, so the nodes are inside the tree (global transforms, tree_exiting).
func _run() -> void:
	await process_frame
	var ws := WetStreaks.new()
	root.add_child(ws)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.size = 45.0
	root.add_child(cam)

	# A grid of lamps 10 m apart round the origin, heads 9 m up, in two sectors.
	var a := Node3D.new()
	var b := Node3D.new()
	a.set_meta(&"wet_lamps", _grid(-200.0, 0.0))
	b.set_meta(&"wet_lamps", _grid(0.0, 200.0))
	root.add_child(a)
	root.add_child(b)
	ws.add_sector(a)
	ws.add_sector(a)
	ws.add_sector(b)
	ws.set_cap(64)
	_look(cam, 30.0, 0.0)
	ws.update(cam, Vector3.ZERO, 0.1, 1.0)
	if ws.visible or not ws.feet.is_empty():
		_fail("slightly damp street: streaks were shown or rebuilt before the shader fades in")
	ws.update(cam, Vector3.ZERO, 1.0, 1.0)
	if not ws.visible:
		_fail("hidden on a wet night")
	if ws.shown != 64 or ws.feet.size() != 64:
		_fail("cap 64 not filled or passed: %d shown" % ws.shown)
	var far := 0.0
	for k in ws.shown:
		far = maxf(far, Vector2(ws.feet[k].x, ws.feet[k].z).length())
	if far > 60.0:
		_fail("not the nearest lamps: a card %.0f m from the focus" % far)

	# A sector added twice is once: dropping it once removes all its lamps.
	root.remove_child(a)
	ws.set_cap(1024)
	ws.update(cam, Vector3.ZERO, 1.0, 1.0)
	for k in ws.shown:
		if ws.feet[k].x < 0.0:
			_fail("a lamp of a sector that left the tree is still shown")
			break

	# Dry street, or day: no draw call.
	ws.update(cam, Vector3.ZERO, 0.0, 1.0)
	if ws.visible:
		_fail("shown on a dry street")
	ws.update(cam, Vector3.ZERO, 1.0, 0.0)
	if ws.visible:
		_fail("shown by day")

	# The culling box holds every mirror point at any pitch and yaw.
	root.add_child(a)
	ws.add_sector(a)
	ws.set_cap(1024)  # every lamp in reach, out to the box's edges
	for pitch in [10.0, 30.0, 90.0]:
		for yaw in [0.0, 45.0, 135.0, 180.0, 270.0]:
			_look(cam, pitch, yaw)
			ws.update(cam, Vector3(5.0, 0.0, -3.0), 1.0, 1.0)
			var box := ws.custom_aabb.grow(0.01)
			var f := -cam.global_transform.basis.z
			for k in ws.shown:
				var o := ws.feet[k]
				var m := Vector2(o.x, o.z) - Vector2(f.x, f.z) * o.w / maxf(-f.y, 0.08)
				if not box.has_point(Vector3(m.x, o.y, m.y)):
					_fail("pitch %d yaw %d: mirror point %s outside the culling box" % [pitch, yaw, m])
					break

	# Max (Mac and video shots, F 2026-12-10) keeps more streaks than any phone level, and the
	# node's buffer follows a cap above the 256 it starts with.
	var max_cap := int(Tiers.value(Tiers.EXPERIMENTAL, "streaks", 256))
	if max_cap <= int(Tiers.value(Tiers.ULTRA, "streaks", 256)):
		_fail("Max's streak cap %d is not above the phone levels'" % max_cap)
	ws.set_cap(max_cap)
	_look(cam, 30.0, 0.0)
	cam.size = 220.0
	ws.update(cam, Vector3.ZERO, 1.0, 1.0)
	if ws.shown <= 256 or ws.shown > max_cap:
		_fail("at the widest zoom with Max's cap %d, %d cards shown" % [max_cap, ws.shown])
	cam.size = 45.0

	var sh := FileAccess.get_file_as_string("res://shaders/wet_streaks.gdshader")
	if not sh.contains("step(surf.a, 0.0) * step(surf.r, 0.0)"):
		_fail("wet_streaks.gdshader: the land mask (no streak on water or a deck) is gone")
	if not sh.contains("f.xz * info.a / max(-f.y, 0.08)"):
		_fail("wet_streaks.gdshader: the mirror formula differs from the culling box's")
	if not sh.contains("smoothstep(wet_onset, 0.7, wetness)"):
		_fail("wet_streaks.gdshader: the wetness fade must use the draw gate's onset")
	if not sh.contains('#include "res://shaders/tunnel_cut.gdshaderinc"') \
			or not sh.contains("tunnel_hide(world - base, lamp)") \
			or not is_equal_approx(ws._buf[7], 9.0):
		_fail("wet streaks must use the shared tunnel cut at the lamp head")
	# The dashes ride on the streak (its varying), never on world positions: the card slides with the
	# camera, so a ground-fixed pattern pops in and out from frame to frame (2026-12-10 flicker).
	var frag := sh.substr(sh.find("void fragment()"))
	var dash_line := ""
	for line in frag.split("\n"):
		if line.contains("float dash"):
			dash_line = line
	if dash_line == "" or not dash_line.contains("streak.") or dash_line.contains("wpos"):
		_fail("wet_streaks.gdshader: the dash noise must read the streak's own coordinates, not wpos")
	if not dash_line.contains("wet_streak_phase") or dash_line.contains("TIME"):
		_fail("wet_streaks.gdshader: dash noise must use an accumulated phase to stay continuous")

	ws.free()
	a.free()
	b.free()
	_check_sector_loading(cam)
	_check_elevated_camera(cam)
	_check_shallow_street(cam)
	_check_rain_phase()
	_check_tunnel_cut(cam)
	cam.free()
	if _fails.is_empty():
		print("check_wet_streaks: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_wet_streaks: FAIL ", f)
		quit(1)


## Run the game's cut update on a stand-in tunnel to exercise the actual material wiring.
func _check_tunnel_cut(cam: Camera3D) -> void:
	var game := Main.new()
	var map := TunnelMap.new()
	game.map = map
	game.cam = cam
	game.building_mat = ShaderMaterial.new()
	var mat := game.wet_streaks.material_override as ShaderMaterial
	var pos := Vector3(3.0, -7.0, 12.0)
	if not game._update_tunnel_cut(pos):
		_fail("the test tunnel did not open its cut")
	var cut: Variant = mat.get_shader_parameter("tunnel_cut")
	if cut is not Vector4 or cut.x != pos.x or cut.y != pos.z or cut.z <= 0.0 or cut.w != pos.y \
			or mat.get_shader_parameter("tunnel_view") != -cam.global_transform.basis.z \
			or mat.get_shader_parameter("tunnel_seg") != map.chords[0] \
			or mat.get_shader_parameter("tunnel_reach") != map.chords[1]:
		_fail("the tunnel cut's open uniforms did not reach the streak material")
	map.chords.clear()
	if game._update_tunnel_cut(pos) or mat.get_shader_parameter("tunnel_cut") != Vector4(0.0, 0.0, 0.0, -10000.0):
		_fail("the streak material kept the cut after the tunnel closed")
	game.free()
	map.free()


class TunnelMap extends Node3D:
	var flat_material := ShaderMaterial.new()
	var cut_materials: Array[ShaderMaterial] = []
	var chords: Array = [
		PackedVector4Array([Vector4(0.0, 0.0, 0.0, 25.0)]),
		PackedVector2Array([Vector2(5.0, 5.0)]),
		-7.0,
	]

	func tunnel_cut_chords(_x: float, _z: float, _y: float, _reach: float, _count: int) -> Array:
		return chords


## The streamer registers a hidden sector, then announces it again after showing it.
func _check_sector_loading(cam: Camera3D) -> void:
	var ws := WetStreaks.new()
	var sector := Node3D.new()
	sector.set_meta(&"wet_lamps", PackedFloat32Array([0.0, 9.0, 0.0, 0.0, 1.0, 0.85, 0.6]))
	sector.hide()
	root.add_child(sector)
	root.add_child(ws)
	ws.add_sector(sector)
	ws.update(cam, Vector3.ZERO, 1.0, 1.0)
	if not ws.feet.is_empty():
		_fail("a sector's lamps were selected while it was still hidden")
	sector.show()
	ws.add_sector(sector)
	ws.update(cam, Vector3.ZERO, 1.0, 1.0)
	if ws.feet.size() != 1:
		_fail("the sector finished loading but its streaks are missing with the same camera")
	ws.free()
	sector.free()


## At 220 m the helicopter aims 10% of its height down, putting the ground centre 343 m ahead.
func _check_elevated_camera(cam: Camera3D) -> void:
	var ws := WetStreaks.new()
	var sector := Node3D.new()
	sector.set_meta(&"wet_lamps", PackedFloat32Array([
		0.0, 9.0, 0.0, 0.0, 1.0, 0.85, 0.6,
		0.0, 9.0, -343.0, 0.0, 1.0, 0.85, 0.6,
		0.0, 9.0, -520.0, 0.0, 1.0, 0.85, 0.6,
	]))
	root.add_child(sector)
	root.add_child(ws)
	ws.add_sector(sector)
	ws.set_cap(1)
	_look(cam, 30.0, 0.0)
	cam.size = 220.0
	var focus := Vector3(0.0, 198.0, 0.0)
	cam.position = focus + cam.basis.z * 352.0
	ws.update(cam, focus, 1.0, 1.0)
	if ws.feet.size() != 1 or ws.feet[0].z != -343.0:
		_fail("elevated camera: the cap missed the lamp at the centre of the ground view")
	elif not ws.custom_aabb.has_point(Vector3(ws.feet[0].x, ws.feet[0].y, ws.feet[0].z)):
		_fail("elevated camera: culling box misses the selected lamp at street level")
	focus.y = 300.0
	cam.position = focus + cam.basis.z * 352.0
	ws.update(cam, focus, 1.0, 1.0)
	if ws.feet.size() != 1 or ws.feet[0].z != -520.0:
		_fail("elevated camera: climbing without changing zoom left the ground selection stale")
	# A near-flat pitch: the ground point (and the culling box round it) stays within GROUND_AHEAD.
	_look(cam, 0.1, 0.0)
	focus = Vector3(0.0, 2.0, 0.0)
	cam.position = focus + cam.basis.z * 352.0
	ws.update(cam, focus, 1.0, 1.0)
	var mid := ws.custom_aabb.get_center()
	if Vector2(mid.x - focus.x, mid.z - focus.z).length() > WetStreaks.GROUND_AHEAD + 1.0:
		_fail("flat pitch: the selection centre went %.0f m ahead of the focus" % Vector2(mid.x, mid.z).length())
	ws.free()
	sector.free()


## Promo Mode's 5° view spans 344 m each way at street level. The last lamp's foot is
## past the top edge, but its 9 m head puts the reflection 103 m nearer the camera.
func _check_shallow_street(cam: Camera3D) -> void:
	var ws := WetStreaks.new()
	var sector := Node3D.new()
	sector.set_meta(&"wet_lamps", PackedFloat32Array([
		0.0, 29.0, 0.0, 20.0, 1.0, 0.85, 0.6,
		0.0, 29.0, -300.0, 20.0, 1.0, 0.85, 0.6,
		0.0, 29.0, -435.0, 20.0, 1.0, 0.85, 0.6,
	]))
	root.add_child(sector)
	root.add_child(ws)
	ws.add_sector(sector)
	ws.set_cap(4)
	cam.size = 60.0
	var focus := Vector3(0.0, 20.0, 0.0)
	# A small tilt change can extend the footprint by over 100 m without tripping TURN.
	_look(cam, 7.0, 0.0)
	cam.position = focus + cam.basis.z * 500.0
	ws.update(cam, focus, 1.0, 1.0)
	_look(cam, 5.0, 0.0)
	cam.position = focus + cam.basis.z * 500.0
	ws.update(cam, focus, 1.0, 1.0)
	if ws.feet.size() != 3:
		_fail("shallow street: only %d of 3 in-frame reflections selected" % ws.feet.size())
	for o in ws.feet:
		if not ws.custom_aabb.has_point(Vector3(o.x, o.y, o.z + o.w / tan(deg_to_rad(5.0)))):
			_fail("shallow street: reflected card outside culling box")
	ws.set_cap(1)
	ws.update(cam, focus, 1.0, 1.0)
	if ws.feet.is_empty() or ws.feet[0].z != 0.0:
		_fail("shallow street: cap measured from sea level instead of the street")
	ws.free()
	sector.free()


## After a long rain, publishing another rain amount changes the rate on the next frame.
func _check_rain_phase() -> void:
	var weather := Weather.new()
	weather.set_state(Weather.RAIN, true)
	weather._process(1200.0)
	var phase := weather._streak_phase
	if not is_equal_approx(phase, 0.3 * 1200.0):
		_fail("steady rain did not advance the dash phase at its usual rate")
	weather._wet_held = true
	weather.amount = 0.99
	weather.refresh()
	if not is_equal_approx(weather._streak_phase, phase):
		_fail("the dash phase jumped as rain changed without any elapsed time")
	weather._process(1.0)
	if not is_equal_approx(weather._streak_phase - phase, 0.3 * 0.99):
		_fail("the dash phase did not advance at the new rain rate")
	weather.free()


## Lamp records 10 m apart in x from x0 to x1 and z -100..100: head 9 m up, ground 0, warm white.
func _grid(x0: float, x1: float) -> PackedFloat32Array:
	var rec := PackedFloat32Array()
	var x := x0 + 5.0
	while x < x1:
		for zi in 21:
			rec.append_array([x, 9.0, -100.0 + zi * 10.0, 0.0, 1.0, 0.85, 0.6])
		x += 10.0
	return rec


func _look(cam: Camera3D, pitch: float, yaw: float) -> void:
	cam.rotation_degrees = Vector3(-pitch, yaw, 0.0)
	cam.position = Vector3.ZERO


func _fail(msg: String) -> void:
	_fails.append(msg)
