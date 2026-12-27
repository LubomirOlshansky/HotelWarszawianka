extends "res://scripts/place.gd"
## The planting along Marszałkowska by the museum (the route pass of F's first quests, 2026-12-25), from street photos
## of 2024 to 2026: between the museum and the cycle path long beds of tall straw-coloured grasses, silver and green
## clumps and a little purple; between the cycle path and the parked cars a low clipped hedge in dark bark.
## The beds are the map's own lawns there; only what grows on them is made here. Everything is poured.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/place_kit.gd")

const ANCHOR := Vector2(-995.0, 90.0)
const LIFT := 0.12
const BARK := Color("#6b4a37")
const HEDGE: Array[Color] = [Color("#3c6b34"), Color("#467a3a"), Color("#35602f")]
const STRAW: Array[Color] = [Color("#d6b878"), Color("#c9a766"), Color("#e0c78f")]
const CLUMPS: Array[Color] = [Color("#6f9a45"), Color("#a9bcae"), Color("#8bb04a"), Color("#5b8740")]
const PURPLE := Color("#a4508f")

## The beds: [north end, south end, half width]. Meadow beds lie by the museum, hedges by the cars.
const MEADOWS: Array[Array] = [
	[Vector2(-1015.2, 39.2), Vector2(-1008.8, 56.6), 1.2], [Vector2(-1008.2, 60.0), Vector2(-1003.6, 71.6), 1.2],
	[Vector2(-1002.2, 75.4), Vector2(-997.6, 86.8), 1.2], [Vector2(-997.0, 90.0), Vector2(-992.2, 102.2), 1.2],
	[Vector2(-991.2, 105.6), Vector2(-986.8, 116.8), 1.2], [Vector2(-986.2, 120.0), Vector2(-981.8, 131.0), 1.2],
	[Vector2(-980.6, 134.0), Vector2(-976.4, 146.0), 1.2],
]
const HEDGES: Array[Array] = [
	[Vector2(-1006.0, 45.0), Vector2(-998.0, 68.0), 0.9], [Vector2(-997.8, 74.0), Vector2(-993.8, 85.0), 0.7],
	[Vector2(-991.6, 89.0), Vector2(-987.4, 100.8), 0.7], [Vector2(-986.6, 103.4), Vector2(-982.4, 114.8), 0.7],
	[Vector2(-980.8, 118.0), Vector2(-977.4, 129.0), 0.7], [Vector2(-975.4, 133.0), Vector2(-969.6, 149.0), 0.9],
]


func build() -> void:
	var st := Kit.tool()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1126
	for b in MEADOWS:
		_soil(st, b[0], b[1], b[2])
		_meadow(st, b[0], b[1], b[2], rng)
	for b in HEDGES:
		_soil(st, b[0], b[1], b[2] + 0.2)
		_hedge(st, b[0], b[1], b[2])
	pour(st, true, "MuseumStrip", ANCHOR)


func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + y, p.y)


func _soil(st: SurfaceTool, a: Vector2, b: Vector2, half: float) -> void:
	var along := (b - a).normalized()
	var side := Vector2(-along.y, along.x) * half
	var n := maxi(1, roundi(a.distance_to(b) / 5.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		Kit.face(st, [_at(p - side, LIFT), _at(q - side, LIFT), _at(q + side, LIFT), _at(p + side, LIFT)], Vector3.UP, BARK)


## Tufts of tall grass (a stalk bush wider at its top), low clumps and purple heads between them.
func _meadow(st: SurfaceTool, a: Vector2, b: Vector2, half: float, rng: RandomNumberGenerator) -> void:
	var along := (b - a).normalized()
	var side := Vector2(-along.y, along.x)
	var n := roundi(a.distance_to(b) / 1.15)
	for i in n:
		for s: float in [-0.5, 0.5]:
			var p := a.lerp(b, (i + 0.5) / n) + side * half * (s + rng.randf_range(-0.12, 0.12))
			var o := _at(p, LIFT)
			# grasses stand in drifts, not one by one
			if sin(p.x * 0.9 + p.y * 0.55) > 0.05:
				_tuft(st, o, rng.randf_range(0.42, 0.62), rng.randf_range(1.0, 1.5), STRAW[rng.randi() % 3])
			else:
				var c := PURPLE if rng.randf() < 0.16 else CLUMPS[rng.randi() % 4]
				Kit.bush(st, o, rng.randf_range(0.45, 0.65), rng.randf_range(0.4, 0.75), c)


func _tuft(st: SurfaceTool, o: Vector3, r: float, h: float, colour: Color) -> void:
	for k in 5:
		var a := TAU * k / 5.0 + o.x
		var b := a + TAU / 5.0
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		var up := Vector3.UP * h
		var out := (pa + pb).normalized()
		Kit.face(st, [o + pa * r * 0.35, o + pb * r * 0.35, o + pb * r + up * 0.85, o + pa * r + up * 0.85], out, Color("#8a9a4a").lerp(colour, 0.6))
		Kit.face(st, [o + pa * r + up * 0.85, o + pb * r + up * 0.85, o + up, o + up], (Vector3.UP * 2.0 + out).normalized(), colour)


func _hedge(st: SurfaceTool, a: Vector2, b: Vector2, half: float) -> void:
	var along := (b - a).normalized()
	var n := maxi(1, roundi(a.distance_to(b) / 1.7))
	var step := a.distance_to(b) / n
	var bs := Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(-along.y, 0, along.x))
	for i in n:
		var o := _at(a.lerp(b, (i + 0.5) / n))
		var h := 0.62 + 0.1 * sin(i * 2.3)
		Props.obox(st, o + Vector3.UP * h * 0.5, bs, Vector3(step + 0.05 * sin(i * 1.7), h + 0.1, half * 2.0 - 0.1 * absf(sin(i * 1.9))), HEDGE[i % 3])
