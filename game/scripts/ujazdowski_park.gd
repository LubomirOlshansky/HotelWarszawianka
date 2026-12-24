extends "res://scripts/place.gd"
## Round Zamek Ujazdowski: the concrete arch under the footbridge over Trasa Łazienkowska and the
## castle's small things (the café's umbrellas by the south wall, the forecourt's long white bench, bike
## racks and round stones, visitors).
##
## The footbridge (street photos of 2024-2026): a thin deck resting on one low arch. At each bank the
## arch splits into two tapering legs that land wide apart on the grass slope, clear of the road; a
## short slanted strut stands between each pair and the deck. The map draws the deck and its railing
## (map_builder.gd `_build_bridge_structures`); everything here hangs from `map.deck_height`, so the arch
## follows the deck when the map moves it. The legs' lower halves are solid.

const Props := preload("res://scripts/props.gd")

const CONCRETE := Color("#bcb4a4")
const CONCRETE_SHADE := Color("#a59d8e")
const UMBRELLA := Color("#efeade")
const BENCH_WHITE := Color("#e8e4da")

## The deck's two ends (the map's path) and its half width there.
const DECK_A := Vector2(368.9, 1472.3)
const DECK_B := Vector2(394.7, 1536.0)
## The slab the map draws under the deck, with the 8 cm it lies under the walkway.
const SLAB := 1.38
## Where the legs land (metres along the deck) and where the arch reaches the slab.
const FEET := [19.0, 50.5]
const CROWN := [33.0, 36.5]
## Half the distance between a pair of feet.
const SPREAD := 4.2
const STEPS := 7

## The terrace's four flower beds (3D view): middle x, z; a red star with yellow points and heart.
const BEDS := [[581.9, 1591.2], [603.2, 1592.1], [580.6, 1622.2], [601.9, 1623.6]]
const BED_TURN := 2.15
const BED_HALF := 2.75
const BED_RED := Color("#a63a34")
const BED_YELLOW := Color("#e2b93a")
const BED_PALE := Color("#e9dfc9")

## The terrace's paving (3D view): red and grey slabs strewn over its middle, in the frame of the map's
## paving (tools/ujazdowski_ground.py): u east, v south, turned 2.15 degrees.
const TERRACE := Vector2(591.6, 1607.0)
const SLAB_RED := Color("#a8715f")
const SLAB_GREY := Color("#aeb0ad")
const SLAB_UP := 0.12
## The Agrykola pitch's outline a metre inside the map's (3D view: white lines on green).
const PITCH := [Vector2(637.4, 1673.4), Vector2(669.4, 1674.1), Vector2(668.3, 1727.2), Vector2(636.4, 1727.2)]
const LINE_WHITE := Color("#dfe6df")
## The red court behind it: the map ends at z 1736, so the rest of the court is drawn here.
const COURT := [Vector2(679.3, 1736.0), Vector2(724.1, 1736.0), Vector2(727.0, 1760.0), Vector2(682.3, 1766.0)]
const COURT_RED := Color("#a84f42")
## The forecourt's paint (drone photo): the long edge line in two pieces, open at the gate's walk, the
## arrow at the car park's mouth, and the bay lines along the park's north side (middle x, z).
const EDGE_LINE := [[Vector2(413.9, 1629.0), Vector2(414.9, 1603.6)], [Vector2(415.1, 1599.0), Vector2(416.1, 1575.0),
		Vector2(417.4, 1571.6), Vector2(420.4, 1569.2), Vector2(426.0, 1567.6)]]
const ARROW := Vector2(432.6, 1561.6)
const BAY_FIRST := Vector2(454.1, 1549.0)
const BAY_STEP := Vector2(3.03, 0.52)
const BAYS := 9

## The café's umbrellas by the south-west corner and the visitors: x, z, yaw (degrees), colours.
const CAFE := [[435.6, 1631.4, 4.0], [439.2, 1631.8, -3.0], [442.8, 1632.2, 6.0]]
const PEOPLE := [
	[424.5, 1598.5, 80.0, "#3d6fa8", "#2c313c"], [425.6, 1599.4, -60.0, "#d9b13f", "#46505e"],
	[418.0, 1613.0, 20.0, "#b8483f", "#2a303c"], [437.4, 1629.4, 170.0, "#5b8a62", "#39404c"],
	[441.0, 1634.0, 10.0, "#e4dccb", "#4a3f38"],
]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "UjazdowskiParkSolids"
	body.set_meta(&"solid", &"prop")
	_arch(st, body)
	var bench := _xf(393.2, 1607.4, 91.5)
	Props._xbox(st, bench, Vector3(0.0, 0.24, 0.0), Vector3(14.0, 0.48, 0.7), BENCH_WHITE)
	_solid_box(body, bench * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0)), Vector3(14.0, 1.0, 0.7))
	for k in 7:
		_bike_rack(st, _xf(429.6, 1613.0 + k * 1.5, 62.0))
	for p: Array in PEOPLE:
		Props.add_person(st, _xf(p[0], p[1], p[2]), Color(p[3]), Color(p[4]))
	pour(st, true, "UjazdowskiPark")
	var flat := SurfaceTool.new()
	flat.begin(Mesh.PRIMITIVE_TRIANGLES)
	_slabs(flat)
	_pitch_lines(flat)
	_court(flat)
	_forecourt_paint(flat)
	pour_summer(flat, false, "UjazdowskiParkFlat")
	var summer := SurfaceTool.new()
	summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c: Array in CAFE:
		Props.add_cafe_set(summer, _xf(c[0], c[1], c[2]), UMBRELLA)
	for at: Array in BEDS:
		_bed(summer, _xf(at[0], at[1], -BED_TURN))
	pour_summer(summer, true, "UjazdowskiParkLato")
	part(body)


## A frame standing on the ground at (x, z), turned `deg` round +Y.
func _xf(x: float, z: float, deg: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(deg)), Vector3(x, map.ground_height(x, z), z))


## A steel hoop to lock a bike to.
func _bike_rack(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-0.4, 0.4]:
		Props._xbox(st, xf, Vector3(sx, 0.4, 0.0), Vector3(0.07, 0.8, 0.07), CONCRETE_SHADE)
	Props._xbox(st, xf, Vector3(0.0, 0.8, 0.0), Vector3(0.87, 0.07, 0.07), CONCRETE_SHADE)


## The strewn slabs: a loose grid, each one moved a little, none on a flower bed's lawn.
func _slabs(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9807
	var along := Vector2.RIGHT.rotated(deg_to_rad(BED_TURN))
	var down := along.orthogonal() * -1.0
	for i in 9:
		for j in 13:
			var u := -17.5 + i * 4.7 + rng.randf_range(-1.1, 1.1)
			var v := -22.0 + j * 3.7 + rng.randf_range(-0.8, 0.8)
			var red := rng.randf() < 0.55
			var half := Vector2(0.5, 0.5) if red else Vector2(1.0, 0.6)
			if absf(u) > 4.6 and absf(u) < 16.8 and (v < -9.5 or v > 10.0):
				continue
			_flat_quad(st, TERRACE + along * u + down * v, along * half.x, down * half.y, SLAB_RED if red else SLAB_GREY)


## The pitch: its outline, the halfway line and the centre circle.
func _pitch_lines(st: SurfaceTool) -> void:
	for k in 4:
		_line(st, PITCH[k], PITCH[(k + 1) % 4])
	_line(st, (PITCH[0] + PITCH[3]) * 0.5, (PITCH[1] + PITCH[2]) * 0.5)
	var centre: Vector2 = (PITCH[0] + PITCH[1] + PITCH[2] + PITCH[3]) * 0.25
	for k in 16:
		_line(st, centre + Vector2.from_angle(k * TAU / 16.0) * 6.0, centre + Vector2.from_angle((k + 1) * TAU / 16.0) * 6.0)


## The court past the map's edge, in tiles that follow the ground, with its lines.
func _court(st: SurfaceTool) -> void:
	for i in 9:
		for j in 5:
			var c: Array[Vector3] = []
			for q: Vector2 in [_court_at(i / 9.0, j / 5.0), _court_at((i + 1.0) / 9.0, j / 5.0),
					_court_at((i + 1.0) / 9.0, (j + 1.0) / 5.0), _court_at(i / 9.0, (j + 1.0) / 5.0)]:
				c.append(Vector3(q.x, map.ground_height(q.x, q.y) + SLAB_UP, q.y))
			Props.tri(st, c[0], c[1], c[2], Vector3.UP, COURT_RED)
			Props.tri(st, c[0], c[2], c[3], Vector3.UP, COURT_RED)
	for f: float in [0.06, 0.34, 0.62]:
		_line(st, _court_at(f, 0.0), _court_at(f, 0.95), 0.06)
	_line(st, _court_at(0.06, 0.45), _court_at(0.94, 0.45), 0.06)


func _court_at(f: float, g: float) -> Vector2:
	var near: Vector2 = COURT[0].lerp(COURT[1], f)
	var far: Vector2 = COURT[3].lerp(COURT[2], f)
	return near.lerp(far, g)


func _forecourt_paint(st: SurfaceTool) -> void:
	for piece: Array in EDGE_LINE:
		for k in piece.size() - 1:
			_line(st, piece[k], piece[k + 1])
	var across := BAY_STEP.normalized().orthogonal()
	for k in BAYS:
		var at := BAY_FIRST + BAY_STEP * k
		_line(st, at - across * 2.4, at + across * 2.4)
	var dir := Vector2(-0.8, 0.6)
	_line(st, ARROW - dir * 1.6, ARROW + dir * 0.6)
	for side: float in [-1.0, 1.0]:
		_line(st, ARROW + dir * 1.5, ARROW + dir * 0.4 + dir.orthogonal() * side * 0.7)


func _line(st: SurfaceTool, a: Vector2, b: Vector2, lift := 0.0) -> void:
	var dir := (b - a).normalized()
	var cuts := maxi(1, roundi(a.distance_to(b) / 9.0))
	for k in cuts:
		var p := a.lerp(b, k / float(cuts))
		var q := a.lerp(b, (k + 1.0) / cuts)
		_flat_quad(st, (p + q) * 0.5, (q - p) * 0.5, dir.orthogonal() * 0.13, LINE_WHITE, lift)


## A flat rectangle just over the ground: its middle and its two half sides.
func _flat_quad(st: SurfaceTool, at: Vector2, a: Vector2, b: Vector2, colour: Color, lift := 0.0) -> void:
	var c: Array[Vector3] = []
	for q: Vector2 in [at - a - b, at + a - b, at + a + b, at - a + b]:
		c.append(Vector3(q.x, map.ground_height(q.x, q.y) + SLAB_UP + lift, q.y))
	Props.tri(st, c[0], c[1], c[2], Vector3.UP, colour)
	Props.tri(st, c[0], c[2], c[3], Vector3.UP, colour)


## One bed's summer planting, low blocks of one colour each: four red arms to the corners, the pale
## ring between them and the yellow heart.
func _bed(st: SurfaceTool, xf: Transform3D) -> void:
	for k in 4:
		var turn := Basis(Vector3.UP, k * PI / 2.0)
		var arm := Transform3D(xf.basis * turn * Basis(Vector3.UP, PI / 4.0), xf.origin)
		Props._xbox(st, arm, Vector3(0.0, 0.1, -2.35), Vector3(1.4, 0.36, 1.9), BED_RED)
		Props._xbox(st, arm, Vector3(0.0, 0.1, -3.0), Vector3(0.7, 0.46, 0.7), BED_YELLOW)
		var side := Transform3D(xf.basis * turn, xf.origin)
		Props._xbox(st, side, Vector3(0.0, 0.1, -BED_HALF + 0.35), Vector3(2.6, 0.24, 0.5), BED_RED.lightened(0.12))
		Props._xbox(st, side, Vector3(0.0, 0.1, -1.6), Vector3(1.7, 0.3, 0.4), BED_PALE)
	Props._xbox(st, xf, Vector3(0.0, 0.1, 0.0), Vector3(1.9, 0.44, 1.9), BED_YELLOW)
	Props._xbox(st, Transform3D(xf.basis * Basis(Vector3.UP, PI / 4.0), xf.origin), Vector3(0.0, 0.1, 0.0),
			Vector3(1.9, 0.52, 1.9), BED_YELLOW.darkened(0.06))


## The arch: four legs, two at each bank, that lean in and meet under the middle of the deck, and the
## struts from the legs' shoulders to the deck.
func _arch(st: SurfaceTool, body: StaticBody3D) -> void:
	var dir := (DECK_B - DECK_A).normalized()
	var right := Vector2(-dir.y, dir.x)
	for bank in 2:
		for side: float in [-1.0, 1.0]:
			var was := Vector3.ZERO
			for k in STEPS + 1:
				var f := k / float(STEPS)
				var along: float = lerpf(FEET[bank], CROWN[bank], f)
				# wide apart at the foot, together under the deck from half way on
				var off := side * lerpf(0.55, SPREAD, pow(1.0 - f, 1.7))
				var p := DECK_A + dir * along + right * off
				# the pair meets under the deck: one leg lies a hand lower, so no two faces share a plane
				var top := _soffit(along) - 0.18 - (0.07 if side > 0.0 else 0.0) - 0.04 * bank
				var y := top
				if k < STEPS:
					var foot := DECK_A + dir * float(FEET[bank]) + right * side * SPREAD
					y = lerpf(top, map.terrain_height(foot.x, foot.y) - 0.35, pow(1.0 - f, 2.1))
				var at := Vector3(p.x, y, p.y)
				if k > 0:
					var thick := lerpf(0.85, 0.5, f)
					# each piece runs a hand past the last one, so that the outside of the bend stays closed
					var reach := (at - was).normalized() * 0.12
					Props.beam(st, was - reach, at + reach, lerpf(1.0, 1.25, f) + 0.03 * (k % 2), thick + 0.03 * (k % 2), CONCRETE if k % 2 else CONCRETE.darkened(0.02))
					if k <= 3:
						_solid_beam(body, was, at, 1.0, thick)
				was = at
				if k == 3:
					var up: float = along + (-3.2 if bank == 0 else 3.2)
					var head := DECK_A + dir * up + right * side * 0.7
					Props.beam(st, at, Vector3(head.x, _soffit(up) + 0.1, head.y), 0.5, 0.4, CONCRETE_SHADE)


## The underside of the deck's slab `along` metres from its first end.
func _soffit(along: float) -> float:
	var p := DECK_A.lerp(DECK_B, along / DECK_A.distance_to(DECK_B))
	return map.ground_height(p.x, p.y) - SLAB


func _solid_box(body: StaticBody3D, xf: Transform3D, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = xf
	body.add_child(shape)


func _solid_beam(body: StaticBody3D, a: Vector3, b: Vector3, w: float, t: float) -> void:
	var z := (b - a).normalized()
	var x := Vector3.UP.cross(z).normalized()
	_solid_box(body, Transform3D(Basis(x, z.cross(x), z), (a + b) * 0.5), Vector3(w, t, a.distance_to(b)))
