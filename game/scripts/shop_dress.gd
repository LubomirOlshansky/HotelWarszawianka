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
static var _shop_words: Dictionary = _read_shop_words()
static var _shop_runs: Dictionary = _read_shop_runs()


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


## Count the same merged rectangles as kit_letters, once per glyph.
static func _read_shop_runs() -> Dictionary:
	var runs := {}
	var chars: Array = PixelFont.GLYPHS.keys() + PixelFont.MARKED.keys()
	for ch: String in chars:
		var pixels: Array[Vector2i] = PixelFont.pixels(ch)
		var count := 0
		while not pixels.is_empty():
			var p := pixels[0]
			var width := 1
			while pixels.has(p + Vector2i(width, 0)):
				width += 1
			var rows := 1
			while range(width).all(func(x: int) -> bool: return pixels.has(p + Vector2i(x, rows))):
				rows += 1
			for dy in rows:
				for dx in width:
					pixels.erase(p + Vector2i(dx, dy))
			count += 1
		runs[ch] = count
	return runs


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
func _shop_dummy(u: float, y: float, h: float, w: float, v: float, cloth: Color, trim: Color, dress: bool) -> void:
	_shop_goods_box(u, w * 0.29, y, h * 0.13, v - 0.02, 0.13, trim.darkened(0.22))
	var hem := h * 0.11
	var flare := 0.58 if dress else 0.37
	_shop_goods_profile(u, y, v, PackedVector2Array([
		Vector2(-w * flare, hem), Vector2(w * flare, hem), Vector2(w * 0.31, h * 0.49),
		Vector2(w * 0.51, h * 0.39), Vector2(w * 0.47, h * 0.77), Vector2(w * 0.25, h * 0.90),
		Vector2(-w * 0.25, h * 0.90), Vector2(-w * 0.47, h * 0.77),
		Vector2(-w * 0.51, h * 0.39), Vector2(-w * 0.31, h * 0.49)
	]), cloth, 0.12, [1, 3, 5, 7, 9])
	_shop_goods_profile(u, y, v - 0.021, PackedVector2Array([
		Vector2(-w * 0.16, h * 0.86), Vector2(w * 0.16, h * 0.86),
		Vector2(w * 0.12, h), Vector2(-w * 0.12, h)
	]), trim, 0.09, [2])
	_ktri(u - w * 0.22, y + h * 0.87, u + w * 0.22, y + h * 0.87,
			u + w * 0.03, y + h * 0.66, v + 0.021, trim)


## One downturned shade and a short suspension. The warm aperture is small enough for a closed shop.
func _shop_display_lamp(u: float, y: float, top: float, v: float, w: float, lamp: Color, lit: bool) -> void:
	_kquad(u - 0.028, u + 0.028, y + w * 0.17, top, v - 0.031, lamp.darkened(0.60))
	_shop_goods_profile(u, y, v, PackedVector2Array([
		Vector2(-w * 0.50, 0), Vector2(w * 0.50, 0), Vector2(w * 0.23, w * 0.24),
		Vector2(-w * 0.23, w * 0.24)]), lamp, 0.12, [1, 2, 3])
	_kquad(u - w * 0.39, u + w * 0.39, y - 0.055, y + 0.013, v - 0.027,
			SHOP_AMBER if lit else lamp.darkened(0.32), M_LAMP if lit else M_STONE)


## All display arrangements are built in a 3.2 x 2.2 composition frame. Fit smaller openings
## uniformly and give a wide fashion window its own spacing and taller plinth composition.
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
	var d := v1 - v0
	if w < 0.40 or h < 0.32 or d < 0.12:
		return
	var fit := minf(1.0, minf(w / 3.2, h / 2.2))
	var centre := (u0 + u1) * 0.5 + shift * fit
	var v := lerpf(v0, v1, 0.73)
	var display_origin := Vector3(centre, y0, v)
	var early_lamp := early and goods not in ["cafe", "lamps"]
	if goods == "fashion":
		_shop_fashion(centre, y0, y1, w, v0, v1, paint, ink, side)
		return
	_shop_display(goods, trade, display_origin, fit, minf(d / 0.45, 1.0), paint, ink, side, seed, early, y1)
	if early_lamp:
		var lamp_u := centre - side * fit * 0.91
		var lamp_v := lerpf(v0, v1, 0.42)
		_shop_display_lamp(lamp_u, y1 - 0.19 * fit, y1, lamp_v, 0.25 * fit, paint, true)


## Chunky display groups with a tall accent, an open gap and something lower on the sill.
func _shop_display(goods: String, trade: String, at: Vector3, s: float, d: float,
		paint: Color, ink: Color, side: float, seed: int, early: bool, top: float) -> void:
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
		"books", "shelves":
			_shop_shelves(goods, trade, at, s, d, paint, ink, side, seed)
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
			_shop_cafe(at, s, d, paint, ink, side, top)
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
		"clothes":
			_shop_dummy(a, y, 1.55 * s, 0.76 * s, v - 0.025 * d, paint, SHOP_CREAM, false)
			_shop_dummy(b, y, (1.20 + posmod(seed, 3) * 0.07) * s, 0.69 * s, v, SHOP_RED.darkened(0.12), ink, false)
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
			_shop_display_lamp(a, y + 1.42 * s, top, v - 0.051 * d, 0.70 * s, ink, true)
			_shop_display_lamp(u + side * 0.14 * s, y + 1.15 * s, top, v - 0.025 * d, 0.34 * s, paint.lightened(0.28), not early)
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
		ink: Color, side: float, seed: int) -> void:
	var u := at.x - side * 0.36 * s
	var y := at.y
	var v := at.z
	var dark := paint.darkened(0.36)
	_shop_goods_box(u, 1.73 * s, y, 1.56 * s, v - 0.175 * d, 0.09 * d, dark)
	for row in 2:
		var low := y + (0.23 + row * 0.61) * s
		_shop_goods_box(u, 1.68 * s, low, 0.08 * s, v + 0.003 * d, 0.20 * d, paint)
		var items := 4 if trade == "apteka" else 3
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
func _shop_cafe(at: Vector3, s: float, d: float, paint: Color, ink: Color, side: float, top: float) -> void:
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
	_shop_display_lamp(at.x + side * 0.68 * s, y + 1.64 * s, top, v - 0.018 * d, 0.43 * s, paint, true)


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


## Tailoring on a single low plinth, with a velvet panel set off-centre against the lit surround.
func _shop_fashion(u: float, y: float, top: float, w: float, back: float, front: float,
		paint: Color, ink: Color, side: float) -> void:
	var s := minf(minf(w / 3.2, (top - y) / 2.2), 1.43)
	var d := minf((front - back) / 0.45, 1.0)
	var v := lerpf(back, front, 0.73)
	var panel := u + side * w * 0.08
	var high := y + (top - y) * 0.82
	_kquad(panel - w * 0.22, panel + w * 0.22, y, high, back + 0.055 * d, paint.lerp(Color("#bb8b69"), 0.72))
	_shop_goods_box(u, w * 0.82, y, 0.19 * s, v + 0.010 * d, 0.29 * d, paint.darkened(0.37))
	_kquad(u - w * 0.37, u + w * 0.37, y + 0.10 * s, y + 0.136 * s, v + 0.032 * d, SHOP_GOLD)
	_shop_dummy(u - side * w * 0.20, y + 0.19 * s, 1.58 * s, 0.77 * s, v - 0.011 * d,
			SHOP_RED.darkened(0.13), SHOP_CREAM, true)
	_shop_dummy(u + side * w * 0.18, y + 0.19 * s, 1.35 * s, 0.72 * s, v + 0.012 * d,
			SHOP_GREEN.darkened(0.16), ink, false)
	for x: float in [-0.20, 0.18]:
		var spot := u + x * side * w
		var front_v := lerpf(back, front, 0.50)
		_kquad(spot - 0.102 * s, spot + 0.102 * s, top - 0.085 * s, top, front_v, SHOP_BLACK)
		_kquad(spot - 0.075 * s, spot + 0.075 * s, top - 0.077 * s, top - 0.031 * s,
				front_v + 0.021 * d, SHOP_AMBER, M_LAMP)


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


## Use the largest complete label that fits the available runs and pixels. Only an
## overlong first word needs a dotted abbreviation.
static func _shop_label(word: String, runs: int, pixels: int, stack := false) -> String:
	var label := ""
	var complete := ""
	var text := word.strip_edges().to_upper()
	for ch in text:
		if ch != " " and not _shop_runs.has(ch):
			continue
		if ch == " ":
			if stack:
				return label
			complete = label
			if label.ends_with(" "):
				continue
		var trial := label + ch
		var cost := int(_shop_runs.get(ch, 0))
		if cost > runs or (not stack and PixelFont.width(trial) > pixels):
			if stack or not complete.is_empty():
				return label if stack else complete.strip_edges()
			while not label.is_empty() and (runs == 0 or PixelFont.width(label + ".") > pixels):
				runs += int(_shop_runs.get(label[-1], 0))
				label = label.left(-1)
			return label + "." if not label.is_empty() else ""
		label = trial
		runs -= cost
	return label.strip_edges()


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
		paint: Color, ink: Color, open: bool) -> void:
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
	var clear_h := h * 0.82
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
			clear_h = h * 0.63
			_shop_sign_shell(u0 + margin, u1 - margin, y0 + h * 0.18, y0 + h * 0.27, base, 0.055, paint.darkened(0.38))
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
	var max_runs := 58  # the longest trade names need this many; their displays and blades are leaner
	var fit_h := minf(0.26, clear_h * 0.70)
	var label := _shop_label(word, max_runs, maxi(7, floori(fit_w * 7.0 / fit_h)))
	if not label.is_empty():
		var letter_h := minf(clear_h * 0.70, 7.0 * fit_w / float(PixelFont.width(label)))
		var low := (y0 + y1) * 0.5 - letter_h * 4.0 / 7.0
		var lettering := _shop_sign_ink(face, draw_ink)
		if m == M_LAMP and _shop_luminance(lettering) < 0.10:
			var enamel := Color("#8d1a30")
			if _shop_contrast(_shop_luminance(face), _shop_luminance(enamel)) >= 4.5:
				lettering = enamel
		kit_letters(label, mid, low, letter_h, lettering, m, false, pitch)
	kit_face(base)


## Cap a shape in the v/y plane on both sides of the same sheet. Selected returns give
## it thickness where the edge shows, with a flat normal for each iron or enamel facet.
func _shop_blade_shape(u: float, at: Vector2, outline: PackedVector2Array, colour: Color,
		rims: Array[int] = [], half := 0.048, mode := M_STONE) -> void:
	var flipped := Geometry2D.is_polygon_clockwise(outline)
	var ring := kit_ccw(outline)
	var indices := Geometry2D.triangulate_polygon(ring)
	var keep := _mode
	_mode = mode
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
	_mode = mode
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
	var stack := _shop_label(word, 11, 0, true)
	var steps := maxi(stack.length(), 1)
	var h := clampf(steps * 0.36 + 0.23, 0.62, 2.2)
	var v := 0.64
	var half_h := h * 0.5
	_shop_blade_arm(u, v, y + half_h - 0.02, false)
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
		kit_face(0.032)
		var colour := _shop_sign_ink(paint, ink)
		var word_mode := M_LAMP if open else M_STONE
		for i in stack.length():
			var low := y + half_h - 0.37 - i * 0.36
			kit_letters(stack[i], v * direction, low, 0.26, colour, word_mode)
	_o = origin
	_a = along
	_b = out
	kit_face(face)


## Warsaw craft emblems. Their axes and colour breaks are built into the pressed or cut
## shape so a driver reads the object from either end of the street.
func kit_shop_blade(u: float, y: float, kind: String, word: String, paint: Color, ink: Color, open: bool) -> void:
	if kind.is_empty():
		return
	if kind == "board":
		_shop_blade_board(u, y, word, paint, ink, open)
		return
	var at := Vector2(0.625, y)
	var bright := M_LAMP if open else M_STONE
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
						_shop_ring(4, Vector2(0.103, 0.103)), SHOP_RED, [0, 2])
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
						_shop_ring(6, Vector2(0.128, 0.133)), SHOP_BLUE.lightened(0.22), [1])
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
					_shop_ring(6, Vector2(0.087, 0.090)), SHOP_CREAM, [0, 1, 5], 0.027)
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
			_shop_blade_shape(u, at, _shop_ring(12, Vector2.ONE * 0.387), Color("#59505a"), [0, 2, 3, 5, 7, 9, 11])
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
			]), SHOP_RED.lightened(0.13), [0, 3], 0.048)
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
			]), Color("#55515d"), [0, 1, 2, 4, 7])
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
			return
	_shop_blade_arm(u, at.x + hook.x, y + hook.y, curl)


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
