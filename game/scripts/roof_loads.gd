extends RefCounted
## Mirek's roof loads (upgrades.gd ROOFS; docs/plans/2026-12-22-mirek-shop.md step 4): the taxi sign, the
## Christmas tree, the giant kebab and the sofa a player buys for the roof, one worn at a time. They
## change no numbers; they are there to be seen from the driving camera above.
## `add` draws one onto a models.gd Shape in the car's own frame (the front is -Z), and models.gd
## `player_meshes` joins it to the body's one surface: no node, no material, no draw call of its own.
## Every load stays inside HALF_WIDTH (the detailed bodies' own width), clear of the GT wing.
## The shape is untyped: models.gd preloads this script, so it can't be named here.

const PixelFont := preload("res://scripts/pixel_font.gd")

## models.gd's part codes (check_garage.gd holds them equal).
const FIXED := 1.0
const LIT_SIGN := 6.0
const HERO := 8.0
## The paint's own light at night (HERO's UV.y), so a load is never darker than the road.
const GLOW := 0.35
const HALF_WIDTH := 0.9
## The most triangles a load may add to the body.
const MAX_TRIANGLES := 500
## The rack: the bars' half spacing along the car, half length, thickness, and how far the feet run down
## into the body (the roofs slope away under them).
const BAR_Z := 0.28
const BAR_X := 0.5
const BAR := 0.05
const FOOT_X := 0.42
const FOOT := 0.17

## Where a load goes on each body, detailed and simple alike: `y` the roof's top, `rack` the middle of the
## rack (the sign and the sofa stand on it), `long` the middle of what lies along the car, clear of the
## wing. `turn`: no roof (the Mjata), so the boot lid carries it and long things lie across it; `wing`: the
## same with the GT wing on, which then carries the load itself.
const AT := {
	"player": {"y": 1.44, "rack": 0.35, "long": -0.07},
	"player_tt": {"y": 1.34, "rack": 0.25, "long": 0.25},
	"player_bolonez": {"y": 1.43, "rack": 0.25, "long": -0.17},
	"player_paszat": {"y": 1.5, "rack": 0.55, "long": 0.55},
	"player_mjata": {"y": 0.87, "rack": 1.4, "long": 1.4, "turn": true, "wing": {"y": 1.17, "rack": 1.45, "long": 1.45, "foot": 0.34}},
	"player_kadilak": {"y": 1.46, "rack": 0.4, "long": 0.35},
	"player_gr86": {"y": 1.31, "rack": 0.35, "long": 0.3},
	"player_porsza": {"y": 1.31, "rack": 0.1, "long": 0.2},
	"player_bawarka": {"y": 1.34, "rack": 0.35, "long": 0.35},
	"player_mruczelago": {"y": 1.13, "rack": 0.15, "long": 0.2},
}
## The size of a long load lying across the boot lid.
const ACROSS := 0.84
## The kebab's girth (across, up) over its drawn size: giant on the roof, seen small from the driving
## camera. Less on a boot lid, where a wing or the seats stand close.
const GIRTH := Vector2(1.45, 1.15)
const GIRTH_ACROSS := Vector2(1.1, 1.15)


static func fits(kind: String) -> bool:
	return AT.has(kind)


## Draws load `id` (upgrades.gd ROOFS) onto shape `s` where body `kind` carries it.
static func add(s: RefCounted, id: String, kind: String, wing: bool) -> void:
	var at: Dictionary = AT[kind]
	var across := bool(at.get("turn", false))
	var foot := FOOT
	if wing and at.has("wing"):
		at = at["wing"]
		foot = float(at["foot"])
	var y := float(at["y"])
	var stand := Transform3D(Basis(), Vector3(0.0, y, float(at["rack"])))
	var lie := Transform3D(Basis(), Vector3(0.0, y + BAR, float(at["long"])))
	if across:
		lie.basis = Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * ACROSS)
	s.xform = stand
	if id == "roof_taxi":
		_taxi(s)
	else:
		_rack(s, foot)
		match id:
			"roof_tree":
				s.xform = lie
				_tree(s)
			"roof_kebab":
				# The driving camera is behind: on a roof the open end looks back at it.
				s.xform = lie if across else lie * Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.0, -0.1))
				var girth := GIRTH_ACROSS if across else GIRTH
				s.xform = s.xform * Transform3D(Basis.from_scale(Vector3(girth.x, girth.y, 1.0)), Vector3.ZERO)
				_kebab(s)
			"roof_sofa":
				s.xform = stand.translated(Vector3.UP * BAR) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
				_sofa(s)
	s.xform = Transform3D.IDENTITY


static func _plain(colour: String) -> Array:
	return [Color(colour), Vector2(FIXED, 0.0)]


static func _lit(colour: String) -> Array:
	return [Color(colour), Vector2(LIT_SIGN, 0.0)]


static func _soft(colour: String) -> Array:
	return [Color(colour), Vector2(HERO, GLOW)]


## Two bars across the roof on four feet.
static func _rack(s: RefCounted, foot: float) -> void:
	var steel := _plain("#8f949b")
	var rubber := _plain("#26272b")
	for z: float in [-BAR_Z, BAR_Z]:
		s.box(Vector3(0.0, BAR * 0.5, z), Vector3(BAR_X * 2.0, BAR, 0.07), steel)
		for sgn: float in [-1.0, 1.0]:
			s.box(Vector3(sgn * FOOT_X, -foot * 0.5 + BAR * 0.5, z), Vector3(0.09, foot + BAR, 0.11), rubber)


## A tube along Z through `rings` (z, radius, y of its middle), each with its finish; `flat` squashes it.
## The rings run from the inside of the front end, round the outside, to the back.
static func _tube(s: RefCounted, rings: Array[Vector3], finishes: Array, sides: int, flat := 1.0) -> void:
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		for k in sides:
			var t0 := TAU * (k + 0.5) / sides
			var t1 := TAU * (k + 1.5) / sides
			var u0 := Vector3(cos(t0), sin(t0) * flat, 0.0)
			var u1 := Vector3(cos(t1), sin(t1) * flat, 0.0)
			var pa := Vector3(0.0, a.z, a.x)
			var pb := Vector3(0.0, b.z, b.x)
			var out := (u0 + u1) * (b.x - a.x) + Vector3.BACK * 2.0 * (a.y - b.y)
			if a.y == 0.0:
				s.tri(pa, pb + u0 * b.y, pb + u1 * b.y, finishes[i], out)
			elif b.y == 0.0:
				s.tri(pa + u0 * a.y, pa + u1 * a.y, pb, finishes[i], out)
			else:
				s.quad(pa + u0 * a.y, pa + u1 * a.y, pb + u1 * b.y, pb + u0 * b.y, finishes[i], out)


## An eight-sided ball.
static func _ball(s: RefCounted, at: Vector3, r: float, f: Array) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				s.tri(at + Vector3(x * r, 0, 0), at + Vector3(0, y * r, 0), at + Vector3(0, 0, z * r), f, Vector3(x, y, z))


## The taxi sign's height: far too big for a real one, so the word reads from the driving camera.
const SIGN_TOP := 0.52


## The taxi sign on its magnet: TAXI on both faces, a checkered foot, lit at night.
static func _taxi(s: RefCounted) -> void:
	var yellow := _lit("#f3c72b")
	var ink := _plain("#1f1f22")
	s.box(Vector3(0.0, -0.01, 0.0), Vector3(0.9, 0.12, 0.34), ink)
	# A box leaning in towards the top: the profile runs along the car, closed by its two ends.
	var side := PackedVector2Array([Vector2(-0.24, 0.05), Vector2(-0.17, SIGN_TOP), Vector2(0.17, SIGN_TOP), Vector2(0.24, 0.05)])
	s.loft(side, PackedFloat32Array([0.76, 0.7, 0.7, 0.76]), [yellow, yellow, yellow, null], yellow)
	var cell := 0.057
	var word := "TAXI"
	var cols := PixelFont.width(word)
	for face: float in [-1.0, 1.0]:
		var start := 0
		for ch in word:
			var rows: Array = PixelFont.GLYPHS[ch]
			for row in rows.size():
				var bits := str(rows[row])
				# A run of pixels is one bar.
				var x := 0
				while x < bits.length():
					if bits[x] != "#":
						x += 1
						continue
					var x0 := x
					while x < bits.length() and bits[x] == "#":
						x += 1
					# Read from in front (-Z) the word runs towards -X, from behind towards +X.
					var left := (start + x0 - cols * 0.5) * cell * face
					var right := (start + x - cols * 0.5) * cell * face
					var top := SIGN_TOP - 0.055 - row * cell
					var low := top - cell
					var z := func(h: float) -> float: return face * (lerpf(0.24, 0.17, (h - 0.05) / (SIGN_TOP - 0.05)) + 0.006)
					s.quad(Vector3(left, low, z.call(low)), Vector3(right, low, z.call(low)), Vector3(right, top, z.call(top)),
							Vector3(left, top, z.call(top)), ink, Vector3(0, 0.2, face))
			start += PixelFont.char_width(ch) + PixelFont.GAP
	# The checkers on the roof side, for the camera above.
	for k in 8:
		for row in 2:
			if (k + row) % 2 == 0:
				var x0 := -0.68 + k * 0.17
				var z0 := -0.16 + row * 0.16
				var y := SIGN_TOP + 0.006
				s.quad(Vector3(x0, y, z0), Vector3(x0 + 0.17, y, z0), Vector3(x0 + 0.17, y, z0 + 0.16), Vector3(x0, y, z0 + 0.16), ink, Vector3.UP)


## A decorated Christmas tree on its side, the trunk to the front, the star over the back window.
static func _tree(s: RefCounted) -> void:
	# Lying on its branches: the tip comes down to the rack.
	s.xform = s.xform * Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0.0, 0.22, 0.0))
	var y := 0.0
	var bark := _soft("#6b4a2e")
	_tube(s, [Vector3(-1.0, 0.0, y), Vector3(-1.0, 0.065, y), Vector3(-0.7, 0.065, y)], [_soft("#c79a63"), bark], 7)
	var greens := [_soft("#1f6b3a"), _soft("#2b8347"), _soft("#1f6b3a"), _soft("#2b8347")]
	var under := _soft("#1a5c33")
	var tiers := [[-0.78, 0.5, -0.2], [-0.4, 0.41, 0.14], [-0.04, 0.32, 0.46], [0.3, 0.22, 0.84]]
	for i in tiers.size():
		var t: Array = tiers[i]
		var tip := 0.0 if i == tiers.size() - 1 else float(t[1]) * 0.38
		_tube(s, [Vector3(float(t[0]) + 0.08, 0.05, y), Vector3(t[0], t[1], y), Vector3(t[2], tip, y)], [under, greens[i]], 11, 0.76)
	# The baubles on each tier's rim, where the camera sees them.
	var colours := [_lit("#ff4a3a"), _lit("#ffc93a"), _lit("#4fb7ff"), _lit("#ff7ad0")]
	var n := 0
	for i in tiers.size():
		var t: Array = tiers[i]
		var r := float(t[1])
		var steps: int = [5, 4, 3, 2][i]
		for k in steps:
			var a := lerpf(0.35, PI - 0.35, (k + (0.5 if i % 2 == 0 else 0.3)) / steps)
			_ball(s, Vector3(cos(a) * r * 0.93, y + sin(a) * r * 0.76 * 0.97, float(t[0]) + 0.05), 0.08, colours[n % 4])
			n += 1
	# The star: flat, face up, five points.
	var gold := _lit("#ffd84a")
	var c := Vector3(0.0, y + 0.06, 0.82)
	for k in 5:
		var a := TAU * k / 5.0
		var p := func(t: float, r: float) -> Vector3: return c + Vector3(sin(t) * r, 0.0, cos(t) * r)
		s.quad(c + Vector3.UP * 0.04, p.call(a - PI / 5.0, 0.1), p.call(a, 0.24), p.call(a + PI / 5.0, 0.1), gold, Vector3.UP)


## A kebab two metres long in its foil, the open end raised.
static func _kebab(s: RefCounted) -> void:
	var first: int = s.pos.size()
	var bread := _soft("#e3b678")
	var toast := _soft("#c98f4e")
	var foil := [_soft("#c9ced4"), _soft("#aeb5bd")]
	var rise := func(z: float) -> float: return 0.33 - z * 0.1
	var ring := func(z: float, r: float) -> Vector3: return Vector3(z, r, rise.call(z))
	_tube(s, [ring.call(-0.62, 0.24), ring.call(-0.64, 0.34), ring.call(-0.56, 0.365), ring.call(-0.3, 0.355), ring.call(-0.24, 0.35), ring.call(0.24, 0.32)],
			[toast, bread, bread, toast, bread], 14)
	s.smooth_from(first)
	# The foil: a torn collar, then crumpled bands, twisted shut at the end.
	var bands: Array[Vector3] = [ring.call(0.16, 0.335), ring.call(0.12, 0.375), ring.call(0.32, 0.345), ring.call(0.37, 0.325), ring.call(0.52, 0.315),
			ring.call(0.62, 0.28), ring.call(0.7, 0.24), ring.call(0.8, 0.12), ring.call(0.95, 0.17), ring.call(0.93, 0.0)]
	_tube(s, bands, [foil[1], foil[0], foil[1], foil[0], foil[0], foil[0], foil[1], foil[0], foil[1]], 9)
	# What is in it, heaped out of the open end: meat, salad, red cabbage, tomato, sauce.
	var meat := [_soft("#8a4a26"), _soft("#a5602f")]
	var salad := _soft("#6fb23c")
	var cabbage := _soft("#8a3f8f")
	var tomato := _soft("#d8402c")
	var sauce := _soft("#f6f1e2")
	var y0: float = rise.call(-0.65)
	_tube(s, [Vector3(-0.92, 0.0, y0 + 0.05), Vector3(-0.86, 0.19, y0 + 0.04), Vector3(-0.62, 0.3, y0)], [meat[0], meat[1]], 9)
	for bit: Array in [[-0.17, 0.2, -0.74, 0.17, salad], [0.19, 0.18, -0.73, 0.17, salad], [0.02, 0.23, -0.8, 0.14, tomato],
			[-0.16, 0.06, -0.87, 0.14, cabbage], [0.17, 0.05, -0.88, 0.14, tomato], [0.01, 0.1, -0.95, 0.12, meat[1]], [0.02, 0.3, -0.66, 0.11, cabbage]]:
		_ball(s, Vector3(bit[0], y0 + float(bit[1]), bit[2]), bit[3], bit[4])
	for k in 2:
		s.box(Vector3(0.0, y0 + 0.36 - k * 0.09, -0.74 - k * 0.12), Vector3(0.34, 0.04, 0.05), sauce)


## A three-seat sofa, strapped down. `add` turns it to face back: the driving camera sees who sits there.
static func _sofa(s: RefCounted) -> void:
	var cloth := _soft("#1f6f68")
	var light := _soft("#58c2b4")
	var wood := _plain("#5a3d28")
	var strap := _soft("#efe6d2")
	for x: float in [-0.74, 0.74]:
		for z: float in [-0.3, 0.3]:
			s.box(Vector3(x, 0.03, z), Vector3(0.07, 0.08, 0.07), wood)
	s.box(Vector3(0.0, 0.15, 0.0), Vector3(1.7, 0.18, 0.76), cloth, true)
	s.box(Vector3(0.0, 0.42, 0.29), Vector3(1.66, 0.44, 0.18), cloth)
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 0.77, 0.4, -0.02), Vector3(0.17, 0.34, 0.76), cloth)
	for k in 3:
		var x := (k - 1) * 0.455
		s.box(Vector3(x, 0.295, -0.09), Vector3(0.435, 0.13, 0.57), light)
		s.box(Vector3(x, 0.52, 0.15), Vector3(0.425, 0.32, 0.14), light)
	# Two cushions, thrown in.
	s.box(Vector3(-0.5, 0.45, 0.0), Vector3(0.26, 0.24, 0.12), _soft("#e9b93a"))
	s.box(Vector3(0.5, 0.45, 0.0), Vector3(0.26, 0.24, 0.12), _soft("#e06a4a"))
	# The strap: down the front, over the seat, up and over the back.
	s.box(Vector3(0.0, 0.19, -0.385), Vector3(0.08, 0.35, 0.02), strap)
	s.box(Vector3(0.0, 0.365, -0.13), Vector3(0.08, 0.02, 0.52), strap)
	s.box(Vector3(0.0, 0.52, 0.07), Vector3(0.08, 0.34, 0.02), strap)
	s.box(Vector3(0.0, 0.69, 0.225), Vector3(0.08, 0.02, 0.33), strap)
	s.box(Vector3(0.0, 0.38, 0.385), Vector3(0.08, 0.62, 0.02), strap)
