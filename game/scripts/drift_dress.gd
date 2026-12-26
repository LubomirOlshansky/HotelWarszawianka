extends RefCounted
## What makes each of the stadium's tracks its own (docs/plans/2026-12-26-drift-tracks.md), read from its
## `game/data/drift_tracks.json` row by drift_line.gd: the painted road (Wisła's blue water, Agrafka's steel wire, Patelnia's
## black pan), the yellow arrows before each bend, and the things standing on the floor. Static: `paint` and `dress` add
## to the floor's one mesh (drift_stadium.gd `floor_mesh`, no draw call), `posts` and `boxes` are what of it is solid
## (drift_yard.gd), `items` every footprint (check_drift V9).
## Things: [kind, x, z, turn°]. "egg" the yolk in the pan, "date" somebody with flowers under the clock (at Metro Centrum's
## Patelnia everybody waits for somebody), "pigeons" who don't care, "barge" the party boat, "barrel" what a hairpin goes
## round, "pin" the giant safety pin (outside the wall).

const DriftLine := preload("res://scripts/drift_line.gd")
const DriftVenue := preload("res://scripts/drift_venue.gd")
const DriftPaddock := preload("res://scripts/drift_paddock.gd")

## The road's paint lies here (m): over the floor, under the old marks and the line.
const ROAD_Y := 0.009
const EDGE_W := 0.35
const ARROW_Y := 0.017
## The arrows before a bend: three, the first ARROW_FROM m before it.
const ARROW_FROM := 10.5
const ARROW_STEP := 5.0
const ARROW := Color("#ffc928")
## Where a second lap's line is yellow the arrows are white: yellow means "next time round" there.
const ARROW_FIRST := Color("#f1ede4")
## A bridge over Wisła: a flat band across the river, this wide (m), where its bend begins.
const BRIDGE_W := 5.0
const BRIDGE := Color("#8f8a80")
const ARROW_W := 1.7
## A solid arrowhead's half length along the road (m): long, because the camera behind the car sees it squashed.
const ARROW_L := 1.9

const GRASS := Color("#4f7d3c")
const SAND := Color("#d8c084")
const YOLK := Color("#ffb01f")
const EGG_WHITE := Color("#f6f3ea")
const STEEL := Color("#b9c0c9")
const PAN := Color("#1b1c20")
const HULL := Color("#24507c")
const DECK := Color("#c79a63")
const LAMP := Color("#ffd98a")
const RED := Color("#d23a35")
const WHITE := Color("#f1ede4")
const PIGEON := Color("#8d929c")
const DARK := Color("#23252b")
## The nappy pin's clasp.
const BABY_PINK := Color("#f29ab8")
const COAT := Color("#2f6f8e")

## The barge's half size, the barrel's and the yolk's radius (m).
const BARGE := Vector2(2.1, 6.0)
const BARREL_R := 1.1
## The pan's handle (m).
const HANDLE := 30.0
const YOLK_R := 3.0


## An island's ground: grass, Wisła's sandbank, or the middle of the pan.
static func soil(isl: Array) -> Color:
	return {"sand": SAND, "pan": PAN.lightened(0.07)}.get(str(isl[4]) if isl.size() > 4 else "", GRASS)


## The road under the line and the pan's black iron: before the marks and the line, which lie on it.
static func paint(st: SurfaceTool, ln: RefCounted, glow: float) -> void:
	for p: Array in ln.pans:
		_pan(st, Vector2(float(p[0]), float(p[1])), float(p[2]), glow)
	if not ln.road.is_empty():
		var half := float(ln.road.get("half", 4.0))
		# The edges lie under the road: where it crosses itself they stop.
		var body := Color(str(ln.road.get("colour", "#3b3d42")))
		var edge := Color(str(ln.road.get("edge", "#ffffff")))
		_band(st, ln, -half, half, ROAD_Y, body, glow)
		_band(st, ln, half, half + EDGE_W, ROAD_Y - 0.003, edge, glow * 2.0)
		_band(st, ln, -half - EDGE_W, -half, ROAD_Y - 0.003, edge, glow * 2.0)
	for m: Array in ln.marks:
		var s := float(ln.segments[int(m[0])]["s0"])
		var half := float(ln.road.get("half", 4.0)) + 3.2
		_across(st, ln, s, BRIDGE_W, half, ROAD_Y + 0.003, BRIDGE, glow)
		for side: float in [-1.0, 1.0]:
			_across(st, ln, s + side * (BRIDGE_W * 0.5 - 0.3), 0.5, half, ROAD_Y + 0.006, WHITE, glow * 2.0)
	_arrows(st, ln)


## A band across the line at `s`, `wide` m along it and `half` m to each side.
static func _across(st: SurfaceTool, ln: RefCounted, s: float, wide: float, half: float, y: float, col: Color, glow: float) -> void:
	var c: Vector2 = ln.at(s)
	var f := DriftLine.dir(ln.yaw_at(s)) * wide * 0.5
	var l := DriftLine.left(ln.yaw_at(s)) * half
	DriftVenue.lit_quad(st, [_v(c - f - l, y), _v(c - f + l, y), _v(c + f + l, y), _v(c + f - l, y)], Vector3.UP, col, glow)


static func _band(st: SurfaceTool, ln: RefCounted, a: float, b: float, y: float, col: Color, glow: float) -> void:
	var s := 0.0
	while s < ln.length - 0.01:
		var s2 := minf(s + 1.5, ln.length)
		var l0 := DriftLine.left(ln.yaw_at(s))
		var l1 := DriftLine.left(ln.yaw_at(s2))
		var p0: Vector2 = ln.at(s)
		var p1: Vector2 = ln.at(s2)
		DriftVenue.lit_quad(st, [_v(p0 + l0 * a, y), _v(p0 + l0 * b, y), _v(p1 + l1 * b, y), _v(p1 + l1 * a, y)], Vector3.UP, col, glow)
		s = s2


## Arrows on the road, pointing the way the next bend goes: before a bend that turns another way than the last.
static func _arrows(st: SurfaceTool, ln: RefCounted) -> void:
	var last := 0
	for i: int in ln.bends:
		var bend: Dictionary = ln.segments[i]
		var way := int(bend["sign"])
		if way == last:
			continue
		last = way
		for k in 3:
			var s := float(bend["s0"]) - ARROW_FROM + k * ARROW_STEP
			if s < 1.5:
				continue
			var c: Vector2 = ln.at(s)
			var fwd := DriftLine.dir(ln.yaw_at(s))
			var side := DriftLine.left(ln.yaw_at(s)) * way
			var tip := c + side * ARROW_W
			var back := c - side * ARROW_W
			DriftVenue.lit_quad(st, [_v(tip, ARROW_Y), _v(back - fwd * ARROW_L, ARROW_Y), _v(back, ARROW_Y), _v(back + fwd * ARROW_L, ARROW_Y)], Vector3.UP, ARROW if ln.second < 0 else ARROW_FIRST, 1.2)


static func _pan(st: SurfaceTool, c: Vector2, r: float, glow: float) -> void:
	# The handle, out to the left, with the hole it hangs by.
	var end := c.x - r - HANDLE
	for half: float in [3.6, 3.0]:
		var y := ROAD_Y - (0.003 if half > 3.3 else 0.0)
		DriftVenue.lit_quad(st, [_v(Vector2(c.x - r, c.y - half), y), _v(Vector2(end, c.y - half), y), _v(Vector2(end, c.y + half), y), _v(Vector2(c.x - r, c.y + half), y)],
				Vector3.UP, STEEL if half > 3.3 else PAN, glow)
		end += 0.6
	DriftVenue.lit_quad(st, [_v(Vector2(end + 1.0, c.y - 0.9), ROAD_Y + 0.003), _v(Vector2(end + 5.0, c.y - 0.9), ROAD_Y + 0.003), _v(Vector2(end + 5.0, c.y + 0.9), ROAD_Y + 0.003), _v(Vector2(end + 1.0, c.y + 0.9), ROAD_Y + 0.003)],
			Vector3.UP, STEEL, glow * 2.0)
	var n := 56
	for i in n:
		var e0 := Vector2.from_angle(TAU * i / n)
		var e1 := Vector2.from_angle(TAU * (i + 1) / n)
		DriftVenue.lit_quad(st, [_v(c, ROAD_Y), _v(c + e0 * r, ROAD_Y), _v(c + e1 * r, ROAD_Y), _v(c + e1 * 0.01, ROAD_Y)], Vector3.UP, PAN, glow)
		DriftVenue.lit_quad(st, [_v(c + e0 * r, ROAD_Y), _v(c + e0 * (r + 0.9), ROAD_Y), _v(c + e1 * (r + 0.9), ROAD_Y), _v(c + e1 * r, ROAD_Y)], Vector3.UP, STEEL, glow * 2.0)


static func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


# --- the things ------------------------------------------------------------------------------------

static func dress(st: SurfaceTool, ln: RefCounted, glow: float) -> void:
	for t: Array in ln.things:
		var at := Vector2(float(t[1]), float(t[2]))
		var yaw := deg_to_rad(float(t[3])) if t.size() > 3 else 0.0
		match str(t[0]):
			"egg": _egg(st, at, glow)
			"date": _date(st, at, yaw, glow)
			"pigeons": _pigeons(st, at, glow)
			"barge": _barge(st, at, yaw, glow)
			"barrel": _barrel(st, at, glow)
			"pin": _pin(st, at, glow)


## The egg: its white lies on the pan in a wavy rim, the yolk stands up out of it.
static func _egg(st: SurfaceTool, c: Vector2, glow: float) -> void:
	var n := 30
	var rim := func(i: int) -> Vector2:
		var a := TAU * i / n
		return c + Vector2.from_angle(a) * (6.1 + 0.9 * sin(a * 3.0 + 0.6) + 0.5 * sin(a * 5.0))
	for i in n:
		DriftVenue.lit_quad(st, [_v(c, 0.03), _v(rim.call(i), 0.03), _v(rim.call(i + 1), 0.03), _v(c.lerp(rim.call(i + 1), 0.001), 0.03)], Vector3.UP, EGG_WHITE, glow * 2.0)
	var rings := [Vector2(1.0, 0.03), Vector2(0.94, 1.2), Vector2(0.64, 2.2), Vector2(0.02, 2.6)]
	for k in 3:
		for i in 14:
			var e0 := Vector2.from_angle(TAU * i / 14.0) * YOLK_R
			var e1 := Vector2.from_angle(TAU * (i + 1) / 14.0) * YOLK_R
			var a: Vector2 = rings[k]
			var b: Vector2 = rings[k + 1]
			var mid := (e0 + e1).normalized()
			DriftVenue.lit_quad(st, [_v(c + e0 * a.x, a.y), _v(c + e1 * a.x, a.y), _v(c + e1 * b.x, b.y), _v(c + e0 * b.x, b.y)],
					Vector3(mid.x, 0.35 + 0.7 * k, mid.y).normalized(), YOLK.lightened(0.12 * k), glow * 2.0)


## The clock everybody meets under, and somebody with flowers who has been there a while.
static func _date(st: SurfaceTool, c: Vector2, yaw: float, glow: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var o := _v(c, 0.0)
	DriftVenue.lit_box(st, o + Vector3(0, 1.9, 0), Vector3(0.22, 3.8, 0.22), yaw, DARK, glow)
	DriftVenue.lit_box(st, o + Vector3(0, 4.3, 0), Vector3(1.5, 1.5, 0.4), yaw, DARK, glow)
	for face: float in [-1.0, 1.0]:
		var f := o + Vector3(0, 4.3, 0) + b * Vector3(0, 0, 0.21 * face)
		DriftVenue.lit_box(st, f, Vector3(1.24, 1.24, 0.03), yaw, EGG_WHITE, 1.4)
		DriftVenue.lit_box(st, f + b * Vector3(0, 0.2, 0.03 * face), Vector3(0.1, 0.5, 0.03), yaw, DARK, 0.0)
		DriftVenue.lit_box(st, f + b * Vector3(0.16, 0, 0.03 * face), Vector3(0.4, 0.1, 0.03), yaw, DARK, 0.0)
	var p := c + Vector2((b * Vector3(1.5, 0, 0)).x, (b * Vector3(1.5, 0, 0)).z)
	DriftPaddock._person(st, p, yaw, COAT, glow)
	var hand := _v(p, 1.25) + b * Vector3(0.1, 0, 0.42)
	DriftVenue.lit_box(st, hand, Vector3(0.12, 0.5, 0.12), yaw, Color("#3f8a4a"), glow)
	for k in 5:
		DriftVenue.lit_box(st, hand + b * Vector3(0.16 * cos(k * 1.26), 0.34 + 0.06 * (k % 2), 0.16 * sin(k * 1.26)), Vector3.ONE * 0.17, yaw,
				[RED, Color("#ffd23a"), Color("#e86aa0")][k % 3], glow * 2.0)


static func _pigeons(st: SurfaceTool, c: Vector2, glow: float) -> void:
	for k in 12:
		var p := c + Vector2.from_angle(k * 2.4) * (0.5 + 0.55 * sqrt(k)) * 1.15
		var yaw := k * 1.7
		var head := Basis(Vector3.UP, yaw) * Vector3(0, 0, -0.24)
		var col := PIGEON if k % 4 != 0 else Color("#d9d9d6")
		DriftVenue.lit_box(st, _v(p, 0.22), Vector3(0.2, 0.2, 0.42), yaw, col, glow)
		DriftVenue.lit_box(st, _v(p, 0.4 if k % 3 != 0 else 0.14) + head, Vector3(0.13, 0.17, 0.13), yaw, col.darkened(0.35), glow)


## A Vistula party barge, run aground on its sandbank: hull, deck, cabin, a string of lamps, three guests.
static func _barge(st: SurfaceTool, c: Vector2, yaw: float, glow: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var o := _v(c, 0.0)
	DriftVenue.lit_box(st, o + Vector3(0, 0.6, 0), Vector3(BARGE.x * 2.0, 1.2, BARGE.y * 2.0), yaw, HULL, glow)
	DriftVenue.lit_box(st, o + Vector3(0, 1.0, 0), Vector3(BARGE.x * 2.0 + 0.06, 0.22, BARGE.y * 2.0 + 0.06), yaw, WHITE, glow)
	DriftVenue.lit_box(st, o + Vector3(0, 1.23, 0), Vector3(BARGE.x * 2.0 - 0.3, 0.06, BARGE.y * 2.0 - 0.3), yaw, DECK, glow)
	DriftVenue.lit_box(st, o + b * Vector3(0, 2.2, 3.4), Vector3(3.0, 1.9, 3.8), yaw, WHITE, glow)
	DriftVenue.lit_box(st, o + b * Vector3(0, 2.35, 3.4), Vector3(3.06, 0.7, 3.2), yaw, LAMP, 1.3)
	DriftVenue.lit_box(st, o + b * Vector3(0, 3.25, 3.4), Vector3(3.4, 0.2, 4.2), yaw, RED, glow)
	# The mast, so the barge shows over the bend: a red and white pennant and lamps down to both ends.
	var top := o + b * Vector3(0, 8.2, 1.0)
	DriftVenue.lit_box(st, o + b * Vector3(0, 4.7, 1.0), Vector3(0.18, 7.0, 0.18), yaw, WHITE, glow)
	DriftVenue.lit_box(st, top + b * Vector3(0, -0.3, -0.95), Vector3(0.08, 0.6, 1.8), yaw, WHITE, glow * 2.0)
	DriftVenue.lit_box(st, top + b * Vector3(0, -0.9, -0.95), Vector3(0.08, 0.6, 1.8), yaw, RED, glow * 2.0)
	for end: Vector3 in [Vector3(0, 1.4, -5.8), Vector3(0, 3.4, 5.4)]:
		for k in range(1, 7):
			DriftVenue.lit_box(st, top.lerp(o + b * end, k / 7.0), Vector3.ONE * 0.26, yaw, LAMP, 2.0)
	for z: float in [-5.4, 1.4]:
		for x: float in [-1.8, 1.8]:
			DriftVenue.lit_box(st, o + b * Vector3(x, 2.5, z), Vector3(0.1, 2.6, 0.1), yaw, DARK, glow)
	for x: float in [-1.8, 1.8]:
		for k in 8:
			var sag := absf(k - 3.5) / 3.5
			DriftVenue.lit_box(st, o + b * Vector3(x, 3.3 + 0.45 * sag * sag, -5.4 + 6.8 * k / 7.0), Vector3.ONE * 0.2, yaw, LAMP, 2.0)
	for k in 3:
		var g := o + b * Vector3([-0.9, 0.5, 0.9][k], 1.26, [-3.6, -2.2, -0.4][k])
		DriftVenue.lit_box(st, g + Vector3(0, 0.75, 0), Vector3(0.5, 1.5, 0.3), yaw + k, [COAT, RED, Color("#ffd23a")][k], glow)
		DriftVenue.lit_box(st, g + Vector3(0, 1.65, 0), Vector3(0.26, 0.28, 0.26), yaw + k, DriftPaddock.SKIN, glow)


static func _barrel(st: SurfaceTool, c: Vector2, glow: float) -> void:
	for k in 4:
		DriftVenue.lit_prism(st, _v(c, 0.5 * k), BARREL_R, 0.5, 12, RED if k % 2 == 0 else WHITE, WHITE, glow * 2.0)


## The giant safety pin lying along the wall: two wires, the coil at one end, the clasp at the other.
static func _pin(st: SurfaceTool, c: Vector2, glow: float) -> void:
	var low := _v(c, 1.6)
	var high := _v(c, 6.0)
	var w := 0.95
	var z := Vector3(0, 0, 1)
	DriftPaddock._bar(st, low - z * 11.0, low + z * 11.5, w, STEEL, glow * 2.0)
	DriftPaddock._bar(st, high - z * 11.0, high + z * 11.5 - Vector3(0, 0.6, 0), w, STEEL, glow * 2.0)
	var mid := (low + high) * 0.5 - z * 11.0
	var r := (high.y - low.y) * 0.5
	for i in 10:
		var a := PI * 0.5 + PI * i / 10.0
		var b := PI * 0.5 + PI * (i + 1) / 10.0
		DriftPaddock._bar(st, mid + Vector3(0, sin(a), cos(a)) * r, mid + Vector3(0, sin(b), cos(b)) * r, w, STEEL, glow * 2.0)
	DriftVenue.lit_box(st, (low + high) * 0.5 + z * 12.2, Vector3(1.3, 6.2, 4.2), 0.0, BABY_PINK, glow * 2.0)


# --- what of it is solid, where it stands ------------------------------------------------------------

## [centre, radius] of the round solid things.
static func posts(ln: RefCounted) -> Array:
	var out: Array = []
	for t: Array in ln.things:
		var r := float({"egg": YOLK_R, "barrel": BARREL_R, "date": 0.4}.get(str(t[0]), 0.0))
		if r > 0.0:
			out.append([Vector2(float(t[1]), float(t[2])), r])
	return out


## [centre, half size, turn] of the solid boxes.
static func boxes(ln: RefCounted) -> Array:
	var out: Array = []
	for t: Array in ln.things:
		if str(t[0]) == "barge":
			out.append([Vector2(float(t[1]), float(t[2])), BARGE, deg_to_rad(float(t[3]))])
	return out


## [centre, radius, height, name] of everything, for check_drift V9.
static func items(ln: RefCounted) -> Array:
	var out: Array = []
	for t: Array in ln.things:
		var c := Vector2(float(t[1]), float(t[2]))
		if str(t[0]) == "pin":
			for k in 5:
				out.append([c + Vector2(0, -13.0 + 6.6 * k), 0.6, 6.5, "pin"])
		else:
			out.append([c, float({"egg": YOLK_R, "barrel": BARREL_R, "barge": BARGE.y, "date": 2.0, "pigeons": 2.6}.get(str(t[0]), 1.0)), 3.0, str(t[0])])
	return out
