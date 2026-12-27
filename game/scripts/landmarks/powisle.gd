extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Powiśle: BUW, Kopernik, the
## new flats, Flisac, Ostrogski, Wybrzeże Kościuszkowskie 41 and the Academy of Fine Arts. Moved as
## it was from the one big file. landmarks.gd is the class the game makes; every file of
## game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd, then the areas
## in the order of landmarks.gd's `extends` chain), so code here may use this file, common.gd and
## the facade kit, never another area: a helper two areas need goes to common.gd.


# --- Wybrzeże Kościuszkowskie 41 and the Academy of Fine Arts (F's photos, 2026-11-13) -----------

## The power company's building (1937-39, Jabłoński and Korszyński, Wybrzeże Kościuszkowskie 41 at
## the corner of Tamka; spec docs/landmarks/specs/eon41.md): an L of two five-storey stone wings
## round a courtyard. At the corner a slightly higher block with pilasters faces the river, its end
## a windowless curve with round metal medallions, and beside the curve, on Tamka, a round-fronted
## stair tower of glass blocks. The red company sign on the corner block's roof is the parody
## ELEKTRON. Remeasured 2026-12-22 (3D view, the GUGiK 2018 roofs: 18 m all round; until then it was
## 25 m high and Flisac, the flats from across Tamka, stood inside it).
const EON_AT := Vector2(425.0, -560.0)
const EON_BODY := [Vector2(400.8, -551.6), Vector2(442.6, -587.0), Vector2(447.1, -586.2), Vector2(452.7, -588.0),
		Vector2(489.8, -541.4), Vector2(478.7, -532.2), Vector2(452.4, -565.6), Vector2(447.2, -571.9), Vector2(410.3, -540.4)]
const EON_BLOCK := [Vector2(445.6, -585.2), Vector2(446.6, -587.0), Vector2(448.2, -588.4), Vector2(450.1, -589.1),
		Vector2(451.7, -588.9), Vector2(452.8, -588.1), Vector2(460.3, -578.7), Vector2(450.9, -571.2)]
const EON_TOWER_AT := Vector2(443.6, -586.3)  # the glass stair tower's middle
const EON_TOWER_R := 2.5
const EON_LOW := 17.8               # the wings' eave (five storeys)
const EON_TALL := 19.4              # the corner block's eave
const EON_LIGHT := Color("#d8cfbd")
const EON_BASE := Color("#5b5852")
const EON_ROOF := Color("#77797a")
const EON_GLASS := Color("#56646c")
const EON_STEEL := Color("#3b4044")
const EON_WHITE := Color("#ece9e1")
const EON_BRONZE := Color("#8b8674")
const EON_BRONZE_LIGHT := Color("#a8a28e")
const EON_RED := Color(0.86, 0.09, 0.14)
## Medallions on the curve: [edge of EON_BLOCK, share along it, height over the ground, radius].
const EON_MEDALLIONS := [[1, 0.5, 15.6, 0.7], [2, 0.6, 13.0, 0.75], [1, 0.45, 10.2, 0.75], [3, 0.5, 16.4, 0.6],
		[2, 0.4, 7.4, 0.7], [3, 0.5, 9.4, 0.6]]

## The Academy of Fine Arts (Wybrzeże Kościuszkowskie 37 and 39; spec docs/landmarks/specs/asp37.md),
## rebuilt 2026-12-22 from the 3D view: the 1911-14 school (Alfons Gravier), a head block with white
## Ionic columns to the river and a long studio range behind it under a steep zinc roof with five big
## roof lights; and JEMS's wing of 2013: a pale concrete bar along the street with a long dark
## window band and slit windows, a ribbed zinc box set back on its roof, the studios stepping back
## behind it, and a glass front to the courtyard.
const ASP_OLD_AT := Vector2(520.0, -485.0)
const ASP_NEW_AT := Vector2(480.0, -515.0)
## The street bar, and the studios behind it (the mapped wing cut 10 m back from the street).
const ASP_BAR := [Vector2(489.8, -541.4), Vector2(516.1, -508.8), Vector2(506.8, -506.9), Vector2(503.6, -506.3), Vector2(482.0, -535.1)]
const ASP_STUDIOS := [Vector2(484.6, -531.6), Vector2(503.6, -506.3), Vector2(472.7, -497.7), Vector2(462.6, -489.2),
		Vector2(460.0, -479.4), Vector2(448.9, -491.8), Vector2(465.8, -505.3)]
const ASP_BOX := [Vector2(483.4, -528.2), Vector2(500.6, -507.2), Vector2(480.4, -501.6), Vector2(472.2, -512.4)]
const ASP_HEAD := [Vector2(513.1, -493.4), Vector2(522.1, -501.3), Vector2(535.6, -484.7), Vector2(528.8, -476.7),
		Vector2(520.5, -474.1), Vector2(514.5, -478.5)]
const ASP_RANGE := [Vector2(462.0, -487.4), Vector2(513.1, -493.2), Vector2(514.5, -478.6), Vector2(463.6, -472.8)]
const ASP_BAR_H := 17.8
const ASP_BOX_H := 23.2
const ASP_EAVE := 15.6       # the school's plaster; the zinc storey over it
const ASP_ZINC_TOP := 19.4
const ASP_RIDGE := 26.8
const ASP_HEAD_EAVE := 17.6
const ASP_WHITE := Color("#efece5")
const ASP_ZINC := Color("#6d7680")
const ASP_ROOF := Color("#59636f")
const ASP_CONCRETE := Color("#c9c5bb")
const ASP_DECK := Color("#aea59b")
const ASP_BAND := Color("#3d3a38")
const ASP_GLASS := Color("#4d6670")

## Wybrzeże Kościuszkowskie 43 at the corner of Tamka (spec docs/landmarks/specs/wk43.md): a
## free-standing five-storey stone cube of the 1930s, small dark windows, four full-height
## pilasters on the river front with the window bays let in between them, a thin slab cornice.
const WK43_AT := Vector2(425.0, -613.0)
const WK43_RING := [Vector2(413.9, -618.7), Vector2(422.3, -625.4), Vector2(437.1, -607.1), Vector2(428.9, -600.1)]
const WK43_H := 17.6
const WK43_STONE := Color("#cbbfab")
const WK43_BASE := Color("#8f877a")
const WK43_PIER := Color("#a9bbb0")
const WK43_FRAME := Color("#5a4a40")


func _find_eon41() -> void:
	var ring := _tallest_at(EON_AT)
	if ring.size() < 3:
		return
	_add_site("eon41", [ring])


func _find_asp37() -> void:
	var old_ring := _tallest_at(ASP_OLD_AT)
	var new_ring := _tallest_at(ASP_NEW_AT)
	if old_ring.size() < 3 or new_ring.size() < 3:
		return
	_add_site("asp37", [old_ring, new_ring])


func _find_wk43() -> void:
	var ring := _tallest_at(WK43_AT)
	if ring.size() >= 3:
		_add_site("wk43", [ring])


## Rows of plain windows (a pale or dark frame, a mullion, the pane lit by chance at night) on the
## front from `a` to `b` of a building whose middle is `inside`: `n` bays between `m0` and `m1`
## metres in from the ends, `rows` of [sill over the ground, height], `hw` the half width.
func _bank_rows(a: Vector2, b: Vector2, inside: Vector2, n: int, m0: float, m1: float, rows: Array, hw: float,
		frame: Color, glass: Color, bars := Bars.MULLION) -> float:
	var w := kit_front_out(a, b, (a + b) * 0.5 - inside)
	for row: Array in rows:
		for k in n:
			var u := lerpf(m0, w - m1, (k + 0.5) / n)
			kit_casement(u, _g + float(row[0]), float(row[1]), hw, frame, glass, bars, false)
	return w


## A sign's bottom middle on the front the frame stands on, and its normal.
func _bank_sign(word: String, u: float, y: float, size: float, col: Color) -> void:
	var p := _w(u, _face + 0.06)
	signs.append([word, Vector3(p.x, y, p.y), Vector3(_b.x, 0.0, _b.y), size, col])


func _build_eon41(_site: Dictionary) -> void:
	var body := kit_ccw(PackedVector2Array(EON_BODY))
	var block := kit_ccw(PackedVector2Array(EON_BLOCK))
	_g = _ground_under(body)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var mid := Vector2(445.0, -560.0)
	kit_night("office_rows")
	_prism(body, g - 0.6, g + EON_LOW, EON_STONE, EON_ROOF, M_STONE, M_STONE)
	_band(body, 0.1, g - 0.6, g + 1.5, EON_BASE)
	_band(body, 0.3, g + EON_LOW - 0.35, g + EON_LOW, EON_LIGHT)
	_parapet(body, g + EON_LOW, 0.5, EON_LIGHT)
	_prism(block, g - 0.6, g + EON_TALL, EON_STONE.lightened(0.05), EON_ROOF, M_STONE, M_STONE)
	_band(block, 0.12, g - 0.6, g + 1.5, EON_BASE)
	_band(block, 0.4, g + EON_TALL - 0.3, g + EON_TALL, EON_LIGHT)
	_collide(body)
	_collide(block)
	pocket_rings.append(body)
	# four rows of windows and the small attic ones under the eave; the ground floor's are barred
	var rows := [[2.2, 2.2], [5.9, 1.9], [9.3, 1.9], [12.7, 1.9]]
	_bank_rows(Vector2(460.3, -578.7), Vector2(489.8, -541.4), mid, 15, 0.8, 0.8, rows, 1.0, EON_WHITE, EON_GLASS)
	kit_panes(_spread(0.8, _front_w - 0.8, 15), [g + 15.9], 0.8, 0.6, EON_STEEL)
	_bank_rows(Vector2(400.8, -551.6), Vector2(441.0, -585.6), Vector2(449.0, -550.0), 17, 0.8, 0.6, rows, 1.0, EON_WHITE, EON_GLASS)
	kit_panes(_spread(0.8, _front_w - 0.6, 17), [g + 15.9], 0.8, 0.6, EON_STEEL)
	for side: Array in [[Vector2(478.7, -532.2), Vector2(452.4, -565.6), 12], [Vector2(447.2, -571.9), Vector2(410.3, -540.4), 14]]:
		kit_front_out(side[0], side[1], Vector2(440.0, -545.0) - ((side[0] as Vector2) + (side[1] as Vector2)) * 0.5)
		kit_panes(_spread(1.0, _front_w - 1.0, side[2]), [g + 2.2, g + 5.9, g + 9.3, g + 12.7], 1.7, 1.8, EON_GLASS)
	# the corner block's river front: four bays between five pilasters, two doors under a canopy
	var w := _bank_rows(Vector2(452.8, -588.1), Vector2(460.3, -578.7), mid, 4, 0.3, 0.3,
			[[5.9, 1.9], [9.3, 1.9], [12.7, 1.9]], 0.85, EON_WHITE, EON_GLASS)
	kit_panes(_spread(0.3, w - 0.3, 4), [g + 16.9], 0.6, 0.6, EON_STEEL)
	for k in 5:
		kit_pilaster(lerpf(0.35, w - 0.35, k / 4.0), g + 1.5, g + EON_TALL - 0.3, EON_STONE.lightened(0.08), 0.6, 0.35)
	for k: float in [1.5, 2.5]:
		var u := lerpf(0.3, w - 0.3, k / 4.0)
		kit_door(u, g + 0.1, 3.2, 0.8, EON_BASE, EON_STEEL)
		kit_canopy(u, g + 3.6, 1.0, 0.8, EON_STEEL, EON_STONE)
	# the sign stands on the corner block's roof, as the company's does
	var k_sign := 2.2 / (Neon.ROW_H * Neon.PIXEL)
	kit_face(-1.2)
	_bank_sign("ELEKTRON", w * 0.5, g + EON_TALL + 0.3, k_sign, EON_RED)
	kit_face(0.0)
	# the curve's medallions: a dark rim, a paler star, a dark boss
	_mode = M_STONE
	for m: Array in EON_MEDALLIONS:
		var a: Vector2 = EON_BLOCK[m[0]]
		var b: Vector2 = EON_BLOCK[int(m[0]) + 1]
		var n2 := _out(block, a, b)
		var at := a.lerp(b, float(m[1])) + n2 * 0.05
		var n3 := Vector3(n2.x, 0.0, n2.y)
		var c := Vector3(at.x, g + float(m[2]), at.y)
		_disc(c, n3, float(m[3]), 10, EON_BRONZE)
		_disc(c + n3 * 0.03, n3, float(m[3]) * 0.6, 6, EON_BRONZE_LIGHT)
	# the glass-block stair tower, its stair light on all night: a dark ledge at every storey, a dark cap
	var tower := kit_ccw(_circle(EON_TOWER_AT, EON_TOWER_R, 12))
	_prism(tower, g - 0.3, g + EON_LOW + 0.9, EON_GLASS, EON_ROOF, M_PAVILION, M_STONE)
	_band(tower, 0.12, g - 0.3, g + 2.4, EON_BASE)
	for y: float in [5.8, 9.2, 12.6, 16.0]:
		_band(tower, 0.1, g + y - 0.12, g + y + 0.12, EON_STEEL)
	_prism(_circle(EON_TOWER_AT, EON_TOWER_R + 0.15, 12), g + EON_LOW + 0.3, g + EON_LOW + 1.1, EON_STEEL.lightened(0.2), EON_ROOF, M_STONE, M_STONE)
	_collide(tower)
	# the roof: the lift motor rooms and the long line of plant on the Tamka wing
	kit_front(Vector2(410.3, -540.4), Vector2(447.2, -571.9))
	for box: Array in [[20.0, 32.0, 3.0, 7.0, 2.4], [35.0, 39.0, 2.0, 6.0, 3.0], [8.0, 11.0, 4.0, 7.0, 1.6]]:
		_kbox(box[0], box[1], box[2], box[3], g + EON_LOW - 0.1, g + EON_LOW + float(box[4]), EON_ROOF.lightened(0.25))
	kit_front(Vector2(452.4, -565.6), Vector2(478.7, -532.2))
	for box: Array in [[4.0, 14.0, 4.0, 8.0, 1.4], [19.0, 23.0, 3.0, 8.0, 2.2], [30.0, 33.0, 4.0, 7.0, 1.4]]:
		_kbox(box[0], box[1], box[2], box[3], g + EON_LOW - 0.1, g + EON_LOW + float(box[4]), EON_ROOF.lightened(0.25))


func _build_asp37(_site: Dictionary) -> void:
	var bar := kit_ccw(PackedVector2Array(ASP_BAR))
	var studios := kit_ccw(PackedVector2Array(ASP_STUDIOS))
	var head := kit_ccw(PackedVector2Array(ASP_HEAD))
	var range_ring := kit_ccw(PackedVector2Array(ASP_RANGE))
	_g = minf(_ground_under(bar), _ground_under(head))
	var g := _g
	var none := Color(0, 0, 0, 0)
	kit_night("office_rows")
	# JEMS's street bar: pale concrete, the long dark band under the roof, slits beside and below it
	_prism(bar, g - 0.6, g + ASP_BAR_H, ASP_CONCRETE, ASP_ROOF, M_STONE, M_STONE)
	_parapet(bar, g + ASP_BAR_H, 0.5, ASP_CONCRETE.lightened(0.08))
	var w := kit_front_out(ASP_BAR[0], ASP_BAR[1], Vector2(1.0, -1.0))
	var flip := _w(0.0, 0.0).distance_to(ASP_BAR[1]) < 1.0  # u runs from the school's end
	var at := func(u: float) -> float: return u if flip else w - u
	var band := [float(at.call(0.6)), float(at.call(30.0))]
	band.sort()
	kit_ribbon(band[0], band[1], g + 12.4, 3.7, 3.3, ASP_BAND, ASP_GLASS)
	var slits: Array = []
	for k in 5:
		slits.append(at.call(32.0 + 1.9 * k))
	kit_panes(slits, [g + 12.0], 0.65, 3.8, ASP_BAND)
	var low: Array = []
	for k in 15:
		low.append(at.call(11.5 + 2.0 * k))
	kit_panes(low, [g + 7.9], 0.65, 2.6, ASP_BAND)
	band = [float(at.call(8.0)), float(at.call(28.0))]
	band.sort()
	kit_ribbon(band[0], band[1], g + 3.9, 2.8, 2.5, ASP_BAND, ASP_GLASS)
	kit_panes([at.call(33.0), at.call(36.5)], [g + 0.3], 2.2, 2.9, ASP_BAND)
	_collide(bar)
	pocket_rings.append(bar)
	# the studios behind it: pale stone to the garden, three stepped roof terraces with white kerbs
	_prism(studios, g - 0.6, g + 19.2, ASP_CONCRETE.lerp(ASP_DECK, 0.15), ASP_DECK, M_STONE, M_STONE)
	_parapet(studios, g + 19.2, 0.4, ASP_CONCRETE.lightened(0.12))
	_collide(studios)
	pocket_rings.append(studios)
	var ga: Vector2 = ASP_STUDIOS[5]
	var gb: Vector2 = ASP_STUDIOS[6]
	for side: Array in [[ga, gb, 6], [gb, ASP_STUDIOS[0], 10]]:
		kit_front_out(side[0], side[1], Vector2(-1.0, -1.0))
		kit_panes(_spread(1.0, _front_w - 1.0, side[2]), [g + 1.6, g + 6.0, g + 10.4, g + 14.8], 0.9, 3.0, ASP_BAND)
	# its glass front to the courtyard
	for side: Array in [[ASP_STUDIOS[1], ASP_STUDIOS[2]], [ASP_STUDIOS[2], ASP_STUDIOS[3]]]:
		var len := kit_front_out(side[0], side[1], Vector2(0.4, 1.0))
		kit_curtain(0.3, len - 0.3, g + 0.4, g + 18.6, 2.6, 4.5, ASP_GLASS, ASP_BAND.lightened(0.1), ASP_ZINC)
	# the zinc box on top, ribbed
	var box := kit_ccw(PackedVector2Array(ASP_BOX))
	_prism(box, g + ASP_BAR_H - 0.2, g + ASP_BOX_H, ASP_ZINC, ASP_DECK, M_STONE, M_STONE)
	_parapet(box, g + ASP_BOX_H, 0.35, ASP_CONCRETE)
	_mullions(box, g + ASP_BAR_H + 0.5, g + ASP_BOX_H - 0.1, 1.5, 0.12, ASP_ZINC.darkened(0.18))
	kit_front(ASP_STUDIOS[6], ASP_STUDIOS[5])
	for k in 4:
		var v := -4.0 - 0.1 * k
		_kbox(1.0 + 4.6 * k, 1.35 + 4.6 * k, v - 9.0, v + 2.6, g + 19.1, g + 19.8, ASP_CONCRETE.lightened(0.2))
	# the school's studio range: white wall and tall studio windows, a zinc storey, the steep roof
	_prism(range_ring, g - 0.6, g + ASP_EAVE, ASP_WHITE, none, M_STONE, M_STONE)
	_band(range_ring, 0.1, g - 0.6, g + 1.0, EON_BASE)
	_band(range_ring, 0.25, g + ASP_EAVE - 0.4, g + ASP_EAVE, ASP_WHITE)
	_prism(range_ring, g + ASP_EAVE, g + ASP_ZINC_TOP, ASP_ZINC, none, M_STONE, M_STONE)
	_collide(range_ring)
	pocket_rings.append(range_ring)
	for side: Array in [[ASP_RANGE[0], ASP_RANGE[1], Vector2(0.0, -1.0)], [ASP_RANGE[2], ASP_RANGE[3], Vector2(0.0, 1.0)]]:
		var len := kit_front_out(side[0], side[1], side[2])
		for u: float in _spread(1.0, len - 1.0, 6):
			_kquad(u - 2.0, u + 2.0, g + 1.4, g + 14.6, 0.03, ASP_BAND.lightened(0.12))
			kit_panes([u - 0.95, u + 0.95], [g + 1.7, g + 6.1, g + 10.5], 1.7, 3.9, ASP_GLASS, 0.07)
			kit_panes([u - 1.2, u + 1.2], [g + ASP_EAVE + 1.1], 0.9, 1.4, ASP_BAND)
	var len := kit_front(ASP_RANGE[0], ASP_RANGE[1])
	var depth := (ASP_RANGE[1] as Vector2).distance_to(ASP_RANGE[2])
	var cv := depth * 0.5 * signf(_local(ASP_RANGE[2]).y)
	_gable(-0.2, len + 0.2, cv, depth * 0.5 + 0.35, g + ASP_ZINC_TOP, ASP_RIDGE - ASP_ZINC_TOP, ASP_ZINC, ASP_ROOF)
	var rise := (ASP_RIDGE - ASP_ZINC_TOP) / (depth * 0.5 + 0.35)
	# five big roof lights on the slope to the court's glass wall
	var north := -signf(cv)
	for u: float in _spread(6.0, len - 3.0, 5):
		var v := cv + north * depth * 0.27
		kit_pitch_rooflight(Vector3(u, g + ASP_RIDGE - absf(v - cv) * rise, v), Vector2(3.4, 4.2),
				Vector2(0.0, -north * rise), ASP_ZINC.lightened(0.3), Color("#a9bfcb"))
	_asp_head(head, g)


## The school's head block: the river front with its two Ionic columns, the arched window between
## them, white piers and cream fields, the attic storey and the low zinc roof with its lights.
func _asp_head(head: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(head, g - 0.6, g + ASP_HEAD_EAVE, ASP_PLASTER, none, M_STONE, M_STONE)
	_band(head, 0.1, g - 0.6, g + 1.0, EON_BASE)
	_band(head, 0.35, g + 14.0, g + 14.5, ASP_WHITE)
	_band(head, 0.45, g + ASP_HEAD_EAVE - 0.4, g + ASP_HEAD_EAVE, ASP_WHITE)
	_prism(kit_ccw(_ring_out(head, 0.3)), g + ASP_HEAD_EAVE, g + ASP_HEAD_EAVE + 1.0, ASP_ZINC, none, M_STONE, M_STONE)
	_frustum(_ring_out(head, 0.3), g + ASP_HEAD_EAVE + 1.0, _ring_out(head, -4.6), g + 22.6, ASP_ROOF, ASP_ZINC)
	_collide(head)
	pocket_rings.append(head)
	var w := kit_front_out(ASP_HEAD[1], ASP_HEAD[2], Vector2(1.0, -1.0))
	var c := w * 0.5
	# the white field over a cream ground floor, the recess between the columns in cream
	_kbox(0.3, c - 3.6, -0.1, 0.22, g + 4.3, g + 14.0, ASP_WHITE)
	_kbox(c + 3.6, w - 0.3, -0.1, 0.22, g + 4.3, g + 14.0, ASP_WHITE)
	_kbox(0.0, w, -0.1, 0.35, g + 3.9, g + 4.3, ASP_WHITE)
	for sd: float in [-1.0, 1.0]:
		kit_column(c + sd * 3.0, 0.75, g + 4.3, g + 14.0, ASP_WHITE, 0.6, Order.CORINTHIAN)
		_kbox(c + sd * 3.0 - 0.9, c + sd * 3.0 + 0.9, -0.1, 1.5, g + 3.3, g + 4.3, ASP_WHITE)
		_kbox(c + sd * 3.0 - 0.9, c + sd * 3.0 + 0.9, -0.1, 1.3, g + 1.0, g + 3.3, ASP_PLASTER)
		_collide_span(_rect(c + sd * 3.0, 0.7, 0.9, 0.8), g - 0.3, g + 4.3)
		kit_face(0.22)
		_kquad(c + sd * 6.4 - 1.5, c + sd * 6.4 + 1.5, g + 5.2, g + 13.4, 0.26, ASP_PLASTER)
		kit_face(0.26)
		kit_casement(c + sd * 6.4, g + 10.0, 2.9, 1.0, EON_WHITE, PAL_GLASS_DARK, Bars.GRID, true)
		kit_casement(c + sd * 6.4, g + 5.7, 1.7, 0.9, EON_WHITE, PAL_GLASS_DARK, Bars.CROSS, true)
		kit_face(0.0)
	kit_round_window(_w(c, 0.0), _a, _b, g + 9.4, g + 11.0, 1.9, ASP_WHITE)
	kit_door(c, g + 0.2, 6.2, 1.3, ASP_WHITE, PAL_DARK_DOOR)
	kit_door(c - 6.6, g + 0.1, 2.6, 1.3, ASP_WHITE, PAL_DARK_STEEL)
	kit_casement(c + 6.6, g + 1.6, 1.4, 0.6, EON_WHITE)
	for u: float in [c - 6.6, c - 2.4, c, c + 2.4, c + 6.6]:
		kit_casement(u, g + 15.0, 1.9, 0.75, EON_WHITE)
	# the plain sides
	for k: int in [0, 2]:
		var len := kit_front_out(ASP_HEAD[k], ASP_HEAD[k + 1], Vector2(-1.0, -1.0) if k == 0 else Vector2(1.0, 1.0))
		for u: float in _spread(0.8, len - 0.8, 3):
			for y: float in [1.8, 6.0, 10.2, 15.0]:
				kit_casement(u, g + y, 2.0, 0.65, EON_WHITE)


func _build_wk43(_site: Dictionary) -> void:
	var ring := kit_ccw(PackedVector2Array(WK43_RING))
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var mid := _centre(ring)
	kit_night("hotel_grid")  # no. 43 is a hotel
	_prism(ring, g - 0.6, g + WK43_H, WK43_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	_band(ring, 0.12, g - 0.6, g + 1.0, WK43_BASE)
	_prism(_ring_out(ring, 0.6), g + WK43_H, g + WK43_H + 0.35, WK43_STONE.lightened(0.1), PAL_ROOF_DARK, M_STONE, M_STONE)
	_collide(ring)
	pocket_rings.append(ring)
	var rows := [[1.7, 1.7], [5.0, 1.8], [8.3, 1.8], [11.6, 1.8], [14.8, 1.8]]
	# the river front: two bays each side, three between four pilasters
	var w := kit_front_out(WK43_RING[1], WK43_RING[2], ((WK43_RING[1] as Vector2) + WK43_RING[2]) * 0.5 - mid)
	_kbox(6.2, w - 6.2, -0.3, 0.12, g + 1.0, g + WK43_H - 0.5, WK43_STONE.darkened(0.12))
	for u: float in [1.9, 4.4, w - 4.4, w - 1.9]:
		for row: Array in rows:
			kit_casement(u, g + float(row[0]), float(row[1]), 0.62, WK43_FRAME, PAL_GLASS_DARK, Bars.MULLION, true)
	kit_face(0.12)
	for k in 3:
		for row: Array in rows:
			kit_casement(lerpf(6.4, w - 6.4, (k + 0.5) / 3.0), g + float(row[0]), float(row[1]) + 0.3, 0.75, WK43_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_face(0.0)
	for k in 4:
		var u := lerpf(6.4, w - 6.4, k / 3.0)
		_kbox(u - 0.42, u + 0.42, 0.0, 0.62, g - 0.3, g + WK43_H - 0.4, WK43_PIER)
	# the two ends (a door on Tamka) and the yard side with its stair bay
	_bank_rows(WK43_RING[2], WK43_RING[3], mid, 2, 1.2, 1.6, rows.slice(1), 0.62, WK43_FRAME, PAL_GLASS_DARK)
	kit_face(0.16)
	kit_door(_front_w * 0.34, g + 0.1, 2.9, 0.75, WK43_BASE, WK43_FRAME)
	kit_face(0.0)
	kit_casement(_front_w * 0.68, g + 1.15, 2.0, 0.6, WK43_FRAME)
	_bank_rows(WK43_RING[0], WK43_RING[1], mid, 3, 0.8, 0.8, rows, 0.62, WK43_FRAME, PAL_GLASS_DARK)
	var back := _bank_rows(WK43_RING[3], WK43_RING[0], mid, 6, 0.8, 0.8, rows, 0.62, WK43_FRAME, PAL_GLASS_DARK)
	_kbox(back * 0.5 - 0.9, back * 0.5 + 0.9, -0.2, 0.7, g - 0.6, g + WK43_H - 0.3, WK43_STONE.darkened(0.06))
	kit_face(0.7)
	kit_stair_strip(back * 0.5, g + 3.0, g + WK43_H - 1.6, 0.55, WK43_FRAME)
	kit_face(0.0)
	# the roof: the stair head, plant, a tall mast
	kit_front(WK43_RING[1], WK43_RING[2])
	var s := signf(_local(mid).y)
	for box: Array in [[7.0, 12.0, 3.4, 6.6, 1.8], [13.0, 14.6, 5.0, 6.6, 1.1], [16.0, 19.0, 3.0, 4.4, 0.9]]:
		_kbox(box[0], box[1], minf(s * float(box[2]), s * float(box[3])), maxf(s * float(box[2]), s * float(box[3])),
				g + WK43_H + 0.3, g + WK43_H + 0.3 + float(box[4]), PAL_ROOF_PALE)
	var mast := _w(14.8, s * 3.2)
	_beam(Vector3(mast.x, g + WK43_H + 0.3, mast.y), Vector3(mast.x, g + WK43_H + 7.0, mast.y), 0.14, PAL_DARK_STEEL, true, M_STEEL)
	# the white garden wall along Tamka to Flisac, with its gate
	var len := kit_front(Vector2(428.6, -600.6), Vector2(420.6, -593.4))
	for part: Array in [[0.0, 5.6, 2.2], [5.6, 6.1, 2.8], [7.7, 8.2, 2.8], [8.2, len, 2.2]]:
		_kbox(part[0], part[1], -0.18, 0.18, g - 0.6, g + float(part[2]), EON_WHITE)
	_kbox(6.1, 7.7, -0.05, 0.05, g + 0.1, g + 2.4, WK43_FRAME)
	_collide(_rect(len * 0.5, 0.0, len * 0.5, 0.18))


# --- Arkady Kubickiego and the castle gardens ---------------------------------------------------

## Piano House: the three wings and planted roof around the open garden on Topiel.
const PIANO_WHITE := Color("#eeece6")
const PIANO_GLASS := Color("#42494e")
const PIANO_ROOF := Color("#555853")
const PIANO_SEDUM := Color("#90836b")
const PIANO_RAIL := Color("#79564a")
const PIANO_BODY := 17.8
const PIANO_TOP := 20.8


func _find_piano_house() -> void:
	var outline := _landmark("Piano House")
	if outline.size() >= 3:
		# The L's centre (both the corner mean and the box centre) falls in its open corner, outside
		# the outline, so the zone adds the hull: the plain block it replaces goes (nothing else
		# stands in the corner).
		_add_site("piano_house", [outline, Geometry2D.convex_hull(outline)])
		if not sites.is_empty() and sites[-1]["key"] == "piano_house":
			sites[-1]["ring"] = _simplify(outline, 0.35)


func _build_piano_house(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	_g = _ground_under(ring)
	var g := _g
	var sills := [g + 4.2, g + 7.3, g + 10.4, g + 13.5]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var middle := (a + b) * 0.5
		var court := width > 18.0 and out.dot(Vector2(30, -486) - middle) > 0.0
		_mode = skin_use(S_DARK, Use.LOBBY)
		_wall(a, b, g - 1.5, g + 3.6, out, PIANO_GLASS.darkened(0.28))
		_mode = M_STONE
		_wall(a, b, g + 3.6, g + PIANO_BODY, out, PIANO_WHITE)
		if width < 2.4:
			continue
		# The end walls and the saw teeth have slits. Wider fronts mix singles with wide loggias.
		var broad := width >= 14.5
		var bays := maxi(1, roundi(width / (4.6 if broad else 2.6)))
		for bay in bays:
			var u := width * (float(bay) + 0.5) / float(bays)
			var loggia := broad and bay % 3 == 1
			kit_panes([u], sills, 2.9 if loggia else (1.25 if broad else 0.62), 2.35, PIANO_GLASS, 0.07)
			if loggia and (court or out.dot(Vector2(0.45, 0.89)) > 0.8):
				kit_face(-0.07)
				for y: float in sills:
					kit_balcony_run(u - 1.42, u + 1.42, y - 0.16, Rail.SOLID, PIANO_RAIL, PIANO_WHITE, 0.72)
				kit_face(0.0)
	_cap(ring, g + PIANO_BODY, PIANO_ROOF)
	# The setback follows all three wings. A dark edge frames the low planted cover.
	var crown := _largest(Geometry2D.offset_polygon(_simplify(ring, 1.0), -0.75, Geometry2D.JOIN_MITER))
	if crown.size() >= 3:
		_prism(crown, g + PIANO_BODY, g + PIANO_TOP, PIANO_WHITE, PIANO_ROOF, skin_use(S_KEYS, Use.FLAT), M_STONE)
		for bed: PackedVector2Array in Geometry2D.offset_polygon(crown, -0.85, Geometry2D.JOIN_MITER):
			_prism(bed, g + PIANO_TOP, g + PIANO_TOP + 0.08, PIANO_SEDUM, PIANO_SEDUM, M_STONE, M_STONE)
		# Service runs sit along the spine and each return, clear of the roof edge.
		for unit: Vector4 in [Vector4(5, -496, 2.0, 1.3), Vector4(14, -504, 2.6, 1.6),
				Vector4(24, -514, 3.2, 1.5), Vector4(35, -524, 2.8, 1.7), Vector4(41, -519, 2.3, 1.55),
				Vector4(9, -482, 1.45, 2.8), Vector4(16, -468, 1.5, 2.6), Vector4(23, -465, 3.2, 1.3),
				Vector4(34, -472, 3.8, 2.1), Vector4(42, -475, 1.7, 1.4)]:
			_o = Vector2(unit.x, unit.y)
			_a = Vector2(0.7071, -0.7071) if unit.y < -490.0 else Vector2(0.895, -0.446).normalized()
			_b = Vector2(-_a.y, _a.x)
			_lbox(0, 0, unit.z, unit.w, g + PIANO_TOP, g + PIANO_TOP + 0.9,
					PIANO_ROOF, M_STONE, PIANO_WHITE.darkened(0.22))
	_collide(ring)


## Cube House: a pale gable, dark stacked balconies and a brick-red roof enclosure.
const CUBE_WHITE := Color("#e7e3dd")
const CUBE_DARK := Color("#4a494c")
const CUBE_BRICK := Color("#8b5144")
const CUBE_ROOF := Color("#4e545a")
const CUBE_HEIGHT := 27.4
const CUBE_FLOOR := 3.05


func _find_cube_house() -> void:
	var outline := _landmark("Cube House")
	if outline.size() >= 3:
		_add_site("cube_house", [outline])
		if not sites.is_empty() and sites[-1]["key"] == "cube_house":
			sites[-1]["ring"] = _simplify(outline, 0.35)


func _build_cube_house(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	_g = _ground_under(ring)
	var g := _g
	var roof := g + CUBE_HEIGHT
	var sills: Array = []
	for floor_index in 8:
		sills.append(g + 2.05 + float(floor_index) * CUBE_FLOOR)
	var lining := _ring_out(ring, -0.28)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var north_west := out.y < -0.8
		var south_east := out.y > 0.8
		var side_stack := south_east and width < 5.0
		_mode = M_STONE
		_wall(a, b, g - 1.5, roof, out, CUBE_DARK if north_west or side_stack else CUBE_WHITE)
		_wall(a, b, roof, roof + 0.64, out, CUBE_ROOF)
		_wall(lining[i], lining[(i + 1) % ring.size()], roof, roof + 0.64, -out, CUBE_ROOF)
		if north_west:
			kit_panes([2.2, 5.9, 9.6, 13.3, 15.7], sills, 1.5, 1.5, CUBE_WHITE.darkened(0.56), 0.07)
		elif side_stack:
			for y: float in sills:
				_kbox(0.2, width - 0.2, -0.09, 0.48, y - 0.18, y, CUBE_DARK)
				_wall(_w(0.2, 0.41), _w(width - 0.2, 0.41), y, y + 0.85, out, CUBE_ROOF)
		elif south_east:
			kit_panes([width * 0.2, width * 0.47, width * 0.74], sills, 1.03, 1.85, CUBE_DARK, 0.07)
	_cap(ring, roof, CUBE_ROOF.darkened(0.12))
	_strip(lining, ring, roof + 0.64, CUBE_ROOF.lightened(0.2))
	_o = Vector2(6.1, -657.6)
	_a = Vector2(0.89, -0.46).normalized()
	_b = Vector2(-_a.y, _a.x)
	# An offset T of brick-red service walls around a light flat cap, clear of all four edges.
	var head := _lpoly([[-4.9, -2.9], [4.4, -2.9], [4.4, 0.4], [1.5, 0.4],
			[1.5, 3.9], [-1.9, 3.9], [-1.9, 0.85], [-4.9, 0.85]])
	_prism(head, roof, roof + 2.85, CUBE_BRICK, CUBE_WHITE.darkened(0.15), M_STONE, M_STONE)
	for u: float in [-4.1, -1.3, 2.9]:
		_lbox(u, -4.7, 0.56, 0.7, roof, roof + 0.72, CUBE_ROOF.lightened(0.26))
	_lbox(0.2, -1.25, 0.62, 0.7, roof + 2.85, roof + 3.24, CUBE_ROOF.lightened(0.35))
	_collide(ring)


## Hortus: the L-shaped offices and the Drewniana flats around the planted court.
const HORTUS_GLASS := Color("#506470")
const HORTUS_STONE := Color("#dedad1")
const HORTUS_ROOF := Color("#aaa193")
const HORTUS_COPING := Color("#5c6165")
const HORTUS_DECK := Color("#868e93")
const HORTUS_PLASTER := Color("#e5ddd0")
const HORTUS_OFFICE_TOP := 24.6
const HORTUS_FLATS_TOP := 25.3
const HORTUS_LOBBY := 4.5
const HORTUS_RECESS := 1.4
const HORTUS_PIER := 7.5
const HORTUS_FLATS_AT := Vector2(110.0, -580.0)


func _find_hortus() -> void:
	var outline := _landmark("Hortus")
	if outline.size() < 3:
		return
	# The L's box centre is in the courtyard: the zone adds the hull (only the garden is in it).
	var hull := Geometry2D.convex_hull(outline)
	var flats := _tallest_at(HORTUS_FLATS_AT)
	var zone := [outline, hull]
	if flats.size() >= 3:
		zone.append(flats)
	_add_site("hortus", zone)
	if not sites.is_empty() and sites[-1]["key"] == "hortus":
		sites[-1]["ring"] = _simplify(outline, 0.35)
		sites[-1]["hull"] = hull
		sites[-1]["flats"] = _simplify(flats, 0.35) if flats.size() >= 3 else PackedVector2Array()


func _build_hortus(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	var hull: PackedVector2Array = site["hull"]
	var flats: PackedVector2Array = site["flats"]
	_g = _ground_under(ring)
	var g := _g
	for q: PackedVector2Array in Geometry2D.offset_polygon(ring, -HORTUS_RECESS, Geometry2D.JOIN_MITER):
		if q.size() >= 3 and absf(_area(q)) > 30.0:
			_prism(q, g - 1.5, g + HORTUS_LOBBY, HORTUS_GLASS.darkened(0.2), Color.TRANSPARENT,
					skin_use(S_DARK, Use.LOBBY), M_STONE)
	var office_sills := [g + 5.75, g + 9.5, g + 13.25, g + 17.0]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var middle := (a + b) * 0.5
		var court := Geometry2D.is_point_in_polygon(middle + out * 3.0, hull)
		_mode = M_STONE
		_wall(a, b, g + HORTUS_LOBBY, g + 21.15, out, HORTUS_STONE)
		_mode = M_STONE if court else skin_use(S_FINS, Use.OFFICE)
		_wall(a, b, g + 21.15, g + HORTUS_OFFICE_TOP - 0.36, out, HORTUS_STONE if court else HORTUS_GLASS)
		_mode = M_STONE
		_wall(a, b, g + HORTUS_OFFICE_TOP - 0.36, g + HORTUS_OFFICE_TOP, out, HORTUS_COPING)
		if width < 3.0 or (flats.size() >= 3 and Geometry2D.is_point_in_polygon(middle + out, flats)):
			continue
		# Stone bays dominate. The tall glass breaks are on the two long street elevations.
		var curtain := not court and width > 45.0
		if curtain:
			_kbox(width * 0.40, width * 0.61, -0.07, 0.13, g + HORTUS_LOBBY, g + 20.95,
					HORTUS_GLASS, skin_use(S_GRID, Use.OFFICE))
		var bays := maxi(1, roundi(width / 2.8))
		var axes: Array = []
		for bay in bays:
			var u := width * (float(bay) + 0.5) / float(bays)
			if not curtain or u + 0.9 < width * 0.40 or u - 0.9 > width * 0.61:
				axes.append(u)
		kit_panes(axes, office_sills, 1.45, 1.95, HORTUS_GLASS.darkened(0.2), 0.07)
		if court:
			kit_panes(axes, [g + 21.75], 1.45, 1.9, HORTUS_GLASS, 0.07)
		elif width >= HORTUS_PIER:
			var count := floori(width / HORTUS_PIER)
			for k in range(1, count):
				_lbox(width * float(k) / float(count), -HORTUS_RECESS * 0.5, 0.25, 0.25,
						g - 0.5, g + HORTUS_LOBBY, HORTUS_STONE)
	# A dark walkway along the edge, the beige gravel a step higher inside it.
	_cap(ring, g + HORTUS_OFFICE_TOP, HORTUS_COPING.lightened(0.12))
	for q: PackedVector2Array in Geometry2D.offset_polygon(ring, -1.7, Geometry2D.JOIN_MITER):
		if q.size() >= 3 and absf(_area(q)) > 30.0:
			_prism(q, g + HORTUS_OFFICE_TOP, g + HORTUS_OFFICE_TOP + 0.4, HORTUS_STONE, HORTUS_ROOF, M_STONE, M_STONE)
	_collide(ring)
	if flats.size() >= 3:
		# Drewniana has a flat gravel roof and pale walls up to the coping.
		_prism(flats, g - 1.5, g + HORTUS_FLATS_TOP - 0.38, HORTUS_PLASTER, Color.TRANSPARENT,
				skin_use(S_PUNCHED, Use.FLAT), M_STONE)
		_prism(flats, g + HORTUS_FLATS_TOP - 0.38, g + HORTUS_FLATS_TOP,
				HORTUS_COPING, HORTUS_ROOF.lightened(0.06), M_STONE, M_STONE)
		for i in flats.size():
			var a := flats[i]
			var b := flats[(i + 1) % flats.size()]
			var middle := (a + b) * 0.5
			var out := _out(flats, a, b)
			if out.dot((Vector2(112, -548) - middle).normalized()) < 0.65 or a.distance_to(b) < 7.0:
				continue
			var width := kit_front_out(a, b, out)
			kit_face(-0.07)
			var stacks := 2 if width > 17.0 else 1
			for k in stacks:
				var u := width * (float(k) + 0.5) / float(stacks)
				for y: float in [g + 5.9, g + 8.85, g + 11.8, g + 14.75, g + 17.7, g + 20.65]:
					kit_balcony_run(u - 2.05, u + 2.05, y, Rail.SOLID,
							HORTUS_PLASTER.darkened(0.35), HORTUS_PLASTER, 1.16)
		_collide(flats)
	# Grey service decks between the gravel fields: the Topiel corner, the Zajęcza end, the cross wing.
	_a = Vector2(0.894, -0.448).normalized()
	_b = Vector2(-_a.y, _a.x)
	for unit: Vector4 in [Vector4(66.0, -558.0, 8.0, 6.0), Vector4(86.5, -526.0, 4.6, 8.5),
			Vector4(118.0, -584.0, 5.0, 4.6)]:
		_o = Vector2(unit.x, unit.y)
		var on_flats := flats.size() >= 3 and Geometry2D.is_point_in_polygon(_o, flats)
		var y := g + (HORTUS_FLATS_TOP if on_flats else HORTUS_OFFICE_TOP + 0.4)
		for q: PackedVector2Array in Geometry2D.intersect_polygons(_rect(0, 0, unit.z, unit.w), flats if on_flats else ring):
			_prism(q, y, y + 0.22, HORTUS_COPING, HORTUS_DECK, M_STONE, M_STONE)
	# Raised plant zones at the Topiel corner, the cross wing and the Drewniana roof.
	for unit: Vector4 in [Vector4(64, -555, 4.4, 2.65), Vector4(86.5, -520, 2.5, 7.0),
			Vector4(116.0, -515.5, 10.2, 1.6), Vector4(103.5, -558.0, 1.6, 1.0),
			Vector4(101, -581, 3.0, 2.15), Vector4(128.5, -591.5, 3.05, 3.1),
			Vector4(136, -573.7, 2.05, 4.25)]:
		_o = Vector2(unit.x, unit.y)
		var on_flats := flats.size() >= 3 and Geometry2D.is_point_in_polygon(_o, flats)
		var deck := flats if on_flats else ring
		if not Geometry2D.is_point_in_polygon(_o, deck):
			continue
		var y := g + (HORTUS_FLATS_TOP if on_flats else HORTUS_OFFICE_TOP)
		_lbox(0, 0, unit.z, unit.w, y, y + 0.66, HORTUS_COPING, M_STONE)
		_lbox(-unit.z * 0.23, 0, unit.z * 0.7, unit.w * 0.73, y + 0.66, y + 1.64,
				HORTUS_COPING.lightened(0.15), M_STONE, HORTUS_STONE)


## Moderna: the restored half of the Zajęcza front and the taller frame built around it.
const MODERNA_PLASTER := Color("#dcd4c6")
const MODERNA_FRAME := Color("#b6b5ae")
const MODERNA_GLASS := Color("#4c5966")
const MODERNA_ROOF := Color("#686b6e")
const MODERNA_OLD := 13.6
const MODERNA_BODY := 17.8
const MODERNA_PENT := 21.2


func _find_moderna() -> void:
	var outline := _landmark("Moderna Powiśle")
	if outline.size() >= 3:
		_add_site("moderna", [outline, Geometry2D.convex_hull(outline)])
		if not sites.is_empty() and sites[-1]["key"] == "moderna":
			sites[-1]["ring"] = _simplify(outline, 0.35)


func _build_moderna(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	var front := 0
	for i in ring.size():
		if ring[(i + 1) % ring.size()].distance_to(ring[i]) > ring[(front + 1) % ring.size()].distance_to(ring[front]):
			front = i
	var p0 := ring[front]
	var p1 := ring[(front + 1) % ring.size()]
	if p0.x > p1.x:
		var southwest := p1
		p1 = p0
		p0 = southwest
	_o = p0
	_a = (p1 - p0).normalized()
	_b = _out(ring, p0, p1)
	kit_face(0.0)
	_g = _ground_under(ring)
	var g := _g
	var width := p0.distance_to(p1)
	var join := width * 0.49
	# The pre-war face is the northeast half along Zajęcza. Both halves sit on the same shop floor.
	_mode = skin_use(S_DARK, Use.LOBBY)
	_wall(p0, p1, g - 1.5, g + 3.8, _b, MODERNA_GLASS)
	_mode = M_STONE
	_wall(p0, _w(join, 0), g + 3.8, g + MODERNA_BODY, _b, MODERNA_FRAME)
	_wall(_w(join, 0), p1, g + 3.8, g + MODERNA_OLD, _b, MODERNA_PLASTER)
	kit_ledge(join, width - 0.12, g + MODERNA_OLD - 0.27, 0.27, MODERNA_PLASTER.lightened(0.08), 0.23)
	var old_axes: Array = []
	for k in 5:
		old_axes.append(lerpf(join, width, (float(k) + 0.5) / 5.0))
	kit_panes(old_axes, [g + 4.55, g + 7.55, g + 10.55], 1.25, 1.95, MODERNA_GLASS, 0.07)
	_mode = skin_use(S_RIBBON, Use.FLAT)
	_wall(_w(join, 0), p1, g + MODERNA_OLD, g + MODERNA_BODY, _b, MODERNA_GLASS)
	for j in 4:
		var y := g + 4.0 + float(j) * 3.1
		kit_panes([join * 0.18, join * 0.5, join * 0.82], [y + 0.08], join * 0.255, 2.55, MODERNA_GLASS, 0.07)
		kit_face(-0.07)
		kit_balcony_run(0.5, join - 0.3, y, Rail.GLASS, MODERNA_GLASS.lightened(0.19), MODERNA_FRAME, 0.9)
		kit_face(0.0)
	for i in ring.size():
		if i == front:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_mode = M_STONE if out.dot(Vector2(-0.87, 0.5)) > 0.8 else skin_use(S_PUNCHED, Use.FLAT)
		_wall(a, b, g - 1.5, g + MODERNA_BODY, out, MODERNA_FRAME)
	_mode = M_STONE
	_cap(ring, g + MODERNA_BODY, MODERNA_ROOF.lightened(0.10))
	# The street elevation constrains the upper storeys. The older aerial leaves the rear roof unresolved.
	var upper_band := _rect(width * 0.5, -7.6, width * 0.5 + 2.0, 7.18)
	for q: PackedVector2Array in Geometry2D.intersect_polygons(ring, upper_band):
		if absf(_area(q)) < 20.0:
			continue
		_prism(q, g + MODERNA_BODY, g + MODERNA_PENT - 0.35, MODERNA_GLASS, Color.TRANSPARENT,
				skin_use(S_RIBBON, Use.FLAT), M_STONE)
		_prism(q, g + MODERNA_PENT - 0.35, g + MODERNA_PENT, MODERNA_FRAME, MODERNA_ROOF, M_STONE, M_STONE)
	_collide(ring)


## Flisac (Tamka 2, the Ghelamco apartments by the Świętokrzyski bridge, 2022; F's photos
## 2026-11-13, street photos 2022-2025): a stone-grid block on Tamka's north side, between the church
## of St Thérèse and the stone cube of Wybrzeże Kościuszkowskie 43. A narrow front on Tamka, a long
## one on the side street by the church (the shops), and a wing behind the cube. Dark shop glass on the
## ground floor, four floors of pale stone grid (3.6 m bays, big dark windows, a copper blind here and
## there, a few loggias), a dark coping, then two set-back floors behind a glass balustrade under green
## roofs. The court side by the cube is clad in bronze fins. Moved here 2026-12-22: the first
## model stood on the wrong side of Tamka, inside No. 41's walls. The shops' names are parodies
## (KAWOBIURKO, KAROLEK, WINOSTORY). Spec docs/landmarks/specs/flisac.md.
const FLISAC_AT: Array[Vector2] = [Vector2(400.0, -608.0), Vector2(404.0, -638.0)]  # points in its two mapped parts
const FLISAC_RING := [Vector2(402.8, -648.8), Vector2(416.4, -632.0), Vector2(407.8, -625.1), Vector2(404.0, -629.7),
		Vector2(394.8, -623.4), Vector2(419.7, -592.3), Vector2(410.3, -584.4), Vector2(392.1, -597.6),
		Vector2(385.8, -605.4), Vector2(380.9, -612.3), Vector2(376.4, -608.8), Vector2(365.6, -622.8)]
const FLISAC_COURT := Vector2(414.0, -616.0)    # the court between it and the cube
const FLISAC_CORNER := Vector2(401.2, -591.0)   # the shop front by the church: its middle
const FLISAC_TAMKA := Vector2(415.0, -588.3)    # the Tamka front's middle
const FLISAC_WYBRZEZE := Vector2(409.6, -640.4) # the river front's middle
const FLISAC_STONE_UP := Color("#dcd8d0")
const FLISAC_GOLD := Color("#94703f")    # the courtyard side's bronze fin screen
const FLISAC_FRAME := Color("#33363a")
const FLISAC_GLASS := Color("#43505b")
const FLISAC_SHOP := Color("#2f3a42")
const FLISAC_COPPER := Color("#b9733f")
const FLISAC_COPING := Color("#3d4044")
const FLISAC_GREEN := Color("#7b9a55")
const FLISAC_PALE := Color("#a9bcc4")
const FLISAC_GROUND := 4.6
const FLISAC_FLOOR := 3.2
const FLISAC_FLOORS := 4
const FLISAC_BAY := 3.6
const FLISAC_SETBACK := 3.6


func _find_flisac() -> void:
	var zone: Array = []
	for at in FLISAC_AT:
		var part := _tallest_at(at)
		if part.size() >= 3:
			zone.append(part)
	if zone.size() == FLISAC_AT.size():
		_add_site("flisac", zone)


## The edge of `ring` whose middle is nearest `at`.
func _edge_near(ring: PackedVector2Array, at: Vector2) -> int:
	var best := 0
	var d := INF
	for i in ring.size():
		var m := (ring[i] + ring[(i + 1) % ring.size()]) * 0.5
		if m.distance_to(at) < d:
			d = m.distance_to(at)
			best = i
	return best


## A flat panel on a wall: along-wall metres u0..u1 from `a` (direction `d`), absolute heights
## y0..y1, standing `off` metres out of the wall plane (`run`: the wall's distance along the facade).
func _fl_quad(a: Vector2, d: Vector2, n: Vector2, run: float, u0: float, u1: float, y0: float, y1: float,
		off: float, col: Color, mode: float) -> void:
	if u1 <= u0 or y1 <= y0:
		return
	var p0 := a + d * u0 + n * off
	var p1 := a + d * u1 + n * off
	var keep := _mode
	_mode = mode
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
			Vector3(n.x, 0.0, n.y), col, Vector2(run + u0, y0 - _g), Vector2(run + u1, y0 - _g),
			Vector2(run + u1, y1 - _g), Vector2(run + u0, y1 - _g), y1 - _g)
	_mode = keep


## The windows of a stack of floors along every edge of `ring`: a dark frame, a pane lit by chance
## at night, and now and then a copper blind or a loggia (a deep dark opening with a glass rail).
func _fl_windows(ring: PackedVector2Array, y_first: float, floors: int, floor_h: float, sill: float, win_h: float,
		win_w: float, loggias: bool) -> void:
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var len := a.distance_to(b)
		if len >= 4.5:
			var n := _out(ring, a, b)
			var d := (b - a) / len
			var bays := maxi(1, roundi(len / FLISAC_BAY))
			var step := len / float(bays)
			for k in bays:
				var uc := (float(k) + 0.5) * step
				for f in floors:
					var y0 := y_first + f * floor_h + sill
					var r := fposmod(sin(float(i * 131 + k * 17 + f * 31) * 12.9898) * 43758.5453, 1.0)
					var half := win_w * 0.5
					if loggias and r < 0.14:
						_fl_quad(a, d, n, run, uc - half - 0.3, uc + half + 0.3, y0 - 0.1, y0 + win_h + 0.1, 0.06, FLISAC_FRAME.darkened(0.3), M_STONE)
						_fl_quad(a, d, n, run, uc - half - 0.15, uc + half + 0.15, y0 + 1.0, y0 + win_h, 0.09, FLISAC_FRAME, _pane_at(run + uc, y0))
						_fl_quad(a, d, n, run, uc - half - 0.3, uc + half + 0.3, y0 - 0.1, y0 + 1.0, 0.15, FLISAC_PALE, M_STONE)
						continue
					_fl_quad(a, d, n, run, uc - half - 0.08, uc + half + 0.08, y0 - 0.08, y0 + win_h + 0.08, 0.06, FLISAC_FRAME, M_STONE)
					_fl_quad(a, d, n, run, uc - half, uc + half, y0, y0 + win_h, 0.09, FLISAC_GLASS, _pane_at(run + uc, y0))
					if r > 0.8:
						_fl_quad(a, d, n, run, uc - half, uc + half, y0 + win_h * 0.45, y0 + win_h, 0.12, FLISAC_COPPER, M_STONE)
		run += len


## The ground floor: dark shop glass between the stone piers, a dark fascia over it.
func _fl_shops(ring: PackedVector2Array, g: float) -> void:
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var len := a.distance_to(b)
		if len >= 4.5:
			var n := _out(ring, a, b)
			var d := (b - a) / len
			var bays := maxi(1, roundi(len / FLISAC_BAY))
			var step := len / float(bays)
			for k in bays:
				var uc := (float(k) + 0.5) * step
				var half := step * 0.5 - 0.62
				_fl_quad(a, d, n, run, uc - half - 0.06, uc + half + 0.06, g + 0.28, g + 4.0, 0.03, FLISAC_FRAME, M_STONE)
				_fl_quad(a, d, n, run, uc - half, uc + half, g + 0.35, g + 3.92, 0.06, FLISAC_SHOP, _pane_at(run + uc, g))
			_fl_quad(a, d, n, run, 0.0, len, g + 4.0, g + 4.6, 0.05, FLISAC_COPING, M_STONE)
		run += len


func _build_flisac(_site: Dictionary) -> void:
	var ring := kit_ccw(PackedVector2Array(FLISAC_RING))
	_o = Vector2.ZERO
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var top1 := g + FLISAC_GROUND + FLISAC_FLOORS * FLISAC_FLOOR
	var top2 := top1 + 0.4 + 3.1
	var top3 := top2 + 0.4 + 3.1
	# the wings: stone walls, a dark coping, the roof terrace green, a glass balustrade round it
	_prism(ring, g - 1.5, top1 - 0.15, FLISAC_STONE, none, M_STONE, M_STONE)
	for q: PackedVector2Array in Geometry2D.offset_polygon(ring, 0.1, Geometry2D.JOIN_MITER):
		_prism(q, top1 - 0.15, top1 + 0.35, FLISAC_COPING, FLISAC_GREEN, M_STONE, M_STONE)
	_fl_shops(ring, g)
	_fl_windows(ring, g + FLISAC_GROUND, FLISAC_FLOORS, FLISAC_FLOOR, 0.55, 2.4, 2.45, true)
	_flisac_fins(ring, g + FLISAC_GROUND + 0.25, top1 - 0.15)
	for q: PackedVector2Array in Geometry2D.offset_polygon(ring, -0.5, Geometry2D.JOIN_MITER):
		_prism(q, top1 + 0.35, top1 + 1.35, FLISAC_PALE, none, M_STONE, M_STONE)
	# two stepped floors over the five full ones: a set-back floor with a green roof all round, then
	# a smaller second step that stays clear of the corner, so the corner keeps a big terrace
	var inset := Geometry2D.offset_polygon(ring, -FLISAC_SETBACK, Geometry2D.JOIN_MITER)
	var corner := PackedVector2Array()
	for k in 8:
		corner.append(FLISAC_CORNER + Vector2.from_angle(TAU * k / 8.0) * 17.0)
	for q: PackedVector2Array in inset:
		if q.size() < 3 or absf(_area(q)) < 60.0 or Geometry2D.is_polygon_clockwise(q):
			continue
		var upper := _simplify(q, 0.5)
		_prism(upper, top1 + 0.35, top2 - 0.2, FLISAC_STONE_UP, none, M_STONE, M_STONE)
		for c: PackedVector2Array in Geometry2D.offset_polygon(upper, 0.1, Geometry2D.JOIN_MITER):
			_prism(c, top2 - 0.2, top2 + 0.3, FLISAC_COPING, FLISAC_GREEN, M_STONE, M_STONE)
		_fl_windows(upper, top1 + 0.35, 1, 3.1, 0.3, 2.5, 2.6, false)
		_collide(upper)
		for s2: PackedVector2Array in Geometry2D.offset_polygon(upper, -2.4, Geometry2D.JOIN_MITER):
			if s2.size() < 3 or Geometry2D.is_polygon_clockwise(s2):
				continue
			for top: PackedVector2Array in Geometry2D.clip_polygons(s2, corner):
				if top.size() < 3 or absf(_area(top)) < 50.0 or Geometry2D.is_polygon_clockwise(top):
					continue
				var step := _simplify(top, 0.5)
				_prism(step, top2 + 0.3, top3 - 0.2, FLISAC_STONE_UP, none, M_STONE, M_STONE)
				for c: PackedVector2Array in Geometry2D.offset_polygon(step, 0.1, Geometry2D.JOIN_MITER):
					_prism(c, top3 - 0.2, top3 + 0.3, FLISAC_COPING, FLISAC_GREEN, M_STONE, M_STONE)
				_fl_windows(step, top2 + 0.3, 1, 3.1, 0.3, 2.5, 2.6, false)
				_flisac_roof(step, top3 + 0.3)
				_collide(step)
	_flisac_corner(ring, g)
	_collide(ring)
	pocket_rings.append(ring)


## The courtyard side's bronze fin screen: a deep fin between every bay on the walls that face the
## court by the cube (the street fronts stay pale stone), up the full floors.
func _flisac_fins(ring: PackedVector2Array, y0: float, y1: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var len := a.distance_to(b)
		if len < 4.5:
			continue
		var n := _out(ring, a, b)
		var m := (a + b) * 0.5
		if n.dot(FLISAC_COURT - m) <= 0.0 or m.distance_to(FLISAC_COURT) > 20.0:
			continue
		var d := (b - a) / len
		var bays := maxi(1, roundi(len / FLISAC_BAY))
		var step := len / float(bays)
		_fl_quad(a, d, n, 0.0, 0.0, len, y0, y1, 0.035, FLISAC_GOLD.darkened(0.15), M_STONE)
		for k in range(1, bays):
			var p := a + d * (step * k)
			_prism(PackedVector2Array([p - d * 0.3 - n * 0.05, p + d * 0.3 - n * 0.05, p + d * 0.3 + n * 0.4, p - d * 0.3 + n * 0.4]),
					y0, y1, FLISAC_GOLD, FLISAC_GOLD, M_STONE, M_STONE)


## The corner café and the shops' names: a white canopy on posts over the terrace on the chamfer,
## hedges along the Tamka front, and the parody names in neon on the fascia.
func _flisac_corner(ring: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var e := _edge_near(ring, FLISAC_CORNER)
	var a := ring[e]
	var b := ring[(e + 1) % ring.size()]
	var len := a.distance_to(b)
	var n := _out(ring, a, b)
	var d := (b - a) / len
	var mid := len * 0.5
	var span := minf(len * 0.5 - 1.0, 5.5)
	var canopy := PackedVector2Array([a + d * (mid - span) + n * 0.4, a + d * (mid + span) + n * 0.4,
			a + d * (mid + span) + n * 4.0, a + d * (mid - span) + n * 4.0])
	_prism(canopy, g + 3.15, g + 3.45, Color("#ebe7dd"), Color("#f4f1e8"), M_STONE, M_STONE)
	for u: float in [-span + 0.2, span - 0.2]:
		_prism(PackedVector2Array([a + d * (mid + u) + n * 3.8, a + d * (mid + u + 0.12) + n * 3.8,
				a + d * (mid + u + 0.12) + n * 3.92, a + d * (mid + u) + n * 3.92]), g, g + 3.15, FLISAC_FRAME, none, M_STONE, M_STONE)
	# the terrace's low glass screen and the tables' dark tops under the canopy
	_prism(PackedVector2Array([a + d * (mid - span) + n * 4.0, a + d * (mid + span) + n * 4.0,
			a + d * (mid + span) + n * 4.06, a + d * (mid - span) + n * 4.06]), g + 0.1, g + 1.2, FLISAC_PALE, none, M_STONE, M_STONE)
	# solid up to the screen's top: a car stops at the terrace, not among the tables
	_collide_span(PackedVector2Array([a + d * (mid - span) + n * 0.4, a + d * (mid + span) + n * 0.4,
			a + d * (mid + span) + n * 4.06, a + d * (mid - span) + n * 4.06]), g, g + 1.2)
	for k in 4:
		var c := a + d * (mid - span + 1.6 + k * 2.5) + n * 2.3
		_prism(PackedVector2Array([c + Vector2(-0.4, -0.4), c + Vector2(0.4, -0.4), c + Vector2(0.4, 0.4), c + Vector2(-0.4, 0.4)]),
				g, g + 0.78, Color("#3a3c40"), Color("#3a3c40"), M_STONE, M_STONE)
	# hedges: low green boxes along the Tamka front's foot
	var t := _edge_near(ring, FLISAC_TAMKA)
	var ta := ring[t]
	var tb := ring[(t + 1) % ring.size()]
	var tl := ta.distance_to(tb)
	var tn := _out(ring, ta, tb)
	var td := (tb - ta) / tl
	for k in int(tl / 6.0):
		var u := 3.0 + 6.0 * k
		if u + 4.0 > tl:
			break
		var hedge := PackedVector2Array([ta + td * u + tn * 0.5, ta + td * (u + 4.0) + tn * 0.5, ta + td * (u + 4.0) + tn * 1.5, ta + td * u + tn * 1.5])
		_prism(hedge, g, g + 0.9, Color("#5d8344"), Color("#6f9a4f"), M_STONE, M_STONE)
		_collide_span(hedge, g, g + 0.9)
	# the shops' names: a coffee place on Tamka, a grocer's by the church, a wine shop at the back
	var tn3 := Vector3(tn.x, 0.0, tn.y)
	var at := ta + td * (tl * 0.5) + tn * 0.05
	signs.append(["KAWOBIURKO", Vector3(at.x, g + 4.02, at.y), tn3, 0.26, Color(1.0, 0.95, 0.85)])
	var at2 := a + d * (len - 5.0) + n * 0.05
	signs.append(["KAROLEK", Vector3(at2.x, g + 4.02, at2.y), Vector3(n.x, 0.0, n.y), 0.26, Color(0.2, 0.45, 1.0)])
	var w := _edge_near(ring, FLISAC_WYBRZEZE)
	var wa := ring[w]
	var wb := ring[(w + 1) % ring.size()]
	var wl := wa.distance_to(wb)
	var wn := _out(ring, wa, wb)
	var wd := (wb - wa) / wl
	var at3 := wa + wd * (wl * 0.5) + wn * 0.05
	signs.append(["WINOSTORY", Vector3(at3.x, g + 4.02, at3.y), Vector3(wn.x, 0.0, wn.y), 0.26, Color(1.0, 0.25, 0.25)])


## The green roof on the top floor: a lift core and air-conditioning boxes, planters of grass, and
## a glass-roofed pergola along the longest edge on posts.
func _flisac_roof(ring: PackedVector2Array, y: float) -> void:
	var none := Color(0, 0, 0, 0)
	var longest := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[longest].distance_to(ring[(longest + 1) % ring.size()]):
			longest = i
	var a := ring[longest]
	var b := ring[(longest + 1) % ring.size()]
	var len := a.distance_to(b)
	if len < 12.0:
		return
	var n := _out(ring, a, b)
	var d := (b - a) / len
	# the pergola: posts every 3.6 m, a glass roof
	var posts := int((len - 4.0) / 3.6)
	for k in posts + 1:
		var c := a + d * (2.0 + 3.6 * k) - n * 1.4
		for off: float in [0.0, -1.8]:
			var p := c + n * off
			_prism(PackedVector2Array([p + Vector2(-0.09, -0.09), p + Vector2(0.09, -0.09), p + Vector2(0.09, 0.09), p + Vector2(-0.09, 0.09)]),
					y, y + 2.9, FLISAC_FRAME, FLISAC_FRAME, M_STONE, M_STONE)
	_prism(PackedVector2Array([a + d * 1.8 - n * 0.4, a + d * (2.2 + 3.6 * posts) - n * 0.4, a + d * (2.2 + 3.6 * posts) - n * 3.4, a + d * 1.8 - n * 3.4]),
			y + 2.9, y + 3.02, FLISAC_PALE, FLISAC_PALE, M_STONE, M_STONE)
	# planters of grass behind it, dark green with pale tufts
	for k in int(len / 5.0):
		var p := a + d * (3.0 + 5.0 * k) - n * 4.3
		var q := PackedVector2Array([p, p + d * 2.4, p + d * 2.4 - n * 0.9, p - n * 0.9])
		_prism(q, y, y + 0.8, Color("#5f7a49"), Color("#a5ab62"), M_STONE, M_STONE)
	# the lift core and two air-conditioning boxes
	var c := (a + b) * 0.5 - n * 6.0
	_prism(PackedVector2Array([c + d * 3.0 - n * 2.0, c + d * 3.0 + n * 2.0, c - d * 3.0 + n * 2.0, c - d * 3.0 - n * 2.0]),
			y, y + 3.4, Color("#35383c"), Color("#4a4d52"), M_STONE, M_STONE)
	for k in 2:
		var p := c + d * (6.0 + 1.8 * k)
		_prism(PackedVector2Array([p + Vector2(-0.6, -0.6), p + Vector2(0.6, -0.6), p + Vector2(0.6, 0.6), p + Vector2(-0.6, 0.6)]),
				y, y + 1.1, Color("#51555a"), Color("#6b6f73"), M_STONE, M_STONE)


# --- Biblioteka Uniwersytecka (BUW) -------------------------------------------------------------

## The University Library on Dobra (Budzyński and Badowski, 1999; spec
## docs/landmarks/specs/buw.md, 2026-10-31): a glass block the size of its outline under the
## roof garden (2002), which OpenStreetMap maps lawn by lawn; on Dobra a screen of green copper
## plates covered in lines of old text, the entrance under two of them and four philosophers on
## columns before it; the other fronts glass behind a patina-green trellis. In the garden: the
## long glass roof over the central hall (the bare band between the mapped lawns) with its
## trusses, a second glass roof, two round lights and three copper roof houses (mapped parts).
## The cassette of the first ten minutes lies on the garden: the only flat roof here.
## The upper deck stays at the earlier LoD2 datum. The hall roof and arm follow their
## shared OSM footprint (2026-11-29 3D Tiles massing check).
## Collegium Iuridicum IV (F's photos, 2026-11-13): kept as the site's own villa model.
const CI4_NAME := "Wydział Prawa i Administracji UW. Collegium Iuridicum IV"
const CI4_EAVE := 10.8
const CI4_ROOF := 2.6
const CI4_TOWER := 15.0
const CI4_SPIRE_H := 11.5   # the glass spire over the tower's cornice
const CI4_RIVER := Vector2(0.745, -0.667)  # towards Wybrzeże Kościuszkowskie
const CI4_RENDER := Color("#8e9293")
const CI4_STONE := Color("#dcd8ce")
const CI4_GLASS := Color("#2d3537")
const CI4_ROOF_COL := Color("#6f777b")
const CI4_SPIRE := Color("#a7c2bb")
const BUW_FRONT := Vector2(-15.1, -965.9)
const BUW_FRONT_AXIS := Vector2(0.667, 0.745)
const BUW_HALL := Vector2(59.8, -953.95)
const BUW_HALL_AXIS := Vector2(0.8916, -0.4529)
const BUW_HALL_SIZE := Vector2(28.2, 11.9)
# Paired eaves along the Dobra arm, including the two corners of its junction with the hall.
const BUW_ARM := [
	[Vector2(9.0, -974.7), Vector2(15.6, -978.8)],
	[Vector2(16.8, -964.2), Vector2(22.2, -965.6)],
	[Vector2(20.7, -956.0), Vector2(29.3, -951.7)],
	[Vector2(24.6, -938.5), Vector2(40.0, -930.7)],
	[Vector2(38.3, -921.8), Vector2(43.5, -923.7)],
	[Vector2(42.8, -911.4), Vector2(48.8, -913.3)],
]
const BUW_WALKS := [[Vector2(33.0, -954.8), Vector2(46.5, -930.0)], [Vector2(25.0, -970.2), Vector2(15.5, -950.7)]]
const BUW_PLAZA := Vector3(55.6, -986.4, 3.1)
const BUW_MOUND := Vector2(101.8, -952.0)
const BUW_MOUND_SIZE := Vector2(7.6, 11.2)
const BUW_ROOF_PAVILION := Vector4(76.7, -934.4, 13.3, 2.8)
## white pavilions: x, z, half width (along BUW_HALL_AXIS), half length (across it)
const BUW_PAVILIONS := [Vector4(44.6, -927.9, 2.2, 3.6), Vector4(51.5, -933.0, 2.2, 2.8),
		Vector4(89.2, -951.0, 1.35, 2.4), Vector4(108.8, -960.0, 1.4, 2.4)]
## the small white domes on brown rings along the south lawn
const BUW_DOMES := [Vector2(64.4, -936.4), Vector2(70.2, -940.3), Vector2(77.5, -943.0), Vector2(84.1, -946.5)]
## the south garden's paths (2.5 m, the deck's paving between the beds): the main one from the
## oculus's ring west along the notch to the south-west corner, a loop round the notch's
## corner, one up to the field's east corner, one round the pavilions
const BUW_PATHS := [
	[Vector2(113.0, -942.5), Vector2(104.0, -944.5), Vector2(97.0, -943.5), Vector2(90.0, -940.5), Vector2(82.0, -938.0),
			Vector2(74.5, -935.5), Vector2(68.0, -932.5), Vector2(62.0, -928.0), Vector2(55.5, -925.0), Vector2(51.5, -921.0),
			Vector2(51.5, -915.5)],
	[Vector2(97.0, -943.5), Vector2(99.5, -936.0), Vector2(103.0, -930.0), Vector2(109.0, -927.5), Vector2(116.5, -931.0),
			Vector2(119.0, -937.5)],
	[Vector2(86.0, -939.0), Vector2(87.5, -944.5), Vector2(92.0, -948.0)],
	[Vector2(62.0, -928.0), Vector2(56.5, -929.0), Vector2(48.5, -937.0), Vector2(44.5, -941.5)],
	# F (v4 pin 3, 2026-12-11): the lawn between the oculus and the lookout, planted thick in the 3D
	# Tiles: the stair's foot (BUW_ROUND_IN's end) to the oculus's ring, a loop north of it, a spur south
	[Vector2(147.5, -947.3), Vector2(142.5, -947.7), Vector2(137.5, -947.5)],
	[Vector2(143.5, -947.6), Vector2(143.2, -953.0), Vector2(139.5, -958.0), Vector2(133.0, -961.5)],
	[Vector2(144.0, -947.6), Vector2(146.0, -943.0), Vector2(142.5, -940.2)],
]
const BUW_PATH_W := 2.5
const BUW_RING_W := 4.0      # the paved ring round the oculus
## the south notch over the court: the band is narrower and greener there (the Mac's check)
const BUW_NOTCH := [Vector2(56.0, -921.0), Vector2(93.5, -941.0), Vector2(101.5, -925.0), Vector2(107.0, -913.0),
		Vector2(79.0, -898.5), Vector2(64.0, -906.0)]
const BUW_NOTCH_W := 3.0
const BUW_NOTCH_BAND := Color("#4f9068")
const BUW_SHRUB := Color("#3f5e36")
const BUW_HEATHER := Color("#7b5d6a")
const BUW_EARTH := Color("#7a5a44")
const BUW_FLOWERS := [Color("#d9c23e"), Color("#d9873a"), Color("#b8343f"), Color("#8b4f9e"), Color("#e07ba0")]
const BUW_WHITE := Color("#e2e0d6")
## How far from the round corner's centre (m) the walls' ivy stays low and leaves the windows bare.
const BUW_IVY_CLEAR := 12.0
## and within this (m) the wall's piers are bare, the window bays whole.
const BUW_IVY_BARE := 8.0
const BUW_BAND_DROP := 2.5 # and how far under the roof its outer edge (the walls' top) is
const BUW_BAND := Color("#5f9f86")  # the vault's green glass
const BUW_PAVING := Color("#c9c4b4")
const BUW_DARK := Color("#2f3a38")
const BUW_LIGHT := Vector2(108.5, -979.3)  # a point in the second glass roof's mapped part
const BUW_COPPER := Color("#5a9a80")  # F's photos: a richer verdigris
const BUW_INK := Color("#3e6252")
const BUW_PATINA := Color("#557f6b")
const BUW_DECK := Color("#a9a799")
const BUW_PARK := Color("#5f8f4a")
const BUW_LAWN := Color("#78a85a")
const BUW_SKY := Color("#7fae9c")
const BUW_VAULT_GLASS := Color("#7da5a7")
const BUW_DOOR := Color("#34423f")
const BUW_COLUMN := Color("#cfc9b8")
const BUW_BRONZE := Color("#4a4239")
## F's photos (2026-11-13): the fronts, the vault, the pink tower, the drums and the lower garden.
const BUW_COPPER_END := 76.5    # the copper screen along Dobra, metres from BUW_FRONT
const BUW_ATRIUM_END := 92.0    # the tall glass hall past it, to the white south block
const BUW_FRIEZE := 10.8        # the frieze's underside over the ground
const BUW_PAGE_PITCH := 6.375   # twelve copper pages under it
const BUW_PAGE_HALF := 2.2
const BUW_HALL_GLASS := Color("#6b9fb0")
const BUW_WALL := Color("#dad8cf")    # the off-white concrete of the other fronts
const BUW_BAY := 4.4
const BUW_FRAME := Color("#2f7a6c")   # the windows' teal frames
const BUW_PANE := Color("#3c5f60")
const BUW_IVY := [Color("#3e6233"), Color("#4b7139"), Color("#35562d"), Color("#56803f")]
const BUW_IVY_RED := Color("#7c3b2c")
const BUW_VAULT_STEPS := 3
const BUW_RIB := 3.6               # the vault's ribs apart
const BUW_RIB_COL := Color("#2e5c4a")
const BUW_RAIL := Color("#a9c9b4")     # the walkways' pale green mesh railings
const BUW_RAIL_TOP := Color("#7fa892")
const BUW_BENCH := Color("#355a45")
const BUW_PINK := Color("#c34dc0")     # OSM's colour of the tower's parts
const BUW_PINK_AT := Vector2(55.0, -893.0)
const BUW_PINK_H := 11.6
const BUW_PINK_STOREY := 2.9
const BUW_DRUM_R := 1.5
## the river front (Wybrzeże Kościuszkowskie): its edge's box and direction, copper window frames,
## and the round louvred shafts (F's photo, 2026-12-11): radius, rise over the roof, the mapped vents' box
const BUW_WYB_BOX := Rect2(108.0, -1006.0, 56.0, 62.0)
const BUW_WYB_AXIS := Vector2(0.631, 0.775)
const BUW_WYB_FRAME := Color("#3f8a72")
const BUW_WYB_SHAFTS := Rect2(138.0, -975.0, 17.0, 21.0)
const BUW_SHAFT_R := 1.65
const BUW_SHAFT_UP := 4.5
const BUW_DRUM_UP := 3.0               # the drums' tops over the deck
const BUW_CONCRETE := Color("#bcb9b0")
const BUW_SLIT := Color("#3b3e3d")
## The round corner at Lipowa and Wybrzeże Kościuszkowskie (F, 2026-11-20, his photos and the street
## photos): the walls round it in green-framed glass, the vault over it a ribbed glass dome, and on the
## dome's top the steel drum of the viewing platform, a mesh stair down to the garden's path (OSM's
## footway from 145, -946 to 159, -945). BUW_ROUND_C, BUW_ROUND_R, BUW_ROUND_IN: in shared.gd (the cafe's crowd plan reads them).
const BUW_ROTUNDA_R := 6.0      # the dome's foot (its centre 1.5 m in from the arc's)
const BUW_ROTUNDA_TOP := 1.0    # the dome's top (the drum's foot) over the deck
const BUW_LOOKOUT_R := 3.0      # the drum
const BUW_LOOKOUT_UP := 3.3     # its floor over the deck
const BUW_LOOKOUT := Vector2(156.73, -945.31)   # the drum's centre: BUW_ROUND_C + BUW_ROUND_IN * 1.5
const BUW_STAIR_RUN := 6.4
const BUW_STEEL_DRUM := Color("#8e989a")
const BUW_GRATING := Color("#5d6466")
const BUW_HANDRAIL := Color("#6f8fae")   # the platform's tube handrail (the photos: pale steel blue)
const BUW_BINOCULAR := Color("#e0782e")
## (F, 2026-12-11, his Street View photos): pale grey concrete walls, thick green window frames, a dark
## shopfront under a green trellis, ivy with red-brown leaves, an open steel-mesh dome on a copper-green band.
const BUW_ROTUNDA_WALL := Color("#bdbab1")
const BUW_ROTUNDA_FRAME := Color("#2c7a63")
const BUW_ROTUNDA_SHOP := Color("#2f3d3e")
const BUW_TRELLIS := Color("#2f4a36")
const BUW_IVY_BROWN := Color("#8a4b31")
const BUW_ROTUNDA_COPPER := Color("#5d8f79")
## The stone portal on the corner (F's photos: 1886-1936 carved on its lintel): its centre's distance from
## BUW_ROUND_C, and the stone, the shadow of a joint, the moss on the cornice.
const BUW_PORTAL_MID := 4.5
const BUW_PORTAL_STONE := Color("#bcb8aa")
const BUW_PORTAL_JOINT := Color("#a6a294")
const BUW_PORTAL_MOSS := Color("#7f8a68")
const BUW_ROTUNDA_RIB := Color("#2f6250")
## The oculus (F's photos and the garden's: a funnel of glass panes sinking into the reading rooms,
## not a dome): its foot's radius as a share of the rim's, and how deep it goes under the deck.
const BUW_FUNNEL_FOOT := 0.42
const BUW_FUNNEL_DEEP := 5.5
const BUW_FUNNEL_BLUE := Color("#5d7fa3")
const BUW_FUNNEL_PALE := Color("#b9cad6")
## The ivy hill (F's photos): a big rounded mound all in ivy, reddening in autumn, a small opening on
## its top; BUW_MOUND_RISE over the deck.
const BUW_MOUND_RISE := 5.1
const BUW_MOUND_RED := Color("#932f3e")
## Boskajola, the pizzeria under the lookout (F, 2026-11-20; a parody name): white square umbrellas
## over tables on the Lipowa pavement by the corner, and the old stone gate pier with its arched
## niche at the corner itself (F's photos). Its layout: shared.gd `boskajola_tables` (BUW_CAFE_* there).
## The scanned trees (centrum.json trees3d, game x, z) kept off the corner's front, on the reel camera's line to
## the portal and its tables: a 16 m plane tree and two 16 m conifers in the lawn north-east of the corner.
const BUW_TREES_FREE: Array[Vector2] = [Vector2(169.9, -977.3), Vector2(170.6, -999.9), Vector2(169.7, -1007.1)]
const BUW_UMBRELLA := Color("#f1eee6")
const BUW_LOWER_DOME := Vector2(20.3, -1004.0)
const BUW_GARDEN_ORIGIN := Vector2(7.4, -1029.2)
const BUW_GARDEN_PATHS := [0.0, 9.6, 23.7, 43.4]
const BUW_WATER := Color("#4d7f86")
const BUW_POOL := Vector2(53.0, -1060.1)
const BUW_POOL_R := 2.6
const BUW_STEEL := Color("#8d9693")


func _find_buw() -> void:
	var outline := _landmark("Biblioteka Uniwersytecka")
	if outline.size() < 3:
		return
	var pink_pts := PackedVector2Array()
	var neighbours: Array[PackedVector2Array] = []
	var vents: Array[Vector3] = []
	var lower_dome := _circle(BUW_LOWER_DOME, 4.2, 16)
	var ci4 := PackedVector2Array()
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		var nm: String = bld.get("name", "")
		if nm == "Collegium Iuridicum II":
			neighbours.append(q)
		elif nm == CI4_NAME:
			ci4 = q
		elif String(bld.get("c", "")).to_upper() == "#C34DC0" and c.distance_to(BUW_PINK_AT) < 12.0:
			pink_pts.append_array(q)
		elif q.size() >= 10 and absf(_area(q)) < 10.0 and (
				Rect2(96.0, -996.0, 12.0, 9.0).has_point(c) or Rect2(138.0, -975.0, 17.0, 21.0).has_point(c)):
			vents.append(Vector3(c.x, c.y, sqrt(absf(_area(q)) / PI)))
	var pink := _hull(Geometry2D.convex_hull(pink_pts)) if pink_pts.size() >= 3 else PackedVector2Array()
	var zone: Array = [outline, lower_dome]
	if pink.size() >= 3:
		zone.append(pink)
	if ci4.size() >= 3:
		zone.append(ci4)
	for v: Vector3 in vents:
		zone.append(_circle(Vector2(v.x, v.y), v.z + 0.4, 8))
	_add_site("buw", zone, neighbours)
	if sites.is_empty() or sites[-1]["key"] != "buw":
		return
	var site: Dictionary = sites[-1]
	# The streamed mesh reaches past the replacement polygons into the lower garden.
	var box: Rect2 = site["box"]
	site["box"] = box.expand(BUW_POOL - Vector2(0.0, BUW_POOL_R + 0.4)).grow(0.1)
	site["ring"] = outline
	site["pink"] = pink
	site["ci4"] = ci4
	var houses: Array[Dictionary] = []
	var rounds: Array[Vector3] = []  # x, z, radius
	for bld in _parts_in(outline, func(b2: Dictionary) -> bool: return float(b2["h"]) > float(b2["mh"])):
		var q := _pts(bld["p"])
		var area := absf(_area(q))
		if float(bld["h"]) >= 13.5 or (q.size() == 4 and area < 60.0):
			houses.append(bld)  # the long roof house, the stair head (14 m), the lift head
		elif q.size() >= 19 and area < 300.0:
			var c := _centre(q)
			rounds.append(Vector3(c.x, c.y, sqrt(area / PI)))
		elif Geometry2D.is_point_in_polygon(BUW_LIGHT, q):
			site["light"] = q
	site["houses"] = houses
	# F's Pawilon reel frame (2026-12-11): the scanned plane tree north-east of the corner stood in front of the
	# portal and its tables; the builder's `_tree_blocked` skips it (a bake of the prebuilt city takes it away there).
	for tf: Vector2 in BUW_TREES_FREE:
		tree_free.append([tf, 1.5])
	site["rounds"] = rounds
	site["vents"] = vents
	if houses.is_empty() or rounds.is_empty():
		# The streamed city has the parts only from index.json's site_parts: an index split
		# before the library joined bake_sectors.py's SITE_NAMES lacks them.
		push_warning("landmarks: the University Library's roof parts are missing (houses %d, rounds %d): re-split the map, python3 -I tools/bake_sectors.py" % [houses.size(), rounds.size()])
	site["beds"] = _buw_beds(site)


## The roof garden's beds (found once, not per sector): every mapped park or lawn on the roof,
## biggest first, each clipped to the roof and kept off the glass roofs, the round lights, the
## roof houses and the beds before it. A cut that would leave a hole (a light inside a lawn)
## splits the piece through the hole first: a hole can't be drawn, and the two would overlap.
func _buw_beds(site: Dictionary) -> Array:
	var ring := _simplify(site["ring"], 0.8)
	# inside the sloped band round the edge
	var inner := _largest(Geometry2D.offset_polygon(ring, -BUW_BAND_W))
	var keep_off: Array[PackedVector2Array] = []
	keep_off.append(_grow(PackedVector2Array(BUW_FIELD), 0.5))
	keep_off.append(_buw_ellipse(1.0, 16))
	keep_off.append(_grow(_buw_pavilion(BUW_ROOF_PAVILION), 0.4))
	for pv: Vector4 in BUW_PAVILIONS:
		keep_off.append(_grow(_buw_pavilion(pv), 0.6))
	for d: Vector2 in BUW_DOMES:
		keep_off.append(_circle(d, 2.8, 8))
	# the south garden's paths: the deck shows between the beds they split
	for line: Array in BUW_PATHS:
		for piece in Geometry2D.offset_polyline(PackedVector2Array(line), BUW_PATH_W * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			if not Geometry2D.is_polygon_clockwise(piece):
				keep_off.append(_simplify(piece, 0.3))
	# the formal garden (its own grid of square beds, below) and its round plaza
	var formal := _buw_formal(inner)
	var beds: Array = []
	for f in formal:
		keep_off.append(f)
	var light: PackedVector2Array = site.get("light", PackedVector2Array())
	if light.size() >= 3:
		keep_off.append(light)
	for r: Vector3 in site["rounds"]:
		keep_off.append(_circle(Vector2(r.x, r.y), r.z + (BUW_RING_W + 0.3 if r.z > 6.0 else 3.1), 16))
	for h: Dictionary in site["houses"]:
		keep_off.append(_pts(h["p"]))
	beds.append_array(_buw_formal_beds(formal, keep_off))
	var areas: Array = []
	var box := _box_of([ring])
	for ar in data.get("areas", []):
		var k: String = ar.get("k", "")
		if k != "park" and k != "grass":
			continue
		var q := _pts(ar["p"])
		if q.size() >= 3 and box.intersects(_box_of([q])):
			areas.append([absf(_area(q)), q, BUW_PARK if k == "park" else BUW_LAWN])
	areas.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var drawn: Array[PackedVector2Array] = keep_off.duplicate()
	for ar: Array in areas:
		for piece in Geometry2D.intersect_polygons(ar[1], inner):
			if Geometry2D.is_polygon_clockwise(piece):
				continue
			var parts: Array[PackedVector2Array] = [piece]
			for d: PackedVector2Array in drawn:
				var next: Array[PackedVector2Array] = []
				for p in parts:
					next.append_array(_clip_whole(p, d))
				parts = next
			for p in parts:
				if absf(_area(p)) < 6.0:
					continue
				var bed := _simplify(p, 0.4)
				if bed.size() >= 3:
					beds.append([bed, _buw_bed_colour(bed, ar[2])])
					drawn.append(p)
	return beds


## The south half's beds (south of the glass field and the hill, the orthophoto): dark shrubs,
## purple-brown heather or lawn, by a steady hash of the bed's centre; the rest keep the map's.
func _buw_bed_colour(bed: PackedVector2Array, mapped: Color) -> Color:
	var c := _centre(bed)
	var b := Vector2(-BUW_HALL_AXIS.y, BUW_HALL_AXIS.x)
	if (c - BUW_HALL).dot(b) < BUW_HALL_SIZE.y + 2.0 or c.x > 118.0:
		return mapped
	var h := _buw_hash(roundf(c.x), roundf(c.y))
	return BUW_SHRUB if h < 0.34 else (BUW_HEATHER if h < 0.67 else BUW_LAWN)


## The hill's outline grown by `by` (an ellipse in the field's frame).
func _buw_ellipse(by: float, n: int) -> PackedVector2Array:
	var a := BUW_HALL_AXIS
	var b := Vector2(-a.y, a.x)
	var out := PackedVector2Array()
	for k in n:
		var t := TAU * float(k) / float(n)
		out.append(BUW_MOUND + a * cos(t) * BUW_MOUND_SIZE.x * by + b * sin(t) * BUW_MOUND_SIZE.y * by)
	return out


## A pavilion's plan: a rectangle along the field's frame.
func _buw_pavilion(v: Vector4) -> PackedVector2Array:
	var a := BUW_HALL_AXIS
	var b := Vector2(-a.y, a.x)
	var c := Vector2(v.x, v.y)
	return PackedVector2Array([c - a * v.z - b * v.w, c + a * v.z - b * v.w, c + a * v.z + b * v.w, c - a * v.z + b * v.w])


## The formal north part of the garden (the orthophoto): between the glass field's north-west
## side and the band, along the field; in the field's own frame.
func _buw_formal(inner: PackedVector2Array) -> Array[PackedVector2Array]:
	var a := BUW_HALL_AXIS
	var b := Vector2(-a.y, a.x)
	var hv := BUW_HALL_SIZE.y
	var c := BUW_HALL
	var box := PackedVector2Array([c + a * -26.0 + b * (-hv - 28.0), c + a * 25.0 + b * (-hv - 28.0),
			c + a * 25.0 + b * (-hv - 1.5), c + a * -26.0 + b * (-hv - 1.5)])
	var out: Array[PackedVector2Array] = []
	for piece in Geometry2D.intersect_polygons(box, inner):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			out.append(piece)
	return out


## The formal garden's lawn and flower beds follow the mapped grid around the round plaza.
func _buw_formal_beds(formal: Array[PackedVector2Array], keep_off: Array[PackedVector2Array]) -> Array:
	var a := BUW_HALL_AXIS
	var b := Vector2(-a.y, a.x)
	var plaza := Vector2(BUW_PLAZA.x, BUW_PLAZA.y)
	var off: Array[PackedVector2Array] = []
	for k in keep_off:
		if not formal.has(k):
			off.append(k)
	off.append(_circle(plaza, BUW_PLAZA.z + 1.0, 12))
	var beds: Array = []
	for i in range(-4, 3):
		for j in range(-1, 3):
			var o := plaza + a * (float(i) + 0.5) * 7.1 + b * (float(j) + 0.5) * 7.1
			var sq := PackedVector2Array([o - a * 2.5 - b * 2.5, o + a * 2.5 - b * 2.5, o + a * 2.5 + b * 2.5, o - a * 2.5 + b * 2.5])
			var col := Color("#839955") if (i + j) % 2 == 0 else Color("#91a15e")
			if o.distance_to(plaza) < 10.5:
				col = Color("#ad9550") if (i + j) % 2 == 0 else Color("#b29a62")
			for f in formal:
				for piece in Geometry2D.intersect_polygons(sq, f):
					if Geometry2D.is_polygon_clockwise(piece):
						continue
					var parts: Array[PackedVector2Array] = [piece]
					for d in off:
						var next: Array[PackedVector2Array] = []
						for p in parts:
							next.append_array(_clip_whole(p, d))
						parts = next
					for p in parts:
						if absf(_area(p)) > 2.0:
							beds.append([p, col])
	return beds


func _grow(q: PackedVector2Array, by: float) -> PackedVector2Array:
	return _largest(Geometry2D.offset_polygon(q, by))


## `p` minus `d` with no holes: where `d` lies inside `p`, `p` is cut in two through `d`'s
## centre first.
func _clip_whole(p: PackedVector2Array, d: PackedVector2Array, depth := 0) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var cut := Geometry2D.clip_polygons(p, d)
	var holed := false
	for c in cut:
		if Geometry2D.is_polygon_clockwise(c):
			holed = true
	if not holed:
		for c in cut:
			if c.size() >= 3:
				out.append(c)
		return out
	if depth > 3:
		return out  # left out rather than drawn over what is under it
	var x := _centre(d).x
	var box := _box_of([p]).grow(1.0)
	for half in [Rect2(box.position.x, box.position.y, x - box.position.x, box.size.y),
			Rect2(x, box.position.y, box.end.x - x, box.size.y)]:
		var r := PackedVector2Array([half.position, Vector2(half.end.x, half.position.y), half.end,
				Vector2(half.position.x, half.end.y)])
		for piece in Geometry2D.intersect_polygons(p, r):
			if not Geometry2D.is_polygon_clockwise(piece):
				out.append_array(_clip_whole(piece, d, depth + 1))
	return out


func _build_buw(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["ring"]
	var ring := _simplify(outline, 0.8)
	_g = _ground_under(outline)
	var g := _g
	var top := g + BUW_ROOF
	# The block (F's photos, 2026-11-13): glass behind the copper on Dobra, the tall glass hall
	# by the south corner, every other front off-white concrete with teal windows behind a
	# patina trellis and ivy; the paved deck inside the curved green glass vault all round.
	_buw_walls(ring, g, top - BUW_BAND_DROP)
	# the oculus is a funnel into the building (F's photos): the deck open over it
	var wells: Array = []
	for r: Vector3 in site.get("rounds", []):
		if r.z > 6.0:
			wells.append(_circle(Vector2(r.x, r.y), r.z, 16))
	for deck in Geometry2D.offset_polygon(ring, -BUW_BAND_W + 1.0):
		if deck.size() >= 3 and not Geometry2D.is_polygon_clockwise(deck):
			_cap_holes(deck, wells, top, BUW_DECK)
	_buw_band(ring, top)
	_collide(outline)
	_buw_front(g, ring)
	_buw_roof(site, g)
	_buw_pink(site, g)
	_buw_drums(site, g)
	_buw_rotunda(g)
	_buw_cafe(g)
	_buw_ci4(site)
	_buw_lower_garden(g)


## Which front an edge of the outline is (F's photos, 2026-11-13): 1 the glass behind Dobra's
## copper, 2 the tall glass hall past the copper's south end and its recess, 3 the round corner's
## glass (F, 2026-11-20), 0 the rest (white).
func _buw_front_kind(a: Vector2, b: Vector2) -> int:
	if ((a + b) * 0.5).distance_to(BUW_ROUND_C) < BUW_ROUND_R + 1.2:
		return 3
	var ax := BUW_FRONT_AXIS.normalized()
	var d := (a + b) * 0.5 - BUW_FRONT
	var u := d.dot(ax)
	var v := d.dot(Vector2(-ax.y, ax.x))
	if u > -1.0 and u < BUW_COPPER_END and absf(v) < 3.0:
		return 1
	if u >= BUW_COPPER_END and u < BUW_ATRIUM_END and v > -8.5 and v < 3.0:
		return 2
	return 0


## The walls (F's photos): on Dobra dark green glass behind the copper, the hall's taller blue
## glass, and elsewhere the off-white concrete in three storeys of teal-framed windows, a bay
## every BUW_BAY m, ivy climbing the trellis between them (and over some of them), a band of it
## reddening in autumn.
func _buw_walls(ring: PackedVector2Array, g: float, y1: float) -> void:
	var n := ring.size()
	var run := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var out := _out(ring, a, b)
		var kind := _buw_front_kind(a, b)
		var length := a.distance_to(b)
		if kind == 1:
			_mode = M_GLASS
			_wall(a, b, g - 0.4, y1, out, BUW_GLASS, run)
		elif kind == 2:
			_mode = M_GLASS
			_wall(a, b, g - 0.4, y1, out, BUW_HALL_GLASS, run)
		elif kind == 3:
			_buw_rotunda_wall(a, b, g, y1, out, run)
		else:
			_mode = M_STONE
			_wall(a, b, g - 0.4, y1, out, BUW_WALL, run)
			var wyb := _buw_is_wybrzeze(a, b)
			if wyb:
				_buw_wybrzeze_eave(a, b, out, y1)
			var bays := floori((length - 0.8) / BUW_BAY)
			if bays >= 1:
				var e := (b - a) / length
				for k in bays:
					var t := (length - bays * BUW_BAY) * 0.5 + (k + 0.5) * BUW_BAY
					var p := a + e * t
					var h := _buw_hash(roundf(p.x), roundf(p.y))
					for row in 3:
						var y := g + 1.3 + row * 3.75
						if y + 2.3 > y1 - 0.4:
							continue
						_mode = M_STONE
						_buw_face(p - e * 1.25 + out * 0.05, p + e * 1.25 + out * 0.05, y - 0.15, y + 2.45, out,
								BUW_WYB_FRAME if wyb else BUW_FRAME)
						_mode = M_GLASS
						_buw_face(p - e * 1.05 + out * 0.08, p + e * 1.05 + out * 0.08, y, y + 2.3, out, BUW_PANE, t)
						if wyb:
							# the deep bay's copper mullion
							_mode = M_STONE
							_buw_face(p - e * 0.06 + out * 0.1, p + e * 0.06 + out * 0.1, y, y + 2.3, out, BUW_WYB_FRAME.darkened(0.15))
					# ivy on the trellis between this bay and the next, and now and then over a bay
					_mode = M_STONE
					var ivy: Color = BUW_IVY[int(h * 13.0) % BUW_IVY.size()]
					if h > 0.92:
						ivy = BUW_IVY_RED
					var q := p + e * BUW_BAY * 0.5
					var ih := g + 4.0 + 8.5 * _buw_hash(roundf(q.x) + 3.0, roundf(q.y))
					# F (2026-12-11, v4 pin 1, "some hole here"): by the round corner the pier's ivy ran to the eave
					# and a bay's sill-high cover stood on it, one flat near-black slab from the ground to the vault
					# that hid the last windows (the walls were whole). Within BUW_IVY_CLEAR of the rotunda the
					# bays keep their windows and the pier's ivy is a lower, ragged climb.
					var by_round := p.distance_to(BUW_ROUND_C) < BUW_IVY_CLEAR
					if wyb:
						# F's photo of the river front: summer green, the piers grown to the eave, a bay now and
						# then covered to its sills
						ivy = BUW_IVY[int(h * 13.0) % BUW_IVY.size()]
						ih = g + 9.0 + 4.0 * _buw_hash(roundf(q.x) + 3.0, roundf(q.y))
						var half := 1.2
						if by_round:
							ih = g + 2.5 + 3.5 * _buw_hash(roundf(q.x) + 3.0, roundf(q.y))
							half = 0.8
						if not by_round or q.distance_to(BUW_ROUND_C) > BUW_IVY_BARE:
							_buw_face(q - e * half + out * 0.62, q + e * half + out * 0.62, g - 0.2, minf(ih, y1 + 0.3), out, ivy)
						if by_round and q.distance_to(BUW_ROUND_C) > BUW_IVY_BARE:
							# a lighter tuft on the climb's top, the ragged edge of real ivy
							_buw_face(q - e * 0.5 + out * 0.64, q + e * 0.5 + out * 0.64, g + 1.2, minf(ih + 1.4, y1 - 2.0), out, ivy.lightened(0.15))
						if h > 0.55 and not by_round:
							_buw_face(p - e * 1.0 + out * 0.6, p + e * 1.0 + out * 0.6, g - 0.2, g + 3.6 + 4.0 * h, out, ivy.darkened(0.1))
					else:
						_buw_face(q - e * 0.95 + out * 0.62, q + e * 0.95 + out * 0.62, g - 0.2, minf(ih, y1 + 0.3), out, ivy)
					if h < 0.3 and not wyb and not by_round:
						# a whole bay grown over, to a ragged top: two heights
						var top0 := minf(g + 6.0 + 7.0 * h * 3.3, y1 + 0.3)
						_buw_face(p - e * 1.7 + out * 0.66, p + out * 0.66, g - 0.2, top0, out, ivy.darkened(0.08))
						_buw_face(p + out * 0.66, p + e * 1.7 + out * 0.66, g - 0.2, top0 - 1.6, out, ivy.darkened(0.08))
		run += length
	_mode = M_STONE


## The vault round the roof (F's photos, 2026-11-13): patina-green glass in a barrel's quarter,
## from the walls' top (BUW_BAND_DROP under the roof) up and in to just over the deck,
## BUW_BAND_W wide (narrower over the notch's court); BUW_VAULT_STEPS facets per edge.
func _buw_band(outline: PackedVector2Array, top: float) -> void:
	# short jogs fold a band this wide over itself; the round corner's arc goes to one chamfer (the
	# rotunda's dome covers it: its short edges left a hole in the vault, F 2026-11-20)
	var ring := _buw_chamfer(_simplify(outline, 2.0))
	var y0 := top - BUW_BAND_DROP
	var rise := BUW_BAND_DROP + 0.6
	var n := ring.size()
	var notch := PackedVector2Array(BUW_NOTCH)
	# per corner: its bisector, the mitre factor and the band's width there
	var bis: Array[Vector2] = []
	var mit: Array[float] = []
	var width: Array[float] = []
	var narrow: Array[bool] = []
	for i in n:
		var p := ring[i]
		var n0 := -_out(ring, ring[(i + n - 1) % n], p)
		var n1 := -_out(ring, p, ring[(i + 1) % n])
		var bv := (n0 + n1).normalized()
		bis.append(bv)
		mit.append(maxf(bv.dot(n1), 0.05))
		narrow.append(Geometry2D.is_point_in_polygon(p, notch))
		width.append(BUW_NOTCH_W if narrow[i] else BUW_BAND_W)
	# the profile: a quarter of an ellipse, upright at the wall, flat at the deck
	var prof: Array[Vector2] = []  # (share of the width in, height over y0)
	for k in BUW_VAULT_STEPS + 1:
		var th := PI * 0.5 * float(k) / float(BUW_VAULT_STEPS)
		prof.append(Vector2(1.0 - cos(th), sin(th)))
	var at := func(i: int, k: int) -> Vector3:
		var d: float = width[i] * prof[k].x
		var p2: Vector2 = ring[i] + bis[i] * minf(d / mit[i], d * 2.0)
		return Vector3(p2.x, y0 + rise * prof[k].y, p2.y)
	# solid green panes (M_STONE: the glass roof shader's white grid is Złote Tarasy's) with the
	# dark green ribs as geometry, one every BUW_RIB m across the curve
	_mode = M_STONE
	for i in n:
		var j := (i + 1) % n
		var ii: Vector3 = at.call(i, BUW_VAULT_STEPS)
		var jj: Vector3 = at.call(j, BUW_VAULT_STEPS)
		if Vector2(jj.x - ii.x, jj.z - ii.z).dot(ring[j] - ring[i]) <= 0.0:
			# an edge shorter than the band is wide: its inner line runs backwards (a fold);
			# its neighbours' facets cover it
			continue
		var col := BUW_NOTCH_BAND if narrow[i] and narrow[j] else BUW_BAND
		for k in BUW_VAULT_STEPS:
			var pa: Vector3 = at.call(i, k)
			var pb: Vector3 = at.call(j, k)
			var qa: Vector3 = at.call(i, k + 1)
			var qb: Vector3 = at.call(j, k + 1)
			# a little lighter up the curve, where the sky shows in it
			var shade := col.lightened(0.05 * k)
			var outv := _out(ring, ring[i], ring[j])
			for tr in [[pa, pb, qb], [pa, qb, qa]]:
				var nrm: Vector3 = (tr[1] - tr[0]).cross(tr[2] - tr[0]).normalized()
				if nrm.x * outv.x + nrm.z * outv.y + nrm.y < 0.0:
					nrm = -nrm
				_tri(tr[0], tr[1], tr[2], nrm, shade, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		# the ribs: strips 0.16 m wide following the curve, 5 cm proud of the panes
		var length := ring[i].distance_to(ring[j])
		var ribs := floori(length / BUW_RIB)
		var outv2 := _out(ring, ring[i], ring[j])
		for r in ribs:
			var t := (float(r) + 0.5) / float(ribs)
			var dt := 0.08 / length
			for k in BUW_VAULT_STEPS:
				var a0: Vector3 = (at.call(i, k) as Vector3).lerp(at.call(j, k), t - dt)
				var b0: Vector3 = (at.call(i, k) as Vector3).lerp(at.call(j, k), t + dt)
				var a1: Vector3 = (at.call(i, k + 1) as Vector3).lerp(at.call(j, k + 1), t - dt)
				var b1: Vector3 = (at.call(i, k + 1) as Vector3).lerp(at.call(j, k + 1), t + dt)
				var face: Vector3 = (b0 - a0).cross(a1 - a0).normalized()
				if face.x * outv2.x + face.z * outv2.y + face.y < 0.0:
					face = -face
				var lift := face * 0.05
				for tr in [[a0 + lift, b0 + lift, b1 + lift], [a0 + lift, b1 + lift, a1 + lift]]:
					var cr: Vector3 = (tr[1] - tr[0]).cross(tr[2] - tr[0])
					if cr.length() < 1e-5:
						continue
					var nrm := cr.normalized()
					if nrm.dot(face) < 0.0:
						nrm = -nrm
					_tri(tr[0], tr[1], tr[2], nrm, BUW_RIB_COL, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = M_STONE
	# Over the notch the band is narrower: heather between it and the deck (cut to what the deck
	# leaves bare by _cap).
	for i in n:
		var j := (i + 1) % n
		if not (narrow[i] or narrow[j]):
			continue
		var wi: float = maxf(width[i], BUW_BAND_W - 0.6)
		var wj: float = maxf(width[j], BUW_BAND_W - 0.6)
		var ia: Vector2 = ring[i] + bis[i] * minf(width[i] / mit[i], width[i] * 2.0)
		var ja: Vector2 = ring[j] + bis[j] * minf(width[j] / mit[j], width[j] * 2.0)
		var ib: Vector2 = ring[i] + bis[i] * minf(wi / mit[i], wi * 2.0)
		var jb: Vector2 = ring[j] + bis[j] * minf(wj / mit[j], wj * 2.0)
		if (ja - ia).dot(ring[j] - ring[i]) <= 0.0:
			continue
		var q := PackedVector2Array([ia, ja, jb, ib])
		if Geometry2D.is_polygon_clockwise(q):
			q.reverse()
		if absf(_area(q)) > 0.5:
			_cap(q, top, BUW_HEATHER)


## Dobra (F's photos, 2026-11-13): the green copper screen. A frieze along the whole front from
## the second floor up past the roof, BIBLIOTEKA UNIWERSYTECKA across its top in raised letters
## and lines of old text under them; below it twelve copper pages, each its own text, the doors
## under the middle two and the four philosophers on their columns before them; a pair of round
## copper columns in every gap between the pages, the glass behind. The trellis posts on the
## other fronts.
func _buw_front(g: float, ring: PackedVector2Array) -> void:
	_o = BUW_FRONT
	_a = BUW_FRONT_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front, to the south-west
	var top := g + BUW_ROOF
	var fy := g + BUW_FRIEZE  # the frieze's underside
	var span := BUW_COPPER_END
	# the frieze: one long copper box, its face at v = 1.0
	_lbox(span * 0.5, 0.65, span * 0.5 + 0.3, 0.35, fy, top + 2.6, BUW_COPPER, M_STONE, BUW_PATINA)
	_mode = M_STONE
	# the patina's streaks: darker and paler panels on the frieze's face, a hash each
	for k in 13:
		var u0 := float(k) * span / 13.0
		var h := _buw_hash(float(k), 7.0)
		if h < 0.45:
			continue
		var tint := BUW_COPPER.darkened(0.12) if h < 0.75 else BUW_COPPER.lightened(0.08)
		var y0 := fy + 0.3 + 2.0 * _buw_hash(float(k), 9.0)
		_buw_face(_w(u0 + 0.4, 1.04), _w(u0 + span / 13.0 - 0.4, 1.04), y0, minf(y0 + 3.5, top + 2.3), _b, tint)
	# BIBLIOTEKA UNIWERSYTECKA across the frieze's top (pixel letters, runs of a row as one quad)
	var words := "BIBLIOTEKA UNIWERSYTECKA"
	var px := minf(0.42, (span - 6.0) / float(PixelFont.width(words)))
	var u_start := (span - PixelFont.width(words) * px) * 0.5
	var y_top := top + 2.2
	var rows := {}
	PixelFont.each_pixel(words, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	for row: int in rows:
		var xs: Array = rows[row]
		xs.sort()
		var s0: int = xs[0]
		var prev: int = xs[0]
		for idx in range(1, xs.size() + 1):
			var x: int = xs[idx] if idx < xs.size() else -999
			if x == prev + 1:
				prev = x
				continue
			var y := y_top - float(row - PixelFont.BODY + 1) * px
			_buw_face(_w(u_start + s0 * px, 1.12), _w(u_start + (prev + 1) * px, 1.12), y - px, y, _b, BUW_INK)
			s0 = x
			prev = x
	# lines of old text under the letters, left-aligned, each its own length
	var yl := fy + 0.9
	var line_n := 0
	while yl < y_top - 7.0 * px - 0.6:
		var u := 1.0
		while u < span - 2.0:
			var length := minf(5.5 * (0.35 + 0.65 * _buw_hash(u, float(line_n))), span - 1.0 - u)
			_buw_face(_w(u, 1.08), _w(u + length, 1.08), yl, yl + 0.22, _b, BUW_INK)
			u += length + 1.2 + 2.0 * _buw_hash(float(line_n), u)
		yl += 0.85
		line_n += 1
	# the pages under the frieze, the round columns in the gaps
	for k in 12:
		var uc := BUW_PAGE_PITCH * (k + 0.5)
		var door := k == 5 or k == 6
		var y0 := g + 4.5 if door else g - 0.4
		var tint := 1.0 + 0.05 * (_buw_hash(float(k), 3.0) * 2.0 - 1.0)
		var plate := Color(BUW_COPPER.r * tint, BUW_COPPER.g * tint, BUW_COPPER.b * tint)
		_lbox(uc, 0.55, BUW_PAGE_HALF, 0.2, y0, fy, plate, M_STONE, plate.darkened(0.15))
		if not door:
			_collide(_rect(uc, 0.55, BUW_PAGE_HALF, 0.2))
		_mode = M_STONE
		var row := 0
		var y := maxf(2.0, y0 - g + 1.0)
		while g + y + 0.25 < fy - 0.4:
			var length := (BUW_PAGE_HALF * 2.0 - 0.6) * (0.45 + 0.55 * _buw_hash(float(k), float(row)))
			_buw_face(_w(uc - BUW_PAGE_HALF + 0.3, 0.79), _w(uc - BUW_PAGE_HALF + 0.3 + length, 0.79), g + y, g + y + 0.22, _b, BUW_INK)
			y += 0.9
			row += 1
		if k < 11:
			var ug := BUW_PAGE_PITCH * (k + 1)
			for du: float in [-0.55, 0.55]:
				_prism(_circle(_w(ug + du, 1.0), 0.32, 8), g - 0.4, fy, BUW_COPPER.lightened(0.04), Color(0, 0, 0, 0), M_STONE)
			_collide(_rect(ug, 1.0, 0.9, 0.35))
	_mode = M_GLASS
	_wall(_w(31.5, 0.25), _w(42.5, 0.25), g - 0.4, g + 4.2, _b, BUW_DOOR)
	_mode = M_STONE
	for u: float in [31.75, 35.25, 38.75, 42.25]:
		_column(u, 4.0, 0.35, g, g + 9.0, BUW_COLUMN)
		_lbox(u, 4.0, 0.3, 0.22, g + 9.0, g + 10.6, BUW_BRONZE, M_STONE, BUW_BRONZE)
		_lbox(u, 4.0, 0.14, 0.14, g + 10.6, g + 11.0, BUW_BRONZE, M_STONE, BUW_BRONZE)
		_collide(_rect(u, 4.0, 0.5, 0.5))
	# The trellis: a post every ~6 m 0.35 m out of every white front, to just over the walls.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if _buw_front_kind(a, b) != 0 or _buw_is_wybrzeze(a, b):
			continue  # the river front has the shaft towers and their mesh instead
		var length := a.distance_to(b)
		var count := floori((length - 1.0) / 6.0)
		if count < 1:
			continue
		var along := (b - a) / length
		var out := _out(ring, a, b)
		for n in count:
			var p := a + along * (length * (float(n) + 0.5) / float(count)) + out * 0.35
			var post := PackedVector2Array([p - along * 0.12 - out * 0.12, p + along * 0.12 - out * 0.12,
					p + along * 0.12 + out * 0.12, p - along * 0.12 + out * 0.12])
			_prism(post, g - 0.4, top - BUW_BAND_DROP + 0.3, BUW_PATINA, BUW_PATINA.darkened(0.1), M_STONE, M_STONE)


## A barrel roof follows paired eaves. Shorter facets at the crown carry the light, while
## the ribs and the longitudinal glazing bars use the shared stone surface.
func _buw_barrel(eaves: Array, heights: Vector2, rise: float, pitch: float, glass: Color, steps := 6) -> void:
	var rows: Array[PackedVector3Array] = []
	var crown := steps >> 1
	var rib_col := glass.darkened(0.42)
	var bar_col := glass.lightened(0.35)
	for i in eaves.size():
		var row := PackedVector3Array()
		var y := lerpf(heights.x, heights.y, float(i) / (eaves.size() - 1))
		for k in steps + 1:
			var th := PI * float(k) / steps
			var p: Vector2 = eaves[i][0].lerp(eaves[i][1], (1.0 - cos(th)) * 0.5)
			row.append(Vector3(p.x, y + rise * sin(th), p.y))
		rows.append(row)
	for i in rows.size() - 1:
		var a := rows[i]
		var b := rows[i + 1]
		var length := a[crown].distance_to(b[crown])
		var ribs := maxi(1, roundi(length / pitch))
		for k in steps:
			var shade := glass.lightened(0.14 * sin(PI * (float(k) + 0.5) / steps))
			_buw_roof_panel(a[k], b[k], b[k + 1], a[k + 1], shade)
			var dt := 0.075 / length
			for r in ribs:
				var t := (float(r) + 0.5) / ribs
				var lift := Vector3.UP * 0.15
				_buw_roof_panel(a[k].lerp(b[k], t - dt) + lift, a[k].lerp(b[k], t + dt) + lift,
						a[k + 1].lerp(b[k + 1], t + dt) + lift, a[k + 1].lerp(b[k + 1], t - dt) + lift, rib_col)
			# One thin bar follows each longitudinal seam, sharing the underlying facet.
			if k > 0:
				var lift := Vector3.UP * 0.075
				var w := 0.08 / a[k].distance_to(a[k + 1])
				_buw_roof_panel(a[k] + lift, b[k] + lift, b[k].lerp(b[k + 1], w) + lift,
						a[k].lerp(a[k + 1], w) + lift, bar_col)
	for i: int in [0, rows.size() - 1]:
		var row := rows[i]
		var other := rows[1 if i == 0 else i - 1]
		var direction := row[crown] - other[crown]
		var out := Vector3.UP.cross(row[steps] - row[0]).normalized()
		if out.dot(direction) < 0.0:
			out = -out
		var base := Vector3(row[0].x, row[0].y - 0.15, row[0].z)
		for k in steps:
			_tri(base, row[k], row[k + 1], out, glass.darkened(0.18),
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
		_tri(base, row[steps], row[steps] - Vector3.UP * 0.15, out, glass.darkened(0.18),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)


func _buw_roof_panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	for t: Array in [[a, b, c], [a, c, d]]:
		var n: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized()
		if n.y < 0.0:
			n = -n
		_tri(t[0], t[1], t[2], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Dome with a small flat crown. On the lower garden light, strips follow the
## meridians. The upper dome uses the same form with red planted facets.
func _buw_garden_dome(c: Vector2, y: float, radius: float, rise: float, planted: bool) -> void:
	var sides := 16
	var levels := 4
	var prev := _circle(c, radius, sides)
	var low := y
	for level in range(1, levels + 1):
		var angle := PI * 0.5 * float(level) / levels
		var ring := _circle(c, radius * maxf(cos(angle), 0.15), sides)
		var high := y + rise * sin(angle)
		for i in sides:
			var j := (i + 1) % sides
			var a := Vector3(prev[i].x, low, prev[i].y)
			var b := Vector3(prev[j].x, low, prev[j].y)
			var d := Vector3(ring[i].x, high, ring[i].y)
			var e := Vector3(ring[j].x, high, ring[j].y)
			var tone := _buw_hash(float(i), float(level) + 1.0)
			var glass := Color("#839293").lerp(Color("#b0bcba"), tone * 0.5)
			var leaves := BUW_MOUND_RED.lerp(Color("#573d37"), tone * 0.65)
			_buw_roof_panel(a, b, e, d, leaves if planted else glass)
			if not planted:
				var n := (d - a).cross(b - a).normalized()
				if n.y < 0.0:
					n = -n
				_buw_strip(a + n * 0.05, d + n * 0.05, (b - a).normalized(), 0.075, Color("#c6d0cc"), n)
		prev = ring
		low = high
	_cap(prev, low, BUW_DARK if planted else BUW_CONCRETE)


func _buw_parterre(top: float) -> void:
	var centre := Vector2(BUW_PLAZA.x, BUW_PLAZA.y)
	_cap(_circle(centre, BUW_PLAZA.z, 16), top + 0.16, BUW_PAVING)
	var b := Vector2(-BUW_HALL_AXIS.y, BUW_HALL_AXIS.x)
	for i: int in [-1, 1]:
		for j: int in [-1, 1]:
			var p := centre + (BUW_HALL_AXIS * i + b * j) * 4.04
			var base := _buw_pavilion(Vector4(p.x, p.y, 1.95, 1.78))
			var crown := _buw_pavilion(Vector4(p.x, p.y, 1.72, 1.54))
			_frustum(base, top + 0.15, crown, top + 0.53, BUW_SHRUB, Color("#a58c4c"))
	for plant: Vector4 in [Vector4(25.9, -973.2, 3.8, 2.5), Vector4(30.5, -978.1, 3.3, 2.0),
			Vector4(35.2, -971.4, 3.75, 1.6), Vector4(74.1, -982.0, 2.7, 1.4)]:
		var base := _buw_pavilion(plant)
		var crown := _buw_pavilion(Vector4(plant.x, plant.y, plant.z * 0.77, plant.w * 0.73))
		_frustum(base, top + 0.12, crown, top + 1.15, BUW_SHRUB, BUW_PARK)


func _buw_glass_pavilion(top: float) -> void:
	var q := kit_ccw(_buw_pavilion(BUW_ROOF_PAVILION))
	var wall_top := top + 2.7
	for i in q.size():
		var a := q[i]
		var b := q[(i + 1) % q.size()]
		var width := kit_front_out(a, b, _out(q, a, b))
		kit_curtain(0.0, width, top, wall_top, 2.8, 3.0, Color("#658b90"), BUW_DARK, BUW_RAIL_TOP)
	_prism(_grow(q, 0.22), wall_top, wall_top + 0.3, BUW_WALL, BUW_SHRUB, M_STONE, M_STONE)


## F (2026-12-10, the Pawilon reel): the roof's north-west lawns, toward the Dobra and Wybrzeże
## corner, were bare green. Low shrub clumps and a few small trees on the mapped beds there (the 3D
## Tiles top view shows shrubs along the glass and a handful of small trees on the lawn), placed
## on a hashed grid inside each bed, kept off its edge; each is a few triangles in the site's mesh.
const BUW_CLUMP := [Color("#3f5e36"), Color("#4d7a3a"), Color("#365c2e"), Color("#5b8a42")]
const BUW_TRUNK := Color("#5b4636")


func _buw_nw_planting(site: Dictionary, top: float) -> void:
	var clumps := 0
	var trees := 0
	for bed: Array in site.get("beds", []):
		var poly: PackedVector2Array = bed[0]
		var c := _centre(poly)
		# the north-west end of the roof, but not the formal garden's squares (they plant themselves)
		if c.x > 40.0 or c.y < -990.0 or (c.y < -962.0 and c.x > 8.0) or absf(_area(poly)) < 10.0:
			continue
		for inner: PackedVector2Array in Geometry2D.offset_polygon(poly, -0.9):
			var lo := Vector2(INF, INF)
			var hi := Vector2(-INF, -INF)
			for q: Vector2 in inner:
				lo = lo.min(q)
				hi = hi.max(q)
			var x := lo.x + 1.0
			while x < hi.x:
				var z := lo.y + 1.0
				while z < hi.y:
					var roll := _buw_hash(roundf(x * 3.0), roundf(z * 3.0))
					var at := Vector2(x + (roll - 0.5) * 1.6, z + (_buw_hash(z, x) - 0.5) * 1.6)
					if roll < 0.8 and clumps < 50 and Geometry2D.is_point_in_polygon(at, inner):
						clumps += 1
						var col: Color = BUW_CLUMP[int(roll * 40.0) % BUW_CLUMP.size()]
						if roll < 0.2 and trees < 8:
							trees += 1
							_prism(_circle(at, 0.2, 4), top + 0.1, top + 1.9, BUW_TRUNK, BUW_TRUNK, M_STONE, M_STONE)
							_frustum(_circle(at, 2.0, 7), top + 1.6, _circle(at, 1.4, 7), top + 3.4, col)
							_frustum(_circle(at, 1.4, 7), top + 3.4, _circle(at, 0.4, 7), top + 4.6, col.lightened(0.06), col)
						else:
							var r := 1.0 + roll * 0.9
							_frustum(_circle(at, r, 5), top + 0.1, _circle(at, r * 0.55, 5), top + 0.9 + roll * 0.6, col, col.lightened(0.05))
					z += 3.0
				x += 3.0

## F (v4 pin 3, 2026-12-11, "here too some bushes"): the garden's lawn between the oculus and the
## lookout was bare green; the 3D Tiles show it thick with shrubs, clipped bushes and small trees
## round the paths. Clumps on a jittered 2.1 m grid inside the roof's inner edge, kept off the oculus's
## ring, the paths (BUW_PATHS from index 4), the stair's line and the drum; every ninth a small tree
## (at most BUW_EAST_TREES). The deck is level there, so each stands on `top`.
const BUW_EAST := Rect2(126.0, -966.0, 31.0, 30.0)
const BUW_EAST_TREES := 9


func _buw_east_planting(site: Dictionary, top: float) -> void:
	var inner := _largest(Geometry2D.offset_polygon(_simplify(site["ring"], 0.8), -(BUW_BAND_W + 0.9)))
	if inner.size() < 3:
		return
	var oculus := Vector3.ZERO
	for r: Vector3 in site.get("rounds", []):
		if r.z > 6.0 and BUW_EAST.grow(14.0).has_point(Vector2(r.x, r.y)):
			oculus = r
	var paths: Array[PackedVector2Array] = []
	for k in range(BUW_PATHS.size() - 3, BUW_PATHS.size()):
		paths.append(PackedVector2Array(BUW_PATHS[k]))
	var stair_a := BUW_LOOKOUT
	var stair_b := BUW_LOOKOUT + BUW_ROUND_IN * (BUW_LOOKOUT_R + BUW_STAIR_RUN + 1.0)
	var trees := 0
	var gx := BUW_EAST.position.x
	while gx < BUW_EAST.end.x:
		var gz := BUW_EAST.position.y
		while gz < BUW_EAST.end.y:
			var roll := _buw_hash(roundf(gx * 5.0), roundf(gz * 5.0))
			var at := Vector2(gx + (roll - 0.5) * 1.8, gz + (_buw_hash(gz, gx) - 0.5) * 1.8)
			gz += 2.1
			if roll > 0.9 or not Geometry2D.is_point_in_polygon(at, inner):
				continue
			if oculus.z > 0.0 and at.distance_to(Vector2(oculus.x, oculus.y)) < oculus.z + BUW_RING_W + 1.7:
				continue
			if at.distance_to(BUW_LOOKOUT) < BUW_LOOKOUT_R + 2.2:
				continue
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, stair_a, stair_b)) < 2.4:
				continue
			var near_path := false
			for line: PackedVector2Array in paths:
				for j in line.size() - 1:
					if at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[j], line[j + 1])) < BUW_PATH_W * 0.5 + 1.0:
						near_path = true
			if near_path:
				continue
			var col: Color = BUW_CLUMP[int(roll * 53.0) % BUW_CLUMP.size()]
			if roll < 0.12 and trees < BUW_EAST_TREES:
				trees += 1
				_prism(_circle(at, 0.2, 4), top + 0.1, top + 1.8, BUW_TRUNK, BUW_TRUNK, M_STONE, M_STONE)
				_frustum(_circle(at, 1.9, 7), top + 1.5, _circle(at, 1.3, 7), top + 3.2, col)
				_frustum(_circle(at, 1.3, 7), top + 3.2, _circle(at, 0.4, 7), top + 4.3, col.lightened(0.06), col)
			elif roll < 0.5:
				# a clipped bush: a flat-topped drum, a hand's breadth of earth showing round it
				var rb := 0.8 + roll * 0.9
				_frustum(_circle(at, rb, 6), top + 0.1, _circle(at, rb * 0.82, 6), top + 1.0 + roll * 0.5, col, col.lightened(0.07))
			else:
				# a low shrub clump, rounder
				var rs := 0.9 + roll * 0.8
				_frustum(_circle(at, rs, 5), top + 0.1, _circle(at, rs * 0.5, 5), top + 0.75 + roll * 0.5, col, col.lightened(0.05))
		gx += 2.1


## The 15 m roof deck holds the mapped planting beds, the raised volume at the inner court,
## two hall vaults and the curved Dobra arm, the red mound and the open oculus.
func _buw_roof(site: Dictionary, g: float) -> void:
	var top := g + BUW_ROOF
	var none := Color(0, 0, 0, 0)
	var light: PackedVector2Array = site.get("light", PackedVector2Array())
	_mode = M_STONE
	for bed: Array in site.get("beds", []):
		_cap(bed[0], top + 0.12, bed[1])
	_buw_parterre(top)
	_buw_nw_planting(site, top)
	_buw_east_planting(site, top)
	_buw_glass_pavilion(top)
	_no_roof = true
	_buw_barrel([[Vector2(29.3, -951.7), Vector2(40.0, -930.7)],
			[Vector2(79.3, -977.5), Vector2(90.1, -956.0)]], Vector2.ONE * (top + 0.23),
			2.65, 3.8, BUW_VAULT_GLASS)
	_buw_barrel(BUW_ARM, Vector2.ONE * (top + 0.23), 1.8, 3.8, BUW_VAULT_GLASS)
	for walk: Array in BUW_WALKS:
		var w0: Vector2 = walk[0]
		var w1: Vector2 = walk[1]
		var e := (w1 - w0).normalized()
		var side := e.orthogonal() * 1.0
		_prism(PackedVector2Array([w0 - side, w1 - side, w1 + side, w0 + side]), top + 2.4, top + 3.08,
				BUW_DARK, BUW_DARK, M_STONE, M_STONE)
		# the pale green railings on both sides (F's photos): a mesh panel and its top rail,
		# seen from both sides
		for s: float in [-1.0, 1.0]:
			var o := side * s * 0.95
			var out := side.normalized() * s
			_buw_face(w0 + o, w1 + o, top + 3.08, top + 4.03, out, BUW_RAIL)
			_buw_face(w1 + o, w0 + o, top + 3.08, top + 4.03, -out, BUW_RAIL)
			_buw_face(w0 + o * 1.01, w1 + o * 1.01, top + 4.03, top + 4.18, out, BUW_RAIL_TOP)
	if light.size() >= 3:
		_buw_barrel([[Vector2(94.8, -985.3), Vector2(111.7, -993.8)],
				[Vector2(105.6, -964.1), Vector2(122.5, -972.5)]], Vector2.ONE * (top + 0.23),
				2.45, 3.4, BUW_VAULT_GLASS)
	_no_roof = false
	# A planted rise between the oculus and the separate red dome. Its square skylight has
	# a low curb, recessed from the paths, so this part of the garden stays walkable.
	_frustum(_buw_ellipse(1.0, 16), top, _buw_ellipse(0.48, 16), top + 0.72, BUW_SHRUB, BUW_PARK)
	var sky := _buw_pavilion(Vector4(BUW_MOUND.x, BUW_MOUND.y, 2.8, 2.8))
	_no_roof = true
	_prism(sky, top + 0.72, top + 1.08, BUW_PATINA, none, M_STONE)
	_mode = M_GLASS_ROOF
	_pyramid(sky, top + 1.08, top + 1.85, BUW_SKY)
	_mode = M_STONE
	_no_roof = false
	# The white pavilions, and the small white domes on brown rings along the south lawn.
	for pv: Vector4 in BUW_PAVILIONS:
		_prism(_buw_pavilion(pv), top, top + 1.55, BUW_WHITE, BUW_WHITE.darkened(0.08), M_STONE, M_STONE)
	for d: Vector2 in BUW_DOMES:
		_cap(_circle(d, 2.4, 10), top + 0.2, BUW_EARTH)
		_frustum(_circle(d, 1.0, 8), top + 0.2, _circle(d, 0.55, 8), top + 0.9, BUW_WHITE, BUW_WHITE)
	# Benches by the paths (dark green slats on grey feet).
	# one by every other bend of the south garden's main path, 1.9 m to its side
	var main: Array = BUW_PATHS[0]
	for k in range(1, main.size() - 1, 2):
		var p: Vector2 = main[k]
		var e: Vector2 = ((main[k + 1] as Vector2) - (main[k - 1] as Vector2)).normalized()
		var s := e.orthogonal()
		var c := p + s * 1.9
		var seat := PackedVector2Array([c - e * 0.9 - s * 0.25, c + e * 0.9 - s * 0.25, c + e * 0.9 + s * 0.25, c - e * 0.9 + s * 0.25])
		_prism(seat, top + 0.12, top + 0.5, BUW_BENCH, BUW_BENCH, M_STONE, M_STONE)
	# The round lights (F's photos): the big one, the oculus, a funnel of glass panes sinking from a
	# low copper rim into the reading rooms (2026-11-20, not a dome), blue with a few pale panes, dark
	# green ribs down its slope, a mesh railing round the rim, the 4 m paved ring path round it; the
	# small one a glass cone in a planted hump. The funnel stays out of the roof grid.
	for r: Vector3 in site.get("rounds", []):
		var c := Vector2(r.x, r.y)
		if r.z > 6.0:
			var sides := 16
			for k in sides:
				var d0 := Vector2.from_angle(TAU * k / sides)
				var d1 := Vector2.from_angle(TAU * (k + 1) / sides)
				var i0 := c + d0 * r.z
				var i1 := c + d1 * r.z
				var o0 := c + d0 * (r.z + BUW_RING_W)
				var o1 := c + d1 * (r.z + BUW_RING_W)
				_quad(Vector3(i0.x, top + 0.14, i0.y), Vector3(o0.x, top + 0.14, o0.y), Vector3(o1.x, top + 0.14, o1.y),
						Vector3(i1.x, top + 0.14, i1.y), Vector3.UP, BUW_PAVING)
			var rim := top + 0.45
			_no_roof = true
			_frustum(_circle(c, r.z + 0.27, sides), top + 0.14, _circle(c, r.z + 0.27, sides), rim, BUW_PATINA)
			for i in sides:
				var d0 := Vector2.from_angle(TAU * i / sides)
				var d1 := Vector2.from_angle(TAU * (i + 1) / sides)
				var a := c + d0 * r.z
				var b := c + d1 * r.z
				var p := c + d0 * (r.z + 0.27)
				var q := c + d1 * (r.z + 0.27)
				_quad(Vector3(a.x, rim, a.y), Vector3(p.x, rim, p.y),
						Vector3(q.x, rim, q.y), Vector3(b.x, rim, b.y), Vector3.UP, BUW_PATINA)
			var levels := 3
			for k in levels:
				var ra := r.z * lerpf(1.0, BUW_FUNNEL_FOOT, float(k) / levels)
				var rb := r.z * lerpf(1.0, BUW_FUNNEL_FOOT, float(k + 1) / levels)
				var ya := rim - BUW_FUNNEL_DEEP * float(k) / levels
				var yb := rim - BUW_FUNNEL_DEEP * float(k + 1) / levels
				for i in sides:
					var d0 := Vector2.from_angle(TAU * i / sides)
					var d1 := Vector2.from_angle(TAU * (i + 1) / sides)
					var dm := (d0 + d1).normalized()
					var nrm := Vector3(-dm.x * (ya - yb), ra - rb, -dm.y * (ya - yb)).normalized()
					var col := BUW_FUNNEL_PALE if (i * 7 + k * 3) % 6 == 0 else BUW_FUNNEL_BLUE
					col = col.darkened(0.14 * k)
					var a0 := c + d0 * ra
					var a1 := c + d1 * ra
					var b0 := c + d0 * rb
					var b1 := c + d1 * rb
					_quad(Vector3(a0.x, ya, a0.y), Vector3(a1.x, ya, a1.y), Vector3(b1.x, yb, b1.y), Vector3(b0.x, yb, b0.y), nrm, col)
					var lift := nrm * 0.04
					_buw_strip(Vector3(a0.x, ya, a0.y) + lift, Vector3(b0.x, yb, b0.y) + lift, Vector3(-d0.y, 0.0, d0.x), 0.16,
							BUW_RIB_COL, nrm)
			_cap(_circle(c, r.z * BUW_FUNNEL_FOOT, sides), rim - BUW_FUNNEL_DEEP, BUW_DARK)
			# the railing round the rim, seen from both sides
			for i in sides:
				var d0 := Vector2.from_angle(TAU * i / sides)
				var d1 := Vector2.from_angle(TAU * (i + 1) / sides)
				var dm := (d0 + d1).normalized()
				var p0 := c + d0 * (r.z + 0.45)
				var p1 := c + d1 * (r.z + 0.45)
				_buw_face(p0, p1, top + 0.14, top + 1.15, dm, BUW_RAIL)
				_buw_face(p1, p0, top + 0.14, top + 1.15, -dm, BUW_RAIL)
				_buw_face(p0 + dm * 0.01, p1 + dm * 0.01, top + 1.15, top + 1.27, dm, BUW_RAIL_TOP)
			_no_roof = false
		else:
			_no_roof = true
			_buw_garden_dome(c, top + 0.06, r.z + 2.5, BUW_MOUND_RISE, true)
			_no_roof = false
	# The glazed spine beside the parterre and the mapped stair head by Dobra.
	for h: Dictionary in site.get("houses", []):
		var q := _hull(_pts(h["p"]))
		var c := _centre(q)
		if c.distance_to(BUW_MOUND) < 3.0:
			continue
		if absf(_area(q)) > 120.0:
			_no_roof = true
			_buw_barrel([[Vector2(67.8, -1012.2), Vector2(72.7, -1014.7)],
					[Vector2(83.5, -981.8), Vector2(88.3, -984.3)]], Vector2.ONE * (top + 0.24),
					0.86, 3.4, Color("#73999b"), 4)
			_no_roof = false
		else:
			_prism(q, top, top + 2.85, BUW_WHITE, BUW_WHITE.darkened(0.1), M_STONE, M_STONE)


## The pink tower at the south corner on Dobra (F's photos, 2026-11-13): an open steel lattice
## in front of the white wall, painted magenta-pink: corner and middle posts, a ring of beams
## every storey with beams across, on the mapped pink parts' footprint (OSM paints them
## #C34DC0; their plain boxes are dropped by the site's zone).
func _buw_pink(site: Dictionary, g: float) -> void:
	var foot: PackedVector2Array = site.get("pink", PackedVector2Array())
	if foot.size() < 3:
		return
	var ax := BUW_FRONT_AXIS.normalized()
	var bx := Vector2(-ax.y, ax.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in foot:
		var l := Vector2((p - foot[0]).dot(ax), (p - foot[0]).dot(bx))
		lo = lo.min(l)
		hi = hi.max(l)
	var at := func(u: float, v: float) -> Vector2:
		return foot[0] + ax * u + bx * v
	var beam := func(p: Vector2, q: Vector2, y0: float, y1: float, half: float) -> void:
		var e := (q - p).normalized()
		var s := e.orthogonal() * half
		var pp := p - e * half
		var qq := q + e * half
		_prism(PackedVector2Array([pp - s, qq - s, qq + s, pp + s]), y0, y1, BUW_PINK, BUW_PINK.darkened(0.12), M_STONE, M_STONE)
	var us := [lo.x, (lo.x + hi.x) * 0.5, hi.x]
	var vs := [lo.y, (lo.y + hi.y) * 0.5, hi.y]
	var y_top := g + BUW_PINK_H
	for iu in 3:
		for iv in 3:
			if iu == 1 and iv == 1:
				continue
			var p: Vector2 = at.call(us[iu], vs[iv])
			var corner := iu != 1 and iv != 1
			var half := 0.32 if corner else 0.18
			_prism(_circle(p, half * 1.41, 4), g - 0.3, y_top, BUW_PINK, BUW_PINK.darkened(0.12), M_STONE, M_STONE)
			if corner:
				_collide(_circle(p, 0.45, 4))
	var y := g + 2.6
	while y < y_top + 0.1:
		var y1 := minf(y + 0.32, y_top)
		for iv in 3:
			beam.call(at.call(us[0], vs[iv]), at.call(us[2], vs[iv]), y1 - 0.32, y1, 0.13)
		for iu in 3:
			beam.call(at.call(us[iu], vs[0]), at.call(us[iu], vs[2]), y1 - 0.32, y1, 0.13)
		y += BUW_PINK_STOREY


## The round towers (F's photos): concrete drums standing out of the north-east and north
## fronts to over the roof, the top 2 m dark slits between pale ribs. The lookout is the round
## corner's own drum (`_buw_rotunda`, F 2026-11-20), not one of these.
func _buw_drums(site: Dictionary, g: float) -> void:
	var top := g + BUW_ROOF
	var vents: Array = site.get("vents", [])
	for v: Vector3 in vents:
		var c := Vector2(v.x, v.y)
		if BUW_WYB_SHAFTS.has_point(c):
			_buw_shaft(c, g, top, int(v.x * 7.0 + v.y))
			continue
		var r := maxf(v.z, BUW_DRUM_R)
		var rim := top + BUW_DRUM_UP
		var body := rim - 2.2
		var shell := _circle(c, r, 8)
		var inner := _circle(c, r * 0.73, 8)
		_prism(shell, g - 0.4, body, BUW_CONCRETE, Color(0, 0, 0, 0), M_STONE)
		for i in shell.size():
			var j := (i + 1) % shell.size()
			var a := shell[i]
			var b := shell[j]
			var out := _out(shell, a, b)
			_buw_face(a, b, body, rim, out, BUW_CONCRETE if i % 2 == 0 else BUW_SLIT)
			var p := inner[i]
			var q := inner[j]
			_buw_face(q, p, body, rim, -out, BUW_SLIT)
			_quad(Vector3(a.x, rim, a.y), Vector3(b.x, rim, b.y),
					Vector3(q.x, rim, q.y), Vector3(p.x, rim, p.y), Vector3.UP, BUW_CONCRETE)
		_cap(inner, body, BUW_DARK)
		_collide(_circle(c, r, 8))


## The edge of the outline along Wybrzeże Kościuszkowskie (the river side, running north-east to
## south-west from the Lipowa corner), tested on its ends and direction.
func _buw_is_wybrzeze(a: Vector2, b: Vector2) -> bool:
	return BUW_WYB_BOX.has_point(a) and BUW_WYB_BOX.has_point(b) and absf((b - a).normalized().dot(BUW_WYB_AXIS)) > 0.95


## The river front's copper eave (F's Street View, 2026-12-11): a fascia 0.6 m deep and 0.4 m proud
## along the wall's top, under the curved green glass.
func _buw_wybrzeze_eave(a: Vector2, b: Vector2, out: Vector2, y1: float) -> void:
	var poly := PackedVector2Array([a, b, b + out * 0.4, a + out * 0.4])
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	_prism(poly, y1 - 0.6, y1 + 0.05, BUW_COPPER, BUW_COPPER.darkened(0.2), M_STONE, M_STONE)


## A round concrete ventilation shaft before the river front (F's photo, 2026-12-11): 3.3 m across,
## 14 sides, BUW_SHAFT_UP over the roof, vertical louvre slots in its top 3 m under a darker cap
## ring, a steel mesh trellis round it (bars and rings) and ivy climbing it.
func _buw_shaft(c: Vector2, g: float, top: float, seed_i: int) -> void:
	var rim := top + BUW_SHAFT_UP
	var shell := _circle(c, BUW_SHAFT_R, 14)
	_prism(shell, g - 0.4, rim, BUW_CONCRETE, Color(0, 0, 0, 0), M_STONE)
	_prism(_circle(c, BUW_SHAFT_R + 0.1, 14), rim - 0.4, rim + 0.05, BUW_CONCRETE.darkened(0.3),
			BUW_CONCRETE.darkened(0.45), M_STONE, M_STONE)
	_cap(_circle(c, BUW_SHAFT_R * 0.8, 14), rim + 0.08, BUW_DARK)
	for i in range(0, 14, 2):
		var a := shell[i]
		var b := shell[(i + 1) % 14]
		var m := (a + b) * 0.5
		var e := (b - a).normalized() * 0.26
		var so := _out(shell, a, b) * 0.03
		_buw_face(m - e + so, m + e + so, rim - 3.3, rim - 0.5, _out(shell, a, b), BUW_SLIT)
	# the trellis: rings and bars of mesh, to under the louvres
	var mesh_top := rim - 3.6
	var mesh_col := BUW_STEEL_DRUM.darkened(0.45)
	var mesh := _circle(c, BUW_SHAFT_R + 0.07, 14)
	for k in 5:
		var y := g + 0.4 + (mesh_top - g - 0.4) * float(k) / 4.0
		_prism(mesh, y, y + 0.07, mesh_col, Color(0, 0, 0, 0), M_STONE)
	for i in range(0, 14, 2):
		var p := mesh[i]
		var q := mesh[(i + 1) % 14]
		var bo := _out(mesh, p, q) * 0.03
		_buw_face(p + bo, p.lerp(q, 0.12) + bo, g + 0.4, mesh_top, _out(mesh, p, q), mesh_col)
	# climbing plants over some faces, to a ragged height
	for i in 14:
		var hh := _buw_hash(float(seed_i), float(i))
		if hh < 0.5:
			continue
		var a2 := mesh[i]
		var b2 := mesh[(i + 1) % 14]
		var io := _out(mesh, a2, b2) * 0.06
		_buw_face(a2 + io, b2 + io, g - 0.2, g + 3.5 + (mesh_top - g - 3.5) * hh * hh, _out(mesh, a2, b2),
				BUW_IVY[i % BUW_IVY.size()].darkened(0.05))
	_collide(_circle(c, BUW_SHAFT_R, 8))



## The band's ring with the round corner's arc cut to one chamfer, its first and last points: the arc's
## edges, shorter than the band is wide, folded and were skipped, a hole in the vault at the corner
## (F, 2026-11-20); the rotunda's dome (`_buw_rotunda`) stands over the chamfer.
func _buw_chamfer(ring: PackedVector2Array) -> PackedVector2Array:
	var n := ring.size()
	var near: Array[bool] = []
	var far := -1
	for i in n:
		near.append(ring[i].distance_to(BUW_ROUND_C) < BUW_ROUND_R + 0.8)
		if not near[i] and far < 0:
			far = i
	if far < 0:
		return ring
	var out := PackedVector2Array()
	var run := PackedVector2Array()
	for k in n + 1:
		var i := (far + k) % n
		if k < n and near[i]:
			run.append(ring[i])
			continue
		if run.size() > 0:
			out.append(run[0])
			if run.size() > 1:
				out.append(run[run.size() - 1])
			run = PackedVector2Array()
		if k < n:
			out.append(ring[i])
	return out


## The round corner's walls (F, 2026-12-11, his Street View photos of the corner): pale grey concrete,
## two rows of big square windows in thick green frames above the ground floor's dark shopfront, a
## green trellis grid over them and heavy ivy (green with red-brown autumn leaves) grown over most of
## it, the upper row more bare. The stone portal stands in front (`_buw_portal`). The dome's copper
## band (`_buw_rotunda`) closes it at the top.
func _buw_rotunda_wall(a: Vector2, b: Vector2, g: float, y1: float, out: Vector2, run: float) -> void:
	_mode = M_STONE
	_wall(a, b, g - 0.4, y1, out, BUW_ROTUNDA_WALL, run)
	var length := a.distance_to(b)
	if length < 0.1:
		return
	var e := (b - a) / length
	var salt := roundf(a.x * 3.0) + roundf(a.y * 3.0) * 7.0
	# the ground floor's dark shopfront glass
	if length > 1.0:
		_buw_face(a + e * 0.15 + out * 0.06, b - e * 0.15 + out * 0.06, g + 0.5, g + 3.7, out, BUW_ROTUNDA_SHOP)
	# two rows of big square windows, each in its thick green frame (frame plane 7 cm, pane 10 cm proud)
	var wn := floori(length / 2.0)
	var rows: Array[Vector2] = [Vector2(5.7, 8.3), Vector2(9.0, 11.6)]
	for k in wn:
		var cell := length / float(wn)
		var p := a + e * (cell * (float(k) + 0.5))
		var half := clampf(cell - 0.9, 0.5, 1.5) * 0.5
		for r in rows:
			if g + r.y + 0.25 > y1:
				continue
			_buw_face(p - e * (half + 0.22) + out * 0.06, p + e * (half + 0.22) + out * 0.06, g + r.x - 0.22, g + r.y + 0.22, out, BUW_ROTUNDA_FRAME)
			_buw_face(p - e * half + out * 0.1, p + e * half + out * 0.1, g + r.x, g + r.y, out, BUW_PANE)
	# the trellis: thin dark bars every 0.9 m up to the dome's foot, three rails across
	var bars := maxi(1, roundi(length / 0.9))
	for k in bars:
		var q := a + e * (length * (float(k) + 0.5) / float(bars)) + out * 0.14
		_buw_face(q - e * 0.025, q + e * 0.025, g + 0.3, y1 - 0.2, out, BUW_TRELLIS)
	for yy: float in [4.4, 8.5, 12.0]:
		_buw_face(a + out * 0.14, b + out * 0.14, g + yy, g + yy + 0.05, out, BUW_TRELLIS)
	# ivy: columns 0.5 m wide climbing from the ground to a ragged height (most of the wall, the top
	# storey's windows bare more often), each cut into 1.5 m lengths of its own green or red-brown, a
	# tuft of other leaves on every third; columns abut and the tufts stand 14 cm proud, so no two share a plane
	var cols := maxi(1, roundi(length / 0.5))
	var cw := length / float(cols)
	for c in cols:
		var h := _buw_hash(salt + float(c) * 3.1, 1.0)
		var h2 := _buw_hash(salt + float(c) * 1.7 + 4.0, 2.0)
		var reach := 1.6 if h < 0.22 else 4.0 + 8.0 * h
		var y_lo := g - 0.2
		var y_top := minf(g + reach, y1 + 0.1)
		var seg := 0
		while y_lo < y_top - 0.05:
			var y_hi := minf(y_lo + 1.3 + 0.5 * _buw_hash(salt + float(c), float(seg)), y_top)
			var hs := _buw_hash(salt + float(c) * 2.9, float(seg) * 4.0 + 3.0)
			var col: Color = BUW_IVY[int(hs * 13.0) % BUW_IVY.size()]
			if hs > 0.66:
				col = BUW_IVY_RED if hs > 0.9 else BUW_IVY_BROWN
			_buw_face(a + e * (cw * float(c)) + out * 0.19, a + e * (cw * float(c + 1)) + out * 0.19, y_lo, y_hi, out, col)
			if (c + seg) % 3 == 0 and y_hi - y_lo > 0.8:
				var tuft: Color = BUW_IVY_RED if h2 < 0.5 else BUW_IVY[int(h2 * 11.0) % BUW_IVY.size()].lightened(0.12)
				_buw_face(a + e * (cw * (float(c) + 0.1)) + out * 0.33, a + e * (cw * (float(c) + 0.9)) + out * 0.33, y_lo + 0.25, y_hi - 0.2, out, tuft)
			y_lo = y_hi
			seg += 1


## A strip `w` wide from p0 to p1 (a rib on a curved face), facing `hint`'s way.
func _buw_strip(p0: Vector3, p1: Vector3, side: Vector3, w: float, col: Color, hint: Vector3) -> void:
	var s := side.normalized() * w * 0.5
	var nrm := (p1 - p0).cross(s).normalized()
	if nrm.dot(hint) < 0.0:
		nrm = -nrm
	_quad(p0 - s, p0 + s, p1 + s, p1 - s, nrm, col)


## The viewing platform on the round corner (F, 2026-11-20, his photos and the street photos): the
## vault turns the corner as a ribbed green glass dome from the walls' top to a steel drum; on the
## drum a round steel-grating floor in a mesh railing with a tube handrail and a coin binocular; a
## steel mesh stair from the floor down into the garden along OSM's footway (BUW_ROUND_IN). People
## stand at the railing (crowds.gd `buw_lookout`).
func _buw_rotunda(g: float) -> void:
	_g = g
	var none := Color(0, 0, 0, 0)
	var top := g + BUW_ROOF
	var y0 := top - BUW_BAND_DROP
	var c := BUW_LOOKOUT
	var rd := BUW_LOOKOUT_R
	var sides := 24
	var steps := 5
	var rise := BUW_ROTUNDA_TOP + BUW_BAND_DROP
	var rs: Array[float] = []
	var ys: Array[float] = []
	for k in steps + 1:
		var th := PI * 0.5 * float(k) / float(steps)
		rs.append(rd + (BUW_ROTUNDA_R - rd) * cos(th))
		ys.append(y0 + rise * sin(th))
	_mode = M_STONE
	# F (2026-12-11): the dome is an open cage, not glass: a solid copper-green band only round its foot,
	# above it twelve steel ribs and a mesh of thin rings and bars with the sky and the drum through it.
	_frustum(_circle(c, rs[0], sides), ys[0], _circle(c, rs[1], sides), ys[1], BUW_ROTUNDA_COPPER)
	_frustum(_circle(c, rs[0] + 0.07, sides), ys[0] + 0.05, _circle(c, rs[0] + 0.07, sides), ys[0] + 0.3, BUW_ROTUNDA_COPPER.darkened(0.2))
	# a dark floor seen through the cage, over the walls' top
	_cap(_circle(c, rs[0] - 0.3, sides), y0 + 0.04, BUW_ROTUNDA_SHOP)
	for m in 12:
		var d := Vector2.from_angle(TAU * (float(m) + 0.25) / 12.0)
		var t := Vector3(-d.y, 0.0, d.x)
		for k in steps:
			var p0 := c + d * (rs[k] + 0.1)
			var p1 := c + d * (rs[k + 1] + 0.1)
			_buw_strip(Vector3(p0.x, ys[k], p0.y), Vector3(p1.x, ys[k + 1], p1.y), t, 0.24, BUW_ROTUNDA_RIB,
					Vector3(d.x, 0.6, d.y))
	# the mesh: thin bars between the ribs, rings at every step above the band
	for m in 36:
		if m % 3 == 0:
			continue
		var d := Vector2.from_angle(TAU * (float(m) + 0.25 * 3.0) / 36.0)
		var t := Vector3(-d.y, 0.0, d.x)
		for k in range(1, steps):
			var p0 := c + d * (rs[k] + 0.06)
			var p1 := c + d * (rs[k + 1] + 0.06)
			_buw_strip(Vector3(p0.x, ys[k], p0.y), Vector3(p1.x, ys[k + 1], p1.y), t, 0.05, BUW_ROTUNDA_RIB, Vector3(d.x, 0.6, d.y))
	for k in range(1, steps + 1):
		_frustum(_circle(c, rs[k] + 0.12, sides), ys[k] - 0.05, _circle(c, rs[k] + 0.12, sides), ys[k] + 0.06, BUW_ROTUNDA_RIB)
	# the drum and its floor
	var yd := top + BUW_ROTUNDA_TOP
	var yf := top + BUW_LOOKOUT_UP
	# F (2026-12-11): the drum is pale grey concrete, standing in the cage down to the dark floor
	_prism(_circle(c, rd, 20), y0 + 0.04, yf, BUW_CONCRETE, BUW_GRATING, M_STONE, M_STONE)
	_frustum(_circle(c, rd + 0.05, 20), yf - 0.3, _circle(c, rd + 0.05, 20), yf + 0.02, BUW_CONCRETE.darkened(0.14))
	for k in 10:
		var d := Vector2.from_angle(TAU * float(k) / 10.0)
		var p := c + d * (rd + 0.02)
		_buw_face(p - d.orthogonal() * 0.04, p + d.orthogonal() * 0.04, yd - 0.3, yf - 0.3, d, BUW_CONCRETE.darkened(0.1))
	_cap(_circle(c, rd * 0.55, 12), yf + 0.01, BUW_GRATING.darkened(0.12))
	# the railing: a mesh ring seen from both sides, the tube on top; open where the stair comes up
	var n := 20
	for k in n:
		var d0 := Vector2.from_angle(TAU * float(k) / float(n))
		var d1 := Vector2.from_angle(TAU * float(k + 1) / float(n))
		var dm := (d0 + d1).normalized()
		if dm.dot(BUW_ROUND_IN) > 0.93:
			continue
		var p0 := c + d0 * (rd - 0.08)
		var p1 := c + d1 * (rd - 0.08)
		_buw_face(p0, p1, yf, yf + 1.05, dm, BUW_RAIL)
		_buw_face(p1, p0, yf, yf + 1.05, -dm, BUW_RAIL)
		_beam(Vector3(p0.x, yf + 1.1, p0.y), Vector3(p1.x, yf + 1.1, p1.y), 0.08, BUW_HANDRAIL, false)
	# the coin binocular at the river side
	var bp := c - BUW_ROUND_IN * (rd - 0.9)
	_prism(_circle(bp, 0.08, 6), yf, yf + 1.05, BUW_STEEL, none, M_STONE)
	_prism(_circle(bp, 0.24, 6), yf + 1.05, yf + 1.4, BUW_BINOCULAR, BUW_BINOCULAR, M_STONE, M_STONE)
	# the stair: grating treads between two steel stringers, mesh rails both sides
	var s0 := c + BUW_ROUND_IN * (rd - 0.1)
	var s1 := c + BUW_ROUND_IN * (rd + BUW_STAIR_RUN)
	var side := BUW_ROUND_IN.orthogonal()
	var w := 0.75
	var yb := top + 0.12
	var treads := 13
	for k in treads:
		var q0 := s0.lerp(s1, float(k) / float(treads))
		var q1 := s0.lerp(s1, float(k + 1) / float(treads))
		var y := yf - (yf - yb) * float(k + 1) / float(treads + 1)
		_prism(PackedVector2Array([q0 - side * w, q1 - side * w, q1 + side * w, q0 + side * w]), y - 0.06, y,
				BUW_GRATING, BUW_GRATING.lightened(0.12), M_STONE, M_STONE)
	for sg: float in [-1.0, 1.0]:
		var o := side * sg * (w + 0.05)
		var a := s0 + o
		var b := s1 + o
		_beam(Vector3(a.x, yf - 0.1, a.y), Vector3(b.x, yb - 0.1, b.y), 0.16, BUW_STEEL_DRUM, false)
		var nrm := Vector3(o.x, 0.0, o.y).normalized()
		var pa := Vector3(a.x, yf, a.y)
		var pb := Vector3(b.x, yb, b.y)
		var up := Vector3(0.0, 1.0, 0.0)
		_quad(pa, pb, pb + up, pa + up, nrm, BUW_RAIL)
		_quad(pa, pa + up, pb + up, pb, -nrm, BUW_RAIL)
		_beam(pa + up * 1.05, pb + up * 1.05, 0.07, BUW_HANDRAIL, false)
	# a post under the stair's middle
	var pm := s0.lerp(s1, 0.55)
	_prism(_circle(pm, 0.1, 6), top, yf - (yf - yb) * 0.55 - 0.1, BUW_STEEL_DRUM, none, M_STONE)


## Boskajola (F, 2026-11-20: "a café-pizzeria on the ground under the viewing platform"; a parody
## name): a paved garden on the Lipowa pavement by the round corner, four white square umbrellas
## over tables and chairs, a low black rail to the street, its name on the glass over it; and at the
## corner itself the old stone gate pier with an arched niche (F's photos).
func _buw_cafe(g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var e := BUW_CAFE_ALONG
	var o := BUW_CAFE_OUT
	var from := BUW_CAFE_FROM
	var at := func(s: float, v: float) -> Vector2:
		return from + e * s + o * v
	var mid: Vector2 = at.call(8.0, 3.0)
	var gy: float = map.terrain_height(mid.x, mid.y)
	_g = gy
	_mode = M_STONE
	# The Lipowa strip (F, 2026-12-10: bigger; Mapillary 2020: tables under big white square umbrellas the length of
	# the library's Lipowa front) and the corner group on the Wybrzeże side by the gate pier.
	# the paving and the low black rail to the street in three 8 m pieces, each on its own ground (Lipowa slopes)
	for k in 3:
		var s0 := 1.2 + (BOSK_LIPOWA_LEN - 1.2) * float(k) / 3.0
		var s1 := 1.2 + (BOSK_LIPOWA_LEN - 1.2) * float(k + 1) / 3.0
		var pm: Vector2 = at.call((s0 + s1) * 0.5, 3.0)
		var py0: float = map.terrain_height(pm.x, pm.y)
		_cap(PackedVector2Array([at.call(s0, 0.6), at.call(s1, 0.6), at.call(s1, 5.0), at.call(s0, 5.0)]), py0 + 0.1 + 0.03 * float(k % 2), Color("#b8b1a3"))
		var r0: Vector2 = at.call(s0 + 0.2, 5.0)
		var r1: Vector2 = at.call(s1 - 0.2, 5.0)
		_buw_face(r0, r1, py0 + 0.1, py0 + 0.85, o, Color("#2b2d2e"))
		_buw_face(r1, r0, py0 + 0.1, py0 + 0.85, -o, Color("#2b2d2e"))
	for t: Array in boskajola_tables():
		var p: Vector2 = t[0]
		var te: Vector2 = t[1]
		var to: Vector2 = t[2]
		var ty: float = map.terrain_height(p.x, p.y)
		_prism(_circle(p, 0.05, 4), ty + 0.1, ty + 2.55, BUW_UMBRELLA, none, M_STONE)
		var sq := PackedVector2Array([p - te * 1.6 - to * 1.6, p + te * 1.6 - to * 1.6, p + te * 1.6 + to * 1.6, p - te * 1.6 + to * 1.6])
		_frustum(sq, ty + 2.2, sq, ty + 2.38, BUW_UMBRELLA.darkened(0.06))
		_pyramid(sq, ty + 2.38, ty + 2.85, BUW_UMBRELLA)
		_prism(_circle(p + te * 0.6, 0.42, 8), ty + 0.72, ty + 0.78, Color("#e8e4da"), Color("#e8e4da"), M_STONE, M_STONE)
		_prism(_circle(p + te * 0.6, 0.05, 4), ty + 0.1, ty + 0.72, Color("#3a3a3a"), none, M_STONE)
		for cd: Vector2 in [to * 0.75, -to * 0.75, te * 0.75]:
			var cp := p + te * 0.6 + cd
			var seat := PackedVector2Array([cp - te * 0.2 - to * 0.2, cp + te * 0.2 - to * 0.2, cp + te * 0.2 + to * 0.2, cp - te * 0.2 + to * 0.2])
			_prism(seat, ty + 0.1, ty + 0.55, Color("#4a3a2e"), Color("#5a473a"), M_STONE, M_STONE)
	var sign_at: Vector2 = at.call(8.0, 0.08)
	signs.append(["BOSKAJOLA", Vector3(sign_at.x, g + 3.3, sign_at.y), Vector3(o.x, 0.0, o.y), 0.32, Color(1.0, 0.9, 0.72)])
	# BOSKAJOLA over the shopfront left of the portal (the pizzeria's sign on the corner, F's photos)
	var m := BUW_PORTAL_DIR
	var sd := m.orthogonal()
	var sp: Vector2 = BUW_ROUND_C + (m * 0.8 - sd * 0.6).normalized() * (BUW_ROUND_R + 0.12)
	signs.append(["BOSKAJOLA", Vector3(sp.x, g + 3.0, sp.y), Vector3(m.x, 0.0, m.y), 0.3, Color(1.0, 0.82, 0.66)])
	_buw_portal(g)
	_buw_corner_planters(g)
	_g = g


## The stone portal on the round corner (F, 2026-12-11, his Street View photos): two square rusticated stone
## pillars, a heavy lintel block under a cornice and an attic with the dates 1886-1936 as a raised band, between
## the pillars the arched glass door, in front three semicircular steps. It stands in the arc's middle direction
## (BUW_PORTAL_DIR), its back inside the wall; people never walk through (the door is a picture).
func _buw_portal(g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var m := BUW_PORTAL_DIR
	var sd := m.orthogonal()
	var c := BUW_ROUND_C + m * BUW_PORTAL_MID
	var py: float = map.terrain_height(c.x, c.y)
	_g = py
	_mode = M_STONE
	var box := func(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
		return PackedVector2Array([c + sd * u0 + m * v0, c + sd * u0 + m * v1, c + sd * u1 + m * v1, c + sd * u1 + m * v0])
	# pillars: a core, and seven courses of rusticated blocks, every other one 5 cm proud
	for side: float in [-1.0, 1.0]:
		var u0 := 1.3 if side > 0.0 else -2.5
		var u1 := 2.5 if side > 0.0 else -1.3
		_prism(box.call(u0 + 0.03, u1 - 0.03, -0.95, 0.97), py - 0.3, py + 3.7, BUW_PORTAL_JOINT, none, M_STONE)
		for k in 7:
			var grow := 0.05 * float(k % 2)
			var y0 := py + 0.52 * float(k)
			_prism(box.call(u0 - grow, u1 + grow, -1.0, 1.0 + grow + 0.02), y0, y0 + 0.5,
					BUW_PORTAL_STONE.darkened(0.04 * float(k % 3)), none, M_STONE)
	# the infill with the door: recessed 0.7 m behind the pillars' fronts
	_prism(box.call(-1.45, 1.45, -1.0, 0.3), py - 0.3, py + 3.7, BUW_PORTAL_STONE.darkened(0.3), none, M_STONE)
	var fv := c + m * 0.3
	var frame := func(hw: float, y0: float, y1: float, col: Color, lift: float) -> void:
		var qa: Vector2 = fv + sd * -hw + m * lift
		var qb: Vector2 = fv + sd * hw + m * lift
		_buw_face(qa, qb, y0, y1, m, col)
	# the arched glass door in a stone surround: a rectangle and an arch of 14 slices on top of it (no two share a plane)
	var arch := func(hw: float, y0: float, y_spring: float, col: Color, lift: float) -> void:
		var qa: Vector2 = fv + sd * -hw + m * lift
		var qb: Vector2 = fv + sd * hw + m * lift
		_buw_face(qa, qb, y0, y_spring, m, col)
		var sl := 14
		for q in sl:
			var u0 := -hw + 2.0 * hw * float(q) / float(sl)
			var u1 := -hw + 2.0 * hw * float(q + 1) / float(sl)
			var um := (u0 + u1) * 0.5
			var hgt := sqrt(maxf(hw * hw - um * um, 0.0))
			_buw_face(fv + sd * u0 + m * lift, fv + sd * u1 + m * lift, y_spring, y_spring + hgt, m, col)
	arch.call(0.85, py + 0.4, py + 2.1, BUW_PORTAL_STONE.lightened(0.06), 0.02)
	arch.call(0.62, py + 0.5, py + 2.1, BUW_ROTUNDA_SHOP, 0.08)
	# a pale transom bar so it reads as a glazed door
	frame.call(0.58, py + 1.25, py + 1.3, Color("#7d9a96"), 0.14)
	# lintel, cornice with moss, the attic block carrying the dates
	_prism(box.call(-2.6, 2.6, -1.05, 1.1), py + 3.7, py + 4.15, BUW_PORTAL_STONE.lightened(0.03), none, M_STONE)
	_prism(box.call(-2.75, 2.75, -1.05, 1.25), py + 4.15, py + 4.4, BUW_PORTAL_STONE.darkened(0.06), BUW_PORTAL_MOSS, M_STONE, M_STONE)
	_prism(box.call(-2.3, 2.3, -1.0, 0.95), py + 4.4, py + 5.4, BUW_PORTAL_STONE, BUW_PORTAL_MOSS, M_STONE, M_STONE)
	var fa := c + m * 0.95
	_buw_face(fa - sd * 1.9 + m * 0.04, fa + sd * 1.9 + m * 0.04, py + 4.62, py + 5.2, m, BUW_PORTAL_JOINT.darkened(0.08))
	# "1886-1936" as raised glyph blocks: 4, a dash, 4
	for k in 9:
		var u := -1.5 + 0.375 * float(k)
		var q := fa + sd * u + m * 0.09
		var hh := 0.36 if k != 4 else 0.06
		var yc := py + 4.91
		_buw_face(q - sd * 0.1, q + sd * 0.1, yc - hh * 0.5, yc + hh * 0.5, m, BUW_PORTAL_STONE.lightened(0.1))
	# three semicircular steps, the widest lowest (0.15 m each), in front of the pillars
	for k in 3:
		var o := c + m * (0.8 + 0.03 * float(k))
		var r := 2.2 - 0.4 * float(k)
		var ring := PackedVector2Array()
		for q in 9:
			var th := -PI * 0.5 + PI * float(q) / 8.0
			ring.append(o + m * (r * cos(th)) + sd * (r * sin(th)))
		_prism(ring, py - 0.3, py + 0.15 * float(k + 1), BUW_PORTAL_STONE.darkened(0.1 + 0.03 * float(k)), BUW_PORTAL_STONE.darkened(0.02 * float(k)), M_STONE, M_STONE)
	_collide(box.call(-2.6, 2.6, -1.05, 1.1))


## The corner's planters (F's photos): concrete troughs along the wall with lime and green foliage and flowers,
## a red barrel with a terracotta pot and fern, a black bin; both sides of the portal.
func _buw_corner_planters(g: float) -> void:
	var none := Color("#00000000")
	var m := BUW_PORTAL_DIR
	var th0 := m.angle()
	var plan: Array = [[0.62, 5.1], [0.9, 5.1], [1.18, 5.1], [-0.62, 5.1], [-0.95, 5.1]]
	var n := 0
	for pl: Array in plan:
		var d := Vector2.from_angle(th0 + float(pl[0]))
		var p := BUW_ROUND_C + d * float(pl[1])
		var ty: float = map.terrain_height(p.x, p.y)
		_g = ty
		var tg := d.orthogonal()
		var trough := PackedVector2Array([p - tg * 0.7 - d * 0.32, p + tg * 0.7 - d * 0.32, p + tg * 0.7 + d * 0.32, p - tg * 0.7 + d * 0.32])
		_prism(trough, ty - 0.1, ty + 0.62, Color("#a9a699"), none, M_STONE)
		var leaf: Color = BUW_IVY[n % BUW_IVY.size()].lightened(0.3) if n % 2 == 0 else Color("#9db23c")
		var lf := PackedVector2Array([p - tg * 0.62 - d * 0.26, p + tg * 0.62 - d * 0.26, p + tg * 0.62 + d * 0.26, p - tg * 0.62 + d * 0.26])
		var lf2 := PackedVector2Array([p - tg * 0.4 - d * 0.14, p + tg * 0.4 - d * 0.14, p + tg * 0.4 + d * 0.14, p - tg * 0.4 + d * 0.14])
		_frustum(lf, ty + 0.62, lf2, ty + 1.05, leaf)
		_cap(lf2, ty + 1.05, leaf.lightened(0.1))
		var fl: Color = BUW_FLOWERS[n % BUW_FLOWERS.size()]
		_prism(_circle(p + tg * 0.25, 0.14, 5), ty + 1.0, ty + 1.12, fl, fl, M_STONE, M_STONE)
		_collide(trough)
		n += 1
	# the red barrel with a terracotta pot and a fern on it, left (Lipowa side) of the steps
	var bd := Vector2.from_angle(th0 + 0.5)
	var bp := BUW_ROUND_C + bd * 6.9
	var by: float = map.terrain_height(bp.x, bp.y)
	_g = by
	_prism(_circle(bp, 0.4, 10), by, by + 0.95, Color("#b3302a"), Color("#8f2822"), M_STONE, M_STONE)
	_frustum(_circle(bp, 0.3, 8), by + 0.95, _circle(bp, 0.17, 8), by + 1.22, Color("#b8683f"), Color("#4b3a2c"))
	_frustum(_circle(bp, 0.14, 7), by + 1.22, _circle(bp, 0.55, 7), by + 1.6, Color("#4f7f3a"))
	var kp := BUW_ROUND_C + Vector2.from_angle(th0 + 0.78) * 6.6
	var ky: float = map.terrain_height(kp.x, kp.y)
	_g = ky
	_prism(_circle(kp, 0.28, 8), ky, ky + 0.8, Color("#2a2c2e"), Color("#1d1f20"), M_STONE, M_STONE)


## The lower garden's lawn terraces run in the mapped footway grid. Their sides taper
## to the local terrain, and the two raised approaches carry glazed entrance covers.
## Collegium Iuridicum IV, Wybrzeże Kościuszkowskie 47 (F's photos, 2026-11-13): the 19th-century
## grey villa by the library's north end. Grey render with white stone corners, string courses
## and window surrounds, three storeys of arched windows, a grey metal hipped roof with glass
## pyramids, and on the river side a square tower carrying a tall glass spire.
func _buw_ci4(site: Dictionary) -> void:
	var outline: PackedVector2Array = site.get("ci4", PackedVector2Array())
	if outline.size() < 3:
		return
	var ring := _simplify(outline, 0.6)
	_g = _ground_under(outline)
	var g := _g
	var eave := g + CI4_EAVE
	_mode = M_STONE
	var n := ring.size()
	var run := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var out := _out(ring, a, b)
		var length := a.distance_to(b)
		_wall(a, b, g - 0.4, eave, out, CI4_RENDER, run)
		run += length
		if length < 0.5:
			continue
		var e := (b - a) / length
		# the plinth, the string courses and the white corners
		_buw_face(a - e * 0.06 + out * 0.05, b + e * 0.06 + out * 0.05, g - 0.4, g + 1.1, out, CI4_STONE.darkened(0.06))
		for yy: float in [g + 4.0, g + 7.3]:
			_buw_face(a - e * 0.06 + out * 0.09, b + e * 0.06 + out * 0.09, yy, yy + 0.32, out, CI4_STONE)
		if length > 1.5:
			_buw_face(a + out * 0.13, a + e * 0.7 + out * 0.13, g + 1.1, eave, out, CI4_STONE)
			_buw_face(b - e * 0.7 + out * 0.13, b + out * 0.13, g + 1.1, eave, out, CI4_STONE)
		# arched windows: a white surround, the dark glass, a white round head (a short cap)
		var bays := floori((length - 1.6) / 3.0)
		for k in bays:
			var t := (length - bays * 3.0) * 0.5 + (k + 0.5) * 3.0
			var p := a + e * t
			for wy: Vector2 in [Vector2(g + 1.5, 2.2), Vector2(g + 4.7, 2.3), Vector2(g + 7.9, 1.7)]:
				_mode = M_STONE
				_buw_face(p - e * 0.8 + out * 0.17, p + e * 0.8 + out * 0.17, wy.x - 0.2, wy.x + wy.y + 0.45, out, CI4_STONE)
				_mode = M_GLASS
				_buw_face(p - e * 0.55 + out * 0.21, p + e * 0.55 + out * 0.21, wy.x, wy.x + wy.y, out, CI4_GLASS, t)
				_mode = M_STONE
				_buw_face(p - e * 0.38 + out * 0.21, p + e * 0.38 + out * 0.21, wy.x + wy.y, wy.x + wy.y + 0.22, out, CI4_GLASS)
	# the cornice and the hipped metal roof (over the hull: the outline's jogs stay under it)
	var hull := _hull(ring)
	var hc := _centre(hull)
	var grown := PackedVector2Array()
	var inner := PackedVector2Array()
	for p in hull:
		grown.append(hc + (p - hc) * 1.0 + (p - hc).normalized() * 0.45)
		inner.append(hc + (p - hc) * 0.55)
	_prism(grown, eave, eave + 0.45, CI4_STONE, Color(0, 0, 0, 0), M_STONE)
	_frustum(grown, eave + 0.45, inner, eave + CI4_ROOF, CI4_ROOF_COL, CI4_ROOF_COL.darkened(0.05))
	# two glass pyramids on the roof's flat top
	var ax := (hull[1] - hull[0]).normalized()
	for s: float in [-1.0, 1.0]:
		var pc := hc + ax * s * 3.0
		var sq := PackedVector2Array([pc + Vector2(-1.4, -1.4), pc + Vector2(1.4, -1.4), pc + Vector2(1.4, 1.4), pc + Vector2(-1.4, 1.4)])
		_mode = M_GLASS_ROOF
		_pyramid(sq, eave + CI4_ROOF, eave + CI4_ROOF + 2.2, CI4_SPIRE)
		_mode = M_STONE
	# the tower: on the front facing the river (the hull's edge whose normal points that way most)
	var best := 0
	var best_dot := -INF
	for i in hull.size():
		var a := hull[i]
		var b := hull[(i + 1) % hull.size()]
		var dd := _out(hull, a, b).dot(CI4_RIVER)
		if dd > best_dot and a.distance_to(b) > 6.0:
			best_dot = dd
			best = i
	var ta := hull[best]
	var tb := hull[(best + 1) % hull.size()]
	var te := (tb - ta).normalized()
	var tout := _out(hull, ta, tb)
	var tcentre := ta.lerp(tb, 0.38) - tout * 1.6
	var sq := PackedVector2Array([tcentre - te * 2.6 - tout * 2.6, tcentre + te * 2.6 - tout * 2.6,
			tcentre + te * 2.6 + tout * 2.6, tcentre - te * 2.6 + tout * 2.6])
	var tt := g + CI4_TOWER
	_prism(sq, g - 0.4, tt, CI4_RENDER, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	for i in 4:
		var a := sq[i]
		var b := sq[(i + 1) % 4]
		var o := _out(sq, a, b)
		var e := (b - a).normalized()
		_buw_face(a + o * 0.08, a + e * 0.6 + o * 0.08, g - 0.4, tt, o, CI4_STONE)
		_buw_face(b - e * 0.6 + o * 0.08, b + o * 0.08, g - 0.4, tt, o, CI4_STONE)
		var m := (a + b) * 0.5
		_mode = M_GLASS
		_buw_face(m - e * 0.5 + o * 0.11, m + e * 0.5 + o * 0.11, eave + 0.8, eave + 3.0, o, CI4_GLASS)
		_mode = M_STONE
	var cap := PackedVector2Array()
	for p in sq:
		cap.append(tcentre + (p - tcentre) * 1.12)
	_prism(cap, tt, tt + 0.5, CI4_STONE, CI4_STONE.darkened(0.05), M_STONE, M_STONE)
	# the glass spire: a glass lantern, then the tall glass needle in its steel frame
	var lan := PackedVector2Array()
	for p in sq:
		lan.append(tcentre + (p - tcentre) * 0.72)
	_mode = M_GLASS
	_prism(lan, tt + 0.5, tt + 3.2, CI4_SPIRE, Color(0, 0, 0, 0), M_GLASS)
	_mode = M_GLASS_ROOF
	_pyramid(lan, tt + 3.2, tt + CI4_SPIRE_H, CI4_SPIRE)
	_mode = M_STONE
	_collide(outline)


## The lower garden by the library's north tip (F's photos, 2026-11-13): the stream's pool under a
## stepped concrete cascade from the roof, a concrete rim round it, three steel "trees" with
## their square sunshades and beds of flowers by the pool.


func _buw_lower_garden(g: float) -> void:
	_mode = M_STONE
	_no_roof = true
	var across := BUW_HALL_AXIS
	var up := Vector2(-across.y, across.x)
	var turf := [Color("#829b54"), Color("#91a460"), Color("#7c9756")]
	for i in BUW_GARDEN_PATHS.size() - 1:
		var a0: Vector2 = BUW_GARDEN_ORIGIN + across * (BUW_GARDEN_PATHS[i] + 1.15)
		var b0: Vector2 = BUW_GARDEN_ORIGIN + across * (BUW_GARDEN_PATHS[i + 1] - 1.15)
		var prev_a := _buw_ground(a0, 0.12)
		var prev_b := _buw_ground(b0, 0.12)
		var spans := [Vector2(7.8, 0.42), Vector2(16.5, 1.75), Vector2(22.3, 2.55), Vector2(25.0, 0.12)]
		for k in spans.size():
			var span: Vector2 = spans[k]
			var a := _buw_ground(a0 + up * span.x, span.y)
			var b := _buw_ground(b0 + up * span.x, span.y)
			_buw_roof_panel(prev_a, prev_b, b, a, turf[i].darkened(0.06 * (k % 2)))
			for edge: Array in [[prev_a, a, -across], [b, prev_b, across]]:
				var p: Vector3 = edge[0]
				var q: Vector3 = edge[1]
				var n: Vector2 = edge[2]
				_quad(p, q, _buw_ground(Vector2(q.x, q.z), -0.15), _buw_ground(Vector2(p.x, p.z), -0.15),
						Vector3(n.x, 0, n.y), turf[i].darkened(0.22))
			prev_a = a
			prev_b = b
	# Paved crossings tie the lawn strips into the mapped footway grid.
	for u: float in BUW_GARDEN_PATHS:
		var p := BUW_GARDEN_ORIGIN + across * u
		var q := p + up * 18.0
		_buw_roof_panel(_buw_ground(p - across * 1.05, 0.1), _buw_ground(p + across * 1.05, 0.1),
				_buw_ground(q + across * 1.05, 0.1), _buw_ground(q - across * 1.05, 0.1), BUW_PAVING)
	var far := BUW_GARDEN_ORIGIN + across * BUW_GARDEN_PATHS[-1]
	_buw_roof_panel(_buw_ground(BUW_GARDEN_ORIGIN, 0.135), _buw_ground(far, 0.135),
			_buw_ground(far - up * 1.45, 0.135), _buw_ground(BUW_GARDEN_ORIGIN - up * 1.45, 0.135), BUW_PAVING)
	# Green approach strips on either side of the centre lawn. The upper glass is a
	# second pitch over the entrance stairs, tied into the library's wall.
	for u: float in [9.6, 23.7]:
		var p := BUW_GARDEN_ORIGIN + across * u + up * 18.0
		var q := p + up * 21.5
		var base := _buw_ground(p, 0.18).y
		var entry := g + BUW_ROOF - 2.5
		var mid := p.lerp(q, 0.54)
		var ramp := [
			[p - across * 1.18, p + across * 1.18],
			[mid - across * 1.18, mid + across * 1.18],
			[q - across * 1.18, q + across * 1.18],
		]
		for i in 2:
			var y := lerpf(base, entry - 1.8, i * 0.5)
			var next_y := lerpf(base, entry - 1.8, (i + 1) * 0.5)
			var a: Vector2 = ramp[i][0]
			var b: Vector2 = ramp[i][1]
			var c: Vector2 = ramp[i + 1][1]
			var d: Vector2 = ramp[i + 1][0]
			_buw_roof_panel(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y),
					Vector3(c.x, next_y, c.y), Vector3(d.x, next_y, d.y), BUW_PATINA)
			for side: float in [-1.0, 1.0]:
				var edge0 := (a + b) * 0.5 + across * side * 1.18
				var edge1 := (c + d) * 0.5 + across * side * 1.18
				var n := across * side
				_quad(Vector3(edge0.x, y, edge0.y), Vector3(edge1.x, next_y, edge1.y),
						Vector3(edge1.x, next_y - 0.42, edge1.y), Vector3(edge0.x, y - 0.42, edge0.y),
						Vector3(n.x, 0, n.y), BUW_CONCRETE)
		var start := p.lerp(mid, 0.55)
		var covers := [[start - across * 1.18, start + across * 1.18], ramp[1], ramp[2]]
		_buw_barrel(covers, Vector2(lerpf(base + 2.4, entry + 0.65, 0.28), entry + 0.65),
				0.38, 3.0, Color("#879f9b"), 4)
		for support: Vector2 in [mid - across * 1.13, mid + across * 1.13]:
			var support_y: float = map.terrain_height(support.x, support.y)
			_prism(_circle(support, 0.13, 4), support_y - 0.2, lerpf(base + 2.4, entry + 0.65, 0.5),
					BUW_STEEL, Color(0, 0, 0, 0), M_STONE)
	var dome_y := _buw_ground(BUW_LOWER_DOME, 0.46).y
	var dome := _circle(BUW_LOWER_DOME, 4.15, 16)
	_frustum(dome, dome_y - 1.25, dome, dome_y, BUW_CONCRETE)
	var planted_ring := _circle(BUW_LOWER_DOME, 5.4, 16)
	_frustum(planted_ring, dome_y - 1.1, _circle(BUW_LOWER_DOME, 4.6, 16), dome_y - 0.08, BUW_SHRUB)
	_collide(dome)
	_buw_garden_dome(BUW_LOWER_DOME, dome_y, 4.15, 3.05, false)
	var link := BUW_LOWER_DOME + up * 3.6
	var end := link + up * 5.4
	_buw_barrel([[link - across * 1.25, link + across * 1.25], [end - across * 1.25, end + across * 1.25]],
			Vector2.ONE * (dome_y + 1.18), 0.48, 1.25, Color("#8fa4a1"), 4)
	var pool_y := _buw_ground(BUW_POOL, 0.22).y
	_prism(_circle(BUW_POOL, BUW_POOL_R + 0.4, 12), pool_y - 0.5, pool_y, BUW_CONCRETE, BUW_CONCRETE, M_STONE, M_STONE)
	_cap(_circle(BUW_POOL, BUW_POOL_R, 12), pool_y + 0.05, BUW_WATER)
	_no_roof = false


func _buw_ground(p: Vector2, raised: float) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + raised, p.y)


## A polygon's convex hull, open (a pyramid over a concave ring folds over itself).
func _hull(q: PackedVector2Array) -> PackedVector2Array:
	var h := Geometry2D.convex_hull(q)
	if h.size() > 1 and h[0].is_equal_approx(h[-1]):
		h.resize(h.size() - 1)
	return h


# --- Bednarska baths and the attached teaching hall (docs/landmarks/specs/dziennikarstwa.md) ---

const DZIENNIKARSTWA_ORIGIN := Vector2(-273.9, -1320.0)
const DZIENNIKARSTWA_AXIS := Vector2(0.894, -0.450)
const DZIENNIKARSTWA_WALL := Color("#d7bd96")
const DZIENNIKARSTWA_ACCENT := Color("#a48d6d")
const DZIENNIKARSTWA_FRAME := Color("#f1eee4")
const DZIENNIKARSTWA_GLASS := Color("#646d74")
const DZIENNIKARSTWA_ZINC := Color("#8491a1")


func _find_dziennikarstwa() -> void:
	var baths := _landmark("Wydział Dziennikarstwa, Informacji i Bibliologii")
	if baths.size() < 3:
		return
	# The hall and the baths share one LoD2 run centred in the unnamed neck.
	var hall := _outline_at(Vector2(-251.7, -1348.6))
	_add_site("dziennikarstwa", [baths, hall])


## The five-part bathhouse front and the lower hall behind it, in the captured building state.
func _build_dziennikarstwa(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(DZIENNIKARSTWA_ORIGIN, DZIENNIKARSTWA_ORIGIN + DZIENNIKARSTWA_AXIS)
	var bottom := _g - 0.85
	var wing_eave := _g + 5.1
	var end_eave := _g + 8.65
	var portico_eave := _g + 9.05
	var baths := _lpoly([[0.0, 0.0], [65.9, 0.0], [65.9, 13.5], [56.1, 13.5],
		[56.1, 12.4], [39.6, 12.4], [39.6, 13.5], [26.3, 13.5],
		[26.3, 12.5], [9.7, 12.5], [9.7, 13.4], [0.0, 13.4]])
	_prism(baths, bottom, wing_eave, DZIENNIKARSTWA_WALL, Color.TRANSPARENT)
	_collide(baths)
	for end: Rect2 in [Rect2(0.0, 0.0, 9.7, 13.4), Rect2(56.1, 0.0, 9.8, 13.5)]:
		_prism(_lrect(end), wing_eave, end_eave, DZIENNIKARSTWA_WALL, Color.TRANSPARENT)
		var half := end.size * 0.5
		var center := end.get_center()
		_hip(center.x, center.y, half.x + 0.17, half.y + 0.17, end_eave, 2.35, DZIENNIKARSTWA_ZINC)
	_gable(9.66, 26.34, 6.25, 6.42, wing_eave, 3.7, DZIENNIKARSTWA_WALL, DZIENNIKARSTWA_ZINC, false)
	_gable(39.56, 56.14, 6.20, 6.37, wing_eave, 3.7, DZIENNIKARSTWA_WALL, DZIENNIKARSTWA_ZINC, false)
	_prism(_lrect(Rect2(26.3, 0.0, 13.3, 13.5)), wing_eave, portico_eave,
			DZIENNIKARSTWA_WALL, Color.TRANSPARENT)
	_dziennikarstwa_portico_roof(portico_eave)

	var hall := _lrect(Rect2(16.55, -45.65, 32.05, 37.25))
	var neck := _lrect(Rect2(26.35, -8.53, 12.94, 8.65))
	var hall_wall := Color("#d1bfa3")
	var hall_roof := Color("#55585c")
	var hall_deck := _g + 6.65
	_prism(neck, bottom, _g + 4.8, hall_wall, hall_roof)
	_prism(hall, bottom, hall_deck, hall_wall, hall_roof)
	var inner_rim := _ring_out(hall, -0.43)
	_ring_slab(inner_rim, hall_deck - 0.05, hall_deck + 0.34, 0.48, Color("#e0d9ce"))
	for i in inner_rim.size():
		var a := inner_rim[i]
		var b := inner_rim[(i + 1) % inner_rim.size()]
		_wall(a, b, hall_deck, hall_deck + 0.34, -_out(inner_rim, a, b), Color("#e0d9ce"))
	_lbox(32.55, -27.2, 7.45, 10.25, hall_deck, _g + 8.5, Color("#c2beb0"), M_STONE, Color("#74777a"))
	_collide(neck)
	_collide(hall)

	_dziennikarstwa_roof_detail()
	_dziennikarstwa_portico(portico_eave)
	for edge: int in [1, 2, 4, 8, 10, 11]:
		var a := baths[edge]
		var b := baths[(edge + 1) % baths.size()]
		var pavilion := edge not in [4, 8]
		var rhythm := [1, 1, 1] if pavilion else [1, 1, 1, 1, 1]
		_dziennikarstwa_bays(a, b, _out(baths, a, b), rhythm, pavilion)
	_dziennikarstwa_rear(baths, hall)


## A street gable and rear hip share the central ridge. The front projects over the portico.
func _dziennikarstwa_portico_roof(eave: float) -> void:
	var plan := _lpoly([[26.05, -0.2], [39.85, -0.2], [39.85, 17.33], [26.05, 17.33],
		[32.95, 5.23], [32.95, 17.33]])
	var roof: Array[Vector3] = []
	for i in plan.size():
		roof.append(Vector3(plan[i].x, eave if i < 4 else eave + 3.75, plan[i].y))
	for side: Array in [[0, 3, 5, 4], [1, 4, 5, 2]]:
		var a := roof[side[0]]
		var b := roof[side[1]]
		var c := roof[side[2]]
		var d := roof[side[3]]
		var normal := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, normal, DZIENNIKARSTWA_ZINC)
	var uv := Vector2(-1, -1)
	var rear := (roof[4] - roof[0]).cross(roof[1] - roof[0]).normalized()
	_tri(roof[0], roof[4], roof[1], rear, DZIENNIKARSTWA_ZINC, uv, uv, uv, -1.0)
	_tri(roof[3], roof[2], roof[5], Vector3(_b.x, 0.0, _b.y), DZIENNIKARSTWA_WALL, uv, uv, uv, -1.0)
	_soffit(_lrect(Rect2(26.05, 13.49, 13.8, 3.84)), eave, DZIENNIKARSTWA_WALL)


## The street and end returns have round heads over basement lights.
func _dziennikarstwa_bays(a: Vector2, b: Vector2, out: Vector2, rhythm: Array, upper: bool) -> void:
	var width := kit_front_out(a, b, out)
	var height := 8.65 if upper else 5.1
	kit_night("public_dark", height)
	var bays := kit_rhythm(0.30, width - 0.30, rhythm)
	kit_shade(0.06, width - 0.06, _g + height - 0.02, 0.23, DZIENNIKARSTWA_WALL)
	kit_ledge(0.05, width - 0.05, _g + 0.64, 0.19, DZIENNIKARSTWA_ACCENT, 0.08)
	var arch_trim := DZIENNIKARSTWA_FRAME.lerp(DZIENNIKARSTWA_ACCENT, 0.30)
	var ground := _g
	var arch_sill := ground + 1.52
	# The Dobra night view shows dark arches. Rate them as upper panes under public_dark.
	_g = arch_sill - 4.6
	for u: float in bays:
		kit_tenement_window(u, arch_sill, 1.73, 0.66, DZIENNIKARSTWA_FRAME,
				arch_trim, Head.ARCH, DZIENNIKARSTWA_GLASS, Bars.CROSS)
	_g = ground
	if upper:
		kit_shade(0.1, width - 0.1, _g + 4.91, 0.18, DZIENNIKARSTWA_WALL)
		kit_casements(bays, [_g + 5.59], 1.65, 0.65, DZIENNIKARSTWA_FRAME,
				DZIENNIKARSTWA_GLASS, Bars.CROSS, true)
	kit_panes(bays, [_g + 0.30], 0.83, 0.38, DZIENNIKARSTWA_GLASS, 0.10, false)


## Six pale Corinthian columns support the existing gable on Bednarska.
func _dziennikarstwa_portico(eave: float) -> void:
	kit_front(DZIENNIKARSTWA_ORIGIN, DZIENNIKARSTWA_ORIGIN + DZIENNIKARSTWA_AXIS)
	var stone := DZIENNIKARSTWA_FRAME.lerp(DZIENNIKARSTWA_WALL, 0.24)
	_lbox(32.95, 15.15, 6.57, 1.67, _g - 0.25, _g + 0.69, DZIENNIKARSTWA_ACCENT, M_STONE, stone)
	_lbox(32.95, 17.03, 3.35, 0.38, _g - 0.24, _g + 0.47, stone)
	_lbox(32.95, 17.48, 3.35, 0.20, _g - 0.23, _g + 0.24, stone)
	# The top of the ramp meets the portico landing and slopes down toward the river wing.
	var ramp := _lrect(Rect2(39.45, 15.46, 3.88, 1.27))
	var top: Array[Vector3] = []
	var grade := _g - 0.28
	for i in ramp.size():
		var p := ramp[i]
		top.append(Vector3(p.x, _g + (0.08 if i in [1, 2] else 0.69), p.y))
	for i in ramp.size():
		var next := (i + 1) % ramp.size()
		var normal := _out(ramp, ramp[i], ramp[next])
		_quad(Vector3(ramp[i].x, grade, ramp[i].y), Vector3(ramp[next].x, grade, ramp[next].y),
				top[next], top[i], Vector3(normal.x, 0.0, normal.y), DZIENNIKARSTWA_ACCENT)
	_quad(top[0], top[1], top[2], top[3], Vector3(_a.x * 0.16, 1.0, _a.y * 0.16).normalized(), stone)
	kit_colonnade(27.54, 38.36, 6, 16.21, _g + 0.70, eave - 0.58, stone, 0.38, Order.CORINTHIAN)
	_lbox(32.95, 16.19, 6.82, 0.92, eave - 0.58, eave - 0.02, stone)
	kit_face(17.33)
	kit_ledge(26.12, 39.78, eave - 0.06, 0.17, stone, 0.15)
	# A shallow relief field with higher figures at the middle of the tympanum.
	_ktri(29.45, eave + 0.43, 36.45, eave + 0.43, 32.95, eave + 1.96, 17.39, stone)
	kit_face(17.42)
	for figure: Vector2 in [Vector2(30.24, 0.35), Vector2(31.34, 0.59), Vector2(32.20, 0.92),
			Vector2(32.93, 1.22), Vector2(33.74, 0.88), Vector2(34.55, 0.70), Vector2(35.56, 0.34)]:
		kit_lesenes(figure.x, figure.x, eave + 0.46, eave + 0.46 + figure.y, 1, stone.lightened(0.12), 0.39)

	kit_face(13.5)
	kit_night("public_dark", 9.05)
	var cols := kit_rhythm(26.78, 39.12, [1, 1, 1.25, 1, 1])
	kit_casements(cols, [_g + 5.70], 1.96, 0.60, DZIENNIKARSTWA_FRAME, DZIENNIKARSTWA_GLASS, Bars.CROSS)
	var ground := _g
	var sill := ground + 1.42
	# Allow one room behind the portico to follow the evening profile.
	for bay: int in [0, 1, 3, 4]:
		_g = ground if bay == 1 else sill - 4.6
		kit_casement(cols[bay], sill, 2.08, 0.60, DZIENNIKARSTWA_FRAME, DZIENNIKARSTWA_GLASS)
	_g = ground
	kit_gateway(cols[2], _g + 0.70, 2.87, 0.86, DZIENNIKARSTWA_ACCENT, false)
	var iron := Color("#4f4d48")
	_lbox(32.95, 13.855, 2.57, 0.34, _g + 5.46, _g + 5.62, DZIENNIKARSTWA_ACCENT)
	kit_shade(30.38, 35.52, _g + 5.46, 0.28, DZIENNIKARSTWA_WALL)
	kit_face(14.16)
	kit_lesenes(30.39, 35.51, _g + 5.60, _g + 6.46, 13, iron, 0.085)
	kit_ledge(30.38, 35.52, _g + 6.43, 0.08, iron, 0.077)


## Simple reading-room glazing at the back, with a smaller row on the bathhouse.
func _dziennikarstwa_rear(baths: PackedVector2Array, hall: PackedVector2Array) -> void:
	var width := kit_front_out(baths[0], baths[1], _out(baths, baths[0], baths[1]))
	kit_night("public_dark", 8.65)
	kit_panes(_spread(1.0, width - 1.0, 22), [_g + 1.79], 0.96, 1.85, DZIENNIKARSTWA_GLASS, 0.05, false)
	var upper := [_g + 5.74]
	for lo: float in [0.35, 26.55, 56.48]:
		kit_panes(_spread(lo, lo + (12.8 if lo == 26.55 else 9.0), 3),
				upper, 1.05, 1.35, DZIENNIKARSTWA_GLASS)
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		width = kit_front_out(a, b, _out(hall, a, b))
		kit_night("public_dark", 6.65)
		var bays := _spread(1.2, width - 1.2, 9)
		if i == 2:
			bays = _spread(1.2, 8.8, 3) + _spread(width - 8.8, width - 1.2, 3)
		kit_panes(bays, [_g + 2.05], 1.59, 2.71, DZIENNIKARSTWA_GLASS, 0.05, false)


## Six flush rooflights on the zinc wings and the five largest stack groups.
func _dziennikarstwa_roof_detail() -> void:
	for p: Vector3 in [Vector3(5.4, 10.22, 7.4), Vector3(17.2, 8.35, 6.9),
			Vector3(49.2, 8.25, 5.7), Vector3(60.7, 10.25, 6.55), Vector3(43.1, 6.58, -26.5)]:
		kit_chimney(p.x, p.z, _g + p.y, 0.99, DZIENNIKARSTWA_FRAME, 0.95)
	var slope := 3.7 / 6.42
	var normal := Vector3(_b.x * slope, 1.0, _b.y * slope).normalized()
	for u: float in [13.4, 17.25, 22.1, 42.9, 47.75, 52.04]:
		var ridge := 6.25 if u < 30.0 else 6.20
		for layer in 2:
			var half_width := 0.86 - layer * 0.16
			var half_depth := 0.37 - layer * 0.12
			var pane: Array[Vector3] = []
			for i: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var v := ridge + 2.75 + i.y * half_depth
				var p := _w(u + i.x * half_width, v)
				pane.append(Vector3(p.x, _g + 8.8 - (v - ridge) * slope + 0.06 + 0.04 * layer, p.y))
			_quad(pane[0], pane[1], pane[2], pane[3], normal,
					DZIENNIKARSTWA_ZINC.lightened(0.22) if layer == 0 else DZIENNIKARSTWA_GLASS)


# --- Biała Willa at Dobra 72 (docs/landmarks/specs/artes_liberales.md) ---------------------

const ARTES_LIBERALES_ORIGIN := Vector2(-75.7, -1066.0)
const ARTES_LIBERALES_AXIS := Vector2(0.922, -0.389)
const ARTES_LIBERALES_WALL := Color("#e3dfd2")
const ARTES_LIBERALES_ACCENT := Color("#aaa698")
const ARTES_LIBERALES_FRAME := Color("#464b49")
const ARTES_LIBERALES_GLASS := Color("#798a8c")
const ARTES_LIBERALES_ANNEX := Color("#c6c3b7")
const ARTES_LIBERALES_METAL := Color("#7e887d")
const ARTES_LIBERALES_TILE := Color("#a85d4d")


func _find_artes_liberales() -> void:
	var outline := _landmark('Wydział "Artes Liberales" UW')
	if outline.size() < 3:
		return
	# The mapped part inside the outline's court is paving. Drop its shell as well as the six
	# LoD2 runs. The hull reaches no other mapped building.
	_add_site("artes_liberales", [outline, Geometry2D.convex_hull(outline)])


## The two street wings sit lower than the villa. The central court remains open beneath the deck.
func _build_artes_liberales(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var bottom := _g - 0.85
	var annex_eave := _g + 5.45

	var width := kit_front(Vector2(-88.2, -1088.8), Vector2(-72.9, -1101.4))
	var north := _lrect(Rect2(0.0, 0.0, width, 7.65))
	_prism(north, bottom, annex_eave, ARTES_LIBERALES_ANNEX, Color.TRANSPARENT)
	_gable(-0.14, width + 0.14, 3.825, 3.965, annex_eave, 2.1,
			ARTES_LIBERALES_ANNEX, ARTES_LIBERALES_METAL)
	_collide(north)

	kit_front(ARTES_LIBERALES_ORIGIN, ARTES_LIBERALES_ORIGIN + ARTES_LIBERALES_AXIS)
	var south := _lrect(Rect2(0.0, -7.85, 19.9, 7.85))
	_prism(south, bottom, annex_eave, ARTES_LIBERALES_ANNEX, Color.TRANSPARENT)
	_gable(-0.14, 20.04, -3.925, 4.065, annex_eave, 2.1,
			ARTES_LIBERALES_ANNEX, ARTES_LIBERALES_METAL)
	_collide(south)
	var north_link := _lpoly([[16.85, -28.6], [21.4, -29.9], [24.1, -26.9], [23.8, -23.6],
		[18.8, -23.6]])
	var south_link := _lpoly([[19.52, -7.92], [21.0, -3.92], [23.62, -1.44], [28.55, -6.4],
		[25.97, -9.3], [23.75, -10.35]])
	_prism(north_link, bottom, _g + 3.8, ARTES_LIBERALES_ANNEX, ARTES_LIBERALES_METAL)
	_prism(south_link, bottom, _g + 3.95, ARTES_LIBERALES_ANNEX, Color.TRANSPARENT)
	_frustum(south_link, _g + 3.95, _ring_out(south_link, -1.18), _g + 5.35,
			ARTES_LIBERALES_METAL, ARTES_LIBERALES_METAL)
	_collide(north_link)
	_collide(south_link)

	var paving := Color("#b7ad99")
	_lbox(20.88, -16.05, 2.83, 10.35, bottom, _g + 1.56, paving, M_STONE, paving)
	_lbox(1.98, -17.12, 1.32, 1.52, bottom, _g + 1.4, paving, M_STONE, paving)
	_lbox(10.12, -17.13, 8.09, 0.99, _g + 1.19, _g + 1.48, paving, M_STONE, paving)
	_soffit(_lrect(Rect2(2.03, -18.12, 16.18, 1.98)), _g + 1.19, paving)

	var villa_eave := _g + 7.3
	var villa := _lrect(Rect2(23.6, -24.0, 9.8, 13.95))
	var entry := _lrect(Rect2(22.17, -19.16, 1.53, 4.05))
	var garden_link := _lrect(Rect2(33.32, -14.10, 9.69, 4.15))
	var east := _lrect(Rect2(42.9, -20.8, 6.4, 10.9))
	_prism(villa, bottom, villa_eave, ARTES_LIBERALES_WALL, Color.TRANSPARENT)
	_prism(entry, _g + 1.52, _g + 7.8, ARTES_LIBERALES_WALL, Color.TRANSPARENT)
	_gable(22.05, 27.7, -17.135, 2.13, _g + 7.8, 2.0,
			ARTES_LIBERALES_WALL, ARTES_LIBERALES_TILE, false)
	for v: float in [-21.5, -17.1, -12.75]:
		_prism(_rect(31.65, v, 1.48, 1.22), _g + 7.25, _g + 8.4,
				ARTES_LIBERALES_WALL, Color.TRANSPARENT)
		_gable(33.25, 30.14, v, 1.29, _g + 8.4, 1.0,
				ARTES_LIBERALES_WALL, ARTES_LIBERALES_TILE, false)
	_prism(garden_link, bottom, _g + 6.6, ARTES_LIBERALES_WALL, Color("#68635d"))
	_gable(36.75, 33.31, -12.025, 2.16, _g + 6.6, 1.1,
			ARTES_LIBERALES_WALL, ARTES_LIBERALES_TILE, false)
	_prism(east, bottom, _g + 6.9, ARTES_LIBERALES_WALL, Color.TRANSPARENT)
	for ring: PackedVector2Array in [villa, garden_link, east]:
		_collide(ring)

	# Both red ridges run across the street-wing axis.
	kit_front(_w(23.6, -24.0), _w(23.6, -10.05))
	_gable(-0.16, 14.11, -4.9, 5.06, villa_eave, 3.45, ARTES_LIBERALES_WALL, ARTES_LIBERALES_TILE)
	_gable(3.04, 14.26, -22.5, 3.36, _g + 6.9, 2.3, ARTES_LIBERALES_WALL, ARTES_LIBERALES_TILE)
	_artes_liberales_roof_detail()
	_artes_liberales_annex(north, 2, [1, -1.2])
	_artes_liberales_annex(south, 0, [-1.2, 1])
	_artes_liberales_terrace(villa, entry)
	_artes_liberales_garden(villa, [1, 1, 1.25], 7.3)
	_artes_liberales_garden(garden_link, [1, -0.6, 1], 6.6)
	_artes_liberales_garden(east, [1, 1], 6.9)


## The annexes expose the long rows to the court, and a single bay at each Dobra end.
func _artes_liberales_annex(ring: PackedVector2Array, court: int, street: Array) -> void:
	for edge: int in [0, 2, 3]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 5.45)
		kit_shade(0.08, width - 0.08, _g + 5.38, 0.25, ARTES_LIBERALES_ANNEX)
		if edge == 3:
			kit_casements(kit_rhythm(0.44, width - 0.44, street), [_g + 2.73],
					1.23, 0.56, ARTES_LIBERALES_FRAME, ARTES_LIBERALES_GLASS, Bars.MULLION)
		elif edge == court:
			var bays := kit_rhythm(0.75, width - 0.75, [1, 1, 1, 1, 1, 1])
			kit_casements(bays, [_g + 3.07], 1.14, 0.77, ARTES_LIBERALES_FRAME, ARTES_LIBERALES_GLASS, Bars.MULLION)
			kit_panes(bays, [_g + 0.61], 0.92, 0.64, ARTES_LIBERALES_GLASS)
		else:
			var bays := kit_rhythm(0.85, width - 0.85, [1, 1, 1, 1, 1, 1])
			kit_casements(bays, [_g + 3.03], 1.25, 0.68, ARTES_LIBERALES_FRAME,
					ARTES_LIBERALES_GLASS, Bars.MULLION, false)
			kit_ledge(0.08, width - 0.08, _g + 0.24, 0.19, ARTES_LIBERALES_ACCENT, 0.07)


## The wider centre axis sits on the projecting cross-gable, above a warm vestibule.
func _artes_liberales_terrace(villa: PackedVector2Array, entry: PackedVector2Array) -> void:
	var width := kit_front_out(villa[3], villa[0], _out(villa, villa[3], villa[0]))
	var bays := kit_rhythm(0.31, width - 0.31, [1, 1.4, 1])
	kit_night("office_rows", 7.3)
	for u: float in [bays[0], bays[2]]:
		kit_tenement_window(u, _g + 2.63, 1.56, 0.63, ARTES_LIBERALES_FRAME,
				ARTES_LIBERALES_ACCENT, Head.LINTEL, ARTES_LIBERALES_GLASS, Bars.CROSS)
		kit_casement(u, _g + 5.29, 1.36, 0.59, ARTES_LIBERALES_FRAME, ARTES_LIBERALES_GLASS, Bars.CROSS)
	kit_shade(0.10, bays[1] - 2.07, _g + 7.22, 0.19, ARTES_LIBERALES_WALL)
	kit_shade(bays[1] + 2.07, width - 0.10, _g + 7.22, 0.19, ARTES_LIBERALES_WALL)
	width = kit_front_out(entry[3], entry[0], _out(entry, entry[3], entry[0]))
	kit_night("office_rows", 7.8)
	var door := width * 0.5
	kit_gateway(door, _g + 1.56, 2.35, 0.98, ARTES_LIBERALES_ACCENT, false)
	var ground := _g
	_g += 1.56  # kit_lobby's sill is local to the raised terrace.
	kit_lobby(door - 0.87, door + 0.87, 2.30, Color("#c9a778"), true)
	_g = ground
	kit_casements([door - 0.48, door + 0.48], [_g + 5.30], 1.46, 0.33,
			ARTES_LIBERALES_FRAME, ARTES_LIBERALES_GLASS, Bars.MULLION, true)
	kit_casement(door, _g + 7.32, 0.36, 0.25, ARTES_LIBERALES_FRAME, ARTES_LIBERALES_GLASS, Bars.NONE, false)

	# Light ironwork keeps the two side courts visible through the approach.
	kit_front(ARTES_LIBERALES_ORIGIN, ARTES_LIBERALES_ORIGIN + ARTES_LIBERALES_AXIS)
	for side: float in [-18.08, -16.18]:
		for u: float in _spread(2.19, 18.16, 9):
			_lbox(u, side, 0.032, 0.032, _g + 1.46, _g + 2.30, ARTES_LIBERALES_FRAME)
		_lbox(10.175, side, 8.02, 0.037, _g + 2.30, _g + 2.36, ARTES_LIBERALES_FRAME)


## Garden-facing walls keep the changing bay rhythm through the three roof heights.
func _artes_liberales_garden(ring: PackedVector2Array, rhythm: Array, height: float) -> void:
	var width := kit_front_out(ring[2], ring[3], _out(ring, ring[2], ring[3]))
	kit_night("office_rows", height)
	var bays := kit_rhythm(0.35, width - 0.35, rhythm)
	kit_casements(bays, [_g + 2.29, _g + 4.70], 1.31, 0.57, ARTES_LIBERALES_FRAME,
			ARTES_LIBERALES_GLASS, Bars.CROSS, true)
	kit_shade(0.07, width - 0.07, _g + height - 0.04, 0.19, ARTES_LIBERALES_WALL)
	width = kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("office_rows", height)
	kit_panes(_spread(0.65, width - 0.65, rhythm.size()), [_g + 2.34, _g + 4.78],
			0.95, 1.23, ARTES_LIBERALES_GLASS)


## Two flush lights on the west tile slope, and small pale stacks on the three roof groups.
func _artes_liberales_roof_detail() -> void:
	for p: Vector3 in [Vector3(2.05, 10.32, -4.95), Vector3(11.98, 10.28, -4.85),
			Vector3(11.95, 8.78, -22.20)]:
		kit_chimney(p.x, p.z, _g + p.y, 0.78, ARTES_LIBERALES_WALL, 0.66)
	var slope := 3.45 / 5.06
	var normal := Vector3(_b.x * slope, 1.0, _b.y * slope).normalized()
	for u: float in [2.65, 11.35]:
		var pane: Array[Vector3] = []
		for q: Vector2 in [Vector2(-0.48, -3.13), Vector2(0.48, -3.13),
				Vector2(0.48, -2.46), Vector2(-0.48, -2.46)]:
			var p := _w(u + q.x, q.y)
			pane.append(Vector3(p.x, _g + 10.80 - (q.y + 4.9) * slope, p.y))
		_quad(pane[0], pane[1], pane[2], pane[3], normal, ARTES_LIBERALES_GLASS)
	# Small garden dormer windows fit inside the three existing gables.
	var along := ARTES_LIBERALES_AXIS.normalized()
	var across := Vector2(-along.y, along.x)
	for v: float in [-21.5, -17.1, -12.75]:
		var centre := ARTES_LIBERALES_ORIGIN + along * 33.13 + across * v
		var width := kit_front_out(centre - across * 1.22, centre + across * 1.22, along)
		kit_night("public_dark", 9.4)
		kit_casement(width * 0.5, _g + 7.56, 0.66, 0.36, ARTES_LIBERALES_FRAME,
				ARTES_LIBERALES_GLASS, Bars.MULLION, false)


# --- Centrum Nauki Kopernik ---------------------------------------------------------------------

## Plan datum at the street corner. U runs down the street, V toward the river.
## The six roof corners straighten the named map outline where the low link joins it.
const KOP_ORIGIN := Vector2(259.6, -887.6)
const KOP_AXIS := Vector2(0.6248, 0.7810)
const KOP_BODY := [[0.0, 0.0], [130.0, 0.4], [130.0, 49.7], [53.0, 49.7], [50.0, 100.5], [0.4, 100.2]]
const KOP_ROOF := 13.0
const KOP_PANELS := [Color("#ba8982"), Color("#a17670"), Color("#8f645f"),
		Color("#be958d"), Color("#c4b2a9"), Color("#9d908c")]
const KOP_FRAME := Color("#c5c2b9")
const KOP_MULLION := Color("#a5a9a4")
const KOP_GLASS := Color("#688187")
const KOP_SPANDREL := Color("#38444a")
const KOP_DARK := Color("#473839")
const KOP_RUST := Color("#a24f42")
const KOP_DRUM := Color("#ae5149")
const KOP_RIM := Color("#cbc5b9")
const KOP_DECK := Color("#b8b3a9")
const KOP_TEAL := Color("#3f7978")
const KOP_CONCRETE := Color("#c9c0ad")
const KOP_WELL := Color("#283137")
const KOP_BEDS := [Color("#788859"), Color("#849144"), Color("#a8a452"),
		Color("#66784d"), Color("#9f8b60"), Color("#865b56"), Color("#9aa68a")]
const KOP_DOME := Color("#edede7")

## The 24 groups across the street front in h045. The hall is group 3. Openings
## after the hall alternate blind panels, slits, straight bays and leaning bays.
const KOP_CITY_WIDTHS := [3, 4, 26, 4, 7, 4, 5, 7, 3, 5, 4, 6, 3, 4, 6, 4, 3, 5, 4, 6, 4, 4, 5, 4]
const KOP_CITY_BAYS := [0, 1, 5, 0, -3, 1, 2, 3, 0, -3, 2, 4, 0, -3, 4, 1, 0, 3, 2, 4, 1, 2, -3, 1]
const KOP_COURT_WIDTHS := [4, 3, 5, 2, 5, 7, 3, 4, 5, 3, 4, 6, 3, 4, 5, 3, 6, 5]
const KOP_COURT_BAYS := [0, 1, 0, 2, 1, -3, 0, 2, 0, 1, 4, 0, 1, 2, 3, 0, 4, 1]
const KOP_RETURN_WIDTHS := [3, 4, 4, 2, 6, 3, 4]
const KOP_RETURN_BAYS := [0, 1, 3, 0, 4, -3, 1]

## Roof craters, from the street side of the crossbar toward the river, then along
## the long wing. U, V, radius and turn are in the roof's frame.
const KOP_CRATERS := [Vector4(17, 13, 8.0, 0.18), Vector4(17, 32, 8.4, 0.8),
		Vector4(23, 64, 8.8, 0.48), Vector4(23, 86, 8.8, -0.22),
		Vector4(84, 19, 7.8, 1.04), Vector4(111, 12, 6.4, 0.42)]
## Planting bands have their two side limits followed by the breaks along the band.
## The crossbar bands run riverward. The stem bands run down the long wing.
const KOP_CROSS_BEDS := [
		[2.1, 9.3, 2, 12, 23, 37, 46, 65, 82, 98],
		[10.0, 23.5, 3, 12, 23, 40, 51, 59, 73, 85, 98],
		[24.6, 35.2, 2, 18, 28, 42, 54, 69, 79, 98],
		[36.5, 47.6, 2, 15, 25, 36, 50, 61, 69, 83, 97],
]
const KOP_STEM_BEDS := [
		[2.2, 11.5, 50, 65, 75, 91, 106, 116, 128],
		[12.0, 23.3, 50, 63, 73, 90, 102, 114, 128],
		[24.1, 35.5, 50, 57, 72, 83, 98, 113, 127],
		[36.5, 47.6, 50, 61, 79, 92, 105, 116, 128],
]


func _find_kopernik() -> void:
	var outline := _landmark("Centrum Nauki Kopernik")
	if outline.size() < 3:
		return
	var planet := _landmark("Planetarium Niebo Kopernika")
	_add_site("kopernik", [outline, planet])
	if sites.is_empty() or sites[-1]["key"] != "kopernik":
		return
	var site: Dictionary = sites[-1]
	site["ring"] = outline
	site["planet"] = planet
	var low: Array[PackedVector2Array] = []
	for bld in _parts_in(outline, func(b2: Dictionary) -> bool: return float(b2["h"]) > float(b2["mh"])):
		var q := _pts(bld["p"])
		if float(bld["h"]) < 5.0:
			low.append(q)
		elif float(bld["mh"]) > 1.0:
			site["lifted"] = q
	site["low"] = low


func _kop_frame_plan() -> void:
	_o = KOP_ORIGIN
	_a = KOP_AXIS.normalized()
	_b = Vector2(_a.y, -_a.x)


func _build_kopernik(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["ring"]
	_g = _ground_under(outline)
	var street := -INF
	for q in outline:
		street = maxf(street, map.terrain_height(q.x, q.y))
	var top := street + KOP_ROOF
	_kop_frame_plan()
	var body := _lpoly(KOP_BODY)
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		var ground: float = minf(street, map.terrain_height((a.x + b.x) * 0.5, (a.y + b.y) * 0.5))
		match i:
			0:
				_kop_front(width, ground, top, KOP_CITY_WIDTHS, KOP_CITY_BAYS, i)
			1:
				_kop_frame(width, ground, top)
			2, 3:
				_kop_front(width, ground, top, KOP_COURT_WIDTHS if i == 2 else KOP_RETURN_WIDTHS,
						KOP_COURT_BAYS if i == 2 else KOP_RETURN_BAYS, i)
			4:
				_kop_river(width, ground, top)
			5:
				_kop_cantilever(width, street, top)
	_collide(outline)
	_kop_frame_plan()
	for wing: PackedVector2Array in site.get("low", []):
		if _local(_centre(wing)).x < 0.0:
			_kop_kiosk(wing, street)
	_kop_roof(body, top)
	var planet: PackedVector2Array = site["planet"]
	if planet.size() >= 3:
		_kop_planet(planet, top)


func _kop_front(width: float, ground: float, top: float, widths: Array, bays: Array, side: int) -> void:
	var centres := kit_rhythm(0.0, width, widths)
	kit_flat(6.0)
	var left := 0.0
	for i in centres.size():
		var right := 2.0 * centres[i] - left
		var span := right - left
		var kind: int = bays[i]
		if kind == 5:
			_kop_hall(left, right, ground, top)
		else:
			_kop_panels(left, right, _g - 0.4, top, side * 31 + i, true)
			var sill := ground + (1.1 if kind != 1 else 2.6)
			var height := top - sill - (1.0 if kind != 1 else 2.2)
			match absi(kind):
				1, 2:
					var windows := 2 if kind == 2 and span > 4.5 else 1
					for k in windows:
						var centre := centres[i] + (float(k) - (windows - 1) * 0.5) * 1.36
						_kop_straight_bay(centre, sill, height, 0.8 if kind == 1 else 1.15, 3)
				3:
					_kop_slanted_bay(centres[i], sill, height, span * 0.63, signf(kind) * minf(span * 0.27, 1.35))
				4:
					_kop_straight_bay(centres[i], sill, height, span * 0.62, 3)
		left = right
	kit_shade(0.0, width, top - 0.09, 0.26, KOP_DARK)


## Flat strips fill every run, with a deterministic variation in width and panel tone.
func _kop_panels(left: float, right: float, y0: float, y1: float, seed: int, seams := false) -> void:
	var u := left
	var i := 0
	while u < right - 0.01:
		var next := minf(right, u + lerpf(1.05, 3.9, _kop_hash(seed, i)))
		if right - next < 0.7:
			next = right
		var colour: Color = KOP_PANELS[(seed * 7 + i * 5) % KOP_PANELS.size()]
		_kquad(u, next, y0, y1, 0.0, colour)
		if seams and i % 3 == seed % 3 and next - u > 1.4:
			var seam := next - 0.28
			_kquad(seam, next, y0 + (y1 - y0) * 0.23, y1 - 0.42, 0.023, KOP_PANELS[4])
		u = next
		i += 1


func _kop_straight_bay(u: float, sill: float, height: float, width: float, floors: int) -> void:
	var rise := height / floors
	for floor in floors:
		kit_casement(u, sill + rise * floor, rise - 0.18, width * 0.5, KOP_FRAME,
				KOP_GLASS, Bars.MULLION if width > 2.5 else Bars.NONE, false)


## A leaning mullioned opening follows the panel cut through every storey.
func _kop_slanted_bay(u: float, y: float, height: float, width: float, lean: float) -> void:
	_kop_lean_quad(u, y - 0.08, height + 0.16, width + 0.22, lean, 0.045, KOP_FRAME, M_STONE)
	_kop_lean_quad(u, y, height, width, lean, 0.07, KOP_WELL, M_STONE)
	for floor in 3:
		var rise := height / 3.0
		var shift := lean * (float(floor) / 3.0 - 0.5)
		_kop_lean_quad(u + shift + lean / 6.0, y + rise * floor + 0.10, rise - 0.23,
				width - 0.13, lean / 3.0, 0.095, KOP_GLASS, _lit_flat(u, y + rise * floor))
	_kop_lean_quad(u, y + 0.06, height - 0.12, 0.075, lean, 0.12, KOP_MULLION, M_STONE)


func _kop_lean_quad(u: float, y: float, height: float, width: float, lean: float,
		v: float, col: Color, material: float) -> void:
	var a := _w(u - (width + lean) * 0.5, v)
	var b := a + _a * width
	var c := b + _a * lean
	var d := a + _a * lean
	var keep := _mode
	_mode = material
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y + height, c.y),
			Vector3(d.x, y + height, d.y), Vector3(_b.x, 0, _b.y), col,
			Vector2(0, y - _g), Vector2(width, y - _g), Vector2(width + lean, y + height - _g),
			Vector2(lean, y + height - _g), y + height - _g)
	_mode = keep


func _kop_hall(left: float, right: float, ground: float, top: float) -> void:
	var header := top - 2.7
	_kop_panels(left, right, header, top, 19)
	kit_face(-1.7)
	_kquad(left, right, _g - 0.4, header, -1.7, KOP_DARK)
	kit_curtain(left, right, ground + 0.2, header - 0.16, 2.35, 3.25, KOP_GLASS, KOP_SPANDREL, KOP_MULLION)
	kit_face(-1.61)
	kit_shade(left, right, header - 0.06, 0.62, KOP_DARK)
	for u in kit_rhythm(left + 2.4, right - 2.4, [2, 3, 3, 2]):
		_kquad(u - 1.18, u + 1.18, ground + 0.2, ground + 2.74, -1.59, KOP_FRAME)
		_kquad(u - 1.08, u + 1.08, ground + 0.25, ground + 2.65, -1.56, KOP_GLASS, M_PAVILION)
		_kquad(u - 0.035, u + 0.035, ground + 0.25, ground + 2.65, -1.53, KOP_FRAME)
	kit_face(0.0)
	for u: float in [left, right]:
		var a := _w(u, -1.7)
		var b := _w(u, 0.0)
		_wall(a, b, _g - 0.4, header, _a if u == left else -_a, KOP_DARK)
	_soffit(_rect((left + right) * 0.5, -0.85, (right - left) * 0.5, 0.85), header, KOP_DARK)


## The southeast end has an open steel gallery in front of its curtain wall.
func _kop_frame(width: float, ground: float, top: float) -> void:
	_kquad(0.0, width, _g - 0.4, top, 0.0, KOP_DARK)
	kit_curtain(0.2, width - 0.2, ground + 0.35, top - 0.6, 3.3, 3.4, KOP_GLASS, KOP_SPANDREL, KOP_MULLION)
	var decks := [ground + 4.2, ground + 8.4]
	for y: float in decks:
		_prism(_rect(width * 0.5, 1.26, width * 0.5, 1.24), y - 0.17, y,
				KOP_MULLION, KOP_MULLION, M_STONE, M_STONE)
		kit_face(2.5)
		kit_ribbon(0.2, width - 0.2, y + 0.07, 0.88, 3.4, KOP_MULLION, KOP_GLASS.darkened(0.24))
	for i in 12:
		var u := lerpf(0.2, width - 0.2, i / 11.0)
		_kquad(u - 0.10, u + 0.10, ground + 0.05, top - 0.20, 2.66, KOP_FRAME)
	for floor in 2:
		var u := width * (0.18 + floor * 0.35)
		var low := _w(u, 3.05)
		var high := _w(u + 10.0, 3.05)
		var y0: float = ground if floor == 0 else decks[floor - 1]
		var y1: float = decks[floor]
		_beam(Vector3(low.x, y0 + 0.1, low.y), Vector3(high.x, y1, high.y), 0.82, KOP_MULLION)


func _kop_river(width: float, ground: float, top: float) -> void:
	var soffit := top - 7.0
	_kop_panels(0, width, soffit, top, 40)
	kit_face(-1.55)
	_kquad(0, width, _g - 0.4, soffit, -1.55, KOP_DARK)
	kit_ribbon(0.25, width - 0.25, ground + 0.4, maxf(1.7, soffit - ground - 1.1), 3.7, KOP_MULLION, KOP_GLASS)
	kit_face(0.0)
	kit_shade(0.0, width, soffit + 0.38, 0.36, KOP_DARK)
	for u: float in [0.0, width]:
		_wall(_w(u, -1.55), _w(u, 0.0), _g - 0.4, soffit, -_a if u == 0.0 else _a, KOP_DARK)
	_soffit(_rect(width * 0.5, -0.775, width * 0.5, 0.775), soffit, KOP_DARK)


## The return's shadowed gallery projects below the continuous roof edge.
func _kop_cantilever(width: float, street: float, top: float) -> void:
	_kop_panels(0.0, width, _g - 0.4, top, 58)
	var y := street + 4.6
	var gallery := _rect(width * 0.5, 1.27, width * 0.5 - 0.20, 1.16)
	_prism(gallery, y, y + 3.15, KOP_DARK, KOP_DARK.lightened(0.17), M_STONE, M_STONE)
	_soffit(gallery, y, KOP_DARK)
	kit_face(2.43)
	kit_ribbon(0.45, width - 0.45, y + 0.55, 2.1, 5.0, KOP_MULLION.darkened(0.28), KOP_GLASS.darkened(0.18))
	kit_face(0.0)
	kit_ribbon(1.3, width - 1.3, y + 3.65, 2.25, 5.5, KOP_MULLION, KOP_GLASS.darkened(0.12))
	kit_shade(0.2, width - 0.2, y, 0.60, KOP_DARK)


func _kop_kiosk(wing: PackedVector2Array, street: float) -> void:
	var base := kit_ccw(_simplify(wing, 0.65))
	var centre := _centre(base)
	var hip := _kop_scaled(base, centre, 0.66)
	var ground := _ground_under(base)
	_prism(base, ground - 0.25, street + 3.0, KOP_RUST, Color.TRANSPARENT, M_STONE, M_STONE)
	_frustum(base, street + 3.0, hip, street + 4.75, KOP_RUST.lightened(0.18), KOP_GLASS)


func _kop_roof(body: PackedVector2Array, top: float) -> void:
	_mode = M_STONE
	var roof := kit_ccw(body)
	_cap(roof, top, KOP_DECK)
	var rim_in := _largest(Geometry2D.offset_polygon(roof, -0.44, Geometry2D.JOIN_MITER))
	if rim_in.size() == roof.size():
		# Match corners since Clipper can rotate the inset ring.
		var inner := PackedVector2Array()
		for i in roof.size():
			var closest := 0
			for j in rim_in.size():
				if rim_in[j].distance_squared_to(roof[i]) < rim_in[closest].distance_squared_to(roof[i]):
					closest = j
			inner.append(rim_in[closest])
		_parapet(roof, top, 0.55, KOP_RIM)
		_parapet(inner, top, 0.55, KOP_RIM.darkened(0.16))
		_kop_band(roof, top + 0.55, inner, top + 0.55, KOP_RIM)
	var keep: Array[PackedVector2Array] = []
	for i in KOP_CRATERS.size():
		var c: Vector4 = KOP_CRATERS[i]
		var base := _kop_crater(_w(c.x, c.y), c.z, c.w, top, i == 1, i)
		keep.append(_kop_scaled(base, _w(c.x, c.y), 1.16))
	var strip := _rect(44.5, 17.6, 1.82, 15.0)
	_prism(strip, top, top + 0.38, KOP_RIM, Color.TRANSPARENT, M_STONE)
	var glass := _rect(44.5, 17.6, 1.51, 14.70)
	_kop_band(strip, top + 0.38, glass, top + 0.41, KOP_RIM)
	_cap(kit_ccw(glass), top + 0.41, KOP_TEAL)
	for i in 6:
		var pane := _rect(44.5, 5.35 + i * 4.9, 1.40, 2.40)
		_cap_piece(pane, top + 0.435, KOP_TEAL.lightened(0.06 + 0.10 * (i % 2)))
	keep.append(_rect(44.5, 17.6, 2.65, 15.7))
	keep.append(_kop_roof_head(Rect2(2.2, 28.0, 5.4, 4.1), top, 2.35))
	keep.append(_kop_roof_head(Rect2(118.6, 27.0, 5.9, 4.5), top, 2.7))
	_kop_planting(KOP_CROSS_BEDS, true, top, keep)
	_kop_planting(KOP_STEM_BEDS, false, top, keep)


func _kop_roof_head(box: Rect2, top: float, height: float) -> PackedVector2Array:
	var ring := kit_ccw(_lrect(box))
	_prism(ring, top, top + height - 0.3, KOP_GLASS, Color.TRANSPARENT, M_PAVILION)
	_frustum(ring, top + height - 0.3, kit_ccw(_lrect(box, -0.29)), top + height,
			KOP_MULLION, KOP_TEAL.lightened(0.10))
	return _lrect(box, 0.8)


## The inner ring drops to the dark well, with a low blue floor in the second crater.
func _kop_crater(c: Vector2, radius: float, turn: float, top: float, blue: bool, index: int) -> PackedVector2Array:
	var base := PackedVector2Array()
	for i in 5:
		var angle := turn + float(i) * TAU / 5.0
		var d := _a * cos(angle) + _b * sin(angle)
		base.append(c + d * radius * [1.03, 0.88, 1.16, 0.96, 1.06][(i + index) % 5])
	var rim := _kop_scaled(base, c, 0.74)
	var hole := _kop_scaled(base, c, 0.61 if blue else 0.52)
	var foot := _kop_scaled(base, c, 0.57 if blue else 0.46)
	var lip := top + (1.05 if blue else 1.15 + 0.25 * _kop_hash(index, 9))
	var floor_y := top + (0.67 if blue else 0.11)
	_kop_band(base, top, rim, lip, KOP_CONCRETE)
	_kop_band(rim, lip, hole, lip, KOP_CONCRETE.lightened(0.12))
	_kop_band(hole, lip, foot, floor_y, KOP_WELL.lightened(0.15))
	if blue:
		for i in foot.size():
			var a := foot[i]
			var b := foot[(i + 1) % foot.size()]
			var tint := Color("#658798").lightened(_kop_hash(i, 4) * 0.14)
			_kop_face(Vector3(a.x, floor_y, a.y), Vector3(b.x, floor_y, b.y),
					Vector3(c.x, floor_y, c.y), tint)
	else:
		_cap(kit_ccw(foot), floor_y, KOP_WELL)
	return base


## The path is the exposed deck between irregular ten-sided planting patches.
## Bend the bands together so the gaps go through at the junctions.
func _kop_planting(bands: Array, across: bool, top: float, keep: Array[PackedVector2Array]) -> void:
	for row in bands.size():
		var band: Array = bands[row]
		var low: float = band[0]
		var high: float = band[1]
		for i in range(2, band.size() - 1):
			var start: float = band[i] + 0.65
			var end: float = band[i + 1] - 0.65
			var mid := lerpf(start, end, 0.38 + 0.24 * _kop_hash(row, i))
			var cut := minf(2.0, (end - start) * 0.24)
			var bite := (high - low) * (0.19 + _kop_hash(i, row) * 0.17)
			var local := [Vector2(start, low + bite), Vector2(start + cut, low),
					Vector2(mid, low + bite * 0.56), Vector2(end - cut, low + bite * 0.34),
					Vector2(end, low + bite * 1.25), Vector2(end, high - bite * 0.8),
					Vector2(end - cut, high), Vector2(mid, high - bite * 0.95),
					Vector2(start + cut, high), Vector2(start, high - bite)]
			var patch := PackedVector2Array()
			for p: Vector2 in local:
				var fade := smoothstep(1.0, 12.0, minf(p.y, 49.0 - p.y))
				var bend := (2.45 * sin(p.x * 0.16) + 0.65 * sin(p.x * 0.49)) * fade
				var along := p.x + 1.18 * sin(p.y * 0.29)
				var cross := p.y + bend
				patch.append(_w(cross, along) if across else _w(along, cross))
			var parts: Array[PackedVector2Array] = [kit_ccw(patch)]
			for obstacle in keep:
				var clear: Array[PackedVector2Array] = []
				for part in parts:
					for piece in Geometry2D.clip_polygons(part, obstacle):
						if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
							clear.append(piece)
				parts = clear
			var colour: Color = KOP_BEDS[(i * 3 + row * 5 + (2 if across else 0)) % KOP_BEDS.size()]
			for part in parts:
				if absf(_area(part)) >= 3.0:
					# _cap's near-coplanar clipping treats a 2.5 cm offset as the same deck.
					_cap_piece(part, top + 0.025, colour)


## Low connector from the notch to the recessed base of the planetarium.
func _kop_planet(planet: PackedVector2Array, top: float) -> void:
	_g = _ground_under(planet)
	var g := _g
	var link := _lpoly([[49.5, 64.0], [59.5, 71.5], [58.7, 76.4], [49.2, 69.0]])
	_prism(kit_ccw(link), g - 0.4, g + 4.5, KOP_SPANDREL, KOP_DARK, M_PAVILION, M_STONE)
	var base := _lpoly([[54.5, 72.0], [59.5, 68.2], [82.5, 68.5], [89.2, 74.0],
			[88.0, 92.1], [82.6, 98.1], [62.2, 96.4], [54.7, 90.1]])
	var c := _centre(base)
	var foot := _kop_scaled(base, c, 0.82)
	var edge := top + 0.80
	var crown := _kop_scaled(base, c, 0.94)
	var collar := _kop_scaled(base, c, 0.62)
	var well := _kop_scaled(base, c, 0.57)
	var base_y := g + 3.25
	var shoulder := lerpf(base_y, edge, 0.80)
	var bevel := _kop_scaled(base, c, 1.02)
	_mode = M_PAVILION
	_frustum(foot, g - 0.4, foot, base_y, KOP_SPANDREL)
	_mode = M_STONE
	_soffit(base, base_y, KOP_DARK)
	_kop_band(base, base_y, bevel, shoulder, KOP_DRUM, true)
	_kop_band(bevel, shoulder, crown, edge, KOP_DRUM.lightened(0.08), true)
	_kop_band(crown, edge, collar, edge, KOP_DRUM.lightened(0.14))
	_kop_band(collar, edge, well, edge - 2.4, KOP_WELL)
	_mode = M_PAVILION
	_kop_band(well, edge - 2.4, _kop_scaled(base, c, 0.49), edge - 2.88, KOP_SPANDREL)
	_mode = M_STONE
	var dome_y := edge - 2.67
	var prev := _circle(c, 8.9, 16)
	for step: Vector3 in [Vector3(7.9, 2.6, 0), Vector3(5.6, 4.6, 2.6), Vector3(2.85, 5.8, 4.6)]:
		var ring := _circle(c, step.x, 16)
		_kop_band(prev, dome_y + step.z, ring, dome_y + step.y, KOP_DOME)
		prev = ring
	_pyramid(prev, dome_y + 5.8, dome_y + 6.15, KOP_DOME)
	_collide(planet)
	_kop_terraces()


## Low parallel treads within the centre's lawn.
func _kop_terraces() -> void:
	for i in 5:
		var u := 94.0 + i * 5.25
		var ring := _rect(u, 87.9, 2.48, 10.0 - i * 0.52)
		var p := PackedVector3Array()
		for q in ring:
			p.append(Vector3(q.x, map.terrain_height(q.x, q.y) + 0.35, q.y))
		var a := p[1]
		var b := p[2]
		var inner_a := a.lerp(p[0], 0.14)
		var inner_b := b.lerp(p[3], 0.14)
		_kop_face(p[0], inner_a, inner_b, KOP_BEDS[3])
		_kop_face(p[0], inner_b, p[3], KOP_BEDS[3])
		_kop_face(inner_a, a, b, KOP_RIM.darkened(0.17))
		_kop_face(inner_a, b, inner_b, KOP_RIM.darkened(0.17))
		var out := _out(ring, ring[1], ring[2])
		_quad(a - Vector3.UP * 0.40, b - Vector3.UP * 0.40, b, a, Vector3(out.x, 0.0, out.y),
				KOP_DARK, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


func _kop_scaled(ring: PackedVector2Array, c: Vector2, scale: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for q in ring:
		result.append(c + (q - c) * scale)
	return result


## Join corresponding edges of two rings. The shell uses its own outward normals
## where the bevel opens out. Roof rings and the recessed wells face upward.
func _kop_band(r0: PackedVector2Array, y0: float, r1: PackedVector2Array, y1: float, col: Color, shell := false) -> void:
	for i in r0.size():
		var j := (i + 1) % r0.size()
		var a := Vector3(r0[i].x, y0, r0[i].y)
		var b := Vector3(r0[j].x, y0, r0[j].y)
		var c := Vector3(r1[j].x, y1, r1[j].y)
		var d := Vector3(r1[i].x, y1, r1[i].y)
		if shell:
			var nrm := (b - a).cross(d - a).normalized()
			var out := _out(r0, r0[i], r0[j])
			if Vector2(nrm.x, nrm.z).dot(out) < 0.0:
				nrm = -nrm
			var length := r0[i].distance_to(r0[j])
			_quad(a, b, c, d, nrm, col.darkened(0.1 * (i % 3)),
					Vector2(0, y0 - _g), Vector2(length, y0 - _g), Vector2(length, y1 - _g),
					Vector2(0, y1 - _g), y1 - _g)
		else:
			_kop_face(a, b, c, col)
			_kop_face(a, c, d, col)


func _kop_face(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var nrm := (b - a).cross(c - a)
	if nrm.length_squared() < 1e-8:
		return
	nrm = nrm.normalized()
	if nrm.y < 0.0:
		nrm = -nrm
	_tri(a, b, c, nrm, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


func _kop_hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


# --- Zamek Ostrogskich and the Chopin Institute (Tamka 41) -----------------------------------

## The Ostrogski Castle (Zamek Ostrogskich; a 17th-century palace complex above the Vistula
## escarpment, rebuilt after 1945) and, across its courtyard, the block of the Fryderyk Chopin
## Institute next door: a model instead of two mapped boxes. White plaster walls with grey stone
## quoins over a stone plinth, a cornice, orange tiled hipped roofs with dormers, pedimented middle
## bays with a statue, the red-brick bastion towards Tamka; the Institute a modern stone and glass
## block. Spec docs/landmarks/specs/ostrogski.md; rebuilt from F's photos 2026-11-09.
## Frames: the castle's origin is its outline's centre, u east-north-east, +v south-south-east
## (the long way); the museum's is its outline's centre, u west, +v north.
const OSTROG_O := Vector2(-70.3, -274.2)
const OSTROG_A := Vector2(0.9472, -0.3206)
const CHOPIN_O := Vector2(-112.86, -268.13)
const CHOPIN_A := Vector2(-0.9877, 0.1565)
const OSTROG_WALL := Color("#ece8dc")
const OSTROG_TRIM := Color("#f4f1ea")
const OSTROG_BASE := Color("#b9b4a8")
const OSTROG_ROOF := Color("#a8705a")
## F's photos (2026-11-09, Mac powisle/M01-M05, B13): grey stone quoins at the corners and the
## middle bays, the red-brick bastion under the castle on the Tamka side, and the Institute next
## door a modern block (a stone base and a blue-green glass tower), no turret.
const OSTROG_QUOIN := Color("#c4beb1")
const OSTROG_BRICK := Color("#a1503a")
const CHOPIN_GLASS := Color("#7fb3b0")
const CHOPIN_STONE := Color("#d8d4ca")
const CHOPIN_TOP := 26.0
const OSTROG_DARK := Color("#3a3f42")
const OSTROG_EAVE := 10.0


func _find_ostrogski() -> void:
	var castle := _landmark("Zamek Ostrogskich")
	var museum := _landmark("Narodowy Instytut Fryderyka Chopina")
	if castle.size() >= 3 and museum.size() >= 3:
		_add_site("ostrogski", [castle, museum])


func _build_ostrogski(site: Dictionary) -> void:
	var zone: Array = site["zone"]
	var castle: PackedVector2Array = zone[0]
	var museum: PackedVector2Array = zone[1]
	# --- the castle
	_o = OSTROG_O
	_a = OSTROG_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(castle)
	var g := _g
	var none := Color(0, 0, 0, 0)
	_body(castle, g, OSTROG_EAVE)
	_hip(0.0, 0.0, 8.2, 12.9, g + OSTROG_EAVE + 0.6, 6.0, OSTROG_ROOF)
	# cross gables on the middle bays, both faces
	for sgn: float in [-1.0, 1.0]:
		_gable(sgn * 7.95, 0.0, 0.0, 5.7, g + OSTROG_EAVE + 0.6, 4.6, OSTROG_WALL, OSTROG_ROOF, false)
		_mode = M_GLASS
		_wall(_w(sgn * 7.97, -1.4), _w(sgn * 7.97, 1.4), g + OSTROG_EAVE + 1.2, g + OSTROG_EAVE + 3.6, _a * sgn, OSTROG_DARK)
		_mode = M_STONE
	# dormers on the wings' long slopes
	for sgn: float in [-1.0, 1.0]:
		for v: float in [-9.5, -7.2, 7.2, 9.5]:
			_dormer(sgn, 5.6, v, g + OSTROG_EAVE + 0.6, 8.2, 12.9, 6.0)
	# grey stone quoins at the corners and at the middle bays' edges, a statue on each pediment
	for cu: float in [-8.0, 8.0]:
		for cv: float in [-12.7, -5.9, 5.9, 12.7]:
			_lbox(cu, cv, 0.35, 0.35, g - 1.0, g + OSTROG_EAVE, OSTROG_QUOIN, M_STONE, OSTROG_QUOIN)
		_lbox(cu * 1.02, 0.0, 0.35, 0.35, g + OSTROG_EAVE + 5.2, g + OSTROG_EAVE + 6.6, OSTROG_QUOIN, M_STONE, OSTROG_QUOIN)
	# the red-brick bastion under the castle where the ground drops to Tamka (the -v side)
	var low := _ground_under(_rect(0.0, -15.5, 12.0, 1.0))
	if g - low > 1.2:
		_lbox(0.0, -13.8, 13.0, 1.0, low - 0.5, g + 0.3, OSTROG_BRICK, M_STONE, OSTROG_TRIM)
		_lbox(0.0, -14.7, 13.0, 0.12, g + 0.3, g + 1.2, OSTROG_TRIM, M_STONE, OSTROG_TRIM)
		_collide(_rect(0.0, -13.8, 13.0, 1.0))
	# two chimneys on the ridge
	for v: float in [-3.2, 3.2]:
		_lbox(0.0, v, 0.55, 0.55, g + 15.0, g + 18.4, OSTROG_BASE.lightened(0.1), M_STONE, OSTROG_BASE)
	_collide(castle)
	# --- the Institute: a stone base, a blue-green glass tower over it, a flat roof
	_o = CHOPIN_O
	_a = CHOPIN_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(museum)
	g = _g
	_prism(museum, g - 1.0, g + 6.0, CHOPIN_STONE, CHOPIN_STONE.darkened(0.1), M_STONE, M_STONE)
	var tower := _largest(Geometry2D.offset_polygon(museum, -1.2, Geometry2D.JOIN_MITER))
	if tower.size() >= 3:
		_mode = M_GLASS
		_prism(tower, g + 6.0, g + CHOPIN_TOP, CHOPIN_GLASS, none, M_GLASS, M_STONE)
		_mode = M_STONE
		_parapet(tower, g + CHOPIN_TOP, 0.6, CHOPIN_STONE)
		_prism(tower, g + CHOPIN_TOP - 0.2, g + CHOPIN_TOP, CHOPIN_STONE, OSTROG_BASE, M_STONE, M_STONE)
	_collide(museum)


## The walls both blocks share: a stone plinth, the plastered storeys (M_MONUMENT draws the
## tall windows) and a cornice, round a mapped outline.
func _body(ring: PackedVector2Array, g: float, eave: float) -> void:
	_prism(ring, g - 1.0, g + 1.0, OSTROG_BASE, OSTROG_BASE, M_STONE, M_STONE)
	_prism(ring, g + 1.0, g + eave, OSTROG_WALL, Color(0, 0, 0, 0), M_MONUMENT)
	var cornice := _largest(Geometry2D.offset_polygon(ring, 0.35, Geometry2D.JOIN_MITER))
	_prism(cornice, g + eave, g + eave + 0.6, OSTROG_TRIM, OSTROG_ROOF.darkened(0.1), M_STONE, M_STONE)


## A dormer on a hipped roof's long slope (the slope on side `sgn` along u): a small box with a
## dark window and a gable roof. `y` is the eaves, `hu`/`hv` the roof's half sizes, `rise` its height.
func _dormer(sgn: float, u: float, v: float, y: float, hu: float, hv: float, rise: float) -> void:
	var short := minf(hu, hv) - 0.15
	var ry := y + rise * minf(hu - u, hv - absf(v)) / short
	var uf := u + 0.6
	_lbox(sgn * u, v, 0.6, 0.55, ry - 0.9, ry + 1.5, OSTROG_WALL, M_STONE, OSTROG_WALL)
	_mode = M_GLASS
	_wall(_w(sgn * (uf + 0.02), v - 0.3), _w(sgn * (uf + 0.02), v + 0.3), ry - 0.2, ry + 1.2, _a * sgn, OSTROG_DARK)
	_mode = M_STONE
	_gable(sgn * (uf + 0.05), sgn * (u - 0.6), v, 0.62, ry + 1.5, 0.8, OSTROG_WALL, OSTROG_ROOF)


# --- Związek Nauczycielstwa Polskiego (docs/landmarks/specs/znp.md) ----------------------------

const ZNP_ORIGIN := Vector2(483.4, -421.5)
const ZNP_AXIS := Vector2(0.778, 0.628)
const ZNP_WALL := Color("#c5bfb2")
const ZNP_BASE := Color("#746858")
const ZNP_FRAME := Color("#eeeae1")
const ZNP_GLASS := Color("#65727b")
const ZNP_ROOF := Color("#51545a")
const ZNP_HALL_ROOF := Color("#696e71")
const ZNP_TOWER := 29.6


func _znp_hall_plan() -> PackedVector2Array:
	return _lpoly([[9.1, -38.6], [8.2, -62.3], [34.0, -61.8], [34.5, -38.8]])


func _znp_river_plan() -> PackedVector2Array:
	return _lpoly([[0.4, -62.2], [0.9, -81.2], [33.8, -75.0], [34.0, -61.8]])


## The three adjoining plans share one GUGiK run. Qualify the named site in the global index
## and include both extensions in its replacement zone. The OSM vertex mean lands in the court.
func _find_znp() -> void:
	var office := _landmark("Związek Nauczycielstwa Polskiego")
	if office.size() < 3:
		return
	kit_front(ZNP_ORIGIN, ZNP_ORIGIN + ZNP_AXIS)
	_add_site("znp", [office, _znp_hall_plan(), _znp_river_plan(), _square(_centre(office), 0.25)])


func _build_znp(site: Dictionary) -> void:
	var office: PackedVector2Array = site["zone"][0]
	var hall: PackedVector2Array = site["zone"][1]
	var river: PackedVector2Array = site["zone"][2]
	_g = minf(_ground_under(office), _ground_under(river))
	_mode = M_STONE
	kit_front(ZNP_ORIGIN, ZNP_ORIGIN + ZNP_AXIS)
	var foot := _g - 1.0
	var wings: Array[PackedVector2Array] = [
		_lrect(Rect2(0, -11.2, 12.1, 11.2)), _lrect(Rect2(23.1, -11.2, 12.1, 11.0))]
	for wing in wings:
		_prism(wing, foot, _g + 16.0, ZNP_WALL, ZNP_ROOF)
	var links: Array[PackedVector2Array] = [
		_lrect(Rect2(0.2, -24.4, 5.9, 13.2)), _lrect(Rect2(29.1, -24.5, 5.8, 13.3))]
	for link in links:
		_prism(link, foot, _g + 14.2, ZNP_WALL, ZNP_ROOF)
	for u: float in [4.15, 30.95]:
		var head := _lpoly([[u - 2.0, -11.15], [u + 2.0, -11.15], [u + 2.0, -9.6],
			[u + 1.75, -8.6], [u + 1.05, -7.9], [u, -7.6], [u - 1.05, -7.9],
			[u - 1.75, -8.6], [u - 2.0, -9.6]])
		_prism(head, _g + 16.0, _g + 17.2, ZNP_WALL, ZNP_ROOF.lightened(0.12))
	var west := _lpoly([[0.25, -38.5], [9.7, -38.6], [9.7, -24.4], [0.25, -24.4]])
	var east := _lpoly([[26.7, -38.7], [34.5, -38.8], [34.9, -24.5], [26.7, -24.4]])
	_prism(west, foot, _g + 23.8, ZNP_WALL, ZNP_ROOF.lightened(0.08))
	_prism(east, foot, _g + 23.8, ZNP_WALL, ZNP_ROOF.lightened(0.08))
	var tower := _lpoly([[9.7, -38.6], [26.7, -38.7], [26.7, -24.4], [20.6, -24.4],
		[20.6, -23.7], [14.6, -23.7], [14.6, -24.4], [9.7, -24.4]])
	_prism(tower, foot, _g + ZNP_TOWER, ZNP_WALL, ZNP_ROOF)
	var zinc := Color("#8d9090")
	_lbox(18.5, -33.0, 4.15, 3.05, _g + ZNP_TOWER, _g + 32.7, ZNP_WALL, M_STONE, zinc)
	_lbox(15.9, -28.8, 1.9, 1.15, _g + ZNP_TOWER, _g + 31.3, ZNP_WALL, M_STONE, zinc)
	_lbox(24.7, -35.4, 0.55, 0.55, _g + ZNP_TOWER, _g + 30.6, zinc)
	# The hall roof spans the west two thirds. The lower side runs toward the garden next door.
	var tall_hall := _lpoly([[9.1, -38.6], [8.2, -62.3], [26.0, -62.0], [26.4, -38.7]])
	_prism(hall, foot, _g + 8.0, ZNP_WALL, ZNP_HALL_ROOF.darkened(0.08))
	_prism(tall_hall, _g + 8.0, _g + 16.8, ZNP_WALL, Color.TRANSPARENT)
	var hall_ridge := _lpoly([[17.4, -43.0], [17.0, -57.9], [17.55, -57.9], [17.95, -43.0]])
	_frustum(tall_hall, _g + 16.8, hall_ridge, _g + 17.8, ZNP_HALL_ROOF, ZNP_HALL_ROOF)
	# The wider upper deck meets the hall across its back. The narrower ends expose
	# the middle roof on the river side of the two end blocks.
	var river_body := _lpoly([[0.4, -62.2], [0.9, -81.2], [7.5, -79.95], [9.8, -77.7],
		[25.4, -74.7], [27.8, -76.1], [33.8, -75.0], [34.0, -61.8]])
	var river_stage := _lpoly([[1.35, -62.6], [1.55, -71.9], [6.3, -70.9], [6.7, -77.0],
		[27.7, -73.1], [28.4, -68.1], [33.0, -66.9], [33.0, -62.1]])
	_prism(river, foot, _g + 11.0, ZNP_WALL, ZNP_HALL_ROOF.lightened(0.12))
	_prism(river_body, _g + 11.0, _g + 18.4, ZNP_WALL, ZNP_HALL_ROOF)
	_prism(river_stage, _g + 18.4, _g + 25.7, ZNP_WALL, ZNP_HALL_ROOF.lightened(0.10))
	_lbox(13.5, -67.5, 3.1, 1.45, _g + 25.7, _g + 27.0, zinc)
	for ring: PackedVector2Array in [_simplify(office, 0.28), hall, river]:
		_collide(ring)
	for i in wings.size():
		var inner := 1 if i == 0 else 3
		_znp_residential_front(wings[i], 2, [1, 1, 1], 16.0, true)
		_znp_residential_front(wings[i], inner, [1, 0.85, 1], 16.0)
		_znp_residential_front(links[i], inner, [1, 0.8, 1, 1], 14.2)
		var exposed := 3 if i == 0 else 1
		var a := links[i][exposed]
		var b := links[i][(exposed + 1) % links[i].size()]
		var width := kit_front_out(a, b, _out(links[i], a, b))
		kit_night("flats_warm", 14.2)
		kit_flat(4.0)
		kit_casements(kit_rhythm(0.82, width - 0.82, [-1.3, 1, 1, -1.3]),
			[_g + 4.2, _g + 7.45, _g + 10.7], 1.72, 0.57, ZNP_FRAME, ZNP_GLASS,
			Bars.MULLION, false)
	_znp_office_front(west, 2, [1.0, 0.9], 23.8)
	_znp_office_front(east, 2, [1.0, 0.9], 23.8)
	_znp_office_front(west, 3, [0.9, 1, 1, -0.55], 23.8)
	_znp_office_front(east, 1, [-0.55, 1, 1, 0.9], 23.8)
	_znp_office_front(tower, 2, [1], ZNP_TOWER)
	_znp_office_front(tower, 6, [1], ZNP_TOWER)
	_znp_office_front(tower, 0, [1, 1, 1, 1, 1, 1, 1], ZNP_TOWER, true)
	_znp_stair_front(tower)
	_znp_assembly_front(tall_hall, 0, 8.25, 16.8, 6)
	_znp_assembly_front(tall_hall, 2, 8.25, 16.8, 6)
	_znp_assembly_front(hall, 2, 0.20, 8.0, 6)
	_znp_riverfront(river, river_body, river_stage)


func _znp_residential_front(ring: PackedVector2Array, edge: int, rhythm: Array, top: float,
		street := false) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("flats_warm", top)
	kit_flat(4.0)
	var bays := kit_rhythm(0.65, width - 0.65, rhythm)
	var rows := [_g + 2.2, _g + 5.35, _g + 8.5, _g + 11.65]
	if street:
		rows = [_g + 3.55, _g + 6.75, _g + 9.95, _g + 13.15]
	if street:
		kit_casements(bays, rows, 1.67, 0.69, ZNP_FRAME, ZNP_GLASS, Bars.TEE, true)
		kit_lesenes(0.04, width - 0.04, _g - 0.04, _g + 2.75, 1, ZNP_BASE, width - 0.08)
		kit_face(0.04)
		kit_casements(bays, [_g + 0.82], 0.97, 0.53, ZNP_FRAME, ZNP_GLASS, Bars.MULLION, false)
		kit_face(0.0)
		kit_shade(0.04, width - 0.04, _g + 3.13, 0.24, ZNP_WALL)
	else:
		kit_panes(bays, rows, 1.38, 1.67, ZNP_GLASS)
	kit_shade(0.05, width - 0.05, _g + top - 0.05, 0.19, ZNP_WALL)


func _znp_office_front(ring: PackedVector2Array, edge: int, rhythm: Array, top: float,
		rear := false) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", top)
	var bays := kit_rhythm(0.48, width - 0.48, rhythm)
	var rows: Array = []
	for sill: float in [2.05, 5.65, 9.25, 12.85, 16.45, 20.05, 23.65, 27.0]:
		if sill + 1.95 < top and (not rear or sill > 17.8):
			rows.append(_g + sill)
	if rear:
		kit_panes(bays, rows, 1.24, 1.82, ZNP_GLASS)
	else:
		kit_casements(bays, rows, 1.9, 0.72 if rhythm.size() > 1 else 0.79,
			ZNP_FRAME, ZNP_GLASS, Bars.MULLION if edge == 2 or edge == 6 else Bars.NONE, false)
	kit_shade(0.05, width - 0.05, _g + top - 0.05, 0.24, ZNP_WALL)


func _znp_stair_front(tower: PackedVector2Array) -> void:
	var a := tower[4]
	var b := tower[5]
	var width := kit_front_out(a, b, _out(tower, a, b))
	kit_night("office_rows", ZNP_TOWER)
	var centre := width * 0.5
	kit_lesenes(0.28, width - 0.28, _g + 4.12, _g + 28.5, 1, ZNP_BASE,
		2.8)
	kit_face(0.04)
	for u: float in kit_rhythm(centre - 1.17, centre + 1.17, [1, 1, 1]):
		kit_stair_strip(u, _g + 4.2, _g + 28.4, 0.29, ZNP_FRAME, Color("#8a8074"), 1.65)
		kit_crown_band(_g + 4.28, _g + 5.73, Color("#c3b196"), u - 0.29, u + 0.29)
	kit_face(0.0)
	kit_lobby(centre - 1.43, centre + 1.43, 2.95, Color("#c19b68"))
	kit_canopy(centre, _g + 3.47, 2.03, 1.23, ZNP_BASE, ZNP_WALL)


func _znp_assembly_front(ring: PackedVector2Array, edge: int, low: float, top: float, bays: int) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("public_dark", top)
	var centres := _spread(0.8, width - 0.8, bays)
	kit_panes(centres, [_g + low + 0.8, _g + low + 4.25], 1.64, 2.15, ZNP_GLASS, 0.05, false)
	kit_shade(0.05, width - 0.05, _g + top - 0.05, 0.20, ZNP_WALL)


func _znp_riverfront(river: PackedVector2Array, body: PackedVector2Array, stage: PackedVector2Array) -> void:
	var width := kit_front_out(river[1], river[2], _out(river, river[1], river[2]))
	kit_night("public_dark", 11.0)
	var rhythm := [1, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1]
	var bays := kit_rhythm(0.65, width - 0.65, rhythm)
	kit_face(0.055)
	kit_lesenes(0.16, width - 0.16, _g - 0.04, _g + 3.75, 1, ZNP_BASE, width - 0.32)
	kit_face(0.09)
	for i in bays.size():
		var u := bays[i]
		if i == 5:
			continue
		if i in [2, 8]:
			kit_casement(u, _g + 0.73, 2.32, 0.93, ZNP_FRAME, ZNP_GLASS, Bars.MULLION, false)
		else:
			kit_lesenes(u - 1.0, u + 1.0, _g + 0.66, _g + 3.12, 1, ZNP_FRAME, 2.0)
			kit_panes([u - 0.46, u + 0.46], [_g + 0.73], 0.84, 2.32, ZNP_GLASS, 0.06, false)
	var door := bays[5]
	kit_lobby(door - 1.32, door + 1.32, 3.22, Color("#d1b68c"))
	kit_face(0.0)
	kit_canopy(door, _g + 3.93, 1.66, 0.80, ZNP_BASE, ZNP_WALL)
	kit_casements(bays, [_g + 4.65, _g + 8.0], 2.40, 0.86, ZNP_FRAME, ZNP_GLASS,
		Bars.MULLION, false)
	for i in range(1, bays.size()):
		var pier := (bays[i - 1] + bays[i]) * 0.5
		kit_lesenes(pier - 0.20, pier + 0.20, _g + 4.2, _g + 10.65, 1,
			ZNP_WALL.lerp(ZNP_BASE, 0.30), 0.40)
	for i in range(1, body.size() - 2):
		var a := body[i]
		var b := body[i + 1]
		var span := kit_front_out(a, b, _out(body, a, b))
		if span < 4.0:
			continue
		kit_night("public_dark", 18.4)
		var upper := kit_rhythm(0.48, span - 0.48, [1, 1, 1, 1, 1] if i == 3 else [1, 1])
		kit_casements(upper, [_g + 11.75, _g + 15.15], 2.2, 0.8, ZNP_FRAME, ZNP_GLASS,
			Bars.MULLION, false)
		kit_shade(0.05, span - 0.05, _g + 18.32, 0.17, ZNP_WALL)
	var crown := kit_front_out(stage[3], stage[4], _out(stage, stage[3], stage[4]))
	kit_night("public_dark", 25.7)
	kit_casements(kit_rhythm(0.5, crown - 0.5, [1, 1, 1, 1.2, 1.2, 1, 1]),
		[_g + 19.5, _g + 23.05], 1.8, 0.87, ZNP_FRAME, ZNP_GLASS, Bars.MULLION, false)


# --- Carpathia Office House (docs/landmarks/specs/carpathia.md) ------------------------------

const CARPATHIA_ORIGIN := Vector2(32.0, -441.6)
const CARPATHIA_AXIS := Vector2(0.899, -0.438)
const CARPATHIA_WALL := Color("#d2cbbd")
const CARPATHIA_BASE := Color("#505d57")
const CARPATHIA_FRAME := Color("#292f34")
const CARPATHIA_GLASS := Color("#60778a")
const CARPATHIA_LEDGE := Color("#555a63")
const CARPATHIA_WEST_ROOF := Color("#666b72")
const CARPATHIA_EAST_ROOF := Color("#797f85")
const CARPATHIA_SHOULDER := 18.5
const CARPATHIA_WEST_TOP := 23.0
const CARPATHIA_EAST_TOP := 22.2


func _find_carpathia() -> void:
	var outline := _landmark("Carpathia Office House")
	if outline.size() >= 3:
		_add_site("carpathia", [outline])
		sites[-1]["replaces_photo_front"] = "b6124"


func _build_carpathia(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(CARPATHIA_ORIGIN, CARPATHIA_ORIGIN + CARPATHIA_AXIS)
	var main := _lpoly([[0.28, 2.45], [6.8, 2.4],
		[6.8, 0.0], [48.6, -0.08], [48.65, 24.0], [39.6, 24.0],
		[39.6, 16.0], [0.5, 15.8]])
	_prism(main, _g - 0.9, _g + CARPATHIA_SHOULDER, CARPATHIA_WALL, CARPATHIA_LEDGE)
	var west := _lpoly([[0.24, 2.75], [27.6, 2.35], [27.6, 15.95], [0.5, 15.8]])
	var east := _lpoly([[27.6, 2.35], [46.6, 2.28], [46.65, 24.0], [39.6, 24.0],
		[39.6, 16.0], [27.6, 15.95]])
	_prism(west, _g + CARPATHIA_SHOULDER, _g + CARPATHIA_WEST_TOP, CARPATHIA_WALL, CARPATHIA_WEST_ROOF)
	_prism(east, _g + CARPATHIA_SHOULDER, _g + CARPATHIA_EAST_TOP, CARPATHIA_WALL, CARPATHIA_EAST_ROOF)
	var garden := _lpoly([[1.0, 15.8], [39.6, 16.0], [39.6, 19.1], [1.0, 19.3]])
	_prism(garden, _g - 0.8, _g + 0.9, CARPATHIA_WALL, Color("#797568"))
	# The rooftop equipment is grouped into broad silver ductwork and two pale fan housings.
	var metal := Color("#9fa9ae")
	var west_y := _g + CARPATHIA_WEST_TOP
	_lbox(9.15, 5.2, 7.55, 0.9, west_y, west_y + 0.56, metal)
	_lbox(20.5, 6.0, 5.85, 1.3, west_y, west_y + 0.66, metal)
	_lbox(6.6, 10.15, 4.5, 1.45, west_y, west_y + 0.55, metal)
	_lbox(22.2, 12.2, 3.9, 1.5, west_y, west_y + 0.78, metal)
	for u: float in [11.9, 16.1]:
		_lbox(u, 12.7, 0.95, 1.65, west_y, west_y + 1.0, Color("#bcbcb4"),
			M_STONE, Color("#c9c8be"))
	var east_y := _g + CARPATHIA_EAST_TOP
	for bed: Rect2 in [Rect2(29.7, 4.1, 7.6, 2.7), Rect2(29.5, 12.0, 7.25, 2.4),
			Rect2(40.0, 11.6, 5.3, 2.8)]:
		_prism(_lrect(bed), east_y, east_y + 0.09, Color("#8c806d"), Color("#8c806d"))
	_lbox(33.9, 9.45, 0.55, 1.0, east_y, east_y + 0.55, metal)
	_collide(main)
	_carpathia_street(main, 2, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9, 0.85], true)
	_carpathia_street(main, 3, [0.82, 1, 1, 1, 1, 1, 1.08], false)
	_carpathia_attic(west, 0, [0.92, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.88], CARPATHIA_WEST_TOP)
	_carpathia_attic(east, 0, [1, 1, 1, 1, 1, 1, 1, 0.90], CARPATHIA_EAST_TOP)
	_carpathia_attic(east, 1, [0.86, 1, 1, 1, 1, 1, 1], CARPATHIA_EAST_TOP)
	_carpathia_garden(main, west, east)


## Each stone opening carries paired glass. Leave the corner bays open for the two-storey lobby.
func _carpathia_street(ring: PackedVector2Array, edge: int, rhythm: Array, north: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", CARPATHIA_SHOULDER)
	var inset := 0.34
	var bays := kit_rhythm(inset, width - inset, rhythm)
	var unit := 2.0 * (bays[0] - inset) / float(rhythm[0])
	var base_top := 7.42 if north else 3.77
	kit_lesenes(0.035, width - 0.035, _g - 0.05, _g + base_top, 1, CARPATHIA_BASE, width - 0.07)
	kit_face(0.04)
	for i in bays.size():
		var half := unit * float(rhythm[i]) * 0.5
		var u := bays[i]
		var lobby := i < 2 if north else i >= bays.size() - 2
		if lobby:
			kit_lobby(u - half + 0.09, u + half - 0.09, 7.17, Color("#d1a46d"))
		else:
			kit_shopfront(u, _g + 0.16, _g + 2.89, half - 0.23, CARPATHIA_FRAME,
				CARPATHIA_GLASS, CARPATHIA_BASE)
			if north:
				kit_ribbon(u - half + 0.24, u + half - 0.24, _g + 4.66, 2.56,
					half - 0.24, CARPATHIA_FRAME, CARPATHIA_GLASS)
	kit_face(0.0)
	for i in bays.size():
		var u := bays[i]
		var half := unit * float(rhythm[i]) * 0.5
		kit_curtain(u - half + 0.21, u + half - 0.21, _g + 7.47, _g + 18.18,
			half - 0.21, 3.57, CARPATHIA_GLASS, CARPATHIA_WALL, CARPATHIA_FRAME)
		if not north and i < bays.size() - 2:
			kit_ribbon(u - half + 0.21, u + half - 0.21, _g + 4.64, 2.70,
				half - 0.21, CARPATHIA_FRAME, CARPATHIA_GLASS)
	kit_face(0.17)
	for i in ([0, 1] if north else [bays.size() - 2, bays.size() - 1]):
		var half := unit * float(rhythm[i]) * 0.5
		kit_lesenes(bays[i] - half * 0.55, bays[i] + half * 0.55,
			_g + 0.14, _g + 7.14, 2, CARPATHIA_FRAME, 0.09)
	kit_face(0.0)
	kit_shade(0.03, width - 0.03, _g + 18.43, 0.23, CARPATHIA_WALL)


func _carpathia_attic(ring: PackedVector2Array, edge: int, rhythm: Array, top: float) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", top)
	var bays := kit_rhythm(0.15, width - 0.15, rhythm)
	var unit := 2.0 * (bays[0] - 0.15) / float(rhythm[0])
	for i in bays.size():
		var half := unit * float(rhythm[i]) * 0.5 - 0.12
		kit_curtain(bays[i] - half, bays[i] + half, _g + 18.52, _g + top - 0.24,
			half * 2.0, top - CARPATHIA_SHOULDER, CARPATHIA_GLASS, CARPATHIA_FRAME,
			CARPATHIA_FRAME)


func _carpathia_garden(main: PackedVector2Array, west: PackedVector2Array, east: PackedVector2Array) -> void:
	var width := kit_front_out(main[6], main[7], _out(main, main[6], main[7]))
	kit_night("office_rows", CARPATHIA_SHOULDER)
	var bays := _spread(1.62, width - 1.62, 12)
	for u: float in bays:
		kit_panes([u - 0.55, u + 0.55], [_g + 2.0, _g + 5.3, _g + 8.8, _g + 12.3,
			_g + 15.8], 1.0, 2.23, CARPATHIA_GLASS)
	kit_front_out(main[5], main[6], _out(main, main[5], main[6]))
	kit_night("office_rows", CARPATHIA_SHOULDER)
	kit_panes([1.64, 3.29, 4.98, 6.61], [_g + 2.0, _g + 5.3, _g + 8.8, _g + 12.3,
		_g + 15.8], 1.30, 2.23, CARPATHIA_GLASS)
	for roof: Array in [[west, 2, 8], [east, 4, 4], [east, 3, 4]]:
		var ring: PackedVector2Array = roof[0]
		var a: Vector2 = ring[roof[1]]
		var b: Vector2 = ring[roof[1] + 1]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows")
		kit_panes(_spread(0.30, span - 0.30, roof[2]), [_g + 19.4], 1.18, 2.39, CARPATHIA_GLASS)


# --- Foksal 6 and Okólnik 9 (docs/landmarks/specs/{przezdziecki,bibl_krasinskich}.md) ---

const PRZEZDZIECKI_WALL := Color("#e4e1d9")
const PRZEZDZIECKI_ACCENT := Color("#9d9384")
const PRZEZDZIECKI_FRAME := Color("#4f4b45")
const PRZEZDZIECKI_GLASS := Color("#67747c")
const PRZEZDZIECKI_DECK := Color("#7e8790")
const PRZEZDZIECKI_COPPER := Color("#92a58a")
const PRZEZDZIECKI_ORIGIN := Vector2(-70.3, -55.1)
const PRZEZDZIECKI_AXIS := Vector2(0.936, -0.352)
const BIBL_KRASINSKICH_WALL := Color("#d9d4c8")
const BIBL_KRASINSKICH_ACCENT := Color("#93897b")
const BIBL_KRASINSKICH_FRAME := Color("#514b43")
const BIBL_KRASINSKICH_GLASS := Color("#687278")
const BIBL_KRASINSKICH_ZINC := Color("#727f7f")
const BIBL_KRASINSKICH_TILE := Color("#66636b")


func _find_foksal_palace_and_library() -> void:
	var palace := _landmark("Pałac Przezdzieckich")
	if palace.size() >= 3:
		# The LoD2 run's box centre falls in the open court. Claim that centre
		# without crossing west into Foksal 8 or its low yard wing.
		var run := _pts([-61.81, -81.38, -59.81, -81.38, -59.81, -79.38, -61.81, -79.38])
		_add_site("przezdziecki", [palace, run])
	var library := _landmark("Gmach Biblioteki Ordynacji Krasińskich")
	if library.size() >= 3:
		# The contiguous residential wings at Okólnik 9 and 9A have their own LoD2 runs.
		_add_site("bibl_krasinskich", [library])


func _build_przezdziecki(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.65))
	kit_front(PRZEZDZIECKI_ORIGIN, PRZEZDZIECKI_ORIGIN + PRZEZDZIECKI_AXIS)
	_g = _ground_under(ring)
	_mode = M_STONE
	var terrace := _g + 12.2
	var crown_eaves := _g + 16.4
	var street := _b
	var east := _a
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(street) > 0.9:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, terrace, out, PRZEZDZIECKI_WALL)
		_flood = false
	_cap(ring, terrace, PRZEZDZIECKI_DECK)
	var crown := _rect(12.6, -9.9, 8.5, 6.95)
	_prism(crown, terrace, crown_eaves, PRZEZDZIECKI_WALL, Color.TRANSPARENT)
	_hip(12.6, -9.9, 8.5, 6.95, crown_eaves, 1.1, PRZEZDZIECKI_COPPER)
	for at: Vector2 in [Vector2(6.9, -6.2), Vector2(12.4, -8.55), Vector2(17.0, -13.0), Vector2(18.65, -6.4)]:
		kit_chimney(at.x, at.y, crown_eaves + 0.18, 0.67, PRZEZDZIECKI_DECK.darkened(0.18), 0.61)
	_prism(_circle(_w(24.45, -18.55), 0.67, 8), terrace, terrace + 0.23,
			PRZEZDZIECKI_DECK.darkened(0.18), PRZEZDZIECKI_DECK.lightened(0.12))
	kit_ledge_ring(ring, terrace - 0.32, 0.29, PRZEZDZIECKI_WALL, 0.29)
	kit_ledge_ring(crown, crown_eaves - 0.23, 0.22, PRZEZDZIECKI_WALL, 0.24)
	_collide(ring)

	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		kit_night("public_dark")
		if out.dot(east) > 0.9 and w > 25.0:
			var bays := kit_rhythm(0.8, w - 1.4, [1, 1, 1, -0.8, 1, 1, 1])
			kit_casements(bays, [_g + 1.9, _g + 6.75], 3.07, 0.72, PRZEZDZIECKI_FRAME, PRZEZDZIECKI_GLASS,
					Bars.CROSS, true, PRZEZDZIECKI_ACCENT)
			kit_ledge(0.12, w - 0.12, _g + 5.8, 0.22, PRZEZDZIECKI_ACCENT, 0.22)
			kit_shade(0.05, w - 0.05, terrace - 0.35, 0.26, PRZEZDZIECKI_WALL)
		elif w > 14.0 and (out.dot(street) < -0.9 or out.dot(east) < -0.9 and (a - PRZEZDZIECKI_ORIGIN).dot(east) > 15.0):
			# The five cross-wing bays and four long-wing bays seen from the service court.
			var bays := _spread(0.9, w - 1.2, 5 if out.dot(street) < -0.9 else 4)
			kit_panes(bays, [_g + 1.8, _g + 6.65], 1.42, 3.02, PRZEZDZIECKI_GLASS, 0.05, false)
			kit_ledge(0.18, w - 0.18, _g + 5.62, 0.22, PRZEZDZIECKI_ACCENT, 0.13)
			kit_shade(0.1, w - 0.1, terrace - 0.35, 0.25, PRZEZDZIECKI_WALL)
	for i in crown.size():
		var a := crown[i]
		var b := crown[(i + 1) % crown.size()]
		var out := _out(crown, a, b)
		var w := kit_front_out(a, b, out)
		kit_night("public_dark")
		var rhythm := [1, 1, 1.1, 1, 1] if w > 15.0 else [1, -0.55, 1]
		var bays := kit_rhythm(0.8, w - 0.8, rhythm)
		kit_casements(bays, [_g + 13.08], 2.49, 0.69, PRZEZDZIECKI_FRAME, PRZEZDZIECKI_GLASS,
				Bars.CROSS, true, PRZEZDZIECKI_ACCENT)
		kit_shade(0.11, w - 0.11, crown_eaves - 0.26, 0.17, PRZEZDZIECKI_WALL)
	_przezdziecki_foksal()


## Five covered bays under the two terrace rails, with a narrow service pair to the west.
func _przezdziecki_foksal() -> void:
	kit_front(PRZEZDZIECKI_ORIGIN, PRZEZDZIECKI_ORIGIN + PRZEZDZIECKI_AXIS)
	kit_face(0.22)
	kit_night("public_dark")
	kit_flood(FLOOD_CREAM)
	var g := _g
	var accent := PRZEZDZIECKI_ACCENT
	var cols := kit_rhythm(5.65, 26.55, [1, 1, 1.2, 1, 1])
	var flank := kit_rhythm(0.65, 5.05, [0.82, 0.82])
	kit_casements(flank, [g + 1.64, g + 7.0], 2.6, 0.64, PRZEZDZIECKI_FRAME, PRZEZDZIECKI_GLASS)
	kit_ledge(0.25, 27.15, g - 0.24, 0.83, accent, 0.25)
	for k in cols.size():
		var u := cols[k]
		if k != 2:
			kit_tenement_window(u, g + 1.38, 2.91, 0.93, PRZEZDZIECKI_FRAME,
					accent, Head.ARCH, PRZEZDZIECKI_GLASS, Bars.CROSS)
		kit_tenement_window(u, g + 6.77, 3.45, 0.90, PRZEZDZIECKI_FRAME,
				accent, Head.HOOD, PRZEZDZIECKI_GLASS, Bars.CROSS)
	var entry := cols[2]
	kit_gateway(entry, g + 0.92, 3.99, 0.97, accent, false)
	kit_face(0.23)
	kit_lobby(entry - 0.63, entry + 0.63, 3.78, Color("#aa8c69"))
	kit_ledge(entry - 0.68, entry + 0.68, g + 0.62, 0.40, accent, 0.25)
	var columns := PRZEZDZIECKI_WALL.lerp(accent, 0.37)
	kit_colonnade(5.62, 26.58, 6, 1.36, g + 0.47, g + 5.62, columns, 0.29)
	kit_colonnade(5.62, 26.58, 6, 1.36, g + 5.80, g + 11.72, columns, 0.27)
	kit_balcony_run(5.05, 27.09, g + 5.80, Rail.SCREEN, accent, PRZEZDZIECKI_WALL, 1.64)
	kit_balcony_run(5.05, 27.09, g + 11.90, Rail.SOLID, accent, PRZEZDZIECKI_WALL, 1.64, PRZEZDZIECKI_WALL)
	kit_ledge(5.02, 27.12, g + 11.40, 0.30, PRZEZDZIECKI_WALL, 1.53)
	kit_face(0.32)
	kit_shade(5.12, 27.02, g + 5.62, 0.24, PRZEZDZIECKI_WALL)
	_flood = false
	for k in 4:
		var step := float(k)
		_kbox(entry - 2.46 + step * 0.12, entry + 2.46 - step * 0.12, 0.37, 2.95 - step * 0.52,
				g - 0.18, g + 0.24 + step * 0.23, accent)


func _build_bibl_krasinskich(site: Dictionary) -> void:
	kit_front(Vector2(-149.7, -157.9), Vector2(-149.7, -157.9) + Vector2(0.388, 0.922))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	# Preserve the mapped westward projection and cut back the four column footprints.
	var footprint := _lpoly([[-1.1, 2.55], [29.1, 2.55], [28.85, 19.8], [28.2, 20.4],
			[25.1, 20.4], [24.65, 19.4], [23.1, 19.4], [23.1, 30.0], [8.0, 29.8],
			[7.8, 19.8], [4.65, 18.35], [4.1, 16.27], [2.06, 14.97],
			[2.02, 10.94], [-1.07, 11.05]])
	var hall := _lpoly([[-1.1, 2.55], [29.1, 2.55], [28.85, 19.8], [28.2, 20.4],
			[25.1, 20.4], [24.65, 19.4], [23.1, 19.4], [7.8, 19.8],
			[4.65, 18.35], [4.1, 16.27], [2.06, 14.97], [2.02, 10.94], [-1.07, 11.05]])
	var stack_eaves := _g + 13.9
	var shoulder := _g + 15.5
	var attic_eaves := _g + 17.2
	for i in footprint.size():
		var a := footprint[i]
		var b := footprint[(i + 1) % footprint.size()]
		if i == 0:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, stack_eaves, _out(footprint, a, b), BIBL_KRASINSKICH_WALL)
		_flood = false
	_prism(hall, stack_eaves, shoulder, BIBL_KRASINSKICH_WALL, BIBL_KRASINSKICH_ZINC)
	_cap(_lpoly([[7.8, 19.8], [23.1, 19.4], [23.1, 30.0], [8.0, 29.8]]),
			stack_eaves, BIBL_KRASINSKICH_ZINC)
	_frustum(_rect(15.5, 24.75, 6.55, 4.25), stack_eaves, _rect(15.5, 24.75, 0.15, 2.9),
			_g + 17.8, BIBL_KRASINSKICH_TILE, BIBL_KRASINSKICH_TILE)

	# The green apron is the street-facing slope below the dark hip. Keep the ends low.
	var lower_roof := _lpoly([[1.6, 2.38], [26.0, 2.38], [23.1, 19.4], [7.8, 19.8]])
	var break_in_pitch := _lpoly([[4.95, 6.6], [24.6, 6.6], [23.0, 17.7], [7.1, 16.9]])
	var pitch_y := _g + 18.8
	_prism(lower_roof, shoulder, attic_eaves, BIBL_KRASINSKICH_WALL, Color.TRANSPARENT)
	for i in lower_roof.size():
		var j := (i + 1) % lower_roof.size()
		var a := Vector3(lower_roof[i].x, attic_eaves, lower_roof[i].y)
		var b := Vector3(lower_roof[j].x, attic_eaves, lower_roof[j].y)
		var c := Vector3(break_in_pitch[j].x, pitch_y, break_in_pitch[j].y)
		var d := Vector3(break_in_pitch[i].x, pitch_y, break_in_pitch[i].y)
		var colour := BIBL_KRASINSKICH_ZINC if i == 0 else BIBL_KRASINSKICH_TILE
		var normal := (d - a).cross(b - a).normalized()
		var uv := Vector2(-1.0, -1.0)
		_tri(a, b, d, normal, colour, uv, uv, uv, -1.0)
		_tri(b, c, d, (d - b).cross(c - b).normalized(), colour, uv, uv, uv, -1.0)
	# The short north hip and the higher south hip meet at a valley behind the apron.
	var valley_front := break_in_pitch[0].lerp(break_in_pitch[1], 0.35)
	var valley_back := break_in_pitch[3].lerp(break_in_pitch[2], 0.36)
	var north_hip := PackedVector2Array([break_in_pitch[0], valley_front, valley_back, break_in_pitch[3]])
	var south_hip := PackedVector2Array([valley_front, break_in_pitch[1], break_in_pitch[2], valley_back])
	_frustum(north_hip, pitch_y, _rect(9.4, 11.5, 0.65, 0.15), _g + 20.45,
			BIBL_KRASINSKICH_TILE.darkened(0.08), BIBL_KRASINSKICH_TILE)
	_frustum(south_hip, pitch_y, _rect(17.1, 11.8, 1.9, 0.15), _g + 21.8,
			BIBL_KRASINSKICH_TILE, BIBL_KRASINSKICH_TILE)
	kit_chimney(10.95, 13.31, _g + 18.8, 1.22, BIBL_KRASINSKICH_ZINC, 0.85)
	kit_chimney(19.7, 15.05, _g + 19.1, 1.27, BIBL_KRASINSKICH_ACCENT, 0.90)
	_collide(footprint)

	for i in range(1, footprint.size()):
		var a := footprint[i]
		var b := footprint[(i + 1) % footprint.size()]
		var w := kit_front_out(a, b, _out(footprint, a, b))
		if w < 5.0:
			continue
		var bays := _spread(0.85, w - 0.85, maxi(1, roundi(w / 3.8)))
		kit_panes(bays, [_g + 2.0, _g + 5.65, _g + 9.25], 1.05, 1.89, BIBL_KRASINSKICH_GLASS, 0.05, false)
		# Three exposed edges wrap the lower stack wing, starting at its join with the hall.
		var shade_top := stack_eaves - 0.16 if i in [6, 7, 8] else shoulder - 0.23
		kit_shade(0.2, w - 0.2, shade_top, 0.20, BIBL_KRASINSKICH_WALL)
	_bibl_krasinskich_okolnik(footprint[0], footprint[1], _out(footprint, footprint[0], footprint[1]))


## Three tall library windows, two side panels and the two narrow passage bays on Okólnik.
func _bibl_krasinskich_okolnik(a: Vector2, b: Vector2, out: Vector2) -> void:
	var w := kit_front_out(a, b, out)
	kit_night("public_dark")
	kit_flood(FLOOD_CREAM)
	var g := _g
	var wall := BIBL_KRASINSKICH_WALL
	var accent := BIBL_KRASINSKICH_ACCENT
	var frame := BIBL_KRASINSKICH_FRAME
	var glass := BIBL_KRASINSKICH_GLASS
	var axes := kit_rhythm(0.20, w - 0.20, [0.65, 0.95, 1.5, 1.5, 1.5, 0.95, 0.65])
	var column_start := (axes[1] + axes[2]) * 0.5
	var column_end := (axes[4] + axes[5]) * 0.5
	kit_colonnade(column_start, column_end, 4, 0.83, g + 0.73, g + 13.76, accent, 0.52)
	kit_ledge(column_start - 0.84, column_end + 0.84, g + 13.58, 0.40, wall, 1.36)
	kit_cornice(0.60, w - 0.60, g + 14.4, wall, 0.42, 0.55)
	kit_shade(0.17, w - 0.17, g + 13.94, 0.20, wall)
	kit_ledge(0.12, w - 0.12, g - 0.31, 1.04, accent.darkened(0.11), 0.18)
	kit_ledge(0.14, w - 0.14, g + 1.02, 0.14, wall, 0.15)
	for k: int in [2, 3, 4]:
		var u := axes[k]
		kit_curtain(u - 1.56, u + 1.56, g + 5.26, g + 12.72, 1.04, 7.46, glass, wall, accent)
		kit_ledge(u - 1.61, u + 1.61, g + 5.14, 0.17, accent, 0.21)
		_kquad(u - 1.60, u + 1.60, g + 7.28, g + 7.43, 0.14, accent)
		kit_face(0.075)
		kit_lesenes(u - 1.36, u + 1.36, g + 5.70, g + 6.78, 3, accent.lightened(0.08), 0.72)
		kit_face(0.0)
		if k != 3:
			kit_casement(u, g + 1.61, 2.54, 1.42, frame, glass, Bars.GRID, true, accent)
			kit_lesenes(u - 1.35, u + 1.35, g + 4.52, g + 4.97, 3, accent, 0.77)
	for k: int in [1, 5]:
		kit_tenement_window(axes[k], g + 1.51, 2.42, 0.63, frame, accent, Head.LINTEL, glass, Bars.CROSS)
		kit_tenement_window(axes[k], g + 8.22, 3.71, 0.60, frame, accent, Head.NONE, glass, Bars.CROSS)
	for k: int in [0, 6]:
		kit_casements([axes[k]], [g + 5.68, g + 9.35], 1.70, 0.47, frame, glass, Bars.CROSS, true, accent)
		kit_gateway(axes[k], g + 0.19, 3.79, 0.67, accent, false)
	var centre := axes[3]
	kit_gateway(centre, g + 1.11, 3.68, 0.88, accent, false)
	kit_face(0.08)
	kit_casement(centre, g + 3.39, 1.02, 0.57, frame, glass, Bars.MULLION, false)
	kit_face(0.0)
	kit_ledge(centre - 1.06, centre + 1.06, g + 4.96, 0.22, wall, 0.38)
	kit_ledge(centre - 0.65, centre + 0.65, g + 5.42, 0.59, accent, 0.16)
	_flood = false
	for k in 3:
		var step := float(k)
		_kbox(centre - 1.69 + 0.10 * step, centre + 1.69 - 0.10 * step, 0.06, 0.91 - 0.23 * step,
				g - 0.20, g + 0.36 + 0.28 * step, accent)
	_bibl_krasinskich_attic(w, centre)


## The four upright plaques and two shields on either side of the historic motto.
func _bibl_krasinskich_attic(w: float, centre: float) -> void:
	var g := _g
	var relief := BIBL_KRASINSKICH_ACCENT.darkened(0.12)
	kit_face(0.19)
	kit_ledge(2.98, w - 3.12, g + 16.94, 0.21, BIBL_KRASINSKICH_WALL, 0.27)
	kit_ledge(2.93, w - 3.07, g + 15.50, 0.15, BIBL_KRASINSKICH_ACCENT, 0.16)
	for offset: float in [-7.0, -2.57, 2.57, 7.0]:
		var u := centre + offset
		_kquad(u - 0.31, u + 0.31, g + 15.66, g + 16.55, 0.236, relief)
		_ktri(u - 0.37, g + 16.26, u + 0.37, g + 16.26, u, g + 16.89, 0.262, relief)
	for offset: float in [-9.58, 0.0, 9.58]:
		var p := _w(centre + offset, 0.26)
		var face := Vector3(_b.x, 0.0, _b.y)
		_disc(Vector3(p.x, g + 16.23, p.y), face, 0.56, 8, relief)
		var inner := _w(centre + offset, 0.29)
		_disc(Vector3(inner.x, g + 16.23, inner.y), face, 0.39, 8, BIBL_KRASINSKICH_WALL.darkened(0.16))
	var words := ["AMOR PATRIAE", "NOSTRA LEX"]
	for i in words.size():
		var word: String = words[i]
		var pixel := 0.055
		var left := centre + (-4.79 if i == 0 else 4.79) - float(PixelFont.width(word)) * pixel * 0.5
		var columns := {}  # Merge vertical strokes to keep the original motto within the mesh budget.
		PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
			if not columns.has(x):
				columns[x] = []
			(columns[x] as Array).append(row))
		for x: int in columns:
			var rows: Array = columns[x]
			var start: int = rows[0]
			var last := start
			var u := left + x * pixel
			var top := g + 16.48 + PixelFont.BODY * pixel
			for j in range(1, rows.size() + 1):
				var row: int = rows[j] if j < rows.size() else -1
				if row != last + 1:
					_kquad(u, u + pixel, top - (last + 1) * pixel, top - start * pixel, 0.25, relief)
					start = row
				last = row


# --- Bursa Salezjańska (docs/landmarks/specs/bursa_salezjanska.md) ---------------------------

const BURSA_ORIGIN := Vector2(-126.8, -874.6)
const BURSA_AXIS := Vector2(0.8903, -0.4554)
const BURSA_WALL := Color("#d7ccba")
const BURSA_IRON := Color("#535049")
const BURSA_FRAME := Color("#f9f6ee")
const BURSA_GLASS := Color("#53616b")
const BURSA_ROOF := Color("#606474")
const BURSA_TERRACE := Color("#555864")
const BURSA_COVER := Color("#969fa3")
const BURSA_COPING := Color("#dbd8d0")


func _find_bursa_salezjanska() -> void:
	var outline := _landmark("Bursa Salezjańska dla Młodzieży Męskiej imienia Księdza Siemca")
	if outline.size() >= 3:
		# The neighbouring gatehouse at No. 4 has its own OSM outline and LoD2 run.
		_add_site("bursa_salezjanska", [outline])


func _build_bursa_salezjanska(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(BURSA_ORIGIN, BURSA_ORIGIN + BURSA_AXIS)
	var base := _g - 0.8
	var terrace_y := _g + 10.8
	var upper_y := _g + 14.5
	var footprint := _lrect(Rect2(0.0, -29.7, 36.2, 30.1))
	var court := _lrect(Rect2(8.7, -21.3, 13.9, 15.1))
	var terrace := _lrect(Rect2(0.0, -6.2, 36.2, 6.6))
	var upper := _lpoly([[0.0, -29.7], [36.2, -29.7], [36.2, -6.2], [22.6, -6.2],
			[22.6, -21.3], [8.7, -21.3], [8.7, -6.2], [0.0, -6.2]])
	_prism(footprint, base, terrace_y, BURSA_WALL, Color.TRANSPARENT)
	var court_wall := Color("#d5c2a9")
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, base, terrace_y, -_out(court, a, b), court_wall)
	_cap(court, _g + 0.04, Color("#57534e"))
	_cap(terrace, terrace_y, BURSA_TERRACE)
	_prism(upper, terrace_y, upper_y, BURSA_WALL, BURSA_ROOF)
	_parapet(upper, upper_y, 0.22, BURSA_COPING)
	_strip(_ring_out(upper, -0.38), upper, upper_y + 0.22, BURSA_COPING)

	# The low cover stops well below the upper ranges, leaving the front half of the court open.
	_lbox(15.55, -17.7, 5.85, 3.25, _g, _g + 2.65, court_wall, M_STONE, BURSA_COVER)
	_gable(9.7, 21.4, -17.7, 3.25, _g + 2.65, 0.32, court_wall, BURSA_COVER)
	var west_cover := _lrect(Rect2(-2.4, -16.5, 2.4, 5.6))
	_prism(west_cover, base, _g + 2.45, BURSA_COVER.darkened(0.20), BURSA_COVER)

	_lbox(8.2, -25.0, 2.0, 1.75, upper_y, upper_y + 2.05, BURSA_WALL, M_STONE,
			BURSA_ROOF.darkened(0.22))
	var vent := Color("#b5b1a8")
	for at: Vector2 in [Vector2(3.3, -22.3), Vector2(5.4, -15.7), Vector2(3.9, -8.4),
			Vector2(13.3, -24.5), Vector2(18.8, -25.4), Vector2(21.7, -27.3),
			Vector2(26.2, -22.9), Vector2(32.5, -21.2), Vector2(35.0, -11.9),
			Vector2(34.8, -7.6)]:
		_lbox(at.x, at.y, 0.34, 0.42, upper_y, upper_y + 0.50, vent)
	# The east wing carries larger twin vent banks among the small stacks.
	_lbox(29.8, -18.8, 0.64, 1.02, upper_y, upper_y + 0.78, vent)
	_lbox(30.5, -15.6, 0.52, 0.83, upper_y, upper_y + 0.64, vent)
	# Two small aerial arrays sit on the roof house and the outer east wing.
	var keep_roof := _no_roof
	_no_roof = true
	for mast: Vector3 in [Vector3(8.2, upper_y + 2.05, -25.0), Vector3(32.5, upper_y + 0.50, -21.2)]:
		_lbox(mast.x, mast.z, 0.11, 0.11, mast.y, mast.y + 1.95, BURSA_IRON)
		_lbox(mast.x, mast.z, 0.29, 0.08, mast.y + 1.56, mast.y + 1.66, BURSA_IRON)
		for u: float in [mast.x - 0.23, mast.x + 0.23]:
			_lbox(u, mast.z, 0.08, 0.10, mast.y + 1.34, mast.y + 2.16, BURSA_COPING)
	_no_roof = keep_roof
	_collide(footprint)
	_collide(west_cover)
	_bursa_facades(footprint, court, upper, terrace_y, upper_y)


func _bursa_facades(footprint: PackedVector2Array, court: PackedVector2Array,
		upper: PackedVector2Array, terrace_y: float, upper_y: float) -> void:
	var g := _g
	var lower_rows := [g + 4.18, g + 7.58]
	var rhythms := [
		[0.9, 1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1.10],
		[0.85, 1, -0.5, 1, 1, 1, 1, 1, 1, 1],
		[1.10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.95],
		[1.0, 1, 1, 1, 1, 1, 1, 1, 1, -0.9, 1.35],
	]
	for edge in footprint.size():
		var a := footprint[edge]
		var b := footprint[(edge + 1) % footprint.size()]
		var width := kit_front_out(a, b, _out(footprint, a, b))
		var bays := kit_rhythm(0.40, width - 0.40, rhythms[edge])
		var street := edge == 0 or edge == 2
		var bars := Bars.CROSS if street else (Bars.NONE if edge == 1 else Bars.MULLION)
		kit_night("flats_warm")
		kit_flat(0.0)  # Each dorm room follows its own hour rank.
		kit_casements(bays, lower_rows, 1.80, 0.64, BURSA_FRAME, BURSA_GLASS, bars, street)
		if edge == 2:
			_bursa_wislana(width)
		else:
			# The full fourth row on Gęsta continues along the returns until the terrace step.
			var high_bays := bays.filter(func(u: float) -> bool:
				return edge == 0 or (u > 7.30 if edge == 1 else u < width - 7.30))
			kit_casements(high_bays, [g + 11.27], 1.82, 0.61, BURSA_FRAME, BURSA_GLASS, bars, street)
			if not street:
				kit_face(0.035)  # The framed ground panes sit beyond the plane of the plaster joints.
			for u: float in bays:
				if edge == 0:
					_bursa_grille(u, g + 0.97, 1.78, 0.61)
				else:
					kit_lesenes(u - 0.58, u + 0.58, g + 0.92, g + 2.67, 1, BURSA_FRAME, 1.16)
					kit_panes([u], [g + 0.97], 1.05, 1.65, BURSA_GLASS, 0.055, false)
			kit_face(0.0)
			var shade_from := 6.75 if edge == 1 else 0.16
			var shade_to := width - 6.75 if edge == 3 else width - 0.16
			kit_shade(shade_from, shade_to, upper_y - 0.08, 0.09, BURSA_WALL)
			kit_shade(0.12, width - 0.12, g + 3.52, 0.10, BURSA_WALL)
			kit_joints(0.15, width - 0.15, g + 0.40, g + 3.42, width, 0.55, BURSA_WALL.lightened(0.15))
		if edge == 2:
			_bursa_terrace_guard(0.18, width - 0.18, terrace_y, 52)
		elif edge == 1:
			_bursa_terrace_guard(0.10, 6.50, terrace_y, 10)
		elif edge == 3:
			_bursa_terrace_guard(width - 6.50, width - 0.10, terrace_y, 10)

	for edge in court.size():
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		kit_night("flats_warm")
		kit_flat(0.0)
		var columns := _spread(0.6, width - 0.6, 6 if edge == 0 else 5)
		var rows := lower_rows if edge == 2 else lower_rows + [g + 11.27]
		if edge == 0:
			# The inner Gęsta stair's west landing is visible from the terraces and the air.
			var stair_u: float = columns.pop_front()
			for y: float in rows:
				kit_lesenes(stair_u - 0.50, stair_u + 0.50, y, y + 1.20, 1, BURSA_FRAME, 1.0)
				kit_crown_band(y + 0.09, y + 1.11, Color("#93724e"), stair_u - 0.35, stair_u + 0.35)
		kit_panes(columns, rows, 1.05, 1.48, BURSA_GLASS)

	# Three door-height openings on the west wing end and a narrower one on the east.
	for edge: int in [2, 6]:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_night("flats_warm")
		var bays := kit_rhythm(0.6, width - 0.6, [1, 1, 1] if edge == 6 else [-1.15, 0.80, -1.10])
		kit_casements(bays, [g + 11.23], 1.73, 0.51, BURSA_FRAME, BURSA_GLASS, Bars.MULLION, false)


func _bursa_wislana(width: float) -> void:
	var g := _g
	var gate := 10.45
	var wicket := 7.04
	kit_shade(0.14, width - 0.14, g + 10.74, 0.12, BURSA_WALL)
	kit_shade(0.14, width - 0.14, g + 3.51, 0.10, BURSA_WALL)
	for u: float in [2.14, 4.63]:
		_bursa_grille(u, g + 0.96, 1.92, 0.66)
	for u: float in [14.25, 16.72, 32.86]:
		_bursa_grille(u, g + 1.58, 0.79, 0.34)
	for u: float in kit_rhythm(19.95, 30.43, [1, 1, 1, 1, 1, 1, 1]):
		_bursa_grille(u, g + 0.97, 1.53, 0.48)
	for span: Vector2 in [Vector2(0.16, 6.26), Vector2(7.80, 8.61), Vector2(12.27, width - 0.16)]:
		kit_joints(span.x, span.y, g + 0.40, g + 3.41, width, 0.57, BURSA_WALL.lightened(0.15))
	kit_gateway(wicket, g + 0.06, 2.65, 0.47, BURSA_WALL.darkened(0.07), false)
	kit_gateway(gate, g + 0.06, 2.95, 1.42, BURSA_WALL.darkened(0.09), false)
	kit_face(0.082)
	kit_lesenes(gate - 1.27, gate + 1.27, g + 0.09, g + 2.65, 1, Color("#614638"), 2.54)
	kit_face(0.113)
	kit_shade(gate - 1.26, gate + 1.26, g + 2.30, 0.09, Color("#614638"))
	kit_face(0.15)
	kit_lobby(gate + 0.14, gate + 0.82, 1.91, Color("#a69172"))
	kit_face(0.0)


func _bursa_grille(u: float, y: float, h: float, half_width: float) -> void:
	kit_panes([u], [y], half_width * 2.0, h, BURSA_GLASS.darkened(0.23), 0.055, false)
	kit_face(0.069)
	kit_lesenes(u - half_width - 0.05, u + half_width + 0.05, y - 0.11, y + h + 0.11, 4, BURSA_IRON, 0.085)
	kit_face(0.101)
	kit_shade(u - half_width - 0.05, u + half_width + 0.05, y + h, 0.085, BURSA_IRON)
	kit_shade(u - half_width - 0.05, u + half_width + 0.05, y + 0.06, 0.085, BURSA_IRON)
	kit_face(0.0)


## The historic guard is open ironwork along the three exposed edges of the terrace.
func _bursa_terrace_guard(from: float, to: float, y: float, posts: int) -> void:
	kit_face(-0.08)
	kit_lesenes(from, to, y - 0.05, y + 0.95, posts, BURSA_IRON, 0.085)
	kit_face(-0.04)
	kit_shade(from, to, y + 0.97, 0.085, BURSA_IRON)
	kit_shade(from, to, y + 0.20, 0.075, BURSA_IRON)
	kit_face(0.0)
