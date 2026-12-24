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
	_solid_box(body, bench * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.24, 0.0)), Vector3(14.0, 0.48, 0.7))
	for k in 7:
		_bike_rack(st, _xf(429.6, 1613.0 + k * 1.5, 62.0))
	for k in 8:
		var stone := _xf(427.4 - absf(k - 3.5) * 0.25, 1587.0 + k * 1.7, 20.0 * k)
		Props._xbox(st, stone, Vector3(0.0, 0.17, 0.0), Vector3(0.46, 0.34, 0.46), BENCH_WHITE)
		Props._xbox(st, stone, Vector3(0.0, 0.38, 0.0), Vector3(0.3, 0.12, 0.3), BENCH_WHITE)
	for p: Array in PEOPLE:
		Props.add_person(st, _xf(p[0], p[1], p[2]), Color(p[3]), Color(p[4]))
	pour(st, true, "UjazdowskiPark")
	var summer := SurfaceTool.new()
	summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c: Array in CAFE:
		Props.add_cafe_set(summer, _xf(c[0], c[1], c[2]), UMBRELLA)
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
				var top := _soffit(along) - 0.18
				var y := top
				if k < STEPS:
					var foot := DECK_A + dir * float(FEET[bank]) + right * side * SPREAD
					y = lerpf(top, map.terrain_height(foot.x, foot.y) - 0.35, pow(1.0 - f, 2.1))
				var at := Vector3(p.x, y, p.y)
				if k > 0:
					var thick := lerpf(0.85, 0.5, f)
					# each piece runs a hand past the last one, so that the outside of the bend stays closed
					var reach := (at - was).normalized() * 0.12
					Props.beam(st, was - reach, at + reach, lerpf(1.0, 1.25, f), thick, CONCRETE if k % 2 else CONCRETE.darkened(0.02))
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
