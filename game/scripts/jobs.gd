extends "res://scripts/activity.gd"
## Side jobs (v0.65): kebab delivery and the słoiki run.
##
## Kebab: stands at real places (the mapped kebab places and a few busy corners,
## `kebab` pois) glow on the minimap and wear a ring on the road. Pull into one and
## the vendor hands over an order for a real address 600-1,800 m away by road
## (sometimes across the river, "basically the centre"). There is no hard clock: a
## heat meter (the steam over the kebab) fades as you drive, the tip goes with the
## heat, nights pay more. The customer waits at the door and says how it arrived.
##
## Słoiki: Sunday evening at Dworzec Centralny, a newcomer with mum's jars needs a
## lift to a rented flat in Powiśle. Hard bumps (the car's closing speed), heavy
## braking and fast corners stress the jars; too much and one breaks. Careful
## driving at speed is fine. The passenger talks on the way; the fare goes by the
## jars that arrive whole.
##
## One activity at a time: a job starts only when no rescue or race runs (and not
## from the helicopter); while it runs, rescue calls and race challenges wait.
##
## An activity of the kit (activity.gd, tech-debt TD-1): a pull-in starts it, with no call; the
## order card, the drive to the door and the result card are the stages of the kit's RUN. Its
## cards sit at the bottom of the screen (`cards_low`) with the drive going on under them
## (`cards_hold` off): the order goes by itself when the car drives off. The door is the kit's
## target only while delivering; the pointer to the next stand (`pointing`) is no run, and main.gd
## shows it apart. The courier race (courier_race.gd) is its child and rides along a kebab order.
## The director (activities.gd) counts it among the side jobs (`is_job`); the stands, the stations
## and the address book stay here, and the other jobs, the police and the first minutes' guide
## still ask for them by name.

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

const Lang := preload("res://scripts/lang.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const Models := preload("res://scripts/models.gd")
const FirstClient := preload("res://scripts/first_client.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Messages := preload("res://scripts/messages.gd")
const Props := preload("res://scripts/props.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const CourierRace := preload("res://scripts/courier_race.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")
const Upgrades := preload("res://scripts/upgrades.gd")  # Mirek's warm bag
const FrontKit := preload("res://scripts/front_kit.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const Notebook := preload("res://scripts/notebook.gd")
const PhoneRules := preload("res://scripts/phone_rules.gd")
const JobPlaces := preload("res://scripts/job_places.gd")

const KEBAB_COLOUR := Color("#ff8a3d")
const SLOIK_COLOUR := Color("#4fd8c4")
const FAIL_COLOUR := Color("#e2574c")
const PULL_IN := 7.0          # stop in this ring to start a job...
const PULL_IN_SPEED := 8.0    # ...going slower than this (m/s): pulling in, not passing
const ARRIVE := StopAssist.RING          # the door's ring
const ARRIVE_SPEED := StopAssist.STOP_SPEED
## PT-16 (2026-11-03): a result card (delivered, or the order dropped) goes by itself RESULT_LIFE s
## after it comes up, or once the car is RESULT_OFF m from where it came up (OK closes it at once),
## as Łuber's does (rides.gd). It waited for OK: the playtest agent never pressed it, drove
## back to the customer still standing in the ring six times, and every beat of the guide waited.
const RESULT_LIFE := 12.0
## The first receipt when the full-screen WHAT NEXT? follows it: about 20 words to read.
const FIRST_RECEIPT_LIFE := 6.0
const RESULT_OFF := 25.0
## The order offered after LATER to Kebabulo's call: a short trip that ends near where it was offered.
const SHORT_HOME := 550.0
## The stand itself is no farther than this by road (the nearest is taken; one-way Marszałkowska north of
## Królewska, where a lost first delivery ends, has none within 900 m).
const SHORT_STAND := 1600.0
const JARS := 6
## Słoiki pay (the designer pass, 2026-11-01, docs/design/pay-tables.md): a fare plus a sum per
## jar that arrives whole (was 50 + 35 a jar: about twice a kebab's złoty a minute).
const SLOIK_BASE := 40
const SLOIK_PER_JAR := 30
const NIGHT_BONUS := 1.5
## Jar stress: braking harder than this (m/s²), and cornering harder than this
## (lateral m/s²), add to it; a bump adds by its closing speed above BUMP_FREE.
const BRAKE_FREE := 16.0
const CORNER_FREE := 14.0
const BUMP_FREE := 3.0
## The guided stand is ~35 m ahead of First10.START, on the southbound side of Marszałkowska before Świętokrzyska. Its
## first customer is the Museum of Modern Art, straight on over the crossing (F 2027-01-01: "you take a kebab somewhere
## and drive up to the museum"). The museum's kerb is on the southbound carriageway only: until then the start was on the
## other one and a made-up pavilion on Świętokrzyska stood in for it.
const FIRST_STAND := Vector2(-1129.0, -284.2)
const FIRST_STAND_ID := "marszalkowska_museum"
const FIRST_DOOR_ID := "msn"
const FIRST_DOOR_NAME := "Muzeum"
## The museum's corner on Marszałkowska, by the kerb: the stop ring is on the kerb lane beside it.
const FIRST_DOOR := Vector2(-1009.0, 43.0)
## The vendor's one line on the way comes this far (m) from the museum: the car rolls by then, and the street is straight.
const FIRST_LINE_M := 250.0
## Who waits there on the guided first order: the curator of the two pixel scenes round it (F 2026-12-26).
const FIRST_DOOR_CUSTOMER := "Borys"
const FIRST_FILMS: Array[String] = ["first_order", "first_hung"]
## The pictures of the second film up to the strip of tape: the rest is the museum itself, from the street
## (museum_reveal.gd), for a driver whose camera stands there.
const TAPE_FRAMES := 15
## `wallet.keep`: the seconds the museum's kebab took. Only that delivery writes it, so older saves have nothing there.
const EXHIBIT_KEY := "museum_kebab"
## What the museum adds to a kebab's pay: an artist's fee (F's balance plan, 2027-01-01: about 100 zł for the first drive).
const EXHIBIT_ZL := 16
## The short-order preference for alternate stands.
const FIRST_STREET := "Marszałkowska"
const FIRST_ROAD := 300.0
## F 2026-12-10 (docs/design/discover-jobs.md): orders only where the city is well built. The stands
## file says which map stands close (shop kept, no ring, no map mark, no orders) and which stands are
## new; a map stand within CLOSED_R m of a `closed` point is closed.
const STANDS_PATH := "res://data/kebab_stands.json"
const CLOSED_R := 30.0
## The stands file this game reads (checks set "" for the map's stands all open).
var stands_path := STANDS_PATH
## F 2026-12-22 ("integrate them with some building"): the stands' real shop fronts, the `kebab` rows of the
## store table (tools/chain_stores.py; map_builder.gd draws them on their walls). The shop door
## (`pav`), ring and stand index still serve deliveries. Open house shops also have a pavement cart. Read only
## with the game's stands file (the checks' rigs with stands_path "" keep plain booths).
const FRONTS_PATH := "res://data/chain_stores.json"
## Discover jobs PR 2: how well built the way to a door is (job_places.gd), built at setup from the
## map's sites; `_pick_address` prefers the doors reached through the modelled city.
var places: JobPlaces = JobPlaces.new()
## PR 4: the game's context (install), for the notebook's places not found yet.
var _ctx_ref: GameCtx
## First hour, step 1 (the spec "First hour for the beta", 2026-11-15): the guided first order is a
## lure, not a duty. It goes back to the stand quietly (one toast, no red card, the stand keeps the
## short order: `drop_quiet`) on the ✕, on NOT NOW, or once the car has come no closer to the door
## for FIRST_STUCK s after GO. By progress, not by the clock: every PROGRESS_STEP m closer starts the
## wait again, so a slow player driving to the door keeps it.
const FIRST_STUCK := 45.0
## Nobody gets lost on the first delivery (docs/architecture/first-ten-minutes.md): after FIRST_HELP s with
## no progress, or FIRST_AWAY_HELP m farther off than the car had already been, one line shows the way back.
## After FIRST_COME s or FIRST_AWAY_COME m the customer walks to the car's own road, FIRST_COMES times at most.
## Straight metres: after a missed turn the route loops, so its road metres shrink while the player is lost.
const FIRST_HELP := 10.0
const FIRST_COME := 25.0
const FIRST_AWAY_HELP := 100.0
const FIRST_AWAY_COME := 200.0
const FIRST_COMES := 2
## A player who wants something else lets the order go (F's list, 2026-12-27): FIRST_AWAY_COME m or more farther off
## for FIRST_LEFT s, and FIRST_MISSED turns of the way back driven past meanwhile. The turns tell them from a
## player on a long loop back, who follows the arrow and drives past none.
const FIRST_LEFT := 45.0
const FIRST_MISSED := 2
## The new spot lies this far ahead of the car by road, and at least COME_GAIN m nearer than the old one.
const COME_NEAR := 80.0
const COME_FAR := 190.0
const COME_GAIN := 50.0
## A car that stopped this near the door without finding the ring: the customer walks up to it.
const COME_HERE := 40.0
## Room to the junctions at both ends of the spot's road, and how straight the way there stays.
const COME_CLEAR := 22.0
const COME_STRAIGHT := 0.8
## Build 20 plan v3 T1 (B20-4, F 2026-12-08: "the first kebab stand right in front of the player"):
## the run starts ~40 m before the first stand (first10.gd START), so a new player still speeding up
## reaches it fast: its pull-in is wider and faster than an ordinary stand's (`pulls_in`).
## F 2026-12-26: "bigger circles, easier to hit": as wide as a door's ring, and drawn that wide (`_ring_size`);
## it caught at 11 m but showed the ordinary 6 m circle.
const FIRST_PULL_IN := StopAssist.RING
const FIRST_PULL_IN_SPEED := 12.0
## Onboarding phase 2 (13 Dec): the first ticket asks (BIORĘ / NIE TERAZ, no silent start); left
## unanswered it closes to free driving after FIRST_ORDER_WAIT s, NIE TERAZ counting the last
## FIRST_ORDER_COUNT. A start the player chose is the first lesson that tapping does things.
const FIRST_ORDER_WAIT := 15.0
const FIRST_ORDER_COUNT := 5
## The first receipt said "HELI and the phone unlocked" (`_unlock_line`): first10.gd then leaves its
## own HELI toast out, whatever stage the order is in by its next look. Never reset: it is said once a
## launch, and a new game (NOWA GRA) reloads the scene, so the jobs node starts afresh.
var unlock_told := false
const PROGRESS_STEP := 5.0
## PT-87 (14 Dec): progress is also the road distance left on the minimap's route, looked up this
## often (s): a long one-way detour leads away from the door in a straight line but closer by road.
const ROAD_SAMPLE := 1.0
## The road left that much above the best (m), twice in a row: the route got longer (a missed turn), rebase.
const REROUTE_M := 40.0
## No order stays pending forever: a cold kebab (below COLD) that has come no closer for COLD_STUCK s
## ends by itself with its own "Order dropped" card; a słoiki run with no step closer for SLOIK_STUCK
## s ends with "Run abandoned". Before, an order left behind kept its status line up for ever and
## held every call, race and ride until the ✕.
const COLD := 0.4
const COLD_STUCK := 60.0
const SLOIK_STUCK := 120.0
const QUIET_WORDS := ["Kebab czeka na stoisku.", "The kebab waits at the stand."]  # short: read while driving (round 2 R13)
const CUSTOMERS := ["Ania", "Kasia", "Ola", "Magda", "Zosia", "Ewa", "Basia", "Marta",
		"Tomek", "Kuba", "Piotrek", "Michał", "Paweł", "Marek", "Wojtek", "Krzysiek"]
const NEWCOMERS := ["Kuba", "Ola", "Bartek", "Kasia", "Michał", "Magda"]
## DEMO 6.3: the second słoiki station, Dworzec Gdański (the bake maps only Warszawa Centralna as a
## "station" POI; the platforms of Gdańska lie past the north edge, its hall and forecourt inside).
## `door` is a point on Słomińskiego by the hall (the kerb search snaps to the lane graph within 30 m),
## `x`/`z` the building. Its newcomers go to Muranów, the blocks south of the station: a flat of
## `dest` (a box x0, z0, x1, z1 in map metres, offices left out) 600 to 2000 m by road. The first
## station's flats are in Powiśle, 1000 to 2400 m by road (data "d" = powisle).
const GDANSKI := {"k": "station", "name": "Dworzec Gdański", "x": -2008.0, "z": -2700.0,
		"door": [-2001.0, -2664.0], "w": 10.0, "dest": "muranow", "dest_pl": "Muranów", "dest_en": "Muranów",
		"box": [-2700.0, -2700.0, -1500.0, -1500.0], "lo": 600.0, "hi": 2000.0, "tag": "gdanski"}
const CENTRALNY_DEST := {"dest": "powisle", "dest_pl": "Powiśle", "dest_en": "Powiśle", "lo": 1000.0, "hi": 2400.0,
		"tag": "centralny"}

enum Job { NONE, KEBAB, SLOIK }
## The run's stage (the kit's `phase` is RUN then; NONE outside a run). The numbers are the old
## `State`'s: first10.gd's replay reads RESULT as 3.
enum Stage { NONE, ORDER, DELIVER, RESULT }

var bubbles: Control
var rivals: Node
var graph: LaneGraph
var traffic: Node3D
var tod: Node
## What main.gd's bake gives (`setup` reads it once): the kebab places, the stations and the
## address doors ("pois"), the map's origin, the footways the courier rides ("paths").
var map_data := {}
var stage := Stage.NONE
var job := Job.NONE
## How long the last update took, for --bench.
var last_usec := 0
## Set by the game each frame.
var flying := false
var _flew := false
## Testing: the kebab's starting heat (--heat=), jars already broken (--sloik=K).
var start_heat := 1.0
var start_broken := 0
## Loop 2d-1: the Łuber job (rides.gd), so the two never run at once.
var rides: Node
## () -> bool: something else runs (main.gd `_quest_running`: a questline, a tow): no stands' rings.
var others_busy: Callable
## Loop MW-4: the "Na czasie" job (trend_job.gd), likewise.
var trend: Node
## Loop 3g-2 (police.md 8.3): the kebab's heat stands still while a pull-over's card is open
## (police.gd sets it).
var heat_frozen := false
## Loop jobs-2 (parodies.md 4.3): the courier race (courier_race.gd, a child: it rides along a
## kebab order; it steps in this script's _process, so the bench's "jobs+eggs" line holds it).
var courier: CourierRace
## The Leżak round-up (roundup_job.gd): an activity of the kit that answers for its own target and
## keys; jobs.gd still holds it off by name (`round_busy`, `_free`) and draws its depots' squares
## with the stands' (`_show_places`).
var roundup: Node

## Stands: {ring: Vector3, at: Vector3, yaw, heading, node, marker, cool, across; loop MW-2: xf (the
## kiosk's transform), name (its board, "" for KEBAB only), tag (the vendor's line tag)}.
var _stands: Array[Dictionary] = []
## Loop MW-2: the generic stands' MultiMeshes, one per 512 m tile (parodies.md 6.1, 8: ≈ ±0 draw
## calls, fewer nodes), and where they go.
var _stand_tiles: Array[MultiMeshInstance3D] = []
var _cart_tiles: Array[StaticBody3D] = []
var _stand_mesh: ArrayMesh
var _world: Node3D
## The station pick-up: {ring, at, yaw, heading, person, marker, cool}.
## Every słoiki station (the OSM one, then Dworzec Gdański), and the one a run is on.
var _stations: Array[Dictionary] = []
var _station: Dictionary = {}
## Addresses: {name, door: Vector2, at: Vector2, office, d}.
var _addresses: Array[Dictionary] = []
## Index the static address book in map order so a shortlist keeps the seeded shuffle.
const ADDRESS_CELL := 250.0
var _indexed_addresses: Array[Dictionary] = []
var _indexed_count := -1
var _address_cells: Dictionary = {}
var _address_lanes: Dictionary = {}
var _address_junctions: Dictionary = {}
var _address_nodes: Dictionary = {}
var _indexed_graph: LaneGraph
var _from_anchor := PackedByteArray()
var _to_anchor := PackedByteArray()
var _first_customer: Dictionary = {}
var _first_client: FirstClient
var _order: Dictionary = {}
var _orders := 0
## PT-13: the seconds the order card's GO last showed (-1: not counted yet).
var _go_left := -1
var _clock := 0.0
var _heat := 1.0
## The heat this kebab would have without the warm bag: the receipt says what the bag earned.
var _plain_heat := 1.0
const BAG_COOLS := 0.5
var _jars := JARS
var _stress := 0.0
var _brake_s := 0.0
var _lat_s := 0.0
var _last_v := 0.0
var _last_yaw := 0.0
var _have_last := false
var _bump_wait := 0.0
var _warn_wait := 0.0
var _chat_t := 0.0
var _said_order := false
var _ghost = null
var _slide := false
var _stall := 0.0
var _stand_halo: ArrayMesh
var _halo_mat: ShaderMaterial
var _places_shown := false
var _places_safe := Access.color_safe  # what the places' circles are drawn for
## The free-ride boat's mooring (boat_race.gd fleet_spot(1), set by main.gd; INF: none) and its mark's colour.
var boat_spot := Vector2.INF
const BOAT_COLOUR := Color("#1f4fa8")
var _rng := RandomNumberGenerator.new()
## Loop 3h slice 4: the stand whose next order is the guided first order (first10.gd `pin_first`;
## -1: none). Cleared once that order is made.
var pinned := -1:
	set(i):
		var was := pinned
		pinned = i
		for k: int in [was, i]:
			_ring_size(k)
## First10 sets ticketless handover for the opening order (`_first_handover`).
var first_guided := false
## The scene before the first drive has been shown (this session).
var _first_film_seen := false
## The kebab on the museum (museum_exhibit.gd), null before the first delivery there, and the ground under it.
var _exhibit: Node3D
var _exhibit_ground := 0.0
## From GO to pickup, only the pinned stand takes the car.
var first_only := false
## True while Kebabulo's opening call is owed and not yet rung (tajny_klient.gd `win_call_pending`,
## wired by first10.gd `link_tajny`): no stand or station starts an ordinary order meanwhile, so a
## long pick-a-job delivery never comes before his call (F 21 Dec, build 21).
var call_first := Callable()
## A fresh career can get a first receipt even after the guided order was skipped.
var choice_receipt_due := Callable()
## Kebabulo's job on the older first receipt (wired by First10): asked after the pay is saved.
## {} gives a plain receipt. The answer arrives after this run ends, with -1 for auto-dismissal.
var opening_offer := Callable()
var opening_answer := Callable()
var _opening := {}
var _choice_next := false  # WHAT NEXT? follows the receipt that is up
## The controls card holds pickups and hides the pinned stand's ring.
var first_hold := false:
	set(on):
		if on == first_hold:
			return
		first_hold = on
		if hud != null and _places_shown:
			_show_places(true, true)
## PT-16: where the car was when the result card came up.
var _result_at := Vector3.ZERO
## Zagłębie Kebabowe: the pavilion row's point (the welcome line), whether the craft kebab's wait runs (s
## left; the order's "premium" is set when it ends) and whether the welcome played this session.
var _zag_row := Vector2.INF
var _craft_t := 0.0
var _welcomed := false
## Testing: --craft=plain makes the autopilot take the plain kebab at the craft shop.
var craft_plain := false
## Beta values (2026-11-04): the way to the door (or to the next stand) on the minimap, and the
## stand the delivered card's NASTĘPNE picked (-1: none). The pointer goes once the car pulls in
## there, or as soon as anything else (a ride, a race, a rescue, the helicopter) is on.
var _route: RouteLine
var _route_on := false
var next_stand := -1
## The stand whose next order is the short one (`take_short`; -1: none) and where the player chose it.
var _short_stand := -1
var _short_home := Vector2.INF
## The card owns this snapshot until dismissal. Never run the ranking again on a tap.
var _next_offer := {}
var chosen_pin: Callable
## The outstanding chapter while this receipt closes, before offering repeat work.
var story_line: Callable
## The result card up now is a delivery (not a dropped order).
var _delivered := false
## The drive's progress (first hour, step 1): the nearest the car has come to the door (m), and the
## seconds since it last came PROGRESS_STEP m nearer.
var _best_d := INF
var _best_r := INF  # the best road distance left to the door (PT-87), INF until the first sample
var _reroute_n := 0  # road samples in a row that are REROUTE_M farther than the best
var _road_t := 0.0
var _stuck := 0.0
## The guided first order's help so far: the nearest the car has been to the door (straight m), whether the
## line was said since the last move, how often the customer came closer, and the wait to the next try.
var _first_near := INF
var _come_t := 0.0
var _helped := false
var _comes := 0
var _help_n := 0
## How long the player has been driving away from the guided first order, and the turns back driven past.
var _left_t := 0.0
var _missed := 0
## The guided first order went back to its stand quietly at least once (first10.gd: the free
## minute starts then, as after a delivery).
var first_gone := false

## The guided first order went back quietly: "x" (the ✕), "not_now" or "stuck" (no closer for
## FIRST_STUCK s). For the guide and, later, the funnel log.
signal first_dropped(reason: String)
signal first_entered(offset: Vector2, speed: float, entered: bool)
signal first_delivery_started
## The lost player's help on the guided first order: "way" (the line) or "closer" (the customer moved).
signal first_helped(what: String)
signal first_receipt_changed(open: bool)
var _first_receipt_open := false


## Wires the deliveries from the game (activity.gd `install`; main.gd's `_build_side_jobs` until TD-4
## b8). main.gd builds the side jobs only with a lane graph. Łuber (rides.gd) installs right
## after: it picks its addresses from these. `start_heat` keeps its default unless --heat= sets it.
func install(ctx: GameCtx) -> bool:
	super(ctx)
	_ctx_ref = ctx
	autopilot = ctx.flags.autopilot
	craft_plain = ctx.flags.craft_plain
	if ctx.flags.start_heat >= 0.0:
		start_heat = ctx.flags.start_heat
	bubbles = ctx.bubbles
	dialogue = ctx.dialogue
	rivals = ctx.rivals
	graph = ctx.graph as LaneGraph
	traffic = ctx.traffic
	car = ctx.car
	tod = ctx.tod
	map_data = ctx.data
	return true


## After the join (main.gd's `_build_side_jobs` until TD-4 b8): a landmark alone (--solo) has no
## kebab stand beside it.
func joined(ctx: GameCtx) -> void:
	if ctx.flags.solo_site != "":
		clear_stands()


## `install` hands in the nodes (hud, bubbles, dialogue, wallet, rivals, graph, traffic, map, car,
## tod) and `map_data` before this.
func setup(world: Node3D) -> void:
	tag = "jobs"
	commit_on_start = false
	colour = KEBAB_COLOUR
	rescue_calls = RescueCalls.RESTART  # an order puts off a rescue call and counts it again from its end (the director)
	dark = Color("#2f6fb5")
	is_job = true
	cards_low = true
	cards_hold = false
	_rng.randomize()
	_route = RouteLine.new(graph)
	var t0 := Time.get_ticks_msec()
	var stand_mesh := FrontKit.kebab_booth()
	_stand_halo = Props.halo(7.5, Color(1.0, 0.5, 0.25, 0.5))
	_halo_mat = Props.glow_material(true)
	var origin: Array = map_data.get("origin", [52.234, 21.024])
	var pois: Array = []
	for p: Dictionary in map_data.get("pois", []):
		# The row's own OSM kebab pavilion is one of Zagłębie's five shops now (no kiosk beside it).
		if String(p["k"]) == "kebab" and Zaglebie.replaces(origin, Vector2(float(p["x"]), float(p["z"]))):
			continue
		pois.append(p)
	# Zagłębie Kebabowe (docs/design/zaglebie-kebabowe.md): five shops in the pavilion row on Al. Jana
	# Pawła II by Nowolipie (the site zaglebie_row).
	pois.append_array(Zaglebie.extra_pois(origin))
	var rules := stand_rules(origin, stands_path)
	pois.append_array(rules["new"])
	var fronts := stand_fronts() if stands_path != "" else {}
	for p in pois:
		match String(p["k"]):
			"kebab":
				var q := stand_poi(p, rules, fronts)
				_add_stand(q, stand_mesh, world)
			"station":
				_add_station(p, world)
			"address":
				var door: Array = p["door"]
				_addresses.append({"name": p["name"], "door": Vector2(door[0], door[1]), "at": Vector2(p["x"], p["z"]),
						"office": p.has("o"), "d": String(p.get("d", ""))})
	_add_first_customer()
	if not _station_near(Vector2(GDANSKI["x"], GDANSKI["z"])):
		_add_station(GDANSKI, world)
	_index_addresses()
	_world = world
	_build_exhibit()
	_stand_mesh = stand_mesh
	var tp := Time.get_ticks_usec()
	if map != null and "landmark_info" in map:
		places.build(map.landmark_info, graph)
	print("jobs: well-built roads from %d sites in %d ms" % [map.landmark_info.size() if map != null and "landmark_info" in map else 0,
			(Time.get_ticks_usec() - tp) / 1000])
	_zag_row = Zaglebie.row_at(origin)
	_build_stand_tiles()
	_build_cart_tiles(world)
	for i in _stands.size():
		if _stands[i].has("own_name"):
			name_stand(i, _stands[i]["own_name"], "")
	_name_zaglebie()
	for s in _stands:
		s["across"] = _district_near(Vector2(s["ring"].x, s["ring"].z)) == "praga"
	# The kit's ring (the door's, in the kebab's colour until `_go` recolours it) and the ✕.
	super.setup(world)
	# Loop jobs-2: the courier race rides along the kebab orders.
	courier = CourierRace.new()
	courier.name = "CourierRace"
	courier.dialogue = dialogue
	courier.bubbles = bubbles
	courier.hud = hud
	courier.wallet = wallet
	courier.map = map
	courier.car = car
	courier.graph = graph
	courier.paths = map_data.get("paths", [])
	courier.autopilot = autopilot
	courier.set_process(false)
	add_child(courier)
	courier.setup(world)
	car.bumped.connect(_on_bump)
	var where := PackedStringArray()
	for st in _stands:
		where.append("%d,%d" % [roundi(st["at"].x), roundi(st["at"].z)])
	print("jobs: %d kebab stands, %d open (%s), %d addresses, stations %s in %d ms" % [_stands.size(), open_count(), " ".join(where), _addresses.size(),
			" ".join(_stations.map(func(st: Dictionary) -> String: return "%s %d,%d" % [st["name"], roundi(st["ring"].x), roundi(st["ring"].z)])) \
			if not _stations.is_empty() else "none", Time.get_ticks_msec() - t0])
	map_data = {}


# --- the stands file (F 2026-12-10, docs/design/discover-jobs.md) ------------------------------

## Read "closed" and "gone" as map points, "new" as kebab POIs at real address doors, and
## "carts" as pavement points keyed by shop id. An empty path (checks' rigs) changes no stands. A missing or broken file
## or row is warned about and skipped (review fix, Codex 2026-12-10): the stands then stay as the map
## has them, the game's state before the file, never none.
static func stand_rules(origin: Array, path := STANDS_PATH) -> Dictionary:
	var closed := PackedVector2Array()
	var added: Array[Dictionary] = []
	var gone := PackedVector2Array()
	if path == "":
		return {"closed": closed, "gone": gone, "new": added}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not data is Dictionary:
		push_warning("jobs: the stands file %s is missing or not JSON; every map stand stays open" % path)
		return {"closed": closed, "gone": gone, "new": added}
	var rows_c: Variant = data.get("closed", [])
	var rows_n: Variant = data.get("new", [])
	for c: Variant in (rows_c if rows_c is Array else []):
		var ll := _row_ll(c)
		if ll.is_empty():
			push_warning("jobs: a closed row without \"ll\": [lat, lon] in %s skipped" % path)
			continue
		closed.append(Notebook.project(origin, ll[0], ll[1]))
	for n: Variant in (rows_n if rows_n is Array else []):
		var ll := _row_ll(n)
		if ll.is_empty() or not (n as Dictionary).has("id"):
			push_warning("jobs: a new stand without \"ll\" or \"id\" in %s skipped" % path)
			continue
		var at := Notebook.project(origin, ll[0], ll[1])
		added.append({"k": "kebab", "x": at.x, "z": at.y, "door": [at.x, at.y], "w": float(n.get("w", 5.5)), "id": String(n["id"])})
	var rows_g: Variant = data.get("gone", [])
	for g: Variant in (rows_g if rows_g is Array else []):
		var ll := _row_ll(g)
		if not ll.is_empty():
			gone.append(Notebook.project(origin, ll[0], ll[1]))
	var carts: Variant = data.get("carts", {})
	return {"closed": closed, "gone": gone, "new": added, "carts": carts if carts is Dictionary else {}}


## The stands' shop fronts by their poi's place (map m): {at (the door, 1 m out from the glass), n (out of
## the wall), name}; and the booths' names and looks, {name, look}. A missing table
## leaves plain booths.
static func stand_fronts() -> Dictionary:
	var out := {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FRONTS_PATH)) if FileAccess.file_exists(FRONTS_PATH) else null
	if not data is Dictionary:
		push_warning("jobs: %s is missing or broken; the kebab stands are plain booths" % FRONTS_PATH)
		return out
	for r: Dictionary in data.get("stores", []):
		if str(r.get("chain", "")) != "kebab":
			continue
		if str(r["state"]) == "placed":
			var fit: Dictionary = r["fit"]
			out[Vector2(r["poi"][0], r["poi"][1])] = {"at": Vector2(r["door"][0], r["door"][1]),
					"n": Vector2(r["n"][0], r["n"][1]), "name": str(fit.get("name", "")),
					"look": str(fit.get("look", "red")), "id": str(r["id"])}
		else:
			var fit: Dictionary = r.get("fit", {})
			out[Vector2(r["x"], r["z"])] = {"name": str(fit.get("name", "")), "look": str(fit.get("look", "red"))}
	return out


## A kebab poi ready for `_add_stand`: open or not, drawn or not (`gone`), and its shop front.
static func stand_poi(p: Dictionary, rules: Dictionary, fronts: Dictionary) -> Dictionary:
	var q: Dictionary = p.duplicate()
	var here := Vector2(float(p["x"]), float(p["z"]))
	q["gone"] = is_closed(here, rules["gone"])
	q["open"] = not bool(q["gone"]) and not is_closed(here, rules["closed"])
	q["front"] = {} if p.has("zag") else front_at(fronts, here)
	var front: Dictionary = q["front"]
	var point: Variant = rules.get("carts", {}).get(front.get("id", ""))
	if q["open"] and front.has("at") and _row_ll({"ll": point}).size() == 2:
		q["cart"] = Vector2(point[0], point[1])
	return q


## The front (or the booth's card) of the stand whose poi is at `at`, {} for none.
static func front_at(fronts: Dictionary, at: Vector2) -> Dictionary:
	for k: Vector2 in fronts:
		if k.distance_to(at) < 1.5:
			return fronts[k]
	return {}


## A stands-file row's [lat, lon], or [] when the row isn't a dictionary with two numbers there.
static func _row_ll(row: Variant) -> PackedFloat64Array:
	if not row is Dictionary or not row.get("ll") is Array or (row["ll"] as Array).size() != 2:
		return PackedFloat64Array()
	var ll: Array = row["ll"]
	if not (ll[0] is float or ll[0] is int) or not (ll[1] is float or ll[1] is int):
		return PackedFloat64Array()
	return PackedFloat64Array([float(ll[0]), float(ll[1])])


## True when a map stand at `at` is one of the stands file's closed ones.
static func is_closed(at: Vector2, closed: PackedVector2Array) -> bool:
	for c in closed:
		if at.distance_to(c) <= CLOSED_R:
			return true
	return false


## Stand i gives orders (false: a closed stand, its shop front only).
func stand_open(i: int) -> bool:
	return i >= 0 and i < _stands.size() and bool(_stands[i].get("open", true))


func open_count() -> int:
	return _stands.filter(func(st: Dictionary) -> bool: return bool(st.get("open", true))).size()


# --- loop MW-2: the stands' drawing, names and tags (storefronts.gd) ---------------------------

## Zagłębie Kebabowe's five stands wear their shops' boards and vendor tags.
func _name_zaglebie() -> void:
	for i in _stands.size():
		var shop := Zaglebie.shop(String(_stands[i]["zag"]))
		if not shop.is_empty():
			name_stand(i, String(shop["board"]), String(shop["tag"]))


## Takes every kebab stand out of the picture: for `--solo` shots (main.gd), where nothing but the
## landmark may be drawn (the turntable, tools/turntable.sh). Never called in a normal run.
func clear_stands() -> void:
	_stands.clear()
	_build_stand_tiles()
	for tile in _cart_tiles:
		tile.queue_free()
	_cart_tiles.clear()


## Separate street geometry for the open house shops. The ring, entrance and stand index
## remain the delivery's data. Each culling tile has one mesh and one body with the cart boxes.
func _build_cart_tiles(world: Node3D) -> void:
	var tiles := {}
	var box := BoxShape3D.new()
	box.size = FrontKit.CART
	for stand: Dictionary in _stands:
		if not stand.has("cart"):
			continue
		var p: Vector2 = stand["cart"]
		var key := Vector2i(floori(p.x / 512.0), floori(p.y / 512.0))
		if not tiles.has(key):
			var body := StaticBody3D.new()
			body.name = "KebabCarts"
			body.set_meta(&"solid", &"small_building")
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			tiles[key] = [body, st]
		var tile: Array = tiles[key]
		var at := Vector3(p.x, map.ground_height(p.x, p.y), p.y)
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(FollowCamera.DEFAULT_YAW)), at)
		FrontKit.add_kebab_cart(tile[1], xf, stand["name"], stand["look"])
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.transform = xf.translated(Vector3.UP * box.size.y * 0.5)
		(tile[0] as StaticBody3D).add_child(shape)
	if tiles.is_empty():
		return
	# Keep the street marker readable even when the cutaway opens around the car at the ring.
	var material := _booth_material().duplicate() as Material
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("occlusion_radius", 0.0)
	for tile: Array in tiles.values():
		var mesh := MeshInstance3D.new()
		mesh.mesh = (tile[1] as SurfaceTool).commit()
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var body: StaticBody3D = tile[0]
		body.add_child(mesh)
		world.add_child(body)
		_cart_tiles.append(body)


## The booths nobody named (a check's rig, a stand without a card): one MultiMesh per 512 m tile (made
## again when a stand is named). The game's own map leaves none: check_delivery's fronts.
func _build_stand_tiles() -> void:
	for t in _stand_tiles:
		t.queue_free()
	_stand_tiles.clear()
	if _world == null or _stand_mesh == null:
		return
	var tiles := {}
	for st in _stands:
		if st["name"] != "" or bool(st.get("gone", false)) or bool(st.get("pav", false)):
			continue
		var o: Vector3 = (st["xf"] as Transform3D).origin
		var key := Vector2i(floori(o.x / 512.0), floori(o.z / 512.0))
		if not tiles.has(key):
			tiles[key] = []
		(tiles[key] as Array).append(st["xf"])
	for key: Vector2i in tiles:
		var xfs: Array = tiles[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _stand_mesh
		mm.instance_count = xfs.size()
		var box := AABB((xfs[0] as Transform3D).origin, Vector3.ZERO)
		for k in xfs.size():
			mm.set_instance_transform(k, xfs[k])
			box = box.expand((xfs[k] as Transform3D).origin)
		mm.custom_aabb = box.grow(6.0)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "KebabStands"
		mmi.multimesh = mm
		mmi.material_override = _booth_material()
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		# A small prop's sun shadow: on High only, as the map's small casters (main.gd _apply_extras).
		mmi.add_to_group("small_casters", true)
		_world.add_child(mmi)
		_stand_tiles.append(mmi)


## The booths wear the fronts' material (the sign faces light up, the ghost cuts them) when the map has one.
func _booth_material() -> Material:
	var m: Material = map.get("chain_front_material") if map != null else null
	return m if m != null else Models.material()


## The stand whose own sign says `words` (-1: none). A sign, not a distance: a shop's door may be nearer to the
## next stand's place than that stand is.
func stand_named(words: String) -> int:
	for i in _stands.size():
		if _stands[i]["name"] == words:
			return i
	return -1


## Where the stands are (their shops' doors or booths), in their order; a `gone` one is out of anyone's reach.
func stand_points() -> PackedVector2Array:
	var out := PackedVector2Array()
	for st in _stands:
		if bool(st.get("gone", false)):
			out.append(Vector2(1.0e6, 1.0e6))
			continue
		out.append(Vector2(st["at"].x, st["at"].z))
	return out


## Loop couriers: each stand's kiosk as [at, yaw] (the counter faces the road), in their order: the
## couriers waiting there at night (city_life.gd).
func stand_frames() -> Array:
	var out: Array = []
	for st in _stands:
		if bool(st.get("gone", false)):
			out.append([Vector3(1.0e6, 0.0, 1.0e6), 0.0])  # nobody waits where no stand is
			continue
		out.append([st["at"], (st["xf"] as Transform3D).basis.get_euler().y])
	return out


## Stand i gets a name board under KEBAB and its vendor's tag.
func name_stand(i: int, words: String, line_tag: String) -> void:
	if i < 0 or i >= _stands.size():
		return
	if _stands[i]["name"] == words and _stands[i]["tag"] == "":
		_stands[i]["tag"] = line_tag  # its own front already says so (the store table)
	if _stands[i]["name"] != "":
		return
	_stands[i]["name"] = words
	_stands[i]["tag"] = line_tag
	if bool(_stands[i].get("pav", false)):
		_build_stand_tiles()  # a pavilion of the Zagłębie row: its neon fascia names it, no kiosk
		return
	var mi := MeshInstance3D.new()
	mi.name = "NamedStand"
	mi.mesh = FrontKit.kebab_booth(words, String(_stands[i].get("look", "red")))
	mi.material_override = _booth_material()
	mi.add_to_group("small_casters", true)
	(_stands[i]["node"] as Node3D).add_child(mi)
	_build_stand_tiles()


func stand_tag(i: int) -> String:
	return String(_stands[i]["tag"]) if i >= 0 and i < _stands.size() else ""


func tag_stand(i: int, line_tag: String) -> void:
	if i >= 0 and i < _stands.size():
		_stands[i]["tag"] = line_tag


# --- places ---------------------------------------------------------------------------

## Where a job place meets the road: a point on the lane graph's centreline near
## the baked door (a connected road if there is one), the road's direction there,
## the side (unit normal) the place is on, and a free spot on the pavement `half` +
## one of `offsets` metres from the centre (no roof over it, no lane under it). If the
## door's own spot has no room, it looks up to 40 m along the road, then across it.
func _kerb(door: Vector2, at: Vector2, half: float, offsets: Array) -> Dictionary:
	# A stand or a pick-up belongs on a street, not up on a bridge.
	var hit := graph.snap(door, 30.0, Vector2.ZERO, true, true)
	if hit.is_empty():
		hit = graph.snap(door, 30.0, Vector2.ZERO, false, true)
	if hit.is_empty():
		return {}
	var e: int = hit[0]
	for flip in [1.0, -1.0]:
		var tried: Array[float] = []
		for shift in [0.0, 8.0, -8.0, 16.0, -16.0, 24.0, -24.0, 32.0, -32.0, 40.0, -40.0]:
			var s := clampf(float(hit[2]) + shift, graph.e_s0[e] + 2.0, graph.e_s1[e] - 2.0)
			if tried.has(s):
				continue
			tried.append(s)
			var centre := graph.point_at(e, s)
			var dir := graph.direction(e, s)
			var right := Vector2(-dir.y, dir.x)
			var side := right if (at - centre).dot(right) >= 0.0 else -right
			side *= flip
			for off in offsets:
				var p: Vector2 = centre + side * (half + float(off))
				var ground: float = map.terrain_height(p.x, p.y)
				# Free pavement: no roof, no bridge deck overhead, no lane.
				if graph.works_at(p, half) or map.top_height(p.x, p.y, 1.8) > ground + 0.5 or JobPlaces.kerb_has_lane(graph, p):
					continue
				# Cars keep right: on the place's side they drive along `dir` if that side is the right.
				return {"centre": centre, "side": side, "heading": dir if side == right else -dir, "edge": e, "s": s, "spot": p}
	return {}


func _add_stand(p: Dictionary, _mesh: ArrayMesh, world: Node3D) -> void:
	var door: Array = p["door"]
	var half := float(p.get("w", 7.0)) * 0.5
	var k := _kerb(Vector2(door[0], door[1]), Vector2(p["x"], p["z"]), half, [2.4, 1.6, 3.4, 4.4])
	if k.is_empty():
		print("jobs: no room for the kebab stand at %d,%d" % [roundi(float(p["x"])), roundi(float(p["z"]))])
		return
	var spot: Vector2 = k["spot"]
	var side: Vector2 = k["side"]
	# A Zagłębie pavilion (`pav`): the row's building is the shop, so the stand sits at its door
	# on the pavement with no kiosk of its own (no mesh, no body).
	var front: Dictionary = p.get("front", {})
	var gone := bool(p.get("gone", false))
	var pav := bool(p.get("pav", false)) or front.has("at")
	if front.has("at"):
		spot = front["at"]
	elif pav:
		spot = Vector2(door[0], door[1])
	var ring2: Vector2 = k["centre"] + side * maxf(half - 2.0, 0.0)
	var ring3 := Vector3(ring2.x, _road_y(ring2, k["edge"]), ring2.y)
	var at := Vector3(spot.x, map.terrain_height(spot.x, spot.y), spot.y)
	var yaw := atan2(side.x, side.y)  # the counter faces the road
	if front.has("n"):
		yaw = atan2(-front["n"].x, -front["n"].y)  # the shop faces the way its wall does
	var node := Node3D.new()
	# Loop MW-2 (parodies.md 6.1): the stand's kiosk is drawn by its tile's MultiMesh
	# (_build_stand_tiles); a named stand gets a mesh of its own (name_stand).
	# Solid: the car stops at the kiosk.
	if not pav and not gone:
		var body := StaticBody3D.new()
		body.set_meta(&"solid", &"small_building")
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = FrontKit.BOOTH
		shape.shape = box
		shape.position.y = FrontKit.BOOTH.y * 0.5
		body.add_child(shape)
		node.add_child(body)
	# The board's glow at night.
	var halo := MeshInstance3D.new()
	halo.mesh = _stand_halo
	halo.material_override = _halo_mat
	halo.position = Vector3(0, 3.9, 0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.visible = false
	if gone:
		halo.free()
	else:
		halo.add_to_group("night_lights")
		node.add_child(halo)
	world.add_child(node)
	node.global_position = at
	node.rotation.y = yaw
	var marker := _marker(KEBAB_COLOUR, PULL_IN - 1.0)
	world.add_child(marker)
	marker.global_position = ring3
	var open := bool(p.get("open", true))
	marker.visible = open
	_stands.append({"open": open, "ring": ring3, "at": at, "heading": k["heading"], "node": node, "marker": marker, "cool": false,
			"edge": k["edge"], "s": k["s"], "xf": Transform3D(Basis(Vector3.UP, yaw), at), "name": "", "tag": "", "gone": gone,
			"zag": String(p.get("zag", "")), "pav": pav, "id": String(p.get("id", "")), "look": String(front.get("look", "red"))})
	if pav and front.has("at"):
		_stands[-1]["name"] = String(front.get("name", ""))
	elif not gone and String(front.get("name", "")) != "":
		_stands[-1]["own_name"] = String(front["name"])
	if open and pav and p.has("cart"):
		_stands[-1]["cart"] = p["cart"]


## The museum is a landmark, not a shop of the map's data: the guided delivery's ring is found from its corner.
func _add_first_customer() -> void:
	var at := FIRST_DOOR
	var hit := graph.snap(at, 30.0, Vector2.ZERO, true, true, true)
	if hit.is_empty():
		return
	var edge: int = hit[0]
	var s: float = hit[2]
	var kerb_lane := graph.lane_offset(edge, graph.e_lanes[edge] - 1)
	var ring := graph.point_at(edge, s, kerb_lane + 0.75)
	_first_customer = {"id": FIRST_DOOR_ID, "name": FIRST_DOOR_NAME, "door": at, "d": "", "office": false,
			"ring": Vector3(ring.x, _road_y(ring, edge), ring.y), "edge": edge, "s": s, "reached": true,
			"finish": graph.e_b[edge]}


func _add_station(p: Dictionary, world: Node3D) -> void:
	var door: Array = p["door"]
	var half := float(p.get("w", 7.0)) * 0.5
	var k := _kerb(Vector2(door[0], door[1]), Vector2(p["x"], p["z"]), half, [1.2, 2.0, 3.0])
	if k.is_empty():
		return
	var spot: Vector2 = k["spot"]
	var side: Vector2 = k["side"]
	var ring2: Vector2 = k["centre"] + side * maxf(half - 2.0, 0.0)
	var ring3 := Vector3(ring2.x, _road_y(ring2, k["edge"]), ring2.y)
	var person := MeshInstance3D.new()
	person.mesh = Props.person(Color("#3b8f5a"), Color("#2d3442"), true)
	person.material_override = Models.material()
	person.scale = Vector3.ONE * 1.35
	world.add_child(person)
	person.global_position = Vector3(spot.x, map.terrain_height(spot.x, spot.y), spot.y)
	person.rotation.y = atan2(side.x, side.y)
	var marker := _marker(SLOIK_COLOUR, PULL_IN - 1.0)
	world.add_child(marker)
	marker.global_position = ring3
	var dest: Dictionary = p if p.has("dest") else CENTRALNY_DEST
	_stations.append({"ring": ring3, "at": person.global_position, "heading": k["heading"], "person": person,
			"marker": marker, "cool": false, "edge": k["edge"], "s": k["s"], "name": String(p["name"]),
			"dest": dest.get("dest", "powisle"), "dest_pl": dest.get("dest_pl", "Powiśle"),
			"dest_en": dest.get("dest_en", "Powiśle"), "box": dest.get("box", []), "lo": dest.get("lo", 1000.0),
			"hi": dest.get("hi", 2400.0), "tag": dest.get("tag", "centralny")})


## A słoiki station of the OSM data already stands within 150 m of `at` (a later bake that maps
## Gdańska itself must not get a second one).
func _station_near(at: Vector2) -> bool:
	for st in _stations:
		if _flat(Vector3(at.x, 0.0, at.y), st["ring"]) < 150.0:
			return true
	return false


## A circle on the road: "pull in here" (beacon.gd's own; the stand's sign and the minimap mark the
## place from afar). Dashed under colour-safe: something to pick up.
func _marker(tint: Color, radius: float) -> Node3D:
	var circle := Beacon.Circle.new()
	circle.draw(tint, radius, Beacon.Pattern.DASHED)
	return circle


## The player chose this place (the map, the phone, the last receipt's NEXT): its circle is wide and counts at any
## speed. A stand the car only passes keeps PULL_IN and its speed, since its order starts with no card first.
func _picked(place: Dictionary, stand := -1) -> bool:
	return (stand >= 0 and stand == next_stand) or starts.chosen(Vector2(place["ring"].x, place["ring"].z))


## Stand `i`'s circle as wide as its pull-in: the guided first order's (`pinned`) and a chosen one's are wider than the rest.
func _ring_size(i: int) -> void:
	if i < 0 or i >= _stands.size():
		return
	var circle := _stands[i].get("marker") as Beacon.Circle
	var wide := (FIRST_PULL_IN if i == pinned or _picked(_stands[i], i) else PULL_IN) - 1.0
	if circle != null and circle.radius != wide:
		circle.draw(KEBAB_COLOUR, wide, Beacon.Pattern.DASHED)


## The road surface at a point beside lane graph edge e: its own deck (loop 3a, R8: never
## another deck over it) or the ground (a street under a bridge stays on the ground).
func _road_y(p: Vector2, e: int) -> float:
	return graph.surface(e, p)


## The district of the address nearest a point ("praga" across the river).
func _district_near(p: Vector2) -> String:
	var best := INF
	var d := ""
	for a in _addresses:
		var dd: float = (a["at"] as Vector2).distance_squared_to(p)
		if dd < best:
			best = dd
			d = a["d"]
	return d


# --- the flow ---------------------------------------------------------------------------

## Loop 3g-2: the kebab's heat now (0..1; police.gd logs it around a pull-over).
func heat() -> float:
	return _heat


## PT-15 (2026-11-03): a Łuber request card is up (rides.gd OFFER, not "busy"): a rival's
## prompt and Janusz's first-race call wait for it, so two offers never share the screen.
func ride_offered() -> bool:
	return rides != null and rides.offering()


## Loop jobs-2: the Leżak round-up is on (its card included).
func round_busy() -> bool:
	return roundup != null and roundup.busy()


## Loop 2d-1: a kebab or słoiki job of this script's own is on (rides.gd asks this); loop jobs-2:
## or the Leżak round-up.
func own_busy() -> bool:
	return busy() or round_busy()


## Loop MW-4: this script's own job or the "Na czasie" one (its card included) is on: rides.gd
## offers nothing then.
func side_busy() -> bool:
	return own_busy() or (trend != null and not trend.idle())


## The kit's target: the door, while delivering (the arrow, the metres, the minimap's dot, the
## stop assist and the autopilot's car read it through the director).
func has_target() -> bool:
	return stage == Stage.DELIVER


## Beta values: the delivered card's NASTĘPNE points at a stand while nothing else is on. The
## pointer is no run: main.gd shows it after every activity's target, and not under the round-up.
func pointing() -> bool:
	return not round_busy() and _pointing()


## A phone pickup has no customer yet. It borrows the idle status until a real run starts.
signal pickup_failed
var _pickup_up := false


func pickup_status(metres: int, air: bool, goal := Vector3.INF, source := "") -> void:
	if not idle():
		return
	var title := PhoneRules.words("pickup_title")
	var hint := PhoneRules.words("pickup_air" if air else ("pickup_enter" if metres <= 40 else "pickup_drive"))
	_pickup_up = true
	var distance := PhoneRules.words("pickup_metres")
	var cue := PhoneRules.words("pickup_land_short" if air else "pickup_enter_short")
	status(Lang.pick(title[0], title[1]), "", Lang.pick(distance[0], distance[1]) % metres, hint, 0.0, KEBAB_COLOUR, "", {}, false,
			{"job": "pickup", "address": Lang.pick(title[0], title[1]).get_slice(" · ", 1),
			"state": Lang.pick(title[0], title[1]).get_slice(" · ", 0), "urgent": air or metres <= 40,
			"cue": Lang.pick(cue[0], cue[1]), "explain": air, "nav_goal": goal, "nav_source": source})


## Cancelling while coasting into the ring must not immediately start another order.
func leave_pickup(pin: Dictionary) -> void:
	var i := int(pin.get("stand", -1))
	if car != null and stand_open(i) and _flat(car.global_position, _stands[i].ring) < COOL_NEAR:
		_stands[i].cool = true


## Hiding the pickup also disarms a single tap. Never hide a delivery or another run.
func clear_pickup() -> void:
	if _pickup_up:
		_pickup_up = false
		hide_status()


func other_started(_a: Node) -> void:
	clear_pickup()


func keeps_pickup() -> bool:
	return true  # main.gd `_show_target` retires the pin of the stand whose card opens


func _begin() -> void:
	clear_pickup()


## The pickup stand whose kebab card has opened, including while its delivery is under way.
func order_stand(selected := -1) -> Vector2:
	if job != Job.KEBAB or stage == Stage.NONE or (selected >= 0 and selected != int(_order.stand)):
		return Vector2.INF
	var ring: Vector3 = _stands[_order["stand"]]["ring"]
	return Vector2(ring.x, ring.z)


func _pointing() -> bool:
	return idle() and next_stand >= 0 and next_stand < _stands.size()


func target_position() -> Vector3:
	if _pointing():
		return _stands[next_stand]["ring"]
	return _order["ring"]


## Where the car should stop now (stop_assist.gd): the door, or the next stand.
func stop_spot() -> Vector3:
	if pointing():
		return _stands[next_stand]["ring"]
	return _order["ring"] if stage == Stage.DELIVER else Vector3.INF


func stop_reach() -> float:
	return ARRIVE


func target_colour() -> Color:
	return KEBAB_COLOUR if job == Job.KEBAB or _pointing() else SLOIK_COLOUR


## Only a card on the screen (a ring, a request) kept the last `_free` from being true: no pickup under it, but
## the way to the stand stays for when it goes.
var _card_only := false


## Nothing else on: no rescue call's card or rescue run (the director's `rescue_busy`; TD-3, F
## 2026-11-15: its card holds the deliveries as its run does), no race, not flying.
func _free() -> bool:
	_card_only = false
	if flying or bool(rescue_busy.call()):
		return false
	if others_busy.is_valid() and idle() and bool(others_busy.call()):
		return false  # story_quests.gd: a questline (boat race, rave...) is on
	if idle() and (bool(order_holds_offers.call()) or (chosen_pin.is_valid() and bool(chosen_pin.call().get("taken", false)))) \
			and _held_place().is_empty():
		return false  # the player is on the way to reserved work or a chosen start
	if rides != null and rides.busy():
		return false  # loop 2d-1: one activity at a time
	if trend != null and trend.busy():
		return false  # loop MW-4
	if round_busy():
		return false  # loop jobs-2
	if rivals != null and rivals.busy():
		return false
	_card_only = idle() and hud != null and hud.cards_up()
	return not _card_only  # no offer over a result or win card (2026-11-08)


func _process(dt: float) -> void:
	if graph == null:
		return
	var t0 := Time.get_ticks_usec()
	super._process(dt)
	last_usec = Time.get_ticks_usec() - t0


## Loop jobs-2: the courier race steps here, whatever the phase.
## (The round-up is an activity of the kit: it steps itself.)
func _tick(dt: float) -> void:
	# Astra bug hunt 2026-12-07 E24: idle ticks let the courier join abandoned route tasks.
	courier.step(dt)
	if _first_client != null and _first_client.step(dt, car.global_position):
		_first_client.queue_free()
		_first_client = null


## No call: a pull-in at a stand or a station starts a job (`_look_for_work`).
func _idle_tick(dt: float) -> void:
	if flying and not _flew:
		for stand: Dictionary in _stands:
			stand["cool"] = false
		for station: Dictionary in _stations:
			station["cool"] = false
	_flew = flying
	_look_for_work()
	_route_tick(dt)


func _run_tick(dt: float) -> void:
	match stage:
		Stage.ORDER:
			_order_tick()
		Stage.DELIVER:
			_deliver_tick(dt)
			_route_tick(dt)
		Stage.RESULT:
			var life := float(_opening.get("life", FIRST_RECEIPT_LIFE if _choice_next else RESULT_LIFE))
			if _t > life or _flat(car.global_position, _result_at) > RESULT_OFF:
				print("jobs: the result card went by itself (%s)" % ("%.0f s" % _t if _t > life else "drove off"))
				_close_result()


const STAND_NEAR := 100.0  ## m from the car inside which a stand is looked at in every frame
var _stand_turn := 0


func _look_for_work() -> void:
	_welcome()
	var free := _free()
	var held := _held_place()
	_show_places(free, not is_same(held, _shown_for))
	if not free:
		if next_stand >= 0 and not _card_only:
			# Something else is on now: the pointer to the next stand goes, and its route (unless the
			# other activity has drawn its own since: hud.gd's owner rule).
			print("jobs: the pointer to stand %d went (another activity)" % next_stand)
			clear_next_stand()
		return
	if first_hold:
		return  # the controls card holds pickups
	if idle() and call_first.is_valid() and bool(call_first.call()):
		return  # Kebabulo's opening call comes first
	var p := car.global_position
	var speed: float = car.vel.length()
	var slow: bool = speed < PULL_IN_SPEED
	# The far stands' circles take turns, one a frame, so a new stand adds next to nothing to a frame.
	_stand_turn = (_stand_turn + 1) % maxi(1, _stands.size())
	for i in _stands.size():
		var s := _stands[i]
		if not bool(s["open"]) or (first_only and i != pinned) or not (held.is_empty() or is_same(s, held)):
			continue
		var ring: Vector3 = s["ring"]
		if absf(ring.x - p.x) > STAND_NEAR or absf(ring.z - p.z) > STAND_NEAR:
			s["cool"] = false
			if i == _stand_turn:
				_ring_size(i)
			continue
		var d := _flat(p, ring)
		_ring_size(i)
		if s["cool"]:
			s["cool"] = d < 25.0
		elif pulls_in(d, speed, i == pinned) or (d < FIRST_PULL_IN and _picked(s, i)):
			starts.rest(Vector2(s["ring"].x, s["ring"].z))
			_begin_kebab(i, _orders)
			return
	if first_only:
		return
	for st in _stations:
		if not (held.is_empty() or is_same(st, held)):
			continue
		var d := _flat(p, st["ring"])
		if st["cool"]:
			st["cool"] = d < 25.0
		elif (d < PULL_IN and slow) or (d < FIRST_PULL_IN and _picked(st)):
			starts.rest(Vector2(st["ring"].x, st["ring"].z))
			_station = st
			_begin_sloik(_orders)
			return


## The stand or station reserved by GŁODNO, START on the map or Kebabulo's short order.
## Until the car is there no other one glows or takes the car (F 2026-12-27: what is taken comes first).
func _held_place() -> Dictionary:
	var pin: Dictionary = chosen_pin.call() if chosen_pin.is_valid() else {}
	if pin.get("order", false):
		var i := int(pin.get("stand", -1))
		return _stands[i] if stand_open(i) else _nowhere
	if pin.get("taken", false) and str(pin.get("group", "")) in ["kebab", "sloik"]:
		for place: Dictionary in _stands + _stations:
			if Vector2(place["ring"].x, place["ring"].z).distance_to(pin["at"]) < 1.0 and bool(place.get("open", true)):
				return place
	if _short_stand >= 0 and _short_stand == next_stand and stand_open(_short_stand):
		return _stands[_short_stand]
	return _nowhere


var _nowhere := {}
var _shown_for := _nowhere


## PR 4: the notebook's places not found yet (their map points), for the pick's bonus and the
## order card's hint; none without the notebook.
func _unfound_places() -> PackedVector2Array:
	var out := PackedVector2Array()
	if _ctx_ref == null or _ctx_ref.notes == null or wallet == null:
		return out
	for p: Dictionary in _ctx_ref.notes.places:
		var at: Variant = p.get("at", Vector2.INF)
		if at is Vector2 and at != Vector2.INF and not wallet.notes.has(String(p["id"])):
			out.append(at)
	return out


## A car `d` m from a stand's ring at `speed` m/s pulls in there (an order starts): within PULL_IN under
## PULL_IN_SPEED, or for the guided first order (`first`) within FIRST_PULL_IN under FIRST_PULL_IN_SPEED.
static func pulls_in(d: float, speed: float, first: bool) -> bool:
	if first:
		return d < FIRST_PULL_IN and speed < FIRST_PULL_IN_SPEED
	return d < PULL_IN and speed < PULL_IN_SPEED


## What an open order's card does this look (`_order_tick`): "go" (the drive starts), "drop" (the
## guided first order goes back quietly, `drop_quiet`) or "" (it waits). Driving `far` off the stand
## takes an ordinary order (PT-13), but the guided first one is let go: B20-6 (F 2026-12-08: "if the
## player ignores the kebab, drives away, cancel it and go to Kebabulo's call"); before, it was
## taken, so a player who never pressed GO was sent to a door (bug hunt 10 Dec A09). Staying parked
## through the countdown (`expired`) still takes it: the button counts down to that. Pure: the check.
static func order_step(first: bool, far: bool, expired: bool, asks := false) -> String:
	if far:
		return "drop" if first else "go"
	if expired:
		return "drop" if asks else "go"
	return ""


## The map and the phone share the activity checks. Both can be opened in flight.
func places_available() -> bool:
	return idle() and not bool(rescue_busy.call()) and (rides == null or not rides.busy()) \
			and (trend == null or not trend.busy()) and not round_busy() and (rivals == null or not rivals.busy())


## G12 part 2: the job places the ZADANIA list may name now ([{group, at (map x, z), name [pl, en],
## colour}]): the kebab stands and słoiki stations while no job, ride, rescue or race is on (the
## helicopter too: the list is for planning), the Leżak depots while they are out (night).
## GŁODNO is for immediate pickup. A stand waiting for the car to leave is still a map place.
func offer_places(pickup := false) -> Array:
	var out: Array = []
	if not places_available():
		return out
	for s in _stands:
		if not bool(s["open"]) or (pickup and s["cool"]):
			continue
		var who: String = "Kebab 24h" if s["name"] == "" else String(s["name"]).capitalize()
		out.append({"group": "kebab", "at": Vector2(s["ring"].x, s["ring"].z), "colour": KEBAB_COLOUR,
				"name": ["Kebab · %s" % who, "Kebab · %s" % who]})
	for st in _stations:
		out.append({"group": "sloik", "at": Vector2(st["ring"].x, st["ring"].z), "colour": SLOIK_COLOUR,
				"name": ["Słoiki · %s" % st["name"], "Jars · %s" % st["name"]]})
	if roundup != null and roundup._shown:
		for q: Vector2 in roundup.depot_points():
			out.append({"group": "lezak", "at": q, "colour": roundup.COLOUR,
					"name": ["Leżaki · zbiórka", "Leżak round-up"]})
	return out


## PLAY NOW's START at the stand or station with its ring at `at` (play_start.gd): it takes the car at once,
## also when the last order from there has only just ended (`cool` waits for the car to drive off).
func warm(at: Vector2) -> void:
	for place: Dictionary in _stands + _stations:
		if Vector2(place["ring"].x, place["ring"].z).distance_to(at) < 1.0:
			place["cool"] = false


## Circles and minimap squares for the job places while nothing else runs.
func _show_places(on: bool, again := false) -> void:
	if _places_safe != Access.color_safe:  # switched in Settings: the circles change shape
		_places_safe = Access.color_safe
		for place: Dictionary in _stands + _stations:
			(place["marker"] as Beacon.Circle).refresh()
	if on == _places_shown and not again:
		return
	_places_shown = on
	_shown_for = _held_place()
	var held: Variant = _stands[pinned] if pinned >= 0 and pinned < _stands.size() else null
	for s in _stands:
		(s["marker"] as Node3D).visible = on and bool(s["open"]) and not (first_hold and s == held) and (_shown_for.is_empty() or is_same(s, _shown_for))
	for st in _stations:
		(st["marker"] as Node3D).visible = on and (_shown_for.is_empty() or is_same(st, _shown_for))
	# The places' marks on the minimap and the full map (map_markers.gd, TD-13: "jobs" owns these;
	# the round-up's pins during its run are its own).
	var marks: Array[Dictionary] = []
	if on:
		for s in _stands:
			if not bool(s["open"]):
				continue
			marks.append({"layer": MapMarkers.Layer.JOB, "at": Vector2(s["ring"].x, s["ring"].z), "colour": KEBAB_COLOUR, "shape": MapIcons.POI_KEBAB, "group": "kebab"})
		for st in _stations:
			marks.append({"layer": MapMarkers.Layer.JOB, "at": Vector2(st["ring"].x, st["ring"].z), "colour": SLOIK_COLOUR, "shape": MapIcons.POI_STATION, "group": "sloik"})
	# The free-ride boat at the start pontoon (boat_race.gd): its mark stays with the places.
	if on and boat_spot != Vector2.INF:
		marks.append({"layer": MapMarkers.Layer.JOB, "at": boat_spot, "colour": BOAT_COLOUR, "shape": MapIcons.POI_BOAT, "group": "boat"})
	# Loop jobs-2: the Leżak depots at night.
	if roundup != null and roundup._shown and not round_busy():
		for q: Vector2 in roundup.depot_points():
			marks.append({"layer": MapMarkers.Layer.JOB, "at": q, "colour": roundup.COLOUR, "shape": MapIcons.POI_DEPOT, "group": "lezak"})
	hud.markers.put_all("jobs", marks)


## Loop jobs-2: the round-up's depots came on or went (night, a job): the minimap squares again.
func depots_shown(_on: bool) -> void:
	if not round_busy():
		_show_places(_places_shown, true)


## Loop jobs-2: the round-up is over: the places' squares at the next look.
func places_dirty() -> void:
	_places_shown = not _free()
	_show_places(not _places_shown)


## Other activities stop offering themselves while a job runs.
func _claim() -> void:
	_show_places(false)
	hud.hide_pill()
	hud.hide_challenge()


## Back to idle (the kit took down the status line, the card and the ring): the calls ring again,
## the newcomers stand at their stations, the test run's ghost and the route go.
func _ended() -> void:
	if _first_client != null and not _first_client.handed_over:
		_first_client.queue_free()
		_first_client = null
	if _first_receipt_open:
		_first_receipt_open = false
		first_receipt_changed.emit(false)
	_next_offer = {}
	_opening = {}
	_choice_next = false
	_cool_places_near_car()
	stage = Stage.NONE
	job = Job.NONE
	for st in _stations:
		(st["person"] as Node3D).visible = true
	_remove_ghost()
	if next_stand < 0:
		_route_off(true)


## F 2026-11-25 ("it showed me the next kebab at once", "spams the kebab"): a job that ends leaves
## the car at a customer's door, often by another stand, and a pull-in under PULL_IN_SPEED m/s
## started the next order the moment the result card went. Every stand and station within
## COOL_NEAR m of the car now waits until the car has driven off (the `cool` rule of
## `_look_for_work`), the same as after NOT NOW.
const COOL_NEAR := 30.0

func _cool_places_near_car() -> void:
	if car == null:
		return
	var p := car.global_position
	# A drop at the counter must wait for a fresh approach, just like NOT NOW.
	# A live GŁODNO reservation at a different counter still promises immediate pickup.
	var reserved := _held_place()
	var own: Dictionary = {}
	if job == Job.KEBAB and _order.has("stand") and int(_order["stand"]) < _stands.size():
		own = _stands[int(_order["stand"])]
	elif job == Job.SLOIK and not _station.is_empty():
		own = _station
	for place: Dictionary in _stands + _stations:
		if is_same(place, own):
			if end_how == "done":
				continue
		elif is_same(place, reserved):
			continue
		if _flat(p, place["ring"]) < COOL_NEAR:
			place["cool"] = true


# --- the route on the minimap (beta values, 2026-11-04) -----------------------------------------

## Walks the minimap's route again from the car now and then (route_line.gd).
func _route_tick(dt: float) -> void:
	if not _route.active():
		return
	var heading := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	if _route.update(Vector2(car.global_position.x, car.global_position.z), heading, dt, car.global_position.y):
		publish_route(_route.points, target_colour(), "jobs", _route.ids, target_position())
		_route_on = true
		if first_guided and stage == Stage.DELIVER and not _order.get("turn_spoken", false) \
				and _order.get("id") == FIRST_DOOR_ID and _flat(car.global_position, target_position()) <= FIRST_LINE_M:
			_order["turn_spoken"] = true
			var cue := StoryArc.words("first_turn")
			hud.toast(cue[0], cue[1], Messages.QUEST_LINE)


## The next turn of the delivery's own route (target_route.gd `next_turn`), {} while another is shown.
func first_turn() -> Dictionary:
	var guide := get_tree().get_first_node_in_group("route_guide") if is_inside_tree() else null
	if guide == null or stage != Stage.DELIVER:
		return {}
	var shown: PackedVector2Array = guide.call("shown_route")
	return guide.call("next_turn") if not shown.is_empty() and shown[-1] == _route.goal_tail() else {}


## The route to `ring3` on lane point (e, s), or (not `reached`, over the river) to node `last`.
func _route_to(e: int, s: float, ring3: Vector3, reached := true, last := -1) -> void:
	var tail := Vector2(ring3.x, ring3.z)
	if reached and e >= 0:
		_route.to_lane(e, s, tail)
	elif last >= 0:
		_route.to_node(last, tail)
	else:
		_route.clear()
		return
	_route_tick(RouteLine.REFRESH)
	print("jobs: route on the minimap to %d,%d, %d points" % [roundi(ring3.x), roundi(ring3.z), _route.points.size()])


## The route goes; `hud_too`: off the minimap as well (unless another activity drew one since).
func _route_off(hud_too: bool) -> void:
	_route.clear()
	if _route_on and hud_too:
		hud.clear_minimap_route("jobs")
	_route_on = false


## Gives up NASTĘPNE's route when another destination takes over.
func clear_next_stand() -> void:
	_short_stand = -1
	if next_stand >= 0:
		next_stand = -1
		_route_off(true)


## Use the street for an unbranded counter. Keep the same id as its QUESTS row.
func stand_entry(i: int) -> Dictionary:
	if not stand_open(i):
		return {}
	var st := _stands[i]
	var at := Vector2(st["ring"].x, st["ring"].z)
	var who := str(st["name"]).capitalize()
	if who.is_empty() and graph != null and int(st.get("edge", -1)) >= 0:
		who = graph.e_name[st["edge"]]
	if who.is_empty():
		who = "24h"
	var w := PhoneRules.words("stand")
	var entry := PhoneRules.Lines.place_entry({"group": "kebab", "at": at, "colour": KEBAB_COLOUR,
			"name": [w[0] % who, w[1] % who]})
	entry["stand"] = i
	return entry


## One search from the vehicle, never through off-map links. The helicopter can fly straight
## to a stand. A tap checks just the named counter, even if another is nearer by then.
func stand_trips(from: Vector2, air := false, only := -1, suggest := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hit := []
	var dist := PackedFloat32Array()
	if not air:
		if graph == null or car == null:
			return out
		var heading := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
		# Use the drawn route's lane lookup, including the car's level on stacked roads.
		hit = _route.snap_car(from, heading, car.global_position.y)
		if hit.is_empty():
			return out
		dist = graph.distances_from(graph.e_b[hit[0]], false)
	for i in _stands.size():
		if (only >= 0 and i != only) or not stand_open(i) or _stands[i]["cool"]:
			continue
		var st := _stands[i]
		var entry := stand_entry(i)
		var at: Vector2 = entry["at"]
		if not at.is_finite():
			continue
		if not air:
			var e := int(st["edge"])
			var along := float(st["s"])
			var road := graph.trip(dist, hit[0], hit[2], e, along)
			if not is_finite(road):
				continue
			entry["road"] = road
			# A stand beside the delivery door will cool down when the receipt closes.
			if suggest and not idle() and from.distance_to(at) < COOL_NEAR:
				continue
		out.append(entry)
	return out


func _car_at() -> Vector2:
	return Vector2(car.global_position.x, car.global_position.z)


## The nearest road trip sets the window in which an unseen stand or a record can win.
func preview_stand() -> Dictionary:
	if car == null or flying or car.get("in_water") == true:
		return {}
	var records := {}
	if wallet != null and "best" in wallet:
		for key: String in wallet.best:
			if key.begins_with("kebab:"):
				records[int(key.get_slice(":", 1))] = true
	var trips := stand_trips(_car_at(), false, -1, true)
	var nearest := INF
	for entry in trips:
		nearest = minf(nearest, entry["road"])
	var limit := nearest + JobPlaces.STAND_MARGIN
	if nearest <= JobPlaces.PICKUP_MAX:
		limit = minf(limit, JobPlaces.PICKUP_MAX)
	var best := {}
	var rank := 3
	for entry in trips:
		if float(entry["road"]) > limit:
			continue
		var cell := JobPlaces.seen_cell(entry["at"])
		var seen: bool = wallet != null and wallet.has_method("seen") and wallet.seen(cell)
		var group := 1 if records.has(entry["stand"]) else (2 if seen else 0)
		if group < rank or (group == rank and entry["road"] < best["road"]):
			rank = group
			best = entry
	return best


func stand_available(entry: Dictionary, from: Vector2, air: bool) -> bool:
	var i := int(entry.get("stand", -1))
	if not stand_open(i):
		return false
	var trips := stand_trips(from, air, i)
	return not trips.is_empty() and trips[0]["at"] == entry["at"] and trips[0]["id"] == entry["id"]


## An explicit offer stays exact. A direct request without a preview uses the nearest open stand.
func point_next_stand(offer := {}) -> int:
	var entry: Dictionary = offer
	if entry.is_empty():
		for trip in stand_trips(_car_at()):
			if entry.is_empty() or trip["road"] < entry["road"]:
				entry = trip
		if entry.is_empty():
			return -1
	elif not idle() or not _free() or car.get("in_water") == true or (chosen_pin.is_valid() and not chosen_pin.call().is_empty()) \
			or not stand_available(entry, _car_at(), false):
		return -1
	next_stand = entry["stand"]
	_short_stand = -1
	var st := _stands[next_stand]
	_route_to(int(st["edge"]), float(st["s"]), st["ring"])
	var line := PhoneRules.trip_line(entry)
	hud.toast(line[0], line[1])
	return next_stand


## The nearest open stand for a short order (`stand_trips`' entry with its "road"), {} when none is near.
func short_offer() -> Dictionary:
	var best := {}
	if car == null:
		return best
	for trip in stand_trips(_car_at()):
		if float(trip["road"]) <= SHORT_STAND and (best.is_empty() or trip["road"] < best["road"]):
			best = trip
	return best


## Leads to that stand; its next order stays short and ends near here. False when it can't start now.
func take_short(offer: Dictionary) -> bool:
	if offer.is_empty() or point_next_stand(offer) < 0:
		return false
	_short_stand = next_stand
	var ring: Vector3 = _stands[next_stand]["ring"]
	var at := Vector2(ring.x, ring.z)
	_short_home = _car_at() if _car_at().distance_to(at) <= SHORT_HOME else at
	return true


## The player is on the way to that stand: the roadside offers wait (first10.gd `_hold_offers`).
func short_on() -> bool:
	return _short_stand >= 0 and pointing()


# --- kebab -------------------------------------------------------------------------------

## Order n from stand i (the same n always gives the same order). The guided first order uses first_pick.
func _make_kebab_order(i: int, n: int, first := false) -> Dictionary:
	var s := _stands[i]
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7907 + i * 131 + 3
	# Now and then the customer is across the river from the stand.
	var want_across := rng.randf() < 0.3 and not first
	var from := Vector2(s["ring"].x, s["ring"].z)
	var pick := first_pick(i) if first else (_short_pick(i, rng) if i == _short_stand else {})
	var zag: String = s["zag"]
	var lo := _least_road(zag)
	if pick.is_empty():
		var dist := graph.distances_from(graph.e_b[s["edge"]], false)
		var bank := func(a: Dictionary) -> bool: return want_across == ((a["d"] == "praga") != bool(s["across"]))
		pick = _pick_address(s["edge"], s["s"], from, lo, JobPlaces.DELIVERY_MAX, rng, bank, 0.0, false, true, true, dist)
		if pick.is_empty():
			pick = _pick_address(s["edge"], s["s"], from, lo, JobPlaces.DELIVERY_MAX, rng,
					func(_a: Dictionary) -> bool: return true, 0.0, false, true, true, dist)
		if pick.is_empty():
			pick = _pick_address(s["edge"], s["s"], from, maxf(lo, JobPlaces.DELIVERY_MAX), _delivery_ceiling(lo), rng,
					func(_a: Dictionary) -> bool: return true, 0.0, false, true, true, dist)
	if pick.is_empty():
		return {}
	var across: bool = (pick["d"] == "praga") != bool(s["across"])
	var kind := "praga" if pick["d"] == "praga" else ("office" if pick["office"] else String(pick["d"]))
	# Across the river the customer's line says so; elsewhere any line that fits.
	var l: Array = dialogue.line("kebab_order", kind, across)
	var customer: String = dialogue.notes(l).get("customer", CUSTOMERS[rng.randi() % CUSTOMERS.size()])
	# The kebab for the museum's wall: that story is only true at the museum.
	pick["filmed"] = first and first_guided and pick.get("id") == FIRST_DOOR_ID
	pick["customer"] = FIRST_DOOR_CUSTOMER if pick["filmed"] else customer
	pick["line"] = l
	pick["across"] = across
	pick["stand"] = i
	pick["n"] = n
	# A decent drive takes about this long; the kebab is lukewarm by then.
	pick["fair"] = (25.0 + float(pick["road"]) / 8.0) * Zaglebie.fair(zag, false)
	pick["zag"] = zag
	pick["premium"] = false
	pick["first"] = first
	return pick


## The short order's door: near the place where the player chose it ({}: the ordinary pick).
func _short_pick(i: int, rng: RandomNumberGenerator) -> Dictionary:
	var s := _stands[i]
	return _pick_address(s["edge"], s["s"], Vector2(s["ring"].x, s["ring"].z), JobPlaces.DELIVERY_MIN, JobPlaces.DELIVERY_MAX, rng,
			func(a: Dictionary) -> bool: return a["d"] != "praga" and (a["door"] as Vector2).distance_to(_short_home) <= SHORT_HOME,
			0.0, true)


## Sort the doors into cells at setup; the dearer lookups wait for a pick. Checks can also supply their own address book before a pick.
func _index_addresses() -> void:
	if _indexed_graph != graph:
		_indexed_graph = graph
		_from_anchor.clear()
		_to_anchor.clear()
	_indexed_addresses = _addresses
	_indexed_count = _addresses.size()
	_address_cells.clear()
	_address_lanes.clear()
	_address_junctions.clear()
	_address_nodes.clear()
	for i in graph.node_pos.size():
		if graph.node_scc[i] != 0 and graph.node_access[i] == 0:
			var cell := Vector2i((graph.node_pos[i] / ADDRESS_CELL).floor())
			(_address_nodes.get_or_add(cell, []) as Array).append(i)
	for i in _addresses.size():
		var door: Vector2 = _addresses[i]["door"]
		if not graph.in_play(door):
			continue
		var cell := Vector2i((door / ADDRESS_CELL).floor())
		(_address_cells.get_or_add(cell, []) as Array).append(i)


## A door's lane, found on first use: snapping the whole address book would slow every map load.
func _address_lane(door: Vector2) -> Array:
	if not _address_lanes.has(door):
		_address_lanes[door] = graph.snap(door, 30.0)
	return _address_lanes[door]


## The fallback junction must match nearest_node, including its tie-break in graph order.
## A junction closer than one cell's width is guaranteed to be in this square.
func _address_junction(door: Vector2) -> int:
	if _address_junctions.has(door):
		return _address_junctions[door]
	var cell := Vector2i((door / ADDRESS_CELL).floor())
	var best := -1
	var distance := ADDRESS_CELL * ADDRESS_CELL
	for y in range(cell.y - 1, cell.y + 2):
		for x in range(cell.x - 1, cell.x + 2):
			var nodes: Array = _address_nodes.get(Vector2i(x, y), [])
			for n: int in nodes:
				var d := door.distance_squared_to(graph.node_pos[n])
				if d < distance or (d == distance and n < best):
					best = n
					distance = d
	if best < 0:
		best = graph.nearest_node(door)
	_address_junctions[door] = best
	return best


## Doors in the query's bounding square, in address-book order. The picker does the exact checks.
func _address_candidates(at: Vector2, radius: float) -> Array[Dictionary]:
	if _indexed_graph != graph or _indexed_count != _addresses.size() or not is_same(_indexed_addresses, _addresses):
		_index_addresses()
	var low := Vector2i(((at - Vector2.ONE * radius) / ADDRESS_CELL).floor())
	var high := Vector2i(((at + Vector2.ONE * radius) / ADDRESS_CELL).floor())
	if (high.x - low.x + 1) * (high.y - low.y + 1) >= _address_cells.size():
		return _addresses
	var ids := PackedInt32Array()
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var cell: Vector2i = Vector2i(x, y)
			if _address_cells.has(cell):
				ids.append_array(_address_cells[cell])
	ids.sort()
	var out: Array[Dictionary] = []
	for i in ids:
		out.append(_addresses[i])
	return out


## An address `lo`-`hi` metres by road from lane point (e, s) that passes `test`,
## picked with `rng`; with its door's ring, the trip length and the way there.
## Loop 3h slice 4: `aim` > 0 looks at every fitting address (up to 400, unshuffled) and returns
## the one whose trip is nearest `aim` m (the guided first order).
## `reached_only`: only doors the lane graph reaches (a ŁUBER drop-off). `discover` false keeps the
## first fit (słoiki: their stations' own districts, not the discover rule).
## `exhaustive` checks beyond the usual sample before ruling out an entire distance band.
## `around` and `radius` can narrow the shortlist when the test already requires a local destination.
## With bounded distances, `complete` can check whether an apparent off-lane fallback is actually
## reachable by lane outside the band.
func _pick_address(e: int, s: float, from: Vector2, lo: float, hi: float, rng: RandomNumberGenerator, test: Callable,
		aim := 0.0, reached_only := false, discover := true, exhaustive := false, distances := PackedFloat32Array(),
		around := Vector2.INF, radius := 0.0, complete := Callable()) -> Dictionary:
	if hi < lo:
		return {}
	# Beta values (2026-11-04): without the off-map links. The player can't drive them (the edge
	# roadworks close every road out), yet ~1 order in 30 counted one: a "1,053 m" trip that was
	# really much longer by the roads on the map, with a clock (and a heat) to match the short one.
	var dist := distances if not distances.is_empty() else graph.distances_from(graph.e_b[e], false)
	var list: Array[Dictionary] = []
	var origin := graph.point_at(e, s) if exhaustive else from
	var near := 0.0 if exhaustive else lo * 0.55
	var far := hi + 30.0 if exhaustive else hi  # The door may be off its snapped lane.
	var limited := around != Vector2.INF and radius < far
	for a in _address_candidates(around if limited else origin, radius if limited else far):
		var door: Vector2 = a["door"]
		var d := door.distance_to(origin)
		# 2026-11-22: never a door at the map's edge (lane_graph.gd `in_play`, TARGET_PAD m in).
		if d >= near and d <= far and graph.in_play(door) and test.call(a):
			list.append(a)
	# Shuffle with the order's own random numbers.
	if aim <= 0.0:
		for k in range(list.size() - 1, 0, -1):
			var j := rng.randi() % (k + 1)
			var t := list[k]
			list[k] = list[j]
			list[j] = t
	var best: Dictionary = {}
	# Discover jobs PR 2: up to JobPlaces.POOL fitting doors, then one of the best TOP by how well
	# built the way there is and the door's street (job_places.gd); without the sites, the first fits.
	var scored := discover and aim <= 0.0 and places.ready
	var pool: Array = []
	# PR 4: what the player has seen (the save's visited map) and the notebook's places not found yet.
	var seen_fn: Callable = wallet.seen if wallet != null and wallet.has_method("seen") else Callable()
	var novelty_w := 0.0
	var unfound := PackedVector2Array()
	var limit := list.size() if exhaustive else mini(list.size(), 400 if aim > 0.0 else 80)
	for k in limit:
		var a := list[k]
		var door: Vector2 = a["door"]
		var hit := _address_lane(door)
		if hit.is_empty():
			continue
		var road := graph.trip(dist, e, s, hit[0], hit[2])
		var reached := road < INF
		if reached_only and not reached:
			continue
		var last: int = graph.e_b[hit[0]]
		if not reached:
			# The little streets over the river join the network outside the map: drive
			# to the connected junction nearest the door, then the last stretch.
			last = _address_junction(door)
			if last < 0 or dist[last] >= INF:
				continue
			road = (graph.e_len[e] - s) + dist[last] + graph.node_pos[last].distance_to(door) * 1.3
		if road < lo or road > hi:
			continue
		if not reached and complete.is_valid():
			var source := graph.e_b[e]
			var target := graph.e_a[hit[0]]
			if _to_anchor.is_empty():
				var anchor := graph.nearest_node(Vector2.ZERO)
				_from_anchor = JobPlaces.junction_reach(graph, anchor, false)
				_to_anchor = JobPlaces.junction_reach(graph, anchor, true)
			if _to_anchor[source] and _from_anchor[target]:
				continue
			# If the anchor can reach the source but cannot reach the target, the
			# source cannot reach the target either. Only the undecided case needs a search.
			if not _from_anchor[source] or _from_anchor[target]:
				var full: PackedFloat32Array = complete.call()
				if is_finite(full[target]):
					continue
		var out: Dictionary = a.duplicate()
		var side: Vector2 = ((a["at"] as Vector2) - door).normalized()
		var ring2 := door + side * 2.0
		out["ring"] = Vector3(ring2.x, _road_y(ring2, hit[0]), ring2.y)
		out["road"] = road
		out["edge"] = hit[0]
		out["s"] = hit[2]
		out["reached"] = reached
		out["finish"] = last
		if scored:
			if pool.is_empty():
				novelty_w = places.novelty(seen_fn)
				unfound = _unfound_places()
			var share := 0.0
			var cells := {}
			if reached and hit[0] == e and float(hit[2]) >= s:
				share = places.edge_share(graph, e, s, float(hit[2]), cells)
			elif reached:
				share = places.trip_share(graph, dist, e, s, graph.e_a[hit[0]], hit[0], hit[2], cells)
			else:
				share = places.trip_share(graph, dist, e, s, last, -1, 0.0, cells, door)
			if share < 0.0:
				# The way could not be walked back: it counts as unbuilt, with no new squares.
				share = 0.0
				cells.clear()
			var fresh := 0
			for c: int in cells:
				if not seen_fn.is_valid() or not seen_fn.call(c):
					fresh += 1
			var new_share := float(fresh) / float(maxi(cells.size(), 1))
			var near_place := false
			for q in unfound:
				if q.distance_to(door) <= JobPlaces.PLACE_NEAR:
					near_place = true
					break
			out["built"] = share
			out["new"] = new_share
			out["near_place"] = near_place
			pool.append([JobPlaces.score(share, places.detail(door), new_share, novelty_w, near_place), out])
			if pool.size() >= JobPlaces.POOL:
				break
			continue
		if aim <= 0.0:
			return out
		if best.is_empty() or absf(road - aim) < absf(float(best["road"]) - aim):
			best = out
	if scored and not pool.is_empty():
		pool.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
		return pool[rng.randi() % mini(JobPlaces.TOP, pool.size())][1]
	return best


func _begin_kebab(i: int, n: int) -> void:
	# The one door every order start goes through: a closed stand (the stands file) gives none.
	if not stand_open(i):
		return
	var o := _make_kebab_order(i, n, i == pinned)
	if i == pinned:
		pinned = -1
	if o.is_empty():
		hud.toast("Brak zamówień", "No orders right now")
		_stands[i]["cool"] = true
		var ring: Vector3 = _stands[i]["ring"]
		var pin: Dictionary = chosen_pin.call() if chosen_pin.is_valid() else {}
		if pin.get("order", false) and pin.at == Vector2(ring.x, ring.z) and int(pin.get("stand", i)) == i:
			pickup_failed.emit()
		return
	_orders += 1
	next_stand = -1
	_short_stand = -1
	_route_off(true)
	job = Job.KEBAB
	stage = Stage.ORDER
	start()
	_order = o
	var night_order := _night()
	o["night"] = night_order
	_go_left = -1
	if bool(o.get("first", false)):
		var offset: Vector3 = car.global_position - _stands[i]["ring"]
		first_entered.emit(Vector2(offset.x, offset.z), car.vel.length(), true)
	_said_order = false
	_claim()
	var stand: Node3D = _stands[i]["node"]
	if bool(o.get("first", false)) and first_guided and not autopilot:
		if bool(o["filmed"]) and not _first_film_seen:
			_first_film_seen = true  # an order dropped and taken again doesn't tell it twice
			play_scenes([FIRST_FILMS[0]] as Array[String], _first_handover.bind(i, o))
		else:
			_first_handover(i, o)
		return
	# Loop MW-2: a stand's own vendor lines (zdzich, cienkim, hala, stadium) first.
	var vtag: String = _stands[i]["tag"]
	var who: String = "Kebab 24h" if _stands[i]["name"] == "" else String(_stands[i]["name"]).capitalize()
	dialogue.say(stand, who, "kebab_vendor", vtag, 2.4, KEBAB_COLOUR, 5.2, vtag != "")
	var where := "%s, %s" % [o["customer"], o["name"]]
	var extra := " Across the river (\"basically the centre\")." if o["across"] else ""
	var night := " Night pays ×%.1f." % NIGHT_BONUS if night_order else ""
	var extra_pl := " Za rzeką: „w sumie to centrum”." if o["across"] else ""
	# Discover jobs PR 4: a notebook place not found yet is near the door: the card says so.
	if bool(o.get("near_place", false)):
		var hint: Array = dialogue.line("kebab_discover")
		if hint.size() >= 2:
			extra_pl += " " + String(hint[0])
			extra += " " + String(hint[1])
	var night_pl := (" Nocą ×%s." % ("%.1f" % NIGHT_BONUS).replace(".", ",")) if night_order else ""
	var zag: Dictionary = Zaglebie.shop(String(_stands[i]["zag"]))
	_craft_t = 0.0
	if bool(zag.get("craft", false)):
		# Zagłębie Kebabowe's craft kebab: the card's two buttons are the choice (not GO / NOT NOW).
		o["craft"] = true
		show_card(["ZAMÓWIENIE · ROŻEN · %d m" % roundi(o["road"]), "Craft kebab · %d m" % roundi(o["road"])],
				["Dla: %s.%s Rzemieślnik kroi ręcznie, z zakwasu: poczekaj %d s, a kebab pójdzie ×%s i wolniej stygnie. Albo weź zwykły.%s" % [
				where, extra_pl, roundi(Zaglebie.CRAFT_WAIT), ("%.1f" % Zaglebie.CRAFT_PAY).replace(".", ","), night_pl],
				"For %s.%s Hand-carved, on sourdough: wait %d s and it pays ×%.1f and cools slower. Or take a plain one.%s" % [
				where, extra, roundi(Zaglebie.CRAFT_WAIT), Zaglebie.CRAFT_PAY, night]],
				PackedStringArray(["POCZEKAM", "ZWYKŁY"]))
	else:
		card_ticket = _order_ticket(o, zag)
		show_card(["ZAMÓWIENIE · KEBAB · %d m" % roundi(o["road"]), "Kebab order · %d m" % roundi(o["road"])],
				["Dla: %s.%s Im cieplejszy dojedzie, tym większy napiwek.%s%s" % [where, extra_pl, night_pl,
				(" " + String(zag["set"]) + ": ×%s.") % ("%.2f" % Zaglebie.pay(String(zag["tag"]), false, false)).replace(".", ",")
				if not zag.is_empty() and float(zag["pay"]) > 1.0 else ""],
				"For %s.%s It cools on the way: the hotter, the bigger the tip.%s" % [where, extra, night]],
				PackedStringArray(OFFER_BUTTONS))
	offer_step("order", "shown", "world")
	print("kebab order %d: stand %d -> %s (%s), %d m by road%s" % [n, i, o["name"], o["customer"], roundi(o["road"]),
			", across the river" if o["across"] else ""])
	# The autopilot answers the craft kebab's card: it waits for the hand-carved one (--craft=plain: no).
	if autopilot and bool(o.get("craft", false)):
		card_pressed(1 if craft_plain else 0)
	# Loop jobs-2 (parodies.md 4.3): a courier waiting here may challenge (at night, 1 in 4).
	courier.set_road(float(o["road"]))
	courier.on_order(_stands[i]["at"], o["ring"], n, night_order, int(o["edge"]) if bool(o["reached"]) else -1, float(o["s"]), func() -> void:
		if stage == Stage.ORDER and job == Job.KEBAB:
			_go("courier"), i)


## What an order of `road` metres pays when it arrives hot (a Zagłębie shop's tag, or "" for a plain stand).
func _hot_pay(road: float, zag := "", night: bool = _night()) -> int:
	var hot := roundi(12.0 + road * 0.015) + _tip(1.0, road, zag)
	return roundi(hot * (NIGHT_BONUS if night else 1.0) * Zaglebie.pay(zag, night, false))


## The least and the most a hot kebab from `stand` brings now, by that shop's own pay, tip and shortest trip,
## a customer across the river included: the address is only known at the stand.
func hot_pay_range(stand: int) -> Array[int]:
	var st := _stands[stand]
	var zag := String(st.get("zag", ""))
	var lo := _least_road(zag)
	var hi := JobPlaces.DELIVERY_MAX
	if lo > hi or (graph != null and _pick_address(st["edge"], st["s"], Vector2(st["ring"].x, st["ring"].z),
			lo, hi, RandomNumberGenerator.new(), func(_a: Dictionary) -> bool: return true, 0.0, false, false, true).is_empty()):
		hi = _delivery_ceiling(lo)
		lo = maxf(lo, JobPlaces.DELIVERY_MAX)
	return [_hot_pay(lo, zag), _hot_pay(hi, zag)]


## A shop with its own minimum still gets the full width of the fallback band above it.
static func _delivery_ceiling(lo: float) -> float:
	return maxf(JobPlaces.DELIVERY_FALLBACK_MAX, lo + JobPlaces.DELIVERY_MAX - JobPlaces.DELIVERY_MIN)


## Zagłębie Kebabowe: a shop may send only longer trips (Zestaw Królewski).
func _least_road(zag: String) -> float:
	return maxf(JobPlaces.DELIVERY_MIN, float(Zaglebie.shop(zag).get("min_road", 0.0)))


## Screens v3 (mock 5-zamowienie): the order ticket's parts: the kebab, who and where, the pay if it
## arrives hot, and the distance, the time and what else rides on it as chips.
func _order_ticket(o: Dictionary, zag: Dictionary) -> Dictionary:
	var road: float = o["road"]
	var z := String(zag.get("tag", ""))
	var night := bool(o.get("night", _night()))
	var pay := _hot_pay(road, z, night)
	var chips: Array = [[JobPlaces.delivery_distance(road, true), JobPlaces.delivery_distance(road, false), road > JobPlaces.DELIVERY_MAX],
			QuestBook.fmt("chip_minutes", [maxi(1, ceili(road / 8.3 / 60.0))])]
	if bool(o.get("near_place", false)):
		chips.append(QuestBook.words("chip_discover") + [true])
	if night:
		chips.append(QuestBook.fmt("chip_night", [[("%.1f" % NIGHT_BONUS).replace(".", ","), "%.1f" % NIGHT_BONUS]]) + [true])
	return {"icon": QuestBook.icon("kebab"), "headline": ["%s · %s" % [o["customer"], o["name"]], "%s · %s" % [o["customer"], o["name"]]],
			"sum": "+%d" % pay, "chips": chips, "body": bool(o["across"]) or (not zag.is_empty() and float(zag.get("pay", 1.0)) > 1.0)}


## First minute v3 (F 2026-12-14: "I don't want them to have to accept at once"): the guided first
## order has no ticket to answer. The vendor hands it over with one short line, one line says the job,
## who and where (F: minimal text), and the drive starts at once (`_go("guided")`).
func _first_handover(i: int, o: Dictionary) -> void:
	_go("guided")
	first_delivery_started.emit()
	var ticket: Array = FirstSteps.words("fm_ticket")
	hud.toast(str(ticket[0]) % [o["customer"], o["name"]], str(ticket[1]) % [o["customer"], o["name"]], Messages.QUEST_LINE)
	if not bool(o.get("filmed", false)):  # else Zdzich has said his line in the scene
		var words: Array = FirstSteps.words("fm_handover")
		bubbles.say(_stands[i]["node"], "Zdzich", str(words[0]), str(words[1]), 3.0, KEBAB_COLOUR, 5.2)
	print("kebab order %d: stand %d -> %s (%s), %d m by road, handed over (first minute)" % [_orders, i, o["name"], o["customer"], roundi(o["road"])])


## The order line follows the vendor's; the job goes when the player drives off,
## presses GO, or after a few seconds.
func _order_tick() -> void:
	var at: Vector3 = _stands[_order["stand"]]["ring"] if job == Job.KEBAB else _station["ring"]
	if job == Job.KEBAB and not _said_order and _t > 2.6:
		_said_order = true
		var l: Array = _order["line"]
		if not l.is_empty():
			bubbles.say(_stands[_order["stand"]]["node"], "Kebab 24h", l[0], l[1], 3.5, KEBAB_COLOUR, 5.2)
	if job == Job.KEBAB and _craft_t > 0.0:
		# The craft kebab's wait: done, or the car drove off (then the plain one goes).
		if _t >= _craft_t:
			_order["premium"] = true
			_order["fair"] = float(_order["fair"]) * Zaglebie.CRAFT_FAIR
			_go()
		elif _flat(car.global_position, at) > PULL_IN + 7.0:
			_go()
		return
	var craft := bool(_order.get("craft", false))
	var first: bool = job == Job.KEBAB and bool(_order.get("first", false))
	var asks := first and not autopilot  # onboarding phase 2: the first ticket waits for BIORĘ
	var limit := 4.0 if autopilot else (FIRST_ORDER_WAIT if asks else (14.0 if craft else 9.0))
	if asks:
		_count_down_first(ceili(limit - _t))
	else:
		_count_down(ceili(limit - _t), craft)
	var reach := (FIRST_PULL_IN if first else PULL_IN) + 7.0
	var far := _flat(car.global_position, at) > reach
	match order_step(first, far, _t > limit, asks):
		"go":
			_go("drive_off" if far else "auto")
		"drop":
			close_card()
			drop_quiet("drove_off" if far else "expired")


## The first ticket (onboarding phase 2): no count on BIORĘ; NIE TERAZ counts the last
## FIRST_ORDER_COUNT seconds before the ticket closes by itself (to free driving, not to a door).
func _count_down_first(left: int) -> void:
	if left > FIRST_ORDER_COUNT or left == _go_left or left < 0:
		return
	_go_left = left
	hud.set_card_button(1, "NIE TERAZ · %d" % left, "NOT NOW · %d" % left)


## PT-13 (2026-11-02): the order goes by itself after a few seconds, so the button that will
## happen counts them down ("JEDZIEMY! · 7"; the craft kebab's ZWYKŁY), relabelled once a second.
func _count_down(left: int, craft: bool) -> void:
	if left == _go_left or left < 0:
		return
	_go_left = left
	if craft:
		hud.set_card_button(1, "ZWYKŁY · %d" % left, "PLAIN · %d" % left)
	else:
		hud.set_card_button(0, "BIORĘ · %d" % left, "TAKE · %d" % left)


func attempt_name() -> String:
	match job:
		Job.KEBAB:
			return "kebab"
		Job.SLOIK:
			return "sloik"
	return tag


func _go(source := "tap") -> void:
	commit_run("auto" if autopilot else ("craft" if _craft_t > 0.0 else source))
	_craft_t = 0.0
	stage = Stage.DELIVER
	_clock = 0.0
	close_card()
	var ring3: Vector3 = _order["ring"]
	_best_d = INF
	_best_r = INF
	_reroute_n = 0
	_road_t = 0.0
	_stuck = 0.0
	_first_near = INF
	_come_t = 0.0
	_helped = false
	_comes = 0
	_help_n = 0
	_left_t = 0.0
	_missed = 0
	var filmed := bool(_order.get("filmed", false))
	_beacon.waving = not filmed
	_beacon.recolour(KEBAB_COLOUR if job == Job.KEBAB else SLOIK_COLOUR)
	_beacon.place(ring3, stop_reach() - 0.5, true, not filmed)
	if filmed:
		_first_client = FirstClient.new()
		_first_client.parking = _ctx_ref.soft_things if _ctx_ref != null else null
		add_child(_first_client)
		_first_client.place(map, ring3, FirstClient.APPROACH, true, graph)
	# Beta values: the way there on the minimap (the edge arrow alone points through the blocks).
	_route_to(int(_order["edge"]), float(_order["s"]), ring3, bool(_order["reached"]), int(_order["finish"]))
	if job == Job.KEBAB:
		_heat = start_heat
		_plain_heat = start_heat
		if not bool(_order.get("first", false)):
			_kebab_status(_flat(car.global_position, ring3), heat_hint())
		_beacon.recolour(KEBAB_COLOUR)
		if source != "guided":  # the first minute's ticket already said who waits
			hud.toast("Jedziemy! %s czeka" % _order["customer"], "Go! %s is waiting" % _order["customer"])
	else:
		_jars = JARS - clampi(start_broken, 0, JARS)
		_stress = 0.0
		_have_last = false
		_chat_t = 9.0
		_warn_wait = 0.0
		(_station["person"] as Node3D).visible = false
		_beacon.recolour(SLOIK_COLOUR)
		# Nobody waits at the flat: the passenger rides with you.
		_beacon.place(ring3, ARRIVE - 0.5, true, false)
		hud.toast("Jedź płynnie, bo słoiki się tłuką", "Drive smoothly, the jars break")
	_slide = false


func _deliver_tick(dt: float) -> void:
	_clock += dt
	var target: Vector3 = _order["ring"]
	var p := car.global_position
	var d := _flat(p, target)
	var reach := stop_reach()
	var speed: float = car.vel.length()
	if job == Job.KEBAB and not heat_frozen and not keeps_hot():
		_heat = maxf(0.0, _heat - dt * cool_rate(float(_order["fair"]), has_bag()))
		_plain_heat = maxf(0.0, _plain_heat - dt * cool_rate(float(_order["fair"]), false))
	if d < reach and speed < ARRIVE_SPEED and not flying:
		_arrive()
		return
	if _progress(d, dt):
		return
	# Loop 2e: [Polish, English].
	var hint := ["", ""]
	if flying:
		hint = ["Wyląduj i weź auto: zamówienie jedzie autem", "Land and take the car: the order rides in the car"]
	elif d > 40.0:
		hint = ["Jedź do pomarańczowego światła", "Head for the orange beacon"] if job == Job.KEBAB \
				else ["Jedź do turkusowego światła", "Head for the teal beacon"]
		if job == Job.KEBAB:
			hint = heat_hint()
	elif d < reach:
		# Onboarding pass 19 Dec: one instruction near the door, the coach's own words (tips.json
		# `door_brake`); it read "Stop in the ring", "Pull up inside the r…", "Stop at the door" in 4 s.
		hint = ["Hamuj w kręgu", "Brake in the ring"]
	else:
		hint = ["Stań w kręgu", "Stop in the ring"]
	if job == Job.KEBAB:
		_kebab_status(d, hint)
	else:
		_chat_t -= dt
		if _chat_t <= 0.0 and not bubbles.is_talking(car):
			_chat_t = _rng.randf_range(20.0, 32.0)
			dialogue.say(car, _order["customer"], "passenger", "", 4.5, SLOIK_COLOUR, 2.4)
		if _stress > 0.55 and d > ARRIVE:
			hint = ["Spokojnie! Słoiki dzwonią", "Easy! The jars are rattling"]
		status("SŁOIKI → %s" % _order["name"], _clock_text(_clock), "%d m" % roundi(d),
				hint, _stress, SLOIK_COLOUR, "", {"jars": [_jars, JARS], "shake": clampf(_stress, 0.0, 1.0)}, false,
				{"job": "jars", "address": _order["name"], "customer": _order["customer"], "urgent": flying or d <= 40.0, "cue": _delivery_cue(d, hint)})


## The first line carries the short action. Keep the full instruction in the order facts.
func _delivery_cue(d: float, hint: Array) -> String:
	if not flying and (d < ARRIVE or d > 40.0):
		return Lang.pick(hint[0], hint[1])
	var words := PhoneRules.words("pickup_land_short" if flying else "pickup_stop_short")
	return Lang.pick(words[0], words[1])


## Publish the same cancellable line on GO (tap, drive-off or timer) and every delivery tick.
func _kebab_status(d: float, hint: Array) -> void:
	# The heat word in the player's language (Autopilot 14 Dec: English showed GORĄCY).
	var word := Lang.pick("GORĄCY", "HOT") if _heat >= 0.7 else (Lang.pick("CIEPŁY", "WARM") if _heat >= 0.4 else Lang.pick("ZIMNY", "COLD"))
	var race: Array = courier.hint()
	if not race.is_empty() and not flying and d > ARRIVE:
		hint = race
	status("KEBAB → %s" % _order["name"], "%s %d%%" % [word, roundi(_heat * 100.0)], "%d m" % roundi(d),
			hint, 0.0, KEBAB_COLOUR, courier.badge(), {"heat": _heat}, courier.racing(),
			{"job": "kebab", "address": _order["name"], "customer": _order.get("customer", ""),
			"fair": _order.get("fair", 60.0), "heat_hint": heat_hint(), "heat_frozen": heat_frozen,
			"urgent": flying or d <= 40.0, "cue": _delivery_cue(d, hint), "explain": flying or not race.is_empty()})


## First hour, step 1: the wait since the car last came PROGRESS_STEP m nearer the door, and the
## end it brings (true: the order is gone). The guided first order goes back quietly after
## FIRST_STUCK s; a cold kebab ends with its card after COLD_STUCK s, a słoiki run after SLOIK_STUCK.
func _progress(d: float, dt: float) -> bool:
	var nearer := d < _best_d - PROGRESS_STEP or _best_d == INF
	if nearer:
		_best_d = d
	# By road too (PT-87): closer along the route counts as progress even when the straight line grows.
	_road_t += dt
	var door: Vector3 = _order["ring"]
	# Only a line that ends at this order's door counts: the minimap's route may follow another target.
	if _road_t >= ROAD_SAMPLE and _route.active() and _route.goal_tail().distance_to(Vector2(door.x, door.z)) < 1.0:
		_road_t = 0.0
		var r := _route.road_left(Vector2(car.global_position.x, car.global_position.z),
				Vector2(-sin(car.rotation.y), -cos(car.rotation.y)), car.global_position.y)
		if r < INF and _best_r == INF:
			_best_r = r  # the first sample is only the baseline, not progress
		elif r < _best_r - PROGRESS_STEP:
			_best_r = r
			nearer = true
			_reroute_n = 0
		elif r > _best_r + REROUTE_M:
			# A missed turn: the road left jumped up and stays up. The new road is the baseline, or the best
			# value from before the overshoot could never be beaten and the order would drop (review 15 Dec C12).
			_reroute_n += 1
			if _reroute_n >= 2:
				_best_r = r
				_best_d = d
				_reroute_n = 0
				_missed += 1
		else:
			_reroute_n = 0
	if nearer:
		_stuck = 0.0
		return first_guided and first_on() and not heat_frozen and not flying and _first_help(d, dt)
	if heat_frozen:
		return false  # a police pull-over's card holds the order's clocks, this one too (Astra review v3 F08)
	_stuck += dt
	if first_guided and first_on() and not flying and _first_help(d, dt):
		return true
	if job == Job.KEBAB and bool(_order.get("first", false)) and _stuck >= FIRST_STUCK:
		drop_quiet("stuck")
		return true
	if job == Job.KEBAB and _heat < COLD and _stuck >= COLD_STUCK:
		print("jobs: the cold kebab for %s ended by itself (no closer for %.0f s)" % [_order["customer"], _stuck])
		_abandon("failed")
		return true
	if job == Job.SLOIK and _stuck >= SLOIK_STUCK:
		print("jobs: the słoiki run ended by itself (no closer for %.0f s)" % _stuck)
		_abandon("failed")
		return true
	return false


## A player who stands still or drives away on the guided first order: first the line that shows the way,
## then the customer comes to the road the car is on. No turn is needed there, so it can't be missed twice.
## Who still drives on is let go (true: the order is gone), and Kebabulo's call comes.
func _first_help(d: float, dt: float) -> bool:
	_first_near = minf(_first_near, d)
	_come_t = maxf(0.0, _come_t - dt)
	var away := d - _first_near
	if _comes < FIRST_COMES and _come_t <= 0.0 and (_stuck >= FIRST_COME or away >= FIRST_AWAY_COME):
		_come_t = ROAD_SAMPLE
		if _come_closer():
			return false
	if away >= FIRST_AWAY_COME:
		_left_t += dt
		if _left_t >= FIRST_LEFT and _missed >= FIRST_MISSED:
			drop_quiet("drove_off")
			return true
	elif away < FIRST_AWAY_HELP:
		_left_t = 0.0
		_missed = 0
	if not _helped and (_stuck >= FIRST_HELP or away >= FIRST_AWAY_HELP):
		_helped = true
		var near := _flat(car.global_position, _order["ring"]) < COME_HERE
		var line: Array = FirstSteps.words("fm_ring" if near else ("fm_way_back" if away >= FIRST_AWAY_HELP else "fm_way"))
		hud.toast(str(line[0]) % _order["customer"], str(line[1]) % _order["customer"], Messages.QUEST_LINE)
		_help_n += 1
		first_helped.emit("way")
	return false


## Moves the guided order's door to `closer_spot`. False when there is none or it saves too little.
func _come_closer() -> bool:
	var at := _car_at()
	var heading := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	if _flat(car.global_position, _order["ring"]) < COME_HERE:
		if car.vel.length() >= ARRIVE_SPEED:
			return false
		_order["ring"] = car.global_position  # the car is in the ring now: the next look delivers
		if _first_client != null:
			_first_client.place(map, _order["ring"], heading, false, graph)
		_comes += 1
		_help_n += 1
		first_helped.emit("closer")
		print("jobs: the first customer walked up to the car")
		return true
	var left := _route.road_left(at, heading, car.global_position.y)
	var hit := _route.snap_car(at, heading, car.global_position.y)
	var spot := {} if hit.is_empty() else closer_spot(graph, int(hit[0]), float(hit[2]))
	if spot.is_empty() or float(spot["ahead"]) > left - COME_GAIN:
		return false
	var edge: int = spot["edge"]
	var ring: Vector2 = spot["ring"]
	var street := String(graph.e_name[edge])
	_order.merge({"ring": Vector3(ring.x, _road_y(ring, edge), ring.y), "door": ring, "edge": edge, "s": spot["s"],
			"reached": true, "finish": graph.e_b[edge], "turn_spoken": true}, true)  # the first door's words are for its own road
	if street != "":
		_order["name"] = street
	_comes += 1
	_helped = false
	_first_near = INF
	_left_t = 0.0
	_missed = 0
	_come_t = 0.0
	_best_d = INF
	_best_r = INF
	_reroute_n = 0
	_road_t = 0.0
	_stuck = 0.0
	_beacon.place(_order["ring"], stop_reach() - 0.5, true, not bool(_order.get("filmed", false)))
	if _first_client != null:
		_first_client.place(map, _order["ring"], graph.direction(edge, spot["s"]), false, graph)
	_route_to(edge, float(spot["s"]), _order["ring"])
	var line: Array = FirstSteps.words("fm_closer")
	hud.toast(str(line[0]) % _order["customer"], str(line[1]) % _order["customer"], Messages.QUEST_LINE)
	_help_n += 1
	first_helped.emit("closer")
	print("jobs: the first customer came closer (%d), %d m ahead on %s" % [_comes, roundi(float(spot["ahead"])), street])
	return true


## The kerb COME_NEAR to COME_FAR m ahead of lane point (e, s), going straight on: {edge, s, ring, ahead},
## or {} when the way ends, turns or runs over a bridge or through a tunnel there.
static func closer_spot(g: LaneGraph, e: int, s: float) -> Dictionary:
	var gone := -s  # the road metres from the car to the start of edge `e`
	var seen := {}
	while e >= 0 and not seen.has(e) and gone < COME_FAR:
		seen[e] = true
		var length: float = g.e_len[e]
		var lo := maxf(COME_CLEAR, COME_NEAR - gone)
		var hi := minf(length - COME_CLEAR, COME_FAR - gone)
		var lane := g.e_lanes[e] - 1
		if lo <= hi and g.e_bridge[e] == 0 and g.e_tn[e] < 0 and g.e_access[e] == 0 \
				and not g.closed_at(e, lo) and not g.lane_closed(e, lane, lo - 4.0, lo + 4.0) \
				and g.in_play(g.point_at(e, lo)):
			var ring := g.point_at(e, lo, g.lane_offset(e, lane) + 0.75)
			return {"edge": e, "s": lo, "ring": ring, "ahead": gone + lo}
		var way := g.direction(e, length)
		var next := -1
		var best := COME_STRAIGHT
		for f: int in g.node_out[g.e_b[e]]:
			var straight := way.dot(g.direction(f, 0.0))
			if f != g.e_reverse[e] and g.node_scc[g.e_b[f]] != 0 and straight > best:
				best = straight
				next = f
		gone += length
		e = next
	return {}


## The seconds since the car last came nearer the door (0 outside a drive).
func stuck_s() -> float:
	return _stuck if stage == Stage.DELIVER else 0.0


## End the first order and require a fresh approach to its stand. Governed careers retire it.
## The legacy opening keeps the short order and gives one toast.
func drop_quiet(reason: String) -> void:
	var opening_career: bool = wallet.intro.has(StoryArc.OPENING_RULES)
	# How far the player still was tells a lost player from a bored one.
	var facts := {"reason": reason}
	if stage == Stage.DELIVER:
		facts.merge({"door_m": first_left(), "helps": _help_n})
	attempt.emit("drop", facts)
	if reason == "expired":
		close_offer("expired", "timer")  # the asking ticket ran out unanswered (P2)
	else:
		close_offer("refused", "drive_off" if reason == "drove_off" else choice_source())
	var i := int(_order.get("stand", -1))
	courier.cancel()
	hide_status()
	_beacon.visible = false
	_remove_ghost()
	if i >= 0 and i < _stands.size():
		bubbles.hush(_stands[i]["node"])
		_stands[i]["cool"] = true
		if not opening_career:
			pinned = i
	first_gone = true
	_delivered = false
	print("jobs: the first order at stand %d ended quietly (%s, %.0f s after GO)" % [i, reason, _clock])
	finish("failed" if reason == "stuck" else "quit")  # not a delivered order (Astra fix 1b)
	if opening_career:
		retire_first()
	first_dropped.emit(reason)
	if not opening_career:
		hud.toast(QUIET_WORDS[0], QUIET_WORDS[1])


## Beta values (2026-11-04): the kebab's clock in words [pl, en]: how long it stays hot (the tip's
## top band), then warm (a tip at all), from the heat's own decay (_deliver_tick: 0.6 / fair a
## second). It was a bare "GORĄCY 85 %" that never said how long was left.
## The kebab's heat lost a second on an order whose fair time is `fair` s; Mirek's warm bag halves it.
static func cool_rate(fair: float, bag: bool) -> float:
	return 0.6 / maxf(fair, 1.0) * (BAG_COOLS if bag else 1.0)


func has_bag() -> bool:
	return Upgrades.has_gear(wallet, "bag")


func heat_hint() -> Array:
	if keeps_hot():
		return FirstSteps.words("fm_hot")
	var rate := cool_rate(float(_order.get("fair", 60.0)), has_bag())
	if _heat >= 0.7:
		var s := ceili((_heat - 0.7) / rate - 0.01)
		return ["Gorący jeszcze %d s" % s, "Hot for %d s more" % s]
	if _heat >= 0.4:
		var s := ceili((_heat - 0.4) / rate - 0.01)
		return ["Ciepły jeszcze %d s, potem bez napiwku" % s, "Warm for %d s, then no tip" % s]
	return ["Zimny: bez napiwku, kurs się liczy", "Cold: no tip, the fare still counts"]


func _arrive() -> void:
	_result_shown("done")
	var filmed := bool(_order.get("filmed", false))
	if _first_client != null and filmed:
		_first_client.handed_over = true
	hide_status()
	_remove_ghost()
	# The passenger's chatter stops: the last word is at the door.
	bubbles.hush(car)
	var ring3: Vector3 = _order["ring"]
	# The customer (or the passenger, home at last) stands at the door.
	_beacon.waving = false
	_beacon.place(ring3, ARRIVE - 0.5, false, not filmed)
	if job == Job.KEBAB:
		_kebab_result()
	else:
		_sloik_result()
	Access.buzz(120, 0.8)


## PT-16: where the result card came up (it goes by itself, see RESULT_LIFE; its clock is the
## kit's `_t`, which starts again with the card).
func _result_shown(how: String) -> void:
	stage = Stage.RESULT
	end_how = how
	_delivered = how == "done"
	_result_at = car.global_position


func _tip(heat_now: float, road: float, zag: String) -> int:
	return roundi(heat_now * (10.0 + road * 0.02) * Zaglebie.tip(zag)) if heat_now >= 0.4 else 0


func _kebab_result() -> void:
	var hot := _heat >= 0.4
	var road: float = _order["road"]
	var fare := roundi(12.0 + road * 0.015)
	var zag := String(_order.get("zag", ""))
	var tip := _tip(_heat, road, zag)
	var bag_tip := tip - _tip(_plain_heat, road, zag) if has_bag() else 0
	var night := bool(_order.get("night", _night()))
	var bonus := NIGHT_BONUS if night else 1.0
	var shop := Zaglebie.pay(zag, night, bool(_order.get("premium", false)))
	var total := roundi((fare + tip) * bonus * shop)
	var first := bool(_order.get("first", false))
	var filmed := bool(_order.get("filmed", false))
	if filmed:
		total += EXHIBIT_ZL
		wallet.keep_progress(EXHIBIT_KEY, maxi(1, int(_clock)))  # written with the pay, in one save
	# Asked before the pay counts this delivery: the full-screen WHAT NEXT? comes after this receipt.
	var choice := choice_receipt_due.is_valid() and bool(choice_receipt_due.call())
	if first or choice:
		_first_receipt_open = true
		first_receipt_changed.emit(true)
	# Snapshot the phone's visibility before the payment publishes the new eligibility.
	var was_locked := hud != null and "vehicle_shown" in hud and not bool(hud.vehicle_shown)
	var zl_before: int = wallet.zl
	wallet.hold_save()  # the pay and the delivery's time are one save
	pay_result(total, 10 if hot else 0, "kebab")
	_trail(zag)
	# Loop jobs-2: the courier race, if one ran (its +30 zł +30 respect are paid by courier_race.gd).
	var race := courier.finish()
	var race_pl := ""
	var race_en := ""
	if not race.is_empty():
		if bool(race["won"]):
			race_pl = "\nPędzik w tyle: +%d zł, +%d szacunku" % [int(race["zl"]), int(race["respect"])]
			race_en = "\nYou beat the courier: +%d zł, +%d respect" % [int(race["zl"]), int(race["respect"])]
		else:
			race_pl = "\nPędzik był pierwszy. Kebab i tak dojechał"
			race_en = "\nThe courier got there first. The kebab still made it"
	var key := "kebab:%d:%s" % [_order["stand"], _order["name"]]
	var best: float = wallet.best_time(key)
	var record: bool = wallet.record(key, _clock)
	wallet.release_save()
	if not first:
		retire_first()  # round 2 R14: an ordinary kebab delivered: the kept short order is no first one any more
	var l: Array = dialogue.say(_beacon, _order["customer"], "kebab_hot" if hot else "kebab_cold", "", 5.0,
			KEBAB_COLOUR if hot else Color("#7fb8de"), 3.6) if not first else _first_door()
	var quote := "„%s”\n" % l[0] if not l.is_empty() else ""
	var quote_en := "%s\n" % l[1] if not l.is_empty() else ""
	if first and bool(_order.get("filmed", false)):
		# The receipt is the exhibit's label: the player's own time, and how long it hung (F 2026-12-26, Astra's idea).
		var label: Array = FirstSteps.words("fm_exhibit")
		var drove := "%d:%02d" % [int(_clock) / 60, int(_clock) % 60]
		quote = str(label[0]) % drove + "\n"
		quote_en = str(label[1]) % drove + "\n"
	_opening = opening_offer.call(self) if first and opening_offer.is_valid() else {}
	if first and first_guided:
		var hook: Array = _opening.get("quote", StoryArc.words("first_done"))
		quote += "„%s”\n" % hook[0]
		quote_en += "%s\n" % hook[1]
	var money := "Fare %d zł + tip %d zł%s = %d zł · wallet %s" % [fare, tip,
			(" · night ×%.1f" % NIGHT_BONUS) if bonus > 1.0 else "", total, _money(wallet.zl)]
	var money_pl := "Kurs %d zł + napiwek %d zł%s = %d zł · w portfelu %s" % [fare, tip,
			(" · noc ×%s" % ("%.1f" % NIGHT_BONUS).replace(".", ",")) if bonus > 1.0 else "", total, _money(wallet.zl)]
	var times := "%s at %d%% heat%s" % [_clock_text(_clock), roundi(_heat * 100.0),
			" · new best!" if record and best > 0.0 else (" · best %s" % _clock_text(best) if best > 0.0 else "")]
	var times_pl := "%s, ciepło %d%%%s" % [_clock_text(_clock), roundi(_heat * 100.0),
			" · nowy rekord!" if record and best > 0.0 else (" · rekord %s" % _clock_text(best) if best > 0.0 else "")]
	var head := result_title(first, _heat)
	var body := ["%s%s, %s: %s\n%s%s" % [quote, _order["customer"], _order["name"], times_pl, money_pl, race_pl],
			"%s%s · %s%s" % [quote_en, times, money, race_en]] if not first else \
			[str(FirstSteps.words("first_delivered_pay")[0]) % [quote, wallet.zl - zl_before, _money(wallet.zl)] + _unlock_line(0, was_locked),
			str(FirstSteps.words("first_delivered_pay")[1]) % [quote_en, wallet.zl - zl_before, _money(wallet.zl)] + _unlock_line(1, was_locked)]
	if not _opening.is_empty():
		# His job stands right under the customer's words, in view without a scroll; the sum is the ticket's.
		var ask: Array = _opening["line"]
		body = [quote + str(ask[0]) + _unlock_line(0, was_locked), quote_en + str(ask[1]) + _unlock_line(1, was_locked)]
	_choice_next = first and choice and _opening.is_empty()
	if _choice_next:
		# Two cards in a row, 12 s of waiting on this one: it is short and goes sooner. The ticket has the sum.
		body = [quote.strip_edges() + _unlock_line(0, was_locked, false), quote_en.strip_edges() + _unlock_line(1, was_locked, false)]
	var next_line: Array = []
	if not _first_receipt_open:
		var pin: Dictionary = chosen_pin.call() if chosen_pin.is_valid() else {}
		var line: Array = story_line.call() if pin.is_empty() and story_line.is_valid() else []
		if not pin.is_empty():
			line = PhoneRules.pin_line(pin)
		elif line.is_empty():
			_next_offer = preview_stand()
			if not _next_offer.is_empty():
				_handoff_pending = "kebab"
				line = PhoneRules.trip_line(_next_offer)
		for lang in line.size():
			body[lang] += "\n" + line[lang]
		next_line = line
	card_ticket = _receipt_ticket(first, fare, tip, bonus, shop, (wallet.zl - zl_before) if first else total, record and best > 0.0, best, bag_tip)
	if not first:
		# Screens v3 (mock 6-paragon): the sums and times are the ticket's rows; the words keep the
		# customer's line and what comes next.
		var quote_line := ["„%s”" % l[0], str(l[1])] if not l.is_empty() else ["", ""]
		var race_line := [race_pl, race_en]  # the courier race stays in words ("\nPędzik w tyle: ...")
		for lang in 2:
			var tail := str(next_line[lang]) if lang < next_line.size() else ""
			body[lang] = (str(quote_line[lang]) + str(race_line[lang]) + ("\n" + tail if tail != "" else "")).strip_edges()
	var shown := func() -> void:
		hud.cue("win")
		show_card(head, body, _opening.get("buttons", result_buttons(first, not _next_offer.is_empty())), 0.0, false, KEBAB_COLOUR if hot or first else Color("#7fb8de"))
	# The pay, the first win and Kebabulo's owed call are saved by now: the scene holds back only the receipt, so an app
	# closed during it doesn't start the opening again (code review 2026-12-27, O2).
	if filmed:
		_hang_exhibit(wallet.zl - zl_before, shown)
	else:
		shown.call()
	print("kebab delivered: %s in %.1f s, heat %d%%, %s, paid %d zł (wallet %d zł)" % [_order["name"], _clock,
			roundi(_heat * 100.0), "hot" if hot else "cold", total, wallet.zl])


## The kebab goes on the museum's wall, then `then`: the tape indoors and the wall outside in one go for a driver in the
## street; from above, or far from the museum, the whole film, and the kebab simply hangs there.
func _hang_exhibit(pay: int, then: Callable) -> void:
	_build_exhibit()
	var cam := car.get_viewport().get_camera_3d()
	var Reveal: GDScript = load("res://scripts/museum_reveal.gd")
	if _exhibit == null or autopilot or replay_run or _ctx_ref == null or not _ctx_ref.live_up.is_valid() or not Reveal.fits(cam, car.global_position):
		play_scenes([FIRST_FILMS[1]] as Array[String], then)
		return
	_exhibit.stick(0.0, 0.0)
	var outside := func() -> void:
		var shot: PixelScene = Reveal.new([] as Array[String], dialogue)
		shot.setup(_exhibit, cam, get_tree().get_first_node_in_group("far_palace"), _exhibit_ground)
		shot.pay = pay
		shot.cue = func(what: String) -> void: hud.cue(what)
		_raise(shot, then, _ctx_ref.live_up)
	play_scenes([FIRST_FILMS[1]] as Array[String], outside)
	if pixel_scenes != null:
		pixel_scenes.first_frames = TAPE_FRAMES


## The exhibit of a save that has delivered to the museum (museum_exhibit.gd).
func _build_exhibit() -> void:
	if _exhibit != null or wallet == null or not wallet.keep.has(EXHIBIT_KEY) or _world == null:
		return
	var Exhibit: GDScript = load("res://scripts/museum_exhibit.gd")
	_exhibit = Exhibit.new()
	var at: Vector2 = Exhibit.wall() + Exhibit.out() * 3.0
	_exhibit_ground = map.terrain_height(at.x, at.y)
	_world.add_child(_exhibit)
	_exhibit.hang(_exhibit_ground, int(wallet.keep[EXHIBIT_KEY]))


## Screens v3 (mock 6-paragon): the receipt's parts: the sum big with the heat's stars, the fare and
## the tip (and the night) and the time as rows, a stamp for a new record.
func _receipt_ticket(first: bool, fare: int, tip: int, bonus: float, shop: float, total: int, record: bool, best: float, bag_tip := 0) -> Dictionary:
	var stars := "★★★" if _heat >= 0.7 else ("★★☆" if _heat >= 0.4 else "★☆☆")
	var t := {"big": "+" + _money(total), "stars": stars, "width": 330.0, "dim": true}
	if first:
		return t
	var state := QuestBook.words("rcpt_hot" if _heat >= 0.7 else ("rcpt_warm" if _heat >= 0.4 else "rcpt_cold"))
	var lines: Array = [[QuestBook.words("rcpt_fare"), _money(fare)], [QuestBook.fmt("rcpt_tip", [state]), _money(tip)]]
	if bag_tip > 0:  # in the tip's own row: one more row pushed the customer's words off the card
		lines[1][0] = QuestBook.fmt("rcpt_tip_bag", [state, _money(bag_tip)])
	if bonus > 1.0:
		lines.append([QuestBook.fmt("rcpt_night", [[("%.1f" % bonus).replace(".", ","), "%.1f" % bonus]]), "×"])
	if not is_equal_approx(shop, 1.0):  # K17-6: the shop's pay and the craft premium, or the rows do not add up
		var m := [("%.2f" % shop).replace(".", ",").rstrip("0").rstrip(","), ("%.2f" % shop).rstrip("0").rstrip(".")]
		lines.append([QuestBook.fmt("rcpt_shop", [m]), "×"])
	# The time, with the standing best when this one did not beat it (a new best is the stamp).
	var best_now := best > 0.0 and not record
	var clock := [_clock_text(_clock), _clock_text(_clock)]
	lines.append([QuestBook.fmt("rcpt_time_best", [[_clock_text(best), _clock_text(best)]]) if best_now else QuestBook.words("rcpt_time"), clock[0]])
	t["lines"] = lines
	if record:
		t["stamps"] = [QuestBook.words("stamp_record") + [true]]
	return t


## The v3 receipt announces the phone unlock once. Kebabulo’s settlement unlocks flight.
func _unlock_line(lang: int, was_locked: bool, last_word := true) -> String:
	# First minute v3: the receipt's last word, unless Kebabulo's job is on it: one thing to do at a time.
	var city := "\n" + str(FirstSteps.words("fm_city")[lang]) if last_word and _opening.is_empty() else ""
	if not was_locked:
		return city
	unlock_told = true
	var key := "first_unlock" if wallet.intro.has(StoryArc.OPENING_RULES) else "first_legacy_unlock"
	return "\n" + str(FirstSteps.words(key)[lang]) + city


## First minute v3: the first customer's one line at the door: "Still warm!", or a kind word for a cold
## one (Astra review v3 F23).
func _first_door() -> Array:
	var w: Array = FirstSteps.words("fm_door" if _heat >= COLD else "fm_door_cold")
	if not wallet.intro.has(StoryArc.OPENING_RULES):
		bubbles.say(_beacon, String(_order["customer"]), str(w[0]), str(w[1]), 3.0, KEBAB_COLOUR, 3.6)
	return w


## The delivered kebab card's title [pl, en]: the heat, or on the guided first order the win itself.
static func result_title(first: bool, heat: float) -> Array:
	if first:
		return FirstSteps.words("first_delivered")
	var hot := heat >= 0.4
	return ["DOWIEZIONE · " + ("WCIĄŻ GORĄCY" if heat >= 0.7 else ("CIEPŁY" if hot else "ZIMNY")),
			"Delivered · " + ("still hot" if heat >= 0.7 else ("warm" if hot else "cold"))]


## The delivered kebab card offers ROUTE only for an available stand. On the guided first
## order OK alone, unless the receipt offers Kebabulo's job (`_opening`). B20-5 (F 2026-12-08): after the
## first delivery congratulations and the money, no "take the next kebab". Since F's yes of 2026-12-26 Kebabulo's job stands on it; his call
## (tajny_klient.gd AFTER_WIN) comes only when nobody answers.
static func result_buttons(first: bool, available := true) -> PackedStringArray:
	if first:
		var ok := FirstSteps.words("first_delivered_ok")
		return PackedStringArray(["%s|%s" % [ok[0], ok[1]]])
	var next := "%s|%s" % QuestBook.words("rcpt_next")  # screens v3 (mock 6): DALEJ
	return PackedStringArray([next, PhoneRules.button("b_route")]) if available else PackedStringArray([next])


## Szlak Szpili: one delivery from each of the Zagłębie's five shops pays TRAIL_ZL once.
func _trail(zag: String) -> void:
	if Zaglebie.shop(zag).is_empty():
		return
	var r: Array = Zaglebie.trail_add(String(wallet.keep.get(Zaglebie.KEEP_TRAIL, "")), zag)
	wallet.keep[Zaglebie.KEEP_TRAIL] = r[0]
	if bool(r[1]):
		wallet.pay(Zaglebie.TRAIL_ZL, Zaglebie.TRAIL_RESPECT)
		hud.toast("SZLAK SZPILI: komplet, 5 z 5! +%d zł" % Zaglebie.TRAIL_ZL,
				"SKEWER TRAIL: all 5 shops! +%d zł" % Zaglebie.TRAIL_ZL)
		print("jobs: Szlak Szpili complete")


## The Zagłębie's welcome line, once, when the car first comes near Kino Femina.
func _welcome() -> void:
	if _welcomed or _zag_row == Vector2.INF or _flat(car.global_position, Vector3(_zag_row.x, 0.0, _zag_row.y)) > Zaglebie.WELCOME_R:
		return
	_welcomed = true
	if int(wallet.keep.get(Zaglebie.KEEP_SEEN, 0)) > 0:
		return
	wallet.keep[Zaglebie.KEEP_SEEN] = 1
	var l: Array = dialogue.line("zaglebie", "welcome")
	if not l.is_empty():
		hud.toast(l[0], l[1])


# --- słoiki ------------------------------------------------------------------------------

func _begin_sloik(n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 3571 + 11
	var from := Vector2(_station["ring"].x, _station["ring"].z)
	var box: Array = _station["box"]
	var dest: String = _station["dest"]
	var fits := func(a: Dictionary) -> bool:
		if a["office"]:
			return false
		if box.is_empty():
			return a["d"] == dest
		var at: Vector2 = a["at"]
		return at.x >= box[0] and at.y >= box[1] and at.x <= box[2] and at.y <= box[3]
	var pick := _pick_address(_station["edge"], _station["s"], from, JobPlaces.DELIVERY_MIN, JobPlaces.DELIVERY_MAX,
			rng, fits, 0.0, false, false, true)
	if pick.is_empty():
		pick = _pick_address(_station["edge"], _station["s"], from, maxf(_station["lo"], JobPlaces.DELIVERY_MAX), _station["hi"],
				rng, fits, 0.0, false, false, true)
	if pick.is_empty():
		hud.toast("Nikt nie potrzebuje podwózki", "Nobody needs a lift right now")
		_station["cool"] = true
		_station = {}
		return
	_orders += 1
	next_stand = -1
	_route_off(true)
	job = Job.SLOIK
	stage = Stage.ORDER
	start()
	_order = pick
	_go_left = -1
	_order["customer"] = NEWCOMERS[rng.randi() % NEWCOMERS.size()]
	_claim()
	var person: Node3D = _station["person"]
	dialogue.say(person, _order["customer"], "sloik_start", _station["tag"], 4.0, SLOIK_COLOUR, 2.9)
	var road: float = _order["road"]
	var distance_pl := JobPlaces.delivery_distance(road, true)
	var distance_en := JobPlaces.delivery_distance(road, false)
	show_card(["SŁOIKI · NIEDZIELNY WIECZÓR", "The słoiki run · Sunday evening"],
			["%s wraca od mamy z %d słoikami. Cel: %s, %s (%s). Dziury, hamowanie i szybkie zakręty tłuką słoiki." % [
			_order["customer"], JARS, _order["name"], _station["dest_pl"], distance_pl],
			"Back from home with %d of mum's jars, to a rented flat in %s (%s). Bumps, braking and fast corners break jars." % [
			JARS, _station["dest_en"], distance_en]],
			PackedStringArray(OFFER_BUTTONS), 0.0, false, SLOIK_COLOUR)
	offer_step("order", "shown", "world")
	print("słoiki run %d: %s to %s, %d m by road" % [n, _order["customer"], _order["name"], roundi(_order["road"])])


func _physics_process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_step(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _step(dt: float) -> void:
	_bump_wait = maxf(0.0, _bump_wait - dt)
	_warn_wait = maxf(0.0, _warn_wait - dt)
	if job != Job.SLOIK or stage != Stage.DELIVER or dt <= 0.0:
		_have_last = false
		return
	var v: float = car.forward_speed
	var yaw := car.rotation.y
	if not _have_last:
		_last_v = v
		_last_yaw = yaw
		_have_last = true
		return
	var a_long: float = (v - _last_v) / dt
	var lat := absf(v * angle_difference(_last_yaw, yaw) / dt)
	_last_v = v
	_last_yaw = yaw
	# A crash shows as a huge jump here; the bump has already counted it.
	if absf(a_long) < 60.0:
		var k := 1.0 - exp(-dt / 0.12)
		_brake_s = lerpf(_brake_s, maxf(0.0, -a_long * signf(v)), k)
		_lat_s = lerpf(_lat_s, minf(lat, 60.0), k)
	# A car that turns tighter (car.gd `corner_share`) rattles the jars no more in the same bend.
	var lat_felt: float = _lat_s / (car.corner_share() if car.has_method("corner_share") else 1.0)
	_stress += dt * (maxf(0.0, _brake_s - BRAKE_FREE) / 10.0 + maxf(0.0, lat_felt - CORNER_FREE) / 10.0)
	_stress = maxf(0.0, _stress - dt * 0.12)
	_check_jars()


## v0.9: the jars in the boot (sfx.gd): 0 = they clink, 1 = one broke.
signal jars(kind: int)


func _on_bump(_collider: Object, speed: float) -> void:
	if job == Job.SLOIK and stage == Stage.DELIVER and _bump_wait <= 0.0 and _jars > 0:
		jars.emit(0)
	if job != Job.SLOIK or stage != Stage.DELIVER or _bump_wait > 0.0 or speed < BUMP_FREE:
		return
	_bump_wait = 0.4
	_stress += (speed - BUMP_FREE) / 5.0
	_check_jars()


func _check_jars() -> void:
	var broke := false
	while _stress >= 1.0 and _jars > 0:
		_jars -= 1
		_stress -= 0.75
		broke = true
	if _jars == 0:
		_stress = minf(_stress, 0.99)
	if broke:
		print("słoiki: a jar broke at %.1f s, %d/%d left" % [_clock, _jars, JARS])
		jars.emit(1)
		Access.buzz(90, 0.9)
		dialogue.say(car, _order["customer"], "sloik_crash", "", 3.5, FAIL_COLOUR, 2.4)
		hud.toast("Trzask! Pękł słoik · zostało %d z %d" % [_jars, JARS], "Crash! A jar broke · %d of %d left" % [_jars, JARS])
		_warn_wait = 3.0
		_chat_t = maxf(_chat_t, 8.0)
	elif _stress > 0.6 and _warn_wait <= 0.0 and _jars > 0:
		_warn_wait = 7.0
		jars.emit(0)
		dialogue.say(car, _order["customer"], "sloik_bump", "", 2.5, Color("#ffb05a"), 2.4)
		Access.buzz(40, 0.4)


func _sloik_result() -> void:
	var intact := _jars
	var group := "sloik_done" if intact >= 3 else "sloik_broken"
	var pay := SLOIK_BASE + SLOIK_PER_JAR * intact
	wallet.hold_save()
	pay_result(pay, 30 if intact == JARS else 0, "sloik")
	var best: float = wallet.best_time("sloik")
	var record: bool = intact == JARS and wallet.record("sloik", _clock)
	wallet.release_save()
	var l: Array = dialogue.say(_beacon, _order["customer"], group, "all" if intact == JARS else "some", 5.0,
			SLOIK_COLOUR if intact >= 3 else FAIL_COLOUR, 3.6)
	var quote := "„%s”\n" % l[0] if not l.is_empty() else ""
	var quote_en := "%s\n" % l[1] if not l.is_empty() else ""
	var times := _clock_text(_clock)
	var times_pl := times
	if record and best > 0.0:
		times += " · new best!"
		times_pl += " · nowy rekord!"
	elif best > 0.0:
		times += " · best with every jar %s" % _clock_text(best)
		times_pl += " · rekord z kompletem %s" % _clock_text(best)
	hud.cue("win")
	show_card(["DOWIEZIONE · %d/%d SŁOIKÓW" % [intact, JARS], "Delivered · %d/%d jars" % [intact, JARS]],
			["%s%s, %s: %s\nKurs %d zł + %d × %d zł za słoiki = %d zł · w portfelu %s" % [quote, _order["customer"], _order["name"],
			times_pl, SLOIK_BASE, intact, SLOIK_PER_JAR, pay, _money(wallet.zl)],
			"%s%s · fare %d zł + %d jars × %d zł = %d zł" % [quote_en, times, SLOIK_BASE, intact, SLOIK_PER_JAR, pay]],
			PackedStringArray(["OK"]), 0.0, false, SLOIK_COLOUR if intact >= 3 else FAIL_COLOUR)
	print("słoiki delivered: %s in %.1f s, %d/%d jars, paid %d zł (wallet %d zł)" % [_order["name"], _clock, intact, JARS,
			pay, wallet.zl])


# --- cards, giving up ------------------------------------------------------------------------

## A button on a card of the job (the kit took the card down first): the order's GO and NOT NOW,
## the craft kebab's choice, the result card's OK and NASTĘPNE.
func _card_pressed(index: int) -> void:
	match stage:
		Stage.ORDER:
			if bool(_order.get("craft", false)):
				# Craft kebab: POCZEKAM (0) waits for the hand-carved one, ZWYKŁY (1) goes at once.
				if index == 0 and _craft_t <= 0.0:
					_craft_t = _t + Zaglebie.CRAFT_WAIT
					hud.toast("Rzemieślnik kroi… %d s" % roundi(Zaglebie.CRAFT_WAIT), "Carving by hand… %d s" % roundi(Zaglebie.CRAFT_WAIT))
				elif index == 1:
					_craft_t = 0.0
					_go()
			elif index == 0:
				_go()
			elif job == Job.KEBAB and bool(_order.get("first", false)):
				# The guided first order: back to the stand quietly, still the short one next time.
				drop_quiet("not_now")
			else:
				close_offer("refused", choice_source())
				# Not now: the place waits until the car has driven off.
				if job == Job.KEBAB:
					_stands[_order["stand"]]["cool"] = true
				else:
					_station["cool"] = true
				bubbles.hush(_stands[_order["stand"]]["node"] if job == Job.KEBAB else _station["person"])
				courier.cancel()
				finish("quit")  # NOT NOW: no order delivered (Astra fix 1b)
		Stage.RESULT:
			_close_result(index == 1, "later", index)


## Both dismissals use the outcome that opened the card. A delivered kebab can point to the next stand.
## `button`: the one pressed, -1 when the card went by itself.
func _close_result(next := false, dismissal := "expired", button := -1) -> void:
	var offer := _next_offer
	var opening := _opening
	if not offer.is_empty():
		handoff_step("kebab", "play" if next else dismissal)
	finish(end_how)
	if not opening.is_empty():
		opening_answer.call(button)
	if next and not offer.is_empty():
		var ok := point_next_stand(offer) >= 0
		offer_step("pin", "accepted" if ok else "blocked", "handoff")
		if not ok:
			handoff_step("kebab", "blocked")
			var line := PhoneRules.words("stale")
			hud.toast(line[0], line[1])


## Loop jobs-2: key L or the ŚCIGAJ button takes the courier's challenge (false when there is none).
func flash() -> bool:
	return courier != null and courier.accept()


## Keyboard: M answers a job card's first button (GO, OK), K its second (NOT NOW, NASTĘPNE).
## Returns false when no job card is up (the director asks the next activity).
func primary() -> bool:
	if stage == Stage.ORDER or stage == Stage.RESULT:
		_key(0)
		return true
	return false


func secondary() -> bool:
	if stage == Stage.ORDER or (stage == Stage.RESULT and not (_next_offer.is_empty() and _opening.is_empty()) and hud.card_is(self)):
		_key(1)
		return true
	return false


## A key answers as the card's button does. With the card down (the craft kebab's wait: K still
## takes the plain one) the answer goes straight to the stage.
func _key(index: int) -> void:
	if _card_up:
		card_pressed(index)
	else:
		_card_pressed(index)


func _abandon(how: String) -> void:
	_result_shown(how)
	hud.cue("fail")
	courier.cancel()
	hide_status()
	_beacon.visible = false
	_remove_ghost()
	if job == Job.KEBAB:
		show_card(["ZAMÓWIENIE PRZEPADŁO", "Order dropped"],
				["%s (%s) się nie dowie. Gołębie z placu Defilad miały ucztę." % [_order["customer"], _order["name"]],
				"%s at %s will never know. The pigeons on Plac Defilad had a feast." % [_order["customer"], _order["name"]]],
				PackedStringArray(["OK"]), 0.0, false, FAIL_COLOUR)
	else:
		show_card(["KURS PRZERWANY", "Run abandoned"],
				["%s: taksówka. Ze słoikami. Mama już wie." % _order["customer"],
				"%s took a taxi. With the jars. Mum has been told." % _order["customer"]],
				PackedStringArray(["OK"]), 0.0, false, FAIL_COLOUR)


## The ✕ drops an order that is offered or on its way, not a result card.
func _can_abort() -> bool:
	return stage == Stage.ORDER or stage == Stage.DELIVER


## The ✕: the order is dropped, and its own card says so (the kit's limit on a run is not used);
## the guided first order goes back quietly instead (first hour, step 1).
func drop(by_player: bool) -> void:
	if stage == Stage.ORDER and not first_on():
		close_offer("refused", choice_source())
	if job == Job.KEBAB and bool(_order.get("first", false)):
		drop_quiet("x")
	else:
		_abandon("quit" if by_player else "failed")


## The autopilot presses no card: an order goes by its count-down (4 s on a test run) and a
## result card by itself, as before the kit.
func _auto_button() -> int:
	return -1


# --- testing aids --------------------------------------------------------------------------

## --kebab=N: puts the car in stand (N mod stands)'s ring and starts order N.
# --- loop 3h slice 4: the guided first order (first10.gd) ----------------------------------

## The stand nearest FIRST_STAND (Marszałkowska before Świętokrzyska, ahead of the start), or -1 (none within
## 120 m).
func first_stand() -> int:
	var best := -1
	var best_d := 120.0
	for i in _stands.size():
		if not stand_open(i):
			continue
		var d := Vector2(_stands[i]["at"].x, _stands[i]["at"].z).distance_to(FIRST_STAND)
		if d < best_d:
			best_d = d
			best = i
	return best


## The guided first order goes to the museum when reached from the opening stand. Alternate
## stands keep the short-order search around FIRST_ROAD metres.
func first_pick(i: int) -> Dictionary:
	if i < 0 or i >= _stands.size():
		return {}
	var s := _stands[i]
	if s.get("id") == FIRST_STAND_ID and not _first_customer.is_empty():
		var edge: int = s["edge"]
		var dist := graph.distances_from(graph.e_b[edge], false)
		var road := graph.trip(dist, edge, s["s"], _first_customer["edge"], _first_customer["s"])
		if road >= 200.0 and road <= 450.0:
			var customer := _first_customer.duplicate()
			customer["road"] = road
			return customer
	var from := Vector2(s["ring"].x, s["ring"].z)
	var street := func(a: Dictionary) -> bool:
		return String(a["name"]).begins_with(FIRST_STREET) and a["d"] != "praga"
	var lo := FIRST_ROAD - 150.0
	var hi := FIRST_ROAD + 300.0
	var pick := _pick_address(s["edge"], s["s"], from, lo, hi, _rng, street, FIRST_ROAD)
	if pick.is_empty():
		pick = _pick_address(s["edge"], s["s"], from, lo, hi, _rng, func(a: Dictionary) -> bool: return a["d"] != "praga", FIRST_ROAD)
	print("jobs: the guided first order from stand %d: %s" % [i,
			"%s, %d m by road" % [pick["name"], roundi(float(pick["road"]))] if not pick.is_empty() else "none in reach"])
	return pick


## The next order from stand `i` is the guided first one (first10.gd).
func pin_first(i: int) -> void:
	pinned = i


## The first order's special handling ends for good (Astra round 2 R03, R14): another success came first,
## or an ordinary kebab was delivered. No pinned short order, no ticketless handover, no 45 s quiet drop.
func retire_first() -> void:
	if first_on():
		return
	pinned = -1
	first_guided = false


## --first10: the car at stand `i` and its guided first order at once. False if none came.
func start_first(i: int) -> bool:
	if not stand_open(i) or not idle():
		return false
	pin_first(i)
	_put_car(_stands[i])
	_begin_kebab(i, _orders)
	return stage != Stage.NONE  # first minute v3: a guided order goes straight to its drive


## Kebab orders made since the start (the guide's "order" beat).
func orders_started() -> int:
	return _orders


## The guided first order (`pinned`'s, `_order["first"]`) is on now: its card up, its drive or its
## result. First10's first win reads this, not `orders_started`: any offer counts there, and a declined
## one at another stand left the first win waiting for a lure that never came (fix 2, 2026-12-10).
func first_on() -> bool:
	return job == Job.KEBAB and stage != Stage.NONE and bool(_order.get("first", false))


## The metres still left to the first customer in a straight line, -1 when that drive isn't on (play_stats.gd).
func first_left() -> int:
	return roundi(_flat(car.global_position, _order["ring"])) if car != null and first_on() and stage == Stage.DELIVER else -1


## F 2026-12-19 (onboarding weak-spot pass): the guided first kebab never cools, so the first
## delivery always pays three stars. A new player's first drive is about finding the door, not
## racing a clock; a 64 % ★★☆ receipt read as a telling-off. Only the delivery clock is held:
## the stuck drop (FIRST_STUCK) and every other order cool as before.
func keeps_hot() -> bool:
	return job == Job.KEBAB and bool(_order.get("first", false))


## The ring of stand `i` (Vector3.INF if none): the guide's pointer.
func stand_ring(i: int) -> Vector3:
	return _stands[i]["ring"] if i >= 0 and i < _stands.size() else Vector3.INF


func start_kebab(n: int) -> bool:
	if _stands.is_empty():
		return false
	# Review fix (Codex, 2026-12-10): a closed stand never starts an order, not even by flag; the
	# next open stand on does (open stands keep their N).
	var i := posmod(n, _stands.size())
	for k in _stands.size():
		if stand_open(posmod(i + k, _stands.size())):
			i = posmod(i + k, _stands.size())
			break
	if not stand_open(i):
		return false
	_put_car(_stands[i])
	_begin_kebab(i, n)
	return stage == Stage.ORDER


## --sloik: puts the car at station `station` (0 Centralny, 1 Gdański) and starts the run (`broken` jars already gone).
func start_sloik(broken := 0, station := 0) -> bool:
	if _stations.is_empty():
		return false
	_station = _stations[posmod(station, _stations.size())]
	start_broken = broken
	_put_car(_station)
	_begin_sloik(0)
	return stage == Stage.ORDER


func _put_car(place: Dictionary) -> void:
	var ring3: Vector3 = place["ring"]
	var heading: Vector2 = place["heading"]
	car.global_position = ring3
	car.rotation.y = atan2(-heading.x, -heading.y)
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	car.reset_physics_interpolation()


## The autopilot drives the job's route (returns true while it does): on a ghost
## driver along the lane graph, then straight to the door's ring.
func drive_player() -> bool:
	if not autopilot or stage != Stage.DELIVER:
		return false
	var target: Vector3 = _order["ring"]
	if _ghost == null and not _slide:
		_start_ghost()
		if _ghost == null:
			_slide = true
	if _ghost != null:
		if _ghost.edge_failed:
			print("jobs: test autopilot stopped at a blocked map edge")
			if first_on():
				drop_quiet("stuck")
			else:
				_abandon("failed")
			return true
		if _ghost.arrived or _flat(_ghost.pos, target) < 22.0:
			_remove_ghost()
			_slide = true
		else:
			# Stuck behind a knot of cars (the autopilot car ghosts anyway): slip through.
			_stall = _stall + get_process_delta_time() if _ghost.v < 0.5 else 0.0
			if _stall > 4.0:
				_stall = 0.0
				_ghost.squeeze = 3.0
			_follow(_ghost.pos, _ghost.yaw, _ghost.v)
			return true
	var to := Vector3(target.x - car.global_position.x, 0.0, target.z - car.global_position.z)
	var d := to.length()
	car.collision_mask = 0
	car.vel = Vector3.ZERO
	car.throttle = 0.0
	car.braking = false
	car.target_dir = Vector3.ZERO
	if d > 0.5:
		var dt := get_process_delta_time()
		car.global_position += to / d * minf(d, 12.0 * dt)
		car.rotation.y = atan2(-to.x, -to.z)
	return true


func _start_ghost() -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	var heading := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	var hit := graph.snap(p, 40.0, heading, true)
	if hit.is_empty():
		hit = graph.snap(p, 60.0, Vector2.ZERO, true)
	if hit.is_empty():
		return
	# The door's road, or (over the river) the connected junction nearest to it.
	var last: int = _order["finish"]
	_ghost = traffic.add_ghost(hit[0], hit[1], hit[2])
	# Kebabs go fast; mum's jars go gently.
	_ghost.speed_factor = 1.3 if job == Job.KEBAB else 0.95
	_ghost.accel_factor = 1.5 if job == Job.KEBAB else 0.9
	traffic.race_to(_ghost, last, graph.distances_to(last, INF, false))


func _remove_ghost() -> void:
	if _ghost != null:
		traffic.remove(_ghost)
		_ghost = null


func _follow(at: Vector3, yaw: float, speed: float) -> void:
	car.collision_mask = 0
	car.global_position = at
	car.rotation.y = yaw
	car.vel = Vector3(-sin(yaw), 0.0, -cos(yaw)) * speed
	car.throttle = 0.0
	car.braking = false
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()


# --- helpers ---------------------------------------------------------------------------------

func _night() -> bool:
	# Astra bug hunt 2026-12-07 S2-3 (E13): the running clock stays in Live mode.
	return tod != null and tod.is_night()


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _clock_text(seconds: float) -> String:
	var tenths := maxi(0, int(seconds * 10.0))
	return "%d:%02d.%d" % [tenths / 600, (tenths / 10) % 60, tenths % 10]


static func _money(amount: int) -> String:
	var digits := str(absi(amount))
	var out := ""
	while digits.length() > 3:
		out = " " + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return digits + out + " zł"
