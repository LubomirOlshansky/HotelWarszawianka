extends RefCounted
## The long-haul lorry's mesh (F, 2026-12-23), a shape of the BUS family (models.gd BUS_LORRY): a
## European cab-over tractor and a 13.6 m semi-trailer. One mesh holds three cabs (0 the tall sleeper
## with its wind deflector, 1 the low cab with a lamp bar and horns, 2 the older square cab with a sun
## visor and a row of roof lamps) and four trailers (0 curtain-sider, 1 fridge, 2 container on a
## skeleton, 3 tanker). A part that not every one has carries a tag, and lorry.gdshaderinc folds it away
## on the others. The origin is the hitch on the ground; the front is -z, and everything the shader's
## lorry_on_trailer() names turns with the trailer.

const Models := preload("res://scripts/models.gd")

const FRONT := 4.5
const REAR := 12.0
const HALF := 1.25
## The trailer's front, floor and roof.
const NOSE := -1.6
const FLOOR := 1.22
const TOP := 3.9
## Which cabs or trailers have a part: a bit for each.
const TALL := 1
const LOW := 2
const OLD := 4
const ANY_CAB := 7
const CURTAIN := 1
const FRIDGE := 2
const CONTAINER := 4
const TANKER := 8
const BOXES := 7
## The roles of a tag (lorry.gdshaderinc).
const PART := 0
const ACCENT := 1
const NAME := 2
const CAB_PART := 3
const CAB_PAINT := 4
const CAB_ACCENT := 5


static func _tag(role: int, who: int) -> float:
	return -float(40 + 16 * role + who)


static func build(s: Models.Shape, rich: bool) -> void:
	_tractor(s, rich)
	_trailer(s, rich)


static func _tractor(s: Models.Shape, rich: bool) -> void:
	var paint := Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_PAINT, ANY_CAB))
	var trim := Models.fin(Models.TRIM)
	var dark := Models.fin(Models.GRILLE)
	var glass := Models.fin(Models.GLASS)
	var steel := Models.fin(Color("#9da2a7"))
	var w := HALF - 0.02
	# The cab: upright, its nose leaning back a little from the bumper to the roof.
	var side := PackedVector2Array([Vector2(-4.44, 0.62), Vector2(-4.48, 1.8), Vector2(-4.26, 2.98), Vector2(-2.1, 2.98),
			Vector2(-2.1, 0.95)])
	var half := PackedFloat32Array([w, w, w - 0.05, w - 0.05, w])
	s.loft(side, half, [paint, paint, paint, paint, null], paint)
	var nose := s.edge_face(side, half, 0)
	var screen := s.edge_face(side, half, 1)
	s.pane(screen, 0.05, 0.95, 0.08, 0.84, glass)
	s.pane(nose, 0.17, 0.83, 0.34, 0.92, dark)
	if rich:
		for v: float in [0.45, 0.6, 0.75]:
			s.pane(nose, 0.2, 0.8, v, v + 0.035, steel, 0.02)
	s.pane(nose, 0.2, 0.8, 0.94, 1.0, Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_ACCENT, ANY_CAB)), 0.02)
	s.box(Vector3(0.0, 0.52, -4.36), Vector3(2.5, 0.4, 0.28), trim)
	for x: float in [-0.93, 0.93]:
		var lamp := [Vector3(x - 0.21, 0.8, -4.47), Vector3(x + 0.21, 0.8, -4.47), Vector3(x + 0.21, 1.02, -4.47),
				Vector3(x - 0.21, 1.02, -4.47), Vector3.FORWARD]
		s.pane(lamp, 0.0, 1.0, 0.0, 1.0, Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP, Models.ROAD_LAMP_FACE), 0.0, 0.12)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (w + 0.004), sgn, 1.86, 2.68, -4.12, -3.2, glass)
		s.side_rect(sgn * (w + 0.004), sgn, 0.95, 1.72, -3.12, -3.09, trim)
		s.side_rect(sgn * (w + 0.006), sgn, 1.62, 1.76, -4.4, -2.12, Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_ACCENT, TALL | OLD)))
		s.box(Vector3(sgn * (w + 0.16), 2.3, -4.2), Vector3(0.2, 0.62, 0.14), trim)
		# Behind the cab: a tank on each side, mudguards over the drive wheels.
		s.box(Vector3(sgn * 0.98, 0.68, -1.35), Vector3(0.5, 0.56, 1.5), steel)
		s.box(Vector3(sgn * 0.98, 1.01, 0.5), Vector3(0.52, 0.05, 1.1), trim)
	s.box(Vector3(0.0, 0.8, -0.45), Vector3(0.9, 0.26, 3.1), trim)
	# The tall sleeper's roof runs up to the trailer's; the low cab has a lamp bar and two horns;
	# the old one a visor and four lamps.
	var tall := Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_PAINT, TALL))
	var hood := PackedVector2Array([Vector2(-4.24, 2.98), Vector2(-3.95, 3.35), Vector2(-3.1, 3.8), Vector2(-2.12, 3.84),
			Vector2(-2.12, 2.98)])
	var hood_w := PackedFloat32Array([w - 0.06, w - 0.1, w - 0.16, w - 0.16, w - 0.06])
	s.loft(hood, hood_w, [tall, tall, tall, tall, null], tall)
	s.pane(s.edge_face(hood, hood_w, 1), 0.3, 0.7, 0.2, 0.75, Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_ACCENT, TALL)))
	var low := Models.fin(Models.TRIM, Models.FIXED, _tag(CAB_PART, LOW))
	s.box(Vector3(0.0, 3.08, -3.75), Vector3(1.9, 0.1, 0.26), low)
	for x: float in [-0.72, 0.72]:
		s.box(Vector3(x, 3.17, -3.75), Vector3(0.3, 0.14, 0.14), Models.fin(Color("#efe3bd"), Models.FIXED, _tag(CAB_PART, LOW)))
		s.box(Vector3(x * 0.5, 3.05, -2.9), Vector3(0.1, 0.1, 0.9), Models.fin(Color("#c3c7cb"), Models.FIXED, _tag(CAB_PART, LOW)))
	var old := Models.fin(Models.GRILLE, Models.FIXED, _tag(CAB_PART, OLD))
	s.box(Vector3(0.0, 2.86, -4.42), Vector3(2.3, 0.2, 0.26), old)
	s.box(Vector3(0.0, 3.14, -3.2), Vector3(2.2, 0.32, 1.6), Models.fin(Color.WHITE, Models.FIXED, _tag(CAB_PAINT, OLD)))
	for x: float in [-0.84, -0.28, 0.28, 0.84]:
		s.box(Vector3(x, 3.16, -4.06), Vector3(0.26, 0.2, 0.12), Models.fin(Color("#efe3bd"), Models.FIXED, _tag(CAB_PART, OLD)))
	_axle(s, -3.1, rich, true)
	_axle(s, 0.6, rich, false)


static func _trailer(s: Models.Shape, rich: bool) -> void:
	var trim := Models.fin(Models.TRIM)
	var body := Models.fin(Color.WHITE, Models.PAINT, _tag(PART, BOXES))
	var middle := (NOSE + REAR) * 0.5
	var length := REAR - NOSE
	# The frame, the landing legs, the side guards and the bumper bar with its lamps.
	s.box(Vector3(0.0, 1.14, middle), Vector3(2.46, 0.16, length), trim)
	s.box(Vector3(0.0, 0.92, 6.9), Vector3(1.0, 0.28, 10.0), trim)
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 0.8, 0.66, 2.0), Vector3(0.16, 0.8, 0.16), trim)
		s.box(Vector3(sgn * 1.18, 0.72, 4.05), Vector3(0.06, 0.42, 2.9), Models.fin(Color("#7d8288")))
		for z: float in ([2.2, 5.6, 10.8] if not rich else [0.6, 2.2, 3.9, 5.6, 9.9, 11.4]):
			s.side_rect(sgn * 1.236, sgn, 1.1, 1.18, z - 0.09, z + 0.09, Models.fin(Color("#e8a33a"), Models.LIT_SIGN))
	s.box(Vector3(0.0, 0.66, REAR - 0.1), Vector3(2.4, 0.24, 0.18), trim)
	for x: float in [-0.9, 0.9]:
		var tail := [Vector3(x - 0.24, 0.56, REAR + 0.005), Vector3(x + 0.24, 0.56, REAR + 0.005),
				Vector3(x + 0.24, 0.78, REAR + 0.005), Vector3(x - 0.24, 0.78, REAR + 0.005), Vector3.BACK]
		s.pane(tail, 0.0, 1.0, 0.0, 1.0, Models.fin(Models.TAIL, Models.TAIL_LAMP, Models.ROAD_LAMP_FACE), 0.0, 0.12)
	# The box the first three share.
	s.box(Vector3(0.0, (FLOOR + TOP) * 0.5, middle), Vector3(2.5, TOP - FLOOR, length), body)
	_curtain(s, rich)
	_fridge(s, rich)
	_container(s, rich)
	_tanker(s, rich)
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * (HALF + 0.022)
		s.side_rect(x, sgn, 2.72 - 0.88, 2.72 + 0.88, 0.08, 10.32, Models.fin(Color.WHITE, Models.FIXED, _tag(NAME, BOXES)))
	for z: float in [6.4, 7.7, 9.0]:
		_axle(s, z, rich, true)


## The curtain-sider: a pale tarpaulin roof on its bows, straps down the sides, a coloured hem.
static func _curtain(s: Models.Shape, rich: bool) -> void:
	var y := TOP + 0.014
	var roof := Models.fin(Color("#c3c5c2"), Models.FIXED, _tag(PART, CURTAIN))
	_roof(s, 1.12, NOSE + 0.35, REAR - 0.25, y, roof)
	var bow := Models.fin(Color("#a3a6a5"), Models.FIXED, _tag(PART, CURTAIN))
	var bows := 9 if rich else 3
	for k in bows:
		var z := lerpf(NOSE + 1.2, REAR - 1.1, k / float(bows - 1))
		_roof(s, 1.12, z - 0.05, z + 0.05, y + 0.012, bow)
	var strap := Models.fin(Color("#4a4d52"), Models.FIXED, _tag(PART, CURTAIN))
	var hem := Models.fin(Color.WHITE, Models.FIXED, _tag(ACCENT, CURTAIN))
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (HALF + 0.01), sgn, FLOOR, FLOOR + 0.26, NOSE + 0.05, REAR - 0.05, hem)
		var straps := 14 if rich else 0
		for k in straps:
			var z := lerpf(NOSE + 0.6, REAR - 0.5, k / float(straps - 1))
			s.side_rect(sgn * (HALF + 0.016), sgn, FLOOR + 0.02, FLOOR + 0.5, z - 0.035, z + 0.035, strap)
	_doors(s, CURTAIN)


## The fridge: a smooth white-roofed box with the cooling unit over the cab.
static func _fridge(s: Models.Shape, rich: bool) -> void:
	_roof(s, 1.2, NOSE + 0.05, REAR - 0.05, TOP + 0.014, Models.fin(Color("#dfe1df"), Models.FIXED, _tag(PART, FRIDGE)))
	var unit := Models.fin(Color("#cfd2d3"), Models.FIXED, _tag(PART, FRIDGE))
	s.box(Vector3(0.0, 3.18, NOSE - 0.15), Vector3(1.9, 1.3, 0.3), unit)
	var seam := Models.fin(Color("#b4b8ba"), Models.FIXED, _tag(PART, FRIDGE))
	for z: float in ([1.7, 4.4, 7.1, 9.8] if rich else [3.0, 8.0]):
		_roof(s, 1.2, z - 0.04, z + 0.04, TOP + 0.024, seam)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (HALF + 0.01), sgn, FLOOR + 0.1, FLOOR + 0.46, NOSE + 0.05, REAR - 0.05, Models.fin(Color.WHITE, Models.FIXED, _tag(ACCENT, FRIDGE)))
	_roof(s, 1.2, NOSE + 0.3, NOSE + 1.3, TOP + 0.03, Models.fin(Color.WHITE, Models.FIXED, _tag(ACCENT, FRIDGE)))
	_doors(s, FRIDGE)


## A container: ribs down the sides and across the roof, steel corners.
static func _container(s: Models.Shape, rich: bool) -> void:
	var rib := Models.fin(Color.WHITE, Models.FIXED, _tag(ACCENT, CONTAINER))
	var ribs := 20 if rich else 7
	for k in ribs:
		var z := lerpf(NOSE + 0.5, REAR - 0.5, k / float(ribs - 1))
		_roof(s, 1.14, z - 0.09, z + 0.09, TOP + 0.014, rib)
		for sgn: float in [-1.0, 1.0]:
			s.side_rect(sgn * (HALF + 0.01), sgn, FLOOR + 0.14, TOP - 0.14, z - 0.08, z + 0.08, rib)
	var steel := Models.fin(Color("#8b8f93"), Models.FIXED, _tag(PART, CONTAINER))
	for x: float in ([-1.16, 1.16] if rich else []):
		for z: float in [NOSE + 0.1, REAR - 0.1]:
			s.box(Vector3(x, TOP - 0.02, z), Vector3(0.24, 0.12, 0.24), steel)
	_doors(s, CONTAINER)


## The tanker: a polished barrel with coloured rings, a walkway and hatches along its back.
static func _tanker(s: Models.Shape, rich: bool) -> void:
	var skin := Models.fin(Color.WHITE, Models.PAINT, _tag(PART, TANKER))
	var ring := Models.fin(Color.WHITE, Models.FIXED, _tag(ACCENT, TANKER))
	var sides := 12 if rich else 8
	_barrel(s, NOSE + 0.1, REAR - 0.2, 1.17, sides, skin, true)
	for z: float in [0.0, 10.4]:
		_barrel(s, z - 0.16, z + 0.16, 1.185, sides, ring, false)
	var grey := Models.fin(Color("#6f757b"), Models.FIXED, _tag(PART, TANKER))
	s.box(Vector3(0.0, 3.6, 5.2), Vector3(0.7, 0.08, 10.6), grey)
	for z: float in ([1.6, 5.2, 8.8] if rich else []):
		s.box(Vector3(0.0, 3.7, z), Vector3(0.56, 0.16, 0.56), Models.fin(Color("#a9aeb2"), Models.FIXED, _tag(PART, TANKER)))
	for sgn: float in [-1.0, 1.0]:
		# A sign board that stands off the barrel, its edge showing.
		s.box(Vector3(sgn * 1.12, 2.4, 5.2), Vector3(0.14, 1.36, 6.1), grey)
		s.side_rect(sgn * 1.2, sgn, 2.4 - 0.62, 2.4 + 0.62, 2.21, 8.19, Models.fin(Color.WHITE, Models.FIXED, _tag(NAME, TANKER)))


## A flat strip across the roof, `half` m to each side.
static func _roof(s: Models.Shape, half: float, z0: float, z1: float, y: float, f: Array) -> void:
	s.quad(Vector3(-half, y, z0), Vector3(half, y, z0), Vector3(half, y, z1), Vector3(-half, y, z1), f, Vector3.UP)


## The two rear doors: the gap between them and their bars.
static func _doors(s: Models.Shape, who: int) -> void:
	var line := Models.fin(Color("#5b6066"), Models.FIXED, _tag(PART, who))
	for x: float in [-0.62, 0.0, 0.62]:
		var w := 0.03 if x == 0.0 else 0.022
		s.quad(Vector3(x - w, FLOOR + 0.05, REAR + 0.01), Vector3(x + w, FLOOR + 0.05, REAR + 0.01),
				Vector3(x + w, TOP - 0.06, REAR + 0.01), Vector3(x - w, TOP - 0.06, REAR + 0.01), line, Vector3.BACK)


## A lying cylinder of radius r about the tank's middle, from z0 to z1, with flat ends if `ends`.
static func _barrel(s: Models.Shape, z0: float, z1: float, r: float, sides: int, f: Array, ends: bool) -> void:
	var at := func(k: int, z: float) -> Vector3:
		var a := TAU * (k + 0.5) / sides
		return Vector3(sin(a) * r, 2.4 + cos(a) * r, z)
	for k in sides:
		var out: Vector3 = (at.call(k, 0.0) + at.call(k + 1, 0.0)) * 0.5 - Vector3(0.0, 2.4, 0.0)
		s.quad(at.call(k, z0), at.call(k + 1, z0), at.call(k + 1, z1), at.call(k, z1), f, out)
	if not ends:
		return
	for k in range(1, sides - 1):
		s.tri(at.call(0, z0), at.call(k, z0), at.call(k + 1, z0), f, Vector3.FORWARD)
		s.tri(at.call(0, z1), at.call(k, z1), at.call(k + 1, z1), f, Vector3.BACK)


## A pair of wheels at z; the drive axle's are wider (twins).
static func _axle(s: Models.Shape, z: float, rich: bool, single: bool) -> void:
	var sides := 8 if rich else 6
	var r := 0.5
	var wide := 0.32 if single else 0.56
	for sgn: float in [-1.0, 1.0]:
		s.wheel(Vector3(sgn * (HALF - 0.02 - wide * 0.5), r * cos(PI / sides), z), r, wide, sides, sgn,
				Models.fin(Models.TYRE), Models.fin(Models.HUB))
