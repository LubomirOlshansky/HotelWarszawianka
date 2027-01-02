extends "res://scripts/place.gd"
## Towarowa 22's street life (F, 2026-11-16, the playtest screenshot of the bare lot by Rondo
## Daszyńskiego; laid out again 2026-12-24 with the new quarter): what the finished ground
## carries, from the architects' pictures (docs/landmarks/specs/towarowa22.md). Nowa Wronia is a
## walking street with café terraces under the ground floors, there are benches in the garden of
## the old printing hall and on the green by Towarowa, a café terrace under the pavilion, seats
## along the park's winding paths, planters, lamps, bike docks, and people. The ground itself is
## the site's (landmarks/towarowa.gd, 0.15-0.50 m over the terrain); this only dresses it.
## Static, in the actors' material through `pour`: one draw call per sector, no colliders (like
## the map's benches the pieces are drive-through). Strolling people are the crowd system's.
## Props are the shared ones (props.gd); nothing here names a brand.

const Props := preload("res://scripts/props.gd")
const ParkLife := preload("res://scripts/park_props_life.gd")

## The quarter's street grid (landmarks/towarowa.gd TQ_O, TQ_S, TQ_T): `s` from Pańska to
## Srebrna, `t` from Towarowa to Miedziana.
const FRAME_O := Vector2(-2635.5, 470.0)
const FRAME_S := Vector2(0.3200, 0.9474)
const FRAME_T := Vector2(0.9474, -0.3200)
## The finished ground's height over the terrain (the lawn's 0.26 and the paving's 0.15-0.21 pass
## under it): pieces stand on it, not in it.
const LIFT := 0.27
## People are drawn about two thirds larger than life: at the phone's isometric scale a true-size person is a few pixels.
const PERSON := 1.7
## Which way a piece's front faces, degrees from +s towards +t.
const FACES := {"+s": 0.0, "-s": 180.0, "+t": 90.0, "-t": -90.0}
const SHIRTS := ["#c8282a", "#2a62d1", "#f2c12e", "#f4f2ec", "#3a7d44", "#7a52b8", "#e8762a", "#2b2730",
	"#e8a6b8", "#4fb3c9", "#8a5a3c", "#d9d2c0"]
const TROUSERS := ["#2d3442", "#3b3f48", "#6b5a48", "#23262c", "#4a5568"]
const CANOPIES := ["#2f6b4f", "#f4f1de", "#c8282a", "#24324a", "#e8d36a", "#e07a5f"]

## [kind, s, t, face, extra]. cafe: extra = canopy index (+ a seated pair when odd); bench: extra =
## length (and a seated person on every second one); planter: flower colour; heater, lamp, dock:
## extra unused or n bikes; stand: extra = shirt index (a person standing, looking along `face`).
const ITEMS := [
	# Towarowa's frontage, along the street: lamps, planters between the benches, bike docks.
	["lamp", 24.5, 11.2, "-t", null], ["lamp", 60.0, 17.1, "-t", null], ["lamp", 95.5, 23.1, "-t", null], ["lamp", 131.0, 29.0, "-t", null],
	["lamp", 166.5, 35.0, "-t", null], ["lamp", 202.0, 40.9, "-t", null], ["lamp", 237.5, 46.8, "-t", null], ["planter", 35.9, 15.7, "-t", "#e8a6b8"],
	["planter", 71.4, 21.7, "-t", "#f2c12e"], ["planter", 106.9, 27.6, "-t", "#c8282a"], ["planter", 142.4, 33.6, "-t", "#f4f2ec"], ["planter", 177.9, 39.5, "-t", "#e8762a"],
	["planter", 213.4, 45.4, "-t", "#7a52b8"], ["bench", 27.9, 15.2, "-t", 3.2], ["bench", 47.6, 18.5, "-t", 3.2], ["bench", 83.1, 24.4, "-t", 3.2],
	["bench", 118.6, 30.4, "-t", 3.2], ["bench", 154.1, 36.3, "-t", 3.2], ["bench", 189.6, 42.3, "-t", 3.2], ["bench", 225.1, 48.2, "-t", 3.2],
	["dock", 39.3, 19.3, "+s", 6], ["dock", 163.6, 40.0, "+s", 6],
	# Café terraces on Nowa Wronia: under the red tower and the stone one, the green terraces, the flats and Gutenberga.
	["cafe", 101.5, 102.2, "+t", 0], ["cafe", 105.2, 102.2, "+t", 1], ["cafe", 112.2, 102.2, "+t", 2], ["cafe", 115.6, 102.2, "+t", 3],
	["cafe", 133.0, 106.6, "+t", 2], ["cafe", 136.6, 106.6, "+t", 3], ["cafe", 140.2, 106.6, "+t", 4], ["cafe", 148.0, 106.6, "+t", 3],
	["cafe", 151.6, 106.6, "+t", 4], ["cafe", 104.0, 122.6, "-t", 5], ["cafe", 107.6, 122.6, "-t", 4], ["cafe", 118.0, 122.6, "-t", 5],
	["cafe", 121.6, 122.6, "-t", 0], ["cafe", 132.0, 122.6, "-t", 5], ["cafe", 135.6, 122.6, "-t", 0], ["cafe", 148.0, 122.6, "-t", 1],
	["cafe", 184.0, 123.0, "+t", 0], ["cafe", 187.6, 123.0, "+t", 1], ["cafe", 191.2, 123.0, "+t", 2], ["cafe", 203.0, 123.0, "+t", 1],
	["cafe", 206.6, 123.0, "+t", 2], ["cafe", 221.0, 123.0, "+t", 3], ["cafe", 224.6, 123.0, "+t", 2], ["cafe", 195.0, 146.6, "-t", 3],
	["cafe", 198.6, 146.6, "-t", 4], ["cafe", 202.2, 146.6, "-t", 3], ["cafe", 211.0, 146.6, "-t", 4], ["cafe", 214.6, 146.6, "-t", 5],
	["heater", 109.0, 102.2, "+t", null], ["heater", 144.4, 106.6, "+t", null], ["heater", 111.6, 122.6, "-t", null], ["heater", 125.6, 122.6, "-t", null],
	["heater", 195.0, 123.0, "+t", null], ["heater", 206.4, 146.6, "-t", null],
	# Lamps and planters down the middle, benches between them.
	["lamp", 12.0, 104.0, "+t", null], ["lamp", 32.0, 105.0, "+t", null], ["lamp", 54.0, 106.0, "+t", null], ["lamp", 86.0, 112.0, "+t", null],
	["lamp", 106.0, 113.0, "+t", null], ["lamp", 126.0, 113.0, "+t", null], ["lamp", 146.0, 113.0, "+t", null], ["lamp", 176.0, 130.0, "+t", null],
	["lamp", 196.0, 130.0, "+t", null], ["lamp", 216.0, 130.0, "+t", null], ["lamp", 236.0, 130.0, "+t", null], ["lamp", 166.0, 60.0, "+t", null],
	["lamp", 166.0, 84.0, "+t", null], ["lamp", 85.0, 64.0, "+t", null], ["lamp", 85.0, 86.0, "+t", null], ["lamp", 163.0, 158.0, "+t", null],
	["lamp", 170.0, 190.0, "+t", null], ["lamp", 170.0, 214.0, "+t", null], ["planter", 96.0, 113.0, "+t", "#f2c12e"], ["planter", 116.0, 113.0, "+t", "#c8282a"],
	["planter", 136.0, 113.0, "+t", "#e8a6b8"], ["planter", 156.0, 113.0, "+t", "#f4f2ec"], ["planter", 186.0, 130.0, "+t", "#e8762a"], ["planter", 206.0, 130.0, "+t", "#7a52b8"],
	["planter", 226.0, 130.0, "+t", "#f2c12e"], ["bench", 101.0, 111.4, "-t", 2.6], ["bench", 121.0, 114.6, "+t", 2.6], ["bench", 141.0, 111.4, "-t", 2.6],
	["bench", 191.0, 128.4, "-t", 2.6], ["bench", 211.0, 131.6, "+t", 2.6], ["bench", 166.0, 72.0, "+s", 2.6], ["bench", 85.0, 75.0, "-s", 2.6],
	# People on the walking streets: couples and friends chatting, some crossing alone.
	["stand", 90.0, 109.0, "+s", 2], ["stand", 91.4, 109.5, "-s", 3], ["stand", 90.6, 110.5, "+t", 0], ["stand", 99.0, 116.5, "+t", 9],
	["stand", 100.4, 117.0, "-t", 7], ["stand", 110.0, 109.4, "+s", 2], ["stand", 111.4, 109.9, "-s", 11], ["stand", 119.0, 118.0, "+t", 1],
	["stand", 128.0, 110.0, "+s", 11], ["stand", 129.4, 110.5, "-s", 10], ["stand", 128.6, 111.5, "+t", 5], ["stand", 138.0, 117.5, "+t", 1],
	["stand", 139.4, 118.0, "-t", 3], ["stand", 150.0, 110.0, "+s", 4], ["stand", 151.4, 110.5, "-s", 0], ["stand", 160.0, 116.0, "+t", 5],
	["stand", 161.4, 116.5, "-t", 9], ["stand", 160.6, 117.5, "-s", 2], ["stand", 173.0, 127.0, "+s", 8], ["stand", 174.4, 127.5, "-s", 10],
	["stand", 181.0, 134.0, "+t", 11], ["stand", 189.0, 126.6, "+s", 6], ["stand", 190.4, 127.1, "-s", 11], ["stand", 199.0, 134.0, "+t", 0],
	["stand", 200.4, 134.5, "-t", 9], ["stand", 199.6, 135.5, "-s", 0], ["stand", 209.0, 127.0, "+s", 9], ["stand", 219.0, 134.4, "+t", 4],
	["stand", 220.4, 134.9, "-t", 4], ["stand", 230.0, 127.0, "+s", 6], ["stand", 231.4, 127.5, "-s", 3], ["stand", 242.0, 133.0, "+t", 2],
	["stand", 243.4, 133.5, "-t", 1], ["stand", 168.0, 52.0, "+s", 9], ["stand", 169.4, 52.5, "-s", 8], ["stand", 164.0, 66.0, "+t", 11],
	["stand", 168.0, 98.0, "+s", 9], ["stand", 169.4, 98.5, "-s", 0], ["stand", 83.0, 56.0, "+t", 11], ["stand", 87.0, 70.0, "+s", 5],
	["stand", 88.4, 70.5, "-s", 9], ["stand", 83.0, 94.0, "+t", 5], ["stand", 84.4, 94.5, "-t", 4], ["stand", 20.0, 103.0, "+s", 2],
	["stand", 21.4, 103.5, "-s", 6], ["stand", 44.0, 103.6, "+t", 4], ["stand", 62.0, 105.0, "+s", 10], ["stand", 63.4, 105.5, "-s", 8],
	["stand", 36.0, 60.0, "+t", 2], ["stand", 166.0, 146.0, "+s", 4], ["stand", 167.4, 146.5, "-s", 4], ["stand", 161.0, 136.0, "+t", 10],
	["stand", 162.4, 136.5, "-t", 11], ["stand", 170.0, 170.0, "+s", 2], ["stand", 170.0, 226.0, "+t", 6], ["stand", 171.4, 226.5, "-t", 0],
	["stand", 170.0, 252.0, "+s", 5], ["stand", 171.4, 252.5, "-s", 8], ["stand", 170.0, 280.0, "+t", 0], ["stand", 95.0, 63.0, "+s", 6],
	["stand", 126.0, 80.0, "+t", 4], ["stand", 127.4, 80.5, "-t", 8], ["stand", 106.0, 62.0, "+s", 4], ["stand", 176.0, 146.0, "+t", 8],
	["stand", 228.0, 146.5, "+s", 6], ["stand", 229.4, 147.0, "-s", 6],
	# The green by Towarowa: seats along its path, people on the grass.
	["bench", 51.0, 36.0, "-t", 2.8], ["bench", 61.0, 25.6, "+t", 2.8], ["bench", 72.0, 33.4, "-s", 2.8], ["bench", 86.0, 33.0, "+t", 2.8],
	["lamp", 43.0, 34.0, "+t", null], ["lamp", 62.0, 33.0, "+t", null], ["lamp", 80.0, 38.0, "+t", null], ["stand", 60.0, 40.0, "+s", 4],
	["stand", 61.4, 40.6, "-s", 9], ["stand", 78.0, 43.0, "+t", 2], ["stand", 47.0, 24.0, "+s", 7], ["stand", 70.0, 37.5, "-t", 0],
	# The garden of the old hall and the one before it, the Office House's lawn.
	["bench", 104.0, 176.6, "-t", 3.0], ["bench", 118.0, 176.6, "-t", 3.0], ["bench", 134.0, 176.6, "-t", 3.0], ["bench", 121.4, 188.0, "-s", 3.0],
	["bench", 121.4, 200.0, "-s", 3.0], ["bench", 121.4, 210.0, "-s", 3.0], ["bench", 144.6, 190.0, "+s", 3.0], ["bench", 144.4, 206.0, "+s", 3.0],
	["bench", 33.0, 205.6, "-t", 3.0], ["bench", 24.0, 199.4, "+t", 3.0], ["stand", 111.0, 169.0, "+s", 1], ["stand", 112.4, 169.6, "-s", 9],
	["stand", 143.0, 172.0, "+t", 4], ["stand", 100.0, 208.0, "-t", 10], ["stand", 101.4, 208.6, "-s", 3], ["stand", 133.0, 190.0, "+t", 7],
	["stand", 152.0, 197.0, "+s", 5], ["stand", 153.4, 197.8, "-s", 11], ["stand", 138.0, 204.0, "-t", 8], ["stand", 98.0, 192.0, "+t", 2],
	["stand", 30.0, 196.0, "+s", 6], ["stand", 31.4, 196.8, "-s", 0], ["stand", 209.0, 172.0, "+t", 5], ["stand", 207.0, 262.0, "+s", 3],
	["stand", 208.4, 262.6, "-s", 9],
	# The pavilion's terrace over the park.
	["cafe", 88.0, 236.4, "+t", 0], ["cafe", 91.6, 236.4, "+t", 1], ["cafe", 95.2, 236.4, "+t", 2], ["cafe", 104.0, 236.4, "+t", 3],
	["cafe", 107.6, 236.4, "+t", 4], ["cafe", 111.2, 236.4, "+t", 5], ["cafe", 120.0, 236.4, "+t", 0], ["cafe", 123.6, 236.4, "+t", 1],
	["cafe", 127.2, 236.4, "+t", 2], ["heater", 99.6, 236.4, "+t", null], ["heater", 115.6, 236.4, "+t", null], ["lamp", 84.5, 236.2, "+t", null],
	["lamp", 101.5, 236.2, "+t", null], ["lamp", 117.5, 236.2, "+t", null], ["lamp", 129.8, 236.2, "+t", null],
	# People in the park.
	["stand", 96.0, 250.0, "+t", 3], ["stand", 97.4, 250.8, "-s", 6], ["stand", 118.0, 247.0, "-t", 0], ["stand", 127.0, 257.0, "+s", 11],
	["stand", 141.4, 256.0, "-t", 5], ["stand", 142.8, 256.6, "+s", 8], ["stand", 98.0, 281.0, "+s", 2], ["stand", 101.0, 277.0, "-t", 4],
	["stand", 95.0, 284.0, "+t", 10], ["stand", 118.0, 278.0, "+s", 1], ["stand", 119.4, 278.6, "-s", 7], ["stand", 148.0, 276.0, "-t", 9],
	["stand", 110.0, 260.0, "+s", 5], ["stand", 84.0, 248.0, "+t", 6], ["stand", 146.0, 239.5, "+s", 2], ["stand", 144.0, 298.0, "+t", 0],
	["stand", 109.0, 300.0, "-t", 3], ["stand", 134.0, 287.0, "+s", 4],
]

## The park's benches, [where, the point of the path it looks at].
const PARK_SEATS := [
	[Vector2(76.9, 251.0), Vector2(80.0, 251.5)], [Vector2(98.0, 264.6), Vector2(98.6, 268.0)], [Vector2(118.0, 265.0), Vector2(118.6, 268.4)],
	[Vector2(139.0, 250.0), Vector2(136.0, 249.0)], [Vector2(100.0, 242.0), Vector2(100.0, 239.0)], [Vector2(120.0, 242.2), Vector2(120.0, 239.0)],
	[Vector2(110.2, 278.0), Vector2(107.2, 278.0)], [Vector2(112.6, 291.2), Vector2(115.0, 288.4)], [Vector2(150.0, 291.4), Vector2(150.0, 288.4)],
	[Vector2(165.6, 270.0), Vector2(162.8, 270.0)], [Vector2(150.0, 267.4), Vector2(150.0, 264.4)], [Vector2(81.4, 283.0), Vector2(84.6, 282.0)],
	[Vector2(97.0, 296.4), Vector2(97.0, 293.4)], [Vector2(134.0, 279.0), Vector2(131.0, 278.0)],
]
const PARK_LAMPS := [
	Vector2(83.0, 245.0), Vector2(81.5, 260.0), Vector2(107.0, 266.6), Vector2(127.0, 262.4), Vector2(133.0, 245.0), Vector2(110.0, 242.0),
	Vector2(104.6, 275.0), Vector2(110.6, 285.0), Vector2(136.0, 289.4), Vector2(159.0, 288.0), Vector2(156.6, 266.0), Vector2(82.4, 275.0),
	Vector2(86.0, 292.0), Vector2(112.4, 303.0), Vector2(148.4, 303.0), Vector2(158.0, 243.6),
]


static func at(s: float, t: float) -> Vector2:
	return FRAME_O + FRAME_S * s + FRAME_T * t


## The yaw that turns a prop's -z front to `face` (FACES key).
static func yaw_of(face: String) -> float:
	var deg: float = FACES[face]
	var f := FRAME_S * cos(deg_to_rad(deg)) + FRAME_T * sin(deg_to_rad(deg))
	return atan2(-f.x, -f.y)


func _xf(s: float, t: float, yaw: float) -> Transform3D:
	var p := at(s, t)
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y) + LIFT, p.y))


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for item: Array in ITEMS:
		var xf := _xf(float(item[1]), float(item[2]), yaw_of(item[3]))
		match str(item[0]):
			"cafe":
				var k: int = item[4]
				Props.add_cafe_set(st, xf, Color(CANOPIES[k % CANOPIES.size()]))
				# Two chairs at local z = -0.6 and +0.6: people in two of three sets.
				if k % 4 != 3:
					_seated(st, xf, Vector3(0.0, 0.0, -0.575), k, true, 0.46)
				if k % 4 != 1:
					_seated(st, xf, Vector3(0.0, 0.0, 0.575), k + 5, false, 0.46)
			"bench":
				Props.add_long_bench(st, xf, float(item[4]))
				if count % 2 == 0:
					_seated(st, xf, Vector3(-0.5, 0.0, -0.05), count, false)
					if float(item[4]) > 2.8:
						_seated(st, xf, Vector3(0.45, 0.0, -0.05), count + 3, false)
			"planter":
				_bed(st, xf, Color(item[4]))
			"heater":
				Props.add_patio_heater(st, xf)
			"lamp":
				Props.add_park_lamp(st, xf)
			"dock":
				Props.add_bike_dock(st, xf, int(item[4]))
			"stand":
				_person(st, xf, int(item[4]))
		count += 1
	_park_seats(st)
	pour(st, true, "Towarowa22Life")


## A raised bed (a stone kerb, a clipped hedge and a row of flowers, 3 m long): the quarter's planters.
func _bed(st: SurfaceTool, xf: Transform3D, flower: Color) -> void:
	var stone := Color("#bdb8ad")
	Props._xbox(st, xf, Vector3(0, 0.25, 0), Vector3(3.0, 0.5, 0.8), stone)
	Props._xbox(st, xf, Vector3(0, 0.62, 0), Vector3(2.7, 0.34, 0.6), Color("#4f7a3a"))
	for k in 5:
		Props._xbox(st, xf, Vector3((k - 2) * 0.55, 0.9, 0.0), Vector3(0.3, 0.26, 0.4), flower)


## One standing person at `xf`, dressed in the quarter's colours.
func _person(st: SurfaceTool, xf: Transform3D, k: int) -> void:
	var b := xf.basis.scaled(Vector3.ONE * PERSON)
	Props.add_person(st, Transform3D(b, xf.origin), Color(SHIRTS[k % SHIRTS.size()]), Color(TROUSERS[k % TROUSERS.size()]))


## Sit with the thighs above the seat and the shins past its front. Café chairs face the table.
func _seated(st: SurfaceTool, xf: Transform3D, off: Vector3, k: int, flip: bool, seat := 0.48) -> void:
	var f := xf
	f.origin += xf.basis * off
	if flip:
		f.basis = xf.basis * Basis(Vector3.UP, PI)
	var colour := k + 3
	ParkLife.add_seated(st, f, Color(SHIRTS[colour % SHIRTS.size()]), seat, Color(TROUSERS[colour % TROUSERS.size()]))


## The park's benches beside the winding paths, facing them, and the lamps between.
func _park_seats(st: SurfaceTool) -> void:
	for k in PARK_SEATS.size():
		var here: Vector2 = PARK_SEATS[k][0]
		var toward: Vector2 = (PARK_SEATS[k][1] as Vector2) - here
		var f := FRAME_S * toward.x + FRAME_T * toward.y
		var xf := _xf(here.x, here.y, atan2(-f.x, -f.y))
		Props.add_long_bench(st, xf, 2.8)
		if k % 2 == 0:
			_seated(st, xf, Vector3(-0.4, 0.0, -0.05), k, false)
			_seated(st, xf, Vector3(0.4, 0.0, -0.05), k + 4, false)
	for lamp: Vector2 in PARK_LAMPS:
		Props.add_park_lamp(st, _xf(lamp.x, lamp.y, 0.0))
	count += PARK_SEATS.size() + PARK_LAMPS.size()
