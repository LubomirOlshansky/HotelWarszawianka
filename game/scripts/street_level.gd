extends RefCounted
## Street level for a camera behind the car (F 2026-12-23, the street race pilot): the ground floor of a
## house as a row of units, each with depth: shops with a lit room and goods behind the panes, a painted
## board with its name, an awning and a sign that stands out from the wall (a board on the wall is edge-on
## for a driver), front doors, arched gateways, windows with flower boxes. From data
## (data/street_level/ID.json), into the caller's SurfaceTool in the models' material: no material, light or
## draw call of its own, nothing per frame.
##
## It stands in front of the wall the city draws there, covering its blank panes. Details smaller than a
## hand are left out: at 60 km/h nobody sees them.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const DIR := "res://data/street_level/"
## The layers off the wall (m): the slab that hides the old ground floor, the room behind the panes, the
## goods, the frames, the board.
const SLAB := 0.22
const ROOM := 0.24
const GOODS := 0.36
const FRAME := 0.5
const BOARD := 0.56
const PIER := 0.42
const PLINTH := 0.45
const WARM := Color("#ffd9a0")
const STONE := Color("#cfc8b8")
const DARK := Color("#1b1c22")

## What stands in a shop window: the colours of the goods, and how they stand (from the plinth up: width,
## height, how many a metre, 0: one row; `rows` shelves).
const GOODS_LOOK := {
	"flowers": {"paint": ["#e63946", "#ffd23f", "#e8a6b8", "#f4f1de", "#9b5de5"], "w": 0.34, "h": 0.5, "rows": 2},
	"shoes": {"paint": ["#6b3f22", "#1f1f24", "#c0392b", "#d9b38c"], "w": 0.36, "h": 0.2, "rows": 3},
	"cakes": {"paint": ["#f6c1cf", "#8a5228", "#fff1d6", "#f2a341"], "w": 0.4, "h": 0.26, "rows": 2},
	"barber": {"paint": ["#c0392b", "#f5f5f5", "#2d6fb3"], "w": 0.16, "h": 1.3, "rows": 1},
	"books": {"paint": ["#b3402b", "#2d6fb3", "#e8b52a", "#2f6b45", "#f4efe2"], "w": 0.16, "h": 0.42, "rows": 3},
	"glasses": {"paint": ["#1c1c22", "#b3402b", "#2d6fb3"], "w": 0.42, "h": 0.16, "rows": 4},
	"bottles": {"paint": ["#2f6b45", "#7b2d3b", "#e8b52a", "#4a8ac2"], "w": 0.16, "h": 0.42, "rows": 3},
	"laundry": {"paint": ["#f5f5f5", "#d5e6f5"], "w": 0.85, "h": 0.95, "rows": 1},
	"keys": {"paint": ["#f0c419", "#c9ccd2"], "w": 0.14, "h": 0.34, "rows": 4},
	"clothes": {"paint": ["#d6457e", "#f0c419", "#2d6fb3", "#2f6b45"], "w": 0.44, "h": 1.0, "rows": 1},
}


static func read(id: String) -> Dictionary:
	var path := DIR + id + ".json"
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	return got if got is Dictionary else {}


## The front `row` of the data into `st`, its foot at `ground` (map x, z -> m).
static func add_front(st: SurfaceTool, row: Dictionary, ground: Callable) -> void:
	var from := Vector2(row["from"][0], row["from"][1])
	var to := Vector2(row["to"][0], row["to"][1])
	var right := (to - from).normalized()
	# Seen from the street the wall runs to the right: out of it is right x down.
	var out := Vector2(-right.y, right.x)
	var basis := Basis(Vector3(right.x, 0, right.y), Vector3.UP, Vector3(out.x, 0, out.y))
	var units: Array = row["units"]
	var sum := 0.0
	for u: Dictionary in units:
		sum += float(u["w"])
	var share := from.distance_to(to) / sum
	var at := 0.0
	for i in units.size():
		var u: Dictionary = units[i]
		var w := float(u["w"]) * share
		var mid := from + right * (at + w * 0.5)
		at += w
		# The pavement may fall along the house: the foot goes to the lowest of the three.
		var y := INF
		for k: float in [-0.5, 0.0, 0.5]:
			var p := mid + right * (k * w) + out * 0.8
			y = minf(y, float(ground.call(p.x, p.y)))
		var xf := Transform3D(basis, Vector3(mid.x, y, mid.y))
		var wall := Color(str(row["wall"]))
		var h := float(row["h"])
		_box(st, xf, Vector3(0, h * 0.5 - 0.3, SLAB * 0.5), Vector3(w + 0.02, h + 0.6, SLAB), wall)
		match str(u["kind"]):
			"shop":
				_shop(st, xf, w, h, u, wall, i)
			"door":
				_door(st, xf, w, h, Color(str(u["paint"])), wall)
			"gate":
				_gate(st, xf, w, h, wall)
			_:
				_window(st, xf, w, h, wall)
	# A cornice over all of it closes the slab against the wall above.
	var c := (from + to) * 0.5
	var top := Transform3D(basis, Vector3(c.x, float(ground.call(c.x + out.x, c.y + out.y)) + float(row["h"]), c.y))
	_box(st, top, Vector3(0, 0.06, 0.34), Vector3(from.distance_to(to) + 0.1, 0.24, 0.68), Color(str(row["wall"])).lightened(0.12))


static func _shop(st: SurfaceTool, xf: Transform3D, w: float, h: float, u: Dictionary, wall: Color, seed_n: int) -> void:
	var paint := Color(str(u["paint"]))
	var ink := Color(str(u["ink"]))
	var board := 0.85
	var glass_top := h - board - 0.12
	var clear := w - PIER * 2.0
	# The piers and the plinth; the door stands at one end, turn about.
	var door := 1.25
	var flip := -1.0 if seed_n % 2 == 0 else 1.0
	var door_x := flip * (clear * 0.5 - door * 0.5)
	for x: float in [-w * 0.5 + PIER * 0.5, w * 0.5 - PIER * 0.5]:
		_box(st, xf, Vector3(x, h * 0.5 - 0.2, FRAME * 0.5), Vector3(PIER, h + 0.4, FRAME), wall.lightened(0.06))
	var pane := clear - door - 0.14
	var pane_x := -flip * (clear * 0.5 - pane * 0.5)
	_box(st, xf, Vector3(pane_x, PLINTH * 0.5 - 0.2, FRAME * 0.5), Vector3(pane, PLINTH + 0.4, FRAME), paint.darkened(0.25))
	# The room: a warm wall, darker to its foot, lamps under its ceiling.
	_box(st, xf, Vector3(0, glass_top * 0.5, ROOM - 0.02), Vector3(clear, glass_top, 0.04), WARM.darkened(0.12), Models.LIT_WINDOW)
	_box(st, xf, Vector3(0, 0.62, ROOM + 0.005), Vector3(clear, 1.24, 0.03), WARM.darkened(0.42), Models.LIT_WINDOW)
	var lamps := maxi(2, roundi(clear / 1.6))
	for i in lamps:
		_box(st, xf, Vector3((i - (lamps - 1) * 0.5) * clear / lamps, glass_top - 0.3, GOODS), Vector3(0.34, 0.16, 0.08), Color("#fff6dc"), Models.LIT_SIGN)
	_goods(st, xf, pane_x, pane, glass_top, str(u.get("goods", "")), seed_n)
	# The frames: posts, a transom, the door's leaf and handle.
	var posts := maxi(1, roundi(pane / 2.2))
	for i in posts + 1:
		_box(st, xf, Vector3(pane_x - pane * 0.5 + pane * i / posts, (PLINTH + glass_top) * 0.5, FRAME - 0.06), Vector3(0.11, glass_top - PLINTH, 0.12), paint)
	_box(st, xf, Vector3(0, glass_top - 0.06, FRAME - 0.06), Vector3(clear, 0.14, 0.14), paint)
	for x: float in [door_x - door * 0.5, door_x + door * 0.5]:
		_box(st, xf, Vector3(x, glass_top * 0.5, FRAME - 0.14), Vector3(0.14, glass_top, 0.14), paint)
	_box(st, xf, Vector3(door_x, 0.3, FRAME - 0.16), Vector3(door - 0.14, 0.6, 0.08), paint)
	_box(st, xf, Vector3(door_x, 2.2, FRAME - 0.16), Vector3(door - 0.14, 0.14, 0.08), paint)
	_box(st, xf, Vector3(door_x - flip * 0.4, 1.15, FRAME - 0.08), Vector3(0.07, 0.6, 0.07), Color("#e8e2d2"))
	_box(st, xf, Vector3(door_x, -0.06, FRAME + 0.1), Vector3(door + 0.2, 0.28, 0.6), STONE)
	# The board and the name on it.
	_box(st, xf, Vector3(0, h - board * 0.5 - 0.06, BOARD * 0.5), Vector3(w - 0.12, board, BOARD), paint)
	_box(st, xf, Vector3(0, h - 0.08, BOARD * 0.5 + 0.03), Vector3(w - 0.06, 0.1, BOARD + 0.06), paint.lightened(0.25))
	_word(st, xf, str(u["sign"]), Vector3(0, h - board * 0.5 - 0.06, BOARD + 0.02), Vector3.RIGHT, w - 0.7, 0.085, ink)
	if u.has("awning"):
		_awning(st, xf, pane_x, pane + 0.1, glass_top + 0.02, Color(str(u["awning"])))
	_blade(st, xf, Vector3(-flip * (w * 0.5 - 0.3), h - 0.45, 0.0), str(u["sign"]), paint, ink, bool(u.get("cross", false)))


## The goods on their shelves, in the same order every time.
static func _goods(st: SurfaceTool, xf: Transform3D, x: float, w: float, top: float, kind: String, seed_n: int) -> void:
	if not GOODS_LOOK.has(kind):
		return
	var look: Dictionary = GOODS_LOOK[kind]
	var paint: Array = look["paint"]
	var rows: int = look["rows"]
	var gw: float = look["w"]
	var gh: float = look["h"]
	var room := top - PLINTH - 0.55
	var n := maxi(1, floori((w - 0.3) / (gw * 1.45)))
	for r in rows:
		var y := PLINTH + 0.04 + room * r / rows
		if r > 0:
			_box(st, xf, Vector3(x, y - 0.04, GOODS - 0.03), Vector3(w - 0.2, 0.06, 0.16), Color("#7a5a3c"))
		for i in n:
			var k := (i * 7 + r * 3 + seed_n) % 11
			if k == 0 or k == 6:
				continue  # a gap: something was sold
			var h := gh * (0.8 + 0.05 * (k % 6))
			_box(st, xf, Vector3(x + (i - (n - 1) * 0.5) * gw * 1.45, y + h * 0.5, GOODS), Vector3(gw, h, 0.12), Color(str(paint[k % paint.size()])))


## A striped awning over the panes, sloping down over the pavement.
static func _awning(st: SurfaceTool, xf: Transform3D, x: float, w: float, y: float, colour: Color) -> void:
	var n := maxi(3, roundi(w / 0.55)) | 1
	var sw := w / n
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(24.0))
	for i in n:
		var c := colour if i % 2 == 0 else (Color("#f6f1e4") if colour.get_luminance() < 0.7 else Color("#c9342c"))
		var at := Vector3(x + (i - (n - 1) * 0.5) * sw, y - 0.24, FRAME + 0.52)
		Props.obox(st, xf * at, xf.basis * tilt, Vector3(sw, 0.05, 1.15), c)
		_box(st, xf, Vector3(at.x, y - 0.58, FRAME + 1.04), Vector3(sw, 0.24, 0.04), c)


## A sign that stands out from the wall, the same on both faces: what a driver reads.
static func _blade(st: SurfaceTool, xf: Transform3D, at: Vector3, text: String, paint: Color, ink: Color, cross: bool) -> void:
	var word := text.get_slice(" ", 0) if text.length() > 8 else text
	var w := 1.5
	var h := 0.75
	var z := BOARD + 0.15 + w * 0.5
	_box(st, xf, at + Vector3(0, h * 0.5 + 0.08, z - 0.1), Vector3(0.06, 0.06, w + 0.4), DARK)
	if cross:
		var green := Color("#35e07f")
		for size: Vector3 in [Vector3(0.16, 1.1, 0.36), Vector3(0.16, 0.36, 1.1)]:
			_box(st, xf, at + Vector3(0, 0, z), size, green, Models.LIT_SIGN)
		return
	_box(st, xf, at + Vector3(0, 0, z), Vector3(0.14, h, w), paint)
	_box(st, xf, at + Vector3(0, -h * 0.5, z), Vector3(0.18, 0.06, w + 0.04), ink, Models.LIT_SIGN)
	for face: float in [-1.0, 1.0]:
		_word(st, xf, word, at + Vector3(face * 0.08, 0.02, z), Vector3(0, 0, -face), w - 0.2, 0.075, ink)


static func _door(st: SurfaceTool, xf: Transform3D, w: float, h: float, paint: Color, wall: Color) -> void:
	var stone := wall.lightened(0.18)
	var dw := minf(1.7, w - 0.8)
	var dh := 2.7
	for x: float in [-dw * 0.5 - 0.16, dw * 0.5 + 0.16]:
		_box(st, xf, Vector3(x, dh * 0.5 - 0.2, 0.22), Vector3(0.32, dh + 0.4, 0.44), stone)
	# The arch in three steps, a lit fan of glass under it.
	_box(st, xf, Vector3(0, dh + 0.42, 0.22), Vector3(dw + 0.64, 0.26, 0.44), stone)
	_box(st, xf, Vector3(0, dh + 0.62, 0.26), Vector3(0.4, 0.3, 0.52), stone.lightened(0.1))
	_box(st, xf, Vector3(0, dh + 0.1, 0.25), Vector3(dw, 0.5, 0.05), WARM, Models.LIT_WINDOW)
	for x: float in [-dw * 0.5 + 0.12, dw * 0.5 - 0.12]:
		_box(st, xf, Vector3(x, dh + 0.22, 0.28), Vector3(0.26, 0.26, 0.1), stone)
	_box(st, xf, Vector3(0, dh * 0.5 - 0.1, 0.26), Vector3(dw, dh - 0.1, 0.08), paint)
	_box(st, xf, Vector3(0, dh * 0.5 - 0.1, 0.31), Vector3(0.05, dh - 0.1, 0.04), paint.darkened(0.5))
	for x: float in [-dw * 0.25, dw * 0.25]:
		_box(st, xf, Vector3(x, 0.75, 0.31), Vector3(dw * 0.34, 0.8, 0.04), paint.darkened(0.25))
		_box(st, xf, Vector3(x, 1.85, 0.31), Vector3(dw * 0.3, 0.9, 0.04), Color("#e9c27e"), Models.LIT_WINDOW)
	_box(st, xf, Vector3(0, -0.04, 0.55), Vector3(dw + 0.5, 0.3, 0.7), STONE)
	_box(st, xf, Vector3(dw * 0.5 + 0.55, 2.35, 0.36), Vector3(0.2, 0.36, 0.24), WARM, Models.LIT_SIGN)


## An arched way through the house to its yard: dark inside, a lamp at the back, iron leaves folded open.
static func _gate(st: SurfaceTool, xf: Transform3D, w: float, h: float, wall: Color) -> void:
	var stone := wall.darkened(0.12)
	var gw := minf(3.0, w - 0.8)
	var gh := h - 0.95
	_box(st, xf, Vector3(0, gh * 0.5, SLAB + 0.02), Vector3(gw, gh, 0.04), Color("#15161a"))
	_box(st, xf, Vector3(0, gh * 0.42, SLAB + 0.05), Vector3(gw * 0.46, gh * 0.7, 0.03), Color("#c9b48c"), Models.LIT_WINDOW)
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(side * (gw * 0.5 + 0.18), gh * 0.5 - 0.1, 0.24), Vector3(0.36, gh + 0.4, 0.48), stone)
		_box(st, xf, Vector3(side * (gw * 0.5 - 0.22), gh - 0.18, 0.26), Vector3(0.44, 0.36, 0.2), stone)
		_box(st, xf, Vector3(side * (gw * 0.5 - 0.6), gh - 0.08, 0.26), Vector3(0.4, 0.16, 0.2), stone)
		for k in 4:
			_box(st, xf, Vector3(side * (gw * 0.5 - 0.1), 1.1, SLAB + 0.14 + k * 0.2), Vector3(0.05, 2.1, 0.05), Color("#2c3a34"))
	_box(st, xf, Vector3(0, gh + 0.16, 0.24), Vector3(gw + 0.72, 0.34, 0.48), stone)


static func _window(st: SurfaceTool, xf: Transform3D, w: float, h: float, wall: Color) -> void:
	var ww := minf(1.5, w - 0.9)
	var frame := Color("#f1ece0")
	_box(st, xf, Vector3(0, 0.3, 0.17), Vector3(w, 1.0, 0.34), wall.darkened(0.16))
	_box(st, xf, Vector3(0, 2.05, SLAB + 0.05), Vector3(ww + 0.3, 2.1, 0.12), frame)
	_box(st, xf, Vector3(0, 2.05, SLAB + 0.1), Vector3(ww, 1.8, 0.06), Color("#55697c"), Models.LIT_WINDOW)
	_box(st, xf, Vector3(0, 2.05, SLAB + 0.14), Vector3(0.09, 1.8, 0.05), frame)
	_box(st, xf, Vector3(0, 2.45, SLAB + 0.14), Vector3(ww, 0.09, 0.05), frame)
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(side * ww * 0.36, 2.0, SLAB + 0.135), Vector3(ww * 0.2, 1.7, 0.02), Color("#efe2cc"))
	_box(st, xf, Vector3(0, 0.98, 0.42), Vector3(ww + 0.3, 0.24, 0.36), Color("#8a5a34"))
	for k in 5:
		_box(st, xf, Vector3((k - 2) * ww * 0.22, 1.2, 0.42), Vector3(0.24, 0.26, 0.28), Color("#4f7a3a") if k % 2 == 0 else Color("#e2574c"))


## `text` in pixel letters round `at`, reading along local `along`, no wider than `room` m.
static func _word(st: SurfaceTool, xf: Transform3D, text: String, at: Vector3, along: Vector3, room: float, most: float, ink: Color) -> void:
	var wide := PixelFont.width(text)
	if wide <= 0:
		return
	var px := minf(most, room / wide)
	var origin := at - along * (wide * px * 0.5) + Vector3.UP * (PixelFont.BODY + 3.5) * px
	PixelFont.add_quads(st, text, xf * origin, xf.basis * along, Vector3.DOWN, px, ink, Models.LIT_SIGN)


static func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour, part)


# --- what stands and hangs along a railed course ------------------------------------------------

## Clothes of the people behind the rails.
const SHIRTS := ["#d8262b", "#2d6fb3", "#ffd23f", "#2f6b45", "#f4efe2", "#d6457e", "#3a3b46", "#ff8a3c"]
const TROUSERS := ["#2b3347", "#1f1f24", "#6b5a44", "#4a5a6b"]
## A string of bulbs: how high it hangs at its posts and in the middle (m; over the race's gantry and any
## lorry), a bulb every so many metres, and how far behind the rail its posts stand.
const STRING_H := 7.2
const STRING_LOW := 6.3
const BULB_STEP := 0.8
const STRING_POST := 1.1
const BULBS := ["#ffd27a", "#ff5fa8", "#7fe3ff", "#d4ff1f"]


## Where the rail of side `side` (-1 left, 1 right) passes metre `m` of the lap, and the way away from the road.
static func rail_at(course: RefCounted, m: float, side: float) -> Array:
	var pose: Transform3D = course.pose(course.spot(m))
	var at := Vector2(pose.origin.x, pose.origin.z)
	var ahead := Vector2(-pose.basis.z.x, -pose.basis.z.z).normalized()
	var out := Vector2(-ahead.y, ahead.x) * side
	var line: PackedVector2Array = course.rail_left if side < 0.0 else course.rail_right
	var best := at + out * 4.0
	var least := INF
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		if a.distance_squared_to(at) > 400.0:
			continue
		var hit: Variant = Geometry2D.segment_intersects_segment(at, at + out * 12.0, a, b)
		if hit is Vector2 and at.distance_squared_to(hit) < least:
			least = at.distance_squared_to(hit)
			best = hit
	return [best, out, pose.origin.y]


## The café tables, planters and stalls of `row` ([kind, metres, side, metres past the rail]).
static func add_stand(st: SurfaceTool, row: Array, course: RefCounted, ground: Callable) -> void:
	var r := rail_at(course, float(row[1]), float(row[2]))
	var out: Vector2 = r[1]
	var at: Vector2 = r[0] + out * float(row[3])
	# Its front to the road.
	var xf := Transform3D(Basis(Vector3(out.y, 0, -out.x), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(at.x, float(ground.call(at.x, at.y)), at.y))
	match str(row[0]):
		"cafe":
			Props.add_cafe_set(st, xf, Color("#d95f3b") if int(row[1]) % 2 == 0 else Color("#2f6b45"))
		"planter":
			Props.add_planter(st, xf, Color("#e2574c") if int(row[1]) % 4 == 0 else Color("#ffd23f"))
		"stall":
			Props.add_flower_stall(st, xf)
		"heater":
			Props.add_patio_heater(st, xf)


## People behind the rail from metre to metre: half of them into `a`, half into `b`, which the scene bobs in
## turn. Some hold an arm up, some a flag.
static func add_crowd(a: SurfaceTool, b: SurfaceTool, row: Array, course: RefCounted, ground: Callable) -> void:
	var m := float(row[0])
	var side := float(row[2])
	var i := int(m)
	while m < float(row[1]):
		i += 1
		var r := rail_at(course, m, side)
		var out: Vector2 = r[1]
		var at: Vector2 = r[0] + out * (0.85 + (0.75 if i % 3 == 0 else 0.0) + 0.12 * (i % 2))
		var face := Basis(Vector3(-out.y, 0, out.x), Vector3.UP, Vector3(out.x, 0, out.y)) * Basis(Vector3.UP, 0.5 * sin(i * 2.1))
		var tall := 0.92 + 0.035 * (i % 5)
		var xf := Transform3D(face.orthonormalized().scaled(Vector3.ONE * tall), Vector3(at.x, float(ground.call(at.x, at.y)), at.y))
		var st := a if i % 2 == 0 else b
		var shirt := Color(SHIRTS[(i * 5) % SHIRTS.size()])
		_fan(st, xf, shirt, Color(TROUSERS[i % TROUSERS.size()]), i)
		m += 0.75 + 0.35 * (i % 3)


## One of the crowd: seen over a rail from a moving car, so legs are one block.
static func _fan(st: SurfaceTool, xf: Transform3D, shirt: Color, trousers: Color, i: int) -> void:
	_box(st, xf, Vector3(0, 0.43, 0), Vector3(0.4, 0.86, 0.24), trousers)
	_box(st, xf, Vector3(0, 1.15, 0), Vector3(0.48, 0.6, 0.28), shirt)
	_box(st, xf, Vector3(0, 1.58, 0), Vector3(0.26, 0.28, 0.26), Color("#e2b48c") if i % 4 != 1 else Color("#a8744e"))
	_box(st, xf, Vector3(0, 1.73, 0.02), Vector3(0.29, 0.1, 0.3), Color(["#4a3426", "#d8262b", "#1f1f24", "#c9a05a"][i % 4]))
	for side: float in [-1.0, 1.0]:
		if (i + int(side)) % 3 == 0:
			_box(st, xf, Vector3(0.31 * side, 1.62, 0), Vector3(0.12, 0.66, 0.14), shirt)
			_box(st, xf, Vector3(0.31 * side, 1.99, 0), Vector3(0.12, 0.12, 0.12), Color("#e2b48c"))
			if i % 6 == 1:
				_box(st, xf, Vector3(0.31 * side, 2.4, 0), Vector3(0.04, 0.9, 0.04), DARK)
				_box(st, xf, Vector3(0.31 * side + 0.32, 2.7, 0), Vector3(0.6, 0.2, 0.03), Color("#f6f3ec"))
				_box(st, xf, Vector3(0.31 * side + 0.32, 2.5, 0), Vector3(0.6, 0.2, 0.03), Color("#d8262b"))
		else:
			_box(st, xf, Vector3(0.3 * side, 1.14, 0), Vector3(0.12, 0.56, 0.16), shirt)


## A string of coloured bulbs across the road at metre `m`, on two posts behind the rails.
static func add_lights(st: SurfaceTool, m: float, course: RefCounted, ground: Callable) -> void:
	var ends: Array[Vector3] = []
	for side: float in [-1.0, 1.0]:
		var r := rail_at(course, m, side)
		var p: Vector2 = r[0] + (r[1] as Vector2) * STRING_POST
		var foot := Vector3(p.x, float(ground.call(p.x, p.y)), p.y)
		var xf := Transform3D(Basis.IDENTITY, foot)
		_box(st, xf, Vector3(0, 0.2, 0), Vector3(0.6, 0.4, 0.6), Color("#e9e4d8"))
		_box(st, xf, Vector3(0, STRING_H * 0.5, 0), Vector3(0.14, STRING_H, 0.14), DARK)
		ends.append(foot + Vector3.UP * STRING_H)
	var n := maxi(4, roundi(ends[0].distance_to(ends[1]) / BULB_STEP))
	var last := ends[0]
	for i in range(1, n + 1):
		var u := float(i) / n
		var p := ends[0].lerp(ends[1], u) - Vector3.UP * (STRING_H - STRING_LOW) * 4.0 * u * (1.0 - u)
		Props.beam(st, last, p, 0.05, 0.05, DARK)
		if i < n:
			Props.obox(st, p - Vector3.UP * 0.17, Basis.IDENTITY, Vector3(0.22, 0.26, 0.22), Color(BULBS[i % BULBS.size()]), Models.LIT_SIGN)
		last = p
