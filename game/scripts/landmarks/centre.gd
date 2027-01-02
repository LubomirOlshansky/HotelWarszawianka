extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Plac Defilad round the Palace:
## the Palace, Złote Tarasy, the Rotunda, the Patelnia and the sunken places, Rondo Dmowskiego, the
## Eastern Wall's stores and the blocks behind them, MSN, TR's site, Plac Centralny, the pavilions
## by the Palace. Moved as it was from the one big file. landmarks.gd is the class the game makes;
## every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd,
## then the areas in the order of landmarks.gd's `extends` chain), so code here may use this file,
## common.gd and the facade kit, never another area: a helper two areas need goes to common.gd.
const SANDSTONE := Color("#d2c5ad")
const SANDSTONE_LIGHT := Color("#e0d7c5")
const P_COLUMN_STONE := Color("#ebe4d8")
const P_LINK_ROOF := Color("#5c5b59")
const P_HALL_MOSS := Color("#6a6f5d")  ## the Congress Hall's outer ring: felt green with moss
const P_FELT := Color("#7b736a")
const P_COPPER_ROOF := Color("#8b8071")
const P_RECESS := Color("#514b45")
const PATINA := Color("#9fbcae")

const SPIRE_GOLD := Color("#d4a640")    # the Palace's spire (Mac photo check 2026-11-01)
const SPIRE_BRONZE := Color("#5a4630")  # the dark bronze lantern at the spire's foot
const HALL_METAL := Color("#8d9398")    # the Congress Hall's flat stepped metal roof


# --- the Palace of Culture and Science ------------------------------------------------------

## The Palace's own axes run with the Śródmieście grid: u towards Marszałkowska (the
## main front, ENE), v towards Al. Jerozolimskie (SSE). Its tiers come from the
## OpenStreetMap building parts (base 18 m, tower to 67, shaft to 139, clock tier to 168,
## lantern to 188, crown to 204, the gilded spire to 237 m); the plan below is those
## parts' outlines in the Palace's frame (metres from the clock tier's centre).
const P_WINGS := [
	# u0, v0, u1, v1, top: the four corner pavilions and the east entrance block (the parts
	# of 22.5 m; spec docs/landmarks/specs/palace.md).
	[-79.5, 68.7, -53.0, 119.7, 22.5], [-81.0, -120.9, -53.7, -70.5, 22.5],
	[53.9, -121.0, 80.4, -69.8, 22.5], [55.5, 68.3, 82.1, 119.4, 22.5],
	[28.0, -10.6, 46.4, 12.1, 22.5],
]
## The north and south blocks (30 m) that join the tower to the annexes: their mapped
## outlines, from the tower's faces out to the annexes' ends.
const P_BLOCKS := [
	[[-7.7, 64.6], [-12.4, 64.6], [-12.4, 60.3], [-17.7, 60.3], [-17.8, 44.5], [-13.5, 44.5], [-13.4, 34.1],
			[-13.5, 21.4], [-10.3, 21.4], [-10.3, 20.0], [10.5, 20.1], [10.5, 21.6], [14.0, 21.6], [14.1, 34.1],
			[14.0, 45.4], [17.2, 45.4], [17.3, 60.1], [12.2, 60.1], [12.3, 64.6], [7.7, 64.7]],
	[[-12.2, -63.9], [-12.3, -68.2], [11.1, -68.0], [11.1, -63.7], [16.5, -63.7], [16.5, -49.9], [14.2, -49.9],
			[14.2, -21.8], [9.8, -21.7], [9.8, -20.2], [-10.6, -20.2], [-10.6, -21.8], [-15.0, -21.8], [-15.1, -50.2],
			[-17.6, -50.2], [-17.6, -63.9]],
]
## The tower's first tier (18-67 m): the shaft's plan with a corner tower on each corner.
const P_TIER := [[-21.7, 10.8], [-20.4, 10.7], [-20.5, -10.3], [-22.3, -10.3], [-22.3, -17.6], [-32.6, -17.7],
		[-32.5, -35.4], [-15.1, -35.4], [-15.0, -21.8], [-10.6, -21.8], [-10.6, -20.2], [9.8, -20.2], [9.8, -21.7],
		[14.2, -21.8], [14.2, -35.8], [31.8, -35.7], [31.8, -17.7], [20.9, -17.7], [21.0, -9.3], [19.7, -9.3],
		[19.8, 10.8], [21.2, 10.7], [21.2, 16.6], [31.8, 16.6], [31.8, 34.2], [14.1, 34.1], [14.0, 21.6],
		[10.5, 21.6], [10.5, 20.1], [-10.3, 20.0], [-10.3, 21.4], [-13.4, 21.4], [-13.4, 34.1], [-31.6, 34.1],
		[-31.6, 16.6], [-21.6, 16.7]]
## The corner towers of the first tier: u0, v0, u1, v1.
const P_CORNERS := [[-32.6, -35.4, -15.0, -17.7], [14.2, -35.8, 31.8, -17.7], [14.1, 16.6, 31.8, 34.2],
		[-31.6, 16.6, -13.4, 34.1]]
## The shaft (67-139 m): heavy corner piers, each face's middle bay set back 1.3-1.8 m.
const P_SHAFT := [[-21.6, 16.7], [-21.7, 10.8], [-20.4, 10.7], [-20.5, -10.3], [-22.3, -10.3], [-22.3, -21.9],
		[-10.6, -21.8], [-10.6, -20.2], [9.8, -20.2], [9.8, -21.7], [21.0, -21.7], [21.0, -9.3], [19.7, -9.3],
		[19.8, 10.8], [21.2, 10.7], [21.2, 21.6], [10.5, 21.6], [10.5, 20.1], [-10.3, 20.0], [-10.3, 21.4],
		[-21.7, 21.3]]
## The shaft's set-back middle bays, one per face: centre u, centre v, normal u, normal v,
## half width along the face.
const P_BAYS := [[19.75, 0.75, 1.0, 0.0, 10.0], [-20.45, 0.2, -1.0, 0.0, 10.4], [0.1, 20.05, 0.0, 1.0, 10.4],
		[-0.4, -20.2, 0.0, -1.0, 10.2]]
## The gates into the south courtyard (F, 2026-11-08: "the road goes into the building"): OSM maps
## the two driveways off the service road by the Congress Hall through the south-west block as
## `tunnel=building_passage` (ways 365218395 and 960211301), which the bake never draws, so the
## roads ended at a bare wall. Each gate: the wall's plane u, the centre v, the width and the
## height of the opening (the passages' outer ends; the courtyard behind is private, so closed).
const P_GATES := [[-82.4, 48.2, 4.2, 4.4], [-82.4, 55.7, 4.2, 4.4]]
const P_GATE_DARK := Color("#2f2c28")
const P_GATE_STEEL := Color("#5e6662")
## The courtyards (the relation's inner rings).
const P_COURTS := [
	[[-68.4, 40.7], [-67.6, 40.7], [-67.6, 36.1], [-48.8, 36.2], [-48.8, 32.8], [-34.4, 32.9], [-34.4, 65.1],
			[-48.2, 65.1], [-48.2, 63.9], [-68.4, 63.9]],
	[[-69.2, -41.8], [-69.2, -64.4], [-49.4, -64.3], [-49.4, -65.4], [-34.8, -65.4], [-34.7, -33.5],
			[-49.1, -33.5], [-49.1, -37.4], [-67.9, -37.4], [-67.9, -41.8]],
]
## The Congress Hall (west end): its mapped outline, the block and the auditorium's
## half-round end towards Emilii Plater.
const P_HALL := [[-93.6, 24.6], [-97.3, 23.1], [-101.6, 20.3], [-104.4, 18.0], [-107.7, 14.2], [-110.0, 10.0],
		[-111.8, 5.7], [-112.7, 1.3], [-112.6, -2.6], [-111.9, -6.8], [-110.5, -10.8], [-108.8, -14.4],
		[-106.6, -17.3], [-104.2, -20.2], [-101.2, -22.4], [-97.2, -24.6], [-93.3, -26.0], [-89.0, -26.8],
		[-80.5, -26.7], [-80.5, -34.2], [-65.8, -34.1], [-65.7, -22.4], [-63.3, -22.5], [-63.3, -20.0],
		[-55.3, -20.0], [-55.3, 18.8], [-62.4, 18.8], [-62.4, 20.9], [-65.1, 20.9], [-65.0, 33.4], [-80.3, 33.3],
		[-80.3, 25.3], [-89.3, 25.3]]


func _palace_frame() -> void:
	# The clock tier (139-168 m) is a square: its centre and edges give the frame.
	var outline := _landmark("Pałac Kultury i Nauki")
	var box := _box_of([outline])
	for bld in data["buildings"]:
		if absf(float(bld["h"]) - 168.0) < 0.5 and absf(float(bld["mh"]) - 139.0) < 0.5:
			var sq := _pts(bld["p"])
			if sq.size() >= 4 and box.has_point(_centre(sq)):
				_o = _centre(sq)
				# The edge closest to the grid's east-west direction is the u axis.
				for i in sq.size():
					var e := sq[(i + 1) % sq.size()] - sq[i]
					if e.length() > 5.0 and absf(e.normalized().x) > 0.7:
						_a = e.normalized() * signf(e.x)
						_b = Vector2(-_a.y, _a.x)
						return
	# Fallback: measured from the 2026 data.
	_o = Vector2(-1214.25, 247.3)
	_a = Vector2(0.9403, -0.3404)
	_b = Vector2(0.3404, 0.9403)


## Whether plan point p lies on a ring's outline (within 0.4 m): an edge there is shared.
func _on_ring(p: Vector2, ring: PackedVector2Array) -> bool:
	for i in ring.size():
		var q := Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])
		if q.distance_to(p) < 0.4:
			return true
	return false


func _build_palace(site: Dictionary) -> void:
	_palace_frame()
	var outer: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outer)
	var g := _g
	if palace_source() != "code" and _palace_glb(outer, g):
		return
	var stone := SANDSTONE
	var light := SANDSTONE_LIGHT
	var roof := Color("#8f877a")
	var courts: Array = []
	for c in P_COURTS:
		courts.append(_lpoly(c))

	# The base: four storeys round the courtyards, a crenellated attic on top.
	_mode = M_MONUMENT
	var run := 0.0
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		_wall(a, b, g - 0.4, g + 18.0, _out(outer, a, b), stone, run)
		run += a.distance_to(b)
	for ring: PackedVector2Array in courts:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			_wall(a, b, g + 4.0, g + 18.0, -_out(ring, a, b), stone.darkened(0.08))
		_mode = M_STONE
		_cap(ring, g + 4.0, Color("#a39c90"))
		_mode = M_MONUMENT
	_mode = M_STONE
	_cap_holes(outer, courts, g + 18.0, roof)
	_attic(outer, g + 18.0, 1.6, light)
	_collide(outer)

	# Wings: the corner pavilions and the entrance block.
	for w in P_WINGS:
		var poly := _lpoly([[w[0], w[1]], [w[2], w[1]], [w[2], w[3]], [w[0], w[3]]])
		_prism(poly, g + 17.0, g + w[4], stone, roof, M_MONUMENT, M_STONE)
		_attic(poly, g + w[4], 1.4, light)
		# Small pinnacles on the pavilions' corners.
		for k in 4:
			var cu: float = w[0] if k % 2 == 0 else w[2]
			var cv: float = w[1] if k < 2 else w[3]
			_pinnacle(cu, cv, 1.4, g + w[4], 4.2, light)

	# The tower: its first tier (to 67 m) and the shaft (to 139 m) on their mapped plans.
	var tier := _lpoly(P_TIER)
	var shaft := _lpoly(P_SHAFT)

	# The north and south blocks (30 m) between the tower and the annexes; no wall where they
	# meet the tower (it would hide inside it).
	for blk in P_BLOCKS:
		var poly := _lpoly(blk)
		_mode = M_MONUMENT
		var run2 := 0.0
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if not _on_ring((a + b) * 0.5, tier):
				_wall(a, b, g + 17.0, g + 30.0, _out(poly, a, b), stone, run2)
			run2 += a.distance_to(b)
		_mode = M_STONE
		for piece in Geometry2D.clip_polygons(poly, tier):
			if not Geometry2D.is_polygon_clockwise(piece):
				_cap(piece, g + 30.0, roof)
		# The parapet only round the outer end (the open part beside the tower stays bare).
		var outer_end := PackedVector2Array()
		for q in blk:
			if absf(float(q[1])) > 40.0:
				outer_end.append(_w(q[0], q[1]))
		_attic(outer_end, g + 30.0, 1.4, light, false)
		var far: float = 60.2 if float(blk[0][1]) > 0.0 else -63.8
		var near: float = 45.0 if float(blk[0][1]) > 0.0 else -50.0
		for cu in [-17.6, 17.2]:
			_pinnacle(cu, far, 1.6, g + 30.0, 5.0, light)
			_pinnacle(cu, near, 1.6, g + 30.0, 5.0, light)

	# The Congress Hall: its mapped block with the half-round end under a flat grey metal roof
	# in concentric steps (Mac photo check 2026-11-01): the roof at the wall top, a raised
	# drum about 48 m across over the auditorium, its flat top with a small vent cap.
	var hall := _lpoly(P_HALL)
	_prism(hall, g + 17.0, g + 22.5, stone, HALL_METAL, M_MONUMENT, M_STONE)
	_attic(hall, g + 22.5, 1.2, light)
	var drum := PackedVector2Array()
	for k in 16:
		var t := TAU * k / 16.0
		drum.append(_w(-86.0 + cos(t) * 24.0, -0.75 + sin(t) * 23.5))
	_prism(drum, g + 22.5, g + 26.0, HALL_METAL.darkened(0.12), HALL_METAL.lightened(0.06), M_STONE, M_STONE)
	_lbox(-86.0, -0.75, 2.0, 2.0, g + 26.0, g + 27.0, HALL_METAL.darkened(0.2), M_STONE)

	# The gates of the two building passages into the south courtyard.
	for gt in P_GATES:
		_palace_gate(float(gt[0]), float(gt[1]), float(gt[2]), float(gt[3]), g, light)

	# The east portico (Mac photo check 2026-11-01: about 25 m wide): six columns before the
	# entrance, an entablature on them.
	for k in 6:
		var cv := -12.0 + k * 4.8
		_lbox(53.4, cv, 0.65, 0.65, g, g + 13.5, light, M_STONE)
	_lbox(53.4, 0.0, 1.5, 12.8, g + 13.5, g + 15.6, stone, M_STONE, light)
	_palace_name(54.95, g)

	# Tier one: walls to 67 m, a roof only on the corner towers (the shaft stands on the rest).
	_mode = M_MONUMENT
	var run1 := 0.0
	for i in tier.size():
		var a := tier[i]
		var b := tier[(i + 1) % tier.size()]
		_wall(a, b, g + 17.0, g + 67.0, _out(tier, a, b), stone, run1)
		run1 += a.distance_to(b)
	_mode = M_STONE
	for piece in Geometry2D.clip_polygons(tier, shaft):
		if not Geometry2D.is_polygon_clockwise(piece) and absf(_area(piece)) > 4.0:
			_cap(piece, g + 67.0, roof)
	for cr in P_CORNERS:
		var cu: float = (cr[0] + cr[2]) * 0.5
		var cv: float = (cr[1] + cr[3]) * 0.5
		var hu: float = (cr[2] - cr[0]) * 0.5
		var hv: float = (cr[3] - cr[1]) * 0.5
		var corner := _rect(cu, cv, hu, hv)
		_attic(corner, g + 67.0, 2.2, light)
		for q in 4:
			var pu: float = cu + (-hu + 1.3 if q % 2 == 0 else hu - 1.3)
			var pv: float = cv + (-hv + 1.3 if q < 2 else hv - 1.3)
			if not Geometry2D.is_point_in_polygon(_w(pu, pv), shaft):
				_pinnacle(pu, pv, 1.8, g + 67.0, 7.0, light)
		# A small stepped crown on each corner tower.
		_prism(_rect(cu, cv, 4.5, 4.5), g + 67.0, g + 73.0, light, roof, M_STONE, M_STONE)
		_pinnacle(cu, cv, 2.2, g + 73.0, 9.0, light)

	# The shaft: heavy corner piers and a set-back middle bay on each face, ribbed in stone.
	_prism(shaft, g + 67.0, g + 139.0, stone, roof, M_MONUMENT, M_STONE)
	for bay in P_BAYS:
		var nu: float = bay[2]
		var nv: float = bay[3]
		for k in 5:
			var t: float = -bay[4] + bay[4] * 0.2 + k * bay[4] * 0.4
			var ru: float = bay[0] + nu * 0.45 + absf(nv) * t
			var rv: float = bay[1] + nv * 0.45 + absf(nu) * t
			_lbox(ru, rv, 0.45 if nu != 0.0 else 0.5, 0.45 if nv != 0.0 else 0.5, g + 67.0, g + 121.5, light, M_STONE)
			_lbox(ru, rv, 0.45 if nu != 0.0 else 0.5, 0.45 if nv != 0.0 else 0.5, g + 123.0, g + 136.0, light, M_STONE)
	# A thin cornice band about five storeys under the top (Mac photo check 2026-11-01: the
	# shaft keeps one width up to its top cornice; no step at the 114 m terrace).
	var band: PackedVector2Array = Geometry2D.offset_polygon(shaft, 0.6, Geometry2D.JOIN_MITER)[0]
	_prism(band, g + 121.5, g + 123.0, light, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	_cap_holes(band, [shaft], g + 123.0, light)
	# The 30th-floor observation terrace (F, 2026-11-01): a 1.9 m ledge round the shaft at 114 m
	# (the real gallery runs inside the walls; the ledge is the walkway the visitors need, crowds.gd
	# DECKS `pkin_terrace`, 22.4 m from the centre) with a stone balustrade 1.1 m high.
	for su: float in [-1.0, 1.0]:
		_lbox(su * 21.5, 0.0, 1.9, 23.4, g + 113.5, g + 114.0, light, M_STONE, light.darkened(0.12))
		_lbox(0.0, su * 21.5, 23.4, 1.9, g + 113.5, g + 114.0, light, M_STONE, light.darkened(0.12))
		_lbox(su * 23.25, 0.0, 0.15, 23.4, g + 114.0, g + 115.1, light, M_STONE, light)
		_lbox(0.0, su * 23.25, 23.4, 0.15, g + 114.0, g + 115.1, light, M_STONE, light)
	# The shaft's top: an attic, big pinnacles on the corner piers, smaller ones between.
	_attic(shaft, g + 139.0, 3.0, light)
	for k in 4:
		var su := -1.0 if k % 2 == 0 else 1.0
		var sv := -1.0 if k < 2 else 1.0
		_pinnacle(su * 18.8, sv * 18.8, 3.4, g + 139.0, 14.0, light)
	for sd in [-1.0, 1.0]:
		_pinnacle(sd * 18.0, 0.0, 2.0, g + 139.0, 8.0, light)
		_pinnacle(0.0, sd * 18.0, 2.0, g + 139.0, 8.0, light)
	# A stepped plinth for the clock tier.
	_prism(_rect(0.0, 0.0, 12.5, 12.5), g + 139.0, g + 143.0, stone, roof, M_STONE, M_STONE)
	_attic(_rect(0.0, 0.0, 12.5, 12.5), g + 143.0, 1.6, light)

	# The clock tier (139-168 m): a dial on every face, an attic and pinnacles on top.
	var clock := _rect(0.0, 0.0, 8.5, 8.5)
	_prism(clock, g + 143.0, g + 168.0, stone, roof, M_MONUMENT, M_STONE)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		_dial(_w(nu * 8.62, nv * 8.62), g + 156.0, Vector2(_a * nu + _b * nv), 3.15)
	_attic(clock, g + 168.0, 2.0, light)
	for k in 4:
		_pinnacle(-7.4 if k % 2 == 0 else 7.4, -7.4 if k < 2 else 7.4, 1.8, g + 168.0, 9.0, light)

	# The lantern (168-188 m): tall dark arches between stone piers.
	var lantern := _rect(0.0, 0.0, 6.3, 6.3)
	_prism(lantern, g + 168.0, g + 188.0, stone, Color(0, 0, 0, 0), M_STONE)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		var n2: Vector2 = _a * nu + _b * nv
		var side := Vector2(-n2.y, n2.x)
		for k in 3:
			var c := _w(nu * 6.36, nv * 6.36) + side * (-3.6 + k * 3.6)
			_mode = M_STONE
			_quad(Vector3(c.x - side.x * 0.8, g + 171.0, c.y - side.y * 0.8), Vector3(c.x + side.x * 0.8, g + 171.0, c.y + side.y * 0.8),
					Vector3(c.x + side.x * 0.8, g + 185.0, c.y + side.y * 0.8), Vector3(c.x - side.x * 0.8, g + 185.0, c.y - side.y * 0.8),
					Vector3(n2.x, 0, n2.y), Color("#3a3640"))
	_attic(lantern, g + 188.0, 1.4, light)

	# The crown: a patina pyramid, then the gilded spire to 237 m.
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 6.0, 6.0), g + 188.0, _rect(0.0, 0.0, 2.4, 2.4), g + 203.0, PATINA)
	# The spire's foot: a dark bronze lantern (Mac photo check 2026-11-01), then the gold spire.
	_prism(_rect(0.0, 0.0, 1.8, 1.8), g + 200.5, g + 208.0, SPIRE_BRONZE, SPIRE_BRONZE, M_STONE, M_STONE)
	_mode = M_GOLD
	_frustum(_rect(0.0, 0.0, 1.6, 1.6), g + 208.0, _rect(0.0, 0.0, 0.9, 0.9), g + 222.0, SPIRE_GOLD)
	_frustum(_rect(0.0, 0.0, 0.9, 0.9), g + 222.0, _rect(0.0, 0.0, 0.15, 0.15), g + 237.0, SPIRE_GOLD)
	# Two rings on the spire.
	_prism(_rect(0.0, 0.0, 1.3, 1.3), g + 214.0, g + 215.0, SPIRE_GOLD, SPIRE_GOLD, M_GOLD, M_GOLD)
	_prism(_rect(0.0, 0.0, 1.0, 1.0), g + 225.0, g + 225.8, SPIRE_GOLD, SPIRE_GOLD, M_GOLD, M_GOLD)
	_palace_venues(g)


## The Palace from the Blender model: every triangle of the glb into the city mesh with the
## material code and colour its material name carries (`M<code>_<rrggbb>`), the wall UVs from
## UV, the wall's top from UV2.y, and the glb's own normals (round columns and the drum shade
## smooth). The clocks, the gates, the collision and the venues stay in code. False if the
## file is missing (the code model is built instead).
func _palace_glb(outer: PackedVector2Array, g: float) -> bool:
	var surfaces := palace_glb_surfaces(palace_glb_path())
	if surfaces.is_empty():
		return false
	for surf: Dictionary in surfaces:
		var parts := str(surf["mat"]).trim_prefix("M").split("_")
		var mode := float(parts[0])
		var pigment := String(parts[1])
		var base_colour := Color("#" + pigment)
		var vs: PackedVector3Array = surf["vs"]
		var ns: PackedVector3Array = surf["ns"]
		var uv: PackedVector2Array = surf["uv"]
		var uv2: PackedVector2Array = surf["uv2"]
		var idx: PackedInt32Array = surf["idx"]
		for t in range(0, idx.size(), 3):
			var a := vs[idx[t]]
			var b := vs[idx[t + 1]]
			var c := vs[idx[t + 2]]
			var lo := Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z)))
			var hi := Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z)))
			if _in_south_porch(a, b, c) or _palace_replaced(pigment, mode, lo, hi):
				continue
			_mode = mode
			if mode == M_MONUMENT:
				var dressed := absf(lo.y - 1.6) < 0.02 and _palace_dressed_face(a, b, c)
				var roof_attic := absf(lo.y - 17.0) < 0.02 and absf(hi.y - 21.6) < 0.02 \
						and (lo.x > 27.9 or hi.x < -52.9) and (lo.z > 68.2 or hi.z < -69.7)
				if dressed or roof_attic:
					_mode = M_STONE
			var col := _palace_pigment(pigment, base_colour, lo.y, hi.y, (a + b + c) / 3.0)
			var p: Array[Vector3] = []
			var n: Array[Vector3] = []
			var u: Array[Vector2] = []
			for k in 3:
				var i := idx[t + k]
				var q := vs[i]
				var w := _w(q.x, q.z)
				p.append(Vector3(w.x, g + q.y, w.y))
				var nq := ns[i]
				var nw := _a * nq.x + _b * nq.z
				n.append(Vector3(nw.x, nq.y, nw.y).normalized())
				# glTF flips V (v' = 1 - v): turn the metres above the ground back.
				u.append(Vector2(-1.0, -1.0) if uv[i].x < 0.0 else Vector2(uv[i].x, 1.0 - uv[i].y))
			var top := 1.0 - uv2[idx[t]].y
			# The projector's terrace height (tools/blender/pkin.py lamp_level) into the vertex
			# alpha, 0.75 + metres / 1024: building.gdshader's floodlight() fades the light up
			# from it. Alpha 1 (every other model) keeps the shader's own falloff.
			col.a = 0.75 + clampf(uv2[idx[t]].x, 0.0, 250.0) / 1024.0
			var fn := (p[1] - p[0]).cross(p[2] - p[0])
			if fn.length_squared() < 1e-10:
				continue
			fn = fn.normalized()
			# The glb's winding is outward: keep the face normal on the side the corners face.
			if fn.dot(n[0] + n[1] + n[2]) < 0.0:
				fn = -fn
			_tri_smooth(p, n, fn, col, u, top)
	_mode = M_STONE
	# What stays in code: the car's collision, the clocks, the courtyard gates, the venues.
	_collide(outer)
	for f in 4:
		var nu: float = [1.0, -1.0, 0.0, 0.0][f]
		var nv: float = [0.0, 0.0, 1.0, -1.0][f]
		# The clocks sit over the arcade on the 12.6 m tier (the photos), not under it.
		_dial(_w(nu * 6.42, nv * 6.42), g + 178.0, Vector2(_a * nu + _b * nv), 3.6)
	for gate in P_GATES:
		_palace_gate(float(gate[0]), float(gate[1]), float(gate[2]), float(gate[3]), g, SANDSTONE_LIGHT)
	for porch: Array in P_PORCHES:
		_palace_south_porch(porch, g)
	_palace_roofscape(g)
	_palace_refit_fronts(g)
	_palace_name(54.05, g)
	_palace_venues(g)
	return true


## Ends of the long walls between the little porches and the links into the four wings.
## The exact GLB edges let the pour drop the procedural slits on these faces alone.
const P_BAY_FRONTS := [
	[Vector2(-86.950, -110.191), Vector2(-86.836, -78.051), Vector2.LEFT, 4],
	[Vector2(-85.565, 78.336), Vector2(-85.421, 111.870), Vector2.LEFT, 4],
	[Vector2(83.946, -111.019), Vector2(84.067, -79.195), Vector2.RIGHT, 4],
	[Vector2(85.380, 76.782), Vector2(85.629, 108.546), Vector2.RIGHT, 4],
	[Vector2(-48.575, 73.911), Vector2(-48.493, 109.973), Vector2.RIGHT, 4],
	[Vector2(49.687, 74.659), Vector2(49.766, 109.551), Vector2.LEFT, 4],
	[Vector2(-48.575, 73.911), Vector2(-17.545, 73.935), Vector2.DOWN, 3],
	[Vector2(17.486, 74.644), Vector2(49.687, 74.659), Vector2.DOWN, 3],
	[Vector2(-49.434, -110.176), Vector2(-49.306, -76.010), Vector2.RIGHT, 4],
	[Vector2(47.929, -110.177), Vector2(47.996, -76.139), Vector2.LEFT, 4],
	[Vector2(-49.306, -76.010), Vector2(-17.738, -76.011), Vector2.UP, 3],
	[Vector2(16.428, -76.139), Vector2(47.996, -76.139), Vector2.UP, 3],
]

## Four missing porches: centre south/north and the two northern wing ends.
## Each gives the opening's u limits, inner v and column-line v (whose sign faces out).
const P_OPEN_PORCHES := [
	Vector4(-7.74, 7.99, 64.58, 68.30), Vector4(-8.44, 7.42, -68.0, -71.23),
	Vector4(-75.78, -61.06, -130.20, -131.93), Vector4(59.30, 73.12, -130.76, -132.62),
]


static func _palace_dressed_face(a: Vector3, b: Vector3, c: Vector3) -> bool:
	var pa := Vector2(a.x, a.z)
	var pb := Vector2(b.x, b.z)
	var pc := Vector2(c.x, c.z)
	for front: Array in P_BAY_FRONTS:
		var start: Vector2 = front[0]
		var end: Vector2 = front[1]
		if Geometry2D.get_closest_point_to_segment(pa, start, end).distance_squared_to(pa) < 0.0144 \
				and Geometry2D.get_closest_point_to_segment(pb, start, end).distance_squared_to(pb) < 0.0144 \
				and Geometry2D.get_closest_point_to_segment(pc, start, end).distance_squared_to(pc) < 0.0144:
			return true
	return false


static func _palace_replaced(pigment: String, mode: float, lo: Vector3, hi: Vector3) -> bool:
	if hi.y < 16.82:
		for porch: Vector4 in P_OPEN_PORCHES:
			var south := porch.w > 0.0
			var past_back := lo.z > porch.z if south else hi.z < porch.z
			if lo.x > porch.x and hi.x < porch.y and past_back:
				return true
	if pigment == "71767a" and lo.y >= 25.99 and hi.x < -82.0:
		return true  # the drum's vent box gives way to a lantern
	if mode > M_ATTIC and absf(lo.y - 30.0) < 0.02 and absf(hi.y - 31.4) < 0.02:
		return true  # north and south entrance crowns have a real inner wall
	if lo.y >= 66.99 and hi.y > 67.04 and hi.y < 82.05:
		for corner: Array in P_CORNERS:
			var u: float = (corner[0] + corner[2]) * 0.5
			var v: float = (corner[1] + corner[3]) * 0.5
			if lo.x > u - 4.55 and hi.x < u + 4.55 and lo.z > v - 4.55 and hi.z < v + 4.55:
				return true
	return pigment == "3a3640" and lo.y >= 126.99 and hi.y < 135.05


static func _palace_pigment(pigment: String, col: Color, y0: float, y1: float, at: Vector3) -> Color:
	match pigment:
		"8f877a":
			if absf(y1 - 22.5) < 0.02:
				return P_FELT
			return P_LINK_ROOF
		"8d9398":
			return Color("#5f5e5b")  # the raised block round the Congress Hall's drum: dark felt
		"7c8186":
			return Color("#a59e90") if y1 < 25.0 else Color("#bab4a8")
		"959ca1":
			return Color("#bfbab0") if y1 < 25.0 else Color("#555457")
		"c7b490":
			return SANDSTONE.darkened(0.08)
		"d8c49c":
			if y0 < 16.9:
				return SANDSTONE
			return SANDSTONE.darkened(0.06 if y0 < 66.0 else 0.10)
	# The Blender stone variants carry their own step and cornice shading. Move them together.
	if y1 < 198.0 and col.r > 0.67 and col.r > col.g and col.g > col.b and col.r - col.b > 0.14:
		col = Color(col.r - 0.025, col.g + 0.004, col.b + 0.069)
		if y0 >= 49.0:
			col = col.darkened(0.035)
		if y1 < 15.0 and (absf(at.z) > 64.0 or at.x > 52.0) and y1 - y0 > 3.0:
			col = col.lerp(P_COLUMN_STONE, 0.38)
	return col


## The low volumes read from the orbit first: felt terraces, the hall's drum and the west rooflight.
func _palace_roofscape(g: float) -> void:
	for i in 4:
		var wing: Array = P_WINGS[i]
		var u: float = (wing[0] + wing[2]) * 0.5
		var v: float = (wing[1] + wing[3]) * 0.5
		var hu: float = (wing[2] - wing[0]) * 0.5
		var hv: float = (wing[3] - wing[1]) * 0.5
		var deck := g + 22.5
		_strip(_rect(u, v, hu - 0.86, hv - 0.86), _rect(u, v, hu - 0.48, hv - 0.48),
				deck + 0.06, SANDSTONE_LIGHT)
		var bank: float = [-1.0, 1.0, -1.0, 1.0][i]
		for dv: float in [-15.0, -3.0, 11.0, 18.0]:
			_lbox(u - 7.7 * bank, v + dv, 0.65, 0.58, deck - 0.04, deck + 0.48,
					P_RECESS, M_STONE, P_FELT.darkened(0.16))
		for dv: float in [-17.0, 4.0, 14.0]:
			_lbox(u + 7.0 * bank, v + dv + bank, 0.54, 0.64, deck - 0.04, deck + 0.65,
					P_RECESS, M_STONE, P_FELT.lightened(0.12))
		if i >= 2:
			_lbox(u + bank * 2.0, v + 5.0 * bank, 2.45, 1.8, deck - 0.04, deck + 1.1,
					P_FELT.darkened(0.18), M_STONE, Color("#a4a19a"))
			kit_pitch_rooflight(Vector3(u - bank * 2.0, deck + 0.16, v - 9.0 * bank),
					Vector2(3.0, 2.0), Vector2.ZERO, P_FELT.lightened(0.20), PAL_GLASS_STEEL)
		else:
			_lbox(u + bank * 2.8, v - 7.0, 1.1, 0.84, deck - 0.04, deck + 0.38,
					P_RECESS, M_STONE, P_FELT.lightened(0.24))
	var hall := _w(-86.0, 0.0)
	_strip(_circle(hall, 20.44, 24), _circle(hall, 20.96, 24), g + 26.06, Color("#c8c6bf"))
	# The hall's half-round outer roof is green with moss, between the drum and the parapet.
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for k in 17:
		var t := lerpf(PI * 0.5, PI * 1.5, k / 16.0)
		inner.append(_w(-86.0 + cos(t) * 27.4, -0.7 + sin(t) * 27.0))
		outer.append(_w(-86.0 + cos(t) * 37.0, -0.7 + sin(t) * 36.4))
	for k in 16:
		_cap_piece(PackedVector2Array([inner[k], outer[k], outer[k + 1], inner[k + 1]]), g + 18.06, P_HALL_MOSS)
	kit_lantern(-86.0, 0.0, g + 26.0, 1.7, 1.17, SANDSTONE_LIGHT, P_COLUMN_STONE, PAL_GLASS_STEEL, 6)
	kit_rooflight_grid(Rect2(-50.7, -17.5, 14.8, 35.0), g + 18.0, Vector2i(6, 11),
			Color("#54856b"), Color("#244b43"))
	for u: float in [-25.5, 25.0]:
		var deck := g + 18.32
		_lbox(u, 54.0, 6.1, 16.8, g + 17.93, deck, P_COPPER_ROOF.darkened(0.17), M_STONE, P_COPPER_ROOF)
		for k in 5:
			var v := 40.8 + 6.6 * k
			_cap_piece(_rect(u, v, 5.83, 3.15), deck + 0.04, P_COPPER_ROOF.lightened(0.04 * (k % 3)))
		for v: float in [46.3, 61.7]:
			kit_pitch_rooflight(Vector3(u + 1.5, deck + 0.23, v), Vector2(2.6, 1.55),
					Vector2.ZERO, SANDSTONE_LIGHT.darkened(0.18), PAL_GLASS_STEEL)
	for v: float in [52.4, -56.0]:
		kit_roof_parapet(Rect2(-10.8, v - 7.2, 21.6, 14.4), g + 29.94, g + 30.08,
				g + 33.15, SANDSTONE_LIGHT, P_COLUMN_STONE, 0.82)
		_cap_piece(_rect(0.0, v, 10.0, 6.4), g + 30.08, P_RECESS)
		_lbox(0.0, v, 2.0, 1.2, g + 30.03, g + 30.76, P_RECESS, M_STONE, P_FELT)
	for corner: Array in P_CORNERS:
		var u: float = (corner[0] + corner[2]) * 0.5
		var v: float = (corner[1] + corner[3]) * 0.5
		kit_roof_parapet(Rect2(u - 5.5, v - 5.5, 11.0, 11.0), g + 66.94, g + 67.11,
				g + 70.25, SANDSTONE_LIGHT, P_COLUMN_STONE, 0.72)
		_cap_piece(_rect(u, v, 4.84, 4.84), g + 67.11, P_RECESS)
		_lbox(u, v, 1.14, 1.35, g + 67.05, g + 68.0, P_FELT, M_STONE, SANDSTONE_LIGHT.darkened(0.24))
	kit_roof_parapet(Rect2(-16.7, -16.7, 33.4, 33.4), g + 138.94, g + 139.06,
			g + 140.45, SANDSTONE_LIGHT, P_COLUMN_STONE, 0.62)


## All street work is drawn in kit fronts and then returns the caller to the Palace frame.
func _palace_refit_fronts(g: float) -> void:
	var origin := _o
	var east := _a
	var south := _b
	var night := _night
	var night_top := _night_top
	var night_use := _night_use
	for porch: Vector4 in P_OPEN_PORCHES:
		var out := signf(porch.w)
		var back := origin + south * porch.z
		var width := kit_front_out(back + east * porch.x, back + east * porch.y, south * out)
		_palace_open_porch(width, absf(porch.w - porch.z), g)
	for front: Array in P_BAY_FRONTS:
		var a: Vector2 = front[0]
		var b: Vector2 = front[1]
		var out: Vector2 = front[2]
		var width := kit_front_out(origin + east * a.x + south * a.y, origin + east * b.x + south * b.y,
				east * out.x + south * out.y)
		var rhythm: Array = [-0.58, 1.0, 1.0, 1.0, -0.58]
		if front[3] == 4:
			rhythm.insert(3, 1.0)
		kit_face(0.06)
		kit_night("public_dark", 16.8)
		for u: float in kit_rhythm(0.0, width, rhythm):
			kit_casement(u, g + 3.3, 9.5, 1.02, Color("#716b61"), PAL_GLASS_DARK,
					Bars.CROSS, false, SANDSTONE_LIGHT)
			kit_casement(u, g + 14.6, 1.25, 0.68, Color("#756d61"), PAL_GLASS_DARK,
					Bars.NONE, false, Color.TRANSPARENT, false)
	for side in 4:
		_o = origin
		_a = east
		_b = south
		_palace_shaft_front(side, g)
	_o = origin
	_a = east
	_b = south
	kit_face(0.0)
	_night = night
	_night_top = night_top
	_night_use = night_use


func _palace_open_porch(width: float, depth: float, g: float) -> void:
	var architrave := g + 13.7
	var landing := g + 0.92
	var mid := width * 0.5
	var reach := depth + 0.85
	kit_wall(0.0, width, g - 0.3, g + 16.75, Color(P_PORCH_SHADE, 0.75))
	kit_face(0.06)
	for i in 3:
		var u := mid + (i - 1) * (width - 2.8) * 0.25
		kit_shop_pane(u, landing, g + 7.8, 1.22, P_PORCH_DOOR, PAL_GLASS_DARK)
		kit_night_pane(u, g + 1.35, g + 5.65, 0.73, 0.16, Color("#94704a"), false)
		kit_casement(u, g + 9.3, 1.2, 0.67, SANDSTONE_LIGHT, PAL_GLASS_DARK, Bars.NONE, false)
	_lbox(mid, reach * 0.5, mid - 0.08, reach * 0.5, g - 0.25, landing,
			SANDSTONE, M_STONE, SANDSTONE_LIGHT)
	for i in 3:
		_lbox(mid, reach + 0.35 + i * 0.7, mid - 0.25, 0.35, g - 0.25, g + (3 - i) * 0.23,
				SANDSTONE, M_STONE, SANDSTONE_LIGHT)
	_lbox(mid, reach * 0.5, mid - 0.2, reach * 0.5, architrave, g + 16.72,
			Color(SANDSTONE_LIGHT, 0.75), M_STONE, SANDSTONE_LIGHT)
	_soffit(_rect(mid, reach * 0.5, mid - 0.2, reach * 0.5), architrave, P_PORCH_SHADE)
	kit_colonnade(1.25, width - 1.25, 4, depth, landing - 0.03, architrave + 0.13,
			Color(P_COLUMN_STONE, 0.75), 0.68, Order.CORINTHIAN)
	_collide(_rect(mid, (reach + 2.1) * 0.5, mid - 0.08, (reach + 2.1) * 0.5))


## Five tall rectangular slots in the middle, with an arched opening in each corner pier.
func _palace_shaft_front(side: int, g: float) -> void:
	var bay: Array = P_BAYS[side]
	var at := _w(bay[0], bay[1])
	var out := _a * float(bay[2]) + _b * float(bay[3])
	var along := Vector2(out.y, -out.x)
	var half := float(bay[4])
	var shaft := _lpoly(P_SHAFT)
	for sign_u: float in [-1.0, 1.0]:
		var corner := at + along * sign_u * (half + 5.4)
		for i in shaft.size():
			var a := shaft[i]
			var b := shaft[(i + 1) % shaft.size()]
			var hit: Variant = Geometry2D.segment_intersects_segment(corner - out, corner + out * 3.0, a, b)
			if hit == null:
				continue
			var normal := _out(shaft, a, b)
			kit_round_window(Vector2(hit) + normal * 0.06, (b - a).normalized(), normal, g + 126.3, g + 132.1,
					1.3, SANDSTONE_LIGHT.darkened(0.07), P_RECESS.darkened(0.28), 0.32, M_STONE)
			break
	half -= 0.22
	var span := kit_front_out(at - along * half, at + along * half, out)
	# The back wall clears the imported ribs. Stone piers in front leave a real shaded reveal.
	kit_face(0.97)
	kit_wall(0.0, span, g + 124.7, g + 137.48, SANDSTONE.darkened(0.11))
	var axes: Array = []
	for i in 5:
		var u := (i + 0.5) * span / 5.0
		kit_casement(u, g + 126.3, 7.05, 1.18, P_RECESS, PAL_GLASS_DARK,
				Bars.NONE, false, Color.TRANSPARENT, false)
		kit_casement(u, g + 134.55, 1.5, 1.03, P_RECESS, PAL_GLASS_DARK,
				Bars.NONE, false, Color.TRANSPARENT, false)
		if i % 2 == 0:
			kit_night_pane(u, g + 127.0, g + 132.9, 0.98, 0.17, Color("#a58860"), false)
		if i < 4:
			axes.append((i + 1.0) * span / 5.0)
	kit_pier_slots(axes, g + 125.5, g + 136.7, 0.9, 0.72, SANDSTONE_LIGHT.darkened(0.06))
	kit_ledge(0.0, span, g + 125.55, 0.33, SANDSTONE_LIGHT.darkened(0.08), 0.66)
	# The upper cornice is 1.10 m proud of the shaft. Stand the strip 5 cm ahead of it.
	var edge: int = [12, 2, 17, 7][side]
	span = kit_front_out(shaft[edge], shaft[edge + 1], out)
	kit_face(1.02)
	kit_edge_line(Vector2(0.35, g + 138.75), Vector2(span - 0.35, g + 138.75),
			Color("#bfa276"), 0.25, M_NIGHT_LAMP)


## The two tall porches on the south ends of the front wings (F's route pass, 2026-12-25; the 3D view and street
## photos): six columns in a row and one behind each end, on four broad steps, under the wing's own roof edge. The
## map's outline counts the porches as house, so the Blender model has walls there: _in_south_porch leaves them out.
## Each its outline from west to east, (u, v).
const P_PORCHES := [
	[[[57.1, 127.1], [57.1, 130.1], [61.3, 130.0], [61.3, 132.3], [75.1, 132.4], [75.1, 129.9], [78.8, 129.9], [78.8, 123.9]]],
	[[[-77.1, 124.4], [-77.1, 130.2], [-72.6, 130.3], [-72.6, 132.4], [-59.4, 132.4], [-59.3, 129.7], [-55.4, 129.7], [-55.5, 124.0]]],
]
const P_PORCH_TOP := 13.6     # the columns' top; the stone over them runs up to the cornice (16.8 m)
const P_PORCH_FLOOR := 1.0
const P_PORCH_SHADE := Color("#a89d88")
const P_PORCH_DOOR := Color("#33302c")


## Whether a triangle of the Palace model (its own frame) is a wall, plinth or column where a south porch is open.
static func _in_south_porch(a: Vector3, b: Vector3, c: Vector3) -> bool:
	if maxf(a.y, maxf(b.y, c.y)) > 16.85:
		return false
	for porch: Array in P_PORCHES:
		var ring: Array = porch[0]
		var u0: float = ring[0][0] - 0.3
		var u1: float = ring[ring.size() - 1][0] + 0.3
		var inside := true
		for q: Vector3 in [a, b, c]:
			inside = inside and q.x > u0 and q.x < u1 and q.z > 123.8
		if inside:
			return true
	return false


func _palace_south_porch(porch: Array, g: float) -> void:
	var stone := Color(SANDSTONE, 0.75)          # alpha: the floodlight's foot at the ground, as the model's own walls
	var light := Color(SANDSTONE_LIGHT, 0.75)
	var shade := Color(P_PORCH_SHADE, 0.75)
	var ring: Array = porch[0]
	var last := ring.size() - 1
	var u0: float = ring[0][0]
	var u1: float = ring[last][0]
	var back := minf(ring[0][1], ring[last][1])
	var mid := (u0 + u1) * 0.5
	# the back wall in the porch's shade, with five tall doors and a row of small windows over them
	_mode = M_STONE
	_wall(_w(u0, back), _w(u1, back), g - 0.4, g + 16.8, _b, shade)
	if ring[0][1] > back:   # the neighbour bay stands further out: its flank
		_wall(_w(u0, back), _w(u0, ring[0][1]), g - 0.4, g + 16.8, _a, stone)
	for k in 5:
		var u := mid + (k - 2) * 3.9
		_wall(_w(u - 0.95, back + 0.08), _w(u + 0.95, back + 0.08), g + P_PORCH_FLOOR, g + 7.4, _b, P_PORCH_DOOR)
		_wall(_w(u - 0.8, back + 0.08), _w(u + 0.8, back + 0.08), g + 9.4, g + 11.4, _b, P_PORCH_DOOR)
	# the stone the columns carry, along the outline, and its underside
	var out := PackedVector2Array()
	for q: Array in ring:
		out.append(_w(q[0], q[1]))
	for i in last:
		var a := out[i]
		var b := out[i + 1]
		var along := (b - a).normalized()
		var n := Vector2(-along.y, along.x)     # the outline runs east, so its south is out
		_wall(a, b, g + P_PORCH_TOP, g + 16.8, n, stone)
		_wall(a - n * 1.6, b - n * 1.6, g + P_PORCH_TOP, g + 16.8, -n, shade)
	# the floor and three steps before it
	var front: float = 132.4
	_lbox(mid, (back + front) * 0.5, (u1 - u0) * 0.5, (front - back) * 0.5, g - 0.3, g + P_PORCH_FLOOR, light, M_STONE, light)
	for k in 3:
		_lbox(mid, front + 0.35 + k * 0.7, (u1 - u0) * 0.5 - 0.4, 0.35, g - 0.3, g + P_PORCH_FLOOR * (3 - k) / 4.0, light, M_STONE, light)
	# the columns
	for k in 6:
		var u := lerpf(u0 + 1.5, u1 - 1.5, k / 5.0)
		_column(u, (129.1 if k == 0 or k == 5 else 131.4), 0.78, g + P_PORCH_FLOOR, g + P_PORCH_TOP, light)
	for u: float in [u0 + 1.5, u1 - 1.5]:
		_column(u, back + 2.0, 0.78, g + P_PORCH_FLOOR, g + P_PORCH_TOP, light)
	# the car stops at the lowest step: the map's outline follows the columns, not the floor's corners
	_collide(_rect(mid, (back + front + 2.1) * 0.5, (u1 - u0) * 0.5, (front + 2.1 - back) * 0.5))


## A gate in the Palace's base on the west-facing wall at plane u (the wall faces -u): a dark
## opening of width w and height h at v, under a sandstone surround standing 0.3 m out, closed
## by a steel gate of vertical bars. Opaque boxes only (M_STONE, no new material).
func _palace_gate(u: float, v: float, w: float, h: float, g: float, light: Color) -> void:
	var hw := w * 0.5
	# the opening: dark, just in front of the wall so it does not fight the facade
	var a := _w(u - 0.05, v - hw)
	var b := _w(u - 0.05, v + hw)
	_mode = M_STONE
	_wall(a, b, g - 0.4, g + h, -_a, P_GATE_DARK)
	# the surround: two jambs and a lintel with a keystone
	_lbox(u - 0.15, v - hw - 0.35, 0.15, 0.35, g - 0.4, g + h, light, M_STONE)
	_lbox(u - 0.15, v + hw + 0.35, 0.15, 0.35, g - 0.4, g + h, light, M_STONE)
	_lbox(u - 0.18, v, 0.18, hw + 0.7, g + h, g + h + 0.8, light, M_STONE)
	_lbox(u - 0.24, v, 0.24, 0.45, g + h - 0.3, g + h + 0.95, light, M_STONE)
	# the steel gate: a top and a bottom rail, bars about every 0.3 m
	_lbox(u - 0.12, v, 0.04, hw, g + 0.15, g + 0.3, P_GATE_STEEL, M_STONE)
	_lbox(u - 0.12, v, 0.04, hw, g + h - 0.45, g + h - 0.3, P_GATE_STEEL, M_STONE)
	var n := int(w / 0.3)
	for k in n + 1:
		var bv := v - hw + 0.15 + (w - 0.3) * float(k) / float(n)
		_lbox(u - 0.12, bv, 0.03, 0.03, g, g + h - 0.3, P_GATE_STEEL, M_STONE)
## The venues' lit names on the faces the camera sees (+v, BEHIND_FACE), over their real doors
## (OSM's amenity points, docs/inventory/osm_candidates.json): [lines, u, v (the face), y0, y1
## over the ground, most width, tube]. Kinoteka over the south block's door, the bar Kulturalna
## beside it, Teatr Dramatyczny on the south-east pavilion's end, Muzeum Techniki on the
## south-west one's, Sala Kongresowa on the hall's south front over the base's roof and the
## 30th-floor terrace's name under its ledge (Teatr Studio's name is cut in its portico, below). Real names: they are public stages and museums (place names).
const PKIN_SIGNS := [
	[["KINOTEKA"], 0.0, 69.25, 7.0, 10.0, 12.5, Color(1.0, 0.72, 0.25)],
	[["KULTURALNA"], 14.7, 60.25, 3.6, 5.0, 4.6, Color(1.0, 0.45, 0.35)],
	[["TEATR", "DRAMATYCZNY"], 68.2, 132.45, 15.5, 21.0, 12.5, Color(1.0, 0.9, 0.7)],
	[["MUZEUM", "TECHNIKI"], -66.0, 132.55, 15.5, 21.0, 11.5, Color(0.75, 0.9, 1.0)],
	[["SALA", "KONGRESOWA"], -72.6, 33.45, 18.4, 22.3, 14.0, Color(1.0, 0.86, 0.55)],
	[["TARAS", "30 PIĘTRO"], 0.0, 21.75, 103.5, 110.5, 18.0, Color(1.0, 0.86, 0.55)],
]
## Teatr Studio's portico and Bar Studio (F's photos 2026-11-07: the portico by day and at dusk,
## the bar in the colonnade, the forecourt's corten planters). The portico fills the recess in
## the north-east wing's east front (u 84.2 back wall, the bays' fronts at u 89.3, v -110.9 to
## -79.1): six columns on a platform with four steps down to the square, the entablature with
## TEATR STUDIO cut in it, THE FUTURE SHOULD ALWAYS BE BETTER in neon on the band over it,
## pale-blue poster banners in the middle bays and orange ones in the outer two, warm lights
## strung between the columns, the bar's glazed doors lit at the back. Bar Studio's tables
## stand in the colonnade and under pale-blue umbrellas on the square at the steps' foot, with
## potted palms between them and the lit BAR letters on the north cheek of the steps.
const PKIN_PORT_U := Vector2(84.2, 89.3)
const PKIN_PORT_V := Vector2(-110.9, -79.1)
const PKIN_COL_U := 87.9
const PKIN_COL_R := 0.8
const PKIN_PLATFORM := 0.9
const PKIN_STEP_DEEP := 0.5
const PKIN_UMBRELLA := Color("#9db3bd")
const PKIN_BANNERS := [Color("#d0613a"), Color("#b9cfd6"), Color("#a7bfcb"), Color("#b9cfd6"), Color("#d0613a")]
const PKIN_PALMS := [[92.3, -103.0], [92.3, -97.0], [92.3, -91.0], [92.3, -85.0], [92.3, -109.0], [92.3, -80.5]]
## Plac Nowego Sąsiedztwa's corten planters (Teatr Studio's square, 2024): [u, v, kind] on the
## forecourt beyond the tables; kind 0 a round-crowned tree, 1 a spiral topiary. Wooden bench
## tops on their west and south sides.
const PKIN_PLANTERS := [[107.0, -107.0, 0], [107.0, -93.0, 1], [107.0, -79.0, 0], [115.0, -100.0, 0],
		[115.0, -86.0, 0], [123.0, -107.0, 1], [123.0, -79.0, 0]]
const PKIN_CORTEN := Color("#8b4a26")
const PKIN_WOOD := Color("#b98552")
## "Zieleń nad betonem" (Teatr Studio, 2022): the 40 m² bed cut into the slab, a ginkgo in the
## middle among sage, verbena, cranesbill, coneflowers and white anemones. [u0, v0, u1, v1].
const PKIN_BED := [112.0, -71.0, 120.0, -66.0]


## The columns' v, evenly across the recess.
static func pkin_columns() -> Array:
	var out: Array = []
	for i in 6:
		out.append(lerpf(PKIN_PORT_V.x + 2.6, PKIN_PORT_V.y - 2.6, i / 5.0))
	return out


## PAŁAC KULTURY I NAUKI in red neon on the main portico's entablature (F's photos, 2026-11-13:
## red tubes over the columns on Marszałkowska, lit at night), on its +u face at u.
func _palace_name(u: float, g: float) -> void:
	_pkin_row(["PAŁAC", "KULTURY", "I", "NAUKI"], u, 0.0, g + 13.75, 1.7, 1.4, Color(1.0, 0.16, 0.12))


func _palace_venues(g: float) -> void:
	for s: Array in PKIN_SIGNS:
		var at := _w(float(s[1]), float(s[2]))
		_dtc_words(s[0], at, _b, g + float(s[3]), g + float(s[4]), float(s[5]), 4.0, s[6])
	_pkin_portico(g)
	_pkin_bar()
	_pkin_square()


func _pkin_portico(g: float) -> void:
	var u0 := PKIN_PORT_U.x
	var u1 := PKIN_PORT_U.y
	var v0 := PKIN_PORT_V.x
	var v1 := PKIN_PORT_V.y
	var vc := (v0 + v1) * 0.5
	var hv := (v1 - v0) * 0.5
	var front := _w(u1, vc)
	var gp: float = map.terrain_height(front.x, front.y)
	var top := gp + PKIN_PLATFORM
	_mode = M_STONE
	# The platform and the four steps down to the square.
	_prism(_rect((u0 + u1) * 0.5, vc, (u1 - u0) * 0.5, hv), gp - 0.3, top, SANDSTONE.darkened(0.05), SANDSTONE_LIGHT, M_STONE, M_STONE)
	for k in 4:
		var su := u1 + PKIN_STEP_DEEP * (k + 0.5)
		var sy := top - PKIN_PLATFORM * (k + 1) / 5.0
		_prism(_rect(su, vc, PKIN_STEP_DEEP * 0.5, hv), gp - 0.3, sy, SANDSTONE.darkened(0.08), SANDSTONE_LIGHT.darkened(0.03), M_STONE, M_STONE)
	# The cheeks at the steps' ends (BAR stands on the north one).
	var cheek_u := u1 + PKIN_STEP_DEEP * 2.0
	for cv: float in [v0 - 1.0, v1 + 1.0]:
		_prism(_rect(cheek_u, cv, PKIN_STEP_DEEP * 2.0 + 0.1, 1.0), gp - 0.3, top + 0.2, SANDSTONE.darkened(0.06), SANDSTONE_LIGHT, M_STONE, M_STONE)
	_collide(_rect((u0 + u1 + PKIN_STEP_DEEP * 4.0) * 0.5, vc, (u1 - u0 + PKIN_STEP_DEEP * 4.0) * 0.5, hv + 2.0))
	# The bar's doors at the back of the colonnade: a tall lit door on the axis, two lower beside it.
	_mode = M_PAVILION
	for d: Array in [[vc, 2.0, 5.2], [vc - 6.6, 1.5, 4.2], [vc + 6.6, 1.5, 4.2]]:
		_wall(_w(u0 + 0.05, float(d[0]) - float(d[1])), _w(u0 + 0.05, float(d[0]) + float(d[1])), top, top + float(d[2]), _a, Color("#c9a35f"))
	_mode = M_STONE
	# The columns, and the entablature over them to the base's top.
	var cols := pkin_columns()
	for cv: float in cols:
		_column(PKIN_COL_U, cv, PKIN_COL_R, top, g + 11.8, SANDSTONE_LIGHT)
	_prism(_rect((u0 + u1) * 0.5, vc, (u1 - u0) * 0.5, hv), g + 11.8, g + 18.0, SANDSTONE_LIGHT, SANDSTONE.darkened(0.12), M_STONE, M_STONE)
	_prism(_rect((u0 + u1 + 0.6) * 0.5, vc, (u1 - u0 + 0.6) * 0.5, hv), g + 14.6, g + 15.0, SANDSTONE_LIGHT.lightened(0.05), SANDSTONE_LIGHT, M_STONE, M_STONE)
	# The banners between the columns, a little behind their faces.
	for i in 5:
		var a: float = cols[i] + PKIN_COL_R + 0.3
		var b: float = cols[i + 1] - PKIN_COL_R - 0.3
		var w := (b - a) if i in [1, 2, 3] else 1.2
		var mv := (a + b) * 0.5
		var p0 := _w(PKIN_COL_U - 0.1, mv - w * 0.5)
		var p1 := _w(PKIN_COL_U - 0.1, mv + w * 0.5)
		var y0 := top + (2.6 if i in [1, 2, 3] else 3.2)
		var y1 := top + 8.6
		_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), Vector3(_a.x, 0, _a.y), PKIN_BANNERS[i])
	# Warm lights strung between the columns' fronts.
	for i in 5:
		var a := _w(PKIN_COL_U + PKIN_COL_R, cols[i])
		var b := _w(PKIN_COL_U + PKIN_COL_R, cols[i + 1])
		_pow_festoon(Vector3(a.x, top + 2.6, a.y), Vector3(b.x, top + 2.6, b.y), 0.35, 6)
	# The lettering: TEATR STUDIO cut in the entablature, lit warm white at night; the neon line
	# on the band over the cornice, in its four pieces left to right (towards -v).
	var face := u1 + 0.05
	_pkin_row(["TEATR", "STUDIO"], face, vc, g + 12.6, 1.5, 2.5, Color(1.0, 0.95, 0.85))
	_pkin_row(["THE FUTURE", "SHOULD", "ALWAYS BE", "BETTER"], face, vc, g + 15.6, 0.95, 0.6, Color(0.8, 0.95, 1.0))


## A row of lit words on a +u face at u, centred on v = vc, bottom y, letters `tall` metres high,
## `gap` between them; read left to right as someone facing the face sees it (towards -v).
func _pkin_row(words: Array, u: float, vc: float, y: float, tall: float, gap: float, ink: Color) -> void:
	var k := tall / (Neon.ROW_H * Neon.PIXEL)
	var total := -gap
	for wd: String in words:
		total += Neon.length_of(wd) * k + gap
	var v := vc + total * 0.5
	for wd: String in words:
		var wl := Neon.length_of(wd) * k
		var at := _w(u, v - wl * 0.5)
		signs.append([wd, Vector3(at.x, y, at.y), Vector3(_a.x, 0.0, _a.y), k, ink])
		v -= wl + gap


## Bar Studio: bistro tables in the colonnade, the umbrella tables and palms on the square, the
## lit BAR letters on the steps' north cheek.
func _pkin_bar() -> void:
	var front := _w(PKIN_PORT_U.y, (PKIN_PORT_V.x + PKIN_PORT_V.y) * 0.5)
	var gp: float = map.terrain_height(front.x, front.y)
	var top := gp + PKIN_PLATFORM
	var cols := pkin_columns()
	_mode = M_STONE
	for i in 5:
		var mv: float = (cols[i] + cols[i + 1]) * 0.5
		for tu: float in [85.6, 87.4]:
			_lbox(tu, mv, 0.04, 0.04, top, top + 0.74, POW_DARK, M_STONE)
			_lbox(tu, mv, 0.36, 0.36, top + 0.72, top + 0.76, RYNEK_TABLE, M_STONE)
			for s: float in [-0.75, 0.75]:
				_lbox(tu, mv + s, 0.2, 0.2, top, top + 0.45, POW_DARK, M_STONE)
	# BAR on the north cheek, facing the square.
	var cheek := _w(PKIN_PORT_U.y + PKIN_STEP_DEEP * 2.0, PKIN_PORT_V.x - 1.0)
	_dtc_words(["BAR"], cheek + _a * (PKIN_STEP_DEEP * 2.0 + 0.15), _a, top + 0.25, top + 1.5, 2.6, 1.2, Color(1.0, 0.93, 0.78))
	# The palms in tubs.
	for pl: Array in PKIN_PALMS:
		var p := _w(float(pl[0]), float(pl[1]))
		var y: float = map.terrain_height(p.x, p.y)
		_prism(_square(p, 0.38), y, y + 0.65, Color("#3b3d40"), Color("#4a3a2c"), M_STONE, M_STONE)
		var crown := Vector3(p.x, y + 2.7, p.y)
		_beam(Vector3(p.x, y + 0.6, p.y), crown, 0.16, Color("#7a6248"))
		for f in 7:
			var t := TAU * f / 7.0 + float(pl[1]) * 0.37
			var tip := crown + Vector3(cos(t) * 1.3, -0.55, sin(t) * 1.3)
			_beam(crown, tip, 0.34, Color("#4f7a3a").lightened(0.06 * (f % 3)))
	# The umbrella tables (_umbrella moves the frame: put the Palace's back after).
	var plan := pkin_studio_plan()
	for t: Array in plan["tables"]:
		var p: Vector2 = t[0]
		_umbrella(p, float(t[1]), map.terrain_height(p.x, p.y), PKIN_UMBRELLA)
	_palace_frame()


## The forecourt's furniture: Plac Nowego Sąsiedztwa's corten planters with bench tops and their
## trees, the ginkgo's flower bed.
func _pkin_square() -> void:
	_mode = M_STONE
	for pl: Array in PKIN_PLANTERS:
		var cu := float(pl[0])
		var cv := float(pl[1])
		var c := _w(cu, cv)
		var y: float = map.terrain_height(c.x, c.y)
		_lbox(cu, cv, 1.2, 1.2, y - 0.2, y + 0.9, PKIN_CORTEN, M_STONE, Color("#4a3a2c"))
		_lbox(cu - 1.5, cv, 0.3, 1.2, y - 0.2, y + 0.46, PKIN_WOOD, M_STONE)
		_lbox(cu, cv + 1.5, 1.5, 0.3, y - 0.2, y + 0.46, PKIN_WOOD, M_STONE)
		_collide(_rect(cu - 0.15, cv + 0.15, 1.5, 1.5))
		if int(pl[2]) == 1:
			# A spiral topiary: stacked collars narrowing to the top.
			for k in 6:
				var r := 0.75 - 0.1 * k
				_frustum(_circle(c, r * 0.6, 6), y + 0.9 + 0.42 * k, _circle(c, r, 6), y + 1.1 + 0.42 * k, Color("#4e7a36"))
				_frustum(_circle(c, r, 6), y + 1.1 + 0.42 * k, _circle(c, r * 0.6, 6), y + 1.32 + 0.42 * k, Color("#5d8c40"))
		else:
			_prism(_square(c, 0.09), y + 0.9, y + 3.0, Color("#5a4636"), Color(0, 0, 0, 0), M_STONE)
			_frustum(_circle(c, 0.5, 7), y + 2.7, _circle(c, 1.35, 7), y + 3.4, Color("#55853a"))
			_frustum(_circle(c, 1.35, 7), y + 3.4, _circle(c, 0.45, 7), y + 4.3, Color("#62943f"), Color("#6ea047"))
	# The flower bed: a granite kerb, dark soil, clumps in purple, blue, red and white, the ginkgo.
	var b: Array = PKIN_BED
	var bc := _w((b[0] + b[2]) * 0.5, (b[1] + b[3]) * 0.5)
	var by: float = map.terrain_height(bc.x, bc.y)
	_lbox((b[0] + b[2]) * 0.5, (b[1] + b[3]) * 0.5, (b[2] - b[0]) * 0.5, (b[3] - b[1]) * 0.5, by - 0.2, by + 0.22, Color("#a8a49c"), M_STONE, Color("#3d3128"))
	var tones := [Color("#7a5aa6"), Color("#5a6fb0"), Color("#b0403a"), Color("#e8e6e0"), Color("#4e7a3a"), Color("#8a62b0")]
	var n := 0
	var u := float(b[0]) + 0.8
	while u < float(b[2]) - 0.5:
		var v := float(b[1]) + 0.7
		while v < float(b[3]) - 0.4:
			var q := _w(u + 0.3 * sin(v * 3.1), v)
			var r := 0.45 + 0.12 * ((n * 7) % 3)
			_frustum(_circle(q, r, 6), by + 0.22, _circle(q, r * 0.5, 6), by + 0.75 + 0.1 * (n % 3), tones[n % tones.size()])
			n += 1
			v += 1.3
		u += 1.5
	_prism(_square(bc, 0.12), by + 0.22, by + 2.2, Color("#5a4636"), Color(0, 0, 0, 0), M_STONE)
	_frustum(_circle(bc, 0.9, 7), by + 1.8, _circle(bc, 0.2, 7), by + 5.4, Color("#9bbb4a"))
	_collide(_rect((b[0] + b[2]) * 0.5, (b[1] + b[3]) * 0.5, (b[2] - b[0]) * 0.5, (b[3] - b[1]) * 0.5))


# --- Złote Tarasy -----------------------------------------------------------------------------

## Złote Tarasy (Jerde Partnership, 2007). The mapped podium, Lumen arcs, Skylight and
## cinema frame the continuous glass canopy. See docs/landmarks/specs/tarasy.md.
const TARASY_TERRACE := Color("#788f68")   # the planted terraces (mapped #6EBE9F)
const TARASY_DECK := Color("#666866")
const TARASY_LUMEN := Color("#3d5260")
const TARASY_LUMEN_STONE := Color("#9c9f9d")
const TARASY_LUMEN_ROOF := Color("#6c6c65")
const TARASY_RED := Color("#a86357")       # the terracotta-brick entrance boxes on Jana Pawła II (mapped tomato)
const TARASY_PINK_STONE := Color("#a9756c")
const TARASY_HALL_WALL := Color("#c2bcb2") # the cinema hall's solid light grey-beige upper cladding (3D Tiles 2026-11-28)
const TARASY_RIM := Color("#41596a")
const TARASY_DRUM_GLASS := Color("#526d82") # the drum's steel-blue glass behind crisp white rings (3D Tiles 2026-11-28)
const TARASY_SOUTH_GLASS := Color("#7e9eb0") # the station-side curved glass band (3D Tiles 2026-11-28)


func _tarasy_dome(b: Dictionary) -> bool:
	return str(b["c"]).to_lower() == "#336699" and float(b["h"]) >= 20.0


## The mapped plate over the entrance (17 to 27 m, 19 points, Skylight's colour): the screen's block.
func _tarasy_screen_block(b: Dictionary) -> bool:
	return str(b.get("name", "")) == "" and str(b["c"]).to_lower() == "#bac1c7" and is_equal_approx(float(b["mh"]), 17.0) \
			and is_equal_approx(float(b["h"]), 27.0) and (b["p"] as Array).size() == 38


func _build_tarasy(site: Dictionary) -> void:
	# The street's level round the complex (the median under its outline, about 14.5 m), not its
	# lowest point: that is a dip by the car park ramp 3 m lower, which sank every mapped height
	# (the podium read 13.6 m, the café's sign hung at knee height; F's photos, 2026-11-11).
	_g = _median_ground(site["zone"][0])
	var g := _g
	var none := Color(0, 0, 0, 0)
	var podium: Array = []
	var t26 := {"lumen": [], "plate": PackedVector2Array(), "hall": PackedVector2Array(), "teal": PackedVector2Array(),
			"lift": PackedVector2Array(), "south_band": PackedVector2Array(), "skylight": PackedVector2Array(),
			"se_podium": PackedVector2Array(), "ne_podium": PackedVector2Array(), "sw_base": PackedVector2Array(),
			"sw_outer": PackedVector2Array()}
	for b: Dictionary in site.get("parts", []):
		if _tarasy_dome(b):
			continue
		var poly := _pts(b["p"])
		if poly.size() < 3:
			continue
		var h := float(b["h"])
		var mh := float(b["mh"])
		var y0 := _ground_under(poly) - 0.4 if mh < 0.5 else g + mh
		var y1 := g + h
		var nm := str(b.get("name", ""))
		var col := str(b["c"]).to_lower()
		if _tarasy_screen_block(b):
			# The grey box over the podium (F's photos 2026-11-11, refs/skylight 06): Skylight's
			# cladding from 17 to the mapped 27 m, a planted roof, the mall's gold name on its south
			# face. The 3D screen is not on it: it wraps Skylight's south-east corner (tarasy_screen.gd).
			_prism(poly, y0, y1, SKY_CLAD, TARASY_TERRACE, M_STONE, M_STONE)
			kit_ribbon_ring(poly, y0 + 2.2, y1 - 0.7, 5.0, 2.8, SKY_GLASS)
			kit_ledge_ring(poly, y1 - 0.35, 0.55, PAL_DARK_STEEL, 0.14)
		elif nm == "Lumen":
			_tarasy_lumen(poly, y0, y1)
			(t26["lumen"] as Array).append(poly)
		elif nm == "Skylight":
			_tarasy_skylight(poly, y0, g)
			t26["skylight"] = poly
		elif col == "#336699":
			# Stone base along the station approach, below the glass roof's low eave.
			_prism(poly, y0, y1, TARASY_PINK_STONE, TARASY_DECK, M_STONE, M_STONE)
		elif h >= 29.5 and h - mh < 1.0:
			_prism(poly, y0, y1, T26_WHITE, T26_WHITE.darkened(0.08), M_STONE, M_STONE)  # the drum's white rim
		elif h >= 29.5 and mh < 0.5 and poly.size() >= 16:
			# The drum: dark blue-grey glass wrapped by crisp white horizontal floor rings (3D Tiles 2026-11-28).
			_prism(poly, y0, y1, TARASY_DRUM_GLASS, TARASY_DECK, M_SKIN + float(S_RIBBON) / 16.0, M_STONE)
			_t26_drum_crown(g)
		elif col == "#669999" and is_equal_approx(mh, 14.0):
			_t26_south_band(poly, y0, y1, g)
			t26["south_band"] = poly
			podium.append([poly, y0, y1])
		elif col == "#dddddd" and is_equal_approx(mh, 35.0):
			_t26_egg(g)
		elif col == "tomato":
			_prism(poly, y0, y1, TARASY_RED, TARASY_RED.darkened(0.15), M_STONE, M_STONE)
		elif col == "#6ebe9f" and mh >= 34.5:
			_t26_teal_box(poly, y0, y1)
			t26["teal"] = poly
			podium.append([poly, y0, y1])
		elif col == "#6ebe9f" and mh < 0.5 and poly.size() == 23:
			_t26_wing(poly, y0, y1)
			podium.append([poly, y0, y1])
		elif col == "#6ebe9f":
			_tarasy_podium(poly, y0, y1, TARASY_TERRACE, true)
			podium.append([poly, y0, y1])
		else:
			var roof := TARASY_DECK
			if col == "#bac1c7" and is_equal_approx(mh, 14.0) and is_equal_approx(h, 35.0):
				# Cinema hall upper box (14-35 m): solid light grey-beige cladding with horizontal reveal
				# ledges, no office windows (3D Tiles face071 / h045, 2026-11-28).
				_prism(poly, y0, y1, TARASY_HALL_WALL, T26_ROOF, M_STONE, M_STONE)
				kit_ledge_ring(poly, y1 + 0.06, 0.45, TARASY_LEDGE, 0.14)
				t26["hall"] = poly
				podium.append([poly, y0, y1])
			elif col == "#bac1c7" and is_equal_approx(mh, 14.0) and is_equal_approx(h, 28.0):
				# Lift box (14-28 m): dark glazed lower band, light grey-beige upper cladding, dark coping.
				_prism(poly, y0, y0 + 4.0, TARASY_SHOPFRONT, none, M_PAVILION, M_STONE)
				_prism(poly, y0 + 4.0, y1, TARASY_HALL_WALL.lightened(0.03), T26_ROOF, M_STONE, M_STONE)
				kit_ledge_ring(poly, y1 - 0.35, 0.4, TARASY_LEDGE, 0.12)
				t26["lift"] = poly
				podium.append([poly, y0, y1])
			elif col == "#ffe1a6" and is_equal_approx(mh, 3.0) and is_equal_approx(h, 17.0) and poly.size() == 17:
				# NW curved pink-terracotta stone corner at Jana Pawła II / Złota (3D Tiles h090 / h135).
				_prism(poly, y0, y1, TARASY_PINK_STONE, TARASY_DECK, M_STONE, M_STONE)
				podium.append([poly, y0, y1])
			else:
				if col == "#bac1c7" and is_equal_approx(mh, 35.0) and is_equal_approx(h, 36.0):
					roof = T26_ROOF
					t26["plate"] = poly
				elif col == "#ffe1a6" and mh < 0.5 and is_equal_approx(h, 17.0) and poly.size() == 20:
					t26["se_podium"] = poly
				elif col == "#ffe1a6" and mh < 0.5 and is_equal_approx(h, 17.0) and poly.size() == 33:
					t26["ne_podium"] = poly
				elif col == "#ffe1a6" and mh < 0.5 and is_equal_approx(h, 14.0) and poly.size() == 39:
					t26["sw_base"] = poly
				elif col == "#ffe1a6" and is_equal_approx(mh, 3.3) and is_equal_approx(h, 17.0) and poly.size() == 45:
					t26["sw_outer"] = poly
				_tarasy_podium(poly, y0, y1, roof, false)
				if is_equal_approx(h, 18.0) and is_equal_approx(mh, 17.0):
					var edge := _largest(Geometry2D.offset_polygon(_simplify(poly, 0.25),
							-0.46, Geometry2D.JOIN_MITER))
					if edge.size() >= 3:
						kit_parapet_ring(edge, y1, 0.55, 0.32, TARASY_STONE, TARASY_LEDGE)
				podium.append([poly, y0, y1])
		if mh < 0.5:
			_collide(poly)
	_tarasy_ledges(podium, g)
	_tarasy_shops(g)
	_tarasy_wave(site)
	_tarasy_signs(g)
	_tarasy_guitar(g)
	_tarasy_cafe(g)
	_t26_extras(g, podium, t26)
	_t28_facades(g, podium, t26)
	_t28_ads(g, podium, t26)
	_mode = M_STONE


## The mall's podium, part by part (F's photos, 2026-11-11: "redesign all the complex"): a glazed
## shop floor at the street (dark glass, the shops lit warm at night), sandstone above it, and the
## planted terraces fenced with a glass balustrade. The ledges that make it read as stacked terraces
## run round the podium's whole outline (_tarasy_ledges), not part by part.
const TARASY_SHOPFRONT := Color("#364652")
const TARASY_SHOP_H := 4.6                   # its height (the canopy's line)
const TARASY_STONE := Color("#b5ad9f")
const TARASY_LEDGE := Color("#c6c0b5")
const TARASY_CANOPY := Color("#4c5057")      # the dark steel canopy over the shops
const TARASY_RAIL := Color("#bcd3dd")        # the terraces' glass balustrade


## Glazed shop bays under large blind stone panels and parapets.
func _tarasy_podium(poly: PackedVector2Array, y0: float, y1: float, roof: Color, planted: bool) -> void:
	var none := Color(0, 0, 0, 0)
	var shop_top := _mean_ground(poly) + TARASY_SHOP_H
	_prism(poly, y0, y1, TARASY_STONE, roof, M_STONE, M_STONE)
	if y0 < shop_top - 0.5 and y1 > shop_top + 0.5:
		kit_use(Use.RETAIL)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if a.distance_to(b) < 2.4:
				continue
			var n := _out(poly, a, b)
			var mid := (a + b) * 0.5
			var width := kit_front_out(a, b, n)
			kit_face(0.06)
			var sill := maxf(y0 + 0.06, map.terrain_height(mid.x, mid.y) - 0.2)
			if sill < shop_top - 1.0:
				kit_shop_band(0.15, width - 0.15, sill, shop_top - 0.25, 4.8, TARASY_SHOPFRONT)
	if planted:
		_prism(poly, y1, y1 + 1.1, TARASY_RAIL, none, M_PAVILION + 0.5, M_STONE)


## The ledges round the podium (F's photos: the terraces stack in pale stone bands, the shops under
## a dark canopy lit at the entrances): at each level, the outline of every
## podium part that spans it, merged, gets a slab pushed out from its walls (top and front, the
## camera never sees under). TARASY_LEDGES: height over the ground, depth, thickness; the first is
## the canopy.
const TARASY_LEDGES := [[TARASY_SHOP_H, 1.5, 0.45], [9.8, 0.6, 0.3], [15.9, 0.7, 0.35]]


func _tarasy_ledges(podium: Array, g: float) -> void:
	for i in TARASY_LEDGES.size():
		var lv: Array = TARASY_LEDGES[i]
		# The canopy and the middle ledge stand on the street (the site's ground `g` is its lowest
		# point, in a dip by the car park ramp); the cornice keeps with the mapped tops (g + h).
		var y := g + float(lv[0])
		var outline: Array = []
		for part: Array in podium:
			var py := y if i == TARASY_LEDGES.size() - 1 else _mean_ground(part[0]) + float(lv[0])
			if float(part[1]) < py - 0.3 and float(part[2]) > py + 0.3:
				outline = _merge_into(outline, part[0])
		for ring: PackedVector2Array in outline:
			if i < TARASY_LEDGES.size() - 1:
				y = _mean_ground(ring) + float(lv[0])
			if i == 0:
				_tarasy_ledge(ring, y, float(lv[1]), float(lv[2]), TARASY_CANOPY, TARASY_CANOPY, M_STONE)
			else:
				_tarasy_ledge(ring, y, float(lv[1]), float(lv[2]), TARASY_LEDGE, TARASY_STONE.darkened(0.1), M_STONE)


## The median ground height under a plan outline's corners.
func _median_ground(poly: PackedVector2Array) -> float:
	var hs: Array[float] = []
	for q in poly:
		hs.append(map.terrain_height(q.x, q.y))
	if hs.is_empty():
		return 0.0
	hs.sort()
	return hs[hs.size() / 2]


## A list of plan polygons with one more merged in: outlines only (holes dropped).
func _merge_into(list: Array, poly: PackedVector2Array) -> Array:
	var cur := poly
	var keep: Array = []
	for q: PackedVector2Array in list:
		var m := Geometry2D.merge_polygons(cur, q)
		var outer: Array = []
		for r: PackedVector2Array in m:
			if not Geometry2D.is_polygon_clockwise(r):
				outer.append(r)
		if outer.size() == 1:
			cur = outer[0]
		else:
			keep.append(q)
	keep.append(cur)
	return keep


## A slab round a plan outline at height y: `w` out from the walls, `t` thick; its top in `top`,
## its front in `front` drawn with `front_mode`.
func _tarasy_ledge(ring_in: PackedVector2Array, y: float, w: float, t: float, top: Color, front: Color, front_mode: float) -> void:
	# Drop the outline's short steps and straight-through points first: a slab wider than an edge
	# folds over itself at a mitre.
	var ring := PackedVector2Array()
	for q in ring_in:
		if ring.is_empty() or ring[ring.size() - 1].distance_to(q) >= maxf(2.0, w * 1.6):
			ring.append(q)
	while ring.size() > 3 and ring[0].distance_to(ring[ring.size() - 1]) < maxf(2.0, w * 1.6):
		ring.remove_at(ring.size() - 1)
	var k0 := 0
	while k0 < ring.size() and ring.size() > 3:
		var a0 := ring[(k0 + ring.size() - 1) % ring.size()]
		var b0 := ring[(k0 + 1) % ring.size()]
		if absf((ring[k0] - a0).normalized().cross((b0 - ring[k0]).normalized())) < 0.07 \
				and (ring[k0] - a0).dot(b0 - ring[k0]) > 0.0:
			ring.remove_at(k0)
		else:
			k0 += 1
	var n := ring.size()
	if n < 3:
		return
	var area := 0.0
	for k in n:
		area += ring[k].x * ring[(k + 1) % n].y - ring[(k + 1) % n].x * ring[k].y
	var sgn := 1.0 if area > 0.0 else -1.0
	var outs: Array[Vector2] = []
	for k in n:
		var dp := (ring[k] - ring[(k + n - 1) % n]).normalized()
		var dn := (ring[(k + 1) % n] - ring[k]).normalized()
		var np := Vector2(dp.y, -dp.x) * sgn
		var nn := Vector2(dn.y, -dn.x) * sgn
		var m := (np + nn).normalized()
		outs.append(ring[k] + m * w / maxf(m.dot(nn), 0.5))
	var keep := _mode
	for k in n:
		var a := ring[k]
		var b := ring[(k + 1) % n]
		if a.distance_to(b) < 0.3:
			continue
		var oa: Vector2 = outs[k]
		var ob: Vector2 = outs[(k + 1) % n]
		var d := (b - a).normalized()
		var nrm := Vector3(d.y, 0.0, -d.x) * sgn
		_mode = M_STONE
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(ob.x, y, ob.y), Vector3(oa.x, y, oa.y), Vector3.UP, top)
		_mode = front_mode
		_quad(Vector3(oa.x, y, oa.y), Vector3(ob.x, y, ob.y), Vector3(ob.x, y - t, ob.y), Vector3(oa.x, y - t, oa.y), nrm, front)
	_mode = keep


## Lumen's curved office wings have grey stone between dark ribbons and a recessed top floor.
func _tarasy_lumen(poly: PackedVector2Array, y0: float, y1: float) -> void:
	var top := y1 - 3.6
	_prism(poly, y0, top, TARASY_LUMEN_STONE, TARASY_LUMEN_ROOF, M_STONE, M_STONE)
	kit_ribbon_ring(poly, y0 + 0.9, top - 0.3, 3.2, 1.76, TARASY_LUMEN)
	kit_parapet_ring(poly, top, 0.8, 0.32, TARASY_LUMEN_STONE, TARASY_LUMEN_STONE.darkened(0.12))
	var inset := _largest(Geometry2D.offset_polygon(poly, -2.2, Geometry2D.JOIN_MITER))
	if inset.size() >= 3:
		_prism(inset, top, y1, TARASY_LUMEN_STONE.darkened(0.12), TARASY_LUMEN_ROOF, M_STONE, M_STONE)
		kit_ribbon_ring(inset, top + 1.0, y1 - 0.4, 3.2, 1.55, TARASY_LUMEN.darkened(0.1))
	# Solid light-grey concrete end-core stair towers where the two arcs face each other (h000 / h135).
	if poly.size() == 36:
		var a := poly[17]
		var b := poly[18]
		var edge := (b - a).normalized()
		var back := Vector2(-edge.y, edge.x)
		if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + back * 2.0, poly):
			back = -back
		var core := PackedVector2Array([a - back * 0.18 - edge * 0.18, b - back * 0.18 + edge * 0.18,
				b + back * 5.8 + edge * 0.18, a + back * 5.8 - edge * 0.18])
		_prism(core, y0, y1 + 2.4, Color("#a5aaae"), Color("#898e92"), M_STONE, M_STONE)
	elif poly.size() == 25:
		var a := poly[24]
		var b := poly[23]
		var edge := (b - a).normalized()
		var back := Vector2(-edge.y, edge.x)
		if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + back * 2.0, poly):
			back = -back
		var core := PackedVector2Array([a - back * 0.18 - edge * 0.18, b - back * 0.18 + edge * 0.18,
				b + back * 5.6 + edge * 0.18, a + back * 5.6 - edge * 0.18])
		_prism(core, y0, y1 + 2.4, Color("#a5aaae"), Color("#898e92"), M_STONE, M_STONE)


## The shops' parody signs and the lit advert boards on the podium (F's photos, 2026-11-11):
## the fashion corner on Emilii Plater by the guitar (the plague for the Spanish chain, dotted
## letters and an extra M for the Swedish one), the cinema's pink name on the station side, and a
## big red sale board over the entrance on Złota. Words in neon_signs.gd LANDMARK_WORDS. TARASY_BOARDS: centre, facing, width, height
## (bottom over the ground), colour; lit at night.
const TARASY_BOARDS := [
	[Vector2(-1363.6, 444.6), Vector2(0.94, -0.34), 8.0, 3.0, 5.9, Color("#1d1d1f")],
	[Vector2(-1360.7, 452.4), Vector2(0.94, -0.34), 5.0, 2.4, 5.6, Color("#c8102e")],
	[Vector2(-1467.0, 521.8), Vector2(0.33, 0.95), 11.0, 2.6, 5.8, Color("#c2185b")],
	[Vector2(-1449.8, 347.8), Vector2(-0.33, -0.94), 13.0, 2.8, 5.8, Color("#d32f2f")],
]


func _tarasy_shops(g: float) -> void:
	_mode = M_LAMP
	for bd: Array in TARASY_BOARDS:
		var c: Vector2 = bd[0]
		var n: Vector2 = (bd[1] as Vector2).normalized()
		var side := Vector2(-n.y, n.x)
		var w := float(bd[2]) * 0.5
		var y0: float = map.terrain_height(c.x, c.y) + float(bd[4])
		var y1: float = y0 + float(bd[3])
		var o := c + n * 0.25
		var a := o - side * w
		var b := o + side * w
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(n.x, 0, n.y), bd[5])
	_mode = M_STONE
	for sg: Array in [["ZARAZA", Vector2(-1363.6, 444.6), Vector2(0.94, -0.34), 6.4, 0.9],
			["H·M·M", Vector2(-1360.7, 452.4), Vector2(0.94, -0.34), 5.9, 0.75],
			["MULTIKINKO", Vector2(-1467.0, 521.8), Vector2(0.33, 0.95), 6.1, 0.8],
			["WYPRZEDAŻ", Vector2(-1449.8, 347.8), Vector2(-0.33, -0.94), 6.1, 0.95]]:
		var at: Vector2 = sg[1]
		var nn: Vector2 = sg[2]
		signs.append([sg[0], Vector3(at.x, map.terrain_height(at.x, at.y) + float(sg[3]), at.y), Vector3(nn.x, 0.0, nn.y), sg[4], Color(1, 1, 1)])


## The mall's name in gold on the grey box over the podium (a parody, as Arkadia's ARKADKA: the
## big word and the small one over its right end, as on the real box), facing the station.
const TARASY_GOLD := Color(1.0, 0.78, 0.35)


func _tarasy_signs(g: float) -> void:
	var face := Vector3(0.22, 0.0, 0.975)
	# 2026-11-28: 1.6 m proud of the plate, so the curved wall no longer cuts the words in half.
	signs.append(["ZŁOTE", Vector3(-1384.0, g + 19.2, 447.9) + face * 1.6, face, 1.2, TARASY_GOLD])
	signs.append(["TARASKI", Vector3(-1381.5, g + 22.6, 448.5) + face * 1.6, face, 0.7, TARASY_GOLD])


# --- Złote Tarasy, update 2026-11-26 (spec docs/landmarks/specs/tarasy.md "3D Tiles + Street View pass") ---
## Only additions and re-skins of the parts the spec names; every part id t26_* is a function below.
const T26_ROOF := Color("#7b7168")        # the hall's warm dark brown-grey membrane (t26_roofs)
const T26_TEAL_WALL := Color("#74b8a8")   # bright verdigris teal cladding (3D Tiles h045 / face071)
const T26_TEAL_FASCIA := Color("#96d8c9")
const T26_TEAL_ROOF := Color("#88ccbc")
const T26_WHITE := Color("#ebe8df")       # PAL_WHITE_STONE
## The egg, 1.4x the first reading in plan (review): centre nudged north to stay on the hall roof.
const T26_EGG_C := Vector2(-1509.5, 515.0)
const T26_EGG_R := Vector2(7.7, 10.0)
const T26_BRICK_FRAME := TARASY_STONE


## t26_teal_box: the mapped #6EBE9F box on the hall (35-42.5 m): bright verdigris metal walls,
## a crisp pale-teal fascia ring and a gentle low hipped roof meeting in a slim NW-SE ridge
## (no glass rail: 3D Tiles h045 / h090 / top).
func _t26_teal_box(poly: PackedVector2Array, y0: float, y1: float) -> void:
	y1 += 2.5   # review: the walls stand 7.5 m clear of the brown hall roof, not 5
	_prism(poly, y0, y1, T26_TEAL_WALL, T26_TEAL_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(poly, y1 - 0.6, 0.65, T26_TEAL_FASCIA, 0.18)
	_mode = M_STONE
	var ctr := _centre(poly)
	var axis := Vector2(0.88, -0.47).normalized()   # ridge runs along the box's long axis
	var across := Vector2(-axis.y, axis.x)
	var ridge := PackedVector2Array()
	for q in poly:
		var d := q - ctr
		ridge.append(ctr + axis * (d.dot(axis) * 0.45) + across * (d.dot(across) * 0.04))
	_frustum(poly, y1 + 0.04, ridge, y1 + 1.45, T26_TEAL_ROOF, T26_TEAL_ROOF.lightened(0.03))


## One facet of a ring band, shaded `dark` darker (the drum ring's 20 panels).
func _t26_facet(a0: Vector2, b0: Vector2, y0: float, a1: Vector2, b1: Vector2, y1: float, col: Color) -> void:
	var p0 := Vector3(a0.x, y0, a0.y)
	var p1 := Vector3(b0.x, y0, b0.y)
	var p2 := Vector3(b1.x, y1, b1.y)
	var p3 := Vector3(a1.x, y1, a1.y)
	var nrm := (p1 - p0).cross(p3 - p0).normalized()
	if nrm.y < 0.0:
		nrm = -nrm
	_quad(p0, p1, p2, p3, nrm, col)


## t26_drum_crown: a white ring of 20 panels, a deep-blue glass oculus with 16 slim white ribs
## and a hub, on top of the drum's own deck and rim.
func _t26_drum_crown(g: float) -> void:
	var c := Vector2(-1459.0, 476.0)
	var r0 := _circle(c, 13.0, 20)
	var r1 := _circle(c, 7.2, 20)
	_mode = M_STONE
	# Clean white outer lip around the top of the drum ring.
	_prism(r0, g + 29.4, g + 30.05, T26_WHITE, Color(0, 0, 0, 0), M_STONE, M_STONE)
	for i in 20:
		var col := T26_WHITE if i % 2 == 0 else T26_WHITE.darkened(0.06)
		_t26_facet(r0[i], r0[(i + 1) % 20], g + 30.05, r1[i], r1[(i + 1) % 20], g + 31.4, col)
	var oc := _circle(c, 7.2, 16)
	_mode = M_GLASS_ROOF
	_pyramid(oc, g + 31.4, g + 32.35, Color("#2b4460"))
	for k in 16:
		_beam(Vector3(oc[k].x, g + 31.52, oc[k].y), Vector3(c.x, g + 32.5, c.y), 0.24, T26_WHITE)
	_prism(_circle(c, 0.9, 10), g + 32.35, g + 32.55, T26_WHITE, T26_WHITE, M_STONE, M_STONE)


func _t26_ellipse(c: Vector2, rx: float, rz: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		var a := TAU * (k + 0.5) / n
		out.append(c + Vector2(cos(a) * rx, sin(a) * rz))
	return out


## t26_egg: the white tilted oval pavilion on the hall's south-west roof (3D Tiles face341 / h045 /
## top): a sleek curved pale-grey drum rising from the brown hall roof, crowned by a bright white
## slightly domed oval cap tilted gently upward toward the north-east.
func _t26_egg(g: float) -> void:
	var c := T26_EGG_C
	var n := 20
	var base_ring := _t26_ellipse(c, T26_EGG_R.x * 0.92, T26_EGG_R.y * 0.92, n)
	var rim_ring := _t26_ellipse(c, T26_EGG_R.x, T26_EGG_R.y, n)
	var inner_ring := _t26_ellipse(c, T26_EGG_R.x * 0.62, T26_EGG_R.y * 0.62, n)
	# Tilt direction: higher toward the north-east (+x, -z) as seen in face341 and h045.
	var tilt_dir := Vector2(0.72, -0.69)
	var y_at := func(p: Vector2, base_h: float) -> float:
		var proj := (p - c).dot(tilt_dir) / 9.0
		return g + base_h + clampf(proj, -1.0, 1.0) * 2.1
	_mode = M_STONE
	var wall_col := Color("#d0d3d4")
	var rim_col := Color("#eceeed")
	var top_col := Color("#f3f4f4")
	var mid_h := 38.8
	var top_h := 40.0
	var apex := Vector3(c.x, g + top_h + 0.65, c.y)
	for i in n:
		var j := (i + 1) % n
		var b0 := base_ring[i]
		var b1 := base_ring[j]
		var r0 := rim_ring[i]
		var r1 := rim_ring[j]
		var i0 := inner_ring[i]
		var i1 := inner_ring[j]
		var yb0 := g + 35.0
		var yr0: float = y_at.call(r0, mid_h)
		var yr1: float = y_at.call(r1, mid_h)
		var yi0: float = y_at.call(i0, top_h)
		var yi1: float = y_at.call(i1, top_h)
		# Sloped pale-grey drum wall up to the overhanging white rim.
		var w0 := Vector3(b0.x, yb0, b0.y)
		var w1 := Vector3(b1.x, yb0, b1.y)
		var w2 := Vector3(r1.x, yr1, r1.y)
		var w3 := Vector3(r0.x, yr0, r0.y)
		var wn := (w1 - w0).cross(w3 - w0).normalized()
		if wn.dot(Vector3((r0.x + r1.x) * 0.5 - c.x, 0.0, (r0.y + r1.y) * 0.5 - c.y)) < 0.0:
			wn = -wn
		_quad(w0, w1, w2, w3, wn, wall_col)
		# Crisp bright white bevel (true 4-corner tilted quad so zero sawtooth gaps) and domed cap.
		var q0 := Vector3(r0.x, yr0, r0.y)
		var q1 := Vector3(r1.x, yr1, r1.y)
		var q2 := Vector3(i1.x, yi1, i1.y)
		var q3 := Vector3(i0.x, yi0, i0.y)
		var qn := (q1 - q0).cross(q3 - q0).normalized()
		if qn.y < 0.0:
			qn = -qn
		_quad(q0, q1, q2, q3, qn, rim_col)
		var p0 := Vector3(i0.x, yi0, i0.y)
		var p1 := Vector3(i1.x, yi1, i1.y)
		var tn := (p1 - p0).cross(apex - p0).normalized()
		if tn.y < 0.0:
			tn = -tn
		_tri(p0, p1, apex, tn, top_col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## t26_south_band: the station-side strip re-skinned as ribbon glass, on a white soffit and a rounded
## fascia (the canopy, ledges and boards of the podium stay: this part is still in `podium`).
func _t26_south_band(poly: PackedVector2Array, y0: float, y1: float, g: float) -> void:
	_prism(poly, y0, y1, TARASY_SOUTH_GLASS, T26_ROOF, M_SKIN + float(S_RIBBON) / 16.0, M_STONE)
	_mode = M_STONE
	_soffit(poly, y0, Color("#e4e6e4"))
	kit_ledge_ring(poly, y0 - 0.97, 1.0, Color("#e8eae8"), 0.3)   # 3 cm over the mall roof it stands on: no coplanar top
	kit_ledge_ring(poly, y1 - 0.45, 0.40, Color("#dcdfde"), 0.14)
	# t26_p_boards: two lit blue parking boards, each with a white P.
	for bd: Array in [[Vector2(-1507.5, 529.3), Vector2(-0.27, 0.96)], [Vector2(-1488.5, 531.6), Vector2(0.20, 0.98)]]:
		var c: Vector2 = bd[0]
		var n: Vector2 = (bd[1] as Vector2).normalized()
		var side := Vector2(-n.y, n.x)
		var a := c - side * 3.5
		var b := c + side * 3.5
		_mode = M_LAMP
		_quad(Vector3(a.x, g + 22.0, a.y), Vector3(b.x, g + 22.0, b.y), Vector3(b.x, g + 28.0, b.y), Vector3(a.x, g + 28.0, a.y),
				Vector3(n.x, 0.0, n.y), Color("#2f5d9e"))
		var sp := c + n * 0.12
		signs.append(["P", Vector3(sp.x, g + 22.75, sp.y), Vector3(n.x, 0.0, n.y), 3.2, Color(1, 1, 1)])
	_mode = M_STONE


## t26_wing: bright verdigris teal metal west wing along Jana Pawła II (3D Tiles face071 / h045 /
## h090): solid teal cladding over dark ground-floor shop bays, sweeping rolled teal roof (no rail),
## and three sleek horizontal dark glazed louver slits above the brick entrance portal.
func _t26_wing(poly: PackedVector2Array, y0: float, y1: float) -> void:
	var none := Color(0, 0, 0, 0)
	var shop_top := _mean_ground(poly) + TARASY_SHOP_H
	_prism(poly, y0, shop_top, TARASY_SHOPFRONT, none, M_PAVILION, M_STONE)
	_prism(poly, shop_top, y1, T26_TEAL_WALL, none, M_STONE, M_STONE)
	_mode = M_STONE
	# The rolled teal metal roof on the simplified outline (no glass rail: matches all 3D views).
	var ring := PackedVector2Array()
	for q in poly:
		if ring.is_empty() or ring[ring.size() - 1].distance_to(q) >= 2.0:
			ring.append(q)
	while ring.size() > 3 and ring[0].distance_to(ring[ring.size() - 1]) < 2.0:
		ring.remove_at(ring.size() - 1)
	var r1 := _t26_inset(ring, 1.3)
	var r2 := _t26_inset(ring, 2.8)
	_frustum(ring, y1, r1, y1 + 1.0, T26_TEAL_ROOF.darkened(0.04))
	_frustum(r1, y1 + 1.0, r2, y1 + 1.75, T26_TEAL_ROOF, T26_TEAL_ROOF)
	# Horizontal dark glazed louver slits on the outer west wing wall (snapped to the Jana Pawła II face,
	# proud enough to stand cleanly above the brick entrance portal as seen in face071).
	var w_hit := _t28_snap([poly], Vector2(-1570.0, 437.0), Vector2(-0.72, 0.69))
	if w_hit[2]:
		var sc: Vector2 = w_hit[0]
		var slit_n: Vector2 = w_hit[1]
		var slit_side := Vector2(-slit_n.y, slit_n.x)
		for sy: float in [11.4, 12.6, 13.8]:
			var s_in := sc - slit_n * 0.04
			var s_out := sc + slit_n * 0.28
			var fp := PackedVector2Array([s_in - slit_side * 9.0, s_in + slit_side * 9.0,
					s_out + slit_side * 9.0, s_out - slit_side * 9.0])
			_prism(fp, _g + sy, _g + sy + 0.50, Color("#2f424f"), Color("#2f424f"), M_PAVILION, M_STONE)
		# Three teal piers framing the ground-floor shopfront bays along the wing's north-west flank.
		for k: float in [-9.0, -3.0, 3.0, 9.0]:
			var p := sc + slit_side * k
			_t28_wall_band(p - slit_side * 0.45, p + slit_side * 0.45, slit_n, _g - 0.1, _g + 4.5, 0.26, T26_TEAL_WALL)


## A ring `d` m inside `ring`, vertex for vertex, the mitre capped so a sharp corner doesn't fold over.
func _t26_inset(ring: PackedVector2Array, d: float) -> PackedVector2Array:
	var n := ring.size()
	var out := PackedVector2Array()
	for i in n:
		var n1 := _out(ring, ring[(i + n - 1) % n], ring[i])
		var n2 := _out(ring, ring[i], ring[(i + 1) % n])
		out.append(ring[i] - (n1 + n2) * (d / maxf(1.0 + n1.dot(n2), 1.0)))
	return out


## A rectangle centred on c, `l` along t and `w` across n.
func _t26_rect(c: Vector2, t: Vector2, n: Vector2, l: float, w: float) -> PackedVector2Array:
	return PackedVector2Array([c - t * l * 0.5 - n * w * 0.5, c + t * l * 0.5 - n * w * 0.5,
			c + t * l * 0.5 + n * w * 0.5, c - t * l * 0.5 + n * w * 0.5])


## The point and tangent at distance s along a polyline.
func _t26_along(chain: PackedVector2Array, s: float) -> Array:
	var run := 0.0
	for i in chain.size() - 1:
		var l := chain[i].distance_to(chain[i + 1])
		if l < 0.01:
			continue
		if s <= run + l or i == chain.size() - 2:
			var t := (chain[i + 1] - chain[i]) / l
			return [chain[i] + t * (s - run), t]
		run += l
	return [chain[0], Vector2.RIGHT]


func _t26_len(chain: PackedVector2Array) -> float:
	var l := 0.0
	for i in chain.size() - 1:
		l += chain[i].distance_to(chain[i + 1])
	return l


## A roof box on the clipped footprint `fp` (clipped to `inset`); false when it loses over half its area.
func _t26_box(fp: PackedVector2Array, inset: PackedVector2Array, y0: float, h: float, wall: Color, top: Color) -> bool:
	var clip := _largest(Geometry2D.intersect_polygons(fp, inset))
	if clip.size() < 3 or absf(_area(clip)) < absf(_area(fp)) * 0.5:
		return false
	_prism(clip, y0, y0 + h, wall, top, M_STONE, M_STONE)
	return true


## t26_lumen_plant: the plant units, lift overrun, small boxes, shed and tilted panels on Lumen's two roofs.
func _t26_lumen_plant(g: float, lumens: Array) -> void:
	var y := g + 55.0
	for poly: PackedVector2Array in lumens:
		var inset := _largest(Geometry2D.offset_polygon(poly, -2.2, Geometry2D.JOIN_MITER))
		if inset.size() < 3:
			continue
		if poly.size() == 36:
			# West arc: the outer (west) wall runs from index 0 (south) to 17 (north end).
			var chain := PackedVector2Array()
			for i in range(17, -1, -1):
				chain.append(poly[i])
			var total := _t26_len(chain)
			for k in 8:
				var at := _t26_along(chain, 6.0 + k * 8.0 + 3.25)
				var t: Vector2 = at[1]
				var n := Vector2(-t.y, t.x)
				if not Geometry2D.is_point_in_polygon(at[0] + n * 2.0, poly):
					n = -n
				_t26_box(_t26_rect(at[0] + n * 5.0, t, n, 6.5, 4.5), inset, y, 2.0, PAL_ALUMINIUM, PAL_ROOF_PALE)
			# the lift overrun at the north end, where the arcs meet
			var c0 := (poly[17] + poly[18]) * 0.5
			var t0 := (chain[1] - chain[0]).normalized()
			var n0 := Vector2(-t0.y, t0.x)
			_t26_box(_t26_rect(c0 + t0 * 3.5, t0, n0, 7.0, 9.0), inset, y, 3.5, PAL_PALE_CONCRETE, PAL_PALE_CONCRETE.lightened(0.05))
			# two small boxes at the south end
			for k in 2:
				var at := _t26_along(chain, total - 5.0 - 7.0 * k)
				var t: Vector2 = at[1]
				var n := Vector2(-t.y, t.x)
				if not Geometry2D.is_point_in_polygon(at[0] + n * 2.0, poly):
					n = -n
				_t26_box(_t26_rect(at[0] + n * 5.0, t, n, 3.0, 3.0), inset, y, 1.5, PAL_ALUMINIUM, PAL_ALUMINIUM.lightened(0.05))
		elif poly.size() == 25:
			# North arc: a long plant shed, then six tilted dark panels to the east.
			_t26_box(_t26_rect(Vector2(-1449.0, 364.0), Vector2(1, 0), Vector2(0, 1), 26.0, 10.0), inset, y, 3.0,
					PAL_ROOF_GRAVEL, PAL_ALUMINIUM)
			var chain := PackedVector2Array()
			for i in 12:
				chain.append(poly[i])
			var s0 := 0.0
			var run := 0.0
			for i in 11:
				if chain[i].x < -1434.0:
					s0 = run + chain[i].distance_to(chain[i + 1])
				run += chain[i].distance_to(chain[i + 1])
			for k in 6:
				var at := _t26_along(chain, s0 + 2.0 + 5.0 * k)
				var t: Vector2 = at[1]
				var n := Vector2(-t.y, t.x)
				if not Geometry2D.is_point_in_polygon(at[0] + n * 2.0, poly):
					n = -n
				var cc: Vector2 = at[0] + n * 9.0
				if not Geometry2D.is_point_in_polygon(cc, inset):
					continue
				# the panel's high edge faces south (+z): its low edge sits 0.4 m on the roof, the high 0.9 m
				var south := Vector2(0, 1) if n.y >= 0.0 else Vector2(0, -1)
				south = (south - t * south.dot(t)).normalized()
				var lo := cc - south
				var hi := cc + south
				var a0 := lo - t * 2.0
				var a1 := lo + t * 2.0
				var b0 := hi + t * 2.0
				var b1 := hi - t * 2.0
				_mode = M_STONE
				var nm := Vector3(-south.x * 0.26, 0.97, -south.y * 0.26)
				_quad(Vector3(a0.x, y + 0.4, a0.y), Vector3(a1.x, y + 0.4, a1.y), Vector3(b0.x, y + 0.92, b0.y),
						Vector3(b1.x, y + 0.92, b1.y), nm, PAL_GLASS_NAVY)
	_mode = M_STONE


## t26_brick: a recessed red-brick panel in a stone frame on one wall, centred c, facing n.
func _t26_brick_panel(c: Vector2, n: Vector2, width: float, y0: float, y1: float, off: float) -> void:
	var side := Vector2(-n.y, n.x)
	var fr := 0.4
	var nrm := Vector3(n.x, 0.0, n.y)
	var o := c + n * off
	var fcol := T26_BRICK_FRAME.darkened(0.15)
	_mode = M_STONE
	var hw := width * 0.5
	var l0 := o - side * hw
	var l1 := o + side * hw
	var iin0 := o - side * (hw - fr)
	var iin1 := o + side * (hw - fr)
	_quad(Vector3(iin0.x, y0 + fr, iin0.y), Vector3(iin1.x, y0 + fr, iin1.y), Vector3(iin1.x, y1 - fr, iin1.y),
			Vector3(iin0.x, y1 - fr, iin0.y), nrm, PLAZA_BRICK)
	_quad(Vector3(l0.x, y0, l0.y), Vector3(l1.x, y0, l1.y), Vector3(l1.x, y0 + fr, l1.y), Vector3(l0.x, y0 + fr, l0.y), nrm, fcol)
	_quad(Vector3(l0.x, y1 - fr, l0.y), Vector3(l1.x, y1 - fr, l1.y), Vector3(l1.x, y1, l1.y), Vector3(l0.x, y1, l0.y), nrm, fcol)
	_quad(Vector3(l0.x, y0 + fr, l0.y), Vector3(iin0.x, y0 + fr, iin0.y), Vector3(iin0.x, y1 - fr, iin0.y),
			Vector3(l0.x, y1 - fr, l0.y), nrm, fcol)
	_quad(Vector3(iin1.x, y0 + fr, iin1.y), Vector3(l1.x, y0 + fr, l1.y), Vector3(l1.x, y1 - fr, l1.y),
			Vector3(iin1.x, y1 - fr, iin1.y), nrm, fcol)


## The extras of the 2026-11-26 pass that need the whole site: vents, Lumen's plant, the brick panels,
## the cinema's name, the lift box's grid.
func _t26_extras(g: float, podium: Array, t26: Dictionary) -> void:
	# t26_vents
	var teal: PackedVector2Array = t26["teal"]
	var plate: PackedVector2Array = t26["plate"]
	var egg_c := T26_EGG_C
	for p: Vector2 in [Vector2(-1485.9, 502.3), Vector2(-1474.0, 509.8), Vector2(-1459.8, 506.0), Vector2(-1493.4, 516.5),
			Vector2(-1465.8, 521.7), Vector2(-1484.4, 526.9), Vector2(-1478.4, 481.4), Vector2(-1475.5, 485.1),
			Vector2(-1468.7, 488.9), Vector2(-1483.0, 486.0)]:
		if teal.size() >= 3 and Geometry2D.is_point_in_polygon(p, teal):
			continue
		var d := p - egg_c
		if pow(d.x / T26_EGG_R.x, 2.0) + pow(d.y / T26_EGG_R.y, 2.0) < 1.0:
			continue
		var on_plate := plate.size() >= 3 and Geometry2D.is_point_in_polygon(p, plate)
		var yb := g + (36.0 if on_plate else 35.0)
		_prism(_square(p, 0.6), yb, yb + 0.9, PAL_DARK_STEEL, PAL_DARK_STEEL.lightened(0.06), M_STONE, M_STONE)
	_t26_lumen_plant(g, t26["lumen"])
	if plate.size() >= 3:
		kit_parapet_ring(plate, g + 36.0, 0.52, 0.34, TARASY_HALL_WALL, TARASY_LEDGE)
		var inset := _largest(Geometry2D.offset_polygon(plate, -0.6, Geometry2D.JOIN_MITER))
		var axis := Vector2(0.94, -0.34).normalized()
		var across := Vector2(-axis.y, axis.x)
		var row := Vector2(-1488.0, 509.0)
		for off: float in [-7.4, -2.5, 2.4, 7.3]:
			_t26_box(_t26_rect(row + axis * off, axis, across, 3.4, 2.8), inset, g + 36.0, 1.1,
					Color("#858680"), Color("#a4a59c"))
		_t26_box(_t26_rect(row + across * 2.5, axis, across, 18.0, 0.82), inset, g + 36.0, 0.65,
				Color("#7d817c"), Color("#aeb0a8"))
	# t26_brick: Złota entrance (the first podium wall south of (-1470, 330)) ...
	var best_z := INF
	var best_n := Vector2(0, -1)
	for part: Array in podium:
		var poly: PackedVector2Array = part[0]
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if absf(b.x - a.x) < 1.0 or minf(a.x, b.x) > -1470.0 or maxf(a.x, b.x) < -1470.0:
				continue
			var z := a.y + (b.y - a.y) * (-1470.0 - a.x) / (b.x - a.x)
			var out := _out(poly, a, b)
			if out.y < -0.7 and z >= 330.0 and z < best_z:
				best_z = z
				best_n = out
	if best_z < INF:
		var cz := Vector2(-1470.0, best_z)
		_t26_brick_panel(cz, best_n, 12.0, g + 5.0, g + 13.5, 0.1)
		var sp := cz + best_n * 0.35
		signs.append(["ZŁOTE", Vector3(sp.x, g + 10.0, sp.y), Vector3(best_n.x, 0.0, best_n.y), 1.0, TARASY_GOLD])
		signs.append(["TARASKI", Vector3(sp.x, g + 8.2, sp.y), Vector3(best_n.x, 0.0, best_n.y), 0.6, TARASY_GOLD])
	# ... and the Emilii Plater entrance, behind the ZARAZA and H·M·M boards.
	_t26_brick_panel(Vector2(-1362.0, 448.5), Vector2(0.94, -0.34).normalized(), 14.0, g + 4.8, g + 15.0, 0.12)
	# t26_cinema_sign: the hall's west face, snapped to the nearest wall of the hall (the spec's point is 4 m inside it).
	var hall: PackedVector2Array = t26["hall"]
	if hall.size() >= 3:
		var want := Vector2(-1535.0, 497.0)
		var bq := want
		var bn := Vector2(-0.94, 0.33)
		var bd := INF
		for i in hall.size():
			var a := hall[i]
			var b := hall[(i + 1) % hall.size()]
			var q := Geometry2D.get_closest_point_to_segment(want, a, b)
			if q.distance_to(want) < bd:
				bd = q.distance_to(want)
				bq = q
				bn = _out(hall, a, b)
		var sp2 := bq + bn * 0.3
		signs.append(["MULTIKINKO", Vector3(sp2.x, g + 27.0, sp2.y), Vector3(bn.x, 0.0, bn.y), 1.6, Color("#e0457b")])
	# t26_grid: three beams each way on the lift box's roof.
	var lift: PackedVector2Array = t26["lift"]
	if lift.size() >= 3:
		var x0 := INF
		var x1 := -INF
		var z0 := INF
		var z1 := -INF
		for q in lift:
			x0 = minf(x0, q.x)
			x1 = maxf(x1, q.x)
			z0 = minf(z0, q.y)
			z1 = maxf(z1, q.y)
		for f in [0.25, 0.5, 0.75]:
			var zz: float = lerpf(z0, z1, f)
			_beam(Vector3(x0, g + 28.6, zz), Vector3(x1, g + 28.6, zz), 0.4, PAL_ALUMINIUM)
			var xx: float = lerpf(x0, x1, f)
			_beam(Vector3(xx, g + 29.0, z0), Vector3(xx, g + 29.0, z1), 0.4, PAL_ALUMINIUM)   # laid across the east-west ones, not through them
	_mode = M_STONE


# --- Złote Tarasy, update 2026-11-28 (3D Tiles detail and advertising pass) ---

## Snaps `want` onto the closest edge of `polys` whose outward normal aligns with `prefer_n`.
## Returns [point, outward_normal, found].
func _t28_snap(polys: Array, want: Vector2, prefer_n: Vector2) -> Array:
	var pn := prefer_n.normalized()
	var best_d := INF
	var best_q := want
	var best_n := pn
	var found := false
	for poly_v: Variant in polys:
		var poly: PackedVector2Array = poly_v
		if poly.size() < 3:
			continue
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if a.distance_to(b) < 0.8:
				continue
			var out := _out(poly, a, b)
			if out.dot(pn) < 0.45:
				continue
			var q := Geometry2D.get_closest_point_to_segment(want, a, b)
			var d := q.distance_to(want)
			if d < best_d:
				best_d = d
				best_q = q
				best_n = out
				found = true
	return [best_q, best_n, found]


## A solid cladding band or architectural strip embedded 4 cm into edge a->b and proud by `thick`.
func _t28_wall_band(a: Vector2, b: Vector2, n: Vector2, y0: float, y1: float, thick: float, col: Color, mode := M_STONE) -> void:
	if a.distance_to(b) < 0.4 or y1 <= y0:
		return
	var a0 := a - n * 0.04
	var b0 := b - n * 0.04
	var a1 := a + n * thick
	var b1 := b + n * thick
	_prism(PackedVector2Array([a0, b0, b1, a1]), y0, y1, col, col.darkened(0.08), mode, M_STONE)


## A framed backlit billboard or shop lightbox mounted on wall point `c` facing `n`, anchored into
## the wall so it never floats and proud enough to never z-fight. `proud` lets tall billboards stand
## cleanly in front of the podium's 0.6 m middle ledge. Optional bottom accent stripe.
func _t28_billboard(c: Vector2, n: Vector2, w: float, h: float, y0: float, bg: Color,
		accent := Color(0, 0, 0, 0), frame_col := PAL_DARK_STEEL, proud := 0.24) -> void:
	var side := Vector2(-n.y, n.x)
	var hw := w * 0.5
	var fw := hw + 0.18
	var p0 := c - n * 0.08
	var p1 := c + n * proud
	var box := PackedVector2Array([p0 - side * fw, p0 + side * fw, p1 + side * fw, p1 - side * fw])
	_prism(box, y0 - 0.18, y0 + h + 0.18, frame_col, frame_col.lightened(0.06), M_STONE, M_STONE)
	var face := c + n * (proud + 0.04)
	var fl := face - side * hw
	var fr := face + side * hw
	var nrm := Vector3(n.x, 0.0, n.y)
	_mode = M_LAMP
	_quad(Vector3(fl.x, y0, fl.y), Vector3(fr.x, y0, fr.y), Vector3(fr.x, y0 + h, fr.y),
			Vector3(fl.x, y0 + h, fl.y), nrm, bg)
	if accent.a > 0.1:
		var ah := clampf(h * 0.18, 0.3, 0.95)
		var af := c + n * (proud + 0.07)
		var al := af - side * (hw - 0.12)
		var ar := af + side * (hw - 0.12)
		_quad(Vector3(al.x, y0 + 0.1, al.y), Vector3(ar.x, y0 + 0.1, ar.y),
				Vector3(ar.x, y0 + 0.1 + ah, ar.y), Vector3(al.x, y0 + 0.1 + ah, al.y), nrm, accent)
	_mode = M_STONE


## Places a framed billboard snapped to `polys` and adds one or two centered parody text lines.
func _t28_ad_sign(polys: Array, want: Vector2, prefer_n: Vector2, w: float, h: float, y_rel: float,
		bg: Color, accent: Color, lines: Array, proud := 0.24) -> void:
	var hit := _t28_snap(polys, want, prefer_n)
	if not hit[2]:
		return
	var c: Vector2 = hit[0]
	var n: Vector2 = hit[1]
	var y0 := _g + y_rel
	_t28_billboard(c, n, w, h, y0, bg, accent, PAL_DARK_STEEL, proud)
	var sp := c + n * (proud + 0.12)
	var n3 := Vector3(n.x, 0.0, n.y)
	var count := lines.size()
	for idx in count:
		var spec: Array = lines[idx]
		var word: String = spec[0]
		var col: Color = spec[1]
		var row_h := (h * 0.72) / float(count)
		var sc := minf((w * 0.86) / Neon.length_of(word), row_h / (Neon.ROW_H * Neon.PIXEL))
		var lh := Neon.ROW_H * Neon.PIXEL * sc
		var row_mid := y0 + h * (1.0 - (float(idx) + 0.5) / float(count))
		var sy := row_mid - lh * 0.5
		if accent.a > 0.1:
			sy += h * 0.05
		signs.append([word, Vector3(sp.x, sy, sp.y), n3, sc, col])


## Vertical dark steel mullions along edge a->b to give the glazed shopfront real street rhythm.
func _t28_shop_piers(a: Vector2, b: Vector2, n: Vector2, y0: float, y1: float, pitch: float, col: Color) -> void:
	var length := a.distance_to(b)
	if length < pitch * 1.1:
		return
	var dir := (b - a) / length
	var count := maxi(1, int(floor(length / pitch)))
	for k in range(1, count):
		var p := a + dir * (length * float(k) / float(count))
		_t28_wall_band(p - dir * 0.14, p + dir * 0.14, n, y0, y1, 0.22, col, M_STONE)


## A mall entrance portal: dark steel frame, recessed warm-lit glazing and a projecting dark canopy
## with a warm light strip along its front edge.
func _t28_entrance(polys: Array, want: Vector2, prefer_n: Vector2, w: float, canopy_d: float) -> void:
	var hit := _t28_snap(polys, want, prefer_n)
	if not hit[2]:
		return
	var c: Vector2 = hit[0]
	var n: Vector2 = hit[1]
	var side := Vector2(-n.y, n.x)
	var gy: float = map.terrain_height(c.x, c.y)
	var hw := w * 0.5
	# Side jamb piers and bright glazed entrance surround.
	_t28_wall_band(c - side * (hw + 0.35), c - side * (hw - 0.15), n, gy - 0.2, gy + 4.68, 0.38, PAL_DARK_STEEL)
	_t28_wall_band(c + side * (hw - 0.15), c + side * (hw + 0.35), n, gy - 0.2, gy + 4.68, 0.38, PAL_DARK_STEEL)
	var width := kit_front_out(c - side * (hw - 0.15), c + side * (hw - 0.15), n)
	kit_face(0.08)
	kit_use(Use.LOBBY)
	kit_lobby(0.0, width, gy + 3.95 - _g, Color("#51514b"), true)
	kit_face(0.21)
	for k in 4:
		var u := (float(k) + 0.5) * width / 4.0
		kit_shop_pane(u, gy + 0.12, gy + 3.15, width / 8.0 - 0.14, PAL_DARK_STEEL, TARASY_SHOPFRONT)
	# Projecting dark steel entrance marquee stepped 8 cm clear of the 4.6 m shop canopy.
	var c_in := c - n * 0.08
	var c_out := c + n * canopy_d
	var slab := PackedVector2Array([c_in - side * (hw + 0.5), c_in + side * (hw + 0.5),
			c_out + side * (hw + 0.5), c_out - side * (hw + 0.5)])
	_prism(slab, gy + 4.68, gy + 5.10, PAL_DARK_STEEL, Color("#3a3e44"), M_STONE, M_STONE)
	var fl := c_out + n * 0.05 - side * (hw + 0.45)
	var fr := c_out + n * 0.05 + side * (hw + 0.45)
	_mode = M_LAMP
	_quad(Vector3(fl.x, gy + 4.74, fl.y), Vector3(fr.x, gy + 4.74, fr.y), Vector3(fr.x, gy + 5.02, fr.y),
			Vector3(fl.x, gy + 5.02, fl.y), Vector3(n.x, 0.0, n.y), Color("#f8e8c4"))
	_mode = M_STONE


## The short station-side parking approaches visible under the two P boards. The existing
## street grade supplies their fall into the covered mouths.
func _tarasy_parking(podium: PackedVector2Array) -> void:
	if podium.is_empty():
		return
	for want: Vector2 in [Vector2(-1507.5, 529.3), Vector2(-1488.5, 531.6)]:
		var hit := _t28_snap([podium], want, Vector2.DOWN)
		if not hit[2]:
			continue
		var c: Vector2 = hit[0]
		var out: Vector2 = hit[1]
		var across := Vector2(-out.y, out.x)
		var grade: float = map.terrain_height(c.x, c.y)
		var width := 5.8
		kit_front_out(c - across * width * 0.5, c + across * width * 0.5, out)
		kit_face(0.18)
		kit_proud_block(0.0, width, 0.35, grade - 0.15, grade + 3.85, TARASY_LEDGE)
		kit_face(0.53)
		kit_proud_block(0.4, width - 0.4, 0.06, grade - 0.1, grade + 3.18, Color("#242629"))
		var apron := _t26_rect(c + out * 3.6, out, across, 6.0, width - 0.8)
		var surface := PackedVector3Array()
		for q in apron:
			surface.append(Vector3(q.x, map.terrain_height(q.x, q.y) + 0.06, q.y))
		_mode = M_STONE
		_quad(surface[0], surface[1], surface[2], surface[3], Vector3.UP, Color("#414243"))


## Architectural facade pass (2026-11-28): reddish-pink stone corner bands (NE, SE wave corner, SW
## base), Emilii Plater horizontal louvers, shopfront mullions, projecting entrance canopies (Złota,
## Emilii Plater, Jana Pawła II, Station SE), podium roof skylights and hall roof sedum strip.
func _t28_facades(g: float, podium: Array, t26: Dictionary) -> void:
	var se_pod: PackedVector2Array = t26["se_podium"]
	var ne_pod: PackedVector2Array = t26["ne_podium"]
	var sw_base: PackedVector2Array = t26["sw_base"]
	var hall: PackedVector2Array = t26["hall"]
	var pod_polys: Array = []
	for part: Array in podium:
		pod_polys.append(part[0])
	# 1. NE pink-terracotta stone corner (Emilii Plater / Złota, face251) + horizontal louvers south of it.
	if ne_pod.size() >= 3:
		for i in ne_pod.size():
			var a := ne_pod[i]
			var b := ne_pod[(i + 1) % ne_pod.size()]
			var out := _out(ne_pod, a, b)
			var mid := (a + b) * 0.5
			var l := a.distance_to(b)
			if l < 1.2:
				continue
			# East-facing Emilii Plater wall north of Skylight: top half pink corner, south half louvers.
			if out.x > 0.7 and mid.x > -1405.0 and mid.y < 409.0:
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 4.6, PAL_DARK_STEEL)
				if mid.y < 372.0:
					# Split the long 39 m east edge so only the northern ~21 m is pink stone.
					if l > 25.0:
						var p_split := a.lerp(b, 0.56)
						_t28_wall_band(a, p_split, out, g + 4.75, g + 16.8, 0.12, TARASY_PINK_STONE)
						_t28_wall_band(p_split, b, out, g + 6.6, g + 15.55, 0.06, TARASY_SHOPFRONT)
						for ly: float in [7.0, 9.6, 12.2, 14.8]:
							_t28_wall_band(p_split, b, out, g + ly, g + ly + 0.55, 0.2, TARASY_LEDGE)
					else:
						_t28_wall_band(a, b, out, g + 4.75, g + 16.8, 0.12, TARASY_PINK_STONE)
				else:
					_t28_wall_band(a, b, out, g + 6.6, g + 15.55, 0.06, TARASY_SHOPFRONT)
					for ly: float in [7.0, 9.6, 12.2, 14.8]:
						_t28_wall_band(a, b, out, g + ly, g + ly + 0.55, 0.2, TARASY_LEDGE)
			elif out.y < -0.6 and mid.x > -1425.0 and mid.y < 352.0:
				# Rounded NE corner turn onto Złota in pink-terracotta stone.
				_t28_wall_band(a, b, out, g + 4.75, g + 16.8, 0.12, TARASY_PINK_STONE)
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 4.8, PAL_DARK_STEEL)
			elif out.y < -0.7 and mid.y < 362.0:
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 5.2, PAL_DARK_STEEL)
	# 2. SE podium: reddish-pink corner wall beside the glass wave (zlota44_h000 / face341) + shop mullions.
	if se_pod.size() >= 3:
		for i in se_pod.size():
			var a := se_pod[i]
			var b := se_pod[(i + 1) % se_pod.size()]
			var out := _out(se_pod, a, b)
			var mid := (a + b) * 0.5
			if out.y > 0.5 and mid.y > 443.0:
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 4.4, PAL_DARK_STEEL)
				if mid.x < -1392.5:
					_t28_wall_band(a, b, out, g + 4.75, g + 16.8, 0.12, TARASY_PINK_STONE)
			elif out.x > 0.7 and mid.x > -1369.0:
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 4.6, PAL_DARK_STEEL)
	var sw_outer: PackedVector2Array = t26["sw_outer"]
	# 3. SW hall base: dusty-rose horizontal stone band on the outer podium shell + ground shopfront piers (face071).
	if sw_outer.size() >= 3:
		for i in sw_outer.size():
			var a := sw_outer[i]
			var b := sw_outer[(i + 1) % sw_outer.size()]
			var out := _out(sw_outer, a, b)
			var mid := (a + b) * 0.5
			if (out.x < -0.5 or out.y > 0.6) and mid.y > 466.0 and a.distance_to(b) >= 1.5:
				_t28_wall_band(a, b, out, g + 12.6, g + 13.8, 0.10, TARASY_PINK_STONE)
	if sw_base.size() >= 3:
		for i in sw_base.size():
			var a := sw_base[i]
			var b := sw_base[(i + 1) % sw_base.size()]
			var out := _out(sw_base, a, b)
			var mid := (a + b) * 0.5
			if (out.x < -0.5 or out.y > 0.6) and mid.y > 466.0 and a.distance_to(b) >= 4.2:
				_t28_shop_piers(a, b, out, g - 0.1, g + 4.5, 4.8, PAL_DARK_STEEL)
	# 4. Cinema hall horizontal architectural stone reveal bands on the west face (face071).
	if hall.size() >= 3:
		for i in hall.size():
			var a := hall[i]
			var b := hall[(i + 1) % hall.size()]
			var out := _out(hall, a, b)
			if out.x < -0.75 and a.distance_to(b) >= 4.0:
				_t28_wall_band(a, b, out, g + 21.4, g + 21.8, 0.12, TARASY_LEDGE)
	# 5. Four street entrances with dark doors, warm transoms and projecting canopies.
	_t28_entrance(pod_polys, Vector2(-1470.0, 355.0), Vector2(-0.2, -0.98), 10.5, 2.4)   # Złota entrance
	_t28_entrance(pod_polys, Vector2(-1362.0, 448.5), Vector2(0.94, -0.34), 8.6, 2.1)   # Emilii Plater entrance
	_t28_entrance(pod_polys, Vector2(-1560.5, 452.5), Vector2(-0.94, 0.33), 7.6, 2.0)   # Jana Pawła II entrance
	_t28_entrance(pod_polys, Vector2(-1378.5, 457.5), Vector2(0.15, 0.99), 7.8, 1.9)    # Station SE entrance
	_tarasy_parking(sw_base)
	# 6. Podium roof skylights on the dark grey NE and NW terraces (h180 / h225 / h135), raised above
	# the 18 m podium plates so every skylight is crisp and strictly inside its roof polygon.
	for sk: Array in [[Vector2(-1406.0, 353.0), 4.6, 4.6], [Vector2(-1402.0, 365.0), 4.6, 4.6],
			[Vector2(-1395.0, 381.0), 4.6, 4.6], [Vector2(-1418.0, 355.0), 4.6, 4.2],
			[Vector2(-1553.0, 396.0), 4.8, 4.2], [Vector2(-1543.0, 388.0), 4.4, 4.0]]:
		var c: Vector2 = sk[0]
		var rx := float(sk[1]) * 0.5
		var rz := float(sk[2]) * 0.5
		var curb := PackedVector2Array([c + Vector2(-rx, -rz), c + Vector2(rx, -rz), c + Vector2(rx, rz), c + Vector2(-rx, rz)])
		_prism(curb, g + 17.0, g + 18.85, Color("#b6bcbf"), Color("#5c829c"), M_STONE, M_GLASS_ROOF)
	# Small green sedum planter behind the white egg on the cinema hall roof (h045 / zlota44_h000).
	var sedum := _t26_rect(Vector2(-1516.5, 506.0), Vector2(0.65, 0.76), Vector2(-0.76, 0.65), 11.0, 3.2)
	_prism(sedum, g + 35.0, g + 35.55, PAL_DARK_STEEL, TARASY_TERRACE, M_STONE, M_STONE)
	_mode = M_STONE


## Advertising and parody brand signs across all four street faces (2026-11-28, 3D Tiles refs):
## electronics (PLUTON RTV), fast food (MAKBUŁA), cinema (MULTIKINKO / KINO 4D), fashion (STYLÓWKA /
## KAPCIE / 5F SPORT), books (EMPIRYK), chemist (ROSZMAN), coffee (STARY BAKS), office leasing (BIURA)
## and promo billboards. Every board is clear of tarasy_screen.gd and existing TARASY_BOARDS.
func _t28_ads(g: float, podium: Array, t26: Dictionary) -> void:
	var pod_polys: Array = []
	for part: Array in podium:
		pod_polys.append(part[0])
	var se_list: Array = [t26["se_podium"]] if (t26["se_podium"] as PackedVector2Array).size() >= 3 else pod_polys
	var ne_list: Array = [t26["ne_podium"]] if (t26["ne_podium"] as PackedVector2Array).size() >= 3 else pod_polys
	var sw_list: Array = [t26["sw_outer"]] if (t26["sw_outer"] as PackedVector2Array).size() >= 3 else pod_polys
	var hall_list: Array = [t26["hall"]] if (t26["hall"] as PackedVector2Array).size() >= 3 else pod_polys
	var sb_list: Array = [t26["south_band"]] if (t26["south_band"] as PackedVector2Array).size() >= 3 else pod_polys
	var lift_list: Array = [t26["lift"]] if (t26["lift"] as PackedVector2Array).size() >= 3 else pod_polys
	var sky_list: Array = [t26["skylight"]] if (t26["skylight"] as PackedVector2Array).size() >= 3 else []
	var white := Color(1.0, 1.0, 1.0)
	var gold := Color(1.0, 0.84, 0.22)
	var orange := Color(1.0, 0.56, 0.16)
	var red := Color(0.92, 0.14, 0.16)
	var pink := Color("#f04d88")
	var cyan := Color(0.55, 0.92, 1.0)
	# 1. Station-side SE podium (under Skylight / ZŁOTE TARASKI grey box, facing south toward plaza/station).
	_t28_ad_sign(se_list, Vector2(-1387.5, 455.2), Vector2(0.28, 0.96), 7.6, 2.8, 6.2,
			Color("#cf2634"), gold, [["MAKBUŁA", gold]])
	_t28_ad_sign(se_list, Vector2(-1376.0, 457.7), Vector2(0.10, 0.99), 8.6, 2.8, 6.2,
			Color("#284c8e"), orange, [["PLUTON RTV", white]])
	_t28_ad_sign(se_list, Vector2(-1380.0, 457.0), Vector2(0.18, 0.98), 9.2, 2.4, 10.7,
			Color("#ede8df"), Color("#c4384e"), [["STYLÓWKA", red]])
	# 2. Station-side south curved glass band: big magenta billboard beside the left blue P board (face341).
	_t28_ad_sign(sb_list, Vector2(-1519.5, 523.5), Vector2(-0.55, 0.83), 9.8, 6.2, 21.5,
			Color("#cc2c6c"), Color("#f2c94c"), [["MEGA RABAT", white], ["PROMOCJA", gold]])
	# Lower south curve under the white soffit: promo banner & coffee shop.
	_t28_ad_sign(sw_list, Vector2(-1506.0, 526.0), Vector2(-0.22, 0.97), 9.0, 2.5, 6.0,
			Color("#d82a5a"), gold, [["PROMOCJA", white]])
	_t28_ad_sign(sw_list, Vector2(-1486.0, 527.5), Vector2(0.16, 0.99), 7.8, 2.4, 6.0,
			Color("#247c50"), Color("#cde8d6"), [["STARY BAKS", white]])
	# 3. Lift box east face facing the sunken plaza: pink cinema sign (h270 / h315).
	var lift_hit := _t28_snap(lift_list, Vector2(-1436.8, 496.8), Vector2(0.94, -0.33))
	if lift_hit[2]:
		var lc: Vector2 = lift_hit[0] + (lift_hit[1] as Vector2) * 0.32
		var ln: Vector2 = lift_hit[1]
		signs.append(["MULTIKINKO", Vector3(lc.x, g + 22.0, lc.y), Vector3(ln.x, 0.0, ln.y), 1.05, pink])
	# 4. Jana Pawła II cinema hall upper wall (face071 / h045 / h090): ZŁOTE TARASKI + MULTIKINKO + KINO 4D + posters.
	var hall_n_hit := _t28_snap(hall_list, Vector2(-1545.5, 480.0), Vector2(-0.94, 0.33))
	if hall_n_hit[2]:
		var hc: Vector2 = hall_n_hit[0] + (hall_n_hit[1] as Vector2) * 0.35
		var hn: Vector2 = hall_n_hit[1]
		signs.append(["ZŁOTE", Vector3(hc.x, g + 28.0, hc.y), Vector3(hn.x, 0.0, hn.y), 1.35, TARASY_GOLD])
		signs.append(["TARASKI", Vector3(hc.x, g + 25.4, hc.y), Vector3(hn.x, 0.0, hn.y), 0.8, TARASY_GOLD])
	var hall_s_hit := _t28_snap(hall_list, Vector2(-1533.0, 510.5), Vector2(-0.82, 0.56))
	if hall_s_hit[2]:
		var hc2: Vector2 = hall_s_hit[0] + (hall_s_hit[1] as Vector2) * 0.35
		var hn2: Vector2 = hall_s_hit[1]
		signs.append(["KINO 4D", Vector3(hc2.x, g + 26.8, hc2.y), Vector3(hn2.x, 0.0, hn2.y), 1.3, gold])
	# Three bold colorful vertical cinema poster lightboxes on the lower-mid cinema hall wall (clear of 15.9 m cornice).
	_t28_ad_sign(hall_list, Vector2(-1546.0, 478.0), Vector2(-0.94, 0.33), 5.2, 5.8, 16.4,
			Color("#3654a8"), gold, [["KINO 4D", gold]])
	_t28_ad_sign(hall_list, Vector2(-1542.5, 488.0), Vector2(-0.94, 0.33), 5.2, 5.8, 16.4,
			Color("#c42b5e"), gold, [["MEGA RABAT", white]])
	_t28_ad_sign(hall_list, Vector2(-1539.0, 498.0), Vector2(-0.94, 0.33), 5.2, 5.8, 16.4,
			Color("#d88e24"), Color("#2c2420"), [["STYLÓWKA", white]])
	# 5. Jana Pawła II lower shopfront strip below the cinema hall (face071: clean above/below the 9.8 m ledge).
	_t28_ad_sign(sw_list, Vector2(-1544.5, 474.5), Vector2(-0.94, 0.33), 5.8, 2.2, 6.0,
			Color("#2a2e35"), Color("#e8e4dc"), [["EMPIRYK", white]])
	_t28_ad_sign(sw_list, Vector2(-1542.5, 481.0), Vector2(-0.94, 0.33), 5.6, 2.2, 6.0,
			Color("#267a90"), cyan, [["5F SPORT", white]])
	_t28_ad_sign(sw_list, Vector2(-1542.0, 482.5), Vector2(-0.94, 0.33), 6.2, 2.2, 10.3,
			Color("#f2f3f4"), red, [["ROSZMAN", red]])
	_t28_ad_sign(sw_list, Vector2(-1539.0, 492.0), Vector2(-0.94, 0.33), 6.6, 2.2, 6.0,
			Color("#284c8e"), orange, [["PLUTON RTV", gold]])
	_t28_ad_sign(sw_list, Vector2(-1538.5, 493.5), Vector2(-0.94, 0.33), 6.4, 2.2, 10.3,
			Color("#cf2634"), gold, [["MAKBUŁA", gold]])
	_t28_ad_sign(sw_list, Vector2(-1534.5, 502.5), Vector2(-0.90, 0.44), 6.8, 2.2, 10.3,
			Color("#e2a628"), Color("#2c2420"), [["STYLÓWKA", white]])
	_t28_ad_sign(sw_list, Vector2(-1534.0, 504.0), Vector2(-0.88, 0.48), 5.8, 2.2, 6.0,
			Color("#e45824"), gold, [["KAPCIE", white]])
	# 6. Emilii Plater north of Skylight (face251 / h225): PLUTON RTV + GALERIA on pink NE corner,
	# big framed red fashion billboard standing 0.72 m proud so it clears the 9.8 m ledge cleanly.
	_t28_ad_sign(ne_list, Vector2(-1395.5, 357.5), Vector2(0.94, -0.34), 9.6, 2.9, 10.6,
			Color("#284c8e"), orange, [["PLUTON RTV", white]])
	_t28_ad_sign(ne_list, Vector2(-1393.5, 363.0), Vector2(0.94, -0.34), 7.4, 2.3, 6.0,
			Color("#ede8df"), gold, [["GALERIA", red]])
	_t28_ad_sign(ne_list, Vector2(-1383.5, 390.5), Vector2(0.94, -0.34), 12.2, 5.8, 7.6,
			Color("#c42842"), Color("#f2c94c"), [["NOWA KOLEKCJA", white], ["WYPRZEDAŻ", gold]], 0.72)
	# 7. Skylight north base banner (edge 20 facing Złota / Emilii Plater, 100% clear of tarasy_screen.gd
	# on the east & south-east faces): tall burgundy office-leasing banner (h225 / face251 motif).
	if not sky_list.is_empty():
		_t28_ad_sign(sky_list, Vector2(-1369.5, 405.5), Vector2(-0.30, -0.95), 9.8, 9.4, 7.6,
				Color("#a62b4b"), Color("#e8a2b2"), [["BIURA", white], ["DO WYNAJĘCIA", gold]])
	# 8. Złota north podium (west and east of the Złota brick entrance): tall teal promo billboard
	# proud of the 9.8 m ledge, plus coffee and chemist shop lightboxes below the ledge.
	_t28_ad_sign(pod_polys, Vector2(-1508.0, 369.5), Vector2(-0.34, -0.94), 11.4, 5.4, 7.2,
			Color("#247c8e"), gold, [["MEGA RABAT", white], ["GALERIA", gold]], 0.72)
	_t28_ad_sign(pod_polys, Vector2(-1536.0, 379.5), Vector2(-0.34, -0.94), 7.6, 2.4, 6.0,
			Color("#247c50"), Color("#cde8d6"), [["STARY BAKS", white]])
	_t28_ad_sign(ne_list, Vector2(-1430.0, 348.0), Vector2(-0.32, -0.95), 7.0, 2.4, 6.0,
			Color("#f2f3f4"), red, [["ROSZMAN", red]])
	# 9. Lumen west parapet leasing banner facing Jana Pawła II (face071).
	var lumens: Array = t26["lumen"]
	if not lumens.is_empty():
		_t28_ad_sign([lumens[0]], Vector2(-1544.5, 424.5), Vector2(-0.95, 0.30), 11.5, 2.2, 51.6,
				Color("#4a6e96"), Color("#f0e8dc"), [["BIURA", white]])
	_mode = M_STONE


## The guitar sign by the café on the podium's south-east corner (F, 2026-11-11, his photos and the
## orthophoto: it stands on the pavement at about (-1349, 457.5), on a black pole with a menu box,
## facing the crossing): a big electric guitar, the red body and the cream rim in neon, a pale wood
## neck, the café's parody badge on the body (HARD BLOK CAFE: a hard rock of the prefab blocks; its
## colours are not the real one's). One flat slab per part, lit at night (M_LAMP).
const GUITAR_AT := Vector2(-1349.0, 457.5)
const GUITAR_FACE := Vector2(0.42, 0.91)
const GUITAR_SCALE := 0.9
const GUITAR_RED := Color("#b8321f")
const GUITAR_RIM := Color("#f1d9a6")
const GUITAR_WOOD := Color("#d9a253")
const GUITAR_BADGE := Color("#f4ecd8")
## The body's outline (metres before GUITAR_SCALE, y up from its bottom, x to the viewer's right):
## a double cutaway, the right horn the taller.
const GUITAR_BODY := [Vector2(0.0, 0.0), Vector2(1.2, 0.12), Vector2(2.1, 0.6), Vector2(2.5, 1.5), Vector2(2.3, 2.4),
		Vector2(2.05, 2.9), Vector2(2.25, 3.7), Vector2(2.35, 4.6), Vector2(2.0, 5.05), Vector2(1.5, 4.6),
		Vector2(1.0, 4.0), Vector2(0.45, 3.85), Vector2(-0.45, 3.85), Vector2(-1.0, 4.0), Vector2(-1.6, 4.4),
		Vector2(-2.05, 4.25), Vector2(-2.2, 3.5), Vector2(-2.0, 2.85), Vector2(-2.4, 2.0), Vector2(-2.5, 1.2),
		Vector2(-2.0, 0.5), Vector2(-1.1, 0.06)]
const GUITAR_HEAD := [Vector2(-0.4, 0.0), Vector2(0.4, 0.0), Vector2(0.75, 0.5), Vector2(0.85, 1.6),
		Vector2(0.55, 1.95), Vector2(-0.15, 1.8), Vector2(-0.5, 1.2)]


func _tarasy_guitar(g: float) -> void:
	var c := GUITAR_AT
	var base: float = map.terrain_height(c.x, c.y)
	var f := GUITAR_FACE.normalized()
	var right := Vector3(f.y, 0.0, -f.x)
	var n := Vector3(f.x, 0.0, f.y)
	var o := Vector3(c.x, base, c.y)
	var sc := GUITAR_SCALE
	_mode = M_STONE
	# The foot: a black box with the menu's lit panel on its face, the pole up to the body.
	_prism(_square(c, 0.75), base - 0.3, base + 2.6, Color("#202224"), Color("#2a2c2e"), M_STONE, M_STONE)
	var menu := o + n * 0.77 + Vector3.UP * 0.5
	_mode = M_LAMP
	_quad(menu - right * 0.5, menu + right * 0.5, menu + right * 0.5 + Vector3.UP * 1.7, menu - right * 0.5 + Vector3.UP * 1.7,
			n, Color("#f3efe4"))
	_mode = M_STONE
	_prism(_circle(c, 0.32, 8), base + 2.6, base + 5.4, Color("#2a2c2e"), Color("#2a2c2e"), M_STONE, M_STONE)
	var body_y := base + 5.0
	var body := PackedVector2Array()
	for q: Vector2 in GUITAR_BODY:
		body.append(q * sc)
	_upright_slab(body, o + Vector3.UP * (body_y - base), right, n, 0.9, GUITAR_RED, GUITAR_RIM, M_LAMP, M_LAMP)
	# The pickguard, a pale scratch plate, and the badge: a cream disc the words sit on.
	var guard := PackedVector2Array([Vector2(-0.5, 3.75), Vector2(0.5, 3.75), Vector2(1.3, 3.2), Vector2(1.6, 2.2),
			Vector2(1.0, 1.6), Vector2(-0.9, 1.9), Vector2(-1.5, 2.7), Vector2(-1.2, 3.5)])
	for i in guard.size():
		guard[i] *= sc
	_upright_slab(guard, o + Vector3.UP * (body_y - base) + n * 0.47, right, n, 0.04, Color("#e9e2d2"), Color("#e9e2d2"), M_STONE, M_STONE)
	var badge := _circle(Vector2(0.0, 1.7) * sc, 1.45 * sc, 18)
	_upright_slab(badge, o + Vector3.UP * (body_y - base) + n * 0.5, right, n, 0.04, GUITAR_BADGE, GUITAR_BADGE, M_LAMP, M_LAMP)
	# The neck from the body's notch to the head, frets as dark bands; the headstock tilted.
	var neck := PackedVector2Array([Vector2(-0.42, 3.6), Vector2(0.42, 3.6), Vector2(0.36, 11.2), Vector2(-0.36, 11.2)])
	for i in neck.size():
		neck[i] *= sc
	_upright_slab(neck, o + Vector3.UP * (body_y - base), right, n, 0.5, GUITAR_WOOD, GUITAR_RIM, M_LAMP, M_LAMP)
	var head := PackedVector2Array()
	for q: Vector2 in GUITAR_HEAD:
		head.append((q + Vector2(0.0, 11.2)) * sc)
	_upright_slab(head, o + Vector3.UP * (body_y - base), right, n, 0.45, GUITAR_RIM, GUITAR_WOOD, M_LAMP, M_LAMP)
	_mode = M_STONE
	for k in 7:
		var y := (4.4 + k * 0.95) * sc
		var a := o + Vector3.UP * (body_y - base + y) + n * 0.27
		_quad(a - right * 0.36 * sc, a + right * 0.36 * sc, a + right * 0.36 * sc + Vector3.UP * 0.07, a - right * 0.36 * sc + Vector3.UP * 0.07,
				n, Color("#6b4a2a"))
	var word_at := o + Vector3.UP * (body_y - base + 1.95 * sc) + n * 0.55
	signs.append(["HARD BLOK", word_at, n, 0.22, Color(0.85, 0.12, 0.1)])
	signs.append(["CAFE", word_at - Vector3.UP * 0.75, n, 0.2, Color(0.85, 0.12, 0.1)])
	_collide(_square(c, 0.8))


## A flat upright slab: plan-free outline `poly` (x along `right`, y up) at `o`, `thick` deep about
## the plane through o facing `n`; front and back faces in `face`, the edge round it in `side`.
func _upright_slab(poly: PackedVector2Array, o: Vector3, right: Vector3, n: Vector3, thick: float, face: Color,
		side: Color, face_mode: float, side_mode: float) -> void:
	var at := func(q: Vector2, d: float) -> Vector3:
		return o + right * q.x + Vector3.UP * q.y + n * d
	var idx := Geometry2D.triangulate_polygon(poly)
	_mode = face_mode
	for t in range(0, idx.size() - 2, 3):
		var a := poly[idx[t]]
		var b := poly[idx[t + 1]]
		var c := poly[idx[t + 2]]
		_tri(at.call(a, thick * 0.5), at.call(b, thick * 0.5), at.call(c, thick * 0.5), n, face,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
		_tri(at.call(a, -thick * 0.5), at.call(c, -thick * 0.5), at.call(b, -thick * 0.5), -n, face.darkened(0.2),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	_mode = side_mode
	var ccw := not Geometry2D.is_polygon_clockwise(poly)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var e := (b - a).normalized()
		var out2 := Vector2(e.y, -e.x) if ccw else Vector2(-e.y, e.x)
		var out := (right * out2.x + Vector3.UP * out2.y).normalized()
		_quad(at.call(a, -thick * 0.5), at.call(b, -thick * 0.5), at.call(b, thick * 0.5), at.call(a, thick * 0.5), out, side)


## The guitar's café on the podium's south-east corner (the orthophoto: its tables under white
## umbrellas along the podium's south face): its parody name over the door, and the umbrellas.
func _tarasy_cafe(g: float) -> void:
	var face := Vector3(0.12, 0.0, 0.99)
	signs.append(["HARD BLOK", Vector3(-1365.0, g + 4.6, 457.9), face, 0.35, Color(0.95, 0.2, 0.15)])
	for c: Vector2 in [Vector2(-1371.5, 460.6), Vector2(-1367.0, 461.0), Vector2(-1362.5, 460.8), Vector2(-1358.2, 460.2)]:
		_umbrella(c, 0.13, map.terrain_height(c.x, c.y), Color("#f3f0e8"))


## Złote Tarasy's sunken plaza (site `tarasy_plaza`, the SUNKEN rings did the walls, shops and
## treads): white café umbrellas by the shops on its west half (F's photos 5de57b27, 71bbdf44).
const PLAZA_UMBRELLAS := [Vector2(-1421.0, 481.5), Vector2(-1416.0, 477.5), Vector2(-1411.5, 482.5),
		Vector2(-1416.5, 486.5), Vector2(-1406.0, 479.0), Vector2(-1402.0, 485.0), Vector2(-1424.5, 485.0)]


func _tarasy_plaza_dress() -> void:
	for c: Vector2 in PLAZA_UMBRELLAS:
		_umbrella(c, 0.3, map.terrain_height(c.x, c.y), Color("#f1eee6"))


## Skylight's main faces have punched windows in grey stone. The west end looking over the
## atrium is glass, rising to a short scoop and a silver hood. The east deck holds the plant.
const SKY_CLAD := Color("#95999a")
const SKY_ROOF := Color("#686b69")
const SKY_GLASS := Color("#4c6b76")


func _tarasy_skylight(poly: PackedVector2Array, y0: float, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	var c := _centre(poly)
	var clad := skin_use(S_PUNCHED, Use.OFFICE)
	var glass := kit_glass_mode(GlassProfiles.SKYLIGHT_BELT)
	var east_dir := Vector2(0.95, -0.31).normalized()
	var east_side := Vector2(-east_dir.y, east_dir.x)
	var foot := _largest(Geometry2D.offset_polygon(poly, -1.0, Geometry2D.JOIN_MITER))
	if foot.size() < 3:
		foot = poly
	_prism(foot, y0, g + 5.0, SKY_GLASS.darkened(0.25), none, M_PAVILION, M_STONE)
	_prism(poly, g + 5.0, g + 5.5, SKY_CLAD.lightened(0.15), SKY_ROOF, M_STONE, M_STONE)
	_prism(poly, g + 5.5, g + 20.0, SKY_CLAD, none, M_STONE)
	_tarasy_skylight_slots(poly, g)

	# The belt projects gently below the shaft, within the existing screen's wall offsets.
	var belt := PackedVector2Array()
	for q in poly:
		belt.append(c + (q - c) * 1.012)
	_prism(belt, g + 20.0, g + 33.0, SKY_GLASS, none, glass)

	var run := 0.0
	var keep := _mode
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var n := _out(poly, a, b)
		var scoop := n.dot(east_dir) < -0.68
		_mode = glass if scoop else clad
		_wall(a, b, g + 33.0, g + 100.0, n, SKY_GLASS.darkened(0.12) if scoop else SKY_CLAD, run)
		run += a.distance_to(b)
	_mode = keep

	var roof_join := c - east_dir * 14.0
	var east := _largest(Geometry2D.intersect_polygons(poly,
			_t26_rect(roof_join + east_dir * 40.0, east_dir, east_side, 80.0, 100.0)))
	var west := _largest(Geometry2D.intersect_polygons(poly,
			_t26_rect(roof_join - east_dir * 40.0, east_dir, east_side, 80.0, 100.0)))
	_prism(east, g + 100.0, g + 105.0, SKY_CLAD, SKY_ROOF, clad, M_STONE)
	kit_parapet_ring(east, g + 105.0, 0.75, 0.46, SKY_CLAD, SKY_CLAD.lightened(0.12))
	_prism(west, g + 100.0, g + 100.5, SKY_ROOF, SKY_ROOF, glass, M_STONE)
	var cap_c := Vector2(-1403.7, 428.9)
	var cap_lower := _t26_ellipse(cap_c, 5.1, 3.7, 14)
	var cap_eave := _t26_ellipse(cap_c + east_dir * 0.55, 4.8, 3.35, 14)
	var cap_top := _t26_ellipse(cap_c + east_dir * 1.35, 2.7, 1.8, 14)
	_mode = glass
	_frustum(cap_lower, g + 100.5, cap_eave, g + 102.65, SKY_GLASS.darkened(0.2))
	_mode = M_STONE
	_frustum(cap_eave, g + 102.65, cap_top, g + 104.45, Color("#c1c6c7"), Color("#d3d5d4"))

	var plant_c := c + east_dir * 8.0
	var plant := _t26_rect(plant_c, east_dir, east_side, 25.0, 10.5)
	_prism(plant, g + 105.0, g + 107.0, Color("#828681"), SKY_ROOF, M_STONE, M_STONE)
	for off: float in [-8.0, -2.5, 3.0, 8.5]:
		var unit := plant_c + east_dir * off - east_side * 1.2
		_prism(_t26_rect(unit, east_dir, east_side, 3.6, 4.8),
				g + 107.0, g + 108.3, Color("#9d9e95"), Color("#b2b3ab"), M_STONE, M_STONE)
	var duct := _t26_rect(plant_c + east_side * 2.6, east_dir, east_side, 21.5, 0.9)
	_prism(duct, g + 107.0, g + 107.75, Color("#9b9d96"), Color("#b1b2ab"), M_STONE, M_STONE)
	for spot: Vector2 in [plant_c - east_dir * 10.8, plant_c + east_dir * 10.7]:
		var foot_y := g + 107.0
		var mast_top := foot_y + (4.2 if spot.x < plant_c.x else 2.9)
		_beam(Vector3(spot.x, foot_y, spot.y), Vector3(spot.x, mast_top, spot.y), 0.28, PAL_ALUMINIUM, false)
		var a := spot - east_dir * 0.65
		var b := spot + east_dir * 0.65
		_beam(Vector3(a.x, mast_top - 0.2, a.y), Vector3(b.x, mast_top - 0.2, b.y), 0.25, PAL_ALUMINIUM, false)


## The tall, narrow windows in the three low stone rows, below the green glass belt.
func _tarasy_skylight_slots(poly: PackedVector2Array, g: float) -> void:
	kit_night("office_rows")
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if a.distance_to(b) < 3.2:
			continue
		var w := kit_front_out(a, b, _out(poly, a, b))
		var bays := maxi(1, roundi(w / 3.1))
		var axes: Array = []
		for k in bays:
			axes.append(w * (float(k) + 0.5) / bays)
		kit_panes(axes, [g + 8.0, g + 12.1, g + 16.2], 0.45, 2.15, SKY_GLASS.darkened(0.2), 0.06)


## North and south eaves at successive eastings, from the top view and the mapped atrium floor.
## The south edge turns into the drum and descends toward the station under the Skylight end.
const TARASY_EAVES := [
	Vector3(-1515.0, 415.0, 424.0), Vector3(-1511.0, 406.0, 448.0),
	Vector3(-1506.0, 401.0, 458.0), Vector3(-1499.0, 395.0, 467.0),
	Vector3(-1487.0, 379.0, 475.0), Vector3(-1475.0, 372.0, 478.5),
	Vector3(-1463.0, 369.7, 472.0), Vector3(-1452.0, 369.9, 470.0),
	Vector3(-1445.0, 370.3, 475.0), Vector3(-1434.0, 372.3, 472.2),
	Vector3(-1424.0, 376.0, 464.0), Vector3(-1416.0, 385.5, 460.0),
	Vector3(-1411.0, 393.7, 454.0), Vector3(-1407.8, 404.0, 444.0),
]
## Crest centres estimated from p1_zt_top.png. Entries are x, z, radius and lift in metres.
const TARASY_LOBES := [
	Vector4(-1458.0, 389.0, 11.0, 5.2), # north
	Vector4(-1479.0, 399.0, 9.5, 4.5),  # north-west shoulder
	Vector4(-1498.0, 416.0, 10.8, 5.0), # west
	Vector4(-1491.0, 439.0, 11.4, 5.2), # cinema side
	Vector4(-1471.0, 455.0, 8.8, 4.9),  # beside the drum
	Vector4(-1461.0, 427.0, 12.5, 6.0), # centre
	Vector4(-1435.0, 405.0, 12.2, 6.0), # beside Skylight
	Vector4(-1426.0, 430.0, 10.5, 5.2), # east shoulder
	Vector4(-1433.0, 452.0, 10.0, 4.9), # station sweep
]
const TARASY_MESH_PITCH := 3.0
const TARASY_WAVE_GLASS := M_GLASS_ROOF + 0.5
const TARASY_GLASS_VALLEY := Color("#4a5d78")
const TARASY_GLASS_CREST := Color("#6a7f9c")


func _tarasy_eaves(x: float) -> Vector2:
	for i in range(1, TARASY_EAVES.size()):
		var a: Vector3 = TARASY_EAVES[i - 1]
		var b: Vector3 = TARASY_EAVES[i]
		if x <= b.x:
			var t := clampf(inverse_lerp(a.x, b.x, x), 0.0, 1.0)
			return Vector2(lerpf(a.y, b.y, t), lerpf(a.z, b.z, t))
	var last: Vector3 = TARASY_EAVES.back()
	return Vector2(last.y, last.z)


## The lobes touch like the squares of a quilt: the smooth maximum of one paraboloid a lobe, so a
## crease is a narrow valley where two meet, not a flat between separate bumps.
func _tarasy_wave_lift(p: Vector2) -> float:
	const SHARPNESS := 2.4
	var sum := 0.0
	for lobe: Vector4 in TARASY_LOBES:
		var reach := lobe.z * 1.25
		sum += exp(SHARPNESS * lobe.w * (1.0 - p.distance_squared_to(Vector2(lobe.x, lobe.y)) / (reach * reach)))
	return maxf(log(sum + 0.05) / SHARPNESS, -1.0)


## Feather the inner roof down to the perimeter, which falls toward the station plaza.
func _tarasy_wave_profile(p: Vector2, lift: float) -> Vector2:
	var eaves := _tarasy_eaves(p.x)
	var edge := minf(p.y - eaves.x, eaves.y - p.y)
	var ends := minf(p.x - (TARASY_EAVES.front() as Vector3).x, (TARASY_EAVES.back() as Vector3).x - p.x)
	var feather := smoothstep(0.0, 13.0, minf(edge, ends))
	var rim := lerpf(18.2, 6.4, smoothstep(431.0, 474.0, p.y))
	var inner := lerpf(25.8, 22.2, smoothstep(440.0, 470.0, p.y))
	return Vector2(_g + lerpf(rim, inner + lift, feather), lift * feather)


func _tarasy_wave_height(p: Vector2) -> float:
	return _tarasy_wave_profile(p, _tarasy_wave_lift(p)).x


func _tarasy_wave(site: Dictionary) -> void:
	if (site.get("domes", []) as Array).is_empty():
		return
	var first: Vector3 = TARASY_EAVES.front()
	# Include every bend so the skirt follows the eaves all the way into the adjoining walls.
	var eastings := PackedFloat32Array([first.x])
	var column_pitch := TARASY_MESH_PITCH * sqrt(3.0) * 0.5
	for i in range(1, TARASY_EAVES.size()):
		var a: Vector3 = TARASY_EAVES[i - 1]
		var b: Vector3 = TARASY_EAVES[i]
		var spans := roundi((b.x - first.x) / column_pitch) - roundi((a.x - first.x) / column_pitch)
		for j in range(1, spans + 1):
			eastings.append(lerpf(a.x, b.x, float(j) / spans))
	var columns := eastings.size() - 1
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var starts := PackedInt32Array()
	var dx := Vector2(0.3, 0.0)
	var dz := Vector2(0.0, 0.3)
	for i in eastings.size():
		starts.append(points.size())
		var x := eastings[i]
		var eaves := _tarasy_eaves(x)
		var bays := maxi(2, roundi((eaves.y - eaves.x) / TARASY_MESH_PITCH))
		for j in bays + 1:
			var stagger := 0.5 if i % 2 == 1 and j > 0 and j < bays else 0.0
			var p := Vector2(x, lerpf(eaves.x, eaves.y, (float(j) + stagger) / bays))
			var profile := _tarasy_wave_profile(p, _tarasy_wave_lift(p))
			points.append(Vector3(p.x, profile.x, p.y))
			colors.append(TARASY_GLASS_VALLEY.lerp(TARASY_GLASS_CREST, smoothstep(0.5, 5.4, profile.y)))
			var hx := _tarasy_wave_height(p + dx) - _tarasy_wave_height(p - dx)
			var hz := _tarasy_wave_height(p + dz) - _tarasy_wave_height(p - dz)
			normals.append(Vector3(-hx, 2.0 * dx.x, -hz).normalized())
	starts.append(points.size())

	_mode = TARASY_WAVE_GLASS
	for i in columns:
		var a := starts[i]
		var b := starts[i + 1]
		var end_a := b - 1
		var end_b := starts[i + 2] - 1
		# Zip two north-to-south runs together, taking the shorter diagonal at each step.
		while a < end_a or b < end_b:
			if b == end_b or (a < end_a and absf(points[a + 1].z - points[b].z) < absf(points[b + 1].z - points[a].z)):
				_tarasy_wave_triangle(points, normals, colors, a, b, a + 1)
				a += 1
			else:
				_tarasy_wave_triangle(points, normals, colors, a, b, b + 1)
				b += 1

	# The rim and collision follow the exact vertices of the skin's perimeter.
	var rim := PackedVector3Array()
	for i in range(starts[1]):
		rim.append(points[i])
	for i in range(1, columns):
		rim.append(points[starts[i + 1] - 1])
	for i in range(points.size() - 1, starts[columns] - 1, -1):
		rim.append(points[i])
	for i in range(columns - 1, 0, -1):
		rim.append(points[starts[i]])
	_tarasy_wave_rim(rim)


func _tarasy_wave_triangle(points: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray,
		a: int, b: int, c: int) -> void:
	var p: Array[Vector3] = [points[a], points[b], points[c]]
	var face := (p[1] - p[0]).cross(p[2] - p[0]).normalized()
	# Barycentric corners for the glass roof's pane lattice, pulled 0.018 in: the bars then draw at
	# half strength, close to the glass's own tone.
	var uv: Array[Vector2] = [Vector2(-2.964, -2.018), Vector2(-2.018, -2.964), Vector2(-2.018, -2.018)]
	_tri_smooth(p, [normals[a], normals[b], normals[c]], face if face.y > 0.0 else -face, colors[a],
			uv, -1.0, PackedColorArray([colors[a], colors[b], colors[c]]))


func _tarasy_wave_rim(rim: PackedVector3Array) -> void:
	_mode = M_PAVILION
	var run := 0.0
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var plan := Vector2(b.x - a.x, b.z - a.z)
		var end := run + plan.length()
		var n := Vector3(-plan.y, 0.0, plan.x).normalized()
		var foot_a := Vector3(a.x, map.terrain_height(a.x, a.z) - 0.3, a.z)
		var foot_b := Vector3(b.x, map.terrain_height(b.x, b.z) - 0.3, b.z)
		_quad(foot_a, foot_b, b, a, n, TARASY_RIM, Vector2(run, foot_a.y - _g),
				Vector2(end, foot_b.y - _g), Vector2(end, b.y - _g), Vector2(run, a.y - _g),
				maxf(a.y, b.y) - _g)
		map._solid(&"landmark", [foot_a - Vector3.UP, foot_b - Vector3.UP, foot_b + Vector3.UP * 5.0,
				foot_a - Vector3.UP, foot_b + Vector3.UP * 5.0, foot_a + Vector3.UP * 5.0], _r2)
		run = end
	_mode = M_STONE


# --- the Rotunda ------------------------------------------------------------------------------

## Rebuilt from photos (2026-11-08, spec docs/landmarks/specs/rotunda.md): F's set
## (pkin-surroundings/photos/E3-rotunda: the street front, the crown close up, the overhang, the
## view from Varso, a night front), the Commons views from the Palace and Varso and fresh Mapillary
## (2026-05). A green-teal glass drum in 40 tall bays between slim silver mullions, two thin
## transoms; the glass rises into a ring of points under a thin white zigzag edge, the end of a
## folded-plate roof whose 40 radial folds slope DOWN from the rim into a raised oculus (a funnel:
## from the street nothing shows over the edge); a flat white canopy over the south door, a smaller
## one on the plaza (north-west), and the bank's parody name either side of the south door.
const ROT_GLASS := Color("#5e7f7a")    # #4d6f6b in shade, #6f8f8a lit
const ROT_SILVER := Color("#c3c8cc")
const ROT_WHITE := Color("#eef1f3")   # the mullions, transoms and the oculus kerb (F's photos, 2026-11-11)
const ROT_OCULUS_GLASS := Color("#2c5d8a")  # the oculus: dark blue glass (the drone views)
const ROT_FOLD_LIGHT := Color("#d4d8db")
const ROT_FOLD_DARK := Color("#b0b6bb")
const ROT_TOOTH := Color("#e8ebed")   # the zigzag edge, white-silver
const ROT_BAYS := 40        # bays and folds alike: a point over every mullion (the photos)
const ROT_EAVE := 10.8      # the glass's valleys (mid-bay), over the ground
const ROT_RIDGE := 12.3     # the glass's points, over every mullion
const ROT_EDGE := 0.6       # how far the roof's edge stands out from the glass
const ROT_OCULUS := 5.4     # the oculus's radius (10.8 m across)
const ROT_SOUTH := Vector2(0, 1)
const ROT_PLAZA := Vector2(-0.7071, -0.7071)


func _build_rotunda(site: Dictionary) -> void:
	var poly: PackedVector2Array = site["zone"][0]
	var c := _centre(poly)
	var r := 0.0
	for q in poly:
		r += q.distance_to(c)
	r /= poly.size()
	_g = _ground_under(poly)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The drum: one bay of the 40 centred on the south door, a mullion at every corner.
	var step := TAU / ROT_BAYS
	var a0 := ROT_SOUTH.angle() + 0.5 * step
	var drum := PackedVector2Array()
	for k in ROT_BAYS:
		drum.append(c + Vector2.from_angle(a0 + k * step) * r)
	_prism(drum, g - 0.4, g + 0.3, Color("#55585c"), none, M_STONE)
	_prism(drum, g + 0.3, g + ROT_EAVE, ROT_GLASS, none, M_PAVILION + 0.75)
	# The glass rises into a point over every mullion: two glass triangles per bay over the eave.
	_mode = M_PAVILION + 0.75
	var nn := Vector2(-1, -1)
	for k in ROT_BAYS:
		var p0 := drum[k]
		var p1 := drum[(k + 1) % ROT_BAYS]
		var mid := c + Vector2.from_angle(a0 + (k + 0.5) * step) * r
		var o := Vector2.from_angle(a0 + (k + 0.5) * step)
		var n := Vector3(o.x, 0, o.y)
		_tri(Vector3(p0.x, g + ROT_EAVE, p0.y), Vector3(mid.x, g + ROT_EAVE, mid.y), Vector3(p0.x, g + ROT_RIDGE, p0.y), n, ROT_GLASS, nn, nn, nn, -1.0)
		_tri(Vector3(mid.x, g + ROT_EAVE, mid.y), Vector3(p1.x, g + ROT_EAVE, p1.y), Vector3(p1.x, g + ROT_RIDGE, p1.y), n, ROT_GLASS, nn, nn, nn, -1.0)
	_mode = M_STONE
	for p in drum:
		_rot_fin(c, p, g + 0.3, g + ROT_RIDGE, 0.06, 0.14, ROT_WHITE)
	# Two thin silver transoms round the drum (the street photos: the panes in three rows).
	for y: float in [3.4, 7.1]:
		for k in ROT_BAYS:
			var q0 := c + Vector2.from_angle(a0 + k * step) * (r + 0.06)
			var q1 := c + Vector2.from_angle(a0 + (k + 1) * step) * (r + 0.06)
			var o := Vector2.from_angle(a0 + (k + 0.5) * step)
			_quad(Vector3(q0.x, g + y, q0.y), Vector3(q1.x, g + y, q1.y), Vector3(q1.x, g + y + 0.2, q1.y),
					Vector3(q0.x, g + y + 0.2, q0.y), Vector3(o.x, 0, o.y), ROT_WHITE)
	_rot_crown(c, r, g, a0)
	_rot_plaza(c, r)
	# The entrances: glazed doors under a flat white canopy, a transom over the doors.
	_rot_door(c, r, g, ROT_SOUTH, 3, 8.0, 2.0, 3.8)
	_rot_door(c, r, g, ROT_PLAZA, 2, 5.0, 1.5, 3.6)
	# The bank's name (a parody), white on the glass either side of the south door.
	for s: float in [-1.0, 1.0]:
		var d := ROT_SOUTH.rotated(s * 0.56)
		var at := c + d * (r + 0.1)
		signs.append(["BANK POLSKA", Vector3(at.x, g + 5.2, at.y), Vector3(d.x, 0.0, d.y), 0.4, Color(0.95, 0.97, 1.0)])
	_collide(drum)


## A mullion standing proud of the glass at plan point p: its face and two sides.
func _rot_fin(c: Vector2, p: Vector2, y0: float, y1: float, half: float, depth: float, col: Color) -> void:
	var o := (p - c).normalized()
	var t := Vector2(-o.y, o.x)
	var a := p - t * half
	var b := p + t * half
	var a2 := a + o * depth
	var b2 := b + o * depth
	var n := Vector3(o.x, 0, o.y)
	var tn := Vector3(t.x, 0, t.y)
	_quad(Vector3(a2.x, y0, a2.y), Vector3(b2.x, y0, b2.y), Vector3(b2.x, y1, b2.y), Vector3(a2.x, y1, a2.y), n, col)
	_quad(Vector3(b.x, y0, b.y), Vector3(b2.x, y0, b2.y), Vector3(b2.x, y1, b2.y), Vector3(b.x, y1, b.y), tn, col.darkened(0.08))
	_quad(Vector3(a.x, y0, a.y), Vector3(a2.x, y0, a2.y), Vector3(a2.x, y1, a2.y), Vector3(a.x, y1, a.y), -tn, col.darkened(0.08))


## The folded-plate roof (the photos from Varso and the Palace): 40 folds, a ridge over every
## mullion and a valley over every bay's middle, sloping DOWN from the rim into the oculus (a
## shallow funnel; the folds flatten towards the middle); the thin white zigzag edge round the rim
## (the glass's points under it); the oculus's raised kerb and glazed top in a 4 x 4 grid.
func _rot_crown(c: Vector2, r: float, g: float, a0: float) -> void:
	var edge := r + ROT_EDGE
	var fold := TAU / ROT_BAYS
	var rim_hi := g + ROT_RIDGE + 0.25   # a ridge at the rim, over the glass's point
	var rim_lo := g + ROT_EAVE + 0.25    # a valley at the rim
	var top := g + 11.9    # a ridge at the oculus
	var low := g + 11.5    # a valley at the oculus
	_mode = M_STONE
	for k in ROT_BAYS:
		var ar := a0 + k * fold
		var av := ar + 0.5 * fold
		var ar2 := ar + fold
		var re := c + Vector2.from_angle(ar) * edge
		var ve := c + Vector2.from_angle(av) * edge
		var re2 := c + Vector2.from_angle(ar2) * edge
		var ri := c + Vector2.from_angle(ar) * ROT_OCULUS
		var vi := c + Vector2.from_angle(av) * ROT_OCULUS
		var ri2 := c + Vector2.from_angle(ar2) * ROT_OCULUS
		var p_re := Vector3(re.x, rim_hi, re.y)
		var p_ve := Vector3(ve.x, rim_lo, ve.y)
		var p_re2 := Vector3(re2.x, rim_hi, re2.y)
		var p_ri := Vector3(ri.x, top, ri.y)
		var p_vi := Vector3(vi.x, low, vi.y)
		var p_ri2 := Vector3(ri2.x, top, ri2.y)
		for f: Array in [[p_re, p_ve, p_vi, p_ri, ROT_FOLD_LIGHT], [p_ve, p_re2, p_ri2, p_vi, ROT_FOLD_DARK]]:
			_rot_up_tri(f[0], f[1], f[2], f[4])
			_rot_up_tri(f[0], f[2], f[3], f[4])
		# The zigzag edge: a white band 0.4 m deep following the folds' ends round the rim.
		var o := Vector3(cos(av), 0, sin(av))
		for e: Array in [[p_re, p_ve], [p_ve, p_re2]]:
			var e0: Vector3 = e[0]
			var e1: Vector3 = e[1]
			_quad(e0 + Vector3.DOWN * 0.4, e1 + Vector3.DOWN * 0.4, e1, e0, o, ROT_TOOTH)
			# its underside, back to the glass (seen from below the overhang)
			var b0 := c + (Vector2(e0.x, e0.z) - c).normalized() * r
			var b1 := c + (Vector2(e1.x, e1.z) - c).normalized() * r
			_quad(Vector3(b0.x, e0.y - 0.4, b0.y), Vector3(b1.x, e1.y - 0.4, b1.y), e1 + Vector3.DOWN * 0.4,
					e0 + Vector3.DOWN * 0.4, Vector3.DOWN, Color("#b9bec2"))
	# The oculus: a metal kerb 1.1 m over the folds, a glazed top in a 4 x 4 grid.
	var ring := _circle(c, ROT_OCULUS, 24)
	_prism(ring, low - 0.1, top + 0.7, ROT_WHITE, Color(0, 0, 0, 0), M_STONE)
	# the kerb's flat white rim round the glass (the drone views: a wide white ring)
	_rot_ring(c, ROT_OCULUS - 0.9, ROT_OCULUS, top + 0.7, ROT_WHITE.darkened(0.03))
	var glass_y := top + 0.7
	_mode = M_GLASS_ROOF
	_cap(_circle(c, ROT_OCULUS - 0.9, 24), glass_y - 0.06, ROT_OCULUS_GLASS)  # set 6 cm into the rim
	_mode = M_STONE
	var oi := ROT_OCULUS - 0.9
	for i in range(1, 4):
		var off := -oi + i * oi * 0.5
		var span := sqrt(oi * oi - off * off) - 0.1
		for d: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
			var across := Vector2(-d.y, d.x)
			var m := c + across * off
			_prism(PackedVector2Array([m - d * span - across * 0.12, m + d * span - across * 0.12,
					m + d * span + across * 0.12, m - d * span + across * 0.12]),
					glass_y, glass_y + 0.18 + (0.02 if d.x > 0.5 else 0.0), ROT_SILVER, ROT_SILVER, M_STONE, M_STONE)


## A flat ring at y between radii r0 and r1 round c, facing up (the oculus kerb's rim).
func _rot_ring(c: Vector2, r0: float, r1: float, y: float, col: Color) -> void:
	var n := 24
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		var i0 := c + Vector2.from_angle(a0) * r0
		var i1 := c + Vector2.from_angle(a1) * r0
		var o0 := c + Vector2.from_angle(a0) * r1
		var o1 := c + Vector2.from_angle(a1) * r1
		_quad(Vector3(i0.x, y, i0.y), Vector3(o0.x, y, o0.y), Vector3(o1.x, y, o1.y), Vector3(i1.x, y, i1.y), Vector3.UP, col)


## The plaza round the Rotunda (F's drone photos and the GUGiK ortho, 2026-11-11): light granite
## crossed by a grid of dark stone bands every 4.8 m, square to Widok Towers (the bands run 65
## degrees off east); the bands stop at the drum, the stair down to the underpass and its planters.
## A row of black bollards along the plaza's south edge by Aleje Jerozolimskie (the street photos).
const ROT_PLAZA_POLY := [Vector2(-835.0, 369.0), Vector2(-812.0, 360.0), Vector2(-784.0, 356.0), Vector2(-761.0, 405.0),
		Vector2(-769.0, 411.0), Vector2(-801.0, 411.5), Vector2(-821.0, 401.0), Vector2(-837.0, 383.0)]
const ROT_PLAZA_BAND := Color("#55585b")
const ROT_PLAZA_STEP := 4.8
const ROT_PLAZA_STONE := Color("#c4c4bf")  # the light granite between the bands
const ROT_PLAZA_LIFT := 0.18  # over the pavements round it, so nothing pokes through the floor
const ROT_BOLLARDS := [Vector2(-804.0, 410.6), Vector2(-768.0, 410.2)]


func _rot_plaza(c: Vector2, r: float) -> void:
	var plaza := PackedVector2Array(ROT_PLAZA_POLY)
	var holes: Array[PackedVector2Array] = [_circle(c, r + 0.9, 40)]
	for sk: Dictionary in map._sunk:
		if sk["key"] == "rotunda_stair":
			var grown := Geometry2D.offset_polygon(sk["ring"], 3.4, Geometry2D.JOIN_MITER)
			if not grown.is_empty():
				holes.append(grown[0])
	var u := Vector2.from_angle(deg_to_rad(65.0))
	var v := Vector2(-u.y, u.x)
	_mode = M_STONE
	# F 2026-12-01: the bands lay on the bare ground and broke up where the pavements stand higher;
	# one granite floor over the whole plaza now carries them, so the grid reads whole as in the photos.
	var floor_pieces: Array = [plaza]
	for h: PackedVector2Array in holes:
		var hc := _centre(h)
		var dir := (hc - _centre(plaza)).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		var sd := Vector2(-dir.y, dir.x) * 0.01
		var slit := PackedVector2Array([hc - sd, hc + dir * 200.0 - sd, hc + dir * 200.0 + sd, hc + sd])
		if Geometry2D.is_polygon_clockwise(slit):
			slit.reverse()
		var hp := h.duplicate()
		if Geometry2D.is_polygon_clockwise(hp):
			hp.reverse()
		var next: Array = []
		for fp: PackedVector2Array in floor_pieces:
			for k: PackedVector2Array in Geometry2D.clip_polygons(fp, slit):
				if Geometry2D.is_polygon_clockwise(k):
					continue
				for q: PackedVector2Array in Geometry2D.clip_polygons(k, hp):
					if not Geometry2D.is_polygon_clockwise(q):
						next.append(q)
		floor_pieces = next
	for fp: PackedVector2Array in floor_pieces:
		if fp.size() >= 3:
			_drape_cap(fp, ROT_PLAZA_LIFT, ROT_PLAZA_STONE)
	for dir: Vector2 in [u, v]:
		var across := Vector2(-dir.y, dir.x)
		for k in range(-14, 15):
			var m := c + across * (k * ROT_PLAZA_STEP + 2.4)
			var lines := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([m - dir * 80.0, m + dir * 80.0]), plaza)
			for hole in holes:
				var left: Array[PackedVector2Array] = []
				for ln: PackedVector2Array in lines:
					left.append_array(Geometry2D.clip_polyline_with_polygon(ln, hole))
				lines = left
			var seen := {}
			for ln: PackedVector2Array in lines:
				var key := "%.1f,%.1f" % [(ln[0] + ln[ln.size() - 1]).x, (ln[0] + ln[ln.size() - 1]).y]
				if seen.has(key):
					continue  # the clip can hand back one piece twice
				seen[key] = true
				# The second direction 3 cm over the first: no z-fight where the bands cross.
				_rot_band(ln[0], ln[ln.size() - 1], 0.45, ROT_PLAZA_LIFT + (0.03 if dir == u else 0.05))
	# The bollards: black posts every 1.8 m.
	var a: Vector2 = ROT_BOLLARDS[0]
	var b: Vector2 = ROT_BOLLARDS[1]
	var n := int(a.distance_to(b) / 1.8)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var gy: float = map.terrain_height(p.x, p.y)
		var post := _circle(p, 0.11, 6)
		_prism(post, gy - 0.1, gy + 0.9, Color("#2a2d30"), Color("#3a3e42"), M_STONE, M_STONE)
		_collide(post)


## A dark paving band from a to b, `w` wide, laid `lift` m over the ground in pieces up to 2.5 m.
func _rot_band(a: Vector2, b: Vector2, w: float, lift: float) -> void:
	var length := a.distance_to(b)
	if length < 0.3:
		return
	var d := (b - a) / length
	var side := Vector2(-d.y, d.x) * (w * 0.5)
	var n := maxi(1, ceili(length / 2.5))
	for k in n:
		var p0 := a + d * (length * k / n)
		var p1 := a + d * (length * (k + 1) / n)
		var h0: float = map.terrain_height(p0.x, p0.y) + lift
		var h1: float = map.terrain_height(p1.x, p1.y) + lift
		_quad(Vector3((p0 - side).x, h0, (p0 - side).y), Vector3((p1 - side).x, h1, (p1 - side).y),
				Vector3((p1 + side).x, h1, (p1 + side).y), Vector3((p0 + side).x, h0, (p0 + side).y), Vector3.UP, ROT_PLAZA_BAND)


## A roof triangle with its normal pointing up (a fold's facet).
func _rot_up_tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.y < 0.0:
		n = -n
	_tri(a, b, c, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## An entrance facing `d`: `bays` dark glass doors (centred on d) to 3.2 m, a silver transom
## over them, and a flat canopy `wide` by `deep` at `at` m.
func _rot_door(c: Vector2, r: float, g: float, d: Vector2, bays: int, wide: float, deep: float, at: float) -> void:
	var step := TAU / ROT_BAYS
	var mid := d.angle()
	var first := mid - 0.5 * bays * step
	_mode = M_STONE
	for k in bays:
		var p0 := c + Vector2.from_angle(first + k * step) * (r + 0.1)
		var p1 := c + Vector2.from_angle(first + (k + 1) * step) * (r + 0.1)
		var o := Vector2.from_angle(first + (k + 0.5) * step)
		var n := Vector3(o.x, 0, o.y)
		_quad(Vector3(p0.x, g + 0.3, p0.y), Vector3(p1.x, g + 0.3, p1.y), Vector3(p1.x, g + 3.2, p1.y), Vector3(p0.x, g + 3.2, p0.y),
				n, Color("#2e3a39"))
		var q0 := c + Vector2.from_angle(first + k * step) * (r + 0.22)
		var q1 := c + Vector2.from_angle(first + (k + 1) * step) * (r + 0.22)
		_quad(Vector3(q0.x, g + 3.2, q0.y), Vector3(q1.x, g + 3.2, q1.y), Vector3(q1.x, g + 3.5, q1.y), Vector3(q0.x, g + 3.5, q0.y),
				n, ROT_SILVER)
	var t := Vector2(-d.y, d.x)
	var near := c + d * (r - 0.4)
	var far := c + d * (r + deep)
	_prism(PackedVector2Array([near - t * wide * 0.5, near + t * wide * 0.5, far + t * wide * 0.5, far - t * wide * 0.5]),
			g + at, g + at + 0.3, Color("#eef0f1"), Color("#e2e5e7"), M_STONE, M_STONE)
const RONDO_TRACK := 4.0                      # half the tram cross's width (ballast 3 m and a kerb strip)
const RONDO_PAVING := Color("#c8c4ba")
const RONDO_BAND := Color("#a39f96")
const RONDO_KERB := Color("#b4b0a8")
const RONDO_SHRUB := Color("#4a6a3a")
const RONDO_HEDGE := Color("#3b5a40")
const RONDO_RED := Color("#b23a2e")
const RONDO_YELLOW := Color("#d6b23a")
const METRO_RED := Color("#c8171f")
## The stairwells (centrum.json `steps` with their walled outlines, `lines` k wall): centre x, z, the
## way up (to the open mouth), length and width of the walled well.
const RONDO_WELLS := [
	[-780.2, 473.9, 0.821, -0.570, 8.8, 4.6], [-850.1, 514.7, 0.357, 0.934, 9.3, 5.6],
	[-794.8, 418.0, 0.999, -0.046, 8.7, 6.0], [-789.5, 490.9, 0.038, 0.999, 8.6, 5.6],
	[-815.5, 412.9, -0.618, -0.786, 9.1, 6.3], [-862.0, 415.4, -0.011, -1.000, 9.6, 4.3],
	[-793.6, 438.3, 0.991, -0.130, 8.7, 5.9], [-876.5, 484.6, -1.000, 0.012, 9.1, 3.9],
	[-810.9, 499.4, 0.110, 0.994, 8.6, 4.0], [-884.4, 405.2, -0.204, -0.979, 8.7, 5.4],
	[-881.5, 429.3, -0.083, 0.997, 9.6, 5.8], [-864.4, 503.9, -0.996, -0.091, 8.9, 5.7],
]


## The zone's two 0.2 m squares: the north-west and south-east corners of everything the site
## builds (the mural's far end, the south-east stairs), so its box covers it all.
const RONDO_BOX := [Vector2(-937.0, 370.0), Vector2(-770.0, 575.0)]
func _find_rondo() -> void:
	var zone: Array = []
	for a: Vector2 in RONDO_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("rondo", zone)
	tree_free.append([RONDO_C, 27.5])
	# The square by the Empik pavilion has its own young trees (_build_square): the laser scan's
	# old crowns over the car park go.
	tree_free.append([Vector2(-866.0, 528.0), 24.0])


func _build_rondo(_site: Dictionary) -> void:
	_no_roof = true
	_rondo_island()
	_rondo_arms()
	var carriage := _rondo_carriage()
	for i in RONDO_WELLS.size():
		_rondo_well(i, carriage)
	_build_square()
	_no_roof = false


## The island's edge at angle `ang` in a quarter: 25.2 m at the tracks,
## 26.8 m on the diagonals (just over the mapped lawns' outline, 24.8-26.6 m).
func _rondo_r(ang: float) -> float:
	var s := sin(2.0 * ang)
	return 25.2 + 1.6 * s * s


## A point of quarter (sv, su) in the island's frame (v east, u south) at (v, u) >= 0.
func _rondo_p(q: Vector2, v: float, u: float) -> Vector2:
	return RONDO_C + RONDO_V * (v * q.x) + RONDO_U * (u * q.y)


## A polygon of quarter `q` from local (v, u) points, counter-clockwise in the plan.
func _rondo_poly(q: Vector2, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(_rondo_p(q, p.x, p.y))
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


## The quarter between the tracks out to the edge, as local points (v, u).
func _rondo_quarter_local(r_scale := 1.0, inset := 0.0) -> Array:
	var pts: Array = [Vector2(RONDO_TRACK + inset, RONDO_TRACK + inset)]
	for k in 13:
		var ang := PI * 0.5 * float(k) / 12.0
		var r := _rondo_r(ang) * r_scale - inset
		var p := Vector2(cos(ang), sin(ang)) * r
		pts.append(Vector2(maxf(p.x, RONDO_TRACK + inset), maxf(p.y, RONDO_TRACK + inset)))
	return pts


func _rondo_island() -> void:
	_id = 0
	_g = map.terrain_height(RONDO_C.x, RONDO_C.y)
	var g := _g
	_mode = M_STONE
	var quarters := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	for qi in 4:
		var q: Vector2 = quarters[qi]
		# Light granite paving over the mapped lawn, then three wide mid-grey concentric bands
		# (F's aerial, Fable's critique 2026-11-26), clipped to the quarter.
		var quarter := _rondo_poly(q, _rondo_quarter_local())
		_cap(quarter, g + 0.18, RONDO_PAVING)
		for band: Vector2 in [Vector2(6.0, 8.4), Vector2(12.6, 14.2), Vector2(21.2, 23.4)]:
			var ring_out := PackedVector2Array()
			var ring_in := PackedVector2Array()
			for k in 13:
				var ang := PI * 0.5 * float(k) / 12.0
				ring_out.append(_rondo_p(q, cos(ang) * band.y, sin(ang) * band.y))
				ring_in.append(_rondo_p(q, cos(ang) * band.x, sin(ang) * band.x))
			ring_in.reverse()
			var strip := ring_out + ring_in
			if Geometry2D.is_polygon_clockwise(strip):
				strip.reverse()
			for piece in Geometry2D.intersect_polygons(strip, quarter):
				if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
					_cap(piece, g + 0.21, RONDO_BAND)
		# The long bent bed: dark planting in a low granite kerb, bulging out on the diagonal (a
		# chevron with rounded ends), with a red and a yellow ribbon of flowers along it.
		var bed := _rondo_poly(q, _rondo_bent(17.3, 5.2, 1.4, 0.30, 1.27))
		_prism(bed, g, g + 0.32, RONDO_KERB.darkened(0.08), RONDO_KERB, M_STONE, M_STONE)
		for p in Geometry2D.offset_polygon(bed, -0.35, Geometry2D.JOIN_ROUND):
			if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
				_prism(p, g + 0.32, g + 0.5, RONDO_SHRUB.darkened(0.2), RONDO_SHRUB, M_STONE, M_STONE)
		var red := _rondo_poly(q, _rondo_bent(18.4, 1.4, 1.4, 0.36, 1.21))
		_prism(red, g + 0.5, g + 0.56, RONDO_RED.darkened(0.2), RONDO_RED, M_STONE, M_STONE)
		var yellow := _rondo_poly(q, _rondo_bent(16.1, 1.2, 1.4, 0.40, 1.17))
		_prism(yellow, g + 0.5, g + 0.56, RONDO_YELLOW.darkened(0.2), RONDO_YELLOW, M_STONE, M_STONE)
		# The short inner bed: clipped dark shrubs in the same kerb.
		var small := _rondo_poly(q, _rondo_bent(10.4, 3.4, 0.9, 0.46, 1.11))
		_prism(small, g, g + 0.32, RONDO_KERB.darkened(0.08), RONDO_KERB, M_STONE, M_STONE)
		for p in Geometry2D.offset_polygon(small, -0.3, Geometry2D.JOIN_ROUND):
			if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
				_prism(p, g + 0.32, g + 0.78, RONDO_HEDGE.darkened(0.15), RONDO_HEDGE, M_STONE, M_STONE)


## A bent bed over a quarter as local (v, u) points: its middle line at radius `rc` plus `bulge` on
## the diagonal (sin 2a), from angle a0 to a1, `wide` m across, the ends rounded (the width eases
## to nothing over the last eighth).
func _rondo_bent(rc: float, wide: float, bulge: float, a0: float, a1: float) -> Array:
	var outer: Array = []
	var inner: Array = []
	var n := 18
	for k in n + 1:
		var t := float(k) / float(n)
		var a := lerpf(a0, a1, t)
		var r := rc + bulge * sin(2.0 * a)
		var e := clampf(minf(t, 1.0 - t) / 0.125, 0.0, 1.0)
		var hw := wide * 0.5 * sqrt(1.0 - (1.0 - e) * (1.0 - e))
		outer.append(Vector2(cos(a), sin(a)) * (r + hw))
		inner.append(Vector2(cos(a), sin(a)) * (r - hw))
	inner.reverse()
	var out: Array = []
	for p: Vector2 in outer + inner:
		if out.is_empty() or (out[out.size() - 1] as Vector2).distance_to(p) > 0.05:
			out.append(p)
	return out


## The rondo's arm islands (the mapped lawns between the carriageways and the tracks on the four
## arms, by their middles): real ones are dark planted beds in a granite kerb with a serpentine
## ribbon of flowers (F's satellite views, 2026-11-25; not plain lawn), yellow or red by arm.
const RONDO_ARM_BEDS := [
	[Vector2(-845.9, 407.8), 0], [Vector2(-907.2, 476.2), 1], [Vector2(-787.3, 454.6), 1], [Vector2(-822.8, 521.6), 0],
]
## Within this many metres of the rondo's middle, a mapped lawn wedge a stairwell stands in is
## paved over (the real wells stand in granite paving; F's street views).
const RONDO_PAVED_REACH := 80.0
func _rondo_arms() -> void:
	_mode = M_STONE
	var wells: Array[PackedVector2Array] = []
	for w: Array in RONDO_WELLS:
		var c := Vector2(float(w[0]), float(w[1]))
		var up := Vector2(float(w[2]), float(w[3]))
		var side := Vector2(-up.y, up.x)
		var hl := float(w[4]) * 0.5 + 0.4
		var hw := float(w[5]) * 0.5 + 0.4
		var ring := PackedVector2Array([c - up * hl - side * hw, c + up * hl - side * hw, c + up * hl + side * hw, c - up * hl + side * hw])
		if Geometry2D.is_polygon_clockwise(ring):
			ring.reverse()
		wells.append(ring)
	for ar in data.get("areas", []):
		var k: String = ar.get("k", "")
		if k != "park" and k != "grass":
			continue
		var q := _pts(ar["p"])
		if q.size() < 3:
			continue
		var mid := _centre(q)
		if mid.distance_to(RONDO_C) > RONDO_PAVED_REACH or mid.distance_to(RONDO_C) < 28.0:
			continue
		if Geometry2D.is_polygon_clockwise(q):
			q.reverse()
		var bed := -1
		for b: Array in RONDO_ARM_BEDS:
			if (b[0] as Vector2).distance_to(mid) < 3.0:
				bed = int(b[1])
		if bed >= 0:
			_rondo_arm_bed(q, bed)
			continue
		var holes: Array = []
		for wr in wells:
			if not Geometry2D.intersect_polygons(wr, q).is_empty():
				holes.append(wr)
		if holes.is_empty():
			continue
		var pieces: Array = [q]
		for h: PackedVector2Array in holes:
			var next: Array = []
			for pc: PackedVector2Array in pieces:
				next.append_array(Geometry2D.clip_polygons(pc, h))
			pieces = next
		for pc: PackedVector2Array in pieces:
			if pc.size() >= 3 and not Geometry2D.is_polygon_clockwise(pc):
				_drape_cap(pc, 0.12, RONDO_PAVING)


## One arm bed over the mapped island `q`: a granite kerb 0.3 m high, dark planting 0.4 m in, and a
## serpentine ribbon of flowers (1.3 m wide, yellow or red) winding along the island's long axis.
func _rondo_arm_bed(q: PackedVector2Array, tint: int) -> void:
	_drape_prism(q, 0.3, RONDO_KERB.darkened(0.08), RONDO_KERB)
	var inner := Geometry2D.offset_polygon(q, -0.45, Geometry2D.JOIN_MITER)
	# The long axis: the island's longest edge.
	var along := Vector2.RIGHT
	var best := 0.0
	for i in q.size():
		var e := q[(i + 1) % q.size()] - q[i]
		if e.length() > best:
			best = e.length()
			along = e.normalized()
	var across := Vector2(-along.y, along.x)
	var mid := _centre(q)
	var lo := INF
	var hi := -INF
	var wlo := INF
	var whi := -INF
	for p in q:
		lo = minf(lo, (p - mid).dot(along))
		hi = maxf(hi, (p - mid).dot(along))
		wlo = minf(wlo, (p - mid).dot(across))
		whi = maxf(whi, (p - mid).dot(across))
	var amp := clampf((whi - wlo) * 0.22, 0.6, 3.0)
	var off := (whi + wlo) * 0.5
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var n := maxi(8, int((hi - lo) / 1.5))
	for k in n + 1:
		var s := lerpf(lo, hi, float(k) / float(n))
		var c := mid + along * s + across * (off + amp * sin(s / 4.5))
		left.append(c + across * 0.65)
		right.append(c - across * 0.65)
	right.reverse()
	var ribbon := left + right
	if Geometry2D.is_polygon_clockwise(ribbon):
		ribbon.reverse()
	for p in inner:
		if p.size() < 3 or Geometry2D.is_polygon_clockwise(p):
			continue
		_drape_prism(p, 0.48, RONDO_SHRUB.darkened(0.1), RONDO_SHRUB)
		for piece in Geometry2D.intersect_polygons(ribbon, p):
			if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
				_drape_cap(piece, 0.53, RONDO_YELLOW if tint == 0 else RONDO_RED)


## A low draped slab: walls round `poly` from 0.3 m under the terrain to `lift` over it, the top
## draped (`_drape_cap`). A kerb, a bed, a paved island on sloping ground.
func _drape_prism(poly: PackedVector2Array, lift: float, wall: Color, top: Color) -> void:
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	_drape_walls(poly, lift, wall)
	_drape_cap(poly, lift, top)


## The walls round `poly` from 0.3 m under the terrain to `lift` over it.
func _drape_walls(poly: PackedVector2Array, lift: float, wall: Color) -> void:
	if Geometry2D.is_polygon_clockwise(poly):
		poly = poly.duplicate()
		poly.reverse()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		_quad(_dv(a, -0.3), _dv(b, -0.3), _dv(b, lift), _dv(a, lift), Vector3(o.x, 0.0, o.y), wall)


# --- The square by the Empik pavilion ("Zielona metamorfoza", F 2026-11-25) --------------------

## The city's plan for the car park between the Cepelia pavilion (the game's EMPIRYK) and Hotel
## Metropol (the game's METROPOLKA), from its "Tak będzie" renders (F's pictures, 2026-11-25; the
## city page itself was not reachable from the cloud): one square of light grey slabs; the big
## rounded lawn island with trees at the pavilion's north end (the mapped lawn there); two rows of
## rectangular tree beds between the pavilion and the slab block; café tables by the block's shops;
## an advertising column; the two underpass stairs kept open. Built with the rondo's site (its
## box covers it). Local frame: along Marszałkowska (south), across it (east), from the Metropol
## front's north end.
const SQ_O := Vector2(-886.0, 511.0)
const SQ_PAVE := Color("#c8c4ba")
const SQ_LAWN := Color("#5c8a44")
const SQ_EDGE := Color("#b4b0a8")
const SQ_LEAF := [Color("#6f8a3a"), Color("#7d8f45"), Color("#5f7a3a")]
## The paving's lift over the ground. The mapped service lane (OSM road 794, 4.5 m) still runs
## under the square up the Metropol front, and its asphalt stood through a 0.18 m cap in jagged
## dark patches (F, 2026-12-01, the day 1 / day 20 reel: "black islands"); 0.26 m keeps it under
## and stays below the beds' 0.46 m kerbs.
const SQ_LIFT := 0.26
const SQ_SEAT := Color("#c08a52")
## The square's outline (world x, z): the Metropol front, the ring road's pavement edge, the
## pavilion's north end and west side.
const SQ_RING := [
	Vector2(-892.5, 507.5), Vector2(-860.5, 503.5), Vector2(-851.5, 509.0), Vector2(-843.5, 519.0),
	Vector2(-838.5, 528.0), Vector2(-836.0, 538.5), Vector2(-857.5, 540.5), Vector2(-861.5, 553.0),
	Vector2(-878.0, 553.0),
]
## The tree beds in the local frame: [along from, along to, across from, across to, trees].
const SQ_BEDS := [
	[17.0, 26.0, 6.5, 9.5, 2], [29.0, 38.0, 6.5, 9.5, 2],
	[5.0, 13.0, 12.0, 15.0, 2], [16.0, 24.0, 12.5, 15.5, 2], [27.0, 34.0, 13.0, 16.0, 1],
]
func _build_square() -> void:
	var square_ring := PackedVector2Array(SQ_RING)
	if Geometry2D.is_polygon_clockwise(square_ring):
		square_ring.reverse()
	var ring := square_ring.duplicate()
	# The passage up the Metropol front to the pavilion's south end (the mapped `construction`
	# outline there is self-touching and does not merge cleanly, so a clean strip in the passage's
	# frame: from the front, 0.3 m off, across to the pavilion; the plinth cut below trims it).
	var strip := PackedVector2Array()
	for uv: Vector2 in [Vector2(-3.0, 0.3), Vector2(40.0, 0.3), Vector2(40.0, 21.0), Vector2(-3.0, 21.0)]:
		strip.append(PS_O + PS_U * uv.x + PS_V * uv.y)
	if Geometry2D.is_polygon_clockwise(strip):
		strip.reverse()
	var outer: Array = []
	for m: PackedVector2Array in Geometry2D.merge_polygons(ring, strip):
		if not Geometry2D.is_polygon_clockwise(m):
			outer.append(m)
	if not outer.is_empty():
		ring = _largest(outer)
	# F 2026-12-01 ("no seam where the tiles end; redo the whole space up to the road"): the square,
	# the pavement round the pavilion and the pavement along Marszałkowska are one paved floor, out
	# to the carriageway's edge. SQ_AREA less every carriageway and every building but the pavilion;
	# the piece that holds the square is kept.
	var whole := _sq_whole_area(ring)
	if whole.size() >= 3:
		ring = whole
	square_ring = ring
	# Less the pavilion's plinth, which splits it: the square and the passage up the Metropol
	# front, and the strip south of the pavilion (every piece is kept).
	var rings: Array = [ring]
	var cep := _landmark(CEP_OSM)
	if cep.size() >= 3:
		var plinth := _largest(Geometry2D.offset_polygon(cep, -CEP_RECESS, Geometry2D.JOIN_MITER))  # paved under the overhang to the glass (F 2026-12-01: one floor, no plinth step)
		rings.clear()
		for p: PackedVector2Array in Geometry2D.clip_polygons(ring, plinth):
			if not Geometry2D.is_polygon_clockwise(p) and absf(_area(p)) > 12.0:
				rings.append(p)
	_mode = M_STONE
	_o = SQ_O
	_a = RONDO_U
	_b = RONDO_V
	# Holes: the two stairwells and the big lawn island (built on its own below).
	var holes: Array = []
	for i in RONDO_WELLS.size():
		var w: Array = RONDO_WELLS[i]
		var c := Vector2(float(w[0]), float(w[1]))
		if not Geometry2D.is_point_in_polygon(c, ring):
			continue
		var up := Vector2(float(w[2]), float(w[3]))
		var sd := Vector2(-up.y, up.x)
		var hl := float(w[4]) * 0.5 + 0.4
		var hw := float(w[5]) * 0.5 + 0.4
		holes.append(PackedVector2Array([c - up * hl - sd * hw, c - up * hl + sd * hw, c + up * hl + sd * hw, c + up * hl - sd * hw]))
	var island := PackedVector2Array()
	for ar in data.get("areas", []):
		if str(ar.get("k", "")) != "grass":
			continue
		var q := _pts(ar["p"])
		if q.size() >= 3 and _centre(q).distance_to(Vector2(-856.8, 530.6)) < 3.0:
			island = q
	var pieces: Array = rings
	# A hole wholly inside the floor comes back as a separate inner ring that the cap would ignore:
	# a hairline slit from each stairwell out through the floor's edge keeps it an open notch.
	for h in holes:
		var hc := _centre(h)
		var dir := (hc - _centre(ring)).normalized()
		var sd := Vector2(-dir.y, dir.x) * 0.01
		var slit := PackedVector2Array([hc - sd, hc + dir * 200.0 - sd, hc + dir * 200.0 + sd, hc + sd])
		if Geometry2D.is_polygon_clockwise(slit):
			slit.reverse()
		var cut: Array = []
		for p: PackedVector2Array in pieces:
			for k: PackedVector2Array in Geometry2D.clip_polygons(p, slit):
				if not Geometry2D.is_polygon_clockwise(k):
					cut.append(k)
		pieces = cut
	for h in holes + ([island] if island.size() >= 3 else []):
		var hp: PackedVector2Array = h
		if Geometry2D.is_polygon_clockwise(hp):
			hp.reverse()
		var next: Array = []
		for p: PackedVector2Array in pieces:
			next.append_array(Geometry2D.clip_polygons(p, hp))
		pieces = next
	for p: PackedVector2Array in pieces:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			_drape_cap(p, SQ_LIFT, SQ_PAVE)  # over the old service lane's asphalt
	# F 2026-12-01: the plain paving was right; the slab grid stays off (_sq_paving_detail kept for later).
	_sq_edges(square_ring)
	# The big lawn island: a raised granite edge, the lawn, five trees and six shrub clumps.
	if island.size() >= 3:
		var isl := Geometry2D.offset_polygon(island, 1.0, Geometry2D.JOIN_ROUND)
		for p in isl:
			if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
				_drape_prism(p, SQ_LIFT + 0.2, SQ_EDGE.darkened(0.08), SQ_EDGE)
				for l in Geometry2D.offset_polygon(p, -0.4, Geometry2D.JOIN_ROUND):
					if l.size() >= 3 and not Geometry2D.is_polygon_clockwise(l):
						_drape_cap(l, SQ_LIFT + 0.24, SQ_LAWN)
		var ic := _centre(island)
		for k in 5:
			var t := Vector2.from_angle(float(k) * TAU / 5.0 + 0.4) * (3.4 if k % 2 == 0 else 5.0)
			_sq_tree(ic + t, k)
		for k in 6:
			var s := ic + Vector2.from_angle(float(k) * TAU / 6.0 + 0.25) * (2.2 + 0.35 * float(k % 2))
			var sg: float = map.terrain_height(s.x, s.y) + SQ_LIFT + 0.24
			var leaf: Color = RONDO_SHRUB if k % 2 == 0 else SQ_LEAF[k % SQ_LEAF.size()]
			_frustum(_circle(s, 0.75, 6), sg, _circle(s, 0.42, 6), sg + 0.65, leaf.darkened(0.08), leaf)
	# The rows of tree beds between the pavilion and the block.
	for b: Array in SQ_BEDS:
		# The plan's beds are soft-cornered islands, not boxes: the corners rounded 1.2 m.
		var bed := _sq_round(_urect(float(b[0]), float(b[1]), float(b[2]), float(b[3])), 1.2)
		_drape_prism(bed, SQ_LIFT + 0.2, SQ_EDGE.darkened(0.08), SQ_EDGE)
		_drape_cap(_sq_round(_urect(float(b[0]) + 0.3, float(b[1]) - 0.3, float(b[2]) + 0.3, float(b[3]) - 0.3), 0.9), SQ_LIFT + 0.24, SQ_LAWN)
		# Three low clumps make each bed planted rather than a flat green inset.
		for k in 3:
			var su := lerpf(float(b[0]) + 1.1, float(b[1]) - 1.1, float(k) / 2.0)
			var sv := (float(b[2]) + float(b[3])) * 0.5 + (-0.45 if k % 2 == 0 else 0.45)
			var s := _w(su, sv)
			var sg: float = map.terrain_height(s.x, s.y) + SQ_LIFT + 0.24
			var leaf: Color = RONDO_SHRUB if k != 1 else SQ_LEAF[(k + int(b[0])) % SQ_LEAF.size()]
			_frustum(_circle(s, 0.58, 6), sg, _circle(s, 0.34, 6), sg + 0.58, leaf.darkened(0.08), leaf)
		var n := int(b[4])
		for k in n:
			var u := lerpf(float(b[0]), float(b[1]), (float(k) + 0.5) / float(n))
			_sq_tree(_w(u, (float(b[2]) + float(b[3])) * 0.5), k + int(b[0]))
	# The café terrace by the block's shops: three compact furnished cream umbrellas.
	var cafe: Array[Vector2] = []
	for k in 3:
		cafe.append(_w(5.0 + 4.0 * float(k), 3.0))
	for p in cafe:
		_sq_cafe_set(p, map.terrain_height(p.x, p.y) + SQ_LIFT)
	# The advertising column by the corner (a 1.2 m drum, 2.8 m, a dark cap).
	var col := Vector2(-841.0, 531.0)
	var cg: float = map.terrain_height(col.x, col.y)
	_prism(_circle(col, 0.6, 10), cg, cg + 2.6, Color("#e9e2cf"), Color(0, 0, 0, 0), M_STONE)
	_prism(_circle(col, 0.7, 10), cg + 2.6, cg + 2.85, Color("#3a4a3f"), Color("#3a4a3f"), M_STONE, M_STONE)
	# The plan's timber seats: five low ovals strewn between the lawn island and the bed rows.
	_o = SQ_O
	_a = RONDO_U
	_b = RONDO_V
	for k in 5:
		var c := _w(6.0 + 2.3 * float(k), 10.4 + (0.7 if k % 2 == 0 else -0.5))
		var sg: float = map.terrain_height(c.x, c.y) + SQ_LIFT
		var ov := PackedVector2Array()
		var ang := 0.5 * float(k)
		for j in 10:
			var q := Vector2(cos(TAU * j / 10.0) * 1.0, sin(TAU * j / 10.0) * 0.55).rotated(ang)
			ov.append(c + q)
		_prism(ov, sg, sg + 0.42, SQ_SEAT.darkened(0.15), SQ_SEAT, M_STONE, M_STONE)
	# Conventional benches and bins make the planted rows useful without displacing the timber seats.
	var bench_a := _w(21.5, 5.6)
	var bench_b := _w(29.5, 11.6)
	var bin_a := _w(17.5, 5.2)
	var bin_b := _w(35.0, 11.2)
	_sq_bench(bench_a, RONDO_U)
	_sq_bench(bench_b, RONDO_U)
	_sq_bin(bin_a)
	_sq_bin(bin_b)
	_build_passage()


## The passage between the Empik pavilion and Hotel Metropol (F, 2026-11-26: "model this street
## between the Empik and the building"): the old service lane, now in the square's paving (the
## construction outline the square covers runs up it), with a row of three planted beds down its
## middle, two trees each, a timber seat on each bed's west kerb, and three lamps on the pavilion
## side. Local frame: from the Metropol front's south-east corner, along the front (u, south) and
## across to the pavilion (v, about 20 m).
const PS_O := Vector2(-877.1, 552.7)
const PS_U := Vector2(0.354, 0.935)
const PS_V := Vector2(0.935, -0.354)
const PS_WOOD := Color("#8a6a48")
func _build_passage() -> void:
	_o = PS_O
	_a = PS_U
	_b = PS_V
	_mode = M_STONE
	for k in 3:
		var u0 := 5.0 + 9.5 * float(k)
		var u1 := u0 + 6.5
		var bed := _sq_round(_urect(u0, u1, 7.5, 10.5), 1.0)
		_drape_prism(bed, SQ_LIFT + 0.2, SQ_EDGE.darkened(0.08), SQ_EDGE)
		_drape_cap(_sq_round(_urect(u0 + 0.3, u1 - 0.3, 7.8, 10.2), 0.7), SQ_LIFT + 0.24, SQ_LAWN)
		for t in 2:
			_sq_tree(_w(lerpf(u0, u1, 0.27 + 0.46 * float(t)), 9.0), 31 + 2 * k + t)
		for s in 3:
			var shrub := _w(lerpf(u0 + 0.8, u1 - 0.8, float(s) / 2.0), 9.0 + (-0.45 if s % 2 == 0 else 0.45))
			var sh: float = map.terrain_height(shrub.x, shrub.y) + SQ_LIFT + 0.24
			var leaf: Color = RONDO_SHRUB if s != 1 else SQ_LEAF[(k + s) % SQ_LEAF.size()]
			_frustum(_circle(shrub, 0.55, 6), sh, _circle(shrub, 0.32, 6), sh + 0.55, leaf.darkened(0.08), leaf)
		# A timber seat on the bed's kerb (Metropol side), 0.48 m.
		var sc := _w((u0 + u1) * 0.5, 7.25)
		var sg: float = map.terrain_height(sc.x, sc.y)
		_lbox((u0 + u1) * 0.5, 7.25, 2.4, 0.3, sg + 0.1, sg + 0.48, PS_WOOD.darkened(0.15), M_STONE, PS_WOOD)
	# Three lamps on the pavilion side: a 5 m grey mast, a flat head over the passage.
	for k in 3:
		var u := 7.0 + 12.0 * float(k)
		var p := _w(u, 15.5)
		var g: float = map.terrain_height(p.x, p.y)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 5.0, p.y), 0.07, Color("#7c8186"), false)
		_mode = M_LAMP
		_lbox(u, 14.9, 0.22, 0.7, g + 4.9, g + 5.08, Color("#5b5f66"), M_LAMP, Color("#5b5f66"))
		_mode = M_STONE


## Adds clipped 1.5 m granite joints and three quiet slab courses; F 2026-12-01, the plaza should not look like a sticker.
## The pattern follows the square and passage pieces instead of becoming one more broad overlay.
func _sq_paving_detail(pieces: Array) -> void:
	var warm := Color("#bbb6ac")
	var joint := Color("#aaa69e")
	for piece: PackedVector2Array in pieces:
		if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
			continue
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for p: Vector2 in piece:
			var q := _local(p)
			lo = lo.min(q)
			hi = hi.max(q)
		# Three single-slab courses run across the plan like the render's restrained tonal bands.
		for centre: float in [12.0, 27.0, 39.0]:
			var band := _urect(centre - 0.75, centre + 0.75, lo.y - 0.2, hi.y + 0.2)
			for clipped: PackedVector2Array in Geometry2D.intersect_polygons(band, piece):
				if clipped.size() >= 3 and absf(_area(clipped)) > 0.08:
					if Geometry2D.is_polygon_clockwise(clipped):
						clipped.reverse()
					_drape_cap(clipped, SQ_LIFT + 0.008, warm)
		var u := ceilf(lo.x / 1.5) * 1.5
		while u < hi.x:
			var line := _urect(u - 0.025, u + 0.025, lo.y - 0.2, hi.y + 0.2)
			for clipped: PackedVector2Array in Geometry2D.intersect_polygons(line, piece):
				if clipped.size() >= 3 and absf(_area(clipped)) > 0.025:
					if Geometry2D.is_polygon_clockwise(clipped):
						clipped.reverse()
					_drape_cap(clipped, SQ_LIFT + 0.018, joint)
			u += 1.5
		var v := ceilf(lo.y / 1.5) * 1.5
		while v < hi.y:
			var line := _urect(lo.x - 0.2, hi.x + 0.2, v - 0.025, v + 0.025)
			for clipped: PackedVector2Array in Geometry2D.intersect_polygons(line, piece):
				if clipped.size() >= 3 and absf(_area(clipped)) > 0.025:
					if Geometry2D.is_polygon_clockwise(clipped):
						clipped.reverse()
					_drape_cap(clipped, SQ_LIFT + 0.021, joint)
			v += 1.5


## Builds the road-side raised kerb and flush pavement border; F 2026-12-01, the plaza should not look like a sticker.
## The kerb stays under drive_through.gd's LOW over the ground, so a car takes it. No bollards along it: the game
## never had them (the sectors drew no road here until 2027-01-01), and posts a car drives through are worse than none.
## Only the north/east road edge stands proud of its neighbours.
func _sq_edges(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var inward := -_out(ring, a, b)
		var road_side := _sq_by_road(a, b)
		var width := 0.25 if road_side else 0.4
		var strip := PackedVector2Array([a, b, b + inward * width, a + inward * width])
		if Geometry2D.is_polygon_clockwise(strip):
			strip.reverse()
		for clipped: PackedVector2Array in Geometry2D.intersect_polygons(strip, ring):
			if clipped.size() < 3 or absf(_area(clipped)) < 0.04:
				continue
			if Geometry2D.is_polygon_clockwise(clipped):
				clipped.reverse()
			if road_side:
				_drape_prism(clipped, SQ_LIFT + 0.07 + 0.03 * float(i % 2), SQ_EDGE.darkened(0.08), SQ_EDGE.lightened(0.1))
			else:
				_drape_prism(clipped, SQ_LIFT + 0.02 + 0.03 * float(i % 2), SQ_EDGE.darkened(0.12), SQ_EDGE.darkened(0.06))  # 2 cm over the paving cap: coplanar tops flickered


## The whole paved floor's outline (world x, z): from the Metropol front east past the pavilion to
## Marszałkowska and from the rondo's carriageway south to the street behind the pavilion. The
## carriageways and the buildings cut it.
const SQ_AREA := [
	Vector2(-892.5, 507.5), Vector2(-860.5, 503.5), Vector2(-851.5, 509.0), Vector2(-843.5, 519.0),
	Vector2(-838.5, 528.0), Vector2(-834.0, 536.5), Vector2(-829.0, 546.5), Vector2(-824.0, 556.5),
	Vector2(-818.5, 566.5), Vector2(-812.0, 584.0), Vector2(-806.0, 598.0), Vector2(-877.0, 600.0),
	Vector2(-893.0, 560.0),
]
func _sq_whole_area(seed_ring: PackedVector2Array) -> PackedVector2Array:
	var area := PackedVector2Array(SQ_AREA)
	if Geometry2D.is_polygon_clockwise(area):
		area.reverse()
	var pieces: Array = []
	for m: PackedVector2Array in Geometry2D.merge_polygons(area, seed_ring):
		if not Geometry2D.is_polygon_clockwise(m):
			pieces.append(m)
	var box := _box_of(pieces).grow(2.0)
	_sq_road.clear()
	for c in _mapped("carriage"):
		var q := _pts(c["p"])
		if q.size() >= 3 and box.intersects(_box_of([q])):
			_sq_road.append(q)
	# The roads themselves (the rondo draws its carriageway from them, not from `carriage`): each
	# drivable way's band, half its width either side.
	for rd in _mapped("roads"):
		if str(rd.get("k", "")) in ["foot", "footway", "path", "steps", "pedestrian", "cycleway", "service"]:
			continue
		var rp := _pts(rd["p"])
		if rp.size() < 2 or not box.intersects(_box_of([rp]).grow(float(rd.get("w", 6.0)))):
			continue
		for band: PackedVector2Array in Geometry2D.offset_polyline(rp, float(rd.get("w", 6.0)) * 0.5 + 0.3, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			if not Geometry2D.is_polygon_clockwise(band):
				_sq_road.append(band)
	var cuts: Array = _sq_road.duplicate()
	var cep := _landmark(CEP_OSM)
	# All of them: in a sector `data` has only the sites' own. (A check's stand-in map has none.)
	for bd in map.data.get("buildings", data.get("buildings", [])):
		if float(bd.get("h", 0.0)) < 3.0:
			continue
		var q := _pts(bd["p"])
		if q.size() < 3 or not box.intersects(_box_of([q])):
			continue
		if cep.size() >= 3 and Geometry2D.is_point_in_polygon(_centre(q), Geometry2D.offset_polygon(cep, 1.0)[0]):
			continue  # the pavilion stands on the floor
		cuts.append(q)
	for q: PackedVector2Array in cuts:
		var cq := q
		if Geometry2D.is_polygon_clockwise(cq):
			cq.reverse()
		var next: Array = []
		for p: PackedVector2Array in pieces:
			for k: PackedVector2Array in Geometry2D.clip_polygons(p, cq):
				if not Geometry2D.is_polygon_clockwise(k):
					next.append(k)
		pieces = next
	var keep := PackedVector2Array()
	for p: PackedVector2Array in pieces:
		if Geometry2D.is_point_in_polygon(Vector2(-856.0, 520.0), p):
			keep = p
	return keep


## The roads beside the floor (carriageways and road bands): an edge along one is a raised kerb.
var _sq_road: Array = []
func _sq_by_road(a: Vector2, b: Vector2) -> bool:
	var m := (a + b) * 0.5
	for q: PackedVector2Array in _sq_road:
		var n := q.size()
		for i in n:
			if Geometry2D.get_closest_point_to_segment(m, q[i], q[(i + 1) % n]).distance_to(m) < 0.8:
				return true
	return false


## Makes one correctly scaled terrace set; F 2026-12-01, the plaza should not look like a sticker,
## so a light 2.6 m canopy shelters a real round table and two chairs instead of a broad white slab.
func _sq_cafe_set(p: Vector2, y: float) -> void:
	_o = p
	_a = RONDO_U
	_b = RONDO_V
	_mode = M_STONE
	_prism(_circle(p, 0.045, 6), y, y + 2.55, Color("#5d5a54"), Color(0, 0, 0, 0), M_STONE)
	_prism(_circle(p, 0.4, 10), y + 0.72, y + 0.78, Color("#c9c1b2"), Color("#e4ddd0"), M_STONE, M_STONE)
	for v: float in [-0.88, 0.88]:
		_lbox(0.0, v, 0.04, 0.04, y, y + 0.42, Color("#4a4640"), M_STONE)
		_lbox(0.0, v, 0.24, 0.22, y + 0.4, y + 0.47, SQ_SEAT.darkened(0.12), M_STONE, SQ_SEAT)
		_lbox(0.0, v + (0.2 if v > 0.0 else -0.2), 0.24, 0.035, y + 0.45, y + 0.9, SQ_SEAT.darkened(0.18), M_STONE, SQ_SEAT)
	_frustum(_circle(p, 1.3, 12), y + 2.32, _circle(p, 0.16, 12), y + 2.55, Color("#e7ddc5"), Color("#f1e8d2"))


## Adds a compact timber-and-dark-metal bench; F 2026-12-01, the plaza should not look like a sticker.
## The planted beds receive furniture with visible seats, backs and supports.
func _sq_bench(p: Vector2, along: Vector2) -> void:
	_o = p
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	var y: float = map.terrain_height(p.x, p.y) + SQ_LIFT
	_mode = M_STONE
	_lbox(0.0, 0.0, 1.1, 0.3, y + 0.43, y + 0.52, SQ_SEAT.darkened(0.08), M_STONE, SQ_SEAT)
	_lbox(0.0, 0.27, 1.1, 0.055, y + 0.5, y + 1.05, SQ_SEAT.darkened(0.18), M_STONE, SQ_SEAT)
	for u: float in [-0.78, 0.78]:
		_lbox(u, 0.0, 0.055, 0.23, y, y + 0.45, Color("#363a3d"), M_STONE)


## Adds a small dark litter bin; F 2026-12-01, the plaza should not look like a sticker.
## The terrace and beds gain grounded everyday street furniture.
func _sq_bin(p: Vector2) -> void:
	var y: float = map.terrain_height(p.x, p.y) + SQ_LIFT
	_prism(_square(p, 0.24), y, y + 0.72, Color("#3d4244"), Color("#2c3032"), M_STONE, M_STONE)
	_prism(_square(p, 0.27), y + 0.72, y + 0.8, Color("#2c3032"), Color("#414648"), M_STONE, M_STONE)


## One of the square's young trees at `p` (seed `k` picks the height and the olive shade): a
## trunk and a two-tier crown, 5-6.5 m, crown at most 2 m across (simple for performance).
## A plan polygon with its corners rounded by `rad` m (shrunk, then grown round).
func _sq_round(poly: PackedVector2Array, rad: float) -> PackedVector2Array:
	var inner := Geometry2D.offset_polygon(poly, -rad, Geometry2D.JOIN_MITER)
	if inner.is_empty():
		return poly
	var out := Geometry2D.offset_polygon(inner[0], rad, Geometry2D.JOIN_ROUND)
	return out[0] if not out.is_empty() else poly


func _sq_tree(p: Vector2, k: int) -> void:
	var g: float = map.terrain_height(p.x, p.y) + SQ_LIFT + 0.24
	var h := 5.0 + 1.5 * fmod(absf(float(k) * 0.618), 1.0)
	_prism(_square(p, 0.12), g, g + h * 0.42, Color("#5a4632"), Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	var leaf: Color = SQ_LEAF[absi(k) % SQ_LEAF.size()]
	_frustum(_circle(p, 0.6, 6), g + h * 0.32, _circle(p, 1.9, 6), g + h * 0.62, leaf.darkened(0.12))
	_frustum(_circle(p, 1.9, 6), g + h * 0.62, _circle(p, 0.7, 6), g + h, leaf, leaf.lightened(0.08))


## One of the underpass's open stairwells, `w` a RONDO_WELLS row (F, 2026-11-26: the first pass's
## slabs read as big fences round small stairs). The real ones since the 2020s renovation (F's
## street views, 2026-11-25): an open well in the paving, a coping on its edge and a dark steel
## railing on it, the stair going 3.5 m down to the passage. The well itself is map_builder.gd's
## SUNKEN `rondo_w<i>` (the drop, treads, coping, railing, collision: site `rondo_wells`); the
## mapped walls on its ring are left out (typed `balustrade_rail` too, streets.json place
## "rondo-dmowskiego-wells", for any piece off the ring). The site adds only what the map has not:
## a red M post at the mouth, and on three wells a glass lift on the long side, wherever that side
## is clear of the carriageway and the other wells (F's photos: beside the stair, not over it).
const WELL_COPING := Color("#b1aea6")
const WELL_STEEL := Color("#2a2e33")
const WELL_GLASS := Color("#b8d2db")
const WELL_GRASS := Color("#7a8a46")
## The wells (RONDO_WELLS index) with a lift (a guess from F's two street views, docs/QUESTIONS.md
## 2026-11-26). Not well 9: Widok's rebuilt kerb (road design area `widok`) runs past both its long
## sides closer than the map's `carriage` outlines say, and a lift there stood on the road.
const RONDO_LIFTS := [0, 1, 5]
func _rondo_well(i: int, carriage: Array) -> void:
	var w: Array = RONDO_WELLS[i]
	var c := Vector2(float(w[0]), float(w[1]))
	var up := Vector2(float(w[2]), float(w[3]))
	var side := Vector2(-up.y, up.x)
	var half := float(w[4]) * 0.5
	var hw := float(w[5]) * 0.5
	_g = map.terrain_height(c.x, c.y)
	var g := _g
	_mode = M_STONE
	# The M post at the mouth's right: a 3.2 m pole, a red square with a white M on both faces.
	var foot := c + up * (half + 0.9) + side * (hw + 0.6)
	_beam(Vector3(foot.x, g, foot.y), Vector3(foot.x, g + 2.72, foot.y), 0.08, Color("#5b5f66"), false)
	_o = foot
	_a = side
	_b = up
	_mode = M_LAMP
	_lbox(0.0, 0.0, 0.42, 0.05, g + 2.7, g + 3.54, METRO_RED, M_LAMP, METRO_RED)
	for face: float in [-1.0, 1.0]:
		_rondo_m(foot, side, up * face, g + 3.12)
	_mode = M_STONE
	if i in RONDO_LIFTS:
		_rondo_lift(c, up, half, hw, carriage)


## The glass lift beside a well: a 1.8 m cabin of pale glass in a dark frame, 2.9 m, a dark roof,
## and a low bed of grasses at its foot; on whichever long side is clear (no carriageway within
## 2.6 m, no other well), else none.
func _rondo_lift(c: Vector2, up: Vector2, half: float, hw: float, carriage: Array) -> void:
	var side := Vector2(-up.y, up.x)
	for sx: float in [1.0, -1.0]:
		var at := c - up * (half * 0.35) + side * sx * (hw + 2.2)
		var clear := true
		for poly: PackedVector2Array in carriage:
			if Geometry2D.is_point_in_polygon(at, poly):
				clear = false
				break
			for k in 8:
				if Geometry2D.is_point_in_polygon(at + Vector2.from_angle(TAU * k / 8.0) * 2.6, poly):
					clear = false
					break
			if not clear:
				break
		for w: Array in RONDO_WELLS:
			if Vector2(float(w[0]), float(w[1])).distance_to(at) < 5.0 and Vector2(float(w[0]), float(w[1])) != c:
				clear = false
		# The roads' own ribbons too (the carriage outlines miss some kerb lanes): half the width
		# and 2.4 m from the centre line.
		for r: Array in _rondo_roads:
			var rp: PackedVector2Array = r[0]
			for k in rp.size() - 1:
				var q := Geometry2D.get_closest_point_to_segment(at, rp[k], rp[k + 1])
				if q.distance_to(at) < float(r[1]) * 0.5 + 2.4:
					clear = false
					break
			if not clear:
				break
		if not clear:
			continue
		var g: float = map.terrain_height(at.x, at.y)
		_o = at
		_a = up
		_b = side
		_lbox(0.0, 0.0, 0.9, 0.9, g, g + 2.9, WELL_GLASS, M_STONE, WELL_GLASS)
		_lbox(0.0, 0.0, 0.98, 0.98, g + 2.9, g + 3.1, WELL_STEEL, M_STONE, WELL_STEEL.lightened(0.1))
		for cu: float in [-0.92, 0.92]:
			for cv: float in [-0.92, 0.92]:
				_lbox(cu, cv, 0.05, 0.05, g, g + 2.9, WELL_STEEL, M_STONE, WELL_STEEL)
		_lbox(-2.0, 0.0, 0.9, 0.8, g - 0.1, g + 0.32, WELL_COPING.darkened(0.08), M_STONE, WELL_GRASS)
		_collide(_rect(0.0, 0.0, 1.0, 1.0))
		return


## The roads near the rondo, [points, width] (for the lifts' clearance; _rondo_carriage fills it).
var _rondo_roads: Array = []
## The carriageway outlines within 110 m of the rondo (for the lifts' clearance).
func _rondo_carriage() -> Array:
	var out: Array = []
	_rondo_roads.clear()
	for rd in _mapped("roads"):
		if str(rd.get("k", "")) in ["foot", "footway", "path", "steps", "pedestrian", "cycleway"]:
			continue
		var rp := _pts(rd["p"])
		if rp.size() < 2:
			continue
		for q in rp:
			if q.distance_to(RONDO_C) < 140.0:
				_rondo_roads.append([rp, float(rd.get("w", 6.0))])
				break
	for cw in _mapped("carriage"):
		var q := _pts(cw["p"])
		if q.size() < 3:
			continue
		for p in q:
			if p.distance_to(RONDO_C) < 140.0:
				out.append(q)
				break
	return out


## A white M (five strokes) on the red square at `c`, facing `n` (plan), its middle at `y`.
func _rondo_m(c: Vector2, along: Vector2, n: Vector2, y: float) -> void:
	var white := Color("#fbf7ee")
	var nrm := Vector3(n.x, 0.0, n.y)
	var strokes := [[-0.24, -0.24, -0.24, 0.24], [0.24, -0.24, 0.24, 0.24], [-0.24, 0.24, 0.0, 0.02], [0.24, 0.24, 0.0, 0.02]]
	_mode = M_LAMP
	for i in strokes.size():
		var s: Array = strokes[i]
		# The uprights 3.5 cm off the plate, the diagonals 3 cm further (no shared planes).
		var p := c + n * (0.085 if i < 2 else 0.115)
		var a := p + along * float(s[0])
		var b := p + along * float(s[2])
		var ya := y + float(s[1])
		var yb := y + float(s[3])
		var d3 := Vector3(b.x - a.x, yb - ya, b.y - a.y).normalized()
		var off := d3.cross(nrm).normalized() * 0.045
		var pa := Vector3(a.x, ya, a.y)
		var pb := Vector3(b.x, yb, b.y)
		_quad(pa - off, pb - off, pb + off, pa + off, nrm, white)
const SUNK_TREAD := Color("#c4beb1")
const ROT_GRASS := [Color("#7a9444"), Color("#5f7d3a"), Color("#8ea256")]
const ROT_STEP_LED := Color(1.0, 0.86, 0.58)
const BARREL_SKIN := Color("#a9b9c2")
const BARREL_RIB := Color("#2d5aa0")   # blue steel (F's photos, 2026-11-13)
const BARREL_WELL := Color("#2a2e33")
const BARREL_TILE := Color("#c9a69b")
const BARREL_COPING := Color("#d9cfc6")
const SUNK_BOX := [Vector2(-955.0, 360.0), Vector2(-805.0, 432.0)]
const UNDERPASS_BOX := [Vector2(-1315.0, 546.0), Vector2(-1211.0, 625.0)]
const DEFILAD_BOX := [Vector2(-1010.0, 220.0), Vector2(-986.0, 260.0)]
const POWSTANCOW_RAMP_BOX := [Vector2(-729.0, -189.0), Vector2(-711.0, -155.0)]
const TARASY_PLAZA_BOX := [Vector2(-1436.0, 456.0), Vector2(-1352.0, 499.0)]
## Rondo Dmowskiego's twelve stairwells (SUNKEN `rondo_w0`..`rondo_w11`, site `rondo_wells`).
const RONDO_WELLS_BOX := [Vector2(-890.0, 400.0), Vector2(-772.0, 521.0)]
const SmallBuildings := preload("res://scripts/small_buildings.gd")
## The lifts beside the M2 stairs (OSM's little boxes 3.1-5 m across; street photos 2025-26, 3D Tiles):
## a glass box in its station's own colour, steel at every corner, as tall as the shelters' flanks.
const M2_LIFTS := {
	"mw_onz": [
		[Vector2(-1758.3, 46.1), Vector2(-1757.0, 45.6), Vector2(-1756.1, 45.2), Vector2(-1755.2, 47.4), Vector2(-1757.4, 48.3)],
		[Vector2(-1709.1, 51.7), Vector2(-1705.8, 52.0), Vector2(-1706.0, 53.8), Vector2(-1706.0, 54.4), Vector2(-1706.7, 54.3), Vector2(-1709.2, 54.1), Vector2(-1709.1, 52.8)],
		[Vector2(-1698.7, 117.7), Vector2(-1697.5, 117.9), Vector2(-1696.2, 118.1), Vector2(-1696.8, 121.8), Vector2(-1699.3, 121.4)],
		[Vector2(-1737.2, 156.7), Vector2(-1739.7, 157.5), Vector2(-1740.6, 154.9), Vector2(-1739.3, 154.4), Vector2(-1738.1, 154.0)],
		[Vector2(-1774.2, 155.2), Vector2(-1773.4, 153.3), Vector2(-1770.0, 154.6), Vector2(-1770.3, 155.6), Vector2(-1770.7, 156.6)],
		[Vector2(-1809.7, 103.3), Vector2(-1806.8, 102.4), Vector2(-1806.2, 104.3), Vector2(-1809.1, 105.2)],
		[Vector2(-1814.1, 88.2), Vector2(-1815.3, 86.3), Vector2(-1812.0, 84.3), Vector2(-1811.4, 85.1), Vector2(-1810.8, 86.2)],
	],
	"mw_dasz": [
		[Vector2(-2743.5, 412.7), Vector2(-2739.4, 411.6), Vector2(-2738.5, 414.9), Vector2(-2742.6, 416.0)],
		[Vector2(-2847.6, 475.7), Vector2(-2844.7, 474.9), Vector2(-2844.1, 477.2), Vector2(-2847.0, 478.0), Vector2(-2847.3, 476.9)],
		[Vector2(-2739.4, 461.1), Vector2(-2739.3, 462.1), Vector2(-2739.2, 463.0), Vector2(-2742.1, 463.3), Vector2(-2742.3, 461.5)],
		[Vector2(-2859.0, 428.3), Vector2(-2862.0, 429.5), Vector2(-2862.4, 428.5), Vector2(-2862.9, 427.4), Vector2(-2859.8, 426.2)],
	],
}
## The WKD Warszawa Śródmieście entrance by Varso (build 20 map row M1, F 2026-12-10, his Street
## View and photos): a thin curved concrete canopy, two round ends joined by a waist (OSM roof part
## 11381, every second point), 3.5 m over the pavement on slim steel columns, over the two flights
## (SUNKEN `mw_varso_*`). It was drawn as a thick dark block standing on nothing.
const VARSO_CANOPY := [Vector2(-1560.9, 684.4), Vector2(-1563.5, 685.1), Vector2(-1565.6, 686.6),
	Vector2(-1567.3, 688.4), Vector2(-1568.7, 690.1), Vector2(-1570.2, 691.4), Vector2(-1572.0, 691.9),
	Vector2(-1573.8, 691.6), Vector2(-1575.1, 690.6), Vector2(-1576.2, 688.9), Vector2(-1576.4, 687.2),
	Vector2(-1576.1, 685.8), Vector2(-1574.6, 683.6), Vector2(-1573.2, 682.3), Vector2(-1571.2, 681.6),
	Vector2(-1569.1, 681.7), Vector2(-1567.2, 682.2), Vector2(-1565.2, 682.3), Vector2(-1562.7, 681.9),
	Vector2(-1560.3, 680.9), Vector2(-1558.2, 679.4), Vector2(-1556.4, 677.8), Vector2(-1555.2, 676.6),
	Vector2(-1553.8, 675.7), Vector2(-1552.2, 675.2), Vector2(-1550.7, 675.4), Vector2(-1549.6, 676.0),
	Vector2(-1548.8, 677.5), Vector2(-1548.7, 679.6), Vector2(-1549.2, 681.5), Vector2(-1550.3, 683.2),
	Vector2(-1551.8, 684.5), Vector2(-1553.8, 685.3), Vector2(-1556.2, 685.4), Vector2(-1558.5, 684.8)]
## The mapped parts the canopy and the wells replace: the stairwell box over the west flight (OSM
## 3409, 2.5 m), two 1 m stubs at its corners (3403, 3406), and the WKD station itself (3380, a
## `train_station` 2.5 m outline 90 m long that lies under the street: it was drawn as a shed down in
## the grid's pit, and stood up as one over the car park once the pit was held, GRID_HOLD).
const VARSO_PARTS := [
	[Vector2(-1564.9, 675.8), Vector2(-1565.9, 667.1), Vector2(-1569.1, 668.1), Vector2(-1593.8, 607.1),
		Vector2(-1595.5, 602.8), Vector2(-1600.5, 590.4), Vector2(-1587.6, 585.6), Vector2(-1556.3, 663.8),
		Vector2(-1551.1, 672.2), Vector2(-1564.8, 676.8)],
	[Vector2(-1569.1, 683.3), Vector2(-1574.8, 685.3), Vector2(-1573.3, 689.6), Vector2(-1567.6, 687.7)],
	[Vector2(-1569.1, 683.3), Vector2(-1568.9, 683.8), Vector2(-1570.0, 684.1), Vector2(-1570.1, 683.7)],
	[Vector2(-1573.3, 689.6), Vector2(-1573.6, 688.8), Vector2(-1573.1, 688.6), Vector2(-1572.8, 689.5)],
]
const VARSO_CANOPY_TOP := 3.5       # over the pavement at the waist
const VARSO_CANOPY_EDGE := 0.4      # the slab's edge band
const VARSO_CANOPY_C := Color("#a3a5a6")
const VARSO_CANOPY_UNDER := Color("#dcdad5")
const VARSO_COLUMN := Color("#5d6166")
## The columns: one in each round end off the flight, two in the waist (photos: slim, few).
const VARSO_COLUMNS := [Vector2(-1572.5, 690.6), Vector2(-1572.0, 682.6), Vector2(-1552.0, 676.2),
	Vector2(-1553.0, 684.4), Vector2(-1561.2, 683.6), Vector2(-1563.6, 682.4)]
## Politechnika's two mapped escalators under their glass barrels (3D Tiles 2026-11-26: the
## Patelnia's kind, grey glass on steel ribs, beside each north well): q0-q1 the long side, q1-q2
## the mouth.
const POLI_BARRELS := [
	[Vector2(-593.0, 1589.0), Vector2(-592.4, 1579.1), Vector2(-590.0, 1579.1), Vector2(-590.6, 1589.0)],
	[Vector2(-554.2, 1593.8), Vector2(-553.4, 1583.8), Vector2(-551.2, 1583.8), Vector2(-552.0, 1593.8)],
]
## Metro Centrum's barrels beside the Palace (the outlines' corners: the deep end's far corner, the
## mouth end's near corner, the mouth's far corner, the deep end's near corner).
const METRO_TUBES := [
	[Vector2(-937.1, 306.2), Vector2(-927.5, 302.2), Vector2(-925.9, 305.8), Vector2(-935.6, 309.8)],
	[Vector2(-962.7, 316.7), Vector2(-972.4, 320.7), Vector2(-970.8, 324.4), Vector2(-961.2, 320.3)],
]
## Metro Centrum's big glass pavilion by the Palace's park (ref 5, OSM `transportation` outline 3223,
## 5 m): the outline's four corners, the mouth's two first (north, facing Plac Defilad's lawn), then
## the closed end's two. Built from F's Street View and aerial (2026-11-19): a barrel vault of smoky
## glass on dark blue steel ribs over a 1.1 m beige tiled base, a fan-glazed closed end.
const METRO_PAVILION := [Vector2(-963.4, 218.1), Vector2(-971.1, 220.7), Vector2(-965.6, 236.8), Vector2(-957.9, 234.2)]
## The two little boxes south of it (OSM `service` 3222 and `transportation` 3402, a vent and a
## kiosk) that F asked to remove (2026-11-19, with its fence: city_barriers SITE_WALLS): dropped with the site.
const PAV_NEIGHBOURS := [
	[Vector2(-947.9, 258.4), Vector2(-946.7, 261.4), Vector2(-951.6, 263.3), Vector2(-952.8, 260.4)],
	[Vector2(-962.7, 252.5), Vector2(-961.5, 252.0), Vector2(-960.4, 251.5), Vector2(-959.2, 254.4), Vector2(-961.5, 255.3)],
]
const PAV_TILE := Color("#c7b08f")
const PAV_COPING := Color("#ddd2bf")
const PAV_GLASS := Color("#6f8799")
const PAV_BASE_H := 1.1
const RAMP_ROAD := Color("#43464b")
const RAMP_RIB := Color("#5f6368")
const CANOPY_GREEN := Color("#2e5a45")
const CANOPY_DARK := Color("#2b3035")
const CANOPY_GLASS := Color("#8fa9a6")
const PASSAGE_DARK := Color("#24272b")
const POSTERS := [Color("#d94f3d"), Color("#3f6fb0"), Color("#e8c547"), Color("#f2efe8")]


func _find_sunken() -> void:
	if map._sunk.is_empty():
		return
	var zone: Array = []
	for b: Array in PATELNIA_BARRELS:
		zone.append(PackedVector2Array(b))
	for a: Vector2 in SUNK_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("sunken", zone)
	# The Emilii Plater underpass's entrances: their own site (another sector), tiny squares at
	# its box's corners (nothing mapped is replaced: the walls are map_builder's to leave out).
	var under: Array = []
	for a: Vector2 in UNDERPASS_BOX:
		under.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("underpass", under)
	# The Plac Defilad car park's ramp (SUNKEN `defilad_ramp`): its own site, tiny squares at the
	# corners of its box (the mapped walls are map_builder's to leave out).
	var ramp: Array = []
	for a: Vector2 in DEFILAD_BOX:
		ramp.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("defilad_ramp", ramp)
	# Plac Powstańców Warszawy's car park ramp (SUNKEN `powstancow_ramp`), the same way.
	var pramp: Array = []
	for a: Vector2 in POWSTANCOW_RAMP_BOX:
		pramp.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("powstancow_ramp", pramp)
	# Złote Tarasy's sunken plaza and its great stair (SUNKEN `tarasy_plaza`, `tarasy_stair`): their
	# own site, tiny squares at the corners of its box (the railings and walls OSM maps on the rings
	# are map_builder's to leave out).
	var plaza: Array = []
	for a: Vector2 in TARASY_PLAZA_BOX:
		plaza.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("tarasy_plaza", plaza)
	# Rondo Dmowskiego's stairwells (SUNKEN `rondo_w*`): their own site, the same way (the mapped
	# walls on the rings are map_builder's to leave out).
	var wells: Array = []
	for a: Vector2 in RONDO_WELLS_BOX:
		wells.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("rondo_wells", wells)
	# The other metro stations' open wells (SUNKEN `mw_*`): a site per station, tiny squares at the
	# corners of its box (the mapped walls on the rings are map_builder's to leave out).
	for key: String in METRO_WELLS_BOXES:
		var mw: Array = []
		for a: Vector2 in METRO_WELLS_BOXES[key]:
			mw.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
		# Each well's ring grown 0.6 m: an OSM part centred in it goes (Rondo ONZ's canopy roofs,
		# drawn here now).
		for sk: Dictionary in map._sunk:
			if str(sk.get("site", "")) == key:
				var g := Geometry2D.offset_polygon(sk["ring"], 0.6, Geometry2D.JOIN_MITER)
				if not g.is_empty():
					mw.append(g[0])
		for b: Array in M2_LIFTS.get(key, []):
			mw.append(PackedVector2Array(b))
		if key == "mw_onz":
			mw.append(PackedVector2Array(ONZ_VENT))
		if key == "mw_poli":
			for b: Array in POLI_BARRELS:
				mw.append(PackedVector2Array(b))
		if key == "mw_varso":
			mw.append(PackedVector2Array(VARSO_CANOPY))
			for b: Array in VARSO_PARTS:
				mw.append(PackedVector2Array(b))
		_add_site(key, mw)
	# Metro Centrum's other two glass barrels (OSM `transportation` outlines 3224 and 3401 by the
	# Palace's park, refs 10 and 4): the mapped outlines are the plans, the boxes go.
	var tubes: Array = []
	for b: Array in METRO_TUBES:
		tubes.append(PackedVector2Array(b))
	_add_site("metro_tubes", tubes)
	# The big pavilion beside them (ref 5): its outline is the plan, the grey box goes.
	var pav_zone: Array = [PackedVector2Array(METRO_PAVILION)]
	for n: Array in PAV_NEIGHBOURS:
		pav_zone.append(PackedVector2Array(n))
	_add_site("metro_pavilion", pav_zone)


func _build_sunken(site: Dictionary) -> void:
	_no_roof = true
	_sunk_done.clear()
	var key: String = site["key"]
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "sunken")) != key:
			continue
		_sunk_edges(sk)
		if str(sk.get("style", "")) == "ramp":
			_sunk_ramp(sk)
		elif (sk["a"] as Vector2).distance_to(sk["b"]) > 0.1:
			var tread := SAWA_STAIR_GRANITE.lightened(0.08) if sk["key"] in [SAWA_NORTH_STAIR, SAWA_SOUTH_STAIR] else SUNK_TREAD
			_sunk_treads(sk, tread)
		if not (sk.get("walk", PackedVector2Array()) as PackedVector2Array).is_empty():
			_sunk_mouth(sk)
		if str(sk["key"]).begins_with("mw_"):
			_mw_handrails(sk)
		if str(sk.get("style", "")) == "canopy_glass":
			_sunk_glass_canopy(sk)
		elif str(sk.get("style", "")).begins_with("canopy"):
			_sunk_canopy(sk)
	var hub := Vector2.ZERO
	for b: Array in M2_LIFTS.get(key, []):
		hub += (b[0] as Vector2) / M2_LIFTS[key].size()
	for b: Array in M2_LIFTS.get(key, []):
		_m2_lift(PackedVector2Array(b), M2_LIFT_GLASS[key], hub)
	if key == "mw_onz":
		_onz_island()
	if key == "tarasy_plaza":
		_tarasy_plaza_dress()
	if key == "mw_poli":
		for b: Array in POLI_BARRELS:
			_glass_barrel(b)
	if key == "mw_varso":
		_varso_canopy()
	if key == "sunken":
		for b: Array in PATELNIA_BARRELS:
			_glass_barrel(b)
		for sk: Dictionary in map._sunk:
			if sk["key"] == "rotunda_stair":
				_sunk_doorway(sk)
				_rot_stair_dress(sk)
	_no_roof = false


## The WKD entrance's canopy by Varso (VARSO_CANOPY): a flat concrete slab VARSO_CANOPY_EDGE thick,
## its top VARSO_CANOPY_TOP over the pavement at the waist, a light underside (it reads lit from
## below, as in the photos), on slim steel columns.
func _varso_canopy() -> void:
	var ring := PackedVector2Array(VARSO_CANOPY)
	var c := Vector2.ZERO
	for q in ring:
		c += q
	c /= ring.size()
	var g: float = map.terrain_height(c.x, c.y)
	var top: float = g + VARSO_CANOPY_TOP
	var bot: float = top - VARSO_CANOPY_EDGE
	_prism(ring, bot, top, VARSO_CANOPY_C, VARSO_CANOPY_C.darkened(0.12), M_STONE, M_STONE)
	_soffit(ring, bot, VARSO_CANOPY_UNDER)
	const COLUMN_WIDTH := 0.2
	for p: Vector2 in VARSO_COLUMNS:
		var y: float = map.terrain_height(p.x, p.y)
		_beam(Vector3(p.x, y, p.y), Vector3(p.x, bot, p.y), COLUMN_WIDTH, VARSO_COLUMN, false)
		_collide_span(_square(p, COLUMN_WIDTH * 0.5), y, bot)


## A metro well's handrails (Street View: steel rails down both sides of every flight, one down the
## middle of a wide one): from a post at the mouth, 0.95 m over the treads to the stair's foot.
## The posts at the mouth are what the car meets there (`_sunk_edges` keeps it out).
func _mw_handrails(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var a: Vector2 = sk["a"]
	var b: Vector2 = sk["b"]
	var length := a.distance_to(b)
	if length < 1.0:
		return
	var d := (b - a) / length
	var side := Vector2(-d.y, d.x)
	# The mouth's width across the ring at its top (a little in from the mouth).
	var lo := INF
	var hi := -INF
	var probe := a + d * 0.3
	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		var hit: Variant = Geometry2D.line_intersects_line(probe, side, p, q - p)
		if hit == null:
			continue
		var h: Vector2 = hit
		if (h - p).dot(q - p) < -0.01 or (h - q).dot(p - q) < -0.01:
			continue
		var t := (h - probe).dot(side)
		lo = minf(lo, t)
		hi = maxf(hi, t)
	if not is_finite(lo) or hi - lo < 1.0:
		return
	var offs: Array[float] = [lo + 0.25, hi - 0.25]
	if hi - lo > 3.0:
		offs.append((lo + hi) * 0.5)
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	# M2's brushed steel; Ratusz Arsenał's green (Street View 2019); M1's dark steel elsewhere.
	var col := M2_STEEL if str(sk["style"]) in ["glass", "canopy_glass"] else SUNK_RAIL
	if str(sk["key"]).begins_with("mw_ra_"):
		col = Color("#2f5d45")
	for o: float in offs:
		var t0 := a + side * o
		var t1 := b + side * o
		_beam(Vector3(t0.x, ha, t0.y), Vector3(t0.x, ha + 1.0, t0.y), 0.07, col, false)
		_beam(Vector3(t0.x, ha + 1.0, t0.y), Vector3(t1.x, hb + 0.95, t1.y), 0.05, col, false)


## M2's folded glass shelter over a well (SUNKEN style "canopy_glass", `roof` its glass: Rondo
## Daszyńskiego's red, Rondo ONZ's sea green, Nowy Świat-Uniwersytet's violet). Rebuilt 2026-12-24 from
## street photos (Mapillary 2025-26) and 3D Tiles: seen from its mouth a wide one is an M, two sharp
## peaks with a valley between them over the steel spine that carries the yellow M disc; a narrow one
## is a single leaning crystal. The peaks reach out over the mouth and the glass falls towards the far
## end, on concrete cheeks that rise from the pavement. `_fold` rows: across (share of the half width),
## height at the mouth, height at the far end, metres it reaches out over the mouth.
const M2_FOLD := [Vector4(-1.0, 0.95, 0.95, -1.1), Vector4(-0.52, 5.3, 3.3, 1.3), Vector4(0.0, 3.7, 2.35, 0.5),
		Vector4(0.52, 5.3, 3.3, 1.3), Vector4(1.0, 0.95, 0.95, -1.1)]
const M2_FOLD_SLIM := [Vector4(-1.0, 0.95, 0.95, -0.9), Vector4(0.15, 4.5, 2.7, 1.0), Vector4(1.0, 0.95, 0.95, -0.9)]
## Under this width (m) a well has the slim shelter.
const M2_SLIM := 3.2
## Glass panes along a shelter; their tone steps, so the folds read as glass and not as painted card.
const M2_PANES := 3
const M2_CONCRETE := Color("#8d8a84")
const M2_DISC := Color("#ffc92e")
const M2_DISC_M := Color("#d3222a")
const M2_LIFT_GLASS := {"mw_onz": Color("#5f9b98"), "mw_dasz": Color("#a3203a")}


func _sunk_glass_canopy(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var a: Vector2 = sk["a"]
	var d: Vector2 = ((sk["b"] as Vector2) - a).normalized()
	var side := Vector2(-d.y, d.x)
	var u0 := INF
	var u1 := -INF
	var v0 := INF
	var v1 := -INF
	for q in ring:
		u0 = minf(u0, (q - a).dot(d))
		u1 = maxf(u1, (q - a).dot(d))
		v0 = minf(v0, (q - a).dot(side))
		v1 = maxf(v1, (q - a).dot(side))
	var mid := (v0 + v1) * 0.5
	var half := (v1 - v0) * 0.5
	var street: float = map._grid_height(a.x, a.y)
	var col: Color = sk.get("roof", Color("#a3203a"))
	var fold: Array = M2_FOLD_SLIM if half * 2.0 < M2_SLIM else M2_FOLD
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := a + d * u + side * (mid + v * half)
		return Vector3(p.x, street + y, p.y)
	var keep := _mode
	_mode = M_STONE
	var front: Array[Vector3] = []
	var back: Array[Vector3] = []
	for f: Vector4 in fold:
		front.append(at.call(u0 - f.w, f.x, f.y))
		back.append(at.call(u1, f.x, f.z))
	for i in fold.size() - 1:
		var flank := i == 0 or i == fold.size() - 2
		for k in M2_PANES:
			var t0 := float(k) / M2_PANES
			var t1 := float(k + 1) / M2_PANES
			var tone := 0.16 * float((k + i) % 2) + (0.0 if flank else 0.14)
			_glass_fold(front[i].lerp(back[i], t0), front[i + 1].lerp(back[i + 1], t0),
					front[i + 1].lerp(back[i + 1], t1), front[i].lerp(back[i], t1), col.lightened(tone))
		# the far end's glass, from the cheeks' height up
		var foot := street + 0.95
		var foot_a := Vector3(back[i].x, foot, back[i].z)
		var foot_b := Vector3(back[i + 1].x, foot, back[i + 1].z)
		if i == 0 or i == fold.size() - 2:  # a triangle: the outer fold starts at the cheek's own height
			var out_end := Vector3(d.x, 0.0, d.y)
			for s: float in [1.0, -1.0]:
				_tri(foot_a, foot_b, back[i + 1] if i == 0 else back[i], out_end * s, col.darkened(0.12 if s > 0.0 else 0.38),
						Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		else:
			_glass_fold(foot_a, foot_b, back[i + 1], back[i], col.darkened(0.12))
		_beam(front[i], front[i + 1], 0.12, M2_STEEL, false)
		_beam(back[i], back[i + 1], 0.08, M2_STEEL, false)
	for i in range(1, fold.size() - 1):
		_beam(front[i], back[i], 0.1, M2_STEEL, false)
	# the concrete cheeks down both sides: street level at the mouth, 0.95 m from a third of the way on
	for s: float in [-1.0, 1.0]:
		var p0: Vector3 = at.call(u0 + 0.1, s, 0.02)
		var p1: Vector3 = at.call(u0 + (u1 - u0) * 0.3, s, 0.95)
		var p2: Vector3 = at.call(u1, s, 0.95)
		var out := Vector3(side.x, 0.0, side.y) * s
		for w: float in [0.12, -0.06]:
			var o := out * w
			_tri(p0 + o, p1 + o, Vector3(p1.x, p0.y, p1.z) + o, out * signf(w), M2_CONCRETE, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			_quad(Vector3(p1.x, p0.y, p1.z) + o, Vector3(p2.x, p0.y, p2.z) + o, p2 + o, p1 + o, out * signf(w), M2_CONCRETE)
		_quad(p0 + out * 0.12, p1 + out * 0.12, p1 - out * 0.06, p0 - out * 0.06, Vector3.UP, M2_CONCRETE.lightened(0.15))
		_quad(p1 + out * 0.12, p2 + out * 0.12, p2 - out * 0.06, p1 - out * 0.06, Vector3.UP, M2_CONCRETE.lightened(0.15))
	# the spine and its disc over the mouth
	var tip: Vector3 = front[fold.size() / 2]
	if fold.size() == M2_FOLD.size():
		var foot3: Vector3 = at.call(u0 + 0.5, 0.0, 0.3)
		_beam(foot3, tip, 0.18, M2_GRANITE, false)
	var disc := tip + Vector3.UP * 0.75 - Vector3(d.x, 0.0, d.y) * 0.1
	_beam(tip, disc, 0.09, M2_STEEL, false)
	_m2_disc(disc, d, side)
	_mode = keep


## One pane of a folded shelter: both faces, the under one a step darker.
func _glass_fold(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color) -> void:
	var n := (p2 - p0).cross(p3 - p1).normalized()
	if n.y < 0.0:
		n = -n
	_quad(p0, p1, p2, p3, n, col)
	_quad(p0, p1, p2, p3, -n, col.darkened(0.3))


## Warsaw Metro's sign at an M2 mouth: a yellow disc 1.3 m across, a red M on both faces, lit at night.
func _m2_disc(c: Vector3, d: Vector2, side: Vector2) -> void:
	const R := 0.65
	const SEGS := 10
	const M := [Vector2(-0.36, -0.32), Vector2(-0.26, 0.34), Vector2(0.0, -0.12), Vector2(0.26, 0.34), Vector2(0.36, -0.32)]
	const NO_UV := Vector2(-1, -1)
	var x := Vector3(side.x, 0.0, side.y)
	var keep := _mode
	for s: float in [-1.0, 1.0]:
		var n := Vector3(d.x, 0.0, d.y) * s
		var o := c + n * 0.06
		_mode = M_LAMP
		for k in SEGS:
			var e0 := Vector2.from_angle(TAU * k / SEGS) * R
			var e1 := Vector2.from_angle(TAU * (k + 1) / SEGS) * R
			_tri(o, o + x * e0.x + Vector3.UP * e0.y, o + x * e1.x + Vector3.UP * e1.y, n, M2_DISC, NO_UV, NO_UV, NO_UV, -1.0)
		_mode = M_STONE
		for k in M.size() - 1:
			var m0: Vector2 = M[k]
			var m1: Vector2 = M[k + 1]
			var q0 := o + n * 0.03 + x * m0.x + Vector3.UP * m0.y
			var q1 := o + n * 0.03 + x * m1.x + Vector3.UP * m1.y
			_quad(q0 - x * 0.08, q0 + x * 0.08, q1 + x * 0.08, q1 - x * 0.08, n, M2_DISC_M)
	_mode = keep


## Rondo ONZ's island (3D Tiles from two sides, 2026-12-24): four lawns between the tram tracks, each
## with a clipped hedge and a run of yellow flowers along the curved track, chevrons of orange
## flowers and dark leaves in the two big ones, pale slabs under the straight track and warm brown
## ones under the curves, and the metro's white ventilation cube (OSM draws it as a brown hut).
const ONZ_C := Vector2(-1755.0, 100.0)
const ONZ_VENT := [Vector2(-1757.7, 103.8), Vector2(-1756.6, 107.0), Vector2(-1760.4, 108.2), Vector2(-1761.5, 105.0)]
## The lawns by their mapped middles, each with the curved track (a point on it) its flowers follow.
const ONZ_LAWNS := [
	[Vector2(-1735.8, 93.8), []],
	[Vector2(-1774.9, 86.6), [Vector2(-1770.7, 87.8)]],
	[Vector2(-1762.7, 120.1), [Vector2(-1756.7, 117.6)]],
	[Vector2(-1760.6, 99.9), [Vector2(-1755.9, 113.7), Vector2(-1767.2, 89.1)]],
]
## The straight track's axis through the island, and the chevrons as [along, across] of it: positive
## `across` is the north-east lawn, negative the triangle by the cube. Mirrored along the axis.
const ONZ_AXIS_AT := Vector2(-1748.6, 97.0)
const ONZ_AXIS := Vector2(0.3615, 0.9324)
const ONZ_ORANGE := [[Vector2(1.6, 7.2), Vector2(9.6, 15.6), Vector2(13.4, 7.2)], [Vector2(4.6, -7.0), Vector2(11.5, -7.0), Vector2(3.0, -13.0), Vector2(1.0, -10.5)]]
const ONZ_DARK := [[Vector2(0.0, 7.6), Vector2(0.0, 16.4), Vector2(7.6, 16.4)], [Vector2(14.6, 7.2), Vector2(11.6, 13.6), Vector2(20.0, 7.2)], [Vector2(0.0, -7.0), Vector2(3.6, -7.0), Vector2(0.0, -10.4)]]
const ONZ_SLAB := Color("#b9b3a8")
const ONZ_BRICK := Color("#a58d7c")
const ONZ_FLOWER := Color("#bd8a38")
const ONZ_FLOWER_PALE := Color("#c4a54c")
const ONZ_HEDGE := Color("#3f5a2c")
const ONZ_LEAF := Color("#3a3a2e")
const ONZ_RAIL := Color("#6c6862")


func _onz_island() -> void:
	var keep := _mode
	_mode = M_STONE
	var lawns: Array[PackedVector2Array] = []
	var all := PackedVector2Array()
	for want: Array in ONZ_LAWNS:
		for ar: Dictionary in data.get("areas", []):
			if str(ar.get("k", "")) != "grass":
				continue
			var q := _pts(ar["p"])
			if q.size() < 3 or _centre(q).distance_to(want[0]) > 4.0:
				continue
			if Geometry2D.is_polygon_clockwise(q):
				q.reverse()
			lawns.append(q)
			all.append_array(q)
			_onz_border(q, want[1])
			break
	if lawns.size() != ONZ_LAWNS.size():
		push_warning("Rondo ONZ: %d of %d island lawns are on the map" % [lawns.size(), ONZ_LAWNS.size()])
		_mode = keep
		return
	_onz_paving(lawns, Geometry2D.convex_hull(all))
	_onz_adverts()
	_onz_chevrons(lawns)
	# the vent: white panels in courses, a band of louvres under the cap on every side, a steel door, a
	# dark grille let into the top
	var vent := PackedVector2Array(ONZ_VENT)
	var g: float = map.terrain_height(ONZ_VENT[0].x, ONZ_VENT[0].y)
	for y: float in [1.45, 2.55]:
		for p in Geometry2D.offset_polygon(vent, 0.02, Geometry2D.JOIN_MITER):
			_prism(p, g + y, g + y + 0.07, Color("#aeb0ad"), Color("#aeb0ad"), M_STONE, M_STONE)
	for k in 6:
		for p in Geometry2D.offset_polygon(vent, 0.05, Geometry2D.JOIN_MITER):
			_prism(p, g + 2.8 + k * 0.18, g + 2.9 + k * 0.18, ONZ_LEAF.lightened(0.12), ONZ_LEAF, M_STONE, M_STONE)
	var side0 := (vent[1] - vent[0]).normalized()
	var out0 := _out(vent, vent[0], vent[1])
	var d0 := (vent[0] + vent[1]) * 0.5 + out0 * 0.03
	_quad(Vector3(d0.x - side0.x * 0.5, g + 0.35, d0.y - side0.y * 0.5), Vector3(d0.x + side0.x * 0.5, g + 0.35, d0.y + side0.y * 0.5),
			Vector3(d0.x + side0.x * 0.5, g + 2.4, d0.y + side0.y * 0.5), Vector3(d0.x - side0.x * 0.5, g + 2.4, d0.y - side0.y * 0.5),
			Vector3(out0.x, 0.0, out0.y), Color("#80868a"))
	_prism(vent, g - 0.4, g + 4.2, Color("#dcdcd6"), Color("#e6e6e0"), M_STONE, M_STONE)
	for p in Geometry2D.offset_polygon(vent, -0.55, Geometry2D.JOIN_MITER):
		_prism(p, g + 4.2, g + 4.24, ONZ_LEAF, ONZ_LEAF, M_STONE, M_STONE)
	for p in Geometry2D.offset_polygon(vent, 0.35, Geometry2D.JOIN_MITER):
		_prism(p, g - 0.4, g + 0.35, Color("#c9c9c2"), Color("#d4d4cd"), M_STONE, M_STONE)
	_collide(vent)
	_mode = keep


## A run of flowers with a clipped hedge at its outer edge, just inside `lawn`, only along the edge
## that follows the curved tracks through `by`. All of the island's planting stays under bumper height
## (0.4 m, drive_through.gd LOW): a car crosses it as it crosses a lawn, so it must not look like a wall.
func _onz_border(lawn: PackedVector2Array, by: Array) -> void:
	const BY_TRACK := 1.4
	for at: Vector2 in by:
		var track := _onz_track(at)
		if track.is_empty():
			continue  # a build without the tram lines (the far copies): the hedge stands in the island's own sector
		var gaps: Array[float] = []
		var near := INF
		for q in lawn:
			var gap := INF
			for i in track.size() - 1:
				gap = minf(gap, q.distance_to(Geometry2D.get_closest_point_to_segment(q, track[i], track[i + 1])))
			gaps.append(gap)
			near = minf(near, gap)
		# the longest run of corners that keeps the lawn's own nearest distance to the track
		var edge := PackedVector2Array()
		for start in lawn.size():
			var run := PackedVector2Array()
			for i in lawn.size():
				var k := (start + i) % lawn.size()
				if gaps[k] > near + BY_TRACK:
					break
				run.append(lawn[k])
			if run.size() > edge.size():
				edge = run
		if edge.size() < 2:
			push_warning("Rondo ONZ: no lawn edge along the track at %s" % at)
			continue
		for band: Array in [[0.7, 2.7, 0.25, ONZ_FLOWER_PALE], [0.6, 1.3, 0.35, ONZ_HEDGE]]:
			for inside in Geometry2D.offset_polygon(lawn, -float(band[0]), Geometry2D.JOIN_MITER):
				for run in Geometry2D.offset_polyline(edge, float(band[1])):
					for piece in Geometry2D.intersect_polygons(inside, run):
						if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
							_drape_prism(piece, float(band[2]), (band[3] as Color).darkened(0.25), band[3])


## The mapped tracks. The landmarks' own `data` carries them in a whole-map build only; in the streamed
## city they are the sector's (map.data).
func _tram_lines() -> Array:
	return _mapped("trams")


## The mapped tram track that passes nearest to `at`, its points within the island's reach.
func _onz_track(at: Vector2) -> PackedVector2Array:
	var best := PackedVector2Array()
	var gap := 1.0
	for t: Dictionary in _tram_lines():
		var line := _pts(t["p"])
		if line[0].distance_to(ONZ_C) > 120.0:
			continue
		for q in line:
			if q.distance_to(at) < gap:
				gap = q.distance_to(at)
				best = line
	return best


## Slabs over everything of the island that is no lawn, and the rails drawn again on top of them.
func _onz_paving(lawns: Array[PackedVector2Array], island: PackedVector2Array) -> void:
	const LIFT := 0.15
	if Geometry2D.is_polygon_clockwise(island):
		island.reverse()
	# The band under the straight track first, then what is left on both sides of it: the lawns touch
	# its edges, so none ends up as a hole inside a piece (clip_polygons hands a hole back as a
	# separate ring, and the slabs once lay over the whole middle lawn).
	var n := Vector2(ONZ_AXIS.y, -ONZ_AXIS.x)
	var straight := PackedVector2Array([ONZ_AXIS_AT - ONZ_AXIS * 40.0 - n * 4.6, ONZ_AXIS_AT - ONZ_AXIS * 40.0 + n * 4.6,
			ONZ_AXIS_AT + ONZ_AXIS * 40.0 + n * 4.6, ONZ_AXIS_AT + ONZ_AXIS * 40.0 - n * 4.6])
	if Geometry2D.is_polygon_clockwise(straight):
		straight.reverse()
	for pass_: Array in [[Geometry2D.intersect_polygons(island, straight), ONZ_SLAB], [Geometry2D.clip_polygons(island, straight), ONZ_BRICK]]:
		var rest: Array[PackedVector2Array] = []
		rest.assign(pass_[0])
		for lawn in lawns:
			var next: Array[PackedVector2Array] = []
			for r in rest:
				for piece in Geometry2D.clip_polygons(r, lawn):
					if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
						next.append(piece)
			rest = next
		for r in rest:
			_drape_cap(r, LIFT, pass_[1])
	for t: Dictionary in _tram_lines():
		var line := _pts(t["p"])
		if line[0].distance_to(ONZ_C) > 120.0:
			continue
		for side: float in [-0.72, 0.72]:
			for rail in Geometry2D.intersect_polyline_with_polygon(line, island):
				for i in rail.size() - 1:
					var d := (rail[i + 1] - rail[i]).normalized()
					var o := Vector2(-d.y, d.x)
					var a := rail[i] + o * side
					var b := rail[i + 1] + o * side
					_quad(_dv(a - o * 0.09, LIFT + 0.03), _dv(b - o * 0.09, LIFT + 0.03), _dv(b + o * 0.09, LIFT + 0.03),
							_dv(a + o * 0.09, LIFT + 0.03), Vector3.UP, ONZ_RAIL)


## The chevron beds, both ways along the axis, kept a metre inside the lawns and off the cube.
func _onz_chevrons(lawns: Array[PackedVector2Array]) -> void:
	var n := Vector2(ONZ_AXIS.y, -ONZ_AXIS.x)
	var cube: PackedVector2Array = Geometry2D.offset_polygon(PackedVector2Array(ONZ_VENT), 0.8)[0]
	for set: Array in [[ONZ_ORANGE, 0.32, ONZ_FLOWER], [ONZ_DARK, 0.3, ONZ_LEAF]]:
		for shape: Array in set[0]:
			for m: float in [1.0, -1.0]:
				var bed := PackedVector2Array()
				for p: Vector2 in shape:
					bed.append(ONZ_AXIS_AT + ONZ_AXIS * (p.x * m) + n * p.y)
				if Geometry2D.is_polygon_clockwise(bed):
					bed.reverse()
				for lawn in lawns:
					for inside in Geometry2D.offset_polygon(lawn, -1.0, Geometry2D.JOIN_MITER):
						for cut in Geometry2D.intersect_polygons(bed, inside):
							for piece in Geometry2D.clip_polygons(cut, cube):
								if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
									_drape_prism(piece, float(set[1]), (set[2] as Color).darkened(0.25), set[2])


## The adverts, ten storeys tall, on the blank gables of the prefab blocks by the rondo
## (3D Tiles and street photos; the brands and the people are made up). Flat shapes, one colour each:
## ZGADNIJ ("Guess!") faces the rondo from the north, MAX MARZNIE ("Max is freezing") looks down
## al. Jana Pawła II, and the third is the radio's own. Each: [gable's ends, foot and head over the ground, its side].
const ONZ_ADVERTS := [
	[Vector2(-1738.6, -2.1), Vector2(-1717.3, -7.4), 8.0, 41.0, Vector2.UP],
	[Vector2(-1720.8, -31.9), Vector2(-1735.7, -28.0), 10.0, 46.0, Vector2.DOWN],
	[Vector2(-1721.5, 288.7), Vector2(-1705.7, 282.4), 12.0, 42.0, Vector2.DOWN],
]
const AD_SHEET := [Color("#b4b3ae"), Color("#93a9ba"), Color("#2e3a5c")]
const AD_DARK := Color("#26272a")
const AD_SKIN := Color("#c79d80")
const AD_RED := Color("#b8322c")
const AD_WHITE := Color("#ecebe6")


func _onz_adverts() -> void:
	for k in ONZ_ADVERTS.size():
		var ad: Array = ONZ_ADVERTS[k]
		var a: Vector2 = ad[0]
		var b: Vector2 = ad[1]
		var d := (b - a).normalized()
		var out := Vector2(-d.y, d.x)
		if out.dot(ad[4]) < 0.0:
			out = -out
		var wide := kit_front_out(a, b, out)
		var g: float = map.terrain_height(a.x, a.y)
		var mid := wide * 0.5
		var y0 := g + float(ad[2])
		var y1 := g + float(ad[3])
		# hung clear of the block's own drawn windows and joints
		_face += 0.55
		_kquad(0.8, wide - 0.8, y0, y1, _face + 0.25, AD_SHEET[k])
		if k == 2:
			# a kebab on its spit over a rising sun, and the station's name
			_ad_shape(mid, y0 + 17.0, 1.0, [[-5.6, 0.0], [5.6, 0.0], [4.8, 3.0], [2.8, 5.0], [0.0, 5.8], [-2.8, 5.0], [-4.8, 3.0]], Color("#e0a63a"), 0.27)
			_ad_shape(mid, y0 + 17.0, 1.0, [[-0.25, 0.0], [0.25, 0.0], [0.25, 11.6], [-0.25, 11.6]], AD_WHITE, 0.29)
			_ad_shape(mid, y0 + 17.8, 1.0, [[-1.3, 0.0], [1.3, 0.0], [2.9, 6.6], [2.4, 8.8], [-2.4, 8.8], [-2.9, 6.6]], Color("#8f5637"), 0.31)
			_ad_text("KEBAB", mid, y0 + 11.6, 3.2, AD_WHITE, 0.36)
			_ad_text("FM", mid, y0 + 7.2, 3.2, AD_WHITE, 0.36)
			_ad_text("87,3", mid, y0 + 2.2, 3.2, Color("#e0a63a"), 0.36)
			_face -= 0.55
			continue
		_ad_figure(mid, y0 + 6.0, (y1 - y0 - (10.5 if k == 0 else 7.5)) / 24.0, k == 1)
		if k == 0:
			_ad_shape(mid, y0, 1.0, [[-1.9, 5.2], [1.9, 5.2], [0.0, 2.0]], AD_RED, 0.36)
			_ad_text("?", mid, y0 + 3.2, 1.9, AD_WHITE, 0.38)
			_ad_text("ZGADNIJ", mid, y1 - 3.4, 2.1, AD_DARK, 0.36)
		else:
			_ad_text("MAX", mid, y0 + 3.6, 2.1, AD_DARK, 0.36)
			_ad_text("MARZNIE", mid, y0 + 0.9, 2.1, AD_DARK, 0.36)
		_face -= 0.55


## A fashion figure from flat shapes, 24 units of `k` m tall from `y`: a long coat, hat or scarf.
func _ad_figure(u: float, y: float, k: float, winter: bool) -> void:
	var coat := AD_WHITE if winter else AD_DARK
	_ad_shape(u, y, k, [[-1.7, 0.0], [-0.3, 0.0], [-0.4, 5.0], [-1.6, 5.0]], AD_DARK, 0.27)
	_ad_shape(u, y, k, [[0.4, 0.0], [1.8, 0.0], [1.6, 5.0], [0.5, 5.0]], AD_DARK, 0.27)
	_ad_shape(u, y, k, [[-3.4, 4.0], [3.4, 4.0], [2.1, 11.0], [3.2, 16.2], [1.4, 17.8], [-1.4, 17.8], [-3.2, 16.2], [-2.1, 11.0]], coat, 0.29)
	_ad_shape(u, y, k, [[-3.2, 16.2], [-2.1, 13.6], [-3.6, 10.4], [-2.4, 8.4], [-3.4, 8.6], [-4.9, 10.6]], coat.darkened(0.12), 0.31)
	_ad_shape(u, y, k, [[3.2, 16.2], [4.6, 9.6], [3.7, 7.4], [2.8, 8.0], [3.3, 10.0], [2.2, 13.6]], coat.darkened(0.12), 0.31)
	_ad_shape(u, y, k, [[-0.25, 4.0], [0.05, 4.0], [0.6, 17.0], [-0.6, 17.0]], coat.darkened(0.3) if winter else AD_WHITE, 0.32)
	_ad_shape(u, y, k, [[-0.7, 17.4], [0.7, 17.4], [0.7, 18.8], [-0.7, 18.8]], AD_SKIN.darkened(0.15), 0.32)
	_ad_shape(u, y, k, [[-1.0, 18.8], [0.0, 18.2], [1.0, 18.8], [1.3, 20.4], [1.0, 21.8], [-1.0, 21.8], [-1.3, 20.4]], AD_SKIN, 0.34)
	if winter:
		_ad_shape(u, y, k, [[-1.7, 17.2], [1.7, 17.2], [1.9, 18.7], [-1.9, 18.7]], AD_RED, 0.35)
		_ad_shape(u, y, k, [[0.4, 17.4], [1.5, 17.4], [1.9, 11.8], [0.9, 11.8]], AD_RED, 0.35)
		_ad_shape(u, y, k, [[-1.5, 21.0], [1.5, 21.0], [1.3, 23.0], [0.0, 23.8], [-1.3, 23.0]], AD_RED.darkened(0.15), 0.36)
	else:
		_ad_shape(u, y, k, [[-2.7, 21.2], [2.7, 21.6], [2.6, 22.0], [-2.7, 21.6]], AD_DARK, 0.36)
		_ad_shape(u, y, k, [[-1.4, 21.5], [1.4, 21.7], [1.1, 23.7], [-1.0, 23.6]], AD_DARK, 0.36)


## One flat shape of an advert, `pts` as [across, up] in units of `k` m from (u, y), `lift` off the wall.
func _ad_shape(u: float, y: float, k: float, pts: Array, col: Color, lift: float) -> void:
	var flat := PackedVector2Array()
	for p: Array in pts:
		flat.append(Vector2(u + float(p[0]) * k, y + float(p[1]) * k))
	var up := Vector3(_b.x, 0.0, _b.y)
	var at := func(p: Vector2) -> Vector3:
		var q := _w(p.x, _face + lift)
		return Vector3(q.x, p.y, q.y)
	var idx := Geometry2D.triangulate_polygon(flat)
	for i in range(0, idx.size(), 3):
		_tri(at.call(flat[idx[i]]), at.call(flat[idx[i + 1]]), at.call(flat[idx[i + 2]]), up, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


func _ad_text(text: String, u: float, y: float, h: float, col: Color, lift: float) -> void:
	var face := _face
	_face += lift
	kit_letters(text, u, y, h, col, M_STONE, true)
	_face = face


## A lift on its mapped plan (M2_LIFTS): the street lift every stop and station shares (props.gd), in
## its station's glass, its door on the end that looks away from the junction's middle `hub`.
func _m2_lift(ring: PackedVector2Array, col: Color, hub: Vector2) -> void:
	const TOP := 4.0
	var long := 0.0
	for i in ring.size():
		long = maxf(long, ring[i].distance_to(ring[(i + 1) % ring.size()]))
	var mid := Vector2.ZERO
	for p in ring:
		mid += p / ring.size()
	var front := 0
	var best := -INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var side := (b - a).normalized()
		if absf(side.dot((hub - mid).normalized())) > 0.95 or a.distance_to(b) < 0.9:
			continue
		var score := ((a + b) * 0.5 - mid).normalized().dot((mid - hub).normalized()) - a.distance_to(b) / long
		if score > best:
			best = score
			front = i
	var faces: Array = SmallBuildings.lift_faces(ring, front, _ground_under(ring), TOP, col)
	var at: PackedVector3Array = faces[0]
	var keep := _mode
	_mode = M_STONE
	for i in range(0, at.size(), 3):
		_tri(at[i], at[i + 1], at[i + 2], faces[1][i], faces[2][i], Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep
	_collide(ring)


## The car park ramp's surface between its walls (ring edges 5-0 and 1-2 are the sides): a dark slab
## with a rib across every 1.4 m (Street View: the herringbone grooves), from the top to the hood,
## each strip following the floor's slope, 3 cm over it.
func _sunk_ramp(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var w_top: Vector2 = ring[0]
	var e_top: Vector2 = ring[1]
	var e_foot: Vector2 = ring[2]
	var w_foot: Vector2 = ring[5]
	var n := 22
	var floor_at := func(v: Vector2) -> float:
		return map.sunk_level(sk, v) + 0.03
	_mode = M_STONE
	# the ramp's own surface (SUNKEN `floor`: Plac Powstańców' grey setts), else the dark ribbed slab
	var road := RAMP_ROAD
	var rib := RAMP_RIB
	if (sk.get("floor", Color(0, 0, 0, 0)) as Color).a > 0.0:
		road = sk["floor"]
		rib = (sk["floor"] as Color).darkened(0.07)
	for k in n:
		var t0 := float(k) / n
		var t1 := float(k + 1) / n
		var q := PackedVector2Array([w_top.lerp(w_foot, t0), e_top.lerp(e_foot, t0), e_top.lerp(e_foot, t1), w_top.lerp(w_foot, t1)])
		_sunk_top(q, floor_at, road if k % 2 == 0 else rib)


## Metro Centrum's big pavilion by the Palace's park (METRO_PAVILION).
func _build_metro_pavilion() -> void:
	_no_roof = true
	_glass_pavilion(METRO_PAVILION)
	_no_roof = false


## Metro Centrum's two barrels by the Palace's park (METRO_TUBES), as the Patelnia's.
func _build_metro_tubes() -> void:
	_no_roof = true
	for b: Array in METRO_TUBES:
		_glass_barrel(b)
	_no_roof = false


## Metro Centrum's big glass pavilion (METRO_PAVILION): a 1.1 m beige tiled base round a half-barrel
## vault of smoky glass on dark blue steel ribs (every ~1.5 m) with horizontal glazing bars, the
## closed south end glazed in a fan of radial bars, the north mouth open between two stubs of
## base wall over a stair going down (the M post is storefronts' prop, form "post"). Car
## collision on the outline.
func _glass_pavilion(q: Array) -> void:
	var p0: Vector2 = q[0]
	var p1: Vector2 = q[1]
	var p2: Vector2 = q[2]
	var p3: Vector2 = q[3]
	var mouth := (p0 + p1) * 0.5
	var far := (p2 + p3) * 0.5
	var length := mouth.distance_to(far)
	var up := (mouth - far) / length
	var side := Vector2(-up.y, up.x)
	var width := p0.distance_to(p1)
	var c := (mouth + far) * 0.5
	var half := length * 0.5
	var hw := width * 0.5
	var r := hw - 0.15
	var g: float = map.terrain_height(c.x, c.y)
	var y0 := g + PAV_BASE_H
	_o = c
	_a = up
	_b = side
	_collide(PackedVector2Array(q))
	# The tiled base: both long walls, the closed end, the mouth's two stubs (a 3.6 m gap between),
	# a coping over each.
	var gap := 1.8
	_mode = M_STONE
	for sv: float in [-1.0, 1.0]:
		_lbox(0.0, (hw - 0.2) * sv, half, 0.2, g - 0.05, y0, PAV_TILE, M_STONE, PAV_COPING)
		_lbox(half - 0.2, (gap + hw) * 0.5 * sv, 0.2, (hw - gap) * 0.5, g - 0.05, y0 - 0.03, PAV_TILE, M_STONE, PAV_COPING)
	_lbox(-half + 0.2, 0.0, 0.2, hw - 0.4, g - 0.05, y0 - 0.03, PAV_TILE, M_STONE, PAV_COPING)
	# The vault: half a barrel, 12 panes round, smoky glass, a pale sheen band along the crown.
	var segs := 12
	var arc: Array[Vector2] = []
	for k in segs + 1:
		var ang := PI * float(k) / float(segs)
		arc.append(Vector2(cos(ang) * r, sin(ang) * r))
	var at := func(s: float, p: Vector2) -> Vector3:
		var w := c + up * s + side * p.x
		return Vector3(w.x, y0 + p.y, w.y)
	_mode = M_PAVILION + 0.5
	for k in segs:
		var pa: Vector2 = arc[k]
		var pb: Vector2 = arc[k + 1]
		var n3: Vector3 = ((at.call(0.0, (pa + pb) * 0.5) as Vector3) - Vector3(c.x, y0, c.y)).normalized()
		var tone := PAV_GLASS.lightened(0.10) if k % 4 == 1 else PAV_GLASS
		_quad(at.call(-half, pa), at.call(half, pa), at.call(half, pb), at.call(-half, pb), n3, tone)
	# The closed south end: glass in a fan from the foot of the end wall, radial bars and a ring.
	var back := Vector3(-up.x, 0.0, -up.y)
	var hub: Vector3 = at.call(-half, Vector2.ZERO)
	for k in segs:
		_tri(hub, at.call(-half, arc[k]), at.call(-half, arc[k + 1]), back, PAV_GLASS.darkened(0.12),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# Ribs every ~1.5 m, the mouth's arch heavier.
	var n_rib := maxi(4, roundi(length / 1.5) + 1)
	for i in n_rib:
		var s := -half + length * float(i) / float(n_rib - 1)
		_barrel_rib(at, s, 0.22 if i == n_rib - 1 or i == 0 else 0.12, arc, r)
	# Horizontal glazing bars along the vault at every second vertex, on the glass.
	_mode = M_STONE
	var k_out := 1.015
	for k in range(2, segs - 1, 2):
		var pk: Vector2 = arc[k]
		var tang := Vector2(-pk.y, pk.x).normalized() * 0.05
		var nrm3: Vector3 = ((at.call(0.0, pk) as Vector3) - Vector3(c.x, y0, c.y)).normalized()
		_quad(at.call(-half, pk * k_out - tang), at.call(half, pk * k_out - tang), at.call(half, pk * k_out + tang),
				at.call(-half, pk * k_out + tang), nrm3, BARREL_RIB)
	# The fan's radial bars on the end glass (in the end plane, 0.1 m proud), and a ring half way up.
	for k in range(1, segs):
		var pk: Vector2 = arc[k]
		var perp := Vector2(-pk.y, pk.x).normalized() * 0.05
		_quad(at.call(-half - 0.04, pk * 0.12 + perp), at.call(-half - 0.04, pk + perp), at.call(-half - 0.04, pk - perp),
				at.call(-half - 0.04, pk * 0.12 - perp), back, BARREL_RIB)
	for k in segs:
		var pa: Vector2 = arc[k] * 0.55
		var pb: Vector2 = arc[k + 1] * 0.55
		var pa2: Vector2 = pa * 1.08
		var pb2: Vector2 = pb * 1.08
		_quad(at.call(-half - 0.04, pa), at.call(-half - 0.04, pb), at.call(-half - 0.04, pb2), at.call(-half - 0.04, pa2), back, BARREL_RIB)
	# Inside the mouth: the dark well and its first lighter steps going down.
	var w0 := c + up * (half - 0.6) - side * gap
	var w1 := c + up * (half - 0.6) + side * gap
	var w2 := c - up * (half - 0.6) + side * gap
	var w3 := c - up * (half - 0.6) - side * gap
	_quad(Vector3(w0.x, g + 0.03, w0.y), Vector3(w1.x, g + 0.03, w1.y), Vector3(w2.x, g + 0.03, w2.y), Vector3(w3.x, g + 0.03, w3.y),
			Vector3.UP, BARREL_WELL)
	for k in 4:
		var s := half - 0.5 - 0.45 * k
		var e0 := c + up * s - side * (gap - 0.1)
		var e1 := c + up * s + side * (gap - 0.1)
		var e2 := c + up * (s - 0.2) + side * (gap - 0.1)
		var e3 := c + up * (s - 0.2) - side * (gap - 0.1)
		_quad(Vector3(e0.x, g + 0.07, e0.y), Vector3(e1.x, g + 0.07, e1.y), Vector3(e2.x, g + 0.07, e2.y), Vector3(e3.x, g + 0.07, e3.y),
				Vector3.UP, SUNK_TREAD.darkened(0.2 + 0.12 * k))


## A stair's treads across its ring from its top `a` (the street's height) to its foot `b`
## (the floor): risers ~0.16 m, each tread level with the higher end of its strip so the sunken
## ground's slope stays under them; a darker nosing on each.
func _sunk_treads(sk: Dictionary, tread := SUNK_TREAD) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var a: Vector2 = sk["a"]
	var b: Vector2 = sk["b"]
	var length := a.distance_to(b)
	var d := (b - a) / length
	var side := Vector2(-d.y, d.x)
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	var n := maxi(3, roundi((ha - hb) / 0.16))
	for k in n:
		var s0 := length * k / n
		var s1 := length * (k + 1) / n
		var strip := PackedVector2Array([a + d * s0 - side * 40.0, a + d * s1 - side * 40.0, a + d * s1 + side * 40.0,
				a + d * s0 + side * 40.0])
		var top := lerpf(ha, hb, float(k) / n)
		for poly in Geometry2D.intersect_polygons(strip, ring):
			if Geometry2D.is_polygon_clockwise(poly):
				continue  # a hole: none in a convex strip
			_prism(poly, top - 0.4, top, tread.darkened(0.12), tread.darkened(0.04 if k % 2 == 0 else 0.0), M_STONE, M_STONE)


## One of Metro Centrum's glass barrels on the Patelnia over a stair down to the station: plan
## `q` (q0-q1 the long side, q1-q2 the mouth), a half barrel springing from 0.45 m (crown at
## the outline's 4.5 m), smoky ribbed glass, closed at the far end, open at the mouth, a dark
## well inside and a concrete sill along each side.
func _glass_barrel(q: Array) -> void:
	var q0: Vector2 = q[0]
	var q1: Vector2 = q[1]
	var q2: Vector2 = q[2]
	var q3: Vector2 = q[3]
	var length := q0.distance_to(q1)
	var up := (q1 - q0) / length
	var c := (q0 + q1 + q2 + q3) * 0.25
	var side := Vector2(-up.y, up.x)
	var width := q1.distance_to(q2)
	var r := width * 0.5 - 0.15
	var g: float = map.terrain_height(c.x, c.y)
	var y0 := g + 1.0
	var half := length * 0.5
	var segs := 9
	var arc: Array[Vector2] = []
	for k in segs + 1:
		var ang := PI * float(k) / float(segs)
		arc.append(Vector2(cos(ang) * r, sin(ang) * r))
	var at := func(s: float, p: Vector2) -> Vector3:
		var w := c + up * s + side * p.x
		return Vector3(w.x, y0 + p.y, w.y)
	_mode = M_PAVILION + 0.5
	for k in segs:
		var p0: Vector2 = arc[k]
		var p1: Vector2 = arc[k + 1]
		var n3: Vector3 = ((at.call(0.0, (p0 + p1) * 0.5) as Vector3) - Vector3(c.x, y0, c.y)).normalized()
		_quad(at.call(-half, p0), at.call(half, p0), at.call(half, p1), at.call(-half, p1), n3, BARREL_SKIN)
	var back := Vector3(-up.x, 0.0, -up.y)
	var hub: Vector3 = at.call(-half, Vector2.ZERO)
	for k in segs:
		_tri(hub, at.call(-half, arc[k]), at.call(-half, arc[k + 1]), back, BARREL_SKIN.darkened(0.08),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# Ribs every ~1.3 m (the mouth's a little heavier), steel.
	var n_rib := maxi(4, roundi(length / 1.3) + 1)
	for i in n_rib:
		var s := -half + length * float(i) / float(n_rib - 1)
		_barrel_rib(at, s, 0.22 if i == n_rib - 1 else 0.12, arc, r)
	# Sills along both sides, the dark well between them (the stair going down under the pavilions).
	_o = c
	_a = up
	_b = side
	# The low walls under the glass: pink wall tile under a pale coping (Street View, Jul 2024).
	for sx: float in [-1.0, 1.0]:
		_lbox(0.0, (r + 0.05) * sx, half, 0.14, g, y0 + 0.02, BARREL_TILE, M_STONE, BARREL_COPING)
	_mode = M_STONE
	var w0 := c + up * (half - 0.6) - side * (r - 0.2)
	var w1 := c + up * (half - 0.6) + side * (r - 0.2)
	var w2 := c - up * (half - 0.2) + side * (r - 0.2)
	var w3 := c - up * (half - 0.2) - side * (r - 0.2)
	_quad(Vector3(w0.x, g + 0.03, w0.y), Vector3(w1.x, g + 0.03, w1.y), Vector3(w2.x, g + 0.03, w2.y), Vector3(w3.x, g + 0.03, w3.y),
			Vector3.UP, BARREL_WELL)
	# The well's first steps at the mouth, lighter, so it reads as a stair going down.
	for k in 3:
		var s := half - 0.6 - 0.45 * k
		var e0 := c + up * s - side * (r - 0.25)
		var e1 := c + up * s + side * (r - 0.25)
		var e2 := c + up * (s - 0.18) + side * (r - 0.25)
		var e3 := c + up * (s - 0.18) - side * (r - 0.25)
		_quad(Vector3(e0.x, g + 0.07, e0.y), Vector3(e1.x, g + 0.07, e1.y), Vector3(e2.x, g + 0.07, e2.y), Vector3(e3.x, g + 0.07, e3.y),
				Vector3.UP, SUNK_TREAD.darkened(0.25 + 0.15 * k))
	# The escalator beside the stair (the photos: a steel escalator on the left): grey treads in
	# bands down the left half and a steel balustrade on each side of it, sloping down into the well.
	var e_in := -(r - 0.25)
	var e_out := -0.35
	var e_len := minf(half * 2.0 - 1.4, 5.0)
	for k in int(e_len / 0.3):
		var s0 := half - 0.6 - 1.5 - 0.3 * k
		if s0 - 0.2 < -half + 0.3:
			break
		var t0 := c + up * s0
		var t1 := c + up * (s0 - 0.2)
		_quad(Vector3(t0.x + side.x * e_in, g + 0.06, t0.y + side.y * e_in), Vector3(t0.x + side.x * e_out, g + 0.06, t0.y + side.y * e_out),
				Vector3(t1.x + side.x * e_out, g + 0.06, t1.y + side.y * e_out), Vector3(t1.x + side.x * e_in, g + 0.06, t1.y + side.y * e_in),
				Vector3.UP, Color("#8d9298") if k % 2 == 0 else Color("#5c6168"))
	for ex: float in [e_in, e_out]:
		var a0 := c + up * (half - 0.6) + side * ex
		var a1 := c + up * (half - 0.6 - e_len) + side * ex
		var nrm := Vector3(side.x, 0.0, side.y)
		var lo0 := Vector3(a0.x, g + 0.05, a0.y)
		var lo1 := Vector3(a1.x, g + 0.05, a1.y)
		var hi0 := Vector3(a0.x, g + 0.95, a0.y)
		_tri(lo0, lo1, hi0, nrm, Color("#3a3d42"), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_tri(lo1, lo0, hi0, -nrm, Color("#3a3d42"), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A barrel's steel rib at `s` along it, `w` wide: an annular band 0.1 m proud of the glass.
func _barrel_rib(at: Callable, s: float, w: float, arc: Array[Vector2], r: float) -> void:
	_mode = M_STONE
	var k_in := (r + 0.01) / r
	var k_out := (r + 0.11) / r
	var axis := ((at.call(s + 0.1, Vector2.ZERO) as Vector3) - (at.call(s - 0.1, Vector2.ZERO) as Vector3)).normalized()
	for k in arc.size() - 1:
		var pa: Vector2 = arc[k]
		var pb: Vector2 = arc[k + 1]
		var hub: Vector3 = at.call(s, Vector2.ZERO)
		var n_out: Vector3 = ((at.call(s, (pa + pb) * 0.5) as Vector3) - hub).normalized()
		var fa_o: Vector3 = at.call(s - w * 0.5, pa * k_out)
		var fb_o: Vector3 = at.call(s - w * 0.5, pb * k_out)
		var ba_o: Vector3 = at.call(s + w * 0.5, pa * k_out)
		var bb_o: Vector3 = at.call(s + w * 0.5, pb * k_out)
		# The face towards the mouth and the outer band (the far face is never seen past the glass).
		_quad(at.call(s + w * 0.5, pa * k_in), at.call(s + w * 0.5, pb * k_in), bb_o, ba_o, axis, BARREL_RIB)
		_quad(fa_o, fb_o, bb_o, ba_o, n_out, BARREL_RIB.lightened(0.08))


## The Rotunda's stair as a place to sit (F, 2026-11-11, his photos): tall grasses along the
## planters on its rims, and a warm LED light in every riser by the walking side (the west wall),
## lit at night. The people sitting on the steps are crowds.gd's (site `rotunda_steps`).
func _rot_stair_dress(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var a: Vector2 = sk["a"]
	var b: Vector2 = sk["b"]
	var length := a.distance_to(b)
	var d := (b - a) / length
	var side := Vector2(-d.y, d.x)
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	var n := maxi(3, roundi((ha - hb) / 0.16))
	_mode = M_LAMP
	for k in range(1, n):
		var s0 := length * k / n
		var strip := PackedVector2Array([a + d * (s0 - 0.05) - side * 40.0, a + d * (s0 + 0.05) - side * 40.0,
				a + d * (s0 + 0.05) + side * 40.0, a + d * (s0 - 0.05) + side * 40.0])
		var lo := INF
		for poly in Geometry2D.intersect_polygons(strip, ring):
			for q in poly:
				lo = minf(lo, (q - a).dot(side))
		if lo == INF:
			continue
		var top := lerpf(ha, hb, float(k) / n)
		var c0 := a + d * (s0 + 0.012) + side * (lo + 0.3)
		var c1 := c0 + side * 0.32
		_quad(Vector3(c0.x, top + 0.03, c0.y), Vector3(c1.x, top + 0.03, c1.y), Vector3(c1.x, top + 0.08, c1.y),
				Vector3(c0.x, top + 0.08, c0.y), Vector3(d.x, 0.0, d.y), ROT_STEP_LED)
	# The grasses: a crossed pair of blades every 1.2 m along the planted rims, 0.65 m out.
	_mode = M_STONE
	var nn := Vector2(-1, -1)
	var t := 0
	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		var l := p.distance_to(q)
		if l < 0.5:
			continue
		var e := (q - p) / l
		var out := Vector2(e.y, -e.x)
		if Geometry2D.is_point_in_polygon((p + q) * 0.5 + out * 0.1, ring):
			out = -out
		for j in int(l / 1.2):
			var m := p + e * (0.6 + 1.2 * j) + out * 0.65
			var f: float = map.sunk_level(sk, m - out * 0.65)
			var gy: float = _sunk_upper(m, out)
			if gy - f < 0.35:
				continue  # the stair's open top
			var col: Color = ROT_GRASS[t % ROT_GRASS.size()]
			var h := 0.7 + 0.25 * float((t * 7) % 3)
			t += 1
			for w: Vector2 in [e * 0.45, out * 0.45]:
				var w3 := Vector3(w.x, 0.0, w.y)
				var base := Vector3(m.x, gy + 0.05, m.y)
				var nrm := Vector3(-w.y, 0.0, w.x).normalized()
				_tri(base - w3, base + w3, base + Vector3(0.0, h, 0.0), nrm, col, nn, nn, nn, -1.0)
				_tri(base + w3, base - w3, base + Vector3(0.0, h, 0.0), -nrm, col.darkened(0.1), nn, nn, nn, -1.0)


## The Rotunda's lower floor at the foot of its stair: a glazed doorway across the landing 2.5 m
## past the last step, dark glass in a steel frame under a concrete lintel up to the street.
func _sunk_doorway(sk: Dictionary) -> void:
	var a: Vector2 = sk["a"]
	var b: Vector2 = sk["b"]
	var d := (b - a).normalized()
	var side := Vector2(-d.y, d.x)
	var at := b + d * 2.5
	var hits := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([at - side * 20.0, at + side * 20.0]), sk["ring"])
	if hits.is_empty() or (hits[0] as PackedVector2Array).size() < 2:
		return
	var seg: PackedVector2Array = hits[0]
	var p0 := seg[0]
	var p1 := seg[seg.size() - 1]
	var f := float(sk["hb"])
	var u := _sunk_upper(at, d)
	var n := Vector3(-d.x, 0.0, -d.y)
	_mode = M_GLASS_ROOF
	_quad(Vector3(p0.x, f, p0.y), Vector3(p1.x, f, p1.y), Vector3(p1.x, f + 2.4, p1.y), Vector3(p0.x, f + 2.4, p0.y), n, Color("#33424d"))
	_mode = M_STONE
	_quad(Vector3(p0.x, f + 2.4, p0.y), Vector3(p1.x, f + 2.4, p1.y), Vector3(p1.x, u + 0.12, p1.y), Vector3(p0.x, u + 0.12, p0.y), n, SUNK_CONCRETE)
	var mid := (p0 + p1) * 0.5
	for p: Vector2 in [p0.lerp(p1, 0.04), mid, p1.lerp(p0, 0.04)]:
		_beam(Vector3(p.x, f, p.y) - Vector3(d.x, 0.0, d.y) * 0.05, Vector3(p.x, f + 2.4, p.y) - Vector3(d.x, 0.0, d.y) * 0.05, 0.08, SUNK_RAIL, false)


## Where a sunken entry's `walk` leaves its ring (the passage's mouth under the street): a dark
## opening 2.2 m wide and 2.3 m tall on that edge, just inside the retaining face, so the walkers
## going in pass behind the face and under the street (pedestrians.gd hides them there).
func _sunk_mouth(sk: Dictionary) -> void:
	var walk: PackedVector2Array = sk["walk"]
	if walk.size() < 2:
		return
	var ring: PackedVector2Array = sk["ring"]
	var w0 := walk[walk.size() - 2]
	var w1 := walk[walk.size() - 1]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var hit: Variant = Geometry2D.segment_intersects_segment(w0, w1, a, b)
		if hit == null:
			continue
		var at: Vector2 = hit
		var d := (b - a).normalized()
		var inward := (w0 - w1).normalized()
		var f := float(map.sunk_level(sk, at))
		var p0 := at - d * 1.1 + inward * 0.03
		var p1 := at + d * 1.1 + inward * 0.03
		var n := Vector3(inward.x, 0.0, inward.y)
		_mode = M_STONE
		_quad(Vector3(p0.x, f - 0.3, p0.y), Vector3(p1.x, f - 0.3, p1.y), Vector3(p1.x, f + 2.3, p1.y), Vector3(p0.x, f + 2.3, p0.y),
				n, PASSAGE_DARK)
		# A lighter lintel band over the opening.
		_quad(Vector3(p0.x, f + 2.3, p0.y), Vector3(p1.x, f + 2.3, p1.y), Vector3(p1.x, f + 2.55, p1.y), Vector3(p0.x, f + 2.55, p0.y),
				n, PARAPET_TOP)
		return


## A steel canopy over a pavement flight (its ring): posts along both long sides every ~2.6 m on
## the parapet, a beam along each side and across every bay at 2.8 m over the street, glass in
## the lower bays only where posters hang (the green Śródmieście canopies carry ads), the roof
## left open over the top steps (a whole roof would hide the stair and its people from the
## game's camera: the frame reads as the canopy).
func _sunk_canopy(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	if ring.size() != 4:
		return
	var col := CANOPY_GREEN if str(sk["style"]) == "canopy_green" else CANOPY_DARK
	# The long sides: ring[0]-ring[1] and ring[3]-ring[2] (the top end ring[3]-ring[0]).
	var sides := [[ring[0], ring[1]], [ring[3], ring[2]]]
	var length := ring[0].distance_to(ring[1])
	var n := maxi(2, roundi(length / 2.6))
	var top: float = map._grid_height(ring[0].x, ring[0].y)
	for sd: Array in sides:
		var a: Vector2 = sd[0]
		var b: Vector2 = sd[1]
		var d := (b - a) / length
		var y := top + 2.8
		for k in n + 1:
			var p := a + d * (length * k / n)
			var g: float = map._grid_height(p.x, p.y)
			_beam(Vector3(p.x, g + 0.9, p.y), Vector3(p.x, y, p.y), 0.1, col, false)
		_beam(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 0.14, col, false)
	for k in n + 1:
		var t := float(k) / n
		var p := ring[0].lerp(ring[1], t)
		var q := ring[3].lerp(ring[2], t)
		_beam(Vector3(p.x, top + 2.8, p.y), Vector3(q.x, top + 2.8, q.y), 0.08, col, false)
	# Posters behind glass in the two middle bays of both long sides (green canopies only).
	if str(sk["style"]) != "canopy_green":
		return
	# The sheet roof over the deep part of the flight (street photos, May 2026); the top steps stay
	# open, so the camera still sees people come up and go down.
	var up := ring[0].distance_to(sk["a"]) < ring[1].distance_to(sk["a"])
	var t0 := 0.4 if up else -0.02
	var t1 := 1.02 if up else 0.6
	var roof := PackedVector2Array([ring[0].lerp(ring[1], t0), ring[0].lerp(ring[1], t1), ring[3].lerp(ring[2], t1), ring[3].lerp(ring[2], t0)])
	_prism(roof, top + 2.9, top + 3.15, col.darkened(0.1), col.lightened(0.05), M_STONE, M_STONE)
	var c := 0
	for sd: Array in sides:
		var a: Vector2 = sd[0]
		var b: Vector2 = sd[1]
		var d := (b - a) / length
		var out := Vector2(d.y, -d.x)
		var mid := (ring[0] + ring[1] + ring[2] + ring[3]) * 0.25
		if out.dot(a - mid) < 0.0:
			out = -out
		for k: int in [n / 2 - 1, n / 2]:
			if k < 0 or k >= n:
				continue
			var p0 := a + d * (length * k / n + 0.25) + out * 0.02
			var p1 := a + d * (length * (k + 1) / n - 0.25) + out * 0.02
			var g: float = map._grid_height(p0.x, p0.y)
			var nn := Vector3(out.x, 0.0, out.y)
			_mode = M_STONE
			_quad(Vector3(p0.x, g + 0.9, p0.y), Vector3(p1.x, g + 0.9, p1.y), Vector3(p1.x, g + 2.6, p1.y), Vector3(p0.x, g + 2.6, p0.y),
					nn, POSTERS[c % POSTERS.size()])
			_quad(Vector3(p1.x, g + 0.9, p1.y), Vector3(p0.x, g + 0.9, p0.y), Vector3(p0.x, g + 2.6, p0.y), Vector3(p1.x, g + 2.6, p1.y),
					-nn, CANOPY_GLASS)
			c += 1


# --- Muzeum Sztuki Nowoczesnej ------------------------------------------------------------

## The Museum of Modern Art (Thomas Phifer, 2024), first scene item 1, built to its spec
## docs/landmarks/specs/msn.md (v2, 2026-11-26, from Street View 2024/2026 and photos of the
## finished building): two stacked white boxes, the upper one overhanging the lower by 0.4 m over
## a shadowed seam that is glazed only in a few long ribbon runs, the lower box floating on a
## glazed ground floor behind deep white piers, a few large deliberate windows set into the white
## (the deep city-room cut-out on Marszałkowska, the wide window and the tall entrance cut towards
## the Palace), glass fields and service lanes across the flat roof. Its plan frame: u along the long side (north end,
## Świętokrzyska, at u < 0), +v towards the Palace, -v Marszałkowska.
const MSN := Vector2(-1022.4, 100.15)
const MSN_AXIS := Vector2(0.3445, 0.9388)
const MSN_HU := 51.85          # the upper box's half length and half width (the outline)
const MSN_HV := 19.9
const MSN_LOWER_IN := 0.4      # the lower box sits this far in under the upper one
const MSN_SEAM_IN := 0.8       # and the seam between them this far
const MSN_CORE := Vector2(45.8, 13.95)  # the glazed ground floor's half plan
const MSN_BASE := 3.5          # the soffit (photos: the ground floor is 3-3.5 m, people for scale)
const MSN_SEAM := Vector2(12.5, 13.6)  # the lower box's top and the upper box's bottom (F's dusk photo, 2026-11-26)
const MSN_H := 26.0
## The fins' centres (u) on the Marszałkowska face (v -17.4) and the Plac Defilad face (v +17.35).
const MSN_FINS_EAST := [-50.4, -39.4, -26.4, -18.4, -10.4, 0.4, 7.4, 15.3, 26.4, 33.8, 40.8, 50.4]
const MSN_FINS_WEST := [-50.4, -39.5, -32.5, -26.5, -18.5, -10.6, 0.4, 7.3, 15.2, 26.2, 33.7, 40.7, 50.3]
## The ends' fins, turned along u: [u, v].
const MSN_FINS_END := [[-49.4, 3.95], [-49.4, -8.5], [49.4, 6.3], [49.4, -8.55]]
## Finished roof from the GUGiK ortho. Pale service lanes run between banks of glass.
## Rect2 is [u0, v0, length, width]. The two dark light wells are [u, v, half side].
const MSN_ROOF_PANELS := [
	Rect2(-50.0, -5.5, 21.5, 23.0),
	Rect2(-43.5, -17.8, 15.3, 11.2),
	Rect2(-27.0, 7.1, 18.5, 10.5),
	Rect2(-24.5, -17.8, 15.0, 16.1),
	Rect2(18.0, 5.5, 15.8, 12.3),
	Rect2(35.1, 5.5, 15.0, 12.3),
	Rect2(17.7, -17.8, 8.1, 14.6),
	Rect2(27.1, -17.8, 15.2, 14.6),
]
const MSN_WELLS := [Vector3(5.0, 5.3, 4.0), Vector3(31.5, 0.7, 3.4)]
## The openings, spec section 3: [face, along0, along1, y0, y1, depth, part, bays]. Face: "-v"
## Marszałkowska, "+v" Plac Defilad, "+u" the south end, "-u" the north end; part "up" for the
## upper box's wall, "low" for the lower box's (0.4 m further in). along is u on the long faces,
## v on the ends. Every window is set into the wall (deep reveals: the building's look).
const MSN_OPENINGS := [
	["-v", -4.2, 9.8, 15.7, 20.9, 3.0, "up", 6],      # loggia: the city room on Marszałkowska
	["-v", -33.4, -30.3, 15.5, 19.5, 0.4, "up", 2],   # win_mn
	["-v", -7.7, -0.3, 6.8, 9.7, 0.4, "low", 3],      # low_mc
	["-v", 16.0, 23.4, 6.8, 9.7, 0.4, "low", 3],      # low_ms
	["-v", -32.4, -30.3, 6.8, 9.0, 0.4, "low", 1],    # low_mn
	["+v", -9.0, 9.0, 15.2, 20.8, 0.4, "up", 7],      # w1: the wide window towards the Palace
	["+v", 14.0, 23.0, 3.5, 10.5, 3.0, "low", 4],     # entry: the tall entrance cut
	["+v", -9.0, 3.0, 6.8, 9.7, 0.4, "low", 5],       # low_pc
	["+v", -27.0, -24.5, 7.3, 9.5, 0.4, "low", 1],    # low_pn
	["+u", -7.5, -1.5, 15.3, 20.5, 0.4, "up", 4],     # win_s
	["+u", -3.3, -1.5, 6.3, 10.4, 0.4, "low", 1],     # low_s
	["-u", -15.0, -9.0, 15.6, 22.0, 0.4, "up", 0],    # w4 (F's night photo)
	["-u", -14.0, -11.5, 6.8, 9.3, 0.4, "low", 0],    # w5 (F's night photo)
]
## The ribbon windows in the seam: [face, u0, u1, bays], 12.6 to 13.5 m.
const MSN_RIBBONS := [["-v", 18.0, 51.0, 10], ["-v", -45.5, -0.5, 14], ["+v", -43.0, -31.0, 4], ["+v", 20.0, 49.0, 9]]
## The south end's east part stands proud and higher (3.jpg, 4.jpg): u0, u1, v0, v1, top.
const MSN_PANEL := [51.85, 52.25, -19.9, -7.9, 27.4]
## The roofline steps (3.jpg, 4.jpg; F's dusk photo shows the Marszałkowska edge flat): the south part of the box stands
## about a metre higher, as upstands on the roof edge [u0, u1, v0, v1] up to MSN_STEP.
const MSN_STEP := 27.1
const MSN_UPSTANDS := [[8.0, 51.85, 19.5, 19.9], [51.45, 51.85, -7.9, 19.5]]
## The north-west corner block (OSM: u -64.3..-53.8, v 16.5..27, 26 m on an 8 m base).
const MSN_CORNER_U := -64.3
const MSN_CORNER_V := Vector2(16.5, 27.0)
## The night look (F's night photos, 2026-11-26): the white walls are floodlit (a lit wall,
## M_MEMBRANE + 0.5), the gallery roof stays dark with a few panels faintly lit (building.gdshader
## glass_roof, param 0.75), the light wells glow dimly; the windows and ribbons glow warm.
const MSN_LIT := M_MEMBRANE + 0.5
const MSN_ROOF_GLASS := M_GLASS_ROOF + 0.75
const MSN_WELL_GLASS := M_MEMBRANE
const MSN_WHITE := Color("#ebe9e3")
const MSN_SEAM_WHITE := Color("#c9c8c2")
const MSN_ROOF := Color("#d9d8d2")
const MSN_LOBBY := Color("#a9c3cd")
const MSN_RIBBON := Color("#526872")
const MSN_WINDOW := Color("#8fa9b6")
const MSN_SKY_GLASS := Color("#b8c7cb")
const MSN_SKYLIGHT := Color("#4d7387")
const MSN_FRAME := Color("#4f5e61")


func _find_msn() -> void:
	var outline := _landmark("Muzeum Sztuki Nowoczesnej")
	if outline.size() < 3:
		return
	# Grown a metre so the fins and the mapped parts on the edge go with it.
	var grown := Geometry2D.offset_polygon(outline, 1.0, Geometry2D.JOIN_MITER)
	_o = MSN
	_a = MSN_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var corner := _rect((MSN_CORNER_U - MSN_HU) * 0.5, (MSN_CORNER_V.x + MSN_CORNER_V.y) * 0.5,
			(MSN_HU + MSN_CORNER_U) * -0.5 + 1.0, (MSN_CORNER_V.y - MSN_CORNER_V.x) * 0.5 + 1.0)
	_add_site("msn", [grown[0] if not grown.is_empty() else outline, corner])


func _build_msn(_site: Dictionary) -> void:
	_o = MSN
	_a = MSN_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var box := _rect(0.0, 0.0, MSN_HU, MSN_HV)
	_g = _ground_under(box)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The openings first, so the box walls drawn after them are cut round them.
	for o: Array in MSN_OPENINGS:
		var inset := MSN_LOWER_IN if o[6] == "low" else 0.0
		_msn_recess(o[0], inset, o[1], o[2], g + o[3], g + o[4], o[5], o[7])
	for r: Array in MSN_RIBBONS:
		var s := -1.0 if r[0] == "-v" else 1.0
		var v := s * (MSN_HV - MSN_SEAM_IN)
		_msn_glazing(_w(r[1], v), _w(r[2], v), _b * s,
				g + MSN_SEAM.x + 0.1, g + MSN_SEAM.y - 0.1, r[3], MSN_RIBBON, 0.03)
	# corner: the full-height block standing out at the north-west corner (OSM's part at
	# (-1062, 54), closed up to the box), solid to the ground, a glazed top a metre under the roof.
	var corner := PackedVector2Array([_w(MSN_CORNER_U, MSN_CORNER_V.x), _w(-MSN_HU, MSN_CORNER_V.x),
			_w(-MSN_HU, MSN_CORNER_V.y), _w(MSN_CORNER_U, MSN_CORNER_V.y)])
	_prism(corner, g - 0.4, g + MSN_H - 1.0, MSN_WHITE, MSN_SKY_GLASS, MSN_LIT, M_GLASS_ROOF)
	# core: the glazed lobby, lit warm at night.
	_prism(_rect(0.0, 0.0, MSN_CORE.x, MSN_CORE.y), g - 0.4, g + MSN_BASE, MSN_LOBBY, none, M_PAVILION)
	# fins
	for u: float in MSN_FINS_EAST:
		_prism(_rect(u, -17.4, 0.5, 1.5), g - 0.4, g + MSN_BASE, MSN_WHITE, none, MSN_LIT)
	for u: float in MSN_FINS_WEST:
		_prism(_rect(u, 17.35, 0.5, 1.5), g - 0.4, g + MSN_BASE, MSN_WHITE, none, MSN_LIT)
	for f: Array in MSN_FINS_END:
		_prism(_rect(f[0], f[1], 1.5, 0.5), g - 0.4, g + MSN_BASE, MSN_WHITE, none, MSN_LIT)
	_mode = MSN_LIT
	var lu := MSN_HU - MSN_LOWER_IN
	var lv := MSN_HV - MSN_LOWER_IN
	var su := MSN_HU - MSN_SEAM_IN
	var sv := MSN_HV - MSN_SEAM_IN
	# soffit
	_msn_ring(lu, lv, MSN_CORE.x, MSN_CORE.y, g + MSN_BASE, Vector3.DOWN, MSN_WHITE.darkened(0.12))
	_mode = M_STONE
	# lower
	_prism(_rect(0.0, 0.0, lu, lv), g + MSN_BASE, g + MSN_SEAM.x, MSN_WHITE, none, MSN_LIT)
	# ledge, seam, under: the lower box's top, the shadowed band, the upper box's overhang.
	_msn_ring(lu, lv, su, sv, g + MSN_SEAM.x, Vector3.UP, MSN_WHITE)
	_prism(_rect(0.0, 0.0, su, sv), g + MSN_SEAM.x, g + MSN_SEAM.y, MSN_SEAM_WHITE, none, M_STONE)
	_msn_ring(MSN_HU, MSN_HV, su, sv, g + MSN_SEAM.y, Vector3.DOWN, MSN_WHITE.darkened(0.15))
	# upper
	_prism(box, g + MSN_SEAM.y, g + MSN_H, MSN_WHITE, none, MSN_LIT)
	# panel: the south end's proud, higher east part.
	_prism(_lpoly([[MSN_PANEL[0], MSN_PANEL[2]], [MSN_PANEL[1], MSN_PANEL[2]], [MSN_PANEL[1], MSN_PANEL[3]],
			[MSN_PANEL[0], MSN_PANEL[3]]]), g + MSN_SEAM.y, g + MSN_PANEL[4], MSN_WHITE, MSN_ROOF, MSN_LIT, M_STONE)
	_msn_roof(box, g + MSN_H)
	# upstands: the roofline's step up over the south part.
	for r: Array in MSN_UPSTANDS:
		_prism(_lpoly([[r[0], r[2]], [r[1], r[2]], [r[1], r[3]], [r[0], r[3]]]), g + MSN_H, g + MSN_STEP, MSN_WHITE, MSN_ROOF,
				MSN_LIT, M_STONE)
	_collide(box)


## The pale deck is continuous under the separate skylight banks and the two darker wells.
func _msn_roof(box: PackedVector2Array, y: float) -> void:
	_mode = M_STONE
	_cap(box, y, MSN_ROOF)
	_mode = MSN_ROOF_GLASS
	for panel: Rect2 in MSN_ROOF_PANELS:
		_cap(_lrect(panel), y + 0.06, MSN_SKY_GLASS)
	for well: Vector3 in MSN_WELLS:
		_prism(_rect(well.x, well.y, well.z, well.z), y, y + 0.30, PAL_ALUMINIUM,
				PAL_ALUMINIUM, M_STONE, M_STONE)
		_mode = MSN_WELL_GLASS
		_cap(_rect(well.x, well.y, well.z - 0.32, well.z - 0.32), y + 0.36, MSN_SKYLIGHT)
	_mode = M_STONE
	_lbox(-12.2, 2.2, 3.1, 1.65, y, y + 0.75, PAL_ROOF_PALE)
	for u: float in [-13.7, -10.7]:
		var centre := _w(u, 2.2)
		_prism(_circle(centre, 1.15, 8), y + 0.75, y + 1.02,
				PAL_ALUMINIUM, PAL_DARK_STEEL, M_STONE, M_STONE)
	_lbox(-12.2, 4.8, 2.8, 0.85, y, y + 0.48, PAL_ALUMINIUM)


## Fit the kit to each opening's back plane, then restore the museum's plan frame.
func _msn_glazing(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float,
		bays: int, glass: Color, proud: float) -> void:
	var width := kit_front_out(a, b, out)
	kit_face(proud)
	kit_curtain_grid(0.0, width, [y0, y1], bays, glass, MSN_FRAME,
			[], M_PAVILION, 0.25, 0.25, true, M_PAVILION, 0.03)
	_o = MSN
	_a = MSN_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)


## One window or cut set `depth` into a face of the museum (spec section 3): the opening goes into
## _walls undrawn, so the box's wall drawn after it is cut round it; then the glass at the back
## (lit warm at night), the two reveals, the sill and the head. `inset` is how far the face itself
## sits in from the outline (the lower box: 0.4 m). On the long faces s0..s1 run along u, on the
## ends along v.
func _msn_recess(face: String, inset: float, s0: float, s1: float, y0: float, y1: float,
		depth: float, bays: int) -> void:
	var sg := -1.0 if face.begins_with("-") else 1.0
	var on_u := face.ends_with("u")
	var plane := sg * ((MSN_HU if on_u else MSN_HV) - inset)
	var n := (_a if on_u else _b) * sg
	var along := _b if on_u else _a
	var at := func(s: float, d: float) -> Vector2:
		return _w(plane - sg * d, s) if on_u else _w(s, plane - sg * d)
	var o0: Vector2 = at.call(s0, 0.0)
	var o1: Vector2 = at.call(s1, 0.0)
	var i0: Vector2 = at.call(s0, depth)
	var i1: Vector2 = at.call(s1, depth)
	_walls.append(PackedFloat32Array([o0.x, o0.y, o1.x, o1.y, y0, y1, n.x, n.y]))
	if bays > 0:
		_msn_glazing(i0, i1, n, y0, y1, bays, MSN_WINDOW, -0.03)
	else:
		_mode = M_PAVILION
		_wall(i0, i1, y0, y1, n, MSN_WINDOW)
	_mode = M_STONE
	_wall(o0, i0, y0, y1, along, MSN_WHITE.darkened(0.1))
	_wall(i1, o1, y0, y1, -along, MSN_WHITE.darkened(0.18))
	_quad(Vector3(o0.x, y0, o0.y), Vector3(o1.x, y0, o1.y), Vector3(i1.x, y0, i1.y), Vector3(i0.x, y0, i0.y), Vector3.UP, MSN_WHITE)
	_quad(Vector3(o0.x, y1, o0.y), Vector3(o1.x, y1, o1.y), Vector3(i1.x, y1, i1.y), Vector3(i0.x, y1, i0.y), Vector3.DOWN,
			MSN_WHITE.darkened(0.25))


## A flat ring in the museum's frame between the half plans (hu, hv) and (iu, iv) at y, facing
## `n` (up for a ledge, down for a soffit): four quads.
func _msn_ring(hu: float, hv: float, iu: float, iv: float, y: float, n: Vector3, col: Color) -> void:
	for r: Array in [[-hu, -hv, -iu, hv], [iu, -hv, hu, hv], [-iu, -hv, iu, -iv], [-iu, iv, iu, hv]]:
		var p0 := _w(r[0], r[1])
		var p1 := _w(r[2], r[1])
		var p2 := _w(r[2], r[3])
		var p3 := _w(r[0], r[3])
		_quad(Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), Vector3(p3.x, y, p3.y), n, col)


# --- Domy Towarowe Centrum (the Eastern Wall) ----------------------------------------------

## First scene item 3 (spec docs/landmarks/specs/dtc.md, 2026-10-31): the three glass department
## stores on Marszałkowska's east side, right of the car at the start (Junior beside it, Sawa and
## Wars behind), built from their OpenStreetMap parts: the recessed glazed shop floor (mh 0,
## 5.5 m, its mapped piers), the cantilevered curtain-wall box over it (5.5 to 17.5 m, the
## landmark's outline), an aluminium fascia at the slab and a cornice at the roof, a set-back top
## storey, and each store's name on the roof as a lit parody sign facing the street.
const DTC := [{"osm": "Junior", "sign": "JUNIOREK"}, {"osm": "Sawa", "sign": "SAWKA"}, {"osm": "Wars", "sign": "WARSIK"}]
const DTC_BASE := 5.5        # the shop floor's top (OSM part h 5.5)
const DTC_FASCIA := 0.8      # the slab edge over the shop windows
const DTC_BODY := 17.5       # the curtain wall's top (OSM part h 17.5)
const DTC_CORNICE := 0.9   # the light band along the roof edge (F's aerials and street photos)
const DTC_TOP := 3.6         # the top storey (OSM parts 17.5 to 20.5)
const DTC_TOP_IN := 1.6      # and how far it stands back from the long sides (F's photos 2026-11-15: the crown nearly sits on the cornice)
const DTC_TOP_END := 3.0     # and from the ends (F's photos 2026-11-15: the louvres run almost to the corner)
const DTC_TOP_ROUND := 3.5   # the crown's rounded corners (the corner by the Half Price banner)
const DTC_RECESS := 4.5      # the shop floor's set-back under the cantilever (photos: 4-5 m)
## Down Marszałkowska (south-south-east) from the stores: the game's camera looks up the street,
## so the stores' south ends face it.
const DTC_SOUTH := Vector2(0.349, 0.937)
const ChainCatalogue := preload("res://scripts/chain_catalogue.gd")
const DTC_JOINERY := Color("#303638")  ## dark aluminium under the white cantilever
const DTC_SHOP := Color("#6e7f84")      # the dark shop windows deep under the cantilever, lit warm at night
const DTC_PIER := Color("#cfc9c0")
const DTC_SIGN_HEAD := Color("#8f8a82")
## Amber shop glass: the warm white one (0.90625) burned out to white at night behind the figures.
const DTC_WARM_GLASS := M_PAVILION + 0.875
const DTC_GLASS := Color("#a6bdb4")     # the curtain wall: frosted pale green-grey panels (F's photos 2026-11-15)
const DTC_ALU := Color("#c9cdcf")       # fascia, cornice, soffit: light aluminium
const DTC_SLAT := Color("#a47a4c")      # the top storey's timber slats (F's aerial 2026-12-01)
const DTC_ROOF := Color("#5a6064")      # the main roof
const DTC_TOP_ROOF := Color("#5d6468")  # the top storey's roof
const DTC_SOFFIT := Color("#eceeea")    # the arcade's white slatted ceiling (F's photo of the pasaż)
const DTC_SKY := Color("#cfd8dc")       # the roof lights, lit at night
const DTC_SIGN := Color(1.0, 0.86, 0.55)
## The stores' shops and ads (printed banners on the curtain walls, lit shop fronts under the
## cantilever, the furniture outside) come from data/eastern_wall_shops.json, as the stores are
## now (2026-11: UNIKAT where Zara was, LUKA's bakery, the four-floor TAK MAKS, the two-storey
## FROGS XXL on H&M's corner): these shops change often, so they are swapped there, not here.
const DTC_SHOPS_FILE := "res://data/eastern_wall_shops.json"
## The street face (Marszałkowska), the back, the far end: the faces the file names.
const DTC_EAST := Vector2(0.937, -0.349)


## What stands on each store's roof, read off the 3D Tiles' top and oblique views (2026-12-24; the
## stores' roofs fill a third of the game's very first picture): [kind, metres from the north end,
## metres in from Marszałkowska's face, half length, half width, height], see `_roof_rows`.
const DTC_ROOF_ROWS := {
	"Junior": [
		["well", 6.0, 13.0, 1.9, 5.2, 1.1], ["pale", 9.6, 15.8, 1.3, 0.35, 0.8],
		["seam", 16.0, 9.4, 0.14, 4.4, 0.07], ["seam", 23.5, 9.4, 0.14, 4.4, 0.07], ["seam", 31.0, 9.4, 0.14, 4.4, 0.07],
		["seam", 38.5, 9.4, 0.14, 4.4, 0.07], ["seam", 46.0, 9.4, 0.14, 4.4, 0.07], ["seam", 53.5, 9.4, 0.14, 4.4, 0.07],
		["pale", 35.0, 16.4, 23.0, 0.3, 0.7], ["seam", 40.0, 4.9, 34.0, 0.16, 0.08],
		["patch", 43.0, 20.4, 6.0, 2.6, 0.08], ["pale", 36.4, 20.4, 0.3, 3.0, 0.6],
		["patch", 56.0, 20.6, 4.6, 2.2, 0.08], ["pale", 51.0, 20.2, 0.35, 3.0, 0.9], ["pale", 56.0, 17.9, 5.0, 0.35, 0.9],
		["box", 66.0, 12.0, 3.2, 5.6, 1.7], ["well", 66.0, 20.2, 2.8, 2.0, 2.1], ["pale", 65.0, 8.6, 1.4, 1.2, 2.5],
		["fans", 71.4, 13.0, 1.1, 7.2, 1.7], ["pale", 73.6, 13.0, 0.35, 8.4, 1.3], ["box", 75.2, 21.4, 1.8, 1.7, 2.7],
		["seam", 79.0, 10.0, 0.14, 5.0, 0.07], ["seam", 86.0, 10.0, 0.14, 5.0, 0.07],
		["pale", 82.0, 17.2, 6.4, 0.3, 0.7], ["patch", 84.0, 20.6, 5.0, 2.2, 0.08],
		["box", 67.0, 2.7, 1.0, 0.5, 0.9], ["box", 69.6, 2.7, 0.7, 0.5, 1.3]],
	"Sawa": [
		["well", 8.0, 15.0, 2.2, 5.0, 1.1], ["pale", 44.0, 21.0, 30.0, 0.35, 0.8], ["seam", 50.0, 5.2, 42.0, 0.16, 0.08],
		["fans", 18.0, 24.0, 5.6, 1.2, 1.7], ["fans", 32.0, 24.0, 5.6, 1.2, 1.7], ["box", 42.0, 24.2, 2.4, 1.6, 2.6],
		["pale", 24.0, 10.0, 0.3, 4.4, 0.7], ["seam", 34.0, 10.0, 0.14, 4.4, 0.07], ["seam", 44.0, 10.0, 0.14, 4.4, 0.07],
		["well", 54.0, 12.0, 3.4, 3.6, 1.6], ["pale", 59.4, 12.0, 1.2, 1.4, 2.3], ["fans", 60.0, 24.0, 6.6, 1.2, 1.7],
		["seam", 68.0, 10.0, 0.14, 4.4, 0.07], ["seam", 78.0, 10.0, 0.14, 4.4, 0.07], ["patch", 80.0, 23.6, 7.0, 2.4, 0.08],
		["box", 92.0, 20.0, 2.4, 3.6, 1.9], ["pale", 92.0, 11.0, 0.35, 4.6, 0.8]],
	"Wars": [
		["fans", 14.0, 27.0, 5.6, 1.2, 1.7], ["fans", 28.0, 27.0, 5.6, 1.2, 1.7], ["pale", 36.0, 23.6, 28.0, 0.35, 0.8],
		["well", 40.0, 12.0, 3.0, 3.6, 1.5], ["box", 46.0, 27.0, 2.4, 1.8, 2.6], ["seam", 40.0, 5.2, 34.0, 0.16, 0.08],
		["box", 62.0, 27.0, 3.0, 2.0, 1.9]],
}


## The file's shops, ads and passage fronts by OSM store name. Empty when it is missing.
static func dtc_shops() -> Dictionary:
	var f := FileAccess.get_file_as_string(DTC_SHOPS_FILE)
	var json: Variant = JSON.parse_string(f) if f != "" else null
	if json is Dictionary and (json as Dictionary).get("stores") is Dictionary:
		return json["stores"]
	return {}


static func _dtc_dir(face: String) -> Vector2:
	match face:
		"south":
			return DTC_SOUTH
		"north":
			return -DTC_SOUTH
		"east":
			return DTC_EAST
	return -DTC_EAST


func _find_dtc() -> void:
	if _landmark("Sawa").size() >= 3:
		_sawa_warm_words()
	var pitch := FirstScene.KEBAB_PITCH
	var radius := FirstScene.KEBAB_PITCH_RADIUS
	# Circumscribe the clearance circle so the polygon also covers its edge.
	var clear := _circle(pitch, radius / cos(PI / 24.0), 24)
	var plot := [clear, _box_of([clear])]
	tree_free.append([pitch, radius])
	parked_free.append(plot)
	prop_free.append(plot)
	var zone: Array[PackedVector2Array] = []
	var pavement := FirstScene.sawa_pavement()
	var paving_plot := [pavement, _box_of([pavement])]
	tree_free.append([pavement, 0.0, paving_plot[1]])
	prop_free.append(paving_plot)
	var median := FirstScene.sawa_median()
	tree_free.append([median, 0.0, _box_of([median])])
	for d: Dictionary in DTC:
		var outline := _landmark(d["osm"])
		if outline.size() < 3:
			continue
		var grown := Geometry2D.offset_polygon(outline, 1.0, Geometry2D.JOIN_MITER)
		zone.append(grown[0] if not grown.is_empty() else outline)
	# F 2026-12-01: the map's unnamed parts in the gaps between the stores (the Wars-Sawa link
	# tagged 17.5 m) drew as a green tenement; the glazed links (_dtc_link) stand there instead.
	var all := PackedVector2Array()
	for z: PackedVector2Array in zone:
		all.append_array(z)
	var hull := Geometry2D.convex_hull(all)
	if hull.size() >= 3:
		for part in _parts_in(hull, func(b: Dictionary) -> bool: return str(b["name"]) == "" and str(b["c"]).to_upper() in ["#78B3A1", "#B2E1C7"]):
			var q := _pts(part["p"])
			var g2 := Geometry2D.offset_polygon(q, 0.5, Geometry2D.JOIN_MITER)
			zone.append(g2[0] if not g2.is_empty() else q)
	_add_site("dtc", zone)


func _build_dtc(_site: Dictionary) -> void:
	var none := Color(0, 0, 0, 0)
	var skin := M_SKIN + float(S_EASTWALL) / 16.0
	var shops := dtc_shops()
	var masses: Array[Dictionary] = []
	var campaigns := SawaAds.Tile.new()
	for d: Dictionary in DTC:
		var outline := _landmark(d["osm"])
		if outline.size() < 3:
			continue
		_g = _ground_under(outline)
		var g := _g
		if d["osm"] != "Sawa":
			ad_wall_ground[d["osm"]] = g
		masses.append({"outline": outline, "g": g})
		# shop: the dark glazed ground floor, its mapped outline (the piers are its jogs) kept at
		# least DTC_RECESS in from the edge (the photo check: 4-5 m under the cantilever).
		var mapped := PackedVector2Array()
		for part in _parts_in(outline, func(b: Dictionary) -> bool: return float(b["mh"]) < 0.5 and float(b["h"]) < DTC_BASE + 1.0):
			var q := _pts(part["p"])
			if _area(q) > _area(mapped):
				mapped = q
		var drawn := Geometry2D.offset_polygon(outline, -DTC_RECESS, Geometry2D.JOIN_MITER)
		var shop: PackedVector2Array = drawn[0] if not drawn.is_empty() else outline
		if _area(mapped) > _area(outline) * 0.5:
			var both := _largest(Geometry2D.intersect_polygons(mapped, shop))
			if _area(both) > _area(shop) * 0.6:
				shop = both
		var store: Dictionary = shops.get(str(d["osm"]), {})
		if d["osm"] == "Sawa":
			_sawa_build(outline, shop, g, store, campaigns)
			_dtc_sign(outline, str(d["sign"]), g + DTC_BODY)
			continue
		# body: the fascia over the shops, the curtain wall, the cornice and the roof.
		_prism(outline, g + DTC_BASE, g + DTC_BASE + DTC_FASCIA, DTC_ALU, none, M_STONE)
		_prism(outline, g + DTC_BASE + DTC_FASCIA, g + DTC_BODY - DTC_CORNICE, DTC_GLASS, none, skin)
		_prism(outline, g + DTC_BODY - DTC_CORNICE, g + DTC_BODY, DTC_ALU, DTC_ROOF, M_STONE, M_STONE)
		# The aerial reads the pale cornice as a low parapet above the dark roof, not merely as
		# the top curtain-wall band. Sedum and roof furniture remain below its 0.55 m rim.
		_prism(outline, g + DTC_BODY, g + DTC_BODY + 0.55, DTC_ALU, none, M_STONE)
		# F 2026-12-01: the stepped service boxes along the backs were Codex's guess, not on the photos.
		# soffit: the cantilever's light aluminium underside round the shop floor.
		_mode = M_STONE
		_soffit(outline, g + DTC_BASE, DTC_SOFFIT)
		_dtc_ceiling(outline, shop, g)
		# top: localized raised crowns, rather than one bronze band along every store.
		var top := _dtc_top(outline, str(d["osm"]))
		if top.size() >= 3:
			_dtc_crown(top, g + DTC_BODY)
		_dtc_roof(outline, top, g + DTC_BODY, str(d["osm"]))
		_dtc_banners(outline, top, g, store.get("banners", []))
		_dtc_fronts(outline, shop, g, store.get("fronts", []), str(d["osm"]))
		_dtc_rear(outline, shop, g, store, d["osm"] == "Wars")
		_dtc_props(outline, g, store.get("props", []))
		_dtc_green(outline, g, store.get("roof_green", []))
		_dtc_sign(outline, str(d["sign"]), g + DTC_BODY)
		if d["osm"] == "Junior":
			_dtc_cube(outline, g)
			_dtc_corner_box(outline, g + DTC_BODY)
	# One glazed bridge, between Sawa and Wars, where the map has it. Junior and Sawa stand apart:
	# the street between them is open in the photos of 2022 and 2024 and the map's footpaths cross
	# it (until 31 Dec 2026 a drawn glass wall with no collider closed it in the first view of play).
	if masses.size() == 3:
		var wars: Dictionary = shops.get("Wars", {})
		_dtc_link(masses[1]["outline"], float(masses[1]["g"]), masses[2]["outline"], float(masses[2]["g"]),
				wars.get("east_link", {}), shops.get("Sawa", {}).get("west_link", {}), campaigns)
	if not campaigns.verts.is_empty() and st.get("none") != true:
		if map.has_method("add_sawa_campaign"):
			map.add_sawa_campaign(campaigns.mesh())
		else:
			# Geometry checks record the very same poster faces and UVs as the ad mesh.
			_mode = M_STONE
			for i in range(0, campaigns.verts.size(), 3):
				_tri(campaigns.verts[i], campaigns.verts[i + 1], campaigns.verts[i + 2], campaigns.norms[i],
						campaigns.colours[i], campaigns.uvs[i], campaigns.uvs[i + 1], campaigns.uvs[i + 2], -1.0, false)
	_dtc_rear_sculptures()
	_mode = M_STONE
	_dtc_relax()


func _dtc_relax() -> void:
	pass  # the word is on the banner now (_build_scena_relax)


## F 2026-12-01, the aerial of Domy Towarowe Centrum: the glazed link belongs only in the gap
## between two store boxes; Sawa-Wars is lower, narrower and farther back from the street.
func _dtc_link(north: PackedVector2Array, north_g: float, south: PackedVector2Array, south_g: float,
		east_shop: Dictionary, west_shop: Dictionary, campaigns: SawaAds.Tile) -> void:
	var north_end := -INF
	var south_end := INF
	var street := -INF
	var back := INF
	for q in north:
		north_end = maxf(north_end, q.dot(DTC_SOUTH))
	for q in south:
		south_end = minf(south_end, q.dot(DTC_SOUTH))
	for poly: PackedVector2Array in [north, south]:
		var edge := INF
		var rear := -INF
		for q in poly:
			edge = minf(edge, q.dot(DTC_EAST))
			rear = maxf(rear, q.dot(DTC_EAST))
		street = maxf(street, edge)
		back = minf(back, rear)
	var mid := (north_end + south_end) * 0.5
	var half := maxf(1.5, absf(south_end - north_end) * 0.5 + 0.45)
	var s0 := mid - half
	var s1 := mid + half
	var e0 := street + 2.6  # F 2026-12-01: nearly flush with the stores
	var e1 := back - 7.0
	if e1 - e0 < 5.0:
		var ec := (street + back) * 0.5 + 1.2
		e0 = ec - 2.5
		e1 = ec + 2.5
	var link := PackedVector2Array([
			DTC_SOUTH * s0 + DTC_EAST * e0, DTC_SOUTH * s1 + DTC_EAST * e0,
			DTC_SOUTH * s1 + DTC_EAST * e1, DTC_SOUTH * s0 + DTC_EAST * e1])
	var g := minf(north_g, south_g)
	# West is lower and lit separately. The passage-side glazing and shop keep their own datum.
	var h := DTC_BODY - 0.85
	var step_a := link[0].lerp(link[3], 0.44)
	var step_b := link[1].lerp(link[2], 0.44)
	for i in range(1, link.size()):
		var a := link[i]
		var b := link[(i + 1) % link.size()]
		var out := _out(link, a, b)
		_mode = M_PAVILION
		if i == 2:
			_wall(a, b, g + 0.2, g + DTC_BASE, out, DTC_SHOP)
		else:
			var west_end := link[1] if i == 1 else link[0]
			var east_end := link[2] if i == 1 else link[3]
			var shop_end := west_end.move_toward(east_end, 7.2)
			_sawa_link_return(west_end, shop_end, out, g)
			_mode = M_PAVILION
			if i == 1:
				_wall(shop_end, b, g + 0.2, g + DTC_BASE, out, DTC_SHOP, a.distance_to(shop_end))
			else:
				_wall(a, shop_end, g + 0.2, g + DTC_BASE, out, DTC_SHOP)
			var street_end := step_b if i == 1 else step_a
			if west_end.distance_to(street_end) > west_end.distance_to(shop_end) + 0.05:
				_sawa_link_side(shop_end, street_end, out, g + 0.2, g + DTC_BASE)
			_collide_span(PackedVector2Array([a, b]), g - 0.2, g + DTC_BASE, false)
		_mode = M_SKIN + float(S_EASTWALL) / 16.0
		if i == 2:
			_wall(a, b, g + DTC_BASE, g + DTC_BODY - 0.7, out, DTC_GLASS.darkened(0.1))
		else:
			var step := step_b if i == 1 else step_a
			var west := a if i == 1 else b
			var east := b if i == 1 else a
			_wall(west, step, g + DTC_BASE, g + h, out, DTC_GLASS.darkened(0.1))
			_sawa_link_side(west, step, out, g + DTC_BASE, g + h)
			_wall(step, east, g + DTC_BASE, g + DTC_BODY - 0.7, out, DTC_GLASS.darkened(0.1))
			_mode = M_STONE
			_wall(step, east, g + DTC_BODY - 0.7, g + DTC_BODY, out, DTC_ALU)
	_mode = M_STONE
	_cap(PackedVector2Array([link[0], link[1], step_b, step_a]), g + h, DTC_ROOF)
	# The passage side retains its taller cap, including the riser above the west roof.
	_cap(PackedVector2Array([step_a, step_b, link[2], link[3]]), g + DTC_BODY, DTC_ROOF)
	_wall(step_a, step_b, g + h, g + DTC_BODY, -DTC_EAST, DTC_ALU)
	var width := kit_front_out(link[0], link[1], -DTC_EAST)
	_g = g
	_sawa_link(width, g, h, west_shop, campaigns)
	# The east crown strip meets its original glass line.
	_mode = M_STONE
	_wall(link[3], link[2], g + DTC_BODY - 0.7, g + DTC_BODY, DTC_EAST, DTC_ALU)
	if not east_shop.is_empty():
		# Use the bridge's own face, behind the shop wall line on either side of it.
		width = kit_front_out(link[3], link[2], DTC_EAST)
		_o += _b * 0.34
		var span := _dtc_east_span(east_shop["s"], width, 0.4)
		kit_night("retail")
		if span.y - span.x > 3.2:
			var path := PackedVector2Array([_w(span.x, 0.0)])
			_dtc_shop_piece(span.x, span.y, (span.x + span.y) * 0.5, true, g, east_shop, path, false)
			_collide(path, false)
			_centre_front_word(ChainCatalogue.sign(str(east_shop["chain"])), span,
					Vector2(g + 6.55, g + 8.05), 0.08, Color("#efe2cc"), 1.05)


## The survey's horizontal metres are pinned to the mapped outer corners. The photo stitch
## repeats strips at its seams, so the measured 106 m maps to the 103.1 m slab.
const SawaAds := preload("res://scripts/street_ads.gd")
const SAWA_FONT := "res://fonts/ui/IBMPlexSans-SemiBold.ttf"
const SAWA_PHOTO_RUN := 106.0
const SAWA_RECESS := 4.65
const SAWA_CROWN := 2.76
const SAWA_FRAME := Color("#414a51")
const SAWA_FROST := Color("#9cb8b6")
const SAWA_CLEAR := Color("#70848e")
const SAWA_SOFFIT := Color("#35383a")
const SAWA_SHADOW := Color("#24282c")
const SAWA_WHITE := Color("#f7f8f6")
const SAWA_RED := Color("#b61c36")
const SAWA_LINK_RED := Color("#a9191d")
const SAWA_LINK_RECESS := 2.50
const SAWA_LINK_RETURN_BAY := 2.88
const SAWA_SPORTS_NIGHT := Vector2(72.0, 98.0)
const SAWA_RETURN_DISPLAY := {"goods": "showcase", "colour": "#946c56", "lit_back": true}
const SAWA_BARS_FIELD := Color("#6f6861")
const SAWA_BARS_NIGHT := Color("#101011")


## West corner endpoints on the landmark, in the same left-to-right order as the photo.
func _sawa_corners(outline: PackedVector2Array) -> PackedVector2Array:
	var west := _dtc_street(outline)
	var north := Vector2.INF
	var south := Vector2.INF
	for p: Vector2 in outline:
		if p.dot(DTC_EAST) > west + 0.8:
			continue
		if north == Vector2.INF or p.dot(DTC_SOUTH) < north.dot(DTC_SOUTH):
			north = p
		if south == Vector2.INF or p.dot(DTC_SOUTH) > south.dot(DTC_SOUTH):
			south = p
	return PackedVector2Array([north, south])


## Draw the Sawa envelope with the photographed faces cut out of the old prism, so the clear
## panes can see their own lit rooms. Reuse the roof plant, roof datum and Pasaż Wiecha side.
func _sawa_build(outline: PackedVector2Array, shop: PackedVector2Array, g: float, store: Dictionary,
		campaigns: SawaAds.Tile) -> void:
	var corners := _sawa_corners(outline)
	var span := kit_front(corners[0], corners[1])
	var north := _o
	var along := _a
	var out := _b
	var y0 := g + 6.3
	var y1 := g + 16.9
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var n := _out(outline, a, b)
		var depth := -(a.lerp(b, 0.5) - north).dot(out)
		if n.dot(out) > 0.9 and depth < 1.0:
			continue
		if absf(n.dot(along)) > 0.72 and depth < 27.0:
			var width := kit_front_out(a, b, n)
			var bay := Vector2(0.049, width - 0.049)
			if n.dot(along) < -0.72:
				_sawa_north_return(bay, y0, y1, campaigns)
			else:
				_sawa_grid(bay, y0, y1, 0.0, false)
			_sawa_eaves(width, g)
			continue
		_mode = M_STONE
		_wall(a, b, g + DTC_BASE, y0, n, DTC_ALU)
		_mode = M_SKIN + float(S_EASTWALL) / 16.0
		_wall(a, b, y0, g + DTC_BODY - DTC_CORNICE, n, DTC_GLASS)
		_mode = M_STONE
		_wall(a, b, g + DTC_BODY - DTC_CORNICE, g + DTC_BODY + 0.55, n, DTC_ALU)
	_mode = M_STONE
	_cap(outline, g + DTC_BODY, DTC_ROOF)
	kit_front(corners[0], corners[1])
	var west := _rect(span * 0.5, -3.1, span * 0.5 + 0.25, 5.2)
	var north_end := _rect(2.25, -15.0, 2.75, 15.5)
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(outline, west):
		_soffit(poly, g + DTC_BASE, SAWA_SOFFIT)
	for poly: PackedVector2Array in Geometry2D.clip_polygons(outline, west):
		for return_band: PackedVector2Array in Geometry2D.intersect_polygons(poly, north_end):
			_soffit(return_band, g + DTC_BASE, Color("#444c52"))
		for east: PackedVector2Array in Geometry2D.clip_polygons(poly, north_end):
			_soffit(east, g + DTC_BASE, DTC_SOFFIT)
	_sawa_eaves(span, g)
	for panel: Dictionary in store.get("west_glass", []):
		var run: Array = panel["m"]
		var bay := Vector2(float(run[0]), float(run[1])) * (span / SAWA_PHOTO_RUN)
		match str(panel["kind"]):
			"clear", "red":
				_sawa_grid(bay, y0, y1, 0.0, true)
				_sawa_sales(bay, y0, y1, 0.0, panel["kind"] == "red")
				_sawa_upper_words(bay, g, panel["lines"])
			"poster":
				_sawa_poster(bay, y0, y1, int(panel["tile"]), panel["lines"], campaigns)
			"ribs":
				_kquad(bay.x, bay.y, y0, y1, -0.085, SAWA_BARS_FIELD)
				_kquad(bay.x, bay.y, y0, y1, -0.045, SAWA_BARS_NIGHT, M_NIGHT_LAMP)
				_sawa_bars(bay, y0 + 0.018, y1, 0.035, M_MEMBRANE + 0.5)
			_:
				_sawa_grid(bay, y0, y1, 0.0, false)
	var crown := _sawa_crown(span, g)
	_sawa_arcade(shop, g, span, store.get("west_shops", []))
	_sawa_fringe(span, g + DTC_BASE, 0.045, campaigns)
	_sawa_forecourt(span, g)
	_dtc_roof(outline, crown, g + DTC_BODY, "Sawa")
	_dtc_green(outline, g, store.get("roof_green", []))
	_dtc_fronts(outline, shop, g, store.get("fronts", []), "Sawa")
	_dtc_rear(outline, shop, g, store, false)


## Two aluminium edges with a dark reveal and a fine guardrail. Each box ends before the
## next horizontal face begins, giving the thin bands a clean silhouette at a shallow angle.
func _sawa_eaves(width: float, g: float) -> void:
	_kbox(0.0, width, -0.25, 0.015, g + 5.50, g + 6.30, Color("#666d72"))
	_kquad(0.0, width, g + 5.95, g + 6.14, 0.044, Color("#a8aeb0"))
	_kbox(0.0, width, -0.35, 0.08, g + 16.90, g + 17.22, Color("#a0aaaf"))
	_kbox(0.0, width, -0.39, 0.19, g + 17.29, g + 17.58, Color("#c4c9ca"))
	_kbox(0.0, width, -0.32, -0.04, g + 17.22, g + 17.29, Color("#69747a"))
	_kbox(0.0, width, -0.31, -0.25, g + 17.92, g + 17.97, Color("#53595b"))
	var posts := maxi(1, roundi(width / 3.1))
	for i in posts:
		var u := width * (i + 0.5) / posts
		if width > 0.12:
			_kbox(u - 0.022, u + 0.022, -0.303, -0.258, g + 17.58, g + 17.91, Color("#646d71"))


## The dark upper pavilion is a short, set-back volume. Its rounded coping projects slightly past
## the fins rather than reading as a full-height roof crown.
func _sawa_crown(width: float, g: float) -> PackedVector2Array:
	var middle := width * 0.5
	var street := _b
	var origin := _o
	var end := _w(width, 0.0)
	var inset := _rect(middle, -6.47, middle - 5.25, 2.40)
	var core := _largest(Geometry2D.offset_polygon(inset, 1.16, Geometry2D.JOIN_ROUND))
	var roof := _largest(Geometry2D.offset_polygon(inset, 1.48, Geometry2D.JOIN_ROUND))
	var y := g + DTC_BODY
	var eave := y + SAWA_CROWN - 0.26
	_prism(core, y + 0.015, eave, Color("#587181"), Color.TRANSPARENT, M_PAVILION + 0.96875)
	for i in core.size():
		var a := core[i]
		var b := core[(i + 1) % core.size()]
		var n := _out(core, a, b)
		if n.dot(street) < -0.82 or a.distance_to(b) < 0.26:
			continue
		var run := kit_front_out(a, b, n)
		var count := maxi(1, roundi(run / 0.56))
		for j in count:
			var u := (j + 0.5) * run / count
			_kbox(u - 0.053, u + 0.053, 0.056, 0.244, y + 0.13, eave - 0.035, Color("#353c41"))
	kit_front(origin, end)
	_mode = M_STONE
	_soffit(roof, eave, SAWA_SOFFIT)
	_prism(roof, eave, y + SAWA_CROWN, Color("#d1d3cd"), DTC_TOP_ROOF, M_STONE, M_STONE)
	return roof


## The north return carries a cropped pigeon and two red sales windows beside the clear corner.
func _sawa_north_return(bay: Vector2, y0: float, y1: float, campaigns: SawaAds.Tile) -> void:
	if bay.y - bay.x < 7.0:
		_sawa_grid(bay, y0, y1, 0.0, true)
		_sawa_sales(bay, y0, y1, 0.0, false)
		return
	var clear_at := bay.y - 6.2
	_sawa_grid(Vector2(bay.x, clear_at), y0, y1, 0.0, false)
	_sawa_grid(Vector2(clear_at, bay.y), y0, y1, 0.0, true)
	_sawa_sales(Vector2(clear_at, bay.y), y0, y1, 0.0, false)
	var poster_left := bay.x + 0.7
	var poster_right := minf(poster_left + 8.0, clear_at - 0.6)
	var p := _w((poster_left + poster_right) * 0.5, 0.065)
	campaigns.face(Vector3(p.x, (y0 + y1) * 0.5 - 0.02, p.y), Vector3(_b.x, 0.0, _b.y),
			poster_right - poster_left, y1 - y0 - 0.28, Rect2(0.54, 0.515, 0.32, 0.435))
	for floor_y: float in [y0, (y0 + y1) * 0.5]:
		var low := floor_y + 0.45
		var high := floor_y + (y1 - y0) * 0.5 - 0.50
		_kquad(clear_at - 0.55, clear_at + 0.71, low, high, 0.074, SAWA_FRAME)
		_kquad(clear_at - 0.48, clear_at + 0.64, low + 0.08, high - 0.08, 0.100, Color("#575c5e"))
		_kquad(clear_at - 0.48, clear_at + 0.64, low + 0.08, high - 0.08, 0.126, Color("#9f252a"), M_NIGHT_LAMP)


## Four rows of 1.5 m panes. Very dark night-only faces reuse the building's existing
## night switch. They keep the same grid and leave the day frost and its shadows intact.
func _sawa_grid(bay: Vector2, y0: float, y1: float, v: float, clear: bool, dark_grid := false) -> void:
	var count := maxi(1, roundi((bay.y - bay.x) / 1.5))
	var step := (bay.y - bay.x) / count
	var steel := Color("#4c5c63") if clear else SAWA_FROST.darkened(0.24)
	var seam := 0.035 if clear else 0.05
	for layer in (1 if clear and not dark_grid else 2):
		var at := v + 0.029 * layer
		var mode := M_STONE if layer == 0 else M_NIGHT_LAMP
		var frame := steel if layer == 0 else Color("#070908")
		var pane := SAWA_FROST if layer == 0 else Color("#0e1210")
		for j in count:
			var u := bay.x + j * step
			var left := u + (seam if j > 0 else 0.0)
			var right := u + step - (seam if j < count - 1 else 0.0)
			if j > 0:
				_kquad(u - seam, left, y0, y1, at, frame, mode)
			for row in 4:
				var low := lerpf(y0, y1, row / 4.0)
				var high := lerpf(y0, y1, (row + 1) / 4.0)
				var bottom := low + (seam if row > 0 else 0.0)
				var top := high - (seam if row < 3 else 0.0)
				if row > 0:
					_kquad(left, right, low - seam, bottom, at, frame, mode)
				if not clear:
					_kquad(left, right, bottom, top, at, pane, mode)


## The two sales floors sit close to the glazing so the slab edges, columns and both
## rows of short ceiling lights read from the lane. Red comes through after dark.
func _sawa_sales(bay: Vector2, y0: float, y1: float, v: float, red: bool, link := false) -> void:
	var depth := 1.56
	var mid := (y0 + y1) * 0.5
	var slab := Color("#505f69") if link else Color("#a4b0b2")
	_kbox(bay.x, bay.y, v - depth, v - 0.15, y0, y0 + 0.21, slab)
	_kbox(bay.x, bay.y, v - depth, v - 0.15, mid - 0.22, mid + 0.21, slab)
	_kbox(bay.x, bay.y, v - depth, v - 0.15, y1 - 0.24, y1, slab)
	if link:
		var slab_ink := Color("#15191c")
		_kquad(bay.x, bay.y, y0, y0 + 0.21, v - 0.122, slab_ink, M_NIGHT_LAMP)
		_kquad(bay.x, bay.y, mid - 0.22, mid + 0.21, v - 0.122, slab_ink, M_NIGHT_LAMP)
		_kquad(bay.x, bay.y, y1 - 0.24, y1, v - 0.122, slab_ink, M_NIGHT_LAMP)
	for floor_y: float in [y0, mid]:
		var top := floor_y + (mid - y0)
		var ceiling := top - (0.22 if floor_y == y0 else 0.24)
		var span := bay.y - bay.x
		var count := maxi(1, roundi(span / 2.25))
		for i in count:
			var left := bay.x + span * i / count
			var right := bay.x + span * (i + 1) / count
			var u := (left + right) * 0.5
			var tint := (Color("#344651") if link else SAWA_CLEAR).lightened(0.022 * (i % 3))
			_kquad(left, right, floor_y + 0.21, ceiling, v - depth, tint)
			if link:
				# Keep a warm trace in the back of each room, behind the ceiling points.
				var edge_distance := mini(i, count - 1 - i)
				var room_gain := lerpf(0.03, 0.07, smoothstep(0.0, 2.0, float(edge_distance)))
				_sawa_night_fill(Vector2(left, right), floor_y + 0.21, ceiling,
						v - depth, Color("#c98f55"), room_gain)
			if red:
				_kquad(left + 0.09, right - 0.09, floor_y + 0.29, ceiling - 0.08,
						v - depth + 0.032, Color("#a92c30"), M_NIGHT_LAMP)
			if i % 2 == 0:
				_kbox(u - 0.095, u + 0.095, v - 0.91, v - 0.70, floor_y + 0.21,
						ceiling, Color("#a3adb0"))
			var lamp := Color("#c9dce7") if link else (Color("#ded8d1") if red else Color("#e2eceb"))
			var half := minf(0.19 if link else 0.61, (right - left) * 0.32)
			for row in 2:
				var light_v := v - 0.43 - row * 0.72
				var light_y := ceiling - 0.15 - row * 0.12
				_kquad(u - half, u + half, light_y, light_y + 0.102, light_v, lamp, M_LAMP)
				if link:
					_sawa_night_fill(Vector2(u - half, u + half), light_y, light_y + 0.102,
							light_v, Color("#ead0a8"), 0.35 if row == 0 else 0.26)
		for side: float in [bay.x + 0.07, bay.y - 0.07]:
			_kbox(side - 0.07, side + 0.07, v - depth, v - 0.042, floor_y + 0.21,
					ceiling, Color("#7d8e95"))
		if link:
			_mode = M_NIGHT_LAMP
			var ceiling_panel := _rect((bay.x + bay.y) * 0.5, v - 0.855, span * 0.5, 0.705)
			_soffit(ceiling_panel, ceiling - 0.028, Color("#685746"))
			_mode = M_STONE
			var rail := Color("#596971")
			_kbox(bay.x, bay.y, v - 0.48, v - 0.39, floor_y + 1.22, floor_y + 1.29, rail)
			for i in count:
				var u := bay.x + span * (i + 0.5) / count
				_kbox(u - 0.034, u + 0.034, v - 0.47, v - 0.40, floor_y + 0.21, floor_y + 1.22, rail)


## Tessellate the few tenant names during the main-thread site search. Sector builds read flat
## glyph outlines, so neither font loading nor TextMesh construction can stall a city worker.
static var _sawa_glyphs: Dictionary[String, Array] = {}


static func _sawa_warm_words() -> void:
	if not _sawa_glyphs.is_empty() or OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	var font := load(SAWA_FONT) as Font
	if font == null:
		return
	var lettering := TextMesh.new()
	lettering.font = font
	lettering.font_size = 40
	lettering.pixel_size = 0.01
	lettering.depth = 0.0
	var store: Dictionary = dtc_shops().get("Sawa", {})
	var words: Dictionary[String, bool] = {}
	for panel: Dictionary in store.get("west_glass", []):
		for word: String in panel.get("lines", []):
			words[word] = true
	var shops: Array = (store.get("west_shops", []) as Array).duplicate()
	shops.append(store.get("west_link", {}))
	for spec: Dictionary in shops:
		if spec.has("word"):
			words[str(spec["word"])] = true
	for word: String in words:
		lettering.text = word
		var box := lettering.get_aabb()
		if box.size.x <= 0.0 or box.size.y <= 0.0:
			continue
		var mesh := lettering.get_mesh_arrays()
		var vertices: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = mesh[Mesh.ARRAY_INDEX]
		var normals: PackedVector3Array = mesh[Mesh.ARRAY_NORMAL]
		var points := PackedVector2Array()
		var center := box.get_center().x
		for i in range(0, indices.size(), 3):
			if normals[indices[i]].z < 0.9:
				continue
			for j in range(i, i + 3):
				var p := vertices[indices[j]]
				points.append(Vector2(p.x - center, p.y - box.position.y))
		_sawa_glyphs[word] = [Vector2(box.size.x, box.size.y), points]


## Set the solid font outlines in the shared building mesh. The anchor is the line's
## bottom centre, measured from its glyph bounds so the Polish accents clear the frame.
func _sawa_word(word: String, u: float, y: float, cap: float, w: float,
		v: float, colour: Color = SAWA_WHITE, mode: float = M_LAMP) -> void:
	if word.is_empty():
		return
	var glyphs: Array = _sawa_glyphs.get(word, [])
	if glyphs.is_empty():
		kit_face(v - 0.04)
		kit_letters(word, u, y, cap, colour, mode)
		kit_face(0.0)
		return
	var size: Vector2 = glyphs[0]
	var points: PackedVector2Array = glyphs[1]
	var k := minf(cap / size.y, w / size.x)
	var keep := _mode
	_mode = mode
	var n := Vector3(_b.x, 0.0, _b.y)
	for i in range(0, points.size(), 3):
		var tri := PackedVector3Array()
		for j in range(i, i + 3):
			var p := points[j]
			var at := _w(u + p.x * k, v)
			tri.append(Vector3(at.x, y + p.y * k, at.y))
		if (tri[1] - tri[0]).cross(tri[2] - tri[0]).length_squared() > 4.0e-10:
			_tri(tri[0], tri[1], tri[2], n, colour, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0)
	_mode = keep


## Separate lines float on the clear glass in the three groups shown in the strip.
func _sawa_upper_words(bay: Vector2, g: float, lines: Array) -> void:
	var width := bay.y - bay.x
	var u := (bay.x + bay.y) * 0.5
	if bay.x < 1.0:
		_sawa_word(str(lines[0]), u, g + 14.04, 1.05, width * 0.82, 0.075)
		_sawa_word(str(lines[1]), u, g + 12.76, 0.96, width * 0.82, 0.075)
	elif bay.x < 53.0:
		_sawa_word(str(lines[0]), u, g + 13.76, 1.64, width * 0.96, 0.075)
		_sawa_word(str(lines[1]), u, g + 9.00, 0.80, width * 0.88, 0.075)
	else:
		_sawa_word(str(lines[0]), u + 0.80, g + 9.46, 0.82, width * 0.78, 0.075)
		_sawa_word(str(lines[1]), u + 0.80, g + 8.34, 0.64, width * 0.72, 0.075)


## The two light boxes share one opaque atlas surface. Both lines sit low in the left field,
## alongside the face, so the lane camera still sees the campaign when it crops the roof.
func _sawa_poster(bay: Vector2, y0: float, y1: float, tile: int, lines: Array,
		campaigns: SawaAds.Tile) -> void:
	var height := y1 - y0
	var w := bay.y - bay.x
	var p := _w((bay.x + bay.y) * 0.5, 0.024)
	# Give the hat and headroom more height to place the faces in the lower two thirds.
	# The three adjoining strips are coplanar and share texture coordinates at their edges.
	var sheet := [0.0, 0.30, 0.56, 1.0]
	var image := [0.012, 0.073, 0.211, 0.488]
	for i in 3:
		var high := y1 - height * float(sheet[i])
		var low := y1 - height * float(sheet[i + 1])
		campaigns.face(Vector3(p.x, (high + low) * 0.5, p.y), Vector3(_b.x, 0.0, _b.y),
				w, high - low, Rect2(0.002, 0.5 * tile + float(image[i]), 0.996, float(image[i + 1]) - float(image[i])))
	for i in lines.size():
		_sawa_word(str(lines[i]), bay.x + w * 0.235, y0 + height * (0.33 - i * 0.22), 2.35,
				w * 0.455, 0.060, SAWA_WHITE, M_MEMBRANE + 0.5)


## Zebra-crossing stripes recede toward the top of the sign. The far stripe peels up
## at its right corner. Both signs use these same proportions.
func _sawa_bars(bay: Vector2, y0: float, y1: float, v: float, mode := M_LAMP) -> void:
	var normal := Vector3(_b.x, 0.0, _b.y)
	var keep := _mode
	_mode = mode
	var point := func(u: float, h: float) -> Vector3:
		var p := _w(lerpf(bay.x, bay.y, u), v)
		return Vector3(p.x, lerpf(y0, y1, h), p.y)
	_quad(point.call(0.08, 0.16), point.call(0.92, 0.16),
			point.call(0.86, 0.32), point.call(0.18, 0.32), normal, SAWA_WHITE)
	_quad(point.call(0.25, 0.43), point.call(0.81, 0.43),
			point.call(0.77, 0.54), point.call(0.32, 0.54), normal, SAWA_WHITE)
	var fold_low: Vector3 = point.call(0.66, 0.63)
	var fold_high: Vector3 = point.call(0.63, 0.71)
	_quad(point.call(0.37, 0.63), fold_low, fold_high, point.call(0.42, 0.71), normal, SAWA_WHITE)
	_quad(fold_low, point.call(0.81, 0.77), point.call(0.75, 0.91), fold_high, normal, Color("#bac3c6"))
	_mode = keep


## Fix the recess to the outer slab and join it to the mapped shop ends. The room depth
## and dark soffit leave the open arcade clear at car height.
func _sawa_arcade(shop: PackedVector2Array, g: float, width: float, specs: Array) -> void:
	var origin := _o
	var along := _a
	var out := _b
	var from := width
	var to := 0.0
	var street := _dtc_street(shop)
	var corners := PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	for p: Vector2 in shop:
		if p.dot(DTC_EAST) > street + 1.3:
			continue
		var u := (p - origin).dot(along)
		if u < from:
			corners[0] = p
			from = u
		if u > to:
			corners[1] = p
			to = u
	for i in specs.size():
		var spec: Dictionary = specs[i]
		var row: Array = spec["m"]
		var scale := width / SAWA_PHOTO_RUN
		var a := from if i == 0 else float(row[0]) * scale
		var b := to if i == specs.size() - 1 else float(row[1]) * scale
		var doors := PackedFloat32Array()
		for door: float in spec["doors"]:
			doors.append(door * scale)
		var detail := spec.duplicate()
		for field: String in ["portal", "mark", "sign_m", "screen"]:
			if detail.has(field):
				detail[field] = float(detail[field]) * scale
		detail["day_shadow_end"] = a if detail.get("goods") == "sports" else 72.0
		if detail.has("screen"):
			detail["night_lift_start"] = 80.0
		_sawa_shop(Vector2(a, b), SAWA_RECESS, g, g + DTC_BASE, detail, doors)
	for i in shop.size():
		var a := shop[i]
		var b := shop[(i + 1) % shop.size()]
		var n := _out(shop, a, b)
		# The short passage-side bevel meets the long north shopfront. Its dark wall
		# backs a shallow display window under the overhang.
		if (a.lerp(b, 0.5) - origin).dot(along) < 8.0 and n.dot(DTC_SOUTH) < -0.45 and n.dot(DTC_EAST) > 0.45:
			var run := kit_front_out(a, b, n)
			var window := Vector2(0.05, run - 0.05)
			_sawa_shop(window, -1.02, g, g + DTC_BASE, SAWA_RETURN_DISPLAY)
			continue
		if absf(n.dot(DTC_SOUTH)) <= 0.72:
			continue
		var run := kit_front_out(a, b, n)
		if run >= 0.35:
			var spec := {"colour": "#8e766a"}
			if n.dot(DTC_SOUTH) < -0.72 and run > 9.0:
				_sawa_shop(Vector2(0.0, run * 0.48), 0.0, g, g + DTC_BASE,
						{"goods": "toys", "colour": "#a68764", "lit_back": true, "day_shadow_end": run})
				_sawa_shop(Vector2(run * 0.48, run), 0.0, g, g + DTC_BASE,
						{"goods": "gifts", "colour": "#946c56", "lit_back": true, "day_shadow_end": run,
						"word": "POMARAŃCZ", "look": "north"})
			else:
				_sawa_shop(Vector2(0.0, run), 0.0, g, g + DTC_BASE, spec)
		else:
			_wall(a, b, g - 0.2, g + DTC_BASE, n, SAWA_FRAME)
			_collide(PackedVector2Array([a, b]), false)
	for i in 2:
		var u := from if i == 0 else to
		var at := origin + along * u - out * SAWA_RECESS
		var run := kit_front_out(at, corners[i], -along if i == 0 else along)
		_sawa_shop(Vector2(0.0, run), 0.0, g, g + DTC_BASE, SAWA_RETURN_DISPLAY)
	kit_front(origin, origin + along * width)
	for i in floori(width / 4.6):
		var u := 2.65 + 4.6 * i
		var lamp := _circle(_w(u, -2.55), 0.115, 8)
		_mode = M_LAMP
		_soffit(lamp, g + DTC_BASE - 0.035, Color("#f4e7d4"))
	_mode = M_STONE


## The fringe shares the campaign's draw. The Christmas switch masks its solid-colour
## faces in the ad shader, so it needs no Christmas tile, night light or separate batch.
func _sawa_fringe(width: float, top: float, edge: float, campaigns: SawaAds.Tile) -> void:
	var n := Vector3(_b.x, 0.0, _b.y)
	var lengths := [0.27, 0.42, 0.19, 0.33, 0.45, 0.24, 0.37, 0.15]
	var count := maxi(1, roundi(width / 0.30))
	for i in count:
		var p := _w(width * (i + 0.5) / count, edge)
		var h: float = lengths[i % lengths.size()]
		campaigns.face(Vector3(p.x, top - h * 0.5, p.y), n, 0.07, h,
				Rect2(-2.0, 0.0, 0.0, 1.0), Color("#f9f7ff"))


## Shop fronts keep the arcade's recessed collision line. Wider clear sports panes and
## the door jambs break the repeated shop grid.
func _sawa_shop(bay: Vector2, recess: float, g: float, top: float, spec: Dictionary,
		door_centres := PackedFloat32Array(), collide_front := true) -> void:
	var depth := -recess
	var center := (bay.x + bay.y) * 0.5
	var p := _w(center, depth)
	var grade: float = map.terrain_height(p.x, p.y)
	var foot := minf(g - 0.22, grade - 0.10)
	var sill := minf(top - 3.0, maxf(g + 0.14, grade + 0.13))
	var transom := sill + 2.44
	var w := bay.y - bay.x
	var showcase: bool = spec.get("goods") == "showcase"
	var link_entry: bool = spec.get("link_entry", false)
	if w < 0.98 or sill + 2.68 > top:
		_kquad(bay.x, bay.y, foot, top, depth, DTC_PIER)
		if collide_front:
			_collide(PackedVector2Array([_w(bay.x, depth), _w(bay.y, depth)]), false)
		return
	var doors := door_centres
	if doors.is_empty() and w >= 4.0 and not showcase:
		var count := maxi(1, roundi(w / 9.0))
		for i in count:
			doors.append(bay.x + w * (i + 0.5) / count)
	_kbox(bay.x, bay.y, depth - 0.23, depth - 0.14, foot, sill, Color("#99948e"))
	_kquad(bay.x, bay.y, top - 0.13, top, depth - 0.05, SAWA_FRAME)
	var spacing := 2.55 if spec.get("goods") == "sports" else 1.55
	var panes := maxi(1, roundi(w / spacing))
	for i in panes:
		var u := lerpf(bay.x, bay.y, float(i) / panes)
		if not _sawa_near_door(u, doors, 1.08):
			_kquad(u - 0.027, u + 0.027, sill, top - 0.133, depth + 0.005, SAWA_FRAME)
	var piers := maxi(1, roundi(w / 7.0))
	for i in piers:
		var u := lerpf(bay.x, bay.y, float(i) / piers) + 0.34
		if w > 5.1 and not _sawa_near_door(u, doors, 1.72):
			_kbox(u - 0.105, u + 0.105, depth - 0.36, depth + 0.085, foot, top, Color("#adaeaa"))
			_collide_low(_rect(u, depth - 0.10, 0.106, 0.185), 3.0)
	_kquad(bay.x, bay.y, transom - 0.037, transom + 0.037, depth - 0.016, SAWA_FRAME)
	if spec.get("goods") == "sports":
		_kquad(bay.x, bay.y, transom + 0.084, transom + 0.72, depth - 0.27, Color("#8b9c9e"), M_MEMBRANE)
	if collide_front:
		_collide(PackedVector2Array([_w(bay.x, depth - 0.14), _w(bay.y, depth - 0.14)]), false)
	_sawa_room(bay, sill, top, depth, spec, doors)
	for door: float in doors:
		var half := minf(1.18 if link_entry else 0.94, minf(door - bay.x, bay.y - door) - 0.13)
		if link_entry:
			_sawa_link_door(door, half, sill, transom, depth)
		for offset: float in [-half, 0.0, half]:
			_kquad(door + offset - 0.027, door + offset + 0.027, sill + 0.03, transom - 0.038,
					depth - 0.095, Color("#c3cac6"))
		if not link_entry:
			_kquad(door - 0.146, door + 0.146, sill + 0.96, sill + 1.01, depth - 0.064, Color("#eeeae2"))
		_kbox(door - half, door + half, depth - 1.07, depth - 0.18, sill - 0.074, sill + 0.03, Color("#d5cec0"))
		_kbox(door - half, door + half, depth - 0.62, depth - 0.21, transom + 0.08, transom + 0.19,
				Color("#f4e7ce"), M_LAMP)
	if spec.has("portal"):
		_sawa_red_portal(float(spec["portal"]), sill, top, depth, str(spec.get("word", "")))
	if spec.has("mark"):
		var mark := float(spec["mark"])
		_kbox(mark - 0.86, mark + 0.86, depth + 0.12, depth + 0.31, transom + 0.32, transom + 1.41,
				SAWA_BARS_FIELD)
		_kquad(mark - 0.86, mark + 0.86, transom + 0.32, transom + 1.41,
				depth + 0.338, SAWA_BARS_NIGHT, M_NIGHT_LAMP)
		_sawa_bars(Vector2(mark - 0.80, mark + 0.80), transom + 0.43, transom + 1.48,
				depth + 0.36, M_MEMBRANE + 0.5)
	if spec.has("screen"):
		_sawa_sports_screen(float(spec["screen"]), sill + 1.05, depth - 1.12)
	_sawa_shop_sign(bay, sill, top, depth, spec)


func _sawa_near_door(u: float, doors: PackedFloat32Array, radius: float) -> bool:
	for door: float in doors:
		if absf(u - door) < radius:
			return true
	return false


## The night-only lamp writes linear emission at 2.4 times its swatch. Scale in linear
## space so the overlay can match the room's measured light level.
func _sawa_night_fill(bay: Vector2, low: float, high: float, v: float, colour: Color, share: float) -> void:
	var ink := (colour.srgb_to_linear() * share).linear_to_srgb()
	ink.a = 1.0
	_kquad(bay.x, bay.y, low, high, v + 0.028, ink, M_NIGHT_LAMP)


## The day backing and the lit lining share the building batch. Goods, doors
## and fixtures sit in front of both, with the same daylight colours and night modes.
func _sawa_room(bay: Vector2, sill: float, top: float, depth: float, spec: Dictionary,
		doors: PackedFloat32Array) -> void:
	var goods := str(spec.get("goods", ""))
	var tone := Color(str(spec.get("colour", "#625c54")))
	var lamp := Color(str(spec.get("light", "#e8d5ba")))
	var deep := bool(spec.get("deep", false))
	var sports := goods == "sports"
	var showcase := goods == "showcase"
	var link_entry: bool = spec.get("link_entry", false)
	var back := depth - (3.25 if deep else 2.12)
	if showcase:
		back = depth - 0.95
	if sports:
		tone = Color("#a1a6a6")
		lamp = Color("#d5d6cc")
	var wall := tone if sports or link_entry else tone.darkened(0.61 if deep else 0.16)
	var lit := M_MEMBRANE + 0.5
	var wall_mode := lit if spec.get("lit_back", false) else (M_STONE if deep else M_MEMBRANE)
	var day_end := clampf(float(spec.get("day_shadow_end", bay.y if showcase else bay.x)), bay.x, bay.y)
	var lift_start := clampf(float(spec.get("night_lift_start", bay.y)), day_end, bay.y)
	var lift_end := clampf(SAWA_SPORTS_NIGHT.y, lift_start, bay.y) if sports else bay.y
	var shadow := SAWA_SHADOW.lerp(tone, 0.10)
	var share := 0.29 if wall_mode == lit else 0.10
	for row in 2:
		var low := sill - 0.11 if row == 0 else sill + 2.68
		var high := sill + 2.68 if row == 0 else top - 0.17
		var ink := wall if row == 0 else wall.darkened(0.06 if sports else 0.32)
		_kquad(bay.x, day_end, low, high, back, shadow)
		_sawa_night_fill(Vector2(bay.x, day_end), low, high, back, ink, share)
		_kquad(day_end, bay.y, low, high, back, ink, wall_mode)
		if sports:
			_sawa_night_fill(Vector2(day_end, lift_start), low, high, back, Color("#f1e4d4"), 0.092)
			_sawa_night_fill(Vector2(lift_start, lift_end), low, high, back, Color("#f1f3f5"), 0.145)
		_sawa_night_fill(Vector2(lift_end, bay.y), low, high, back, ink, 0.18)
	if not deep and not sports:
		for door: float in doors:
			var clear := minf(0.83, minf(door - bay.x, bay.y - door) - 0.14)
			var reveal := wall.lerp(lamp, 0.43)
			var opening := Vector2(door - clear, door + clear)
			var darkened := door < day_end
			var reveal_v := back + (0.060 if darkened else 0.037)
			_kquad(opening.x, opening.y, sill + 0.03, sill + 2.36, reveal_v,
					shadow.lightened(0.04) if darkened else reveal, M_STONE if darkened else lit)
			if darkened:
				_sawa_night_fill(opening, sill + 0.03, sill + 2.36, reveal_v, reveal, 0.29)
	var slab := shadow if day_end == bay.y else tone
	var floor_top := sill if sports else sill - 0.085
	_kbox(bay.x + 0.013, bay.y - 0.013, back + 0.045, depth - 0.22, sill - 0.18, floor_top,
			slab.darkened(0.26 if sports else 0.55))
	_kbox(bay.x + 0.013, bay.y - 0.013, back + 0.045, depth - 0.43, top - 0.36, top - 0.22,
			slab.darkened(0.12 if sports else 0.36))
	if sports and lift_end > day_end:
		var ceiling_panel := _rect((day_end + lift_end) * 0.5, (back + depth - 0.385) * 0.5,
				(lift_end - day_end) * 0.5, (depth - back - 0.475) * 0.5)
		_mode = M_NIGHT_LAMP
		_soffit(ceiling_panel, top - 0.388, Color("#414447"))
		_mode = M_STONE
	if sports or showcase:
		for edge: float in [bay.x, bay.y]:
			_kbox(edge - 0.025, edge + 0.025, back + 0.035, depth - 0.24, sill - 0.085,
					top - 0.36, slab.darkened(0.25), M_MEMBRANE)
	var w := bay.y - bay.x
	var fixtures := maxi(1, roundi(w / (3.8 if goods in ["clothes", "sports"] else 2.45)))
	for i in fixtures:
		var u := lerpf(bay.x, bay.y, (i + 0.5) / fixtures)
		var half := minf(w / (fixtures * 2.0) - 0.09, 1.16)
		var tube := half * (0.36 if sports else 0.76)
		var light_v := depth - (0.54 if showcase else 1.03)
		_kquad(u - tube, u + tube, top - 0.48, top - 0.395, light_v, lamp, M_MEMBRANE if sports else M_LAMP)
		if sports:
			for offset: float in [-0.31, 0.31]:
				_sawa_night_fill(Vector2(u + offset - 0.105, u + offset + 0.105),
						top - 0.475, top - 0.400, light_v, Color("#fff8e9"), 0.64)
	var displays := PackedVector2Array()
	var start := bay.x + 0.12
	var clearance := 1.30 if link_entry else 1.10
	for edge: float in Array(doors) + [bay.y + 0.98]:
		var end := edge - clearance
		var span := end - start
		if span >= (0.72 if showcase else 1.28):
			var count := maxi(1, roundi(span / (3.25 if goods in ["clothes", "sports"] else 2.2)))
			for i in count:
				displays.append(Vector2(start + span * (i + 0.5) / count, minf(1.16, span * 0.5 / count - 0.04)))
		start = edge + clearance
	for i in displays.size():
		var u := displays[i].x
		var half := displays[i].y
		match goods:
			"clothes":
				_sawa_clothes(u, half, sill, depth - 1.30, deep, i)
			"mannequin":
				_sawa_mannequin(u, sill - 0.085, depth - 0.72, Color("#586d83"))
			"sports":
				if i == displays.size() - 1:
					_sawa_sports_till(u, half, sill, back)
				elif i in [1, 4, 7]:
					var clothes_ink: Color = [Color("#d65346"), Color("#37a59a"), Color("#e5ad42")][i / 3]
					_sawa_clothes(u, half, sill, back + 0.47, false, i, clothes_ink)
				else:
					_sawa_shoes(u, half, sill, back, i)
			"bread":
				_kbox(u - half, u + half, depth - 1.45, depth - 0.63, sill, sill + 0.83, Color("#5c6c43"), lit)
				for j in 4:
					var x := u + half * lerpf(-0.74, 0.74, j / 3.0)
					_kbox(x - 0.16, x + 0.16, depth - 1.17, depth - 0.84, sill + 0.83,
							sill + 1.02 + 0.055 * (j % 2), Color("#d29748").lightened(0.05 * (j % 3)), lit)
			"toys", "gifts":
				_sawa_gifts(u, half, sill, depth - 0.67, goods == "toys", i)
			"showcase":
				_sawa_gifts(u, half, sill, depth - 0.24, false, i)
			"tobacco", "grocery":
				var grocery := goods == "grocery"
				var counter := Color("#bf3b4e") if grocery else Color("#d6cfb4")
				_kbox(u - half, u + half, depth - 1.36, depth - 0.64, sill, sill + 0.78, counter, lit)
				for row in 2:
					var y := sill + 1.0 + row * 0.43
					_kbox(u - half, u + half, depth - 1.97, depth - 1.64, y, y + 0.07, Color("#ede8d7"), lit)
					for j in 3:
						var x := u + half * lerpf(-0.63, 0.63, j / 2.0)
						var ink: Color = [Color("#f3ded3"), counter, Color("#bec6b4")][(i + row + j) % 3]
						_kquad(x - 0.15, x + 0.15, y + 0.075, y + (0.38 if grocery else 0.28),
								depth - 1.70, ink, lit)
	if spec.get("sale_display", false):
		# The panels in the first panes read as sales boards from the north approach.
		for offset: float in [1.45, 3.18]:
			var u := bay.x + offset
			_kquad(u - 0.63, u + 0.63, sill + 0.29, sill + 2.31, depth - 0.085, SAWA_RED, lit)
			for row in 2:
				var y := sill + 1.33 + row * 0.31
				_kquad(u - 0.43, u + 0.43, y, y + 0.086, depth - 0.053, SAWA_WHITE, lit)
		for offset: float in [4.60, 11.20]:
			_sawa_mannequin(bay.x + offset, sill, depth - 0.62, Color("#867078"))
	if goods == "sports":
		for fraction: float in [0.12, 0.48, 0.78]:
			var u := lerpf(bay.x, bay.y, fraction)
			_kbox(u - 0.44, u + 0.44, depth - 0.59, depth - 0.24, sill, sill + 0.77,
					Color("#343c44"), M_MEMBRANE)
		for offset: float in [3.05, 20.06]:
			_sawa_mannequin(bay.x + offset, sill, depth - 0.74, Color("#536478"))


## Coat rails and colour blocks read as hanging clothes in the first few metres of approach.
func _sawa_clothes(u: float, half: float, sill: float, v: float, deep: bool, index: int,
		block := Color.TRANSPARENT) -> void:
	var rail := Color("#adb0aa")
	_kbox(u - half, u + half, v - 0.042, v + 0.042, sill + 1.67, sill + 1.735, rail)
	for edge: float in [u - half, u + half]:
		_kbox(edge - 0.035, edge + 0.035, v - 0.035, v + 0.035, sill, sill + 1.67, rail)
	var palette := [Color("#ddd4bd"), Color("#8c5455"), Color("#39475b"), Color("#b78e62")]
	var mode := M_MEMBRANE + 0.5 if block.a > 0.0 else M_MEMBRANE
	for j in 4:
		var x := u + half * lerpf(-0.73, 0.73, j / 3.0)
		var y := sill + 0.59 + 0.088 * (j % 3)
		var ink: Color = palette[(index + j + int(deep)) % palette.size()]
		if block.a > 0.0:
			ink = block.lightened(0.08 * (j % 3))
		_kbox(x - 0.105, x + 0.105, v - 0.085, v + 0.094, y, sill + 1.57, ink, mode)
		for side: float in [-1.0, 1.0]:
			var sleeve := x + side * 0.143
			_kquad(sleeve - 0.034, sleeve + 0.034, y + 0.16, sill + 1.46,
					v + 0.061, ink.darkened(0.12), mode)
		_kquad(x - 0.021, x + 0.021, sill + 1.57, sill + 1.67, v + 0.011, rail)


## Open bookends carry pale shelves from the floor to the top row of shoes.
func _sawa_shoes(u: float, half: float, sill: float, back: float, index: int) -> void:
	var front := back + 0.70
	var enamel := Color("#cbc7ba")
	for edge: float in [u - half, u + half]:
		_kbox(edge - 0.042, edge + 0.042, back + 0.058, front + 0.034,
				sill - 0.09, sill + 1.82, Color("#919797"), M_MEMBRANE)
	for row in 4:
		var y := sill + 0.34 + row * 0.47
		_kbox(u - half, u + half, back + 0.08, front, y - 0.085, y, enamel, M_MEMBRANE + 0.5)
		for j in 3:
			var x := u + half * lerpf(-0.66, 0.66, j / 2.0)
			if row % 2 == 0:
				var box_ink: Color = [Color("#ba8464"), Color("#626977"), Color("#beaa84")][(index + row + j) % 3]
				_kbox(x - 0.22, x + 0.22, front - 0.48, front - 0.07, y, y + 0.22, box_ink, M_MEMBRANE + 0.5)
				_kquad(x - 0.15, x - 0.055, y + 0.080, y + 0.126, front - 0.043, SAWA_WHITE, M_MEMBRANE)
				continue
			var ink := Color("#384454") if (row + j + index) % 2 == 0 else Color("#b36557")
			_kbox(x - 0.19, x + 0.18, front - 0.25, front - 0.045, y, y + 0.043, SAWA_WHITE, M_MEMBRANE + 0.5)
			_kbox(x - 0.16, x + 0.17, front - 0.23, front - 0.07, y + 0.043, y + 0.115, ink, M_MEMBRANE + 0.5)
			_kbox(x - 0.14, x - 0.025, front - 0.21, front - 0.09, y + 0.115, y + 0.177, ink, M_MEMBRANE + 0.5)
			if x >= SAWA_SPORTS_NIGHT.x and x <= SAWA_SPORTS_NIGHT.y:
				_sawa_night_fill(Vector2(x - 0.16, x + 0.17), y + 0.043, y + 0.115,
						front - 0.07, ink, 0.44)


## The amber till wall lights one end of the cool sales floor.
func _sawa_sports_till(u: float, half: float, sill: float, back: float) -> void:
	var bay := Vector2(u - half, u + half)
	var amber := Color("#cda47b")
	_kquad(bay.x, bay.y, sill - 0.085, sill + 2.60, back + 0.065, amber)
	_sawa_night_fill(bay, sill - 0.085, sill + 2.60, back + 0.065, Color("#ffd1a2"), 0.26)
	_kbox(bay.x, bay.y, back + 0.80, back + 1.42, sill - 0.09, sill + 1.01, Color("#986d55"), M_MEMBRANE + 0.5)
	_kbox(u - 0.22, u + 0.22, back + 0.96, back + 1.23, sill + 1.01, sill + 1.22, SAWA_FRAME)
	_kquad(u - 0.17, u + 0.17, sill + 1.075, sill + 1.18, back + 1.258, Color("#ffe0b8"), M_LAMP)


func _sawa_mannequin(u: float, sill: float, v: float, shirt: Color) -> void:
	var plaster := Color("#dfd8ca")
	_kbox(u - 0.26, u + 0.26, v - 0.22, v + 0.23, sill, sill + 0.16, Color("#9a9690"))
	for edge: float in [u - 0.10, u + 0.10]:
		_kbox(edge - 0.063, edge + 0.063, v - 0.06, v + 0.07, sill + 0.16, sill + 0.98, Color("#58565a"))
	_kbox(u - 0.19, u + 0.19, v - 0.10, v + 0.11, sill + 0.98, sill + 1.55, shirt, M_MEMBRANE)
	for edge: float in [u - 0.241, u + 0.241]:
		_kbox(edge - 0.038, edge + 0.038, v - 0.046, v + 0.039, sill + 0.96, sill + 1.48, plaster)
	_prism(_circle(_w(u, v), 0.116, 6), sill + 1.55, sill + 1.80, plaster, plaster, M_STONE, M_STONE)


## Stacked gift boxes, ribbon and plush bears with separate ears in the corner toy window.
func _sawa_gifts(u: float, half: float, sill: float, v: float, toys: bool, index: int) -> void:
	var shades := [Color("#dfad62"), Color("#cf7f81"), Color("#67a09d"), Color("#ead4a9")]
	_kbox(u - half, u + half, v - 0.66, v - 0.06, sill, sill + 0.53, Color("#8b654a"), M_MEMBRANE)
	for j in 3:
		var x := u + half * lerpf(-0.62, 0.62, j / 2.0)
		var ink: Color = shades[(index + j) % shades.size()]
		var top := sill + 0.83 + 0.18 * (j % 2)
		_kbox(x - 0.18, x + 0.18, v - 0.51, v - 0.12, sill + 0.53, top, ink, M_MEMBRANE)
		_kquad(x - 0.036, x + 0.036, sill + 0.54, top - 0.01, v - 0.087, SAWA_WHITE)
		if toys:
			var plush := Color("#b58560").lightened(0.13 * (j % 2))
			_prism(_circle(_w(x, v - 0.31), 0.15, 6), top, top + 0.26, plush, plush, M_STONE, M_STONE)
			for side: float in [-0.095, 0.095]:
				_prism(_circle(_w(x + side, v - 0.31), 0.058, 5), top + 0.26, top + 0.36,
						plush, plush, M_STONE, M_STONE)


## The sign sits on the lintel below the lowest 0.45 m Christmas drop.
func _sawa_red_portal(door: float, sill: float, top: float, depth: float, word: String) -> void:
	var head := top - 0.63
	var lintel := head - 0.79
	var red := Color("#d7313b")
	for edge: float in [door - 1.38, door + 1.38]:
		_kbox(edge - 0.14, edge + 0.14, depth - 0.27, depth + 0.54, sill - 0.22, lintel, red, M_MEMBRANE + 0.5)
		_collide_low(_rect(edge, depth + 0.135, 0.14, 0.405), head - sill)
	_kbox(door - 1.52, door + 1.52, depth - 0.27, depth + 0.54, lintel, head, red, M_MEMBRANE + 0.5)
	_kquad(door - 1.45, door + 1.45, head - 0.72, head - 0.09, depth + 0.571, SAWA_SHADOW)
	kit_face(depth + 0.571)
	kit_letters(word, door, head - 0.68, 0.43, SAWA_WHITE, M_LAMP, true)
	kit_face(0.0)
	_kquad(door - 1.17, door + 1.17, lintel + 0.008, lintel + 0.058, depth + 0.571, Color("#ffd8ba"), M_LAMP)
	for side: float in [-2.43, 2.43]:
		var u := door + side
		_kbox(u - 0.54, u + 0.54, depth + 0.13, depth + 0.26, sill + 0.59, sill + 2.28, SAWA_FRAME)
		_kquad(u - 0.46, u + 0.46, sill + 0.68, sill + 2.19, depth + 0.292, Color("#e8c2a8"), M_MEMBRANE + 0.5)
		_kquad(u - 0.32, u + 0.32, sill + 0.85, sill + 1.34, depth + 0.324, SAWA_RED, M_MEMBRANE + 0.5)
		_kbox(u - 0.42, u + 0.42, depth + 0.271, depth + 0.37, sill + 2.20, sill + 2.26, SAWA_WHITE, M_LAMP)


## A 2.4 × 1.4 m sports screen. The crossing and boot are flat ink in the same lit mesh.
func _sawa_sports_screen(u: float, y: float, v: float) -> void:
	var left := u - 1.20
	var lit := M_MEMBRANE + 0.5
	_kbox(u - 0.13, u + 0.13, v - 1.02, v - 0.05, y + 0.56, y + 0.84, SAWA_FRAME)
	_kbox(left, u + 1.20, v - 0.06, v, y, y + 1.40, Color("#323b43"), lit)
	_sawa_bars(Vector2(left + 0.07, left + 1.06), y + 0.27, y + 1.14, v + 0.028, lit)
	var keep := _mode
	_mode = lit
	var normal := Vector3(_b.x, 0.0, _b.y)
	var point := func(x: float, h: float, layer: int) -> Vector3:
		var p := _w(left + x, v + 0.028 * layer)
		return Vector3(p.x, y + h, p.y)
	var uppers := Color("#e7a759")
	var heel: Vector3 = point.call(1.12, 0.47, 1)
	var ankle: Vector3 = point.call(1.65, 0.72, 1)
	_quad(heel, point.call(2.22, 0.39, 1), point.call(2.15, 0.60, 1), ankle, normal, uppers)
	_quad(heel, ankle,
			point.call(1.53, 1.10, 1), point.call(1.16, 1.02, 1), normal, uppers)
	_quad(point.call(1.10, 0.33, 2), point.call(2.23, 0.25, 2),
			point.call(2.22, 0.41, 2), point.call(1.11, 0.50, 2), normal, SAWA_WHITE)
	for i in 3:
		var x := 1.38 + i * 0.16
		var h := 0.78 - 0.06 * i
		_quad(point.call(x, h - 0.10, 2), point.call(x + 0.07, h - 0.12, 2),
				point.call(x + 0.15, h, 2), point.call(x + 0.08, h + 0.02, 2), normal, Color("#374452"))
	_mode = keep


## Sign faces stand proud of the glass and piers. A short hanging sign is used for each corner shop.
func _sawa_shop_sign(bay: Vector2, sill: float, top: float, depth: float, spec: Dictionary) -> void:
	var word := str(spec.get("word", ""))
	if word.is_empty() or spec.has("portal"):
		return
	var u := float(spec.get("sign_m", (bay.x + bay.y) * 0.5))
	var y := minf(sill + 3.24, top - 1.08) + float(spec.get("sign_y", 0.0))
	var width := minf(bay.y - bay.x - 0.48, 7.1)
	var band := Color(str(spec.get("band", "#41413b")))
	var ink := Color(str(spec.get("ink", "#f7f8f6")))
	match str(spec.get("look", "letters")):
		"link":
			var face := -0.095
			_kbox(u - 2.08, u + 2.08, face - 0.21, face, y + 0.10, y + 0.94, SAWA_FRAME)
			for post: float in [u - 1.60, u + 1.60]:
				_kbox(post - 0.045, post + 0.045, face - 0.16, face - 0.06, y + 0.94, top, SAWA_FRAME)
			_sawa_word(word, u, y + 0.19, 0.67, 3.92, face + 0.034)
		"north":
			_kbox(u - width * 0.5, u + width * 0.5, depth + 0.10, depth + 0.29,
					y - 0.11, y + 1.09, Color("#523628"))
			_sawa_word(word, u, y + 0.027, 1.0, width - 0.30, depth + 0.32)
		"lightbox":
			_kbox(u - width * 0.5, u + width * 0.5, depth + 0.125, depth + 0.31,
					y - 0.09, y + 0.74, band, M_MEMBRANE + 0.5)
			_sawa_word(word, u, y + 0.018, 0.62, width - 0.26, depth + 0.34, ink, M_MEMBRANE + 0.5)
		"hanging":
			var half := minf(width * 0.5, 2.17)
			_kbox(u - half, u + half, depth + 0.97, depth + 1.19, y - 0.07, y + 0.64, band)
			for offset: float in [-0.28, 0.28]:
				_kbox(u + offset * width - 0.023, u + offset * width + 0.023,
						depth + 1.03, depth + 1.08, y + 0.64, top, SAWA_FRAME)
			_sawa_word(word, u, y + 0.05, 0.51, half * 2.0 - 0.18, depth + 1.22)
		"sports":
			_kbox(u - width * 0.5, u + width * 0.5, depth + 0.12, depth + 0.31,
					y - 0.14, y + 0.72, Color("#393837"))
			_sawa_word(word, u, y, 0.62, width - 0.28, depth + 0.35, SAWA_WHITE, M_MEMBRANE + 0.5)
		_:
			_sawa_word(word, u, y + 0.19, 0.67, width, depth + 0.23)


## The west ends of the flanks keep their day glass. A muted blue-grey night grid covers
## the shared yellow glass on the street side of the roof step.
func _sawa_link_side(a: Vector2, b: Vector2, out: Vector2, low: float, high: float) -> void:
	var width := kit_front_out(a, b, out)
	var columns := maxi(1, roundi(width / 3.0))
	var rows := maxi(1, roundi((high - low) / 2.7))
	var frame := Color("#30383b")
	var panes := Color("#a1b6bf")
	_kquad(0.0, width, low, high, 0.028, frame, M_NIGHT_LAMP)
	for i in columns:
		var left := width * i / columns + 0.048
		var right := width * (i + 1) / columns - 0.048
		for j in rows:
			var bottom := lerpf(low, high, float(j) / rows) + 0.064
			var top := lerpf(low, high, float(j + 1) / rows) - 0.064
			_sawa_night_fill(Vector2(left, right), bottom, top, 0.030, panes, 0.20 + 0.025 * ((i + j) % 3))


## Street-end glazing turns into each recess. The shallow side windows sit below the
## link's blue-grey flanks and use the same subdued display light.
func _sawa_link_return(west: Vector2, east: Vector2, out: Vector2, g: float) -> void:
	var width := kit_front_out(west, east, out)
	var split := SAWA_LINK_RETURN_BAY if _o == west else width - SAWA_LINK_RETURN_BAY
	var top := g + DTC_BASE
	var middle := _w(width * 0.5, 0.0)
	var grade: float = map.terrain_height(middle.x, middle.y)
	var low := clampf(grade + 0.13, g + 0.14, top - 3.0)
	var high := top - 0.46
	var back := -0.68
	var shadow := Color("#26282b")
	var reveal := _rect(width * 0.5, back * 0.5, width * 0.5, -back * 0.5)
	_mode = M_STONE
	_cap(reveal, low, shadow)
	_soffit(reveal, high, shadow)
	_kquad(0.0, width, minf(g - 0.27, grade - 0.10), low, 0.0, Color("#525050"))
	_kquad(0.0, width, high, top, 0.0, shadow)
	for u: float in [0.0, width]:
		_wall(_w(u, 0.0), _w(u, back), low, high, _a if u == 0.0 else -_a, shadow)
	_kquad(0.0, width, low, high, back, shadow)
	_sawa_night_fill(Vector2(0.0, width), low, high, back, Color("#a1b6bf"), 0.13)
	_kquad(0.0, width, low + 2.42, low + 2.49, -0.025, SAWA_FRAME)
	_kbox(split - 0.057, split + 0.057, back, -0.008, low, high, SAWA_FRAME)
	for u: float in [split * 0.5, (width + split) * 0.5]:
		_sawa_night_fill(Vector2(u - 0.61, u + 0.61), high - 0.21, high - 0.135, -0.258,
				Color("#a1b6bf"), 0.25)
		_sawa_gifts(u, 0.82, low, -0.025, false, int(u > split))


## The two glass leaves and door pulls sit at the back of the entrance. The lit floor
## strip meets the actual pavement under the canopy and rises to the threshold.
func _sawa_link_door(door: float, half: float, sill: float, transom: float, depth: float) -> void:
	for side: float in [-1.0, 1.0]:
		var u := door + side * half * 0.5
		var pane := Vector2(u - half * 0.5 + 0.041, u + half * 0.5 - 0.041)
		var tint := Color("#a4b6ba") if side < 0.0 else Color("#94aaaf")
		_kquad(pane.x, pane.y, sill + 0.03, transom - 0.038, depth - 0.16, tint.darkened(0.34))
		_sawa_night_fill(pane, sill + 0.03, transom - 0.038, depth - 0.16, Color("#dfcfb6"),
				0.32 if side < 0.0 else 0.27)
		_kquad(pane.x, pane.y, sill + 0.14, sill + 0.26, depth - 0.079, SAWA_FRAME)
		var pull := door + side * 0.16
		_kquad(pull - 0.028, pull + 0.028, sill + 0.83, sill + 1.18, depth - 0.053, DTC_ALU)
	var left := _w(door - half + 0.10, -0.06)
	var right := _w(door + half - 0.10, -0.06)
	var back_left := _w(door - half + 0.10, depth - 0.06)
	var back_right := _w(door + half - 0.10, depth - 0.06)
	var left_grade: float = map.terrain_height(left.x, left.y)
	var right_grade: float = map.terrain_height(right.x, right.y)
	# The arcade granite is raised above the terrain at the mouth of the recess.
	var paving_clearance := 0.12
	_mode = M_MEMBRANE + 0.5
	_quad(Vector3(left.x, left_grade + paving_clearance, left.y), Vector3(right.x, right_grade + paving_clearance, right.y),
			Vector3(back_right.x, sill + 0.015, back_right.y), Vector3(back_left.x, sill + 0.015, back_left.y),
			Vector3.UP, Color("#9b8e7d"))
	_mode = M_STONE


## Clothes turn onto the faces of the entrance that a driver sees at a shallow angle.
func _sawa_link_jamb(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var width := kit_front_out(a, b, out)
	var middle := _w(width * 0.5, 0.0)
	var grade: float = map.terrain_height(middle.x, middle.y)
	var sill := clampf(grade + 0.14, g + 0.14, g + DTC_BASE - 3.0)
	var head := g + DTC_BASE - 0.42
	var joinery := Color("#525b60")
	_kquad(0.0, width, minf(g - 0.27, grade - 0.12), sill, 0.0, joinery)
	_kquad(0.0, width, head, g + DTC_BASE, 0.0, joinery)
	_kquad(0.0, width, sill, head, -0.31, Color("#918777"), M_MEMBRANE + 0.5)
	for u: float in [0.052, width * 0.5, width - 0.052]:
		_kquad(u - 0.045, u + 0.045, sill, head, 0.0, joinery)
	_kquad(0.0, width, sill + 2.45, sill + 2.51, -0.026, joinery)
	_kquad(0.18, width - 0.18, head - 0.25, head - 0.17, -0.08, Color("#baab96"), M_MEMBRANE + 0.5)
	_sawa_clothes(width * 0.5, width * 0.36, sill, -0.145, false, 0)


## The red trim belongs to the upper glass. The street entrance is behind the canopy.
func _sawa_link(width: float, g: float, h: float, spec: Dictionary, campaigns: SawaAds.Tile) -> void:
	var margin := minf(0.72, width * 0.13)
	var bay := Vector2(margin, width - margin)
	var low := g + 5.94
	var high := g + h - 0.47
	var trim := 0.25
	var glass := Vector2(bay.x + trim, bay.y - trim)
	_sawa_grid(Vector2(0.0, bay.x), low, high, -0.11, false)
	_sawa_grid(Vector2(bay.y, width), low, high, -0.11, false)
	_sawa_grid(glass, low + trim, high - trim, 0.0, true, true)
	_sawa_sales(glass, low + trim, high - trim, 0.0, false, true)
	var entrance := SAWA_LINK_RECESS
	var shadow := Color("#535657")
	var door := minf(bay.x + 3.0, width * 0.5)
	var entry := spec.merged({"sign_m": door + 0.55, "look": "link", "link_entry": true, "lit_back": true,
			"colour": "#9faaa9"}, true)
	var display_end := door - 1.42
	_sawa_shop(Vector2(bay.x, display_end), entrance, g, g + DTC_BASE,
			{"goods": "mannequin", "colour": "#b8bbb0", "light": "#f2debd", "lit_back": true})
	_sawa_shop(Vector2(display_end, bay.y), entrance, g, g + DTC_BASE, entry, PackedFloat32Array([door]))
	_kbox(0.0, width, -entrance, -0.085, g + DTC_BASE, low, shadow)
	_kbox(bay.x, bay.y, -0.10, 0.23, low - 0.14, low - 0.025, SAWA_RED)
	_kbox(0.0, width, -0.19, 0.15, high + 0.03, g + h, DTC_ALU)
	# Keep the faces around the entrance and its collision. The outer faces are the return glazing.
	var origin := _o
	var end := _w(width, 0.0)
	for jamb: Vector2 in [Vector2(0.0, bay.x), Vector2(bay.y, width)]:
		var inner := jamb.y if jamb.x == 0.0 else jamb.x
		_kquad(jamb.x, jamb.y, g - 0.27, g + DTC_BASE, -0.035, shadow)
		_collide_low(_rect((jamb.x + jamb.y) * 0.5, -entrance * 0.5,
				(jamb.y - jamb.x) * 0.5, entrance * 0.5), 4.0)
		_sawa_link_jamb(_w(inner, -0.035), _w(inner, -entrance),
				_a if jamb.x == 0.0 else -_a, g)
		kit_front(origin, end)
	for edge: Vector2 in [Vector2(bay.x, glass.x), Vector2(glass.y, bay.y)]:
		_kquad(edge.x, edge.y, low + trim, high - trim, 0.051, SAWA_LINK_RED, M_MEMBRANE + 0.5)
	for y: float in [low, high - trim]:
		_kquad(bay.x, bay.y, y, y + trim, 0.051, SAWA_LINK_RED, M_MEMBRANE + 0.5)
	# The complete surround lights after dusk, with the painted face visible by day.
	var red := Color("#e71b11")
	for edge: Vector2 in [Vector2(bay.x, glass.x), Vector2(glass.y, bay.y)]:
		_kquad(edge.x, edge.y, low + trim, high - trim, 0.079, red, M_NIGHT_LAMP)
	for y: float in [low, high - trim]:
		_kquad(bay.x, bay.y, y, y + trim, 0.079, red, M_NIGHT_LAMP)
	_sawa_fringe(width, low - 0.14, 0.25, campaigns)
	var shift := minf(0.90, (glass.y - glass.x) * 0.25)
	var sign_u := (bay.x + bay.y) * 0.5 + shift
	var sign_width := 2.0 * (minf(glass.y - sign_u, sign_u - glass.x) - 0.35)
	_sawa_word(str(spec.get("word", "")), sign_u, g + 10.38, 2.24, sign_width, 0.089, Color.WHITE)


## The furniture stays in the landmark mesh (the two metro stairs are mw_cen's). The granite around them is drawn
## with the rest of the ground, and the map still owns the street lamps.
func _sawa_forecourt(width: float, g: float) -> void:
	var keep_roof := _no_roof
	_no_roof = true
	_mode = M_STONE
	var tree_metres := [51.0, 57.1, 63.5, 80.0, 94.1, 100.4]
	for i in tree_metres.size():
		var m: float = tree_metres[i]
		var shift := 1.40 if i in [2, 5] else 0.0
		_sawa_tree(m * width / SAWA_PHOTO_RUN + shift, 6.55 if i == 3 else 7.15, i)
	_sawa_column(23.7 * width / SAWA_PHOTO_RUN, 4.71, true)
	_sawa_column(60.0 * width / SAWA_PHOTO_RUN + 1.5, 5.75)
	for m: float in [18.5, 21.4, 24.5]:
		_sawa_planter(m * width / SAWA_PHOTO_RUN, 7.56, true)
	for m: float in [10.9, 104.1, 108.7, 116.5, 122.0]:
		var u := m * width / SAWA_PHOTO_RUN if m <= SAWA_PHOTO_RUN else width + (m - SAWA_PHOTO_RUN) * 1.10
		_sawa_planter(u, 6.96 if m < 102.0 else 7.44)
	var stop := _w(41.15 * width / SAWA_PHOTO_RUN, 7.62)
	var y: float = map.terrain_height(stop.x, stop.y)
	_prism(_circle(stop, 0.064, 6), y, y + 3.10, SAWA_FRAME, Color.TRANSPARENT, M_STONE)
	_lbox(41.15 * width / SAWA_PHOTO_RUN, 7.63, 0.18, 0.037, y + 2.56, y + 3.08, Color("#f5ede0"))
	_kquad(41.15 * width / SAWA_PHOTO_RUN - 0.15, 41.15 * width / SAWA_PHOTO_RUN + 0.15,
			y + 2.87, y + 3.02, 7.705, Color("#476d89"))
	_g = g
	_no_roof = keep_roof


## One trunk in a wooden seat around the bed. The clipped crowns have rounded corners
## and a 0.4 m bevel above and below the leafy band.
func _sawa_tree(u: float, v: float, index: int) -> void:
	var p := _w(u, v)
	var y: float = map.terrain_height(p.x, p.y)
	var low := y + 1.92 + (index % 3 - 1) * 0.09
	var high := low + 1.89 + (index % 4 - 1) * 0.09
	var reach := 1.62 + (index * 3 % 5) * 0.052
	var spread := 0.89 + (index * 7 % 3) * 0.035
	var trunk := _circle(p, 0.145, 6)
	_prism(trunk, y + 0.05, low + 0.27, Color("#5c4940"), Color.TRANSPARENT, M_STONE)
	_collide_low(trunk, low - y + 0.12)
	var rings: Array[PackedVector2Array] = []
	for bevel: float in [0.32, 0.0]:
		var ring := PackedVector2Array()
		var half := Vector2(reach - bevel, spread - bevel)
		for corner in 4:
			var start := (corner - 1) * PI * 0.5
			var middle := Vector2.from_angle(start + PI * 0.25).sign() * (half - Vector2.ONE * 0.35)
			for i in 3:
				var q := middle + Vector2.from_angle(start + i * PI * 0.25) * 0.35
				q += Vector2(0.042 * sin(4.0 * corner + i + index), 0.035 * cos(4.0 * corner + i + index))
				ring.append(_w(u + q.x, v + q.y))
		rings.append(ring)
	var ink := Color("#3e5533").lerp(Color("#516441"), (index * 3 % 7) / 6.0)
	_frustum(rings[0], low, rings[1], low + 0.40, ink.darkened(0.12), Color.TRANSPARENT)
	_frustum(rings[1], low + 0.40, rings[1], high - 0.40, ink, Color.TRANSPARENT)
	_frustum(rings[1], high - 0.40, rings[0], high, ink.lightened(0.06), ink.lightened(0.09))
	_soffit(rings[0], low, ink.darkened(0.17))
	var wood := Color("#92704e")
	# Turn the last seat across the kerb and centre it just north of the trunk to clear the planter.
	var across := index == 5
	var seat_u := u - 0.12 if across else u
	var foot := _rect(seat_u, v, 0.75 if across else 1.23, 1.23 if across else 0.75)
	var base := _ground_under(foot) - 0.20
	_prism(foot, base, y + 0.31, wood.darkened(0.34), Color("#625446"), M_STONE, M_STONE)
	_collide_span(foot, base, y + 0.47)
	for side: float in [-0.59, 0.59]:
		_lbox(seat_u + side if across else seat_u, v if across else v + side,
				0.16 if across else 1.23, 1.23 if across else 0.16, y + 0.31, y + 0.47, wood)
	for end: float in [-1.065, 1.065]:
		_lbox(seat_u if across else seat_u + end, v + end if across else v,
				0.43 if across else 0.165, 0.165 if across else 0.43, y + 0.31, y + 0.47, wood.lightened(0.04))


## A street-facing orange print in the north stair's grey drum; the other column keeps its panels.
func _sawa_column(u: float, v: float, north := false) -> void:
	var p := _w(u, v)
	var y: float = map.terrain_height(p.x, p.y)
	var foot := _circle(p, 0.67, 12)
	_prism(foot, y, y + 0.28, Color("#6f6e67"), Color.TRANSPARENT, M_STONE)
	var ring := _circle(p, 0.56, 12)
	_prism(_circle(p, 0.52, 12), y + 0.25, y + 4.02, Color("#615b50"), Color.TRANSPARENT, M_STONE)
	var colours := [Color("#d2b377"), Color("#9b5f58"), Color("#647b83"), Color("#384d49")]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		if north:
			_mode = M_PAVILION + 0.96875
			var glass := Color("#686d70")
			if normal.dot(_b) > 0.65:
				_wall(a, b, y + 0.27, y + 1.02, normal, glass)
				_wall(a, b, y + 3.34, y + 4.01, normal, glass)
				_mode = M_MEMBRANE + 0.5
				_wall(a, b, y + 1.02, y + 3.34, normal, Color("#d17a37"))
				_sawa_column_print(a, b, normal, p, y)
			else:
				_wall(a, b, y + 0.27, y + 4.01, normal, glass)
			continue
		for j in 3:
			_mode = M_MEMBRANE
			var low := y + 0.30 + 1.23 * j
			_wall(a, b, low, low + 1.18, normal, colours[(i / 3 + j) % colours.size()])
	_mode = M_STONE
	_prism(_circle(p, 0.70, 12), y + 4.00, y + 4.30, Color("#c3c0b6"), Color("#e2e0d2"), M_STONE, M_STONE)
	_collide_low(foot, 4.3)


## Clip the boar, star and text blocks to each of the drum's existing orange facets.
func _sawa_column_print(a: Vector2, b: Vector2, normal: Vector2, centre: Vector2, y: float) -> void:
	var x0 := (a - centre).dot(_a)
	var x1 := (b - centre).dot(_a)
	var edge := PackedVector2Array([Vector2(x0, 1.02), Vector2(x1, 1.02),
			Vector2(x1, 3.34), Vector2(x0, 3.34)])
	var boar := PackedVector2Array([Vector2(-0.39, 2.07), Vector2(-0.37, 2.55), Vector2(-0.40, 3.02),
			Vector2(-0.20, 2.82), Vector2(-0.06, 3.07), Vector2(0.03, 2.76), Vector2(0.14, 2.50),
			Vector2(0.37, 2.43), Vector2(0.36, 2.21), Vector2(0.08, 2.09), Vector2(-0.07, 1.98)])
	var star := PackedVector2Array()
	for i in 10:
		var tip := Vector2.from_angle(PI * 0.5 + i * TAU / 10.0)
		star.append(Vector2(0.28, 2.88) + tip * (0.15 if i % 2 == 0 else 0.060))
	var artwork: Array[PackedVector2Array] = [boar, star]
	for bar: Vector2 in [Vector2(-0.33, -0.17), Vector2(-0.13, 0.08), Vector2(0.12, 0.35)]:
		artwork.append(PackedVector2Array([Vector2(bar.x, 1.53), Vector2(bar.y, 1.53),
				Vector2(bar.y, 1.70), Vector2(bar.x, 1.70)]))
	var n := Vector3(normal.x, 0.0, normal.y)
	for i in artwork.size():
		var ink := Color("#4b2d28") if i == 0 else Color("#ffe1a3")
		for strip: PackedVector2Array in Geometry2D.intersect_polygons(artwork[i], edge):
			var indices := Geometry2D.triangulate_polygon(strip)
			var points := PackedVector3Array()
			for point in strip:
				var world := a.lerp(b, inverse_lerp(x0, x1, point.x)) + _b * 0.036
				points.append(Vector3(world.x, y + point.y, world.y))
			for j in range(0, indices.size(), 3):
				_tri(points[indices[j]], points[indices[j + 1]], points[indices[j + 2]], n, ink,
						-Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0, false)


## Shallow concrete bowls and loose shrubs. The car hits the concrete oval and never the leaves.
func _sawa_planter(u: float, v: float, round_bowl := false) -> void:
	var p := _w(u, v)
	var y: float = map.terrain_height(p.x, p.y)
	var outer := PackedVector2Array()
	var base := PackedVector2Array()
	for i in 14:
		var angle := TAU * i / 14.0
		var q := Vector2(cos(angle) * (0.76 if round_bowl else 1.54), sin(angle) * 0.74)
		outer.append(_w(u + q.x, v + q.y))
		base.append(_w(u + q.x * 0.86, v + q.y * 0.86))
	_frustum(base, _ground_under(base) - 0.20, outer, y + 0.47, Color("#aea99a"), Color("#aaa492"))
	for i in (5 if round_bowl else 7):
		var x := u + (i - 3) * 0.37
		var bush := _w(u + 0.29 * cos(i * TAU / 5.0), v + 0.29 * sin(i * TAU / 5.0)) if round_bowl \
				else _w(x, v + sin(i * 23.4) * 0.27)
		var r := 0.32 + 0.06 * (i % 3)
		var top := y + 0.88 + 0.14 * (i % 4)
		var shrub := Color("#596442").lightened((i % 4) * 0.043)
		_frustum(_circle(bush, r * 0.68, 6), y + 0.44, _circle(bush, r, 6), top - 0.19, shrub.darkened(0.08), Color.TRANSPARENT)
		_frustum(_circle(bush, r, 6), top - 0.19, _circle(bush, r * 0.43, 6), top, shrub, shrub.lightened(0.13))
	_collide_low(outer, 0.51)


## F 2026-12-01, the aerial of Domy Towarowe Centrum: the raised crown occurs only on Junior's
## north end and Wars's south half. DTC_TOP_IN clears the sides, DTC_TOP_END the
## exposed outer end, and an extra street-side cut leaves the continuous sedum strip visible.
func _dtc_top(outline: PackedVector2Array, store: String) -> PackedVector2Array:
	var inset := Geometry2D.offset_polygon(outline, -DTC_TOP_IN, Geometry2D.JOIN_MITER)
	if inset.is_empty():
		return PackedVector2Array()
	var lo := INF
	var hi := -INF
	var street := INF
	var back := -INF
	var c := _centre(outline)
	for q in outline:
		var s := (q - c).dot(DTC_SOUTH)
		lo = minf(lo, s)
		hi = maxf(hi, s)
		street = minf(street, q.dot(DTC_EAST))
		back = maxf(back, q.dot(DTC_EAST))
	var across := Vector2(-DTC_SOUTH.y, DTC_SOUTH.x)
	# F 2026-12-01 (the aerial at dusk): the top storey runs nearly the whole length of every store.
	var a := lo + DTC_TOP_END
	var b := hi - DTC_TOP_END
	var band := PackedVector2Array([c + DTC_SOUTH * a - across * 60.0, c + DTC_SOUTH * b - across * 60.0,
			c + DTC_SOUTH * b + across * 60.0, c + DTC_SOUTH * a + across * 60.0])
	var crown := _largest(Geometry2D.intersect_polygons(inset[0], band))
	# DTC_EAST is the across-store coordinate; its low side is Marszałkowska.
	var side := PackedVector2Array([
			DTC_SOUTH * (c.dot(DTC_SOUTH) + lo - 2.0) + DTC_EAST * (street + 3.8),
			DTC_SOUTH * (c.dot(DTC_SOUTH) + hi + 2.0) + DTC_EAST * (street + 3.8),
			DTC_SOUTH * (c.dot(DTC_SOUTH) + hi + 2.0) + DTC_EAST * (back + 2.0),
			DTC_SOUTH * (c.dot(DTC_SOUTH) + lo - 2.0) + DTC_EAST * (back + 2.0)])
	crown = _largest(Geometry2D.intersect_polygons(crown, side))
	if crown.size() < 3:
		return PackedVector2Array()
	# Rounded corners: draw it in and out again with round joins.
	var in_ := Geometry2D.offset_polygon(crown, -DTC_TOP_ROUND, Geometry2D.JOIN_MITER)
	if not in_.is_empty():
		var out_ := Geometry2D.offset_polygon(in_[0], DTC_TOP_ROUND, Geometry2D.JOIN_ROUND)
		if not out_.is_empty() and _area(out_[0]) > _area(crown) * 0.85:
			return out_[0]
	return crown


## F 2026-12-01 (the aerial at dusk): the set-back top storey is a strip of dark glass, then a
## screen of vertical timber slats with glass behind, under a rounded silver coping that overhangs.
func _dtc_crown(top: PackedVector2Array, y0: float) -> void:
	var none := Color(0, 0, 0, 0)
	var y := y0 + DTC_TOP
	var glass_top := y0 + 0.95
	var slat_top := y - 0.55
	var cop := Geometry2D.offset_polygon(top, 0.35, Geometry2D.JOIN_ROUND)
	# The slats end inside the coping. Only a crown without coping needs to cap its slats.
	var slat_cap := DTC_SLAT.lightened(0.1) if cop.is_empty() else none
	_prism(top, y0, slat_top, DTC_SHOP, none, M_PAVILION)
	# The slats: 0.09 m timber fins every 0.55 m, standing 0.12 m off the glass.
	_mode = M_STONE
	for i in top.size():
		var a := top[i]
		var b := top[(i + 1) % top.size()]
		var run := a.distance_to(b)
		if run < 0.6:
			continue
		var d := (b - a) / run
		var o := _out(top, a, b)
		var n := int(run / 0.55)
		for k in n:
			var p := a + d * (0.275 + 0.55 * k) + o * 0.12
			_prism(PackedVector2Array([p - d * 0.045, p + d * 0.045, p + d * 0.045 + o * 0.16, p - d * 0.045 + o * 0.16]),
					glass_top, slat_top, DTC_SLAT, slat_cap, M_STONE, M_STONE)
	# The coping: a silver band 0.55 m deep, out 0.35 m over the slats, its corners round.
	if not cop.is_empty():
		_prism(cop[0], slat_top, y, DTC_ALU, DTC_TOP_ROOF, M_STONE, M_STONE)


## Sawa's narrow pavilion can carry a fitting only when its whole footprint fits.
func _dtc_lift(p: Vector2, top: PackedVector2Array, height: float,
		footprint := PackedVector2Array()) -> float:
	if top.size() < 3 or not Geometry2D.is_point_in_polygon(p, top):
		return 0.0
	return height if footprint.is_empty() or _roof_fits(footprint, top) else 0.0


## The arcade's ceiling (F's photo of the pasaż): a row of small recessed lights down the middle of
## the white soffit, between the cantilever's edge and the shop glass, and a few dark dome cameras.
## Flat quads and tiny prisms only (about 2 tris a light).
func _dtc_ceiling(outline: PackedVector2Array, shop: PackedVector2Array, g: float) -> void:
	var y := g + DTC_BASE - 0.07
	var col := Color("#6c7074")
	var c := _centre(outline)
	var across := Vector2(-DTC_SOUTH.y, DTC_SOUTH.x)
	var lo := INF
	var hi := -INF
	for q in outline:
		var sv := (q - c).dot(DTC_SOUTH)
		lo = minf(lo, sv)
		hi = maxf(hi, sv)
	# The street-side row: a ray in from the street face finds the edge and the glass.
	var n := 0
	var sv := lo + 5.0
	while sv < hi - 4.0:
		var from := c + DTC_SOUTH * sv + DTC_EAST * -60.0
		var edge := _dtc_ray(outline, from, DTC_EAST, 120.0)
		var glass := _dtc_ray(shop, from, DTC_EAST, 120.0)
		if not edge.is_empty() and not glass.is_empty():
			var e: Vector2 = edge[0]
			var gl: Vector2 = glass[0]
			if e.distance_to(gl) > 2.0 and e.distance_to(gl) < 8.0:
				var p := e.lerp(gl, 0.5)
				var h := 0.16
				_mode = M_LAMP
				_quad(Vector3(p.x - h, y, p.y - h), Vector3(p.x + h, y, p.y - h), Vector3(p.x + h, y, p.y + h), Vector3(p.x - h, y, p.y + h), Vector3.DOWN, Color("#fff4d6"))
				if n % 5 == 2:
					_mode = M_STONE
					_prism(_square(e.lerp(gl, 0.3), 0.2), y - 0.35, y + 0.02, col, col, M_STONE, M_STONE)
				n += 1
		sv += 6.0
	_mode = M_STONE


## Junior's silver hanging cube marks the south end of the arcade on two sides.
## The green lettering uses the store's in-game name.
func _dtc_cube(outline: PackedVector2Array, g: float) -> void:
	var spot := _dtc_spot(outline, "west", 0.97, 0.0)
	if spot.is_empty():
		return
	var o: Vector2 = spot[2]
	var d: Vector2 = spot[1]
	var m: Vector2 = (spot[0] as Vector2) + o * 0.8 - d * 2.2   # hangs a little in from the corner
	var h := 1.5
	var y0 := g + DTC_BASE - 3.1
	var y1 := g + DTC_BASE - 0.05
	var steel := Color("#aeb4b6")
	_mode = M_STONE
	_prism(PackedVector2Array([m - d * h - o * h, m + d * h - o * h, m + d * h + o * h, m - d * h + o * h]), y0, y1, steel, steel.darkened(0.1), M_STONE, M_STONE)
	for face: Array in [[o, d], [d, -o]]:
		var n: Vector2 = face[0]
		var t: Vector2 = face[1]
		var cc := m + n * h
		kit_front_out(cc - t * h, cc + t * h, n)
		kit_letters("JUNIOREK", h, (y0 + y1) * 0.5 - 0.22, 0.40, Color("#42834b"), M_LAMP)


## The white box on the roof at the corner (F's photos: a rooftop sign box with the city's logo and
## a lit word), parody: a plain white box with CITY in blue, facing the street.
func _dtc_corner_box(outline: PackedVector2Array, y: float) -> void:
	var spot := _dtc_spot(outline, "west", 0.97, 8.0)
	if spot.is_empty():
		return
	var o: Vector2 = spot[2]
	var d: Vector2 = spot[1]
	var m: Vector2 = (spot[0] as Vector2) - o * 2.4 - d * 5.0
	var w := 4.2
	_prism(PackedVector2Array([m - d * w - o * 1.2, m + d * w - o * 1.2, m + d * w + o * 1.2, m - d * w + o * 1.2]), y, y + 5.8,
			Color("#e9ebe9"), Color("#cfd4d6"), M_STONE, M_STONE)
	signs.append(["CITY", Vector3(m.x + o.x * 1.25, y + 2.2, m.y + o.y * 1.25), Vector3(o.x, 0.0, o.y), 0.7 * 2.0 * w / Neon.length_of("CITY"), Color(0.2, 0.5, 0.9)])


## How far east Marszałkowska's face of a store stands (its least DTC_EAST coordinate).
func _dtc_street(outline: PackedVector2Array) -> float:
	var street := INF
	for q in outline:
		street = minf(street, q.dot(DTC_EAST))
	return street


## F 2026-12-01, the aerial of Domy Towarowe Centrum: paired square roof lights, vents, plant
## boxes and a long service walk sit on every main roof; Wars's
## raised south crown alone gets the field of small dark perforations.
func _dtc_roof(outline: PackedVector2Array, top: PackedVector2Array, y: float, store: String) -> void:
	var crown_height := SAWA_CROWN if store == "Sawa" else DTC_TOP
	var c := _centre(outline)
	var across := Vector2(-DTC_SOUTH.y, DTC_SOUTH.x)
	var lo := INF
	var hi := -INF
	for q in outline:
		var s := (q - c).dot(DTC_SOUTH)
		lo = minf(lo, s)
		hi = maxf(hi, s)
	var inset := _largest(Geometry2D.offset_polygon(outline, -1.1, Geometry2D.JOIN_MITER))
	if inset.size() < 3:
		return
	# A narrow raised service path along the back half of the roof.
	var walk_band := PackedVector2Array([
			c + DTC_SOUTH * (lo + 2.0) - across * 3.2,
			c + DTC_SOUTH * (hi - 2.0) - across * 3.2,
			c + DTC_SOUTH * (hi - 2.0) - across * 4.4,
			c + DTC_SOUTH * (lo + 2.0) - across * 4.4])
	var walk := _largest(Geometry2D.intersect_polygons(inset, walk_band))
	if walk.size() >= 3:
		_prism(walk, y + 0.03, y + 0.13, DTC_ALU.darkened(0.18), DTC_ALU, M_STONE, M_STONE)
	# Pairs of roof lights occupy the middle clear strip; every fourth station is a vent.
	var line := c + across * 0.2
	var n := 0
	var s := lo + 7.0
	while s < hi - 5.0:
		var p := line + DTC_SOUTH * s
		if n % 4 == 2:
			var vent := p - across * 2.0
			if Geometry2D.is_point_in_polygon(vent, inset):
				var footprint := _oriented_box(vent, DTC_SOUTH, across, 2.0, 1.0) if store == "Sawa" else PackedVector2Array()
				_dtc_vent(vent, y + _dtc_lift(vent, top, crown_height, footprint) + 0.04)
		else:
			for off: float in [-1.55, 1.55]:
				var q := p + across * off
				if Geometry2D.is_point_in_polygon(q, inset):
					var ring := _rot_square(q, 1.05)
					var ly := y + _dtc_lift(q, top, crown_height, ring if store == "Sawa" else PackedVector2Array())
					_prism(ring, ly + 0.04, ly + 0.42, DTC_ALU, DTC_SKY, M_STONE, M_GLASS_ROOF)
		s += 14.0
		n += 1
	# Three plant housings step down the back side without making another continuous upper band.
	for f: float in [0.18, 0.50, 0.82]:
		var q := c + DTC_SOUTH * lerpf(lo + 3.5, hi - 3.5, f) - across * 6.0
		if Geometry2D.is_point_in_polygon(q, inset):
			var ring := _rot_square(q, 1.55)
			var ly := y + _dtc_lift(q, top, crown_height, ring if store == "Sawa" else PackedVector2Array())
			_prism(ring, ly + 0.04, ly + 1.7, Color("#a3aaac"), Color("#8d9497"), M_STONE, M_STONE)
	var rows_o := DTC_SOUTH * (c.dot(DTC_SOUTH) + lo) + DTC_EAST * _dtc_street(outline)
	var rows: Array = DTC_ROOF_ROWS.get(store, [])
	var row_y := func(p: Vector2) -> float: return y + _dtc_lift(p, top, crown_height)
	if store == "Sawa":
		# A fitting stands on the raised crown only when all its corners do.
		var on_crown := func(r: Array) -> bool: return _roof_fits(_oriented_box(rows_o + DTC_SOUTH * float(r[1])
				+ DTC_EAST * float(r[2]), DTC_SOUTH, DTC_EAST, float(r[3]), float(r[4])), top)
		_roof_rows(top, rows_o, DTC_SOUTH, DTC_EAST, func(_p: Vector2) -> float: return y + crown_height,
				rows.filter(on_crown))
		rows = rows.filter(func(r: Array) -> bool: return not on_crown.call(r))
		row_y = func(_p: Vector2) -> float: return y
	_roof_rows(inset, rows_o, DTC_SOUTH, DTC_EAST, row_y, rows)
	# Junior has compact plant on its north crown; Wars has the dotted/grid roof seen at Widok.
	if store == "Junior" and top.size() >= 3:
		var tc := _centre(top)
		for off: float in [-2.2, 2.2]:
			var q := tc + DTC_SOUTH * off
			if Geometry2D.is_point_in_polygon(q, top):
				_prism(_rot_square(q, 1.15), y + DTC_TOP + 0.04, y + DTC_TOP + 1.35,
						Color("#a3aaac"), Color("#8d9497"), M_STONE, M_STONE)
	elif store == "Wars" and top.size() >= 3:
		var tlo := INF
		var thi := -INF
		var elo := INF
		var ehi := -INF
		for q in top:
			tlo = minf(tlo, q.dot(DTC_SOUTH))
			thi = maxf(thi, q.dot(DTC_SOUTH))
			elo = minf(elo, q.dot(DTC_EAST))
			ehi = maxf(ehi, q.dot(DTC_EAST))
		_mode = M_STONE
		for i in 9:
			for j in 5:
				var q := (DTC_SOUTH * lerpf(tlo + 1.0, thi - 1.0, (i + 0.5) / 9.0)
						+ DTC_EAST * lerpf(elo + 1.0, ehi - 1.0, (j + 0.5) / 5.0))
				if not Geometry2D.is_point_in_polygon(q, top):
					continue
				var dot := _rot_square(q, 0.16)
				var dy := y + DTC_TOP + 0.06
				_quad(Vector3(dot[0].x, dy, dot[0].y), Vector3(dot[1].x, dy, dot[1].y),
						Vector3(dot[2].x, dy, dot[2].y), Vector3(dot[3].x, dy, dot[3].y),
						Vector3.UP, DTC_TOP_ROOF.darkened(0.38))


## Every corner of a fitting needs a supporting roof.
func _roof_fits(ring: PackedVector2Array, roof: PackedVector2Array) -> bool:
	for q in ring:
		if roof.size() < 3 or not Geometry2D.is_point_in_polygon(q, roof):
			return false
	return true


## A square of half side h with its sides along and across the stores.
func _rot_square(c: Vector2, h: float) -> PackedVector2Array:
	var a := Vector2(-DTC_SOUTH.y, DTC_SOUTH.x)
	return PackedVector2Array([c - DTC_SOUTH * h - a * h, c + DTC_SOUTH * h - a * h, c + DTC_SOUTH * h + a * h, c - DTC_SOUTH * h + a * h])


## A curved half-cylinder vent on the roof, 2 m across and 4 m long along the store.
func _dtc_vent(p: Vector2, y: float) -> void:
	var a := Vector2(-DTC_SOUTH.y, DTC_SOUTH.x)
	var seg := 6
	var col := Color("#b4babd")
	_mode = M_STONE
	var e0 := p - DTC_SOUTH * 2.0
	var e1 := p + DTC_SOUTH * 2.0
	for k in seg:
		var t0 := PI * k / seg
		var t1 := PI * (k + 1) / seg
		var o0 := a * cos(t0)
		var o1 := a * cos(t1)
		var h0 := sin(t0)
		var h1 := sin(t1)
		var nm := (t0 + t1) * 0.5
		var n := Vector3(a.x * cos(nm), sin(nm), a.y * cos(nm))
		_quad(Vector3((e0 + o0).x, y + h0, (e0 + o0).y), Vector3((e1 + o0).x, y + h0, (e1 + o0).y),
				Vector3((e1 + o1).x, y + h1, (e1 + o1).y), Vector3((e0 + o1).x, y + h1, (e0 + o1).y), n, col)
		for e: Vector2 in [e0, e1]:
			var out := -DTC_SOUTH if e == e0 else DTC_SOUTH
			var nn := Vector2(-1, -1)
			_tri(Vector3(e.x, y, e.y), Vector3((e + o0).x, y + h0, (e + o0).y), Vector3((e + o1).x, y + h1, (e + o1).y),
					Vector3(out.x, 0, out.y), col.darkened(0.1), nn, nn, nn, -1.0)


## Where a sign `w` m wide goes on the face of `poly` that looks along the file's `face` ("west" is
## the street), `at` 0..1 from its left end to its right as read from outside: a ray in from
## outside finds the wall there (the outlines jog, so the wall is found, not assumed).
## [point on the wall, along the wall (to the reader's right), the wall's outward normal, the
## face's length], or [] when the ray meets no wall facing that way.
func _dtc_spot(poly: PackedVector2Array, face: String, at: float, w: float) -> Array:
	var want := _dtc_dir(face)
	var right := Vector2(want.y, -want.x)
	var lo := INF
	var hi := -INF
	var top := -INF
	for q in poly:
		lo = minf(lo, q.dot(right))
		hi = maxf(hi, q.dot(right))
		top = maxf(top, q.dot(want))
	var r := (lo + hi) * 0.5
	if hi - lo > w + 0.6:
		r = lerpf(lo + w * 0.5 + 0.3, hi - w * 0.5 - 0.3, clampf(at, 0.0, 1.0))
	var hit := _dtc_ray(poly, right * r + want * (top + 1.0), -want, 80.0)
	if hit.is_empty() or (hit[1] as Vector2).dot(want) < 0.8:
		return []
	var o: Vector2 = hit[1]
	return [hit[0], Vector2(o.y, -o.x), o, hi - lo]


## The first edge of `poly` a ray from `from` along `dir` meets within `far` m: [the point, that
## edge's outward normal, edge index], or [].
func _dtc_ray(poly: PackedVector2Array, from: Vector2, dir: Vector2, far: float) -> Array:
	var best := INF
	var out := []
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var hit: Variant = Geometry2D.segment_intersects_segment(from, from + dir * far, a, b)
		if hit != null and from.distance_to(hit as Vector2) < best:
			best = from.distance_to(hit as Vector2)
			out = [hit as Vector2, _out(poly, a, b), i]
	return out


## Lines of lit letters (the neon atlas) centred at `at` on a face with outward normal `o`, between
## y0 and y1, at most `w` m wide and `cap` m a row.
func _dtc_words(lines: Array, at: Vector2, o: Vector2, y0: float, y1: float, w: float, cap: float, ink: Color) -> void:
	if lines.is_empty():
		return
	var row := Neon.ROW_H * Neon.PIXEL
	var k := minf(cap, 0.85 * (y1 - y0) / lines.size()) / row
	for l: String in lines:
		k = minf(k, 0.8 * w / Neon.length_of(l))
	var step := row * k
	var y := (y0 + y1) * 0.5 - 0.5 * step * lines.size()
	for i in range(lines.size() - 1, -1, -1):
		signs.append([str(lines[i]), Vector3(at.x, y, at.y), Vector3(o.x, 0.0, o.y), k, ink])
		y += step


## The printed ad banners (the Mac photo check; what they say: data/eastern_wall_shops.json): big
## posters the curtain wall's height (or the top storey's), 0.2 m proud of the glass, each a colour
## with its words lit on it.
func _dtc_banners(outline: PackedVector2Array, top: PackedVector2Array, g: float, list: Array) -> void:
	for spec: Dictionary in list:
		var on_top := bool(spec.get("top", false))
		var raised := on_top and top.size() >= 3
		# Sawa has no raised crown in the aerial; keep its former crown advert on the upper
		# curtain wall instead of retaining a false storey or silently dropping the artwork.
		var poly := top if raised else outline
		if poly.size() < 3:
			continue
		var w := float(spec.get("w", 10.0))
		var spot := _dtc_spot(poly, str(spec.get("face", "south")), float(spec.get("at", 0.5)), w)
		if spot.is_empty() or float(spot[3]) < (5.0 if on_top else 12.0):
			continue
		var m: Vector2 = spot[0]
		var dir: Vector2 = spot[1]
		var o: Vector2 = spot[2]
		w = minf(w, float(spot[3]) * 0.85)
		var y0 := g + (DTC_BODY + 0.4 if raised else DTC_BASE + DTC_FASCIA + 0.4)
		var y1 := g + (DTC_BODY + DTC_TOP - 0.3 if raised else DTC_BODY - DTC_CORNICE - 0.4)
		if on_top and not raised:
			y0 = g + DTC_BODY - DTC_CORNICE - 2.8
			y1 = g + DTC_BODY - DTC_CORNICE - 0.4
		if spec.has("y0"):
			y0 = g + float(spec["y0"])
		if spec.has("y1"):
			y1 = g + float(spec["y1"])
		var q0 := m - dir * w * 0.5 + o * 0.2
		var q1 := m + dir * w * 0.5 + o * 0.2
		var p0 := m - dir * w * 0.5
		var p1 := m + dir * w * 0.5
		var col := Color(str(spec.get("bg", "#c8322e")))
		_mode = M_MEMBRANE + 0.5
		_quad(Vector3(q0.x, y0, q0.y), Vector3(q1.x, y0, q1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y1, q0.y), Vector3(o.x, 0, o.y), col)
		_mode = M_STONE
		_quad(Vector3(q0.x, y1, q0.y), Vector3(q1.x, y1, q1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), Vector3.UP, col.darkened(0.2))
		var lines: Array = spec.get("lines", [])
		var ink := Color(str(spec.get("ink", "#ffffff")))
		var emblem := str(spec.get("emblem", ""))
		if not emblem.is_empty():
			kit_front_out(p0, p1, o)
			_dtc_banner_emblem(emblem, w, y0, y1)
			y1 = lerpf(y0, y1, 0.34)
		if bool(spec.get("print", false)) and not lines.is_empty():
			kit_front_out(p0, p1, o)
			var row_h := (y1 - y0) / lines.size()
			for i in lines.size():
				var head := y1 - i * row_h
				_centre_front_word(str(lines[i]), Vector2(w * 0.09, w * 0.91), Vector2(head - row_h, head),
						0.26, ink, 1.45, M_MEMBRANE + 0.5)
		else:
			_dtc_words(lines, m + o * 0.25, o, y0, y1, w, 3.1, ink)


## Original marks above the lettering, on the same surface as the printed banners.
func _dtc_banner_emblem(emblem: String, w: float, y0: float, y1: float) -> void:
	_mode = M_MEMBRANE + 0.5
	if emblem == "pierogi":
		for i in 3:
			var centre := Vector2(w * (0.25 + i * 0.25), lerpf(y0, y1, 0.50 + i * 0.12))
			var ring := PackedVector2Array()
			for point: Vector2 in WIECHA_EMBLEMS["pierogi"]:
				ring.append(centre + point * Vector2(w * 0.124, 1.0))
			_dtc_rear_fan(ring, centre, 0.26, 0.0, Color("#fff7e9"))
	elif emblem == "aperture":
		var centre := Vector2(w * 0.5, lerpf(y0, y1, 0.64))
		var radius := minf(w * 0.30, (y1 - y0) * 0.25)
		var ring := PackedVector2Array()
		for i in 16:
			ring.append(centre + Vector2.from_angle(i * TAU / 16.0) * radius)
		_dtc_rear_fan(ring, centre, 0.26, 0.0, Color("#4f9ce8"))
		for i in 6:
			var angle := i * TAU / 6.0
			var outer := centre + Vector2.from_angle(angle) * radius * 0.77
			var inner := centre + Vector2.from_angle(angle + 0.55) * radius * 0.27
			var tip := centre + Vector2.from_angle(angle + 1.05) * radius * 0.69
			_dtc_rear_fan(PackedVector2Array([outer, inner, tip]), (outer + inner + tip) / 3.0,
					0.30, 0.0, Color("#122b54"))
	_mode = M_STONE


## Sample the pavement at the two ends of a part, half a metre out from its wall.
func _centre_grade(u0: float, u1: float, wall: float) -> Vector2:
	var a := _w(u0, wall + 0.5)
	var b := _w(u1, wall + 0.5)
	return Vector2(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))


## A buried plinth closes the slope below a level sill or threshold.
func _centre_plinth(u0: float, u1: float, wall: float, grade: Vector2, sill: float, colour: Color) -> void:
	kit_face(wall)
	var foot := minf(grade.x, grade.y) - 0.3
	kit_wall(u0, u1, foot, sill, colour, 0.0)


## Each door leaf has a narrow metal pull facing the pavement.
func _centre_pulls(u: float, y: float, glass: float, colour: Color, double: bool) -> void:
	var offsets: Array = [-0.15, 0.15] if double else [0.29]
	for offset: float in offsets:
		var at := u + offset
		_kquad(at - 0.035, at + 0.035, y + 0.86, y + 1.19, glass + 0.046, colour)


## Place shop spans in the reader's horizontal axis before cutting them at the mapped jogs.
## A run is measured from the recessed face's start; older entries keep their outer-slab anchors.
func _dtc_fronts(outline: PackedVector2Array, shop: PackedVector2Array, g: float, list: Array, store: String) -> void:
	var fronts: Array[Dictionary] = []
	var street := _dtc_street(shop)
	var warm := store == "Junior"
	for spec: Dictionary in list:
		var side := str(spec.get("face", "west"))
		if side == "east" and spec.has("s"):
			continue
		var out := _dtc_dir(side)
		var right := Vector2(out.y, -out.x)
		var w := float(spec.get("w", 8.0))
		var span: Vector2
		var edge := -1
		if spec.has("run"):
			var start := INF
			for p: Vector2 in shop:
				start = minf(start, p.dot(right))
			var run: Array = spec["run"]
			span = Vector2(start + float(run[0]), start + float(run[1]))
		else:
			var spot := _dtc_spot(outline, side, float(spec.get("at", 0.5)), w)
			if spot.is_empty():
				continue
			var normal: Vector2 = spot[2]
			var hit := _dtc_ray(shop, spot[0] + normal * 0.5, -normal, 12.0)
			if hit.is_empty():
				continue
			var wall: Vector2 = hit[0]
			var x := wall.dot(right)
			span = Vector2(x - w * 0.5, x + w * 0.5)
			edge = int(hit[2])
		if bool(spec.get("two_storey", false)):
			_dtc_front_mezzanine(outline, span, right, out, g, Color(str(spec.get("glass", "#bff2a8"))))
		fronts.append({"span": span, "right": right, "out": out, "edge": edge, "spec": spec})

	## Each accepted edge gets one collision path following the recessed door and pier returns.
	for i in shop.size():
		var a := shop[i]
		var b := shop[(i + 1) % shop.size()]
		var normal := _out(shop, a, b)
		var w := kit_front_out(a, b, normal)
		var west := normal.dot(-DTC_EAST) > 0.72
		var end := normal.dot(DTC_SOUTH)
		if store == "Sawa" and (west or absf(end) > 0.72):
			continue  # the measured arcade and its return glazing own these edges
		var west_jog := w < 1.25 and (a.lerp(b, 0.5).dot(DTC_EAST) - street) < 3.0
		var stone := (store == "Junior" and (west or absf(end) > 0.72 or west_jog)) \
				or (store == "Wars" and (west or absf(end) > 0.72))
		var pieces: Array[Dictionary] = []
		for front: Dictionary in fronts:
			var edge: int = front["edge"]
			var right: Vector2 = front["right"]
			var scale := _a.dot(right)
			if edge != i and (edge >= 0 or normal.dot(front["out"]) < 0.9):
				continue
			if scale < 0.75:
				continue
			var span: Vector2 = front["span"]
			var projected := (span - Vector2.ONE * _o.dot(right)) / scale
			var u0 := maxf(0.19, projected.x)
			var u1 := minf(w - 0.19, projected.y)
			if u1 - u0 > 0.65:
				pieces.append({"a": u0, "b": u1, "span": projected, "spec": front["spec"],
						"complete": edge == i or u1 - u0 > (projected.y - projected.x) * 0.5})
		pieces.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p["a"] < q["a"])
		for j in range(1, pieces.size()):
			if float(pieces[j]["a"]) - float(pieces[j - 1]["b"]) < 0.32:
				var split := (float(pieces[j]["a"]) + float(pieces[j - 1]["b"])) * 0.5
				pieces[j - 1]["b"] = split - 0.16
				pieces[j]["a"] = split + 0.16
		var path := PackedVector2Array([_w(0.0, 0.0)])
		var last := 0.0
		kit_night("retail")
		for piece: Dictionary in pieces:
			var u0: float = piece["a"]
			var u1: float = piece["b"]
			var span: Vector2 = piece["span"]
			var spec: Dictionary = piece["spec"]
			_dtc_shop_gap(last, u0, g, stone, path)
			var at := lerpf(span.x, span.y, clampf(float(spec.get("door", 0.5)), 0.0, 1.0))
			if bool(piece["complete"]) and u1 - u0 >= 3.12:
				at = clampf(at, u0 + 1.56, u1 - 1.56)
			var door := at >= u0 + 1.55 and at <= u1 - 1.55
			_dtc_shop_piece(u0, u1, at, door, g, spec, path, warm)
			last = u1
		_dtc_shop_gap(last, w, g, stone, path)
		if path.size() > 1:
			_collide(path, false)
	_mode = M_STONE


## Stone piers close the gaps along the dressed street fronts, following each mapped jog.
func _dtc_shop_gap(u0: float, u1: float, g: float, stone: bool, path: PackedVector2Array) -> void:
	var width := u1 - u0
	if width < 0.005:
		return
	var top := g + DTC_BASE
	var grade := _centre_grade(u0, u1, 0.0)
	var foot := minf(grade.x, grade.y) - 0.3
	kit_face(0.0)
	if width < 0.82:
		kit_proud_block(u0, u1, 0.22, foot, top, DTC_PIER if stone else DTC_JOINERY)
		path.append(_w(u0, 0.22))
		path.append(_w(u1, 0.22))
	elif stone:
		kit_wall(u0, u1, foot, top, DTC_PIER, 0.0)
	else:
		_mode = M_PAVILION
		kit_wall(u0, u1, foot, top, DTC_SHOP, 0.0)
		_mode = M_STONE
	path.append(_w(u1, 0.0))


## Fit a single row of letters into an existing pane or sign band. Leave room for Polish marks.
func _centre_front_word(word: String, span: Vector2, heights: Vector2, depth: float, ink: Color,
		cap := 0.72, mode := M_LAMP, heavy := false) -> void:
	var width := maxf(1.0, PixelFont.width(word))
	var rows := _centre_ink_rows(word)
	var h := minf(cap, minf((heights.y - heights.x - 0.04) * 7.0 / (rows.y - rows.x + 1.5),
			(span.y - span.x) * 6.3 / width))
	if h <= 0.0:
		return
	kit_face(depth)
	var baseline := 0.5 + (PixelFont.BODY + 3.0 - (rows.x + rows.y) * 0.5) / 7.0
	kit_letters(word, (span.x + span.y) * 0.5, (heights.x + heights.y) * 0.5 - baseline * h, h, ink, mode, heavy)


## Find the visible top and bottom of a line, including marks above and below the body rows.
func _centre_ink_rows(word: String) -> Vector2i:
	var first := PixelFont.BODY
	var last := PixelFont.BODY + 6
	for ch: String in word:
		for pixel: Vector2i in PixelFont.pixels(ch):
			first = mini(first, pixel.y)
			last = maxi(last, pixel.y)
	return Vector2i(first, last)


## A whole lease reads as glazing, dark joinery and a solid sign band. A piece on the far
## side of a mapped jog carries display glass under the same band and takes no second door.
func _dtc_shop_piece(u0: float, u1: float, at: float, door: bool, g: float, spec: Dictionary,
		path: PackedVector2Array, warm: bool) -> void:
	var passage: bool = spec.get("face", "") == "east"
	var finish := str(spec.get("finish", ""))
	var door_half := float(spec.get("door_half", 0.9))
	var catalogue := str(spec.get("chain", ""))
	var chain := ChainCatalogue.has(catalogue)
	var lines: Array = [ChainCatalogue.sign(catalogue)] if chain else spec.get("lines", [])
	var band := ChainCatalogue.fascia(catalogue) if chain else Color("#2b2f36")
	if spec.has("band"):
		band = Color(str(spec["band"]))
	band.a = 1.0
	var ink := ChainCatalogue.tube(catalogue) if chain else Color(str(spec.get("ink", "#ffffff")))
	var tint := Color(str(spec.get("glass", "#bca88c"))).lerp(Color("#8d7f6d"), 0.50)
	var lit_display := warm or spec.has("run")
	if lit_display:
		band = band.darkened(0.22)
		ink = ink.lightened(0.38)
		# The street front stands in its own slab's shade by day, so the display is lifted.
		tint = Color(str(spec.get("interior", "#e8b870"))).lerp(Color("#fff0d0"), 0.30)
	if passage:
		tint = Color(str(spec.get("glass", "#c8aa85")))
	var grade := _centre_grade(u0, u1, 0.0)
	var door_grade := _centre_grade(at - door_half, at + door_half, -0.24) if door else grade
	var threshold := maxf(door_grade.x, door_grade.y)
	var top := minf(g + 4.52, maxf(maxf(grade.x, grade.y) + 4.0, threshold + 3.05))
	var sign_top := g + DTC_BASE - 0.035
	if lit_display:
		sign_top = g + DTC_BASE - 0.35
		top = minf(sign_top - 0.76, maxf(sign_top - 1.4, threshold + 2.65))
	if passage:
		top = minf(sign_top - 0.4, maxf(maxf(grade.x, grade.y) + 4.2, threshold + 2.75))
	if finish == "posters":
		top = minf(top, sign_top - 0.92)
	var goods := bool(spec.get("goods", false))
	var spans: Array = [Vector2(u0, at - door_half), Vector2(at + door_half, u1)] if door else [Vector2(u0, u1)]
	var figure := 0
	for span: Vector2 in spans:
		var width := span.y - span.x
		var count := maxi(1, ceili(width / (3.25 if passage else 2.5)))
		var opaque := finish in ["frost", "recess", "posters", "heart", "wave"]
		var pattern := -1 if finish in ["frost", "recess", "heart"] else roundi(u0) + figure
		var lit_bays := -1
		if finish == "wave":
			lit_bays = count
		elif finish == "frost":
			lit_bays = mini(count, 2) if span.x < at else 0
		var sill := _dtc_display(span.x, span.y, top, tint, count, pattern, lit_display or passage,
				0.15, DTC_JOINERY, Color.TRANSPARENT, lit_bays)
		if passage:
			_dtc_rear_glass(span, sill, top, count, finish, span.x > at)
		if door and not opaque:
			var stage := float(spec.get("stage", 0.0))
			if stage > 0.0:
				_kbox(span.x, span.y, 0.01, 0.18, sill, sill + stage, band.lightened(0.18))
				sill += stage
			else:
				_dtc_display_sill(span.x, span.y, sill)
			var figures := 3 - figure if span.x > at else (2 if width >= 2.8 else 1)
			if goods:
				figures = mini(figures, floori(width / 1.4))
			for j in figures:
				if goods:
					# Fit each shelf inside its own display bay, including at a clipped end.
					var x := lerpf(span.x, span.y, (j + 0.5) / figures)
					_dtc_display_goods(x, sill, band, ink)
				else:
					var x := lerpf(span.x + 0.28, span.y - 0.28, (j + 1.0) / (figures + 1.0))
					_dtc_display_figure(x, sill, figure, band)
				figure += 1
		if not passage and width > 2.2 and (not door or span.x > at):
			_kquad(span.y - 0.63, span.y - 0.18, sill + 0.55, sill + 1.36, 0.052, tint.lightened(0.42))
			_kquad(span.y - 0.55, span.y - 0.26, sill + 1.14, sill + 1.23, 0.076, band.darkened(0.15))

	if door:
		_dtc_shop_door(at, door_grade, top, tint, spec, path)
	kit_face(0.0)
	if lit_display:
		kit_wall(u0, u1, sign_top, g + DTC_BASE, DTC_SIGN_HEAD, 0.0)
		kit_ledge(u0, u1, top, sign_top - top, band, 0.19)
	else:
		kit_proud_block(u0, u1, 0.20, top, sign_top, band, -1)
	var sign_span := Vector2(u0, u1)
	var sign_height := float(spec.get("sign_h", 0.68))
	if spec.has("sign_at") and not lines.is_empty():
		# Keep the whole word on the visible end of the board, including at a clipped return.
		var half := minf((u1 - u0) * 0.5, PixelFont.width(str(lines[0])) * sign_height / 12.6 + 0.12)
		var centre := clampf(lerpf(u0, u1, float(spec["sign_at"])), u0 + half, u1 - half)
		sign_span = Vector2(centre - half, centre + half)
	if passage:
		if finish == "recess":
			_dtc_rear_blades(u0, u1, threshold, str(lines[0]))
		elif not lines.is_empty():
			var on_glass := finish == "letters"
			var cap := sign_height
			var mid := (u0 + u1) * 0.5
			if finish == "wave":
				kit_face(0.09)
				kit_letters(str(lines[0]), mid, top - cap - 0.13, cap, ink)
			else:
				var y := top - cap - 0.15 if on_glass else top + 0.05
				var head := top - 0.02 if on_glass else sign_top
				var depth := 0.10 if on_glass else 0.24
				_centre_front_word(str(lines[0]), sign_span, Vector2(y, head), depth, ink, cap, M_LAMP,
						spec.has("sign_at"))
			if spec.has("end_sign"):
				var end := minf(9.6, (u1 - u0) * 0.34)
				var board := Vector2(u1 - end - 0.5, u1 - 0.5) if spec["end_sign"] == "north" \
						else Vector2(u0 + 0.5, u0 + end + 0.5)
				if finish == "wave":
					_centre_front_word(str(lines[0]), board, Vector2(top + 0.04, sign_top),
							0.24, ink, 0.67)
				elif finish == "frost":
					_kquad(board.x, board.y, top + 0.08, sign_top - 0.04, 0.24, Color("#a9262e"))
					_centre_front_word(str(lines[0]), board, Vector2(top + 0.08, sign_top - 0.04),
							0.26, ink, 0.72)
				else:
					_centre_front_word(str(lines[0]), board, Vector2(top - 0.95, top - 0.12),
							0.13, ink, 0.67)
	elif str(spec.get("face")) == "south" and not lines.is_empty():
		# The mapped jog can put the door on a different piece of the return.
		var word := str(lines[0])
		if sign_span.y - sign_span.x >= PixelFont.width(word) * 0.45 / 6.3 or spec.has("sign_at"):
			_centre_front_word(word, sign_span, Vector2(top, sign_top), 0.24, ink,
					minf(0.62, sign_height), M_LAMP, spec.has("sign_at"))
	elif door and not lines.is_empty():
		kit_face(0.20)
		var line_h := minf(1.0 if warm else 0.72, (sign_top - top - 0.09) / lines.size())
		for i in lines.size():
			var word := str(lines[i])
			var h := minf(line_h, (u1 - u0 - 0.18) * 7.0 / maxf(1.0, PixelFont.width(word)))
			var centre := (top + sign_top) * 0.5 + (float(lines.size() - 1) * 0.5 - i) * line_h
			var rows := _centre_ink_rows(word)
			var baseline := 0.5 + (PixelFont.BODY + 3.0 - (rows.x + rows.y) * 0.5) / 7.0
			var space := (sign_top - top - 0.04) / lines.size()
			h = minf(h, space * 7.0 / (rows.y - rows.x + 1.5))
			kit_letters(word, (u0 + u1) * 0.5, centre - baseline * h, h, ink, M_LAMP, warm)
	path.append(_w(u1, 0.0))


## Full-height panes have their own sill and transom. The shop's fixed occupied panes use the
## retail profile, with the warm pane itself forming the display backdrop behind the figures.
func _dtc_display(u0: float, u1: float, top: float, tint: Color, count: int, pattern: int, warm: bool,
		sill_h := 0.15, frame := DTC_JOINERY, plinth := Color.TRANSPARENT, lit_bays := -1) -> float:
	var grade := _centre_grade(u0, u1, 0.0)
	var sill := maxf(grade.x, grade.y) + sill_h
	_centre_plinth(u0, u1, 0.0, grade, sill, plinth if plinth.a > 0.0 else frame)
	kit_face(-0.065)
	var rooms: Array[Vector2i] = []
	if lit_bays >= 0:
		for i in lit_bays:
			rooms.append(Vector2i(i, 0))
	elif pattern >= 0:
		for i in count:
			if (i + pattern) % 4 != 2:
				rooms.append(Vector2i(i, 0))
	var lit := DTC_WARM_GLASS if warm else _night_pane((u0 + u1) * 0.5, sill, 0.0, 2.0, 3.5)
	kit_curtain_grid(u0, u1, [sill, lerpf(sill, top, 0.78), top], count, tint, frame,
			rooms, lit, 0.085, 0.075,
			false, M_PAVILION + 0.96875, 0.035)
	return sill


## A darker pair of glazed leaves sits back in the shop wall. The returns and portal are
## attached to that wall, leaving the cantilever's pavement clear.
func _dtc_shop_door(at: float, grade: Vector2, top: float, tint: Color, spec: Dictionary, path: PackedVector2Array) -> void:
	var half := float(spec.get("door_half", 0.9))
	var u0 := at - half
	var u1 := at + half
	var sill := maxf(grade.x, grade.y)
	var foot := minf(grade.x, grade.y) - 0.3
	var lit := str(spec.get("finish", "")) == "posters"
	var dark := Color("#f5bb7e") if lit else tint.darkened(0.66)
	var trim := Color(str(spec.get("portal", "#262a2e")))
	_centre_plinth(u0, u1, -0.24, grade, sill, trim)
	kit_face(-0.305)
	kit_curtain_grid(u0, u1, [sill, sill + 2.4, top], 2, dark, trim,
			[], DTC_WARM_GLASS, 0.085, 0.08, lit, M_PAVILION + 0.96875, 0.035)
	if lit:
		for u: float in [u0 - 0.14, u1 + 0.14]:
			_kbox(u - 0.10, u + 0.10, 0.015, 0.15, sill, top, trim)
	_centre_pulls(at, sill, -0.24, DTC_ALU, true)
	_mode = M_STONE
	for side: float in [-1.0, 1.0]:
		var u := at + half * side
		_wall(_w(u, -0.24), _w(u, 0.0), foot, top, _a * -side, trim)
	path.append_array(PackedVector2Array([_w(u0, 0.0), _w(u0, -0.24), _w(u1, -0.24), _w(u1, 0.0)]))


## A projecting sill plate supports the display figures without its own material or mesh.
func _dtc_display_sill(u0: float, u1: float, y: float) -> void:
	var a := _w(u0, 0.0)
	var b := _w(u1, 0.0)
	var c := _w(u1, 0.18)
	var d := _w(u0, 0.18)
	_mode = M_STONE
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y),
			Vector3(d.x, y, d.y), Vector3.UP, DTC_JOINERY)


## Just in front of the opaque glass, a tapered torso and pale head are readable against
## the warm room colour. A sill plate supports the feet and projects into the display recess.
func _dtc_display_figure(u: float, y: float, figure: int, band: Color) -> void:
	var cloth := band.lightened(0.32) if figure % 2 == 0 else Color("#b8a184")
	var skin := Color("#d3ba96")
	var height := 1.0 + 0.13 * (figure % 3)
	var trousers := DTC_JOINERY.lightened(0.22)
	_kquad(u - 0.125, u - 0.024, y, y + 0.58, 0.10, trousers)
	_kquad(u + 0.024, u + 0.125, y, y + 0.58, 0.10, trousers)
	var bl := _w(u - 0.15, 0.10)
	var br := _w(u + 0.15, 0.10)
	var tl := _w(u - 0.24, 0.15)
	var tr := _w(u + 0.24, 0.15)
	_mode = M_STONE
	_quad(Vector3(bl.x, y + 0.58, bl.y), Vector3(br.x, y + 0.58, br.y),
			Vector3(tr.x, y + height + 0.20, tr.y), Vector3(tl.x, y + height + 0.20, tl.y),
			Vector3(_b.x, 0.0, _b.y), cloth)
	_kquad(u - 0.115, u + 0.115, y + height + 0.20, y + height + 0.46, 0.15, skin)


## A shelf of goods reads through the glass of Sawa's small shops.
func _dtc_display_goods(u: float, y: float, band: Color, ink: Color) -> void:
	_kquad(u - 0.59, u + 0.59, y + 0.45, y + 0.58, 0.10, DTC_JOINERY)
	_kquad(u - 0.51, u - 0.20, y + 0.58, y + 1.02, 0.10, band)
	_kquad(u - 0.13, u + 0.17, y + 0.58, y + 0.88, 0.10, ink.darkened(0.27))
	_kquad(u + 0.24, u + 0.50, y + 0.58, y + 1.17, 0.10, band.lightened(0.18))


## Passage coordinates of a lease, clipped to the current frame before drawing any geometry.
func _dtc_east_span(s: Array, width: float, end_clearance: float) -> Vector2:
	var base := (_o - FirstScene.FRAME_O).dot(FirstScene.FRAME_S)
	var scale := _a.dot(FirstScene.FRAME_S)
	return Vector2(maxf(end_clearance, (float(s[0]) - base) / scale),
			minf(width - end_clearance, (float(s[1]) - base) / scale))


## The passage has its own shallow arcade in front of the mapped shop backing. The painted
## upper wall follows the slab, and the five stair faces interrupt the cantilever at its lip.
func _dtc_rear(outline: PackedVector2Array, shop: PackedVector2Array, g: float, store: Dictionary, wars: bool) -> void:
	var sawa := store.has("west_shops")
	var first := INF
	var last := -INF
	var east := -INF
	for p in outline:
		east = maxf(east, (p - FirstScene.FRAME_O).dot(FirstScene.FRAME_T))
	for p in outline:
		var offset := p - FirstScene.FRAME_O
		if offset.dot(FirstScene.FRAME_T) > east - 1.1:
			first = minf(first, offset.dot(FirstScene.FRAME_S))
			last = maxf(last, offset.dot(FirstScene.FRAME_S))
	var start := first + 0.4
	if wars:
		# The shop slab stops short of the cantilever at Widok. Move the start behind
		# its end so the return meets the backing squarely, on the perpendicular ray.
		var shop_end := INF
		for p in shop:
			shop_end = minf(shop_end, (p - FirstScene.FRAME_O).dot(FirstScene.FRAME_S))
		start = maxf(start, shop_end + 0.6)
	var origin := FirstScene.FRAME_O + FirstScene.FRAME_T * FirstScene.WIECHA_BACK_GLASS
	var width := kit_front(origin + FirstScene.FRAME_S * start,
			origin + FirstScene.FRAME_S * minf(last - 0.4, FirstScene.PASAZ[1]))
	var lip := east - FirstScene.WIECHA_BACK_GLASS
	kit_night("retail")
	for panes: Array in store.get("east_panes", []):
		var span := _dtc_east_span(panes, width, 0.05)
		var columns := int(panes[2])
		var colours: Array = panes[3]
		for column in columns:
			var a := lerpf(span.x, span.y, float(column) / columns)
			var b := lerpf(span.x, span.y, float(column + 1) / columns)
			for row in 4:
				var y := g + 6.45 + 2.5 * row
				var colour := Color(str(colours[(column + row * 3 + row / 2) % colours.size()]))
				# The glass trim reflects sky. Its coloured backing uses the existing dim
				# diffuse glow, which preserves the pane colour through the evening.
				kit_pavilion_pane(a + 0.055, b - 0.055, y, y + 2.34, lip + 0.03, colour, M_PAVILION + 0.96875)
				_kquad(a + 0.13, b - 0.13, y + 0.075, y + 2.265, lip + 0.059, colour, M_MEMBRANE)
	var banner: Dictionary = store.get("east_banner", {})
	if not banner.is_empty():
		_dtc_rear_banner(_dtc_east_span(banner["s"], width, 0.05), banner["y"], lip + 0.12, g)

	var bays: Array[Dictionary] = []
	for spec: Dictionary in store.get("fronts", []):
		if spec.get("face") == "east" and spec.has("s"):
			bays.append({"span": _dtc_east_span(spec["s"], width, 0.12), "spec": spec})
	for tower: Array in store.get("towers", []):
		bays.append({"span": _dtc_east_span(tower, width, 0.02), "tower": int(tower[2])})
	bays.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["span"] as Vector2).x < (b["span"] as Vector2).x)
	var path := PackedVector2Array([_w(0.0, 0.0)])
	var u := 0.0
	for bay in bays:
		var span: Vector2 = bay["span"]
		if span.y - span.x < 0.65:
			continue
		_dtc_shop_gap(u, span.x, g, false, path)
		if bay.has("tower"):
			_dtc_rear_tower(span, lip, g, int(bay["tower"]), path)
		else:
			var spec: Dictionary = bay["spec"]
			var depth := 0.94 if spec.get("finish") == "recess" else 0.0
			var saved_origin := _o
			if depth > 0.0:
				_dtc_rear_returns(span, -depth, 0.0, g, Color("#232126"))
				path.append(_w(span.x, -depth))
				_o -= _b * depth
			var door := lerpf(span.x, span.y, float(spec.get("door", 0.5)))
			_dtc_shop_piece(span.x, span.y, door, true, g, spec, path, false)
			_o = saved_origin
			if depth > 0.0:
				path.append(_w(span.y, 0.0))
		u = span.y
	if sawa and width - u >= 0.98:
		# The passage's north pier is the short leg of Sawa's glazed north-east corner.
		_sawa_shop(Vector2(u, width), 0.0, g, g + DTC_BASE, SAWA_RETURN_DISPLAY,
				PackedFloat32Array(), false)
		path.append(_w(width, 0.0))
	else:
		_dtc_shop_gap(u, width, g, false, path)
	_collide(path, false)
	for side: float in [0.0, width]:
		var a := _w(side, 0.0)
		var hit := _dtc_ray(shop, a, -_b, 12.0)
		var b: Vector2
		if hit.is_empty():
			b = shop[0]
			for p: Vector2 in shop:
				if p.distance_squared_to(a) < b.distance_squared_to(a):
					b = p
		else:
			b = hit[0]
		var grade := _centre_grade(side, side, 0.0)
		var out := Vector2(-(b - a).y, (b - a).x).normalized()
		if out.dot(_a * (-1.0 if side == 0.0 else 1.0)) < 0.0:
			out = -out
		if sawa and side == width:
			# Follow the existing angled closure back to the north shop line.
			var run := kit_front_out(a, b, out)
			_sawa_shop(Vector2(0.0, run), 0.0, g, g + DTC_BASE, SAWA_RETURN_DISPLAY,
					PackedFloat32Array(), false)
		else:
			_wall(a, b, grade.x - 0.35, g + DTC_BASE, out, DTC_JOINERY)
		_collide(PackedVector2Array([a, b]), false)


## The two returns into a recessed shop or up to a flush tower. The foot follows the pavement.
func _dtc_rear_returns(span: Vector2, inner: float, outer: float, g: float, colour: Color) -> void:
	var grade := _centre_grade(span.x, span.y, minf(inner, outer))
	var side := -1.0 if outer > 0.0 else 1.0
	_wall(_w(span.x, inner), _w(span.x, outer), grade.x - 0.35, g + DTC_BASE, _a * side, colour)
	_wall(_w(span.y, outer), _w(span.y, inner), grade.y - 0.35, g + DTC_BASE, -_a * side, colour)


## The mesh covering the stair enclosure reads between the heavier floor rails.
func _dtc_rear_tower(span: Vector2, lip: float, g: float, index: int, path: PackedVector2Array) -> void:
	var steel := Color("#3a3e40")
	var mesh := Color("#505958")
	var silver := Color("#c9cccb")
	var mid := (span.x + span.y) * 0.5
	var front := lip + 0.065
	var grade := _centre_grade(span.x, span.y, front)
	var bottom := minf(grade.x, grade.y) - 0.35
	var top := g + DTC_BODY + 0.55
	_dtc_rear_returns(span, 0.0, front, g, steel)
	_kquad(span.x, span.y, bottom, top, front, steel)
	var columns := maxi(1, roundi((span.y - span.x) / 0.66))
	for k in range(1, columns):
		var u := lerpf(span.x, span.y, float(k) / columns)
		_kquad(u - 0.009, u + 0.009, bottom, top, front + 0.03, mesh)
	for k in range(1, floori((top - g) / 0.70) + 1):
		var y := g + 0.70 * k
		var rail := k % 5 == 0
		var half := 0.033 if rail else 0.009
		_kquad(span.x, span.y, y - half, y + half, front + 0.059,
				mesh.lightened(0.12) if rail else mesh)

	var door_grade := _centre_grade(mid - 0.9, mid + 0.9, front)
	var sill := maxf(door_grade.x, door_grade.y)
	_kbox(mid - 0.99, mid + 0.99, front + 0.03, front + 0.15, minf(door_grade.x, door_grade.y) - 0.22,
			sill + 2.61, Color("#60666a"))
	for leaf: float in [-0.45, 0.45]:
		_kquad(mid + leaf - 0.436, mid + leaf + 0.436, sill + 0.03, sill + 2.51, front + 0.18, silver)
	_centre_pulls(mid, sill, front + 0.17, steel, true)
	for k in 2 + index % 2:
		var u := mid - 1.45 + k * 1.32
		_kquad(u - 0.52, u + 0.52, g + 7.85, g + 9.08, front + 0.09, steel.darkened(0.25))
		kit_pavilion_pane(u - 0.44, u + 0.44, g + 7.94, g + 9.0, front + 0.12, Color("#e6b977"), DTC_WARM_GLASS)
		_kquad(u - 0.031, u + 0.031, g + 7.94, g + 9.0, front + 0.15, mesh)
	_kbox(mid + 2.65, mid + 3.7, front + 0.025, front + 0.26, g + 8.03, g + 8.77, silver.darkened(0.28))
	for k in 4:
		var y := g + 8.15 + k * 0.14
		_kquad(mid + 2.76, mid + 3.57, y, y + 0.055, front + 0.289, mesh)

	_dtc_tower_ivy(span, front, maxf(grade.x, grade.y), g + 11.95, index)
	for offset: float in [-3.05, -1.88, 1.88, 3.05]:
		var at := _w(mid + offset, front + 0.62)
		var y: float = map.terrain_height(at.x, at.y)
		_prism(_rect_dir(at, _a, 0.37, 0.31), y - 0.14, y + 0.56, Color("#8c8b84"), Color.TRANSPARENT, M_STONE, M_STONE)
		_prism(_rect_dir(at, _a, 0.405, 0.34), y + 0.56, y + 0.70, Color("#a5a29a"), Color("#77796e"), M_STONE, M_STONE)
	# The pairs of plant boxes and the ivy outside them are solid too: a car climbed over the boxes
	# and drove its bonnet into the leaves. The door between the pairs stays open.
	path.append(_w(span.x, front + 0.5))
	for pair: float in [-1.0, 1.0]:
		var near := mid + pair * 2.465 - 0.99
		for edge: Vector2 in [Vector2(near, front + (0.5 if pair < 0.0 else 0.0)), Vector2(near, front + 0.96),
				Vector2(near + 1.98, front + 0.96), Vector2(near + 1.98, front + (0.0 if pair < 0.0 else 0.5))]:
			path.append(_w(edge.x, edge.y))
	path.append_array(PackedVector2Array([_w(span.y, front + 0.5), _w(span.y, 0.0)]))


## Three curtains fill the street-level part of each mesh enclosure. A folded backing
## packs the dense foliage, with overlapping leaves breaking the outline and the middle.
func _dtc_tower_ivy(span: Vector2, front: float, ground: float, top: float, index: int) -> void:
	var palette: Array[Color] = [Color("#3d663b"), Color("#497644"), Color("#56804a"), Color("#8a4d3a")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 683 + index
	var width := span.y - span.x
	var normal := Vector3(_b.x, 0.0, _b.y)
	_mode = M_STONE
	for curtain in 3:
		var hanging := curtain == 1
		var low := ground + (3.25 if hanging else 0.04)
		var high := top - (0.0 if hanging else rng.randf_range(0.55, 1.65))
		var centre := span.x + width * (0.18 + curtain * 0.32)
		var edge_left := centre - width * 0.16 + 0.025
		var edge_right := centre + width * 0.16 - 0.025
		var backing := front + 0.13 + curtain * 0.05
		var rows := maxi(2, ceili((high - low) / 0.76))
		var last := PackedVector3Array()
		var last_y := low
		for row in rows + 1:
			var f := float(row) / rows
			var y := lerpf(low, high, f)
			var mid := centre + 0.32 * sin(f * 8.0 + index + curtain)
			# The tips thin at the open end, leaving the stair door clear.
			var taper := smoothstep(0.70, 1.0, 1.0 - f if hanging else f)
			var half := lerpf(1.72, 0.61, taper)
			var left := maxf(edge_left + 0.18, mid - half + rng.randf_range(-0.20, 0.20))
			var right := minf(edge_right - 0.18, mid + half + rng.randf_range(-0.20, 0.20))
			var points := PackedVector3Array()
			for u: float in [left, mid, right]:
				var p := _w(u, backing + (0.055 if u == mid else 0.0))
				points.append(Vector3(p.x, y, p.y))
			if row > 0:
				_quad(last[0], last[1], points[1], points[0], normal, palette[(row + curtain) % 2])
				_quad(last[1], last[2], points[2], points[1], normal, palette[(row + curtain + 1) % 2])
				var columns := clampi(floori((right - left) / 0.62) + 1, 2, 5)
				for column in columns:
					var u := lerpf(left, right, float(column) / (columns - 1)) + rng.randf_range(-0.12, 0.12)
					u = clampf(u, edge_left + 0.18, edge_right - 0.18)
					var cy := (last_y + y) * 0.5 + rng.randf_range(-0.16, 0.16)
					# Adjacent leaves may overlap in elevation. Separate their folded planes.
					var leaf_depth := front + 0.34 + (row % 2) * 0.17 + (column % 2) * 0.085
					leaf_depth += curtain * 0.025
					var rx := rng.randf_range(0.22, 0.39)
					var ry := rng.randf_range(0.24, 0.40)
					var lean := rng.randf_range(-0.16, 0.16)
					var ring := PackedVector2Array([Vector2(u - lean, maxf(ground, cy - ry)),
						Vector2(minf(u + rx, edge_right), cy + 0.02),
						Vector2(u + lean, minf(top, cy + ry)),
						Vector2(maxf(u - rx, edge_left), cy - 0.03)])
					var colour := palette[3 if rng.randf() < 0.07 else rng.randi_range(0, 2)]
					_dtc_rear_leaf(ring, leaf_depth, normal, colour)
			last = points
			last_y = y


## One leaf with two facets along a lifted spine.
func _dtc_rear_leaf(ring: PackedVector2Array, depth: float, normal: Vector3, colour: Color) -> void:
	var points := PackedVector3Array()
	for i in ring.size():
		var point := ring[i]
		var p := _w(point.x, depth + (0.05 if i % 2 == 0 else 0.0))
		points.append(Vector3(p.x, point.y, p.y))
	_tri(points[0], points[1], points[2], normal, colour, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	_tri(points[0], points[2], points[3], normal, colour.darkened(0.12),
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)


## A flat or folded painted shape in the shared landmark mesh.
func _dtc_rear_fan(ring: PackedVector2Array, centre: Vector2, depth: float, fold: float, colour: Color) -> void:
	var mid := _w(centre.x, depth + fold)
	var normal := Vector3(_b.x, 0.0, _b.y)
	for j in ring.size():
		var a := ring[j]
		var b := ring[(j + 1) % ring.size()]
		var p := _w(a.x, depth)
		var q := _w(b.x, depth)
		_tri(Vector3(mid.x, centre.y, mid.y), Vector3(p.x, a.y, p.y), Vector3(q.x, b.y, q.y),
				normal, colour, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)


## Printed glass film and small posters sit in front of the shop kit's opaque panes.
func _dtc_rear_glass(span: Vector2, sill: float, top: float, bays: int, finish: String, north_of_door: bool) -> void:
	var width := span.y - span.x
	if finish == "wave":
		for bay in bays:
			var u := span.x + width * (bay + 0.5) / bays
			var step := width / bays / 6.0
			for row in 3:
				for j in 6:
					var a := u + step * (j - 3.0) * 0.95
					var y := sill + 0.84 + row * 0.35
					var p := _w(a, 0.061)
					var q := _w(a + step * 0.95, 0.061)
					var y0 := y + sin(j * TAU / 6.0) * 0.13
					var y1 := y + sin((j + 1) * TAU / 6.0) * 0.13
					_quad(Vector3(p.x, y0, p.y), Vector3(q.x, y1, q.y), Vector3(q.x, y1 + 0.055, q.y),
							Vector3(p.x, y0 + 0.055, p.y), Vector3(_b.x, 0.0, _b.y), Color("#e2e8de"))
	elif finish == "heart" and width > 4.5:
		var u := span.x + width * 0.27
		var y := sill + 1.7
		var ring := PackedVector2Array()
		for point: Vector2 in [Vector2(0, -0.85), Vector2(0.84, -0.01), Vector2(0.92, 0.47),
				Vector2(0.60, 0.77), Vector2(0.25, 0.74), Vector2(0, 0.49), Vector2(-0.25, 0.74),
				Vector2(-0.60, 0.77), Vector2(-0.92, 0.47), Vector2(-0.84, -0.01)]:
			ring.append(point + Vector2(u, y))
		_dtc_rear_fan(ring, Vector2(u, y), 0.074, 0.0, Color("#c62f43"))
		var words := Vector2(span.x + width * 0.43, span.y - width * 0.07)
		_centre_front_word("CZEŚĆ", words, Vector2(y, minf(top, y + 1.0)), 0.088, Color("#a82b38"), 0.60, M_STONE)
		_centre_front_word("WARSZAWO!", words, Vector2(y - 0.92, y), 0.088, Color("#a82b38"), 0.60, M_STONE)
	elif finish == "posters" and width > 3.8:
		var inks := [Color("#f0c94f"), Color("#bd493f"), Color("#f0ead5")]
		_kquad(span.x + 0.18, span.y - 0.18, top - 0.29, top - 0.14, 0.12,
				Color("#e8bd83"), M_MEMBRANE + 0.5)
		# One poster on the south side of the entrance and two north of it.
		var count := 2 if north_of_door else 1
		for j in count:
			var u := lerpf(span.x, span.y, (j + 1.0) / (count + 1.0))
			var ink: Color = inks[j + (0 if count == 1 else 1)]
			_kquad(u - 0.76, u + 0.76, sill + 0.54, sill + 2.27, 0.069, ink)
			_kquad(u - 0.55, u + 0.55, sill + 1.58, sill + 1.84, 0.097, Color("#292629"))
			_kquad(u - 0.49, u + 0.49, sill + 0.82, sill + 1.35, 0.097, ink.darkened(0.23))


## Vertical name blades mark the two brick returns into the dark clothes-store entrance.
func _dtc_rear_blades(u0: float, u1: float, g: float, word: String) -> void:
	for side: float in [-1.0, 1.0]:
		var u := (u0 + 0.27) if side < 0.0 else (u1 - 0.27)
		_kbox(u - 0.27, u + 0.27, 0.18, 0.99, g + 1.38, g + 4.68, Color("#782d32"))
		var y := g + 4.22
		for ch: String in word:
			if ch != " ":
				_centre_front_word(ch, Vector2(u - 0.27, u + 0.27), Vector2(y, y + 0.35), 1.025, Color("#fff2dc"), 0.32)
			y -= 0.35


## A two-colour printed dog leaping over a bowl on Pół Ceny's framed upper banner.
func _dtc_rear_banner(span: Vector2, heights: Array, depth: float, g: float) -> void:
	var low := g + float(heights[0])
	var high := g + float(heights[1])
	var mid := (span.x + span.y) * 0.5
	var oat := Color("#f3d99f")
	var red := Color("#792e33")
	_kquad(span.x, span.y, low, high, depth, Color("#363438"))
	_kquad(span.x + 0.15, span.y - 0.15, low + 0.15, high - 0.15, depth + 0.03, oat, M_LAMP)
	var shapes := [
		[Vector2(-2.85, 3.62), Vector2(-0.83, 4.79), Vector2(0.30, 4.76), Vector2(0.60, 4.02), Vector2(-1.34, 3.32)],
		[Vector2(0.07, 4.08), Vector2(0.72, 5.46), Vector2(1.10, 5.13), Vector2(1.83, 4.79), Vector2(1.64, 4.45), Vector2(0.77, 4.44)],
		[Vector2(-2.67, 3.78), Vector2(-3.28, 3.85), Vector2(-4.02, 4.63), Vector2(-3.58, 4.54), Vector2(-2.37, 4.08)],
		[Vector2(-2.53, 3.68), Vector2(-1.76, 3.58), Vector2(-2.24, 2.80), Vector2(-3.64, 2.53), Vector2(-3.54, 2.91), Vector2(-2.72, 3.21)],
		[Vector2(0.00, 4.38), Vector2(0.51, 4.15), Vector2(1.34, 3.38), Vector2(2.45, 3.53), Vector2(2.56, 3.19), Vector2(1.12, 2.99), Vector2(0.33, 3.54)],
		[Vector2(0.21, 2.40), Vector2(2.57, 2.40), Vector2(2.82, 1.56), Vector2(-0.08, 1.56)],
	]
	_mode = M_MEMBRANE
	for j in shapes.size():
		var polygon := PackedVector2Array(shapes[j])
		var triangles := Geometry2D.triangulate_polygon(polygon)
		var face := depth + 0.06 + j * 0.024
		for k in range(0, triangles.size(), 3):
			var points := PackedVector3Array()
			for v in 3:
				var point := polygon[triangles[k + v]]
				var p := _w(mid + point.x, face)
				points.append(Vector3(p.x, low + point.y, p.y))
			_tri(points[0], points[1], points[2], Vector3(_b.x, 0.0, _b.y), red,
					Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	_mode = M_STONE
	_kquad(mid + 0.08, mid + 2.65, low + 2.32, low + 2.49, depth + 0.212, Color("#c77541"), M_MEMBRANE)
	_centre_front_word("HOP DO MISKI!", span, Vector2(low + 0.34, low + 1.34), depth + 0.07, red, 0.72, M_MEMBRANE)


## Pale stones at the side of the lane, clear of the stair doors and the driving line.
func _dtc_rear_sculptures() -> void:
	var stone := Color("#d5cfc1")
	for s: float in [-133.0, -18.0]:
		var at := FirstScene.FRAME_O + FirstScene.FRAME_S * s + FirstScene.FRAME_T * 63.55
		var g: float = map.terrain_height(at.x, at.y)
		kit_front(at - FirstScene.FRAME_S, at + FirstScene.FRAME_S)
		_kbox(0.45, 1.55, -0.44, 0.44, g - 0.08, g + 0.24, stone.darkened(0.15))
		if s < -100.0:
			_kbox(0.56, 1.31, -0.32, 0.24, g + 0.24, g + 0.84, stone)
			_kbox(0.76, 1.46, -0.19, 0.38, g + 0.84, g + 1.25, stone.lightened(0.10))
			_kbox(0.85, 1.30, -0.27, 0.19, g + 1.25, g + 1.60, stone)
		else:
			var a := _w(0.48, -0.34)
			var b := _w(1.52, -0.27)
			var c := _w(1.38, 0.37)
			var fold := _w(0.94, 0.17)
			var foot := PackedVector2Array([a, b, c])
			for j in foot.size():
				var p := foot[j]
				var q := foot[(j + 1) % foot.size()]
				var tip := Vector3(fold.x, g + 1.60, fold.y)
				var p0 := Vector3(p.x, g + 0.24, p.y)
				var q0 := Vector3(q.x, g + 0.24, q.y)
				var normal := (tip - p0).cross(q0 - p0).normalized()
				_tri(p0, q0, tip, normal, stone.lightened(0.11 * j),
						Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0)


## The corner shop's upper glazing follows the same run on the outer cantilever.
func _dtc_front_mezzanine(outline: PackedVector2Array, span: Vector2, right: Vector2, want: Vector2,
		g: float, tint: Color) -> void:
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var out := _out(outline, a, b)
		if out.dot(want) < 0.94:
			continue
		var width := kit_front_out(a, b, out)
		var projected := (span - Vector2.ONE * _o.dot(right)) / _a.dot(right)
		var u0 := maxf(0.10, projected.x)
		var u1 := minf(width - 0.10, projected.y)
		if u1 - u0 > 0.6:
			var y := g + DTC_BASE + DTC_FASCIA + 0.1
			var columns := maxi(1, ceili((u1 - u0) / 2.8))
			kit_face(0.08)
			kit_curtain_grid(u0, u1, [y, y + 2.75, y + 4.0], columns, tint.darkened(0.15),
					DTC_JOINERY, [], DTC_WARM_GLASS, 0.085, 0.075, true)


## F 2026-12-01, the aerial of Domy Towarowe Centrum: a continuous 2.5-3 m sedum run follows
## every Marszałkowska roof edge, just below the pale parapet. Optional
## file entries still add secondary strips, such as Wars's narrower east-side planting.
func _dtc_green(outline: PackedVector2Array, g: float, list: Array) -> void:
	var west_colour := "#6f8f4a"
	for spec: Dictionary in list:
		if str(spec.get("face", "west")) == "west":
			west_colour = str(spec.get("colour", west_colour))
	var strips: Array[Dictionary] = [{"face": "west", "w": 2.75, "colour": west_colour}]
	for spec: Dictionary in list:
		if str(spec.get("face", "west")) != "west":
			strips.append(spec)
	for spec: Dictionary in strips:
		var want := _dtc_dir(str(spec.get("face", "west")))
		var right := Vector2(want.y, -want.x)
		var lo := INF
		var hi := -INF
		var top := -INF
		for q in outline:
			lo = minf(lo, q.dot(right))
			hi = maxf(hi, q.dot(right))
			top = maxf(top, q.dot(want))
		var w := float(spec.get("w", 2.0))
		var s0 := top - 0.7 - w
		var s1 := top - 0.7
		var r0 := lo + 0.5
		var r1 := hi - 0.5
		var band := PackedVector2Array([right * r0 + want * s0, right * r1 + want * s0, right * r1 + want * s1, right * r0 + want * s1])
		var inset := Geometry2D.offset_polygon(outline, -0.65, Geometry2D.JOIN_MITER)
		if inset.is_empty():
			continue
		var strip := _largest(Geometry2D.intersect_polygons(inset[0], band))
		if strip.size() >= 3:
			_prism(strip, g + DTC_BODY + 0.06, g + DTC_BODY + 0.27, Color("#7d8a66"), Color(str(spec.get("colour", "#6f8f4a"))), M_STONE, M_STONE)


## The furniture outside a shop (`props`): FROGS XXL's cream parasols and green seats on the corner.
func _dtc_props(outline: PackedVector2Array, g: float, list: Array) -> void:
	_mode = M_STONE
	for spec: Dictionary in list:
		var spot := _dtc_spot(outline, str(spec.get("face", "west")), float(spec.get("at", 0.5)), 0.0)
		if spot.is_empty():
			continue
		var p: Vector2 = spot[0] + (spot[2] as Vector2) * float(spec.get("out", 2.0))
		var col := Color(str(spec.get("colour", "#3fae3b")))
		match str(spec.get("kind", "seat")):
			"parasol":
				_prism(_square(p, 0.05), g, g + 2.5, Color("#3a3d40"), Color("#3a3d40"), M_STONE, M_STONE)
				var h := 1.6
				var tip := Vector3(p.x, g + 3.0, p.y)
				var c := [p + Vector2(-h, -h), p + Vector2(h, -h), p + Vector2(h, h), p + Vector2(-h, h)]
				for i in 4:
					var u: Vector2 = c[i]
					var v: Vector2 = c[(i + 1) % 4]
					var mid := (u + v) * 0.5 - p
					var nn := Vector3(mid.x, h * 1.6, mid.y).normalized()
					_tri(Vector3(u.x, g + 2.4, u.y), Vector3(v.x, g + 2.4, v.y), tip, nn, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
					_tri(Vector3(u.x, g + 2.4, u.y), Vector3(v.x, g + 2.4, v.y), tip, Vector3.DOWN, col.darkened(0.25), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
			_:
				var ring := PackedVector2Array()
				for i in 6:
					ring.append(p + Vector2(cos(TAU * i / 6.0), sin(TAU * i / 6.0)) * 0.7)
				_prism(ring, g, g + 0.45, col, col.lightened(0.1), M_STONE, M_STONE)


## The store's name on the roof over its south end (the face the game's camera sees from the
## street): a lit parody sign on a frame, the word over 75 % of the end (letters 3.2 m at most),
## standing on the cornice.
func _dtc_sign(outline: PackedVector2Array, word: String, y: float) -> void:
	var best := -1
	var best_score := 0.0
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var score := _out(outline, a, b).dot(DTC_SOUTH) * minf(a.distance_to(b), 12.0)
		if score > best_score:
			best_score = score
			best = i
	if best < 0:
		return
	var a := outline[best]
	var b := outline[(best + 1) % outline.size()]
	var o := _out(outline, a, b)
	var mid := (a + b) * 0.5 - o * 1.0
	var k := minf(0.75 * a.distance_to(b) / Neon.length_of(word), 3.2 / (Neon.ROW_H * Neon.PIXEL))
	var tall := Neon.ROW_H * Neon.PIXEL * k
	# The frame: two posts and a rail behind the letters.
	var d := (b - a).normalized()
	var half := 0.5 * k * Neon.length_of(word) + 0.3
	for s: float in [-half, half]:
		var p := mid + d * s - o * 0.4
		_prism(_square(p, 0.15), y, y + tall + 0.6, DTC_ALU.darkened(0.3), DTC_ALU.darkened(0.3), M_STONE, M_STONE)
	var r0 := mid - d * half - o * 0.4
	var r1 := mid + d * half - o * 0.4
	_prism(PackedVector2Array([r0 - o * 0.1, r1 - o * 0.1, r1 + o * 0.1, r0 + o * 0.1]), y + 0.2, y + 0.5,
			DTC_ALU.darkened(0.3), DTC_ALU.darkened(0.3), M_STONE, M_STONE)
	signs.append([word, Vector3(mid.x, y + 0.5, mid.y), Vector3(o.x, 0.0, o.y), k, DTC_SIGN])


# --- Behind the Eastern Wall: the re-clad tower and the 1960s slabs ---------------------------

## The Mac photo check (2026-11-01, specs C and D: docs/landmarks/specs/tower75.md, slabs.md): the
## buildings the start's camera sees over the stores. C: the 75 m tower at (-819, 254), a 1970s
## point block re-clad in light horizontal metal with punched windows in bands, on a two-storey
## dark glass podium, a steel frame of big red parody letters on its roof and a small billboard
## at the roof's edge. D: the four 37 m slabs behind Junior, 1960s housing in light warm grey
## plaster, balcony bands on the long faces, plainer end walls, lift and stair houses on the
## flat roofs, and a big rooftop billboard on the slab behind Sawa. Both unnamed (no card).
const TOWER75_AT := Vector2(-819.0, 254.0)
const TOWER75_PODIUM := 7.0
const TOWER75_GLASS := Color("#3e4e5e")
const TOWER75_STOREY := 2.95
const TOWER75_RAIL := Color("#c9cdcf")
const TOWER75_WINDOWS := Color("#6c7680")  # the sisters' window rows between the bands
const TOWER75_METAL := Color("#a7adb2")    # Chmielna 35's grey metal panels (F's photos 2026-12-01)
const TOWER75_WHITE := Color("#e4e4df")    # the sisters' white bands
const TOWER_LEDGE := Color("#b9bdbf")      # the two northern towers' level metal bands (autumn 2026 photos)
## The names on the two northern towers' roofs, facing west and north (street photos of 28 November
## 2026), as parodies: teal by the stores, the burger chain's white at the Świętokrzyska corner.
const TOWER_WHITE_WORDS := [["HAJSENSE", Color(0.12, 0.9, 0.62)], ["WACZEK", Color(1.0, 1.0, 1.0)]]
const TOWER75_STONE := Color("#8e9396")    # the shop floor's piers
const TOWER75_LOGGIA := Color("#3d4348")   # a loggia's recess
const TOWER_WHITE_AT := [Vector2(-897.7, 59.4), Vector2(-985.0, -128.0)]
## The glass infill between the north white tower and Poczta Główna (Świętokrzyska 31/33A), spec
## docs/landmarks/specs/sw27.md: its main block's mapped outline stands at TWG_AT; the passage shop,
## the street café and its terrace are constant rings (the map's parts differ by a notch and a canopy).
const TWG_AT := Vector2(-958.0, -126.0)
const TWG_SHOP := [Vector2(-967.4, -125.2), Vector2(-964.0, -128.1), Vector2(-958.5, -113.3), Vector2(-962.5, -111.9)]
const TWG_CAFE := [Vector2(-961.9, -146.4), Vector2(-959.2, -139.3), Vector2(-967.1, -136.5), Vector2(-969.2, -142.0),
		Vector2(-969.9, -143.8)]
const TWG_TERRACE := [Vector2(-973.2, -141.6), Vector2(-973.8, -142.5), Vector2(-969.9, -143.8), Vector2(-969.2, -142.0)]
const TWG_GLASS := Color("#6f8a96")    # blue-grey curtain-wall panes
const TWG_BAND := Color("#a3afa0")     # the pale green-grey floor bands
const TWG_COPING := Color("#c4cfcb")   # coping and plant screen, pale glass-green
const TWG_PANEL := Color("#8f9294")    # grey shop panels
const TWG_FROGS := Color("#4fae3b")    # the passage shop's fascia (chain frogs, game/data/chains.json)
const TWG_KOSZTA := Color("#7a1f2a")   # the street café's fascia (chain koszta)
const TWG_LETTERS := Color("#fbf7ee")
## F's photos (2026-11-05): the appliance maker's red script on the tower's crown, beside the
## discount store's red box; ours a parody, PRALKA PLUS (KOKA-KOLKA moves to the Sezam corner, the
## Eastern Wall photo pass in BACKLOG).
const TOWER75_WORD := "PRALKA PLUS"
const SLAB_AT := [Vector2(-862.0, 86.0), Vector2(-853.0, 190.0), Vector2(-813.0, 207.0), Vector2(-778.0, 308.0)]
const SLAB_BILLBOARD := 3     # the Widok 24 slab (index in SLAB_AT)
const SLAB_PLASTER := Color("#ece4d5")
const SLAB_END := Color("#e2d3b7")
const SLAB_GLASS := Color("#465159")
const SLAB_RAILS := [Color("#c19e71"), Color("#ba8875"), Color("#c1bab0"), Color("#be9273")]
const SLAB_LOOK := Vector2(-0.937, 0.349)  # west-southwest across the passage
const SLAB_WEST_BAYS := [8, 15, 9, 9]
const SLAB_YARD_BAYS := [{0: 1, 2: 1, 8: 6}, {0: 15}, {1: 10}, {0: 3, 2: 4, 4: 3}]
const SLAB_END_BAYS := [{3: 2}, {1: 2}, {2: 2}, {5: 2, 7: 1}]
const SLAB_TOP := 37.3
const SLAB_FIRST := 5.6
const SLAB_FLOORS := 11
const SLAB_STOREY := 2.8
const SLAB_WORD := "ORANŻADA"


func _find_behind() -> void:
	# Zones grown 3 m: the LoD2 model of each stands a little off its OpenStreetMap outline.
	var tower := _outline_at(TOWER75_AT)
	if tower.size() >= 3:
		_add_site("tower75", [_largest(Geometry2D.offset_polygon(tower, 3.0, Geometry2D.JOIN_MITER))])
		sites[-1]["outline"] = tower
	# F 2026-12-01 (the photo from Plac Defilad): the two sister towers north along the wall.
	for at: Vector2 in TOWER_WHITE_AT:
		var q := _outline_at(at)
		if q.size() >= 3:
			# The zone takes in every tall part of the tower (the north one maps a narrow side
			# piece of its own that drew as a blank box beside the model, F 2026-12-01).
			var all := PackedVector2Array(q)
			var near := _largest(Geometry2D.offset_polygon(q, 14.0, Geometry2D.JOIN_MITER))
			for part in _parts_in(near, func(b: Dictionary) -> bool: return float(b["h"]) >= 60.0):
				all.append_array(_pts(part["p"]))
			var hull := Geometry2D.convex_hull(all)
			var zone := _largest(Geometry2D.offset_polygon(hull, 7.0, Geometry2D.JOIN_MITER))
			var infill: Array = []
			if at == TOWER_WHITE_AT[1]:
				# The glass block beside it: LoD2 holds it in one run with the tower's side piece, so it is
				# replaced with the zone and drawn here. zone[0] stays the zone `_build_wall_tower` reads.
				var main := _outline_at(TWG_AT)
				if main.size() >= 3:
					infill = [main, PackedVector2Array(TWG_SHOP), PackedVector2Array(TWG_CAFE),
							PackedVector2Array(TWG_TERRACE)]
			if infill.is_empty():
				_add_site("tower_white", [zone])
			else:
				_add_site("tower_white", [zone, infill[0], infill[1]])
				sites[-1]["infill"] = infill
			sites[-1]["outline"] = q
	var slabs: Array[PackedVector2Array] = []
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in SLAB_AT:
		var q := _outline_at(at)
		outlines.append(q)
		if q.size() >= 3:
			slabs.append(_largest(Geometry2D.offset_polygon(q, 3.0, Geometry2D.JOIN_MITER)))
	_add_site("slabs", slabs)
	if not sites.is_empty() and sites[-1]["key"] == "slabs":
		sites[-1]["outlines"] = outlines


## A steel frame on a roof along edge a→b (drawn in `inset` m): two or more posts and two rails,
## the word on it facing out, lit by day and night.
func _roof_frame(poly: PackedVector2Array, i: int, y: float, inset: float, tall: float, word: String, colour: Color,
		share: float, panel := Color(0, 0, 0, 0)) -> void:
	var a := poly[i]
	var b := poly[(i + 1) % poly.size()]
	var o := _out(poly, a, b)
	var d := (b - a).normalized()
	var mid := (a + b) * 0.5 - o * inset
	var wide := a.distance_to(b) * share
	var k := minf(0.85 * wide / Neon.length_of(word), (tall - 0.6) / (Neon.ROW_H * Neon.PIXEL))
	var steel := Color("#5b6166")
	var posts := maxi(2, ceili(wide / 8.0) + 1)
	for n in posts:
		var p := mid + d * (-0.5 * wide + wide * n / (posts - 1)) - o * 0.3
		_prism(_square(p, 0.15), y, y + tall, steel, steel, M_STONE, M_STONE)
	for ry: float in [0.4, tall - 0.3]:
		var r0 := mid - d * wide * 0.5 - o * 0.3
		var r1 := mid + d * wide * 0.5 - o * 0.3
		_prism(PackedVector2Array([r0 - o * 0.08, r1 - o * 0.08, r1 + o * 0.08, r0 + o * 0.08]), y + ry - 0.15, y + ry + 0.15,
				steel, steel, M_STONE, M_STONE)
	if panel.a > 0.0:
		var p0 := mid - d * wide * 0.5 - o * 0.12
		var p1 := mid + d * wide * 0.5 - o * 0.12
		_mode = M_STONE
		_quad(Vector3(p0.x, y + 0.6, p0.y), Vector3(p1.x, y + 0.6, p1.y), Vector3(p1.x, y + tall - 0.1, p1.y),
				Vector3(p0.x, y + tall - 0.1, p0.y), Vector3(o.x, 0, o.y), panel)
	var h := Neon.ROW_H * Neon.PIXEL * k
	signs.append([word, Vector3(mid.x, y + 0.5 * tall - 0.5 * h, mid.y), Vector3(o.x, 0.0, o.y), k, colour])


func _build_tower75(site: Dictionary) -> void:
	_build_wall_tower(site, true, true)


func _build_tower_white(site: Dictionary) -> void:
	# F 2026-12-01 (the aerial): the three towers are one design; only Chmielna 35 has the masts.
	# These two carry a lit name each (TOWER_WHITE_WORDS, photos of 28 November 2026).
	_build_wall_tower(site, true, false, _centre(site["outline"]).distance_to(TOWER_WHITE_AT[1]) < 25.0)
	if site.has("infill"):
		_build_tower_infill(site["infill"])


## The glass infill between the north white tower and Poczta Główna (Świętokrzyska 31/33A): a
## 30 m office block with a blue-grey curtain wall on its west and north fronts, cream plaster
## and a yard window grid on the east, a two-storey café with a terrace on Świętokrzyska and a
## low shop on the passage, an open steel screen round the roof plant. From the Street View frames
## of 2021 and 2026 (refs/sw27) and 3D Tiles; spec docs/landmarks/specs/sw27.md. `rings` is the main
## block's mapped outline, the passage shop, the café and the terrace.
## Profile: office_rows (offices behind the glass; whole floors go dark through the evening).
func _build_tower_infill(rings: Array) -> void:
	var keep_g := _g
	var main: PackedVector2Array = rings[0]
	_g = _ground_under(main)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var steel := PAL_DARK_STEEL
	var snap := func(p: Vector2) -> Vector2:  # the mapped corner nearest a spec corner (0.5 m), else the spec's
		var best := p
		var d := 0.5
		for q in main:
			if q.distance_to(p) < d:
				d = q.distance_to(p)
				best = q
		return best
	# --- the solids: main block, passage shop, café, terrace
	_prism(kit_ccw(main), g - 1.0, g + 30.2, PAL_CREAM_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	_prism(kit_ccw(rings[1]), g - 1.0, g + 5.0, PAL_WHITE_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	_prism(kit_ccw(rings[2]), g - 1.0, g + 8.3, PAL_WHITE_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	_prism(kit_ccw(rings[3]), g - 1.0, g + 4.3, PAL_WHITE_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	# --- W: the glass wall over the passage shop (the tower's shaft hides it below u 0.8)
	var w0: Vector2 = snap.call(Vector2(-964.0, -128.1))
	var w1: Vector2 = snap.call(Vector2(-958.5, -113.3))
	var ww := kit_front(w0, w1)
	kit_night("office_rows")
	kit_curtain(0.8, ww, g + 4.4, g + 29.7, 1.25, 3.16, TWG_GLASS, TWG_BAND, steel)
	kit_ledge(0.8, ww, g + 29.7, 0.5, TWG_COPING, 0.12)
	# the plant screen on the roof: a plain box, then an open steel frame on its west and north edges
	var wa := _a
	var wb := _b
	var wo := _o
	_lbox(9.65, -4.3, 5.65, 3.2, g + 30.2, g + 31.6, TWG_COPING, M_STONE, TWG_COPING)
	kit_face(-1.1)
	kit_railing(4.0, 15.3, g + 31.6, g + 33.2, steel, 1.4, 0.12)
	kit_face(0.0)
	var n0 := wo + wa * 4.0 - wb * 1.1
	var n1 := wo + wa * 4.0 - wb * 7.5
	kit_front_out(n0, n1, -wa)
	kit_night("office_rows")
	kit_railing(0.0, n0.distance_to(n1), g + 31.6, g + 33.2, steel, 1.4, 0.12)
	# --- N: the glass wall over the café
	var a0: Vector2 = snap.call(Vector2(-959.2, -139.3))
	var a1: Vector2 = snap.call(Vector2(-967.1, -136.5))
	kit_front(a0, a1)
	kit_night("office_rows")
	kit_curtain(0.0, 7.6, g + 7.56, g + 29.7, 1.27, 3.16, TWG_GLASS, TWG_BAND, steel)
	kit_ledge(0.0, 7.6, g + 29.7, 0.5, TWG_COPING, 0.12)
	_lbox(4.7, -3.8, 2.7, 2.6, g + 30.2, g + 31.8, TWG_COPING, M_STONE, PAL_BROWN_RENDER)
	# the low box LoD2 has on the roof's middle
	_prism(kit_ccw(PackedVector2Array([Vector2(-960.0, -130.9), Vector2(-958.7, -127.2), Vector2(-960.8, -126.4),
			Vector2(-962.1, -130.2)])), g + 30.2, g + 31.2, PAL_ROOF_PALE, PAL_ROOF_PALE, M_STONE, M_STONE)
	# --- E: the yard wall, plain plaster with six rows of window groups
	var e0: Vector2 = snap.call(Vector2(-951.1, -117.3))
	var e1: Vector2 = snap.call(Vector2(-956.6, -132.1))
	kit_front(e0, e1)
	kit_night("office_rows")
	for sill: float in [10.4, 13.5, 16.7, 19.9, 23.0, 26.2]:
		for grp: Array in [[3.0, 4.6], [5.5, 8.7], [10.1, 13.1], [13.9, 15.6]]:
			kit_ribbon(grp[0], grp[1], g + sill, 1.6, 1.0, PAL_ALUMINIUM)
	# --- PW: the passage shop, grey panels over shop glass, a green fascia with its word
	var dark := PAL_GLASS_DARK
	kit_front(Vector2(-967.4, -125.2), Vector2(-962.5, -111.9))
	kit_night("office_rows")
	kit_ledge(0.0, 14.2, g + 3.3, 1.7, TWG_PANEL, 0.10)
	kit_curtain_grid(2.5, 5.2, [g + 0.1, g + 3.2], 2, dark, steel)
	kit_curtain_grid(6.8, 13.6, [g + 0.1, g + 3.2], 5, dark, steel, [] as Array[Vector2i], M_PAVILION,
			0.084, 0.11, true)
	kit_ledge(6.8, 13.6, g + 3.45, 0.75, TWG_FROGS, 0.22)
	kit_face(0.22)
	kit_letters("FROGS", 10.2, g + 3.6, 0.45, TWG_LETTERS, M_LAMP)
	kit_face(0.0)
	kit_railing(0.0, 14.2, g + 5.0, g + 6.0, steel, 1.0)
	# --- PN: the street café and its terrace, one front along the street
	kit_front(Vector2(-961.9, -146.4), Vector2(-969.9, -143.8))
	kit_night("office_rows")
	kit_ledge(0.0, 8.4, g, 0.9, PAL_GREY_GRANITE, 0.05)
	kit_panes([2.5], [g + 0.9], 4.4, 2.9, TWG_PANEL, 0.05, false)
	kit_curtain_grid(0.3, 4.7, [g + 3.8, g + 7.0], 3, dark, steel)
	var closing := pack_pane(0, 0.25, 0.7)
	kit_curtain_grid(4.7, 8.3, [g + 0.9, g + 3.7], 3, dark, steel, [] as Array[Vector2i], closing,
			0.084, 0.11, true)
	kit_ledge(4.7, 8.3, g + 3.7, 1.5, PAL_WHITE_STONE, 0.06)
	kit_curtain_grid(4.7, 8.3, [g + 5.2, g + 7.0], 2, dark, steel)
	kit_ledge(-0.1, 8.5, g + 7.0, 1.3, TWG_KOSZTA, 0.45)
	kit_face(0.45)
	kit_letters("KOSZTA", 4.2, g + 7.3, 0.7, TWG_LETTERS, M_LAMP)
	kit_face(0.0)
	kit_railing(0.0, 8.4, g + 8.3, g + 9.7, TWG_PANEL, 0.6, 0.12)
	kit_curtain_grid(8.4, 12.5, [g + 0.9, g + 3.1], 4, dark, steel)
	kit_ledge(8.4, 12.5, g + 3.1, 1.2, PAL_WHITE_STONE, 0.06)
	kit_railing(8.4, 12.5, g + 4.3, g + 5.3, steel, 0.25)
	for r: PackedVector2Array in [main, rings[1], rings[2], rings[3]]:
		_collide(r)
	_g = keep_g
	kit_front(Vector2.ZERO, Vector2.RIGHT)


## Waczek's brown and gold from chains.json, on the charcoal storefront in the street photos.
const TW_RESTAURANT := Color("#26282a")
const TW_WACZEK_BROWN := Color("#3a2a1a")
const TW_WACZEK_GOLD := Color("#ffc71a")
const TW_TERRACE_GREY := Color("#646971")
const TW_TERRACE_POST := Color("#98613f")
const TW_PODIUM_WEST := Vector2(-0.94, 0.34)
const TW_PODIUM_NORTH := Vector2(-0.34, -0.94)


## The main 7 m mapped part gives the restaurant's envelope. Inset the glass to leave room for
## the terrace and round the street corner inside that envelope. Return the drawn wall for collision.
func _tw_north_podium(zone: PackedVector2Array, base: float) -> PackedVector2Array:
	var podium := PackedVector2Array()
	for part: Dictionary in _parts_in(zone, func(b: Dictionary) -> bool:
			return is_equal_approx(float(b["h"]), TOWER75_PODIUM) and is_zero_approx(float(b["mh"]))):
		var ring := _pts(part["p"])
		if absf(_area(ring)) > 160.0 and _centre(ring).distance_to(TOWER_WHITE_AT[1]) < 8.0:
			podium = kit_ccw(_simplify(ring, 0.09))
			break
	if podium.size() < 4:
		return PackedVector2Array()
	var shop := _largest(Geometry2D.offset_polygon(podium, -2.2, Geometry2D.JOIN_MITER))
	var west := _edge_facing(shop, TW_PODIUM_WEST, 4.0)
	var north := _edge_facing(shop, TW_PODIUM_NORTH, 4.0)
	if west < 0 or north < 0 or (west + 1) % shop.size() != north:
		return PackedVector2Array()

	var corner := shop[north]
	var start := corner.move_toward(shop[west], 2.05)
	var end := corner.move_toward(shop[(north + 1) % shop.size()], 2.05)
	var rounded := PackedVector2Array()
	for i in shop.size():
		if i != north:
			rounded.append(shop[i])
			continue
		for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
			rounded.append(start.lerp(corner, t).lerp(corner.lerp(end, t), t))
	var g := base - TOWER75_PODIUM
	var fascia_ring := _ring_out(rounded, 0.23)
	_prism(fascia_ring, g + 4.95, base - 0.04, TW_RESTAURANT, Color.TRANSPARENT, M_STONE)
	_mode = M_STONE
	_strip(rounded, fascia_ring, g + 4.95, TW_WACZEK_BROWN, true)
	var north_front := _edge_facing(rounded, TW_PODIUM_NORTH, 4.0)
	var west_front := _edge_facing(rounded, TW_PODIUM_WEST, 4.0)
	for i in rounded.size():
		var a := rounded[i]
		var b := rounded[(i + 1) % rounded.size()]
		var out := _out(rounded, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("retail")
		if maxf(out.dot(TW_PODIUM_NORTH), out.dot(TW_PODIUM_WEST)) < 0.72:
			var foot := _tw_pavement(0.0, width, 0.5)
			kit_wall_profile(0.0, width, foot - Vector2(0.3, 0.3), Vector2(g + 4.95, g + 4.95), TW_RESTAURANT)
			kit_joints(0.05, width - 0.05, maxf(foot.x, foot.y) + 0.12, g + 4.91, 2.2, 1.85, TW_RESTAURANT)
			continue
		if i == north_front:
			_tw_restaurant_glass(0.0, 1.30, g, i)
			_tw_restaurant_door(1.30, 4.1, g)
			_tw_restaurant_glass(4.1, width, g, i + 1)
			_tw_restaurant_terrace(4.9, width - 0.25)
		else:
			_tw_restaurant_glass(0.0, width, g, i)
		if i in [north_front, west_front]:
			kit_face(0.23)
			var letter_y := g + 5.34
			kit_letters("WACZEK", width * 0.5, letter_y, minf(0.96, width * 0.14), Color("#fff8eb"), M_LAMP)
			_kquad(width * 0.5 - 0.50, width * 0.5 + 0.50, letter_y - 0.18, letter_y - 0.12,
					0.27, TW_WACZEK_GOLD)
			kit_face(0.0)
	return rounded


## End grades on the pavement control each ground sill and the skirting below it.
func _tw_pavement(u0: float, u1: float, v: float) -> Vector2:
	var a := _w(u0, v)
	var b := _w(u1, v)
	return Vector2(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))


## The two stacked window rows share dark glazing bars. Warm rooms alternate across the facade.
func _tw_restaurant_glass(u0: float, u1: float, g: float, phase: int) -> void:
	var bays := maxi(1, roundi((u1 - u0) / 1.65))
	var glass := Color("#494b49")
	for j in bays:
		var a := lerpf(u0, u1, float(j) / bays)
		var b := lerpf(u0, u1, float(j + 1) / bays)
		var foot := _tw_pavement(a, b, 0.5)
		var sill := maxf(foot.x, foot.y)
		kit_wall_profile(a, b, foot - Vector2(0.3, 0.3), Vector2(sill + 0.035, sill + 0.035), TW_RESTAURANT)
		var lit: Array[Vector2i] = [Vector2i(0, (j + phase) % 2)]
		var schedule := unpack_pane(_lit((a + b) * 0.5, sill))
		kit_curtain_grid(a, b, [sill, g + 2.83, g + 4.95], 1, glass, TW_RESTAURANT, lit,
				pack_pane(int(schedule.x), schedule.y * 0.3, 0.73), 0.13, 0.10, false, M_PAVILION + 0.96875, 0.04)
		_kquad(a, b, g + 2.73, g + 2.93, 0.155, TW_WACZEK_BROWN)


## Double entrance behind the dark jambs. A projecting metal hood marks it from the crossing.
func _tw_restaurant_door(u0: float, u1: float, g: float) -> void:
	var u := (u0 + u1) * 0.5
	var foot := _tw_pavement(u - 0.9, u + 0.9, 0.30)
	var sill := maxf(foot.x, foot.y)
	var head := sill + 2.4
	kit_wall_profile(u0, u1, foot - Vector2(0.3, 0.3), Vector2(sill, sill), TW_RESTAURANT)
	kit_proud_block(u0, u - 0.92, 0.16, sill, g + 4.95, TW_RESTAURANT)
	kit_proud_block(u + 0.92, u1, 0.16, sill, g + 4.95, TW_RESTAURANT)
	kit_arch_jambs(u, 0.92, sill, head + 0.25, 0.22, TW_RESTAURANT)
	var a := _w(u - 0.9, 0.0)
	var b := _w(u + 0.9, 0.0)
	var recess := Vector3(_b.x, 0.0, _b.y) * 0.17
	var near_a := Vector3(a.x, sill, a.y)
	var near_b := Vector3(b.x, sill, b.y)
	_mode = M_STONE
	_quad(near_a, near_b, near_b - recess, near_a - recess, Vector3.UP, TW_RESTAURANT)
	kit_face(-0.2)
	kit_door(u, sill, 2.4, 0.90, TW_RESTAURANT, Color("#817865"))
	_kquad(u - 0.035, u + 0.035, sill, head, -0.11, TW_RESTAURANT)
	for pull: float in [u - 0.19, u + 0.19]:
		_kbox(pull - 0.025, pull + 0.025, -0.16, -0.066, sill + 0.87, sill + 1.25, PAL_ALUMINIUM)
	kit_face(0.0)
	kit_curtain_grid(u - 0.9, u + 0.9, [head + 0.25, g + 4.95], 1,
			Color("#494b49"), TW_RESTAURANT, [Vector2i.ZERO], pack_pane(PANE_RETAIL, 0.0, 0.73),
			0.10, 0.08, false, M_PAVILION + 0.96875, 0.04)
	kit_canopy(u, head + 0.32, (u1 - u0) * 0.48, 0.80, TW_RESTAURANT, TW_WACZEK_BROWN, true, false)


## The panel wall and glass screen face Świętokrzyska. Leave the deck's entrance end open,
## with three short treads behind the end of the screen and next to the restaurant door.
func _tw_restaurant_terrace(u0: float, u1: float) -> void:
	var front := 2.03
	var ground := _tw_pavement(u0, u1, front + 0.5)
	var landing := _w(u0 - 1.34, (front + 0.22) * 0.5)
	var landing_ground: float = map.terrain_height(landing.x, landing.y)
	var deck := maxf(landing_ground, maxf(ground.x, ground.y)) + 0.45
	var panel_top := deck + 0.75
	var screen_top := panel_top + 0.93
	var terrace := PackedVector2Array([_w(u0, 0.085), _w(u1, 0.085), _w(u1, front), _w(u0, front)])
	_prism(terrace, minf(ground.x, ground.y) - 0.3, deck, TW_TERRACE_GREY, PAL_GREY_GRANITE, M_STONE, M_STONE)
	kit_face(front)
	kit_wall(u0, u1, deck, panel_top, TW_TERRACE_GREY, 0.16)
	kit_joints(u0, u1, minf(ground.x, ground.y), panel_top, 1.22, 3.0, TW_TERRACE_GREY)
	# The reveal keeps the screen behind the coping and the rust-coloured posts in front of it.
	_kquad(u0, u1, panel_top, screen_top, front - 0.10, Color("#7c9292"), M_GLASS)
	_kbox(u0, u1, front - 0.14, front + 0.01, panel_top - 0.04, panel_top + 0.05, TW_TERRACE_POST)
	_kbox(u0, u1, front - 0.14, front + 0.01, screen_top - 0.045, screen_top + 0.025, TW_TERRACE_POST)
	var panels := maxi(2, roundi((u1 - u0) / 1.5))
	for i in panels + 1:
		var u := lerpf(u0 + 0.06, u1 - 0.06, float(i) / panels)
		_kbox(u - 0.043, u + 0.043, front - 0.035, front + 0.065, panel_top + 0.05, screen_top - 0.045, TW_TERRACE_POST)
		if i % 2 == 0:
			_kbox(u - 0.028, u + 0.028, front - 0.035, front + 0.065, screen_top + 0.025, screen_top + 0.20, TW_TERRACE_POST)
			_kbox(u - 0.115, u + 0.115, front - 0.10, front + 0.13, screen_top + 0.20, screen_top + 0.25, TW_WACZEK_GOLD, M_LAMP)
	kit_face(0.0)
	var risers := ceili((deck - landing_ground) / 0.17)
	var going := 0.28
	_collide_span(terrace, minf(ground.x, ground.y) - 0.3, deck)
	_collide_span(PackedVector2Array([_w(u0, front), _w(u1, front)]), deck, screen_top, false)
	var foot := minf(landing_ground, minf(ground.x, ground.y)) - 0.3
	for j in risers:
		var a := u0 - float(risers - j) * going
		var y := lerpf(landing_ground, deck, float(j + 1) / risers)
		_kbox(a, a + going, 0.22, front - 0.22, foot, y, TW_TERRACE_GREY)
		var step := PackedVector2Array([_w(a, 0.22), _w(a + going, 0.22),
				_w(a + going, front - 0.22), _w(a, front - 0.22)])
		_collide_span(step, foot, y)


## The Eastern Wall's 1960s point blocks (75 m, 22 storeys over a two-storey shop floor that the
## shaft overhangs: OSM's 7 m parts round the podium). F 2026-12-01, the street photos and 3D Tiles:
## Chmielna 35 (`metal`) re-clad in grey metal panels with punched windows and a stack of recessed
## loggias up the middle of each end face, two masts on the roof; its two sisters north along the
## wall in their white floor bands over dark window rows.
func _build_wall_tower(site: Dictionary, metal: bool, crown := true, north_podium := false) -> void:
	var outline: PackedVector2Array = _simplify(site["outline"], 0.6)
	_g = _ground_under(outline)
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The shaft: the whole mapped tower, the podium and the overhangs round it.
	var pts := PackedVector2Array(outline)
	for part in _parts_in(site["zone"][0], func(b: Dictionary) -> bool: return float(b["h"]) >= 60.0):
		pts.append_array(_pts(part["p"]))
	var shaft := _simplify(Geometry2D.convex_hull(pts), 0.6)
	if shaft.size() < 4:
		shaft = outline
	if not crown:
		# Out a hair past the mapped parts, so the LoD2 skin of the north tower's side piece
		# stays inside the model instead of showing as a blank slab (F 2026-12-01).
		var grown := _largest(Geometry2D.offset_polygon(shaft, 0.8, Geometry2D.JOIN_MITER))
		if grown.size() >= 3:
			# Metre-long corners in a face would restart the skin's windows there.
			shaft = _simplify(grown, 0.7)
	if Geometry2D.is_polygon_clockwise(shaft) != Geometry2D.is_polygon_clockwise(outline):
		shaft.reverse()
	var top := g + 75.0
	var base := g + TOWER75_PODIUM
	var clad := TOWER75_METAL if metal else TOWER75_WHITE
	var shop := PackedVector2Array()
	if north_podium:
		shop = _tw_north_podium(site["zone"][0], base)
	if shop.is_empty():
		# The shop floor: dark glass under the overhang, grey stone piers along it.
		shop = _largest(Geometry2D.offset_polygon(outline, -0.6, Geometry2D.JOIN_MITER))
		if shop.size() < 3:
			shop = outline
		_prism(shop, g - 0.4, base, TOWER75_GLASS, none, M_SKIN + float(S_DARK) / 16.0)
		_mode = M_STONE
		for i in shop.size():
			var a := shop[i]
			var b := shop[(i + 1) % shop.size()]
			var run := a.distance_to(b)
			var d := (b - a) / maxf(run, 0.01)
			var o := _out(shop, a, b)
			var n := maxi(1, int(run / 4.6))
			for k in n + 1:
				var p := a + d * (run * k / n) + o * 0.1
				_prism(_square(p, 0.38), g - 0.4, base, TOWER75_STONE, TOWER75_STONE, M_STONE, M_STONE)
	# The overhang's soffit, then the shaft.
	_prism(shaft, base - 0.5, base, clad.darkened(0.25), none, M_STONE)
	if metal:
		_prism(shaft, base, top - 1.0, clad, none, M_SKIN + float(S_PUNCHED) / 16.0)
	else:
		# The window rows: plain dark glass; the bands and piers below make the single windows
		# (a skin of its own storey pitch beat against the bands, F 2026-12-01).
		_prism(shaft, base, top - 1.0, TOWER75_WINDOWS, none, M_STONE)
	_prism(shaft, top - 1.0, top, clad.lightened(0.06), Color("#8b9296"), M_STONE, M_STONE)
	var floors := int((top - 1.6 - base) / TOWER75_STOREY)
	if not metal:
		# A white spandrel band a storey, 0.14 m proud of the window rows.
		var band := _largest(Geometry2D.offset_polygon(shaft, 0.14, Geometry2D.JOIN_MITER))
		for f in floors:
			var y := base + TOWER75_STOREY * (f + 1)
			if band.size() >= 3:
				_prism(band, y - 1.05, y, clad, clad.lightened(0.05), M_STONE, M_STONE)
		# White piers every 1.5 m up each face, between the bands: one window each.
		for i in shaft.size():
			var a := shaft[i]
			var b := shaft[(i + 1) % shaft.size()]
			var run := a.distance_to(b)
			if run < 1.5:
				continue
			var d := (b - a) / run
			var o := _out(shaft, a, b)
			var n := int(run / 1.5)
			for k in range(1, n):
				var p := a + d * (run * k / n)
				_prism(PackedVector2Array([p - d * 0.14, p + d * 0.14, p + d * 0.14 + o * 0.08, p - d * 0.14 + o * 0.08]),
						base, top - 1.0, clad.darkened(0.04), clad, M_STONE, M_STONE)
	else:
		# The loggia stacks: up the middle of each end face, a dark recess a storey with its
		# light balustrade, so the column reads as stripes from the street.
		var longest := 0.0
		for i in shaft.size():
			longest = maxf(longest, shaft[i].distance_to(shaft[(i + 1) % shaft.size()]))
		for i in shaft.size():
			var a := shaft[i]
			var b := shaft[(i + 1) % shaft.size()]
			var run := a.distance_to(b)
			if not crown or run < 8.0 or run > longest * 0.85:  # the northern two have level rows only
				continue
			var d := (b - a) / run
			var o := _out(shaft, a, b)
			var mid := (a + b) * 0.5
			var p0 := mid - d * 2.3
			var p1 := mid + d * 2.3
			for f in floors:
				var y := base + TOWER75_STOREY * f + 0.15
				_prism(PackedVector2Array([p0, p1, p1 + o * 0.04, p0 + o * 0.04]), y + 0.1, y + TOWER75_STOREY - 0.2,
						TOWER75_LOGGIA, none, M_STONE)
				_prism(PackedVector2Array([p0 - d * 0.1, p1 + d * 0.1, p1 + d * 0.1 + o * 0.12, p0 - d * 0.1 + o * 0.12]), y, y + 1.0,
						TOWER75_RAIL, TOWER75_RAIL.lightened(0.1), M_STONE, M_STONE)
	# The roof: a plant room, the big letters' frame facing down the street, a small billboard
	# on the edge beside it, and (Chmielna 35) the two masts.
	var c := _centre(shaft)
	_prism(_square(c, 3.2), top, top + 3.0, Color("#b9bdbe"), Color("#8b9296"), M_STONE, M_STONE)
	if not crown:
		# The two northern towers (3D Tiles and street photos, 2026-12-24): a roof packed with plant
		# inside a low parapet, and a level metal band a storey over the skin's window rows.
		_parapet(shaft, top, 0.9, clad.lightened(0.15))
		_roof_plant(shaft, func(_p: Vector2) -> float: return top + 0.02, 7, 1.6)
		var ledge := _largest(Geometry2D.offset_polygon(shaft, 0.22, Geometry2D.JOIN_MITER))
		for f in floors:
			# The skin's windows start 0.8 m over every storey line counted from the ground (S_PUNCHED).
			var y := g + (ceilf(TOWER75_PODIUM / TOWER75_STOREY) + f) * TOWER75_STOREY + 0.84
			_prism(ledge, y - 1.36, y, TOWER_LEDGE, TOWER_LEDGE, M_STONE, M_STONE)
		var word: Array = TOWER_WHITE_WORDS[1 if c.distance_to(TOWER_WHITE_AT[1]) < 40.0 else 0]
		for want: Vector2 in [Vector2(-0.94, 0.34), Vector2(-0.34, -0.94)]:
			_roof_frame(shaft, _edge_facing(shaft, want, 8.0), top + 0.6, 0.9, 5.4, word[0], word[1], 0.9)
	if metal and crown:
		var axis := (shaft[1] - shaft[0]).normalized()
		for s: float in [-4.5, 4.5]:
			var m := c + axis * s
			_beam(Vector3(m.x, top + 3.0, m.y), Vector3(m.x, top + 19.0, m.y), 0.22, Color("#8d9296"))
			_beam(Vector3(m.x, top + 17.0, m.y), Vector3(m.x, top + 19.0, m.y), 0.24, Color("#c8322b"))
		var face := _edge_facing(shaft, BEHIND_FACE, 10.0)
		if face >= 0:
			_roof_frame(shaft, face, top, 1.2, 6.0, TOWER75_WORD, Color(1.0, 0.16, 0.12), 0.9)
			var side := _edge_facing(shaft, Vector2(BEHIND_FACE.y, -BEHIND_FACE.x), 8.0)
			if side >= 0 and side != face:
				# The four-floor discount store below (opened Sep 2026) put its red box up here
				# (F's photos, 2026-11-05).
				_roof_frame(shaft, side, top, 0.8, 3.2, "TAK MAKS", Color(1, 1, 1), 0.6, Color("#d0161e"))
	_collide(shop)


func _build_slabs(site: Dictionary) -> void:
	var outlines: Array = site["outlines"]
	for k in outlines.size():
		if outlines[k].size() < 3:
			continue
		var poly := _simplify(outlines[k], 0.6)
		_g = _ground_under(poly)
		var g := _g
		var top := g + SLAB_TOP
		var first := g + SLAB_FIRST
		var west := _edge_facing(poly, SLAB_LOOK, 20.0)
		kit_night("panel_estate", SLAB_TOP)
		var rows: Array = []
		for floor in SLAB_FLOORS:
			rows.append(first + floor * SLAB_STOREY + 1.0)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var o := _out(poly, a, b)
			var width := kit_front_out(a, b, o)
			if i == west:
				_wall(a, b, g - 0.4, first, o, SLAB_END.darkened(0.17))
				if k == 2:
					var back := -0.95
					var loggia_top := first + SLAB_FLOORS * SLAB_STOREY
					_wall(_w(0.0, back), _w(width, back), first, loggia_top, o, SLAB_PLASTER.darkened(0.29))
					kit_face(back)
					kit_panes(_spread(0.6, width - 0.6, SLAB_WEST_BAYS[k]), rows, 2.65, 1.12, SLAB_GLASS, 0.06)
					kit_face(0.0)
					for floor in SLAB_FLOORS:
						kit_balcony_flush(0.38, width - 0.38, first + 0.45 + floor * SLAB_STOREY,
								-back, SLAB_RAILS[k], SLAB_PLASTER, SLAB_END.darkened(0.22))
				else:
					kit_panel_loggias(width, first, SLAB_FLOORS, SLAB_STOREY, SLAB_WEST_BAYS[k],
							SLAB_PLASTER, SLAB_RAILS[k], SLAB_GLASS, k == 1)
				_wall(a, b, first + SLAB_FLOORS * SLAB_STOREY, top, o, SLAB_PLASTER)
				continue
			var yard_bays: int = SLAB_YARD_BAYS[k].get(i, 0)
			var end_bays: int = SLAB_END_BAYS[k].get(i, 0)
			_wall(a, b, g - 0.4, top, o, SLAB_PLASTER if yard_bays > 0 else SLAB_END)
			if yard_bays > 0:
				kit_panes(_spread(0.55, width - 0.55, yard_bays), rows, 1.85, 1.14, SLAB_GLASS, 0.06)
			if end_bays > 0:
				kit_panes(_spread(width * 0.25, width * 0.75, end_bays), rows, 1.12, 1.10, SLAB_GLASS, 0.06)
				if i == _edge_facing(poly, BEHIND_FACE, 8.0) and k < 3:
					kit_display_window(width * 0.52, g + 0.16, g + 2.8, 0.95, PAL_DARK_STEEL, PAL_GLASS_STEEL, true, true)
		_slab_crown(poly, west, k, top)
		_collide(poly)
	_mode = M_STONE


func _slab_crown(poly: PackedVector2Array, west: int, index: int, y: float) -> void:
	var roof: Color = [Color("#65666a"), Color("#77777a"), Color("#838487"), Color("#61636a")][index]
	_cap(poly, y, roof)
	kit_shaded_parapet_ring(poly, y, 0.32, 0.25, SLAB_PLASTER.darkened(0.19))
	if west < 0:
		return
	var a := poly[west]
	var b := poly[(west + 1) % poly.size()]
	var width := kit_front_out(a, b, _out(poly, a, b))
	# From the aerials: the larger heads are on the Junior and Sawa slabs. The eastern slab
	# has low stair caps and chimney rows. The Widok roof is dominated by the sign scaffold.
	var heads: Array = [[Vector3(0.73, 2.4, 1.55)], [Vector3(0.77, 2.4, 1.8), Vector3(0.24, 1.7, 0.9)],
		[Vector3(0.23, 1.45, 0.75), Vector3(0.65, 1.45, 0.9)], [Vector3(0.77, 1.45, 1.0)]][index]
	for head: Vector3 in heads:
		_lbox(width * head.x, -3.5, head.y, 1.5, y, y + head.z, SLAB_END, M_STONE, roof.darkened(0.13))
	var vents: Array = [[0.39, 0.56, 0.89], [0.14, 0.56], [0.14, 0.39, 0.56, 0.89], [0.14, 0.39, 0.89]][index]
	for f: float in vents:
		kit_chimney(width * f, -5.4, y, 0.45, SLAB_END.darkened(0.16), 0.9)
	var mast := width * 0.47
	_kbox(mast - 0.13, mast + 0.13, -4.93, -4.67, y, y + 1.85, PAL_DARK_STEEL)
	_kbox(mast - 0.85, mast + 0.85, -4.95, -4.65, y + 1.36, y + 1.62, PAL_ALUMINIUM)
	if index == SLAB_BILLBOARD:
		_roof_frame(poly, west, y, 2.1, 4.3, SLAB_WORD, Color(1.0, 0.62, 0.15), 0.84, Color("#333640"))


# --- I Oddział PKO: the first branch on Marszałkowska at Sienkiewicza --------------------------

## F's photo and the Google aerial (2026-11-09, thread "Rebuild the first PKO branch building";
## spec docs/landmarks/specs/pko_branch.md). OpenStreetMap maps it as ~26 overlapping building parts
## (a 38 m ring, a 34 m glass tower part, 24 m wings), LoD2 drew the courtyard as hollow walls with
## no roof, and the street-block and photo-front passes had both guessed a brick "Rotunda block"
## front over it. The model replaces all of them (their two entries are gone from
## data/street_blocks/index.json and data/photo_fronts.json): the dark red-brown granite slab on
## Marszałkowska (a two-storey base, tall glass bays between granite piers, a glass top floor), the
## plain side wings round a paved courtyard, the east wing a storey higher. The bank's name is a parody.
## Frame: u along Marszałkowska towards Sienkiewicza (south), v east, away from the street.
const PKO_O := Vector2(-984.0, -30.0)
const PKO_U := Vector2(0.337, 0.941)
const PKO_V := Vector2(0.941, -0.337)
const PKO_LEN := 56.0                   # the slab's length along the street
const PKO_SLAB := 14.0                  # the slab's depth
const PKO_DEEP := 64.0                  # the wings' reach east
const PKO_COURT := Rect2(14.0, 14.0, 26.0, 38.0)   # (u0, v0, du, dv): the courtyard
const PKO_BASE := 11.0                  # the shop floor and two office floors of granite and glass
const PKO_GLASS_TOP := 33.4             # the piers end under the cornice
const PKO_TOP := 34.5
const PKO_PENT_TOP := 38.6              # the curved glass top floor, set back behind the roof terrace
## The set-back top floor's plan (u, v): its street glass bows away from the front to the south (3D
## Tiles top and oblique views, 2026-12-24); it stops 9 m short of Sienkiewicza's end.
const PKO_PENT := [Vector2(0.6, 1.2), Vector2(12.0, 1.8), Vector2(24.0, 3.2), Vector2(35.0, 5.4), Vector2(46.5, 8.2),
		Vector2(46.5, 14.0), Vector2(0.6, 14.0)]
const PKO_TERRACE := Color("#8f9190")   # the terrace's grey slabs
const PKO_COPPER := Color("#4f7f73")    # the green metal edge of the cornice and the top floor
## The roofs' plant (3D Tiles 2026-12-24), `_roof_rows` with u, v of this frame: the top floor's, the wings'.
const PKO_PENT_ROWS := [["box", 10.0, 11.0, 3.4, 2.4, 2.0], ["sky", 24.0, 9.6, 1.1, 0.9, 0.4], ["pale", 28.0, 12.0, 1.8, 1.4, 1.4],
		["box", 41.0, 11.4, 3.0, 2.1, 2.4], ["patch", 34.0, 11.4, 3.2, 1.8, 0.08], ["pale", 17.6, 12.4, 1.2, 0.7, 0.8]]
const PKO_WING_ROWS := [["fans", 5.0, 24.0, 1.2, 5.0, 1.5], ["fans", 5.0, 38.0, 1.2, 5.0, 1.5], ["pale", 9.6, 31.0, 0.35, 12.0, 0.7],
		["box", 4.6, 54.0, 2.4, 3.0, 2.0], ["seam", 48.0, 24.0, 6.6, 0.14, 0.07], ["seam", 48.0, 34.0, 6.6, 0.14, 0.07],
		["pale", 45.0, 41.0, 1.2, 1.2, 0.9], ["box", 52.0, 20.0, 1.4, 1.4, 1.1]]
const PKO_EAST_ROWS := [["box", 20.0, 59.0, 2.4, 2.0, 1.6], ["pale", 28.0, 60.0, 1.0, 1.0, 0.8], ["pale", 34.0, 56.0, 1.0, 1.0, 0.8],
		["seam", 27.0, 58.0, 0.14, 5.0, 0.07]]
## The dark glass box on the wings' south-east corner (u0, v0, u1, v1).
const PKO_CORNER := [44.0, 49.0, 55.4, 63.4]
const PKO_WING := 25.0
const PKO_EAST := 28.5
const PKO_STAIR := 41.0
## Granite, green storefront joinery and bronze fins sampled from the December street references.
const PKO_GRANITE := Color("#7a4b3f")
const PKO_POLISHED := Color("#8d5e51")
const PKO_PLINTH := Color("#5a3a30")
const PKO_TEAL := Color("#1f4a45")
const PKO_BRONZE := Color("#4a3a34")
const PKO_TOWER_GLASS := Color("#607a8b")
const PKO_DARK_GLASS := M_PAVILION + 0.96875
const PKO_DOOR := Color("#182d2d")
const PKO_FASCIA := Color("#1f3f8f")
const PKO_ACCENT := Color("#733d61")
const PKO_SIGN := Color("#f6f2df")
const PKO_WING_WALL := Color("#d2ab98") # the wings' pale pink stone (photos of 30 Nov 2026 along Sienkiewicza)
const PKO_FOOT := 4.4                   # the polished granite ground floor of the wings
const PKO_GARDEN := Color("#8db4b8")    # the glass front to Plac Młynarskiego
const PKO_GLASS := Color("#5f87a3")
const PKO_ROOF := Color("#6c7074")
const PKO_BLUE := Color("#315b98")      # the square projecting signs
const PKO_PAVING := Color("#6f6a64")
## The third coordinate in a ground opening carries its treatment.
enum PkoOpening { WINDOW, CAFE, LOBBY, POSTER_RIGHT, POSTER_LEFT, SINGLE_DOOR = -1, DOUBLE_DOOR = -2 }


func _pko_p(u: float, v: float) -> Vector2:
	return PKO_O + PKO_U * u + PKO_V * v


func _pko_rect(u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	var q := PackedVector2Array([_pko_p(u0, v0), _pko_p(u1, v0), _pko_p(u1, v1), _pko_p(u0, v1)])
	if Geometry2D.is_polygon_clockwise(q):
		q.reverse()
	return q


func _find_pko_branch() -> void:
	_add_site("pko_branch", [_pko_rect(-4.0, -3.0, PKO_LEN + 4.0, PKO_DEEP + 3.0)])


## A wall between two (u, v) points in the frame, facing `out` (plan vector).
func _pko_wall(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, col: Color, run := 0.0) -> void:
	_wall(_pko_p(a.x, a.y), _pko_p(b.x, b.y), y0, y1, out, col, run)


## The west slab's granite band shades two floors of square green glazing and low rails.
## Each tall bay has three lights across, with a bronze pier and a transom at each storey.
func _pko_west_offices(w: float, g: float) -> void:
	kit_face(0.0)
	kit_wall(0.0, w, g + 3.9, g + PKO_TOP, PKO_GRANITE, 0.0)
	var bw := w / 17.0
	var cuts: Array[float] = []
	for row in 8:
		cuts.append(lerpf(g + PKO_BASE, g + PKO_GLASS_TOP, row / 7.0))
	for i in 17:
		var u := (i + 0.5) * bw
		var rooms: Array[Vector2i] = []
		for row in 7:
			if (i * 7 + row * 5) % 17 < 6:
				for col in 3:
					rooms.append(Vector2i(col, row))
		var office := pack_pane(PANE_OFFICE, 0.04, 0.23 if i % 5 == 1 else 0.94)
		kit_face(0.04)
		kit_curtain_grid(u - bw * 0.5 + 0.32, u + bw * 0.5 - 0.32, cuts, 3,
				PKO_TOWER_GLASS, PKO_BRONZE, rooms, office, 0.085, 0.135,
				false, PKO_DARK_GLASS, 0.035)
	for i in 18:
		var u := clampf(i * bw, 0.32, w - 0.32)
		kit_face(0.0)
		kit_proud_block(u - 0.32, u + 0.32, 0.45, g + PKO_BASE, g + PKO_GLASS_TOP, PKO_BRONZE)
	for floor_i in 2:
		var y := g + 6.04 + floor_i * 2.55
		for i in 17:
			var u := (i + 0.5) * bw
			var occupied := (i * 7 + floor_i * 8) % 17 < 6
			var office := pack_pane(PANE_OFFICE, 0.04, 0.23 if i % 5 == 1 else 0.94)
			kit_face(0.04)
			if i % 2 == 0:
				kit_curtain_grid(u - 1.22, u + 1.22, [y, y + 0.48, y + 0.96, y + 1.44, y + 1.92], 3,
						PKO_GLASS, PKO_TEAL, [], office, 0.075, 0.075, occupied, PKO_DARK_GLASS, 0.035)
			else:
				kit_curtain_grid(u - 1.22, u + 1.22, [y, y + 1.92], 1,
						PKO_TOWER_GLASS.darkened(0.28), PKO_BRONZE, [], office, 0.13, 0.14,
						occupied, PKO_DARK_GLASS, 0.035)
				kit_face(0.25)
				kit_railing(u - 1.23, u + 1.24, y, y + 0.78, PKO_BRONZE, 0.65)
		kit_face(0.0)
		kit_ledge(0.0, w, y + 1.95, 0.46, PKO_POLISHED, 0.42)


## Individual openings share a granite pier line. Door leaves sit farther back than the display
## glass. The path follows those steps so the bank stops the car on its drawn facade.
func _pko_ground(w: float, g: float, bays: Array[Vector3], top: float) -> void:
	kit_night("retail")
	var warm := pack_pane(PANE_RETAIL, 0.0, 0.72)
	var path := PackedVector2Array([_w(0.0, 0.0)])
	var last := 0.0
	var previous_face := 0.0
	for i in bays.size() + 1:
		var bay := bays[i] if i < bays.size() else Vector3(w, w, 0.0)
		if bay.x > last:
			var grade := _centre_grade(last, bay.x, 0.31)
			var foot := minf(grade.x, grade.y) - 0.3
			var course := maxf(grade.x, grade.y) + 0.36
			kit_face(0.31)
			kit_wall(last, bay.x, foot, course, PKO_PLINTH, 0.0)
			kit_wall(last, bay.x, course, top, PKO_GRANITE, 0.0)
			_pko_ground_return(last, previous_face, 0.31, foot, top, path)
			path.append(_w(bay.x, 0.31))
			previous_face = 0.31
		if i == bays.size():
			break
		var u := (bay.x + bay.y) * 0.5
		var hw := (bay.y - bay.x) * 0.5
		var kind := int(bay.z)
		var door := kind < 0
		var wall := -0.22 if door else 0.065
		var grade := _centre_grade(bay.x, bay.y, wall)
		var foot := minf(grade.x, grade.y) - 0.3
		var sill := maxf(grade.x, grade.y) + (0.0 if door else 0.5)
		_pko_ground_return(bay.x, previous_face, wall, foot, top, path)
		_centre_plinth(bay.x, bay.y, wall, grade, sill, PKO_PLINTH)
		if door:
			kit_face(wall - 0.05)
			var head := sill + 2.4
			kit_door(u, sill, 2.4, hw, PKO_TEAL, PKO_DOOR)
			_centre_pulls(u, sill, wall, PKO_SIGN, kind == PkoOpening.DOUBLE_DOOR)
			if kind == PkoOpening.DOUBLE_DOOR:
				_kquad(u - 0.034, u + 0.034, sill, head, wall + 0.045, PKO_TEAL)
			kit_face(wall + 0.14)
			kit_canopy(u, head + 0.30, hw + 0.31, 0.52, PKO_TEAL, PKO_GRANITE, true, false)
			kit_face(wall - 0.065)
			var next_kind := int(bays[i + 1].z) if i + 1 < bays.size() else PkoOpening.WINDOW
			kit_curtain_grid(bay.x, bay.y, [head + 0.25, top], 1, PKO_GLASS, PKO_TEAL,
					[], warm, 0.10, 0.08, next_kind in [PkoOpening.CAFE, PkoOpening.LOBBY], PKO_DARK_GLASS, 0.035)
		else:
			kit_face(wall - 0.065)
			var cuts: Array[float] = [sill, lerpf(sill, top, 0.70), top]
			var cols := 2
			var rooms: Array[Vector2i] = []
			var occupied := kind in [PkoOpening.LOBBY, PkoOpening.CAFE]
			if kind == PkoOpening.LOBBY:
				cuts = [sill, lerpf(sill, top, 0.35), lerpf(sill, top, 0.70), top]
				cols = 3
			elif i % 4 == 1:
				rooms.append(Vector2i(0, 0))
			kit_curtain_grid(bay.x, bay.y, cuts, cols, PKO_GLASS.darkened(0.24), PKO_TEAL,
					rooms, warm, 0.095, 0.115, occupied, PKO_DARK_GLASS, 0.035)
			var bank_notice := kind == PkoOpening.LOBBY and bay.y < 27.0
			if bank_notice or kind in [PkoOpening.POSTER_LEFT, PkoOpening.POSTER_RIGHT]:
				var notice := bay.y - 0.54 if bank_notice else u + (0.48 if kind == PkoOpening.POSTER_RIGHT else -0.41)
				_kquad(notice - 0.25, notice + 0.25, sill + 0.54, sill + 1.38,
						wall + 0.04, PKO_SIGN.darkened(0.04))
				_kquad(notice - 0.16, notice + 0.16, sill + 1.12, sill + 1.20,
						wall + 0.08, PKO_TEAL)
		path.append(_w(bay.y, wall))
		last = bay.y
		previous_face = wall
	_pko_ground_return(w, previous_face, 0.0, g - 0.65, top, path)
	_collide(path, false)
	kit_face(0.0)


## A cheek fills each depth change, using the same endpoints as the collision line.
func _pko_ground_return(u: float, from: float, to: float, foot: float, top: float, path: PackedVector2Array) -> void:
	if is_equal_approx(from, to):
		return
	var a := _w(u, from)
	var b := _w(u, to)
	_mode = M_STONE
	_wall(a, b, foot, top, _a if from > to else -_a, PKO_GRANITE.darkened(0.12))
	path.append(b)


## A blue sign band sits under the granite shelf with bold, softly glowing letters.
func _pko_fascia(u0: float, u1: float, g: float, signs_at: Array[float], shelf: bool) -> void:
	# Under the shelf the band hangs near its front edge: set back, the shelf cut the letters' tops
	# off for a driver.
	var back := 0.55 if shelf else 0.31
	kit_face(back)
	kit_ledge(u0, u1, g + 3.70, 0.90, PKO_FASCIA, 0.15)
	_kquad(u0, u1, g + 3.63, g + 3.70, back + 0.15, PKO_ACCENT)
	kit_face(back + 0.15)
	for u in signs_at:
		kit_letters("BANK POLSKA", u, g + 3.73, 0.84, PKO_SIGN, M_LAMP, true)
	kit_face(0.0)
	if shelf:
		kit_proud_block(u0, u1, 0.90, g + 4.6, g + 5.9, PKO_POLISHED, 1)
		var a := _w(u0, 0.0)
		var b := _w(u1, 0.0)
		var c := _w(u1, 0.90)
		var d := _w(u0, 0.90)
		var y := g + 4.6
		_mode = M_STONE
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y),
				Vector3(d.x, y, d.y), Vector3.DOWN, PKO_POLISHED.lightened(0.30))



## End walls show the cut granite courses framing the stair windows near the wing.
func _pko_slab_end(end: float, out: Vector2, g: float) -> void:
	var w := kit_front_out(_pko_p(end, 0.0), _pko_p(end, PKO_SLAB), out)
	var north := end == 0.0
	var bays: Array[Vector3] = []
	if north:
		bays.append(Vector3(w - 3.7, w - 1.15, PkoOpening.CAFE))
	_pko_ground(w, g, bays, g + 3.9)
	kit_wall(0.0, w, g + 3.9, g + PKO_TOP, PKO_GRANITE, 0.0)
	kit_joints(0.0, w, g + 3.9, g + PKO_TOP, 3.5, PKO_TOP, PKO_GRANITE)
	kit_face(0.033)
	kit_joints(0.0, w, g + 3.9, g + PKO_TOP, w, 2.95, PKO_GRANITE)
	var at := 1.72 if north else w - 1.72
	kit_face(0.07)
	var stair_light := pack_pane(PANE_HOME, 0.0, 0.68)
	for row in 8:
		var y := g + 5.4 + row * 3.36
		kit_curtain_grid(at - 0.68, at + 0.68, [y, y + 0.94], 1, PKO_TOWER_GLASS.darkened(0.22),
				PKO_TEAL, [], stair_light, 0.11, 0.11, true, PKO_DARK_GLASS, 0.035)
	kit_face(0.0)


func _build_pko_branch(site: Dictionary) -> void:
	var g := _ground_under(site["zone"][0])
	_g = g
	var west := -PKO_V
	var east := PKO_V
	var north := -PKO_U
	var south := PKO_U
	_pko_slab_end(0.0, north, g)
	_pko_slab_end(PKO_LEN, south, g)
	var w_front := kit_front_out(_pko_p(0.0, 0.0), _pko_p(PKO_LEN, 0.0), west)
	var west_bays: Array[Vector3] = [
		Vector3(0.9, 3.5, PkoOpening.CAFE),
		Vector3(4.2, 6.6, PkoOpening.CAFE),
		Vector3(7.25, 8.15, PkoOpening.SINGLE_DOOR),
		Vector3(8.9, 11.3, PkoOpening.CAFE),
		Vector3(12.2, 15.2, PkoOpening.WINDOW),
		Vector3(16.1, 18.5, PkoOpening.WINDOW),
		Vector3(19.4, 21.35, PkoOpening.WINDOW),
		Vector3(22.0, 26.4, PkoOpening.LOBBY),
		Vector3(26.4, 28.2, PkoOpening.DOUBLE_DOOR),
		Vector3(28.2, 33.0, PkoOpening.LOBBY),
		Vector3(33.8, 36.1, PkoOpening.POSTER_RIGHT),
		Vector3(37.2, 39.35, PkoOpening.POSTER_LEFT),
		Vector3(40.4, 42.55, PkoOpening.WINDOW),
		Vector3(43.65, 45.85, PkoOpening.POSTER_LEFT),
		Vector3(46.95, 49.2, PkoOpening.WINDOW),
		Vector3(50.3, 52.5, PkoOpening.POSTER_LEFT),
		Vector3(53.55, 55.1, PkoOpening.WINDOW),
	]
	_pko_ground(w_front, g, west_bays, g + 3.9)
	_pko_west_offices(w_front, g)
	_pko_fascia(0.0, w_front, g, [27.3, 50.0], true)
	kit_ledge(0.72, 11.7, g + 3.08, 0.56, Color("#202022"), 0.38)
	kit_face(0.38)
	kit_letters("KAWA", 6.2, g + 3.14, 0.46, Color("#ffd692"), M_LAMP)
	kit_face(0.0)
	for u: float in [0.78, 55.2]:
		_kbox(u - 0.089, u + 0.089, 0.15, 0.93, g + 3.72, g + 4.48, PKO_BLUE)
		var at := _w(u, 0.53)
		for side: float in [-1.0, 1.0]:
			kit_front_out(at + _b * 0.36, at - _b * 0.36, _a * side)
			kit_face(0.089)
			kit_letters("BANK", 0.36, g + 3.97, 0.17, PKO_SIGN, M_LAMP)
			kit_front_out(_pko_p(0.0, 0.0), _pko_p(PKO_LEN, 0.0), west)
	# the cornice with its green metal edge, the terrace, and the curved glass top floor behind it
	_kbox(-0.3, w_front + 0.3, 0.0, 0.7, g + PKO_GLASS_TOP, g + PKO_TOP, PKO_GRANITE)
	_mode = M_STONE
	_prism(_pko_rect(-0.3, -0.7, PKO_LEN + 0.3, 0.1), g + PKO_TOP, g + PKO_TOP + 0.25, PKO_COPPER, PKO_COPPER)
	_prism(_pko_rect(PKO_LEN - 0.2, 0.1, PKO_LEN + 0.3, PKO_SLAB), g + PKO_TOP, g + PKO_TOP + 0.25, PKO_COPPER, PKO_COPPER)
	_cap(_pko_rect(0.0, 0.0, PKO_LEN, PKO_SLAB), g + PKO_TOP, PKO_TERRACE)
	var pent := PackedVector2Array()
	for q: Vector2 in PKO_PENT:
		pent.append(_pko_p(q.x, q.y))
	pent = kit_ccw(pent)
	_prism(pent, g + PKO_TOP, g + PKO_PENT_TOP - 0.3, PKO_GLASS.darkened(0.25), Color(0, 0, 0, 0), M_GLASS)
	_prism(_ring_out(pent, 0.3), g + PKO_PENT_TOP - 0.3, g + PKO_PENT_TOP, PKO_COPPER, PKO_ROOF, M_STONE, M_STONE)
	_roof_rows(pent, PKO_O, PKO_U, PKO_V, func(_p: Vector2) -> float: return g + PKO_PENT_TOP, PKO_PENT_ROWS)
	_mode = M_STONE
	var cu0 := PKO_COURT.position.x
	var cu1 := PKO_COURT.end.x
	var cv0 := PKO_COURT.position.y
	var cv1 := PKO_COURT.end.y
	_mode = M_SKIN + float(S_PUNCHED) / 16.0
	_pko_wall(Vector2(0, PKO_SLAB), Vector2(cu0, PKO_SLAB), g + PKO_WING, g + PKO_TOP, east, PKO_WING_WALL)
	_pko_wall(Vector2(cu0, PKO_SLAB), Vector2(cu1, PKO_SLAB), g, g + PKO_TOP, east, PKO_WING_WALL)
	_pko_wall(Vector2(cu1, PKO_SLAB), Vector2(PKO_LEN, PKO_SLAB), g + PKO_WING, g + PKO_TOP, east, PKO_WING_WALL)
	# --- the wings: a ring round the courtyard, plain punched stone
	var outer := _pko_rect(0.0, PKO_SLAB, PKO_LEN, PKO_DEEP)
	_pko_wall(Vector2(0, PKO_SLAB), Vector2(0, PKO_DEEP), g + PKO_FOOT, g + PKO_WING, north, PKO_WING_WALL)
	_pko_wall(Vector2(PKO_LEN, PKO_DEEP), Vector2(PKO_LEN, PKO_SLAB), g + PKO_FOOT, g + PKO_WING, south, PKO_WING_WALL)
	_pko_wall(Vector2(0, PKO_DEEP), Vector2(PKO_LEN, PKO_DEEP), g + PKO_FOOT, g + PKO_EAST, east, PKO_WING_WALL)
	# Each wing keeps its pink upper stone and the granite course that meets the pavement.
	var north_w := kit_front_out(_pko_p(0.0, PKO_SLAB), _pko_p(0.0, PKO_DEEP), north)
	_pko_ground(north_w, g, [], g + PKO_FOOT)
	var south_w := kit_front_out(_pko_p(PKO_LEN, PKO_SLAB), _pko_p(PKO_LEN, PKO_DEEP), south)
	var wing_bays: Array[Vector3] = []
	for k in 13:
		var u := 1.9 + k * 3.8
		var door := k == 3 or k == 6
		wing_bays.append(Vector3(u - 0.90, u + 0.90, PkoOpening.DOUBLE_DOOR if door else PkoOpening.WINDOW))
	_pko_ground(south_w, g, wing_bays, g + PKO_FOOT)
	_pko_fascia(8.0, 30.0, g - 0.14, [19.0], false)
	var east_w := kit_front_out(_pko_p(0.0, PKO_DEEP), _pko_p(PKO_LEN, PKO_DEEP), east)
	var garden_bays: Array[Vector3] = []
	for k in 14:
		var u := 1.5 + k * 3.8
		_mode = M_GLASS
		_pko_wall(Vector2(u, PKO_DEEP + 0.15), Vector2(u + 3.6, PKO_DEEP + 0.15), g + 5.4, g + 20.0, east, PKO_GARDEN)
		var start := east_w - 1.5 - (13 - k) * 3.8
		garden_bays.append(Vector3(start - 3.0, start, PkoOpening.WINDOW))
	_mode = M_STONE
	_pko_ground(east_w, g, garden_bays, g + PKO_FOOT)
	_mode = M_SKIN + float(S_PUNCHED) / 16.0
	# the courtyard's three other faces look inwards
	_pko_wall(Vector2(cu0, cv0), Vector2(cu0, cv1), g, g + PKO_WING, south, PKO_WING_WALL)
	_pko_wall(Vector2(cu1, cv1), Vector2(cu1, cv0), g, g + PKO_WING, north, PKO_WING_WALL)
	_pko_wall(Vector2(cu1, cv1), Vector2(cu0, cv1), g, g + PKO_EAST, west, PKO_WING_WALL)
	_mode = M_STONE
	_cap_holes(outer, [_pko_rect(cu0, cv0, cu1, cv1)], g + PKO_WING, PKO_ROOF)
	# the east wing a storey higher: its roof, and the steps where it rises over the others
	var east_wing := _pko_rect(cu0, cv1, cu1, PKO_DEEP)
	_cap(east_wing, g + PKO_EAST, PKO_ROOF)
	_mode = M_SKIN + float(S_PUNCHED) / 16.0
	_pko_wall(Vector2(cu0, cv1), Vector2(cu0, PKO_DEEP), g + PKO_WING, g + PKO_EAST, north, PKO_WING_WALL)
	_pko_wall(Vector2(cu1, PKO_DEEP), Vector2(cu1, cv1), g + PKO_WING, g + PKO_EAST, south, PKO_WING_WALL)
	# the roofs' plant, the dark glass box on the south-east corner, pale copings round the ring
	_mode = M_STONE
	_roof_rows(outer, PKO_O, PKO_U, PKO_V, func(_p: Vector2) -> float: return g + PKO_WING, PKO_WING_ROWS)
	_roof_rows(east_wing, PKO_O, PKO_U, PKO_V, func(_p: Vector2) -> float: return g + PKO_EAST, PKO_EAST_ROWS)
	var box := _pko_rect(PKO_CORNER[0], PKO_CORNER[1], PKO_CORNER[2], PKO_CORNER[3])
	_prism(box, g + PKO_WING, g + PKO_EAST - 0.2, PKO_GLASS.darkened(0.3), Color(0, 0, 0, 0), M_GLASS)
	_prism(_ring_out(box, 0.25), g + PKO_EAST - 0.2, g + PKO_EAST + 0.15, PKO_COPPER, PKO_ROOF, M_STONE, M_STONE)
	for r: Array in [[0.0, PKO_SLAB, 0.45, PKO_DEEP], [PKO_LEN - 0.45, PKO_SLAB, PKO_LEN, PKO_CORNER[1]], [0.0, PKO_DEEP - 0.45, cu0, PKO_DEEP]]:
		_prism(_pko_rect(r[0], r[1], r[2], r[3]), g + PKO_WING, g + PKO_WING + 0.4, PLANT_PALE, PLANT_PALE, M_STONE, M_STONE)
	# the pale stair block that rises over the slab from the courtyard's north-west corner
	_prism(_pko_rect(7.0, PKO_SLAB - 0.1, 15.5, PKO_SLAB + 9.0), g + PKO_WING, g + PKO_STAIR, PKO_WING_WALL.lightened(0.12), PKO_ROOF, M_STONE, M_STONE)
	# the courtyard floor, paved dark
	_mode = M_STONE
	_cap(_pko_rect(cu0, cv0, cu1, cv1), g + 0.05, PKO_PAVING)
	_mode = M_STONE


# --- TR Warszawa's building site, the gold scissors and the Christmas market -----------------

## F's photos of 2026-11-15 (13, Plac Defilad and Marszałkowska's side, from the pavement): the
## plot west of the museum as it stands now, not as an empty pit: a black hoarding all round with a
## navy gate and the green site board, a concrete shell (a ground floor of wall panels over scaffold
## openings, an upper block, a stair core in red climbing formwork with its working platform and
## rebar sprouting from every top edge, a scaffold cage round a rebar bundle), two red tower cranes
## numbered 1 and 2, four flagpoles with the contractors' banners (parodies), blue skips, timber
## stacks, red bins, a blue portable toilet, a yellow container, a navy concrete hopper. The same
## day, in front of the museum, the giant gold scissors on their granite plinth, and on the square
## west of the plot the Christmas market going up. All in the museum's frame (MSN, MSN_AXIS): u along
## its long side (towards the south-south-east), v out of the Plac Defilad face (towards the Palace).
const TR_U := Vector2(-62.0, 16.0)   # the plot along u
const TR_V := Vector2(46.0, 117.0)   # and across, almost to the Palace's wing (F's aerial, 2026-11-15)
const TR_BLACK := Color("#1d1e20")   # the hoarding's black boards
const TR_GATE := Color("#263a73")    # the gate's navy leaves
const TR_GREEN := Color("#1f7a52")   # the site board
const TR_YARD := Color("#74716b")    # the yard's wet grey concrete
const TR_CONCRETE := Color("#9a9c9a")
const TR_CONCRETE_L := Color("#a8a9a5")
const TR_FORM := Color("#c2302b")    # the climbing formwork
const TR_STEEL := Color("#3b3f44")   # scaffold, rails, openings
const TR_REBAR := Color("#2d2c2c")
const TR_CRANE := Color("#c8402f")   # the cranes' red lattice
const TR_SKIP := Color("#2d4f94")    # the blue skips and the toilet
const TR_TIMBER := Color("#c49a62")
const TR_YELLOW := Color("#e0b92a")
## The cranes: [u, v, mast height, jib angle (deg, from +u), jib length, counter-jib length, number].
const TR_CRANES := [[-50.0, 90.0, 36.0, 15.0, 40.0, 11.0, 1], [10.0, 74.0, 44.0, 205.0, 46.0, 12.0, 2]]


func _tr_frame() -> void:
	_o = MSN
	_a = MSN_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)


func _find_tr() -> void:
	_tr_frame()
	_add_site("tr", [_tr_rect(0.5)])


## The plot's rectangle in the museum's frame, grown by `grow` metres.
func _tr_rect(grow: float) -> PackedVector2Array:
	return _rect((TR_U.x + TR_U.y) * 0.5, (TR_V.x + TR_V.y) * 0.5,
			(TR_U.y - TR_U.x) * 0.5 + grow, (TR_V.y - TR_V.x) * 0.5 + grow)


## A world point from the current local frame.
func _tr_p(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## A bar between two local points (a rail, a lattice member, a post).
func _tr_bar(u0: float, v0: float, y0: float, u1: float, v1: float, y1: float, w: float, col: Color) -> void:
	_beam(_tr_p(u0, v0, y0), _tr_p(u1, v1, y1), w, col)


func _build_tr(_site: Dictionary) -> void:
	_tr_frame()
	var plot := _tr_rect(0.0)
	_g = _ground_under(plot)
	var g := _g
	var cu := (TR_U.x + TR_U.y) * 0.5
	var cv := (TR_V.x + TR_V.y) * 0.5
	_mode = M_STONE
	# The yard: wet grey concrete inside the hoarding.
	_lbox(cu, cv, (TR_U.y - TR_U.x) * 0.5 - 0.3, (TR_V.y - TR_V.x) * 0.5 - 0.3, g - 0.3, g + 0.12, TR_YARD, M_STONE, TR_YARD)
	_tr_hoarding(g)
	_tr_shell(g)
	_tr_yard(g)
	_tr_far(g)
	_tr_flags(g)
	for c: Array in TR_CRANES:
		_tr_crane(c)
	_tr_frame()
	_collide(plot)


## The hoarding: black boards on all four runs, the navy gate in the museum-side run, the green
## site board beside it with the navy and yellow panels, a red-white barrier outside.
func _tr_hoarding(g: float) -> void:
	var u0 := TR_U.x
	var u1 := TR_U.y
	var v0 := TR_V.x
	var v1 := TR_V.y
	var t := 0.1
	var gate := Vector2(-8.0, 2.0)
	var top := g + 2.4
	_lbox((u0 + gate.x) * 0.5, v0 + t, (gate.x - u0) * 0.5, t, g - 0.3, top, TR_BLACK, M_STONE)
	_lbox((gate.y + u1) * 0.5, v0 + t, (u1 - gate.y) * 0.5, t, g - 0.3, top, TR_BLACK, M_STONE)
	_lbox((gate.x + gate.y) * 0.5, v0 + t, (gate.y - gate.x) * 0.5, t, g - 0.3, g + 2.6, TR_GATE, M_STONE)
	for pu: float in [gate.x, gate.y]:
		_lbox(pu, v0 + t, 0.18, 0.18, g - 0.3, g + 3.0, TR_STEEL, M_STONE)
	_lbox((u0 + u1) * 0.5, v1 - t, (u1 - u0) * 0.5, t, g - 0.3, top, TR_BLACK, M_STONE)
	_lbox(u0 + t, (v0 + v1) * 0.5, t, (v1 - v0) * 0.5 - 2.0 * t, g - 0.3, top, TR_BLACK, M_STONE)
	_lbox(u1 - t, (v0 + v1) * 0.5, t, (v1 - v0) * 0.5 - 2.0 * t, g - 0.3, top, TR_BLACK, M_STONE)
	# The site board on the museum-side run: green with its white words, the navy and yellow panels
	# beside it (the photo's corner on the pavement).
	_ubox(-36.0, -24.0, v0 - 0.08, v0 + 0.02, g + 0.3, g + 2.3, TR_GREEN, M_STONE, TR_GREEN)
	_ubox(-24.0, -17.0, v0 - 0.08, v0 + 0.02, g + 0.3, g + 2.3, Color("#27408a"), M_STONE)
	_ubox(-20.6, -19.0, v0 - 0.1, v0 - 0.08, g + 0.9, g + 1.7, TR_YELLOW, M_STONE)
	_usign("TEATR TR", -30.0, v0 - 0.1, g + 1.2, -_b, 7.0, 0.7, Color(0.95, 0.98, 0.95))
	_usign("BUDOWA", -30.0, v0 - 0.1, g + 0.5, -_b, 4.0, 0.5, Color(0.95, 0.98, 0.95))
	# The red-white barrier plank on its feet, with the pedestrian sign's post.
	_ubox(-52.0, -48.0, v0 - 0.7, v0 - 0.62, g + 0.5, g + 1.0, Color("#d4382f"), M_STONE)
	_ubox(-52.0, -48.0, v0 - 0.7, v0 - 0.62, g + 1.0, g + 1.4, Color("#ecebe6"), M_STONE)
	for fu: float in [-51.8, -48.2]:
		_ubox(fu - 0.1, fu + 0.1, v0 - 0.9, v0 - 0.4, g, g + 0.2, TR_CONCRETE, M_STONE)


## A working platform along a face: a steel deck at y with a mesh rail round three sides (posts
## every 2.4 m, the top rail), `out` the side the deck sticks out to (-1 towards -v, +1 towards +v).
func _tr_deck(u0: float, u1: float, vf: float, depth: float, out: float, y: float) -> void:
	var v_out := vf + out * depth
	_ubox(u0, u1, minf(vf, v_out), maxf(vf, v_out), y, y + 0.22, TR_STEEL, M_STONE, TR_STEEL)
	var n := maxi(int((u1 - u0) / 2.4), 1)
	for i in n + 1:
		var pu := lerpf(u0, u1, float(i) / n)
		_tr_bar(pu, v_out, y + 0.22, pu, v_out, y + 1.25, 0.08, TR_STEEL)
	_tr_bar(u0, v_out, y + 1.25, u1, v_out, y + 1.25, 0.07, TR_STEEL)
	_tr_bar(u0, v_out, y + 0.7, u1, v_out, y + 0.7, 0.05, TR_STEEL)
	for eu: float in [u0, u1]:
		_tr_bar(eu, vf, y + 1.25, eu, v_out, y + 1.25, 0.07, TR_STEEL)


## Rebar sprouting from a top edge: n thin dark sticks over the rectangle, h tall.
func _tr_rebar(u0: float, u1: float, v0: float, v1: float, y: float, h: float, n: int) -> void:
	for i in n:
		var k := float(i) / maxi(n - 1, 1)
		var pu := lerpf(u0, u1, k)
		var pv := v0 if i % 2 == 0 else v1
		_tr_bar(pu, pv, y, pu, pv, y + h * (0.75 + 0.25 * float((i * 7) % 5) / 4.0), 0.05, TR_REBAR)


## The concrete shell: the ground-floor wall with its scaffold openings, the upper block and the tall
## left block, the red stair core on climbing formwork, the platforms, the scaffold cage and the
## low east wing.
func _tr_shell(g: float) -> void:
	var v_s := 60.0   # the shell's face towards the museum
	_ubox(-54.0, -6.0, v_s, 82.0, g, g + 5.6, TR_CONCRETE, M_STONE, TR_CONCRETE_L)
	# The openings under the first slab: scaffold behind a yellow net band.
	for i in 6:
		var ou := -52.0 + i * 7.6
		_ubox(ou, ou + 5.2, v_s - 0.18, v_s, g + 0.3, g + 2.9, TR_STEEL, M_STONE)
		_ubox(ou, ou + 5.2, v_s - 0.2, v_s - 0.17, g + 0.3, g + 0.8, TR_YELLOW, M_STONE)
	# The upper block and the taller block on the west end (bigger panels, form-tie holes).
	_ubox(-54.0, -24.0, v_s, 82.0, g + 5.6, g + 13.4, TR_CONCRETE_L, M_STONE, TR_CONCRETE)
	_ubox(-54.0, -44.0, v_s, 82.0, g + 13.4, g + 17.2, TR_CONCRETE_L, M_STONE, TR_CONCRETE)
	_ubox(-33.0, -24.0, v_s + 3.0, 82.0, g + 13.4, g + 15.8, TR_CONCRETE_L, M_STONE, TR_CONCRETE)
	for pu: float in [-44.0, -34.0, -24.0]:
		_ubox(pu - 0.08, pu + 0.08, v_s - 0.06, v_s, g + 5.6, g + 13.4, TR_CONCRETE.darkened(0.15), M_STONE)
	# The stair core in red climbing formwork, with its own top platform and the ladder.
	_ubox(-42.0, -36.5, v_s - 1.1, v_s, g + 7.0, g + 19.4, TR_FORM, M_STONE, TR_FORM)
	_ubox(-42.0, -36.5, v_s - 0.9, v_s - 0.8, g + 7.0, g + 19.4, TR_FORM.darkened(0.25), M_STONE)
	_tr_deck(-43.0, -35.5, v_s - 1.1, 1.0, -1.0, g + 19.4)
	_tr_bar(-39.0, v_s - 1.15, g + 7.0, -39.0, v_s - 1.15, g + 19.4, 0.1, TR_STEEL)
	# The working platform round the first upper floor, on brackets, with a mesh rail.
	_tr_deck(-55.5, -22.0, v_s, 2.2, -1.0, g + 13.0)
	for bu in 6:
		var bx := -53.0 + bu * 5.8
		_tr_bar(bx, v_s - 2.0, g + 13.0, bx, v_s, g + 11.2, 0.09, TR_STEEL)
	# Rebar sprouting from the tops.
	_tr_rebar(-54.0, -44.0, v_s + 0.4, 81.6, g + 17.2, 1.8, 22)
	_tr_rebar(-33.0, -24.0, v_s + 3.4, 81.6, g + 15.8, 1.6, 14)
	_tr_rebar(-54.0, -45.0, v_s + 0.4, 81.6, g + 5.6, 0.0, 0)
	# Scaffold cage round a rebar bundle on the first slab: four posts, three decks, the bundle.
	var cu := -19.5
	var cv := 70.0
	for sx: float in [-1.5, 1.5]:
		for sz: float in [-1.5, 1.5]:
			_tr_bar(cu + sx, cv + sz, g + 5.6, cu + sx, cv + sz, g + 16.0, 0.12, TR_STEEL)
	for k in 3:
		var dy := g + 8.2 + k * 2.6
		_ubox(cu - 1.6, cu + 1.6, cv - 1.6, cv + 1.6, dy, dy + 0.12, Color("#8a6f46"), M_STONE)
		_tr_bar(cu - 1.5, cv - 1.5, dy + 1.0, cu + 1.5, cv - 1.5, dy + 1.0, 0.05, TR_STEEL)
		_tr_bar(cu - 1.5, cv - 1.5, dy + 1.0, cu - 1.5, cv + 1.5, dy + 1.0, 0.05, TR_STEEL)
	_ubox(cu - 0.4, cu + 0.4, cv - 0.4, cv + 0.4, g + 5.6, g + 19.0, TR_REBAR, M_STONE)
	# The low east wing: a wall to 7 m with its own platform and a red form box at its end.
	_ubox(-6.0, 6.0, v_s, 80.0, g, g + 7.0, TR_CONCRETE, M_STONE, TR_CONCRETE_L)
	for i in 3:
		var ou := -4.8 + i * 3.8
		_ubox(ou, ou + 3.0, v_s - 0.18, v_s, g + 0.3, g + 2.9, TR_STEEL, M_STONE)
	_tr_deck(-6.5, 6.5, v_s, 1.8, -1.0, g + 6.8)
	_ubox(1.0, 4.5, v_s - 0.5, v_s, g + 7.0, g + 10.5, TR_FORM, M_STONE, TR_FORM)
	_tr_rebar(-6.0, 6.0, v_s + 0.4, 79.6, g + 7.0, 1.4, 12)


## The yard along the museum-side run: timber, skips, bins, the toilet, the container, rebar,
## blue insulation pallets, the hopper and a few white big bags.
func _tr_yard(g: float) -> void:
	var y0 := g + 0.12
	# Timber stacks (long, strapped).
	_ubox(-34.0, -24.0, 49.6, 53.0, y0, y0 + 1.5, TR_TIMBER, M_STONE, TR_TIMBER.darkened(0.12))
	_ubox(-22.0, -12.0, 49.6, 52.6, y0, y0 + 1.35, TR_TIMBER.lightened(0.05), M_STONE, TR_TIMBER.darkened(0.1))
	_ubox(-58.0, -50.0, 63.0, 65.6, y0, y0 + 1.2, TR_TIMBER, M_STONE, TR_TIMBER.darkened(0.12))
	# Blue skips with rubble in them (the third filled with earth).
	for k in 3:
		var su: float = [-46.0, -39.5, 3.5][k]
		_ubox(su - 2.8, su + 2.8, 50.4, 52.6, y0, y0 + 1.6, TR_SKIP, M_STONE, TR_SKIP.darkened(0.45))
		var fill := Color("#7a6a55") if k == 2 else Color("#a9a49a")
		_ubox(su - 2.4, su + 2.4, 50.8, 52.2, y0 + 1.2, y0 + 1.95 + 0.2 * k, fill, M_STONE, fill.lightened(0.08))
	# The portable toilet and the red bins.
	_ubox(-35.4, -34.2, 54.4, 55.6, y0, y0 + 2.3, Color("#3a63b3"), M_STONE, Color("#e8eaec"))
	for k in 3:
		_ubox(-56.8 + k * 1.1, -55.9 + k * 1.1, 52.0, 52.9, y0, y0 + 1.1, Color("#b8211f"), M_STONE, Color("#3d3d3f"))
	# The yellow container in the corner.
	_ubox(9.0, 15.0, 48.6, 51.2, y0, y0 + 2.6, TR_YELLOW, M_STONE, TR_YELLOW.darkened(0.15))
	# Rebar bundles on the ground and the blue insulation pallets.
	_ubox(-31.0, -13.0, 55.0, 56.6, y0, y0 + 0.45, TR_REBAR, M_STONE)
	_ubox(-30.0, -17.0, 56.8, 57.9, y0, y0 + 0.3, Color("#3a3d41"), M_STONE)
	for k in 5:
		_ubox(-44.0 + (k % 3) * 1.9, -42.4 + (k % 3) * 1.9, 54.0 + (k / 3) * 1.8, 55.4 + (k / 3) * 1.8, y0, y0 + 1.2,
				Color("#58a4dc"), M_STONE, Color("#7bbbe8"))
	# The navy concrete hopper on four legs by the west end.
	for hx: float in [-1.2, 1.2]:
		for hz: float in [-1.2, 1.2]:
			_tr_bar(-58.5 + hx, 69.0 + hz, y0, -58.5 + hx, 69.0 + hz, y0 + 3.0, 0.14, TR_GATE)
	_ubox(-60.0, -57.0, 67.5, 70.5, y0 + 3.0, y0 + 6.2, TR_GATE, M_STONE, TR_STEEL)
	_ubox(-59.4, -57.6, 68.1, 69.9, y0 + 6.2, y0 + 7.4, TR_STEEL, M_STONE)
	# A few big bags and pallets.
	for p: Array in [[-26.0, 59.0], [-9.0, 55.0], [6.5, 55.5], [-2.0, 94.0], [-30.0, 90.0]]:
		_ubox(p[0] - 0.55, p[0] + 0.55, p[1] - 0.55, p[1] + 0.55, y0, y0 + 1.1, Color("#dcd9d2"), M_STONE, Color("#cfcbc2"))
	_ubox(-12.0, -10.8, 58.4, 59.6, y0, y0 + 0.14, Color("#8a6f46"), M_STONE)


## The plot's far end towards the Palace (F's aerial, 2026-11-15: the site runs almost to the
## Palace's wing): the foundation slab with its rebar mats, the dug earth beyond it, the site
## offices (two storeys of containers with an outside stair), a yellow excavator, pallets.
func _tr_far(g: float) -> void:
	var y0 := g + 0.12
	# The next slab: a low concrete raft with rebar mats laid on it and starter bars at its edge.
	_ubox(-52.0, -12.0, 86.0, 97.0, y0, y0 + 0.6, TR_CONCRETE, M_STONE, TR_CONCRETE_L)
	for k in 4:
		var mu := -49.0 + k * 9.0
		_ubox(mu, mu + 7.0, 87.5, 95.5, y0 + 0.6, y0 + 0.72, TR_REBAR, M_STONE)
	_tr_rebar(-52.0, -12.0, 86.2, 96.8, y0 + 0.6, 1.2, 16)
	# The dug earth: brown ground, a heap and a ramp down into it.
	_ubox(-58.0, 8.0, 99.0, 113.0, y0, y0 + 0.06, Color("#8a6a48"), M_STONE, Color("#8a6a48"))
	_frustum(_rect(-24.0, 106.0, 7.0, 4.0), y0 + 0.06, _rect(-24.5, 106.0, 2.5, 1.2), y0 + 3.2, Color("#7d5f40"), Color("#8f7050"))
	# The site offices: two storeys of white containers by the west run, the stair and its landing.
	for k in 2:
		var cy := y0 + k * 2.7
		_ubox(-59.5, -47.5, 110.0, 114.0, cy, cy + 2.6, Color("#e8e8e4"), M_STONE, Color("#b9bbbd"))
		for w in 4:
			var wu := -58.5 + w * 3.0
			_ubox(wu, wu + 1.4, 109.94, 110.0, cy + 1.0, cy + 2.0, Color("#3c4a5a"), M_STONE)
	_ubox(-47.5, -45.5, 110.5, 113.5, y0 + 2.6, y0 + 2.75, TR_STEEL, M_STONE)
	_tr_bar(-45.5, 108.0, y0, -45.5, 112.0, y0 + 2.7, 0.9, TR_STEEL)
	_tr_bar(-45.0, 110.5, y0 + 2.75, -45.0, 113.5, y0 + 2.75, 0.06, TR_STEEL)
	# The excavator on the earth: tracks, the yellow body and cab, the boom, the stick, the bucket.
	var eu := -8.0
	var ev := 104.0
	for sz: float in [-1.2, 1.2]:
		_ubox(eu - 2.0, eu + 2.0, ev + sz - 0.35, ev + sz + 0.35, y0 + 0.06, y0 + 0.9, Color("#2b2b2c"), M_STONE)
	_ubox(eu - 1.6, eu + 1.4, ev - 1.3, ev + 1.3, y0 + 0.9, y0 + 2.1, TR_YELLOW, M_STONE, TR_YELLOW.darkened(0.1))
	_ubox(eu + 0.1, eu + 1.4, ev - 1.3, ev - 0.1, y0 + 2.1, y0 + 3.4, TR_YELLOW, M_STONE, TR_YELLOW.darkened(0.1))
	_ubox(eu + 1.38, eu + 1.42, ev - 1.2, ev - 0.2, y0 + 2.4, y0 + 3.3, Color("#3c4a5a"), M_STONE)
	_tr_bar(eu + 1.2, ev + 0.4, y0 + 2.0, eu + 4.6, ev + 0.4, y0 + 4.6, 0.45, TR_YELLOW)
	_tr_bar(eu + 4.6, ev + 0.4, y0 + 4.6, eu + 6.2, ev + 0.4, y0 + 1.2, 0.32, TR_YELLOW)
	_ubox(eu + 5.7, eu + 6.9, ev - 0.2, ev + 1.0, y0 + 0.4, y0 + 1.3, TR_STEEL, M_STONE)
	# Pallets of blocks and a timber stack by the slab.
	for p: Array in [[-5.0, 88.0], [-2.6, 88.0], [-5.0, 90.4]]:
		_ubox(p[0] - 1.0, p[0] + 1.0, p[1] - 1.0, p[1] + 1.0, y0, y0 + 1.2, Color("#b7b1a6"), M_STONE, Color("#c9c3b8"))
	_ubox(2.0, 12.0, 86.0, 88.6, y0, y0 + 1.2, TR_TIMBER, M_STONE, TR_TIMBER.darkened(0.12))


## Four white flagpoles with the contractors' banners (parodies, no words): pink, black over
## yellow, two blues with a red mark.
func _tr_flags(g: float) -> void:
	var v := 47.3
	var specs := [[-18.0, Color("#c24a7e"), Color("#e9a7c5")], [-15.3, Color("#2b2b3a"), Color("#e2cf55")],
			[-12.6, Color("#3f56a8"), Color("#7f93d6")], [-9.9, Color("#2f45a0"), Color("#c2302b")]]
	for s: Array in specs:
		var u: float = s[0]
		_tr_bar(u, v, g, u, v, g + 11.0, 0.14, Color("#e8e8e6"))
		var col: Color = s[1]
		var w := 1.3
		_ubox(u + 0.1, u + 0.1 + w, v - 0.03, v + 0.03, g + 6.2, g + 10.7, col, M_STONE, col)
		_ubox(u + 0.2, u + 0.2 + w * 0.8, v - 0.045, v + 0.045, g + 8.2, g + 8.9, s[2], M_STONE)


## A tower crane at [u, v, mast h, jib deg, jib length, counter length, number]: a red lattice mast
## on a concrete foot with its number on white plates, the slewing deck, the cab, the lattice jib
## with a trolley and hook, the counter-jib with its concrete blocks, the A-frame with four ties and
## a red lamp on the top.
func _tr_crane(c: Array) -> void:
	_tr_frame()
	var g := _g
	var base := _w(c[0], c[1])
	var h: float = c[2]
	var jl: float = c[4]
	var cl: float = c[5]
	_o = base
	_a = Vector2.from_angle(deg_to_rad(c[3]) + MSN_AXIS.angle())
	_b = Vector2(-_a.y, _a.x)
	var hw := 0.8
	_ubox(-2.4, 2.4, -2.4, 2.4, g - 0.3, g + 1.0, TR_CONCRETE, M_STONE, TR_CONCRETE_L)
	# The mast: four legs, an X on every face, a rung on every other panel.
	for sx: float in [-hw, hw]:
		for sz: float in [-hw, hw]:
			_tr_bar(sx, sz, g + 1.0, sx, sz, g + h, 0.3, TR_CRANE)
	var n := int(h / 3.0)
	for k in n:
		var ya := g + 1.0 + (h - 1.0) * float(k) / n
		var yb := g + 1.0 + (h - 1.0) * float(k + 1) / n
		var flip := k % 2 == 0
		for face in 4:
			var pa := Vector2(-hw, hw if face % 2 == 0 else -hw)
			var pb := Vector2(hw, hw if face % 2 == 0 else -hw)
			if face >= 2:
				pa = Vector2(pa.y, pa.x)
				pb = Vector2(pb.y, pb.x)
			if flip:
				_tr_bar(pa.x, pa.y, ya, pb.x, pb.y, yb, 0.17, TR_CRANE)
			else:
				_tr_bar(pb.x, pb.y, ya, pa.x, pa.y, yb, 0.17, TR_CRANE)
		if k % 2 == 0:
			_tr_bar(-hw, hw, yb, hw, hw, yb, 0.08, TR_CRANE)
			_tr_bar(-hw, -hw, yb, hw, -hw, yb, 0.08, TR_CRANE)
	# The number on a white plate on two faces: 1 or 2 in black strokes.
	var num: int = c[6]
	for face_v: float in [hw, -hw]:
		_tr_digit(num, face_v, g + h * 0.42)
	# The slewing deck, the cab on the jib's side, the jib and the counter-jib.
	_ubox(-1.3, 1.3, -1.0, 1.0, g + h, g + h + 0.85, TR_CRANE.darkened(0.2), M_STONE)
	_ubox(0.5, 2.1, -2.2, -0.9, g + h - 1.5, g + h + 0.9, Color("#d9dad5"), M_STONE, Color("#c9cac5"))
	_ubox(1.9, 2.15, -2.0, -1.1, g + h - 1.0, g + h + 0.5, Color("#35505f"), M_STONE)
	var seg := 2.6
	var m := int(jl / seg)
	for i in m:
		var x0 := 0.5 + (jl - 0.5) * float(i) / m
		var x1 := 0.5 + (jl - 0.5) * float(i + 1) / m
		var top0 := g + h + 2.6 - 1.3 * float(i) / m
		var top1 := g + h + 2.6 - 1.3 * float(i + 1) / m
		var side := -0.45 if i % 2 == 0 else 0.45
		_tr_bar(x0, 0.0, top0, x1, 0.0, top1, 0.2, TR_CRANE)
		_tr_bar(x0, side, g + h + 1.0, x1, 0.0, top1, 0.13, TR_CRANE)
		_tr_bar(x0, 0.45, g + h + 1.0, x1, 0.45, g + h + 1.0, 0.2, TR_CRANE)
		_tr_bar(x0, -0.45, g + h + 1.0, x1, -0.45, g + h + 1.0, 0.2, TR_CRANE)
	var mc := int(cl / seg)
	for i in mc:
		var x0 := -cl * float(i) / mc
		var x1 := -cl * float(i + 1) / mc
		_tr_bar(x0, 0.0, g + h + 2.3, x1, 0.0, g + h + 2.0, 0.1, TR_CRANE)
		_tr_bar(x0, 0.45 if i % 2 == 0 else -0.45, g + h + 1.0, x1, 0.0, g + h + 2.0, 0.07, TR_CRANE)
		_tr_bar(x0, 0.45, g + h + 1.0, x1, 0.45, g + h + 1.0, 0.2, TR_CRANE)
		_tr_bar(x0, -0.45, g + h + 1.0, x1, -0.45, g + h + 1.0, 0.2, TR_CRANE)
	# The counterweight: stacked concrete blocks at the counter-jib's end.
	_ubox(-cl + 0.2, -cl + 3.0, -0.9, 0.9, g + h + 0.1, g + h + 1.5, Color("#8a8a86"), M_STONE, Color("#7d7d79"))
	_ubox(-cl + 0.2, -cl + 3.0, -0.9, 0.9, g + h + 1.5, g + h + 2.6, Color("#9a9a95"), M_STONE, Color("#8a8a86"))
	# The A-frame over the deck, its four ties and the trolley with its hook line.
	var apex := g + h + 8.6
	_tr_bar(0.0, 0.45, g + h + 0.3, 0.0, 0.0, apex, 0.14, TR_CRANE)
	_tr_bar(0.0, -0.45, g + h + 0.3, 0.0, 0.0, apex, 0.14, TR_CRANE)
	for sd: float in [0.2, -0.2]:
		_tr_bar(0.0, sd, apex - 0.2, jl * 0.45, sd * 0.5, g + h + 2.3, 0.04, TR_REBAR)
		_tr_bar(0.0, sd, apex - 0.2, jl * 0.9, sd * 0.2, g + h + 1.6, 0.04, TR_REBAR)
		_tr_bar(0.0, sd, apex - 0.2, -cl, sd * 0.4, g + h + 2.3, 0.04, TR_REBAR)
	_ubox(jl * 0.55 - 0.6, jl * 0.55 + 0.6, -0.4, 0.4, g + h + 0.4, g + h + 1.0, Color("#3c3f43"), M_STONE)
	_tr_bar(jl * 0.55, 0.0, g + h + 0.4, jl * 0.55, 0.0, g + h * 0.45, 0.04, TR_REBAR)
	_ubox(jl * 0.55 - 0.25, jl * 0.55 + 0.25, -0.25, 0.25, g + h * 0.45 - 0.6, g + h * 0.45, TR_YELLOW, M_STONE)
	_red_lamp(_rect(0.0, 0.0, 0.25, 0.25), apex, apex + 0.6)
	_mode = M_STONE
	_tr_frame()


## The crane's number on a white plate on the mast's face at local v = `fv` (mirrored on the far
## face so both read right from outside): a 7-segment-ish 1 or 2 in black.
func _tr_digit(n: int, fv: float, y: float) -> void:
	var s := signf(fv)
	var v0 := fv if s > 0.0 else fv - 0.06
	var v1 := fv + 0.06 if s > 0.0 else fv
	_ubox(-0.55, 0.55, v0, v1, y, y + 1.2, Color("#ecebe6"), M_STONE)
	var vv0 := v1 if s > 0.0 else v0 - 0.03
	var vv1 := v1 + 0.03 if s > 0.0 else v0
	var segs: Array = []
	if n == 1:
		segs = [[-0.06, 0.06, 0.1, 1.1]]
	else:
		segs = [[-0.3, 0.3, 1.0, 1.1], [0.2, 0.3, 0.6, 1.1], [-0.3, 0.3, 0.55, 0.65], [-0.3, -0.2, 0.1, 0.65], [-0.3, 0.3, 0.1, 0.2]]
	for sg: Array in segs:
		var ua: float = sg[0] * s
		var ub: float = sg[1] * s
		_ubox(minf(ua, ub), maxf(ua, ub), vv0, vv1, y + sg[2], y + sg[3], Color("#1d1e20"), M_STONE)


# --- The gold scissors in front of the museum (F's photo, 2026-11-15) ----------------------------

## A giant pair of scissors in gold bronze, open, standing on their points on a low granite plinth
## on the square in front of the museum's Plac Defilad face: two long blades crossing at a pivot
## about 5 m up, each handle ending in a ring, the rings turned a little off the blades' plane.
const SCIS_C := Vector2(-24.0, 29.5)   # the plinth's centre (museum frame)
const SCIS_GOLD := Color("#c9972f")
const SCIS_GRANITE := Color("#bdb9b0")


func _find_nozyce() -> void:
	_tr_frame()
	_add_site("nozyce", [_rect(SCIS_C.x, SCIS_C.y, 4.4, 3.6)])


func _build_nozyce(_site: Dictionary) -> void:
	_tr_frame()
	_g = _ground_under(_rect(SCIS_C.x, SCIS_C.y, 3.3, 2.5))
	var g := _g
	_o = _w(SCIS_C.x, SCIS_C.y)
	var yb := g + 0.95
	_mode = M_STONE
	_lbox(0.0, 0.0, 3.3, 2.5, g - 0.3, yb, SCIS_GRANITE, M_STONE, SCIS_GRANITE.lightened(0.06))
	_lbox(0.0, 0.0, 3.3, 2.5, g - 0.3, g + 0.12, SCIS_GRANITE.darkened(0.12), M_STONE)
	# Blade A: tip on the left, over the pivot, up and to the right into its ring; blade B the mirror.
	_nz_blade(Vector2(-1.3, 0.0), Vector2(0.0, 4.9), Vector2(0.9, 6.9), 0.12, 38.0, yb)
	_nz_blade(Vector2(1.05, 0.0), Vector2(0.0, 4.9), Vector2(-1.35, 6.9), -0.12, -32.0, yb)
	# The pivot screw between the blades.
	_ubox(-0.3, 0.3, -0.26, 0.26, yb + 4.6, yb + 5.2, SCIS_GOLD.darkened(0.1), M_GOLD)
	_tr_frame()
	_collide(_rect(SCIS_C.x, SCIS_C.y, 3.3, 2.5))


## One blade: tip, pivot and ring centre in (u, y) over the plinth top, its depth `vz`, the ring
## turned `ang` degrees off the plane. The blade thickens from tip to pivot, the shank is slimmer.
func _nz_blade(tip: Vector2, pivot: Vector2, ring: Vector2, vz: float, ang: float, yb: float) -> void:
	var m1 := tip.lerp(pivot, 0.4)
	_tr_bar(tip.x, vz, yb + tip.y, m1.x, vz, yb + m1.y, 0.32, SCIS_GOLD)
	_tr_bar(m1.x, vz, yb + m1.y, pivot.x, vz, yb + pivot.y, 0.62, SCIS_GOLD)
	_tr_bar(pivot.x, vz, yb + pivot.y, ring.x, vz, yb + ring.y - 0.45, 0.34, SCIS_GOLD)
	var r := 0.78
	var pts: Array[Vector3] = []
	var ca := cos(deg_to_rad(ang))
	var sa := sin(deg_to_rad(ang))
	for k in 8:
		var t := TAU * float(k) / 8.0
		pts.append(_tr_p(ring.x + r * cos(t) * ca, vz + r * cos(t) * sa, yb + ring.y + r * sin(t)))
	for k in 8:
		_beam(pts[k], pts[(k + 1) % 8], 0.2, SCIS_GOLD, true, M_GOLD)


# --- The two obelisks on Plac Defilad (F's photos and links, 2026-11-15 and 2026-11-17) ---------

## The 1955 granite obelisks on the Palace's Marszałkowska side (F, 2026-11-17: "two stand today,
## there were four at first"), one in each paved semicircle at the Palace's north and south ends.
## Measured on Google's 3D mesh on 2026-12-26 (F: "an obelisk has the wrong height"): 27.3 m over the
## paving, both of them, at (-1165.4, 32.5) and (-1038.0, 377.6). They stood here as 12 m stubs, a
## number nobody had measured, 3 to 5 m off their spots, each beside an invented granite box.
## The profile is from street photos (Mapillary 935524843682369, 323572202472148): a wide two-step
## plinth, two blocks and a sloped moulding, the die with bronze garlands under a Greek key band, a
## cornice, two more steps with small openings, and a slim tapering shaft with a low point.
## The museum's frame (u along Marszałkowska, southwards; v westwards).
const OBELISKS := [Vector2(-112.7, 110.9), Vector2(255.1, 110.2)]
const OBELISK_STONE := Color("#938f84")
const OBELISK_BRONZE := Color("#55695a")
const OBELISK_SHAFT := 7.9   # where the shaft starts
const OBELISK_TOP := 26.2    # where it ends; the point takes it to OBELISK_TIP
const OBELISK_TIP := 27.3
## A low granite air shaft of the Palace's underground at the park's edge, beside the north obelisk. The
## map has it as a building, so it was drawn as a 2.5 m hut with a shop front; the street photos show
## a block about 1.1 m high.
const OBELISK_SHAFT_BOX := Vector2(-110.3, 140.6)
## The bar round the south obelisk: two eight-sided tents (a white one and a grey one) and white parasols
## inside the semicircle's kerb. The map holds only the grey tent, as a building, so it stood here as a
## brown round hut (F, 2026-12-26: "odd boxes"). From the 3D view: [x and z from the obelisk, radius].
const OBELISK_TENTS := [[Vector2(-4.4, 8.6), 3.7, Color("#e9e6de")], [Vector2(3.6, 8.2), 4.0, Color("#6d7074")]]
const OBELISK_PARASOLS := [Vector2(-10.9, 1.0), Vector2(-9.4, 4.6), Vector2(-5.6, 0.2), Vector2(-4.6, 3.6),
		Vector2(5.3, -3.2), Vector2(6.4, 0.4), Vector2(9.7, -5.0), Vector2(10.4, -1.5), Vector2(10.6, 2.0)]


func _find_obeliski() -> void:
	_tr_frame()
	var zones: Array = []
	for c: Vector2 in OBELISKS:
		zones.append(_rect(c.x, c.y, 3.1, 3.1))
	zones.append(_rect(OBELISK_SHAFT_BOX.x, OBELISK_SHAFT_BOX.y, 1.3, 1.7))
	var bar := _w(OBELISKS[1].x, OBELISKS[1].y)
	for t: Array in OBELISK_TENTS:
		zones.append(_octagon(bar + (t[0] as Vector2), float(t[1])))
	_add_site("obeliski", zones)


## Eight corners round `c` in the world.
func _octagon(c: Vector2, r: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for k in 8:
		ring.append(c + Vector2.from_angle(TAU * (float(k) + 0.5) / 8.0) * r)
	return ring


## The bar in the south obelisk's semicircle: the tents, and a table under each parasol.
func _obelisk_bar() -> void:
	_tr_frame()
	var bar := _w(OBELISKS[1].x, OBELISKS[1].y)
	_mode = M_STONE
	for t: Array in OBELISK_TENTS:
		var c := bar + (t[0] as Vector2)
		var ring := _octagon(c, float(t[1]))
		var g := _ground_under(ring)
		var cloth: Color = t[2]
		_frustum(ring, g - 0.2, ring, g + 2.3, cloth.darkened(0.12))
		_frustum(_octagon(c, float(t[1]) + 0.2), g + 2.3, _octagon(c, 0.5), g + 4.1, cloth)
		_pyramid(_octagon(c, 0.5), g + 4.1, g + 4.6, cloth.lightened(0.05))
		_collide(ring)
	for i in OBELISK_PARASOLS.size():
		var c: Vector2 = bar + OBELISK_PARASOLS[i]
		var g := _ground_under(_octagon(c, 0.5))
		_beam(Vector3(c.x, g, c.y), Vector3(c.x, g + 2.6, c.y), 0.09, Color("#8b8378"))
		_pyramid(_octagon(c, 1.85), g + 2.4, g + 3.1, Color("#efece4"))
		_frustum(_octagon(c, 0.55), g + 0.68, _octagon(c, 0.5), g + 0.76, Color("#7a5a3c"))
		_pyramid(_octagon(c, 0.5), g + 0.76, g + 0.77, Color("#8a6a48"))


func _build_obeliski(_site: Dictionary) -> void:
	var st := OBELISK_STONE
	for c: Vector2 in OBELISKS:
		_tr_frame()
		_g = _ground_under(_rect(c.x, c.y, 3.0, 3.0))
		var g := _g
		_o = _w(c.x, c.y)
		_mode = M_STONE
		# The plinth's two steps, the lower and the upper block.
		for r: Array in [[3.0, -0.3, 0.55, 0.05], [2.55, 0.55, 0.9, 0.0], [1.95, 0.9, 2.3, 0.1], [1.7, 2.3, 3.2, 0.06]]:
			var half: float = r[0]
			_lbox(0.0, 0.0, half, half, g + float(r[1]), g + float(r[2]), st.darkened(r[3]), M_STONE, st.lightened(0.06))
		_frustum(_rect(0.0, 0.0, 1.7, 1.7), g + 3.2, _rect(0.0, 0.0, 1.4, 1.4), g + 3.55, st.lightened(0.05))
		_lbox(0.0, 0.0, 1.4, 1.4, g + 3.55, g + 6.1, st, M_STONE)
		_lbox(0.0, 0.0, 1.5, 1.5, g + 5.0, g + 5.55, st.darkened(0.22), M_STONE, st)
		_lbox(0.0, 0.0, 1.72, 1.72, g + 6.1, g + 6.55, st.lightened(0.05), M_STONE, st.lightened(0.08))
		_lbox(0.0, 0.0, 1.42, 1.42, g + 6.55, g + 7.2, st, M_STONE, st.lightened(0.05))
		_lbox(0.0, 0.0, 1.24, 1.24, g + 7.2, g + OBELISK_SHAFT, st, M_STONE, st.lightened(0.05))
		# On each face the key band's light meander and the garlands: three swags between four drops.
		for f4 in 4:
			var f := Vector2.from_angle(PI * 0.5 * f4)
			var s := Vector2(-f.y, f.x)
			for k in 4:
				var q := s * (-1.05 + 0.7 * k)
				var key := f * 1.52 + q
				var hk := (f.abs() * 0.04) + (s.abs() * 0.2)
				_lbox(key.x, key.y, hk.x, hk.y, g + 5.12, g + 5.42, st.lightened(0.1), M_STONE)
				var a := _w_of(f * 1.44 + q)
				_beam(Vector3(a.x, g + 4.95, a.y), Vector3(a.x, g + 4.05, a.y), 0.16, OBELISK_BRONZE)
				if k < 3:
					var m := _w_of(f * 1.46 + q + s * 0.35)
					var e := _w_of(f * 1.44 + q + s * 0.7)
					_beam(Vector3(a.x, g + 4.9, a.y), Vector3(m.x, g + 4.55, m.y), 0.18, OBELISK_BRONZE)
					_beam(Vector3(m.x, g + 4.55, m.y), Vector3(e.x, g + 4.9, e.y), 0.18, OBELISK_BRONZE)
			# The dark opening in the step under the shaft.
			var slot := f * 1.43
			var hs := (f.abs() * 0.03) + (s.abs() * 0.22)
			_lbox(slot.x, slot.y, hs.x, hs.y, g + 6.7, g + 7.05, Color("#35352f"), M_STONE)
		_frustum(_rect(0.0, 0.0, 1.1, 1.1), g + OBELISK_SHAFT, _rect(0.0, 0.0, 0.6, 0.6), g + OBELISK_TOP, st.lightened(0.04))
		_pyramid(_rect(0.0, 0.0, 0.6, 0.6), g + OBELISK_TOP, g + OBELISK_TIP, st.lightened(0.1))
		_collide(_rect(0.0, 0.0, 3.0, 3.0))
	# The air shaft: a granite block with a dark grille in each face under a flat slab.
	_tr_frame()
	var b := OBELISK_SHAFT_BOX
	_g = _ground_under(_rect(b.x, b.y, 1.0, 1.4))
	_lbox(b.x, b.y, 1.0, 1.4, _g - 0.3, _g + 1.0, st, M_STONE)
	_lbox(b.x, b.y, 1.02, 1.1, _g + 0.35, _g + 0.8, Color("#3c3d3a"), M_STONE)
	_lbox(b.x, b.y, 0.7, 1.42, _g + 0.35, _g + 0.8, Color("#3c3d3a"), M_STONE)
	_lbox(b.x, b.y, 1.12, 1.52, _g + 1.0, _g + 1.14, st.lightened(0.06), M_STONE, st.lightened(0.12))
	_collide(_rect(b.x, b.y, 1.1, 1.5))
	_obelisk_bar()
	_tr_frame()


## A local point of the obelisk (its own axes) in the world.
func _w_of(p: Vector2) -> Vector2:
	return _o + _a * p.x + _b * p.y


# --- The Cepelia pavilion and Zodiak (F's photos, 2026-11-08) ---------------------------------

## Two 1960s modernist pavilions in the start area (R5 of docs/design/start-area-real.md), rebuilt
## from F's photos (/mnt/project-files/pkin-surroundings/photos/S3-cepelia, E1-zodiak; spec
## docs/landmarks/specs/pavilions.md). Cepelia (Marszałkowska by Al. Jerozolimskie, Zygmunt
## Stępiński 1966, restored 2024 as a book and vinyl store): on a granite plinth with steps, a dark
## glass ground floor set back under an upper storey that floats on it; the upper storey is a ribbed
## silver band, a ribbon of dark teal glass and a deep ribbed silver fascia; a white stair core with
## upright fins closes the south end; a teal tile mosaic on the west front; the shop's parody name on
## the roof over the north end. Zodiak (Pasaż Wiecha, the Warsaw Architecture Pavilion): a white
## frame round a glass ground floor, a white concrete slab with a glass rail and a strip of grasses,
## a glass upper room set back behind a terrace under a white slatted pergola, the white neon word
## over the back. Both frames: u along the long side (north to south), v out of the front.
const CEP_OSM := "Pawilon Cepelii"
const CEP_ALONG := Vector2(0.344, 0.939)
const CEP_FRONT := Vector2(0.939, -0.344)   # east: Marszałkowska
const CEP_PLINTH := 0.26       # the floor's level under the pavilion (SQ_LIFT): no step
const CEP_LOW := 3.6           # the ground floor's top over the plinth
const CEP_BAND := 5.4          # the ribbed band's top (F's photo 2026-12-01: a deep silver overhang)
const CEP_GLASS_TOP := 7.75    # the upper storey's tall glass, up to a thin edge
const CEP_TOP := 8.0           # the fascia's top (OSM h 8)
const CEP_RECESS := 1.6        # the ground floor's set-back under the upper storey
## The upper storey's glass: the shop lit warm behind it (the bookshelves in F's photo).
const CEP_GLASS_UP := Color("#5c6058")
const CEP_DOWNLIGHT := Color("#ffd89a")
const CEP_FRAME := Color("#33383d")
const CEP_SILVER := Color("#c3c7cb")
const CEP_RIB := Color("#a9aeb3")
const CEP_EDGE := Color("#e8e8e4")
const CEP_ROOF := Color("#e4e1d8")   # white (the city's 2026 render)
const CEP_MOSAIC := Color("#2b7a86")
const CEP_WORD := "EMPIRYK"
const CEP_SIGN := Color(1.0, 0.9, 0.7)   # warm bulb letters (F's dusk photo, 2026-12-01)
const ZOD_OSM := "Zodiak"
const ZOD_FRONT := Vector2(-0.939, 0.344)   # west: Pasaż Wiecha's square
const ZOD_LOW := 3.4           # the ground floor's top
const ZOD_SLAB := 4.2          # the terrace slab's top
const ZOD_H := 7.1             # the upper room's top
const ZOD_ROOF := 0.45
const ZOD_TERRACE := 3.2       # the upper room's set-back from the front
const ZOD_WHITE := Color("#eceae4")
const ZOD_CONCRETE := Color("#dddad2")
const ZOD_GLASS := Color("#5f7782")
const ZOD_RAIL := Color("#a9bcc6")
const ZOD_GRASS := Color("#7d8a4e")
const ZOD_WORD := "ZODIAK"
const ZOD_COLOUR := Color(0.5, 0.72, 1.0)   # blue-white neon (F's night photo, 2026-11-19)


func _find_modern_pavilions() -> void:
	for spec: Array in [["cepelia", CEP_OSM], ["zodiak", ZOD_OSM]]:
		var q := _landmark(spec[1])
		if q.size() < 3:
			continue
		_add_site(spec[0], [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == spec[0]:
			sites[-1]["outline"] = _simplify(q, 0.4)


func _build_cepelia(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["outline"]
	_g = _ground_under(outline)
	var r := _pav_frame(outline, CEP_ALONG, CEP_FRONT)
	var u0 := r.position.x
	var u1 := r.end.x
	var v0 := r.position.y
	var v1 := r.end.y
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The granite plinth with its steps (F's corner photos): a metre and a half round the pavilion.
	# F 2026-12-01: no plinth steps; the square's floor (SQ_LIFT) runs flush to the glass.
	var b := g + CEP_PLINTH
	# F 2026-12-01 ("all Empik should be remodelled to look like it now", the dusk photo of the
	# reopened pavilion): one long box, no stair core of its own. The upper storey overhangs a
	# glazed ground floor set back on every side; it is a deep band of ribbed silver cladding, a
	# full-height glass storey with the shop lit warm behind it, and a slim ribbed fascia; lantern
	# downlights in the overhang; the name in warm bulb letters on posts on the roof's edge.
	var low := _urect(u0 + CEP_RECESS, u1 - CEP_RECESS, v0 + CEP_RECESS, v1 - CEP_RECESS)
	_prism(low, b, b + CEP_LOW, CEP_GLASS_UP.lightened(0.15), none, M_PAVILION)
	_mullions(low, b, b + CEP_LOW, 2.4, 0.05, CEP_FRAME)
	# The teal tile mosaic on the west front's north half (the street-front photo).
	_ubox(u0 + 3.0, u0 + 10.0, v0 + CEP_RECESS - 0.25, v0 + CEP_RECESS - 0.02, b, b + CEP_LOW - 0.2, CEP_MOSAIC)
	var top := _urect(u0, u1, v0, v1)
	_mode = M_STONE
	_soffit(top, b + CEP_LOW, CEP_EDGE.darkened(0.05))
	_prism(top, b + CEP_LOW, g + CEP_BAND, CEP_SILVER, none, M_STONE)
	_mullions(top, b + CEP_LOW, g + CEP_BAND, 0.3, 0.03, CEP_RIB)
	_prism(top, g + CEP_BAND, g + CEP_GLASS_TOP, CEP_GLASS_UP, none, M_PAVILION)
	_mullions(top, g + CEP_BAND, g + CEP_GLASS_TOP, 2.4, 0.06, CEP_FRAME)
	_prism(top, g + CEP_GLASS_TOP, g + CEP_TOP, CEP_SILVER, CEP_ROOF, M_STONE, M_STONE)
	_mullions(top, g + CEP_GLASS_TOP, g + CEP_TOP, 0.3, 0.03, CEP_RIB)
	# The shop's ceiling lights seen through the glass: a warm band under the upper ceiling.
	var lit := _urect(u0 + 0.05, u1 - 0.05, v0 + 0.05, v1 - 0.05)
	_prism(lit, g + CEP_GLASS_TOP - 0.55, g + CEP_GLASS_TOP - 0.4, CEP_DOWNLIGHT, none, M_LAMP)
	# The lantern downlights in the overhang's underside, a row round the recessed ground floor.
	var dl := b + CEP_LOW - 0.03
	var dn := maxi(2, roundi((u1 - u0) / 2.4))
	for k in dn:
		var du := lerpf(u0 + 1.0, u1 - 1.0, (float(k) + 0.5) / float(dn))
		for dv: float in [v0 + 0.8, v1 - 0.8]:
			_ubox(du - 0.18, du + 0.18, dv - 0.18, dv + 0.18, dl - 0.25, dl, CEP_DOWNLIGHT, M_LAMP, CEP_DOWNLIGHT)
	# The street entrance: two pillars in green tile, a red-and-green Christmas garland over the doors.
	var eu := (u0 + u1) * 0.5 + 3.0
	for pu: float in [eu - 2.3, eu + 2.3]:
		_ubox(pu - 0.35, pu + 0.35, v1 - CEP_RECESS - 0.35, v1 - CEP_RECESS + 0.35, b, b + CEP_LOW, Color("#2f6b5c"), M_STONE, Color("#2f6b5c"))
	_xmas_begin()  # the garland only
	for pu: float in [eu - 2.3, eu + 2.3]:
		_ubox(pu - 0.5, pu + 0.5, v1 - CEP_RECESS + 0.35, v1 - CEP_RECESS + 0.7, b, b + 3.1, Color("#2d5a2a"), M_STONE, Color("#2d5a2a"))
	_ubox(eu - 2.8, eu + 2.8, v1 - CEP_RECESS + 0.35, v1 - CEP_RECESS + 0.75, b + 2.7, b + 3.3, Color("#2d5a2a"), M_STONE, Color("#2d5a2a"))
	for k in 7:
		var gu := eu - 2.4 + 0.8 * float(k)
		_ubox(gu - 0.14, gu + 0.14, v1 - CEP_RECESS + 0.72, v1 - CEP_RECESS + 0.82, b + 2.9, b + 3.2, Color("#d8343a"), M_LAMP, Color("#d8343a"))
	_xmas_end(_box_of([_urect(eu - 3.0, eu + 3.0, v1 - CEP_RECESS, v1 - CEP_RECESS + 1.0)]).grow(4.0))
	# The glass roof light in the middle of the roof (the city's 2026 render).
	var um := (u0 + u1) * 0.5
	var vm := (v0 + v1) * 0.5
	_ubox(um - 5.0, um + 5.0, vm - 3.0, vm + 3.0, g + CEP_TOP, g + CEP_TOP + 0.45, CEP_FRAME, M_STONE, Color("#6d93a0"))
	# The name in warm bulb letters on slim posts over the roof's edge: over the north end, facing
	# the crossing, and over the street front.
	var sy := g + CEP_TOP + 0.9
	for sp: Array in [[u0 + 0.8, vm, 0.6 * (v1 - v0)], [u0 + 6.0, v1 - 0.5, 9.0]]:
		var su := float(sp[0])
		var sv := float(sp[1])
		var sw := float(sp[2])
		if absf(sv - vm) < 0.01:
			for o: float in [-0.3, 0.3]:
				_ubox(su - 0.04, su + 0.04, sv + o * sw - 0.04, sv + o * sw + 0.04, g + CEP_TOP, sy + 0.2, CEP_FRAME)
		else:
			for o: float in [-0.3, 0.3]:
				_ubox(su + o * sw - 0.04, su + o * sw + 0.04, sv - 0.04, sv + 0.04, g + CEP_TOP, sy + 0.2, CEP_FRAME)
	_usign(CEP_WORD, u0 + 0.8, vm, sy, -_a, 0.6 * (v1 - v0), 1.5, CEP_SIGN)
	_usign(CEP_WORD, u0 + 6.0, v1 - 0.5, sy, _b, 9.0, 1.5, CEP_SIGN)
	_collide(_urect(u0 + CEP_RECESS, u1 - CEP_RECESS, v0 + CEP_RECESS, v1 - CEP_RECESS))


func _build_zodiak(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["outline"]
	_g = _ground_under(outline)
	var r := _pav_frame(outline, CEP_ALONG, ZOD_FRONT)
	var u0 := r.position.x
	var u1 := r.end.x
	var v0 := r.position.y
	var v1 := r.end.y
	var g := _g
	var none := Color(0, 0, 0, 0)
	# The ground floor: glass in a white frame, lit warm at night.
	var low := _urect(u0, u1, v0, v1 - 0.3)
	_prism(low, g - 0.4, g + ZOD_LOW, ZOD_GLASS.lightened(0.15), none, M_PAVILION)
	_mullions(low, g, g + ZOD_LOW, 1.7, 0.05, ZOD_WHITE)
	# The white terrace slab over it, a little proud at the front.
	_ubox(u0, u1, v0, v1 + 0.5, g + ZOD_LOW, g + ZOD_SLAB, ZOD_CONCRETE, M_STONE, ZOD_CONCRETE.darkened(0.08))
	_mode = M_STONE
	_soffit(_urect(u0, u1, v1 - 0.3, v1 + 0.5), g + ZOD_LOW, ZOD_WHITE.darkened(0.1))
	# The strip of grasses and the glass rail at the terrace's front.
	_ubox(u0 + 0.6, u1 - 0.6, v1 - 0.9, v1 - 0.15, g + ZOD_SLAB, g + ZOD_SLAB + 0.45, ZOD_GRASS)
	_ubox(u0, u1, v1 + 0.3, v1 + 0.4, g + ZOD_SLAB, g + ZOD_SLAB + 1.0, ZOD_RAIL)
	# The glass upper room behind the terrace, its flat white roof.
	var up := _urect(u0, u1, v0, v1 - ZOD_TERRACE)
	_prism(up, g + ZOD_SLAB, g + ZOD_H, ZOD_GLASS.lightened(0.1), none, M_PAVILION)
	_mullions(up, g + ZOD_SLAB, g + ZOD_H, 1.7, 0.05, ZOD_WHITE)
	var roof_y := g + ZOD_H + ZOD_ROOF
	var roof_v := v1 - ZOD_TERRACE
	_prism(up, g + ZOD_H, roof_y, ZOD_WHITE, Color("#747779"), M_STONE, M_STONE)
	kit_shaded_parapet_ring(up, roof_y, 0.28, 0.27, ZOD_WHITE)
	var roof_mid := (v0 + roof_v) * 0.5
	for f: float in [0.37, 0.49, 0.61, 0.73]:
		kit_shed_lantern(lerpf(u0, u1, f), roof_mid, 1.1, 1.45, roof_y, 0.34, 0.0, 0.0,
				PAL_GLASS_STEEL, PAL_ALUMINIUM)
	_ubox(u0 + 1.3, u0 + 3.8, roof_mid - 1.3, roof_mid + 1.15, roof_y, roof_y + 0.70,
			PAL_ALUMINIUM, M_STONE, PAL_ROOF_PALE)
	# The slatted pergola over the terrace: thin white slats across it, a beam along its front.
	var y := g + ZOD_H + 0.05
	_ubox(u0, u1, v1 + 0.15, v1 + 0.45, y, y + 0.35, ZOD_WHITE)
	var n := maxi(2, roundi((u1 - u0) / 0.8))
	for k in n + 1:
		var u := lerpf(u0 + 0.1, u1 - 0.1, float(k) / n)
		_ubox(u - 0.06, u + 0.06, v1 - ZOD_TERRACE, v1 + 0.15, y + 0.1, y + 0.3, ZOD_WHITE)
	# The white neon word over the roof's front edge, facing the square.
	# F, 2026-11-19: on the FRONT (the square's side), standing on the upper room's roof edge.
	var sv := v1 - ZOD_TERRACE - 0.25
	_usign(ZOD_WORD, (u0 + u1) * 0.5, sv, g + ZOD_H + ZOD_ROOF + 0.6, _b, 0.75 * (u1 - u0), 2.2, ZOD_COLOUR)   # a little bigger (F, 2026-11-19)
	# The little neon star over the "i" (F's night photo): a lit plus and a lit diamond.
	var su := (u0 + u1) * 0.5 + 0.08 * 0.75 * (u1 - u0)
	var sy := g + ZOD_H + ZOD_ROOF + 0.6 + 2.35
	_lbox(su, sv, 0.03, 0.03, g + ZOD_H, sy - 0.2, Color("#2b2c2f"), M_STONE)   # its stem on the roof
	_lbox(su, sv, 0.3, 0.03, sy - 0.04, sy + 0.04, ZOD_COLOUR, M_LAMP, ZOD_COLOUR)
	_lbox(su, sv, 0.04, 0.03, sy - 0.3, sy + 0.3, ZOD_COLOUR, M_LAMP, ZOD_COLOUR)
	_lbox(su, sv, 0.12, 0.03, sy - 0.12, sy + 0.12, ZOD_COLOUR, M_LAMP, ZOD_COLOUR)
	# String lights over the square (the photo): bulbs hung from the pergola's front beam out to
	# three poles in the square, one sagging fan.
	var top_y := g + ZOD_H + 0.22   # inside the pergola beam, so the string is welded to it
	for f in [0.12, 0.5, 0.88]:
		var uu := lerpf(u0, u1, f)
		var from := _w(uu, v1 + 0.3)
		var to := _w(uu + (f - 0.5) * 6.0, v1 + 12.0)
		_beam(Vector3(to.x, g - 0.2, to.y), Vector3(to.x, g + 6.6, to.y), 0.12, Color("#2b2c2f"))
		_pow_festoon(Vector3(from.x, top_y, from.y), Vector3(to.x, g + 6.5, to.y), 0.6, 7)
	_collide(low)


# --- Pasaż Wiecha's pavilions (first scene items 4-5, 2026-11-02) ------------------------------

## The low shop pavilions on Pasaż Wiecha, the walkway behind the Eastern Wall's stores, from the
## Mac photo report (docs/landmarks/photo-reports/dt_pawilony.md: three Commons photos of the
## pasaż and the 2025 GUGiK orthophoto): two-storey flat-roofed modernist boxes, a black and dark
## distinct premises under a dark fascia, an upper band with one
## strip window round it, a flat roof with service runs and terrace strips. Four OpenStreetMap outlines, found by
## their vertex average (two sit under or against the slabs, whose outlines hold the same
## points): north to south the podium row under the slab behind Sawa, the block by tower75, the
## pavilion on the square by Chmielna, and the podium under the south slab by Aleje
## Jerozolimskie. OSM gives them 4.3-7.6 m; the photos show two storeys, so all stand WIECHA_TOP
## high. The strip in front of Scena Relax stays in the theatre's LoD2 model (one mass with it). The pasaż's paving, lamp masts and furniture are
## first_scene.gd's; Zodiak (the glass pavilion with the overhanging roof) is its own site.
const WIECHA_AT := [Vector2(-863.2, 178.7), Vector2(-826.1, 226.8), Vector2(-827.8, 182.7),
		Vector2(-803.6, 317.4)]
const WIECHA_LOW := 3.8        # the shop storey's top
const WIECHA_FASCIA := 0.4     # the dark fascia over the shopfronts
const WIECHA_BOARD_FACE := 0.07
const WIECHA_STRIP := Vector2(4.9, 6.1)   # the upper band's strip window (over the ground)
const WIECHA_TOP := 7.2
const WIECHA_SHOP := Color("#2b3035")
const WIECHA_FRAME := Color("#1b1d20")
const WIECHA_WHITE := Color("#e9e8e3")
const WIECHA_GLASS := Color("#3b4753")
const WIECHA_ROOFS := [Color("#a3a19b"), Color("#5d6062"), Color("#595b60"), Color("#505359")]
const WIECHA_ROOF_FRAMES := [
	[Vector2(-877.6, 149.0), Vector2(-852.2, 218.0)],
	[Vector2(-834.0, 219.2), Vector2(-828.6, 234.6)],
	[Vector2(-847.6, 196.5), Vector2(-806.5, 182.2)],
	[Vector2(-821.6, 303.1), Vector2(-807.0, 342.7)],
]


func _find_wiecha() -> void:
	var zones: Array[PackedVector2Array] = []
	var outlines: Array[PackedVector2Array] = []
	for at: Vector2 in WIECHA_AT:
		var outline := PackedVector2Array()
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() >= 3 and float(bld["mh"]) < 0.5 and _centre(q).distance_to(at) < 1.5:
				outline = _simplify(q, 0.4)
				zones.append(_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER)))
				break
		outlines.append(outline)
	_add_site("wiecha", zones)
	if not sites.is_empty() and sites[-1]["key"] == "wiecha":
		sites[-1]["outlines"] = outlines


func _build_wiecha(site: Dictionary) -> void:
	var none := Color(0, 0, 0, 0)
	var idx := -1
	for outline: PackedVector2Array in site["outlines"]:
		idx += 1
		if outline.size() < 3:
			continue
		_g = _ground_under(outline)
		var g := _g
		_wiecha_ground(outline, idx, g)
		# Keep the fascia in the gallery wall plane. The old projecting slab left a
		# sun-shadow edge across the ledge that broke into teeth at driving distance.
		_prism(outline, g + WIECHA_LOW, g + WIECHA_LOW + WIECHA_FASCIA, WIECHA_FRAME, none, M_STONE)
		# Złota 11 and Widok 26 have raw grey stone and concrete bands.
		var roof_y := g + WIECHA_TOP
		var cap := WIECHA_STONE if idx in [WIECHA_KEBAB_AT, WIECHA_WIDOK] else WIECHA_WHITE
		_prism(outline, g + WIECHA_LOW + WIECHA_FASCIA, g + WIECHA_STRIP.x, cap, none, M_STONE)
		_wiecha_gallery(outline, g)
		_prism(outline, g + WIECHA_STRIP.y, roof_y, cap, WIECHA_ROOFS[idx], M_STONE, M_STONE)
		kit_shaded_parapet_ring(outline, roof_y, 0.35, 0.28, cap.darkened(0.12))
		_wiecha_roof(idx, roof_y)
		_wiecha_life(outline, idx, g)
		_collide(outline)
	_mode = M_STONE


## Put glass and mullions in the wall opening, flush with the fascia and concrete.
func _wiecha_gallery(outline: PackedVector2Array, g: float) -> void:
	var low := g + WIECHA_STRIP.x
	var high := g + WIECHA_STRIP.y
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		var count := maxi(1, roundi(width / 1.5))
		var left := 0.0
		for k in range(1, count):
			var mid := width * k / count
			_kquad(left, mid - 0.055, low, high, 0.0, WIECHA_GLASS, M_PAVILION + 0.5)
			_kquad(mid - 0.055, mid + 0.055, low, high, 0.0, WIECHA_FRAME)
			left = mid + 0.055
		_kquad(left, width, low, high, 0.0, WIECHA_GLASS, M_PAVILION + 0.5)


## Each roof has its own service layout. U runs along the marked edge of the roof in the
## orthophoto. Negative V is inboard, so the narrow terrace stays clear of the tall slab.
func _wiecha_roof(index: int, y: float) -> void:
	var frame: Array = WIECHA_ROOF_FRAMES[index]
	kit_front(frame[0], frame[1])
	var curb := Color("#9b9b94")
	var steel := Color("#b0b4b3")
	var plant := Color("#67734e")
	match index:
		0:
			# Gravel terrace beside Złota 11, with pavers, a few small units and one planted bed.
			_kbox(8.0, 61.0, -1.32, -0.67, y - 0.12, y + 0.14, PAL_PALE_CONCRETE)
			for u: float in [13.0, 34.5, 57.5, 66.5]:
				_lbox(u, -1.72, 0.65, 0.28, y, y + 0.51, curb, M_STONE, steel)
			_lbox(2.7, -2.04, 1.25, 0.59, y, y + 0.42, curb, M_STONE, plant)
		1:
			# The freestanding pavilion's single long rooflight and rear exhausts.
			kit_shed_lantern(8.2, -4.8, 4.0, 1.45, y, 0.54, 0.0, 0.0, PAL_GLASS_STEEL, steel)
			for u: float in [4.4, 11.9]:
				_lbox(u, -7.8, 0.6, 0.46, y, y + 0.65, curb, M_STONE, PAL_ROOF_DARK)
		2:
			# Transverse light strips and dividing curbs on the link between the slabs.
			for u: float in [5.0, 11.5, 18.0, 24.5, 31.0, 37.5]:
				_kbox(u, u + 0.32, -12.1, -1.05, y, y + 0.30, curb)
			for u: float in [7.8, 14.4, 27.2, 33.8]:
				kit_shed_lantern(u, -7.3, 0.58, 3.3, y, 0.38, 0.0, 0.0, PAL_GLASS_STEEL, PAL_ROOF_PALE)
			_lbox(19.8, -2.0, 1.2, 0.68, y, y + 0.45, curb, M_STONE, plant)
		3:
			# The south podium has the largest mechanical yard: two ranks of equipment and
			# broad right-angle ducts, with a clear strip between the plant and the slab.
			_kbox(4.0, 36.0, -4.0, -2.0, y, y + 0.25, PAL_ROOF_GREY)
			for u: float in [7.8, 15.1, 22.4, 29.7, 34.5]:
				_lbox(u, -7.6, 1.6, 1.15, y, y + 0.88, curb, M_STONE, steel)
				_lbox(u, -8.6, 0.85, 0.45, y + 0.88, y + 1.18, PAL_DARK_STEEL)
			for u: float in [10.2, 24.8, 33.0]:
				_kbox(u, u + 0.85, -16.47, -11.1, y + 0.28, y + 0.95, steel)
				_kbox(u - 3.0, u + 0.85, -17.8, -16.47, y, y + 0.67, steel.darkened(0.11))
				_kbox(u + 0.10, u + 0.75, -12.0, -11.35, y, y + 0.28, PAL_DARK_STEEL)
			_lbox(19.5, -12.9, 1.45, 1.0, y, y + 0.92, curb, M_STONE, PAL_ROOF_PALE)
			_lbox(32.0, -20.0, 1.55, 0.9, y, y + 0.49, curb, M_STONE, PAL_ROOF_PALE)


# Passage-side shops and the older lit display rhythm on the pavilion returns.
# The shop kit and night modes share the building surface and sign atlas.
const WIECHA_FRONT := Vector2(-0.937, 0.349)   # towards the pasaż (first_scene.gd's -FRAME_T)
const WIECHA_BAY := 2.2  # the older service-side display rhythm
const WIECHA_DISPLAYS := [Color("#f2c27a"), Color("#f6dcae"), Color("#9fd0e8"), Color("#f2a7b8"), Color("#b8e0a8")]
const WIECHA_FRAMES := [Color("#7a2630"), Color("#24425f"), Color("#2f5b3f"), Color("#3a3a3e")]
const WIECHA_WORDS := ["APTEKA", "KWIATY", "KANTOR", "PIZZA", "BAR MLECZNY", "KLUB"]
const WIECHA_HATCH := Color("#ffb454")
const WIECHA_WIDOK := 3  # Widok 26, on the corner by Aleje Jerozolimskie
const WIECHA_FOOD := ["ATOMIK 24H", "KEBAB 24H", "PIZZA", "NOCNY", "KEBAB 24H"]
const WIECHA_KEBAB_AT := 0   # the outline (in WIECHA_AT order) that carries the kebab hatch
## The Chmielna pavilion's café, in the FirstScene passage frame.
const WIECHA_SHOPS := {1: [[-52.7, 7.0, "KISIEL SUSHI"]]}
## Złota 11 tenant words, fascia colours, blade emblems and short awnings.
const WIECHA_LEASES := {
	"loft": ["STRYCH", Color("#645071"), "cup", false],
	"blue": ["WEGE FUD", Color("#236786"), "jar", false],
	"tea": ["AUREOLA TEA", Color("#823f68"), "cup", false],
	"grill": ["BLISKI ZACHÓD", Color("#a0522c"), "kebab", true],
	"jars": ["SŁOICZEK", Color("#416b49"), "jar", true],
	"pierogi": ["PIEROŻKARNIA", Color("#9e304a"), "pierogi", true],
	"kebab": ["KEBAB 24H", Color("#464c93"), "kebab", false],
}
const WIECHA_EMBLEMS := {
	"cup": [Vector2(-0.84, 0.62), Vector2(0.42, 0.62), Vector2(0.42, 0.43), Vector2(0.9, 0.43),
		Vector2(0.9, -0.20), Vector2(0.29, -0.35), Vector2(0.13, -0.65), Vector2(-0.58, -0.65)],
	"jar": [Vector2(-0.6, 0.8), Vector2(0.6, 0.8), Vector2(0.6, 0.49), Vector2(0.76, 0.27),
		Vector2(0.76, -0.60), Vector2(0.54, -0.80), Vector2(-0.54, -0.80), Vector2(-0.76, -0.60),
		Vector2(-0.76, 0.27), Vector2(-0.6, 0.49)],
	"pierogi": [Vector2(-1.0, 0.31), Vector2(-0.75, 0.53), Vector2(-0.43, 0.48), Vector2(-0.14, 0.61),
		Vector2(0.16, 0.54), Vector2(0.48, 0.62), Vector2(0.79, 0.50), Vector2(1.0, 0.29),
		Vector2(0.71, -0.35), Vector2(0.28, -0.62), Vector2(-0.28, -0.62), Vector2(-0.72, -0.34)],
	"kebab": [Vector2(-0.68, 0.66), Vector2(-0.16, 0.72), Vector2(-0.16, 0.95), Vector2(0.16, 0.95),
		Vector2(0.16, 0.72), Vector2(0.68, 0.66), Vector2(0.78, 0.28), Vector2(0.61, 0.03),
		Vector2(0.67, -0.18), Vector2(0.4, -0.6), Vector2(0.15, -0.65), Vector2(0.15, -0.97),
		Vector2(-0.15, -0.97), Vector2(-0.15, -0.65), Vector2(-0.4, -0.6), Vector2(-0.67, -0.18),
		Vector2(-0.61, 0.03), Vector2(-0.78, 0.28)],
}
## The kebab hatch's place on its outline, s in the same frame (Złota 11's kebab bar, OSM).
const WIECHA_KEBAB_S := 21.4


const WIECHA_CLINKER := Color("#8f4a2e")
const WIECHA_COFFEE_CORNER := Vector2(-169.6, 75.5)  # s, t at Widok's passage entrance
const WIECHA_STONE := Color("#aaa79e")
# Złota 11 from south to north. The tea counter shares the blue shop's window, so
# the existing OSM order fits seven fronts including the house door and hatch.
const WIECHA_ROW := [
	[-36.5, -29.2, "loft", Color("#925346"), Color("#514846")],
	[-28.4, -20.1, "blue", Color("#a08c80"), Color("#227cbd")],
	[-19.3, -7.7, "grill", Color("#55473d"), Color("#2b2929")],
	[-6.9, 3.0, "jars", Color("#707853"), Color("#3d5244")],
	[3.8, 14.9, "pierogi", Color("#e6e2d9"), Color("#222429")],
	[15.7, 18.0, "house", Color("#886d5d"), Color("#594339")],
	[18.8, 35.7, "kebab", Color("#4b3731"), Color("#663532")],
]
const WIECHA_WIDOK_FRONTS := [
	[-165.4, -153.8, "coffee", "GWIEZDNY KUBEK", Color("#273833")],
	[-153.1, -139.25, "chicken", "KURA Z PIECA", Color("#a73034")],
	[-138.8, -127.8, "pizza", "PIZZA CHATKA", Color("#722e37")],
]


## The pavilions' own west faces replace the old ground-storey prism panels. Keep a simple
## dark glazed wall on the service sides and keep the existing collision outline.
func _wiecha_faces_west(out: Vector2, width: float) -> bool:
	return out.dot(WIECHA_FRONT) > 0.8 and width > 3.0


func _wiecha_ground(outline: PackedVector2Array, idx: int, g: float) -> void:
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var out := _out(outline, a, b)
		var width := kit_front_out(a, b, out)
		if idx == WIECHA_WIDOK and _wiecha_coffee_edge(width):
			_wiecha_coffee_corner(width, g)
			continue
		if not _wiecha_faces_west(out, width):
			if idx == WIECHA_WIDOK:
				_wiecha_pier(0.0, width, g, WIECHA_CLINKER)
			else:
				_kquad(0.0, width, g - 0.4, g + WIECHA_LOW, 0.0, WIECHA_SHOP, M_PAVILION)
			continue
		kit_night("retail")
		if idx == WIECHA_KEBAB_AT:
			_wiecha_zlota_front(width, g)
		elif idx == WIECHA_WIDOK:
			_wiecha_widok_front(width, g)
		else:
			_wiecha_small_front(width, idx, g)


## The west face reads southward. Convert OSM s to that face's local coordinates.
func _wiecha_span(s0: float, s1: float, width: float) -> Vector2:
	var start := (_o - FirstScene.FRAME_O).dot(FirstScene.FRAME_S)
	var scale := _a.dot(FirstScene.FRAME_S)
	return Vector2(maxf(0.0, (s1 - start) / scale), minf(width, (s0 - start) / scale))


func _wiecha_zlota_front(width: float, g: float) -> void:
	var stone := Color("#796c64")
	var u := 0.0
	var previous := stone
	for i in range(WIECHA_ROW.size() - 1, -1, -1):
		var row: Array = WIECHA_ROW[i]
		var span := _wiecha_span(row[0], row[1], width)
		if span.y - span.x < 0.75:
			continue
		var seam := (u + span.x) * 0.5
		_wiecha_pier(u, seam, g, previous)
		_wiecha_pier(seam, span.x, g, row[3])
		var kind: String = row[2]
		var lease: Array = WIECHA_LEASES.get(kind, [])
		var word := "11" if lease.is_empty() else str(lease[0])
		_wiecha_unit(span, g, kind, word, row[3], row[4])
		previous = row[3]
		if kind == "blue":
			var split := lerpf(span.x, span.y, 0.55)
			_wiecha_lease_signs(Vector2(span.x, split - 0.12), g, "tea")
			span.x = split + 0.12
		if not lease.is_empty():
			_wiecha_lease_signs(span, g, kind)
		u = span.y
	_wiecha_pier(u, width, g, previous)


## The two faces at Widok's southwest corner meet at the passage entrance.
func _wiecha_coffee_edge(width: float) -> bool:
	var corner := FirstScene.FRAME_O + FirstScene.FRAME_S * WIECHA_COFFEE_CORNER.x \
			+ FirstScene.FRAME_T * WIECHA_COFFEE_CORNER.y
	return width > 3.0 and minf(_o.distance_to(corner), _w(width, 0.0).distance_to(corner)) < 0.6


func _wiecha_coffee_span(width: float) -> Vector2:
	var length := minf(width, 5.7)
	return Vector2(0.0, length) if _b.dot(DTC_SOUTH) > 0.8 else Vector2(width - length, width)


func _wiecha_coffee_corner(width: float, g: float) -> void:
	var span := _wiecha_coffee_span(width)
	var front_door := _b.dot(DTC_SOUTH) > 0.8
	var window := Vector2(span.x + 0.24, span.y - (2.36 if front_door else 0.24))
	var top := g + WIECHA_LOW - 0.28
	var green := Color("#285b46")
	var amber := Color("#cfa578")
	_wiecha_pier(0.0, window.x, g, WIECHA_CLINKER)
	if front_door:
		var door := span.y - 1.13
		_wiecha_pier(window.y, door - 0.9, g, WIECHA_CLINKER)
		var grade := _centre_grade(door - 0.9, door + 0.9, -0.24)
		_dtc_shop_door(door, grade, top, amber, {"portal": "#285b46"}, PackedVector2Array())
		_kquad(door - 0.9, door + 0.9, top, g + WIECHA_LOW, 0.0, WIECHA_CLINKER)
		_wiecha_pier(door + 0.9, width, g, WIECHA_CLINKER)
	else:
		_wiecha_pier(window.y, width, g, WIECHA_CLINKER)
	kit_night("retail")
	var sill := _dtc_display(window.x, window.y, top, amber, 1, 0, true, 0.53, green, WIECHA_CLINKER)
	_kquad(window.x, window.y, top, g + WIECHA_LOW, 0.0, WIECHA_CLINKER)
	var mid := (window.x + window.y) * 0.5
	_kquad(window.x + 0.13, window.y - 0.13, sill, sill + 0.48, 0.028, Color("#573b2e"))
	_kquad(window.x + 0.09, window.y - 0.09, sill + 0.48, sill + 0.60, 0.035, Color("#aa7754"))
	for offset: float in [-0.52, -0.25, 0.36]:
		var u := mid + offset
		_kquad(u - 0.085, u + 0.085, sill + 0.60, sill + 0.80, 0.038, Color("#f3debc"))
		_kquad(u + 0.085, u + 0.14, sill + 0.65, sill + 0.76, 0.038, Color("#cba783"))
	var shade := sill + (top - sill) * 0.57
	_kquad(mid - 0.025, mid + 0.025, shade + 0.16, top - 0.09, 0.042, WIECHA_FRAME)
	_dtc_rear_fan(PackedVector2Array([Vector2(mid - 0.32, shade), Vector2(mid + 0.32, shade),
			Vector2(mid + 0.13, shade + 0.18), Vector2(mid - 0.13, shade + 0.18)]),
			Vector2(mid, shade + 0.07), 0.05, 0.0, Color("#92704b"))
	_kquad(mid - 0.30, mid + 0.30, shade - 0.05, shade, 0.05, Color("#f4cf89"), M_LAMP)
	_wiecha_board(Vector2(span.x + 0.16, span.y - 0.16), g, "GWIEZDNY KUBEK", green)


func _wiecha_widok_front(width: float, g: float) -> void:
	var u := 0.0
	for i in range(WIECHA_WIDOK_FRONTS.size() - 1, -1, -1):
		var row: Array = WIECHA_WIDOK_FRONTS[i]
		var span := _wiecha_span(row[0], row[1], width)
		if span.y - span.x < 1.25:
			continue
		_wiecha_pier(u, span.x, g, WIECHA_CLINKER)
		_wiecha_unit(span, g, row[2], row[3], WIECHA_CLINKER if i != 2 else row[4], row[4])
		u = span.y
	_wiecha_pier(u, width, g, WIECHA_CLINKER)
	if width > 18.0:
		for fraction: float in [0.26, 0.72]:
			var mid := width * fraction
			var half := minf(1.45, width * 0.10)
			_kquad(mid - half, mid + half, g + WIECHA_STRIP.x - 0.12, g + WIECHA_STRIP.y + 0.12,
					0.15, WIECHA_CLINKER)


func _wiecha_small_front(width: float, idx: int, g: float) -> void:
	var shops: Array = WIECHA_SHOPS.get(idx, [])
	var count := maxi(1, roundi(width / 6.0))
	var bay := width / count
	var u := 0.0
	for k in count:
		var span := Vector2(k * bay + 0.27, (k + 1) * bay - 0.27)
		var mid := (span.x + span.y) * 0.5
		var s := (_w(mid, 0.0) - FirstScene.FRAME_O).dot(FirstScene.FRAME_S)
		var name := ""
		var frame: Color = WIECHA_FRAMES[(idx + k) % WIECHA_FRAMES.size()]
		for sh: Array in shops:
			var centre := _wiecha_span(float(sh[0]), float(sh[0]), width).x
			if absf(s - float(sh[0])) <= float(sh[1]) and absf(mid - centre) <= bay * 0.5:
				name = str(sh[2])
		if name.is_empty() and k == count / 2 and shops.is_empty():
			name = WIECHA_WORDS[idx]
		_wiecha_pier(u, span.x, g, WIECHA_SHOP)
		_wiecha_unit(span, g, "small", name, WIECHA_SHOP, frame)
		u = span.y
	_wiecha_pier(u, width, g, WIECHA_SHOP)


func _wiecha_pier(u0: float, u1: float, g: float, colour: Color) -> void:
	var grade := _centre_grade(u0, u1, 0.0)
	_kquad(u0, u1, minf(grade.x, grade.y) - 0.35, g + WIECHA_LOW, 0.0, colour)
	if colour == WIECHA_CLINKER:
		# The joint quads lie between the brick face and the legacy display glass at 0.05 m.
		kit_face(-0.008)
		kit_bands(u0, u1, g, g + WIECHA_LOW, 0.25, WIECHA_CLINKER.darkened(0.08), true)
		kit_face(0.0)


## A shop uses the same door, sill and display kit as the department stores across the passage.
## Small coloured piers and deep reveals divide separate businesses and the house entrance.
func _wiecha_unit(span: Vector2, g: float, kind: String, word: String, stone: Color, frame: Color) -> void:
	var width := span.y - span.x
	var mid := (span.x + span.y) * 0.5
	var recess := 0.38 if kind == "grill" else 0.0
	var wall_origin := _o
	if recess > 0.0:
		var grade := _centre_grade(span.x, span.y, -recess)
		_wall(_w(span.x, 0.0), _w(span.x, -recess), grade.x - 0.30, g + WIECHA_LOW, _a, stone)
		_wall(_w(span.y, -recess), _w(span.y, 0.0), grade.y - 0.30, g + WIECHA_LOW, -_a, stone)
		_o -= _b * recess
	var grade := _centre_grade(span.x, span.y, 0.0)
	var foot := minf(grade.x, grade.y) - 0.35
	var top := g + WIECHA_LOW - 0.52
	var interior := Color("#d0a981")
	if kind == "blue":
		interior = Color("#add5c2")
	elif kind == "jars":
		interior = Color("#dbc49e")
	elif kind == "loft":
		interior = Color("#a5aeb2")
	if kind == "house":
		var sill := _street_pavement(mid)
		_kquad(span.x, span.y, foot, g + WIECHA_LOW, 0.0, stone)
		_kbox(mid - 0.66, mid + 0.66, 0.017, 0.18, sill, sill + 2.55, frame)
		_kquad(mid - 0.5, mid + 0.5, sill + 0.14, sill + 2.37, 0.21, frame.darkened(0.18))
		_centre_pulls(mid, sill, 0.20, Color("#ba9a78"), false)
		_centre_front_word(word, span, Vector2(sill + 2.54, sill + 2.99), 0.08, Color("#f2e4d4"), 0.37, M_STONE)
		return
	if kind in ["pizza", "kebab"]:
		_wiecha_hatch(span, mid, top, g, kind, frame, grade)
	else:
		var door := width > 2.65
		var at := lerpf(span.x, span.y, 0.34 if kind in ["coffee", "loft"] else 0.5)
		var panes: Array = [Vector2(span.x, at - 0.9), Vector2(at + 0.9, span.y)] if door else [span]
		var clinker := kind in ["coffee", "chicken"]
		for panel: Vector2 in panes:
			var count := maxi(1, roundi((panel.y - panel.x) / (2.8 if kind == "loft" else 3.6)))
			if clinker:
				for k in count:
					var a := lerpf(panel.x, panel.y, float(k) / count)
					var b := lerpf(panel.x, panel.y, float(k + 1) / count)
					_kquad(a, a + 0.20, foot, top, 0.0, stone)
					_kquad(b - 0.20, b, foot, top, 0.0, stone)
					_wiecha_display(Vector2(a + 0.20, b - 0.20), top, interior, frame, 1)
			else:
				var plinth := stone if kind in ["blue", "loft", "pierogi"] else frame
				_wiecha_display(panel, top, interior, frame, count, plinth)
		if door:
			var door_grade := _centre_grade(at - 0.9, at + 0.9, -0.24)
			_dtc_shop_door(at, door_grade, top, interior, {"portal": "#" + frame.to_html(false)}, PackedVector2Array())
		_kquad(span.x, span.y, top, g + WIECHA_LOW, 0.035, frame)
	_o = wall_origin
	if kind == "grill":
		var a := _w(span.x + 0.3, 1.05)
		var b := _w(span.y - 0.3, 1.05)
		_pow_festoon(Vector3(a.x, g + 3.68, a.y), Vector3(b.x, g + 3.68, b.y), 0.32, 10)
	elif kind in ["loft", "blue", "jars", "pierogi"] or word == "KISIEL SUSHI":
		_wiecha_festoon(span, g)
	if not word.is_empty() and not WIECHA_LEASES.has(kind):
		if kind in ["coffee", "chicken", "pizza"]:
			_wiecha_board(span, g, word, frame)
		else:
			_centre_front_word(word, span, Vector2(g + WIECHA_LOW, g + WIECHA_LOW + WIECHA_FASCIA),
					0.0, Color("#f4f1e7"), 0.40)
	if kind == "loft":
		_wiecha_loft(span, g)
	if kind == "blue":
		for i in 7:
			var at := lerpf(span.x, span.y, (i + 0.5) / 7.0)
			_kquad(at - width / 15.0, at + width / 15.0, g + 4.71, g + 6.24, 0.14, frame.darkened(0.12))
			kit_face(0.17)
			kit_letters(word.replace(" ", "")[i], at, g + 5.07, 0.84, Color("#f4eee4"))
	if kind == "coffee":
		_wiecha_round_sign(span.y - 1.0, g + 3.18, 0.49, Color("#327653"), Color("#f4efe0"))
	if kind == "pizza":
		var at := span.x + 0.76
		_kbox(at - 0.06, at + 0.06, -0.03, 1.00, g + 3.70, g + 3.82, WIECHA_FRAME)
		_kbox(at - 0.06, at + 0.06, 0.89, 1.00, g + 2.25, g + 4.93, WIECHA_FRAME)
		for k in 3:
			_wiecha_round_sign(at, g + 2.62 + k * 0.94, 0.39, frame.lightened(k * 0.10), Color("#f9d9a3"))


## The deep black frame sits above the shop's half-metre sill.
func _wiecha_display(span: Vector2, top: float, tint: Color, frame: Color, count: int,
		plinth := Color.TRANSPARENT) -> void:
	var sill := _dtc_display(span.x, span.y, top, tint, count, roundi(span.x), true, 0.50, frame, plinth)
	_dtc_display_sill(span.x, span.y, sill)
	if span.y - span.x > 1.8:
		_dtc_display_goods((span.x + span.y) * 0.5, sill, frame, tint)


## Walk-up counters in the dark red end shop and the 24-hour kebab.
func _wiecha_hatch(span: Vector2, mid: float, top: float, g: float, kind: String, frame: Color, grade: Vector2) -> void:
	var at := mid
	if kind == "kebab":
		var hatch := _wiecha_span(WIECHA_KEBAB_S, WIECHA_KEBAB_S, span.y)
		at = clampf(hatch.x, span.x + 1.35, span.y - 1.35)
	var width := minf(2.6, (span.y - span.x) * 0.75)
	var foot := minf(grade.x, grade.y) - 0.35
	var sill := maxf(grade.x, grade.y) + 1.0
	_kquad(span.x, at - width * 0.5, foot, g + WIECHA_LOW, 0.0, frame)
	_kquad(at + width * 0.5, span.y, foot, g + WIECHA_LOW, 0.0, frame)
	_kquad(at - width * 0.5, at + width * 0.5, foot, sill, 0.0, frame)
	_kquad(at - width * 0.5, at + width * 0.5, top, g + WIECHA_LOW, 0.0, frame)
	kit_face(-0.14)
	kit_curtain_grid(at - width * 0.5, at + width * 0.5, [sill, top], 2, WIECHA_HATCH,
			WIECHA_FRAME, [], DTC_WARM_GLASS, 0.10, 0.1, true)
	_kbox(at - width * 0.5 - 0.07, at + width * 0.5 + 0.07, -0.16, 0.35, sill - 0.12, sill, Color("#9d9385"))
	kit_face(0.0)
	if kind == "kebab":
		var canopy_grade := _centre_grade(at - width * 0.5, at + width * 0.5, 1.1)
		kit_shop_awning(at, maxf(canopy_grade.x, canopy_grade.y) + 3.15, width * 0.5, Color("#b0281f"))
		_wiecha_festoon(Vector2(at - width * 0.5 - 0.2, at + width * 0.5 + 0.2), g)
	# The north half of the kebab lease is a long solid wall beside the hatch.
	var blank := Vector2(span.x, at - width * 0.5)
	if kind == "kebab" and blank.y - blank.x > 5.0:
		var u := (blank.x + blank.y) * 0.5
		var window_sill := _street_pavement(u) + 0.58
		kit_face(0.06)
		kit_display_window(u, window_sill, top, 1.62, WIECHA_FRAME, WIECHA_HATCH, true, true)
		kit_face(0.10)
		kit_display_shelves(u, window_sill, 1.62, Color("#574239"), Color("#ca9e69"))
		kit_face(0.0)


## The strings hang just ahead of the awning lip and share the pavilion's bright surface.
func _wiecha_festoon(span: Vector2, g: float) -> void:
	var a := _w(span.x + 0.25, 1.23)
	var b := _w(span.y - 0.25, 1.23)
	_pow_festoon(Vector3(a.x, g + 3.68, a.y), Vector3(b.x, g + 3.68, b.y), 0.30, 5)


## A tall iron rail only at the loft. The other upper windows keep their low continuous line.
func _wiecha_loft(span: Vector2, g: float) -> void:
	kit_face(0.16)
	kit_curtain_grid(span.x, span.y, [g + 4.37, g + 5.33, g + 6.83], 3, Color("#61747d"),
			WIECHA_FRAME, [Vector2i(1, 1)], M_PAVILION + 0.875)
	_kbox(span.x, span.y, 0.08, 0.27, g + 4.26, g + 4.40, Color("#81746b"))
	_kquad(span.x, span.y, g + 5.22, g + 5.31, 0.30, WIECHA_FRAME)
	for k in 10:
		var u := lerpf(span.x + 0.07, span.y - 0.07, k / 9.0)
		_kquad(u - 0.032, u + 0.032, g + 4.40, g + 5.23, 0.30, WIECHA_FRAME)


func _wiecha_round_sign(u: float, y: float, radius: float, colour: Color, ink: Color) -> void:
	var ring := PackedVector2Array()
	for k in 10:
		ring.append(Vector2(u, y) + Vector2.from_angle(TAU * k / 10.0) * radius)
	_dtc_rear_fan(ring, Vector2(u, y), 1.04, 0.025, colour)
	_kquad(u - radius * 0.38, u + radius * 0.35, y - radius * 0.24, y + radius * 0.26, 1.08, ink)
	_kquad(u + radius * 0.42, u + radius * 0.63, y - radius * 0.07, y + radius * 0.17, 1.08, ink)


## The older display rhythm remains on the pavilions' service and square-facing sides.
func _wiecha_life(outline: PackedVector2Array, idx: int, g: float) -> void:
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var out := _out(outline, a, b)
		var width := kit_front_out(a, b, out)
		if width < 3.0 or _wiecha_faces_west(out, width):
			continue
		var coffee := _wiecha_coffee_span(width) if idx == WIECHA_WIDOK and _wiecha_coffee_edge(width) else Vector2.ZERO
		var count := maxi(1, roundi(width / WIECHA_BAY))
		var bay := width / count
		for k in count:
			var rhythm := (idx * 7 + i * 5 + k * 3 + (idx ^ k) * 11) % 10
			if rhythm >= 7:
				continue
			var mid := bay * (k + 0.5)
			var half := bay * 0.5 - 0.14
			if mid - half < coffee.y and mid + half > coffee.x:
				continue
			var ink: Color = WIECHA_DISPLAYS[(idx + i + k) % WIECHA_DISPLAYS.size()]
			_kquad(mid - half, mid + half, g + 0.55, g + 2.60, 0.05, ink.darkened(0.40), M_LAMP)
			_kquad(mid - half, mid + half, g + 1.25, g + 1.40, 0.08, WIECHA_FRAME)
		if width >= 6.0:
			var word: String = WIECHA_FOOD[i % WIECHA_FOOD.size()] if idx == WIECHA_WIDOK \
					else WIECHA_WORDS[(idx * 3 + i) % WIECHA_WORDS.size()]
			_dtc_words([word], _w(width * 0.5, 0.035), _b, g + WIECHA_LOW,
					g + WIECHA_LOW + WIECHA_FASCIA, minf(6.0, width), 0.38, Color("#eee9dd"))
	_mode = M_STONE


## A lit fascia on the overhang, with a 0.70 m face and its letters 0.11 m out.
func _wiecha_board(span: Vector2, g: float, word: String, colour: Color) -> void:
	var y := g + WIECHA_LOW - 0.27
	_kbox(span.x, span.y, -0.015, WIECHA_BOARD_FACE, y, y + 0.70, colour)
	_centre_front_word(word, span, Vector2(y, y + 0.70), WIECHA_BOARD_FACE,
			Color("#ffe8c8"), 0.49, M_LAMP, true)


## A double-sided emblem faces walkers in both directions. The awning's outer lip
## is 2.5 m above the pavement, with its rear edge seated in the shop front.
func _wiecha_lease_signs(span: Vector2, g: float, kind: String) -> void:
	var lease: Array = WIECHA_LEASES[kind]
	var colour: Color = lease[1]
	_wiecha_board(span, g, str(lease[0]), colour)
	var u := span.x + minf(0.55, (span.y - span.x) * 0.24)
	if kind == "kebab":
		var hatch := _wiecha_span(WIECHA_KEBAB_S, WIECHA_KEBAB_S, span.y)
		var at := clampf(hatch.x, span.x + 1.35, span.y - 1.35)
		u = at - 1.65 if at > span.x + 1.70 else at + 1.65
	var wall := -0.38 if kind == "grill" else 0.0
	var grade := _centre_grade(u, u, 0.50)
	var y := maxf(grade.x, grade.y) + 2.67
	_kbox(u - 0.028, u + 0.028, wall - 0.08, 0.59, y + 0.75, y + 0.86, WIECHA_FRAME)
	_kbox(u - 0.045, u + 0.045, 0.16, 0.96, y, y + 0.80, colour)
	if kind == "kebab":
		var origin := _o
		var along := _a
		var out := _b
		_o = _w(u, 0.56)
		for side: float in [-1.0, 1.0]:
			_b = along * side
			_a = Vector2(_b.y, -_b.x)
			kit_face(0.02)
			kit_letters("KEBAB", 0.0, y + 0.43, 0.17, Color("#ffe8c8"), M_LAMP)
			kit_letters("24H", 0.0, y + 0.18, 0.18, Color("#ffe8c8"), M_LAMP)
		_o = origin
		_a = along
		_b = out
		kit_face(0.0)
		return
	var emblem := PackedVector2Array(WIECHA_EMBLEMS[lease[2]])
	var triangles := Geometry2D.triangulate_polygon(emblem)
	var keep := _mode
	_mode = M_LAMP
	for side: float in [-1.0, 1.0]:
		var normal := Vector3(_a.x, 0.0, _a.y) * side
		var points := PackedVector3Array()
		for point: Vector2 in emblem:
			var p := _w(u + side * 0.08, 0.56 + point.x * 0.27)
			points.append(Vector3(p.x, y + 0.40 + point.y * 0.27, p.y))
		for i in range(0, triangles.size(), 3):
			_tri(points[triangles[i]], points[triangles[i + 1]], points[triangles[i + 2]], normal,
					Color("#ffe8c8"), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	_mode = keep
	if bool(lease[3]):
		var mid := (span.x + span.y) * 0.5
		var grade_at_awning := _centre_grade(mid - 1.4, mid + 1.4, wall + 0.85)
		kit_face(wall)
		kit_shop_awning(mid, maxf(grade_at_awning.x, grade_at_awning.y) + 3.15,
				minf(1.4, (span.y - span.x) * 0.32), colour)


## A rectangle on the ground plan: centre `c`, its long axis `d`, half sizes hu along and hv across.
func _rect_dir(c: Vector2, d: Vector2, hu: float, hv: float) -> PackedVector2Array:
	var e := Vector2(-d.y, d.x)
	return PackedVector2Array([c - d * hu - e * hv, c + d * hu - e * hv, c + d * hu + e * hv, c - d * hu + e * hv])


# --- Plac Centralny (F's photos, 2026-11-05; the tribune and the field's place, 2026-11-08) ---------

const PCZ_GRASS := Color("#6f9e42")
const PCZ_SLAB := Color("#c4beb3")
const PCZ_PALE := Color("#d3cbbf")
const PCZ_RED := Color("#c9242b")
const PCZ_GREEN := Color("#58a85a")

const PCZ_HEART := Rect2(-3.0, 10.4, 10.0, 25.6)

## The tribune (OSM's walls, u -14.5..10.5, v -0.4..10; the west stair's landing to v -4.5): the
## granite, its lighter coping and the bronze plaque.
const TRY_GRANITE := Color("#bab6ad")
const TRY_COPING := Color("#d4d0c6")
const TRY_SOIL := Color("#5f7d3c")
const TRY_LEAF := Color("#7fa04a")
const TRY_TRUNK := Color("#5a4a3a")
const TRY_PLAQUE := Color("#3a3833")


func _build_plac_centralny(_site: Dictionary) -> void:
	_pcz_frame()
	var g := _g
	_mode = M_STONE
	# The striped field: pale granite slabs in rows across the axis, a strip of grass between each
	# two (the render's stripes), the pale heart on it. It is part of the ground, not a podium (F,
	# 2026-11-10): every corner is draped on map.terrain_height, a few centimetres over it, so the
	# slope of the square runs through it and no wall shows at its edge. Only the trybuna is raised.
	var f := PCZ_FIELD
	var rows := 24
	var dv := f.size.y / rows
	_pcz_drape(f.position.x, f.end.x, f.position.y, f.end.y, 0.14, PCZ_GRASS.darkened(0.15), 4, rows)
	for k in rows:
		var v0 := f.position.y + k * dv + 0.22
		_pcz_drape(f.position.x + 0.15, f.end.x - 0.15, v0, v0 + dv - 0.44, 0.17,
				PCZ_SLAB.lightened(0.04 * float(k % 3)), 4, 1)
	var h := PCZ_HEART
	_pcz_drape(h.position.x, h.end.x, h.position.y, h.end.y, 0.20, PCZ_PALE, 2, 8)
	# WARSZAWA: red letters on two slim steel posts, facing east, at the heart's east end.
	var sv := h.end.y - 2.0
	for su: float in [-3.8, 3.8]:
		var pp := _w(h.get_center().x + su, sv - 0.4)
		var pg: float = map.terrain_height(pp.x, pp.y)
		_prism(_circle(pp, 0.08, 5), pg, pg + 1.3, Color("#8b8f93"), Color("#8b8f93"), M_STONE, M_STONE)
	var mid := _w(h.get_center().x, sv)
	var mg: float = map.terrain_height(mid.x, mid.y)
	signs.append(["WARSZAWA", Vector3(mid.x, mg + 1.0, mid.y), Vector3(_b.x, 0.0, _b.y), 1.3, PCZ_RED])
	# Green deckchairs scattered on the heart, facing the tribune.
	for i in 12:
		var u := h.get_center().x + (fposmod(sin(i * 12.9898) * 43758.5453, 1.0) - 0.5) * 8.0
		var v := h.position.y + 3.0 + fposmod(sin(i * 78.233) * 43758.5453, 1.0) * 16.0
		var cp := _w(u, v)
		var cg: float = map.terrain_height(cp.x, cp.y)
		_lbox(u, v, 0.28, 0.25, cg + 0.09, cg + 0.36, PCZ_GREEN, M_STONE, PCZ_GREEN.lightened(0.12))
		_lbox(u, v + 0.22, 0.28, 0.05, cg + 0.36, cg + 0.8, PCZ_GREEN.darkened(0.1), M_STONE, PCZ_GREEN)


## A flat patch of the square laid ON the ground: the local rectangle u0..u1 x v0..v1 cut into
## `cols` x `rows` quads whose corners sit `dy` over map.terrain_height, top face only (no walls).
func _pcz_drape(u0: float, u1: float, v0: float, v1: float, dy: float, col: Color, cols: int, rows: int) -> void:
	var pts: Array[Vector3] = []
	for j in rows + 1:
		for i in cols + 1:
			var w := _w(lerpf(u0, u1, float(i) / cols), lerpf(v0, v1, float(j) / rows))
			pts.append(Vector3(w.x, map.terrain_height(w.x, w.y) + dy, w.y))
	for j in rows:
		for i in cols:
			var k := j * (cols + 1) + i
			_quad(pts[k], pts[k + 1], pts[k + cols + 2], pts[k + cols + 1], Vector3.UP, col,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Trybuna honorowa (F's photos, 2026-11-08: the south face, the planters being planted, the
## aerial render): the rebuilt remnant of the 1955 parade tribune, its old granite cladding on a new
## frame, made a garden with a view. A battered granite block 25 m along the axis's cross (u) by
## 10.4 m, its east face to Marszałkowska 4.5 m high; from the west a broad stair between two
## planters climbs to a landing at 2.4 m between two corner piers (the plaque on the south one),
## three deep sitting steps rise from it to a walk at 4.1 m, and behind the east parapet a long
## planter holds the young trees. The side cheeks step up with the seats: the zig-zag of the photo.
func _build_trybuna(site: Dictionary) -> void:
	_pcz_frame()
	_g = _ground_under((site["zone"] as Array)[0])
	var g := _g
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	# The core, its walls leaning in a little (the photo's batter), to the landing's height.
	_frustum(_rect(-2.0, 4.8, 12.65, 5.35), g - 0.3, _rect(-2.0, 4.8, 12.5, 5.2), g + 2.4, TRY_GRANITE.darkened(0.06), TRY_COPING)
	# Three sitting steps across the block (v 1.2..4.6), the walk (v 4.6..6.4) and the east planter
	# with its coping rim (v 6.4..10).
	var tops: Array[float] = [2.8, 3.25, 3.7]
	for k in 3:
		var v0 := 1.2 + k * 1.133
		_lbox(-2.0, v0 + 0.567, 11.7, 0.567, g + 2.3, g + tops[k], TRY_GRANITE.darkened(0.12), M_STONE,
				TRY_COPING if k % 2 == 0 else TRY_GRANITE.lightened(0.05))
	_lbox(-2.0, 5.5, 11.7, 0.9, g + 2.3, g + 4.1, TRY_GRANITE, M_STONE, TRY_COPING.darkened(0.04))
	_lbox(-2.0, 8.2, 12.5, 1.8, g + 2.3, g + 4.3, TRY_GRANITE.darkened(0.04), M_STONE, TRY_SOIL)
	for rim: Array in [[-2.0, 6.6, 12.5, 0.2], [-2.0, 9.8, 12.5, 0.2], [-14.3, 8.2, 0.2, 1.8], [10.3, 8.2, 0.2, 1.8]]:
		_lbox(rim[0], rim[1], rim[2], rim[3], g + 4.3, g + 4.55, TRY_COPING, M_STONE, TRY_COPING.lightened(0.05))
	# The side cheeks, 0.8 m thick, a step above the seats: the stepped profile on the south and
	# north faces; the corner piers at the landing (3.3 m).
	for side: float in [-1.0, 1.0]:
		var cu := -2.0 + side * 12.1
		_lbox(cu, 0.4, 0.4, 0.8, g + 2.3, g + 3.3, TRY_GRANITE, M_STONE, TRY_COPING)
		for k in 3:
			_lbox(cu, 1.2 + k * 1.133 + 0.567, 0.4, 0.567, g + 2.3, g + tops[k] + 0.35, TRY_GRANITE, M_STONE, TRY_COPING)
		_lbox(cu, 5.5, 0.4, 0.9, g + 2.3, g + 4.45, TRY_GRANITE, M_STONE, TRY_COPING)
	# The plaque on the south pier's south face: a dark bronze panel, the old photo pale on it.
	_lbox(-14.55, 0.4, 0.04, 0.6, g + 1.5, g + 2.7, TRY_PLAQUE, M_STONE, TRY_PLAQUE)
	_lbox(-14.6, 0.4, 0.02, 0.5, g + 2.25, g + 2.6, Color("#9d9a92"), M_STONE, Color("#9d9a92"))
	# The west stair (v -4.5..-0.4) from the square to the landing, and the two low planters that
	# frame it (OSM's west wall, u -5.3..8.4).
	var n := 15
	var run := 4.1 / n
	for k in n:
		_lbox(1.5, -4.5 + (k + 0.5) * run, 3.0, run * 0.5, g - 0.2, g + 2.4 * (k + 1) / n, TRY_COPING.darkened(0.08),
				M_STONE, TRY_COPING)
	for pl: Array in [[-3.4, 1.9], [6.45, 1.95]]:
		_lbox(pl[0], -2.45, pl[1], 2.05, g - 0.2, g + 1.2, TRY_GRANITE, M_STONE, TRY_COPING)
		_lbox(pl[0], -2.45, pl[1] - 0.25, 1.8, g + 1.2, g + 1.25, TRY_SOIL, M_STONE, TRY_SOIL)
		for j in 3:
			var su: float = pl[0] + (j - 1) * (pl[1] - 0.8) * 0.75
			_frustum(_circle(_w(su, -2.45 + 0.6 * (j - 1)), 0.7, 6), g + 1.2, _circle(_w(su, -2.45 + 0.6 * (j - 1)), 0.3, 6), g + 1.85,
					TRY_LEAF.darkened(0.2), TRY_LEAF.darkened(0.1))
	# The young trees: five in the east planter, one in each stair planter.
	var spots := [[-11.0, 8.2, 4.3], [-6.6, 8.0, 4.3], [-2.0, 8.3, 4.3], [2.6, 8.0, 4.3], [7.0, 8.2, 4.3],
			[-3.4, -3.3, 1.25], [6.45, -1.6, 1.25]]
	for sp: Array in spots:
		var p := _w(sp[0], sp[1])
		var y: float = g + float(sp[2])
		var j := 0.85 + 0.3 * fposmod(sin(p.x * 12.9898 + p.y * 78.233) * 43758.5453, 1.0)
		_prism(_square(p, 0.1), y, y + 2.6 * j, TRY_TRUNK, none, M_STONE)
		_mode = M_STONE
		_frustum(_circle(p, 0.5, 6), y + 2.0 * j, _circle(p, 1.7 * j, 6), y + 3.6 * j, TRY_LEAF.darkened(0.12))
		_frustum(_circle(p, 1.7 * j, 6), y + 3.6 * j, _circle(p, 0.6, 6), y + 5.4 * j, TRY_LEAF, TRY_LEAF.lightened(0.08))
	_collide(_rect(-2.0, 4.8, 12.6, 5.3))
	_collide(_rect(1.5, -2.45, 6.9, 2.05))


## The square's historic candelabras (F's photo of the Palace's forecourt, 2026-11-15): a square
## granite pedestal with its cornice and a dark bronze plaque, a round granite column with a base
## and a flared capital, and on it a black iron head of four curved arms round a centre stem, five
## frosted white globes lit at night. About 7.3 m tall.
func _build_plac_centralny_lamps(_site: Dictionary) -> void:
	_mode = M_STONE
	var granite := Color("#b3afa6")
	var granite_l := Color("#c4c0b7")
	var iron := Color("#25272a")
	var globe := Color("#f2efe6")
	for l: Array in PCZ_LAMPS:
		var p := _pcz_world(l[0], l[1])
		_g = map.terrain_height(p.x, p.y)
		var g := _g
		_o = p
		_a = PCZ_N
		_b = PCZ_E
		_lbox(0.0, 0.0, 0.62, 0.62, g - 0.3, g + 1.2, granite, M_STONE, granite_l)
		_lbox(0.0, 0.0, 0.72, 0.72, g + 1.2, g + 1.36, granite_l, M_STONE, granite_l)
		for fv: float in [-1.0, 1.0]:
			_lbox(0.0, fv * 0.64, 0.26, 0.02, g + 0.35, g + 0.95, Color("#2f2b25"), M_STONE)
		_frustum(_circle(p, 0.38, 8), g + 1.36, _circle(p, 0.29, 8), g + 1.75, granite)
		_prism(_circle(p, 0.26, 8), g + 1.75, g + 4.6, granite, granite, M_STONE, M_STONE)
		_frustum(_circle(p, 0.27, 8), g + 4.6, _circle(p, 0.42, 8), g + 4.95, granite_l)
		_lbox(0.0, 0.0, 0.44, 0.44, g + 4.95, g + 5.1, granite_l, M_STONE, granite_l)
		_prism(_circle(p, 0.08, 5), g + 5.1, g + 6.55, iron, iron, M_STONE, M_STONE)
		var heads: Array[Vector3] = [Vector3(p.x, g + 6.55, p.y)]
		for k in 4:
			var d := _a.rotated(TAU * (k + 0.5) / 4.0) * 0.62
			var tip := Vector3(p.x + d.x, g + 6.05, p.y + d.y)
			_beam(Vector3(p.x, g + 5.45, p.y), tip, 0.07, iron)
			heads.append(tip)
		_mode = M_LAMP
		for h: Vector3 in heads:
			var c := Vector2(h.x, h.z)
			_frustum(_circle(c, 0.09, 6), h.y, _circle(c, 0.2, 6), h.y + 0.3, globe)
			_frustum(_circle(c, 0.2, 6), h.y + 0.3, _circle(c, 0.07, 6), h.y + 0.68, globe, globe)
		_mode = M_STONE
		_a = Vector2(1.0, 0.0)
		_b = Vector2(0.0, 1.0)
		_collide(_rect(0.0, 0.0, 0.62, 0.62))


# docs/landmarks/photo-reports/poczta.md and pasta.md; specs docs/landmarks/specs/poczta.md, pasta.md)


# --- Competition office (docs/landmarks/specs/uokik.md) ---------------------------------------

const UOKIK_WALL := Color("#b7aa97")
const UOKIK_ATTIC := Color("#d5d0c0")
const UOKIK_ROOF := Color("#5b626c")
const UOKIK_CORNICE := 21.4
const UOKIK_DECK := 24.6


func _find_uokik(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	# The small service entrance is a separate OSM footprint in the rear drive.
	var entry := _pts([-754.0, -67.3, -751.9, -61.9, -755.4, -60.6, -756.1, -62.3,
			-754.2, -63.0, -755.6, -66.6, -754.8, -67.0])
	_add_site("uokik", [outline, entry])


## One long slab over both mapped base parts, with the service wing behind its south end.
func _build_uokik(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var origin := Vector2(-756.1, -121.9)
	kit_front(origin, origin + Vector2(0.341, 0.940))
	var slab := _lpoly([
		[1.4, -1.35], [136.15, -1.45], [137.84, 0.33], [138.05, 13.79],
		[136.74, 15.15], [0.92, 15.39], [-0.43, 13.78], [-0.09, -0.35],
	])
	var attic := _ring_out(slab, -0.72)
	var rear := _lpoly([
		[85.45, 15.2], [135.37, 15.1], [135.42, 22.85],
		[108.72, 24.02], [108.70, 26.14], [85.56, 25.40],
	])
	var foot := _g - 0.8
	_prism(slab, foot, _g + 4.0, UOKIK_WALL.darkened(0.16), Color.TRANSPARENT)
	_prism(slab, _g + 4.0, _g + UOKIK_CORNICE, UOKIK_WALL, UOKIK_ROOF)
	_prism(attic, _g + UOKIK_CORNICE, _g + UOKIK_DECK, UOKIK_ATTIC, UOKIK_ROOF)
	_ring_slab(_ring_out(attic, -0.43), _g + UOKIK_DECK, _g + UOKIK_DECK + 0.34,
			0.43, UOKIK_ATTIC)
	_prism(rear, foot, _g + 8.9, UOKIK_WALL.darkened(0.23), UOKIK_ROOF.darkened(0.11))
	_collide(slab)
	_collide(rear)
	var entry := _lrect(Rect2(52.1, 15.22, 5.75, 5.05))
	_prism(entry, foot, _g + 4.0, UOKIK_WALL.darkened(0.27), UOKIK_ROOF)
	_collide(entry)

	for u: float in [88.6, 94.5]:
		var vent := _circle(_w(u, 22.2), 1.65, 12)
		_prism(vent, _g + 8.9, _g + 10.24, UOKIK_ROOF.lightened(0.26), UOKIK_ROOF)
	_lbox(80.1, 7.9, 40.1, 0.44, _g + UOKIK_DECK, _g + UOKIK_DECK + 0.45,
			UOKIK_ROOF.lightened(0.21), M_STONE)
	for housing: Rect2 in [
		Rect2(15.8, 10.55, 6.9, 2.1), Rect2(21.4, 6.75, 6.3, 1.35),
		Rect2(31.2, 10.5, 2.4, 1.55), Rect2(61.4, 10.45, 5.7, 1.0),
		Rect2(101.7, 10.85, 4.4, 1.3), Rect2(125.6, 11.0, 1.0, 1.25),
	]:
		var rise := 2.1 if housing.position.x < 29.0 else 0.85
		_lbox(housing.position.x, housing.position.y, housing.size.x, housing.size.y,
				_g + UOKIK_DECK, _g + UOKIK_DECK + rise,
				UOKIK_ROOF.lightened(0.26), M_STONE, UOKIK_ROOF.darkened(0.06))
	_uokik_elevations(slab, attic, rear)


const UOKIK_ACCENT := Color("#855e52")
const UOKIK_FRAME := Color("#4b5357")
const UOKIK_GLASS := Color("#6b7883")
const UOKIK_GROUPS := [6, 7, 7, 7, 7, 7, 6]


## The square front alternates grouped office windows with wider paired accent bays.
func _uokik_elevations(slab: PackedVector2Array, attic: PackedVector2Array,
		rear: PackedVector2Array) -> void:
	var width := kit_front_out(slab[0], slab[1], _out(slab, slab[0], slab[1]))
	kit_night("public_dark")
	var first := 1.1
	var last := width - 1.1
	var unit := (last - first) / (47.0 + 6.0 * 1.45)
	var cursor := first
	var floors := [_g + 5.02, _g + 8.22, _g + 11.40, _g + 14.58, _g + 17.77]
	for i in UOKIK_GROUPS.size():
		var count: int = UOKIK_GROUPS[i]
		var end := cursor + count * unit
		for y: float in floors:
			kit_ribbon(cursor + 0.12, end - 0.12, y, 1.68, unit, UOKIK_FRAME.lightened(0.20), UOKIK_GLASS)
			# The stone between paired windows stands slightly proud of the glass.
			kit_face(0.10)
			var step := (end - cursor - 0.24) / count
			kit_lesenes(cursor + 0.12 + step - 0.27, end - 0.12 - step + 0.27,
					y - 0.045, y + 1.725, count - 1, UOKIK_WALL, 0.54)
			kit_face(0.0)
		cursor = end
		if i + 1 == UOKIK_GROUPS.size():
			continue
		var accent_end := cursor + unit * 1.45
		var centre := kit_rhythm(cursor, accent_end, [1.45])[0]
		kit_lesenes(centre, centre, _g + 4.13, _g + 20.61, 1, UOKIK_ACCENT, unit * 1.08)
		for y: float in floors:
			kit_casement(centre, y, 1.88, 0.84, UOKIK_FRAME, UOKIK_GLASS,
					Bars.MULLION if y <= floors[2] else Bars.NONE, false)
		cursor = accent_end
	kit_face(0.03)
	for y: float in [_g + 4.02, _g + 7.11, _g + 10.30, _g + 13.48, _g + 16.66, _g + 20.99]:
		kit_shade(0.40, width - 0.40, y, 0.10, UOKIK_WALL)
	kit_face(0.0)

	var base := kit_rhythm(1.20, width - 1.20, [1, 1, 1, 1, 1, 1, 1.6, 1, 1, 1, 1, 1, 1, 1])
	var lobby := base[6]
	var pier_colour := UOKIK_WALL.lerp(UOKIK_ACCENT, 0.44)
	kit_arcade(1.2, lobby - 5.6, _g + 0.22, _g + 3.84, 6, pier_colour,
			UOKIK_WALL, UOKIK_GLASS.darkened(0.20), false, false)
	kit_arcade(lobby + 5.6, width - 1.2, _g + 0.22, _g + 3.84, 7, pier_colour,
			UOKIK_WALL, UOKIK_GLASS.darkened(0.20), false, false)
	kit_lobby(lobby - 4.0, lobby + 4.0, 3.32, Color("#bc9e78"))
	kit_canopy(lobby, _g + 3.62, 4.02, 0.57, UOKIK_WALL, UOKIK_WALL)
	kit_flood(FLOOD_CREAM)
	for sign: float in [-1.0, 1.0]:
		var p := lobby + sign * 4.68
		kit_lesenes(p, p, _g + 0.32, _g + 3.78, 1, UOKIK_WALL, 1.12)
	_flood = false

	width = kit_front_out(attic[0], attic[1], _out(attic, attic[0], attic[1]))
	kit_night("public_dark")
	kit_panes(_spread(0.8, width - 0.8, 76), [_g + 22.06], 0.88, 1.48,
			UOKIK_FRAME)

	for edge in [2, 4, 6]:
		width = kit_front_out(slab[edge], slab[edge + 1], _out(slab, slab[edge], slab[edge + 1]))
		kit_night("public_dark")
		if edge == 4:
			kit_panes(_spread(1.3, width - 1.3, 33), floors.slice(1), 1.83, 1.75,
					UOKIK_GLASS.darkened(0.14))
		else:
			var rhythm := [1, 1, 1, 1, 1, -0.55] if edge == 6 else [-0.55, 1, 1, 1, 1, 1]
			kit_casements(kit_rhythm(0.35, width - 0.35, rhythm), floors, 1.63, 0.63,
					UOKIK_FRAME, UOKIK_GLASS, Bars.NONE, false)
		kit_shade(0.2, width - 0.2, _g + 20.99, 0.16, UOKIK_WALL)
		width = kit_front_out(attic[edge], attic[edge + 1], _out(attic, attic[edge], attic[edge + 1]))
		kit_night("public_dark")
		kit_panes(_spread(0.6, width - 0.6, roundi(width / 3.9)), [_g + 22.06],
				0.90, 1.38, UOKIK_GLASS.darkened(0.10))
	for edge in [1, 2, 4]:
		width = kit_front_out(rear[edge], rear[edge + 1], _out(rear, rear[edge], rear[edge + 1]))
		kit_night("public_dark")
		kit_panes(_spread(0.6, width - 0.6, roundi(width / 3.5)), [_g + 5.27],
				1.1, 1.45, UOKIK_GLASS.darkened(0.25))
# --- Central Point (Row 205) ------------------------------------------------------------

const CENTRAL_POINT_STONE := Color("#98958b")
const CENTRAL_POINT_BLUE := Color("#536f83")
const CENTRAL_POINT_GRILLE := Color("#333d46")
const CENTRAL_POINT_ROOF := Color("#48535e")
const CENTRAL_POINT_TERRACE := Color("#6b795f")
const CENTRAL_POINT_PODIUM := 18.5
const CENTRAL_POINT_DECK := 81.4


func _find_central_point(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	var zone := _ring_out(outline, 0.38)
	var parts := _parts_in(zone, func(_b: Dictionary) -> bool: return true)
	if parts.is_empty():
		return
	_add_site("central_point", [zone])
	sites[-1]["parts"] = parts


func _build_central_point(site: Dictionary) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	ad_wall_ground["central_point"] = _g
	_mode = M_STONE
	for part: Dictionary in site["parts"]:
		var ring := _pts(part["p"])
		var h: float = part["h"]
		if h > 60.0:
			_prism(ring, _g + CENTRAL_POINT_PODIUM, _g + CENTRAL_POINT_DECK, CENTRAL_POINT_BLUE, CENTRAL_POINT_ROOF,
					skin_use(S_FINS, Use.OFFICE))
			# The dark screen continues the shaft's exterior plane to the architectural top.
			_parapet(ring, _g + CENTRAL_POINT_DECK, 86.0 - CENTRAL_POINT_DECK, CENTRAL_POINT_GRILLE)
			_central_point_shaft(ring)
		elif h > 20.0:
			_prism(ring, _g + CENTRAL_POINT_PODIUM, _g + 26.5, CENTRAL_POINT_GRILLE, CENTRAL_POINT_TERRACE)
			for i in ring.size():
				var b := ring[(i + 1) % ring.size()]
				if ring[i].distance_to(b) > 5.0 and _out(ring, ring[i], b).y < -0.7:
					var width := kit_front_out(ring[i], b, _out(ring, ring[i], b))
					kit_night("office_rows")
					kit_curtain(0.17, width - 0.17, _g + 18.65, _g + 26.26, 1.55, 3.8,
							CENTRAL_POINT_BLUE, CENTRAL_POINT_GRILLE, CENTRAL_POINT_SILVER)
		elif h > 10.0:
			_prism(ring, _g + 4.35, _g + 10.0, CENTRAL_POINT_BLUE, Color.TRANSPARENT)
			_soffit(ring, _g + 4.35, CENTRAL_POINT_STONE.darkened(0.15))
			_prism(ring, _g + 10.0, _g + CENTRAL_POINT_PODIUM, CENTRAL_POINT_GRILLE, CENTRAL_POINT_TERRACE)
			_central_point_podium_face(ring[3], ring[4], ring, [2, 1, 1, 2, 1, 1, 2], 0.0, true)
			_central_point_podium_face(ring[4], ring[12], ring, [1, 1, 1, 1, 2, 1, 1], 0.10, true)
			_central_point_podium_face(ring[12], ring[13], ring, [-2, 1, 1, 2, 1, 1])
			_central_point_podium_face(ring[14], ring[15], ring, [1, 1, 1, 1, 1])
		elif float(part["mh"]) < 0.5:
			_prism(ring, _g - 0.7, _g + 4.35, CENTRAL_POINT_STONE, Color.TRANSPARENT)
			_collide(ring)
			if ring.size() > 8:
				_central_point_ground(ring)


# --- The Y-plan residential slab and its court buildings (Row 205) -----------------------

const IGREK_WALL := Color("#c3c3bd")
const IGREK_ROOF := Color("#505762")


func _find_igrek() -> void:
	var south := _outline_at(Vector2(-1557.0, -34.0))
	var north := _outline_at(Vector2(-1559.0, -67.0))
	var shops := _outline_at(Vector2(-1553.0, -11.0))
	var west := _outline_at(Vector2(-1596.0, -50.0))
	var core := _outline_at(Vector2(-1546.0, -49.0))
	var entry := _outline_at(Vector2(-1528.0, -36.5))
	if south.size() >= 3 and north.size() >= 3 and shops.size() >= 3 and west.size() >= 3 \
			and core.size() >= 3 and entry.size() >= 3:
		_add_site("igrek", [south, north, shops, west, core, entry])


func _build_igrek(site: Dictionary) -> void:
	var zones: Array = site["zone"]
	var south: PackedVector2Array = zones[0]
	var north: PackedVector2Array = zones[1]
	_g = minf(_ground_under(south), _ground_under(north))
	_mode = M_STONE
	_prism(south, _g - 0.8, _g + 38.4, IGREK_WALL, IGREK_ROOF)
	_prism(north, _g - 0.8, _g + 37.8, IGREK_WALL, IGREK_ROOF)
	_parapet(south, _g + 38.4, 0.28, IGREK_WALL)
	_parapet(north, _g + 37.8, 0.28, IGREK_WALL)
	_collide(south)
	_collide(north)
	var spine := _pts([-1558.8, -47.7, -1550.1, -50.5, -1548.3, -46.9,
		-1533.9, -33.9, -1531.6, -36.4, -1527.1, -32.4, -1530.9, -28.2,
		-1542.7, -38.7, -1543.6, -37.7, -1545.8, -39.8, -1547.7, -37.7])
	_prism(spine, _g + 38.4, _g + 41.0, IGREK_WALL.darkened(0.13), IGREK_ROOF.darkened(0.08))
	_igrek_arm(north, 3, 4, [1, 2, 1, 2, 1, -0.6, 2, 1, 2, 1], true)
	_igrek_arm(north, 8, 9, [1, 2, 1, 2, 1, -0.6, 2, 1, 2, 1])
	_igrek_arm(north, 4, 8, [-1, 1, 1.4, 1, -1], false, 0.05)
	_igrek_arm(south, 17, 0, [1, 2, 1, 1, 2, 1, -0.6, 2, 1, 1, 2], true)
	_igrek_arm(south, 14, 15, [1, 2, 1, 1, 2, 1, -0.6, 2, 1, 1, 2])
	_igrek_arm(south, 15, 17, [-1, 1, 1, -1], false, 0.07)
	_igrek_arm(south, 5, 10, [1, 2, 1, 2, 1, -0.6, 2, 1], true, 0.12)
	_igrek_arm(south, 12, 13, [1, 2, 1, 2, 1, -0.6, 2, 1])
	_igrek_arm(south, 10, 12, [-1, 1, 1, -1], false, 0.06)
	for i in range(2, zones.size()):
		var ring: PackedVector2Array = zones[i]
		_g = _ground_under(ring)
		var height := 2.5 if i == 4 else 3.8
		_prism(ring, _g - 0.55, _g + height, IGREK_WALL.darkened(0.1), IGREK_ROOF)
		if i == 4:
			_prism(_ring_out(ring, -0.55), _g + height, _g + 3.8, IGREK_WALL.darkened(0.1), IGREK_ROOF)
		_collide(ring)
		_igrek_low_range(ring, i, height)


# --- Grzybowski Square's two adjoining tenement ranges (Row 205) --------------------------

const BRENKIN_WALL := Color("#d9cbb0")
const BRENKIN_ROOF := Color("#89949e")


func _find_kam_brenkina(outline: PackedVector2Array) -> void:
	var south := _outline_at(Vector2(-1442.0, -295.0))
	var north := _outline_at(Vector2(-1432.0, -329.0))
	if outline.size() >= 3 and south.size() >= 3 and north.size() >= 3:
		_add_site("kam_brenkina", [outline])
		sites[-1]["ranges"] = [south, north]


func _build_kam_brenkina(site: Dictionary) -> void:
	var ranges: Array = site["ranges"]
	var south: PackedVector2Array = ranges[0]
	var north: PackedVector2Array = ranges[1]
	_g = _ground_under(south)
	_mode = M_STONE
	_prism(south, _g - 0.7, _g + 10.4, BRENKIN_WALL, BRENKIN_ROOF)
	kit_front(Vector2(-1438.5, -268.3), Vector2(-1427.2, -315.9))
	_gable(0.05, 48.85, -6.5, 6.55, _g + 10.4, 3.7, BRENKIN_WALL, BRENKIN_ROOF)
	for u: float in [11.0, 24.65, 46.55]:
		_hip(u, -13.1, 1.95, 1.6, _g + 10.4, 0.85, BRENKIN_ROOF.darkened(0.06))
	_collide(south)
	_brenkin_square_face(Vector2(-1438.5, -268.3), Vector2(-1427.2, -315.9), true)
	_brenkin_court(south, true)

	_g = _ground_under(north)
	var north_wall := BRENKIN_WALL.darkened(0.045)
	var north_roof := Color("#86919b")
	_prism(north, _g - 0.7, _g + 10.1, north_wall, north_roof)
	kit_front(Vector2(-1427.4, -315.9), Vector2(-1424.0, -339.2))
	_gable(0.02, 23.5, -6.47, 6.47, _g + 10.1, 3.3, north_wall, north_roof)
	_collide(north)
	_brenkin_square_face(Vector2(-1427.4, -315.9), Vector2(-1424.0, -339.2), false)
	_brenkin_court(north, false)


# --- Trachtenberg tenement and its courtyard range (Row 205) -----------------------------

const TRACHT_WALL := Color("#c7b79d")
const TRACHT_ZINC := Color("#626e62")
const TRACHT_CROWN := Color("#788471")


func _find_kam_trachtenberga() -> void:
	var outline := _outline_at(Vector2(-1970.0, -829.0))
	if outline.size() < 3:
		return
	# The centre of the LoD2 run falls in the courtyard, outside the outline.
	var run_centre := _box_poly(Rect2(-1982.0, -825.0, 4.1, 4.2))
	_add_site("kam_trachtenberga", [outline, run_centre])


func _build_kam_trachtenberga(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(Vector2(-2005.6, -822.8), Vector2(-1987.98, -832.26))
	var street := _lpoly([[0.0, 0.1], [15.9, 0.1], [15.9, 6.6], [13.4, 6.6],
		[13.4, 9.4], [14.5, 10.6], [14.5, 12.6], [13.5, 13.9],
		[13.5, 17.8], [15.9, 17.8], [15.9, 23.7], [-0.1, 23.7]])
	_prism(street, _g - 0.7, _g + 15.0, TRACHT_WALL, TRACHT_ZINC)
	_frustum(_rect(7.1, 11.91, 7.23, 11.9), _g + 15.0,
			_rect(7.1, 11.91, 5.55, 10.2), _g + 19.0, TRACHT_ZINC)
	_hip(7.1, 11.91, 5.55, 10.2, _g + 19.0, 1.4, TRACHT_CROWN)

	var yard := _lpoly([[24.9, 0.2], [43.4, 0.2], [43.4, 5.4], [40.3, 5.5],
		[39.3, 6.5], [39.4, 17.7], [40.4, 18.8], [43.5, 18.8], [43.5, 24.0],
		[32.1, 23.9], [32.1, 20.7], [28.4, 20.5], [26.7, 18.5],
		[26.8, 15.4], [25.85, 14.8], [25.85, 9.3], [26.9, 8.2],
		[26.9, 6.8], [25.0, 6.7]])
	_prism(yard, _g - 0.7, _g + 15.2, TRACHT_WALL.darkened(0.04), TRACHT_ZINC)
	_tracht_mansard(33.2, 11.9, 7.05, 11.9)
	_tracht_mansard(41.8, 2.8, 1.7, 2.6)
	_tracht_mansard(41.8, 21.4, 1.7, 2.6)

	var link := _rect(20.4, 3.42, 4.5, 3.3)
	_prism(link, _g - 0.7, _g + 10.2, TRACHT_WALL.darkened(0.08), TRACHT_ZINC)
	_hip(20.4, 3.42, 4.5, 3.3, _g + 10.2, 3.6, TRACHT_CROWN)
	_collide(street)
	_collide(yard)
	_collide(link)
	_tracht_street(street)
	_tracht_court(street, yard, link)


## A steep zinc skirt under the shallower upper cap of the yard roof.
func _tracht_mansard(u: float, v: float, hu: float, hv: float) -> void:
	_frustum(_rect(u, v, hu, hv), _g + 15.2,
			_rect(u, v, hu - 0.9, hv - 0.9), _g + 19.55, TRACHT_ZINC)
	_hip(u, v, hu - 0.9, hv - 0.9, _g + 19.55, 1.25, TRACHT_CROWN)


const CENTRAL_POINT_SILVER := Color("#c4cbcc")
const CENTRAL_POINT_LIGHT := Color("#f5dfbd")


func _central_point_shaft(ring: PackedVector2Array) -> void:
	kit_use(Use.SERVICE)
	for i in ring.size():
		var b := ring[(i + 1) % ring.size()]
		var width := ring[i].distance_to(b)
		if width < 3.0:
			continue
		kit_front_out(ring[i], b, _out(ring, ring[i], b))
		kit_curtain(0.1, width - 0.1, _g + 81.62, _g + 85.86, 2.15, 2.2,
				CENTRAL_POINT_BLUE.darkened(0.27), CENTRAL_POINT_GRILLE, CENTRAL_POINT_SILVER.darkened(0.46))
		kit_face(0.13)
		kit_lesenes(0.25, width - 0.25, _g + CENTRAL_POINT_PODIUM + 0.3, _g + 85.9, 2,
				CENTRAL_POINT_SILVER, 0.21)
	# The east and south sides are split into short segments in the mapped ring.
	var lights := []
	for i in [0, 6, 11, 12]:
		lights.append(Vector3(ring[i].x, _g + 86.13, ring[i].y))
	kit_aviation(lights, 0.42)


func _central_point_podium_face(a: Vector2, b: Vector2, ring: PackedVector2Array, rhythm: Array,
		offset := 0.0, downlights := false) -> void:
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(offset)
	kit_night("office_rows")
	var u := 0.24
	var total := 0.0
	for value: int in rhythm:
		total += absi(value)
	var scale := (width - 0.48) / total
	for value: int in rhythm:
		var span := absi(value) * scale
		if value > 0:
			kit_curtain(u + 0.1, u + span - 0.1, _g + 4.62, _g + 9.72, 1.36, 2.55,
					CENTRAL_POINT_BLUE.lightened(0.14), CENTRAL_POINT_GRILLE, CENTRAL_POINT_SILVER)
			kit_lesenes(u + 0.1, u + span - 0.1, _g + 10.12, _g + 18.25,
					maxi(2, roundi(span / 0.77)), CENTRAL_POINT_SILVER.darkened(0.49), 0.115)
		u += span
	for c in kit_rhythm(0.24, width - 0.24, rhythm):
		if downlights:
			kit_edge_line(Vector2(c - 0.20, _g + 4.39), Vector2(c + 0.20, _g + 4.39), CENTRAL_POINT_LIGHT, 0.10)
	kit_shade(0.05, width - 0.05, _g + 9.97, 0.18, CENTRAL_POINT_GRILLE)


func _central_point_ground(ring: PackedVector2Array) -> void:
	kit_use(Use.RETAIL)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := a.distance_to(b)
		if width < 2.9 or out.y < -0.6:
			continue
		kit_front_out(a, b, out)
		var count := maxi(1, roundi(width / 3.8))
		var step := width / float(count)
		for j in count:
			var c := (j + 0.5) * step
			kit_shopfront(c, _g + 0.05, _g + 3.44, step * 0.45, CENTRAL_POINT_GRILLE,
					CENTRAL_POINT_BLUE, CENTRAL_POINT_GRILLE)
			if out.y > 0.3 or (out.x > 0.8 and j == count - 1):
				kit_lobby(c - step * 0.37, c + step * 0.37, 3.25, Color("#d5bc95"))
		kit_face(0.07)
		kit_lesenes(0.17, width - 0.17, _g + 0.05, _g + 4.18, count + 1, CENTRAL_POINT_STONE, 0.23)


const IGREK_ACCENT := Color("#7f8b91")
const IGREK_FRAME := Color("#555b60")
const IGREK_GLASS := Color("#596c75")


func _igrek_arm(ring: PackedVector2Array, from: int, to: int, rhythm: Array, balcony := false,
		offset := 0.0) -> void:
	var start := ring[from]
	var end := ring[to]
	var out := _out(ring, start, end)
	if to - from > 1:
		out = _out(ring, ring[to - 1], end)
	var width := kit_front_out(start, end, out)
	kit_face(offset)
	kit_night("panel_estate", 38.0)
	kit_flat(4.8)
	var u := 0.72
	var total := 0.0
	for value: float in rhythm:
		total += absf(value)
	var scale := (width - 1.44) / total
	var spans := []
	var stair := Vector2.ZERO
	for value: float in rhythm:
		var span := absf(value) * scale
		if value > 0.0:
			spans.append(span)
		elif balcony:
			stair = Vector2(u + span * 0.5, span)
		u += span
	var centres := kit_rhythm(0.72, width - 0.72, rhythm)
	for floor in 12:
		var y := _g + 2.05 + 3.13 * floor
		if balcony:
			kit_shade(0.05, width - 0.05, y - 0.43, 0.34, IGREK_WALL)
		for j in centres.size():
			var u0: float = centres[j]
			var span: float = spans[j]
			var glazing := span * (0.8 if balcony else 0.69)
			if balcony and glazing > 1.4 and floor in [2, 7]:
				kit_ribbon(u0 - glazing * 0.5, u0 + glazing * 0.5, y, 1.35, 1.45, IGREK_FRAME, IGREK_GLASS)
			else:
				kit_panes([u0], [y], glazing, 1.4, IGREK_GLASS)
	var step := 3.13
	if balcony:
		for j in [1, centres.size() - 2]:
			var span: float = spans[j] * 0.84
			var balcony_floors := [4, 9] if j == 1 else [9]
			for floor in balcony_floors:
				kit_balcony_run(centres[j] - span * 0.5, centres[j] + span * 0.5, _g + 1.65 + step * floor,
						Rail.SOLID, IGREK_ACCENT, IGREK_WALL, 0.78)
	if stair.y > 0.0:
		kit_face(offset + 0.12)
		kit_night("glass_lantern")
		kit_stair_strip(stair.x, _g + 1.0, _g + 37.0, minf(0.67, stair.y * 0.35), IGREK_FRAME, Color("#8097a3"), step)


func _igrek_low_range(ring: PackedVector2Array, index: int, height: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		if width < 4.0:
			continue
		var out := _out(ring, a, b)
		kit_front_out(a, b, out)
		kit_night("panel_estate")
		if index == 5 and out.x > 0.4:
			kit_lobby(0.58, width - 0.58, 2.72, Color("#dcc6a0"))
			kit_lesenes(0.57, width - 0.57, _g + 0.05, _g + 2.83, 4, IGREK_FRAME, 0.12)
		elif index == 2 and out.y > 0.45:
			var count := clampi(roundi(width / 4.2), 1, 7)
			var step := width / float(count)
			for j in count:
				kit_shopfront((j + 0.5) * step, _g + 0.04, _g + 2.52, step * 0.36,
						IGREK_FRAME, IGREK_GLASS, IGREK_ACCENT)
		elif index != 4:
			var cols := []
			for j in clampi(roundi(width / 3.6), 1, 8):
				cols.append(1)
			kit_panes(kit_rhythm(0.45, width - 0.45, cols), [_g + 0.92], 1.68, height * 0.45, IGREK_GLASS)
		kit_shade(0.0, width, _g + height - 0.24, 0.15, IGREK_WALL)


const BRENKIN_ACCENT := Color("#8a7965")
const BRENKIN_FRAME := Color("#55504b")
const BRENKIN_GLASS := Color("#5a6262")


func _brenkin_square_face(a: Vector2, b: Vector2, long_range: bool) -> void:
	var width := kit_front(a, b)
	kit_face(0.15 if long_range else 0.0)
	kit_night("flats_warm")
	kit_flat(3.25)
	var rhythm := [1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1] if long_range 			else [1, 1, 1, 1.15, 1, 1, 1]
	var bays := kit_rhythm(0.52, width - 0.52, rhythm)
	for i in bays.size():
		var u := bays[i]
		var wide := long_range and i in [1, 13]
		var hw := 1.13 if wide else 0.82
		kit_gateway(u, _g + 0.09, 2.23, hw, BRENKIN_ACCENT.lightened(0.23))
		if i % 4 != 0:
			kit_lobby(u - hw + 0.19, u + hw - 0.19, 2.13, Color("#ad926b"), true)
		if wide:
			for dx: float in [-0.86, 0.86]:
				kit_tenement_window(u + dx, _g + 4.11, 1.85, 0.36, BRENKIN_FRAME, BRENKIN_ACCENT, Head.HOOD, BRENKIN_GLASS)
				kit_casement(u + dx, _g + 7.32, 1.72, 0.35, BRENKIN_FRAME, BRENKIN_GLASS, Bars.TEE, false)
			kit_balcony_run(u - 1.18, u + 1.18, _g + 4.02, Rail.SCREEN, BRENKIN_FRAME, BRENKIN_ACCENT, 0.57)
		else:
			kit_casement(u, _g + 4.11, 1.85, 0.48, BRENKIN_FRAME, BRENKIN_GLASS, Bars.TEE, true)
			kit_casement(u, _g + 7.32, 1.72, 0.46, BRENKIN_FRAME, BRENKIN_GLASS, Bars.TEE, false)
	kit_ledge(0.0, width, _g + 3.56, 0.21, BRENKIN_ACCENT.lightened(0.26), 0.17)
	kit_shade(0.0, width, _g + (10.05 if long_range else 9.78), 0.22, BRENKIN_WALL)


func _brenkin_court(ring: PackedVector2Array, long_range: bool) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := a.distance_to(b)
		if out.x > -0.76 or width < 4.6:
			continue
		kit_front_out(a, b, out)
		kit_night("flats_warm")
		var cols := []
		for j in maxi(1, roundi(width / 3.55)):
			cols.append(1)
		kit_panes(kit_rhythm(0.56, width - 0.56, cols), [_g + 1.28, _g + 4.35, _g + 7.49], 1.05, 1.45, BRENKIN_GLASS)
	if long_range:
		for i in [15, 23, 31]:
			var b := ring[i + 1]
			var width := kit_front_out(ring[i], b, _out(ring, ring[i], b))
			kit_night("glass_lantern")
			kit_stair_strip(width * 0.5, _g + 1.4, _g + 9.6, width * 0.32, BRENKIN_FRAME, Color("#a69578"), 2.65)


const TRACHT_ACCENT := Color("#93846d")
const TRACHT_FRAME := Color("#514942")
const TRACHT_GLASS := Color("#5d6b70")


func _tracht_street(street: PackedVector2Array) -> void:
	var width := kit_front_out(street[11], street[0], _out(street, street[11], street[0]))
	kit_night("flats_warm")
	kit_flat(3.05)
	var bays := kit_rhythm(0.65, width - 0.65, [1, 1, 1, 1.5, 1.5, 1, 1, 1])
	for i in bays.size():
		var u := bays[i]
		var wide := i in [3, 4]
		var hw := 0.74 if wide else 0.53
		if wide:
			kit_tenement_window(u, _g + 5.05, 2.13, hw, TRACHT_FRAME, TRACHT_ACCENT, Head.HOOD, TRACHT_GLASS)
			kit_lesenes(u - 1.24, u + 1.24, _g + 4.08, _g + 14.25, 2, TRACHT_ACCENT.lightened(0.17), 0.14)
		else:
			kit_casement(u, _g + 5.05, 2.13, hw, TRACHT_FRAME, TRACHT_GLASS, Bars.TEE, true)
		for y in [8.36, 11.62]:
			kit_casement(u, _g + y, 1.98, hw, TRACHT_FRAME, TRACHT_GLASS, Bars.MULLION, false)
		if i == 4:
			kit_gateway(u, _g + 0.10, 2.85, 1.16, TRACHT_ACCENT)
			kit_lobby(u - 0.84, u + 0.84, 2.76, Color("#d8bc93"))
		else:
			kit_shopfront(u, _g + 0.08, _g + 2.84, 1.05 if wide else 0.86,
					TRACHT_FRAME, TRACHT_GLASS, TRACHT_ACCENT)
	kit_ledge(0.0, width, _g + 3.82, 0.22, TRACHT_ACCENT)
	kit_shade(0.0, width, _g + 14.53, 0.33, TRACHT_WALL)
	for j in [0, 7]:
		kit_dormer(_w(bays[j], -0.46), _b, _g + 16.24, TRACHT_ZINC, TRACHT_ACCENT, TRACHT_GLASS)


func _tracht_court(street: PackedVector2Array, yard: PackedVector2Array, link: PackedVector2Array) -> void:
	for side: Array in [[street, 0, 1, [-1, 1, -1]], [street, 9, 10, [1, 1]],
			[street, 10, 11, [-1, 1, -1]], [yard, 4, 5, [1, 1, -0.7]],
			[yard, 8, 9, [1, 1, -0.7]], [yard, 14, 15, [1, 1]], [yard, 17, 18, [1, 1]]]:
		var ring: PackedVector2Array = side[0]
		var a: Vector2 = ring[side[1]]
		var b: Vector2 = ring[side[2]]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm")
		kit_panes(kit_rhythm(0.45, width - 0.45, side[3]), [_g + 6.1, _g + 9.3, _g + 12.55],
				0.91, 1.46, TRACHT_GLASS)
	var width := kit_front_out(link[2], link[3], _out(link, link[2], link[3]))
	kit_night("flats_warm")
	kit_panes(kit_rhythm(0.7, width - 0.7, [1, -1, 1]), [_g + 1.25, _g + 4.4, _g + 7.6], 1.0, 1.48, TRACHT_GLASS)
	kit_night("glass_lantern")
	kit_stair_strip(width * 0.5, _g + 1.0, _g + 9.28, 0.57, TRACHT_FRAME, Color("#ac977d"))


# --- Collegium Anatomicum and Forensic Medicine (docs/landmarks/specs/collegium_anatomicum.md) ---

const ANATOMICUM_ORIGIN := Vector2(-1492.7, 1028.1)
const ANATOMICUM_AXIS := Vector2(0.937, -0.349)
const ANATOMICUM_WALL := Color("#b5aa93")
const ANATOMICUM_ROOF := Color("#64686a")
const FORENSIC_WALL := Color("#d5cbb8")
const FORENSIC_ROOF := Color("#6a6661")
const ANATOMICUM_STONE := Color("#8d8170")
const ANATOMICUM_FRAME := Color("#47443e")
const ANATOMICUM_SASH := Color("#e1ddd0")
const ANATOMICUM_GLASS := Color("#718590")


func _find_collegium_anatomicum() -> void:
	var college := _landmark("Collegium Anatomicum")
	if college.size() < 3:
		return
	# Find the second named outline in the shared index by its position across the street.
	for entry: Dictionary in data.get("landmarks", []):
		var forensic := _pts(entry["p"])
		if forensic.size() >= 3 and Geometry2D.is_point_in_polygon(Vector2(-1509.0, 1067.0), forensic):
			_add_site("collegium_anatomicum", [college, forensic,
					_square(_centre(college), 0.45), _square(Vector2(-1458.28, 981.74), 0.45)])
			return


func _build_collegium_anatomicum(site: Dictionary) -> void:
	kit_front(ANATOMICUM_ORIGIN, ANATOMICUM_ORIGIN + ANATOMICUM_AXIS)
	_mode = M_STONE
	var college: PackedVector2Array = site["zone"][0]
	_g = _ground_under(college)
	var foot := _g - 0.9
	var eave := _g + 18.9
	var street := _lrect(Rect2(0.0, -19.35, 59.7, 19.35))
	_prism(street, foot, eave, ANATOMICUM_WALL, Color.TRANSPARENT)
	_hip(29.85, -9.675, 29.85, 9.675, eave, 1.45, ANATOMICUM_ROOF)

	var corner := _lpoly([[59.7, 0.0], [59.7, -19.35], [63.0, -22.9], [82.8, -22.9],
			[82.2, -4.4], [78.8, -0.65], [74.7, 0.35]])
	var corner_top := _inset_ring(corner, 3.0)
	_prism(corner, foot, eave + 0.12, ANATOMICUM_WALL, Color.TRANSPARENT)
	_slope(corner, corner, eave + 0.12, corner_top, eave + 0.65, ANATOMICUM_ROOF)
	_cap(corner_top, eave + 0.65, ANATOMICUM_ROOF)
	_lbox(73.4, -5.4, 2.25, 1.85, eave + 0.65, eave + 2.8, ANATOMICUM_WALL.darkened(0.16))

	var avenue := _lrect(Rect2(63.0, -61.0, 19.2, 38.1))
	_prism(avenue, foot, eave, ANATOMICUM_WALL, Color.TRANSPARENT)
	_hip(72.6, -41.95, 9.6, 19.05, eave, 1.5, ANATOMICUM_ROOF)
	var inner := _lrect(Rect2(58.9, -54.7, 4.1, 11.2))
	_prism(inner, foot, eave - 0.2, ANATOMICUM_WALL, ANATOMICUM_ROOF)
	var head := _lrect(Rect2(63.0, -68.3, 19.2, 7.3))
	_prism(head, foot, _g + 22.7, ANATOMICUM_WALL, Color.TRANSPARENT)
	_hip(72.6, -64.65, 9.6, 3.65, _g + 22.7, 1.7, ANATOMICUM_ROOF)
	var return_wing := _lpoly([[47.25, -71.4], [56.6, -71.4], [56.6, -68.3], [63.0, -68.3],
			[63.0, -54.7], [47.3, -54.7]])
	var return_top := _inset_ring(return_wing, 1.65)
	_prism(return_wing, foot, _g + 19.0, ANATOMICUM_WALL, Color.TRANSPARENT)
	_slope(return_wing, return_wing, _g + 19.0, return_top, _g + 21.0, ANATOMICUM_ROOF)
	_cap(return_top, _g + 21.0, ANATOMICUM_ROOF)
	_collide(_simplify(college, 0.40))
	var court_rows := [_g + 5.7, _g + 10.5, _g + 15.3]
	for face: Array in [[street, 0], [street, 3], [avenue, 3], [head, 0],
			[return_wing, 3], [return_wing, 4], [return_wing, 5]]:
		var ring: PackedVector2Array = face[0]
		var edge: int = face[1]
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		_anatomicum_court_side(a, b, _out(ring, a, b), court_rows, ANATOMICUM_GLASS.darkened(0.10))
	_anatomicum_street_faces(street, avenue, corner, head)
	_build_forensic_massing(site["zone"][1])


## The forensic entrance range and the tall rear hall divide two open service courts.
func _build_forensic_massing(outline: PackedVector2Array) -> void:
	kit_front(ANATOMICUM_ORIGIN, ANATOMICUM_ORIGIN + ANATOMICUM_AXIS)
	_g = _ground_under(outline)
	var foot := _g - 0.8
	var eave := _g + 10.65
	var court_ranges: Array[PackedVector2Array] = []
	var front := _lrect(Rect2(-46.9, 17.6, 46.1, 13.1))
	_prism(front, foot, eave, FORENSIC_WALL, Color.TRANSPARENT)
	_hip(-23.85, 24.15, 23.05, 6.55, eave, 0.75, FORENSIC_ROOF)
	var entry := _lrect(Rect2(-29.0, 16.75, 10.0, 0.85))
	_prism(entry, foot, _g + 10.85, FORENSIC_WALL.lightened(0.06), FORENSIC_ROOF)
	_lbox(-23.95, 27.0, 9.1, 3.1, eave + 0.05, _g + 13.5, FORENSIC_WALL, M_STONE, FORENSIC_ROOF)

	for u: float in [-47.0, -6.55]:
		var side := _lrect(Rect2(u, 30.7, 5.75, 19.7))
		_prism(side, foot, _g + 6.5, FORENSIC_WALL, Color.TRANSPARENT)
		court_ranges.append(side)
		_hip(u + 2.875, 40.55, 2.875, 9.85, _g + 6.5, 0.8, FORENSIC_ROOF)
	for u: float in [-41.25, -16.65]:
		var rear := _lrect(Rect2(u, 40.0, 10.1, 10.4))
		_prism(rear, foot, _g + 9.55, FORENSIC_WALL, Color.TRANSPARENT)
		court_ranges.append(rear)
		_hip(u + 5.05, 45.2, 5.05, 5.2, _g + 9.55, 1.9, FORENSIC_ROOF)

	var stem := _lrect(Rect2(-27.4, 30.7, 6.7, 11.7))
	_prism(stem, foot, _g + 13.3, FORENSIC_WALL, FORENSIC_ROOF)
	var hall := _lrect(Rect2(-31.15, 42.4, 14.5, 12.35))
	_prism(hall, foot, _g + 15.7, FORENSIC_WALL, Color.TRANSPARENT)
	_hip(-23.90, 48.575, 7.25, 6.175, _g + 15.7, 2.8, FORENSIC_ROOF)
	var rear_exit := _lrect(Rect2(-27.4, 54.75, 5.0, 8.65))
	_prism(rear_exit, foot, _g + 2.9, FORENSIC_WALL.darkened(0.10), FORENSIC_ROOF)
	_collide(_simplify(outline, 0.45))
	for i in court_ranges.size():
		var ring := court_ranges[i]
		var rows := [_g + 1.37] if i < 2 else [_g + 1.37, _g + 5.48]
		for edge: int in [1, 2, 3]:
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			_anatomicum_court_side(a, b, _out(ring, a, b), rows, ANATOMICUM_GLASS)
	for edge: int in [1, 3]:
		var a := hall[edge]
		var b := hall[(edge + 1) % hall.size()]
		_anatomicum_court_side(a, b, _out(hall, a, b), [_g + 5.35, _g + 10.15], ANATOMICUM_GLASS)
	_forensic_street_faces(front, entry)


## The older school has three sash tiers, with taller dressed openings on its two streets.
func _anatomicum_street_faces(street: PackedVector2Array, avenue: PackedVector2Array,
		corner: PackedVector2Array, head: PackedVector2Array) -> void:
	var width := kit_front_out(street[2], street[3], _out(street, street[2], street[3]))
	_anatomicum_sashes(width, [1, 1, 1, 1, 1.25, 1, 1, -0.5, 1, 1, 1.25, 1, 1, 1, 1], false)
	width = kit_front_out(avenue[1], avenue[2], _out(avenue, avenue[1], avenue[2]))
	_anatomicum_sashes(width, [1, 1, 1, 1, 1, 1.25, -0.6, 1, 1, 1, 1, 1, 1, 1.25], true)
	width = kit_front_out(head[1], head[2], _out(head, head[1], head[2]))
	_anatomicum_sashes(width, [1, -0.7, 1], false)
	for i: int in [3, 4, 5, 6]:
		var next := (i + 1) % corner.size()
		width = kit_front_out(corner[i], corner[next], _out(corner, corner[i], corner[next]))
		var rhythm := [1, 1.35, 1] if i == 3 or i == 6 else [1]
		_anatomicum_sashes(width, rhythm, false)


func _anatomicum_sashes(width: float, rhythm: Array, lobby: bool) -> void:
	kit_night("public_dark")
	var cols := kit_rhythm(0.42, width - 0.42, rhythm)
	var half := minf(0.84, width / (rhythm.size() * 3.5))
	var door := width * 0.5
	for u: float in cols:
		kit_casement(u, _g + 5.15, 3.22, half, ANATOMICUM_SASH, ANATOMICUM_GLASS,
				Bars.TEE, true, ANATOMICUM_STONE)
		kit_casement(u, _g + 10.00, 2.85, half, ANATOMICUM_SASH, ANATOMICUM_GLASS, Bars.TEE)
		kit_casement(u, _g + 14.65, 2.50, half * 0.86, ANATOMICUM_SASH, ANATOMICUM_GLASS, Bars.MULLION)
		if not lobby or absf(u - door) > 2.4:
			kit_panes([u], [_g + 1.25], half * 1.52, 1.05, ANATOMICUM_FRAME, 0.06, false)
	kit_shade(0.07, width - 0.07, _g + 18.5, 0.38, ANATOMICUM_WALL)
	if lobby:
		kit_shade(0.1, door - 1.6, _g + 3.25, 0.2, ANATOMICUM_WALL)
		kit_shade(door + 1.6, width - 0.1, _g + 3.25, 0.2, ANATOMICUM_WALL)
		kit_gateway(door, _g + 0.18, 3.58, 1.24, ANATOMICUM_STONE, false)
		kit_lobby(door - 0.95, door + 0.95, 3.23, Color("#82725d"), true)


## Regular, simpler court sashes on the returns and the service ranges.
func _anatomicum_court_side(a: Vector2, b: Vector2, out: Vector2, rows: Array, glass: Color) -> void:
	var width := kit_front_out(a, b, out)
	if width < 3.0:
		return
	kit_night("public_dark")
	var cols := _spread(0.8, width - 0.8, maxi(1, roundi(width / 4.4)))
	kit_panes(cols, rows, 1.30, 1.65, glass)


## Two wings framing the neoclassical entrance, and the four pilasters on the projected portico.
func _forensic_street_faces(front: PackedVector2Array, entry: PackedVector2Array) -> void:
	var width := kit_front_out(front[0], front[1], _out(front, front[0], front[1]))
	kit_night("public_dark")
	for side in 2:
		var section := Vector2(0.9, 17.0) if side == 0 else Vector2(width - 17.0, width - 0.9)
		var rhythm := [1, 1, 1, 1.15, -0.5] if side == 0 else [-0.5, 1.15, 1, 1, 1]
		var cols := kit_rhythm(section.x, section.y, rhythm)
		for u: float in cols:
			kit_tenement_window(u, _g + 1.34, 2.47, 0.73, ANATOMICUM_FRAME, ANATOMICUM_STONE,
					Head.NONE, ANATOMICUM_GLASS, Bars.TEE)
			kit_tenement_window(u, _g + 6.03, 2.68, 0.79, ANATOMICUM_FRAME, ANATOMICUM_STONE,
					Head.LINTEL, ANATOMICUM_GLASS, Bars.TEE)
		kit_shade(section.x - 0.5, section.y + 0.18, _g + 10.39, 0.24, FORENSIC_WALL)
		kit_shade(section.x - 0.5, section.y + 0.18, _g + 5.19, 0.17, FORENSIC_WALL)
	width = kit_front_out(entry[0], entry[1], _out(entry, entry[0], entry[1]))
	kit_night("public_dark")
	kit_lesenes(0.18, width - 0.18, _g + 0.55, _g + 9.47, 4, ANATOMICUM_STONE, 0.47)
	kit_shade(0.1, width - 0.1, _g + 10.46, 0.45, FORENSIC_WALL)
	var cols := kit_rhythm(0.55, width - 0.55, [1.6, 1.6, 1.6])
	for u: float in cols:
		kit_casement(u, _g + 5.83, 2.63, 0.59, ANATOMICUM_FRAME, ANATOMICUM_GLASS, Bars.TEE,
				true, ANATOMICUM_STONE)
	kit_gateway(width * 0.5, _g + 0.16, 3.92, 0.85, ANATOMICUM_STONE, false)
	kit_lobby(width * 0.5 - 0.69, width * 0.5 + 0.69, 3.56, Color("#92806b"), true)


# --- Park Avenue (docs/landmarks/specs/park_avenue.md) ---------------------------------------

const PARK_AVENUE_ORIGIN := Vector2(-1324.3, 945.7)
const PARK_AVENUE_AXIS := Vector2(0.939, -0.345)
const PARK_AVENUE_WALL := Color("#415361")
const PARK_AVENUE_STONE := Color("#c5c1b6")
const PARK_AVENUE_ROOF := Color("#72787b")
const PARK_AVENUE_FRAME := Color("#222b31")
const PARK_AVENUE_GLASS := Color("#526b7c")


func _find_park_avenue() -> void:
	var outline := _landmark("Park Avenue")
	if outline.size() >= 3:
		_add_site("park_avenue", [outline])


## The pale seven-storey street wing wraps the tall glass return at its east end.
func _build_park_avenue(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(PARK_AVENUE_ORIGIN, PARK_AVENUE_ORIGIN + PARK_AVENUE_AXIS)
	var foot := _g - 0.8
	var street := _lpoly([[0.0, 0.0], [64.3, 0.0], [64.3, 9.2], [74.35, 9.2],
			[74.35, 14.7], [0.0, 14.7]])
	var base := _lpoly([[0.0, 0.0], [64.3, 0.0], [64.3, 9.2], [74.35, 9.2],
			[74.35, 12.9], [0.0, 12.9]])
	_prism(base, foot, _g + 4.2, PARK_AVENUE_WALL.darkened(0.14), Color.TRANSPARENT)
	_prism(street, _g + 4.2, _g + 26.0, PARK_AVENUE_STONE, PARK_AVENUE_ROOF)
	_soffit(street, _g + 4.2, PARK_AVENUE_STONE.darkened(0.20))
	var tower := _lpoly([[64.3, -37.6], [76.5, -37.6], [76.5, 9.2], [64.3, 9.2],
			[64.3, -7.0], [62.15, -7.0], [62.15, -21.4], [64.3, -21.4]])
	_prism(tower, foot, _g + 15.2, PARK_AVENUE_WALL, Color.TRANSPARENT)
	_prism(tower, _g + 15.2, _g + 55.5, PARK_AVENUE_GLASS, PARK_AVENUE_ROOF.darkened(0.12),
			M_SKIN + float(S_DARK) / 16.0, M_STONE)
	_collide(base)
	_collide(tower)

	var plant := _lrect(Rect2(2.8, 1.65, 43.9, 10.6))
	_prism(plant, _g + 26.0, _g + 30.0, PARK_AVENUE_WALL.darkened(0.10), PARK_AVENUE_ROOF)
	_lbox(54.3, 3.0, 5.0, 0.95, _g + 26.0, _g + 26.55, Color("#606c52"))
	_lbox(54.3, 12.2, 5.0, 0.85, _g + 26.0, _g + 26.55, Color("#606c52"))
	var crown := _lpoly([[64.75, -36.9], [75.75, -36.9], [75.75, -20.9],
			[68.7, -20.9], [68.7, -6.9], [75.75, -6.9], [75.75, 8.6], [64.75, 8.6]])
	_prism(crown, _g + 55.5, _g + 59.0, PARK_AVENUE_WALL.darkened(0.18), PARK_AVENUE_ROOF)
	_lbox(72.2, -14.0, 1.25, 3.6, _g + 55.5, _g + 56.55, PARK_AVENUE_ROOF.lightened(0.16))
	_park_avenue_facades(street, base, tower, crown)


## Stone sill bands on the seven-storey Wspolna wing, glass and thin verticals on the tower.
func _park_avenue_facades(street: PackedVector2Array, base: PackedVector2Array,
		tower: PackedVector2Array, crown: PackedVector2Array) -> void:
	var width := kit_front_out(street[4], street[5], _out(street, street[4], street[5]))
	kit_night("office_rows")
	var street_rhythm := [2, 2, 2, 2, 1, -0.5, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1]
	var rows := [_g + 4.95, _g + 8.38, _g + 11.81, _g + 15.24, _g + 18.67, _g + 22.10]
	for u: float in kit_rhythm(0.52, width - 0.52, street_rhythm):
		var half := 1.67 if u < 21.0 or u > 28.0 else 1.06
		for y: float in rows:
			kit_casement(u, y, 2.65, half, PARK_AVENUE_FRAME, PARK_AVENUE_GLASS, Bars.NONE, false)
	kit_shade(0.15, width - 0.15, _g + 25.99, 0.60, PARK_AVENUE_STONE)

	width = kit_front_out(base[4], base[5], _out(base, base[4], base[5]))
	kit_night("retail_podium")
	var seam := width * 0.335
	kit_ribbon(0.46, seam - 0.35, _g + 0.26, 3.42, 1.35, PARK_AVENUE_FRAME, PARK_AVENUE_GLASS)
	kit_ribbon(seam + 0.35, width - 0.46, _g + 0.26, 3.42, 1.35, PARK_AVENUE_FRAME, PARK_AVENUE_GLASS)
	kit_shade(0.05, width - 0.05, _g + 4.12, 0.16, PARK_AVENUE_WALL)

	width = kit_front_out(street[0], street[1], _out(street, street[0], street[1]))
	kit_night("office_rows")
	kit_panes(_spread(0.6, width - 0.6, 19), rows, 2.42, 2.52, PARK_AVENUE_GLASS)
	width = kit_front_out(street[5], street[0], _out(street, street[5], street[0]))
	kit_night("office_rows")
	for u: float in kit_rhythm(0.55, width - 0.55, [1, 1, -0.5, 1.4, 1.4]):
		for y: float in rows:
			kit_casement(u, y, 2.62, 0.91, PARK_AVENUE_FRAME, PARK_AVENUE_GLASS, Bars.NONE, false)

	var spandrel := PARK_AVENUE_WALL.darkened(0.19)
	for i in tower.size():
		var next := (i + 1) % tower.size()
		width = kit_front_out(tower[i], tower[next], _out(tower, tower[i], tower[next]))
		kit_night("office_rows")
		if i in [1, 4, 6]:
			var module := 1.85 if i == 1 else 1.25
			kit_curtain(0.12, width - 0.12, _g + 0.2, _g + 15.0, module, 3.7,
					PARK_AVENUE_GLASS, spandrel, PARK_AVENUE_FRAME)
			continue
		var rhythm: Array = [1, 1, 1.5, 1.5, 1, 1]
		if i == 3:
			rhythm = [2, 2, 2, -0.5, 3, 3]
		elif i == 5:
			rhythm = [2, 2, -0.5, 3, 3]
		elif i == 7:
			rhythm = [3, 3, -0.5, 2, 2, 2]
		var cols := kit_rhythm(0.18, width - 0.18, rhythm)
		var total := 0.0
		for group: float in rhythm:
			total += absf(group)
		var step := (width - 0.36) / total
		var col := 0
		for group: float in rhythm:
			if group < 0.0:
				continue
			var u := cols[col]
			var half := step * group * 0.5 - 0.085
			var start := 7.8 if i == 5 else 0.25
			kit_curtain(u - half, u + half, _g + start, _g + 15.2, 1.35, 3.73,
					PARK_AVENUE_GLASS, spandrel, PARK_AVENUE_FRAME)
			col += 1
		if i == 5:
			kit_lobby(0.55, width - 0.55, 6.45, Color("#98836b"))
			kit_shade(0.35, width - 0.35, _g + 7.62, 1.04, PARK_AVENUE_WALL)
			kit_face(0.06)
			kit_letters("PARK ARCADE", width * 0.5, _g + 6.84, 0.58, Color("#f4dbb2"), M_LAMP)

	var north := crown[0].lerp(crown[2], 0.09)
	var south := crown[6].lerp(crown[4], 0.08)
	kit_aviation([Vector3(north.x, _g + 59.1, north.y), Vector3(south.x, _g + 59.1, south.y)], 0.55)
## docs/landmarks/specs/astoria.md. Three roof levels on the mapped wedge.
const ASTORIA_WALL := Color("#4c5861")
const ASTORIA_ACCENT := Color("#c8c4b7")
const ASTORIA_FRAME := Color("#252f37")
const ASTORIA_GLASS := Color("#455664")
const ASTORIA_BRONZE := Color("#a5885f")


func _build_astoria(site: Dictionary) -> void:
	var body := kit_ccw(_simplify(site["zone"][0], 0.32))
	_g = _ground_under(body)
	_mode = M_STONE
	kit_front(Vector2(-747.4, 90.9), Vector2(-659.7, 61.3))
	var foot := _g + 5.0
	var base := _ring_out(body, -0.75)
	var charcoal := Color("#333e46")
	var east_wall := Color("#626a71")
	var planted := Color("#748354")
	var dry_terrace := Color("#817861")
	var metal := Color("#737d84")
	var plant_deck := Color("#595e63")
	_prism(base, _g - 0.9, foot, charcoal, Color.TRANSPARENT)
	_strip(base, body, foot, charcoal, true)
	_collide(base)

	var cuts := PackedFloat32Array([-7.0, 39.6, 76.35, 98.0])
	var heights := PackedFloat32Array([37.3, 32.4, 28.2])
	var tiers: Array[PackedVector2Array] = []
	for i in heights.size():
		var slice := _lrect(Rect2(cuts[i], -2.0, cuts[i + 1] - cuts[i], 36.0))
		var part := kit_ccw(_largest(Geometry2D.intersect_polygons(body, slice)))
		tiers.append(part)
		var top := _g + heights[i]
		for k in part.size():
			var a := part[k]
			var b := part[(k + 1) % part.size()]
			var ua := _local(a).x
			var ub := _local(b).x
			# The shared face begins at the shorter neighbour's deck.
			if i > 0 and absf(ua - cuts[i]) < 0.02 and absf(ub - cuts[i]) < 0.02:
				continue
			var y0 := foot
			if i + 1 < heights.size() and absf(ua - cuts[i + 1]) < 0.02 and absf(ub - cuts[i + 1]) < 0.02:
				y0 = _g + heights[i + 1]
			_wall(a, b, y0, top, _out(part, a, b), east_wall if i == 2 else ASTORIA_WALL)
		_cap(part, top, dry_terrace if i == 0 else planted)

	var west_deck := _g + heights[0]
	var crown := _circle(_w(0.2, 5.15), 4.9, 16)
	var inner := _circle(_w(0.2, 5.15), 4.35, 16)
	_prism(crown, west_deck, _g + 40.2, metal.darkened(0.12), Color.TRANSPARENT)
	_prism(inner, west_deck, _g + 40.2, metal.darkened(0.26), Color.TRANSPARENT)
	_strip(inner, crown, _g + 40.2, metal)
	var west_plant := kit_ccw(_lpoly([[13.0, 2.5], [36.2, 2.5], [36.2, 25.9],
		[22.2, 27.9], [17.8, 26.2], [13.3, 22.1], [11.0, 17.4], [11.0, 5.0]]))
	_prism(west_plant, west_deck, _g + 39.15, metal, plant_deck)
	_parapet(west_plant, _g + 39.15, 1.65, metal)
	_lbox(21.0, 7.0, 8.0, 2.25, _g + 39.15, _g + 41.0, metal, M_STONE, metal.lightened(0.32))
	_lbox(21.7, 20.9, 5.1, 2.65, _g + 39.15, _g + 41.4, metal, M_STONE, metal.lightened(0.24))
	_lbox(30.7, 20.6, 4.4, 4.6, _g + 39.15, _g + 40.42, metal, M_STONE, dry_terrace)
	var middle_deck := _g + heights[1]
	_lbox(44.6, 9.0, 4.3, 4.8, middle_deck, _g + 34.5, metal, M_STONE, dry_terrace)
	var middle_plant := _rect(62.85, 11.1, 11.85, 9.55)
	_prism(middle_plant, middle_deck, _g + 34.25, metal, plant_deck)
	_parapet(middle_plant, _g + 34.25, 1.55, metal)
	_lbox(64.5, 6.2, 7.3, 2.15, _g + 34.25, _g + 35.65, metal, M_STONE, metal.lightened(0.33))
	_lbox(61.7, 15.3, 5.0, 2.65, _g + 34.25, _g + 35.45, metal, M_STONE, metal.lightened(0.25))
	_lbox(81.1, 8.0, 3.0, 5.3, _g + 28.2, _g + 28.28, planted, M_STONE, Color("#956f59"))
	_astoria_facades(tiers, base, crown)


func _astoria_facades(tiers: Array[PackedVector2Array], base: PackedVector2Array,
		crown: PackedVector2Array) -> void:
	# Brokla is split across the simplified ring's two west edges. The bow counts
	# from the recess around the nose, with each bay fitted to its own facet.
	var rhythms := [
		{1: [1, 1], 2: [1, 1, 1, 0.8], 3: [1], 4: [1.15, 1.1, 1, 1, 1, 1, 1],
			5: [1], 6: [1], 7: [1], 8: [1], 9: [1], 10: [1.2, 1, 1, 1, 1, 1, 1],
			11: [1, 1, 1, 1, 1, -0.6]},
		{0: [1, 1, 1, -1.2, 1, 1, 1, 1, 1, 0.8],
			2: [-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]},
		{0: [0.9, 1, 1, 1, -0.72, 1, 0.9], 2: [1, 1, 1, 1, 1, 1],
			3: [-0.45, 1, 1, 1.25, 0.9, 1, 1, 1, -0.45]},
	]
	for tier in tiers.size():
		var part := tiers[tier]
		for edge: int in rhythms[tier]:
			var a := part[edge]
			var b := part[(edge + 1) % part.size()]
			var width := kit_front_out(a, b, _out(part, a, b))
			if tier == 1 and edge == 0:
				kit_night("office_rows", 32.4)
				var service := kit_rhythm(0.28, width - 0.28, rhythms[tier][edge])
				kit_panes(service, [_g + 5.9, _g + 9.54, _g + 13.18, _g + 16.82,
					_g + 20.46, _g + 24.1, _g + 27.74], 2.46, 2.74, ASTORIA_GLASS)
				for u: float in service:
					kit_lesenes(u - 1.43, u - 1.43, _g + 5.4, _g + 31.9, 1, ASTORIA_ACCENT, 0.29)
			else:
				_astoria_elevation(width, rhythms[tier][edge], tier, tier == 0 and edge in [5, 6, 7, 8, 9])

	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("office_rows")
		var rhythm := [1, 1, -0.75, 1, 1, 1, 1, -0.75, 1, 1, 1]
		if width < 38.0:
			rhythm = [1, 1.12, 1, 1] if width > 16.0 else [1]
		var bays := kit_rhythm(0.22, width - 0.22, rhythm)
		var hw := minf((width - 0.6) / (2.0 * rhythm.size()) - 0.19, 2.12)
		for j in bays.size():
			var u := bays[j]
			if (i == 1 and j in [1, 2]) or (i in [7, 8, 9, 10, 11]) or (i == 6 and j == 2):
				kit_lobby(u - hw, u + hw, 3.77, Color("#ad9673"))
				kit_lesenes(u, u, _g + 0.1, _g + 3.97, 1, ASTORIA_FRAME, 0.09)
			else:
				kit_shopfront(u, _g + 0.16, _g + 3.71, hw, ASTORIA_FRAME, ASTORIA_GLASS, ASTORIA_WALL)
		kit_shade(0.07, width - 0.07, _g + 4.93, 0.38, ASTORIA_WALL)

	# Follow three facets of the roof drum so the letters sit against the metal.
	for i in [7, 8, 9]:
		var a := crown[i]
		var b := crown[i + 1]
		var width := kit_front_out(a, b, _out(crown, a, b))
		kit_letters({7: "RA", 8: "T", 9: "AS"}[i], width * 0.5, _g + 38.68, 1.0,
				Color("#f0dabc"), M_LAMP)


func _astoria_elevation(width: float, rhythm: Array, tier: int, rounded: bool) -> void:
	kit_night("office_rows", [37.3, 32.4, 28.2][tier])
	kit_flat(3.4)
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var unit := (width - 0.18) / total
	var bays := kit_rhythm(0.09, width - 0.09, rhythm)
	var bay := 0
	for weight: float in rhythm:
		if weight < 0.0:
			continue
		var u := bays[bay]
		bay += 1
		if tier == 0:
			var hw := unit * weight * (0.44 if rounded else 0.46)
			kit_curtain(u - hw, u + hw, _g + 5.45, _g + 36.88, 2.0 * hw,
					3.49, ASTORIA_GLASS, ASTORIA_GLASS.darkened(0.16), ASTORIA_FRAME)
			kit_face(0.071)
			kit_lesenes(u - hw, u - hw, _g + 5.45, _g + 36.88, 1, ASTORIA_ACCENT,
					0.11 if rounded else 0.30)
			kit_face(0.0)
		else:
			var hw := unit * weight * (0.38 if tier == 1 else 0.33)
			var rows := [5.9, 9.54, 13.18, 16.82, 20.46, 24.1, 27.74] if tier == 1 \
					else [5.9, 9.5, 13.1, 16.7, 20.3, 23.9]
			for y: float in rows:
				kit_casement(u, _g + y, 2.83, hw, ASTORIA_FRAME, ASTORIA_GLASS, Bars.NONE, false)
			kit_lesenes(u - hw - 0.13, u - hw - 0.13, _g + 5.43, _g + (31.89 if tier == 1 else 27.9),
					1, ASTORIA_ACCENT, 0.27 if tier == 1 else 0.56)
	var bands := [16.60, 27.48, 31.30] if tier == 0 else [13.05, 23.85]
	kit_face(0.102 if tier == 0 else 0.0)
	for y: float in bands:
		if tier == 0:
			kit_shade(0.04, width - 0.04, _g + y, 0.60, ASTORIA_BRONZE.darkened(0.48))
		else:
			# The joint passes under the finish strips at the storey line.
			kit_face(0.024)
			kit_shade(0.08, width - 0.08, _g + y - 0.09, 0.21, ASTORIA_FRAME)


## docs/landmarks/specs/centrum_jasna.md. Narrow office bar with a canted metal roof.
const JASNA_WALL := Color("#c8c0ad")
const JASNA_ACCENT := Color("#63727b")
const JASNA_FRAME := Color("#333c42")
const JASNA_GLASS := Color("#526873")


func _build_centrum_jasna(site: Dictionary) -> void:
	kit_front(Vector2(-881.4, -172.0), Vector2(-851.9, -104.9))
	var outline := kit_ccw(_simplify(site["zone"][0], 0.32))
	_g = _ground_under(outline)
	_mode = M_STONE
	var bar := kit_ccw(_lpoly([[-0.3, -2.13], [1.17, -17.0], [10.37, -16.63],
		[22.1, -15.74], [73.91, -13.82], [73.3, 0.0], [67.07, -0.01],
		[66.89, 2.65], [4.79, 3.52], [2.79, 3.09], [1.07, 1.78], [0.0, 0.0]]))
	var base := kit_ccw(_largest(Geometry2D.offset_polygon(bar, -1.85, Geometry2D.JOIN_MITER)))
	var stone := JASNA_WALL
	var glass_mass := Color("#596a75")
	var deck_colour := Color("#a7a094")
	var zinc := Color("#8995a0")
	var rooflight := Color("#40566a")
	var foot := _g + 5.2
	var deck := _g + 27.0
	_prism(base, _g - 0.85, foot, glass_mass.darkened(0.16), Color.TRANSPARENT)
	var soffit := Geometry2D.triangulate_polygon(bar)
	for i in range(0, soffit.size(), 3):
		var a := bar[soffit[i]]
		var b := bar[soffit[i + 1]]
		var c := bar[soffit[i + 2]]
		_tri(Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(c.x, foot, c.y),
				Vector3.DOWN, glass_mass, Vector2(-1.0, -1.0), Vector2(-1.0, -1.0),
				Vector2(-1.0, -1.0), -1.0)
	for i in bar.size():
		var a := bar[i]
		var b := bar[(i + 1) % bar.size()]
		_wall(a, b, foot, deck, _out(bar, a, b), glass_mass if a.distance_to(b) > 45.0 else stone)
	_cap(bar, deck, deck_colour)
	_parapet(bar, deck, 0.45, stone)
	_collide(base)
	var stair := kit_ccw(_lpoly([[2.6, -23.4], [10.55, -23.1], [10.31, -16.35], [2.12, -16.72]]))
	_prism(stair, _g - 0.85, _g + 24.5, glass_mass, Color("#626970"))
	_collide(stair)

	var shoulders := _rect(38.5, -8.9, 30.5, 5.4)
	_frustum(_rect(38.5, -8.9, 30.5, 5.95), deck, shoulders, _g + 29.75, zinc)
	_frustum(shoulders, _g + 29.75, _rect(38.5, -7.6, 30.5, 3.05), _g + 32.0, zinc, zinc)
	# Broad rooflight and solar surfaces read as roof colours at driving zoom.
	var p := _w(18.5, -14.1)
	var q := _w(59.5, -14.1)
	var r := _w(59.5, -10.85)
	var s := _w(18.5, -10.85)
	var low := _g + 29.93
	var high := _g + 31.93
	_quad(Vector3(p.x, low, p.y), Vector3(q.x, low, q.y), Vector3(r.x, high, r.y),
			Vector3(s.x, high, s.y), Vector3(-_b.x * 2.0, 3.25, -_b.y * 2.0).normalized(), rooflight)
	p = _w(72.98, -12.0)
	q = _w(72.98, -1.55)
	r = _w(69.18, -1.55)
	s = _w(69.18, -12.0)
	_quad(Vector3(p.x, deck + 0.05, p.y), Vector3(q.x, deck + 0.05, q.y),
			Vector3(r.x, deck + 1.95, r.y), Vector3(s.x, deck + 1.95, s.y),
			Vector3(_a.x, 2.0, _a.y).normalized(), Color("#43617d"))
	# Preserve the named elevation edges in the original local frame.
	var north := _lpoly([[-0.3, -2.13], [1.17, -17.0], [0.0, 0.0], [1.07, 1.78],
		[2.79, 3.09], [4.79, 3.52], [66.89, 2.65]])
	var south := _lpoly([[66.89, 2.65], [67.07, -0.01], [73.3, 0.0], [73.91, -13.82]])
	_jasna_facades(bar, base, stair, north, south)


func _jasna_facades(bar: PackedVector2Array, base: PackedVector2Array, stair: PackedVector2Array,
		north: PackedVector2Array, south: PackedVector2Array) -> void:
	var office_rows := [_g + 6.38, _g + 10.08, _g + 13.78, _g + 17.48, _g + 21.18]
	var letter_colour := Color("#cadeff")
	var north_faces := [[north[0], north[1], [-0.5, 1, 1, 1, 1, 1, 1, -0.45]],
		[north[2], north[0], [1]], [north[3], north[2], [1]],
		[north[4], north[3], [0.9]], [north[5], north[4], [0.9]]]
	for edge: int in north_faces.size():
		var face: Array = north_faces[edge]
		var width := kit_front_out(face[0], face[1], _out(bar, face[0], face[1]))
		kit_night("office_rows", 27.0)
		kit_flat(2.01)
		var bays := kit_rhythm(0.16, width - 0.16, face[2])
		var hw := 0.56 if edge == 0 else 0.46
		kit_casements(bays, office_rows, 2.15, hw, JASNA_FRAME, JASNA_GLASS, Bars.NONE, false)
		kit_panes(bays, [_g + 24.35], 2.0 * hw * 0.83, 1.21, JASNA_GLASS)
		for u: float in bays:
			for y: float in office_rows:
				kit_edge_line(Vector2(u - hw + 0.04, y + 0.14), Vector2(u - hw + 0.04, y + 1.98),
						Color("#ae8b63"), 0.07)
		if edge == 0:
			kit_letters("JASNA", width * 0.52, _g + 26.15, 0.74, letter_colour, M_LAMP)
		else:
			kit_crown_band(_g + 26.4, _g + 26.68, letter_colour, 0.05, width - 0.05, true)

	var width := kit_front_out(north[6], north[5], _out(bar, north[6], north[5]))
	kit_night("office_rows", 27.0)
	kit_flat(3.45)
	# The long glass wall has seventeen groups and blind ends under the parapet.
	var bays := kit_rhythm(0.35, width - 0.35,
			[-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6])
	var step := bays[1] - bays[0]
	for y: float in office_rows:
		kit_ribbon(bays[0] - step * 0.5, bays[-1] + step * 0.5, y, 2.67, step, JASNA_FRAME, JASNA_GLASS)
	kit_ribbon(bays[0] - step * 0.5, bays[-1] + step * 0.5, _g + 24.94, 1.08,
			step, JASNA_FRAME, JASNA_GLASS.darkened(0.11))
	kit_face(0.071)
	kit_lesenes(bays[0] - step * 0.5 - 0.10, bays[-1] + step * 0.5 + 0.10,
			_g + 5.25, _g + 26.25, 18, JASNA_ACCENT, 0.2)
	kit_face(0.0)
	kit_letters("JASNA", 3.65 if _o.distance_to(north[5]) < 1.0 else width - 3.65,
			_g + 26.15, 0.74, letter_colour, M_LAMP)

	width = kit_front_out(south[3], south[2], _out(bar, south[3], south[2]))
	kit_night("office_rows", 27.0)
	bays = kit_rhythm(0.3, width - 0.3, [-1.15, 1, 1, 1, 1, 1, -0.85])
	step = bays[1] - bays[0]
	kit_curtain(bays[0] - step * 0.5, bays[-1] + step * 0.5, _g + 5.8, _g + 24.15,
			step, 3.7, JASNA_GLASS.darkened(0.12), JASNA_FRAME, JASNA_ACCENT)
	kit_panes(bays, [_g + 24.53], 1.13, 1.29, JASNA_GLASS)

	width = kit_front_out(south[2], south[1], _out(bar, south[2], south[1]))
	kit_night("office_rows", 27.0)
	var balcony := kit_rhythm(0.45, width - 0.45, [1, -0.76])[0]
	kit_panes([balcony], office_rows, 1.4, 2.18, JASNA_GLASS)
	for y: float in office_rows.slice(1):
		kit_balcony_run(balcony - 0.98, balcony + 0.98, y - 0.18, Rail.SCREEN, JASNA_FRAME, JASNA_ACCENT, 0.42)

	for ring: PackedVector2Array in [base, stair, bar]:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			width = a.distance_to(b)
			if ring == base and width > 1.3:
				kit_front_out(a, b, out)
				kit_night("office_rows")
				if width < 16.0:
					kit_lobby(0.25, width - 0.25, 4.1, Color("#a89a82"))
					kit_lesenes(0.36, width - 0.36, _g + 0.1, _g + 4.25,
							maxi(2, roundi(width / 1.35)), JASNA_FRAME, 0.10)
				else:
					kit_ribbon(0.45, width - 0.45, _g + 0.68, 3.6, 2.8, JASNA_FRAME, JASNA_GLASS)
				kit_shade(0.12, width - 0.12, _g + 5.11, 0.55, JASNA_FRAME)
			elif ring == stair and (a + b).distance_to(north[1] * 2.0) > 11.0:
				kit_front_out(a, b, out)
				kit_night("office_rows", 24.5)
				kit_curtain(width * 0.13, width * 0.84, _g + 2.6, _g + 24.0,
						1.45, 3.7, JASNA_GLASS.darkened(0.22), JASNA_FRAME, JASNA_ACCENT)
			elif ring == bar and out.x > 0.76 and width > 45.0:
				kit_front_out(a, b, out)
				kit_night("office_rows", 27.0)
				var court_bays := _spread(1.7, width - 1.7, 15)
				kit_panes(court_bays, office_rows + [_g + 24.43], 1.2, 1.48, JASNA_GLASS.darkened(0.12))
# --- Row 209: two separate outlines around the city centre -------------------------------

const LILPOP_WALL := Color("#b8ad9b")
const LILPOP_DECK := Color("#53555b")
const LILPOP_ACCENT := Color("#6d5646")
const LILPOP_FRAME := Color("#e8ddc9")
const LILPOP_GLASS := Color("#656d73")
const WARECKA_WALL := Color("#d4c8b1")
const WARECKA_ROOF := Color("#a2a09a")
const WARECKA_TERRACE := Color("#8f6759")
const WARECKA_FRAME := Color("#4f5550")
const WARECKA_GLASS := Color("#68757b")


func _build_lilpopow_warecka(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(raw, 0.65))
	_g = _ground_under(raw)
	_mode = M_STONE
	var eave := _g + 23.6
	_prism(ring, _g - 0.85, eave, LILPOP_WALL, LILPOP_DECK)
	_collide(ring)

	# The dark deck surrounds two distinct light zinc covers over the interior of the wedge.
	kit_front(Vector2(-668.5, 185.8), Vector2(-637.5, 176.2))
	var long_eaves := _lpoly([[3.0, -18.4], [12.6, -15.4], [14.8, -9.1], [2.4, -5.9]])
	var long_ridge := _lpoly([[6.3, -14.8], [10.8, -13.7], [11.4, -12.4], [6.2, -12.1]])
	_frustum(long_eaves, eave, long_ridge, eave + 3.1, Color("#9ea9b3"), Color("#bbc3c8"))
	_hip(18.5, -10.05, 3.85, 3.45, eave, 2.6, Color("#a9adb0"))
	_lilpop_street(ring, 0, [1, 1, 1, 1, 1.2, 1, 1, 1, 1], 2)
	_lilpop_street(ring, 3, [1, 1, 1, 1, 1, 1.2, 1, 1, 1], 6)
	var nose := kit_front_out(ring[4], ring[0], _out(ring, ring[4], ring[0]))
	kit_flat(0.0)
	kit_night("public_dark")
	var middle := kit_rhythm(0.1, nose - 0.1, [1.2])[0]
	for sill: float in [5.65, 9.30, 12.95, 16.55, 20.10]:
		kit_tenement_window(middle, _g + sill, 2.05, 0.65, LILPOP_FRAME, LILPOP_WALL.lightened(0.36),
				Head.LINTEL, LILPOP_GLASS, Bars.MULLION)
		kit_balcony_run(middle - 1.13, middle + 1.13, _g + sill - 0.19, Rail.SCREEN,
				LILPOP_ACCENT, LILPOP_WALL, 0.78, LILPOP_WALL)
	kit_gateway(middle, _g + 0.15, 3.12, 0.86, LILPOP_ACCENT, false)
	kit_ledge(0.06, nose - 0.06, _g + 22.99, 0.36, LILPOP_WALL.lightened(0.26), 0.23)
	var rear := kit_front_out(ring[1], ring[2], _out(ring, ring[1], ring[2]))
	kit_panes([rear * 0.69, rear * 0.78], [_g + 16.2, _g + 19.5], 0.51, 0.77,
			LILPOP_WALL.darkened(0.36), 0.06, false)


func _lilpop_street(ring: PackedVector2Array, edge: int, rhythm: Array, gate: int) -> void:
	var a := ring[edge]
	var b := ring[edge + 1]
	var width := kit_front_out(a, b, _out(ring, a, b))
	# Pass the real sill heights to public_dark so the vacant upper floors stay dark.
	kit_flat(0.0)
	kit_night("public_dark")
	var bays := kit_rhythm(0.45, width - 0.45, rhythm)
	var surround := LILPOP_WALL.lightened(0.38)
	for i in bays.size():
		var u := bays[i]
		kit_tenement_window(u, _g + 5.65, 2.25, 0.66, LILPOP_FRAME, surround,
				Head.HOOD, LILPOP_GLASS, Bars.TEE)
		kit_casements([u], [_g + 9.30, _g + 12.95, _g + 16.55], 2.10, 0.62,
				LILPOP_FRAME, LILPOP_GLASS, Bars.CROSS)
		kit_tenement_window(u, _g + 20.10, 1.78, 0.60, LILPOP_FRAME, surround,
				Head.NONE, LILPOP_GLASS, Bars.MULLION)
		if i == gate:
			kit_gateway(u, _g + 0.12, 3.08, 0.94, surround)
		elif i != 0 and i != bays.size() - 1:
			kit_lesenes(u - 1.03, u + 1.03, _g + 0.4, _g + 3.28, 2, LILPOP_ACCENT, 0.15)
			kit_panes([u], [_g + 0.45], 1.94, 2.78, LILPOP_GLASS.darkened(0.16), 0.055, false)
			kit_ledge(u - 1.13, u + 1.13, _g + 3.28, 0.17, surround, 0.12)
			kit_face(0.06)
			kit_lesenes(u - 0.1, u + 0.1, _g + 0.45, _g + 3.25, 1, LILPOP_ACCENT, 0.065)
			kit_face(0.0)
	kit_ledge(0.08, width - 0.08, _g + 0.02, 0.30, LILPOP_ACCENT, 0.09)
	kit_ledge(0.08, width - 0.08, _g + 4.79, 0.33, surround, 0.15)
	kit_shade(0.08, width - 0.08, _g + 22.99, 0.29, LILPOP_WALL)
	kit_ledge(0.08, width - 0.08, _g + 22.99, 0.36, LILPOP_WALL.lightened(0.26), 0.23)


func _build_rezydencja_warecka(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_front(Vector2(-585.1, -33.0), Vector2(-556.9, -42.6))
	var podium := kit_ccw(raw)
	var terrace := _g + 6.4
	var cornice := _g + 25.6
	var roof := _g + 28.8
	_prism(podium, _g - 0.85, terrace, WARECKA_WALL.darkened(0.10), Color("#5d6061"))
	_collide(podium)

	var block := _lpoly([[0.40, -5.10], [5.55, -5.10], [5.55, -4.40], [23.0, -4.40],
			[23.0, -6.0], [29.15, -6.0], [29.15, -20.8], [22.4, -20.8],
			[22.4, -22.4], [0.40, -22.4]])
	_prism(kit_ccw(block), terrace, cornice, WARECKA_WALL, WARECKA_TERRACE)
	var attic := _lpoly([[1.65, -6.85], [22.25, -6.85], [22.25, -8.30], [27.7, -8.30],
			[27.7, -20.40], [21.45, -20.40], [21.45, -21.85], [1.65, -21.85]])
	_prism(kit_ccw(attic), cornice, roof, WARECKA_WALL, WARECKA_ROOF)
	_lbox(5.2, -19.0, 1.65, 1.20, roof, roof + 0.65, Color("#aaa8a1"))
	_lbox(24.4, -17.9, 2.35, 1.35, roof, roof + 1.20, Color("#999992"))
	_warecka_terrace_front()
	_warecka_return(block, attic, raw)
	var north_width := kit_front_out(block[8], block[9], _out(block, block[8], block[9]))
	kit_night("flats_warm")
	kit_flat(6.0)
	kit_panes(_spread(0.45, north_width - 0.45, 5),
			[_g + 7.38, _g + 10.58, _g + 13.78, _g + 16.98, _g + 20.18, _g + 23.38],
			1.23, 1.69, WARECKA_GLASS)


func _warecka_terrace_front() -> void:
	# One street rhythm crosses the three faces of the stepped south elevation.
	kit_night("flats_warm")
	kit_flat(6.0)
	var rhythm := [1, 1.25, 1, 1.25, 1, 1.25, -0.55]
	var bays := kit_rhythm(1.35, 28.2, rhythm)
	for i in bays.size():
		var u := bays[i]
		kit_face(-5.10 if u < 5.55 else (-6.0 if u > 23.0 else -4.40))
		for row in 6:
			var sill := _g + 7.40 + 3.20 * row
			if i in [1, 3] and row in [1, 2, 3, 4]:
				kit_loggia(u, sill - 0.43, 2.25, 0.94, Rail.SCREEN,
						WARECKA_FRAME, WARECKA_WALL, WARECKA_GLASS)
			else:
				kit_casement(u, sill, 1.82, 0.76, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
				if i in [0, 5] and row in [0, 1, 2, 3, 4]:
					kit_balcony_run(u - 0.98, u + 0.98, sill - 0.38, Rail.SCREEN, WARECKA_FRAME,
							WARECKA_WALL, 0.48, WARECKA_WALL)
		kit_face(-6.85 if u < 22.25 else -8.30)
		kit_casement(u, _g + 26.00, 1.77, 0.69, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
	kit_face(0.0)
	kit_shade(0.1, 29.6, _g + 6.36, 0.28, WARECKA_WALL)
	for i in bays.size():
		var u := bays[i]
		kit_casement(u, _g + 3.89, 1.49, 0.63, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
		if i in [0, 1, 4, 5]:
			kit_casement(u, _g + 0.95, 1.48, 0.58, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
	kit_ledge(0.14, 29.62, _g + 3.39, 0.14, WARECKA_TERRACE, 0.10)


func _warecka_return(block: PackedVector2Array, attic: PackedVector2Array, podium: PackedVector2Array) -> void:
	var rhythm := [1.1, 1, -0.7, 1.25, 1]
	var width := kit_front_out(block[5], block[6], _out(block, block[5], block[6]))
	kit_night("flats_warm")
	kit_flat(6.0)
	var bays := kit_rhythm(0.62, width - 0.62, rhythm)
	for i in bays.size():
		var u := bays[i]
		for row in 6:
			var sill := _g + 7.40 + 3.20 * row
			kit_casement(u, sill, 1.82, 0.59, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
			if i == 3:
				kit_balcony_run(u - 0.93, u + 0.93, sill - 0.36, Rail.SCREEN, WARECKA_FRAME,
						WARECKA_WALL, 0.53, WARECKA_WALL)
	var stair := lerpf(0.62, width - 0.62, 2.45 / 5.05)
	kit_stair_strip(stair, _g + 7.12, _g + 24.86, 0.36, WARECKA_FRAME, Color("#a1a9a4"), 3.2)
	kit_shade(0.12, width - 0.12, _g + 25.51, 0.22, WARECKA_WALL)
	width = kit_front_out(attic[3], attic[4], _out(attic, attic[3], attic[4]))
	kit_night("flats_warm")
	kit_flat(6.0)
	kit_casements(kit_rhythm(0.50, width - 0.50, rhythm), [_g + 26.00], 1.77, 0.60,
			WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)

	width = kit_front_out(podium[3], podium[4], _out(podium, podium[3], podium[4]))
	kit_night("flats_warm")
	kit_flat(6.0)
	bays = kit_rhythm(0.8, width - 0.8, rhythm)
	for i in bays.size():
		var u := bays[i]
		kit_casement(u, _g + 3.87, 1.56, 0.63, WARECKA_FRAME, WARECKA_GLASS, Bars.MULLION)
		if i == 0:
			kit_gateway(u, _g + 0.10, 2.45, 1.11, WARECKA_FRAME, false)
		elif i == 2:
			kit_lesenes(u - 0.96, u + 0.96, _g + 0.10, _g + 2.95, 2, WARECKA_FRAME, 0.21)
			kit_lobby(u - 0.83, u + 0.83, 2.91, Color("#bda68a"))
		else:
			kit_shopfront(u, _g + 0.14, _g + 2.79, 0.96, WARECKA_FRAME, WARECKA_GLASS, WARECKA_TERRACE)
	kit_shade(0.1, width - 0.1, _g + 6.36, 0.28, WARECKA_WALL)


# --- Warsaw Towers, Sienna 39 (docs/landmarks/specs/warsaw_towers.md) -------------------------

const WARSAW_TOWERS_ORIGIN := Vector2(-1535.3, 241.0)
const WARSAW_TOWERS_AXIS := Vector2(0.940, -0.342)
const WARSAW_TOWERS_WALL := Color("#c5ced3")
const WARSAW_TOWERS_BRICK := Color("#997b70")
const WARSAW_TOWERS_ROOF := Color("#4a515b")
const WARSAW_TOWERS_HIP := Color("#9eafb9")
const WARSAW_TOWERS_FRAME := Color("#4d626d")
const WARSAW_TOWERS_GLASS := Color("#7794a5")
const WARSAW_TOWERS_LONG_BAYS := [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1]
const WARSAW_TOWERS_PODIUM := 18.5
const WARSAW_TOWERS_TRANSFER := 25.9
const WARSAW_TOWERS_SHAFT := 57.5


func _build_warsaw_towers() -> void:
	_mode = M_STONE
	kit_front(WARSAW_TOWERS_ORIGIN, WARSAW_TOWERS_ORIGIN + WARSAW_TOWERS_AXIS)
	var podium := _lrect(Rect2(0.0, 0.25, 49.85, 50.6))
	var annex := _lrect(Rect2(-7.15, 33.65, 7.21, 17.12))
	# The west annex drops to the yard. Set the podium datum from its own footprint.
	var annex_grade := _ground_under(annex)
	_g = _ground_under(podium)
	_prism(podium, _g - 0.9, _g + WARSAW_TOWERS_PODIUM, WARSAW_TOWERS_BRICK, WARSAW_TOWERS_ROOF)
	_prism(annex, annex_grade - 0.9, annex_grade + 4.3, WARSAW_TOWERS_BRICK.darkened(0.16), WARSAW_TOWERS_ROOF)
	_collide(podium)
	_collide(annex)

	# The west wings rise above an open terrace. The recessed core carries the shaft.
	var wings := _lpoly([[0.2, 0.5], [40.8, 0.65], [42.7, 13.0], [43.4, 25.6],
		[42.8, 39.2], [40.9, 50.6], [0.2, 50.6], [0.2, 37.0], [25.5, 37.0],
		[25.5, 17.3], [0.2, 17.3]])
	_prism(wings, _g + WARSAW_TOWERS_PODIUM, _g + 28.2, WARSAW_TOWERS_WALL.darkened(0.12), WARSAW_TOWERS_ROOF)
	for support: Vector2 in [Vector2(46.0, 8.0), Vector2(47.3, 15.3), Vector2(48.4, 23.3),
			Vector2(48.4, 31.6), Vector2(48.1, 39.4), Vector2(46.9, 47.0)]:
		_lbox(support.x, support.y, 0.32, 0.32, _g + WARSAW_TOWERS_PODIUM,
				_g + WARSAW_TOWERS_TRANSFER, WARSAW_TOWERS_WALL.darkened(0.27))

	var shaft := _lpoly([[28.2, -3.7], [33.4, -0.1], [39.8, 0.0], [44.5, -2.7],
		[47.7, 7.5], [49.2, 16.5], [49.7, 25.7], [49.3, 35.5], [47.9, 44.6],
		[44.7, 55.3], [39.3, 52.1], [33.1, 52.0], [28.2, 55.0], [25.4, 45.9],
		[23.5, 36.2], [22.9, 25.6], [23.5, 15.0], [25.5, 5.0]])
	_prism(shaft, _g + WARSAW_TOWERS_TRANSFER, _g + WARSAW_TOWERS_SHAFT, WARSAW_TOWERS_WALL, WARSAW_TOWERS_ROOF)
	_soffit(shaft, _g + WARSAW_TOWERS_TRANSFER, WARSAW_TOWERS_WALL.darkened(0.31))
	_warsaw_towers_roofs()
	var north_beacon := _w(37.0, 3.4)
	var south_beacon := _w(37.0, 48.1)
	kit_aviation([Vector3(north_beacon.x, _g + 62.3, north_beacon.y),
			Vector3(south_beacon.x, _g + 62.3, south_beacon.y)], 0.42)
	_warsaw_towers_facades(podium, wings, shaft)


## Inset crown, pitched skylights and the roof volumes above all three decks.
func _warsaw_towers_roofs() -> void:
	var crown := _lpoly([[30.0, 1.0], [43.0, 1.3], [45.0, 9.0], [47.1, 19.5],
		[47.3, 28.0], [46.9, 38.5], [44.3, 49.9], [29.9, 49.9], [27.1, 41.8],
		[25.4, 31.0], [25.4, 21.0], [27.2, 9.5]])
	_prism(crown, _g + WARSAW_TOWERS_SHAFT, _g + 61.0, WARSAW_TOWERS_ROOF, WARSAW_TOWERS_ROOF)
	var terrace := _lpoly([[44.0, 2.0], [47.0, 8.0], [49.0, 18.0], [49.3, 26.5],
		[48.9, 35.5], [47.4, 44.5], [45.1, 51.8], [44.4, 49.7], [46.9, 38.5],
		[47.5, 28.0], [47.3, 19.5], [45.2, 8.8], [43.2, 2.0]])
	_cap(terrace, _g + WARSAW_TOWERS_SHAFT + 0.04, Color("#a99d8c"))
	_frustum(_rect(36.6, 25.8, 8.0, 19.1), _g + 61.0,
			_rect(36.6, 25.8, 4.8, 17.1), _g + 65.2, WARSAW_TOWERS_HIP, WARSAW_TOWERS_HIP.lightened(0.08))
	for v: float in [3.4, 48.1]:
		_lbox(37.0, v, 3.4, 1.65, _g + 61.0, _g + 62.3, WARSAW_TOWERS_ROOF.lightened(0.17))
	for v: float in [10.0, 43.1]:
		_lbox(7.2, v, 5.05, 4.1, _g + 28.2, _g + 30.3, WARSAW_TOWERS_WALL.darkened(0.20))
		_frustum(_rect(7.2, v, 5.05, 4.1), _g + 30.3,
				_rect(7.2, v, 3.1, 2.65), _g + 33.4, WARSAW_TOWERS_HIP, WARSAW_TOWERS_HIP.lightened(0.08))
	for v: float in [3.45, 49.08]:
		_lbox(6.5, v, 2.0, 1.1, _g + 28.2, _g + 29.5, WARSAW_TOWERS_ROOF.lightened(0.15))
	_lbox(8.0, 26.8, 5.4, 1.75, _g + WARSAW_TOWERS_PODIUM, _g + 19.05, WARSAW_TOWERS_HIP.darkened(0.27))


## The two bows run in different directions around the ring. Partition the eleven groups
## at chord ends so every pane hugs its wall and the narrow bays frame the broad centre.
func _warsaw_towers_facades(podium: PackedVector2Array, wings: PackedVector2Array,
		shaft: PackedVector2Array) -> void:
	var shaft_rows := [27.0, 30.75, 34.5, 38.25, 42.0, 45.75, 49.5, 53.25]
	for face: Array in [
		[3, [2, 2, 2, 2, 2, 1], WARSAW_TOWERS_GLASS],
		[12, [2, 2, 2, 2, 3], WARSAW_TOWERS_GLASS.darkened(0.16)],
	]:
		var edge: int = face[0]
		var from := 0
		for groups: int in face[1]:
			_warsaw_towers_bands(shaft, edge, WARSAW_TOWERS_LONG_BAYS.slice(from, from + groups),
					shaft_rows, 2.15, face[2], face[0] == 3)
			edge += 1
			from += groups
	for edge: int in [1, 10]:
		var a := shaft[edge]
		var b := shaft[edge + 1]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_night("office_rows", WARSAW_TOWERS_SHAFT)
		kit_curtain(0.31, width - 0.31, _g + 26.7, _g + 55.6, 1.45, 3.75,
				WARSAW_TOWERS_GLASS.darkened(0.26), WARSAW_TOWERS_FRAME.darkened(0.18), WARSAW_TOWERS_WALL)
	for edge: int in [3, 4, 5, 6, 7, 8]:
		var a := shaft[edge]
		var b := shaft[edge + 1]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_shade(0.14, width - 0.14, _g + WARSAW_TOWERS_TRANSFER + 0.43, 0.28, WARSAW_TOWERS_FRAME)
	for edge: int in [0, 2, 6, 8, 10]:
		var rhythm := [-1, 1, 2, 2, 2, 1, -1]
		var rows := [19.85, 22.95, 26.05]
		_warsaw_towers_bands(wings, edge, rhythm, rows, 1.24, WARSAW_TOWERS_GLASS.darkened(0.12))
	var podium_rows := [4.65, 8.0, 11.35, 14.7]
	var podium_faces := [[1, 1, 2, 2, -1, 2, 1], WARSAW_TOWERS_LONG_BAYS,
			[1, 2, 2, -1, 2, 1, 1], [-1, 2, 2, 2, 2, 2, 2, 2, 2, 2, -1]]
	for edge in podium.size():
		_warsaw_towers_bands(podium, edge, podium_faces[edge], podium_rows, 1.70, WARSAW_TOWERS_GLASS, edge == 1)

	var east_width := kit_front_out(podium[1], podium[2], _out(podium, podium[1], podium[2]))
	kit_night("office_rows", WARSAW_TOWERS_PODIUM)
	for u: float in kit_rhythm(0.8, east_width - 0.8, [1, 2, 2, -1, 2, 2]):
		kit_shopfront(u, _g + 0.22, _g + 2.98, 2.0, WARSAW_TOWERS_FRAME,
				WARSAW_TOWERS_GLASS, WARSAW_TOWERS_BRICK)

	var front := kit_front_out(podium[0], podium[1], _out(podium, podium[0], podium[1]))
	kit_night("office_rows", WARSAW_TOWERS_PODIUM)
	for u: float in kit_rhythm(0.9, front - 0.9, [1, 1, 2, 2, -1, 2, 1]):
		if u < front * 0.46 or u > front * 0.61:
			kit_shopfront(u, _g + 0.22, _g + 2.98, 1.65, WARSAW_TOWERS_FRAME,
					WARSAW_TOWERS_GLASS, WARSAW_TOWERS_BRICK)
	kit_lobby(front * 0.46, front * 0.61, 3.3, Color("#918273"))
	kit_canopy(front * 0.535, _g + 3.66, front * 0.095, 1.15, WARSAW_TOWERS_FRAME, WARSAW_TOWERS_BRICK)
	kit_face(0.13)
	kit_lesenes(front * 0.465, front * 0.605, _g + 0.17, _g + 3.35, 5, WARSAW_TOWERS_FRAME, 0.11)


## Build each office band out of one continuous frame and grouped panes. The opaque
## corners and intermediate mullions stay in the same surface as the shaft.
func _warsaw_towers_bands(ring: PackedVector2Array, edge: int, rhythm: Array,
		rows: Array, height: float, glass: Color, divide_wide := false) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", WARSAW_TOWERS_SHAFT)
	var groups: Array = rhythm.duplicate()
	if not _o.is_equal_approx(a):
		groups.reverse()
	var total := 0.0
	for group: int in groups:
		total += absf(group)
	var margin := 0.18
	var module := (width - 2.0 * margin) / total
	var centres := kit_rhythm(margin, width - margin, groups)
	var sills: Array[float] = []
	var frame := WARSAW_TOWERS_FRAME
	if rows[0] > WARSAW_TOWERS_TRANSFER:
		frame = frame.lerp(WARSAW_TOWERS_WALL, 0.32)
	for row: float in rows:
		var y := _g + row
		sills.append(y)
		_kquad(margin, width - margin, y - 0.14, y + height + 0.12, 0.035, frame)
	var index := 0
	for group: int in groups:
		if group < 0:
			continue
		var u := centres[index]
		var panes := group if divide_wide else 1
		var span := group * module / panes
		var columns: Array[float] = []
		for k in panes:
			columns.append(u + (float(k) + 0.5 - float(panes) * 0.5) * span)
		kit_panes(columns, sills, span - 0.13, height, glass, 0.065)
		index += 1


# --- Memorials on the western edge of the escarpment (row 213) ----------------------------------

const SOLIDARITY_MEMORIAL_AT := Vector2(-274.63, -333.08)
const SOLIDARITY_MEMORIAL_AXIS := Vector2(0.805, 0.593)
const SPEECH_MEMORIAL_AT := Vector2(-270.2, 399.5)
const SPEECH_MEMORIAL_AXIS := Vector2(0.846, -0.533)
const SPEECH_MEMORIAL_LENGTH := 83.0
const SPEECH_MEMORIAL_DRIFT := -4.4


func _find_kopernika_mysia_memorials() -> void:
	kit_front(SOLIDARITY_MEMORIAL_AT, SOLIDARITY_MEMORIAL_AT + SOLIDARITY_MEMORIAL_AXIS)
	_add_site("pomnik_solidarnosci", [_rect(0.65, 0.0, 5.25, 2.9)])
	kit_front(SPEECH_MEMORIAL_AT, SPEECH_MEMORIAL_AT + SPEECH_MEMORIAL_AXIS)
	var band := _lpoly([[0.0, -1.02], [SPEECH_MEMORIAL_LENGTH, SPEECH_MEMORIAL_DRIFT - 1.02],
		[SPEECH_MEMORIAL_LENGTH, SPEECH_MEMORIAL_DRIFT + 1.02], [0.0, 1.02]])
	_add_site("memorial_wolnego_slowa", [_rect(0.0, 0.0, 4.8, 3.2), band])


## Profile: public_dark. A weathered steel silhouette crosses one end of the concrete.
func _build_pomnik_solidarnosci() -> void:
	kit_front(SOLIDARITY_MEMORIAL_AT, SOLIDARITY_MEMORIAL_AT + SOLIDARITY_MEMORIAL_AXIS)
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	kit_night("public_dark")
	var concrete := Color("#ada9a1")
	var steel := Color("#895238")
	_lbox(-0.35, 0.0, 4.0, 0.60, _g - 0.25, _g + 1.45, concrete)
	_lbox(-0.78, -0.64, 1.72, 0.12, _g - 0.10, _g + 1.23, Color("#77756f"))
	_collide_span(_rect(-0.35, 0.0, 4.0, 0.60), _g - 0.25, _g + 1.45)
	var crossing := _w(2.45, 0.0)
	var inscription_face := _w(-1.28, 0.63)
	kit_front(inscription_face - _a * 2.0, inscription_face + _a * 2.0)
	for group: float in [0.95, 2.88]:
		for line in 4:
			var half := 0.68 - (0.27 if line == 3 else 0.0)
			var y := _g + 0.87 - line * 0.11
			_kquad(group - half, group + half, y, y + 0.026, 0.0, Color("#676560"))
	kit_front(crossing, crossing + SOLIDARITY_MEMORIAL_AXIS.rotated(-0.71))
	# Approximate the ascending steel's envelope with open gaps and a raised flag corner.
	_lbox(0.0, 0.0, 2.26, 0.18, _g + 1.07, _g + 1.40, steel.darkened(0.09))
	for rise: Vector3 in [Vector3(-1.94, 0.26, 0.62), Vector3(-1.37, 0.24, 0.52),
			Vector3(-0.84, 0.24, 0.81), Vector3(-0.30, 0.23, 0.68), Vector3(0.20, 0.20, 0.89),
			Vector3(0.66, 0.21, 0.79), Vector3(1.18, 0.25, 1.12), Vector3(1.82, 0.31, 1.36)]:
		_frustum(_rect(rise.x, 0.0, rise.y, 0.11), _g + 1.36,
				_rect(rise.x + 0.10, 0.0, rise.y * 0.85, 0.10),
				_g + 1.36 + rise.z, steel, steel.lightened(0.08))
	_lbox(2.16, 0.0, 0.06, 0.056, _g + 2.52, _g + 2.80, steel)
	_lbox(1.99, 0.0, 0.17, 0.025, _g + 2.70, _g + 2.79, steel.lightened(0.07))


## Profile: public_dark. The flat band follows the pavement and ends as a single raised sheet.
func _build_memorial_wolnego_slowa() -> void:
	kit_front(SPEECH_MEMORIAL_AT, SPEECH_MEMORIAL_AT + SPEECH_MEMORIAL_AXIS)
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	kit_night("public_dark")
	var paving := Color("#45484a")
	var steel := Color("#353a40")
	# The flush band shares roof-grid cells with Liberty Corner. Pick the raised end.
	var card := _id
	_id = 0
	for i in 16:
		var t0 := float(i) / 16.0
		var t1 := float(i + 1) / 16.0
		var u0 := SPEECH_MEMORIAL_LENGTH * t0
		var u1 := SPEECH_MEMORIAL_LENGTH * t1
		var v0 := SPEECH_MEMORIAL_DRIFT * t0
		var v1 := SPEECH_MEMORIAL_DRIFT * t1
		var p0 := _w(u0, v0)
		var p1 := _w(u1, v1)
		var y0: float = map.terrain_height(p0.x, p0.y) + 0.06
		var y1: float = map.terrain_height(p1.x, p1.y) + 0.06
		_speech_strip_face(u0, u1, y0, y1, 0.95, 0.95, paving, v0, v1)
		# A shallow longitudinal stroke in the black concrete, following the same grade.
		_speech_strip_face(u0, u1, y0 + 0.027, y1 + 0.027, 0.077, 0.077,
				Color("#55585a"), v0 - 0.26, v1 - 0.26)
	_id = card
	# The widest part is the free edge. The underside follows the same curve a plate thickness below.
	var curl: Array[Vector3] = [Vector3(0.0, 0.06, 0.95), Vector3(-1.15, 0.24, 0.96),
		Vector3(-2.14, 0.73, 1.00), Vector3(-3.00, 1.60, 1.06),
		Vector3(-3.67, 2.68, 1.14), Vector3(-4.12, 3.90, 1.24)]
	for i in range(1, curl.size()):
		var a := curl[i - 1]
		var b := curl[i]
		var a_top := _speech_strip_face(a.x, b.x, _g + a.y, _g + b.y, a.z, b.z, steel)
		var below := Vector3(0.0, 0.11, 0.0)
		var underside := (a_top[1] - a_top[0]).cross(a_top[3] - a_top[0]).normalized()
		if underside.y > 0.0:
			underside = -underside
		_quad(a_top[0] - below, a_top[1] - below, a_top[2] - below, a_top[3] - below,
				underside, steel.darkened(0.14))
		for edge: int in [0, 2]:
			var p := a_top[edge]
			var q := a_top[3 - edge]
			_quad(p, q, q - below, p - below, (-below).cross(q - p).normalized(), steel.lightened(0.10))
		if i == curl.size() - 1:
			_quad(a_top[2], a_top[3], a_top[3] - below, a_top[2] - below,
					Vector3(-_a.x, 0.0, -_a.y), steel.lightened(0.12))
	var granite := Color("#a6a298")
	for seat: Vector3 in [Vector3(-2.2, -2.55, 0.62), Vector3(0.35, 2.60, 0.74),
			Vector3(2.7, -2.46, 0.45)]:
		_lbox(seat.x, seat.y, seat.z, 0.40, _g - 0.12, _g + 0.45, granite)
		_cap(_rect(seat.x, seat.y, seat.z * 0.68, 0.24), _g + 0.485, granite.lightened(0.13))
		_collide_span(_rect(seat.x, seat.y, seat.z, 0.40), _g - 0.12, _g + 0.45)
	_collide_span(_rect(-2.57, 0.0, 1.12, 1.02), _g - 0.10, _g + 2.64)


## A section of the sloping steel or flush strip. Return its corners for the sheet's underside.
func _speech_strip_face(u0: float, u1: float, y0: float, y1: float, w0: float, w1: float,
		colour: Color, v0 := 0.0, v1 := 0.0) -> Array[Vector3]:
	var corners: Array[Vector3] = []
	for corner: Vector3 in [Vector3(u0, y0, v0 - w0), Vector3(u0, y0, v0 + w0),
			Vector3(u1, y1, v1 + w1), Vector3(u1, y1, v1 - w1)]:
		var p := _w(corner.x, corner.z)
		corners.append(Vector3(p.x, corner.y, p.y))
	var normal := (corners[1] - corners[0]).cross(corners[3] - corners[0]).normalized()
	if normal.y < 0.0:
		normal = -normal
	_quad(corners[0], corners[1], corners[2], corners[3], normal, colour)
	return corners


# --- Iron Gate Square monument (row 213) --------------------------------------------------------

const IRON_GATE_MONUMENT_AT := Vector2(-1467.8, -619.4)
const IRON_GATE_MONUMENT_AXIS := Vector2(0.970, -0.242)


func _find_pomnik_kosciuszki() -> void:
	kit_front(IRON_GATE_MONUMENT_AT, IRON_GATE_MONUMENT_AT + IRON_GATE_MONUMENT_AXIS)
	_add_site("pomnik_kosciuszki", [_rect(0.0, 0.0, 8.7, 8.7)])


## Profile: public_dark. A bronze crown and three groups against a pale granite shaft.
func _build_pomnik_kosciuszki(inscription: String) -> void:
	kit_front(IRON_GATE_MONUMENT_AT, IRON_GATE_MONUMENT_AT + IRON_GATE_MONUMENT_AXIS)
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	kit_night("public_dark")
	var granite := Color("#bdb9ad")
	var step := Color("#a4a09b")
	var bronze := Color("#504c40")
	var lawn := _rect(0.0, 0.0, 6.88, 6.88)
	for i in 3:
		var half := 8.7 - 0.57 * i
		var rise := _g + 0.16 * i
		var outer := _rect(0.0, 0.0, half, half)
		var inner := _rect(0.0, 0.0, half - 0.57, half - 0.57) if i < 2 else lawn
		_prism(outer, rise - (0.35 if i == 0 else 0.0), rise + 0.16, step, Color.TRANSPARENT)
		_cap_holes(outer, [inner], rise + 0.16, step.lightened(0.10))
	var y := _g + 0.48
	_cap(lawn, y, Color("#6b754e"))
	kit_flood(FLOOD_CREAM)
	_lbox(0.0, 0.0, 3.58, 3.78, y - 0.015, y + 0.21, granite.darkened(0.08))
	_lbox(0.0, 0.0, 3.15, 3.32, y + 0.21, y + 0.44, granite)
	_lbox(0.0, 0.0, 2.73, 2.94, y + 0.44, y + 0.69, granite)
	_lbox(0.0, 0.0, 1.95, 2.16, y + 0.69, y + 1.56, granite.darkened(0.06))
	_frustum(_rect(0.0, 0.0, 1.49, 1.69), y + 1.56,
			_rect(-0.07, 0.0, 1.10, 1.17), y + 5.63, granite)
	_lbox(-0.07, 0.0, 1.25, 1.34, y + 5.63, y + 5.92, granite)
	_frustum(_rect(-0.07, 0.0, 1.25, 1.34), y + 5.92,
			_rect(-0.07, 0.0, 0.81, 0.86), y + 6.39, granite)
	_lbox(-0.07, 0.0, 0.80, 0.85, y + 6.39, y + 6.65, granite.lightened(0.06))
	_flood = false
	# The shared standing figure plus the two widely spaced props of the bronze silhouette.
	_kp_figure(-0.08, 0.0, y + 6.65, 3.35, bronze)
	_lbox(0.10, -0.48, 0.07, 0.06, y + 6.72, y + 8.57, bronze)
	_lbox(0.08, 0.46, 0.19, 0.11, y + 8.18, y + 8.65, bronze.lightened(0.10))
	# Side groups are low, separate castings with raised heads against seated forms.
	for side: float in [-1.0, 1.0]:
		_frustum(_rect(0.20, side * 2.25, 0.89, 0.64), y + 0.67,
				_rect(-0.04, side * 2.03, 0.56, 0.50), y + 1.51, bronze, bronze)
		_kp_figure(-0.20, 1.98 * side, y + 1.10, 1.65, bronze)
		_lbox(0.60, side * 2.31, 0.69, 0.20, y + 0.70, y + 1.23, bronze.darkened(0.08))
	# Front eagle, its wing spread reads separately from the two flank groups.
	_frustum(_rect(1.72, 0.0, 0.35, 0.94), y + 1.19,
			_rect(1.55, 0.0, 0.26, 1.25), y + 1.87, bronze)
	_frustum(_rect(1.55, 0.0, 0.26, 1.25), y + 1.87,
			_rect(1.61, 0.0, 0.27, 0.23), y + 2.11, bronze, bronze)
	_collide_span(_rect(0.0, 0.0, 3.15, 3.32), y - 0.12, y + 1.56)
	# The front of the tapered shaft retreats as it rises. Keep the name close to its upper face.
	var axis := _a
	var face := _w(1.28, 0.0)
	var width := kit_front_out(face - _b, face + _b, axis)
	kit_letters(inscription, width * 0.5, y + 3.60, 0.128, Color("#534d43"))
	kit_face(0.051)
	_kquad(0.60, 1.40, y + 3.48, y + 3.505, 0.051, Color("#756d60"))


# --- Al. Jana Pawła II east block (docs/landmarks/specs/jp2_wschod.md) -------------------------

const JP2W_NORTH := Vector2(-1991.8, -801.7)
const JP2W_SOUTH := Vector2(-1937.9, -700.8)
const JP2W_WALL := Color("#d9c49e")
const JP2W_PLINTH := Color("#b8a47f")
const JP2W_TRIM := Color("#ece3cc")
const JP2W_FRAME := Color("#efe9da")
const JP2W_ROOF := Color("#6b7178")
const JP2W_SHOP := Color("#3f4448")
const JP2W_AWNING := Color("#9b2a24")
## The footprint in the avenue frame (u north to south, v out to the avenue), from OSM 12311.
const JP2W_FOOT := [[0.0, 0.2], [8.8, 0.2], [8.8, -0.7], [46.0, -0.7], [46.0, 0.6],
	[68.4, 0.6], [68.4, -0.7], [105.6, -0.7], [105.6, 0.0], [114.4, 0.0], [114.4, -13.8],
	[68.5, -13.8], [68.5, -17.0], [46.0, -17.0], [46.0, -13.7], [0.0, -13.6]]
const JP2W_WING_TOP := 29.0
const JP2W_RISALIT_TOP := 31.0
const JP2W_SHOP_TOP := 4.3
## The eight upper rows (sills above the ground), 2.95 m apart, as counted on the avenue.
const JP2W_ROWS := [5.35, 8.3, 11.25, 14.2, 17.15, 20.1, 23.05, 26.0]
## Street stretches: u0, u1, face (v), window columns, balcony columns (indices).
const JP2W_FRONTS := [
	[0.0, 8.8, 0.2, 3, [1]],
	[8.8, 46.0, -0.7, 11, []],
	[46.0, 68.4, 0.6, 6, [2, 3]],
	[68.4, 105.6, -0.7, 11, []],
	[105.6, 114.4, 0.0, 3, [1]],
]


func _find_jp2_wschod() -> void:
	# The footprint is written out (from OSM 12310-12312): the runtime city's data has no outline
	# with mh 0 here for `_outline_at`. The ground part, the upper part and the tall middle part
	# all have their centres inside it.
	kit_front(JP2W_NORTH, JP2W_SOUTH)
	_add_site("jp2_wschod", [kit_ccw(_lpoly(JP2W_FOOT))])


## The long 1950s block on the avenue's east side between Solidarności and Grzybowska (shape from
## 3D Tiles and LoD2, 2026-12-05): two eight-storey wings over a shop floor, a taller middle
## risalit with a low pediment, end pavilions with balconies, one flat grey roof.
func _build_jp2_wschod(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(JP2W_NORTH, JP2W_SOUTH)
	var body := kit_ccw(_lpoly(JP2W_FOOT))
	_prism(body, _g - 0.7, _g + JP2W_WING_TOP, JP2W_WALL, JP2W_ROOF)
	_collide(body)
	var risalit := kit_ccw(_lpoly([[46.0, 0.6], [68.4, 0.6], [68.4, -17.0], [46.0, -17.0]]))
	_prism(risalit, _g + JP2W_WING_TOP, _g + JP2W_RISALIT_TOP, JP2W_WALL, JP2W_ROOF)
	_jp2w_roofs()
	_jp2w_street()
	_jp2w_back()


func _jp2w_street() -> void:
	var rows: Array = []
	for r: float in JP2W_ROWS:
		rows.append(_g + r)
	for f: Array in JP2W_FRONTS:
		kit_front(JP2W_NORTH, JP2W_SOUTH)
		kit_face(f[2])
		kit_night("flats_warm", JP2W_WING_TOP)
		kit_flat(6.6)
		var u0: float = f[0]
		var u1: float = f[1]
		var n: int = f[3]
		var mid := u0 > 40.0 and u1 < 70.0
		var top := _g + (JP2W_RISALIT_TOP if mid else JP2W_WING_TOP)
		var step := (u1 - u0) / float(n)
		var cols: Array = []
		for k in n:
			cols.append(u0 + step * (k + 0.5))
		# Rusticated shop floor and the string course over the first floor.
		kit_wall(u0 + 0.02, u1 - 0.02, _g - 0.4, _g + JP2W_SHOP_TOP + 0.5, JP2W_PLINTH)
		kit_ledge(u0, u1, _g + JP2W_SHOP_TOP + 0.5, 0.22, JP2W_TRIM, 0.14)
		kit_ledge(u0, u1, _g + 10.75, 0.2, JP2W_TRIM, 0.1)
		for k in n:
			var c: float = cols[k]
			var awning := JP2W_AWNING if (u0 > 60.0 and u0 < 70.0 and k % 2 == 0) else Color(0, 0, 0, 0)
			kit_shopfront(c, _g + 0.05, _g + JP2W_SHOP_TOP - 0.7, step * 0.38, JP2W_SHOP,
					PAL_GLASS_DARK, JP2W_PLINTH.darkened(0.2), awning)
		kit_casements(cols, rows, 1.75, 0.62, JP2W_FRAME, PAL_GLASS_DARK, Bars.TEE)
		for k: int in f[4]:
			for r in range(1, 7):
				kit_balcony(cols[k], rows[r] - 0.12, 0.95, Balcony.STONE, JP2W_TRIM, JP2W_TRIM)
		kit_cornice(u0, u1, top - 1.05, JP2W_TRIM, 0.35, 0.55)
		kit_attic(u0, u1, top - 0.7, JP2W_TRIM, 0.9, Attic.BALUSTRADE)
		if mid:
			kit_lesenes(u0 + 0.3, u1 - 0.3, _g + JP2W_SHOP_TOP + 1.0, top - 1.05, n + 1, JP2W_TRIM, 0.45)
			kit_pediment((u0 + u1) * 0.5, (u1 - u0) * 0.42, top + 0.2, 2.6, JP2W_WALL, JP2W_ROOF, 0.4,
					JP2W_TRIM)


## The roofs (3D Tiles top and orbit views, 2026-12-06; F asked "where are the roofs?"): low hipped
## zinc roofs behind the attic, the risalit's higher, and rows of chimney stacks on both slopes.
func _jp2w_roofs() -> void:
	kit_front(JP2W_NORTH, JP2W_SOUTH)
	var wing := _g + JP2W_WING_TOP
	var mid := _g + JP2W_RISALIT_TOP
	_hip(23.0, -7.15, 22.6, 6.05, wing, 2.2, JP2W_ROOF)
	_hip(91.4, -7.2, 22.6, 6.1, wing, 2.2, JP2W_ROOF)
	_hip(57.2, -8.2, 10.8, 8.4, mid, 2.4, JP2W_ROOF)
	var stack := JP2W_WALL.darkened(0.3)
	for run: Array in [[3.0, 43.5], [71.0, 111.5]]:
		var n := roundi((run[1] - run[0]) / 4.5)
		for k in n + 1:
			var u: float = lerpf(run[0], run[1], float(k) / float(n))
			kit_chimney(u, -3.6, wing + 0.4, 1.3, stack, 0.75)
			kit_chimney(u, -10.7, wing + 0.4, 1.3, stack, 0.75)
	for u: float in [49.5, 54.0, 60.4, 64.9]:
		kit_chimney(u, -3.8, mid + 0.5, 1.4, stack, 0.75)
		kit_chimney(u, -12.6, mid + 0.5, 1.4, stack, 0.75)


## The court side and the two ends: plain casement rows, the doors under the stair axes.
func _jp2w_back() -> void:
	var rows: Array = []
	for r: float in JP2W_ROWS:
		rows.append(_g + r)
	# The court wall runs north to south, so the front turns round to face east.
	for run: Array in [[0.0, 46.0, -13.6], [68.5, 114.4, -13.8], [46.0, 68.5, -17.0]]:
		kit_front(JP2W_NORTH, JP2W_SOUTH)
		var a := _w(run[1], run[2])
		var b := _w(run[0], run[2])
		var w := kit_front(a, b)
		kit_night("flats_warm", JP2W_WING_TOP)
		kit_flat(6.6)
		var n := roundi(w / 3.3)
		# Flat panes (two triangles each): the court is seen from far off, the budget goes to the avenue.
		kit_panes(kit_rhythm(0.6, w - 0.6, range(n).map(func(_i: int) -> float: return 1.0)),
				rows, 1.2, 1.6, PAL_GLASS_DARK)
		for k in 3:
			var u := w * (k + 0.5) / 3.0
			kit_door(u, _g, 2.6, 0.8, JP2W_FRAME, JP2W_SHOP)
	# The north end leans on Kamienica Trachtenberga; only the south end is open.
	for end: Array in [[Vector2(114.4, 0.0), Vector2(114.4, -13.8)]]:
		kit_front(JP2W_NORTH, JP2W_SOUTH)
		var a := _w(end[0].x, end[0].y)
		var b := _w(end[1].x, end[1].y)
		var w := kit_front(a, b)
		kit_night("flats_warm", JP2W_WING_TOP)
		kit_panes([w * 0.25, w * 0.5, w * 0.75], rows, 1.1, 1.6, PAL_GLASS_DARK)
