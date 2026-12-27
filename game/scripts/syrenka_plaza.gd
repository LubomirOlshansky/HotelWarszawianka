extends "res://scripts/place.gd"
## The Syrenka's plaza on the upper Vistula boulevard (F, 2026-11-20: his screenshot of the bare
## plaza, then Google Maps photos of the "Fontanna", 2019 and 2024): behind the riverside Mermaid
## (site `syrenka_powisle`, landmarks/river.gd), on her axis 22-74 m back towards the Copernicus
## Science Centre, lies the water mirror: flush dark granite (OSM's `fountain` surface, drawn dark by
## map_builder's DRY_FOUNTAINS, not as a pool) under a thin film of water that reads slate blue in
## the street photos of 2025 and 2026, with jets from nozzles in the slabs and a loose scatter of
## light strips that glow after dark (F, 2026-12-23: make the fountains better). Between it and the
## statue: rough red-granite boulders as seats on the bridge's side, sandstone planters with clipped
## hedges and wooden benches on the metro's side.
## Built at runtime on both city paths as a place: one mesh poured in the actors' material, no draw
## call of its own; the strips, nozzles and jets glow at night through LIT_SIGN (no lights).
## Nothing here is solid: drive-through, like the map's benches, and the mirror is dry ground.
##
## Frame: the statue's (Shared.POWISLE_SYRENKA): `u` down to the river (she looks along -v, to the bridge), `v`
## along the edge towards the metro. The plaza is the upper level, u < -4.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Shared := preload("res://scripts/landmarks/shared.gd")

const STRIP := Color("#d5e2e0")
const JET := Color("#e9f1ef")
const FOAM := Color("#cfe3ea")
const FILM: Array[Color] = [Color("#2f5168"), Color("#33566d"), Color("#2c4d63"), Color("#4f7f9c")]
const BOULDER := Color("#8e5a4b")
const BOULDER_HI := Color("#a66f5d")
const SAND := Color("#cdb48a")
const HEDGE := Color("#2f5a33")
const HEDGE_HI := Color("#3e6e3f")
const TIMBER := Color("#8a6a48")
const STEEL := Color("#3c3f44")

## The water mirror in the frame (OSM's fountain ring (492,-647) (499,-640) (538,-674) (531,-681)):
## u MIRROR_U0..MIRROR_U1 along her axis, v within MIRROR_V0..MIRROR_V1.
const MIRROR_U0 := -73.2
const MIRROR_U1 := -22.2
const MIRROR_V0 := -4.4
const MIRROR_V1 := 5.0
## The film lies in from the slabs' edge by FILM_IN, in tiles about FILM_TILE m long that follow the ground; it
## and the lights are laid FILM_UP and LIGHT_UP over the ground (map_builder drapes its surfaces 0.08 m over it and the
## mirror's slabs over that, so flush boxes vanished under them).
const FILM_IN := 0.45
const FILM_TILE := 3.2
const FILM_UP := 0.09
const LIGHT_UP := 0.12
## Rows of light strips every STRIP_ROW m, along the mirror; two lines of jets JET_ROW m
## apart along the middle.
const STRIP_ROW := 2.6
const JET_ROW := 2.6
const JETS_U0 := -66.0
const JETS_U1 := -28.0
## [u, v, yaw, length]: the red-granite boulders between the mirror's end and the statue.
const BOULDERS := [[-12.8, -7.6, 1.5, 2.3], [-9.2, -7.7, 1.35, 2.1], [-5.6, -7.5, 1.45, 2.0],
		[-4.4, 7.6, 1.6, 2.0]]
## The planters' centres (u) on the metro's side, at PLANTER_V.
const PLANTERS: Array[float] = [-12.4, -8.0]
const PLANTER_V := 8.8

var _st: SurfaceTool
var _o: Vector2
var _a: Vector2
var _b: Vector2


func build() -> void:
	_o = Shared.POWISLE_SYRENKA
	_a = Shared.POWISLE_SYRENKA_FWD
	_b = Vector2(-_a.y, _a.x)
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mirror()
	for bd: Array in BOULDERS:
		_boulder(bd[0], bd[1], bd[2], bd[3])
	for u: float in PLANTERS:
		_planter(u, PLANTER_V)
	pour(_st, true, "SyrenkaPlaza")


## The world point of a frame (u, v) on the ground, `up` m over it.
func _at(u: float, v: float, up := 0.0) -> Vector3:
	var p := _o + _a * u + _b * v
	return Vector3(p.x, map.ground_height(p.x, p.y) + up, p.y)


## A box at frame (u, v), `yaw` turned from the frame's axes, `size` (x along u, y up, z along v),
## standing on the ground (its base `up` m over it).
func _box(u: float, v: float, yaw: float, size: Vector3, up: float, colour: Color, part := Props.FIXED) -> void:
	var fwd := Vector3(_a.x, 0.0, _a.y)
	var side := Vector3(_b.x, 0.0, _b.y)
	var x := fwd * cos(yaw) + side * sin(yaw)
	var z := side * cos(yaw) - fwd * sin(yaw)
	var basis := Basis(x, Vector3.UP, z)
	Props.obox(_st, _at(u, v, up + size.y * 0.5), basis, size, colour, part)
	count += 1


## The water mirror: the film in tiles of close slate blues, a few paler where the sky lies in it, three staggered light strips a row, and two
## lines of jets of uneven height, each with a ring of foam at its foot (their hidden undersides 3 cm apart, so no two
## faces share a plane).
func _mirror() -> void:
	var u0 := MIRROR_U0 + FILM_IN
	var v0 := MIRROR_V0 + FILM_IN
	var length := MIRROR_U1 - FILM_IN - u0
	var width := MIRROR_V1 - FILM_IN - v0
	var nu := ceili(length / FILM_TILE)
	var nv := ceili(width / FILM_TILE)
	var tile := Vector3(length / nu, 0.04, width / nv)
	for i in nu:
		for j in nv:
			_box(u0 + (i + 0.5) * tile.x, v0 + (j + 0.5) * tile.z, 0.0, tile, FILM_UP, FILM[3 if (i * 5 + j * 3) % 11 == 0 else (i * 2 + j) % 3])
	for r in floori(length / STRIP_ROW):
		for k in 3:
			var v := v0 + width * (k + (0.3 if r % 2 == 0 else 0.7)) / 3.0
			_box(u0 + (r + 0.5) * STRIP_ROW, v, 0.0, Vector3(1.4, 0.04, 0.12), LIGHT_UP, STRIP, Models.LIT_SIGN)
	for r in floori((JETS_U1 - JETS_U0) / JET_ROW) + 1:
		for side in 2:
			var u := JETS_U0 + r * JET_ROW + side * JET_ROW * 0.5
			var v := v0 + width * (0.3 + 0.4 * side)
			var h := 0.7 + 0.35 * float((r * 2 + side) % 4)
			_box(u, v, 0.4, Vector3(0.62, 0.05, 0.62), LIGHT_UP, FOAM)
			_box(u, v, 0.0, Vector3(0.22, h * 0.6, 0.22), LIGHT_UP + 0.03, FOAM, Models.LIT_SIGN)
			_box(u, v, 0.6, Vector3(0.11, h, 0.11), LIGHT_UP + 0.06, JET, Models.LIT_SIGN)


## A boulder seat: a long rough red-granite block with a flatter, lighter top.
func _boulder(u: float, v: float, yaw: float, length: float) -> void:
	_box(u, v, yaw, Vector3(length, 0.42, 0.95), -0.05, BOULDER)
	_box(u + 0.05, v, yaw + 0.04, Vector3(length - 0.25, 0.14, 0.78), 0.33, BOULDER_HI)


## A sandstone planter with a clipped hedge, and a timber bench facing the plaza.
func _planter(u: float, v: float) -> void:
	_box(u, v, 0.0, Vector3(4.4, 0.5, 1.5), 0.0, SAND)
	_box(u, v, 0.0, Vector3(4.1, 0.75, 1.2), 0.5, HEDGE)
	_box(u, v, 0.0, Vector3(3.9, 0.08, 1.0), 1.25, HEDGE_HI)
	var bv := v - 1.45
	for du: float in [-0.75, 0.75]:
		_box(u + du, bv, 0.0, Vector3(0.08, 0.42, 0.5), 0.0, STEEL)
	_box(u, bv, 0.0, Vector3(1.9, 0.07, 0.5), 0.42, TIMBER)
	_box(u, bv + 0.27, 0.0, Vector3(1.9, 0.4, 0.06), 0.45, TIMBER)
