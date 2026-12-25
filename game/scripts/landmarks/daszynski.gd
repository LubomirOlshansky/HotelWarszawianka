extends "res://scripts/landmarks/shared.gd"
## The office blocks that stand in every reel from Rondo Daszyńskiego and Rondo ONZ: Proximo I and II,
## Wronia 31, Kaskada and al. Jana Pawła II 13, built from 3D Tiles (refs/f_dasz_nw, f_dasz_ne, f_dasz_metro) on 2026-12-24.
## Heights and plans: docs/landmarks/specs/proximo.md, wronia31.md,
## kaskada_biuro.md and jp2_13.md.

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


# --- Kaskada and its neighbour across al. Jana Pawła II, by Rondo ONZ ------------------------------

## Kaskada: sea-green glass that cascades down to the yard in terraces, pink stone screens in front of its lower
## storeys and a square glass turret with a pyramid roof on the street corner (3D Tiles, 2026-12-24).
## Frame: u along ul. Sienna's side from the turret, v into the block; walls as [u0, u1, v0, v1].
const KAS_O := Vector2(-1645.9, 259.6)
const KAS_U := Vector2(0.9406, -0.3395)
const KAS_V := Vector2(-0.3395, -0.9406)
const KAS_LONG := 56.4
const KAS_DEEP := 31.6
const KAS_GLASS := Color("#2c5652")
const KAS_BAR := Color("#2f8d81")
const KAS_TRIM := Color("#3aa394")
const KAS_STONE := Color("#b57f71")
const KAS_STONE_PALE := Color("#c99c8c")
const KAS_DECK := Color("#8f8c86")
## The stone screens: [u0, u1, v0, v1, top, colour]; each side has a long low one and a taller end.
const KAS_SCREENS := [
	[9.0, 47.5, -0.7, 1.0, 21.6, KAS_STONE], [18.0, 47.5, 0.0, 1.0, 25.2, KAS_STONE_PALE], [47.5, 54.0, -0.35, 1.0, 25.2, KAS_STONE],
	[9.0, 53.0, KAS_DEEP - 1.0, KAS_DEEP + 0.6, 21.6, KAS_STONE],
	[-0.6, 1.0, 11.5, 28.0, 21.6, KAS_STONE],
]

## The glass storeys over the stone: [set-back from the avenue, from the car park, from Sienna, the
## yard side's v, top over the ground]. The yard side cascades, the Sienna side hardly does.
const KAS_TIERS := [
	[1.6, 0.0, 0.5, 28.2, 26.6], [3.6, 1.2, 1.8, 24.6, 30.4], [5.6, 2.4, 3.2, 21.0, 34.0],
]


func _kas_box(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	var at := func(u: float, v: float) -> Vector2: return KAS_O + KAS_U * u + KAS_V * v
	return kit_ccw(PackedVector2Array([at.call(u0, v0), at.call(u1, v0), at.call(u1, v1), at.call(u0, v1)]))


func _build_kaskada(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	var g := _g
	var body := _kas_box(0.6, KAS_LONG, 0.5, KAS_DEEP)
	_prism(body, g - 0.4, g + 4.2, KAS_GLASS.darkened(0.3), KAS_GLASS, M_PAVILION, M_STONE)
	_prism(body, g + 4.2, g + 22.0, KAS_GLASS, KAS_DECK, M_GLASS, M_STONE)
	_louvres(body, g + 7.8, g + 21.6, 3.6, 0.28, KAS_BAR)
	# the cascade: each storey steps back from the yard side, under a sloping sea-green eave
	var y := g + 22.0
	for t: Array in KAS_TIERS:
		var ring := _kas_box(t[0], KAS_LONG - float(t[1]), t[2], t[3])
		var brim := _kas_box(float(t[0]) + 0.9, KAS_LONG - float(t[1]) - 0.9, float(t[2]) + 0.9, float(t[3]) - 0.9)
		var top := g + float(t[4])
		_prism(ring, y, top - 1.1, KAS_GLASS, Color(0, 0, 0, 0), M_GLASS)
		_uprights(ring, y, top - 1.1, 3.0, 0.2, KAS_BAR)
		_frustum(ring, top - 1.1, brim, top, KAS_TRIM, KAS_DECK)
		y = top
	_roof_plant(_kas_box(15.0, KAS_LONG - 8.0, 8.0, 17.5), func(_q: Vector2) -> float: return y, 91, 1.0)
	# the plant's sea-green screens
	_prism(_kas_box(12.0, 46.0, 18.0, 18.5), y, y + 2.8, KAS_TRIM, KAS_TRIM, M_STONE, M_STONE)
	_prism(_kas_box(12.0, 12.5, 8.0, 18.0), y, y + 2.8, KAS_TRIM, KAS_TRIM, M_STONE, M_STONE)
	for s: Array in KAS_SCREENS:
		_prism(_kas_box(s[0], s[1], s[2], s[3]), g - 0.4, g + float(s[4]), s[5], (s[5] as Color).lightened(0.12),
				M_SKIN + float(S_PUNCHED) / 16.0, M_STONE)
	# its name on the avenue's side
	var west := kit_front_out(KAS_O + KAS_V * 28.0 - KAS_U * 0.6, KAS_O + KAS_V * 11.5 - KAS_U * 0.6, -KAS_U)
	kit_letters("KASKADA", west * 0.5, g + 18.6, 1.9, Color("#d9d2c6"))
	# the turret
	var turret := _kas_box(-0.5, 9.0, -0.9, 9.0)
	_prism(turret, g - 0.4, g + 32.8, KAS_GLASS, KAS_TRIM, M_GLASS, M_STONE)
	_louvres(turret, g + 4.2, g + 32.0, 3.6, 0.28, KAS_BAR)
	_uprights(turret, g, g + 32.8, 2.4, 0.22, KAS_BAR)
	_pyramid(turret, g + 32.8, g + 38.0, KAS_TRIM)
	_collide(outline)
	_collide(turret)  # it stands out of the mapped corner


## Al. Jana Pawła II 13, the sea-green mirror block against Ilmet's south side: the map has no outline for
## it, only the laser-scanned roof, so its plan comes from there (38.5 m tall).
const JP13_RING := [Vector2(-1739.1, 198.9), Vector2(-1725.8, 232.5), Vector2(-1737.9, 237.3), Vector2(-1751.3, 203.6)]
const JP13_TOP := 38.5
const JP13_GLASS := Color("#426867")
const JP13_BAND := Color("#c3c6c3")
const JP13_BASE := Color("#4b3a34")
const JP13_CROWN := Color("#3f6b80")


func _find_jp2_13() -> void:
	_add_site("jp2_13", [PackedVector2Array(JP13_RING)])


func _build_jp2_13(_site: Dictionary) -> void:
	var ring := kit_ccw(PackedVector2Array(JP13_RING))
	_g = _ground_under(ring)
	var top := _g + JP13_TOP
	_prism(ring, _g - 0.4, _g + 4.5, JP13_BASE, JP13_BASE, M_PAVILION, M_STONE)
	_prism(ring, _g + 4.5, top - 1.4, JP13_GLASS, JP13_CROWN, kit_glass_mode(GlassProfiles.UNIT), M_STONE)
	_prism(ring, top - 1.4, top, JP13_CROWN, Color("#8a8984"), M_STONE, M_STONE)
	_parapet(ring, top, 0.8, JP13_BAND)
	# the pale stone bands low on the south end, running round the corner a third of the way north
	var a: Vector2 = JP13_RING[1]
	var b: Vector2 = JP13_RING[2]
	var out := _out(ring, a, b)
	var turn := a.lerp(JP13_RING[0], 0.33)
	var side := _out(ring, a, turn)
	_mode = M_STONE
	for k in 4:
		var y := _g + 5.6 + 3.6 * k
		_wall(a + out * 0.12, b + out * 0.12, y, y + 1.6, out, JP13_BAND)
		_wall(a + side * 0.12, turn + side * 0.12, y, y + 1.6, side, JP13_BAND)
	_roof_plant(ring, func(_q: Vector2) -> float: return top, 97, 1.8)
	_collide(ring)
