## Small buildings drawn as what they are (F, 2026-11-07: "classify them and rebuild them as
## what they really are"). OpenStreetMap gives a metro lift, a kiosk or a bin shelter only an
## outline; with no height the bake stood each up as a 14 m windowed block. Each one was
## researched (its tags, the map points inside it, the aerial photo, Mapillary street photos:
## game/data/small_buildings.json) and the bake writes its use into the building as `u`
## (tools/building_heights.py). map_builder.gd hands such a building here instead of drawing a
## block: a glass lift with a roof slab, a kiosk with a lit window band and a sign strip, a
## louvred metro vent, a substation, a slatted bin shelter, a booth, a canopy on posts, a boat.
## Everything goes into the buildings' own surface (no new draw call), coloured and moded through
## the building shader's landmark material codes (UV2.x: 3 plain stone, 8 lit glass, 12 glass).

##
## 2026-12-31 (F: "such cubes nobody understands must be rebuilt as what really stands there, or
## removed"): every kind has a front now, turned to its street (`uf`, the outline's edge that
## tools/building_heights.py picks), with what tells it apart from behind the car: a kiosk's lit
## goods, counter, awning and sign, a garage's doors, a substation's steel louvred doors, a guard's
## windows. Its researched wall, sign colour and sign word come in `uc`, `ut` and `us`.

const PixelLetters := preload("res://scripts/pixel_font.gd")
const Props := preload("res://scripts/props.gd")

const M_STONE := 3.0
const M_PAVILION := 8.0
const M_LAMP := 10.0
const M_GLASS := 12.0
## Shop glass lit amber after dusk, lit cool white, and never lit (building.gdshader M_PAVILION).
const M_LIT := M_PAVILION + 0.875
const M_COOL := M_PAVILION + 0.9375
const M_DARK := M_PAVILION + 0.96875
## The taller of the two Świętokrzyska M2 vents, on the Marszałkowska side of the square.
const SWIETOKRZYSKA_VENT := Vector2(-1072.5, -103.8)

const GLASS := Color(0.22, 0.29, 0.33)
const STEEL := Color(0.27, 0.29, 0.31)
## The papers, drinks and flowers in a kiosk's window.
const GOODS := [Color("#c8402f"), Color("#e2b53c"), Color("#2f6fa5"), Color("#e9e4d6"), Color("#4c8a4a"), Color("#d97a2b")]
const AWNINGS := [Color("#b23a33"), Color("#2f6a4c"), Color("#2c5d8c"), Color("#c98a2c")]
## Walls of the sheds nobody photographed: plaster, grey board, green steel, brown timber, brick.
const SHED_WALLS := [Color(0.62, 0.58, 0.51), Color(0.55, 0.57, 0.58), Color(0.36, 0.45, 0.40), Color(0.44, 0.34, 0.26), Color(0.55, 0.36, 0.29)]
## A garage's walls: grey and sandy plaster, red and yellow brick, white lime brick.
const GARAGE_WALLS := [Color(0.60, 0.60, 0.57), Color(0.72, 0.66, 0.53), Color(0.55, 0.33, 0.26), Color(0.74, 0.73, 0.69), Color(0.66, 0.55, 0.38)]
const GARAGE_DOORS := [Color("#3f6b4a"), Color("#6b4a36"), Color("#5b6670"), Color("#7a3a32"), Color("#8a8d8c")]

## [walls colour, roof colour, height m] per use; height is the default when the research
## gave none.
const LOOK := {
	## A street lift in its station's glass (props.gd add_metro_lift); the wall colour is the glass's.
	"lift": [Color(0.55, 0.66, 0.70), Color(0.30, 0.32, 0.35), 4.0],
	"metro_vent": [Color(0.62, 0.62, 0.60), Color(0.40, 0.41, 0.42), 4.0],
	"metro_vent_tower": [Color(0.50, 0.36, 0.26), Color(0.30, 0.26, 0.24), 5.5],
	"metro_entrance_roof": [Color(0.70, 0.72, 0.74), Color(0.36, 0.38, 0.42), 3.2],
	"kiosk": [Color(0.86, 0.84, 0.78), Color(0.32, 0.34, 0.38), 2.8],
	## A shut RUCH-era newspaper kiosk: dark steel, roll shutters down, the green band, one lit
	## poster box (Rondo de Gaulle'a, Street View 2021/2026 + a 2019 night photo).
	"kiosk_ruch": [Color(0.30, 0.33, 0.37), Color(0.22, 0.23, 0.25), 2.9],
	## The dark steel boxes with glass cases that replaced RUCH's green ones (Jana Pawla II by
	## Solidarnosci, Street View July 2026).
	"kiosk_dark": [Color(0.25, 0.27, 0.29), Color(0.17, 0.18, 0.20), 2.9],
	"kiosk_wood": [Color(0.42, 0.28, 0.19), Color(0.24, 0.20, 0.18), 2.8],
	"pavilion": [Color(0.80, 0.80, 0.78), Color(0.34, 0.35, 0.38), 3.6],
	"pavilion_dark": [Color(0.24, 0.24, 0.26), Color(0.16, 0.17, 0.19), 3.6],
	## A lift or stair head of the first metro line: grey stone and a white canopy.
	"metro_head": [Color(0.56, 0.57, 0.57), Color(0.86, 0.87, 0.88), 3.6],
	## A waist-to-head-high stone vent box with a louvred collar and a metal cap.
	"vent_box": [Color(0.58, 0.49, 0.44), Color(0.62, 0.64, 0.66), 2.4],
	"pier": [Color(0.66, 0.66, 0.64), Color(0.60, 0.60, 0.58), 5.0],
	"bin_shelter": [Color(0.33, 0.40, 0.33), Color(0.28, 0.30, 0.30), 2.0],
	"substation": [Color(0.78, 0.74, 0.64), Color(0.42, 0.40, 0.38), 2.7],
	"toilet": [Color(0.42, 0.50, 0.46), Color(0.30, 0.32, 0.32), 2.8],
	"guard_booth": [Color(0.80, 0.80, 0.80), Color(0.34, 0.35, 0.38), 2.6],
	"ticket_booth": [Color(0.80, 0.80, 0.80), Color(0.34, 0.35, 0.38), 2.6],
	"garage": [Color(0.62, 0.62, 0.60), Color(0.36, 0.36, 0.38), 2.5],
	"shed": [Color(0.58, 0.54, 0.48), Color(0.34, 0.32, 0.30), 2.6],
	"canopy": [Color(0.40, 0.42, 0.45), Color(0.40, 0.42, 0.45), 3.0],
	"bus_tram_shelter": [Color(0.40, 0.42, 0.45), Color(0.40, 0.42, 0.45), 2.6],
	"houseboat": [Color(0.92, 0.92, 0.90), Color(0.30, 0.30, 0.32), 3.2],
	"boathouse": [Color(0.55, 0.42, 0.30), Color(0.32, 0.30, 0.30), 4.2],
	"chapel_shrine": [Color(0.88, 0.86, 0.80), Color(0.45, 0.30, 0.25), 3.5],
	"monument_structure": [Color(0.70, 0.68, 0.64), Color(0.60, 0.58, 0.55), 3.0],
	## The low flat-roofed boxes on lawns: a glazed park pavilion with a yellow roof band
	## (`_pavilion`), not a metro lift. The one by Park Odkrywców (441,-729) is the reel's kiosk.
	"staircase_or_lift_head": [Color(0.90, 0.88, 0.82), Color(0.30, 0.31, 0.34), 3.2],
	"historic": [Color(0.80, 0.74, 0.62), Color(0.45, 0.32, 0.26), 4.0],
	## A stone porter's lodge beside a gate (the pair at Frascati): a cornice, a parapet, one door.
	"gatehouse": [Color(0.88, 0.86, 0.80), Color(0.50, 0.50, 0.50), 4.2],
	"annex": [Color(0.66, 0.63, 0.58), Color(0.36, 0.36, 0.38), 4.0],
	"unknown": [Color(0.62, 0.60, 0.56), Color(0.36, 0.36, 0.38), 2.8],
}
## Uses drawn as a roof on posts (no walls the car hits).
const OPEN := ["canopy", "bus_tram_shelter", "metro_entrance_roof"]


## Whether `use` is one this file draws (map_builder.gd skips the block for it).
static func draws(use: String) -> bool:
	return LOOK.has(use)


## Whether the car hits walls here (canopies only have posts).
static func solid(use: String) -> bool:
	return not OPEN.has(use)


## Where a small building stands on a slope, as (its floor's level, its height): the floor lies on
## the pavement before its front, so no door is under the ground, and the roof is at least ROOF_CLEAR
## above the ground at its highest corner, so no car drives up the bank onto it. `low` is the ground
## at the lowest corner. The uses in LOW_STAND keep that (walls and boats on a bank).
const LOW_STAND := ["historic", "boathouse", "houseboat", "pier", "monument_structure", "annex", "gatehouse", "canopy", "bus_tram_shelter", "metro_entrance_roof"]
const ROOF_CLEAR := 1.2
const STAND_REACH := 0.8
const CLIFF := 3.3
static func stand(mb, use: String, poly: PackedVector2Array, low: float, h: float, bld: Dictionary) -> Vector2:
	if h <= 0.5:
		h = float((LOOK.get(use, LOOK["unknown"]) as Array)[2])
	if use in LOW_STAND:
		return Vector2(low, h)
	var level := low
	var front := int(bld.get("uf", -1))
	if front >= 0 and front < poly.size():
		var a := poly[front]
		var b := poly[(front + 1) % poly.size()]
		var out := (b - a).orthogonal().normalized() * STAND_REACH
		var at := (a + b) * 0.5 + out
		if Geometry2D.is_point_in_polygon(at, poly):
			at -= out * 2.0
		level = maxf(low, mb.terrain_height(at.x, at.y))
	var high := low
	for q in poly:
		high = maxf(high, mb.terrain_height(q.x, q.y))
	if high - level > CLIFF:
		return Vector2(level, h)  # a wall or a deck beside it, not a bank a car climbs
	return Vector2(level, maxf(h, high - level + ROOF_CLEAR))


## The wall between the ground and the floor of a building that stands on a slope.
static func footing(mb, st, use: String, poly: PackedVector2Array, level: float) -> void:
	var saved: Vector2 = mb._uv2
	mb._uv2 = Vector2(M_STONE, level)
	var col: Color = (LOOK.get(use, LOOK["unknown"])[0] as Color).darkened(0.35)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var ya: float = minf(mb.terrain_height(a.x, a.y), level) - 0.4
		var yb: float = minf(mb.terrain_height(b.x, b.y), level) - 0.4
		if minf(ya, yb) > level - 0.45:
			continue
		var n := Vector3(b.y - a.y, 0.0, a.x - b.x).normalized()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + Vector2(n.x, n.z) * 0.05, poly):
			n = -n
		var top := level - 0.38
		mb._quad(st, Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y), n, col)
	mb._uv2 = saved


## Builds the use's model on the footprint `poly` standing on `ground`, `h` metres tall (the
## researched height), into the map builder's buildings surface `st`. `hsh` varies colours; `bld`
## carries what the research saw: `uf` the edge that faces the street, `uc` the wall's colour, `ut`
## the sign's, `us` the word on it (empty: a kiosk whose front its site draws).
static func build(mb, st, use: String, poly: PackedVector2Array, ground: float, h: float, hsh: int, bld := {}) -> void:
	var look: Array = LOOK.get(use, LOOK["unknown"])
	var wall: Color = look[0]
	var roof: Color = look[1]
	var jitter := 0.94 + 0.12 * fposmod(hsh * 0.6180339887, 1.0)
	if bld.has("uc"):
		wall = Color(str(bld["uc"]))
	else:
		if use == "shed":
			wall = SHED_WALLS[hsh % SHED_WALLS.size()]
		elif use == "garage":
			wall = GARAGE_WALLS[(hsh / 7) % GARAGE_WALLS.size()]
		wall = Color(wall.r * jitter, wall.g * jitter, wall.b * jitter)
	if h <= 0.5:
		h = float(look[2])
	var top := ground + h
	var front := int(bld.get("uf", -1))
	if front >= poly.size():
		front = -1
	# A few outlines run the other way round, and a wall's outside is told by its direction.
	var turn := 0.0
	for i in poly.size():
		turn += poly[i].cross(poly[(i + 1) % poly.size()])
	if turn < 0.0:
		poly = poly.duplicate()
		poly.reverse()
		if front >= 0:
			front = posmod(poly.size() - 2 - front, poly.size())
	var saved: Vector2 = mb._uv2
	match use:
		"staircase_or_lift_head":
			_pavilion(mb, st, poly, ground, h, wall, roof)
		"lift":
			_lift(mb, st, poly, ground, h, wall, front)
		"gatehouse":
			_gatehouse(mb, st, poly, ground, h, wall, roof, front)
		"guard_booth", "ticket_booth":
			_booth(mb, st, poly, ground, h, wall, roof, front)
		"kiosk", "kiosk_dark", "kiosk_wood":
			_kiosk(mb, st, use, poly, ground, h, wall, roof, front, hsh, bld)
		"pavilion", "pavilion_dark":
			_shop(mb, st, use, poly, ground, h, wall, roof, front, hsh, bld)
		"kiosk_ruch":
			# Roll shutters all round (no lit window: it is shut), the green band, a thin lid, and
			# the one thing lit at night: a poster light box on the side facing the steps (west).
			_prism(mb, st, poly, ground - 0.4, ground + 0.25, Color(0.19, 0.20, 0.22), M_STONE, h)
			_bands(mb, st, poly, ground + 0.25, top - 0.55, wall, wall.darkened(0.18), 0.14, h)
			_prism(mb, st, poly, top - 0.55, top - 0.15, Color(0.10, 0.40, 0.25), M_STONE, h)
			_slab(mb, st, poly, 0.12, top - 0.15, top, roof)
			_poster_box(mb, st, poly, ground + 0.55, ground + 2.25, h)
			if front >= 0:
				var f := Face.new(poly, front)
				_doors(mb, st, f, ground + 0.25, h - 1.0, wall.lightened(0.14), 1.0, 2)
				_word(mb, st, f, str(bld.get("us", "PRASA")), 0.0, top - 0.52, 0.03, f.length - 0.3, 0.32, Color("#fff1cf"))
		"metro_vent":
			# Line 2's vent boxes: courses of stone with a dark grille band under a thin cap, a steel door.
			_bands(mb, st, poly, ground - 0.4, top - 1.3, wall, wall.darkened(0.07), 0.6, h)
			_bands(mb, st, poly, top - 1.3, top - 0.25, wall.darkened(0.45), wall.darkened(0.2), 0.16, h)
			_frame(mb, st, poly, top - 1.3, top - 0.25, wall, 0.3)
			_slab(mb, st, poly, 0.08, top - 0.25, top, roof)
			if front >= 0 and h > 3.4:
				var lane := Face.new(poly, front)
				_leaf(mb, st, lane, 0.0, 0.95, ground + 0.02, ground + 2.05, wall.darkened(0.3))
				if Geometry2D.is_point_in_polygon(SWIETOKRZYSKA_VENT, poly):
					_vent_grille(mb, st, lane, top)
					_vent_grille(mb, st, Face.new(poly, posmod(front - 1, poly.size())), top)
		"metro_vent_tower":
			# The louvred vent towers (the round slatted ones by Stadion Narodowy): slats all the way up.
			_prism(mb, st, poly, ground - 0.4, ground + 0.4, wall.darkened(0.3), M_STONE, h)
			_bands(mb, st, poly, ground + 0.4, top - 0.2, wall, wall.darkened(0.35), 0.22, h)
			_slab(mb, st, poly, 0.05, top - 0.2, top, roof)
		"vent_box":
			_prism(mb, st, poly, ground - 0.4, ground + 0.3, wall.darkened(0.25), M_STONE, h)
			_prism(mb, st, poly, ground + 0.3, top - 0.75, wall, M_STONE, h)
			_slab(mb, st, poly, 0.06, top - 0.75, top - 0.63, wall.lightened(0.18))
			_bands(mb, st, _inset(poly, 0.08), top - 0.63, top - 0.28, STEEL, STEEL.lightened(0.25), 0.09, h)
			_pyramid(mb, st, poly, top - 0.28, top, roof)
		"metro_head":
			_bands(mb, st, poly, ground - 0.4, top - 0.12, wall, wall.darkened(0.09), 0.45, h)
			_slab(mb, st, poly, 0.05, top - 0.12, top, wall.lightened(0.1))
			if front >= 0:
				var f := Face.new(poly, front)
				var door := minf(1.5, f.length - 0.5)
				_pane(mb, st, f, -door * 0.5, door * 0.5, ground + 0.02, ground + 2.25, 0.03, GLASS, M_LIT)
				_brick(mb, st, f, -f.length * 0.5 - 0.1, f.length * 0.5 + 0.1, ground + 2.5, ground + 2.85, 0.0, 1.3, roof)
		"pier":
			_prism(mb, st, poly, ground - 0.4, top, wall, M_STONE, h)
			mb._uv2 = Vector2(M_STONE, -1.0)
			mb._fill(st, poly, top, wall)
		"bin_shelter":
			# Slatted walls (alternating bands) under a flat roof.
			_bands(mb, st, poly, ground - 0.4, top - 0.2, wall.darkened(0.2), wall, 0.25, h)
			_slab(mb, st, poly, 0.2, top - 0.2, top, roof)
			if front >= 0:
				var f := Face.new(poly, front)
				_doors(mb, st, f, ground, minf(2.0, h - 0.3), wall.darkened(0.45), 1.3, 1)
		"canopy", "bus_tram_shelter", "metro_entrance_roof":
			_posts(mb, st, poly, ground, top - 0.2, Color(0.30, 0.31, 0.33))
			_slab(mb, st, poly, 0.1, top - 0.2, top, roof)
		"houseboat":
			# A dark hull and a white cabin set in from it.
			_prism(mb, st, poly, ground - 0.6, ground + 1.0, Color(0.22, 0.26, 0.32), M_STONE, h)
			var cabin := _inset(poly, 0.6)
			_prism(mb, st, cabin, ground + 1.0, top - 0.15, wall, M_PAVILION, h)
			_slab(mb, st, cabin, 0.15, top - 0.15, top, roof)
		"chapel_shrine":
			_prism(mb, st, poly, ground - 0.4, ground + h * 0.65, wall, M_STONE, h)
			_pyramid(mb, st, poly, ground + h * 0.65, top, roof)
		_:
			_plain(mb, st, use, poly, ground, h, wall, roof, front, hsh)
	mb._uv2 = saved


## One wall of an outline, for the things that stand on it: `at(u, y, d)` is the point u metres
## along from its middle, at height y, d metres out of the wall.
class Face:
	var a: Vector2
	var b: Vector2
	var mid: Vector2
	var along: Vector2
	var out: Vector2
	var length: float
	var normal: Vector3

	func _init(poly: PackedVector2Array, i: int) -> void:
		a = poly[i]
		b = poly[(i + 1) % poly.size()]
		mid = (a + b) * 0.5
		length = a.distance_to(b)
		along = (b - a) / maxf(length, 0.001)
		out = Vector2(along.y, -along.x)
		normal = Vector3(out.x, 0.0, out.y)

	func at(u: float, y: float, d: float) -> Vector3:
		var p := mid + along * u + out * d
		return Vector3(p.x, y, p.y)


## A dark air opening with steel blades beneath the existing cap.
static func _vent_grille(mb, st, face: Face, top: float) -> void:
	var half := face.length * 0.5 - 0.32
	var sill := top - 2.42
	_pane(mb, st, face, -half, half, sill, top - 0.35, 0.045, STEEL)
	_pane(mb, st, face, -half + 0.10, half - 0.10, sill + 0.10, top - 0.45, 0.065, Color("#20252a"))
	for i in 8:
		var y := sill + 0.19 + i * 0.23
		_pane(mb, st, face, -half + 0.10, half - 0.10, y, y + 0.09, 0.085, Color("#60666a"))


## A flat piece on a wall, from u0 to u1 along it and y0 to y1 up, `d` metres proud of it.
static func _pane(mb, st, f: Face, u0: float, u1: float, y0: float, y1: float, d: float, col: Color, mode := M_STONE) -> void:
	if u1 - u0 < 0.02 or y1 - y0 < 0.02:
		return
	mb._uv2 = Vector2(mode, y1)
	# (The glass draws its own bar every 2 m of UV.x: a pane narrower than that is kept off it.)
	var s := 0.1 if u1 - u0 < 1.85 else 0.0
	mb._tri(st, f.at(u0, y0, d), f.at(u1, y0, d), f.at(u1, y1, d), f.normal, col, Vector2(s, y0), Vector2(s + u1 - u0, y0), Vector2(s + u1 - u0, y1))
	mb._tri(st, f.at(u0, y0, d), f.at(u1, y1, d), f.at(u0, y1, d), f.normal, col, Vector2(s, y0), Vector2(s + u1 - u0, y1), Vector2(s, y1))


## A box standing out of a wall from d0 to d1 (no back: the wall is behind it).
static func _brick(mb, st, f: Face, u0: float, u1: float, y0: float, y1: float, d0: float, d1: float, col: Color, mode := M_STONE) -> void:
	_pane(mb, st, f, u0, u1, y0, y1, d1, col, mode)
	mb._uv2 = Vector2(M_STONE, y1)
	var side := Vector3(f.along.x, 0.0, f.along.y)
	mb._quad(st, f.at(u0, y0, d0), f.at(u0, y0, d1), f.at(u0, y1, d1), f.at(u0, y1, d0), -side, col.darkened(0.1))
	mb._quad(st, f.at(u1, y0, d0), f.at(u1, y0, d1), f.at(u1, y1, d1), f.at(u1, y1, d0), side, col.darkened(0.1))
	mb._quad(st, f.at(u0, y1, d0), f.at(u1, y1, d0), f.at(u1, y1, d1), f.at(u0, y1, d1), Vector3.UP, col.lightened(0.06))
	mb._quad(st, f.at(u0, y0, d0), f.at(u1, y0, d0), f.at(u1, y0, d1), f.at(u0, y0, d1), Vector3.DOWN, col.darkened(0.3))


## Upright bars, `wide` metres, at both ends of every wall: a box reads as made of parts.
static func _frame(mb, st, poly: PackedVector2Array, y0: float, y1: float, col: Color, wide: float) -> void:
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < wide * 3.0:
			continue
		_pane(mb, st, f, -f.length * 0.5, -f.length * 0.5 + wide, y0, y1, 0.03, col)
		_pane(mb, st, f, f.length * 0.5 - wide, f.length * 0.5, y0, y1, 0.03, col)


## Warsaw's street lift over the outline `poly`, `h` metres tall on `ground`, its door on the wall
## `front`, its panes in the station's `glass`: props.gd's own model, which every stop and station shares,
## as [corners, normals, colours] of its triangles. It draws with the engine's SurfaceTool, which the
## city's walls don't, so each caller puts the triangles into its own surface.
static func lift_faces(poly: PackedVector2Array, front: int, ground: float, h: float, glass: Color) -> Array:
	var f := Face.new(poly, front)
	var box := _lift_box(poly, f)
	var own := SurfaceTool.new()
	own.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.add_metro_lift(own, Vector3(box.position.x, ground, box.position.y), f.out,
			Vector3(box.size.x, box.size.y, h), glass, false)
	var arrays := own.commit_to_arrays()
	return [arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_NORMAL], arrays[Mesh.ARRAY_COLOR]]


## The lift's middle on the ground and its (width, depth) on the outline, seen from its front `f`.
static func _lift_box(poly: PackedVector2Array, f: Face) -> Rect2:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in poly:
		var q := Vector2((p - f.mid).dot(f.along), (p - f.mid).dot(f.out))
		lo = lo.min(q)
		hi = hi.max(q)
	var mid := (lo + hi) * 0.5
	return Rect2(f.mid + f.along * mid.x + f.out * mid.y, (hi - lo).max(Vector2(1.7, 1.7)))


static func _lift(mb, st, poly: PackedVector2Array, ground: float, h: float, glass: Color, front: int) -> void:
	front = maxi(front, 0)
	var faces := lift_faces(poly, front, ground, h, glass)
	var at: PackedVector3Array = faces[0]
	mb._uv2 = Vector2(M_STONE, ground + h)
	for i in range(0, at.size(), 3):
		mb._tri(st, at[i], at[i + 1], at[i + 2], faces[1][i], faces[2][i])
	# The cabin's light over the door, after dusk.
	var f := Face.new(poly, front)
	var box := _lift_box(poly, f)
	var mid := box.position + f.out * box.size.y * 0.5
	var door := Face.new(PackedVector2Array([mid - f.along, mid + f.along]), 0)
	_pane(mb, st, door, -0.45, 0.45, ground + 2.34, ground + 2.5, 0.03, GLASS, M_COOL)


static func _gatehouse(mb, st, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color, front: int) -> void:
	var top := ground + h
	_prism(mb, st, _inset(poly, -0.06), ground - 0.4, ground + 0.55, wall.darkened(0.22), M_STONE, h)
	_prism(mb, st, poly, ground + 0.55, top - 0.9, wall, M_STONE, h)
	_slab(mb, st, poly, 0.12, top - 1.15, top - 1.0, wall.lightened(0.08))
	_slab(mb, st, poly, 0.34, top - 0.72, top - 0.5, wall.lightened(0.08))
	_prism(mb, st, poly, top - 1.0, top - 0.72, wall, M_STONE, h)
	_prism(mb, st, _inset(poly, 0.1), top - 0.5, top, wall, M_STONE, h)
	mb._uv2 = Vector2(M_STONE, -1.0)
	mb._fill(st, _inset(poly, 0.1), top, roof)
	_frame(mb, st, poly, ground + 0.55, top - 1.15, wall.lightened(0.1), 0.35)
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < 2.2:
			continue
		if i == front:
			_leaf(mb, st, f, 0.0, 1.1, ground + 0.1, ground + 2.3, Color(0.17, 0.15, 0.14))
			continue
		_pane(mb, st, f, -0.55, 0.55, ground + 1.1, ground + 2.5, 0.03, wall.lightened(0.12))
		_pane(mb, st, f, -0.42, 0.42, ground + 1.2, ground + 2.4, 0.05, GLASS, M_DARK)


## A single door leaf `wide` metres round `u`, in a frame, with its handle.
static func _leaf(mb, st, f: Face, u: float, wide: float, y0: float, y1: float, col: Color) -> void:
	wide = minf(wide, f.length - 0.3)
	if wide < 0.5:
		return
	u = clampf(u, -f.length * 0.5 + wide * 0.5 + 0.1, f.length * 0.5 - wide * 0.5 - 0.1)
	_pane(mb, st, f, u - wide * 0.5 - 0.07, u + wide * 0.5 + 0.07, y0, y1 + 0.07, 0.025, col.darkened(0.35))
	_pane(mb, st, f, u - wide * 0.5, u + wide * 0.5, y0, y1, 0.05, col)
	_pane(mb, st, f, u + wide * 0.32, u + wide * 0.40, y0 + 0.95, y0 + 1.15, 0.08, Color(0.75, 0.76, 0.76))


## Double doors along a wall, `wide` metres each, at most `most`: a panel, its split and its ribs.
static func _doors(mb, st, f: Face, ground: float, high: float, col: Color, wide: float, most: int) -> void:
	var n := clampi(int((f.length - 0.3) / (wide + 0.25)), 1, most)
	wide = minf(wide, f.length - 0.4)
	if wide < 0.6:
		return
	var step := minf(f.length / n, wide + 0.45)
	for k in n:
		var u := (k - (n - 1) * 0.5) * step
		_pane(mb, st, f, u - wide * 0.5 - 0.08, u + wide * 0.5 + 0.08, ground + 0.02, ground + high + 0.08, 0.025, col.darkened(0.45))
		_pane(mb, st, f, u - wide * 0.5, u + wide * 0.5, ground + 0.05, ground + high, 0.05, col)
		for r in range(1, 4):
			_pane(mb, st, f, u - wide * 0.5, u + wide * 0.5, ground + high * r * 0.25, ground + high * r * 0.25 + 0.05, 0.07, col.darkened(0.25))
		_pane(mb, st, f, u - 0.025, u + 0.025, ground + 0.05, ground + high, 0.075, col.darkened(0.4))


## `text` in pixel letters round the middle of a wall at height y, no wider than `room`, lit after dusk.
static func _word(mb, st, f: Face, text: String, u: float, y: float, d: float, room: float, high: float, ink: Color) -> void:
	var wide := PixelLetters.width(text)
	if wide <= 0:
		return
	var px := minf(high / 7.0, room / wide)
	var y0 := y + (PixelLetters.BODY + 3.5) * px
	# (Seen from outside, a wall's `along` runs from right to left, so the letters count back.)
	var x0 := u + wide * px * 0.5
	# One flat piece per run of pixels in a row, not one per pixel.
	var rows := {}
	PixelLetters.each_pixel(text, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = {}
		rows[row][x] = true)
	for row: int in rows:
		var line: Dictionary = rows[row]
		var x := 0
		while x < wide:
			if not line.has(x):
				x += 1
				continue
			var end := x
			while line.has(end):
				end += 1
			_pane(mb, st, f, x0 - end * px, x0 - x * px, y0 - (row + 1) * px, y0 - row * px, d, ink, M_LAMP)
			x = end


## A kiosk: a counter side to the street with lit goods behind the glass, papers under it, a shelf
## and a striped awning, a door round the corner, a sign strip with its word and a thin lid.
static func _kiosk(mb, st, use: String, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color, front: int, hsh: int, bld: Dictionary) -> void:
	var top := ground + h
	var dark := use == "kiosk_dark"
	var head := top - 0.55
	var tone: Color = Color(str(bld["ut"])) if bld.has("ut") else (wall.darkened(0.25) if dark else AWNINGS[hsh % AWNINGS.size()])
	_prism(mb, st, poly, ground - 0.4, ground + 0.18, Color(0.24, 0.25, 0.26), M_STONE, h)
	if use == "kiosk_wood":
		_bands(mb, st, poly, ground + 0.18, head, wall, wall.darkened(0.16), 0.22, h)
	else:
		_prism(mb, st, poly, ground + 0.18, head, wall, M_STONE, h)
	_frame(mb, st, poly, ground + 0.18, head, wall.darkened(0.3) if not dark else wall.lightened(0.12), 0.1)
	var band := _inset(poly, -0.07)
	_prism(mb, st, band, head, top - 0.1, tone, M_STONE, h)
	_slab(mb, st, poly, 0.22, top - 0.1, top, roof)
	var sill := ground + (0.45 if dark else 0.95)
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < 1.3:
			continue
		var half := f.length * 0.5 - 0.2
		if i == front and str(bld.get("us", "KIOSK")) == "":
			continue  # its site draws this wall itself (trasa_wz.gd's souvenir kiosk)
		if i == front:
			_cases(mb, st, f, -half, half, sill, head - 0.12, hsh, dark)
			_brick(mb, st, f, -half, half, ground + 0.90, ground + 0.97, 0.0, 0.28, Color(0.72, 0.73, 0.73))
			if not dark:
				_awning(mb, st, f, half + 0.1, head, tone)
			_word(mb, st, f, str(bld.get("us", "KIOSK")), 0.0, (head + top - 0.1) * 0.5, 0.10, f.length - 0.3, 0.38, Color("#fff1cf"))
		elif front >= 0 and (i == (front + 1) % poly.size() or f.out.dot(Face.new(poly, front).out) < -0.7):
			_leaf(mb, st, f, 0.0, 0.85, ground + 0.05, ground + 2.05, wall.darkened(0.25))
		else:
			_cases(mb, st, f, -half, half, sill, head - 0.12, hsh + 3, dark)


## Lit glass from u0 to u1 with upright bars about a metre apart and two shelves of bright goods.
static func _cases(mb, st, f: Face, u0: float, u1: float, y0: float, y1: float, hsh: int, dark: bool) -> void:
	_pane(mb, st, f, u0, u1, y0, y1, 0.03, GLASS, M_LIT)
	var n := maxi(1, roundi((u1 - u0) / 1.0))
	var step := (u1 - u0) / n
	var bar := Color(0.15, 0.16, 0.17) if dark else Color(0.85, 0.85, 0.82)
	for k in n + 1:
		var u := u0 + k * step
		_pane(mb, st, f, u - 0.04, u + 0.04, y0, y1, 0.07, bar)
	for k in n:
		for s in (2 if y1 - y0 > 1.3 else 1):
			var y := y0 + 0.08 + s * 0.62
			for g in 3:
				var w := step * 0.24
				var u := u0 + k * step + step * (0.2 + 0.3 * g)
				var pick := absi(hsh + k * 5 + s * 7 + g * 3)
				_pane(mb, st, f, u - w * 0.5, u + w * 0.5, y, y + 0.26 + 0.07 * (pick % 3), 0.05, GOODS[pick % GOODS.size()])


## A striped awning over a wall's counter, `half` metres each way from its middle, its back edge at y.
static func _awning(mb, st, f: Face, half: float, y: float, tone: Color) -> void:
	var n := maxi(4, roundi(half * 2.0 / 0.4))
	var step := half * 2.0 / n
	mb._uv2 = Vector2(M_STONE, y)
	var slope := (Vector3.UP + f.normal * 0.4).normalized()
	for k in n:
		var u0 := -half + k * step
		var col := tone if k % 2 == 0 else Color("#efe8d8")
		mb._quad(st, f.at(u0, y, 0.08), f.at(u0 + step, y, 0.08), f.at(u0 + step, y - 0.32, 0.8), f.at(u0, y - 0.32, 0.8), slope, col)
		mb._quad(st, f.at(u0, y - 0.32, 0.8), f.at(u0 + step, y - 0.32, 0.8), f.at(u0 + step, y - 0.5, 0.8), f.at(u0, y - 0.5, 0.8), f.normal, col.darkened(0.08))
	mb._quad(st, f.at(-half, y - 0.02, 0.08), f.at(half, y - 0.02, 0.08), f.at(half, y - 0.34, 0.8), f.at(-half, y - 0.34, 0.8), -slope, tone.darkened(0.45))


## A one-storey shop or café: glass to the street with a door in the middle, plain ends with a
## window, a deep sign band with its word and a slab roof with an air unit on it.
static func _shop(mb, st, use: String, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color, front: int, hsh: int, bld: Dictionary) -> void:
	var top := ground + h
	var dark := use == "pavilion_dark"
	var head := top - 0.85
	var tone: Color = Color(str(bld["ut"])) if bld.has("ut") else (wall.darkened(0.2) if dark else AWNINGS[(hsh / 3) % AWNINGS.size()])
	_prism(mb, st, poly, ground - 0.4, ground + 0.3, Color(0.36, 0.37, 0.39), M_STONE, h)
	_prism(mb, st, poly, ground + 0.3, head, wall, M_STONE, h)
	_prism(mb, st, _inset(poly, -0.08), head, top - 0.18, tone, M_STONE, h)
	_slab(mb, st, poly, 0.3, top - 0.18, top, roof)
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < 1.6:
			continue
		var facing := front < 0 or f.out.dot(Face.new(poly, front).out) > 0.7
		var back := front >= 0 and f.out.dot(Face.new(poly, front).out) < -0.7
		if back:
			_leaf(mb, st, f, 0.0, 0.95, ground + 0.05, ground + 2.1, wall.darkened(0.3))
			continue
		var half := f.length * 0.5 - 0.3
		if not facing:
			half = minf(half, 1.1)
		_cases(mb, st, f, -half, half, ground + 0.45, head - 0.1, hsh + i, dark)
		if i == front:
			_pane(mb, st, f, -0.55, 0.55, ground + 0.04, head - 0.1, 0.09, Color(0.16, 0.17, 0.18))
			_pane(mb, st, f, -0.44, 0.44, ground + 0.14, head - 0.22, 0.11, GLASS.lightened(0.1), M_LIT)
			_word(mb, st, f, str(bld.get("us", "SKLEP")), 0.0, (head + top - 0.18) * 0.5, 0.12, f.length - 0.6, 0.46, Color("#fff1cf"))
	if front >= 0:
		var c := Vector2.ZERO
		for p in poly:
			c += p
		c /= poly.size()
		if Geometry2D.is_point_in_polygon(c, _inset(poly, 0.7)):
			mb._uv2 = Vector2(M_STONE, -1.0)
			mb._box(st, Vector3(c.x, top + 0.25, c.y), Vector3(0.9, 0.5, 0.9), Color(0.66, 0.67, 0.67))


## A guard's or ticket seller's cabin: white panels in a dark frame, windows all round at eye
## height, a door beside the front, a thin roof that stands out.
static func _booth(mb, st, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color, front: int) -> void:
	var top := ground + h
	var trim := Color(0.17, 0.18, 0.20)
	_prism(mb, st, poly, ground - 0.4, ground + 0.12, trim, M_STONE, h)
	_prism(mb, st, poly, ground + 0.12, top - 0.18, wall, M_STONE, h)
	_frame(mb, st, poly, ground + 0.12, top - 0.18, trim, 0.09)
	_slab(mb, st, poly, 0.22, top - 0.18, top, roof)
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < 1.0:
			continue
		var half := f.length * 0.5 - 0.25
		if front >= 0 and i == (front + 1) % poly.size() and f.length < 6.0:
			_leaf(mb, st, f, 0.0, 0.85, ground + 0.05, ground + 2.05, wall.darkened(0.08))
			_pane(mb, st, f, -0.27, 0.27, ground + 1.1, ground + 1.9, 0.07, GLASS, M_DARK)
			continue
		half = minf(half, 1.6)
		_pane(mb, st, f, -half - 0.07, half + 0.07, ground + 0.93, ground + 2.07, 0.03, trim)
		_pane(mb, st, f, -half, half, ground + 1.0, ground + 2.0, 0.05, GLASS, M_LIT if i == front else M_DARK)
		_pane(mb, st, f, -0.03, 0.03, ground + 1.0, ground + 2.0, 0.07, trim)


## Garages, sheds, substations, toilets, boathouses, historic bits and the unknown ones: plastered
## walls with a darker base under an overhanging slab, and the front their use has.
static func _plain(mb, st, use: String, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color, front: int, hsh: int) -> void:
	var top := ground + h
	_prism(mb, st, poly, ground - 0.4, ground + 0.35, wall.darkened(0.2), M_STONE, h)
	_prism(mb, st, poly, ground + 0.35, top - 0.2, wall, M_STONE, h)
	_slab(mb, st, poly, 0.15 if use != "substation" else 0.3, top - 0.2, top, roof)
	if use == "historic" or use == "monument_structure":
		# Old masonry: pilasters at the corners, a cornice, a blind niche in each wall that has the room.
		if h < 1.8:
			return
		_frame(mb, st, poly, ground + 0.35, top - 0.2, wall.lightened(0.1), 0.3)
		_slab(mb, st, poly, 0.1, top - 0.62, top - 0.5, wall.lightened(0.14))
		for i in poly.size():
			var side := Face.new(poly, i)
			if side.length < 1.5:
				continue
			var bays := clampi(int((side.length - 0.6) / 1.9), 1, 6)
			var step := (side.length - 0.6) / bays
			var half := minf(step * 0.5 - 0.22, 0.62)
			for k in bays:
				var u := (k - (bays - 1) * 0.5) * step
				if i == front and k == bays / 2 and h > 2.9:
					_leaf(mb, st, side, u, minf(1.1, half * 2.0), ground + 0.05, ground + 2.2, Color(0.20, 0.17, 0.15))
					continue
				_pane(mb, st, side, u - half, u + half, ground + 0.7, top - 0.95, 0.025, wall.darkened(0.2))
				_pane(mb, st, side, u - half * 0.6, u + half * 0.6, top - 0.95, top - 0.78, 0.025, wall.darkened(0.2))
		return
	if front < 0:
		return
	var f := Face.new(poly, front)
	var high := minf(2.15, h - 0.45)
	match use:
		"garage":
			_garage(mb, st, poly, f, ground, top, high, wall, roof, GARAGE_DOORS[hsh % GARAGE_DOORS.size()])
		"substation":
			# Steel louvred double doors with the yellow warning plate, a grille on the sides.
			_doors(mb, st, f, ground, high, STEEL.lightened(0.08), 1.7, 3)
			_pane(mb, st, f, 0.2, 0.52, ground + 1.36, ground + 1.62, 0.09, Color("#e9bb2d"))
			for i in poly.size():
				var side := Face.new(poly, i)
				if i == front or side.length < 1.6:
					continue
				for r in 4:
					_pane(mb, st, side, -0.6, 0.6, top - 0.95 + r * 0.15, top - 0.87 + r * 0.15, 0.03, STEEL)
		"toilet":
			_leaf(mb, st, f, 0.0, 1.0, ground + 0.05, ground + high, wall.lightened(0.3))
			_word(mb, st, f, "WC", 0.0, top - 0.42, 0.06, f.length - 0.4, 0.3, Color("#fff1cf"))
		_:
			# A shed, an annex, a boathouse: a wooden door, and a small window where there is room.
			var wood: Color = GARAGE_DOORS[(hsh / 5) % GARAGE_DOORS.size()]
			var beside := 0.0 if f.length < 3.2 else -f.length * 0.25
			_leaf(mb, st, f, beside, 1.0, ground + 0.05, ground + high, wood)
			for i in poly.size():
				var side := Face.new(poly, i)
				if side.length < 2.2 or (i == front and beside == 0.0):
					continue
				var u := side.length * 0.22 if i == front else 0.0
				_pane(mb, st, side, u - 0.5, u + 0.5, ground + 1.15, minf(ground + 1.95, top - 0.4), 0.03, Color(0.88, 0.87, 0.82))
				_pane(mb, st, side, u - 0.42, u + 0.42, ground + 1.23, minf(ground + 1.87, top - 0.48), 0.05, GLASS, M_DARK)


## A garage's or a garage row's walls: doors on the front and on every wall beside it that looks the
## same way (a stepped row has one wall for each box), and on the blind walls, which the street often
## sees, a pier between the boxes, an air grille in each, and a tin edge along the roof.
static func _garage(mb, st, poly: PackedVector2Array, front: Face, ground: float, top: float, high: float,
		wall: Color, roof: Color, door: Color) -> void:
	for i in poly.size():
		var f := Face.new(poly, i)
		if f.length < 1.5:
			continue
		if f.out.dot(front.out) > 0.94 and f.length > 2.2:
			_doors(mb, st, f, ground, high, door, 2.35, 12)
			continue
		var boxes := maxi(1, roundi(f.length / 2.9))
		var step := f.length / boxes
		for k in boxes + 1:
			var u := clampf((k - boxes * 0.5) * step, -f.length * 0.5 + 0.16, f.length * 0.5 - 0.16)
			_brick(mb, st, f, u - 0.16, u + 0.16, ground, top - 0.2, 0.0, 0.08, wall.darkened(0.16))
		for k in boxes:
			var u := (k - (boxes - 1) * 0.5) * step
			if step > 1.6:
				_pane(mb, st, f, u - 0.34, u + 0.34, top - 0.72, top - 0.46, 0.03, roof.darkened(0.35))
				_pane(mb, st, f, u - 0.34, u + 0.34, top - 0.61, top - 0.57, 0.045, wall.lightened(0.1))


## Walls of `poly` from y0 to y1 in one material (UV = metres along / up, UV2 = (mode, top)).
static func _prism(mb, st, poly: PackedVector2Array, y0: float, y1: float, col: Color, mode: float, top: float) -> void:
	if y1 <= y0 + 0.01 or poly.size() < 3:
		return
	mb._uv2 = Vector2(mode, top)
	var run := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var e := b - a
		var length := e.length()
		if length < 0.05:
			continue
		var n := Vector3(e.y, 0.0, -e.x).normalized()
		mb._tri(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), n, col,
				Vector2(run, y0), Vector2(run + length, y0), Vector2(run + length, y1))
		mb._tri(st, Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, col,
				Vector2(run, y0), Vector2(run + length, y1), Vector2(run, y1))
		run += length


## A lit poster light box (0.9 m wide, 0.12 m deep) standing 0.06 m proud of the outline's
## most westward wall, centred on it; its face is lit shop glass (M_PAVILION 0.90: warm white
## after dusk), its frame plain dark steel.
static func _poster_box(mb, st, poly: PackedVector2Array, y0: float, y1: float, top: float) -> void:
	var c := Vector2.ZERO
	for p in poly:
		c += p
	c /= poly.size()
	var best := -1
	var best_x := INF
	for i in poly.size():
		var m := (poly[i] + poly[(i + 1) % poly.size()]) * 0.5
		if m.x < best_x:
			best_x = m.x
			best = i
	var a := poly[best]
	var b := poly[(best + 1) % poly.size()]
	var along := (b - a).normalized()
	var mid := (a + b) * 0.5
	var out := (mid - c).normalized()
	out = (out - along * out.dot(along)).normalized()
	var base := mid + out * 0.06
	var hw := along * 0.45
	var box := PackedVector2Array([base - hw, base + hw, base + hw + out * 0.12, base - hw + out * 0.12])
	if Geometry2D.is_polygon_clockwise(box) != Geometry2D.is_polygon_clockwise(poly):
		box.reverse()
	_prism(mb, st, box, y0, y1, Color(0.95, 0.86, 0.30), M_PAVILION + 0.90, top)
	_slab(mb, st, box, 0.03, y1, y1 + 0.05, Color(0.18, 0.19, 0.21))


## A low park pavilion: a dark plinth, cream piers between dark glazed bays (lit shop glass after
## dusk), a yellow fascia band proud of the wall and a dark roof slab with an overhang. Long
## walls get a bay every ~2.6 m, short ones a single bay. Everything is the building surface's
## own material (no new draw call, no light); the glass is the M_PAVILION lit mode.
static func _pavilion(mb, st, poly: PackedVector2Array, ground: float, h: float, wall: Color, roof: Color) -> void:
	var top := ground + h
	var sill := ground + 0.35
	var head := top - 0.75
	_prism(mb, st, poly, ground - 0.4, sill, Color(0.36, 0.37, 0.39), M_STONE, h)
	_prism(mb, st, poly, sill, head, wall, M_STONE, h)
	var fascia := _inset(poly, -0.08)
	_prism(mb, st, fascia, head, top - 0.2, Color(1.0, 0.74, 0.06), M_STONE, h)
	_slab(mb, st, poly, 0.35, top - 0.2, top, roof)
	var glass := Color(0.20, 0.27, 0.31)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var e := b - a
		var length := e.length()
		if length < 1.2:
			continue
		var bays := maxi(1, roundi(length / 2.6))
		var n2 := Vector2(e.y, -e.x).normalized()
		var n := Vector3(n2.x, 0.0, n2.y)
		var step := length / bays
		var pier := 0.32
		mb._uv2 = Vector2(M_PAVILION + 0.90, h)
		for k in bays:
			var t0 := (k * step + pier * 0.5) / length
			var t1 := ((k + 1) * step - pier * 0.5) / length
			var p0 := a + e * t0 + n2 * 0.05
			var p1 := a + e * t1 + n2 * 0.05
			var w := (t1 - t0) * length
			mb._tri(st, Vector3(p0.x, sill + 0.2, p0.y), Vector3(p1.x, sill + 0.2, p1.y), Vector3(p1.x, head - 0.12, p1.y), n, glass,
					Vector2(0, sill), Vector2(w, sill), Vector2(w, head))
			mb._tri(st, Vector3(p0.x, sill + 0.2, p0.y), Vector3(p1.x, head - 0.12, p1.y), Vector3(p0.x, head - 0.12, p0.y), n, glass,
					Vector2(0, sill), Vector2(w, head), Vector2(0, head))
	mb._uv2 = Vector2(M_STONE, h)


## Horizontal bands of two colours from y0 to y1, `step` metres each (slats, louvres, grilles).
static func _bands(mb, st, poly: PackedVector2Array, y0: float, y1: float, a: Color, b: Color, step: float, top: float) -> void:
	var y := y0
	var k := 0
	while y < y1 - 0.01:
		_prism(mb, st, poly, y, minf(y + step, y1), a if k % 2 == 0 else b, M_STONE, top)
		y += step
		k += 1


## A roof slab over `poly` grown by `over` metres, from y0 to y1 (edges and top).
static func _slab(mb, st, poly: PackedVector2Array, over: float, y0: float, y1: float, col: Color) -> void:
	var grown := _inset(poly, -over)
	_prism(mb, st, grown, y0, y1, col.lightened(0.08), M_STONE, y1)
	mb._uv2 = Vector2(M_STONE, -1.0)
	mb._fill(st, grown, y1, col)
	# The underside, seen from below the overhang.
	var idx := Geometry2D.triangulate_polygon(grown)
	for i in range(0, idx.size(), 3):
		var a := grown[idx[i]]
		var b := grown[idx[i + 1]]
		var c := grown[idx[i + 2]]
		mb._tri(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), Vector3.DOWN, col.darkened(0.3))


## Thin posts at the footprint's corners (at most 8; a long outline gets them every ~4 m).
static func _posts(mb, st, poly: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	var spots := PackedVector2Array()
	var inner := _inset(poly, 0.25)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		spots.append(a)
		var steps := int(a.distance_to(b) / 4.0)
		for k in range(1, steps):
			spots.append(a.lerp(b, float(k) / steps))
		if spots.size() > 16:
			break
	mb._uv2 = Vector2(M_STONE, y1)
	for p in spots:
		mb._box(st, Vector3(p.x, (y0 + y1) * 0.5 - 0.2, p.y), Vector3(0.12, y1 - y0 + 0.4, 0.12), col)


## A pyramid roof over `poly` from its eave y0 to an apex y1.
static func _pyramid(mb, st, poly: PackedVector2Array, y0: float, y1: float, col: Color) -> void:
	var c := Vector2.ZERO
	for p in poly:
		c += p
	c /= poly.size()
	var grown := _inset(poly, -0.2)
	mb._uv2 = Vector2(M_STONE, -1.0)
	var apex := Vector3(c.x, y1, c.y)
	for i in grown.size():
		var a := grown[i]
		var b := grown[(i + 1) % grown.size()]
		var pa := Vector3(a.x, y0, a.y)
		var pb := Vector3(b.x, y0, b.y)
		var n := (pb - pa).cross(apex - pa).normalized()
		if n.y < 0.0:
			n = -n
		mb._tri(st, pa, pb, apex, n, col)


## `poly` moved in by `d` metres (out for a negative d); the polygon itself when that fails.
static func _inset(poly: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := Geometry2D.offset_polygon(poly, -d, Geometry2D.JOIN_MITER)
	if out.is_empty() or (out[0] as PackedVector2Array).size() < 3:
		return poly
	var best: PackedVector2Array = out[0]
	if not Geometry2D.is_polygon_clockwise(poly) == Geometry2D.is_polygon_clockwise(best):
		best.reverse()
	return best
