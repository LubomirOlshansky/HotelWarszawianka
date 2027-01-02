extends "res://scripts/facade_kit.gd"
## Display goods and signs for the Warsaw ground-floor kit, all poured into the building mesh.

const SHOP_FILE := "res://data/shopfronts.json"
const SHOP_BLACK := Color("#211c20")
const SHOP_CREAM := Color("#f8e9cd")
const SHOP_AMBER := Color("#ffbf67")
const SHOP_GOLD := Color("#e6ab48")
const SHOP_RED := Color("#c74632")
const SHOP_GREEN := Color("#28775b")
const SHOP_BLUE := Color("#386d91")
const SHOP_MILK := Color("#f5eee2")
const SHOP_IRON := Color("#343039")

static var _shop_trades: Dictionary = _read_shop_trades()
const SHOP_MARKS := {"É": "E", "Ö": "O"}
const SHOP_ALIASES := {"–": "-", "−": "-", "•": "·", "’": "'", "‘": "'", "“": "”", "…": "."}

## Shop capitals with diagonal strokes and bevelled bowls. Each row gives a rectangle
## (left, top, right, bottom) or four corners in body-cell coordinates.
const SHOP_CAPITALS := {
	"A": [[0, 7, 1.12, 0, 2.15, 0, 1.07, 7], [3.88, 0, 5, 7, 3.93, 7, 2.85, 0],
		[2.15, 0, 2.85, 0, 3.02, 1.12, 1.98, 1.12], [1.564, 3.8, 3.436, 3.8, 3.606, 4.9, 1.394, 4.9]],
	"B": [[0, 0, 1, 7], [1, 0, 4, 1], [1, 3, 4, 4], [1, 6, 4, 7],
		[4, 0, 5, 1, 5, 3, 4, 4], [4, 4, 5, 3.6, 5, 6, 4, 7]],
	"C": [[0, 1, 1, 0, 5, 0, 5, 1], [0, 1, 1, 6], [0, 6, 5, 6, 5, 7, 1, 7]],
	"D": [[0, 0, 1, 7], [1, 0, 4, 0, 5, 1, 1, 1], [4, 1, 5, 6], [1, 6, 5, 6, 4, 7, 1, 7]],
	"G": [[0, 1, 1, 0, 5, 0, 5, 1], [0, 1, 1, 6], [0, 6, 5, 6, 5, 7, 1, 7],
		[4, 3, 5, 6], [2.4, 3, 4, 4]],
	"I": [[0, 0, 3, 1], [1, 1, 2, 6], [0, 6, 3, 7]],
	"J": [[2.05, 0, 5, 1], [3, 1, 4, 6], [0, 6, 4, 6, 3, 7, 1, 7], [0, 4.8, 1, 6]],
	"K": [[0, 0, 1, 7], [1, 2.76, 3.84, 0, 5, 0, 1, 4.29], [1.67, 3.58, 2.35, 2.86, 5, 7, 3.72, 7]],
	"M": [[0, 0, 1, 7], [4, 0, 5, 7],
		[1, 0, 2.5, 2.18, 2.5, 3.95, 1, 1.75], [2.5, 2.18, 4, 0, 4, 1.75, 2.5, 3.95]],
	"N": [[0, 0, 1, 7], [4, 0, 5, 7], [1, 0, 4, 5.12, 4, 7, 1, 1.88]],
	"O": [[0, 1, 1, 0, 4, 0, 5, 1], [0, 1, 1, 6], [4, 1, 5, 6], [0, 6, 5, 6, 4, 7, 1, 7]],
	"P": [[0, 0, 1, 7], [1, 0, 4, 0, 5, 1, 1, 1], [4, 1, 5, 3], [1, 3, 5, 3, 4, 4, 1, 4]],
	"R": [[0, 0, 1, 7], [1, 0, 4, 0, 5, 1, 1, 1], [4, 1, 5, 3], [1, 3, 5, 3, 4, 4, 1, 4],
		[1.8, 4, 3, 4, 5, 7, 3.72, 7]],
	"S": [[0, 1, 1, 0, 5, 0, 5, 1], [0, 1, 1, 3], [0, 3, 4, 3, 5, 4, 1, 4],
		[4, 4, 5, 6], [0, 6, 5, 6, 4, 7, 0, 7]],
	"U": [[0, 0, 1, 6], [4, 0, 5, 6], [0, 6, 5, 6, 4, 7, 1, 7]],
	"V": [[0, 0, 1.13, 0, 2.512, 4.9, 1.93, 7], [3.87, 0, 5, 0, 3.07, 7, 1.93, 7]],
	"W": [[0, 0, 0.95, 0, 2.03, 7, 1, 7], [1.75, 5.2, 2.5, 2.8, 2.5, 5.3, 2.03, 7],
		[2.5, 2.8, 3.25, 5.2, 2.97, 7, 2.5, 5.3], [4.05, 0, 5, 0, 4, 7, 2.97, 7]],
	"Y": [[0, 0, 1.17, 0, 2.496, 2.8, 1.91, 4.03], [3.83, 0, 5, 0, 3.09, 4.03, 1.91, 4.03],
		[1.91, 4.03, 3.09, 7]],
	"Z": [[0, 0, 5, 1], [3.77, 1, 5, 1, 1.23, 6, 0, 6], [0, 6, 5, 7]]
}

## While an open shop's hanging sign is drawn: its painted faces keep their colour at night.
var _blade_lit := false

static var _shop_glyphs: Dictionary = _read_shop_glyphs()
static var _shop_words: Dictionary = _read_shop_words()


## Freeze the catalogue at script initialization, before a worker builds any walls.
static func _read_shop_trades() -> Dictionary:
	var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(SHOP_FILE))
	if file is Dictionary and file.get("trades") is Dictionary and file["trades"].has("spozywczy"):
		return file["trades"]
	push_error("shop_dress: missing or invalid shopfronts.json")
	return {"spozywczy": {"names": ["SKLEP"], "goods": "grocery", "blade": "apple",
			"paints": [["#2f6a3f", "#fbf2cf"]], "night": "open"}}


## The few fixed notices (a "to let" sheet), by name.
static func _read_shop_words() -> Dictionary:
	var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(SHOP_FILE))
	return file.get("words", {}) if file is Dictionary else {}


## Cache the merged rectangles once, including the local shop accents. Measure and draw
## from the same data so a supported glyph can never disappear during fitting.
static func _read_shop_glyphs() -> Dictionary:
	var glyphs := {}
	var chars: Array = PixelFont.GLYPHS.keys() + PixelFont.MARKED.keys() + SHOP_MARKS.keys()
	for ch: String in chars:
		var base: String = SHOP_MARKS.get(ch, ch)
		var pixels := PixelFont.pixels(base)
		var acute: bool = ch == "É" or (PixelFont.MARKED.has(ch) and PixelFont.MARKED[ch][1] == "acute")
		if acute:
			pixels = pixels.filter(func(p: Vector2i) -> bool: return p.y >= PixelFont.BODY)
		if ch == "Ö":
			pixels.append_array([Vector2i(1, 0), Vector2i(3, 0)])
		var cap: String = PixelFont.MARKED[base][0] if PixelFont.MARKED.has(base) else base
		var runs: Array[PackedVector2Array] = []
		if SHOP_CAPITALS.has(cap):
			pixels = pixels.filter(func(p: Vector2i) -> bool: return p.y < PixelFont.BODY or p.y >= PixelFont.BODY + 7)
			for stroke: Array in SHOP_CAPITALS[cap]:
				var points := PackedVector2Array()
				if stroke.size() == 4:
					points = _shop_rect_run(Rect2(stroke[0], stroke[1], stroke[2] - stroke[0], stroke[3] - stroke[1]))
				else:
					for i in range(0, stroke.size(), 2):
						points.append(Vector2(stroke[i], stroke[i + 1]))
				for i in points.size():
					points[i].y += PixelFont.BODY
				runs.append(points)
		while not pixels.is_empty():
			var p := pixels[0]
			var width := 1
			while pixels.has(p + Vector2i(width, 0)):
				width += 1
			var rows := 1
			while range(width).all(func(x: int) -> bool: return pixels.has(p + Vector2i(x, rows))):
				rows += 1
			var size := Vector2i(width, rows)
			# An upright that continues through a crossbar often saves a run.
			var narrow := width
			for dy in range(1, PixelFont.ROWS - p.y):
				while narrow > 0 and not range(narrow).all(func(x: int) -> bool: return pixels.has(p + Vector2i(x, dy))):
					narrow -= 1
				if narrow == 0:
					break
				if narrow * (dy + 1) > size.x * size.y:
					size = Vector2i(narrow, dy + 1)
			for dy in size.y:
				for dx in size.x:
					pixels.erase(p + Vector2i(dx, dy))
			runs.append(_shop_rect_run(Rect2(p, size)))
		if acute:
			runs.append(PackedVector2Array([Vector2(1.6, 1.3), Vector2(3, 0), Vector2(4.15, 0), Vector2(2.75, 1.3)]))
		glyphs[ch] = {"width": PixelFont.char_width(base), "runs": runs}
	return glyphs


## Four corners in reading order, with y measured down from the accent row.
static func _shop_rect_run(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
			rect.end, Vector2(rect.position.x, rect.end.y)])


## An unknown trade gets the local grocer. The returned row is shared catalogue data.
func kit_shop_trade(trade: String) -> Dictionary:
	return _shop_trades.get(trade, _shop_trades["spozywczy"])


## Early panes go dark as the retail share falls below their rank. Late panes stay below the
## overnight share, and all-night windows use the three steady shop-glass colours.
func kit_shop_glass(trade: String, seed: int) -> float:
	match str(kit_shop_trade(trade).get("night", "open")):
		"early":
			return pack_pane(PANE_RETAIL, 0.56 + posmod(seed, 4) * 0.03125, 0.56 + posmod(seed, 3) * 0.03125)
		"late":
			return pack_pane(PANE_RETAIL, 0.06 + posmod(seed, 4) * 0.03125, 0.65 + posmod(seed, 3) * 0.0625)
	return M_PAVILION + [0.90625, 0.875, 0.9375][posmod(seed, 3)]


## A vertex in facade coordinates. Keeping all dressing in this frame also lets a shop turn a corner.
func _shop_point(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## A shallow display solid with the concealed back and bottom left out. Side and top colours
## keep the outline of the goods legible from both ends of the street.
func _shop_goods_box(u: float, w: float, y: float, h: float, v: float, depth: float, colour: Color) -> void:
	var l := u - w * 0.5
	var r := u + w * 0.5
	var top := y + h
	var back := v - depth
	var fl := _shop_point(l, y, v)
	var fr := _shop_point(r, y, v)
	var tl := _shop_point(l, top, v)
	var tr := _shop_point(r, top, v)
	var bl := _shop_point(l, y, back)
	var br := _shop_point(r, y, back)
	var btl := _shop_point(l, top, back)
	var btr := _shop_point(r, top, back)
	var along := Vector3(_a.x, 0.0, _a.y)
	var keep := _mode
	_mode = M_STONE
	_quad(fl, fr, tr, tl, Vector3(_b.x, 0.0, _b.y), colour)
	_quad(bl, fl, tl, btl, -along, colour.darkened(0.16))
	_quad(fr, br, btr, tr, along, colour.darkened(0.16))
	_quad(btl, tl, tr, btr, Vector3.UP, colour.lightened(0.10))
	_mode = keep


## One facet of a profiled display solid, facing the glass. A front and selected top/side
## returns give round goods and tailored shapes depth at a grazing view.
func _shop_goods_profile(u: float, y: float, v: float, outline: PackedVector2Array,
		ink: Color, depth := 0.0, rim_edges: Array[int] = []) -> void:
	var ring := kit_ccw(outline)
	var front := PackedVector3Array()
	for p in ring:
		front.append(_shop_point(u + p.x, y + p.y, v))
	var indices := Geometry2D.triangulate_polygon(ring)
	var keep := _mode
	_mode = M_STONE
	var out := Vector3(_b.x, 0.0, _b.y)
	var uv := Vector2(-1.0, -1.0)
	for i in range(0, indices.size(), 3):
		_tri(front[indices[i]], front[indices[i + 1]], front[indices[i + 2]], out, ink, uv, uv, uv, -1.0, false)
	for i in rim_edges:
		var j := (i + 1) % ring.size()
		var a := front[i]
		var b := front[j]
		var drop := out * depth
		var n := (b - a).cross(out).normalized()
		_quad(a, b, b - drop, a - drop, n, ink.darkened(0.18) if n.y < 0.25 else ink.lightened(0.10))
	_mode = keep


## A regular face in metres, used for clocks, bottle shoulders and wheel hardware.
static func _shop_ring(n: int, radii: Vector2, centre := Vector2.ZERO, phase := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in n:
		points.append(centre + Vector2.from_angle(phase + TAU * i / n) * radii)
	return points


## A flat thick stroke in the display plane. Used for chair legs and bicycle tubes, where the
## negative space around the frame is worth keeping at phone size.
func _shop_goods_stroke(a: Vector2, b: Vector2, width: float, v: float, colour: Color) -> void:
	var side := (b - a).orthogonal().normalized() * (width * 0.5)
	var a0 := a - side
	var a1 := a + side
	var b0 := b - side
	var b1 := b + side
	var keep := _mode
	_mode = M_STONE
	_quad(_shop_point(a0.x, a0.y, v), _shop_point(b0.x, b0.y, v),
			_shop_point(b1.x, b1.y, v), _shop_point(a1.x, a1.y, v), Vector3(_b.x, 0, _b.y), colour)
	_mode = keep


## A pair of concentric rims, with actual air behind the spokes.
func _shop_bike_wheel(u: float, y: float, r: float, v: float, colour: Color) -> void:
	var outer := _shop_ring(8, Vector2(r, r))
	var inner := _shop_ring(8, Vector2(r - 0.061, r - 0.061))
	var keep := _mode
	_mode = M_STONE
	for i in 8:
		var j := (i + 1) % 8
		_quad(_shop_point(u + outer[i].x, y + outer[i].y, v), _shop_point(u + outer[j].x, y + outer[j].y, v),
				_shop_point(u + inner[j].x, y + inner[j].y, v), _shop_point(u + inner[i].x, y + inner[i].y, v),
				Vector3(_b.x, 0.0, _b.y), colour)
	_mode = keep
	_shop_goods_stroke(Vector2(u, y - r + 0.04), Vector2(u, y + r - 0.04), 0.061, v - 0.021, SHOP_MILK.darkened(0.35))


## The bottle neck and shoulder share one silhouette so the bottle reads from the side.
func _shop_bottle(u: float, y: float, v: float, w: float, h: float, ink: Color, label: Color) -> void:
	_shop_goods_profile(u, y, v, PackedVector2Array([
		Vector2(-w * 0.5, 0), Vector2(w * 0.5, 0), Vector2(w * 0.5, h * 0.67),
		Vector2(w * 0.20, h * 0.78), Vector2(w * 0.20, h), Vector2(-w * 0.20, h),
		Vector2(-w * 0.20, h * 0.78), Vector2(-w * 0.5, h * 0.67)]), ink, w * 0.50, [1, 4, 7])
	_kquad(u - w * 0.37, u + w * 0.37, y + h * 0.26, y + h * 0.50, v + 0.021, label)


## A standing coat or dress with a cropped return on each side and a form visible above its collar.
func _shop_dummy(u: float, y: float, h: float, w: float, v: float, cloth: Color, trim: Color, dress: bool, d: float) -> void:
	_shop_goods_box(u, w * 0.29, y, h * 0.13, v - 0.02 * d, 0.13 * d, trim.darkened(0.22))
	var hem := h * 0.11
	var flare := 0.58 if dress else 0.37
	_shop_goods_profile(u, y, v, PackedVector2Array([
		Vector2(-w * flare, hem), Vector2(w * flare, hem), Vector2(w * 0.31, h * 0.49),
		Vector2(w * 0.51, h * 0.39), Vector2(w * 0.47, h * 0.77), Vector2(w * 0.25, h * 0.90),
		Vector2(-w * 0.25, h * 0.90), Vector2(-w * 0.47, h * 0.77),
		Vector2(-w * 0.51, h * 0.39), Vector2(-w * 0.31, h * 0.49)
	]), cloth, 0.12 * d, [1, 5, 7])
	_shop_goods_profile(u, y, v - 0.021 * d, PackedVector2Array([
		Vector2(-w * 0.16, h * 0.86), Vector2(w * 0.16, h * 0.86),
		Vector2(w * 0.12, h), Vector2(-w * 0.12, h)
	]), trim, 0.09 * d, [2])
	_ktri(u - w * 0.22, y + h * 0.87, u + w * 0.22, y + h * 0.87,
			u + w * 0.03, y + h * 0.66, v + 0.021 * d, trim)


## One downturned shade and a short suspension. The warm aperture is small enough for a closed shop.
func _shop_display_lamp(u: float, y: float, top: float, v: float, w: float, lamp: Color, lit: bool) -> void:
	_kquad(u - 0.028, u + 0.028, y + w * 0.17, top, v - 0.031, lamp.darkened(0.60))
	_shop_goods_profile(u, y, v, PackedVector2Array([
		Vector2(-w * 0.50, 0), Vector2(w * 0.50, 0), Vector2(w * 0.23, w * 0.24),
		Vector2(-w * 0.23, w * 0.24)]), lamp, 0.12, [1, 2, 3])
	_kquad(u - w * 0.39, u + w * 0.39, y - 0.055, y + 0.013, v - 0.027,
			SHOP_AMBER if lit else lamp.darkened(0.32), M_LAMP if lit else M_STONE)


## Fit the counter groups to the opening, then use the height independently for
## people, shelves or a wall-mounted display above the counter.
func kit_shop_goods(u0: float, u1: float, y0: float, y1: float, v0: float, v1: float, trade: String, seed: int) -> void:
	var row := kit_shop_trade(trade)
	var goods: String = row.get("goods", "grocery")
	var paints: Array = row["paints"]
	var pair: Array = paints[posmod(seed, paints.size())]
	var paint := Color(str(pair[0]))
	var ink := Color(str(pair[1]))
	var early: bool = row.get("night") == "early"
	var side := -1.0 if posmod(seed, 2) == 0 else 1.0
	var shift := side * (0.07 + posmod(seed, 3) * 0.035)
	var w := u1 - u0
	var h := y1 - y0
	var depth := v1 - v0
	if w < 0.40 or h < 0.32 or depth < 0.12:
		return
	var fit := minf(1.0, minf(w / 3.2, h / 2.2))
	var centre := (u0 + u1) * 0.5 + shift * fit
	var d := minf(depth / 0.45, 1.0)
	var v := lerpf(v0, v1, 0.73)
	var at := Vector3(centre, y0, v)
	var reach := y0 + h * 0.69
	if goods in ["fashion", "clothes"]:
		_shop_fashion((u0 + u1) * 0.5, y0, y1, w, v0, v1, paint, ink, side, goods == "fashion", seed)
		return
	if goods in ["books", "shelves"]:
		_shop_shelves(goods, trade, at, fit, d, paint, ink, side, seed, maxf(1.56 * fit, reach - y0))
	elif goods in ["ice_cream", "fish", "tea", "chocolate", "dining", "spit", "toys", "instruments", "hats", "sausages"]:
		_shop_new_display(goods, at, fit, d, paint, ink, side, w, h, reach, v0)
	else:
		_shop_display(goods, at, fit, d, paint, ink, side, seed, early, y1, reach)
		if h > 2.2 and goods not in ["cafe", "lamps"]:
			var board_u := centre + side * w * 0.15
			var board_v := v0 + 0.055 * d
			if goods == "flowers":
				_shop_dried_flowers(board_u, reach, board_v, w)
			else:
				_shop_price_board(board_u, reach, board_v, minf(w * 0.49, 1.16), minf(h * 0.26, 0.64), v0, paint, ink)
	if early and goods not in ["cafe", "lamps"]:
		var lamp_u := centre - side * fit * 0.91
		var lamp_v := lerpf(v0, v1, 0.42)
		# One small ceiling lamp needs only its two visible strokes.
		_kquad(lamp_u - 0.032, lamp_u + 0.032, y1 - 0.10 * fit, y1, lamp_v, SHOP_IRON)
		_kquad(lamp_u - 0.11 * fit, lamp_u + 0.11 * fit, y1 - 0.155 * fit, y1 - 0.10 * fit,
				lamp_v + 0.021 * d, SHOP_AMBER, M_LAMP)


## An enamel board fixed to the rear of the display. Leave open glass around it.
func _shop_price_board(u: float, top: float, v: float, w: float, h: float, back: float, paint: Color, ink: Color) -> void:
	var base := paint.darkened(0.28)
	var text := _shop_sign_ink(base, ink)
	_kquad(u - w * 0.5, u + w * 0.5, top - h, top, v, base)
	var keep := _mode
	_mode = M_STONE
	_quad(_shop_point(u - w * 0.5, top, back), _shop_point(u + w * 0.5, top, back),
			_shop_point(u + w * 0.5, top, v), _shop_point(u - w * 0.5, top, v), Vector3.UP, base.lightened(0.13))
	_mode = keep
	for i in 3:
		var y0 := top - h * (0.27 + i * 0.24)
		_kquad(u - w * 0.36, u + w * (0.34 if i == 0 else 0.12), y0, y0 + h * 0.085, v + 0.021, text)


## Two dried bouquets from a timber rail fill the upper florist's window.
func _shop_dried_flowers(u: float, y: float, v: float, w: float) -> void:
	var half := minf(w * 0.22, 0.44)
	_kquad(u - half, u + half, y - 0.08, y, v, PAL_TIMBER)
	for side: float in [-1.0, 1.0]:
		var c := u + side * half * 0.50
		_ktri(c - 0.03, y - 0.04, c - half * 0.42, y - 0.51,
				c + half * 0.40, y - 0.45, v + 0.021, SHOP_GOLD if side < 0.0 else SHOP_RED.darkened(0.27))


## Chunky display groups with a tall accent, an open gap and something lower on the sill.
func _shop_display(goods: String, at: Vector3, s: float, d: float,
		paint: Color, ink: Color, side: float, seed: int, early: bool, top: float, reach: float) -> void:
	var u := at.x
	var y := at.y
	var v := at.z
	var a := u - side * 0.73 * s
	var b := u + side * 0.81 * s
	match goods:
		"bread":
			_shop_bakery(at, s, d, paint, side)
		"cakes":
			for i in 3:
				var c := u + (i - 1) * 0.83 * s
				var h := (0.26 + posmod(i + seed, 3) * 0.21) * s
				_shop_goods_box(c, 0.14 * s, y, h, v - 0.032 * d, 0.10 * d, paint.darkened(0.27))
				_shop_goods_box(c, 0.56 * s, y + h - 0.018 * s, 0.08 * s, v, 0.21 * d, ink)
				var cake := SHOP_CREAM if i != 1 else Color("#793f37")
				_shop_goods_profile(c, y + h + 0.062 * s, v - 0.021 * d, PackedVector2Array([
					Vector2(-0.22, 0) * s, Vector2(0.22, 0) * s, Vector2(0.22, 0.15) * s,
					Vector2(0.13, 0.23) * s, Vector2(-0.14, 0.23) * s, Vector2(-0.22, 0.15) * s
				]), cake, 0.16 * d, [1, 3, 5])
		"flowers":
			_shop_flowers(at, s, d, paint, side)
		"antiques", "clocks":
			if goods == "clocks":
				_shop_goods_profile(a, y, v - 0.036 * d, PackedVector2Array([
					Vector2(-0.18, 0) * s, Vector2(0.18, 0) * s, Vector2(0.18, 0.32) * s, Vector2(-0.18, 0.32) * s
				]), paint, 0.17 * d, [1, 3])
				_shop_clock(a, y + 0.29 * s, v - 0.022 * d, 0.41 * s, d, ink, true)
				_shop_clock(b, y, v, 0.24 * s, d, ink, true)
			else:
				_shop_goods_box(a, 1.01 * s, y, 0.45 * s, v, 0.28 * d, paint)
				_shop_goods_box(b, 0.69 * s, y, 0.24 * s, v - 0.04 * d, 0.22 * d, paint)
				_shop_clock(a, y + 0.45 * s, v - 0.021 * d, 0.39 * s, d, ink)
				_shop_clock(b, y + 0.24 * s, v - 0.061 * d, 0.23 * s, d, ink)
				_shop_goods_box(b + side * 0.11 * s, 0.20 * s, y + 0.24 * s, 0.18 * s, v - 0.028 * d, 0.13 * d,
						SHOP_GOLD.darkened(0.2))
		"cafe":
			_shop_cafe(at, s, d, paint, ink, side, top, reach)
		"workshop":
			_shop_goods_box(a, 1.18 * s, y, 0.62 * s, v, 0.28 * d, paint)
			_shop_goods_box(b, 0.69 * s, y, 0.25 * s, v - 0.041 * d, 0.20 * d, ink.darkened(0.50))
			_shop_goods_profile(a, y + 0.62 * s, v - 0.021 * d, PackedVector2Array([
				Vector2(-0.44, 0) * s, Vector2(0.46, 0) * s, Vector2(0.46, 0.15) * s,
				Vector2(0.34, 0.24) * s, Vector2(-0.08, 0.24) * s, Vector2(-0.08, 0.64) * s,
				Vector2(-0.38, 0.64) * s, Vector2(-0.44, 0.12) * s
			]), SHOP_BLACK, 0.19 * d, [1, 3, 5, 7])
			_shop_goods_profile(b, y + 0.25 * s, v - 0.072 * d, PackedVector2Array([
				Vector2(-0.28, 0) * s, Vector2(0.29, 0) * s, Vector2(0.29, 0.10) * s,
				Vector2(-0.08, 0.21) * s, Vector2(-0.26, 0.23) * s
			]), SHOP_CREAM.darkened(0.22), 0.14 * d, [1, 2, 3, 4])
		"salon":
			_shop_salon(at, s, d, paint, ink, side)
		"grocery":
			_shop_grocery(at, s, d, paint, side)
		"records":
			_shop_goods_box(a, 1.25 * s, y, 0.44 * s, v, 0.27 * d, paint)
			_shop_goods_box(b, 0.76 * s, y, 0.25 * s, v, 0.24 * d, paint)
			for i in 3:
				var c := a + (i - 1) * 0.39 * s
				var height := (0.50 + 0.10 * posmod(i + seed, 3)) * s
				_shop_goods_box(c, 0.34 * s, y + 0.44 * s, height, v - (0.035 + i * 0.023) * d, 0.10 * d,
						[ink, SHOP_RED, SHOP_BLUE][i])
			_shop_goods_profile(b, y + 0.52 * s, v - 0.035 * d,
					_shop_ring(8, Vector2(0.27, 0.27) * s, Vector2.ZERO, PI / 8.0), SHOP_BLACK, 0.09 * d, [1, 3, 5, 7])
			_shop_goods_profile(b, y + 0.52 * s, v - 0.014 * d, _shop_ring(6, Vector2.ONE * 0.092 * s), ink)
		"bottles":
			_shop_goods_box(a, 1.15 * s, y, 0.62 * s, v, 0.28 * d, paint)
			_shop_goods_box(b, 0.78 * s, y, 0.21 * s, v, 0.24 * d, paint)
			for i in 3:
				_shop_bottle(a + (i - 1) * 0.33 * s, y + 0.62 * s, v - (0.032 + i * 0.024) * d, 0.25 * s,
						(0.51 + posmod(i + seed, 3) * 0.14) * s, SHOP_GREEN.darkened(0.44), ink)
			_shop_bottle(b, y + 0.21 * s, v - 0.033 * d, 0.31 * s, 0.53 * s, SHOP_RED.darkened(0.37), ink)
		"bikes":
			_shop_bicycle(at, s, d, ink, side)
			_shop_goods_box(b + side * 0.17 * s, 0.52 * s, y, 0.23 * s, v - 0.04 * d, 0.25 * d, paint)
		"posters", "poster_blank":
			_shop_prints(goods, at, s, d, paint, ink, side)
		"washers":
			_shop_washers(at, s, d, paint, ink, side)
		"lamps":
			_shop_goods_box(b, 0.79 * s, y, 0.34 * s, v - 0.014 * d, 0.21 * d, paint)
			_shop_goods_box(b, 0.09 * s, y + 0.34 * s, 0.27 * s, v - 0.08 * d, 0.11 * d, SHOP_BLACK)
			_shop_display_lamp(a, reach - 0.17 * s, top, v - 0.051 * d, 0.70 * s, ink, true)
			_shop_display_lamp(u + side * 0.14 * s, reach - 0.41 * s, top, v - 0.025 * d, 0.34 * s, paint.lightened(0.28), not early)
			_shop_goods_profile(b, y + 0.58 * s, v - 0.031 * d, PackedVector2Array([
				Vector2(-0.29, 0) * s, Vector2(0.29, 0) * s, Vector2(0.16, 0.31) * s, Vector2(-0.16, 0.31) * s
			]), SHOP_CREAM, 0.17 * d, [1, 2, 3])


## The loaves sit on a sloping board, with their front feet at the board's lip.
func _shop_bakery(at: Vector3, s: float, d: float, paint: Color, side: float) -> void:
	var a := at.x - side * 0.53 * s
	var b := at.x + side * 0.90 * s
	var y := at.y
	var v := at.z
	_shop_goods_box(a, 1.50 * s, y, 0.38 * s, v - 0.018 * d, 0.26 * d, paint)
	_shop_goods_box(b, 0.80 * s, y, 0.26 * s, v, 0.26 * d, paint)
	var p := _shop_point(a - 0.77 * s, y + 0.38 * s, v)
	var q := _shop_point(a + 0.77 * s, y + 0.38 * s, v)
	var r := _shop_point(a + 0.77 * s, y + 0.58 * s, v - 0.28 * d)
	var t := _shop_point(a - 0.77 * s, y + 0.58 * s, v - 0.28 * d)
	var keep := _mode
	_mode = M_STONE
	_quad(p, q, r, t, (r - q).cross(q - p).normalized(), PAL_TIMBER)
	var along := Vector3(_a.x, 0.0, _a.y)
	var uv := Vector2(-1, -1)
	var drop := Vector3.UP * (0.20 * s)
	_tri(p, t, t - drop, -along, paint, uv, uv, uv, -1.0, false)
	_tri(q, r, r - drop, along, paint, uv, uv, uv, -1.0, false)
	_mode = keep
	for i in 3:
		var c := a + (i - 1) * 0.46 * s
		var h := (0.31 + 0.16 * i) * s
		_shop_goods_profile(c, y + 0.38 * s + 0.20 * s * 0.12, v - 0.034 * d, PackedVector2Array([
			Vector2(-0.19 * s, 0), Vector2(0.19 * s, 0), Vector2(0.19 * s, h * 0.60),
			Vector2(0.11 * s, h), Vector2(-0.10 * s, h), Vector2(-0.19 * s, h * 0.65)
		]), SHOP_GOLD.darkened(0.075 * i), 0.18 * d, [1, 5])
		_ktri(c - 0.08 * s, y + 0.50 * s, c + 0.08 * s, y + 0.55 * s, c + 0.05 * s,
				y + 0.60 * s, v - 0.013 * d, SHOP_CREAM.darkened(0.18))
	_shop_goods_box(b, 0.53 * s, y + 0.26 * s, 0.22 * s, v - 0.035 * d, 0.17 * d, SHOP_GOLD.darkened(0.25))


## Three buckets are offset in depth, with a large cut bouquet whose colour reaches above the foliage.
func _shop_flowers(at: Vector3, s: float, d: float, paint: Color, side: float) -> void:
	for i in 3:
		var u := at.x + side * (i - 1) * 0.83 * s
		var y := at.y
		var v := at.z - absf(i - 1) * 0.04 * d
		var h := (0.37 + 0.11 * i) * s
		var r := (0.24 + 0.04 * (1 - absf(i - 1))) * s
		_shop_goods_profile(u, y, v, PackedVector2Array([
			Vector2(-r * 0.76, 0), Vector2(r * 0.76, 0), Vector2(r, h), Vector2(-r, h)
		]), paint.lightened(0.19), 0.23 * d, [1, 2, 3])
		var crown := (0.34 if i != 1 else 0.75) * s
		_shop_goods_profile(u, y + h - 0.020 * s, v - 0.035 * d, PackedVector2Array([
			Vector2(-r * 0.51, 0), Vector2(r * 0.48, 0), Vector2(r * 1.42, crown * 0.59),
			Vector2(r * 0.81, crown * 0.88), Vector2(r * 0.12, crown),
			Vector2(-r * 1.24, crown * 0.77), Vector2(-r * 1.38, crown * 0.48)
		]), SHOP_GREEN, 0.13 * d, [1, 3, 5])
		var tint := SHOP_CREAM if i == 0 else SHOP_RED
		_shop_goods_profile(u, y + h + crown * 0.73, v - 0.012 * d,
				_shop_ring(5, Vector2(r * 0.86, crown * 0.30)), tint)
		if i == 1:
			_shop_goods_profile(u - r * 0.65, y + h + crown * 0.51, v + 0.011 * d,
					_shop_ring(5, Vector2(r * 0.54, crown * 0.19)), SHOP_CREAM)


## Broad shelf runs. Some covers face the street and others are backed into the boards as spines.
func _shop_shelves(goods: String, trade: String, at: Vector3, s: float, d: float, paint: Color,
		ink: Color, side: float, seed: int, high: float) -> void:
	var u := at.x - side * 0.36 * s
	var y := at.y
	var v := at.z
	var dark := paint.darkened(0.36)
	_shop_goods_box(u, 1.73 * s, y, high, v - 0.175 * d, 0.09 * d, dark)
	var rows := 3 if high > 1.65 and goods == "books" else 2
	for row in rows:
		var low := y + 0.23 * s + row * (high - 0.71 * s) / (rows - 1)
		_shop_goods_box(u, 1.68 * s, low, 0.08 * s, v + 0.003 * d, 0.20 * d, paint)
		var items := 4 if trade == "apteka" else 3 if rows == 2 else 2
		for i in items:
			var c := u + (i - (items - 1) * 0.5) * 0.37 * s
			var h := (0.28 + 0.048 * posmod(seed + row * 2 + i, 4)) * s
			var colour: Color = [ink, SHOP_RED, SHOP_GOLD, paint.lightened(0.32)][posmod(i + row + seed, 4)]
			var wid := (0.24 if row == 1 else 0.12 + 0.06 * (i % 2)) * s
			if goods == "books" or trade == "apteka":
				_kquad(c - wid * 0.5, c + wid * 0.5, low + 0.08 * s, low + 0.08 * s + h,
						v - (0.042 + (i % 2) * 0.025) * d, colour)
				if row == 1 and i == 0:
					_kquad(c - wid * 0.28, c + wid * 0.28, low + 0.24 * s, low + 0.275 * s,
							v - (0.019 + (i % 2) * 0.025) * d, SHOP_CREAM.darkened(0.12))
			else:
				var r := 0.052 * s
				for eye: float in [-1.0, 1.0]:
					var mid := c + eye * (r + 0.013 * s)
					_kquad(mid - r, mid + r, low + 0.08 * s, low + 0.08 * s + 2.0 * r, v - 0.048 * d, colour)
				_kquad(c - 0.041 * s, c + 0.041 * s, low + 0.13 * s, low + 0.16 * s, v - 0.025 * d, SHOP_BLACK)
	var b := at.x + side * 0.89 * s
	_shop_goods_box(b, 0.63 * s, y, 0.30 * s, v, 0.25 * d, paint)
	if goods == "books":
		_shop_goods_profile(b, y + 0.30 * s, v - 0.03 * d, PackedVector2Array([
			Vector2(-0.20, 0.0) * s, Vector2(0.14, 0.0) * s, Vector2(0.20, 0.33) * s, Vector2(-0.14, 0.33) * s
		]), ink, 0.14 * d, [1, 2])
	else:
		_shop_goods_box(b, 0.40 * s, y + 0.30 * s, 0.25 * s, v - 0.03 * d, 0.14 * d, ink)


## Paper dials and chunky hands in two sizes. The case and the dial share a visual centre.
func _shop_clock(u: float, y: float, v: float, r: float, d: float, ink: Color, compact := false) -> void:
	var facets := 6 if compact else 8
	var phase := 0.0 if compact else PI / facets
	var c := y + r * cos(PI / facets)
	var returns: Array[int] = [0]
	if not compact:
		returns.append_array([2, 4])
	_shop_goods_profile(u, c, v, _shop_ring(facets, Vector2.ONE * r, Vector2.ZERO, phase),
			ink.darkened(0.26), 0.14 * d, returns)
	_shop_goods_profile(u, c, v + 0.022 * d, _shop_ring(4 if compact else 6, Vector2.ONE * r * 0.75,
			Vector2.ZERO, PI / 8.0 if compact else 0.0), SHOP_CREAM)
	_shop_goods_profile(u, c, v + 0.043 * d, PackedVector2Array([
		Vector2(-0.14, 0.06) * r, Vector2(0.52, 0.06) * r, Vector2(0.52, 0.20) * r,
		Vector2(0.02, 0.20) * r, Vector2(0.02, 0.56) * r, Vector2(-0.14, 0.56) * r
	]), SHOP_BLACK)


## Counter and coffee machine on one side, with two small tables and a pendant across the aisle.
func _shop_cafe(at: Vector3, s: float, d: float, paint: Color, ink: Color, side: float, top: float, reach: float) -> void:
	var a := at.x - side * 0.69 * s
	var v := at.z
	var y := at.y
	_shop_goods_box(a, 1.35 * s, y, 0.69 * s, v - 0.022 * d, 0.27 * d, paint)
	_shop_goods_box(a, 1.43 * s, y + 0.69 * s, 0.10 * s, v + 0.012 * d, 0.30 * d, SHOP_CREAM)
	_shop_goods_box(a + side * 0.13 * s, 0.68 * s, y + 0.79 * s, 0.45 * s, v - 0.034 * d, 0.20 * d, ink.darkened(0.16))
	_kquad(a + (0.13 * side - 0.25) * s, a + (0.13 * side + 0.25) * s, y + 0.90 * s, y + 1.065 * s,
			v - 0.012 * d, SHOP_BLACK)
	_shop_goods_box(a + side * 0.26 * s, 0.13 * s, y + 0.79 * s, 0.14 * s, v - 0.003 * d, 0.08 * d, SHOP_MILK)
	for i in 2:
		var u := at.x + side * (0.40 + 0.63 * i) * s
		var h := (0.46 + i * 0.09) * s
		var f := v - i * 0.065 * d
		_shop_goods_stroke(Vector2(u, y), Vector2(u, y + h + 0.03 * s), 0.09 * s, f - 0.08 * d, paint.darkened(0.35))
		_shop_goods_box(u, 0.49 * s, y + h, 0.085 * s, f, 0.16 * d, paint.lightened(0.16))
	_shop_display_lamp(at.x + side * 0.68 * s, reach - 0.10 * s, top, v - 0.018 * d, 0.43 * s, paint, true)


## Swivel chair, footrest and a big cool mirror rising from the cabinet.
func _shop_salon(at: Vector3, s: float, d: float, paint: Color, ink: Color, side: float) -> void:
	var a := at.x - side * 0.63 * s
	var b := at.x + side * 0.77 * s
	var v := at.z
	var y := at.y
	_shop_goods_box(a, 0.43 * s, y, 0.15 * s, v, 0.25 * d, SHOP_BLACK)
	_shop_goods_box(a, 0.17 * s, y + 0.15 * s, 0.41 * s, v - 0.061 * d, 0.11 * d, ink.darkened(0.35))
	_shop_goods_box(a, 0.72 * s, y + 0.56 * s, 0.21 * s, v + 0.011 * d, 0.27 * d, paint.lightened(0.20))
	_shop_goods_profile(a, y + 0.73 * s, v - 0.108 * d, PackedVector2Array([
		Vector2(-0.28, 0) * s, Vector2(0.29, 0) * s, Vector2(0.30, 0.48) * s, Vector2(0.20, 0.62) * s,
		Vector2(-0.19, 0.62) * s, Vector2(-0.30, 0.48) * s
	]), paint, 0.095 * d, [1, 3, 5])
	_shop_goods_box(a + side * 0.26 * s, 0.25 * s, y + 0.45 * s, 0.075 * s, v + 0.013 * d, 0.18 * d, SHOP_BLACK)
	_shop_goods_box(b, 0.85 * s, y, 0.56 * s, v, 0.27 * d, paint)
	_shop_goods_box(b, 0.64 * s, y + 0.56 * s, 0.97 * s, v - 0.135 * d, 0.08 * d, ink)
	_kquad(b - 0.25 * s, b + 0.25 * s, y + 0.63 * s, y + 1.46 * s, v - 0.112 * d, Color("#9ec6ce"))


## Apples stack against each other in a low crate, with a second crate at a different height.
func _shop_grocery(at: Vector3, s: float, d: float, paint: Color, side: float) -> void:
	var a := at.x - side * 0.64 * s
	var b := at.x + side * 0.79 * s
	var y := at.y
	var v := at.z
	_shop_goods_box(a, 1.27 * s, y, 0.49 * s, v, 0.28 * d, paint)
	_shop_goods_box(b, 0.86 * s, y, 0.28 * s, v, 0.23 * d, paint.lightened(0.12))
	_kquad(a - 0.52 * s, a + 0.52 * s, y + 0.18 * s, y + 0.25 * s, v + 0.023 * d, paint.lightened(0.29))
	_kquad(b - 0.33 * s, b + 0.33 * s, y + 0.12 * s, y + 0.18 * s, v + 0.023 * d, paint.darkened(0.28))
	for row in 3:
		for i in 3 - row:
			var c := a + (i - (2 - row) * 0.5) * 0.33 * s
			_shop_goods_profile(c, y + (0.64 + row * 0.248) * s, v - (0.044 + row * 0.023) * d,
					_shop_ring(6, Vector2(0.182, 0.179) * s, Vector2.ZERO, PI / 6.0),
					SHOP_RED.lightened(row * 0.047), 0.103 * d, [1])
	for i in 2:
		_shop_goods_profile(b + (i - 0.5) * 0.29 * s, y + 0.403 * s, v - (0.035 + i * 0.022) * d,
				_shop_ring(6, Vector2(0.16, 0.147) * s, Vector2.ZERO, PI / 6.0), SHOP_GOLD, 0.10 * d, [1])


## Two tyres, a diamond frame, fork, saddle and bars. The shallow frame has open triangles.
func _shop_bicycle(at: Vector3, s: float, d: float, ink: Color, side: float) -> void:
	var y := at.y
	var u := at.x - side * 0.45 * s
	var v := at.z
	var r := 0.35 * s
	var rear := Vector2(u - side * 0.66 * s, y + r)
	var front := Vector2(u + side * 0.66 * s, y + r)
	var crank := Vector2(u - side * 0.12 * s, y + r * 0.91)
	var seat := Vector2(u - side * 0.29 * s, y + 0.87 * s)
	var head := Vector2(u + side * 0.46 * s, y + 0.90 * s)
	_shop_bike_wheel(rear.x, rear.y, r, v - 0.021 * d, SHOP_BLACK)
	_shop_bike_wheel(front.x, front.y, r, v - 0.021 * d, SHOP_BLACK)
	# The tubes step in depth at the junctions to keep the stays clear of each other.
	_shop_goods_stroke(rear - Vector2(0, 0.033 * s), crank - Vector2(0, 0.033 * s), 0.067 * s, v, ink)
	_shop_goods_stroke(rear, seat, 0.064 * s, v - 0.044 * d, ink)
	_shop_goods_stroke(crank, seat + Vector2(0, 0.033 * s), 0.074 * s, v + 0.021 * d, ink)
	_shop_goods_stroke(seat, head, 0.065 * s, v, ink)
	_shop_goods_stroke(crank, head - Vector2(0.035 * side * s, 0.033 * s), 0.075 * s, v - 0.044 * d, ink)
	_shop_goods_stroke(front, head + Vector2(-0.07 * side * s, 0.18 * s), 0.071 * s, v + 0.043 * d, ink)
	_shop_goods_stroke(Vector2(seat.x - 0.14 * s, seat.y + 0.04 * s),
			Vector2(seat.x + 0.09 * s, seat.y + 0.04 * s), 0.066 * s, v + 0.044 * d, SHOP_BLACK)
	_shop_goods_stroke(head + Vector2(-0.20 * side, 0.18) * s, head + Vector2(0.035 * side, 0.18) * s,
			0.059 * s, v + 0.021 * d, SHOP_BLACK)
	_shop_goods_stroke(crank, crank + Vector2(0.15 * side, -0.12) * s, 0.052 * s, v + 0.043 * d, SHOP_BLACK)


## A camera shop's prints use photo-like colour blocks. An exchange gets price-board rows and a counter.
func _shop_prints(goods: String, at: Vector3, s: float, d: float, paint: Color, ink: Color, side: float) -> void:
	var a := at.x - side * 0.57 * s
	var b := at.x + side * 0.87 * s
	var v := at.z
	var y := at.y
	_shop_goods_box(a, 1.25 * s, y, 0.44 * s, v, 0.27 * d, paint)
	_shop_goods_box(a, 0.93 * s, y + 0.44 * s, 1.12 * s, v - 0.093 * d, 0.1 * d, ink)
	_shop_goods_box(b, 0.63 * s, y, 0.27 * s, v, 0.23 * d, paint)
	_shop_goods_box(b, 0.41 * s, y + 0.27 * s, 0.29 * s, v - 0.045 * d, 0.16 * d, ink)
	_kquad(a - 0.39 * s, a + 0.39 * s, y + 0.51 * s, y + 1.47 * s, v - 0.069 * d, SHOP_BLACK if goods == "poster_blank" else SHOP_BLUE)
	if goods == "poster_blank":
		for i in 4:
			var line := y + (0.65 + i * 0.184) * s
			_kquad(a - 0.29 * s, a - 0.045 * s, line, line + 0.068 * s, v - 0.046 * d, SHOP_CREAM)
			_kquad(a + 0.07 * s, a + 0.30 * s, line, line + 0.068 * s, v - 0.046 * d, SHOP_GOLD)
	else:
		_ktri(a - 0.39 * s, y + 0.51 * s, a + 0.39 * s, y + 0.51 * s, a - 0.075 * s,
				y + 1.24 * s, v - 0.046 * d, SHOP_CREAM)
		_shop_goods_profile(a + 0.21 * s, y + 1.25 * s, v - 0.046 * d, _shop_ring(5, Vector2.ONE * 0.12 * s), SHOP_GOLD)
		_shop_goods_profile(b, y + 0.425 * s, v - 0.023 * d, _shop_ring(6, Vector2.ONE * 0.102 * s), SHOP_BLACK)


## Round washer doors break up the enamel blocks. The second unit is set a step behind.
func _shop_washers(at: Vector3, s: float, d: float, paint: Color, ink: Color, side: float) -> void:
	var y := at.y
	for i in 2:
		var u := at.x + side * (-0.65 + i * 1.10) * s
		var h := (0.96 + i * 0.18) * s
		var v := at.z - i * 0.044 * d
		_shop_goods_box(u, 0.81 * s, y, h, v, 0.27 * d, paint.lerp(SHOP_MILK, 0.67))
		_shop_goods_profile(u, y + h * 0.48, v + 0.021 * d, _shop_ring(8, Vector2.ONE * 0.29 * s), ink)
		_shop_goods_profile(u, y + h * 0.48, v + 0.043 * d, _shop_ring(8, Vector2.ONE * 0.205 * s), SHOP_BLUE.darkened(0.43))
		_kquad(u - 0.27 * s, u - 0.05 * s, y + h - 0.14 * s, y + h - 0.072 * s, v + 0.023 * d, SHOP_BLACK)


## A mannequin is 1.65 m when it fits. The plinth lifts the clothes toward eye level
## in tall bays, and a narrow bay gets one figure with space on both sides.
func _shop_fashion(u: float, y: float, top: float, w: float, back: float, front: float,
		paint: Color, ink: Color, side: float, dress: bool, seed: int) -> void:
	var h := top - y
	var d := minf((front - back) / 0.45, 1.0)
	var v := lerpf(back, front, 0.73)
	var figure := minf(1.65, h * 0.91)
	var plinth := minf(maxf(0.0, h - figure - 0.02), maxf(h * 0.67 - figure, minf(0.12, h * 0.06)))
	var count := 1 if w < 1.50 else 2
	var body := minf(0.64, w * (0.78 if count == 1 else 0.43)) * minf(1.0, figure / 1.65)
	var panel := u + side * w * 0.08
	_kquad(panel - w * 0.29, panel + w * 0.29, y, y + minf(h * 0.76, plinth + figure),
			back + 0.055 * d, paint.lerp(Color("#bb8b69"), 0.56))
	_shop_goods_box(u, w * 0.82, y, plinth, v + 0.010 * d, 0.29 * d, paint.darkened(0.37))
	_kquad(u - w * 0.37, u + w * 0.37, y + plinth * 0.53, y + plinth * 0.69, v + 0.033 * d, SHOP_GOLD)
	for i in count:
		var spot := u if count == 1 else u + (i - 0.5) * w * side * 0.48
		var cloth := Color(SHOP_CLOTHS[posmod(seed / 7 + i * 2, SHOP_CLOTHS.size())])
		_shop_dummy(spot, y + plinth, figure, body, v - (0.016 + i * 0.025) * d,
				cloth, SHOP_CREAM if i == 0 else ink, dress and i == 0, d)
		var lamp_v := lerpf(back, front, 0.50)
		_kquad(spot - 0.105 * body, spot + 0.105 * body, top - 0.085 * body, top, lamp_v, SHOP_BLACK)
		_kquad(spot - 0.08 * body, spot + 0.08 * body, top - 0.078 * body, top - 0.031 * body,
				lamp_v + 0.021 * d, SHOP_AMBER, M_LAMP)


## Dress and coat colours, so that two fashion windows in a street are not the same window.
const SHOP_CLOTHS := ["#a8322f", "#24427a", "#d39a2c", "#2f7355", "#7a3a68", "#d9c7a6", "#3b8a93"]


## The same cut profiles read as wooden props in the window and enamel signs above it.
const SHOP_FISH := [Vector2(-0.40, -0.18), Vector2(-0.23, -0.08), Vector2(-0.05, -0.19),
	Vector2(0.19, -0.21), Vector2(0.40, -0.02), Vector2(0.20, 0.17), Vector2(0.01, 0.21),
	Vector2(-0.23, 0.09), Vector2(-0.40, 0.22)]
const SHOP_HORSE := [Vector2(-0.31, -0.09), Vector2(-0.35, 0.15), Vector2(-0.22, 0.04),
	Vector2(0.08, 0.04), Vector2(0.17, 0.34), Vector2(0.24, 0.26), Vector2(0.38, 0.17),
	Vector2(0.35, 0.07), Vector2(0.24, 0.10), Vector2(0.18, -0.10),
	Vector2(0.26, -0.29), Vector2(0.15, -0.29), Vector2(0.06, -0.14),
	Vector2(-0.15, -0.14), Vector2(-0.24, -0.29), Vector2(-0.35, -0.29)]
const SHOP_GUITAR := [Vector2(-0.18, -0.40), Vector2(0.15, -0.40), Vector2(0.24, -0.27),
	Vector2(0.22, -0.12), Vector2(0.12, -0.02), Vector2(0.15, 0.12), Vector2(0.065, 0.21),
	Vector2(0.07, 0.36), Vector2(-0.06, 0.37), Vector2(-0.06, 0.21),
	Vector2(-0.15, 0.12), Vector2(-0.12, -0.02), Vector2(-0.23, -0.12), Vector2(-0.24, -0.27)]
const SHOP_VIOLIN := [Vector2(-0.13, -0.40), Vector2(0.13, -0.40), Vector2(0.23, -0.30),
	Vector2(0.19, -0.16), Vector2(0.10, -0.08), Vector2(0.17, 0.04), Vector2(0.13, 0.16),
	Vector2(0.049, 0.15), Vector2(0.044, 0.37), Vector2(-0.044, 0.37), Vector2(-0.049, 0.15),
	Vector2(-0.13, 0.16), Vector2(-0.17, 0.04), Vector2(-0.10, -0.08), Vector2(-0.19, -0.16),
	Vector2(-0.23, -0.30)]
const SHOP_HAT := [Vector2(-0.40, -0.12), Vector2(-0.17, -0.19), Vector2(0.17, -0.19),
	Vector2(0.40, -0.12), Vector2(0.38, -0.04), Vector2(0.27, -0.055), Vector2(0.22, 0.15),
	Vector2(0.13, 0.23), Vector2(-0.13, 0.23), Vector2(-0.22, 0.15), Vector2(-0.27, -0.055),
	Vector2(-0.38, -0.04)]


## Rescale a profile without rebuilding its outline at each call site.
static func _shop_profile_size(points: Array, scale: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for point: Vector2 in points:
		out.append(point * scale)
	return out


## A faceted cone with a coloured scoop, shown on top of the ice-cream counter.
func _shop_ice_cone(u: float, y: float, v: float, s: float, d: float, colour: Color) -> void:
	_shop_goods_profile(u, y, v, _shop_profile_size([
		Vector2(-0.04, 0), Vector2(0.04, 0), Vector2(0.18, 0.39), Vector2(-0.18, 0.39)
	], Vector2.ONE * s), SHOP_GOLD, 0.105 * d, [1, 3])
	_shop_goods_profile(u, y + 0.46 * s, v + 0.022 * d,
			_shop_ring(6, Vector2(0.21, 0.18) * s, Vector2.ZERO, PI / 6.0), colour, 0.13 * d, [1, 2])


## Narrow displays keep the menu and the merchandise large. The rear wall carries price
## boards, the tall spit, or a rail of hanging goods according to the trade.
func _shop_new_display(goods: String, at: Vector3, s: float, d: float, paint: Color,
		ink: Color, side: float, w: float, h: float, reach: float, back: float) -> void:
	var u := at.x
	var y := at.y
	var v := at.z
	var span := minf(w * 0.83, 2.62)
	var counter := minf(h * 0.44, 0.88)
	var rear := back + 0.041 * d
	var tall := h > 2.2
	var menu := goods in ["ice_cream", "fish", "chocolate", "dining", "toys"]
	if tall and menu:
		_shop_price_board(u - side * span * 0.15, reach, rear, span * 0.72, minf(h * 0.19, 0.55), back, paint, ink)
	match goods:
		"ice_cream":
			_shop_goods_box(u, span, y, counter, v, 0.25 * d, paint)
			_shop_goods_box(u, span, y + counter, 0.08 * s, v - 0.025 * d, 0.24 * d, SHOP_MILK)
			for i in 3:
				_shop_ice_cone(u + (i - 1) * span * 0.29, y + counter + 0.08 * s,
						v - (0.055 + i * 0.022) * d, s * 1.33, d, [Color("#e18c9b"), SHOP_CREAM, Color("#9db47f")][i])
		"fish":
			_shop_goods_box(u, span, y, counter * 0.84, v, 0.26 * d, paint)
			_shop_goods_box(u, span, y + counter * 0.84, 0.14 * s, v - 0.025 * d, 0.24 * d, Color("#c7dfe5"))
			for i in 2:
				var c := u + (i - 0.5) * span * 0.48
				var low := y + counter * 0.84 + (0.19 + i * 0.09) * s
				_shop_goods_profile(c, low, v - (0.055 + i * 0.036) * d,
						_shop_profile_size(SHOP_FISH, Vector2(span * 0.44, s * 0.88)), Color("#b2c6cd"), 0.15 * d, [4, 6])
				_shop_goods_profile(c + span * 0.095, low + 0.028 * s, v - (0.033 + i * 0.036) * d,
						_shop_ring(4, Vector2.ONE * 0.048 * s), SHOP_BLACK)
		"tea":
			var top := reach if tall else y + minf(h * 0.77, 1.40)
			_shop_goods_box(u, span, y, top - y, v - 0.18 * d, 0.10 * d, paint.darkened(0.42))
			var rows := 3 if top - y > 2.15 else 2
			for r in rows:
				var low := y + (top - y) * (0.15 + r * 0.63 / (rows - 1))
				_shop_goods_box(u, span, low, 0.08 * s, v, 0.21 * d, paint)
				for i in 3:
					var c := u + (i - 1) * span * 0.29
					var tin := (0.21 + i * 0.04) * minf(1.0, h / 2.2)
					var half := span * (0.09 + i * 0.012)
					_kquad(c - half, c + half, low + 0.08 * s, low + 0.08 * s + tin,
							v - (0.049 + i * 0.022) * d, [SHOP_GREEN.lightened(0.16), SHOP_RED, SHOP_GOLD][i])
					_kquad(c - half * 0.78, c + half * 0.78, low + 0.08 * s + tin * 0.43,
							low + 0.08 * s + tin * 0.62, v - (0.027 + i * 0.022) * d, SHOP_CREAM)
		"chocolate":
			_shop_goods_box(u, span, y, counter * 0.77, v, 0.26 * d, paint)
			for r in 3:
				var low := y + counter * 0.77 + r * 0.19 * s
				_shop_goods_box(u - side * span * 0.19, span * (0.48 - r * 0.11), low, 0.19 * s,
						v - (0.024 + r * 0.036) * d, 0.16 * d, [SHOP_RED.darkened(0.24), SHOP_CREAM, SHOP_GOLD][r])
			var tray := u + side * span * 0.29
			_shop_goods_box(tray, span * 0.35, y + counter * 0.77, 0.13 * s, v - 0.023 * d, 0.17 * d, SHOP_CREAM)
			for i in 3:
				var c := tray + (i - 1) * span * 0.10
				_kquad(c - span * 0.037, c + span * 0.037, y + counter * 0.77 + 0.07 * s,
						y + counter * 0.77 + (0.20 + i * 0.017) * s, v - 0.074 * d, Color("#57362b"))
		"dining":
			var count := 1 if w < 1.5 else 2
			for i in count:
				var c := u if count == 1 else u + (i - 0.5) * span * 0.68
				var low := y + counter - i * 0.06
				var front := v - i * 0.046 * d
				var half := span * (0.34 if count == 1 else 0.21)
				for x: float in [-0.67, 0.67]:
					_kquad(c + half * x - 0.04 * s, c + half * x + 0.04 * s, y, low, front - 0.08 * d, SHOP_IRON)
				_shop_goods_box(c, half * 2.0, low, 0.15 * s, front, 0.23 * d, SHOP_CREAM)
				_kquad(c - half * 0.74, c + half * 0.74, low + 0.045 * s, low + 0.079 * s, front + 0.021 * d, paint)
				for place: float in [-0.64, 0.64]:
					_shop_goods_profile(c + place * half, low + 0.163 * s, front - 0.038 * d,
							_shop_ring(4, Vector2(half * 0.24, 0.035 * s)), SHOP_BLUE.lightened(0.35))
				_shop_goods_box(c, 0.095 * s, low + 0.15 * s, 0.20 * s, front - 0.076 * d, 0.07 * d, SHOP_GOLD)
				_ktri(c - 0.047 * s, low + 0.35 * s, c + 0.049 * s, low + 0.35 * s,
						c + 0.009 * s, low + 0.49 * s, front - 0.054 * d, SHOP_AMBER, M_LAMP)
		"spit":
			var low := y + counter * 0.68
			var high := maxf(reach, y + h * 0.76) if not tall else reach
			var half := span * 0.21
			var spit := u - side * span * 0.15
			_shop_goods_box(u, span, y, low - y, v, 0.24 * d, paint)
			_shop_goods_box(spit, half * 2.7, low, high - low, v - 0.19 * d, 0.085 * d, SHOP_IRON)
			_kquad(spit - half * 0.13, spit + half * 0.13, low, high, v - 0.077 * d, SHOP_MILK)
			var meat := high - low
			_shop_goods_profile(spit, low, v - 0.037 * d, PackedVector2Array([
				Vector2(-half * 0.39, meat * 0.12), Vector2(half * 0.39, meat * 0.12),
				Vector2(half * 0.87, meat * 0.54), Vector2(half, meat * 0.82),
				Vector2(0, meat * 0.92), Vector2(-half, meat * 0.81), Vector2(-half * 0.82, meat * 0.48)
			]), Color("#9a542d"), 0.12 * d, [1, 3, 5])
			for i in 3:
				var cut := low + meat * (0.30 + 0.17 * i)
				_kquad(spit - half * (0.53 + 0.13 * i), spit + half * (0.49 + 0.13 * i),
						cut, cut + meat * 0.055, v - 0.014 * d, SHOP_GOLD.darkened(0.22))
		"toys":
			_shop_goods_box(u, span, y, counter * 0.65, v, 0.26 * d, paint)
			var low := y + counter * 0.65
			_shop_goods_profile(u - side * span * 0.22, low + 0.29 * s, v - 0.031 * d,
					_shop_profile_size(SHOP_HORSE, Vector2(span * 0.66, s)), PAL_TIMBER, 0.15 * d, [4, 9, 12])
			var blocks := u + side * span * 0.30
			_shop_goods_box(blocks, span * 0.22, low, 0.24 * s, v - 0.021 * d, 0.15 * d, SHOP_BLUE)
			_shop_goods_box(blocks - side * span * 0.033, span * 0.17, low + 0.24 * s, 0.20 * s,
					v - 0.053 * d, 0.11 * d, SHOP_RED)
			_shop_goods_profile(u + side * span * 0.074, low + 0.17 * s, v - 0.008 * d,
					_shop_ring(6, Vector2.ONE * 0.19 * s, Vector2.ZERO, PI / 6.0), SHOP_GOLD, 0.10 * d, [1, 3])
		"instruments":
			var upper := reach if tall else y + h * 0.72
			var body := minf(w * 0.79, 1.23)
			var guitar := u - side * span * 0.23
			var violin := u + side * span * 0.23
			var rail := v - 0.102 * d
			_shop_goods_box(u, span, upper - 0.09, 0.09, rail, rail - back, paint.darkened(0.30))
			for i in 2:
				var c := guitar if i == 0 else violin
				var scale := Vector2(body, minf(1.54, (upper - y) * 0.91)) * (1.0 if i == 0 else 0.68)
				var centre := upper - 0.37 * scale.y
				var front := v - (0.03 + i * 0.044) * d
				_shop_goods_box(c, scale.x * 0.11, upper - 0.063, 0.045, front - 0.021 * d,
						front - rail, PAL_TIMBER.darkened(0.20))
				var outline := SHOP_GUITAR if i == 0 else SHOP_VIOLIN
				_shop_goods_profile(c, centre, front, _shop_profile_size(outline, scale),
						SHOP_GOLD.darkened(i * 0.22), 0.125 * d, [0, 1, 8])
				if i == 0:
					_shop_goods_profile(c, centre - 0.16 * scale.y, front + 0.022 * d,
							_shop_ring(5, Vector2.ONE * scale.x * 0.077), SHOP_BLACK)
				else:
					for slit: float in [-0.11, 0.11]:
						_shop_goods_stroke(Vector2(c + slit * scale.x, centre - 0.08 * scale.y),
								Vector2(c + slit * scale.x, centre - 0.24 * scale.y), scale.x * 0.049, front + 0.022 * d, SHOP_BLACK)
			var drum_h := minf(0.47, h * 0.30)
			var drum := span * 0.38
			_shop_goods_box(violin, drum, y, drum_h, v - 0.022 * d, 0.24 * d, SHOP_RED.darkened(0.28))
			_kquad(violin - drum * 0.52, violin + drum * 0.52, y + drum_h * 0.78,
					y + drum_h, v, SHOP_CREAM)
			for x: float in [-0.28, 0.28]:
				_kquad(violin + drum * (x - 0.03), violin + drum * (x + 0.03), y + drum_h * 0.11,
						y + drum_h * 0.78, v, SHOP_GOLD)
		"hats":
			var upper := reach if tall else y + h * 0.76
			var low := upper - minf(h * 0.53, 1.13)
			_shop_goods_box(u, span, y, low - y, v, 0.25 * d, paint)
			for i in 2:
				var c := u + (i - 0.5) * span * side * 0.48
				var scale := Vector2(span * 0.57, minf(h * 0.40, 0.92))
				var brim := upper - 0.23 * scale.y - i * minf(0.36, h * 0.21)
				var front := v - (0.024 + i * 0.02) * d
				_kquad(c - 0.039, c + 0.039, low, brim, front - 0.065 * d, SHOP_IRON)
				_shop_goods_profile(c, brim, front, _shop_profile_size(SHOP_HAT, scale),
						ink.darkened(0.37) if i == 0 else Color("#9a674d"), 0.13 * d, [1, 5, 7, 9])
				_kquad(c - 0.26 * scale.x, c + 0.26 * scale.x, brim - 0.071 * scale.y, brim - 0.011 * scale.y,
						front + 0.022 * d, paint.lightened(0.23))
		"sausages":
			var upper := reach if tall else y + h * 0.78
			_shop_goods_box(u, span, y, counter * 0.58, v, 0.26 * d, paint)
			_shop_goods_box(u, span * 0.92, upper - 0.079, 0.079, v - 0.062 * d, v - rear - 0.046 * d, PAL_TIMBER)
			for i in 3:
				var c := u + (i - 1) * span * 0.28
				var drop := minf(h * 0.40, 0.64 + i * 0.13)
				var half := span * 0.081
				var front := v - (0.012 + i * 0.024) * d
				_shop_goods_profile(c, upper - 0.066, front, PackedVector2Array([
					Vector2(-half, 0), Vector2(-half * 0.7, -drop * 0.66), Vector2(0.08 * half, -drop),
					Vector2(0.92 * half, -drop * 0.77), Vector2(half, -drop * 0.32), Vector2(0.58 * half, 0)
				]), SHOP_RED.darkened(i * 0.14), 0.115 * d, [1, 2, 3])


## Choose lettering against the actual painted face. Keep the supplied ink whenever it
## meets 4.5:1, and keep a warm light tone where the background allows it.
static func _shop_luminance(colour: Color) -> float:
	var linear := colour.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b


static func _shop_contrast(a: float, b: float) -> float:
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


static func _shop_sign_ink(paint: Color, ink: Color) -> Color:
	var face := _shop_luminance(paint)
	if _shop_contrast(face, _shop_luminance(ink)) >= 4.5:
		return ink
	var opposite := SHOP_CREAM if face < 0.179 else SHOP_BLACK
	if _shop_contrast(face, _shop_luminance(opposite)) >= 4.5:
		return opposite
	return Color.WHITE if face < 0.179 else Color.BLACK


## Wall letters follow the ink's hue toward a darker shade or lighter tint.
static func _shop_wall_ink(behind: Color, ink: Color) -> Color:
	var level := _shop_luminance(behind)
	if _shop_contrast(level, _shop_luminance(ink)) >= 3.0:
		return ink
	var best := Color.BLACK
	var change := INF
	for end: Color in [Color.BLACK, Color.WHITE]:
		if _shop_contrast(level, _shop_luminance(end)) < 3.0:
			continue
		var low := 0.0
		var high := 1.0
		for step in 12:
			var t := (low + high) * 0.5
			if _shop_contrast(level, _shop_luminance(ink.lerp(end, t))) >= 3.0:
				high = t
			else:
				low = t
		var candidate := ink.lerp(end, high)
		var distance := absf(_shop_luminance(candidate) - _shop_luminance(ink))
		if distance < change:
			change = distance
			best = candidate
	return best


## Keep the separators and substitute a visible glyph for unexpected characters.
static func _shop_sign_words(word: String) -> PackedStringArray:
	var label := ""
	for ch: String in word.to_upper().replace("\t", " ").replace("\n", " ").replace("\r", " "):
		var glyph: String = SHOP_ALIASES.get(ch, ch)
		label += glyph if glyph == " " or _shop_glyphs.has(glyph) else "?"
	return label.split(" ", false)


## The x metric is in font cells and y is the number of face quads.
static func _shop_label_size(label: String) -> Vector2i:
	var size := Vector2i(-PixelFont.GAP, 0)
	for ch: String in label:
		if ch == " ":
			size.x += PixelFont.SPACE + PixelFont.GAP
		else:
			var glyph: Dictionary = _shop_glyphs[ch]
			size.x += int(glyph.width) + PixelFont.GAP
			size.y += glyph.runs.size()
	return size


## First and last row that a label's strokes reach, measured down from the accent row.
static func _shop_label_rows(label: String) -> Vector2:
	var rows := Vector2(PixelFont.BODY, PixelFont.BODY + 7)
	for ch: String in label:
		if ch != " ":
			for run: PackedVector2Array in _shop_glyphs[ch].runs:
				for p: Vector2 in run:
					rows = Vector2(minf(rows.x, p.y), maxf(rows.y, p.y))
	return rows


## Letters may be a third wider than tall, since a wall is seen at an angle from the car,
## or up to 1.45 times taller where a long name has a narrow board.
static func _shop_cell(wide: float, tall: float) -> Vector2:
	return Vector2(minf(wide, tall * 1.33), minf(tall, wide * 1.45))


## The longest run of whole words within `runs` quads and `cells` of width; the first word when even that is too long.
static func _shop_label(word: String, runs: int, cells: int) -> String:
	var words := _shop_sign_words(word)
	for end in range(words.size(), 1, -1):
		var size := _shop_label_size(" ".join(words.slice(0, end)))
		if size.y <= runs and size.x <= cells and not _shop_separator(words[end - 1]):
			return " ".join(words.slice(0, end))
	return words[0] if not words.is_empty() else ""


## A centred dot or dash belongs with its neighbours. On two lines it can end
## either line, but it cannot be the final word of an abbreviated shop name.
static func _shop_separator(word: String) -> bool:
	return word in ["·", "-", "—"]


## Fit in this order: a single line, two lines where the sign is tall enough,
## then a whole-word prefix. Preserve a lone word on even the smallest boards.
static func _shop_sign_layout(words: PackedStringArray, w: float, h: float, tall: bool, max_runs: int) -> PackedStringArray:
	var min_height := minf(0.20, h * 0.70)
	for end in range(words.size(), 0, -1):
		if end < words.size() and _shop_separator(words[end - 1]):
			continue
		var label := " ".join(words.slice(0, end))
		var size := _shop_label_size(label)
		if size.y > max_runs:
			continue
		if size.x * min_height / 7.0 <= w:
			return PackedStringArray([label])
		if tall and end > 1:
			var best := PackedStringArray()
			var width := INF
			for i in range(1, end):
				var first := " ".join(words.slice(0, i))
				var second := " ".join(words.slice(i, end))
				var span := maxi(_shop_label_size(first).x, _shop_label_size(second).x)
				var score := span + (4 if _shop_separator(words[i]) else 0)
				if span * 0.20 / 7.0 <= w and score < width:
					best = PackedStringArray([first, second])
					width = score
			if not best.is_empty():
				return best
	if not words.is_empty() and _shop_label_size(words[0]).y <= max_runs:
		return PackedStringArray([words[0]])
	return PackedStringArray()


## Rake the neon and put a dark metal return under the main stroke of each raised letter.
func _shop_draw_label(label: String, mid: float, top: float, cell: Vector2, pitch: float,
		ink: Color, mode: float, raised: bool) -> void:
	var left := mid - _shop_label_size(label).x * cell.x * 0.5
	var keep := _mode
	var normal := Vector3(_b.x, 0.0, _b.y)
	for ch: String in label:
		if ch == " ":
			left += (PixelFont.SPACE + PixelFont.GAP) * cell.x
			continue
		var glyph: Dictionary = _shop_glyphs[ch]
		var underside := Vector3.ZERO
		var best := 0.0
		for run: PackedVector2Array in glyph.runs:
			var quad := PackedVector3Array()
			for p: Vector2 in run:
				var x := left + p.x * cell.x
				quad.append(_shop_point(x, top - p.y * cell.y + pitch * (x - mid), _face + 0.06))
			_mode = mode
			_quad(quad[0], quad[1], quad[2], quad[3], normal, ink)
			if raised:
				for i in run.size():
					var p := run[i]
					var q := run[(i + 1) % run.size()]
					var span := p.x - q.x
					# Lower horizontal edges make the metal visible from pavement height.
					var score := span * p.y
					if is_equal_approx(p.y, q.y) and score > best:
						best = score
						underside = Vector3(q.x, p.y, p.x)
		if best > 0.0:
			var l := left + underside.x * cell.x
			var r := left + underside.z * cell.x
			var y0 := top - underside.y * cell.y + pitch * (l - mid)
			var y1 := y0 + pitch * (r - l)
			var down := Vector3(_a.x * pitch, -1, _a.y * pitch).normalized()
			_mode = M_STONE
			_quad(_shop_point(l, y0, _face + 0.02), _shop_point(r, y1, _face + 0.02),
					_shop_point(r, y1, _face + 0.06), _shop_point(l, y0, _face + 0.06),
					down, ink.lerp(SHOP_BLACK, 0.80))
		left += (int(glyph.width) + PixelFont.GAP) * cell.x
	_mode = keep


## A backed sign has an exposed underside. Its rear is hidden by its mounting surface.
func _shop_sign_shell(u0: float, u1: float, y0: float, y1: float, base: float, depth: float, colour: Color) -> void:
	var keep := _mode
	_shop_goods_box((u0 + u1) * 0.5, u1 - u0, y0, y1 - y0, base + depth, depth, colour)
	_mode = M_STONE
	_quad(_shop_point(u0, y0, base), _shop_point(u1, y0, base),
			_shop_point(u1, y0, base + depth), _shop_point(u0, y0, base + depth), Vector3.DOWN, colour.darkened(0.24))
	_mode = keep


## Six sign constructions share the facade font and the same lettering fit, including its
## Polish accent rows. Box and tube lettering can glow while the large painted surfaces stay matte.
func kit_shop_sign(u0: float, u1: float, y0: float, y1: float, word: String, style: String,
		paint: Color, ink: Color, open: bool, behind: Color = Color(0, 0, 0, 0)) -> void:
	var w := u1 - u0
	var h := y1 - y0
	if w < 0.12 or h < 0.12:
		return
	var base := _face
	var mid := (u0 + u1) * 0.5
	var face := paint
	var draw_ink := ink
	var m := M_STONE
	var pitch := 0.0
	var margin := minf(0.14, w * 0.1)
	var clear_h := h * 0.88
	var raised := style in ["letters", "neon"]
	match style:
		"letters":
			pass
		"box":
			_shop_sign_shell(u0, u1, y0, y1, base, 0.18, paint)
			kit_face(base + 0.18)
			m = M_LAMP if open else M_STONE
		"band":
			_shop_sign_shell(u0, u1, y0, y1, base, 0.055, paint)
			_kquad(u0, u1, y0, y0 + minf(0.06, h * 0.14), base + 0.078, paint.darkened(0.42))
			kit_face(base + 0.055)
		"neon":
			# Raked lettering and a thin dark carrier at its baseline.
			pitch = minf(0.048, h * 0.18 / w)
			clear_h = h * 0.86
			_shop_sign_shell(u0 + margin, u1 - margin, y0 + h * 0.018, y0 + h * 0.098, base, 0.055, paint.darkened(0.38))
			kit_face(base + 0.055)
			m = M_LAMP if open else M_STONE
		"glass":
			face = SHOP_BLACK.lerp(paint, 0.22)
			draw_ink = SHOP_CREAM if _shop_luminance(ink) > 0.80 else SHOP_GOLD
			_shop_sign_shell(u0, u1, y0, y1, base, 0.065, face)
			_kquad(u0 + margin, u1 - margin, y1 - h * 0.13, y1 - h * 0.07, base + 0.088, face.lightened(0.18))
			kit_face(base + 0.065)
		_: # painted timber with an outer bead
			var rim := minf(0.075, minf(h * 0.12, w * 0.13))
			_shop_sign_shell(u0, u1, y0, y1, base, 0.055, paint.darkened(0.37))
			_kquad(u0 + rim, u1 - rim, y0 + rim, y1 - rim, base + 0.079, paint)
			kit_face(base + 0.079)
			clear_h = h - 2.0 * rim
	var fit_w := w - 2.0 * margin
	var words := _shop_sign_words(word)
	var text_rows := _shop_sign_layout(words, fit_w, clear_h, h > 0.70,
			110 if w > 5.0 else 100)
	if not text_rows.is_empty():
		var width := 1
		for label: String in text_rows:
			width = maxi(width, _shop_label_size(label).x)
		# Accent and tail rows count only where a word has them, so plain names fill the board.
		var first := _shop_label_rows(text_rows[0])
		var last := _shop_label_rows(text_rows[-1])
		var drop := (text_rows.size() - 1) * PixelFont.LINE
		var rows := drop + last.y - first.x
		if text_rows.size() == 2:
			pitch = 0.0
		var cell := _shop_cell(fit_w / width, (clear_h - absf(pitch) * fit_w) / (rows + 0.8))
		var top := (y0 + y1 + rows * cell.y) * 0.5 + first.x * cell.y
		var lettering := _shop_sign_ink(face, draw_ink)
		if raised:
			lettering = _shop_wall_ink(behind, ink) if behind.a > 0.0 else ink
		elif m == M_LAMP and _shop_luminance(lettering) < 0.10:
			var enamel := Color("#8d1a30")
			if _shop_contrast(_shop_luminance(face), _shop_luminance(enamel)) >= 4.5:
				lettering = enamel
		if m == M_STONE and open and _shop_luminance(lettering) > 0.25:
			m = M_LAMP  # a small lamp over the sign: only pale letters light up
		for i in text_rows.size():
			_shop_draw_label(text_rows[i], mid, top - i * PixelFont.LINE * cell.y,
					cell, pitch, lettering, m, raised)
	kit_face(base)


## Cap a shape in the v/y plane on both sides of the same sheet. Selected returns give
## it thickness where the edge shows, with a flat normal for each iron or enamel facet.
func _shop_blade_shape(u: float, at: Vector2, outline: PackedVector2Array, colour: Color,
		rims: Array[int] = [], half := 0.048, mode := M_STONE) -> void:
	var flipped := Geometry2D.is_polygon_clockwise(outline)
	var ring := kit_ccw(outline)
	var indices := Geometry2D.triangulate_polygon(ring)
	var keep := _mode
	_mode = M_LAMP if _blade_lit and mode == M_STONE else mode
	var along := Vector3(_a.x, 0.0, _a.y)
	var uv := Vector2(-1.0, -1.0)
	var front := PackedVector3Array()
	for p in ring:
		front.append(_shop_point(u + half, at.y + p.y, at.x + p.x))
	var shift := along * (2.0 * half)
	for i in range(0, indices.size(), 3):
		var a := front[indices[i]]
		var b := front[indices[i + 1]]
		var c := front[indices[i + 2]]
		_tri(a, b, c, along, colour, uv, uv, uv, -1.0, false)
		_tri(a - shift, b - shift, c - shift, -along, colour, uv, uv, uv, -1.0, false)
	_mode = M_STONE
	for edge in rims:
		var i := posmod(ring.size() - 2 - edge, ring.size()) if flipped else edge
		var a := front[i]
		var b := front[(i + 1) % ring.size()]
		var n := along.cross(b - a).normalized()
		_quad(a, b, b - shift, a - shift, n, colour.darkened(0.24))
	_mode = keep


## An open ring leaves a real opening through the sheet. Only the
## outer contours with a strong view from above or below get a return.
func _shop_blade_ring(u: float, at: Vector2, outer: PackedVector2Array, inner: PackedVector2Array,
		colour: Color, rims: Array[int], half := 0.048, mode := M_STONE) -> void:
	var keep := _mode
	_mode = M_LAMP if _blade_lit and mode == M_STONE else mode
	var along := Vector3(_a.x, 0.0, _a.y)
	for sign_y: float in [-1.0, 1.0]:
		var face := u + half * sign_y
		for i in outer.size():
			var j := (i + 1) % outer.size()
			var a := at + outer[i]
			var b := at + outer[j]
			var c := at + inner[j]
			var e := at + inner[i]
			_quad(_shop_point(face, a.y, a.x), _shop_point(face, b.y, b.x),
					_shop_point(face, c.y, c.x), _shop_point(face, e.y, e.x), along * sign_y, colour)
	_mode = M_STONE
	for i in rims:
		var a := at + outer[i]
		var b := at + outer[(i + 1) % outer.size()]
		var p := _shop_point(u + half, a.y, a.x)
		var q := _shop_point(u + half, b.y, b.x)
		var shift := along * (2.0 * half)
		_quad(p, q, q - shift, p - shift, along.cross(q - p).normalized(), colour.darkened(0.22))
	_mode = keep


## A mounting arm stops at the eye on the sign. Some older metal signs have a recurved knee
## under that arm, which is cut from the same plate and stays clear of the shop wall.
func _shop_blade_arm(u: float, v: float, y: float, curl: bool) -> void:
	var pts := PackedVector2Array([
		Vector2(0, 0.11), Vector2(v + 0.04, 0.11), Vector2(v + 0.04, -0.04),
		Vector2(v - 0.04, -0.04), Vector2(v - 0.04, 0.03)
	])
	if curl:
		pts.append_array(PackedVector2Array([
			Vector2(0.12, 0.03), Vector2(0.18, -0.10), Vector2(0.23, -0.07),
			Vector2(0.30, -0.07), Vector2(0.25, -0.16), Vector2(0.14, -0.17),
			Vector2(0.075, -0.105), Vector2(0.075, -0.16), Vector2(0, -0.16)
		]))
	else:
		pts.append(Vector2(0, 0.03))
	_shop_blade_shape(u, Vector2(0.0, y), pts, SHOP_IRON, [0, 4], 0.027)


## Stack the same high-contrast glyphs upright on two opposed faces of a narrow board.
func _shop_blade_board(u: float, y: float, word: String, paint: Color, ink: Color, open: bool) -> void:
	var stack := ""
	var words := _shop_sign_words(word)
	if not words.is_empty():
		for ch: String in words[0]:
			if _shop_label_size(stack + ch).y > 16:
				break
			stack += ch
	var steps := maxi(stack.length(), 1)
	var h := clampf(steps * 0.36 + 0.23, 0.62, 2.2)
	var v := 0.64
	var half_h := h * 0.5
	_shop_blade_arm(u, v, y + half_h - 0.02, false)
	_shop_blade_light(u, v, y + half_h - 0.02)
	_shop_blade_shape(u, Vector2(v, y), PackedVector2Array([
		Vector2(-0.25, -half_h), Vector2(0.25, -half_h), Vector2(0.25, half_h), Vector2(-0.25, half_h)
	]), paint, [0, 1, 2, 3])
	var origin := _o
	var along := _a
	var out := _b
	var face := _face
	_o += _a * u
	for direction: float in [1.0, -1.0]:
		_a = out * direction
		_b = -along * direction
		kit_face(0.012)
		var colour := _shop_sign_ink(paint, ink)
		var word_mode := M_LAMP if open else M_STONE
		for i in stack.length():
			var low := y + half_h - 0.37 - i * 0.36
			var cell := 0.26 / 7.0
			_shop_draw_label(stack[i], v * direction, low + cell * 9.0,
					Vector2.ONE * cell, 0.0, colour, word_mode, false)
	_o = origin
	_a = along
	_b = out
	kit_face(face)


## A warm bracket lamp, visible from along the street in either direction.
## Its bottom sits on the iron arm and the lens ends inside the sign's projection.
func _shop_blade_light(u: float, v: float, y: float) -> void:
	_shop_blade_shape(u, Vector2(v, y), PackedVector2Array([
		Vector2(-0.173, 0.076), Vector2(0.038, 0.076), Vector2(0.025, 0.194), Vector2(-0.151, 0.194)
	]), SHOP_AMBER, [], 0.049, M_LAMP)


## The new trade emblems share the old signs' ironwork and two coloured enamel faces.
func _shop_new_blade(u: float, at: Vector2, kind: String) -> Vector2:
	match kind:
		"fish":
			_shop_blade_shape(u, at, PackedVector2Array(SHOP_FISH), SHOP_BLUE.lightened(0.36), [2, 4, 6, 8])
			_shop_blade_shape(u, at + Vector2(0.22, 0.04), _shop_ring(4, Vector2.ONE * 0.065), SHOP_BLACK, [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.17, -0.022), Vector2(0.04, -0.115), Vector2(0.13, -0.083), Vector2(0.05, 0.012)
			]), SHOP_MILK, [], 0.069)
			return Vector2(0.035, 0.20)
		"teapot":
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.40, 0.16), Vector2(-0.21, 0.08), Vector2(-0.12, 0.20), Vector2(0.17, 0.20),
				Vector2(0.29, 0.01), Vector2(0.25, -0.19), Vector2(0.13, -0.29), Vector2(-0.15, -0.29),
				Vector2(-0.27, -0.17), Vector2(-0.30, -0.005)
			]), SHOP_GREEN.lightened(0.19), [2, 5, 7])
			_shop_blade_ring(u, at + Vector2(0.22, 0.025), _shop_ring(5, Vector2(0.193, 0.18)),
					_shop_ring(5, Vector2(0.112, 0.102)), SHOP_GOLD, [], 0.025)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.16, 0.20), Vector2(0.22, 0.20), Vector2(0.14, 0.28), Vector2(0.065, 0.28),
				Vector2(0.06, 0.35), Vector2(-0.05, 0.35), Vector2(-0.05, 0.28), Vector2(-0.08, 0.28)
			]), SHOP_CREAM, [], 0.069)
			return Vector2(0.0, 0.34)
		"sweet":
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.41, -0.24), Vector2(-0.18, -0.10), Vector2(-0.06, -0.25), Vector2(0.17, -0.21),
				Vector2(0.23, -0.10), Vector2(0.41, -0.17), Vector2(0.39, 0.23), Vector2(0.19, 0.12),
				Vector2(0.07, 0.23), Vector2(-0.14, 0.22), Vector2(-0.25, 0.11), Vector2(-0.41, 0.20)
			]), SHOP_RED.lightened(0.12), [0, 3, 5, 7, 10])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.059, -0.17), Vector2(0.057, -0.17), Vector2(0.12, 0.16), Vector2(0.004, 0.16)
			]), SHOP_GOLD, [], 0.069)
			return Vector2(-0.03, 0.22)
		"cutlery":
			_shop_blade_shape(u, at, _shop_ring(8, Vector2.ONE * 0.388, Vector2.ZERO, PI / 8.0),
					Color("#65333b"), [1, 3])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.16, -0.26), Vector2(-0.077, -0.26), Vector2(-0.077, 0.01), Vector2(-0.014, 0.065),
				Vector2(-0.014, 0.24), Vector2(-0.065, 0.24), Vector2(-0.065, 0.13), Vector2(-0.092, 0.13),
				Vector2(-0.092, 0.24), Vector2(-0.146, 0.24), Vector2(-0.146, 0.13), Vector2(-0.17, 0.13),
				Vector2(-0.17, 0.24), Vector2(-0.22, 0.24), Vector2(-0.22, 0.065), Vector2(-0.16, 0.01)
			]), SHOP_CREAM, [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(0.09, -0.26), Vector2(0.17, -0.26), Vector2(0.17, 0.255), Vector2(0.075, 0.18),
				Vector2(0.036, -0.026), Vector2(0.09, -0.027)
			]), SHOP_CREAM, [], 0.069)
			return Vector2(-0.13, 0.35)
		"kebab":
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.40, -0.04), Vector2(-0.34, -0.20), Vector2(-0.14, -0.30), Vector2(0.19, -0.30),
				Vector2(0.39, -0.19), Vector2(0.41, -0.02), Vector2(0.28, 0.19), Vector2(0.08, 0.28),
				Vector2(-0.18, 0.29), Vector2(-0.35, 0.17)
			]), Color("#d68a43"), [1, 3, 5, 8])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.37, -0.079), Vector2(-0.22, -0.12), Vector2(0.02, -0.16), Vector2(0.30, -0.093),
				Vector2(0.37, -0.028), Vector2(0.28, 0.08), Vector2(-0.07, 0.01), Vector2(-0.31, 0.09)
			]), Color("#753d2d"), [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.37, -0.079), Vector2(-0.22, -0.12), Vector2(0.02, -0.16), Vector2(0.30, -0.093),
				Vector2(0.25, -0.183), Vector2(0.04, -0.224), Vector2(-0.18, -0.174)
			]), SHOP_GREEN.lightened(0.28), [], 0.069)
			return Vector2(-0.16, 0.28)
		"rocking_horse":
			_shop_blade_shape(u, at, PackedVector2Array(SHOP_HORSE), Color("#b86c3f"), [3, 6, 10, 14])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.41, -0.20), Vector2(-0.28, -0.28), Vector2(0.08, -0.31), Vector2(0.40, -0.23),
				Vector2(0.31, -0.34), Vector2(0.08, -0.40), Vector2(-0.27, -0.37)
			]), SHOP_BLUE, [4], 0.069)
			return Vector2(0.17, 0.29)
		"guitar":
			_shop_blade_shape(u, at, PackedVector2Array(SHOP_GUITAR), SHOP_GOLD, [0, 1, 4, 7, 10, 13])
			_shop_blade_shape(u, at + Vector2(0, -0.16), _shop_ring(6, Vector2.ONE * 0.075), SHOP_BLACK, [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.034, -0.085), Vector2(0.033, -0.085), Vector2(0.033, 0.31), Vector2(-0.034, 0.31)
			]), PAL_TIMBER.darkened(0.30), [], 0.069)
			return Vector2(0, 0.36)
		"bowler":
			_shop_blade_shape(u, at, PackedVector2Array(SHOP_HAT), Color("#595060"), [1, 3, 5, 7, 9])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.25, -0.07), Vector2(0.25, -0.07), Vector2(0.228, 0.021), Vector2(-0.228, 0.021)
			]), SHOP_GOLD, [], 0.069)
			return Vector2(-0.09, 0.22)
		"pig":
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.38, -0.035), Vector2(-0.27, -0.13), Vector2(-0.24, -0.27), Vector2(-0.15, -0.27),
				Vector2(-0.11, -0.17), Vector2(0.13, -0.16), Vector2(0.19, -0.27), Vector2(0.27, -0.27),
				Vector2(0.26, -0.12), Vector2(0.40, -0.06), Vector2(0.42, 0.08), Vector2(0.25, 0.11),
				Vector2(0.19, 0.29), Vector2(0.075, 0.20), Vector2(-0.20, 0.20), Vector2(-0.34, 0.115)
			]), Color("#db8d98"), [1, 6, 9, 12])
			_shop_blade_shape(u, at + Vector2(0.31, 0.009), _shop_ring(5, Vector2(0.084, 0.068)), SHOP_CREAM, [], 0.069)
			_shop_blade_shape(u, at + Vector2(0.15, 0.087), _shop_ring(4, Vector2.ONE * 0.036), SHOP_BLACK, [], 0.069)
			return Vector2(0.12, 0.21)
	return Vector2.INF


## Warsaw craft emblems. Their axes and colour breaks are built into the pressed or cut
## shape so a driver reads the object from either end of the street.
func kit_shop_blade(u: float, y: float, kind: String, word: String, paint: Color, ink: Color, open: bool, inset := false) -> void:
	if kind.is_empty():
		return
	if kind == "board":
		_shop_blade_board(u, y, word, paint, ink, open)
		return
	var at := Vector2(0.625, y)
	var bright := M_LAMP if open else M_STONE
	_blade_lit = open
	var hook := Vector2(-0.14, 0.29)
	var curl := false
	match kind:
		"pretzel":
			hook = Vector2(-0.19, 0.32)
			var outer := PackedVector2Array([
				Vector2(0.41, 0.01), Vector2(0.33, 0.25), Vector2(0.17, 0.37), Vector2(0.0, 0.32),
				Vector2(-0.17, 0.37), Vector2(-0.34, 0.24), Vector2(-0.41, 0.0), Vector2(-0.30, -0.23),
				Vector2(0.0, -0.34), Vector2(0.30, -0.22)
			])
			var inner := PackedVector2Array([
				Vector2(0.28, 0.01), Vector2(0.22, 0.17), Vector2(0.15, 0.23), Vector2(0.0, 0.12),
				Vector2(-0.15, 0.23), Vector2(-0.22, 0.16), Vector2(-0.27, 0), Vector2(-0.19, -0.12),
				Vector2(0.0, -0.20), Vector2(0.19, -0.12)
			])
			_shop_blade_ring(u, at, outer, inner, SHOP_GOLD, [0, 4, 8])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.24, -0.11), Vector2(-0.13, -0.18), Vector2(0.19, 0.19), Vector2(0.12, 0.26)
			]), SHOP_GOLD.lightened(0.14), [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(0.24, -0.115), Vector2(0.13, -0.18), Vector2(-0.20, 0.18), Vector2(-0.12, 0.25)
			]), SHOP_GOLD.darkened(0.14), [], 0.025)
		"boot":
			hook = Vector2(-0.24, 0.29)
			curl = true
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.35, -0.30), Vector2(0.35, -0.30), Vector2(0.41, -0.23), Vector2(0.35, -0.11),
				Vector2(0.11, -0.06), Vector2(-0.02, 0.10), Vector2(-0.04, 0.34), Vector2(-0.32, 0.34),
				Vector2(-0.29, 0.05), Vector2(-0.38, -0.18)
			]), Color("#914326"), [0, 1, 3, 6, 8, 9])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.36, -0.24), Vector2(0.41, -0.23), Vector2(0.36, -0.34), Vector2(-0.34, -0.37)
			]), SHOP_BLACK, [2], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.26, 0.235), Vector2(-0.08, 0.235), Vector2(-0.08, 0.30), Vector2(-0.26, 0.30)
			]), SHOP_GOLD, [], 0.069)
		"scissors":
			hook = Vector2(-0.275, 0.30)
			for dy: float in [-0.205, 0.205]:
				var grip := at + Vector2(-0.25, dy)
				_shop_blade_ring(u, grip, _shop_ring(4, Vector2(0.197, 0.197)),
						_shop_ring(4, Vector2(0.103, 0.103)), SHOP_RED, [0])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.22, -0.16), Vector2(0.025, 0.075), Vector2(0.40, 0.31),
				Vector2(0.32, 0.13), Vector2(-0.16, -0.27)
			]), SHOP_MILK, [1], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.22, 0.16), Vector2(0.035, -0.08), Vector2(0.40, -0.31),
				Vector2(0.32, -0.13), Vector2(-0.16, 0.27)
			]), Color("#a8b4bb"), [1, 2], 0.028)
		"key":
			hook = Vector2(-0.20, 0.30)
			var bow := at + Vector2(-0.21, 0.09)
			_shop_blade_ring(u, bow, _shop_ring(6, Vector2(0.20, 0.27), Vector2.ZERO, PI / 6.0),
					_shop_ring(6, Vector2(0.091, 0.14), Vector2.ZERO, PI / 6.0), SHOP_GOLD, [1, 2, 4])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.123, -0.13), Vector2(0.30, -0.34), Vector2(0.35, -0.27),
				Vector2(0.23, -0.21), Vector2(0.27, -0.14), Vector2(0.36, -0.19),
				Vector2(0.41, -0.09), Vector2(-0.055, 0.03)
			]), SHOP_GOLD.lightened(0.12), [1, 5, 6], 0.069)
		"glasses":
			hook = Vector2(-0.22, 0.21)
			for x: float in [-0.21, 0.21]:
				var eye := at + Vector2(x, -0.02)
				_shop_blade_ring(u, eye, _shop_ring(6, Vector2(0.208, 0.225)),
						_shop_ring(6, Vector2(0.128, 0.133)), SHOP_BLUE.lightened(0.22), [])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.105, 0.03), Vector2(0.105, 0.03), Vector2(0.105, 0.13), Vector2(-0.105, 0.13)
			]), SHOP_CREAM, [], 0.069)
		"clock":
			hook = Vector2(-0.135, 0.32)
			_shop_blade_shape(u, at, _shop_ring(8, Vector2.ONE * 0.39, Vector2.ZERO, PI / 8.0),
					SHOP_GOLD, [0, 4])
			var dial := _shop_ring(6, Vector2.ONE * 0.282)
			var hands := PackedVector2Array([
				Vector2(-0.028, -0.079), Vector2(0.04, -0.062), Vector2(0.229, 0.112),
				Vector2(0.176, 0.173), Vector2(0.016, 0.031), Vector2(-0.085, 0.146),
				Vector2(-0.148, 0.093)
			])
			# Divide through the hands' base so the dial and hands are a single enamel layer.
			var lower := PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 0), Vector2(-1, 0)])
			var upper := PackedVector2Array([Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)])
			for half: PackedVector2Array in [lower, upper]:
				for shape in Geometry2D.intersect_polygons(dial, half):
					for pane in Geometry2D.clip_polygons(shape, hands):
						_shop_blade_shape(u, at, pane, SHOP_CREAM, [], 0.069, bright)
			_shop_blade_shape(u, at, hands, SHOP_BLACK, [], 0.069)
		"cross":
			hook = Vector2(-0.075, 0.37)
			_shop_blade_shape(u, at, _shop_cross(0.397, 0.135), Color("#206644"), [0, 2, 4, 6, 8, 10])
			_shop_blade_shape(u, at, _shop_cross(0.32, 0.075), Color("#53e68c"), [], 0.069, bright)
		"cup":
			hook = Vector2(-0.18, 0.235)
			_shop_blade_ring(u, at + Vector2(0.265, 0.065), _shop_ring(6, Vector2(0.155, 0.168)),
					_shop_ring(6, Vector2(0.087, 0.090)), SHOP_CREAM, [0, 5], 0.027)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.21, -0.256), Vector2(0.082, -0.256), Vector2(0.216, -0.14),
				Vector2(0.245, 0.24), Vector2(-0.40, 0.24), Vector2(-0.35, -0.12)
			]), SHOP_CREAM, [0, 2, 3, 4])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.326, 0.126), Vector2(0.174, 0.126), Vector2(0.194, 0.204), Vector2(-0.342, 0.204)
			]), SHOP_AMBER, [], 0.069, bright)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.41, -0.245), Vector2(0.35, -0.245), Vector2(0.25, -0.33), Vector2(-0.31, -0.33)
			]), SHOP_RED, [2], 0.022)
		"cone":
			hook = Vector2(-0.14, 0.31)
			curl = true
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.24, 0.04), Vector2(0.25, 0.04), Vector2(0.04, -0.43), Vector2(-0.04, -0.43)
			]), SHOP_GOLD, [0, 2, 3])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.23, 0.01), Vector2(0.23, 0.01), Vector2(0.30, 0.12), Vector2(0.24, 0.27),
				Vector2(0.09, 0.37), Vector2(-0.11, 0.36), Vector2(-0.26, 0.25), Vector2(-0.31, 0.12)
			]), Color("#e18c9b"), [1, 3, 5, 7], 0.069)

		"record":
			hook = Vector2(-0.13, 0.33)
			_shop_blade_shape(u, at, _shop_ring(12, Vector2.ONE * 0.387), Color("#59505a"), [0, 2, 5, 7, 11])
			_shop_blade_ring(u, at, _shop_ring(6, Vector2.ONE * 0.157), _shop_ring(6, Vector2.ONE * 0.043),
					SHOP_RED.lightened(0.16), [], 0.069, bright)
		"wheel":
			hook = Vector2(-0.171, 0.31)
			var rim := _shop_ring(8, Vector2.ONE * 0.397)
			var opening := _shop_ring(8, Vector2.ONE * 0.297)
			_shop_blade_ring(u, at, rim, opening, Color("#b8a275"), [0, 2, 4, 7], 0.048)
			var spokes := PackedVector2Array()
			for i in 3:
				var angle := PI * 0.55 + TAU * i / 3.0
				spokes.append(Vector2.from_angle(angle - 0.104) * 0.325)
				spokes.append(Vector2.from_angle(angle + 0.104) * 0.325)
				spokes.append(Vector2.from_angle(angle + TAU / 6.0) * 0.076)
			_shop_blade_shape(u, at, spokes, Color("#646b72"), [], 0.027)
		"bottle":
			hook = Vector2(-0.09, 0.36)
			curl = true
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.21, -0.39), Vector2(0.21, -0.39), Vector2(0.21, 0.075), Vector2(0.105, 0.19),
				Vector2(0.105, 0.41), Vector2(-0.105, 0.41), Vector2(-0.105, 0.19), Vector2(-0.21, 0.075)
			]), SHOP_GREEN.lightened(0.16), [0, 1, 2, 4, 6, 7])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.204, -0.24), Vector2(0.204, -0.24), Vector2(0.204, -0.075), Vector2(-0.204, -0.075)
			]), SHOP_CREAM, [], 0.069)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.118, 0.34), Vector2(0.118, 0.34), Vector2(0.118, 0.42), Vector2(-0.118, 0.42)
			]), SHOP_GOLD, [2], 0.069)
		"flower":
			hook = Vector2(-0.17, 0.29)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.07, -0.38), Vector2(0.045, -0.38), Vector2(0.055, -0.23), Vector2(0.32, -0.05), Vector2(0.075, -0.118),
				Vector2(0.08, 0.14), Vector2(-0.05, 0.14), Vector2(-0.07, -0.158),
				Vector2(-0.30, -0.086), Vector2(-0.07, -0.26)
			]), SHOP_GREEN, [0, 2, 8], 0.027)
			_shop_blade_shape(u, at + Vector2(0.0, 0.14), PackedVector2Array([
				Vector2(0.36, 0.03), Vector2(0.27, 0.17), Vector2(0.14, 0.13), Vector2(0.09, 0.26),
				Vector2(-0.09, 0.26), Vector2(-0.15, 0.13), Vector2(-0.29, 0.17), Vector2(-0.37, 0.02),
				Vector2(-0.27, -0.12), Vector2(-0.14, -0.09), Vector2(-0.09, -0.24), Vector2(0.10, -0.24),
				Vector2(0.16, -0.09), Vector2(0.29, -0.12)
			]), SHOP_RED.lightened(0.13), [], 0.048)
			_shop_blade_shape(u, at + Vector2(0, 0.15), _shop_ring(6, Vector2.ONE * 0.12), SHOP_GOLD, [], 0.069)
		"comb":
			hook = Vector2(-0.29, 0.19)
			_shop_blade_comb(u, at)
		"camera":
			hook = Vector2(-0.24, 0.275)
			curl = true
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.40, -0.23), Vector2(0.40, -0.23), Vector2(0.40, 0.22), Vector2(0.13, 0.22),
				Vector2(0.065, 0.34), Vector2(-0.18, 0.34), Vector2(-0.26, 0.22), Vector2(-0.40, 0.22)
			]), Color("#55515d"), [0, 2, 4])
			_shop_blade_shape(u, at, _shop_ring(10, Vector2.ONE * 0.179), SHOP_BLUE.lightened(0.35), [], 0.069)
			_shop_blade_shape(u, at + Vector2(0.23, 0.133), _shop_ring(4, Vector2(0.062, 0.042), Vector2.ZERO, PI * 0.25),
					SHOP_CREAM, [], 0.069)
		"shirt":
			hook = Vector2(-0.18, 0.275)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.215, -0.38), Vector2(0.215, -0.38), Vector2(0.215, 0.10), Vector2(0.34, 0.02),
				Vector2(0.41, 0.20), Vector2(0.19, 0.36), Vector2(0.09, 0.36), Vector2(0, 0.25),
				Vector2(-0.09, 0.36), Vector2(-0.19, 0.36), Vector2(-0.41, 0.20), Vector2(-0.34, 0.02),
				Vector2(-0.215, 0.10)
			]), SHOP_BLUE.lightened(0.24), [0, 1, 3, 4, 6, 8, 9, 11, 12])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(0.02, 0.09), Vector2(0.16, 0.09), Vector2(0.16, -0.06), Vector2(0.02, -0.06)
			]), SHOP_MILK, [], 0.069)
		"coin":
			hook = Vector2(-0.13, 0.33)
			_shop_blade_shape(u, at, _shop_ring(10, Vector2.ONE * 0.39, Vector2.ZERO, PI / 10.0), SHOP_GOLD, [0, 1, 3, 5, 7, 9])
			_shop_blade_shape(u, at, PackedVector2Array([
				# A numeral with serifs reads the same from both sides of the coin.
				Vector2(-0.15, -0.19), Vector2(0.15, -0.19), Vector2(0.15, -0.115), Vector2(0.05, -0.115),
				Vector2(0.05, 0.115), Vector2(0.15, 0.115), Vector2(0.15, 0.19), Vector2(-0.15, 0.19),
				Vector2(-0.15, 0.115), Vector2(-0.05, 0.115), Vector2(-0.05, -0.115), Vector2(-0.15, -0.115)
			]), SHOP_BLACK, [], 0.069)
		"lamp":
			hook = Vector2(-0.105, 0.34)
			curl = true
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.37, -0.04), Vector2(0.37, -0.04), Vector2(0.18, 0.36), Vector2(-0.18, 0.36)
			]), SHOP_GOLD, [0, 1, 2, 3])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.30, -0.11), Vector2(0.30, -0.11), Vector2(0.37, -0.015), Vector2(-0.37, -0.015)
			]), SHOP_CREAM, [], 0.069, bright)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.21, -0.38), Vector2(0.21, -0.38), Vector2(0.16, -0.294), Vector2(0.065, -0.294),
				Vector2(0.065, -0.085), Vector2(-0.065, -0.085), Vector2(-0.065, -0.294), Vector2(-0.16, -0.294)
			]), SHOP_BLACK, [0, 1, 6], 0.048)
		"dumpling":
			hook = Vector2(-0.20, 0.15)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.403, 0.139), Vector2(0.345, 0.205), Vector2(0.412, 0.108),
				Vector2(0.358, 0.055), Vector2(0.357, -0.038), Vector2(0.27, -0.067),
				Vector2(0.23, -0.163), Vector2(0.138, -0.166), Vector2(0.065, -0.237),
				Vector2(-0.028, -0.212), Vector2(-0.12, -0.245), Vector2(-0.182, -0.179),
				Vector2(-0.282, -0.167), Vector2(-0.3, -0.069), Vector2(-0.391, -0.042),
				Vector2(-0.375, 0.049)
			]), Color("#c98137"), [0, 2, 4, 6, 8, 10, 12, 14])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.344, 0.09), Vector2(0.35, 0.153), Vector2(0.304, 0.001), Vector2(0.182, -0.095),
				Vector2(-0.012, -0.159), Vector2(-0.197, -0.116), Vector2(-0.299, -0.035)
			]), SHOP_CREAM, [], 0.069)
		"book":
			hook = Vector2(-0.19, 0.288)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.411, -0.25), Vector2(-0.09, -0.215), Vector2(0, -0.30), Vector2(0.09, -0.215),
				Vector2(0.411, -0.25), Vector2(0.411, 0.275), Vector2(0.12, 0.29), Vector2(0, 0.20),
				Vector2(-0.12, 0.29), Vector2(-0.411, 0.275)
			]), SHOP_RED.darkened(0.19), [0, 2, 4, 5, 7, 9])
			for x: float in [-1.0, 1.0]:
				_shop_blade_shape(u, at, PackedVector2Array([
					Vector2(0.025 * x, -0.22), Vector2(0.13 * x, -0.15), Vector2(0.359 * x, -0.18),
					Vector2(0.359 * x, 0.225), Vector2(0.14 * x, 0.26), Vector2(0.025 * x, 0.165)
				]), SHOP_CREAM.darkened(0.06 if x > 0 else 0.0), [], 0.069)
		"apple":
			hook = Vector2(-0.20, 0.234)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.37, -0.015), Vector2(-0.30, -0.23), Vector2(-0.16, -0.36), Vector2(0, -0.315),
				Vector2(0.16, -0.36), Vector2(0.30, -0.23), Vector2(0.37, -0.015), Vector2(0.30, 0.185),
				Vector2(0.16, 0.25), Vector2(0, 0.185), Vector2(-0.16, 0.25), Vector2(-0.3, 0.185)
			]), SHOP_RED, [0, 2, 4, 6, 7, 9, 11])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.06, 0.155), Vector2(0.02, 0.245), Vector2(0.125, 0.378),
				Vector2(0.39, 0.391), Vector2(0.28, 0.255), Vector2(0.12, 0.224), Vector2(0.025, 0.142)
			]), SHOP_GREEN, [1, 2], 0.069)
		"dress":
			hook = Vector2(-0.108, 0.355)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.397, -0.36), Vector2(0.397, -0.36), Vector2(0.29, -0.12), Vector2(0.123, 0.055),
				Vector2(0.174, 0.22), Vector2(0.14, 0.385), Vector2(0.07, 0.385), Vector2(0, 0.241),
				Vector2(-0.07, 0.385), Vector2(-0.14, 0.385), Vector2(-0.174, 0.22), Vector2(-0.123, 0.055),
				Vector2(-0.29, -0.12)
			]), Color("#a63763"), [0, 1, 3, 5, 7, 9, 11, 12])
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.168, -0.018), Vector2(0.168, -0.018), Vector2(0.121, 0.062), Vector2(-0.121, 0.062)
			]), SHOP_GOLD, [], 0.069)
		"disc":
			hook = Vector2(-0.13, 0.33)
			curl = true
			_shop_blade_shape(u, at, _shop_ring(10, Vector2.ONE * 0.385, Vector2.ZERO, PI / 10.0),
					paint, [0, 1, 3, 5, 7, 9])
			_shop_blade_shape(u, at, _shop_ring(4, Vector2.ONE * 0.235), _shop_sign_ink(paint, ink), [], 0.069)
		"cube":
			hook = Vector2(-0.16, 0.245)
			var accent := _shop_sign_ink(paint, ink)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.26, -0.26), Vector2(0.26, -0.26), Vector2(0.26, 0.26), Vector2(-0.26, 0.26)
			]), paint, [0, 1, 2, 3], 0.26)
			_shop_blade_shape(u, at, PackedVector2Array([
				Vector2(-0.15, -0.15), Vector2(0.15, -0.15), Vector2(0.15, 0.15), Vector2(-0.15, 0.15)
			]), accent, [], 0.281)
			_kquad(u - 0.15, u + 0.15, y - 0.15, y + 0.15, at.x + 0.281, accent)
		_:
			hook = _shop_new_blade(u, at, kind)
			if hook == Vector2.INF:
				_blade_lit = false
				return
	_blade_lit = false
	if not inset:
		_shop_blade_arm(u, at.x + hook.x, y + hook.y, curl)
		_shop_blade_light(u, at.x + hook.x, y + hook.y - 0.057)


## A broad Greek cross with space around each arm.
static func _shop_cross(r: float, w: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-w, -r), Vector2(w, -r), Vector2(w, -w), Vector2(r, -w), Vector2(r, w),
		Vector2(w, w), Vector2(w, r), Vector2(-w, r), Vector2(-w, w), Vector2(-r, w),
		Vector2(-r, -w), Vector2(-w, -w)
	])


## Four teeth in one silhouette, with a pale lacquer stripe over the back of the comb.
func _shop_blade_comb(u: float, at: Vector2) -> void:
	var points := PackedVector2Array([
		Vector2(-0.39, -0.19), Vector2(-0.28, -0.19), Vector2(-0.28, 0.005),
		Vector2(-0.20, 0.005), Vector2(-0.20, -0.19), Vector2(-0.09, -0.19),
		Vector2(-0.09, 0.005), Vector2(-0.01, 0.005), Vector2(-0.01, -0.19),
		Vector2(0.10, -0.19), Vector2(0.10, 0.005), Vector2(0.18, 0.005), Vector2(0.18, -0.19),
		Vector2(0.29, -0.19), Vector2(0.29, 0.005), Vector2(0.41, 0.030), Vector2(0.41, 0.209),
		Vector2(-0.39, 0.209)
	])
	_shop_blade_shape(u, at, points, SHOP_RED.darkened(0.11), [0, 4, 8, 12, 15, 16, 17])
	_shop_blade_shape(u, at, PackedVector2Array([
		Vector2(-0.33, 0.11), Vector2(0.35, 0.11), Vector2(0.35, 0.174), Vector2(-0.33, 0.174)
	]), SHOP_CREAM, [], 0.069)
