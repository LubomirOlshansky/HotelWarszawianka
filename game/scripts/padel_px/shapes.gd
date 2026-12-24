## The pixel padel's round things and big words, each drawn once into a small texture and then stamped:
## rings, buttons, the ball, the flame, words with a dark line round them. One draw a stamp.
extends RefCounted

const PixelKit := preload("res://scripts/pixel_kit.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const INK := Color8(22, 24, 40)
const BALL: Array[String] = [
	".###.",
	"#OyY#",
	"#yYY#",
	"#YYd#",
	".###.",
]
const BALL_BIG: Array[String] = [
	"..###..",
	".#yyY#.",
	"#yOyYY#",
	"#yyYYY#",
	"#YYYYd#",
	".#YYd#.",
	"..###..",
]
const FLAME: Array[String] = [
	".....R.....",
	"....RR.....",
	"....RRR....",
	"...RRRR.R..",
	"..RRRRRRR..",
	".RRROORRRR.",
	".RROOOORRR.",
	"RRROOOOORRR",
	"RROOGGOOORR",
	"RROOGGGOORR",
	"RRROGGGORRR",
	".RROGGGORR.",
	"..RROGORR..",
	"....RRR....",
]
const FLAME_ROWS := 14
const KEYS := {"#": INK, "Y": Color8(228, 242, 58), "y": Color8(244, 252, 128), "O": Color8(255, 255, 236), "d": Color8(168, 190, 50)}
const HOT_KEYS := {"#": INK, "Y": Color8(255, 116, 38), "y": Color8(255, 206, 72), "O": Color8(255, 255, 236), "d": Color8(222, 52, 40)}
const FLAME_KEYS := {"R": Color8(238, 66, 46), "O": Color8(255, 140, 44), "G": Color8(255, 220, 96)}
const COLD_KEYS := {"R": Color8(78, 84, 116), "O": Color8(96, 102, 136), "G": Color8(116, 122, 156)}
## How many textures are kept before the store starts over.
const MAX := 200

static var _store := {}


static func _keep(key: Variant, img: Image) -> ImageTexture:
	if _store.size() >= MAX:
		_store.clear()
	var tex := ImageTexture.create_from_image(img)
	_store[key] = tex
	return tex


static func _put(pen: PixelKit, tex: Texture2D, x: float, y: float, tint := Color.WHITE) -> void:
	pen.sprite(tex, Rect2(Vector2.ZERO, tex.get_size()), x, y, 1.0, tint)


static func _picture(rows: Array[String], keys: Dictionary) -> Image:
	var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if keys.has(rows[y][x]):
				img.set_pixel(x, y, keys[rows[y][x]])
	return img


## A ring, its middle at `c`, `rx` and `ry` points; `wide` points thick.
static func ring(pen: PixelKit, c: Vector2, rx: int, ry: int, col: Color, wide := 1) -> void:
	var key := Vector3i(rx, ry, wide)
	var tex: ImageTexture = _store.get(key)
	if tex == null:
		var img := Image.create(rx * 2 + 1, ry * 2 + 1, false, Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				if _in(x - rx, y - ry, rx, ry) and not (_in(x - rx, y - ry, rx - wide, ry - wide)):
					img.set_pixel(x, y, Color.WHITE)
		tex = _keep(key, img)
	_put(pen, tex, roundf(c.x) - rx, roundf(c.y) - ry, col)


static func _in(x: float, y: float, rx: float, ry: float) -> bool:
	if rx <= 0.0 or ry <= 0.0:
		return false
	return pow(x / (rx + 0.35), 2.0) + pow(y / (ry + 0.35), 2.0) <= 1.0


## A round button: the dark line, a light upper edge, the face, a darker foot; pressed, it sinks.
static func button(pen: PixelKit, c: Vector2, r: int, face: Color, down := false) -> void:
	var key := [r, face.to_rgba32(), down]
	var tex: ImageTexture = _store.get(key)
	if tex == null:
		var img := Image.create(r * 2 + 1, r * 2 + 4, false, Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var low := _in(x - r, y - r - 3, r, r)
				var top := _in(x - r, y - r - (2 if down else 0), r, r)
				if not low and not top:
					continue
				var col := INK
				var dy := y - r - (2 if down else 0)
				if _in(x - r, dy, r - 1, r - 1):
					col = face
					if not _in(x - r, dy - 1, r - 1, r - 1) and dy < 0:
						col = face.lightened(0.45)
				elif _in(x - r, y - r - 3, r - 1, r - 1):
					col = face.darkened(0.35)
				img.set_pixel(x, y, col)
		tex = _keep(key, img)
	_put(pen, tex, roundf(c.x) - r, roundf(c.y) - r)


static func ball(pen: PixelKit, c: Vector2, hot := false) -> void:
	var key := "ball%d" % int(hot)
	var tex: ImageTexture = _store.get(key)
	if tex == null:
		tex = _keep(key, _picture(BALL_BIG, HOT_KEYS if hot else KEYS))
	_put(pen, tex, roundf(c.x) - 3, roundf(c.y) - 3)


## The flame, filled to `share` from the bottom; its middle at `c`.
static func flame(pen: PixelKit, c: Vector2, share: float) -> void:
	for lit in 2:
		var key := "flame%d" % lit
		var tex: ImageTexture = _store.get(key)
		if tex == null:
			tex = _keep(key, _picture(FLAME, FLAME_KEYS if lit == 1 else COLD_KEYS))
		var rows := int(round(FLAME_ROWS * clampf(share, 0.0, 1.0))) if lit == 1 else FLAME_ROWS
		if rows > 0:
			pen.sprite(tex, Rect2(0, FLAME_ROWS - rows, 11, rows), roundf(c.x) - 5, roundf(c.y) - 7 + FLAME_ROWS - rows)


## A word with a dark line round it and a dark foot, `scale` points a font point, centred on x.
static func word(pen: PixelKit, text: String, x: float, y: float, col: Color, scale := 1, centre := true) -> void:
	text = text.to_upper().replace("\"", "”")
	var key := "%d:%s" % [scale, text]
	var tex: ImageTexture = _store.get(key)
	if tex == null:
		var w := PixelFont.width(text)
		if w <= 0:
			return
		var ink := Image.create(w * scale + 2, PixelFont.ROWS * scale + 2 + scale, false, Image.FORMAT_RGBA8)
		var top := ink.duplicate() as Image
		var put := func(px: int, row: int) -> void:
			ink.fill_rect(Rect2i(px * scale, row * scale, scale + 2, scale + 2 + (scale - 1)), INK)
			top.fill_rect(Rect2i(px * scale + 1, row * scale + 1, scale, scale), Color.WHITE)
		PixelFont.each_pixel(text, 0, put)
		ink.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)
		tex = _keep(key, ink)
	_put(pen, tex, roundf(x - tex.get_width() * 0.5) if centre else roundf(x) - 1, roundf(y) - 1, col)
