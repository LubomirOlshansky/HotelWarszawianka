extends SceneTree
## The see-through gate (follow_camera.gd `covered` and `gate_step`, F 2026-12-03): the occlusion
## ghost round the car opens only while a roof stands between the camera and the vehicle. F's
## screenshot: the car in the open street west of Filharmonia Narodowa, plainly seen, drove inside a
## big round screen-door of half-drawn roofs, because the ghost opened whenever a roof on the
## camera's side was near the car on screen. Cases on a fake roof grid (4 m cells, as
## map_builder.gd's), the camera at the game's 30 degrees: an open street, a block in front, a block
## behind, a block beside the street, the opening's timing, and main.gd's wiring. Since 19 Dec also tree
## crowns (`crowned`, `crown_shown`): a crown over the car opens the leaves' hole and not the ghost.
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

	## Tree crowns (map_builder.gd `crown_covers`): [centre on x, z, radius, base, top].
	var crowns: Array = []

	func crown_covers(x: float, y: float, z: float) -> bool:
		var cell := Vector2(floorf(x / 4.0) * 4.0 + 2.0, floorf(z / 4.0) * 4.0 + 2.0)
		for c: Array in crowns:
			if cell.distance_to(c[0]) <= float(c[1]) and y >= float(c[2]) and y <= float(c[3]):
				return true
		return false


var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("check_ghost_gate: FAIL · %s" % what)


func _initialize() -> void:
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
	var follow := FileAccess.get_file_as_string("res://scripts/follow_camera.gd")
	_expect(follow.contains("var gate := ghost_gate(map, basis, seen, flying,") and follow.contains("var hole := hole_size * gate"),
			"the see-through hole goes through the gate, on the map's roof grid")
	# `seen` is the car, or the people of a quest's picture: hole, gate and ghost must all take the same point.
	_expect(main.contains("var seen := activities.shown(pos)") and main.contains("fcam.draw_ghost(map, cam, sun, post_mat, seen,")
			and follow.contains("cam.to_local(seen + lift)"), "the gate, the hole and the ghost open at one point")
	_expect(follow.contains("* scale * gate"), "the ghost radius goes through the gate")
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

	# F 2026-12-07 ("the windows when the car is behind a building"). A deck the roof grid doesn't
	# hold (Trasa Łazienkowska over the street under it): the window opens on main.gd's `_deck_hid`.
	var fd := FollowCamera.new()
	for i in 60:
		shown = fd.ghost_gate(none, basis, car, false, false, dt, true)
	_expect(shown == 1.0, "ghost_gate: open under a deck the roof grid doesn't hold (%.2f)" % shown)
	_expect(main.contains("flying, _deck_hid, scale,") and follow.contains("dt, deck, peek)"), "the gate gets the deck and the forward peek")
	# The forward peek: the car in plain sight drives north (away from the camera) towards a block
	# that hides the street 12 m ahead (from 4 m to 10 m north of the car, 12 m tall): the window
	# opens; without the peek it stays shut.
	var fp := FollowCamera.new()
	roofs.blocks = [[Rect2(-20.0, -8.0, 50.0, 6.0), 12.0]]
	_expect(not FollowCamera.covered(roofs, points, back), "the block ahead doesn't hide the car itself")
	var peek := car + FollowCamera.peek_target(Vector3(0.0, 0.0, -30.0), false)
	for i in 60:
		shown = fp.ghost_gate(roofs, basis, car, false, false, dt, false, peek)
	_expect(shown == 1.0, "ghost_gate: open when the street ahead is hidden (%.2f)" % shown)
	var fq := FollowCamera.new()
	for i in 60:
		shown = fq.ghost_gate(roofs, basis, car, false, false, dt, false, car)
	_expect(shown == 0.0, "ghost_gate: shut there with no peek (a standing car) (%.2f)" % shown)
	_expect(FollowCamera.peek_target(Vector3(0.0, 0.0, -1.0), false) == Vector3.ZERO, "no peek when crawling")
	_expect(FollowCamera.peek_target(Vector3(30.0, 0.0, 0.0), true) == Vector3.ZERO, "no peek for the helicopter")
	var far := FollowCamera.peek_target(Vector3(60.0, -3.0, 0.0), false)
	_expect(is_equal_approx(far.length(), FollowCamera.PEEK_MAX) and far.x > 0.0 and far.y == 0.0, "the peek runs along the travel, on the ground, PEEK_MAX at speed")
	# The window itself stretches to the peek (ghost.gdshaderinc), and main.gd hands every ghosted
	# material the peek.
	var inc := FileAccess.get_file_as_string("res://shaders/ghost.gdshaderinc")
	_expect(inc.contains("mix(car_view.xy, peek_view.xy, ghost_along(view_xy))") and inc.contains("mix(occluder.xy, peek_view.zw, ghost_along(view_xy))"), "ghost.gdshaderinc sweeps the window and its near-side test to the peek")
	_expect(follow.contains("m.set_shader_parameter(\"peek_view\", peek_view)"), "the ghosted materials get the forward peek")

	# `shows` (the pavement scenes wait for it): a street point behind a block is seen only inside the
	# window round the car, in the open everywhere, and never under a crown.
	var fs := FollowCamera.new()
	var above := Camera3D.new()
	above.projection = Camera3D.PROJECTION_ORTHOGONAL
	above.size = 40.0
	root.add_child(above)
	await process_frame  # in the tree only from here
	above.global_basis = basis
	roofs.blocks = [[Rect2(-200.0, 8.0, 400.0, 34.0), 18.0]]
	_expect(fs.shows(roofs, above, car, car + Vector3(9.0, 0.0, 0.0), 1.0), "shows: 9 m along the street, in the window")
	_expect(not fs.shows(roofs, above, car, car + Vector3(24.0, 0.0, 0.0), 1.0), "shows: not 24 m along it, behind the roofs")
	_expect(not fs.shows(roofs, above, car, car + Vector3(9.0, 0.0, 0.0), 0.0), "shows: not with the window switched off")
	fs.peek_off = Vector3(12.0, 0.0, 0.0)
	_expect(fs.shows(roofs, above, car, car + Vector3(24.0, 0.0, 0.0), 1.0), "shows: the forward peek reaches it")
	fs.peek_off = Vector3.ZERO
	roofs.blocks = []
	_expect(fs.shows(roofs, above, car, car + Vector3(24.0, 0.0, 0.0), 1.0), "shows: an open street is seen all along")
	fs.request(FollowCamera.VIEW_HIGH, false, "")
	_expect(not fs.shows(roofs, above, car, car, 1.0), "do not start pavement scenes on the flight path")
	fs.switching = false
	roofs.crowns = [[Vector2(car.x + 24.0, car.z + 2.0), 7.0, 4.0, 16.0]]
	_expect(not fs.shows(roofs, above, car, car + Vector3(24.0, 0.0, 0.0), 1.0), "shows: not under a crown")
	above.queue_free()
	roofs.crowns = []
	for number: Array in [["0.74, 0.84", (0.74 + 0.84) * 0.5, FollowCamera.WINDOW_RIM], ["occlusion_lift = 0.2", 0.2, FollowCamera.WINDOW_LIFT],
			["occlusion_up = 1.35", 1.35, FollowCamera.WINDOW_UP]]:
		_expect(inc.contains(number[0]) and is_equal_approx(number[1], number[2]), "shows and the shader agree on the window (%s)" % number[0])

	# F 2026-12-19 (a build 20 tester: "driving through the Powiśle park the big crowns hide the car;
	# make them see-through like the buildings"): a crown between the camera and the car opens the
	# leaves' hole (`crown_shown`) and never the buildings' window (`ghost_gate`'s share).
	var park := Roofs.new()
	park.crowns = [[Vector2(2.0, 4.0), 7.0, 4.0, 16.0]]
	_expect(FollowCamera.crowned(park, points, back), "a big crown over the car hides it")
	_expect(not FollowCamera.covered(park, points, back), "a crown is no roof: the buildings' window stays shut")
	park.crowns = [[Vector2(2.0, -18.0), 7.0, 4.0, 16.0]]
	_expect(not FollowCamera.crowned(park, points, back), "a crown behind the car doesn't hide it")
	park.crowns = [[Vector2(22.0, 2.0), 6.0, 4.0, 16.0]]
	_expect(not FollowCamera.crowned(park, points, back), "a crown beside the road doesn't hide a car on it")
	park.crowns = [[Vector2(2.0, 4.0), 7.0, 30.0, 40.0]]
	_expect(not FollowCamera.crowned(park, points, back), "a crown high over the line of sight doesn't hide the car")
	var bare := Fakes.FlatMap.new()
	_expect(not FollowCamera.crowned(bare, points, back), "a map without a crown grid has no crowns")
	bare.free()
	park.crowns = [[Vector2(2.0, 4.0), 7.0, 4.0, 16.0]]
	var ft := FollowCamera.new()
	for i in 60:
		shown = ft.ghost_gate(park, basis, car, false, false, dt)
	_expect(shown == 0.0 and ft.crown_shown() == 1.0, "under a crown: the leaves open (%.2f), the buildings don't (%.2f)" % [ft.crown_shown(), shown])
	park.crowns = []
	var t_shut := 0.0
	while ft.crown_shown() > 0.0 and t_shut < 3.0:
		ft.ghost_gate(park, basis, car, false, false, dt)
		t_shut += dt
	_expect(ft.crown_shown() == 0.0 and t_shut >= FollowCamera.GATE_HOLD, "out from under it the leaves close again after the hold (%.2f s)" % t_shut)
	# Behind a block the leaves open with the buildings (a car behind a block and its trees).
	var fb := FollowCamera.new()
	park.blocks = [[Rect2(-20.0, 8.0, 50.0, 34.0), 18.0]]
	for i in 60:
		fb.ghost_gate(park, basis, car, false, false, dt)
	_expect(fb.crown_shown() == 1.0, "the buildings' window opens the leaves too")
	# The wiring: the leaves take the crowns' hole, the parked cars and panels keep the buildings';
	# the map marks its crowns on both city paths (the runtime's roofs-only pass, the prebuilt bake).
	_expect(follow.contains("var leaf_hole := hole_size * crown_shown()") and follow.contains("(leaf_hole if m == map.leaf_material else hole) * 0.8"), "the leaves get the crowns' hole")
	var builder := FileAccess.get_file_as_string("res://scripts/map_builder.gd")
	_expect(builder.contains("\tif not _in_sector or _merge:\n\t\t_mark_crowns()\n\tif roofs_only:\n\t\treturn"), "map_builder.gd marks the crowns before a roofs-only build returns")
	_expect(builder.contains("@export_storage var _crown := PackedByteArray()"), "the crown grid is saved in the prebuilt index")
	var bake := FileAccess.get_file_as_string("res://tools/bake_city.gd")
	_expect(bake.contains("&\"_crown\""), "bake_city.gd checks the prebuilt index holds the crown grid")
	park.free()
	none.free()
	roofs.free()

	print("check_ghost_gate: %s" % ("OK" if _problems == 0 else "FAIL (%d)" % _problems))
	quit(0 if _problems == 0 else 1)
