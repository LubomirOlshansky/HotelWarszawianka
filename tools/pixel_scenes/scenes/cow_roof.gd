extends RefCounted


## The music video on the roof of Chałubińskiego 8. Part "wait": all set, no cow (scene cow_roof);
## part "clip": the cow in it (scene cow_clip).
static func go(tree: SceneTree, m) -> void:
	var K: GDScript = ResourceLoader.load(m.here + "/kit.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var C: GDScript = ResourceLoader.load(m.here + "/cast.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var Models = preload("res://scripts/models.gd")
	var Cow = preload("res://scripts/cow.gd")
	var k: Dictionary = K.setup(tree, m)
	var g := 155.0
	var eye := Vector3(-1368.0, g + 1.5, 869.0)
	var pal := Vector3(-1230, g, 245)
	var dir := Vector3(pal.x - eye.x, 0, pal.z - eye.z).normalized().rotated(
		Vector3.UP, 0.07 if m.part == "wait" else 0.12
	)
	m.sun.light_energy = 1.05
	K.aim(k, eye, eye + dir * 40.0 + Vector3(0, 1.3, 0), 26.0, Vector3(0.45, -0.7, -0.55))
	var F := Transform3D(
		Basis(dir.cross(Vector3.UP).normalized(), Vector3.UP, -dir), Vector3(eye.x, g, eye.z) + dir * 8.0
	)
	print("PAL ", k.cb.unproject_position(Vector3(-1214, 200, 247)))
	# the hazy city beyond the loaded streets
	var s = Models.Shape.new()
	var bx := func(c: Vector3, z: Vector3, col: Color) -> void: s.box(c, z, Models.fin(col), true)
	bx.call(Vector3(0, -144, -4500), Vector3(12000, 1, 7800), Color("#a9c2b4"))
	var far := Node3D.new()
	k.set.add_child(far)
	far.transform = F
	K.mesh(s, far)
	var sp := Node3D.new()
	k.set.add_child(sp)
	sp.transform = F
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	var PY: Dictionary = C.pyza()
	act.add_child(PY.root)
	# the light on its stand and the speaker
	s = Models.Shape.new()
	bx = func(c: Vector3, z: Vector3, col: Color) -> void: s.box(c, z, Models.fin(col), true)
	bx.call(Vector3(-3.6, 1.2, -0.6), Vector3(0.06, 2.4, 0.06), Color("#3a3c45"))
	bx.call(Vector3(-3.6, 0.04, -0.6), Vector3(0.9, 0.06, 0.06), Color("#3a3c45"))
	bx.call(Vector3(-3.6, 0.04, -0.6), Vector3(0.06, 0.06, 0.9), Color("#3a3c45"))
	bx.call(Vector3(-3.55, 2.5, -0.5), Vector3(0.95, 0.75, 0.2), Color("#2b2a33"))
	bx.call(Vector3(-3.5, 2.5, -0.38), Vector3(0.83, 0.63, 0.06), Color("#fff6d8"))
	for i in 2:
		bx.call(
			Vector3(-3.0, 0.38 + 0.74 * i, -1.5),
			Vector3(0.75, 0.72, 0.6),
			Color("#2b2a33") if i == 0 else Color("#35343f")
		)
		C.ball(s, Vector3(-3.0, 0.36 + 0.74 * i, -1.2), Vector3(0.26, 0.26, 0.06), Color("#6b6d7a"), 12)
		C.ball(s, Vector3(-3.0, 0.36 + 0.74 * i, -1.16), Vector3(0.12, 0.12, 0.06), Color("#ffc72e"), 10)
	# a parapet: without it the edge cuts the sign on the roof behind into nonsense
	bx.call(Vector3(0, 0.64, -14.0), Vector3(60, 1.28, 0.3), Color("#b9bab6"))
	bx.call(Vector3(0, 1.31, -14.0), Vector3(60, 0.08, 0.5), Color("#d6d6d0"))
	K.mesh(s, sp)
	var out: String = m.out
	if m.part == "wait":
		# the star's empty chair, turned to us, MUĆKA on its back
		var ch := Node3D.new()
		sp.add_child(ch)
		ch.position = Vector3(-0.35, 0, -0.35)
		ch.rotation.y = 0.0
		s = Models.Shape.new()
		bx = func(c: Vector3, z: Vector3, col: Color) -> void: s.box(c, z, Models.fin(col), true)
		for sg: float in [1.0, -1.0]:
			bx.call(Vector3(0.72 * sg, 0.95, -0.3), Vector3(0.09, 1.9, 0.09), Color("#c98a4a"))
			bx.call(Vector3(0.72 * sg, 0.45, 0.35), Vector3(0.09, 0.9, 0.09), Color("#c98a4a"))
			bx.call(Vector3(0.72 * sg, 0.95, 0.03), Vector3(0.12, 0.08, 0.8), Color("#c98a4a"))
		bx.call(Vector3(0, 0.68, 0.0), Vector3(1.4, 0.07, 0.7), Color("#26242c"))
		bx.call(Vector3(0, 1.62, -0.3), Vector3(1.5, 0.56, 0.06), Color("#26242c"))
		K.mesh(s, ch)
		K.text(ch, "MUĆKA", Vector3(0, 1.62, -0.25), 0.045, Color("#ffffff"))
		var V: Dictionary = C.vika()
		act.add_child(V.root)
		var cam: MeshInstance3D = C.camera()
		act.add_child(cam)
		V.root.position = Vector3(2.75, 0, 0.4)
		PY.root.position = Vector3(-1.95, 0, 0.35)
		for f in 58:
			var t := f / 10.0
			var beat: float = K.key(t, [[1.5, 1.0], [1.8, 0.0]])
			var w := sin(t * 11.0)
			PY.hip.position.y = 0.82 - 0.05 * absf(w) * beat
			PY.root.rotation.y = K.key(
				t, [[0, 0.15], [1.7, 0.15], [2.0, 0.55], [3.6, 0.55], [3.8, 0.75], [4.6, 0.75], [4.9, 0.1]]
			)
			PY.torso.rotation.z = 0.1 * w * beat
			PY.head.rotation = Vector3(0.12 * absf(w) * beat + K.key(t, [[4.7, 0.0], [5.0, 0.4]]), 0, 0)
			# mic to the mouth, the other hand chops the air; then both arms at the chair; then a facepalm
			PY.r[0].rotation = Vector3(K.key(t, [[1.5, -0.7], [1.8, 0.0]]), 0, K.key(t, [[1.5, -0.25], [1.8, -0.35]]))
			PY.r[1].rotation = Vector3(K.key(t, [[1.5, -2.0], [1.8, -0.4]]), 0, K.key(t, [[1.5, 0.3], [1.8, 0.0]]))
			PY.l[0].rotation = Vector3(
				-0.9 * beat + K.key(t, [[4.6, 0.0], [4.9, -1.15]]),
				0,
				K.key(t, [[1.5, 0.5], [1.9, 1.35], [3.5, 1.35], [3.8, 0.2]]) + 0.3 * w * beat
			)
			PY.l[1].rotation = Vector3(
				-0.8 * beat - K.key(t, [[4.6, 0.0], [4.9, 1.9]]), 0, K.key(t, [[4.6, 0.0], [4.9, -0.45]])
			)
			K.walk(PY, 0.0, 0.0)
			PY.hip.position.y = 0.82 - 0.05 * absf(w) * beat
			var low: float = K.key(t, [[2.6, 0.0], [3.1, 1.0]])
			V.root.rotation.y = K.key(t, [[0, -1.35], [2.6, -1.35], [3.1, -0.75]])
			for q: Array in [[V.l, 1.0], [V.r, -1.0]]:
				q[0][0].rotation = Vector3(
					lerpf(-1.45, -0.45, low), 0, lerpf(-0.45 if q[1] > 0 else 0.1, 0.15 * q[1], low)
				)
				q[0][1].rotation = Vector3(lerpf(-1.25, -1.2, low), 0, 0)
			if t > 3.6:
				V.l[0].rotation = Vector3(-0.2, 0, K.key(t, [[3.6, 0.2], [3.9, 1.0]]))
				V.l[1].rotation = Vector3(0, 0, K.key(t, [[3.6, 0.2], [3.9, 1.3]]))
			V.head.rotation = Vector3(
				0, K.key(t, [[3.3, 0.0], [3.6, -0.3], [4.8, -0.3]]), K.key(t, [[3.6, 0.0], [3.9, 0.15]])
			)
			var vb: Basis = V.root.transform.basis
			cam.transform = Transform3D(
				vb * Basis(Vector3.RIGHT, 0.25 * low),
				V.root.position + vb * Vector3(lerpf(-0.12, -0.05, low), lerpf(1.62, 1.12, low), lerpf(0.4, 0.42, low))
			)
			if m.test and f % 10:
				continue
			await K.shoot(k, k.ac, out + "a_%02d.png" % f)
			if f == 0 or f == 30:
				await K.background(k, [PY.root, V.root, cam], out + "bg_%02d.png" % f)
	else:
		var cow: Dictionary = Cow.build()
		act.add_child(cow.root)
		cow.body.scale = Vector3.ONE * 1.12
		s = Models.Shape.new()
		C.chain(s, Vector3(0, 1.62, 1.42), 0.42, 0.34, 0.13, -0.32)
		C.mermaid(s, Vector3(0, 1.1, 1.82), 0.3)
		K.mesh(s, cow.body)
		cow.root.position = Vector3(-0.55, 0, -1.7)
		cow.root.rotation.y = -0.75
		for f in 58:
			var t := f / 10.0
			var w := sin(t * 11.0)
			Cow.pose(cow, t, 2)
			var star: float = K.key(t, [[2.9, 0.0], [3.3, 1.0]])
			cow.head.rotation = Vector3(
				0.1 * absf(w) - 0.05, K.key(t, [[0, 0.1], [2.8, 0.1], [3.3, 0.5]]), 0.1 * w * star
			)
			cow.body.position.y = 0.06 * absf(w)
			cow.tail.rotation.z += 0.4 * w
			var beat: float = K.key(t, [[1.9, 1.0], [2.1, 0.0]]) as float
			var going: float = 1.0 if t > 2.7 and t < 4.1 else 0.0
			var x: float = K.key(t, [[0, -1.45], [2.7, -1.45], [4.1, 2.35]])
			PY.root.position = Vector3(x, 0, K.key(t, [[2.7, 0.9], [4.1, 0.3]]))
			PY.root.rotation.y = K.key(t, [[0, 0.1], [2.6, 0.1], [2.8, 1.45], [3.95, 1.45], [4.2, -1.0]])
			K.walk(PY, t * 9.0, going)
			PY.hip.position.y -= 0.05 * absf(w) * beat
			PY.torso.rotation.z = 0.1 * w * beat
			PY.head.rotation = Vector3(
				0.12 * absf(w) * beat, K.key(t, [[2.0, 0.0], [2.2, 0.5], [2.6, 0.5], [2.7, 0.0]]), 0
			)
			PY.r[0].rotation = Vector3(K.key(t, [[1.9, -0.7], [2.1, -0.1]]), 0, -0.25)
			PY.r[1].rotation = Vector3(K.key(t, [[1.9, -2.0], [2.1, -0.4]]), 0, 0.3 * beat)
			var fan: float = K.key(t, [[4.2, 0.0], [4.4, 1.0]])
			PY.l[0].rotation = Vector3(-0.9 * beat - 1.3 * fan, 0, 0.5 * beat + 0.3 * w * beat)
			PY.l[1].rotation = Vector3(-0.8 * beat - 0.5 * fan + 0.35 * w * fan, 0, 0)
			if m.test and f % 10:
				continue
			await K.shoot(k, k.ac, out + "a_%02d.png" % f)
			if f == 0 or (f >= 28 and f <= 41) or f == 42:
				await K.background(k, [PY.root, cow.root], out + "bg_%02d.png" % f)
