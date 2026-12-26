extends RefCounted
## Mirek's roof loads (upgrades.gd ROOFS; docs/plans/2026-12-22-mirek-shop.md step 4): the taxi sign, the
## Christmas tree, the giant kebab and the sofa a player buys for the roof, one worn at a time. They
## change no numbers; they are there to be seen from the driving camera above.
## `add` draws one onto a models.gd Shape in the car's own frame (the front is -Z), and models.gd
## `player_meshes` joins it to the body's one surface: no node, no material, no draw call of its own.
## The shape is untyped: models.gd preloads this script, so it can't be named here.

const PixelFont := preload("res://scripts/pixel_font.gd")

## models.gd's part codes (check_garage.gd holds them equal).
const FIXED := 1.0
const LIT_SIGN := 6.0
const HERO := 8.0
## The paint's own light at night (HERO's UV.y), so a load is never darker than the road.
const GLOW := 0.35
## A load may reach 1.15 m either side for its silhouette. The car's collision width stays the same.
const LOAD_HALF_WIDTH := 1.15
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
## The Mjata's simple wing blade stands higher, so these loads sit on longer rack feet.
const BOOT_WING_LIFT := 0.03
## The filling and upholstery colours the driving-camera check looks for.
const SALAD := "#69bd32"
const TOMATO := "#e44631"
const CABBAGE := "#953da8"
const MEAT := "#99542c"
const SAUCE := "#fff4df"
const KEBAB_FILL: Array[String] = [SALAD, TOMATO, CABBAGE, MEAT, SAUCE]
const SEAT := "#53cdbf"
const RED_CUSHION := "#eb4c35"
const YELLOW_CUSHION := "#ffca36"
const SOFA_CUSHIONS: Array[String] = [SEAT, RED_CUSHION, YELLOW_CUSHION]


static func fits(kind: String) -> bool:
	return AT.has(kind)


## Draws load `id` (upgrades.gd ROOFS) onto shape `s` where body `kind` carries it.
static func add(s: RefCounted, id: String, kind: String, wing: bool) -> void:
	var at: Dictionary = AT[kind]
	var across := bool(at.get("turn", false))
	var custom_rack := id == "roof_kebab" or id == "roof_sofa"
	var foot := FOOT
	var lift := 0.0
	if wing and at.has("wing"):
		at = at["wing"]
		foot = float(at["foot"])
		if custom_rack:
			lift = BOOT_WING_LIFT
	var y := float(at["y"]) + lift
	var stand := Transform3D(Basis(), Vector3(0.0, y, float(at["rack"])))
	var lie := Transform3D(Basis(), Vector3(0.0, y + BAR, float(at["long"])))
	if across:
		lie.basis = Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * ACROSS)
	s.xform = stand
	if id == "roof_taxi":
		_taxi(s)
	else:
		_rack(s, foot + lift, 0.018 if custom_rack else 0.0)
		match id:
			"roof_tree":
				s.xform = lie
				_tree(s)
			"roof_kebab":
				# Turn the open end back. On the Mjata, shorten the wrap and lay it across the boot.
				var yaw := PI + deg_to_rad(68.0 if across else 44.0)
				var scale := Vector3(0.80, 0.90, 0.88) if across else Vector3.ONE
				var z := float(at["long"]) if across else minf(float(at["rack"]), float(at["long"]) + 0.035)
				s.xform = Transform3D(Basis(Vector3.UP, yaw).scaled_local(scale), Vector3(0.0, y + BAR, z))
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


## Two bars across the roof on four feet. Inset the new loads' feet below the steel tops.
static func _rack(s: RefCounted, foot: float, inset: float) -> void:
	var steel := _plain("#8f949b")
	var rubber := _plain("#26272b")
	for z: float in [-BAR_Z, BAR_Z]:
		s.box(Vector3(0.0, BAR * 0.5, z), Vector3(BAR_X * 2.0, BAR, 0.07), steel)
		for sgn: float in [-1.0, 1.0]:
			s.box(Vector3(sgn * FOOT_X, -foot * 0.5 + (BAR - inset) * 0.5, z), Vector3(0.09, foot + BAR - inset, 0.11), rubber)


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


## An open flatbread cone with a thick lip and filling heaped out of its mouth and slit.
static func _kebab(s: RefCounted) -> void:
	var bread := _soft("#edb971")
	var crumb := _soft("#c99559")
	var lip := _soft("#f2ca8d")
	var foil := _soft("#e6ebf1")
	var fold := _soft("#b7c2cf")
	var flash := _soft("#f5f5f5")
	var salad := _soft(SALAD)
	var tomato := _soft(TOMATO)
	var cabbage := _soft(CABBAGE)
	var meat := _soft(MEAT)
	var sauce := _soft(SAUCE)
	var cone: Transform3D = s.xform
	# The cross section goes around the flat belly and leaves the top open.
	var profile := PackedVector2Array([Vector2(0.52, 1.0), Vector2(0.87, 0.83), Vector2(1.0, 0.58),
			Vector2(0.83, 0.24), Vector2(0.35, 0.0), Vector2(-0.32, 0.0), Vector2(-0.84, 0.21),
			Vector2(-1.0, 0.52), Vector2(-0.87, 0.79), Vector2(-0.57, 0.91)])
	var sides := profile.size()
	var tear := PackedFloat32Array([-0.11, 0.075, -0.06, 0.09, -0.10, 0.065, -0.045, 0.085, -0.13, 0.025])
	# Sections are (z, half width, bottom, top). The foil continues from the same torn edge.
	var sections: Array[Vector4] = [Vector4(-0.79, 0.51, -0.018, 0.62), Vector4(-0.24, 0.45, -0.018, 0.56),
			Vector4(0.35, 0.36, -0.018, 0.49), Vector4(0.66, 0.28, -0.016, 0.40),
			Vector4(0.95, 0.080, 0.14, 0.29), Vector4(1.10, 0.14, 0.13, 0.35)]
	var creases: Array[Array] = [
		[flash, foil, fold, foil, foil, flash, fold, foil, foil, flash],
		[foil, fold, foil, flash, foil, fold, foil, foil, flash, foil],
		[flash, foil, fold, foil, foil, foil, flash, foil, fold, foil],
	]
	var shell: Array[PackedVector3Array] = []
	var lining: Array[PackedVector3Array] = []
	for i in sections.size():
		var p := sections[i]
		var edge := PackedVector3Array()
		var inside := PackedVector3Array()
		for k in sides:
			var q := profile[k]
			var shift := q.x * 0.08
			if i == 2:
				shift = tear[k]
			elif i >= 3:
				shift = -tear[(k + 2) % sides] * (0.85 if i == 3 else 0.44)
			var x := q.x * p.y + (0.055 if i == 5 else 0.0)
			var y := lerpf(p.z, p.w, q.y)
			if i >= 3:
				y += q.x * (0.075 if i == 5 else 0.018) * q.y
			edge.append(Vector3(x, y, p.x + shift))
			if i <= 2:
				inside.append(Vector3(x * 0.89, lerpf(y, (p.z + p.w) * 0.5, 0.15), p.x + shift + 0.022))
		shell.append(edge)
		if i <= 2:
			lining.append(inside)
	for i in shell.size() - 1:
		var a := shell[i]
		var b := shell[i + 1]
		var faces := sides - 1 if i < 2 else sides
		for k in faces:
			var j := (k + 1) % sides
			var mid := (profile[k] + profile[j]) * 0.5
			var out := Vector3(mid.x, mid.y - 0.5, 0.0)
			var finish: Array = bread if i < 2 else creases[i - 2][k]
			s.quad(a[k], a[j], b[j], b[k], finish, out)
			if i < 2:
				var c := lining[i]
				var d := lining[i + 1]
				s.quad(c[k], c[j], d[j], d[k], crumb, -out)
		if i < 2:
			var c := lining[i]
			var d := lining[i + 1]
			s.quad(a[0], b[0], d[0], c[0], lip, Vector3(-1.0, 0.7, 0.0))
			s.quad(a[-1], b[-1], d[-1], c[-1], lip, Vector3(1.0, 0.7, 0.0))
	# The rounded return exposes the bread's thickness around the open mouth.
	var mouth := shell[0]
	var inside := lining[0]
	var roll := PackedVector3Array()
	for k in sides:
		roll.append((mouth[k] + inside[k]) * 0.5 + Vector3.FORWARD * 0.037)
	for k in sides - 1:
		s.quad(mouth[k], mouth[k + 1], roll[k + 1], roll[k], lip, Vector3.FORWARD)
		s.quad(roll[k], roll[k + 1], inside[k + 1], inside[k], lip, Vector3.FORWARD)
	for k in [0, sides - 1]:
		s.tri(mouth[k], roll[k], inside[k], lip, Vector3.LEFT if k == 0 else Vector3.RIGHT)
	var inner_end := lining[-1]
	s.quad(shell[2][0], shell[2][-1], inner_end[-1], inner_end[0], fold, Vector3.FORWARD)
	for k in sides:
		s.tri(inner_end[k], inner_end[(k + 1) % sides], Vector3(0.0, 0.23, 0.40), crumb, Vector3.FORWARD)
	var twist := shell[-1]
	for k in range(1, sides - 1):
		s.tri(twist[0], twist[k], twist[k + 1], fold, Vector3.BACK)

	# Jagged fans with raised midribs give the leaves curled silhouettes and two solid sides.
	var leaf := func(rim: PackedVector3Array, rib: Vector3, out: Vector3, thickness: float, finish: Array) -> void:
		var back := -out * thickness
		for k in rim.size():
			var a := rim[k]
			var b := rim[(k + 1) % rim.size()]
			s.tri(rib, a, b, finish, out)
			s.tri(rib + back, a + back, b + back, finish, -out)
			s.quad(a, b, b + back, a + back, finish, (a + b) * 0.5 - rib)
	leaf.call(PackedVector3Array([Vector3(-0.33, 0.29, -0.54), Vector3(-0.40, 0.51, -0.86),
			Vector3(-0.43, 0.77, -1.065), Vector3(-0.29, 0.73, -1.10), Vector3(-0.22, 0.925, -1.18),
			Vector3(-0.08, 0.78, -1.17), Vector3(0.105, 0.87, -1.10), Vector3(0.14, 0.71, -1.20),
			Vector3(0.33, 0.61, -1.035), Vector3(0.23, 0.32, -0.67)]),
			Vector3(-0.04, 0.597, -1.07), Vector3(0.10, 0.20, -0.98), 0.046, salad)
	leaf.call(PackedVector3Array([Vector3(-0.08, 0.26, 0.19), Vector3(-0.33, 0.41, 0.11),
			Vector3(-0.37, 0.69, 0.02), Vector3(-0.25, 0.64, -0.16), Vector3(-0.35, 0.76, -0.34),
			Vector3(-0.43, 0.64, -0.66), Vector3(-0.25, 0.52, -0.73), Vector3(0.14, 0.40, -0.45)]),
			Vector3(-0.11, 0.597, -0.32), Vector3(0.0, 0.99, -0.15), 0.041, salad)
	leaf.call(PackedVector3Array([Vector3(0.03, 0.31, -0.78), Vector3(0.13, 0.24, -0.94),
			Vector3(0.29, 0.32, -1.07), Vector3(0.36, 0.49, -0.97), Vector3(0.21, 0.55, -1.025),
			Vector3(0.12, 0.47, -1.07), Vector3(0.02, 0.43, -0.92)]),
			Vector3(0.235, 0.367, -1.084), Vector3(0.25, 0.35, -0.90), 0.085, cabbage)

	var slab := PackedVector2Array([Vector2(-0.24, -0.075), Vector2(-0.26, 0.09), Vector2(-0.15, 0.145),
			Vector2(0.15, 0.12), Vector2(0.235, 0.015), Vector2(0.10, -0.12)])
	var widths := PackedFloat32Array([0.13, 0.175, 0.19, 0.155, 0.125, 0.16])
	var faces: Array[Array] = [meat, meat, meat, meat, meat, meat]
	s.xform = cone * Transform3D(Basis(Vector3.UP, -0.34) * Basis(Vector3.RIGHT, -0.16), Vector3(0.17, 0.43, -0.65))
	s.loft(slab, widths, faces, meat)
	s.xform = cone * Transform3D(Basis(Vector3.UP, 0.37) * Basis(Vector3.RIGHT, 0.31), Vector3(0.03, 0.48, -0.09))
	s.loft(slab, widths, faces, meat)
	s.xform = cone * Transform3D(Basis(Vector3.UP, -0.31) * Basis(Vector3.RIGHT, 0.82), Vector3(0.13, 0.61, -0.40))
	_tube(s, [Vector3(-0.042, 0.0, 0.0), Vector3(-0.034, 0.235, 0.0), Vector3(0.050, 0.219, 0.0),
			Vector3(0.056, 0.0, 0.0)], [tomato, tomato, tomato], 8)
	s.xform = cone

	# A thick sauce zigzag drapes over the tomato and the ridges of the leaves.
	var drizzle := PackedVector3Array([Vector3(-0.255, 0.623, -0.62), Vector3(0.14, 0.77, -0.57),
			Vector3(-0.17, 0.70, -0.37), Vector3(0.13, 0.69, -0.23), Vector3(0.16, 0.59, 0.02)])
	var beads: Array[PackedVector3Array] = []
	for i in drizzle.size():
		var along := (drizzle[mini(i + 1, drizzle.size() - 1)] - drizzle[maxi(i - 1, 0)]).normalized()
		var right := along.cross(Vector3.UP).normalized()
		var up := right.cross(along).normalized()
		var bead := PackedVector3Array()
		for k in 5:
			var angle := TAU * k / 5.0
			bead.append(drizzle[i] + (right * cos(angle) + up * sin(angle)) * (0.052 if i == 0 else 0.066))
		beads.append(bead)
	for i in beads.size() - 1:
		for k in 5:
			var j := (k + 1) % 5
			var out := (beads[i][k] + beads[i][j]) * 0.5 - drizzle[i]
			s.quad(beads[i][k], beads[i][j], beads[i + 1][j], beads[i + 1][k], sauce, out)
	for k in range(1, 4):
		s.tri(beads[0][0], beads[0][k], beads[0][k + 1], sauce, drizzle[0] - drizzle[1])
		s.tri(beads[-1][0], beads[-1][k], beads[-1][k + 1], sauce, drizzle[-1] - drizzle[-2])


## A two-seat sofa with tall, broad arms. The lighter cushions face the driving camera.
static func _sofa(s: RefCounted) -> void:
	var sofa: Transform3D = s.xform
	var base := _soft("#176867")
	var cloth := _soft("#218d89")
	var seat := _soft(SEAT)
	var wood := _soft("#5b4030")
	for x: float in [-FOOT_X, FOOT_X]:
		for z: float in [-BAR_Z, BAR_Z]:
			s.box(Vector3(x, 0.029, z), Vector3(0.09, 0.09, 0.10), wood, true)
	var plinth := PackedVector2Array([Vector2(-0.51, 0.105), Vector2(-0.50, 0.213), Vector2(-0.45, 0.258),
			Vector2(0.44, 0.245), Vector2(0.51, 0.19), Vector2(0.50, 0.075), Vector2(0.42, 0.055), Vector2(-0.44, 0.055)])
	s.loft(plinth, PackedFloat32Array([0.87, 0.88, 0.86, 0.87, 0.86, 0.86, 0.83, 0.84]),
			[base, base, base, base, base, base, base, base], base)
	# The seat upholstery continues up the lower back so it reads from behind the car.
	var back := PackedVector2Array([Vector2(0.19, 0.22), Vector2(0.209, 0.432), Vector2(0.24, 0.58),
			Vector2(0.28, 0.73), Vector2(0.32, 0.80),
			Vector2(0.47, 0.80), Vector2(0.51, 0.748), Vector2(0.524, 0.24)])
	s.loft(back, PackedFloat32Array([0.86, 0.869, 0.872, 0.875, 0.845, 0.845, 0.865, 0.865]),
			[cloth, seat, cloth, cloth, cloth, cloth, base, base], cloth)
	var arm := PackedVector2Array([Vector2(-0.54, 0.195), Vector2(-0.54, 0.52), Vector2(-0.49, 0.595),
			Vector2(0.30, 0.63), Vector2(0.44, 0.58), Vector2(0.445, 0.21)])
	var pad := PackedVector2Array([Vector2(-0.521, 0.158), Vector2(-0.529, 0.355), Vector2(-0.459, 0.419),
			Vector2(0.17, 0.446), Vector2(0.275, 0.400), Vector2(0.285, 0.243)])
	var pillow := PackedVector2Array([Vector2(-0.07, -0.13), Vector2(-0.12, -0.07), Vector2(-0.11, 0.09),
			Vector2(-0.05, 0.16), Vector2(0.07, 0.13), Vector2(0.10, -0.10)])
	for side: float in [-1.0, 1.0]:
		s.xform = sofa.translated_local(Vector3(side * 0.785, 0.0, 0.0))
		s.loft(arm, PackedFloat32Array([0.145, 0.155, 0.15, 0.143, 0.15, 0.147]), [cloth, cloth, cloth, cloth, cloth, base], cloth)
		s.xform = sofa.translated_local(Vector3(side * 0.285, 0.0, 0.0))
		s.loft(pad, PackedFloat32Array([0.275, 0.279, 0.278, 0.278, 0.279, 0.275]), [seat, seat, seat, seat, seat, seat], seat)
		var tilt := Basis(Vector3.BACK, side * 0.11) * Basis(Vector3.RIGHT, 0.39 + side * 0.07)
		s.xform = sofa * Transform3D(tilt, Vector3(side * 0.365, 0.551, 0.103))
		var accent := _soft(RED_CUSHION if side > 0.0 else YELLOW_CUSHION)
		s.loft(pillow, PackedFloat32Array([0.184, 0.221, 0.212, 0.184, 0.191, 0.183]),
				[accent, accent, accent, accent, accent, accent], accent)
	s.xform = sofa
	_sofa_strap(s)


## One continuous strap follows the seat and wraps under the plinth to hold the sofa down.
static func _sofa_strap(s: RefCounted) -> void:
	var strap := _soft("#f5e6c8")
	var path := PackedVector2Array([Vector2(-0.45, 0.033), Vector2(-0.54, 0.077), Vector2(-0.549, 0.362),
			Vector2(-0.465, 0.436), Vector2(0.15, 0.465), Vector2(0.194, 0.452), Vector2(0.222, 0.58), Vector2(0.263, 0.737),
			Vector2(0.308, 0.818), Vector2(0.477, 0.818), Vector2(0.528, 0.755), Vector2(0.543, 0.229),
			Vector2(0.524, 0.06), Vector2(0.42, 0.033)])
	var normals := PackedVector2Array()
	for i in path.size():
		var step := (path[(i + 1) % path.size()] - path[i]).normalized()
		normals.append(Vector2(-step.y, step.x))
	var inside := PackedVector2Array()
	for i in path.size():
		var out := (normals[i - 1] + normals[i]).normalized()
		inside.append(path[i] - out * (0.032 / out.dot(normals[i])))
	var point := func(x: float, p: Vector2) -> Vector3: return Vector3(x, p.y, p.x)
	for i in path.size():
		var j := (i + 1) % path.size()
		var out := Vector3(0.0, normals[i].y, normals[i].x)
		var a: Vector3 = point.call(-0.057, path[i])
		var b: Vector3 = point.call(0.057, path[i])
		var c: Vector3 = point.call(0.057, path[j])
		var d: Vector3 = point.call(-0.057, path[j])
		var e: Vector3 = point.call(-0.057, inside[i])
		var f: Vector3 = point.call(0.057, inside[i])
		var g: Vector3 = point.call(0.057, inside[j])
		var h: Vector3 = point.call(-0.057, inside[j])
		s.quad(a, b, c, d, strap, out)
		s.quad(e, f, g, h, strap, -out)
		s.quad(a, d, h, e, strap, Vector3.LEFT)
		s.quad(b, c, g, f, strap, Vector3.RIGHT)
