extends "res://scripts/film_tt.gd"
## The New Year reel's Maluch (F 2026-12-24: a small, funny, colourful Polish car instead of the coupe): red
## with a white roof and chrome bumpers, fairy lights round every edge, and on its roof rack the tree and a
## Warsaw boar in a party hat with a big bottle of bubbly, whose cork flies at midnight. For videos only: a reel's rig calls `make()`, no player builds it.
## No maker's badge; the plate is the year.
##
## Shape and outlines were measured from photos of the real car: 3.05 long with its bumpers, 1.37 wide, 1.30
## high, 1.84 between the axles. Built as film_tt.gd is: one shell, its windows and lamps are outlines in
## film_maluch.gdshader. Metres, the front is -Z.

const Boar := preload("res://scripts/boar_models.gd")
const CAR_SHADER := preload("res://shaders/film_maluch.gdshader")
const AXLE_AT := 0.92
const WHEEL := 0.262
const NOSE_Z := -1.335
const TAIL_Z := 1.565
const FLOOR_Y := 0.185
const WAIST := 0.838
const GUTTER := 1.222
const ROOF_HALF := 0.578
const RACK_Y := 1.345

const HALF_WIDTH := [Vector2(-1.335, 0.655), Vector2(-1.0, 0.672), Vector2(-0.6, 0.684), Vector2(0.9, 0.686), Vector2(1.565, 0.668)]
## The middle line over the car, nose to tail; the wall's top edge follows it down at both ends.
const OVER_LINE := [Vector2(-1.335, 0.648), Vector2(-1.315, 0.664), Vector2(-1.25, 0.688), Vector2(-1.10, 0.722), Vector2(-0.90, 0.757), Vector2(-0.70, 0.787), Vector2(-0.655, 0.795),
		Vector2(-0.640, 0.806), Vector2(-0.225, 1.222), Vector2(-0.195, 1.243), Vector2(-0.12, 1.263), Vector2(0.0, 1.283), Vector2(0.2, 1.298), Vector2(0.45, 1.303), Vector2(0.75, 1.290),
		Vector2(0.92, 1.262), Vector2(0.975, 1.238), Vector2(1.0, 1.217), Vector2(1.487, 0.729), Vector2(1.503, 0.716), Vector2(1.565, 0.704)]
const EDGE := [Vector2(-1.335, 0.638), Vector2(-1.25, 0.656), Vector2(-1.0, 0.704), Vector2(-0.72, 0.762), Vector2(-0.655, 0.782), Vector2(-0.60, 0.826), Vector2(-0.56, 0.838),
		Vector2(1.355, 0.838), Vector2(1.375, 0.828), Vector2(1.48, 0.722), Vector2(1.503, 0.704), Vector2(1.565, 0.694)]
const FRONT_IN := [Vector2(0.185, 0.090), Vector2(0.25, 0.045), Vector2(0.36, 0.012), Vector2(0.44, 0.006), Vector2(0.60, 0.004), Vector2(0.622, 0.0), Vector2(0.65, 0.004)]
const REAR_IN := [Vector2(0.185, 0.120), Vector2(0.27, 0.055), Vector2(0.40, 0.008), Vector2(0.55, 0.0), Vector2(0.68, 0.010), Vector2(0.71, 0.016)]
const SIDE_IN := [Vector2(0.185, 0.050), Vector2(0.215, 0.030), Vector2(0.235, 0.012), Vector2(0.36, 0.004), Vector2(0.50, 0.0), Vector2(0.655, 0.0), Vector2(0.668, 0.009), Vector2(0.75, 0.013),
		Vector2(0.80, 0.019), Vector2(0.84, 0.028)]


static func make(load_id := "tree", studio := false) -> Node3D:
	var car := Dancing.new()
	car.axles = Vector2(-AXLE_AT, AXLE_AT)
	car.tyre = WHEEL
	car.track = 0.58
	car.paint = ShaderMaterial.new()
	car.paint.shader = CAR_SHADER
	car.paint.set_shader_parameter(&"studio", 1.0 if studio else 0.0)
	car.mirror_sky([])
	car.body = Node3D.new()
	car._ride.add_child(car.body)
	car.add(_body_mesh(), car.paint, car.body)
	var parts := new()
	parts.brightwork()
	car.add(parts.mesh(true), car.paint, car.body)
	for z: float in [-AXLE_AT, AXLE_AT]:
		for side: float in [-1.0, 1.0]:
			var turning := new()
			turning.pressed_wheel(side)
			var hub := Node3D.new()
			hub.position = Vector3(0.0, WHEEL, z)
			car._ride.add_child(hub)
			car.hubs.append(hub)
			car.add(turning.mesh(true), car.paint, hub)
	if load_id != "":
		var solid := new()
		var bulbs: Array = [new(), new()]
		solid.roof_load(bulbs)
		solid.fairy_lights(bulbs)
		solid.wreath(bulbs)
		car.add(solid.mesh(true), Models.material(), car.body)
		for b: RefCounted in bulbs:
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
			car.lamps.append(m)
			car.add(b.mesh(), m, car.body).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		car.carry(load_id)
		var halo := OmniLight3D.new()
		halo.light_color = Color("#ffcf8a")
		halo.light_energy = 0.45
		halo.omni_range = 2.8
		halo.position = Vector3(1.25, 2.05, -0.95)  # on the boar's face
		car.body.add_child(halo)
	if not studio:
		var under: Node3D = (load("res://scripts/film_party.gd") as GDScript).call("shade", Vector2(2.5, 4.5), 1.0)
		under.position.y = 0.03
		car._ride.add_child(under)
	# Old Polish plates: white letters on black.
	for row: Array in [["WA", Vector3(0.0, 0.618, 1.590), 0.0], ["2027", Vector3(0.0, 0.523, 1.590), 0.0], [PLATE_TEXT, Vector3(0.0, 0.292, -1.424), PI]]:
		var words := Label3D.new()
		words.text = row[0]
		words.font = FONT
		words.font_size = 72
		words.pixel_size = 0.00125
		words.modulate = Color("#f2f1ea")
		words.outline_size = 0
		words.shaded = false
		words.alpha_cut = Label3D.ALPHA_CUT_DISCARD
		words.position = row[1]
		words.rotation.y = row[2]
		car.body.add_child(words)
	return car


## Dances on its springs to the reel's 120 BPM, and the boar with it.
class Dancing extends Turning:
	## Where the bottle lies: its foot, the way its neck points.
	const FOOT := Vector3(0.30, RACK_Y + 0.115, 0.36)
	const TILT := 0.50
	const BOAR := 0.60
	const NAPE := Vector3(0.0, 0.72, -0.30)
	var body: Node3D
	var boar: Node3D
	var head: Node3D
	var bottle_at: Node3D
	var cork: Node3D
	var foam: MultiMesh
	## How much it bounces: 1 standing at the party, less on the move.
	var dance := 0.35
	## The side the boar looks to: 1 the car's right, -1 its left.
	var looks := 1.0
	## The second of the car's own clock the cork flies; below -50 it stays in.
	var pop := -99.0

	func lift_wing(_out: float) -> void:
		pass

	## `what`: "tree" the boar with its bottle, anything else a bigger bottle alone.
	func carry(what: String) -> void:
		var film := load("res://scripts/film_maluch.gd") as GDScript
		var glass: RefCounted = film.new()
		glass.bottle(1.0 if what == "tree" else 1.5)
		var lie := Node3D.new()
		lie.position = FOOT if what == "tree" else Vector3(0.0, RACK_Y + 0.17, 0.34)
		lie.basis = Basis(Vector3.RIGHT, TILT) if what == "tree" else Basis(Vector3.RIGHT, 0.42)
		body.add_child(lie)
		bottle_at = lie
		add(glass.mesh(true), Models.material(), lie)
		cork = Node3D.new()
		lie.add_child(cork)
		var stopper: RefCounted = film.new()
		stopper.stopper(1.0 if what == "tree" else 1.5)
		add(stopper.mesh(true), Models.material(), cork)
		var drop := SphereMesh.new()
		drop.radius = 1.0
		drop.height = 2.0
		drop.radial_segments = 10
		drop.rings = 6
		var white := StandardMaterial3D.new()
		white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		white.albedo_color = Color("#f3e6c4")
		foam = MultiMesh.new()
		foam.transform_format = MultiMesh.TRANSFORM_3D
		foam.mesh = drop
		foam.instance_count = 150
		var spray := MultiMeshInstance3D.new()
		spray.multimesh = foam
		spray.material_override = white
		spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lie.add_child(spray)
		_uncork(-1.0)
		if what != "tree":
			return
		boar = Node3D.new()
		boar.scale = Vector3.ONE * BOAR
		body.add_child(boar)
		var trunk: RefCounted = film.new()
		trunk.boar_part(false)
		add(trunk.mesh(true), Models.material(), boar)
		head = Node3D.new()
		head.position = NAPE
		boar.add_child(head)
		var face: RefCounted = film.new()
		face.boar_part(true)
		face.party_hat()
		add(face.mesh(true), Models.material(), head)

	## `since` seconds after the cork went: it flies on along the neck, turning, with a fan of foam behind it.
	func _uncork(since: float) -> void:
		cork.visible = since < 2.5
		var down := lifted().inverse() * Vector3.DOWN
		if since > 0.0:
			cork.position = Vector3(0.0, 0.0, -13.0 * since) + down * 3.0 * since * since
			cork.rotation = Vector3(9.0 * since, 0.0, 5.0 * since)
		for i in foam.instance_count:
			var born := 0.006 * i
			var age := since - born
			if age <= 0.0 or age > 0.9:
				foam.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3.ZERO))
				continue
			var turn := i * 2.399963
			var wide := 0.9 * sqrt(fposmod(i * 0.618034, 1.0))
			var fast := lerpf(7.5, 3.0, float(i) / foam.instance_count)
			var at := Vector3(cos(turn) * wide, sin(turn) * wide, -fast) * age + down * 3.6 * age * age
			var r := lerpf(0.014, 0.036, fposmod(i * 0.371, 1.0)) * (1.0 - smoothstep(0.55, 0.9, age))
			foam.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * maxf(r, 0.0001)), Vector3(0.0, 0.0, -0.95) + at))

	func lifted() -> Basis:
		return Basis(Vector3.RIGHT, TILT)

	func _process(dt: float) -> void:
		super(dt)
		if foam != null:
			_uncork(_time - pop if pop > -50.0 else -1.0)
		var beat := fposmod(_time, 0.5) / 0.5
		var hop := absf(sin(PI * beat))
		var sway := sin(TAU * _time)
		body.position.y = 0.034 * dance * (hop - 0.5)
		body.rotation = Vector3(0.012 * dance * cos(TAU * _time * 2.0), 0.0, 0.030 * dance * sway)
		if boar != null:  # treads from side to side and nods on the beat
			boar.rotation = Vector3(0.0, -0.30 * looks, 0.05 * sway)
			boar.position = Vector3(0.20 * looks, RACK_Y - 0.01 + 0.02 * hop, -0.02)
			bottle_at.position.x = -0.31 * looks  # behind the boar, so its face is free
			head.rotation = Vector3(-0.10 + 0.20 * hop, -0.42 * looks + 0.10 * sway, 0.12 * sway)


# ---- the shell ----

## The outline from above, right half, nose to tail, evenly spaced: [x, z, metres from the nose].
static func _outline() -> Array[Vector3]:
	var dense: Array[Vector2] = []
	const ROUND := 0.42
	for i in 401:
		var a := i / 400.0 * PI * 0.5
		var x := pow(sin(a), ROUND)
		dense.append(Vector2(HALF_WIDTH[1].y * x, NOSE_Z + 0.27 * (1.0 - pow(cos(a), ROUND)) + 0.012 * x * x))
	var z := NOSE_Z + 0.282
	while z < TAIL_Z - 0.20:
		dense.append(Vector2(_curve(HALF_WIDTH, z), z))
		z += 0.01
	for i in range(400, -1, -1):
		var a := i / 400.0 * PI * 0.5
		dense.append(Vector2(_curve(HALF_WIDTH, TAIL_Z - 0.20) * pow(sin(a), 0.36), TAIL_Z - 0.20 * (1.0 - pow(cos(a), 0.36))))
	var out: Array[Vector3] = [Vector3(dense[0].x, dense[0].y, 0.0)]
	const STEP := 0.0125
	var gone := 0.0
	var due := STEP
	for i in range(1, dense.size()):
		var part := dense[i].distance_to(dense[i - 1])
		while part > 0.0 and gone + part >= due:
			var p := dense[i - 1].lerp(dense[i], (due - gone) / part)
			out.append(Vector3(p.x, p.y, due))
			due += STEP
		gone += part
	out.append(Vector3(0.0, TAIL_Z, gone))
	return out


static func _side(plan: Array[Vector3], i: int, y: float) -> Vector3:
	var p := plan[i]
	var a := plan[maxi(i - 2, 0)]
	var b := plan[mini(i + 2, plan.size() - 1)]
	var along := Vector2(b.x - a.x, b.y - a.y).normalized()
	var out := Vector2(along.y, -along.x)
	if i == 0:
		out = Vector2(0, -1)
	elif i == plan.size() - 1:
		out = Vector2(0, 1)
	var end := smoothstep(0.10, 0.85, absf(out.y))
	var inset := lerpf(_curve(SIDE_IN, y), _curve(FRONT_IN if p.y < 0.0 else REAR_IN, y), end)
	var ring := Vector2(p.y - (-AXLE_AT if p.y < 0.0 else AXLE_AT), maxf(y - WHEEL, 0.0)).length()
	inset -= 0.024 * smoothstep(0.375, 0.335, ring) * (1.0 - end)
	return Vector3(maxf(p.x - out.x * inset, 0.0), y, p.y - out.y * inset)


static func _body_mesh() -> ArrayMesh:
	var plan := _outline()
	const UP := 52
	var walls: Array[PackedVector3Array] = []
	var tops: Array[PackedVector3Array] = []
	for i in plan.size():
		var row := PackedVector3Array()
		var edge := _curve(EDGE, plan[i].y)
		for j in UP + 1:
			row.append(_side(plan, i, lerpf(FLOOR_Y, edge, j / float(UP))))
		walls.append(row)
		tops.append(_over(row[UP]))
	var out := {"pos": PackedVector3Array(), "nrm": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(), "ids": PackedInt32Array()}
	_sheet(out, walls, plan, plan[-1].z, 0.0)
	_sheet(out, tops, plan, plan[-1].z, 1.0)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = out["pos"]
	a[Mesh.ARRAY_NORMAL] = out["nrm"]
	a[Mesh.ARRAY_TEX_UV] = out["uv"]
	a[Mesh.ARRAY_TEX_UV2] = out["uv2"]
	a[Mesh.ARRAY_INDEX] = out["ids"]
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return made


## The flank's half width at a height over the waist: the windows lean in to the gutter.
static func _lean(foot: float, y: float) -> float:
	return foot - (foot - ROOF_HALF) * clampf((y - WAIST) / (GUTTER - WAIST), 0.0, 1.2)


## From the wall's edge up the leaning side, round the crease and over to the middle. Each stretch has its own
## share of the points, so the pillars' creases run along the mesh and stay sharp.
static func _over(s: Vector3) -> PackedVector3Array:
	const LEAN := 20
	const BEND := 8
	const ACROSS := 16
	var high := maxf(_curve(OVER_LINE, s.z), s.y + 0.006)
	var rise := high - s.y
	var crown := minf(0.050, rise * 0.55)
	var top := high - crown
	var flat := 1.0 - smoothstep(0.03, 0.12, rise)  # the bonnet and the tail's ledge: only a soft shoulder
	var x := lerpf(_lean(s.x, top), maxf(s.x - 0.045, s.x * 0.9), flat)
	var corner := Vector2(x, top)
	var from := Vector2(s.x, s.y)
	var r := minf(0.028, (corner - from).length() * 0.5)
	var a := corner + (from - corner).normalized() * r
	var b := corner + Vector2(-minf(r, x), crown * r / maxf(x, 0.01))
	var row := PackedVector3Array()
	for j in LEAN:
		var p := from.lerp(a, j / float(LEAN))
		row.append(Vector3(p.x, p.y, s.z))
	for j in BEND:
		var t := j / float(BEND)
		var p := a.lerp(corner, t).lerp(corner.lerp(b, t), t)
		row.append(Vector3(p.x, p.y, s.z))
	for j in ACROSS + 1:
		var q := b.x * (1.0 - j / float(ACROSS))
		var share := q / maxf(b.x, 0.001)
		row.append(Vector3(q, lerpf(high, b.y, share * share), s.z))
	return row


# ---- the parts ----

func brightwork() -> void:
	var plan := _outline()
	var chrome := _metal("#e6e9ec", 1.0)
	var rubber := fixed(Color("#101114"))
	var dark := fixed(Color("#07080a"))
	for end: float in [-1.0, 1.0]:
		_chrome_bumper(plan, end, chrome, rubber)
	for side: float in [-1.0, 1.0]:
		xform.basis = Basis.from_scale(Vector3(side, 1, 1))
		for axle: float in [-AXLE_AT, AXLE_AT]:
			_arch_well(axle, dark)
		# The mirror: a round-cornered chrome cup on a stalk.
		tube(Vector3(0.665, 0.875, -0.46), Vector3(0.735, 0.935, -0.475), 0.010, chrome, 8)
		var c := Vector3(0.770, 0.965, -0.480)
		turn_z(c, [Vector2(-0.030, 0.012), Vector2(-0.024, 0.044), Vector2(0.0, 0.062), Vector2(0.026, 0.066), Vector2(0.030, 0.062)], chrome, 24, Vector2(1.18, 0.82))
		turn_z(c, [Vector2(0.027, 0.062), Vector2(0.026, 0.0)], _metal("#8fa0ad", 1.0), 24, Vector2(1.18, 0.82))
		# The door's handle and the wiper.
		box(Vector3(0.686, 0.735, 0.315), Vector3(0.022, 0.036, 0.135), rubber, true)
		box(Vector3(0.698, 0.735, 0.318), Vector3(0.012, 0.016, 0.100), chrome, true)
	xform = Transform3D.IDENTITY
	for x: float in [-0.36, 0.12]:
		var on := func(px: float, y: float) -> Vector3: return Vector3(px, y, -0.640 + (y - 0.806) * 0.9976 - 0.028 - 0.02 * (1.0 - px * px))
		tube(on.call(x, 0.815), on.call(x + 0.26, 0.905), 0.0065, chrome, 5)
		tube(on.call(x + 0.05, 0.862), on.call(x + 0.44, 0.925), 0.0060, rubber, 4)
	# The filler cap, on the left; the engine lid's two black grilles, its latch, the exhaust.
	turn(Vector3(-0.700, 0.588, 0.55), [Vector2(-0.012, 0.0), Vector2(-0.012, 0.030), Vector2(-0.002, 0.044), Vector2(0.02, 0.046)] as Array[Vector2], [rubber, rubber, rubber], 24)
	var lid := func(x: float, y: float, off: float) -> Vector3: return Vector3(x, y, 1.0 + (1.217 - y) * 0.998) + Vector3(0, 0.7, 0.7) * off
	for sgn: float in [-1.0, 1.0]:
		var q: Array[Vector3] = [lid.call(0.150 * sgn, 0.880, 0.0), lid.call(0.420 * sgn, 0.880, 0.0), lid.call(0.440 * sgn, 0.815, 0.0), lid.call(0.150 * sgn, 0.815, 0.0)]
		var up := Vector3(0, 0.018, 0.018)
		quad(q[0] + up * 0.4, q[1] + up * 0.4, q[2] + up, q[3] + up, rubber, Vector3(0, 1, 1))
		for k in 4:
			var n := (k + 1) % 4
			quad(q[k], q[n], q[n] + up * (0.4 if n < 2 else 1.0), q[k] + up * (0.4 if k < 2 else 1.0), rubber, (q[k] + q[n]) * 0.5 - (q[0] + q[2]) * 0.5)
		for k in 5:
			var y := 0.822 + 0.012 * k
			quad(lid.call(0.165 * sgn, y, 0.030), lid.call(0.425 * sgn, y, 0.030), lid.call(0.425 * sgn, y + 0.004, 0.028), lid.call(0.165 * sgn, y + 0.004, 0.028), dark, Vector3(0, 1, 1))
	box(lid.call(0.0, 0.875, 0.012), Vector3(0.036, 0.060, 0.045), rubber, true)
	turn_z(Vector3(0.33, 0.215, 1.54), [Vector2(-0.10, 0.026), Vector2(0.075, 0.026), Vector2(0.075, 0.020), Vector2(0.0, 0.019)], _metal("#9a9da2", 0.5), 16)
	# Plates.
	box(Vector3(0.0, 0.572, 1.574), Vector3(0.292, 0.215, 0.020), _metal("#c4c8cc", 0.7), true)
	box(Vector3(0.0, 0.572, 1.579), Vector3(0.276, 0.199, 0.018), rubber, true)
	box(Vector3(0.0, 0.292, -1.408), Vector3(0.500, 0.112, 0.018), _metal("#c4c8cc", 0.7), true)
	box(Vector3(0.0, 0.292, -1.413), Vector3(0.486, 0.098, 0.018), rubber, true)


## Like `turn`, about the Z axis; `squash` makes it oval.
func turn_z(c: Vector3, profile: Array[Vector2], f: Array, sides: int, squash := Vector2.ONE) -> void:
	var first := pos.size()
	for i in profile.size() - 1:
		for k in sides:
			var at := func(p: Vector2, n: int) -> Vector3:
				return c + Vector3(cos(TAU * n / sides) * p.y * squash.x, sin(TAU * n / sides) * p.y * squash.y, p.x)
			var p: Vector2 = profile[i]
			var q: Vector2 = profile[i + 1]
			var lie := Vector3(cos(TAU * (k + 0.5) / sides), sin(TAU * (k + 0.5) / sides), 0.0)
			var n := lie * (q.x - p.x) + Vector3(0, 0, p.y - q.y)
			quad(at.call(p, k), at.call(p, k + 1), at.call(q, k + 1), at.call(q, k), f, n)
	smooth_from(first)


## A chrome bar round the corner, rolled at both edges, with two rubber buffers.
func _chrome_bumper(plan: Array[Vector3], end: float, chrome: Array, rubber: Array) -> void:
	var low := 0.352 if end < 0.0 else 0.345
	var high := 0.428 if end < 0.0 else 0.435
	var stop := -1.115 if end < 0.0 else 1.30
	var profile := [Vector2(low, 0.030), Vector2(low + 0.006, 0.052), Vector2(low + 0.020, 0.066), Vector2((low + high) * 0.5, 0.071), Vector2(high - 0.020, 0.066), Vector2(high - 0.006, 0.052), Vector2(high, 0.030)]
	var first := pos.size()
	var last: Array[Vector3] = []
	for i in plan.size():
		var k := i if end < 0.0 else plan.size() - 1 - i
		if plan[k].y * end < stop * end:
			break
		if i % 2 == 1:
			continue
		var p := plan[k]
		var a := plan[clampi(k - 2, 0, plan.size() - 1)]
		var b := plan[clampi(k + 2, 0, plan.size() - 1)]
		var along := Vector2(b.x - a.x, b.y - a.y).normalized()
		var out := Vector3(along.y, 0.0, -along.x) if p.x > 0.01 else Vector3(0, 0, end)
		var close := smoothstep(0.0, 0.05, absf(p.y - stop))
		var row: Array[Vector3] = []
		for q: Vector2 in profile:
			row.append(Vector3(p.x, lerpf((low + high) * 0.5, q.x, 0.55 + 0.45 * close), p.y) + out * lerpf(0.012, q.y, 0.35 + 0.65 * close))
		if not last.is_empty():
			for j in row.size() - 1:
				for sgn: float in [-1.0, 1.0]:
					var m := Vector3(sgn, 1, 1)
					quad(last[j] * m, row[j] * m, row[j + 1] * m, last[j + 1] * m, chrome, (out + Vector3.UP * ((j - 2.5) * 0.35)) * m)
		last = row
	smooth_from(first)
	for sgn: float in [-1.0, 1.0]:
		box(Vector3(0.36 * sgn, (low + high) * 0.5, end * (absf(NOSE_Z if end < 0.0 else TAIL_Z) + 0.066)), Vector3(0.050, 0.098, 0.034), rubber, true)


func _arch_well(axle: float, dark: Array) -> void:
	const R := 0.292
	for i in 40:
		var u := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.30, PI + 0.30, i / 40.0))
		var v := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.30, PI + 0.30, (i + 1) / 40.0))
		var hub := Vector3(0, WHEEL, axle)
		var lip := [Color("#ffffff"), Vector2(PART_LIP, 1.0)]
		quad(hub + u * (R + 0.012) + Vector3.RIGHT * 0.704, hub + v * (R + 0.012) + Vector3.RIGHT * 0.704, hub + v * R + Vector3.RIGHT * 0.698, hub + u * R + Vector3.RIGHT * 0.698, lip, Vector3.RIGHT)
		quad(hub + u * R + Vector3.RIGHT * 0.698, hub + v * R + Vector3.RIGHT * 0.698, hub + v * R + Vector3.RIGHT * 0.40, hub + u * R + Vector3.RIGHT * 0.40, dark, -u)
		tri(hub + Vector3.RIGHT * 0.40, hub + u * R + Vector3.RIGHT * 0.40, hub + v * R + Vector3.RIGHT * 0.40, dark, Vector3.RIGHT)


## The shader's name for "painted as the body is".
const PART_LIP := 6.0


## A silver steel wheel: a ring of slots, a pressed dish, four nuts and a chrome cap.
func pressed_wheel(side: float) -> void:
	xform.basis = Basis.from_scale(Vector3(side, 1, 1))
	var silver := _metal("#c3c8cd", 0.35)
	var bright := _metal("#eef1f3", 1.0)
	var tyre_ink := fixed(Color("#1b1b1e"))
	var groove := fixed(Color("#0b0b0d"))
	var w := 0.074
	var c := Vector3(0.590, 0, 0)
	var first := pos.size()
	turn(c, [Vector2(-w, 0), Vector2(-w, WHEEL - 0.03), Vector2(-w * 0.8, WHEEL - 0.005), Vector2(-0.024, WHEEL), Vector2(-0.018, WHEEL), Vector2(0.018, WHEEL), Vector2(0.024, WHEEL), Vector2(w * 0.8, WHEEL - 0.005),
			Vector2(w, WHEEL - 0.028), Vector2(w + 0.004, 0.205), Vector2(w - 0.002, 0.172), Vector2(w - 0.010, 0.166)] as Array[Vector2],
			[groove, tyre_ink, tyre_ink, groove, tyre_ink, groove, tyre_ink, tyre_ink, tyre_ink, tyre_ink, groove], 48)
	turn(c, [Vector2(w - 0.012, 0.168), Vector2(w + 0.006, 0.166), Vector2(w + 0.006, 0.158), Vector2(w - 0.012, 0.151), Vector2(w - 0.036, 0.146), Vector2(w - 0.040, 0.128), Vector2(w - 0.022, 0.112),
			Vector2(w - 0.004, 0.092), Vector2(w - 0.002, 0.070), Vector2(w - 0.014, 0.056), Vector2(w - 0.014, 0.0)] as Array[Vector2],
			[bright, bright, silver, silver, silver, silver, silver, silver, silver, silver], 48)
	smooth_from(first)
	turn(c, [Vector2(w - 0.014, 0.036), Vector2(w + 0.006, 0.034), Vector2(w + 0.016, 0.022), Vector2(w + 0.018, 0.0)] as Array[Vector2], [bright, bright, bright], 24)
	for k in 8:
		var o := Vector3.UP.rotated(Vector3.RIGHT, TAU * k / 8.0)
		var e := Vector3.RIGHT.cross(o)
		var m := c + o * 0.121 + Vector3.RIGHT * (w - 0.0285)
		for n in 10:
			var p := func(j: int) -> Vector3: return m + e * cos(TAU * j / 10.0) * 0.026 + (o + Vector3.LEFT * 0.75) * sin(TAU * j / 10.0) * 0.009
			tri(m, p.call(n), p.call(n + 1), groove, Vector3.RIGHT)
	for k in 4:
		var o := Vector3.UP.rotated(Vector3.RIGHT, TAU * (k + 0.5) / 4.0)
		turn(c + o * 0.050, [Vector2(w - 0.016, 0.010), Vector2(w - 0.004, 0.009), Vector2(w - 0.003, 0.0)] as Array[Vector2], [bright, bright], 6)
	xform = Transform3D.IDENTITY


# ---- what it carries ----

## The classic rack of crossed bars, the bathtub across its front and the tree behind it.
func roof_load(bulbs: Array) -> void:
	var steel := fixed(Color("#c9ced4"))
	for z: float in [-0.20, 0.17, 0.80]:
		tube(Vector3(-0.60, RACK_Y - 0.012, z), Vector3(0.60, RACK_Y - 0.012, z), 0.011, steel, 6)
		for sgn: float in [-1.0, 1.0]:
			tube(Vector3(0.60 * sgn, RACK_Y - 0.012, z), Vector3(0.590 * sgn, 1.225, z), 0.011, steel, 6)
	for sgn: float in [-1.0, 1.0]:
		tube(Vector3(0.60 * sgn, RACK_Y - 0.012, -0.20), Vector3(0.60 * sgn, RACK_Y - 0.012, 0.80), 0.011, steel, 6)
	spruce(bulbs, Vector3(0.0, 1.635, 0.42), Vector3(0.0, 1.47, 2.20), 1.72, 0.80, false)
	var rope := fixed(Color("#e8d9a8"))
	for z: float in [0.60, 0.98]:
		var r := lerpf(0.66, 0.16, pow((z - 0.42) / 1.72, 0.9)) * 0.80
		var y0 := 1.635 - (z - 0.42) * 0.093
		var line: Array[Vector3] = [Vector3(-0.60, RACK_Y, z)]
		for i in 13:
			var a := lerpf(PI * 0.96, PI * 0.04, i / 12.0)
			line.append(Vector3(cos(a) * r, y0 + sin(a) * r * 0.68, z))
		line.append(Vector3(0.60, RACK_Y, z))
		for i in line.size() - 1:
			tube(line[i], line[i + 1], 0.010, rope, 5)


## Rings of points joined into a smooth skin: [centre, half along x, half along z].
func _rings(rows: Array, inks: Array, sides: int, inward := false) -> void:
	for i in rows.size() - 1:
		var first := pos.size()
		for k in sides:
			var at := func(row: Array, n: int) -> Vector3:
				var a := TAU * n / sides
				return (row[0] as Vector3) + Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.72) * float(row[1]), 0.0, signf(sin(a)) * pow(absf(sin(a)), 0.86) * float(row[2]))
			var p: Array = rows[i]
			var q: Array = rows[i + 1]
			var a: Vector3 = at.call(p, k)
			var c: Vector3 = at.call(q, k + 1)
			var u: Vector3 = at.call(p, k + 1) - a
			var n := u.cross(at.call(q, k) as Vector3 - a)
			var out := (a + c) * 0.5 - ((p[0] as Vector3) + (q[0] as Vector3)) * 0.5
			if n.dot(out + Vector3.UP * 0.001) < 0.0:
				n = -n
			quad(a, at.call(p, k + 1), c, at.call(q, k), inks[i], -n if inward else n)
		smooth_from(first)


## A magnum of bubbly along -Z from its foot: green glass, a cream label, gold foil. No maker's name.
func bottle(big: float) -> void:
	var glass := [Color("#14502c"), Vector2(Models.HERO, 1.3)]
	var foil := [Color("#d9a52c"), Vector2(Models.HERO, 1.0)]
	var label := [Color("#efe6cf"), Vector2(Models.HERO, 0.3)]
	var band := [Color("#b8231d"), Vector2(Models.HERO, 0.4)]
	var row := func(z: float, r: float) -> Array: return [-z * big, r * big]
	_lathe([row.call(0.0, 0.085), row.call(0.012, 0.118), row.call(0.13, 0.122)], glass)
	_lathe([row.call(0.13, 0.124), row.call(0.15, 0.124)], foil)
	_lathe([row.call(0.15, 0.1245), row.call(0.40, 0.1245)], label)
	_lathe([row.call(0.24, 0.1255), row.call(0.31, 0.1255)], band)
	_lathe([row.call(0.40, 0.124), row.call(0.42, 0.124)], foil)
	_lathe([row.call(0.42, 0.122), row.call(0.50, 0.120), row.call(0.57, 0.104), row.call(0.64, 0.076), row.call(0.70, 0.056)], glass)
	_lathe([row.call(0.70, 0.058), row.call(0.80, 0.050), row.call(0.91, 0.047), row.call(0.915, 0.056), row.call(0.945, 0.056), row.call(0.95, 0.044), row.call(0.951, 0.0)], foil)


## The cork and its wire cage, on the end of the neck.
func stopper(big: float) -> void:
	var cork := [Color("#c99a62"), Vector2(Models.HERO, 0.2)]
	_lathe([[-0.935 * big, 0.036 * big], [-0.985 * big, 0.038 * big], [-0.99 * big, 0.058 * big], [-1.025 * big, 0.060 * big], [-1.045 * big, 0.040 * big], [-1.046 * big, 0.0]], cork)
	_lathe([[-1.030 * big, 0.050 * big], [-1.050 * big, 0.034 * big], [-1.052 * big, 0.0]], [Color("#d6d9de"), Vector2(Models.HERO, 1.0)])


## A turned shape along Z: [z, radius] rows.
func _lathe(rows: Array, ink: Array) -> void:
	const SIDES := 28
	var first := pos.size()
	for i in rows.size() - 1:
		for k in SIDES:
			var at := func(r: Array, n: int) -> Vector3: return Vector3(cos(TAU * n / SIDES) * float(r[1]), sin(TAU * n / SIDES) * float(r[1]), r[0])
			var a := TAU * (k + 0.5) / SIDES
			var slope := (float(rows[i][1]) - float(rows[i + 1][1])) / maxf(float(rows[i][0]) - float(rows[i + 1][0]), 0.0001)
			quad(at.call(rows[i], k), at.call(rows[i], k + 1), at.call(rows[i + 1], k + 1), at.call(rows[i + 1], k), ink, Vector3(cos(a), sin(a), -slope).normalized())
	smooth_from(first)


## The game's own boar (boar_models.gd) taken apart at the nape, so its head can turn: self-lit like the rest
## of the load, because a small lamp near many others is dropped from shot to shot.
func boar_part(front: bool) -> void:
	var a: Array = Boar.mesh().surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var ids: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var shift := Dancing.NAPE if front else Vector3.ZERO
	for i in range(0, ids.size(), 3):
		var k := ids[i]
		var bone := int(uv[k].y + 0.5)
		if (bone == Boar.HEAD or bone == Boar.EAR) == front:
			tri(v[k] - shift, v[ids[i + 1]] - shift, v[ids[i + 2]] - shift, [Color(minf(c[k].r * 1.28, 1.0), minf(c[k].g * 1.25, 1.0), minf(c[k].b * 1.20, 1.0)), Vector2(Models.HERO, 0.3)], n[k])


## A tall paper cone in gold and red with a pompom, between the ears.
func party_hat() -> void:
	var foot := Vector3(0.05, 1.03, -0.50) - Dancing.NAPE
	var tip := foot + Vector3(0.05, 0.46, 0.06)
	var gold := [Color("#e8b02e"), Vector2(Models.HERO, 0.8)]
	var red := [Color("#d3241d"), Vector2(Models.HERO, 0.5)]
	const SIDES := 24
	for i in 6:
		for k in SIDES:
			var at := func(row: int, m: int) -> Vector3:
				var t := row / 6.0
				var r := 0.165 * (1.0 - t) + 0.004
				return foot.lerp(tip, t) + Vector3(cos(TAU * m / SIDES) * r, 0.0, sin(TAU * m / SIDES) * r)
			var o := TAU * (k + 0.5) / SIDES
			quad(at.call(i, k), at.call(i, k + 1), at.call(i + 1, k + 1), at.call(i + 1, k), gold if (i + k / 4) % 2 == 0 else red, Vector3(cos(o), 0.35, sin(o)))
	var fluff := [Color("#efe9dc"), Vector2(Models.HERO, 0.5)]
	for k in 12:
		_ball(foot + Vector3(cos(TAU * k / 12.0), 0.0, sin(TAU * k / 12.0)) * 0.165, 0.040, fluff)
	_ball(tip, 0.075, fluff)


## Big coloured lamps on a wire: along the gutter, down the pillars, round the bonnet and the waist.
func fairy_lights(bulbs: Array) -> void:
	var lines: Array = []
	for sgn: float in [-1.0, 1.0]:
		var edge: Array[Vector3] = []
		for i in 90:
			var z := lerpf(-0.645, 1.490, i / 89.0)
			var top := _curve(OVER_LINE, z) - 0.050
			edge.append(Vector3((_lean(0.684, top) + 0.012) * sgn, maxf(top, 0.76) + 0.012, z))
		lines.append(edge)
		var waist: Array[Vector3] = []
		for i in 90:
			var z := lerpf(-1.05, 1.46, i / 89.0)
			waist.append(Vector3((_curve(HALF_WIDTH, z) + 0.012) * sgn, 0.648 - 0.050 * absf(sin(PI * (z + 1.05) / 0.4183)), z))
		lines.append(waist)
	var brow: Array[Vector3] = []
	for i in 40:
		var x := lerpf(-0.575, 0.575, i / 39.0)
		brow.append(Vector3(x, 1.232 - 0.05 * x * x * 3.0, -0.232))
	lines.append(brow)
	var wire := fixed(Color("#143a22"))
	var n := 0
	for line: Array in lines:
		var gone := 0.0
		var due := 0.04
		for i in line.size() - 1:
			var a: Vector3 = line[i]
			var b: Vector3 = line[i + 1]
			tube(a, b, 0.0045, wire, 4)
			gone += a.distance_to(b)
			if gone >= due:
				due += 0.105
				_ball_in(bulbs[n % 2], b + Vector3(signf(b.x) * 0.012, 0.0, 0.0), 0.027, BULBS[n % BULBS.size()])
				n += 1


func _ball_in(into: RefCounted, at: Vector3, r: float, c: Color) -> void:
	into._ball(at, r, [c, Vector2.ZERO])


## A small wreath with a bow on the nose, between the lamps.
func wreath(bulbs: Array) -> void:
	var c := Vector3(0.0, 0.525, -1.362)
	var greens := [[Color("#1f6e3c"), Vector2(Models.HERO, 0.3)], [Color("#2f8f50"), Vector2(Models.HERO, 0.3)], [Color("#175030"), Vector2(Models.HERO, 0.3)]]
	for i in 260:
		var a := i * 2.399963
		var o := Vector3(cos(a), sin(a), 0.0)
		var t := i * 1.7
		var d := (o * cos(t) + Vector3.FORWARD * absf(sin(t))).normalized()
		var p := c + o * 0.098
		var w := d.cross(o.cross(Vector3.FORWARD) + d * 0.1).normalized() * 0.017
		var tip := p + d * 0.058 + o.cross(Vector3.FORWARD) * 0.034
		tri(p - w, p + w, tip, greens[i % 3], Vector3.FORWARD)
	for i in 10:
		var o := Vector3(cos(TAU * i / 10.0), sin(TAU * i / 10.0), 0.0)
		_ball_in(bulbs[i % 2], c + o * 0.102 + Vector3.FORWARD * 0.056, 0.018, BULBS[i % BULBS.size()])
	var gold := [Color("#d39a24"), Vector2(Models.HERO, 0.5)]
	var knot := c + Vector3(0, -0.092, -0.066)
	_ball(knot, 0.028, gold)
	for sgn: float in [-1.0, 1.0]:
		for z: float in [0.0, 0.012]:
			quad(knot + Vector3(0, 0, z), knot + Vector3(0.100 * sgn, 0.054, z - 0.012), knot + Vector3(0.114 * sgn, 0.0, z - 0.016), knot + Vector3(0.092 * sgn, -0.046, z - 0.012), gold, Vector3.FORWARD)
