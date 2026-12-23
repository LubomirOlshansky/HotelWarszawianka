extends RefCounted


## Mućka on the Poniatówka beach, her day off (scene cow_beach).
static func go(tree: SceneTree, m) -> void:
	var K: GDScript = ResourceLoader.load(m.here + "/kit.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var Models = preload("res://scripts/models.gd")
	var Cow = preload("res://scripts/cow.gd")
	var Sling = null
	var k: Dictionary = K.setup(tree, m)
	var eye := Vector3(1247, 0, -331.5)
	eye.y = m.map.ground_height(eye.x, eye.z) + 1.9
	var to := Vector3(1204, 0, -320.6)
	var dir := Vector3(to.x - eye.x, 0, to.z - eye.z).normalized()
	m.sun.light_energy = 1.2
	K.aim(k, eye, eye + dir * 40.0 + Vector3(0, -0.95, 0), 15.6, Vector3(-0.55, -0.6, -0.35))
	var c := eye + dir * 16.5
	c.y = m.map.ground_height(c.x, c.z)
	var right := dir.cross(Vector3.UP).normalized()
	var F := Transform3D(Basis(right, Vector3.UP, -dir), c)
	# --- her spot
	var sp := Node3D.new()
	k.set.add_child(sp)
	sp.transform = F
	var s = Models.Shape.new()
	var b := func(at: Vector3, z: Vector3, col: String) -> void: s.box(at, z, Models.fin(Color(col)), true)
	for i in 9:
		b.call(Vector3(-1.1 + i * 0.5, 0.03, 0.1), Vector3(0.5, 0.06, 2.2), "#2fa8c9" if i % 2 == 0 else "#f7f1e4")
	b.call(Vector3(-2.1, 0.3, -3.0), Vector3(0.95, 0.6, 0.6), "#3a6fd1")
	b.call(Vector3(-2.1, 0.66, -3.0), Vector3(1.0, 0.12, 0.66), "#fbf7ee")
	b.call(Vector3(-1.95, 0.82, -2.95), Vector3(0.16, 0.24, 0.16), "#ffffff")
	b.call(Vector3(-1.95, 0.99, -2.95), Vector3(0.1, 0.1, 0.1), "#e2483d")
	K.mesh(s, sp)
	# --- the cast
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	K.mask_below(act, 0.05)
	var cow: Dictionary = Cow.build()
	act.add_child(cow.root)
	cow.body.scale = Vector3.ONE
	cow.root.position = Vector3(1.0, 0.04, 0.0)
	cow.root.rotation.y = -1.0
	var par := Node3D.new()
	act.add_child(par)
	s = Models.Shape.new()
	b = func(at: Vector3, z: Vector3, col: String) -> void: s.box(at, z, Models.fin(Color(col)), true)
	var top := Vector3(0, 2.75, 0)
	b.call(Vector3(0, 1.3, 0), Vector3(0.08, 2.7, 0.08), "#c3c9cf")
	for q in 10:
		var a := TAU * q / 10.0
		var e := TAU * (q + 1) / 10.0
		var p := top + Vector3(cos(a) * 1.45, -0.5, sin(a) * 1.45)
		var r := top + Vector3(cos(e) * 1.45, -0.5, sin(e) * 1.45)
		s.tri(
			top + Vector3(0, 0.15, 0),
			p,
			r,
			Models.fin(Color("#e2483d") if q % 2 == 0 else Color("#fbf7ee")),
			Vector3(cos(a), 1.5, sin(a))
		)
		s.tri(
			top + Vector3(0, 0.1, 0),
			p,
			r,
			Models.fin(Color("#f0584a") if q % 2 == 0 else Color("#fff6e6")),
			Vector3.DOWN
		)
	K.mesh(s, par)
	var hook := Node3D.new()
	act.add_child(hook)
	s = Models.Shape.new()
	b = func(at: Vector3, z: Vector3, col: String) -> void: s.box(at, z, Models.fin(Color(col)), true)
	b.call(Vector3(0, 4.0, 0), Vector3(0.06, 7.0, 0.06), "#4fae54")
	b.call(Vector3(0, 0.42, 0), Vector3(0.3, 0.3, 0.2), "#ffc23a")
	b.call(Vector3(0, 0.2, 0), Vector3(0.09, 0.25, 0.09), "#c3c9cf")
	b.call(Vector3(0.09, 0.07, 0), Vector3(0.26, 0.09, 0.09), "#c3c9cf")
	b.call(Vector3(0.2, 0.15, 0), Vector3(0.09, 0.2, 0.09), "#c3c9cf")
	K.mesh(s, hook)
	var n := 52
	for f in n:
		var t := f / 10.0
		Cow.pose(cow, t * 0.9, 0)
		(cow.body as Node3D).position.y = -0.78
		# lies, chews; the wind comes, she looks up at the hook
		cow.head.rotation = Vector3(
			K.key(t, [[0, 0.0], [2.5, 0.0], [2.9, -0.55]]),
			K.key(t, [[0, 0.35], [1.2, 0.2], [2.4, 0.35], [2.9, -0.1]]),
			0
		)
		var wind: float = K.key(t, [[1.7, 0.0], [2.1, 1.0]])
		var fly: float = maxf(0.0, t - 2.5)
		par.position = Vector3(2.75 + fly * fly * 1.9, fly * fly * 1.3, -0.9)
		par.rotation = Vector3(0, fly * 3.0, -0.08 + wind * 0.09 * sin(t * 22.0) - fly * 1.1)
		cow.tail.rotation.z += wind * 0.5 * sin(t * 19.0)
		var sw := sin(t * 2.6) * 0.09
		hook.position = Vector3(1.0 + sw * 3.0, K.key(t, [[2.6, 5.4], [4.3, 1.98]]), 0.0)
		hook.rotation.z = sw
		if m.test and f % 10:
			continue
		await K.shoot(k, k.ac, m.out + "a_%02d.png" % f)
		if f >= 25 and f <= 38:
			await K.background(k, [cow.root, par], m.out + "bg_%02d.png" % f)
	par.position = Vector3(2.75, 0, -0.9)
	par.rotation = Vector3(0, 0, -0.08)
	act.remove_child(hook)
	await K.background(k, [cow.root, par], m.out + "bg_00.png")
