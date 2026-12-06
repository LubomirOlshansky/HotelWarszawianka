extends SceneTree
## Plac Zamkowy's life (2026-11-10, plac_zamkowy_life.gd; the plaza and cafe gardens are checked
## in check_sites.gd): on a stub map with flat open ground, the node builds its 72 standing and 16
## strolling tourists and 24 pigeons, sleeps (hidden, not processing) while the player is far,
## wakes within ACTIVE_R, leaves the flock alone for a car parked a long way off, flushes it
## (signal `flushed`, pigeons in the air) when a car comes within 13 m, and sends it home again
## after the car has gone (pecking again within 2 m of their spots); a helicopter 25 m up over the flock flushes it too. No map files needed.
## Prints `check_plac_zamkowy: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_plac_zamkowy.gd

const Life := preload("res://scripts/plac_zamkowy_life.gd")
const Fakes := preload("res://tools/fakes.gd")

var problems: Array[String] = []
var _flushes := 0


func _initialize() -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var life: Node3D = Life.new()
	root.add_child(life)
	life.flushed.connect(func(_at: Vector3) -> void: _flushes += 1)
	life.setup(map)
	var far := Vector3(Life.CENTRE.x + 900.0, 0.0, Life.CENTRE.y)
	life.tick(far, Vector3.ZERO, false)
	if life.visible or life.is_processing():
		problems.append("awake with the player 900 m away")
	var flock := Vector3(Life.FLOCK_AT.x, 0.0, Life.FLOCK_AT.y)
	# A parked car at the flock does nothing (a car must be moving), and the node wakes.
	life.tick(flock + Vector3(5.0, 0.0, 0.0), Vector3.ZERO, false)
	if not life.visible or not life.is_processing():
		problems.append("asleep with the player on the square")
	for i in 30:
		life._process(1.0 / 60.0)
		life.tick(flock + Vector3(5.0, 0.0, 0.0), Vector3.ZERO, false)
	if _flushes != 0:
		problems.append("a parked car flushed the pigeons")
	# A moving car at 5 m: up they go.
	for i in 20:
		life.tick(flock + Vector3(5.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), false)
		life._process(1.0 / 60.0)
	var up := 0
	for p: Vector3 in life._pos:
		if p.y > 0.5:
			up += 1
	if _flushes != 1 or up < Life.PIGEONS - 2:
		problems.append("a car at 5 m: %d flushes, %d of %d pigeons up" % [_flushes, up, Life.PIGEONS])
	# The car goes away: after the circle the flock lands on its own spots again.
	for i in 60 * 30:
		life.tick(flock + Vector3(150.0, 0.0, 0.0), Vector3.ZERO, false)
		life._process(1.0 / 60.0)
	var home := 0
	for i in Life.PIGEONS:
		if (life._pos[i] as Vector3).y < 0.3 and Vector2(life._pos[i].x - life._home[i].x, life._pos[i].z - life._home[i].z).length() < 2.0:
			home += 1
	if life._flock != 0 or home < Life.PIGEONS:
		problems.append("only %d of %d pigeons landed again" % [home, Life.PIGEONS])
	# The helicopter low over them.
	for i in 20:
		life.tick(flock + Vector3(0.0, 25.0, 0.0), Vector3(2.0, 0.0, 0.0), true)
		life._process(1.0 / 60.0)
	if _flushes != 2:
		problems.append("the helicopter at 25 m did not flush the flock (%d flushes)" % _flushes)
	# Nobody stands inside a cafe set.
	var u: Array = Life.Landmarks.ZAMKOWY_SETS
	for k in range(0, u.size(), 3):
		var c := Vector2(u[k], u[k + 1])
		for i in Life.STANDING:
			var o: Vector3 = (life._stand_mm as MultiMesh).get_instance_transform(i).origin
			if o.length() > 0.01 and Vector2(o.x, o.z).distance_to(c) < 1.0:
				problems.append("a tourist stands in the cafe set at %s" % c)
				break
	# The Christmas crowd by quality (audit #1387): Low keeps the whole fan in front of the tree and
	# drops the scattered people, Medium some, High all.
	var xm: Node3D = life.christmas
	if xm.shown_at(0) != xm._fan or xm.shown_at(1) < xm.shown_at(0) or xm.shown_at(2) != xm._placed:
		problems.append("christmas crowd by level: low %d (fan %d), medium %d, high %d (placed %d)" % [
				xm.shown_at(0), xm._fan, xm.shown_at(1), xm.shown_at(2), xm._placed])
	# Round 2 (F 2026-12-05 on the phone, PR 1391): the light-up stays quick (<= 5 s after the 3-2-1)
	# and the sleigh with the boars crosses the crowd's side of the tree just as the star lights.
	if Life.TREE_LIGHT_UP > 5.0 or Life.TREE_LIGHT_UP < 3.0:
		problems.append("the tree's light-up is %.1f s, F asked for a quick one (3-5 s)" % Life.TREE_LIGHT_UP)
	if not is_equal_approx(xm.show_len, Life.TREE_SHOW):
		problems.append("the sleigh is timed to a %.1f s show, the show is %.1f s" % [xm.show_len, Life.TREE_SHOW])
	var st := 0.0
	while st < xm.show_len:
		xm.tick(1.0 / 30.0, true, st)
		st += 1.0 / 30.0
	var sa: float = fposmod(xm._t * xm.FLY_SPEED / xm.FLY_R, TAU)
	if absf(angle_difference(sa, xm._fan_dir().angle())) > 0.15:
		problems.append("the sleigh is %.2f rad off the crowd's side when the star lights" % angle_difference(sa, xm._fan_dir().angle()))
	xm.tick(1.0 / 30.0, true, -1.0)
	# The Christmas tree's light-up (PR 1374, F: "an animation of how it lights up"): rests fully lit,
	# stays so by day or far away, and the first time the lights are on with the player within
	# TREE_SEEN_R it goes dark (k 0) and climbs to 1 over TREE_LIGHT_UP s, once. The shader reads the
	# `tree_light` global (building.gdshader M_LAMP param 0.85): both names must stay declared.
	var tmap := Fakes.FlatMap.new()
	root.add_child(tmap)
	var tl: Node3D = Life.new()
	root.add_child(tl)
	tl.setup(tmap)
	var tree := Vector3(Life.Landmarks.ZAMKOWY_TREE.x, 0.0, Life.Landmarks.ZAMKOWY_TREE.y)
	if tl.tree_k != 1.0:
		problems.append("the tree does not rest fully lit (k %.2f)" % tl.tree_k)
	for i in 60:
		tl.tick(tree + Vector3(20.0, 0.0, 0.0), Vector3.ZERO, false, false)   # by day
		tl._process(1.0 / 60.0)
	for i in 60:
		tl.tick(tree + Vector3(Life.TREE_SEEN_R + 40.0, 0.0, 0.0), Vector3.ZERO, false, true)   # far
		tl._process(1.0 / 60.0)
	if tl.tree_k != 1.0 or tl._tree_t >= 0.0:
		problems.append("the tree's ramp started by day or from far away")
	tl.tick(tree + Vector3(40.0, 0.0, 0.0), Vector3.ZERO, false, true)
	if tl.tree_k > 0.001:
		problems.append("the ramp did not start dark (k %.2f)" % tl.tree_k)
	for i in int(Life.TREE_SHOW * 30.0):
		tl.tick(tree + Vector3(40.0, 0.0, 0.0), Vector3.ZERO, false, true)
		tl._process(1.0 / 60.0)
	if tl.tree_k <= 0.05 or tl.tree_k >= 0.95:
		problems.append("half-way through the ramp k is %.2f, not in between" % tl.tree_k)
	for i in int(Life.TREE_SHOW * 40.0):
		tl.tick(tree + Vector3(40.0, 0.0, 0.0), Vector3.ZERO, false, true)
		tl._process(1.0 / 60.0)
	if tl.tree_k != 1.0:
		problems.append("the ramp did not end fully lit (k %.2f)" % tl.tree_k)
	tl.tick(tree + Vector3(40.0, 0.0, 0.0), Vector3.ZERO, false, true)
	if tl.tree_k != 1.0:
		problems.append("the ramp ran again after it ended")
	var shader := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	var proj := FileAccess.get_file_as_string("res://project.godot")
	if not shader.contains("global uniform vec4 tree_light") or not shader.contains("step(at, tree_light.x)"):
		problems.append("building.gdshader no longer reads the tree_light ramp")
	# the foliage's point-light cells are centred on the tree: the shader's constant must equal ZAMKOWY_TREE
	var old_town := FileAccess.get_file_as_string("res://scripts/landmarks/old_town.gd")
	var tm := RegEx.create_from_string("ZAMKOWY_TREE := Vector2\\((-?[0-9.]+), (-?[0-9.]+)\\)").search(old_town)
	var sm := RegEx.create_from_string("wp\\.xz - vec2\\((-?[0-9.]+), (-?[0-9.]+)\\)").search(shader)
	if tm == null or sm == null:
		problems.append("could not find the tree centre in old_town.gd or building.gdshader")
	elif absf(tm.get_string(1).to_float() - sm.get_string(1).to_float()) > 0.01 or absf(tm.get_string(2).to_float() - sm.get_string(2).to_float()) > 0.01:
		problems.append("building.gdshader's tree centre differs from ZAMKOWY_TREE")
	if not proj.contains("tree_light={"):
		problems.append("project.godot no longer declares the tree_light global")
	if problems.is_empty():
		print("check_plac_zamkowy: OK (%d standing, %d strolling, %d pigeons; flush, landing and the helicopter)" % [
				Life.STANDING, Life.STROLLING, Life.PIGEONS])
	else:
		for p in problems:
			print("check_plac_zamkowy: ", p)
	quit(0 if problems.is_empty() else 1)
