extends SceneTree
## ADR-0036: the street lamps' streaks on the wet streets at night (scripts/wet_streaks.gd, one
## MultiMesh fed by every loaded sector's "wet_lamps" meta). This check keeps its bookkeeping and its
## bounds right, with no map and no renderer (CI quick):
##   1. a sector added twice counts once, and a sector leaving the tree drops its lamps;
##   2. the cards never pass the tier's cap and are the lamps nearest the view;
##   3. the node is hidden (no draw call) when the street is dry or it is day;
##   4. the culling box holds every shown card's mirror point (where the shader moves it) at the
##      camera's pitch of 10, 30 and 90 degrees, for any yaw;
##   5. the shader keeps the land mask (no streak on water or a deck) and the mirror formula.
## Prints `check_wet_streaks: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_wet_streaks.gd

const Tiers := preload("res://scripts/tiers.gd")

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
	# The dashes ride on the streak (its varying), never on world positions: the card slides with the
	# camera, so a ground-fixed pattern pops in and out from frame to frame (2026-12-10 flicker).
	var frag := sh.substr(sh.find("void fragment()"))
	var dash_line := ""
	for line in frag.split("\n"):
		if line.contains("float dash"):
			dash_line = line
	if dash_line == "" or not dash_line.contains("streak.") or dash_line.contains("wpos"):
		_fail("wet_streaks.gdshader: the dash noise must read the streak's own coordinates, not wpos")

	ws.free()
	cam.free()
	a.free()
	b.free()
	if _fails.is_empty():
		print("check_wet_streaks: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_wet_streaks: FAIL ", f)
		quit(1)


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
