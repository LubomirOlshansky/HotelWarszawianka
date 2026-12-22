## The little pictures of the 3D padel menus (menus.gd), all drawn in code with a CanvasItem's
## draw calls: line icons on a unit box, the round club badge, and the two venue illustrations
## (DESKA at golden hour, the ribbed PALETY hall). Static and pure: a caller passes the item it is
## drawing on (inside its `_draw`), a centre, a size in px and a colour. Nothing is loaded.
extends RefCounted


## Draws icon `name` centred on `c`, `s` px wide, stroke `w` px, colour `col`.
static func draw(ci: CanvasItem, name: StringName, c: Vector2, s: float, col: Color, w: float = 1.8) -> void:
	match name:
		&"arrow":
			ci.draw_line(c + Vector2(-0.5, 0.0) * s, c + Vector2(0.5, 0.0) * s, col, w, true)
			ci.draw_polyline(PackedVector2Array([c + Vector2(0.14, -0.34) * s, c + Vector2(0.5, 0.0) * s,
					c + Vector2(0.14, 0.34) * s]), col, w, true)
		&"check":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-0.38, 0.02) * s, c + Vector2(-0.1, 0.3) * s,
					c + Vector2(0.4, -0.3) * s]), col, w, true)
		&"chevron_down":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-0.34, -0.14) * s, c + Vector2(0.0, 0.2) * s,
					c + Vector2(0.34, -0.14) * s]), col, w, true)
		&"chevron_right":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-0.14, -0.34) * s, c + Vector2(0.2, 0.0) * s,
					c + Vector2(-0.14, 0.34) * s]), col, w, true)
		&"close":
			ci.draw_line(c + Vector2(-0.34, -0.34) * s, c + Vector2(0.34, 0.34) * s, col, w, true)
			ci.draw_line(c + Vector2(-0.34, 0.34) * s, c + Vector2(0.34, -0.34) * s, col, w, true)
		&"gear":
			ci.draw_arc(c, 0.3 * s, 0.0, TAU, 28, col, w, true)
			ci.draw_arc(c, 0.11 * s, 0.0, TAU, 14, col, w, true)
			for i: int in 8:
				var a: float = float(i) * TAU / 8.0
				var d := Vector2(cos(a), sin(a))
				ci.draw_line(c + d * 0.3 * s, c + d * 0.45 * s, col, w * 1.5, true)
		&"gamepad":
			var pts: PackedVector2Array = PackedVector2Array()
			for p: Vector2 in [Vector2(-0.3, -0.28), Vector2(0.3, -0.28), Vector2(0.44, -0.2), Vector2(0.5, 0.08),
					Vector2(0.52, 0.3), Vector2(0.44, 0.38), Vector2(0.32, 0.3), Vector2(0.2, 0.14),
					Vector2(-0.2, 0.14), Vector2(-0.32, 0.3), Vector2(-0.44, 0.38), Vector2(-0.52, 0.3),
					Vector2(-0.5, 0.08), Vector2(-0.44, -0.2), Vector2(-0.3, -0.28)]:
				pts.append(c + p * s)
			ci.draw_polyline(pts, col, w, true)
			ci.draw_line(c + Vector2(-0.34, -0.08) * s, c + Vector2(-0.16, -0.08) * s, col, w * 0.8, true)
			ci.draw_line(c + Vector2(-0.25, -0.17) * s, c + Vector2(-0.25, 0.01) * s, col, w * 0.8, true)
			ci.draw_circle(c + Vector2(0.2, -0.1) * s, 0.04 * s + 0.5, col, true, -1.0, true)
			ci.draw_circle(c + Vector2(0.32, 0.0) * s, 0.04 * s + 0.5, col, true, -1.0, true)
		&"pin":
			var top: Vector2 = c + Vector2(0.0, -0.12) * s
			var r: float = 0.3 * s
			var pts2: PackedVector2Array = PackedVector2Array()
			for i: int in 17:
				var a: float = deg_to_rad(-210.0 + float(i) * 240.0 / 16.0)
				pts2.append(top + Vector2(cos(a), sin(a)) * r)
			pts2.append(c + Vector2(0.0, 0.5) * s)
			pts2.append(pts2[0])
			ci.draw_polyline(pts2, col, w, true)
			ci.draw_circle(top, 0.1 * s, col, false, w * 0.9, true)
		&"target":
			ci.draw_arc(c, 0.46 * s, 0.0, TAU, 32, col, w, true)
			ci.draw_arc(c, 0.27 * s, 0.0, TAU, 24, col, w, true)
			ci.draw_circle(c, 0.09 * s, col, true, -1.0, true)
		&"camera":
			ci.draw_arc(c + Vector2(0.0, 0.06) * s, 0.17 * s, 0.0, TAU, 20, col, w, true)
			var sb := StyleBoxFlat.new()
			sb.draw_center = false
			sb.border_color = col
			sb.set_border_width_all(maxi(1, roundi(w)))
			sb.set_corner_radius_all(maxi(2, roundi(0.12 * s)))
			sb.anti_aliasing = true
			ci.draw_style_box(sb, Rect2(c + Vector2(-0.46, -0.28) * s, Vector2(0.92, 0.66) * s))
			ci.draw_line(c + Vector2(-0.14, -0.34) * s, c + Vector2(0.14, -0.34) * s, col, w * 1.2, true)
		&"sound_on":
			_speaker(ci, c, s, col, w)
			ci.draw_arc(c + Vector2(0.06, 0.0) * s, 0.22 * s, deg_to_rad(-45.0), deg_to_rad(45.0), 10, col, w, true)
			ci.draw_arc(c + Vector2(0.06, 0.0) * s, 0.4 * s, deg_to_rad(-45.0), deg_to_rad(45.0), 12, col, w, true)
		&"sound_off":
			_speaker(ci, c + Vector2(-0.1, 0.0) * s, s, col, w)
			ci.draw_line(c + Vector2(0.18, -0.16) * s, c + Vector2(0.46, 0.16) * s, col, w, true)
			ci.draw_line(c + Vector2(0.18, 0.16) * s, c + Vector2(0.46, -0.16) * s, col, w, true)
		&"replay":
			var th0: float = deg_to_rad(225.0)
			ci.draw_arc(c, 0.4 * s, th0, th0 + deg_to_rad(285.0), 30, col, w, true)
			var tip: Vector2 = c + Vector2(cos(th0), sin(th0)) * 0.4 * s
			var dir := Vector2(sin(th0), -cos(th0))
			var perp := Vector2(-dir.y, dir.x)
			ci.draw_polyline(PackedVector2Array([tip - dir * 0.2 * s + perp * 0.2 * s, tip + dir * 0.06 * s,
					tip - dir * 0.2 * s - perp * 0.2 * s]), col, w, true)
			_triangle(ci, c + Vector2(-0.08, -0.15) * s, c + Vector2(0.17, 0.0) * s,
					c + Vector2(-0.08, 0.15) * s, col)
		&"pause":
			ci.draw_line(c + Vector2(-0.17, -0.3) * s, c + Vector2(-0.17, 0.3) * s, col, 0.14 * s, true)
			ci.draw_line(c + Vector2(0.17, -0.3) * s, c + Vector2(0.17, 0.3) * s, col, 0.14 * s, true)
		&"play":
			_triangle(ci, c + Vector2(-0.2, -0.32) * s, c + Vector2(0.3, 0.0) * s,
					c + Vector2(-0.2, 0.32) * s, col)
		&"racket":
			var hc: Vector2 = c + Vector2(0.06, -0.1) * s
			ci.draw_arc(hc, 0.3 * s, 0.0, TAU, 28, col, w, true)
			ci.draw_line(c + Vector2(-0.14, 0.12) * s, c + Vector2(-0.44, 0.44) * s, col, w * 1.6, true)
			for p: Vector2 in [Vector2(0.0, -0.2), Vector2(0.12, -0.2), Vector2(0.06, -0.08), Vector2(-0.02, -0.06)]:
				ci.draw_circle(c + p * s, 0.025 * s + 0.4, col, true, -1.0, true)
		&"trophy":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-0.26, -0.4) * s, c + Vector2(0.26, -0.4) * s,
					c + Vector2(0.24, -0.1) * s, c + Vector2(0.1, 0.08) * s, c + Vector2(-0.1, 0.08) * s,
					c + Vector2(-0.24, -0.1) * s, c + Vector2(-0.26, -0.4) * s]), col, w, true)
			ci.draw_arc(c + Vector2(-0.28, -0.26) * s, 0.12 * s, deg_to_rad(90.0), deg_to_rad(270.0), 8, col, w, true)
			ci.draw_arc(c + Vector2(0.28, -0.26) * s, 0.12 * s, deg_to_rad(-90.0), deg_to_rad(90.0), 8, col, w, true)
			ci.draw_line(c + Vector2(0.0, 0.08) * s, c + Vector2(0.0, 0.3) * s, col, w, true)
			ci.draw_line(c + Vector2(-0.2, 0.4) * s, c + Vector2(0.2, 0.4) * s, col, w * 1.3, true)
			ci.draw_line(c + Vector2(-0.12, 0.3) * s, c + Vector2(0.12, 0.3) * s, col, w, true)
		_:
			pass


## Filled icon triangle with an antialiased edge.
static func _triangle(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([a, b, c]), col)
	ci.draw_polyline(PackedVector2Array([a, b, c, a]), col, 0.5, true)


static func _speaker(ci: CanvasItem, c: Vector2, s: float, col: Color, w: float) -> void:
	ci.draw_polyline(PackedVector2Array([c + Vector2(-0.46, -0.14) * s, c + Vector2(-0.3, -0.14) * s,
			c + Vector2(-0.06, -0.38) * s, c + Vector2(-0.06, 0.38) * s, c + Vector2(-0.3, 0.14) * s,
			c + Vector2(-0.46, 0.14) * s, c + Vector2(-0.46, -0.14) * s]), col, w, true)


## The round club badge: a lime ball with two seams and a dark court line, drawn in `r` px radius.
static func badge(ci: CanvasItem, c: Vector2, r: float, lime: Color, ink: Color) -> void:
	ci.draw_circle(c, r, lime, true, -1.0, true)
	ci.draw_arc(c + Vector2(-r * 1.02, 0.0), r * 0.86, deg_to_rad(-48.0), deg_to_rad(48.0), 14, ink, maxf(1.4, r * 0.14), true)
	ci.draw_arc(c + Vector2(r * 1.02, 0.0), r * 0.86, deg_to_rad(132.0), deg_to_rad(228.0), 14, ink, maxf(1.4, r * 0.14), true)
	ci.draw_line(c + Vector2(-r * 0.62, r * 0.46), c + Vector2(r * 0.62, r * 0.46), ink, maxf(1.2, r * 0.1), true)


## A vertical two-colour gradient filling `r` (four coloured vertices, no texture).
static func gradient(ci: CanvasItem, r: Rect2, top: Color, bottom: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([top, top, bottom, bottom]))


## A small illustration of a venue in rect `r` (about 2:1): &"deska" is the Vistula club at golden
## hour (sky, sun, river, poplars, court), &"palety" the ribbed hall (roof ribs, lamps, court).
static func venue_art(ci: CanvasItem, r: Rect2, venue: StringName) -> void:
	var x0: float = r.position.x
	var y0: float = r.position.y
	var w: float = r.size.x
	var h: float = r.size.y
	if venue == &"palety":
		gradient(ci, r, Color("23202f"), Color("4a3a3c"))
		# The barrel roof ribs.
		for i: int in 9:
			var fx: float = float(i) / 8.0
			var xa: float = x0 + w * (0.5 + (fx - 0.5) * 0.35)
			var xb: float = x0 + w * fx
			ci.draw_line(Vector2(xa, y0), Vector2(xb, y0 + h * 0.62), Color(0.84, 0.62, 0.42, 0.55), 1.0, true)
		ci.draw_rect(Rect2(x0, y0 + h * 0.18, w, 1.3), Color(0.9, 0.7, 0.5, 0.45))
		# Two rows of lamps.
		for i: int in 7:
			var lx: float = x0 + w * (0.12 + 0.76 * float(i) / 6.0)
			ci.draw_circle(Vector2(lx, y0 + h * 0.3), 1.5, Color("ffe7b0"), true, -1.0, true)
			ci.draw_circle(Vector2(lx, y0 + h * 0.46), 1.2, Color(1.0, 0.9, 0.7, 0.8), true, -1.0, true)
		ci.draw_rect(Rect2(x0, y0 + h * 0.6, w, h * 0.4), Color("1f3b5c"))
		_court(ci, Rect2(x0 + w * 0.08, y0 + h * 0.62, w * 0.84, h * 0.36), Color(1, 1, 1, 0.55))
	else:
		gradient(ci, r, Color("e89a62"), Color("ffd89a"))
		ci.draw_circle(Vector2(x0 + w * 0.5, y0 + h * 0.42), h * 0.2, Color("fff1c4"), true, -1.0, true)
		ci.draw_rect(Rect2(x0, y0 + h * 0.5, w, h * 0.16), Color("6f8fa4"))
		ci.draw_rect(Rect2(x0, y0 + h * 0.5, w, 1.2), Color(1, 1, 1, 0.5))
		ci.draw_rect(Rect2(x0, y0 + h * 0.66, w, h * 0.34), Color("2c5d73"))
		# Poplars on both banks.
		for fx: float in [0.1, 0.19, 0.83, 0.92]:
			var px: float = x0 + w * fx
			ci.draw_colored_polygon(PackedVector2Array([Vector2(px, y0 + h * 0.18), Vector2(px + w * 0.035, y0 + h * 0.62),
					Vector2(px - w * 0.035, y0 + h * 0.62)]), Color("22454d"))
		_court(ci, Rect2(x0 + w * 0.12, y0 + h * 0.68, w * 0.76, h * 0.3), Color(0.9, 1.0, 0.7, 0.7))


## A court seen from behind in perspective: trapezoid outline, net line and centre line.
static func _court(ci: CanvasItem, r: Rect2, col: Color) -> void:
	var tl := Vector2(r.position.x + r.size.x * 0.2, r.position.y)
	var tr := Vector2(r.end.x - r.size.x * 0.2, r.position.y)
	var br := r.end
	var bl := Vector2(r.position.x, r.end.y)
	ci.draw_polyline(PackedVector2Array([bl, tl, tr, br, bl]), col, 1.0, true)
	var mid_y: float = r.position.y + r.size.y * 0.45
	ci.draw_line(Vector2(lerpf(bl.x, tl.x, 0.55), mid_y), Vector2(lerpf(br.x, tr.x, 0.55), mid_y), col, 1.0, true)
	ci.draw_line(Vector2(r.get_center().x, r.position.y), Vector2(r.get_center().x, r.end.y), col, 1.0, true)
