extends "res://scripts/landmarks/shared.gd"
## The restaurant shell on Plac Europejski, entered from the north-west plaza.

const BBGroundKit := preload("res://scripts/ground_kit.gd")
const BB_PLAZA := Vector2(-2662, 128)
const BB_NAME := "BAR A BUU"
const BB_FRAME := PAL_IRON
const BB_SHELL := PAL_WHITE_STONE
const BB_GLASS := Color("#a2c6c5")
const BB_DARK_GLASS := PAL_GLASS_NAVY
const BB_DAY_GLASS := M_PAVILION + 0.96875
const BB_LIT_GLASS := M_PAVILION + 0.75
const BB_DOOR_RECESS := 0.60
const BB_WARM := Color("#ffe0a6")
const BB_TURQUOISE := Color("#388b85")
## Half the glazed arch's width.
const BB_HALF := 5.2
## Depth, half-width, ridge height, spring height. The white shell swells behind the arch and comes down
## low at the service end (3D view, 2027-01-01).
const BB_SECTIONS := [
	Vector4(0.0, 5.2, 7.0, 3.0),
	Vector4(-3.0, 6.3, 8.3, 3.2),
	Vector4(-6.4, 6.9, 9.0, 3.2),
	Vector4(-10.6, 7.0, 8.8, 2.9),
	Vector4(-14.6, 6.5, 8.0, 2.4),
	Vector4(-18.0, 5.2, 6.6, 1.7),
	Vector4(-20.6, 3.2, 5.0, 1.0),
]
## Front mullions also set out the shell grid. The central three bays stop at the
## doors and the middle entrance opens towards the counter.
const BB_BAYS := [-5.2, -4.7, -3.7, -2.70, -0.90, 0.90, 2.70, 3.7, 4.7, 5.2]
## The two light funnels over the rear half: place (u, v), rim radius, rim height, its drop to the back.
const BB_FUNNELS := [[Vector2(2.4, -13.2), 2.6, 14.8, 1.3], [Vector2(-3.2, -13.4), 2.2, 13.0, 0.6]]


func _find_bar_a_boo() -> void:
	var outline := _landmark("Bar a Boo")
	if outline.size() < 3:
		return
	_add_site("bar_a_boo", [outline])


func _build_bar_a_boo(site: Dictionary) -> void:
	var centre := Vector2(-2644, 146)
	var out := (BB_PLAZA - centre).normalized()
	var along := Vector2(out.y, -out.x)
	var front := centre + out * 10.35
	kit_front_out(front - along * BB_HALF, front + along * BB_HALF, out)
	_o = front
	_g = map.terrain_height(front.x, front.y)
	_mode = M_STONE

	var last := PackedVector3Array()
	var previous := Vector4.ZERO
	for i in BB_SECTIONS.size():
		var section: Vector4 = BB_SECTIONS[i]
		var arch := _bb_section(section)
		if i == 0:
			_bb_front(arch)
		else:
			_bb_shell_bay(last, arch, i)
			for side: float in [-1.0, 1.0]:
				_bb_side(last[0 if side < 0.0 else last.size() - 1],
						arch[0 if side < 0.0 else arch.size() - 1], side, i)
			_bb_floor(previous, section)
		previous = section
		last = arch
	_bb_back(last)
	for funnel: Array in BB_FUNNELS:
		_bb_funnel(funnel[0], funnel[1], funnel[2], funnel[3])
	_bb_interior()
	_bb_terrace()


func _bb_point(u: float, v: float, y: float) -> Vector3:
	var pos := _w(u, v)
	return Vector3(pos.x, y, pos.y)


func _bb_ground(u: float, v: float) -> float:
	var pos := _w(u, v)
	return map.terrain_height(pos.x, pos.y)


func _bb_section(section: Vector4) -> PackedVector3Array:
	var arc := PackedVector3Array()
	for bay: float in BB_BAYS:
		var x := bay / BB_HALF
		var curve := sqrt(maxf(0.0, 1.0 - x * x))
		var u := x * section.y + 0.045 * section.x
		arc.append(_bb_point(u, section.x, _g + lerpf(section.w, section.z, curve)))
	return arc


func _bb_front(arch: PackedVector3Array) -> void:
	var out := Vector3(_b.x, 0.0, _b.y)
	var rim := PackedVector3Array([_bb_point(-BB_HALF, 0.0, _bb_ground(-BB_HALF, 0.0))])
	rim.append_array(arch)
	rim.append(_bb_point(BB_HALF, 0.0, _bb_ground(BB_HALF, 0.0)))
	kit_profile_tube(rim, out, 0.50, BB_SHELL)
	var rail := _g + 3.0
	_kbox(-BB_HALF, BB_HALF, -0.07, 0.10, rail - 0.052, rail + 0.052, BB_FRAME)

	_bb_entrances(rail)

	for i in arch.size() - 1:
		var u0: float = BB_BAYS[i]
		var u1: float = BB_BAYS[i + 1]
		var low0 := _bb_point(u0, 0.0, rail)
		var low1 := _bb_point(u1, 0.0, rail)
		var mid0 := low0.lerp(arch[i], 0.47)
		var mid1 := low1.lerp(arch[i + 1], 0.47)
		if i == 0:
			_bb_front_glass(low0, low1, mid1, BB_DAY_GLASS)
			_bb_front_glass(mid0, mid1, arch[i + 1], BB_DAY_GLASS)
		elif i == arch.size() - 2:
			_bb_front_glass(low0, low1, mid0, BB_DAY_GLASS)
			_bb_front_glass(mid0, mid1, arch[i], BB_DAY_GLASS)
		else:
			_bb_front_glass(low0, low1, mid1, BB_DAY_GLASS)
			_bb_front_glass(low0, mid1, mid0, BB_DAY_GLASS)
			_bb_front_glass(mid0, mid1, arch[i + 1], BB_DAY_GLASS)
			_bb_front_glass(mid0, arch[i + 1], arch[i], BB_DAY_GLASS)
		_beam(mid0, mid1, 0.078, BB_FRAME, false)
		if i > 0:
			_beam(low0, arch[i], 0.095, BB_FRAME, false)
		if u1 <= -2.7 or u0 >= 2.7:
			var foot0 := _bb_point(u0, 0.0, _bb_ground(u0, 0.0) + 0.3)
			var foot1 := _bb_point(u1, 0.0, _bb_ground(u1, 0.0) + 0.3)
			_bb_front_glass(foot0, foot1, low1, BB_LIT_GLASS)
			_bb_front_glass(foot0, low1, low0, BB_LIT_GLASS)
			_bb_plinth(foot0, foot1, out)
			var mullion := foot1 if u1 < 0.0 else foot0
			_beam(mullion, Vector3(mullion.x, rail, mullion.z), 0.095, BB_FRAME, false)
			var left := _w(u0, 0)
			var right := _w(u1, 0)
			_collide_span(PackedVector2Array([left, right]),
					minf(_bb_ground(u0, 0), _bb_ground(u1, 0)) - 0.05, rail, false)

	for u: float in [-0.9, 0.9]:
		_lbox(u, 0.105, 0.05, 0.105, rail + 0.02, rail + 0.20, BB_FRAME)
	_kbox(-2.65, 2.65, 0.19, 0.34, rail + 0.075, rail + 0.75, BB_FRAME)
	kit_face(0.35)
	kit_letters(BB_NAME, 0.0, rail + 0.16, 0.55, BB_WARM, M_NIGHT_LAMP)
	kit_face(0.0)
	_bb_round_sign(out)


## The common ground row draws the plinths and front jambs. The fixed leaves are
## recessed behind the jambs, with a swung leaf at the entrance to the counter.
func _bb_entrances(rail: float) -> void:
	var ground_row := BBGroundKit.on(self)
	var spec := {"kit": "biuro", "units": [{"k": "blank"}], "frame": BB_FRAME, "plinth": PAL_DARK_GRANITE}
	for x: float in [-2.70, -0.90, 0.90, 2.70]:
		var level := _bb_ground(x, 0.0)
		var levels: Array[float] = [level]
		var left := maxf(-2.7, x - 0.09)
		var right := minf(2.7, x + 0.09)
		ground_row.kit_ground_row(left, right, level - 0.05, rail - 0.052, levels, spec)
		for edge: float in [left, right]:
			if absf(edge) == 2.7:
				continue
			var normal := _a if edge > x else -_a
			_wall(_w(edge, -BB_DOOR_RECESS), _w(edge, 0.0), level - 0.05, rail - 0.052, normal, BB_FRAME)
		_collide_span(_rect((left + right) * 0.5, -BB_DOOR_RECESS * 0.5, (right - left) * 0.5, BB_DOOR_RECESS * 0.5),
				level - 0.05, rail - 0.052)
	for u: float in [-1.8, 1.8]:
		var threshold := _bb_ground(u, 0.0)
		var head := rail - 0.052
		var v := -BB_DOOR_RECESS
		_kquad(u - 0.81, u + 0.81, threshold, head, v, BB_FRAME)
		_kquad(u - 0.73, u + 0.73, threshold + 0.11, head - 0.07, v + 0.029, BB_DARK_GLASS, BB_LIT_GLASS)
		_kbox(u + 0.55, u + 0.72, v + 0.039, v + 0.09, threshold + 0.95, threshold + 1.02, PAL_ALUMINIUM)
		_collide_span(PackedVector2Array([_w(u - 0.81, v), _w(u + 0.81, v)]), threshold, head, false)
	_kbox(-2.7, 2.7, -BB_DOOR_RECESS - 0.04, -0.07, rail - 0.052, rail + 0.025, BB_FRAME)

	var hinge := _w(-0.81, -BB_DOOR_RECESS)
	var tip := _w(-0.81, -BB_DOOR_RECESS - 0.82)
	var threshold := _bb_ground(0.0, 0.0)
	var saved_origin := _o
	var saved_axis := _a
	var saved_out := _b
	kit_front(hinge, tip)
	kit_display_window(0.41, threshold + 0.10, rail - 0.08, 0.41, BB_FRAME, BB_DARK_GLASS, true)
	_collide_span(PackedVector2Array([_w(0.0, 0.04), _w(0.82, 0.04)]), threshold + 0.10, rail - 0.08, false)
	_o = saved_origin
	_a = saved_axis
	_b = saved_out
	kit_face(0.0)


func _bb_front_glass(a: Vector3, b: Vector3, c: Vector3, mode: float) -> void:
	var axis := Vector3(_a.x, 0.0, _a.y)
	var origin := Vector3(_o.x, _g, _o.y)
	_mode = mode
	_tri(a, b, c, Vector3(_b.x, 0.0, _b.y), BB_DARK_GLASS,
			Vector2((a - origin).dot(axis) + 7.0, a.y - _g),
			Vector2((b - origin).dot(axis) + 7.0, b.y - _g),
			Vector2((c - origin).dot(axis) + 7.0, c.y - _g), 3.0)
	_mode = M_STONE


func _bb_shell_bay(a: PackedVector3Array, b: PackedVector3Array, bay: int) -> void:
	for j in a.size():
		_beam(a[j], b[j], 0.06, PAL_ALUMINIUM, false)
		if j == a.size() - 1:
			break
		_beam(b[j], b[j + 1], 0.06, PAL_ALUMINIUM, false)
		var solid_edge := not (bay == 3 and j >= 3 and j <= 5)  # the skylight on the crown
		if (bay + j) % 2 == 0:
			_bb_facet(a[j], a[j + 1], b[j], solid_edge, (bay + j) % 3)
			_bb_facet(a[j + 1], b[j + 1], b[j], solid_edge, (bay + j + 1) % 3)
		else:
			_bb_facet(a[j], a[j + 1], b[j + 1], solid_edge, (bay + j) % 3)
			_bb_facet(a[j], b[j + 1], b[j], solid_edge, (bay + j + 1) % 3)


func _bb_facet(a: Vector3, b: Vector3, c: Vector3, solid: bool, shade: int) -> void:
	var uv := Vector2(-1.0, -1.0)
	var color := BB_SHELL.darkened(0.047 * shade) if solid else BB_GLASS.lerp(PAL_GLASS_PALE, float(shade) * 0.22)
	_mode = M_STONE if solid else M_GLASS_ROOF
	_tri(a, b, c, (b - a).cross(c - a).normalized(), color, uv, uv, uv, -1.0)
	_mode = M_STONE


func _bb_side(a: Vector3, b: Vector3, side: float, bay: int) -> void:
	var pa := Vector2(a.x, a.z)
	var pb := Vector2(b.x, b.z)
	var foot_a := Vector3(a.x, map.terrain_height(a.x, a.z) + 0.30, a.z)
	var foot_b := Vector3(b.x, map.terrain_height(b.x, b.z) + 0.30, b.z)
	var normal := Vector3(_a.x, 0.0, _a.y) * side
	var mid := foot_a.lerp(foot_b, 0.54) + normal * 0.16
	_bb_facet(foot_a, mid, a, true, bay % 3)
	_bb_facet(a, mid, b, true, (bay + 1) % 3)
	_bb_facet(mid, foot_b, b, true, (bay + 2) % 3)
	if bay == 2 or bay == 3:  # the oval side windows
		var eye := (foot_a + foot_b) * 0.5 + normal * 0.2
		eye.y += 1.45
		_disc(eye, normal, 1.15, 12, BB_SHELL.darkened(0.15))
		_mode = BB_LIT_GLASS
		_disc(eye + normal * 0.03, normal, 0.98, 12, BB_DARK_GLASS)
		_mode = M_STONE
	_bb_plinth(foot_a, mid, normal)
	_bb_plinth(mid, foot_b, normal)
	_collide_span(PackedVector2Array([pa, Vector2(mid.x, mid.z), pb]),
			minf(foot_a.y, foot_b.y) - 0.35, maxf(maxf(foot_a.y, foot_b.y), minf(a.y, b.y)), false)


## A white funnel growing out of the shell, with a dark glass lid sunk in its thick rim.
func _bb_funnel(at: Vector2, radius: float, height: float, drop: float) -> void:
	const SIDES := 12
	var rings: Array[PackedVector3Array] = []
	for level: Vector2 in [Vector2(5.6, 1.5), Vector2(8.6, 1.16), Vector2(11.0, 1.0), Vector2(height, 1.04)]:
		var ring := PackedVector3Array()
		for k in SIDES + 1:
			var dir := Vector2.from_angle(TAU * k / SIDES)
			var y := level.x + (dir.y * drop * 0.5 if level.x == height else 0.0)
			ring.append(_bb_point(at.x + dir.x * radius * level.y, at.y + dir.y * radius * level.y, _g + y))
		rings.append(ring)
	for i in rings.size() - 1:
		for k in SIDES:
			var a := rings[i][k]
			var b := rings[i][k + 1]
			var c := rings[i + 1][k + 1]
			var d := rings[i + 1][k]
			if (i + k) % 2 == 0:
				_bb_facet(b, a, d, true, (i + k) % 3)
				_bb_facet(b, d, c, true, (i + k + 1) % 3)
			else:
				_bb_facet(b, a, c, true, (i + k) % 3)
				_bb_facet(a, d, c, true, (i + k + 1) % 3)
	var rim := rings[-1]
	var middle := Vector3.ZERO
	for k in SIDES:
		middle += rim[k] / SIDES
	var lid := PackedVector3Array()
	for p in rim:
		lid.append(p.lerp(middle, 0.16) - Vector3.UP * 0.25)
	var uv := Vector2(-1.0, -1.0)
	for k in SIDES:
		_beam(rim[k], rim[k + 1], 0.34, BB_SHELL, false)
		_quad(rim[k + 1], rim[k], lid[k], lid[k + 1], (rim[k] - rim[k + 1]).cross(lid[k] - rim[k + 1]).normalized(), BB_SHELL.darkened(0.12))
		_mode = BB_LIT_GLASS
		_tri(lid[k + 1], lid[k], middle - Vector3.UP * 0.25, Vector3.UP, BB_DARK_GLASS, uv, uv, uv, -1.0)
		_mode = M_STONE


func _bb_plinth(a: Vector3, b: Vector3, normal: Vector3) -> void:
	_quad(a - Vector3.UP * 0.35, b - Vector3.UP * 0.35, b, a, normal, PAL_DARK_GRANITE)


func _bb_back(arch: PackedVector3Array) -> void:
	var out := Vector3(-_b.x, 0.0, -_b.y)
	for i in arch.size() - 1:
		var a := arch[i]
		var b := arch[i + 1]
		var p := Vector3(a.x, map.terrain_height(a.x, a.z) + 0.3, a.z)
		var q := Vector3(b.x, map.terrain_height(b.x, b.z) + 0.3, b.z)
		_bb_facet(p, q, b, true, i % 3)
		_bb_facet(p, b, a, true, (i + 1) % 3)
		_beam(p, a, 0.05, PAL_ALUMINIUM, false)
		_bb_plinth(p, q, out)
		_collide_span(PackedVector2Array([Vector2(p.x, p.z), Vector2(q.x, q.z)]),
				minf(p.y, q.y) - 0.35, maxf(maxf(p.y, q.y), minf(a.y, b.y)), false)


func _bb_floor(a: Vector4, b: Vector4) -> void:
	var u0 := -a.y + a.x * 0.045
	var u1 := a.y + a.x * 0.045
	var v0 := -b.y + b.x * 0.045
	var v1 := b.y + b.x * 0.045
	_quad(_bb_point(u0, a.x, _bb_ground(u0, a.x) + 0.045), _bb_point(u1, a.x, _bb_ground(u1, a.x) + 0.045),
			_bb_point(v1, b.x, _bb_ground(v1, b.x) + 0.045), _bb_point(v0, b.x, _bb_ground(v0, b.x) + 0.045),
			Vector3.UP, PAL_WARM_GRANITE)


func _bb_round_sign(out: Vector3) -> void:
	var c := _bb_point(4.65, 0.68, _g + 3.88)
	var side := Vector3(_a.x, 0.0, _a.y)
	_beam(c + Vector3.UP * 0.68 - out * 0.68,
			c + Vector3.UP * 0.68, 0.075, BB_FRAME, false)
	_beam(c + Vector3.UP * 0.68, c + Vector3.UP * 0.38, 0.075, BB_FRAME, false)
	_mode = M_STONE
	_disc(c, side, 0.52, 12, BB_FRAME)
	for face: float in [-1.0, 1.0]:
		_mode = M_NIGHT_LAMP
		_disc(c + face * side * 0.03, side * face, 0.42, 12, BB_TURQUOISE)
	_mode = M_STONE


func _bb_interior() -> void:
	# A crescent counter with a separate pale top and a continuous warm kick light.
	var base := _bb_ground(0.0, -9.0) + 0.045
	var origin := _w(0.0, -8.8)
	var counter := PackedVector2Array()
	var front := PackedVector2Array()
	for i in range(11):
		var dir := Vector2.from_angle(lerpf(0.17, PI - 0.17, i / 10.0))
		front.append(origin + _a * dir.x * 3.36 + _b * dir.y * 2.9)
		counter.append(front[-1])
	for i in range(10, -1, -1):
		var dir := Vector2.from_angle(lerpf(0.17, PI - 0.17, i / 10.0))
		counter.append(origin + _a * dir.x * 2.65 + _b * dir.y * 2.18)
	counter = kit_ccw(counter)
	_prism(counter, base - 0.12, base + 1.03, BB_TURQUOISE, Color.TRANSPARENT, M_STONE)
	_prism(_ring_out(counter, 0.07), base + 1.03, base + 1.15, PAL_DARK_GRANITE, PAL_PALE_CONCRETE, M_STONE, M_STONE)
	for i in range(1, front.size()):
		var a := front[i - 1]
		var b := front[i]
		var out := ((a + b) * 0.5 - origin).normalized() * 0.034
		_beam(Vector3(a.x + out.x, base + 0.18, a.y + out.y),
				Vector3(b.x + out.x, base + 0.18, b.y + out.y), 0.06, BB_WARM, false, M_NIGHT_LAMP)
	var ceiling := _circle(_w(0.0, -7.3), 2.65, 16)
	_prism(ceiling, _g + 4.33, _g + 4.47, BB_SHELL, BB_SHELL, M_STONE, M_STONE)
	_cap(_circle(_w(0.0, -7.3), 2.58, 16), _g + 4.32, BB_SHELL)
	_mode = M_NIGHT_LAMP
	_cap(_circle(_w(0.0, -7.3), 0.91, 12), _g + 4.27, BB_WARM)
	_mode = M_STONE
	for u: float in [-1.0, 1.0]:
		_beam(_bb_point(u, -7.3, _g + 4.47), _bb_point(u, -7.3, _g + 6.84), 0.06, PAL_ALUMINIUM, false)


func _bb_terrace() -> void:
	# Keep the central approach open. Each terrace fixture samples the pavement at its foot.
	for u: float in [-5.4, -2.9, 2.9, 5.4]:
		kit_hedge_planter(u, 8.10, _bb_ground(u, 8.10), Vector2(2.15, 0.68), PAL_DARK_GRANITE, PAL_PATINA_COPPER)
		_collide_span(_rect(u, 8.10, 1.075, 0.34), _bb_ground(u, 8.10), _bb_ground(u, 8.10) + 0.8)
	for i in 6:
		var u: float = [-5.0, -2.8, 2.8, 5.0, -4.0, 4.0][i]
		var v := 2.9 if i < 4 else 5.9
		var at := _w(u, v)
		var g := _bb_ground(u, v)
		_prism(_circle(at, 0.075, 6), g, g + 0.76, BB_FRAME, Color.TRANSPARENT, M_STONE)
		_prism(_circle(at, 0.58, 10), g + 0.75, g + 0.83, BB_FRAME, PAL_TIMBER, M_STONE, M_STONE)
		_collide_span(_circle(at, 0.58, 6), g, g + 0.83)
		for offset: float in [-0.82, 0.82]:
			var ground := _bb_ground(u, v + offset)
			_lbox(u, v + offset, 0.22, 0.19, ground + 0.42, ground + 0.48, BB_TURQUOISE)
			_lbox(u, v + offset, 0.14, 0.13, ground, ground + 0.42, BB_FRAME)
			_lbox(u, v + offset * 1.21, 0.22, 0.045, ground + 0.47, ground + 0.89, BB_TURQUOISE)
		if i in [0, 3, 4]:
			_prism(_circle(at, 0.045, 6), g + 0.83, g + 3.12, BB_FRAME, Color.TRANSPARENT, M_STONE)
			_pyramid(_circle(at, 1.15, 8), g + 2.66, g + 3.13, PAL_CREAM_STONE)

	for side: float in [-1.0, 1.0]:
		var u := side * 6.4
		var y := _bb_ground(u, 7.5)
		_lbox(u, 7.5, 0.075, 0.075, y, y + 3.50, BB_FRAME)
		var start := _bb_point(side * 4.5, 0.10, _g + 4.9)
		var end := _bb_point(u, 7.5, y + 3.46)
		var prev := start
		for i in range(1, 10):
			var t := i / 9.0
			var at := start.lerp(end, t) - Vector3.UP * (0.60 * sin(PI * t))
			kit_stay(prev, at, Vector3.UP, 0.028, BB_FRAME)
			if i < 9:
				_beam(at, at - Vector3.UP * 0.105, 0.075, BB_WARM, false, M_NIGHT_LAMP)
			prev = at
