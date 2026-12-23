extends RefCounted
## The pavement stage (docs/design/eventful-drives.md, pack 1 steps 2 and 3): small scenes that need no lane, so a
## street with one lane can have them too. crash_scenes.gd owns the timing, the beat, the exposure, the talk
## and the clearing, as for its roadside kinds; this finds the room beside the kerb and plays the scene.
##
## Lawina paczek ("parcels"): a courier shuffles along the kerb behind a stack taller than he is. As the player
## comes up he turns, the stack goes over and the boxes tumble into the gutter, where cars send them flying
## (loose_boxes.gd, owned by soft_things.gd). He steps back and jumps up and down. Nobody is hit, nothing is paid.
##
## Hulajnoga ("scooter_stop"): a Kukuryźnik rolls along the pavement, an officer steps out with the lizak up and
## a whistle, the rider gets off and phones somebody; the second officer comes up to write, the first walks
## round the scooter.
##
## Blokada ("clamp"): a car left on the pavement, a city guard in front of it with the clamp in his hands. As the
## player comes up it goes on the wheel with a clank, and the owner runs round the car and pleads. The car is a
## hatch of the traffic's pool that stands in no lane (traffic.gd `park`), so the street drives past it.
## The scooter, the lizak and the clamp are stage_props.gd's.
##
## The room: a strip STRIP m deep along the kerb and ALONG m to either side, off every mapped footway (their
## walkers pass behind it), with GAP m more of free pavement for them, no wall, post or fence, no tree or lamp, no parked car
## in it or at the kerb, and nobody standing there. The boxes' spots are fixed inside it, so all of it is
## known to be free before anything appears.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")
const StageProps := preload("res://scripts/stage_props.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")

const KINDS := ["parcels", "scooter_stop", "clamp"]
## Per kind: the hours it is on, the figures [their tag, shirt, trousers 0..1] (the first is the one the driver
## has to see), its lines (dialogue.json), and who talks: [figure, tag] in turn, before the turn and after it.
const CAST := {
	"parcels": {"hours": Vector2(8.0, 21.0), "people": [["courier", "#e0503a", 0.1]], "lines": "parcel_scene",
			"before": [[0, "carry"]], "after": [[0, "spilt"]]},
	"scooter_stop": {"hours": Vector2(7.0, 24.0), "people": [["officer", "#e8f23a", 0.1], ["officer", "#e8f23a", 0.1]],
			"lines": "scooter_stop", "before": [[0, "halt"]],
			"after": [[RIDER, "rider"], [1, "officer"], [RIDER, "rider"], [0, "officer"], [1, "officer"]]},
	"clamp": {"hours": Vector2(7.0, 22.0), "people": [["guard", "#e0b23a", 0.1], ["owner", "#d98fb0", 0.6]],
			"lines": "clamp_scene", "before": [[0, "waiting"]],
			"after": [[1, "owner"], [0, "guard"], [1, "owner"], [1, "owner"], [0, "guard"]]},
}
## Who talks at a stop when it is the rider, who is a prop and no figure.
const RIDER := 2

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

## The courier along the street and from the kerb (m).
const COURIER_AT := Vector2(0.0, 1.0)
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

## The scooter stop, along the scooter's way and from the kerb (m): where it waits, where it stops; the officer
## with the lizak; the second one first and at the rider's; the first one's walk round the scooter.
const RIDE_FROM := Vector2(-2.6, 0.75)
const RIDE_TO := Vector2(-0.1, 0.75)
const RIDE_TIME := 1.5
const HOODIES: Array[Color] = [Color("#ff5fb4"), Color("#f28c28"), Color("#5fd0ff")]
## The rider beside his scooter (city_life.gd's SC_PHONE).
const RIDER_AT := Vector2(-0.1, 1.35)
const LIZAK_AT := Vector2(1.7, 0.6)
const WRITER_FROM := Vector2(2.7, 1.4)
const WRITER_AT := Vector2(0.95, 1.35)
const ROUND: Array[Vector2] = [Vector2(1.0, 0.25), Vector2(-1.3, 0.25)]
const WALK := 1.1
## The lizak: over the ground, to the officer's side and ahead of him (m), its wave (rad) and pace.
const LIZAK_HAND := Vector3(0.34, 1.35, 0.2)
const LIZAK_WAVE := 0.22

## The clamp, along the car's way and from the kerb (m): the car's middle, the guard, the owner behind the car
## and where he pleads, the way he runs between (behind the car, in the walkers' gap for a second).
const CAR_AT := Vector2(-0.8, 1.05)
const CAR_SHAPE := 0
## The hatch's front axle ahead of its middle, its wheel's middle over the ground and its half width (m).
const CAR_AXLE := 1.28
const CAR_HUB := 0.32
const CAR_SIDE := 0.9
const GUARD_AT := Vector2(1.75, 0.6)
const OWNER_FROM := Vector2(-3.05, 1.0)
const OWNER_WAY: Array[Vector2] = [Vector2(-3.05, 2.5), Vector2(1.9, 2.5), Vector2(2.6, 1.35)]
const OWNER_RUN := 4.2
const CLAMP_TIME := 0.7
const CLAMP_HANDS := Vector2(0.45, 0.95)
## He pleads: a hop with his arms up every PLEAD s, PLEAD_HOPS of them, then a breath.
const PLEAD := 0.5
const PLEAD_HOPS := 4
const PLEAD_REST := 1.6

## Before the player is near, the turn itself, and after it.
enum Beat { WAIT, ACT, AFTER }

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

## (name, at): a sound of the scene (sfx.gd `play_at`); empty: silent.
var cue := Callable()
## The scooter, the lizak and the clamp.
var props: StageProps

var kind := ""
var beat := Beat.WAIT
var spilt := 0
var _lay := {}
var _t := 0.0
var _watched := 0.0
var _at := Vector3.ZERO
## Where each figure stands, and the rider.
var _where: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
## The kind's own way along the kerb, so that its right is the wall's side on either kerb.
var _way := Vector2.RIGHT
var _paint := Color.WHITE
## The clamp goes on the wheel the camera sees: the kerb's side (-1) or the wall's (1).
var _clamp_side := -1.0
## The lizak's disc is turned to the camera: edge on it is a line.
var _viewer_yaw := 0.0
## The pavement's height under the courier: he moves a step or two, and the lookup is too dear for every frame.
var _ground := 0.0
var _yaw := 0.0
var _from_yaw := 0.0


static func open(of: String, hour: float) -> bool:
	var hours: Vector2 = CAST[of]["hours"]
	return hour >= hours.x and hour < hours.y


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
	if usable() and props == null:
		props = StageProps.new()  # here, in the load: its mesh is too much for a driving frame
		map.add_child(props)


func usable() -> bool:
	return soft != null and soft.boxes != null and walkers != null and map != null


## The stage beside edge `e` at `s`: the right kerb first, the left one too on a one-way street. {} without room.
func find(e: int, s: float, of := "parcels") -> Dictionary:
	if not usable():
		return {}
	for left: bool in ([false, true] if graph.e_reverse[e] < 0 else [false]):
		var lay := layout(graph, e, s, left, of)
		if is_free(lay):
			for row: Array in lay["cars"]:
				row[1].y = map.ground_height(row[1].x, row[1].z)
			return lay
	return {}


## {mid, along, out (unit: the street's way, from the kerb to the wall), way (along or against it, the wall on
## its right), people, cars, spots}. The places have y 0 until `find` and `place`. Static: the check reads it.
static func layout(g: LaneGraph, e: int, s: float, left := false, of := "parcels") -> Dictionary:
	var half := g.e_lw[e] * 0.5
	var kerb := g.lane_offset(e, 0) - half if left else g.lane_offset(e, g.e_lanes[e] - 1) + half
	var along := g.direction(e, s)
	var out := Vector2(along.y, -along.x) if left else Vector2(-along.y, along.x)
	var origin := g.point_at(e, s, kerb)
	var way := Vector2(out.y, -out.x)
	var spots: Array[Vector3] = []
	var people: Array = []
	var cars: Array = []
	var stand := func(p: Vector2, face: Vector2) -> void:
		var q := origin + way * p.x + out * p.y
		people.append([Vector3(q.x, 0.0, q.y), _face(face)])
	match of:
		"scooter_stop":
			stand.call(LIZAK_AT, -way)
			stand.call(WRITER_FROM, -way)
		"clamp":
			stand.call(GUARD_AT, -way)
			stand.call(OWNER_FROM, -way)
			var c := origin + way * CAR_AT.x + out * CAR_AT.y
			cars.append(["clamped", Vector3(c.x, 0.0, c.y), _face(way)])
		_:
			stand.call(COURIER_AT, along)
			for p: Vector2 in SPOTS:
				var q := origin + along * p.x + out * p.y
				spots.append(Vector3(q.x, 0.0, q.y))
	var first: Vector3 = people[0][0]
	return {"e": e, "s": s, "kerb": origin, "along": along, "out": out, "way": way, "mid": Vector2(first.x, first.z),
			"cars": cars, "spots": spots, "people": people, "kind": of}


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
	var first: Vector2 = lay["mid"]
	var stand := Vector3(first.x, ground, first.y)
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


## The scene appears (out of view: crash_scenes.gd asked). `viewer`: the way to the camera on the ground.
func place(lay: Dictionary, seed_value: int, viewer := Vector2.ZERO) -> void:
	_lay = lay
	kind = lay["kind"]
	beat = Beat.WAIT
	_t = 0.0
	_watched = 0.0
	_way = lay["way"]
	_paint = HOODIES[posmod(seed_value, HOODIES.size())]
	_viewer_yaw = _face(viewer) if viewer != Vector2.ZERO else 0.0
	_clamp_side = 1.0 if viewer.dot(lay["out"]) > 0.0 else -1.0
	for i in lay["spots"].size():
		var p: Vector3 = lay["spots"][i]
		p.y = map.ground_height(p.x, p.z)
		lay["spots"][i] = p
	var stand: Vector2 = lay["mid"]
	_ground = map.ground_height(stand.x, stand.y)
	if kind == "parcels":
		soft.boxes.pile(SIZES, PAINTS, lay["along"], seed_value)
	animate(0.0, Vector3.INF, 0.0, false)


func clear() -> void:
	if not _lay.is_empty() and soft != null:
		soft.boxes.clear()
	if props != null and is_instance_valid(props):
		props.clear()
	_lay = {}


## Every frame while the scene stands: `player`'s place and speed (m/s), and whether its first figure is on the
## player's screen and in sight (the turn waits to be seen).
func animate(dt: float, player: Vector3, speed: float, watched: bool) -> void:
	if _lay.is_empty():
		return
	_t += dt
	match kind:
		"scooter_stop":
			_play_stop()
		"clamp":
			_play_clamp()
		_:
			_play_parcels(dt)
	if beat == Beat.WAIT and watched:
		_watched += dt
		var away := Vector2(player.x, player.z).distance_to(Vector2(_where[0].x, _where[0].z))
		if away < clampf(speed * LEAD_SECONDS, LEAD.x, LEAD.y) or _watched > PATIENCE:
			beat = Beat.ACT
			_from_yaw = _yaw
			_t = 0.0
			if kind == "scooter_stop":
				_sound("whistle")


func _play_parcels(dt: float) -> void:
	var along: Vector2 = _lay["along"]
	var out: Vector2 = _lay["out"]
	var kerb: Vector2 = _lay["kerb"]
	var hop := 0.0
	match beat:
		Beat.WAIT:
			var leg := SHUFFLE * 2.0 / SHUFFLE_SPEED
			var u := fposmod(_t / leg, 2.0)
			_yaw = _face(along if u < 1.0 else -along)
			_set_at(kerb + along * (COURIER_AT.x + SHUFFLE * (2.0 * u - 1.0 if u < 1.0 else 3.0 - 2.0 * u)) + out * COURIER_AT.y)
			_carry(SWAY * sin(_t * 2.6))
		Beat.ACT:
			var u := minf(_t / TURN, 1.0)
			_yaw = lerp_angle(_from_yaw, _face(-out), smoothstep(0.0, 1.0, u))
			_carry(lerpf(0.0, TOPPLE, u * u))
			if u >= 1.0:
				_done()
				spilt += 1
				var yaws := PackedFloat32Array()
				for i in SPOTS.size():
					yaws.append(_face(along) + 1.1 * sin(i * 2.7 + 0.6))
				soft.boxes.spill(_lay["spots"], yaws)
		Beat.AFTER:
			var here := Vector2(_at.x, _at.z)
			var from_kerb := (here - kerb).dot(out)
			if from_kerb < BACK:
				here += out * minf(BACK - from_kerb, dt * 2.2)
			if _t < HOPS * HOP_TIME:
				hop = HOP * absf(sin(PI * _t / HOP_TIME))
			_set_at(here)
	_figure(0, _at, _yaw, hop)


func _play_stop() -> void:
	var ride := RIDE_FROM
	var first := LIZAK_AT
	var writer := WRITER_FROM
	var first_yaw := _face(-_way)
	var up := LIZAK_WAVE * sin(_t * 7.0)
	match beat:
		Beat.WAIT:
			ride.x += 0.25 * sin(_t * 1.7)  # he can't stand still, and the lizak rests
			up = 2.6
		Beat.ACT:
			var u := minf(_t / RIDE_TIME, 1.0)
			ride = RIDE_FROM.lerp(RIDE_TO, 1.0 - (1.0 - u) * (1.0 - u))
			if u >= 1.0:
				_done()
		Beat.AFTER:
			ride = RIDE_TO
			up = 2.6
			writer = WRITER_FROM.move_toward(WRITER_AT, _t * WALK * 1.6)
			var reach := LIZAK_AT.distance_to(ROUND[0])
			if _t * WALK < reach:
				first = LIZAK_AT.move_toward(ROUND[0], _t * WALK)
			else:
				# Round and back, with a look at the scooter at either end.
				var walk := ROUND[0].distance_to(ROUND[1]) / WALK
				var u := fposmod((_t - reach / WALK) / (walk + 1.5), 2.0)
				var there := minf(fposmod(u, 1.0) * (walk + 1.5) / walk, 1.0)
				first = ROUND[0].lerp(ROUND[1], there if u < 1.0 else 1.0 - there)
				first_yaw = _face(_out()) if there >= 1.0 else _face(-_way if u < 1.0 else _way)
	_figure(0, _spot(first), first_yaw)
	_figure(1, _spot(writer), _face(-_way))
	_where[RIDER] = _spot(RIDER_AT if beat == Beat.AFTER else ride)
	props.put(0, StageProps.STOPPED if beat == Beat.AFTER else StageProps.RIDING, _spot(ride), _face(_way), _paint)
	var facing := Vector2(-sin(first_yaw), -cos(first_yaw))
	var side := Vector2(-facing.y, facing.x)
	var hand := _where[0] + Vector3(facing.x, 0.0, facing.y) * LIZAK_HAND.z + Vector3(side.x, 0.0, side.y) * LIZAK_HAND.x
	hand.y += LIZAK_HAND.y - (0.45 if absf(up) > 1.0 else 0.0)
	props.tilt(1, StageProps.LIZAK, hand, Basis(Vector3.UP, _viewer_yaw) * Basis(Vector3.BACK, up))
	props.send()


func _play_clamp() -> void:
	var wheel := _spot(Vector2(CAR_AT.x + CAR_AXLE, CAR_AT.y + CAR_SIDE * _clamp_side)) + Vector3.UP * CAR_HUB
	# The clamp's plate faces its -x: away from the car.
	var on := _face(_way if _clamp_side < 0.0 else -_way)
	var held := _spot(GUARD_AT - Vector2(CLAMP_HANDS.x, 0.0)) + Vector3.UP * (CLAMP_HANDS.y + 0.05 * sin(_t * 2.2))
	var owner_at := OWNER_FROM
	var owner_yaw := _face(-_way)
	var guard_yaw := _face(-_way)
	var hop := 0.0
	var pose := Pedestrians.POSE_STILL
	match beat:
		Beat.WAIT:
			guard_yaw += 0.35 * sin(_t * 1.1)  # looking round for the owner
			props.put(0, StageProps.CLAMP, held, on)
		Beat.ACT:
			var u := minf(_t / CLAMP_TIME, 1.0)
			var at := held.lerp(wheel, smoothstep(0.0, 1.0, u)) + Vector3.UP * 0.5 * sin(PI * u)
			props.put(0, StageProps.CLAMP, at, on)
			owner_yaw = _face(_way)
			if u >= 1.0:
				_done()
				_sound("clank")
		Beat.AFTER:
			props.put(0, StageProps.CLAMP, wheel, on)
			var run := _t * OWNER_RUN
			owner_at = OWNER_WAY[-1]
			owner_yaw = _face(-_way)
			var from := OWNER_FROM
			for to: Vector2 in OWNER_WAY:
				var leg := from.distance_to(to)
				if run < leg:
					owner_at = from.lerp(to, run / leg)
					owner_yaw = _face(_way * (to - from).x + _out() * (to - from).y)
					pose = -1
					break
				run -= leg
				from = to
			if pose >= 0:
				# In front of the guard: hops with his arms up, a breath, again.
				var u := fposmod(run / OWNER_RUN, PLEAD * PLEAD_HOPS + PLEAD_REST)
				guard_yaw = _face(_way * 0.8 + _out() * 0.6)
				owner_yaw = _face(-_way * 0.8 - _out() * 0.6)
				if u < PLEAD * PLEAD_HOPS:
					hop = 0.35 * absf(sin(PI * u / PLEAD))
					pose = Pedestrians.POSE_LEAP
	_figure(0, _spot(GUARD_AT), guard_yaw)
	_figure(1, _spot(owner_at), owner_yaw, hop, pose)
	props.send()


func _done() -> void:
	beat = Beat.AFTER
	_t = 0.0


## The first figure now: what the driver has to see, and where the scene is.
func lead() -> Vector3:
	return _where[0]


## Figure `i`, or the rider (the bubbles).
func figure(i: int) -> Vector3:
	return _where[i]


## Who speaks on turn `turn`: [figure, tag].
func speaker(turn: int) -> Array:
	var turns: Array = CAST[kind]["before" if beat == Beat.WAIT else "after"]
	return turns[turn % turns.size()]


## Figure `i` in his place, in a walker's pose (-1: walking, his legs swing).
func _figure(i: int, at: Vector3, yaw: float, hop := 0.0, pose := -1) -> void:
	_where[i] = at
	var who: Array = CAST[kind]["people"][i]
	var trousers := float(who[2])
	walkers.set_scene(i, at + Vector3.UP * hop, yaw, Color(who[1]), trousers if pose < 0 else Pedestrians.pose_alpha(trousers, pose))


func _sound(n: String) -> void:
	if cue.is_valid():
		cue.call(n, _where[0])


## A place of the stage: along the scene's way and from the kerb.
func _spot(p: Vector2) -> Vector3:
	var q: Vector2 = (_lay["kerb"] as Vector2) + _way * p.x + _out() * p.y
	return Vector3(q.x, _ground, q.y)


func _out() -> Vector2:
	return _lay["out"]


func _set_at(p: Vector2) -> void:
	_at = Vector3(p.x, _ground, p.y)


func _carry(lean: float) -> void:
	var fwd := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	soft.boxes.hold(Transform3D(Basis(Vector3.UP, _yaw), _at + fwd * REACH + Vector3.UP * HANDS), lean, fwd)


static func _face(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)
