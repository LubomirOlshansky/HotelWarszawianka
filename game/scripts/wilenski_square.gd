extends "res://scripts/place.gd"
## Dworzec Wileński's crossing: what stands and who waits on its corners (F, 2026-12-22, the still
## reel; Google's 3D view and Mapillary street photos). On the mall's corner, in front of its white
## nose: the round flight of low granite steps, the row of clipped round shrubs along Targowa, towers
## of red flowers at the kerb, the stone ring round the green island, benches, a flower stall, a
## pretzel cart and the corner café's tables. Beside the metro's glass roofs: the pale concrete lift
## houses. And the people: at the metro, the crossings and the stalls, on the steps, and a few by the
## church, who only stand and look.
## The blue glass roofs themselves are the metro entrances' "shard" (storefronts.gd, props.gd), the
## mall is the landmark site `galeria_wilenska`. The lift houses are solid; the rest is drive-through
## like the map's benches. Static: one mesh poured, the parasols a second one that Zima hides.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const GRANITE := Color("#c9c4b9")
const GRANITE_EDGE := Color("#8f8b83")
const CONCRETE := Color("#cbc6bb")
const CONCRETE_CAP := Color("#a5a199")
const SHRUB := Color("#35593a")
const SHRUB_HI := Color("#47724a")
const RED_BLOOM := Color("#a52a35")
const PIGEON := Color("#6f7580")
const TROUSERS: Array[Color] = [Color("#2f3440"), Color("#3f4a5c"), Color("#4a4038"), Color("#26292f")]
const COATS: Array[Color] = [Color("#3c647c"), Color("#9b533a"), Color("#547354"), Color("#c2a14d"), Color("#58455e"),
		Color("#b34a4a"), Color("#d8d2c4"), Color("#33424f"), Color("#7b8a93"), Color("#a07d55")]

## The round steps: their centre, the outer tread's radius, the arc (radians from east, towards
## south) and the straight mapped flight that crosses them, left clear.
const STEPS_AT := Vector2(800.3, -2287.3)
const STEPS_R := 13.5
const STEPS_FROM := 2.05
const STEPS_TO := 4.25
const STEPS_ROWS := 5
const STEPS_GOING := 0.62
const FLIGHT := Rect2(783.5, -2289.0, 9.5, 4.0)

const SHRUB_FROM := Vector2(779.8, -2271.5)
const SHRUB_TO := Vector2(797.0, -2245.0)
const SHRUBS := 13
## The red flower towers at the crossing's kerbs: the mall's corner, then the church's.
const FLOWERS: Array[Vector2] = [Vector2(774.6, -2290.6), Vector2(775.0, -2287.6), Vector2(775.6, -2284.6), Vector2(776.4, -2281.6),
		Vector2(691.4, -2299.6), Vector2(691.2, -2316.0)]
## The lift houses: middle and turn, on OSM's `elevator_housing` outlines that the scanned roofs hide
## (small_buildings.gd draws none here). The lifts beside refs 4 and 6 stand under their glass.
const LIFTS := [[Vector2(778.9, -2277.8), 0.58], [Vector2(703.0, -2330.6), 0.62], [Vector2(762.0, -2235.1), 0.58],
		[Vector2(817.9, -2313.9), 0.58]]
const RING_AT := Vector2(816.0, -2260.5)
const RING_R := Vector2(5.0, 3.6)
## Where people stand: position and the way they face (radians).
const PEOPLE := [
	# Round the metro's glass and the crossing.
	[784.6, -2293.6, 1.9], [785.7, -2294.4, -1.2], [779.6, -2284.6, 0.6], [779.4, -2290.8, 1.6], [778.8, -2289.6, 1.5],
	[799.2, -2259.2, 2.6], [797.8, -2258.4, -0.6], [787.4, -2262.0, 0.3], [806.2, -2308.6, 2.4], [789.6, -2305.2, 0.8],
	# At the flower stall and the pretzel cart.
	[800.2, -2272.4, -1.3], [799.6, -2271.0, -1.7], [783.7, -2284.7, 3.0], [785.1, -2285.1, 3.3],
	# On the round steps.
	[789.0, -2294.6, 1.6], [787.6, -2282.4, 1.4], [790.6, -2277.8, 1.0],
	# The corner opposite, by the bank of the metro's roofs, and the island between the tracks.
	[745.2, -2324.7, 0.4], [746.5, -2325.3, 0.9], [747.9, -2326.0, -2.0], [701.0, -2281.7, 1.4], [702.0, -2280.2, -1.8],
	[756.6, -2240.6, 2.2], [759.0, -2241.9, -0.8],
	# By the church: they stand apart and look up at it.
	[634.6, -2283.4, 2.6], [636.0, -2282.4, 2.6], [648.8, -2280.0, 2.2],
]
const PIGEONS := [[793.4, -2275.6, 0.4], [794.3, -2274.9, 2.0], [793.9, -2276.6, 3.6], [795.2, -2275.8, 5.0], [792.6, -2274.6, 1.1],
		[795.0, -2277.0, 2.7], [785.4, -2298.6, 0.9], [786.2, -2297.8, 3.3], [786.6, -2299.0, 4.4]]

var _st: SurfaceTool


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_round_steps()
	_shrubs()
	for at: Vector2 in FLOWERS:
		_flower_tower(at)
	for lift: Array in LIFTS:
		_lift_house(lift[0], lift[1])
	_green_ring()
	Props.add_long_bench(_st, _xf(Vector2(808.6, -2266.6), 2.5), 3.4)
	Props.add_long_bench(_st, _xf(Vector2(804.6, -2261.6), 2.2), 3.4)
	Props.add_flower_stall(_st, _xf(Vector2(802.6, -2271.4), 1.45))
	_pretzel_cart(Vector2(784.4, -2282.4), 0.1)
	for heater: Vector2 in [Vector2(797.4, -2293.4), Vector2(795.6, -2284.6)]:
		Props.add_patio_heater(_st, _xf(heater, 0.0))
	for i in PEOPLE.size():
		var who: Array = PEOPLE[i]
		var xf := _xf(Vector2(who[0], who[1]), who[2])
		var top: float = map.platform_top(xf.origin.x, xf.origin.z)
		if not is_nan(top):
			xf.origin.y = top  # on the tram island, not in it
		Props.add_person(_st, xf, COATS[i % COATS.size()], TROUSERS[(i * 3) % TROUSERS.size()])
	for bird: Array in PIGEONS:
		_pigeon(Vector2(bird[0], bird[1]), bird[2])
	pour(_st, true, "WilenskiSquare")

	var cafe := SurfaceTool.new()
	cafe.begin(Mesh.PRIMITIVE_TRIANGLES)
	for table: Vector2 in [Vector2(798.6, -2295.4), Vector2(796.0, -2291.2), Vector2(794.9, -2287.0), Vector2(796.4, -2282.4)]:
		Props.add_cafe_set(cafe, _xf(table, 0.96), Color("#2f6b4f"))
	pour_summer(cafe, true, "WilenskiCafe")


## A frame standing on the ground at `at`, turned `yaw`.
func _xf(at: Vector2, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, map.ground_height(at.x, at.y), at.y))


func _box(xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part_code := Props.FIXED) -> void:
	Props.obox(_st, xf * centre, xf.basis, size, colour, part_code)


## Low granite treads in arcs round the mall's corner, each a pale top with a dark riser line, on the
## ground's own slope.
func _round_steps() -> void:
	const PARTS := 14
	for row in STEPS_ROWS:
		var r := STEPS_R - row * STEPS_GOING
		var turn := (STEPS_TO - STEPS_FROM) / PARTS
		for i in PARTS:
			var a := STEPS_FROM + (i + 0.5) * turn
			var at := STEPS_AT + Vector2(cos(a), sin(a)) * r
			if FLIGHT.has_point(at):
				continue
			var xf := _xf(at, -a)
			var length := r * turn - 0.02
			_box(xf, Vector3(0.0, 0.05, 0.0), Vector3(0.44, 0.20, length), GRANITE)
			_box(xf, Vector3(0.27, 0.0, 0.0), Vector3(0.10, 0.22, length), GRANITE_EDGE)


## The clipped round shrubs on Targowa's edge.
func _shrubs() -> void:
	for i in SHRUBS:
		var xf := _xf(SHRUB_FROM.lerp(SHRUB_TO, float(i) / (SHRUBS - 1)), 0.55 + i * 0.7)
		_ball(xf, 0.55, 1.15, SHRUB, SHRUB_HI)


## A round clipped bush: a wide middle and a turned smaller crown.
func _ball(xf: Transform3D, y: float, across: float, colour: Color, top: Color) -> void:
	_box(xf, Vector3(0.0, y, 0.0), Vector3(across, across * 0.62, across), colour)
	var turned := Transform3D(xf.basis * Basis(Vector3.UP, PI / 4.0), xf.origin)
	_box(turned, Vector3(0.0, y, 0.0), Vector3(across * 0.94, across * 0.84, across * 0.94), colour.lightened(0.05))
	_box(xf, Vector3(0.0, y + across * 0.44, 0.0), Vector3(across * 0.66, across * 0.2, across * 0.66), top)


## The city's flower tower: a dark tub and four tiers of red bloom, narrower to the top.
func _flower_tower(at: Vector2) -> void:
	var xf := _xf(at, at.x)
	_box(xf, Vector3(0.0, 0.25, 0.0), Vector3(1.1, 0.5, 1.1), Color("#4b4f55"))
	for tier in 4:
		var turned := Transform3D(xf.basis * Basis(Vector3.UP, tier * PI / 4.0), xf.origin)
		var across := 1.25 - tier * 0.26
		_box(turned, Vector3(0.0, 0.72 + tier * 0.42, 0.0), Vector3(across, 0.44, across),
				RED_BLOOM.lightened(0.08 * (tier % 2)) if tier != 0 else SHRUB_HI)


## A metro lift's house: pale concrete on three sides, a glazed door with its lit M side, an open top.
func _lift_house(at: Vector2, yaw: float) -> void:
	var xf := _xf(at, yaw)
	var size := Vector3(2.7, 4.1, 3.2)
	_box(xf, Vector3(0.0, size.y * 0.5 - 0.2, 0.0), Vector3(size.x, size.y + 0.4, size.z), CONCRETE)
	_box(xf, Vector3(0.0, size.y + 0.05, 0.0), Vector3(size.x + 0.12, 0.12, size.z + 0.12), CONCRETE_CAP)
	_box(xf, Vector3(0.0, size.y + 0.12, 0.0), Vector3(size.x - 0.7, 0.06, size.z - 0.7), Color("#3c3f44"))
	for side: float in [-1.0, 1.0]:
		_box(xf, Vector3(0.0, 1.35, side * (size.z * 0.5 + 0.03)), Vector3(1.7, 2.6, 0.06), Color("#1b5fae"), Models.LIT_WINDOW)
	for side: float in [-1.0, 1.0]:
		_box(xf, Vector3(side * (size.x * 0.5 + 0.04), 3.2, 0.0), Vector3(0.08, 0.8, 0.8), Color("#f0c022"), Models.LIT_SIGN)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var solid := BoxShape3D.new()
	solid.size = size
	shape.shape = solid
	body.add_child(shape)
	body.transform = xf * Transform3D(Basis.IDENTITY, Vector3(0.0, size.y * 0.5, 0.0))
	part(body)


## The stone ring round the green island in front of the doors, and the low shrubs inside it.
func _green_ring() -> void:
	const PARTS := 16
	for i in PARTS:
		var a := TAU * (i + 0.5) / PARTS
		var at := RING_AT + Vector2(cos(a) * RING_R.x, sin(a) * RING_R.y)
		var ahead := Vector2(-sin(a) * RING_R.x, cos(a) * RING_R.y)
		var length := ahead.length() * TAU / PARTS - 0.02
		_box(_xf(at, atan2(ahead.x, ahead.y)), Vector3(0.0, 0.2, 0.0), Vector3(0.42, 0.5, length), GRANITE)
		if i % 2 == 0:
			_ball(_xf(RING_AT.lerp(at, 0.72), a), 0.42, 0.95, SHRUB, SHRUB_HI if i % 4 == 0 else RED_BLOOM)


## A pretzel cart, as on every Warsaw corner: a blue box on wheels, the rings on their rail, a lit board.
func _pretzel_cart(at: Vector2, yaw: float) -> void:
	var xf := _xf(at, yaw)
	var blue := Color("#2b5f8f")
	_box(xf, Vector3(0.0, 0.75, 0.0), Vector3(1.7, 0.8, 0.8), blue)
	_box(xf, Vector3(0.0, 1.40, 0.0), Vector3(1.6, 0.5, 0.7), Color("#f3cf8a"), Models.LIT_WINDOW)
	for k in 5:
		_box(xf, Vector3(-0.6 + 0.3 * k, 1.34, -0.37), Vector3(0.22, 0.24, 0.08), Color("#b5702c"))
	_box(xf, Vector3(0.0, 1.71, 0.0), Vector3(1.9, 0.18, 1.0), Color("#f4efe2"))
	for side: float in [-1.0, 1.0]:
		_box(xf, Vector3(side * 0.6, 0.24, 0.0), Vector3(0.12, 0.48, 0.9), Color("#26282c"))
	const WORD := "PRECLE"
	const PX := 0.05
	_box(xf, Vector3(0.0, 2.02, -0.3), Vector3(1.8, 0.44, 0.05), blue)
	var up := 2.02 + (PixelFont.BODY + 3.5) * PX
	PixelFont.add_quads(_st, WORD, xf * Vector3(PixelFont.width(WORD) * PX * 0.5, up, -0.34),
			xf.basis.orthonormalized() * Vector3.LEFT, Vector3.DOWN, PX, Color("#f4efe2"), Models.LIT_SIGN)


func _pigeon(at: Vector2, yaw: float) -> void:
	var xf := _xf(at, yaw)
	_box(xf, Vector3(0.0, 0.17, 0.0), Vector3(0.16, 0.16, 0.34), PIGEON)
	_box(xf, Vector3(0.0, 0.31, -0.16), Vector3(0.10, 0.14, 0.11), PIGEON.darkened(0.25))
