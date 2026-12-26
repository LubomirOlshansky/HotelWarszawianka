extends "res://scripts/landmarks/shared.gd"
## Parts for the surveyed Mariensztat faces. Shares run in each face's own direction.
## Each part uses the calling house builder's frame and writes to its surface, as the market kit does.
## All panes, including the oculus, use the kit's night schedule.

const Builder := preload("res://scripts/landmarks/shared.gd")

const MZ_IRON := Color("#353c3b")
const MZ_GLASS := Color("#47555e")
const MZ_WHITE := Color("#f4ede0")


func _mz_point(builder: Builder, u: float, v: float, y: float) -> Vector3:
	var p := builder._w(u, v)
	return Vector3(p.x, y, p.y)


## Broad weathering in the measured tile bands, under the shader's finer ceramic grain.
func _mz_weathered_tile(col: Color, centre: Vector3) -> Color:
	var shade := 0.5 + 0.5 * sin(centre.x * 0.93 + centre.z * 0.42) * sin(centre.z * 0.83)
	return col.lerp(Color("#684537"), shade * 0.14)


## The low arcades on Garbarska have a shallow segment, white jambs and a keystone.
## The corner passage piers are wider at the foot, and the Sowia base has ashlar courses.
func _mrz_arcade(builder: Builder, arcade: Array, w: float, foot: float, top: float, wall: Color, form: String) -> void:
	var n := int(arcade[0])
	var depth := float(arcade[1])
	var u0 := w * float(arcade[2]) if arcade.size() > 2 else 0.0
	var u1 := w * float(arcade[3]) if arcade.size() > 3 else w
	var pier := clampf((u1 - u0) / (n * 4.7), 0.55, 0.92)
	var step := (u1 - u0 - pier) / n
	var radius := (step - pier) * 0.5
	var flat := form == "flat"
	var batter := 0.13 if form == "battered" else 0.0
	var rise := minf(radius * (0.30 if flat else 0.91), (top - foot) * 0.34)
	var crown := top - 0.46
	var spring := crown - rise
	var stone := MZ_WHITE.lerp(wall, 0.20) if flat else wall
	var keep := builder._mode
	builder._mode = M_STONE
	builder._kquad(u0, u1, foot, top, -depth, wall.darkened(0.42))
	builder._kquad(u0, u1, crown + 0.025, top, 0.0, wall)
	for side: float in [-1.0, 1.0]:
		# The recess end sits within the terminal pier, clear of any adjoining front.
		var u := u0 + 0.06 if side < 0.0 else u1 - 0.06
		builder._quad(_mz_point(builder, u, -depth, foot), _mz_point(builder, u, 0.0, foot), _mz_point(builder, u, 0.0, top),
				_mz_point(builder, u, -depth, top), Vector3(builder._a.x, 0.0, builder._a.y) * side, wall.darkened(0.19))
	var out := Vector3(builder._b.x, 0.0, builder._b.y)
	for k in n + 1:
		var a := u0 + step * k
		var b := a + pier
		var toe_a := a - batter if k > 0 else a
		var toe_b := b + batter if k < n else b
		builder._quad(_mz_point(builder, toe_a, 0.0, foot), _mz_point(builder, toe_b, 0.0, foot),
				_mz_point(builder, b, 0.0, spring), _mz_point(builder, a, 0.0, spring), out, stone)
		builder._kquad(a, b, spring, crown + 0.025, 0.0, stone)
		if form == "rustic":
			for course in 4:
				var y := foot + 0.65 + course * 0.56
				builder._kquad(a + 0.04, b - 0.04, y, y + 0.045, 0.035, wall.darkened(0.26))
		if flat:
			builder._kquad(a - 0.035, b + 0.035, spring - 0.12, spring + 0.03, 0.045, MZ_WHITE)
		builder._collide(builder._lrect(Rect2(toe_a, -0.55, toe_b - toe_a, 0.55)))
		# The exposed jambs close the sides of each curved opening.
		for side: float in [-1.0, 1.0]:
			if (side < 0.0 and k == 0) or (side > 0.0 and k == n):
				continue
			var u := a if side < 0.0 else b
			var toe := u + batter * side
			builder._quad(_mz_point(builder, toe, 0.0, foot), _mz_point(builder, toe, -depth, foot),
					_mz_point(builder, u, -depth, spring), _mz_point(builder, u, 0.0, spring),
					Vector3(builder._a.x, 0.0, builder._a.y) * side, stone.darkened(0.17))
	for k in n:
		var u := u0 + (k + 0.5) * step + pier * 0.5
		for j in 6:
			var a := PI * j / 6.0
			var b := PI * (j + 1) / 6.0
			var x0 := u - cos(a) * radius
			var x1 := u - cos(b) * radius
			var y0 := spring + sin(a) * rise
			var y1 := spring + sin(b) * rise
			builder._ktri(x0, y0, x1, y1, x0, crown + 0.025, 0.0, wall)
			builder._ktri(x0, crown + 0.025, x1, y1, x1, crown + 0.025, 0.0, wall)
			var a0 := _mz_point(builder, x0, 0.0, y0)
			var a1 := _mz_point(builder, x1, 0.0, y1)
			var b0 := _mz_point(builder, x0, -depth, y0)
			var b1 := _mz_point(builder, x1, -depth, y1)
			builder._quad(a0, a1, b1, b0, (b0 - a0).cross(a1 - a0).normalized(), stone.darkened(0.20))
			if flat:
				builder._ktri(x0, y0, x1, y1, x0, y0 + 0.18, 0.035, MZ_WHITE)
				builder._ktri(x0, y0 + 0.18, x1, y1, x1, y1 + 0.18, 0.035, MZ_WHITE)
		if flat:
			builder._ktri(u - 0.09, crown - 0.025, u + 0.09, crown - 0.025, u - 0.16, crown + 0.29, 0.065, MZ_WHITE)
			builder._ktri(u - 0.16, crown + 0.29, u + 0.09, crown - 0.025, u + 0.16, crown + 0.29, 0.065, MZ_WHITE)
		builder.kit_face(-depth + 0.075)
		builder.kit_shop_pane(u, builder._g + 0.42, crown - 0.28, radius * 0.80, stone, MZ_GLASS, Color("#dcb987"))
		builder.kit_face(0.0)
	builder._collide(PackedVector2Array([builder._w(u0, -depth), builder._w(u1, -depth)]), false)
	builder._mode = keep


func _mz_face_parts(builder: Builder, h: Dictionary, w: float, top: float, base: float, col: Color, trim: Color, grade: Vector2) -> void:
	var panel: Array = h.get("clock_panel", [])
	if not panel.is_empty():
		_mz_clock(builder, w * float(panel[0]), minf(base + 2.36, top - float(panel[1]) - 0.48), panel[1])
	for s: float in h.get("shop_signs", []):
		var u := w * s
		builder._kquad(u - 0.50, u + 0.50, base - 0.70, base - 0.39, 0.055, Color("#594547"))
		builder._kquad(u - 0.31, u + 0.31, base - 0.59, base - 0.52, 0.085, Color("#e3ccab"))
	for s: float in h.get("wall_awnings", []):
		_mz_wall_awning(builder, w * s, base - 0.32)
	var canopy: Array = h.get("glass_canopy", [])
	if not canopy.is_empty():
		_mz_glass_canopy(builder, w * float(canopy[0]), base - 0.46, float(canopy[1]) * 0.5)
	for p: Array in h.get("faded_panels", []):
		_mz_faded_panel(builder, w * float(p[0]), base + 0.38, float(p[1]), top - base - 0.94)
	if h.has("stone_shield"):
		_mz_shield(builder, w * float(h["stone_shield"]), base + 1.48)
	if h.has("curved_balcony"):
		var y := float(h["rows"][0][0]) - 0.09
		var hw: float = h["curved_balcony"]
		var depth := 1.08
		builder.kit_face(-0.045)
		builder.kit_curved_balcony_run(w * 0.5, y, hw, depth, MZ_IRON, trim)
		builder.kit_face(0.0)
		_mz_corner_brackets(builder, w * 0.5, y, hw, depth, trim)
	if not (h.get("wall_cover", []) as Array).is_empty():
		_mz_wall_cover(builder, h, w, base, top, col, grade)


func _mz_clock(builder: Builder, u: float, y: float, size: float) -> void:
	var half := size * 0.5
	var ink := Color("#634c40")
	var gold := Color("#ba9253")
	builder._kquad(u - half, u + half, y, y + size, 0.035, ink.lightened(0.20))
	builder._kquad(u - half + 0.085, u + half - 0.085, y + 0.085, y + size - 0.085, 0.065, gold)
	var keep := builder._mode
	builder._mode = M_STONE
	var centre := y + size * 0.53
	var out := Vector3(builder._b.x, 0.0, builder._b.y)
	builder._disc(_mz_point(builder, u, 0.095, centre), out, size * 0.345, 16, ink)
	builder._disc(_mz_point(builder, u, 0.125, centre), out, size * 0.26, 16, gold.lightened(0.15))
	builder._ktri(u - 0.075, centre, u, centre - 0.10, u - 0.53, centre + 0.42, 0.155, ink)
	builder._ktri(u + 0.015, centre + 0.025, u + 0.07, centre - 0.10, u + 0.64, centre + 0.22, 0.155, ink)
	builder._mode = keep


func _mz_wall_awning(builder: Builder, u: float, y: float) -> void:
	var col := Color("#9a3937")
	var hw := 0.96
	var a := _mz_point(builder, u - hw, 1.12, y - 0.48)
	var b := _mz_point(builder, u + hw, 1.12, y - 0.48)
	var c := _mz_point(builder, u + hw, -0.035, y)
	var d := _mz_point(builder, u - hw, -0.035, y)
	var keep := builder._mode
	builder._mode = M_STONE
	var normal := (b - a).cross(d - a).normalized()
	builder._quad(a, b, c, d, normal if normal.y > 0.0 else -normal, col)
	builder._kquad(u - hw, u + hw, y - 0.67, y - 0.48, 1.12, col.darkened(0.12))
	builder._mode = keep


func _mz_glass_canopy(builder: Builder, u: float, y: float, hw: float) -> void:
	var depth := 1.10
	builder._kbox(u - hw, u + hw, -0.045, depth, y, y + 0.065, Color("#6c858e"), M_GLASS_ROOF)
	for f: float in [-1.0, 0.0, 1.0]:
		var x := u + f * (hw - 0.08)
		builder._kbox(x - 0.028, x + 0.028, -0.06, depth + 0.025, y - 0.075, y, MZ_IRON)
	for side: float in [-1.0, 1.0]:
		var x := u + side * (hw - 0.14)
		builder._beam(_mz_point(builder, x, -0.035, y + 0.55), _mz_point(builder, x, depth - 0.06, y + 0.05), 0.055, MZ_IRON)


func _mz_faded_panel(builder: Builder, u: float, y: float, w: float, tall: float) -> void:
	var x := u - w * 0.5
	builder._kquad(x, x + w, y, y + tall, 0.04, Color("#af9281"))
	for i in 5:
		var low := y + tall * i / 5.0
		var high := low + tall * 0.17
		builder._ktri(x + 0.14, low + 0.10, x + w - 0.17, low, x + w * (0.48 + 0.20 * sin(i * 2.8)),
				high, 0.07, Color("#846a5a").lightened(i * 0.035))


func _mz_shield(builder: Builder, u: float, y: float) -> void:
	var ink := Color("#514c46")
	builder._kbox(u - 0.33, u + 0.33, -0.028, 0.12, y, y + 0.53, ink)
	builder._ktri(u - 0.33, y, u + 0.33, y, u, y - 0.29, 0.12, ink)
	builder._ktri(u - 0.20, y + 0.38, u + 0.20, y + 0.38, u, y - 0.12, 0.153, ink.lightened(0.19))


func _mz_corner_brackets(builder: Builder, u: float, y: float, hw: float, depth: float, trim: Color) -> void:
	for x: float in [u - hw * 0.54, u + hw * 0.54]:
		builder._beam(_mz_point(builder, x, -0.045, y - 0.73), _mz_point(builder, x, depth * 0.69, y - 0.19), 0.21, trim.darkened(0.16))


## The leaf tips hang below the slab. Clusters sit just in front of the kit's iron rail.
func _mz_trailing_vines(builder: Builder, u: float, y: float, hw: float, col: Color) -> void:
	var spacing := (hw + 0.20) * 0.4
	var leaf := spacing * 0.5 - 0.025
	for k in 6:
		var x := u - hw - 0.20 + k * spacing
		var drop := 0.55 + 0.59 * pow(sin(k * 2.2 + u), 2.0)
		_mz_fleck(builder, x - leaf, x + leaf, y - drop, y + 0.76, 0.825, col.lightened(0.035 * k), k)


## Leaf clusters and flaked plaster follow the piers and the bands between the window rows.
func _mz_wall_cover(builder: Builder, h: Dictionary, w: float, base: float, top: float, col: Color, grade: Vector2) -> void:
	var cover: Array = h["wall_cover"]
	var ivy: bool = cover[0] == "ivy"
	var start := w * float(cover[1])
	var end := w * float(cover[2])
	var step := w / maxi(int(h["bays"]), 1)
	var tint := Color("#3e5939") if ivy else col.lerp(Color("#888680"), 0.57)
	var half_pier := minf(0.72 if ivy else 0.43, step * 0.5 - float(h["hw"]) - 0.29)
	var rows: Array = h["rows"]
	for k in range(int(h["bays"]) + 1):
		var u := step * k
		var a := maxf(start + 0.08, u - half_pier)
		var b := minf(end - 0.08, u + half_pier)
		if b - a < 0.19:
			continue
		for j in range(ceili((top - base - 0.6) / 0.85)):
			var y := base + 0.10 + j * 0.85
			var hi := minf(y + (0.80 if ivy else 0.56), top - 0.45)
			if hi - y > 0.12 and (ivy or (j * 7 + k * 3) % 5 < 3):
				_mz_fleck(builder, a, b, y, hi, 0.045, tint.lerp(col, 0.05 * ((k + j * 7) % 6)), j + k)
	for k in int(h["bays"]):
		var u := (k + 0.5) * step
		var half_band := step * 0.5 - half_pier - 0.06
		if u - half_band < start or u + half_band > end:
			continue
		for j in rows.size():
			var y := base + 0.14 if j == 0 else float(rows[j - 1][0]) + float(rows[j - 1][1]) + 0.54
			var hi := float(rows[j][0]) - 0.29
			if hi - y > 0.12:
				_mz_fleck(builder, u - half_band, u + half_band, y, hi, 0.045, tint.lerp(col, 0.18), j + k)
	if ivy:
		for p: Array in h["ground"]:
			var u := float(p[1]) * w
			var a := maxf(start + 0.08, u - step * 0.5 + 0.07)
			var b := minf(end - 0.08, u + step * 0.5 - 0.07)
			if b - a < 0.19:
				continue
			var ground := lerpf(grade.x, grade.y, float(p[1]))
			var sill := ground + 1.1
			if p[0] == "w":
				_mz_fleck(builder, a, b, ground + 0.06, sill - 0.27, 0.045, tint, roundi(u))
			var edge := u - float(p[2]) - 0.54
			if edge - a > 0.18:
				_mz_fleck(builder, a, edge, sill - 0.21, base - 0.17, 0.045, tint, roundi(u) + 4)


func _mz_fleck(builder: Builder, a: float, b: float, y: float, top: float, v: float, col: Color, seed: int) -> void:
	var u := lerpf(a, b, 0.38 + 0.19 * sin(seed * 2.2))
	builder._ktri(a, lerpf(y, top, 0.23), u, y, b, lerpf(y, top, 0.36), v, col)
	builder._ktri(a, lerpf(y, top, 0.23), b, lerpf(y, top, 0.36), lerpf(a, b, 0.65), top, v, col.lightened(0.08))


## Find where the rising main pitch takes over the roof of a cross gable or shed.
func _mz_roof_meet(roof: Array, from: float, y: float) -> float:
	for i in range(1, roof.size()):
		var a: Array = roof[i - 1]
		var b: Array = roof[i]
		if float(b[0]) > from and float(b[1]) >= y and float(a[1]) < y:
			return lerpf(float(a[0]), float(b[0]), inverse_lerp(float(a[1]), float(b[1]), y))
	return from


func _mz_cross_gable(builder: Builder, h: Dictionary, u: float, hw: float, y: float, col: Color, trim: Color, tile: Color) -> void:
	var centre: Array = h["centre"]
	var proud := float(centre[1])
	var rise := float(centre[2])
	var end := _mz_roof_meet(h["roof"], 0.0, y + rise)
	builder._ktri(u - hw, y, u + hw, y, u, y + rise, proud, col)
	for side: float in [-1.0, 1.0]:
		var edge := u + (hw + 0.12) * side
		builder._ktri(u, y + rise + 0.06, edge, y - 0.055, u + hw * side, y + 0.10, proud + 0.035, trim)
		var a := _mz_point(builder, edge, proud + 0.11, y - 0.035)
		var b := _mz_point(builder, u, proud + 0.11, y + rise + 0.07)
		var c := _mz_point(builder, u, -end, y + rise - 0.045)
		var normal := (b - a).cross(c - a).normalized()
		var keep := builder._mode
		builder._mode = M_STONE
		var uv := Vector2(-1, -1)
		builder._tri(a, b, c, normal if normal.y > 0.0 else -normal, tile, uv, uv, uv, -1.0)
		builder._mode = keep
	builder.kit_ledge(u - hw, u + hw, y - 0.15, 0.13, trim, proud + 0.12)
	var out := Vector3(builder._b.x, 0.0, builder._b.y)
	var keep := builder._mode
	builder._mode = M_STONE
	builder._disc(_mz_point(builder, u, proud + 0.055, y + rise * 0.46), out, 0.52, 12, trim)
	builder._mode = builder._lit_flat(u, y + rise * 0.46)
	builder._disc(_mz_point(builder, u, proud + 0.09, y + rise * 0.46), out, 0.39, 12, MZ_GLASS)
	builder._mode = keep


func _mz_shed_dormer(builder: Builder, w: float, y: float, tall: float, run: float, col: Color) -> void:
	var top := y + tall
	builder._kquad(0.0, w, y - 0.12, top, 0.0, MZ_WHITE)
	builder.kit_ribbon(0.15, w - 0.15, y + 0.10, tall - 0.21, 0.70, MZ_WHITE, MZ_GLASS)
	var keep := builder._mode
	builder._mode = M_STONE
	for side: float in [-1.0, 1.0]:
		var u := 0.0 if side < 0.0 else w
		var uv := Vector2(-1, -1)
		builder._tri(_mz_point(builder, u, 0.0, y - 0.12), _mz_point(builder, u, 0.0, top),
				_mz_point(builder, u, -run, top + 0.18), Vector3(builder._a.x, 0.0, builder._a.y) * side,
				col.darkened(0.20), uv, uv, uv, -1.0)
	var a := _mz_point(builder, -0.09, 0.10, top + 0.04)
	var b := _mz_point(builder, w + 0.09, 0.10, top + 0.04)
	var c := _mz_point(builder, w + 0.09, -run, top + 0.18)
	var d := _mz_point(builder, -0.09, -run, top + 0.18)
	var normal := (b - a).cross(d - a).normalized()
	builder._quad(a, b, c, d, normal if normal.y > 0.0 else -normal, col)
	builder._kquad(-0.09, w + 0.09, top - 0.05, top + 0.04, 0.10, col.darkened(0.17))
	builder._mode = keep
