extends Node
## Loop 3g-1 (police, part one; docs/design/police.md): the gentle police. Warnings and jokes,
## never a fine: nothing here ever writes the złoty (an escape adds +15 respect through
## wallet.add_respect, the joke notebook counts cautions), nobody is arrested, nothing is rammed,
## and every chase can be shaken off: the chasers tire after TIRE_AT s, a hidden BACKSTOP ends it
## at 120 s ("Koniec zmiany!"), and nothing on screen counts down (first-hour step 2, 2026-11-15).
##
## - Patrol cars drive in the traffic (traffic.gd's POLICE kind, 0 / 1 / 2 / 3 by the Traffic
##   level); speed traps ("suszarka") stand at 3 of the spots in data/police_traps.json each
##   day, picked by the date like the roadworks, an officer by the parked car (a pedestrian
##   instance) who waves the lizak at a speeder.
## - Perception 5 times a second, one pass for every unit: distance, a 180° cone in front of a
##   patrol car, sight by a walk through the roof grid (map_builder.gd roof_height); the
##   player's lane and speed limit from the lane graph. Offences: speeding past a patrol car, a
##   red light, the wrong way, a bump; a ram counts double. Two strikes in 45 s start koguty 1.
## - The state machine of police.md section 4 lives here (CALM, LIZAK, CHASE at level 1-3,
##   SEARCH, PULLOVER; then a 180 s cooldown); each unit's beehave tree only moves its car
##   (police/police_unit.gd), ticked right after the perception pass.
## - Escaping (out of every unit's sight for 3 s, 2 s once they are 100 m away, then 10 s of searching
##   in which nobody sees the car; the police look where they last saw it, police/search_area.gd; 4 s in a
##   hiding spot: under a bridge deck or in a tunnel, which blink on the minimap during a chase;
##   or into Mirek's garage unseen: a new paint) pays +15 respect; stopping by a chaser
##   (1.5 s under 1 m/s within 15 m) or by the officer opens the pull-over (Dialogue Manager,
##   game/dialogue/police.dialogue; police/police_balloon.gd), which ends in a caution.
## - The HUD (hud.gd): the koguty, the pill with the gap bar (UCIEKAJ: the gap opened against the
##   160 m they see, or the time out of sight; ŁAPIĄ CIĘ: a red bar that fills while the car stands by a
##   chaser; SZUKAJĄ CIĘ: the search emptying, its circle on both maps), the edge breath, an
##   edge rooster for an off-screen chaser, the lizak, chasers and known traps on the minimap.
##   The light bars flash in actor.gdshader (SIREN); at night their halos and the koguty-3
##   searchlight are one glow MultiMesh.
##
## Part two (loop 3g-2; police.md 5.6, 8): a rescue in pickup or drop-off is never seen and
## accepting one ends a chase; with the person aboard a patrol car escorts the player to the
## hospital (+10 s on the clock); a race seen pulls in koguty 1 and escaping it marks the race
## (+20 % on a win, rivals.gd); the kebab's heat stands still during the card; the scripted
## first contact after the first race (once per save); the city guards (police/guards.gd: the
## zone pill, the whistle and the run, the guards' car, the guard conversation, the clamp).
## Phantom Camera's chase framing and the PixelLab portraits are still to come.

## Night meets (street_meet.gd): a chase or a pull-over ended, and how (`_end`'s words).
signal chase_ended(how: String)
## A chase has begun (main.gd clears the offer slot: activities.gd `chase_started`).
signal chase_started

## Time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0
## The night-buses loop (E25, buses.gd): times a speed trap caught the player speeding past it.
var trap_flashes := 0

const TickTurns := preload("res://scripts/tick_turns.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Access := preload("res://scripts/access.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Districts := preload("res://scripts/districts.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Messages := preload("res://scripts/messages.gd")
const Unit := preload("res://scripts/police/police_unit.gd")
const Talk := preload("res://scripts/police/police_talk.gd")
const Balloon := preload("res://scripts/police/police_balloon.gd")
## Loop 3g-2: the city guards.
const Guards := preload("res://scripts/police/guards.gd")
## Racer AI step 6b part 2: the chasers' way to the player (the replan rule, the racers' driver).
const ChaseRoute := preload("res://scripts/police/chase_route.gd")
## "Smarter police" item 2 (2026-12-23): where they look once they have lost the car.
const SearchArea := preload("res://scripts/police/search_area.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/models.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const TRAPS_PATH := "res://data/police_traps.json"
const DIALOGUE_PATH := "res://dialogue/police.dialogue"
const DIALOGUE_MANAGER := "res://addons/dialogue_manager/dialogue_manager.gd"

enum Phase { CALM, LIZAK, CHASE, SEARCH, PULLOVER }
const PHASES := ["calm", "lizak", "chase", "search", "pullover"]

## Perception and the trees: 5 times a second.
const TICK := 0.2
## Patrol cars in the band by Traffic level (Empty, Low, Normal, Busy), and the pool (traffic.gd).
const PATROLS := [0, 1, 2, 3]
const POOL := 8
## After a patrol car the player met (came within MET m of) leaves the band, the next comes
## PATROL_GAP s later (*guess*: a 10-minute drive should meet ~2 to 4); after one they never met,
## PATROL_MISSED s later.
const PATROL_GAP := Vector2(90.0, 180.0)
const PATROL_MISSED := 10.0
const MET := 80.0
## No chase in the session's first START_GRACE s (warnings from WARN_FROM s) or COOLDOWN s after
## one; a ram still starts one in the cooldown. The grace ends early once the police have met
## the player (a chase or a pull-over).
const START_GRACE := 180.0
const WARN_FROM := 60.0
const COOLDOWN := 180.0
## Two strikes within STRIKE_FADE s start koguty 1; one fades every STRIKE_FADE s.
const STRIKE_FADE := 45.0
## First-hour step 2 (F 2026-11-15, the onboarding spec's section 5): no countdown on screen. The
## chasers tire after TIRE_AT s of the chase (their top speed drops from Unit.CHASE_SHARE to
## Unit.TIRED_SHARE of the player's), so the gap always opens; a hidden BACKSTOP ends any chase
## with the end-of-shift joke (it was 30 / 40 / 45 s by level, shown as "END OF SHIFT IN 0:27").
## No level rises in the backstop's last NO_RISE s; a ram raises the level at most once every
## RAM_GAP s. The numbers are first guesses for the phone (*guess*).
const TIRE_AT := 30.0
const BACKSTOP := 120.0
const NO_RISE := 10.0
const RAM_GAP := 10.0
## Escape ("smarter police" item 2, 2026-12-23: no escape while they see the car): UNSEEN s out of every
## unit's sight, UNSEEN_FAR s once each is ESCAPE_DIST away; then SEARCH s (SEARCH_HIDDEN in a hiding
## spot) in which nobody sees it. In the search a unit sees ahead of it, and all round within ROUND m:
## within RESEEN m the chase is on again at once, farther off after GLIMPSE s of it.
const ESCAPE_DIST := 100.0
const UNSEEN := 3.0
const UNSEEN_FAR := 2.0
const GLIMPSE := 0.6
const ROUND := 15.0
## They know which way the car went for KNOW s after they lost sight of it (they saw it turn).
const KNOW := 1.5
const SEARCH := 10.0
const SEARCH_HIDDEN := 4.0
const RESEEN := 50.0
## A second unit that sees the player this close raises the level, once the level has held
## LEVEL_HOLD s (*guess*: a patrol that happens to be near when a chase starts doesn't make it
## koguty 2 at once).
const SECOND_UNIT := 60.0
const LEVEL_HOLD := 5.0
## Koguty 2's blocker and koguty 3's roadblock are tried once BARRIER_RETRY s until one stands: a
## turning, a narrow street or a parked car only delays it, and the megaphone names it once it is there.
const BARRIER_RETRY := 1.0
## Pulling over: under PULL_SPEED m/s with a chaser's bumper within PULL_DIST m, PULL_HOLD s.
const PULL_DIST := 15.0
const PULL_SPEED := 1.0
const PULL_HOLD := 1.5
const PULL_LEVEL_GAP := 3.0
## The being-caught bar (F 2026-12-22, "smarter police" item 4): it stands empty as soon as the car is
## under CATCH_SPEED m/s with a chaser within PULL_DIST, so the player knows before the PULL_HOLD s run. It
## stays until the car is over CATCH_OFF m/s or away, and CATCH_KEEP s more: a bump that only slows the car
## must not blink it. It fills only while the PULL_HOLD s really run.
const CATCH_SPEED := 2.5
const CATCH_OFF := 6.0
const CATCH_KEEP := 0.6
const ESCAPE_RESPECT := 15
## Hiding spots on the minimap during a chase (first-hour step 2): the road edges in a tunnel or
## under a deck (the `_hidden` test at an edge's middle), found HIDE_SCAN edges a frame while a
## chase runs and kept for the session; spots HIDE_APART m apart, the HIDE_SHOWN nearest within
## HIDE_REACH m.
const HIDE_SCAN := 120
const HIDE_APART := 80.0
const HIDE_SHOWN := 4
const HIDE_REACH := 600.0
## Mirek's garage while no chaser sees the player (garage.gd's ring): the chase is over.
const GARAGE_RING := 6.0
## Offences (police.md section 3).
const SPEED_OVER := 25.0 / 3.6
const SPEED_REACH := 40.0
const RED_REACH := 60.0
const WRONG_WAY := 3.0
## What a player with leave (`lenient`) may do: not a hit.
const WAVED := ["speed", "red", "oneway"]
const BUMP := 2.0
const RAM := 6.0
## Sight: eye heights (m) and the farthest a unit sees.
const EYE := 2.2
const TARGET_EYE := 1.2
const SIGHT_REACH := 160.0
## Tired chasers (TIRE_AT) look less far, so that a slow driver can still open the gap (not in a raid).
const SIGHT_TIRED := 110.0
## Speed traps: limit + TRAP_OVER inside the RADAR m before the officer; stop within LIZAK_STOP
## m under LIZAK_SLOW → pull-over; LIZAK_PAST m past → koguty 1; stopped elsewhere
## LIZAK_GIVE_UP s → calm; re-arms after TRAP_REARM s. Cars come within TRAP_BAND m.
const TRAP_OVER := 20.0 / 3.6
const RADAR := 40.0
const LIZAK_STOP := 20.0
const LIZAK_SLOW := 8.0 / 3.6
const LIZAK_PAST := 30.0
const LIZAK_GIVE_UP := 6.0
const LIZAK_LONGEST := 15.0
const LIZAK_RELOCATION := 3.0
const TRAP_REARM := 60.0
const TRAPS_A_DAY := 3
## A trap joins the minimap this near (or from the radio): 60 m past the radar's reach, so there is
## time to brake (it was 60 m, about a second before the radar at 70 km/h).
const TRAP_KNOWN := 100.0
## The limit sign on the minimap: up while a patrol or a known radar ahead is within SIGN_REACH m, and
## SIGN_HOLD s after the last street under the car (a junction between two edges doesn't blink it).
const SIGN_REACH := 180.0
const SIGN_HOLD := 2.0
## How far to the side of a radar's line its road may bend over SIGN_REACH m.
const SIGN_SIDE := 30.0
const TRAP_BAND := 320.0
## Megaphone lines: one every MEGAPHONE_GAP s in the city, UNIT_GAP s per unit; in a chase the
## untagged lines every CHASE_LINES s.
const MEGAPHONE_GAP := 8.0
const UNIT_GAP := 20.0
const CHASE_LINES := Vector2(10.0, 12.0)
## Chasers re-plan once a second (one unit a frame), the search bounded at MAX_COST m (the rule
## lives in police/chase_route.gd since racer AI step 6b part 2: the race bench drives it too).
const MAX_COST := ChaseRoute.MAX_COST
## Searching: a unit drives on as in the chase until it is THERE m from the last-seen place, or for RUSH
## s (stuck: longer than a search nobody disturbs); then to the junctions of police/search_area.gd, their distances bounded at LOOK_COST m.
const THERE := 30.0
const RUSH := 10.0
const LOOK_COST := 500.0
## No patrol car appears within this of the player during the cooldown.
const COOLDOWN_SPAWN := 200.0
## The pull-over: a line's time, the reply's auto-pick, the longest it may take.
const BEAT := 2.4
const REPLY_AUTO := 5.0
const TALK_LONGEST := 12.0
## The officer's lemon hi-vis and navy trousers (the trousers palette's first, actor.gdshader).
const OFFICER_SHIRT := Color("#e8f23a")
const OFFICER_TROUSERS := 0.1
## Halos at night: blue and red pools on the road beside a flashing car; the searchlight.
const HALO_SIZE := 5.0
const HALO_BLUE := Color(0.24, 0.48, 1.0, 1.0)
const HALO_RED := Color(1.0, 0.23, 0.23, 0.8)
## Colour-safe: white instead of red beside the blue.
const HALO_SAFE := Color(1.0, 0.97, 0.88, 0.8)
const SEARCHLIGHT := 9.0
## Test drivers (--police-auto, the soak's roaming autopilot).
const ESCAPE_TOP := 30.0

## Loop 3g-2, the escort (police.md 8.1, 14): a patrol car within ESCORT_JOIN m joins, else one is
## placed out of sight ESCORT_AHEAD m (up to ESCORT_FAR m) ahead on the route (always on the
## session's first rescue, then ESCORT_CHANCE of the time, *guess*); it keeps ESCORT_LEAD m
## ahead along the route, waits while the player is over ESCORT_WAIT m behind, drops behind once
## overtaken by ESCORT_PASSED m; +ESCORT_BONUS s on the rescue clock.
const ESCORT_JOIN := 200.0
const ESCORT_AHEAD := 150.0
const ESCORT_FAR := 400.0
const ESCORT_CHANCE := 0.5
const ESCORT_LEAD := Vector2(15.0, 25.0)
const ESCORT_WAIT := 60.0
const ESCORT_PASSED := 4.0
const ESCORT_BONUS := 10.0
## The escort's own pace in the 15-25 m band (m/s, 45 km/h, *guess*).
const ESCORT_PACE := 12.5
## It stops this many metres before the route's end (the hospital) and waits for the hand-over.
const ESCORT_THERE := 20.0
## A town car between the player and the escort (within this many metres of the line from one to
## the other): the player can't close up through it, so the escort doesn't slow down to wait.
const ESCORT_BETWEEN := 4.0
const ESCORT_SPEAKER := "Sierżant Bogdan"
## Loop 3g-2, races (police.md 3, 8.2): a race seen within this of a patrol car or a trap.
const RACE_REACH := 60.0
## Loop 3g-2, the first contact (police.md 1, 5.2): set up FIRST_DELAY s after the first race,
## the car parked FIRST_AHEAD m ahead on the player's road; dropped (and set up again
## FIRST_RETRY s later) if the player goes FIRST_DROP m away or FIRST_LONGEST s pass.
const FIRST_KEY := "police_first_contact"
const FIRST_DELAY := 6.0
const FIRST_AHEAD := 150.0
const FIRST_DROP := 450.0
const FIRST_LONGEST := 90.0
const FIRST_RETRY := 20.0
const FIRST_TRIES := 4
const FIRST_SLOT := 3
const HOLD_SPEED := 1.6
const ROAM_OVER := 2.0

## Set by main.gd.
var map: Node3D
var graph: LaneGraph
var traffic: Node3D
var soft_things: SoftThings
## How far the first car of a broken-up roadblock is before the second pulls out after it.
const PULL_CLEAR := 8.0
## The city's parked bays are available even before the sector at a junction loads.
var _parked_bays := PackedFloat32Array()
## The bays filed by BAY_CELL m cell (Vector2i -> Array of offsets into _parked_bays), so a
## barrier's occupancy test reads a few cells, not the whole city (audit #1551: 5,390 bays).
var _bay_cells := {}
const BAY_CELL := 64.0
var car: CharacterBody3D
var cam: Camera3D
var hud: CanvasLayer
var bubbles: Control
var dialogue: Node
var wallet: Node
var walkers: Node3D
var radio: Node
var sfx: Node3D
var jobs: Node
var missions: Node
var tod: Node
## Loop 3g-2: the rivals (a race seen), the pedestrian zones (guards.gd) and the zone the car is in
## now (main.gd sets it every frame).
var rivals: Node
var ped_zones: RefCounted
var zone := ""
## F's asks (2026-10-30): the zones' 20 km/h cap is on (Settings → JAZDA; off by default): the
## guards' zone pill and whistle only then (main.gd sets it every frame).
var zone_cap := false
var guards: Guards
## World position -> HUD pixels.
var project: Callable
## First-hour step 2: Mirek's garage ring (garage.gd `at`, INF while it is not shown yet), -> Vector3.
var garage_at: Callable
## The player is in the helicopter (main.gd, every frame).
var flying := false
## Loop MW-6: Spacer (spacer.gd, vision.md 4.3): the speed traps give the warning only, nothing
## chases (the gentle joke stays: the megaphone line).
var gentle := false
## No patrol cars in town: a street race has shut its streets (closed_race.gd). Read at every look round, so that the traffic
## level's own number doesn't bring them back.
var off_duty := false
## () -> bool: the player drives with somebody the police wave through (the wedding quest's convoy, wedding.gd):
## speeding, a red light and a one-way street are nothing, the guards neither talk nor clamp. A ram still counts.
var lenient := Callable()
## StreetMeet owns the pedals from staging until its drag ends.
var drag_active := false
## Flags (main.gd parses them; README's flags table).
var opts := {}
var now := false
var log_on := false
## check_police.gd: when set, every `police:` line `_log` makes is also appended here (printed or
## not), so the check can hold the lines against the patterns tools/verify.sh's police runs grep.
var log_sink = null
var auto := ""
## --pedal (main.gd's hold_pedal) and --autopilot, for the test drivers.
var pedal := ""
var autopilot := false
## The Traffic level now (Settings can change it): the patrol count follows.
var level_now: Callable

## A pull-over hold belongs to a single uninterrupted stretch of CHASE.
var phase := Phase.CALM:
	set(next):
		if phase != next:
			_still = 0.0
			catch_share = -1.0
			_catch_keep = 0.0
			# Searching and reacquiring continue the same escape objective.
			if next != Phase.SEARCH and (next != Phase.CHASE or phase != Phase.SEARCH):
				_auto_edge_failed = false
		phase = next
var level := 0
var top_level := 0
## The chase or stop that ended last, for the play stats: its highest level (0: a stop with no
## chase), its length (s) and what started it.
var last_chase := {"level": 0, "secs": 0, "why": ""}
var strikes := 0
## Seconds of play, of the cooldown left, of the chase (from its start).
var clock := 0.0
var cooldown := 0.0
var chase_t := 0.0
var grace_over := false
var chases_started := 0
var chases_ended := 0
var day := 0
var _in_chase := false

var _units: Array = []
var _free: Array = []
## Dismissed units still parked because another car holds their way out (`dismiss`).
var _waiting_out: Array = []
## The stadium car gets one unit of its own, even when the dispatch pool is full.
var _scene_reserve: Unit
var _unit_of := {}
var _engaged: Array = []
## Racer AI step 6b part 2: the replan rule and the chase's race session (the chasers on the
## racers' driver), police/chase_route.gd; police_unit.gd joins and leaves it.
var chase_route: ChaseRoute
var _is_chaser := func(u) -> bool: return u.role() == "chaser"
var _tick_t := 0.0
var _frame := 0
var _strike_t := 0.0
var _megaphone := 0.0
var _chase_line := 0.0
var _rise_wait := 0.0
var _level_at := 0.0
## The barrier this level still owes ("", "blocker", "roadblock"), the wait before the next try,
## the reason last logged for not placing it.
var _barrier_due := ""
var _barrier_wait := 0.0
var _barrier_note := ""
var _barrier_quiet := false
var _chase_why := ""
var _unseen := 0.0
## The raid's hold left (s; RAID_HOLD from police.raid).
var _raid_t := 0.0
## A raid contributed pursuers to this chase (RAID_ESCAPE counts), until it ends.
var raid_chase := false
## The raid started the chase and can call it off when the meet is given up.
var _raid_owns_chase := false
var _raid_pullover := true
## Where the raid found the car (INF: no such raid, or the car has been RAID_LEFT m away since).
var _raid_found := Vector3.INF
var _search_t := 0.0
## The search's length this frame (SEARCH, or SEARCH_HIDDEN in a hiding spot).
var _search_need := SEARCH
## The pill's bar (first-hour step 2): in the chase, the share of the escape made (the gap to the
## nearest unit against the metres needed, or the time out of sight against UNSEEN, the larger);
## in the search, the share of the search left.
var gap_share := 0.0
## Hiding spots (map x, z) found so far, the next edge to look at, the ones shown now.
var _hides := PackedVector2Array()
var _hide_next := 0
var _hide_shown := PackedVector2Array()
var _on_map := []  # the last _map_marks()
var _still := 0.0
## The being-caught bar: the share of PULL_HOLD stood (0..1), -1 while nobody is about to catch the car.
var catch_share := -1.0
var _catch_keep := 0.0
var _catch_words: Array = []
## What the police know of the car: where they last saw it, on which street (-1: off the roads) and
## how far along, how fast (`chase_route.live`: that is where it is now: seen, or not KNOW s ago).
var _last_seen := Vector3.ZERO
var _last_edge := -1
var _last_s := 0.0
var _last_vel := Vector2.ZERO
## The search: where to look, its number (police_unit.gd: a unit that has come to the place), its
## seconds (the escape's own clock `_search_t` stands still while someone sees the car), a far
## sighting's seconds so far, and what of the clock a far sighting left for the next search.
var search_area := SearchArea.new()
var search_n := 0
var search_age := 0.0
var _glimpse := 0.0
var _search_kept := 0.0
var _rewarded := false
var _zl0 := 0
## The player on the lane graph (5 Hz): edge, s, the road's limit (m/s), red light / wrong way.
var _edge := -1
var _s := 0.0
var _limit := 50.0 / 3.6
var _ran_red := false
var _wrong_t := 0.0
var _sign_until := 0.0
var _pill_note := ""
var _pill_note_en := ""
var _pill_note_t := 0.0
## Speed traps: today's active ones in the map (dictionaries), the one waving.
var traps: Array = []
var _lizak_trap: Dictionary = {}
var _lizak_t := 0.0
var _lizak_still := 0.0
var _lizak_car_at := Vector3.ZERO
var _car_relocation: CarRelocation
var _today := 0
var _trap_exposure_serial := 0
var _traps_announced := -1.0e9
## The pull-over.
var talk: Talk
var _talk_unit = null
var _talk_tag := ""
var _line = null
var _beat_t := 0.0
var _talk_t := 0.0
var _caution_n := 0
var _routine := false
var _balloon: Control
var _dm: Node
var _resource: Resource
## Halos and the searchlight (night).
var _halo_mm: MultiMesh
var _halo_mmi: MultiMeshInstance3D
var _halo_buf := PackedFloat32Array()
## Test drivers.
var _ghost = null
var _mask := -1
var _auto_flip := 0
var _offences: Array = []
var _b4_t := 0.0
## The soak's B4: the closest the car came to a screen edge in a chase (a share of the screen).
var _b4_worst := 1.0
var _lane_worst := 0.0

## Loop 3g-2, the escort: its unit, the hospital node's route (cached by node), the state ("lead",
## "behind"), the rescue it belongs to, and the session's rescues so far.
var _escort = null
var _escort_routes := {}
var _escort_state := ""
var _escort_for := -1
var _escort_tried := -1
var _rescues := 0
var _escort_said := false
var _escort_flip := 0.0
var _escort_lead := INF
## Loop 3g-2: a race seen while no chase could start (logged once a race).
var _race_noted := false
## Loop 3g-2: the kebab's heat stood still for the card.
var _froze_heat := false
## Loop 3g-2, the first contact: its spot (a trap's dictionary) while set up, the wait before
## the next set-up (-1: not armed), the tries this session.
var _first: Dictionary = {}
var _first_wait := -1.0
var _first_t := 0.0
var _first_tries := 0
## Loop 3g-2: the guard in the conversation (null for a police pull-over).
var _guard = null
## Loop 3g-2, test drivers: --guards' waypoints.
## Loop MW-3 (vision.md 3.1): the patrol cars parked by the clubs (crowds.gd `club_park`): club id
## -> {e, s, lane, car: Vector2, yaw, unit}. Role "club": parked, sees nothing, starts nothing.
var _clubs := {}
var _waypoints: Array[Vector2] = []
var _waypoints_done := false
var _follow_last := false
var _auto_edge_failed := false


## The car resets interpolation after instant moves such as a map jump or a tow.
class CarRelocation extends Node:
	signal relocated

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESET_PHYSICS_INTERPOLATION:
			relocated.emit()


func setup(nodes: Dictionary, data: Dictionary, world: Node3D) -> void:
	for k in nodes:
		set(k, nodes[k])
	if graph != null:
		graph.streets_changed.connect(func() -> void: _escort_routes.clear())
	_parked_bays = PackedFloat32Array(data.get("parked", []))
	_bay_cells.clear()
	for i in range(0, _parked_bays.size() - 3, 4):
		var c := Vector2i(floori(_parked_bays[i] / BAY_CELL), floori(_parked_bays[i + 1] / BAY_CELL))
		if not _bay_cells.has(c):
			_bay_cells[c] = []
		(_bay_cells[c] as Array).append(i)
	now = opts.get("now", false)
	log_on = opts.get("log", false)
	if opts.get("old_way", false):
		traffic.siren_way = false
	auto = String(opts.get("auto", ""))
	day = int(opts.get("day", 0))
	_today = _caution_day()
	for t in String(opts.get("offences", "")).split(",", false):
		var fk := t.split(":")
		if fk.size() == 2:
			_offences.append([int(fk[0]), fk[1]])
	for i in POOL + 1:
		var u := Unit.new(i + 1)
		u.police = self
		u.traffic = traffic
		u.build()
		add_child(u)
		if i == POOL:
			_scene_reserve = u
		else:
			_units.append(u)
			_free.append(u)
	traffic.police_spawned.connect(_on_spawned)
	traffic.police_released.connect(_on_released)
	traffic.bumped_police.connect(_on_bumped)
	# Racer AI step 6b part 2: the chasers' route planner now, while the city builds.
	chase_route = ChaseRoute.new()
	chase_route.setup(graph, traffic, RacePlanner.new(graph))
	traffic.turned_back.connect(_on_turned_back)
	traffic.hop_refused.connect(_on_hop_refused)
	traffic.police_target = PATROLS[clampi(int(opts.get("traffic_level", 2)), 0, 3)]
	traffic.patrol_wait = 5.0 if now else 20.0
	_load_traps(data)
	_build_halos(world)
	_balloon = Balloon.new()
	_balloon.pt = hud.pt
	hud.add_panel(_balloon, "bottom")
	_balloon.advanced.connect(primary)
	_balloon.replied.connect(_on_reply)
	# Loop 3g-2: the city guards; accepting a rescue ends a chase.
	guards = Guards.new()
	guards.name = "Guards"
	add_child(guards)
	guards.setup(self)
	_car_relocation = CarRelocation.new()
	_car_relocation.relocated.connect(teleported)
	car.add_child(_car_relocation)
	if missions != null and missions.has_signal("accepted"):
		missions.accepted.connect(_on_rescue_accepted)
	if radio != null:
		radio.station_changed.connect(_on_station)
	# Dialogue Manager and the conversation now, while the city builds (~70 ms on the Mac): at the
	# first pull-over it would be a hitch just as the card opens.
	_ensure_dm()
	_zl0 = wallet.zl
	_log("start (%s, traffic %d patrols, wallet %d zł)" % ["no grace, no cooldown" if now else "grace %d s" % int(START_GRACE),
			traffic.police_target, wallet.zl])


func _exit_tree() -> void:
	if is_instance_valid(_car_relocation):
		_car_relocation.queue_free()
	if wallet != null:
		_log("wallet %d zł → %d zł (end; chases %d started, %d ended%s; b4 closest to an edge %.2f; lanes worst %.2f m)" % [
				_zl0, wallet.zl, chases_started, chases_ended, ", 1 running" if _in_chase else "", _b4_worst, _lane_worst])
	_untangle()
	if _dm != null and Engine.has_singleton("DialogueManager") and Engine.get_singleton("DialogueManager") == _dm:
		Engine.unregister_singleton("DialogueManager")


## Dialogue Manager 4.1.0 writes each line it reads back into the resource's own `lines` (a
## line's data gets `resource` = the resource itself): a reference cycle that leaked the
## resource at exit ("1 resources still in use"). Cleared after every conversation.
func _untangle() -> void:
	if _resource != null:
		for data in _resource.lines.values():
			(data as Dictionary).erase("resource")


func _log(text: String) -> void:
	if log_on or log_sink != null:
		var line := "police: %s (frame %d, %.1f s)" % [text, _frame, clock]
		if log_on:
			print(line)
		if log_sink != null:
			log_sink.append(line)


# --- the frame -------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if dt <= 0.0 or graph == null:
		return
	var t0 := Time.get_ticks_usec()
	_step(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _step(dt: float) -> void:
	_frame += 1
	clock += dt
	cooldown = maxf(0.0, cooldown - dt)
	_megaphone -= dt
	_chase_line -= dt
	_rise_wait -= dt
	_pill_note_t -= dt
	if strikes > 0:
		_strike_t += dt
		if _strike_t >= STRIKE_FADE:
			strikes -= 1
			_strike_t = 0.0
	traffic.police_min_dist = COOLDOWN_SPAWN if cooldown > 0.0 else 0.0
	_test_frame()
	if flying and phase in [Phase.CHASE, Phase.SEARCH]:
		_end("heli")
	_tick_t += dt
	if _tick_t >= TICK and TickTurns.mine(self, _tick_t - TICK):
		_tick_t -= TICK  # a late tick keeps its remainder, so the number of ticks stays the same
		_perceive()
		_pull_waiting()
		_escort_tick()
		guards.zone = zone
		guards.zone_cap = zone_cap
		guards.tick()
		_clubs_tick()
		for u in _units:
			if u.driver != null:
				u.tree.blackboard.set_value("phase", PHASES[phase])
				u.tick()
	guards.frame(dt)
	_first_frame(dt)
	match phase:
		Phase.LIZAK:
			_lizak_frame(dt)
		Phase.CHASE, Phase.SEARCH:
			_chase_frame(dt)
		Phase.PULLOVER:
			_talk_frame(dt)
	_traps_frame()
	_replan_one()
	chase_route.frame()
	_hud_frame()
	_halos_frame()


# --- units -----------------------------------------------------------------------------------

func _on_spawned(d) -> void:
	_bind(d, "patrol")


func _on_released(d) -> void:
	var u = _unit_of.get(d)
	if u != null:
		if d.patrol and u.role() == "patrol":
			# The next patrol car: a while after one the player met, soon after one they didn't.
			traffic.patrol_wait = maxf(traffic.patrol_wait, randf_range(PATROL_GAP.x, PATROL_GAP.y) if u.met else PATROL_MISSED)
		_unbind(u)


func _bind(d, role: String, reserved_scene := false):
	var u: Unit
	if reserved_scene:
		if _scene_reserve == null or _scene_reserve.driver != null:
			return null
		u = _scene_reserve
		_units.append(u)
	else:
		if _free.is_empty():
			return null
		u = _free.pop_back()
	u.bind(d, role)
	_unit_of[d] = u
	return u


func _unbind(u) -> void:
	chase_route.leave(u.driver)
	_unit_of.erase(u.driver)
	_engaged.erase(u)
	chase_route.forget(u)
	search_area.forget(u)
	_first_exposure_clear(u)
	for t in traps:
		_detach_trap(u, t)
	for c: Dictionary in _clubs.values():
		if c["unit"] == u:
			c["unit"] = null
	if _talk_unit == u:
		_talk_unit = null
	u.unbind()
	if u == _scene_reserve:
		_units.erase(u)
	else:
		_free.append(u)


## A unit's car leaves the street (out of sight), or, on screen, rejoins the traffic.
func dismiss(u) -> void:
	if u.driver == null:
		return
	_engaged.erase(u)
	if traffic.on_screen(u.driver.pos, 2.0):
		if u.driver.parked:
			if _way_out_clear(u):
				pull_out(u)
			elif not u in _waiting_out:
				_waiting_out.append(u)
		u.set_role("patrol")
	else:
		traffic.remove(u.driver)


## The roadblock's two cars share one station and one outer lane, so the second stays parked until
## the first is PULL_CLEAR m away.
func _way_out_clear(u) -> bool:
	var d = u.driver
	var lane: int = graph.e_lanes[d.edge] - 1
	for other in _units:
		var o = other.driver
		if other != u and o != null and o.active and not o.parked and o.edge == d.edge and o.lane == lane \
				and absf(o.s - d.s) < PULL_CLEAR:
			return false
	return true


func _pull_waiting() -> void:
	for u in _waiting_out.duplicate():
		if u.driver == null or not u.driver.parked or u.role() != "patrol":
			_waiting_out.erase(u)  # gone, taken by a chase or given another job
		elif _way_out_clear(u):
			_waiting_out.erase(u)
			pull_out(u)


## A parked unit (a trap's car, a blocker) pulls out onto its road's outer lane.
func pull_out(u) -> void:
	var d = u.driver
	var e: int = d.edge
	var lane: int = graph.e_lanes[e] - 1
	traffic.unpark(d, e, lane, clampf(d.s, graph.e_s0[e] + 1.0, graph.e_s1[e] - 1.0))
	_first_exposure_clear(u)
	for t in traps:
		_detach_trap(u, t)


## The first-contact unit's encounter ends for the street counter only; play keeps main's
## behaviour (the first-contact trap is not released here).
func _first_exposure_clear(u) -> void:
	if Exposure.active != null and _first.get("unit") == u:
		_trap_exposure(_first, Exposure.Stage.CLEARED)


func _detach_trap(u, t: Dictionary) -> void:
	if t.get("unit") != u:
		return
	_trap_exposure(t, Exposure.Stage.CLEARED)
	t["unit"] = null
	_officer(t, false)


## G13 leftovers (2026-11-02): the chasers' and the escort's top speed, Unit.CHASE_SHARE of the
## player's own (car.gd max_speed x top_mult: the Ołdi TT and the engine levels), so a bought car
## never outruns every patrol at a walk. The nitro's lift is left out on purpose: a burn is the one
## way to open a quick gap. A stand-in car without the fields gets the hatch's CHASE_TOP.
## First-hour step 2: after TIRE_AT s of a chase the chasers tire (Unit.TIRED_SHARE); the escort's
## pace outside a chase stays.
func chase_top() -> float:
	var share := Unit.TIRED_SHARE if chasing() and chase_t >= TIRE_AT else Unit.CHASE_SHARE
	if car == null or not ("top_mult" in car and "max_speed" in car):
		return Unit.CHASE_TOP * share / Unit.CHASE_SHARE
	return (float(car.cruise_top()) if car.has_method("cruise_top") else float(car.max_speed) * float(car.top_mult)) * share


## How far the police see the car now (m).
func sight_reach() -> float:
	return SIGHT_TIRED if chasing() and chase_t >= TIRE_AT and not raid_chase else SIGHT_REACH


func chasing() -> bool:
	return phase == Phase.CHASE or phase == Phase.SEARCH


func request_replan(u) -> void:
	chase_route.ask(u)


## One route a frame at most: the chasers by turns once a second, and anyone who asked
## (police/chase_route.gd `next`). In a chase to the player's street (`goal_of`), on the racers'
## driver (`send`: only a new goal remakes anything): the street they know it on (`_learn`), so in the
## search the one it was lost on; a unit that has come there looks round, junction by junction.
func _replan_one() -> void:
	var u = chase_route.next(_engaged, clock, _is_chaser)
	if u == null:
		return
	if u.driver == null or not u.driver.active or u.driver.parked:
		return
	chase_route.routed(u, clock)
	var d = u.driver
	if u.looking():
		if u.spot >= 0:
			return
		var node := search_area.spot_for(u, _xz(d.pos), search_age)
		if node < 0:
			return
		u.spot = node
		u.spot_t = 0.0
		_log("unit %d looks at %s (%.1f s into the search)" % [u.number, graph.node_pos[node].round(), search_age])
		d.goal = graph.node_pos[node]
		traffic.race_to(d, node, graph.distances_to(node, LOOK_COST))
		return
	var goal := ChaseRoute.goal_of(graph, _last_edge, _xz(_last_seen))
	if goal >= 0:
		chase_route.send(d, goal)


## Racer AI step 6b part 2: a chaser on the racers' driver found its street blocked, or a hop
## not empty (none dares one): its metres to the goal without it (the chase's session).
func _on_turned_back(d) -> void:
	chase_route.turned_back(d)


func _on_hop_refused(d) -> void:
	chase_route.hop_refused(d)


## The police know where the car is: now, on the street under it.
func _learn() -> void:
	_last_seen = car.global_position
	_last_edge = _edge
	_last_s = _s
	_last_vel = _xz(car.vel)
	chase_route.live = true


## Searching: has this unit come to the place they last saw the car (or to the end of its street), or
## tried for RUSH s? Then it looks round.
func at_last_seen(u) -> bool:
	var at := _xz(u.driver.pos)
	return search_age >= RUSH or at.distance_to(_xz(_last_seen)) < THERE \
			or (chase_route.goal >= 0 and at.distance_to(graph.node_pos[chase_route.goal]) < SearchArea.LOOKED)


## The search's circle for the map: (x, z, radius), or INF outside a search.
func search_circle() -> Vector3:
	return Vector3(_last_seen.x, _last_seen.z, search_area.radius(search_age)) if phase == Phase.SEARCH else Vector3.INF


# --- perception (5 Hz, one pass) -------------------------------------------------------------

func _perceive() -> void:
	var p := car.global_position
	var hidden := _hidden(p)
	var in_car := not flying
	var reach := sight_reach()
	if level_now.is_valid():
		traffic.police_target = 0 if off_duty else PATROLS[clampi(level_now.call(), 0, 3)]
	_track_player()
	for u in _units:
		u.line_wait -= TICK
		u.warn_wait -= TICK
		var d = u.driver
		if d == null:
			continue
		u.dist = Vector2(d.pos.x - p.x, d.pos.z - p.z).length()
		u.sees = in_car and u.dist < reach and (not hidden or u.dist < 15.0) and _sight(d.pos, p)
		u.spots = u.sees and (u.dist < ROUND or Vector2(p.x - d.pos.x, p.z - d.pos.z).dot(Vector2(-sin(d.yaw), -cos(d.yaw))) > 0.0)
		if u.dist < MET:
			u.met = true
	if in_car and _may_offend():
		_offences_seen()
		_race_seen()
	else:
		# Astra bug hunt 2026-12-07 B-17: a rescue's offences expire on the tick they happen.
		_ran_red = false
		_wrong_t = 0.0
	if log_on and _frame % 3600 < 12 and _frame > 12:
		var cars := 0
		for u in _units:
			cars += int(u.driver != null)
		_log("status: %s at %d,%d, %d km/h, %d police cars, strikes %d" % [PHASES[phase], roundi(p.x), roundi(p.z),
				roundi(car.vel.length() * 3.6), cars, strikes])
	if phase == Phase.CHASE and clock - _level_at >= LEVEL_HOLD:
		for u in _units:
			# A second unit seeing the player close joins and raises the level.
			if u.driver != null and not u in _engaged and u.role() == "patrol" and u.sees and u.dist < SECOND_UNIT:
				if _raise("second unit %d" % u.number, true):
					_engage(u, "chaser")
					break  # the next patrol has to wait for the new level's hold
	if chasing():
		chase_route.perceive(_last_edge, _xz(_last_seen))
	_lane_check()


## The player on the lane graph: the road (its limit), stop lines crossed on red, the wrong way.
func _track_player() -> void:
	if flying:
		_edge = -1
		return
	var p := _xz(car.global_position)
	var v := _xz(car.vel)
	var speed := v.length()
	var fwd := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	var hit: Array = ChaseRoute.player_street(graph, p, fwd, speed)
	if hit.is_empty():
		var any: Array = graph.snap(p, 7.0)
		if not any.is_empty() and speed > 3.0 and graph.e_reverse[any[0]] < 0 \
				and graph.direction(any[0], any[2]).dot(v / speed) < -0.5:
			_wrong_t += TICK
		else:
			_wrong_t = 0.0
		_edge = -1
		return
	_wrong_t = 0.0
	var e: int = hit[0]
	var s: float = hit[2]
	if e == _edge and s > _s:
		var stops: PackedFloat32Array = graph.e_stops[e]
		for k in range(0, stops.size(), 3):
			var at := stops[k]
			if _s + 2.0 < at and s + 2.0 >= at and graph.light(int(stops[k + 1]), int(stops[k + 2])) == LaneGraph.RED:
				_ran_red = true
	_edge = e
	_s = s
	_limit = graph.e_speed[e]


func _may_offend() -> bool:
	if phase == Phase.PULLOVER or phase == Phase.LIZAK:
		return false
	# Loop 3g-2: a rescue in PICKUP or DROPOFF (the escort) perceives nothing.
	if _rescue_on():
		return false
	return true


## Loop 3g-2 (police.md 8.1): a rescue in PICKUP or DROPOFF: the police see nothing, start nothing.
## The quest's leave (`lenient`) is on now.
func waved_through() -> bool:
	return lenient.is_valid() and bool(lenient.call())


func _rescue_on() -> bool:
	return missions != null and missions.has_target()


## Nothing police-side is going on (guards.gd: talks and the clamp wait for it).
func calm() -> bool:
	return phase == Phase.CALM


## A drag may stage once any existing stop has released the car.
func can_stage_drag() -> bool:
	return phase != Phase.PULLOVER and not guards.holds()


## Loop 3g-2 (police.md 3, 8.2): a street race within 60 m of a patrol car or a trap's car, in
## sight: koguty 1 on the player (the rival keeps racing; rivals don't see the police).
func _race_seen() -> void:
	if phase != Phase.CALM or rivals == null or not rivals.in_race():
		_race_noted = false if rivals == null or not rivals.in_race() else _race_noted
		return
	for u in _units:
		if u.driver == null or not u.role() in ["patrol", "trap"] or not u.sees or u.dist >= RACE_REACH:
			continue
		if _may_chase():
			_start_chase(1, u, "race seen, unit %d %.0f m away" % [u.number, u.dist])
		elif not _race_noted:
			_race_noted = true
			_log("race seen by unit %d (%s)" % [u.number, "cooldown" if cooldown > 0.0 else "grace"])
		return


func _offences_seen() -> void:
	var speed: float = car.vel.length()
	var p := car.global_position
	for u in _units:
		if u.driver == null or u.role() != "patrol" or not u.sees or u.warn_wait > 0.0:
			continue
		var d = u.driver
		var to := Vector2(p.x - d.pos.x, p.z - d.pos.z)
		var ahead := Vector2(-sin(d.yaw), -cos(d.yaw))
		var in_cone := to.dot(ahead) >= 0.0
		if in_cone and u.dist < SPEED_REACH and speed > _limit + SPEED_OVER:
			_offence("speed", u)
			return
		if _ran_red and u.dist < RED_REACH:
			_ran_red = false
			_offence("red", u)
			return
		if _wrong_t >= WRONG_WAY and u.dist < RED_REACH:
			_wrong_t = 0.0
			_offence("oneway", u)
			return
	_ran_red = false


## Is the line between a unit's eye and the player's car clear of the roof grid?
func _sight(a: Vector3, b: Vector3) -> bool:
	return map.roof_line_clear(a + Vector3(0, EYE, 0), b + Vector3(0, TARGET_EYE, 0))


## Hiding spots: under a bridge deck or in a tunnel.
func _hidden(p: Vector3) -> bool:
	if flying:
		return false
	return map.in_tunnel(p.x, p.z, p.y) or map.ground_height(p.x, p.z) > p.y + 3.0


# --- offences and the state machine ----------------------------------------------------------

## An offence seen by `u` (null for a test's): a warning and a strike, or a chase.
func _offence(kind: String, u) -> void:
	if _rescue_on() and not chasing():
		_log("%s seen, on a rescue (nothing)" % kind)
		return
	if chasing():
		if kind == "ram":
			_ram_in_chase()
		return
	if phase != Phase.CALM:
		return
	if kind in WAVED and waved_through():
		_log("%s seen, with a wedding (nothing)" % kind)
		return
	var why := ""
	if kind == "ram":
		# A ram starts koguty 1 even in the cooldown; only the session's first minutes are spared.
		if not _start_grace():
			_start_chase(1, u, "ram")
			return
		kind = "bump"
	if clock < WARN_FROM and not now and not grace_over:
		_log("%s seen, before the warnings start" % kind)
		return
	if u != null:
		u.warn_wait = UNIT_GAP
	strikes += 1
	_strike_t = 0.0
	if cooldown > 0.0 and not now:
		why = " (cooldown)"
	elif _start_grace():
		why = " (grace)"
	_log("warn %s%s%s, strikes %d" % [kind, " (unit %d)" % u.number if u != null else "", why, strikes])
	hud.set_koguty(0, 3)
	sfx_cue("whoop")
	if kind == "oneway":
		_note("POD PRĄD!", "WRONG WAY!")
	else:
		_say(u, "police_warn", kind, true)
	if strikes >= 2 and _may_chase():
		_start_chase(1, u, "2 strikes")


## The session's first minutes, before the police have met the player (no chase).
func _start_grace() -> bool:
	return clock < START_GRACE and not grace_over and not now


## No chase starts now: the start grace or the cooldown after the last one.
func _may_chase() -> bool:
	return not gentle and not _start_grace() and (cooldown <= 0.0 or now)


func _ram_in_chase() -> void:
	if _rise_wait > 0.0:
		return
	if _raise("ram"):
		_rise_wait = RAM_GAP


func _on_bumped(d, _closing: float) -> void:
	var own: float = traffic.last_bump_own
	if flying or own < BUMP:
		return
	var u = _unit_of.get(d)
	if u != null and u.role() in ["ambulance", "pursuit"]:
		return  # road life (road_life.gd): the ambulance's own rules, a pursuit's none; never a police offence
	if u != null and u.role() == "crash":
		# The crash scenes: the scene's car stays put; the offence is anyone's (a ram's chase
		# goes to the nearest other unit).
		u = null
	_offence("ram" if own > RAM else "bump", u)


## Start only with a unit that can actually pursue, so a scene car cannot award an escape.
func _start_chase(lvl: int, u: Unit, why: String) -> void:
	if gentle:
		_log("no chase in Spacer (%s)" % why)
		return
	if not _can_start_chase(u):
		u = _nearest_unit()
		if u == null:
			_log("no chase: no eligible unit (%s)" % why)
			return
		var need := RAID_ESCAPE if raid_chase else ESCAPE_DIST
		if _xz(u.driver.pos).distance_to(_xz(car.global_position)) >= need:
			_log("no chase: no eligible unit within %.0f m (%s)" % [need, why])
			return
	phase = Phase.CHASE
	level = lvl
	top_level = lvl
	chase_t = 0.0
	gap_share = 0.0
	_unseen = 0.0
	_rewarded = false
	_rise_wait = RAM_GAP if why == "ram" else 0.0
	_level_at = clock
	_learn()
	_search_kept = 0.0
	grace_over = true
	strikes = 0
	chases_started += 1
	_in_chase = true
	_chase_why = why.get_slice(",", 0)
	_log("L%d (%s) unit %d" % [lvl, why, u.number])
	_log("wallet %d zł (chase start)" % wallet.zl)
	_engage(u, "chaser")
	if Exposure.active != null:
		var d = u.driver
		Exposure.report(&"police", &"police", "chase-%d" % chases_started, Exposure.Stage.ACTION,
				func() -> Vector3: return d.pos if d.active and u.driver == d and u.role() == "chaser" else Vector3.INF,
				why not in ["raid", "test"], "chase_start")
	_say(u, "police_chase", "start", true)
	chase_started.emit()
	_chase_line = randf_range(CHASE_LINES.x, CHASE_LINES.y)
	sfx_cue("whoop")
	_barrier_due = ""
	if lvl >= 2:
		_owe_barrier("roadblock" if lvl >= 3 else "blocker")


func _engage(u, role: String) -> void:
	if not u in _engaged:
		_engaged.append(u)
	u.set_role(role)
	if u.driver != null:
		# Seen now (perception runs at 5 Hz; the chase checks its distance every frame).
		var p := car.global_position
		u.dist = Vector2(u.driver.pos.x - p.x, u.driver.pos.z - p.z).length()
		u.sees = not flying and _sight(u.driver.pos, p)


## +1 level (koguty 2: a blocker, 3: the roadblock), unless at 3 or in the backstop's last NO_RISE s.
## `joined`: a second patrol came with it, so the backup is real at once. Patrol sightings wait for
## LEVEL_HOLD. Rams are exempt and use their own RAM_GAP cooldown.
func _raise(why: String, joined := false) -> bool:
	if level >= 3 or chase_t > BACKSTOP - NO_RISE:
		return false
	level += 1
	top_level = maxi(top_level, level)
	_level_at = clock
	_log("L%d (%s)" % [level, why])
	sfx_cue("whoop")
	if level == 2:
		if joined:
			_say(_chaser(), "police_chase", "backup", true, true)
		_owe_barrier("blocker", joined)
	elif level == 3:
		_owe_barrier("roadblock")
	return true


## This level's barrier: placed now, or as soon as the way ahead has room for one. `quiet`: the
## backup has been announced already.
func _owe_barrier(kind: String, quiet := false) -> void:
	_barrier_due = kind
	_barrier_note = ""
	_barrier_quiet = quiet
	_try_barrier()


func _try_barrier() -> void:
	_barrier_wait = BARRIER_RETRY
	var placed := _place_roadblock() if _barrier_due == "roadblock" else _place_blocker()
	if not placed:
		return
	var tag := "roadblock" if _barrier_due == "roadblock" else "backup"
	_barrier_due = ""
	# The chase's own first line has just been said when the level came with the start.
	if not _barrier_quiet and chase_t > 0.0:
		_say(_chaser(), "police_chase", tag, true, true)


## Why there is no barrier here, once per reason (the tries repeat).
func _no_barrier(text: String) -> bool:
	if text != _barrier_note:
		_barrier_note = text
		_log(text)
	return false


func _chase_frame(dt: float) -> void:
	chase_t += dt
	if _chaser() == null:
		_end("no units")
		return
	if chase_t >= BACKSTOP:
		_end("shift")
		return
	_hide_scan()
	if _barrier_due != "" and phase == Phase.CHASE:
		_barrier_wait -= dt
		if _barrier_wait <= 0.0:
			_try_barrier()
	var p := car.global_position
	var near := INF
	var near_any := INF
	var far := true
	var seen := false
	var nearest = null
	var need := RAID_ESCAPE if raid_chase else ESCAPE_DIST
	for u in _engaged:
		if u.driver == null:
			continue
		near_any = minf(near_any, u.dist)
		if u.dist < need:
			far = false
		if u.sees:
			seen = true
		# Only a chaser who sees the player on the same level can count toward the stop timer.
		if u.role() == "chaser" and u.sees and u.dist < near and absf(u.driver.pos.y - p.y) < PULL_LEVEL_GAP:
			near = u.dist
			nearest = u
	_raid_t = maxf(0.0, _raid_t - dt)
	# In the search a unit sees ahead of it only (`spots`), and a patrol that comes on the car joins.
	var spotted := false
	var close := false
	if phase == Phase.SEARCH:
		for u in _units:
			if u.driver != null and u.spots and (u in _engaged or (u.role() == "patrol" and u.dist < RESEEN)):
				spotted = true
				if u.dist < RESEEN:
					close = true
					if not u in _engaged:
						_log("unit %d joins the search" % u.number)
						_engage(u, "chaser")
	if not (spotted if phase == Phase.SEARCH else seen) and _in_garage(p):
		_end("garage")
		return
	if phase == Phase.CHASE:
		_unseen = 0.0 if seen else _unseen + dt
		if seen:
			_search_kept = maxf(0.0, _search_kept - dt)
		if _unseen < KNOW or _raid_t > 0.0:
			_learn()
		else:
			chase_route.live = false
		var lost := UNSEEN_FAR if far else UNSEEN
		gap_share = clampf(maxf(near_any / sight_reach(), _unseen / lost), 0.0, 1.0)
		if _unseen >= lost and _raid_t <= 0.0:
			phase = Phase.SEARCH
			chase_route.live = false
			_search_t = _search_kept
			_glimpse = 0.0
			search_age = 0.0
			search_n += 1
			search_area.start(graph, _last_edge, _last_s, _xz(_last_seen), _last_vel)
			_log("search (out of sight %.1f s%s)" % [_unseen, ", %.0f m away" % near_any if far else ""])
			return
		var speed: float = car.vel.length()
		var gap: float = near - (nearest.driver.length * 0.5 + 2.0 if nearest != null else 0.0)
		# (--police-auto=still, for the probes: the car stands and the chase goes on.)
		if _raid_found != Vector3.INF and Vector2(p.x - _raid_found.x, p.z - _raid_found.z).length() > RAID_LEFT:
			_raid_found = Vector3.INF
		var can_stop: bool = not drag_active and _raid_pullover and _raid_found == Vector3.INF and nearest != null and gap < PULL_DIST and auto != "still"
		if can_stop and speed < PULL_SPEED:
			if _still <= 0.0:
				_log("stopping by unit %d (%.1f m between the bumpers; pulled over after %.1f s still)" % [nearest.number, gap, PULL_HOLD])
			_still += dt
			if _still >= PULL_HOLD:
				_pull_over(_opener(""), nearest)
				return
		else:
			# PT-75: a stop shorter than PULL_HOLD is not a pull-over; the chase goes on, and the log says so.
			if _still > 0.0:
				_log("drove off after %.1f s still: the chase goes on" % _still)
			_still = 0.0
		_catch_keep = CATCH_KEEP if can_stop and speed < (CATCH_OFF if _catch_keep > 0.0 else CATCH_SPEED) else maxf(0.0, _catch_keep - dt)
		catch_share = _still / PULL_HOLD if _catch_keep > 0.0 else -1.0
		if _chase_line <= 0.0 and nearest != null:
			_chase_line = randf_range(CHASE_LINES.x, CHASE_LINES.y)
			_say(nearest, "police_chase", "", false)
	else:
		search_age += dt
		_glimpse = _glimpse + dt if spotted else 0.0
		if close or _glimpse >= GLIMPSE:
			# A far sighting between two houses doesn't cost the whole search again.
			var kept := 0.0 if close else _search_t * 0.5
			_resume_chase()
			_search_kept = kept
			_log("seen again (L%d)" % level)
			return
		if not spotted:
			_search_t += dt
		_search_need = SEARCH_HIDDEN if _hidden(p) else SEARCH
		gap_share = clampf(1.0 - _search_t / _search_need, 0.0, 1.0)
		if _search_t >= _search_need:
			_end("escaped")
	# The blockers and the roadblock that the chase has left behind go (police_unit.gd).
	if log_on:
		_b4_t += dt
		if _b4_t >= 1.0:
			_b4_t = 0.0
			_b4()


## Resume the same chase with a fresh sighting and no remaining search deadline.
func _resume_chase() -> void:
	phase = Phase.CHASE
	_search_t = 0.0
	_search_need = SEARCH
	_unseen = 0.0
	_search_kept = 0.0
	_learn()
	gap_share = 0.0


## First-hour step 2 (the spec's "changing the car", GTA's respray): the car in Mirek's garage
## ring while no unit sees it ends the chase as an escape.
func _in_garage(p: Vector3) -> bool:
	if not garage_at.is_valid() or flying:
		return false
	var g: Vector3 = garage_at.call()
	return g != Vector3.INF and Vector2(p.x - g.x, p.z - g.z).length() < GARAGE_RING


## First-hour step 2: the hiding spots, HIDE_SCAN road edges a frame while a chase runs (the whole
## graph once a session; a tunnel edge at once, a ground edge by the deck over its middle), and the
## HIDE_SHOWN nearest of those found for the minimap.
func _hide_scan() -> void:
	var n := graph.e_s0.size()
	var stop := mini(n, _hide_next + HIDE_SCAN)
	while _hide_next < stop:
		var e := _hide_next
		_hide_next += 1
		if e < graph.e_cf.size() and graph.e_cf[e] != 0:
			continue
		if graph.e_dk[e] >= 0:
			continue
		var mid := graph.point_at(e, (graph.e_s0[e] + graph.e_s1[e]) * 0.5)
		var under := graph.e_tn[e] >= 0
		if not under:
			under = map.ground_height(mid.x, mid.y) > map.terrain_height(mid.x, mid.y) + 3.0
		if not under:
			continue
		var apart := true
		for h in _hides:
			if h.distance_to(mid) < HIDE_APART:
				apart = false
				break
		if apart:
			_hides.append(mid)


## The HIDE_SHOWN hiding spots nearest the player within HIDE_REACH m (5 Hz, in a chase).
func _hides_near(p: Vector2) -> PackedVector2Array:
	var pick: Array = []
	for h in _hides:
		var d := h.distance_to(p)
		if d < HIDE_REACH:
			pick.append([d, h])
	pick.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	var out := PackedVector2Array()
	for k in mini(HIDE_SHOWN, pick.size()):
		out.append(pick[k][1])
	return out


## Ends a chase or a pull-over: "escaped", "garage" (an escape into Mirek's garage), "shift" (the
## hidden backstop), "heli", "pullover".
## The raid's chase ends with its quest (PT-52: the night meet given up from the map mid-raid):
## the police came for the meet, not for the player. A chase the player started stays on.
func stand_down() -> void:
	if _raid_owns_chase and chasing():
		_end("quit")


func _end(how: String) -> void:
	if Exposure.active != null:
		var id := "chase-%d" % chases_started
		Exposure.report(&"police", &"police", id, Exposure.Stage.RESPONDED, null, false, how)
		Exposure.report(&"police", &"police", id, Exposure.Stage.CLEARED)
	var t := chase_t
	last_chase = {"level": top_level, "secs": roundi(t), "why": _chase_why} if _in_chase else {"level": 0, "secs": 0, "why": ""}
	_barrier_due = ""
	raid_chase = false
	_raid_owns_chase = false
	_raid_pullover = true
	_raid_found = Vector3.INF
	_raid_t = 0.0
	var lost = _chaser()
	match how:
		"escaped", "garage":
			_log("escaped after %.1f s%s" % [t, " (Mirek's garage)" if how == "garage" else ""])
			if not _rewarded:
				_rewarded = true
				wallet.add_respect(ESCAPE_RESPECT)
				wallet.add_escape()
			if how == "garage":
				hud.toast("NOWY LAKIER, KTO PYTA?  +%d" % ESCAPE_RESPECT, "NEW PAINT, WHO'S ASKING?  +%d RESPECT" % ESCAPE_RESPECT)
			else:
				hud.toast("UCIECZKA!  +%d" % ESCAPE_RESPECT, "ESCAPED!  +%d RESPECT" % ESCAPE_RESPECT)
			sfx_cue("chord")
			_say_or_radio(lost, "police_lost", how)
		"shift":
			_log("end of shift after %.1f s (L%d)" % [t, top_level])
			hud.toast("KONIEC ZMIANY", "END OF SHIFT")
			_say_or_radio(lost, "police_lost", "shift")
		"heli":
			_log("end of shift (heli) after %.1f s" % t)
			_say_or_radio(lost, "police_lost", "heli")
		"pullover":
			_log("pull-over done")
		"guard":
			_log("guard talk done")
		"quit":
			_log("raid chase called off after %.1f s: the meet was given up" % t)
		"no units":
			_log("chase ended after %.1f s: no engaged chaser" % t)
		"rescue":
			# Loop 3g-2 (police.md 8.1): accepting a rescue ends the chase, straight to the cooldown.
			_log("chase ended after %.1f s: rescue accepted" % t)
			hud.toast("POLICJA ODPUSZCZA: RATUJESZ KOGOŚ", "THE POLICE BACK OFF: YOU'RE ON A RESCUE")
	if how in ["escaped", "garage"] and rivals != null and rivals.in_race() and not rivals.escape_bonus:
		# Loop 3g-2 (police.md 8.2): escaping during a race marks it: a win pays the stake x 1.2.
		rivals.escape_bonus = true
		_log("race marked +20 % for the escape")
	if _in_chase:
		_in_chase = false
		chases_ended += 1
	var done := _engaged.duplicate()
	if _talk_unit != null and not _talk_unit in done:
		done.append(_talk_unit)
	for u in done:
		if u.driver == null:
			continue
		u.tree.blackboard.set_value("pullover", false)
		u.driver.held = false
		if u.role() in ["blocker", "roadblock"]:
			dismiss(u)
		elif u.role() != "trap":
			u.set_role("patrol")
	_engaged.clear()
	_talk_unit = null
	phase = Phase.CALM
	level = 0
	top_level = 0
	strikes = 0
	grace_over = true
	# A guard's talk is not the police's: no cooldown after it.
	if how != "guard":
		cooldown = 0.0 if now else COOLDOWN
	if sfx != null:
		sfx.police_siren(Vector3.INF)
	hud.set_koguty(0, 0)
	_log("wallet %d zł → %d zł" % [_zl0, wallet.zl])
	chase_ended.emit(how)


func _chaser():
	for u in _engaged:
		if u.role() == "chaser" and u.driver != null:
			return u
	return null


## A patrol or a trap can leave its post to pursue. Dedicated scene and service units stay put.
func _can_start_chase(u: Unit) -> bool:
	return u != null and u.driver != null and u.driver.active and u.role() in ["patrol", "trap"]


## Find a substitute pursuer when an offence came from a unit that stays at its post.
func _nearest_unit() -> Unit:
	var best: Unit = null
	var best_d := INF
	var at := _xz(car.global_position)
	for u in _units:
		if _can_start_chase(u):
			var dist := at.distance_squared_to(_xz(u.driver.pos))
			if dist < best_d:
				best = u
				best_d = dist
	return best


# --- loop MW-3: the police by the clubs ------------------------------------------------------

## A patrol car parked across the street from a club's door (crowds.gd, Fri/Sat nights): the
## outer lane's kerb of the road nearest the door, on its far side, 8 m along. Returns where its
## officer stands (on the footway beside it, facing the road) as {officer: Vector3, officer_yaw,
## car: Vector3}, or {} with no road near. The car itself comes and goes with the player like a
## trap's (out of sight), as a unit of role "club": it never perceives, warns or chases.
func club_park(id: String, door: Vector2) -> Dictionary:
	if graph == null:
		return {}
	var hit: Array = graph.snap(door, 45.0, Vector2.ZERO, false, true)
	if hit.is_empty():
		return {}
	var best := {}
	for e: int in [hit[0], graph.e_reverse[hit[0]]]:
		if e < 0:
			continue
		var s := clampf(graph.project(e, door) + 8.0, graph.e_s0[e] + 3.0, graph.e_s1[e] - 3.0)
		var lane: int = graph.e_lanes[e] - 1
		var off := graph.lane_offset(e, lane) + 0.9
		var c := graph.point_at(e, s, off)
		if best.is_empty() or c.distance_to(door) > (best["car"] as Vector2).distance_to(door):
			best = {"e": e, "s": s, "lane": lane, "car": c, "off": off}
	var e: int = best["e"]
	var s: float = best["s"]
	var d := graph.direction(e, s)
	var nrm := (graph.point_at(e, s, float(best["off"]) + 1.0) - (best["car"] as Vector2)).normalized()
	var o: Vector2 = (best["car"] as Vector2) + nrm * 2.4 + d * 1.6
	best["yaw"] = atan2(-d.x, -d.y)
	best["unit"] = null
	if _clubs.has(id):
		club_leave(id)
	_clubs[id] = best
	var car3 := _v3(best["car"])
	_log("club %s: a car parked at %d,%d" % [id, roundi(car3.x), roundi(car3.z)])
	return {"officer": Vector3(o.x, map.ground_height(o.x, o.y), o.y), "officer_yaw": atan2(nrm.x, nrm.y), "car": car3}


## The club's car leaves (pulls out if on screen, else goes).
func club_leave(id: String) -> void:
	if not _clubs.has(id):
		return
	var u = _clubs[id]["unit"]
	_clubs.erase(id)
	if u != null and u.driver != null:
		dismiss(u)


## At 5 Hz: each club's car comes into the street out of sight within TRAP_BAND m of the player
## (or in the first 3 s), and goes again past TRAP_BAND + 100 m.
func _clubs_tick() -> void:
	if _clubs.is_empty():
		return
	var p2 := _xz(car.global_position)
	for id: String in _clubs:
		var c: Dictionary = _clubs[id]
		var at := _v3(c["car"])
		var dist := p2.distance_to(c["car"])
		var u = c["unit"]
		if u == null:
			if dist < TRAP_BAND and (clock < 3.0 or not traffic.on_screen(at, 2.0)) and not graph.works_at(c["car"], 3.0):
				var e: int = c["e"]
				var d = traffic.add_police(e, int(c["lane"]), clampf(float(c["s"]), graph.e_s0[e] + 1.0, graph.e_s1[e] - 1.0))
				if d == null:
					continue
				u = _bind(d, "club")
				if u == null:
					traffic.remove(d)
					continue
				traffic.park(d, e, float(c["s"]), at, float(c["yaw"]))
				c["unit"] = u
		elif dist > TRAP_BAND + 100.0 and u.driver != null and not traffic.on_screen(u.driver.pos, 2.0):
			traffic.remove(u.driver)


# --- the crash scenes ------------------------------------------------------------------------

## The crash scenes (crash_scenes.gd, 2026-11-01): a car of the police family parked at a scene
## at `at` heading `yaw`, standing in lane `lane` of edge e at s (the traffic stops behind it and
## goes round): shape 0 the patrol car, 2 the ambulance. A unit of role "crash" (lights on, sees
## nothing, starts nothing). The stadium's reserved car never joins a chase.
func scene_car(e: int, lane: int, s: float, at: Vector3, yaw: float, shape: int, reserved_scene := false):
	if (not reserved_scene and _free.is_empty()) or graph.works_at(Vector2(at.x, at.z), 3.0):
		return null
	var d = traffic.add_police(e, lane, s, shape, true) if reserved_scene else traffic.add_police(e, lane, s, shape)
	if d == null:
		return null
	var u = _bind(d, "crash", reserved_scene)
	if u == null:
		traffic.remove(d)
		return null
	traffic.park(d, e, s, at, yaw, -1 if reserved_scene else lane)
	traffic.set_lights(d, true)
	return d


## Road life (road_life.gd, F 2026-11-23): an ambulance on a call, the pool's shape 2, on lane
## (e, lane) at s, standing, its lights on (the traffic gives way). A unit of role "ambulance": it
## sees nothing, starts nothing, is never a chaser, and a bump into it is no offence (road_life.gd
## has its own rules); road_life.gd drives it (traffic.gd race_to) and takes it away with
## scene_leave. Null if the pool or the units are out.
func ambulance_car(e: int, lane: int, s: float):
	if _free.is_empty():
		return null
	var d = traffic.add_police(e, lane, s, 2)
	if d == null:
		return null
	if _bind(d, "ambulance") == null:
		traffic.remove(d)
		return null
	traffic.set_lights(d, true)
	return d


## The units a pursuit of someone else leaves free: a chase of the player that starts beside it still
## gets its chaser and the roadblock's two cars.
const PURSUIT_SPARE := 3


## Road life (street_pursuit.gd): a patrol after someone else, on lane (e, lane) at s, standing, its
## lights on. A unit of role "pursuit": it sees nothing, starts and joins nothing, has no mark on the
## minimap, and a bump into it is no offence. road_life.gd's pursuit drives it and gives it back with
## `pursuit_leave`. Null unless PURSUIT_SPARE units stay free.
func pursuit_car(e: int, lane: int, s: float):
	if _free.size() <= PURSUIT_SPARE:
		return null
	var d = traffic.add_police(e, lane, s)
	if d == null:
		return null
	if _bind(d, "pursuit") == null:
		traffic.remove(d)
		return null
	traffic.set_lights(d, true)
	return d


## The pursuit's patrol goes: out of sight at once, in view it is an ordinary patrol again.
func pursuit_leave(d) -> void:
	var u = _unit_of.get(d)
	if u != null and u.role() == "pursuit":
		dismiss(u)


## A scene car turns chaser (street_meet.gd's raid, critique-night-quest 3.3: two of the cordon's four cars
## go after the player): its parked pose is released onto the nearest lane and its unit takes the chase's
## "chaser" role. False when it is no scene car, there is no chase to join, or no lane is near.
func scene_to_chaser(d) -> bool:
	var u = _unit_of.get(d)
	if u == null or u == _scene_reserve or u.role() != "crash" or phase != Phase.CHASE or graph == null:
		return false
	var hit: Array = graph.snap(Vector2(d.pos.x, d.pos.z), 40.0, Vector2.ZERO, true, true)
	if hit.is_empty():
		return false
	var e: int = hit[0]
	var s := clampf(float(hit[2]), graph.e_s0[e] + 2.0, graph.e_s1[e] - 2.0)
	traffic.unpark(d, e, 0, s)
	d.v = 6.0
	_engage(u, "chaser")
	_log("scene car %d joins the chase" % u.number)
	return true


## The scene's car goes (out of sight: crash_scenes.gd only clears a scene the view can't see).
func scene_leave(d) -> void:
	if d != null and d.active:
		traffic.remove(d)


# --- the night meets' raids -------------------------------------------------------------------

## Night meets (street_meet.gd, F's ask 2026-11-06): a raid on a street racers' meet at `at`. Up to
## `n` patrol cars come in, lights on, from lanes RAID_FROM..RAID_TO m round it (out to RAID_FAR
## when that ring has too few lanes) (headed in where a
## lane allows), and a chase at koguty `lvl` starts on the player at once: no start grace and no
## cooldown (the raid is the quest's beat). Still never one in Spacer (`gentle`) or while the player
## flies. Returns the cars placed (0: none, no chase).
const RAID_FROM := 50.0
const RAID_TO := 110.0
const RAID_FAR := 200.0
## A raid's chase can't be lost in its first RAID_HOLD s, and its escape needs RAID_ESCAPE m from
## every chaser (PT-34: koguty 2 from a raid was lost in 8 s, the cars came in near ESCAPE_DIST).
const RAID_HOLD := 15.0
const RAID_ESCAPE := 160.0
## A raid comes to a car that stands at a meet: standing there is no stop. A pull-over counts only once
## the car has been this far from where the raid found it (build 22 play-test: the night race began
## under Bogdan's check, 1.5 s after the cordon's cars turned chasers beside a car that never moved).
const RAID_LEFT := 25.0


func raid(at: Vector3, n: int, lvl := 2, hold := RAID_HOLD, allow_pullover := true) -> int:
	if gentle or flying or graph == null or phase == Phase.PULLOVER:
		return 0
	var placed: Array = []
	var a0 := randf() * TAU
	# A ring at RAID_FROM..RAID_TO first, then a wider one out to RAID_FAR (F 2026-11-08: the second
	# meet's square by the stadium has few lanes near it and a raid there sent no car at all).
	for k in 24:
		if placed.size() >= n:
			break
		var far := k >= 12
		var q := Vector2(at.x, at.z) + Vector2.from_angle(a0 + TAU * k / 12.0 + (0.26 if far else 0.0)) * (randf_range(RAID_TO, RAID_FAR) if far else randf_range(RAID_FROM, RAID_TO))
		var hit: Array = graph.snap(q, 40.0, Vector2.ZERO, true, true)
		if hit.is_empty():
			continue
		var e: int = hit[0]
		var s := clampf(float(hit[2]), graph.e_s0[e] + 2.0, graph.e_s1[e] - 2.0)
		# Headed towards the meet: the lane whose way points at it.
		var to := Vector2(at.x, at.z) - graph.point_at(e, s)
		if graph.direction(e, s).dot(to) < 0.0 and graph.e_reverse[e] >= 0:
			var r: int = graph.e_reverse[e]
			s = clampf(graph.e_len[e] - s, graph.e_s0[r] + 2.0, graph.e_s1[r] - 2.0)
			e = r
		var p := graph.point_at(e, s)
		var near := false
		for u in placed:
			if Vector2(u.driver.pos.x, u.driver.pos.z).distance_to(p) < 25.0:
				near = true
		if near:
			continue
		var d = traffic.add_police(e, 0, s)
		if d == null:
			break
		var u = _bind(d, "patrol")
		if u == null:
			traffic.remove(d)
			break
		d.v = graph.e_speed[e] * 0.7
		traffic.set_lights(d, true)
		placed.append(u)
	if placed.is_empty():
		_log("raid at %.0f, %.0f: no lane for a car" % [at.x, at.z])
		return 0
	if phase == Phase.LIZAK:
		_lizak_done("raid")
	_track_player()
	if phase == Phase.CALM:
		_start_chase(clampi(lvl, 1, 3), placed[0], "raid")
		_raid_owns_chase = chasing()
	elif phase == Phase.SEARCH:
		_resume_chase()
		level = clampi(lvl, 1, 3)
		top_level = maxi(top_level, level)
		_level_at = clock
	if not chasing():
		for u: Unit in placed:
			traffic.remove(u.driver)
		return 0
	for u in placed:
		_engage(u, "chaser")
	if _raid_owns_chase:
		_raid_pullover = allow_pullover
		_raid_found = car.global_position
	raid_chase = true
	_raid_t = hold
	_unseen = 0.0
	_learn()
	_log("raid at %.0f, %.0f: %d cars" % [at.x, at.z, placed.size()])
	return placed.size()


# --- blocker and roadblock -------------------------------------------------------------------

## The first junction on the player's way ahead between `lo` and `hi` metres (straight on at
## each node), out of sight: [edge into it, s], or [].
func _spot_ahead(lo: float, hi: float) -> Array:
	if _edge < 0:
		return []
	var e := _edge
	var run := graph.e_s1[e] - _s
	var guard := 0
	while run < hi and guard < 40:
		guard += 1
		var node := graph.e_b[e]
		var outs: PackedInt32Array = graph.node_out[node]
		var real := 0
		for f in outs:
			if f != graph.e_reverse[e]:
				real += 1
		var s := graph.e_s1[e] - 6.0
		if run >= lo and real >= 2 and s > graph.e_s0[e] + 2.0:
			var q := graph.point_at(e, s)
			if not traffic.on_screen(Vector3(q.x, graph.height(e, s), q.y), 2.0) \
					and not graph.works_at(q, graph.e_lw[e] * graph.e_lanes[e] + 3.0):
				return [e, s]
		var here := graph.direction(e, graph.e_s1[e])
		var next := -1
		var best := 9.0
		for f in outs:
			if f == graph.e_reverse[e]:
				continue
			var turn := absf(here.angle_to(graph.direction(f, graph.e_s0[f])))
			if turn < best:
				best = turn
				next = f
		if next < 0:
			return []
		e = next
		run += graph.e_len[e]
	return []


## Koguty 2: a single blocker at a junction ahead.
func _place_blocker() -> bool:
	return _place_barrier(false)


## Koguty 3: a two-car V with a single-blocker fallback.
func _place_roadblock() -> bool:
	return _place_barrier(true)


## Half the collision box's projection across the road, for clearance at a rotated blocker.
static func _blocker_half_width(size: Vector3, turn: float) -> float:
	return (size.x * absf(cos(turn)) + size.z * absf(sin(turn))) * 0.5


## The boundaries of a directed carriageway, projected onto the approach's cross-road axis.
func _road_span(e: int, s: float, at: Vector2, across: Vector2) -> Vector2:
	var half := graph.e_lw[e] * 0.5
	var a := (graph.point_at(e, s, graph.lane_offset(e, 0) - half) - at).dot(across)
	var b := (graph.point_at(e, s, graph.lane_offset(e, graph.e_lanes[e] - 1) + half) - at).dot(across)
	return Vector2(minf(a, b), maxf(a, b))


## Largest continuous opening after projecting the parked boxes across the road.
static func _blocker_gap(road: Vector2, boxes: Array[Vector2]) -> float:
	var from := road.x
	var gap := 0.0
	for box in boxes:
		if box.y <= road.x or box.x >= road.y:
			continue
		gap = maxf(gap, box.x - from)
		from = maxf(from, minf(box.y, road.y))
	return maxf(gap, road.y - from)


## A parked box anywhere in the placement area claims the spot, including a scene or a car on
## the reverse edge. Project its whole footprint, so off-lane parked cars also count.
func _barrier_occupied(at: Vector3, dir: Vector2, across: Vector2, area: Vector2, reach: float) -> bool:
	var base := atan2(-dir.x, -dir.y)
	var origin := _xz(at)
	for d in traffic.drivers():
		if not d.active or not d.parked or absf(d.pos.y - at.y) > PULL_LEVEL_GAP:
			continue
		var delta := _xz(d.pos) - origin
		if _parked_box_meets(Vector2(delta.dot(dir), delta.dot(across)), d.yaw - base, d.size, area, reach):
			return true
	var extent := dir.abs() * reach + across.abs() * maxf(absf(area.x), absf(area.y))
	var size := Vector3(SoftThings.CAR_HALF.x * 2.0, SoftThings.CAR_HIGH, SoftThings.CAR_HALF.y * 2.0)
	if soft_things != null:
		for parked: SoftThings.Parked in soft_things.parked_near(origin - extent, origin + extent):
			var pose := parked.xf
			if parked.hidden or absf(pose.origin.y - at.y) > PULL_LEVEL_GAP:
				continue
			var delta := _xz(pose.origin) - origin
			var yaw := atan2(pose.basis.z.x, pose.basis.z.z)
			if _parked_box_meets(Vector2(delta.dot(dir), delta.dot(across)), yaw - base, size, area, reach):
				return true
	# Hard cars and bays outside the streamed area come from the map index. A loaded soft car's
	# live pose above takes precedence over its bay, including when it has been towed.
	var bounds := Rect2(origin - extent, extent * 2.0).grow(SoftThings.CAR_HALF.length())
	var near: Array = []
	for cz in range(floori(bounds.position.y / BAY_CELL), floori(bounds.end.y / BAY_CELL) + 1):
		for cx in range(floori(bounds.position.x / BAY_CELL), floori(bounds.end.x / BAY_CELL) + 1):
			near.append_array(_bay_cells.get(Vector2i(cx, cz), []))
	for i: int in near:
		var bay := Vector2(_parked_bays[i], _parked_bays[i + 1])
		if not bounds.has_point(bay):
			continue
		if soft_things != null and soft_things.parked(SoftThings.car_id(bay.x, bay.y)) != null:
			continue
		if absf(map.terrain_height(bay.x, bay.y) - at.y) > PULL_LEVEL_GAP:
			continue
		var delta := bay - origin
		if _parked_box_meets(Vector2(delta.dot(dir), delta.dot(across)), float(_parked_bays[i + 2]) - base, size, area, reach):
			return true
	return false


static func _parked_box_meets(pos: Vector2, turn: float, size: Vector3, area: Vector2, reach: float) -> bool:
	if absf(pos.x) > reach + _blocker_half_width(size, turn + PI * 0.5):
		return false
	var half := _blocker_half_width(size, turn)
	return pos.y + half >= area.x and pos.y - half <= area.y


## Check both directions before parking. Both cars and police units are reserved before a V is
## committed, so a failed reservation cannot leave one arm on the road.
func _place_barrier(want_v: bool) -> bool:
	var kind := "roadblock" if want_v else "blocker"
	var spot := _spot_ahead(150.0, 320.0) if want_v else _spot_ahead(250.0, 400.0)
	if spot.is_empty():
		return _no_barrier("no %s spot ahead" % kind)
	var e: int = spot[0]
	var s: float = spot[1]
	var n := graph.e_lanes[e]
	var dir := graph.direction(e, s)
	var across := Vector2(-dir.y, dir.x)
	var origin := graph.point_at(e, s)
	var at := Vector3(origin.x, graph.height(e, s), origin.y)
	var road := _road_span(e, s, origin, across)
	var reverse := graph.e_reverse[e]
	var opposite := _road_span(reverse, graph.project(reverse, origin), origin, across) if reverse >= 0 else Vector2.ZERO
	var min_open := 2.5 if n == 1 else 2.8
	var opposite_open := (2.5 if graph.e_lanes[reverse] == 1 else 2.8) if reverse >= 0 else 0.0
	if road.y - road.x < min_open or opposite.y - opposite.x < opposite_open:
		return _no_barrier("no %s at %s: carriageway too narrow for a safe opening" % [kind, origin.round()])
	var first = traffic.add_police(e, 0, s)
	if first == null:
		return false
	var turn := deg_to_rad(40.0)
	var half := _blocker_half_width(first.size, turn)
	var left := road.x + 0.4
	var right := road.y - 0.4
	var boxes: Array[Vector2] = [Vector2(left - half, left + half), Vector2(right - half, right + half)]
	var use_v := want_v and right - left - 2.0 * half >= 4.0 and _blocker_gap(opposite, boxes) >= opposite_open
	var lane := 0
	if not use_v:
		turn = deg_to_rad(55.0)
		half = _blocker_half_width(first.size, turn)
		var preferred := road.x - half + 0.6 if n == 1 else road.x + (road.y - road.x) / (2.0 * n)
		# Keep a centimetre of margin when shifting a box to the clearance limit.
		left = minf(preferred, road.y - min_open - half - 0.01)
		boxes.assign([Vector2(left - half, left + half)])
		if _blocker_gap(opposite, boxes) < opposite_open:
			left = maxf(road.x + road.y - preferred, road.x + min_open + half + 0.01)
			turn = -turn
			lane = n - 1
			boxes.assign([Vector2(left - half, left + half)])
		if _blocker_gap(road, boxes) < min_open or _blocker_gap(opposite, boxes) < opposite_open:
			traffic.remove(first)
			return _no_barrier("no %s at %s: no safe opening for traffic in both directions" % [kind, origin.round()])
	var area := Vector2(minf(road.x, boxes.front().x), maxf(road.y, boxes.back().y))
	if reverse >= 0:
		area = Vector2(minf(area.x, opposite.x), maxf(area.y, opposite.y))
	var reach: float = Vector2(first.size.x, first.size.z).length() * 0.5
	if _barrier_occupied(at, dir, across, area, reach):
		traffic.remove(first)
		return _no_barrier("no %s at %s: a parked vehicle occupies the spot" % [kind, origin.round()])
	if _free.size() < (2 if use_v else 1):
		traffic.remove(first)
		return false
	var base := atan2(-dir.x, -dir.y)
	var lateral := Vector3(across.x, 0.0, across.y)
	if use_v:
		var second = traffic.add_police(e, n - 1, s)
		if second == null:
			traffic.remove(first)
			return false
		_engaged.append(_bind(first, "roadblock"))
		_engaged.append(_bind(second, "roadblock"))
		traffic.park(first, e, s, at + lateral * left, base + turn, 0 if n > 2 else -1)
		traffic.park(second, e, s, at + lateral * right, base - turn, n - 1 if n > 2 else -1)
		_log("roadblock at %s" % [origin.round()])
	else:
		var u: Unit = _bind(first, "blocker")
		_engaged.append(u)
		var pos := at + lateral * left
		traffic.park(first, e, s, pos, base + turn, lane if n > 1 else -1)
		_log("blocker (unit %d) at %d,%d" % [u.number, roundi(pos.x), roundi(pos.z)])
	return true


# --- speed traps and the lizak ---------------------------------------------------------------

## Today's traps: the spots of data/police_traps.json whose road is in this map (found by name
## on the lane graph at the officer's spot), three of them by the date (like the roadworks);
## --trap=N makes N one of them.
func _load_traps(_data: Dictionary) -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(TRAPS_PATH))
	if not parsed is Dictionary:
		push_error("police: can't read %s" % TRAPS_PATH)
		return
	var present: Array = []
	var skipped: PackedStringArray = []
	for row: Dictionary in parsed["traps"]:
		var id := int(row["id"])
		if not row.has("officer"):
			skipped.append("%d" % id)
			continue
		var t := _trap_from(row)
		if t.is_empty():
			skipped.append("%d (%s not found)" % [id, row["road"]])
			continue
		present.append(t)
	var rng := RandomNumberGenerator.new()
	rng.seed = _today
	var order := present.duplicate()
	for k in range(order.size() - 1, 0, -1):
		var j := rng.randi() % (k + 1)
		var tmp = order[k]
		order[k] = order[j]
		order[j] = tmp
	traps = order.slice(0, TRAPS_A_DAY)
	var forced := int(opts.get("trap", 0))
	if forced > 0:
		var keep := traps.filter(func(t: Dictionary) -> bool: return t["id"] == forced)
		if keep.is_empty():
			for t in present:
				if t["id"] == forced:
					traps.pop_back()
					traps.push_front(t)
	traps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])
	var ids := PackedStringArray()
	for t in traps:
		ids.append(str(t["id"]))
	_log("traps for %d: %s (%d in this map; not here: %s)" % [_today, ", ".join(ids), present.size(), ", ".join(skipped)])


func _trap_from(row: Dictionary) -> Dictionary:
	var officer := Vector2(row["officer"][0], row["officer"][1])
	var dir := Vector2(row["direction"][0], row["direction"][1]).normalized()
	var hit: Array = graph.snap(officer, 14.0, dir)
	if hit.is_empty() or graph.e_name[hit[0]] != String(row["road"]) or graph.e_tn[hit[0]] >= 0:
		return {}
	var e: int = hit[0]
	var at := Vector2(row["car"][0], row["car"][1])
	return {"id": int(row["id"]), "road": String(row["road"]), "car": at, "officer": officer, "dir": dir,
			"heading": float(row["car_heading"]), "edge": e, "s": graph.project(e, at),
			"limit": graph.e_speed[e], "radio": row["radio"], "rearm": 0.0, "unit": null, "slot": -1,
			"known": false, "waving": false}


## Where --trap=N starts the car: [position (y 0), compass heading], or [] (main.gd, before the
## city is built).
static func trap_start(n: int) -> Array:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(TRAPS_PATH))
	if not parsed is Dictionary:
		return []
	for row: Dictionary in parsed["traps"]:
		if int(row["id"]) == n and row.has("start"):
			return [Vector3(row["start"][0], 0.0, row["start"][1]), float(row["start_heading"])]
	return []


## Metres before the officer in the radar zone, or -1 if the driver is outside it.
func _radar_distance(t: Dictionary, p: Vector3) -> float:
	var officer: Vector2 = t["officer"]
	var dir: Vector2 = t["dir"]
	var rel := _xz(p) - officer
	var ahead := -rel.dot(dir)
	if ahead < 0.0 or ahead > RADAR or absf(rel.cross(dir)) > 14.0 or _xz(car.vel).dot(dir) <= 0.0:
		return -1.0
	if absf(map.ground_height(officer.x, officer.y) - p.y) >= PULL_LEVEL_GAP:
		return -1.0
	return ahead


## Each frame: the traps' cars and officers come and go with the player (out of sight), and a
## speeder in a radar's 40 m gets the lizak (or, before the police may chase, a warning).
func _traps_frame() -> void:
	var p := car.global_position
	var p2 := _xz(p)
	var speed: float = car.vel.length()
	for t in traps:
		var d2: float = p2.distance_to(t["car"])
		var u = t["unit"]
		if u == null:
			if d2 < TRAP_BAND and (_frame < 5 or not traffic.on_screen(_v3(t["car"]), 2.0)):
				_spawn_trap_car(t)
		elif u.role() == "trap" and d2 > TRAP_BAND + 100.0 and not traffic.on_screen(u.driver.pos, 2.0):
			traffic.remove(u.driver)
			continue
		if t["unit"] != null and not t["known"] and d2 < TRAP_KNOWN:
			t["known"] = true
		if flying or clock < t["rearm"] or t["unit"] == null or t["unit"].role() != "trap":
			continue
		if speed <= t["limit"] + TRAP_OVER:
			continue
		var ahead := _radar_distance(t, p)
		if ahead < 0.0:
			continue
		t["rearm"] = clock + TRAP_REARM
		trap_flashes += 1
		if phase != Phase.CALM:
			continue
		if _rescue_on() or waved_through():
			_log("trap %d: %d km/h, on a rescue or with a wedding (nothing)" % [t["id"], roundi(speed * 3.6)])
			continue
		if not _may_chase():
			_log("trap %d: %d km/h in %d, %.1f m before the officer (%s)" % [t["id"], roundi(speed * 3.6),
					roundi(t["limit"] * 3.6), ahead, "cooldown" if cooldown > 0.0 else "grace"])
			if clock >= WARN_FROM or grace_over or now:
				_offence("speed", t["unit"])
			continue
		_lizak(t, speed, ahead)


func _spawn_trap_car(t: Dictionary) -> void:
	var at: Vector2 = t["car"]
	if graph.works_at(at, 3.0):
		return
	var e: int = t["edge"]
	var d = traffic.add_police(e, graph.e_lanes[e] - 1, clampf(t["s"], graph.e_s0[e] + 1.0, graph.e_s1[e] - 1.0))
	if d == null:
		return
	var u = _bind(d, "trap")
	if u == null:
		traffic.remove(d)
		return
	traffic.park(d, e, t["s"], Vector3(at.x, map.ground_height(at.x, at.y), at.y), -deg_to_rad(t["heading"]))
	t["unit"] = u
	_officer(t, true)
	if Exposure.active != null:
		_trap_exposure_serial += 1
		t["exposure_id"] = "trap-%d-%d" % [int(t.get("id", 0)), _trap_exposure_serial]
		_trap_exposure(t, Exposure.Stage.ACTION, "trap")


## The lizak is the same radar encounter, with a new cue recorded under the trap's ID.
func _trap_exposure(t: Dictionary, stage: Exposure.Stage, cue := "") -> void:
	if Exposure.active == null or not t.has("exposure_id"):
		return
	var anchor := Callable()
	if stage == Exposure.Stage.ACTION:
		var officer := _v3(t["officer"])
		var u = t["unit"]
		var d = u.driver
		var generation: int = d.generation
		anchor = func() -> Variant:
			if t["unit"] != u or u.driver != d or _unit_of.get(d) != u \
					or not d.active or not d.parked or d.generation != generation:
				return null
			return [officer, d.pos]
	Exposure.report(&"police", &"police", t["exposure_id"], stage, anchor, false, cue)


## The trap's officer, a pedestrian instance standing at the kerb facing the traffic.
func _officer(t: Dictionary, on: bool) -> void:
	if walkers == null:
		return
	var slot: int = t["slot"] if int(t.get("slot", -1)) >= 0 else traps.find(t)
	if slot < 0 or slot >= walkers.FIXED:
		return
	if not on:
		walkers.clear_fixed(slot)
		return
	var at: Vector2 = t["officer"]
	var face: Vector2 = -t["dir"]
	if t["waving"]:
		face = (_xz(car.global_position) - at).normalized()
	walkers.set_fixed(slot, Vector3(at.x, map.ground_height(at.x, at.y), at.y), atan2(-face.x, -face.y), OFFICER_SHIRT, OFFICER_TROUSERS)


func _lizak(t: Dictionary, speed: float, before: float) -> void:
	phase = Phase.LIZAK
	_lizak_trap = t
	_lizak_t = 0.0
	_lizak_still = 0.0
	_lizak_car_at = car.global_position
	t["waving"] = true
	t["known"] = true
	grace_over = true
	_officer(t, true)
	sfx_cue("whistle")
	_trap_exposure(t, Exposure.Stage.ACTION, "lizak")
	_log("lizak (trap %d, %d km/h in %d, %.1f m before the officer, unit %d)" % [t["id"], roundi(speed * 3.6),
			roundi(t["limit"] * 3.6), before, t["unit"].number])


func _lizak_frame(dt: float) -> void:
	if drag_active:
		_lizak_done("drag staged")
		return
	var t := _lizak_trap
	_lizak_t += dt
	if t.is_empty() or t["unit"] == null:
		_lizak_done("the car went")
		return
	_officer(t, true)
	var p := car.global_position
	_lizak_car_at = p
	var at: Vector2 = t["officer"]
	var rel := _xz(p) - at
	var along: float = rel.dot(t["dir"])
	var speed: float = car.vel.length()
	var officer := Vector3(at.x, map.ground_height(at.x, at.y), at.y)
	if not flying and rel.length() < LIZAK_STOP and speed < LIZAK_SLOW and absf(officer.y - p.y) < PULL_LEVEL_GAP and _sight(officer, p):
		var u = t["unit"]
		_trap_exposure(t, Exposure.Stage.RESPONDED, "stopped")
		_log("stopped %.1f m from the officer" % rel.length())
		_lizak_done("")
		# Loop 3g-2: the scripted first contact's stop is the routine check.
		_pull_over("routine" if t.get("first", false) else "trap", u)
		return
	if along > LIZAK_PAST:
		_trap_exposure(t, Exposure.Stage.RESPONDED, "drove_on")
		var u = t["unit"]
		_lizak_done("")
		if t.get("first", false):
			_first_done("drove on")
			_start_chase(1, u, "first contact ignored, %.1f m past the officer" % along)
		else:
			_start_chase(1, u, "lizak ignored, %.1f m past the officer" % along)
		return
	_lizak_still = _lizak_still + dt if speed < 1.0 else 0.0
	if _lizak_still >= LIZAK_GIVE_UP or _lizak_t > LIZAK_LONGEST or flying:
		_lizak_done("stopped elsewhere" if _lizak_still >= LIZAK_GIVE_UP else "gone")


func _lizak_done(why: String) -> void:
	if not _lizak_trap.is_empty():
		_lizak_trap["waving"] = false
		_officer(_lizak_trap, _lizak_trap["unit"] != null)
	_lizak_trap = {}
	if phase == Phase.LIZAK:
		phase = Phase.CALM
	if why != "":
		_log("lizak dropped (%s)" % why)


## A roadside wave belongs to the road before a jump. Fotka also resets interpolation on close.
func teleported() -> void:
	if phase == Phase.LIZAK and car.global_position.distance_squared_to(_lizak_car_at) > LIZAK_RELOCATION * LIZAK_RELOCATION:
		_lizak_done("car relocated")
	# The old street's limit goes at once; the next perception tick finds the new one.
	_edge = -1
	_sign_until = 0.0


## The radio host reads the day's traps once per station change after 120 s, at most once an
## hour; the minimap shows them from then on.
func _on_station(_index: int, _station: Dictionary) -> void:
	if traps.is_empty() or radio.station < 0 or clock < 120.0 or clock - _traps_announced < 3600.0:
		return
	var l: Array = dialogue.line("radio_host", "traps", true)
	if l.is_empty():
		return
	var pl := PackedStringArray()
	var en := PackedStringArray()
	for t in traps:
		pl.append(t["radio"][0])
		en.append(t["radio"][1])
	dialogue.broadcast(radio, l, {"{pl}": [_list(pl, " i "), ""], "{en}": ["", _list(en, " and ")]},
			Messages.RADIO, _report_shown.bind(traps))


## A rejected or still hidden broadcast has taught the player nothing about today's traps.
func _report_shown(reported: Array) -> void:
	if not is_same(traps, reported):
		return
	_traps_announced = clock
	for t in reported:
		t["known"] = true


static func _list(items: PackedStringArray, last: String) -> String:
	if items.size() <= 1:
		return "".join(items)
	return ", ".join(items.slice(0, items.size() - 1)) + last + items[items.size() - 1]


# --- the pull-over ---------------------------------------------------------------------------

## The opener's tag: the first contact, else the job running, else the reason, else generic.
func _opener(reason: String) -> String:
	if jobs != null and jobs.busy():
		if jobs.job == 1:
			return "kebab"
		if jobs.job == 2:
			return "sloik"
	return reason


func _pull_over(tag: String, u) -> void:
	phase = Phase.PULLOVER
	_talk_unit = u
	_talk_tag = tag
	grace_over = true
	if _in_chase:
		_log("wallet %d zł (pull-over)" % wallet.zl)
	_log("pull-over %s%s" % [tag if tag != "" else "generic", " (unit %d)" % u.number if u != null else ""])
	if u != null and u.driver != null:
		u.tree.blackboard.set_value("pullover", true)
		u.driver.held = true
		traffic.set_lights(u.driver, true)
	if sfx != null:
		sfx.police_siren(Vector3.INF)
	Sfx.duck("police_talk")
	# The car is held: its pedals give the card their room.
	hud.set_pedals_hidden(true)
	_freeze_heat(true)
	_start_talk(tag)


## The delivery and the Palm leg both hold their kebab heat while the card is open.
func _freeze_heat(on: bool) -> void:
	if jobs == null or not "heat_frozen" in jobs:
		return
	if on:
		jobs.heat_frozen = true
		_froze_heat = true
		if jobs.busy() and jobs.job == 1:
			_log("kebab heat frozen at %d %%" % roundi(jobs.heat() * 100.0))
	elif _froze_heat:
		jobs.heat_frozen = false
		_froze_heat = false
		if jobs.busy() and jobs.job == 1:
			_log("kebab heat runs again from %d %%" % roundi(jobs.heat() * 100.0))


func _ensure_dm() -> bool:
	if _resource != null:
		return true
	var t0 := Time.get_ticks_usec()
	if Engine.has_singleton("DialogueManager"):
		_dm = Engine.get_singleton("DialogueManager")
	else:
		_dm = load(DIALOGUE_MANAGER).new()
		_dm.name = "DialogueManager"
		add_child(_dm)
	# The flow reads only `talk` (no `self`: Dialogue Manager would put the resource into every
	# line's states).
	_dm.include_dialogue_resource_as_self = false
	_resource = _dm.create_resource_from_text(FileAccess.get_file_as_string(DIALOGUE_PATH))
	_log("dialogue manager and police.dialogue ready in %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	return _resource != null


func _start_talk(tag: String) -> void:
	_talk_t = 0.0
	_routine = tag == "routine"
	_caution_n = 0
	if not _ensure_dm():
		_talk_done()
		return
	talk = Talk.new()
	talk.dialogue = dialogue
	talk.opener = tag
	talk.first_contact = _routine
	talk.has_reply = _has_reply(tag)
	talk.caution_tag = "fifth" if wallet.cautions_on(_caution_day()) + 1 == 5 else "police"
	talk.on_caution = _on_caution
	talk.on_routine = _on_routine
	# Loop 3g-2: a guard's conversation (police.dialogue guard_stop), the zone's tag.
	if _guard != null:
		talk.zone = _guard.tag
		talk.opener = ""
		talk.first_contact = false
		_show_next("guard_stop")
		return
	_show_next("pull_over")


func _has_reply(tag: String) -> bool:
	if tag == "":
		return false
	for l in dialogue.lines.get("police_reply", []):
		if dialogue.notes(l).get("only", "") == tag:
			return true
	return false


## Fetches the next line (Dialogue Manager runs the mutations on the way) and shows it.
func _show_next(id: String) -> void:
	if id == "" or id == "end" or id == "end!":
		_talk_done()
		return
	_line = null
	var line = await _dm.get_next_dialogue_line(_resource, id, [{"talk": talk}])
	if phase != Phase.PULLOVER or talk == null:
		return
	if line == null:
		_talk_done()
		return
	_line = line
	_beat_t = 0.0
	var speaker := talk.speaker_override if talk.speaker_override != "" else String(line.character)
	talk.speaker_override = ""
	var replies: Array = []
	for r in line.responses:
		if r.is_allowed:
			replies.append([r.text, talk.english_of(r.text), r.next_id])
	_balloon.show_line(speaker, line.text, talk.english_of(line.text), replies)
	hud.show_panel(_balloon, true)
	_log("talk %s: %s%s" % [speaker, line.text, " | " + " | ".join(replies.map(func(r: Array) -> String: return r[0])) if not replies.is_empty() else ""])


func _talk_frame(dt: float) -> void:
	_talk_t += dt
	if _talk_t > TALK_LONGEST:
		_talk_done()
		return
	if _line == null:
		return
	_beat_t += dt
	if _line.responses.is_empty():
		if _beat_t >= BEAT:
			_show_next(_line.next_id)
	elif _beat_t >= REPLY_AUTO:
		_on_reply(0)


## The balloon tap, M and pad A advance the stop or choose its first reply.
func primary() -> bool:
	# Loop 3g-2: the clamp's card: a tap is the "Przepraszam".
	if guards.clamp == "on":
		guards.sorry()
		return true
	if phase != Phase.PULLOVER:
		return false
	if _line != null:
		_on_reply(0)
	return true


func _unhandled_input(event: InputEvent) -> void:
	if Gamepad.command(event) == "primary" and primary():
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_M and primary():
		get_viewport().set_input_as_handled()


## Astra bug hunt 2026-12-07 B-13: the pad's secondary button picks the second visible reply.
func secondary() -> bool:
	if phase != Phase.PULLOVER or _line == null or guards.clamp == "on":
		return false
	var allowed: Array = _line.responses.filter(func(r) -> bool: return r.is_allowed)
	if allowed.size() < 2:
		return false
	_on_reply(1)
	return true


func _on_reply(i: int) -> void:
	if guards.clamp == "on":
		guards.sorry()
		return
	if phase != Phase.PULLOVER or _line == null:
		return
	var allowed: Array = _line.responses.filter(func(r) -> bool: return r.is_allowed)
	if allowed.is_empty():
		_show_next(_line.next_id)
		return
	var r = allowed[clampi(i, 0, allowed.size() - 1)]
	_log("reply: %s" % r.text)
	_show_next(r.next_id)


## Astra bug hunt 2026-12-07 B-23: cautions follow the real date after an overnight suspend.
func _caution_day() -> int:
	return day if day != 0 else Districts.today()


## police.dialogue's `done_caution`: one more in the joke notebook.
func _on_caution() -> void:
	_caution_n = wallet.add_caution(_caution_day())
	_log("caution n=%d today" % _caution_n)
	sfx_cue("stamp")


## police.dialogue's `done_routine`: the first contact's rules toast.
func _on_routine() -> void:
	_log("first contact")
	_first_done("routine check")


func _talk_done() -> void:
	_line = null
	talk = null
	_untangle()
	hud.show_panel(_balloon, false)
	hud.set_pedals_hidden(false)
	Sfx.release("police_talk")
	if _caution_n > 0:
		hud.toast("POUCZENIE · W ZESZYCIE: %d DZIŚ" % _caution_n, "CAUTION · IN THE NOTEBOOK: %d TODAY" % _caution_n)
	elif _routine:
		hud.toast("POLICJA! Uciekaj albo stań: nic nie tracisz",
				"POLICE! Escape or stop: you lose nothing")
	_freeze_heat(false)
	# Loop 3g-2: a guard's talk: back to the post, no star, no cooldown.
	if _guard != null:
		var g = _guard
		_guard = null
		guards.talk_done(g)
		_end("guard")
		return
	# The first contact's car pulls out and goes.
	if _routine and _talk_unit != null:
		var fu = _talk_unit
		_end("pullover")
		dismiss(fu)
		return
	# --- loop 2d-1: a Łuber passenger on board takes one star for the pull-over (police.md
	# 8.3, parodies.md 3.3; rides.gd acts only while a ride runs). An escape costs nothing. ---
	var rides = jobs.get("rides") if jobs != null else null
	if rides != null:
		rides.on_pulled_over()
	# --- end loop 2d-1 ---
	_end("pullover")


# --- lines and sound -------------------------------------------------------------------------

## A megaphone line over unit `u`'s car (at most one every 8 s in the city, 20 s per unit; the
## lost lines always), or nothing if there is no unit.
func _say(u, group: String, tag: String, prefer: bool, always := false, speaker := "Policja") -> void:
	if u == null or u.driver == null or dialogue == null:
		return
	if not always and (_megaphone > 0.0 or u.line_wait > 0.0):
		return
	_megaphone = MEGAPHONE_GAP
	u.line_wait = UNIT_GAP
	var d = u.driver
	var anchor := func() -> Vector3:
		if u.driver != d or not d.active:
			return Vector3.INF
		return d.pos + Vector3(0, d.size.y + 0.4, 0)
	# Loop 3g-2: the megaphone's chirp before its line (police.md 10).
	if speaker == "Policja":
		sfx_cue("megaphone")
	var l: Array = dialogue.say(anchor, speaker, group, tag, 3.5, Color("#8fb0ff"), 2.6, prefer, Chatter.POLICE)
	if not l.is_empty():
		_log("line %s/%s: %s" % [group, tag, l[0]])


## The end of a chase: a bubble from the last chaser if it is on screen, else the radio ticker.
func _say_or_radio(u, group: String, tag: String) -> void:
	if u != null and u.driver != null and traffic.on_screen(u.driver.pos, 2.0):
		_say(u, group, tag, true, true)
		return
	var l: Array = dialogue.line(group, tag, true)
	if not l.is_empty() and radio != null:
		radio.announce("Policja: " + String(l[0]), String(l[1]))
		_log("radio %s/%s: %s" % [group, tag, l[0]])


func sfx_cue(kind: String) -> void:
	if sfx != null:
		sfx.police_cue(kind)


## A short pill (the wrong way).
func _note(pl: String, en: String) -> void:
	_pill_note = pl
	_pill_note_en = en
	_pill_note_t = 2.0


# --- the HUD, the halos ----------------------------------------------------------------------

func _hud_frame() -> void:
	var pts := PackedVector2Array()
	var marks := PackedVector2Array()
	var siren := Vector3.INF
	var siren_d := INF
	for u in _engaged:
		if u.driver == null:
			continue
		if not u.role() in ["roadblock", "blocker"]:  # a bar on the minimap (_map_marks)
			marks.append(_xz(u.driver.pos))
		if project.is_valid():
			pts.append(project.call(u.driver.pos + Vector3(0, 1.5, 0)))
		if phase == Phase.CHASE and u.role() == "chaser" and u.dist < siren_d:
			siren_d = u.dist
			siren = u.driver.pos
	# Loop 3g-2: the escort on the minimap, its siren while it leads.
	if _escort != null and _escort.driver != null:
		marks.append(_xz(_escort.driver.pos))
		if phase == Phase.CALM:
			siren = _escort.driver.pos
	var known := PackedVector2Array()
	for t in traps:
		if t["known"]:
			known.append(t["car"])
	if not chasing():
		_hide_shown = PackedVector2Array()
	elif _frame % 12 == 0 or _hide_shown.is_empty():
		_hide_shown = _hides_near(_xz(car.global_position))
	# Every third frame: a patrol moves under half a point on the minimap between two of them.
	if _frame % 3 == 0 or _on_map.is_empty():
		_on_map = _map_marks()
		_road_sign(_on_map[0], _on_map[1])
	hud.set_police_marks(marks, known, _hide_shown, _on_map[0], _on_map[1], _on_map[2])
	hud.set_search_area(search_circle())
	var lizak := Vector2.INF
	match phase:
		Phase.CHASE:
			hud.set_koguty(level, 1)
			if catch_share >= 0.0:
				if _catch_words.is_empty() and dialogue != null:
					_catch_words = dialogue.line("police_pill", "caught")
				if not _catch_words.is_empty():
					hud.police_pill(_catch_words[0], _catch_words[1], catch_share, 3)
			else:
				hud.police_pill("UCIEKAJ", "GET AWAY", gap_share, 1)
		Phase.SEARCH:
			hud.set_koguty(level, 2)
			hud.police_pill("SZUKAJĄ CIĘ", "SEARCHING", gap_share, 2)
		Phase.LIZAK:
			hud.police_pill("ZATRZYMAJ SIĘ PRZY POLICJANCIE", "PULL OVER BY THE OFFICER")
			if project.is_valid() and not _lizak_trap.is_empty():
				var o: Vector2 = _lizak_trap["officer"]
				lizak = project.call(Vector3(o.x, map.ground_height(o.x, o.y) + 1.9, o.y))
		_:
			# Loop 3g-2: the escort's pill, then the guards' (the clamp's countdown, the zone).
			var gp: Array = guards.pill()
			if _pill_note_t > 0.0:
				hud.police_pill(_pill_note, _pill_note_en)
			elif _escort != null and _escort.driver != null:
				hud.police_pill("ESKORTA · +%d S" % int(ESCORT_BONUS), "ESCORT · +%d S" % int(ESCORT_BONUS))
			elif not gp.is_empty():
				hud.police_pill(gp[0], gp[1])
			else:
				hud.police_pill("", "")
	var breath := 1.0 if phase == Phase.CHASE else (0.5 if phase == Phase.SEARCH else 0.0)
	hud.police_fx(breath, pts if chasing() else PackedVector2Array(), lizak)
	if sfx != null and (phase == Phase.CHASE or (phase == Phase.CALM and _escort != null)):
		sfx.police_siren(siren)
	elif sfx != null and phase == Phase.SEARCH:
		sfx.police_siren(Vector3.INF)


## Police on the minimap (F 2026-12-22, "smarter police"): [patrols (x, z, yaw), armed known radars
## (officer x, z, the traffic's direction x, z), roadblocks (x, z, the road's yaw, 1 the V, 0 one car)]. A patrol is a unit
## that can see an offence (role "patrol": not a club's, a scene's, an escort's or the guards' car); none
## while the player flies, and no radar on a rescue, when the police see nothing. The V's two cars (one
## edge) are one mark at their middle.
func _map_marks() -> Array:
	var patrols := PackedVector3Array()
	var blocks := PackedVector4Array()
	var arms := {}
	for u in _units:
		var d = u.driver
		if d == null:
			continue
		var role: String = u.role()
		match role:
			"patrol":
				if not flying:
					patrols.append(Vector3(d.pos.x, d.pos.z, d.yaw))
			"roadblock", "blocker":
				var dir := graph.direction(d.edge, d.s)
				var yaw := atan2(-dir.x, -dir.y)
				if role == "blocker":
					blocks.append(Vector4(d.pos.x, d.pos.z, yaw, 0.0))
				elif arms.has(d.edge):
					var i: int = arms[d.edge]
					blocks[i] = Vector4((blocks[i].x + d.pos.x) * 0.5, (blocks[i].y + d.pos.z) * 0.5, yaw, 1.0)
				else:
					arms[d.edge] = blocks.size()
					blocks.append(Vector4(d.pos.x, d.pos.z, yaw, 0.0))
	var radars := PackedVector4Array()
	if phase == Phase.CALM and not flying and not _rescue_on():
		for t in traps:
			if t["known"] and t["unit"] != null and t["unit"].role() == "trap" and clock >= t["rearm"]:
				radars.append(Vector4(t["officer"].x, t["officer"].y, t["dir"].x, t["dir"].y))
	return [patrols, radars, blocks]


## The road's limit on the minimap while it matters: a patrol is near, or a known radar measures the way
## the car goes. Red once the nearest rule would act: TRAP_OVER over it at a radar, SPEED_OVER for a patrol.
func _road_sign(patrols: PackedVector3Array, radars: PackedVector4Array) -> void:
	if phase != Phase.CALM or flying or _rescue_on():
		_sign_until = 0.0
		hud.set_road_limit(0)
		return
	var p := _xz(car.global_position)
	var fwd := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	var radar := false
	for z in radars:
		var rel := p - Vector2(z.x, z.y)
		var dir := Vector2(z.z, z.w)
		var along := rel.dot(dir)
		radar = radar or (along <= 0.0 and along > -SIGN_REACH and absf(rel.cross(dir)) < SIGN_SIDE and fwd.dot(dir) > 0.5)
	var near := radar
	for u in patrols:
		near = near or p.distance_to(Vector2(u.x, u.y)) < SIGN_REACH
	if near and _edge >= 0:
		_sign_until = clock + SIGN_HOLD
	if clock < _sign_until:
		hud.set_road_limit(roundi(_limit * 3.6 / 5.0) * 5, car.vel.length() > _limit + (TRAP_OVER if radar else SPEED_OVER))
	else:
		hud.set_road_limit(0)


## One glow MultiMesh for every police light at night: two pools on the road beside each car
## with its lights on (blue on the left, red on the right, taking turns with the lenses) and, at
## koguty 3, the police helicopter's searchlight sweeping round the player (never in frame).
func _build_halos(world: Node3D) -> void:
	_halo_mm = MultiMesh.new()
	_halo_mm.transform_format = MultiMesh.TRANSFORM_3D
	_halo_mm.use_colors = true
	_halo_mm.mesh = MapBuilder.halo_quad(1.0)
	_halo_mm.instance_count = (POOL + 1) * 2 + 1
	_halo_mm.visible_instance_count = 0
	# The lane graph's extent (traffic.gd lanes_box); a stand-in traffic (the checks) has none.
	var box: Variant = traffic.get("cars_box") if traffic != null else null
	_halo_mm.custom_aabb = box if box is AABB else AABB(Vector3(-2500, -200, -1500), Vector3(5000, 600, 3000))
	_halo_buf.resize(_halo_mm.instance_count * 16)
	_halo_buf.fill(0.0)
	var glow := ShaderMaterial.new()
	glow.shader = load("res://shaders/glow.gdshader")
	glow.set_shader_parameter("billboard", false)
	glow.set_shader_parameter("radial", true)
	glow.set_shader_parameter("lift", 0.9)
	glow.render_priority = 1
	_halo_mmi = MultiMeshInstance3D.new()
	_halo_mmi.name = "PoliceHalos"
	_halo_mmi.multimesh = _halo_mm
	_halo_mmi.material_override = glow
	_halo_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_halo_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# Shown only at night with a light bar flashing (_halos_frame): no draw call otherwise.
	_halo_mmi.visible = false
	world.add_child(_halo_mmi)


func _halos_frame() -> void:
	if tod == null or not tod.lit():
		_halo_submit(0)
		return
	var n := 0
	for u in _units:
		var d = u.driver
		if d == null or not d.active or not d.lights_drawn or d.clip < 0.5:
			continue
		n = _halo_pair(n, d.pos, d.yaw, d.shape)
	if level >= 3 and chasing():
		var p := car.global_position
		var a := clock * TAU * 0.25
		_halo_put(n, p + Vector3(sin(a) * 7.0, 0.3, sin(a * 2.0) * 4.0), SEARCHLIGHT, Color(1.0, 0.97, 0.88, 0.35))
		n += 1
	_halo_submit(n)


## Shared by live units and the DEV lineup. The guard carries amber lenses only.
func _halo_pair(n: int, pos: Vector3, yaw: float, shape: int) -> int:
	if shape == 1:
		return n
	var right := Vector3(cos(yaw), 0.0, -sin(yaw)) * 1.6
	var centre := pos + Vector3(0.0, 0.2, 0.0)
	var sample := Models.emergency_lights
	if sample.x > 0.0:
		_halo_put(n, centre - right, HALO_SIZE, Color(HALO_BLUE, HALO_BLUE.a * sample.x))
		n += 1
	if sample.y > 0.0:
		var col := HALO_BLUE
		if shape != 2:
			if Access.color_safe:
				col = HALO_SAFE
			elif Models.emergency_pattern == Models.Beacon.LEGACY:
				col = HALO_RED
		_halo_put(n, centre + right, HALO_SIZE, Color(col, col.a * sample.y))
		n += 1
	return n


func _halo_submit(n: int) -> void:
	if n != _halo_mm.visible_instance_count:
		_halo_mm.visible_instance_count = n
	_halo_mmi.visible = n > 0
	if n > 0:
		RenderingServer.multimesh_set_buffer(_halo_mm.get_rid(), _halo_buf)


## Halo instance i: a flat quad of `size` metres on the ground at `at`, coloured `col`.
func _halo_put(i: int, at: Vector3, size: float, col: Color) -> void:
	var b := i * 16
	# Lying flat: the quad's y axis turned onto the ground's -z (a -90° turn about x).
	_halo_buf[b] = size
	_halo_buf[b + 1] = 0.0
	_halo_buf[b + 2] = 0.0
	_halo_buf[b + 3] = at.x
	_halo_buf[b + 4] = 0.0
	_halo_buf[b + 5] = 0.0
	_halo_buf[b + 6] = size
	_halo_buf[b + 7] = at.y
	_halo_buf[b + 8] = 0.0
	_halo_buf[b + 9] = -size
	_halo_buf[b + 10] = 0.0
	_halo_buf[b + 11] = at.z
	_halo_buf[b + 12] = col.r
	_halo_buf[b + 13] = col.g
	_halo_buf[b + 14] = col.b
	_halo_buf[b + 15] = col.a


# --- loop 3g-2: rescues and the escort (police.md 8.1) -------------------------------------------

## missions.gd `accepted`: a rescue taken during a chase ends it (straight to the cooldown); a
## lizak waving is let go.
func _on_rescue_accepted() -> void:
	_rescues += 1
	if chasing():
		_end("rescue")
	elif phase == Phase.LIZAK:
		_lizak_done("rescue accepted")


## 5 times a second: the escort joins once the person is aboard (in the car), leads, waits, drops
## behind, and leaves at the hospital (or when the rescue ends or the player takes off).
func _escort_tick() -> void:
	if missions == null:
		return
	var aboard: bool = missions != null and missions.has_target() and missions.state == 4 and not flying
	if _escort != null:
		if _escort.driver == null or _escort.role() != "escort":
			_escort = null
			_log("escort lost (its car left)")
		elif not aboard:
			_escort_end("at the hospital" if missions != null and missions.state == 5 and missions.get("_success") else ("in the helicopter" if flying else "the rescue ended"))
		else:
			_escort_pace()
		return
	var key: int = missions.number * 1000 + _rescues
	if not aboard or _escort_for == key or _escort_tried == key:
		return
	# The session's first rescue always gets one; later ones when a patrol is near, or by chance.
	var forced: bool = opts.get("escort", false) or _rescues <= 1
	var u = null
	var best := ESCORT_JOIN
	for k in _units:
		if k.driver != null and k.role() == "patrol" and not k.driver.parked and k.dist < best:
			best = k.dist
			u = k
	var how := ""
	var route := _hospital_route()
	if route.is_empty():
		_escort_tried = key
		_log("escort: no route to the hospital")
		return
	if u != null:
		how = "patrol %d m away" % roundi(best)
	elif forced or randf() < ESCORT_CHANCE:
		var spot := _route_spot(route[1], ESCORT_AHEAD, ESCORT_FAR)
		if spot.is_empty():
			return  # tried again at the next tick (the player may be off the roads)
		var d = traffic.add_police(spot[0], 0, spot[1])
		if d == null:
			return
		u = _bind(d, "patrol")
		if u == null:
			traffic.remove(d)
			return
		var q := graph.point_at(spot[0], spot[1])
		how = "placed %d m ahead on the route at %d,%d" % [roundi(spot[2]), roundi(q.x), roundi(q.y)]
	else:
		_escort_tried = key
		_log("escort: none this time")
		return
	_escort = u
	_auto_edge_failed = false
	_escort_for = key
	_escort_state = "lead"
	_escort_said = false
	u.escort_node = route[0]
	u.escort_route = route[1]
	u.tree.blackboard.set_value("escort_wait", false)
	u.tree.blackboard.set_value("escort_v", chase_top())
	u.set_role("escort")
	missions.add_time(ESCORT_BONUS)
	sfx_cue("whoop")
	_say(u, "police_escort", "", false, true, ESCORT_SPEAKER)
	var h: Vector3 = missions.target_position()
	_log("escort joined (unit %d, %s; rescue clock +%d s; the hospital %.0f m by road, %.0f m straight)" % [u.number, how,
			int(ESCORT_BONUS), _route_left(route[1], _xz(car.global_position)), _xz(car.global_position).distance_to(_xz(h))])


## The escort's pace: 15-25 m ahead of the player along the route, stopped while the player is over
## 60 m behind; once overtaken it follows behind (it never pushes in front of the player again
## until the player waits for it).
func _escort_pace() -> void:
	var u = _escort
	var d = u.driver
	if traffic.remaining(d) == INF:
		return  # its tree hasn't set it on the route yet (the next tick)
	var lead: float = _route_left(u.escort_route, _xz(car.global_position)) - traffic.remaining(d)
	var v: float = car.vel.length()
	var bb: Blackboard = u.tree.blackboard
	# A change holds for a second first (the player's place on the route jumps at junctions).
	var flip := (_escort_state == "lead" and lead < -ESCORT_PASSED) or (_escort_state == "behind" and lead > ESCORT_LEAD.x and lead < ESCORT_FAR)
	_escort_flip = _escort_flip + TICK if flip else 0.0
	if flip and _escort_flip >= 1.0:
		_escort_flip = 0.0
		if _escort_state == "lead":
			_escort_state = "behind"
			_log("escort behind (overtaken, %.0f m)" % -lead)
		else:
			_escort_state = "lead"
			_log("escort leads again (%.0f m ahead)" % lead)
	# Waiting for the player, or there: it stops at the hospital's door (it never "arrives" on its
	# own: it drives like a chaser) until the hand-over.
	var there: bool = traffic.remaining(d) < ESCORT_THERE
	var wait: bool = (_escort_state == "lead" and u.dist > ESCORT_WAIT) or there
	if wait != bool(bb.get_value("escort_wait", false)):
		_log("escort %s (%.0f m from the player)" % ["waits" if wait else "goes on", u.dist])
	bb.set_value("escort_wait", wait)
	# It sets the pace (ESCORT_PACE, or a little over the player's): slower while the player is more
	# than 25 m back, faster while closer than 15 m.
	# Build 19 gate (2026-12-06, police part two E1): with town cars between them the player can't
	# close up, and slowing down only slowed the cars too, down to 11 km/h all the way: so with one
	# between, it holds its own pace.
	var pace := chase_top()
	var between := _cars_between(d, _xz(car.global_position)) if _escort_state == "lead" and lead > ESCORT_LEAD.y else 0
	if _escort_state == "lead":
		if lead < ESCORT_LEAD.x:
			pace = maxf(v + 5.0, ESCORT_PACE + 2.0)
		elif lead > ESCORT_LEAD.y and between == 0:
			pace = maxf(v - 3.0, 3.0)
		else:
			pace = maxf(v + 2.0, ESCORT_PACE)
		pace = clampf(pace, 2.0, chase_top())
	bb.set_value("escort_v", pace)
	_escort_lead = lead
	if log_on and _frame % 300 < 12:
		_log("escort status: %s, %.0f m ahead on the route, %.0f m apart, player %d km/h, escort %d km/h (cap %d)%s" % [
				_escort_state, lead, u.dist, roundi(v * 3.6), roundi(d.v * 3.6), roundi(pace * 3.6),
				", %d cars between" % between if between > 0 else ""])


## The town's cars between the escort's car `d` and the player at `p` (within ESCORT_BETWEEN m of
## the line from one to the other, not at either end): any car but the player's ghost and parked ones.
func _cars_between(d, p: Vector2) -> int:
	var a := _xz(d.pos)
	var ab := a - p
	var len2 := ab.length_squared()
	if len2 < 1.0:
		return 0
	var n := 0
	for o in traffic.drivers():
		if o == d or o.ghost or o.parked:
			continue
		var q: Vector2 = _xz(o.pos) - p
		var t := q.dot(ab) / len2
		if t > 0.05 and t < 0.95 and absf(q.cross(ab)) / sqrt(len2) < ESCORT_BETWEEN:
			n += 1
	return n


func _escort_end(why: String) -> void:
	var u = _escort
	_escort = null
	_escort_state = ""
	if u.driver != null:
		u.tree.blackboard.set_value("escort_wait", false)
		traffic.set_lights(u.driver, false)
		u.set_role("patrol")
	if sfx != null and phase == Phase.CALM:
		sfx.police_siren(Vector3.INF)
	_log("escort left (%s)" % why)


## [hospital node, distances to it] for the rescue under way (cached by node, like the rivals'
## finishes), or [].
func _hospital_route() -> Array:
	var h: Vector3 = missions.target_position()
	var hit: Array = graph.snap(Vector2(h.x, h.z), 120.0, Vector2.ZERO, true)
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var hp := Vector2(h.x, h.z)
	var node: int = graph.e_b[e]
	if graph.node_pos[graph.e_a[e]].distance_to(hp) < graph.node_pos[node].distance_to(hp):
		node = graph.e_a[e]
	if not _escort_routes.has(node):
		_escort_routes[node] = graph.distances_to(node)
	return [node, _escort_routes[node]]


## Driving distance left to the route's end from `p` (the nearer of the road's two ways), or the
## straight line x 1.3 off the roads.
func _route_left(route: PackedFloat32Array, p: Vector2) -> float:
	var hit: Array = graph.snap(p, 25.0)
	if hit.is_empty():
		return INF
	var e: int = hit[0]
	var best := graph.remaining(route, e, hit[2])
	var rev := graph.e_reverse[e]
	if rev >= 0:
		best = minf(best, graph.remaining(route, rev, graph.e_len[e] - hit[2]))
	return best


## The player's place on the route's roads: [edge, lane, s] on the road nearest `p`, the way
## of it that leads on along the route; [] off the roads.
func _route_start(route: PackedFloat32Array, p: Vector2) -> Array:
	var hit: Array = graph.snap(p, 25.0, Vector2.ZERO, true)
	if hit.is_empty():
		hit = graph.snap(p, 60.0, Vector2.ZERO, true)
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var s: float = hit[2]
	var rev := graph.e_reverse[e]
	if rev >= 0 and graph.remaining(route, rev, graph.e_len[e] - s) < graph.remaining(route, e, s):
		return [rev, 0, clampf(graph.e_len[e] - s, graph.e_s0[rev], graph.e_s1[rev])]
	return hit


## A spot on the route ahead of the player between `lo` and `hi` metres, out of sight:
## [edge, s, metres], or [].
func _route_spot(route: PackedFloat32Array, lo: float, hi: float) -> Array:
	var hit := _route_start(route, _xz(car.global_position))
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var s: float = hit[2]
	var run := 0.0
	var guard := 0
	while run < hi and guard < 60:
		guard += 1
		var step := 10.0
		s += step
		run += step
		if s > graph.e_s1[e] - 2.0:
			var best := -1
			var best_d := INF
			for f in graph.node_out[graph.e_b[e]]:
				var c: float = graph.e_len[f] + route[graph.e_b[f]]
				if c < best_d:
					best_d = c
					best = f
			if best < 0 or route[graph.e_b[e]] <= 0.0:
				return []
			e = best
			s = graph.e_s0[e] + 2.0
		if run >= lo:
			var q := graph.point_at(e, s, graph.lane_offset(e, 0))
			if not traffic.on_screen(Vector3(q.x, graph.height(e, s), q.y), 2.0):
				return [e, s, run]
	return []


# --- loop 3g-2: the city guards' conversation --------------------------------------------------

## guards.gd: the car stopped by guard `g`: the guard conversation (police.dialogue guard_stop),
## the car held like a pull-over, no police, no cooldown after it.
func guard_talk(g) -> void:
	phase = Phase.PULLOVER
	_guard = g
	_talk_unit = null
	_talk_tag = "guard"
	_log("guard talk (post %s, tag \"%s\")" % [g.post, g.tag])
	Sfx.duck("police_talk")
	hud.set_pedals_hidden(true)
	_freeze_heat(true)
	_start_talk("guard")


# --- loop 3g-2: the scripted first contact (police.md 1, 5.2) -----------------------------------

func _first_seen() -> bool:
	return wallet != null and "keep" in wallet and bool(wallet.keep.get(FIRST_KEY, false))


## Loop 3h slice 4: the first contact is armed (waiting to be set up, or set up), or done.
func first_armed() -> bool:
	return _first_seen() or _first_wait >= 0.0 or not _first.is_empty()


## Loop 3h slice 4: the guided first 10 minutes (first10.gd) arm the first contact when the first
## race never came (its beat's fallback): as the race would, FIRST_DELAY s from now. False if it
## was armed or done already.
func arm_first_contact() -> bool:
	if first_armed():
		return false
	_first_wait = FIRST_DELAY
	_log("first contact armed (the guide: no race yet)")
	return true


## Marks the first contact done in the save (once per save).
func _first_done(why: String) -> void:
	if _first_seen():
		return
	if wallet != null and "keep" in wallet:
		wallet.keep[FIRST_KEY] = true
		if wallet.has_method("save"):
			wallet.save()
	_log("first contact done (%s)" % why)


## Every frame: armed after the first race (or --first-contact), set up a patrol car parked by the
## kerb ahead with an officer; the officer waves the lizak at the player whatever the speed.
func _first_frame(dt: float) -> void:
	if drag_active:
		return
	if _first_seen():
		if not _first.is_empty() and phase != Phase.LIZAK and phase != Phase.PULLOVER:
			_first_clear()
		return
	if _first.is_empty():
		if _first_wait < 0.0:
			if rivals != null and rivals.has_method("raced") and rivals.raced():
				_first_wait = FIRST_DELAY
				_log("first contact armed (the first race is over)")
			return
		_first_wait -= dt
		if _first_wait <= 0.0:
			if _first_tries >= FIRST_TRIES:
				_first_tries = 0
				_first_wait = FIRST_RETRY
				return
			if phase != Phase.CALM or flying or _rescue_on() or (rivals != null and rivals.busy()) or not _place_first():
				_first_wait = 2.0
		return
	var t := _first
	_first_t += dt
	if t["unit"] == null:
		_first_clear()
		_first_wait = FIRST_RETRY
		return
	var p := _xz(car.global_position)
	if phase == Phase.CALM and (p.distance_to(t["car"]) > FIRST_DROP or _first_t > FIRST_LONGEST):
		_log("first contact dropped (%s)" % ("the player went elsewhere" if p.distance_to(t["car"]) > FIRST_DROP else "too long"))
		_first_clear()
		_first_wait = FIRST_RETRY
		return
	if phase != Phase.CALM or flying or _rescue_on() or clock < t["rearm"]:
		return
	var ahead := _radar_distance(t, car.global_position)
	if ahead < 0.0:
		return
	t["rearm"] = clock + 10.0
	_lizak(t, car.vel.length(), ahead)


## The first contact's patrol car on the player's road FIRST_AHEAD m ahead (straight on at the
## junctions), parked by the kerb facing the traffic, its officer 3 m upstream. False if no spot.
func _place_first() -> bool:
	if _edge < 0:
		return false
	_first_tries += 1
	var e := _edge
	var s := _s + FIRST_AHEAD
	var guard := 0
	while s > graph.e_s1[e] - 8.0 and guard < 30:
		guard += 1
		var here := graph.direction(e, graph.e_s1[e])
		var next := -1
		var best := 0.8
		for f in graph.node_out[graph.e_b[e]]:
			if f == graph.e_reverse[e]:
				continue
			var turn := absf(here.angle_to(graph.direction(f, graph.e_s0[f])))
			if turn < best:
				best = turn
				next = f
		if next < 0:
			return false
		s = graph.e_s0[next] + (s - graph.e_s1[e])
		e = next
	if graph.e_tn[e] >= 0:
		return false
	s = maxf(s, graph.e_s0[e] + 8.0)
	var n := graph.e_lanes[e]
	var kerb := graph.lane_offset(e, n - 1) + graph.e_lw[e] * 0.5
	var car_at := graph.point_at(e, s + 3.0, kerb + 1.5)
	var officer := graph.point_at(e, s, kerb + 0.9)
	if traffic.on_screen(_v3(car_at), 2.0):
		return false
	var dir := graph.direction(e, s)
	var t := {"id": 0, "road": graph.e_name[e], "car": car_at, "officer": officer, "dir": dir,
			"heading": -rad_to_deg(atan2(dir.x, dir.y)), "edge": e, "s": s + 3.0, "limit": graph.e_speed[e],
			"radio": ["", ""], "rearm": 0.0, "unit": null, "slot": FIRST_SLOT, "known": false, "waving": false, "first": true}
	_spawn_trap_car(t)
	if t["unit"] == null:
		return false
	_first = t
	_first_tries = 0
	_first_t = 0.0
	_log("first contact set up (unit %d parked on %s at %d,%d, %.0f m ahead)" % [t["unit"].number, t["road"],
			roundi(car_at.x), roundi(car_at.y), FIRST_AHEAD])
	return true


func _first_clear() -> void:
	var t := _first
	_first = {}
	if t.is_empty():
		return
	_trap_exposure(t, Exposure.Stage.CLEARED)
	if walkers != null:
		walkers.clear_fixed(FIRST_SLOT)
	var u = t["unit"]
	if u != null and u.driver != null and u.role() == "trap":
		dismiss(u)


# --- the test drivers (flags) ----------------------------------------------------------------

## Frame-counted test starts: --police=N and --pullover=TAG at frame 60, --police-offence.
func _test_frame() -> void:
	if _frame == 60:
		var lvl := int(opts.get("level", 0))
		if lvl > 0:
			_test_chase(clampi(lvl, 1, 3))
	# Loop 3g-2: --escort (the person aboard at once), --guards (drive into the zone), --clamp,
	# --first-contact (set up the first contact now).
	if _frame == 30 and opts.get("escort", false) and missions != null and missions.has_method("board") and missions.state == 3:
		# At the pickup: the car where the person waited, the person aboard.
		var at: Vector3 = missions.target_position()
		car.global_position = at + Vector3(0, 0.3, 0)
		car.vel = Vector3.ZERO
		if car.has_method("reset_physics_interpolation"):
			car.reset_physics_interpolation()
		missions.board()
	if _frame == 2 and String(opts.get("guards", "")) != "":
		for w: Array in (GUARDS_TALK_ROUTE if opts["guards"] == "talk" else GUARDS_ROUTE):
			_waypoints.append(Vector2(w[0], w[1]))
	if _frame == 60 and String(opts.get("clamp", "")) != "":
		guards.test_clamp(String(opts["clamp"]) == "sorry")
	if _frame == 60 and opts.get("first_contact", false) and _first_wait < 0.0 and _first.is_empty():
		_first_wait = 0.0
		_log("first contact armed (--first-contact)")
	# Loop 2d-1: --pullover-frame=N moves the --pullover conversation (default frame 60).
	var po := String(opts.get("pullover", ""))
	if po != "" and _frame == int(opts.get("pullover_frame", 60)):
		_test_pullover(po)
	for o in _offences:
		if o[0] == _frame:
			_log("test offence %s" % o[1])
			if o[1] == "ram-patrol":
				var patrol := _test_patrol(12.0)
				if patrol != null:
					_offence("ram", patrol)
				else:
					_log("no patrol for the test ram")
			else:
				_offence(o[1], _nearest_unit())


## --police=N: a chase at level N, the chaser 40 m behind on the player's lane.
func _test_chase(lvl: int) -> void:
	var u := _test_patrol(40.0)
	if u == null:
		_log("no lane for the test chase")
		return
	# Coming up at the road's pace, as a patrol car that saw something would.
	u.driver.v = graph.e_speed[u.driver.edge] * 0.6
	_track_player()
	_start_chase(lvl, u, "test")


func _test_patrol(back: float) -> Unit:
	var d = _car_behind(back)
	if d == null:
		return null
	var u: Unit = _bind(d, "patrol")
	if u == null:
		traffic.remove(d)
	return u


## --pullover=TAG: the conversation at once, a patrol car stopped behind (routine, trap, kebab,
## sloik, generic).
func _test_pullover(tag: String) -> void:
	var d = _car_behind(12.0)
	var u = _bind(d, "patrol") if d != null else null
	_pull_over("" if tag == "generic" else tag, u)


## A police car `back` metres behind the player on their lane (the edge before it if need be).
func _car_behind(back: float):
	var p := _xz(car.global_position)
	var fwd := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	var hit: Array = graph.snap(p, 12.0, fwd)
	if hit.is_empty():
		hit = graph.snap(p, 30.0)
	if hit.is_empty():
		return null
	var e: int = hit[0]
	var lane: int = hit[1]
	var s: float = hit[2] - back
	while s < graph.e_s0[e] + 1.0:
		var prev := -1
		for f in graph.node_in[graph.e_a[e]]:
			if f != graph.e_reverse[e]:
				prev = f
				break
		if prev < 0:
			s = graph.e_s0[e] + 1.0
			break
		s = graph.e_s1[prev] - (graph.e_s0[e] + 1.0 - s)
		lane = mini(lane, graph.e_lanes[prev] - 1)
		e = prev
	return traffic.add_police(e, lane, s)


## main.gd's _read_input, after the controls: the pull-over holds the car; the test drivers
## (--police-auto, --trap with --pedal=gas, the soak's roaming autopilot) drive it. True if
## the police took the car's controls this frame.
func control_car(c: CharacterBody3D, _dt: float) -> bool:
	if drag_active:
		_drop_ghost(c)
		return false
	# Loop 3g-2: the clamp holds the car too.
	if phase == Phase.PULLOVER or guards.holds():
		_drop_ghost(c)
		_brake(c)
		return true
	if flying:
		_drop_ghost(c)
		return false
	if _ghost != null and _ghost.edge_failed:
		_drop_ghost(c)
		_auto_edge_failed = true
		print("police: test autopilot stopped at a blocked map edge")
	if _auto_edge_failed:
		return false
	var mode := ""
	if auto == "follow" and _escort != null and _escort.driver != null:
		return _follow_escort(c)
	if not _waypoints.is_empty():
		return _drive_waypoints(c)
	if chasing():
		mode = auto
		if mode == "" and autopilot and now:
			mode = "escape" if _auto_flip % 2 == 0 else "stop"
	elif phase == Phase.LIZAK and auto == "stop":
		mode = "officer"
	elif pedal == "gas" and (int(opts.get("trap", 0)) > 0 or not _first.is_empty()):
		mode = "pedal"
	elif autopilot and now:
		mode = "roam"
	match mode:
		"stop", "still":
			_drop_ghost(c)
			_brake(c)
			return true
		"escape":
			return _ghost_drive(c, ESCAPE_TOP)
		"hold":
			return _ghost_drive(c, HOLD_SPEED)
		"roam":
			return _ghost_drive(c, maxf(_limit * ROAM_OVER, 8.0))
		"pedal", "officer":
			_drop_ghost(c)
			return _drive_at_trap(c, mode == "officer")
	_drop_ghost(c)
	return false


## Loop 3g-2, --guards: from the Krakowskie Przedmieście end north into the zone (map metres),
## held to 30 km/h before it (the zone's cap holds it to 20 inside), stopping at the last point.
## (Today's zone there is the pedestrian way's own strip, ~8 m wide: the route keeps to it.)
## --guards=talk stops by the gate's guards instead (the guard conversation).
const GUARDS_ROUTE := [[-706.0, -1318.0], [-714.0, -1334.0], [-708.0, -1346.0], [-704.0, -1366.0], [-704.0, -1392.0]]
const GUARDS_TALK_ROUTE := [[-706.0, -1318.0], [-714.0, -1334.0], [-708.0, -1346.0], [-705.0, -1360.0]]
const GUARDS_TOP := 30.0 / 3.6


func _drive_waypoints(c: CharacterBody3D) -> bool:
	var p := _xz(c.global_position)
	while _waypoints.size() > 1 and p.distance_to(_waypoints[0]) < 6.0:
		_waypoints.pop_front()
		_log("test drive: at %d,%d, %d km/h, %d points to go" % [roundi(p.x), roundi(p.y), roundi(c.vel.length() * 3.6), _waypoints.size()])
	var to := _waypoints[0] - p
	if _waypoints.size() == 1 and to.length() < 4.0:
		if c.vel.length() < 0.3 and not _waypoints_done:
			_waypoints_done = true
			_log("test drive: stopped at %d,%d (top speed in the zone after its first %.0f s: %d km/h)" % [roundi(p.x), roundi(p.y),
					guards.ZONE_SETTLE, roundi(guards._zone_top * 3.6)])
		_brake(c)
		return true
	c.parked = false
	c.target_dir = Vector3(to.x, 0.0, to.y).normalized()
	c.steer = 0.0
	var v: float = c.vel.length()
	c.throttle = 1.0 if v < GUARDS_TOP - 0.5 else 0.0
	c.braking = _waypoints.size() == 1 and to.length() < v * v / (2.0 * 6.0) + 4.0
	if c.braking:
		c.throttle = 0.0
	return true


## Loop 3g-2, --police-auto=follow: the car rides a ghost along the escort's route (queueing behind
## the cars ahead, the escort among them), then the last metres to the hospital's ring straight.
func _follow_escort(c: CharacterBody3D) -> bool:
	var u = _escort
	var h: Vector3 = missions.target_position()
	var p := _xz(c.global_position)
	var to := Vector2(h.x, h.z) - p
	if _follow_last or to.length() < 45.0 or (_ghost != null and (_ghost.arrived or traffic.remaining(_ghost) < 45.0)):
		_follow_last = true
		_drop_ghost(c)
		if _mask < 0:
			_mask = c.collision_mask
		c.collision_mask = 0
		c.vel = Vector3.ZERO
		c.throttle = 0.0
		if log_on and _frame % 60 == 0:
			_log("test drive: %.1f m from the hospital's ring, %.1f m above it, %.1f m/s" % [to.length(), c.global_position.y - h.y, c.vel.length()])
		if to.length() > 1.0:
			var step := minf(to.length(), 14.0 * get_process_delta_time())
			var dir := to.normalized()
			c.global_position += Vector3(dir.x, 0.0, dir.y) * step
			c.rotation.y = atan2(-dir.x, -dir.y)
		return true
	if _ghost == null:
		var hit := _route_start(u.escort_route, p)
		if hit.is_empty():
			return false
		_ghost = traffic.add_ghost(hit[0], hit[1], hit[2])
		_ghost.v = c.vel.length()
		if _mask < 0:
			_mask = c.collision_mask
		traffic.race_to(_ghost, u.escort_node, u.escort_route)
	# Following, not passing: it keeps 12 m or more behind the escort along the route.
	var gap: float = _escort_lead if _escort_state == "lead" else INF
	_ghost.v_cap = 16.0 if gap > 22.0 else (maxf(u.driver.v + 1.0, 1.0) if gap > 12.0 else 0.5)
	_ghost.accel_factor = 2.0
	_ghost.squeeze = 0.0
	c.collision_mask = 0
	c.global_position = _ghost.pos
	c.rotation.y = _ghost.yaw
	c.vel = Vector3(-sin(_ghost.yaw), 0.0, -cos(_ghost.yaw)) * _ghost.v
	c.throttle = 0.0
	c.braking = false
	c.target_dir = Vector3.ZERO
	return true


## On the brake; stopped, parked (car.gd: a held brake at a standstill would reverse it into the
## police car behind).
func _brake(c: CharacterBody3D) -> void:
	c.target_dir = Vector3.ZERO
	c.throttle = 0.0
	c.steer = 0.0
	c.braking = true
	if c.vel.length() < 0.5:
		c.parked = true


## Along a trap's road, flat out into its radar (--trap=N --pedal=gas); `stop` brakes to stop by
## the officer.
func _drive_at_trap(c: CharacterBody3D, stop: bool) -> bool:
	var t: Dictionary = _lizak_trap
	if t.is_empty():
		for k in traps:
			if k["id"] == int(opts.get("trap", 0)):
				t = k
	if t.is_empty() and not _first.is_empty():
		t = _first
	if t.is_empty():
		return false
	# Through the traffic, like the other test drivers (a car in the lane would stop the run).
	if _mask < 0:
		_mask = c.collision_mask
	c.collision_mask = 0
	var p := _xz(c.global_position)
	var dir: Vector2 = t["dir"]
	var right := Vector2(-dir.y, dir.x)
	var lane: Vector2 = t["officer"] - right * 3.0
	var along: float = (p - t["officer"]).dot(dir)
	var aim: Vector2 = lane + dir * (along + 25.0)
	var to := (aim - p).normalized()
	c.target_dir = Vector3(to.x, 0.0, to.y)
	c.steer = 0.0
	var v: float = c.vel.length()
	if stop and (-along < v * v / (2.0 * 22.0) + 3.0 or v < 0.6):
		_brake(c)
		return true
	c.throttle = 1.0
	c.braking = false
	return true


## The car rides on a traffic ghost (like the race and job autopilots): `top` m/s, through the
## traffic, at random at junctions.
func _ghost_drive(c: CharacterBody3D, top: float) -> bool:
	if _ghost == null or not _ghost.active or Vector2(_ghost.pos.x - c.global_position.x, _ghost.pos.z - c.global_position.z).length() > 20.0:
		_drop_ghost(c)
		var p := _xz(c.global_position)
		var fwd := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
		var hit: Array = graph.snap(p, 25.0, fwd, true)
		if hit.is_empty():
			hit = graph.snap(p, 60.0, Vector2.ZERO, true)
		if hit.is_empty():
			return false
		_ghost = traffic.add_ghost(hit[0], hit[1], hit[2])
		_ghost.v = c.vel.length()
		if _mask < 0:
			_mask = c.collision_mask
		if chasing():
			_auto_flip += 1
			if top == ESCAPE_TOP:
				# Beta values (2026-11-04): the escape is a player driving flat out, so the ghost
				# drives in racer mode like rivals.gd's `--ghost-pace=racer` (the car's own top,
				# corners by their radius, through reds). As a town car it took every corner at
				# ~20 km/h, and once the chasers raced (#426) they never lost sight of it (P3, R1).
				_ghost.race_top = float(c.max_speed) * float(c.top_mult)
				_ghost.race_accel = ESCAPE_ACCEL
				_ghost.race_lat = ESCAPE_LAT
				_escape_route()
	elif top == ESCAPE_TOP and chasing() and (_ghost.arrived or traffic.remaining(_ghost) < ESCAPE_NEXT):
		_escape_route()  # it drives on: a player who runs doesn't park at the end of 900 m
	_ghost.v_cap = top
	_ghost.accel_factor = 5.0
	_ghost.squeeze = 1.0
	c.collision_mask = 0
	c.global_position = _ghost.pos
	c.rotation.y = _ghost.yaw
	c.vel = Vector3(-sin(_ghost.yaw), 0.0, -cos(_ghost.yaw)) * _ghost.v
	c.throttle = 0.0
	c.braking = false
	c.target_dir = Vector3.ZERO
	return true


## Loop 3d-1 (the test autopilot only, --police-auto=escape): the escape rides a route to a node
## ESCAPE_REACH m out on the side away from the chaser, not random turns. On the demo map's bigger
## lane graph the random turns from the spawn went south, east, then back north-west past the
## chaser's side, where a traffic patrol saw the car within 60 m at 20 s (police.md's second-unit
## rule: L2, cap 40 s) and P3's L1 escape came at 34.2 s. Nothing the player meets changes.
const ESCAPE_REACH := 900.0
## The next route is picked ESCAPE_NEXT m before the end of this one.
const ESCAPE_NEXT := 150.0
## The escape ghost's racer numbers (rivals.gd's skilled ghost: accel 12 m/s², 8.5 m/s² in corners).
const ESCAPE_ACCEL := 12.0
const ESCAPE_LAT := 8.5
func _escape_route() -> void:
	var u = _chaser()
	var p := Vector2(_ghost.pos.x, _ghost.pos.z)
	var away := Vector2(_ghost.pos.x, _ghost.pos.z) - Vector2(u.driver.pos.x, u.driver.pos.z) if u != null else Vector2.ZERO
	away = away.normalized() if away.length() > 1.0 else Vector2(-sin(_ghost.yaw), -cos(_ghost.yaw))
	var best := -1
	var best_score := -INF
	for n in graph.node_pos.size():
		if graph.node_scc[n] == 0:
			continue
		var q := graph.node_pos[n] - p
		var d := q.length()
		if d < ESCAPE_REACH * 0.6 or d > ESCAPE_REACH * 1.4:
			continue
		var score := q.dot(away) / d - absf(d - ESCAPE_REACH) / ESCAPE_REACH
		if score > best_score:
			best_score = score
			best = n
	if best >= 0:
		traffic.race_to(_ghost, best, graph.distances_to(best))
		_log("escape route to node %d at %s (test autopilot)" % [best, graph.node_pos[best].round()])


func _drop_ghost(c: CharacterBody3D) -> void:
	if _ghost != null:
		traffic.remove(_ghost)
		_ghost = null
	if _mask >= 0:
		c.collision_mask = _mask
		_mask = -1


## The soak's checks (--police-log): the player's car on screen during a chase (DEMO bar B4: never
## within 20 % of an edge), and how far moving police cars stray outside their road's lanes.
func _b4() -> void:
	if cam == null or flying:
		return
	var vp := cam.get_viewport().get_visible_rect().size
	if vp.x < 1.0 or vp.y < 1.0:
		return
	var q := cam.unproject_position(car.global_position) / vp
	var edge := minf(minf(q.x, 1.0 - q.x), minf(q.y, 1.0 - q.y))
	_b4_worst = minf(_b4_worst, edge)
	print("police: b4 x %.2f y %.2f%s" % [q.x, q.y, "" if edge >= 0.2 else " (inside 20 %% of an edge)"])


func _lane_check() -> void:
	for u in _units:
		var d = u.driver
		if d == null or d.parked or d.in_conn:
			continue
		# How far outside the road's lanes (the span from the outermost lane to the other): a car
		# changing lanes mid-chase sits between two lanes, up to half a lane plus a lane-change
		# carry-over away from either (2.07 m seen on a 3-lane edge, 2026-12-04), and is still on the road.
		var lo := INF
		var hi := -INF
		for k in graph.e_lanes[d.edge]:
			var o := graph.lane_offset(d.edge, k)
			lo = minf(lo, o)
			hi = maxf(hi, o)
		if lo == INF:
			continue
		_lane_worst = maxf(_lane_worst, maxf(lo - d.off, d.off - hi))


static func _xz(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, map.ground_height(p.x, p.y), p.y)
