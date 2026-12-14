extends Node3D
## REEL ONLY, never merged (F 2026-12-14): LAST LIGHT, the 10 s horizontal light show (Astra 6.3's plan,
## /mnt/project-files/ticker-reel/astra-last-light-plan.md), --reel=lastlight. A locked camera; the movement is
## the light: two media-facade blocks (channels a and b of promo_reel_ticker.gd's shader, one window = one
## pixel) knock, answer, run a wave and chase each other on a 120 BPM clock, the Palace's floodlight comes on
## gold, goes cyan over gold, resolves, and CLACKS off at 9.0 s (frame 270), held dark to the end.
## Config: JSON in the env var LASTLIGHT_CFG (else TICKER_CFG, else DEFAULT), the same keys as the ticker rig:
## {"a": {"rect","origin","dir","front","cw","ch","g0"}, "b": {...}}. Needs the Palace's floodlight on the map's
## building material (flood_gain / floodlit / flood_mode, building.gdshader). Held clock, like the other reels.

const ROWS := 6
const BEAT := 0.5  ## 120 BPM
const KNOCK := 0.26
const PALACE_OFF_AT := 9.0
const GOLD := Color(1.0, 0.78, 0.42)
const CYAN := Color(0.35, 0.9, 1.0)
const DEFAULT := {
	"a": {"rect": [-916.0, 150.0, -824.0, 346.0], "origin": [-904.7, 159.4], "dir": [0.358, 0.934], "front": -1,
			"cw": 3.4, "ch": 3.0, "g0": 3.2, "cols": 54},
}

var _main: Node = null
var _map: Node = null
var _mat: ShaderMaterial = null
var _t := 0.0
var _ch: Dictionary = {}  ## "a"/"b" -> {cols, img, tex}
var _flood0 := Vector4(0.0, 0.0, -1.0, 0.0)


static func make(_v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_lastlight.gd") as GDScript).new()
	r.name = "PromoReelLastLight"
	r._main = m
	r._map = map
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _build() -> void:
	var cfg: Dictionary = DEFAULT
	for env: String in ["LASTLIGHT_CFG", "TICKER_CFG"]:
		var path := OS.get_environment(env)
		if path != "" and FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				cfg = parsed
				break
	for k: String in ["a", "b"]:
		if not cfg.has(k):
			continue
		var c: Dictionary = cfg[k]
		var rc: Array = c["rect"]
		var o: Array = c["origin"]
		var d := Vector2(c["dir"][0], c["dir"][1]).normalized()
		var cw := float(c.get("cw", 3.4))
		var length := maxf(absf(rc[2] - rc[0]), absf(rc[3] - rc[1])) * 1.1
		var cols := int(c.get("cols", int(ceil(length / cw)) + 4))
		var img := Image.create(cols, ROWS, false, Image.FORMAT_L8)
		var tex := ImageTexture.create_from_image(img)
		RenderingServer.global_shader_parameter_set("ticker_mask_" + k, tex)
		RenderingServer.global_shader_parameter_set("ticker_rect_" + k, Vector4(rc[0], rc[1], rc[2], rc[3]))
		RenderingServer.global_shader_parameter_set("ticker_at_" + k, Vector4(o[0], o[1], d.x, d.y))
		RenderingServer.global_shader_parameter_set("ticker_cell_" + k,
				Vector4(cw, float(c.get("ch", 3.0)), float(c.get("g0", 3.2)), 0.0))
		RenderingServer.global_shader_parameter_set("ticker_txt_" + k,
				Vector4(float(cols), float(ROWS), 1.0, float(c.get("front", -1))))
		_ch[k] = {"cols": cols, "img": img, "tex": tex}
	if _map != null:
		var bm: Variant = _map.get("building_material")
		if bm is ShaderMaterial:
			_mat = bm
			var f: Variant = _mat.get_shader_parameter("floodlit")
			if f is Vector4:
				_flood0 = f
	# The show's t 0 is LASTLIGHT_PRE seconds after the city starts, so a clip.sh --skip=N take starts at its t 0.
	_t = -float(OS.get_environment("LASTLIGHT_PRE")) if OS.get_environment("LASTLIGHT_PRE") != "" else 0.0
	print("lastlight: channels ", _ch.keys(), " palace floodlight ", _flood0, " t starts at ", _t)
	_apply(0.0)


func _process(dt: float) -> void:
	_hold_clock()
	if _main != null and not bool(_main.get("_started")):
		return
	_t += dt
	_apply(_t)


func _hold_clock() -> void:
	if _main == null:
		return
	var tod: Variant = _main.get("tod")
	if tod is Object and tod != null:
		(tod as Object).set("speed", 0.0)
		(tod as Object).set("hold_speed", 0.0)


## The whole show at time t: windows (both channels), their colour, the Palace.
func _apply(t: float) -> void:
	var wa: int = int(_ch["a"]["cols"]) if _ch.has("a") else 0
	var wb: int = int(_ch["b"]["cols"]) if _ch.has("b") else 0
	var colour := CYAN if (t >= 5.0 and t < 6.0) else GOLD
	for k: String in _ch:
		var c: Dictionary = _ch[k]
		var img: Image = c["img"]
		img.fill(Color.BLACK)
		_paint(img, k, t, wa, wb)
		(c["tex"] as ImageTexture).update(img)
		RenderingServer.global_shader_parameter_set("ticker_col_" + k, Vector4(colour.r, colour.g, colour.b, 1.0))
	_palace(t)


## A rectangle of windows on the mask (columns c0..c1, rows r0..r1 from the top).
func _box(img: Image, c0: int, c1: int, r0: int, r1: int) -> void:
	for x in range(maxi(c0, 0), mini(c1, img.get_width() - 1) + 1):
		for y in range(maxi(r0, 0), mini(r1, ROWS - 1) + 1):
			img.set_pixel(x, y, Color.WHITE)


func _paint(img: Image, k: String, t: float, wa: int, wb: int) -> void:
	var w := img.get_width()
	var is_a := k == "a"
	# ambient: a seeded few windows, always (the ordinary city that remains)
	for x in w:
		for y in ROWS:
			var h := fmod(sin(float(x) * 12.9898 + float(y) * 78.233 + (1.0 if is_a else 5.0)) * 43758.5453, 1.0)
			if absf(h) < 0.05:
				img.set_pixel(x, y, Color.WHITE)
	var beat := t / BEAT
	# 0-1 s: Wars (a) knocks twice, one patch a beat
	if is_a:
		if _in(t, 0.0, KNOCK):
			_box(img, int(w * 0.18), int(w * 0.18) + 6, 1, 3)
		if _in(t, 0.5, KNOCK):
			_box(img, int(w * 0.55), int(w * 0.55) + 6, 2, 4)
		if _in(t, 8.0, KNOCK):
			_box(img, int(w * 0.18), int(w * 0.18) + 6, 1, 3)
		if _in(t, 8.5, KNOCK):
			_box(img, int(w * 0.55), int(w * 0.55) + 6, 2, 4)
	# 1-2 s: Sawa (b) answers, twice as wide
	if not is_a:
		if _in(t, 1.0, KNOCK):
			_box(img, int(w * 0.15), int(w * 0.15) + 12, 1, 4)
		if _in(t, 1.5, KNOCK):
			_box(img, int(w * 0.5), int(w * 0.5) + 12, 1, 4)
	# 2-3 s: one warm band runs the length of both blocks
	if t >= 2.0 and t < 3.2:
		var u := (t - 2.0) / 1.0 * float(wa + wb + 16) - 8.0
		var base := 0 if is_a else wa
		_box(img, int(u) - base - 4, int(u) - base + 4, 0, ROWS - 1)
	# 4-5 s: the blocks chase: alternate columns on each beat, rows rippling
	if t >= 4.0 and t < 5.0:
		var bi := int(floor(beat)) % 2
		for x in w:
			if (x + (0 if is_a else 1) + bi) % 2 == 0:
				_box(img, x, x, 0, ROWS - 1)
	# 5-6 s: cyan wave back along the street (colour set by the caller), faster
	if t >= 5.0 and t < 6.0:
		var u2 := (1.0 - (t - 5.0)) * float(wa + wb + 16) - 8.0
		var base2 := 0 if is_a else wa
		_box(img, int(u2) - base2 - 5, int(u2) - base2 + 5, 0, ROWS - 1)
	# 6-7 s: windows climb row by row
	if t >= 6.0 and t < 7.0:
		var rows_up := int(floor((t - 6.0) / 0.15)) + 1
		_box(img, 0, w, ROWS - rows_up, ROWS - 1)
	# 7-8 s: all open, then close top row first
	if t >= 7.0 and t < 8.0:
		var closed := 0
		if t > 7.4:
			closed = int(floor((t - 7.4) / 0.1)) + 1
		_box(img, 0, w, closed, ROWS - 1)


func _in(t: float, t0: float, dur: float) -> bool:
	return t >= t0 and t < t0 + dur


## The Palace: dark, gold from 3.0 (a 0.3 s ramp), cyan over gold 6-7, gold 7-9, OFF at 9.0.
func _palace(t: float) -> void:
	if _mat == null:
		return
	var gain := clampf((t - 3.0) / 0.3, 0.0, 1.0)
	if t >= PALACE_OFF_AT:
		gain = 0.0
	_mat.set_shader_parameter("flood_gain", gain)
	if t >= 6.0 and t < 7.0:
		_mat.set_shader_parameter("flood_mode", 2)
		_mat.set_shader_parameter("flood_a", Color(1.0, 0.7, 0.3))
		_mat.set_shader_parameter("flood_b", CYAN)
	else:
		_mat.set_shader_parameter("flood_mode", 0)
