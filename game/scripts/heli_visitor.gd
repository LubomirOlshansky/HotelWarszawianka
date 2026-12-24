extends Node3D
## Kebabulo's helicopter comes to the new player (F 2026-12-24, docs/plans/2026-12-24-first-flight.md
## part 3): on the way to the first delivery's door it comes down beside the street ahead of the car,
## and stands there with its rotor turning while Kebabulo calls. FLY takes off from it.
##
## A helicopter of its own (heli.gd), never the player's: that one stays put away until it flies.
## tajny_klient.gd owns this, says when it may come and hides it when it is taken.

const Heli := preload("res://scripts/heli.gd")
const FirstFlight := preload("res://scripts/first_flight.gd")

## The paving on the right of Świętokrzyska, 25 m before the Pawilon's door: the only open ground there
## clear of the lanes and the trees for the whole rotor (check_first_flight.gd reads both).
const PAD := Vector2(-1176.8, -109.2)
## It comes in from this far up the street (m along ALONG) at this height, out of the player's view.
const FROM := 55.0
const HIGH := 38.0
## The street's way past the pad (west-south-west); it stands with its nose that way.
const ALONG := Vector2(-0.951, 0.309)
## It sets out when the car is this near and coming at it (the cosine): off Marszałkowska, round the corner.
const NEAR := 125.0
const FACING := 0.75
## It is gone once the car is this far away (m).
const GONE := 150.0
## FLY starts from it when the car is this near: it is in the picture then.
const BOARD := 60.0
## The body the car meets (m).
const SIZE := Vector3(2.6, 3.0, 8.0)

enum State {OFF, READY, COMING, STANDS, DONE}

var state := State.OFF
var heli: Heli
var _flight := FirstFlight.new()
var _body: StaticBody3D


## Built out of sight when the first delivery starts, so its meshes are no hitch on the way.
func prepare(map: Node3D) -> void:
	if state != State.OFF:
		return
	state = State.READY
	heli = Heli.new()
	heli.name = "KebabuloHeli"
	heli.always_rich = true  # three draw calls; the boxes are thirty
	heli.searchlight = false
	heli.ground_height = map.ground_height
	heli.top_height = map.top_height
	heli.tallest_near = map.tallest_near
	heli.set_map(map)
	heli.visible = false
	heli.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(heli)
	heli.landed.connect(_landed)


## Every tick of the owner: the car at `at` with its nose along `nose`; `lights` as heli.gd's.
func tick(at: Vector2, nose: Vector2, lights: float) -> void:
	if heli != null:
		heli.lights = lights
	var way := PAD - at
	match state:
		State.READY:
			if way.length() < NEAR and way.normalized().dot(nose) > FACING:
				_come()
		State.COMING, State.STANDS:
			if way.length() > GONE:
				leave()


func _come() -> void:
	state = State.COMING
	var from := PAD + ALONG * FROM
	heli.visible = true
	heli.process_mode = Node.PROCESS_MODE_INHERIT
	var ground: float = heli.ground_height.call(from.x, from.y)
	heli.place(Vector3(from.x, ground + HIGH, from.y), atan2(-ALONG.x, -ALONG.y), HIGH)
	var places: Array[Vector3] = [Vector3(PAD.x, heli.ground_height.call(PAD.x, PAD.y), PAD.y)]
	_flight.start(heli, places)


func _landed() -> void:
	if state != State.COMING:
		return
	state = State.STANDS
	_flight.stop()
	_body = StaticBody3D.new()
	_body.set_meta(&"solid", &"parked")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SIZE
	shape.shape = box
	_body.add_child(shape)
	add_child(_body)
	_body.global_transform = Transform3D(heli.global_basis, heli.global_position + Vector3.UP * SIZE.y * 0.5)


## Where the player boards it, or INF when it isn't standing in the picture round `at`.
func board(at: Vector2) -> Vector3:
	if state == State.STANDS and at.distance_to(PAD) <= BOARD:
		return heli.global_position
	return Vector3.INF


## Taken, or left behind: gone for this drive.
func leave() -> void:
	_flight.stop()
	if heli != null:
		heli.queue_free()
		heli = null
	if _body != null:
		_body.queue_free()
		_body = null
	state = State.DONE
