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
const KR_BLOCK_RETURN := Vector2(-451.4, 791.2)
const KR_BLACK := Color("#232225")
const KR_IRON := Color("#5a5d5e")
const KR_STONE := Color("#bcb296")
const KR_CONCRETE := Color("#beb7a2")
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


## Furniture occupies the shallow displays behind the dark bronze sash. The warm backing
## uses the shared shop-glass night code and the pendant has the kit's night-only glow.
func _kru_showroom(unit: Dictionary, record: Dictionary) -> void:
	var u: float = unit["at"]
	var span: Vector2 = record["u"]
	var g: float = record["threshold"]
	var head: float = record["head"]
	var first: float = record["first"]
	var canopy := first - 0.88
	var frame := Color("#2d2827")
	var glow := M_PAVILION + 0.875
	_kquad(span.x + 0.07, span.y - 0.07, g + 0.072, head - 0.08, -0.291, Color("#6e5947"), glow)
	_kquad(span.x + 0.01, span.y - 0.01, head - 0.13, canopy, 0.062, Color("#405053"), M_GLASS)
	_kquad(span.x - 0.025, span.y + 0.025, head - 0.14, head - 0.02, 0.089, frame)
	for x: float in [span.x + 0.055, u - 0.53, u + 0.53, span.y - 0.055]:
		_kquad(x - 0.044, x + 0.044, g + 0.072, head, -0.193, frame)
		_kquad(x - 0.044, x + 0.044, head - 0.02, canopy, 0.089, frame)
	if int(unit["panes"]) == 4:
		_kquad(u - 0.037, u + 0.037, g + 0.07, head, -0.185, frame)
	_kquad(u - 0.53, u + 0.53, g + 2.25, g + 2.33, -0.181, frame)
	_kquad(u + 0.28, u + 0.34, g + 0.95, g + 1.26, -0.17, Color("#aa8b58"))
	_kquad(u - 0.49, u + 0.49, g + 0.08, g + 0.17, -0.176, frame)
	var seat: float = span.x + 0.68
	var chair: float = span.y - 0.57
	var cloth := Color("#aa8263").lerp(Color("#799182"), fposmod(u, 3.0) / 3.0)
	_kbox(seat - 0.49, seat + 0.49, -0.295, -0.115, g + 0.21, g + 0.52, cloth, M_STONE_LIT)
	_kquad(seat - 0.48, seat + 0.48, g + 0.49, g + 0.82, -0.243, cloth.lightened(0.18), M_STONE_LIT)
	_kquad(chair - 0.18, chair + 0.18, g + 0.22, g + 0.91, -0.246, Color("#ac8d66"), M_STONE_LIT)
	_kquad(chair - 0.21, chair + 0.21, g + 0.40, g + 0.53, -0.11, cloth, M_STONE_LIT)
	_kquad(chair - 0.024, chair + 0.024, head - 1.02, head - 0.07, -0.166, frame)
	_ktri(chair - 0.23, head - 1.10, chair + 0.23, head - 1.10, chair, head - 0.83, -0.15, Color("#ffdc9f"), M_NIGHT_LAMP)
	_kru_board(u, canopy - 0.27, float(unit["w"]) * 0.5 + 0.18, 0.31,
			-0.035, 0.83, unit["name"], KR_BLACK, KR_WHITE, 0.19)
	_fp_deck(span.x - 0.18, span.y + 0.18, -0.035, 0.83, canopy - 0.27, KR_BLACK, Vector3.DOWN)
	_collide_proud(span.x - 0.18, span.y + 0.18, 0.83, canopy - 0.27, canopy + 0.04)
	var doorway := Vector2(u - 0.53, u + 0.53)
	fp_openings.append({"site": record["site"], "u": doorway, "kind": "door", "own": true,
			"threshold": g, "sill": g + 0.072, "head": g + 2.33, "clear_head": g + 2.25,
			"first": first, "face": record["face"], "samples": _fp_pavement(doorway)})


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
			_kru_showroom(units[j], records[j])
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
			for x: float in [7.9, 22.4, 36.3, 51.1]:
				var g := _kru_ground(x, 0.5)
				_kbox(x - 0.065, x + 0.065, 0.0, 0.12, g + 2.17, g + 3.2, KR_BLACK)
				_kquad(x - 0.029, x + 0.029, g + 2.25, g + 3.12, 0.145, Color("#f0d7a5"), M_NIGHT_LAMP)
			for x: float in [15.02, 43.42, 59.36]:
				var g := _kru_ground(x, 0.5)
				_kru_board(x, g + 1.58, 0.16, 0.29, 0.0, 0.06, "", Color("#9e7744"), KR_WHITE, 0.1)
			_kru_downpipe(65.64, first)
			_kru_moped(8.65, Color("#666c62"))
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


## A mitred concrete gallery wraps the corner. Only the external face of each slab is capped
## at the mitre. The iron line turns on the same point as the fascia.
func _kru_gallery_slab(y: float, depth: float, corner: Vector2, right_corner: bool) -> void:
	var left := 0.06 if right_corner else 0.0
	var right := _front_w if right_corner else _front_w - 0.06
	var start := _w(left, 0.0)
	var finish := _w(right, 0.0)
	var nose_a := _w(left, depth) if right_corner else corner
	var nose_b := corner if right_corner else _w(right, depth)
	var outline := PackedVector2Array([start, finish, nose_b, nose_a])
	var bottom := y - 0.23
	_cap(outline, y, KR_CONCRETE)
	_quad(Vector3(start.x, bottom, start.y), Vector3(finish.x, bottom, finish.y),
			Vector3(nose_b.x, bottom, nose_b.y), Vector3(nose_a.x, bottom, nose_a.y),
			Vector3.DOWN, KR_CONCRETE.darkened(0.24))
	_wall(nose_a, nose_b, bottom, y, _b, KR_CONCRETE)
	if right_corner:
		_wall(start, nose_a, bottom, y, -_a, KR_CONCRETE)
	else:
		_wall(nose_b, finish, bottom, y, _a, KR_CONCRETE)
	kit_face(depth - 0.03)
	kit_railing(_local(nose_a).x + 0.04, _local(nose_b).x - 0.04, y, y + 0.94, KR_IRON, 0.39, 0.045, true)
	kit_face(0.0)
	_collide_proud(0.0, _front_w, depth, bottom, y + 0.94)


## Regular projecting balconies, with cream dividers and a few opaque garden screens.
func _kru_balconies(first: float, floor_h: float) -> void:
	var margin := 0.54
	var pitch := (_front_w - 2.0 * margin) / 10.0
	for level in 6:
		var y := first + level * floor_h
		var d := 0.88
		if level > 0:
			kit_ledge(margin, _front_w - margin, y - 0.18, 0.18, KR_CONCRETE, d)
			_fp_deck(margin, _front_w - margin, -0.04, d, y - 0.18, KR_CONCRETE.darkened(0.22), Vector3.DOWN)
			kit_face(d - 0.045)
			kit_railing(margin, _front_w - margin, y, y + 1.02, KR_IRON, 0.62 if level < 3 else 0.85, 0.05, true)
			kit_face(0.0)
		for j in 9:
			var x := margin + (j + 1) * pitch
			var head := y + floor_h - 0.18
			_kquad(x - 0.052, x + 0.052, y, head, d + 0.037, KR_WHITE)
			_wall(_w(x - 0.052, d - 0.07), _w(x - 0.052, d + 0.037), y, head, -_a, KR_WHITE.darkened(0.1))
			_wall(_w(x + 0.052, d + 0.037), _w(x + 0.052, d - 0.07), y, head, _a, KR_WHITE.darkened(0.15))
		if level == 0:
			continue
		for j in [posmod(level * 4, 10), posmod(level * 4 + 4, 10)]:
			var x: float = margin + j * pitch
			_kquad(x + 0.13, x + pitch - 0.13, y + 0.09, y + 0.87, d - 0.079,
					Color("#527657") if j % 2 == 0 else Color("#708464"))
		for j in [posmod(level * 3, 9), posmod(level * 3 + 3, 9)]:
			var x: float = margin + (j + 0.55) * pitch
			_kru_planter(x, 0.52, y, Color("#99685a"))
		var x := margin + posmod(level * 2, 9) * pitch + 0.96
		if level % 2 == 0:
			_kbox(x - 0.31, x + 0.31, 0.05, 0.34, y + 0.05, y + 0.49, KR_WHITE)
			_kquad(x - 0.22, x + 0.22, y + 0.13, y + 0.40, 0.369, KR_IRON)
		else:
			_kquad(x - 0.37, x + 0.54, y + 0.91, y + 0.957, 0.73, KR_WHITE)
			for j in 3:
				_kquad(x + 0.29 * j - 0.32, x + 0.29 * j - 0.10, y + 0.51 + 0.13 * (j % 2),
						y + 0.96, 0.741, Color("#e7dfc9") if j % 2 == 0 else Color("#92727a"))


## The roof, courtyard loggias and service flues are still drawn by the profiled shell.
func _build_krucza_gallery(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var facades: Array = look["facades"]
	var first := _g + float(facades[1]["ground"]) + 0.06
	var d := 0.99
	var lane := (KR_BLOCK_CORNER - KR_BLOCK_END).normalized()
	var side := (KR_BLOCK_RETURN - KR_BLOCK_CORNER).normalized()
	var lane_normal := Vector2(-lane.y, lane.x)
	var return_normal := Vector2(-side.y, side.x)
	var mitre := KR_BLOCK_CORNER + (lane_normal + return_normal) * (d / (1.0 + lane_normal.dot(return_normal)))
	kit_front(KR_BLOCK_END, KR_BLOCK_CORNER)
	_kru_gallery_slab(first, d, mitre, true)
	_kru_balconies(first, float(facades[1]["floor"]))
	for x: float in [0.36, 7.04, 14.5, 19.36, 23.65, 28.39, 33.03, 38.18, 41.03]:
		_kbox(x - 0.30, x + 0.30, -0.025, 0.41, _kru_ground(x, 0.36) - 0.13, first - 0.23, KR_STONE)
	_kru_block_ground(site, first)
	kit_front(KR_BLOCK_CORNER, KR_BLOCK_RETURN)
	_kru_gallery_slab(first, d, mitre, false)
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
	_kru_board(16.8, first - 0.79, 1.49, 0.43, 0.0, 0.29, "Pół Filiżki", Color("#8f372c"), KR_WHITE, 0.26)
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
	KR_GROUND.on(self).kit_shop_blade(19.35, first - 0.98, "cup", "", Color("#8f372c"), KR_WHITE, false)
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
