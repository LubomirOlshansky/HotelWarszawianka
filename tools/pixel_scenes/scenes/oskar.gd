extends RefCounted
## The late striker's two scenes (striker_lift.gd). Part "club": Oskar on his sofa at THE WJU's party, the Palace
## behind him (scene oskar_club). Parts "land", "shot", "flag": he comes down on the pitch of Stadion Leguminy sofa
## and all, scores, and answers to "Spalony!", which is offside and his surname (scene oskar_goal).
const Models := preload("res://scripts/models.gd")
const Striker := preload("res://scripts/striker.gd")
const StadiumMatch := preload("res://scripts/stadium_match.gd")
const ClubParty := preload("res://scripts/club_party.gd")
const GREEN := Color("#1f8a4c")
const CREAM := Color("#f7f1e4")
const INK := Color("#1b1a20")

static var K: GDScript
static var C: GDScript


static func go(tree: SceneTree, m) -> void:
	K = ResourceLoader.load(m.here + "/kit.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	C = ResourceLoader.load(m.here + "/cast.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var k: Dictionary = K.setup(tree, m)
	k.key.light_color = Color("#ffd9a8")
	m.sun.light_color = Color("#ffd0a0")
	match m.part:
		"club":
			await _club(k, m)
		"land":
			await _land(k, m)
		"shot":
			await _shot(k, m)
		"flag":
			await _flag(k, m)


# --- the people ---------------------------------------------------------------------------------

## Oskar as on his portrait: a mop of red-brown curls and a headband, orange sunglasses, stubble, a wide grin.
static func oskar(shades_up: bool) -> Dictionary:
	var skin := Color("#eeb48c")
	var head_ := func(s) -> void:
		var y := 0.42 if shades_up else 0.3
		C.b(s, Vector3(0, y, 0.25), Vector3(0.4, 0.04, 0.04), Color("#c98a2a"))
		for sg: float in [1.0, -1.0]:
			C.b(s, Vector3(0.1 * sg, y, 0.265), Vector3(0.16, 0.11, 0.05), Color("#ff9a2e"))
			C.b(s, Vector3(0.12 * sg, y + 0.025, 0.295), Vector3(0.06, 0.025, 0.02), Color("#ffe0a0"))
			if shades_up:
				C.b(s, Vector3(0.09 * sg, 0.28, 0.245), Vector3(0.05, 0.06, 0.03), INK)
				C.b(s, Vector3(0.09 * sg, 0.35, 0.245), Vector3(0.1, 0.03, 0.03), Color("#6d3216"))
		C.ball(s, Vector3(0, 0.22, 0.26), Vector3(0.04, 0.05, 0.05), Color("#e0a07a"), 8)
		C.b(s, Vector3(0, 0.06, 0.2), Vector3(0.2, 0.06, 0.04), Color("#dba07e"))
		C.b(s, Vector3(0, 0.125, 0.24), Vector3(0.23, 0.1, 0.03), Color("#7a2a30"))
		C.b(s, Vector3(0, 0.08, 0.245), Vector3(0.15, 0.05, 0.03), Color("#7a2a30"))
		C.b(s, Vector3(0, 0.137, 0.25), Vector3(0.18, 0.05, 0.03), Color("#ffffff"))
		C.vtube(s, [[0.4, 0, 0.25, 0.25], [0.46, 0, 0.245, 0.245]], 16, Color("#3a4a6b"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in 54:
			var a := rng.randf() * TAU
			var e := rng.randf_range(-0.2, 1.5)
			var d := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
			if d.z > 0.25 and d.y < 0.7:
				continue
			C.ball(s, Vector3(0, 0.31, -0.02) + d * Vector3(0.25, 0.27, 0.25), Vector3.ONE * rng.randf_range(0.06, 0.09),
					Color("#9c4a22") if i % 3 else Color("#c2642e"), 7)
	var torso_ := func(s) -> void:
		C.vtube(s, [[0.5, 0, 0.17, 0.14], [0.6, 0, 0.12, 0.12]], 12, CREAM)
		C.b(s, Vector3(0, 0.46, 0.15), Vector3(0.05, 0.1, 0.05), CREAM)
	var p: Dictionary = C.person({"top": GREEN, "sleeve": GREEN, "legs": skin, "shoe": Color("#ff5a1f"), "skin": skin,
			"torso": torso_, "head": head_})
	_kit(p, CREAM, GREEN)
	# The forearms are bare.
	for q: Array in [p.l, p.r]:
		var s = Models.Shape.new()
		C.vtube(s, [[-0.27, 0, 0.056, 0.056], [-0.02, 0, 0.064, 0.064]], 8, skin)
		C.part(q[1], Vector3.ZERO, s)
	return p


## Football shorts and socks over a person's bare legs.
static func _kit(p: Dictionary, shorts: Color, socks: Color) -> void:
	for l: Array in [p.ll, p.rl]:
		var s = Models.Shape.new()
		C.vtube(s, [[-0.27, 0, 0.125, 0.13], [0.03, 0, 0.125, 0.135]], 8, shorts)
		C.part(l[0], Vector3.ZERO, s)
		s = Models.Shape.new()
		C.vtube(s, [[-0.35, 0, 0.082, 0.088], [-0.1, 0, 0.088, 0.095]], 8, socks)
		C.b(s, Vector3(0, -0.12, 0), Vector3(0.19, 0.04, 0.2), CREAM)
		C.part(l[1], Vector3.ZERO, s)
	var s = Models.Shape.new()
	C.vtube(s, [[-0.09, 0, 0.2, 0.15], [0.04, 0, 0.22, 0.17]], 12, shorts)
	C.part(p.hip, Vector3.ZERO, s)


## The pink smoothie with its straw, in a hand; `upright` keeps it from spilling.
static func drink(arm: Array) -> Node3D:
	var s = Models.Shape.new()
	C.vtube(s, [[-0.13, 0, 0.065, 0.065], [0.11, 0, 0.09, 0.09]], 10, Color("#ff6fa3"))
	C.vtube(s, [[0.11, 0, 0.1, 0.1], [0.17, 0, 0.065, 0.065]], 10, Color("#fff6ee"))
	C.b(s, Vector3(0.02, 0.25, 0), Vector3(0.04, 0.24, 0.04), Color("#e2483d"))
	var n := Node3D.new()
	arm[1].add_child(n)
	n.position = Vector3(0, -0.33, 0)
	C.part(n, Vector3.ZERO, s)
	return n


static func upright(cup: Node3D) -> void:
	var arm: Vector3 = (cup.get_parent() as Node3D).global_transform * Vector3(0, -0.33, 0)
	cup.global_transform = Transform3D(Basis(Vector3.BACK, 0.15), arm + (cup.get_parent_node_3d().get_parent_node_3d().global_basis.z).normalized() * 0.06)


## Somebody plain: a guest, the keeper, the linesman.
static func plain(top: Color, legs: Color, hair: Color, long_hair := false, extra := {}, happy := false) -> Dictionary:
	var head_ := func(s) -> void:
		C.eyes(s)
		if happy:
			C.b(s, Vector3(0, 0.12, 0.24), Vector3(0.18, 0.08, 0.03), Color("#7a2a30"))
			C.b(s, Vector3(0, 0.138, 0.25), Vector3(0.14, 0.035, 0.03), Color("#ffffff"))
		else:
			C.b(s, Vector3(0, 0.14, 0.245), Vector3(0.11, 0.03, 0.03), Color("#9c3a3f"))
		C.ball(s, Vector3(0, 0.37, -0.04), Vector3(0.26, 0.2, 0.25), hair, 12)
		if long_hair:
			for sg: float in [1.0, -1.0]:
				C.ball(s, Vector3(0.22 * sg, 0.16, -0.08), Vector3(0.09, 0.24, 0.12), hair, 8)
	var o := {"top": top, "sleeve": top, "legs": legs, "shoe": Color("#f4f0e6"), "skin": C.SKIN, "head": head_}
	o.merge(extra, true)
	return C.person(o)


static func sofa(parent: Node3D) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	var m := MeshInstance3D.new()
	m.mesh = Striker._sofa()
	m.material_override = Models.material()
	n.add_child(m)
	# A throw under his hips: cream shorts on a cream sofa vanish.
	var s = Models.Shape.new()
	C.b(s, Vector3(0.35, 0.545, 0.1), Vector3(1.05, 0.03, 0.98), Color("#2f7fb8"))
	C.b(s, Vector3(0.35, 0.83, -0.25), Vector3(1.05, 0.62, 0.05), Color("#2f7fb8"))
	C.b(s, Vector3(0.35, 0.44, 0.59), Vector3(1.05, 0.22, 0.03), Color("#25689a"))
	K.mesh(s, n)
	return n


## Halina on the line: a phone in his other hand.
static func phone(arm: Array) -> void:
	var s = Models.Shape.new()
	C.b(s, Vector3(0, -0.36, 0.08), Vector3(0.05, 0.3, 0.13), Color("#26242c"))
	C.b(s, Vector3(0.03, -0.36, 0.08), Vector3(0.02, 0.24, 0.1), Color("#8fd6ff"))
	C.part(arm[1], Vector3.ZERO, s)


## On the sofa: propped up at its left end, the legs along it, crossed. `p.root` is a child of the sofa.
static func lounge(p: Dictionary, t: float) -> void:
	p.hip.position = Vector3.ZERO
	p.root.position = Vector3(0.05, 0.62, 0.34)
	p.root.rotation = Vector3(0, 0, 0.75)
	p.torso.rotation = Vector3(0, 0, -0.12 + 0.02 * sin(t * 2.0))
	p.head.rotation = Vector3(0, 0, -0.5)
	p.ll[0].rotation = Vector3(-0.32, 0, 0.72)
	p.ll[1].rotation = Vector3(0, 0, 0.1)
	p.rl[0].rotation = Vector3(-0.1, 0, 0.78)
	p.rl[1].rotation = Vector3.ZERO
	p.r[0].rotation = Vector3(-0.2, 0, -0.95)
	p.r[1].rotation = Vector3(-0.3, 0, -2.0)
	p.l[0].rotation = Vector3(-0.5, 0, 0.9)
	p.l[1].rotation = Vector3(-1.0, 0, 1.0)


static func frame_at(eye: Vector3, dir: Vector3, ground: float, ahead: float) -> Transform3D:
	return Transform3D(Basis(dir.cross(Vector3.UP).normalized(), Vector3.UP, -dir), Vector3(eye.x, ground, eye.z) + dir * ahead)


# --- THE WJU ------------------------------------------------------------------------------------

static func _club(k: Dictionary, m) -> void:
	var deck: float = m.map.ground_height(-1674.5, -95.2) + 125.4
	var eye := Vector3(-1686.5, deck + 1.55, -96.5)
	var pal := Vector3(-1230, 0, 245)
	var dir := Vector3(pal.x - eye.x, 0, pal.z - eye.z).normalized().rotated(Vector3.UP, 0.13)
	K.aim(k, eye, eye + dir * 40.0 + Vector3(0, 0.2, 0), 27.0, Vector3(0.35, -0.55, 0.75))
	var F := frame_at(eye, dir, deck, 6.6)
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	var couch := sofa(act)
	couch.position = Vector3(-0.75, 0, 0)
	couch.rotation.y = 0.12
	var O := oskar(false)
	couch.add_child(O.root)
	var cup := drink(O.l)
	phone(O.r)
	var guests: Array = []
	for g: Array in [[-2.9, -3.2, "#ff4f8b", "#2f3550", "#2a1c18", true], [0.35, -3.6, "#ffc23a", "#26242c", "#4a2a18", false],
			[1.85, -0.9, "#8f6bff", "#5a4a42", "#1f1a1c", false], [2.75, -1.2, "#38d6c9", "#3b3f55", "#e0b060", true]]:
		var p := plain(Color(g[2]), Color(g[3]), Color(g[4]), g[5], {}, true)
		act.add_child(p.root)
		p.root.position = Vector3(g[0], 0, g[1])
		p.root.rotation.y = 0.4 * sin(float(g[0]) * 3.0)
		if guests.size() % 2:
			drink(p.r)
		guests.append(p)
	var hook := _hook(act)
	for f in 60:
		var t := f / 10.0
		lounge(O, t)
		# "What match?": a shrug and a look at us; then a slow sip, and the hook comes down over him.
		var ask: float = K.key(t, [[1.9, 0.0], [2.2, 1.0], [3.2, 1.0], [3.5, 0.0]])
		O.head.rotation.x = -0.12 * ask
		O.head.rotation.z = -0.5 - 0.22 * ask
		O.l[0].rotation = Vector3(-0.5, 0, 0.9 + 0.1 * sin(t * 2.0) + 0.12 * ask)
		O.l[1].rotation = Vector3(-1.0, 0, 1.0)
		var up: float = K.key(t, [[3.9, 0.0], [4.3, 1.0]])
		O.head.rotation.x -= 0.35 * up
		upright(cup)
		for i in guests.size():
			var g: Dictionary = guests[i]
			var b := sin(t * TAU * 1.0 + i * 1.3)
			g.hip.position.y = 0.82 + 0.07 * absf(b)
			g.torso.rotation.z = 0.12 * b
			g.head.rotation.z = -0.12 * b
			g.l[0].rotation = Vector3(0, 0, 2.5 + 0.35 * b)
			g.l[1].rotation = Vector3(0, 0, 0.3)
			g.r[0].rotation = Vector3(0, 0, -2.5 + 0.35 * b) if i % 2 == 0 else Vector3(-0.8, 0, -0.3)
			g.r[1].rotation = Vector3(0, 0, -0.3) if i % 2 == 0 else Vector3(-1.4, 0, 0)
		var sw := sin(t * 2.6) * 0.06
		hook.position = couch.position + Vector3(sw * 3.0, K.key(t, [[2.9, 5.0], [3.9, 2.55]]), 0)
		hook.rotation.z = sw
		if m.test and f % 10:
			continue
		await K.shoot(k, k.ac, m.out + "a_%02d.png" % f)
		if f == 0:
			var cast: Array = [couch]
			for g: Dictionary in guests:
				cast.append(g.root)
			await K.background(k, cast, m.out + "bg_00.png")


## The helicopter's hook on its green rope.
static func _hook(parent: Node3D) -> Node3D:
	var hook := Node3D.new()
	parent.add_child(hook)
	var s = Models.Shape.new()
	C.b(s, Vector3(0, 4.0, 0), Vector3(0.07, 7.0, 0.07), Color("#4fae54"))
	C.b(s, Vector3(0, 0.42, 0), Vector3(0.3, 0.3, 0.2), Color("#ffc23a"))
	C.b(s, Vector3(0, 0.2, 0), Vector3(0.09, 0.25, 0.09), Color("#c3c9cf"))
	C.b(s, Vector3(0.09, 0.07, 0), Vector3(0.26, 0.09, 0.09), Color("#c3c9cf"))
	C.b(s, Vector3(0.2, 0.15, 0), Vector3(0.09, 0.2, 0.09), Color("#c3c9cf"))
	K.mesh(s, hook)
	return hook


# --- the stadium --------------------------------------------------------------------------------

## The full stands, without the match's own players, ball and goals. Returns the crowd.
static func _stands(k: Dictionary, m) -> StadiumMatch:
	var g: float = m.map.ground_height(StadiumMatch.CENTRE.x, StadiumMatch.CENTRE.y) + StadiumMatch.GRASS
	var full := StadiumMatch.new()
	k.set.add_child(full)
	full.set_process(false)
	for c in full.get_children():
		c.visible = false
	full.global_transform = StadiumMatch.frame(g)
	for i in StadiumMatch.SECTIONS:
		full._fill(i)
	# From the grass the fans' larger-than-life boxes are giants: smaller, and twice as many.
	for n: MultiMeshInstance3D in full._stands:
		var mm := n.multimesh
		for i in mm.instance_count:
			mm.set_instance_transform(i, mm.get_instance_transform(i).scaled_local(Vector3.ONE * 0.68))
		var more := n.duplicate() as MultiMeshInstance3D
		n.add_child(more)
		more.position = Vector3(1.05, 0.55, 0.6)
	return full


## A camera on the pitch: `eye` and `dir` in the match's frame. Returns the actors' frame `ahead` of it.
static func _on_pitch(k: Dictionary, full: Node3D, eye: Vector3, dir: Vector3, fov: float, pitch: float, ahead: float, sun: Vector3) -> Transform3D:
	var f := full.global_transform
	var e := f * eye
	var d := (f.basis * dir).normalized()
	K.aim(k, e, e + d * 40.0 + Vector3(0, pitch, 0), fov, f.basis * sun)
	return frame_at(e, d, f.origin.y, ahead)


## Down he comes, sofa and all, in front of the main stand.
static func _land(k: Dictionary, m) -> void:
	var full := _stands(k, m)
	var F := _on_pitch(k, full, Vector3(-10.0, 1.3, 20.0), Vector3(1, 0, 0.12), 25.0, 1.6, 6.6, Vector3(0.6, -0.6, 0.35))
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	var couch := sofa(act)
	var O := oskar(false)
	couch.add_child(O.root)
	var cup := drink(O.r)
	var hook := _hook(act)
	var keeper := plain(Color("#54c6e8"), Color("#26314f"), Color("#e0b060"))
	act.add_child(keeper.root)
	keeper.root.position = Vector3(2.75, 0, -1.4)
	keeper.root.rotation.y = -0.9
	for f in 26:
		var t := f / 10.0
		var y: float = K.key(t, [[0.0, 1.15], [1.2, 0.0]])
		var sw := sin(t * 3.4) * 0.09 * clampf(1.4 - t, 0.0, 1.0)
		couch.position = Vector3(-0.55 + sw * 2.0, y, 0)
		couch.rotation = Vector3(0, 0.12, sw)
		hook.position = couch.position + Vector3(-sw * 2.4, 2.55 + maxf(0.0, t - 1.5) * 3.0, 0)
		lounge(O, t)
		O.l[0].rotation = Vector3(-0.3, 0, 1.9)
		O.l[1].rotation = Vector3(0, 0, 0.7 + 0.35 * sin(t * 12.0))
		upright(cup)
		# The keeper follows him down and scratches his head.
		keeper.head.rotation = Vector3(-0.45 * clampf(y / 1.15, 0.0, 1.0), 0, 0)
		keeper.r[0].rotation = Vector3(0, 0, -2.3)
		keeper.r[1].rotation = Vector3(0, 0, -1.9 + 0.12 * sin(t * 14.0))
		if m.test and f % 10:
			continue
		await K.shoot(k, k.ac, m.out + "a_%02d.png" % f)
		if f == 0 or f == 7 or f == 13:
			await K.background(k, [couch, keeper.root], m.out + "bg_%02d.png" % f)


## A goal of life size, its line's middle at the origin, open towards the camera (+z).
static func _goal(parent: Node3D) -> MeshInstance3D:
	var s = Models.Shape.new()
	var w := Color("#ffffff")
	for x: float in [-3.66, 3.66]:
		C.b(s, Vector3(x, 1.22, 0), Vector3(0.13, 2.44, 0.13), w)
		C.b(s, Vector3(x, 1.1, -1.7), Vector3(0.07, 2.2, 0.07), Color("#b9c4c9"))
	C.b(s, Vector3(0, 2.44, 0), Vector3(7.45, 0.13, 0.13), w)
	var net := Color("#dfe7e4")
	for i in 25:
		C.b(s, Vector3(-3.6 + i * 0.3, 1.15, -1.7), Vector3(0.035, 2.3, 0.02), net)
	for i in 8:
		C.b(s, Vector3(0, 0.1 + i * 0.3, -1.7), Vector3(7.3, 0.035, 0.02), net)
	for i in 5:
		for x: float in [-3.66, 3.66]:
			C.b(s, Vector3(x, 0.3 + i * 0.45, -0.85), Vector3(0.03, 0.035, 1.7), net)
	return K.mesh(s, parent)


## From behind him: the run-up, the shot into the top corner, the keeper too late, the stand on its feet.
static func _shot(k: Dictionary, m) -> void:
	var full := _stands(k, m)
	var F := _on_pitch(k, full, Vector3(-1.2, 1.35, -37.5), Vector3(0.06, 0, -1), 27.0, -0.2, 5.0, Vector3(-0.45, -0.6, -0.5))
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	var set_goal := Node3D.new()
	k.set.add_child(set_goal)
	set_goal.transform = F
	var goal := _goal(set_goal)
	goal.position = Vector3(0.9, 0, -9.0)
	# The goal line and the box, painted.
	var s = Models.Shape.new()
	C.b(s, Vector3(0.9, 0.02, -9.0), Vector3(40, 0.03, 0.14), Color("#f4f1ea"))
	C.b(s, Vector3(0.9, 0.02, -3.5), Vector3(18.3, 0.03, 0.14), Color("#f4f1ea"))
	K.mesh(s, set_goal)
	var O := oskar(false)
	act.add_child(O.root)
	var keeper := plain(Color("#54c6e8"), Color("#26314f"), Color("#e0b060"))
	act.add_child(keeper.root)
	var ball := MeshInstance3D.new()
	ball.mesh = Striker.ball_mesh()
	ball.material_override = Models.material()
	act.add_child(ball)
	var from := Vector3(-0.35, 0.18, -1.7)
	var corner := Vector3(3.7, 2.0, -10.5)
	for f in 24:
		var t := f / 10.0
		var go: float = clampf(t / 0.8, 0.0, 1.0)
		O.root.position = Vector3(lerpf(-1.9, -0.75, go), 0, lerpf(0.3, -1.3, go))
		O.root.rotation.y = PI - 0.35
		K.walk(O, t * 11.0, 1.0 if t < 0.75 else 0.0)
		for q: Array in [[O.l, 1.0], [O.r, -1.0]]:
			q[0][0].rotation = Vector3(0.7 * sin(t * 11.0) * q[1], 0, 0.35 * q[1])
			q[0][1].rotation = Vector3(-0.9, 0, 0)
		var kick: float = K.key(t, [[0.7, 0.0], [0.8, -0.8], [0.95, 1.35], [1.3, 0.3]])
		if t >= 0.7:
			O.rl[0].rotation.x = -kick
			O.rl[1].rotation.x = 0.5 if kick < 0.0 else 0.0
			O.torso.rotation.x = 0.1
		var joy: float = K.key(t, [[1.45, 0.0], [1.7, 1.0]])
		if joy > 0.0:
			O.hip.position.y = 0.82 + 0.3 * absf(sin((t - 1.5) * 8.0)) * joy
			for q: Array in [[O.l, 1.0], [O.r, -1.0]]:
				q[0][0].rotation = Vector3(0, 0, 2.6 * q[1] * joy)
				q[0][1].rotation = Vector3(0, 0, 0.2 * q[1])
		var fly: float = clampf((t - 0.9) / 0.5, 0.0, 1.0)
		ball.position = from.lerp(corner, fly) + Vector3(0, 2.2 * fly * (1.0 - fly), 0)
		if t > 1.4:
			ball.position.y = maxf(0.18, 2.0 - 9.0 * pow(t - 1.4, 2.0))
		ball.rotation.x = -t * 14.0 * clampf(fly * 10.0, 0.0, 1.0)
		ball.scale = Vector3.ONE * 1.25
		# The keeper: bouncing on the line, then a long dive the right way, too late.
		var dive: float = K.key(t, [[1.05, 0.0], [1.5, 1.0]])
		keeper.root.position = Vector3(0.7 + 1.5 * dive, 0.05 * absf(sin(t * 12.0)) * (1.0 - dive) + 0.75 * sin(dive * PI) * 0.7 + 0.2 * dive, -8.7)
		keeper.root.rotation = Vector3(0, 0, -1.45 * dive)
		for q: Array in [[keeper.l, 1.0], [keeper.r, -1.0]]:
			q[0][0].rotation = Vector3(0, 0, lerpf(1.1, 2.9, dive) * q[1])
			q[0][1].rotation = Vector3(0, 0, lerpf(0.5, 0.0, dive) * q[1])
		if m.test and f % 6:
			continue
		await K.shoot(k, k.ac, m.out + "a_%02d.png" % f)
		if f == 0 or f in [15, 17, 19, 21]:
			for i in full._stands.size():
				full._stands[i].position.y = 0.0 if f == 0 else (1.1 if (i + f / 2) % 2 == 0 else 0.3)
			await K.background(k, [O.root, keeper.root], m.out + "bg_%02d.png" % f)


## The linesman's flag goes up: "Spalony!", and Oskar turns to us: that's him.
static func _flag(k: Dictionary, m) -> void:
	var full := _stands(k, m)
	var F := _on_pitch(k, full, Vector3(-16.0, 1.45, 30.0), Vector3(1, 0, -0.1), 24.0, 1.1, 4.6, Vector3(0.6, -0.55, 0.4))
	var act := Node3D.new()
	k.ac.add_child(act)
	act.transform = F
	var O := oskar(true)
	act.add_child(O.root)
	O.root.position = Vector3(0.95, 0, 0)
	var ref := plain(Color("#ffe14a"), C.SKIN, Color("#8a8f96"), false, {"shoe": INK})
	_kit(ref, INK, INK)
	act.add_child(ref.root)
	ref.root.position = Vector3(-1.35, 0, -0.9)
	ref.root.rotation.y = 0.45
	var s = Models.Shape.new()
	C.b(s, Vector3(0, -0.62, 0), Vector3(0.045, 0.75, 0.045), Color("#f4f1ea"))
	for i in 3:
		for j in 3:
			C.b(s, Vector3(0.12 + i * 0.17, -0.72 - j * 0.13, 0), Vector3(0.17, 0.13, 0.04), Color("#ff3b30") if (i + j) % 2 == 0 else Color("#ffd23f"))
	var flag: MeshInstance3D = C.part(ref.r[1], Vector3.ZERO, s)
	for f in 30:
		var t := f / 10.0
		var up: float = K.key(t, [[0.1, 0.0], [0.4, 1.0], [2.0, 1.0], [2.3, 0.0]])
		ref.r[0].rotation = Vector3(0, 0, -3.0 * up)
		ref.r[1].rotation = Vector3(0, 0, -0.12 * up)
		flag.rotation.y = 0.25 * sin(t * 16.0) * clampf(1.2 - t, 0.0, 1.0)
		ref.l[0].rotation = Vector3(-1.4 * up, 0, 0.1)
		ref.head.rotation.y = 0.5
		# He hears his name, turns round, a hand on his heart.
		O.root.rotation.y = K.key(t, [[0.5, 3.7], [0.8, 5.1], [1.2, 5.1], [1.5, 5.75]])
		O.head.rotation = Vector3(0, K.key(t, [[0.4, 0.0], [0.7, 0.6], [1.3, 0.0]]), K.key(t, [[1.4, 0.0], [1.7, -0.14]]))
		var me: float = K.key(t, [[1.3, 0.0], [1.6, 1.0]])
		O.hip.position.y = 0.82
		# A hand held out to the linesman, the other on his chest.
		O.r[0].rotation = Vector3(0, 0, -0.35 - 0.95 * me - 0.1 * me * sin(t * 9.0))
		O.r[1].rotation = Vector3(0, 0, -0.15 * me)
		O.l[0].rotation = Vector3(-0.75 * me, 0, 0.35)
		O.l[1].rotation = Vector3(-0.9 * me, 0, -1.3 * me)
		if m.test and f % 10:
			continue
		await K.shoot(k, k.ac, m.out + "a_%02d.png" % f)
		if f in [0, 13]:
			await K.background(k, [O.root, ref.root], m.out + "bg_%02d.png" % f)
