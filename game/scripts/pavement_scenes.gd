extends RefCounted
## The pavement stage (docs/design/eventful-drives.md, pack 1 step 2): small scenes that need no lane, so a
## street with one lane can have them too. crash_scenes.gd owns the timing, the beat, the exposure, the talk
## and the clearing, as for its roadside kinds; this finds the room beside the kerb and plays the scene.
##
## Lawina paczek ("parcels"): a courier shuffles along the kerb behind a stack taller than he is. As the player
## comes up he turns, the stack goes over and the boxes tumble into the gutter, where cars send them flying
## (loose_boxes.gd, owned by soft_things.gd). He steps back and jumps up and down. Nobody is hit, nothing is paid.
##
## The room: a strip STRIP m deep along the kerb and ALONG m to either side, off every mapped footway (their
## walkers pass behind it), with GAP m more of free pavement for them, no wall, post or fence, no tree or lamp, no parked car
## in it or at the kerb, and nobody standing there. The boxes' spots are fixed inside it, so all of it is
## known to be free before anything appears.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")

const KINDS := ["parcels"]
## Couriers work these hours.
const HOURS := Vector2(8.0, 21.0)

## The stage's half length along the street, its depth from the kerb, the walkers' gap behind it (m), and the
## room it keeps from either end of its road.
const ALONG := 3.2
const STRIP := 1.9
const GAP := 1.1
const END_ROOM := 12.0
## Where the stage may stand past a place that has no room (m, up to route_ahead.gd's next one).
const SLIDES: Array[float] = [0.0, 5.0, 10.0]
## A footway runs within this of the stage: it is a pavement, not a verge.
const FOOTWAY_NEAR := 3.0
## The parked cars are asked for this far onto the road.
const ROADSIDE := 1.4
## What a wall, a post or a fence is looked for in: from LOW to LOW + HIGH m over the ground.
const LOW := 0.3
const HIGH := 1.5
## A lamp's post stands within this of its head (m).
const LAMP_ARM := 1.4

## The courier along the street and from the kerb (m), and the figure.
const COURIER_AT := Vector2(0.0, 1.0)
const PEOPLE := [["courier", "#e0503a", 0.1]]
const LINES := "parcel_scene"
const TALK_CARRY := "carry"
const TALK_SPILT := "spilt"
## Where the boxes come to rest: along the street and from the kerb (negative: in the gutter).
const SPOTS := [Vector2(0.6, -0.6), Vector2(-1.4, -0.7), Vector2(2.2, -0.45), Vector2(-2.5, 0.35), Vector2(1.3, 0.55),
		Vector2(2.6, 1.0), Vector2(-1.4, 1.2)]
## The stack, from the bottom up: bigger than life, to be read from 40 m up, and pale against the asphalt.
const SIZES: Array[Vector3] = [Vector3(1.02, 0.58, 0.8), Vector3(0.92, 0.54, 0.78), Vector3(0.96, 0.5, 0.74),
		Vector3(0.8, 0.56, 0.7), Vector3(0.84, 0.46, 0.66), Vector3(0.68, 0.52, 0.62), Vector3(0.6, 0.44, 0.54)]
const PAINTS: Array[Color] = [Color("#e0ab6a"), Color("#f4efe2"), Color("#d2975a"), Color("#ecc184"), Color("#4fb3ab")]
## The hands: in front of him and over the ground (m).
const REACH := 0.62
const HANDS := 0.6

## He walks SHUFFLE m to either side at SHUFFLE_SPEED m/s, the stack swaying SWAY rad.
const SHUFFLE := 0.7
const SHUFFLE_SPEED := 0.55
const SWAY := 0.1
## The stack goes when the player is this many seconds away (kept within LEAD m), or has watched for PATIENCE s.
const LEAD_SECONDS := 2.4
const LEAD := Vector2(13.0, 30.0)
const PATIENCE := 6.0
## The turn to the road (s) and how far the stack leans at its end (rad).
const TURN := 0.45
const TOPPLE := 0.5
## Afterwards he steps back (m from the kerb), hops HOPS times (HOP m high, HOP_TIME s each).
const BACK := 1.6
const HOPS := 5
const HOP := 0.22
const HOP_TIME := 0.42

enum Beat { CARRY, TURN, SPILT }

var graph: LaneGraph
var map: Node3D
var walkers: Node3D
## soft_things.gd: the parked cars, the fences without a collider, and the boxes. Null: no such scenes.
var soft: Node
## Somebody of a queue, a café or a stop stands within so many metres of a point (crowds.gd); empty: no.
var standing_near := Callable()
## wet_streaks.gd, which holds the loaded street lamps' heads. Null: lamps are not asked.
var lamps: Node3D
## (at, from): a driver at `from` sees the ground point `at`, past the roofs and the trees (follow_camera.gd
## `shows`); empty: yes.
var sees := Callable()

var beat := Beat.CARRY
var spilt := 0
var _lay := {}
var _t := 0.0
var _watched := 0.0
var _at := Vector3.ZERO
## The pavement's height under the courier: he moves a step or two, and the lookup is too dear for every frame.
var _ground := 0.0
var _yaw := 0.0
var _from_yaw := 0.0


static func open(hour: float) -> bool:
	return hour >= HOURS.x and hour < HOURS.y


## The systems the stage reads: the footways and the figures, the parked cars, fences and boxes, the people
## who stand in the street, the cars that hit the boxes, the lamps, what the driver sees. Any may be null (switched off).
func join(people: Node3D, soft_things: Node, crowds: Node, cars: Node3D, street_lamps: Node3D,
		driver_sees: Callable) -> void:
	walkers = people
	soft = soft_things
	lamps = street_lamps
	sees = driver_sees
	standing_near = crowds.standing_near if crowds != null else Callable()
	if soft != null and soft.boxes != null and cars != null:
		soft.boxes.traffic_at = cars.overlaps_car_box


func usable() -> bool:
	return soft != null and soft.boxes != null and walkers != null and map != null


## The stage beside edge `e` at `s`: the right kerb first, the left one too on a one-way street. {} without room.
func find(e: int, s: float) -> Dictionary:
	if not usable():
		return {}
	for left: bool in ([false, true] if graph.e_reverse[e] < 0 else [false]):
		var lay := layout(graph, e, s, left)
		if is_free(lay):
			return lay
	return {}


## {mid, along, out (unit: the street's way, from the kerb to the wall), people, spots}. The places have y 0
## until `place`. Static: the check reads it.
static func layout(g: LaneGraph, e: int, s: float, left := false) -> Dictionary:
	var half := g.e_lw[e] * 0.5
	var kerb := g.lane_offset(e, 0) - half if left else g.lane_offset(e, g.e_lanes[e] - 1) + half
	var along := g.direction(e, s)
	var out := Vector2(along.y, -along.x) if left else Vector2(-along.y, along.x)
	var origin := g.point_at(e, s, kerb)
	var spots: Array[Vector3] = []
	for p: Vector2 in SPOTS:
		var q := origin + along * p.x + out * p.y
		spots.append(Vector3(q.x, 0.0, q.y))
	var c := origin + along * COURIER_AT.x + out * COURIER_AT.y
	return {"e": e, "s": s, "kerb": origin, "along": along, "out": out, "mid": c, "cars": [], "spots": spots,
			"people": [[Vector3(c.x, 0.0, c.y), atan2(-along.x, -along.y)]]}


## All of the stage is free now, and a gap for the walkers behind it. The cheap tests come first: most
## places fall at a tree, and a street is searched in one tick.
func is_free(lay: Dictionary) -> bool:
	var kerb: Vector2 = lay["kerb"]
	var along: Vector2 = lay["along"]
	var out: Vector2 = lay["out"]
	var middle := kerb + out * STRIP * 0.5
	for a: float in [-ALONG, 0.0, ALONG]:
		for d: float in [0.1, STRIP * 0.5, STRIP]:
			var q := kerb + along * a + out * d
			if map.crown_over(q.x, q.y):
				return false
	if lamps != null and lamps.lamp_over(middle, along, Vector2(ALONG, STRIP * 0.5) + Vector2.ONE * LAMP_ARM):
		return false
	if not walkers.on_footway(kerb + out * STRIP, FOOTWAY_NEAR):
		return false
	for a: float in [-ALONG, 0.0, ALONG]:
		if walkers.on_footway(middle + along * a, STRIP * 0.5):
			return false
	var ground: float = map.ground_height(middle.x, middle.y)
	# A crown between it and the camera would hide it even from beside it.
	var courier_at := kerb + along * COURIER_AT.x + out * COURIER_AT.y
	var stand := Vector3(courier_at.x, ground, courier_at.y)
	if sees.is_valid() and not bool(sees.call(stand, stand)):
		return false
	var deep := STRIP + GAP
	var c := kerb + out * (deep - ROADSIDE) * 0.5
	var pose := Transform3D(Basis(Vector3.UP, atan2(-along.x, -along.y)), Vector3(c.x, ground + LOW + HIGH * 0.5, c.y))
	if soft.overlaps_car_box(pose, Vector3(deep + ROADSIDE, HIGH, ALONG * 2.0)):
		return false
	# Walls and posts: from just behind the kerb line to the far side of the walkers' gap.
	c = kerb + out * (deep + 0.1) * 0.5
	pose.origin = Vector3(c.x, ground + LOW + HIGH * 0.5, c.y)
	var size := Vector3(deep - 0.1, HIGH, ALONG * 2.0)
	if soft.overlaps_soft_line(pose, size):
		return false
	if standing_near.is_valid() and standing_near.call(Vector3(c.x, ground, c.y), ALONG + 0.6):
		return false
	var box := BoxShape3D.new()
	box.size = size
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = pose
	return map.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## The courier and his stack appear (out of view: crash_scenes.gd asked).
func place(lay: Dictionary, seed_value: int) -> void:
	_lay = lay
	beat = Beat.CARRY
	_t = 0.0
	_watched = 0.0
	for i in lay["spots"].size():
		var p: Vector3 = lay["spots"][i]
		p.y = map.ground_height(p.x, p.z)
		lay["spots"][i] = p
	var stand: Vector2 = lay["mid"]
	_ground = map.ground_height(stand.x, stand.y)
	soft.boxes.pile(SIZES, PAINTS, lay["along"], seed_value)
	animate(0.0, Vector3.INF, 0.0, false)


func clear() -> void:
	if not _lay.is_empty() and soft != null:
		soft.boxes.clear()
	_lay = {}


## Every frame while the scene stands: `player`'s place and speed (m/s), and whether the courier is on the
## player's screen and in sight (the stack waits to be seen going over).
func animate(dt: float, player: Vector3, speed: float, watched: bool) -> void:
	if _lay.is_empty():
		return
	_t += dt
	var along: Vector2 = _lay["along"]
	var out: Vector2 = _lay["out"]
	var kerb: Vector2 = _lay["kerb"]
	var hop := 0.0
	var p := kerb + along * COURIER_AT.x + out * COURIER_AT.y
	match beat:
		Beat.CARRY:
			var leg := SHUFFLE * 2.0 / SHUFFLE_SPEED
			var u := fposmod(_t / leg, 2.0)
			p += along * SHUFFLE * (2.0 * u - 1.0 if u < 1.0 else 3.0 - 2.0 * u)
			_yaw = _face(along if u < 1.0 else -along)
			_set_at(p)
			_carry(SWAY * sin(_t * 2.6))
			if watched:
				_watched += dt
				var away := Vector2(player.x, player.z).distance_to(p)
				if away < clampf(speed * LEAD_SECONDS, LEAD.x, LEAD.y) or _watched > PATIENCE:
					beat = Beat.TURN
					_from_yaw = _yaw
					_t = 0.0
		Beat.TURN:
			var u := minf(_t / TURN, 1.0)
			_yaw = lerp_angle(_from_yaw, _face(-out), smoothstep(0.0, 1.0, u))
			_carry(lerpf(0.0, TOPPLE, u * u))
			if u >= 1.0:
				beat = Beat.SPILT
				_t = 0.0
				spilt += 1
				var yaws := PackedFloat32Array()
				for i in SPOTS.size():
					yaws.append(_face(along) + 1.1 * sin(i * 2.7 + 0.6))
				soft.boxes.spill(_lay["spots"], yaws)
		Beat.SPILT:
			var here := Vector2(_at.x, _at.z)
			var from_kerb := (here - kerb).dot(out)
			if from_kerb < BACK:
				here += out * minf(BACK - from_kerb, dt * 2.2)
			if _t < HOPS * HOP_TIME:
				hop = HOP * absf(sin(PI * _t / HOP_TIME))
			_set_at(here)
	walkers.set_scene(0, _at + Vector3.UP * hop, _yaw, Color(PEOPLE[0][1]), float(PEOPLE[0][2]))


## The courier now (the bubbles, the exposure, the view tests).
func courier() -> Vector3:
	return _at


func tag() -> String:
	return TALK_CARRY if beat == Beat.CARRY else TALK_SPILT


func _set_at(p: Vector2) -> void:
	_at = Vector3(p.x, _ground, p.y)


func _carry(lean: float) -> void:
	var fwd := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	soft.boxes.hold(Transform3D(Basis(Vector3.UP, _yaw), _at + fwd * REACH + Vector3.UP * HANDS), lean, fwd)


static func _face(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)
