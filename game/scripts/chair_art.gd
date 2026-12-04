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
## Cost (pass 3, back to pass 1's 20 px a metre): drawn once a race (the bake's ms printed by
## chair_match.gd with `--chairs-log`): a floor of 1520 x 837 px on the tour (4.9 MiB RGBA8) plus the
## minimap's strip; the sheets are riders 1120 x 408, fans 440 x 264, the hour's sky 1600 x 160, props
## 768 x 152 and small ones. Nothing a frame. The room's hand-placed px sizes are pass 1's, at OLD_Z, times `u()`.

const Kit := preload("res://scripts/pixel_kit.gd")
const Sim := preload("res://scripts/chair_sim.gd")

## The sheets (game/art/chair_race/): loaded when a race opens (`sheets_in`) and dropped when the player
## leaves (`sheets_out`), never at launch, so the ~10 MiB of decoded pixels are not resident in the city
## (audit of the look PR, 2026-12-04: main.gd's preload of chair_race.gd used to pull them in at start).
const SHEET_DIR := "res://art/chair_race/"
static var RIDERS: Texture2D
static var FANS: Texture2D
static var PROPS: Texture2D
static var FX: Texture2D
static var CARPET_TEX: Texture2D
static var LANE_TEX: Texture2D
static var TILES_TEX: Texture2D
static var ROOM_TEX: Texture2D


## Loads the race's sheets (a race is opening); a second call keeps what is in.
static func sheets_in() -> void:
	if RIDERS != null:
		return
	RIDERS = load(SHEET_DIR + "riders.png")
	FANS = load(SHEET_DIR + "fans.png")
	PROPS = load(SHEET_DIR + "props.png")
	FX = load(SHEET_DIR + "fx.png")
	CARPET_TEX = load(SHEET_DIR + "carpet.png")
	LANE_TEX = load(SHEET_DIR + "lane.png")
	TILES_TEX = load(SHEET_DIR + "tiles.png")
	ROOM_TEX = load(SHEET_DIR + "room.png")


## Drops the sheets (the player left the floor): the last reference goes and the textures are freed.
static func sheets_out() -> void:
	RIDERS = null
	FANS = null
	PROPS = null
	FX = null
	CARPET_TEX = null
	LANE_TEX = null
	TILES_TEX = null
	ROOM_TEX = null
	_skins_tex = null  # PR 3b: the chairs' sheet, loaded at a race's start when a chair is picked


## True while the sheets are loaded (check_chair_race: none at launch, none after the visit).
static func sheets_loaded() -> bool:
	return RIDERS != null
const META := "res://data/chair_art.json"

## The projection: depth into the room per px across, height per px across (true 3/4 x 1.25).
const DEPTH := 0.75
const HEIGHT := 0.8268
## The bank's sign on the north wall: its foot over the floor and its height (m).
const SIGN_LOW_M := 0.2
const SIGN_H_M := 1.7
## The zoom the sheets were drawn at (px a metre across; pass 2: 30, the race's default).
const BASE_Z := 20.0
## Pass 1's zoom: the room's hand-placed px sizes are in its px, times `u()` now.
const OLD_Z := 20.0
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
## The headings drawn in riders.png (E, SE, S, N, NE); W, SW and NW are those mirrored.
const DRAWN := [0, 1, 2, 6, 7]
const MIRROR := {4: 0, 3: 1, 5: 7}
const POSES := 4
const FW := 44
const FH := 66
const F_PIVOT := Vector2(22, 61)
const F_POSES := ["idle", "cheer", "clap", "point", "slump"]
## The riders' rows in riders.png by id.
const LOOKS := ["you", "olek", "bozena", "brajan", "aga", "marek"]
## PR 3b: the player's other chairs, one row each in skins.png (chair_race.json `skins` `order` after "office"),
## loaded only when a race needs one (`skins_tex`).
const SKINS_PATH := "res://art/chair_race/skins.png"
const RIDERS_PATH := "res://art/chair_race/riders.png"
## The minimap's sprite (HUD px): 72 x 54.
const MINI := Vector2(52, 30)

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
## PR 3b: chair 0's row in skins.png (-1: riders.png's own office chair).
var skin_row := -1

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
static var _skins_tex: Texture2D


static func meta() -> Dictionary:
	if _meta.is_empty():
		var f := FileAccess.open(META, FileAccess.READ)
		if f != null:
			_meta = JSON.parse_string(f.get_as_text())
	return _meta


## The floor a `dress` entry stands on (m, u right, v down), for check_chair_race.gd's wall envelope (pass 3:
## no wall of the track may run through a desk, a plant, a rug or a room). Wall signs and posters stand on
## nothing (an empty rect).
static func footprint(d: Array) -> Rect2:
	var u0 := float(d[1])
	var v0 := float(d[2])
	match str(d[0]):
		"desk":
			return Rect2(u0 - 1.25, v0 - (0.55 if str(d[3]) == "n" else 1.25), 2.5, 1.65)
		"printer":
			return Rect2(u0 - 0.45, v0 - 0.3, 0.9, 0.6)
		"cooler", "stool", "bin":
			return Rect2(u0 - 0.25, v0 - 0.25, 0.5, 0.5)
		"ficus", "plant":
			return Rect2(u0 - 0.3, v0 - 0.3, 0.6, 0.6)
		"sofa":
			return Rect2(u0 - 1.0, v0 - 0.45, 2.0, 0.85)
		"table":
			return Rect2(u0 - 0.8, v0 - 0.65, 1.6, 1.3)
		"bar":
			return Rect2(u0 - 0.65, v0 - 0.35, 1.3, 0.7)
		"lifts":
			return Rect2(u0, v0 - 1.6, 4.0, 1.6)
		"kitchen":
			return Rect2(u0, v0 - 0.8, 8.0, 0.8)
		"room", "floor", "rug", "cable":
			return Rect2(u0, v0, float(d[3]), float(d[4]))
		"plants":
			if d.size() > 4 and str(d[4]) == "v":
				return Rect2(u0 - 0.3, v0 - 0.3, 0.6, float(d[3]) + 0.6)
			return Rect2(u0 - 0.3, v0 - 0.3, float(d[3]) + 0.6, 0.6)
		"chairs":
			return Rect2(u0 - 0.45, v0 - 0.4, float(d[3]) * 0.9, 0.8)
		"board":
			return Rect2(u0 - 1.45, v0 - 0.25, 2.9, 0.5)
		"stand":
			return Rect2(u0 - 0.8, v0 - 0.25, 1.6, 0.5)
		"pizza", "cart":
			return Rect2(u0 - 0.45, v0 - 0.35, 0.9, 0.7)
	return Rect2()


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
## clockwise on screen), pose 0..3 (rest, reach, pull, tuck). West-facing headings use the mirrored cell
## (`rider_flip`).
func rider(chair: int, heading: int, pose: int) -> Rect2:
	var look := looks[chair] if chair < looks.size() else 0
	if chair == 0 and skin_row >= 0:
		look = skin_row
	var h := posmod(heading, HEADINGS)
	var col := DRAWN.find(int(MIRROR.get(h, h)))
	return Rect2((col * POSES + clampi(pose, 0, POSES - 1)) * RW, look * RH, RW, RH)


## The sheet chair `chair`'s cells are on (`rider`): skins.png for the player's picked skin, else riders.png.
func tex(chair: int) -> Texture2D:
	if chair == 0 and skin_row >= 0 and skins_tex() != null:
		return skins_tex()
	return RIDERS


## PR 3b: skin `id`'s row in skins.png (-1 for the office chair or an unknown id).
static func skin_row_of(id: String) -> int:
	var order: Array = (Sim.table().get("skins", {}) as Dictionary).get("order", ["office"])
	return order.find(id) - 1 if order.find(id) > 0 else -1


## skins.png (1120 x 272, four rows), loaded with load() when a skin is drawn: the race's own sheets are not
## resident outside a race, so the lobby's YOUR CHAIR loads what it shows itself (`sheet`), never the race's.
static func skins_tex() -> Texture2D:
	if _skins_tex == null and ResourceLoader.exists(SKINS_PATH):
		_skins_tex = load(SKINS_PATH) as Texture2D
	return _skins_tex


## PR 3b: the sheet a chair `id` is drawn from, loaded by path for a screen outside the race (the lobby):
## riders.png for the office chair, skins.png for the rest. null when missing.
static func sheet(id: String) -> Texture2D:
	if skin_row_of(id) >= 0:
		return skins_tex()
	return load(RIDERS_PATH) as Texture2D if ResourceLoader.exists(RIDERS_PATH) else null


## Whether heading 0..7 is drawn mirrored (W, SW, NW).
static func rider_flip(heading: int) -> bool:
	return MIRROR.has(posmod(heading, HEADINGS))


## Pass 1's px (at OLD_Z) as px at the bake's zoom.
func u(px: float) -> int:
	return roundi(px * zoom / OLD_Z)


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
		"floor", "rug", "cable":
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


## A filled ellipse (24 sides) centred at `c` px.
func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	if _ci == null:
		return
	var pts := PackedVector2Array()
	for k in 24:
		var a := TAU * k / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	_ci.draw_colored_polygon(pts, col)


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
		_ci.draw_polyline(outer, Color(Kit.VOID, 0.35), u(2))
		_ci.draw_polyline(inner, Color(Kit.CHALK_D, 0.55), u(1))
		_ci.draw_polyline(tape, Kit.LINE, u(3))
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
			# Pass 2: a soft glow painted round each chevron.
			_chevron(o - tg * 0.12, tg, nn[k], w + 0.32, 1.1, Color(Kit.AMBER_L, 0.14))
			_chevron(o - tg * 0.05, tg, nn[k], w + 0.18, 0.86, Color(Kit.AMBER_L, 0.18))
			_chevron(o, tg, nn[k], w + 0.06, 0.62, Kit.AMBER)
			_chevron(o, tg, nn[k], w, 0.5, Kit.GOLD)
			_chevron(o + tg * 0.18, tg, nn[k], w * 0.55, 0.22, Kit.PEARL)


func _chevron(o: Vector2, tg: Vector2, n: Vector2, w: float, depth: float, col: Color) -> void:
	_ci.draw_colored_polygon(PackedVector2Array([_m(o + n * w), _m(o + tg * 0.35), _m(o - n * w),
			_m(o - n * w + tg * depth * 0.36), _m(o + tg * (0.35 + depth * 0.36)), _m(o + n * w + tg * depth * 0.36)]), col)


func _quad(a: Vector2, u: Vector2, v: Vector2, col: Color) -> void:
	_ci.draw_colored_polygon(PackedVector2Array([_m(a), _m(a + u), _m(a + u + v), _m(a + v)]), col)


# --- the window walls ------------------------------------------------------------------------------

## The plate's edge that carries the bank's sign: its longest north face (-1 for none).
static func sign_edge_of(plate: PackedVector2Array) -> int:
	var edge := -1
	var best := 0.0
	for i in plate.size():
		var a := plate[i]
		var b := plate[(i + 1) % plate.size()]
		if absf(a.y - b.y) < 0.01 and a.distance_to(b) > best and _inward(plate, i).y > 0.5:
			best = a.distance_to(b)
			edge = i
	return edge


## Where the sign's panel and its spots show, in the camera's metres (x as the floor, y the floor's y
## that projects to the same screen row): the camera keeps it out of the HUD's band (chair_match.cam).
static func sign_box(plate: PackedVector2Array) -> Rect2:
	var i := sign_edge_of(plate)
	if i < 0:
		return Rect2()
	var a := plate[i]
	var b := plate[(i + 1) % plate.size()]
	var half := minf(4.5, a.distance_to(b) * 0.2)
	var k := HEIGHT / DEPTH
	var top := a.y - (SIGN_LOW_M + SIGN_H_M) * k - 0.3
	return Rect2((a.x + b.x) * 0.5 - half, top, half * 2.0, a.y - SIGN_LOW_M * k - top)


func _walls(tr: Dictionary, words: Callable, night: bool) -> void:
	if _ci == null:
		return
	var plate: PackedVector2Array = tr["plate"]
	var wh := _h(WALL_M)
	# The longest north face carries the sign's panel.
	var sign_edge := sign_edge_of(plate)
	for i in plate.size():
		var a := plate[i]
		var b := plate[(i + 1) % plate.size()]
		var inward := _inward(plate, i)
		var pa := _m(a)
		var pb := _m(b)
		if inward.y > 0.3:
			# Floor-to-ceiling glass: a tint, a sheen a bay in three, mullions every 1.5 m, the header,
			# the sill, the daylight it throws on the carpet.
			_quad_px(pa, pb, wh, Color(Kit.GLASS_C, 0.10 if not night else 0.05))
			var n := maxi(1, int(a.distance_to(b) / 1.5))
			for k in n:
				var q0 := pa.lerp(pb, float(k) / n)
				var q1 := pa.lerp(pb, float(k + 1) / n)
				if k % 3 == 1:
					var d := (q1 - q0) * 0.25
					_poly(PackedVector2Array([q0 + d - Vector2(0, wh * 0.15), q0 + d * 2.0 - Vector2(0, wh * 0.15),
							q0 + d * 1.2 - Vector2(0, wh * 0.85), q0 + d * 0.4 - Vector2(0, wh * 0.85)]), Color(Kit.LINE, 0.09))
				if not night:
					# The bay's daylight on the floor: a pale slanted patch.
					var f := Vector2(0, u(26))
					_poly(PackedVector2Array([q0 + Vector2(u(3), 0), q1 - Vector2(u(3), 0), q1 + f + Vector2(u(10), 0),
							q0 + f + Vector2(u(10), 0)]), Color(Kit.LINE, 0.05))
			for k in n + 1:
				var q := pa.lerp(pb, float(k) / n).round()
				_pen.rect(q.x - u(2), q.y - wh, u(4), wh, Kit.STEEL_D)
				_pen.rect(q.x - u(2), q.y - wh, u(1), wh, Kit.CHROME)
			_quad_px(pa, pb, u(6), Kit.CONCRETE_D)
			_quad_px(pa - Vector2(0, u(6)), pb - Vector2(0, u(6)), u(1), Kit.CHROME)
			_quad_px(pa - Vector2(0, wh - u(8)), pb - Vector2(0, wh - u(8)), u(10), Kit.SLATE_D)
			_quad_px(pa - Vector2(0, wh - u(8)), pb - Vector2(0, wh - u(8)), u(1), Kit.STEEL_D)
			if i == sign_edge:
				_bank_sign(a, b, words, night)
		elif absf(inward.x) > 0.7:
			# East and west: the glass is edge on; its frame and the posts.
			_ci.draw_line(pa, pb, Kit.STEEL_D, u(5))
			_ci.draw_line(pa + Vector2(inward.x * u(2), 0), pb + Vector2(inward.x * u(2), 0), Kit.CHROME, u(1))
			var n := maxi(1, int(a.distance_to(b) / 1.5))
			for k in n + 1:
				var q := pa.lerp(pb, float(k) / n).round()
				_pen.rect(q.x - u(2), q.y - u(3), u(5), u(5), Kit.STEEL)
		else:
			# The near faces: a low parapet so the floor stays in view.
			_quad_px(pa, pb, u(9), Kit.CONCRETE_D)
			_quad_px(pa - Vector2(0, u(9)), pb - Vector2(0, u(9)), u(2), Kit.CHROME)


static func _inward(plate: PackedVector2Array, i: int) -> Vector2:
	var a := plate[i]
	var b := plate[(i + 1) % plate.size()]
	var inward := (b - a).orthogonal().normalized()
	if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + inward * 0.5, plate):
		inward = -inward
	return inward


## The bank's sign (pass 2: low on the north wall, 0.2 to 1.9 m up, so the HUD's top band clears it while
## the window straight is in view): a dark wood panel 9 m wide, two warm spots, the snack-bag mark and the
## gold name in one row.
func _bank_sign(a: Vector2, b: Vector2, words: Callable, night: bool) -> void:
	var mid := (a + b) * 0.5
	var half := minf(4.5, a.distance_to(b) * 0.2)
	var pa := _m(mid - Vector2(half, 0))
	var pb := _m(mid + Vector2(half, 0))
	var y0 := pa.y - _h(SIGN_LOW_M)
	var ph := _h(SIGN_H_M)
	var top := y0 - ph
	var w := pb.x - pa.x
	_pen.rect(pa.x, top, w, ph, Kit.WOOD_D)
	for k in range(int(pa.x) + u(6), int(pb.x) - u(2), u(12)):
		_pen.rect(k, top + u(2), 1, ph - u(4), Kit.WOOD_D.darkened(0.25))
	_pen.rect(pa.x, top, w, u(2), Kit.AMBER)
	_pen.rect(pa.x, y0 - u(2), w, u(2), Kit.WOOD.darkened(0.2))
	_pen.rect(pa.x - u(2), top - u(1), u(2), ph + u(2), Kit.SLATE_D)
	_pen.rect(pb.x, top - u(1), u(2), ph + u(2), Kit.SLATE_D)
	# The spots over the panel and their light on it.
	var cx := (pa.x + pb.x) * 0.5
	for sx: float in [pa.x + w * 0.22, pb.x - w * 0.22]:
		_poly(PackedVector2Array([Vector2(sx - u(4), top - u(4)), Vector2(sx + u(4), top - u(4)), Vector2(sx + u(30), y0),
				Vector2(sx - u(30), y0)]), Color(Kit.AMBER_L, 0.10 if not night else 0.18))
		_pen.rect(sx - u(5), top - u(8), u(10), u(4), Kit.INK)
		_pen.rect(sx - u(3), top - u(4), u(6), u(1), Kit.AMBER_L)
	# The mark: a gold crisps bag with a pretzel (an original mark, nothing of the real firm's).
	var s2 := u(1.5)
	var bw := s2 * 14
	var bh := s2 * 15
	var bx := pa.x + w * 0.08
	var by := top + (ph - bh) * 0.5
	_pen.rect(bx + s2, by, bw - s2 * 2, s2, Kit.AMBER)
	_pen.rect(bx, by + s2, bw, bh - s2 * 2, Kit.GOLD)
	_pen.rect(bx + s2, by + bh - s2, bw - s2 * 2, s2, Kit.AMBER)
	_pen.rect(bx, by + s2, bw, s2, Kit.AMBER_L)
	_pen.rect(bx + bw - s2 * 2, by + s2 * 2, s2 * 2, bh - s2 * 4, Kit.AMBER)
	var pretzel := [".###..###.", "#...##...#", "#...##...#", "#..#..#..#", ".##....##.", "..#....#..", "..######.."]
	for ry in pretzel.size():
		var row: String = pretzel[ry]
		for rx in row.length():
			if row[rx] == "#":
				_pen.rect(bx + s2 * 2 + rx * s2, by + s2 * 4 + ry * s2, s2, s2, Kit.WOOD_D)
	var bank: Array = Sim.table().get("bank", ["", ""])
	var name := str(bank[1]).to_upper()
	var sc := maxi(1, roundi(2.0 * zoom / OLD_Z))
	if Kit.text_w(name, sc) > (pb.x - bx - bw) - u(8):
		sc = maxi(1, sc - 1)
	var tx := (bx + bw + pb.x) * 0.5
	var ty := top + (ph - 7 * sc) * 0.5
	_pen.text(name, tx + 1, ty + 1, Kit.WOOD_D.darkened(0.5), sc, true)
	_pen.text(name, tx, ty, Kit.GOLD, sc, true)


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
			_desk_life(m, face, n, night)
			_sit(m + Vector2(0, -0.8 if face == "s" else 0.7), 0.8, face, "desks")
		"rug":
			_rug(m, Vector2(float(d[3]), float(d[4])), int(d[5]) if d.size() > 5 else 0)
		"cable":
			_cable(m, Vector2(float(d[3]), float(d[4])))
		"plants":
			var vert := d.size() > 4 and str(d[4]) == "v"
			var step := 1.3
			var k := 0.0
			while k <= float(d[3]) + 0.01:
				_stamp(PROPS, prop("plant" if int(k / step) % 3 != 1 else "ficus"), _m(m + (Vector2(0, k) if vert else Vector2(k, 0))))
				k += step
		"chairs":
			for k in int(d[3]):
				_stamp(PROPS, prop("mchair_b1"), _m(m + Vector2(k * 0.9, 0)))
		"pizza", "bin", "cart":
			_stamp(PROPS, prop(str(d[0])), at)
			if str(d[0]) == "pizza":
				_stamp(PROPS, prop("mug2"), _m(m + Vector2(0.75, 0.2)))
		"board":
			_board(m, str(words.call(str(d[3]))) if d.size() > 3 else "")
		"stand":
			_stand(m, str(d[3]) if d.size() > 3 else "", words)
		"core":
			_core(tr["core"], words, night, n)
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
			_room(m, Vector2(float(d[3]), float(d[4])), str(words.call(str(d[5]))) if d.size() > 5 else "", int(d[6]) if d.size() > 6 else 2,
					str(words.call(str(d[7]))) if d.size() > 7 else "")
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


## A low partition (1.1 m) from `a` to `b` (m) seen from the south: its face where it runs east-west, its
## cap where it runs north-south.
func _rim(a: Vector2, b: Vector2) -> void:
	var pa := _m(a)
	var pb := _m(b)
	var h := _h(1.1)
	if absf(a.y - b.y) < 0.01:
		_pen.rect(minf(pa.x, pb.x), pa.y - h, absf(pb.x - pa.x), h, Color("#7f8a96"))
		_pen.rect(minf(pa.x, pb.x), pa.y - h, absf(pb.x - pa.x), u(2), Kit.CHROME)
		_pen.rect(minf(pa.x, pb.x), pa.y - u(2), absf(pb.x - pa.x), u(2), Kit.SLATE_D)
		for k in range(int(minf(pa.x, pb.x)) + u(30), int(maxf(pa.x, pb.x)), u(30)):
			_pen.rect(k, pa.y - h + u(2), 1, h - u(4), Kit.SLATE_D)
	else:
		_pen.rect(pa.x - u(2), minf(pa.y, pb.y) - h, u(4), absf(pb.y - pa.y) + h, Color("#7f8a96"))
		_pen.rect(pa.x - u(2), minf(pa.y, pb.y) - h, u(4), absf(pb.y - pa.y), Kit.CHROME)


## The infield (pass 2): the core's 20 x 16 m is no longer one grey slab. A low partition rings it; inside,
## two rows of cubicles back to back with their coworkers (they stand and cheer like the rest), plants and
## a printer; on its south side, flush with the track, the lift core (12 x 7 m, 3.4 m tall) with its roof
## (the machine room, vents, a cable tray, a lit hatch), its steel lift doors, the green 45 over them,
## the WORK HARD / DRIFT HARDER plate in four rows, two posters, a cooler and two ficuses.
func _core(r: Rect2, words: Callable, night: bool, n0: int) -> void:
	var cx := r.get_center().x
	var tw := minf(12.0, r.size.x * 0.6)
	var td := minf(5.5, r.size.y * 0.35)
	var t := Rect2(cx - tw * 0.5, r.end.y - td, tw, td)
	if _ci != null:
		_poly(PackedVector2Array([_m(r.position), _m(Vector2(r.end.x, r.position.y)), _m(r.end), _m(Vector2(r.position.x, r.end.y))]),
				Color(Kit.INK, 0.14))
		_rim(r.position, Vector2(r.end.x, r.position.y))
	# The cubicles: a pair of rows back to back and one more row facing us, every 3 m, only where a
	# coworker's head stays clear of the core's roof (they are drawn live, over the bake).
	var clear := t.position.y - 3.9
	var k := 0
	for d: Array in [[2.0, "s", -0.8], [3.45, "n", 0.7], [6.0, "s", -0.8]]:
		var ys := r.position.y + float(d[0])
		if ys + float(d[2]) >= clear:
			continue
		var x := r.position.x + 2.0
		while x <= r.end.x - 1.9:
			_prop(["desk", x, ys, str(d[1])], {}, words, n0 + k, night)
			k += 1
			x += 3.0
	if _ci == null:
		return
	# Plants in the infield's corners and by the core.
	_stamp(PROPS, prop("plant"), _m(Vector2(r.position.x + 0.8, t.position.y + 0.6)))
	_stamp(PROPS, prop("printer"), _m(Vector2(r.end.x - 1.2, t.position.y + 0.4)))
	_stamp(PROPS, prop("ficus"), _m(Vector2(t.position.x - 1.2, r.end.y - 0.6)))
	_stamp(PROPS, prop("cooler"), _m(Vector2(t.position.x - 2.6, r.end.y - 0.5)))
	_stamp(PROPS, prop("ficus"), _m(Vector2(t.end.x + 1.2, r.end.y - 0.6)))
	_stamp(PROPS, prop("plant"), _m(Vector2(t.end.x + 2.8, r.end.y - 0.5)))
	_rim(r.position, Vector2(r.position.x, r.end.y))
	_rim(Vector2(r.end.x, r.position.y), r.end)
	_rim(Vector2(r.position.x, r.end.y), Vector2(t.position.x, r.end.y))
	_rim(Vector2(t.end.x, r.end.y), r.end)
	_tower(t, words, night)


## The lift core proper: roof, front face, doors, the 45, the plate.
func _tower(r: Rect2, words: Callable, night: bool) -> void:
	var p := _pen
	var ch := _h(3.4)
	var a := _m(r.position)
	var b := _m(r.end)
	var rw := b.x - a.x
	var rh := b.y - a.y
	var ry := a.y - ch
	# The roof: a lit rim, panels, vents, the machine room, a cable tray, a lit hatch.
	p.rect(a.x, ry, rw, rh, Kit.SLATE_L)
	p.rect(a.x + u(6), ry + u(6), rw - u(12), rh - u(12), Kit.SLATE_L.darkened(0.12))
	for gx in range(int(a.x) + u(40), int(b.x) - u(8), u(40)):
		p.rect(gx, ry + u(6), 1, rh - u(12), Kit.SLATE_D)
	p.rect(a.x, ry, rw, u(3), Kit.CONCRETE)
	p.rect(a.x, ry, u(3), rh, Kit.CONCRETE)
	p.rect(a.x, ry, rw, 1, Kit.CHROME)
	p.rect(b.x - u(3), ry + u(3), u(3), rh - u(3), Kit.STEEL_D)
	var mx := (a.x + b.x) * 0.5
	p.rect(a.x + u(14), ry + rh - u(20), rw - u(28), u(3), Kit.STEEL_D)
	# Ducts and two condenser units with their fans.
	p.rect(a.x + u(10), ry + u(36), u(5), rh - u(60), Kit.STEEL)
	p.rect(a.x + u(10), ry + u(36), u(1), rh - u(60), Kit.CHROME)
	for k in 2:
		var ux := a.x + u(26) + k * u(34)
		var uy := ry + rh - u(52)
		p.rect(ux, uy, u(28), u(24), Kit.STEEL_D)
		p.rect(ux + u(1), uy + u(1), u(26), u(2), Kit.CHROME)
		_ellipse(Vector2(ux + u(14), uy + u(13)), u(9), u(7), Kit.VOID)
		_ellipse(Vector2(ux + u(14), uy + u(13)), u(7), u(5), Kit.SLATE_D)
		p.rect(ux + u(13), uy + u(8), u(2), u(10), Kit.STEEL)
		p.rect(ux + u(8), uy + u(12), u(12), u(2), Kit.STEEL)
	for k in 3:
		var vx := a.x + u(18) + k * u(30)
		p.rect(vx, ry + u(12), u(22), u(14), Kit.STEEL_D)
		p.rect(vx + u(2), ry + u(14), u(18), u(2), Kit.STEEL)
		p.rect(vx + u(2), ry + u(19), u(18), u(2), Kit.STEEL)
		p.rect(vx, ry + u(26), u(22), u(2), Kit.VOID)
	var hx := b.x - u(56)
	p.rect(hx, ry + u(12), u(36), u(22), Kit.STEEL_D)
	p.rect(hx + u(3), ry + u(15), u(30), u(16), Color("#cfe6f2") if not night else Kit.AMBER_L)
	p.rect(hx + u(3), ry + u(15), u(30), u(2), Kit.LINE)
	# The machine room box.
	var my := ry + rh * 0.62
	p.rect(mx - u(36), my - u(30), u(72), u(22), Kit.CONCRETE)
	p.rect(mx - u(36), my - u(30), u(72), u(2), Kit.CHROME)
	p.rect(mx - u(36), my - u(8), u(72), u(18), Kit.STEEL)
	for k in 5:
		p.rect(mx - u(31) + k * u(13), my - u(5), u(7), u(13), Kit.STEEL_D)
	p.rect(mx - u(36), my + u(10), u(72), u(3), Color(Kit.VOID, 0.35))
	# The front face: concrete panels, its cap and foot.
	var fy := b.y - ch
	p.rect(a.x, fy, rw, ch, Kit.CONCRETE)
	p.rect(a.x, fy, rw, u(2), Kit.CHROME)
	p.rect(a.x, fy + u(2), rw, u(2), Kit.CONCRETE.lightened(0.1))
	p.rect(a.x, b.y - u(4), rw, u(4), Kit.CONCRETE_D)
	for k in range(int(a.x) + u(30), int(b.x) - u(8), u(30)):
		p.rect(k, fy + u(4), 1, ch - u(8), Kit.CONCRETE_D)
	p.rect(a.x, fy + ch * 0.5, rw, 1, Color(Kit.CONCRETE_D, 0.6))
	# The lift: a recessed steel frame, two brushed doors, the seam, the light on them.
	var dw := float(u(64))
	var dh := ch - float(u(22))
	var dx := mx - dw * 0.5
	var dy := b.y - dh
	p.rect(dx - u(7), dy - u(6), dw + u(14), dh + u(6), Kit.STEEL_D)
	p.rect(dx - u(5), dy - u(4), dw + u(10), dh + u(4), Kit.STEEL)
	p.rect(dx - u(2), dy - u(1), dw + u(4), dh + u(1), Kit.SLATE_D)
	for k in 2:
		var lx := dx + k * (dw * 0.5 + 1)
		p.rect(lx, dy, dw * 0.5 - 1, dh, Kit.CHROME)
		for s in range(2, int(dw * 0.5) - 2, 3):
			p.rect(lx + s, dy + 1, 1, dh - 2, Kit.STEEL)
		p.rect(lx, dy, dw * 0.5 - 1, 1, Kit.LINE)
		p.rect(lx + u(3), dy + u(4), u(3), dh - u(8), Color(Kit.LINE, 0.5))
	p.rect(mx - 1, dy, 2, dh, Kit.STEEL_D)
	# The indicator: a black panel, the green 45 at double size, the arrows.
	var iw := float(u(44))
	p.rect(mx - iw * 0.5, fy + u(3), iw, u(14), Kit.INK)
	p.frame(mx - iw * 0.5, fy + u(3), iw, u(14), Kit.STEEL_D)
	var sc := maxi(1, roundi(zoom / OLD_Z))
	p.text("45", mx, fy + u(4), Kit.GO, sc, true)
	for sgn: float in [-1.0, 1.0]:
		var ax := mx + sgn * (iw * 0.5 - u(6))
		p.rect(ax - u(2), fy + u(9), u(5), 1, Kit.GO)
		p.rect(ax - u(1), fy + u(8), u(3), 1, Kit.GO)
		p.px(ax, fy + u(7), Kit.GO)
	# The call button.
	p.rect(dx + dw + u(9), dy + u(14), u(5), u(9), Kit.STEEL_D)
	p.px(dx + dw + u(11), dy + u(16), Kit.AMBER_L)
	p.px(dx + dw + u(11), dy + u(20), Kit.AMBER_L)
	# The plate: brushed steel, four rows of dark capitals (WORK / HARD / DRIFT / HARDER).
	var lines := PackedStringArray()
	for wd in [str(words.call("plate_1")), str(words.call("plate_2"))]:
		for part in wd.split(" ", false):
			lines.append(part)
	var pw := 0.0
	for l in lines:
		pw = maxf(pw, Kit.text_w(l))
	pw += 8.0
	var lh := 8.0
	var phh := lines.size() * lh + 5.0
	var px_ := dx + dw + u(22)
	var py := b.y - u(4) - phh - u(6)
	p.rect(px_ + 1, py + 1, pw, phh, Kit.CONCRETE_D)
	p.rect(px_, py, pw, phh, Kit.CHROME)
	p.rect(px_, py, pw, 1, Kit.LINE)
	p.frame(px_, py, pw, phh, Kit.STEEL_D)
	for k in lines.size():
		p.text(lines[k], px_ + pw * 0.5, py + 3 + k * lh, Kit.INK if k < lines.size() / 2 else Kit.CUP_D, 1, true)
	# The posters further out: one left of the doors, one right of the plate.
	var t1 := str(words.call("poster_1"))
	var t2 := str(words.call("poster_2"))
	var x1 := maxf(a.x + u(10), dx - u(16) - _poster_w(t1))
	_poster(x1, fy + u(12), t1)
	# Pass 3: the second poster goes right of the plate where it fits, else nowhere (it covered the plate
	# on the 12 m core at 20 px a metre; the race has a dozen posters on banners and walls now).
	if px_ + pw + u(10) + _poster_w(t2) <= b.x - u(4):
		_poster(px_ + pw + u(10), fy + u(12), t2, true)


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
		p.text(lines[k], x + w * 0.5, y + k * 9.0 + 1.0, Kit.INK if gold else Kit.LINE, 1, true)


## The lobby's lift bank (where the person steps out, PR 2b): a steel block 4 m wide, two chrome doors
## on its front, the floor counter (45) over each, plants either side.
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
	p.rect(x, y - h - depth, w, u(2), Kit.STEEL)
	p.rect(x, y - h, w, h, Kit.STEEL)
	p.rect(x, y - h, w, u(2), Kit.CHROME)
	var sc := maxi(1, roundi(zoom / OLD_Z))
	for k in 2:
		var dx := x + u(8) + k * (w * 0.5)
		var dw := w * 0.5 - u(16)
		p.rect(dx - u(2), y - h + u(14), dw + u(4), h - u(14), Kit.SLATE_D)
		p.rect(dx, y - h + u(16), dw, h - u(16), Kit.CHROME)
		for s in range(2, int(dw) - 1, 3):
			p.rect(dx + s, y - h + u(17), 1, h - u(18), Kit.STEEL)
		p.rect(dx + dw * 0.5 - 1, y - h + u(16), 2, h - u(16), Kit.STEEL_D)
		p.rect(dx + dw * 0.5 - u(10), y - h + u(3), u(20), u(10), Kit.INK)
		p.text("45", dx + dw * 0.5, y - h + u(4), Kit.GO, sc, true)
	_stamp(PROPS, prop("plant"), Vector2(x - u(8), y + u(2)))
	_stamp(PROPS, prop("plant"), Vector2(x + w + u(8), y + u(2)))


## The coffee bar (8 m): the back wall of dark tiles with two shelves (bright cups, jars, a plant), the
## KAWA 24/7 board, the counter (its top and front), the silver machine, a grinder, a fruit bowl, the
## fridge at the end.
func _kitchen(m: Vector2, words: Callable, night: bool) -> void:
	if _ci == null:
		return
	var p := _pen
	var w := 8.0 * zoom
	var back := _m(m + Vector2(0, -0.8))
	var front := _m(m)
	var ctop := _h(0.95)
	var wall := _h(2.4)
	var by := back.y - wall
	p.rect(back.x, by, w, wall, Kit.SLATE_L)
	for k in range(0, int(w), u(10)):
		p.rect(back.x + k, by, 1, wall, Kit.SLATE_D)
	for k in range(0, int(wall), u(8)):
		p.rect(back.x, by + k, w, 1, Kit.SLATE_D)
	var sx := back.x + u(40)
	var sw := float(u(64))
	for row in 2:
		var ry := by + u(15) + row * u(16)
		p.rect(sx, ry, sw, u(3), Kit.WOOD)
		p.rect(sx, ry + u(3), sw, 1, Kit.WOOD_D)
		for k in 9:
			var cx := sx + u(2) + k * u(7)
			if row == 0:
				p.rect(cx, ry - u(6), u(5), u(6), Kit.LINE)
				p.rect(cx, ry - u(6), u(5), 1, Kit.PEARL)
				p.rect(cx + u(4), ry - u(5), 1, u(5), Kit.CHALK_D)
			elif k % 3 != 1:
				p.rect(cx, ry - u(7), u(5), u(7), [Kit.CUP, Kit.GOLD, Kit.COBALT_L][k % 3])
				p.rect(cx, ry - u(7), u(5), u(1), Kit.WOOD_D)
	_stamp(PROPS, prop("plant"), Vector2(sx + sw - u(4), by + u(15)))
	# The board.
	p.rect(back.x + u(110), by + u(6), u(32), u(24), Kit.INK)
	p.frame(back.x + u(110), by + u(6), u(32), u(24), Kit.AMBER)
	p.text("KAWA", back.x + u(126), by + u(9), Kit.AMBER, 1, true)
	p.text("24/7", back.x + u(126), by + u(18), Kit.AMBER_L, 1, true)
	# The counter: its top, its front, the light on its edge.
	p.rect(front.x, back.y - ctop, w, front.y - back.y, Kit.WOOD_L)
	p.rect(front.x, back.y - ctop, w, 1, Kit.PEARL)
	p.rect(front.x, front.y - ctop, w, ctop, Kit.WOOD_D)
	p.rect(front.x, front.y - ctop, w, u(2), Kit.WOOD)
	for k in range(u(12), int(w) - u(8), u(28)):
		p.rect(front.x + k, front.y - ctop + u(6), u(16), 1, Kit.WOOD.darkened(0.2))
	if night:
		p.rect(front.x, front.y - ctop - 1, w, 1, Kit.AMBER_L)
	# The machine, the grinder, cups by it, a fruit bowl, the fridge.
	_stamp(PROPS, prop("espresso"), _m(m + Vector2(1.2, -0.4)), ctop)
	_stamp(PROPS, prop("espresso"), _m(m + Vector2(2.4, -0.4)), ctop)
	for k in 3:
		p.rect(front.x + u(70) + k * u(6), back.y - ctop + u(2), u(4), u(4), Kit.LINE)
	# Pass 3: Fruit Thursday's bowl (one apple, a peel), Kasia's yoghurt by the fridge, a mug that is not
	# yours, the employee of the month framed on the tiles.
	_stamp(PROPS, prop("fruit"), _m(m + Vector2(5.4, -0.35)), ctop)
	_stamp(PROPS, prop("yoghurt"), _m(m + Vector2(6.7, -0.3)), ctop)
	_stamp(PROPS, prop("mug3"), _m(m + Vector2(4.4, -0.25)), ctop)
	_stamp(PROPS, prop("fridge"), _m(m + Vector2(7.4, -0.35)))
	_stamp(PROPS, prop("eotm"), Vector2(back.x + u(18), by + u(20)))


## A glass meeting room `size` m from `m` (its top-left): its oak floor, the back wall's whiteboard (a
## chart and scribbles), a plant, the oval table and chairs, `people` coworkers at it (the crowd), the glass
## with its mullions, a door with its handle, a sheen, the sign.
func _room(m: Vector2, size: Vector2, sign: String, people: int, poster := "") -> void:
	var a := _m(m)
	var b := _m(m + size)
	var back := _h(1.2)
	var glass := _h(2.2)
	var mid := m + Vector2(size.x * 0.5, size.y * 0.5)
	if _ci != null:
		_poly(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]), Color.WHITE, ROOM_TEX, 32.0)
		_pen.rect(a.x, a.y - back, b.x - a.x, back, Kit.SLATE_L)
		_pen.rect(a.x, a.y - back, b.x - a.x, u(2), Kit.STEEL)
		var wx := a.x + u(14)
		var ww := float(u(44))
		_pen.rect(wx - 1, a.y - back + u(2) - 1, ww + 2, back - u(4) + 2, Kit.STEEL_D)
		_pen.rect(wx, a.y - back + u(2), ww, back - u(4), Kit.LINE)
		for k in 4:
			var hgt := u(3) * (k + 1)
			_pen.rect(wx + u(4) + k * u(7), a.y - u(4) - hgt, u(4), hgt, [Kit.ALERT, Kit.COBALT, Kit.GO, Kit.GOLD][k])
		_pen.rect(wx + u(32), a.y - back + u(6), u(8), 1, Kit.COBALT)
		_pen.rect(wx + u(32), a.y - back + u(9), u(6), 1, Kit.COBALT)
		_pen.rect(wx + u(32), a.y - back + u(12), u(7), 1, Kit.ALERT)
		_stamp(PROPS, prop("plant"), Vector2(b.x - u(12), a.y + u(6)))
		if poster != "":
			# Pass 3: a poster on the back wall's top, right of the whiteboard (its words from chair_race.json),
			# its lower edge over the seated heads so the words stay whole at 20 px a metre.
			var pw := _poster_w(poster)
			_poster(minf(a.x + (b.x - a.x) * 0.62 - pw * 0.5, b.x - u(26) - pw), a.y - back - u(19), poster)
		for k in 3:
			_stamp(PROPS, prop("mchair1"), _m(mid + Vector2(-2.2 + k * 2.2, -1.25)))
	var seats: Array = []
	for k in people:
		seats.append(mid + Vector2(-2.2 + k * 4.4 / maxf(1.0, people - 1), -1.15) if people > 1 else mid + Vector2(0, -1.15))
	for s: Vector2 in seats:
		_sit(s, 0.9, "s", "rooms")
	if _ci != null:
		_stamp(PROPS, prop("table_oval"), _m(mid))
		_pen.rect(_m(mid).x - u(10), _m(mid).y - _h(0.78) - u(2), u(8), u(5), Kit.LINE)
		_pen.rect(_m(mid).x + u(6), _m(mid).y - _h(0.78) - u(1), u(4), u(4), Kit.CUP)
		for k in 2:
			_stamp(PROPS, prop("mchair3"), _m(mid + Vector2(-1.4 + k * 2.8, 1.35)))
		_quad_px(Vector2(a.x, b.y), b, glass, Color(Kit.GLASS_C, 0.16))
		_pen.rect(a.x, a.y - back, u(3), b.y - a.y + back, Kit.SLATE_D)
		_pen.rect(b.x - u(3), a.y - back, u(3), b.y - a.y + back, Kit.SLATE_D)
		for k in range(0, int(b.x - a.x) + 1, u(50)):
			_pen.rect(a.x + k - 1, b.y - glass, u(3), glass, Kit.SLATE_D)
		_pen.rect(a.x, b.y - glass, b.x - a.x, u(3), Kit.SLATE_D)
		_pen.rect(a.x, b.y - u(2), b.x - a.x, u(2), Kit.SLATE_D)
		var door := a.x + (b.x - a.x) * 0.62
		_pen.rect(door, b.y - glass, u(2), glass, Kit.STEEL_D)
		_pen.rect(door + u(34), b.y - glass, u(2), glass, Kit.STEEL_D)
		_pen.rect(door + u(30), b.y - glass * 0.5 - u(6), u(2), u(12), Kit.CHROME)
		var sx := a.x + (b.x - a.x) * 0.18
		_poly(PackedVector2Array([Vector2(sx, b.y - u(4)), Vector2(sx + u(14), b.y - u(4)), Vector2(sx + u(44), b.y - glass + u(4)),
				Vector2(sx + u(30), b.y - glass + u(4))]), Color(Kit.LINE, 0.18))
		if sign != "":
			var sw := Kit.text_w(sign) + 8.0
			_pen.rect(door - sw - u(6), b.y - glass + u(5), sw, 11, Kit.INK)
			_pen.text(sign, door - sw - u(6) + 4, b.y - glass + u(5) + 2, Kit.LINE)


## Pass 3, a desk's life: the monitors' glow (a cool pool on the desk and the floor in front of the lit
## screens, brighter after dark) and, by the desk's number, a stack of papers, a second mug or both.
func _desk_life(m: Vector2, face: String, n: int, night: bool) -> void:
	if _ci == null:
		return
	var glow := Color(0.55, 0.85, 1.0, 0.16 if not night else 0.3) if n % 2 == 0 else Color(0.6, 1.0, 0.75, 0.14 if not night else 0.26)
	if face == "n":
		var g := _m(m + Vector2(-0.05, 0.4))
		_ellipse(g + Vector2(0, -_h(0.4)), u(26), u(9), Color(glow, glow.a * 0.6))
		_ellipse(g + Vector2(0, -_h(0.95)), u(24), u(7), glow)
	else:
		_ellipse(_m(m + Vector2(-0.05, -0.6)) - Vector2(0, _h(1.0)), u(22), u(6), Color(glow, glow.a * 0.7))
	var top := _h(0.76)
	match n % 3:
		0:
			_stamp(PROPS, prop("papers"), _m(m + Vector2(-0.75, 0.12)), top)
		1:
			_stamp(PROPS, prop("mug%d" % (n % 4)), _m(m + Vector2(0.55, 0.1)), top)
		_:
			_stamp(PROPS, prop("papers"), _m(m + Vector2(0.75, 0.15)), top)
			_stamp(PROPS, prop("mug%d" % ((n + 1) % 4)), _m(m + Vector2(-0.3, 0.12)), top)


## A rug (pass 3): a wool rectangle in one of three colours, a lighter border and a fringe at the ends.
func _rug(m: Vector2, size: Vector2, look: int) -> void:
	if _ci == null:
		return
	var cols: Array[Color] = [Color("#7a3e48"), Color("#2f6f6a"), Color("#8a6a3a")]
	var c := cols[posmod(look, cols.size())]
	var a := _m(m)
	var b := _m(m + size)
	_pen.rect(a.x, a.y, b.x - a.x, b.y - a.y, c.darkened(0.25))
	_pen.rect(a.x + u(3), a.y + u(3), b.x - a.x - u(6), b.y - a.y - u(6), c.lightened(0.25))
	_pen.rect(a.x + u(5), a.y + u(5), b.x - a.x - u(10), b.y - a.y - u(10), c)
	var cx := (a.x + b.x) * 0.5
	var cy := (a.y + b.y) * 0.5
	_ellipse(Vector2(cx, cy), (b.x - a.x) * 0.22, (b.y - a.y) * 0.22, c.lightened(0.15))
	_ellipse(Vector2(cx, cy), (b.x - a.x) * 0.1, (b.y - a.y) * 0.1, c.darkened(0.15))
	for k in range(int(a.x) + 2, int(b.x) - 1, 3):
		_pen.rect(k, a.y - u(2), 1, u(2), Kit.PEARL)
		_pen.rect(k, b.y, 1, u(2), Kit.PEARL)


## A cable cover (pass 3): a flat yellow ramp with black chevrons over the cables between desks.
func _cable(m: Vector2, size: Vector2) -> void:
	if _ci == null:
		return
	var a := _m(m)
	var b := _m(m + size)
	_pen.rect(a.x, a.y, b.x - a.x, b.y - a.y, Kit.INK)
	_pen.rect(a.x, a.y + 1, b.x - a.x, maxf(1.0, b.y - a.y - 2), Kit.FRIES)
	for k in range(int(a.x) + 2, int(b.x) - 2, 7):
		_pen.rect(k, a.y + 1, 3, maxf(1.0, b.y - a.y - 2), Kit.INK)


## A whiteboard on its stand (pass 3): the title and a zig-zag arrow going up, the last stroke in red
## through the frame (the Q4 TARGET of corpo-memes.md).
func _board(m: Vector2, title: String) -> void:
	var spr := prop("board")
	_stamp(PROPS, spr, _m(m))
	if _ci == null:
		return
	# The face from the sprite's own size (the model's board is 2.8 m wide and 1 m tall on 2 m legs).
	var k := zoom / BASE_Z
	var sz: Vector2 = (spr[0] as Rect2).size * k
	var at := _m(m)
	var x0 := at.x - (spr[1] as Vector2).x * k + 3.0
	var w := sz.x - 6.0
	var top := at.y - (spr[1] as Vector2).y * k + 2.0
	var hh := sz.y * 0.42
	_pen.text(title, at.x, top + 1.0, Kit.COBALT_D, 1, true)
	var y0 := top + hh
	var pts := PackedVector2Array([Vector2(x0 + 2, y0), Vector2(x0 + w * 0.25, y0 - hh * 0.25), Vector2(x0 + w * 0.42, y0 - hh * 0.12),
			Vector2(x0 + w * 0.62, y0 - hh * 0.45), Vector2(x0 + w * 0.72, y0 - hh * 0.35)])
	_ci.draw_polyline(pts, Kit.COBALT, 1.0)
	var tip := Vector2(x0 + w + 3.0, top - 3.0)
	_ci.draw_line(pts[pts.size() - 1], tip, Kit.ALERT, 2.0)
	_ci.draw_line(tip, tip + Vector2(-5, 1), Kit.ALERT, 2.0)
	_ci.draw_line(tip, tip + Vector2(-1, 5), Kit.ALERT, 2.0)


## A roll-up banner (pass 3): its base and pole, the banner 2 m up with the words of ui `key` (a poster),
## or the employee of the month's frame and title.
func _stand(m: Vector2, key: String, words: Callable) -> void:
	_stamp(PROPS, prop("stand"), _m(m))
	if _ci == null or key == "":
		return
	var at := _m(m)
	var text := str(words.call(key))
	var w := _poster_w(text)
	var lines := text.split("\n").size()
	var h := lines * 9.0 + 4.0
	if key == "eotm":
		var y := at.y - _h(2.0)
		_pen.rect(at.x - w * 0.5 - 1, y - 1, w + 2, h + 34, Kit.WOOD_D)
		_pen.rect(at.x - w * 0.5, y, w, h + 32, Kit.PEARL)
		var fr := prop("eotm")
		_stamp(PROPS, fr, Vector2(at.x, y + 15), 0.0)
		for i in lines:
			_pen.text(text.split("\n")[i], at.x, y + 30 + i * 9.0, Kit.WOOD_D, 1, true)
		return
	_pen.rect(at.x - 1, at.y - _h(2.05) + h, 2, _h(2.05) - h - u(2), Kit.STEEL_D)
	_poster(at.x - w * 0.5, at.y - _h(2.05), text, key.ends_with("5") or key.begins_with("sign"))


## The room's light: cool daylight from the north glass; pools of light from the ceiling's lamps on a
## 7.5 m grid (warm at night); warm spots at the bar.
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
	for k in 3:
		_pen.rect(a.x, a.y + k * u(30), b.x - a.x, u(30), Color(cool, cool.a * (1.0 - k * 0.3)))
	if night:
		_pen.rect(a.x, a.y, b.x - a.x, b.y - a.y, Color(Kit.NIGHT1, 0.18))
	var warm := Color(Kit.AMBER_L, 0.04) if night else Color(Kit.LINE, 0.022)
	var y := r.position.y + 4.0
	while y < r.end.y - 1.0:
		var x := r.position.x + 4.0
		while x < r.end.x - 1.0:
			if Geometry2D.is_point_in_polygon(Vector2(x, y), plate):
				var c := _m(Vector2(x, y))
				for k in 2:
					var rr := (2.4 - k * 0.9) * zoom
					_ellipse(c, rr, rr * DEPTH, warm)
			x += 7.5
		y += 7.5


## The evacuation-plan minimap in plan view (north up): the track as a pale ribbon on a dark card, the
## core, the chequered line; MINI px in the bake under the floor.
func _minimap(tr: Dictionary) -> void:
	var plate: PackedVector2Array = tr["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for q in plate:
		r = r.expand(q)
	var k := minf((MINI.x - 8.0) / r.size.x, (MINI.y - 8.0) / r.size.y)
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
	_ci.draw_polyline(line, Kit.SLATE_L, 4.0)
	_ci.draw_polyline(line, Kit.CHALK_D, 2.0)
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
