extends "res://scripts/place.gd"
## Plac Zbawiciela at night (F 2026-12-07, the night-drive reel: "more taxis, some police" by the
## PLAN C bar): a taxi rank of three on Aleja Wyzwolenia's north kerb, heading for the square,
## two drivers waiting by the head car, and a parked patrol car on the square's paving by the
## bar's arcade with two officers watching the standers (Crowds' `plan_c` site). The cars go
## through `SoftThings.add_parked` (pushable like every parked car, the taxis' roof signs and
## the patrol car's beacons follow the actor shader's night emission); the people are poured
## into the Places sector mesh. Positions from the map's road lines and the reel's top shot
## *guess* (no parked rows here in the map).

const Props := preload("res://scripts/props.gd")

## The rank's head car (the one nearest the square) and the way the cars face (west, to the
## square); the rest line up behind it every TAXI_SPACING m along Aleja Wyzwolenia's north kerb.
const RANK_HEAD := Vector2(-356.0, 1562.6)
const RANK_YAW := PI / 2.0
const RANK_LEN := 3
const TAXI_SPACING := 5.1
## The patrol car on the paving at the kerb, before the café garden's hedge (PLAN C), nose to the square.
const PATROL_AT := Vector2(-384.9, 1541.3)
const PATROL_YAW := deg_to_rad(-146.0)
const TROUSERS := Color("#282c35")
const POLICE_BLUE := Color("#1d2a44")


func build() -> void:
	var taxis: Array[Transform3D] = []
	var basis := Basis(Vector3.UP, RANK_YAW)
	for i in RANK_LEN:
		var at := RANK_HEAD + Vector2(basis.z.x, basis.z.z) * (float(i) * TAXI_SPACING)
		taxis.append(Transform3D(basis, Vector3(at.x, map.terrain_height(at.x, at.y), at.y)))
	var patrol := Transform3D(Basis(Vector3.UP, PATROL_YAW),
			Vector3(PATROL_AT.x, map.terrain_height(PATROL_AT.x, PATROL_AT.y), PATROL_AT.y))
	var parked: Callable = ctx.get("parked", Callable())
	if parked.is_valid():
		parked.call(taxis, _Models.parked_taxi_mesh(), _Models.material())
		var silver := Color(_Models.POLICE_SILVER, 8.0) # Patrol shape 0, active bar mode 2.
		parked.call([patrol] as Array[Transform3D], _Models.police_mesh(false), _Models.material(),
				[silver] as Array[Color])
	count = RANK_LEN + 1

	if ctx.get("film_cast", false):
		return  # a reel puts its own people here (film_cast.gd)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Two drivers at the head car's kerb side, one smoking; two officers by the patrol car's door.
	_person(st, taxis[0], Vector2(-1.4, -0.6), PI / 2.0, Color("#3c647c"), true)
	_person(st, taxis[0], Vector2(-1.5, 0.5), -2.6, Color("#8a6a3f"))
	_person(st, patrol, Vector2(1.5, -0.4), -PI / 2.0, POLICE_BLUE)
	_person(st, patrol, Vector2(1.7, 0.6), -2.2, POLICE_BLUE)
	pour(st, true, "ZbawicielaNightPeople")


## One standing figure `offset` (x across, z along) from a parked car, turned `yaw` from it.
func _person(st: SurfaceTool, car: Transform3D, offset: Vector2, yaw: float, shirt: Color, smoking := false) -> void:
	var foot := car * Vector3(offset.x, 0.0, offset.y)
	foot.y = map.terrain_height(foot.x, foot.z) + 0.02
	Props.add_person(st, Transform3D(car.basis * Basis(Vector3.UP, yaw), foot), shirt, TROUSERS, false, smoking)
