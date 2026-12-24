extends "res://scripts/landmarks/shared.gd"
## The office blocks round Rondo Daszyńskiego that stand in every reel from there: Proximo I and II
## and Wronia 31, built from 3D Tiles (refs/f_dasz_nw, f_dasz_ne, f_dasz_metro) on 2026-12-24.
## Heights and plans: docs/landmarks/specs/proximo.md and wronia31.md.

## Each Proximo as its real parts: [plan, top of the walls (m), has the screened plant deck].
const PROX_PARTS := {
	"proximo1": [
		[[Vector2(-2940.4, 437.4), Vector2(-2941.4, 419.2), Vector2(-2902.0, 407.7), Vector2(-2875.6, 406.4), Vector2(-2873.0, 422.7), Vector2(-2905.5, 432.2), Vector2(-2920.2, 436.8)], 40.0, true],
		[[Vector2(-2902.4, 398.0), Vector2(-2905.5, 339.2), Vector2(-2887.9, 335.6), Vector2(-2878.0, 395.0)], 38.0, true],
		[[Vector2(-2901.6, 408.5), Vector2(-2902.4, 397.0), Vector2(-2878.0, 394.0), Vector2(-2875.6, 407.0)], 14.0, false],
	],
	"proximo2": [
		[[Vector2(-2942.2, 401.5), Vector2(-2946.0, 327.5), Vector2(-2923.4, 327.5), Vector2(-2919.9, 395.0)], 38.0, true],
		[[Vector2(-2946.0, 328.0), Vector2(-2946.7, 313.9), Vector2(-2936.5, 311.8), Vector2(-2936.8, 305.0), Vector2(-2895.0, 296.4), Vector2(-2891.4, 318.7), Vector2(-2923.4, 325.4), Vector2(-2923.4, 328.0)], 38.0, true],
	],
}
const PROX_GLASS := Color("#3d464d")
const PROX_BAND := Color("#262b2f")
const PROX_CROWN := Color("#4c5459")
const PROX_LEDGE := Color("#c2b9a6")
const PROX_SCREEN := Color("#5c6165")
const PROX_DECK := Color("#87857f")
## The fins, mostly white, some cream: two storeys tall, each pair of storeys shifted against the next.
const PROX_FINS := [Color("#d8dad8"), Color("#cfd2d1"), Color("#d3c39a")]
const PROX_BASE := 4.8
const PROX_TIER := 6.8


func _build_proximo(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	var seed := 41 if site["key"] == "proximo1" else 61
	for part: Array in PROX_PARTS[site["key"]]:
		_proximo_part(PackedVector2Array(part[0]), float(part[1]), bool(part[2]), seed)
		seed += 1
	_collide(outline)


## One wing: a glass ground floor, dark glass in two-storey tiers of fins, a set-back top storey
## over a pale ledge, and the roof's plant behind a dark mesh.
func _proximo_part(poly: PackedVector2Array, top: float, plant: bool, seed: int) -> void:
	var g := _g
	_prism(poly, g - 0.4, g + PROX_BASE, PROX_BAND, PROX_BAND, M_PAVILION, M_STONE)
	_prism(poly, g + PROX_BASE, g + top, PROX_GLASS, PROX_DECK, M_GLASS, M_STONE)
	if not plant:
		return
	_mode = M_STONE
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var length := a.distance_to(b)
		var y := PROX_BASE
		var tier := 0
		while y + PROX_TIER < top - 1.0:
			_wall(a + o * 0.05, b + o * 0.05, g + y, g + y + 0.5, o, PROX_BAND)
			_wall(a + o * 0.05, b + o * 0.05, g + y + PROX_TIER * 0.5, g + y + PROX_TIER * 0.5 + 0.35, o, PROX_BAND)
			var n := int(length / 2.7)
			for k in n:
				var roll := absi(hash(Vector4i(k, tier, i, seed)))
				if roll % 5 == 0:
					continue
				var at := (k + 0.5 + (0.45 if tier % 2 == 1 else 0.0) + float(roll % 7) * 0.05) / float(n)
				if at > 0.985:
					continue
				var c := a.lerp(b, at) + o * 0.12
				var e := (b - a) / length * 0.2
				_wall(c - e, c + e, g + y + 0.5, g + y + PROX_TIER, o, PROX_FINS[(roll / 7) % 3])
			y += PROX_TIER
			tier += 1
	var ledge := Geometry2D.offset_polygon(poly, 0.25, Geometry2D.JOIN_MITER)
	if not ledge.is_empty():
		_prism(ledge[0], g + top - 0.35, g + top + 0.15, PROX_LEDGE, PROX_LEDGE, M_STONE, M_STONE)
	var back := Geometry2D.offset_polygon(poly, -1.3, Geometry2D.JOIN_MITER)
	if back.is_empty():
		return
	var deck := g + top + 3.4
	_prism(back[0], g + top, deck, PROX_CROWN, PROX_DECK, M_STONE, M_STONE)
	_parapet(back[0], deck, 2.2, PROX_SCREEN)
	_roof_plant(back[0], func(_q: Vector2) -> float: return deck, seed, 1.2)


# --- Wronia 31 -------------------------------------------------------------------------------------

## The glass blade over the block's west curve: a sharp edge to the south, the back nearly straight.
const WRONIA_BLADE := [Vector2(-2644.2, 207.0), Vector2(-2644.6, 199.5), Vector2(-2643.8, 189.5), Vector2(-2641.0, 181.5), Vector2(-2636.5, 177.0),
	Vector2(-2627.0, 169.1), Vector2(-2616.8, 167.2), Vector2(-2612.6, 168.6), Vector2(-2613.8, 173.6), Vector2(-2641.0, 206.0)]
const WRONIA_LOW := 25.0
const WRONIA_HIGH := 50.5
const WRONIA_GLASS := Color("#41525f")
const WRONIA_BAND := Color("#c9cdce")
const WRONIA_FIN := Color("#a9b2b7")
const WRONIA_FRAME := Color("#262b2e")
## The low block's grey metal frame round its two-storey bays (Mapillary 2022, Grzybowska side).
const WRONIA_METAL := Color("#8b9092")
const WRONIA_DECK := Color("#a89c8b")
const WRONIA_GREEN := [Color("#6b6a4a"), Color("#74704f"), Color("#7d6a50")]


func _build_wronia31(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	var g := _g
	var low := PackedVector2Array()
	for q in outline:
		if low.is_empty() or (q.distance_to(low[-1]) > 1.2 and q.distance_to(low[0]) > 1.2):
			low.append(q)
	_prism(low, g - 0.4, g + 5.0, WRONIA_FRAME, WRONIA_FRAME, M_PAVILION, M_STONE)
	_prism(low, g + 5.0, g + WRONIA_LOW - 2.4, WRONIA_GLASS, WRONIA_DECK, M_GLASS, M_STONE)
	_prism(low, g + WRONIA_LOW - 2.4, g + WRONIA_LOW, WRONIA_METAL, WRONIA_DECK, M_STONE, M_STONE)
	_parapet(low, g + WRONIA_LOW, 0.9, WRONIA_METAL)
	_louvres(low, g + 5.0, g + WRONIA_LOW - 2.4, 8.6, 0.9, WRONIA_METAL)
	_uprights(low, g + 5.0, g + WRONIA_LOW - 2.4, 7.0, 0.9, WRONIA_METAL)
	_uprights(low, g + 5.0, g + WRONIA_LOW - 2.4, 2.33, 0.14, WRONIA_FRAME)
	# the blade
	var blade := PackedVector2Array(WRONIA_BLADE)
	_prism(blade, g + WRONIA_LOW, g + WRONIA_HIGH - 3.0, WRONIA_GLASS, WRONIA_DECK, M_GLASS, M_STONE)
	_prism(blade, g + WRONIA_HIGH - 3.0, g + WRONIA_HIGH - 2.4, WRONIA_BAND, WRONIA_DECK, M_STONE, M_STONE)
	_parapet(blade, g + WRONIA_HIGH - 2.4, 2.4, WRONIA_GLASS.lightened(0.18))
	_roof_plant(blade, func(_q: Vector2) -> float: return g + WRONIA_HIGH - 2.4, 71, 1.0)
	# pale fins round the curve, a dark frame on the straight back
	_uprights(blade.slice(0, 8), g + WRONIA_LOW, g + WRONIA_HIGH - 3.0, 1.5, 0.16, WRONIA_FIN, false)
	_uprights(blade.slice(7, 10), g + WRONIA_LOW, g + WRONIA_HIGH - 3.0, 3.0, 0.3, WRONIA_FRAME, false)
	# the planted roof of the low block, in three patches, and its plant by the east edge
	var rest := Geometry2D.offset_polygon(low, -2.0, Geometry2D.JOIN_MITER)
	if not rest.is_empty():
		var keep_off: PackedVector2Array = Geometry2D.offset_polygon(blade, 2.0, Geometry2D.JOIN_MITER)[0]
		var k := 0
		for free in Geometry2D.clip_polygons(rest[0], keep_off):
			if free.size() < 3 or Geometry2D.is_polygon_clockwise(free):
				continue
			for strip: Array in [[170.0, 183.0], [184.0, 194.0], [195.0, 215.0]]:
				var box := PackedVector2Array([Vector2(-2650, strip[0]), Vector2(-2595, strip[0]), Vector2(-2595, strip[1]), Vector2(-2650, strip[1])])
				for bed in Geometry2D.intersect_polygons(free, box):
					if bed.size() >= 3 and not Geometry2D.is_polygon_clockwise(bed):
						_prism(bed, g + WRONIA_LOW, g + WRONIA_LOW + 0.25, WRONIA_BAND, WRONIA_GREEN[k % 3], M_STONE, M_STONE)
						k += 1
	_collide(outline)


## Upright bars on the walls along `line`, one every `step` metres, `wide` m wide; `closed` joins the
## last point to the first.
func _uprights(line: PackedVector2Array, y0: float, y1: float, step: float, wide: float, col: Color, closed := true) -> void:
	var keep := _mode
	_mode = M_STONE
	var ring := line
	var mid := _centre(line)
	for i in line.size() if closed else line.size() - 1:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		var e := (b - a) / maxf(length, 0.01)
		var o := Vector2(-e.y, e.x)
		if o.dot((a + b) * 0.5 - mid) < 0.0:
			o = -o
		var n := maxi(1, roundi(length / step))
		for k in n:
			var c := a + e * (length * k / float(n)) + o * 0.14
			_wall(c - e * wide * 0.5, c + e * wide * 0.5, y0, y1, o, col)
	_mode = keep
