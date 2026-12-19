extends "res://scripts/padel3d/venue.gd"
## PALETY PADEL: an affectionate parody of the covered padel hall on the Błonia by the National
## Stadium. Fully enclosed: a gabled membrane roof glowing softly between dark steel ribs, rows of
## hanging lamps (the only near-white things up there), a dark wainscot and an LED gallery band
## round the walls, packed raked stands on all four sides, dark boards, benches and a wood floor.
## Interior 31 x 52 m (the real hall is 36 x 58 m outside, with its cladding and frames).
## Light: one steep shadow-casting key light that only touches the court and what stands beside it
## (render layer 1), plus one shadowless lamp over the court that reaches layers 1 and 2 only, so
## the court is bright and the stands fall darker. Stands, crowd and lower walls sit on layer 2;
## the roof, ribs, lamps and banners on layer 4, which only ambient light and their own glow reach.
## Draw cost: about 17 for dress() at quality 2.

const HX := 15.5
const HZ := 26.0
const EAVE := 8.4
const RIDGE := 13.8
const BAYS := 16
const FRAME := 3.25
const ROWS := 5
const TREAD := 0.95
const RISE0 := 0.3
const RISE := 0.45
const DECK := 2.55
const SIDE_D := 7.8
const SIDE_L := 14.8
const END_D := 19.4
const END_L := 11.0
const BOARD_X := 7.3
const BOARD_Z := 19.0
const BOARD_H := 0.95
const SHELL := 2
const ROOF := 4

const NAVY := Color("#16264a")
const RED := Color("#c9323a")
const AMBER := Color("#ffb85c")
const CREAM := Color("#f1e6c8")

const Crowd := preload("res://scripts/padel3d/crowd.gd")

var _rng := RandomNumberGenerator.new()


## F's decision: the court is blue. Tuned so the lit court averages near sRGB #2f7fa8.
func style() -> Dictionary:
	return {"turf": Color("#316890"), "sign_text": "PALETY PADEL", "accent": Color("#e9b04a")}


func make_environment() -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0c121b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b8aa9a")
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 4.0
	return env


func make_lights() -> void:
	# The hall's lamps seen as one soft key from above: only layer 1 (court, floor, benches).
	var key := DirectionalLight3D.new()
	key.light_color = Color("#fff3e2")
	key.light_energy = 1.0
	key.rotation_degrees = Vector3(-75.0, 18.0, 0.0)
	key.shadow_enabled = true
	key.shadow_blur = 2.4
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 40.0
	key.light_cull_mask = 1
	add_child(key)
	# One shadowless lamp over the court lights layers 1 and 2 weakly (the roof is left out).
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 8.0, 0.0)
	lamp.light_color = Color("#ffe9cf")
	lamp.light_energy = 1.3
	lamp.omni_range = 34.0
	lamp.omni_attenuation = 1.3
	lamp.shadow_enabled = false
	lamp.light_cull_mask = 1
	add_child(lamp)


func dress() -> void:
	_rng.seed = 20260617
	var shell := MeshKit.new()
	var top := MeshKit.new()
	_roof(top)
	_walls_shell(shell, top)
	_lamps(top)
	_ducts(top)
	var stands := _stand_list()
	for s: Dictionary in stands:
		_stand_geometry(shell, s)
	_corners(shell)
	_people(stands)
	_signs_and_banners(shell, top)
	_add_hall(shell.done(false, 0.85), SHELL)
	_add_hall(top.done(false, 0.85), ROOF)
	_floor()
	var near := MeshKit.new()
	_boards(near)
	_benches(near)
	_chair_and_cameras(near)
	_pallets(near)
	add_child(near.done(true, 0.7))
	_board_letters()


func _add_hall(n: MeshInstance3D, layer: int) -> void:
	n.layers = layer
	add_child(n)


# ---------------------------------------------------------------- helpers

## A quad that faces `toward`, whichever way its corners run.
func _q(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, toward: Vector3) -> void:
	var n := (d - a).cross(c - a)
	if n.dot(toward - a) < 0.0:
		k.quad(a, d, c, b, col)
	else:
		k.quad(a, b, c, d, col)


## A box-section beam from a to b, w wide across the `up` hint, h deep.
func _beam(k: MeshKit, a: Vector3, b: Vector3, w: float, h: float, col: Color) -> void:
	var d := b - a
	var len := d.length()
	var z := d / len
	var hint := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	var x := hint.cross(z).normalized()
	var y := z.cross(x)
	var saved := k.place
	k.place = saved * Transform3D(Basis(x, y, z), a)
	k.box(Vector3(-w * 0.5, -h * 0.5, 0.0), Vector3(w * 0.5, h * 0.5, len), col)
	k.place = saved


## The roof's height over a given x: a gable with a shallow arch to it.
func _roof_y(x: float) -> float:
	var t := clampf(absf(x) / HX, 0.0, 1.0)
	return EAVE + (RIDGE - EAVE) * ((1.0 - t) + 0.1 * sin(PI * (1.0 - t)))


func _frame_z(i: int) -> float:
	return -HZ + FRAME * i


func _mix(a: Color, b: Color, t: float) -> Color:
	return a.lerp(b, clampf(t, 0.0, 1.0))


## A glowing paint: rgb is the colour, glow how much of it shines by itself.
func _g(c: Color, glow: float) -> Color:
	return Color(c.r, c.g, c.b, glow)


# ---------------------------------------------------------------- shell

## Membrane in bays between dark steel ribs: warm cream low down, cooler and darker at the ridge.
func _roof(k: MeshKit) -> void:
	var low := Color("#a89a86")
	var high := Color("#3e4a66")
	var n := 8
	var cols := 6
	var inside := Vector3(0.0, 2.0, 0.0)
	var rib := Color("#1b222b")
	for bay in BAYS:
		var zb0 := _frame_z(bay) + 0.08
		var zb1 := _frame_z(bay + 1) - 0.08
		var jitter := _rng.randf_range(-0.04, 0.04)
		for j in n:
			var xa := -HX + 2.0 * HX * j / n
			var xb := -HX + 2.0 * HX * (j + 1) / n
			var t := 1.0 - absf((xa + xb) * 0.5) / HX
			var base := _mix(low, high, t * 1.1 + jitter)
			for c in cols:
				# Brighter in the middle of a bay, darker towards the ribs.
				var u := (c + 0.5) / cols
				var shade := lerpf(0.6, 1.0, sin(PI * u))
				var col := _g(Color(base.r * shade, base.g * shade, base.b * shade), lerpf(0.04, 0.02, t))
				var z0 := lerpf(zb0, zb1, float(c) / cols)
				var z1 := lerpf(zb0, zb1, float(c + 1) / cols)
				_q(k, Vector3(xa, _roof_y(xa), z0), Vector3(xb, _roof_y(xb), z0), Vector3(xb, _roof_y(xb), z1), Vector3(xa, _roof_y(xa), z1), col, inside)
	# The ribs: a dark gabled arch every 3.25 m, hanging a little under the membrane, with legs.
	for i in BAYS + 1:
		var z := _frame_z(i)
		for j in n:
			var xa := -HX + 2.0 * HX * j / n
			var xb := -HX + 2.0 * HX * (j + 1) / n
			_beam(k, Vector3(xa, _roof_y(xa) - 0.16, z), Vector3(xb, _roof_y(xb) - 0.16, z), 0.2, 0.4, rib)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * HX - 0.17, 0.0, z - 0.14), Vector3(s * HX + 0.17, EAVE - 0.1, z + 0.14), Color("#2a323c"))
	# Purlins along the hall under the membrane, and the ridge beam.
	for j: int in [1, 3, 5, 7]:
		var x := -HX + 2.0 * HX * j / n
		_beam(k, Vector3(x, _roof_y(x) - 0.1, -HZ), Vector3(x, _roof_y(x) - 0.1, HZ), 0.1, 0.1, Color("#242c36"))
	_beam(k, Vector3(0.0, RIDGE - 0.14, -HZ), Vector3(0.0, RIDGE - 0.14, HZ), 0.24, 0.24, rib)


## The wall above the LED band: vertical ribs about 0.5 m apart in two alternating tones, with a
## smooth amber uplight fading upwards (vertex colours, no hard edge). A negative top height
## means the gable: the top follows the roof.
func _ribbed(k: MeshKit, a: Vector3, b: Vector3, top_a: float, top_b: float) -> void:
	var inside := Vector3(0.0, 3.0, 0.0)
	var low := Color(150.0 / 255.0, 105.0 / 255.0, 60.0 / 255.0)
	var high := Color(60.0 / 255.0, 50.0 / 255.0, 45.0 / 255.0)
	var count := maxi(1, roundi(a.distance_to(b) / 0.5))
	var steps := 7
	for i in count:
		var t0 := float(i) / count
		var t1 := float(i + 1) / count
		var p0 := a.lerp(b, t0)
		var p1 := a.lerp(b, t1)
		var tone := 1.0 if i % 2 == 0 else 0.74
		for sg in steps:
			var f0 := float(sg) / steps
			var f1 := float(sg + 1) / steps
			var fm := (f0 + f1) * 0.5
			var e := fm * fm * (3.0 - 2.0 * fm)
			var c := low.lerp(high, e) * tone
			var col := Color(c.r, c.g, c.b, lerpf(0.2, 0.0, e))
			var y0 := lerpf(5.55, EAVE, f0)
			var y1 := lerpf(5.55, EAVE, f1)
			_q(k, Vector3(p0.x, y0, p0.z), Vector3(p1.x, y0, p1.z), Vector3(p1.x, y1, p1.z), Vector3(p0.x, y1, p0.z), col, inside)
		if top_a < 0.0:
			var c2 := high * tone
			_q(k, Vector3(p0.x, EAVE, p0.z), Vector3(p1.x, EAVE, p1.z), Vector3(p1.x, _roof_y(p1.x) - 0.02, p1.z), Vector3(p0.x, _roof_y(p0.x) - 0.02, p0.z), Color(c2.r, c2.g, c2.b, 0.0), inside)


## The four walls: a dark wainscot, the gallery band with its LED glow, warm amber uplight and
## membrane above it. The lower parts go in `k`, the upper ones in `up` (layer 4).
func _walls_shell(k: MeshKit, up: MeshKit) -> void:
	var wain := Color("#12171f")
	var wain_hi := Color("#1c232d")
	var band := Color("#080d17")
	var inside := Vector3(0.0, 3.0, 0.0)
	var n := 8
	# Long walls at x = +-HX, split into bays between the columns.
	for s: float in [-1.0, 1.0]:
		var x := s * HX
		for bay in BAYS:
			var z0 := _frame_z(bay) + 0.15
			var z1 := _frame_z(bay + 1) - 0.15
			_q(k, Vector3(x, 0.0, z0), Vector3(x, 0.0, z1), Vector3(x, 3.4, z1), Vector3(x, 3.4, z0), wain, inside)
			_q(k, Vector3(x, 3.4, z0), Vector3(x, 3.4, z1), Vector3(x, 3.55, z1), Vector3(x, 3.55, z0), wain_hi, inside)
			_q(k, Vector3(x, 3.55, z0), Vector3(x, 3.55, z1), Vector3(x, 4.3, z1), Vector3(x, 4.3, z0), wain, inside)
		_ribbed(up, Vector3(x, 0.0, -HZ), Vector3(x, 0.0, HZ), EAVE, EAVE)
		# The gallery band: a dark panel standing off the wall, glowing lines top and bottom.
		var d := -s
		k.box(Vector3(x + d * 0.08, 4.3, -HZ), Vector3(x + d * 0.24, 5.55, HZ), band)
		var glow := _g(AMBER, 0.9)
		k.box(Vector3(x + d * 0.24, 5.5, -HZ), Vector3(x + d * 0.27, 5.55, HZ), glow)
		k.box(Vector3(x + d * 0.24, 4.3, -HZ), Vector3(x + d * 0.27, 4.35, HZ), glow)
		# Rail in front of the deck.
		k.box(Vector3(x + d * 0.1, DECK + 1.0, -HZ), Vector3(x + d * 0.14, DECK + 1.06, HZ), Color("#2a323d"))
	# End walls at z = +-HZ, closed with the gable triangle above the eave.
	for s: float in [-1.0, 1.0]:
		var z := s * HZ
		for j in n:
			var xa := -HX + 2.0 * HX * j / n
			var xb := -HX + 2.0 * HX * (j + 1) / n
			var yb := _roof_y(xb)
			var ya := _roof_y(xa)
			var x0 := xa + 0.06
			var x1 := xb - 0.06
			_q(k, Vector3(x0, 0.0, z), Vector3(x1, 0.0, z), Vector3(x1, 3.4, z), Vector3(x0, 3.4, z), wain, inside)
			_q(k, Vector3(x0, 3.4, z), Vector3(x1, 3.4, z), Vector3(x1, 3.55, z), Vector3(x0, 3.55, z), wain_hi, inside)
			_q(k, Vector3(x0, 3.55, z), Vector3(x1, 3.55, z), Vector3(x1, 4.3, z), Vector3(x0, 4.3, z), wain, inside)
		_ribbed(up, Vector3(-HX, 0.0, z), Vector3(HX, 0.0, z), -1.0, -1.0)
		var d := -s
		k.box(Vector3(-HX, 4.3, z + d * 0.08), Vector3(HX, 5.55, z + d * 0.24), band)
		var glow := _g(AMBER, 0.9)
		k.box(Vector3(-HX, 5.5, z + d * 0.24), Vector3(HX, 5.55, z + d * 0.27), glow)
		k.box(Vector3(-HX, 4.3, z + d * 0.24), Vector3(HX, 4.35, z + d * 0.27), glow)
		k.box(Vector3(-HX, DECK + 1.0, z + d * 0.1), Vector3(HX, DECK + 1.06, z + d * 0.14), Color("#2a323d"))
		# End columns, one per 3 m, with the gable posts rising to the roof.
		var i := 0
		while i <= 10:
			var x := -HX + 3.1 * i
			up.box(Vector3(x - 0.12, 0.0, z + d * 0.28), Vector3(x + 0.12, _roof_y(x) - 0.05, z + d * 0.02), Color("#242c36"))
			i += 1
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * HX - 0.02, 0.0, -HZ), Vector3(s * HX - 0.16, 0.18, HZ), Color("#0b0e13"))


## Rows of linear lamps on thin cables, glowing: the only near-white things up there.
func _lamps(k: MeshKit) -> void:
	var housing := Color("#59626e")
	var lit := _g(Color("#fff8ec"), 0.95)
	for x: float in [-9.0, -3.0, 3.0, 9.0]:
		var ry := _roof_y(x)
		var y := ry - 1.6
		for bay in BAYS:
			var z := _frame_z(bay) + FRAME * 0.5
			k.box(Vector3(x - 0.1, y, z - 1.2), Vector3(x + 0.1, y + 0.1, z + 1.2), housing)
			k.box(Vector3(x - 0.07, y - 0.025, z - 1.14), Vector3(x + 0.07, y, z + 1.14), lit)
			for dz: float in [-0.9, 0.9]:
				k.tube(Vector3(x, y + 0.1, z + dz), Vector3(x, ry - 0.2, z + dz), 0.008, 0.008, 4, Color("#232a33"), false)


## Round ventilation ducts along the hall, banded and hung on rods.
func _ducts(k: MeshKit) -> void:
	for x: float in [-6.2, 6.2]:
		var ry := _roof_y(x)
		var y := ry - 1.25
		k.tube(Vector3(x, y, -HZ + 0.2), Vector3(x, y, HZ - 0.2), 0.42, 0.42, 10, Color("#6d7782"), true)
		for bay in BAYS + 1:
			var z := _frame_z(bay)
			if bay > 0 and bay < BAYS:
				k.tube(Vector3(x, y, z - 0.06), Vector3(x, y, z + 0.06), 0.45, 0.45, 10, Color("#434b55"), false)
			if bay % 2 == 0:
				k.tube(Vector3(x, y + 0.4, z), Vector3(x, ry - 0.2, z), 0.012, 0.012, 4, Color("#232a33"), false)
	for s: float in [-1.0, 1.0]:
		var z := s * (HZ - 1.4)
		var y := _roof_y(7.0) - 1.1
		k.tube(Vector3(-7.0, y, z), Vector3(7.0, y, z), 0.32, 0.32, 10, Color("#5c6570"), true)


# ---------------------------------------------------------------- stands

func _stand_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var defs: Array = [
		[Vector3(SIDE_D, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0), SIDE_L, HX - SIDE_D],
		[Vector3(-SIDE_D, 0.0, 0.0), Vector3(1.0, 0.0, 0.0), SIDE_L, HX - SIDE_D],
		[Vector3(0.0, 0.0, -END_D), Vector3(0.0, 0.0, 1.0), END_L, HZ - END_D],
		[Vector3(0.0, 0.0, END_D), Vector3(0.0, 0.0, -1.0), END_L, HZ - END_D],
	]
	for def: Array in defs:
		var z: Vector3 = def[1]
		var x := Vector3.UP.cross(z)
		out.append({"xf": Transform3D(Basis(x, Vector3.UP, z), def[0] as Vector3), "half": def[2], "depth": def[3]})
	return out


## Local frame of a stand: x along the rows, y up, z towards the court; row i sits at z = -i * TREAD.
func _stand_geometry(k: MeshKit, s: Dictionary) -> void:
	var half: float = s["half"]
	var depth: float = s["depth"]
	var saved := k.place
	k.place = saved * (s["xf"] as Transform3D)
	var conc := Color("#2e2b2c")
	var conc_top := Color("#3a3637")
	var seat := Color("#25222a")
	var back := Color("#2c2931")
	for i in ROWS:
		var h := RISE0 + RISE * i
		k.box(Vector3(-half, 0.0, -(i + 1) * TREAD), Vector3(half, h, -i * TREAD), conc, conc_top)
		var hip := i * TREAD + 0.62
		k.box(Vector3(-half + 0.04, h, -(hip + 0.22)), Vector3(half - 0.04, h + 0.4, -(hip - 0.22)), Color("#201e23"))
		k.box(Vector3(-half + 0.04, h + 0.4, -(hip + 0.24)), Vector3(half - 0.04, h + 0.47, -(hip - 0.24)), seat)
		k.box(Vector3(-half + 0.04, h + 0.47, -(hip + 0.3)), Vector3(half - 0.04, h + 0.95, -(hip + 0.24)), back)
	# The deck behind the last row, with a front riser lit by a thin strip.
	k.box(Vector3(-half, 0.0, -depth), Vector3(half, DECK, -ROWS * TREAD), conc, Color("#353233"))
	k.box(Vector3(-half, DECK - 0.04, -ROWS * TREAD), Vector3(half, DECK, -ROWS * TREAD + 0.02), _g(AMBER, 0.35))
	# Step nosings so the rake reads from afar.
	for i in ROWS:
		var h := RISE0 + RISE * i
		k.box(Vector3(-half, h - 0.03, -i * TREAD - 0.01), Vector3(half, h, -i * TREAD + 0.03), Color("#4a4647"))
	k.place = saved


## Dark podiums that fill the corners between the side and end stands, and the end wings.
func _corners(k: MeshKit) -> void:
	var conc := Color("#2a2829")
	var top := Color("#363334")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.box(Vector3(sx * SIDE_D, 0.0, sz * (SIDE_L + 0.05)), Vector3(sx * (HX - 0.2), 1.2, sz * END_D), conc, top)
			k.box(Vector3(sx * END_L, 0.0, sz * END_D), Vector3(sx * (HX - 0.2), DECK, sz * (HZ - 0.15)), conc, top)
			k.box(Vector3(sx * SIDE_D, 1.16, sz * (SIDE_L + 0.05)), Vector3(sx * (SIDE_D + 0.03), 1.2, sz * END_D), _g(AMBER, 0.35))


## All spectators, drawn by the shared Crowd kit: the front two rows with the full model, the rows
## behind with the cheap one, a few standing and cheering on the deck at the back.
func _people(stands: Array[Dictionary]) -> void:
	var f: float = [0.33, 0.66, 1.0][clampi(quality, 0, 2)]
	var p_front := 0.26 * f
	var p_back := 0.86 * f
	# One Crowd per band of rows: the nearest get the court's bounce light in full, the top rows 45%.
	var crowds: Array[Crowd] = []
	for g in 3:
		var k := [1.15, 0.95, 0.8][g] as float
		var c := Crowd.new()
		c.shadows = false
		c.hush = [0.0, 0.66, 0.78][g]
		var tops: Array[Color] = []
		for t: Color in ([Color("#2a3c6c"), Color("#4a6c98"), Color("#8a2a35"), Color("#d8cfb6"), Color("#929aa5"), Color("#38404f"), Color("#a24a3c"), Color("#4a6c98")] if g == 0
				else [Color("#2a3c6c"), Color("#4a6c98"), Color("#33507e"), Color("#929aa5"), Color("#38404f"), Color("#7a3440"), Color("#24345c"), Color("#4a6c98")]):
			tops.append(Color(t.r * k, t.g * k, t.b * k))
		c.tops = tops
		add_child(c)
		crowds.append(c)
	for s: Dictionary in stands:
		var xf: Transform3D = s["xf"]
		var half: float = s["half"]
		for row in ROWS + 1:
			var count := int(floor(2.0 * half / 0.62))
			var crowd: Crowd = crowds[0 if row < 2 else (1 if row < 4 else 2)]
			for j in count:
				var x := -half + 0.35 + j * 0.62 + _rng.randf_range(-0.05, 0.05)
				var edge := lerpf(1.0, 0.8, pow(absf(x) / half, 2.0))
				var watch := Vector3(_rng.randf_range(-4.0, 4.0), 1.3, _rng.randf_range(-3.0, 3.0))
				if row >= ROWS:
					if _rng.randf() < 0.025 * f * edge:
						crowd.stand(xf * Vector3(x, DECK, -(ROWS * TREAD + 0.5)), watch, _rng, true, true)
					continue
				var p := p_front if row < 2 else p_back
				if _rng.randf() > p * edge:
					continue
				var h := RISE0 + RISE * row
				if row >= 2 and _rng.randf() < 0.015:
					crowd.stand(xf * Vector3(x, h, -(row * TREAD + 0.4)), watch, _rng, true, true)
				else:
					crowd.seat(xf * Vector3(x, h + 0.47, -(row * TREAD + 0.62)), watch, _rng, row >= 2)
	for crowd in crowds:
		crowd.finish()
		for n in crowd.get_children():
			(n as GeometryInstance3D).layers = SHELL


# ---------------------------------------------------------------- signs and banners

## A sign with heavy slanted capitals, for the hanging scoreboard: text, a small line, metres.
func _heavy_sign(text: String, small: String, size: Vector2, back: Color, ink: Color) -> MeshInstance3D:
	var px := Vector2i(roundi(1024.0 * size.x / maxf(size.x, size.y)), roundi(1024.0 * size.y / maxf(size.x, size.y)))
	var v := SubViewport.new()
	v.size = px
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	var bg := ColorRect.new()
	bg.color = back
	bg.size = px
	v.add_child(bg)
	var font := FontVariation.new()
	font.base_font = sign_font()
	font.variation_embolden = heavy(900)
	font.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.2, 1.0), Vector2.ZERO)
	for part: Array in [[text, 0.62, 0.0, 0.7], [small, 0.15, 0.7, 0.3]]:
		var l := Label.new()
		l.text = part[0]
		l.add_theme_font_override("font", font)
		var fs := int(px.y * float(part[1]))
		fs = mini(fs, fitting(font, l.text, px.x * 0.8))
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", ink)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size = Vector2(px.x, px.y * float(part[3]))
		l.position.y = px.y * float(part[2])
		v.add_child(l)
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = v.get_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Anisotropic only with clamp: the anisotropic repeat sampler is past the A13's 16 (black court).
	m.texture_repeat = false
	m.roughness = 0.7
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func _signs_and_banners(k: MeshKit, up: MeshKit) -> void:
	# The scoreboard-style sign hanging at each end, one text board shared.
	var big := _heavy_sign("PALETY", "KORT 01 / BŁONIA", Vector2(7.2, 2.3), Color("#0c1630"), CREAM)
	_emissive(big, 0.8)
	var sy := 5.9
	for s: float in [-1.0, 1.0]:
		var z := s * (HZ - 1.5 * FRAME)
		var face := Vector3(0.0, 0.0, -s)
		var n := MeshInstance3D.new()
		n.mesh = big.mesh
		n.material_override = big.material_override
		n.layers = ROOF
		n.position = Vector3(0.0, sy, z)
		n.basis = Basis.looking_at(-face, Vector3.UP)
		add_child(n)
		var back := z + s * 0.06
		up.box(Vector3(-3.75, sy - 1.2, back - 0.04), Vector3(3.75, sy + 1.2, back + 0.04), Color("#070c18"))
		var glow := _g(AMBER, 0.85)
		var zf := z - s * 0.03
		var hw := 3.7
		var hh := 1.17
		up.box(Vector3(-hw, sy + hh - 0.07, zf - 0.02), Vector3(hw, sy + hh, zf + 0.02), glow)
		up.box(Vector3(-hw, sy - hh, zf - 0.02), Vector3(hw, sy - hh + 0.07, zf + 0.02), glow)
		up.box(Vector3(-hw, sy - hh, zf - 0.02), Vector3(-hw + 0.07, sy + hh, zf + 0.02), glow)
		up.box(Vector3(hw - 0.07, sy - hh, zf - 0.02), Vector3(hw, sy + hh, zf + 0.02), glow)
		for x: float in [-3.0, -1.0, 1.0, 3.0]:
			up.tube(Vector3(x, sy + hh, z), Vector3(x, _roof_y(x) - 0.2, z), 0.012, 0.012, 4, Color("#232a33"), false)
	big.free()
	# The gallery lettering: PALETY PADEL · BŁONIA · KORT 01 along every wall, 8 m a board.
	var strip := sign_board("PALETY PADEL · BŁONIA · KORT 01", Vector2(8.0, 0.8), Color("#080d17"), Color("#ffd391"), 800)
	_emissive(strip, 1.5)
	var forms: Array[Transform3D] = []
	var wall_gap := 0.285
	var m := int(floor(2.0 * HZ / 8.0))
	for s: float in [-1.0, 1.0]:
		for i in m:
			var z := -HZ + (2.0 * HZ / m) * (i + 0.5)
			forms.append(Transform3D(Basis.looking_at(Vector3(s, 0.0, 0.0), Vector3.UP), Vector3(s * (HX - wall_gap), 4.93, z)))
	var me := int(floor(2.0 * HX / 8.0))
	for s: float in [-1.0, 1.0]:
		for i in me:
			var x := -HX + (2.0 * HX / me) * (i + 0.5)
			forms.append(Transform3D(Basis.looking_at(Vector3(0.0, 0.0, s), Vector3.UP), Vector3(x, 4.93, s * (HZ - wall_gap))))
	_multi(strip, forms, SHELL)
	# Club banners above the LED band: navy top to bottom, amber edge, red racket, white PALETY.
	var word := sign_board("PALETY", Vector2(1.7, 0.66), Color("#101d3c"), Color("#f4f1e8"), 900)
	_emissive(word, 0.6)
	var wforms: Array[Transform3D] = []
	var spots: Array = []
	for bay in range(1, BAYS, 2):
		for s: float in [-1.0, 1.0]:
			spots.append([Vector3(s * (HX - 0.32), 0.0, _frame_z(bay)), Vector3(s, 0.0, 0.0)])
	for x: float in [-12.4, -7.8, 7.8, 12.4]:
		for s: float in [-1.0, 1.0]:
			spots.append([Vector3(x, 0.0, s * (HZ - 0.32)), Vector3(0.0, 0.0, s)])
	var navy := _g(Color("#12214a"), 0.1)
	var edge := _g(AMBER, 0.6)
	for sp: Array in spots:
		var at: Vector3 = sp[0]
		var out: Vector3 = sp[1]
		var basis := Basis.looking_at(out, Vector3.UP)
		var saved := up.place
		up.place = saved * Transform3D(basis, at)
		up.box(Vector3(-0.4, 5.72, -0.03), Vector3(0.4, 8.22, 0.0), navy)
		up.box(Vector3(-0.4, 5.72, -0.036), Vector3(-0.37, 8.22, -0.03), edge)
		up.box(Vector3(0.37, 5.72, -0.036), Vector3(0.4, 8.22, -0.03), edge)
		up.box(Vector3(-0.4, 5.72, -0.036), Vector3(0.4, 5.75, -0.03), edge)
		var ring := 14
		for i in ring:
			var a0 := TAU * i / ring
			var a1 := TAU * (i + 1) / ring
			var c := Vector3(0.0, 7.72, -0.04)
			var p0 := c + Vector3(cos(a0) * 0.22, sin(a0) * 0.26, 0.0)
			var p1 := c + Vector3(cos(a1) * 0.22, sin(a1) * 0.26, 0.0)
			var q0 := c + Vector3(cos(a0) * 0.15, sin(a0) * 0.19, 0.0)
			var q1 := c + Vector3(cos(a1) * 0.15, sin(a1) * 0.19, 0.0)
			up.quad(p0, q0, q1, p1, _g(RED, 0.25))
		up.box(Vector3(-0.035, 7.2, -0.045), Vector3(0.035, 7.48, -0.04), _g(RED, 0.25))
		up.place = saved
		wforms.append(Transform3D(basis * Basis(Vector3(0, 0, 1), PI * 0.5), at + Vector3(0.0, 6.42, 0.0) - out * 0.05))
		for dx: float in [-0.3, 0.3]:
			var side := Vector3(0.0, 0.0, 1.0) if absf(out.x) > 0.5 else Vector3(1.0, 0.0, 0.0)
			up.tube(at + side * dx + Vector3(0.0, 8.22, 0.0), at + side * dx + Vector3(0.0, EAVE + 0.1, 0.0), 0.01, 0.01, 4, Color("#232a33"), false)
	_multi(word, wforms, ROOF)


## A sign's material made to glow with its own picture.
func _emissive(n: MeshInstance3D, energy: float) -> void:
	var m := n.material_override as StandardMaterial3D
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = energy


## Copies of one sign at `forms`. The sign itself was only the pattern and is freed.
func _multi(sign: MeshInstance3D, forms: Array[Transform3D], layer: int) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sign.mesh
	mm.instance_count = forms.size()
	for i in forms.size():
		mm.set_instance_transform(i, forms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = sign.material_override
	node.layers = layer
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	sign.free()


# ---------------------------------------------------------------- floor, boards and furniture

## Dark wood planks round the court, with a darker underlay showing in the gaps.
func _floor() -> void:
	var k := MeshKit.new()
	var up := Vector3(0.0, 9.0, 0.0)
	var under := Color("#0d0b0a")
	_q(k, Vector3(-HX, -0.012, -HZ), Vector3(HX, -0.012, -HZ), Vector3(HX, -0.012, HZ), Vector3(-HX, -0.012, HZ), under, up)
	var wood := [Color("#4d3b2e"), Color("#46362b"), Color("#53402f"), Color("#3f3027"), Color("#5a4533")]
	var strips: Array = []
	var x := 5.0
	while x < HX - 0.01:
		var x1 := minf(x + 0.45, HX)
		strips.append([x, x1, false])
		strips.append([-x1, -x, false])
		x = x1
	var cx := -5.0
	while cx < 4.99:
		strips.append([cx, cx + 0.5, true])
		cx += 0.5
	for st: Array in strips:
		var ranges: Array = [[-HZ, HZ]]
		if st[2]:
			ranges = [[-HZ, -10.0], [10.0, HZ]]
		for r: Array in ranges:
			var z: float = r[0]
			z += _rng.randf_range(0.0, 1.8)
			var z0: float = r[0]
			while z0 < float(r[1]) - 0.01:
				var z1 := minf(z, float(r[1]))
				if z1 - z0 > 0.05:
					var col: Color = wood[_rng.randi() % wood.size()]
					_q(k, Vector3(st[0] + 0.006, 0.0, z0 + 0.006), Vector3(st[1] - 0.006, 0.0, z0 + 0.006), Vector3(st[1] - 0.006, 0.0, z1 - 0.006), Vector3(st[0] + 0.006, 0.0, z1 - 0.006), col, up)
				z0 = z1
				z += _rng.randf_range(1.8, 3.0)
	# A rubber apron round the court: a dark band with a warm edge line.
	var rubber := Color("#232a33")
	var e := 0.012
	_q(k, Vector3(-5.9, e, -11.2), Vector3(5.9, e, -11.2), Vector3(5.9, e, -10.0), Vector3(-5.9, e, -10.0), rubber, up)
	_q(k, Vector3(-5.9, e, 10.0), Vector3(5.9, e, 10.0), Vector3(5.9, e, 11.2), Vector3(-5.9, e, 11.2), rubber, up)
	_q(k, Vector3(-5.9, e, -10.0), Vector3(-5.0, e, -10.0), Vector3(-5.0, e, 10.0), Vector3(-5.9, e, 10.0), rubber, up)
	_q(k, Vector3(5.0, e, -10.0), Vector3(5.9, e, -10.0), Vector3(5.9, e, 10.0), Vector3(5.0, e, 10.0), rubber, up)
	var line := Color("#d9b46a")
	_q(k, Vector3(-5.92, e + 0.001, -11.22), Vector3(5.92, e + 0.001, -11.22), Vector3(5.92, e + 0.001, -11.16), Vector3(-5.92, e + 0.001, -11.16), line, up)
	_q(k, Vector3(-5.92, e + 0.001, 11.16), Vector3(5.92, e + 0.001, 11.16), Vector3(5.92, e + 0.001, 11.22), Vector3(-5.92, e + 0.001, 11.22), line, up)
	_q(k, Vector3(-5.92, e + 0.001, -11.22), Vector3(-5.86, e + 0.001, -11.22), Vector3(-5.86, e + 0.001, 11.22), Vector3(-5.92, e + 0.001, 11.22), line, up)
	_q(k, Vector3(5.86, e + 0.001, -11.22), Vector3(5.92, e + 0.001, -11.22), Vector3(5.92, e + 0.001, 11.22), Vector3(5.86, e + 0.001, 11.22), line, up)
	add_child(k.done(false, 0.55))


## The dark boards between court and stands, and the low rail above them.
func _boards(k: MeshKit) -> void:
	var body := Color("#0d1522")
	var top := Color("#222f46")
	for s: float in [-1.0, 1.0]:
		var x := s * BOARD_X
		k.box(Vector3(x, 0.0, -SIDE_L), Vector3(x + s * 0.2, BOARD_H, SIDE_L), body, top)
		var z := s * BOARD_Z
		k.box(Vector3(-END_L, 0.0, z), Vector3(END_L, BOARD_H, z + s * 0.2), body, top)
	for s: float in [-1.0, 1.0]:
		var x := s * (BOARD_X + 0.1)
		var z := -SIDE_L
		while z <= SIDE_L + 0.01:
			k.box(Vector3(x - 0.025, BOARD_H, z - 0.025), Vector3(x + 0.025, 1.5, z + 0.025), Color("#10151c"))
			z += 2.0
		for y: float in [1.2, 1.5]:
			k.box(Vector3(x - 0.02, y - 0.02, -SIDE_L), Vector3(x + 0.02, y + 0.02, SIDE_L), Color("#10151c"))


## The lettered panels on the boards: three parody sponsors, each one draw call. Dark panels,
## cream letters, so nothing pulls the eye from the court.
func _board_letters() -> void:
	var texts: Array = [
		["PALETY PADEL", Color("#101c34")],
		["KEBAB FM 87,3", Color("#661620")],
		["PIEROGI NARODOWE", Color("#0f3a2c")],
	]
	var groups: Array = [[], [], []]
	var idx := 0
	for s: float in [-1.0, 1.0]:
		var n := int(floor(2.0 * SIDE_L / 3.0))
		for i in n:
			var z := -SIDE_L + 3.0 * (i + 0.5) + (2.0 * SIDE_L - 3.0 * n) * 0.5
			groups[idx % 3].append(Transform3D(Basis.looking_at(Vector3(s, 0.0, 0.0), Vector3.UP), Vector3(s * (BOARD_X - 0.012), 0.5, z)))
			idx += 1
		var ne := int(floor(2.0 * END_L / 3.0))
		for i in ne:
			var x := -END_L + (2.0 * END_L - 3.0 * ne) * 0.5 + 3.0 * (i + 0.5)
			groups[idx % 3].append(Transform3D(Basis.looking_at(Vector3(0.0, 0.0, s), Vector3.UP), Vector3(x, 0.5, s * (BOARD_Z - 0.012))))
			idx += 1
	for g in 3:
		var t: Array = texts[g]
		var sb := sign_board(t[0] as String, Vector2(2.94, 0.78), t[1] as Color, CREAM, 900)
		var forms: Array[Transform3D] = []
		for f in groups[g]:
			forms.append(f as Transform3D)
		_multi(sb, forms, 1)


## Wooden benches along the court sides with bags, bottles and towels.
func _benches(k: MeshKit) -> void:
	var wood := Color("#c9a26b")
	var wood_dk := Color("#a07f4f")
	var frame := Color("#1a2029")
	var spots: Array = [[6.5, -3.6], [6.5, 3.8], [-6.5, -3.4], [-6.5, 3.6]]
	var colours := ["#c9323a", "#16264a", "#d9d6cc", "#2f7fa8", "#e9b04a"]
	var saved := k.place
	for sp: Array in spots:
		var sx: float = signf(sp[0])
		var z: float = sp[1]
		var zz := Vector3(-sx, 0.0, 0.0)
		var xx := Vector3.UP.cross(zz)
		k.place = saved * Transform3D(Basis(xx, Vector3.UP, zz), Vector3(sp[0] as float, 0.0, z))
		for lx: float in [-0.8, 0.8]:
			k.box(Vector3(lx - 0.03, 0.0, -0.22), Vector3(lx + 0.03, 0.44, 0.22), frame)
			k.box(Vector3(lx - 0.03, 0.44, -0.3), Vector3(lx + 0.03, 0.95, -0.26), frame)
		for sz: float in [-0.2, 0.0, 0.2]:
			k.box(Vector3(-0.95, 0.44, sz - 0.085), Vector3(0.95, 0.48, sz + 0.085), wood, wood_dk)
		for sy: float in [0.62, 0.78]:
			k.box(Vector3(-0.95, sy, -0.31), Vector3(0.95, sy + 0.1, -0.28), wood)
		if quality > 0:
			var bag := Color(colours[_rng.randi() % colours.size()] as String)
			k.box(Vector3(-0.6, 0.48, -0.15), Vector3(-0.2, 0.74, 0.12), bag)
			k.box(Vector3(-0.6, 0.74, -0.04), Vector3(-0.2, 0.78, 0.0), Color("#15181d"))
			var tw := Color(colours[_rng.randi() % colours.size()] as String)
			k.box(Vector3(0.2, 0.48, -0.1), Vector3(0.56, 0.5, 0.14), tw)
			k.box(Vector3(0.2, 0.5, -0.31), Vector3(0.56, 0.95, -0.29), tw)
			for bx: float in [0.7, 0.8]:
				k.tube(Vector3(bx, 0.48, 0.05), Vector3(bx, 0.7, 0.05), 0.033, 0.033, 6, Color("#9fd3e8"))
				k.tube(Vector3(bx, 0.7, 0.05), Vector3(bx, 0.76, 0.05), 0.016, 0.016, 6, Color("#d9322e"))
			k.tube(Vector3(-0.9, 0.0, 0.3), Vector3(-0.9, 0.22, 0.3), 0.032, 0.032, 6, Color("#9fd3e8"))
	k.place = saved


## A referee chair at the net on one side, and a camera on a tripod on a corner podium.
func _chair_and_cameras(k: MeshKit) -> void:
	var white := Color("#c9ccd3")
	var saved := k.place
	k.place = saved * Transform3D(Basis(Vector3.UP.cross(Vector3(-1, 0, 0)), Vector3.UP, Vector3(-1, 0, 0)), Vector3(6.5, 0.0, 0.3))
	for lx: float in [-0.3, 0.3]:
		for lz: float in [-0.25, 0.25]:
			k.tube(Vector3(lx, 0.0, lz), Vector3(lx * 0.8, 1.6, lz * 0.8), 0.03, 0.026, 6, Color("#1a2029"))
	k.box(Vector3(-0.32, 1.6, -0.27), Vector3(0.32, 1.66, 0.27), NAVY)
	k.box(Vector3(-0.32, 1.66, -0.3), Vector3(0.32, 2.2, -0.24), NAVY)
	k.box(Vector3(-0.4, 1.58, -0.3), Vector3(-0.32, 1.7, 0.27), white)
	k.box(Vector3(0.32, 1.58, -0.3), Vector3(0.4, 1.7, 0.27), white)
	k.box(Vector3(-0.3, 0.55, 0.25), Vector3(0.3, 0.6, 0.45), white)
	k.box(Vector3(-0.3, 1.0, 0.25), Vector3(0.3, 1.04, 0.45), white)
	k.box(Vector3(-0.12, 1.7, 0.0), Vector3(0.12, 1.72, 0.2), Color("#d9d6cc"))
	k.place = saved
	for sp: Array in [[8.8, 17.4], [-8.8, -17.4]]:
		var sx: float = signf(sp[0])
		var zz := Vector3(-sx * 0.6, 0.0, -signf(sp[1]) * 0.8).normalized()
		var xx := Vector3.UP.cross(zz)
		k.place = saved * Transform3D(Basis(xx, Vector3.UP, zz), Vector3(sp[0] as float, 1.2, sp[1] as float))
		for a: float in [0.0, 2.1, 4.2]:
			k.tube(Vector3(0.0, 1.25, 0.0), Vector3(sin(a) * 0.55, 0.0, cos(a) * 0.55), 0.022, 0.016, 5, Color("#1a2029"))
		k.box(Vector3(-0.08, 1.2, -0.08), Vector3(0.08, 1.3, 0.08), Color("#1a2029"))
		k.box(Vector3(-0.14, 1.3, -0.3), Vector3(0.14, 1.6, 0.2), Color("#20262f"))
		k.tube(Vector3(0.0, 1.45, 0.2), Vector3(0.0, 1.45, 0.52), 0.09, 0.07, 8, Color("#14181e"))
		k.tube(Vector3(0.0, 1.45, 0.52), Vector3(0.0, 1.45, 0.54), 0.05, 0.05, 8, Color("#5d8ecb"))
		k.box(Vector3(-0.02, 1.6, -0.3), Vector3(0.02, 1.64, -0.26), _g(Color("#ff3b30"), 1.0))
		k.box(Vector3(-0.16, 1.4, -0.5), Vector3(-0.1, 1.45, 0.0), Color("#20262f"))
	k.place = saved


## Pallets, the club's emblem: low stacks and a pallet bench at the two ends, below 1 m.
func _pallets(k: MeshKit) -> void:
	var wood := Color("#b58d56")
	var wood_dk := Color("#8f6c3e")
	var saved := k.place
	for sp: Array in [[-5.2, 14.2, 0.1], [5.6, 14.6, -0.2], [-4.6, -14.6, 0.15], [5.2, -14.2, -0.1], [0.0, 15.6, 0.0], [0.5, -15.8, 0.0]]:
		var sx: float = sp[0]
		var sz: float = sp[1]
		var lowest := 2 if absf(sx) < 1.0 else 3
		k.place = saved * Transform3D(Basis(Vector3.UP, sp[2] as float), Vector3(sx, 0.0, sz))
		for layer in lowest:
			var y := 0.145 * layer
			for lz: float in [-0.5, 0.0, 0.5]:
				k.box(Vector3(-0.6, y, lz - 0.05), Vector3(0.6, y + 0.1, lz + 0.05), wood_dk)
			for bz: float in [-0.5, -0.25, 0.0, 0.25, 0.5]:
				k.box(Vector3(-0.6, y + 0.1, bz - 0.055), Vector3(0.6, y + 0.145, bz + 0.055), wood, wood_dk)
		if absf(sx) > 1.0 and quality > 0:
			k.box(Vector3(-0.4, 0.145 * lowest, -0.3), Vector3(0.1, 0.145 * lowest + 0.1, 0.3), Color("#a82a32"))
			k.box(Vector3(0.25, 0.145 * lowest, -0.1), Vector3(0.5, 0.145 * lowest + 0.09, 0.2), Color("#16264a"))
	k.place = saved
