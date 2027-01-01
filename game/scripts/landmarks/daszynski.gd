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
	var low := _wronia31_plinth(outline)
	var shell := PackedVector2Array()
	var south := _edge_facing(low, Vector2(0.27, 0.96), 20.0)
	for i in low.size():
		var a := low[i]
		shell.append(a)
		if i != south:
			continue
		var b := low[(i + 1) % low.size()]
		var width := kit_front_out(a, b, _out(low, a, b))
		var lobby := _wronia31_lobby_span(width)
		var recess := PackedVector2Array([_w(lobby.x, 0.0), _w(lobby.x, -2.84),
			_w(lobby.y, -2.84), _w(lobby.y, 0.0)])
		if a.distance_squared_to(_o) > 0.01:
			recess.reverse()
		shell.append_array(recess)
		_kquad(lobby.x, lobby.y, g + 4.5, g + 5.0, 0.0, WRONIA_FRAME, M_PAVILION)
	_prism(shell, g - 0.4, g + 5.0, WRONIA_FRAME, WRONIA_FRAME, M_PAVILION, M_STONE)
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


# --- Towarowa 25: the tall office with the round glass end and the low block in front of it -----------

## Two buildings on one plot, from 3D Tiles (refs/towarowa25/3dtiles) and Mapillary, 2026-12-26
## (docs/landmarks/specs/towarowa25.md). Both long sides are straight, so every plan point is given
## on the east face: u metres north from its south corner, v metres out towards ul. Towarowa.
const T25_SOUTH := Vector2(-2846.2, 382.6)
const T25_NORTH := Vector2(-2861.2, 285.4)
const T25_WEST := Vector2(-2877.1, 288.0)
const T25_LONG := 98.35
const T25_DEEP := 16.1
## The round glass end, from the white south wall to the west side.
const T25_DRUM := [Vector2(-2851.3, 384.4), Vector2(-2852.7, 386.8), Vector2(-2854.4, 388.9), Vector2(-2856.6, 390.6), Vector2(-2858.7, 391.6), Vector2(-2860.5, 392.0)]
## Heights over the ground: the balcony band, the foot and the top of the white grids, the eave, the roof.
const T25_BAND := 3.6
const T25_GRID := 7.0
const T25_GRID_TOP := 28.1
const T25_EAVE := 35.0
const T25_ROOF := 36.0
const T25_STOREY := 4.95
const T25_BAY := 5.76
## The east face: the white grid with three bays, bare glass, the white grid with eight bays.
const T25_GLASS_U := Vector2(19.0, 47.6)
const T25_WHITE := Color("#dcdedd")
const T25_GLASS := Color("#4b6a8a")
## The big panes of the curtain walls, and the cloud they mirror: one even dark sheet by day.
const T25_SHEET := Color("#3f5870")
const T25_SKY := Color("#57748f")
const T25_SPANDREL := Color("#30455b")
const T25_MULLION := Color("#5d7892")
const T25_FRAME := Color("#2b3138")
const T25_DARK := Color("#2a323a")
const T25_FELT := Color("#85807e")
## Floors under a storey or the eave: the game draws no shade there, so the paint does.
const T25_SHADED := Color("#77787a")
const T25_PLANT := Color("#d3d6d6")
const T25_DUCT := Color("#a9bccb")
const T25_CURTAIN_BAY := 1.44


## A plan point on the tall block's east face.
func _t25(u: float, v: float) -> Vector2:
	var along := (T25_NORTH - T25_SOUTH).normalized()
	return T25_SOUTH + along * u + Vector2(-along.y, along.x) * v


func _t25_box(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return kit_ccw(PackedVector2Array([_t25(u0, v0), _t25(u1, v0), _t25(u1, v1), _t25(u0, v1)]))


## A curtain wall on the current front whose panes look alike by day, lit rooms or not.
func _t25_glass(u0: float, u1: float, y0: float, y1: float, bay: float, floor: float) -> void:
	var keep := [_o, _a, _b, _face, _front_w]
	var a := _w(u0, _face + 0.03)
	var b := _w(u1, _face + 0.03)
	var rows := maxi(1, roundi((y1 - y0) / floor))
	var cuts := range(rows + 1).map(func(k: int) -> float: return lerpf(y0, y1, float(k) / rows))
	kit_raked_curtain(a, b, a, b, cuts, maxi(1, roundi((u1 - u0) / bay)), [T25_SHEET], T25_MULLION, 0.0, 0.09, T25_SKY)
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]
	_face = keep[3]
	_front_w = keep[4]


## A chiller's round fans, seen from above: `n` pairs along u.
func _t25_fans(at: Callable, n: int, y: float) -> void:
	var keep := _mode
	_mode = M_STONE
	for k in n:
		for side: float in [0.27, 0.73]:
			var p := []
			for q: Vector2 in [Vector2(-1.0, -0.5), Vector2(-0.5, -1.0), Vector2(0.5, -1.0), Vector2(1.0, -0.5), Vector2(1.0, 0.5), Vector2(0.5, 1.0), Vector2(-0.5, 1.0), Vector2(-1.0, 0.5)]:
				var c: Vector2 = at.call(side + q.x * 0.19, (k + 0.5 + q.y * 0.38) / n)
				p.append(Vector3(c.x, y, c.y))
			_quad(p[0], p[1], p[2], p[3], Vector3.UP, T25_FRAME)
			_quad(p[0], p[3], p[4], p[7], Vector3.UP, T25_FRAME)
			_quad(p[7], p[4], p[5], p[6], Vector3.UP, T25_FRAME)
	_mode = keep


func _build_towarowa25a(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	var g := _g
	var drum := PackedVector2Array(T25_DRUM)
	# three storeys of plan: set back behind the columns at the foot, whole in the middle, open at the
	# south-east corner on top
	var foot := PackedVector2Array([_t25(0.6, -4.4)])
	foot.append_array(drum)
	foot.append_array([T25_WEST, _t25(T25_LONG, -2.2), _t25(T25_GLASS_U.y, -2.2), _t25(T25_GLASS_U.y, 0.0),
			_t25(T25_GLASS_U.x, 0.0), _t25(T25_GLASS_U.x, -2.2), _t25(2.8, -2.2)])
	_prism(foot, g - 0.6, g + T25_GRID, T25_WHITE, Color(0, 0, 0, 0), M_STONE)
	var middle := PackedVector2Array([T25_SOUTH])
	middle.append_array(drum)
	middle.append_array([T25_WEST, T25_NORTH])
	_prism(middle, g + T25_GRID, g + T25_GRID_TOP, T25_WHITE, T25_WHITE, M_STONE, M_STONE)
	var upper := PackedVector2Array([_t25(0.6, -4.8)])
	upper.append_array(drum)
	upper.append_array([T25_WEST, T25_NORTH, _t25(12.2, 0.0), _t25(12.2, -4.8)])
	_prism(upper, g + T25_GRID_TOP, g + T25_EAVE, T25_WHITE, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_t25_roof(drum)
	kit_night("office_rows", g + T25_ROOF)
	_t25_east()
	_t25_drum(drum)
	_t25_north_west()
	_t25_plant()
	# the low wing on the west side
	var wing := kit_ccw(PackedVector2Array([Vector2(-2883.8, 310.2), Vector2(-2879.7, 309.6), Vector2(-2878.6, 316.6), Vector2(-2872.5, 316.6),
			Vector2(-2869.0, 338.6), Vector2(-2871.9, 340.4), Vector2(-2875.6, 340.8), Vector2(-2879.2, 340.3)]))
	_prism(wing, g - 0.6, g + 5.4, T25_WHITE.darkened(0.12), T25_LOW_FELT, M_STONE, M_STONE)
	_parapet(wing, g + 5.4, 0.5, T25_WHITE)
	_collide(middle)
	_collide(wing)


## The flat roof: a white slab that sails 1.6 m past the east face, and the glass end's own
## parapet, a blade that rises over it and runs in across the roof.
func _t25_roof(drum: PackedVector2Array) -> void:
	var g := _g
	var slab := PackedVector2Array([_t25(-1.0, 1.6), _t25(-1.0, -4.6)])
	for p in drum:
		slab.append(p + (p - Vector2(-2858.0, 380.0)).normalized() * -0.1)
	slab.append_array([_t25(T25_LONG + 1.0, -T25_DEEP - 0.5), _t25(T25_LONG + 1.0, 1.6)])
	_prism(slab, g + T25_EAVE, g + T25_ROOF, T25_WHITE, T25_FELT, M_STONE, M_STONE)
	_parapet(slab, g + T25_ROOF, 0.25, T25_WHITE)
	_mode = M_STONE
	var a := _t25(-1.0, 1.6)
	var b := _t25(T25_LONG + 1.0, 1.6)
	var c := _t25(T25_LONG + 1.0, 0.0)
	var d := _t25(-1.0, 0.0)
	var y := g + T25_EAVE
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), Vector3.DOWN, T25_WHITE.darkened(0.25))
	var blade := PackedVector2Array([Vector2(-2849.4, 379.6)])
	blade.append_array(drum)
	for i in blade.size() - 1:
		var out := (blade[i + 1] - blade[i]).orthogonal()
		if out.dot(blade[i] - Vector2(-2858.0, 380.0)) < 0.0:
			out = -out
		out = out.normalized()
		var p := blade[i] + out * 0.12
		var q := blade[i + 1] + out * 0.12
		# over the round end the glass runs up behind it
		_wall(p, q, g + T25_ROOF + (-0.4 if i == 0 else 1.2), g + T25_ROOF + 1.6, out, T25_WHITE)
		_wall(p - out * 0.35, q - out * 0.35, g + T25_ROOF, g + T25_ROOF + 1.6, -out, T25_WHITE.darkened(0.1))
		_quad(Vector3(p.x, g + T25_ROOF + 1.6, p.y), Vector3(q.x, g + T25_ROOF + 1.6, q.y),
				Vector3(q.x - out.x * 0.35, g + T25_ROOF + 1.6, q.y - out.y * 0.35),
				Vector3(p.x - out.x * 0.35, g + T25_ROOF + 1.6, p.y - out.y * 0.35), Vector3.UP, T25_WHITE)


## The side to ul. Towarowa.
func _t25_east() -> void:
	var g := _g
	var long := kit_front_out(T25_SOUTH, T25_NORTH, _t25(0, 1) - _t25(0, 0))
	var gu := T25_GLASS_U
	# the bare glass from the ground to the eave, and the two glazed storeys over the grids
	_t25_glass(gu.x, gu.y, g + 0.2, g + T25_GRID_TOP, T25_CURTAIN_BAY, T25_STOREY * 0.5)
	_t25_glass(12.2, long, g + T25_GRID_TOP, g + T25_EAVE, T25_CURTAIN_BAY, 2.3)
	for block: Array in [[0.0, gu.x, 3], [gu.y, long, 8]]:
		var u0: float = block[0]
		var u1: float = block[1]
		var bays: int = block[2]
		var margin := (u1 - u0 - bays * T25_BAY) * 0.5
		_face = 0.0
		kit_proud_block(u0, u1, 0.45, g + T25_GRID, g + T25_GRID_TOP, T25_WHITE, 1)
		_face = 0.45
		for k in bays:
			var c := u0 + margin + T25_BAY * (k + 0.5)
			for r in 4:
				kit_ribbon(c - 2.25, c + 2.25, g + 8.6 + T25_STOREY * r, 3.0, 1.12, T25_FRAME, T25_GLASS)
		_face = 0.0
		# the open storeys underneath: a balcony band between round columns, glass set back
		var deck := _t25_box(u0, u1, -2.2, 0.45)
		_prism(deck, g + T25_BAND, g + T25_BAND + 1.0, T25_WHITE, T25_WHITE, M_STONE, M_STONE)
		for k in bays + 1:
			var c := clampf(u0 + margin + T25_BAY * k, u0 + 0.5, u1 - 0.5)
			_prism(_t25_box(c - 0.35, c + 0.35, -0.5, 0.2), g - 0.6, g + T25_GRID, T25_WHITE, Color(0, 0, 0, 0), M_STONE)
		kit_front_out(_t25(maxf(u0, 2.8), -2.2), _t25(u1, -2.2), _t25(0, 1) - _t25(0, 0))
		kit_curtain(0.2, _front_w - 0.2, g + 0.2, g + T25_BAND, 2.88, 3.4, T25_GLASS.darkened(0.25), T25_DARK, T25_FRAME)
		kit_curtain(0.2, _front_w - 0.2, g + T25_BAND + 1.0, g + T25_GRID, 2.88, 2.4, T25_GLASS.darkened(0.25), T25_DARK, T25_FRAME)
		kit_front_out(T25_SOUTH, T25_NORTH, _t25(0, 1) - _t25(0, 0))
	# the open storeys end at a white wall to the north
	_prism(_t25_box(long - 0.6, long, -2.3, 0.44), g - 0.6, g + T25_GRID, T25_WHITE, Color(0, 0, 0, 0), M_STONE)
	# the struts that lean out to carry the roof's edge
	for k in 9:
		_t25_strut(minf(gu.y + 2.0 + T25_BAY * k, long - 0.6))
	for u: float in [0.6, 6.4, 12.4]:
		_t25_strut(u)
	# the inner balconies: four bays at the north end, the open corner at the south
	kit_front_out(T25_SOUTH, T25_NORTH, _t25(0, 1) - _t25(0, 0))
	_face = 0.12
	kit_proud_block(long - 1.0 - T25_BAY * 4.0, long - 0.3, 0.5, g + 31.0, g + 31.9, T25_WHITE, 1)
	_prism(kit_ccw(PackedVector2Array([_t25(0.0, 0.3), _t25(12.2, 0.3), _t25(12.2, -4.8), Vector2(-2850.7, 384.1)])),
			g + 31.0, g + 31.8, T25_WHITE, T25_SHADED, M_STONE, M_STONE)
	_prism(kit_ccw(PackedVector2Array([_t25(0.5, -0.1), _t25(12.1, -0.1), _t25(12.1, -4.7), Vector2(-2850.4, 383.6)])),
			g + T25_GRID_TOP, g + T25_GRID_TOP + 0.06, T25_SHADED, T25_SHADED, M_STONE, M_STONE)
	kit_front_out(_t25(0.6, -4.8), _t25(12.2, -4.8), _t25(0, 1) - _t25(0, 0))
	for y: float in [T25_GRID_TOP, 31.8]:
		kit_curtain(0.2, _front_w - 0.2, g + y + 0.1, g + y + 2.8, 1.9, 2.8, T25_GLASS.darkened(0.2), T25_DARK, T25_FRAME)
	# the glazed splay behind the corner column
	kit_front_out(_t25(0.6, -4.4), _t25(2.8, -2.2), _t25(-1, 1) - _t25(0, 0))
	kit_curtain(0.0, _front_w, g + 0.2, g + T25_GRID, 1.6, 3.4, T25_GLASS.darkened(0.25), T25_DARK, T25_FRAME)
	# the entrance canopy, a thin deck that swings round the corner
	var canopy := kit_ccw(PackedVector2Array([_t25(2.4, 0.45), _t25(-1.2, 0.8), _t25(-3.6, 0.2), _t25(-5.0, -2.6), _t25(-4.0, -5.4), Vector2(-2851.4, 384.6)]))
	_prism(canopy, g + T25_BAND + 0.1, g + T25_BAND + 0.9, T25_WHITE, T25_SPANDREL, M_STONE, M_STONE)
	_parapet(canopy, g + T25_BAND + 0.9, 0.2, T25_WHITE)


## One white strut from the grid's top to the roof's edge, bending out as it rises.
func _t25_strut(u: float) -> void:
	var along := (T25_NORTH - T25_SOUTH).normalized()
	var out := Vector2(-along.y, along.x)
	var keep := _mode
	_mode = M_STONE
	var steps := [[T25_GRID_TOP, 0.35], [T25_GRID_TOP + 4.2, 0.5], [T25_EAVE - 0.9, 0.95], [T25_EAVE, 1.45]]
	for k in steps.size() - 1:
		var lo := _t25(u, float(steps[k][1]))
		var hi := _t25(u, float(steps[k + 1][1]))
		var y0 := _g + float(steps[k][0])
		var y1 := _g + float(steps[k + 1][0])
		var e := along * 0.5
		var front := Vector3(out.x, 0.25, out.y).normalized()
		_quad(Vector3(lo.x - e.x, y0, lo.y - e.y), Vector3(lo.x + e.x, y0, lo.y + e.y), Vector3(hi.x + e.x, y1, hi.y + e.y), Vector3(hi.x - e.x, y1, hi.y - e.y), front, T25_WHITE)
		for s: float in [-1.0, 1.0]:
			var a := lo + e * s
			var b := hi + e * s
			var c := a - out * 0.5
			var d := b - out * 0.5
			_quad(Vector3(a.x, y0, a.y), Vector3(c.x, y0, c.y), Vector3(d.x, y1, d.y), Vector3(b.x, y1, b.y), Vector3(along.x * s, 0, along.y * s), T25_WHITE.darkened(0.12))
	_mode = keep


## The round glass end: glass from the ground to the thin white rim over the roof.
func _t25_drum(drum: PackedVector2Array) -> void:
	for i in drum.size() - 1:
		var width := kit_front_out(drum[i], drum[i + 1], (drum[i] + drum[i + 1]) * 0.5 - Vector2(-2858.0, 380.0))
		_t25_glass(0.0, width, _g + 0.2, _g + T25_ROOF + 1.2, 1.4, T25_STOREY * 0.5)


## The end wall to the museum's park and the yard side: white walls with grouped windows, glass
## over them for the top two storeys, two stair cores left blank but for small windows.
func _t25_north_west() -> void:
	var g := _g
	var wide := kit_front_out(T25_NORTH, T25_WEST, T25_NORTH - T25_SOUTH)
	_t25_glass(0.0, wide, g + T25_GRID_TOP, g + T25_EAVE, T25_CURTAIN_BAY, 2.3)
	for r in range(-1, 4):
		var c := 5.0 if _o.distance_to(T25_NORTH) < 1.0 else wide - 5.0
		kit_ribbon(c - 3.4, c + 3.4, g + 8.6 + T25_STOREY * r, 3.0, 1.12, T25_FRAME, T25_GLASS)
	var sw: Vector2 = T25_DRUM[-1]
	var long := kit_front_out(T25_WEST, sw, _t25(0, -1) - _t25(0, 0))
	# u runs from the north end
	for part: Array in [[1.2, 3], [38.4, 4], [80.6, 4]]:
		var u0: float = part[0]
		var bays: int = part[1]
		var u1 := minf(u0 + bays * T25_BAY, long)
		_t25_glass(u0 - 1.2, u1, g + T25_GRID_TOP, g + T25_EAVE, T25_CURTAIN_BAY, 2.3)
		for k in bays:
			var c := u0 + T25_BAY * (k + 0.5)
			for r in range(-1, 4):
				# the low wing stands against the first row
				if r < 0 and c > 27.0 and c < 53.0:
					continue
				kit_ribbon(c - 2.25, c + 2.25, g + 8.6 + T25_STOREY * r, 3.0, 1.12, T25_FRAME, T25_GLASS)
	for c: float in [31.6, 35.4, 64.6, 68.4]:
		for r in 6:
			kit_ribbon(c - 0.45, c + 0.45, g + 9.4 + T25_STOREY * 0.88 * r, 1.1, 0.9, T25_FRAME, T25_GLASS)


## What stands on the taupe roof, from the view from above: [u0, u1, v0, v1, height, walls, top].
const T25_ROOF_BOXES := [
	[72.0, 84.5, -15.0, -9.2, 2.6, T25_PLANT, Color("#6b6866")], [84.8, 88.4, -15.2, -10.6, 1.8, T25_PLANT, T25_PLANT],
	[79.6, 82.0, -8.0, -3.0, 1.7, T25_PLANT, T25_PLANT], [83.2, 85.6, -8.0, -3.0, 1.7, T25_PLANT, T25_PLANT],
	[67.6, 69.4, -15.0, -1.6, 1.9, T25_DUCT, T25_PLANT], [60.6, 67.4, -2.6, -1.2, 1.5, T25_DUCT, T25_PLANT], [61.4, 66.6, -7.4, -6.4, 1.0, T25_PLANT, T25_PLANT],
	[35.4, 37.6, -15.2, -1.6, 2.2, T25_DUCT, T25_PLANT], [23.6, 31.0, -15.2, -8.4, 2.6, T25_PLANT, Color("#6b6866")], [19.8, 23.4, -15.0, -10.8, 1.8, T25_PLANT, T25_PLANT],
	[25.6, 35.2, -2.8, -1.4, 1.5, T25_DUCT, T25_PLANT], [24.2, 31.4, -6.6, -5.2, 1.3, T25_PLANT, T25_PLANT], [43.0, 48.6, -7.2, -6.6, 0.8, T25_PLANT, T25_PLANT],
]


func _t25_plant() -> void:
	var y := _g + T25_ROOF
	for b: Array in T25_ROOF_BOXES:
		_prism(_t25_box(b[0], b[1], b[2], b[3]), y - 0.1, y + float(b[4]), b[5], b[6], M_STONE, M_STONE)
	for u: float in [79.6, 83.2]:
		_t25_fans(func(s: float, t: float) -> Vector2: return _t25(u + 2.4 * s, lerpf(-8.0, -3.0, t)), 4, y + 1.74)
	# the open steel rack between the two plant rooms
	for k in 4:
		_prism(_t25_box(53.0, 59.6, -14.6 + 1.9 * k, -14.35 + 1.9 * k), y + 0.5, y + 0.9, T25_PLANT, T25_PLANT, M_STONE, M_STONE)
	for k in 4:
		_prism(_t25_box(53.0 + 2.1 * k, 53.25 + 2.1 * k, -14.9, -8.4), y - 0.1, y + 0.45, T25_PLANT, T25_PLANT, M_STONE, M_STONE)


## The low block along the car park: 8.7 m, tall dark windows between pale piers under a deep eave.
const T25_LOW_RING := [Vector2(-2850.0, 284.2), Vector2(-2835.9, 281.8), Vector2(-2821.1, 374.7), Vector2(-2835.6, 370.1)]
const T25_LOW_EAVE := 7.7
const T25_LOW_ROOF := 8.7
const T25_LOW_WALL := Color("#cfcfca")
const T25_LOW_FOOT := Color("#8f8c87")
const T25_LOW_FELT := Color("#625e5b")
const T25_LOW_RUST := Color("#b09a88")
const T25_LOW_AWNING := Color("#7c665c")
const T25_LOW_GLASS := Color("#3b4753")
## The bays from the south: true for a tall window down to the ground, false for a short one.
const T25_LOW_BAYS := [false, true, true, true, true, true, false, false, true, true, true, true, false, true, false]

## The bays that stay dark at night, so that the low block does not outshine the tall one.
const T25_LOW_DARK := [1, 3, 4, 7, 9, 10, 12]


func _build_towarowa25(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	var g := _g
	var ring := kit_ccw(PackedVector2Array(T25_LOW_RING))
	var ne: Vector2 = T25_LOW_RING[1]
	var se: Vector2 = T25_LOW_RING[2]
	var nw: Vector2 = T25_LOW_RING[0]
	var sw: Vector2 = T25_LOW_RING[3]
	_prism(ring, g - 0.6, g + T25_LOW_EAVE, T25_LOW_WALL, Color(0, 0, 0, 0), M_STONE)
	var out := _out(ring, ne, se)
	var eave := kit_ccw(PackedVector2Array([nw + (nw - sw).normalized() * 0.5 - out * 0.4, ne + (ne - se).normalized() * 0.5 + out * 1.3,
			se + (se - ne).normalized() * 0.4 + out * 1.3, sw - out * 0.4 + (sw - nw).normalized() * 0.4]))
	_prism(eave, g + T25_LOW_EAVE, g + T25_LOW_ROOF, T25_WHITE, T25_WHITE, M_STONE, M_STONE)
	# the felt inside a white kerb, a rust-streaked gutter along the car park's side
	var e := (se - ne).normalized()
	var felt := kit_ccw(PackedVector2Array([nw - out * -0.5 + e * 0.6, ne + e * 0.6 - out * 0.4, se - e * 0.9 - out * 0.4, sw + out * 0.5 - e * 0.3]))
	_prism(felt, g + T25_LOW_ROOF, g + T25_LOW_ROOF + 0.06, T25_LOW_FELT, T25_LOW_FELT, M_STONE, M_STONE)
	var gutter := kit_ccw(PackedVector2Array([ne + out * 0.2, ne + out * 0.8, se + out * 0.8, se + out * 0.2]))
	_prism(gutter, g + T25_LOW_ROOF, g + T25_LOW_ROOF + 0.05, T25_LOW_RUST, T25_LOW_RUST, M_STONE, M_STONE)
	kit_night("office_rows", g + T25_LOW_ROOF)
	var long := kit_front_out(se, ne, out)
	var bay := long / T25_LOW_BAYS.size()
	for k in T25_LOW_BAYS.size():
		var c := bay * (k + 0.5)
		kit_night("office_late" if k in T25_LOW_DARK else "office_rows", g + T25_LOW_ROOF)
		if T25_LOW_BAYS[k]:
			kit_ribbon(c - 2.35, c + 2.35, g + 3.2, 4.0, 1.57, T25_FRAME, T25_LOW_GLASS)
			kit_ribbon(c - 2.35, c + 2.35, g + 0.3, 2.6, 1.57, T25_FRAME, T25_LOW_GLASS.darkened(0.15))
		else:
			kit_ribbon(c - 2.35, c + 2.35, g + 4.2, 3.0, 1.57, T25_FRAME, T25_LOW_GLASS)
			kit_ribbon(c - 1.6, c + 1.6, g + 0.3, 2.2, 1.6, T25_FRAME, T25_LOW_GLASS.darkened(0.15))
			kit_canopy(c, g + 3.1, 2.2, 1.9, T25_LOW_AWNING, T25_LOW_WALL)
	for k in T25_LOW_BAYS.size() + 1:
		var c := clampf(bay * k, 0.55, long - 0.55)
		kit_proud_block(c - 0.5, c + 0.5, 0.6, g - 0.4, g + 1.7, T25_LOW_FOOT, 0)
		kit_proud_block(c - 0.5, c + 0.5, 0.6, g + 1.7, g + T25_LOW_EAVE, T25_WHITE, 0)
	# the yard side: one long strip of glass under the eave; three dark slots low on the south end
	var back := kit_front_out(nw, sw, -out)
	kit_ribbon(2.0, back - 2.0, g + 4.4, 2.4, 2.4, T25_FRAME, T25_LOW_GLASS)
	var south := kit_front_out(sw, se, e)
	for k in 3:
		_kquad(0.3, south - 0.3, g + 0.7 + 0.8 * k, g + 1.1 + 0.8 * k, 0.03, T25_FRAME)
	var north := kit_front_out(nw, ne, -e)
	kit_ribbon(1.5, north - 1.5, g + 4.4, 2.4, 1.9, T25_FRAME, T25_LOW_GLASS)
	# the white lift house across the roof, its chillers, and the stair tower by the bridge
	var at := func(s: float, d: float) -> Vector2: return ne + e * s - out * d
	var roof := g + T25_LOW_ROOF
	var house := kit_ccw(PackedVector2Array([at.call(38.0, 1.2), at.call(52.0, 1.2), at.call(52.0, 9.0), at.call(48.0, 9.0), at.call(48.0, 14.0), at.call(38.0, 14.0)]))
	_prism(house, roof - 0.1, roof + 3.2, T25_LOW_WALL, T25_WHITE, M_STONE, M_STONE)
	_parapet(house, roof + 3.2, 0.3, T25_WHITE)
	_prism(kit_ccw(PackedVector2Array([at.call(48.4, 9.6), at.call(51.6, 9.6), at.call(51.6, 13.4), at.call(48.4, 13.4)])), roof - 0.1, roof + 1.8, T25_PLANT, T25_PLANT, M_STONE, M_STONE)
	_t25_fans(func(s: float, t: float) -> Vector2: return at.call(48.4 + 3.2 * s, 9.6 + 3.8 * t), 3, roof + 1.84)
	var stair := kit_ccw(PackedVector2Array([Vector2(-2843.4, 330.2), Vector2(-2849.4, 328.3), Vector2(-2847.7, 322.5), Vector2(-2841.7, 324.4)]))
	_prism(stair, g - 0.6, roof + 2.4, T25_LOW_WALL, T25_LOW_FELT, M_STONE, M_STONE)
	_parapet(stair, roof + 2.4, 0.4, T25_WHITE)
	# the glazed corner between the yard side and the bridge to the tall office
	var hall := kit_ccw(PackedVector2Array([Vector2(-2847.6, 298.8), Vector2(-2853.8, 317.4), Vector2(-2845.4, 320.2), Vector2(-2843.0, 322.0), Vector2(-2844.0, 316.0)]))
	_prism(hall, g - 0.6, g + 4.0, T25_LOW_GLASS, T25_LOW_GLASS.lightened(0.08), M_GLASS, M_STONE)
	var bridge := kit_ccw(PackedVector2Array([Vector2(-2857.2, 317.0), Vector2(-2853.7, 317.9), Vector2(-2845.6, 320.4), Vector2(-2846.4, 323.0), Vector2(-2856.6, 320.4)]))
	_prism(bridge, g + 0.0, g + 4.3, T25_LOW_WALL, T25_WHITE, M_STONE, M_STONE)
	_collide(ring)
	_collide(hall)
	_collide(bridge)
	_collide(stair)
