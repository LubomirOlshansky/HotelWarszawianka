extends "res://scripts/landmarks/shared.gd"
## Piękna 49 at the corner of Koszykowa, before Hala Koszyki (Grupa 5 Architekci, 2018): three glass
## blocks stacked askew over a set-back shop floor, the nose leaning out west over the pavement, and a
## stone stair core on the east end (docs/landmarks/specs/the_nest.md). Plan points and heights were
## measured by crossing the sight lines of Street View panoramas from three spots; heights are metres
## over the pavement.

const NEST_FRAME := Color("#8b9296")      # the bare aluminium of the nose fins and block edges
const NEST_FIN := Color("#828d95")        # the deep fins of the nose, darker than the clouds in the glass between them
const NEST_MULLION := Color("#59656e")    # the upper blocks' mullions on the long sides, dark against the sky
const NEST_DARK := Color("#2c3135")       # the dark seam slabs, shop frames
const NEST_BLACK := Color("#24272a")      # the black ground-floor panels and the blind east wall
const NEST_FOOT_GLASS := Color("#2f443e") # the greenish strip at the lower block's foot
const NEST_LOW_GLASS := Color("#1f2d2f")  # the lower block: the dark street mirrored in it. The shader adds 0.16 of sky: about #46585e shows
const NEST_LOW_SHINE := Color("#3a4f52")
const NEST_SKY_GLASS := Color("#7f9dba")  # the upper blocks: the sky in them
const NEST_SKY_SHINE := Color("#a6b9cb")  # and its clouds
## What the glass mirrors (`_nest_tone`): two office houses, old plaster, trees, the sky from low to high, clouds.
const NEST_MIRROR_DARK := Color("#1c282d")
const NEST_MIRROR_GREEN := Color("#54706a")
const NEST_MIRROR_TAN := Color("#8c7a60")
const NEST_MIRROR_TREE := Color("#31463a")
const NEST_MIRROR_BLUE := Color("#587a9c")
const NEST_MIRROR_ZENITH := Color("#3f6ea8")
const NEST_MIRROR_CLOUD := Color("#c6d3de")
const NEST_SHOP_GLASS := Color("#2f3a3e")
const NEST_FILM := Color("#47575d")  # a shade off the filmed glass by day
const NEST_BANNER := Color("#dcd9d2")
const NEST_WHITE := Color("#f0f1ee")
const NEST_SLABS := [Color("#4d555b"), Color("#5c656b"), Color("#6c767c"), Color("#768187"), Color("#566068")]
const NEST_TROUGH := Color("#8f969a")
const NEST_REED := Color("#7d8f4e")

## Each glass block's plan at its foot and head: SW, SE, NE, NW.
const NEST_LOW := [Vector2(-937.3, 1242.45), Vector2(-907.3, 1244.5), Vector2(-906.9, 1233.4), Vector2(-937.3, 1236.15)]
const NEST_LOW_HEAD := [Vector2(-938.5, 1242.4), Vector2(-907.3, 1244.5), Vector2(-906.9, 1233.4), Vector2(-938.5, 1236.15)]
const NEST_MID := [Vector2(-938.0, 1242.15), Vector2(-907.3, 1244.35), Vector2(-906.9, 1233.55), Vector2(-938.0, 1236.6)]
const NEST_MID_HEAD := [Vector2(-938.9, 1242.1), Vector2(-907.3, 1244.35), Vector2(-906.9, 1233.55), Vector2(-938.9, 1236.6)]
const NEST_TOP := [Vector2(-939.35, 1242.6), Vector2(-907.3, 1244.5), Vector2(-906.9, 1233.4), Vector2(-939.35, 1236.1)]
const NEST_TOP_HEAD := [Vector2(-941.0, 1242.5), Vector2(-907.3, 1244.5), Vector2(-906.9, 1233.4), Vector2(-941.0, 1236.0)]
## The ground floor stands 3 to 4 m back from the nose and under a metre back from the long sides.
const NEST_GROUND := [Vector2(-934.0, 1241.5), Vector2(-907.6, 1243.45), Vector2(-907.6, 1234.7), Vector2(-933.4, 1237.3)]
const NEST_CORE := [Vector2(-907.6, 1243.55), Vector2(-904.75, 1243.75), Vector2(-904.6, 1234.5), Vector2(-907.6, 1234.8)]
const NEST_BAYS := 23
const NEST_NOSE_BAYS := 8
const NEST_SOFFIT := 3.05   # the lower block's underside
const NEST_SEAM1 := 10.4
const NEST_SEAM2 := 16.95
const NEST_UP := 17.35      # the top block's foot, over the dark seam slab
const NEST_LOGGIA := 24.9   # the terrace floor behind the nose's open slot
const NEST_SLOT := 26.4     # the slot's head: the band of fins over it
const NEST_DECK := 27.0
const NEST_HEAD := 27.8
const NEST_CORE_TOP := 29.3
const NEST_SLOT_T := 2.0 / NEST_BAYS  # how far the open corner runs along Koszykowa
## The six reed troughs: the first one's middle along the shop front, their pitch and half length.
const NEST_TROUGH_U := 16.1
const NEST_TROUGH_STEP := 1.36
const NEST_TROUGH_HALF := 0.58
## The troughs' middle, out of the shop floor's wall: at 4.15 their corners stood 0.4 m inside the race's barrier.
const NEST_TROUGH_OUT := 3.3


func _find_the_nest() -> void:
	var ring := _landmark("The Nest")
	if ring.size() < 3:
		return
	_add_site("the_nest", [ring])
	sites[-1]["box"] = sites[-1]["box"].grow(4.0)
	var picks: Array[PackedVector2Array] = [PackedVector2Array(NEST_TOP_HEAD)]
	sites[-1]["pick_rings"] = picks
	sites[-1]["replaces_photo_front"] = "b6721"


func _build_the_nest(_site: Dictionary) -> void:
	_g = _ground_under(PackedVector2Array(NEST_GROUND))
	_mode = M_STONE
	_nest_blocks()
	_nest_roof()
	_nest_core()
	_nest_ground()
	_nest_koszykowa()
	_nest_piekna()
	_nest_nose_shop()
	_nest_terrace_canopy()
	_nest_poster()
	_nest_solids()


## A side of a block (0 Koszykowa, 1 east, 2 Piękna, 3 the nose) between two heights and two shares of its length,
## leaning as the whole side leans. `y0` and `y1` are the block's own foot and head.
func _nest_face(foot: Array, head: Array, side: int, y0: float, y1: float, cuts: Array, t0: float, t1: float,
		bays: int, glass: Array, fin: float, fin_w: float, sky := NEST_SKY_SHINE, bar := NEST_MULLION) -> void:
	var fa: Vector2 = foot[side]
	var fb: Vector2 = foot[(side + 1) % 4]
	var ha: Vector2 = head[side]
	var hb: Vector2 = head[(side + 1) % 4]
	var k0 := (float(cuts.front()) - y0) / (y1 - y0)
	var k1 := (float(cuts.back()) - y0) / (y1 - y0)
	var heights: Array = cuts.map(func(y: float) -> float: return _g + y)
	kit_raked_curtain(fa.lerp(fb, t0).lerp(ha.lerp(hb, t0), k0), fa.lerp(fb, t1).lerp(ha.lerp(hb, t1), k0),
			fa.lerp(fb, t0).lerp(ha.lerp(hb, t0), k1), fa.lerp(fb, t1).lerp(ha.lerp(hb, t1), k1),
			heights, bays, glass, (NEST_FIN if fin > 0.0 else NEST_FRAME) if side == 3 else bar, fin, fin_w, sky,
			_nest_mirror.bind(side, t0, t1, _g))


## What one pane mirrors, its pieces from the foot up for `kit_raked_curtain`: steps of about 0.8 m, so a roof line or
## a cloud's edge climbs across the bays like pixels.
func _nest_mirror(t: float, lo: float, hi: float, side: int, t0: float, t1: float, ground: float) -> Array:
	var got: Array = []
	var n := maxi(1, roundi((hi - lo) / 0.8))
	for i in n:
		var y := lo + (hi - lo) * (i + 0.5) / n
		var tone := _nest_tone(side, lerpf(t0, t1, t), y - ground)
		var top := lo + (hi - lo) * (i + 1) / n
		if not got.is_empty() and got[-1][1] == tone[0]:
			got[-1][0] = top
		else:
			got.append([top, tone[0], tone[1]])
	return got


## The picture in the glass at a share of a side's length and a height: [colour, too bright for an office pane].
## Koszykowa: the dark office beside Hala Koszyki on the left, the green-grey one on the right, a calm sky between them
## (the race draws the hall's own gable there). Piękna: the old houses. The nose: the square's trees. Clouds over all.
func _nest_tone(side: int, t: float, y: float) -> Array:
	var u := t * (6.0 if side == 3 else 30.0)
	var bay := int(u / 1.3)
	if side == 0 and y < (15.6 if u < 3.9 else 12.4 if u < 6.6 else 0.0):
		return [NEST_MIRROR_DARK if (bay + int(y / 1.6)) % 3 else NEST_MIRROR_DARK.lightened(0.16), false]
	if side == 0 and u > 22.0 and y < (9.2 if u > 24.6 else 7.8):
		return [NEST_MIRROR_GREEN if int(y / 1.6) % 2 else NEST_MIRROR_GREEN.darkened(0.35), false]
	if side == 2 and y < 8.2 + 1.7 * (int(u / 5.2) % 3):
		return [NEST_MIRROR_TAN if bay % 2 or int(y / 1.6) % 2 else NEST_MIRROR_DARK.lightened(0.1), false]
	if side == 3 and y < 6.6 + 1.6 * (bay % 2):
		return [NEST_MIRROR_TREE, false]
	var cloud := 0.55 * sin(u * 0.36 + y * 0.31 + 0.8) + 0.45 * sin(u * 0.19 - y * 0.52 + 2.4 + side)
	var blue := NEST_MIRROR_BLUE.lerp(NEST_MIRROR_ZENITH, clampf((y - 6.0) / 20.0, 0.0, 1.0))
	if cloud > 0.42 and not (side == 0 and y < 10.4 and u > 8.0):
		return [NEST_MIRROR_CLOUD, true]
	return [blue.lerp(NEST_MIRROR_CLOUD, 0.45) if cloud > 0.0 else blue, false]


func _nest_blocks() -> void:
	# Profile: office_rows
	kit_night("office_rows", NEST_HEAD)
	var low := PackedVector2Array(NEST_LOW)
	var low_head := PackedVector2Array(NEST_LOW_HEAD)
	var top := PackedVector2Array(NEST_TOP)
	var low_glass := [NEST_FOOT_GLASS, NEST_LOW_GLASS, NEST_LOW_GLASS.lightened(0.12)]
	var mid_glass := [NEST_SKY_GLASS.darkened(0.22), NEST_SKY_GLASS]
	var top_glass := [NEST_SKY_GLASS.darkened(0.08), NEST_SKY_GLASS, NEST_SKY_GLASS.lightened(0.1)]
	var low_cuts := [3.25, 4.1, 7.2, NEST_SEAM1]
	var mid_cuts := [NEST_SEAM1 + 0.15, 13.7, NEST_SEAM2]
	# The bright metal edge the lower block stands on, and its dark underside.
	_prism(_ring_out(low, 0.07), _g + NEST_SOFFIT, _g + 3.25, NEST_FRAME.lightened(0.15), Color.TRANSPARENT)
	_soffit(_ring_out(low, 0.07), _g + NEST_SOFFIT, Color("#565b5e"))
	for side: int in [0, 2, 3]:
		var bays := NEST_NOSE_BAYS if side == 3 else NEST_BAYS
		var nose := side == 3
		_nest_face(NEST_LOW, NEST_LOW_HEAD, side, 3.25, NEST_SEAM1, low_cuts, 0.0, 1.0, bays, low_glass,
				0.15 if nose else 0.10, 0.13 if nose else 0.09, NEST_LOW_SHINE, NEST_FRAME)
		_nest_face(NEST_MID, NEST_MID_HEAD, side, NEST_SEAM1 + 0.15, NEST_SEAM2, mid_cuts, 0.0, 1.0, bays, mid_glass,
				0.0 if nose else 0.07, 0.07)
	# The lower block's lid: a pale metal edge that the middle block stands back from.
	_prism(_ring_out(low_head, 0.08), _g + NEST_SEAM1, _g + NEST_SEAM1 + 0.15, NEST_FRAME.lightened(0.1), NEST_DARK)
	# The dark slab under the top block, the seam that shows from the whole square.
	_prism(_ring_out(top, 0.05), _g + NEST_SEAM2, _g + NEST_UP, NEST_DARK, Color.TRANSPARENT)
	_soffit(_ring_out(top, 0.05), _g + NEST_SEAM2, NEST_DARK.darkened(0.2))
	var cuts := [NEST_UP, 20.6, 24.0, NEST_HEAD]
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 0, NEST_UP, NEST_HEAD, cuts, NEST_SLOT_T, 1.0, NEST_BAYS - 2, top_glass, 0.10, 0.11)
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 2, NEST_UP, NEST_HEAD, cuts, 0.0, 1.0, NEST_BAYS, top_glass, 0.10, 0.11)
	# The open corner: glass to the terrace floor, a slot full of sky, and the band of fins over it.
	var under := [NEST_UP, 20.6, 24.0, NEST_LOGGIA]
	var band := [NEST_SLOT, NEST_HEAD]
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 0, NEST_UP, NEST_HEAD, under, 0.0, NEST_SLOT_T, 2, top_glass, 0.10, 0.11)
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 0, NEST_UP, NEST_HEAD, band, 0.0, NEST_SLOT_T, 2, [top_glass[2]], 0.10, 0.11)
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 3, NEST_UP, NEST_HEAD, under, 0.0, 1.0, NEST_NOSE_BAYS, top_glass, 0.14, 0.12)
	_nest_face(NEST_TOP, NEST_TOP_HEAD, 3, NEST_UP, NEST_HEAD, band, 0.0, 1.0, NEST_NOSE_BAYS, [top_glass[2]], 0.14, 0.12)
	# The glass turns the south-east and north-east corners back to the stone core.
	for turn: Array in [[Vector2(-907.3, 1244.35), Vector2(-907.3, 1243.6)], [Vector2(-906.9, 1234.7), Vector2(-906.9, 1233.55)]]:
		var w := kit_front(turn[0], turn[1])
		var ys := [3.25, NEST_SEAM1, NEST_SEAM2, NEST_HEAD]
		_kquad(0.0, w, _g + ys[0], _g + ys[3], 0.0, NEST_FRAME)
		for k in 3:
			_kquad(0.05, w - 0.05, _g + ys[k] + 0.05, _g + ys[k + 1] - 0.05, 0.03, [NEST_LOW_GLASS, mid_glass[0], top_glass[0]][k],
					M_PAVILION + 0.96875)


## A point on the top block's ring at a height, by side and share.
func _nest_top_at(side: int, t: float, y: float) -> Vector2:
	var k := (y - NEST_UP) / (NEST_HEAD - NEST_UP)
	return (NEST_TOP[side] as Vector2).lerp(NEST_TOP[(side + 1) % 4], t).lerp(
			(NEST_TOP_HEAD[side] as Vector2).lerp(NEST_TOP_HEAD[(side + 1) % 4], t), k)


func _nest_roof() -> void:
	var north := 1.0 - NEST_SLOT_T
	# The corner terrace: its floor, the glazed wall behind it, slats of the glass roof with sky between.
	var floor_ring := PackedVector2Array([_nest_top_at(3, 1.0, NEST_LOGGIA), _nest_top_at(0, NEST_SLOT_T, NEST_LOGGIA),
			_nest_top_at(2, north, NEST_LOGGIA), _nest_top_at(3, 0.0, NEST_LOGGIA)])
	_cap(kit_ccw(floor_ring), _g + NEST_LOGGIA, NEST_WHITE.darkened(0.08))
	var back_s := _nest_top_at(0, NEST_SLOT_T, NEST_HEAD)
	var back_n := _nest_top_at(2, north, NEST_HEAD)
	kit_front(back_n, back_s)
	_kquad(0.0, _front_w, _g + NEST_LOGGIA, _g + NEST_HEAD - 0.05, 0.0, NEST_WHITE.darkened(0.12))
	for k in 3:
		var w := _front_w / 3.0
		_kquad(w * k + 0.15, w * (k + 1) - 0.15, _g + NEST_LOGGIA + 0.1, _g + NEST_SLOT, 0.03, NEST_SKY_GLASS,
				_lit(w * (k + 0.5), _g + NEST_LOGGIA))
	var tip_s := _nest_top_at(0, 0.0, NEST_HEAD)
	var tip_n := _nest_top_at(2, 1.0, NEST_HEAD)
	for k in 6:
		var t := 0.05 + 0.18 * k
		var a := tip_n.lerp(tip_s, t)
		var b := back_n.lerp(back_s, t)
		_beam(Vector3(a.x, _g + NEST_HEAD - 0.12, a.y), Vector3(b.x, _g + NEST_HEAD - 0.12, b.y), 0.16, NEST_WHITE)
	# The long terrace behind it, sunk 0.8 m in a white rim.
	var rim := PackedVector2Array([back_s, NEST_TOP_HEAD[1], NEST_TOP_HEAD[2], back_n])
	var inner := _ring_out(rim, -0.45)
	_strip(inner, rim, _g + NEST_HEAD, NEST_WHITE)
	for i in 4:
		var a := inner[i]
		var b := inner[(i + 1) % 4]
		_wall(a, b, _g + NEST_DECK, _g + NEST_HEAD, -_out(inner, a, b), NEST_WHITE.darkened(0.15))
	_cap(kit_ccw(inner), _g + NEST_DECK, Color("#b7ada0"))
	# The conservatory on the terrace: a dark glass wedge, pointed to the nose.
	var glasshouse := kit_ccw(PackedVector2Array([Vector2(-936.4, 1239.9), Vector2(-930.0, 1241.7), Vector2(-926.6, 1241.4),
			Vector2(-925.8, 1238.2), Vector2(-927.2, 1236.3), Vector2(-930.2, 1236.7)]))
	_prism(glasshouse, _g + NEST_DECK, _g + 29.0, PAL_GLASS_STEEL, Color("#66737d"), M_PAVILION + 0.96875, M_STONE)
	# The plant yard by the core: a dark walled box with pale coolers in it.
	var yard := PackedVector2Array([Vector2(-916.6, 1242.6), Vector2(-907.6, 1243.3), Vector2(-907.6, 1234.9), Vector2(-916.6, 1235.9)])
	_prism(yard, _g + NEST_DECK, _g + 28.6, Color("#4d5356"), Color("#6a6f71"))
	kit_front(Vector2(-915.6, 1239.4), Vector2(-908.4, 1239.6))
	_lbox(3.6, 0.0, 3.0, 1.0, _g + 28.6, _g + 29.6, PAL_WHITE_STONE)
	for k in 4:
		var c := _w(1.35 + 1.5 * k, 0.0)
		_cap(_circle(c, 0.55, 8), _g + 29.64, NEST_DARK)
	_lbox(1.6, 2.4, 1.2, 0.6, _g + 28.6, _g + 29.3, PAL_ROOF_PALE)
	_lbox(5.4, -2.6, 1.4, 0.7, _g + 28.6, _g + 29.2, PAL_ROOF_PALE)


func _nest_core() -> void:
	var core := PackedVector2Array(NEST_CORE)
	_prism(core, _g - 0.8, _g + NEST_CORE_TOP, NEST_BLACK, Color("#55595a"))
	# Mixed grey stone slabs face both streets; the east end is the black wall that carries the poster.
	for side: int in [0, 2]:
		var width := kit_front(core[side], core[side + 1])
		kit_slab_cladding(0.0, width, _g + (0.1 if side == 0 else 3.1), _g + NEST_CORE_TOP - 0.05, 1.25, 1.7, NEST_SLABS)


func _nest_ground() -> void:
	_prism(PackedVector2Array(NEST_GROUND), _g - 0.8, _g + NEST_SOFFIT, NEST_BLACK, Color.TRANSPARENT)


## One shop pane in a black frame, lit through the evening.
func _nest_shop(u0: float, u1: float) -> void:
	_kquad(u0 + 0.05, u1 - 0.05, _g + 0.15, _g + 2.9, 0.045, NEST_SHOP_GLASS, _retail_glass((u0 + u1) * 0.5, _g + 1.0))
	# What is seen through it: a pale back wall low down, a counter before it, two lamps on their wires.
	# Each layer is 2.5 cm clear of the last: closer ones flicker from the car.
	var w := u1 - u0
	_kquad(u0 + 0.2, u1 - 0.2, _g + 0.75, _g + 1.35, 0.07, NEST_FILM.darkened(0.1), M_PAVILION + 0.96875)
	_kquad(u0 + w * 0.18, u0 + w * 0.7, _g + 0.15, _g + 0.95, 0.095, Color("#7a5b41"), M_PAVILION + 0.96875)
	for k: float in [0.28, 0.72]:
		_kquad(u0 + w * k - 0.02, u0 + w * k + 0.02, _g + 1.95, _g + 2.9, 0.095, NEST_BLACK)
		_kquad(u0 + w * k - 0.14, u0 + w * k + 0.14, _g + 1.72, _g + 1.95, 0.095, Color("#ffdf9e"), M_LAMP)


func _nest_film(u0: float, u1: float) -> void:
	_kquad(u0 + 0.05, u1 - 0.05, _g + 0.15, _g + 2.9, 0.045, NEST_SHOP_GLASS, M_PAVILION + 0.96875)
	kit_check_film(u0 + 0.05, u1 - 0.05, _g + 0.15, _g + 2.9, 0.52, NEST_FILM)


## The pale upright boards between the shops, their word turned to read upwards.
func _nest_banner(u: float, word: String) -> void:
	kit_proud_block(u - 0.34, u + 0.34, 0.12, _g + 0.05, _g + 2.98, NEST_BANNER)
	var cell := 0.32 / 7.0
	var y := _g + 0.75
	for ch: String in word:
		var left := PixelFont.pixels(ch)
		while not left.is_empty():
			# One quad a stroke: along the word first, then across it.
			var p := left[0]
			var step := Vector2i.RIGHT if left.has(p + Vector2i.RIGHT) else Vector2i.DOWN
			var n := 0
			while left.has(p + step * n):
				left.erase(p + step * n)
				n += 1
			var end := p + step * (n - 1)
			var x0 := u - 0.16 + (p.y - PixelFont.BODY) * cell
			_kquad(x0, x0 + (end.y - p.y + 1) * cell, y + p.x * cell, y + (end.x + 1) * cell, 0.15, NEST_BLACK)
		y += (PixelFont.char_width(ch) + PixelFont.GAP) * cell


func _nest_words(text: String, u: float, y: float, h: float) -> void:
	kit_face(0.1)
	kit_letters(text, u, _g + y, h, NEST_WHITE)
	kit_face(0.0)


func _nest_koszykowa() -> void:
	kit_front(NEST_GROUND[0], NEST_GROUND[1])
	kit_use(Use.RETAIL)
	_nest_film(0.0, 2.6)
	_nest_banner(3.0, "URODA")
	for k in 4:
		_nest_shop(3.45 + 2.4 * k, 3.45 + 2.4 * (k + 1))
	_nest_words("PAZNOKCIE", 4.65, 2.05, 0.28)
	_nest_words("MASAŻ", 7.05, 2.05, 0.3)
	_nest_words("WŁOSY", 9.45, 2.05, 0.3)
	_nest_banner(13.55, "URODA")
	for pane: Array in [[14.0, 16.6], [16.6, 19.6], [22.6, 24.2]]:
		_nest_shop(pane[0], pane[1])
	_nest_words("KAWA", 15.0, 1.95, 0.34)
	_nest_words("I CIACHO", 15.05, 1.5, 0.3)
	_nest_words("OBIADY", 18.1, 1.9, 0.34)
	_kquad(24.75, 25.75, _g + 1.1, _g + 2.6, 0.045, NEST_BANNER)
	# The building's own word stands on the glass over the door.
	kit_front(NEST_LOW[0], NEST_LOW[1])
	kit_face(0.09)
	kit_letters("GNIAZDO", 23.9, _g + 4.25, 0.65, NEST_WHITE, M_LAMP)
	kit_face(0.0)


func _nest_piekna() -> void:
	kit_front(NEST_GROUND[2], NEST_GROUND[3])
	kit_use(Use.RETAIL)
	# Black doors by the stair, then the restaurant, the board, the hairdresser and the corner pane.
	for u: float in [1.6, 3.4, 5.2]:
		_kquad(u - 0.8, u + 0.8, _g + 0.1, _g + 2.7, 0.035, NEST_BLACK.lightened(0.09))
	for k in 3:
		_nest_shop(6.6 + 2.45 * k, 6.6 + 2.45 * (k + 1))
	_nest_words("OBIADY", 10.275, 1.95, 0.32)
	_nest_banner(14.35, "URODA")
	_nest_film(14.8, 17.4)
	_nest_film(17.4, 20.0)
	_nest_shop(20.0, 22.2)
	_nest_banner(22.6, "WŁOSY")
	_nest_shop(23.05, 25.85)


func _nest_nose_shop() -> void:
	var width := kit_front(NEST_GROUND[3], NEST_GROUND[0])
	kit_use(Use.RETAIL)
	_nest_film(0.0, 1.1)
	_nest_shop(1.1, width - 0.9)
	# A thin white square with a few brush strokes, and the shop's word under it.
	var c := (width + 0.2) * 0.5
	for line: Array in [[-0.55, -0.55, -0.55, 0.55], [0.55, -0.55, 0.55, 0.55], [-0.55, 0.55, 0.55, 0.55],
			[-0.3, -0.45, 0.05, 0.3], [0.05, 0.3, 0.35, 0.05], [0.0, -0.4, 0.35, 0.05]]:
		_kdiag(c + line[0], _g + 1.95 + line[1], c + line[2], _g + 1.95 + line[3], 0.035, 0.12, NEST_WHITE)
	_nest_words("WŁOSY", c, 0.85, 0.3)
	_nest_film(width - 0.9, width)


## The restaurant's terrace on Koszykowa: a thin steel canopy with a pale cloth on slim posts, and long
## corrugated metal troughs of reeds along the kerb.
func _nest_terrace_canopy() -> void:
	kit_front(NEST_GROUND[0], NEST_GROUND[1])
	var steel := Color("#5a6163")
	_lbox(20.4, 1.75, 4.4, 1.55, _g + 2.82, _g + 2.94, Color("#d9d5c9"), M_STONE, steel)
	_soffit(kit_ccw(_rect(20.4, 1.75, 4.4, 1.55)), _g + 2.82, Color("#cfcabc"))
	_lbox(20.4, 3.34, 4.5, 0.05, _g + 2.78, _g + 3.0, steel)
	for u: float in [16.15, 19.0, 21.85, 24.65]:
		_lbox(u, 3.2, 0.05, 0.05, _g - 0.1, _g + 2.8, steel)
		var foot := _w(u, 3.2)
		var head := _w(u - 0.75, 3.2)
		_beam(Vector3(head.x, _g + 0.05, head.y), Vector3(foot.x, _g + 1.7, foot.y), 0.06, steel)
	for k in 6:
		var u := NEST_TROUGH_U + NEST_TROUGH_STEP * k
		_lbox(u, NEST_TROUGH_OUT, NEST_TROUGH_HALF, 0.36, _g - 0.1, _g + 0.85, NEST_TROUGH, M_STONE, Color("#4a3d30"))
		kit_face(NEST_TROUGH_OUT + 0.36)
		for y: float in [0.22, 0.48]:
			_kquad(u - 0.56, u + 0.56, _g + y, _g + y + 0.1, _face + 0.025, NEST_TROUGH.darkened(0.25))
		kit_face(0.0)
		for j in 4:
			var at := _w(u - 0.42 + 0.28 * j, NEST_TROUGH_OUT + (0.1 if j % 2 == 0 else -0.1))
			var tall := 0.65 + 0.5 * _hash01(float(k) + 0.3, float(j) + 0.7)
			_pyramid(_circle(at, 0.2, 3), _g + 0.85, _g + 0.85 + tall, NEST_REED if j % 2 == 0 else Color("#b3a468"))


## The blind east end carries one huge framed poster: our own radio's, a kebab at sunset.
func _nest_poster() -> void:
	var width := kit_front(NEST_CORE[1], NEST_CORE[2])
	var mid := width * 0.5
	var hw := width * 0.5 - 0.75
	var y0 := _g + 4.2
	var y1 := _g + 28.3
	_nest_washed(mid - hw, mid + hw, y0, y1, 0.03, NEST_WHITE)
	var l := mid - hw + 0.22
	var r := mid + hw - 0.22
	var sky := [Color("#3b1f5e"), Color("#7a2a6b"), Color("#c4405f"), Color("#e8713f"), Color("#f2a440")]
	var ys := [_g + 4.42, _g + 9.6, _g + 13.6, _g + 17.6, _g + 22.4, _g + 28.08]
	for k in 5:
		_nest_washed(l, r, ys[k], ys[k + 1], 0.055, sky[k])
	# The sun behind the spit.
	var c := _w(mid, 0.08)
	_mode = M_STONE + FLOOD_SOFT
	_disc(Vector3(c.x, _g + 19.3, c.y), Vector3(_b.x, 0.0, _b.y), 3.1, 12, Color("#ffd98a"))
	_mode = M_STONE
	# The spit: slices of meat, wide on top, on a steel rod.
	_nest_washed(mid - 0.12, mid + 0.12, _g + 12.2, _g + 26.6, 0.105, Color("#d5d9dc"))
	var meat := [Color("#8a4322"), Color("#b5622f"), Color("#d98a45")]
	for k in 9:
		var half := 0.95 + 0.17 * k
		_nest_washed(mid - half, mid + half, _g + 13.6 + 1.25 * k, _g + 14.75 + 1.25 * k, 0.13, meat[(k * 2) % 3])
	kit_face(0.09)
	kit_letters("KEBAB", mid, _g + 9.0, 1.5, NEST_WHITE, M_STONE + FLOOD_SOFT)
	kit_letters("FM 87,3", mid, _g + 6.1, 1.15, Color("#ffd98a"), M_STONE + FLOOD_SOFT)
	kit_face(0.0)
	# Three lamps on arms over the core's edge light it from above.
	for k in 3:
		var u := mid + hw * 0.66 * (k - 1)
		var root := _w(u, -0.1)
		var tip := _w(u, 1.5)
		_beam(Vector3(root.x, _g + NEST_CORE_TOP + 0.05, root.y), Vector3(tip.x, _g + NEST_CORE_TOP + 0.3, tip.y), 0.1, NEST_DARK)
		_lbox(u, 1.5, 0.45, 0.14, _g + NEST_CORE_TOP + 0.12, _g + NEST_CORE_TOP + 0.36, NEST_DARK)


## A piece of the poster: the kit's floodlit stone, with the wash falling from the lamps at its top.
## The uv height stays between 12 m (over the street lamps' own wash) and the shader's cornice glow,
## which so spreads over the whole poster instead of over each piece's last two metres.
func _nest_washed(u0: float, u1: float, y0: float, y1: float, v: float, col: Color) -> void:
	var a := _w(u0, v)
	var b := _w(u1, v)
	var v0 := lerpf(12.0, 13.95, (y0 - _g - 4.2) / 24.1)
	var v1 := lerpf(12.0, 13.95, (y1 - _g - 4.2) / 24.1)
	_mode = M_STONE + FLOOD_SOFT
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y),
			Vector3(_b.x, 0.0, _b.y), col, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), 14.5)
	_mode = M_STONE


func _nest_solids() -> void:
	_collide(PackedVector2Array(NEST_GROUND))
	_collide(PackedVector2Array(NEST_CORE))
	# The leaning lower block and its underside stop the race camera before it looks out from inside the glass.
	var foot := _ring_out(PackedVector2Array(NEST_LOW), 0.07)
	var faces := PackedVector3Array()
	for i in 4:
		var a := foot[i]
		var b := foot[(i + 1) % 4]
		var c: Vector2 = NEST_LOW_HEAD[(i + 1) % 4]
		var d: Vector2 = NEST_LOW_HEAD[i]
		var q := [Vector3(a.x, _g + NEST_SOFFIT, a.y), Vector3(b.x, _g + NEST_SOFFIT, b.y),
				Vector3(c.x, _g + NEST_SEAM1, c.y), Vector3(d.x, _g + NEST_SEAM1, d.y)]
		faces.append_array(PackedVector3Array([q[0], q[1], q[2], q[0], q[2], q[3]]))
	for k: int in [0, 1, 2, 0, 2, 3]:
		faces.append(Vector3(foot[k].x, _g + NEST_SOFFIT, foot[k].y))
	map._solid(&"landmark", faces, _r2)
	kit_front(NEST_GROUND[0], NEST_GROUND[1])
	for k in 6:
		_collide_span(_rect(NEST_TROUGH_U + NEST_TROUGH_STEP * k, NEST_TROUGH_OUT, NEST_TROUGH_HALF, 0.36), _g - 0.5, _g + 0.85)
