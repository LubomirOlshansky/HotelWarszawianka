extends Node3D
## REEL ONLY, never merged (F 2026-12-14): the media-facade test, --reel=ticker. Inside a rectangle the
## building walls get a regular window grid (building.gdshader ticker_window) and the lit windows spell a
## scrolling dot-matrix text, every window a pixel (the reference: an Instagram piece where a panel block is
## a 48x8 display). Two channels, a and b, each its own block and text. The config comes from the JSON file
## in the environment variable TICKER_CFG, else DEFAULT below:
##   {"a": {"rect": [x0, z0, x1, z1], "origin": [x, z], "dir": [dx, dz], "front": -1, "text": "...",
##          "cw": 3.4, "ch": 3.0, "g0": 3.2, "speed": 5.0, "gain": 1.0, "start": 0.0, "gap": 10}, "b": {...}}
## rect: the wall area it owns (world xz); origin and dir: where the text's x starts and which way it reads
## (unit, along the block); front +1 / -1: which face is the front (flip it if the text reads mirrored);
## cw / ch: window pitch and floor pitch in m, g0: height of the first window row, speed: cells a second,
## start: scroll position (cells) at t 0, gap: blank cells between repeats. The font is 3x5 capitals plus an
## accent row, so the grid is 6 rows high. Held clock like the other reels.

const ROWS := 6
const ADVANCE := 4
const DEFAULT := {
	"a": {
		"rect": [-916.0, 150.0, -824.0, 346.0], "origin": [-904.7, 159.4], "dir": [0.358, 0.934], "front": -1,
		"text": "CZEŚĆ, WARSZAWA", "cw": 3.4, "ch": 3.0, "g0": 3.2, "speed": 5.0, "gain": 1.0, "start": -40.0, "gap": 12,
	},
}

## 3x5 glyphs, one int per row, the left pixel is bit 2.
const FONT := {
	"A": [2, 5, 7, 5, 5], "B": [6, 5, 6, 5, 6], "C": [3, 4, 4, 4, 3], "D": [6, 5, 5, 5, 6], "E": [7, 4, 6, 4, 7],
	"F": [7, 4, 6, 4, 4], "G": [3, 4, 5, 5, 3], "H": [5, 5, 7, 5, 5], "I": [7, 2, 2, 2, 7], "J": [1, 1, 1, 5, 2],
	"K": [5, 5, 6, 5, 5], "L": [4, 4, 4, 4, 7], "M": [5, 7, 7, 5, 5], "N": [6, 5, 5, 5, 5], "O": [2, 5, 5, 5, 2],
	"P": [6, 5, 6, 4, 4], "Q": [2, 5, 5, 6, 3], "R": [6, 5, 6, 5, 5], "S": [3, 4, 2, 1, 6], "T": [7, 2, 2, 2, 2],
	"U": [5, 5, 5, 5, 7], "V": [5, 5, 5, 5, 2], "W": [5, 5, 7, 7, 5], "X": [5, 5, 2, 5, 5], "Y": [5, 5, 2, 2, 2],
	"Z": [7, 1, 2, 4, 7],
	"0": [7, 5, 5, 5, 7], "1": [2, 6, 2, 2, 7], "2": [6, 1, 2, 4, 7], "3": [6, 1, 2, 1, 6], "4": [5, 5, 7, 1, 1],
	"5": [7, 4, 6, 1, 6], "6": [3, 4, 7, 5, 7], "7": [7, 1, 2, 2, 2], "8": [7, 5, 7, 5, 7], "9": [7, 5, 7, 1, 6],
	" ": [0, 0, 0, 0, 0], ",": [0, 0, 0, 2, 4], ".": [0, 0, 0, 0, 2], "!": [2, 2, 2, 0, 2], "?": [6, 1, 2, 0, 2],
	"-": [0, 0, 7, 0, 0], ":": [0, 2, 0, 2, 0], "+": [0, 2, 7, 2, 0], "*": [5, 7, 7, 2, 0],
}
## The Polish capitals: the base letter and the accent row's bits.
const ACCENT := {
	"Ś": ["S", 1], "Ć": ["C", 1], "Ó": ["O", 1], "Ń": ["N", 1], "Ź": ["Z", 1], "Ż": ["Z", 2], "Ł": ["L", 4],
	"Ą": ["A", 0], "Ę": ["E", 0],
}

var _main: Node = null
var _t := 0.0
var _chan: Dictionary = {}  ## "a" / "b" -> {cfg, width}


static func make(_v: PackedStringArray, _map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_ticker.gd") as GDScript).new()
	r.name = "PromoReelTicker"
	r._main = m
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _build() -> void:
	var cfg: Dictionary = DEFAULT
	var path := OS.get_environment("TICKER_CFG")
	if path != "" and FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			cfg = parsed
	for k: String in ["a", "b"]:
		if not cfg.has(k):
			continue
		var c: Dictionary = cfg[k]
		var img := _mask(str(c.get("text", "")), int(c.get("gap", 12)))
		RenderingServer.global_shader_parameter_set("ticker_mask_" + k, ImageTexture.create_from_image(img))
		var rc: Array = c["rect"]
		RenderingServer.global_shader_parameter_set("ticker_rect_" + k, Vector4(rc[0], rc[1], rc[2], rc[3]))
		var o: Array = c["origin"]
		var d := Vector2(c["dir"][0], c["dir"][1]).normalized()
		RenderingServer.global_shader_parameter_set("ticker_at_" + k, Vector4(o[0], o[1], d.x, d.y))
		_chan[k] = {"cfg": c, "w": img.get_width()}
	_apply(0.0)
	print("ticker: channels ", _chan.keys())


## The mask: one pixel per window, ROWS high, the text and `gap` blank cells.
func _mask(text: String, gap: int) -> Image:
	var up := text.to_upper()
	var cols := PackedInt32Array()
	for i in up.length():
		var ch := up.substr(i, 1)
		var accent := 0
		if ACCENT.has(ch):
			accent = int(ACCENT[ch][1])
			ch = String(ACCENT[ch][0])
		var g: Array = FONT.get(ch, FONT[" "])
		for x in 3:
			var bits := (accent >> (2 - x)) & 1
			for y in 5:
				bits |= (((int(g[y]) >> (2 - x)) & 1) << (y + 1))
			cols.append(bits)
		cols.append(0)
	for i in gap:
		cols.append(0)
	var img := Image.create(maxi(cols.size(), 1), ROWS, false, Image.FORMAT_L8)
	for x in cols.size():
		for y in ROWS:
			if (cols[x] >> y) & 1:
				img.set_pixel(x, y, Color.WHITE)
	return img


func _apply(t: float) -> void:
	for k: String in _chan:
		var c: Dictionary = _chan[k]["cfg"]
		var scroll: float = float(c.get("start", 0.0)) + t * float(c.get("speed", 5.0))
		RenderingServer.global_shader_parameter_set("ticker_cell_" + k,
				Vector4(float(c.get("cw", 3.4)), float(c.get("ch", 3.0)), float(c.get("g0", 3.2)), floorf(scroll)))
		RenderingServer.global_shader_parameter_set("ticker_txt_" + k,
				Vector4(float(_chan[k]["w"]), float(ROWS), float(c.get("gain", 1.0)), float(c.get("front", -1))))


func _process(dt: float) -> void:
	_hold_clock()
	if _main != null and not bool(_main.get("_started")):
		return
	_t += dt
	_apply(_t)


## The light stands still (F's reel rule): the clock is held at --clock every frame.
func _hold_clock() -> void:
	if _main == null:
		return
	var tod: Variant = _main.get("tod")
	if tod is Object and tod != null:
		(tod as Object).set("speed", 0.0)
		(tod as Object).set("hold_speed", 0.0)
