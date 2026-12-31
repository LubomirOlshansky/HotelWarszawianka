extends "res://scripts/place.gd"
## Pavements and yards around Plac Teatralny. Frames are in metres (x east, z south).
## Props and the cast share the city's place batches. The parking and drive-through gaps stay open.

const Kit := preload("res://scripts/place_kit.gd")
const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")

const WEST_BUS := Vector2(-761.9, -1002.5)
const WEST_NORTH := Vector2(-0.235, -0.972)
const EAST_BUS := Vector2(-752, -1010)
const EAST_NORTH := Vector2(-0.236, -0.972)
const TERRACE_START := Vector2(-848, -991)
const TERRACE_END := Vector2(-824, -1008)
const PORCH := Vector2(-953, -1100)
const PORCH_OUT := Vector2(-0.57, -0.822)
const GARDEN := Vector2(-757, -1128)
const GARDEN_AXIS := Vector2(0.927, -0.375)
const FLATS := Vector2(-1125, -965)
const FLATS_AXIS := Vector2(0.9285, 0.3714)
const PITCH := Vector2(-1112, -938)
const PITCH_AXIS := Vector2(0.7071, -0.7071)

const CREAM := Color("#f0e2c2")
const INK := Color("#282b34")
const STEEL := Color("#555c60")
const BRASS := Color("#ae893d")
const LAMP := Color("#ffd698")
const WINE := Color("#7c2036")
const GRAVEL := Color("#bfb39a")
const AUTUMN := [Color("#577642"), Color("#b89936"), Color("#a95534")]
const COATS := [Color("#454d65"), Color("#9d6d53"), Color("#706d51"), Color("#c0a587"), Color("#643951")]
const LEGS := [Color("#343b49"), Color("#41464a"), Color("#514843")]
const WALK := {"thigh_l": Vector3(22, 0, -3), "thigh_r": Vector3(-19, 0, 3),
		"shin_r": Vector3(23, 0, 0), "upper_l": Vector3(-15, 0, 0), "upper_r": Vector3(18, 0, 0)}
const CUP := {"upper_r": Vector3(22, 0, 0), "fore_r": Vector3(67, 0, 0)}
const PHOTO := {"upper_r": Vector3(80, 0, -8), "fore_r": Vector3(15, 0, 0), "long_hair": true}

## The race street kit, loaded only while this place is built: preloaded, its 2,400 lines would join
## the launch's first compile and cost 24 MB there (check_load_memory.gd).
var _street: GDScript


func build() -> void:
	_street = load("res://scripts/street_parts.gd")
	_pour_area(_bus_loop, WEST_BUS, "FochaBusLoop")
	_pour_area(_opera_terrace, TERRACE_START, "FochaTerrace")
	_pour_area(_opera_front, PORCH, "OperaArrival")
	_pour_area(_side_gate, Vector2(-868, -1072), "MolieraSideGate")
	_pour_area(_arcade_yard, Vector2(-797, -1082), "ArcadeYard")
	_pour_area(_garden_yard, GARDEN, "GardenYard")
	_pour_area(_offices, Vector2(-1033, -985), "OfficeYard")
	_pour_area(_flats, FLATS, "FlatsGardens")
	_pour_area(_school_pitch, PITCH, "SchoolPitch")
	_pour_area(_metropolitan, Vector2(-829, -971), "MetropolitanForecourt")


func _pour_area(dress: Callable, anchor: Vector2, label: String) -> void:
	var st := Kit.tool()
	dress.call(st)
	# ParkDetails already pours the monuments in each of these cells without cast shadows.
	pour(st, false, label, anchor)


func _at(p: Vector2, lift := 0.0) -> Vector3:
	return Vector3(p.x, map.ground_height(p.x, p.y) + lift, p.y)


func _along(p: Vector2, axis: Vector2, lift := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-axis.y, axis.x)), _at(p, lift))


func _face(p: Vector2, nose: Vector2, lift := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-nose.x, -nose.y)), _at(p, lift))


## A rectangular finish draped to the ground at its corners.
func _patch(st: SurfaceTool, p: Vector2, axis: Vector2, half: Vector2, col: Color, lift: float) -> void:
	var u := axis * half.x
	var v := Vector2(-axis.y, axis.x) * half.y
	Kit.face(st, [_at(p - u - v, lift), _at(p + u - v, lift),
			_at(p + u + v, lift), _at(p - u + v, lift)], Vector3.UP, col)


## A static posed figure with its own clothing colours in the shared actor material.
func _figure(st: SurfaceTool, xf: Transform3D, coat: Color, trousers: Color, pose: Dictionary, scale := Vector3.ONE) -> void:
	var look := pose.duplicate()
	look["coat"] = pose.get("coat", false) # Resolve the kit's optional clothes before pouring.
	var person := Models.person_shape(look, look["coat"] or look.get("long_hair", false), true)
	for i in range(0, person.pos.size(), 3):
		if person.pos[i] == person.pos[i + 1]:
			continue
		var part := person.uv[i].x
		var col := person.col[i]
		if part == Models.PAINT:
			col = coat
		elif part == Models.TROUSERS:
			col = trousers
		for j in range(i, i + 3):
			st.set_color(col)
			st.set_normal((xf.basis * (person.nrm[j] / scale)).normalized())
			st.set_uv(Vector2(Models.FIXED, 0))
			st.add_vertex(xf * (person.pos[j] * scale))


## One bus waits by the island and two in line along the garden, all behind the zebras.
## [Description, centre, heading], the same frames used by the bus models and the lane check.
static func standing() -> Array:
	return [
		["west articulated bus", WEST_BUS, WEST_NORTH],
		["first east articulated bus", EAST_BUS, EAST_NORTH],
		["second east articulated bus", EAST_BUS - EAST_NORTH * 19.6, EAST_NORTH],
	]


func _bus_loop(st: SurfaceTool) -> void:
	for bus: Array in standing():
		var xf := _face(bus[1], bus[2], 0.06)
		var model := Models.bus_shape(Models.BUS_ARTIC, false, true)
		for k in range(0, model.pos.size(), 3):
			if model.pos[k] == model.pos[k + 1]:
				continue
			for j in range(k, k + 3):
				st.set_color(model.col[j])
				st.set_normal(xf.basis * model.nrm[j])
				st.set_uv(model.uv[j])
				st.add_vertex(xf * model.pos[j])
	# The island to the right of the west bus. The front door is 8 m along its nose.
	var right := Vector2(-WEST_NORTH.y, WEST_NORTH.x)
	var door := WEST_BUS + WEST_NORTH * 8.0
	var driver := _face(door + right * 2.0, right, 0.09)
	_figure(st, driver, Color("#394964"), INK, CUP)
	_coffee(st, driver, Vector3(0.28, 1.34, -0.30))
	var stop := door + right * 3.0
	Props.add_stop_post(st, _face(stop + WEST_NORTH * 1.0, -right, 0.09))
	Props.add_long_bench(st, _face(stop - WEST_NORTH * 5.8 + right * 0.53, -right, 0.09), 1.8)
	for i in 5:
		var p := stop - WEST_NORTH * (0.3 + 1.03 * i) + right * (0.25 * (i % 2))
		Props.add_person(st, _face(p, -right.rotated(0.16 * i), 0.09), COATS[i], LEGS[i % 3])


func _opera_terrace(st: SurfaceTool) -> void:
	var axis := (TERRACE_END - TERRACE_START).normalized()
	var out := Vector2(-axis.y, axis.x)
	for i in 8:
		var p := TERRACE_START.lerp(TERRACE_END, i / 7.0)
		var xf := _along(p, axis, 0.07)
		Props.add_cafe_set(st, xf, CREAM, 3.6, INK)
		_warm_lamp(st, xf, Vector3(-0.26, 0.79, 0.0))
		if i == 7:
			continue
		for side in ([-1.0, 1.0] if i in [1, 3, 5] else [1.0 if i % 2 == 0 else -1.0]):
			var guest := _face(p + out * side * 0.72, -out * side, 0.07)
			_figure(st, guest, COATS[(i + int(side > 0.0)) % 5], LEGS[i % 3], Models.PERSON_SIT)
	# The waiter is in front of the canopy edge, so the tray and apron show from above.
	var waiter := _face(TERRACE_START.lerp(TERRACE_END, 0.53) + out * 2.25, -out, 0.07)
	_figure(st, waiter, Color("#f5eee1"), INK, CUP)
	Props._xbox(st, waiter, Vector3(0, 0.9, -0.16), Vector3(0.4, 0.52, 0.06), INK)
	Props.serving_tray(st, waiter * Vector3(0.29, 1.35, -0.37))
	for p: Vector2 in [TERRACE_START - axis * 2.65, TERRACE_END + axis * 2.65]:
		_street.stand(st, _along(p, axis, 0.07).scaled_local(Vector3(0.66, 0.66, 1.1)), "planters", 2.6, AUTUMN[0])


func _warm_lamp(st: SurfaceTool, xf: Transform3D, foot: Vector3) -> void:
	Props._xbox(st, xf, foot + Vector3.UP * 0.04, Vector3(0.12, 0.08, 0.12), BRASS)
	Props._xbox(st, xf, foot + Vector3.UP * 0.15, Vector3(0.18, 0.13, 0.18), LAMP, Models.LIT_SIGN)


func _coffee(st: SurfaceTool, xf: Transform3D, hand: Vector3) -> void:
	Props._xbox(st, xf, hand, Vector3(0.10, 0.14, 0.10), Color("#d4ad7e"))
	Props._xbox(st, xf, hand + Vector3.UP * 0.081, Vector3(0.12, 0.032, 0.12), CREAM)


func _opera_front(st: SurfaceTool) -> void:
	var cross := Vector2(-PORCH_OUT.y, PORCH_OUT.x)
	var carpet := Color("#aa2939")
	for i in 4:
		var p := PORCH + PORCH_OUT * (1.75 + i * 3.5)
		_patch(st, p, PORCH_OUT, Vector2(1.75, 1.33), carpet, 0.10)
	for s: float in [-1.0, 1.0]:
		var edge := PORCH + cross * (1.49 * s)
		var last := Vector3.ZERO
		# Four posts: a longer line over the pavement reads as a wall that a car drives through.
		for i in 4:
			var p := edge + PORCH_OUT * (1.15 + i * 2.35)
			var post := _along(p, PORCH_OUT, 0.07)
			Props._xbox(st, post, Vector3(0, 0.47, 0), Vector3(0.085, 0.88, 0.085), BRASS)
			_warm_lamp(st, post, Vector3.UP * 0.91)
			var peg := post * Vector3(0, 0.81, 0)
			if i > 0:
				var sag := last.lerp(peg, 0.5) - Vector3.UP * 0.15
				for side: float in [-1.0, 1.0]:
					var up := Vector3.UP * 0.05
					var normal := post.basis.z * side
					Kit.face(st, [last, sag, sag + up, last + up], normal, WINE)
					Kit.face(st, [sag, peg, peg + up, sag + up], normal, WINE)
			last = peg
		var poster := PORCH + cross * (5.8 * s) + PORCH_OUT * 3.2
		_street.stand(st, _along(poster, cross, 0.07), "column", 1.3,
				Color("#a34c40") if s < 0.0 else Color("#547487"))
		var banner := PORCH + cross * (8.3 * s) + PORCH_OUT * 1.6
		_flag(st, _along(banner, cross * s, 0.06), 5.6, [WINE])
	# Five arrivals and a sixth pair framing a photo of the porch.
	for i in 5:
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := PORCH + PORCH_OUT * (10.9 - i * 1.8) + cross * side * (0.38 if i < 3 else 2.8)
		var a := _face(p - cross * 0.38, -PORCH_OUT.rotated(0.11 * side), 0.10)
		var b := _face(p + cross * 0.38 + PORCH_OUT * 0.26, -PORCH_OUT, 0.10)
		_figure(st, a, COATS[i], LEGS[i % 3], WALK.merged({"coat": true}))
		_figure(st, b, WINE.lightened(i * 0.10), INK, WALK.merged({"coat": true, "long_hair": true}))
	var pic := PORCH + cross * 4.0 + PORCH_OUT * 9.0
	var photographer := _face(pic + cross * 0.75, -PORCH_OUT.rotated(-0.25), 0.07)
	_figure(st, photographer, COATS[0], INK, PHOTO)
	Props._xbox(st, photographer, Vector3(0.33, 1.43, -0.55), Vector3(0.14, 0.07, 0.055), INK)
	_figure(st, _face(pic, -PORCH_OUT, 0.07), COATS[3], LEGS[0], {"coat": true})


func _flag(st: SurfaceTool, xf: Transform3D, height: float, bands: Array) -> void:
	Props._xbox(st, xf, Vector3.UP * (height * 0.5), Vector3(0.085, height, 0.085), STEEL.lightened(0.2))
	Props._xbox(st, xf, Vector3.UP * 0.12, Vector3(0.26, 0.24, 0.26), STEEL)
	for i in bands.size():
		var h := 1.65 / bands.size()
		var y := height - 0.16 - i * h
		for k in 3:
			var a := Vector3(0.02 + 0.58 * k, y, sin(k * 1.6) * 0.14)
			var b := Vector3(0.60 + 0.58 * k, y, sin((k + 1) * 1.6) * 0.14)
			for side: float in [-1.0, 1.0]:
				Kit.face(st, [xf * a, xf * b, xf * (b - Vector3.UP * h), xf * (a - Vector3.UP * h)],
						xf.basis.z * side, (bands[i] as Color).darkened(0.04 * k))


func _side_gate(st: SurfaceTool) -> void:
	# Set the little audience along the wall, on the same side of the gate.
	var p := Vector2(-868.9, -1073.9)
	var sight := Vector2(0.45, -0.893)
	var cross := Vector2(-sight.y, sight.x)
	var tenor := _face(p, sight, 0.07)
	var pose := {"upper_r": Vector3(14, 0, 105), "fore_r": Vector3(12, 0, 0), "head": Vector3(-12, 0, 0)}
	_figure(st, tenor, INK, INK, pose, Vector3(1.35, 1.12, 1.32))
	Props._xbox(st, tenor, Vector3(0, 1.44, -0.185), Vector3(0.2, 0.29, 0.06), CREAM)
	Props._xbox(st, tenor, Vector3(0, 1.56, -0.225), Vector3(0.20, 0.072, 0.052), WINE)
	for side: float in [-1.0, 1.0]:
		Props._xbox(st, tenor, Vector3(side * 0.175, 0.87, 0.14),
				Vector3(0.21, 0.62, 0.16), INK)
	_howling_dachshund(st, _face(p + cross * 1.26 + sight * 0.15, sight, 0.07))
	var pigeons := Props.pigeon_arrays(false)
	for i in 5:
		var at := p + sight * 2.4 + cross * ((i - 2) * 0.57)
		var bird := _face(at, (p - at).normalized(), 0.07).scaled_local(Vector3.ONE * 0.64)
		Models.append_arrays(st, pigeons, bird)


func _howling_dachshund(st: SurfaceTool, xf: Transform3D) -> void:
	var coat := Color("#543326")
	var tan := Color("#ad7040")
	Props._xbox(st, xf, Vector3(0, 0.28, 0.02), Vector3(0.27, 0.23, 0.77), coat)
	for x: float in [-0.092, 0.092]:
		for z: float in [-0.24, 0.32]:
			Props._xbox(st, xf, Vector3(x, 0.105, z), Vector3(0.073, 0.21, 0.085), tan)
	var head := xf * Transform3D(Basis(Vector3.RIGHT, 0.56), Vector3(0, 0.47, -0.35))
	Props._xbox(st, head, Vector3.ZERO, Vector3(0.21, 0.21, 0.24), coat)
	Props._xbox(st, head, Vector3(0, 0.04, -0.16), Vector3(0.14, 0.105, 0.21), tan)
	Props._xbox(st, head, Vector3(0, -0.065, -0.145), Vector3(0.12, 0.055, 0.17), coat)
	for x: float in [-0.12, 0.12]:
		Props._xbox(st, head, Vector3(x, -0.09, 0.035), Vector3(0.075, 0.21, 0.135), coat.darkened(0.24))
	Props._xbeam(st, xf, Vector3(0, 0.32, 0.36), Vector3(-0.12, 0.56, 0.62), 0.05, 0.06, coat)


func _arcade_yard(st: SurfaceTool) -> void:
	var centre := Vector2(-797, -1082)
	_cobbles(st, centre, Vector2.RIGHT, Vector2(13.6, 44.0), Color("#795650"))
	# Keep the length of the yard open. The shelter and the playthings sit at the margins.
	var shelter := _along(Vector2(-801.5, -1098.0), Vector2.DOWN, 0.09)
	var wood := Color("#6f5144")
	Props._xbox(st, shelter, Vector3(0, 2.14, 0), Vector3(3.35, 0.16, 2.14), INK)
	Props._xbox(st, shelter, Vector3(0, 0.96, 0.93), Vector3(3.05, 1.9, 0.09), wood)
	for x: float in [-1.47, 1.47]:
		Props._xbox(st, shelter, Vector3(x, 1.03, -0.10), Vector3(0.12, 2.06, 1.9), wood)
	for i in 2:
		_bin(st, shelter * Transform3D(Basis.IDENTITY, Vector3(i * 0.98 - 0.49, 0, -0.15)),
				Color("#536c48") if i == 0 else Color("#485968"))
	_street.stand(st, _along(Vector2(-801.3, -1094.8), Vector2.DOWN, 0.09), "scooters", 0.85, Color("#ceac48"))
	Props.add_long_bench(st, _along(Vector2(-801.7, -1067.0), Vector2.UP, 0.09), 1.8)
	var frame := _along(Vector2(-792.5, -1085.5), Vector2.DOWN, 0.09)
	for x: float in [-1.35, 1.35]:
		Props._xbox(st, frame, Vector3(x, 0.93, 0), Vector3(0.10, 1.86, 0.10), STEEL)
	Props._xbox(st, frame, Vector3(0, 1.87, 0), Vector3(2.8, 0.085, 0.10), STEEL)
	Props._xbox(st, frame, Vector3(-0.40, 1.46, 0.062), Vector3(0.92, 0.86, 0.11), Color("#a25548"))
	Props._xbox(st, frame, Vector3(-0.40, 1.18, -0.035), Vector3(0.92, 0.13, 0.028), CREAM)
	_tricycle(st, _face(Vector2(-801.0, -1068.7), Vector2(0.28, -0.96), 0.09))
	for i in 3:
		_ivy(st, Vector2(-790.23, -1095.0 + i * 11.0), i)


func _cobbles(st: SurfaceTool, p: Vector2, axis: Vector2, size: Vector2, ink: Color) -> void:
	_patch(st, p, axis, size * 0.5, ink.darkened(0.17), 0.076)
	var across := Vector2(-axis.y, axis.x)
	var cols := ceili(size.x / 2.3)
	var rows := ceili(size.y / 2.2)
	var step := size / Vector2(cols, rows)
	for r in rows:
		for c in cols - 1:
			var x := (c + 0.8 + (r % 2) * 0.4) * step.x - size.x * 0.5
			var z := (r + 0.5) * step.y - size.y * 0.5
			var col := ink.lightened(0.035 * ((c * 13 + r * 17) % 5))
			_patch(st, p + axis * x + across * z, axis, step * Vector2(0.475, 0.47), col, 0.103)


func _bin(st: SurfaceTool, xf: Transform3D, colour: Color) -> void:
	Props._xbox(st, xf, Vector3(0, 0.54, 0), Vector3(0.66, 0.90, 0.61), colour)
	Props._xbox(st, xf, Vector3(0, 1.01, -0.03), Vector3(0.76, 0.095, 0.75), colour.darkened(0.24))
	Props._xbox(st, xf, Vector3(0, 1.087, 0.16), Vector3(0.24, 0.06, 0.08), INK)
	for x: float in [-0.32, 0.32]:
		Props._xbox(st, xf, Vector3(x, 0.12, 0.25), Vector3(0.13, 0.24, 0.21), INK)


func _tricycle(st: SurfaceTool, xf: Transform3D) -> void:
	var red := Color("#cf5037")
	var tires := Models.Shape.new()
	for spec: Vector3 in [Vector3(0, 0.19, -0.36), Vector3(-0.25, 0.15, 0.28), Vector3(0.25, 0.15, 0.28)]:
		tires.wheel(spec, spec.y + 0.015, 0.075, 6, -1.0 if spec.x < 0.0 else 1.0,
				Models.fin(INK), Models.fin(CREAM), 0, false, 0.041)
	Models.append_arrays(st, [tires.pos, tires.nrm, null, tires.col, tires.uv], xf)
	Props._xbeam(st, xf, Vector3(0, 0.24, 0.30), Vector3(0, 0.55, -0.33), 0.08, 0.08, red)
	Props._xbox(st, xf, Vector3(0, 0.15, 0.28), Vector3(0.51, 0.05, 0.06), STEEL)
	Props._xbox(st, xf, Vector3(0, 0.45, 0.15), Vector3(0.20, 0.09, 0.22), CREAM)
	Props._xbox(st, xf, Vector3(0, 0.46, -0.36), Vector3(0.055, 0.53, 0.055), red)
	Props._xbox(st, xf, Vector3(0, 0.72, -0.36), Vector3(0.44, 0.065, 0.07), INK)


## Three irregular sprays against the east wall, each supported by a stem from the yard.
func _ivy(st: SurfaceTool, root: Vector2, patch: int) -> void:
	var foot := _at(root, 0.08)
	var height := [3.5, 4.6, 2.9][patch] as float
	var offsets := [0.0, -0.25, 0.38, -0.56, 0.49, -0.66, 0.26, -0.22]
	var stem := Color("#574732")
	Props.beam(st, foot, foot + Vector3.UP * height, 0.075, 0.07, stem)
	for i in 8:
		var y := 0.28 + i * (height - 0.4) / 8.0
		var base := foot + Vector3(0, y, 0)
		var leaf := base + Vector3(-0.05, 0.19, offsets[(i + patch) % 8])
		Props.beam(st, base, leaf, 0.045, 0.045, stem)
		var wide := 0.37 + 0.09 * ((i * 3 + patch) % 4)
		var tip := leaf + Vector3(-0.22, 0.10, 0)
		var col: Color = AUTUMN[(i * 2 + patch) % 3]
		Kit.face(st, [leaf + Vector3(0, -0.16, -wide), leaf + Vector3(0, 0.39, -wide * 0.5),
				tip + Vector3.UP * 0.36, tip], Vector3.LEFT, col)
		Kit.face(st, [tip, tip + Vector3.UP * 0.36, leaf + Vector3(0, 0.28, wide),
				leaf + Vector3(0, -0.19, wide * 0.75)], Vector3.LEFT, col.lightened(0.1))


func _garden_yard(st: SurfaceTool) -> void:
	var axis := GARDEN_AXIS
	var cross := Vector2(-axis.y, axis.x)
	# The loop leaves the existing trees on the island and has gaps in the two low hedge runs.
	for side: float in [-1.0, 1.0]:
		for i in 7:
			var p := GARDEN + axis * ((i - 3) * 8.0) + cross * side * 5.8
			_patch(st, p, axis, Vector2(4.0, 0.8), GRAVEL, 0.065)
		_patch(st, GARDEN + axis * side * 27.2, cross, Vector2(5.0, 0.8), GRAVEL, 0.065)
		for u: float in [-19.8, 0.0, 19.8]:
			Props.add_long_bench(st, _along(GARDEN + axis * u + cross * side * 7.0, axis * side), 1.95)
		for u: float in [-15.8, -5.3, 5.3, 15.8]:
			var bed := GARDEN + axis * u + cross * side * 2.7
			_patch(st, bed, axis, Vector2(4.7, 1.95), Color("#718250"), 0.075)
			_street.stand(st, _along(bed + cross * side * 1.58, axis).scaled_local(Vector3(1, 0.56, 0.82)),
					"hedge", 8.9, AUTUMN[0])
			for i in 3:
				var p := bed + axis * ((i - 1) * 2.5) - cross * side * 0.5
				Kit.bush(st, _at(p, 0.085), 0.70 + 0.12 * (i % 2), 0.62 + 0.26 * (i % 2), AUTUMN[i])
	var sand := GARDEN - axis * 23.3 - cross * 0.85
	_sandpit(st, _along(sand, axis, 0.065))
	_laundry(st, _along(GARDEN + axis * 23.2 - cross * 2.8, cross, 0.06))
	_chess(st, GARDEN + axis * 3.6 + cross * 7.1, axis)
	var student := _face(GARDEN - axis * 19.8 + cross * 6.88, -cross, 0.10)
	_figure(st, student, Color("#647ca2"), INK, Models.PERSON_SIT)
	var laptop := student * Transform3D(Basis.IDENTITY, Vector3(0, 0.61, -0.34))
	Props._xbox(st, laptop, Vector3.ZERO, Vector3(0.36, 0.045, 0.27), INK)
	Props._xbox(st, laptop.rotated_local(Vector3.RIGHT, -0.19), Vector3(0, 0.13, -0.14),
			Vector3(0.36, 0.24, 0.04), Color("#7c9aab"))


func _sandpit(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0, 0.114, 0), Vector3(3.43, 0.132, 2.32), Color("#d8b66e"))
	for side: float in [-1.0, 1.0]:
		Props._xbox(st, xf, Vector3(side * 1.75, 0.135, 0), Vector3(0.16, 0.27, 2.57), Color("#996648"))
		Props._xbox(st, xf, Vector3(0, 0.135, side * 1.22), Vector3(3.32, 0.27, 0.17), Color("#996648"))
	Props._xbox(st, xf, Vector3(-0.65, 0.26, 0.42), Vector3(0.22, 0.20, 0.24), Color("#b9453d"))


func _laundry(st: SurfaceTool, xf: Transform3D) -> void:
	for x: float in [-2.2, 2.2]:
		Props._xbox(st, xf, Vector3(x, 1.03, 0), Vector3(0.09, 2.06, 0.09), STEEL)
	Props._xbeam(st, xf, Vector3(-2.2, 2.0, 0), Vector3(0, 1.86, 0), 0.032, 0.035, INK)
	Props._xbeam(st, xf, Vector3(0, 1.86, 0), Vector3(2.2, 2.0, 0), 0.032, 0.035, INK)
	for i in 3:
		var x := (i - 1) * 1.32
		var y := 1.86 + absf(x) * 0.06
		var top := xf * Vector3(x, y, 0)
		var w := xf.basis.x * 0.54
		var hem := top - Vector3.UP * (0.83 if i == 1 else 1.12) + xf.basis.z * (0.22 - i * 0.09)
		for side: float in [-1.0, 1.0]:
			Kit.face(st, [top - w, top + w, hem + w * 0.93, hem - w], xf.basis.z * side,
					Color("#a1b6c3") if i == 1 else Color("#eee8db"))


func _chess(st: SurfaceTool, p: Vector2, axis: Vector2) -> void:
	var table := _along(p, axis)
	Props.add_cafe_set(st, table, CREAM, 0.0, STEEL)
	var board := table * Vector3(0, 0.795, 0)
	for x in 8:
		for z in 8:
			var centre := board + table.basis * Vector3((x - 3.5) * 0.073, 0, (z - 3.5) * 0.073)
			st.set_color(CREAM if (x + z) % 2 == 0 else Color("#654437"))
			st.set_uv(Vector2(Models.FIXED, 0))
			Models.box_face(st, centre, table.basis.x * 0.0365, table.basis.z * 0.0365, Vector3.UP)
	for i in 8:
		var spot := Vector3((i % 4 - 1.5) * 0.073, 0.831, (-2 if i < 4 else 2) * 0.073)
		Props._xbox(st, table, spot, Vector3(0.035, 0.075, 0.035), CREAM if i < 4 else INK)
	var cross := Vector2(-axis.y, axis.x)
	_figure(st, _face(p + cross * 0.72, -cross, 0.085), COATS[2], LEGS[1], Models.PERSON_SIT)
	_figure(st, _face(p - cross * 0.72, cross, 0.085), COATS[1], LEGS[2], Models.PERSON_SIT)


func _offices(st: SurfaceTool) -> void:
	var p := Vector2(-1033, -985)
	_cobbles(st, p, Vector2.RIGHT, Vector2(10.0, 9.0), Color("#8b8077"))
	Props.add_bike_dock(st, _along(p + Vector2(-3.5, 0.2), Vector2.RIGHT, 0.11), 6, false, true)
	var smoke := p + Vector2(3.2, 1.7)
	var ash := _along(smoke, Vector2.RIGHT, 0.11)
	Props._xbox(st, ash, Vector3.UP * 0.56, Vector3(0.24, 1.12, 0.24), STEEL)
	Props._xbox(st, ash, Vector3.UP * 1.13, Vector3(0.31, 0.08, 0.31), Color("#a6a8a6"))
	for i in 3:
		var delta := Vector2(0.0, 1.28).rotated(TAU * i / 3.0)
		Props.add_person(st, _face(smoke + delta, -delta.normalized(), 0.11), COATS[i], LEGS[i], false, i != 1)
	for i in 2:
		_flag(st, _along(p + Vector2(1.4 + i * 2.6, -3.7), Vector2.RIGHT, 0.11), 5.4,
				[Color("#f1ede4"), Color("#b6323e")] if i == 0 else [Color("#365376")])


func _flats(st: SurfaceTool) -> void:
	var axis := FLATS_AXIS
	var cross := Vector2(-axis.y, axis.x)
	# The pitch takes the middle. Leave gaps between plots, and an open way out at each end.
	for spec: Vector2 in [Vector2(2.5, 5.0), Vector2(53, 8.0), Vector2(63.5, 8.0), Vector2(74, 8.0)]:
		var p := FLATS + axis * spec.x + cross * 4.7
		_patch(st, p, axis, Vector2(spec.y * 0.5, 2.8), Color("#747b4f"), 0.06)
		_street.stand(st, _along(p + cross * 2.6, axis).scaled_local(Vector3(1, 0.66, 0.76)),
				"hedge", spec.y, AUTUMN[0])
		for i in 3:
			var b := p + axis * ((i - 1) * spec.y * 0.28) + cross * 1.35
			Kit.bush(st, _at(b, 0.07), 0.58, 0.70 + i * 0.16, AUTUMN[i])
	for u: float in [53.0, 72.7]:
		Props.add_cafe_set(st, _along(FLATS + axis * u + cross * 3.4, axis), CREAM, 0.0, Color("#594538"))
	_swing(st, _along(FLATS + axis * 63.5 + cross * 3.7, axis))
	for i in 2:
		_bin(st, _along(FLATS + axis * (56.9 + i * 0.81) + cross * 2.4, axis), Color("#556450"))


func _swing(st: SurfaceTool, xf: Transform3D) -> void:
	var frame := Color("#6d7a60")
	for x: float in [-1.3, 1.3]:
		for z: float in [-0.67, 0.67]:
			Props._xbeam(st, xf, Vector3(x, 0, z), Vector3(x, 2.1, 0), 0.09, 0.09, frame)
	Props._xbox(st, xf, Vector3(0, 2.13, 0), Vector3(2.8, 0.105, 0.11), frame)
	for x: float in [-0.25, 0.25]:
		Props._xbeam(st, xf, Vector3(x, 2.08, 0), Vector3(x, 0.53, 0.20), 0.035, 0.035, STEEL)
	Props._xbox(st, xf, Vector3(0, 0.51, 0.20), Vector3(0.66, 0.085, 0.26), Color("#a2603f"))


func _school_pitch(st: SurfaceTool) -> void:
	var axis := PITCH_AXIS
	var cross := Vector2(-axis.y, axis.x)
	var white := Color("#eeede0")
	_patch(st, PITCH, axis, Vector2(20.0, 14.0), Color("#687b52"), 0.082)
	# The sidelines run between the ends. Each painted line has its own width and no overlap.
	for side: float in [-1.0, 1.0]:
		_patch(st, PITCH + cross * side * 13.7, axis, Vector2(19.7, 0.09), white, 0.12)
		_patch(st, PITCH + axis * side * 19.61, cross, Vector2(13.61, 0.09), white, 0.12)
		_goal(st, _face(PITCH + axis * side * 19.61, -axis * side, 0.10))
	_patch(st, PITCH, cross, Vector2(13.61, 0.09), white, 0.12)
	for i in 16:
		var a := (i + 0.12) * TAU / 16.0
		var b := (i + 0.88) * TAU / 16.0
		var mid := PITCH + (axis * cos((a + b) * 0.5) + cross * sin((a + b) * 0.5)) * 3.2
		var tangent := -axis * sin((a + b) * 0.5) + cross * cos((a + b) * 0.5)
		_patch(st, mid, tangent, Vector2(0.47, 0.09), white, 0.12)
	var ball := PITCH + axis * 3.2 + cross * 2.7
	Kit.bush(st, _at(ball, 0.09), 0.145, 0.25, white)
	var positions := [Vector2(2.4, 2.6), Vector2(-3.0, -4.1), Vector2(-12, 1.8),
			Vector2(4.5, 3.1), Vector2(9.0, -5.3), Vector2(16.6, 0.4)]
	for i in positions.size():
		var uv: Vector2 = positions[i]
		var p := PITCH + axis * uv.x + cross * uv.y
		_figure(st, _face(p, (ball - p).normalized(), 0.09),
				Color("#c84639") if i < 3 else Color("#397bb3"), INK, WALK, Vector3.ONE * 0.74)


func _goal(st: SurfaceTool, xf: Transform3D) -> void:
	var white := Color("#e7e6de")
	for x: float in [-1.48, 1.48]:
		Props._xbox(st, xf, Vector3(x, 0.96, 0), Vector3(0.105, 1.92, 0.105), white)
		Props._xbeam(st, xf, Vector3(x, 1.86, 0.04), Vector3(x, 0.03, 0.86), 0.064, 0.064, white)
	Props._xbox(st, xf, Vector3.UP * 1.92, Vector3(3.06, 0.105, 0.105), white)
	for i in 7:
		var x := (i - 3) * 0.42
		Props._xbeam(st, xf, Vector3(x, 1.91, 0.045), Vector3(x, 0.045, 0.86), 0.033, 0.033, white)
	for i in 4:
		var h := 0.05 + i * 0.42
		Props._xbeam(st, xf, Vector3(-1.48, h, 0.86 - 0.42 * h),
				Vector3(1.48, h, 0.86 - 0.42 * h), 0.034, 0.034, white)


func _metropolitan(st: SurfaceTool) -> void:
	var axis := Vector2(0.608, -0.794)
	var cross := Vector2(-axis.y, axis.x)
	var edge := Vector2(-828, -971)
	Props.add_bollards(st, _along(edge, axis, 0.06).scaled_local(Vector3(1, 0.60, 1)), 12)
	for i in 3:
		var p := edge + axis * ((i - 1) * 5.0) - cross * 2.4
		Props.add_stone_block(st, _along(p, axis, 0.06), Vector3(2.1, 0.47, 0.62), Color("#b6ac9c"))
	for side: float in [-1.0, 1.0]:
		var p := edge + axis * (6.8 * side) - cross * 5.0
		Props.add_bike_dock(st, _along(p, cross, 0.06), 6, true, true)
	var people := edge - cross * 3.9
	for i in 3:
		var d := axis * ((i - 1) * 1.4) - cross * (0.45 * (i % 2))
		var clerk := _face(people + d, -cross.rotated(i * 0.62), 0.06)
		_figure(st, clerk, COATS[i], LEGS[i], CUP)
		_coffee(st, clerk, Vector3(0.28, 1.34, -0.30))
	var caller := _face(people + axis * 2.7 + cross * 0.9, axis.rotated(0.34), 0.06)
	_figure(st, caller, COATS[4], INK, WALK.merged(Models.PILOT_POSES["phone"]))
	Props._xbox(st, caller, Vector3(0.20, 1.50, -0.13), Vector3(0.065, 0.15, 0.075), INK)
