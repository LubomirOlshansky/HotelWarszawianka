extends Node
## Crash scenes (stłuczki, 2026-11-01, F's ask): now and then, somewhere on a main road ahead of
## the player, two traffic cars have had a fender bender and stand in the kerb lane. A police car
## with its light bar flashing guards the scene from behind, an ambulance (karetka) stands ahead
## with its blue lamps going; the two drivers argue, an officer and a paramedic stand by and a few
## onlookers film it all. The traffic in that lane queues behind the scene and goes round it into
## the next lane (traffic.gd PARKED_LOOK / PARKED_WAIT); KEBAB FM's host reads it out on the
## ticker, and close by the people talk in speech bubbles (dialogue.json `crash_scene`).
##
## The staged crashes cost +0 draw calls: the wrecks are two cars of the CAR
## MultiMesh parked in the lane (traffic.gd add_parked_car), the police car and the ambulance are
## the POLICE MultiMesh's shapes 0 and 2 (models.gd police_mesh, bound as police units of role
## "crash": police.gd scene_car; their halos light the road at night), the people are pedestrians'
## SCENE figures (pedestrians.gd set_scene) and the bubbles are the HUD's.
##
## One scene at a time. Big and small ones have a countdown each (the beat, road_rules.gd): a small
## one (the van, the bump) the first FIRST_SMALL s into the drive and SMALL_WAIT s after a seen one, a
## big one FIRST and GAP. A kind the player saw rests, and nothing stands at a place he is sent to.
## A scene nobody sees goes when a race, a chase, the first lesson or a story scene begins.
## A moving player gets a scene on the travel path (two or more lanes at ground level). Scenes
## start out of sight, live LIFE s and clear outside the view. Placement retries at most every
## RETRY_SECONDS. Loading a car onto the tow truck still animates each frame.
##
## Road life (F, 2026-11-23, docs/design/road-life.md): a scene is now one of two kinds. TAXI_SHARE
## of them are a taxi check (kontrola taksówki): a city taxi or a Łuber stopped in the kerb lane
## (traffic.gd add_parked_car, kind TAXI: +0 draw calls), the patrol car behind it with its lights
## on, an officer at the driver's window with the papers, a second by the patrol car, the driver
## out on the kerb explaining, the passenger on the footway late for the airport and an onlooker
## (dialogue.json `taxi_check`, KEBAB FM's `radio_host` tag "taxi_check"). No ambulance and no
## siren at a taxi check. No new scene while `hushed` says so (road_life.gd: a race, a chase, the
## first minutes' guide), so a race or the guide's drive never meets one.
##
## Road life stage 3, "Pan wolny?!": at HAIL_SHARE of the taxi checks, when the player comes past
## slowly (under HAIL_SPEED m/s, within HAIL_REACH m of the passenger), the passenger waves them
## down ("hail" in `taxi_check`) and Łuber offers their ride from right there (rides.gd
## `offer_stranded`, through `stranded`); once it is taken the passenger leaves the scene (the
## ride's own figure waits there).
##
## Road life stage 2: TOW_SHARE of scenes are an "Odholowanie": a car left half on the pavement
## (the CAR pool's hatch in Models.TOW_LOAD_PAINT), a laweta stopped in the kerb lane ahead of it
## (the VAN pool's shape Models.VAN_TOW: +0 draw calls), its operator at the platform, a city guard
## writing it up and the owner running back in a bathrobe with a Frogs bag ("Byłem pięć minut!";
## dialogue.json `tow_scene`, KEBAB FM's "tow"). When the player comes within TALK_REACH m the car
## is pulled up onto the platform over TOW_LOAD_TIME s (moved frame by frame, `_load_step`) and
## the laweta takes its place as the loaded shape (Models.VAN_TOW_LOADED, the car drawn where the
## lifted one ended: no jump), then after TOW_LEAVE s it pulls out and drives off with the traffic.
## Stage 3: WRECK_TOW_SHARE of the fender benders ("crash_tow") have a laweta where the ambulance
## would stand, its operator in the paramedic's place; the car that was hit (then the hatch in
## TOW_LOAD_PAINT) is pulled onto it the same way, and the laweta takes the wreck away.
##
## Road life (2026-11-26, F's Thursday list): two more kinds.
## **Dostawczak na awaryjnych** ("delivery", DELIVERY_SHARE): a courier's van (the VAN pool's panel
## or box van) stands in the kerb lane on its hazard lights (traffic.gd Driver.hazard, models.gd's
## corner lamps: +0 draw calls), the courier at its back doors with a parcel, the customer on the
## footway ("Tylko na chwilkę!", dialogue.json `delivery_scene`). The player's horn near it gets an
## answer (`honk`). After its stay the courier gets in, signals left and waits for a clear release.
## A minor collision has two compact hatchbacks on hazards and three figures on the pavement.
## **Kontrola trzeźwości** ("sober", night only, SOBER_HOURS; once a session): a patrol car with its
## lights on in the kerb lane, a car pulled in behind it with an officer and the breathalyser at its
## window, a second officer standing at the lane's edge waving cars in (`sober_check`). The player
## who comes by in that lane or the next is waved in (a toast); stopping by the officer is a breath
## test ("Dmuchamy!"), 0,00 is +2 respect ("Szerokości!"), after THE TAPCZAN (tipsy.gd `amount`,
## through `tipsy`) a fine and a floored respect loss; driving on past the officer costs 3 respect
## (road_rules.gd; F 2026-11-23: no chase).

##
## **Złapany** ("caught", docs/design/eventful-drives.md, pack 1 step 5): the police chase the player saw go
## past (road_life.gd's pursuit, `caught_paint`) may end here: the next big scene within CAUGHT_LIFE s is the
## taxi check's with that same Pasatini in the taxi's place. Never drawn by itself.
##
## **Beside the kerb** (docs/design/eventful-drives.md, pack 1 step 2): kinds that need no lane, played by
## pavement_scenes.gd, so a one-lane street can have one. "parcels" (PARCELS_SHARE of the small ones, in the
## couriers' hours): a courier's stack goes over and its boxes roll into the gutter for the cars to scatter.
## "scooter_stop": two officers stop a Kukuryźnik on the pavement. "clamp": a city guard clamps a car left on it.
## "dog": a dog runs off with a courier's bag. "tills": a queue splits when a second stall opens.
## "dig": a hole in the pavement with a small digger, one digs and three direct.

const RouteAhead := preload("res://scripts/route_ahead.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const ParkingMoves := preload("res://scripts/parking_moves.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Models := preload("res://scripts/models.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Messages := preload("res://scripts/messages.gd")
const Skits := preload("res://scripts/street_skits.gd")
const Pavement := preload("res://scripts/pavement_scenes.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

## The works stage and its kit stay off the launch path.
const WORKS := "works"
const WORKS_SCRIPT := "res://scripts/lane_works.gd"
const WORKS_SHARE := 0.45
const WORKS_SPAN := 36.0
## Works come up this far up an open street (m), where the digger is a few pixels in the haze, and are searched for
## that much farther ahead than the other scenes.
const WORKS_UNSEEN := 190.0
const WORKS_SEARCH := 140.0
## Works out of the picture for this long end, wherever the player went (s).
const WORKS_FORGOTTEN := 60.0
## Unless the player is this near their middle: then he may just be looking back (m).
const WORKS_BESIDE := 30.0
## After this many searches without room the beat goes to another kind of big scene: a kind that had no room for
## minutes on end (a taxi check behind the car, works in the Old Town) kept all the others waiting.
const MAJOR_TRIES := 6
## Works fit on few streets, so they make way sooner; from then on every other search looks for them.
const WORKS_TRIES := 2
## Between a crossing and a stop the room is a few metres long, so the way is read this finely (m).
const WORKS_SAMPLE := 7.5
const WORKS_PLACES := 14

const TICK := 0.5
## The share of scenes that are a taxi check (the rest are fender benders).
const TAXI_SHARE := 0.25
## The taxi check along the kerb lane, metres from its rear end: the patrol car, the taxi.
const AT_TAXI_POLICE := 4.0
const AT_TAXI := 10.6
## The taxi check's people: [tag in `taxi_check`, shirt paint, trousers 0..1]: 0 the officer at the
## window, 1 the officer by the patrol car, 2 the taxi's driver, 3 the passenger, 4 an onlooker.
const TAXI_PEOPLE := [["officer", "#e8f23a", 0.1], ["officer", "#e8f23a", 0.1], ["driver", "#3a3d42", 0.4],
		["passenger", "#b0413e", 0.75], ["gawker", "#3b8f5a", 0.9]]
## Who talks at a taxi check, in turn (indices into TAXI_PEOPLE).
const TAXI_TURNS := [0, 2, 3, 0, 2, 4, 1, 3, 2, 0, 3, 4]
const TAXI_LINES := "taxi_check"
const TAXI_RADIO_TAG := "taxi_check"
const TAXI_BUBBLE := Color("#ffd23f")
## The pursuit's end: its people (no passenger: a second onlooker), turns and lines, and how long after the
## chase the car may still be found (s).
const CAUGHT := "caught"
const CAUGHT_PEOPLE := [["officer", "#e8f23a", 0.1], ["officer", "#e8f23a", 0.1], ["driver", "#5a4a3a", 0.2],
		["gawker", "#7a4fa8", 0.5], ["gawker", "#3b8f5a", 0.9]]
const CAUGHT_TURNS := [0, 2, 0, 3, 2, 1, 2, 4]
const CAUGHT_LINES := "caught_scene"
const CAUGHT_LIFE := 240.0
## "Pan wolny?!": the share of taxi checks whose passenger hails the player, how near and how slow
## the car must come, and the passenger's index in TAXI_PEOPLE.
const HAIL_SHARE := 0.6
const HAIL_REACH := 16.0
const HAIL_SPEED := 4.5
const PASSENGER := 3
## The share of scenes that are an Odholowanie (a tow).
const TOW_SHARE := 0.17
## Road life (2026-11-26): the dostawczak's share of scenes, where its van stands from the scene's
## rear (m), how long it stays (s), its people (the courier, the customer), their turns, lines and
## bubble colour, and the gap between the courier's answers to a horn (s) and how near it is heard.
const DELIVERY_SHARE := 0.23
const AT_VAN := 10.0
const SMALL_LIFE := Vector2(35.0, 60.0)
const RELEASE_SIGNAL := 1.3
const DELIVERY_PEOPLE := [["courier", "#c8452c", 0.1], ["customer", "#7fa7c9", 0.6]]
const DELIVERY_TURNS := [0, 1, 0, 0, 1]
const DELIVERY_LINES := "delivery_scene"
const DELIVERY_BUBBLE := Color("#ffb347")
const HONK_REPLY_GAP := 5.0
const HONK_REACH := 35.0
## Kontrola trzeźwości: its share of the scenes at night (SOBER_HOURS: from x in the evening to y
## in the morning), where the checked car, the patrol car and the waving officer stand (m from the
## scene's rear), its people (the officer at the window, the one waving), turns, lines, bubble
## colour, the breath test's seconds and the fine (zł) when it is not 0,00.
const SOBER_SHARE := 0.4
const SOBER_HOURS := Vector2(21.0, 5.0)
const AT_SOBER_POLICE := 17.0
const AT_SOBER_CAR := 10.0
const AT_SOBER_WAVE := 4.0
const SOBER_PEOPLE := [["officer", "#e8f23a", 0.1], ["waver", "#e8f23a", 0.1]]
const SOBER_TURNS := [0, 1, 0, 1, 1]
const SOBER_LINES := "sober_check"
const SOBER_RADIO_TAG := "sober"
const SOBER_BLOW := 2.2
const SOBER_FINE := 500
## The share of fender benders where a laweta takes the wreck away (no ambulance), and where it
## stands along the lane (its middle: its rear 3.1 m ahead of the hit car's front).
const WRECK_TOW_SHARE := 0.5
const AT_WRECK_TOW := 22.2
## Along the kerb lane from the scene's rear end: the abandoned car, the laweta (its middle; the
## truck is 6.6 m long, so its rear is 3.1 m ahead of the car's front).
const AT_TOW_CAR := 4.2
const AT_TOW := 12.6
## The abandoned car stands this far right of the kerb line's inside (half on the footway), this
## high (the kerb), turned this much (radians).
const TOW_CAR_SIDE := 0.05
const TOW_CAR_UP := 0.08
const TOW_CAR_TURN := -0.09
## The lift: TOW_LOAD_TIME s from the kerb onto the platform; TOW_LEAVE s later the laweta goes.
const TOW_LOAD_TIME := 5.0
const TOW_LEAVE := 7.0
## Where the car goes on its way up, in the laweta's own frame (its front is -z): behind the ramp
## tips, at the platform's end, on the platform (Models.TOW_LOAD_AT).
const TOW_FOOT := Vector3(0.0, 0.0, 5.85)
const TOW_LIP := Vector3(0.0, 1.27, 4.3)
## The Odholowanie's people: 0 the laweta's operator, 1 the city guard, 2 the owner, 3 an onlooker.
const TOW_PEOPLE := [["operator", "#e8f23a", 0.3], ["guard", "#26324a", 0.1], ["owner", "#d98fb0", 0.6],
		["gawker", "#7a4fa8", 0.5]]
const TOW_TURNS := [1, 0, 2, 1, 2, 3, 0, 2, 1, 3, 2]
const TOW_LINES := "tow_scene"
const TOW_RADIO_TAG := "tow"
const TOW_BUBBLE := Color("#ffc21a")
const Pacer := preload("res://scripts/pacer.gd")
## Moving seconds to the first big scene and from a seen one to the next try, the same for the small
## ones, and a scene's life.
static var FIRST: Vector2 = Pacer.span("crash_scenes", "first_major")
static var GAP: Vector2 = Pacer.span("crash_scenes", "major_wait")
static var FIRST_SMALL: Vector2 = Pacer.span("crash_scenes", "first_small")
static var SMALL_WAIT: Vector2 = Pacer.span("crash_scenes", "small_wait")
## A scene's middle keeps this far (m) from a place the player may be sent to (`entrance_near`).
const ENTRANCE_CLEAR := 35.0
const LIFE := Vector2(150.0, 240.0)
## Cap the scene wait on a long leg so the van can appear while there is still road ahead.
static var VAN_DELAY: float = Pacer.num("crash_scenes", "van_delay")
## Where a scene goes: this many metres from the player, within ±SPREAD radians of the way they
## are going (anywhere round them when standing still).
const AHEAD := Vector2(130.0, 260.0)
const SPREAD := 0.8
## The scene's layout along the kerb lane, metres from its rear end: the police car, the car that
## ran into the other, the car it hit, the ambulance; SPAN is the whole scene. Each wreck is
## turned and pushed off the lane's line a little (radians, metres right).
const AT_POLICE := 2.4
const AT_HITTER := 9.6
const AT_HIT := 14.8
const AT_AMBULANCE := 22.4
const SPAN := 25.0
## The big scenes shorter than SPAN ask for no more road than they stand on (m), so more blocks have room for one.
const SPANS := {"taxi": 15.0, CAUGHT: 15.0, "tow": 17.0, "sober": 20.0}
const HITTER_TURN := 0.32
const HITTER_OFF := -0.35
const HIT_TURN := -0.14
const HIT_OFF := 0.3
## The scene keeps this far clear of either end of its edge (the queue needs room to go round:
## traffic.gd's lane change needs 18 m left on the edge).
const END_ROOM := 28.0
## The player within TALK_REACH m of the scene's middle hears it: a line every TALK_GAP s.
const TALK_REACH := 50.0
const TALK_GAP := Vector2(2.6, 4.2)
## Past FAR m (and out of sight) the scene goes early.
const PASSED_DISTANCE := 65.0
## A scene's middle this near (m) to the route's line is on the player's way.
const ON_ROUTE := 14.0
## Behind the car the picture reaches Traffic.LENS_SEEN m up a straight street: a scene is put past that, or
## behind a house. The road ahead is searched at least this far then (m).
const LENS_REACH := 170.0
## A thing behind a house is out of sight only with this much of its surroundings (m to either side).
const MOUTH := 1.9
const HOUSE_COVERS := 3.0
const UNSEEN_RETRY := Vector2(3.0, 6.0)
const MINOR_SHARE := 0.25
const PARCELS_SHARE := 0.25
const SCOOTER_STOP_SHARE := 0.25
const CLAMP_SHARE := 0.25
const DOG_SHARE := 0.25
const TILLS_SHARE := 0.25
const DIG_SHARE := 0.25
## Off: from behind the car the crew's lids read as slabs and the ring round the hole as a plinth (crooked check,
## 31 Dec 2026). `--crash=manhole,X,Z` still places it.
const MANHOLE_SHARE := 0.0
const WORKS_WEIGHT := 2.0
const MINOR_SPAN := 15.0
const MINOR_ROOM := 22.0
const MINOR_LANE_WIDTH := 2.6
const AT_MINOR_REAR := 5.43
const AT_MINOR_FRONT := 9.57
const MINOR_PEOPLE := [["driver", "#2f6fb5", 0.3], ["driver", "#c96b2c", 0.8], ["witness", "#809b87", 0.5]]
const ARGUMENT_LINES := "crash_argument"
const ARGUMENT_REACH := 58.0
const ARGUMENT_TICK := 1.0 / 30.0
## Stagger the marks across the kerb so both silhouettes read along the road from behind the car.
const ARGUMENT_ALONG := 0.92
const ARGUMENT_ACROSS := 0.64
const ARGUMENT_STEP := 0.8
const ARGUMENT_END := 3.0
## The radio's line once per scene when placed (if a station plays).
const RADIO_GROUP := "radio_host"
## A mission asks for a sure scene by this group: `call_group(SCENES_GROUP, "promise", kinds)`.
const SCENES_GROUP := "street_scenes"
const RADIO_TAG := "crash"
const LINES := "crash_scene"
## The people: [tag in `crash_scene`, shirt paint, trousers 0..1]. 0-1 the drivers, 2 the officer,
## 3 the paramedic, 4-6 the onlookers with their phones up.
const PEOPLE := [["driver", "#2f6fb5", 0.3], ["driver", "#c96b2c", 0.8], ["officer", "#e8f23a", 0.1],
		["medic", "#d3342d", 0.375], ["gawker", "#7a4fa8", 0.5], ["gawker", "#3b8f5a", 0.9], ["gawker", "#e8e4d8", 0.2]]
## Who talks, in turn: indices into PEOPLE (the drivers most).
const TURNS := [0, 1, 2, 0, 4, 1, 3, 5, 0, 1, 2, 6, 3]
const BUBBLE := Color("#ff6b5a")
## The wrecks' paints (the traffic's own palette, models.gd TRAFFIC[0]).
const WRECK_SHAPES := 4

var traffic: Node3D
## 0..1, how snowy the roads are (main.gd from weather.gd `snow`): the next scene comes up to
## SNOW_SOONER sooner (F 2026-12-11: "in the snow cars should crash more often").
var snow := 0.0
const SNOW_SOONER := 0.5
var graph: LaneGraph
var map: Node3D
var walkers: Node3D
var dialogue: Node
var police: Node
var radio: Node
## The sound (sfx.gd scene_siren) and the HUD (set_scene_mark); both optional.
var sfx: Node
var hud: Node
## The view's focus and the player's vehicle: [position, km/h, flying].
var focus: Callable
var vehicle: Callable
var log_on := false
## Scenes on or off (--crash=0).
var enabled := true:
	set(value):
		enabled = value
		if not value and (scene.get("kind") == WORKS or _pending.get("kind") == WORKS):
			clear()
		if not value:
			_works_test = []
## Road life: true while no new scene may come (a race, a chase, the guide); empty: never.
var hushed: Callable
var guide: TargetRoute
## The other owners' `moment_status` (road_rules.gd `introduce`).
var peers: Array[Callable] = []
## A place the player may be sent to within so many metres (map_markers.gd `entrance_near`); empty: none.
var entrance_near: Callable
var _sample_seed := -1
var _recency := Rules.Recency.new()
var _pending := {}
## By size (big: true): the kind that waits for a spot, and when it may be tried again.
var _next_kind := {true: "", false: ""}
## A small scene owed to a particular driving leg, independently of the regular scene clock.
class StreetPromise extends RefCounted:
	var owner: StringName
	var kinds: Array
	var fallback: Array
	var on_seen: Callable
	## After a round of unsuccessful placement probes, let a long-leg van have its turn.
	var misses := 0

	func matches(kind: String) -> bool:
		return kind in kinds or kind in fallback


var _promises: Array[StreetPromise] = []
var _retry_at := {true: 0.0, false: 0.0}
var _prepared_near := {}
var _road_request := RouteAhead.Request.new()
## The share of taxi checks (TAXI_SHARE; a check sets 0 or 1 for a kind of its own).
var taxi_share := TAXI_SHARE
## The share of Odholowanie scenes (TOW_SHARE; a check sets 0 or 1).
var tow_share := TOW_SHARE
## The share of fender benders with a laweta (WRECK_TOW_SHARE; a check sets 0 or 1).
var wreck_tow_share := WRECK_TOW_SHARE
## Odholowanie: lawetas that loaded a car and left (the checks, the log).
var towed := 0
## "Pan wolny?!": the passenger's ride offered at a point (rides.gd offer_stranded: true if its
## card is up), and whether that ride was taken (rides.gd stranded_on); empty: no hails.
var stranded: Callable
var stranded_on: Callable
## The share of taxi checks whose passenger hails (HAIL_SHARE; a check sets 0 or 1), and the
## hails made and rides offered (the checks, the log).
var hail_share := HAIL_SHARE
## The Pasatini the police chased past the player: its paint, and the clock until which it may be found.
var _caught_paint := Color(Traffic.PASAT_PAINT[0])
var _caught_until := -INF
var hails := 0
var hail_offers := 0
var _hail_rng := RandomNumberGenerator.new()
## Road life (2026-11-26): the dostawczak's and the sobriety check's shares (a check sets 0 or 1);
## the wallet (respect, the fine), the hour now (0-24; empty: noon) and how tipsy the player is
## (tipsy.gd `amount`, 0..1; empty: sober); the counts (the log, check_crash_scenes).
var delivery_share := DELIVERY_SHARE
var minor_share := MINOR_SHARE
var parcels_share := PARCELS_SHARE
## --parcels=: every other kind of the pavement stage stays out, the ones added later too.
var _parcels_alone := false
var scooter_stop_share := SCOOTER_STOP_SHARE
var clamp_share := CLAMP_SHARE
var dog_share := DOG_SHARE
var tills_share := TILLS_SHARE
var dig_share := DIG_SHARE
var manhole_share := MANHOLE_SHARE
## The kinds beside the kerb (pavement_scenes.gd); main.gd gives it the soft things and the crowds.
var pavement := Pavement.new()
var skits := Skits.new()
var works_share := WORKS_SHARE
var _works: Node3D
var _works_loading := false
var _works_loaded_at := -1
var _works_ready := false
var _works_test: Array = []
var _works_load_peak := 0
## The big kind waiting for room: its searches so far, and the one that gave up last (not drawn next).
var _major_misses := 0
var _no_room := ""
## Works that were drawn and had no room keep looking, every other search, beside the kind drawn after them: long
## blocks are rare in the centre, and a turn that ends before one comes would hardly ever bring works.
var _works_owed := false
var _works_turn := false
var _skit_search_at := 0
## The longest single search for a place this drive (us), for --crash-log.
var search_peak := 0
## The kinds beside the kerb still to be tried where the street has no room for another one.
var _beside: Array[String] = []
## Which of Pavement.SLIDES the search for a place beside the kerb tries this tick.
var _slide := 0
## Whether the driver sees the courier, asked every LOOK_EVERY s (it walks the roof grid to the camera).
const LOOK_EVERY := 0.1
var _look_t := 0.0
var _in_sight := false
## The scene beside the kerb is in the picture or about to be (within VIEW_ROOM m of height), and the time
## since it was last posed.
const VIEW_ROOM := 6.0
var _near_view := true
var _unplayed := 0.0
var sober_share := SOBER_SHARE
var wallet: Node
var hour: Callable
var tipsy: Callable
var sobers := 0
var sober_tests := 0
var sober_passed := 0
var sober_fines := 0
var deliveries := 0
var honk_replies := 0

## Moving seconds to the next big and the next small scene; the scene now ({} = none).
var wait := 0.0
var small_wait := 0.0
var scene := {}
## Scenes placed and cleared this session (the checks, the log).
var _exposure_id := 0
var placed := 0
var cleared := 0
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _clock := 0.0
var _heading := Vector2.ZERO
var _last_at := Vector2.INF
var spent_usec := 0
## Cars that come out of driveways (parking_moves.gd), null when off.
var parking: ParkingMoves
var _parking_flag := ""
var _parking_log := false
var _normal := false


## The kinds a test flag may ask for (--crash=KIND, --crash=KIND,X,Z).
const KINDS := ["crash", "taxi", "tow", "delivery", "sober", "minor_crash", CAUGHT, WORKS] + Pavement.KINDS
const IMPORTANT_ROLES := {"crash": ["hitter", "hit"], "crash_tow": ["hitter", "hit"],
		"minor_crash": ["hitter", "hit"], "taxi": ["police", "taxi"], CAUGHT: ["police", "taxi"], "tow": ["car", "tow"], "delivery": ["van"], "sober": ["checked", "police"], "parcels": [], "scooter_stop": [], "clamp": [],
		"dog": [], "tills": [], "dig": [], "manhole": []}


## Copies what it needs from the ctx (game_ctx.gd), as road_life.gd does: the traffic and its
## graph, the map, the words, the police, the radio, the sound, the HUD, the wallet, the clock,
## the view's focus, the player's vehicle and the test flags (--crash=..., --crash-log). main.gd
## adds the walkers and the callables to other systems.
## The wait before the next scene (s): GAP, up to SNOW_SOONER shorter on a snowy road.
func next_gap() -> float:
	return _rng.randf_range(GAP.x, GAP.y) * (1.0 - SNOW_SOONER * clampf(snow, 0.0, 1.0))

func install(ctx) -> void:
	traffic = ctx.traffic
	graph = ctx.graph
	map = ctx.map
	dialogue = ctx.dialogue
	police = ctx.police
	radio = ctx.radio
	sfx = ctx.sfx
	hud = ctx.hud
	wallet = ctx.wallet
	hour = ctx.hour
	focus = ctx.focus
	vehicle = ctx.vehicle
	pavement.graph = graph
	pavement.map = map
	if sfx != null:
		pavement.cue = func(n: String, at: Vector3) -> void: sfx.play_at(n, at)
	var f = ctx.flags
	if f != null:
		_sample_seed = f.street_seed
		log_on = f.crash_log
		_parking_flag = f.parking_flag
		_parking_log = f.parking_log
		_normal = f._crash_auto
		if f.lane_works_flag >= 0.0:
			works_share = f.lane_works_flag
		if f.parcels_flag >= 0.0:
			# A bench of the avalanche: no other scene beside the kerb takes its place.
			parcels_share = f.parcels_flag
			_parcels_alone = true
		enabled = f.crash_flag != "0" and (f._crash_auto or f.crash_flag != "")


## Start after Main has supplied the guide, pooled walkers and activity callbacks.
func start(parent: Node, car: Node3D, flag: String) -> void:
	name = "CrashScenes"
	add_to_group(SCENES_GROUP)
	parent.add_child(self)
	setup()
	# Cars out of driveways: not a moment of the beat, but quiet at the same times and on the same route.
	parking = ParkingMoves.make(self, {"traffic": traffic, "graph": graph, "map": map, "vehicle": vehicle, "hushed": hushed,
			"entrance_near": entrance_near, "log_on": _parking_log,
			"target": func() -> Vector2: return hud.markers.target() if hud != null else Vector2.INF,
			"route": func() -> Dictionary: return guide.route_snapshot() if guide != null else {}}, _parking_flag, _normal)
	if flag.is_empty():
		return
	var at := car.global_position
	var heading := -car.global_basis.z
	test_flag(flag, Vector2(at.x, at.z), Vector2(heading.x, heading.z).normalized())


## Force a scene only for an explicit shot flag and when the city can host it. Named and
## coordinate forms share the same validation so malformed coordinates cannot become a spot.
func test_flag(flag: String, from: Vector2, heading: Vector2) -> void:
	if not enabled or flag.is_empty() or flag in ["on", "0"]:
		return
	if hushed.is_valid() and bool(hushed.call()):
		return
	if flag == "now" or flag in KINDS or skits.enabled(flag):
		place(from, heading, true, Vector2.INF, "" if flag == "now" else flag)
		return
	var parts := flag.split(",")
	var kind := ""
	var i := 0
	if parts.size() == 3 and (parts[0] in KINDS or skits.enabled(parts[0])):
		kind = parts[0]
		i = 1
	if parts.size() != i + 2:
		return
	var x := parts[i].strip_edges()
	var z := parts[i + 1].strip_edges()
	if x.is_valid_float() and z.is_valid_float():
		var at := Vector2(x.to_float(), z.to_float())
		if at.is_finite():
			place(from, heading, true, at, kind)


func setup(seed_value := -1) -> void:
	if seed_value < 0 and _sample_seed >= 0:
		seed_value = _sample_seed + 101
	if seed_value >= 0:
		_rng.seed = seed_value
		_hail_rng.seed = seed_value + 73
	else:
		_rng.randomize()
		_hail_rng.randomize()
	skits.setup(self, seed_value + 167 if seed_value >= 0 else -1)
	pavement.seed_works(seed_value)
	wait = _rng.randf_range(FIRST.x, FIRST.y)
	small_wait = _rng.randf_range(FIRST_SMALL.x, FIRST_SMALL.y)
	_next_kind = {true: "", false: ""}
	_retry_at = {true: 0.0, false: 0.0}
	_recency.vary(posmod(_rng.state, 1000) / 999.0)
	_road_request.arrival = Rules.LOOKAHEAD
	_road_request.span = SPAN * 0.5
	_road_request.before = SPAN * 0.5
	_road_request.end_room = END_ROOM
	_road_request.side = RouteAhead.Side.RIGHT
	if wallet is Tajny.Wallet and bool(wallet.keep.get(Tajny.DRIVE_TREAT_KEY, false)):
		promise(Tajny.TREAT, Callable(), Tajny.DRIVE_TREAT_OWNER)
	_log("first big scene in %.0f s, first small one in %.0f s" % [wait, small_wait])


func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	if _works_loading or (_works != null and not _works_ready):
		_warm_works()
	if not enabled:
		return
	if _works_ready and not _works_test.is_empty():
		var args := _works_test
		_works_test = []
		if not _quiet():
			place(args[0], args[1], true, args[2], WORKS)
	var t0 := Time.get_ticks_usec()
	if _pending.get("kind") == WORKS or scene.get("kind") == WORKS:
		var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
		_works.animate(dt, v[0])
	if not scene.is_empty() and scene.has("load_t"):
		_load_step(dt)
	if not scene.is_empty() and scene["kind"] in Pavement.KINDS:
		_pavement_step(dt)
	elif skits.cast != null:
		_skit_step(dt)
	elif scene.has("argument"):
		_argument_step(dt)
	_t += dt
	if _t >= TICK:
		step(_t)
		_t = 0.0
	spent_usec += Time.get_ticks_usec() - t0


func _exit_tree() -> void:
	if is_instance_valid(_works):
		_works.clear()
	if _works_loading:
		ResourceLoader.load_threaded_get(WORKS_SCRIPT)
		_works_loading = false
	if log_on:
		_log("end (%d placed, %d cleared%s, longest search %d us)" % [placed, cleared, ", 1 out" if not scene.is_empty() else "", search_peak])


## Collect the threaded request a frame after it finishes so the engine can drop its load token (TD-22).
func _warm_works() -> void:
	var started := Time.get_ticks_usec()
	if _works_loading:
		if _works_loaded_at < 0:
			if ResourceLoader.load_threaded_get_status(WORKS_SCRIPT) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_works_loaded_at = Engine.get_process_frames()
			return
		if _works_loaded_at == Engine.get_process_frames():
			return
		var script := ResourceLoader.load_threaded_get(WORKS_SCRIPT) as Script
		_works_loading = false
		_works_loaded_at = -1
		if script == null:
			_works_unavailable()
			return
		_works = script.new()
		_works.graph = graph
		_works.map = map
		_works.traffic = traffic
		_works.walkers = walkers
		_works.soft = pavement.soft
		_works.sfx = sfx
		_works.entrance_near = entrance_near
		add_child(_works)
		# The whole city's lines and stops: while a sector is built on its thread, `data` is that sector's alone.
		var city: Variant = map.get("index_data")
		if not city is Dictionary or not city.has("trams"):
			city = map.get("data")
		_works.setup(city if city is Dictionary else {})
	else:
		_works_ready = _works.warm()
	_works_load_peak = maxi(_works_load_peak, Time.get_ticks_usec() - started)
	if _works_ready:
		_log("works ready, longest load slice %d us" % _works_load_peak)


func _start_works() -> void:
	if _works == null and not _works_loading:
		var started := Time.get_ticks_usec()
		_works_loading = ResourceLoader.load_threaded_request(WORKS_SCRIPT) == OK
		_works_load_peak = maxi(_works_load_peak, Time.get_ticks_usec() - started)
		if not _works_loading:
			_works_unavailable()


func _works_unavailable() -> void:
	works_share = 0.0
	if _next_kind[true] == WORKS:
		_next_kind[true] = ""
	_works_test = []


## A distinct long leg earns one delivery once the player has actually seen it.
const LONG_LEG := 800.0
const VAN_ATTEMPTS := 8
enum VanStage { IDLE, ELIGIBLE, PREPARED, PLACED, EXPOSED, FULFILLED, ENDED }
var _van_leg := 0
var _van_wait := INF
var _van_stage := VanStage.IDLE
var _van_attempts := 0


func _tick_van(dt: float) -> void:
	if guide == null:
		return
	var leg := guide.leg()
	var id := int(leg.get("id", 0))
	if id != _van_leg:
		_van_leg = id
		_van_wait = INF
		_van_stage = VanStage.IDLE
		_van_attempts = 0
	if id == 0:
		return
	if bool(leg.get("complete", false)):
		_van_wait = INF
		_van_stage = VanStage.ENDED
	elif _van_stage == VanStage.ELIGIBLE:
		_van_wait = maxf(0.0, _van_wait - dt)
	elif _van_stage == VanStage.IDLE and float(leg.get("left", -1.0)) >= LONG_LEG:
		_van_wait = VAN_DELAY
		_van_stage = VanStage.ELIGIBLE


## Ask for a small scene along this leg, observing the shared beat and the quiet times.
## The callback describes a preferred scene. An alternative fulfills the promise without that line.
func promise(kinds: Array, on_seen := Callable(), owner: StringName = &"", fallback: Array = []) -> void:
	cancel_promise(owner)
	var request := StreetPromise.new()
	request.owner = owner
	request.on_seen = on_seen
	request.kinds = kinds.filter(func(kind: String) -> bool: return not _is_major(kind))
	request.fallback = fallback.filter(func(kind: String) -> bool: return not _is_major(kind))
	if request.kinds.is_empty():
		return
	for i in range(request.kinds.size() - 1, 0, -1):  # another one each game
		var j := _rng.randi() % (i + 1)
		var kind: String = request.kinds[i]
		request.kinds[i] = request.kinds[j]
		request.kinds[j] = kind
	if owner == Tajny.DRIVE_TREAT_OWNER:
		_promises.append(request)
	else:
		_promises.push_front(request)


## Withdraw this leg's unfulfilled request and any occurrence prepared or placed for it.
func cancel_promise(owner: StringName) -> void:
	for request: StreetPromise in _promises:
		if request.owner != owner:
			continue
		_promises.erase(request)
		if _pending.get("street_promise") == request:
			_cancel_prepared()
		if scene.get("street_promise") == request:
			clear()
		return


func _active_promise() -> StreetPromise:
	return null if _promises.is_empty() else _promises[0]


func _resolve_promise(request: StreetPromise) -> void:
	_promises.erase(request)
	# Just drive keeps its roof scene through a restart, until it is seen or dropped.
	if request.owner == Tajny.DRIVE_TREAT_OWNER and wallet is Tajny.Wallet and wallet.keep.has(Tajny.DRIVE_TREAT_KEY):
		wallet.keep_set(Tajny.DRIVE_TREAT_KEY, null)


## One tick, `dt` seconds after the last.
func step(dt: float) -> void:
	if not enabled:
		return
	_clock += dt
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var player: Vector3 = v[0]
	var at := Vector2(player.x, player.z)
	var distance := at.distance_to(_last_at)
	if distance > 0.5 and distance < TargetRoute.JUMP_M:
		_heading = (at - _last_at).normalized()
	elif distance >= TargetRoute.JUMP_M:
		_heading = Vector2.ZERO
	_last_at = at
	_tick_van(dt)
	var moving := not bool(v[2]) and float(v[1]) > Rules.PACING_SPEED * 3.6
	_recency.advance(dt, moving)
	if moving:
		wait = maxf(0.0, wait - dt)
		small_wait = maxf(0.0, small_wait - dt)
	if scene.is_empty():
		_schedule(v, moving)
		return
	var works: bool = scene["kind"] == WORKS
	if _quiet() or (works and not _works.off_entrances(scene["works_lay"])) \
			or (skits.cast != null and not _skit_off_entrances(scene["skit_lay"])):
		if not seen():
			clear()
			return
		if skits.cast != null:
			_hush_skit()
	var promised := int(scene.get("leg", 0)) != 0 and int(scene["leg"]) == _van_leg
	if skits.cast == null:
		_observe(_action_visible(player, bool(v[2])), dt, promised)
	scene["age"] = float(scene["age"]) + dt
	var away: Vector2 = at - (scene["mid"] as Vector2)
	var dist := away.length()
	var passed := dist > PASSED_DISTANCE and away.dot(_heading) > 0.0
	var expired: bool = float(scene["age"]) >= float(scene["life"]) and scene.get("van") == null
	var missed := not works and _recency.needs_observation() and (_off_route(scene) \
			or (bool(scene.get("promised", false)) and (not promised or _van_stage == VanStage.ENDED)))
	var tow_stage: int = scene.get("tow_stage", 0)
	var leaving := scene.has("release_at") or tow_stage == 1 or tow_stage == 2
	var finished: bool = (scene["kind"] == "tow" and tow_stage == 3) \
			or (scene["kind"] == "delivery" and scene.get("van") == null)
	var end: bool = (_works.passed(at) or _works_forgotten(dt, dist)) if works else expired or passed or missed or finished
	if end and not seen() \
			and (not leaving or dist > PASSED_DISTANCE * 2.0):
		clear()
		return
	_report(expired)
	if scene.has("tow_truck"):
		_tow_step(dt, dist)
	if scene.get("van") != null:
		_delivery_step()
	if scene.has("hail"):
		_hail_step(v)
	if scene.has("sober"):
		_sober_step(dt, v)
	if skits.cast != null:
		return  # The clip supplies the cues, including the only lines this occurrence says.
	var talk_ready := not scene.has("argument") or float(scene["argument"]["time"]) > 0.0
	if scene["kind"] == "manhole" and pavement.beat != Pavement.Beat.AFTER:
		talk_ready = false
	if talk_ready and dist < TALK_REACH and not bool(v[2]):
		scene["talk"] = float(scene["talk"]) - dt
		if float(scene["talk"]) <= 0.0:
			_talk()
	else:
		scene["talk"] = minf(float(scene["talk"]), 0.8)


## The player turned off and drives on near by: works nobody has seen for a minute end too, or the lane stays
## closed and no other big scene gets its turn, also where only a house stands between. Sight is asked for once a second.
func _works_forgotten(dt: float, dist: float) -> bool:
	var unseen: float = scene.get("unseen", 0.0)
	if dist <= WORKS_BESIDE or (floorf(unseen + dt) > floorf(unseen) and seen()):
		unseen = -dt
	scene["unseen"] = unseen + dt
	return unseen + dt >= WORKS_FORGOTTEN


## The shared beat and retry clocks change only after a continuously readable action.
func _observe(visible: bool, dt: float, promised := false) -> void:
	if not _recency.needs_observation():
		return
	var kind: String = scene["kind"]
	var major := _is_major(kind)
	_recency.observe(visible, dt, _exposure_family(kind), scene["mid"], major)
	if _recency.needs_observation():
		return
	var request: StreetPromise = scene.get("street_promise")
	if request != null:
		scene.erase("street_promise")
		_resolve_promise(request)
		if kind in request.kinds and request.on_seen.is_valid():
			request.on_seen.call()
	if skits.cast != null:
		skits.witnessed(kind, scene["skit_ending"])
	if promised and _van_stage == VanStage.PLACED:
		_van_stage = VanStage.EXPOSED
	if major:
		wait = next_gap()
	else:
		small_wait = _rng.randf_range(SMALL_WAIT.x, SMALL_WAIT.y)
	if kind == CAUGHT:
		_caught_until = -INF
	elif not bool(scene.get("promised", false)):
		_next_kind[major] = ""


## Other road owners only ask while considering a consequential placement.
func moment_status() -> Dictionary:
	var kind: String = scene.get("kind", "")
	return _recency.status(kind != "" and _is_major(kind), kind != "" and not _is_major(kind), _prepared_near, false,
			not _promises.is_empty())


func _quiet() -> bool:
	return hushed.is_valid() and bool(hushed.call())


func _off_entrances(at: Vector3) -> bool:
	return not entrance_near.is_valid() or not bool(entrance_near.call(Vector2(at.x, at.z), ENTRANCE_CLEAR))


func _schedule(v: Array, moving: bool) -> void:
	var request := _active_promise()
	var van_due := _van_stage == VanStage.ELIGIBLE and _van_wait <= 0.0 \
			and (request == null or request.misses >= request.kinds.size())
	var big_due: bool = moving and wait <= 0.0 and _clock >= _retry_at[true]
	var small_due: bool = moving and (small_wait <= 0.0 or request != null) and _clock >= _retry_at[false]
	if not van_due and not big_due and not small_due and _pending.is_empty():
		return
	if bool(v[2]) or _quiet():
		_cancel_prepared()
		return
	var player: Vector3 = v[0]
	var from := Vector2(player.x, player.z)
	var others := Rules.ask(peers)
	if not _pending.is_empty():
		var spot := _pending
		var leg_van: bool = spot["leg_van"]
		var kind: String = spot["kind"]
		if kind == WORKS and not _works.layout_ready():
			return
		var stale := from.distance_to(spot["prepared_from"]) >= TargetRoute.JUMP_M \
				or (leg_van and (_van_stage != VanStage.PREPARED or _van_leg != int(spot["leg"]))) \
				or (kind in Pavement.KINDS and not _kerb_open(kind)) \
				or _stale_route(spot)
		if stale or not Rules.may_activate(_prepared_near, _recency, others) \
				or not _spot_free(spot) or not _hidden(spot["lay"]):
			_cancel_prepared()
			return
		_pending = {}
		_prepared_near = {}
		if _place_prepared(spot, from, kind):
			if leg_van:
				_van_stage = VanStage.PLACED
				scene["promised"] = true
				scene["leg"] = _van_leg
			scene["route_generation"] = spot["route_generation"]
			scene["route_revision"] = spot["route_revision"]
		else:
			_retry(leg_van, _is_major(kind))
		return
	# Waiting for the beat, or for a kind to rest, does not spend a placement attempt.
	if van_due and not (Rules.room_for(false, _recency, others) and _recency.rested(_exposure_family("delivery"))):
		van_due = false
		_van_wait = RouteAhead.RETRY_SECONDS
	var kind := "delivery" if van_due else ""
	for major: bool in [true, false]:
		if kind.is_empty() and (big_due if major else small_due):
			if Rules.room_for(major, _recency, others):
				kind = _due_kind(major)
			if kind.is_empty():
				_retry_at[major] = _clock + RouteAhead.RETRY_SECONDS
	if kind.is_empty():
		return
	if kind == WORKS and not _works_ready:
		_start_works()
		return
	request = _active_promise()
	if van_due or request == null or not request.matches(kind):
		request = null
	var speed := float(v[1]) / 3.6
	var far: bool = kind == WORKS and traffic.through_lens()
	var snapshot := _way(_works_unseen() + WORKS_SEARCH if far else 0.0)
	if van_due and (snapshot.is_empty() or speed <= Rules.PACING_SPEED):
		_van_wait = RouteAhead.RETRY_SECONDS
		return
	var heading := _heading
	if heading == Vector2.ZERO and not snapshot.is_empty():
		var points: PackedVector2Array = snapshot["points"]
		if points.size() >= 2:
			heading = (points[1] - points[0]).normalized()
	var span := scene_span(kind)
	_road_request.span = span * 0.5
	_road_request.before = span * 0.5
	_road_request.end_room = MINOR_ROOM if kind == "minor_crash" else LaneGraph.WORKS_CLEAR if kind == WORKS else END_ROOM
	_road_request.min_lanes = 2
	_road_request.classes = 0b0011
	if _kerb_kind(kind):
		_road_request.end_room = Pavement.END_ROOM
		_road_request.min_lanes = 1
		_road_request.classes = 0b1111
	_road_request.arrival = Rules.LOOKAHEAD
	_road_request.most = RouteAhead.MAX_CANDIDATES
	_see_up_the_road(_road_request, speed)
	if kind == WORKS:
		_road_request.classes = 0b1111
		_road_request.span = _works.SHORTEST * 0.5
		_road_request.before = _works.SHORTEST * 0.5
		if far:
			_road_request.reach = _works_unseen() + WORKS_SEARCH
			_road_request.limit = _road_request.reach
			_road_request.sample = WORKS_SAMPLE
			_road_request.most = WORKS_PLACES
			_road_request.arrival.x = (_works_unseen() + WORKS_SPAN * 0.5 + _works.BEFORE) / maxf(speed, 1.0)
	# The place too: not where one of this size was just seen.
	_road_request.suitable = func(at: Vector3) -> bool:
		return _off_entrances(at) and Rules.site_free(Vector2(at.x, at.z), _is_major(kind), _recency, others)
	var candidates := RouteAhead.candidates(graph, snapshot, player, heading, speed, _road_request)
	if van_due:
		_van_attempts += 1
	var searched := Time.get_ticks_usec()
	var spot := _select_spot(from, heading, false, Vector2.INF, kind, candidates, true)
	search_peak = maxi(search_peak, Time.get_ticks_usec() - searched)
	if spot.is_empty():
		if _kerb_kind(kind):
			_slide = (_slide + 1) % Pavement.SLIDES.size()
			if _slide > 0:
				return  # the same stretch a few metres on, next tick: a whole search is too long for one frame
		Exposure.no_room(&"crash_scenes", _exposure_family(kind))
		if request != null:  # the next of them may fit where this one doesn't
			var choices := request.kinds if kind in request.kinds else request.fallback
			choices.erase(kind)
			choices.append(kind)
			request.misses += 1
		_retry(van_due, _is_major(kind))
		if _is_major(kind) and not van_due and _next_kind[true] == kind:
			_major_misses += 1
			if _major_misses >= (WORKS_TRIES if kind == WORKS else MAJOR_TRIES):
				_major_misses = 0
				_no_room = _exposure_family(kind)
				_works_owed = _works_owed or kind == WORKS
				_next_kind[true] = ""
		if not van_due:
			# Most blocks have no spot for a scene, so the road ahead is read without gaps.
			_retry_at[_is_major(kind)] = _clock + RouteAhead.RETRY_SECONDS
			if not _is_major(kind):
				_next_kind[false] = _kind_without_a_lane(kind)
		return
	_start_exposure(kind)
	spot["prepared_from"] = from
	spot["leg_van"] = van_due
	spot["leg"] = _van_leg
	spot["kind"] = kind
	if request != null:
		spot["street_promise"] = request
	_pending = spot
	if van_due:
		_van_stage = VanStage.PREPARED
	_prepared_near = Rules.prepare_site("crash_scenes", spot["e"], spot["lay"]["mid"], _clock, _is_major(kind))
	Exposure.report(&"crash_scenes", _exposure_family(kind), _exposure_id, Exposure.Stage.PREPARED)


## How far up the road a place is looked for (m): through a lens past the clear stretch, which is longer
## than the usual search on High and up.
func _search_length() -> float:
	return maxf(RouteAhead.MAX_DISTANCE, traffic.lens_birth() + 50.0) if traffic.through_lens() else RouteAhead.MAX_DISTANCE


## Sets how far and how coarsely the road ahead is read. The samples are spread wider on a longer search, so
## it offers no more places than before and costs no more.
func _see_up_the_road(request: RouteAhead.Request, speed: float) -> void:
	request.reach = maxf(LENS_REACH, traffic.lens_birth() + 50.0) if traffic.through_lens() else 0.0
	request.limit = _search_length()
	request.sample = RouteAhead.SAMPLE_DISTANCE
	if traffic.through_lens():
		var end := minf(request.limit, maxf(request.arrival.y * speed, request.reach))
		request.sample = maxf(RouteAhead.SAMPLE_DISTANCE,
				(end - request.arrival.x * speed) / (RouteAhead.MAX_CANDIDATES - 1))


## The shown route, at least `reach` metres of it.
func _way(reach := 0.0) -> Dictionary:
	return guide.route_snapshot(maxf(reach, _search_length())) if guide != null else {}


func _stale_route(spot: Dictionary) -> bool:
	return int(spot.get("route_revision", 0)) != 0 and (guide == null \
			or not guide.route_snapshot_valid(spot["route_generation"], spot["route_revision"]))


## The way changed after the scene was put there and doesn't pass it any more. A target that moves, or a turn
## missed, measures the same street again: a scene still on it stays, and belongs to the new route. So does one
## while the new way is still being measured or the target is gone: age and distance end it. One where the new
## target is goes.
func _off_route(placed_scene: Dictionary) -> bool:
	if not _stale_route(placed_scene):
		return false
	var snapshot := _way()
	if snapshot.is_empty():
		return false
	var mid: Vector2 = placed_scene["mid"]
	var goal: Vector2 = guide.hud.markers.destination
	if mid.distance_to(goal) < ENTRANCE_CLEAR or not _off_entrances(Vector3(mid.x, 0.0, mid.y)):
		return true
	var points: PackedVector2Array = snapshot["points"]
	for i in points.size() - 1:
		if Geometry2D.get_closest_point_to_segment(mid, points[i], points[i + 1]).distance_to(mid) <= ON_ROUTE:
			placed_scene["route_generation"] = snapshot["generation"]
			placed_scene["route_revision"] = snapshot["revision"]
			return false
	return true


func _retry(van: bool, major := true) -> void:
	var delay := _rng.randf_range(UNSEEN_RETRY.x, UNSEEN_RETRY.y)
	if van:
		var exhausted := _van_attempts >= VAN_ATTEMPTS
		_van_stage = VanStage.ENDED if exhausted else VanStage.ELIGIBLE
		_van_wait = INF if exhausted else delay
	else:
		_retry_at[major] = _clock + delay
		if not major:
			# The bump needs a pavement for its people, the van does not: draw again.
			_next_kind[false] = ""


func _cancel_prepared() -> void:
	if _pending.is_empty():
		return
	if _pending["kind"] == WORKS:
		_works.clear()
	var leg_van: bool = _pending["leg_van"]
	_finish_exposure(_pending["kind"])
	if not leg_van or (_van_stage == VanStage.PREPARED and int(_pending["leg"]) == _van_leg):
		_retry(leg_van, _is_major(_pending["kind"]))
	_pending = {}
	_prepared_near = {}


static func _kerb_kind(kind: String) -> bool:
	return kind in Pavement.KINDS or not Skits.entry(kind).is_empty()


static func _is_major(kind: String) -> bool:
	return kind != "delivery" and kind != "minor_crash" and not _kerb_kind(kind)


static func scene_span(kind: String) -> float:
	if kind == WORKS:
		return WORKS_SPAN
	if kind == "minor_crash" or kind == "delivery":
		return MINOR_SPAN
	var room := Skits.room(kind)
	if room != Vector2.ZERO:
		return room.x
	return Pavement.room_for(kind).x * 2.0 if kind in Pavement.KINDS else float(SPANS.get(kind, SPAN))


## A spot for a scene: an edge of a main or secondary road (class 0-1) with 2+ lanes, not on a
## bridge or in a tunnel, long enough for the scene and END_ROOM at both ends, crossing a point
## AHEAD m from `from` towards `heading` (± SPREAD; anywhere round a still player): {e, lane, s0}
## (the scene's rear end at s0, its front at s0 + SPAN), or {} after `tries` misses. Static: the
## check runs it on the real lane graph.
static func pick_spot(g: LaneGraph, from: Vector2, heading: Vector2, rng: RandomNumberGenerator, tries := 24) -> Dictionary:
	for k in tries:
		var ang := rng.randf_range(-SPREAD, SPREAD) if heading != Vector2.ZERO else rng.randf_range(-PI, PI)
		var dir := (heading if heading != Vector2.ZERO else Vector2.UP).rotated(ang)
		var q := from + dir * rng.randf_range(AHEAD.x, AHEAD.y)
		var edges: PackedInt32Array = g.grid.get(LaneGraph.cell_key(q), PackedInt32Array())
		if edges.is_empty():
			continue
		# Every edge through the cell, from a random one on: the first that fits.
		var e := -1
		var k0 := rng.randi() % edges.size()
		for j in edges.size():
			if fits(g, edges[(k0 + j) % edges.size()]):
				e = edges[(k0 + j) % edges.size()]
				break
		if e < 0:
			continue
		var lo := g.e_s0[e] + END_ROOM
		var hi := g.e_s1[e] - END_ROOM - SPAN
		var s0 := clampf(g.project(e, q) - SPAN * 0.5, lo, hi)
		# The whole scene stays off the map's edge (lane_graph.gd `in_play`).
		if not g.in_play(g.point_at(e, s0)) or not g.in_play(g.point_at(e, s0 + SPAN)):
			continue
		return {"e": e, "lane": g.e_lanes[e] - 1, "s0": s0}
	return {}


## Edge e can hold a scene (pick_spot's rules).
static func fits(g: LaneGraph, e: int, span := SPAN, room := END_ROOM) -> bool:
	if g.e_class[e] > 1 or g.e_lanes[e] < 2 or g.e_tn[e] >= 0 or g.e_dk[e] >= 0 or g.e_bridge[e] != 0:
		return false
	return g.e_s1[e] - g.e_s0[e] >= span + 2.0 * room


## The scene's pieces at spot {e, lane, s0}: [what, position, yaw] for the four vehicles (what:
## "police", "hitter", "hit", "ambulance"; position on the road at s's height) and the people's
## [position (y 0: the caller puts it on the ground), yaw]. Static: the check reads it. `kind`
## "taxi": the taxi check's two vehicles ("police", "taxi") and its five people.
static func layout(g: LaneGraph, spot: Dictionary, kind := "crash") -> Dictionary:
	if kind in ["taxi", CAUGHT]:
		return taxi_layout(g, spot)
	if kind == "tow":
		return tow_layout(g, spot)
	if kind == "delivery":
		return delivery_layout(g, spot)
	if kind == "sober":
		return sober_layout(g, spot)
	if kind == "minor_crash":
		return minor_layout(g, spot)
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, lane)
	var cars: Array = []
	var last: Array = ["tow", AT_WRECK_TOW, 0.0, 0.0] if kind == "crash_tow" else ["ambulance", AT_AMBULANCE, 0.0, 0.35]
	for row: Array in [["police", AT_POLICE, 0.0, 0.0], ["hitter", AT_HITTER, HITTER_TURN, HITTER_OFF],
			["hit", AT_HIT, HIT_TURN, HIT_OFF], last]:
		var s: float = s0 + float(row[1])
		var p := g.point_at(e, s, lo + float(row[3]))
		var d := g.direction(e, s)
		cars.append([row[0], Vector3(p.x, g.height(e, s), p.y), atan2(-d.x, -d.y) + float(row[2])])
	# The people: the drivers face to face by the kerb between the wrecks, the officer by the
	# police car, the paramedic between the car that was hit and the ambulance, the onlookers on
	# the footway, turned to the road.
	var kerb := lo + g.e_lw[e] * 0.5
	var mid := s0 + (AT_HITTER + AT_HIT) * 0.5
	var driver_gap := ARGUMENT_ALONG if kind == "crash" else 0.7
	var driver_side := kerb + (1.33 if kind == "crash" else 0.5)
	var stagger := ARGUMENT_ACROSS if kind == "crash" else 0.0
	var people: Array = []
	for row: Array in [[mid - driver_gap, driver_side + stagger, 1.0], [mid + driver_gap, driver_side - stagger, -1.0],
			[s0 + AT_POLICE + 1.2, kerb + 0.7, 1.0],
			[s0 + AT_AMBULANCE - 4.1, lo + 0.6, -1.0], [s0 + AT_HITTER - 1.0, kerb + 2.4, 0.0],
			[mid + 1.4, kerb + 2.6, 0.0], [s0 + AT_HIT + 3.2, kerb + 2.3, 0.0]]:
		var s: float = row[0]
		var p := g.point_at(e, s, float(row[1]))
		var d := g.direction(e, s)
		var face := d * float(row[2]) if float(row[2]) != 0.0 else Vector2(d.y, -d.x)
		people.append([Vector3(p.x, 0.0, p.y), atan2(-face.x, -face.y)])
	var m := g.point_at(e, s0 + SPAN * 0.5, lo)
	return {"cars": cars, "people": people, "mid": m}


## The taxi check at spot {e, lane, s0}: the patrol car behind the taxi in the kerb lane, both
## straight (a pull-over, not a crash), the taxi a little towards the kerb. The officer stands at
## the taxi's driver window (the lane's traffic side, inside the lane: the queue goes round the
## whole scene), the second officer by the patrol car's kerb side, the driver out on the kerb by
## the taxi's front, the passenger and an onlooker on the footway.
static func taxi_layout(g: LaneGraph, spot: Dictionary) -> Dictionary:
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, lane)
	var cars: Array = []
	for row: Array in [["police", AT_TAXI_POLICE, 0.0], ["taxi", AT_TAXI, 0.3]]:
		var s: float = s0 + float(row[1])
		var p := g.point_at(e, s, lo + float(row[2]))
		var d := g.direction(e, s)
		cars.append([row[0], Vector3(p.x, g.height(e, s), p.y), atan2(-d.x, -d.y)])
	var kerb := lo + g.e_lw[e] * 0.5
	var people: Array = []
	# [s, metres right of the centreline, facing: 1 along, -1 back, 0 the road, 2 the kerb].
	for row: Array in [[s0 + AT_TAXI - 0.6, lo - 1.25, 2.0], [s0 + AT_TAXI_POLICE + 1.0, kerb + 0.6, 0.0],
			[s0 + AT_TAXI + 2.9, kerb + 0.5, -1.0], [s0 + AT_TAXI + 0.4, kerb + 2.3, 0.0],
			[s0 + AT_TAXI_POLICE - 1.5, kerb + 2.6, 0.0]]:
		var s: float = row[0]
		var p := g.point_at(e, s, float(row[1]))
		var d := g.direction(e, s)
		var face: Vector2
		match int(row[2]):
			1, -1:
				face = d * float(row[2])
			2:
				face = Vector2(-d.y, d.x)
			_:
				face = Vector2(d.y, -d.x)
		people.append([Vector3(p.x, 0.0, p.y), atan2(-face.x, -face.y)])
	var m := g.point_at(e, s0 + (AT_TAXI_POLICE + AT_TAXI) * 0.5, lo)
	return {"cars": cars, "people": people, "mid": m}


## The Odholowanie at spot {e, lane, s0}: the abandoned car half on the footway, the laweta
## ahead of it in the kerb lane on the lane's line (so it pulls straight out). The operator stands
## by the ramp tips on the traffic side, the guard on the footway by the car with the ticket, the
## owner running back along the footway from behind, an onlooker ahead.
static func tow_layout(g: LaneGraph, spot: Dictionary) -> Dictionary:
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, lane)
	var kerb := lo + g.e_lw[e] * 0.5
	var cars: Array = []
	var cs := s0 + AT_TOW_CAR
	var cp := g.point_at(e, cs, kerb + TOW_CAR_SIDE)
	var cd := g.direction(e, cs)
	cars.append(["car", Vector3(cp.x, g.height(e, cs) + TOW_CAR_UP, cp.y), atan2(-cd.x, -cd.y) + TOW_CAR_TURN])
	var ts := s0 + AT_TOW
	var tp := g.point_at(e, ts, lo)
	var td := g.direction(e, ts)
	cars.append(["tow", Vector3(tp.x, g.height(e, ts), tp.y), atan2(-td.x, -td.y)])
	var people: Array = []
	# [s, metres right of the centreline, facing: 1 along, -1 back, 0 the road, 2 the kerb].
	for row: Array in [[ts - 4.4, lo - 1.3, 2.0], [cs + 0.6, kerb + 1.7, 0.0], [cs - 5.5, kerb + 2.0, 1.0],
			[ts + 1.5, kerb + 2.6, 0.0]]:
		var s: float = row[0]
		var p := g.point_at(e, s, float(row[1]))
		var d := g.direction(e, s)
		var face: Vector2
		match int(row[2]):
			1, -1:
				face = d * float(row[2])
			2:
				face = Vector2(-d.y, d.x)
			_:
				face = Vector2(d.y, -d.x)
		people.append([Vector3(p.x, 0.0, p.y), atan2(-face.x, -face.y)])
	var m := g.point_at(e, s0 + (AT_TOW_CAR + AT_TOW) * 0.5, lo)
	return {"cars": cars, "people": people, "mid": m}


## The hour `h` (0-24) is the sobriety checks' (SOBER_HOURS, over midnight).
static func is_night(h: float) -> bool:
	return h >= SOBER_HOURS.x or h < SOBER_HOURS.y


## People at [s, metres right of the centreline, facing: 1 along, -1 back, 0 the road, 2 the kerb]
## on edge e: [position (y 0), yaw] each.
static func _stand(g: LaneGraph, e: int, rows: Array) -> Array:
	var people: Array = []
	for row: Array in rows:
		var s: float = row[0]
		var p := g.point_at(e, s, float(row[1]))
		var d := g.direction(e, s)
		var face: Vector2
		match int(row[2]):
			1, -1:
				face = d * float(row[2])
			2:
				face = Vector2(-d.y, d.x)
			_:
				face = Vector2(d.y, -d.x)
		people.append([Vector3(p.x, 0.0, p.y), atan2(-face.x, -face.y)])
	return people


## Two compact pooled cars meet at the bumpers. Figure yaw is aimed at the contact.
static func minor_layout(g: LaneGraph, spot: Dictionary) -> Dictionary:
	var e: int = spot["e"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, spot["lane"])
	var cars: Array = []
	for row: Array in [["hitter", AT_MINOR_REAR, -0.09, -0.08], ["hit", AT_MINOR_FRONT, 0.09, 0.08]]:
		var s: float = s0 + float(row[1])
		var p := g.point_at(e, s, lo + float(row[3]))
		var d := g.direction(e, s)
		cars.append([row[0], Vector3(p.x, g.height(e, s), p.y), atan2(-d.x, -d.y) + float(row[2])])
	var mid := g.point_at(e, s0 + MINOR_SPAN * 0.5, lo)
	var kerb := lo + g.e_lw[e] * 0.5
	var side := kerb + 1.48
	var people := _stand(g, e, [[s0 + 7.5 - ARGUMENT_ALONG, side + ARGUMENT_ACROSS, 1],
			[s0 + 7.5 + ARGUMENT_ALONG, side - ARGUMENT_ACROSS, -1], [s0 + 10.8, kerb + 1.65, 0]])
	return {"cars": cars, "people": people, "mid": mid}


## The dostawczak at spot {e, lane, s0}: the van in the kerb lane, a little towards the kerb; the
## courier at its back doors on the kerb side, turned to the footway, the customer on the footway.
static func delivery_layout(g: LaneGraph, spot: Dictionary) -> Dictionary:
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, lane)
	var s := s0 + AT_VAN
	var p := g.point_at(e, s, lo + 0.3)
	var d := g.direction(e, s)
	var kerb := lo + g.e_lw[e] * 0.5
	var people := _stand(g, e, [[s - 3.4, kerb - 0.1, 2.0], [s - 3.1, kerb + 1.6, 0.0]])
	return {"cars": [["van", Vector3(p.x, g.height(e, s), p.y), atan2(-d.x, -d.y)]], "people": people,
			"mid": g.point_at(e, s, lo)}


## The sobriety check at spot {e, lane, s0}: the checked car pulled in behind the patrol car in the
## kerb lane, both straight; the officer with the breathalyser at the car's driver window (the
## lane's traffic side), the one waving cars in at the lane's traffic edge behind it, facing the
## traffic. `wave` is where the waving officer stands (the rules' mark).
static func sober_layout(g: LaneGraph, spot: Dictionary) -> Dictionary:
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var lo := g.lane_offset(e, lane)
	var cars: Array = []
	for row: Array in [["checked", AT_SOBER_CAR, 0.3], ["police", AT_SOBER_POLICE, 0.2]]:
		var s: float = s0 + float(row[1])
		var p := g.point_at(e, s, lo + float(row[2]))
		var d := g.direction(e, s)
		cars.append([row[0], Vector3(p.x, g.height(e, s), p.y), atan2(-d.x, -d.y)])
	var people := _stand(g, e, [[s0 + AT_SOBER_CAR - 0.5, lo - 1.25, 2.0], [s0 + AT_SOBER_WAVE, lo - 0.9, -1.0]])
	var w := g.point_at(e, s0 + AT_SOBER_WAVE, lo - 0.9)
	return {"cars": cars, "people": people, "mid": g.point_at(e, s0 + AT_SOBER_CAR, lo), "wave": w}


## The scene beside the kerb, every frame. Its first words after the turn come at once.
func _pavement_step(dt: float) -> void:
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false]
	var player: Vector3 = v[0]
	var before := pavement.beat
	_unplayed += dt
	if _unplayed < LOOK_EVERY and not _near_view:
		return  # nobody can see it: a few poses a second will do
	dt = _unplayed
	_unplayed = 0.0
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = LOOK_EVERY
		_near_view = traffic.on_screen(pavement.lead(), VIEW_ROOM)
		_in_sight = _near_view and not bool(v[2]) and _lead_visible(player)
	pavement.street_view = traffic.through_lens()
	pavement.animate(dt, player, float(v[1]) / 3.6, _in_sight)
	for i in scene["people"].size():
		scene["people"][i][0] = pavement.figure(i)
	if pavement.beat != before and pavement.beat == Pavement.Beat.AFTER:
		scene["talk"] = 0.0
		scene["turn"] = 0
		_log("%s: the turn" % scene["kind"])


enum SkitBeat { SETUP, ACT, HOLD, HUSHED }


## Readability is sampled independently of placement. Advance only a single clip and hold the
## last pose, including during a hush. The cars stay parked until the footprint can clear unseen.
func _skit_step(dt: float) -> void:
	if _quiet():
		_hush_skit()
	var beat: int = scene["skit_beat"]
	if beat == SkitBeat.HUSHED:
		return
	_unplayed += dt
	var every := Skits.POSE_STEP if _near_view else LOOK_EVERY
	if _unplayed < every:
		return
	dt = minf(_unplayed, 0.25)
	_unplayed = 0.0
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false]
	var player: Vector3 = v[0]
	var lead := skits.lead()
	var dist := player.distance_to(lead)
	var speed := float(v[1]) / 3.6
	_look_t -= dt
	var look_due := _look_t <= 0.0
	if look_due:
		_look_t = LOOK_EVERY
		_near_view = dist <= Skits.READ_REACH + 10.0 and traffic.on_screen(lead, VIEW_ROOM)
		_in_sight = _near_view and not bool(v[2]) and dist <= Skits.READ_REACH \
				and traffic.moment_visible(lead, player.y) \
				and (not pavement.sees.is_valid() or bool(pavement.sees.call(lead, player)))
	if bool(v[2]) or dist > Skits.READ_REACH:
		_in_sight = false
	var player_ahead := Vector2(lead.x - player.x, lead.z - player.z).dot(_heading)
	if beat == SkitBeat.SETUP and look_due and _in_sight and player_ahead >= -1.0 \
			and dist <= clampf(speed * 3.0, Skits.COMING_UP, 48.0) and Rules.room_for(false, _recency, Rules.ask(peers)):
		beat = SkitBeat.ACT
		scene["skit_beat"] = beat
		_recency.reset_action()
		skits.cast.play(Skits.Cast.Clip.ACT)
		_log("%s: the act (%s), %.0f m away" % [scene["kind"], skits.ending["id"], dist])
	if dist < 18.0 and not bool(v[2]):
		skits.cast.dodge(player, _heading * speed)
	if beat == SkitBeat.HOLD and _in_sight:
		skits.cast.face_at = player
	skits.cast.pose(dt)
	_observe(_action_visible(player, bool(v[2])), dt)
	var clock := skits.cast.clock
	if (beat == SkitBeat.ACT or beat == SkitBeat.HOLD) and not scene["skit_spoke"]:
		var cue: Array = skits.ending["talk"][0]
		if clock >= float(cue[0]) and _in_sight and float(v[1]) >= Messages.STOP_KMH \
				and player_ahead >= Skits.SPEECH_NEAR and player_ahead <= Skits.SPEECH_FAR:
			skits.say(dialogue, cue[1], cue[2])
			scene["skit_spoke"] = true
	if beat != SkitBeat.ACT:
		return
	skits.move_cars(traffic, scene["drivers"])
	if clock >= float(skits.cast.spec["payoff"]) and not scene.has("skit_payoff"):
		scene["skit_payoff"] = true
		_exposure(Exposure.Stage.ACTION, skits.ending["id"])
	if clock >= skits.cast.length():
		scene["skit_beat"] = SkitBeat.HOLD


func _hush_skit() -> void:
	if scene["skit_beat"] != SkitBeat.HUSHED:
		scene["skit_beat"] = SkitBeat.HUSHED
		scene["life"] = 0.0
		_in_sight = false
		skits.hush(dialogue)


## Both drivers face across the gap between their marks, even on a bend or a stepped footway.
func _start_argument() -> void:
	var people: Array = scene["people"]
	var bases: Array[Vector3] = [people[0][0], people[1][0]]
	var axis := bases[1] - bases[0]
	axis.y = 0.0
	var gap := axis.length()
	var cast := people_of(scene["kind"])
	scene["argument"] = {"bases": bases, "at": bases.duplicate(), "axis": axis.normalized(),
			"hug_step": clampf(gap * 0.5 - 0.19, 0.0, 0.93), "clothes": [_scene_clothes(cast[0]), _scene_clothes(cast[1])],
			"middle": (bases[0] + bases[1]) * 0.5, "time": 0.0, "tick": 0.0, "look": 0.0,
			"seen": false, "hug": _rng.randf() < 1.0 / 3.0}
	_pose_argument(scene["argument"])


## Spend the beat only with the drivers in the picture. Check the roofs on the pavement view clock.
func _argument_step(dt: float) -> void:
	var argument: Dictionary = scene["argument"]
	if float(argument["time"]) >= ARGUMENT_END:
		return
	argument["tick"] = float(argument["tick"]) + dt
	if float(argument["tick"]) + 0.0001 < ARGUMENT_TICK:
		return
	var elapsed := float(argument["tick"])
	argument["tick"] = 0.0
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false]
	var player: Vector3 = v[0]
	var middle: Vector3 = argument["middle"]
	if bool(v[2]) or player.distance_squared_to(middle) > ARGUMENT_REACH * ARGUMENT_REACH \
			or not traffic.moment_visible(middle, player.y):
		argument["look"] = 0.0
		return
	argument["look"] = float(argument["look"]) - elapsed
	if float(argument["look"]) <= 0.0:
		argument["look"] = LOOK_EVERY
		argument["seen"] = not pavement.sees.is_valid() or bool(pavement.sees.call(middle, player))
	if bool(argument["seen"]):
		argument["time"] = minf(ARGUMENT_END, float(argument["time"]) + elapsed)
		_pose_argument(argument)


## Step in, throw both arms up, jump, freeze, turn away, then turn back. The hug closes the last gap.
func _pose_argument(argument: Dictionary) -> void:
	var t: float = argument["time"]
	var step_in := ARGUMENT_STEP * smoothstep(0.0, 0.42, t)
	var hop := 0.0
	var turn := 0.0
	var pose := -1 if t > 0.0 and t < 0.42 else Pedestrians.POSE_STILL
	if t >= 0.42 and t < 1.42:
		pose = Pedestrians.POSE_LEAP
		hop = 0.4 * sin(PI * clampf((t - 0.52) / 0.56, 0.0, 1.0))
	elif t >= 1.42:
		turn = PI * (smoothstep(1.42, 1.72, t) - smoothstep(2.04, 2.34, t))
		if bool(argument["hug"]) and t >= 2.34:
			step_in = lerpf(ARGUMENT_STEP, float(argument["hug_step"]), smoothstep(2.34, 2.56, t))
			pose = Pedestrians.POSE_LEAP
		else:
			step_in *= 1.0 - 0.55 * smoothstep(1.42, 1.72, t)
	var axis: Vector3 = argument["axis"]
	var clothes: Array = argument["clothes"]
	for i in 2:
		var face := axis if i == 0 else -axis
		var base: Vector3 = argument["bases"][i]
		var at := base + face * step_in + Vector3.UP * hop
		var outfit: float = clothes[i][1]
		argument["at"][i] = at
		walkers.set_scene(i, at, atan2(-face.x, -face.z) + turn, clothes[i][0],
				outfit if pose < 0 else Pedestrians.pose_alpha(outfit, pose))


## Where the abandoned car is on its way onto the laweta at `tow` (its position and yaw), `f`
## from 0 (still at the kerb, `start`, `start_yaw`) to 1 (on the platform, as the loaded shape
## draws it): a slide in line behind the ramp tips, up to the platform's end, along it. Static:
## the check follows it.
static func load_path(start: Vector3, start_yaw: float, tow: Vector3, tow_yaw: float, f: float) -> Array:
	var b := Basis(Vector3.UP, tow_yaw)
	var foot := tow + b * TOW_FOOT
	var lip := tow + b * TOW_LIP
	var on := tow + b * Models.TOW_LOAD_AT
	f = clampf(f, 0.0, 1.0)
	if f < 0.3:
		var k := smoothstep(0.0, 1.0, f / 0.3)
		return [start.lerp(foot, k), lerp_angle(start_yaw, tow_yaw, k)]
	if f < 0.65:
		return [foot.lerp(lip, (f - 0.3) / 0.35), tow_yaw]
	return [lip.lerp(on, smoothstep(0.0, 1.0, (f - 0.65) / 0.35)), tow_yaw]


## The speaking tag also selects the outfit. A scene can supply its own shirt colour.
static func _scene_clothes(row: Array) -> Array:
	var style := ScenePeople.role(row[0])
	return [Color(str(row[1])), ScenePeople.outfit(style, float(row[2]))]


## The people of a scene of `kind` ("crash", "crash_tow", "taxi" or "tow"); at a crash_tow the
## laweta's operator stands in the paramedic's place.
static func people_of(kind: String) -> Array:
	match kind:
		"taxi":
			return TAXI_PEOPLE
		CAUGHT:
			return CAUGHT_PEOPLE
		"tow":
			return TOW_PEOPLE
		"delivery":
			return DELIVERY_PEOPLE
		"minor_crash":
			return MINOR_PEOPLE
		"sober":
			return SOBER_PEOPLE
		"parcels", "scooter_stop", "clamp", "dog", "tills", "dig", "manhole":
			return Pavement.CAST[kind]["people"]
		"crash_tow":
			var out := PEOPLE.duplicate()
			out[3] = TOW_PEOPLE[0]
			return out
	return PEOPLE


## A forced scene's kind, from all of them (`place`).
func _pick_kind() -> String:
	if works_share > 0.0 and _rng.randf() < works_share:
		return WORKS
	var r := _rng.randf()
	var delivery_end := taxi_share + tow_share + delivery_share
	var kind := "taxi" if r < taxi_share else "tow" if r < taxi_share + tow_share else \
			"delivery" if r < delivery_end else "minor_crash" if r < delivery_end + minor_share else "crash"
	if kind == "crash" and _rng.randf() < wreck_tow_share:
		kind = "crash_tow"
	if sobers == 0 and is_night(float(hour.call()) if hour.is_valid() else 12.0) and _rng.randf() < sober_share:
		kind = "sober"
	return kind


## road_life.gd's pursuit went past the player (street_pursuit.gd `seen`): the next big scene is its end.
func caught_paint(paint: Color) -> void:
	_caught_paint = paint
	_caught_until = _clock + CAUGHT_LIFE


## The kind of this size that waits for a spot: drawn by the shares among the kinds the player has not
## just seen, kept until one is seen. "" while they all rest.
func _due_kind(major: bool) -> String:
	if not major and not _promises.is_empty():
		var open := _small_shares()
		while not _promises.is_empty():
			var request := _active_promise()
			var any_open := false
			for kind: String in request.kinds + request.fallback:
				if float(open.get(kind, 0.0)) > 0.0:
					any_open = true
					if _recency.rested(_exposure_family(kind)):
						return kind
			if any_open and not request.fallback.is_empty():
				return ""  # the mission can wait for one of its families to rest
			_resolve_promise(request)
	if major and _clock < _caught_until and _recency.rested(_exposure_family(CAUGHT)):
		return CAUGHT
	# Works hold the one place for a scene for minutes, so none start while a promised scene is still to come.
	if major and not _promises.is_empty() and _next_kind[true] == WORKS:
		_works_owed = true
		_next_kind[true] = ""
	if major and _works_owed and _promises.is_empty() and works_share > 0.0 and _recency.rested(_exposure_family(WORKS)):
		_works_turn = not _works_turn
		if _works_turn:
			return WORKS
	var queued: String = _next_kind[major]
	if not queued.is_empty():
		var now := float(hour.call()) if hour.is_valid() else 12.0
		if Skits.entry(queued).is_empty() and (major or float(_small_shares().get(queued, 0.0)) > 0.0):
			return queued
		if not Skits.entry(queued).is_empty() and skits.enabled(queued) and Skits.open(queued, now):
			return queued
		_next_kind[major] = ""
	# The night's first sobriety check has its chance before the draw (a test run with works alone skips it).
	if major and works_share < 1.0 and _no_room != _exposure_family("sober") and sobers == 0 \
			and is_night(float(hour.call()) if hour.is_valid() else 12.0) and _rng.randf() < sober_share:
		_no_room = ""
		_major_misses = 0
		_next_kind[true] = "sober"
		return "sober"
	var shares := _small_shares()
	if major:
		var crash_share := maxf(0.0, 1.0 - taxi_share - tow_share - delivery_share - minor_share)
		var other := maxf(0.001, taxi_share + tow_share + crash_share)
		var share := (1.0 - works_share) / other
		shares = {"taxi": taxi_share * share, "tow": tow_share * share, "crash": crash_share * share, WORKS: works_share}
		for kind: String in shares:
			if _exposure_family(kind) == _no_room or (kind == WORKS and (_works_owed or not _promises.is_empty())):
				shares[kind] = 0.0
		_no_room = ""
		_major_misses = 0
	var picked := _draw_family(shares, shares.keys())
	if picked == "crash" and _rng.randf() < wreck_tow_share:
		picked = "crash_tow"
	if not major:
		_beside.assign(Pavement.KINDS)
	_next_kind[major] = picked
	return picked


## One ticket weight per rested family. Any variants (such as the wreck with a tow) are drawn later.
func _draw_family(shares: Dictionary, kinds: Array) -> String:
	var eligible := {}
	var total := 0.0
	for kind: String in kinds:
		var weight: float = shares[kind]
		if weight > 0.0 and _recency.rested(_exposure_family(kind)):
			eligible[kind] = weight
			total += weight
	if eligible.is_empty():
		return ""
	var roll := _rng.randf() * total
	var picked := ""
	for kind: String in eligible:
		picked = kind
		roll -= eligible[kind]
		if roll < 0.0:
			break
	return picked


## The street had no room for the small kind `tried`. After one that needs a second lane the kinds beside the
## kerb are next, in a drawn order, so a side street doesn't wait for the draw; after the last, "": draw again.
func _kind_without_a_lane(tried: String) -> String:
	var shares := _small_shares()
	if tried not in Pavement.KINDS:
		_beside.assign(Pavement.KINDS)
	_beside.erase(tried)
	return _draw_family(shares, _beside)


func _small_shares() -> Dictionary:
	var shares := {"delivery": delivery_share, "minor_crash": minor_share, "parcels": parcels_share,
			"scooter_stop": scooter_stop_share, "clamp": clamp_share,
			"dog": dog_share, "tills": tills_share, "dig": dig_share * WORKS_WEIGHT,
			"manhole": manhole_share * WORKS_WEIGHT}
	var now := float(hour.call()) if hour.is_valid() else 12.0
	for kind: String in Pavement.KINDS:
		if not Pavement.open(kind, now) or not pavement.usable() or (_parcels_alone and kind != "parcels"):
			shares[kind] = 0.0
	if pavement.usable() and not _parcels_alone:
		for kind: String in Skits.catalog()["kinds"]:
			if skits.enabled(kind) and Skits.open(kind, now):
				shares[kind] = Skits.weight(kind)
	return shares


func _kerb_open(kind: String) -> bool:
	return float(_small_shares()[kind]) > 0.0


func _start_exposure(kind: String) -> void:
	_exposure_id += 1
	var moment := Exposure.Moment.MAJOR if _is_major(kind) else Exposure.Moment.SMALL
	Exposure.report(&"crash_scenes", _exposure_family(kind), _exposure_id, Exposure.Stage.ELIGIBLE,
			null, false, "", moment)


func _finish_exposure(kind: String) -> void:
	Exposure.report(&"crash_scenes", _exposure_family(kind), _exposure_id, Exposure.Stage.CLEARED)


## Makes a forced scene near or at a specified fixture position. Automatic placement uses
## _schedule, which prepares and revalidates its site before materializing a scene.
func place(from: Vector2, heading: Vector2, near: bool, at := Vector2.INF, kind := "") -> bool:
	if not scene.is_empty() or not _pending.is_empty():
		return false
	if kind.is_empty():
		kind = _pick_kind()
	if kind == WORKS and not _works_ready:
		_works_test = [from, heading, at]
		_start_works()
		return false
	for other: Dictionary in Rules.ask(peers):
		if _is_major(kind) and (bool(other["major_active"]) or not other["prepared_near"].is_empty()):
			return false
	_start_exposure(kind)
	var spot := _select_spot(from, heading, near, at, kind, [], false)
	if spot.is_empty():
		_finish_exposure(kind)
		return false
	var request := _active_promise()
	if request != null and request.matches(kind):
		spot["street_promise"] = request
	Exposure.report(&"crash_scenes", _exposure_family(kind), _exposure_id, Exposure.Stage.PREPARED)
	if kind == WORKS:
		spot.merge({"prepared_from": from, "leg_van": false, "leg": 0, "kind": kind})
		_pending = spot
		_prepared_near = Rules.prepare_site("crash_scenes", spot["e"], spot["lay"]["mid"], _clock, true)
		return false
	return _place_prepared(spot, from, kind)


func _select_spot(from: Vector2, heading: Vector2, near: bool, at: Vector2, kind: String,
		candidates: Array, use_ahead: bool) -> Dictionary:
	if kind == WORKS:
		return _works_spot(from, heading, at, candidates, use_ahead)
	if _kerb_kind(kind):
		return _pavement_spot(kind, from, heading, near, at, candidates, use_ahead)
	var span := scene_span(kind)
	for i in (candidates.size() if use_ahead else 1):
		var spot := {}
		if use_ahead:
			var candidate: Dictionary = candidates[i]
			spot = {"e": candidate["edge"], "lane": candidate["lane"], "s0": candidate["s"] - span * 0.5,
					"route_generation": candidate["route_generation"], "route_revision": candidate["route_revision"]}
		elif at.is_finite():
			spot = _spot_at(at, kind)
		else:
			spot = _near_spot(from, heading, kind)
		if spot.is_empty():
			continue
		spot["span"] = span
		var e: int = spot["e"]
		var lane: int = spot["lane"]
		var s0: float = spot["s0"]
		if kind == "minor_crash" and graph.e_lw[e] < MINOR_LANE_WIDTH:
			continue
		if not graph.lane_available_for(e, lane, LaneGraph.VehicleClass.ORDINARY) \
				or not graph.lateral_move_allowed(e, lane, lane - 1, s0 - 15.0, s0 + span) or not _spot_free(spot):
			continue
		var lay := layout(graph, spot, kind)
		if kind == "minor_crash" and not _minor_pavement(spot, lay):
			continue
		if near or _hidden(lay):
			spot["lay"] = lay
			return spot
	return {}


## Automatic placements use the route's candidates. The test flags only supply a starting point.
func _works_spot(from: Vector2, heading: Vector2, at: Vector2, candidates: Array, use_ahead: bool) -> Dictionary:
	if not use_ahead:
		var spot := _spot_at(at, WORKS) if at.is_finite() else _near_spot(from, heading, WORKS)
		if spot.is_empty():
			return {}
		candidates = [{"edge": spot["e"], "s": float(spot["s0"]) + WORKS_SPAN * 0.5,
				"route_generation": 0, "route_revision": 0}]
	for candidate: Dictionary in candidates:
		var e: int = candidate["edge"]
		var length := _rng.randf_range(32.0, 40.0)
		var middle: float = candidate["s"]
		var lay: Dictionary = _works.find(e, middle - length * 0.5, length)
		if lay.is_empty():
			lay = _works.find(e, middle - 16.0)
		if not lay.is_empty() and _hidden(lay) and _works.prepare(lay, _rng.randi()):
			return {"lay": lay, "e": e, "lane": lay["lane"], "s0": lay["s0"], "span": lay["span"],
					"route_generation": candidate["route_generation"], "route_revision": candidate["route_revision"]}
	return {}


## A place beside the kerb: on the way ahead, or for a test by `at` (or the first one 30-90 m from `from`).
func _pavement_spot(kind: String, from: Vector2, heading: Vector2, near: bool, at: Vector2, candidates: Array, use_ahead: bool) -> Dictionary:
	var room := Skits.room(kind)
	var is_skit := room != Vector2.ZERO
	if is_skit and not skits.enabled(kind):
		return {}
	var span := scene_span(kind)
	var end_room := Pavement.END_ROOM + span * 0.5
	var tries: Array = candidates
	if not use_ahead:
		tries = []
		var ahead := heading if is_skit and heading != Vector2.ZERO else _heading
		var middle := at if at.is_finite() else from + (Vector2.UP if ahead == Vector2.ZERO else ahead) * 45.0
		for e in graph.e_a.size():
			if graph.e_dk[e] >= 0 or graph.e_tn[e] >= 0 or graph.e_bridge[e] != 0:
				continue
			var s := graph.project(e, middle)
			if s < graph.e_s0[e] + end_room or s > graph.e_s1[e] - end_room:
				continue
			for step_m: float in [0.0, 6.0, -6.0, 12.0, -12.0, 20.0, -20.0]:
				var d := graph.point_at(e, s + step_m).distance_to(middle)
				if d < 30.0 and s + step_m > graph.e_s0[e] + end_room and s + step_m < graph.e_s1[e] - end_room:
					tries.append({"edge": e, "s": s + step_m, "d": d})
		tries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["d"] < b["d"])
	var accept := Callable()
	var mirror := false
	var left_first := false
	if is_skit:
		mirror = skits.mirror(kind)
		left_first = skits.mirror(kind)
		accept = func(lay: Dictionary) -> bool:
			var spec := Skits.entry(kind)
			lay["height"] = spec["height"]
			lay["roof_overhang"] = spec.get("roof_overhang", 0.0)
			return _skit_off_entrances(lay) and (near or _hidden(lay))
	var started := Time.get_ticks_usec()
	var first := _skit_search_at if is_skit and use_ahead else 0
	for i in tries.size():
		if is_skit and use_ahead and i > 0 and Time.get_ticks_usec() - started >= 1500:
			break
		var at_i := (first + i) % tries.size()
		var candidate: Dictionary = tries[at_i]
		if is_skit and use_ahead:
			_skit_search_at = at_i + 1
		var e: int = candidate["edge"]
		# The road ahead is read in long steps and a tree stands every ten metres: `_slide` moves between them.
		var s := float(candidate["s"]) + (Pavement.SLIDES[_slide] if use_ahead else 0.0)
		if s < graph.e_s0[e] + end_room or s > graph.e_s1[e] - end_room:
			continue
		var lay := pavement.find(e, s, kind, room, left_first, is_skit and traffic.through_lens(), accept)
		if lay.is_empty():
			continue
		if not is_skit and (not (near or _hidden(lay)) or (use_ahead and not _off_entrances(lay["people"][0][0]))):
			continue
		return {"e": e, "lane": graph.e_lanes[e] - 1, "s0": s - span * 0.5, "span": span, "lay": lay,
				"mirror": mirror, "ending": skits.next_ending(kind) if is_skit else -1,
				"route_generation": candidate.get("route_generation", 0), "route_revision": candidate.get("route_revision", 0)}
	return {}


func _skit_off_entrances(lay: Dictionary) -> bool:
	if not entrance_near.is_valid():
		return true
	var room: Vector2 = lay["skit_room"]
	return not bool(entrance_near.call(lay["mid"], ENTRANCE_CLEAR + room.length() * 0.5 + float(lay.get("roof_overhang", 0.0))))


func _spot_free(spot: Dictionary) -> bool:
	var lay: Dictionary = spot.get("lay", {})
	if spot.get("kind") == WORKS:
		return _works.traffic_clear(lay)
	if lay.has("skit_room"):
		var now := float(hour.call()) if hour.is_valid() else 12.0
		return skits.enabled(spot["kind"]) and Skits.open(spot["kind"], now) and _skit_off_entrances(lay) \
				and pavement.is_free(lay, traffic.through_lens())
	if spot.get("kind", "") in Pavement.KINDS:
		return pavement.is_free(spot["lay"])
	var s0: float = spot["s0"]
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var end := s0 + float(spot["span"])
	return traffic.lane_free(e, lane, s0, end, 10.0) and traffic.lane_free(e, lane - 1, s0 - 10.0, end, 0.0)


## Move the figures along the kerb-side cross section to a verified surface.
func _minor_pavement(spot: Dictionary, lay: Dictionary) -> bool:
	if walkers == null:
		return false
	var e: int = spot["e"]
	var people: Array = lay["people"]
	var offsets := [0.0, -0.35, 0.5, -0.8, 1.0, -1.2, 1.5]
	for row: Array in people:
		var at: Vector3 = row[0]
		var p := Vector2(at.x, at.z)
		var axis := graph.direction(e, graph.project(e, p))
		var right := Vector2(-axis.y, axis.x)
		var found := false
		for offset: float in offsets:
			var q := p + right * offset
			if not walkers.on_footway(q, -0.2):
				continue
			row[0] = Vector3(q.x, 0.0, q.y)
			found = true
			break
		if not found:
			return false
	return true


func _hidden(lay: Dictionary) -> bool:
	if lay.has("lane_works"):
		return not _works.shown(lay, _works_shown)
	if lay.has("skit_room"):
		# As the other kinds: past the clear stretch of road it is a few pixels in the haze and may appear.
		var stage := Vector3(lay["mid"].x, 0.0, lay["mid"].y)
		stage.y = map.ground_height(stage.x, stage.z) if map != null else 0.0
		return traffic.beyond_sight(stage) or Skits.hidden(lay, traffic.cam, map)
	for c: Array in lay["cars"]:
		if _shown(c[1], 2.6):
			return false
	for row: Array in lay["people"]:
		var p: Vector3 = row[0]
		p.y = map.ground_height(p.x, p.z) if map != null else 0.0
		if _shown(p, 1.7):
			return false
	for p: Vector3 in lay.get("stands", []):
		if _shown(Vector3(p.x, map.ground_height(p.x, p.z), p.z), 2.6):
			return false
	return true


## In the picture, and not behind a house: from above the picture is all there is (a roof turns to glass there).
func _shown(p: Vector3, height: float) -> bool:
	if not traffic.birth_visible(p, height):
		return false
	if map == null or not traffic.through_lens():
		return true
	var eye: Vector3 = traffic.cam.global_position
	var top := p + Vector3.UP * height
	var side: Vector3 = traffic.cam.global_basis.x * HOUSE_COVERS
	for at: Vector3 in [top, top + side, top - side]:
		if not FollowCamera.screened(map, at, eye):
			return true
	return false


## The best graphics levels show more of the road clearly, so works start farther up there.
func _works_unseen() -> float:
	return maxf(WORKS_UNSEEN, traffic.lens_birth())


## The works read farther than a traffic car (`on_screen`'s LENS_SEEN): the whole row and the tall arm.
func _works_shown(p: Vector3, height: float) -> bool:
	if not traffic.on_screen(p, height, true):
		return false
	if map == null or not traffic.through_lens():
		return true
	if p.distance_to(traffic.cam.global_position) > _works_unseen():
		return false
	for up: float in [0.1, height * 0.5, height]:
		if not FollowCamera.screened(map, p + Vector3.UP * up, traffic.cam.global_position):
			return true
	return false


func _place_prepared(spot: Dictionary, from: Vector2, kind: String) -> bool:
	if kind == CAUGHT and not traffic.make_room_for_pasat():
		_finish_exposure(kind)
		return false
	var lay: Dictionary = spot["lay"]
	var works := kind == WORKS
	if works:
		if not _works.commit():
			_finish_exposure(kind)
			return false
		_works_owed = false
		lay = {"cars": [], "people": [], "mid": lay["mid"]}
	var e: int = spot["e"]
	var lane: int = spot["lane"]
	var s0: float = spot["s0"]
	var drivers: Array = []
	var important: Array = []
	var is_skit := lay.has("skit_room")
	if is_skit:
		drivers = skits.acquire(kind, spot["ending"], lay, spot["mirror"], traffic, e, lane, map.ground_height)
		if drivers.size() != Skits.entry(kind)["cars"].size():
			_finish_exposure(kind)
			return false
		skits.bind(kind, spot["ending"], lay, spot["mirror"], map.ground_height, drivers)
	var roles: Array = IMPORTANT_ROLES.get(kind, [])
	var paints: Array = Models.TRAFFIC[0][0]["paint"]
	var at_s: Dictionary = {"police": AT_TAXI_POLICE, "taxi": AT_TAXI, "car": AT_TOW_CAR, "tow": AT_TOW,
			"hitter": AT_HITTER, "hit": AT_HIT, "ambulance": AT_AMBULANCE, "van": AT_VAN, "checked": AT_SOBER_CAR,
			"clamped": Pavement.ALONG}
	at_s["police"] = AT_TAXI_POLICE if kind in ["taxi", CAUGHT] else AT_SOBER_POLICE if kind == "sober" else AT_POLICE
	if kind == "crash_tow":
		at_s["tow"] = AT_WRECK_TOW
	elif kind == "minor_crash":
		at_s["hitter"] = AT_MINOR_REAR
		at_s["hit"] = AT_MINOR_FRONT
	for c: Array in lay["cars"]:
		var s: float = s0 + float(at_s[c[0]])
		var d = null
		if kind == CAUGHT and c[0] == "taxi":
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, Models.TAXI_PASAT, _caught_paint, 1)
		elif c[0] == "taxi":
			# A city taxi or a Łuber (models.gd TAXI_CITY, TAXI_APP) in its own paints.
			var shape := _rng.randi() % 2
			var tp: Array = Models.TRAFFIC[1][shape]["paint"]
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, shape, Color(tp[_rng.randi() % tp.size()]), 1)
		elif c[0] == "car":
			# The abandoned car: the hatch in the paint the loaded laweta's car is drawn in.
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, 0, Models.TOW_LOAD_PAINT)
		elif c[0] == "tow":
			var tw: Array = Models.TRAFFIC[2][Models.VAN_TOW]["paint"]
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, Models.VAN_TOW, Color(tw[_rng.randi() % tw.size()]), 2)
		elif c[0] == "van":
			# The dostawczak: the panel or the box van in its own paints, on its hazard lights.
			var shape := _rng.randi() % 2
			var vp: Array = Models.TRAFFIC[2][shape]["paint"]
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, shape, Color(vp[_rng.randi() % vp.size()]), 2)
			if d != null:
				d.hazard = true
				# A courier's van: always in a courier's livery.
				traffic.paint_courier(d, 1 + d.slot % (Traffic.FleetLooks.LIVERIES.size() - 1))
		elif c[0] == "clamped":
			# On the pavement: out of every lane again, so the street drives past it.
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, Pavement.CAR_SHAPE, Color(paints[_rng.randi() % paints.size()]))
			if d != null:
				traffic.park(d, e, s, c[1], c[2])
		elif c[0] == "checked":
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, _rng.randi() % WRECK_SHAPES, Color(paints[_rng.randi() % paints.size()]))
		elif c[0] == "hit" and kind == "crash_tow":
			# The wreck the laweta takes: the hatch in the loaded laweta's car paint.
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, 0, Models.TOW_LOAD_PAINT)
		elif kind == "minor_crash":
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, 0, Color(paints[_rng.randi() % paints.size()]))
			if d != null:
				d.hazard = true
				d.indicator = Traffic.Indicator.HAZARDS
		elif c[0] in ["hitter", "hit"]:
			var paint := Color(paints[_rng.randi() % paints.size()])
			d = traffic.add_parked_car(e, s, c[1], c[2], lane, _rng.randi() % WRECK_SHAPES, paint)
		elif police != null:
			d = police.scene_car(e, lane, s, c[1], c[2], 0 if c[0] == "police" else 2)
		if d == null and (police != null or c[0] not in ["police", "ambulance"]):
			for o in drivers:
				_drop(o)
			if Exposure.active != null:
				Exposure.report(&"crash_scenes", _exposure_family(kind), _exposure_id, Exposure.Stage.CLEARED)
			return false
		if d != null and c[0] == "tow":
			d.hazard = true
		if c[0] in roles:
			important.append(d)
		if d != null:
			drivers.append(d)
	var who := [] if is_skit or works else people_of(kind)
	if kind in Pavement.KINDS:
		var back: Vector3 = traffic.cam.global_basis.z
		pavement.night = is_night(float(hour.call()) if hour.is_valid() else 12.0)
		pavement.place(lay, 0 if Pavement.is_works(kind) else _rng.randi(), Vector2(back.x, back.z))
		_in_sight = false
		for i in lay["people"].size():
			lay["people"][i][0] = pavement.figure(i)
	var load_car = null
	var tow_truck = null
	if kind in ["tow", "crash_tow"]:
		load_car = drivers[0] if kind == "tow" else drivers[drivers.size() - 2]
		tow_truck = drivers[drivers.size() - 1]
	if walkers != null and kind not in Pavement.KINDS:
		for i in who.size():
			var p: Vector3 = lay["people"][i][0]
			p.y = map.ground_height(p.x, p.z) if map != null else 0.0
			lay["people"][i][0] = p
			var clothes := _scene_clothes(who[i])
			walkers.set_scene(i, p, lay["people"][i][1], clothes[0], clothes[1])
	var street := graph.e_name[e]
	var life := LIFE if _is_major(kind) else SMALL_LIFE
	scene = {"e": e, "lane": lane, "s0": s0, "mid": lay["mid"], "drivers": drivers, "people": lay["people"],
			"important": important, "age": 0.0, "life": _rng.randf_range(life.x, life.y), "talk": 0.6,
			"turn": 0, "street": street, "kind": kind}
	if works:
		scene["works_lay"] = spot["lay"]
		scene["life"] = INF
	if spot.has("street_promise"):
		scene["street_promise"] = spot["street_promise"]
	if is_skit:
		scene["skit_lay"] = lay
		scene["skit_ending"] = spot["ending"]
		scene["skit_beat"] = SkitBeat.SETUP
		scene["skit_spoke"] = false
		_look_t = 0.0
		_unplayed = 0.0
		_near_view = true
		_in_sight = false
	if walkers != null and kind in ["crash", "minor_crash"]:
		_start_argument()
	if kind == "taxi" and stranded.is_valid() and _hail_rng.randf() < hail_share:
		scene["hail"] = true
	if kind == "delivery":
		scene["van"] = drivers[0]
		scene["stay"] = scene["life"]
		deliveries += 1
	elif kind == "sober":
		scene["wave"] = lay["wave"]
		scene["sober"] = 0  # 0 not met, 1 waved in, 2 blowing, 3 done
		sobers += 1
	if tow_truck != null:
		scene["tow_car"] = load_car
		scene["tow_truck"] = tow_truck
	placed += 1
	var hint: Manners.SceneHint = traffic.scene_hint
	hint.edge = -1 if works or _kerb_kind(kind) else e  # nothing stands in the lane there
	hint.lane = lane
	hint.span = Vector2(s0, s0 + scene_span(kind))
	hint.generation += 1
	_recency.reset_action()
	# The parked group is readable before anyone speaks or the tow lift moves.
	if is_skit:
		_exposure(Exposure.Stage.PLACED)
	else:
		_exposure(Exposure.Stage.ACTION, "long_leg" if bool(spot.get("leg_van", false)) else "")
	var m: Vector2 = lay["mid"]
	_log("scene %d (%s) at %d,%d (%s, lane %d of %d, %d vehicles, %.0f m away, lives %.0f s)" % [placed, kind, roundi(m.x), roundi(m.y),
			street if street != "" else "a nameless road", lane, graph.e_lanes[e], drivers.size(), from.distance_to(m), scene["life"]])
	if _is_major(kind):
		_announce(street, {"taxi": TAXI_RADIO_TAG, "tow": TOW_RADIO_TAG, "sober": SOBER_RADIO_TAG, CAUGHT: CAUGHT, WORKS: WORKS}.get(kind, RADIO_TAG))
	return true


## A test's spot: the first fitting edge crossing 45-80 m ahead (the car's lane graph near it).
func _near_spot(from: Vector2, heading: Vector2, kind: String) -> Dictionary:
	var span := scene_span(kind)
	var room := MINOR_ROOM if kind == "minor_crash" else END_ROOM
	var dir := heading if heading != Vector2.ZERO else Vector2.UP
	var best := {}
	var best_d := INF
	for dist: float in [45.0, 60.0, 80.0, 100.0, 130.0]:
		for ang: float in [0.0, -0.4, 0.4, -0.9, 0.9]:
			var q := from + dir.rotated(ang) * dist
			for e in graph.grid.get(LaneGraph.cell_key(q), PackedInt32Array()):
				if not fits(graph, e, span, room):
					continue
				var s := clampf(graph.project(e, q) - span * 0.5, graph.e_s0[e] + room, graph.e_s1[e] - room - span)
				var m := graph.point_at(e, s + span * 0.5)
				var far := m.distance_to(from)
				var dd := absf(far - 60.0)
				if far > 35.0 and dd < best_d:
					best_d = dd
					best = {"e": e, "lane": graph.e_lanes[e] - 1, "s0": s}
		if not best.is_empty():
			return best
	return best


## A shot's spot: the fitting edge passing nearest `p` (within a cell round it), the scene's
## middle by p.
func _spot_at(p: Vector2, kind: String) -> Dictionary:
	var span := scene_span(kind)
	var room := MINOR_ROOM if kind == "minor_crash" else END_ROOM
	var best := {}
	var best_d := INF
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for e in graph.grid.get(LaneGraph.cell_key(p + Vector2(dx, dz) * LaneGraph.CELL), PackedInt32Array()):
				if not fits(graph, e, span, room):
					continue
				var s := clampf(graph.project(e, p) - span * 0.5, graph.e_s0[e] + room, graph.e_s1[e] - room - span)
				var dd := graph.point_at(e, s + span * 0.5, graph.lane_offset(e, graph.e_lanes[e] - 1)).distance_to(p)
				if dd < best_d:
					best_d = dd
					best = {"e": e, "lane": graph.e_lanes[e] - 1, "s0": s}
	return best


static func _exposure_family(kind: String) -> StringName:
	if not Skits.entry(kind).is_empty():
		return Skits.family(kind)
	return StringName({"taxi": "taxi_check", "delivery": "van", "sober": "sober_stop", CAUGHT: "pursuit_end",
			"crash_tow": "crash", "parcels": "parcel_spill", WORKS: "lane_works",
			"scooter_stop": "scooter_ticket", "clamp": "wheel_clamp",
			"dog": "dog_bag", "tills": "second_till", "dig": "pavement_dig", "manhole": "pavement_manhole"}.get(kind, kind))


## Keep the taxi's hail, a van's horn reply, and the wreck's tow on their parent occurrence.
func _exposure(stage: Exposure.Stage, cue := "") -> void:
	if Exposure.active == null:
		return
	if skits.cast != null:
		var anchor := func() -> Vector3: return skits.lead() if _in_sight else Vector3.INF
		Exposure.report(&"crash_scenes", Skits.family(scene["kind"]), _exposure_id, stage,
				anchor if stage == Exposure.Stage.ACTION else null, false, cue, Exposure.Moment.SMALL)
		return
	if scene["kind"] == WORKS:
		Exposure.report(&"crash_scenes", &"lane_works", _exposure_id, stage,
				_works.lead if stage == Exposure.Stage.ACTION else null, false, cue, Exposure.Moment.MAJOR)
		return
	var anchor := Callable()
	var important: Array = scene["important"]
	var witness: Vector3 = scene["people"][2][0] if scene["kind"] == "minor_crash" else Vector3.INF
	if scene["kind"] in Pavement.KINDS:
		Exposure.report(&"crash_scenes", _exposure_family(scene["kind"]), _exposure_id, stage,
				pavement.lead if stage == Exposure.Stage.ACTION else null, false, cue)
		return
	if stage == Exposure.Stage.ACTION:
		var actors := important.duplicate()
		for d in scene["drivers"]:
			if not actors.has(d):
				actors.append(d)
		var generations := PackedInt32Array()
		for d in actors:
			generations.append(d.generation if d != null else -1)
		anchor = func() -> Array[Vector3]:
			var points: Array[Vector3] = []
			for i in actors.size():
				var d: Traffic.Driver = actors[i]
				points.append(d.pos if d != null and d.active and d.generation == generations[i] else Vector3.INF)
			if witness.is_finite():
				points.append(witness)
			return points
	Exposure.report(&"crash_scenes", _exposure_family(scene["kind"]), _exposure_id, stage, anchor,
			false, cue, Exposure.Moment.BACKGROUND, important.size() + int(witness.is_finite()))


## A pavement scene is small and a side street's roofs hide most of it from above: it counts as seen, and its
## turn comes, only once the driver really has its first figure in sight.
func _lead_visible(player: Vector3) -> bool:
	return traffic.moment_visible(pavement.lead(), player.y) \
			and (not pavement.sees.is_valid() or bool(pavement.sees.call(pavement.lead(), player)))


func _action_visible(player: Vector3, flying: bool) -> bool:
	if flying or (scene["kind"] == "delivery" and scene.get("van") == null):
		return false
	if skits.cast != null:
		var beat: int = scene["skit_beat"]
		return _in_sight and (beat == SkitBeat.ACT or beat == SkitBeat.HOLD) \
				and skits.cast.clock >= float(skits.cast.spec["payoff"])
	if scene["kind"] == WORKS:
		return traffic.moment_visible(_works.lead(), player.y) and seen()
	if scene["kind"] in Pavement.KINDS:
		return _lead_visible(player)
	for d: Traffic.Driver in scene["important"]:
		if d == null or not d.active or not scene["drivers"].has(d) \
				or not _shown(d.pos, d.size.y) or not traffic.moment_visible(d.pos, player.y):
			return false
	return scene["kind"] != "minor_crash" or traffic.moment_visible(scene["people"][2][0], player.y)


## The scene now in view (any of its vehicles or its middle)?
func seen() -> bool:
	if scene.is_empty():
		return false
	if skits.cast != null:
		return not _hidden(scene["skit_lay"])
	if scene["kind"] == WORKS:
		return not _hidden(scene["works_lay"])
	for d in scene["drivers"]:
		if d.active and traffic.birth_visible(d.pos, d.size.y):
			return true
	for row: Array in scene["people"]:
		if traffic.birth_visible(row[0], 1.7):
			return true
	if scene["kind"] in Pavement.KINDS:
		for p: Vector3 in pavement.soft.boxes.points():
			if traffic.birth_visible(p, 0.6):
				return true
	var m: Vector2 = scene["mid"]
	return traffic.birth_visible(Vector3(m.x, graph.height(int(scene["e"]), float(scene["s0"]) + scene_span(scene["kind"]) * 0.5), m.y), 2.0)


## Tells the minimap and the sound where the scene is (the siren stops when the scene is over).
func _report(over: bool) -> void:
	var m: Vector2 = scene["mid"]
	if hud != null and skits.cast == null and _is_major(scene["kind"]):
		hud.set_scene_mark(m)
	if sfx != null:
		if over or scene.get("kind", "crash") != "crash":
			sfx.scene_siren(Vector3.INF)
		else:
			var amb = scene["drivers"][-1] if not scene["drivers"].is_empty() else null
			sfx.scene_siren(amb.pos if amb != null else Vector3(m.x, 1.5, m.y))


## Takes the scene away (its vehicles back to their pools, its people gone).
func clear() -> void:
	_cancel_prepared()
	if scene.is_empty():
		return
	_exposure(Exposure.Stage.CLEARED)
	traffic.scene_hint.edge = -1
	if hud != null and _is_major(scene["kind"]):
		hud.set_scene_mark(Vector2.INF)
	if sfx != null:
		sfx.scene_siren(Vector3.INF)
	for d in scene["drivers"]:
		_drop(d)
	if scene["kind"] in Pavement.KINDS:
		pavement.clear()
	var who := []
	if skits.cast != null:
		skits.clear(dialogue)
	else:
		who = people_of(scene.get("kind", "crash")) if scene["kind"] != WORKS else []
	if walkers != null:
		for i in who.size():
			walkers.clear_scene(i)
	if dialogue != null and dialogue.bubbles != null:
		for i in who.size() + int(scene["kind"] == "scooter_stop"):  # and the rider, who is no figure
			dialogue.bubbles.hush(_anchor(i))
	if scene["kind"] == WORKS:
		if dialogue != null and dialogue.bubbles != null:
			for i in _works.kit.crew.size():
				if scene.has("anchor_%d" % i):
					dialogue.bubbles.hush(_anchor(i))
		_works.clear()
	if bool(scene.get("promised", false)) and int(scene["leg"]) == _van_leg:
		if _van_stage == VanStage.EXPOSED:
			_van_stage = VanStage.FULFILLED
		elif _van_stage == VanStage.PLACED:
			_retry(true)
	elif not bool(scene.get("promised", false)) and _recency.needs_observation():
		_retry(false, _is_major(scene["kind"]))
	cleared += 1
	_log("scene cleared after %.0f s" % float(scene["age"]))
	scene = {}


## The Odholowanie's timeline, each tick: the lift starts when the player comes within
## TALK_REACH m (on foot or driving; not flying over), and TOW_LEAVE s after the car is on the
## platform the laweta pulls out into its lane and drives on as ordinary traffic.
func _tow_step(dt: float, dist: float) -> void:
	var stage: int = scene.get("tow_stage", 0)
	if stage == 0 and dist < TALK_REACH and float(scene["age"]) > 2.0:
		_start_load()
	elif stage == 2:
		scene["tow_wait"] = float(scene["tow_wait"]) - dt
		if float(scene["tow_wait"]) <= 0.0 and _release_ready(scene["tow_truck"]):
			_tow_leave()


func _start_load() -> void:
	var car = scene["tow_car"]
	if car == null or not car.active:
		scene["tow_stage"] = 3
		return
	scene["tow_stage"] = 1
	scene["load_t"] = 0.0
	scene["load_from"] = [car.pos, car.yaw]
	car.road_lights_off = true
	_exposure(Exposure.Stage.ACTION)
	_log("the laweta starts loading")


## The lift, every frame while it runs: the car moves along load_path; at the end it leaves the
## CAR pool and the laweta becomes the loaded shape.
func _load_step(dt: float) -> void:
	var car = scene["tow_car"]
	var tow = scene["tow_truck"]
	scene["load_t"] = float(scene["load_t"]) + dt
	var f := float(scene["load_t"]) / TOW_LOAD_TIME
	var from: Array = scene["load_from"]
	var at := load_path(from[0], from[1], tow.pos, tow.yaw, f)
	car.pos = at[0]
	car.yaw = at[1]
	traffic.update_near_occupant(car.near_occupant, car.pos, Vector3.ZERO, car.yaw,
			Vector2(car.length, car.size.x))
	if f < 1.0:
		return
	traffic.drop_parked(car)
	scene["drivers"].erase(car)
	scene["tow_car"] = null
	tow.shape = Models.VAN_TOW_LOADED
	tow.size = Models.TRAFFIC[2][Models.VAN_TOW_LOADED]["size"]
	scene.erase("load_t")
	scene["tow_stage"] = 2
	scene["tow_wait"] = TOW_LEAVE
	_log("the car is on the laweta")


## The loaded laweta pulls out and joins the traffic (no longer the scene's: the traffic takes it
## back to the pool when it is far and out of sight, like any van).
func _tow_leave() -> void:
	var tow: Traffic.Driver = scene["tow_truck"]
	scene["tow_stage"] = 3
	scene.erase("release_at")
	scene["drivers"].erase(tow)
	traffic.unpark_scene_vehicle(tow)
	if scene["kind"] == "tow":
		traffic.scene_hint.edge = -1
		_exposure(Exposure.Stage.CLEARED)
	towed += 1
	_log("the laweta drives off")


func _drop(d) -> void:
	if d == null:
		return
	if d.kind == 4 and police != null:
		police.scene_leave(d)  # the police car, the ambulance (traffic.gd Kind.POLICE)
	else:
		traffic.drop_parked(d)


## The van driver's lines (dialogue.json `hazard_driver`, tags stopped, van, night): the first is the
## excuse for stopping, then the van's own; at night every other one is the night line.
const HAZARD_LINES := "hazard_driver"


static func hazard_tag(turn: int, night: bool) -> String:
	if night and turn % 2 == 1:
		return "night"
	return "stopped" if turn == 0 else "van" if turn % 2 == 1 else "stopped"


## The next person in TURNS says a line of theirs (dialogue.json `crash_scene`).
func _talk() -> void:
	scene["talk"] = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
	if dialogue == null:
		return
	var turn: int = scene["turn"]
	scene["turn"] = turn + 1
	var kind: String = scene.get("kind", "crash")
	if kind == WORKS:
		if seen():
			dialogue.say_ambient(_anchor(_works.speaker(turn)), "", "works_scene", "crew", 3.4, Color("#ffc21a"), 1.9, true)
		return
	if scene.has("argument") and (kind == "minor_crash" or turn < 3):
		var tag := "hug" if bool(scene["argument"]["hug"]) and float(scene["argument"]["time"]) >= 2.34 else "argue"
		var line: Array = dialogue.say_ambient(_anchor(turn % 2), "", ARGUMENT_LINES, tag, 3.4, BUBBLE, 1.9, true)
		if not line.is_empty():
			_log("driver: %s" % line[0])
		return
	var turns: Array = {"taxi": TAXI_TURNS, "tow": TOW_TURNS, "delivery": DELIVERY_TURNS, "sober": SOBER_TURNS, CAUGHT: CAUGHT_TURNS}.get(kind, TURNS)
	if kind in Pavement.KINDS:
		var who := pavement.speaker(turn)
		var said: Array = dialogue.say_ambient(_anchor(who[0]), "", Pavement.CAST[kind]["lines"], who[1], 3.4, _bubble(kind), 1.9, true)
		if not said.is_empty():
			_log("%s: %s" % [who[1], said[0]])
		return
	var i: int = turns[turn % turns.size()]
	if i == PASSENGER and kind == "taxi" and bool(scene.get("gone", false)):
		return  # the passenger left in the player's car
	if kind == "delivery" and i == 0 and (scene.get("van") == null or scene.has("release_at")):
		return  # the courier drove off
	if kind == "sober" and int(scene.get("sober", 0)) in [1, 2]:
		return  # the officers are busy with the player
	var tag: String = people_of(kind)[i][0]
	if tag == "operator" and (scene.has("release_at") or int(scene.get("tow_stage", 0)) == 3):
		return
	var group: String = {"taxi": TAXI_LINES, "tow": TOW_LINES, "delivery": DELIVERY_LINES, "sober": SOBER_LINES, CAUGHT: CAUGHT_LINES}.get(kind,
			TOW_LINES if tag == "operator" else LINES)
	if kind == "delivery" and i == 0:
		group = HAZARD_LINES  # the courier on his hazards (lane D's `hazard_driver`)
		tag = hazard_tag(turn, is_night(float(hour.call()) if hour.is_valid() else 12.0))
	var l: Array = dialogue.say_ambient(_anchor(i), "", group, tag, 3.4, _bubble(kind), 1.9, true)
	if not l.is_empty():
		_log("%s: %s" % [tag, l[0]])


## "Pan wolny?!": the player's car comes past slowly near the passenger: they wave it down and
## Łuber offers the ride; once it is taken the passenger leaves the scene.
func _hail_step(v: Array) -> void:
	if bool(scene.get("gone", false)):
		return
	if bool(scene.get("hailed", false)):
		if stranded_on.is_valid() and bool(stranded_on.call()):
			scene["gone"] = true
			_exposure(Exposure.Stage.RESPONDED, "taxi_hail_accepted")
			if walkers != null:
				walkers.clear_scene(PASSENGER)
			if dialogue != null:
				dialogue.say_ambient(_anchor(PASSENGER), "", TAXI_LINES, "hail_thanks", 3.4, TAXI_BUBBLE, 1.9, true)
			_log("the passenger took the player's ride")
		return
	if bool(v[2]) or float(v[1]) / 3.6 > HAIL_SPEED:
		return
	var p: Vector3 = scene["people"][PASSENGER][0]
	var me: Vector3 = v[0]
	if Vector2(p.x, p.z).distance_to(Vector2(me.x, me.z)) > HAIL_REACH:
		return
	scene["hailed"] = true
	_exposure(Exposure.Stage.ACTION, "taxi_hail")
	hails += 1
	if dialogue != null:
		dialogue.say_ambient(_anchor(PASSENGER), "", TAXI_LINES, "hail", 3.4, TAXI_BUBBLE, 2.4, true)
	if bool(stranded.call(Vector2(p.x, p.z))):
		hail_offers += 1
		scene["talk"] = maxf(float(scene["talk"]), 4.0)  # the card's turn: the others hush a moment
		_log("the passenger hailed the player: a ride offered")
	else:
		_log("the passenger hailed the player: busy, no ride")


## The bubble colour of a scene of `kind`.
static func _bubble(kind: String) -> Color:
	return {"taxi": TAXI_BUBBLE, "tow": TOW_BUBBLE, "delivery": DELIVERY_BUBBLE, "sober": TAXI_BUBBLE, CAUGHT: TAXI_BUBBLE,
			"parcels": DELIVERY_BUBBLE, "scooter_stop": TAXI_BUBBLE, "clamp": TOW_BUBBLE,
			"dog": DELIVERY_BUBBLE, "tills": DELIVERY_BUBBLE}.get(kind, BUBBLE)


## A line of `tag` from the scene's person i (its own group and bubble).
func _say(i: int, tag: String) -> void:
	if dialogue == null:
		return
	var kind: String = scene.get("kind", "crash")
	var group: String = {"delivery": DELIVERY_LINES, "sober": SOBER_LINES}.get(kind, LINES)
	var l: Array = dialogue.say_ambient(_anchor(i), "", group, tag, 3.4, _bubble(kind), 2.4, true)
	scene["talk"] = maxf(float(scene["talk"]), 3.0)
	if not l.is_empty():
		_log("%s: %s" % [tag, l[0]])


## The dostawczak's timeline, each tick: after its stay the courier gets in, the hazards go off and
## the van pulls out into its lane and drives on as ordinary traffic.
func _delivery_step() -> void:
	var van: Traffic.Driver = scene["van"]
	if float(scene["age"]) < float(scene["stay"]) or not _release_ready(van):
		return
	scene["van"] = null
	scene.erase("release_at")
	_exposure(Exposure.Stage.CLEARED)
	scene["drivers"].erase(van)
	traffic.unpark_scene_vehicle(van)
	traffic.scene_hint.edge = -1
	_log("the courier drives off")


func _release_ready(d: Traffic.Driver) -> bool:
	if not scene.has("release_at"):
		d.hazard = false
		d.indicator = Traffic.Indicator.LEFT
		scene["release_at"] = _clock + RELEASE_SIGNAL
		var figure := 3 if scene["kind"] == "crash_tow" else 0
		if walkers != null:
			walkers.clear_scene(figure)
		if dialogue != null and dialogue.bubbles != null:
			dialogue.bubbles.hush(_anchor(figure))
		return false
	return _clock >= float(scene["release_at"]) and traffic.scene_vehicle_clear(d)


## The player's horn (main.gd `_honk`) at `at`: a courier still at their van within HONK_REACH m
## answers (at most every HONK_REPLY_GAP s).
func honk(at: Vector3) -> void:
	if parking != null:
		parking.honk(at)
	if scene.is_empty() or scene.get("van") == null or scene.has("release_at"):
		return
	var van = scene["van"]
	if Vector2(at.x, at.z).distance_to(Vector2(van.pos.x, van.pos.z)) > HONK_REACH:
		return
	if _clock - float(scene.get("honk_at", -INF)) < HONK_REPLY_GAP:
		return
	scene["honk_at"] = _clock
	honk_replies += 1
	_exposure(Exposure.Stage.RESPONDED, "van_honk_reply")
	_say(0, "honked")


## The sobriety check's part for the player, each tick (road_rules.gd sober_*): waved in when they
## come near in its lane or the next; stopping by the waving officer is a breath test; driving on
## past them costs respect (once).
func _sober_step(dt: float, v: Array) -> void:
	var stage: int = scene["sober"]
	if stage == 3 or bool(v[2]):
		return
	if stage == 2:
		scene["blow"] = float(scene["blow"]) - dt
		if float(scene["blow"]) <= 0.0:
			_sober_result()
		return
	var e: int = scene["e"]
	var wave: Vector2 = scene["wave"]
	var dir := graph.direction(e, float(scene["s0"]) + AT_SOBER_WAVE)
	var me3: Vector3 = v[0]
	# [metres past the officer along the road (coming up from behind: < 0), metres to the side].
	var rel := Rules.relative(wave, dir, Vector2(me3.x, me3.z))
	var pv: float = float(v[3]) if v.size() > 3 else float(v[1]) / 3.6
	if not Rules.sober_near(rel.x, rel.y):
		if stage == 1 and Rules.sober_passed(rel.x, rel.y):
			scene["sober"] = 3
			sober_passed += 1
			_exposure(Exposure.Stage.RESPONDED, "drove_past")
			var took: int = wallet.lose_respect(Rules.SOBER_PASS_LOSS, Rules.respect_floor(int(wallet.respect))) if wallet != null else 0
			_say(1, "passed")
			_toast("passed", took)
			_log("drove past the sobriety check: -%d respect" % took)
		return
	if stage == 0:
		scene["sober"] = 1
		_say(1, "wave")
		_toast("wave", 0)
		_log("the player is waved in")
	if Rules.sober_stopped(rel.x, absf(pv)):
		scene["sober"] = 2
		scene["blow"] = SOBER_BLOW
		sober_tests += 1
		_exposure(Exposure.Stage.RESPONDED, "breath_test")
		_say(0, "blow")
		_toast("blow", 0)
		_log("breath test")


## The breath test's result: 0,00 is respect; after the pub (tipsy.gd) a fine and a respect loss.
func _sober_result() -> void:
	scene["sober"] = 3
	var amount: float = float(tipsy.call()) if tipsy.is_valid() else 0.0
	var promil := Rules.promil(amount)
	if promil <= 0.0:
		if wallet != null:
			wallet.add_respect(Rules.SOBER_GAIN)
		_say(0, "sober")
		_toast("sober", Rules.SOBER_GAIN)
		_log("blew 0,00: +%d respect" % Rules.SOBER_GAIN)
		return
	var fine := clampi(int(wallet.zl), 0, SOBER_FINE) if wallet != null else 0
	var took := 0
	if wallet != null:
		took = wallet.commit_fine(fine, Rules.SOBER_DRUNK_LOSS, Rules.respect_floor(int(wallet.respect)))
	if took < 0:
		return  # the stop is over, with the wallet and respect as they were
	sober_fines += 1
	_say(0, "drunk")
	_toast("drunk", took, fine, promil)
	_log("blew %.2f per mille: -%d zl, -%d respect" % [promil, fine, took])


## A toast from the `sober_check` lines tagged "toast_<what>": {n} the respect, {zl} the fine, {p}
## the per mille (a comma in Polish). None for a loss of nothing (at the floor).
func _toast(what: String, n: int, zl := 0, promil := 0.0) -> void:
	if hud == null or dialogue == null:
		return
	if what == "passed" and n <= 0:
		return
	var l: Array = dialogue.line(SOBER_LINES, "toast_" + what, true)
	if l.is_empty():
		return
	var p := "%.2f" % promil
	var pl := String(l[0]).replace("{n}", str(n)).replace("{zl}", str(zl)).replace("{p}", p.replace(".", ","))
	var en := String(l[1]).replace("{n}", str(n)).replace("{zl}", str(zl)).replace("{p}", p)
	hud.toast(pl, en, Messages.INFO)


## Person i's anchor: a callable giving their head (one per person, so a new line replaces theirs).
func _anchor(i: int) -> Callable:
	var key := "anchor_%d" % i
	if not scene.has(key) and scene["kind"] == WORKS:
		scene[key] = func() -> Vector3: return _works.figure(i) + Vector3.UP * MOUTH
	if not scene.has(key) and scene["kind"] in Pavement.KINDS:
		scene[key] = func() -> Vector3: return pavement.figure(i) + Vector3.UP * MOUTH
	if not scene.has(key) and i < 2 and scene.has("argument"):
		var places: Array = scene["argument"]["at"]
		scene[key] = func() -> Vector3: return (places[i] as Vector3) + Vector3.UP * MOUTH
	if not scene.has(key):
		var p: Vector3 = scene["people"][i][0]
		var y: float = map.ground_height(p.x, p.z) if map != null else 0.0
		var at := Vector3(p.x, y + MOUTH, p.z)
		scene[key] = func() -> Vector3: return at
	return scene[key]


## KEBAB FM's host reads the scene out (radio_host lines tagged `tag`: "crash", or "taxi_check"
## for a taxi check; {street} is the road's name, "this street" without one).
func _announce(street: String, tag := RADIO_TAG) -> void:
	if radio == null or dialogue == null or radio.station < 0:
		return
	var l: Array = dialogue.line(RADIO_GROUP, tag, true)
	if l.is_empty() or dialogue.notes(l).get("only", "") != tag:
		return
	var pl := street if street != "" else "Ulica bez nazwy"
	var en := street if street != "" else "A street with no name"
	dialogue.broadcast(radio, l, {"{street}": [pl, en]})
	_log("radio: %s" % String(l[0]).replace("{street}", pl))


func _log(text: String) -> void:
	if log_on:
		print("crash: %s (%.1f s)" % [text, _clock])
