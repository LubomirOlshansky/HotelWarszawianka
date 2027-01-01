extends RefCounted
## The pavement stage (docs/design/eventful-drives.md, pack 1 steps 2 to 4 and 6): small scenes that need no lane, so a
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
##
## Pies ("dog"): a courier looks at his phone, his bag of kebab on the pavement behind him. As the player comes
## up a big dog dashes in, takes the bag and runs rings with it, the courier after him.
##
## Druga kasa ("tills"): a queue at a stall of doughnuts. As the player comes up the second stall opens its
## umbrella and the queue splits; a lady in pink runs round everybody to be first, and then again.
##
## Roboty drogowe ("dig"): a small digger behind a sand heap, loose water barriers, and a crew on break.
## The bucket jerks up with a find and every supervisor has a different opinion. The digger is solid.
## Studzienki ("manhole"): two helmeted workers pop out in turn, wearing the lids like hats, then bicker across the gap.
## The scooter, the lizak, the clamp, the dog, the bag, the stalls and the digger are stage_props.gd's.
##
## The room: a strip STRIP m deep along the kerb and ALONG m to either side, off every mapped footway (their
## walkers pass behind it), with GAP m more of free pavement for them, no wall, post or fence, no tree or lamp, no parked car
## in it or at the kerb, and nobody standing there. The boxes' spots are fixed inside it, so all of it is
## known to be free before anything appears.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")
const StageProps := preload("res://scripts/stage_props.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Props := preload("res://scripts/props.gd")

const KINDS := ["parcels", "scooter_stop", "clamp", "dog", "tills", "dig", "manhole"]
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
	"dog": {"hours": Vector2(8.0, 23.0), "people": [["courier", "#f28c28", 0.1]], "lines": "dog_scene",
			"before": [[0, "waiting"]], "after": [[0, "chase"]]},
	"tills": {"hours": Vector2(9.0, 19.0), "people": [["lady", "#ff4fa3", 0.6], ["first", "#7d8a99", 0.1],
			["second", "#4f6b8a", 0.4], ["third", "#8a7f6c", 0.1], ["fourth", "#5c7a66", 0.4],
			["seller", "#f4efe2", 0.1], ["seller", "#f4efe2", 0.1]],
			"lines": "tills_scene", "before": [[3, "queue"], [4, "queue"]],
			"after": [[6, "seller"], [4, "cheated"], [0, "lady"], [3, "cheated"], [5, "seller"], [0, "lady"]]},
	"dig": {"hours": Vector2(7.0, 22.0), "people": [["operator", "#ff7a1a", 0.1], ["boss", "#f4f1ea", 0.4],
			["adviser", "#ff7a1a", 0.1], ["adviser", "#e8f23a", 0.1]],
			"lines": "dig_scene", "before": [[2, "break"], [1, "break"], [3, "break"]],
			"after": [[1, "boss"], [2, "adviser"], [0, "operator"], [3, "adviser"], [2, "adviser"]]},
	"manhole": {"hours": Vector2(7.0, 24.0), "people": [["worker", "#ff7a1a", 0.1], ["worker", "#e8f23a", 0.4]],
			"lines": "manhole_scene", "before": [], "after": [[0, "worker"], [1, "worker"]]},
}
## Who talks at a stop when it is the rider, who is a prop and no figure.
const RIDER := 2

## The stage's half length along the street, its depth from the kerb, the walkers' gap behind it (m), and the
## room it keeps from either end of its road.
const ALONG := 3.2
const STRIP := 1.9
const DIG_ROOM := Vector2(3.6, 2.15)
const MANHOLE_ROOM := Vector2(2.2, 1.65)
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
## Behind the car a scene beside the kerb leaves the picture before the car is level with it, so it turns sooner.
const LENS_LEAD_SECONDS := 4.0
const LENS_LEAD := Vector2(22.0, 58.0)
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

## The dog, along the way and from the kerb (m): the courier, his bag, the dog before; then rings of RING m
## round RING_AT at RING_PACE rad/s from RING_FROM, the courier RING_LAG rad behind, now nearer, now farther.
## The courier's and the bag's places are the rings' own, so nobody jumps when the chase starts.
const RING := Vector2(2.3, 0.5)
const RING_AT := Vector2(0.0, 0.98)
const RING_PACE := 1.7
const RING_FROM := 1.2
const RING_LAG := 2.2
const DOG_FROM := Vector2(-2.0, 0.8)
const DOG_DASH := 0.5
const DOG_COAT := Color("#c98a3c")
## The bag in the dog's mouth: ahead of his middle and over the ground (m).
const DOG_MOUTH := Vector2(0.82, 0.62)
## They run CHASE s, then both stand for a breath: the courier begs, the dog looks at him.
const CHASE := 7.0
const CHASE_REST := 1.6

## The stalls' middles from the stage's (m) and from the kerb, the sellers behind them, the queue's line and
## the lane the lady runs in, the queue's first place at a stall and the step between two people.
const STALL := Vector2(2.4, 0.6)
const SELLER := 1.4
const QUEUE := 0.62
const QUEUE_LANE := 1.32
const QUEUE_FIRST := 1.55
const QUEUE_STEP := 0.6
const QUEUE_WALK := 1.6
const LADY_RUN := 3.6
const OPEN_TIME := 0.45
const STALL_PAINTS: Array[Color] = [Color("#ffc93c"), Color("#ff4b3e")]
## Each figure's place [stall (-1 the first, 1 the second), number in its line]: before, with the lady first at
## the second stall, and with her back at the first one for seconds. The two states take turns, LADY_TURNS s each.
const LINE_BEFORE := [[-1, 1], [-1, 0], [-1, 2], [-1, 3], [-1, 4]]
const LINE_FIRST := [[1, 0], [-1, 0], [-1, 1], [1, 2], [1, 1]]
const LINE_BACK := [[-1, 2], [-1, 0], [-1, 1], [1, 1], [1, 0]]
const LADY_TURNS := Vector2(5.0, 4.0)
## The people she passed hop for so long after she arrives (s).
const PROTEST := 1.6

## The dig, along the way and from the kerb (m): the digger's middle, the man in it and how high he stands
## (his legs are in the machine), the three along the far edge, the hole's middle and the loose barriers.
const DIGGER_AT := Vector2(-2.15, 1.12)
const DRIVER_AT := Vector2(-2.1, 1.12)
const DRIVER_UP := 0.42
const WATCHERS: Array[Vector2] = [Vector2(-0.5, 1.68), Vector2(0.24, 1.68), Vector2(1.04, 1.68)]
const HOLE_AT := Vector2(0.15, 1.05)
const BARRIERS: Array[Vector2] = [Vector2(-1.65, 0.32), Vector2(-0.43, 0.28), Vector2(0.79, 0.32)]
const BARRIER_SIZE := Vector3(0.48, 0.9, 1.2)
const BARRIER_YAWS: Array[float] = [-0.11, 0.0, 0.11]
const LEANING_BOARD_AT := Vector2(-2.71, 0.32)
const LEANING_BOARD_FOOT := Vector3(0.29, 0.13, 0.45)
const MANHOLES: Array[Vector2] = [Vector2(-1.25, 1.06), Vector2(1.25, 1.06)]
const CONES: Array[Vector2] = [Vector2(-1.89, 0.26), Vector2(-0.64, 0.28), Vector2(0.64, 0.28), Vector2(1.89, 0.26)]
const CONE := Vector3(0.42, 0.65, 0.42)
const MANHOLE_POP := 0.63
const MANHOLE_TOGETHER := MANHOLE_POP * 3.0 + 0.86
const MANHOLE_RISE := 1.12
const MANHOLE_DOWN := -1.59
## A pale concrete ring round each opening, this wide and high. From the low camera behind the car a flat hole is
## a thin line, and the crew looked sunk into the slabs.
const MANHOLE_RADIUS := 0.588
const MANHOLE_RING := 0.2
## The lid's way up from the ring to the top of the risen helmet.
const MANHOLE_HAT := 1.15
const WORKS_TICK := 1.0 / 30.0
const HARD_HATS := [Color("#ffce23"), Color("#ff6b20"), Color("#fff1d5")]
const VESTS := [Color("#ff861c"), Color("#def13c")]
const WORK_HOODIES := [Color("#2174a5"), Color("#8b5893"), Color("#2f6853")]
enum Find { EARTH, BATHTUB, BOOT, KEBAB, TRAM_RAIL }
const FINDS := [Find.EARTH, Find.BATHTUB, Find.BOOT, Find.KEBAB, Find.TRAM_RAIL]
## The solid part of the digger (its size, its middle over the ground).
const DIGGER_BOX := Vector3(1.1, 1.5, 1.8)
## The boom's hinge from the digger's middle: ahead and over the ground (m).
const HINGE := Vector2(0.62, 0.9)
## The bucket's round: [share of the round, where it is by then along the way and over the ground, 1.0 with earth
## in it]. It rests at the first place. A round takes ROUND_TIME s, the start START_TIME s.
const BUCKET := [[0.0, Vector2(-0.35, 0.3), 0.0], [0.14, Vector2(-0.1, 0.22), 0.0], [0.26, Vector2(-0.3, 0.5), 1.0],
		[0.46, Vector2(0.55, 1.75), 1.0], [0.62, Vector2(1.45, 1.35), 1.0], [0.72, Vector2(1.5, 1.2), 0.0],
		[0.9, Vector2(0.3, 1.5), 0.0], [1.0, Vector2(-0.35, 0.3), 0.0]]
const ROUND_TIME := 4.4
const START_TIME := 0.8
const FIRST_LIFT := Vector2(0.38, 1.6)
const FIRST_TIP := Vector2(1.28, 0.95)
## The three take turns to direct: a leap with the arms up every DIRECT s.
const DIRECT := 0.62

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
var _cars: Node3D
## (at, from): a driver at `from` sees the ground point `at`, past the roofs and the trees (follow_camera.gd
## `shows`); empty: yes.
var sees := Callable()

## (name, at): a sound of the scene (sfx.gd `play_at`); empty: silent.
var cue := Callable()
## What the scenes hold and stand by.
var props: StageProps

## The driver looks through a street-level lens (crash_scenes.gd says).
var street_view := false
var night := false

var kind := ""
var beat := Beat.WAIT
var spilt := 0
var _lay := {}
var _t := 0.0
var _watched := 0.0
var _at := Vector3.ZERO
## Where each figure stands, and the rider.
var _where: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
## The queue at the stalls: where its people are, along the way and from the kerb.
var _line: Array[Vector2] = []
## The kind's own way along the kerb, so that its right is the wall's side on either kerb.
var _way := Vector2.RIGHT
var _paint := Color.WHITE
## The clamp goes on the wheel the camera sees: the kerb's side (-1) or the wall's (1).
var _clamp_side := -1.0
## The lizak's disc is turned to the camera: edge on it is a line.
var _viewer_yaw := 0.0
## The manhole crew as last drawn: the rise out of the hole (m) and the yaw.
var _crew_was: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
## The digger's body for the player's car, its box off while there is no dig; the cones' mesh.
var _solid: StaticBody3D
var _solid_box: CollisionShape3D
var _cone: Mesh
var _barrier: Mesh
## The dig is long and stiff, so it lies along the street's slope (rise per metre of the way; 0 for the others).
var _slope := 0.0
var _slope_from := 0.0
## Whether the dig was drawn on the last tick.
var _draws := false
var _work_tick := 0.0
var _works_rng := RandomNumberGenerator.new()
var _loot_bag: Array[int] = []
var _loot := Find.EARTH
var _shown_loot := false
var crew := 0
var _shirts: Array[Color] = []
var _helmets: Array[Color] = []
var _machine := Color("#f7b718")
var _hole_levels: Array[float] = []
## The pavement's height under the courier: he moves a step or two, and the lookup is too dear for every frame.
var _ground := 0.0
var _yaw := 0.0
var _from_yaw := 0.0


## Reused by both sizes of pavement stage. Only the dimensions and transform change.
var _room_box := BoxShape3D.new()
var _room_query := PhysicsShapeQueryParameters3D.new()


static func open(of: String, hour: float) -> bool:
	var hours: Vector2 = CAST[of]["hours"]
	return hour >= hours.x and hour < hours.y


static func room_for(of: String) -> Vector2:
	return MANHOLE_ROOM if of == "manhole" else DIG_ROOM if of == "dig" else Vector2(ALONG, STRIP)


static func is_works(of: String) -> bool:
	return of == "dig" or of == "manhole"


## A private stream keeps paint, crew and unseen finds away from the scheduler's random draws.
func seed_works(seed_value: int) -> void:
	if seed_value < 0:
		_works_rng.randomize()
	else:
		_works_rng.seed = seed_value + 149
	_loot_bag.clear()


## Pick from the bag without spending the find. A site the player misses leaves its find in the bag.
func _next_find() -> int:
	if _loot_bag.is_empty():
		_loot_bag.assign(FINDS)
	return _loot_bag[_works_rng.randi_range(0, _loot_bag.size() - 1)]


func _reveal_find() -> void:
	if not _shown_loot:
		_loot_bag.erase(_loot)
		_shown_loot = true


## The systems the stage reads: the footways and the figures, the parked cars, fences and boxes, the people
## who stand in the street, the cars that hit the boxes, the lamps, what the driver sees. Any may be null (switched off).
func join(people: Node3D, soft_things: Node, crowds: Node, cars: Node3D, street_lamps: Node3D,
		driver_sees: Callable) -> void:
	walkers = people
	soft = soft_things
	lamps = street_lamps
	_cars = cars
	sees = driver_sees
	standing_near = crowds.standing_near if crowds != null else Callable()
	if soft != null and soft.boxes != null and cars != null:
		soft.boxes.traffic_at = cars.overlaps_car_box
	if usable() and props == null:
		props = StageProps.new()  # here, in the load: its mesh is too much for a driving frame
		map.add_child(props)
		_cone = LooseBoxes.unit(Props.cone(), Vector3(0.6, 0.75, 0.6))
		_barrier = StageProps.water_barrier(BARRIER_SIZE)
		_solid = StaticBody3D.new()
		_solid.name = "Digger"
		_solid.set_meta(&"solid", &"prop")
		_solid_box = CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = DIGGER_BOX
		_solid_box.shape = box
		_solid_box.disabled = true
		_solid.add_child(_solid_box)
		props.add_child(_solid)


func usable() -> bool:
	return soft != null and soft.boxes != null and walkers != null and map != null


## The stage beside edge `e` at `s`: the right kerb first, the left one too on a one-way street. {} without room.
func find(e: int, s: float, of := "parcels", room := Vector2.ZERO, left_first := false,
		lens := false, accept := Callable()) -> Dictionary:
	if not usable():
		return {}
	var sides := [left_first, not left_first] if graph.e_reverse[e] < 0 else [false]
	for left: bool in sides:
		var lay := layout(graph, e, s, left, of) if room == Vector2.ZERO else strip(graph, e, s, left, room)
		if not lay.is_empty() and (not accept.is_valid() or accept.call(lay)) and is_free(lay, lens):
			for row: Array in lay["cars"]:
				row[1].y = map.ground_height(row[1].x, row[1].z)
			return lay
	return {}


## {mid, along, out (unit: the street's way, from the kerb to the wall), way (along or against it, the wall on
## its right), people, cars, spots (where loose things come to rest), stands (where they stand from the start)}.
## The places have y 0 until `find` and `place`. Static: the check reads it.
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
	var stands: Array[Vector3] = []
	var room := room_for(of)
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
		"dog":
			stand.call(_ring(RING_FROM - RING_LAG), way)
		"tills":
			for row: Array in LINE_BEFORE:
				stand.call(_line_spot(row), -way)
			stand.call(Vector2(-STALL.x, SELLER), way)
			stand.call(Vector2(STALL.x, SELLER), -way)
		"dig":
			stand.call(DRIVER_AT, way)
			for p: Vector2 in WATCHERS:
				stand.call(p, -out)
		"manhole":
			for p: Vector2 in MANHOLES:
				stand.call(p, -out)
		_:
			stand.call(COURIER_AT, along)
			for p: Vector2 in SPOTS:
				var q := origin + along * p.x + out * p.y
				spots.append(Vector3(q.x, 0.0, q.y))
	if is_works(of):
		for p: Vector2 in (BARRIERS if of == "dig" else CONES):
			var q := origin + way * p.x + out * p.y
			stands.append(Vector3(q.x, 0.0, q.y))
		if of == "dig":
			var foot := origin + way * LEANING_BOARD_AT.x + out * LEANING_BOARD_AT.y
			stands.append(Vector3(foot.x, 0.0, foot.y))
	var first: Vector3 = people[0][0]
	return {"e": e, "s": s, "kerb": origin, "along": along, "out": out, "way": way, "mid": Vector2(first.x, first.z),
			"cars": cars, "spots": spots, "stands": stands, "people": people, "kind": of, "room": room}


## The roadward edge of a rectangular strip must keep to the pavement along its full length.
static func strip(g: LaneGraph, e: int, s: float, left: bool, room: Vector2) -> Dictionary:
	var half_length := room.x * 0.5
	var along := g.direction(e, s)
	var out := Vector2(along.y, -along.x) if left else Vector2(-along.y, along.x)
	var half_lane := g.e_lw[e] * 0.5
	var offset := g.lane_offset(e, 0) - half_lane if left else g.lane_offset(e, g.e_lanes[e] - 1) + half_lane
	var road_edge := g.point_at(e, s, offset)
	const CURVE_MARGIN := 0.2
	var margin := 0.0
	for a in range(floori(-half_length), ceili(half_length) + 1):
		var n := clampf(float(a), -half_length, half_length)
		var bend := g.point_at(e, s + n, offset) - (road_edge + along * n)
		if bend.length_squared() > CURVE_MARGIN * CURVE_MARGIN:
			return {}
		margin = maxf(margin, bend.dot(out))
	var kerb := road_edge + out * margin
	var mid := kerb + out * room.y * 0.5
	return {"e": e, "s": s, "kerb": kerb, "along": along, "out": out, "mid": mid,
			"skit_room": room, "height": LOW + HIGH, "people": [], "cars": []}


## All of the stage is free now, and a gap for the walkers behind it. The cheap tests come first: most
## places fall at a tree, and a street is searched in one tick.
func is_free(lay: Dictionary, lens := false) -> bool:
	var kerb: Vector2 = lay["kerb"]
	var along: Vector2 = lay["along"]
	var out: Vector2 = lay["out"]
	var room: Vector2 = lay.get("skit_room", Vector2.ZERO)
	if room == Vector2.ZERO:
		room = Vector2(lay["room"].x * 2.0, lay["room"].y)  # the kinds keep half the length
	var half_length := room.x * 0.5
	var depth := room.y
	var middle := kerb + out * depth * 0.5
	if lay.has("skit_room") and not _strip_resident(kerb, along, out, half_length, depth):
		return false
	for a: float in [-half_length, 0.0, half_length]:
		for d: float in [0.1, depth * 0.5, depth]:
			var q := kerb + along * a + out * d
			if map.crown_over(q.x, q.y):
				return false
	if lamps != null and lamps.lamp_over(middle, along, Vector2(half_length, depth * 0.5) + Vector2.ONE * LAMP_ARM):
		return false
	if not walkers.on_footway(kerb + out * depth, FOOTWAY_NEAR):
		return false
	if lay.has("skit_room"):
		# Cover the rectangle with small probes rather than a depth-radius circle that
		# reaches past both short ends of a wide strip.
		var columns := ceili(room.x / 1.0)
		var rows := ceili(depth / 1.0)
		for i in columns:
			for j in rows:
				var foot := kerb + along * ((i + 0.5) * room.x / columns - half_length) + out * ((j + 0.5) * depth / rows)
				if walkers.on_footway(foot, 0.71):
					return false
	else:
		for a: float in [-half_length, 0.0, half_length]:
			if walkers.on_footway(middle + along * a, depth * 0.5):
				return false
	var ground: float = map.ground_height(middle.x, middle.y)
	# A crown between it and the camera would hide it even from beside it.
	var first: Vector2 = lay["mid"]
	var stand := Vector3(first.x, ground, first.y)
	if not (lens and lay.has("skit_room")) and sees.is_valid() and not bool(sees.call(stand, stand)):
		return false
	var deep := depth + GAP
	var c := kerb + out * (deep - ROADSIDE) * 0.5
	var pose := Transform3D(Basis(Vector3.UP, atan2(-along.x, -along.y)), Vector3(c.x, ground + LOW + HIGH * 0.5, c.y))
	if soft.overlaps_car_box(pose, Vector3(deep + ROADSIDE, HIGH, half_length * 2.0)):
		return false
	# Walls and posts: from just behind the kerb line to the far side of the walkers' gap.
	c = kerb + out * (deep + 0.1) * 0.5
	pose.origin = Vector3(c.x, ground + LOW + HIGH * 0.5, c.y)
	var size := Vector3(deep - 0.1, HIGH, half_length * 2.0)
	if lay.has("skit_room"):
		if _cars != null:
			var traffic_pose := Transform3D(pose.basis, Vector3(middle.x, ground + LOW + HIGH * 0.5, middle.y))
			if _cars.overlaps_car_box(traffic_pose, Vector3(depth, HIGH, room.x)):
				return false
		size.y = float(lay["height"]) - LOW
		pose.origin.y = ground + LOW + size.y * 0.5
	if soft.overlaps_soft_line(pose, size):
		return false
	if standing_near.is_valid() and standing_near.call(Vector3(c.x, ground, c.y), half_length + 0.6):
		return false
	_room_box.size = size
	_room_query.shape = _room_box
	_room_query.transform = pose
	return map.get_world_3d().direct_space_state.intersect_shape(_room_query, 1).is_empty()


## A hidden root is still being added by the streamer. The whole-city path has no sector holder.
func _strip_resident(kerb: Vector2, along: Vector2, out: Vector2, half_length: float, depth: float) -> bool:
	var sectors := map.get_node_or_null("Sectors")
	if sectors == null:
		return true
	for x: float in [-half_length, half_length]:
		for z: float in [0.0, depth + GAP]:
			var q := kerb + along * x + out * z
			var sector := sectors.get_node_or_null(MapBuilder.sector_name(MapBuilder.sector_of(q.x, q.y))) as Node3D
			if sector == null or not sector.visible:
				return false
	return true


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
	if kind == "tills":
		_line.clear()
		for row: Array in LINE_BEFORE:
			_line.append(_line_spot(row))
	_slope = 0.0
	if is_works(kind):
		_set_up_works()
	if kind == "parcels":
		soft.boxes.pile(SIZES, PAINTS, lay["along"], seed_value)
	animate(0.0, Vector3.INF, 0.0, false)


func clear() -> void:
	if not _lay.is_empty() and soft != null:
		soft.boxes.clear()
	if props != null and is_instance_valid(props):
		props.clear()
	if _solid_box != null and is_instance_valid(_solid_box):
		_solid_box.disabled = true
	_lay = {}


## Every frame while the scene stands: `player`'s place and speed (m/s), and whether its first figure is on the
## player's screen and in sight (the turn waits to be seen).
func animate(dt: float, player: Vector3, speed: float, watched: bool) -> void:
	if _lay.is_empty():
		return
	if beat != Beat.ACT or watched or not is_works(kind):
		_t += dt
	if is_works(kind):
		_work_tick += dt
		_draws = dt == 0.0 or _work_tick + 0.0001 >= WORKS_TICK
		if _draws:
			_work_tick = maxf(0.0, fmod(_work_tick + 0.0001, WORKS_TICK) - 0.0001)
			props.reset_work()
	match kind:
		"scooter_stop":
			_play_stop()
		"clamp":
			_play_clamp()
		"dog":
			_play_dog()
		"tills":
			_play_tills(dt)
		"dig":
			if _draws:
				_play_dig(watched)
		"manhole":
			if _draws:
				_play_manhole(watched)
		_:
			_play_parcels(dt)
	if beat == Beat.WAIT and watched:
		_watched += dt
		var away := Vector2(player.x, player.z).distance_to(Vector2(_where[0].x, _where[0].z))
		var lead_m := clampf(speed * LENS_LEAD_SECONDS, LENS_LEAD.x, LENS_LEAD.y) if street_view or is_works(kind) \
				else clampf(speed * LEAD_SECONDS, LEAD.x, LEAD.y)
		if away < lead_m or _watched > PATIENCE:
			beat = Beat.ACT
			_from_yaw = _yaw
			_t = 0.0
			match kind:
				"scooter_stop":
					_sound("whistle")
				"dog":
					_sound("bark_big")
				"tills":
					_sound("bike_bell")
				"dig":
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


## A place of the dog's rings, `a` rad round them.
static func _ring(a: float) -> Vector2:
	return RING_AT + RING * Vector2(cos(a), sin(a))


func _play_dog() -> void:
	var man := RING_FROM - RING_LAG
	var man_at := _ring(man)
	var man_yaw := _face(_way) + 0.25 * sin(_t * 0.9)  # at his phone, his back to the bag
	var pose := Pedestrians.POSE_STILL
	var hop := 0.0
	var dog_at := DOG_FROM
	var dog_way := _ring(RING_FROM) - DOG_FROM
	var bob := 0.0
	var carried := false
	match beat:
		Beat.WAIT:
			dog_at.x += 0.35 * maxf(0.0, sin(_t * 1.3))  # a step nearer, and back
		Beat.ACT:
			var u := minf(_t / DOG_DASH, 1.0)
			# His nose stops at the bag.
			dog_at = DOG_FROM.lerp(_ring(RING_FROM) - dog_way.normalized() * DOG_MOUTH.x, u)
			bob = 0.15 * absf(sin(PI * 2.0 * u))
			if u >= 1.0:
				_done()
		Beat.AFTER:
			carried = true
			var turn := fposmod(_t, CHASE + CHASE_REST)
			var ran := floorf(_t / (CHASE + CHASE_REST)) * CHASE + minf(turn, CHASE)
			var a := RING_FROM + RING_PACE * ran
			man = a - RING_LAG - 0.25 * sin(ran * 1.1)
			dog_at = _ring(a)
			man_at = _ring(man)
			if ran < 0.4:  # from the bag's side onto the ring
				dog_at = (_ring(RING_FROM) - (_ring(RING_FROM) - DOG_FROM).normalized() * DOG_MOUTH.x).lerp(dog_at, ran / 0.4)
			if turn < CHASE:
				dog_way = RING * Vector2(-sin(a), cos(a))
				man_yaw = _face_way(RING * Vector2(-sin(man), cos(man)))
				bob = 0.12 * absf(sin(ran * 9.0))
				pose = -1
			else:
				dog_way = man_at - dog_at
				man_yaw = _face_way(dog_at - man_at)
				hop = 0.3 * absf(sin(PI * (turn - CHASE) / PLEAD))
				pose = Pedestrians.POSE_LEAP
	var dog := _spot(dog_at)
	var yaw := _face_way(dog_way)
	props.put(0, StageProps.DOG, dog + Vector3.UP * bob, yaw, DOG_COAT)
	var bag := _spot(_ring(RING_FROM))
	if carried:
		bag = dog + Vector3(-sin(yaw), 0.0, -cos(yaw)) * DOG_MOUTH.x + Vector3.UP * (DOG_MOUTH.y + bob)
	props.put(1, StageProps.BAG, bag, yaw)
	_figure(0, _spot(man_at), man_yaw, hop, pose)
	props.send()


## The place of `row` [stall, number in its line], along the way and from the kerb.
static func _line_spot(row: Array) -> Vector2:
	return Vector2(float(row[0]) * (QUEUE_FIRST - QUEUE_STEP * float(row[1])), QUEUE)


func _play_tills(dt: float) -> void:
	var turn := fposmod(_t, LADY_TURNS.x + LADY_TURNS.y)
	var goal: Array = LINE_BEFORE if beat != Beat.AFTER else LINE_FIRST if turn < LADY_TURNS.x else LINE_BACK
	var opening := 1.0 if beat == Beat.AFTER else minf(_t / OPEN_TIME, 1.0) if beat == Beat.ACT else 0.0
	for i in _line.size():
		var to := _line_spot(goal[i])
		var at := _line[i]
		var left := absf(to.x - at.x)
		var pose := Pedestrians.POSE_STILL
		var hop := 0.0
		var face := Vector2(float(goal[i][0]), 0.0)
		if at.distance_to(to) > 0.02:
			# The lady goes round everybody: out to her lane, along it, in at the end.
			var aim := Vector2(at.x, QUEUE_LANE) if i == 0 and left > 0.7 and at.y < QUEUE_LANE - 0.3 \
					else Vector2(to.x, QUEUE_LANE) if i == 0 and left > 0.3 else to
			face = aim - at
			_line[i] = at.move_toward(aim, dt * (LADY_RUN if i == 0 else QUEUE_WALK))
			pose = -1
		elif beat == Beat.AFTER and i >= 3 and turn > 1.0 and turn < 1.0 + PROTEST:
			hop = 0.3 * absf(sin(PI * turn / PLEAD + i))
			pose = Pedestrians.POSE_LEAP
		_figure(i, _spot(_line[i]), _face_way(face), hop, pose)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		# The one whose stall is free next calls: the second as it opens, the first when she is back.
		var calls := (k == 1 and (beat == Beat.ACT or (beat == Beat.AFTER and turn < 1.5))) \
				or (k == 0 and beat == Beat.AFTER and turn > LADY_TURNS.x and turn < LADY_TURNS.x + 1.5)
		var hop := 0.25 * absf(sin(PI * _t / PLEAD)) if calls else 0.0
		_figure(5 + k, _spot(Vector2(side * STALL.x, SELLER)), _face_way(Vector2(-side, -0.6)), hop,
				Pedestrians.POSE_LEAP if calls else Pedestrians.POSE_STILL)
		var open := k == 0 or opening > 0.0
		var grown := 1.0 if k == 0 or beat == Beat.AFTER else 0.55 + 0.45 * opening + 0.2 * sin(PI * opening)
		props.tilt(k, StageProps.STALL_OPEN if open else StageProps.STALL_SHUT, _spot(Vector2(side * STALL.x, STALL.y)),
				Basis(Vector3.UP, _face(-_out())).scaled_local(Vector3(grown, 1.0, grown)), STALL_PAINTS[k])
	props.send()
	if beat == Beat.ACT and opening >= 1.0:
		_done()


## Dress the crew and set the loose traffic furniture out in the checked strip.
func _set_up_works() -> void:
	var dig := kind == "dig"
	crew = _works_rng.randi_range(2, 4) if dig else 2
	(_lay["people"] as Array).resize(crew)
	_shirts.clear()
	_helmets.clear()
	var first := _works_rng.randi_range(0, VESTS.size() - 1)
	for i in crew:
		var paint: Color = VESTS[(first + i) % VESTS.size()]
		_shirts.append(WORK_HOODIES[_works_rng.randi_range(0, WORK_HOODIES.size() - 1)] if i == 0 and dig else paint)
		_helmets.append(HARD_HATS[_works_rng.randi_range(0, HARD_HATS.size() - 1)])
	_machine = Color("#da3e2d") if _works_rng.randf() < 0.34 else Color("#f7b718")
	_loot = _next_find()
	_shown_loot = false
	_work_tick = 0.0
	var sizes: Array[Vector3] = []
	for p in _lay["stands"]:
		sizes.append(BARRIER_SIZE if dig else CONE)
	var paints: Array[Color] = [Color.WHITE]
	if dig:
		sizes[BARRIERS.size()] = LEANING_BOARD_FOOT
		paints.assign([StageProps.SIGNAL_RED, StageProps.SIGNAL_WHITE, StageProps.SIGNAL_RED, Color("#353239")])
	soft.boxes.pile(sizes, paints, _lay["along"], _works_rng.randi(), _barrier if dig else _cone)
	for i in sizes.size():
		var foot: Vector3 = _lay["stands"][i]
		foot.y = map.ground_height(foot.x, foot.z)
		var yaw := BARRIER_YAWS[i] if dig and i < BARRIERS.size() else 0.15 * sin(i * 2.1)
		soft.boxes.stand(i, foot, _face(_way) + yaw)
	if not dig:
		_hole_levels.clear()
		for p: Vector2 in MANHOLES:
			var at := _spot(p)
			_hole_levels.append(map.ground_height(at.x, at.z))
		return
	var ends: Array[float] = []
	for x: float in [-DIG_ROOM.x, DIG_ROOM.x]:
		var q: Vector2 = (_lay["kerb"] as Vector2) + _way * x + _out() * HOLE_AT.y
		ends.append(map.ground_height(q.x, q.y))
	_slope = (ends[1] - ends[0]) / (DIG_ROOM.x * 2.0)
	_slope_from = DRIVER_AT.x
	_solid.global_transform = Transform3D(Basis(Vector3.UP, _face(_way)), _spot(DIGGER_AT) + Vector3.UP * DIGGER_BOX.y * 0.5)
	_solid_box.disabled = false


## The first lift is the gag. The find then sits on the slabs as the crew get back to their round.
func _play_dig(watched: bool) -> void:
	var bucket := bucket_at(fposmod(_t / ROUND_TIME, 1.0) if beat == Beat.AFTER else 0.0)
	var shake := 0.0
	if beat == Beat.ACT:
		var u := minf(_t / START_TIME, 1.0)
		var tip := FIRST_LIFT.lerp(FIRST_TIP, smoothstep(1.02, 1.50, _t))
		var rest: Vector2 = bucket[0]
		bucket[0] = rest.lerp(tip, smoothstep(0.0, 1.0, u)).lerp(rest, smoothstep(1.50, 2.0, _t))
		bucket[1] = _loot == Find.EARTH and u > 0.28 and _t < 1.50
		shake = 0.03 * sin(_t * 50.0)
		if u >= 0.38 and watched:
			_reveal_find()
		if _t >= 2.0:
			_done()
			_sound("clank")
	var flat := Basis(Vector3.UP, _face(_way)) * Basis(Vector3.RIGHT, atan(_slope))
	props.tilt(0, StageProps.DIGGER, _spot(DIGGER_AT) + Vector3.UP * shake, flat, _machine)
	var links := arm(bucket[0])
	var hinge := Vector2(DIGGER_AT.x + HINGE.x, HINGE.y)
	var elbow := hinge + Vector2.from_angle(links.x) * StageProps.BOOM
	props.tilt(1, StageProps.BOOM_ARM, _over(hinge), flat * Basis(Vector3.RIGHT, links.x), _machine)
	props.tilt(2, StageProps.STICK_ARM, _over(elbow), flat * Basis(Vector3.RIGHT, links.y),
			StageProps.BUCKET_FULL if bucket[1] else StageProps.BUCKET_EMPTY)
	props.tilt(3, StageProps.HOLE, _spot(HOLE_AT), flat)
	_draw_leaning_board()
	_work_figure(0, _spot(DRIVER_AT) + Vector3.UP * (DRIVER_UP + shake), _face(_way), 0.0, false, 0)
	for i in crew - 1:
		var at := _spot(WATCHERS[i])
		if beat == Beat.WAIT:
			# A break: they talk to each other, their backs half to the hole.
			_work_figure(i + 1, at, _face_way(Vector2(1.0 - i, -0.5)) + 0.2 * sin(_t * 0.8 + i * 2.0), 0.0, false, i + 1)
			continue
		var u := _t / DIRECT
		# The whole crew reacts to the lift. Then they direct towards the digger, road and heap.
		var turn := posmod(floori(u), WATCHERS.size() + 1)
		var directs := turn < WATCHERS.size() and turn % (crew - 1) == i
		var mine := beat == Beat.ACT and _t >= 0.42 or beat == Beat.AFTER and directs
		var way := Vector2(((turn if beat == Beat.AFTER and directs else i) - 1) * 1.45, -0.75)
		_work_figure(i + 1, at, _face_way(way), 0.28 * absf(sin(PI * u)) if mine else 0.0, mine, i + 1)
	if _shown_loot and _loot != Find.EARTH:
		var at := _over(bucket[0]) + Vector3.UP * 0.26 if beat == Beat.ACT and _t < 1.5 \
				else _spot(Vector2(1.44, 1.46)) + Vector3.UP * 0.58
		_draw_find(4, at, _face(-_out()))
	props.send()


## The striped panel follows its loose rubber foot, including a tumble when the player clips it.
func _draw_leaning_board() -> void:
	if soft.boxes.boxes.size() <= BARRIERS.size():
		return
	var foot: LooseBoxes.Box = soft.boxes.boxes[BARRIERS.size()]
	var lean := foot.turn * Basis(Vector3.RIGHT, 0.49)
	var stripe := (lean * Basis(Vector3.UP, PI * 0.5)).scaled_local(Vector3(0.68, 0.86, 0.23))
	for k in 5:
		var at := foot.at + lean * Vector3(0.0, 0.14 + k * 0.17, 0.0)
		props.tilt(7 + k, StageProps.RAIL, at, stripe, StageProps.SIGNAL_WHITE if k % 2 else StageProps.SIGNAL_RED)


## Before the turn just a sliver of helmet. Four overlapping pops finish with both workers in the open.
func _play_manhole(watched: bool) -> void:
	if beat == Beat.ACT and _t >= MANHOLE_TOGETHER + 0.36:
		_done()
		_sound("clank")
	var yaw := _face(-_out())
	var loot_bob := 0.0
	for i in MANHOLES.size():
		var at := _spot(MANHOLES[i])
		at.y = _hole_levels[i]
		var up := 0.0
		var face := yaw
		var bob := 0.0
		if beat == Beat.WAIT and i == 0:
			var peep := fposmod(_t + 0.65, 2.6)
			up = 0.21 * (smoothstep(0.0, 0.2, peep) - smoothstep(0.39, 0.58, peep))
		elif beat == Beat.ACT:
			for round_no in 2:
				var t := _t - (round_no * 2 + i) * MANHOLE_POP
				up = maxf(up, smoothstep(0.0, 0.22, t) - smoothstep(0.51, 0.84, t))
			up = maxf(up, smoothstep(MANHOLE_TOGETHER, MANHOLE_TOGETHER + 0.36, _t))
			face += 0.85 * sin(_t * 8.0 + i)
		elif beat == Beat.AFTER:
			up = 1.0
			face = _face(_way if i == 0 else -_way) + 0.28 * sin(_t * 5.0)
			bob = 0.07 * absf(sin(_t * 6.5 + i * 1.6))
		var slot := i * 4
		_round_prop(slot, at, yaw, Vector3(1.2, 1.29, 1.2), Color("#cbc4b4"))
		_round_prop(slot + 1, at + Vector3.UP * (MANHOLE_RING - 0.03), yaw, Vector3(0.8, 0.3, 0.8), Color("#222129"))
		# The walkers draw a figure one frame after this, so what sits on its head follows the last frame's rise.
		var seen := _crew_was[i]
		_crew_was[i] = Vector2(MANHOLE_RISE * up + bob, face)
		var lid := at + Vector3.UP * (MANHOLE_RING + 0.05 + seen.x * MANHOLE_HAT / MANHOLE_RISE)
		var tilt := 0.1 * up  # worn like a hat: the arms-up pose throws the legs out through the ring
		if beat == Beat.AFTER:
			# Leans on the ring's kerb side, where the driver sees it.
			lid = at - Vector3(_out().x, 0.0, _out().y) * 0.7 + Vector3.UP * 0.38
			tilt = -1.15
		_round_prop(slot + 2, lid, yaw if beat == Beat.AFTER else seen.y, Vector3(0.84, 0.34, 0.84), Color("#848b95"), tilt)
		_where[i] = at
		loot_bob = seen.x - MANHOLE_RISE
		if up > 0.01:
			_figure(i, at + Vector3.UP * (MANHOLE_DOWN + MANHOLE_RISE * up + bob), face, 0.0, Pedestrians.POSE_STILL)
			_round_prop(slot + 3, at + Vector3.UP * (MANHOLE_DOWN + seen.x + 1.77), seen.y, Vector3(0.41, 0.59, 0.41), _helmets[i])
			_where[i] = at
		else:
			walkers.clear_scene(i)
	_manhole_barrier(yaw)
	if beat == Beat.AFTER:
		if watched:
			_reveal_find()
		if _shown_loot:
			var at := _where[1] + Vector3.UP * (MANHOLE_RING + 1.06) + Vector3.UP * loot_bob
			_draw_find(15, at, yaw)
	props.send()


## One stout striped board between the holes, in the same draw as the lids and the lamp lens.
func _manhole_barrier(yaw: float) -> void:
	var flat := Basis(Vector3.UP, yaw)
	for side: int in [-1, 1]:
		var post := flat * Basis(Vector3.RIGHT, PI * 0.5)
		props.tilt(8 + int(side > 0), StageProps.RAIL, _spot(Vector2(side * 0.35, 0.31)) + Vector3.UP * 0.36,
				post.scaled_local(Vector3(0.5, 0.68, 0.48)), Color("#555154"))
	for n in 4:
		var at := _spot(Vector2((n - 1.5) * 0.213, 0.31)) + Vector3.UP * 0.73
		props.tilt(10 + n, StageProps.RAIL, at, flat.scaled_local(Vector3(0.8, 1.03, 0.11)),
				StageProps.SIGNAL_WHITE if n % 2 else StageProps.SIGNAL_RED)
	var lit := night and fposmod(_t, 0.88) > 0.37
	_round_prop(14, _spot(Vector2(-0.35, 0.31)) + Vector3.UP * 0.94, yaw, Vector3(0.23, 0.65, 0.27),
			Color("#ffca48") if lit else Color("#95602a"))


func _round_prop(slot: int, at: Vector3, yaw: float, size: Vector3, paint: Color, tilt := 0.0) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
	props.tilt(slot, StageProps.ROUND_METAL, at, b.scaled_local(size), paint)


## Broad silhouettes: porcelain rim, upright boot, steel section, or three rings of an oversized wrap.
func _draw_find(slot: int, at: Vector3, yaw: float) -> void:
	match _loot:
		Find.EARTH:
			_round_prop(slot, at, yaw, Vector3(0.61, 0.83, 0.53), Color("#886340"))
		Find.BATHTUB:
			props.tilt(slot, StageProps.BATH, at, Basis(Vector3.UP, yaw + PI * 0.5) * Basis(Vector3.RIGHT, 0.24), Color("#fff8ef"))
		Find.BOOT:
			props.put(slot, StageProps.BOOT, at + Vector3.UP * 0.2, yaw + PI * 0.5, Color("#f9cc32"))
		Find.KEBAB:
			var way := Vector3(-sin(yaw), 0.0, -cos(yaw))
			_round_prop(slot, at, yaw, Vector3(0.54, 2.35, 0.54), Color("#e2d8c7"), 1.04)
			_round_prop(slot + 1, at - way * 0.28 + Vector3.UP * 0.16, yaw, Vector3(0.52, 0.45, 0.54), Color("#ab5933"), 1.04)
			_round_prop(slot + 2, at - way * 0.35 + Vector3.UP * 0.2, yaw, Vector3(0.46, 0.32, 0.46), Color("#87ad45"), 1.04)
		Find.TRAM_RAIL:
			props.tilt(slot, StageProps.RAIL, at, Basis(Vector3.UP, yaw + PI * 0.5) * Basis(Vector3.RIGHT, 0.28), Color("#ad6240"))


func _work_figure(i: int, at: Vector3, yaw: float, hop: float, arms: bool, helmet_slot: int) -> void:
	_figure(i, at, yaw, hop, Pedestrians.POSE_LEAP if arms else Pedestrians.POSE_STILL)
	var head := Vector3(-sin(yaw), 0.0, -cos(yaw)) * (0.32 if arms else 0.0)
	head.y = (1.68 if arms else 1.77) + hop
	_round_prop(helmet_slot, at + head, yaw, Vector3(0.41, 0.59, 0.41), _helmets[i])


## Where the digger's bucket is at `share` of its round (along the way, over the ground), and whether it is full.
static func bucket_at(share: float) -> Array:
	for i in range(1, BUCKET.size()):
		var to: Array = BUCKET[i]
		if share <= float(to[0]):
			var from: Array = BUCKET[i - 1]
			var u := smoothstep(0.0, 1.0, (share - float(from[0])) / (float(to[0]) - float(from[0])))
			return [(from[1] as Vector2).lerp(to[1], u), float(from[2] if u < 0.5 else to[2]) > 0.5]
	return [BUCKET[0][1], false]


## The boom's and the stick's rise over the ground (rad) with the bucket at `at`, the elbow up.
static func arm(at: Vector2) -> Vector2:
	var hinge := Vector2(DIGGER_AT.x + HINGE.x, HINGE.y)
	var a := StageProps.BOOM
	var b := StageProps.STICK
	var way := at - hinge
	var c := clampf(way.length(), absf(a - b) + 0.01, a + b - 0.01)
	var boom := way.angle() + acos((a * a + c * c - b * b) / (2.0 * a * c))
	return Vector2(boom, (hinge + way.normalized() * c - hinge - Vector2.from_angle(boom) * a).angle())


## A point of the digger's own plane: along the way and over the ground.
func _over(p: Vector2) -> Vector3:
	return _spot(Vector2(p.x, DIGGER_AT.y)) + Vector3.UP * p.y


## The yaw towards `p`, given along the way and from the kerb.
func _face_way(p: Vector2) -> float:
	return _face(_way * p.x + _out() * p.y)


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
	if kind == "dig":
		var present := []
		for row: Array in turns:
			if int(row[0]) < crew:
				present.append(row)
		turns = present
	return turns[turn % turns.size()]


## Figure `i` in his place, in a walker's pose (-1: walking, his legs swing).
func _figure(i: int, at: Vector3, yaw: float, hop := 0.0, pose := -1) -> void:
	_where[i] = at
	var who: Array = CAST[kind]["people"][i]
	var trousers := float(who[2])
	var paint := _shirts[i] if is_works(kind) else Color(who[1])
	walkers.set_scene(i, at + Vector3.UP * hop, yaw, paint, trousers if pose < 0 else Pedestrians.pose_alpha(trousers, pose))


func _sound(n: String) -> void:
	if cue.is_valid():
		cue.call(n, _where[0])


## A place of the stage: along the scene's way and from the kerb.
func _spot(p: Vector2) -> Vector3:
	var q: Vector2 = (_lay["kerb"] as Vector2) + _way * p.x + _out() * p.y
	return Vector3(q.x, _ground + _slope * (p.x - _slope_from), q.y)


func _out() -> Vector2:
	return _lay["out"]


func _set_at(p: Vector2) -> void:
	_at = Vector3(p.x, _ground, p.y)


func _carry(lean: float) -> void:
	var fwd := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	soft.boxes.hold(Transform3D(Basis(Vector3.UP, _yaw), _at + fwd * REACH + Vector3.UP * HANDS), lean, fwd)


static func _face(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)
