extends "res://scripts/landmarks/shared.gd"
## Krucza 24/26 and the cream Hoża corner. Metres run left to right as seen from each street.
## The profiled shell and measured GroundKit openings are already in the shared surface.

const KR_GROUND := preload("res://scripts/ground_kit.gd")
const KR_PROPS := preload("res://scripts/props.gd")
const KR_OFFICE_CORNER := Vector2(-374.1, 764.8)
const KR_OFFICE_END := Vector2(-354.2, 828.3)
const KR_OFFICE_RETURN := Vector2(-358.9, 760.1)
const KR_BLOCK_CORNER := Vector2(-405.4, 775.6)
const KR_BLOCK_END := Vector2(-392.8, 815.0)
const KR_BLOCK_GABLE := Vector2(-405.7, 819.0)
const KR_BLOCK_RETURN := Vector2(-451.4, 791.2)
const KR_BLACK := Color("#232225")
const KR_IRON := Color("#5a5d5e")
const KR_STONE := Color("#aa9f83")
const KR_CONCRETE := Color("#beb7a2")
const KR_CREAM := Color("#cfc4a4")
const KR_SOFFIT := Color("#595349")
const KR_PANEL := Color("#aeb8ba")
const KR_GREEN := Color("#2f7d4f")
const KR_WHITE := Color("#e5e3d8")
const KR_BLUE := Color("#275488")


## Terrain under both feet of a prop, or alongside a ramp.
func _kru_ground(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.ground_height(p.x, p.y)


## A mesh letter board on a box, legible in either approach through its visible depth.
func _kru_board(u: float, y: float, half: float, height: float, back: float, front: float,
		word: String, paint: Color, ink: Color, letters: float) -> void:
	_kbox(u - half, u + half, back, front, y, y + height, paint)
	kit_face(front - 0.008)
	kit_letters(word.to_upper(), u, y + (height - letters) * 0.5, letters, ink)
	kit_face(0.0)


## Copy the surveyed openings for just this wall, with their resolved ground and joinery heights.
func _kru_openings(site: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for rec: Dictionary in fp_openings:
		var face: PackedVector2Array = rec["face"]
		if rec["site"] == site["key"] and face[0].distance_to(_o) < 0.12 \
				and face[1].distance_to(_w(_front_w, 0.0)) < 0.12:
			rows.append(rec)
	return rows


## One pane with a smooth warm night field. Keep the shared glass UV outside the stock
## transom and mullion bands so the display behind it supplies the visible silhouette.
func _kru_display_glass(span: Vector2, sill: float, head: float, depth: float) -> void:
	var keep := _mode
	_mode = M_PAVILION + 0.875
	var low := Vector2(0.64, (sill - _g) * 0.53)
	var high := Vector2(0.64, (head - _g) * 0.53)
	_quad(_fp_point(span.x, depth, sill), _fp_point(span.y, depth, sill),
			_fp_point(span.y, depth, head), _fp_point(span.x, depth, head),
			Vector3(_b.x, 0.0, _b.y), Color("#1b1c1e"), low, low, high, high, head - _g)
	_mode = keep


## The pale sofa is large enough to read through an oblique view of the showroom.
func _kru_showroom(record: Dictionary) -> void:
	var span: Vector2 = record["u"]
	var g: float = record["threshold"]
	var head: float = record["head"]
	var u := (span.x + span.y) * 0.5
	_kru_display_glass(span, g + 0.065, head, -0.222)
	_kru_display_glass(span, head, _g + 4.10, 0.047)
	var sofa := Color("#d2c5aa").lerp(Color("#bdc7b3"), fposmod(u, 3.0) / 3.0)
	var half := minf(1.04, (span.y - span.x) * 0.42)
	_kbox(u - half, u + half, -0.19, -0.039, g + 0.19, g + 0.56, sofa, M_STONE_LIT)
	_kquad(u - half + 0.08, u + half - 0.08, g + 0.56, g + 1.00, -0.106, sofa.lightened(0.10), M_STONE_LIT)
	for side: float in [-1.0, 1.0]:
		var x := u + side * (half - 0.11)
		_kquad(x - 0.043, x + 0.043, g + 0.06, g + 0.19, -0.058, KR_BLACK)
		_kbox(x - 0.11, x + 0.11, -0.18, -0.024, g + 0.55, g + 0.77, sofa.darkened(0.12), M_STONE_LIT)
	if span.y - span.x > 3.8:
		var lamp := span.y - 0.49
		_kquad(lamp - 0.025, lamp + 0.025, g + 0.28, g + 1.71, -0.14, Color("#a89a77"))
		_ktri(lamp - 0.29, g + 1.69, lamp + 0.29, g + 1.69, lamp, g + 2.02,
				-0.115, Color("#f2dfae"), M_NIGHT_LAMP)


## A continuous canopy with a sloping top and soffit. Letter baselines share the fascia.
func _kru_canopy(span: Vector2, units: Array, top: float, depth: float, letters := 0.30,
		ink := KR_WHITE, mode := M_STONE) -> void:
	var paint := Color("#1e1f22")
	var lip := 0.45
	var rear := top + 0.15
	var back := -0.027
	var normal := Vector3(_b.x, depth / 0.15, _b.y).normalized()
	_kquad(span.x, span.y, top - lip, top, depth, paint)
	_fp_deck(span.x, span.y, back, depth, rear, paint, normal, top)
	_fp_deck(span.x, span.y, back, depth, rear - lip, paint.darkened(0.38), -normal, top - lip)
	for side: float in [-1.0, 1.0]:
		var x := span.x if side < 0.0 else span.y
		_quad(_fp_point(x, back, rear - lip), _fp_point(x, depth, top - lip),
				_fp_point(x, depth, top), _fp_point(x, back, rear), Vector3(_a.x, 0, _a.y) * side, paint)
	kit_face(depth - 0.008)
	for unit: Dictionary in units:
		kit_letters(str(unit["name"]).to_upper(), float(unit["at"]), top - (lip + letters) * 0.5, letters, ink, mode)
	kit_face(0.0)
	_collide_proud(span.x, span.y, depth, top - lip, rear)


## Dark lobby closure over a metre behind the original line, with mint directories on the piers.
func _kru_office_entry(unit: Dictionary, record: Dictionary) -> void:
	var span: Vector2 = record["u"]
	var g: float = record["threshold"]
	var head: float = record["head"]
	_kquad(span.x, span.y, g + 0.11, head, -1.07, Color("#292b29"))
	_kquad(span.x + 0.48, span.y - 0.48, g + 0.13, g + 2.67, -1.038, Color("#393c38"))
	for x: float in unit["mint"]:
		var y := _kru_ground(x, 0.35)
		_kbox(x - 0.45, x + 0.45, 0.0, 0.18, y + 0.025, y + 3.225, Color("#7fbf9a"))
		for line in 6:
			var row := y + 0.64 + line * 0.36
			_kquad(x - 0.28, x + 0.28 - (line % 3) * 0.07, row, row + 0.046, 0.209, Color("#ececdf"))


## Long street face, then the short Hoża return. The same bands meet across the corner.
func _build_krucza_showrooms(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var facades: Array = look["facades"]
	for i in 2:
		var endpoint := KR_OFFICE_END if i == 0 else KR_OFFICE_RETURN
		var width := kit_front(KR_OFFICE_CORNER, endpoint) if i == 0 else kit_front(endpoint, KR_OFFICE_CORNER)
		var profile: Dictionary = facades[i]
		var records := _kru_openings(site)
		var units: Array = profile["ground_row"]["units"]
		for j in mini(units.size(), records.size()):
			var unit: Dictionary = units[j]
			var record: Dictionary = records[j]
			if unit["k"] == "gate":
				_kru_office_entry(unit, record)
				continue
			_kru_showroom(record)
			if i == 1 or j == 0:
				_kru_canopy((record["u"] as Vector2) + Vector2(-0.15, 0.15), [unit], _g + 4.30, 0.98)
		if i == 0:
			_kru_canopy(Vector2(float(profile["canopy_start"]), width - 0.48), units.slice(2), _g + 4.30, 1.20)
		var first := _g + float(profile["ground"])
		var piers: Dictionary = profile["office_pilasters"]
		var axes: Array = (piers["at"] as Array).map(func(at: float) -> float: return at * width)
		kit_pier_slots(axes, _g + float(piers["base"]), _g + float(piers["top"]),
				float(piers["width"]), float(piers["depth"]), Color(piers["color"]), false)
		var cornice := first + 5.0 * float(profile["floor"]) - 0.16
		kit_ledge(0.05, width - 0.05, cornice, 0.28, Color("#d8c6a0"), 0.47)
		for j in range(2, profile["axes"].size(), 5):
			var x: float = width * float(profile["axes"][j])
			var floor_y := first + (j % 5) * float(profile["floor"])
			_kquad(x - 0.47, x + 0.47, floor_y + 1.97, floor_y + 2.67, 0.093, Color("#bdb8a7"))
		if i == 0:
			for x: float in [0.96, width - 0.89]:
				_kru_board(x, _kru_ground(x, 0.5) + 2.05, 0.41, 0.36, 0.014, 0.079,
						"24/26", KR_BLUE, KR_WHITE, 0.15)
			for x: float in [15.39, 22.4, 36.3, 51.1]:
				var g := _kru_ground(x, 0.5)
				_kbox(x - 0.065, x + 0.065, 0.0, 0.12, g + 2.17, g + 3.2, KR_BLACK)
				_kquad(x - 0.029, x + 0.029, g + 2.25, g + 3.12, 0.145, Color("#f0d7a5"), M_NIGHT_LAMP)
			for x: float in [15.02, 43.42, 59.36]:
				var g := _kru_ground(x, 0.5)
				_kru_board(x, g + 1.58, 0.16, 0.29, 0.0, 0.06, "", Color("#9e7744"), KR_WHITE, 0.1)
			_kru_downpipe(65.64, first)
			_kru_moped(15.02, Color("#666c62"))
			_kru_moped(59.38, Color("#733f34"))
			_kru_street_sign(44.0, 1.33, false)
			_kru_sett_apron(width)


## Two offset rows of pavers mark the threshold strip in the pavement. Each corner
## uses its own level so the strip follows the grade along and across the frontage.
func _kru_sett_apron(width: float) -> void:
	for row in 2:
		var near := 0.39 + row * 0.49
		var far := near + 0.45
		for j in ceili(width / 0.91):
			var left := 0.05 + j * 0.91 + row * 0.455
			var right := minf(width - 0.05, left + 0.875)
			if right - left < 0.12:
				break
			_quad(_fp_point(left, near, _kru_ground(left, near) + 0.03),
					_fp_point(right, near, _kru_ground(right, near) + 0.03),
					_fp_point(right, far, _kru_ground(right, far) + 0.03),
					_fp_point(left, far, _kru_ground(left, far) + 0.03),
					Vector3.UP, Color("#a59b88").lightened(posmod(j * 3 + row, 8) * 0.012))


## Two-sided stop flag and parking sign. The posts sit in the frontage strip at a pier
## on each side. Their panels project sideways so both driving approaches see them.
func _kru_street_sign(u: float, v: float, parking: bool) -> void:
	var g := _kru_ground(u, v)
	var head := g + (2.78 if parking else 3.17)
	var top := head + 0.46
	_kbox(u - 0.046, u + 0.046, v - 0.041, v + 0.041, g - 0.055, top, KR_IRON)
	var paint := KR_BLUE if parking else Color("#285e7a")
	var band := KR_WHITE if parking else Color("#f2d75c")
	for side: float in [-1.0, 1.0]:
		var x := u + 0.071 * side
		_wall(_w(x, v - 0.30), _w(x, v + 0.19), head - 0.24, top, _a * side, paint)
		_wall(_w(x + 0.026 * side, v - 0.25), _w(x + 0.026 * side, v + 0.14),
				head + 0.28, head + 0.37, _a * side, band)
		x += 0.026 * side
		if parking:
			# The right axis reverses on each face of the sign.
			var centre := v - 0.055
			for bar: Vector4 in [Vector4(-0.15, -0.07, -0.11, 0.20), Vector4(-0.07, 0.15, 0.09, 0.20),
					Vector4(0.09, 0.15, -0.02, 0.09), Vector4(-0.07, 0.09, -0.02, 0.058)]:
				_wall(_w(x, centre - bar.x * side), _w(x, centre - bar.y * side),
						head + bar.z, head + bar.w, _a * side, KR_WHITE)
		else:
			_wall(_w(x, v - 0.23), _w(x, v + 0.14), head - 0.015, head + 0.17, _a * side, KR_WHITE)
			for wheel: float in [-0.16, 0.07]:
				_wall(_w(x, v + wheel - 0.04), _w(x, v + wheel + 0.04),
						head - 0.09, head - 0.015, _a * side, KR_WHITE)
			_wall(_w(x + 0.027 * side, v - 0.20), _w(x + 0.027 * side, v + 0.11),
					head + 0.057, head + 0.13, _a * side, paint)
	_collide_proud(u - 0.047, u + 0.047, v + 0.044, g - 0.055, top)


## A body fastened to its wall, with a foot above splashing water.
func _kru_downpipe(u: float, y: float) -> void:
	var g := _kru_ground(u, 0.12)
	_kbox(u - 0.06, u + 0.06, 0.012, 0.15, g + 0.08, y, Color("#827c6d"))
	for level: float in [g + 1.25, y - 0.21]:
		_kbox(u - 0.077, u + 0.077, 0.006, 0.162, level, level + 0.08, KR_IRON)


## A parked low-poly moped, laid lengthwise beside the showroom rather than in a parking bay.
func _kru_moped(u: float, paint: Color) -> void:
	var v := 0.85
	var g := _kru_ground(u, v)
	for dx: float in [-0.62, 0.62]:
		_kru_moped_wheel(u + dx, v)
	_kbox(u - 0.58, u + 0.40, v - 0.22, v + 0.22, g + 0.28, g + 0.66, paint)
	_kbox(u - 0.57, u + 0.16, v - 0.19, v + 0.19, g + 0.66, g + 0.75, KR_BLACK)
	_kbox(u + 0.47, u + 0.57, v - 0.06, v + 0.06, g + 0.32, g + 1.0, KR_IRON)
	_kbox(u + 0.42, u + 0.63, v - 0.25, v + 0.25, g + 0.98, g + 1.05, KR_BLACK)
	_collide_proud(u - 0.84, u + 0.84, v + 0.25, g, g + 1.05)


## The low-poly tyre is a hexagonal drum and the hub faces the street.
func _kru_moped_wheel(u: float, v: float) -> void:
	var radius := 0.23
	var y := _kru_ground(u, v) + radius - 0.014
	for j in 6:
		var t := TAU * j / 6.0
		var next := TAU * (j + 1) / 6.0
		var a := Vector2(u + sin(t) * radius, y - cos(t) * radius)
		var b := Vector2(u + sin(next) * radius, y - cos(next) * radius)
		var radial := _a * sin((t + next) * 0.5)
		var n := Vector3(radial.x, -cos((t + next) * 0.5), radial.y)
		_quad(_fp_point(a.x, v - 0.08, a.y), _fp_point(b.x, v - 0.08, b.y),
				_fp_point(b.x, v + 0.08, b.y), _fp_point(a.x, v + 0.08, a.y), n, KR_BLACK)
		_ktri(u, y, a.x, a.y, b.x, b.y, v + 0.08, KR_BLACK)
	_kquad(u - 0.072, u + 0.072, y - 0.072, y + 0.072, v + 0.105, KR_IRON)


## The slab follows three surveyed edges. Its underside is dark concrete, and the
## single panels meet the same mitres as the slab at the two street corners.
func _kru_gallery_slab(y: float, depth: float, nose_a: Vector2, nose_b: Vector2,
		cap_left: bool, cap_right: bool) -> void:
	var left := 0.06 if cap_left else 0.0
	var right := _front_w - 0.06 if cap_right else _front_w
	var start := _w(left, 0.0)
	var finish := _w(right, 0.0)
	var bottom := y - 0.23
	_cap(PackedVector2Array([start, finish, nose_b, nose_a]), y, KR_CONCRETE)
	_quad(Vector3(start.x, bottom, start.y), Vector3(finish.x, bottom, finish.y),
			Vector3(nose_b.x, bottom, nose_b.y), Vector3(nose_a.x, bottom, nose_a.y),
			Vector3.DOWN, KR_SOFFIT)
	_wall(nose_a, nose_b, bottom, y, _b, KR_CREAM)
	if cap_left:
		_wall(start, nose_a, bottom, y, -_a, KR_CREAM)
	if cap_right:
		_wall(nose_b, finish, bottom, y, _a, KR_CREAM)
	var x0 := _local(nose_a).x
	var x1 := _local(nose_b).x
	var count := maxi(1, roundi((x1 - x0) / 4.05))
	for j in count:
		_kru_loggia_panel(lerpf(x0, x1, float(j) / count), lerpf(x0, x1, (j + 1.0) / count),
				depth - 0.035, y, KR_PANEL)
	_collide_proud(left, right, depth, bottom, y + 1.0)


## Each bay has one solid panel and a thin top edge.
func _kru_loggia_panel(left: float, right: float, depth: float, y: float, paint: Color) -> void:
	_kbox(left + 0.055, right - 0.055, depth - 0.064, depth, y, y + 1.0, paint)


## Recessed rooms sit on the mapped wall line in the shade of the 1.23 m deep deck.
## Slim concrete posts carry the outer edge, and solid cheeks close off the two ends.
func _kru_loggias(first: float, floor_h: float, spec: Dictionary) -> void:
	var margin: float = spec["margin"]
	var count: int = spec["bays"]
	var depth: float = spec["depth"]
	var greens: Array = spec["green"]
	var end := _front_w - margin
	var pitch := (end - margin) / count
	var ceiling := first + 6.0 * floor_h
	kit_pier_slots([margin * 0.5, _front_w - margin * 0.5], first + 0.015, ceiling,
			margin, depth, KR_CREAM, false)
	for level in range(1, 7):
		var y := first + level * floor_h
		kit_ledge(margin, end, y - 0.18, 0.18, KR_CREAM, depth)
		_fp_deck(margin, end, -0.04, depth, y - 0.18, KR_SOFFIT, Vector3.DOWN)
		if level == 6:
			break
		for j in count:
			var x := margin + j * pitch
			var green := greens.any(func(cell: Array) -> bool: return int(cell[0]) == level and int(cell[1]) == j)
			_kru_loggia_panel(x + 0.07, x + pitch - 0.07, depth - 0.041, y, KR_GREEN if green else KR_PANEL)
		for j in [posmod(level * 3, 9), posmod(level * 3 + 3, 9)]:
			var x: float = margin + (j + 0.55) * pitch
			_kru_planter(x, 0.68, y, Color("#99685a"))
		var x := margin + posmod(level * 2, 9) * pitch + 0.96
		if level % 2 == 0:
			_kbox(x - 0.31, x + 0.31, 0.05, 0.34, y + 0.05, y + 0.49, KR_WHITE)
			_kquad(x - 0.22, x + 0.22, y + 0.13, y + 0.40, 0.369, KR_IRON)
		else:
			_kquad(x - 0.37, x + 0.54, y + 1.10, y + 1.147, 0.79, KR_WHITE)
			for j in 3:
				_kquad(x + 0.29 * j - 0.32, x + 0.29 * j - 0.10, y + 0.66 + 0.13 * (j % 2),
						y + 1.15, 0.818, Color("#e7dfc9") if j % 2 == 0 else Color("#92727a"))
	for j in range(1, count):
		var x := margin + j * pitch
		var head := ceiling - 0.182
		_kbox(x - 0.075, x + 0.075, depth - 0.17, depth + 0.038, first, head, Color("#ece9df"))
		for side: float in [-1.0, 1.0]:
			var edge := x + side * 0.075
			_wall(_w(edge, -0.02), _w(edge, depth - 0.17), first, head, _a * side, Color("#a09783"))


## The outside intersection of two offset faces at a surveyed corner.
func _kru_mitre(corner: Vector2, before: Vector2, after: Vector2, depth: float) -> Vector2:
	var a := Vector2(-before.y, before.x)
	var b := Vector2(-after.y, after.x)
	return corner + (a + b) * (depth / (1.0 + a.dot(b)))


## The roof, courtyard loggias and service flues are still drawn by the profiled shell.
func _build_krucza_gallery(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var facades: Array = look["facades"]
	var profile: Dictionary = facades[1]
	var first := _g + float(profile["ground"]) + 0.06
	var d := 0.99
	var gable := (KR_BLOCK_END - KR_BLOCK_GABLE).normalized()
	var lane := (KR_BLOCK_CORNER - KR_BLOCK_END).normalized()
	var hoza := (KR_BLOCK_RETURN - KR_BLOCK_CORNER).normalized()
	var south := _kru_mitre(KR_BLOCK_END, gable, lane, d)
	var north := _kru_mitre(KR_BLOCK_CORNER, lane, hoza, d)
	kit_front(KR_BLOCK_GABLE, KR_BLOCK_END)
	_kru_gallery_slab(first, d, _w(0.06, d), south, true, false)
	kit_front(KR_BLOCK_END, KR_BLOCK_CORNER)
	_kru_gallery_slab(first, d, south, north, false, false)
	_kru_loggias(first, float(profile["floor"]), profile["loggia_front"])
	for x: float in [0.36, 7.04, 14.5, 19.36, 23.65, 28.39, 33.03, 38.18, 41.03]:
		_kbox(x - 0.30, x + 0.30, -0.025, 0.41, _kru_ground(x, 0.36) - 0.13, first - 0.23, KR_STONE)
	_kru_block_ground(site, first)
	kit_front(KR_BLOCK_CORNER, KR_BLOCK_RETURN)
	_kru_gallery_slab(first, d, north, _w(_front_w - 0.06, d), false, true)
	for x: float in [0.31, 5.18, 9.12, 14.26, 20.72, 27.90, 32.68, 39.82, 47.94]:
		_kbox(x - 0.30, x + 0.30, -0.025, 0.39, _kru_ground(x, 0.36) - 0.13, first - 0.23, KR_STONE)
	_kru_downpipe(46.88, first + float(facades[0]["floor"]))


## Low-contrast tags on the stone and large painted shapes in black and chalk on the blank bay.
func _kru_block_ground(site: Dictionary, first: float) -> void:
	for u: float in [1.34, 8.72, 29.25, 39.2]:
		var y := _kru_ground(u, 0.5) + 0.72
		var ink := Color("#5b5a60").lerp(Color("#84575a"), fposmod(u, 1.0))
		kit_face(0.036)
		kit_letters("SEN" if u < 5.0 else ("TU" if u < 20.0 else "SZUM"), u, y, 0.54, ink, M_STONE, false, 0.20)
		kit_face(0.0)
		_ktri(u - 0.58, y - 0.20, u + 0.76, y + 0.13, u - 0.39, y + 0.05, 0.031, ink)
	var p := _kru_ground(31.15, 0.5) + 1.63
	var outline: Array[Vector2] = [Vector2(-0.85, 0.63), Vector2(-0.29, 1.12), Vector2(0.46, 0.94),
			Vector2(0.86, 0.33), Vector2(0.77, -0.46), Vector2(0.32, -1.04),
			Vector2(-0.33, -0.89), Vector2(-0.68, -0.40)]
	for j in outline.size():
		var a := outline[j]
		var b := outline[(j + 1) % outline.size()]
		_ktri(31.15, p, 31.15 + a.x, p + a.y, 31.15 + b.x, p + b.y, 0.034, KR_BLACK)
	for j in range(2, outline.size() - 1):
		var a := outline[j] * 0.80
		var b := outline[j + 1] * 0.80
		_ktri(31.18, p + 0.02, 31.18 + a.x, p + a.y, 31.18 + b.x, p + b.y, 0.068, KR_WHITE)
	_ktri(30.59, p + 0.14, 31.06, p + 0.09, 30.81, p - 0.07, 0.096, KR_BLACK)
	_ktri(31.20, p + 0.10, 31.71, p + 0.19, 31.42, p - 0.06, 0.096, KR_BLACK)
	_ktri(31.18, p + 0.08, 31.26, p - 0.31, 30.98, p - 0.30, 0.096, KR_BLACK)
	_kquad(30.97, 31.44, p - 0.57, p - 0.49, 0.096, KR_BLACK)
	for x: float in [1.12, 1.76, 9.89, 28.93, 32.48]:
		var y := _kru_ground(x, 0.50) + (1.62 if x < 18.0 else 1.18)
		_kquad(x - 0.20, x + 0.20, y, y + 0.52, 0.043, Color("#decca0"))
		_kquad(x - 0.17, x + 0.16, y + 0.30, y + 0.45, 0.075, Color("#8b4548"))
		_kquad(x - 0.13, x + 0.12, y + 0.13, y + 0.17, 0.075, KR_IRON)
	_kru_canopy(Vector2(15.18, 18.42), [{"at": 16.8, "name": "Pół Filiżki"}],
			first - 0.71, 0.71, 0.26, Color("#eee0b8"), M_LAMP)
	_kru_board(34.3, first - 0.75, 1.18, 0.40, 0.0, 0.20, "", Color("#253330"), KR_WHITE, 0.18)
	kit_face(0.192)
	kit_letters("PUNKT", 33.76, first - 0.65, 0.18, Color("#91bf86"))
	kit_letters("ZDROWIA", 34.78, first - 0.65, 0.18, Color("#dfd28b"))
	kit_face(0.0)
	_kru_board(40.0, _kru_ground(40.0, 0.5) + 2.49, 0.63, 0.32, 0.0, 0.062,
			"Krucza", KR_BLUE, KR_WHITE, 0.19)
	_kru_board(18.78, _kru_ground(18.78, 0.5) + 1.21, 0.21, 0.70, 0.025, 0.075,
			"", KR_BLACK, KR_WHITE, 0.1)
	for j in 4:
		var y := _kru_ground(18.8, 0.5) + 1.33 + j * 0.11
		_kquad(18.64, 18.95 - j * 0.026, y, y + 0.035, 0.104, KR_WHITE)
	kit_face(0.38)
	KR_GROUND.on(self).kit_shop_blade(19.35, first - 0.98, "cup", "", Color("#676f60"), KR_WHITE, true)
	kit_face(0.0)
	_kru_a_board(5.25)
	for x: float in [21.55, 26.75]:
		_kru_cafe_table(x)
	_kru_planter(23.83, 0.95, _kru_ground(23.83, 0.95), Color("#71785e"))
	_collide_proud(23.54, 24.12, 1.16, _kru_ground(23.83, 0.95), _kru_ground(23.83, 0.95) + 0.69)
	_kru_cafe_guest(20.25, 1.03, Color("#5a706e"))
	_kru_cafe_guest(24.7, 0.79, Color("#935344"))
	_kru_scooter(39.36, 0.79)
	_kru_street_sign(36.93, 1.35, true)
	_kru_downpipe(40.79, first + 2.85)
	for rec: Dictionary in _kru_openings(site):
		if absf(float((rec["u"] as Vector2).x) - 33.4) < 0.08:
			_kru_ramp(float(rec["threshold"]))


## Close the pavement side of the accessibility ramp. The toe follows its two pavement samples.
func _kru_ramp(threshold: float) -> void:
	var start := 33.36
	var end := 37.34
	var depth := 0.96
	var high := threshold + 0.12
	var low := _kru_ground(end, depth) + 0.016
	_fp_deck(start, 35.27, 0.12, depth, high, KR_CONCRETE, Vector3.UP)
	var a := Vector3(_w(35.27, 0.12).x, high, _w(35.27, 0.12).y)
	var b := Vector3(_w(35.27, depth).x, high, _w(35.27, depth).y)
	var c := Vector3(_w(end, depth).x, low, _w(end, depth).y)
	var d := Vector3(_w(end, 0.12).x, _kru_ground(end, 0.12) + 0.016, _w(end, 0.12).y)
	_quad(a, b, c, d, (b - a).cross(c - a).normalized(), KR_CONCRETE)
	kit_face(depth)
	kit_wall_profile(start, 35.27, Vector2(_kru_ground(start, depth), _kru_ground(35.27, depth)),
			Vector2.ONE * high, KR_CONCRETE)
	kit_wall_profile(35.27, end, Vector2(_kru_ground(35.27, depth), low - 0.016),
			Vector2(high, low), KR_CONCRETE)
	kit_face(0.0)
	for x: float in [33.7, 35.27, 37.25]:
		_kbox(x - 0.035, x + 0.035, depth - 0.06, depth, _kru_ground(x, depth) - 0.03,
				high + 0.85, KR_WHITE)
	_kbox(33.66, 37.29, depth - 0.065, depth + 0.006, high + 0.79, high + 0.87, KR_WHITE)
	_collide_proud(start, end, depth, low - 0.03, high + 0.87)


## Each A-board foot touches its own part of the pavement.
func _kru_a_board(u: float) -> void:
	var a := _kru_ground(u, 0.53)
	var b := _kru_ground(u, 1.05)
	var top := maxf(a, b) + 0.91
	var left := u - 0.24
	var right := u + 0.24
	for v: float in [0.53, 1.05]:
		var low := a if v < 0.7 else b
		var p := _w(left, v)
		var q := _w(right, v)
		var t := _w(right, 0.75)
		var s := _w(left, 0.75)
		_quad(Vector3(p.x, low, p.y), Vector3(q.x, low, q.y), Vector3(t.x, top, t.y),
				Vector3(s.x, top, s.y), Vector3(_b.x, 0.0, _b.y) * (-1.0 if v < 0.7 else 1.0), KR_BLACK)
	for j in 3:
		var h := 0.32 + j * 0.15
		var y := lerpf(b, top, h)
		var v := lerpf(1.05, 0.75, h)
		var p := _w(left + 0.07, v + 0.006)
		var q := _w(right - 0.07 - j * 0.048, v + 0.006)
		_quad(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(q.x - _b.x * 0.012, y + 0.035, q.y - _b.y * 0.012),
				Vector3(p.x - _b.x * 0.012, y + 0.035, p.y - _b.y * 0.012), Vector3(_b.x, 0, _b.y), KR_WHITE)
	_collide_proud(left, right, 1.05, minf(a, b), top)


## Tables and cups can be read across the parked cars. The chairs sit along the wall so the
## pavement beyond the gallery remains open.
func _kru_cafe_table(u: float) -> void:
	var v := 1.11
	var g := _kru_ground(u, v)
	var wood := Color("#936948")
	_kbox(u - 0.07, u + 0.07, v - 0.07, v + 0.07, g - 0.04, g + 0.73, KR_IRON)
	_kbox(u - 0.30, u + 0.30, v - 0.25, v + 0.25, g + 0.69, g + 0.76, wood)
	for dx: float in [-0.13, 0.11]:
		_kbox(u + dx - 0.05, u + dx + 0.05, v - 0.06, v + 0.04, g + 0.76, g + 0.87, KR_WHITE)
	for side: float in [-1.0, 1.0]:
		var x := u + side * 0.57
		var y := _kru_ground(x, v)
		_kbox(x - 0.17, x + 0.17, v - 0.18, v + 0.18, y + 0.39, y + 0.47, wood)
		var back := x + side * 0.14
		_kbox(back - 0.044, back + 0.044, v - 0.18, v + 0.18, y + 0.47, y + 0.86, wood)
		for leg: float in [x - 0.13, x + 0.13]:
			_kbox(leg - 0.027, leg + 0.027, v - 0.093, v + 0.093, y - 0.04, y + 0.40, KR_IRON)
	_collide_proud(u - 0.76, u + 0.76, v + 0.25, g - 0.05, g + 0.87)


## Three broad leaves survive at the chase camera's distance.
func _kru_planter(u: float, v: float, y: float, paint: Color) -> void:
	_kbox(u - 0.26, u + 0.26, v - 0.16, v + 0.16, y - 0.035, y + 0.30, paint)
	for j in 3:
		var x := u + (j - 1) * 0.17
		_ktri(x - 0.16, y + 0.29, x + 0.16, y + 0.29, x + (j - 1) * 0.12, y + 0.63 - 0.06 * j,
				v + 0.10 + 0.028 * j, Color("#526e48").lightened(0.10 * j))


## The parked scooter lies parallel to the frontage to keep the through footway clear.
func _kru_scooter(u: float, v: float) -> void:
	var g := _kru_ground(u, v)
	for dx: float in [-0.47, 0.47]:
		_kbox(u + dx - 0.105, u + dx + 0.105, v - 0.044, v + 0.044,
				_kru_ground(u + dx, v) - 0.01, g + 0.19, KR_BLACK)
	_kbox(u - 0.46, u + 0.47, v - 0.085, v + 0.085, g + 0.12, g + 0.19, Color("#86659b"))
	_kbox(u + 0.41, u + 0.47, v - 0.03, v + 0.03, g + 0.17, g + 1.05, KR_IRON)
	_kbox(u + 0.40, u + 0.48, v - 0.22, v + 0.22, g + 1.01, g + 1.075, KR_BLACK)
	_collide_proud(u - 0.58, u + 0.58, v + 0.22, g - 0.02, g + 1.08)


## The shared standing figure emits triangles into a scratch surface. Remap its actor codes
## to building stone while appending to the caller's surface, including in the headless probe.
func _kru_cafe_guest(u: float, v: float, coat: Color) -> void:
	var p := _w(u, v)
	var basis := Basis(Vector3.UP, _b.angle_to(Vector2.UP))
	var transform := Transform3D(basis, Vector3(p.x, _kru_ground(u, v) - 0.013, p.y))
	var scratch := SurfaceTool.new()
	scratch.begin(Mesh.PRIMITIVE_TRIANGLES)
	KR_PROPS.add_person(scratch, transform, coat, Color("#444548"))
	scratch.deindex()
	var attrs := scratch.commit_to_arrays()
	var points: PackedVector3Array = attrs[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = attrs[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = attrs[Mesh.ARRAY_COLOR]
	var absent := Vector2(-1.0, -1.0)
	_mode = M_STONE
	for j in range(0, points.size(), 3):
		_tri(points[j], points[j + 1], points[j + 2], norms[j], colors[j], absent, absent, absent, -1.0, false)
