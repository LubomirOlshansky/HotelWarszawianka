extends RefCounted
## The props of "Warsaw 2028" on Towarowa in a still-shot reel (still_reel.gd): the TESŁO that takes off with its charger
## still plugged in, a landing pad, the flying taxi's stop with its lit TAXI sign, a suitcase, and the drone that brings
## a kebab to a balcony. Videos only, like the rig itself. F 2026-12-26: "something like a TESŁO flying off a roof".
##
## A figure faces -z with the ground at y 0. PAINT parts take the row's own "paint".

const Models := preload("res://scripts/models.gd")
const IDS := ["teslo", "charger", "pad", "taxi_stop", "suitcase", "drone", "kebab_drop", "balcony",
		"teslo_fly", "fly_sedan", "fly_suv", "fly_hatch", "fly_van", "fly_taxi", "city_sedan", "city_suv", "city_hatch", "city_van"]
const YELLOW := Color("#ffc91f")
const DARK := Color("#22252b")
const PALE := Color("#f2f0ea")
const GLOW := Color("#8fe3ff")
## The sign's letters, five rows of pixels each.
const TAXI := {"T": ["###", ".#.", ".#.", ".#.", ".#."], "A": [".#.", "#.#", "###", "#.#", "#.#"], "X": ["#.#", "#.#", ".#.", "#.#", "#.#"], "I": ["#", "#", "#", "#", "#"]}


static func mesh(id: String) -> ArrayMesh:
	if id == "teslo":
		return _teslo()
	var s := Models.Shape.new()
	match id:
		"charger":  # a wall box on a post, with the bit of roof it came off with
			s.box(Vector3(0.0, 0.08, 0.0), Vector3(1.0, 0.16, 0.8), Models.fin(Color("#9d978c")))
			s.box(Vector3(0.0, 0.95, 0.0), Vector3(0.62, 1.6, 0.42), Models.fin(PALE))
			s.box(Vector3(0.0, 1.3, -0.22), Vector3(0.42, 0.5, 0.04), Models.fin(Color("#35d07f"), Models.LIT_SIGN))
			s.box(Vector3(0.0, 1.8, 0.0), Vector3(0.7, 0.12, 0.5), Models.fin(Color("#d8332e")))
		"pad": _pad(s)
		"taxi_stop": _stop(s)
		"suitcase":
			s.box(Vector3(0.0, 0.36, 0.0), Vector3(0.62, 0.6, 0.26), Models.fin(Color.WHITE, Models.PAINT))
			s.box(Vector3(0.0, 0.74, 0.0), Vector3(0.24, 0.12, 0.06), Models.fin(DARK))
			for x: float in [-0.18, 0.18]:
				s.box(Vector3(x, 0.36, 0.0), Vector3(0.05, 0.62, 0.28), Models.fin(DARK))
		"drone":
			s.box(Vector3.ZERO, Vector3(0.7, 0.22, 0.7), Models.fin(DARK))
			s.box(Vector3(0.0, 0.14, 0.0), Vector3(0.36, 0.1, 0.36), Models.fin(YELLOW))
			for k in 4:
				var at := Vector3(0.75 * (1.0 if k % 2 == 0 else -1.0), 0.06, 0.75 * (1.0 if k < 2 else -1.0))
				s.box(at * 0.55, Vector3(0.62, 0.08, 0.1), Models.fin(DARK))
				s.box(at + Vector3(0.0, 0.14, 0.0), Vector3(0.9, 0.03, 0.12), Models.fin(Color("#e9ecef")))
				s.box(at + Vector3(0.0, 0.14, 0.0), Vector3(0.12, 0.03, 0.9), Models.fin(Color("#e9ecef")))
		"kebab_drop": _kebab(s)
		"balcony": _balcony(s)
		"teslo_fly": _teslo_fly(s)
		"fly_sedan", "fly_suv", "fly_hatch", "fly_van", "fly_taxi": _today(s, id.trim_prefix("fly_"), true)
		"city_sedan", "city_suv", "city_hatch", "city_van": _today(s, id.trim_prefix("city_"), false)
	return s.mesh()


## Bartek's car from the game (ev_tow.gd), turned to face -z as every figure of the cast does.
static func _teslo() -> ArrayMesh:
	var src: ArrayMesh = (load("res://scripts/ev_tow.gd") as GDScript).call("car_mesh")
	var out := ArrayMesh.new()
	var st := SurfaceTool.new()
	for i in src.get_surface_count():
		st.append_from(src, i, Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	return st.commit(out)


static func _disc(s: Models.Shape, r: float, y: float, f: Array) -> void:
	for k in 20:
		var a := TAU * k / 20.0
		var b := TAU * (k + 1) / 20.0
		s.tri(Vector3(0.0, y, 0.0), Vector3(cos(a) * r, y, sin(a) * r), Vector3(cos(b) * r, y, sin(b) * r), f, Vector3.UP)
		s.quad(Vector3(cos(a) * r, 0.0, sin(a) * r), Vector3(cos(b) * r, 0.0, sin(b) * r), Vector3(cos(b) * r, y, sin(b) * r),
				Vector3(cos(a) * r, y, sin(a) * r), f, Vector3(cos(a), 0.0, sin(a)))


## A round pad 9 m across: dark, a yellow ring, an arrow up.
static func _pad(s: Models.Shape) -> void:
	_disc(s, 4.5, 0.3, Models.fin(YELLOW))
	_disc(s, 4.0, 0.33, Models.fin(Color("#4a4f58")))
	s.box(Vector3(0.0, 0.34, 0.7), Vector3(0.8, 0.06, 3.0), Models.fin(PALE))
	s.tri(Vector3(-1.7, 0.38, -0.6), Vector3(1.7, 0.38, -0.6), Vector3(0.0, 0.38, -2.8), Models.fin(PALE), Vector3.UP)


## A balcony that sticks out of a wall at z 0 towards -z: open door, floor, railing, a plant. The floor's top is at y 0.
static func _balcony(s: Models.Shape) -> void:
	s.box(Vector3(0.0, -0.15, -1.6), Vector3(5.2, 0.3, 3.2), Models.fin(PALE))
	s.box(Vector3(0.0, 1.9, -0.06), Vector3(3.0, 3.8, 0.12), Models.fin(DARK))
	s.box(Vector3(0.0, 1.8, -0.14), Vector3(1.4, 3.4, 0.06), Models.fin(Color("#f6d28a")))
	for x: float in [-2.5, 2.5]:
		s.box(Vector3(x, 1.25, -1.6), Vector3(0.1, 0.1, 3.1), Models.fin(DARK))
		s.box(Vector3(x, 0.6, -3.1), Vector3(0.12, 1.3, 0.12), Models.fin(DARK))
	s.box(Vector3(0.0, 1.25, -3.1), Vector3(5.1, 0.1, 0.1), Models.fin(DARK))
	for k in 11:
		s.box(Vector3(-2.3 + 0.46 * k, 0.6, -3.1), Vector3(0.05, 1.2, 0.05), Models.fin(DARK))
	s.box(Vector3(-2.0, 0.3, -0.7), Vector3(0.6, 0.6, 0.6), Models.fin(Color("#b5573a")))
	s.box(Vector3(-2.0, 1.0, -0.7), Vector3(0.8, 0.9, 0.8), Models.fin(Color("#4f8a3c")))


## A post with a yellow box that says TAXI, and an arrow up on top.
static func _stop(s: Models.Shape) -> void:
	s.box(Vector3(0.0, 1.9, 0.0), Vector3(0.2, 3.8, 0.2), Models.fin(DARK))
	s.box(Vector3(0.0, 4.5, 0.0), Vector3(4.6, 1.9, 0.4), Models.fin(YELLOW, Models.LIT_SIGN))
	var x := 1.95  # seen from -z, x runs to the left
	for ch: String in ["T", "A", "X", "I"]:
		var rows: Array = TAXI[ch]
		for r in 5:
			for c in str(rows[r]).length():
				if str(rows[r])[c] == "#":
					s.box(Vector3(x - (c + 0.5) * 0.28, 5.06 - r * 0.28, -0.23), Vector3(0.28, 0.28, 0.08), Models.fin(DARK))
		x -= (str(rows[0]).length() + 1) * 0.3
	s.box(Vector3(0.0, 5.9, 0.0), Vector3(0.3, 1.0, 0.3), Models.fin(YELLOW, Models.LIT_SIGN))
	for z: float in [-1.0, 1.0]:
		s.tri(Vector3(-0.75, 6.2, 0.16 * z), Vector3(0.75, 6.2, 0.16 * z), Vector3(0.0, 7.1, 0.16 * z), Models.fin(YELLOW, Models.LIT_SIGN), Vector3(0.0, 0.0, z))


## A rolled kebab standing up in its foil: bread, meat, salad and sauce at the top.
static func _kebab(s: Models.Shape) -> void:
	s.box(Vector3(0.0, -0.75, 0.0), Vector3(0.42, 0.7, 0.42), Models.fin(Color("#dfe4e8")))
	s.box(Vector3(0.0, -0.2, 0.0), Vector3(0.5, 0.5, 0.5), Models.fin(Color("#e2b36b")))
	s.box(Vector3(-0.1, 0.1, 0.06), Vector3(0.3, 0.2, 0.34), Models.fin(Color("#8a4a28")))
	s.box(Vector3(0.14, 0.1, -0.06), Vector3(0.22, 0.22, 0.3), Models.fin(Color("#62b04a")))
	s.box(Vector3(0.02, 0.18, -0.12), Vector3(0.16, 0.14, 0.16), Models.fin(Color("#d8332e")))


# --- The cars of 2028 ----------------------------------------------------------------------------------------------

## A body from cross-sections, nose (-z) to tail. A section: [z, sill half-width, sill y, shoulder half-width, shoulder y,
## roof half-width, roof y]; `low`, `up` and `top` hold one finish for each stretch between two sections.
static func _loft(s: Models.Shape, cuts: Array, low: Array, up: Array, top: Array) -> void:
	var at := func(i: int, row: int, sx: float) -> Vector3:
		var c: Array = cuts[i]
		return Vector3(sx * float(c[1 + row * 2]), float(c[2 + row * 2]), float(c[0]))
	for i in cuts.size() - 1:
		for sx: float in [-1.0, 1.0]:
			s.quad_flat(at.call(i, 0, sx), at.call(i + 1, 0, sx), at.call(i + 1, 1, sx), at.call(i, 1, sx), low[i], Vector3(sx, 0, 0))
			s.quad_flat(at.call(i, 1, sx), at.call(i + 1, 1, sx), at.call(i + 1, 2, sx), at.call(i, 2, sx), up[i], Vector3(sx, 0.4, 0))
		s.quad_flat(at.call(i, 2, -1.0), at.call(i, 2, 1.0), at.call(i + 1, 2, 1.0), at.call(i + 1, 2, -1.0), top[i], Vector3.UP)
		s.quad_flat(at.call(i, 0, -1.0), at.call(i, 0, 1.0), at.call(i + 1, 0, 1.0), at.call(i + 1, 0, -1.0), Models.fin(DARK), Vector3.DOWN)
	for e: Array in [[0, Vector3(0, 0, -1), low[0]], [cuts.size() - 1, Vector3(0, 0, 1), Models.fin(DARK)]]:
		for row in 2:
			s.quad_flat(at.call(e[0], row, -1.0), at.call(e[0], row, 1.0), at.call(e[0], row + 1, 1.0), at.call(e[0], row + 1, -1.0), e[2], e[1])


## A jet of cold gas straight down from `at`: a pale cone that opens and ends.
static func _jet(s: Models.Shape, at: Vector3, r: float, length: float) -> void:
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var p := at + Vector3(cos(a) * r, -length * 0.45, sin(a) * r)
		var q := at + Vector3(cos(b) * r, -length * 0.45, sin(b) * r)
		var out := Vector3(cos((a + b) * 0.5), 0.0, sin((a + b) * 0.5))
		s.tri(at, p, q, Models.fin(Color("#eaf6ff"), Models.LIT_SIGN), out)
		s.tri(at + Vector3(0.0, -length, 0.0), p, q, Models.fin(Color("#bfe4ff"), Models.LIT_SIGN), out)


## The TESŁO that flies: after the car shown on 15 October 2026 (white, faceted, a gold-glazed canopy, slits for lamps, a
## light bar across the tail over four gas nozzles, a tall rear wing, ten thrusters), with no badge and no name.
static func _teslo_fly(s: Models.Shape) -> void:
	var w := Models.fin(Color("#f7f8f8"))
	var shade := Models.fin(Color("#dfe3e6"))
	var gold := Models.fin(Color("#e0a63a"))
	var dark := Models.fin(DARK)
	_loft(s, [[-2.45, 0.78, 0.26, 0.86, 0.40, 0.62, 0.44], [-1.2, 0.92, 0.22, 1.02, 0.68, 0.78, 0.80], [-0.15, 0.92, 0.22, 1.0, 0.80, 0.50, 1.18],
			[0.85, 0.94, 0.22, 1.04, 0.90, 0.50, 1.10], [2.2, 0.92, 0.42, 1.02, 0.94, 0.84, 1.0]],
			[shade, shade, shade, shade], [w, gold, gold, w], [w, gold, gold, dark])
	for sx: float in [-1.0, 1.0]:
		s.box(Vector3(sx * 0.93, 0.2, -0.1), Vector3(0.16, 0.12, 2.3), dark)                                    # the skirt
		s.box(Vector3(sx * 0.52, 0.47, -2.36), Vector3(0.5, 0.05, 0.16), Models.fin(Color.WHITE, Models.LIT_SIGN))  # a slit of a lamp
		s.tri(Vector3(sx * 1.03, 0.80, 0.5), Vector3(sx * 1.05, 0.42, 1.0), Vector3(sx * 1.05, 0.80, 1.05), dark, Vector3(sx, 0, 0))  # the air intake
		for z: float in [-1.52, 1.5]:
			s.wheel(Vector3(sx * 0.92, 0.38, z), 0.40, 0.28, 12, sx, dark, Models.fin(Color("#9aa3ab")))
			_jet(s, Vector3(sx * 0.86, 0.05, z), 0.3, 2.3)
		s.box(Vector3(sx * 0.62, 1.22, 2.02), Vector3(0.08, 0.5, 0.3), dark)
		s.box(Vector3(sx * 1.1, 1.5, 2.12), Vector3(0.06, 0.3, 0.66), dark)
	s.box(Vector3(0.0, 1.5, 2.12), Vector3(2.2, 0.07, 0.56), w)                                                  # the wing
	s.box(Vector3(0.0, 0.88, 2.23), Vector3(1.9, 0.07, 0.06), Models.fin(Color("#ff2f2f"), Models.LIT_SIGN))
	for x: float in [-0.6, -0.2, 0.2, 0.6]:
		s.box(Vector3(x, 0.64, 2.24), Vector3(0.28, 0.24, 0.12), Models.fin(Color("#8e979f")))
		s.box(Vector3(x, 0.64, 2.31), Vector3(0.18, 0.15, 0.03), Models.fin(GLOW, Models.LIT_SIGN))


## A car of today, an electric one as most will be in 2028 (F 2026-12-26: "they fly, but look like the present ones"):
## "sedan", "suv", "hatch", "taxi" (the sedan in yellow with its sign) or "van", on its wheels. With `jets` it flies on four
## small gas jets under them, as the TESŁO does; without, it stands in the street.
static func _today(s: Models.Shape, kind: String, jets: bool) -> void:
	var paint: Array = Models.fin(YELLOW) if kind == "taxi" else Models.fin(Color.WHITE, Models.PAINT)
	var glass := Models.fin(Color("#2c3a47"))
	var dark := Models.fin(DARK)
	var six := [paint, paint, paint, paint, paint, paint]
	# How long, high and wide it is beside the sedan, where the cabin begins and ends, and how far back its roof goes.
	var size := Vector3.ONE
	var cabin := [-1.0, -0.15, 0.75, 1.9]
	var roof := 1.44
	match kind:
		"suv":
			size = Vector3(1.02, 1.1, 1.0)
			cabin = [-1.15, -0.4, 1.35, 2.1]
			roof = 1.56
		"hatch":
			size = Vector3(0.95, 1.05, 0.86)
			cabin = [-1.3, -0.5, 1.35, 2.15]
			roof = 1.54
		"van":
			size = Vector3(1.06, 1.25, 1.12)
			cabin = [-2.0, -1.15, 2.1, 2.3]
			roof = 1.95
	var at := func(rows: Array) -> Array:
		return rows.map(func(c: Array) -> Array: return [c[0] * size.z, c[1] * size.x, c[2] * size.y, c[3] * size.x, c[4] * size.y, c[5] * size.x, c[6] * size.y])
	_loft(s, at.call([[-2.36, 0.70, 0.30, 0.80, 0.50, 0.64, 0.62], [-2.05, 0.84, 0.22, 0.92, 0.62, 0.74, 0.75], [-1.1, 0.90, 0.20, 0.95, 0.78, 0.80, 0.91],
			[0.0, 0.91, 0.20, 0.96, 0.82, 0.84, 0.95], [1.4, 0.91, 0.20, 0.96, 0.86, 0.82, 0.99], [2.05, 0.86, 0.26, 0.93, 0.84, 0.78, 1.01], [2.36, 0.74, 0.38, 0.84, 0.70, 0.70, 0.93]]),
			six, six, six)
	var side: Array = paint if kind == "van" else glass
	_loft(s, at.call([[cabin[0], 0.76, 0.88, 0.75, 0.90, 0.72, 0.92], [cabin[1], 0.82, 0.90, 0.67, roof - 0.12, 0.58, roof - 0.03],
			[cabin[2], 0.82, 0.93, 0.67, roof - 0.10, 0.58, roof], [cabin[3], 0.76, 0.97, 0.75, 1.0, 0.70, 1.02]]),
			[glass, side, glass], [paint, paint, paint], [glass, paint if kind in ["van", "taxi", "hatch"] else glass, glass if kind != "van" else paint])
	if kind == "van":   # the driver's side windows; the rest is sheet metal
		for sx: float in [-1.0, 1.0]:
			s.quad(Vector3(sx * 0.885, 1.2, -1.2), Vector3(sx * 0.885, 1.2, -0.3), Vector3(sx * 0.80, 1.95, -0.3), Vector3(sx * 0.80, 1.95, -1.1), glass, Vector3(sx, 0.2, 0))
	for sx: float in [-1.0, 1.0]:
		if kind != "van":  # the pillar between the doors
			s.quad(Vector3(sx * 0.835 * size.x, 0.92 * size.y, 0.18), Vector3(sx * 0.835 * size.x, 0.92 * size.y, 0.3), Vector3(sx * 0.69 * size.x, (roof - 0.11) * size.y, 0.3), Vector3(sx * 0.69 * size.x, (roof - 0.11) * size.y, 0.18), dark, Vector3(sx, 0.2, 0))
		s.box(Vector3(sx * 0.62 * size.x, 0.66 * size.y, -2.2 * size.z), Vector3(0.36, 0.07, 0.24), Models.fin(Color.WHITE, Models.LIT_SIGN))
		s.box(Vector3(sx * 0.92 * size.x, 0.98 * size.y, -0.82 * size.z), Vector3(0.22, 0.12, 0.12), dark)  # the mirror
		for z: float in [-1.45 * size.z, 1.42 * size.z]:
			s.wheel(Vector3(sx * 0.955 * size.x, 0.36, z), 0.43, 0.03, 12, sx, dark, dark)
			s.wheel(Vector3(sx * 0.86 * size.x, 0.34, z), 0.35, 0.28, 12, sx, dark, Models.fin(Color("#a9b0b6")))
			if jets:
				_jet(s, Vector3(sx * 0.80 * size.x, 0.02, z), 0.17, 1.1)
	s.box(Vector3(0.0, 0.82 * size.y, 2.31 * size.z), Vector3(1.5 * size.x, 0.06, 0.12), Models.fin(Color("#ff2f2f"), Models.LIT_SIGN))
	if kind == "taxi":
		s.box(Vector3(0.0, roof + 0.13, 0.3), Vector3(0.8, 0.26, 0.3), Models.fin(Color("#fff6c8"), Models.LIT_SIGN))
		for k in 8:
			for sx: float in [-1.0, 1.0]:
				s.box(Vector3(sx * 0.95, 0.60 + 0.11 * (k % 2), -0.9 + 0.24 * k), Vector3(0.05, 0.11, 0.24), dark)
