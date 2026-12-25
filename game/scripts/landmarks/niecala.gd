extends "res://scripts/landmarks/shared.gd"
## Rezydencja Opera, Niecała 7 (F, 2026-11-26: "model Niecała 7 and the houses round it"; spec
## docs/landmarks/specs/niecala7.md). Dom Development's luxury block of 2003-05 on the east side of
## Niecała, behind Ogród Saski: a pre-war-tenement pastiche by Kaliszewski and Napieralski, eight
## storeys of cream plaster on a honey-sandstone base, with a stack of round balconies on iron
## brackets up the curved garden face and the street corner, a zinc mansard and, over the garden's
## arc, a pergola on slim white columns. One link of landmarks.gd's base chain (TD-10): it uses
## this file, common.gd and the facade kit, never another area. The houses round it (Niecała 5, 8,
## 9, 10, 12) are not here: they are rows of game/data/photo_fronts.json (fronts.gd).
##
## The plan is OpenStreetMap's outline simplified to 23 corners (N7_RING, from centrum.json building
## 5544, so the site stands on the mapped footprint). Its edges, by index: 17..22 the street front on
## Niecała (west), 16 the blank south-west gable, 0 and 1..7 the north-east end and the back (party
## walls, plain), 8..11 the concave garden arc and 12..15 the south face. The round balconies stand in
## stacks with plain windows between (Nemo5576's photo from the south: stack, windows, stack ...),
## so only every other edge of the arc carries one (N7_BALCONY_EDGES); the Mac look check of
## 2026-11-26 found a stack on every edge read as one dark wall of glass.

const N7_AT := Vector2(-1043.0, -892.0)
const N7_RING: Array[float] = [-1039.7, -916.2, -1029.7, -906.9, -1034.2, -901.2, -1019.1, -889.5, -1017.8, -892.9,
		-1016.7, -892.6, -1020.0, -883.1, -1023.4, -870.4, -1027.7, -869.2, -1029.5, -873.7, -1033.1, -878.3,
		-1037.9, -881.4, -1043.6, -882.9, -1043.4, -884.7, -1047.4, -884.7, -1051.6, -883.7, -1052.7, -883.3,
		-1060.0, -890.0, -1056.0, -895.1, -1052.4, -897.5, -1049.0, -901.1, -1046.0, -905.6, -1044.3, -910.3]
const N7_FRONT_EDGES: Array[int] = [17, 18, 19, 20, 21, 22]
const N7_GABLE_EDGE := 16
const N7_BALCONY_EDGES: Array[int] = [8, 9, 10, 11, 14, 17, 22]
const N7_ENTRANCE_EDGE := 20
const N7_BASE := 5.0          # the sandstone base's height over the ground
const N7_FLOOR := 3.2         # a storey of the cream plaster
const N7_FLOORS := 6          # storeys on the base (floors 2 to 7)
const N7_ROOF_STOREY := 3.2   # the zinc storey and the pergola's terrace under it
const N7_SETBACK := 1.9       # the top storey stands this far in from the plaster
const N7_CREAM := Color("#eadfc5")
const N7_CREAM_L := Color("#f2ead6")
const N7_SAND := Color("#c9a56c")
const N7_SAND_L := Color("#dcc08a")
const N7_ZINC := Color("#656d74")
const N7_ZINC_ROOF := Color("#7c8388")
const N7_RAIL := Color("#76828d")   # the pergola's iron rail
const N7_BRAIL := Color("#c4c9cd")  # the balconies' rails read grey-white on F's photos
const N7_WOOD := Color("#9a6a3c")
const N7_GLASS := Color("#2c3640")
const N7_DECK := Color("#b9b7b1")
const N7_IVY := Color("#3e5a2b")
const N7_IVY_L := Color("#56773a")
const N7_GERANIUM := Color("#c8323a")
const N7_BOWL := Color("#e2d3b2")   # the balconies' cream-sandstone bowls


func _find_niecala7() -> void:
	var q := _tallest_at(N7_AT)
	if q.size() < 40:
		return
	_add_site("niecala7", [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "niecala7":
		sites[-1]["ring"] = _n7_ring()
		sites[-1]["raw"] = sites[-1]["ring"]


func _n7_ring() -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, N7_RING.size() - 1, 2):
		out.append(Vector2(N7_RING[i], N7_RING[i + 1]))
	return out


## Starts the front of ring edge `i` with its outside on +v (u runs the way that makes it so);
## returns the edge's length.
func _n7_front(ring: PackedVector2Array, i: int) -> float:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var e := (b - a).normalized()
	var left := Vector2(-e.y, e.x)
	if _out(ring, a, b).dot(left) >= 0.0:
		return kit_front(a, b)
	return kit_front(b, a)


func _build_niecala7(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	var g := _ground_under(ring)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var y_plaster := g + N7_BASE
	var y_eave := y_plaster + N7_FLOOR * float(N7_FLOORS)
	var y_top := y_eave + N7_ROOF_STOREY
	# The mass: the honey-sandstone base, the cream plaster over it, the terrace deck at the eave.
	_prism(ring, g - 0.8, y_plaster, N7_SAND, none, M_STONE, M_STONE)
	_prism(ring, y_plaster, y_eave, N7_CREAM, none, M_STONE, M_STONE)
	kit_ledge_ring(ring, y_plaster, 0.4, N7_SAND_L, 0.22)
	kit_cornice_ring(ring, y_eave, N7_CREAM_L, 0.4, 0.45)
	_cap(ring, y_eave + 0.4, N7_DECK)
	# The zinc storey, set back all round; its flat roof and the chimneys.
	var top := _largest(Geometry2D.offset_polygon(ring, -N7_SETBACK, Geometry2D.JOIN_MITER))
	if top.size() >= 3:
		_prism(top, y_eave + 0.4, y_top, N7_ZINC, N7_ZINC_ROOF, M_STONE, M_STONE)
		_n7_chimneys(top, y_top)
	_n7_gable(ring, y_eave, y_top)
	for i in ring.size():
		_n7_edge(ring, i, g, y_plaster, y_eave)
	_collide(ring)
	pocket_rings.append(ring)


## One edge of the plan: what it carries by its index (the class comment above).
func _n7_edge(ring: PackedVector2Array, i: int, g: float, y_plaster: float, y_eave: float) -> void:
	var le := _n7_front(ring, i)
	if le < 3.0:
		return
	var front := N7_FRONT_EDGES.has(i)
	var balcony := N7_BALCONY_EDGES.has(i)
	var windowed := front or balcony or (i >= 8 and i <= 15)
	if i == N7_GABLE_EDGE or not windowed:
		return
	# Storeys 2 to 7: a window between the balcony columns, or a grid of them on a plain stretch.
	var sills: Array = []
	for k in N7_FLOORS:
		sills.append(y_plaster + 0.95 + N7_FLOOR * float(k))
	var nb := maxi(1, roundi(le / 4.2)) if balcony else 0
	if balcony:
		for j in range(1, nb):
			var u := le * float(j) / float(nb)
			for y: float in sills:
				kit_window(u, y, 1.7, Win.SILL_HEAD, N7_SAND_L, N7_GLASS, 0.55)
		var hw := minf(1.45, le / float(nb) * 0.34)
		if nb == 1 and le - 2.0 * hw >= 2.4:
			# A lone stack: a window beside it (one side on the arc, so stacks and windows
			# alternate round it as on F's garden photo; both sides elsewhere).
			var side := (le * 0.5 - hw) * 0.5
			var us: Array = [le - side] if i >= 8 and i <= 11 else [side, le - side]
			for u: float in us:
				for y: float in sills:
					kit_window(u, y, 1.7, Win.SILL_HEAD, N7_SAND_L, N7_GLASS, 0.5)
		for j in nb:
			var uc := le * (float(j) + 0.5) / float(nb)
			for y: float in sills:
				# The balcony door behind: tall glass, then the round slab and its iron rail.
				kit_window(uc, y - 0.05, 2.1, Win.PLAIN, N7_SAND_L, N7_GLASS, hw * 0.5)
				kit_balcony(uc, y, hw, Balcony.ROUND, N7_BRAIL, N7_BOWL, 1.9)
			_n7_stack_posts(uc, hw, sills)
			_n7_flowers(uc, hw, sills, i * 7 + j)
			if i >= 8 and i <= 14:
				_n7_ivy(uc, hw, sills, i * 3 + j)
	else:
		var bays := maxi(1, roundi(le / 2.9))
		kit_window_grid(0.0, le, bays, sills, 1.7, Win.SILL_HEAD, N7_SAND_L, N7_GLASS, 0.55)
	# The ground floor: dark shop glass between sandstone piers; the hall on the entrance edge.
	if front:
		var gb := maxi(1, roundi(le / 2.6))
		for u: float in _spread(0.0, le, gb):
			kit_shop_bay(u, g + 0.5, g + 4.2, 0.85, N7_SAND_L, N7_GLASS)
		if i == N7_ENTRANCE_EDGE:
			_n7_entrance(le, g)
	else:
		var gb := maxi(1, roundi(le / 3.2))
		for u: float in _spread(0.0, le, gb):
			kit_window(u, g + 1.0, 2.6, Win.SILL, N7_SAND_L, N7_GLASS, 0.8)
	# The pergola and its columns over the garden's arc.
	if i >= 8 and i <= 11:
		_n7_pergola(le, y_eave + 0.4, y_eave + 0.4 + N7_ROOF_STOREY)


## The slim columns either side of each balcony door, from one bowl's rim up under the next, and over
## the top balcony the iron half-hoop (F's garden photos). The hoop is drawn as short boxes round
## the arc: at the game's distance they read as one bent bar.
func _n7_stack_posts(uc: float, hw: float, sills: Array) -> void:
	var v := _face + 0.32
	for k in sills.size():
		var y: float = sills[k]
		var top := y + 2.35 if k == sills.size() - 1 else float(sills[k + 1]) - 0.8
		for s: float in [-1.0, 1.0]:
			_lbox(uc + s * hw * 0.62, v, 0.07, 0.07, y - 0.06, top, N7_CREAM_L)
	var yt: float = sills[-1] + 0.9
	var r := hw * 0.92
	var vh := _face + 0.9
	var prev := Vector2(uc - r, yt)
	for t in range(1, 8):
		var ang := PI * float(t) / 7.0
		var p := Vector2(uc - cos(ang) * r, yt + sin(ang) * r * 1.1)
		_lbox((prev.x + p.x) * 0.5, vh, maxf(absf(p.x - prev.x) * 0.5, 0.035), 0.035,
				minf(prev.y, p.y) - 0.035, maxf(prev.y, p.y) + 0.035, N7_BRAIL)
		prev = p


## Window boxes of red geraniums on the balcony rails (F's photos): a green band and a red one round
## the rail's curve, on about half the balconies of a stack, picked by `seed` so stacks differ.
func _n7_flowers(uc: float, hw: float, sills: Array, seed: int) -> void:
	var c := _w(uc, _face)
	var keep := _mode
	_mode = M_STONE
	for k in sills.size():
		if (seed + k * 5) % 3 == 0:
			continue
		var y: float = sills[k]
		var ring := PackedVector2Array()
		for t in 7:
			var ang := PI * float(t) / 6.0
			ring.append(_w(uc - cos(ang) * (hw + 0.06), _face + 0.03 + sin(ang) * 1.96))
		for t in 6:
			var a := ring[t]
			var b := ring[t + 1]
			var out := ((a + b) * 0.5 - c).normalized()
			_wall(a, b, y + 0.6, y + 0.74, out, N7_IVY_L)
			_wall(a, b, y + 0.74, y + 0.9, out, N7_GERANIUM)
	_mode = keep


## Ivy climbing the plaster beside a balcony stack (F's photos of the garden arc): ragged green
## panels just proud of the wall, each storey a different width, to a height that differs by stack.
func _n7_ivy(uc: float, hw: float, sills: Array, seed: int) -> void:
	var widths: Array[float] = [1.1, 1.5, 0.9, 1.3, 1.7, 1.0]
	var top := 3 + seed % 4
	for side: float in [-1.0, 1.0]:
		var reach := top if side > 0.0 else maxi(2, top - 1 - seed % 2)
		for k in mini(reach, sills.size()):
			var y: float = sills[k]
			var w: float = widths[(seed + k * 2 + (1 if side > 0.0 else 0)) % widths.size()]
			var u := uc + side * (hw * 0.55 + w * 0.5)
			var col := N7_IVY if (k + seed) % 2 == 0 else N7_IVY_L
			var y0 := _g + 0.3 if k == 0 else y - 1.1
			_lbox(u, _face + 0.1, w * 0.5, 0.06, y0, y + 2.1, col)


## The entrance hall on the street front: two stone columns, a dark wood door and the glass canopy.
func _n7_entrance(le: float, g: float) -> void:
	var mid := le * 0.5
	kit_door(mid, g + 0.1, 3.6, 1.1, N7_SAND_L, N7_WOOD, false)
	for s: float in [-1.0, 1.0]:
		kit_column(mid + s * 2.1, 1.7, g, g + N7_BASE - 0.4, N7_SAND_L, 0.42)
	var canopy := PackedVector2Array()
	for t in 9:
		var ang := PI * float(t) / 8.0
		canopy.append(_w(mid - cos(ang) * 2.6, 0.1 + sin(ang) * 2.2))
	_prism(canopy, g + 3.9, g + 4.05, N7_GLASS, Color("#5b6c78"), M_STONE, M_STONE)
	_soffit(canopy, g + 3.9, N7_GLASS)


## The pergola on the garden's arc: slim white columns on the deck, an iron rail between them, and
## timber slats across the top running back over the setback.
func _n7_pergola(le: float, y0: float, y1: float) -> void:
	kit_face(-0.35)
	var n := maxi(2, roundi(le / 1.9) + 1)
	kit_colonnade(0.25, le - 0.25, n, 0.0, y0, y1 - 0.15, N7_CREAM_L, 0.14)
	kit_attic(0.0, le, y0, N7_RAIL, 0.95, Attic.WALL)
	kit_face(0.0)
	var slats := maxi(2, roundi(le / 0.9))
	for u: float in _spread(0.1, le - 0.1, slats):
		_lbox(u, -0.6, 0.05, 0.95, y1 - 0.15, y1 - 0.02, N7_WOOD)
	_lbox(le * 0.5, -0.35, le * 0.5, 0.08, y1 - 0.02, y1 + 0.1, N7_CREAM_L)


## The blank south-west gable: a firewall that rises past the set-back zinc storey to a coping over
## it (Nemo5576's photo), instead of stepping back with the roof.
func _n7_gable(ring: PackedVector2Array, y_eave: float, y_top: float) -> void:
	var a := ring[N7_GABLE_EDGE]
	var b := ring[(N7_GABLE_EDGE + 1) % ring.size()]
	var d := -_out(ring, a, b) * (N7_SETBACK + 0.45)
	var slab := PackedVector2Array([a, b, b + d, a + d])
	_prism(slab, y_eave + 0.4, y_top + 0.9, N7_CREAM, N7_ZINC_ROOF, M_STONE, M_STONE)


## Three chimney stacks over the zinc roof, kept inside it.
func _n7_chimneys(top: PackedVector2Array, y: float) -> void:
	var c := _centre(top)
	for d: Vector2 in [Vector2(-6.0, -2.0), Vector2(2.5, -6.0), Vector2(7.0, 3.0)]:
		var p := c + d
		if Geometry2D.is_point_in_polygon(p, top):
			_prism(_circle(p, 0.55, 4), y, y + 2.0, N7_CREAM_L, N7_ZINC, M_STONE, M_STONE)


# --- Senatorska 18A/B and 6/8: whole-building massing --------------------------------------

const THEATRE_OFFICE_WALL := Color("#e2ddd1")
const THEATRE_OFFICE_SKIRT := Color("#545c59")
const THEATRE_OFFICE_DECK := Color("#42464b")
const THEATRE_OFFICE_VAULT := Color("#68859d")
const THEATRE_OFFICE_ACCENT := Color("#aaa394")
const THEATRE_OFFICE_FRAME := Color("#686d6b")
const THEATRE_OFFICE_GLASS := Color("#596a79")
const ZUS_SENATORSKA_WALL := Color("#d6c6a5")
const ZUS_SENATORSKA_TILE := Color("#a2574b")
const ZUS_SENATORSKA_DECK := Color("#505760")
const ZUS_SENATORSKA_ACCENT := Color("#9c876b")
const ZUS_SENATORSKA_FRAME := Color("#efebe0")
const ZUS_SENATORSKA_GLASS := Color("#53616c")


func _find_biurowiec_sklepienie() -> void:
	_add_site("biurowiec_sklepienie", [_outline_at(Vector2(-1041.0, -1160.0))])


## The plainer office behind the reconstructed frontage wraps a single glazed atrium.
func _build_biurowiec_sklepienie(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_front(Vector2(-1012.6, -1143.3), Vector2(-1047.2, -1127.5))
	var shell := _lpoly([
		[0.0, 0.0], [38.0, 0.0], [41.2, 2.1], [42.0, 6.7],
		[45.1, 24.3], [41.0, 24.5], [45.0, 54.6], [43.5, 58.4],
		[39.9, 61.1], [9.2, 64.9], [5.2, 62.9], [2.8, 59.9],
		[-1.6, 26.3], [1.3, 26.0], [-0.2, 12.7], [1.5, 8.1], [0.0, 8.5],
	])
	_prism(shell, _g - 0.9, _g + 16.3, THEATRE_OFFICE_WALL, Color.TRANSPARENT)
	_prism(_lpoly([[-7.9, -1.0], [-0.1, -2.0], [0.45, 8.3], [-7.4, 8.4]]),
			_g - 0.9, _g + 15.8, THEATRE_OFFICE_WALL, THEATRE_OFFICE_SKIRT)
	var curb := _ring_out(shell, -3.0)
	_frustum(shell, _g + 16.3, curb, _g + 22.5, THEATRE_OFFICE_SKIRT, THEATRE_OFFICE_DECK)
	_lbox(20.2, 33.7, 8.15, 19.0, _g + 22.5, _g + 23.0, Color("#b0ada3"))
	_lbox(21.0, 12.9, 6.1, 1.0, _g + 22.5, _g + 23.7, Color("#878a88"))
	_lbox(21.2, 54.8, 5.9, 1.0, _g + 22.5, _g + 23.9, Color("#898e90"))
	_lbox(9.5, 42.1, 1.15, 9.0, _g + 22.5, _g + 23.6, Color("#777c80"))
	_theatre_office_barrel()
	_theatre_office_fronts(shell)
	_collide(raw)


## Eight large facets describe the shallow barrel; its two pale ends close the section.
func _theatre_office_barrel() -> void:
	var springs := PackedVector3Array()
	var long_axis := Vector3(_b.x, 0.0, _b.y)
	for k in range(9):
		var angle := PI * float(k) / 8.0
		var cross := 20.2 - 8.0 * cos(angle)
		var p := _w(cross, 14.85)
		springs.append(Vector3(p.x, _g + 23.0 + 3.8 * sin(angle), p.y))
	var span := long_axis * 37.7
	var end_centre := springs[0].lerp(springs[8], 0.5)
	var roof_uv := Vector2(-1.0, -1.0)
	var end_wall := Color("#a7b3b9")
	for k in range(8):
		var a := springs[k]
		var b := springs[k + 1]
		var normal := (b - a).cross(span).normalized()
		_mode = M_GLASS_ROOF + 0.75  # Dim cool glass; the atrium glazing carries the office schedule.
		_quad(a, b, b + span, a + span, normal if normal.y > 0.0 else -normal,
				THEATRE_OFFICE_VAULT)
		_mode = M_STONE
		_tri(end_centre, a, b, -long_axis, end_wall, roof_uv, roof_uv, roof_uv, -1.0)
		_tri(end_centre + span, a + span, b + span, long_axis, end_wall, roof_uv, roof_uv, roof_uv, -1.0)


## The square front retains the stone arched base, with lighter office bands behind it.
func _theatre_office_fronts(shell: PackedVector2Array) -> void:
	# The atrium spring sits on a half-metre upstand. Its office light follows the floor schedule.
	var atrium := _rect(20.2, 33.7, 8.15, 19.0)
	for edge: int in [0, 2]:
		var a := atrium[edge]
		var b := atrium[(edge + 1) % atrium.size()]
		var width := kit_front_out(a, b, _out(atrium, a, b))
		kit_night("office_rows", 26.8)
		kit_panes(_spread(0.46, width - 0.46, 8), [_g + 22.63], 1.61, 0.29,
				THEATRE_OFFICE_VAULT.lightened(0.22))

	var width := kit_front_out(shell[0], shell[1], _out(shell, shell[0], shell[1]))
	kit_night("office_rows", 16.3)
	var bays := kit_rhythm(1.25, width - 1.15, [1, 1, 1, 1.15, 1.15, 1, 1, 1])
	for u: float in bays:
		kit_tenement_window(u, _g + 5.43, 2.02, 0.76, THEATRE_OFFICE_FRAME,
				THEATRE_OFFICE_ACCENT, Head.LINTEL, THEATRE_OFFICE_GLASS, Bars.CROSS)
	kit_casements(bays, [_g + 9.01, _g + 12.53], 1.89, 0.72, THEATRE_OFFICE_FRAME,
			THEATRE_OFFICE_GLASS, Bars.CROSS, true, THEATRE_OFFICE_ACCENT)
	var arcade := kit_rhythm(1.05, width - 1.1, [1, 1.15, 1, 1, 1.15, 1, 1, 1])
	for i in arcade.size():
		var u: float = arcade[i]
		if i in [2, 3, 4]:
			kit_gateway(u, _g + 0.10, 2.75, 0.92, THEATRE_OFFICE_ACCENT)
			kit_lobby(u - 0.77, u + 0.77, 2.65, Color("#c7aa80"), true)
		else:
			kit_tenement_window(u, _g + 0.66, 2.15, 0.87, THEATRE_OFFICE_FRAME,
					THEATRE_OFFICE_ACCENT, Head.ARCH, THEATRE_OFFICE_GLASS, Bars.CROSS)
	kit_canopy(arcade[3], _g + 4.60, 3.35, 0.78, THEATRE_OFFICE_ACCENT, THEATRE_OFFICE_WALL)
	kit_shade(0.09, width - 0.09, _g + 16.27, 0.27, THEATRE_OFFICE_WALL)
	kit_ledge(0.10, width - 0.10, _g + 4.90, 0.17, THEATRE_OFFICE_ACCENT)
	for u: float in [bays[1], bays[3], bays[5]]:
		kit_dormer(_w(u, -1.62), _b, _g + 19.53, THEATRE_OFFICE_SKIRT,
				THEATRE_OFFICE_ACCENT, THEATRE_OFFICE_GLASS)

	# Each long run stops at a return or a blind joint. The curved ends get taller narrow sashes.
	var runs := {3: [1, 1, 1, 1, 1], 5: [1, 1, 1, 1, 1, 1, 1, 1],
		8: [1.2, 1, 1, 1, 1, 1, 1, 1, 1.2], 11: [1, 1, 1, 1, 1, 1, 1, 1, 1],
		13: [1, 1, 1, 1]}
	for edge: int in runs:
		var a := shell[edge]
		var b := shell[(edge + 1) % shell.size()]
		width = kit_front_out(a, b, _out(shell, a, b))
		kit_night("office_rows", 16.3)
		var modules := kit_rhythm(0.65, width - 0.65, runs[edge])
		var pane_width: float = (width - 1.3) / modules.size() * 0.69
		kit_panes(modules, [_g + 1.05, _g + 4.68, _g + 8.29, _g + 11.91],
				pane_width, 2.03, THEATRE_OFFICE_GLASS)
		kit_shade(0.12, width - 0.12, _g + 16.23, 0.22, THEATRE_OFFICE_WALL)
	for edge: int in [1, 2, 6, 7, 9, 10]:
		var a := shell[edge]
		var b := shell[edge + 1]
		width = kit_front_out(a, b, _out(shell, a, b))
		kit_night("office_rows", 16.3)
		kit_casements(kit_rhythm(0.28, width - 0.28, [1]), [_g + 1.05, _g + 4.68,
			_g + 8.29, _g + 11.91], 2.03, width * 0.26, THEATRE_OFFICE_FRAME,
			THEATRE_OFFICE_GLASS, Bars.NONE, false)


func _find_zus_senatorska() -> void:
	# These five parts straddle the two courts. The surrounding palace and houses keep
	# their own roofs, including the stretch of the eastern ridge beyond the party wall.
	var parts: Array[PackedVector2Array] = []
	for at: Vector2 in [
		Vector2(-887.0, -1325.0), Vector2(-877.0, -1317.0), Vector2(-869.0, -1313.0),
		Vector2(-860.0, -1308.0), Vector2(-848.0, -1300.0),
	]:
		var ring := _outline_at(at)
		if ring.is_empty():
			return
		parts.append(ring)
	_add_site("zus_senatorska", parts)


func _build_zus_senatorska(site: Dictionary) -> void:
	var parts: Array = site["zone"]
	var west: PackedVector2Array = parts[0]
	var spine: PackedVector2Array = parts[2]
	var street: PackedVector2Array = parts[4]
	_g = _ground_under(street)
	_mode = M_STONE
	var paving := _g
	var west_wall := _g + 15.4
	_prism(west, minf(_ground_under(west), paving) - 0.9, west_wall,
			ZUS_SENATORSKA_WALL, ZUS_SENATORSKA_TILE.darkened(0.12))
	kit_front(Vector2(-904.3, -1309.5), Vector2(-881.9, -1341.7))
	_hip(19.75, 6.55, 30.50, 7.0, west_wall, 6.5, ZUS_SENATORSKA_TILE)
	_hip(-12.65, 6.55, 2.18, 4.67, west_wall, 3.7, ZUS_SENATORSKA_TILE)
	_hip(52.4, 6.4, 2.05, 4.75, west_wall, 3.7, ZUS_SENATORSKA_TILE)
	kit_night("office_rows", 21.9)
	for u: float in _spread(-7.2, 47.0, 11):
		kit_dormer(_w(u, 11.1), _b, west_wall + 2.43, ZUS_SENATORSKA_TILE.darkened(0.24),
				ZUS_SENATORSKA_ACCENT, ZUS_SENATORSKA_GLASS)
	_zus_park_front(west)

	var upper := PackedVector2Array([spine[1], spine[2], spine[5], spine[6]])
	var base := _ring_out(upper, -0.7)
	_prism(base, minf(_ground_under(upper), paving) - 0.9, paving + 3.1,
			ZUS_SENATORSKA_WALL.darkened(0.20), Color.TRANSPARENT)
	_prism(upper, paving + 3.1, paving + 21.1, ZUS_SENATORSKA_WALL, ZUS_SENATORSKA_DECK)
	_soffit(upper, paving + 3.1, ZUS_SENATORSKA_WALL)
	_zus_inner_faces(upper, 3.75, 21.1, 0)

	_zus_court_link(parts[1], paving, 13.7, 0.43)
	_zus_court_link(parts[3], paving, 13.4, 0.56)
	var street_eave := paving + 15.2
	_prism(street, paving - 0.9, street_eave, ZUS_SENATORSKA_WALL, ZUS_SENATORSKA_TILE)
	kit_front(street[1], street[3])
	# The divided street roof ends at the party walls. A gable keeps the adjacent ridge continuous.
	_gable(0.5, 24.4, 7.3, 7.2, street_eave, 6.4,
			ZUS_SENATORSKA_WALL, ZUS_SENATORSKA_TILE)
	kit_night("office_rows", 21.6)
	for u: float in _spread(2.0, 23.0, 4):
		kit_dormer(_w(u, 10.9), _b, street_eave + 3.2, ZUS_SENATORSKA_TILE.darkened(0.27),
				ZUS_SENATORSKA_ACCENT, ZUS_SENATORSKA_GLASS)
	_zus_street_front(street)
	for ring: PackedVector2Array in [west, base, street]:
		_collide(ring)


## The links occupy the south part of their mapped outlines, between the two open courts.
func _zus_court_link(raw: PackedVector2Array, ground: float, top: float, length: float) -> void:
	var a := raw[0]
	var b := raw[1]
	var c := raw[2]
	var d := raw[3]
	if a.distance_to(b) > b.distance_to(c):
		a = raw[3]
		b = raw[0]
		c = raw[1]
		d = raw[2]
	var outer_a := a + (a - b).normalized() * 0.25
	var outer_b := b + (b - a).normalized() * 0.25
	var end_a := outer_a.lerp(d + (d - c).normalized() * 0.25, length)
	var end_b := outer_b.lerp(c + (c - d).normalized() * 0.25, length)
	var link := PackedVector2Array([outer_a, outer_b, end_b, end_a])
	_prism(link, minf(_ground_under(link), ground) - 0.9, ground + top,
			ZUS_SENATORSKA_WALL, ZUS_SENATORSKA_DECK)
	_zus_inner_faces(link, 1.45, top, -1)
	_collide(link)


## Pavilions at the park ends interrupt the long run of windows over the sloping base.
func _zus_park_front(ring: PackedVector2Array) -> void:
	var rhythms := {7: [1.2, 1, 1], 9: [1, 1, 1, 1.1, 1, 1, 1, 1, 1.1, 1], 11: [1, 1, 1.2]}
	for edge: int in rhythms:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 15.4)
		var bays := kit_rhythm(0.35, width - 0.35, rhythms[edge])
		kit_casements(bays, [_g + 5.18, _g + 8.93],
				1.73, 0.61, ZUS_SENATORSKA_FRAME, ZUS_SENATORSKA_GLASS, Bars.MULLION, false)
		kit_panes(bays, [_g + 1.45, _g + 12.5], 1.22, 1.73, ZUS_SENATORSKA_GLASS)
		kit_shade(0.08, width - 0.08, _g + 15.34, 0.28, ZUS_SENATORSKA_WALL)
		kit_shade(0.08, width - 0.08, _g + 4.37, 0.25, ZUS_SENATORSKA_ACCENT)
	var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	kit_night("office_rows", 15.4)
	kit_panes(_spread(0.5, width - 0.5, 7), [_g + 4.91, _g + 8.65, _g + 12.43],
			1.12, 1.79, ZUS_SENATORSKA_GLASS)


## The narrow street range has a central arch, with pale heads on the tall middle row.
func _zus_street_front(ring: PackedVector2Array) -> void:
	for edge: int in [1, 2]:
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 15.2)
		var rhythm := [1, 1, 1, 1.05] if edge == 1 else [1.3, 1.05, 1, 1, 1]
		var bays := kit_rhythm(0.45, width - 0.45, rhythm)
		var door := 0 if edge == 2 else -1
		for i in bays.size():
			var u: float = bays[i]
			if i == door:
				kit_gateway(u, _g + 0.08, 2.58, 0.91, ZUS_SENATORSKA_ACCENT)
				kit_lobby(u - 0.76, u + 0.76, 2.47, Color("#c5aa83"), true)
			else:
				kit_casement(u, _g + 0.98, 1.92, 0.56, ZUS_SENATORSKA_FRAME,
						ZUS_SENATORSKA_GLASS, Bars.CROSS, true)
			kit_tenement_window(u, _g + 4.86, 2.15, 0.59, ZUS_SENATORSKA_FRAME,
					ZUS_SENATORSKA_ACCENT, Head.LINTEL, ZUS_SENATORSKA_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 8.63, _g + 12.12], 1.72, 0.57, ZUS_SENATORSKA_FRAME,
				ZUS_SENATORSKA_GLASS, Bars.CROSS, false)
		kit_shade(0.09, width - 0.09, _g + 15.16, 0.31, ZUS_SENATORSKA_WALL)
		kit_shade(0.09, width - 0.09, _g + 4.18, 0.15, ZUS_SENATORSKA_ACCENT)


## Sparse punched glazing faces both courts. The spine's exposed end has a lit stair bay.
func _zus_inner_faces(ring: PackedVector2Array, low: float, top: float, stair: int) -> void:
	var rows: Array = []
	for y: float in [low, low + 3.45, low + 6.9, low + 10.35, low + 13.8]:
		if y + 1.50 < top - 0.35:
			rows.append(_g + y)
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", top)
		var count := maxi(2, roundi(width / 3.1))
		if edge == stair:
			kit_panes([width * 0.23, width * 0.77], rows, 1.12, 1.46, ZUS_SENATORSKA_GLASS)
			kit_stair_strip(width * 0.50, _g + low, _g + top - 1.02, 0.54,
					ZUS_SENATORSKA_ACCENT, ZUS_SENATORSKA_GLASS, 3.45)
		else:
			kit_panes(_spread(0.5, width - 0.5, count), rows, 1.12, 1.46, ZUS_SENATORSKA_GLASS)


# The palace at the west end of the Saxon Axis. See the palac_lubomirskich spec.
const LUBOMIRSKICH_ORIGIN := Vector2(-1535.0, -602.0)
const LUBOMIRSKICH_AXIS := Vector2(0.241, 0.9705)
const LUBOMIRSKICH_WALL := Color("#dcd5c7")
const LUBOMIRSKICH_TRIM := Color("#93877b")
const LUBOMIRSKICH_SASH := Color("#faf7ee")
const LUBOMIRSKICH_GLASS := Color("#58666c")
const LUBOMIRSKICH_COPPER := Color("#86bd9d")
const LUBOMIRSKICH_SLATE := Color("#62646a")


func _build_palac_lubomirskich(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(LUBOMIRSKICH_ORIGIN, LUBOMIRSKICH_ORIGIN + LUBOMIRSKICH_AXIS)
	# The rounded ends of both shallow projections are simplified to two chamfers each.
	var body := _lpoly([
		[-33.5, 1.35], [-27.2, 1.35], [-26.6, -0.4], [-25.4, -1.1],
		[-16.0, -1.1], [-15.1, -1.55], [-15.1, 1.35], [13.6, 1.35],
		[13.6, -1.55], [14.3, -1.55], [14.3, -1.1], [24.2, -1.1],
		[25.3, -0.4], [25.9, 1.35], [31.8, 1.35], [31.8, 17.1],
		[12.9, 17.1], [12.9, 14.55], [-13.9, 14.55], [-13.9, 17.1],
		[-33.5, 17.1],
	])
	var eave := _g + 13.0
	for edge in body.size():
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		if edge in [3, 6, 10]:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, _g - 0.8, eave, _out(body, a, b), LUBOMIRSKICH_WALL)
		_flood = false
	_collide(body)

	var north_return := _lpoly([
		[-27.2, 1.35], [-26.6, -0.4], [-25.4, -1.1], [-16.0, -1.1],
		[-15.1, -1.55], [-15.1, 1.35],
	])
	var south_return := _lpoly([
		[13.6, 1.35], [13.6, -1.55], [14.3, -1.55], [14.3, -1.1],
		[24.2, -1.1], [25.3, -0.4], [25.9, 1.35],
	])
	_cap(north_return, eave, LUBOMIRSKICH_COPPER)
	_cap(south_return, eave, LUBOMIRSKICH_COPPER)

	_lubomirskich_hip(eave)
	# The larger chimney stacks interrupt the roof silhouette. The narrower vents are roof detail.
	for at: Vector2 in [Vector2(-24.0, 9.0), Vector2(-13.0, 10.8), Vector2(-4.3, 10.9),
			Vector2(5.5, 11.0), Vector2(14.2, 10.9), Vector2(24.0, 6.3)]:
		var roof_y := eave + 3.8 * (1.0 - absf(at.y - 9.23) / 7.88)
		_lbox(at.x, at.y, 0.6, 0.48, roof_y - 0.45, roof_y + 0.8,
				LUBOMIRSKICH_SLATE, M_STONE, LUBOMIRSKICH_SLATE.lightened(0.12))
	# Both slabs run back into the body, leaving the arcade and colonnade open at their sides.
	_lbox(-0.75, -1.81, 14.35, 3.34, _g + 5.28, _g + 5.5,
			LUBOMIRSKICH_WALL, M_STONE, LUBOMIRSKICH_SLATE)
	_lbox(-0.75, -1.81, 14.35, 3.34, _g + 13.0, _g + 14.5,
			LUBOMIRSKICH_WALL, M_STONE, LUBOMIRSKICH_SLATE)
	for at: Vector2 in [Vector2(-19.0, 7.1), Vector2(20.4, 10.7)]:
		var roof_y := eave + 3.8 * (1.0 - absf(at.y - 9.23) / 7.88)
		kit_chimney(at.x, at.y, roof_y - 0.06, 0.46, LUBOMIRSKICH_SLATE, 0.42)
	_lubomirskich_gallery(body)
	# The short angled pieces between the window groups are blind stone returns.
	var rhythms := {
		0: [1, 0.9], 3: [1.1, 1.1, 1, 1], 10: [1.1, 1.1, 1, 1], 13: [1, 0.9],
		14: [1, 1, 1.15, 1, 1], 15: [1, 1, 1, 1, 1, 1],
		17: [1, 1, 1, 1, 1, 1, 1], 19: [1, 1, 1, 1, 1, 1],
		20: [1, 1, 1.15, 1, 1],
	}
	for edge: int in rhythms:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("public_dark", 13.0)
		var bays := kit_rhythm(0.26, width - 0.26, rhythms[edge])
		for i in bays.size():
			var head := Head.GABLE if i % 2 == 0 else Head.HOOD
			kit_tenement_window(bays[i], _g + 5.42, 2.78, 0.62, LUBOMIRSKICH_SASH,
					LUBOMIRSKICH_TRIM, head, LUBOMIRSKICH_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 1.43], 2.36, 0.53, LUBOMIRSKICH_SASH,
				LUBOMIRSKICH_GLASS, Bars.CROSS, false)
		kit_casements(bays, [_g + 10.55], 0.98, 0.44, LUBOMIRSKICH_SASH,
				LUBOMIRSKICH_GLASS, Bars.MULLION, false)
		for y: float in [4.94, 9.78, 12.76]:
			kit_shade(0.02, width - 0.02, _g + y, 0.17, LUBOMIRSKICH_WALL)


## The arcade's spandrels sit on stone piers with clear openings down to the court.
func _lubomirskich_gallery(body: PackedVector2Array) -> void:
	kit_flood(FLOOD_CREAM)
	var first := -14.70
	var last := 13.20
	var step := (last - first) / 9.0
	var stone := LUBOMIRSKICH_WALL.darkened(0.09)
	kit_colonnade(first, last, 10, -4.55, _g + 5.5, _g + 13.0, stone, 0.32, Order.CORINTHIAN)
	for i in 10:
		var u := first + step * i
		_lbox(u, -4.55, 0.38, 0.42, _g - 0.15, _g + 5.28, stone)
		_collide(_rect(u, -4.55, 0.38, 0.42))
	for i in 9:
		var u := first + step * i
		_arch(u + 0.38, u + step - 0.38, -4.97, _g + 3.55, _g + 5.28, stone)
	_flood = false
	var width := kit_front_out(body[6], body[7], _out(body, body[6], body[7]))
	kit_night("public_dark", 13.0)
	var bays := kit_rhythm(0.48, width - 0.48, [1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, [_g + 6.32], 3.47, 0.64, LUBOMIRSKICH_SASH,
			LUBOMIRSKICH_GLASS, Bars.CROSS, true)
	kit_casements(bays, [_g + 10.98], 0.90, 0.45, LUBOMIRSKICH_SASH,
			LUBOMIRSKICH_GLASS, Bars.MULLION, false)
	kit_casements(bays, [_g + 0.9], 2.86, 0.60, LUBOMIRSKICH_SASH,
			LUBOMIRSKICH_GLASS, Bars.MULLION, false, Color.TRANSPARENT, [Vector2i(4, 0)])
	var door: float = bays[4]
	kit_gateway(door, _g + 0.1, 3.25, 0.98, LUBOMIRSKICH_TRIM)
	kit_lobby(door - 0.85, door + 0.85, 3.06, Color("#97816b"))


## The four copper slopes share one ridge. The west slope follows the centre setback.
func _lubomirskich_hip(eave: float) -> void:
	var facets := [
		[[-33.5, 1.35], [-25.55, 9.23], [-33.5, 17.1]],
		[[-33.5, 1.35], [31.8, 1.35], [23.85, 9.23], [-25.55, 9.23]],
		[[31.8, 1.35], [31.8, 17.1], [23.85, 9.23]],
		[[-33.5, 17.1], [-13.9, 17.1], [-13.9, 14.55], [12.9, 14.55],
			[12.9, 17.1], [31.8, 17.1], [23.85, 9.23], [-25.55, 9.23]],
	]
	for facet: Array in facets:
		var plan := _lpoly(facet)
		var corners := PackedVector3Array()
		for i in plan.size():
			var v: float = facet[i][1]
			var rise := 3.8 * (1.0 - absf(v - 9.23) / 7.88)
			corners.append(Vector3(plan[i].x, eave + rise, plan[i].y))
		var triangles := Geometry2D.triangulate_polygon(plan)
		for i in range(0, triangles.size(), 3):
			var a := corners[triangles[i]]
			var b := corners[triangles[i + 1]]
			var c := corners[triangles[i + 2]]
			var normal := (b - a).cross(c - a).normalized()
			_tri(a, b, c, normal if normal.y > 0.0 else -normal, LUBOMIRSKICH_COPPER,
					-Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0)
	# Close the small strip of wall where the west eave steps inward up the slope.
	var north_outer := _w(-13.9, 17.1)
	var north_inner := _w(-13.9, 14.55)
	var south_inner := _w(12.9, 14.55)
	var south_outer := _w(12.9, 17.1)
	var step_y := eave + 3.8 * (1.0 - (14.55 - 9.23) / 7.88)
	_wall(north_inner, south_inner, eave, step_y, _b, LUBOMIRSKICH_WALL)
	_tri(Vector3(north_outer.x, eave, north_outer.y), Vector3(north_inner.x, eave, north_inner.y),
			Vector3(north_inner.x, step_y, north_inner.y), Vector3(_a.x, 0, _a.y), LUBOMIRSKICH_WALL,
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, step_y - _g)
	_tri(Vector3(south_outer.x, eave, south_outer.y), Vector3(south_inner.x, eave, south_inner.y),
			Vector3(south_inner.x, step_y, south_inner.y), -Vector3(_a.x, 0, _a.y), LUBOMIRSKICH_WALL,
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, step_y - _g)


# Krakowskie Przedmieście 87/89. The named map outlines claim both LoD2 runs.
# The drawn plans keep the main facade lines and share the two party-wall corners.
const KP_PARTY_WEST := Vector2(-760.1, -1429.4)
const KP_PARTY_EAST := Vector2(-735.3, -1426.9)
const JOHNA_WALL := Color("#c7bda6")
const JOHNA_TRIM := Color("#e5d7b8")
const JOHNA_FRAME := Color("#f4f0e5")
const JOHNA_MANSARD := Color("#6f3d33")
const JOHNA_HIP := Color("#7f4a3b")
const PRAZMOWSKICH_WALL := Color("#d8c498")
const PRAZMOWSKICH_TRIM := Color("#a78b66")
const PRAZMOWSKICH_FRAME := Color("#f5f0df")
const PRAZMOWSKICH_TILE := Color("#c05a34")
const PRAZMOWSKICH_COURT_TILE := Color("#b4502e")
const KP_SHOP_GLASS := Color("#786a54")
const KP87_89_IRON := Color("#49453f")
const JOHNA_CANOPY := Color("#425846")
const PRAZMOWSKICH_CREST := Color("#eadbb8")
const KP_ROOF_UV := Vector2(-1, -1)
## Krakowskie Przedmieście 79, from the square and Miodowa photos (spec kamienica_roeslera).
const ROESLER_WALL := Color("#d68078")  # pink, not brick red (2026-12-24, the 3D view in sun)
const ROESLER_TRIM := Color("#d9c3a2")
const ROESLER_FRAME := Color("#544b42")
const ROESLER_ZINC := Color("#7d8288")  # the grey zinc and slate entries in the Old Town TILES palette
const ROESLER_SLATE := Color("#6a6f75")
const ROESLER_SHOP_GLASS := Color("#665542")


## The high corner house and its low Miodowa wing share the two shoulder vertices.
func _build_kamienica_roeslera(site: Dictionary) -> void:
	var shoulder_n := Vector2(-744.9, -1372.5)
	var shoulder_s := Vector2(-746.0, -1363.7)
	var house := PackedVector2Array([
		Vector2(-746.2, -1381.8), Vector2(-731.9, -1380.1),
		Vector2(-726.6, -1347.6), Vector2(-747.9, -1350.0),
		Vector2(-746.2, -1360.0), Vector2(-742.7, -1359.8), shoulder_s, shoulder_n,
	])
	var wing := PackedVector2Array([
		Vector2(-762.2, -1384.1), shoulder_n, shoulder_s, Vector2(-764.7, -1378.9),
	])
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var house_eave := _g + 19.6
	var wing_eave := _g + 13.8
	_prism(house, _g - 0.85, _g + 4.9, ROESLER_WALL.darkened(0.13), Color.TRANSPARENT)
	_prism(house, _g + 4.9, house_eave, ROESLER_WALL, Color.TRANSPARENT)
	for edge: int in [0, 2, 3]:
		var a := wing[edge]
		var b := wing[(edge + 1) % wing.size()]
		_wall(a, b, _g - 0.85, wing_eave, _out(wing, a, b), ROESLER_WALL)
	_roesler_roof(house, house_eave)
	_roesler_wing_roof(wing, wing_eave)

	kit_ledge_ring(house, _g - 0.06, 0.58, ROESLER_TRIM.darkened(0.39), 0.09)
	kit_ledge_ring(house, _g + 4.7, 0.23, ROESLER_TRIM, 0.12)
	kit_ledge_ring(house, _g + 15.06, 0.15, ROESLER_TRIM.darkened(0.10), 0.08)
	kit_cornice_ring(house, house_eave - 0.32, ROESLER_TRIM, 0.32, 0.29)
	for edge: int in [1, 2, 3]:
		var a := house[edge]
		var b := house[edge + 1]
		_roesler_street(kit_front_out(a, b, _out(house, a, b)), edge)
	_roesler_court(house, wing_eave)
	_roesler_wing_fronts(wing, wing_eave)
	_collide(kit_ccw(PackedVector2Array([
		house[0], house[1], house[2], house[3], house[4], house[5],
		shoulder_s, wing[3], wing[0], shoulder_n,
	])))


## The long zinc ridge runs to the north gable. The short cross ridge and the west valley
## use the same vertices as the street pitches and close the roof over the notched return.
func _roesler_roof(house: PackedVector2Array, eave: float) -> void:
	var nw := _kp_vertex(house[0], eave)
	var ne := _kp_vertex(house[1], eave)
	var se := _kp_vertex(house[2], eave)
	var sw := _kp_vertex(house[3], eave)
	var return_end := _kp_vertex(house[4], eave)
	var valley := _kp_vertex(house[5], eave)
	var shoulder_s := _kp_vertex(house[6], eave)
	var shoulder_n := _kp_vertex(house[7], eave)
	var north := nw.lerp(ne, 0.52) + Vector3.UP * 2.9
	var join := north + (se - ne) * 0.76
	var west := join + (sw - se) * 0.32
	var east_slope: Array[Vector3] = [ne, se, join, north]
	var south_slope: Array[Vector3] = [se, sw, west, join]
	_kp_roof_face(east_slope, ROESLER_ZINC)
	_kp_roof_face(south_slope, ROESLER_ZINC)
	_kp_roof_face([sw, return_end, west], ROESLER_SLATE)
	_kp_roof_face([return_end, valley, join, west], ROESLER_SLATE)
	_kp_roof_face([join, north, nw, shoulder_n, shoulder_s, valley], ROESLER_ZINC)
	var outward := _out(house, house[0], house[1])
	_tri(nw, ne, north, Vector3(outward.x, 0, outward.y), ROESLER_TRIM,
			KP_ROOF_UV, KP_ROOF_UV, KP_ROOF_UV, -1.0)
	# The near-flat zinc slopes use low rooflights laid into the pitch.
	_roesler_zinc_pitch(east_slope, [0.10, 0.19, 0.28, 0.39, 0.50, 0.61, 0.72, 0.84, 0.94], 19)
	_roesler_zinc_pitch(south_slope, [0.27, 0.41, 0.55, 0.69], 11)
	_roesler_rear_rooflights(nw, shoulder_n, north, join)
	# Zinc flashing along the two rake edges of the party gable, within this house's pitch.
	var flashing := Vector3.UP * 0.025
	_kp_roof_face([ne + flashing, north + flashing, north.lerp(join, 0.027) + flashing,
			ne.lerp(se, 0.027) + flashing], ROESLER_SLATE)
	_kp_roof_face([north + flashing, nw + flashing, nw.lerp(join, 0.027) + flashing,
			north.lerp(join, 0.027) + flashing], ROESLER_SLATE)
	kit_front(house[1], house[2])
	for stack: Vector3 in [north.lerp(join, 0.09), north.lerp(join, 0.68), join.lerp(west, 0.76)]:
		var local := Vector2(stack.x, stack.z) - _o
		kit_chimney(local.dot(_a), local.dot(_b), stack.y - 0.62, 1.56, ROESLER_TRIM, 1.05)


## The wing has a low hip at the palace end and finishes against the tall wall at the shoulder.
func _roesler_wing_roof(wing: PackedVector2Array, eave: float) -> void:
	var nw := _kp_vertex(wing[0], eave)
	var ne := _kp_vertex(wing[1], eave)
	var se := _kp_vertex(wing[2], eave)
	var sw := _kp_vertex(wing[3], eave)
	var join := ne.lerp(se, 0.5) + Vector3.UP * 1.7
	var hip := nw.lerp(sw, 0.5).lerp(ne.lerp(se, 0.5), 0.13) + Vector3.UP * 1.7
	_kp_roof_face([nw, ne, join, hip], ROESLER_SLATE)
	_kp_roof_face([se, sw, hip, join], ROESLER_ZINC)
	_kp_roof_face([sw, nw, hip], ROESLER_SLATE)
	kit_front(wing[0], wing[1])
	var stack := hip.lerp(join, 0.67)
	var local := Vector2(stack.x, stack.z) - _o
	kit_chimney(local.dot(_a), local.dot(_b), stack.y - 0.65, 1.23, ROESLER_TRIM, 0.78)


## Standing seams and rooflights share the plane of the zinc pitch. Corners are interpolated
## between its eave and ridge with a small offset, so the glazing stays above the zinc on all sides.
func _roesler_zinc_pitch(pitch: Array[Vector3], lights: Array, seam_count: int) -> void:
	var width := pitch[0].distance_to(pitch[1])
	var seam := 0.031 / width
	for u: float in _spread(0.06, 0.96, seam_count):
		_roesler_zinc_panel(pitch, Rect2(u - seam, 0.018, seam * 2.0, 0.922),
				0.029, ROESLER_SLATE.lightened(0.04))
	for u: float in lights:
		_roesler_rooflight(pitch, Rect2(u - 0.56 / width, 0.20, 1.12 / width, 0.18))


## The west pitch fans around the shoulder. Set rooflights out in metres along the eave
## and lift their four corners onto the supporting roof triangle.
func _roesler_rear_rooflights(nw: Vector3, shoulder: Vector3, north: Vector3, join: Vector3) -> void:
	var along := (shoulder - nw).normalized()
	var inward := Vector3.UP.cross(along)
	for seat: Vector2 in [Vector2(0.18, 1.75), Vector2(0.60, 0.91), Vector2(0.83, 1.15)]:
		var plane := Plane(join, north, nw) if seat.x < 0.3 else Plane(join, nw, shoulder)
		var centre := nw.lerp(shoulder, seat.x) + inward * seat.y
		var patch: Array[Vector3] = []
		for corner: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
			var point := centre + along * corner.x + inward * corner.y
			point.y -= plane.distance_to(point) / plane.normal.y
			patch.append(point)
		_roesler_rooflight(patch, Rect2(0, 0, 1, 1))


func _roesler_rooflight(pitch: Array[Vector3], frame: Rect2) -> void:
	var inset := frame.size * Vector2(0.125, 0.10)
	_roesler_zinc_panel(pitch, frame, 0.057, PAL_ALUMINIUM.darkened(0.2))
	_roesler_zinc_panel(pitch, Rect2(frame.position + inset, frame.size - inset * 2.0), 0.087, PAL_GLASS_DARK)


## Rect x follows the eave and rect y runs up the pitch, both as fractions of the face.
func _roesler_zinc_panel(pitch: Array[Vector3], rect: Rect2, lift: float, colour: Color) -> void:
	var eave_left := pitch[0].lerp(pitch[1], rect.position.x)
	var eave_right := pitch[0].lerp(pitch[1], rect.end.x)
	var ridge_left := pitch[3].lerp(pitch[2], rect.position.x)
	var ridge_right := pitch[3].lerp(pitch[2], rect.end.x)
	var rise := Vector3.UP * lift
	_kp_roof_face([
		eave_left.lerp(ridge_left, rect.position.y) + rise, eave_right.lerp(ridge_right, rect.position.y) + rise,
		eave_right.lerp(ridge_right, rect.end.y) + rise, eave_left.lerp(ridge_left, rect.end.y) + rise,
	], colour)


func _roesler_street(width: float, edge: int) -> void:
	var weights := [1, 1, 1, 1, 1, 1, 1, 1, 1, 1] if edge == 1 else [1, 1, 1, 1, 1, 1, 1]
	if edge == 3:
		weights = [1, 1]
	var bays := kit_rhythm(0.37, width - 0.37, weights)
	kit_flat(6.0)
	kit_night("flats_warm")
	var half := 0.69 if edge == 1 else 0.59
	for i in bays.size():
		var u := bays[i]
		var head := Head.LINTEL
		if edge == 1 and i in [1, 2, 3, 6, 7, 8]:
			head = Head.GABLE if i in [1, 3, 6, 8] else Head.HOOD
		kit_tenement_window(u, _g + 5.62, 3.20, half, ROESLER_FRAME,
				ROESLER_TRIM, head, PAL_GLASS_NAVY, Bars.CROSS)
		kit_tenement_window(u, _g + 10.80, 2.73, half, ROESLER_FRAME,
				ROESLER_TRIM, Head.LINTEL, PAL_GLASS_NAVY, Bars.CROSS)
		if edge == 1 and i in [2, 7]:
			kit_balcony_run(u - 1.31, u + 1.31, _g + 5.50, Rail.SCREEN,
					ROESLER_FRAME.darkened(0.27), ROESLER_TRIM, 0.82)
	kit_casements(bays, [_g + 15.62], 2.24, half * 0.93, ROESLER_FRAME,
			PAL_GLASS_NAVY, Bars.CROSS, true, ROESLER_TRIM)
	kit_face(0.14)
	kit_lesenes(0.18, width - 0.18, _g + 18.91, _g + 19.27,
			roundi(width / 0.94), ROESLER_TRIM.darkened(0.16), 0.14)
	kit_face(0.0)
	if edge == 3:
		kit_casements([bays[1]], [_g + 1.18], 1.48, 0.44, ROESLER_FRAME,
				PAL_GLASS_DARK, Bars.MULLION, true, ROESLER_TRIM)
		return
	var shop_rhythm := [1, 1, 1.15, 1.15, 1, 1] if edge == 1 else [1, 1.25, 1]
	var shops := kit_rhythm(0.85, width - 0.85, shop_rhythm)
	var arch_half := 0.92 if edge == 1 else 0.83
	for u: float in shops:
		kit_gateway(u, _g + 0.19, 3.13, arch_half, ROESLER_TRIM)
		kit_lobby(u - arch_half + 0.11, u + arch_half - 0.11, 3.25, ROESLER_SHOP_GLASS, true)
		_kquad(u - 0.035, u + 0.035, _g + 0.26, _g + 3.24, 0.15, ROESLER_FRAME)
	for i in range(shops.size() - 1):
		var u := (shops[i] + shops[i + 1]) * 0.5
		kit_shopfront(u, _g + 0.57, _g + 2.93, 0.54, ROESLER_TRIM,
				ROESLER_SHOP_GLASS, ROESLER_TRIM.darkened(0.16))
	kit_shade(0.06, width - 0.06, _g + 4.68, 0.12, ROESLER_WALL)


## The walls behind the two ranges keep plain lit panes. Only the short shoulder above the
## wing gets panes on the joined edge, which is solid below the wing's ridge.
func _roesler_court(house: PackedVector2Array, wing_eave: float) -> void:
	for edge: int in [4, 5, 6, 7]:
		var a := house[edge]
		var b := house[(edge + 1) % house.size()]
		var width := kit_front_out(a, b, _out(house, a, b))
		kit_flat(6.0)
		kit_night("flats_warm")
		var levels := [_g + 5.9, _g + 10.9, _g + 15.8]
		if edge == 6:
			levels = [wing_eave + 2.20]
		kit_panes(_spread(1.18, width - 1.18, maxi(1, roundi(width / 3.5))), levels,
				0.95, 1.59, PAL_GLASS_DARK)


func _roesler_wing_fronts(wing: PackedVector2Array, eave: float) -> void:
	kit_cornice_ring(wing, eave - 0.23, ROESLER_TRIM.darkened(0.11), 0.23, 0.16)
	for edge: int in [0, 2]:
		var a := wing[edge]
		var b := wing[edge + 1]
		var width := kit_front_out(a, b, _out(wing, a, b))
		kit_flat(6.0)
		kit_night("flats_warm")
		if edge == 0:
			kit_panes(_spread(2.5, width - 2.5, 4), [_g + 5.38, _g + 9.42], 1.04, 1.74, PAL_GLASS_DARK)
			continue
		kit_ledge(0.09, width - 0.11, _g - 0.03, 0.56, ROESLER_TRIM.darkened(0.32), 0.09)
		kit_ledge(0.09, width - 0.11, _g + 4.33, 0.16, ROESLER_TRIM, 0.11)
		kit_ledge(0.09, width - 0.11, _g + 8.99, 0.14, ROESLER_TRIM, 0.09)
		var bays := kit_rhythm(0.35, width - 0.42, [1, 1, 1, 1])
		kit_casements(bays, [_g + 5.36, _g + 9.58], 1.99, 0.58, ROESLER_FRAME,
				PAL_GLASS_DARK, Bars.CROSS, true, ROESLER_TRIM)
		for u: float in bays:
			kit_gateway(u, _g + 0.21, 2.46, 0.78, ROESLER_TRIM.darkened(0.13))
			kit_panes([u], [_g + 0.53], 1.31, 1.98, PAL_GLASS_DARK, 0.084)


func _build_kamienica_johna(site: Dictionary) -> void:
	var ring := PackedVector2Array([
		Vector2(-756.1, -1440.1), Vector2(-735.5, -1438.0),
		KP_PARTY_EAST, KP_PARTY_WEST,
	])
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 14.0
	var break_y := _g + 17.6
	var ridge_y := _g + 21.3
	var roof_break := _ring_out(ring, -1.35)
	_prism(ring, _g - 0.85, _g + 4.75, JOHNA_WALL.darkened(0.06), Color.TRANSPARENT)
	_prism(ring, _g + 4.75, eave, JOHNA_WALL, Color.TRANSPARENT)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_kp_roof_face([
			_kp_vertex(ring[i], eave), _kp_vertex(ring[j], eave),
			_kp_vertex(roof_break[j], break_y), _kp_vertex(roof_break[i], break_y),
		], JOHNA_MANSARD)
	var west := roof_break[0].lerp(roof_break[3], 0.5)
	var east := roof_break[1].lerp(roof_break[2], 0.5)
	var ridge_w := _kp_vertex(west.lerp(east, 0.25), ridge_y)
	var ridge_e := _kp_vertex(west.lerp(east, 0.75), ridge_y)
	var nw := _kp_vertex(roof_break[0], break_y)
	var ne := _kp_vertex(roof_break[1], break_y)
	var se := _kp_vertex(roof_break[2], break_y)
	var sw := _kp_vertex(roof_break[3], break_y)
	_kp_roof_face([nw, ne, ridge_e, ridge_w], JOHNA_HIP)
	_kp_roof_face([ne, se, ridge_e], JOHNA_HIP)
	_kp_roof_face([se, sw, ridge_w, ridge_e], JOHNA_HIP)
	_kp_roof_face([sw, nw, ridge_w], JOHNA_HIP)
	_kp_ridge_cap(ridge_w, ridge_e, JOHNA_HIP)
	kit_front(ring[0], ring[1])
	for share: float in [0.16, 0.82]:
		var stack := ridge_w.lerp(ridge_e, share)
		var local := Vector2(stack.x, stack.z) - _o
		kit_chimney(local.dot(_a), local.dot(_b) - 0.25, ridge_y - 1.2, 2.55, JOHNA_TRIM, 1.45)
	var vent := ridge_w.lerp(ridge_e, 0.49)
	var vent_local := Vector2(vent.x, vent.z) - _o
	kit_chimney(vent_local.dot(_a), vent_local.dot(_b), ridge_y - 0.6, 0.97, JOHNA_TRIM, 0.64)

	kit_ledge_ring(ring, _g - 0.10, 0.65, JOHNA_WALL.darkened(0.19), 0.11)
	kit_cornice_ring(ring, eave - 0.27, JOHNA_TRIM, 0.27, 0.19)
	for edge: int in [0, 1, 3]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		_johna_street(width, edge)
		var positions: Array = [0.17, 0.335, 0.50, 0.665, 0.83] if edge == 0 else [0.31, 0.68]
		# On the steep skirt, the plane climbs 3.6 m in the 1.35 m parallel inset.
		for fraction: float in positions:
			var depth := 0.64
			kit_dormer(_w(width * fraction, -depth), out, eave + 3.6 * depth / 1.35,
					Color("#574840"), JOHNA_FRAME)
	_collide(ring)


func _build_kamienica_prazmowskich(site: Dictionary) -> void:
	var west_end := Vector2(-767.2, -1413.2)
	var west_court_end := Vector2(-755.0, -1411.0)
	var west_court_head := Vector2(-753.6, -1420.0)
	var east_court_head := Vector2(-745.9, -1419.0)
	var east_court_end := Vector2(-745.9, -1409.7)
	var east_end := Vector2(-734.1, -1407.0)
	var ring := PackedVector2Array([KP_PARTY_WEST, KP_PARTY_EAST, east_end,
		east_court_end, east_court_head, west_court_head, west_court_end, west_end])
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 15.3
	var ridge := _g + 22.1
	_prism(ring, _g - 0.85, _g + 4.14, PRAZMOWSKICH_WALL.darkened(0.08), Color.TRANSPARENT)
	_prism(ring, _g + 4.14, eave, PRAZMOWSKICH_WALL, Color.TRANSPARENT)
	# Each side ridge meets the cross ridge between its outer corner and the head of the court.
	# The two hips and two valleys use the same endpoints as the cross roof.
	var west_ridge := _kp_vertex(KP_PARTY_WEST.lerp(west_court_head, 0.53), ridge)
	var east_ridge := _kp_vertex(KP_PARTY_EAST.lerp(east_court_head, 0.52), ridge)
	var west_gable := _kp_vertex(west_end.lerp(west_court_end, 0.50), ridge)
	var east_gable := _kp_vertex(east_end.lerp(east_court_end, 0.50), ridge)
	var nw := _kp_vertex(KP_PARTY_WEST, eave)
	var ne := _kp_vertex(KP_PARTY_EAST, eave)
	var cw := _kp_vertex(west_court_head, eave)
	var ce := _kp_vertex(east_court_head, eave)
	_kp_roof_face([nw, ne, east_ridge, west_ridge], PRAZMOWSKICH_TILE)
	_kp_roof_face([ce, cw, west_ridge, east_ridge], PRAZMOWSKICH_COURT_TILE)
	_kp_ridge_cap(west_ridge, east_ridge, PRAZMOWSKICH_COURT_TILE)
	for wing: Array in [
		[nw, _kp_vertex(west_end, eave), _kp_vertex(west_court_end, eave), cw, west_gable, west_ridge],
		[ne, _kp_vertex(east_end, eave), _kp_vertex(east_court_end, eave), ce, east_gable, east_ridge],
	]:
		_kp_roof_face([wing[0], wing[1], wing[4], wing[5]], PRAZMOWSKICH_TILE)
		_kp_roof_face([wing[2], wing[3], wing[5], wing[4]], PRAZMOWSKICH_COURT_TILE)
		var a: Vector3 = wing[1]
		var b: Vector3 = wing[2]
		var out := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
		if out.z < 0.0:
			out = -out
		_tri(a, b, wing[4], out, PRAZMOWSKICH_WALL, KP_ROOF_UV, KP_ROOF_UV, KP_ROOF_UV, -1.0)
	_prazmowskich_roof_details(ring, [west_ridge, east_ridge, west_gable, east_gable], eave)
	kit_ledge_ring(ring, _g - 0.08, 0.59, PRAZMOWSKICH_TRIM.darkened(0.16), 0.11)
	kit_cornice_ring(ring, eave - 0.24, PRAZMOWSKICH_CREST, 0.24, 0.22)
	for edge: int in [1, 7]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_prazmowskich_street(width, eave, edge == 1)

	# The stair projection touches the court head and leaves the southern end of the court open.
	var width := kit_front(west_court_head, east_court_head)
	var stair := _rect(width * 0.5, 1.28, 2.75, 1.34)
	_prism(stair, _g - 0.85, _g + 11.8, PRAZMOWSKICH_WALL, Color("#625652"))
	kit_face(2.62)
	kit_night("flats_warm")
	kit_casements(kit_rhythm(width * 0.5 - 2.31, width * 0.5 + 2.31, [1, 1, 1, 1]),
			[_g + 1.2, _g + 4.5, _g + 7.8], 2.72, 0.46, PRAZMOWSKICH_FRAME,
			PAL_GLASS_DARK, Bars.MULLION, false)
	for edge: int in [3, 4, 5]:
		var a := ring[edge]
		var b := ring[edge + 1]
		var court_width := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(6.0)
		kit_night("flats_warm")
		# The stair screens the lower central court wall.
		var levels := [_g + 12.6] if edge == 4 else [_g + 2.0, _g + 5.4, _g + 9.1, _g + 12.6]
		kit_panes(_spread(1.23, court_width - 1.23, 3), levels, 1.03, 1.44, PAL_GLASS_DARK)
	_collide(stair)
	_collide(ring)


func _kp_vertex(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x, y, at.y)


## Follow the shared ridge and valley vertices even when the two eaves are skewed in plan.
func _kp_roof_face(points: Array[Vector3], tile: Color) -> void:
	for i in range(1, points.size() - 1):
		var normal := (points[i] - points[0]).cross(points[i + 1] - points[0]).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(points[0], points[i], points[i + 1], normal, tile,
				KP_ROOF_UV, KP_ROOF_UV, KP_ROOF_UV, -1.0)


## Clay ridge covering above the adjoining pitches.
func _kp_ridge_cap(a: Vector3, b: Vector3, tile: Color) -> void:
	var side := Vector3.UP.cross(b - a).normalized() * 0.14
	var seat := Vector3.DOWN * 0.30
	var roll := Vector3.UP * 0.11
	_kp_roof_face([a + side + seat, b + side + seat, b + roll, a + roll], tile.darkened(0.14))
	_kp_roof_face([a - side + seat, b - side + seat, b + roll, a + roll], tile.darkened(0.08))


func _johna_street(width: float, edge: int) -> void:
	var weights := [1, 1, 1, 1, 1] if edge == 0 else [1, 1, 1, 1]
	var bays := kit_rhythm(0.32, width - 0.32, weights)
	kit_flat(6.0)
	kit_night("flats_warm")
	var hw := 0.68 if edge == 0 else 0.56
	var base := JOHNA_WALL.darkened(0.06)
	kit_joints(0.05, width - 0.05, _g + 0.72, _g + 4.35, width, 0.62, base)
	kit_ledge(0.05, width - 0.05, _g + 4.75, 0.24, JOHNA_TRIM, 0.14)
	for u: float in bays:
		kit_tenement_window(u, _g + 5.63, 2.55, hw, JOHNA_FRAME,
				JOHNA_TRIM, Head.LINTEL, PAL_GLASS_DARK, Bars.TEE)
		kit_tenement_window(u, _g + 10.13, 2.01, hw * 0.94, JOHNA_FRAME,
				JOHNA_TRIM, Head.ARCH, PAL_GLASS_DARK, Bars.TEE)
		var shop_hw := minf(hw + 0.35, width / bays.size() * 0.35)
		kit_face(0.033)
		kit_gateway(u, _g + 0.13, 2.53, shop_hw, JOHNA_TRIM.darkened(0.21))
		if edge != 3:
			kit_lobby(u - shop_hw + 0.11, u + shop_hw - 0.11, 2.4, KP_SHOP_GLASS, true)
			_kquad(u - 0.045, u + 0.045, _g + 0.15, _g + 2.4, 0.18, KP87_89_IRON)
		else:
			kit_panes([u], [_g + 0.26], shop_hw * 1.66, 2.12, PAL_GLASS_DARK, 0.112)
		kit_face(0.0)
	if edge == 3:
		return
	kit_lesenes(0.27, width - 0.27, _g + 5.0, _g + 13.42, bays.size() + 1, JOHNA_TRIM, 0.23)
	_johna_shop_canopy(width)


## The zinc canopy over both square fronts. The rolled seams follow its fall to the street.
func _johna_shop_canopy(width: float) -> void:
	var left := 0.46
	var right := width - left
	var high := _g + 4.62
	var low := _g + 3.43
	var depth := 1.35
	var a := _kp_vertex(_w(left, 0), high)
	var b := _kp_vertex(_w(right, 0), high)
	var c := _kp_vertex(_w(right, depth), low)
	var d := _kp_vertex(_w(left, depth), low)
	_kp_roof_face([a, b, c, d], JOHNA_CANOPY)
	var underside := Vector3.DOWN * 0.04
	_quad(a + underside, b + underside, c + underside, d + underside,
			Vector3.DOWN, JOHNA_CANOPY.darkened(0.28))
	for u: float in _spread(left + 0.36, right - 0.36, roundi(width / 0.9)):
		_kp_roof_face([
			_kp_vertex(_w(u - 0.028, 0.02), high + 0.028),
			_kp_vertex(_w(u + 0.028, 0.02), high + 0.028),
			_kp_vertex(_w(u + 0.028, depth), low + 0.050),
			_kp_vertex(_w(u - 0.028, depth), low + 0.050),
		], JOHNA_CANOPY.darkened(0.23))
	_kbox(left, right, depth - 0.06, depth + 0.035, low - 0.12, low + 0.013,
			JOHNA_CANOPY.darkened(0.18))


func _prazmowskich_roof_details(ring: PackedVector2Array, ridges: Array[Vector3], eave: float) -> void:
	var party_width := kit_front(KP_PARTY_EAST, KP_PARTY_WEST)
	_kbox(0.22, party_width - 0.22, -0.27, 0, eave, eave + 0.88, PRAZMOWSKICH_CREST.darkened(0.12))
	_kbox(0.20, party_width - 0.20, -0.29, 0.025, eave + 0.88, eave + 1.04, Color("#8d7c71"))
	for edge: int in [7, 1]:
		var is_east := edge == 1
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var near := ridges[1] if is_east else ridges[0]
		var far := ridges[3] if is_east else ridges[2]
		var gable_end := b if is_east else a
		var junction := a if is_east else b
		# Solve the two triangles that make this outer slope. Their shared diagonal is
		# junction-to-gable ridge, the same one used by the emitted roof.
		var end_low := _kp_vertex(gable_end, eave)
		var join_low := _kp_vertex(junction, eave)
		var plane := Plane(join_low, end_low, far)
		var upper := Plane(join_low, far, near)
		for share: float in ([0.24, 0.76] if is_east else [0.22, 0.50, 0.78]):
			var at := _w(width * share, -1.32)
			var ray := _kp_vertex(at, 0.0)
			var height := (plane.d - plane.normal.dot(ray)) / plane.normal.y
			var triangle := PackedVector2Array([junction, gable_end, Vector2(far.x, far.z)])
			if not Geometry2D.is_point_in_polygon(at, triangle):
				height = (upper.d - upper.normal.dot(ray)) / upper.normal.y
			kit_dormer(at, out, height, PRAZMOWSKICH_COURT_TILE.darkened(0.24),
					PRAZMOWSKICH_FRAME)
		var chimney := far.lerp(near, 0.20 if is_east else 0.32)
		var local := Vector2(chimney.x, chimney.z) - _o
		kit_chimney(local.dot(_a), local.dot(_b), chimney.y - 0.98, 2.43, PRAZMOWSKICH_CREST, 1.12)
	kit_front(KP_PARTY_EAST, KP_PARTY_WEST)
	for f: float in [0.12, 0.68]:
		var chimney := ridges[0].lerp(ridges[1], f)
		var local := Vector2(chimney.x, chimney.z) - _o
		kit_chimney(local.dot(_a), local.dot(_b), chimney.y - 0.82, 2.10, PRAZMOWSKICH_CREST, 1.05)


func _prazmowskich_street(width: float, eave: float, is_east: bool) -> void:
	var weights := [1, 1, 1.2, 1, 1] if is_east else [1.06, 1, 1, 0.95, 1, 1, 1.06]
	var bays := kit_rhythm(0.38, width - 0.38, weights)
	kit_flat(6.0)
	kit_night("flats_warm")
	var hw := 0.64 if is_east else 0.53
	var base := PRAZMOWSKICH_WALL.darkened(0.08)
	kit_joints(0.05, width - 0.05, _g + 0.65, _g + 3.85, width, 0.58, base)
	kit_ledge(0.055, width - 0.055, _g + 4.14, 0.24, PRAZMOWSKICH_TRIM, 0.12)
	for i in bays.size():
		var u := bays[i]
		kit_tenement_window(u, _g + 5.08, 2.53, hw, PRAZMOWSKICH_FRAME,
				PRAZMOWSKICH_TRIM, Head.GABLE if is_east and i == 2 else Head.HOOD)
		kit_tenement_window(u, _g + 8.96, 2.23, hw * 0.96, PRAZMOWSKICH_FRAME,
				PRAZMOWSKICH_TRIM, Head.LINTEL)
		kit_tenement_window(u, _g + 12.43, 1.57, hw * 0.91, PRAZMOWSKICH_FRAME,
				PRAZMOWSKICH_TRIM.lightened(0.12), Head.NONE)
		kit_face(0.033)
		if is_east and i == 2:
			kit_gateway(u, _g + 0.06, 2.53, 1.14, PRAZMOWSKICH_TRIM)
		elif is_east:
			kit_gateway(u, _g + 0.18, 2.31, 0.89, PRAZMOWSKICH_TRIM)
			kit_lobby(u - 0.78, u + 0.78, 2.22, KP_SHOP_GLASS, true)
			_kquad(u - 0.039, u + 0.039, _g + 0.16, _g + 2.22, 0.178, KP87_89_IRON)
		elif i in [0, 3, 6]:
			kit_gateway(u, _g + 0.12, 2.36, 0.79, PRAZMOWSKICH_TRIM)
		else:
			kit_shopfront(u, _g + 0.28, _g + 2.91, 0.79, KP87_89_IRON, PAL_GLASS_DARK, base)
		kit_face(0.0)
	if is_east:
		var centre := bays[2]
		for y: float in [_g + 4.91, _g + 8.81, _g + 12.28]:
			kit_balcony_run(centre - 1.11, centre + 1.11, y, Rail.SCREEN, KP87_89_IRON,
					PRAZMOWSKICH_CREST, 0.62, PRAZMOWSKICH_WALL)
		_prazmowskich_crest(centre, eave)


## The shaped Rococo crown over the centre axis. Its coping extends into the rising tile plane.
func _prazmowskich_crest(centre: float, eave: float) -> void:
	var profile := PackedVector2Array([
		Vector2(-2.55, 0.10), Vector2(-2.05, 0.51), Vector2(-1.37, 0.62), Vector2(-0.90, 1.23),
		Vector2(-0.49, 1.67), Vector2(0, 1.91), Vector2(0.49, 1.67), Vector2(0.90, 1.23),
		Vector2(1.37, 0.62), Vector2(2.05, 0.51), Vector2(2.55, 0.10),
	])
	var v := 0.28
	var bottom := eave - 0.42
	var normal := Vector3(_b.x, 0, _b.y)
	for i in profile.size() - 1:
		var a := profile[i]
		var b := profile[i + 1]
		var front_a := _kp_vertex(_w(centre + a.x, v), eave + a.y)
		var front_b := _kp_vertex(_w(centre + b.x, v), eave + b.y)
		_quad(_kp_vertex(_w(centre + a.x, v), bottom), _kp_vertex(_w(centre + b.x, v), bottom),
				front_b, front_a, normal, PRAZMOWSKICH_CREST)
		_kp_roof_face([front_a, front_b, _kp_vertex(_w(centre + b.x, -2.32), front_b.y),
				_kp_vertex(_w(centre + a.x, -2.32), front_a.y)], PRAZMOWSKICH_TRIM.lightened(0.16))
	_disc(_kp_vertex(_w(centre, v + 0.058), eave + 0.92), normal, 0.53, 12, PRAZMOWSKICH_TRIM)
	_disc(_kp_vertex(_w(centre, v + 0.092), eave + 0.92), normal, 0.38, 10, PRAZMOWSKICH_CREST)
	kit_pediment(centre, 0.39, eave + 1.86, 0.46, PRAZMOWSKICH_CREST,
			PRAZMOWSKICH_TRIM, 0.34)


# --- RESORTO · Bielańska 1 (docs/landmarks/specs/resort.md) ---------------------------------
# Measured from daylight Street View (dYsPq2zhpNcCkwwn8F0BJw_h270, 18sFrk6nri-IN1pNtdJM6w_h292),
# Mapillary dusk photos and 3D Tiles top/orbit views. Parody sign RESORTO on the roof pylon.
const RESORT_WALL := Color("#cfc8ba")      # pale warm weathered concrete fascia and piers
const RESORT_AWNING := Color("#242629")    # matte charcoal-black awnings, coping and roof sign box
const RESORT_GLASS := Color("#3a3630")     # dark warm-tinted bar glazing
const RESORT_LOBBY := Color("#e8b874")     # warm amber interior glow (M_PAVILION)
const RESORT_LAMP := Color("#ffcf86")      # warm gold under-awning strip lighting (M_LAMP)
const RESORT_SIGN := Color("#fff6e4")      # bright warm-white rooftop neon letters
const RESORT_NNE := Vector2(-1148.8, -1108.2)
const RESORT_ESE := Vector2(-1139.6, -1089.9)
const RESORT_SSW := Vector2(-1152.0, -1083.7)
const RESORT_WNW := Vector2(-1161.3, -1101.9)


func _find_resort() -> void:
	var ring := _outline_at(Vector2(-1151.0, -1094.0))
	if ring.is_empty():
		ring = kit_ccw(PackedVector2Array([RESORT_NNE, RESORT_ESE, RESORT_SSW, RESORT_WNW]))
	_add_site("resort", [ring])
	if not sites.is_empty() and sites[-1]["key"] == "resort":
		sites[-1]["replaces_photo_front"] = "b3364"


func _build_resort(_site: Dictionary) -> void:
	var core := kit_ccw(PackedVector2Array([RESORT_NNE, RESORT_ESE, RESORT_SSW, RESORT_WNW]))
	_g = _ground_under(core)
	_mode = M_STONE
	# Core pavilion shell and recessed dark bitumen roof deck (y = 4.05 m inside the parapet).
	var deck := _g + 4.05
	_prism(core, _g - 0.6, deck, RESORT_WALL, PAL_ROOF_DARK)
	_collide(core)
	_resort_folded_parapet(deck)
	_resort_roof_detail(deck)
	_resort_sign_pylon(deck)
	_resort_ene_front()
	_resort_sse_front()
	_resort_awnings()
	_resort_rear()


## Watertight perimeter parapet: 3 folded-plate concrete waves on ENE, 2 on SSE (peaking at the
## ESE corner), flat parapet on WSW/NNW, plus dark zinc coping on top and overhang soffit below.
func _resort_folded_parapet(deck: float) -> void:
	var y_bot := _g + 3.05
	var coping_h := 0.07
	var coping_col := RESORT_AWNING
	var inner_wall := RESORT_WALL.darkened(0.08)
	var soffit_col := RESORT_WALL.darkened(0.16)
	# Corner offsets for outer fascia (+0.16 m on ENE/SSE, +0.08 m on WSW/NNW) and inner parapet (-0.22 m).
	var ene_dir := (RESORT_NNE - RESORT_ESE).normalized()
	var sse_dir := (RESORT_ESE - RESORT_SSW).normalized()
	var out_ene := Vector2(-ene_dir.y, ene_dir.x)
	var out_sse := Vector2(-sse_dir.y, sse_dir.x)
	var c_core := [RESORT_ESE, RESORT_NNE, RESORT_WNW, RESORT_SSW]
	var c_out := [
		RESORT_ESE + out_ene * 0.16 + out_sse * 0.16,
		RESORT_NNE + out_ene * 0.16 - out_sse * 0.08,
		RESORT_WNW - out_ene * 0.08 - out_sse * 0.08,
		RESORT_SSW - out_ene * 0.08 + out_sse * 0.16,
	]
	var c_in := [
		RESORT_ESE - out_ene * 0.22 - out_sse * 0.22,
		RESORT_NNE - out_ene * 0.22 + out_sse * 0.22,
		RESORT_WNW + out_ene * 0.22 + out_sse * 0.22,
		RESORT_SSW + out_ene * 0.22 - out_sse * 0.22,
	]
	# Profile samples along each edge (fraction t in [0, 1], height above _g); last point of each edge
	# is the first point of the next, so we omit t = 1.0 until the closed loop wraps.
	var edge_profiles := [
		# Edge 0: ENE (ESE -> NNE, 3 folded bays + bold ESE corner peak matching map_zoom.jpg)
		[[0.0, 5.05], [0.18, 4.18], [0.38, 4.86], [0.56, 4.18], [0.74, 4.78], [0.90, 4.20]],
		# Edge 1: NNW (NNE -> WNW, flat rear parapet)
		[[0.0, 4.35]],
		# Edge 2: WSW (WNW -> SSW, flat rear parapet)
		[[0.0, 4.35]],
		# Edge 3: SSE (SSW -> ESE, 2 folded bays rising to ESE corner peak)
		[[0.0, 4.35], [0.20, 4.20], [0.46, 4.82], [0.72, 4.18]],
	]
	var loop: Array = []  # [core_pt, outer_pt, inner_pt, top_y]
	for e in 4:
		var n := (e + 1) % 4
		for s: Array in edge_profiles[e]:
			var t: float = s[0]
			loop.append([
				(c_core[e] as Vector2).lerp(c_core[n], t),
				(c_out[e] as Vector2).lerp(c_out[n], t),
				(c_in[e] as Vector2).lerp(c_in[n], t),
				_g + float(s[1]),
			])
	var count := loop.size()
	for i in count:
		var a: Array = loop[i]
		var b: Array = loop[(i + 1) % count]
		var ac: Vector2 = a[0]
		var ao: Vector2 = a[1]
		var ai: Vector2 = a[2]
		var ah: float = a[3]
		var bc: Vector2 = b[0]
		var bo: Vector2 = b[1]
		var bi: Vector2 = b[2]
		var bh: float = b[3]
		var seg := (bo - ao).normalized()
		var n_out := Vector3(-seg.y, 0.0, seg.x)
		var n_in := -n_out
		# Outer folded concrete fascia face (y_bot..top).
		_quad(Vector3(ao.x, y_bot, ao.y), Vector3(bo.x, y_bot, bo.y),
				Vector3(bo.x, bh, bo.y), Vector3(ao.x, ah, ao.y), n_out, RESORT_WALL)
		# Underside overhang soffit (connects outer fascia back to core wall at y_bot).
		_quad(Vector3(ac.x, y_bot, ac.y), Vector3(bc.x, y_bot, bc.y),
				Vector3(bo.x, y_bot, bo.y), Vector3(ao.x, y_bot, ao.y), Vector3.DOWN, soffit_col)
		# Inner parapet face rising from roof deck to top.
		_quad(Vector3(bi.x, deck, bi.y), Vector3(ai.x, deck, ai.y),
				Vector3(ai.x, ah, ai.y), Vector3(bi.x, bh, bi.y), n_in, inner_wall)
		# Dark zinc coping band (outer lip, inner lip, sloped top cap).
		var ah2 := ah + coping_h
		var bh2 := bh + coping_h
		_quad(Vector3(ao.x, ah, ao.y), Vector3(bo.x, bh, bo.y),
				Vector3(bo.x, bh2, bo.y), Vector3(ao.x, ah2, ao.y), n_out, coping_col)
		_quad(Vector3(bi.x, bh, bi.y), Vector3(ai.x, ah, ai.y),
				Vector3(ai.x, ah2, ai.y), Vector3(bi.x, bh2, bi.y), n_in, coping_col)
		var slope_edge := Vector3(bo.x - ao.x, bh2 - ah2, bo.y - ao.y)
		var across := Vector3(ai.x - ao.x, 0.0, ai.y - ao.y)
		var n_top := across.cross(slope_edge).normalized()
		if n_top.y < 0.0:
			n_top = -n_top
		_quad(Vector3(ao.x, ah2, ao.y), Vector3(bo.x, bh2, bo.y),
				Vector3(bi.x, bh2, bi.y), Vector3(ai.x, ah2, ai.y), n_top, coping_col)


## Roof deck detail from resort_top.png: 3x2 structural seam ribs, 4 pale HVAC/vent cowls in the NW
## half and 1 dark central roof hatch/exhaust box in the SE half.
func _resort_roof_detail(deck: float) -> void:
	kit_front(RESORT_ESE, RESORT_NNE)
	var rib_col := PAL_ROOF_DARK.darkened(0.14)
	var panel_col := Color("#5c5e5d")
	# Six slightly lighter weathered membrane panels framed by the 3x2 dark seam ribs.
	for ui in 3:
		var u0 := 0.7 + float(ui) * 6.4
		var u1 := u0 + 5.7
		for vi in 2:
			var v0 := -0.7 - float(vi) * 6.5
			var v1 := v0 - 5.7
			if ui == 0 and vi == 0:
				# Leave room for the ESE corner roof sign pylon.
				_kbox(3.8, u1, v1, v0, deck, deck + 0.04, panel_col)
				_kbox(u0, 3.8, v1, -3.7, deck, deck + 0.04, panel_col)
			else:
				_kbox(u0, u1, v1, v0, deck, deck + 0.04, panel_col)
	# Longitudinal centre seam rib and two transverse folded seam ribs (split to avoid overlap).
	_kbox(0.5, 19.9, -7.15, -6.65, deck, deck + 0.14, rib_col)
	for u_rib: float in [6.85, 13.25]:
		_kbox(u_rib - 0.25, u_rib + 0.25, -6.60, -0.45, deck, deck + 0.14, rib_col)
		_kbox(u_rib - 0.25, u_rib + 0.25, -13.35, -7.20, deck, deck + 0.14, rib_col)
	# Four pale HVAC/vent cowls in the NW half (counted from resort_top.png and resort_h000.png).
	for cowl: Array in [
		[15.0, -3.4, 0.58, 0.36, 0.54],
		[18.2, -4.1, 0.48, 0.40, 0.58],
		[16.0, -8.8, 0.54, 0.38, 0.50],
		[14.7, -11.3, 0.46, 0.34, 0.46],
	]:
		var u: float = cowl[0]
		var v: float = cowl[1]
		var hu: float = cowl[2]
		var hv: float = cowl[3]
		var ch: float = cowl[4]
		_kbox(u - hu, u + hu, v - hv, v + hv, deck + 0.04, deck + 0.04 + ch, PAL_ALUMINIUM)
		_kbox(u - hu + 0.08, u + hu - 0.08, v - hv + 0.08, v + hv - 0.08,
				deck + 0.04 + ch, deck + 0.09 + ch, PAL_DARK_STEEL)
	# Central SE roof hatch / exhaust box.
	_kbox(7.8, 9.3, -6.1, -5.0, deck + 0.04, deck + 0.38, PAL_ROOF_DARK.darkened(0.18))
	_kbox(7.72, 9.38, -6.18, -4.92, deck + 0.38, deck + 0.44, PAL_GREY_STONE)


## Dark charcoal rooftop corner sign pylon at ESE corner carrying the lit RESORTO neon signs.
func _resort_sign_pylon(deck: float) -> void:
	kit_front(RESORT_ESE, RESORT_NNE)
	# Pedestal neck and main charcoal sign box (2.7 x 2.7 m, rising cleanly above the 5.05 m corner peak).
	_kbox(0.95, 3.15, -3.15, -0.95, deck, deck + 0.70, RESORT_AWNING.darkened(0.08))
	_kbox(0.70, 3.40, -3.40, -0.70, deck + 0.70, deck + 2.55, RESORT_AWNING)
	# Hollow-rimmed square parapet top on the sign box (visible in resort_h000 / resort_h270).
	var rim_y0 := deck + 2.55
	var rim_y1 := deck + 2.71
	var rim_c := RESORT_AWNING.lightened(0.06)
	_kbox(0.70, 3.40, -0.88, -0.70, rim_y0, rim_y1, rim_c)
	_kbox(0.70, 3.40, -3.40, -3.22, rim_y0, rim_y1, rim_c)
	_kbox(0.70, 0.88, -3.22, -0.88, rim_y0, rim_y1, rim_c)
	_kbox(3.22, 3.40, -3.22, -0.88, rim_y0, rim_y1, rim_c)
	# Lit white RESORTO neon letters on both street-facing sides (map_builder pushes signs +0.40 m out).
	_usign("RESORTO", 2.05, -0.70 - 0.36, deck + 1.34, _b, 2.35, 0.72, RESORT_SIGN)
	_usign("RESORTO", 0.70 + 0.36, -2.05, deck + 1.34, -_a, 2.35, 0.72, RESORT_SIGN)


## Hero ENE face (Bielańska, 20.48 m): 6 warm-lit full-height bar bays over a low kerb, dark steel
## mullions, NW solid pier with high strip window, warm M_LAMP under-awning light strip.
func _resort_ene_front() -> void:
	var width := kit_front(RESORT_ESE, RESORT_NNE)
	kit_flat(0.0)  # Profile: glass_lantern
	kit_night("glass_lantern", 4.75)
	# Low raised stone kerb with timber bench top under the 6 glazed bays.
	_kbox(0.65, 16.35, 0.02, 0.48, _g, _g + 0.42, PAL_WARM_GRANITE)
	_kbox(0.62, 16.38, 0.02, 0.52, _g + 0.42, _g + 0.49, PAL_TIMBER)
	# Six full-height warm-lit glazed bays framed by slender dark steel mullions and transom.
	var bays := kit_rhythm(0.75, 16.25, [1, 1, 1, 1, 1, 1])
	var half := 1.21
	for u: float in bays:
		kit_lobby(u - half, u + half, 2.90, RESORT_LOBBY)
	# Dark steel mullions between bays and at ends (clear of the lobby glass quads).
	var mullion_us := [0.70, 3.33, 5.92, 8.50, 11.08, 13.67, 16.30]
	for u: float in mullion_us:
		_kbox(u - 0.06, u + 0.06, 0.01, 0.16, _g + 0.49, _g + 2.92, PAL_IRON)
	_kbox(0.64, 16.36, 0.01, 0.18, _g + 2.92, _g + 3.04, PAL_IRON)
	# Solid NW bay (u = 16.36..20.48) with high horizontal strip window.
	kit_casements([18.35], [_g + 1.92], 0.92, 1.28, PAL_IRON, RESORT_GLASS, Bars.THIRDS, true)
	kit_shade(16.45, width - 0.10, _g + 3.05, 0.20, RESORT_WALL)
	# Warm under-awning M_LAMP strip along the ENE bar glass.
	kit_face(0.10)
	kit_edge_line(Vector2(0.85, _g + 2.86), Vector2(16.15, _g + 2.86), RESORT_LAMP, 0.09)
	kit_face(0.0)


## Hero SSE face (Senatorska / terrace forecourt, 13.86 m): 3 tall terrace bar bays, corner glazed
## entrance with two timber steps, dark steel mullions and warm M_LAMP strip lighting.
func _resort_sse_front() -> void:
	var width := kit_front(RESORT_SSW, RESORT_ESE)
	kit_flat(0.0)  # Profile: glass_lantern
	kit_night("glass_lantern", 4.75)
	# Low dark kickplate under the left 3 terrace bays; right bay opens to the corner entrance steps.
	_kbox(0.60, 9.88, 0.01, 0.18, _g, _g + 0.34, PAL_IRON)
	var bays := kit_rhythm(0.70, width - 0.65, [1.0, 1.0, 1.0, 1.15])
	for i in bays.size():
		var u: float = bays[i]
		var hw := 1.38 if i < 3 else 1.56
		kit_lobby(u - hw, u + hw, 2.90, RESORT_LOBBY)
	# Dark steel mullions and top transom framing all four glazed bays.
	var mullion_us := [0.65, 3.68, 6.72, 9.80, width - 0.60]
	for u: float in mullion_us:
		_kbox(u - 0.06, u + 0.06, 0.01, 0.16, _g + 0.34 if u < 9.85 else _g, _g + 2.92, PAL_IRON)
	_kbox(0.59, width - 0.54, 0.01, 0.18, _g + 2.92, _g + 3.04, PAL_IRON)
	# Two-step timber corner entrance threshold (visible at ESE corner in streetview h270).
	_kbox(10.10, 13.10, 0.02, 0.58, _g, _g + 0.30, PAL_TIMBER)
	_kbox(10.10, 13.10, 0.58, 1.12, _g, _g + 0.15, PAL_TIMBER.darkened(0.08))
	# Warm under-awning M_LAMP strip across the SSE bar front.
	kit_face(0.10)
	kit_edge_line(Vector2(0.80, _g + 2.86), Vector2(width - 0.75, _g + 2.86), RESORT_LAMP, 0.09)
	kit_face(0.0)


## Continuous black sloped awnings on ENE (16.1 m x 2.0 m) and SSE (corner awning 3.6 m x 2.2 m
## plus projecting 9.8 m x 4.6 m terrace pergola), supported on slender dark steel posts.
func _resort_awnings() -> void:
	# ENE sidewalk awning along Bielańska (u = 0.35..16.45).
	kit_front(RESORT_ESE, RESORT_NNE)
	_resort_sloped_awning(0.35, 16.45, 0.05, 2.05, _g + 2.98, _g + 2.38, 0.26, 5, false)
	# SSE terrace pergola (u = 0.15..9.95, 4.60 m deep) and corner awning (u = 9.95..13.55, 2.20 m deep).
	var width := kit_front(RESORT_SSW, RESORT_ESE)
	_resort_sloped_awning(0.15, 9.95, 0.05, 4.60, _g + 2.98, _g + 2.62, 0.28, 4, true)
	_resort_sloped_awning(9.98, width - 0.25, 0.05, 2.20, _g + 2.98, _g + 2.38, 0.26, 2, false)


## Helper: one watertight sloped black awning slab, front valance, and `posts` dark steel legs
## anchored to `_g`. `valance_stripe` adds the subtle pale front stripe seen on the SSE pergola.
func _resort_sloped_awning(u0: float, u1: float, v0: float, v1: float, y_back: float, y_front: float,
		valance_h: float, posts: int, valance_stripe: bool) -> void:
	var thick := 0.07
	var a0 := _w(u0, v0)
	var a1 := _w(u1, v0)
	var b0 := _w(u0, v1)
	var b1 := _w(u1, v1)
	var slope := Vector3((b0 - a0).x, y_front - y_back, (b0 - a0).y)
	var along := Vector3((a1 - a0).x, 0.0, (a1 - a0).y)
	var n_top := along.cross(slope).normalized()
	if n_top.y < 0.0:
		n_top = -n_top
	var n_out := Vector3(_b.x, 0.0, _b.y)
	var n_left := Vector3(-_a.x, 0.0, -_a.y)
	var n_right := Vector3(_a.x, 0.0, _a.y)
	var soffit := RESORT_AWNING.darkened(0.18)
	# Top and bottom sloped canopy faces.
	_quad(Vector3(a0.x, y_back + thick, a0.y), Vector3(a1.x, y_back + thick, a1.y),
			Vector3(b1.x, y_front + thick, b1.y), Vector3(b0.x, y_front + thick, b0.y), n_top, RESORT_AWNING)
	_quad(Vector3(a0.x, y_back, a0.y), Vector3(b0.x, y_front, b0.y),
			Vector3(b1.x, y_front, b1.y), Vector3(a1.x, y_back, a1.y), -n_top, soffit)
	# Left and right sloped edge cheeks.
	_quad(Vector3(a0.x, y_back, a0.y), Vector3(a0.x, y_back + thick, a0.y),
			Vector3(b0.x, y_front + thick, b0.y), Vector3(b0.x, y_front, b0.y), n_left, RESORT_AWNING)
	_quad(Vector3(a1.x, y_back, a1.y), Vector3(b1.x, y_front, b1.y),
			Vector3(b1.x, y_front + thick, b1.y), Vector3(a1.x, y_back + thick, a1.y), n_right, RESORT_AWNING)
	# Front drop valance box along v = v1.
	_kbox(u0, u1, v1 - 0.06, v1 + 0.02, y_front - valance_h, y_front + thick, RESORT_AWNING)
	if valance_stripe:
		_kquad(u0 + 0.35, u1 - 0.35, y_front - valance_h * 0.62, y_front - valance_h * 0.36,
				v1 + 0.045, PAL_WHITE_STONE)
	# Slender dark steel support posts grounded at _g.
	for i in posts:
		var t := 0.0 if posts <= 1 else float(i) / float(posts - 1)
		var u := lerpf(u0 + 0.12, u1 - 0.12, t)
		var v := v1 - 0.095
		var post := _rect(u, v, 0.045, 0.045)
		_prism(post, _g, y_front, PAL_IRON, PAL_IRON.darkened(0.1), M_STONE, M_STONE)
		_collide_span(post, _g, y_front)


## Non-hero rear faces (WSW service alley and NNW tree verge): plain concrete, dark base plinth,
## rear service door and two small unlit utility panes on WSW.
func _resort_rear() -> void:
	var w_wsw := kit_front(RESORT_WNW, RESORT_SSW)
	kit_ledge(0.0, w_wsw, _g, 0.42, PAL_DARK_GRANITE, 0.04)
	kit_door(4.2, _g + 0.02, 2.25, 0.55, PAL_IRON, PAL_DARK_DOOR)
	kit_panes([10.0, 15.5], [_g + 1.85], 1.5, 0.90, PAL_GLASS_DARK, 0.05, false)
	var w_nnw := kit_front(RESORT_NNE, RESORT_WNW)
	kit_ledge(0.06, w_nnw, _g, 0.42, PAL_DARK_GRANITE, 0.04)

