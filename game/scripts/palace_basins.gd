extends RefCounted
## The five fountains round the Palace of Culture as numbers (F, 2026-12-26): where each basin stands, how far its
## stone rim reaches, how high the rim's top and the water lie. One source for map_builder.gd (level water instead of
## the ground-draped kind, and no generic edge stone), palace_fountains.gd (the stone, the iron, the frogs, the jets)
## and any activity that puts something into the water. Measured on the map's rings and dated street photos.

## `c` the middle (x, z), `r` the rim's outer radius, `r_in` its inner one (the water's edge), `rim` and `water` how far
## the rim's top and the water lie over the highest ground at the rim, `core` the radius round the middle that the
## pedestal or the middle jet takes.
const ALL: Array[Dictionary] = [
	{"key": "park", "c": Vector2(-1298.8, 24.0), "r": 12.5, "r_in": 10.8, "rim": 0.42, "water": 0.2, "core": 0.6},
	{"key": "ne", "c": Vector2(-1210.0, 68.0), "r": 4.55, "r_in": 3.6, "rim": 0.66, "water": 0.42, "core": 1.0},
	{"key": "nw", "c": Vector2(-1335.4, 114.3), "r": 4.55, "r_in": 3.6, "rim": 0.66, "water": 0.42, "core": 1.0},
	{"key": "se", "c": Vector2(-1095.3, 379.3), "r": 4.55, "r_in": 3.6, "rim": 0.66, "water": 0.42, "core": 1.0},
	{"key": "sw", "c": Vector2(-1220.9, 425.4), "r": 4.55, "r_in": 3.6, "rim": 0.66, "water": 0.42, "core": 1.0},
]
const SAMPLES := 16


## The basin whose ring is centred at `p` (a map outline's middle), or {}.
static func at(p: Vector2) -> Dictionary:
	for b in ALL:
		if p.distance_to(b["c"]) < 1.0:
			return b
	return {}


## The highest ground at the basin's rim: its stone and water are level, the ground round it is not.
static func base_y(map: Node, b: Dictionary) -> float:
	var y := -INF
	for i in SAMPLES:
		var p: Vector2 = b["c"] + Vector2.from_angle(TAU * i / SAMPLES) * float(b["r"])
		y = maxf(y, float(map.call("terrain_height", p.x, p.y)))
	return y


## The rim's top in the world.
static func rim_y(map: Node, b: Dictionary) -> float:
	return base_y(map, b) + float(b["rim"])


## The water's surface in the world.
static func water_y(map: Node, b: Dictionary) -> float:
	return base_y(map, b) + float(b["water"])
