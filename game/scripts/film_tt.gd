extends "res://scripts/models.gd".Coachwork
## F's own black coupe for the New Year reel (F 2026-12-24: "my TT", at the best quality, with a tree on
## the roof or antlers), drawn from F's photos. For videos only: a reel's rig calls `make()`, no player
## ever builds it. No maker's badge, and the plate is the year, never the real one.
##
## The body is one smooth shell: a wall round the car's plan and a top over it. Its windows, lamps,
## grille and gaps are outlines in film_tt.gdshader. Wheels, mirrors, pipes and what the car wears are
## parts built with the garage's own tools. Metres, the front is -Z: 4.18 long, 1.84 wide, 1.35 high.

const Models := preload("res://scripts/models.gd")
const SHADER := preload("res://shaders/film_tt.gdshader")
const FONT := preload("res://fonts/ui/IBMPlexSans-SemiBold.ttf")

## UV.x: the parts of film_tt.gdshader (1 is also Models.FIXED, so the garage's tyre comes out as rubber).
const PART_BODY := 0.0
const PART_PLASTIC := 1.0
const PART_METAL := 2.0
const PART_GLOSS := 3.0
const PART_TAIL := 5.0

const FRONT := -1.19
const BACK := 1.28
const TYRE := 0.325
const TYRE_WIDTH := 0.255
const RIM := 0.257
const HALF := 2.09
const NOSE := 2.145  # the grille stands proud, measured from three of the photos
const FOOT := 0.165
const PLATE_TEXT := "WA 2027"
const BULBS: Array[Color] = [Color("#ff4a3a"), Color("#ffc93a"), Color("#5fb8ff"), Color("#ff7ad0"), Color("#8dff7a")]
## The lamps swap every half beat of the reel's 120 BPM.
const BLINK := 0.25

## Along the car: [z, value]. The height where the wall turns into the top, the middle line's height, the
## half width of the glasshouse's foot, the half width of the body.
const SHOULDER := [Vector2(-2.145, 0.708), Vector2(-2.08, 0.714), Vector2(-2.03, 0.726), Vector2(-1.96, 0.742), Vector2(-1.88, 0.761), Vector2(-1.79, 0.773),
		Vector2(-1.68, 0.780), Vector2(-1.5, 0.788), Vector2(-1.19, 0.833), Vector2(-0.9, 0.86), Vector2(-0.4, 0.898), Vector2(0.4, 0.912), Vector2(0.9, 0.926), Vector2(1.28, 0.944),
		Vector2(1.6, 0.95), Vector2(1.8, 0.942), Vector2(2.09, 0.915)]
const MIDDLE := [Vector2(-2.145, 0.714), Vector2(-2.08, 0.742), Vector2(-2, 0.766), Vector2(-1.85, 0.801), Vector2(-1.65, 0.838), Vector2(-1.4, 0.878), Vector2(-1.1, 0.918),
		Vector2(-0.86, 0.944), Vector2(-0.78, 0.958), Vector2(-0.6, 1.062), Vector2(-0.4, 1.172), Vector2(-0.2, 1.262), Vector2(-0.05, 1.306),
		Vector2(0.15, 1.337), Vector2(0.36, 1.348), Vector2(0.6, 1.338), Vector2(0.85, 1.303), Vector2(1.1, 1.242), Vector2(1.35, 1.162),
		Vector2(1.6, 1.07), Vector2(1.76, 1.013), Vector2(1.86, 0.992), Vector2(1.93, 0.992), Vector2(1.965, 0.975), Vector2(2.09, 0.925)]
const GLASS_FOOT := [Vector2(-2.09, 0.60), Vector2(-1.5, 0.70), Vector2(-0.86, 0.765), Vector2(-0.4, 0.792), Vector2(0.5, 0.790), Vector2(1.0, 0.745), Vector2(1.4, 0.690),
		Vector2(1.8, 0.640), Vector2(2.09, 0.56)]
const WIDTH := [Vector2(-1.35, 0.898), Vector2(-1.19, 0.903), Vector2(-0.6, 0.884), Vector2(0.2, 0.880), Vector2(0.8, 0.892), Vector2(1.28, 0.908), Vector2(1.7, 0.895)]
## How far in from the plan the wall stands at a height: [height, metres], for the nose, the tail, the flank.
const NOSE_IN := [Vector2(0.165, 0.050), Vector2(0.2, 0.012), Vector2(0.25, 0.0), Vector2(0.45, 0.0), Vector2(0.55, 0.018), Vector2(0.6, 0.030), Vector2(0.66, 0.042), Vector2(0.72, 0.056), Vector2(0.78, 0.075)]
const TAIL_IN := [Vector2(0.165, 0.125), Vector2(0.22, 0.070), Vector2(0.33, 0.018), Vector2(0.42, 0.0), Vector2(0.50, 0.004), Vector2(0.525, 0.022), Vector2(0.70, 0.036),
		Vector2(0.86, 0.072), Vector2(0.95, 0.108)]
const FLANK_IN := [Vector2(0.165, 0.010), Vector2(0.20, 0.012), Vector2(0.27, 0.040), Vector2(0.40, 0.036), Vector2(0.45, 0.014), Vector2(0.58, 0.002), Vector2(0.68, 0.0), Vector2(0.80, 0.016), Vector2(0.95, 0.050)]


## The car as a node standing on y = 0. `load_id` is "tree", "antlers" or "".
static func make(load_id := "tree", studio := false) -> Node3D:
	var car := Turning.new()
	car.paint = ShaderMaterial.new()
	car.paint.shader = SHADER
	car.paint.set_shader_parameter(&"studio", 1.0 if studio else 0.0)
	var none := PackedVector4Array()
	for i in 6:
		none.append(Vector4(0, 0, 0, -1))
	car.paint.set_shader_parameter(&"burst_col", none)
	car.add(_shell_mesh(), car.paint)
	var parts := new()
	parts.fittings()
	car.add(parts.mesh(true), car.paint)
	var well := new()
	well.wing_well()
	car.add(well.mesh(true), car.paint)
	var blade := new()
	blade.wing()
	car.wing = Node3D.new()
	car._ride.add_child(car.wing)
	car.add(blade.mesh(true), car.paint, car.wing)
	for side: float in [-1.0, 1.0]:
		var strut := new()
		strut.box(Vector3(0.0, 0.5, 0.0), Vector3(0.018, 1.0, 0.050), [Color("#15171b"), Vector2(PART_GLOSS, 0.6)], true)
		var arm := car.add(strut.mesh(), car.paint)
		arm.position = Vector3(0.43 * side, 0.962, 1.785)
		car.arms.append(arm)
	car.lift_wing(0.0)
	for z: float in [FRONT, BACK]:
		for side: float in [-1.0, 1.0]:
			var turning := new()
			turning.road_wheel(side)
			var hub := Node3D.new()
			hub.position = Vector3(0.0, TYRE, z)
			car._ride.add_child(hub)
			car.hubs.append(hub)
			car.add(turning.mesh(true), car.paint, hub)
			var brake := new()
			brake.caliper(side)
			car.add(brake.mesh(true), car.paint).position = hub.position
	if load_id != "":
		var solid := new()
		var bulbs: Array = [new(), new()]
		if load_id == "tree":
			solid.tree(bulbs)
		solid.antlers(bulbs)
		solid.trimmings(bulbs)
		car.add(solid.mesh(true), Models.material())
		for b: RefCounted in bulbs:
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
			car.lamps.append(m)
			car.add(b.mesh(), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var halo := OmniLight3D.new()
		halo.light_color = Color("#ffcf8a")
		halo.light_energy = 0.8
		halo.omni_range = 3.4
		halo.position = Vector3(0.0, 1.9, 1.5)
		car._ride.add_child(halo)
	if not studio:
		var under: Node3D = (load("res://scripts/film_party.gd") as GDScript).call("shade", Vector2(2.7, 5.4), 0.8)
		under.position.y = 0.03
		car._ride.add_child(under)
	for back: bool in [true, false]:
		var words := Label3D.new()
		words.text = PLATE_TEXT
		words.font = FONT
		words.font_size = 72
		words.pixel_size = 0.00125
		words.modulate = Color("#15161a")
		words.outline_size = 0
		words.shaded = false
		words.alpha_cut = Label3D.ALPHA_CUT_DISCARD  # drawn with the solid things, so the post pass sees it
		words.position = Vector3(0.0, 0.652, 2.071) if back else Vector3(0.0, 0.487, -2.161)
		words.rotation.y = 0.0 if back else PI
		car._ride.add_child(words)
	return car


## Turns the wheels, blinks the lamps, and hands the paint the fireworks alight now.
class Turning extends Node3D:
	## Of the real turning: at 30 pictures a second true wheels seem to stand or run backwards.
	const SPIN := 0.2
	var hubs: Array[Node3D] = []
	## Front and rear axle, the tyre's radius, half the track.
	var axles := Vector2(FRONT, BACK)
	var tyre := TYRE
	var track := 0.79
	var wing: Node3D
	var arms: Array[Node3D] = []
	var _ride: Node3D
	var lamps: Array[StandardMaterial3D] = []
	var paint: ShaderMaterial
	## The drawn road under the tyres: film_car.gd reads it, this only borrows its eyes.
	var _road: Node3D
	var _read := Vector3.INF
	var _lift := Vector3.INF
	var _was := Vector3.INF
	var _time := 0.0

	func _init() -> void:
		_ride = Node3D.new()
		add_child(_ride)

	func add(what: Mesh, mat: Material, to: Node3D = _ride) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = what
		mi.material_override = mat
		to.add_child(mi)
		return mi

	## 0 shut in the lid, 1 out: it comes up and back and tips its tail edge up, as the real one does at speed.
	func lift_wing(out: float) -> void:
		var o := smoothstep(0.0, 1.0, out)
		var pivot := Vector3(0.0, 1.03, 1.74)
		var tip := Basis(Vector3.RIGHT, -deg_to_rad(13.0) * o)
		wing.transform = Transform3D(tip, pivot - tip * pivot + Vector3(0.0, 0.098, 0.030) * o)
		for a in arms:
			a.visible = o > 0.02
			a.scale.y = 0.05 + 0.115 * o
			a.rotation.x = 0.22 * o

	func _process(dt: float) -> void:
		_time += dt
		var moved := (global_position - _was).dot(-global_basis.z) if _was != Vector3.INF else 0.0
		_was = global_position
		_stand(dt)
		if absf(moved) < 5.0:
			for h in hubs:
				h.rotation.x -= moved / tyre * SPIN
		for i in lamps.size():
			lamps[i].albedo_color = Color.WHITE * (1.7 if (int(_time / BLINK) + i) % 2 == 0 else 0.45)

	## The road that is drawn lies 5 to 18 cm over the one a car is placed by (film_car.gd `_stand`).
	func _stand(dt: float) -> void:
		var game := get_tree().current_scene
		var city: Node = game.get("map") as Node if game != null else null
		if city == null or _ride == null:
			return
		if _road == null:
			_road = (load("res://scripts/film_car.gd") as GDScript).new()
			_road.process_mode = Node.PROCESS_MODE_DISABLED
			_road.visible = false
			add_child(_road)
		if _read == Vector3.INF or global_position.distance_to(_read) > 6.0:
			_road.call("_read_road", city)
			_read = global_position
		var down: Array[float] = []
		for z: float in [axles.x, axles.y]:
			for x: float in [-track, track]:
				down.append(float(_road.call("_road_over", global_transform * Vector3(x, 0.0, z))))
		var nose := (down[0] + down[1]) * 0.5
		var tail := (down[2] + down[3]) * 0.5
		var pitch := (nose - tail) / (axles.y - axles.x)
		var want := Vector3((nose + tail) * 0.5 + pitch * (axles.x + axles.y) * 0.5, pitch, (down[1] + down[3] - down[0] - down[2]) / (4.0 * track))
		_lift = want if _lift == Vector3.INF else _lift.lerp(want, 1.0 - exp(-dt / 0.08))
		_ride.position.y = _lift.x
		_ride.rotation = Vector3(atan(_lift.y), 0.0, atan(_lift.z))

	## `shells` [[place and radius, colour and age], ...], the brightest first.
	func mirror_sky(shells: Array) -> void:
		var at := PackedVector4Array()
		var c := PackedVector4Array()
		for i in 6:
			at.append(shells[i][0] if i < shells.size() else Vector4.ZERO)
			c.append(shells[i][1] if i < shells.size() else Vector4(0, 0, 0, -1))
		paint.set_shader_parameter(&"burst_at", at)
		paint.set_shader_parameter(&"burst_col", c)


# ---- the shell ----

## A smooth curve through [at, value] keys.
static func _curve(keys: Array, x: float) -> float:
	var n := keys.size()
	if x <= keys[0].x:
		return keys[0].y
	for i in n - 1:
		var a: Vector2 = keys[i]
		var b: Vector2 = keys[i + 1]
		if x <= b.x:
			var h := b.x - a.x
			var t := (x - a.x) / h
			var s := (b.y - a.y) / h
			var before: float = (a.y - keys[i - 1].y) / (a.x - keys[i - 1].x) if i > 0 else s
			var after: float = (keys[i + 2].y - b.y) / (keys[i + 2].x - b.x) if i < n - 2 else s
			# Monotone tangents: the curve never swings past its keys.
			var ma := 2.0 * before * s / (before + s) if before * s > 0.0 else 0.0
			var mb := 2.0 * after * s / (after + s) if after * s > 0.0 else 0.0
			return a.y * (1.0 + 2.0 * t) * (1.0 - t) * (1.0 - t) + ma * h * t * (1.0 - t) * (1.0 - t) \
					+ b.y * t * t * (3.0 - 2.0 * t) + mb * h * t * t * (t - 1.0)
	return keys[n - 1].y


## The car's outline from above, right half, nose to tail, evenly spaced: [x, z, metres from the nose].
static func _plan() -> Array[Vector3]:
	var dense: Array[Vector2] = []
	const NOSE_REACH := 0.60
	const TAIL_REACH := 0.52
	for i in 121:
		var a := i / 120.0 * PI * 0.5
		dense.append(Vector2(WIDTH[0].y * pow(sin(a), 0.90), -NOSE + NOSE_REACH * (1.0 - pow(cos(a), 1.25))))
	var z := -NOSE + NOSE_REACH
	while z < HALF - TAIL_REACH:
		dense.append(Vector2(_curve(WIDTH, z), z))
		z += 0.01
	for i in range(120, -1, -1):
		var a := i / 120.0 * PI * 0.5
		dense.append(Vector2(WIDTH[-1].y * pow(sin(a), 0.74), HALF - TAIL_REACH * (1.0 - pow(cos(a), 0.74))))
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
	out.append(Vector3(0.0, HALF, gone))
	return out


## The wall's point `i` of the plan at height `y`.
static func _wall(plan: Array[Vector3], i: int, y: float) -> Vector3:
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
	var inset := lerpf(_curve(FLANK_IN, y), _curve(NOSE_IN if p.y < 0.0 else TAIL_IN, y), end)
	# The front wings lean in over the lamps.
	inset += 0.040 * smoothstep(0.60, 0.80, y) * smoothstep(-0.80, -1.62, p.y)
	# The round arches stand out of the flank with a crisp edge.
	var axle := FRONT if p.y < 0.0 else BACK
	var ring := Vector2(p.y - axle, maxf(y - TYRE, 0.0)).length()
	inset -= 0.032 * smoothstep(0.482, 0.448, ring) * lerpf(1.0, 0.80, smoothstep(0.44, 0.36, ring)) * (1.0 - end)
	return Vector3(maxf(p.x - out.x * inset, 0.0), y, p.y - out.y * inset)


static func _shell_mesh() -> ArrayMesh:
	var plan := _plan()
	var total: float = plan[-1].z
	const UP := 58
	const OVER := 46
	var walls: Array[PackedVector3Array] = []
	var tops: Array[PackedVector3Array] = []
	for i in plan.size():
		var shoulder := _curve(SHOULDER, plan[i].y)
		var row := PackedVector3Array()
		for j in UP + 1:
			row.append(_wall(plan, i, lerpf(FOOT, shoulder, j / float(UP))))
		walls.append(row)
		tops.append(_top_row(row[UP], OVER))
	var out := {"pos": PackedVector3Array(), "nrm": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(), "ids": PackedInt32Array()}
	_sheet(out, walls, plan, total, 0.0)
	_sheet(out, tops, plan, total, 1.0)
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


## From the wall's edge `s` round the shoulder, up the glass and over to the middle, evenly spaced.
static func _top_row(s: Vector3, count: int) -> PackedVector3Array:
	var high := maxf(_curve(MIDDLE, s.z), s.y + 0.004)
	var rise := high - s.y
	var foot := minf(_curve(GLASS_FOOT, s.z), s.x * 0.86)
	var belt := minf(0.042, rise * 0.62)
	var h := rise - belt
	var dense: Array[Vector2] = []
	for i in 21:
		var a := i / 20.0 * PI * 0.5
		dense.append(Vector2(foot + (s.x - foot) * cos(a), s.y + belt * sin(a)))
	for i in range(1, 81):
		var a := i / 80.0 * PI * 0.5
		var up := pow(sin(a), 0.56)
		dense.append(Vector2(foot * (1.0 - 0.17 * up * smoothstep(0.02, 0.3, h)) * pow(cos(a), 0.56), s.y + belt + h * up))
	var cabin := _even(dense, s.z, count)
	# Ahead of the screen: one bonnet over both wings, flat in the middle, falling to the lamps in one sweep.
	var hood := smoothstep(-0.72, -1.02, s.z)
	if hood > 0.0:
		dense.clear()
		# The bonnet's one fold runs from the lamp's inner tip to the foot of the pillar.
		var fold := clampf(lerpf(0.47, 0.70, inverse_lerp(-2.04, -0.75, s.z)) / maxf(s.x, 0.01), 0.3, 0.86)
		for i in 101:
			var x := cos(i / 100.0 * PI * 0.5)
			var y := 1.0 - 0.20 * x * x / (fold * fold)
			if x > fold:  # the wing falls away outside the fold, steeper towards the lamp
				var w := (x - fold) / (1.0 - fold)
				y = 0.80 * (1.0 - w) * (1.0 + 0.30 * w)
			dense.append(Vector2(s.x * x, s.y + rise * y))
		var bonnet := _even(dense, s.z, count)
		for j in cabin.size():
			cabin[j] = cabin[j].lerp(bonnet[j], hood)
	cabin[0] = s
	cabin[count] = Vector3(0.0, high, s.z)
	return cabin


static func _even(dense: Array[Vector2], z: float, count: int) -> PackedVector3Array:
	var gone := PackedFloat32Array([0.0])
	for i in range(1, dense.size()):
		gone.append(gone[-1] + dense[i].distance_to(dense[i - 1]))
	var row := PackedVector3Array()
	var k := 1
	for j in count + 1:
		var want: float = gone[-1] * j / count
		while k < gone.size() - 1 and gone[k] < want:
			k += 1
		var p := dense[k - 1].lerp(dense[k], clampf((want - gone[k - 1]) / maxf(gone[k] - gone[k - 1], 1e-6), 0.0, 1.0))
		row.append(Vector3(p.x, p.y, z))
	return row


## Both halves of a sheet of points, smooth all over.
static func _sheet(out: Dictionary, rows: Array[PackedVector3Array], plan: Array[Vector3], total: float, top: float) -> void:
	var n := rows.size()
	var m := rows[0].size()
	for side: float in [1.0, -1.0]:
		var base: int = out["pos"].size()
		for i in n:
			for j in m:
				var along := rows[mini(i + 1, n - 1)][j] - rows[maxi(i - 1, 0)][j]
				var up := rows[i][mini(j + 1, m - 1)] - rows[i][maxi(j - 1, 0)]
				var v := along.cross(up)
				var p := rows[i][j]
				if v.length_squared() < 1e-14:
					v = Vector3(0, 0.3, signf(p.z))
				v = v.normalized()
				var outward := Vector3(p.x, (p.y - 0.6) * 1.2, p.z * 0.35)
				if v.dot(outward) < 0.0:
					v = -v
				if (j == m - 1 and top > 0.5) or i == 0 or i == n - 1:
					v = Vector3(0.0, v.y, v.z).normalized()  # the two halves meet flush
				out["pos"].append(Vector3(p.x * side, p.y, p.z))
				out["nrm"].append(Vector3(v.x * side, v.y, v.z))
				out["uv"].append(Vector2(PART_BODY, top))
				out["uv2"].append(Vector2(plan[i].z, total - plan[i].z))
		for i in n - 1:
			for j in m - 1:
				var a := base + i * m + j
				var q := [a, a + 1, a + m + 1, a, a + m + 1, a + m]
				if side < 0.0:
					q.reverse()
				out["ids"].append_array(PackedInt32Array(q))


# ---- the parts ----

static func _metal(colour: String, polish: float) -> Array:
	return [Color(colour), Vector2(PART_METAL, polish)]


func fittings() -> void:
	var plan := _plan()
	var black := [Color("#23262c"), Vector2(PART_GLOSS, 1.0)]
	var bright := _metal("#d9dcdf", 1.0)
	var dark := fixed(Color("#08090b"))
	for side: float in [-1.0, 1.0]:
		xform.basis = Basis.from_scale(Vector3(side, 1, 1))
		for axle: float in [FRONT, BACK]:
			_wheelhouse(axle, dark)
		_mirror_cap(black, bright)
		# The sill's blade.
		var sill := [[-0.80, 0.0], [-0.70, 1.0], [0.04, 0.85], [0.78, 1.0], [0.90, 0.0]]
		for k in sill.size() - 1:
			var u: Array = sill[k]
			var v: Array = sill[k + 1]
			var a0 := Vector3(0.872, 0.222, float(u[0]))
			var b0 := Vector3(0.872, 0.222, float(v[0]))
			var a1 := a0 + Vector3(0.055 * float(u[1]), -0.052, 0)
			var b1 := b0 + Vector3(0.055 * float(v[1]), -0.052, 0)
			quad(a0, b0, b1, a1, black, Vector3(0.6, 0.8, 0))
			quad(a1, b1, b1 + Vector3(-0.012, -0.024, 0), a1 + Vector3(-0.012, -0.024, 0), black, Vector3(1, -0.2, 0))
		# Two oval pipes a side.
		for x: float in [0.475, 0.592]:
			_pipe(Vector3(x, 0.232, 2.035 - (x - 0.475) * 0.12), bright, dark)
	xform = Transform3D.IDENTITY
	# The round filler cap, on the right side only.
	var at := 0
	for i in plan.size():
		if plan[i].y < 1.17:
			at = i
	var c := _wall(plan, at, 0.872)
	var out := (_wall(plan, at + 3, 0.872) - _wall(plan, at - 3, 0.872)).cross(_wall(plan, at, 0.90) - _wall(plan, at, 0.84)).normalized()
	out = out if out.x > 0.0 else -out
	xform = Transform3D(Basis(Quaternion(Vector3.RIGHT, out)), c)
	turn(Vector3.ZERO, [Vector2(-0.006, 0.083), Vector2(0.007, 0.080), Vector2(0.007, 0.069), Vector2(0.003, 0.067), Vector2(0.009, 0.064), Vector2(0.010, 0.0)],
			[bright, bright, dark, bright, _metal("#c9cdd2", 0.75)], 28)
	xform = Transform3D.IDENTITY
	# Plates in their frames; the tail's lip, up a little.
	for p: Array in [[Vector3(0, 0.652, 2.055), 1.0], [Vector3(0, 0.487, -2.145), -1.0]]:
		box(p[0], Vector3(0.545, 0.135, 0.022), black, true)
		box(p[0] + Vector3(0, 0, 0.0065 * float(p[1])), Vector3(0.52, 0.112, 0.014), [Color("#d8d9d4"), Vector2(PART_PLASTIC, 0.0)], true)
		box(p[0] + Vector3(-0.243 * float(p[1]), 0, 0.008 * float(p[1])), Vector3(0.034, 0.112, 0.013), [Color("#1f4fa8"), Vector2(PART_PLASTIC, 0.0)], true)
	# One slim pair of blades wipes the screen, parked.
	# The front lip: a thin blade round the chin.
	var edge: Array[Vector3] = []
	black = [Color("#0b0c0f"), Vector2(PART_GLOSS, 0.55)]
	for i in plan.size():
		if plan[i].y > -1.575:
			break
		var a := _wall(plan, i, 0.200)  # rises towards the wheels
		var out_by := Vector3(a.x, 0.0, (a.z + 1.2) * 1.5).normalized() * lerpf(0.020, 0.046, smoothstep(-1.80, -1.62, a.z))
		var tip := a + out_by + Vector3(0, lerpf(-0.026, 0.0, smoothstep(0.34, 0.58, a.x)), 0)
		if not edge.is_empty() and i % 2 == 0:
			for sgn: float in [-1.0, 1.0]:
				var m := Vector3(sgn, 1, 1)
				quad(edge[0] * m, a * m, tip * m, edge[1] * m, black, Vector3.UP)
				quad(edge[1] * m, tip * m, (tip + Vector3(0, -0.014, 0)) * m, (edge[1] + Vector3(0, -0.014, 0)) * m, black, out_by * m)
		if i % 2 == 0:
			edge = [a, tip]
	for x: float in [-0.52, 0.10]:
		tube(Vector3(x, 0.955, -0.835), Vector3(x + 0.46, 0.985, -0.79), 0.008, dark, 4)


## The tail's wing, shut: it lies in the lid as its lip. `Turning.lift_wing` raises it on its two arms.
func wing() -> void:
	var black := [Color("#23262c"), Vector2(PART_GLOSS, 1.0)]
	var under := [Color("#0c0d10"), Vector2(PART_GLOSS, 0.5)]
	var first := pos.size()
	var last: Array[Vector3] = []
	for i in 25:
		var x := lerpf(-0.60, 0.60, i / 24.0)
		var bow := x * x * 0.17
		var drop := x * x * 0.068 + 0.012 * smoothstep(0.52, 0.60, absf(x))
		var thin := lerpf(1.0, 0.45, smoothstep(0.46, 0.60, absf(x)))
		var at := func(y: float, z: float) -> Vector3: return Vector3(x, y - drop, z - bow)
		var row: Array[Vector3] = [at.call(1.030, 1.715), at.call(1.033, 1.760), at.call(1.030, 1.830), at.call(1.030, 1.900), at.call(1.036, 1.945),
				at.call(1.029, 1.950), at.call(1.036 - 0.020 * thin, 1.900), at.call(1.028 - 0.030 * thin, 1.810), at.call(1.026 - 0.016 * thin, 1.735)]
		if not last.is_empty():
			for k in row.size():
				var n := (k + 1) % row.size()
				quad(last[k], row[k], row[n], last[n], black if k < 5 else under, Vector3.UP if k < 4 else (Vector3.BACK if k == 4 else Vector3.DOWN))
		last = row
	smooth_from(first)


## The dark well under the wing, with its arms' feet.
func wing_well() -> void:
	var dark := fixed(Color("#050608"))
	var last: Array[Vector3] = []
	for i in 13:
		var x := lerpf(-0.575, 0.575, i / 12.0)
		var bow := x * x * 0.17
		var drop := x * x * 0.075
		var z0 := 1.735 - bow
		var z1 := 1.905 - bow
		var row: Array[Vector3] = [Vector3(x, _curve(MIDDLE, z0) - drop * 0.55 + 0.012, z0), Vector3(x, _curve(MIDDLE, z1) - drop * 0.55 + 0.012, z1)]
		if not last.is_empty():
			quad(last[0], row[0], row[1], last[1], dark, Vector3.UP)
		last = row


func _wheelhouse(axle: float, dark: Array) -> void:
	var lip := [Color("#23262c"), Vector2(PART_GLOSS, 1.0)]
	for i in 48:
		var u := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.45, PI + 0.45, i / 48.0))
		var v := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.45, PI + 0.45, (i + 1) / 48.0))
		var hub := Vector3(0, TYRE, axle)
		var x := (0.927 if axle > 0.0 else 0.922)
		quad(hub + u * 0.359 + Vector3.RIGHT * x, hub + v * 0.359 + Vector3.RIGHT * x, hub + v * 0.348 + Vector3.RIGHT * (x - 0.012),
				hub + u * 0.348 + Vector3.RIGHT * (x - 0.012), lip, Vector3.RIGHT)
		quad(hub + u * 0.348 + Vector3.RIGHT * (x - 0.012), hub + v * 0.348 + Vector3.RIGHT * (x - 0.012), hub + v * 0.348 + Vector3.RIGHT * 0.5,
				hub + u * 0.348 + Vector3.RIGHT * 0.5, dark, -u)
		tri(hub + Vector3.RIGHT * 0.5, hub + u * 0.35 + Vector3.RIGHT * 0.5, hub + v * 0.35 + Vector3.RIGHT * 0.5, dark, Vector3.RIGHT)


func _pipe(at: Vector3, bright: Array, dark: Array) -> void:
	const SIDES := 24
	for k in SIDES:
		var u := Vector3(cos(TAU * k / SIDES), sin(TAU * k / SIDES) * 0.82, 0.0)
		var v := Vector3(cos(TAU * (k + 1) / SIDES), sin(TAU * (k + 1) / SIDES) * 0.82, 0.0)
		quad(at + u * 0.052 + Vector3.FORWARD * 0.16, at + v * 0.052 + Vector3.FORWARD * 0.16, at + v * 0.052, at + u * 0.052, bright, u)
		quad(at + u * 0.052, at + v * 0.052, at + v * 0.045, at + u * 0.045, bright, Vector3.BACK)
		quad(at + u * 0.045, at + v * 0.045, at + v * 0.045 + Vector3.FORWARD * 0.09, at + u * 0.045 + Vector3.FORWARD * 0.09, dark, -u)
		tri(at + Vector3.FORWARD * 0.06, at + u * 0.046 + Vector3.FORWARD * 0.06, at + v * 0.046 + Vector3.FORWARD * 0.06, dark, Vector3.BACK)


## The silver mirror: a rounded shell on a black foot.
func _mirror_cap(black: Array, bright: Array) -> void:
	tube(Vector3(0.795, 0.925, -0.42), Vector3(0.855, 0.985, -0.405), 0.024, black, 8)
	var first := pos.size()
	var c := Vector3(0.880, 1.030, -0.400)
	const AROUND := 24
	const ALONG := 9
	for i in ALONG:
		for k in AROUND:
			var at := func(row: int, n: int) -> Vector3:
				var t := row / float(ALONG)
				var fat := pow(1.0 - pow(1.0 - t, 2.4), 0.45)
				var a := TAU * n / AROUND
				var x := signf(cos(a)) * pow(absf(cos(a)), 0.8)
				var y := signf(sin(a)) * pow(absf(sin(a)), 0.8)
				return c + Vector3(x * 0.108 * fat, y * (0.064 - 0.010 * x) * fat, -0.085 + t * 0.13)
			var p: Vector3 = at.call(i, k)
			var q: Vector3 = at.call(i + 1, k + 1)
			quad(p, at.call(i, k + 1), q, at.call(i + 1, k), bright, (p + q) * 0.5 - c + Vector3.FORWARD * 0.02)
	smooth_from(first)
	for k in AROUND:
		var u := Vector3(cos(TAU * k / AROUND) * 0.099, sin(TAU * k / AROUND) * 0.055, 0.0)
		var v := Vector3(cos(TAU * (k + 1) / AROUND) * 0.099, sin(TAU * (k + 1) / AROUND) * 0.055, 0.0)
		tri(c + Vector3.BACK * 0.046, c + u + Vector3.BACK * 0.046, c + v + Vector3.BACK * 0.046, _metal("#8fa0ad", 1.0), Vector3.BACK)


# ---- a wheel ----

## F's wheel: seven spokes, each a pair of slim bars round a long slot, one broad hub face, five bolts, a dark
## cap; the red brake behind. Its axle lies on y = 0.
func road_wheel(side: float) -> void:
	width = 0.9
	radius = 0.0
	xform.basis = Basis.from_scale(Vector3(side, 1, 1))
	var bright := _metal("#f4f6f8", 0.35)
	var flank := _metal("#8d9299", 0.4)
	var barrel := fixed(Color("#1b1d21"))
	var hub := Vector3(width - TYRE_WIDTH * 0.5 + 0.004, 0.0, 0.0)
	# The tyre, open in the middle: the garage's has a disc there, which would hide the brake.
	var w := TYRE_WIDTH * 0.5
	var tyre := fixed(Color("#1d1d20"))
	var groove := fixed(Color("#0c0c0e"))
	var first := pos.size()
	turn(hub, [Vector2(-w, 0), Vector2(-w, TYRE - 0.04), Vector2(-w * 0.80, TYRE - 0.007), Vector2(-w * 0.5, TYRE), Vector2(-0.026, TYRE), Vector2(-0.019, TYRE), Vector2(0.019, TYRE),
			Vector2(0.026, TYRE), Vector2(w * 0.60, TYRE), Vector2(w * 0.84, TYRE - 0.008), Vector2(w, TYRE - 0.036), Vector2(w + 0.003, RIM + 0.030), Vector2(w - 0.003, RIM + 0.010), Vector2(w - 0.006, RIM - 0.002)],
			[groove, tyre, tyre, tyre, groove, tyre, groove, tyre, tyre, tyre, tyre, tyre, groove], 56)
	smooth_from(first)
	var c := hub + Vector3.RIGHT * (TYRE_WIDTH * 0.5)
	turn(c, [Vector2(-0.01, RIM - 0.001), Vector2(0.010, RIM - 0.004), Vector2(0.010, RIM - 0.013), Vector2(-0.004, RIM - 0.021), Vector2(-0.045, RIM - 0.026)],
			[bright, bright, bright, flank], 48)
	# The barrel, then the brake: a steel disc and its dark bell.
	turn(c, [Vector2(-0.045, RIM - 0.026), Vector2(-0.150, RIM - 0.040), Vector2(-0.150, 0.0)], [_metal("#3a3e44", 0.3), barrel], 48)
	turn(c, [Vector2(-0.080, 0.182), Vector2(-0.066, 0.182), Vector2(-0.066, 0.105), Vector2(-0.050, 0.098), Vector2(-0.046, 0.0)],
			[barrel, _metal("#8d9298", 0.35), barrel, barrel], 40)
	const FACE := 0.012
	turn(c, [Vector2(-0.03, RIM * 0.31), Vector2(FACE - 0.010, RIM * 0.30), Vector2(FACE - 0.006, RIM * 0.285), Vector2(FACE - 0.004, RIM * 0.14), Vector2(FACE - 0.008, RIM * 0.135),
			Vector2(FACE - 0.004, RIM * 0.125), Vector2(FACE - 0.003, 0.0)], [flank, bright, bright, flank, _metal("#c9cdd2", 0.8), [Color("#2b2f35"), Vector2(PART_GLOSS, 0.6)]], 42)
	for i in 7:
		var out := Vector3.UP.rotated(Vector3.RIGHT, TAU * (i + 0.5) / 7.0)
		var over := Vector3.RIGHT.cross(out)
		# Shares of the rim: how far out, the bar's inner and outer edge; then the face's height in metres.
		var rows := [[0.245, 0.0, 0.142, 0.001], [0.285, 0.0, 0.140, 0.004], [0.33, 0.029, 0.127, 0.006], [0.42, 0.048, 0.110, 0.009], [0.72, 0.055, 0.098, 0.013], [0.90, 0.059, 0.100, 0.011], [0.965, 0.040, 0.128, 0.009]]
		for pair: float in [-1.0, 1.0]:
			for k in rows.size() - 1:
				var p: Array = rows[k]
				var q: Array = rows[k + 1]
				var at := func(w: Array, x: float, down: float) -> Vector3:
					return c + out * float(w[0]) * RIM + over * pair * x * RIM + Vector3.RIGHT * (float(w[3]) - down)
				const BEVEL := 0.009
				var a0 := float(p[1])
				var a1 := float(q[1])
				var b0 := float(p[2])
				var b1 := float(q[2])
				quad_flat(at.call(p, a0, 0.0), at.call(q, a1, 0.0), at.call(q, b1 - BEVEL, 0.0), at.call(p, b0 - BEVEL, 0.0), bright, Vector3.RIGHT)
				quad_flat(at.call(p, b0 - BEVEL, 0.0), at.call(q, b1 - BEVEL, 0.0), at.call(q, b1, 0.003), at.call(p, b0, 0.003), bright, over * pair + Vector3.RIGHT)
				quad_flat(at.call(p, b0, 0.003), at.call(q, b1, 0.003), at.call(q, b1 + 0.012, 0.034), at.call(p, b0 + 0.012, 0.034), flank, over * pair)
				if a1 > 0.0:
					quad_flat(at.call(p, a0, 0.0), at.call(q, a1, 0.0), at.call(q, maxf(a1 - 0.010, 0.0), 0.034), at.call(p, maxf(a0 - 0.010, 0.0), 0.034), flank, -over * pair)
		# The slot closes with a short bar at the rim.
		var e := c + out * (RIM * 0.93) + Vector3.RIGHT * 0.009
		quad_flat(e - over * RIM * 0.062, e + over * RIM * 0.062, e + over * RIM * 0.062 + out * RIM * 0.045, e - over * RIM * 0.062 + out * RIM * 0.045, bright, Vector3.RIGHT)
	for i in 5:
		turn(c + Vector3.UP.rotated(Vector3.RIGHT, TAU * (i + 0.5) / 5.0) * RIM * 0.205, [Vector2(FACE - 0.0025, RIM * 0.046), Vector2(FACE - 0.002, 0.0)], [barrel], 12)
	xform = Transform3D.IDENTITY


## The red caliper stands still behind the turning wheel.
func caliper(side: float) -> void:
	xform.basis = Basis.from_scale(Vector3(side, 1, 1))
	var c := Vector3(0.904 - 0.040, 0.0, 0.0)
	for i in 6:
		var u := Vector3.BACK.rotated(Vector3.RIGHT, lerpf(-0.55, 0.45, i / 6.0))
		var v := Vector3.BACK.rotated(Vector3.RIGHT, lerpf(-0.55, 0.45, (i + 1) / 6.0))
		var red := [Color("#e8281c"), Vector2(PART_GLOSS, 0.5)]
		quad(c + u * 0.110, c + v * 0.110, c + v * 0.204, c + u * 0.204, red, Vector3.RIGHT)
		quad(c + u * 0.204, c + v * 0.204, c + v * 0.204 + Vector3.LEFT * 0.06, c + u * 0.204 + Vector3.LEFT * 0.06, red, u)
	xform = Transform3D.IDENTITY


# ---- what it wears ----

func _bulb(into: RefCounted, at: Vector3, r: float, c: Color) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				into.tri(at + Vector3(x * r, 0, 0), at + Vector3(0, y * r, 0), at + Vector3(0, 0, z * r), [c, Vector2.ZERO], Vector3(x, y, z))


## One big spruce lying along the whole roof, tip over the windscreen, trunk past the tail with the red
## rag that a long load must show, two straps over it, lamps and baubles all round.
func tree(bulbs: Array) -> void:
	const LONG := 2.46
	var foot := Vector3(0.0, 1.68, 1.68)  # high enough for the spoiler to rise under it
	spruce(bulbs, foot, Vector3(0.0, 1.55, -0.76), LONG)
	# The straps, from door to door over the lot.
	var strap := fixed(Color("#e0641e"))
	for z: float in [0.05, 0.86]:
		var h := (foot.z - z) / LONG
		var r := lerpf(0.66, 0.16, pow(h, 0.9)) * 1.02
		var y0 := lerpf(foot.y, 1.55, h)
		var last := Vector3.INF
		var line: Array[Vector3] = [Vector3(-0.785, 0.985, z), Vector3(-0.70, 1.17, z)]
		for i in 13:
			var a := lerpf(PI * 0.94, PI * 0.06, i / 12.0)
			line.append(Vector3(cos(a) * r, y0 + sin(a) * r * 0.68, z))
		line.append_array([Vector3(0.70, 1.17, z), Vector3(0.785, 0.985, z)] as Array[Vector3])
		for p in line:
			if last != Vector3.INF:
				var n := (p - last).cross(Vector3.BACK).normalized()
				quad(last + Vector3(0, 0, -0.025), p + Vector3(0, 0, -0.025), p + Vector3(0, 0, 0.025), last + Vector3(0, 0, 0.025), strap, n if n.y >= 0.0 else -n)
			last = p


## A lying spruce with its lamps, baubles, star and red rag. `fat` is its share of the coupe's tree.
func spruce(bulbs: Array, foot: Vector3, towards: Vector3, long: float, fat := 1.0, rag := true) -> void:
	var up := (towards - foot).normalized()
	var lie := Transform3D(Basis(Vector3.RIGHT, up, Vector3.RIGHT.cross(up) * 0.66), foot)
	var greens := [[Color("#1b6034"), Vector2(Models.HERO, 0.3)], [Color("#267a42"), Vector2(Models.HERO, 0.3)], [Color("#319150"), Vector2(Models.HERO, 0.3)]]
	var under := [Color("#0f3a20"), Vector2(Models.HERO, 0.15)]
	var bark := fixed(Color("#6b4a2f"))
	var snow := fixed(Color("#e8eef5"))
	xform = lie
	for b: RefCounted in bulbs:
		b.xform = lie
	_cone(Vector3(0, -0.34, 0), 0.062, 0.055, 0.5, bark, bark)
	turn_cap(Vector3(0, -0.341, 0), 0.062, fixed(Color("#d9b98a")))
	const ROWS := 9
	const POINTS := 18
	for i in ROWS:
		var h := i / float(ROWS)
		var y := h * long * 0.93
		var r := lerpf(0.66, 0.16, pow(h, 0.9)) * fat
		var tip := Vector3(0, y + lerpf(0.56, 0.32, h) * fat, 0)
		for k in POINTS:
			var a := TAU * (k + i * 0.5) / POINTS
			var b := TAU * (k + 1 + i * 0.5) / POINTS
			var ra := r * (1.0 + 0.10 * sin(k * 5.3 + i * 2.1)) * (1.0 if k % 2 == 0 else 0.72)
			var rb := r * (1.0 + 0.10 * sin((k + 1) * 5.3 + i * 2.1)) * (0.72 if k % 2 == 0 else 1.0)
			var u := Vector3(cos(a) * ra, y - (0.07 if k % 2 == 0 else -0.03), sin(a) * ra)
			var v := Vector3(cos(b) * rb, y - (-0.03 if k % 2 == 0 else 0.07), sin(b) * rb)
			tri(u, v, tip, greens[(k * 2 + i) % 3], (u + v) * 0.5 - Vector3(0, y, 0) + Vector3.UP * 0.2)
			tri(u, v, Vector3(0, y + 0.13, 0), under, Vector3.DOWN)
			# Snow caught on what looks up now that it lies.
			if k % 2 == 0 and sin(a) > 0.15:
				var s := u.lerp(tip, 0.12) + Vector3(cos(a), 0, sin(a)) * 0.012
				tri(s, s + (v - u) * 0.34, u.lerp(tip, 0.42) + Vector3(cos(a), 0, sin(a)) * 0.016, snow, Vector3(cos(a), 0.3, sin(a)))
	for i in 64:
		var h := i / 63.0
		var a := h * TAU * 7.0
		var r := lerpf(0.64, 0.10, h) * 0.93 * fat + 0.02
		_bulb(bulbs[i % 2], Vector3(cos(a) * r, 0.02 + h * long * 0.95, sin(a) * r), 0.030, BULBS[i % BULBS.size()])
	for i in 22:
		var h := (i + 0.5) / 22.0
		var a := i * 2.4
		var r := lerpf(0.62, 0.14, h) * fat + 0.035
		_ball(Vector3(cos(a) * r, h * long * 0.9, sin(a) * r), 0.050, [[Color("#d8261c"), Color("#e8b63a"), Color("#c9d2dc")][i % 3], Vector2(Models.HERO, 0.5)])
	xform = Transform3D.IDENTITY
	for b: RefCounted in bulbs:
		b.xform = Transform3D.IDENTITY
	# The star at the tip, over the windscreen, facing the road.
	var star := foot + up * (long - 0.04) + Vector3(0, 0.02, 0)
	for b: RefCounted in bulbs:
		for k in 5:
			var a := TAU * k / 5.0
			var p := func(t: float, r: float) -> Vector3: return star + Vector3(sin(t) * r, cos(t) * r, 0.0)
			for z: float in [-0.035, 0.035]:
				b.quad(star + Vector3(0, 0, z), p.call(a - PI / 5.0, 0.075), p.call(a, 0.185), p.call(a + PI / 5.0, 0.075),
						[Color("#ffe07a") * 0.8, Vector2.ZERO], Vector3(0, 0, z))
	if not rag:
		return
	# The red rag on the trunk.
	var end := foot - up * 0.30
	for i in 2:
		quad(end + Vector3(-0.05 + i * 0.05, -0.04, 0.0), end + Vector3(0.03 + i * 0.05, -0.04, 0.01), end + Vector3(0.10 + i * 0.05, -0.30, 0.10), end + Vector3(-0.08 + i * 0.05, -0.33, 0.07),
				fixed(Color("#d8261c")), Vector3.BACK)


func turn_cap(at: Vector3, r: float, f: Array) -> void:
	for k in 10:
		tri(at, at + Vector3(cos(TAU * k / 10.0), 0, sin(TAU * k / 10.0)) * r, at + Vector3(cos(TAU * (k + 1) / 10.0), 0, sin(TAU * (k + 1) / 10.0)) * r, f, Vector3.DOWN)


## Santa hats on both mirrors, tinsel with lamps in swags along the flanks.
func trimmings(bulbs: Array) -> void:
	var red := [Color("#c8201c"), Vector2(Models.HERO, 0.4)]
	var fur := fixed(Color("#f3f1ec"))
	for sgn: float in [-1.0, 1.0]:
		var c := Vector3(0.945 * sgn, 1.085, -0.555)
		var ring := func(at: Vector3, rx: float, rz: float, k: int) -> Vector3: return at + Vector3(cos(TAU * k / 14.0) * rx, 0.0, sin(TAU * k / 14.0) * rz)
		var path := [[c, 0.112, 0.082], [c + Vector3(0, 0.07, 0.01), 0.088, 0.070], [c + Vector3(0.02 * sgn, 0.14, 0.04), 0.058, 0.050],
				[c + Vector3(0.05 * sgn, 0.185, 0.10), 0.034, 0.032], [c + Vector3(0.075 * sgn, 0.18, 0.17), 0.014, 0.014]]
		var first := pos.size()
		for i in path.size() - 1:
			for k in 14:
				quad(ring.call(path[i][0], path[i][1], path[i][2], k), ring.call(path[i][0], path[i][1], path[i][2], k + 1),
						ring.call(path[i + 1][0], path[i + 1][1], path[i + 1][2], k + 1), ring.call(path[i + 1][0], path[i + 1][1], path[i + 1][2], k), red,
						(ring.call(Vector3.ZERO, 1.0, 1.0, k) as Vector3) + Vector3.UP * 0.2)
		smooth_from(first)
		for k in 14:
			_ball(ring.call(c, 0.114, 0.084, k), 0.030, fur)
		_ball(path[-1][0] + Vector3(0, -0.012, 0.012), 0.042, fur)
	var plan := _plan()
	var gold := [[Color("#e2ae35"), Vector2(Models.HERO, 1.3)], [Color("#c23a2c"), Vector2(Models.HERO, 1.0)]]
	const SWAGS := 4
	var n := 0
	for i in plan.size():
		var z := plan[i].y
		if z < -0.62 or z > 1.72 or plan[i].x < 0.8:
			continue
		var t := (z + 0.62) / 2.34 * SWAGS
		var y := 0.905 - 0.10 * sin(fposmod(t, 1.0) * PI)
		if i % 2 == 0:
			var p := _wall(plan, i, y) + Vector3(0.020, 0, 0)
			for sgn: float in [-1.0, 1.0]:
				var m := Vector3(sgn, 1, 1)
				for k in 5:
					var a := TAU * (k / 5.0 + i * 0.13)
					var d := Vector3(absf(cos(a)) * 0.5 + 0.1, sin(a), cos(a)).normalized() * 0.040
					var w := Vector3(0, d.z, -d.y).normalized() * 0.010
					tri((p - w) * m, (p + w) * m, (p + d) * m, gold[(i / 2 + k) % 5 / 4], Vector3(sgn, 0.4, 0))
				if i % 12 == 0:
					_bulb(bulbs[n % 2], (p + Vector3(0.025, -0.01, 0)) * m, 0.022, BULBS[n % BULBS.size()])
			if i % 12 == 0:
				n += 1


## A ring of sides from `low` up `h` to `high`, with its top closed.
func _cone(foot: Vector3, low: float, high: float, h: float, f: Array, top: Array) -> void:
	for k in 10:
		var u := Vector3(cos(TAU * k / 10.0), 0, sin(TAU * k / 10.0))
		var v := Vector3(cos(TAU * (k + 1) / 10.0), 0, sin(TAU * (k + 1) / 10.0))
		quad(foot + u * low, foot + v * low, foot + v * high + Vector3.UP * h, foot + u * high + Vector3.UP * h, f, u + v)
		tri(foot + Vector3.UP * h, foot + u * high + Vector3.UP * h, foot + v * high + Vector3.UP * h, top, Vector3.UP)


## Antlers out of the side windows with lamps wound round them, and a red nose on the grille.
func antlers(bulbs: Array) -> void:
	var horn := [Color("#9a6a3c"), Vector2(Models.HERO, 0.4)]
	var tip := [Color("#d9b98a"), Vector2(Models.HERO, 0.4)]
	var n := 0
	for sgn: float in [-1.0, 1.0]:
		var beam: Array[Vector3] = [Vector3(0.6, 1.22, 0.2), Vector3(0.66, 1.42, 0.2), Vector3(0.86, 1.66, 0.22), Vector3(0.96, 1.95, 0.2),
				Vector3(0.84, 2.24, 0.16)]
		for i in beam.size() - 1:
			tube(beam[i] * Vector3(sgn, 1, 1), beam[i + 1] * Vector3(sgn, 1, 1), 0.052 - i * 0.009, horn if i < 3 else tip, 7)
		for t: Array in [[1, Vector3(0.5, 1.72, 0.12)], [2, Vector3(1.12, 1.86, 0.24)], [2, Vector3(0.68, 1.95, 0.16)], [3, Vector3(1.16, 2.18, 0.2)]]:
			var root: Vector3 = beam[t[0]] * Vector3(sgn, 1, 1)
			var end: Vector3 = t[1] * Vector3(sgn, 1, 1)
			tube(root, root.lerp(end, 0.65), 0.034, horn, 6)
			tube(root.lerp(end, 0.6), end, 0.024, tip, 6)
		for i in 16:
			var h := i / 15.0 * (beam.size() - 1.001)
			var p := beam[int(h)].lerp(beam[int(h) + 1], fposmod(h, 1.0)) + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * 0.066
			_bulb(bulbs[n % 2], p * Vector3(sgn, 1, 1), 0.027, BULBS[n % BULBS.size()])
			n += 1
	_ball(Vector3(0.0, 0.632, -2.180), 0.068, [Color("#e0231c"), Vector2(Models.HERO, 0.6)])


func _ball(c: Vector3, r: float, f: Array) -> void:
	var first := pos.size()
	for i in 6:
		for k in 12:
			var p := func(a: int, b: int) -> Vector3:
				var v := PI * a / 6.0
				return Vector3(sin(v) * cos(TAU * b / 12.0), cos(v), sin(v) * sin(TAU * b / 12.0)) * r
			var u: Vector3 = p.call(i, k)
			quad(c + u, c + p.call(i, k + 1), c + p.call(i + 1, k + 1), c + p.call(i + 1, k), f, (u + p.call(i + 1, k + 1)))
	smooth_from(first)
