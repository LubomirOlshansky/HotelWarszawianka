extends "res://scripts/landmarks/shared.gd"
## The white office on the east side of Poznańska, north of Wspólna (F, 2027-01-02: "what are these
## posts, compare with Street View"). The city drew it tan, with house windows on its two-storey
## glazed ground floor, before the map's own 0.3 m columns, so they read as bare posts. As it stands
## (Street View, April and June 2026, reference only): a glass drum at the north corner, a
## double-height glazed ground floor set back behind thick round white columns, over it a wide glass
## bay and tall narrow strips between white piers (four floors), and a row of small windows on top.
## Outlines are the map's own parts, in world metres. The neighbours' columns, mapped as thin, are
## drawn here too, so that one rule holds for the whole cluster.

## Top of the ground floor (the floors above start here) and the roof, from the map.
const POZ_DECK := 6.6
const POZ_HEAD := 24.1
const POZ_WHITE := Color("#d8d8d3")
const POZ_STONE := Color("#b9bab6")
const POZ_GLASS := Color("#3d5f66")
const POZ_FRAME := Color("#55656a")
const POZ_FELT := Color("#6c6f70")
const POZ_WARM := Color("#a8885c")
const POZ_COLUMN_R := 0.33
## The copper-green storey set back on the roof and the smaller one on it (3D view).
const POZ_COPPER := Color("#93b5a6")
const POZ_PENTHOUSE := Rect2(-749.4, 1171.0, 11.4, 31.0)
const POZ_CROWN := Rect2(-747.0, 1178.5, 8.5, 15.5)

## The floors above, their street line out over the pavement.
const POZ_UPPER: Array[Vector2] = [
	Vector2(-752.2, 1174.6), Vector2(-752.4, 1170.8), Vector2(-750.3, 1170.6), Vector2(-749.2, 1166.9),
	Vector2(-745.0, 1166.5), Vector2(-744.6, 1170.0), Vector2(-740.6, 1173.2), Vector2(-737.1, 1173.0),
	Vector2(-735.9, 1188.3), Vector2(-732.2, 1188.0), Vector2(-731.7, 1194.0), Vector2(-735.5, 1194.4),
	Vector2(-735.1, 1201.9), Vector2(-736.2, 1204.9), Vector2(-743.8, 1205.2), Vector2(-744.9, 1203.9),
	Vector2(-749.3, 1204.1), Vector2(-751.3, 1181.7),
]
## The ground floor, set back behind the columns south of the post office.
const POZ_GROUND: Array[Vector2] = [
	Vector2(-751.7, 1174.5), Vector2(-752.4, 1170.8), Vector2(-750.3, 1170.6), Vector2(-749.2, 1166.9),
	Vector2(-745.0, 1166.5), Vector2(-744.6, 1170.0), Vector2(-740.6, 1173.2), Vector2(-737.1, 1173.0),
	Vector2(-735.9, 1188.3), Vector2(-732.2, 1188.0), Vector2(-731.7, 1194.0), Vector2(-735.5, 1194.4),
	Vector2(-735.1, 1201.9), Vector2(-736.2, 1204.9), Vector2(-743.8, 1205.2), Vector2(-744.9, 1203.9),
	Vector2(-746.1, 1203.9), Vector2(-746.4, 1199.3), Vector2(-747.6, 1199.4), Vector2(-748.5, 1188.7),
	Vector2(-749.6, 1188.7), Vector2(-750.3, 1181.6), Vector2(-751.0, 1181.6),
]
## The south end, over the way into the yard, and the low wall beside it.
const POZ_BRIDGE: Array[Vector2] = [
	Vector2(-746.1, 1203.96), Vector2(-744.9, 1203.9), Vector2(-743.8, 1205.2), Vector2(-736.2, 1204.9),
	Vector2(-735.1, 1201.9), Vector2(-734.0, 1201.9), Vector2(-734.8, 1213.5), Vector2(-747.2, 1212.5),
]
const POZ_SOUTH: Array[Vector2] = [
	Vector2(-750.3, 1214.6), Vector2(-750.2, 1213.1), Vector2(-747.3, 1213.3), Vector2(-747.2, 1212.5),
	Vector2(-738.2, 1213.3), Vector2(-738.4, 1215.4),
]
## The drum's middle and radius.
const POZ_DRUM := Vector2(-750.4, 1170.4)
const POZ_DRUM_R := 1.9

## Every column the map draws 0.2 to 0.5 m wide round this office and its two neighbours.
const POZ_COLUMNS: Array[Vector2] = [
	Vector2(-750.7, 1184.8), Vector2(-750.3, 1188.7), Vector2(-749.9, 1192.5), Vector2(-749.6, 1195.9),
	Vector2(-749.4, 1199.8), Vector2(-749.1, 1203.5), Vector2(-734.2, 1202.2), Vector2(-748.3, 1213.5),
	Vector2(-745.4, 1213.7), Vector2(-742.3, 1214.0), Vector2(-739.1, 1214.3), Vector2(-752.7, 1215.0),
	Vector2(-760.0, 1217.6), Vector2(-760.3, 1221.6), Vector2(-760.5, 1225.1), Vector2(-760.8, 1228.7),
	Vector2(-744.5, 1248.2), Vector2(-741.0, 1248.5), Vector2(-737.7, 1248.7), Vector2(-734.9, 1248.9),
]

## Mapped round the neighbour's rounded corner, where the city draws its wall down to the pavement:
## a column there holds nothing, so the thin ones are taken out and none is drawn.
const POZ_BARE: Array[Vector2] = [
	Vector2(-758.5, 1235.6), Vector2(-757.7, 1239.1), Vector2(-755.1, 1242.1), Vector2(-752.0, 1243.4),
]


func _find_poznanska_office() -> void:
	var zone: Array = [PackedVector2Array(POZ_UPPER), PackedVector2Array(POZ_BRIDGE),
			PackedVector2Array(POZ_SOUTH), _square(POZ_DRUM, 1.6),
			# The two low wings in the yard.
			_square(Vector2(-731.5, 1197.6), 1.5), _square(Vector2(-734.4, 1183.2), 1.0)]
	for at: Vector2 in POZ_COLUMNS + POZ_BARE:
		zone.append(_square(at, 0.3))
	_add_site("poznanska_office", zone)
	sites[-1]["quiet"] = true


func _build_poznanska_office(_site: Dictionary) -> void:
	var ground := PackedVector2Array(POZ_GROUND)
	var upper := PackedVector2Array(POZ_UPPER)
	_g = _ground_under(ground)
	var deck := _g + POZ_DECK
	var head := _g + POZ_HEAD
	_prism(ground, _g - 0.85, deck, POZ_STONE, POZ_FELT, M_STONE, M_STONE)
	_collide(ground)
	_hang(upper, deck, head, POZ_WHITE, POZ_FELT, POZ_STONE)
	_collide_span(upper, _g + 5.0, head)
	_parapet(upper, head, 0.5, POZ_WHITE.darkened(0.06))
	_poz_roof()
	var bridge := PackedVector2Array(POZ_BRIDGE)
	_hang(bridge, deck, head, POZ_WHITE, POZ_FELT, POZ_STONE)
	_collide_span(bridge, _g + 5.0, head)
	var south := PackedVector2Array(POZ_SOUTH)
	_prism(south, _g - 0.85, _g + 7.6, POZ_WHITE, POZ_FELT, M_STONE, M_STONE)
	_collide(south)
	for wing: Array in [[Vector2(-731.5, 1197.6), 3.8, 3.6], [Vector2(-734.4, 1183.2), 1.6, 5.0]]:
		var c: Vector2 = wing[0]
		var ring := PackedVector2Array([c + Vector2(-float(wing[1]), -float(wing[2])),
				c + Vector2(float(wing[1]), -float(wing[2])), c + Vector2(float(wing[1]), float(wing[2])),
				c + Vector2(-float(wing[1]), float(wing[2]))])
		_prism(ring, _g - 0.85, _g + 7.6, POZ_WHITE, POZ_FELT, M_STONE, M_STONE)
		_collide(ring)
	for at: Vector2 in POZ_COLUMNS:
		_poz_post(at)
	_poz_drum()
	_poz_front()
	_poz_yard(upper)


## The set-back storeys on the roof, a row of small windows toward the street.
func _poz_roof() -> void:
	var head := _g + POZ_HEAD
	var ring := _poz_box(POZ_PENTHOUSE)
	_prism(ring, head, head + 3.2, POZ_COPPER, POZ_FELT, M_STONE, M_STONE)
	_prism(_poz_box(POZ_CROWN), head + 3.2, head + 5.4, POZ_COPPER.darkened(0.06), POZ_FELT, M_STONE, M_STONE)
	var w := kit_front_out(ring[0], ring[3], Vector2(-1.0, 0.0))
	kit_night("office_late")
	var n := floori(w / 2.4)
	for k in n:
		kit_casement(w / n * (k + 0.5), head + 1.1, 1.2, 0.4, POZ_FRAME, POZ_GLASS, Bars.NONE, false)


func _poz_box(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## A plain round column, ground to the floors it holds.
func _poz_post(at: Vector2) -> void:
	var y := _ground_under(_square(at, POZ_COLUMN_R))
	# The frame is world x, z, so the kit part stands at the mapped point.
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	kit_column(at.x, at.y, y - 0.2, _g + POZ_DECK + 0.05, POZ_WHITE, POZ_COLUMN_R, Order.ROUND)
	_collide(_circle(at, POZ_COLUMN_R, 6))


## The glass drum at the north corner, a floor band every 3.5 m, a little over the roof.
func _poz_drum() -> void:
	var ring := _circle(POZ_DRUM, POZ_DRUM_R, 12)
	var top := _g + POZ_HEAD + 1.2
	_prism(ring, _g - 0.5, _g + 0.5, POZ_STONE, POZ_STONE, M_STONE, M_STONE)
	_prism(ring, _g + 0.5, top, POZ_GLASS, POZ_FELT, M_STONE, M_STONE)
	_collide(ring)
	for k in 7:
		var y := _g + 3.4 + 3.5 * k
		_ring_slab(ring, y, y + 0.14, 0.05, POZ_FRAME.lightened(0.25))


## The street face: the wide bay and the narrow strips above, the glass and the signs below.
func _poz_front() -> void:
	var west := Vector2(-1.0, 0.09)
	# North of the entrance: one wide glass bay over the post office, small windows on top.
	var w := kit_front_out(Vector2(-752.2, 1174.6), Vector2(-751.3, 1181.7), west)
	kit_night("office_late")
	kit_curtain(0.7, w - 0.5, _g + 7.1, _g + 20.9, 1.1, 3.45, POZ_GLASS, POZ_STONE, POZ_FRAME)
	_poz_attic(w)
	# South: six tall strips between white piers.
	w = kit_front_out(Vector2(-751.3, 1181.7), Vector2(-749.3, 1204.1), west)
	kit_night("office_late")
	var bay := w / 6.0
	for k in 6:
		var u := bay * (k + 0.5)
		kit_curtain(u - 0.95, u + 0.95, _g + 7.1, _g + 20.9, 0.95, 3.45, POZ_GLASS, POZ_STONE, POZ_FRAME)
	_poz_attic(w)

	# The ground floor: glass two floors high, a dark rail between them.
	var runs := [[Vector2(-751.7, 1174.5), Vector2(-751.0, 1181.6)],
			[Vector2(-751.0, 1181.6), Vector2(-750.3, 1181.6)],
			[Vector2(-750.3, 1181.6), Vector2(-749.6, 1188.7)],
			[Vector2(-748.5, 1188.7), Vector2(-747.6, 1199.4)],
			[Vector2(-746.4, 1199.3), Vector2(-746.1, 1203.9)]]
	for i in runs.size():
		if i == 1:
			continue  # the jog beside the post office
		w = kit_front_out(runs[i][0], runs[i][1], west)
		kit_night("office_late")
		kit_use(Use.RETAIL)
		# The restaurant's glass is warm, the others cool.
		kit_shop_band(0.15, w - 0.15, _g + 0.35, _g + 3.5, 1.7, POZ_WARM if i == 3 else POZ_GLASS.lightened(0.18))
		for k in maxi(1, roundi((w - 0.3) / 1.7)) + 1:
			var post := 0.15 + (w - 0.3) / maxi(1, roundi((w - 0.3) / 1.7)) * k
			kit_ledge(post - 0.05, post + 0.05, _g + 0.1, 3.4, POZ_WHITE, 0.07)
		kit_curtain(0.15, w - 0.15, _g + 3.75, _g + 6.4, 1.7, 2.65, POZ_GLASS, POZ_FRAME, POZ_FRAME)
		kit_ledge(0.05, w - 0.05, _g + 3.5, 0.25, POZ_FRAME, 0.1)
		if i == 0:
			# The post office's red board.
			kit_ledge(0.2, w - 0.2, _g + 3.35, 0.75, Color("#a92a22"), 0.22)
			_poz_sign("POCZTA", w * 0.5, _g + 3.52, Color("#f1ece0"), M_STONE)
		elif i == 2:
			_poz_door(w * 0.5)
		elif i == 3:
			_poz_door(w * 0.18)

	# The lunch board hangs from column to column: on the wall behind them, one cuts the word.
	w = kit_front_out(POZ_COLUMNS[2], POZ_COLUMNS[3], west)
	kit_ledge(POZ_COLUMN_R - 0.05, w - POZ_COLUMN_R + 0.05, _g + 3.3, 0.75, Color("#f0e6cc"), 0.2)
	_poz_sign("OBIADY", w * 0.5, _g + 3.47, Color("#7a2a1e"), M_STONE)


## A glazed double door in a dark frame, its two handles light.
func _poz_door(u: float) -> void:
	kit_ledge(u - 1.0, u + 1.0, _g + 0.05, 2.85, Color("#22282b"), 0.09)
	var face := _face
	_face = face + 0.09
	for side: float in [-0.45, 0.45]:
		kit_lobby(u + side - 0.36, u + side + 0.36, 2.6, Color("#d8c89a"))
		kit_ledge(u + side * 0.25 - 0.03, u + side * 0.25 + 0.03, _g + 1.0, 0.7, POZ_WHITE, 0.16)
	_face = face


## Letters on a board: kit_letters draws just off the wall, which is inside a board this deep.
func _poz_sign(word: String, u: float, y: float, ink: Color, mode: float) -> void:
	var face := _face
	_face = face + 0.2
	kit_letters(word, u, y, 0.45, ink, mode, true)
	_face = face


## The yard side: five floors of plain windows, as the 3D view has them.
func _poz_yard(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 3.0 or _out(ring, a, b).x < 0.7:
			continue
		var w := _mh_front(ring, i, "office_late")
		var n := maxi(1, floori(w / 3.0))
		for floor_n: int in 5:
			for k in n:
				kit_casement(w / n * (k + 0.5), _g + 7.5 + 3.4 * floor_n, 1.6, 0.75, POZ_FRAME, POZ_GLASS,
						Bars.NONE, false)


## The top floor's short paired windows.
func _poz_attic(w: float) -> void:
	var n := maxi(1, roundi(w / 3.4))
	for k in n:
		var u := w / n * (k + 0.5)
		for side: float in [-0.52, 0.52]:
			kit_casement(u + side, _g + 21.6, 1.35, 0.45, POZ_FRAME, POZ_GLASS, Bars.NONE, false)
