extends RefCounted
## Small drive-through pieces for the street-details batch. Local +Z faces out, except for the
## reused stop post. All colour and lettering go through the actors' existing vertex attributes.

const Props := preload("res://scripts/props.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const STEEL := Color("#797f84")
const BLUE := Color("#175297")
const RED := Color("#c92c36")
const WHITE := Color("#f1eee3")
const INK := Color("#222429")
const BIKE_PAINTS := [Color("#963c39"), Color("#316759"), Color("#d3a94b"), Color("#56677d")]
const SIGN_CODES := ["D-6", "D-18", "B-36", "B-2", "D-3", "D-1", "C-2", "C-5", "C-9", "B-21", "B-22", "B-33"]
const PLATE := 0.65
const SIGN_BASE := 2.2
const SIGN_STEP := 0.71


static func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour)


static func _poly(st: SurfaceTool, xf: Transform3D, points: Array, z: float, colour: Color, back := false) -> void:
	var n := -xf.basis.z if back else xf.basis.z
	var a: Vector2 = points[0]
	for i in range(1, points.size() - 1):
		var b: Vector2 = points[i]
		var c: Vector2 = points[i + 1]
		Props.tri(st, xf * Vector3(a.x, a.y, z), xf * Vector3(b.x, b.y, z), xf * Vector3(c.x, c.y, z), n, colour)


static func _rect(st: SurfaceTool, xf: Transform3D, p: Vector2, size: Vector2, z: float, colour: Color) -> void:
	var h := size * 0.5
	_poly(st, xf, [p - h, p + Vector2(h.x, -h.y), p + h, p + Vector2(-h.x, h.y)], z, colour)


static func _line(st: SurfaceTool, xf: Transform3D, a: Vector2, b: Vector2, width: float, z: float, colour: Color, back := false) -> void:
	var h := (b - a).orthogonal().normalized() * width * 0.5
	_poly(st, xf, [a - h, b - h, b + h, a + h], z, colour, back)


static func _disc(st: SurfaceTool, xf: Transform3D, r: float, z: float, colour: Color, sides: int, back := false) -> void:
	var points := []
	for i in sides:
		points.append(Vector2.from_angle(PI * 0.5 + i * TAU / sides) * r)
	_poly(st, xf, points, z, colour, back)


static func _arrow(st: SurfaceTool, xf: Transform3D, angle: float, colour: Color) -> void:
	var u := Vector2.DOWN.rotated(angle)  # sign-local Y increases upwards
	var v := u.orthogonal() * 0.132
	_line(st, xf, -u * 0.205, u * 0.06, 0.097, 0.009, colour)
	_poly(st, xf, [u * 0.22, u * 0.035 + v, u * 0.035 - v], 0.009, colour)


static func _ring_plate(st: SurfaceTool, xf: Transform3D, rim: Color, fill: Color, sides: int) -> void:
	_disc(st, xf, PLATE * 0.5, 0.0, STEEL, sides, true)
	_disc(st, xf, PLATE * 0.5, 0.0, rim, sides)
	if fill != rim:
		_disc(st, xf, 0.263, 0.004, fill, sides)


## Distinct silhouettes and flat symbols. All overlays face only the incoming driver.
static func _sign(st: SurfaceTool, xf: Transform3D, code: String) -> void:
	var h := PLATE * 0.5
	var square := [Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]
	match code:
		"D-6", "D-18", "D-3":
			_poly(st, xf, square, 0.0, STEEL, true)
			_poly(st, xf, square, 0.0, BLUE)
			match code:
				"D-6":
					_poly(st, xf, [Vector2(0, 0.263), Vector2(0.266, -0.195), Vector2(-0.266, -0.195)], 0.004, WHITE)
					for pair: Array in [[Vector2(0.02, 0.111), Vector2(-0.025, -0.035)],
							[Vector2(-0.025, -0.035), Vector2(-0.092, -0.115)],
							[Vector2(-0.025, -0.035), Vector2(0.075, -0.115)],
							[Vector2(-0.064, 0.008), Vector2(0.099, 0.025)]]:
						_line(st, xf, pair[0], pair[1], 0.029, 0.009, INK)
					_rect(st, xf, Vector2(0.041, 0.146), Vector2(0.046, 0.046), 0.009, INK)
					for x: float in [-0.12, 0.0, 0.12]:
						_rect(st, xf, Vector2(x, -0.15), Vector2(0.07, 0.019), 0.009, INK)
				"D-18":
					_rect(st, xf, Vector2(-0.108, 0), Vector2(0.08, 0.43), 0.005, WHITE)
					_poly(st, xf, [Vector2(-0.07, 0.215), Vector2(0.105, 0.215), Vector2(0.158, 0.161),
							Vector2(0.158, 0.022), Vector2(0.105, -0.031), Vector2(-0.07, -0.031)], 0.005, WHITE)
					_rect(st, xf, Vector2(0.015, 0.095), Vector2(0.115, 0.081), 0.009, BLUE)
				"D-3":
					_arrow(st, xf, 0.0, WHITE)
		"D-1":
			var diamond := [Vector2(0, -h), Vector2(h, 0), Vector2(0, h), Vector2(-h, 0)]
			_poly(st, xf, diamond, 0, STEEL, true)
			_poly(st, xf, diamond, 0, WHITE)
			var middle := xf.scaled_local(Vector3(0.78, 0.78, 1.0))
			_poly(st, middle, diamond, 0.005, Color("#efbd31"))
		"C-5", "C-9":
			_ring_plate(st, xf, BLUE, BLUE, 12)
			_arrow(st, xf, 0.0 if code == "C-5" else -PI * 0.75, WHITE)
		"C-2":
			_ring_plate(st, xf, BLUE, BLUE, 12)
			_rect(st, xf, Vector2(-0.117, -0.063), Vector2(0.098, 0.274), 0.009, WHITE)
			_rect(st, xf, Vector2(-0.024, 0.067), Vector2(0.198, 0.098), 0.0095, WHITE)
			_poly(st, xf, [Vector2(0.228, 0.067), Vector2(0.065, -0.049), Vector2(0.065, 0.183)], 0.009, WHITE)
		"B-2":
			_ring_plate(st, xf, RED, RED, 12)
			_rect(st, xf, Vector2.ZERO, Vector2(0.43, 0.117), 0.008, WHITE)
		"B-36":
			_ring_plate(st, xf, RED, BLUE, 12)
			for s: float in [-1.0, 1.0]:
				_line(st, xf, Vector2(-0.201, -0.201 * s), Vector2(0.201, 0.201 * s), 0.063, 0.009, RED)
		"B-21", "B-22":
			_ring_plate(st, xf, RED, WHITE, 12)
			var s := -1.0 if code == "B-21" else 1.0
			_line(st, xf, Vector2(-s * 0.068, -0.19), Vector2(-s * 0.068, 0.060), 0.065, 0.009, INK)
			_line(st, xf, Vector2(-s * 0.10, 0.06), Vector2(s * 0.082, 0.06), 0.065, 0.009, INK)
			_poly(st, xf, [Vector2(s * 0.168, 0.06), Vector2(s * 0.062, 0.151), Vector2(s * 0.062, -0.031)], 0.009, INK)
			_line(st, xf, Vector2(-0.204, 0.204), Vector2(0.204, -0.204), 0.059, 0.013, RED)
		"B-33":
			_ring_plate(st, xf, RED, WHITE, 10)
			# Two large line digits, under the single-sign triangle budget.
			for digit in 2:
				var cx := -0.106 + 0.212 * digit
				for y: float in [-0.13, 0.13]:
					_rect(st, xf, Vector2(cx, y), Vector2(0.143, 0.040), 0.009, INK)
				if digit == 0:
					_rect(st, xf, Vector2(cx, 0), Vector2(0.143, 0.04), 0.009, INK)
				for s: float in ([-1.0, 1.0] if digit == 1 else [1.0]):
					_rect(st, xf, Vector2(cx + s * 0.052, 0), Vector2(0.039, 0.243), 0.009, INK)


static func _sign_pole(st: SurfaceTool, xf: Transform3D, plates: Array) -> void:
	var height := SIGN_BASE + PLATE + SIGN_STEP * (plates.size() - 1) - 0.05
	_box(st, xf, Vector3(0, height * 0.5, -0.034), Vector3(0.052, height, 0.061), STEEL)
	for i in plates.size():
		var face := xf.translated_local(Vector3(0, SIGN_BASE + PLATE * 0.5 + SIGN_STEP * i, 0))
		_sign(st, face.rotated_local(Vector3.UP, float(plates[i][1])), str(plates[i][0]))


static func _lettering(st: SurfaceTool, xf: Transform3D, word: String, at: Vector3, width: float, px: float, ink: Color) -> void:
	var pixels := PixelFont.width(word)
	if pixels <= 0:
		return
	var size := minf(px, width / pixels)
	PixelFont.add_merged_quads(st, word, xf * (at - Vector3.RIGHT * pixels * size * 0.5),
			xf.basis.x, -xf.basis.y, size, ink, Props.FIXED)


static func _locker(st: SurfaceTool, xf: Transform3D, word: String) -> void:
	_box(st, xf, Vector3(0, 1.05, 0), Vector3(2.4, 2.10, 0.65), Color("#545951"))
	_rect(st, xf, Vector2(0, 1.955), Vector2(2.38, 0.264), 0.326, Color("#ecca32"))
	for i in 7:
		for j in 5:
			var p := Vector2((i - 3) * 0.334, 0.23 + j * 0.344)
			var door := Color("#bfc0b8").darkened(0.027 * ((i * 3 + j) % 4))
			_rect(st, xf, p, Vector2(0.323, 0.331), 0.327, door)
	_rect(st, xf, Vector2(0, 1.422), Vector2(0.255, 0.228), 0.330, INK)
	_rect(st, xf, Vector2(0, 1.462), Vector2(0.175, 0.101), 0.333, Color("#495d59"))
	_lettering(st, xf, word, Vector3(0, 2.062, 0.329), 2.08, 0.031, INK)


## Thin pieces read from both sides. The bike's local Z is the length of its frame.
static func _bike(st: SurfaceTool, xf: Transform3D, paint: Color) -> void:
	var side := xf.rotated_local(Vector3.UP, PI * 0.5)
	var dark := Color("#292b2d")
	for cx: float in [-0.605, 0.605]:
		for i in 5:
			var centre := Vector2(cx, 0.30)
			var a := Vector2.from_angle(TAU * i / 5.0 - PI * 0.5)
			var b := Vector2.from_angle(TAU * (i + 1) / 5.0 - PI * 0.5)
			var band := [centre + a * 0.30, centre + b * 0.30, centre + b * 0.257, centre + a * 0.257]
			_poly(st, side, band, 0, dark)
			_poly(st, side, band, 0, dark, true)
	var hub := Vector2(-0.605, 0.30)
	var crank := Vector2(-0.04, 0.34)
	var seat := Vector2(-0.20, 0.79)
	var head := Vector2(0.37, 0.72)
	for segment: Array in [[hub, crank], [hub, seat], [crank, seat], [crank, head], [seat, head]]:
		_line(st, side, segment[0], segment[1], 0.036, 0, paint)
		_line(st, side, segment[0], segment[1], 0.036, 0, paint, true)
	var grip := [Vector2(-0.24, 0.866), Vector2(0.24, 0.866), Vector2(0, 0.904)]
	# The fork and saddle read in profile, the grip and cable across the rack.
	for back: bool in [false, true]:
		_poly(st, side, [Vector2(0.605, 0.278), Vector2(0.328, 0.890), Vector2(0.396, 0.858)], 0, paint, back)
		_poly(st, side, [Vector2(-0.30, 0.826), Vector2(-0.07, 0.845), Vector2(-0.22, 0.786)], 0, dark, back)
		_poly(st, xf, grip, -0.37, dark, back)
		_line(st, xf, Vector2(0.0, 0.407), Vector2(0.213, 0.454), 0.021, 0.11, dark, back)


static func _pipe(st: SurfaceTool, xf: Transform3D, arg: Array) -> void:
	var height := float(arg[0])
	var zinc := Color("#55585b") if bool(arg[1]) else Color("#3e4143")
	for i in 6:
		var a := Vector2.from_angle(i * TAU / 6.0)
		var b := Vector2.from_angle((i + 1) * TAU / 6.0)
		var bottom_a := Vector3(a.x * 0.055, 0.20, 0.076 + a.y * 0.055)
		var bottom_b := Vector3(b.x * 0.055, 0.20, 0.076 + b.y * 0.055)
		var top := Vector3.UP * (height - 0.20)
		var n := xf.basis * Vector3(a.x + b.x, 0.0, a.y + b.y).normalized()
		Props.tri(st, xf * bottom_a, xf * bottom_b, xf * (bottom_b + top), n, zinc)
		Props.tri(st, xf * bottom_a, xf * (bottom_b + top), xf * (bottom_a + top), n, zinc)
	for y: float in [0.72, height - 0.36]:
		_box(st, xf, Vector3(0, y, 0.071), Vector3(0.148, 0.043, 0.137), zinc.darkened(0.12))
	var shoe := xf.translated_local(Vector3(0, 0.19, 0.144)).rotated_local(Vector3.RIGHT, -0.64)
	_box(st, shoe, Vector3.ZERO, Vector3(0.11, 0.33, 0.11), zinc)


static func _ac(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0, 0.30, 0.15), Vector3(0.80, 0.60, 0.30), Color("#e1ded2"))
	var grille := xf.translated_local(Vector3(-0.112, 0.30, 0.301))
	_disc(st, grille, 0.206, 0, INK, 12)
	for y: float in [-0.12, -0.06, 0.0, 0.06, 0.12]:
		_rect(st, grille, Vector2(0, y), Vector2(0.34, 0.014), 0.003, STEEL)
	for x: float in [-0.29, 0.29]:
		_box(st, xf, Vector3(x, -0.025, 0.15), Vector3(0.043, 0.05, 0.3), STEEL)
		_box(st, xf, Vector3(x, -0.105, 0.021), Vector3(0.043, 0.17, 0.04), STEEL)


static func _number(st: SurfaceTool, xf: Transform3D, text: String) -> void:
	_box(st, xf, Vector3(0, 0, 0.011), Vector3(0.45, 0.30, 0.022), BLUE)
	_rect(st, xf, Vector2.ZERO, Vector2(0.429, 0.279), 0.023, WHITE)
	_rect(st, xf, Vector2.ZERO, Vector2(0.410, 0.261), 0.024, BLUE)
	_lettering(st, xf, text, Vector3(0, 0.103, 0.025), 0.37, 0.025, WHITE)


static func add_item(st: SurfaceTool, kind: String, xf: Transform3D, arg: Variant) -> void:
	match kind:
		"sign":
			_sign_pole(st, xf, arg)
		"locker":
			_locker(st, xf, str(arg))
		"bike":
			_bike(st, xf, BIKE_PAINTS[int(arg)])
		"cafe":
			var open := str(arg) == "open"
			var canopy := Color("#824244") if open else Color("#4f6758")
			Props.add_cafe_set(st, xf, canopy, 1.62 if open else 0.0)
			if not open:
				_box(st, xf, Vector3(0, 1.50, 0), Vector3(0.055, 1.5, 0.055), STEEL)
				var furled := xf.translated_local(Vector3(0, 2.10, 0)).rotated_local(Vector3.UP, PI * 0.25)
				_box(st, furled, Vector3.ZERO, Vector3(0.17, 0.71, 0.17), canopy)
		"post":
			Props.add_stop_post(st, xf)
		"pipe":
			_pipe(st, xf, arg)
		"ac":
			_ac(st, xf)
		"number":
			_number(st, xf, str(arg))
