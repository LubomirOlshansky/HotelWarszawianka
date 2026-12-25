extends "res://scripts/place.gd"
## The rebuilt squares by the Filharmonia (the route pass of F's first quests, 2026-12-25). Plac Młynarskiego, the old
## car park along its west front, is becoming the "Ogród Muzyki": light paving, dense beds with white hydrangeas,
## trees of many stems, long benches. South of it Sienkiewicza reopened on 30 November 2026 in pale setts with beds at
## both kerbs, and where cars stood before Zgoda 12 there is a garden under a round timber pergola: radial boards on a
## dark steel ring and pairs of slanted legs. Built from the city's renders and photos of the works (Nov 2026), in the
## finished state. The ground's colours, the trees and the parked cars are the map's (tools/pkin_ground.py), which also
## takes away the 14 m block that OpenStreetMap's outline of the pergola had become.
## Everything is poured, in map metres.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/place_kit.gd")

const ANCHOR := Vector2(-900.0, 10.0)
## The garden's frame: its north-west corner, u to the Filharmonia (east), v along it (south).
const GARDEN := Vector2(-922.0, -54.0)
const EAST := Vector2(0.9478, -0.3189)
## Sienkiewicza from Marszałkowska to Jasna: the middle of the roadway.
const STREET_FROM := Vector2(-957.0, 32.5)
const STREET_TO := Vector2(-838.0, -13.5)
const STREET_W := 6.4
const PERGOLA := Vector2(-901.3, 36.9)

## The west front of Zgoda 12, from Sienkiewicza south.
const ZGODA_FROM := Vector2(-874.3, 12.3)
const ZGODA_TO := Vector2(-862.0, 45.7)

const LIFT := 0.2
const SETTS := Color("#b9b5ab")
const SETTS_EDGE := Color("#dcd8ce")
const GRAVEL := Color("#c9bfae")
const KERB := Color("#9d9b95")
const SOIL := Color("#5e7a3a")
const GREENS: Array[Color] = [Color("#4f8a3c"), Color("#3f7433"), Color("#6a9c45"), Color("#86a83f")]
const BLOOM := Color("#f4f3e6")
const TIMBER: Array[Color] = [Color("#c9a273"), Color("#bd9565"), Color("#d3ae80")]
const STEEL := Color("#2f3438")
const BENCH := Color("#a86f3d")

## Garden beds in the garden's frame: [u, v, half width, half length].
const BEDS: Array[Array] = [
	[3.0, 9.0, 2.2, 6.5], [2.8, 24.5, 2.0, 6.0], [3.0, 39.5, 2.2, 6.2], [4.0, 51.5, 2.8, 3.2],
	[10.5, 16.0, 2.3, 3.4], [10.8, 32.5, 2.4, 3.8], [12.5, 4.2, 4.4, 2.0], [12.6, 48.5, 2.6, 3.0],
]
## Beds of the pergola's garden, map metres: [x, z, half size along EAST, half size across].
const LAWN_BEDS: Array[Array] = [
	[-917.5, 27.5, 3.2, 3.0], [-918.0, 45.5, 2.0, 4.2], [-906.5, 52.6, 6.0, 1.9], [-880.5, 51.0, 2.6, 3.0], [-885.0, 41.5, 2.2, 4.6],
]
## Beds along Sienkiewicza's kerbs: [metres along, side (-1 north, 1 south), half length].
const KERB_BEDS: Array[Array] = [[8.0, -1, 5.0], [47.0, -1, 4.0], [80.0, -1, 4.5], [104.0, -1, 5.0],
	[7.0, 1, 4.5], [112.0, 1, 4.0]]


func build() -> void:
	var flat := Kit.tool()
	var st := Kit.tool()
	var summer := Kit.tool()
	_street(flat, st)
	_garden(flat, st)
	_round(flat, st)
	_pergola(st)
	_balconies(st)
	_life(summer)
	pour(flat, false, "MusicGardenGround", ANCHOR)
	pour(st, true, "MusicGarden", ANCHOR)
	pour_summer(summer, true, "MusicGardenPeople", ANCHOR)


func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + y, p.y)


func _basis(a: Vector2) -> Basis:
	return Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(-a.y, 0, a.x))


## The garden's (u, v) in map metres.
func _uv(u: float, v: float) -> Vector2:
	return GARDEN + EAST * u + Vector2(-EAST.y, EAST.x) * v


func _patch(st: SurfaceTool, o: Vector2, a: Vector2, x0: float, x1: float, z0: float, z1: float, y: float, colour: Color) -> void:
	var b := Vector2(-a.y, a.x)
	Kit.face(st, [_at(o + a * x0 + b * z0, y), _at(o + a * x1 + b * z0, y), _at(o + a * x1 + b * z1, y), _at(o + a * x0 + b * z1, y)], Vector3.UP, colour)


## A soft oval, a fan of triangles over the ground.
func _oval(st: SurfaceTool, c: Vector2, a: Vector2, half: Vector2, y: float, colour: Color, n := 14) -> void:
	var b := Vector2(-a.y, a.x)
	st.set_color(colour)
	st.set_uv(Vector2(Models.FIXED, 0.0))
	st.set_normal(Vector3.UP)
	var ring := func(k: int) -> Vector3:
		var t := TAU * k / n
		# squarer than an ellipse, as the beds are cut
		var q := Vector2(signf(cos(t)) * pow(absf(cos(t)), 0.7) * half.x, signf(sin(t)) * pow(absf(sin(t)), 0.7) * half.y)
		return _at(c + a * q.x + b * q.y, y)
	for k in n:
		st.add_vertex(_at(c, y))
		st.add_vertex(ring.call(k))
		st.add_vertex(ring.call(k + 1))


## A bed: its edge, the green under it, bushes close together and white hydrangeas among them.
func _bed(flat: SurfaceTool, st: SurfaceTool, c: Vector2, a: Vector2, half: Vector2, seed_n: int) -> void:
	var b := Vector2(-a.y, a.x)
	_oval(flat, c, a, half + Vector2(0.22, 0.22), LIFT + 0.03, KERB)
	_oval(flat, c, a, half, LIFT + 0.07, SOIL)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var step := 1.45
	var nx := maxi(1, int(half.x * 2.0 / step))
	var nz := maxi(1, int(half.y * 2.0 / step))
	for i in nx:
		for j in nz:
			var q := Vector2((i + 0.5) / nx * 2.0 - 1.0, (j + 0.5) / nz * 2.0 - 1.0)
			if q.length() > 1.08:
				continue
			var p := c + a * q.x * (half.x - 0.5) + b * q.y * (half.y - 0.5) + Vector2(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.2, 0.2))
			var r := rng.randf_range(0.6, 0.9)
			var h := rng.randf_range(0.5, 1.0)
			Kit.bush(st, _at(p, LIFT), r, h, GREENS[rng.randi() % 4])
			if rng.randf() < 0.45:
				for k in 3:
					var t := TAU * (k / 3.0 + rng.randf() * 0.2)
					Props.box(st, _at(p, LIFT + h * 0.92) + Vector3(cos(t) * r * 0.5, 0, sin(t) * r * 0.5), Vector3(0.34, 0.26, 0.34), BLOOM)


func _bench(st: SurfaceTool, p: Vector2, a: Vector2, length: float) -> void:
	var bs := _basis(a)
	var o := _at(p, LIFT)
	Props.obox(st, o + Vector3.UP * 0.45, bs, Vector3(length, 0.09, 0.55), BENCH)
	Props.obox(st, o + Vector3.UP * 0.73 + bs.z * -0.3, bs, Vector3(length, 0.52, 0.08), BENCH.lightened(0.08))
	for s: float in [-0.4, 0.4]:
		Props.obox(st, o + Vector3.UP * 0.2 + bs.x * s * length, bs, Vector3(0.09, 0.42, 0.5), STEEL)


## A slim dark lamp post with a flat head.
func _lamp(st: SurfaceTool, p: Vector2) -> void:
	var o := _at(p, 0.0)
	Props.box(st, o + Vector3.UP * 2.6, Vector3(0.13, 5.2, 0.13), STEEL)
	Props.box(st, o + Vector3.UP * 5.2, Vector3(0.6, 0.12, 0.6), STEEL)


# --- Sienkiewicza -------------------------------------------------------------------------------

func _street(flat: SurfaceTool, st: SurfaceTool) -> void:
	var a := (STREET_TO - STREET_FROM).normalized()
	var b := Vector2(-a.y, a.x)
	var length := STREET_FROM.distance_to(STREET_TO)
	var n := 24
	for i in n:
		var x0 := length * i / n
		var x1 := length * (i + 1) / n
		_patch(flat, STREET_FROM, a, x0, x1, -STREET_W * 0.5, STREET_W * 0.5, LIFT, SETTS if i % 2 else SETTS.darkened(0.03))
		for s: float in [-1.0, 1.0]:
			_patch(flat, STREET_FROM, a, x0, x1, s * STREET_W * 0.5 - 0.17, s * STREET_W * 0.5 + 0.17, LIFT + 0.04, SETTS_EDGE)
	for k in KERB_BEDS.size():
		var row: Array = KERB_BEDS[k]
		var c := STREET_FROM + a * float(row[0]) + b * float(row[1]) * (STREET_W * 0.5 + 2.0)
		_bed(flat, st, c, a, Vector2(row[2], 1.25), 40 + k)
	for x: float in [18.0, 40.0, 66.0, 90.0]:
		_lamp(st, STREET_FROM + a * x - b * (STREET_W * 0.5 + 4.2))


# --- the music garden ---------------------------------------------------------------------------

func _garden(flat: SurfaceTool, st: SurfaceTool) -> void:
	var b := Vector2(-EAST.y, EAST.x)
	# the fine gravel in the middle, one long soft shape of three
	for c: Array in [[8.5, 13.0, 5.6, 11.0, -0.03], [8.5, 30.0, 5.6, 11.5, 0.0], [9.0, 44.0, 5.0, 7.5, -0.03]]:
		_oval(flat, _uv(c[0], c[1]), EAST, Vector2(c[2], c[3]), LIFT + float(c[4]), GRAVEL, 20)
	for k in BEDS.size():
		var r: Array = BEDS[k]
		_bed(flat, st, _uv(r[0], r[1]), EAST, Vector2(r[2], r[3]), 10 + k)
	for v: float in [9.0, 24.5, 39.5]:
		_bench(st, _uv(6.0, v - 2.0), -b, 3.6)
		_bench(st, _uv(6.0, v + 2.4), -b, 3.6)
	for p: Array in [[14.0, 14.0], [14.2, 34.0]]:
		_bench(st, _uv(p[0], p[1]), b, 4.6)
	for v: float in [18.0, 36.0, 52.0]:
		_lamp(st, _uv(7.4, v))


# --- the garden round the pergola -----------------------------------------------------------------

func _round(flat: SurfaceTool, st: SurfaceTool) -> void:
	_oval(flat, PERGOLA, EAST, Vector2(13.4, 13.2), LIFT - 0.03, GRAVEL, 28)
	for k in LAWN_BEDS.size():
		var r: Array = LAWN_BEDS[k]
		_bed(flat, st, Vector2(r[0], r[1]), EAST, Vector2(r[2], r[3]), 70 + k)
	# three round planters inside the ring with a wooden seat about each (their trees are the map's)
	for p: Vector2 in [Vector2(-904.5, 34.2), Vector2(-898.0, 39.6)]:
		var o := _at(p, LIFT)
		for i in 10:
			var t := TAU * i / 10.0
			var dir := Vector3(cos(t), 0, sin(t))
			var bs := Basis(Vector3(-dir.z, 0, dir.x), Vector3.UP, -dir)
			Props.obox(st, o + dir * 2.1 + Vector3.UP * 0.25, bs, Vector3(1.38, 0.5, 0.5), TIMBER[i % 3])
		_oval(flat, p, EAST, Vector2(1.9, 1.9), LIFT + 0.3, SOIL, 10)
		for i in 5:
			var t := TAU * i / 5.0
			Kit.bush(st, _at(p + Vector2(cos(t), sin(t)) * 1.1, LIFT + 0.25), 0.62, 0.75, GREENS[i % 4])
	# the playground: a lawn with a stack of logs
	var lawn := Vector2(-910.0, 23.0)
	_oval(flat, lawn, EAST, Vector2(5.0, 2.9), LIFT + 0.05, Color("#7db04e"), 16)
	for l: Array in [[-3.0, -0.8, 1.2, 1.1, 0.4, 0.9], [-1.5, 1.2, 2.6, -0.6, 0.5, 0.8], [0.2, -1.4, 3.4, 0.9, 1.0, 0.4], [-2.6, 0.8, 0.8, -1.4, 0.95, 0.5]]:
		Props.beam(st, _at(lawn + Vector2(l[0], l[1]), LIFT + l[4]), _at(lawn + Vector2(l[2], l[3]), LIFT + l[5]), 0.26, 0.26, TIMBER[0])
	for q: Vector2 in [Vector2(-3.0, -0.8), Vector2(1.2, 1.1), Vector2(2.6, -0.6), Vector2(-1.5, 1.2), Vector2(0.2, -1.4), Vector2(3.4, 0.9)]:
		Props.box(st, _at(lawn + q, LIFT + 0.55), Vector3(0.28, 1.3, 0.28), TIMBER[1])
	# two chess tables
	for p: Vector2 in [Vector2(-889.5, 46.5), Vector2(-892.6, 48.6)]:
		var o := _at(p, LIFT)
		Props.box(st, o + Vector3.UP * 0.38, Vector3(0.3, 0.76, 0.3), KERB)
		Props.box(st, o + Vector3.UP * 0.8, Vector3(1.0, 0.09, 1.0), Color("#dedbd2"))
		for i in 4:
			for j in 2:
				Props.box(st, o + Vector3(-0.3 + i * 0.2, 0.87, -0.2 + ((i + j * 2) % 4) * 0.2 * 0.66), Vector3(0.12, 0.05, 0.12), STEEL)
		for s: float in [-0.95, 0.95]:
			Props.box(st, o + Vector3(s, 0.24, 0), Vector3(0.45, 0.48, 0.45), KERB)


## The pergola: 72 boards on edge, from the outer ring to a wavy inner one, on two steel rings and eight pairs of legs.
func _pergola(st: SurfaceTool) -> void:
	const N := 72
	const Y := 4.5
	const OUT := 11.9
	var o := _at(PERGOLA, LIFT)
	var inner := func(t: float) -> float: return 7.0 + 0.9 * sin(2.0 * t + 0.6) + 0.5 * sin(3.0 * t)
	for k in N:
		var t := TAU * k / N
		var dir := Vector3(cos(t), 0, sin(t))
		var r0: float = inner.call(t)
		var bs := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
		var lift := 0.18 * sin(2.0 * t)
		Props.obox(st, o + dir * (r0 + OUT) * 0.5 + Vector3.UP * (Y + lift), bs, Vector3(OUT - r0, 0.55, 0.2), TIMBER[k % 3])
	const M := 32
	for r: float in [8.9, 11.0]:
		for k in M:
			var a := TAU * k / M
			var b := TAU * (k + 1) / M
			Props.beam(st, o + Vector3(cos(a) * r, Y - 0.12, sin(a) * r), o + Vector3(cos(b) * r, Y - 0.12, sin(b) * r), 0.16, 0.22, STEEL)
	for k in 8:
		var t := TAU * (k + 0.5) / 8.0
		var foot := o + Vector3(cos(t), 0, sin(t)) * 10.0
		for s: float in [-0.07, 0.07]:
			Props.beam(st, foot + Vector3(-sin(t), 0, cos(t)) * s * 2.0, o + Vector3(cos(t + s), 0, sin(t + s)) * (8.9 if s < 0.0 else 11.0) + Vector3.UP * (Y - 0.2), 0.17, 0.17, STEEL)
		Props.box(st, foot + Vector3.UP * 0.05, Vector3(0.7, 0.24, 0.7), KERB)
		part(Kit.solid("PergolaLeg%d" % k, foot + Vector3.UP * 1.2, Basis.IDENTITY, Vector3(0.7, 2.4, 0.7)))


## Zgoda 12, the white slab over the garden: the map has its height and windows, the photos have ten rows of white
## balconies the whole length of the front, in six bays, over dark shops.
func _balconies(st: SurfaceTool) -> void:
	var a := (ZGODA_TO - ZGODA_FROM).normalized()
	var bs := _basis(a)   # its z looks away from the garden, into the house
	var length := ZGODA_FROM.distance_to(ZGODA_TO) - 1.0
	var o := _at(ZGODA_FROM.lerp(ZGODA_TO, 0.5))
	var out := bs.z if (PERGOLA - ZGODA_FROM).dot(Vector2(bs.z.x, bs.z.z)) > 0.0 else -bs.z
	for k in 10:
		var y := 4.7 + k * 2.86
		Props.obox(st, o + out * 0.45 + Vector3.UP * y, bs, Vector3(length, 0.16, 1.3), Color("#d9d6cc"))
		Props.obox(st, o + out * 1.1 + Vector3.UP * (y + 0.52), bs, Vector3(length, 0.86, 0.12), Color("#f1efe8"))
	for k in 7:
		Props.obox(st, o + out * 0.5 + bs.x * (k / 6.0 - 0.5) * (length - 0.2) + Vector3.UP * 18.6, bs, Vector3(0.16, 28.4, 1.02), Color("#e4e1d8"))
	Props.obox(st, o + out * 0.35 + Vector3.UP * 3.75, bs, Vector3(length, 0.7, 0.5), Color("#1f2124"))
	var right := out.cross(Vector3.UP) * -1.0
	var wide := Kit.word_width("ZGODA 12", 0.09)
	Kit.word(st, "ZGODA 12", o + right * (4.0 - wide * 0.5) + out * 0.6 + Vector3.UP * 3.42, right, out, 0.09, Color("#f1efe8"), Color("#1f2124"))


# --- people (Lato) --------------------------------------------------------------------------------

func _life(st: SurfaceTool) -> void:
	# three young musicians playing in the garden, and the people round them
	var stage := _uv(10.6, 24.0)
	var n := 0
	for q: Array in [[-1.4, 0.0, "#1e1f22"], [0.0, -0.5, "#7a2f3a"], [1.5, 0.1, "#1e1f22"]]:
		var p: Vector2 = stage + EAST * float(q[0]) + Vector2(-EAST.y, EAST.x) * float(q[1])
		var o := _at(p, LIFT)
		Props.add_person(st, Transform3D(Basis(Vector3.UP, 2.6 + n * 0.4), o), Color(q[2]), Color("#1e1f22"))
		if n == 1:  # the cello
			Props.obox(st, o + Vector3(0.3, 0.75, 0.45), Basis(Vector3.RIGHT, -0.25), Vector3(0.46, 0.8, 0.2), Color("#8a4a24"))
			Props.obox(st, o + Vector3(0.3, 1.35, 0.3), Basis(Vector3.RIGHT, -0.25), Vector3(0.09, 0.7, 0.08), Color("#3a2418"))
		else:
			Props.obox(st, o + Vector3(0.1, 1.42, 0.3), Basis(Vector3.UP, 0.6), Vector3(0.2, 0.09, 0.55), Color("#9a5426"))
		n += 1
	var spots := []
	for q: Array in [[8.0, 27.5, 0.4], [9.2, 28.2, 0.1], [10.8, 28.0, -0.2], [12.2, 27.2, -0.5], [7.2, 25.4, 1.1], [13.8, 20.5, -2.0], [8.4, 9.0, 2.4], [9.0, 42.0, 0.6]]:
		var p := _uv(q[0], q[1])
		spots.append([p.x, p.y, q[2], _at(p, LIFT).y, false])
	for p: Array in [[-908.5, 40.0, 0.4], [-896.0, 33.5, 2.0], [-895.2, 34.0, -1.2], [-912.0, 33.0, 1.0], [-890.6, 46.5, 1.6], [-888.4, 46.5, -1.6], [-900.5, 28.0, 0.2],
			[-907.6, 20.6, 1.0], [-911.8, 23.4, 2.0], [-931.0, 29.5, 0.3]]:
		spots.append([p[0], p[1], p[2], _at(Vector2(p[0], p[1]), LIFT).y, false])
	Props.add_standers(st, spots, 1901)
