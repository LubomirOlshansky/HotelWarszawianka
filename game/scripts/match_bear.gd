extends "res://scripts/match_ultras.gd"
## The winter match of Stadion Leguminy's reel (still_reel.gd "match" with "bear" in it; F 2026-12-26: "for winter think
## of something else, look at the lore of football matches"). Videos only. The last game before Christmas: the pitch lies
## under snow and only its lines are cleared, the fans throw thousands of plush toys onto it, and the police helicopter
## brings a giant straw bear on a rope, as in the film "Miś". The rope snaps, the bear drops into the snow and sits
## there, and everyone round it falls over. match_ultras.gd draws the stands, the banner, the flares and the boar.
##
## The reel file's line: match_ultras.gd's, and "bear": the second the rope snaps.

const LegiaPitch := preload("res://scripts/legia_bowl.gd")

const TOYS := 1700
## The first and the last throw, against the second the rope snaps, and a toy's seconds in the air.
const THROW_FROM := -5.2
const THROW_TO := 3.4
const FLIGHT := 1.7
const TOY := 2.1
const TOY_INKS: Array[Color] = [Color("#b9763a"), Color("#e8a04c"), Color("#f08cae"), Color("#7a4a2c"), Color("#5aa7d8"), Color("#e2483c"), Color("#f3c93a"), Color("#8f6bc4"), Color("#4fae62")]
## Nobody and nothing lies this near the bear (m).
const CLEAR := 17.0

## Where the bear lands (the match's frame), how high it hangs when the rope snaps, its size against its mesh (10 m tall).
const LANDS := Vector2(2.0, -15.0)  # in the sun: the roof shades the pitch south of here
const HANGS := 23.0
const BEAR := 2.3
const FALL := 40.0  # m/s2: at real speed a bear this big would seem to float down
## Seconds it sits before it keels over onto its paw, and how far (radians).
const SITS := 1.5
const KEELS := 1.0
const ROPE := 13.0
## The helicopter's way in, from the bear's spot (x, z), and the seconds it takes.
const FROM := Vector2(-41.0, 57.0)
const FLY := 5.6
const HELI := 2.2
## Seconds it takes to turn away once the rope is gone.
const TURN_AWAY := 0.9
const BURST := 110
const STRAWS := 160

const HELPERS := 34
const BALLS := 22

const SNOW: Array[Color] = [Color("#f4f7fb"), Color("#e9eff7")]
const CLEARED := Color("#4c8a3a")
const STRAW: Array[Color] = [Color("#e3b85a"), Color("#d6a544"), Color("#eecb77"), Color("#c9953a")]

var _snow: MeshInstance3D
var _toys: MultiMesh
var _straw_bear: MeshInstance3D
var _heli_body: MeshInstance3D
var _rotor: MeshInstance3D
var _rope: MeshInstance3D
var _burst: MultiMesh
var _straws: MultiMesh
var _helpers: MultiMesh
var _thrown: MultiMesh


func setup(d: Dictionary, map: Node) -> void:
	super(d, map)
	name = "MatchBear"
	_flag.visible = false
	for mm in [_children, _papers]:
		mm.visible_instance_count = 0
	_snow = _sheet()
	_snow.mesh = _snowed_pitch()
	_toys = _many(TOYS, _toy())
	for i in TOYS:
		_toys.set_instance_custom_data(i, TOY_INKS[i * 7 % TOY_INKS.size()])
	_straw_bear = _sheet()
	_straw_bear.mesh = _bear_mesh()
	_heli_body = _sheet()
	_heli_body.mesh = mesh("heli")
	_rotor = _sheet()
	_rotor.mesh = mesh("rotor")
	_rope = _sheet()
	_rope.mesh = _boxes([[Vector3(0.0, 0.5, 0.0), Vector3(1.0, 1.0, 1.0), "#2b2a28"]])
	for n: MeshInstance3D in [_straw_bear, _heli_body, _rotor, _rope]:
		n.custom_aabb = AABB(Vector3(-60, -60, -60), Vector3(120, 120, 120))
	_burst = _smoke(BURST)
	_straws = _many(STRAWS, _boxes([[Vector3.ZERO, Vector3(0.22, 0.22, 2.2), "#f0c860"]]))
	_helpers = _many(HELPERS, StadiumMatch._fan_mesh())
	_thrown = _many(BALLS, _boxes([[Vector3.ZERO, Vector3.ONE * 0.9, "#ffffff"]]))


func pose(t: float) -> void:
	super(t)
	var since := t - float(spec["bear"])
	_pose_toys(since)
	_pose_bear(since, t)
	_pose_burst(since)
	_pose_straws(since)
	_pose_helpers(since, t)
	_pose_snowballs(t)
	if _boar == null:
		return
	# The boar has picked one of the toys.
	var boar := _boar.get_instance_transform(0)
	_toys.set_instance_transform(0, boar * Transform3D(Basis(Vector3.UP, 1.5).scaled(Vector3.ONE * 0.5), Vector3(0.0, 0.35, -1.2)))


## No giant flag this time, so nothing is ever under it.
func _pose_flag(_since: float, _t: float) -> void:
	pass


func _pose_papers(_since: float) -> void:
	pass


# --- the pitch ----------------------------------------------------------------------------------

## The snow over the grass, trodden in stripes, and the lines cleared to the green, as the ground staff do it.
static func _snowed_pitch() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(LegiaPitch.DRY, 0.0))
	var half: Vector2 = LegiaPitch.PITCH
	for b in 12:
		var z := -half.y + b * half.y / 6.0
		_patch(st, -37.2 if b == 0 else -half.x, 37.2 if b == 0 else half.x, z, z + half.y / 6.0, 0.1, SNOW[b % 2])
	_patch(st, -37.4, 37.4, -55.0, 55.0, 0.07, SNOW[1])
	var w := 0.55
	for s: float in [-1.0, 1.0]:
		_patch(st, s * half.x - w, s * half.x + w, -half.y - w, half.y + w, 0.14, CLEARED)
		_patch(st, -half.x, half.x, s * half.y - w, s * half.y + w, 0.14, CLEARED)
		for area: Vector2 in [Vector2(20.16, 16.5), Vector2(9.16, 5.5)]:
			var inner := s * (half.y - area.y)
			_patch(st, -area.x, area.x, inner - w, inner + w, 0.14, CLEARED)
			for x: float in [-area.x, area.x]:
				_patch(st, x - w, x + w, minf(inner, s * half.y), maxf(inner, s * half.y), 0.14, CLEARED)
	_patch(st, -half.x, half.x, -w, w, 0.14, CLEARED)
	for k in 28:
		var a := Vector2.from_angle(TAU * k / 28.0)
		var b := Vector2.from_angle(TAU * (k + 1) / 28.0)
		var c := a * (9.15 - w)
		var e := b * (9.15 - w)
		var f := b * (9.15 + w)
		var g := a * (9.15 + w)
		_quad(st, Vector3(c.x, 0.14, c.y), Vector3(e.x, 0.14, e.y), Vector3(f.x, 0.14, f.y), Vector3(g.x, 0.14, g.y), CLEARED)
	return st.commit()


static func _patch(st: SurfaceTool, x0: float, x1: float, z0: float, z1: float, y: float, ink: Color) -> void:
	_quad(st, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), ink)


# --- the toys -----------------------------------------------------------------------------------

## A plush bear, a metre tall, in the instance's colour with a light belly and muzzle.
static func _toy() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.3, 0.0), Vector3(0.5, 0.5, 0.42), ""], [Vector3(0.0, 0.74, 0.0), Vector3(0.52, 0.42, 0.44), ""],
			[Vector3(-0.22, 1.0, 0.0), Vector3(0.18, 0.18, 0.14), ""], [Vector3(0.22, 1.0, 0.0), Vector3(0.18, 0.18, 0.14), ""],
			[Vector3(-0.34, 0.4, -0.08), Vector3(0.2, 0.18, 0.34), ""], [Vector3(0.34, 0.4, -0.08), Vector3(0.2, 0.18, 0.34), ""],
			[Vector3(-0.17, 0.1, -0.3), Vector3(0.2, 0.2, 0.34), ""], [Vector3(0.17, 0.1, -0.3), Vector3(0.2, 0.2, 0.34), ""],
			[Vector3(0.0, 0.3, -0.22), Vector3(0.32, 0.32, 0.04), "#fbeed8"], [Vector3(0.0, 0.68, -0.25), Vector3(0.24, 0.17, 0.1), "#fbeed8"]])


## Where toy `i` is thrown from: over the heads of one of the four stands.
func _hand(i: int) -> Vector3:
	var u := _roll(i, 11.0)
	var d := (0.05 + 0.3 * _roll(i, 12.0)) if i % 5 in [1, 2, 3] else (0.15 + 0.8 * _roll(i, 12.0))
	match i % 5:
		0: return _on(true, u * (COLS + PAST), d)  # few from here: they would cover WARSZAWA
		1, 2, 3: return _on(false, 2.0 + 56.0 * u, d)
	var west := _on(true, u * (COLS + PAST), d)
	return Vector3(-west.x, west.y, west.z)


func _pose_toys(since: float) -> void:
	for i in TOYS:
		var u := (since - lerpf(THROW_FROM, THROW_TO, _roll(i, 13.0))) / FLIGHT
		if u <= 0.0:
			_toys.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
			continue
		var from := _hand(i)
		var to := Vector3(from.x * 0.92, 0.1, from.z * 0.92)
		if i % 5 in [1, 2, 3]:
			to = Vector3(from.x * 0.9 + 6.0 * _roll(i, 14.0) - 3.0, 0.1, lerpf(-50.0, -12.0, pow(_roll(i, 15.0), 0.8)))
		else:
			to = Vector3(signf(from.x) * lerpf(32.0, -4.0, pow(_roll(i, 15.0), 0.8)), 0.1, clampf(from.z, -50.0, 50.0))
		var off := Vector2(to.x, to.z) - LANDS
		if off.length() < CLEAR:
			off = off.normalized() * (CLEAR + 4.0 * _roll(i, 16.0))
			to = Vector3(LANDS.x + off.x, 0.1, LANDS.y + off.y)
		var spin := Vector3(7.0 + i % 5, i * 1.7, 5.0 + i % 3)
		var rest := Basis(Vector3.UP, i * 2.3) * Basis(Vector3.RIGHT, [0.0, -1.4, 1.4][i % 3])
		var turn := rest
		var at := to
		if u < 1.0:
			var high := 5.0 + 4.0 * _roll(i, 17.0) if i % 5 in [1, 2, 3] else 9.0 + 7.0 * _roll(i, 17.0)  # below the banner
			at = from.lerp(to, u) + Vector3.UP * high * 4.0 * u * (1.0 - u)
			turn = Basis.from_euler(spin * u)
		else:
			at.y += 0.35 if i % 3 > 0 else 0.0
			var shove := since - 0.02 * off.length()  # the bear's landing throws them all up once
			if shove > _snap() and shove < _snap() + 0.8 and u > 1.0:
				at.y += maxf(0.0, 9.0 * sin((shove - _snap()) / 0.8 * PI) * (1.0 - off.length() / 46.0))
		_toys.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * TOY), at))


# --- the bear -----------------------------------------------------------------------------------

## Seconds from the rope's snap to the bear in the snow.
static func _snap() -> float:
	return sqrt(2.0 * HANGS / FALL)


## An egg of flat faces, each in one of the straw's colours.
static func _egg(s: Models.Shape, at: Vector3, half: Vector3, inks: Array[Color]) -> void:
	const RINGS := 7
	const SIDES := 12
	var on := func(r: int, k: int) -> Vector3:
		var up := PI * r / RINGS
		var round_ := TAU * k / SIDES
		return at + Vector3(sin(up) * cos(round_), cos(up), sin(up) * sin(round_)) * half
	for r in RINGS:
		for k in SIDES:
			var a: Vector3 = on.call(r, k)
			var b: Vector3 = on.call(r, k + 1)
			var c: Vector3 = on.call(r + 1, k + 1)
			var e: Vector3 = on.call(r + 1, k)
			var ink := Models.fin(inks[(r * 5 + k * 3 + (r * k) % 3) % inks.size()])
			var out := ((a + b + c + e) * 0.25 - at) / (half * half)
			if r > 0:
				s.tri(a, b, c, ink, out.normalized())
			if r < RINGS - 1:
				s.tri(a, c, e, ink, out.normalized())


## Loose straw sticking out of an egg of the bear.
static func _tufts(s: Models.Shape, at: Vector3, half: Vector3, n: int) -> void:
	for i in n:
		var up := 1.0 - 2.0 * (i + 0.5) / n
		var way := Vector3(sqrt(1.0 - up * up), up, 0.0).rotated(Vector3.UP, i * 2.399963)
		var root := at + way * half * 0.97
		var out := (way / half).normalized()
		var side := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized() * 0.16
		var over := out.cross(side)
		var tip := root + out * (0.4 + 0.25 * _roll(i, 40.0)) + Vector3.DOWN * 0.18
		var ink := Models.fin(STRAW[i % STRAW.size()].darkened(0.12 * (i % 3)))
		s.tri(root - side, root + side, tip, ink, (out + over).normalized())
		s.tri(root - side, root + side, tip, ink, (out - over).normalized())


## The straw bear, 10 m tall, sitting with its arms open, facing -z: straw tied with rope, and the home fans' scarf.
static func _bear_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var pale: Array[Color] = [Color("#f6e0a6"), Color("#efd592")]
	var dark: Array[Color] = [Color("#2a1c14"), Color("#33231a")]
	_egg(s, Vector3(0.0, 3.0, 0.3), Vector3(2.9, 3.1, 2.4), STRAW)
	_tufts(s, Vector3(0.0, 3.0, 0.3), Vector3(2.9, 3.1, 2.4), 110)
	_egg(s, Vector3(0.0, 2.9, -1.0), Vector3(1.9, 2.1, 1.4), pale)
	_egg(s, Vector3(0.0, 7.3, 0.0), Vector3(2.4, 2.2, 2.1), STRAW)
	_tufts(s, Vector3(0.0, 7.3, 0.0), Vector3(2.4, 2.2, 2.1), 90)
	_egg(s, Vector3(0.0, 6.7, -1.75), Vector3(1.15, 0.9, 0.9), pale)
	_egg(s, Vector3(0.0, 7.15, -2.55), Vector3(0.5, 0.36, 0.32), dark)
	for side: float in [-1.0, 1.0]:
		_egg(s, Vector3(side * 1.95, 9.1, 0.1), Vector3(0.95, 0.95, 0.55), STRAW)
		_egg(s, Vector3(side * 1.95, 9.05, -0.3), Vector3(0.55, 0.55, 0.35), pale)
		_egg(s, Vector3(side * 0.95, 7.85, -1.75), Vector3(0.34, 0.4, 0.3), dark)
		_egg(s, Vector3(side * 3.5, 4.6, -0.5), Vector3(1.9, 0.95, 1.0), STRAW)
		_tufts(s, Vector3(side * 3.5, 4.6, -0.5), Vector3(1.9, 0.95, 1.0), 40)
		_egg(s, Vector3(side * 5.0, 5.2, -0.8), Vector3(0.9, 0.9, 0.9), pale)
		_egg(s, Vector3(side * 1.9, 1.0, -2.6), Vector3(1.15, 1.1, 2.0), STRAW)
		_tufts(s, Vector3(side * 1.9, 1.0, -2.6), Vector3(1.15, 1.1, 2.0), 40)
		_egg(s, Vector3(side * 1.9, 1.15, -4.4), Vector3(1.0, 1.05, 0.45), pale)
	for band: float in [1.6, 3.9]:  # the ropes that hold the straw
		var wide := sqrt(1.0 - pow((band - 3.0) / 3.1, 2.0))
		for k in 28:
			var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 28.0)
			s.box(Vector3(0.0, band, 0.3) + way * Vector3(2.9, 0.0, 2.4) * wide * 1.02 + Vector3.FORWARD * 0.12, Vector3(0.62, 0.2, 0.62), Models.fin(Color("#7d5426")))
	var scarf: Array[Color] = [GREEN, WHITE, CHERRY, WHITE]
	for k in 24:  # round the neck, and one end down the front
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 24.0)
		s.box(Vector3(0.0, 5.45, 0.0) + way * Vector3(2.15, 0.0, 1.95), Vector3(0.72, 0.95, 0.72), Models.fin(scarf[k % 4]))
	for k in 6:
		s.box(Vector3(1.2 + 0.08 * k, 4.8 - 0.6 * k, -2.35 - 0.18 * minf(k, 2.0)), Vector3(1.05, 0.6, 0.3), Models.fin(scarf[k % 4]))
	return s.mesh()


## Second -FLY to 0: the helicopter comes over the main stand with the bear under it; then it lets go and leaves.
func _pose_bear(since: float, t: float) -> void:
	var u := clampf((since + FLY) / (FLY - 0.7), 0.0, 1.0)
	var near := 1.0 - pow(1.0 - u, 2.0)
	var over := LANDS + FROM * (1.0 - near)
	var hang := lerpf(33.0, HANGS, smoothstep(0.3, 1.0, u))  # over the roof's rim, then down into the bowl
	var tall := 10.0 * BEAR
	var swing := 0.24 * sin(since * 2.4)
	var away := maxf(since - 0.15, 0.0)
	var fly := Vector3(over.x - 9.0 * away * away, hang + tall + ROPE + 7.0 * away * minf(away, 1.5), over.y - 5.0 * away * away)
	var ahead := (-FROM).angle()
	ahead = lerp_angle(ahead, Vector2(-9.0, -5.0).angle(), smoothstep(0.0, TURN_AWAY, away))
	var nose := Basis.looking_at(Vector3(cos(ahead), 0.0, sin(ahead))) * Basis(Vector3.RIGHT, -0.14 * (1.0 - u) - 0.25 * minf(away, 1.0))
	_heli_body.transform = Transform3D(nose.scaled(Vector3.ONE * HELI), fly)
	_rotor.transform = Transform3D((nose * Basis(Vector3.UP, t * 37.0)).scaled(Vector3.ONE * HELI), fly + nose * Vector3(0.0, 3.4 * HELI, 0.0))
	# The bear looks into the camera; it lands a little askew and rocks.
	var eye := get_viewport().get_camera_3d()
	var look := Basis(Vector3.UP, 0.0)
	if eye:
		var back := transform.basis.inverse() * eye.global_transform.basis.z
		look = Basis.looking_at(Vector3(back.x, 0.0, back.z).normalized())
	var y := hang
	var lean := swing
	var squash := 1.0
	if since > 0.0:
		y = maxf(HANGS - 0.5 * FALL * since * since, 0.0)
		lean = lerpf(swing, -0.1, minf(since / _snap(), 1.0))
		var sat := since - _snap()
		if sat > 0.0:
			squash = 1.0 - 0.22 * exp(-sat * 4.0) * cos(sat * 13.0)
			lean = -0.1 + 0.09 * exp(-sat * 2.2) * sin(sat * 9.0)
	var hung := look * Basis(Vector3.BACK, lean)
	var foot := Vector3(over.x, y - 0.4 * BEAR * float(y <= 0.0), over.y)
	# Then it is tired: it keels over to its side round its foot, and lands on the paw.
	var gone := clampf((since - _snap() - SITS) / 0.9, 0.0, 1.0)
	if gone > 0.0:
		var tip := KEELS * (gone * gone if gone < 1.0 else 1.0 - 0.06 * exp(-5.0 * (since - _snap() - SITS - 0.9)) * absf(sin(9.0 * (since - _snap() - SITS - 0.9))))
		var edge := look * Vector3(3.0 * BEAR, 0.0, 0.0)
		var roll := Basis((look * Vector3.BACK).normalized(), -tip)
		foot += edge - roll * edge
		hung = roll * hung
	_straw_bear.transform = Transform3D(hung * Basis.from_scale(Vector3(BEAR * (2.0 - squash), BEAR * squash, BEAR * (2.0 - squash))), foot)
	# The rope: taut to the bear's head, then a loose end under the helicopter.
	var low := _straw_bear.transform * Vector3(0.0, 9.3, 0.0)
	if since > 0.0:
		var whip := smoothstep(0.0, 0.35, since)  # it springs up from where it parted
		low = fly - Vector3(sin(since * 9.0) * 1.6 * whip, lerpf(ROPE + 0.7 * BEAR, ROPE * 0.6, whip), 0.0)
	var pull := fly - low
	_rope.transform = Transform3D(Basis(Vector3(0.45, 0.0, 0.0), pull, Vector3(0.0, 0.0, 0.45)), low)


## Snow thrown up in a ring where the bear lands.
func _pose_burst(since: float) -> void:
	var sat := since - _snap()
	for k in BURST:
		var age := sat / (0.6 + 0.6 * _roll(k, 20.0))
		var size := 0.001
		var at := Vector3.ZERO
		if k >= BURST - 30:  # where the paw comes down
			age = (sat - SITS - 0.85) / (0.5 + 0.5 * _roll(k, 20.0))
			if age > 0.0 and age < 1.0:
				var side := _straw_bear.transform.basis.x.normalized() * Vector3(1.0, 0.0, 1.0)
				var puff := Vector2.from_angle(TAU * k / 30.0) * (2.0 + 9.0 * age)
				at = Vector3(LANDS.x, 1.0 + 4.0 * age, LANDS.y) + side.normalized() * 17.0 + Vector3(puff.x, 0.0, puff.y)
				size = 3.0 + 5.0 * age
		elif age > 0.0 and age < 1.0:
			var way := Vector2.from_angle(TAU * k / (BURST - 30) + 0.4 * _roll(k, 21.0))
			var far := 7.0 + (11.0 + 15.0 * _roll(k, 22.0)) * (1.0 - pow(1.0 - age, 2.0))
			at = Vector3(LANDS.x + way.x * far, 1.0 + 20.0 * _roll(k, 23.0) * 4.0 * age * (1.0 - age), LANDS.y + way.y * far)
			size = 5.0 + 8.0 * age
		_burst.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
		_burst.set_instance_color(k, Color(1.0, 1.0, 1.0, 0.95 * (1.0 - clampf(age, 0.0, 1.0))))


## Straw knocked out of the bear, in the air a while.
func _pose_straws(since: float) -> void:
	for i in STRAWS:
		var age := since - _snap()
		var way := Vector2.from_angle(i * 2.399963)
		var far := 5.0 + (6.0 + 20.0 * _roll(i, 41.0)) * (1.0 - exp(-2.0 * maxf(age, 0.0)))
		var y := 6.0 + (14.0 + 26.0 * _roll(i, 42.0)) * (1.0 - exp(-3.0 * maxf(age, 0.0))) - 9.0 * maxf(age, 0.0)
		var turn := Basis.from_euler(Vector3(i * 1.3 + age * (3.0 + i % 4), i * 2.1 + age * 2.0, 0.0)) if y > 0.2 else Basis(Vector3.UP, i * 2.1)
		var size := 1.0 if age > 0.0 else 0.001
		_straws.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * size), Vector3(LANDS.x + way.x * far, maxf(y, 0.2), LANDS.y + way.y * far)))


# --- people -------------------------------------------------------------------------------------

## The helpers wait round the spot with their arms up, wave the bear down, and tumble backwards when it lands.
func _pose_helpers(since: float, t: float) -> void:
	for i in HELPERS:
		var way := Vector2.from_angle(TAU * i / HELPERS)
		var hit := clampf((since - _snap()) / 0.7, 0.0, 1.0)
		var far := 14.5 + 5.0 * (1.0 - pow(1.0 - hit, 2.0))
		var spot := LANDS + way * far
		var hop := absf(sin(t * 5.0 + i * 0.9)) * 0.35 if hit <= 0.0 else 3.0 * sin(hit * PI)
		var turn := Basis(Vector3.UP, atan2(way.x, way.y)) * Basis(Vector3.RIGHT, 1.45 * smoothstep(0.0, 0.7, hit))
		_helpers.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * 1.7), Vector3(spot.x, hop + 0.35 * hit, spot.y)))
		_helpers.set_instance_custom_data(i, [Color("#ff7a1a"), Color("#e6ee3a")][i % 2])


## The two teams' line is a snowball fight: each ball flies from one half of the line to the other.
func _pose_snowballs(t: float) -> void:
	_thrown.visible_instance_count = BALLS if t - float(spec["rider"]) < _frights[18] else 0
	for k in BALLS:
		var u := fposmod(t / 1.1 + _roll(k, 30.0), 1.0)
		var side := -1.0 if k % 2 == 0 else 1.0
		var a := side * (3.0 + 17.0 * _roll(k, 31.0))
		var b := -side * (3.0 + 17.0 * _roll(k, 32.0))
		_put(_thrown, k, Vector3(lerpf(a, b, u), 1.6 + 7.0 * 4.0 * u * (1.0 - u), TEAM_Z), t * 5.0, WHITE, 1.3)
