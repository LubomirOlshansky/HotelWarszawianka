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
const RIM := 0.25
const HALF := 2.09
const FOOT := 0.165
const PLATE_TEXT := "WA 2027"
const BULBS: Array[Color] = [Color("#ff4a3a"), Color("#ffc93a"), Color("#5fb8ff"), Color("#ff7ad0"), Color("#8dff7a")]
## The lamps swap every half beat of the reel's 120 BPM.
const BLINK := 0.25

## Along the car: [z, value]. The height where the wall turns into the top, the middle line's height, the
## half width of the glasshouse's foot, the half width of the body.
const SHOULDER := [Vector2(-2.09, 0.645), Vector2(-1.98, 0.672), Vector2(-1.85, 0.722), Vector2(-1.7, 0.772), Vector2(-1.45, 0.832),
		Vector2(-1.19, 0.868), Vector2(-0.9, 0.886), Vector2(-0.4, 0.900), Vector2(0.4, 0.912), Vector2(0.9, 0.926), Vector2(1.28, 0.944),
		Vector2(1.6, 0.950), Vector2(1.8, 0.942), Vector2(2.09, 0.915)]
const MIDDLE := [Vector2(-2.09, 0.655), Vector2(-2.0, 0.695), Vector2(-1.85, 0.755), Vector2(-1.65, 0.815), Vector2(-1.4, 0.868), Vector2(-1.1, 0.912),
		Vector2(-0.86, 0.938), Vector2(-0.78, 0.958), Vector2(-0.6, 1.062), Vector2(-0.4, 1.172), Vector2(-0.2, 1.262), Vector2(-0.05, 1.306),
		Vector2(0.15, 1.337), Vector2(0.36, 1.348), Vector2(0.6, 1.338), Vector2(0.85, 1.303), Vector2(1.1, 1.242), Vector2(1.35, 1.162),
		Vector2(1.6, 1.070), Vector2(1.76, 1.013), Vector2(1.86, 0.992), Vector2(1.93, 0.992), Vector2(1.965, 0.975), Vector2(2.09, 0.925)]
const GLASS_FOOT := [Vector2(-2.09, 0.60), Vector2(-1.5, 0.70), Vector2(-0.86, 0.765), Vector2(-0.4, 0.792), Vector2(0.5, 0.790), Vector2(1.0, 0.745), Vector2(1.4, 0.690),
		Vector2(1.8, 0.640), Vector2(2.09, 0.56)]
const WIDTH := [Vector2(-1.6, 0.888), Vector2(-1.19, 0.900), Vector2(-0.6, 0.884), Vector2(0.2, 0.880), Vector2(0.8, 0.892), Vector2(1.28, 0.908), Vector2(1.7, 0.895)]
## How far in from the plan the wall stands at a height: [height, metres], for the nose, the tail, the flank.
const NOSE_IN := [Vector2(0.165, 0.075), Vector2(0.185, 0.030), Vector2(0.23, 0.012), Vector2(0.40, 0.0), Vector2(0.54, 0.014), Vector2(0.62, 0.040), Vector2(0.78, 0.080)]
const TAIL_IN := [Vector2(0.165, 0.125), Vector2(0.22, 0.070), Vector2(0.33, 0.018), Vector2(0.42, 0.0), Vector2(0.50, 0.004), Vector2(0.525, 0.022), Vector2(0.70, 0.036),
		Vector2(0.86, 0.072), Vector2(0.95, 0.108)]
const FLANK_IN := [Vector2(0.165, 0.052), Vector2(0.24, 0.028), Vector2(0.34, 0.016), Vector2(0.55, 0.002), Vector2(0.68, 0.0), Vector2(0.80, 0.014), Vector2(0.95, 0.048)]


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
	for z: float in [FRONT, BACK]:
		for side: float in [-1.0, 1.0]:
			var turning := new()
			turning.road_wheel(side)
			var hub := Node3D.new()
			hub.position = Vector3(0.0, TYRE, z)
			car._ride.add_child(hub)
			car.hubs.append(hub)
			car.add(turning.mesh(true), car.paint, hub)
	if load_id != "":
		var solid := new()
		var bulbs: Array = [new(), new()]
		if load_id == "tree":
			solid.tree(bulbs)
		else:
			solid.antlers(bulbs)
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
		words.position = Vector3(0.0, 0.652, 2.071) if back else Vector3(0.0, 0.432, -2.125)
		words.rotation.y = 0.0 if back else PI
		car._ride.add_child(words)
	return car


## Turns the wheels, blinks the lamps, and hands the paint the fireworks alight now.
class Turning extends Node3D:
	## Of the real turning: at 30 pictures a second true wheels seem to stand or run backwards.
	const SPIN := 0.2
	var hubs: Array[Node3D] = []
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

	func _process(dt: float) -> void:
		_time += dt
		var moved := (global_position - _was).dot(-global_basis.z) if _was != Vector3.INF else 0.0
		_was = global_position
		_stand(dt)
		if absf(moved) < 5.0:
			for h in hubs:
				h.rotation.x -= moved / TYRE * SPIN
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
		for z: float in [FRONT, BACK]:
			for x: float in [-0.79, 0.79]:
				down.append(float(_road.call("_road_over", global_transform * Vector3(x, 0.0, z))))
		var nose := (down[0] + down[1]) * 0.5
		var tail := (down[2] + down[3]) * 0.5
		var pitch := (nose - tail) / (BACK - FRONT)
		var want := Vector3((nose + tail) * 0.5 + pitch * (FRONT + BACK) * 0.5, pitch, (down[1] + down[3] - down[0] - down[2]) / 3.16)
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
	const NOSE_REACH := 0.66
	const TAIL_REACH := 0.52
	for i in 121:
		var a := i / 120.0 * PI * 0.5
		dense.append(Vector2(WIDTH[0].y * pow(sin(a), 0.80), -HALF + NOSE_REACH * (1.0 - pow(cos(a), 0.80))))
	var z := -HALF + NOSE_REACH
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
	# The round arches stand out of the flank with a crisp edge.
	var axle := FRONT if p.y < 0.0 else BACK
	var ring := Vector2(p.y - axle, maxf(y - TYRE, 0.0)).length()
	inset -= 0.026 * smoothstep(0.487, 0.462, ring) * lerpf(1.0, 0.55, smoothstep(0.44, 0.36, ring)) * (1.0 - end)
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
		row.append(Vector3(p.x, p.y, s.z))
	row[0] = s
	row[count] = Vector3(0.0, high, s.z)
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
		box(Vector3(0.862, 0.172, 0.04), Vector3(0.07, 0.022, 1.62), black, true)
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
	for p: Array in [[Vector3(0, 0.652, 2.055), 1.0], [Vector3(0, 0.432, -2.109), -1.0]]:
		box(p[0], Vector3(0.545, 0.135, 0.022), black, true)
		box(p[0] + Vector3(0, 0, 0.0065 * float(p[1])), Vector3(0.52, 0.112, 0.014), [Color("#d8d9d4"), Vector2(PART_PLASTIC, 0.0)], true)
		box(p[0] + Vector3(-0.243 * float(p[1]), 0, 0.008 * float(p[1])), Vector3(0.034, 0.112, 0.013), [Color("#1f4fa8"), Vector2(PART_PLASTIC, 0.0)], true)
	var first := pos.size()
	var last: Array[Vector3] = []
	for i in 15:
		var x := lerpf(-0.62, 0.62, i / 14.0)
		var bow := x * x * 0.16
		var row: Array[Vector3] = [Vector3(x, 1.022 - bow * 0.3, 1.735 - bow), Vector3(x, 1.062 - bow * 0.3, 1.86 - bow), Vector3(x, 1.074 - bow * 0.3, 1.935 - bow),
				Vector3(x, 1.060 - bow * 0.3, 1.94 - bow), Vector3(x, 1.030 - bow * 0.3, 1.85 - bow)]
		if not last.is_empty():
			for k in 4:
				quad(last[k], row[k], row[k + 1], last[k + 1], black, [Vector3.UP, Vector3.UP, Vector3.BACK, Vector3.DOWN][k])
		last = row
	smooth_from(first)
	# One slim pair of blades wipes the screen, parked.
	for x: float in [-0.52, 0.10]:
		tube(Vector3(x, 0.955, -0.835), Vector3(x + 0.46, 0.985, -0.79), 0.008, dark, 4)


func _wheelhouse(axle: float, dark: Array) -> void:
	var lip := [Color("#23262c"), Vector2(PART_GLOSS, 1.0)]
	for i in 26:
		var u := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.45, PI + 0.45, i / 26.0))
		var v := Vector3.FORWARD.rotated(Vector3.RIGHT, lerpf(-0.45, PI + 0.45, (i + 1) / 26.0))
		var hub := Vector3(0, TYRE, axle)
		var x := (0.918 if axle > 0.0 else 0.909)
		quad(hub + u * 0.356 + Vector3.RIGHT * x, hub + v * 0.356 + Vector3.RIGHT * x, hub + v * 0.346 + Vector3.RIGHT * (x - 0.012),
				hub + u * 0.346 + Vector3.RIGHT * (x - 0.012), lip, Vector3.RIGHT)
		quad(hub + u * 0.346 + Vector3.RIGHT * (x - 0.012), hub + v * 0.346 + Vector3.RIGHT * (x - 0.012), hub + v * 0.346 + Vector3.RIGHT * 0.5,
				hub + u * 0.346 + Vector3.RIGHT * 0.5, dark, -u)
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
	tube(Vector3(0.80, 0.930, -0.545), Vector3(0.90, 0.992, -0.555), 0.021, black, 8)
	var first := pos.size()
	var c := Vector3(0.945, 1.035, -0.555)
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
				return c + Vector3(x * 0.118 * fat, y * (0.064 - 0.010 * x) * fat, -0.085 + t * 0.13)
			var p: Vector3 = at.call(i, k)
			var q: Vector3 = at.call(i + 1, k + 1)
			quad(p, at.call(i, k + 1), q, at.call(i + 1, k), bright, (p + q) * 0.5 - c + Vector3.FORWARD * 0.02)
	smooth_from(first)
	for k in AROUND:
		var u := Vector3(cos(TAU * k / AROUND) * 0.108, sin(TAU * k / AROUND) * 0.055, 0.0)
		var v := Vector3(cos(TAU * (k + 1) / AROUND) * 0.108, sin(TAU * (k + 1) / AROUND) * 0.055, 0.0)
		tri(c + Vector3.BACK * 0.046, c + u + Vector3.BACK * 0.046, c + v + Vector3.BACK * 0.046, _metal("#8fa0ad", 1.0), Vector3.BACK)


# ---- a wheel ----

## Seven pairs of thin spokes, five bolts, the red brake behind. Its axle lies on y = 0.
func road_wheel(side: float) -> void:
	width = 0.9
	radius = 0.0
	xform.basis = Basis.from_scale(Vector3(side, 1, 1))
	var bright := _metal("#e6e8ea", 0.9)
	var barrel := fixed(Color("#24272c"))
	var hub := Vector3(width - TYRE_WIDTH * 0.5 + 0.004, 0.0, 0.0)
	steel_wheel(hub, TYRE, TYRE_WIDTH, RIM, 32)
	var c := hub + Vector3.RIGHT * (TYRE_WIDTH * 0.5)
	turn(c, [Vector2(-0.01, RIM - 0.002), Vector2(0.008, RIM - 0.006), Vector2(0.008, RIM - 0.02), Vector2(-0.01, RIM - 0.028)],
			[bright, bright, bright], 32)
	turn(c, [Vector2(-0.009, RIM - 0.02), Vector2(-0.009, RIM * 0.72), Vector2(-0.006, RIM * 0.72), Vector2(-0.006, 0.0)], [barrel, barrel, _metal("#50555c", 0.4)], 28)
	quad(c + Vector3(-0.004, 0.09, 0.09), c + Vector3(-0.004, 0.15, 0.13), c + Vector3(-0.004, 0.02, 0.2), c + Vector3(-0.004, 0.02, 0.12),
			[Color("#d8261c"), Vector2(PART_GLOSS, 0.4)], Vector3.RIGHT)
	turn(c, [Vector2(0.0, 0.08), Vector2(0.016, 0.068), Vector2(0.016, 0.034), Vector2(0.022, 0.03), Vector2(0.022, 0.0)],
			[bright, bright, bright, _metal("#5b6068", 0.6)], 20)
	for i in 14:
		var pair := -1.0 if i % 2 == 0 else 1.0
		var mid := Vector3.UP.rotated(Vector3.RIGHT, TAU * (i / 2) / 7.0)
		var across := Vector3.RIGHT.cross(mid)
		var prev: Array[Vector3] = []
		for p: Vector3 in [Vector3(0.05, 0.016, 0.0145), Vector3(RIM * 0.6, 0.019, 0.0195), Vector3(RIM - 0.012, 0.007, 0.029)]:
			var base := c + mid * p.x + across * pair * p.z
			var v := across * 0.0118
			var peak := base + Vector3.RIGHT * p.y
			var row: Array[Vector3] = [base - v * 1.3 + Vector3.LEFT * 0.004, peak - v, peak + v, base + v * 1.3 + Vector3.LEFT * 0.004]
			if not prev.is_empty():
				for j in 3:
					quad_flat(prev[j], row[j], row[j + 1], prev[j + 1], bright, Vector3.RIGHT)
			prev = row
	for i in 5:
		turn(c + Vector3.UP.rotated(Vector3.RIGHT, TAU * (i + 0.5) / 5.0) * 0.05, [Vector2(0.017, 0.009), Vector2(0.018, 0.0)], [gap], 6)
	xform = Transform3D.IDENTITY


# ---- what it wears ----

func _bulb(into: RefCounted, at: Vector3, r: float, c: Color) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				into.tri(at + Vector3(x * r, 0, 0), at + Vector3(0, y * r, 0), at + Vector3(0, 0, z * r), [c, Vector2.ZERO], Vector3(x, y, z))


## A small spruce standing on the roof in a red pot, tied down with two straps, lamps wound round it.
func tree(bulbs: Array) -> void:
	var at := Vector3(0.0, 1.32, 0.42)
	var red := [Color("#b3261f"), Vector2(Models.HERO, 0.35)]
	var greens := [[Color("#1d6437"), Vector2(Models.HERO, 0.3)], [Color("#2a7d45"), Vector2(Models.HERO, 0.3)]]
	var under := [Color("#123f24"), Vector2(Models.HERO, 0.15)]
	var bark := fixed(Color("#5e4129"))
	_cone(at + Vector3.UP * 0.0, 0.17, 0.2, 0.17, red, gap)
	_cone(at + Vector3.UP * 0.17, 0.045, 0.045, 0.16, bark, bark)
	for sgn: float in [-1.0, 1.0]:
		tube(at + Vector3(sgn * 0.19, 0.12, 0.0), Vector3(sgn * 0.668, 1.205, 0.42), 0.009, fixed(Color("#6b1f1a")), 5)
		tube(Vector3(sgn * 0.668, 1.205, 0.42), Vector3(sgn * 0.775, 0.99, 0.42), 0.009, fixed(Color("#6b1f1a")), 5)
	# [foot, radius, height] of each skirt of branches: a jagged rim, every second point shorter.
	var skirts := [[0.27, 0.5, 0.5], [0.52, 0.42, 0.46], [0.76, 0.33, 0.42], [0.98, 0.24, 0.42]]
	for i in skirts.size():
		var foot := at + Vector3.UP * float(skirts[i][0])
		var r: float = skirts[i][1]
		var tip := foot + Vector3.UP * float(skirts[i][2])
		for k in 14:
			var a := TAU * (k + i * 0.5) / 14.0
			var b := TAU * (k + 1 + i * 0.5) / 14.0
			var ra := r * (1.0 if k % 2 == 0 else 0.8)
			var rb := r * (0.8 if k % 2 == 0 else 1.0)
			var u := foot + Vector3(cos(a) * ra, -0.05 if k % 2 == 0 else 0.02, sin(a) * ra)
			var v := foot + Vector3(cos(b) * rb, 0.02 if k % 2 == 0 else -0.05, sin(b) * rb)
			tri(u, v, tip, greens[(k + i) % 2], (u + v) * 0.5 - foot + Vector3.UP * 0.2)
			tri(u, v, foot + Vector3.UP * 0.1, under, Vector3.DOWN)
			# Snow on the longer points.
			if k % 2 == 0:
				var s := u.lerp(tip, 0.1) + (u - foot).normalized() * 0.008 + Vector3.UP * 0.012
				var w := (v - u) * 0.3
				tri(s, s + w, u.lerp(tip, 0.34) + Vector3.UP * 0.02, fixed(Color("#e8eef5")), Vector3.UP + (u - foot))
	var n := 0
	for i in 34:
		var h := i / 33.0
		var a := h * TAU * 4.5
		var r := lerpf(0.47, 0.07, h) + 0.02
		_bulb(bulbs[n % 2], at + Vector3(cos(a) * r, 0.31 + h * 0.98, sin(a) * r), 0.034, BULBS[n % BULBS.size()])
		n += 1
	# The star, two-sided, facing along the street.
	var star := at + Vector3.UP * 1.5
	for b: RefCounted in bulbs:
		for k in 5:
			var a := TAU * k / 5.0
			var p := func(t: float, r: float) -> Vector3: return star + Vector3(sin(t) * r, cos(t) * r, 0.0)
			for z: float in [-0.03, 0.03]:
				b.quad(star + Vector3(0, 0, z), p.call(a - PI / 5.0, 0.065), p.call(a, 0.16), p.call(a + PI / 5.0, 0.065),
						[Color("#ffe07a") * 0.8, Vector2.ZERO], Vector3(0, 0, z))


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
	_ball(Vector3(0.0, 0.56, -2.13), 0.12, [Color("#e0231c"), Vector2(Models.HERO, 1.2)])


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
