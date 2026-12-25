extends "res://scripts/landmarks/shared.gd"
## The Visitation convent's work yard on Karowa (F 2026-12-22, Karowa still-shot pilot, job 3b;
## spec docs/landmarks/specs/karowa_yard.md). Until now these were seven generic OSM outbuildings
## from the zone house types (yellow blocks with garage doors, grey pitched lids). The 3D Tiles
## (h000, h090, h270 of refs/karowa_yards_t, top view) show low white houses with steep red tile
## roofs round a small work yard: a long range going down towards the viaduct, a square house with a
## pyramid roof and an arched gate, a low lean-to range along the plot's wall, the red-roofed gatehouse at the corner stays the map's and
## an an open timber shed with wood piles.
##
## One quiet site, `karowa_yard`, whose zone is the seven outlines (they are no longer drawn as
## street buildings); each piece is a rectangle in its own frame (`YARD`), a prism of plaster walls with
## small windows and a gable, hip or low lean roof. The big dark pyramid-roofed house (3256) is
## `_yard_pyramid_house`.

const YARD_AT := [Vector2(-451.3, -899.5), Vector2(-427.9, -899.1), Vector2(-425.2, -892.8), Vector2(-432.9, -884.2),
		Vector2(-426.9, -868.9), Vector2(-405.8, -904.1), Vector2(-402.6, -888.5)]

const PLASTER := Color("#efeadc")
const TRIM := Color("#f6f2e6")
const TILE := Color("#9e4a3c")
const LEAN_GREY := Color("#7f8386")
const TIMBER := Color("#8a6a45")
const GLASS_DARK := Color("#3a4350")

## One row per piece: `c` centre, `ang` degrees (the long axis), `L` and `W` the plan size, `eave`
## wall height over the ground, `roof` gable/hip/lean, `rise` the roof's height, `roof_col`, `win`
## windows on the long faces, `gate` an arched gate on a short face.
const YARD := [
	{"id": "lean", "c": Vector2(-451.3, -899.5), "ang": 61.2, "L": 29.3, "W": 5.9, "eave": 3.4, "roof": "gable", "rise": 1.3,
			"roof_col": LEAN_GREY, "win": false},
	{"id": "long", "c": Vector2(-427.9, -899.1), "ang": 149.0, "L": 30.4, "W": 9.6, "eave": 5.2, "roof": "gable", "rise": 4.3,
			"roof_col": TILE, "win": true},
	{"id": "annex", "c": Vector2(-425.2, -892.8), "ang": 149.2, "L": 9.8, "W": 4.3, "eave": 3.3, "roof": "gable", "rise": 1.9,
			"roof_col": TILE, "win": true},
	{"id": "square", "c": Vector2(-432.9, -884.2), "ang": 149.0, "L": 12.3, "W": 11.0, "eave": 5.4, "roof": "hip", "rise": 4.6,
			"roof_col": TILE, "win": true, "gate": true},
	{"id": "south", "c": Vector2(-426.9, -868.9), "ang": 59.7, "L": 23.8, "W": 17.9, "eave": 5.6, "roof": "hip", "rise": 3.8,
			"roof_col": TILE, "win": true},
]


func _find_karowa_yard() -> void:
	var zones: Array = []
	for at: Vector2 in YARD_AT:
		var q := _outline_at(at)
		if q.size() >= 3 and not zones.has(q):
			zones.append(q)
	_add_site("karowa_yard", zones)
	if not sites.is_empty() and sites[-1]["key"] == "karowa_yard":
		sites[-1]["quiet"] = true


func _build_karowa_yard(site: Dictionary) -> void:
	_mode = M_STONE
	for p: Dictionary in YARD:
		_yard_piece(p)
	_yard_pyramid_house()
	_yard_shed()
	_yard_wood_piles()


## One white house or range: walls, the roof, small windows on the long faces.
func _yard_piece(p: Dictionary) -> void:
	var c: Vector2 = p["c"]
	var ang := deg_to_rad(float(p["ang"]))
	_o = c
	_a = Vector2(cos(ang), sin(ang))
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(c.x, c.y)
	var g := _g
	var L: float = p["L"]
	var W: float = p["W"]
	var eave: float = p["eave"]
	var none := Color(0, 0, 0, 0)
	var ring := _rect(0.0, 0.0, L * 0.5, W * 0.5)
	# the walls from a metre under the ground (a slope shows no gap) up to the eave
	_prism(ring, g - 1.0, g + eave, PLASTER, none, M_STONE)
	_collide(ring)
	var roof_col: Color = p["roof_col"]
	if p["roof"] == "hip":
		_hip(0.0, 0.0, L * 0.5 + 0.35, W * 0.5 + 0.35, g + eave, float(p["rise"]), roof_col)
	else:
		_gable(-L * 0.5 - 0.3, L * 0.5 + 0.3, 0.0, W * 0.5 + 0.3, g + eave, float(p["rise"]), PLASTER, roof_col)
	# eaves line and plinth
	var plinth := Color("#c9c2b2")
	_prism(_rect(0.0, 0.0, L * 0.5 + 0.06, W * 0.5 + 0.06), g - 1.0, g + 0.55, plinth, none, M_STONE)
	if p["win"]:
		for k in 4:
			var a := ring[k]
			var b := ring[(k + 1) % 4]
			var long_face := a.distance_to(b) > maxf(L, W) * 0.7
			if not long_face:
				continue
			var out := _out(ring, a, b)
			var w := kit_front_out(a, b, out)
			var bays := maxi(2, roundi((w - 1.6) / 3.0))
			kit_window_grid(0.8, w - 0.8, bays, [g + 1.3], 1.4, Win.SILL, TRIM, GLASS_DARK, 0.5)
			if eave > 4.5:
				kit_window_grid(0.8, w - 0.8, bays, [g + 3.5], 1.3, Win.SILL, TRIM, GLASS_DARK, 0.5)
	if p.get("gate", false):
		# the arched gate in the middle of the south-east short face
		var a2 := ring[1]
		var b2 := ring[2]
		var mid := (a2 + b2) * 0.5
		var out2 := _out(ring, a2, b2)
		_arch_panel(mid, (b2 - a2).normalized(), out2, 1.3, g, g + 2.4, Color("#3a3028"), 0.08, M_STONE)


## An open timber shed: four posts and a monopitch roof of boards at (-405.8, -904.1).
func _yard_shed() -> void:
	var c := Vector2(-405.8, -904.1)
	var ang := deg_to_rad(58.1)
	_o = c
	_a = Vector2(cos(ang), sin(ang))
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(c.x, c.y)
	var g := _g
	var none := Color(0, 0, 0, 0)
	for su: float in [-2.8, 2.8]:
		for sv: float in [-1.0, 1.0]:
			_prism(_rect(su, sv, 0.12, 0.12), g - 0.2, g + 2.4, TIMBER, none, M_STONE)
	_gable(-3.2, 3.2, 0.0, 1.5, g + 2.4, 0.5, TIMBER, TIMBER.darkened(0.15))


## Two stacks of firewood and a woodpile by the shed, the yard's timber.
func _yard_wood_piles() -> void:
	var none := Color(0, 0, 0, 0)
	for at: Vector2 in [Vector2(-433.5, -905.0), Vector2(-437.0, -906.5), Vector2(-440.5, -905.5)]:
		_o = at
		_a = Vector2(cos(0.5), sin(0.5))
		_b = Vector2(-_a.y, _a.x)
		_g = map.terrain_height(at.x, at.y)
		_prism(_rect(0.0, 0.0, 1.3, 0.6), _g - 0.1, _g + 1.0, TIMBER.lightened(0.1), TIMBER.darkened(0.05), M_STONE, M_STONE)
		_collide_low(_rect(0.0, 0.0, 1.3, 0.6), 1.0)


## The big old house (map 3256, "Kalwaria"): cream plaster ground floor, a dark timber upper
## floor under a dark grey-brown pyramid roof with one chimney, and a lower hipped wing.
func _yard_pyramid_house() -> void:
	var c := Vector2(-402.6, -888.5)
	var ang := deg_to_rad(50.1)
	_o = c
	_a = Vector2(cos(ang), sin(ang))
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(c.x, c.y)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var slate := Color("#4f4a46")
	var timber := Color("#4a3a2d")
	var cream := Color("#e6dfcd")
	# main block: u -4.5..4.5, v -7.7..1.3
	var main := _rect(0.0, -3.2, 4.5, 4.5)
	_prism(main, g - 1.0, g + 3.3, cream, none, M_STONE)
	_collide(main)
	_prism(_rect(0.0, -3.2, 4.52, 4.52), g + 3.3, g + 5.7, timber, none, M_STONE)
	_hip(0.0, -3.2, 5.1, 5.1, g + 5.7, 5.2, slate)
	# the lower wing, hipped
	var wing := _rect(0.0, 4.5, 7.0, 3.2)
	_prism(wing, g - 1.0, g + 3.4, cream, none, M_STONE)
	_collide(wing)
	_hip(0.0, 4.5, 7.5, 3.7, g + 3.4, 1.9, slate)
	# the chimney through the main roof
	_prism(_rect(1.2, -3.2, 0.45, 0.45), g + 6.0, g + 10.2, Color("#8a5a48"), Color("#5a4a44"), M_STONE)
	# windows, ground and upper floor, on the four faces of the main block and the wing's long faces
	for k in 4:
		var a := main[k]
		var b := main[(k + 1) % 4]
		var w := kit_front_out(a, b, _out(main, a, b))
		kit_window_grid(1.0, w - 1.0, 3, [g + 1.0], 1.5, Win.SILL, TRIM, GLASS_DARK, 0.5)
		kit_window_grid(1.0, w - 1.0, 3, [g + 3.9], 1.3, Win.SILL, Color("#8a7660"), GLASS_DARK, 0.5)
	for k in [0, 2]:
		var a := wing[k]
		var b := wing[k + 1]
		var w := kit_front_out(a, b, _out(wing, a, b))
		kit_window_grid(1.0, w - 1.0, 4, [g + 1.0], 1.5, Win.SILL, TRIM, GLASS_DARK, 0.5)
