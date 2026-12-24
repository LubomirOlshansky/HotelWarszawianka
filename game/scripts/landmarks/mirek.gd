extends "res://scripts/landmarks/shared.gd"
## Warsztat u Mirka, Mirek's tuning workshop on Emilii Plater (F, 2026-12-22: "the empty lot by the
## stop, between the two high-rises: a really awesome garage, cars standing beside it, lifts; you drive
## in and do the upgrades"; spec docs/landmarks/specs/warsztat_mirka.md). An invented business on a real
## empty plot: the slab of the pavilion taken down between InterContinental and the Warsaw Financial
## Center, fenced off today. Until build 22 it stood on Grzybowska, hidden behind a slab block. One link of
## landmarks.gd's base chain (TD-10): it uses this file, common.gd and the facade kit, never another
## area. garage.gd owns the game side (SPOT is this frame's WM_PAD, check_garage.gd holds them together).
##
## The frame: u along Emilii Plater's southbound carriageway (WM_A, north to south), v away from it into
## the plot (west); WM_O is the carriageway's middle. From the street, right to left:
##  - the **car tower** (u -33..-22, at the back): eight open floors, two cars on each, a lift shaft
##    between them with a car on its way up, U MIRKA round the crown and the maps' spanner on top. 30 m:
##    the third high-rise between the two real ones, and what the player steers for from afar;
##  - the **hall** (u -21..5, 6.6 m): graphite cladding, four roller doors in hazard frames, one shut and
##    tagged, three open and lit with a car up on a lift in each; CHIP TUNING on the fascia; on the roof
##    the meme: a cream hatchback parked at the edge and ZROBI SIĘ! ("it'll get done!");
##  - the **drive-in bay** (u 6..18): a portal with WARSZTAT U MIRKA, five steel ribs with neon tubes and
##    no roof, so the camera sees the car all the way in; at its end the lift platform on a lit ring
##    (WM_PAD) where Mirek's screen opens, tool wall and crossed light behind it;
##  - the **lot** (u 19..33): four cars for sale on marked spots (WM_SALE) under KOMIS, and behind them
##    the Bawarka in its puddle (OLEJ DO BAWARKI), the stripped car and Mirek's office of two containers.
## In front of the hall his customers' cars wait, underglow on. Everything is the city's building surface
## (+0 draw calls); every light is M_LAMP; the words are the landmark neon MultiMesh's (night only).

const WM_O := Vector2(-1449.2, 102.45)
const WM_A := Vector2(0.3245, 0.9459)
## The lift platform's middle in the drive-in bay: garage.gd SPOT.
const WM_PAD := Vector2(12.0, 41.0)
## The way out for a test drive (the money plan's part 1) and where it comes back to: a point on the apron
## between the portal and the pavement, the car facing the street.
const WM_WAY_OUT := Vector2(12.0, 26.0)
## The cars for sale: [u, v, heading (degrees from -v, towards the road, + turns to +u)].
const WM_SALE := [Vector3(21.6, 27.0, -8.0), Vector3(25.2, 27.0, -8.0), Vector3(28.8, 27.0, -8.0), Vector3(32.0, 27.0, -8.0)]
## The customers' cars on the forecourt before the hall: u, v, heading, body, underglow (no alpha: none).
const WM_GUESTS := [[-19.0, 27.6, 28.0, Color("#7a3cc8"), Color(1.0, 0.25, 0.75)], [-14.6, 27.6, 28.0, Color("#2fae7a"), Color(0.2, 0.9, 1.0)],
		[-10.2, 27.6, 28.0, Color("#d8d4cc"), Color(0, 0, 0, 0)], [-5.8, 27.6, 28.0, Color("#e0a020"), Color(1.0, 0.25, 0.75)],
		[-1.4, 27.6, 28.0, Color("#3a6fd0"), Color(0.2, 0.9, 1.0)]]
## The hall: u0, u1, v0 (the front), v1 (the back), and its height.
const WM_HALL := [-21.0, 5.0, 34.0, 48.0]
const WM_H := 6.6
## The doors: [u0, u1, how] ("shut", "open"), 4.4 m tall; a lift stands behind each open one.
const WM_DOORS := [[-20.1, -15.1, "shut"], [-13.7, -8.7, "open"], [-7.3, -2.3, "open"], [-0.9, 4.1, "open"]]
const WM_LIFT_V := 37.2
const WM_DOOR_H := 4.4
## The drive-in bay: u0, u1, v0 (the portal), v1 (the tool wall's back).
const WM_BAY := [6.0, 18.0, 31.0, 48.0]
## The ribs over the bay at these v, their height, and their tubes' colours in turn.
const WM_RIBS := [34.4, 37.8, 41.2, 44.6]
const WM_RIB_H := 6.4
## The car tower: u0, u1, v0, v1, its floors and one floor's height.
const WM_TOWER := [-33.0, -22.0, 36.6, 47.6]
const WM_FLOORS := 8
const WM_FLOOR_H := 3.2
## F 2026-11-24 ("memes about tuning: BMWs that drink oil, chip tuning"): the Bawarka (the game's
## parody of the Bavarian saloon) bonnet up in its own puddle of oil: [u, v, heading]; its board's v.
const WM_BAWARKA := Vector3(22.8, 37.6, 90.0)
const WM_OIL_V := 40.4
const WM_WRECK := Vector3(30.2, 38.4, 75.0)
const WM_ROOF_CAR := Vector3(-15.0, 36.3, 25.0)
## Mirek's office, two containers one on the other: u0, u1, v0, v1.
const WM_OFFICE := [26.4, 32.4, 44.9, 47.4]
## The concrete's lift over the ground.
const WM_LIFT := 0.07
## The whole site (the zone, no trees in it).
const WM_PLOT := [-33.6, 33.6, 22.4, 48.5]
## The ground taken from the map: the plot with the hoarding round it.
const WM_OPEN := [-34.6, 34.6, 21.8, 49.4]
## The roadside sign: its u, its v0..v1 across the road's direction, the board's bottom and top over the
## ground. Both faces look along Emilii Plater.
const WM_TOTEM := [-30.6, 22.9, 30.7, 6.2, 10.7]
## The spanner of the maps' icon on the hall's roof, for the camera above and the helicopter: u, v, radius.
const WM_ROOF_SPANNER := Vector3(-4.0, 41.5, 3.6)
## The lit chevrons from the pavement to the portal: their v.
const WM_ARROWS := [23.2, 25.4, 27.6]
const WM_PORSZA_RED := Color("#cf2230")

const WM_WALL := Color("#363b46")
const WM_RIB := Color("#474d5a")
const WM_ROOF := Color("#3b3d42")
const WM_INSIDE := Color("#c5c9cf")
const WM_FLOOR := Color("#7d8794")
const WM_CONCRETE := Color("#6a6b6d")
const WM_DOOR := Color("#8d929b")
const WM_SLAT := Color("#6d727b")
const WM_HAZARD := Color("#ffc21a")
const WM_BLACK := Color("#141417")
const WM_WHITE := Color("#ecebe6")
const WM_BOARD := Color("#12151d")
const WM_BLUE := Color("#5aa0ff")  # garage.gd GARAGE_COLOUR: the bay, the door's frame, the fascia's edges
const WM_PINK := Color(1.0, 0.25, 0.7)
const WM_CYAN := Color(0.2, 0.9, 1.0)
const WM_YELLOW := Color(1.0, 0.85, 0.15)
const WM_WARM := Color(1.0, 0.92, 0.75)
const WM_TYRE := Color("#1c1c1f")
const WM_GLASS := Color("#1a2230")
const WM_PRIMER := Color("#8e8a80")
const WM_RUST := Color("#7a4a2c")


func _wm_frame() -> void:
	_o = WM_O
	_a = WM_A.normalized()
	_b = Vector2(-_a.y, _a.x)


## A point of the frame in map metres (check_garage.gd: SPOT is WM_PAD's).
static func mr_world(u: float, v: float) -> Vector2:
	var a := WM_A.normalized()
	return WM_O + a * u + Vector2(-a.y, a.x) * v


## The ground a thing at (u, v) of the yard stands on (its concrete is draped).
func _wm_level(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y) + WM_LIFT - 0.05


func _find_warsztat_mirka() -> void:
	_wm_frame()
	var plot := _urect(WM_PLOT[0], WM_PLOT[1], WM_PLOT[2], WM_PLOT[3])
	_add_site("warsztat_mirka", [plot])
	tree_free.append([plot, 0.0, _box_of([plot])])
	parked_free.append([plot, _box_of([plot])])
	# The empty plot is fenced off with a solid hoarding on all four sides (OpenStreetMap): Mirek took it down.
	var open := _urect(WM_OPEN[0], WM_OPEN[1], WM_OPEN[2], WM_OPEN[3])
	site_free.append([open, _box_of([open])])


func _build_warsztat_mirka(_site: Dictionary) -> void:
	_wm_frame()
	var g := _mean_ground(_urect(WM_HALL[0], WM_HALL[1], WM_HALL[2], WM_HALL[3]))
	_g = g
	_mode = M_STONE
	kit_flood(FLOOD_COOL)  # the walls, brightest low
	_wm_ground()
	_wm_hall(g)
	_wm_front(g)
	_wm_inside(g)
	_wm_roof(g)
	_wm_bay()
	_wm_tower()
	_wm_lot()
	_wm_masts()
	_wm_totem()
	_usign("CHIP TUNING", -8.0, WM_HALL[2] - 0.3, g + 4.95, -_b, 12.0, 1.05, WM_CYAN)
	_usign("ZROBI SIĘ!", -8.2, WM_HALL[2] + 1.05, g + WM_H + 1.05, -_b, 6.2, 0.95, WM_YELLOW)
	_collide(_urect(WM_HALL[0], WM_HALL[1], WM_HALL[2], WM_HALL[3]))
	for c: Array in WM_GUESTS:
		var at := Vector2(c[0], c[1])
		var y := _wm_level(at.x, at.y)
		if (c[4] as Color).a > 0.0:
			_no_roof = true
			_prism(_wm_ring(at, c[2], 2.15, 1.1), y + 0.05, y + 0.085, c[4], c[4], M_LAMP, M_LAMP)
			_no_roof = false
		_wm_hatch(at, c[2], y + 0.05, c[3])
		_collide(_wm_ring(at, c[2], 1.9, 0.9))
	_mode = M_STONE



# --- small kit ---------------------------------------------------------------------------------

## A box turned in the plan: centre `c` (u, v), heading `deg` (0: its length along -v, towards the
## road; + turns towards +u), half length `hl`, half width `hw`. The cars are made of these (`_wm_box`), lit by
## the yard's floodlights at night (M_STONE_LIT).
func _wm_ring(c: Vector2, deg: float, hl: float, hw: float) -> PackedVector2Array:
	var d := Vector2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg)))
	var e := Vector2(-d.y, d.x)
	var out := PackedVector2Array()
	for k: Vector2 in [d * hl - e * hw, d * hl + e * hw, -d * hl + e * hw, -d * hl - e * hw]:
		out.append(_w(c.x + k.x, c.y + k.y))
	return out


func _wm_box(c: Vector2, deg: float, hl: float, hw: float, y0: float, y1: float, col: Color, mode := M_STONE_LIT, top := Color(0, 0, 0, 0)) -> void:
	_prism(_wm_ring(c, deg, hl, hw), y0, y1, col, top if top.a > 0.0 else col.darkened(0.12), mode, mode)


## A point `along` metres ahead of `c` and `side` to its right (heading `deg`), in (u, v).
static func _wm_at(c: Vector2, deg: float, along: float, side: float) -> Vector2:
	var d := Vector2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg)))
	return c + d * along + Vector2(-d.y, d.x) * side


## One flat quad on the front's plane (v), facing the road (-v): u0..u1, y0..y1.
func _wm_face(u0: float, u1: float, v: float, y0: float, y1: float, col: Color, mode := M_STONE) -> void:
	var keep := _mode
	_mode = mode
	var p0 := _w(u0, v)
	var p1 := _w(u1, v)
	var n := Vector3(-_b.x, 0.0, -_b.y)
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), n, col)
	_mode = keep


## A strip on the forecourt's draped concrete (painted or lit), out of the roof grid.
func _wm_paint(u0: float, u1: float, v0: float, v1: float, col: Color, mode := M_STONE) -> void:
	_no_roof = true
	_mode = mode
	_drape_cap(_urect(u0, u1, v0, v1), WM_LIFT + 0.04, col)
	_mode = M_STONE
	_no_roof = false


## A tyre stack (`n` tyres) on a spot, an eight-sided column with a lighter rim on top.
func _wm_tyres(u: float, v: float, y: float, n: int) -> void:
	var c := _w(u, v)
	_prism(_circle(c, 0.36, 8), y, y + 0.24 * n, WM_TYRE, WM_TYRE.lightened(0.12), M_STONE, M_STONE)


## The maps' spanner icon (hud.gd POI_WRENCH: a white spanner on a blue disc) built from flat plates:
## `at` its middle, `x` and `y` the plate's own axes, `n` the way it faces, `r` its radius. The jaw
## points to +x +y.
func _wm_spanner(at: Vector3, x: Vector3, y: Vector3, n: Vector3, r: float) -> void:
	_wm_plate(at, x, y, n, _wm_disc(Vector2.ZERO, r * 1.1, 20), WM_BLACK, M_STONE)
	_wm_plate(at + n * 0.08, x, y, n, _wm_disc(Vector2.ZERO, r, 20), WM_BLUE, M_LAMP)
	var d := Vector2(0.7071, 0.7071)
	var e := Vector2(-0.7071, 0.7071)
	_wm_plate(at + n * 0.16, x, y, n, [(-d * 0.62 - e * 0.13) * r, (d * 0.3 - e * 0.13) * r, (d * 0.3 + e * 0.13) * r, (-d * 0.62 + e * 0.13) * r], WM_WHITE, M_LAMP)
	_wm_plate(at + n * 0.2, x, y, n, _wm_disc(-d * 0.62 * r, r * 0.17, 10), WM_WHITE, M_LAMP)
	_wm_plate(at + n * 0.24, x, y, n, _wm_disc(d * 0.42 * r, r * 0.36, 14), WM_WHITE, M_LAMP)
	_wm_plate(at + n * 0.32, x, y, n, [(d * 0.42 - e * 0.13) * r, (d * 0.84 - e * 0.13) * r, (d * 0.84 + e * 0.13) * r, (d * 0.42 + e * 0.13) * r], WM_BLUE, M_LAMP)


static func _wm_disc(c: Vector2, r: float, n: int) -> Array:
	var out: Array = []
	for k in n:
		out.append(c + Vector2.from_angle(TAU * k / n) * r)
	return out


## One flat convex plate (`pts` in the axes `x`, `y` about `at`), facing `n`.
func _wm_plate(at: Vector3, x: Vector3, y: Vector3, n: Vector3, pts: Array, col: Color, mode: float) -> void:
	var keep := _mode
	_mode = mode
	var p: Array[Vector3] = []
	for q: Vector2 in pts:
		p.append(at + x * q.x + y * q.y)
	for i in range(1, p.size() - 1):
		_tri(p[0], p[i], p[i + 1], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep


# --- the parts -----------------------------------------------------------------------------------

## The concrete of the whole plot, the lot's bays, the chevrons from the pavement to the portal.
func _wm_ground() -> void:
	_no_roof = true
	# Draped: the plot rises half a metre from the street, one flat slab would sink under it.
	# Lit by the masts at night: the plot is an island of light between two dark towers.
	_mode = M_STONE_LIT
	_drape_cap(_urect(WM_PLOT[0], WM_PLOT[1], WM_PLOT[2], WM_PLOT[3]), WM_LIFT, WM_CONCRETE)
	_mode = M_STONE
	_no_roof = false
	for c: Vector3 in WM_SALE:
		_wm_paint(c.x - 1.75, c.x - 1.65, 24.2, 30.0, WM_WHITE)
	_wm_paint(33.35, 33.45, 24.2, 30.0, WM_WHITE)
	_no_roof = true
	_mode = M_LAMP
	for v: float in WM_ARROWS:
		for s: float in [-1.0, 1.0]:
			_drape_cap(kit_ccw(PackedVector2Array([_w(WM_PAD.x, v + 1.5), _w(WM_PAD.x, v + 0.8), _w(WM_PAD.x + 1.7 * s, v - 0.4), _w(WM_PAD.x + 1.7 * s, v + 0.3)])),
					WM_LIFT + 0.04, WM_BLUE)
	_mode = M_STONE
	_no_roof = false


## The hall's walls and their ribs (the front is `_wm_front`).
func _wm_hall(g: float) -> void:
	var u0: float = WM_HALL[0]
	var u1: float = WM_HALL[1]
	var v0: float = WM_HALL[2]
	var v1: float = WM_HALL[3]
	var top := g + WM_H - 0.3
	_ubox(u0, u1, v1 - 0.3, v1, g - 0.5, top, WM_WALL)
	_ubox(u0, u0 + 0.3, v0 + 0.3, v1 - 0.3, g - 0.5, top, WM_WALL)
	_ubox(u1 - 0.3, u1, v0 + 0.3, v1 - 0.3, g - 0.5, top, WM_WALL)
	# The front: the wall between the open doors, a lintel over each.
	var from := u0
	for d: Array in WM_DOORS:
		if str(d[2]) != "open":
			continue
		_ubox(from, d[0], v0, v0 + 0.3, g - 0.5, top, WM_WALL)
		_ubox(d[0], d[1], v0, v0 + 0.3, g + WM_DOOR_H, top, WM_WALL)
		from = d[1]
	_ubox(from, u1, v0, v0 + 0.3, g - 0.5, top, WM_WALL)
	var v := v0 + 1.2
	while v < v1 - 0.6:
		_ubox(u0 - 0.08, u0, v - 0.05, v + 0.05, g, top, WM_RIB)
		v += 1.4
	var u := u0 + 1.4
	while u < u1 - 0.6:
		_ubox(u - 0.05, u + 0.05, v1, v1 + 0.08, g, top, WM_RIB)
		u += 1.4


## The front: the doors in their frames, the shut one's tag, the open ones in blue LED frames,
## the fascia and its LED edges.
func _wm_front(g: float) -> void:
	var vf: float = WM_HALL[2] - 0.04
	for d: Array in WM_DOORS:
		var u0: float = d[0]
		var u1: float = d[1]
		# Hazard posts either side, black and yellow in 0.55 m blocks.
		for s: float in [u0 - 0.3, u1]:
			for k in 8:
				_ubox(s, s + 0.3, vf - 0.12, vf + 0.3, g + 0.55 * k, g + 0.55 * (k + 1), WM_HAZARD if k % 2 == 0 else WM_BLACK)
		_ubox(u0 - 0.3, u1 + 0.3, vf - 0.12, vf + 0.3, g + WM_DOOR_H, g + WM_DOOR_H + 0.25, WM_HAZARD)
		match str(d[2]):
			"shut":
				_wm_shutter(u0, u1, g, g + WM_DOOR_H, vf)
				# The tag: three sprayed bands across the shutter.
				_wm_face(u0 + 0.4, u1 - 1.1, vf - 0.07, g + 1.1, g + 1.55, WM_PINK.darkened(0.15))
				_wm_face(u0 + 0.9, u1 - 0.3, vf - 0.07, g + 1.55, g + 2.05, WM_CYAN.darkened(0.2))
				_wm_face(u0 + 0.2, u1 - 1.8, vf - 0.07, g + 2.05, g + 2.4, WM_YELLOW.darkened(0.1))
			"open":
				# Its frame in the garage's blue (glowing at night).
				for s2: float in [u0, u1 - 0.12]:
					_ubox(s2, s2 + 0.12, vf - 0.16, vf + 0.3, g, g + WM_DOOR_H, WM_BLUE, M_LAMP)
				_ubox(u0, u1, vf - 0.16, vf + 0.3, g + WM_DOOR_H - 0.12, g + WM_DOOR_H, WM_BLUE, M_LAMP)
				# The rolled-up shutter's drum under the lintel.
				_ubox(u0, u1, vf + 0.3, vf + 0.9, g + WM_DOOR_H - 0.55, g + WM_DOOR_H, WM_SLAT)
	# The fascia: a black board with blue LED edges.
	var fu0: float = WM_HALL[0] + 0.8
	var fu1: float = WM_HALL[1] - 0.8
	_ubox(fu0, fu1, vf - 0.3, vf, g + 4.75, g + 6.25, WM_BOARD)
	for y: float in [g + 4.7, g + 6.22]:
		_ubox(fu0, fu1, vf - 0.34, vf - 0.26, y, y + 0.08, WM_BLUE, M_LAMP)


## Inside, seen through the open doors: the light lining, the floor, a strip light and a two-post lift
## behind each: a blue hatchback being tuned, a stripped shell (no wheels, a rusty door), an orange one.
func _wm_inside(g: float) -> void:
	var u0: float = WM_HALL[0] + 0.3
	var u1: float = WM_HALL[1] - 0.3
	var v0: float = WM_HALL[2] + 0.3
	var v1: float = WM_HALL[3] - 0.3
	var top := g + WM_H - 0.3
	_no_roof = true
	_drape_cap(_urect(u0, u1, WM_HALL[2], v1), WM_LIFT + 0.04, WM_FLOOR)
	_ubox(u0, u1, v1 - 0.06, v1, g, top, WM_INSIDE)
	_soffit(_urect(u0, u1, v0, v1), top, WM_INSIDE.darkened(0.25))
	_no_roof = false
	var jobs := [[Color("#2f72c8"), true], [WM_PRIMER, false], [Color("#e8641c"), true]]
	var k := 0
	for d: Array in WM_DOORS:
		if str(d[2]) != "open":
			continue
		var c := Vector2((float(d[0]) + float(d[1])) * 0.5, WM_LIFT_V)
		_no_roof = true
		for s: float in [-1.4, 1.4]:
			_ubox(c.x + s - 0.07, c.x + s + 0.07, v0 + 1.0, v1 - 1.0, top - 0.12, top - 0.04, WM_WARM, M_LAMP)
		_no_roof = false
		_wm_lift(c, g)
		_wm_hatch(c, 0.0, g + 1.63, jobs[k][0], jobs[k][1])
		# A red tool chest at the back of each.
		_ubox(c.x - 0.8, c.x + 0.8, v1 - 0.9, v1 - 0.1, g, g + 1.15, Color("#c62f2a"), M_STONE, Color("#2a2a2e"))
		k += 1


## The hall's roof: the slab, the chequered parapet on the front, low parapets round the rest, racing
## stripes, the spanner for the camera above, and the meme car with its nose to the street.
func _wm_roof(g: float) -> void:
	var u0: float = WM_HALL[0]
	var u1: float = WM_HALL[1]
	var v0: float = WM_HALL[2]
	var v1: float = WM_HALL[3]
	var y := g + WM_H
	_ubox(u0 - 0.2, u1 + 0.2, v0 - 0.2, v1 + 0.2, y - 0.3, y, WM_ROOF)
	_ubox(u0 - 0.2, u1 + 0.2, v0 - 0.2, v0 + 0.1, y, y + 0.6, WM_BLACK)
	_ubox(u0 - 0.2, u0 + 0.1, v0 + 0.1, v1 + 0.2, y, y + 0.45, WM_WALL)
	_ubox(u1 - 0.1, u1 + 0.2, v0 + 0.1, v1 + 0.2, y, y + 0.45, WM_WALL)
	_ubox(u0 + 0.1, u1 - 0.1, v1 - 0.1, v1 + 0.2, y, y + 0.45, WM_WALL)
	# The chequer: two rows of 0.3 m squares on the front parapet's face.
	var k := 0
	var u := u0 - 0.2
	while u < u1 + 0.19:
		var w := minf(0.3, u1 + 0.2 - u)
		_wm_face(u, u + w, v0 - 0.25, y + (0.3 if k % 2 == 0 else 0.0), y + (0.6 if k % 2 == 0 else 0.3), WM_WHITE)
		u += w
		k += 1
	_no_roof = true
	for su: Array in [[-13.2, -11.7], [-10.7, -9.2]]:
		_ubox(su[0], su[1], v0 + 0.15, v1 - 0.15, y, y + 0.03, WM_HAZARD, M_STONE, WM_HAZARD)
	_no_roof = false
	_ubox(-19.6, -17.4, 43.6, 45.6, y, y + 1.1, Color("#9aa0a8"))
	var sp := _w(WM_ROOF_SPANNER.x, WM_ROOF_SPANNER.y)
	_no_roof = true
	# Its top points away from the street: upright for a driver coming in.
	_wm_spanner(Vector3(sp.x, y + 0.1, sp.y), Vector3(-_a.x, 0.0, -_a.y), Vector3(_b.x, 0.0, _b.y), Vector3.UP, WM_ROOF_SPANNER.z)
	_no_roof = false
	_wm_hatch(Vector2(WM_ROOF_CAR.x, WM_ROOF_CAR.y), WM_ROOF_CAR.z, y, Color("#e6d8b8"))
	for s: float in [-11.2, -5.2]:
		_ubox(s - 0.06, s + 0.06, v0 + 0.55, v0 + 0.67, y, y + 1.1, WM_BLACK)
	_ubox(-11.4, -5.0, v0 + 0.67, v0 + 0.75, y + 0.95, y + 2.1, WM_BOARD)


## The drive-in bay: the portal with the name, the ribs with their tubes, the dark floor in a hazard
## edge, the lift platform on its lit ring between four posts, the tool wall at the end. No roof: the
## follow camera looks in from above.
func _wm_bay() -> void:
	var u0: float = WM_BAY[0]
	var u1: float = WM_BAY[1]
	var v0: float = WM_BAY[2]
	var v1: float = WM_BAY[3]
	var g := _wm_level(WM_PAD.x, WM_PAD.y)
	var um := WM_PAD.x
	# The floor and its hazard edge (yellow blocks on black).
	_wm_paint(u0 + 0.6, u1 - 0.6, v0 + 0.4, v1 - 0.6, Color("#24262c"))
	_no_roof = true
	for s: float in [u0 + 0.6, u1 - 1.0]:
		var v := v0 + 0.4
		while v < v1 - 1.4:
			_drape_cap(_urect(s, s + 0.4, v, v + 0.8), WM_LIFT + 0.07, WM_HAZARD)
			v += 1.6
	# The platform: a lit ring, the plate in it, two steel runways.
	_mode = M_LAMP
	_drape_cap(_circle(_w(um, WM_PAD.y), 3.7, 24), WM_LIFT + 0.07, WM_BLUE)
	_mode = M_STONE
	_drape_cap(_circle(_w(um, WM_PAD.y), 3.35, 24), WM_LIFT + 0.1, Color("#3a3e47"))
	for s: float in [-0.8, 0.8]:
		_drape_cap(_urect(um + s - 0.35, um + s + 0.35, WM_PAD.y - 2.9, WM_PAD.y + 2.9), WM_LIFT + 0.13, WM_DOOR)
	_no_roof = false
	# The four posts of the lift, outside the ring: 6.4 m to drive between.
	for su: float in [-3.2, 3.2]:
		for sv: float in [-2.6, 2.6]:
			var pu := um + su
			var pv := WM_PAD.y + sv
			_ubox(pu - 0.16, pu + 0.16, pv - 0.16, pv + 0.16, g - 0.3, g + 2.5, WM_HAZARD)
			_ubox(pu - 0.2, pu + 0.2, pv - 0.2, pv + 0.2, g + 2.5, g + 2.62, WM_BLUE, M_LAMP)
			_collide(_urect(pu - 0.16, pu + 0.16, pv - 0.16, pv + 0.16))
		# The beam along each side that the platform rides on.
		_ubox(um + su - 0.1, um + su + 0.1, WM_PAD.y - 2.44, WM_PAD.y + 2.44, g + 2.2, g + 2.4, WM_BLACK)
	# The ribs: a leg at each side, the beam, a tube under it and down the legs.
	for k in WM_RIBS.size():
		var v: float = WM_RIBS[k]
		var tube := WM_PINK if k % 2 == 0 else WM_CYAN
		for s: float in [-1.0, 1.0]:
			var lu := (u0 + 0.25) if s < 0.0 else (u1 - 0.25)
			_ubox(lu - 0.15, lu + 0.15, v - 0.15, v + 0.15, g - 0.4, g + WM_RIB_H, WM_RIB)
			_ubox(lu - s * 0.15 - 0.05, lu - s * 0.15 + 0.05, v - 0.06, v + 0.06, g + 0.5, g + WM_RIB_H - 0.1, tube, M_LAMP)
			_collide(_urect(lu - 0.15, lu + 0.15, v - 0.15, v + 0.15))
		_ubox(u0 + 0.1, u1 - 0.1, v - 0.15, v + 0.15, g + WM_RIB_H, g + WM_RIB_H + 0.3, WM_RIB)
		_ubox(u0 + 0.5, u1 - 0.5, v - 0.21, v - 0.15, g + WM_RIB_H + 0.05, g + WM_RIB_H + 0.2, tube, M_LAMP)
	# The portal: two pylons in hazard bands, the name board between them, the spanner on top.
	var gp := _mean_ground(_urect(u0, u1, v0 - 0.5, v0 + 0.5))
	for s: float in [u0, u1 - 0.9]:
		_ubox(s, s + 0.9, v0 - 0.45, v0 + 0.45, gp - 0.4, gp + 8.4, WM_BLACK)
		for k in 5:
			_ubox(s - 0.04, s + 0.94, v0 - 0.49, v0 + 0.49, gp + 0.4 + 1.0 * k, gp + 0.9 + 1.0 * k, WM_HAZARD)
		_collide(_urect(s, s + 0.9, v0 - 0.45, v0 + 0.45))
	_ubox(u0 + 0.9, u1 - 0.9, v0 - 0.3, v0 + 0.3, gp + 5.9, gp + 8.3, WM_BOARD)
	for y: float in [gp + 5.78, gp + 8.3]:
		_ubox(u0 + 0.9, u1 - 0.9, v0 - 0.36, v0 + 0.36, y, y + 0.12, WM_BLUE, M_LAMP)
	_usign("WARSZTAT U MIRKA", um, v0 - 0.34, gp + 6.35, -_b, 10.0, 1.5, WM_PINK)
	_ubox(um - 0.12, um + 0.12, v0 - 0.12, v0 + 0.12, gp + 8.42, gp + 9.4, WM_BLACK)
	var pp := _w(um, v0 - 0.16)
	var n := Vector3(-_b.x, 0.0, -_b.y)
	_wm_spanner(Vector3(pp.x, gp + 10.2, pp.y), Vector3.UP.cross(n), Vector3.UP, n, 1.7)
	# The tool wall: a board of tools over red chests, two shelves of rims, drums and tyres beside.
	_ubox(u0, u1, v1 - 0.5, v1, g - 0.4, g + 5.4, WM_WALL)
	_collide(_urect(u0, u1, v1 - 0.5, v1))
	var vf := v1 - 0.5
	_ubox(um - 3.4, um + 3.4, vf - 0.08, vf, g + 1.5, g + 4.3, WM_BOARD)
	for y: float in [g + 1.42, g + 4.3]:
		_ubox(um - 3.4, um + 3.4, vf - 0.14, vf - 0.04, y, y + 0.08, WM_CYAN, M_LAMP)
	for k in 9:
		var tu := um - 2.8 + 0.7 * k
		var long := 0.9 + 0.35 * float((k * 5) % 4)
		_ubox(tu - 0.07, tu + 0.07, vf - 0.14, vf - 0.08, g + 3.9 - long, g + 3.9, WM_DOOR)
		_ubox(tu - 0.18, tu + 0.18, vf - 0.17, vf - 0.08, g + 3.62, g + 3.95, [WM_HAZARD, Color("#c62f2a"), WM_DOOR][k % 3])
	for cu: float in [-2.1, 0.0, 2.1]:
		_ubox(um + cu - 0.95, um + cu + 0.95, vf - 0.75, vf - 0.05, g, g + 1.1, Color("#c62f2a"), M_STONE, Color("#2a2a2e"))
		for y: float in [0.3, 0.6, 0.88]:
			_wm_face(um + cu - 0.85, um + cu + 0.85, vf - 0.78, g + y, g + y + 0.05, WM_DOOR)
	for t: Array in [[7.3, 46.6, 5], [8.1, 46.7, 4], [16.8, 46.6, 5], [16.0, 46.7, 3]]:
		_wm_tyres(t[0], t[1], _wm_level(t[0], t[1]) + 0.05, t[2])


## The car tower: eight open floors in a steel frame, two cars on each, the lift shaft between them with
## one on its way up, the crown with U MIRKA on its four sides and the maps' spanner over it, both ways.
func _wm_tower() -> void:
	var u0: float = WM_TOWER[0]
	var u1: float = WM_TOWER[1]
	var v0: float = WM_TOWER[2]
	var v1: float = WM_TOWER[3]
	var g := _mean_ground(_urect(u0, u1, v0, v1))
	var um := (u0 + u1) * 0.5
	var base := g + 0.3
	var top := base + WM_FLOOR_H * WM_FLOORS
	_collide(_urect(u0, u1, v0, v1))
	# The back core, the four corner posts, the shaft's two front posts with a light down each.
	_ubox(u0 + 0.3, u1 - 0.3, v1 - 1.9, v1 - 0.3, g - 0.5, top, WM_WALL)
	for s: float in [u0 + 0.2, u1 - 0.2]:
		for v: float in [v0 + 0.2, v1 - 0.2]:
			_ubox(s - 0.2, s + 0.2, v - 0.2, v + 0.2, g - 0.5, top, WM_RIB)
	for s: float in [-1.0, 1.0]:
		var lu := um + 1.55 * s
		_ubox(lu - 0.13, lu + 0.13, v0 + 0.1, v0 + 0.36, g, top, WM_RIB)
		_ubox(lu - 0.07, lu + 0.07, v0 - 0.02, v0 + 0.1, base, top, WM_CYAN, M_LAMP)
	var paints := [Color("#d8432f"), Color("#f2c230"), Color("#2f72c8"), Color("#e6e2d8"), Color("#73e62e"), Color("#7a3cc8"),
			Color("#ff6a14"), Color("#1f2a44"), Color("#1aa7a0"), Color("#e85aa0")]
	for f in WM_FLOORS:
		var y := base + WM_FLOOR_H * f
		# The floor: a slab each side of the shaft, its front and side edges lit.
		for s: Array in [[u0, um - 1.68], [um + 1.68, u1]]:
			_ubox(s[0], s[1], v0, v1 - 1.9, y - 0.25, y, WM_ROOF)
			_ubox(s[0], s[1], v0 - 0.06, v0, y - 0.2, y - 0.05, WM_BLUE, M_LAMP)
		_ubox(u0 - 0.06, u0, v0, v1 - 1.9, y - 0.2, y - 0.05, WM_BLUE, M_LAMP)
		_ubox(u1, u1 + 0.06, v0, v1 - 1.9, y - 0.2, y - 0.05, WM_BLUE, M_LAMP)
		# The light at the back of the floor, that the cars stand out against.
		for s: float in [u0 + 2.0, u1 - 2.0]:
			_ubox(s - 1.4, s + 1.4, v1 - 1.98, v1 - 1.9, y + 2.2, y + 2.45, WM_WARM, M_LAMP)
			_wm_shelf_car(Vector2(s, v0 + 3.4), y, paints[(f * 3 + (0 if s < um else 5)) % paints.size()])
	# On its way up: the platform and its car between the fifth floor and the sixth.
	var yl := base + WM_FLOOR_H * 4.45
	_ubox(um - 1.4, um + 1.4, v0 + 0.6, v0 + 6.0, yl - 0.2, yl, WM_HAZARD)
	_wm_shelf_car(Vector2(um, v0 + 3.4), yl, Color("#cf2230"))
	# The crown.
	_ubox(u0 - 0.2, u1 + 0.2, v0 - 0.2, v1 + 0.2, top - 0.25, top + 0.15, WM_ROOF)
	_ubox(u0, u1, v0, v1, top + 0.15, top + 3.4, WM_BOARD, M_STONE, WM_ROOF)
	for y: float in [top + 0.3, top + 3.2]:
		for q: Array in [[u0 - 0.08, u1 + 0.08, v0 - 0.08, v0], [u0 - 0.08, u1 + 0.08, v1, v1 + 0.08], [u0 - 0.08, u0, v0, v1], [u1, u1 + 0.08, v0, v1]]:
			_ubox(q[0], q[1], q[2], q[3], y, y + 0.14, WM_PINK, M_LAMP)
	for e: Array in [[um, v0 - 0.1, -_b], [um, v1 + 0.1, _b], [u0 - 0.1, (v0 + v1) * 0.5, -_a], [u1 + 0.1, (v0 + v1) * 0.5, _a]]:
		_usign("U MIRKA", e[0], e[1], top + 0.75, e[2], 9.6, 2.1, WM_YELLOW)
	var vm := (v0 + v1) * 0.5
	_ubox(um - 0.15, um + 0.15, vm - 0.12, vm + 0.12, top + 3.4, top + 6.4, WM_BLACK)
	for s: float in [-1.0, 1.0]:
		var n := Vector3(_b.x, 0.0, _b.y) * s
		var p := _w(um, vm)
		_wm_spanner(Vector3(p.x, top + 6.3, p.y) + n * 0.16, Vector3.UP.cross(n), Vector3.UP, n, 2.6)


## A car on a shelf of the tower, nose to the street: a body, a glass cabin, the wheels as one dark block
## a side, its lamps (read from 40 m and more, so no more than that).
func _wm_shelf_car(c: Vector2, y: float, body: Color) -> void:
	for s: float in [-0.76, 0.76]:
		for a: float in [-1.25, 1.25]:
			_wm_box(_wm_at(c, 0.0, a, s), 0.0, 0.32, 0.12, y, y + 0.6, WM_TYRE)
	_wm_box(c, 0.0, 2.05, 0.86, y + 0.26, y + 0.84, body)
	_mode = M_STONE_LIT
	_frustum(_wm_ring(_wm_at(c, 0.0, -0.3, 0.0), 0.0, 1.25, 0.8), y + 0.84, _wm_ring(_wm_at(c, 0.0, -0.4, 0.0), 0.0, 0.8, 0.66), y + 1.36, WM_GLASS, body)
	_mode = M_STONE
	for s: float in [-0.58, 0.58]:
		_wm_box(_wm_at(c, 0.0, 2.06, s), 0.0, 0.03, 0.18, y + 0.56, y + 0.72, WM_WARM, M_LAMP)


## The lot: the cars for sale with a price board each, KOMIS over them, the Bawarka and its oil, the
## stripped car, the drums, Mirek's office of two containers.
func _wm_lot() -> void:
	for k in WM_SALE.size():
		var s: Vector3 = WM_SALE[k]
		var c := Vector2(s.x, s.y)
		var y := _wm_level(c.x, c.y)
		match k:
			0: _wm_supercar(c, s.z, y, Color("#73e62e"), Color(1.0, 0.25, 0.75))
			1: _wm_porsza(c, s.z, y)
			2: _wm_supercar(c, s.z, y, Color("#ff6a14"), Color(0.2, 0.9, 1.0))
			_: _wm_hatch(c, s.z, y + 0.05, Color("#d9b13a"))
		_collide(_wm_ring(c, s.z, 2.35, 1.0))
		# The price board behind the car, on a post.
		var pb := Vector2(c.x + 0.9, 30.3)
		_ubox(pb.x - 0.05, pb.x + 0.05, pb.y - 0.05, pb.y + 0.05, y, y + 1.5, WM_BLACK)
		_ubox(pb.x - 0.5, pb.x + 0.5, pb.y - 0.09, pb.y - 0.03, y + 1.5, y + 2.1, WM_YELLOW)
		_wm_face(pb.x - 0.36, pb.x + 0.2, pb.y - 0.13, y + 1.7, y + 1.88, WM_BLACK)
	var gk := _wm_level(26.8, 31.6)
	for u: float in [22.4, 31.2]:
		_ubox(u - 0.1, u + 0.1, 31.5, 31.7, gk - 0.3, gk + 3.15, WM_BLACK)
		_collide(_urect(u - 0.1, u + 0.1, 31.5, 31.7))
	_ubox(22.0, 31.6, 31.5, 31.7, gk + 3.2, gk + 5.1, WM_BOARD)
	for y: float in [gk + 3.1, gk + 5.08]:
		_ubox(22.0, 31.6, 31.44, 31.76, y, y + 0.1, WM_CYAN, M_LAMP)
	_usign("KOMIS", 26.8, 31.46, gk + 3.4, -_b, 8.0, 1.45, WM_CYAN)
	var gb := _wm_level(WM_BAWARKA.x, WM_BAWARKA.y)
	_wm_bawarka(gb)
	_usign("OLEJ DO BAWARKI", WM_BAWARKA.x, WM_OIL_V - 0.05, gb + 2.55, -_b, 5.6, 0.7, WM_YELLOW)
	_collide(_wm_ring(Vector2(WM_BAWARKA.x, WM_BAWARKA.y), WM_BAWARKA.z, 2.4, 0.95))
	_wm_wreck(_wm_level(WM_WRECK.x, WM_WRECK.y))
	_collide(_wm_ring(Vector2(WM_WRECK.x, WM_WRECK.y), WM_WRECK.z, 2.1, 0.95))
	for d: Array in [[19.6, 44.6, Color("#2f6fd0")], [19.6, 45.3, Color("#c62f2a")], [20.3, 44.95, Color("#2f6fd0")]]:
		var y := _wm_level(d[0], d[1]) + 0.05
		_prism(_circle(_w(d[0], d[1]), 0.29, 8), y, y + 0.9, d[2], (d[2] as Color).darkened(0.25), M_STONE, M_STONE)
	for t: Array in [[21.6, 47.0, 5], [22.4, 47.0, 4], [23.2, 47.0, 5], [24.0, 47.0, 3]]:
		_wm_tyres(t[0], t[1], _wm_level(t[0], t[1]) + 0.05, t[2])
	# The barrels and the tyre row are solid: the yard is open to the car up to here.
	_collide(_urect(19.3, 20.6, 44.3, 45.6))
	_collide(_urect(21.2, 24.4, 46.6, 47.4))
	# The office: a blue container, a pink one on it turned out half a metre, a lit window in each.
	var o0: float = WM_OFFICE[0]
	var o1: float = WM_OFFICE[1]
	var p0: float = WM_OFFICE[2]
	var p1: float = WM_OFFICE[3]
	var go := _mean_ground(_urect(o0, o1, p0, p1))
	_ubox(o0, o1, p0, p1, go - 0.3, go + 2.6, Color("#2b5fa8"))
	_ubox(o0 - 0.5, o1 - 0.5, p0 - 0.4, p1 - 0.05, go + 2.6, go + 5.2, Color("#c8478a"))
	_wm_face(o0 + 2.4, o1 - 0.6, p0 - 0.05, go + 0.9, go + 2.0, WM_WARM, M_LAMP)
	_ubox(o0 + 0.6, o0 + 1.6, p0 - 0.08, p0, go, go + 2.1, WM_WHITE)
	_wm_face(o0 + 0.3, o1 - 1.6, p0 - 0.45, go + 3.4, go + 4.5, WM_WARM, M_LAMP)
	_collide(_urect(o0, o1, p0, p1))


## Two floodlight masts at the forecourt's ends, their lit heads over it.
func _wm_masts() -> void:
	for m: Vector2 in [Vector2(-22.4, 32.6), Vector2(33.0, 33.4)]:
		var g := _wm_level(m.x, m.y)
		_ubox(m.x - 0.09, m.x + 0.09, m.y - 0.09, m.y + 0.09, g, g + 7.6, Color("#4a4e56"))
		_ubox(m.x - 0.6, m.x + 0.6, m.y - 0.75, m.y + 0.05, g + 7.5, g + 7.85, WM_BLACK)
		_ubox(m.x - 0.55, m.x + 0.55, m.y - 0.7, m.y, g + 7.42, g + 7.5, WM_WARM, M_LAMP)
		_collide(_urect(m.x - 0.09, m.x + 0.09, m.y - 0.09, m.y + 0.09))


## The roadside sign at the plot's north corner, where the street's own traffic comes from: two posts in
## hazard bands, a black board with WARSZTAT / U MIRKA in neon on both faces, edged in the garage's blue,
## and the maps' spanner disc on top, both ways too. Drivers on both carriageways meet it face on.
func _wm_totem() -> void:
	var u: float = WM_TOTEM[0]
	var v0: float = WM_TOTEM[1]
	var v1: float = WM_TOTEM[2]
	var g := _mean_ground(_urect(u - 0.3, u + 0.3, v0, v1))
	var y0: float = g + WM_TOTEM[3]
	var y1: float = g + WM_TOTEM[4]
	var vm := (v0 + v1) * 0.5
	for v: float in [v0 + 1.2, v1 - 1.2]:
		_ubox(u - 0.16, u + 0.16, v - 0.16, v + 0.16, g - 0.4, y0 - 0.05, WM_BLACK)
		for k in 3:
			_ubox(u - 0.18, u + 0.18, v - 0.18, v + 0.18, g + 0.5 + 0.8 * k, g + 0.9 + 0.8 * k, WM_HAZARD)
		_collide(_urect(u - 0.18, u + 0.18, v - 0.18, v + 0.18))
	_ubox(u - 0.2, u + 0.2, v0, v1, y0, y1, WM_BOARD)
	for y: float in [y0 - 0.1, y1 - 0.03]:
		_ubox(u - 0.24, u + 0.24, v0, v1, y, y + 0.12, WM_BLUE, M_LAMP)
	for s: float in [-1.0, 1.0]:
		var out := _a * s
		_usign("WARSZTAT", u + 0.26 * s, vm, y0 + 2.45, out, 7.8, 1.65, WM_PINK)
		_usign("U MIRKA", u + 0.26 * s, vm, y0 + 0.4, out, 7.8, 1.65, WM_YELLOW)
		# The disc: its x axis to the right of whoever looks at this face.
		var n := Vector3(out.x, 0.0, out.y)
		_wm_spanner(Vector3(_w(u, vm).x, y1 + 2.0, _w(u, vm).y) + n * 0.12, Vector3.UP.cross(n), Vector3.UP, n, 1.7)
	_ubox(u - 0.04, u + 0.04, vm - 0.2, vm + 0.2, y1 - 0.2, y1 + 2.0, WM_BLACK)


## A roller shutter between y0 and y1: grey with darker slats every 0.35 m.
func _wm_shutter(u0: float, u1: float, y0: float, y1: float, v: float) -> void:
	_ubox(u0, u1, v, v + 0.1, y0, y1, WM_DOOR)
	var y := y0 + 0.3
	while y < y1 - 0.1:
		_wm_face(u0, u1, v - 0.03, y, y + 0.05, WM_SLAT)
		y += 0.35


# --- the cars ------------------------------------------------------------------------------------

## A two-post lift: yellow posts on black feet, the arms under the car at 1.6 m.
func _wm_lift(c: Vector2, g: float) -> void:
	for s: float in [-1.75, 1.75]:
		_ubox(c.x + s - 0.18, c.x + s + 0.18, c.y - 0.2, c.y + 0.2, g, g + 3.9, WM_HAZARD)
		_ubox(c.x + s - 0.25, c.x + s + 0.25, c.y - 0.3, c.y + 0.3, g, g + 0.2, WM_BLACK)
		_ubox(minf(c.x + s, c.x) - 0.05, maxf(c.x + s, c.x) + 0.05, c.y - 0.8, c.y - 0.7, g + 1.58, g + 1.68, WM_BLACK)
		_ubox(minf(c.x + s, c.x) - 0.05, maxf(c.x + s, c.x) + 0.05, c.y + 0.7, c.y + 0.8, g + 1.58, g + 1.68, WM_BLACK)


## A hatchback (the ones on the lifts, the one on the roof): a box body, a tapered cabin, four
## wheels, its lamps; heading `deg` (0: nose to -v), wheels' bottom at `y`. Not `whole`: stripped
## (no wheels, the engine bay open, a rusty door), the shell on the second lift.
func _wm_hatch(c: Vector2, deg: float, y: float, body: Color, whole := true) -> void:
	var wy := y
	_wm_box(c, deg, 1.85, 0.82, wy + 0.25, wy + 0.85, body)
	var low := _wm_ring(_wm_at(c, deg, -0.25, 0.0), deg, 1.2, 0.78)
	var high := _wm_ring(_wm_at(c, deg, -0.35, 0.0), deg, 0.85, 0.66)
	_mode = M_STONE_LIT
	_frustum(low, wy + 0.85, high, wy + 1.4, WM_GLASS, body.darkened(0.05))
	_mode = M_STONE
	if not whole:
		_wm_box(_wm_at(c, deg, 1.35, 0.0), deg, 0.45, 0.7, wy + 0.84, wy + 0.87, WM_BLACK)
		_wm_box(_wm_at(c, deg, 0.0, 0.83), deg, 0.5, 0.02, wy + 0.3, wy + 0.8, WM_RUST)
		return
	for a: float in [-1.2, 1.2]:
		for s: float in [-0.78, 0.78]:
			_wm_box(_wm_at(c, deg, a, s), deg, 0.3, 0.1, wy, wy + 0.6, WM_TYRE)
	# Lamps: white at the nose, red at the tail.
	for s: float in [-0.55, 0.55]:
		_wm_box(_wm_at(c, deg, 1.86, s), deg, 0.03, 0.14, wy + 0.6, wy + 0.75, WM_WARM, M_LAMP)
		_wm_box(_wm_at(c, deg, -1.86, s), deg, 0.03, 0.14, wy + 0.6, wy + 0.75, Color(1.0, 0.15, 0.1), M_LAMP)


## A lowered supercar on its spot: a wedge body, a low glass bubble, side scoops, a rear wing,
## fat wheels, headlights, and an underglow pad (glows at night).
func _wm_supercar(c: Vector2, deg: float, g: float, body: Color, glow: Color) -> void:
	var y := g + 0.05
	_no_roof = true
	_prism(_wm_ring(c, deg, 2.5, 1.2), y, y + 0.08, glow, glow, M_LAMP, M_LAMP)
	_no_roof = false
	# The body: a low tub, the nose lower than the tail.
	_wm_box(_wm_at(c, deg, -0.5, 0.0), deg, 1.8, 1.0, y + 0.18, y + 0.78, body)
	_mode = M_STONE_LIT
	_frustum(_wm_ring(_wm_at(c, deg, 1.75, 0.0), deg, 0.55, 1.0), y + 0.18, _wm_ring(_wm_at(c, deg, 1.6, 0.0), deg, 0.5, 0.92),
			y + 0.55, body, body.darkened(0.08))
	_mode = M_STONE
	var low := _wm_ring(_wm_at(c, deg, -0.2, 0.0), deg, 1.15, 0.85)
	var high := _wm_ring(_wm_at(c, deg, -0.45, 0.0), deg, 0.6, 0.6)
	_mode = M_STONE_LIT
	_frustum(low, y + 0.78, high, y + 1.12, WM_GLASS, WM_GLASS.lightened(0.1))
	_mode = M_STONE
	# The side scoops (black) and the wing on two struts.
	for s: float in [-1.0, 1.0]:
		_wm_box(_wm_at(c, deg, -0.6, s * 1.0), deg, 0.45, 0.03, y + 0.3, y + 0.65, WM_BLACK)
		_wm_box(_wm_at(c, deg, -2.0, s * 0.6), deg, 0.06, 0.04, y + 0.78, y + 1.15, WM_BLACK)
	_wm_box(_wm_at(c, deg, -2.05, 0.0), deg, 0.22, 0.95, y + 1.15, y + 1.22, WM_BLACK)
	for a: float in [-1.45, 1.35]:
		for s: float in [-0.92, 0.92]:
			_wm_box(_wm_at(c, deg, a, s), deg, 0.36, 0.16, y, y + 0.68, WM_TYRE)
	for s: float in [-0.65, 0.65]:
		_wm_box(_wm_at(c, deg, 2.27, s), deg, 0.04, 0.2, y + 0.42, y + 0.5, WM_WARM, M_LAMP)
	_wm_box(_wm_at(c, deg, -2.31, 0.0), deg, 0.02, 0.85, y + 0.6, y + 0.66, Color(1.0, 0.15, 0.1), M_LAMP)


## The stripped car: a primer shell on four axle stands, no wheels, no bonnet (the engine bay a
## black hole), one red door; its engine on a pallet beside it, its wheels stacked by the wall.
func _wm_wreck(g: float) -> void:
	var c := Vector2(WM_WRECK.x, WM_WRECK.y)
	var deg := WM_WRECK.z
	var y := g + 0.05
	for a: float in [-1.2, 1.2]:
		for s: float in [-0.6, 0.6]:
			_wm_box(_wm_at(c, deg, a, s), deg, 0.12, 0.12, y, y + 0.55, Color("#b3302a"))
	_wm_box(c, deg, 2.0, 0.85, y + 0.55, y + 1.05, WM_PRIMER)
	_wm_box(_wm_at(c, deg, 1.4, 0.0), deg, 0.55, 0.7, y + 1.0, y + 1.06, WM_BLACK)
	_wm_box(_wm_at(c, deg, -0.1, 0.86), deg, 0.55, 0.02, y + 0.6, y + 1.0, Color("#c62f2a"))
	_wm_box(_wm_at(c, deg, -0.2, -0.86), deg, 0.5, 0.02, y + 0.62, y + 0.98, WM_RUST)
	var low := _wm_ring(_wm_at(c, deg, -0.35, 0.0), deg, 1.2, 0.8)
	var high := _wm_ring(_wm_at(c, deg, -0.45, 0.0), deg, 0.85, 0.66)
	_mode = M_STONE_LIT
	_frustum(low, y + 1.05, high, y + 1.55, WM_GLASS.lightened(0.15), WM_PRIMER)
	_mode = M_STONE
	# The engine on its pallet.
	var e := _wm_at(c, deg, 1.0, 2.0)
	_wm_box(e, deg, 0.6, 0.5, y, y + 0.14, Color("#a07a4e"))
	_wm_box(e, deg, 0.35, 0.3, y + 0.14, y + 0.75, Color("#4a4d52"))


## The Bawarka (F's meme: "BMWs that drink oil"): a dark saloon with the twin grille, bonnet up,
## standing in a black puddle, a pyramid of oil cans beside it and, on two posts towards the road,
## a board with OLEJ DO BAWARKI (oil for the Bavarian) in yellow neon.
func _wm_bawarka(g: float) -> void:
	var c := Vector2(WM_BAWARKA.x, WM_BAWARKA.y)
	var deg := WM_BAWARKA.z
	var y := g + 0.05
	var body := Color("#1f2a44")
	_no_roof = true
	_prism(_circle(_w(_wm_at(c, deg, 1.4, 0.2).x, _wm_at(c, deg, 1.4, 0.2).y), 1.25, 10), y, y + 0.035, Color("#0b0b0e"), Color("#0b0b0e"))
	_no_roof = false
	_wm_box(c, deg, 2.35, 0.9, y + 0.25, y + 0.85, body)
	var low := _wm_ring(_wm_at(c, deg, -0.3, 0.0), deg, 1.3, 0.85)
	var high := _wm_ring(_wm_at(c, deg, -0.4, 0.0), deg, 0.85, 0.72)
	_mode = M_STONE_LIT
	_frustum(low, y + 0.85, high, y + 1.38, WM_GLASS, body.darkened(0.1))
	_mode = M_STONE
	for a: float in [-1.5, 1.5]:
		for s: float in [-0.86, 0.86]:
			_wm_box(_wm_at(c, deg, a, s), deg, 0.33, 0.11, y, y + 0.66, WM_TYRE)
	# The twin grille, chrome-edged, and the bonnet propped up over the open bay.
	for s: float in [-0.2, 0.2]:
		_wm_box(_wm_at(c, deg, 2.36, s), deg, 0.03, 0.16, y + 0.5, y + 0.78, Color("#c9ccd2"))
		_wm_box(_wm_at(c, deg, 2.38, s), deg, 0.02, 0.11, y + 0.54, y + 0.74, WM_BLACK)
	_wm_box(_wm_at(c, deg, 1.45, 0.0), deg, 0.75, 0.75, y + 0.84, y + 0.87, WM_BLACK)
	_wm_box(_wm_at(c, deg, 0.68, 0.0), deg, 0.04, 0.84, y + 0.86, y + 1.85, body.lightened(0.05))
	for s: float in [-0.6, 0.6]:
		_wm_box(_wm_at(c, deg, 2.36, s), deg, 0.03, 0.17, y + 0.6, y + 0.72, WM_WARM, M_LAMP)
	# The oil cans: a pyramid of yellow 5-litre cans by the front wheel.
	var k := _wm_at(c, deg, 1.9, 1.6)
	for row: Array in [[0.0, [-0.36, -0.12, 0.12, 0.36]], [0.34, [-0.24, 0.0, 0.24]], [0.68, [-0.12, 0.12]], [1.02, [0.0]]]:
		for o: float in row[1]:
			var p := _wm_at(k, deg, 0.0, o)
			_ubox(p.x - 0.1, p.x + 0.1, p.y - 0.13, p.y + 0.13, y + float(row[0]), y + float(row[0]) + 0.32, WM_YELLOW.darkened(0.08))
	# The board towards the road.
	for s: float in [-3.0, 3.0]:
		_ubox(c.x + s - 0.06, c.x + s + 0.06, WM_OIL_V, WM_OIL_V + 0.12, g, g + 3.4, WM_BLACK)
	_ubox(c.x - 3.1, c.x + 3.1, WM_OIL_V + 0.12, WM_OIL_V + 0.2, g + 2.35, g + 3.4, WM_BOARD)


## A ring in the plan from points in the car's own frame (along, side) round `c` heading `deg`.
func _wm_local(c: Vector2, deg: float, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		var p := _wm_at(c, deg, q.x, q.y)
		out.append(_w(p.x, p.y))
	return out


## A rounded plan outline in the car's frame: half length `hl`, half width at the nose `wf` and at
## the tail `wr` (the 911's hips), corners rounded by `r` in `n` steps, centred `shift` along.
static func _wm_round_pts(hl: float, wf: float, wr: float, r: float, shift := 0.0, n := 3) -> Array:
	var out: Array = []
	var corners := [[hl - r, wf - r, 0.0], [-(hl - r), wr - r, 90.0], [-(hl - r), -(wr - r), 180.0], [hl - r, -(wf - r), 270.0]]
	for c: Array in corners:
		for k in n + 1:
			var a := deg_to_rad(float(c[2]) + 90.0 * k / n)
			out.append(Vector2(float(c[0]) + shift + cos(a) * r, float(c[1]) + sin(a) * r))
	return out


## The Porsza 911 (the game's parody of a certain rear-engined coupe), for sale in the lot:
## a low rounded body wider at the hips, the long fastback roof sloping to the tail, frog-eye lamps
## on the front wings, twin white stripes over the bonnet and the roof, a GT wing on swan necks,
## the full-width red tail bar, fat rear tyres on silver rims.
func _wm_porsza(c: Vector2, deg: float, g: float) -> void:
	var y := g + 0.05
	var red := WM_PORSZA_RED
	# The tub and the shoulders, rounded in plan.
	var tub := _wm_local(c, deg, _wm_round_pts(2.25, 0.86, 0.95, 0.45))
	_prism(tub, y + 0.2, y + 0.6, red.darkened(0.1), Color(0, 0, 0, 0), M_STONE_LIT, M_STONE_LIT)
	var top := _wm_local(c, deg, _wm_round_pts(2.12, 0.8, 0.88, 0.5))
	_mode = M_STONE_LIT
	_frustum(tub, y + 0.6, top, y + 0.8, red, red.lightened(0.05))
	_mode = M_STONE
	# The cabin: the windscreen steep, the roof short, the glass sloping all the way to the engine lid.
	var low := _wm_local(c, deg, _wm_round_pts(1.55, 0.74, 0.78, 0.3, -0.45))
	var high := _wm_local(c, deg, _wm_round_pts(0.55, 0.6, 0.62, 0.25, -0.2))
	_mode = M_STONE_LIT
	_frustum(low, y + 0.8, high, y + 1.27, WM_GLASS, red)
	_mode = M_STONE
	# Twin white stripes on the bonnet and on the roof.
	for s: float in [-0.14, 0.14]:
		_wm_box(_wm_at(c, deg, 1.35, s), deg, 0.7, 0.07, y + 0.8, y + 0.83, WM_WHITE)
		_wm_box(_wm_at(c, deg, -0.2, s), deg, 0.4, 0.07, y + 1.27, y + 1.3, WM_WHITE)
	# Frog-eye lamps on the wings, the black splitter and sills, the tail bar.
	for s: float in [-0.56, 0.56]:
		var e := _wm_at(c, deg, 1.72, s)
		_prism(_circle(_w(e.x, e.y), 0.17, 8), y + 0.66, y + 0.86, WM_WHITE, WM_WARM, M_STONE, M_LAMP)
	_wm_box(_wm_at(c, deg, 2.2, 0.0), deg, 0.12, 0.8, y + 0.12, y + 0.22, WM_BLACK)
	_wm_box(_wm_at(c, deg, -2.24, 0.0), deg, 0.05, 0.6, y + 0.5, y + 0.57, Color(1.0, 0.12, 0.1), M_LAMP)
	# The wing: two swan necks and a black plate with red end plates.
	for s: float in [-0.42, 0.42]:
		_wm_box(_wm_at(c, deg, -1.85, s), deg, 0.06, 0.03, y + 0.8, y + 1.3, WM_BLACK)
	_wm_box(_wm_at(c, deg, -1.92, 0.0), deg, 0.22, 0.92, y + 1.3, y + 1.36, WM_BLACK)
	for s: float in [-0.93, 0.93]:
		_wm_box(_wm_at(c, deg, -1.92, s), deg, 0.25, 0.02, y + 1.2, y + 1.42, red)
	# The wheels: black tyres, silver rims outside, the rear ones fatter.
	for w: Array in [[1.38, 0.82, 0.11], [-1.32, 0.88, 0.15]]:
		for sg: float in [-1.0, 1.0]:
			var a: float = w[0]
			var side: float = float(w[1]) * sg
			_wm_box(_wm_at(c, deg, a, side), deg, 0.33, float(w[2]), y, y + 0.64, WM_TYRE)
			_wm_box(_wm_at(c, deg, a, side + sg * (float(w[2]) + 0.01)), deg, 0.19, 0.01, y + 0.14, y + 0.5, Color("#9a9ea6"))
