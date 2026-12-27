extends RefCounted
## The shot stamp (F 2026-12-11: "I want to send a screenshot so it is clear 1:1"): Promo Mode
## draws a thin black and white code in the dimmed band outside its frame guide, so a phone
## screenshot of a framed shot carries the shot itself: the camera (x, y, z, yaw, tilt), the view's
## height of the whole screen and of the guide's frame, the guide's width over its height, the game
## clock, date and weather. tools/promo_shot.py reads it back from the PNG (or a JPEG) and prints the
## game flags and the render size that give the frame's picture, so nobody copies by hand.
## The code spans the picture's whole width (so a resized screenshot keeps its cells):
## - a white row, a black row, ROWS rows of COLS cells with a black cell either side, a black row,
##   a white row: CELLS cells across, each a 110th of the width;
## - the data is BYTES bytes, most significant bit first, a black cell is a 1: the packed shot
##   (below), the first 4 bytes of its SHA-256, then a fixed A5 5A filler.
## The packed shot, little endian: "AW", version, x y z (int32, 1/100 m), yaw (uint16, 1/100 deg),
## tilt (int16, 1/100 deg, up is positive), the frame's height and the screen's (uint32, mm), the
## frame's width over height (uint16, 1/10000), the clock (uint32, millionths of an hour), the date
## (uint32, YYYYMMDD, 0 none), weather (uint8, 0 dry, 1 rain), flags (uint8, bit 0 the game clock).

const COLS := 108
const ROWS := 4
const CELLS := 110
const BYTES := 54
const VERSION := 1
const PACKED := 39
## The rows of cells the code takes (the white rows and the black ones round it included).
const HEIGHT_CELLS := ROWS + 4


## The packed shot with its check and filler: `s` holds x, y, z, yaw, tilt, frame, screen, ratio,
## hour, date, weather, game_clock.
static func pack(s: Dictionary) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(BYTES)
	b[0] = 0x41
	b[1] = 0x57
	b[2] = VERSION
	b.encode_s32(3, roundi(float(s["x"]) * 100.0))
	b.encode_s32(7, roundi(float(s["y"]) * 100.0))
	b.encode_s32(11, roundi(float(s["z"]) * 100.0))
	b.encode_u16(15, roundi(fposmod(float(s["yaw"]), 360.0) * 100.0) % 36000)
	b.encode_s16(17, roundi(float(s["tilt"]) * 100.0))
	b.encode_u32(19, roundi(float(s["frame"]) * 1000.0))
	b.encode_u32(23, roundi(float(s["screen"]) * 1000.0))
	b.encode_u16(27, roundi(float(s["ratio"]) * 10000.0))
	b.encode_u32(29, roundi(float(s["hour"]) * 1000000.0) if float(s["hour"]) >= 0.0 else 0xFFFFFFFF)
	b.encode_u32(33, int(s["date"]))
	b[37] = int(s["weather"])
	b[38] = 1 if bool(s["game_clock"]) else 0
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(b.slice(0, PACKED))
	var sum := ctx.finish()
	for i in 4:
		b[PACKED + i] = sum[i]
	for i in range(PACKED + 4, BYTES):
		b[i] = 0xA5 if (i - PACKED) % 2 == 0 else 0x5A
	return b


## The data cells, COLS x ROWS, row by row: 1 black, 0 white.
static func bits(bytes: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(COLS * ROWS)
	for i in COLS * ROWS:
		out[i] = (bytes[i / 8] >> (7 - i % 8)) & 1
	return out


## The black rectangles of the code (cell units, x and y from its top left, CELLS x HEIGHT_CELLS):
## runs of black cells merged, so the canvas draws a few dozen rectangles.
static func black_runs(bytes: PackedByteArray) -> Array[Rect2]:
	var runs: Array[Rect2] = []
	runs.append(Rect2(0, 1, CELLS, 1))
	runs.append(Rect2(0, 2 + ROWS, CELLS, 1))
	runs.append(Rect2(0, 2, 1, ROWS))
	runs.append(Rect2(CELLS - 1, 2, 1, ROWS))
	var data := bits(bytes)
	for r in ROWS:
		var c := 0
		while c < COLS:
			if data[r * COLS + c] == 1:
				var e := c
				while e < COLS and data[r * COLS + e] == 1:
					e += 1
				runs.append(Rect2(1 + c, 2 + r, e - c, 1))
				c = e
			else:
				c += 1
	return runs


## Draws the code on `canvas` (from its `_draw` or a draw signal) across `width`, its top at `top`.
static func draw(canvas: CanvasItem, bytes: PackedByteArray, top: float, width: float) -> void:
	var cell := width / float(CELLS)
	canvas.draw_rect(Rect2(0.0, top, width, cell * HEIGHT_CELLS), Color.WHITE)
	for r in black_runs(bytes):
		canvas.draw_rect(Rect2(r.position * cell + Vector2(0.0, top), r.size * cell), Color.BLACK)


## The code as a picture `width` pixels wide (a check, a test render); a cell is `width / CELLS`.
static func image(bytes: PackedByteArray, width: int) -> Image:
	var cell := float(width) / float(CELLS)
	var h := ceili(cell * HEIGHT_CELLS)
	var img := Image.create(width, h, false, Image.FORMAT_RGB8)
	img.fill(Color.WHITE)
	for r in black_runs(bytes):
		var a := Vector2i(roundi(r.position.x * cell), roundi(r.position.y * cell))
		var z := Vector2i(roundi((r.position.x + r.size.x) * cell), roundi((r.position.y + r.size.y) * cell))
		img.fill_rect(Rect2i(a, z - a), Color.BLACK)
	return img
