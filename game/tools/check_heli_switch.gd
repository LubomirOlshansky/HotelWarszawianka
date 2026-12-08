extends SceneTree
## The car <-> helicopter switch stays quick (F, 2026-12-03): on a flat world, the take-off reaches
## the cruise height in LIMIT_UP s, a landing from the cruise height touches down in LIMIT_DOWN s
## (4.8 s and 3.2 s before heli.gd's LAUNCH_/LAND_ constants), softly (the last sink under 4 m/s), and a
## cancelled landing still lets the helicopter climb away. Prints "check_heli_switch: OK" or the problems.
##   godot --headless --path game --script res://tools/check_heli_switch.gd
const Heli := preload("res://scripts/heli.gd")
const DT := 1.0 / 60.0
const LIMIT_UP := 3.5
const LIMIT_DOWN := 4.0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var bad: Array[String] = []
	var h := Heli.new()
	root.add_child(h)
	h.place(Vector3(0, 6, 0), 0.0, Heli.CRUISE)
	var t := 0.0
	while h.above_ground < Heli.CRUISE - 3.0 and t < 20.0:
		h._physics_process(DT)
		t += DT
	print("check_heli_switch: take-off %.2f s" % t)
	if t > LIMIT_UP:
		bad.append("take-off to the cruise height took %.1f s (limit %.1f)" % [t, LIMIT_UP])
	# Landing from the cruise height, at speed.
	h.place(Vector3(0, Heli.CRUISE, 0), 0.0, Heli.CRUISE)
	h.vel = Vector3(Heli.MAX_SPEED, 0, 0)
	h.landing = true
	t = 0.0
	var last_vy := 0.0
	var landed := false
	while t < 20.0:
		last_vy = h.vy
		h._physics_process(DT)
		t += DT
		if not h.landing:
			landed = true
			break
	if not landed:
		bad.append("the landing never finished")
	elif t > LIMIT_DOWN:
		bad.append("landing from the cruise height at full speed took %.1f s (limit %.1f)" % [t, LIMIT_DOWN])
	if landed and last_vy < -4.0:
		bad.append("touched down at %.1f m/s" % -last_vy)
	print("check_heli_switch: landing %.2f s, touch %.1f m/s" % [t, -last_vy])
	h.free()
	# A landing on a roof (the surface 8 m over the ground, as the cruise-height take-off spot's
	# neighbour might be) and with a car on the sling ends as softly.
	for sling in [0.0, 1.0]:
		var r := Heli.new()
		root.add_child(r)
		await process_frame
		r.top_height = func(_x: float, _z: float, _r: float) -> float: return 8.0
		r.place(Vector3(0, Heli.CRUISE, 0), 0.0, Heli.CRUISE)
		r.sling = sling
		r.vel = Vector3(10.0, 0, 0)
		r.landing = true
		t = 0.0
		var vy_before := 0.0
		while r.landing and t < 20.0:
			vy_before = r.vy
			r._physics_process(DT)
			t += DT
		if r.landing:
			bad.append("roof landing (sling %.0f) never finished" % sling)
		elif vy_before < -4.0 or absf(r.global_position.y - 8.0) > 0.1:
			bad.append("roof landing (sling %.0f): touch %.1f m/s, rest at y %.2f" % [sling, -vy_before, r.global_position.y])
		r.free()
	_map_jump(bad)
	_notebook_height(bad)
	if bad.is_empty():
		print("check_heli_switch: OK")
		quit(0)
	else:
		for b in bad:
			print("check_heli_switch: " + b)
		quit(1)


## A move on the full map invalidates the landing check made before the move.
func _map_jump(bad: Array[String]) -> void:
	var main: Node = load("res://scripts/main.gd").new()
	main.heli = Heli.new()
	main.heli.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(main.heli)
	main.flying = true
	main.heli.place(Vector3(0.0, 80.0, 0.0), 0.0, Heli.CRUISE)
	main.heli.landing = true
	main._teleport_from_map(Vector2(50.0, 50.0))
	if main.heli.landing:
		bad.append("B-07 a map jump keeps a descent authorized for the old spot")
	main.heli.free()
	main.free()


## Read Main's probe, then resolve the reported height against the notebook's flight limit.
func _notebook_height(bad: Array[String]) -> void:
	var source := FileAccess.get_file_as_string("res://scripts/main.gd")
	var probe := source.get_slice("notes.probe = ", 1).get_slice("if flags.place_flag", 0)
	var height_member := probe.get_slice("true, heli.", 1).get_slice(",", 0)
	var h := Heli.new()
	h.height_above = 10.0
	h.above_ground = 100.0
	var height: Variant = h.get(height_member)
	var notebook: GDScript = load("res://scripts/notebook.gd")
	if height == null or notebook.finds(5.0, 0.0, 0.0, true, float(height), 25.0, 25.0):
		bad.append("A26 the notebook sees a helicopter over a tall roof as below 60 m")
	h.free()
