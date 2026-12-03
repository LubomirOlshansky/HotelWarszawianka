extends RefCounted
## Floor 45's look for the office-chair race (docs/design/chair-race.md 13.2 B, PR 2c; 13.10 the look
## upgrade, F's target picture and Astra's critique of 2026-12-02): the room, drawn once a race into the
## static layer's texture (chair_match.gd `_bake_track`), and the lookup of the sprite sheets the movers
## are stamped from.
##
## The view (13.10): a 3/4 projection. The floor is drawn `zoom` px a metre across and DEPTH (0.75) of
## that into the room, north up; heights rise up the screen at HEIGHT x zoom px a metre (true 3/4 at
## sin a = 0.75, drawn 1.25x taller), so walls, desks, the lift core and the riders show their fronts.
## The same projection is chair_match.gd's `_px` and tools/chair_art_sheets.py's ray caster, which drew
## every sprite with a heading, a pose or a footprint (riders.png, fans.png, props.png, fx.png) and the
## floor tiles, the skyline and the city below (game/art/chair_race/, their rects and pivots in
## data/chair_art.json): original art, one palette (pixel_kit.gd's tokens), one light from the upper
## left, a dark outline.
##
## The bake (top to bottom): the city 180 m below and the horizon from floor 45 (Warsaw by the hour, the
## Palace of Culture framed once in the north glass); the plate's navy weave carpet; the track's lighter
## carpet with two-tone tape on the walls (the drawn edge is the wall), the chequered line and the gold
## chevron pads; the window walls (tall glass on the north faces with mullions, a header and a sill,
## the gold GOLDMEN SNACKS sign on its own panel lit from above; posts on the east and west faces; a
## low parapet on the south ones); then the props of the track's `dress` list (chair_race.json, so a
## track is dressed by data) by their foot, so a lower prop's front covers what stands behind it:
## cubicle desks, the lift core with its doors, the green 45, the WORK HARD DRIFT HARDER plate, a
## cooler and two ficuses; the lift bank, printers, plants, the coffee bar (dark shelf, bright cup
## stack, the silver machine, the fridge), stools, the cake table and the glass meeting rooms (an oval
## table and chairs seen through the glass, one diagonal reflection, a door handle, the sign).
##
## The crowd: every coworker of the dress (desks, the bar's stools, the meeting rooms) is kept in
## `crowd` (where it sits in metres, its waist's height, its band, look and facing); chair_match.gd
## stamps each one live from fans.png (idle, cheer, clap, point, slump), so nothing baked hides under.
##
## Cost: drawn once a race (the bake's ms printed by chair_match.gd with `--chairs-log`): a floor of
## about 1520 x 812 px on the tour (4.9 MiB RGBA8) plus the minimap's strip; the sheets are about
## 3.3 MiB of RGBA8 textures together (riders 1792 x 408, the rest small; one sky and one city tile a
## race). Nothing a frame.

const Kit := preload("res://scripts/pixel_kit.gd")
const Sim := preload("res://scripts/chair_sim.gd")

const RIDERS := preload("res://art/chair_race/riders.png")
const FANS := preload("res://art/chair_race/fans.png")
const PROPS := preload("res://art/chair_race/props.png")
const FX := preload("res://art/chair_race/fx.png")
const CARPET_TEX := preload("res://art/chair_race/carpet.png")
const LANE_TEX := preload("res://art/chair_race/lane.png")
const TILES_TEX := preload("res://art/chair_race/tiles.png")
const ROOM_TEX := preload("res://art/chair_race/room.png")
const META := "res://data/chair_art.json"

## The projection: depth into the room per px across, height per px across (true 3/4 x 1.25).
const DEPTH := 0.75
const HEIGHT := 0.8268
## The zoom the sheets were drawn at (px a metre across).
const BASE_Z := 20.0
## Metres of the bake past the plate: east and west (the camera's run-off), north (the window wall and
## the horizon over it) and south.
const RUN_OFF := 8.0
const SKY_M := 7.5
const SOUTH_M := 2.0
## The window wall's height (m of height) and the lift core's.
const WALL_M := 6.0
const CORE_M := 3.0
## A rider's cell and pivot (the wheel hub) and a coworker's (the waist), in sheet px.
const RW := 56
const RH := 68
const R_PIVOT := Vector2(28, 52)
const HEADINGS := 8
const POSES := 4
const FW := 32
const FH := 36
const F_PIVOT := Vector2(16, 33)
const F_POSES := ["idle", "cheer", "clap", "point", "slump"]
## The riders' rows in riders.png by id.
const LOOKS := ["you", "olek", "bozena", "brajan", "aga", "marek"]
## The minimap's sprite (HUD px): 72 x 54.
const MINI := Vector2(72, 54)

## The bake box in metres (the floor drawn), its size in px.
var box := Rect2()
var floor_px := Vector2i.ZERO
var size_px := Vector2i.ZERO
var zoom := BASE_Z
## The coworkers: {"at": Vector2 m (where it sits), "lift": m of height of its waist, "band":
## "desks"|"kitchen"|"rooms", "look": int, "face": "s"|"n"}.
var crowd: Array[Dictionary] = []
## Where the minimap's track is drawn: its box in metres and its scale (px a metre).
var mini_box := Rect2()
var mini_k := 0.0
var mini_at_px := Vector2.ZERO
## The race's looks by chair (rows of riders.png).
var looks: PackedInt32Array = []

var _pen: Kit
var _ci: CanvasItem
var _props: Dictionary = {}
var _fx: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _tr: Dictionary = {}
## The hour's sky and city tile, kept while the bake's draw list may still use them (a texture freed
## at the end of a function is dropped from the canvas).
var _sky_tex: Texture2D
var _below_tex: Texture2D

static var _meta: Dictionary = {}


static func meta() -> Dictionary:
	if _meta.is_empty():
		var f := FileAccess.open(META, FileAccess.READ)
		if f != null:
			_meta = JSON.parse_string(f.get_as_text())
	return _meta


## The box (m) a track's bake covers.
static func box_of(track_id: String) -> Rect2:
	var plate: PackedVector2Array = Sim.track(track_id)["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for p in plate:
		r = r.expand(p)
	return Rect2(r.position - Vector2(RUN_OFF, SKY_M), r.size + Vector2(RUN_OFF * 2.0, SKY_M + SOUTH_M))


## Px of height a metre at `z` px a metre across.
static func hz(z: float) -> float:
	return z * HEIGHT


## Sizes the bake for `track_id` at `z` px a metre (call before sizing the bake's viewport).
func layout(track_id: String, z: float) -> void:
	zoom = z
	box = box_of(track_id)
	floor_px = Vector2i(ceili(box.size.x * z), ceili(box.size.y * z * DEPTH))
	mini_at_px = Vector2(2, floor_px.y + 2)
	size_px = Vector2i(maxi(floor_px.x, int(MINI.x) + 4), floor_px.y + int(MINI.y) + 4)


## A sprite of props.png by name: [Rect2 region, Vector2 pivot].
func prop(name: String) -> Array:
	if _props.is_empty():
		_props = meta().get("props", {})
	var r: Array = _props.get(name, [0, 0, 0, 0, 0, 0])
	return [Rect2(r[0], r[1], r[2], r[3]), Vector2(r[4], r[5])]


## A sprite of fx.png by name: [Rect2, pivot].
func fx(name: String) -> Array:
	if _fx.is_empty():
		_fx = meta().get("fx", {})
	var r: Array = _fx.get(name, [0, 0, 0, 0, 0, 0])
	return [Rect2(r[0], r[1], r[2], r[3]), Vector2(r[4], r[5])]


## A rider's cell in riders.png: chair index `chair` (its look by the race's ids), heading 0..7 (0 east,
## clockwise on screen), pose 0..3 (rest, reach, pull, tuck).
func rider(chair: int, heading: int, pose: int) -> Rect2:
	var look := looks[chair] if chair < looks.size() else 0
	return Rect2((posmod(heading, HEADINGS) * POSES + clampi(pose, 0, POSES - 1)) * RW, look * RH, RW, RH)


## A coworker's cell in fans.png: look 0..3, pose by name, facing "s" (to us) or "n".
func fan(look: int, pose: String, face: String) -> Rect2:
	var pi := maxi(0, F_POSES.find(pose))
	var f := 1 if face == "n" else 0
	return Rect2((f * F_POSES.size() + pi) * FW, posmod(look, 4) * FH, FW, FH)


## The heading cell (0..7) for a nose angle `a` (rad, world: y south).
static func heading_of(a: float) -> int:
	return posmod(roundi(a / (PI / 4.0)), HEADINGS)


## Metres to bake px (the floor).
func _m(p: Vector2) -> Vector2:
	return Vector2((p.x - box.position.x) * zoom, (p.y - box.position.y) * zoom * DEPTH)


func _h(m: float) -> float:
	return m * hz(zoom)


## Draws the whole bake: `track_id` the sim's track and its `dress`, `hour` the clock, `words` a
## Callable(key) -> String of chair_race.json's ui, `ids` the race's chairs (their looks).
## With `ci` null it is a dry pass: the crowd and the looks are laid out, nothing is drawn.
func bake(ci: CanvasItem, track_id: String, hour: float, words: Callable, ids: PackedStringArray, _cols: Array[Color]) -> void:
	_ci = ci
	_pen = Kit.new(ci, 1.0, Vector2.ZERO)
	_rng.seed = 45
	crowd.clear()
	looks.clear()
	for i in ids.size():
		looks.append(maxi(0, LOOKS.find("you" if i == 0 else ids[i])))
	var tr := Sim.track(track_id)
	_tr = tr
	var raw: Dictionary = (Sim.table().get("tracks", {}) as Dictionary).get(track_id, {})
	var night := hour < 5.5 or hour >= 20.5
	var dusk := not night and (hour < 7.5 or hour >= 17.5)
	_outside(night, dusk)
	_plate(tr)
	_track(tr)
	_walls(tr, words, night)
	var dress: Array = raw.get("dress", [])
	var core: Rect2 = tr["core"]
	var items: Array = []
	for d: Array in dress:
		items.append(d)
	if core.size != Vector2.ZERO:
		items.append(["core", core.position.x, core.position.y])
	# Top to bottom: a prop's front covers what stands behind it.
	items.sort_custom(func(a: Array, b: Array) -> bool: return _foot(a, core) < _foot(b, core))
	var n := 0
	for d: Array in items:
		_prop(d, tr, words, n, night)
		n += 1
	if ci != null:
		_light(tr, night, dusk)
	_minimap(tr)


func _foot(d: Array, core: Rect2) -> float:
	match str(d[0]):
		"floor":
			return -1000.0
		"room":
			return float(d[2]) + float(d[4])
		"core":
			return core.end.y
		"kitchen":
			return float(d[2]) - 0.5
	return float(d[2])


func _stamp(tex: Texture2D, spr: Array, at: Vector2, lift := 0.0) -> void:
	if _ci == null:
		return
	var r: Rect2 = spr[0]
	var k := zoom / BASE_Z
	var o := (at - (spr[1] as Vector2) * k - Vector2(0, lift)).round()
	_ci.draw_texture_rect_region(tex, Rect2(o, r.size * k), r)


func _poly(pts: PackedVector2Array, col: Color, tex: Texture2D = null, tile := 64.0) -> void:
	if _ci == null:
		return
	if tex == null:
		_ci.draw_colored_polygon(pts, col)
		return
	var uv := PackedVector2Array()
	for q in pts:
		uv.append(q / tile)
	_ci.draw_colored_polygon(pts, col, uv, tex)


func _quad_px(a: Vector2, b: Vector2, up: float, col: Color) -> void:
	_poly(PackedVector2Array([a, b, b - Vector2(0, up), a - Vector2(0, up)]), col)


# --- outside: the horizon from floor 45 and the city below --------------------------------------------

func _outside(night: bool, dusk: bool) -> void:
	if _ci == null:
		return
	var w := float(size_px.x)
	var h := float(floor_px.y)
	_below_tex = load("res://art/chair_race/below_%s.png" % ("night" if night else "day"))
	_ci.draw_texture_rect(_below_tex, Rect2(0, 0, w, h), true)
	var sky_col := Kit.SKY_NIGHT if night else (Kit.SKY_DUSK if dusk else Kit.SKY_DAY)
	_pen.rect(0, 0, w, h, Color(sky_col, 0.5 if not night else 0.3))
	_pen.rect(0, 0, w, h, Color(Kit.CARPET, 0.25))
	# The horizon: the panorama's horizon about half-way up the north glass.
	_sky_tex = load("res://art/chair_race/sky_%s.png" % ("night" if night else ("dusk" if dusk else "day")))
	var sky := _sky_tex
	var sm: Dictionary = meta().get("sky", {})
	var horizon := float(sm.get("horizon", 104))
	var base := _m(Vector2(box.position.x, box.position.y + SKY_M)).y
	var y0 := roundf(base - _h(WALL_M) * 0.5 - horizon)
	var plate_mid := _m(box.get_center()).x
	var sx := clampf(float(sm.get("palace_x", 470)) - plate_mid * 0.62, 0.0, maxf(0.0, sky.get_width() - w))
	var sw := minf(w, sky.get_width())
	_ci.draw_texture_rect_region(sky, Rect2(0, y0, sw, sky.get_height()), Rect2(sx, 0, sw, sky.get_height()))
	if y0 > 0.0:
		_pen.rect(0, 0, w, y0, Color("#0a1028") if night else (Color("#3a4a8a") if dusk else Color("#6fa8dc")))


# --- the plate: the navy weave ---------------------------------------------------------------------

func _plate(tr: Dictionary) -> void:
	var plate: PackedVector2Array = tr["plate"]
	var pp := PackedVector2Array()
	for q in plate:
		pp.append(_m(q))
	_poly(pp, Color.WHITE, CARPET_TEX)


# --- the track: the lighter carpet, the tape, the line, the pads ------------------------------------

func _track(tr: Dictionary) -> void:
	if _ci == null:
		return
	var c: PackedVector2Array = tr["cx"]
	var nn: PackedVector2Array = tr["nx"]
	var hw: PackedFloat64Array = tr["hwx"]
	var cnt := int(tr["count"])
	for i in cnt:
		var j := (i + 1) % cnt
		_poly(PackedVector2Array([_m(c[i] + nn[i] * hw[i]), _m(c[j] + nn[j] * hw[j]),
				_m(c[j] - nn[j] * hw[j]), _m(c[i] - nn[i] * hw[i])]), Color.WHITE, LANE_TEX)
	# The tape on each wall: a soft dark line outside, the white tape, a grey second tone inside.
	for side: float in [1.0, -1.0]:
		var outer := PackedVector2Array()
		var tape := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in cnt + 1:
			var k := i % cnt
			outer.append(_m(c[k] + nn[k] * side * (hw[k] + 2.0 / zoom)))
			tape.append(_m(c[k] + nn[k] * side * hw[k]))
			inner.append(_m(c[k] + nn[k] * side * (hw[k] - 2.2 / zoom)))
		_ci.draw_polyline(outer, Color(Kit.VOID, 0.35), 2.0)
		_ci.draw_polyline(inner, Color(Kit.CHALK_D, 0.55), 1.0)
		_ci.draw_polyline(tape, Kit.LINE, 2.0)
	# The start line: a chequer across the track at sample 0.
	var t0 := Vector2(nn[0].y, -nn[0].x)
	var cells := maxi(2, roundi(hw[0] * 2.0 / 0.5))
	for j in cells:
		for r in 2:
			var a := c[0] - nn[0] * hw[0] + nn[0] * (hw[0] * 2.0 / cells) * j + t0 * (0.25 * r - 0.25)
			var col := Kit.LINE if (j + r) % 2 == 0 else Kit.INK
			_quad(a, t0 * 0.25, nn[0] * (hw[0] * 2.0 / cells), col)
	# The pads: three chevrons sitting in the carpet along the pad's tangent (an amber fringe, a gold
	# body, a cream tip).
	for pd: Array in tr["pads"]:
		var s0 := float(pd[0])
		var s1 := float(pd[1])
		var k := int(roundi((s0 + s1) * 0.5 / float(tr["ds"]))) % cnt
		var mid := c[k] + nn[k] * float(pd[2])
		var tg := Vector2(nn[k].y, -nn[k].x)
		var w := float(pd[3])
		for m in 3:
			var o := mid + tg * ((s1 - s0) * (m / 3.0 - 0.33))
			_chevron(o, tg, nn[k], w + 0.06, 0.62, Kit.AMBER)
			_chevron(o, tg, nn[k], w, 0.5, Kit.GOLD)
			_chevron(o + tg * 0.18, tg, nn[k], w * 0.55, 0.22, Kit.PEARL)


func _chevron(o: Vector2, tg: Vector2, n: Vector2, w: float, depth: float, col: Color) -> void:
	_ci.draw_colored_polygon(PackedVector2Array([_m(o + n * w), _m(o + tg * 0.35), _m(o - n * w),
			_m(o - n * w + tg * depth * 0.36), _m(o + tg * (0.35 + depth * 0.36)), _m(o + n * w + tg * depth * 0.36)]), col)


func _quad(a: Vector2, u: Vector2, v: Vector2, col: Color) -> void:
	_ci.draw_colored_polygon(PackedVector2Array([_m(a), _m(a + u), _m(a + u + v), _m(a + v)]), col)


# --- the window walls ------------------------------------------------------------------------------

func _walls(tr: Dictionary, words: Callable, night: bool) -> void:
	if _ci == null:
		return
	var plate: PackedVector2Array = tr["plate"]
	var wh := _h(WALL_M)
	# The longest north face carries the sign's panel.
	var sign_edge := -1
	var best := 0.0
	for i in plate.size():
		var a := plate[i]
		var b := plate[(i + 1) % plate.size()]
		if absf(a.y - b.y) < 0.01 and a.distance_to(b) > best and _inward(plate, i).y > 0.5:
			best = a.distance_to(b)
			sign_edge = i
	for i in plate.size():
		var a := plate[i]
		var b := plate[(i + 1) % plate.size()]
		var inward := _inward(plate, i)
		var pa := _m(a)
		var pb := _m(b)
		if inward.y > 0.3:
			# A tall glass face: tint, a reflection, mullions every 1.5 m, the header and the sill.
			_quad_px(pa, pb, wh, Color(Kit.GLASS_C, 0.10 if not night else 0.05))
			var n := maxi(1, int(a.distance_to(b) / 1.5))
			for k in n:
				var q0 := pa.lerp(pb, float(k) / n)
				var q1 := pa.lerp(pb, float(k + 1) / n)
				if k % 3 == 1:
					# One diagonal sheen a bay in three.
					var d := (q1 - q0) * 0.25
					_poly(PackedVector2Array([q0 + d - Vector2(0, wh * 0.15), q0 + d * 2.0 - Vector2(0, wh * 0.15),
							q0 + d * 1.2 - Vector2(0, wh * 0.85), q0 + d * 0.4 - Vector2(0, wh * 0.85)]), Color(Kit.LINE, 0.08))
			for k in n + 1:
				var q := pa.lerp(pb, float(k) / n).round()
				_pen.rect(q.x - 2, q.y - wh, 4, wh, Kit.STEEL_D)
				_pen.rect(q.x - 2, q.y - wh, 1, wh, Kit.CHROME)
			_quad_px(pa, pb, 6.0, Kit.CONCRETE_D)
			_quad_px(pa - Vector2(0, 6), pb - Vector2(0, 6), 1.0, Kit.CHROME)
			_quad_px(pa - Vector2(0, wh - 8), pb - Vector2(0, wh - 8), 10.0, Kit.SLATE_D)
			_quad_px(pa - Vector2(0, wh - 8), pb - Vector2(0, wh - 8), 1.0, Kit.STEEL_D)
			if i == sign_edge:
				_bank_sign(a, b, words, night)
		elif absf(inward.x) > 0.7:
			# East and west: the glass is edge on; its frame and the posts.
			_ci.draw_line(pa, pb, Kit.STEEL_D, 5.0)
			_ci.draw_line(pa + Vector2(inward.x * 2.0, 0), pb + Vector2(inward.x * 2.0, 0), Kit.CHROME, 1.0)
			var n := maxi(1, int(a.distance_to(b) / 1.5))
			for k in n + 1:
				var q := pa.lerp(pb, float(k) / n).round()
				_pen.rect(q.x - 2, q.y - 3, 5, 5, Kit.STEEL)
		else:
			# The near faces: a low parapet so the floor stays in view.
			_quad_px(pa, pb, 9.0, Kit.CONCRETE_D)
			_quad_px(pa - Vector2(0, 9), pb - Vector2(0, 9), 2.0, Kit.CHROME)


static func _inward(plate: PackedVector2Array, i: int) -> Vector2:
	var a := plate[i]
	var b := plate[(i + 1) % plate.size()]
	var inward := (b - a).orthogonal().normalized()
	if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + inward * 0.5, plate):
		inward = -inward
	return inward


## The bank's sign on the north wall: a dark wood panel 9 m wide, the gold name and the snack-bag mark,
## two warm spots from the header.
func _bank_sign(a: Vector2, b: Vector2, words: Callable, night: bool) -> void:
	var mid := (a + b) * 0.5
	var half := minf(4.5, a.distance_to(b) * 0.2)
	var pa := _m(mid - Vector2(half, 0))
	var pb := _m(mid + Vector2(half, 0))
	var wh := _h(WALL_M)
	_quad_px(pa, pb, wh - 2.0, Kit.WOOD_D)
	for k in range(int(pa.x) + 6, int(pb.x) - 2, 12):
		_pen.rect(k, pa.y - wh + 2, 1, wh - 8, Kit.WOOD_D.darkened(0.25))
	_quad_px(pa, pb, 6.0, Kit.SLATE_D)
	var cx := (pa.x + pb.x) * 0.5
	var top := pa.y - wh
	# The spots' light on the panel.
	for sx: float in [cx - 46.0, cx + 46.0]:
		_poly(PackedVector2Array([Vector2(sx - 4, top + 10), Vector2(sx + 4, top + 10), Vector2(sx + 26, top + wh - 12),
				Vector2(sx - 26, top + wh - 12)]), Color(Kit.AMBER_L, 0.10 if not night else 0.16))
		_pen.rect(sx - 4, top + 8, 8, 3, Kit.INK)
		_pen.rect(sx - 2, top + 11, 4, 1, Kit.AMBER_L)
	# The mark: a gold crisps bag with a pretzel (an original mark, nothing of the real firm's).
	var bx := cx - 14.0
	var by := top + 8.0
	_pen.rect(bx + 2, by, 24, 2, Kit.AMBER)
	_pen.rect(bx, by + 2, 28, 26, Kit.GOLD)
	_pen.rect(bx + 2, by + 28, 24, 2, Kit.AMBER)
	_pen.rect(bx, by + 2, 28, 2, Kit.AMBER_L)
	_pen.rect(bx + 24, by + 4, 4, 24, Kit.AMBER)
	_pen.rect(bx, by + 2, 1, 26, Kit.WOOD_D)
	_pen.rect(bx + 27, by + 2, 1, 26, Kit.WOOD_D)
	var pretzel := [".###..###.", "#...##...#", "#...##...#", "#..#..#..#", ".##....##.", "..#....#..", "..######.."]
	for ry in pretzel.size():
		var row: String = pretzel[ry]
		for rx in row.length():
			if row[rx] == "#":
				_pen.rect(bx + 4 + rx * 2, by + 8 + ry * 2, 2, 2, Kit.WOOD_D)
	var bank: Array = Sim.table().get("bank", ["", ""])
	var parts := str(bank[1]).to_upper().split(" ")
	for k in parts.size():
		_pen.text(parts[k], cx + 1, by + 37 + k * 17, Kit.WOOD_D.darkened(0.5), 2, true)
		_pen.text(parts[k], cx, by + 36 + k * 17, Kit.GOLD, 2, true)


# --- props ----------------------------------------------------------------------------------------

func _prop(d: Array, tr: Dictionary, words: Callable, n: int, night: bool) -> void:
	var m := Vector2(float(d[1]), float(d[2]))
	var at := _m(m)
	match str(d[0]):
		"desk":
			var face := str(d[3]) if d.size() > 3 else "s"
			if face == "n":
				_stamp(PROPS, prop("mchair3"), _m(m + Vector2(0, 0.75)))
			_stamp(PROPS, prop("desk_%s%d" % [face, n % 4]), at)
			_sit(m + Vector2(0, -0.8 if face == "s" else 0.7), 0.8, face, "desks")
		"core":
			_core(tr["core"], words, night)
		"lifts":
			_lifts(m)
		"printer", "cooler", "ficus", "plant", "sofa":
			_stamp(PROPS, prop(str(d[0])), at)
		"kitchen":
			_kitchen(m, words, night)
		"stool":
			_stamp(PROPS, prop("stool"), at)
			_sit(m + Vector2(0, 0.05), 0.95, "n", "kitchen")
		"table":
			_stamp(PROPS, prop("table_round"), at)
		"room":
			_room(m, Vector2(float(d[3]), float(d[4])), str(words.call(str(d[5]))) if d.size() > 5 else "", int(d[6]) if d.size() > 6 else 2)
		"floor":
			var a := _m(m)
			var b := _m(m + Vector2(float(d[3]), float(d[4])))
			_poly(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]), Color.WHITE, TILES_TEX, 32.0)
		"bar":
			_stamp(PROPS, prop("table_bar"), at)
		"poster":
			_poster(at.x, at.y - _h(1.6), str(words.call(str(d[3]))))


## A coworker sitting at `m` (m), its waist `lift` m up; kept in the crowd (drawn live).
func _sit(m: Vector2, lift: float, face: String, band: String) -> void:
	crowd.append({"at": m, "lift": lift, "band": band, "look": crowd.size() % 4, "face": face})


## The lift core: its roof (an open machine room), its front face with the lift doors, the green 45,
## the WORK HARD DRIFT HARDER plate, a cooler and two ficuses.
func _core(r: Rect2, words: Callable, night: bool) -> void:
	if _ci == null:
		return
	var p := _pen
	var ch := _h(CORE_M)
	var a := _m(r.position)
	var b := _m(r.end)
	# The roof: concrete panels, a lit rim on the light's side, the shadowed edge, vents and the lift
	# machine room.
	var rw := b.x - a.x
	var rh := b.y - a.y
	p.rect(a.x, a.y - ch, rw, rh, Kit.SLATE_L)
	for gx in range(int(a.x) + 40, int(b.x) - 4, 40):
		p.rect(gx, a.y - ch + 4, 1, rh - 8, Kit.SLATE_D)
	for gy in range(int(a.y - ch) + 30, int(b.y - ch) - 4, 30):
		p.rect(a.x + 4, gy, rw - 8, 1, Kit.SLATE_D)
	# A cable tray and two rooftop units catch the window light.
	p.rect(a.x + 12, a.y - ch + rh - 26, rw - 24, 3, Kit.STEEL_D)
	p.rect(a.x, a.y - ch, rw, 3, Kit.CONCRETE)
	p.rect(a.x, a.y - ch, 3, rh, Kit.CONCRETE)
	p.rect(a.x, a.y - ch, rw, 1, Kit.CHROME)
	p.rect(b.x - 3, a.y - ch + 3, 3, rh - 3, Kit.STEEL_D)
	var mx := (a.x + b.x) * 0.5
	for k in 4:
		var vx := a.x + 24 + k * (b.x - a.x - 72) / 3.0
		p.rect(vx, a.y - ch + 16, 24, 14, Kit.STEEL_D)
		p.rect(vx + 2, a.y - ch + 18, 20, 2, Kit.STEEL)
		p.rect(vx + 2, a.y - ch + 23, 20, 2, Kit.STEEL)
		p.rect(vx, a.y - ch + 30, 24, 2, Kit.VOID)
	# The machine room: its own little box with a front and a roof.
	var my := a.y - ch + rh * 0.55
	p.rect(mx - 50, my - 40, 100, 30, Kit.CONCRETE)
	p.rect(mx - 50, my - 40, 100, 2, Kit.CHROME)
	p.rect(mx - 50, my - 10, 100, 26, Kit.STEEL)
	p.rect(mx - 50, my - 10, 100, 1, Kit.CHROME)
	for k in 7:
		p.rect(mx - 44 + k * 13, my - 6, 7, 18, Kit.STEEL_D)
	p.rect(mx - 50, my + 16, 100, 3, Color(Kit.VOID, 0.35))
	# The front face.
	var fy := b.y - ch
	p.rect(a.x, fy, b.x - a.x, ch, Kit.CONCRETE)
	p.rect(a.x, fy, b.x - a.x, 2, Kit.CHROME)
	p.rect(a.x, fy + 2, b.x - a.x, 2, Kit.CONCRETE.lightened(0.1))
	p.rect(a.x, b.y - 4, b.x - a.x, 4, Kit.CONCRETE_D)
	for k in range(int(a.x) + 30, int(b.x) - 8, 40):
		p.rect(k, fy + 4, 1, ch - 8, Kit.CONCRETE_D)
	# The lift: a recessed opening, brushed doors, the indicator.
	var dw := 64.0
	var dh := ch - 14.0
	var dx := mx - dw * 0.5
	var dy := b.y - dh
	p.rect(dx - 6, dy - 4, dw + 12, dh + 4, Kit.STEEL_D)
	p.rect(dx - 4, dy - 2, dw + 8, dh + 2, Kit.SLATE_D)
	for k in 2:
		var lx := dx + k * (dw * 0.5 + 1)
		p.rect(lx, dy, dw * 0.5 - 1, dh, Kit.CHROME)
		for s in range(2, int(dw * 0.5) - 2, 3):
			p.rect(lx + s, dy + 1, 1, dh - 2, Kit.STEEL)
		p.rect(lx, dy, dw * 0.5 - 1, 1, Kit.LINE)
		p.rect(lx + (dw * 0.5 - 3 if k == 0 else 0), dy, 2, dh, Kit.STEEL_D)
	p.rect(mx - 18, fy + 2, 36, 11, Kit.INK)
	p.frame(mx - 18, fy + 2, 36, 11, Kit.STEEL_D)
	p.text("45", mx, fy + 4, Kit.GO, 1, true)
	p.rect(mx - 15, fy + 6, 3, 1, Kit.GO)
	p.rect(mx - 14, fy + 5, 1, 3, Kit.GO)
	p.rect(mx + 12, fy + 6, 3, 1, Kit.GO)
	p.rect(mx + 13, fy + 5, 1, 3, Kit.GO)
	p.rect(dx + dw + 10, dy + 14, 5, 9, Kit.STEEL_D)
	p.px(dx + dw + 12, dy + 16, Kit.AMBER_L)
	p.px(dx + dw + 12, dy + 20, Kit.AMBER_L)
	# The plate beside the doors: brushed steel, dark capitals, two rows.
	var w1 := str(words.call("plate_1"))
	var w2 := str(words.call("plate_2"))
	var pw := maxf(Kit.text_w(w1), Kit.text_w(w2)) + 10.0
	var px_ := dx + dw + 24.0
	var py := fy + 12.0
	p.rect(px_ + 1, py + 1, pw, 24, Kit.CONCRETE_D)
	p.rect(px_, py, pw, 24, Kit.CHROME)
	p.frame(px_, py, pw, 24, Kit.STEEL_D)
	p.text(w1, px_ + pw * 0.5, py + 3, Kit.INK, 1, true)
	p.text(w2, px_ + pw * 0.5, py + 13, Kit.CUP_D, 1, true)
	# The posters further out, the cooler and the ficuses by the door.
	var t1 := str(words.call("poster_1"))
	var t2 := str(words.call("poster_2"))
	_poster(a.x + 18, fy + 10, t1)
	_poster(b.x - 18 - _poster_w(t2), fy + 10, t2, true)
	_stamp(PROPS, prop("cooler"), Vector2(dx - 22, b.y + 2))
	_stamp(PROPS, prop("ficus"), Vector2(dx - 44, b.y + 3))
	_stamp(PROPS, prop("ficus"), Vector2(px_ + pw + 16, b.y + 3))


static func _poster_w(text: String) -> float:
	var w := 6.0
	for l in text.split("\n"):
		w = maxf(w, Kit.text_w(l) + 6.0)
	return w


func _poster(x: float, y: float, text: String, gold := false) -> void:
	var p := _pen
	var lines := text.split("\n")
	var w := _poster_w(text)
	var h := lines.size() * 9.0 + 4.0
	p.rect(x + 1, y + 1, w, h, Color(Kit.VOID, 0.4))
	p.rect(x, y, w, h, Kit.GOLD if gold else Kit.COBALT_D)
	p.frame(x, y, w, h, Kit.LINE if not gold else Kit.WOOD_D)
	for k in lines.size():
		p.text(lines[k], x + w * 0.5, y + k * 9.0, Kit.INK if gold else Kit.LINE, 1, true)


## The lobby's lift bank (where the person steps out, PR 2b): a steel block 4 m wide, two chrome doors
## on its front, the floor counter (45) over each.
func _lifts(m: Vector2) -> void:
	if _ci == null:
		return
	var p := _pen
	var at := _m(m)
	var x := at.x
	var y := at.y
	var w := 4.0 * zoom
	var h := _h(3.2)
	var depth := 1.6 * zoom * DEPTH
	p.rect(x, y - h - depth, w, depth, Kit.STEEL_D)
	p.rect(x, y - h - depth, w, 2, Kit.STEEL)
	p.rect(x, y - h, w, h, Kit.STEEL)
	p.rect(x, y - h, w, 2, Kit.CHROME)
	for k in 2:
		var dx := x + 8 + k * (w * 0.5)
		var dw := w * 0.5 - 16
		p.rect(dx - 2, y - h + 12, dw + 4, h - 12, Kit.SLATE_D)
		p.rect(dx, y - h + 14, dw, h - 14, Kit.CHROME)
		for s in range(2, int(dw) - 1, 3):
			p.rect(dx + s, y - h + 15, 1, h - 16, Kit.STEEL)
		p.rect(dx + dw * 0.5 - 1, y - h + 14, 2, h - 14, Kit.STEEL_D)
		p.rect(dx + dw * 0.5 - 9, y - h + 3, 18, 8, Kit.INK)
		p.text("45", dx + dw * 0.5, y - h + 3, Kit.GO, 1, true)


## The coffee bar (8 m): the back wall with a dark shelf of bright cups and the KAWA sign, the counter
## (its top and front), the silver machine, a fruit bowl, the fridge at the end.
func _kitchen(m: Vector2, words: Callable, night: bool) -> void:
	if _ci == null:
		return
	var p := _pen
	var w := 8.0 * zoom
	var back := _m(m + Vector2(0, -0.8))
	var front := _m(m)
	var ctop := _h(0.95)
	var wall := _h(2.4)
	# The back wall: dark tiles, the shelf, the cup stack.
	p.rect(back.x, back.y - wall, w, wall, Kit.SLATE_L)
	for k in range(0, int(w), 10):
		p.rect(back.x + k, back.y - wall, 1, wall, Kit.SLATE_D)
	for k in range(0, int(wall), 8):
		p.rect(back.x, back.y - wall + k, w, 1, Kit.SLATE_D)
	p.rect(back.x + 40, back.y - wall + 14, 64, 3, Kit.WOOD)
	p.rect(back.x + 40, back.y - wall + 30, 64, 3, Kit.WOOD)
	for k in 9:
		var cx := back.x + 42 + k * 7
		p.rect(cx, back.y - wall + 8, 5, 6, Kit.LINE)
		p.rect(cx, back.y - wall + 8, 5, 1, Kit.PEARL)
		p.rect(cx + 4, back.y - wall + 9, 1, 5, Kit.CHALK_D)
		if k % 3 != 1:
			p.rect(cx, back.y - wall + 24, 5, 6, [Kit.CUP, Kit.GOLD, Kit.COBALT_L][k % 3])
	# The sign.
	var sign := "KAWA"
	p.rect(back.x + 106, back.y - wall + 6, 30, 22, Kit.INK)
	p.frame(back.x + 106, back.y - wall + 6, 30, 22, Kit.AMBER)
	p.text(sign, back.x + 121, back.y - wall + 9, Kit.AMBER, 1, true)
	p.text("24/7", back.x + 121, back.y - wall + 18, Kit.AMBER_L, 1, true)
	# The counter: its top, its front, the light on its edge.
	p.rect(front.x, back.y - ctop, w, front.y - back.y, Kit.WOOD_L)
	p.rect(front.x, back.y - ctop, w, 1, Kit.PEARL)
	p.rect(front.x, front.y - ctop, w, ctop, Kit.WOOD_D)
	p.rect(front.x, front.y - ctop, w, 2, Kit.WOOD)
	for k in range(12, int(w) - 8, 28):
		p.rect(front.x + k, front.y - ctop + 6, 16, 1, Kit.WOOD.darkened(0.2))
	if night:
		p.rect(front.x, front.y - ctop - 1, w, 1, Kit.AMBER_L)
	# The machine, the cups by it, a fruit bowl, the fridge.
	_stamp(PROPS, prop("espresso"), _m(m + Vector2(1.2, -0.4)), ctop)
	for k in 3:
		p.rect(front.x + 44 + k * 5, back.y - ctop + 2, 4, 4, Kit.LINE)
	p.rect(front.x + 90, back.y - ctop + 3, 14, 4, Kit.WOOD)
	p.px(front.x + 93, back.y - ctop + 2, Kit.TOMATO)
	p.px(front.x + 97, back.y - ctop + 2, Kit.LETTUCE)
	p.px(front.x + 100, back.y - ctop + 2, Kit.FRIES)
	_stamp(PROPS, prop("fridge"), _m(m + Vector2(7.4, -0.35)))


## A glass meeting room `size` m from `m` (its top-left): its floor, the back wall's whiteboard, the oval
## table and chairs, `people` coworkers at it (the crowd), the glass and the sign.
func _room(m: Vector2, size: Vector2, sign: String, people: int) -> void:
	var a := _m(m)
	var b := _m(m + size)
	var back := _h(1.0)
	var glass := _h(2.2)
	var mid := m + Vector2(size.x * 0.5, size.y * 0.5)
	if _ci != null:
		_poly(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]), Color.WHITE, ROOM_TEX, 32.0)
		# The back: a low wall with the whiteboard and a chart going up.
		_pen.rect(a.x, a.y - back, b.x - a.x, back, Kit.SLATE_L)
		_pen.rect(a.x, a.y - back, b.x - a.x, 2, Kit.STEEL)
		var wx := a.x + 14.0
		_pen.rect(wx, a.y - back + 2, 40, back - 4, Kit.LINE)
		_pen.rect(wx + 4, a.y - 6, 4, 3, Kit.ALERT)
		_pen.rect(wx + 11, a.y - 9, 4, 6, Kit.COBALT)
		_pen.rect(wx + 18, a.y - 12, 4, 9, Kit.GO)
		_pen.rect(wx + 25, a.y - 15, 4, 12, Kit.GOLD)
		# Chairs behind the table, the table, chairs in front.
		for k in 3:
			_stamp(PROPS, prop("mchair1"), _m(mid + Vector2(-2.2 + k * 2.2, -1.25)))
	var seats: Array = []
	for k in people:
		seats.append(mid + Vector2(-2.2 + k * 4.4 / maxf(1.0, people - 1), -1.15) if people > 1 else mid + Vector2(0, -1.15))
	for s: Vector2 in seats:
		_sit(s, 0.9, "s", "rooms")
	if _ci != null:
		_stamp(PROPS, prop("table_oval"), _m(mid))
		for k in 2:
			_stamp(PROPS, prop("mchair3"), _m(mid + Vector2(-1.4 + k * 2.8, 1.35)))
		# The glass: the side frames, the front pane with mullions, a door with its handle, one sheen.
		_quad_px(Vector2(a.x, b.y), b, glass, Color(Kit.GLASS_C, 0.14))
		_pen.rect(a.x, a.y - back, 3, b.y - a.y + back, Kit.SLATE_D)
		_pen.rect(b.x - 3, a.y - back, 3, b.y - a.y + back, Kit.SLATE_D)
		for k in range(0, int(b.x - a.x) + 1, 50):
			_pen.rect(a.x + k - 1, b.y - glass, 3, glass, Kit.SLATE_D)
		_pen.rect(a.x, b.y - glass, b.x - a.x, 3, Kit.SLATE_D)
		_pen.rect(a.x, b.y - 2, b.x - a.x, 2, Kit.SLATE_D)
		var door := a.x + (b.x - a.x) * 0.62
		_pen.rect(door, b.y - glass, 2, glass, Kit.STEEL_D)
		_pen.rect(door + 34, b.y - glass, 2, glass, Kit.STEEL_D)
		_pen.rect(door + 30, b.y - glass * 0.5 - 6, 2, 12, Kit.CHROME)
		var sx := a.x + (b.x - a.x) * 0.18
		_poly(PackedVector2Array([Vector2(sx, b.y - 4), Vector2(sx + 14, b.y - 4), Vector2(sx + 44, b.y - glass + 4),
				Vector2(sx + 30, b.y - glass + 4)]), Color(Kit.LINE, 0.16))
		if sign != "":
			var sw := Kit.text_w(sign) + 8.0
			_pen.rect(door - sw - 6, b.y - glass + 5, sw, 11, Kit.INK)
			_pen.text(sign, door - sw - 2, b.y - glass + 7, Kit.LINE)


## The room's light: cool daylight from the north glass, warm pools at the bar and the sign.
func _light(tr: Dictionary, night: bool, dusk: bool) -> void:
	var plate: PackedVector2Array = tr["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for q in plate:
		r = r.expand(q)
	var a := _m(r.position)
	var b := _m(r.end)
	var cool := Color(Kit.SKY_DAY, 0.07) if not night else Color(Kit.NIGHT1, 0.25)
	if dusk:
		cool = Color(Kit.SKY_DUSK, 0.06)
	# A soft band of window light along the north side, fading south in three steps.
	for k in 3:
		_pen.rect(a.x, a.y + k * 30, b.x - a.x, 30, Color(cool, cool.a * (1.0 - k * 0.3)))
	if night:
		_pen.rect(a.x, a.y, b.x - a.x, b.y - a.y, Color(Kit.NIGHT1, 0.18))


## The evacuation-plan minimap in plan view (north up): the track as a pale ribbon on a dark card, the
## core, the chequered line; MINI px in the bake under the floor.
func _minimap(tr: Dictionary) -> void:
	var plate: PackedVector2Array = tr["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for q in plate:
		r = r.expand(q)
	var k := minf((MINI.x - 12.0) / r.size.x, (MINI.y - 12.0) / r.size.y)
	mini_box = r
	mini_k = k
	if _ci == null:
		return
	var x := mini_at_px.x
	var y := mini_at_px.y
	_pen.card(x, y, MINI.x, MINI.y, Color(Kit.INK, 0.92), Kit.STEEL_D)
	_pen.rect(x + 2, y + 2, MINI.x - 4, 1, Kit.SLATE_L)
	var c: PackedVector2Array = tr["cx"]
	var line := PackedVector2Array()
	for i in range(0, c.size(), 2):
		line.append(Vector2(x, y) + mini_at(c[i]))
	line.append(line[0])
	_ci.draw_polyline(line, Kit.SLATE_L, 5.0)
	_ci.draw_polyline(line, Kit.CHALK_D, 3.0)
	_ci.draw_polyline(line, Kit.LINE, 1.0)
	var core: Rect2 = tr["core"]
	if core.size != Vector2.ZERO:
		var q := Vector2(x, y) + mini_at(core.position)
		_pen.rect(q.x, q.y, core.size.x * k, core.size.y * k, Kit.STEEL_D)
		_pen.frame(q.x, q.y, core.size.x * k, core.size.y * k, Kit.CONCRETE)
	var l := Vector2(x, y) + mini_at(c[0])
	for j in 3:
		_pen.rect(l.x - 1, l.y - 3 + j * 2, 1, 2, Kit.LINE if j % 2 == 0 else Kit.INK)
		_pen.rect(l.x, l.y - 3 + j * 2, 1, 2, Kit.INK if j % 2 == 0 else Kit.LINE)


## The minimap's spot (px inside its sprite) for a point in metres.
func mini_at(p: Vector2) -> Vector2:
	var o := Vector2((MINI.x - mini_box.size.x * mini_k) * 0.5, (MINI.y - mini_box.size.y * mini_k) * 0.5)
	return o + (p - mini_box.position) * mini_k


## The minimap's region in the bake's texture.
func mini_src() -> Rect2:
	return Rect2(mini_at_px, MINI)
