extends RefCounted
## Floor 45's look for the office-chair race (docs/design/chair-race.md 13.2 B, PR 2c "the look and
## the words"; critique-2 items 11 and 12): everything that does not move, drawn once a race into the
## static layer's texture (PR 1's approach, chair_match.gd `_bake_track`), and an atlas of the sprites
## that do move, drawn into the same texture under the floor so a mover is one textured draw.
##
## The floor (the track's own box, plus RUN_OFF m east and west and SKY_M m north so the city is the
## window straight's backdrop, critique-2 item 12): Wola from 180 m up outside the glass (flat roofs, a
## street grid, trees and lit windows, the haze by the hour: SKY_DAY, SKY_DUSK, SKY_NIGHT); the window
## wall with its mullions round the plate; the navy carpet tiles (CARPET, APRON and JEANS seams); the
## track a lighter carpet (CARPET_L, more than 12 % lighter, critique-2 item 12 (a)) between low grey
## partitions with a light top edge (the drawn edge is the wall); the chequered line; the gold chevron
## pads; then the props of the track's `dress` list in chair_race.json (critique-2 item 11: a track is
## dressed by data, so the oval or a new track is a list, not code), drawn top to bottom so a lower
## prop's front covers the one behind: trading desks with monitors and seated coworkers, the lift core
## with the bank's mark on its front (an original mark: a gold crisps bag with a pretzel on bottle green,
## the `{bank}` name in the 5x7 font; nothing of the real firm's blue or its serif box), the posters,
## the lift bank with its floor counter (45), printers, ficuses, the kitchen bay (counter, espresso
## machine, fridge, stools), the round cake table and the glass meeting rooms with their signs.
##
## The crowd: every seated coworker of the dress (desks, kitchen stools, meeting rooms) is kept in
## `crowd` (its spot in metres, its band and look) so the view can stamp its cheering or hanging-head
## sprite over it.
##
## The atlas (`src(name)`, `rider(chair, heading, frame)`): six riders x 8 headings x 2 frames (legs
## tucked, legs out: the kick) of RW x RH px, the player with a white outline; four looks of a coworker
## cheering and hanging its head; the items and hazards (in-tray, sticky notes, wet-floor sign, ficus
## standing and down, the cake's three tiers, a sheet of paper, the person out of the lift, the envelope,
## the item icons, the gold arrow) and the evacuation-plan minimap.
##
## Cost: drawn once a race (the bake's ms printed by `chair_match.gd` with `--chairs-log`); nothing a
## frame. Colours are pixel_kit.gd's tokens only.

const Kit := preload("res://scripts/pixel_kit.gd")
const Sim := preload("res://scripts/chair_sim.gd")

## Metres of city drawn past the plate: east and west (the camera's run-off), north (the backdrop)
## and south.
const RUN_OFF := 8.0
const SKY_M := 3.0
const SOUTH_M := 2.0
## A rider's atlas cell (px) and the headings (0 east, then clockwise on screen in 45° steps).
const RW := 20
const RH := 24
const HEADINGS := 8
## A coworker's cell.
const CW := 14
const CH := 20
## The riders' looks by bot id ("" the player).
const LOOKS := ["you", "olek", "bozena", "brajan", "aga", "marek"]

## The bake box in metres (the floor drawn), its size in px and where the atlas starts.
var box := Rect2()
var floor_px := Vector2i.ZERO
var atlas_y := 0
var size_px := Vector2i.ZERO
var zoom := 16.0
## The seated coworkers: {"at": Vector2 m (the head), "band": "desks"|"kitchen"|"rooms", "look": int}.
var crowd: Array[Dictionary] = []
## Where the minimap's track is drawn: its box in metres and its scale (px a metre).
var mini_box := Rect2()
var mini_k := 0.0

var _pen: Kit
var _ci: CanvasItem
var _src: Dictionary = {}
var _rows: Dictionary = {}
var _solid := Color(0, 0, 0, 0)
var _rng := RandomNumberGenerator.new()


## The box (m) a track's bake covers.
static func box_of(track_id: String) -> Rect2:
	var plate: PackedVector2Array = Sim.track(track_id)["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for p in plate:
		r = r.expand(p)
	return Rect2(r.position - Vector2(RUN_OFF, SKY_M), r.size + Vector2(RUN_OFF * 2.0, SKY_M + SOUTH_M))


## Sizes the bake for `track_id` at `z` px a metre (call before sizing the bake's viewport).
func layout(track_id: String, z: float) -> void:
	zoom = z
	box = box_of(track_id)
	floor_px = Vector2i(ceili(box.size.x * z), ceili(box.size.y * z))
	atlas_y = floor_px.y + 2
	size_px = Vector2i(maxi(floor_px.x, RW * HEADINGS * 2 + 4), atlas_y + RH * LOOKS.size() + CH * 2 + 64)


## The source rect of a named sprite in the bake's texture.
func src(name: String) -> Rect2:
	return _src.get(name, Rect2())


## A rider's cell: chair index `chair` (its look by the race's ids), heading 0..7, frame 0 or 1.
func rider(chair: int, heading: int, frame: int) -> Rect2:
	return Rect2((posmod(heading, HEADINGS) * 2 + frame) * RW, atlas_y + chair * RH, RW, RH)


## A coworker's cheering (or `slump`) cell, look 0..3.
func fan(look: int, slump := false) -> Rect2:
	return Rect2(posmod(look, 4) * CW + (4 * CW if slump else 0), atlas_y + RH * LOOKS.size(), CW, CH)


## The heading cell (0..7) for a nose angle `a` (rad, screen).
static func heading_of(a: float) -> int:
	return posmod(roundi(a / (PI / 4.0)), HEADINGS)


func _m(p: Vector2) -> Vector2:
	return (p - box.position) * zoom


## Draws the whole bake: `tr` the sim's track, `dress` the track's list, `hour` the clock, `words` a
## Callable(key) -> String of chair_race.json's ui, `ids` the race's chairs (their looks), `cols` their
## chair colours.
## With `ci` null it is a dry pass: the crowd and the atlas's rects are laid out, nothing is drawn.
func bake(ci: CanvasItem, track_id: String, hour: float, words: Callable, ids: PackedStringArray, cols: Array[Color]) -> void:
	_ci = ci
	_pen = Kit.new(ci, 1.0, Vector2.ZERO)
	_rng.seed = 45
	crowd.clear()
	_src.clear()
	var tr := Sim.track(track_id)
	var raw: Dictionary = (Sim.table().get("tracks", {}) as Dictionary).get(track_id, {})
	_city(hour)
	_plate(tr)
	_track(tr)
	var dress: Array = raw.get("dress", [])
	var core: Rect2 = tr["core"]
	var items: Array = []
	for d: Array in dress:
		items.append(d)
	if core.size != Vector2.ZERO:
		items.append(["core", core.position.x, core.position.y])
	# Top to bottom: a prop's front covers what stands behind it.
	items.sort_custom(func(a: Array, b: Array) -> bool: return _foot(a) < _foot(b))
	for d: Array in items:
		_prop(d, tr, words)
	_atlas(ids, cols, tr)


static func _foot(d: Array) -> float:
	match str(d[0]):
		"floor":
			return -1000.0
		"room":
			return float(d[2]) + float(d[4])
		"core":
			return 1000.0
	return float(d[2])


# --- outside: Wola from 180 m up --------------------------------------------------------------------

func _city(hour: float) -> void:
	var p := _pen
	var w := float(size_px.x)
	var h := float(floor_px.y)
	var night := hour < 5.5 or hour >= 20.5
	var dusk := not night and (hour < 7.5 or hour >= 17.5)
	p.rect(0, 0, w, h, Kit.SLATE_D if not night else Kit.VOID)
	# Blocks of flat roofs between streets, a seeded grid (the city is far below: small).
	var y := 0.0
	while y < h:
		var bh := float(_rng.randi_range(10, 20))
		var x := -float(_rng.randi_range(0, 12))
		while x < w:
			var bw := float(_rng.randi_range(12, 28))
			_roofs(x + 1, y + 1, bw - 3, bh - 3, night)
			x += bw
		y += bh
		# Now and then a wider street with a line of light on it.
		if _rng.randf() < 0.2:
			p.rect(0, y, w, 3, Kit.INK)
			p.rect(0, y + 1, w, 1, Color(Kit.AMBER_L if night else Kit.CHALK_D, 0.35))
			y += 3
	var sky := Kit.SKY_NIGHT if night else (Kit.SKY_DUSK if dusk else Kit.SKY_DAY)
	p.rect(0, 0, w, h, Color(sky, 0.45 if not night else 0.3))
	p.rect(0, 0, w, h, Color(Kit.VOID, 0.25))


func _roofs(x: float, y: float, w: float, h: float, night: bool) -> void:
	var p := _pen
	var kind := _rng.randi() % 6
	if kind == 0:
		# A courtyard with trees.
		p.rect(x, y, w, h, Kit.CONCRETE_D if not night else Kit.SLATE_L)
		p.rect(x + 2, y + 2, w - 4, h - 4, Kit.CUCUMBER.darkened(0.45))
		for k in 2:
			p.rect(x + 3 + _rng.randf() * maxf(1.0, w - 8), y + 3 + _rng.randf() * maxf(1.0, h - 8), 3, 3, Kit.CUCUMBER.darkened(0.2))
		return
	var tone: Color = [Kit.CONCRETE, Kit.CONCRETE_D, Kit.STEEL_D, Kit.BRICK_D][_rng.randi() % 4]
	tone = tone.darkened(0.6 if night else 0.2)
	p.rect(x, y, w, h, tone)
	p.rect(x, y + h - 2, w, 2, tone.darkened(0.3))
	p.rect(x + 2, y + 2, minf(6, w - 4), 3, tone.lightened(0.15))
	var lit := Kit.AMBER_L if night else Kit.GLASS_C.darkened(0.25)
	for k in _rng.randi_range(2, 6):
		var wx := x + 2 + _rng.randf() * maxf(1.0, w - 4)
		var wy := y + 2 + _rng.randf() * maxf(1.0, h - 5)
		if night and _rng.randf() < 0.4:
			continue
		p.rect(wx, wy, 1, 1, lit)


# --- the plate, the window wall, the carpet --------------------------------------------------------

func _plate(tr: Dictionary) -> void:
	if _ci == null:
		return
	var plate: PackedVector2Array = tr["plate"]
	var pp := PackedVector2Array()
	for q in plate:
		pp.append(_m(q))
	_ci.draw_colored_polygon(pp, Kit.CARPET)
	# Carpet tiles, a metre each: every other one a quarter turn (a seam row of APRON and one of JEANS).
	var r := Rect2(plate[0], Vector2.ZERO)
	for q in plate:
		r = r.expand(q)
	for u in range(int(r.position.x), int(r.end.x)):
		for v in range(int(r.position.y), int(r.end.y)):
			var c := Vector2(u + 0.5, v + 0.5)
			if not Geometry2D.is_point_in_polygon(c, plate):
				continue
			var a := _m(Vector2(u, v))
			if (u + v) % 2 == 0:
				_pen.rect(a.x + 2, a.y + 1, zoom - 4, 1, Kit.APRON)
				_pen.rect(a.x + 2, a.y + zoom * 0.5, zoom - 4, 1, Kit.APRON)
			else:
				_pen.rect(a.x + 1, a.y + 2, 1, zoom - 4, Kit.APRON)
				_pen.rect(a.x + zoom * 0.5, a.y + 2, 1, zoom - 4, Kit.APRON)
			_pen.rect(a.x, a.y + zoom - 1, zoom, 1, Kit.JEANS)
	# The window wall: a steel frame on the plate's edge, mullions every 1.5 m, a pale glass line inside.
	for i in plate.size():
		var a := plate[i]
		var b := plate[(i + 1) % plate.size()]
		var inward := (b - a).orthogonal().normalized()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + inward * 0.5, plate) == false:
			inward = -inward
		_ci.draw_line(_m(a + inward * 0.18), _m(b + inward * 0.18), Color(Kit.GLASS_C, 0.35), 2.0)
		_ci.draw_line(_m(a), _m(b), Kit.STEEL_D, 4.0)
		_ci.draw_line(_m(a) - inward * 1.5, _m(b) - inward * 1.5, Kit.STEEL, 1.0)
		var n := int(a.distance_to(b) / 1.5)
		for k in n + 1:
			var q := _m(a.lerp(b, float(k) / maxf(1.0, n)))
			_pen.rect(q.x - 2, q.y - 2, 4, 4, Kit.STEEL)
			_pen.rect(q.x - 1, q.y - 1, 2, 2, Kit.CHROME)


# --- the track: lighter carpet between partitions, the line, the pads -------------------------------

func _track(tr: Dictionary) -> void:
	if _ci == null:
		return
	var c: PackedVector2Array = tr["cx"]
	var nn: PackedVector2Array = tr["nx"]
	var hw: PackedFloat64Array = tr["hwx"]
	var cnt := int(tr["count"])
	for i in cnt:
		var j := (i + 1) % cnt
		_ci.draw_colored_polygon(PackedVector2Array([_m(c[i] + nn[i] * hw[i]), _m(c[j] + nn[j] * hw[j]),
				_m(c[j] - nn[j] * hw[j]), _m(c[i] - nn[i] * hw[i])]), Kit.CARPET_L)
	# A faint dashed centre stripe of the carpet's pattern (it tells the way at speed).
	for i in range(0, cnt, 8):
		var q := _m(c[i])
		_pen.rect(q.x - 1, q.y - 1, 2, 2, Kit.CARPET_L.lightened(0.12))
	# The partitions: 4 px of grey outside each edge, the light top edge on the track side.
	var off := 2.0 / zoom
	for side: float in [1.0, -1.0]:
		var body := PackedVector2Array()
		var top := PackedVector2Array()
		for i in cnt + 1:
			var k := i % cnt
			body.append(_m(c[k] + nn[k] * side * (hw[k] + off)))
			top.append(_m(c[k] + nn[k] * side * (hw[k] + 0.4 / zoom)))
		_ci.draw_polyline(body, Kit.CONCRETE_D, 4.0)
		_ci.draw_polyline(top, Kit.LINE, 1.0)
	# The start line: a chequer across the track at sample 0.
	var t0 := Vector2(nn[0].y, -nn[0].x)
	var cells := maxi(2, roundi(hw[0] * 2.0 / 0.5))
	for j in cells:
		for r in 2:
			var a := c[0] - nn[0] * hw[0] + nn[0] * (hw[0] * 2.0 / cells) * j + t0 * (0.25 * r - 0.25)
			var col := Kit.LINE if (j + r) % 2 == 0 else Kit.INK
			_quad(a, t0 * 0.25, nn[0] * (hw[0] * 2.0 / cells), col)
	# The pads: gold chevrons pointing the way, on a dark plate.
	for pd: Array in tr["pads"]:
		var s0 := float(pd[0])
		var s1 := float(pd[1])
		var k := int(roundi((s0 + s1) * 0.5 / float(tr["ds"]))) % cnt
		var mid := c[k] + nn[k] * float(pd[2])
		var tg := Vector2(nn[k].y, -nn[k].x)
		var w := float(pd[3])
		_quad(mid - tg * (s1 - s0) * 0.55 - nn[k] * (w + 0.1), tg * (s1 - s0) * 1.1, nn[k] * (w * 2.0 + 0.2), Kit.INK)
		for m in 3:
			var o := mid + tg * ((s1 - s0) * (m / 3.0 - 0.33))
			var tip := _m(o + tg * 0.35)
			_ci.draw_colored_polygon(PackedVector2Array([_m(o + nn[k] * w), tip, _m(o - nn[k] * w),
					_m(o - nn[k] * w + tg * 0.18), _m(o + tg * 0.53), _m(o + nn[k] * w + tg * 0.18)]), Kit.GOLD)


func _quad(a: Vector2, u: Vector2, v: Vector2, col: Color) -> void:
	_ci.draw_colored_polygon(PackedVector2Array([_m(a), _m(a + u), _m(a + u + v), _m(a + v)]), col)


# --- props --------------------------------------------------------------------------------------

func _prop(d: Array, tr: Dictionary, words: Callable) -> void:
	var at := _m(Vector2(float(d[1]), float(d[2])))
	var x := roundf(at.x)
	var y := roundf(at.y)
	match str(d[0]):
		"desk":
			_desk(x, y, str(d[3]) if d.size() > 3 else "s", Vector2(float(d[1]), float(d[2])))
		"core":
			_core(tr["core"], words)
		"lifts":
			_lifts(x, y)
		"printer":
			_printer(x, y)
		"ficus":
			_ficus(x, y, 1.0)
		"plant":
			_ficus(x, y, 0.7)
		"cooler":
			_cooler(x, y)
		"kitchen":
			_kitchen(x, y)
		"stool":
			_stool(x, y, Vector2(float(d[1]), float(d[2])))
		"table":
			_table(x, y)
		"room":
			_room(x, y, float(d[3]) * zoom, float(d[4]) * zoom, str(words.call(str(d[5]))) if d.size() > 5 else "", Vector2(float(d[1]), float(d[2])), d)
		"sofa":
			_sofa(x, y)
		"floor":
			_tiles(x, y, float(d[3]) * zoom, float(d[4]) * zoom)
		"bar":
			_bar(x, y)
		"poster":
			_poster(x, y, str(words.call(str(d[3]))))


## A seated coworker at canvas px (x, foot), facing the camera (`face` "s") or away ("n"); kept in the crowd.
func _sit(x: float, foot: float, face: String, band: String, at_m: Vector2) -> void:
	var look := crowd.size() % 4
	_person(x, foot, look, face, "")
	crowd.append({"at": at_m, "band": band, "look": look, "px": Vector2(x, foot), "face": face})


## A small coworker (about 10 x 16 px): `pose` "" | "cheer" | "slump" | "walk"; `face` "s" or "n".
func _person(x: float, foot: float, look: int, face: String, pose: String) -> void:
	var p := _pen
	var skin: Color = Kit.SKIN[look % 4]
	var hair: Color = [Kit.HAIR_BR, Kit.HAIR_BK, Kit.HAIR_BL, Kit.COPPER][look % 4]
	var shirt: Color = [Kit.LINE, Kit.COBALT_L, Kit.PEARL, Kit.SAUCE_P][look % 4]
	var hy := foot - 15.0 + (2.0 if pose == "slump" else 0.0)
	if pose == "walk":
		p.rect(x - 3, foot - 5, 2, 5, Kit.JEANS)
		p.rect(x + 1, foot - 5, 2, 5, Kit.JEANS)
	p.rect(x - 4, hy + 6, 8, 6, shirt)
	p.rect(x - 4, hy + 6, 2, 6, shirt.darkened(0.15))
	if look % 2 == 0 and face == "s":
		p.rect(x, hy + 7, 1, 4, Kit.COBALT_D)
	p.rect(x - 3, hy, 6, 6, skin)
	if face == "n":
		p.rect(x - 3, hy - 1, 6, 6, hair)
	else:
		p.rect(x - 3, hy - 1, 6, 2, hair)
		p.rect(x - 3, hy, 1, 3, hair)
		if pose == "slump":
			p.rect(x - 2, hy + 3, 4, 1, Kit.INK)
		else:
			p.px(x - 2, hy + 3, Kit.INK)
			p.px(x + 1, hy + 3, Kit.INK)
		if pose == "cheer":
			p.rect(x - 1, hy + 4, 2, 1, Kit.MOUTH)
	match pose:
		"cheer":
			p.rect(x - 6, hy - 1, 2, 7, shirt)
			p.rect(x + 4, hy - 1, 2, 7, shirt)
			p.rect(x - 6, hy - 3, 2, 2, skin)
			p.rect(x + 4, hy - 3, 2, 2, skin)
		"slump":
			p.rect(x - 5, hy + 8, 1, 4, shirt)
			p.rect(x + 4, hy + 8, 1, 4, shirt)
		_:
			p.rect(x - 5, hy + 7, 1, 4, shirt)
			p.rect(x + 4, hy + 7, 1, 4, shirt)


## A trading desk pod (2.4 m): a wood top, two monitors, a grey partition at the back, a coworker in
## its chair; `face` "s": the coworker sits behind it, facing the camera; "n": in front, back to us.
func _desk(x: float, y: float, face: String, at_m: Vector2) -> void:
	var p := _pen
	var w := 2.4 * zoom
	if face == "s":
		# The partition and the coworker behind the desk.
		p.rect(x - w * 0.5, y - 14, w, 3, Kit.CONCRETE)
		p.rect(x - w * 0.5, y - 11, w, 1, Kit.CONCRETE_D)
		p.rect(x - 6, y - 7, 12, 6, Kit.SLATE_L)
		_sit(x, y - 1, "s", "desks", at_m)
	# The top and its front.
	p.rect(x - w * 0.5, y - 2, w, 7, Kit.WOOD)
	p.rect(x - w * 0.5, y - 2, w, 1, Kit.WOOD_L)
	p.rect(x - w * 0.5, y + 5, w, 3, Kit.WOOD_D)
	# Two monitors (the screen to the side that sits at it), a mug, a note.
	for k in 2:
		var mx := x - 13 + k * 15
		if face == "s":
			p.rect(mx, y - 4, 11, 6, Kit.SLATE_D)
			p.rect(mx + 1, y - 3, 9, 1, Kit.STEEL_D)
		else:
			p.rect(mx, y - 4, 11, 7, Kit.SLATE_D)
			p.rect(mx + 1, y - 3, 9, 5, Kit.COBALT_L)
			p.rect(mx + 2, y - 2, 4, 1, Kit.GLASS_C)
			p.rect(mx + 2, y, 6, 1, Kit.COBALT)
		p.rect(mx + 4, y + 2, 3, 1, Kit.STEEL_D)
	p.rect(x + 15, y + 1, 3, 3, Kit.LINE)
	p.rect(x + 18, y + 2, 1, 1, Kit.LINE)
	p.rect(x - 18, y + 1, 4, 3, Kit.FRIES)
	if face == "n":
		# The coworker in front, back to the camera, and the partition at the desk's far side.
		p.rect(x - w * 0.5, y - 7, w, 3, Kit.CONCRETE)
		_sit(x, y + 14, "n", "desks", at_m)
		p.rect(x - 6, y + 10, 12, 6, Kit.SLATE_L)
		p.rect(x - 6, y + 10, 12, 1, Kit.STEEL_D)


## The lift core: its roof, its front (south) face with the bank's mark between two posters.
func _core(r: Rect2, words: Callable) -> void:
	var p := _pen
	var a := _m(r.position)
	var b := _m(r.end)
	var face := 2.6 * zoom
	p.rect(a.x, a.y, b.x - a.x, b.y - a.y - face, Kit.CONCRETE_D)
	p.rect(a.x, a.y, b.x - a.x, 2, Kit.CONCRETE)
	p.rect(a.x, a.y, 2, b.y - a.y - face, Kit.CONCRETE)
	# Roof: panels, vents, the lift machine room.
	for gx in range(int(a.x) + 16, int(b.x) - 4, 32):
		p.rect(gx, a.y + 2, 1, b.y - a.y - face - 2, Kit.SLATE_L)
	for gy in range(int(a.y) + 16, int(b.y - face) - 4, 32):
		p.rect(a.x + 2, gy, b.x - a.x - 2, 1, Kit.SLATE_L)
	for k in 4:
		var vx := a.x + 20 + k * (b.x - a.x - 50) / 3.0
		p.rect(vx, a.y + 18, 14, 10, Kit.STEEL_D)
		p.rect(vx + 2, a.y + 20, 10, 2, Kit.SLATE_L)
		p.rect(vx + 2, a.y + 24, 10, 2, Kit.SLATE_L)
	var mx := (a.x + b.x) * 0.5
	p.rect(mx - 40, a.y + 60, 80, 50, Kit.CONCRETE)
	p.rect(mx - 40, a.y + 60, 80, 3, Kit.CHROME)
	p.rect(mx - 36, a.y + 70, 72, 34, Kit.STEEL_D)
	for k in 6:
		p.rect(mx - 32 + k * 12, a.y + 74, 6, 26, Kit.SLATE_L)
	p.text("45", mx, a.y + 120, Kit.GOLD, 2, true)
	# The front face.
	var fy := b.y - face
	p.rect(a.x, fy, b.x - a.x, face, Kit.CONCRETE)
	p.rect(a.x, fy, b.x - a.x, 2, Kit.CHROME)
	p.rect(a.x, b.y - 3, b.x - a.x, 3, Kit.CONCRETE_D)
	for k in range(int(a.x) + 24, int(b.x) - 8, 48):
		p.rect(k, fy + 2, 1, face - 5, Kit.CONCRETE_D)
	# The bank's mark: a gold crisps bag with a pretzel, on bottle green; the name in the 5x7 font.
	var lw := 104.0
	var lx := mx - lw * 0.5
	var ly := fy + 4
	p.rect(lx, ly, lw, face - 9, Kit.BOTTLE)
	p.frame(lx, ly, lw, face - 9, Kit.GOLD)
	var bx := lx + 8
	var by := ly + 5
	p.rect(bx + 1, by, 18, 2, Kit.GOLD)
	p.rect(bx, by + 2, 20, 24, Kit.GOLD)
	p.rect(bx + 1, by + 26, 18, 2, Kit.GOLD)
	p.rect(bx, by + 2, 20, 1, Kit.AMBER_L)
	p.rect(bx + 17, by + 3, 2, 22, Kit.AMBER)
	for k in 5:
		p.px(bx + 1 + k * 4, by + 1, Kit.AMBER)
		p.px(bx + 1 + k * 4, by + 27, Kit.AMBER)
	# The pretzel on the bag, in bottle green.
	var pretzel := [".###..###.", "#...##...#", "#...##...#", "#..#..#..#", ".##....##.", "..#....#..", "..######.."]
	for ry in pretzel.size():
		var row: String = pretzel[ry]
		for rx in row.length():
			if row[rx] == "#":
				p.rect(bx + rx * 2, by + 6 + ry * 2, 2, 2, Kit.BOTTLE)
	var bank: Array = Sim.table().get("bank", ["", ""])
	var name := str(bank[1]).to_upper()
	var parts := name.split(" ")
	for k in parts.size():
		p.text(parts[k], lx + 34, ly + 3 + k * 11, Kit.GOLD)
	p.rect(lx + 34, ly + 26, 60, 1, Kit.GOLD.darkened(0.3))
	# Two posters either side: Polish capitals, white on cobalt and ink on gold.
	var w1 := str(words.call("poster_1"))
	_poster(lx - 10 - _poster_w(w1), fy + 6, w1)
	_poster(lx + lw + 10, fy + 6, str(words.call("poster_2")), true)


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
	p.rect(x, y, w, h, Kit.GOLD if gold else Kit.COBALT_D)
	p.frame(x, y, w, h, Kit.LINE if not gold else Kit.WOOD_D)
	for k in lines.size():
		p.text(lines[k], x + w * 0.5, y + k * 9.0, Kit.INK if gold else Kit.LINE, 1, true)


## The lift bank of the lobby: a steel block, two chrome doors on its front, the floor counter (45).
func _lifts(x: float, y: float) -> void:
	var p := _pen
	var w := 4.0 * zoom
	var top := 5.5 * zoom
	p.rect(x, y - top, w, top - 34, Kit.STEEL_D)
	p.rect(x, y - top, w, 2, Kit.STEEL)
	p.rect(x, y - 34, w, 34, Kit.STEEL)
	p.rect(x, y - 34, w, 2, Kit.CHROME)
	for k in 2:
		var dx := x + 6 + k * 30
		p.rect(dx, y - 26, 22, 26, Kit.CHROME)
		p.rect(dx + 10, y - 26, 2, 26, Kit.STEEL_D)
		p.rect(dx, y - 26, 22, 1, Kit.LINE)
		p.rect(dx + 6, y - 33, 10, 6, Kit.INK)
		p.text("45", dx + 11, y - 36, Kit.GO, 1, true)


func _printer(x: float, y: float) -> void:
	var p := _pen
	p.rect(x - 9, y - 12, 18, 12, Kit.CHROME)
	p.rect(x - 9, y - 12, 18, 3, Kit.LINE)
	p.rect(x - 7, y - 8, 14, 2, Kit.SLATE_D)
	p.rect(x - 6, y - 15, 12, 3, Kit.LINE)
	p.px(x + 6, y - 5, Kit.GO)
	p.px(x + 4, y - 5, Kit.ALERT)
	p.rect(x - 9, y, 18, 2, Kit.STEEL_D)


## A potted ficus (or a smaller plant, `s` 0.7).
func _ficus(x: float, y: float, s: float) -> void:
	var p := _pen
	p.rect(x - 5 * s, y - 7 * s, 10 * s, 7 * s, Kit.BRICK_L)
	p.rect(x - 5 * s, y - 7 * s, 10 * s, 1, Kit.COPPER)
	p.disc(x, y - 14 * s, 8 * s, 7 * s, Kit.CUCUMBER.darkened(0.25))
	p.disc(x - 3 * s, y - 17 * s, 5 * s, 4 * s, Kit.CUCUMBER)
	p.disc(x + 3 * s, y - 12 * s, 4 * s, 3 * s, Kit.LETTUCE)


func _cooler(x: float, y: float) -> void:
	var p := _pen
	p.rect(x - 4, y - 14, 8, 14, Kit.LINE)
	p.rect(x - 4, y - 2, 8, 2, Kit.CHALK_D)
	p.rect(x - 3, y - 24, 6, 10, Kit.GLASS_C)
	p.rect(x - 3, y - 24, 2, 10, Kit.COBALT_L)
	p.px(x - 2, y - 10, Kit.ALERT)
	p.px(x + 1, y - 10, Kit.COBALT_L)


## The kitchen bay's counter (8 m): an espresso machine, a fridge, cups, a fruit bowl.
func _kitchen(x: float, y: float) -> void:
	var p := _pen
	var w := 8.0 * zoom
	p.rect(x, y - 30, w, 18, Kit.TILE)
	for k in range(0, int(w), 8):
		p.rect(x + k, y - 30, 1, 18, Kit.GROUT)
	p.rect(x, y - 12, w, 6, Kit.WOOD_L)
	p.rect(x, y - 6, w, 6, Kit.WOOD_D)
	for k in range(4, int(w) - 4, 16):
		p.rect(x + k + 6, y - 4, 4, 1, Kit.STEEL)
	# The espresso machine.
	var ex := x + 10
	p.rect(ex, y - 26, 22, 15, Kit.STEEL)
	p.rect(ex, y - 26, 22, 2, Kit.CHROME)
	p.rect(ex + 3, y - 21, 16, 3, Kit.INK)
	p.px(ex + 4, y - 20, Kit.GO)
	p.px(ex + 7, y - 20, Kit.AMBER)
	p.rect(ex + 5, y - 16, 3, 3, Kit.INK)
	p.rect(ex + 14, y - 16, 3, 3, Kit.INK)
	p.rect(ex + 5, y - 13, 3, 2, Kit.LINE)
	p.rect(ex + 2, y - 30, 4, 4, Kit.LINE)
	p.rect(ex + 7, y - 30, 4, 4, Kit.LINE)
	# Cups and a fruit bowl.
	for k in 4:
		p.rect(x + 40 + k * 5, y - 15, 3, 3, Kit.LINE)
	p.rect(x + 66, y - 15, 12, 3, Kit.WOOD)
	p.px(x + 68, y - 16, Kit.TOMATO)
	p.px(x + 71, y - 16, Kit.LETTUCE)
	p.px(x + 74, y - 16, Kit.FRIES)
	# The fridge at the end.
	var fx := x + w - 20
	p.rect(fx, y - 40, 18, 40, Kit.FRIDGE)
	p.rect(fx, y - 40, 18, 2, Kit.LINE)
	p.rect(fx, y - 24, 18, 1, Kit.CHALK_D)
	p.rect(fx + 14, y - 36, 1, 8, Kit.STEEL_D)
	p.rect(fx + 14, y - 20, 1, 10, Kit.STEEL_D)
	p.rect(fx + 3, y - 34, 4, 4, Kit.FRIES)
	# A sign over it, the kitchen's own rule.
	p.rect(x + 46, y - 38, 30, 7, Kit.INK)
	p.text("KAWA", x + 61, y - 40, Kit.AMBER, 1, true)


## A kitchen stool with its coworker.
func _stool(x: float, y: float, at_m: Vector2) -> void:
	var p := _pen
	p.rect(x - 1, y - 4, 2, 4, Kit.STEEL_D)
	p.rect(x - 4, y, 8, 1, Kit.STEEL_D)
	p.rect(x - 4, y - 6, 8, 2, Kit.WOOD)
	_sit(x, y - 5, "s", "kitchen", at_m)


## The round table at the omega's heart, its tablecloth and a stack of plates.
func _table(x: float, y: float) -> void:
	var p := _pen
	p.disc(x, y + 3, 17, 7, Color(Kit.VOID, 0.35))
	p.disc(x, y, 17, 11, Kit.PEARL)
	p.disc(x, y - 1, 15, 9, Kit.LINE)
	for k in 6:
		var a := TAU * k / 6.0
		p.rect(x + cos(a) * 11 - 2, y + sin(a) * 6 - 1, 4, 2, Kit.SAUCE_P)
	p.rect(x - 3, y - 2, 6, 3, Kit.CHALK_D)


## A glass meeting room `w` x `h` px from (x, y): a pale floor, a table, two coworkers, glass walls and
## its sign; `d[6]` the number of people (default 2).
func _room(x: float, y: float, w: float, h: float, sign: String, at_m: Vector2, d: Array) -> void:
	var p := _pen
	p.rect(x, y, w, h, Kit.SLATE_L)
	p.rect(x, y, w, 6, Kit.STEEL_D)
	var tx := x + w * 0.5
	var ty := y + h * 0.4
	var people := int(d[6]) if d.size() > 6 else 2
	for k in people:
		var px_ := tx - 22 + k * 44.0 / maxf(1.0, people - 1)
		_sit(px_, ty - 4, "s", "rooms", at_m + Vector2((px_ - x) / zoom, (ty - 8 - y) / zoom))
	p.rect(tx - 30, ty - 4, 60, 12, Kit.WOOD)
	p.rect(tx - 30, ty - 4, 60, 1, Kit.WOOD_L)
	p.rect(tx - 30, ty + 8, 60, 3, Kit.WOOD_D)
	p.rect(tx - 8, ty - 1, 16, 5, Kit.LINE)
	# A whiteboard on the back wall with a chart going up.
	p.rect(x + 8, y + 8, 28, 14, Kit.LINE)
	p.rect(x + 11, y + 18, 3, 2, Kit.ALERT)
	p.rect(x + 16, y + 15, 3, 5, Kit.COBALT)
	p.rect(x + 21, y + 12, 3, 8, Kit.GO)
	p.rect(x + 26, y + 10, 3, 10, Kit.GOLD)
	# The glass: a pale wash, bright edges, the door gap.
	p.rect(x, y, w, h, Color(Kit.GLASS_C, 0.18))
	p.rect(x, y, 2, h, Kit.GLASS_C)
	p.rect(x + w - 2, y, 2, h, Kit.GLASS_C)
	p.rect(x, y + h - 2, w * 0.4, 2, Kit.GLASS_C)
	p.rect(x + w * 0.6, y + h - 2, w * 0.4, 2, Kit.GLASS_C)
	for k in range(int(x) + 12, int(x + w) - 4, 24):
		p.rect(k, y + h - 6, 1, 6, Kit.STEEL)
	if sign != "":
		var sw := Kit.text_w(sign) + 8.0
		p.rect(x + w - sw - 6, y + h - 13, sw, 10, Kit.INK)
		p.text(sign, x + w - sw - 2, y + h - 14, Kit.LINE)


## The kitchen's floor: pale tiles, a half-metre grid.
func _tiles(x: float, y: float, w: float, h: float) -> void:
	var p := _pen
	p.rect(x, y, w, h, Kit.GROUT.darkened(0.35))
	var t := zoom * 0.5
	var j := 0
	var yy := 0.0
	while yy < h:
		var xx := 0.0
		var i := 0
		while xx < w:
			p.rect(x + xx, y + yy, minf(t - 1, w - xx), minf(t - 1, h - yy), Kit.TILE.darkened(0.45 if (i + j) % 2 == 0 else 0.38))
			xx += t
			i += 1
		yy += t
		j += 1


## A high table between two stools, a laptop and a cup on it.
func _bar(x: float, y: float) -> void:
	var p := _pen
	p.rect(x - 1, y - 6, 2, 6, Kit.STEEL_D)
	p.rect(x - 14, y - 10, 28, 5, Kit.WOOD)
	p.rect(x - 14, y - 10, 28, 1, Kit.WOOD_L)
	p.rect(x - 6, y - 13, 9, 3, Kit.SLATE_L)
	p.rect(x + 6, y - 12, 3, 2, Kit.LINE)


func _sofa(x: float, y: float) -> void:
	var p := _pen
	p.rect(x - 16, y - 12, 32, 6, Kit.COBALT_D)
	p.rect(x - 16, y - 6, 32, 6, Kit.COBALT)
	p.rect(x - 18, y - 10, 3, 10, Kit.COBALT_D)
	p.rect(x + 15, y - 10, 3, 10, Kit.COBALT_D)


# --- the atlas ----------------------------------------------------------------------------------

func _atlas(ids: PackedStringArray, cols: Array[Color], tr: Dictionary) -> void:
	var p := _pen
	p.rect(0, floor_px.y, size_px.x, size_px.y - floor_px.y, Color(0, 0, 0, 0))
	for i in ids.size():
		var look := "you" if i == 0 else ids[i]
		for h in HEADINGS:
			for f in 2:
				var r := rider(i, h, f)
				if i == 0:
					_solid = Kit.LINE
					for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
						_rider_px(r.position.x + o.x, r.position.y + o.y, h, f, cols[i], look)
					_solid = Color(0, 0, 0, 0)
				_rider_px(r.position.x, r.position.y, h, f, cols[i], look)
	# The crowd's two poses, four looks each.
	for look in 4:
		var r := fan(look)
		_person(r.position.x + CW * 0.5, r.position.y + CH - 1, look, "s", "cheer")
		var q := fan(look, true)
		_person(q.position.x + CW * 0.5, q.position.y + CH - 1, look, "s", "slump")
	var y := float(atlas_y + RH * LOOKS.size() + CH + 2)
	var x := 0.0
	x = _put("tray", x, y, 14, 10, func(a: Vector2) -> void:
		p.rect(a.x, a.y + 3, 14, 7, Kit.STEEL_D)
		p.rect(a.x + 1, a.y + 4, 12, 5, Kit.CHROME)
		p.rect(a.x + 2, a.y + 1, 10, 6, Kit.LINE)
		p.rect(a.x + 4, a.y + 3, 6, 1, Kit.CHALK_D)
		p.rect(a.x + 4, a.y + 5, 4, 1, Kit.CHALK_D))
	x = _put("tray_empty", x, y, 14, 10, func(a: Vector2) -> void:
		p.rect(a.x, a.y + 3, 14, 7, Kit.STEEL_D)
		p.rect(a.x + 1, a.y + 4, 12, 5, Kit.SLATE_L))
	x = _put("notes", x, y, 20, 20, func(a: Vector2) -> void:
		for k in 7:
			var nx: float = a.x + [2, 9, 13, 4, 10, 1, 14][k]
			var ny: float = a.y + [3, 1, 8, 10, 13, 15, 15][k]
			p.rect(nx, ny, 5, 4, [Kit.FRIES, Kit.SAUCE_P, Kit.LETTUCE, Kit.FRIES][k % 4])
			p.rect(nx, ny, 5, 1, Color(Kit.LINE, 0.6)))
	x = _put("wet", x, y, 10, 14, func(a: Vector2) -> void:
		p.rect(a.x + 1, a.y + 13, 8, 1, Color(Kit.VOID, 0.4))
		p.rect(a.x + 3, a.y, 4, 2, Kit.FRIES)
		p.rect(a.x + 2, a.y + 2, 6, 5, Kit.FRIES)
		p.rect(a.x + 1, a.y + 7, 8, 6, Kit.FRIES)
		p.rect(a.x + 4, a.y + 4, 2, 4, Kit.INK)
		p.px(a.x + 4, a.y + 10, Kit.INK)
		p.px(a.x + 6, a.y + 11, Kit.INK))
	x = _put("wet_down", x, y, 14, 8, func(a: Vector2) -> void:
		p.rect(a.x, a.y + 2, 14, 6, Kit.FRIES.darkened(0.2))
		p.rect(a.x + 5, a.y + 4, 4, 2, Kit.INK)
		p.rect(a.x + 9, a.y + 5, 4, 2, Kit.COBALT_L))
	x = _put("ficus", x, y, 16, 20, func(a: Vector2) -> void:
		_ficus(a.x + 8, a.y + 19, 0.9))
	x = _put("ficus_down", x, y, 20, 10, func(a: Vector2) -> void:
		p.rect(a.x, a.y + 4, 7, 6, Kit.BRICK_L)
		p.disc(a.x + 13, a.y + 6, 7, 4, Kit.CUCUMBER.darkened(0.25))
		p.disc(a.x + 15, a.y + 5, 4, 3, Kit.CUCUMBER)
		p.rect(a.x + 4, a.y + 8, 5, 2, Kit.WOOD_D))
	for t in 3:
		var tiers := t + 1
		x = _put("cake%d" % tiers, x, y, 18, 16, func(a: Vector2) -> void:
			p.rect(a.x + 1, a.y + 13, 16, 2, Kit.LINE)
			for k in tiers:
				var w := 14.0 - k * 4.0
				var ty := a.y + 9 - k * 4
				p.rect(a.x + 9 - w * 0.5, ty, w, 4, Kit.SAUCE_P)
				p.rect(a.x + 9 - w * 0.5, ty, w, 1, Kit.PEARL)
			p.rect(a.x + 8, a.y + 9 - tiers * 4 - 3, 2, 3, Kit.LINE)
			p.px(a.x + 8, a.y + 9 - tiers * 4 - 4, Kit.AMBER))
	x = _put("sheet", x, y, 7, 6, func(a: Vector2) -> void:
		p.rect(a.x, a.y, 7, 6, Kit.LINE)
		p.rect(a.x + 1, a.y + 2, 5, 1, Kit.CHALK_D)
		p.rect(a.x + 1, a.y + 4, 3, 1, Kit.CHALK_D))
	x = _put("person", x, y, 14, 20, func(a: Vector2) -> void:
		_person(a.x + 7, a.y + 19, 3, "s", "walk")
		p.rect(a.x + 9, a.y + 9, 5, 6, Kit.LINE)
		p.rect(a.x + 10, a.y + 11, 3, 1, Kit.CHALK_D))
	x = _put("env", x, y, 11, 8, func(a: Vector2) -> void:
		p.rect(a.x, a.y, 11, 8, Kit.LINE)
		p.frame(a.x, a.y, 11, 8, Kit.ALERT)
		p.rect(a.x + 2, a.y + 2, 2, 1, Kit.ALERT)
		p.rect(a.x + 4, a.y + 3, 3, 1, Kit.ALERT)
		p.rect(a.x + 7, a.y + 2, 2, 1, Kit.ALERT))
	x = _put("arrow", x, y, 9, 9, func(a: Vector2) -> void:
		p.rect(a.x + 3, a.y, 3, 9, Kit.GOLD)
		p.rect(a.x, a.y + 3, 9, 3, Kit.GOLD))
	y += 22.0
	x = 0.0
	x = _put("i_espresso", x, y, 16, 16, func(a: Vector2) -> void:
		p.rect(a.x + 3, a.y + 6, 9, 7, Kit.LINE)
		p.rect(a.x + 12, a.y + 8, 2, 3, Kit.LINE)
		p.rect(a.x + 4, a.y + 6, 7, 2, Kit.WOOD_D)
		p.rect(a.x + 2, a.y + 13, 12, 2, Kit.CHALK_D)
		p.rect(a.x + 5, a.y + 1, 1, 3, Kit.CHALK_D)
		p.rect(a.x + 8, a.y + 2, 1, 3, Kit.CHALK_D))
	x = _put("i_notes", x, y, 16, 16, func(a: Vector2) -> void:
		p.rect(a.x + 4, a.y + 2, 10, 10, Kit.FRIES.darkened(0.2))
		p.rect(a.x + 2, a.y + 4, 10, 10, Kit.FRIES)
		p.rect(a.x + 4, a.y + 7, 6, 1, Kit.INK)
		p.rect(a.x + 4, a.y + 10, 4, 1, Kit.INK))
	x = _put("i_ooo", x, y, 16, 16, func(a: Vector2) -> void:
		p.disc(a.x + 8, a.y + 8, 6, 6, Kit.GO)
		p.rect(a.x + 7, a.y + 4, 2, 5, Kit.INK)
		p.rect(a.x + 8, a.y + 8, 3, 2, Kit.INK))
	x = _put("i_reply_all", x, y, 16, 16, func(a: Vector2) -> void:
		p.rect(a.x + 1, a.y + 4, 14, 9, Kit.LINE)
		p.frame(a.x + 1, a.y + 4, 14, 9, Kit.ALERT)
		for k in 3:
			p.rect(a.x + 3 + k * 2, a.y + 6 + k, 2, 1, Kit.ALERT)
			p.rect(a.x + 11 - k * 2, a.y + 6 + k, 2, 1, Kit.ALERT)
		p.rect(a.x + 10, a.y, 6, 4, Kit.ALERT)
		p.text("!", a.x + 12, a.y - 3, Kit.LINE))
	_minimap(x + 2, y, tr)


## A sprite `name` of `w` x `h` px drawn by `draw` at the cursor (x, y): its source rect kept; the next x.
func _put(name: String, x: float, y: float, w: float, h: float, draw: Callable) -> float:
	_src[name] = Rect2(x, y, w, h)
	draw.call(Vector2(x, y))
	return x + w + 2


## The evacuation-plan minimap: the track's outline in pale green on a dark card, 44 x 32 px inside.
func _minimap(x: float, y: float, tr: Dictionary) -> void:
	var p := _pen
	var plate: PackedVector2Array = tr["plate"]
	var r := Rect2(plate[0], Vector2.ZERO)
	for q in plate:
		r = r.expand(q)
	var k := minf(42.0 / r.size.x, 30.0 / r.size.y)
	mini_box = r
	mini_k = k
	_src["minimap"] = Rect2(x, y, 46, 34)
	p.card(x, y, 46, 34, Color(Kit.INK, 0.85), Kit.GO.darkened(0.3))
	var o := Vector2(x + 2 + (42.0 - r.size.x * k) * 0.5, y + 2 + (30.0 - r.size.y * k) * 0.5)
	var c: PackedVector2Array = tr["cx"]
	for i in range(0, c.size(), 2):
		var q := o + (c[i] - r.position) * k
		p.rect(q.x, q.y, 1, 1, Kit.GO)
	var core: Rect2 = tr["core"]
	if core.size != Vector2.ZERO:
		var a := o + (core.position - r.position) * k
		p.rect(a.x, a.y, core.size.x * k, core.size.y * k, Kit.SLATE_L)
	var l := o + (c[0] - r.position) * k
	p.rect(l.x - 1, l.y - 1, 2, 3, Kit.LINE)


## The minimap's spot (px inside its sprite) for a point in metres.
func mini_at(p: Vector2) -> Vector2:
	return Vector2(2 + (42.0 - mini_box.size.x * mini_k) * 0.5, 2 + (30.0 - mini_box.size.y * mini_k) * 0.5) + (p - mini_box.position) * mini_k


# --- a rider ------------------------------------------------------------------------------------

func _c(c: Color) -> Color:
	return _solid if _solid.a > 0.0 else c


func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	if w < 0.0:
		x += w
		w = -w
	if h < 0.0:
		y += h
		h = -h
	_pen.rect(x, y, w, h, _c(c))


## One rider in its chair, its cell's top left at (ox, oy): heading `h` (0 east, clockwise), `frame` 1
## the kick (legs out), the chair back `col`, the person `look`.
func _rider_px(ox: float, oy: float, h: int, frame: int, col: Color, look: String) -> void:
	var d := Vector2.from_angle(h * PI / 4.0)
	var dx := roundi(d.x)
	var dy := roundi(d.y)
	var cx := ox + RW * 0.5
	var gy := oy + RH - 1
	var skin: Color = Kit.SKIN[0]
	var hair := Kit.HAIR_BR
	var shirt := Kit.LINE
	match look:
		"olek":
			hair = Kit.HAIR_BL
		"bozena":
			hair = Kit.HAIR_GR
			skin = Kit.SKIN[1]
		"brajan":
			hair = Kit.HAIR_BK
			skin = Kit.SKIN[2]
		"aga":
			hair = Kit.COPPER
		"marek":
			hair = Kit.HAIR_BK
			skin = Kit.SKIN[3]
	# The castor star and the post.
	_r(cx - 6, gy - 2, 12, 2, Kit.INK)
	_r(cx - 7, gy - 1, 1, 1, Kit.STEEL_D)
	_r(cx + 6, gy - 1, 1, 1, Kit.STEEL_D)
	_r(cx - 1, gy - 6, 2, 4, Kit.STEEL_D)
	# The seat.
	_r(cx - 5, gy - 9, 10, 3, col.darkened(0.35))
	var back_front := dy < 0
	if not back_front:
		_back(cx, gy, dx, dy, col)
	# The legs: along the heading from the hips; out further on the kick frame.
	var leg := 4.0 + 3.0 * frame
	if dy >= 0 or dx != 0:
		var hip := Vector2(cx + dx * 1.0, gy - 8)
		var foot := hip + Vector2(dx, maxf(0.0, dy)) * leg
		if dx == 0:
			_r(cx - 3, gy - 8, 2, leg + 1, Kit.JEANS)
			_r(cx + 1, gy - 8, 2, leg + 1 - frame * 2, Kit.JEANS)
			_r(cx - 3, gy - 8 + leg, 2, 2, Kit.INK)
			_r(cx + 1, gy - 8 + leg - frame * 2, 2, 2, Kit.INK)
		else:
			_r(hip.x, hip.y, foot.x - hip.x, 2, Kit.JEANS)
			_r(hip.x, hip.y + 2, (foot.x - hip.x) * (0.6 if frame == 1 else 1.0), 1, Kit.JEANS.darkened(0.2))
			_r(foot.x - (1 if dx < 0 else 0), foot.y + (dy * 2.0 if dy > 0 else 0.0), 2 * dx, 3, Kit.INK)
			if dy > 0:
				_r(foot.x, hip.y, dx, foot.y - hip.y + 2, Kit.JEANS)
	# The torso, the arms on the armrests, the head.
	var tx := cx - 3 + dx
	_r(tx, gy - 15, 6, 7, shirt)
	_r(tx - 1, gy - 13, 1, 4, shirt.darkened(0.12))
	_r(tx + 6, gy - 13, 1, 4, shirt.darkened(0.12))
	match look:
		"you":
			if dy >= 0:
				_r(tx + 2, gy - 14, 2, 5, Kit.US)
		"olek":
			if dy >= 0:
				_r(tx + 1, gy - 15, 1, 5, Kit.CUP)
				_r(tx + 4, gy - 15, 1, 5, Kit.CUP)
				_r(tx + 1, gy - 11, 4, 2, Kit.LINE)
		"bozena":
			_r(tx, gy - 15, 2, 7, Kit.PURPLE)
			_r(tx + 4, gy - 15, 2, 7, Kit.PURPLE)
		"brajan":
			_r(cx - dx * 5 - 2, gy - 12, 4, 5, Kit.WOOD_D)
		"marek":
			if dy >= 0:
				_r(tx + 2, gy - 14, 2, 6, Kit.GOLD)
	var hx := cx - 3 + dx * 2
	var hy := gy - 21
	_r(hx, hy, 6, 6, skin)
	if dy < 0:
		_r(hx, hy - 1, 6, 6, hair)
	elif dx == 0:
		_r(hx, hy - 1, 6, 2, hair)
		_r(hx + 1, hy + 2, 1, 2, Kit.INK)
		_r(hx + 4, hy + 2, 1, 2, Kit.INK)
	else:
		_r(hx, hy - 1, 6, 2, hair)
		_r(hx + (0 if dx > 0 else 3), hy, 3, 4, hair)
		_r(hx + (4 if dx > 0 else 1), hy + 2, 1, 2, Kit.INK)
	if look == "bozena":
		_r(hx + 1 - dx, hy - 3, 4, 3, hair)
	if look == "aga":
		_r(hx - 1, hy + 1, 8, 1, Kit.INK)
		_r(hx - 1, hy + 2, 1, 2, Kit.INK)
		_r(hx + 6, hy + 2, 1, 2, Kit.INK)
	if back_front:
		_back(cx, gy, dx, dy, col)


## The chair's back: behind the rider (drawn first) or in front of it when it rides away.
func _back(cx: float, gy: float, dx: int, dy: int, col: Color) -> void:
	var bx := cx - dx * 3.0
	if dy == 0:
		var sx := cx - dx * 6.0 - 1.5
		_r(sx, gy - 19, 3, 12, col)
		_r(sx, gy - 19, 3, 1, col.lightened(0.3))
		_r(sx, gy - 8, 3, 1, col.darkened(0.3))
		return
	var w := 10.0 if dx == 0 else 8.0
	var top := gy - (20.0 if dy > 0 else 17.0)
	_r(bx - w * 0.5, top, w, 10, col)
	_r(bx - w * 0.5, top, w, 1, col.lightened(0.3))
	_r(bx - w * 0.5, top + 9, w, 1, col.darkened(0.3))
	_r(bx - w * 0.5 + 1, top + 2, 1, 6, col.lightened(0.15))
