extends "res://scripts/landmarks/shared.gd"
## The two apartment blocks across Leszczyńska from Elektrownia Powiśle and the private garden lane
## between them: Wybrzeże Kościuszkowskie 45 (three pavilions of long balconies) and Leszczyńska 4
## (pale limestone round a court). The landing frame of the helicopter reel (F, 2026-12-23).
## Shapes from the 3D view and the measured roofs, fronts from street photos of June and September
## 2026 (docs/landmarks/specs/wk_blocks_a.md). Each house is drawn in its
## own plan frame: s along the street it is named for, t across it; heights are metres over its
## lowest ground.
const LZ_CLEAR := Color(0, 0, 0, 0)
const LZ_GLASS := Color("#4a5a64")
const LZ_RAIL := Color("#7fb3bd")
const LZ_FRAME := Color("#3a3230")
const LZ_VENT := Color("#4b4f54")
const LZ_ALU := Color("#b9bfc4")
const LZ_GREENS: Array[Color] = [Color("#3f6b35"), Color("#55803c"), Color("#8fa53a"), Color("#48703f"), Color("#d9b83a")]

# --- Wybrzeże Kościuszkowskie 45: s from Leszczyńska north, t from the lane to the river street ---
const K45_O := Vector2(235.3, -813.0)
const K45_A := Vector2(-0.61698, -0.78698)
const K45_STONE := Color("#d9d5cb")
const K45_SLAB := Color("#e2dfd7")
const K45_WINE := Color("#8c2f33")
const K45_BRICK := Color("#8b8278")
const K45_SHOP := Color("#4c4f54")
const K45_DECK := Color("#8d9094")
const K45_RIM := Color("#c9cdd0")
## Floor of the first flat and the height of a storey: a shop floor, five storeys of flats.
const K45_FIRST := 4.4
const K45_STOREY := 3.65
const K45_FLATS := 5
const K45_TOP := 23.2
const K45_RIM_TOP := 24.1
const K45_LINK_TOP := 13.0
## The pavilions: [first s, last s]. The first starts on a slant, along Leszczyńska; the last ends on one.
const K45_PAVILIONS: Array[Vector2] = [Vector2(0.0, 29.9), Vector2(47.1, 77.2), Vector2(94.3, 128.6)]
## The low links between them: [first s, last s].
const K45_LINKS: Array[Vector2] = [Vector2(29.9, 47.1), Vector2(77.2, 94.3)]
## Balcony edge and flat wall on the lane side, then flat wall and balcony edge on the river side.
const K45_T := [0.8, 3.0, 21.6, 23.7]
## Rooms that hang out over the links from the third floor: [s from, s to, t from, t to].
const K45_BOXES := [[29.8, 33.3, 8.75, 15.4], [44.0, 47.2, 9.6, 15.0], [77.1, 80.7, 6.3, 14.2], [90.8, 94.4, 6.3, 15.4]]

# --- Leszczyńska 4: s from the lane west along Leszczyńska, t into the block ---
const L4_O := Vector2(212.4, -800.8)
const L4_A := Vector2(-0.88, 0.47499)
const L4_STONE := Color("#d6d3cb")
const L4_DARK := Color("#6b6059")
const L4_ROOF := Color("#b9c6cd")
const L4_EDGE := Color("#f2f5f6")
const L4_FIRST := 3.8
const L4_STOREY := 3.0
const L4_TOP := 25.0
const L4_LINK_TOP := 19.0
## The storey that stands back as a dark band behind a glass rail, counted from the first flat.
const L4_BAND := 4
const L4_MAIN: Array[Vector2] = [Vector2(87.7, 1.9), Vector2(0.0, 0.0), Vector2(10.4, 57.4), Vector2(62.4, 58.0), Vector2(62.0, 43.6),
		Vector2(23.3, 47.0), Vector2(20.5, 34.3), Vector2(17.2, 12.6), Vector2(24.5, 15.2), Vector2(74.3, 16.5), Vector2(74.6, 24.2), Vector2(88.4, 23.6)]
const L4_LINK: Array[Vector2] = [Vector2(10.4, 57.4), Vector2(11.0, 71.9), Vector2(25.3, 71.9), Vector2(24.8, 57.6)]
const L4_NORTH: Array[Vector2] = [Vector2(11.0, 71.9), Vector2(12.7, 127.8), Vector2(27.8, 128.2), Vector2(26.5, 95.8), Vector2(46.6, 97.6),
		Vector2(46.1, 82.5), Vector2(25.7, 83.0), Vector2(25.3, 71.9)]


const WK_RINGS := {
	"wk_blocks_a": Vector2(233.7, -850.0),
	"wk_blocks_b": Vector2(191.1, -789.9),
}
## The street front of wk_blocks_a: u runs from its south-east end to its north-west end, v out to the street.
const WK_A_FROM := Vector2(255.3, -822.6)
const WK_A_TO := Vector2(176.1, -925.3)
## SYRENKA, the ice-cream café (F, 2026-12-11, v4 pin 4: "a little café and people queue for ice cream"),
## in the NW block's ground floor on the Wybrzeże front: its span along the front (u, the block's own),
## the serving hatch at shared.gd WK_LODY_U. A parody of a Warsaw mermaid's name; the pavement tables.
const WK_LODY_U0 := 104.6
const WK_LODY_U1 := 119.0
const WK_LODY_PINK := Color("#e8a0b4")
const WK_LODY_MINT := Color("#9ed6c0")
const WK_LODY_CREAM := Color("#f3e9dc")
const WK_LODY_BOARD := Color("#2c3a34")
## Table spots: u, v (the front's local metres, v out to the street).
const WK_LODY_TABLES := [[121.0, 2.5], [124.4, 2.9], [127.6, 2.4]]


func _find_wk_blocks() -> void:
	var rings := {}
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6 or not str(building.get("name", "")).is_empty():
			continue
		var first := Vector2(points[0], points[1])
		if WK_RINGS.values().has(first):
			rings[first] = _pts(points)
	for key: String in WK_RINGS:
		if not rings.has(WK_RINGS[key]):
			continue
		var parts: Array[PackedVector2Array] = [rings[WK_RINGS[key]]]
		_add_site(key, parts.duplicate())
		sites[-1]["parts"] = parts
		# Balconies, eaves and the garden lane's plants stand past the mapped outline.
		sites[-1]["box"] = sites[-1]["box"].grow(2.0)


# --- parts both houses use ---

## A plan point of the house whose frame is `origin`, `axis`.
func _lz(origin: Vector2, axis: Vector2, s: float, t: float) -> Vector2:
	return origin + axis * s + Vector2(-axis.y, axis.x) * t


func _lz_ring(origin: Vector2, axis: Vector2, points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in points:
		out.append(_lz(origin, axis, p.x, p.y))
	return out


## Dark vents, fans and boxes on a roof: [s, t, half length, half depth, height] each, in the frame.
func _lz_vents(origin: Vector2, axis: Vector2, y: float, rows: Array) -> void:
	_o = origin
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	for row: Array in rows:
		_lbox(row[0], row[1], row[2], row[3], y, y + float(row[4]), LZ_VENT, M_STONE, LZ_VENT.lightened(0.14))


## A clipped shrub or a round treetop: six sides, wide at the belly. `at` is its foot.
func _lz_shrub(at: Vector3, r: float, h: float, tone: int) -> void:
	var col := LZ_GREENS[tone if tone == 4 else tone % 4]
	var c := Vector2(at.x, at.z)
	var turn := _hash01(at.x, at.z) * 1.2
	var low := PackedVector2Array()
	var mid := PackedVector2Array()
	var top := PackedVector2Array()
	for k in 6:
		var d := Vector2.from_angle(turn + TAU * k / 6.0)
		low.append(c + d * r * 0.72)
		mid.append(c + d * r)
		top.append(c + d * r * 0.5)
	_frustum(low, at.y, mid, at.y + h * 0.45, col.darkened(0.12), LZ_CLEAR)
	_frustum(mid, at.y + h * 0.45, top, at.y + h, col, col.lightened(0.10))


## A clipped hedge along a plan line, `w` deep and `h` high, its foot on the ground.
func _lz_hedge(from: Vector2, to: Vector2, w: float, h: float, tone: int) -> void:
	var along := (to - from).normalized()
	var side := Vector2(-along.y, along.x) * w * 0.5
	var ring := PackedVector2Array([from - side, to - side, to + side, from + side])
	var y := _ground_under(ring)
	var col := LZ_GREENS[tone % 4]
	_prism(ring, y - 0.2, y + h, col, col.lightened(0.09), M_STONE, M_STONE)
	_collide_low(ring, h)


## Plants in a trough along a terrace edge: from s0 to s1 at t, on the floor at y.
func _lz_trough(origin: Vector2, axis: Vector2, s0: float, s1: float, t: float, y: float, seed_: int) -> void:
	_o = origin
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	_kbox(s0, s1, t - 0.28, t + 0.28, y, y + 0.55, Color("#77706a"))
	var n := maxi(1, roundi((s1 - s0) / 1.25))
	for k in n:
		var at := _w(lerpf(s0, s1, (float(k) + 0.5) / n), t)
		var pick := _hash01(float(k) + seed_, s0)
		_lz_shrub(Vector3(at.x, y + 0.5, at.y), 0.45 + pick * 0.25, 0.7 + pick * 1.1, k + seed_)


# --- Wybrzeże Kościuszkowskie 45 ---

## Where pavilion `i` begins and ends at `t`: the south one's end follows Leszczyńska, the north one's Lipowa.
func _k45_end(i: int, last: bool, t: float) -> float:
	if i == 0 and not last:
		return lerpf(-0.2, -4.8, (t - 1.0) / 20.7)
	if i == 2 and last:
		return lerpf(129.0, 124.9, t / 22.7)
	return K45_PAVILIONS[i].y if last else K45_PAVILIONS[i].x


## Pavilion `i` as plan corners (s, t), `lane` and `river` its long sides, `in0` and `in1` metres in from its ends.
func _k45_ring(i: int, lane := 0.8, river := 23.7, in0 := 0.0, in1 := 0.0) -> Array[Vector2]:
	return [Vector2(_k45_end(i, false, river) + in0, river), Vector2(_k45_end(i, true, river) - in1, river),
			Vector2(_k45_end(i, true, lane) - in1, lane), Vector2(_k45_end(i, false, lane) + in0, lane)]


func _k45_plan(points: Array) -> PackedVector2Array:
	return _lz_ring(K45_O, K45_A, points)


func _build_wk_blocks_a(site: Dictionary) -> void:
	kit_reel_site("wk_blocks_a")
	_g = _ground_under(site["parts"][0])
	for i in K45_PAVILIONS.size():
		_k45_pavilion(i)
	for i in K45_LINKS.size():
		_k45_link(i)
	for i in K45_BOXES.size():
		_k45_box(i)
	_wk_a_lodziarnia()
	_lz_garden()
	kit_reel_site("")


func _k45_pavilion(i: int) -> void:
	var g := _g
	var top := g + K45_FIRST + K45_STOREY * (K45_FLATS - 1)
	# The body: a dark shop floor, wine-red walls behind the balconies, a top storey that stands back all round.
	var foot := _k45_plan(_k45_ring(i, 2.6, 22.3, 0.3, 0.3))
	_prism(foot, g - 0.8, g + K45_FIRST, K45_STONE, LZ_CLEAR, M_STONE, M_STONE)
	_prism(_k45_plan(_k45_ring(i, K45_T[1], K45_T[2], 0.3, 0.3)), g + K45_FIRST - 0.2, top, K45_WINE, LZ_CLEAR, M_STONE, M_STONE)
	_prism(_k45_plan(_k45_ring(i, 4.6, 20.2, 2.4, 2.4)), top, g + K45_TOP, K45_WINE, LZ_CLEAR, M_STONE, M_STONE)
	_collide(_k45_plan(_k45_ring(i, 0.8, 23.4)))
	for floor_ in K45_FLATS:
		_k45_floor(i, floor_)
	_k45_ends(i)
	_k45_ground(i)
	_k45_roof(i)


## One storey's slabs, rails, posts and windows on the two long sides.
func _k45_floor(i: int, floor_: int) -> void:
	var y := _g + K45_FIRST + K45_STOREY * floor_
	var high := floor_ == K45_FLATS - 1
	var slab := _k45_plan(_k45_ring(i))
	_prism(slab, y - 0.3, y, K45_SLAB, K45_DECK.lightened(0.1) if high else LZ_CLEAR, M_STONE, M_STONE)
	_soffit(slab, y - 0.3, K45_SLAB.darkened(0.42))
	if not high:
		# The walkable strip of each balcony, seen from above between the slabs.
		_strip(_k45_plan(_k45_ring(i, K45_T[1], K45_T[2], 0.3, 0.3)), slab, y, K45_SLAB.darkened(0.22))
	for river: bool in [false, true]:
		var edge: float = K45_T[3] if river else K45_T[0]
		var from := _k45_end(i, not river, edge)
		var to := _k45_end(i, river, edge)
		var width := kit_front(_lz(K45_O, K45_A, from, edge), _lz(K45_O, K45_A, to, edge))
		kit_night("flats_warm")
		# The rail: pale glass under an aluminium line, all along the slab.
		_kquad(0.0, width, y, y + 1.0, -0.06, LZ_RAIL)
		_kquad(0.0, width, y + 1.0, y + 1.07, -0.03, LZ_ALU)
		kit_front(_lz(K45_O, K45_A, to, edge), _lz(K45_O, K45_A, from, edge))
		_kquad(0.0, width, y, y + 1.03, 0.1, LZ_RAIL.darkened(0.12))
		kit_front(_lz(K45_O, K45_A, from, edge), _lz(K45_O, K45_A, to, edge))
		kit_night("flats_warm")
		var deep: float = (3.5 if river else 3.8) if high else (2.1 if river else 2.2)
		var lead := 3.2 if high else 1.0
		kit_face(-deep)
		var bays := maxi(4, roundi((width - lead * 2.0) / 4.1))
		var bay := (width - lead * 2.0) / bays
		for k in bays:
			var u := lead + bay * (float(k) + 0.5)
			var wide := (k + floor_ + i) % 3 != 1
			kit_reel_tag("river" if river else "lane", floor_ + 1, k + i * 10)
			kit_home_window(u - 0.35, y + 0.08, 2.65, 1.35 if wide else 0.85, [1, 1, 1] if wide else [1, 1], LZ_FRAME, LZ_GLASS)
			# A pale stone panel beside each window breaks the wine wall as on the photos.
			if (k + floor_) % 2 == 0:
				_kquad(u + bay * 0.5 - 0.62, u + bay * 0.5 - 0.06, y, y + K45_STOREY - 0.38, -deep + 0.04, K45_STONE)
		kit_face(0.0)
		if high:
			continue
		# Stone cross-walls part the balconies of neighbouring flats.
		for part: float in [0.352, 0.462] if i == 0 else [0.345, 0.45, 0.72]:
			var u := width * (1.0 - part if river else part)
			_kbox(u - 0.16, u + 0.16, -deep, 0.0, y, y + K45_STOREY - 0.38, K45_STONE)


## The end walls: a blank pale limestone screen with one column of small windows, as wide as the
## balconies, up to the terrace; on Leszczyńska the stone and the wine-red storeys take turns.
func _k45_ends(i: int) -> void:
	var g := _g
	var terrace := g + K45_FIRST + K45_STOREY * (K45_FLATS - 1)
	for last: bool in [false, true]:
		var a := _lz(K45_O, K45_A, _k45_end(i, last, K45_T[0] if not last else K45_T[3]), K45_T[0] if not last else K45_T[3])
		var b := _lz(K45_O, K45_A, _k45_end(i, last, K45_T[3] if not last else K45_T[0]), K45_T[3] if not last else K45_T[0])
		var width := kit_front(a, b)
		kit_night("flats_warm")
		var face := "south" if not last else "north"
		if i == 0 and not last:
			_k45_leszczynska(width)
			continue
		_kbox(0.0, width, -0.5, 0.02, g - 0.6, terrace + 1.05, K45_STONE)
		kit_face(0.02)
		for floor_ in K45_FLATS - 1:
			var y := g + K45_FIRST + K45_STOREY * floor_
			kit_reel_tag(face, floor_ + 1, i * 10)
			kit_home_window(width * (0.84 if last else 0.16), y + 0.5, 1.9, 0.55, [1], LZ_FRAME, LZ_GLASS)
			if floor_ > 1:
				kit_reel_tag(face, floor_ + 1, i * 10 + 1)
				kit_home_window(width * (0.30 if last else 0.70), y + 0.5, 1.9, 0.75, [1, 1], LZ_FRAME, LZ_GLASS)
			kit_joints(0.3, width - 0.3, y - 0.2, y - 0.14, width, 1.0, K45_STONE)
		kit_face(0.0)
		kit_front(b, a)
		_kquad(0.0, width, terrace, terrace + 1.05, 0.54, K45_STONE.darkened(0.12))
		kit_front(a, b)
		# The top storey's end, behind the terrace.
		kit_face(-1.88)
		for k in 3:
			kit_reel_tag(face, K45_FLATS, i * 10 + k)
			kit_home_window(width * (0.32 + 0.18 * k), terrace + 0.1, 2.6, 1.1, [1, 1], LZ_FRAME, LZ_GLASS)
		kit_face(0.0)


## The front on Leszczyńska: a blank stone ground floor with the garage and the house's name, then
## stone storeys with French windows over wine-red ones that stand back behind glass.
func _k45_leszczynska(width: float) -> void:
	var g := _g
	_kbox(0.0, width, -0.6, 0.02, g - 0.6, g + K45_FIRST - 0.05, K45_STONE)
	kit_reel_tag("garage", 0, 0)
	_kquad(5.6, 11.4, g - 0.1, g + 3.2, 0.05, Color("#17181b"))
	_kbox(5.3, 5.6, 0.0, 0.18, g - 0.2, g + 3.45, K45_STONE.darkened(0.2))
	_kbox(11.4, 11.7, 0.0, 0.18, g - 0.2, g + 3.45, K45_STONE.darkened(0.2))
	_kbox(5.3, 11.7, 0.0, 0.18, g + 3.2, g + 3.45, K45_STONE.darkened(0.2))
	_kquad(5.7, 11.3, g + 2.55, g + 3.05, 0.08, Color("#3a3d42"))
	_kquad(6.2, 7.6, g + 2.68, g + 2.92, 0.10, Color("#e9e6dc"), M_PAVILION)
	for slat in 6:
		_kquad(3.4, 4.8, g + 2.5 + slat * 0.22, g + 2.6 + slat * 0.22, 0.05, K45_STONE.darkened(0.35))
	kit_face(0.04)
	kit_letters("WYBRZEŻE 45", 16.6, g + 2.7, 0.42, Color("#4b4d52"), M_STONE, true)
	kit_face(0.0)
	for floor_ in K45_FLATS - 1:
		var y := g + K45_FIRST + K45_STOREY * floor_
		if floor_ % 2 == 0:
			# Wine-red, a step back, behind the slab's glass.
			_kquad(0.0, width, y, y + 1.0, -0.06, LZ_RAIL)
			_kquad(0.0, width, y + 1.0, y + 1.07, -0.03, LZ_ALU)
			kit_face(-0.3)
			for k in 5:
				kit_reel_tag("south", floor_ + 1, k)
				kit_home_window(width * (0.14 + 0.18 * k), y + 0.08, 2.65, 1.05, [1, 1], LZ_FRAME, LZ_GLASS)
			kit_face(0.0)
			continue
		_kbox(2.6, width, -0.5, 0.06, y - 0.02, y + K45_STOREY - 0.36, K45_STONE)
		kit_face(0.06)
		for k in 5:
			kit_reel_tag("south", floor_ + 1, k)
			kit_french_balcony_glass(4.6 + (width - 6.4) * k / 4.0, y + 0.25, 2.5, 0.8, LZ_FRAME, LZ_RAIL)
		kit_face(0.0)
	var terrace := g + K45_FIRST + K45_STOREY * (K45_FLATS - 1)
	_kquad(0.0, width, terrace, terrace + 1.0, -0.06, LZ_RAIL)
	_kquad(0.0, width, terrace + 1.0, terrace + 1.07, -0.03, LZ_ALU)
	kit_face(-2.05)
	for k in 5:
		kit_reel_tag("south", K45_FLATS, k)
		kit_home_window(width * (0.24 + 0.13 * k), terrace + 0.1, 2.6, 1.1, [1, 1], LZ_FRAME, LZ_GLASS)
	kit_face(0.0)


## Ground floor: lit shops in dark stone on the river street, flats with hedged patios on the lane.
func _k45_ground(i: int) -> void:
	var g := _g
	var t := 22.3
	var width := kit_front(_lz(K45_O, K45_A, _k45_end(i, false, t) + 0.3, t), _lz(K45_O, K45_A, _k45_end(i, true, t) - 0.3, t))
	kit_night("retail_podium")
	_kquad(0.0, width, g - 0.6, g + 4.0, 0.03, K45_SHOP)
	kit_face(0.03)
	kit_reel_tag("shops", 0, i)
	if i == 2:
		# SYRENKA, the ice-cream café, takes its own stretch of this front (`_wk_a_lodziarnia`).
		kit_shop_band(0.8, 4.9, g + 0.35, g + 3.2, 4.1, Color("#58707c"))
		kit_shop_band(20.0, width - 0.8, g + 0.35, g + 3.2, 4.2, Color("#58707c"))
	else:
		kit_shop_band(0.8, width - 0.8, g + 0.35, g + 3.2, 4.2, Color("#58707c"))
	kit_face(0.0)
	var lane := 2.6
	width = kit_front(_lz(K45_O, K45_A, _k45_end(i, true, lane) - 0.3, lane), _lz(K45_O, K45_A, _k45_end(i, false, lane) + 0.3, lane))
	kit_night("flats_warm")
	for k in 6:
		kit_reel_tag("lane", 0, k + i * 10)
		kit_home_window(width * (float(k) + 0.5) / 6.0, g + 0.45, 2.7, 1.45, [1, 1, 1], LZ_FRAME, LZ_GLASS)


## The roof: a wide pale metal border falling to a sunk grey deck, a long rooflight, vents and boxes,
## and the planted terrace of the top flats under its edge.
func _k45_roof(i: int) -> void:
	var g := _g
	var y := g + K45_TOP
	var span := K45_PAVILIONS[i]
	var outer := _k45_plan(_k45_ring(i, 1.0, 23.4, 0.1, 0.1))
	var inner := _k45_plan(_k45_ring(i, 3.6, 20.9, 2.6, 2.6))
	_prism(outer, y - 0.35, g + K45_RIM_TOP, K45_RIM, LZ_CLEAR, M_STONE, M_STONE)
	_soffit(outer, y - 0.35, K45_SLAB.darkened(0.35))
	_strip(inner, outer, g + K45_RIM_TOP, K45_RIM)
	var n := inner.size()
	for k in n:
		var j := (k + 1) % n
		_wall(inner[j], inner[k], y - 0.2, g + K45_RIM_TOP, -_out(inner, inner[k], inner[j]), K45_RIM.darkened(0.28))
	_mode = M_STONE
	_cap(inner, y - 0.2, K45_DECK)
	var mid := (span.x + span.y) * 0.5
	# A second border inside, where the deck steps down again.
	_o = K45_O
	_a = K45_A
	_b = Vector2(-K45_A.y, K45_A.x)
	for line: Array in [[span.x + 5.0, span.y - 5.0, 6.2, 6.5], [span.x + 5.0, span.y - 5.0, 17.9, 18.2]]:
		_kbox(line[0], line[1], line[2], line[3], y - 0.2, y - 0.02, K45_DECK.lightened(0.18))
	kit_rooflight(PackedVector2Array([_lz(K45_O, K45_A, mid - 5.5, 12.4), _lz(K45_O, K45_A, mid + 5.5, 12.4)]), y - 0.15, 1.25, 0.6, 1.1,
			Color("#7fa3bb"), Color("#d4d9dc"))
	var rows: Array = []
	for k in 13:
		var a := _hash01(float(k) * 2.31 + i, 4.7)
		var b := _hash01(7.9, float(k) * 1.73 + i)
		var s := span.x + 5.5 + (span.y - span.x - 11.0) * (float(k) + 0.3 + a * 0.4) / 13.0
		var t := 8.6 if k % 2 == 0 else 15.6
		rows.append([s, t + (b - 0.5) * 3.0, 0.45 + a * 0.9, 0.35 + b * 0.5, 0.7 + b * 1.0])
	_lz_vents(K45_O, K45_A, y - 0.2, rows)
	var floor_ := g + K45_FIRST + K45_STOREY * (K45_FLATS - 1)
	_lz_trough(K45_O, K45_A, span.x + 1.6, span.y - 1.6, 1.55, floor_, i * 5)
	_lz_trough(K45_O, K45_A, span.x + 3.0, span.x + 12.0, 22.9, floor_, i * 5 + 2)
	_lz_trough(K45_O, K45_A, span.y - 9.0, span.y - 2.0, 22.9, floor_, i * 5 + 3)


## A link: three storeys of grey brick set well back, a roof garden behind glass on top.
func _k45_link(i: int) -> void:
	var g := _g
	var span := K45_LINKS[i]
	var ring := _k45_plan([Vector2(span.x, 21.3), Vector2(span.y, 21.3), Vector2(span.y, 8.8), Vector2(span.x, 8.8)])
	_prism(ring, g - 0.8, g + K45_LINK_TOP, K45_BRICK, Color("#9a9184"), M_STONE, M_STONE)
	_collide(ring)
	kit_terrace_rail(ring, g + K45_LINK_TOP, 1.05, LZ_RAIL, LZ_ALU, 0.15)
	for river: bool in [false, true]:
		var t := 21.3 if river else 8.8
		var from := span.x if river else span.y
		var width := kit_front(_lz(K45_O, K45_A, from, t), _lz(K45_O, K45_A, span.y if river else span.x, t))
		kit_night("flats_warm")
		for row in 4:
			for k in 5:
				var u := width * (float(k) + 0.5) / 5.0 + (0.35 if (row + k) % 2 == 0 else -0.35)
				kit_reel_tag("link_river" if river else "link_lane", row, k + i * 10)
				if (row + k * 2) % 5 == 3 and row > 0:
					kit_balcony_run(u - 1.2, u + 1.2, g + 0.9 + row * 3.05, Rail.GLASS, LZ_RAIL, K45_BRICK.darkened(0.2), 1.0)
				kit_home_window(u, g + 0.95 + row * 3.05, 2.1, 0.8, [1, 1], K45_BRICK.darkened(0.5), LZ_GLASS)
	# The roof garden: a lawn, troughs of shrubs, a timber deck with a table under a sail.
	_o = K45_O
	_a = K45_A
	_b = Vector2(-K45_A.y, K45_A.x)
	var y := g + K45_LINK_TOP
	_kbox(span.x + 3.8, span.x + 9.2, 15.8, 20.6, y - 0.05, y + 0.12, LZ_GREENS[1])
	_kbox(span.x + 9.8, span.y - 3.6, 15.6, 20.6, y - 0.05, y + 0.10, Color("#a07a55"))
	_kbox(span.x + 11.0, span.x + 12.6, 17.2, 18.2, y + 0.7, y + 0.78, Color("#e9e4d8"))
	var sail := [_w(span.x + 9.6, 16.0), _w(span.y - 3.8, 16.6), _w(span.y - 4.4, 20.4), _w(span.x + 10.2, 19.8)]
	_two_sided(Vector3(sail[0].x, y + 2.7, sail[0].y), Vector3(sail[1].x, y + 2.3, sail[1].y),
			Vector3(sail[2].x, y + 2.9, sail[2].y), Vector3(sail[3].x, y + 2.2, sail[3].y), Color("#efe9dc"))
	_lz_trough(K45_O, K45_A, span.x + 3.8, span.y - 3.6, 9.6, y, i * 7 + 1)
	_lz_trough(K45_O, K45_A, span.x + 0.6, span.y - 0.6, 21.0, y, i * 7 + 4)


## A room of pale stone that hangs over a link from the pavilion beside it.
func _k45_box(i: int) -> void:
	var g := _g
	var box: Array = K45_BOXES[i]
	var y0 := g + K45_FIRST + K45_STOREY * 3 - 0.3
	var y1 := y0 + 4.6
	_o = K45_O
	_a = K45_A
	_b = Vector2(-K45_A.y, K45_A.x)
	_kbox(box[0], box[1], box[2], box[3], y0, y1, K45_STONE)
	_soffit(_lrect(Rect2(box[0], box[2], float(box[1]) - float(box[0]), float(box[3]) - float(box[2]))), y0 - 0.04, K45_STONE.darkened(0.45))
	var width := kit_front(_lz(K45_O, K45_A, box[1], box[2]), _lz(K45_O, K45_A, box[0], box[2]))
	kit_night("flats_warm")
	kit_reel_tag("box", 4, i)
	kit_home_window(width * 0.5, y0 + 0.9, 2.6, 1.1, [1, 1], LZ_FRAME, LZ_GLASS)


## The café's front on the NW block (kit frame of the street front, u along it, v out): glass with the
## shop light, a serving hatch with a shelf, a door, a pink fascia carrying the neon name, a striped
## awning 1.5 m out over the queue's place, a menu board on the pavement and three small tables with
## two chairs each, every one on its own ground sample (the embankment street slopes).
func _wk_a_lodziarnia() -> void:
	kit_front(WK_A_FROM, WK_A_TO)
	kit_face(0.0)
	_mode = M_STONE
	var y0 := _g + 0.5
	kit_shop_band(WK_LODY_U0 + 0.6, WK_LODY_U + -1.4, y0, _g + 2.9, 3.2, PAL_GLASS_DARK, 1.0)
	# the hatch: a lit opening with a shelf, a pink frame
	kit_shop_bay(WK_LODY_U, _g + 1.1, _g + 2.7, 1.0, WK_LODY_PINK, Color("#f2c88a"))
	_kbox(WK_LODY_U - 1.1, WK_LODY_U + 1.1, 0.0, 0.45, _g + 1.05, _g + 1.15, WK_LODY_CREAM)
	kit_door(WK_LODY_U + 2.3, y0, 2.3, 0.55, WK_LODY_PINK, WK_LODY_MINT.darkened(0.3))
	kit_shop_band(WK_LODY_U + 3.4, WK_LODY_U1 - 0.6, y0, _g + 2.9, 3.2, PAL_GLASS_DARK, 1.0)
	# the fascia and its neon name
	_kbox(WK_LODY_U0, WK_LODY_U1, 0.0, 0.3, _g + 3.0, _g + 3.55, WK_LODY_PINK)
	var sign_at := _w((WK_LODY_U0 + WK_LODY_U1) * 0.5, 0.36)
	signs.append(["SYRENKA", Vector3(sign_at.x, _g + 3.27, sign_at.y), Vector3(_b.x, 0.0, _b.y), 0.32, Color(1.0, 0.92, 0.95)])
	# the awning: a stripe every 0.9 m, pink and cream, sloping out and down, a valance on its edge
	var n := Vector3(_b.x * 0.5, 0.87, _b.y * 0.5)
	var stripes := roundi((WK_LODY_U1 - WK_LODY_U0) / 0.9)
	var sw := (WK_LODY_U1 - WK_LODY_U0) / float(stripes)
	for k in stripes:
		var ua := WK_LODY_U0 + sw * k
		var ub := ua + sw
		var col := WK_LODY_PINK if k % 2 == 0 else WK_LODY_CREAM
		var a := _w(ua, 0.3)
		var b := _w(ub, 0.3)
		var c := _w(ub, 1.5)
		var d := _w(ua, 1.5)
		_quad(Vector3(a.x, _g + 3.0, a.y), Vector3(b.x, _g + 3.0, b.y), Vector3(c.x, _g + 2.5, c.y), Vector3(d.x, _g + 2.5, d.y), n, col)
		_kquad(ua, ub, _g + 2.25, _g + 2.5, 1.5, col.darkened(0.06))
	# the menu board on the pavement (an A-frame's one face: dark board, three scoops, the word)
	var bu := WK_LODY_U1 + 0.9
	var bp := _w(bu, 1.5)
	var by: float = map.terrain_height(bp.x, bp.y)
	_kbox(bu - 0.4, bu + 0.4, 1.42, 1.58, by + 0.05, by + 1.05, WK_LODY_BOARD)
	_kbox(bu - 0.44, bu + 0.44, 1.38, 1.6, by, by + 0.05, WK_LODY_PINK.darkened(0.3))
	kit_face(1.58)
	kit_letters("LODY", bu, by + 0.7, 0.2, WK_LODY_CREAM)
	for k in 3:
		_kbox(bu - 0.24 + 0.24 * k, bu - 0.12 + 0.24 * k, 1.58, 1.64, by + 0.3, by + 0.42,
				[WK_LODY_PINK, WK_LODY_MINT, Color("#f2d27a")][k])
	kit_face(0.0)
	# the pavement tables: a round top on a post and two chairs facing it, each on its own ground
	for t: Array in WK_LODY_TABLES:
		var tp := _w(float(t[0]), float(t[1]))
		var ty: float = map.terrain_height(tp.x, tp.y)
		_prism(_circle(tp, 0.05, 4), ty, ty + 0.72, LZ_FRAME, Color(0, 0, 0, 0), M_STONE)
		_prism(_circle(tp, 0.46, 8), ty + 0.72, ty + 0.77, WK_LODY_CREAM, WK_LODY_CREAM, M_STONE, M_STONE)
		for side: float in [-1.0, 1.0]:
			var cp := tp + _a * side * 0.78
			var cy: float = map.terrain_height(cp.x, cp.y)
			var colour := WK_LODY_MINT if side < 0.0 else WK_LODY_PINK
			var seat := PackedVector2Array([cp - _a * 0.2 - _b * 0.2, cp + _a * 0.2 - _b * 0.2, cp + _a * 0.2 + _b * 0.2, cp - _a * 0.2 + _b * 0.2])
			_prism(seat, cy, cy + 0.45, colour.darkened(0.25), colour, M_STONE, M_STONE)
			var back := cp + _a * side * 0.2
			var bk := PackedVector2Array([back - _b * 0.2, back + _b * 0.2, back + _b * 0.2 + _a * side * 0.04, back - _b * 0.2 + _a * side * 0.04])
			_prism(kit_ccw(bk), cy + 0.45, cy + 0.9, colour, colour, M_STONE, M_STONE)


# --- Leszczyńska 4 ---

func _build_wk_blocks_b(_site: Dictionary) -> void:
	kit_reel_site("wk_blocks_b")
	var main := _lz_ring(L4_O, L4_A, L4_MAIN)
	var link := _lz_ring(L4_O, L4_A, L4_LINK)
	var north := _lz_ring(L4_O, L4_A, L4_NORTH)
	_g = _ground_under(main)
	_l4_block(main, L4_TOP)
	_l4_block(link, L4_LINK_TOP)
	_l4_block(north, L4_TOP)
	# Front by front: [ring, edge, face, first metre, last metre left bare, balconies on it].
	for row: Array in [[main, 0, "leszczynska", 1.2, 1.0, 1], [main, 1, "lane", 1.2, 0.8, 1], [main, 2, "yard_north", 14.8, 0.8, 0],
			[main, 3, "wing_west", 1.0, 1.0, 0], [main, 4, "court_north", 0.8, 1.4, 1], [main, 5, "court_east", 0.4, 0.4, 0],
			[main, 6, "court_east_2", 0.4, 0.8, 0], [main, 8, "court_south", 1.0, 1.0, 0],
			[main, 9, "court_west", 0.6, 0.6, 0], [main, 10, "court_west_2", 0.6, 0.6, 0],
			[north, 0, "lane_north", 0.8, 0.8, 1], [north, 1, "lipowa", 0.8, 0.8, 0], [north, 2, "north_west", 0.8, 0.8, 0],
			[north, 3, "wing_north", 0.8, 0.8, 0], [north, 4, "wing_end", 0.8, 0.8, 0], [north, 5, "wing_south", 0.8, 0.8, 1]]:
		_l4_front(row[0], row[1], row[2], row[3], row[4], row[5])
	_l4_link_front(link)
	# The main block's end over the lower link: its two top storeys have windows too.
	kit_front(main[2], main[3])
	kit_night("flats_warm")
	for row: int in [5, 6]:
		for k in 4:
			kit_reel_tag("over_link", row, k)
			kit_home_window(1.9 + 3.4 * k, _g + L4_FIRST + L4_STOREY * row + 0.3, 1.9, 0.7, [1, 1], LZ_FRAME, LZ_GLASS)
	_l4_gateway()
	_l4_roof()
	kit_reel_site("")


## A block of pale stone with a flat light roof behind a thin metal kerb.
func _l4_block(ring: PackedVector2Array, top: float) -> void:
	_prism(ring, _g - 0.8, _g + top - 0.3, L4_STONE, L4_ROOF, M_STONE, M_STONE)
	_collide(ring)
	var inner := _ring_out(ring, -0.55)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var out := _out(ring, ring[i], ring[j])
		_wall(ring[i], ring[j], _g + top - 0.3, _g + top + 0.15, out, L4_EDGE.darkened(0.1))
		_wall(inner[j], inner[i], _g + top - 0.3, _g + top + 0.15, -out, L4_EDGE.darkened(0.3))
	_strip(inner, ring, _g + top + 0.15, L4_EDGE)


## One front: French windows storey over storey, the dark set-back band behind a glass rail, two flush
## storeys over it, and glass balconies in the staggered order of the photos.
func _l4_front(ring: PackedVector2Array, side: int, face: String, from: float, bare: float, balconies: int) -> void:
	var g := _g
	var width := kit_front(ring[side], ring[(side + 1) % ring.size()])
	kit_night("flats_warm")
	var bays := maxi(1, roundi((width - from - bare) / 3.35))
	var bay := (width - from - bare) / bays
	var band := g + L4_FIRST + L4_STOREY * L4_BAND
	if face == "leszczynska":
		_kquad(0.0, 53.6, g - 0.5, g + 0.9, 0.05, Color("#8f8c86"))
		_kquad(64.8, width, g - 0.5, g + 0.9, 0.05, Color("#8f8c86"))
	else:
		_kquad(0.0, width, g - 0.5, g + 0.9, 0.05, Color("#8f8c86"))
	# The band: a dark strip round the house under a line of shade, its glass rail and stone ledge in front.
	_kquad(0.0, width, band, band + L4_STOREY - 0.1, 0.03, L4_DARK.darkened(0.35))
	_kquad(0.0, width, band + L4_STOREY - 0.45, band + L4_STOREY - 0.1, 0.2, Color("#26211f"))
	_kbox(0.0, width, 0.0, 0.42, band - 0.28, band, L4_STONE)
	_kquad(0.0, width, band, band + 0.95, 0.38, LZ_RAIL)
	_kquad(0.0, width, band + 0.95, band + 1.02, 0.41, LZ_ALU)
	for row in range(-1, 7):
		var y := g + L4_FIRST + L4_STOREY * row
		for k in bays:
			var gate := face == "leszczynska" and row < 1 and absf(from + bay * (k + 0.5) - 59.2) < 6.4
			if gate:
				continue
			var u := from + bay * (float(k) + 0.5)
			kit_reel_tag(face, row + 1, k)
			if row == -1:
				kit_home_window(u, g + 1.1, 1.9, 0.75, [1, 1], LZ_FRAME, LZ_GLASS)
				continue
			var slim := (k * 3 + row) % 4 == 2
			kit_face(0.06 if row == L4_BAND else 0.0)
			kit_home_window(u, y + 0.22, 2.35, 0.42 if slim else 0.86, [1] if slim else [1, 1], LZ_FRAME, LZ_GLASS)
			kit_face(0.0)
			if row == L4_BAND or slim:
				continue
			if balconies > 0 and (k * 2 + row * 3) % 5 == 1:
				kit_balcony_run(u - 1.45, u + 1.45, y + 0.12, Rail.GLASS, LZ_RAIL, L4_DARK, 1.35)
			else:
				_kquad(u - 0.9, u + 0.9, y + 0.22, y + 1.15, 0.13, LZ_RAIL)
				_kquad(u - 0.9, u + 0.9, y + 1.15, y + 1.2, 0.15, LZ_ALU)


## The low link on the lane: deep loggias in three columns under a terrace with plants.
func _l4_link_front(link: PackedVector2Array) -> void:
	var g := _g
	for side: int in [0, 2]:
		var width := kit_front(link[side], link[side + 1])
		kit_night("flats_warm")
		for row in 5:
			var y := g + L4_FIRST + L4_STOREY * row
			for k in 3:
				kit_reel_tag("link" if side == 0 else "link_court", row + 1, k)
				kit_loggia(width * (float(k) + 0.5) / 3.0, y, 2.6, 1.9, Rail.GLASS, LZ_RAIL, L4_DARK, LZ_GLASS)
	kit_terrace_rail(link, g + L4_LINK_TOP + 0.1, 0.95, LZ_RAIL, LZ_ALU, 0.4)
	_lz_trough(L4_O, L4_A, 13.2, 23.0, 60.0, g + L4_LINK_TOP - 0.3, 3)
	_lz_trough(L4_O, L4_A, 13.4, 23.4, 69.6, g + L4_LINK_TOP - 0.3, 6)


## The way into the court from Leszczyńska: a tall dark passage with a gate under a stack of loggias.
func _l4_gateway() -> void:
	var g := _g
	kit_front(_lz(L4_O, L4_A, 87.7, 1.9), _lz(L4_O, L4_A, 0.0, 0.0))
	kit_night("flats_warm")
	var u := 59.2
	_kbox(u - 5.4, u + 5.4, 0.0, 0.5, g + 6.4, g + L4_FIRST + L4_STOREY * L4_BAND, L4_DARK)
	_kquad(u - 5.4, u + 5.4, g - 0.4, g + 6.4, 0.1, Color("#1f1c1b"))
	for post: float in [-5.4, 5.05]:
		_kbox(u + post, u + post + 0.35, 0.0, 0.5, g - 0.4, g + 6.4, L4_DARK.lightened(0.12))
	kit_railing(u - 5.0, u + 5.0, g, g + 2.3, Color("#2b2c2e"), 0.32, 0.06)
	_kquad(u - 4.9, u + 4.9, g + 5.6, g + 5.8, 0.14, Color("#ffe0a8"), M_LAMP)
	kit_face(0.5)
	for row in 3:
		for k in 3:
			kit_reel_tag("gateway", row + 2, k)
			kit_loggia(u - 3.4 + 3.4 * k, g + 6.8 + L4_STOREY * row, 2.5, 1.45, Rail.GLASS, LZ_RAIL, L4_DARK.lightened(0.1), LZ_GLASS)
	kit_face(0.0)


## The roof's felt seams, about twenty dark vents and boxes in loose rows and a few larger units.
func _l4_roof() -> void:
	var y := _g + L4_TOP - 0.3
	_o = L4_O
	_a = L4_A
	_b = Vector2(-L4_A.y, L4_A.x)
	var seam := L4_ROOF.darkened(0.16)
	for s in range(24, 87, 8):
		_kbox(s - 0.12, s + 0.12, 2.2, 15.2 if s < 74 else 22.8, y, y + 0.05, seam)
	for t in range(7, 57, 8):
		_kbox(1.2 + t * 0.19, 17.0 + t * 0.07 if t < 46 else 24.4, t - 0.12, t + 0.12, y, y + 0.05, seam)
	for s in range(30, 62, 8):
		_kbox(s - 0.12, s + 0.12, 47.4, 56.8, y, y + 0.05, seam)
	for t in range(76, 127, 8):
		_kbox(11.9 + (t - 72) * 0.03, 24.9, t - 0.12, t + 0.12, y, y + 0.05, seam)
	var rows: Array = []
	# Along the lane wing, as the view from the frame's camera shows them.
	for v: Array in [[8.4, 5.0, 1.0, 0.8, 1.3], [12.6, 9.5, 0.6, 0.6, 1.0], [6.6, 14.0, 0.8, 0.6, 1.2], [10.6, 18.2, 1.3, 1.0, 1.5],
			[14.6, 20.6, 0.5, 0.5, 0.9], [8.6, 24.0, 0.6, 0.6, 1.1], [13.2, 27.0, 0.9, 0.7, 1.2], [16.4, 29.6, 0.5, 0.5, 1.0],
			[10.4, 32.0, 0.7, 0.6, 1.0], [15.4, 35.4, 1.8, 1.0, 1.7], [11.0, 40.2, 0.8, 0.7, 1.1], [18.2, 42.0, 0.6, 0.5, 1.2],
			[14.0, 45.6, 1.4, 1.2, 1.6], [19.6, 49.0, 0.7, 0.6, 1.0], [12.6, 52.6, 0.9, 0.7, 1.2], [21.4, 54.6, 1.0, 0.8, 1.3]]:
		rows.append(v)
	for k in 16:
		var a := _hash01(float(k) * 1.91, 3.3)
		var b := _hash01(5.1, float(k) * 2.17)
		rows.append([22.0 + k * 4.0 + a, 5.0 + b * 7.0, 0.5 + a * 0.8, 0.4 + b * 0.5, 0.8 + b * 0.8])
	for k in 7:
		var a := _hash01(float(k) * 3.1, 8.3)
		rows.append([30.0 + k * 4.4, 49.0 + a * 5.5, 0.6 + a * 0.7, 0.5, 0.9 + a * 0.6])
	for k in 13:
		var a := _hash01(float(k) * 2.7, 1.9)
		rows.append([15.0 + a * 7.0, 75.0 + k * 4.0, 0.5 + a * 0.8, 0.5, 0.8 + a * 0.8])
	for k in 4:
		rows.append([30.0 + k * 4.2, 88.0 + _hash01(k, 2.0) * 4.0, 0.8, 0.6, 1.1])
	_lz_vents(L4_O, L4_A, y, rows)


# --- the garden lane between the two houses ---

## Clipped trees, hedges, flower beds and planters round the lane, the long planted box over the garage and
## the gate on Leszczyńska, from the aerial photo and Street View (June 2026). All of it is solid to the
## car, so nothing stands within 2.9 m of the lane's middle line (centrum.json's living_street): at 2 m a
## car wedged between a tree and a bed (play test, 2026-12-23).
const LZ_SETT := Color("#a9a49a")
const LZ_SLAB := Color("#c6c0b3")
const LZ_MULCH := Color("#5a4636")
## The paved lane, gate to Lipowa, a metre past the drawn lane on both sides.
const LZ_LANE: Array[Vector2] = [Vector2(227.6, -799.2), Vector2(222.8, -804.0), Vector2(196.4, -836.8), Vector2(186.0, -849.6), Vector2(174.6, -869.0),
		Vector2(152.6, -907.6), Vector2(149.0, -905.6), Vector2(168.6, -871.4), Vector2(180.6, -851.4), Vector2(190.8, -838.4), Vector2(217.6, -804.6), Vector2(223.0, -796.6)]
## Beds of yellow-green box and flowers by the gate: plan corners each.
const LZ_BEDS := [
	[Vector2(234.6, -811.4), Vector2(229.4, -808.8), Vector2(226.0, -812.6), Vector2(224.0, -818.6), Vector2(226.6, -819.8)],
	[Vector2(221.6, -808.2), Vector2(224.6, -809.6), Vector2(221.4, -814.6), Vector2(219.0, -812.2)],
	[Vector2(213.8, -805.8), Vector2(216.2, -804.8), Vector2(207.0, -816.6), Vector2(205.0, -815.0)],
]
## Round clipped trees on short stems: [x, z, crown radius].
const LZ_BALLS := [[222.4, -813.8, 1.3], [223.6, -807.0, 1.35], [219.5, -812.4, 1.3], [225.2, -810.6, 1.3], [231.4, -813.4, 1.3],
		[225.8, -804.0, 1.35], [238.6, -817.0, 1.5], [247.6, -822.0, 1.5]]


func _lz_garden() -> void:
	_mode = M_STONE
	_drape_cap(PackedVector2Array(LZ_LANE), 0.07, LZ_SETT)
	_drape_cap(PackedVector2Array([Vector2(224.0, -803.0), Vector2(234.4, -808.6), Vector2(228.0, -808.0), Vector2(217.0, -822.0), Vector2(210.0, -830.4),
			Vector2(204.0, -826.8), Vector2(218.6, -808.6)]), 0.11, LZ_SLAB)
	for i in LZ_BEDS.size():
		var bed := PackedVector2Array(LZ_BEDS[i])
		var y := _mean_ground(bed)
		_prism(bed, y - 0.3, y + 0.22, Color("#b7b1a4"), LZ_GREENS[1], M_STONE, M_STONE)
		_collide_low(bed, 1.0)
		var c := _centre(bed)
		for k in 7:
			var at := c.lerp(bed[k % bed.size()], 0.25 + 0.4 * _hash01(k + i * 3.0, 1.7))
			_lz_shrub(Vector3(at.x, y + 0.15, at.y), 0.55 + 0.25 * _hash01(k, i), 0.7, 2 if k % 3 == 0 else k)
			var bloom := c.lerp(bed[k % bed.size()], 0.72)
			_prism(_square(bloom, 0.28), y + 0.2, y + 0.42, LZ_GREENS[0], [Color("#e2b93b"), Color("#c9466a"), Color("#e8e2d2")][k % 3], M_STONE, M_STONE)
	for ball: Array in LZ_BALLS:
		var at := Vector2(ball[0], ball[1])
		var y: float = map.terrain_height(at.x, at.y)
		_prism(_square(at, 0.12), y - 0.2, y + 1.5, LZ_MULCH, LZ_CLEAR, M_STONE, M_STONE)
		_lz_shrub(Vector3(at.x, y + 1.3, at.y), ball[2], 2.0, 0)
		_collide_low(_square(at, 0.5), 3.0)
	_lz_roof_bed()
	_lz_lawn()
	# Hedges along the lane's west side, by the patios, and by the wall on Leszczyńska.
	for run: Array in [[213.0, -803.4, 200.4, -818.8, 0], [198.6, -821.0, 190.6, -830.6, 3], [221.4, -834.6, 227.0, -826.4, 0], [207.6, -803.0, 212.6, -800.0, 2],
			[196.0, -797.0, 206.0, -802.2, 2], [201.6, -846.0, 196.4, -852.2, 1], [181.4, -872.0, 175.4, -880.2, 0], [174.4, -881.6, 163.0, -896.4, 3]]:
		_lz_hedge(Vector2(run[0], run[1]), Vector2(run[2], run[3]), 0.9, 1.15, run[4])
	# Stone planters with small spruces along the pavement of Leszczyńska.
	for at: Vector2 in [Vector2(230.0, -798.8), Vector2(214.8, -796.6), Vector2(236.4, -808.8), Vector2(233.4, -806.6), Vector2(241.6, -812.4)]:
		var y: float = map.terrain_height(at.x, at.y)
		_prism(_circle(at, 0.55, 8), y - 0.1, y + 0.6, Color("#77746e"), LZ_MULCH, M_STONE, M_STONE)
		_collide_low(_circle(at, 0.55, 6), 2.0)
		_pyramid(_circle(at, 0.62, 6), y + 0.55, y + 2.1, LZ_GREENS[0])
	# Dark clipped barberry blocks on the pavement.
	for run: Array in [[229.6, -806.0, 233.0, -807.8], [213.4, -797.0, 216.0, -798.4]]:
		_lz_hedge(Vector2(run[0], run[1]), Vector2(run[2], run[3]), 1.5, 0.8, 0)
	# Garden seats and a table on the patio by the trees; two lanterns on the lane.
	for at: Vector2 in [Vector2(203.6, -831.9)]:
		var y: float = map.terrain_height(at.x, at.y)
		_prism(_square(at, 0.75), y, y + 0.72, Color("#8d8880"), Color("#a9a49b"), M_STONE, M_STONE)
		_collide_low(_square(at, 1.5), 0.8)
		for d: Vector2 in [Vector2(1.4, 0.2), Vector2(-1.4, -0.2), Vector2(0.1, 1.4)]:
			_prism(_square(at + d, 0.42), y, y + 0.45, Color("#8d8880"), Color("#d8cfbd"), M_STONE, M_STONE)
	for at: Vector2 in [Vector2(220.6, -810.6), Vector2(205.2, -830.0), Vector2(188.0, -850.6)]:
		var y: float = map.terrain_height(at.x, at.y)
		_collide_low(_square(at, 0.12), 3.7)
		_prism(_square(at, 0.09), y - 0.2, y + 3.4, Color("#26282b"), LZ_CLEAR, M_STONE, M_STONE)
		_prism(_square(at, 0.26), y + 3.4, y + 3.75, Color("#ffd9a0"), Color("#26282b"), M_LAMP, M_STONE)


## The oval lawn before the first link, with two round beds, clipped yews round them and a stone kerb (photo of the lane).
func _lz_lawn() -> void:
	var middle := _lz(K45_O, K45_A, 37.4, -8.6)
	var across := Vector2(-K45_A.y, K45_A.x)
	var kerb := PackedVector2Array()
	var lawn := PackedVector2Array()
	for k in 16:
		var d := Vector2.from_angle(TAU * k / 16.0)
		kerb.append(middle + K45_A * d.x * 8.2 + across * d.y * 3.2)
		lawn.append(middle + K45_A * d.x * 7.9 + across * d.y * 2.9)
	_drape_cap(kerb, 0.14, Color("#c4bfb4"))
	_drape_cap(lawn, 0.19, Color("#5f8f3c"))
	for side: float in [-1.0, 1.0]:
		var bed := middle + K45_A * side * 3.9
		var y: float = map.terrain_height(bed.x, bed.y)
		_prism(_circle(bed, 1.7, 10), y, y + 0.3, LZ_MULCH.lightened(0.1), Color("#7a5a40"), M_STONE, M_STONE)
		_lz_shrub(Vector3(bed.x, y + 0.2, bed.y), 0.9, 1.5, 0)
		_collide_low(_circle(bed, 1.7, 8), 1.7)
		for k in 7:
			var at := bed + Vector2.from_angle(TAU * k / 7.0) * 1.25
			_lz_shrub(Vector3(at.x, y + 0.2, at.y), 0.4, 0.5, 4 if k % 2 == 0 else 2)


## The long planted box between the trees and the lane: a dark steel frame, earth and herbs, a lit hatch, grass at both ends.
func _lz_roof_bed() -> void:
	var from := Vector2(220.6, -814.6)
	var to := Vector2(209.6, -828.0)
	var width := kit_front(from, to)
	var ground := _ground_under(PackedVector2Array([_w(0.0, -2.0), _w(width, -2.0), _w(width, 2.4), _w(0.0, 2.4)]))
	_kbox(-1.6, width + 1.6, -2.3, 2.3, ground - 0.3, ground + 0.32, LZ_GREENS[1])
	_kbox(0.0, width, -2.3, 2.3, ground, ground + 0.95, Color("#c4bfb4"))
	_collide_low(PackedVector2Array([_w(0.0, -2.3), _w(width, -2.3), _w(width, 2.3), _w(0.0, 2.3)]), 1.6)
	_kbox(0.35, width - 0.35, -1.95, 1.95, ground + 0.9, ground + 1.0, Color("#8a6a4c"))
	_kbox(width - 4.0, width - 2.2, -1.0, 0.6, ground + 1.0, ground + 1.25, Color("#9fb7bd"), M_PAVILION)
	for k in 14:
		var at := _w(1.2 + k * 0.95, -1.3 + 2.6 * _hash01(k, 6.1))
		_lz_shrub(Vector3(at.x, ground + 0.95, at.y), 0.55 + 0.2 * _hash01(k, 2.2), 0.55 + 0.4 * _hash01(3.3, k), k)
		if k % 3 == 1:
			var bloom := _w(1.7 + k * 0.95, 1.2 - 2.4 * _hash01(k, 6.1))
			_lz_shrub(Vector3(bloom.x, ground + 0.95, bloom.y), 0.42, 0.45, 4)
