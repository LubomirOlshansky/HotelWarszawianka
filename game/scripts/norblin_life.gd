extends RefCounted
## Fabryka Norblina's street life as pure rules (F, 2026-12-22: "modelled, but no life there at all:
## bars, people walking, tables"). Two things, no node and no per-figure state:
##  - the PLAN of the lane's gardens, from the 2025 street photographs (docs/areas/norblin.md): which
##    bar has which tables where, and who sits, stands and serves at them. norblin_lane.gd (the place)
##    builds the furniture from it and crowds.gd seats its guests on it (kind `bar`), so a guest never
##    sits beside a chair;
##  - the STROLLERS up and down the lane, through the gate, across the machine square and round the
##    west plaza, as closed-form poses (the pattern of wiecha_life.gd): city_life.gd asks for them at
##    each step and writes them into the pedestrians' guest slots (+0 draw calls).
##
## The lane's frame: `u` metres along it from the gate on Żelazna (west), `v` across it (south).
## The way through, v -2.2..2.2, stays free of furniture: a car fits down the whole lane.

const O := Vector2(-2180.0, 201.0)
const A := Vector2(-0.9371, 0.3490)
const B := Vector2(0.3490, 0.9371)
## Half the way through that stays free of furniture (m): a car is 1.8 m wide.
const CLEAR := 2.2

## The furniture's kinds: seats as [du, dv] from the table's middle (each faces it) and the seat's height.
const KINDS := {
	"high": {"seats": [[0.0, -0.72], [0.0, 0.72], [-0.72, 0.0]], "h": 0.74},
	"long": {"seats": [[-0.8, -0.72], [0.0, -0.72], [0.8, -0.72], [-0.8, 0.72], [0.0, 0.72], [0.8, 0.72]], "h": 0.44},
	"four": {"seats": [[-0.72, -0.24], [-0.72, 0.24], [0.72, -0.24], [0.72, 0.24]], "h": 0.46},
	"two": {"seats": [[-0.68, 0.0], [0.68, 0.0]], "h": 0.46},
	"low": {"seats": [[-0.95, 0.0], [0.95, 0.0], [0.0, -0.95]], "h": 0.36},
}

## The gardens, gate to plaza. `tables`: [kind, u, v]; `standing` and `staff`: [u, v, du, dv] with
## (du, dv) the way they look; `max`: the most figures at the peak, staff included. `chairs` colours go
## round the seats, `top` is the table's.
const VENUES := {
	# the cherry-liqueur bar by the gate: high tables, people on their feet
	"norblin_wisnia": {"max": 17, "top": "#6b3f2a", "chairs": ["#7c2f28"],
		"tables": [["high", 1.6, -5.9], ["high", 4.0, -4.2], ["high", 6.4, -5.9], ["high", 8.6, -4.2]],
		"standing": [[2.5, -3.6, 1.0, -0.4], [3.4, -3.4, -1.0, -0.2], [5.2, -5.2, -0.8, 0.6], [7.5, -3.5, 1.0, -0.2],
			[9.6, -6.0, -1.0, 0.0], [2.8, -6.6, -1.0, 0.4]],
		"staff": [[5.2, -7.0, 0.0, 1.0]]},
	# the beer pub: long yellow tables and benches
	"norblin_piana": {"max": 26, "top": "#e0a92c", "chairs": ["#c98f1e"],
		"tables": [["long", 12.6, -6.0], ["long", 16.0, -6.0], ["long", 19.4, -6.0], ["long", 12.6, -3.6], ["long", 16.0, -3.6]],
		"standing": [[19.0, -3.7, 1.0, 0.2], [20.2, -3.4, -1.0, 0.0]],
		"staff": [[14.3, -4.8, 1.0, 0.0]]},
	# the taco place: every chair another colour
	"norblin_kaktus": {"max": 20, "top": "#2f2b2a", "chairs": ["#c8382e", "#2a8f8a", "#e8b52e", "#efeae0"],
		"tables": [["four", 23.4, -6.2], ["four", 26.4, -6.2], ["four", 31.4, -6.2], ["four", 24.6, -3.7], ["four", 27.8, -3.7],
			["two", 31.0, -3.6]],
		"standing": [], "staff": [[28.4, -5.0, -1.0, 0.0]]},
	# the machine square: whoever listens to the band (the band is its "staff": they play from the opening)
	"norblin_scena": {"max": 16, "top": "", "chairs": [], "tables": [],
		"standing": [[38.0, -4.8, 0.2, -1.0], [39.3, -4.4, 0.0, -1.0], [40.4, -4.9, -0.1, -1.0], [41.5, -4.2, -0.3, -1.0],
			[37.0, -3.7, 0.3, -1.0], [38.4, -3.3, 0.1, -1.0], [40.2, -3.2, 0.0, -1.0], [42.4, -3.1, -0.4, -1.0],
			[36.2, -5.4, 0.6, -1.0], [43.0, -5.2, -0.6, -1.0], [41.2, -2.7, -0.2, -1.0], [36.9, -2.6, 0.3, -1.0],
			[39.5, -2.6, 0.0, -1.0], [42.8, -6.4, -1.0, -0.6]],
		"staff": [[38.8, -9.6, 0.0, 1.0, 0.42], [40.8, -9.4, 0.0, 1.0, 0.42]]},
	# the trattoria: dark tables, teal pots with palms
	"norblin_buzia": {"max": 24, "top": "#2c2d30", "chairs": ["#26282b"],
		"tables": [["two", 47.6, -4.2], ["four", 51.8, -6.2], ["four", 54.9, -6.2], ["four", 58.0, -6.2], ["four", 61.2, -6.2],
			["two", 50.6, -3.7], ["two", 53.4, -3.7], ["two", 56.2, -3.7], ["two", 65.4, -6.4]],
		"standing": [], "staff": [[59.6, -5.0, -1.0, -0.4], [53.4, -5.0, 1.0, 0.0]]},
	# hummus and rattan
	"norblin_humus": {"max": 17, "top": "#3a2c22", "chairs": ["#b98a4e"],
		"tables": [["four", 78.6, -6.0], ["four", 82.0, -6.0], ["four", 85.4, -6.0], ["two", 80.2, -3.6], ["two", 87.6, -6.6]],
		"standing": [[90.6, -5.2, 0.6, 1.0], [91.4, -3.9, -0.6, -1.0]], "staff": [[83.8, -4.4, -1.0, -0.4]]},
	# burgers: yellow and orange tables, grey chairs
	"norblin_kapec": {"max": 18, "top": "#e58a2a", "chairs": ["#7f8488"],
		"tables": [["four", 94.6, -6.0], ["four", 98.0, -6.0], ["four", 101.4, -6.0], ["two", 96.2, -3.7], ["two", 99.8, -3.7],
			["two", 104.6, -6.0]],
		"standing": [[103.4, -3.6, 1.0, 0.0], [104.6, -3.6, -1.0, 0.0]], "staff": [[102.9, -4.8, -1.0, -0.4]]},
	# the woven lounge under the plane tree, in the gap south of the gate
	"norblin_foch": {"max": 13, "top": "#efece4", "chairs": ["#e6e0d2"],
		"tables": [["low", 3.4, 6.4], ["low", 7.4, 6.6], ["low", 3.6, 10.6], ["low", 7.2, 12.4]],
		"standing": [], "staff": [[5.4, 8.6, 0.0, 1.0]]},
	# along the rolling hall's glass: the bakery's high tables
	"norblin_walec": {"max": 14, "top": "#33302c", "chairs": ["#2a2826"],
		"tables": [["high", 54.0, 4.2], ["high", 60.0, 4.2], ["high", 66.0, 4.2], ["high", 84.0, 4.2], ["high", 90.0, 4.2], ["high", 96.0, 4.2]],
		"standing": [[72.6, 3.6, 1.0, 0.0], [73.9, 3.7, -1.0, 0.0]], "staff": [[75.6, 5.2, 0.0, -1.0]]},
	# the west plaza: the food hall's red round tables
	"norblin_taun": {"max": 24, "top": "#c5302a", "chairs": ["#d9d5cc", "#c5302a"],
		"tables": [["four", 121.0, -13.6], ["four", 124.6, -13.6], ["four", 128.2, -13.6], ["four", 135.6, -13.6], ["four", 143.0, -13.6],
			["two", 122.8, -11.0], ["two", 130.4, -11.2], ["two", 141.0, -11.0]],
		"standing": [[116.4, -12.3, 1.0, 0.1], [117.5, -12.9, -0.6, 0.8], [117.4, -11.7, -0.6, -0.6], [132.6, -11.6, 1.0, 0.0]],
		"staff": [[126.4, -12.2, 1.0, -0.2]]},
}

## The view this near the lane's middle (m) brings the strollers up; the lane is 150 m long.
const NEAR_R := 190.0
const MID_UV := Vector2(66.0, -1.0)
## The strollers' walks, polylines in (u, v): the lane both sides of its middle, the square's way to the
## north court, the passage, the plaza, and in from the gate to the lounge.
const PATHS := [
	[Vector2(-13.0, -0.4), Vector2(9.0, -0.3), Vector2(33.0, 0.7), Vector2(74.0, 0.6), Vector2(84.0, 0.9), Vector2(104.0, 0.8), Vector2(109.6, -1.5), Vector2(113.0, -8.6),
			Vector2(120.0, -9.25), Vector2(146.0, -9.25)],
	[Vector2(-13.0, -0.7), Vector2(-6.0, -0.8), Vector2(10.0, -1.3), Vector2(44.0, -1.2), Vector2(72.5, -1.0), Vector2(73.0, -20.0)],
	[Vector2(0.0, 0.0), Vector2(43.0, 0.2), Vector2(43.9, -2.5), Vector2(43.9, -12.0), Vector2(39.5, -20.0), Vector2(36.6, -34.0)],
	[Vector2(47.0, 1.8), Vector2(68.0, 1.8), Vector2(76.0, 1.0), Vector2(84.0, 1.4), Vector2(103.0, 1.9), Vector2(108.2, 4.6), Vector2(108.2, 20.0)],
	[Vector2(73.2, -18.0), Vector2(73.4, -1.8), Vector2(79.0, 0.0), Vector2(84.0, 0.4), Vector2(90.0, -0.8), Vector2(106.0, -1.4), Vector2(109.8, -2.4), Vector2(115.0, -8.9), Vector2(120.0, -9.25), Vector2(147.0, -9.25)],
]
## The strollers: [kind, path, phase 0..1, speed m/s, lane (m, off the path's line), shirt, shirt2], in
## the order they come out as the lane fills.
const WALKERS := [
	["couple", 0, 0.05, 0.8, 0.3, "#7a1f26", "#2c3440"], ["single", 1, 0.3, 1.1, -0.2, "#e7e2d6", ""],
	["single", 4, 0.6, 1.05, 0.2, "#2f6fb5", ""], ["couple", 1, 0.72, 0.75, 0.2, "#e57aa0", "#1c1d22"],
	["family", 0, 0.34, 0.6, 0.1, "#344a2e", "#c25a2a"], ["single", 3, 0.2, 1.0, 0.2, "#e0b23a", ""],
	["single", 0, 0.62, 1.15, -0.4, "#1c1d22", ""], ["couple", 2, 0.4, 0.8, 0.0, "#f2efe8", "#4a5a8a"],
	["single", 4, 0.15, 0.95, -0.3, "#c9a25a", ""], ["couple", 0, 0.86, 0.7, 0.4, "#3b8f5a", "#8a7a62"],
	["single", 1, 0.52, 1.0, 0.4, "#d8432f", ""], ["couple", 3, 0.7, 0.75, -0.1, "#5aa9c9", "#e7e2d6"],
	["single", 0, 0.2, 1.05, 0.5, "#7a4fa8", ""], ["family", 4, 0.82, 0.55, 0.0, "#2c3440", "#e0b23a"],
	["single", 2, 0.85, 1.0, 0.2, "#c25a2a", ""], ["couple", 1, 0.08, 0.8, -0.1, "#2c3440", "#d8432f"],
	["single", 0, 0.47, 0.95, -0.2, "#8a7a62", ""], ["couple", 4, 0.38, 0.7, 0.3, "#1c1d22", "#f2efe8"],
	["single", 3, 0.45, 1.1, 0.3, "#4a5a8a", ""], ["single", 0, 0.75, 1.0, 0.0, "#e57aa0", ""],
]
## What a step need not work out again: the paths' lengths, the strollers' colours (parsed) and how many
## figures the first n strollers make.
static var _lengths := PackedFloat32Array()
static var _colours: Array[Color] = []
static var _figures := PackedInt32Array([0])

const CHILD_SCALE := 0.62
const PAIR_GAP := 0.42


## A lane point (u, v) on the map (x, z).
static func at(u: float, v: float) -> Vector2:
	return O + A * u + B * v


## The yaw that turns a figure's -z front the lane's way (du, dv).
static func yaw_of(du: float, dv: float) -> float:
	var f := A * du + B * dv
	return atan2(-f.x, -f.y)


static func centre() -> Vector2:
	return at(MID_UV.x, MID_UV.y)


## A table's small turn off the lane's line, from its place (the build and the guests agree).
static func turn_of(table: Array) -> float:
	if str(table[0]) == "long":
		return 0.0
	return sin(float(table[1]) * 12.9 + float(table[2]) * 7.7) * 0.16


## A table's seats: [u, v, du, dv], (du, dv) the way the sitter looks.
static func seats_of(table: Array) -> Array:
	var out: Array = []
	var turn := turn_of(table)
	for s: Array in KINDS[str(table[0])]["seats"]:
		var d := Vector2(float(s[0]), float(s[1])).rotated(turn)
		# at the tables with two a side you look across, not at the table's middle
		var look := Vector2(-signf(float(s[0])), 0.0) if str(table[0]) == "four" else (Vector2(0.0, -signf(float(s[1]))) \
				if str(table[0]) == "long" else -Vector2(float(s[0]), float(s[1])))
		look = look.rotated(turn).normalized()
		out.append([float(table[1]) + d.x, float(table[2]) + d.y, look.x, look.y])
	return out


## The crowd's plan for each garden, as crowds.gd's kind `bar` reads it ({seats, standing, staff:
## [[point, yaw, height]], centre}, and `max`). `ground` is Callable (x, z) -> metres.
static func plans(ground: Callable) -> Dictionary:
	var out := {}
	for id: String in VENUES:
		var ven: Dictionary = VENUES[id]
		var seats: Array = []
		var standing: Array = []
		var staff: Array = []
		var sum := Vector2.ZERO
		for t: Array in ven["tables"]:
			for s: Array in seats_of(t):
				seats.append(_spot(s, float(KINDS[str(t[0])]["h"]), ground))
		for s: Array in ven["standing"]:
			standing.append(_spot(s, 0.0, ground))
		for s: Array in ven["staff"]:
			staff.append(_spot(s, float(s[4]) if s.size() > 4 else 0.0, ground))
		var all := seats + standing + staff
		for s: Array in all:
			sum += s[0] as Vector2
		out[id] = {"seats": seats, "standing": standing, "staff": staff, "centre": sum / float(all.size()),
				"max": mini(int(ven["max"]), all.size())}
	return out


static func _spot(s: Array, lift: float, ground: Callable) -> Array:
	var p := at(float(s[0]), float(s[1]))
	return [p, yaw_of(float(s[2]), float(s[3])), float(ground.call(p.x, p.y)) + lift]


## The share of the strollers out at `hour`: the food hall's first coffees, lunch, the full evening, and
## the last ones out by one.
static func level(hour: float) -> float:
	var h := fmod(hour + 24.0, 24.0)
	if h >= 17.0 and h < 23.0:
		return 1.0
	if h >= 23.0 or h < 1.0:
		return 0.55
	if h >= 12.0:
		return 0.75
	if h >= 8.0:
		return 0.35
	return 0.0


## Is the lane's walking life up, the view this near and the hour right?
static func near(eye: Vector2, hour: float) -> bool:
	return level(hour) > 0.0 and eye.distance_to(centre()) < NEAR_R


## Where along `path` the distance `s` is: [point (u, v), direction (u, v)].
static func _along(path: Array, s: float) -> Array:
	var left := s
	for k in range(1, path.size()):
		var a: Vector2 = path[k - 1]
		var b: Vector2 = path[k]
		var seg := a.distance_to(b)
		if left <= seg or k == path.size() - 1:
			return [a.lerp(b, clampf(left / maxf(seg, 0.01), 0.0, 1.0)), (b - a).normalized()]
		left -= seg
	return [path[0], Vector2.RIGHT]


static func _prepare() -> void:
	if not _lengths.is_empty():
		return
	for w: Array in WALKERS:
		_colours.append(Color(str(w[5])))
		_colours.append(Color(str(w[6])) if str(w[6]) != "" else Color(str(w[5])))
		_figures.append(_figures[-1] + int({"couple": 2, "family": 3}.get(str(w[0]), 1)))
	for path: Array in PATHS:
		var length := 0.0
		for k in range(1, path.size()):
			length += (path[k] as Vector2).distance_to(path[k - 1])
		_lengths.append(length)


## How many figures `walker_figures` gives at `hour`, without posing them.
static func walker_count(hour: float) -> int:
	_prepare()
	return _figures[roundi(WALKERS.size() * level(hour))]


## The strollers' figures at clock `t` and `hour`: [position (map x, z), yaw, shirt, trousers, scale].
static func walker_figures(t: float, hour: float) -> Array:
	_prepare()
	var out: Array = []
	for i in roundi(WALKERS.size() * level(hour)):
		var w: Array = WALKERS[i]
		var path: Array = PATHS[int(w[1])]
		var length := _lengths[int(w[1])]
		var x := fposmod(float(w[2]) + t * float(w[3]) / (2.0 * length), 1.0)
		var way := 1.0 if x < 0.5 else -1.0
		var on: Array = _along(path, length * (x * 2.0 if x < 0.5 else 2.0 - x * 2.0))
		var duv: Vector2 = (on[1] as Vector2) * way
		var face := (A * duv.x + B * duv.y).normalized()
		var side := Vector2(-face.y, face.x)
		var uv: Vector2 = on[0]
		var mid := at(uv.x, uv.y) + side * float(w[4]) * way
		var yaw := atan2(-face.x, -face.y)
		var c1 := _colours[i * 2]
		var c2 := _colours[i * 2 + 1]
		match str(w[0]):
			"couple":
				out.append([mid + side * PAIR_GAP, yaw, c1, 0.1 + 0.25 * (i % 3), Vector3.ONE])
				out.append([mid - side * PAIR_GAP, yaw, c2, 0.1 + 0.25 * ((i + 1) % 3), Vector3.ONE])
			"family":
				out.append([mid + side * 0.55, yaw, c1, 0.35, Vector3.ONE])
				out.append([mid - side * 0.55, yaw, c2, 0.1, Vector3.ONE])
				out.append([mid + face * 0.3, yaw, Color("#e57aa0"), 0.1, Vector3.ONE * CHILD_SCALE])
			_:
				out.append([mid, yaw, c1, 0.35, Vector3.ONE])
	return out
