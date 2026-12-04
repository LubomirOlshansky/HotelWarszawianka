extends RefCounted
## Za deckami's look (docs/design/smola-decks.md section 14, the pixel-art glow-up of 2026-12-04, F's
## look A): the room, the crowd and the desk drawn from three sprite sheets at the view's fine pixel
## (2 a layout px: decks_match.gd FINE), on decks_match.gd's canvas through a fine pen (pixel_kit.gd
## `sprite` and `rect`, 1 canvas px a fine px). decks_match.gd keeps the rules, the layout (216 layout
## rows), the lanes, the words and the receipt; it fills `v` (the frame's state) and calls `room`,
## `people` and `desk`.
##
## The sheets (game/art/club_decks/, drawn by tools/decks_art_sheets.py, their rects in
## data/decks_art.json): crowd.png (ten looks x five poses x the four rows, each with a rim mask tinted
## by the truss's light; Mati, Pan Kołek, the bartender), room.png (wall, floor, pillar and truss tiles,
## a moving head, the neon SMOŁA, the no-photo sticker, posters, LED bars, the bar, a monitor wedge, beam
## slices, the floor pool, haze), desk.png (brushed metal, the player with its platter, the label, the
## mixer and its right end, the pitch panel, the two fader caps).
##
## Flat rects on the fine pen are drawn from the current sheet's white block (`use`, pixel_kit.gd
## `solid`), so each part of the frame is one batch: 17 draw calls in a set's frame note (Linux, lavapipe) instead
## of 122 without it (the old flat view: 4).
##
## Memory: the sheets are loaded by `open()` when a set starts and dropped by `close()` when the view
## closes (the textures go with the last reference), never at launch: about 4 MiB of RGBA8 while a set
## is on, nothing in the city (check_decks.gd checks both). Cost a frame: about 330 sprite draws from
## three textures, inside the view's 1500-draw budget with the lanes and the words.

const Kit := preload("res://scripts/pixel_kit.gd")

const DIR := "res://art/club_decks/"
const META := "res://data/decks_art.json"
## The beams' slices: rows a slice and slices a cone (from the truss down to the floor).
const BEAM_STEP := 8
const BEAM_SLICES := 21
## The crowd's poses by name (crowd.png's order).
const POSES := ["bob", "up", "pump", "clap", "phone"]

## The frame's state, filled by decks_match.gd before each draw (fine px where it says so).
class View:
	## The canvas width in fine px.
	var wf := 576.0
	var band := 2
	var t := 0.0
	## The room's beat (the latency behind) and its phase 0..1.
	var beat := 0.0
	var bar_t := 0.0
	var cold_t := 0.0
	var shades := false
	var nod := false
	var calm := false
	## Each truss head's colour now and whether it throws a beam.
	var heads := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
	var on := [false, false, false, false, false, false]
	var alpha := 0.16
	var sweep := 0.5
	## Mati's x (layout px).
	var mati_x := 30.0

static var _crowd_tex: Texture2D
static var _room_tex: Texture2D
static var _desk_tex: Texture2D
static var _rects := {}
static var _pivots := {}
static var _platter := Vector3(72, 60, 46)
static var _beam_hw: Array = []
## Keys a draw asked for that the sheets do not have (check_decks.gd: none after a set).
static var misses := {}

var v := View.new()


## Loads the sheets (a set is opening); a second call keeps what is in.
static func open() -> void:
	if _crowd_tex != null:
		return
	_crowd_tex = load(DIR + "crowd.png")
	_room_tex = load(DIR + "room.png")
	_desk_tex = load(DIR + "desk.png")
	if _rects.is_empty():
		var f := FileAccess.open(META, FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				for sheet: String in ["crowd", "room", "desk"]:
					var rs: Dictionary = (d[sheet] as Dictionary)["rects"]
					for k: String in rs:
						var a: Array = rs[k]
						_rects[sheet + "/" + k] = Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
						if a.size() >= 6:
							_pivots[sheet + "/" + k] = Vector2(float(a[4]), float(a[5]))
				var pl: Array = d.get("platter", [72, 60, 46])
				_platter = Vector3(float(pl[0]), float(pl[1]), float(pl[2]))
				_beam_hw = d.get("beam_hw", [])


## Drops the sheets (the view closed): the textures are freed with the last reference.
static func close() -> void:
	_crowd_tex = null
	_room_tex = null
	_desk_tex = null


## True while the sheets are loaded (check_decks.gd: none at launch, none after the set).
static func loaded() -> bool:
	return _crowd_tex != null


## The loaded sheets' pixels (check_decks.gd: the memory a set costs).
static func pixels() -> int:
	var n := 0
	for t: Texture2D in [_crowd_tex, _room_tex, _desk_tex]:
		if t != null:
			n += t.get_width() * t.get_height()
	return n


## Every sprite key the view can ask for in the sheets (check_decks.gd: all present), "" when none
## is missing.
static func missing() -> PackedStringArray:
	var out := PackedStringArray()
	var want := PackedStringArray()
	for row in 4:
		for look in 10:
			for pose: String in POSES:
				want.append("crowd/d%d_%d_%s" % [row, look, pose])
				want.append("crowd/r%d_%d_%s" % [row, look, pose])
	for pose: String in ["cover", "bob", "up"]:
		want.append_array(["crowd/mati_" + pose, "crowd/mati_rim_" + pose])
	for tag: String in ["shades", "eyes"]:
		want.append_array(["crowd/kolek_" + tag, "crowd/kolek_rim_" + tag])
	want.append_array(["crowd/bartender", "room/wall", "room/floor", "room/pillar", "room/truss", "room/head",
			"room/neon", "room/sticker", "room/poster_a", "room/poster_b", "room/led", "room/bar", "crowd/wedge", "crowd/white", "room/white", "desk/white",
			"room/pool", "room/haze", "desk/metal", "desk/player", "desk/label", "desk/mixer", "desk/mixer_r",
			"desk/pitch", "desk/xf_cap", "desk/pitch_cap"])
	for hw: Variant in _beam_hw:
		want.append("room/beam%d" % int(hw))
	if _beam_hw.size() < 2:
		out.append("beam_hw")
	for k in want:
		if not _rects.has(k):
			out.append(k)
	return out


static func rect_of(key: String) -> Rect2:
	return _rects.get(key, Rect2())


static func pivot_of(key: String) -> Vector2:
	return _pivots.get(key, Vector2.ZERO)


## The platter's centre in the player sprite and its radius (fine px).
static func platter() -> Vector3:
	return _platter


## The pen's rects from `sheet`'s white block (pixel_kit.gd `solid`): they batch with that sheet's
## sprites. "" back to untextured rects.
func use(p: Kit, sheet: String) -> void:
	var tex: Texture2D = null
	match sheet:
		"crowd":
			tex = _crowd_tex
		"room":
			tex = _room_tex
		"desk":
			tex = _desk_tex
	var r: Rect2 = _rects.get(sheet + "/white", Rect2())
	if tex == null or r.size == Vector2.ZERO:
		p.solid = null
		return
	p.solid = tex
	p.solid_src = Rect2(r.position + Vector2(1, 1), Vector2(2, 2))


func _spr(p: Kit, tex: Texture2D, key: String, x: float, y: float, mod := Color.WHITE) -> void:
	if not _rects.has(key):
		misses[key] = true
		return
	p.sprite(tex, _rects[key], x, y, 1.0, mod)


## A region of a sprite: `part` inside its rect (sheet px), drawn at (x, y).
func _part(p: Kit, tex: Texture2D, key: String, part: Rect2, x: float, y: float, mod := Color.WHITE) -> void:
	var r: Rect2 = _rects.get(key, Rect2())
	if r.size == Vector2.ZERO:
		misses[key] = true
		return
	var src := Rect2(r.position + part.position, part.size).intersection(r)
	p.sprite(tex, src, x, y, 1.0, mod)


## A tile repeated across [x0, x1) at row y.
func _tiles(p: Kit, tex: Texture2D, key: String, x0: float, x1: float, y: float, mod := Color.WHITE) -> void:
	var r: Rect2 = _rects.get(key, Rect2())
	if r.size.x <= 0.0:
		misses[key] = true
		return
	var x := x0
	while x < x1:
		var w := minf(r.size.x, x1 - x)
		p.sprite(tex, Rect2(r.position, Vector2(w, r.size.y)), x, y, 1.0, mod)
		x += r.size.x


# --- the room --------------------------------------------------------------------------------------

## The back of the room (everything behind the crowd): the void, the ceiling, the wall and what hangs
## on it, the bar and its bartender, the floor, the pillars, the haze, the beams and their pools, the
## truss and its heads, the lasers in the hot bands. `empty` behind the receipt (no beams, no lasers).
func room(p: Kit, empty := false) -> void:
	var w := v.wf
	var rt := _room_tex
	use(p, "room")
	p.rect(0, 0, w, 304, Kit.VOID)
	p.rect(0, 4, w, 6, Color("#1d1f24"))
	p.rect(0, 4, w, 1, Color("#2e3138"))
	_tiles(p, rt, "room/wall", 0.0, w, 16.0)
	# The neon, dimmer while the room is cold, flickering once in a while (still with reduced flashing).
	var neon: Rect2 = rect_of("room/neon")
	var na := 0.55 if v.band == 0 else 1.0
	if not v.calm and fposmod(v.t, 7.3) < 0.08:
		na *= 0.4
	_spr(p, rt, "room/neon", roundf(w * 0.34 - neon.size.x * 0.5), 52.0, Color(1, 1, 1, na))
	_spr(p, rt, "room/sticker", roundf(w * 0.055), 40.0)
	_spr(p, rt, "room/poster_a", roundf(w * 0.535), 30.0)
	# The second poster only where the bar leaves it room (a narrow 4:3 screen has one).
	if roundf(w * 0.535) + 100.0 <= roundf(w * 0.7):
		_spr(p, rt, "room/poster_b", roundf(w * 0.535) + 52.0, 33.0)
	for f: float in [0.25, 0.43, 0.64]:
		_spr(p, rt, "room/led", roundf(w * f) - 6.0, 16.0)
	# The bar at the back right, the bartender behind its counter, the counter over his legs.
	var bx := roundf(w * 0.7)
	var bar_r: Rect2 = rect_of("room/bar")
	_spr(p, rt, "room/bar", bx, 30.0, Color(1, 1, 1).lerp(Color(1.0, 0.85, 0.6), 0.1 * float(v.band)))
	_person(p, "crowd/bartender", bx + bar_r.size.x * 0.45 + sin(v.t * 0.4) * 30.0, 92.0)
	_part(p, rt, "room/bar", Rect2(0, 52, bar_r.size.x, bar_r.size.y - 52), bx, 82.0)
	_tiles(p, rt, "room/floor", 0.0, w, 88.0)
	for f: float in [0.18, 0.5, 0.82]:
		_spr(p, rt, "room/pillar", roundf(w * f) - 10.0, 12.0)
		p.rect(roundf(w * f) + 8.0, 12, 1, 200, Color(v.heads[int(f * 6.0)], 0.3 + v.alpha))
	# Haze: two slow bands lit in the room's main colour (still with reduced flashing).
	var bob := 0.0 if v.calm else 1.0
	var hc := v.heads[2]
	# The haze flares on the bar's downbeat, the room breathing with the kick (not with reduced flashing).
	var ha := v.alpha * (1.6 if v.bar_t > 0.0 and not v.calm else 1.0)
	_tiles(p, rt, "room/haze", -fposmod(v.t * 6.0 * bob, 256.0), w, 98.0 + roundf(sin(v.t * 0.4) * 4.0 * bob), Color(hc, ha * 0.9))
	_tiles(p, rt, "room/haze", -fposmod(v.t * 4.0 * bob + 90.0, 256.0), w, 146.0 + roundf(sin(v.t * 0.3 + 1.0) * 4.0 * bob), Color(hc, ha * 0.6))
	if not empty:
		_beams(p)
	_tiles(p, rt, "room/truss", 0.0, w, 8.0)
	for i in 6:
		var hx := roundf(w * (float(i) + 0.5) / 6.0)
		_spr(p, rt, "room/head", hx - 6.0, 22.0)
		var lit: bool = v.on[i] and (v.band < 2 or v.calm or (int(v.beat) + i) % 3 != 0)
		var c := v.heads[i]
		p.rect(hx - 3.0, 32, 6, 3, c if lit else c.darkened(0.75))
		if lit:
			p.rect(hx - 2.0, 33, 4, 1, c.lerp(Color.WHITE, 0.6))
	if v.band >= 3 and not empty:
		_lasers(p)


func _beams(p: Kit) -> void:
	var w := v.wf
	var rt := _room_tex
	var n := _beam_hw.size()
	if n == 0:
		return
	var hit := 1.0 + 0.6 * (1.0 - beat_snap())
	for i in 6:
		if not v.on[i]:
			continue
		var hx := w * (float(i) + 0.5) / 6.0
		var tx := hx + beam_swing(i) * w * 0.11
		var col := v.heads[i]
		var ba := v.alpha * (hit if v.band >= 2 and not v.calm else 1.0)
		for k in BEAM_SLICES:
			var t := float(k) / float(BEAM_SLICES - 1)
			var cx := lerpf(hx, tx, t)
			var idx := clampi(int(round(t * float(n - 1))), 0, n - 1)
			var hw := float(_beam_hw[idx])
			_spr(p, rt, "room/beam%d" % int(hw), roundf(cx - hw), 36.0 + k * BEAM_STEP, Color(col, minf(1.0, ba * 2.4 * (1.15 - 0.45 * t))))
		var pr: Rect2 = rect_of("room/pool")
		_spr(p, rt, "room/pool", roundf(tx - pr.size.x * 0.5), 200.0 - pr.size.y * 0.5, Color(col, minf(1.0, ba * 3.0)))


## How far into the beat the lights' move is (0 on the kick, 1 once the move has landed, a fifth of a
## beat in): the moving heads jump to a new mark on every kick and hold it, as a techno room's do.
func beat_snap() -> float:
	return smoothstep(0.0, 0.22, v.beat - floorf(v.beat))


## Head i's swing, -1..1 of its reach. A cold room drifts slowly; from band 2 the heads step on the
## beat: all together left, right (band 2), then in a hot room fanning out and in on the beat with the
## together sweep on every other bar. Still with reduced flashing.
func beam_swing(i: int) -> float:
	if v.calm:
		return 0.0
	if v.band < 2:
		return sin(v.t * v.sweep + float(i) * 1.3)
	var k := floorf(v.beat)
	return lerpf(_beam_mark(k - 1.0, i), _beam_mark(k, i), beat_snap())


func _beam_mark(k: float, i: int) -> float:
	var side := 1.0 if int(k) % 2 == 0 else -1.0
	if v.band >= 3 and int(floorf(k / 4.0)) % 2 == 0:
		return side * (float(i) - 2.5) / 2.5
	return side * 0.8


func _laser_swing(i: int) -> float:
	if v.calm:
		return sin(v.t * 1.3 + i * 0.7) * 0.25
	var k := floorf(v.beat)
	var a0 := 0.25 if int(k - 1.0) % 2 == 0 else -0.25
	var a1 := 0.25 if int(k) % 2 == 0 else -0.25
	return lerpf(a0, a1, beat_snap())


## Five green lines fanning down from the truss's middle, swinging (dimmer with reduced flashing): one
## line each and a faint wider one under it (two draws a laser, counted in the pen's budget).
func _lasers(p: Kit) -> void:
	var w := v.wf
	var a0 := 0.8 if not v.calm else 0.4
	var lc := Color(0.35, 1.0, 0.45, a0)
	var gc := Color(0.35, 1.0, 0.45, a0 * 0.18)
	var from := Vector2(roundf(w * 0.5), 22.0)
	for i in 5:
		var a := (float(i) / 4.0 - 0.5) * 2.2 + _laser_swing(i)
		var to := from + Vector2(sin(a) * 36.0 * 12.0, 168.0)
		p.rects += 2
		if p.ci != null:
			p.ci.draw_line(p.o + from * p.u, p.o + to * p.u, gc, 3.0 * p.u)
			p.ci.draw_line(p.o + from * p.u, p.o + to * p.u, lc, 1.0 * p.u)


# --- the people ------------------------------------------------------------------------------------

## A person from crowd.png with its foot at (x, foot) fine px; its rim mask on top, tinted.
func _person(p: Kit, key: String, x: float, foot: float, rim_key := "", rim := Color(0, 0, 0, 0)) -> void:
	var pv: Vector2 = _pivots.get(key, Vector2.ZERO)
	var x0 := roundf(x - pv.x)
	var y0 := roundf(foot - pv.y)
	_spr(p, _crowd_tex, key, x0, y0)
	if rim_key != "" and rim.a > 0.0:
		_spr(p, _crowd_tex, rim_key, x0, y0, rim)


## One of the crowd: row 0..3 (back to front), look, pose, its foot (fine px), the rim's colour.
func dancer(p: Kit, row: int, look: int, pose: String, x: float, foot: float, rim: Color, phone := false) -> void:
	var sc: float = [1.0, 1.22, 1.5, 1.8][row]
	use(p, "crowd")
	p.rect(roundf(x - 7.0 * sc), roundf(foot - 1.0), roundf(14.0 * sc), 3, Color(0, 0, 0, 0.45))
	var key := "%d_%d_%s" % [row, look, pose]
	_person(p, "crowd/d" + key, x, foot, "crowd/r" + key, rim)
	if phone:
		# The screen's glow on the chin.
		p.rect(roundf(x - 3.0), roundf(foot - 30.0 * sc), 6, 2, Color(0.62, 0.82, 1.0, 0.35))


## Mati front left in his violet shirt: a hand over his eyes when cold, arms up when hot.
func mati(p: Kit, x: float, foot: float, pose: String) -> void:
	use(p, "crowd")
	_person(p, "crowd/mati_" + pose, x, foot, "crowd/mati_rim_" + pose, Color(0.71, 0.3, 1.0, 0.5))


## Pan Kołek: the long black coat, the sunglasses (off for a second on `shades`).
func kolek(p: Kit, x: float, foot: float, rim: Color) -> void:
	use(p, "crowd")
	var tag := "eyes" if v.shades else "shades"
	_person(p, "crowd/kolek_" + tag, x, foot, "crowd/kolek_rim_" + tag, rim)


func wedge(p: Kit, cx: float, y: float) -> void:
	use(p, "crowd")
	var r: Rect2 = rect_of("crowd/wedge")
	_spr(p, _crowd_tex, "crowd/wedge", roundf(cx - r.size.x * 0.5), y)


# --- the desk --------------------------------------------------------------------------------------

## The desk's metal from fine row y0 down to the bottom of the canvas, its top edge.
func desk_bed(p: Kit, y0: float, h: float) -> void:
	use(p, "desk")
	var r: Rect2 = rect_of("desk/metal")
	var y := y0
	while y < y0 + h:
		_tiles(p, _desk_tex, "desk/metal", 0.0, v.wf, y)
		y += maxf(1.0, r.size.y)
	p.rect(0, y0, v.wf, 1, Color("#4a4d56"))
	p.rect(0, y0 + 1, v.wf, 1, Color("#060608"))


## The player with its platter centred at (cx, cy) fine px; the label tinted `lc`, the cue mark at
## angle `ang`, the screen's bar filled to `prog` (0..1).
func player(p: Kit, cx: float, cy: float, lc: Color, ang: float, prog: float) -> void:
	var pl := _platter
	var x0 := roundf(cx - pl.x)
	var y0 := roundf(cy - pl.y)
	_spr(p, _desk_tex, "desk/player", x0, y0)
	p.rect(x0 + 6.0, y0 + 21.0, roundf(34.0 * clampf(prog, 0.0, 1.0)), 3, Color("#3ad8ff"))
	var lr: Rect2 = rect_of("desk/label")
	_spr(p, _desk_tex, "desk/label", roundf(cx - lr.size.x * 0.5), roundf(cy - lr.size.y * 0.5), lc)
	var r := pl.z - 6.0
	p.rect(roundf(cx + cos(ang) * r) - 2.0, roundf(cy + sin(ang) * r) - 2.0, 4, 4, Kit.LINE)


## The mixer's panel over [x0, x1) from row y (cropped to the width, closed by its right end).
func mixer(p: Kit, x0: float, x1: float, y: float) -> void:
	var r: Rect2 = rect_of("desk/mixer")
	var rr: Rect2 = rect_of("desk/mixer_r")
	var body := maxf(0.0, minf(r.size.x, x1 - x0 - rr.size.x))
	_part(p, _desk_tex, "desk/mixer", Rect2(0, 0, body, r.size.y), x0, y)
	_spr(p, _desk_tex, "desk/mixer_r", x0 + body, y)


## The pitch panel centred at x from row y0, `h` rows (cropped).
func pitch_panel(p: Kit, cx: float, y0: float, h: float) -> void:
	var r: Rect2 = rect_of("desk/pitch")
	_part(p, _desk_tex, "desk/pitch", Rect2(0, 0, r.size.x, minf(r.size.y - 2.0, h)), roundf(cx - r.size.x * 0.5), y0)
	p.rect(roundf(cx - r.size.x * 0.5), y0 + minf(r.size.y - 2.0, h), r.size.x, 1, Color("#060608"))


func xf_cap(p: Kit, cx: float, cy: float) -> void:
	var r: Rect2 = rect_of("desk/xf_cap")
	_spr(p, _desk_tex, "desk/xf_cap", roundf(cx - r.size.x * 0.5), roundf(cy - r.size.y * 0.5))


func pitch_cap(p: Kit, cx: float, cy: float, c: Color) -> void:
	var r: Rect2 = rect_of("desk/pitch_cap")
	_spr(p, _desk_tex, "desk/pitch_cap", roundf(cx - r.size.x * 0.5), roundf(cy - r.size.y * 0.5), c)
