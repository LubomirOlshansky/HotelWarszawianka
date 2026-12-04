extends SceneTree
## The see-through gate (follow_camera.gd `covered` and `gate_step`, F 2026-12-03): the occlusion
## ghost round the car opens only while a roof stands between the camera and the vehicle. F's
## screenshot: the car in the open street west of Filharmonia Narodowa, plainly seen, drove inside a
## big round screen-door of half-drawn roofs, because the ghost opened whenever a roof on the
## camera's side was near the car on screen. Cases on a fake roof grid (4 m cells, as
## map_builder.gd's), the camera at the game's 30 degrees: an open street, a block in front, a block
## behind, a block beside the street, the opening's timing, and main.gd's wiring.
##   godot --headless --path game --script res://tools/check_ghost_gate.gd

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Fakes := preload("res://tools/fakes.gd")


## A roof grid: blocks as [Rect2 on x, z, roof height]; NO_ROOF (-1000) elsewhere.
class Roofs extends Fakes.FlatMap:
	var blocks: Array = []

	func roof_height(x: float, z: float) -> float:
		var i := floori(x / 4.0)
		var j := floori(z / 4.0)
		var top := roof_level
		for b: Array in blocks:
			var r: Rect2 = b[0]
			# a cell counts when the block touches it (the grid keeps each cell's highest roof)
			if Rect2(i * 4.0, j * 4.0, 4.0, 4.0).intersects(r):
				top = maxf(top, float(b[1]))
		return top


var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("check_ghost_gate: FAIL · %s" % what)


func _init() -> void:
	# The camera looks north (-z) from the south, 30 degrees down: back to it is +z and up.
	var pitch := deg_to_rad(30.0)
	var back := Vector3(0.0, sin(pitch), cos(pitch))
	var car := Vector3(2.0, 0.0, 2.0)
	var right := Vector3(1.8, 0.0, 0.0)
	var points: Array[Vector3] = [car + Vector3(0, 1.0, 0), car + Vector3(0, 0.6, 0) + right, car + Vector3(0, 0.6, 0) - right]
	var roofs := Roofs.new()
	_expect(not FollowCamera.covered(roofs, points, back), "an open street: the car is seen, no window")
	# A block between the car and the camera: 18 m tall, from 6 m to 40 m south of the car.
	roofs.blocks = [[Rect2(-20.0, 8.0, 50.0, 34.0), 18.0]]
	_expect(FollowCamera.covered(roofs, points, back), "a block in front of the car hides it: the window opens")
	# The same block far behind the car (north, away from the camera): never in the way.
	roofs.blocks = [[Rect2(-20.0, -40.0, 50.0, 34.0), 30.0]]
	_expect(not FollowCamera.covered(roofs, points, back), "a block behind the car doesn't hide it")
	# F's screenshot: the car in a 20 m street, blocks on both sides of it beside the view ray.
	roofs.blocks = [[Rect2(14.0, -60.0, 50.0, 120.0), 18.0], [Rect2(-60.0, -60.0, 50.0, 120.0), 24.0]]
	_expect(not FollowCamera.covered(roofs, points, back), "blocks beside the street don't hide a car in it")
	# A tower 200 m away, tall enough to hide the car over the roofs of the street between.
	roofs.blocks = [[Rect2(-20.0, 200.0, 40.0, 40.0), 150.0]]
	_expect(FollowCamera.covered(roofs, points, back), "a far tower in the line of sight hides the car")
	# A low wall-high cell right behind the car's own cell doesn't hide a car beside it.
	roofs.blocks = [[Rect2(-20.0, 4.5, 50.0, 3.0), 1.0]]
	_expect(not FollowCamera.covered(roofs, points, back), "a 1 m kerb wall in front doesn't hide the car")
	# A straight-down camera never ghosts (nothing stands between a roof-high camera and the car's top).
	_expect(not FollowCamera.covered(roofs, points, Vector3(0.0, 0.0, 1.0)), "a level ray is refused")

	# The opening: shut stays shut while seen; opens within GATE_OPEN once hidden; holds GATE_HOLD
	# after the car shows again; then shuts within GATE_CLOSE.
	var dt := 1.0 / 60.0
	var open := 0.0
	var since := FollowCamera.GATE_HOLD + 1.0
	for i in 120:
		var s := FollowCamera.gate_step(open, since, false, dt)
		open = s[0]
		since = s[1]
	_expect(open == 0.0, "a seen car's window stays shut (open %.2f)" % open)
	var t := 0.0
	while open < 1.0 and t < 2.0:
		var s := FollowCamera.gate_step(open, since, true, dt)
		open = s[0]
		since = s[1]
		t += dt
	_expect(t <= FollowCamera.GATE_OPEN + 2.0 * dt, "the window opens in %.2f s" % t)
	t = 0.0
	while open >= 1.0 and t < 3.0:
		var s := FollowCamera.gate_step(open, since, false, dt)
		open = s[0]
		since = s[1]
		t += dt
	_expect(t >= FollowCamera.GATE_HOLD, "the window holds %.2f s after the car shows" % t)
	t = 0.0
	while open > 0.0 and t < 3.0:
		var s := FollowCamera.gate_step(open, since, false, dt)
		open = s[0]
		since = s[1]
		t += dt
	_expect(open == 0.0 and t <= FollowCamera.GATE_CLOSE + 2.0 * dt, "then shuts in %.2f s" % t)

	# The wiring: the ghost's radius and the see-through hole both go through the gate.
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(main.contains("* fcam.ghost_gate(map, cam.global_transform.basis, pos, flying,"), "main.gd's see-through hole goes through the gate, on the map's roof grid")
	_expect(main.contains("settings.ghost_scale * fcam.gate_shown()"), "main.gd's ghost radius goes through the gate")
	# The per-frame gate on a camera at 30 degrees: shut over an open street, open behind a block.
	var fc := FollowCamera.new()
	var basis := Basis.from_euler(Vector3(-pitch, 0.0, 0.0))
	roofs.blocks = []
	var shown := 1.0
	for i in 60:
		shown = fc.ghost_gate(roofs, basis, car, false, false, dt)
	_expect(shown == 0.0, "ghost_gate: shut over an open street (%.2f)" % shown)
	roofs.blocks = [[Rect2(-20.0, 8.0, 50.0, 34.0), 18.0]]
	for i in 60:
		shown = fc.ghost_gate(roofs, basis, car, false, false, dt)
	_expect(shown == 1.0, "ghost_gate: open behind a block (%.2f)" % shown)
	var none := Roofs.new()
	_expect(fc.ghost_gate(none, basis, car, false, true, dt) == 1.0, "--ghost-debug keeps it open")
	none.free()
	roofs.free()

	print("check_ghost_gate: %s" % ("OK" if _problems == 0 else "FAIL (%d)" % _problems))
	quit(0 if _problems == 0 else 1)
