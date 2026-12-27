extends Node
## Sets up the pixel-art view, the daytime world, the city, the car and the
## helicopter, the isometric follow camera, the controls and the rescue missions.
##
## Command-line options (after `--`): --demo drives the car (or circles the
## helicopter) by itself, --shots=60,240 saves screenshots at those frames and
## quits, --out=DIR sets where they go (made if missing), --spots=NAME:X,Z[,HEADING];...
## shoots each spot in one run (files NAME_FFFF.png), --style=N picks a style, --yaw=N rotates
## the camera, --heli starts in the helicopter, --mission=N starts rescue call N
## at once, --autopilot flies or drives to the mission targets (for testing; the
## car ghosts through buildings) or drives the race route, --no-traffic leaves the
## city empty, --race=N races rival N at once, --rival=N puts rival N just ahead,
## --bench drives through the traffic and prints the average frame time,
## --time=day|dusk|night sets the time of day,
## --radio=0..4 picks the station (0 = off; loop MW-5: --station=polnoc by name), --notitle skips the title screen and
## --title shows it even with the testing flags. Side jobs and easter eggs (v0.65):
## --kebab=N starts kebab order N, --sloik[=K] the słoiki run (K jars already
## broken), --heat=X the kebab's starting heat, --host-in=S the radio host's first
## line after S seconds, --barriers=YYYYMMDD the day the roadworks are placed for,
## --reset-save wipes the wallet, --nosave neither reads nor writes it (save and resume:
## --title-choice=continue|new|ask, --resume=x,z[,heading]), --free
## starts in free roam (no rescue call card). v0.8: --tap=X,Y taps that screen pixel
## at frame 60 (a landmark's info card). v0.9: --weather=clear|rain, --time=live with
## --clock=HH:MM and --date=YYYYMMDD (Warsaw time), --perf shows the performance
## overlay, --quality=low|medium|high. Loop 1: --ghost-debug=1|2 paints or fully cuts the
## occlusion ghost (and prints its ellipse with each screenshot), --lift=M aims the camera
## M metres above the vehicle. Loop 2a: --controls=point|classic|fixed, --traffic=empty|low|
## normal|busy (or 0-3), --settings opens the settings panel, --stick=X,Y holds the stick at
## that deflection and --pedal=gas|brake a pedal (screenshots, replays in the real city),
## --clicks=X:Y:F,... clicks and --drag=X:Y:F:DX:DY:F2 drags a finger through the real input path.
## Loop 10a: --drive-into-water=X,Z starts the car there and drives it flat out into the nearest
## water as if it had jumped the edge (the splash and the tow, printed as `water:` lines).
## The driving-feel loop: --ram-test drives the car into the back of a traffic car and logs the
## hit, the shove and how soon it gets past (`ram test:` lines).
## Loop 2e: --call-in=S brings the first rescue call after S seconds of play, --settings-tab=NAME
## opens the settings panel on page NAME (settings_panel.gd PAGES).
## Camera loop: --cam-log prints the camera every 0.25 s (`cam:` lines), --cam-test=classic_turn|
## point_release|brake drives one camera moment in the real city (frame strips).
## Loop G1: --quality=auto|low|medium|high|ultra|experimental (Auto: the level for this device, tiers.gd;
## Experimental, F 2026-11-10: Ultra plus the trailer's extras, opt-in and never saved),
## --model=ID picks as if on that device (iPhone12,1), --governor=on|off, --stress=cpu:N|wait:N
## with --stress-from=S --stress-to=S (load that makes the governor step down and back up).

const MapBuilder := preload("res://scripts/map_builder.gd")  # first: it compiles with the least in memory beside it, 7 MB off the launch's peak (check_load_memory.gd)
const Lang := preload("res://scripts/lang.gd")  # one language at a time (2026-11-02)
const EdgeRoadworks := preload("res://scripts/edge_roadworks.gd")  # rebuilt on a language change
const Release := preload("res://scripts/release.gd")  # DEMO 3j: no flags in a release build
const DevFlags := preload("res://scripts/dev_flags.gd")
const Access := preload("res://scripts/access.gd")
const Car := preload("res://scripts/car.gd")
const TunnelXray := preload("res://scripts/tunnel_xray.gd")
const PedZones := preload("res://scripts/ped_zones.gd")
const ScooterZones := preload("res://scripts/scooter_zones.gd")
const LaneAssist := preload("res://scripts/lane_assist.gd")
const Heli := preload("res://scripts/heli.gd")
const Hud := preload("res://scripts/hud.gd")
const Missions := preload("res://scripts/missions.gd")
const Skids := preload("res://scripts/skids.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Traffic := preload("res://scripts/traffic.gd")
const TrafficManners := preload("res://scripts/traffic_manners.gd")
const Trams := preload("res://scripts/trams.gd")
const Trains := preload("res://scripts/trains.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Rivals := preload("res://scripts/rivals.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")  # unused here: held while the scripts load, or its 38 users parse it 38 times (places.gd TABLE)
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const GameTime := preload("res://scripts/game_time.gd")
const Radio := preload("res://scripts/radio.gd")
const OpeningAudio := preload("res://scripts/opening_audio.gd")
const GreetingClips := preload("res://scripts/greeting_clips.gd")
const Title := preload("res://scripts/title.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Messages := preload("res://scripts/messages.gd")  # priorities for the HUD's lines (the save's note)
const ErrorTrap := preload("res://scripts/error_trap.gd")  # the error trap (TD-14)
const Boot := preload("res://scripts/boot.gd")  # the boot scene (TD-15): its title and trap are taken over
const Dialogue := preload("res://scripts/dialogue.gd")
const Jobs := preload("res://scripts/jobs.gd")
## Loop 2d-1: Łuber, the app-taxi side job.
const Rides := preload("res://scripts/rides.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Eggs := preload("res://scripts/eggs.gd")
const PlacZamkowyLife := preload("res://scripts/plac_zamkowy_life.gd")
## Loop MW-1: MOJA WARSZAWA, the city notebook.
const Notebook := preload("res://scripts/notebook.gd")
## Loop MW-6: the eggs as notebook cards, KASETA and Fotka.
const EggBook := preload("res://scripts/egg_book.gd")
const Tape := preload("res://scripts/tape.gd")
const Napkin := preload("res://scripts/napkin.gd")
const Fotka := preload("res://scripts/fotka.gd")
const PromoMode := preload("res://scripts/promo_mode.gd")
## Loop 3h slice 1: the demo's districts (discovery, "?" marks, completion).
const Districts := preload("res://scripts/districts.gd")
## Loop 3h slice 2: the 20 Syrenki (collectibles).
const Syrenki := preload("res://scripts/syrenki.gd")
const Cassettes := preload("res://scripts/cassettes.gd")
## The place scripts (first scene, the Patelnia, Tamka ...): one owner, one table, one mesh per sector (places.gd).
const Places := preload("res://scripts/places.gd")
## Loop 3h slice 3: the final race's route (the start's hint for --trzy-mosty).
const TrzyMosty := preload("res://scripts/trzy_mosty.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Sfx := preload("res://scripts/sfx.gd")
## Loop MW-5: the city's sounds at the notebook's places.
const CitySounds := preload("res://scripts/city_sounds.gd")
## Loop MW-3: the night and the river's crowds.
const Crowds := preload("res://scripts/crowds.gd")
## Loop MW-4: everyday life and trends, and the "Na czasie" job.
const CityLife := preload("res://scripts/city_life.gd")
const Dziki := preload("res://scripts/dziki.gd")
## Loop MW-2: storefronts and parodies (Frogs, the venues' neon, Leżak, the metro entrances).
const Storefronts := preload("res://scripts/storefronts.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const CoffeeRun := preload("res://scripts/coffee_run.gd")
const RoundupJob := preload("res://scripts/roundup_job.gd")
const Weather := preload("res://scripts/weather.gd")
const Controls := preload("res://scripts/drive_controls.gd")
const Gamepad := preload("res://scripts/gamepad.gd")  # the gamepad loop
const FollowCamera := preload("res://scripts/follow_camera.gd")
const CameraShots := preload("res://scripts/camera_shots.gd")
const Settings := preload("res://scripts/settings.gd")
const BenchStats := preload("res://scripts/bench.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Splash := preload("res://scripts/splash.gd")
const CrashFx := preload("res://scripts/crash_fx.gd")
const CarSpot := preload("res://scripts/car_spot.gd")
const MoneyPop := preload("res://scripts/money_pop.gd")
const Haptics := preload("res://scripts/haptics.gd")
const Tiers := preload("res://scripts/tiers.gd")
const MacMode := preload("res://scripts/mac_mode.gd")  # Mac step 1: the iPhone app on a Mac
const Governor := preload("res://scripts/governor.gd")
## Loop 3g-1: the police (police.gd; its block below, "loop 3g-1: the police").
const Police := preload("res://scripts/police.gd")
const Buses := preload("res://scripts/buses.gd")
const OldTram := preload("res://scripts/old_tram.gd")
const CampusCart := preload("res://scripts/campus_cart.gd")
const CrashScenes := preload("res://scripts/crash_scenes.gd")
const PlaceScenes := preload("res://scripts/place_scenes.gd")
const RoadLife := preload("res://scripts/road_life.gd")
const Rules := preload("res://scripts/road_rules.gd")
## Sekretny rave (rave.gd, F's ask 2026-11-06): LEKTI on MORDOR FM, Mati's call, the raves' rigs.
const Rave := preload("res://scripts/rave.gd")
## Nocny spot (street_meet.gd, F's ask 2026-11-06): the WARSAW NIGHT RACING CLUB's meets, raids and drag.
const StreetMeet := preload("res://scripts/street_meet.gd")
## "Wiślana Szprotka", the boat race down the Vistula (boat_race.gd, F's ask 2026-11-06).
const BoatRace := preload("res://scripts/boat_race.gd")
## The activity kit (tech-debt TD-1): the director that knows which activity is on (activities.gd)
## and the kit's first activity, the guided tour (tour.gd). Its two tours are data files: "Dekalog
## na kółkach", Claire's drive round Kieślowski's Warsaw, and "Kino objazdowe", the director
## friend's cinema tour (F's asks 2026-11-07).
const Activities := preload("res://scripts/activities.gd")
## The kit's base and what an activity may use from the game: an activity wires itself from it
## (`install`, TD-4 b, docs/design/wiring-out-of-main.md), and main.gd only joins it (`_join`).
const Activity := preload("res://scripts/activity.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
## The QUESTS screen's words and tabs (2026-11-17).
const QuestBook := preload("res://scripts/quest_book.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Phone := preload("res://scripts/phone.gd")
const Tour := preload("res://scripts/tour.gd")

## "Bitok po 200", Stas's hidden shisha night (shisha.gd, F 2026-11-08, redone 2026-12-11), and the
## lounge upstairs at Emilii Plater 53 (lounge.gd).
const LOUNGE := "res://scripts/lounge.gd"  ## loaded as it first opens, not with the game: check_load_memory.gd
## "Padel na Desce", the arcade padel match at WTS DESKA's court (padel_match.gd, padel_sim.gd),
## played when the friend's "Czwarty" call (trend_job.gd) arrives on time.
const PadelDoor := preload("res://scripts/padel_door.gd")
## Wątki (story_quests.gd, F's ask 2026-11-07): the questlines' starts on the map, the friend in
## person at the start, the beta list; quest focus (the map goes quiet while a quest runs).
const StoryQuests := preload("res://scripts/story_quests.gd")
## Inside the club after the door (club.gd): the cutaway room.
const Club := preload("res://scripts/club.gd")
const EvTow := preload("res://scripts/ev_tow.gd")
## Bar crawl (bar_crawl.gd, F's ask 2026-11-04): a group through three bars before they close.
## THE TAPCZAN's door, room, beer pong and the tipsy drive after (tapczan.gd, F 2026-11-24).
const Tapczan := preload("res://scripts/tapczan.gd")
## Bokiem na Narodowym's stadium (drift_stadium.gd) and the venue owner (venues.gd).
const DriftStadium := preload("res://scripts/drift_stadium.gd")
const DriftEvent := preload("res://scripts/drift_event.gd")  # PR 3: the side quest on the stadium (one activity)
const Venues := preload("res://scripts/venues.gd")
## Packs (docs/design/packs.md): running clubs, cycling packs and coffee raves.
const Packs := preload("res://scripts/packs.gd")
## Kibice (docs/design/city-life-satire.md 7): friendly fans by Stadion Leguminy on match evenings.
const Fans := preload("res://scripts/fans.gd")
## 11 listopada (event_day.gd): the Independence Day crowd, barriers and lights round the rondo.
const EventDay := preload("res://scripts/event_day.gd")
const LoudCars := preload("res://scripts/loud_cars.gd")
const CrazyDrivers := preload("res://scripts/crazy_drivers.gd")
## Wellness circles (docs/design/city-life-satire.md): sound healing, techno yoga, the 40+ club, park kung-fu.
const Wellness := preload("res://scripts/wellness.gd")
## The garage loop: Warsztat u Mirka and its paint jobs (garage.gd, its card garage_card.gd).
const Garage := preload("res://scripts/garage.gd")
## Mirek's one invitation after the first mission: a free roof load (mirek_call.gd, an activity of the kit).
const MirekCall := preload("res://scripts/mirek_call.gd")
## Loop 3h slice 4: the guided first 10 minutes and the end card.
const First10 := preload("res://scripts/first10.gd")
const BlockSwap := preload("res://scripts/block_swap.gd")
const Hints := preload("res://scripts/hints.gd")
const StuckOffer := preload("res://scripts/stuck_offer.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const PlayStart := preload("res://scripts/play_start.gd")
const QualityKeep := preload("res://scripts/quality_keep.gd")
const StopAssist := preload("res://scripts/stop_assist.gd")
const MainLine := preload("res://scripts/main_line.gd")
const MainNudge := preload("res://scripts/main_nudge.gd")
const MAP_PATH := "res://map/centrum.json"

## Visual styles to compare on the phone. lines = vertical resolution of the pixel image.
const STYLES := [
	{"name": "Sharp", "lines": 480, "outline": 0.5, "levels": 0.0, "saturation": 1.15},
	{"name": "Fine", "lines": 360, "outline": 0.55, "levels": 0.0, "saturation": 1.12},
	{"name": "Clean", "lines": 240, "outline": 0.6, "levels": 0.0, "saturation": 1.1},
	{"name": "Chunky", "lines": 170, "outline": 0.8, "levels": 9.0, "saturation": 1.2},
]
## The command-line flags (TD-4 a); main reads each one as `flags.NAME`.
var flags := DevFlags.new()
## The test-only functions (TD-4 a2, dev_harness.gd), loaded in `_ready` only for a test flag that uses them.
## Typed only as Object on purpose: a typed var would preload the script into every build, release too.
var harness: Object = null
const DEV_HARNESS := "res://scripts/dev_harness.gd"
## The camera's tilt in degrees (minus the angle over the ground): Settings → Obraz "Kąt kamery"
## (settings.gd pitch, follow_camera.gd PITCHES) or --pitch=.
## Also written by a command-line flag (dev_flags.gd).
var camera_pitch := -FollowCamera.DEFAULT_PITCH
## A --furniture= specimen run keeps each turntable camera's own pitch (set by dev_harness.gd).
var specimen_pitch := false
const CAMERA_DISTANCE := 500.0
## Height of the view in metres (orthographic size): wide enough to read the city.
## Also written by a command-line flag (dev_flags.gd).
var base_size := FollowCamera.DEFAULT_SIZE
var _pinch_run := 1.0

var view: SubViewportContainer
var sv: SubViewport
var cam: Camera3D
var car: CharacterBody3D
## Loop 3d-1: the pedestrian zones (ped_zones.gd), where the car is capped at 20 km/h.
var ped_zones: RefCounted
## The 12 km/h e-scooter streets (scooter_zones.gd): a toast on entering one.
var scooter_zones := ScooterZones.new()
var _scooter_zone := ""
var _scooter_toast_at := -999.0
var _zone := ""
## F's asks (2026-10-30): whether the zones cap the car at all (Settings → JAZDA, off by default:
## settings.gd `zone_cap`), and --zone-cap / --no-zone-cap for one run (-1: the setting).
var zone_cap_on := false
## Loop 3b: the car seen through the ground inside a tunnel (tunnel_xray.gd).
var _xray: Node3D
## GAMEPLAY_PLAN 0.3: a deck hides the car from the camera (map_builder.gd `deck_hides`, ~0.1 ms
## under a deck in the cloud check, 1 µs elsewhere), asked every DECK_XRAY_EVERY frames (the
## silhouette a few frames late).
const DECK_XRAY_EVERY := 4
var _deck_hid := false
var heli: Node3D
## Teaser 5 (F, 2026-11-21): the promo shot's second helicopter (--promo-heli), or null.
var promo_heli: Node3D
var missions: Node
var hud: CanvasLayer
## The living city (absent with --no-traffic): lane graph, traffic, trams,
## pedestrians, rivals and their speech bubbles.
var graph: LaneGraph
var traffic: Traffic
var trams: Trams
## The railway (docs/design/railway.md T1): trains on the cross-city line and the ring line.
var trains: Trains
var walkers: Pedestrians
var rivals: Rivals
## Loop 3g-1: the police (null with --no-police or no traffic) and their flags.
var police: Police
## Also written by a command-line flag (dev_flags.gd).
var police_opts := {}
var bubbles: Bubbles
var _bench_ghost = null
## Loop 2b: the bench's numbers (bench.gd), frames to settle and to measure (--bench-frames=),
## --probe (stand still where --at puts the car and measure the view there), --exp=a,b
## (switch single costs off to rank them), and main.gd's own share of the frame.
var _stats: BenchStats
var _bench_settle := 300
var _main_usec := 0
const SETTLE_SECONDS := 8.0
var _bench_t0 := 0
var _measure_t0 := 0
## The frame-rate cap in force (0: none).
var _cap := 60
## Loop 2b: the BENCH button's run (the overlay or Settings): about a minute on the bench route
## at the current settings, then the result card. What it changes is put back afterwards.
const PHONE_SETTLE := 5.0
var _phone_bench := false
var _phone_saved := {}
var _phone_next_toast := 0
var _spawn := Transform3D.IDENTITY
## The overlay's text is rebuilt twice a second.
const PERF_EVERY := 0.5
## In the helicopter; the car waits, parked, where it was left.
var flying := false
var _wash_on := false
var building_mat: ShaderMaterial
var post_mat: ShaderMaterial
var map: Node3D

var style_index := 0
## Also written by a command-line flag (dev_flags.gd).
var cam_yaw := 45.0
## Road view (F 2026-11-07, "photos of the roads from height, like GTA"): the camera looks
## straight down, north up, no ghost (the tunnel cut stays). F 2026-11-17: also DEV's driving
## camera (settings.gd `camera_view`; FollowCamera.TOP_DOWN_ZOOM). `--topdown`, T (`_set_view`).
## Also written by a command-line flag (dev_flags.gd).
var top_down := false
const TOP_DOWN_PITCH := -89.9
## Also written by a command-line flag (dev_flags.gd).
var cam_yaw_target := 45.0
## Camera loop: the follow camera's laws (follow_camera.gd: the turn, the look-ahead, the dead
## zone, the speed zoom), its view height (cam.size is the host's during a cinematic moment), and
## the cinematic moments on Phantom Camera (camera_shots.gd): the fly-in when the title screen
## goes and a look at a new rescue or delivery target, on in a normal launch, off in test runs
## (show_title false: --notitle and every testing flag), forced on by --cinematic[=flyin|look].
var fcam := FollowCamera.new()
var eyes := preload("res://scripts/eye_view.gd").new()  ## the street-level lenses (DEV)
var _view_size := FollowCamera.DEFAULT_SIZE
var moments: CameraShots
var _last_target_source := ""
var _last_target := Vector3.INF
## Follow: the camera turns to stay behind the car. Fixed: it turns only with the rotate buttons.
var follow := true
var cam_focus := Vector3.ZERO
## ADR-0036: the street lamps' streaks on the wet streets (wet_streaks.gd), fed by the sectors.
var wet_streaks := WetStreaks.new()
## Also written by a command-line flag (dev_flags.gd).
var shots: Array[int] = []
## The shots saved so far: the frames of `shots` that reached their PNG (a run that ends
## without one says so in _exit_tree).
var _shots_saved: Array[int] = []
var frame := 0
## Also written by a command-line flag (dev_flags.gd).
var start_at := Vector3.INF
## --heading=deg: the car's heading at the start (0 = north, 90 = east), for testing.
## Also written by a command-line flag (dev_flags.gd).
var start_heading := INF
## The city objects plan, step 4: --colliders skins every collider in the colour of its class's
## planned answer (collider_view.gd: hard red, smash yellow, push blue, ride green, the invisible
## pocket walls magenta), for shots in street sweeps. Loaded only then; a release build reads no
## flags (release.gd).
const COLLIDER_VIEW := "res://scripts/collider_view.gd"
## Loop 3b: --tunnel starts the car (with --at) on the floor of a tunnel under that point.
## Also written by a command-line flag (dev_flags.gd).
var start_in_tunnel := false
## Also written by a command-line flag (dev_flags.gd).
var _free_cam_at := Vector3.ZERO
## The ghosted footprint's sunlight: given back in full above GHOST_SUN_HIGH degrees of
## sun, none below GHOST_SUN_LOW; GHOST_SUN_SCALE matches it to the renderer's sun
## (measured: with 1.8 a ghosted footprint behind the Palace read 154.7 against 159.3 for
## the same pixels with no shadows at all, 93.9 with nothing given back).
const GHOST_SUN_LOW := 15.0
const GHOST_SUN_HIGH := 40.0
const GHOST_SUN_SCALE := 1.9
var _ghost_px := Vector4.ZERO
var _started := false
var _models: Models = Models.production_clock()
## Time of day (N / TIME / --time=), the radio (R / RADIO / --radio=), the VHS
## tape overlay (KASETA pulses it, no setting) and the title screen (skipped by the testing flags).
var tod: TimeOfDay
var radio: Radio
var title: Title
## True while the title on screen is the one the boot scene put up (boot.gd, TD-15).
var _title_from_boot := false
var _vhs_mat: ShaderMaterial
var env: Environment
var sun: DirectionalLight3D
## v0.65: the wallet (and save), everybody's lines, the side jobs, the easter eggs.
var wallet: Wallet
var dialogue: Dialogue
var jobs: Jobs
var eggs: Eggs
## 2026-11-10: Plac Zamkowy's tourists and pigeons (plac_zamkowy_life.gd), asleep unless the player is near.
var zamkowy_life: PlacZamkowyLife
## Loop MW-1: the notebook and its flags: --notebook[=chapter|place id] (open it; "" none),
## --found=, --place=<id> (the car at the place), --notes-log.
var notes: Notebook
## Loop MW-6: the egg cards (egg_book.gd), KASETA (tape.gd), Fotka (fotka.gd),
## and their flags: --egg=<id> (the vehicle at the egg, in its time, weather and day; a motion
## trigger driven by the rig, _egg_rig), --egg-log, --found-eggs=, --tape=<id|n> (the car at the
## then card, the tape played), --tape-log, --fotka (Fotka open at the start), --kadr=<n|id> (Fotka aimed at a Kadr spot,
## a photo after 2 s), --fotka-shot=S (a photo S s after --fotka opens), --photo-log.
var egg_book: EggBook
## The napkin, LISTA (napkin.gd): story-arc places where Warsaw lives, after chapter 1.
var napkin: Napkin
## Loop 3h slice 1: the districts (districts.gd) and their flags: --district=<id> (that district's
## "discovered" card at the first check), --districts=all|none|<id>[:jobs],... (the record, in
## memory), --districts-log.
var districts: Districts
## Loop 3h slice 2: the Syrenki (syrenki.gd) and their flags: --syrenki-log (placements and finds),
## --syrenki=all|none|<n>|<id>,... (the record, in memory), --syrenka=<id|n>[:m] (the car on the street
## next to that Syrenka, facing it, m metres before it: 25 by default; :0 finds it at once).
var syrenki: Syrenki
## The first-10 polish: the mixtapes on roofs (cassettes.gd).
var cassettes: Cassettes
## Loop 3h slice 4 (first10.gd): the guide on a fresh save in a normal launch; --first10 runs it in
## a test run too and scripts its triggers (with --autopilot: the headless replay); --end-card
## shows the end card at once (screenshots); --first-race has Janusz roll up for the first race a
## second in.
var first10: First10
## First hour step 6: the hints in play (hints.gd), ticked five times a second by `_hints_frame`.
var hints: Hints
var _stuck_offer: StuckOffer
var _hints_t := 0.0
## The beta's anonymous play stats (play_stats.gd, docs/STATS.md): it listens to the systems' signals.
var play_stats: PlayStats
static var _stats_launch := PlayStats.Launch.new()  # New Game reloads this scene in the same process.
var _keep := QualityKeep.new()  # perf thread: manual levels kept, Experimental saved (quality_keep.gd)
var tape: Tape
var fotka: Fotka
## F 2026-11-20: Promo Mode (promo_mode.gd), the trailer's framing tools; off by default.
var promo: PromoMode
## Where the car stood when Fotka opened (Transform3D.IDENTITY: not open): put back on close, so
## nothing that happened while the camera was away (a push from traffic) leaves it elsewhere.
var _fotka_car := Transform3D.IDENTITY
## Also written by a command-line flag (dev_flags.gd).
var fotka_shot := -1.0
## Also written by a command-line flag (dev_flags.gd).
var _egg: Dictionary = {}
var _rig_t := 0.0
var _moment_at := -1.0
var _vhs_until := -1.0
var city_sounds: CitySounds
var traffic_sounds: Node3D  # traffic_sounds.gd: the traffic you can hear
## Loop MW-3: the crowds (crowds.gd) and their flags: --crowd=0|1|2 (none, normal, double; the
## Low tier halves them), --night-log (queues, rejections, the dawn walkers each minute, every
## event), --club=<id|name> (the car at that club's door).
var crowds: Crowds
## Also written by a command-line flag (dev_flags.gd).
var club_flag := ""
## Live's sunset hour by date (yyyymmdd -> hour), for the steps crowd.
var _sunsets := {}
## Loop MW-4: everyday life (city_life.gd) and the "Na czasie" job (trend_job.gd), and their flags:
## --life=0|1|2 (none, normal, double; the Low tier halves it), --dogs-log, --trend-log,
## --life-log, --life-soak (the car driven at the dogs and riders, overlaps counted), --zajac
## (Live, Wednesday 28 October 2026 at 18:59, the car by Kolka's start; with --autopilot it paces
## the club), --trend-day=N (the trend cycle's day number), --trend-job[=slot, 5 padel court, 6 van, 7 the DeSki call, 8 Kebabulo's Dżemini call, 9 Zuzia's coffee run with the car by its ROWERILO dock] (the request at a
## Wiralek slot, 1-3).
var life: CityLife
## Wild boar families in the parks (dziki.gd, 2026-12-20), drawn in city life's dog MultiMesh.
var dziki: Dziki
var trend_job: TrendJob
## F 2026-11-26: the Tajny klient opening (tajny_klient.gd), behind DEV → Tajny klient or --tajny.
var tajny: Activity
## The night-buses loop (buses.gd): the N sign, the night hub at Centralny, the bus stops' people,
## the player's horn (B, L3), E23-E25; flags --night-hub (a gathering now, parked at once), --bus-log,
## --honk=F1,F2 (the horn at those frames).
var buses: Buses
var roof_tricks: Node  # what the load on the roof does in the city (roof_tricks.gd)
## The vintage-tram loop (old_tram.gd): the old two-car set on summer weekends, E39; flags
## --old-tram (the set now near the car; =follow: and the car kept behind it), --tram-log.
var old_tram: OldTram
## The University guards' cart round the main campus (campus_cart.gd, F 2026-11-15).
var campus_cart: CampusCart
## Crash scenes (crash_scenes.gd, 2026-11-01): a fender bender with a police car and an ambulance
## now and then on a road ahead; in a normal launch only (test runs repeat). Flags --crash=now (a
## scene 45-80 m ahead at the start, for shots), --crash=X,Z (one on the fitting road nearest that
## point), --crash=on (the timer in a test run too), --crash=0 (none), --crash-log.
var crash_scenes: CrashScenes
var place_scenes: PlaceScenes  ## The scenes that belong to a place. Null when off.
var target_route: TargetRoute
## Road life (road_life.gd, F 2026-11-23): the ambulance on a call, the honk at a green.
var road_life: RoadLife
## Dead electric cars (ev_tow.gd, F's ask 2026-11-06): Bartek's call to carry his TESŁO to a charger
## under the helicopter, and stranded ones in the kerb lane. Flags --ev-call (the call rings now),
## --ev-tow (accepted, the helicopter over his car), --ev-tow=carry (his car already on the rope),
## --ev-stranded (one about 30 m ahead now), --ev=0 (none), --ev-log.
var ev_tow: EvTow
## Bar crawl (bar_crawl.gd): flags --crawl-call (the group rings a second in, any hour),
## --crawl-route=ID, --crawl-group=ID, --crawl=0 (none), --crawl-log.
var crawl: Activity
var tapczan: Tapczan
var chairs: Node  # the office-chair race (chair_race.gd): its QUESTS row and facts (PR 3b)
## The drift stadium (--drift=free, the DEV page's BOKIEM) and the scenes off the map that joined venues.gd.
var drift: DriftStadium
var venues := Venues.new()
## Sekretny rave (rave.gd): flags --rave-call (LEKTI and Mati's call now), --rave-smola (Mati's
## Smoła night now), --rave=on / --rave=day (that rave on at any hour), --rave-spot=ID, --rave=0,
## --rave-log.
var rave: Rave
## Nocny spot (street_meet.gd): flags --meet-call (Darek rings now), --meet=on (night rules at any
## hour), --meet=0, --meet-at=meet|raid|race|meet2|drag|stage (jump to that beat), --meet-log.
var meet: StreetMeet
var _view_lent := false  # closed_race.gd drives with a camera of its own
## The ground's material (the skids' and the meet's tyre marks).
var club: Club
## The boat race (boat_race.gd): --boat-race=call (Szymek phones now), =race (the car at the
## pontoon, straight onto the grid), =auto (that, with the player's boat driven by the rivals'
## driver), =free / free0..2 (the car at the pontoon, out in a free-ride boat: 0 the jet ski,
## 1 the electric (default), 2 the offshore), =marina (the car there, the
## marina card up), =0 (none); --boat-log.
var boat_race: BoatRace
## The activity kit's director (activities.gd): which activity of the kit is on, who may start,
## where it sends the player. The tours below are the first to join it.
var activities := Activities.new(func() -> bool: return tracking.holds_offers(quest_pin), _drop_food_pickup, _drop_food_pickup.bind(false, true), func() -> void: quest_pin = {})
## What an activity of the kit may use from the game (game_ctx.gd): the world and the city's data
## once the map is built, the services filled again before each activity installs itself
## (`_build_ctx`).
var _ctx := GameCtx.new()
## The game's pause (pause_reasons.gd, TD-20): the loading bar, the settings card, the full map and
## the garage card each hold their own reason, and the game runs when none is held. Nothing here
## or in a system writes `get_tree().paused` itself.
var _pause: PauseReasons
## The Kieślowski tour (tour.gd with data/dekalog_tour.json): --dekalog=call (Claire phones now), =go (the tour starts
## with the car at the pickup), =auto (that, the cards answered by themselves), =0 (none); --dekalog-log.
var dekalog_tour: Tour

## The questlines (story_quests.gd); --stories-log prints what they do.
var stories: StoryQuests
## --quest-tab=N (shots): the full map opens with the QUESTS screen on tab N (quest_book.gd TABS).
## Also written by a command-line flag (dev_flags.gd).
var quest_tab_flag := -1
var _story_t := 0.0
var _story_key := ""
var _boat_mask := Vector2i.ZERO
## The cinema tour (tour.gd with data/kino_tour.json): --kino-tour=call (Wiktor phones now), =go (the tour starts with
## the car at the pickup), =auto (that, the cards answered by themselves), =0 (none); --kino-log.
var kino_tour: Tour
## The shisha night "Bitok po 200" (shisha.gd): --shisha-call (Stas rings now), --shisha-meet (Stas
## gets in now), --shisha-spot (parked at his hidden spot at Browary), --shisha-door (25 m from the
## lounge's entrance), --shisha-arrive (stopped at it, the lounge playing itself from the door),
## --shisha-lounge (straight into the lounge, the mini-game playing itself), --shisha=0 (none),
## --shisha-log.
var shisha: Activity
var lounge: Node  ## lounge.gd
## The arcade padel match (padel_match.gd): --padel-match[=HOUR] (straight onto the court, it plays
## itself, then the game quits), --padel-hall (the covered Błonia hall), --padel-log, --padel-3d (the
## choice of pixel or 3D at every court; with --padel-match straight onto the 3D one).
var padel: PadelDoor
var _padel_heli_mode := Node.PROCESS_MODE_INHERIT
## The city SubViewport's update mode before set_city_drawn(false) turned it off.
var _city_sv_mode := SubViewport.UPDATE_ALWAYS
var _city_was_visible := true
## Packs (packs.gd): running clubs, cycling packs, coffee raves; flags --packs=0 (none), --packs-now
## (every club and rave on whatever the clock, the packs near the car timed to pass it), --packs-log.
var packs: Packs
## City-life satire #1 (loud_cars.gd): the car meet at Browary and the loud supercars in traffic.
## --loud=N: at most N loud cars at once (default 3; 0: none, and no meet); --loud-log prints
## their revs and lines.
var loud_cars: LoudCars
## Crazy drivers (crazy_drivers.gd, traffic.gd CRAZY_*): Szkoda Oktawia taxis, Szprynter couriers
## and the Pasatini in traffic. --crazy=N: at most N at once (default 3; 0: none); --crazy-log
## prints their cut-ins and KEBAB FM's sightings.
var crazy_drivers: CrazyDrivers
## Kibice (fans.gd): the fans by Stadion Leguminy; flags --fans=0 (none), --fans-now (out whatever the
## clock), --fans-log, --fans-phase= and --fans-result= (the match day's walkers).
var fans: Fans
## --event-day forces the 11 listopada event on (any date), --event-day=0 turns it off, --event-smoke=0
## leaves out its glow and haze, --event-log prints its summary.
var event_day: EventDay
## Wellness circles (wellness.gd); flags --wellness=0 (none), --wellness-now (every spot on at any hour), --wellness-log.
var wellness: Wellness
## The garage loop (garage.gd): Warsztat u Mirka on Emilii Plater; flags --paint=<id> (the car starts in
## that paint, owned for the run), --garage (the car on the garage's forecourt, the card open; the
## garage shown whatever the wallet), --garage-log (`garage:` lines).
var garage: Garage
# --- loop 2d-1: Łuber (rides.gd) and its testing flags ---
var rides: Rides
## A new map or phone destination supersedes the transient delivery pointer.
var quest_pin: Dictionary = {}:
	set(v):
		if jobs != null and quest_pin.get("order", false):
			jobs.clear_pickup()
		if not v.is_empty() and jobs != null:
			jobs.clear_next_stand()
		var left := quest_pin
		quest_pin = v; _ctx.starts.aim(v.get("at", Vector2.INF), str(v.get("group", "")))
		activities.pin_changed(left, v)
		if tracking.pin(v) and wallet != null:  # the full map's track (map_track.gd): kept in the save
			tracking.save_to(wallet.intro)
			wallet.save()
## The tracked place the save holds, until the world offers it again (`_restore_track`).
var tracking := MapTrack.new()
# --- end loop 2d-1 ---
## Loop MW-2: the storefronts (storefronts.gd) and their flags: --no-parodies (none of MW-2's
## shops, signs, scooters or entrances, for an A/B), --rechotka (the car by the nearest Frogs
## door, stopped: a stamp), --stamps=K (the card starts at K: the 10th stamp's free hot dog).
var storefronts: Storefronts
## The error trap (tech-debt TD-14, error_trap.gd): the engine's errors and printed lines, kept
## for the Settings' RAPORT button. A static, so NOWA GRA's reload keeps this run's errors.
## `--report` prints the report when the run ends; `--crash-note` shows the note a phone shows
## after a session that closed by itself.
static var _trap: ErrorTrap
var _trap_t := 0.0
## v0.9: sound, weather (RAIN / O / --weather=), the Live clock (--clock= --date=), the
## performance overlay (--perf, P, a three-finger tap) and the quality (--quality=, U,
## the QUALITY button on the overlay).
var sfx: Sfx
var weather: Weather
var _palace_night := -1
var show_perf := false
## Low, Medium, High, Ultra (loop G1: tiers.gd QUALITY): the pixel size (loop 2b: "step" whole
## screen pixels coarser than High's; the old 0.85 / 0.7 render scales gave Medium High's image
## on a 1170-line phone and Low's on a 1320-line one; G1: and a budget in megapixels), shadows,
## glow, rain, reflection steps, traffic and pedestrians. Loop 2b: the sun's shadow map is 2048
## on High and 1024 on Medium (4096 / 2048 before): the shadow now covers only the view (see
## _camera_far), so 2048 gives finer texels than 4096 did (0.37 m against 0.49). Medium casts
## sun shadows from buildings and trees only (lamps, signals, parked cars, columns and shelters,
## map_builder.gd SMALL_CASTERS, don't), Low none.
const QUALITY := Tiers.QUALITY
## The level in force (Tiers.LOW..ULTRA); loop G1: the player's choice (Tiers.AUTO, the default,
## or a level), the level Auto picks for this device and the model id it read (--model= for tests).
var quality := Tiers.HIGH
var quality_choice := Tiers.AUTO
## The 3D SubViewport's own anisotropic filtering (Experimental raises it to 16x).
var _sv_aniso := Viewport.ANISOTROPY_4X
var auto_quality := Tiers.HIGH
var model_name := ""
## The quality line last printed (the `quality:` line comes again only when it changes).
var _quality_line := ""
## Loop G1: the frame governor (governor.gd) and the fixed view rule: in a view wider than
## WIDE_VIEW metres (back under 0.9 of it) or flying, the small things' sun shadows are off
## (lamps, signals, parked cars, columns, shelters: a pixel or two wide there, and a shadow-pass
## draw call per kind and 512 m tile). The governor runs in a normal launch; test runs (headless,
## --shots, --bench, --probe, --autopilot, --demo, the camera and water tests) and the BENCH
## button's minute hold it; --governor=on|off overrides.
const WIDE_VIEW := 150.0
var governor := Governor.new()
## --governor=log: on, and a `governor status:` line every GOVERNOR_LOG_EVERY seconds.
const GOVERNOR_LOG_EVERY := 5.0
var _governor_log_next := 0.0
var _wide := false
## What _apply_extras last set (-1: nothing yet).
var _small_cast := -1
var _stress_t0 := 0
## Loop 2a: the driving controls (drive_controls.gd), the saved settings (settings.gd), the
## traffic level, and the command-line values that win over the saved ones (-1: none).
var controls := Controls.new()
var settings := Settings.new()
var traffic_level := Settings.DEFAULT_TRAFFIC
var _lane_t := 0.0
const LANE_EVERY := 0.1
## The city objects plan, step 3 (docs/design/drivable-city-build.md item 1): --contacts=FILE writes
## the contact log of the run's car (contact_log.gd, one line per contact episode: what it touched,
## how hard, on which street; Autopilot's runs too) for tools/drive_report.py. Loaded only then;
## a release build reads no flags (release.gd), so it never starts there.
const CONTACT_LOG := "res://scripts/contact_log.gd"
var _contacts: RefCounted
## The city objects plan, step 7 (docs/design/drivable-city-build.md item 3): the fences and hedges
## that break (soft_things.gd, made by `_build_soft_things`, fed by `_on_sector_ready`); --no-soft
## makes every one hard again (exactly the colliders before step 7, on both city paths).
const SoftThings := preload("res://scripts/soft_things.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const FeelTune := preload("res://scripts/feel_tune.gd")
var soft_things: SoftThings
## W6 of the walls look: the broken panels shown (panel_states.gd; soft_things' events, `_on_sector_ready`).
var panel_states := preload("res://scripts/panel_states.gd").new()
const BarrierCull := preload("res://scripts/barrier_cull.gd")
var barrier_cull: BarrierCull
## Step 7's feedback: the smash sound, buzz and bubble.
var smash_feedback := preload("res://scripts/smash_feedback.gd").new()
## Step 8a: a pushed parked car's knock (a car's thump, pitched), at most this often (s); a bubble from
## its owner now and then (dialogue.json "parked_push", inside the chatter budget).
var _push_sound_t := -10.0
var _push_said_t := -100.0
const PUSH_SOUND_GAP := 0.2
const PUSH_SAY_GAP := 25.0
const PUSH_SAY_CHANCE := 0.35
const PUSH_BUBBLE := Color("#f0b35a")
## Also written by a command-line flag (dev_flags.gd).
var fullmap_span := 0.0
## --quest-pick=N (tests, shots): the full map opens at the start, the QUESTS screen on its first
## tab, and row N's first button is pressed; a place's pick then closes the map.
## Also written by a command-line flag (dev_flags.gd).
var quest_pick_flag := -1
## --quests (shots): the full map opens at the start with the QUESTS screen up (2026-11-17).
## Also written by a command-line flag (dev_flags.gd).
var quests_flag := false
var phone: Phone  # the phone with jobs (phone.gd)
## [x, z, what]: above the four driven tunnels (the bug: a hold over a tunnel put the car on its
## floor), by a portal, and plain streets.
const TELEPORT_TESTS := [
	[429.0, -800.0, "over Tunel Wisłostrady, north"],
	[594.0, -586.0, "over Tunel Wisłostrady, south"],
	[116.0, 1619.0, "over Aleja Armii Ludowej's tunnel under Trasa Łazienkowska"],
	[42.0, 1618.0, "over Armii Ludowej's link tunnel"],
	[-761.0, -1399.0, "over Aleja Solidarności's tunnel"],
	[-315.0, -905.0, "over Karowa's short tunnel"],
	[850.0, -94.0, "over an unnamed link tunnel"],
	[1347.0, 1077.0, "under Trasa Łazienkowska's deck on Solec"],
	[1700.0, 973.0, "over the river by Most Łazienkowski"],
	[-1013.0, -45.0, "Marszałkowska at the start"],
	[-387.0, -187.0, "Nowy Świat"],
	[-700.0, 900.0, "PT-19: the hold that twice left the car in place"],
]
## The helicopter's stick or keys are steering (for target looks and camera logs).
var _heli_held := false
var _perf_wait := 0.0
var _clock_minute := -1
## Loop 10a: the river is off-limits. The car that still gets into the water (a glitch, a gap
## nobody found, a beach: no wall since 2026-12-05) splashes, sinks (car.gd, 1.7 s), and after TOW_DELAY s
## the tow puts it back on the nearest lane on dry land, with a line from dialogue.json's
## water_tow; no money taken, whatever was running (a rescue, a delivery, a race) carries on.
const TOW_DELAY := 2.1
var splash: Splash
## v1.0 juice: sparks and dust where the car hits or scrapes (crash_fx.gd).
var crash_fx: CrashFx
## v1.0 juice: the "+54 zł" that floats up over the vehicle on a payment (money_pop.gd).
var money_pop: MoneyPop
## When the car went into the water (the clock, s).
var _splash_at := 0.0
var _clock := 0.0
## Where the car last was on dry land or a deck (the tow goes back to that level), INF: never.
var _last_dry := Vector3.INF
var _last_dry_yaw := 0.0
## --drive-into-water=X,Z (testing aid): 0 off, 1 driving at the water with its collision off
## (as if it had jumped the edge), 2 collision back on past the edge, 3 splashed, 4 towed.
var water_test := 0
## The driving-feel loop, --ram-test (testing aid): 0 off, 1 waiting for a traffic car to pick,
## 2 driving into the back of it, 3 done. The car rammed, the clock, when it was hit (s, -1: not
## yet) and the unsticks before the test.
## Also written by a command-line flag (dev_flags.gd).
var ram_test := 0
## First scene items 6-7 (2026-11-02), --first-life: after FIRST_LIFE_S s of play at the start, logs
## the start's life and sound (the busy pavements' walkers, the street sites' people, the trams'
## greeting bell, the square's bed) as "first life: OK (...)" or its problems (tools/verify.sh
## `firstlife`, with --at= and --heading= on the start).
## Also written by a command-line flag (dev_flags.gd).
var first_life := false
var _first_life_t := 0.0
const FIRST_LIFE_S := 15.0
## The river's outlines (water bodies of 20,000 m² or more, as tools/bake_water.py counts it):
## which tow lines fit.
var _rivers: Array[PackedVector2Array] = []
## Camera loop testing aids. --cam-log prints the camera's state every CAM_LOG_EVERY frames
## (`cam:` lines: scheme, finger, speed, the car's and the camera's compass headings, the
## camera's turn rate (the fastest since the last line), the car's place on screen, the view).
## --cam-test=NAME drives one camera moment in the real city with scripted inputs through the
## scheme's own mapping (drive_controls.gd), the car ghosting through walls, no traffic, after
## CAM_TEST_SETTLE s parked with the camera behind it (it implies --cam-log; frame strips are
## --shots= every 15 frames): `classic_turn` (Classic with the camera following: up to 50 km/h,
## a 90° right turn held near 50, then straight on), `point_release` (Point: up to 50 km/h,
## the stick held 90° right for 2.5 s, then let go), `brake` (Classic following: flat out to
## 90 km/h, then braking to a stop).
const CAM_LOG_EVERY := 15
const CAM_TEST_SETTLE := 1.0
## Also written by a command-line flag (dev_flags.gd).
var cam_test := ""


func _ready() -> void:
	_pause = PauseReasons.new(get_tree())
	_pause.city_drawn_changed.connect(_draw_city)
	flags.m = self
	flags.parse()
	barrier_cull = CityBarriers.from_flags(flags) as BarrierCull
	_trap_start()  # the error trap (TD-14): before anything else can fail
	Gamepad.install()  # the gamepad loop: the pad's stick and trigger actions
	flags.parse_stream()  # loop 3c (the sectors block at the end of this file)
	if flags.wants_harness():  # a test flag that runs the harness's code: never --nosave alone, never a release build
		harness = load(DEV_HARNESS).new()
		harness.m = self
	_load_settings()
	# The audio buses first: the radio plays on Music from the title screen on.
	Sfx.setup_buses()
	Sfx.set_levels(settings.master, settings.music, settings.effects)
	# The title screen (or, for test runs, a plain loading card) covers the second
	# or two the city takes to build; the radio already plays.
	var loading: CanvasLayer = null
	if flags.show_title:
		# The boot scene's title is already on screen in a player's launch (boot.gd, TD-15: it
		# stays under the root); a run with flags makes its own, as before.
		title = Boot.take_title()
		var fresh := title == null
		_title_from_boot = not fresh
		if fresh:
			title = Title.new()
			# The loading bar: the title runs while the tree is paused for the build (_load_step).
			title.process_mode = Node.PROCESS_MODE_ALWAYS
		title.touch_off = flags.no_touch  # desktop: --no-touch
		title.language_chosen.connect(_on_language_chosen)
		if fresh:
			add_child(title)
			# NOWA GRA reloads this scene: the boot scene's title (under the root, so it outlives the
			# scene) is still up on its "start over?" question (F, 2026-11-16, build on the phone:
			# the new game ran behind it). The new title takes over; the old one goes.
			for stale in get_tree().root.get_children():
				if stale != title and stale.get_script() == Title:
					stale.queue_free()
			# The first frame (F, 2026-11-08: ~8 s of a plain blue screen on a Nothing Phone): the
			# title is drawn before the settings, radio, wallet and save below, not after them.
			await get_tree().process_frame
			await get_tree().process_frame
		else:
			title.refresh()  # a --lang= flag may have changed its words
		title.plan_settings = settings  # the loading bar's kept times (settings.gd load_bar; --nosave writes nothing)
		title.phase("files")  # the loading bar: the settings, the radio, the save and the big map files
	else:
		Boot.drop_title()  # --boot with a flag that turns the title off
		loading = _loading_card()
	radio = Radio.new()
	# Loop 2a: the radio keeps playing under the settings panel (the game is paused).
	radio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(radio)
	radio.log_on = flags.radio_log
	wallet = Wallet.new()
	wallet.persistent = not flags.no_save
	wallet.save_failed.connect(_save_failed_note)  # before add_child: its _ready may write already
	add_child(wallet)
	if flags.reset_save:
		wallet.reset()
	if (flags.show_title or flags.opening_drive) and flags.tajny_flag == "":
		First10.prepare_career(wallet)
	if flags.save_note_flag != "":
		wallet.load_note = flags.save_note_flag
	hints = Hints.new()
	hints.load_from(wallet.intro)
	tracking.load_from(wallet.intro)
	hints.use_flags(flags)
	if title != null:
		title.set_done(Hints.done_tags(wallet))  # the loading tips about things not done yet first
	# Loop MW-5: PÓŁNOC FM's locked tracks read the save; chapters finished before this loop
	# open their tracks once, quietly. --station= by name; --radio= now reaches every station.
	radio.wallet = wallet
	radio.unlock_all = flags.unlock_flag == "all"
	radio.sync_chapters()
	radio.picked = flags.radio_picked
	var start_index := mini(flags.start_station, radio.stations.size()) - 1
	if flags.station_flag != "":
		start_index = radio.station_index(flags.station_flag)
		if start_index < 0:
			push_warning("--station=%s: no such station in radio.json" % flags.station_flag)
	# First scene item 7: a first launch hears the song from its first bar.
	radio.from_top = flags.show_title and First10.first_launch(wallet)
	radio.tune(start_index, true)
	print("save: %s (%s)" % [wallet.summary(), ProjectSettings.globalize_path(Wallet.PATH) if not flags.no_save else "not saved"])
	_resume_start()  # save and resume: the car where the last session left it
	_start_preloads()  # the loading bar: the big map files load on threads under the title
	await get_tree().process_frame
	await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	await _wait_preloads()
	_place_start()  # loop MW-1: --place=<id>, the sectors round the place
	_syrenka_start()  # loop 3h slice 2: --syrenka=<id|n>
	if flags.trzy_mosty_flag:
		# Loop 3h slice 3: --trzy-mosty[=N]: the city built round the start (or bridge N) first.
		var hint: Vector2 = TrzyMosty.START_HINT if flags.trzy_mosty_bridge <= 0 else TrzyMosty.BRIDGES[flags.trzy_mosty_bridge - 1]["hint"]
		start_at = Vector3(hint.x, 0.0, hint.y)
	_club_start()  # loop MW-3: --club=<id>, the same
	if flags.garage_flag:
		start_at = Vector3(Garage.SPOT.x, 0.0, Garage.SPOT.y)  # the garage loop: --garage
	_guide_start()  # the first-10 polish: a guided run starts facing the first stand
	var no_map := _missing_map()
	if no_map != "":
		# Loop 3d-1: the split and the prebuilt sectors are not committed; a fresh clone makes
		# them once with tools/setup_map.sh. Say so plainly instead of failing deep in the builder.
		push_error(no_map)
		get_tree().quit(1)
		return
	if title != null:
		_pause.hold(PauseReasons.LOAD)  # the loading bar: nothing half-built moves between the build's steps
		Sfx.world_hold(true)  # no traffic or beds under the title; the tap lets them in (title.gd dismiss)
		title.phase("build1")
		LoadYield.begin()  # the long setups let a frame through now and then (load_yield.gd)
	await _build_world()
	Traffic.BikeRiders.wire(self)  # F 2026-12-20: the mopeds' share, their hits' answer and lines
	await eyes.prepare(map, fcam.eyed())
	LoadYield.finish()
	if title != null:
		LoadYield.warm_end()  # launch time PR 1: the pipeline counters the warm-up left
		_pause.release(PauseReasons.LOAD)
		_warm_under_title(false)
		LoadYield.launch_mark = Time.get_ticks_msec()
	view.visible = true
	_preloaded.clear()
	_put_at_resume()
	print("city built in %d ms, %s" % [Time.get_ticks_msec() - t0, _scene_stats()])
	if loading != null:
		loading.queue_free()
	if title != null:
		hud.visible = false
		dialogue.host_on = false
		title.dismissed.connect(_on_title_dismissed)
		title.new_game.connect(_on_new_game)
		title.can_resume = (wallet.has_progress() and wallet.persistent and not wallet.newer) or flags.title_choice in ["ask", "new"] or not flags.resume_flag.is_empty()
		title.resume_line = _resume_line()
		title.auto_go = _new_game_pending or BlockSwap.auto_go()
		_new_game_pending = false
		# The loading fix: "tap to drive" once the sectors round the start are in (_title_frame).
		_title_wait_t = Time.get_ticks_msec()
		_title_pending = CameraShots.preload_opening(streamer, _opening_due(), get_viewport().get_visible_rect().size, car.global_position.y, cam_yaw, cam.global_transform, _view_size)
	else:
		radio.now_playing()
		if first10 != null and not _opening_on: first10.begin()
		play_stats.begin(false, _opening_on)
	_started = true


func _exit_tree() -> void:
	if _contacts != null:
		_contacts.close()
	# A shots run that ends before its last shot (--quit-after, a closed window) says which
	# frames are missing and where it was, instead of ending quietly after "city built".
	var missing: Array[int] = []
	for n in shots:
		if n not in _shots_saved:
			missing.append(n)
	if not missing.is_empty():
		print("shots: missing %s (game frame %d, engine frame %d, paused %s, started %s)" % [
				missing, frame, Engine.get_process_frames(), get_tree().paused, _started])
	if _stats != null:
		_stats.unhook()
	if RenderingServer.frame_pre_draw.is_connected(_stress_wait):
		RenderingServer.frame_pre_draw.disconnect(_stress_wait)
	_trap_end()


## The loading fix (2026-10-31): the title screen waits (at most TITLE_WAIT_MS) for the sectors
## round the start to be in before it offers "tap to drive", and the streamer loads them
## unthrottled meanwhile (nothing on screen moves that could hitch): the first seconds of play
## show no proxies. -1: the prompt is up.
const TITLE_WAIT_MS := 8000
var _title_wait_t := -1
## The loading bar: the most sectors the title has waited for at once.
var _title_pending := 0


## The loading bar (F, 2026-11-05: "it freezes, later I see the road"): the title screen showed a
## still "building the city…" for the second or two the build blocked the main thread, then the
## city. Now the title shows a bar that moves: the big map files (the prebuilt index and the
## proxies) load on threads first (ResourceLoader's threaded requests), the build yields a frame
## between its steps with the tree paused, and the start's sectors come last (_title_frame). Each
## is a phase of title.gd's bar (build 20 T5: its share is the time it took last launch, B20-2).
## Test runs (no title) build in one go, as before.
## The build's eight steps, as `_build_world` names them to `_load_mark` (its old shares of the
## bar, kept as the steps' names): mark i ends phase build<i+1>.
const LOAD_MARKS: Array[float] = [0.1, 0.26, 0.53, 0.66, 0.67, 0.85, 0.99, 1.0]
## The threaded requests' paths, and what they loaded (held until the build has used them, so the
## streamer's own `load` takes them from the cache).
var _preload_paths: PackedStringArray = []
var _preloaded: Array[Resource] = []


func _start_preloads() -> void:
	if title == null or flags.monolithic or not ((flags.prebuilt or not OS.has_feature("editor")) and flags.solo_site == ""):
		return
	for path in [SectorStreamer.INDEX_SCENE, SectorStreamer.PROXY_SCENE]:
		if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path, "", true) == OK:
			_preload_paths.append(path)


func _wait_preloads() -> void:
	var t0 := Time.get_ticks_msec()
	var frames := 0
	while not _preload_paths.is_empty():
		var sum := 0.0
		var busy := false
		for path in _preload_paths:
			var at := []
			if ResourceLoader.load_threaded_get_status(path, at) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				busy = true
				sum += float(at[0]) if not at.is_empty() else 0.0
			else:
				sum += 1.0
		if title != null:
			title.within(sum / float(_preload_paths.size()))
		if not busy:
			break
		frames += 1
		Boot.wait_frame()  # with no display nothing else paces this loop (boot.gd)
		await get_tree().process_frame
	if not _preload_paths.is_empty():
		print("loading bar: %s on threads in %d ms (%d frames)" % [", ".join(_preload_paths), Time.get_ticks_msec() - t0, frames])
	for path in _preload_paths:
		var r := ResourceLoader.load_threaded_get(path)
		if r != null:
			_preloaded.append(r)
	_preload_paths = []


## The loading bar: the build's start (ticks, moved on by the frames shown), then each step's ms,
## printed under the title as "loading bar: the build's steps".
var _load_ms: Array[int] = []


## A build step done: its ms noted, the bar moved and a frame shown (under the title only).
func _load_mark(share: float) -> void:
	var now := Time.get_ticks_msec()
	_load_ms.append(now - _load_ms[0] - _load_ms.slice(1).reduce(func(a: int, b: int) -> int: return a + b, 0))
	await _load_step(share)
	_load_ms[0] += Time.get_ticks_msec() - now  # the frames shown don't count in the next step


## The loading bar: a build step done, the next phase on the title's bar (after the last, the start's
## sectors and the first frame of the city) and a frame to show it, under the title only (test runs
## build in one go).
func _load_step(share: float) -> void:
	if title == null:
		return
	var i := LOAD_MARKS.find(share)
	title.phase("sectors" if i < 0 or i + 1 >= LOAD_MARKS.size() else "build%d" % (i + 2))
	await LoadYield.step("build%d" % (i + 1))


## The first-launch freeze (2026-12-07, ADR-0028): the view was hidden under the title until the build
## was done, so its first frame built every shader pipeline at once (18.9 s on a fresh iPhone 11). Now
## the hidden view draws twice a second during the build (LoadYield asks for each draw), at WARM_SCALE
## of its size, and the engine's workers compile each part's pipelines as the part is added. A test run
## (no title) builds in one go and draws nothing early.
const WARM_SCALE := 0.25


func _warm_under_title(on: bool) -> void:
	if not on and LoadYield.warm_view == null:
		return  # a test run: the view's defaults stay
	LoadYield.warm_view = null  # _build_world hands it over once the camera and the light are right
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED if on else SubViewport.UPDATE_WHEN_VISIBLE
	sv.scaling_3d_scale = WARM_SCALE if on else 1.0


func _title_frame() -> void:
	LoadYield.launch_frame()
	if streamer != null:
		streamer.hurry = title != null
	if title == null or _title_wait_t < 0:
		return
	if streamer != null:
		# The loading bar's last stretch: the start's sectors still to come. Hunt B-02 (build 20 T5):
		# the count may be 0 when the opening's views are asked for and grow on the streamer's next
		# ticks, so it is followed from 0 too (it used to be read only when it started above 0).
		var left := streamer.pending()
		_title_pending = maxi(_title_pending, left)
		if _title_pending > 0:
			title.within(1.0 - float(left) / float(_title_pending))
	var waiting := streamer != null and not streamer.idle()
	if not waiting or Time.get_ticks_msec() - _title_wait_t > TITLE_WAIT_MS:
		if play_stats != null and play_stats.load_ms == 0: play_stats.load_ms = Time.get_ticks_msec()  # perf thread: the launch's load time
		print("title: the start's sectors in after %d ms%s" % [Time.get_ticks_msec() - _title_wait_t,
				" (not all: the wait's limit)" if waiting else ""])
		_title_wait_t = -1
		_pause.hold(PauseReasons.TITLE)  # the world waits for the tap: no NPC, race offer or dialogue before it
		title.set_ready(waiting)
		if title != null and flags.title_choice != "":
			# Save and resume: --title-choice= picks for the player (continue, new, or ask: the question up).
			print("title: --title-choice=%s" % flags.title_choice)
			match flags.title_choice:
				"new":
					title.choose("new")
					title.choose("yes")
				"ask":
					title.choose("new")
				_:
					title.choose("continue")
	else:
		Boot.wait_frame()  # the sectors load on threads: with no display nothing else paces this wait


## Save and resume (2026-10-31): the car goes back to where the last session left it on a normal
## launch (the title screen up, no flag that places it); "NOWA GRA" on the title wipes the save
## (wallet.gd `start_over`, a copy kept as save.prev.cfg) and starts the scene again, the title
## going by itself once the start is in (`_new_game_pending` survives the reload: a static).
## `--title-choice=continue|new` picks on the title once it is ready (the shots and checks).
## The spot is kept every REMEMBER_EVERY seconds of driving (moved 5 m or more), and when the app
## goes to the background or the window closes; never by test runs or --nosave.
const REMEMBER_EVERY := 5.0
static var _new_game_pending := false
var _resume_yaw := INF
var _remember_on := false
var _remember_t := 0.0


func _resume_start() -> void:
	_remember_on = flags.show_title and wallet.persistent and not wallet.newer
	if not flags.resume_flag.is_empty():
		wallet.session = {"x": flags.resume_flag[0].x, "z": flags.resume_flag[0].z, "yaw": flags.resume_flag[1], "tunnel": 0, "at": 0}
	if BlockSwap.resume(self) or not flags.show_title or start_at != Vector3.INF:
		return
	var spot := wallet.resume_spot()
	if spot.is_empty():
		return
	# F (2026-11-17): while the guide is still due (a fresh save: the first launch, or one quit
	# before the first job) the opening starts at the Palace and the car at First10.START, never
	# at a spot a first session left behind. `--resume` (the tests) still places it.
	# 2026-11-22: the guide's first launch only (First10.first_launch); a later session of an
	# unfinished guide starts where it left off.
	if flags.resume_flag.is_empty() and (First10.first_launch(wallet) or First10.first_win_due(wallet)):  # first minute v3: an unfinished one restarts at START
		print("resume: a fresh save, the opening starts at the Palace")
		return
	start_at = spot[0]
	start_in_tunnel = spot[2]
	_resume_yaw = spot[1]
	print("resume: the last session's spot (%.0f, %.0f)%s" % [start_at.x, start_at.z, " in a tunnel" if start_in_tunnel else ""])


## Pick the driving surface before snapping to a lane. Old saves and ordinary starts use the top.
func _start_height() -> float:
	if start_in_tunnel:
		var floor: float = map.tunnel_floor_under(start_at.x, start_at.z)
		if not is_nan(floor):
			return floor
	if flags.start_under:
		return map.drive_height(start_at.x, start_at.z, map.terrain_height(start_at.x, start_at.z))
	# Astra bug hunt 2026-12-07 A14, B-04, D03: a resumed car may be under a drivable deck.
	if _resume_yaw != INF and wallet.session.has("y") and is_finite(start_at.y):
		return map.drive_height(start_at.x, start_at.z, start_at.y)
	return map.ground_height(start_at.x, start_at.z)


## Once the city is built: the kept spot onto the nearest lane on its level (facing the kept way
## where the lane allows); a spot with no lane near, or in the water, goes back to the start.
func _put_at_resume() -> void:
	if _resume_yaw == INF or car == null:
		return
	var lane := _lane_spot(car.global_position, _resume_yaw)
	if lane.is_empty() or Vector2((lane[0] as Vector3).x, (lane[0] as Vector3).z).distance_to(Vector2(start_at.x, start_at.z)) > 60.0:
		# 2026-11-22 (F: "closing the game sometimes throws me back to the start"): the nearest
		# lane anywhere (a park, a square, a beach), not the map's spawn across town.
		lane = _node_spot(car.global_position)
		print("resume: no lane near the kept spot, %s" % ("the nearest junction's lane" if not lane.is_empty() else "back to the start"))
	if lane.is_empty():
		car.relocate(_spawn)
	else:
		car.relocate(Transform3D(Basis(Vector3.UP, lane[1]), lane[0]))
	cam_focus = car.global_position


## Every REMEMBER_EVERY s (and on the way to the background): the car's spot into the save, when
## it is on the ground and the player's own (not a rally's, not flying, not in the water, not mid-air off a kerb).
func _remember_frame(dt: float, now := false) -> void:
	if not _remember_on or not _started or title != null or _phone_bench or car == null or map == null or car.rally != null or venues.sound_mode() == "boat":
		return
	_remember_t += dt
	if not now and _remember_t < REMEMBER_EVERY:
		return
	_remember_t = 0.0
	var p := car.global_position
	if map.in_water(p.x, p.z, p.y) or absf(p.y - map.drive_height(p.x, p.z, p.y)) > 1.5:
		return
	wallet.remember_spot(p, car.rotation.y, map.in_tunnel(p.x, p.z, p.y), int(Time.get_unix_time_from_system()), 1.0 if now else 5.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(wet_streaks) and wet_streaks.get_parent() == null:
		wet_streaks.free()  # a check's main.gd that never built the world (no tree owns it)
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if is_instance_valid(hud):
			hud.release_all()
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST]:
		_remember_frame(0.0, true)
		# Whatever waited for the next save (a smashed fence, a pushed car...): iOS may close a
		# background app without a word. Not in the phone's bench, which holds a stand-in record.
		if wallet != null and not _phone_bench:
			wallet.flush()
		# Astra bug hunt 2026-12-07 D06: only a background or close ends the foreground guard.
		if what != NOTIFICATION_APPLICATION_FOCUS_OUT:
			_keep.paused(self)
		if _trap != null:
			_trap.mark()  # so far this session ended in order (error_trap.gd)
		# The session's summary, sent now or from the disk queue next launch: only when the app
		# leaves (the background, a close). A focus loss alone (iOS Control Center, a system
		# alert, the Android shade, a Mac window switch) ended a session too and began a new one.
		if play_stats != null and what != NOTIFICATION_APPLICATION_FOCUS_OUT:
			play_stats.pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Android's back button (project.godot `quit_on_go_back` off: before, it closed the game at
		# once, without the save's flush). In play: the pause screen (screens v3); on it: resume.
		if _started and title == null and hud != null:
			if hud.phone_open():
				hud.phone_hub.back()
			elif hud.pause_open():
				hud.pause_menu.resumed.emit()
			elif not get_tree().paused:
				_open_settings(true)
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		governor.interrupted = true
		Haptics.warm()  # iOS stops the haptic engine in the background: start it again now, not in a crash's frame.
		if what == NOTIFICATION_APPLICATION_RESUMED: _keep.resumed(self)  # quality audit: the step down the session earned
		if play_stats != null and what == NOTIFICATION_APPLICATION_RESUMED:
			play_stats.resume()


## Save problems at launch (wallet.gd `load_note`): [title pl, title en, body pl, body en].
const SAVE_NOTES := {
	# Astra bug hunt 2026-12-07 A05
	"newer": ["ZAPIS Z NOWSZEJ WERSJI", "SAVE FROM A NEWER VERSION",
			"Ten zapis pochodzi z nowszej wersji gry. Postęp z tej sesji nie zostanie zapisany.",
			"This save is from a newer version of the game. This session's progress will not be saved."],
	"restored": ["ZAPIS ODZYSKANY", "SAVE RESTORED",
			"Plik zapisu był uszkodzony. Wczytano kopię z poprzedniego uruchomienia.",
			"The save file was damaged. The copy from the last launch was loaded."],
	"lost": ["ZAPIS USZKODZONY", "SAVE DAMAGED",
			"Pliku zapisu nie dało się odczytać i nie było kopii. Zaczynasz od nowa, a uszkodzony plik został zachowany.",
			"The save file could not be read and there was no copy. You start fresh. The damaged file was kept."],
	"blocked": ["ZAPIS NIEDOSTĘPNY", "SAVE UNAVAILABLE",
			"Pliku zapisu nie dało się odczytać. Postęp z tej sesji nie zostanie zapisany.",
			"The save file could not be read. This session's progress will not be saved."],
}
const SAVE_NOTE_COLOUR := Color(1.0, 0.72, 0.3)


## A save problem at launch is shown once the city opens. An alert, so
## it shows whatever else is on screen; it waits for the opening flyover (the HUD is hidden then).
## Saves when the app leaves (wallet.gd `save_failed`): what the player is told, once a session, when
## a write fails (the file on the disk is as it was, and the next save tries again).
const SAVE_FAILED_NOTE := ["ZAPIS NIEUDANY", "SAVE FAILED",
		"Nie udało się zapisać postępu. Ostatni dobry zapis jest cały, a gra spróbuje znowu przy następnym zapisie.",
		"Your progress could not be saved. The last good save is safe, and the game tries again at the next save."]


## The first failed write of a session (wallet.gd `save_failed`, sent once): the note waits until
## play is on (not over the loading, the title or the opening flight), as the save's own note does.
func _save_failed_note(error: int) -> void:
	if flags.hide_hud:
		return
	while not _started or title != null or _opening_on or hud == null:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	var t: Array = SAVE_FAILED_NOTE
	hud.show_note(Lang.pick(t[0], t[1]), Lang.pick(t[2], t[3]), SAVE_NOTE_COLOUR, Messages.ALERT)
	print("save: the player was told a write failed (%s)" % error_string(error))


func _save_note() -> void:
	if not SAVE_NOTES.has(wallet.load_note) or flags.hide_hud:
		return
	# Two frames on, as the fallback's toast: the first frame after the build would use up its seconds.
	await get_tree().process_frame
	await get_tree().process_frame
	while _opening_on:
		await get_tree().process_frame
	var t: Array = SAVE_NOTES[wallet.load_note]
	hud.show_note(Lang.pick(t[0], t[1]), Lang.pick(t[2], t[3]), SAVE_NOTE_COLOUR, Messages.ALERT)
	print("save: the player was told (%s%s)" % [wallet.load_note, "" if wallet.bad_path == "" else ": %s, kept as %s" % [wallet.bad_why, wallet.bad_path]])


## The error trap (tech-debt TD-14, error_trap.gd). Started once a run and handed to the engine;
## a debug build's kept run (not --nosave) also writes the session file, which is how the next
## launch knows that this one closed by itself. A release build has none (`ErrorTrap.make`: F,
## 2026-11-12, testers' builds run none of it), and `_trap` stays null there.
func _trap_start() -> void:
	if _trap != null:
		_trap.resume()  # NOWA GRA's reload: the same trap, the same file
		return
	_trap = Boot.take_trap()  # started by the boot scene, before the game's scripts were loaded
	if _trap == null:
		# No boot scene (a check that loads the game's scene alone), or a release build, which
		# has no trap at all.
		_trap = ErrorTrap.make() as ErrorTrap
		if _trap == null:
			return
		_trap.start(ErrorTrap.session_path(not flags.no_save))
		OS.add_logger(_trap)
	if _trap.last_crashed:
		print("trap: the last session closed by itself (%d of its lines kept)" % _trap.last_lines.size())


## The scene leaves the tree: the session file ends in order. A quit also takes the trap back
## from the engine; NOWA GRA's reload keeps it (`_trap_start`).
func _trap_end() -> void:
	if _trap == null:
		return
	if flags.report_flag:
		print(_trap.report(_report_header()))
	_trap.stop()
	if not _new_game_pending:
		OS.remove_logger(_trap)
		_trap = null


## Once a second: what the game is doing, kept with the errors that come next.
func _trap_frame(dt: float) -> void:
	_trap_t -= dt
	if _trap_t > 0.0 or _trap == null:
		return
	_trap_t = 1.0
	var p := _vehicle_position()
	var doing: String = Messages.CONTEXT_NAMES[hud.context_now()]
	if activities.busy():
		doing += " (%s)" % activities.busy_tag()
	_trap.set_context("%s · %s · %s at %.0f, %.0f · %s, %s" % [doing,
			districts.current if districts != null and districts.current != "" else "no district",
			"helicopter" if flying else "car", p.x, p.z, TimeOfDay.NAMES[tod.mode], Weather.NAMES[weather.state]])


## The report's lines on the device and the picture: the bench's, once the game runs.
func _report_header() -> PackedStringArray:
	if not _started:
		return PackedStringArray(["device %s · %s %s" % [OS.get_model_name(), OS.get_name(), OS.get_version()]])
	var h := _bench_header("report")
	return PackedStringArray([h[1], h[2]])


## Settings → RAPORT: the trap's report onto the clipboard, to paste into a message to the author.
func _copy_report() -> void:
	if _trap == null:
		return  # a release build: no trap, and no button to come here from
	var text := "%s %s" % [Title.WORDMARK, _trap.report(_report_header())]
	DisplayServer.clipboard_set(text)
	hud.show_note(Lang.pick("RAPORT SKOPIOWANY", "REPORT COPIED"),
			Lang.pick("Wklej go w wiadomości do autora gry.", "Paste it into a message to the game's author."),
			SAVE_NOTE_COLOUR, Messages.ALERT)
	print("report: copied (%s, %d lines)" % [_trap.summary(), text.count("\n") + 1])


## The last session closed by itself (a crash, or the phone ended the app while it was on
## screen): say so once the city shows, and where the report is. Only a debug build on a phone
## knows it (the session file is a debug build's; testers' builds show nothing), or --crash-note:
## on a computer a closed terminal or a stopped run reads the same and is no news.
func _crash_note() -> void:
	if _trap == null or flags.hide_hud or not (flags.crash_note_flag or (_trap.last_crashed and OS.has_feature("mobile"))):
		return
	await get_tree().process_frame
	await get_tree().process_frame
	while _opening_on:
		await get_tree().process_frame
	if SAVE_NOTES.has(wallet.load_note):
		await get_tree().create_timer(6.0).timeout  # after the save's note, not over it
	hud.show_note(Lang.pick("GRA ZAMKNĘŁA SIĘ SAMA", "THE GAME CLOSED BY ITSELF"),
			Lang.pick("Tak skończyła się ostatnia sesja. Ustawienia → Ogólne → RAPORT kopiuje, co się stało.",
			"That is how the last session ended. Settings → General → REPORT copies what happened."),
			SAVE_NOTE_COLOUR, Messages.ALERT)
	print("trap: the player was told the last session closed by itself")


## `back`: Settings' BRING BACK THE PREVIOUS GAME instead (wallet.gd): the scene loads again on that save, its title offering CONTINUE.
func _on_new_game(back := false) -> void:
	var zl_before_reset := wallet.zl
	if not (wallet.restore_previous() if back else wallet.start_over()):
		if title != null: title.new_game_failed()
		elif hud != null:
			hud.settings_panel.new_game_failed(back)
		return
	_remember_on = false
	if play_stats != null: play_stats.pause(zl_before_reset)
	_keep.paused(self)
	_new_game_pending = not back
	_pause.release_all()  # the scene reloads: nothing of this one keeps the next paused
	get_tree().call_deferred("reload_current_scene")


func _on_title_dismissed() -> void:
	if _title_from_boot:
		# The verify step `boot-run` waits for this line: the boot scene's title lasted to here.
		print("boot: the boot scene's title stayed up until the game began")
		_title_from_boot = false
	_pause.release(PauseReasons.TITLE)
	hud.visible = not flags.hide_hud
	dialogue.host_on = true
	title = null
	radio.now_playing()
	_radio_greeting()
	_save_note()
	_crash_note()
	if flags.cinematic_flyin:
		_fly_in()
	if first10 != null and not _opening_on: first10.begin()
	play_stats.begin(false, _opening_on)


## The opening flyover (docs/design/opening-flyover.md): the first launch's camera flight over
## Plac Defilad down to the car, in place of the short fly-in. Due when the guide runs in a normal
## launch (a fresh save), or forced by --cinematic=opening. While it plays the HUD is hidden and
## the guide's clock waits; both start when it ends (done or skipped by a tap).
var _opening_on := false
var _opening_audio: Node

func _opening_due() -> bool:
	if flags._flag_cinematic == "opening":
		return true
	return flags.cinematic_flyin and not flying and flags._flag_cinematic == "" and first10 != null and first10.opening


## Camera loop: the fly-in from over the city down to the car (camera_shots.gd), or the opening
## flyover on a first launch.
func _fly_in() -> void:
	if flags._flag_cinematic == "event":
		_event_take()
		return
	var vehicle: Node3D = heli if flying else car
	# First scene items 6-7: the start's trams where the first frame wants them when the camera lands.
	_first_scene_trams(CameraShots.OPEN_TIME if _opening_due() else CameraShots.FLY_TIME)
	if _opening_due():
		_opening_on = true
		hud.visible = false
		moments.ended.connect(_on_opening_ended, CONNECT_ONE_SHOT)
		_opening_audio = OpeningAudio.new()
		_opening_audio.sounds = sfx
		add_child(_opening_audio)
		_opening_audio.start(radio)
		# The morning (F, 2026-11-16): the city wakes up while the camera flies in. It loaded in the
		# Day look under the title (the shadows' pipelines are warm); the night comes at the tap.
		# F, 2026-11-20: it stays, and ends on the game clock's 11:00 (no jump to 14:00 after it).
		tod.wake(CameraShots.OPEN_TIME)
		print("opening: the first launch's flyover over Plac Defilad (%.0f s)" % CameraShots.OPEN_TIME)
		moments.opening(vehicle.global_position, cam_yaw, camera_pitch,
				PackedStringArray(["Śródmieście · Plac Defilad", "the centre of Warsaw"]))
		return
	var ahead := -vehicle.global_transform.basis.z
	moments.fly_in(vehicle.global_position, ahead, cam_yaw, camera_pitch, _view_size)


## --cinematic=event: the 15 s take of 11 listopada (camera_shots.gd EVENT_KEYS, event_day.gd's
## scene_t). No HUD, no car; the camera and the script run on one clock.
func _event_take() -> void:
	hud.visible = false
	car.visible = false
	if event_day != null:
		event_day.scene_t = 0.0
	var last := [Vector3(INF, 0.0, 0.0)]
	var tick := func(t: float, focus: Vector3) -> void:
		if event_day != null:
			event_day.scene_t = t
		cam_focus = focus
		# The sectors under the camera, at once when it has moved on (a capture, not a phone run: a
		# stall costs a frame of the movie, not a hitch).
		if streamer != null and focus.distance_to(last[0]) > 120.0:
			last[0] = focus
			streamer.finish_view(focus, cam)
	var ground := func(x: float, z: float) -> float: return map.ground_height(x, z)
	moments.event(ground, tick, PackedStringArray(["11 LISTOPADA", "Around Warsaw · za darmo"]), flags.event_t)


func _on_opening_ended(_what: String) -> void:
	_opening_on = false
	print("opening: ended (%s)" % _what)
	CameraShots.drop_opening(streamer)  # hunt B-22: a skip no longer keeps the flight's sectors wanted
	tod.end_wake()  # a skip: the day comes in over a second
	if _opening_audio != null:
		_opening_audio.flight_ended()
	hud.visible = not flags.hide_hud
	if first10 != null: first10.begin()
	play_stats.opening_ended()


## Camera loop: the car was put somewhere else (a tow): the view goes there at once, and a
## following camera turns behind it at once (not while Point's finger is down: the held direction
## would turn with it).
func _cut_camera() -> void:
	cam_focus = car.global_position
	fcam.reset_lead()
	if follow and not controls.held:
		cam_yaw = rad_to_deg(car.rotation.y)
		cam_yaw_target = cam_yaw
		fcam.stop_turning()


## Camera loop: any touch, click, key or pad button skips a cinematic moment.
func _input(event: InputEvent) -> void:
	_note_pad(event)
	if moments == null or not moments.playing():
		return
	var go := false
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventJoypadButton:
		go = event.is_pressed()
	elif event is InputEventKey:
		go = event.is_pressed() and not event.is_echo()
	if go:
		moments.skip()
		get_viewport().set_input_as_handled()  # the skipping tap or key is not also a press (A / M reached call_now, hunt 14 Dec C03)


func _scene_stats() -> String:
	var vertices := 0
	var instances := 0
	for c in _city_nodes():  # loop 3c: the map's own nodes and the loaded sectors'
		if c is MeshInstance3D and c.mesh.get_surface_count() > 0:
			vertices += c.mesh.surface_get_array_len(0)
		elif c is MultiMeshInstance3D:
			instances += c.multimesh.instance_count
			var m: Mesh = c.multimesh.mesh
			var per := 0
			for surface in m.get_surface_count():
				# Hunt B-23: an ArrayMesh's count, not its arrays fetched back from the GPU (a primitive is small).
				per += (m as ArrayMesh).surface_get_array_len(surface) if m is ArrayMesh else (m.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			vertices += c.multimesh.instance_count * per
	return "%d vertices, %d instances" % [vertices, instances]


func _loading_card() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 10
	var bg := ColorRect.new()
	bg.color = Color("#a8cde6")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var label := Label.new()
	label.text = Title.WORDMARK + "\nbudujemy miasto…\nbuilding the city…"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Loop 2e: in points like the HUD (screen_points.gd), Polish above English.
	var pt: float = ScreenPoints.measure(get_viewport().get_visible_rect().size)["pt"]
	label.add_theme_font_size_override("font_size", roundi(20.0 * pt))
	label.add_theme_color_override("font_color", Color("#fbf7ee"))
	label.add_theme_color_override("font_outline_color", Color("#2a2622"))
	label.add_theme_constant_override("outline_size", roundi(4.0 * pt))
	layer.add_child(label)
	add_child(layer)
	return layer


func _build_world() -> void:
	view = SubViewportContainer.new()
	view.stretch = true
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	# The loading bar: the 3D view isn't drawn under the title until the build is done (the frames
	# the build yields then cost only the title's draw).
	view.visible = title == null
	add_child(view)
	sv = SubViewport.new()
	# Experimental's extras restore this on the other levels (_apply_experimental).
	_sv_aniso = sv.anisotropic_filtering_level
	# Launch time PR 1 (2026-12-20): the level's final MSAA and sun filter before the warm-up draws,
	# so the pipelines it compiles are the ones the city uses (tiers.gd apply_render_extras).
	Tiers.apply_render_extras(sv, quality, _sv_aniso)
	sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	sv.physics_object_picking = false
	# The sound's listener (sfx.gd) lives in this viewport's 3D world.
	sv.audio_listener_enable_3d = true
	view.add_child(sv)
	_warm_under_title(title != null)  # the first-launch freeze: the city's shaders compile during the build

	var world := Node3D.new()
	sv.add_child(world)
	_add_environment(world)

	building_mat = ShaderMaterial.new()
	GpuQuirks.give_building(building_mat)  # Adreno 6xx: its lite copy (gpu_quirks.gd)
	if flags.solo_site != "" and flags.solo_look != "lit":
		building_mat.shader = load("res://shaders/solo.gdshader")
		building_mat.set_shader_parameter("look", 1 if flags.solo_look == "sil" else 0)
	var flat_mat := ShaderMaterial.new()
	flat_mat.shader = GpuQuirks.ground_shader()
	flat_mat.set_shader_parameter("debug_ao", flags.debug_ao)
	flat_mat.set_shader_parameter("ao_strength", 0.0 if flags.no_ao else 1.0)

	var data: Dictionary
	# Loop 3c: the city in 512 m sectors, streamed round the camera (sector_streamer.gd): the
	# exported game (and --prebuilt) loads the sectors tools/bake_city.gd built on the Mac, the
	# editor builds them from their files. --monolithic builds the whole city at once from
	# centrum.json, as before loop 3c (the pixel diff's reference; city.scn is gone).
	_load_ms = [Time.get_ticks_msec()]
	_build_soft_things(world)
	world.add_child(wet_streaks)  # ADR-0036: before the city opens, so the first sectors join it
	if not flags.monolithic:
		data = _open_streamed_city(world, flat_mat)
		flat_mat = map.flat_material
		if flags._flag_no_map_edge:
			var edge := map.get_node_or_null("MapEdge")
			if edge != null:
				edge.free()
		if flags._flag_no_edge_roadworks:
			var works := map.get_node_or_null("EdgeRoadworks")
			if works != null:
				works.free()
	else:
		map = MapBuilder.new()
		if flags.season == "summer":
			map.season = "summer"  # the runtime proxies' leaf colours (dev_flags --season)
		world.add_child(map)
		data = map.build(MAP_PATH, building_mat, flat_mat)
		map.open_maps_whole()  # loop 3d-2b: every sector's map slices on the GPU at once
		_add_sector_lists(map)  # the whole city's soft lines, panels and lamp heads
		if harness != null: harness._place_start(map, data)  # a no-op outside a place pass (dev_harness guards)
	if harness != null: harness._build_furniture_specimen(world)  # --furniture= only (dev_harness.gd)
	await _load_mark(0.1)
	_ctx.world = world
	_ctx.data = data

	for a in data["areas"]:
		if a["k"] == "water":
			var ring := PackedVector2Array()
			var flat: Array = a["p"]
			for k in range(0, flat.size() - 1, 2):
				ring.append(Vector2(flat[k], flat[k + 1]))
			if absf(MapBuilder._ring_area(ring)) >= 20000.0:
				_rivers.append(ring)
	ped_zones = PedZones.new(data.get("ped_zones", []))
	car = Car.new()
	car.ground_height = map.drive_height
	# H1: „Charakter jazdy" and Realnie from the settings (--handling= cruise/sport/grounded for a run).
	car.set_character(settings.character, settings.handling == 1)
	if flags._flag_handling >= 0:
		car.set_handling(flags._flag_handling)
	car.collide = _collide_preset()
	car.lane_assist = settings.lane_assist if flags._flag_lane < 0 else flags._flag_lane == 1
	world.add_child(car)
	_xray = TunnelXray.new()
	world.add_child(_xray)
	_xray.setup(car)
	await LoadYield.tick("car and x-ray")
	car.stuck.connect(_on_car_stuck)
	car.jammed.connect(_on_car_stuck)  # G17: 8 s among traffic cars
	car.water_at = map.in_water
	car.kerb_feel = map.kerb_feel  # loop 3b-2: kerbs, islands and medians the car feels
	car.splashed.connect(_on_car_splashed)
	var spawn: Dictionary = data["spawn"]
	car.global_position = Vector3(spawn["x"], 0.0, spawn["z"])
	car.rotation.y = spawn["yaw"]
	_spawn = Transform3D(Basis(Vector3.UP, spawn["yaw"]), Vector3(spawn["x"], map.ground_height(spawn["x"], spawn["z"]), spawn["z"]))
	if start_at != Vector3.INF:
		car.global_position = Vector3(start_at.x, _start_height(), start_at.z)
	if start_heading != INF:
		car.rotation.y = -deg_to_rad(start_heading)
	cam_focus = car.global_position

	var skids := Skids.new()
	skids.car = car
	skids.ground_height = func(x: float, z: float) -> float: return map.drive_height(x, z, car.global_position.y)
	skids.material_override = flat_mat
	world.add_child(skids)
	splash = Splash.new()
	world.add_child(splash)
	crash_fx = CrashFx.new()
	world.add_child(crash_fx)
	money_pop = MoneyPop.new()
	money_pop.anchor = func() -> Vector3: return _vehicle_position()
	world.add_child(money_pop)
	car.collision_feedback.connect(_on_collision_feedback)
	car.scraped.connect(func(at: Vector3, normal: Vector3, speed: float) -> void:
		crash_fx.scrape(at, normal, car.vel, speed, car.global_position.y))

	heli = Heli.new()
	heli.ground_height = map.ground_height
	heli.top_height = map.top_height
	heli.tallest_near = map.tallest_near
	heli.set_map(map)  # map north: the L-shaped outline, not the bounding box
	world.add_child(heli)
	heli.landed.connect(_on_heli_landed)

	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = base_size
	cam.near = 1.0
	cam.far = 1400.0
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(cam)
	_add_post_pass()
	# After the post pass's quad (the camera's first child, --exp=nopost hides it).
	_view_size = base_size
	moments = CameraShots.new()
	add_child(moments)
	moments.setup(cam, world)
	await LoadYield.tick("camera shots")

	tod = TimeOfDay.new()
	add_child(tod)
	if flags.live_clock != "":
		tod.clock_start = TimeOfDay.warsaw_to_utc(flags.live_clock, flags.live_date)
	tod.grade = flags.grade if flags.grade != "" else Grades.SETTING[settings.grade]
	tod.setup(env, sun, post_mat, flags.sun_pitch)
	if title != null:  # the warm-up may start: the camera, the level's light and the launch's hour are right (ADR-0028)
		tod.warm(quality, flags)
		_update_camera(1.0)
		LoadYield.warm_start(sv)
	await LoadYield.tick("time of day")
	tod.lights_switched.connect(_show_night_nodes)
	weather = Weather.new()
	weather.tod = tod
	weather.post = post_mat
	add_child(weather)

	hud = Hud.new()
	# Loop 2a: the HUD (and the settings panel in it) works while the game is paused.
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud)
	await LoadYield.tick("hud")
	hud.set_scheme(controls.scheme)
	hud.set_arrows_layout((flags._flag_pads if flags._flag_pads >= 0 else settings.pads) == Settings.PADS_ARROWS)  # F 2026-11-13
	hud.set_left_handed(Access.left_handed)  # accessibility (2026-11-01)
	hud.set_touch_off(flags.no_touch)  # desktop: --no-touch
	hud.settings_pressed.connect(_open_settings.bind(true))  # screens v3: the pause screen first
	hud.context_pressed.connect(_on_context_pressed)  # the stuck offer's tow (2026-11-03)
	_stuck_offer = StuckOffer.new(hud)  # PT-60: the offer and its button (stuck_offer.gd)
	hud.settings_panel.changed.connect(_on_setting)
	hud.steer_picked.connect(_on_setting)  # the lesson's ARROWS / SLIDER pictures
	hud.settings_panel.closed.connect(_close_settings)
	hud.map_pressed.connect(_open_full_map)  # F's asks: a tap on the minimap
	phone = Phone.new(self)  # F 2026-11-26: the phone with jobs (phone.gd wires the TELEFON chip)
	phone.wire(hud)
	# Loop 2e: TIME, VHS, RAIN, STYLE, CAM, QUALITY and the rotate and zoom buttons left the
	# driving screen (Settings has them; the keys stay; zoom is a pinch, a twist turns a fixed
	# camera).
	hud.radio_pressed.connect(radio.next)
	hud.radio_skip_pressed.connect(radio.next_track)
	hud.perf_gesture.connect(func(): _set_perf(not show_perf); settings.perf = show_perf; settings.save())
	radio.station_changed.connect(_on_station_changed)
	# Beta radio: the next key beside RADIO while the station has another song.
	radio.track_changed.connect(func(_i: Dictionary, _t: Dictionary, _n: bool): hud.set_radio_skip(radio.can_skip()))
	radio.track_unlocked.connect(func(_n: int, _t: Dictionary, _w: String): hud.set_radio_skip(radio.can_skip()))
	_on_station_changed(radio.station, radio.stations[radio.station] if radio.station >= 0 else {})
	radio.connect_hud(hud)
	hud.set_radio_name(radio.label())
	hud.visible = not flags.hide_hud and title == null  # the loading bar: not over the title between the build's steps
	hud.rotate_pressed.connect(func(d: int):
		if not follow:
			_rotate_camera(d))
	hud.pinched.connect(_on_pinch)
	await hud.setup_minimap(data, map.map_outline(), map.outside, not "wholeminimap" in flags._exp)
	hud.bind_map_settings(settings)
	await LoadYield.tick("minimap")
	hud.map_landmarks = map.landmark_info  # the full map's landmark icons (map_icons.gd)
	hud.vehicle_pressed.connect(_toggle_vehicle)
	hud.zoom_pressed.connect(_zoom_view)  # G3: the − and + buttons
	hud.tapped.connect(_on_tap)
	_set_flying(false)

	# The rescue line (missions.gd wires itself), under main.gd. Its setup takes frames (the places of
	# each kind), so it is awaited here; it joins the director last (after the round-up, below).
	missions = _install(Missions.new(), self)
	await missions.setup(map, data, world, hud)
	await LoadYield.tick("missions")
	# Speech bubbles (anyone can talk) and everybody's lines.
	bubbles = Bubbles.new()
	bubbles.pt = hud.pt
	bubbles.kmh = func() -> float: return absf(car.forward_speed) * 3.6
	# Phase 0.2 (docs/GAMEPLAY_PLAN.md): one chatter budget (chatter.gd). Quiet while the car
	# struggles or the stuck offer is up; ambient lines wait while a card is up; a driver's shout
	# at a bump needs a real hit (car.bumped's closing speed); the level is the setting.
	bubbles.struggle = func() -> bool: return not flying and (car.struggling() or hud.pill_shown("unstuck"))
	bubbles.cards_up = hud.cards_up
	bubbles.chatter.level = settings.chatter
	car.bumped.connect(func(_c: Object, speed: float) -> void: bubbles.chatter.hit(speed * 3.6))
	hud.chatter = bubbles.chatter
	# The message director (docs/design/hud-messages.md): a quest with no status card of its own
	# still counts as one (the radio host and the flavour keep quiet, notes and calls wait).
	# M1: the rescue line counts through `_quest_running` (its target), not its two cards, as before it
	# joined the director (the pacer, TD-3, is to settle whether its cards are a quest too).
	hud.local_clock = func() -> Dictionary: return tod.local_clock()
	hud.quest_on = func() -> bool: return activities.focus(_quest_running() or tracking.order_on(quest_pin) or activities.awaited() != null, missions)
	hud.messages.decision_up = func() -> bool: return hud.cards_up() or hud.call_showing()
	bubbles.project = func(p: Vector3) -> Vector2: return eyes.spot(cam, p) * float(view.stretch_shrink)
	hud.add_speech(bubbles)  # above the target pointer, below the panels (PT-10)
	bubbles.process_mode = Node.PROCESS_MODE_PAUSABLE
	dialogue = Dialogue.new()
	smash_feedback.dialogue = dialogue
	dialogue.host_first = flags.host_in
	dialogue.bubbles = bubbles
	dialogue.city_clock = tod.local_clock; dialogue.radio = radio; dialogue.host_context = func() -> int: return Messages.CHASE if hud.messages.new_player_quiet() or hud.host_wait() else hud.context_now(); dialogue.story_heard = func() -> bool: return QuestBook.StoryArc.is_done("tajny", wallet.intro, wallet.jobs)  # KEBAB FM's MLASK lines
	add_child(dialogue)
	radio.station_changed.connect(dialogue.on_station_changed)
	missions.dialogue = dialogue
	missions.heli_open = func() -> bool: return First10.heli_available(wallet, hud.vehicle_shown)
	hud.open_wallet(wallet)
	wallet.changed.connect(hud.set_wallet)
	wallet.changed.connect(func(_zl: int, _respect: int, gained: int) -> void:
		if gained > 0:
			money_pop.pop(gained)
			if sfx != null:
				sfx.coin())
	if flags.pop_flag > 0:
		get_tree().create_timer(2.0).timeout.connect(func() -> void: wallet.pay(flags.pop_flag))
	await _load_mark(0.26)
	if data.has("graph"):
		if graph == null: graph = LaneGraph.new(data["graph"], map, data)
		var kerb := graph.kerb_spot(Vector2(start_at.x, start_at.z), 12.0, Vector2(-sin(car.rotation.y), -cos(car.rotation.y))) if _guided_start else []
		if not kerb.is_empty():  # at spawn: before the traffic, the flyover and the first frame shown
			car.global_position = Vector3(kerb[0].x, map.drive_height(kerb[0].x, kerb[0].y, car.global_position.y), kerb[0].y)
			cam_focus = car.global_position
	promo_heli = PromoMode.make_video_rigs(flags, map, world, self, graph, data)
	if flags.contacts_to != "":
		if harness != null: harness._start_contact_log(data)
	LaneGraph.let_go(data)
	_start_soft_things()
	if flags.collider_view:
		world.add_child((load(COLLIDER_VIEW) as GDScript).new())
	if flags.debug_roads:
		var dr: Node3D = load("res://scripts/debug_roads.gd").new()
		world.add_child(dr)
		dr.setup(map, graph, _vehicle_position, data)
	if not flags.no_traffic and graph != null:
		await _build_life(data, world)
	await _load_mark(0.53)
	if graph != null:
		_build_side_jobs(data, world)
	_build_notebook(data)
	await LoadYield.tick("_build_notebook")
	_build_moments(data, world)
	await LoadYield.tick("_build_moments")
	_build_districts()
	await LoadYield.tick("_build_districts")
	_build_syrenki(world)
	await LoadYield.tick("_build_syrenki")
	_build_cassettes(world)
	await LoadYield.tick("_build_cassettes")
	await _build_places(data, world)
	await LoadYield.tick("_build_places")
	_build_garage(world)
	await LoadYield.tick("_build_garage")
	await _load_mark(0.66)
	# Loop MW-5: a PÓŁNOC FM track opened (a chapter, an egg, --unlock=N): a toast.
	radio.track_unlocked.connect(func(_n: int, track: Dictionary, _why: String) -> void:
		var t := Radio.unlock_toast(String(track["title"]))
		hud.toast(t[0], t[1]))
	if flags.unlock_flag != "" and flags.unlock_flag != "all":
		for n in flags.unlock_flag.split(",", false):
			radio.unlock_track(int(n), "flag")
	if flags.lineup:
		if harness != null: harness._build_lineup(world)
	if flags.start_flying:
		_take_off(Heli.CRUISE)
		if flags._start_alt > 0.0:
			var p := heli.global_position
			heli.place(Vector3(p.x, map.ground_height(p.x, p.z) + flags._start_alt, p.z), heli.rotation.y, flags._start_alt)
	# Loop 2e: no call card at the start (docs/DEMO.md 6.1): calls come in during play.
	if flags.start_mission > 0:
		missions.start(flags.start_mission)
	elif flags.demo or flags.start_race > 0 or flags.start_rival > 0 or flags.trzy_mosty_flag or flags.bench or flags.start_kebab >= 0 or flags.start_sloik >= 0 or flags.free_roam or flags.roundup_flag:
		missions.close()
	else:
		missions.quiet_start(flags.call_in)
	if jobs != null and flags.start_kebab >= 0:
		jobs.courier.force = flags.courier_race  # loop jobs-2
		if flags.courier_v > 0.0:
			jobs.courier.speed = flags.courier_v
			jobs.courier.fixed_speed = true  # loop couriers
		jobs.start_kebab(flags.start_kebab)
		cam_focus = car.global_position
	elif jobs != null and flags.start_sloik >= 0:
		jobs.start_sloik(flags.start_sloik, flags.start_sloik_station)
		cam_focus = car.global_position
	elif rides != null and flags.start_ride >= 0:
		missions.close()  # the request card comes first (rides.gd put the call off itself before M1)
		rides.start_ride(flags.start_ride)  # loop 2d-1
		cam_focus = car.global_position
	if rivals != null and (flags.start_race > 0 or flags.start_rival > 0):
		var i := (maxi(flags.start_race, flags.start_rival) - 1) % Rivals.RIVALS.size()
		rivals.put_ahead(i)
		cam_focus = car.global_position
		if flags.start_race > 0:
			rivals.start_race(i)
		elif flags.autopilot:
			rivals.tail = i
	elif rivals != null and flags.trzy_mosty_flag:
		# Loop 3h slice 3: --trzy-mosty: the final at once from its start (the run is at night).
		if rivals.start_final_now(flags.trzy_mosty_bridge):
			cam_focus = car.global_position

	if flags._water_test_at != Vector2.INF:
		if harness != null: harness._start_water_test()
	if cam_test != "":
		if harness != null: harness._start_cam_test()
	_build_sound(data, world)
	await LoadYield.tick("_build_sound")
	await _load_mark(0.67)
	# Loop 3g-1: the police, on the traffic's lane graph (none with --no-police).
	if traffic != null and not police_opts.get("off", false):
		await _build_police(data, world)
	await _build_crowds(data, world)
	await LoadYield.tick("_build_crowds")
	await _build_city_life(data, world)
	dziki = await Dziki.build(self, data, world)
	await _load_mark(0.85)
	_build_buses(data, world)
	roof_tricks = preload("res://scripts/roof_tricks.gd").new(); world.add_child(roof_tricks); roof_tricks.setup(_build_ctx(), eggs, buses)
	await LoadYield.tick("_build_buses")
	_build_old_tram(world)
	await LoadYield.tick("_build_old_tram")
	_build_campus_cart(world)
	# The activity kit's director: everything that is not in the kit yet answers through this test
	# (no job, ride, card or call; on the ground), and the director adds: no other activity of the
	# kit. Set before the first activity joins, so none asks an empty test while the rest loads
	# (the boat race's pill by the pontoon asks every frame). A run's end starts the message
	# director's quiet time (TD-3).
	_wire_activity_start_gates()
	activities.wallet = wallet  # the chapters' run marks
	activities.finished = hud.messages.finished
	# First hour, step 3: a friend's phone rang (first10.gd: one new friend at a time in the guide).
	activities.rang = func(a: Activity) -> void:
		if not a.pill_call:
			missions.put_off()  # a rescue call nobody took gives its place to the friend's
		if first10 != null and not a.pill_call and not a.is_job:
			first10.friend_rang(a.tag)
	# LEKTI's invites, Mati's calls and the raves' rigs (rave.gd wires itself); none with --no-traffic
	# or --rave=0. Its way into the club's room (`_enter_club`) is main.gd's hook, set after the join,
	# and so is the --rave=club / --rave=patio test start: the room is main.gd's.
	rave = _join(Rave.new(), world) as Rave
	if rave != null:
		rave.enter_club = _enter_club
		if flags.rave_flag in ["club", "patio"]:
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				_enter_club("SMOŁA", "SMOŁA")
				if flags.rave_flag == "patio":
					club.go_patio())
	await LoadYield.tick("rave")
	# Darek's calls, the meets, the raids and the drag (street_meet.gd wires itself); none with
	# --no-traffic or --meet=0.
	meet = _join(StreetMeet.new(), world) as StreetMeet
	await LoadYield.tick("meet")
	# Szymek's call, the start pontoon and the race down the river (boat_race.gd wires itself); none
	# with --boat-race=0. A stop at the pontoon hands the race the controls and leaving hands them back:
	# main.gd's own hooks, connected after the join.
	boat_race = _join(BoatRace.new(), world) as BoatRace
	if boat_race != null:
		boat_race.boarded.connect(_on_boat_boarded)
		boat_race.left_boat.connect(_on_boat_left); boat_race.v2_camera_reset.connect(boat_camera_reset)  # TD-53
	await LoadYield.tick("boat_race")
	# The guided tours, one script (tour.gd: each wires itself from its data file and its flags): Claire's round the
	# Dekalog's places, Wiktor's round the cinemas, Latarnik's rainy night. None with --dekalog=0 / --kino-tour=0.
	dekalog_tour = _join(Tour.new("dekalog"), world) as Tour
	kino_tour = _join(Tour.new("kino"), world) as Tour
	_join(Tour.new("night"), world)
	await LoadYield.tick("tours")
	# Stas's spot at Browary, his call, the pickup and the entrance (shisha.gd wires itself); none with --no-traffic
	# or --shisha=0. Its way into the lounge's room (`_enter_lounge`) is main.gd's hook, set after the
	# join, and so are the --shisha-lounge / --shisha-terrace test starts: the room is main.gd's. The
	# lounge plays itself in a test run that arrives at it by itself.
	shisha = _join(load("res://scripts/shisha.gd").new(), world)
	if shisha != null:
		var self_played := flags.shisha_flag == "arrive" or flags.autopilot
		shisha.enter_lounge = _enter_lounge if not self_played else func(v: Dictionary) -> void: _enter_lounge(v, true)
		if flags.shisha_flag in ["lounge", "terrace"]:
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				shisha.meet()
				shisha.skip_inside()
				_enter_lounge({"flavour": "master", "strength": 5, "name": ["Hodl", "Hodl"]}, true)
				lounge.auto_how = "terrace" if flags.shisha_flag == "terrace" else "smoke")
	await LoadYield.tick("shisha")
	# Bartek's call and the stranded TESŁO cars (none with --no-traffic or --ev=0); it may start from the air.
	ev_tow = _join(EvTow.new(), self, _ev_free) as EvTow
	# `load`, not `preload`, for most activities (TD-55): main.gd's own preloads are all parsed before map_builder.gd's
	# chain compiles, and those trees together are the launch's memory peak (check_load_memory.gd).
	for flown: GDScript in [load("res://scripts/striker_lift.gd"), load("res://scripts/cow_lift.gd"), load("res://scripts/speaker_lift.gd")]: (func(a: Activity) -> void: _join(a, self, _ev_free.bind(a))).call(flown.new())  # flown from the air too
	await LoadYield.tick("ev_tow")
	drift = venues.join("stadium", _join(DriftEvent.new(), world, func() -> bool: return _free_block(true, true) == ""), "car") as DriftStadium  # Darek's call; DEV asks in
	chairs = venues.join("chairs", _join(load("res://scripts/chair_race.gd").new(), world), "foot")  # the office-chair race's grey box (DEV, --chairs=gp)
	venues.join("river", _join(load("res://scripts/river_race.gd").new(), world), "boat")  # DEV; loaded here, so the launch peak stays as it was
	for v: Script in [load("res://scripts/vipkac_shop.gd"), load("res://scripts/vipkac_drop.gd"), load("res://scripts/closed_race.gd"), load("res://scripts/rally.gd"), load("res://scripts/wedding.gd"), load("res://scripts/bus_tour.gd"), load("res://scripts/boar_rush.gd"), load("res://scripts/toilet_run.gd"), load("res://scripts/taken_way.gd")]: _join(v.new(), world)  # Vipkac's two questlines on Bracka; the closed-city race (DEV, --closed-race=go); the sightseeing bus
	_build_stories(world)
	_join(MirekCall.new(garage), world)  # A restored invitation needs the garage's story gate.
	await LoadYield.tick("_build_stories")
	# The night groups' calls and their crawls (bar_crawl.gd wires itself); none with --no-traffic or --crawl=0.
	crawl = _join(load("res://scripts/bar_crawl.gd").new(), world)
	# The pub's door is open any time (no quest): its own test, not the offers' `_free_block` (the guide,
	# the quiet time after a finish); only a title, the bench or a card up keeps the pill away.
	tapczan = _join(Tapczan.new(), world, func() -> bool: return title == null and not _phone_bench and not hud.cards_up()) as Tapczan
	await LoadYield.tick("crawl")
	await _build_storefronts(data, world)  # the Leżak round-up joins the director here
	await LoadYield.tick("_build_storefronts")
	# M1: the rescue line joins the director last (after the round-up above), so the M and K keys,
	# the arrow and the stop assist ask every other activity first, as they did before it joined; the
	# other activities' runs hold or restart its calls through the director (activity.gd
	# `rescue_calls`). Its own test for the world: none (its calls have their own holds, `_held`, and
	# ring in the air too); the kit's rule, one at a time, is what M and the HELI list ask (`free_now`).
	_add(missions, func() -> bool: return true)
	_build_packs(data, world)
	await LoadYield.tick("_build_packs")
	_build_fans(data, world)
	await LoadYield.tick("_build_fans")
	_build_event_day(data, world)
	await LoadYield.tick("_build_event_day")
	_build_loud_cars(world)
	await LoadYield.tick("_build_loud_cars")
	_build_crazy_drivers(world)
	await LoadYield.tick("_build_crazy_drivers")
	_build_wellness(world)
	await LoadYield.tick("_build_wellness")
	_build_first10()
	_build_crash_scenes()
	await LoadYield.tick("_build_crash_scenes")
	_build_play_stats()
	await _load_mark(0.99)
	_set_quality(quality_choice)
	get_tree().root.size_changed.connect(_apply_style)
	_apply_style()
	_show_night_nodes(false)
	tod.start(flags)
	if flags.solo_site != "" and flags.solo_look != "lit":
		tod.plain_background = Color("#f0f0f0") if flags.solo_look == "sil" else Color("#8a8f96")
		tod.refresh()
	# Loop MW-5: PÓŁNOC FM reads the game clock; the radio follows it until the player picks.
	radio.clock = func() -> Array:
		var c := tod.local_clock()
		return [TimeOfDay.NAMES[tod.mode], c["hour"]]
	radio.check_air(true)
	weather.xmas_changed.connect(map.show_xmas)  # the Christmas set stands or is gone, colliders and all
	weather.setup(flags, settings, activities.busy)  # the saved mode, random showers (weather.gd)
	if harness != null: harness._place_environment()  # the same
	_set_perf(show_perf)
	# Camera loop: a following camera starts behind the vehicle (it used to start on the 45°
	# diagonal and, in Classic, swung ~155° round at up to 182°/s as soon as the car moved).
	# Screenshots, the bench and the probe keep the 45° start: their views are the reference
	# pictures (tools/shots.sh) and the performance budgets' (--cinematic screenshots start as a
	# normal launch does).
	if follow and not flags._flag_yaw and (shots.is_empty() or flags._flag_cinematic != "") and not flags.bench and not flags.probe:
		var start_yaw := rad_to_deg((heli if flying else car).rotation.y)
		cam_yaw = start_yaw
		cam_yaw_target = start_yaw
	fcam.reset_lead()
	_update_camera(1.0)
	if harness != null: harness._build_traffic_lamps()  # tests --traffic-lamps itself
	if flags.cinematic_flyin and title == null and cam_test == "":
		_fly_in()
	# Loop 2a: the frame count and screenshots go on while the game is paused (settings).
	get_tree().process_frame.connect(_paused_frame)
	if flags.hold_stick != Vector2.INF:
		var screen := get_viewport().get_visible_rect().size
		hud.hold_stick(Vector2(screen.x * 0.17, screen.y * 0.7), flags.hold_stick)
	if flags.hold_pedal != "":
		hud.hold_pedal(flags.hold_pedal)
	if flags.open_settings_at_start:
		hud.settings_panel.set_page(flags.settings_tab)
		if hud.settings_panel.page() == "notebook":
			hud.settings_panel.show_notebook(flags.notebook_open)
		_open_settings.call_deferred()
	elif flags.open_map_at_start:
		_open_full_map.call_deferred()
	if flags.map_jump != Vector2.INF:
		var why := _teleport_refusal()
		print("teleport: --map-jump refusal: %s" % ("none" if why.is_empty() else why[1]))
		_teleport_from_map.call_deferred(flags.map_jump)
	if flags.teleport_test:
		if harness != null: harness._teleport_test.call_deferred()
	_stats = _make_stats()
	# Loop 3g-1: the police's script time among the bench's lines.
	if police != null:
		_stats.systems["police"] = [police, "spent_usec", true]
	_stats.hook(get_tree())
	# Loop G1, --stress=wait:N: after bench.gd's own frame_pre_draw, so it counts as "draw".
	_stress_t0 = Time.get_ticks_msec()
	if flags._stress_kind == "wait":
		RenderingServer.frame_pre_draw.connect(_stress_wait)
	_apply_experiments()
	_apply_fps()
	await _load_mark(1.0)
	if title != null:
		print("loading bar: the build's steps %s ms" % [_load_ms.slice(1)])
	_bench_t0 = Time.get_ticks_msec()
	if flags.bench or flags.probe:
		# The macOS driver may keep vsync on anyway (the frame rate then tops out at
		# the display's refresh), so the bench also prints what the scripts cost and
		# the GPU and render-thread time of the 3D view.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		RenderingServer.viewport_set_measure_render_time(sv.get_viewport_rid(), true)
		if flags.probe:
			_bench_settle = 240


## Traffic, trams, pedestrians and the rivals, all on the lane graph baked into
## the map data; the speech bubbles live in the HUD.
func _build_life(data: Dictionary, world: Node3D) -> void:
	var t0 := Time.get_ticks_msec()
	traffic = Traffic.new()
	traffic.race_debug = flags.race_debug
	traffic.town_manners = Traffic.TOWN_MANNERS or flags.town_manners
	traffic.collide = _collide_preset()
	traffic.count_overlaps = flags._traffic_overlaps
	traffic.spawning = flags.traffic_lamps == ""
	world.add_child(traffic)
	await traffic.setup(graph, map, cam, data)
	if harness != null: harness.seed_street_traffic(traffic)
	await LoadYield.tick("traffic.setup")
	traffic.player_pos = car.global_position
	traffic.bind_player_contacts(car)
	trams = Trams.new()
	world.add_child(trams)
	await PromoMode.setup_trams(flags, trams, graph, map, data)
	await LoadYield.tick("trams.setup")
	trams.traffic = traffic
	traffic.trams = trams
	_first_scene_trams()
	PromoMode.traffic_on_cue(flags, get_tree(), trams, traffic, graph)  # --promo-at (videos)
	trains = Trains.new()
	trains.heavy = _collide_preset() == Car.CollideRules.MID2
	world.add_child(trains)
	trains.setup(map, data)
	await LoadYield.tick("trains.setup")
	# The railway audit (2026-11-07): the trains' rumble, horn and platform gong.
	trains.sfx = sfx
	if flags.train_at != Vector2.INF:
		trains.place_near(flags.train_at, flags.train_kind)
	walkers = Pedestrians.new()
	walkers.weather = weather
	world.add_child(walkers)
	await walkers.setup(map, cam, traffic, data, Exposure.place_owner_seed(1611, 11))
	await LoadYield.tick("walkers.setup")
	if flags.solo_site != "":
		walkers.visible = false  # a landmark alone (--solo): no people either
	# First scene item 6: busier pavements on Marszałkowska by the start.
	var busy := walkers.set_busy(Crowds.FirstScene.FRAME_O, Crowds.FirstScene.FRAME_S, Crowds.FirstScene.FRAME_T,
			Crowds.FirstScene.BUSY_BANDS, FIRST_SCENE)  # the frame's numbers: the place script's own consts (no hook)
	print("first scene: %d busy pavement points" % busy)
	# F's LIM photos (2026-11-06): the pavement under Centrum LIM's arcade and the Dworzec Centralny
	# tram stop in front of it, busy at every hour.
	busy = walkers.add_busy(LIM_BUSY_O, LIM_BUSY_S, LIM_BUSY_T, LIM_BUSY_BANDS, LIM_BUSY_BOX)
	print("centrum lim: %d busy pavement points" % busy)
	# F (2026-11-21, teaser 4: "more pedestrians waiting and walking"): the pavements round Rondo
	# de Gaulle'a, the palm's footways and crossings, busy too.
	busy = walkers.add_busy(GAULLE_BUSY_O, Vector2(1, 0), Vector2(0, 1), GAULLE_BUSY_BANDS, GAULLE_BUSY_BOX)
	print("rondo de gaulle: %d busy pavement points" % busy)
	traffic.bumped_driver.connect(dialogue.on_driver_bumped)
	traffic.blocked_by_player.connect(dialogue.on_driver_blocked)
	# The street racers (rivals.gd wires itself; its setup reads the map data), under main.gd. The
	# director keeps one activity of the kit at a time; the race's own tests for the air, the rescue
	# and the cards stay in rivals.gd (`world_free` would refuse the guide's first race).
	rivals = _join(Rivals.new(), self, func() -> bool: return true) as Rivals
	if rivals != null: rivals.waiting.connect(func() -> void: _drop_food_pickup(false, true); quest_pin = rivals.ring_pin())
	rivals.chase_on = func() -> bool: return police != null and not police.calm()
	await LoadYield.tick("rivals.setup")
	print("living city: %d lanes, %d trams in %d ms" % [graph.lane_count, trams.trams.size(), Time.get_ticks_msec() - t0])
	if flags.bench:
		_clear_bench_result()
		var p := Vector2(car.global_position.x, car.global_position.z)
		var hit := graph.snap(p, 60.0, Vector2(-sin(car.rotation.y), -cos(car.rotation.y)), true)
		if not hit.is_empty():
			_bench_ghost = traffic.add_ghost(hit[0], hit[1], hit[2])


## The place scripts (places.gd, table in `Places.TABLE`): the first scene's props, the Patelnia,
## Tamka ... built in one step on both city paths, their dressing merged into one mesh per map
## sector. A place's hooks and flags stay in its own script; a new place is a script and a table row.
func _build_places(data: Dictionary, world: Node3D) -> void:
	var places := Places.new()
	places.name = "Places"
	world.add_child(places)
	var vehicle_now := func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	var ctx := {
		"data": data, "dialogue": dialogue,
		"clock": tod.local_clock,
		"focus": func() -> Vector3: return cam_focus,
		"vehicle": vehicle_now, "parked": soft_things.add_parked,
		"logs": {"tamka": flags.tamka_log, "front_study": flags.front_study}, "weather": weather, "life": flags.life_flag > 0, "film_cast": flags.film_cast,
	}
	await places.build(map, ctx, flags.solo_site)


## First scene (docs/design/first-scene.md item 6): a start on Marszałkowska between
## Świętokrzyska and the Eastern Wall's stores puts a tram in the first frame: one northbound
## rolling up from behind the car (it passes in the first seconds), one southbound coming down
## the street ahead. They are two of the city's trams, taken from where they were.
## 2026-11-02 (items 6-7): placed again when play begins (the title's tap starts the fly-in or the
## opening flyover, a camera cut), `lead` seconds earlier along their rails, so they are where the
## first frame wants them when the camera reaches the car, not long gone while the title was up;
## the first of them to pass the car rings its bell (trams.gd greet).
const FIRST_SCENE := Rect2(-1080.0, -160.0, 200.0, 420.0)
## F's LIM photos (2026-11-06): Centrum LIM's street face (its west corner, along it eastwards,
## out towards Aleje Jerozolimskie) and the busy bands [s0, s1, t0, t1] in that frame: the arcade
## and the pavement, then the Dworzec Centralny tram platforms; the box where the boost applies.
const LIM_BUSY_O := Vector2(-1427.8, 702.2)
const LIM_BUSY_S := Vector2(0.946, -0.325)
const LIM_BUSY_T := Vector2(-0.325, -0.946)
const LIM_BUSY_BANDS := [[-15.0, 160.0, -7.0, 14.0], [-45.0, 70.0, 14.0, 45.0]]
const LIM_BUSY_BOX := Rect2(-1480.0, 600.0, 230.0, 130.0)
const GAULLE_BUSY_O := Vector2(-213.9, 238.5)
## Not the Party House's terrace and drums (F 2026-11-21: a walker went up its wall): the band
## stops 30 m east of the palm north of z +30.
const GAULLE_BUSY_BANDS := [[-80.0, 80.0, -80.0, 30.0], [-80.0, 50.0, 30.0, 80.0]]
const GAULLE_BUSY_BOX := Rect2(-310.0, 150.0, 200.0, 190.0)
const MARSZALKOWSKA_NORTH := Vector2(-0.349, -0.937)
const FIRST_UP_V := 7.0
const FIRST_DOWN_V := 8.0
## How long the first seconds' bell may wait for a tram to pass the car, after the camera lands.
const FIRST_BELL_S := 20.0
func _first_scene_trams(lead := 0.0) -> void:
	var at := Vector2(car.global_position.x, car.global_position.z)
	if flying or not FIRST_SCENE.has_point(at) or trams == null or trams.trams.size() < 2:
		return
	var up_ok := trams.place_near(trams.trams[0], at, -18.0 - FIRST_UP_V * lead, MARSZALKOWSKA_NORTH, FIRST_UP_V)
	var down_ok := trams.place_near(trams.trams[1], at + MARSZALKOWSKA_NORTH * (110.0 + FIRST_DOWN_V * lead), 0.0,
			-MARSZALKOWSKA_NORTH, FIRST_DOWN_V)
	var greet: Array[Trams.Tram] = []
	if up_ok:
		greet.append(trams.trams[0])
	if down_ok:
		greet.append(trams.trams[1])
	trams.greet(greet, lead + FIRST_BELL_S)
	print("first scene: trams up %s, down %s, %.1f s ahead of the first frame" % [up_ok, down_ok, lead])


## v0.9: the sound (sfx.gd), fed by the car's knocks, the trams' bells, the drivers'
## horns, the pigeons and the jars.
func _build_sound(data: Dictionary, world: Node3D) -> void:
	sfx = Sfx.new()
	smash_feedback.sfx = sfx
	sfx.car = car
	sfx.heli = heli
	sfx.tod = tod
	sfx.weather = weather
	sfx.radio = radio
	sfx.square_box = FIRST_SCENE  # first scene item 7: the square's talk at the start
	world.add_child(sfx)
	sfx.setup(data)
	# G13b: the nitro lights with a whoosh and a short strong buzz.
	car.nitro_started.connect(func() -> void:
		sfx.play_at("nitro_whoosh", car.global_position)
		Access.buzz(90, 0.8))
	if trams != null:
		trams.bell.connect(sfx.tram_bell)
	if traffic != null:
		TrafficManners.wire_sound(traffic, sfx)
	if eggs != null:
		eggs.flushed.connect(sfx.pigeons)
	if zamkowy_life != null:
		zamkowy_life.sfx = sfx  # its flock's wings and the Christmas crowd's cheer
	if jobs != null:
		jobs.jars.connect(sfx.jars)
	# Loop MW-5: the city's sounds at the notebook's places (the clubs, the metro, the bells, the
	# busker, the 02:00 beat), heard by sfx.gd's listener.
	if notes != null and notes.ready_ok:
		city_sounds = CitySounds.new()
		city_sounds.name = "CitySounds"
		city_sounds.log_on = flags.radio_log
		city_sounds.radio = radio
		city_sounds.sfx = sfx
		world.add_child(city_sounds)
		city_sounds.setup(notes.places, func(x: float, z: float) -> float: return map.ground_height(x, z))
		city_sounds.clock = tod.local_clock
		city_sounds.ear = func() -> Vector3: return cam_focus
	traffic_sounds = preload("res://scripts/traffic_sounds.gd").build(world, traffic, trams, func() -> Vector3: return cam_focus)
	if flags.sound_check:
		missions.close()
		sfx.sound_check()


## Auto keeps its trims, including a switch down to manual Low where the governor still runs.
## A held manual choice starts at its own budget.
func _set_quality(choice: int, save_now := true) -> void:
	choice = Tiers.clamp_choice(choice)
	var continuing := _started and (choice == Tiers.LOW or (quality_choice == Tiers.AUTO and choice == Tiers.AUTO))
	var picked := choice != quality_choice
	quality_choice = choice
	if _started and picked and BlockSwap.picked(self, save_now): return
	if quality_choice == Tiers.AUTO and settings.quality != Tiers.AUTO and _started: _keep.rejoin(self)  # code review 13 Dec: back to Auto starts from the saved level
	quality = Tiers.drawn(quality_choice, auto_quality)
	Tiers.level = quality
	Models._set_road_detail(quality >= Tiers.HIGH, traffic, car)  # bodies swap only at a stop (ADR-0042)
	RenderingServer.global_shader_parameter_set("glass_mode", Tiers.glass_mode(quality))
	if settings.quality != quality_choice and _started: _keep.chosen(self, save_now)  # perf thread: saved, Experimental too (quality_keep.gd)
	tod.apply_level(quality)
	if map != null:
		map.set_tree_detail(bool(Tiers.value(quality, "fine_trees", false)), bool(Tiers.value(quality, "tree_limbs", true)))
		governor.props_present = map.has_street_props
		governor.props_loaded = map.has_loaded_street_props
		governor.water_visible = map.water_in_view.bind(cam)
	if building_mat != null: building_mat.set_shader_parameter("clutter", 1.0 if Tiers.value(quality, "house_clutter", true) else 0.0)  # house types 2b
	if map != null and map.panel_material != null: map.panel_material.set_shader_parameter("holes", 1.0 if Tiers.value(quality, "panel_holes", true) else 0.0)
	if crowds != null:
		crowds.amount = _crowd_scale()
		crowds.refresh()
	if packs != null:
		packs.amount = _crowd_scale()
	if fans != null:
		fans.amount = _crowd_scale()
	if event_day != null:
		event_day.amount = _crowd_scale()
	if wellness != null:
		wellness.amount = _crowd_scale()
	if life != null:
		life.amount = float(flags.life_flag) * Tiers.people(quality)
	if tapczan != null and tapczan.tipsy != null:
		tapczan.tipsy.set_level(quality)  # the tipsy drive's screen pass is off at Low (tiers.gd screen_fx)
	_apply_experimental()
	_keep.applied(quality)
	tod.refresh()
	weather.apply_level(quality)
	governor.apply_level(quality, _clock_s(), continuing)
	_apply_fps()  # the level's own cap (Low: 30) on every path: the panel, U, Auto (quality audit 2026-12-04)
	_apply_extras()
	if hud != null:
		_apply_style()


## Experimental's extras (tiers.gd, F 2026-11-10: the beta trailer's capture settings), on the 3D
## image and the sun's shadows; every other level gets the engine's defaults back. The image's
## full resolution is tiers.gd own_scale's (_apply_style).
func _apply_experimental() -> void:
	var on := quality == Tiers.EXPERIMENTAL
	# Launch time PR 1: one owner, which skips the pipeline-clearing filter call when the value is unchanged.
	Tiers.apply_render_extras(sv, quality, _sv_aniso)
	if on:
		print("quality: Max's extras on · %d sun shadow map with soft edges, MSAA 4x, 16x anisotropic, every mesh at full detail, the detailed trees" % int(QUALITY[quality]["shadow_size"]))


## Apply only the extras the level, governor and view still allow.
func _apply_extras() -> void:
	if map != null: map.update_fine(cam.size, governor.street_props(governor.gpu))
	post_mat.set_shader_parameter("reflect_steps", governor.reflection_steps(governor.gpu))
	post_mat.set_shader_parameter("reflect_refine", clampi(int(Tiers.value(quality, "reflect_refine")), 0, 3))
	wet_streaks.set_cap(int(Tiers.value(quality, "streaks", 256)))  # ADR-0036
	var cast: bool = bool(Tiers.value(quality, "small_shadows")) and Governor.SMALL_SHADOWS[governor.gpu] and not _wide
	if int(cast) != _small_cast:
		_small_cast = int(cast)
		get_tree().call_group(MapBuilder.SMALL_CASTERS, "set_cast_shadows_setting",
				GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_apply_traffic()


## Loop 2a: traffic = the level (Settings → Traffic) × the quality's share; the
## pedestrians follow the level more gently (settings.gd PEOPLE). Loop G1: × what the governor's
## CPU level keeps.
func _apply_traffic() -> void:
	governor.cars_active = traffic != null and not flags.traffic_none
	governor.walker_share = float(Settings.PEOPLE[traffic_level]) if walkers != null and flags.people <= 0 else 0.0
	if traffic != null:
		var density := 0.0 if flags.traffic_none else minf(traffic.density_most, float(Settings.TRAFFIC[traffic_level]) * float(Tiers.value(quality, "traffic")) * float(Governor.TRAFFIC[governor.cpu]))
		if not is_equal_approx(traffic.density, density):
			traffic.density = density
	if walkers != null:
		var want_people := flags.people  # --people=N (videos)
		walkers.limit = mini(want_people, Pedestrians.MAX) if want_people > 0 else governor.walker_limit(governor.cpu)


## Loop G1: the governor's clock, seconds since the game started.
func _clock_s() -> float:
	return Time.get_ticks_msec() / 1000.0


## Loop G1: once a frame (in the game loop's own time): the fixed view rule and the governor (fed
## the last frame's time and CPU work from bench.gd), held where it should be.
func _govern() -> void:
	if sv.render_target_update_mode == SubViewport.UPDATE_DISABLED: return  # the city is covered
	var was_wide := _wide
	_wide = flying or cam.size > (WIDE_VIEW * 0.9 if _wide else WIDE_VIEW)
	governor.held = not flags._governor_on or title != null or _opening_on or _phone_bench or ((flags.bench or flags.probe) or QualityKeep.holds_governor(quality_choice, quality)) and flags._flag_governor != 1
	var now := _clock_s()
	governor.wetness = weather.shader_wetness if weather != null else 0.0
	governor.frame(_stats.take_frame_ms(), _stats.last_cpu)
	var line := governor.tick(now, _wide, sun != null and sun.visible and sun.shadow_enabled)
	if was_wide != _wide:
		print("governor: view %s (%.0f m) · %s" % ["wide" if _wide else "back in", cam.size, governor.state()])
	if line != "":
		print("%s · at %.1f s" % [line, now - _stress_t0 / 1000.0])
	if was_wide != _wide or line != "":
		_apply_extras()
	_keep.frame(self, governor.sample_ms * 0.001)
	# With --governor=log the tally's minutes (counted at Auto only, governor.track).
	if governor.minute_line != "":
		if flags._governor_log:
			print("governor %s · at %.1f s" % [governor.minute_line, now - _stress_t0 / 1000.0])
		governor.minute_line = ""
	if flags._governor_log and now >= _governor_log_next:
		_governor_log_next = now + GOVERNOR_LOG_EVERY
		print("governor status: %s · %.1f%% of refreshes missed in the last %.0f s · at %.1f s%s%s%s" % [governor.state(),
				governor.late_share * 100.0, Governor.WINDOW, now - _stress_t0 / 1000.0, " · held" if governor.held else "",
				" · stress on" if _stressing() else "", " · " + governor.tally() if governor.track else ""])


## Loop G1, --stress: inside the load's time window (seconds after the city is up).
func _stressing() -> bool:
	var t := (Time.get_ticks_msec() - _stress_t0) / 1000.0
	return flags._stress_n > 0 and t >= flags._stress_from and t < flags._stress_to


func _busy(n: int) -> void:
	var end := Time.get_ticks_usec() + n * 500
	while Time.get_ticks_usec() < end:
		pass


func _stress_wait() -> void:
	if _stressing():
		_busy(flags._stress_n)


## The performance overlay (P, a three-finger tap, --perf): GPU time needs the
## viewport's render-time measurement on.
func _set_perf(on: bool) -> void:
	show_perf = on
	RenderingServer.viewport_set_measure_render_time(sv.get_viewport_rid(), on or flags.bench or flags.probe or _phone_bench)
	hud.show_perf(on and not _phone_bench)
	_perf_wait = 0.0


## Twice a second (loop 2b; four times before, with a timestamp every frame): fps, frame time
## and the worst frame since the last update, the main thread's split (physics, process, draw;
## bench.gd times them from the engine's frame signals: Godot's own "process" monitor is the
## slowest whole frame of the last second, rendering included), the 3D view's GPU time (not on
## Metal), draw calls by pass (the pixel image's 3D and shadow passes, the 2D one), objects,
## triangles, memory, the image size, time and weather, the frame-rate cap.
func _update_perf(dt: float) -> void:
	_perf_wait -= dt
	if _perf_wait > 0.0:
		return
	_perf_wait = PERF_EVERY
	var live := _stats.take_live()
	var p := _stats.passes()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(sv.get_viewport_rid())
	# Loop 2e: four short lines (11 pt on the phone) so the overlay fits beside the HUD's
	# panels; the time of day and the weather are on screen anyway, memory is in the BENCH card.
	# Loop G1: the last line is the quality, its pixel scale and the governor's levels (objects
	# and the shadow pass's triangles are on the BENCH card).
	var lines := PackedStringArray([
		"%.0f fps · %.1f ms · worst %.1f · cap %s" % [1000.0 / maxf(live["ms"], 0.01), live["ms"], live["worst"], _cap_name()],
		"CPU %.1f + %.1f + %.1f ms · GPU %s · %.0f MB" % [live["process"], live["physics"], live["draw"],
				"%.2f" % gpu if gpu > 0.0 else "n/a", Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0],
		"draws %d = %d + %d + %d · %.2f M tris" % [p["all_draws"], p["main_draws"], p["shadow_draws"], p["canvas_draws"],
				p["all_tris"] / 1e6],
		"%s ×%d · gov %s%s" % [QUALITY[quality]["name"], view.stretch_shrink, governor.state(), " · wide" if _wide else ""],
	])
	hud.set_perf("\n".join(lines))


## Loop 2b: the frame-rate cap: Settings (60 or 30, saved), --fps=N for one run, none for the
## bench and probe flags. On iOS project.godot keeps the display at 60 Hz
## (display/window/ios/allow_high_refresh_rate = false: a ProMotion phone would run at 120 and
## warm up), and 60 is left to it: measured on an iPhone 16 Pro Max, Engine.max_fps = 60 on top
## of it paced worse (7.8 % of frames a little late against 4.6 %); 30 uses Engine.max_fps.
func _apply_fps() -> void:
	var cap: int = settings.fps
	var lv := int(Tiers.value(quality, "cap", 0))  # perf thread: Low runs at 30 (tiers.gd `cap`)
	if lv > 0 and cap > lv: cap = lv
	if flags._flag_fps >= 0:
		cap = flags._flag_fps
	if flags.bench or flags.probe or DisplayServer.get_name() == "headless":
		cap = 0
	_cap = cap
	Engine.max_fps = 0 if cap == 60 and OS.has_feature("ios") else cap
	# Loop G1: a frame is late against the cap's interval (60 fps when uncapped).
	governor.interval_ms = 1000.0 / (cap if cap > 0 else 60)
	governor.reset(_clock_s())


func _cap_name() -> String:
	return "%d fps" % _cap if _cap > 0 else "off"


## The bench's header lines: when, the device, the screen and image, the settings.
func _bench_header(kind: String) -> PackedStringArray:
	var screen := get_viewport().get_visible_rect().size
	var hz := DisplayServer.screen_get_refresh_rate()
	return PackedStringArray([
		"%s bench (loop 2b) · %s · %s" % [Title.WORDMARK, kind, Time.get_datetime_string_from_system(false, true)],
		"device %s · %s %s · %s (%s, %s) · %s" % [OS.get_model_name(), OS.get_name(), OS.get_version(),
				RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_driver_name(),
				RenderingServer.get_current_rendering_method(), OS.get_processor_name()],
		"screen %dx%d @ %.0f Hz · image %dx%d (×%d) · view %.0f m · quality %s · traffic %s · %s · %s · cap %s · %s" % [
				screen.x, screen.y, hz, sv.size.x, sv.size.y, view.stretch_shrink, base_size,
				Tiers.describe(quality_choice, quality, model_name) + (" · gfx %s" % Tiers.overrides if not Tiers.overrides.is_empty() else ""),
				Settings.TRAFFIC_NAMES[traffic_level], TimeOfDay.NAMES[tod.mode], Weather.NAMES[weather.state],
				_cap_name(), Controls.NAMES[controls.scheme]],
		"thermal state: not readable from Godot; a phone that warms up shows it as falling fps per 10 s",
	])


## The performance lane (2026-10-30): a bench starts by removing the last one's result, so a run
## that ends before its card (a crash, a quit) leaves no file and tools/device_run.sh copies none
## (it used to copy whatever an earlier bench had left).
func _clear_bench_result() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://bench_result.txt"))


## Loop 2b: the bench's result also goes to user://bench_result.txt (on the iPhone the app's
## Documents folder), not the save or the settings.
func _write_bench_result(text: String) -> void:
	var f := FileAccess.open("user://bench_result.txt", FileAccess.WRITE)
	if f != null:
		f.store_string(text + "\n")
		f.close()
		print("bench: result written to %s" % ProjectSettings.globalize_path("user://bench_result.txt"))


## Loop G1: the governor's line on the card: its levels, whether it was held for the run (the
## run then measures the quality's own cost), the view rule's state, its changes so far.
func _governor_notes() -> PackedStringArray:
	var how := "held" if governor.held else ("on" if flags._governor_on else "off")
	return PackedStringArray(["governor %s: %s%s, %d changes" % [how, governor.state(), ", wide" if _wide else "",
			governor.changes]])


## Loop G1: loop 2b's late measure (0.5 ms past the interval), in the log only, so a card from
## before G1 compares.
func _print_old_late(r: Dictionary) -> void:
	print("bench: %.1f%% of frames over %.1f ms (the measure before loop G1)" % [r["old_over"],
			r["budget"] + BenchStats.OLD_MARGIN])
	print("bench: %s" % _stats.late_detail(r["budget"]))


## Loop 2b, the BENCH button: the car rides the bench route's ghost driver from the spawn at
## the default view for PHONE_SETTLE + PHONE_SECONDS, at the current settings and frame-rate
## cap; the wallet is put back as it was and not saved (like --nosave), the car where it was.
func _start_phone_bench() -> void:
	if _phone_bench or not _started or title != null or flags.bench or flags.probe:
		return
	var busy := ""
	if flying:
		busy = "Najpierw wyląduj · Land first"
	elif rivals != null and rivals.racing():
		busy = "Najpierw skończ wyścig · Finish the race first"
	elif jobs != null and activities.job_on():
		busy = "Najpierw skończ zlecenie · Finish the job first"
	elif missions.has_target():
		busy = "Najpierw skończ akcję · Finish the rescue first"
	elif traffic == null or graph == null:
		busy = "Bez ruchu nie ma trasy · No traffic, no route"
	var hit := []
	if busy == "":
		var yaw := _spawn.basis.get_euler().y
		hit = graph.snap(Vector2(_spawn.origin.x, _spawn.origin.z), 60.0, Vector2(-sin(yaw), -cos(yaw)), true)
		if hit.is_empty():
			busy = "Brak trasy · No route"
	if busy != "":
		hud.toast(Lang.split(busy))
		return
	_phone_saved = {"at": car.global_transform, "mask": car.collision_mask, "size": base_size, "pitch": camera_pitch, "top_down": top_down,
			"wallet": [wallet.zl, wallet.respect, wallet.jobs.duplicate(true), wallet.best.duplicate(true),
					wallet.eggs.duplicate(true), wallet.district_jobs.duplicate(true), wallet.ladder.duplicate(true)], "persistent": wallet.persistent}
	wallet.persistent = false
	# Loop G1: no rescue call comes in during the minute (its clock waits, as during a crawl: the
	# director's hold, TD-3): the first call, 60 s into play, landed inside it and was the card's worst
	# frame (61 ms on the iPhone 11, 100-117 ms on the Pro Max).
	activities.hold_calls("bench", Activity.RescueCalls.HOLD)
	hud.hide_bench_card()
	moments.stop()
	base_size = FollowCamera.DEFAULT_SIZE
	camera_pitch = -FollowCamera.DEFAULT_PITCH  # the bench's numbers at the game's look, whatever the player chose
	top_down = fcam.set_mode(FollowCamera.VIEW_NORMAL)  # and no rising chase: the bench measures the classic view
	car.relocate(_spawn)
	cam_focus = car.global_position
	_bench_ghost = traffic.add_ghost(hit[0], hit[1], hit[2])
	_phone_bench = true
	_clear_bench_result()
	_set_perf(show_perf)
	_stats.header = _bench_header("BENCH button")
	_bench_t0 = Time.get_ticks_msec()
	_measure_t0 = 0
	_phone_next_toast = _bench_t0
	print("bench: BENCH started (%.0f s settle + %.0f s measured, cap %s)" % [PHONE_SETTLE, flags._phone_seconds, _cap_name()])


func _phone_bench_frame() -> void:
	var now := Time.get_ticks_msec()
	var elapsed := (now - _bench_t0) / 1000.0
	if _measure_t0 == 0:
		if elapsed >= PHONE_SETTLE:
			_measure_t0 = now
			_stats.start()
	else:
		_stats.sample()
	if now >= _phone_next_toast:
		_phone_next_toast += 1000
		hud.toast("TEST %d s · nie dotykaj, proszę" % ceili(PHONE_SETTLE + flags._phone_seconds - elapsed), "hands off")
	if elapsed >= PHONE_SETTLE + flags._phone_seconds:
		_end_phone_bench(true)


func _end_phone_bench(done: bool) -> void:
	_phone_bench = false
	if _bench_ghost != null:
		traffic.remove(_bench_ghost)
		_bench_ghost = null
	car.relocate(_phone_saved["at"])
	car.collision_mask = _phone_saved["mask"]
	cam_focus = car.global_position
	base_size = _phone_saved["size"]
	camera_pitch = _phone_saved["pitch"]
	top_down = fcam.set_mode(settings.camera_view) or _phone_saved["top_down"]
	var w: Array = _phone_saved["wallet"]
	wallet.zl = w[0]
	wallet.respect = w[1]
	wallet.jobs = w[2]
	wallet.best = w[3]
	wallet.eggs = w[4]
	wallet.district_jobs = w[5]  # loop 3h slice 1
	wallet.ladder = w[6]  # loop 3h slice 3
	wallet.persistent = _phone_saved["persistent"]
	activities.release_calls("bench")
	hud.set_wallet(wallet.zl, wallet.respect)
	_set_perf(show_perf)
	if not done or _measure_t0 == 0:
		hud.toast("Test przerwany", "Bench cancelled")
		print("bench: BENCH cancelled")
		return
	var r := _stats.report(1000.0 / (_cap if _cap > 0 else 60))
	_stats.notes = _governor_notes()
	var text := _stats.text(r)
	for line in text.split("\n"):
		print("bench detail: %s" % line)
	_print_old_late(r)
	_write_bench_result(text)
	hud.show_bench_card(text)


## The side jobs (kebab stands, the słoiki run) and the easter eggs.
func _build_side_jobs(data: Dictionary, world: Node3D) -> void:
	# Install deliveries first for the addresses. Join rides first for the director's input order.
	jobs = _install(Jobs.new(), self) as Jobs
	target_route = TargetRoute.new(hud, graph, _vehicle_position, func(p: Vector3) -> Vector2: return eyes.spot(cam, p) * float(view.stretch_shrink), cam)
	add_child(target_route)
	rides = _install(Rides.new(), self) as Rides
	jobs.pickup_failed.connect(_on_quest_picked.bind({}))
	jobs.chosen_pin = phone.current_pin
	rides.chosen_pin = phone.current_pin
	_add(rides, func() -> bool: return true)
	_add(jobs, func() -> bool: return true)
	var nodes := {"hud": hud, "bubbles": bubbles, "dialogue": dialogue, "wallet": wallet, "missions": missions,
			"rivals": rivals, "graph": graph, "traffic": traffic, "map": map, "car": car, "tod": tod,
			"jobs": jobs, "weather": weather}
	eggs = Eggs.new()
	eggs.day = flags.barrier_day
	eggs.force_street = flags.barrier_force
	world.add_child(eggs)
	eggs.setup(nodes, data)
	if flags.solo_site != "":
		eggs.visible = false  # a landmark alone (--solo): no easter-egg markers
	zamkowy_life = PlacZamkowyLife.new()
	world.add_child(zamkowy_life)
	zamkowy_life.setup(map)
	zamkowy_life.use_flags(flags)  # --pigeons-at (videos)


# --- loop MW-1: MOJA WARSZAWA, the notebook --------------------------------------------------

## The notebook (notebook.gd): the places put on the map once, found at 2 Hz through `probe`,
## kept in the wallet's save; its page is the settings card's fifth tab. --found= presets the
## record (in memory), --place= puts the car at a place.
func _build_notebook(data: Dictionary) -> void:
	notes = Notebook.new()
	notes.name = "Notebook"
	notes.wallet = wallet
	notes.hud = hud
	notes.log_on = flags.notes_log
	notes.blip = _blip_sound
	add_child(notes)
	if not notes.setup(data, flags.notes_log):
		return
	hud.settings_panel.notebook = notes
	if flags.found_spec != "":
		notes.preset(flags.found_spec)
	# Loop MW-5: a chapter finished opens the next PÓŁNOC FM track (and --found= presets do too).
	radio.sync_chapters()
	notes.chapter_done.connect(func(_id: String) -> void: radio.sync_chapters())
	notes.probe = func() -> Array:
		# Not on the title screen or during TEST · BENCH (its wallet is put back after); --bench's
		# route does find places, so its scripts' time includes the checks.
		var away := title != null or _phone_bench or venues.inside_name() != ""
		if flying:
			# Astra bug hunt 2026-12-07 A26: the notebook's flight limit is measured from the ground.
			return [heli.global_position, heli.speed() * 3.6, true, heli.above_ground, away]
		return [car.global_position, car.vel.length() * 3.6, false, 0.0, away]
	if flags.place_flag != "":
		_put_at_place(flags.place_flag)


# --- loop MW-2: storefronts and parodies ------------------------------------------------------

## The storefronts (storefronts.gd) on the notebook's places and the lane graph; their walls come
## when each sector is in (_on_sector_ready). None with --no-parodies.
func _build_storefronts(data: Dictionary, world: Node3D) -> void:
	if flags.no_parodies or notes == null or not notes.ready_ok or graph == null:
		return
	storefronts = Storefronts.new()
	storefronts.name = "Storefronts"
	storefronts.map = map
	storefronts.graph = graph
	storefronts.dialogue = dialogue
	storefronts.hud = hud
	storefronts.wallet = wallet
	storefronts.sfx = sfx
	storefronts.egg_book = egg_book
	storefronts.jobs = jobs
	storefronts.eggs = eggs
	storefronts.car = car
	storefronts.log_on = flags.parody_log
	storefronts.rig_rechotka = flags.rechotka_flag
	storefronts.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	storefronts.lit = func() -> bool: return tod != null and tod.lit()
	storefronts.fine_shown = func() -> bool: return not (map is MapBuilder) or (map as MapBuilder).is_fine_shown()
	world.add_child(storefronts)
	await storefronts.setup(data, notes.places)
	if flags.stamps_flag >= 0:
		storefronts.preset_stamps(flags.stamps_flag)
	if rides != null:
		rides.frogs = storefronts
	# "Dżemini" (trend_job.gd): the MLASK sticker goes on DŻEMINI KEBAB's wall.
	if trend_job != null:
		trend_job.storefronts = storefronts
	# Loop jobs-2: the Leżak round-up at the zones storefronts.gd painted (roundup_job.gd wires itself;
	# none without the side jobs), under main.gd in the frame just before jobs.gd, as when jobs.gd
	# stepped it first. The director says when it may offer itself, with the round-up's own test for
	# everything outside the kit (jobs.gd's: nothing else on, no kebab or słoiki of its own).
	_add(_install(RoundupJob.new(), self, jobs.get_index() if jobs != null else -1),
			func() -> bool: return jobs._free() and not jobs.own_busy())


# --- loop MW-3: the night and the river's crowds --------------------------------------------

## The crowds (crowds.gd) at the notebook's places, after the police (their cars by the clubs)
## and the city's sounds (the crowds' murmur and the guitar). None with --crowd=0 or without the
## notebook's places.
func _build_crowds(data: Dictionary, world: Node3D) -> void:
	if (flags.crowd_flag == 0 and not flags.is_powisle_reel()) or notes == null or not notes.ready_ok:
		return
	crowds = Crowds.new(flags.is_powisle_reel())
	crowds.name = "Crowds"
	crowds.map = map
	crowds.dialogue = dialogue
	crowds.police = police
	crowds.sounds = city_sounds
	crowds.log_on = flags.night_log
	crowds.weather = weather
	crowds.amount = _crowd_scale()
	crowds.meet_on = flags.loud_flag != 0
	crowds.clock = tod.local_clock
	crowds.focus = func() -> Vector3: return cam_focus
	crowds.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	if traffic != null:
		crowds.on_screen = traffic.on_screen
	crowds.calendar = _crowd_calendar
	# The garage loop: the car's paint at the doors, and E01 at Lusterko's.
	crowds.paint = func() -> String: return str(wallet.paint)
	crowds.egg = func(id: String) -> bool: return egg_book != null and egg_book.fire(id, _egg_state())
	world.add_child(crowds)
	await crowds.setup(notes.places, data, Exposure.place_owner_seed(1703, 23))
	await LoadYield.tick("crowds.setup")
	tod.changed.connect(func(_m: int) -> void: crowds.refresh())
	# The crowds' sounds: each queue's and the steps' murmur, the guitarist.
	if city_sounds != null:
		for st: Dictionary in crowds.sites:
			var site := st
			if site["kind"] in ["queue", "steps", "plan_c", "chill", "office", "fontann"]:
				var at: Vector2 = site["door"]
				city_sounds.add_crowd(str(site["id"]), "murmur", Vector3(at.x, map.ground_height(at.x, at.y), at.y),
						func() -> bool: return int(site["n"]) >= 4)
			if site["kind"] == "jazz_cafe":
				var at: Vector2 = site["door"]
				city_sounds.add_crowd(str(site["id"]), "murmur", Vector3(at.x, map.ground_height(at.x, at.y), at.y),
						func() -> bool: return int(site["n"]) >= 4)
			if site["kind"] == "jazz":
				var sc: Vector2 = site["at"]
				city_sounds.add_crowd(str(site["id"]), "jazz", Vector3(sc.x, map.ground_height(sc.x, sc.y), sc.y),
						func() -> bool: return int(site["n"]) > 0)
			if site["kind"] == "view_dj" and site.has("deck_y"):
				var vc: Vector2 = site["at"]
				city_sounds.add_crowd(str(site["id"]), "rooftop", Vector3(vc.x, float(site["deck_y"]), vc.y),
						func() -> bool: return int(site["n"]) > 0)
			if site["kind"] == "steps":
				var g: Vector2 = site["guitar"]
				city_sounds.add_crowd(str(site["id"]), "guitar", Vector3(g.x, map.ground_height(g.x, g.y), g.y),
						func() -> bool: return bool(site.get("guitar_on", false)))
	# Łuber at dawn: requests from the club doors.
	if rides != null:
		rides.mission_on = func() -> bool:
			return _quest_running() \
					or activities.busy()
		rides.club_doors = func() -> Array:
			var out: Array = []
			if crowds.dawn_on:
				for st: Dictionary in crowds.sites:
					if bool(st.get("dawn", false)):
						out.append([st["id"], st["door"]])
			return out
	if club_flag != "":
		_put_at_club(club_flag)


# --- the garage loop ---------------------------------------------------------------------------

## The first-10 polish: a run that will get the guide (a normal launch or --first10 on a fresh
## save, with no other start asked for) starts at First10.START, facing north up Marszałkowska to
## the first stand. Set before the city is built, so the sectors round it come in first.
func _guide_start() -> void:
	if start_at != Vector3.INF or start_heading != INF or not (flags.first10_flag or flags.show_title or flags.opening_drive):
		return
	if not (First10.first_launch(wallet) or First10.first_win_due(wallet)):
		return
	start_at = Vector3(First10.START.x, 0.0, First10.START.y)
	start_heading = First10.START_HEADING
	_guided_start = true


## A clear start (F 2026-12-14, build 21): the guided start goes onto the kerb lane of its road
## (lane_graph.gd kerb_spot) as soon as the lane graph is built in _build_world, before the traffic,
## the flyover and the first frame shown; never between two lanes where the cars behind can't go round.
var _guided_start := false


## Loop 3h slice 4: the director of the first 10 minutes and the end card (first10.gd). The guide
## runs in a normal launch on a fresh save, or with --first10; never in other test runs.
## The packs (packs.gd) after the storefronts (the COFFEECHAIR cafés' pavements for the raves).
## None with --packs=0 or --crowd=0.
func _build_packs(data: Dictionary, world: Node3D) -> void:
	if flags.packs_flag == 0 or flags.crowd_flag == 0:
		return
	packs = Packs.new()
	packs.name = "Packs"
	packs.map = map
	packs.dialogue = dialogue
	packs.hud = hud
	packs.log_on = flags.packs_log
	packs.amount = _crowd_scale()
	packs.force = flags.packs_now
	packs.clock = tod.local_clock
	packs.focus = func() -> Vector3: return cam_focus
	packs.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	packs.follow(car, graph, cam, target_route)
	if traffic != null:
		packs.on_screen = traffic.on_screen
	world.add_child(packs)
	packs.setup(data, storefronts.venues if storefronts != null else [], Exposure.place_owner_seed(2611, 53))


## The fans by Stadion Leguminy (fans.gd), after the police (the patrol car by the gate) and the
## city's sounds (the chant). None with --fans=0 or --crowd=0.
func _build_fans(data: Dictionary, world: Node3D) -> void:
	if flags.fans_flag == 0 or flags.crowd_flag == 0:
		return
	fans = Fans.new()
	fans.name = "Fans"
	fans.map = map
	fans.dialogue = dialogue
	fans.hud = hud
	fans.police = police
	fans.sounds = city_sounds
	fans.log_on = flags.fans_log
	fans.amount = _crowd_scale()
	fans.force = flags.fans_now
	fans.force_phase = flags.fans_phase
	fans.force_result = flags.fans_result
	fans.clock = tod.local_clock
	fans.focus = func() -> Vector3: return cam_focus
	fans.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	if traffic != null:
		fans.on_screen = traffic.on_screen
	world.add_child(fans)
	fans.setup(data)
## 11 listopada (event_day.gd): built idle on both city paths; it switches itself on on the date
## (live clock) or with --event-day. None with --event-day=0.
func _build_event_day(data: Dictionary, world: Node3D) -> void:
	if flags.event_flag == 0:
		return
	event_day = EventDay.new()
	event_day.name = "EventDay"
	event_day.map = map
	event_day.hud = hud
	event_day.force = flags.event_flag == 1
	event_day.palace_flood = func(_lit: bool) -> void:
		_palace_night = -1
		_set_palace_clock()
	event_day.smoke_on = flags.event_smoke == 1
	event_day.amount = _crowd_scale()
	event_day.log_on = flags.event_log
	event_day.clock = tod.local_clock; dialogue.event_day = event_day  # and KEBAB FM's "what is on" (Wawa-life)
	event_day.calendar = _crowd_calendar
	event_day.focus = func() -> Vector3: return cam_focus
	event_day.lit = func() -> bool: return tod != null and tod.lit()
	event_day.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	event_day.kick = func(at: Vector3, yaw: float) -> void:
		var spot := _free_car_spot(at, yaw)
		if spot == Vector3.INF: return
		car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))  # (relocate resets the stall too)
		hud.toast("Święto: zamknięte dla aut. Leć helikopterem!", "Holiday: closed to cars. Try the helicopter!")
		_cut_camera()
	event_day.traffic = traffic
	event_day.trams = trams
	world.add_child(event_day)
	event_day.setup(data)


## City-life satire #1 (loud_cars.gd): the meet at Browary on both city paths, and the loud
## cars in traffic (none with --no-traffic). None at all with --loud=0.
func _build_loud_cars(world: Node3D) -> void:
	if traffic != null:
		traffic.set_specials(flags)
	if flags.loud_flag == 0:
		return
	loud_cars = LoudCars.new()
	loud_cars.name = "LoudCars"
	loud_cars.traffic = traffic
	loud_cars.sfx = sfx
	loud_cars.dialogue = dialogue
	loud_cars.radio = radio
	loud_cars.map = map
	loud_cars.log_on = flags.loud_log
	loud_cars.focus = func() -> Vector3: return cam_focus
	world.add_child(loud_cars)
	loud_cars.setup()


## Crazy drivers (crazy_drivers.gd): wild taxis, couriers and the Pasatini in traffic, their
## horns and lines (none with --no-traffic or --crazy=0).
func _build_crazy_drivers(world: Node3D) -> void:
	if traffic == null:
		return
	traffic.crazy_target = flags.crazy_flag
	if flags.crazy_flag == 0:
		return
	crazy_drivers = CrazyDrivers.new()
	crazy_drivers.name = "CrazyDrivers"
	crazy_drivers.traffic = traffic
	crazy_drivers.sfx = sfx
	crazy_drivers.dialogue = dialogue
	crazy_drivers.radio = radio
	crazy_drivers.log_on = flags.crazy_log
	crazy_drivers.focus = func() -> Vector3: return cam_focus
	world.add_child(crazy_drivers)


## The wellness circles (wellness.gd): none with --wellness=0 or --crowd=0.
func _build_wellness(world: Node3D) -> void:
	if flags.wellness_flag == 0 or flags.crowd_flag == 0:
		return
	wellness = Wellness.new()
	wellness.name = "Wellness"
	wellness.map = map
	wellness.dialogue = dialogue
	wellness.sounds = city_sounds
	wellness.hud = hud
	wellness.log_on = flags.wellness_log
	wellness.amount = _crowd_scale()
	wellness.force = flags.wellness_now
	wellness.clock = tod.local_clock
	wellness.focus = func() -> Vector3: return cam_focus
	wellness.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	if traffic != null:
		wellness.on_screen = traffic.on_screen
	world.add_child(wellness)
	wellness.setup()


## The play stats (play_stats.gd) hear the systems built above.
func _build_play_stats() -> void:
	play_stats = PlayStats.new(_stats_launch)
	add_child(play_stats)
	settings.stats = play_stats.setup(OS.is_debug_build(), wallet.persistent and settings.persistent, settings.stats, flags.stats_flag,
			{"platform": OS.get_name(), "lang": Lang.code, "quality_tier": Tiers.name_of(quality),
			"controls": controls.scheme, "test_device": settings.test_device})
	play_stats.watch({"wallet": wallet, "car": car, "is_flying": func() -> bool: return flying, "activities": activities, "stories": stories,
			"boot_ms": Boot.title_ms, "title": title, "hud": hud, "hints": hints, "pinned": func() -> bool: return not quest_pin.is_empty(),
			"police": police, "first10": first10, "tajny": tajny, "districts": districts, "egg_book": egg_book, "napkin": napkin, "garage": garage, "roof_tricks": roof_tricks,
			"heli": heli, "radio": radio, "boat_race": boat_race, "venues": venues, "streamer": streamer, "panel": hud.settings_panel, "settings": settings, "fcam": fcam, "governor": governor, "save_note": wallet.load_note, "look": func() -> Array: return [Tiers.name_of(quality), view.stretch_shrink, _cap]})


func _build_first10() -> void:
	first10 = First10.new()
	first10.name = "First10"
	first10.tape = tape
	first10.districts = districts
	first10.garage = garage
	first10.cassettes = cassettes
	first10.flying = func() -> bool: return flying
	first10.side_busy = func() -> bool: return (boat_race != null and boat_race.boating()) or activities.busy()  # any run (review: Janusz's card over a chapter)
	first10.open_quests = func() -> void:  # the beta card's SEE QUESTS (2026-11-17)
		(func() -> void:
			quests_flag = true
			_open_full_map()
			quests_flag = false).call_deferred()
	add_child(first10)
	first10.install(_build_ctx(), activities, tajny)


## Warsztat u Mirka (garage.gd): its drive-in bay on Emilii Plater, the car's saved paint (or --paint), the card
## that pauses the game like the settings card.
func _build_garage(world: Node3D) -> void:
	garage = Garage.new()
	garage.name = "Garage"
	garage.wallet = wallet; garage.hud = hud
	garage.dialogue = dialogue; garage.car = car
	garage.map = map; garage.graph = graph
	garage.log_on = flags.garage_log
	if egg_book != null:
		garage.eggs_found = egg_book.found_total
		# E21: the café's `viral` glon line over the green car (E01's line is the bouncer's: crowds.gd).
		egg_book.found.connect(func(id: String) -> void:
			if id == "e21" and dialogue != null:
				dialogue.say(func() -> Vector3: return car.global_position + Vector3(0, 2.2, 0), "Glon", "viral", "glon", 4.5,
						Color("#7ad36a"), 2.2, true))
	garage.busy = func() -> bool:
		return flying or title != null or _phone_bench or hud.settings_open() or hud.full_map_open() \
				or hud.call_showing() or (fotka != null and fotka.is_open()) or activities.busy() \
				or (police != null and not police.calm())
	world.add_child(garage)
	if flags.paint_flag != "":
		garage.preset(flags.paint_flag)
	garage.force = flags.garage_flag
	if flags.garage_parts:
		garage.start_tab = "parts"
	garage.setup(world)
	if flags.upgrades_flag != "":
		garage.preset_upgrades(flags.upgrades_flag)
	garage.upgraded.connect(func(id: String) -> void:
		if id == "nitro":
			var words := Garage.nitro_words()
			hud.toast(words[0], words[1]))
	if flags.garage_flag:
		_put_at_garage()
	garage.opened.connect(func() -> void:
		car.vel = Vector3.ZERO
		car.forward_speed = 0.0
		_pause.hold(PauseReasons.GARAGE)
		_blip_sound())
	garage.closed.connect(func() -> void:
		if garage.mode == "garage": _cut_camera()  # the platform has turned the car (garage.gd turn_out)
		_pause.release(PauseReasons.GARAGE)
		_blip_sound())


## --garage: the car on the forecourt facing the door, still (the card opens at the garage's next
## look); --garage=ring: 16 m back from it, towards Emilii Plater, facing the bay.
func _put_at_garage() -> void:
	if garage == null or garage.at == Vector3.INF:
		return
	var spot := garage.at
	var yaw := atan2(-Garage.FACE.x, -Garage.FACE.y)  # the car's front is -Z
	if flags.garage_ring_only:
		var back := Vector3(sin(yaw), 0.0, cos(yaw)) * 16.0  # the car's front is -Z
		spot = Vector3(spot.x + back.x, map.ground_height(spot.x + back.x, spot.z + back.z), spot.z + back.z)
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))
	cam_focus = car.global_position
	_cut_camera()
	print("garage: --garage: the car at %.0f, %.0f heading %.0f, %.1f m from the ring's centre" % [spot.x, spot.z,
			_compass_yaw(yaw), Vector2(spot.x, spot.z).distance_to(Vector2(garage.at.x, garage.at.z))])


# --- the night-buses loop ----------------------------------------------------------------------

## The player's horn: the B key, L3 on a pad and --honk=F (F 2026-11-10: the touch horn by BRAKE
## is gone). The buses' rate limit, the dogs and the walkers (buses.gd `honk`), then the fans'
## chant (fans.gd `honk`). None in the helicopter.
func _honk() -> void:
	if flying:
		return
	if buses != null and not buses.honk():
		return  # too soon after the last honk
	for owner: Node in [fans, crash_scenes, road_life, place_scenes, activities.current()]:  # the courier answers, a wedding honks back, a quest's brama opens
		if owner != null:
			owner.honk(car.global_position)


## The buses (buses.gd) on the traffic's lane graph, after everyday life (the dogs hear the horn).
## None with --no-traffic.
func _build_buses(data: Dictionary, world: Node3D) -> void:
	if traffic == null:
		return
	buses = Buses.new()
	buses.name = "Buses"
	buses.traffic = traffic
	buses.graph = graph
	buses.map = map
	buses.walkers = walkers
	buses.dialogue = dialogue
	buses.sfx = sfx
	buses.life = life
	buses.police = police
	buses.egg_book = egg_book
	buses.log_on = flags.bus_log
	buses.clock = tod.local_clock
	buses.focus = func() -> Vector3: return cam_focus
	buses.vehicle = _build_ctx().vehicle
	buses.probe = _egg_state
	world.add_child(buses)
	buses.setup(data)
	if flags.night_hub_flag:
		buses.force()


# --- the crash scenes -------------------------------------------------------------------------

## The crash scenes (crash_scenes.gd) on the traffic's lane graph, with the police's cars and the
## pedestrians' scene figures. None with --no-traffic or --crash=0. (place_scenes.gd: not its flag.)
func _build_crash_scenes() -> void:
	var driver_sees := func(at: Vector3, from: Vector3) -> bool: return fcam.shows(map, cam.global_transform.basis, cam.size, from, at, settings.ghost_scale)
	place_scenes = PlaceScenes.make(_build_ctx(), self, walkers, driver_sees) as PlaceScenes
	if traffic == null or flags.crash_flag == "0":
		return
	crash_scenes = CrashScenes.new()
	crash_scenes.install(_build_ctx())
	crash_scenes.guide = target_route
	crash_scenes.walkers = walkers
	crash_scenes.pavement.join(walkers, soft_things, crowds, traffic, wet_streaks, driver_sees)
	# Road life stage 3, "Pan wolny?!": a taxi check's passenger asks Łuber for the ride.
	crash_scenes.stranded = func(at: Vector2) -> bool: return rides != null and rides.offer_stranded(at)
	crash_scenes.stranded_on = func() -> bool: return rides != null and rides.stranded_on()
	# Road life (2026-11-26): the sobriety check reads the pub's beer.
	crash_scenes.tipsy = func() -> float: return tapczan.tipsy.amount if tapczan != null and tapczan.tipsy != null else 0.0
	crash_scenes.entrance_near = func(at: Vector2, reach: float) -> bool: return hud != null and hud.markers.entrance_near(at, reach)
	crash_scenes.hushed = func() -> bool: return (police != null and police.phase != 0) or _guide_on() or (first10 != null and first10.guided()) \
			or (moments != null and moments.playing()) or activities.hush_street()
	crash_scenes.start(self, car, flags.crash_flag if first10 == null or not first10.guide else "")
	road_life = RoadLife.make(_build_ctx(), self, crash_scenes.hushed, crash_scenes.pavement.sees, crash_scenes.caught_paint) as RoadLife  # the ambulance, Zielone!, the police chase going past (it may end as a crash scene): quiet alike
	Rules.introduce([crash_scenes, road_life, packs, life, place_scenes], crash_scenes.hushed)


# --- the boat race ---------------------------------------------------------------------------

# --- the questlines ----------------------------------------------------------------------------

## The questlines (story_quests.gd): each big quest joins with one `stories.add` here. A new quest
## thread adds its own block (id, names, friend, words, start spot, colour, hours, call / meet /
## busy / idle); nothing else changes.
const STORY_BLURBS := {
	"boat": ["Wyścig łodzi po Wiśle, trzy kółka.", "A boat race down the Vistula, three laps."],
	"rave": ["Mati zna drogę na rave Lektiego.", "Mati knows the way to Lekti's rave."],
	"smola": ["Smoła na Smolnej: selekcja jak w Berlinie.", "Smoła on Smolna: a Berlin-strict door."],
	"dekalog": ["Warszawa Kieślowskiego z Claire.", "Kieślowski's Warsaw, with Claire."],
	"kawa": ["Kawowy rajd po mieście.", "A coffee run across the city."],
	"padel": ["Czwarty do padla w WTS Deska.", "A fourth for padel at WTS Deska."],
	"meet": ["Nocny spot na placu Teatralnym.", "A night car meet on Plac Teatralny."],
	"kino": ["Kopia filmu, cztery kina.", "One film print, four cinemas."],
	"tesla": ["Bartek, śmigłowiec i martwe TESŁO.", "Bartek, a helicopter and a dead TESŁO."],
}


func _build_stories(world: Node3D) -> void:
	stories = StoryQuests.new()
	stories.name = "Stories"
	stories.hud = hud
	stories.log_on = flags.stories_log
	stories.auto_yes = flags.story_meet_flag or flags.autopilot
	stories.vehicle = _ctx.vehicle; stories.starts = _ctx.starts
	PlayStart.wire_stories(self)
	stories.free_now = func() -> bool: return _free_block(true, true) == ""  # Walk-ups allow a ringing rescue and the opening guide.
	stories.why_blocked = _free_block.bind(true, true)
	stories.skip_to = _story_skip_to
	stories.open_quests = func(id: String) -> void: (func() -> void: phone._open_quests(id)).call_deferred()
	stories.wallet = wallet
	if jobs != null: jobs.story_line = stories.receipt_line.bind(jobs)
	if rides != null: rides.story_line = stories.receipt_line.bind(rides)
	if garage != null: garage.story_pending = stories.has_guidance; garage.story_owed = stories.owes
	activities.story_owed = stories.owes
	stories.automatic_call = activities.automatic_admitted
	stories.start_block = func() -> String: return " / ".join(_teleport_refusal(true))
	stories.bind_director(activities, settings, police)
	stories.opening_available = First10.phone_available.bind(wallet)
	if tajny != null: stories.bind_opening(tajny.call_now); tajny.choose_on_map = PlayStart.first_choice.bind(self)
	stories.ground = func(x: float, z: float) -> float: return map.ground_height(x, z)
	stories.clock = func() -> Array:
		var c: Dictionary = tod.local_clock()
		return [float(c["hour"]), int(c["weekday"])]
	add_child(stories)
	stories.setup(world)
	if jobs != null:
		jobs.others_busy = _jobs_blocked  # one activity at a time: no kebab rings during a questline
	if boat_race != null:
		boat_race.walk_up_pill = false  # Szymek walks up instead (the pill was the old walk-up)
		stories.add({"id": "boat", "pl": BoatRace.NAME, "en": BoatRace.NAME, "who": ["Szymek", "Szymek"],
				"hello": ["„O, jesteś! Pan Zdzisiek już grzeje Złotą Rybkę, Kamil zakłada kask. Trzy kółka pudła i odpadasz. Płyniemy pod Śląsko-Dąbrowski?”",
						"\"Oh, you're here! Pan Zdzisiek is warming up the Złota Rybka, Kamil's putting his helmet on. Three missed rings and you're out. Down to Śląsko-Dąbrowski?\""],
				"closed": ["„Po ciemku nie pływamy, policja wodna nie śpi. Wpadnij za dnia”", "\"No racing in the dark, the river police never sleep. Come by in the daytime\""],
				"at": BoatRace.CAR_SPOT, "colour": BoatRace.COLOUR, "hours": Vector2(BoatRace.HOURS[0], BoatRace.HOURS[1]),
				"call": boat_race.ring, "meet": boat_race.meet, "busy": boat_race.busy, "idle": boat_race.idle})
	# Mati's two nights are two questlines (F 2026-11-09): the secret rave from his block at Osiedle
	# Za Żelazną Bramą, Smoła from Jerozolimskie by Rondo Dmowskiego (out of the first view, F 2026-11-11). A start the map has no road for stays in the list.
	# Both are open at any hour (F 2026-11-09): taking one turns the clock to the rave night
	# (`_rave_night`), as the night meet does.
	# F 2026-12-18: parked for build 21 (rave.gd `secret_parked`): no spots, so no QUESTS row, map pin or call.
	if rave != null and not rave.spots.is_empty():
		var h: Vector3 = rave.home["at"] if not rave.home.is_empty() else Vector3.INF
		stories.add({"id": "rave", "pl": "Sekretny rave", "en": "Secret rave", "who": ["Mati", "Mati"],
				"hello": ["„Siema! Słyszałeś? Lekti robi dziś sekretny rave. Ja wiem, jak tam trafić. Wsiadam?”",
						"\"Hey! Did you hear? Lekti's throwing a secret rave tonight. I know how to get there. Can I get in?\""],
				"closed": ["„Rave? Dziś cisza. Lekti gra od czwartku do soboty, wpadnij wieczorem”",
						"\"A rave? Nothing tonight. Lekti plays Thursday to Saturday, come by in the evening\""],
				"at": Vector2(h.x, h.z) if h != Vector3.INF else Vector2.INF, "colour": Rave.COLOUR, "hours": Vector2(-1.0, -1.0), "days": [],
				"call": func() -> bool: return rave.ring("rave"), "meet": func() -> bool: return rave.meet_in_person("rave"),
				"busy": func() -> bool: return rave.busy_kind("rave"), "idle": rave.idle})
	if rave != null and not rave.smola.is_empty():
		var sh: Vector3 = rave.smola_home["at"] if not rave.smola_home.is_empty() else Vector3.INF
		stories.add({"id": "smola", "pl": "Smoła", "en": "Smoła", "who": ["Mati", "Mati"],
				"hello": ["„Siema! Jedziemy na Smołę? Selekcja jak w Berlinie, ale ja mam patent: mów mało, patrz w dal. Wsiadam?”",
						"\"Hey! Shall we hit Smoła? The door's Berlin-strict, but I've got a system: say little, stare into the distance. Can I get in?\""],
				"at": Vector2(sh.x, sh.z) if sh != Vector3.INF else Vector2.INF, "colour": Rave.SMOLA_COLOUR, "hours": Vector2(-1.0, -1.0), "days": [],
				"call": rave.ring.bind("smola"), "meet": func() -> bool: return rave.meet_in_person("smola"),
				"busy": func() -> bool: return rave.busy_kind("smola"), "idle": rave.idle})
	if dekalog_tour != null:
		stories.add({"id": "dekalog", "pl": "Dekalog na kółkach", "en": "Dekalog on wheels", "who": ["Claire", "Claire"],
				"hello": ["„Bonjour! Pan z taksówki? Claire, studentka filmu z Lyonu. Pokaże mi pan Warszawę Kieślowskiego, aż do Inflanckiej?”",
						"\"Bonjour! Are you the driver? Claire, a film student from Lyon. Will you show me Kieślowski's Warsaw, all the way to Inflancka?\""],
				"closed": ["„Kręcimy po południu i wieczorem, wtedy światło jest jak w Dekalogu. Wróć po szesnastej”",
						"\"We shoot in the afternoon and evening, that's when the light looks like the Dekalog. Come back after four\""],
				"at": dekalog_tour.pickup_at(), "colour": dekalog_tour.colour, "hours": dekalog_tour.hours,
				"call": dekalog_tour.ring, "meet": dekalog_tour.meet, "busy": dekalog_tour.busy, "idle": dekalog_tour.idle})
	if trend_job != null:
		stories.add({"id": "kawa", "pl": "Kawowy rajd", "en": "Coffee run", "who": [CoffeeRun.CALLER, CoffeeRun.CALLER],
				"hello": CoffeeRun.HELLO, "closed": CoffeeRun.CLOSED,
				"at": CoffeeRun.DOCK, "colour": CoffeeRun.COLOUR, "hours": Vector2(CoffeeRun.HOURS[0], CoffeeRun.HOURS[1]), "days": [],
				"call": trend_job.kawa_ring, "meet": trend_job.kawa_meet, "busy": trend_job.kawa_busy, "idle": trend_job.kawa_idle})
		# Padel at WTS DESKA (docs/design/padel.md): the friend short of a fourth, at the club's gate.
		stories.add({"id": "padel", "pl": TrendJob.PADEL_NAME[0], "en": TrendJob.PADEL_NAME[1], "who": ["Kuba", "Kuba"],
				"hello": TrendJob.PADEL_HELLO, "closed": TrendJob.PADEL_CLOSED,
				"at": TrendJob.DESKI_GATE, "colour": TrendJob.PADEL_COLOUR, "hours": Vector2(TrendJob.DESKI_HOURS[0], TrendJob.DESKI_HOURS[1]),
				"call": trend_job.padel_ring, "play": trend_job.padel_play, "meet": trend_job.padel_meet, "busy": trend_job.padel_busy, "idle": trend_job.padel_idle})
		stories.add(trend_job.palety_story())  # PALETY PADEL, the covered Błonia courts (its owner builds the def)
	# The night racing club (street_meet.gd): Darek at Plac Defilad, 21:00-4:00; null with --no-traffic or --meet=0.
	if meet != null and meet.meets.size() >= 2 and bool(meet.strip.get("ok", false)):
		# The start is Darek on the kerb of Parkingowa by Rondo Dmowskiego (StreetMeet.START, F
		# 2026-11-11: out of the first view, a short drive from the spawn); the meet stays on Plac
		# Defilad. Without that road, the plaza's kerb (the meet's door; F 2026-11-09: not the
		# middle of the paving, he could not drive up to it).
		var spot: Dictionary = meet.start_kerb if not meet.start_kerb.is_empty() else meet.meets[0]["door"]
		var g: Vector3 = spot["at"]
		stories.add({"id": "meet", "pl": "Nocny spot", "en": "Night meet", "who": [StreetMeet.FRIEND, StreetMeet.FRIEND],
				"hello": ["„Siema! Dziś spot pod Teatrem Wielkim. Wbijasz?”", "\"Hey! Meet's by the Grand Theatre tonight. You in?\""],
				"closed": ["„Za dnia tu tylko turyści. Wpadnij po 21.”", "\"By day it's all tourists here. Come after nine.\""],
				"at": Vector2(g.x, g.z), "colour": StreetMeet.COLOUR, "hours": StreetMeet.NIGHT_HOURS, "days": [],
				"call": meet.ring, "meet": meet.meet_in_person, "busy": meet.busy, "idle": meet.idle})
	stories.add_own(activities.list)  # the questlines activities describe themselves: Bokiem (drift_event.gd), Vipkac (vipkac_*.gd)
	if kino_tour != null:
		stories.add({"id": "kino", "pl": str(kino_tour.title()[0]), "en": "Cinema tour", "who": ["Wiktor", "Wiktor"],
				"hello": ["„Jesteś! Mam film, jedną kopię na 35 mm i cztery kina do objechania. Amondo, Atlantic, Kinoteka, Muranów. Wsiadam?”",
						"\"You're here! I've got the film, one 35 mm print and four cinemas to see. Amondo, Atlantic, Kinoteka, Muranów. Can I get in?\""],
				"closed": ["„Kina już śpią. Dystrybutorzy też. Wpadnij po czternastej, zaczniemy od Amondo”",
						"\"The cinemas are asleep. So are the distributors. Come by after two in the afternoon, we'll start with Amondo\""],
				"at": kino_tour.pickup_at(), "colour": kino_tour.colour, "hours": kino_tour.hours,
				"call": kino_tour.ring, "meet": kino_tour.meet, "busy": kino_tour.busy, "idle": kino_tour.idle})
	# The shisha night is a hidden quest (F 2026-11-08, 2026-12-11): no story, no pin, no phone call.
	# Stop by Stas at Browary Warszawskie and he leans in (shisha.gd `_spot_tick`).
	if shisha != null:
		shisha.auto = false
	# Bartek's dead TESŁO (ev_tow.gd, F 2026-11-08): a helicopter story with no fixed start, so it
	# is in the STORIES tab only (a tap there rings Bartek), no pin on the map.
	if ev_tow != null and not ev_tow.chargers.is_empty():
		ev_tow.heli_available = func() -> bool: return First10.heli_available(wallet, hud.vehicle_shown)
		stories.add({"id": "tesla", "pl": "Stanęło TESŁO", "en": "The dead TESŁO", "who": ["Bartek", "Bartek"],
				"hello": ["", ""], "closed": ["", ""], "at": Vector2.INF, "colour": EvTow.COLOUR,
				"hours": Vector2(-1.0, -1.0), "days": [],
				"call": ev_tow.story_ring, "ready": ev_tow.story_ready, "meet": func() -> bool: return false, "busy": ev_tow.busy,
				"idle": ev_tow.idle})
	# One line per questline for the full map's pin (a tap shows it): [pl, en]. A start in person
	# first puts off a rescue call still ringing (its pill), which no longer stops the friend.
	for d: Dictionary in stories.defs:
		d["blurb"] = STORY_BLURBS.get(str(d["id"]), d.get("blurb", ["", ""]))  # or the def's own (vipkac_*.gd)
		var act := (d["idle"] as Callable).get_object() as Activity  # its call card names it (F 2026-11-17)
		if act != null:
			act.invites[str(d["id"])] = [str(d["pl"]), str(d["en"])]
			if QuestBook.resumable(str(d["id"])): act.resume_rings[str(d["id"])] = d["call"]  # Astra #5: resumes by its own call; check_activity reads this line verbatim
			act.declined = func(id: String) -> void:  # turned down or rung out: NEW in QUESTS, and a toast
				var show := wallet != null and QuestBook.StoryArc.number(id) == 0
				var w := QuestBook.mark_invite(wallet.intro, stories.defs, id) if show else []
				if not w.is_empty():
					hud.toast(str(w[0]), str(w[1]))
					wallet.save()
		var own: Callable = d.get("meet", Callable())
		if own.is_valid():
			d["meet"] = func() -> bool:
				missions.put_off()
				return bool(own.call())
	activities.restore_story_miss()
	stories.owed_tick(0.0, true, false)  # restore call priority before the first caller can ask
	if flags.story_flag != "":
		get_tree().create_timer(1.5).timeout.connect(func() -> void: stories.start(flags.story_flag))
	if flags.quest_quit_flag >= 0.0:
		if harness != null: get_tree().create_timer(flags.quest_quit_flag).timeout.connect(harness._quest_quit_test)
	print("stories: %d questlines (%s)" % [stories.defs.size(), ", ".join(stories.defs.map(func(d: Dictionary) -> String:
			return "%s %s" % [d["id"], "%.0f,%.0f" % [d["at"].x, d["at"].y] if d["at"] != Vector2.INF else "no start"]))])


## Something runs: a race, a job, a ride, a rescue, a questline, a tow (quest focus: the map goes quiet).
## R17-G3: what keeps a roadside kebab from starting: a questline, and Tajny klient (its run is not in
## `stories.defs`, it is bound as the opening), or a pull-in mid-chapter ran both at once.
func _jobs_blocked() -> bool:
	return _quest_running() or (tajny != null and tajny.busy())


func _quest_running() -> bool:
	if (rivals != null and rivals.busy()) or (jobs != null and activities.job_on()) or (missions != null and missions.has_target()):
		return true
	if (boat_race != null and boat_race.busy()) or (rave != null and rave.busy()) or (ev_tow != null and ev_tow.busy()):
		return true
	if stories != null:
		for d: Dictionary in stories.defs:
			var b: Callable = d.get("busy", Callable())
			if b.is_valid() and bool(b.call()):
				return true
	return false


## A few times a second: quest focus (the message director's `quest_on`: any activity, PT-79) and
## the starts on the minimap and the full map (sent only when they change).
func _story_tick() -> void:
	if stories == null or hud == null:
		return
	if tracking.pending != "":
		_restore_track()
	var focus: bool = hud.quest_on.is_valid() and bool(hud.quest_on.call())
	stories.focus = focus
	if tod != null:  # real time inside a questline (game_time.gd `held_for`), never under Promo mode's speeds
		tod.held = GameTime.held_for(stories.defs, tajny != null and tajny.busy()) and not (promo != null and promo.on)
	_meet_night()
	_rave_night()
	# The starts are the marker registry's STORY marks (TD-13); its rule table hides them in focus
	# and in the air.
	var m: Array[Dictionary] = StoryQuests.map_marks(stories.defs)
	var key := "%s %s %s" % [focus, m.map(func(e: Dictionary) -> Vector2: return e["at"]), Lang.pick("pl", "en")]
	if key == _story_key:
		return
	_story_key = key
	hud.markers.put_all("stories", m)
	hud.set_quest_focus(focus)
	if flags.stories_log:
		print("stories: focus %s, %d starts on the map" % ["on" if focus else "off", 0 if focus or flying else m.size()])


## True once the night meet's night was set for the run under way (cleared when the meet ends).
var _meet_dark := false


## The night meet is a night (F, 2026-11-08): taken by day (Darek's call, the list, in person), the
## clock jumps to 21:05 at once, so the meet, the raid and the drag all run in the dark.
func _meet_night() -> void:
	if meet == null or not meet.under_way():
		_meet_dark = false
		return
	if _meet_dark:
		return
	_meet_dark = true
	if not StreetMeet.night_on(float(tod.local_clock()["hour"])):
		_story_skip_to(StoryQuests.open_hour({"hours": StreetMeet.NIGHT_HOURS}))


## True once the rave night was set for Mati's night under way (cleared when it ends).
var _rave_dark := false


## Mati's nights are nights (F, 2026-11-09: "always open, but when you start the quest the time
## should change to the night"): taken by day or on a weekday (his call, the list, in person), the
## clock jumps to Friday 22:03 at once (a fixed look is always Friday), so the secret rave's rig is on.
func _rave_night() -> void:
	if rave == null or not rave.under_way():
		_rave_dark = false
		return
	if _rave_dark:
		return
	_rave_dark = true
	var c: Dictionary = tod.local_clock()
	if not Rave.night_on(float(c["hour"]), int(c["weekday"])):
		_story_skip_to(StoryQuests.open_hour({"hours": Rave.NIGHT_HOURS}))


## CZEKAM DO 21:00 (story_quests.gd): the clock jumps to `hour` in the look that fits it (Dawn,
## Day, Dusk or Night, blended), the way the TIME setting's fixed looks keep a running clock. True
## when it was set. Live time becomes that fixed look until the player picks Live again.
func _story_skip_to(hour: float) -> bool:
	if not GameTime.jump(tod, hud, hour):  # the time owner's jump (F 2026-11-19)
		return false
	if hud.settings_panel != null:
		hud.settings_panel.sync(_settings_state())
	return true


## Nothing else on, on the ground: the director's `world_free`, the test for everything that is
## not an activity of the kit yet (the kit's own are named by `_free_block` through the director).
func _world_free() -> bool:
	return _free_block() == ""


## Register the world's automatic and player-start gates before activities join the director.
func _wire_activity_start_gates() -> void:
	_ctx.starts.used = func() -> void: if not quest_pin.get("order", false): quest_pin = {}  # an order's reservation is the stand's
	activities.world_free = _world_free
	activities.player_world_block = func(closing: Activity, air_ok: bool) -> String: return _free_block(false, true, true, closing, air_ok)


## The player takes the boat: the car waits on the bank, out of the world (no process, no
## collisions, hidden); every frame the car's spot follows the boat (`_boat_frame`) so the camera,
## the streamer, the minimap and the speed read it as they read the car.
func _on_boat_boarded() -> void:
	# Astra bug hunt 2026-12-07 S2-8 (B-05): reset input on the vehicle swap so held arrows can ramp.
	controls.release()
	_boat_mask = Vector2i(car.collision_layer, car.collision_mask)
	car.collision_layer = 0
	car.collision_mask = 0
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	car.process_mode = Node.PROCESS_MODE_DISABLED
	car.visible = false
	# The rescue calls: a ringing one put off, none while on the water, the next NEXT_CALL after it, as a
	# race's run does (the director's hold, TD-3).
	activities.hold_calls("boat", Activity.RescueCalls.RESTART)
	hud.hide_pill()
	_boat_frame()
	car.reset_physics_interpolation()
	_cut_camera()


## Back on the bank where the car was left.
func _on_boat_left() -> void:
	controls.release()
	var at: Vector3 = boat_race._car_spot
	car.relocate(Transform3D(Basis(Vector3.UP, boat_race._car_yaw), Vector3(at.x, map.ground_height(at.x, at.z), at.z)))
	car.collision_layer = _boat_mask.x
	car.collision_mask = _boat_mask.y
	car.process_mode = Node.PROCESS_MODE_INHERIT
	car.visible = true
	car.reset_motion()
	activities.release_calls("boat")
	_cut_camera()


## While boating: the car's spot, heading and speed are the boat's.
## What the player is in, for the engine's and tyres' loops (sfx.gd `mode`): the bike on the coffee
## run (PT 2026-11-08: the car's engine kept on after the swap), a boat (the electric one silent),
## on foot in a room or on the court, else the car.
func _sound_mode() -> String:
	if boat_race != null and boat_race.boating() and boat_race.player != null:
		return "electric" if boat_race.player.kind == BoatRace.Boat.Kind.ELECTRIC else "boat"
	if (club != null and club.inside) or (lounge != null and lounge.inside) or (padel != null and padel.inside) or (tapczan != null and tapczan.inside()):
		return "foot"
	if venues.sound_mode() != "":
		return venues.sound_mode()
	return "bike" if car.model == "bike" else "car"


func _boat_frame() -> void:
	if boat_race == null or not boat_race.boating():
		return
	var b: Node3D = boat_race.player
	car.global_position = b.global_position
	car.rotation.y = float(b.yaw) + PI
	var v: Vector2 = b.vel
	car.vel = Vector3(v.x, 0.0, v.y)
	car.forward_speed = float(b.forward_speed())


# --- the secret raves ---------------------------------------------------------------------------

## Into the club's room (club.gd): the HUD aside, the car waiting (its process off), the camera
## on the room (`_update_camera`).
func _enter_club(pl: String, en: String) -> void:
	if club == null:
		club = Club.new()
		club.name = "Club"
		club.hud = hud
		club.dialogue = dialogue
		club.wallet = wallet
		club.radio = radio
		club.cam = cam
		club.wire(_build_ctx(), sfx)
		add_child(club)
		club.left.connect(_on_club_left)
	club.enter(car.get_parent(), pl, en, radio.station_index("mordor_fm"))
	hud.visible = false
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	car.process_mode = Node.PROCESS_MODE_DISABLED


func _on_club_left() -> void:
	hud.visible = not flags.hide_hud
	car.process_mode = Node.PROCESS_MODE_INHERIT
	_cut_camera()
	if rave != null: rave.club_left()  # Mati's night at Smoła ends outside, after the game in the club


# --- the shisha night ---------------------------------------------------------------------------

## Into Senatorek (lounge.gd: the door, the lift, the choices at the table): the HUD aside, the car
## waiting at the kerb, the camera on the room.
func _enter_lounge(votes: Dictionary, auto_play := false) -> void:
	if lounge == null:
		lounge = (load(LOUNGE) as GDScript).new()
		lounge.name = "Lounge"
		lounge.hud = hud
		lounge.sfx = sfx
		lounge.cam = cam
		lounge.log_on = flags.shisha_log
		add_child(lounge)
		lounge.done.connect(_on_lounge_done)
	lounge.auto_play = auto_play
	lounge.enter(car.get_parent(), votes)
	hud.visible = false
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	car.process_mode = Node.PROCESS_MODE_DISABLED


func _on_lounge_done(how: String, score: int) -> void:
	hud.visible = not flags.hide_hud
	car.process_mode = Node.PROCESS_MODE_INHERIT
	_cut_camera()
	if shisha != null:
		shisha.lounge_done(how, score)


## GameCtx's full-screen pixel games share the city's viewport with the opaque map hub.
func set_city_drawn(on: bool) -> void:
	_pause.set_pixel_cover(not on)


## Restore the saved mode after showing the container, which can itself change the mode.
func _draw_city(on: bool) -> void:
	if sv == null: return
	if not on:
		_city_sv_mode = sv.render_target_update_mode
		_city_was_visible = view.visible
		view.visible = false
		sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
		governor.held = true
		governor.interrupted = true
	else:
		view.visible = _city_was_visible
		sv.render_target_update_mode = _city_sv_mode
		governor.reset(_clock_s())


## Onto a padel court (padel_door.gd: the pixel match or the 3D one): the HUD aside, the vehicle
## waiting, the city's 3D off while the court covers the screen.
func _enter_padel(info: Dictionary, auto_play := false) -> void:
	if padel == null:
		padel = PadelDoor.new()
		padel.name = "PadelDoor"
		padel.hud = hud
		padel.radio = radio
		padel.wallet = wallet
		add_child(padel)
		padel.covered.connect(func(on: bool) -> void: set_city_drawn(not on))
		padel.done.connect(_on_padel_done)
	padel.log_on = flags.padel_log or flags.trend_log
	padel.auto_play = auto_play or flags.autopilot
	padel.offer_3d = flags.padel_3d or PadelDoor.offers_3d(settings.padel_3d, quality)
	padel.straight_3d = flags.padel_3d and flags.padel_flag >= 0.0
	padel.flags = flags
	padel.quality = quality
	hud.release_all(); hud.visible = false  # let go first: a brake held here would reverse the empty car afterwards
	padel.enter(info)
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	car.process_mode = Node.PROCESS_MODE_DISABLED
	if heli != null:
		_padel_heli_mode = heli.process_mode
		heli.process_mode = Node.PROCESS_MODE_DISABLED


func _on_padel_done(g_us: int, g_them: int, stats: Dictionary) -> void:
	hud.visible = not flags.hide_hud
	car.process_mode = Node.PROCESS_MODE_INHERIT
	if heli != null:
		heli.process_mode = _padel_heli_mode
	_cut_camera()
	if flags.padel_flag >= 0.0:
		print("padel: --padel-match over, games %d:%d" % [g_us, g_them])
		get_tree().quit()
		return
	if trend_job != null:
		trend_job.arcade_done(g_us, g_them, stats)


## Why nothing may start now ("" when free): the first gate that holds, for --stories-log.
## Nothing else on: no title, bench, guide, card, call, ride, job, race; on the ground by default.
## `ringing_ok`: a rescue call still ringing (not answered) does not count (the questline friend);
## `player`: a player's own start (PT-72) waits for loading and the camera, not the offer cooldowns.
func _free_block(ringing_ok := false, guide_ok := false, player := false, closing: Activity = null, air_ok := false) -> String:
	if player and (not _started or (moments != null and moments.playing()) or (police != null and police.chasing())): return "loading, camera moment or chase"
	if club != null and club.inside:
		return "club inside"
	if lounge != null and lounge.inside:
		return "lounge inside"
	if venues.inside_name() != "":
		return venues.inside_name() + " inside"
	if title != null or _phone_bench or _bench_ghost != null:
		return "title/bench"
	# First hour, step 3: the guide holds the friends' calls until 3 First steps (or 3 minutes of play,
	# F 2026-11-22: a player who skips the steps gets the calls too),
	# then one new friend at a time (first10.gd `friends_wait`); before, it held them all its run.
	if first10 != null and first10.friends_wait() and not guide_ok:
		return "first-10 guide"
	if not ringing_ok and not player and not hud.offer_ok():  # a call's gap: activity.gd `_ring_turn`
		return "HUD offer pacing (settle, spacing, quiet or quest/chase)"
	# Any card on screen, and the rescue line's call just come to the context button (the director's
	# `call_fresh`) unless `ringing_ok`; its card or run is the director's (`activities.busy` below).
	if (hud.cards_up() and (closing == null or not hud.card_is(closing))) or (activities.call_fresh() and not ringing_ok):
		return "a card or a rescue call is up"
	if closing == null and ((rides != null and rides.busy()) or (jobs != null and activities.job_on()) or (trend_job != null and trend_job.busy())):
		return "ride/job/trend job busy"
	if closing == null and activities.busy():
		return activities.busy_tag() + " busy"
	if not player and activities.automatic_offers_held():
		return "a taken order is on its way"
	if (flying and not air_ok) or car.in_water:
		return "in the air or in water"
	return ""


# --- the night racing club -------------------------------------------------------------------

## Puts the car at `at` heading `yaw` at once (the meet's START DRAG), the camera cut with it.
func _place_car(at: Vector3, yaw: float) -> void:
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), at + Vector3(0, 0.05, 0)))
	_cut_camera()
	print("teleport: the car to %.0f, %.0f" % [at.x, at.z])


# --- the activities' wiring (TD-4 b, docs/design/wiring-out-of-main.md) ------------------------

## The ctx (game_ctx.gd) filled from main's fields as they are now, just before an activity installs
## itself: each one sees what exists at its place in the build, as when main.gd wired it by hand.
func _build_ctx() -> GameCtx:
	_ctx.flags = flags
	_ctx.settings = settings
	_ctx.hud = hud
	_ctx.dialogue = dialogue
	_ctx.bubbles = bubbles
	_ctx.wallet = wallet
	_ctx.map = map; _ctx.soft_things = soft_things
	_ctx.radio = radio
	_ctx.city_sounds = city_sounds
	_ctx.sfx = sfx
	_ctx.missions = missions
	_ctx.graph = graph
	_ctx.traffic = traffic
	_ctx.place_car = _place_car; _ctx.fcam = fcam; _ctx.walkers = walkers; 
	_ctx.lend_view = func(v: int) -> void: _view_lent = v >= 0; _set_view(v if v >= 0 else settings.camera_view, false, false); _keep.borrowed = _view_lent and fcam.eyed()  # below 0: the player's own back
	_ctx.car_view = func() -> float: return fcam.start_from(base_size, true, false)  # a line of its own: a lambda takes the rest of its line
	_ctx.jobs = jobs
	_ctx.rides = rides
	_ctx.police = police
	_ctx.rivals = rivals
	_ctx.weather = weather; _ctx.life = life; _ctx.crowds = crowds
	_ctx.notes = notes
	_ctx.storefronts = storefronts
	_ctx.car = car
	_ctx.heli = heli
	_ctx.tod = tod
	_ctx.ground_mat = map.flat_material  # the city's own: a prebuilt one brings another than the first
	_ctx.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true, 0.0]
		return [car.global_position, car.vel.length() * 3.6, false, float(car.forward_speed)]
	_ctx.hour = func() -> float: return float(tod.local_clock()["hour"])
	_ctx.life_hour = func() -> float: return life.hour_now() if life != null else 12.0
	_ctx.seen = func(p: Vector3) -> bool: return cam.is_position_in_frustum(p)
	_ctx.take_off = func() -> void: _take_off(Heli.CRUISE)
	_ctx.focus = func() -> Vector3: return cam_focus
	_ctx.focus_at = func(p: Vector3) -> void: cam_focus = p
	_ctx.night_now = func() -> void: _story_skip_to(22.0)
	_ctx.pause = _pause
	_ctx.quality = func() -> int: return quality
	_ctx.cut_view = _cut_camera; _ctx.venue_lens = func(c: Camera3D, xf: Transform3D, fov: float) -> void: eyes.venue_lens(c, sun, quality, xf, fov); cam_yaw = rad_to_deg(xf.basis.get_euler().y)
	return _ctx


## An activity of the kit builds itself: it wires itself from the ctx (`install`; null when it is off
## for this run, as --crawl=0), goes under `parent` (at `index` when given: the order of the frames)
## and sets itself up (`setup_in`).
func _install(a: Activity, parent: Node, index := -1) -> Activity:
	if not a.install(_build_ctx()):
		a.free()
		return null
	parent.add_child(a)
	if index >= 0:
		parent.move_child(a, index)
	a.setup_in(_ctx)
	return a


## It joins the director, then wires what follows the join (`joined`: its test starts too).
## `world_test`: its own test for everything outside the kit, as `activities.add` takes it (none:
## the director's `world_free`). The order of the joins is the director's order: M and K, the ✕,
## the arrow and the stop assist ask the first one first.
func _add(a: Activity, world_test := Callable()) -> Activity:
	if a == null:
		return null
	activities.add(a, world_test)
	a.joined(_ctx)
	return a


## Both at once, for an activity whose setup and join come together (most of them).
func _join(a: Activity, parent: Node, world_test := Callable()) -> Activity:
	return _add(_install(a, parent), world_test)


# --- dead electric cars ----------------------------------------------------------------------

## The EV tow's own test for everything outside the kit (ev_tow.gd wires itself; this tests
## main.gd's own state, so it stays here until TD-1's end): nothing outside the kit is on: no
## title, bench, guide, card, rescue call, ride, job or race, and not the quiet time after a
## finish (TD-3; the director adds: no other activity of the kit, the rescue line's card and run
## among them). The air is fine. The guide's spacing of friends doesn't hold `a` in 112's turn (`came_forward`).
func _ev_free(a: Activity = null) -> bool:
	if club != null and club.inside:
		return false
	if title != null or _phone_bench or _bench_ghost != null:
		return false
	if first10 != null and first10.friends_wait() and not (a != null and a.came_forward):
		return false
	if hud.cards_up() or activities.call_fresh() or hud.offers_quiet():
		return false
	if (rides != null and rides.busy()) or (jobs != null and activities.job_on()) or (trend_job != null and trend_job.busy()):
		return false
	return flying or not car.in_water


# --- the vintage-tram loop --------------------------------------------------------------------

## The old tram (old_tram.gd) on the trams' tracks, after the buses. None with --no-traffic.
func _build_old_tram(world: Node3D) -> void:
	if trams == null:
		return
	old_tram = OldTram.new()
	old_tram.name = "OldTram"
	old_tram.trams = trams
	old_tram.sfx = sfx
	old_tram.dialogue = dialogue
	old_tram.egg_book = egg_book
	old_tram.log_on = flags.tram_log
	old_tram.clock = tod.local_clock
	old_tram.calendar = _crowd_calendar
	old_tram.focus = func() -> Vector3: return cam_focus
	old_tram.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	old_tram.probe = _egg_state
	world.add_child(old_tram)
	old_tram.setup()
	if sfx != null:
		trams.old_bell.connect(func(at: Vector3) -> void: sfx.play_at("old_tram_bell", at))
	if flags.old_tram_flag != "":
		old_tram.force(Vector2(car.global_position.x, car.global_position.z))


## The guards' cart on the campus's ring (campus_cart.gd); its lines in the crowds' log (--night-log).
func _build_campus_cart(world: Node3D) -> void:
	if flags.solo_site != "":
		return  # a landmark alone (--solo): no cart driving through its turntable
	campus_cart = CampusCart.new()
	campus_cart.name = "CampusCart"
	campus_cart.map = map
	campus_cart.dialogue = dialogue
	campus_cart.log_on = flags.night_log
	campus_cart.focus = func() -> Vector3: return cam_focus
	campus_cart.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true]
		return [car.global_position, car.vel.length() * 3.6, false]
	world.add_child(campus_cart)
	campus_cart.setup()


## --old-tram=follow: the car (no collisions) kept 22 m behind the old set's tail on its rails,
## facing along them, so the view goes with it and E39's count runs.
func _old_tram_follow_frame() -> void:
	if old_tram == null or old_tram.tram == null:
		return
	var t: Trams.Tram = old_tram.tram
	var back := Trams.length_of(t) + 22.0
	var p := trams.body_point(t, back)
	var q := trams.body_point(t, back - 4.0)
	var dir := (q - p).normalized() if q.distance_to(p) > 0.01 else t.dir
	car.collision_layer = 0
	car.collision_mask = 0
	car.global_position = Vector3(p.x, t.pos.y + 0.5, p.y)
	car.rotation = Vector3(0.0, atan2(-dir.x, -dir.y), 0.0)
	car.vel = Vector3(dir.x, 0.0, dir.y) * t.v
	car.forward_speed = t.v
	car.target_dir = Vector3.ZERO
	car.throttle = 0.0
	cam_focus = car.global_position


# --- loop MW-4: everyday life and trends -------------------------------------------------------

## Everyday life (city_life.gd) at the notebook's places, after the crowds (the trend queues are
## their sites) and the sound; the "Na czasie" job (trend_job.gd) beside the side jobs. None with
## --life=0 or without the notebook's places.
func _build_city_life(data: Dictionary, world: Node3D) -> void:
	if flags.life_flag == 0 or notes == null or not notes.ready_ok:
		return
	life = CityLife.new()
	life.use_flags(flags); dialogue.city_life = life  # --scoot-gang (videos); Fat Thursday for KEBAB FM
	life.name = "CityLife"
	life.map = map
	life.dialogue = dialogue
	life.sfx = sfx
	life.walkers = walkers
	life.egg_book = egg_book
	life.wallet = wallet
	life.hud = hud
	life.car = car
	life.amount = float(flags.life_flag) * Tiers.people(quality)
	life.dogs_log = flags.dogs_log
	life.trend_log = flags.trend_log
	life.life_log = flags.life_log
	life.blvd_t0 = flags.blvd_t0
	life.pedzik_on = not flags.no_parodies
	# Loop couriers: the kerb riders ride the lane graph; the couriers wait at the kebab stands; the
	# courier race's challenger is one of them.
	life.graph = graph
	life.pedzik_log = flags.pedzik_log
	life.kerb_close = flags.pedzik_kerb
	if jobs != null:
		life.stands = jobs.stand_frames()
		jobs.courier.life = life
	life.soak = flags.life_soak
	life.zajac_rig = flags.zajac_flag and flags.autopilot
	life.armchair_flag = flags.armchair_flag  # loop jobs-2
	life.trend_day_flag = flags.trend_day_flag
	life.clock = tod.local_clock
	life.calendar = _crowd_calendar
	life.focus = func() -> Vector3: return cam_focus
	life.vehicle = func() -> Array:
		if flying:
			return [heli.global_position, heli.speed() * 3.6, true, heli.rotation.y, heli.global_position.y - map.ground_height(heli.global_position.x, heli.global_position.z)]
		return [car.global_position, car.vel.length() * 3.6, false, car.rotation.y, 0.0, car.vel]
	life.probe = _egg_state
	if traffic != null:
		life.on_screen = traffic.on_screen
		life.view = traffic  # loop MW-4's cost cut: its view rectangle for who is on screen
		# Traffic reactions to the player also reach nearby dogs.
		traffic.blocked_by_player.connect(func(d): life.horn(d.pos))
		traffic.bumped_driver.connect(func(d): life.horn(d.pos))
	# Sessions played: the trend cycle's day without Live (saved like the rest of the keep).
	life.session = int(wallet.keep.get("life_sessions", 0))
	wallet.keep["life_sessions"] = life.session + 1
	wallet.save()
	world.add_child(life)
	await life.setup(notes.places, data, Exposure.place_owner_seed(4404, 37))
	await LoadYield.tick("life.setup")
	# The Wiralek slots' doors: the trend queues' (crowds.gd), else the places themselves.
	var at := {}
	for p: Dictionary in notes.places:
		at[str(p["id"])] = p["at"]
	for id: String in CityLife.SLOTS:
		var door: Vector2 = at.get(id, Vector2.INF)
		var out := Vector2.DOWN
		if crowds != null and crowds.by_id.has(id):
			var site: Dictionary = crowds.sites[crowds.by_id[id]]
			door = site["door"]
			out = site["out"]
		life.slot_doors.append(door)
		life.slot_out.append(out)
	if crowds != null:
		crowds.trend = life.trend_queue
		if city_sounds != null:
			for id: String in Crowds.TRENDS:
				if crowds.by_id.has(id):
					var site: Dictionary = crowds.sites[crowds.by_id[id]]
					var d2: Vector2 = site["door"]
					city_sounds.add_crowd(id, "queue", Vector3(d2.x, map.ground_height(d2.x, d2.y), d2.y),
							func() -> bool: return int(site["n"]) >= 2)
	if rides != null:
		rides.hurry_to = life.hurry_target
	# The "Na czasie" job (trend_job.gd) wires itself; none without the side jobs. The director
	# counts it among the activities (one of the kit at a time); the job's own `_free` holds every
	# rule for what is outside the kit, so its test here is "yes". The padel court and the egg
	# are main.gd's own, so their hooks stay here.
	trend_job = _join(TrendJob.new(), self, func() -> bool: return true) as TrendJob
	if trend_job != null:
		trend_job.enter_padel = _enter_padel
		if flags.padel_flag >= 0.0:
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				_enter_padel({"partner": "Kuba", "rivals": TrendJob.ARCADE_RIVALS, "hour": flags.padel_flag, "seed": flags.padel_seed, "indoor": flags.padel_hall}, not flags.padel_hand))
		trend_job.egg = func(id: String) -> bool: return egg_book != null and egg_book.fire(id, _egg_state())
	# The Tajny klient opening (tajny_klient.gd) wires itself; while it is on, its story has DŻEMINI.
	tajny = _join(load("res://scripts/tajny_klient.gd").new(), world)
	activities.opening_caller = tajny
	if tajny != null: tajny.place_car = _place_car; tajny.free_spot = _free_car_spot; tajny.tasting2 = func() -> bool: return settings.tasting2 or flags.tasting2  # the race back's grid by the Palm (as the meet's)
	if tajny != null and tajny.on and trend_job != null: trend_job.dz_off = true
	if flags.zajac_flag or flags.trend_job_flag > 0 or flags.armchair_flag or flags.dzemini_flag:
		_life_start.call_deferred()


## --zajac: the car on the lane nearest Kolka's start; --trend-job=N: by slot N with its request
## (once the city has its first tick).
func _life_start() -> void:
	await get_tree().create_timer(1.5).timeout
	if flags.zajac_flag and notes != null and notes.by_id.has("kolka_start"):
		# Where the club gathers (its route's start, on the boulevard), once the index is built.
		var waited := 0.0
		while life.kolka_start_at() == Vector2.INF and waited < 20.0:
			await get_tree().create_timer(0.5).timeout
			waited += 0.5
		var at: Vector2 = life.kolka_start_at()
		if at == Vector2.INF:
			at = notes.places[notes.by_id["kolka_start"]]["at"]
		_put_car_near(at, 80.0)
		print("life: --zajac: the car at %.0f, %.0f (Kolka's start %.0f m away), %s" % [car.global_position.x, car.global_position.z,
				Vector2(car.global_position.x, car.global_position.z).distance_to(at), life.life_summary()])
	if flags.armchair_flag:
		# Loop jobs-2: once his way is known, the car on the lane nearest the armchair man.
		var waited_a := 0.0
		while (life.get("_arm") as Dictionary).is_empty() and waited_a < 30.0:
			await get_tree().create_timer(0.5).timeout
			waited_a += 0.5
		var pose: Array = life.armchair_pose()
		var ap: Vector3 = pose[0]
		if ap == Vector3.INF:
			print("life: --armchair: no way on %s" % CityLife.ARMCHAIR_STREET)
		else:
			_put_car_near(Vector2(ap.x, ap.z), 60.0)
			cam_focus = car.global_position
			print("life: --armchair: the man at %.0f, %.0f, the car %.0f m from him" % [ap.x, ap.z,
					Vector2(car.global_position.x, car.global_position.z).distance_to(Vector2(ap.x, ap.z))])
	if flags.dzemini_flag and trend_job != null and crowds != null and crowds.by_id.has(Crowds.DZEMINI_ID):
		trend_job.dz_done = true
		crowds.dzemini_mlask()
		var dsite: Dictionary = crowds.sites[crowds.by_id[Crowds.DZEMINI_ID]]
		_put_car_near(dsite.get("door", dsite["at"]), 40.0)
		print("trend job: --dzemini: the MLASK on DŻEMINI, the car %.0f m from its door" % [
				Vector2(car.global_position.x, car.global_position.z).distance_to(dsite.get("door", dsite["at"]))])
	if flags.trend_job_flag > 0 and trend_job != null:
		var i := flags.trend_job_flag - 1
		if flags.trend_job_flag == 6:
			# "Mlask" (G5): Kebabulo's van parked by the car, his request at once (KUKŁA by Nowy
			# Świat if no Wiralek slot is new enough).
			if crowds != null and crowds.by_id.has(Crowds.KUKLA[1]):
				_put_car_near(crowds.sites[crowds.by_id[Crowds.KUKLA[1]]]["door"], 120.0)
			life.tick(0.0)
			if not trend_job.offer_mlask(true):
				print("trend job: --trend-job=6: no request (no van spot or new place)")
			return
		if flags.trend_job_flag == 8:
			# "Dżemini" (G5b): Kebabulo's call at once, the car by DŻEMINI KEBAB on Świętokrzyska.
			if crowds != null and crowds.by_id.has(Crowds.DZEMINI_ID):
				_put_car_near(crowds.sites[crowds.by_id[Crowds.DZEMINI_ID]]["at"], 80.0)
			life.tick(0.0)
			await get_tree().create_timer(1.0).timeout
			if not trend_job.offer_dzemini(true):
				print("trend job: --trend-job=8: no request (no shop door, kerb or van spot)")
			return
		if flags.trend_job_flag == 9:
			# "Kawowy rajd" (coffee_run.gd): the car near the ROWERILO dock in Powiśle, Zuzia's call at once.
			_put_car_near(CoffeeRun.DOCK, 80.0)
			life.tick(0.0)
			if not trend_job.offer_kawa_call(true):
				print("trend job: --trend-job=9: no request (a café has no position)")
			return
		if flags.trend_job_flag == 7:
			# "Czwarty" at WTS DeSki's padel courts (landmarks.gd DESKI), whatever the clock.
			life.tick(0.0)
			if not trend_job.offer_deski_call(true):
				print("trend job: --trend-job=7: no request (no kerb or door fits)")
			return
		if flags.trend_job_flag == 5 and crowds != null and crowds.by_id.has(Crowds.PADEL_ID):
			var cd: Vector2 = crowds.sites[crowds.by_id[Crowds.PADEL_ID]]["door"]
			_put_car_near(cd, 60.0)
			life.tick(0.0)
			if not trend_job.offer_czwarty():
				print("trend job: --trend-job=5: no request (no kerb or door fits)")
			return
		if flags.trend_job_flag == 4 and crowds != null and crowds.by_id.has(Crowds.PISTACJA_ID):
			# The limited drop at PISTACJA, whatever the clock (no "sold out").
			var pd: Vector2 = crowds.sites[crowds.by_id[Crowds.PISTACJA_ID]]["door"]
			_put_car_near(pd, 60.0)
			life.tick(0.0)
			trend_job.force_drop = true
			if not trend_job.offer_drop():
				print("trend job: --trend-job=4: no request (no kerb or door fits)")
			return
		var door: Vector2 = life.slot_doors[i] if i < life.slot_doors.size() else Vector2.INF
		if door == Vector2.INF:
			push_warning("--trend-job=%d: no such slot" % flags.trend_job_flag)
			return
		_put_car_near(door, 60.0)
		life.tick(0.0)
		if not trend_job.offer(i):
			print("trend job: --trend-job=%d: no request (the slot is on day %d)" % [flags.trend_job_flag, int(life.slots_now[i]["day"])])


## --crowd= × the level's share.
func _crowd_scale() -> float:
	return float(flags.crowd_flag) * Tiers.people(quality)


## The crowds' calendar: Live or not, the month and date, the look, rain, and the sunset's hour
## (Live: of its date, found once a day; the fixed looks: the Dusk look's 19:30).
func _crowd_calendar() -> Dictionary:
	var live := tod.mode == TimeOfDay.LIVE
	var month := 7
	var ymd := 0
	var sunset := 19.5
	if live:
		var t := tod.now_utc()
		var off := TimeOfDay.warsaw_offset(t)
		var d := Time.get_datetime_dict_from_unix_time(int(t) + off)
		month = int(d["month"])
		ymd = int(d["year"]) * 10000 + month * 100 + int(d["day"])
		if not _sunsets.has(ymd):
			# The first minute after 15:00 (Warsaw) with the sun under the horizon.
			var noon := t - (float(d["hour"]) * 3600.0 + float(d["minute"]) * 60.0 + float(d["second"]))
			var h := 15.0
			while h < 23.0 and TimeOfDay.sun_position(noon + h * 3600.0).x > 0.0:
				h += 1.0 / 12.0
			_sunsets[ymd] = h
		sunset = float(_sunsets[ymd])
	return {"live": live, "month": month, "date": ymd, "look": TimeOfDay.NAMES[tod.mode], "rain": weather.state != 0,
			"sunset": sunset}


## The places.json id of a club for --club= (an id, or a name: "smoła", "Jasna 0").
func _club_id(name: String) -> String:
	var want := Notebook.norm(name)
	var book := Notebook.new()
	var id := ""
	if book.load_places():
		for p: Dictionary in book.places:
			if not "club" in p.get("tags", []) and str(p["id"]) != Crowds.ROOF_ID:
				continue
			if str(p["id"]) == name or Notebook.norm(str(p["id"])) == want or Notebook.norm(str(p["name_pl"])) == want:
				id = str(p["id"])
	book.free()
	return id


## --club=, before the city opens: the sectors round the club first (as --place=).
func _club_start() -> void:
	if club_flag == "":
		return
	var id := _club_id(club_flag)
	if id == "":
		push_warning("--club=%s: no such club in places.json" % club_flag)
		return
	club_flag = id
	var book := Notebook.new()
	if book.load_places():
		var near: Array = book.places[book.by_id[id]]["near"]
		var at := Notebook.project([52.234, 21.024], float(near[0]), float(near[1]))
		start_at = Vector3(at.x, 0.0, at.y)
	book.free()


## The car on the lane nearest the club's door, facing along it.
func _put_at_club(id: String) -> void:
	if crowds == null or not crowds.by_id.has(id):
		push_warning("--club=%s: no crowd there" % id)
		return
	var site: Dictionary = crowds.sites[crowds.by_id[id]]
	var door: Vector2 = site["door"]
	var spot := Vector3(door.x, map.ground_height(door.x, door.y), door.y)
	var yaw := car.rotation.y
	var lane := _lane_spot(spot, yaw)
	if not lane.is_empty() and Vector2((lane[0] as Vector3).x, (lane[0] as Vector3).z).distance_to(door) < 60.0:
		spot = lane[0]
		yaw = lane[1]
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))
	cam_focus = car.global_position
	print("night: --club=%s: the car at %.0f, %.0f, %.0f m from the door" % [id, spot.x, spot.z, Vector2(spot.x, spot.z).distance_to(door)])


## --place=<id>, before the city opens: start where places.json's hint says, so the sectors
## round the place are built first (the exact spot comes after, _put_at_place).
func _place_start() -> void:
	if flags.place_flag == "":
		return
	var book := Notebook.new()
	if book.load_places() and book.by_id.has(flags.place_flag):
		var near: Array = book.places[book.by_id[flags.place_flag]]["near"]
		var at := Notebook.project([52.234, 21.024], float(near[0]), float(near[1]))
		start_at = Vector3(at.x, 0.0, at.y)
	else:
		push_warning("--place=%s: no such place in places.json" % flags.place_flag)
	book.free()


## The car on the lane nearest the place when that is inside its radius, else on the place.
func _put_at_place(id: String) -> void:
	if not notes.by_id.has(id):
		return
	var place: Dictionary = notes.places[notes.by_id[id]]
	var at: Vector2 = place["at"]
	var spot := Vector3(at.x, map.ground_height(at.x, at.y), at.y)
	var yaw := car.rotation.y
	var lane := _lane_spot(spot, yaw)
	if not lane.is_empty() and Vector2((lane[0] as Vector3).x, (lane[0] as Vector3).z).distance_to(at) < float(place["radius"]) * 0.8:
		spot = lane[0]
		yaw = lane[1]
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))
	cam_focus = car.global_position
	print("notes: --place=%s: the car at %.0f, %.0f, %.0f m from the place" % [id, spot.x, spot.z, Vector2(spot.x, spot.z).distance_to(at)])


# --- loop MW-6: the eggs in the notebook, KASETA and Fotka ----------------------------

## The egg cards (egg_book.gd), the time tape (tape.gd), and the photo
## mode (fotka.gd): built after the notebook (they stand on its places), each checked at 2 Hz;
## their pages are the notebook's three extra chips.
func _build_moments(data: Dictionary, world: Node3D) -> void:
	var places := {}
	if notes != null:
		for p: Dictionary in notes.places:
			places[str(p["id"])] = p["at"]
	var spots: Dictionary = eggs.spots if eggs != null else {}
	egg_book = EggBook.new()
	egg_book.name = "EggBook"
	egg_book.wallet = wallet
	egg_book.hud = hud
	egg_book.radio = radio
	egg_book.log_on = flags.egg_log
	egg_book.blip = _blip_sound
	add_child(egg_book)
	if egg_book.load_eggs():
		egg_book.setup(places, spots, data)
		if eggs != null:
			eggs.book = egg_book
		egg_book.probe = _egg_state
		if flags.found_eggs != "":
			egg_book.preset(flags.found_eggs)
	napkin = Napkin.new()
	napkin.name = "Napkin"
	napkin.wallet = wallet
	napkin.hud = hud
	napkin.blip = _blip_sound
	napkin.probe = _egg_state
	napkin.skip_to = _story_skip_to; napkin.world_free = _world_free; napkin.dialogue = dialogue  # the cards; the city's words
	add_child(napkin)
	napkin.setup(places, data.get("origin", [52.234, 21.024]))
	tape = Tape.new()
	tape.name = "Tape"
	tape.wallet = wallet
	tape.hud = hud
	tape.map = map
	tape.book = egg_book
	tape.log_on = flags.tape_log
	tape.blip = _blip_sound
	tape.vhs = _vhs_pulse
	tape.state = _egg_state
	world.add_child(tape)
	if tape.setup(places):
		egg_book.tape = tape
		tape.probe = func() -> Array:
			return [_vehicle_position(), (heli.speed() if flying else car.vel.length()) * 3.6, flying,
					title != null or _phone_bench or (fotka != null and fotka.is_open()) or bool(hud.quest_on.call())]  # no KASETA during a job
		hud.context_pressed.connect(tape.on_context)
	fotka = Fotka.new()
	fotka.name = "Fotka"
	fotka.wallet = wallet
	fotka.hud = hud
	fotka.map = map
	fotka.world = world
	fotka.main_cam = cam
	fotka.log_on = flags.photo_log
	fotka.blip = _blip_sound
	fotka.pt = hud.pt
	fotka.safe = hud.safe_rect()
	fotka.look = _look_now
	for c in cam.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).material_override == post_mat:
			fotka.post_quad = c
	add_child(fotka)
	fotka.setup(places, spots)
	fotka.closed.connect(_on_fotka_closed)
	promo = PromoMode.new()
	promo.name = "PromoMode"
	promo.game = self
	add_child(promo)
	promo.set_process(false)
	promo.set_process_input(false)
	promo.set_on(settings.promo or flags.promo_flag != "")
	promo.use_flag(flags.promo_flag)
	if hud.settings_panel != null:
		var page: Control = hud.settings_panel.get("notebook_page")
		hud.settings_panel.set("notebook_eggs", egg_book)
		hud.settings_panel.set("notebook_tape", tape)
		hud.settings_panel.set("notebook_kadr", fotka); hud.settings_panel.set("notebook_napkin", napkin)
		if page != null:
			page.eggs = egg_book
			page.tape = tape
			page.kadr = fotka; page.napkin = napkin
	if flags.egg_flag != "" or flags.tape_flag != "" or flags.fotka_flag:
		_moment_at = 1.0


## Loop 3h slice 1: the districts (districts.gd) on the notebook's places, checked at 3 Hz through
## the notebook's probe; their "?" marks join the notebook's (notebook.gd `extra_marks`).
func _build_districts() -> void:
	districts = Districts.new()
	districts.name = "Districts"
	districts.wallet = wallet
	districts.hud = hud
	districts.log_on = flags.districts_log
	districts.blip = _blip_sound
	if sfx != null:
		districts.entered.connect(sfx.set_district)
	districts.force_card = flags.district_card
	add_child(districts)
	var points := {}
	if notes != null:
		for p: Dictionary in notes.places:
			points[str(p["id"])] = p["at"]
	if not districts.setup(points):
		return
	if flags.districts_spec != "":
		districts.preset(flags.districts_spec)
	if notes != null:
		districts.probe = notes.probe
		notes.extra_marks = districts.marks
	if flags.districts_log:
		print("districts: %s" % districts.summary())


## The first-10 polish: the mixtapes (cassettes.gd) on their landmarks' roofs (the rescue's
## flat-roof spots), picked up from the helicopter; each opens the next PÓŁNOC FM track.
func _build_cassettes(world: Node3D) -> void:
	cassettes = Cassettes.new()
	cassettes.name = "Cassettes"
	cassettes.wallet = wallet
	cassettes.hud = hud
	cassettes.radio = radio
	cassettes.world = null if flags.hide_hud else world  # not drawn in a picture or a film of the city
	cassettes.blip = _blip_sound
	add_child(cassettes)
	if not cassettes.load_data():
		return
	cassettes.place_all(missions.places.roof_spot)
	if notes != null:
		cassettes.probe = notes.probe


## Loop 3h slice 2: the 20 Syrenki (syrenki.gd) on the notebook's places and the lane graph; the
## find is checked at 5 Hz through the notebook's probe.
func _build_syrenki(world: Node3D) -> void:
	syrenki = Syrenki.new("s05_kasa" if flags.is_powisle_reel() else "")
	syrenki.name = "Syrenki"
	syrenki.wallet = wallet
	syrenki.hud = hud
	syrenki.districts = districts
	syrenki.world = world
	syrenki.log_on = flags.syrenki_log
	syrenki.blip = _blip_sound
	add_child(syrenki)
	var points := {}
	if notes != null:
		for p: Dictionary in notes.places:
			points[str(p["id"])] = p["at"]
	if not syrenki.load_data(points):
		return
	if graph != null:
		syrenki.place_all(map, graph)
	if flags.syrenki_spec != "":
		syrenki.preset(flags.syrenki_spec)
	if notes != null:
		syrenki.probe = notes.probe
	if flags.syrenka_flag != "":
		var parts := flags.syrenka_flag.split(":")
		var i := syrenki.index_of(parts[0])
		var back := float(parts[1]) if parts.size() > 1 else 25.0
		var spot := syrenki.drive_in(graph, i, back) if i >= 0 else []
		if spot.is_empty():
			push_warning("--syrenka=%s: no such Syrenka or no street" % flags.syrenka_flag)
		else:
			car.relocate(Transform3D(Basis(Vector3.UP, spot[1]), spot[0]))
			cam_focus = car.global_position
			print("syrenki: --syrenka=%s: the car at %.1f, %.1f facing it" % [flags.syrenka_flag, car.global_position.x, car.global_position.z])


## --syrenka=<id|n>, before the city opens: start at the Syrenka's anchor (map-free), so the
## sectors round it are built first (the exact spot comes after, _build_syrenki).
func _syrenka_start() -> void:
	if flags.syrenka_flag == "":
		return
	var sy := Syrenki.new()
	if sy.load_data():
		var i := sy.index_of(flags.syrenka_flag.get_slice(":", 0))
		if i >= 0 and sy.entries[i]["anchor"] != Vector2.INF:
			var at: Vector2 = sy.entries[i]["anchor"]
			start_at = Vector3(at.x, 0.0, at.y)
	sy.free()


## Beta radio: the RADIO chip follows the station: its name, its colour, the next key.
func _on_station_changed(_index: int, info: Dictionary) -> void:
	hud.set_radio_name(radio.label(), str(info.get("freq", "")))
	hud.set_radio_skip(radio.can_skip())
	hud.set_radio_colour(info.get("colour", Color.WHITE) if not info.is_empty() else Color("#c9c4d8"))


## Beta radio (2026-11-02): when the title goes, the host says good morning (or evening) to
## Warsaw with the weather and the temperature for the game's hour and month, 4 s after the
## station's caption; the text keeps the host's driving quiet (dialogue.greet), later launches' clips play anyway.
func _radio_greeting() -> void:
	# F (2026-11-02): only on the first start and after a new game (the same launches as the
	# opening flyover: the first-10 guide is due), never on every launch.
	# F (2026-11-05): every later launch gets her spoken greeting (greeting_clips.gd) instead; the
	# first start and a new game keep the opening line only.
	var later := first10 == null or not first10.opening
	await get_tree().create_timer(4.0).timeout
	if not is_inside_tree() or radio == null or dialogue == null:
		return
	if hud.messages.opening_broadcast_quiet():
		return
	var st := _egg_state()
	var day: int = int(st["date"]) % 100 if int(st["date"]) > 0 else int(Time.get_date_dict_from_system()["day"])
	if not later:
		dialogue.greet(float(st["hour"]), bool(st["rain"]), int(st["month"]), day)
		return
	# Her voice is KEBAB FM's: another station (or none) stays quiet.
	if radio.station < 0 or str(radio.stations[radio.station]["id"]) != "nocna_fm":
		return
	var clips := GreetingClips.new()
	add_child(clips)
	if clips.start(radio, dialogue.greeting_parts(float(st["hour"]), bool(st["rain"]), int(st["month"]), day)):
		dialogue.greet(float(st["hour"]), bool(st["rain"]), int(st["month"]), day)
	else:
		clips.queue_free()


## The eggs' probe (egg_book.gd `tick`, tape.gd's E36/E37): the vehicle and the game clock.
func _egg_state() -> Dictionary:
	var pos := _vehicle_position()
	var c := tod.local_clock()
	var live := tod.mode == TimeOfDay.LIVE
	var ymd := 0
	var month := 7
	if live:
		var t := tod.now_utc()
		var d := Time.get_datetime_dict_from_unix_time(int(t) + TimeOfDay.warsaw_offset(t))
		ymd = int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])
		month = int(d["month"])
	var roof := 0.0
	if flying:
		roof = heli.surface - map.ground_height(pos.x, pos.z)
	var station := ""
	if radio.station >= 0 and radio.station < radio.stations.size():
		station = str(radio.stations[radio.station]["id"])
	return {"pos": pos, "kmh": (heli.speed() if flying else car.vel.length()) * 3.6, "flying": flying,
			"alt": heli.global_position.y - map.ground_height(pos.x, pos.z) if flying else 0.0,
			"skids": heli.height_above if flying else 0.0, "roof": roof,
			"away": title != null or _phone_bench or venues.inside_name() != "" or (fotka != null and fotka.is_open()),
			"look": TimeOfDay.NAMES[tod.mode], "hour": float(c["hour"]), "weekday": int(c["weekday"]), "month": month,
			"live": live, "sun": tod.sun_elevation, "rain": weather.raining(), "station": station, "date": ymd,
			"roadworks": eggs.barrier_street if eggs != null else "", "crowds": _crowd_levels(), "paint": str(wallet.paint)}


## The crowds' levels for the eggs (crowds.gd's, loop MW-4: and city_life.gd's).
func _crowd_levels() -> Dictionary:
	var out: Dictionary = crowds.levels.duplicate() if crowds != null else {}
	if life != null:
		out.merge(life.levels, true)
	return out


## The time of day's look for a Kadr: Day, Dusk or Night (Live by the sun's height).
func _look_now() -> String:
	if tod.mode != TimeOfDay.LIVE:
		return TimeOfDay.NAMES[tod.mode]
	if tod.sun_elevation > 6.0:
		return "Day"
	return "Dusk" if tod.sun_elevation > -6.0 else "Night"


## KASETA: the VHS overlay for `seconds`, then the setting again.
func _vhs_pulse(seconds: float) -> void:
	if Access.calm:
		return  # access.gd: no flashing
	_vhs_until = _clock + seconds
	_set_vhs(true)


func _kadr_index(f: Node, key: String) -> int:
	var spots: Array = f.get("spots")
	for i in spots.size():
		if str(spots[i]["id"]) == key:
			return i
	if key.is_valid_int() and int(key) >= 1 and int(key) <= spots.size():
		return int(key) - 1
	return -1


## The --egg, --tape and --fotka moments, a second into the run (the city's time and the radio
## are set by then), and the --egg rig after.
func _moment_frame(dt: float) -> void:
	if _vhs_until >= 0.0 and _clock >= _vhs_until:
		_vhs_until = -1.0
		_set_vhs(false)
	if _moment_at >= 0.0:
		_moment_at -= dt
		if _moment_at < 0.0:
			_start_moment()
	if not _egg.is_empty() and _rig_t >= 0.0:
		if harness != null: harness._egg_rig(dt)
	if fotka != null and fotka.is_open() and fotka_shot >= 0.0:
		fotka_shot -= dt
		if fotka_shot < 0.0:
			fotka.shoot()


func _start_moment() -> void:
	if not _egg.is_empty():
		if harness != null: harness._egg_place()
	# A tape egg (E36, E37) plays its then card here too.
	if flags.tape_flag != "" and tape != null:
		var i := tape.index_of(flags.tape_flag)
		if i >= 0:
			_put_car_near(tape.spots[i]["at"], 20.0)
			print("tape: --tape=%s, the car at %.1f, %.1f heading %.0f" % [flags.tape_flag, car.global_position.x, car.global_position.z,
					fposmod(rad_to_deg(car.rotation.y), 360.0)])
			tape.play(i)
		else:
			push_warning("--tape=%s: no such then card" % flags.tape_flag)
	if flags.fotka_flag and fotka != null:
		if flags.kadr_flag != "":
			var i := _kadr_index(fotka, flags.kadr_flag)
			if i >= 0:
				_put_car_near(fotka.spots[i]["at"], 60.0)
				_open_fotka()
				fotka.aim_at(i)
				if fotka_shot < 0.0:
					fotka_shot = 2.0
		else:
			_open_fotka()


## Fotka from the settings card (or --fotka): the car stopped, the HUD away.
func _open_fotka() -> void:
	if fotka == null or not _started or title != null:
		return
	car.vel = Vector3.ZERO
	car.forward_speed = 0.0
	fotka.safe = hud.safe_rect()
	fotka.pt = hud.pt
	_fotka_car = car.global_transform if not flying and not car.in_water else Transform3D.IDENTITY
	if barrier_cull != null:
		barrier_cull.show_all()
	fotka.open(_vehicle_position(), cam_yaw, camera_pitch, cam.size)


## Fotka closed (2026-11-01, F stuck in a building after a photo on the iPhone): the car back
## where it stood on dry land when Fotka opened, stopped, then the camera cut to it. The hold parks the car
## now (_read_input), so it no longer reverses while the camera is away; this is the backstop.
func _on_fotka_closed() -> void:
	if _fotka_car != Transform3D.IDENTITY and not flying:
		if flags.photo_log:
			print("fotka: car put back (it had moved %.2f m)" % car.global_position.distance_to(_fotka_car.origin))
		car.relocate(_fotka_car)
	_fotka_car = Transform3D.IDENTITY
	_cut_camera()


## The car on the lane nearest `at` (within `reach` m), else on the point itself.
func _put_car_near(at: Vector2, reach: float) -> void:
	if at == Vector2.INF:
		return
	var spot := Vector3(at.x, map.ground_height(at.x, at.y), at.y)
	var yaw := car.rotation.y
	var lane := _lane_spot(spot, yaw)
	if not lane.is_empty() and Vector2((lane[0] as Vector3).x, (lane[0] as Vector3).z).distance_to(at) < reach:
		spot = lane[0]
		yaw = lane[1]
	if flying:
		_set_flying(false)
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))
	cam_focus = car.global_position
	_cut_camera()
	if streamer != null:
		streamer.finish_view(cam_focus, cam)


# --- loop 3g-1: the police ---------------------------------------------------------------------

## The police (police.gd, docs/design/police.md): patrol cars in the traffic, the day's speed
## traps, chases that end by themselves and the pull-over. Built after the sound.
func _build_police(data: Dictionary, world: Node3D) -> void:
	police = Police.new()
	police_opts["traffic_level"] = traffic_level
	# --barriers=YYYYMMDD places the day's speed traps too (like the roadworks).
	police_opts["day"] = flags.barrier_day
	var nodes := {"map": map, "graph": graph, "traffic": traffic, "car": car, "cam": cam, "hud": hud,
			"bubbles": bubbles, "dialogue": dialogue, "wallet": wallet, "walkers": walkers, "radio": radio, "sfx": sfx,
			"jobs": jobs, "missions": missions, "tod": tod, "opts": police_opts, "pedal": flags.hold_pedal, "autopilot": flags.autopilot,
			"rivals": rivals, "ped_zones": ped_zones, "soft_things": soft_things,
			"garage_at": func() -> Vector3: return garage.at if garage != null and garage.is_shown() else Vector3.INF,
			"level_now": func() -> int: return traffic_level,
			"project": func(p: Vector3) -> Vector2: return eyes.spot(cam, p) * float(view.stretch_shrink)}
	add_child(police)
	police.chase_started.connect(func() -> void:
		if activities != null:
			activities.chase_started(); stories.withdraw_friend("a police chase"))
	police.setup(nodes, data, world)
	await LoadYield.tick("police.setup")


## The game's own options. Loop 2b: a launcher can swallow the "--" (devicectl on an iPhone):
## then they arrive among the engine's own; ours never share a name with those. Every parser of
## game flags reads this (loop G0+: the streaming flags read only the user args, so on the phone
## --stream-soak and --stream-log did nothing and the soak never ran). A release build reads none
## (release.gd: the testing flags are stripped from what players get).
static func game_args() -> PackedStringArray:
	return Release.game_args()


## Loop 2a: the saved settings (not with --nosave), then the command-line flags over them.
## Loop G1: the quality the player chose (Auto by default) and the level Auto picks here.
func _load_settings() -> void:
	settings.persistent = not flags.no_save
	settings.load_file()
	if flags._flag_lang in Lang.CODES or preload("res://scripts/lang_uk.gd").from_flag(flags._flag_lang, game_args()):
		Lang.set_code(flags._flag_lang)  # uk: the flag-only Ukrainian (lang_uk.gd), never saved
	elif Boot.title == null:
		Lang.set_code(Lang.resolve(settings.lang, Lang.launch_locale(game_args())))
	# else: the boot scene's title is up; it read the same settings, and the player may have
	# picked a language on it since (boot.gd).
	Access.apply(settings)
	if flags._flag_left_handed:
		Access.left_handed = true
	if flags._flag_color_safe:
		Access.color_safe = true
		Access.push_lights()
	if not flags._flag_size:
		base_size = FollowCamera.AERIAL_VIEW if settings.camera_view == FollowCamera.VIEW_AERIAL else settings.view
	if not flags._flag_pitch:
		camera_pitch = -settings.pitch
	top_down = fcam.set_mode(settings.camera_view if flags.camera_view < 0 else flags.camera_view) or top_down  # DEV's, --camview=, --topdown
	model_name = flags._flag_model if flags._flag_model != "" else OS.get_model_name()
	# Mac step 1 (mac_mode.gd): the iPhone app on a Mac picks and draws as a computer.
	Tiers.mac = MacMode.active()
	print(MacMode.describe())
	auto_quality = _keep.auto_level(self, Tiers.for_device(model_name, RenderingServer.get_video_adapter_name() if flags._flag_model == "" else "", OS.get_name(), Tiers.ram_gib()))
	quality_choice = flags._flag_quality if flags._flag_quality != -2 else settings.quality
	BlockSwap.launch(self)
	Models._set_road_detail(quality >= Tiers.HIGH)
	_keep.launch(self)
	Tiers.full_image = settings.image_full
	print("quality: %s · Auto picks %s for %s" % [Tiers.describe(quality_choice, quality, model_name),
			Tiers.NAMES[auto_quality], model_name])
	traffic_level = flags._flag_traffic if flags._flag_traffic >= 0 else settings.traffic
	show_perf = flags._flag_perf or settings.perf
	zone_cap_on = flags.zone_cap_flag == 1 if flags.zone_cap_flag >= 0 else settings.zone_cap
	var scheme := flags._flag_controls if flags._flag_controls >= 0 else settings.controls
	if flags._flag_fixed and scheme == Controls.POINT:
		scheme = Controls.FIXED
	controls.scheme = scheme
	follow = scheme == Controls.POINT or (scheme == Controls.CLASSIC and settings.classic_follow and not flags._flag_fixed)
	# 2026-11-01 (F): no style picker any more, always Sharp (--style= stays for tests).
	style_index = flags._flag_style if flags._flag_style >= 0 else 0
	print("settings: %s (%s)" % [settings.summary(), ProjectSettings.globalize_path(Settings.PATH) if not flags.no_save else "not saved"])


## The day's light; time_of_day.gd changes it for dusk and night.
func _add_environment(world: Node3D) -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a8cde6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b6c6db")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)

	sun = DirectionalLight3D.new()
	sun.light_color = Color("#ffe8c8")
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 900.0
	sun.shadow_bias = 0.06
	sun.rotation_degrees = Vector3(flags.sun_pitch, -20.0, 0.0)
	world.add_child(sun)


func _add_post_pass() -> void:
	var quad := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2, 2)
	mesh.flip_faces = true
	quad.mesh = mesh
	quad.extra_cull_margin = 16384.0
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://shaders/post.gdshader")
	quad.material_override = post_mat
	cam.add_child(quad)
	quad.position = Vector3(0, 0, -2)


## Night-only things (neon signs, lamp halos, vehicle light cones, signal halos,
## the helicopter's lights) show only while the city's lights are on, so the day
## renders exactly as before.
func _show_night_nodes(on: bool) -> void:
	for holder in ["Neon", "LampHalos"]:
		var n := map.get_node_or_null(holder) as Node3D
		if n != null:
			n.visible = on
	get_tree().call_group("night_lights", "set_visible", on)


## The VHS overlay runs on the container that scales the pixel image up to the
## screen, so its scanlines are sharp screen pixels.
func _set_vhs(on: bool) -> void:
	if on:
		if _vhs_mat == null:
			_vhs_mat = ShaderMaterial.new()
			_vhs_mat.shader = load("res://shaders/vhs.gdshader")
		var screen := get_viewport().get_visible_rect().size
		_vhs_mat.set_shader_parameter("line_px", maxf(2.0, roundf(screen.y / 360.0)))
		view.material = _vhs_mat
	else:
		view.material = null


## The menus' blip (sfx.gd UI).
func _blip_sound() -> void:
	Sfx.ui("blip")


func _rotate_camera(direction: int) -> void:
	if follow:
		_toggle_follow()
	# Fixed mode keeps the classic diagonal views: 45°, 135°, 225°, 315°.
	cam_yaw_target = 45.0 + 90.0 * roundf((cam_yaw - 45.0) / 90.0) + 90.0 * direction


## C (and Settings → Kamera za autem): the camera follows the car or stays put. Loop 2e: a toast
## says which, so it never switches off unnoticed (it did with the old CAM button).
## F 2026-11-17: DEV's camera view (FollowCamera.VIEW_*; T toggles top-down), saved; Normal takes the saved zoom, not --size.
## While a race has the camera (`_view_lent`) the player's choice waits for its end.
func _set_view(mode: int, save_now := true, keep := true) -> void:
	if not (keep and _view_lent):
		top_down = fcam.set_mode(mode)  # follow_camera.gd keeps the rising chase
		base_size = FollowCamera.AERIAL_VIEW if mode == FollowCamera.VIEW_AERIAL else settings.view
	settings.camera_view = mode if keep else settings.camera_view
	if save_now:
		settings.save()
	hud.settings_panel.sync(_settings_state())


func _toggle_follow() -> void:
	_set_follow(not follow)
	hud.toast("Kamera: za autem" if follow else "Kamera: stała", "Camera: follows the car" if follow else "Camera: fixed")
	# Loop 2a: in the point schemes the camera is the scheme (Point follows, Fixed doesn't).
	if controls.scheme != Controls.CLASSIC:
		_set_scheme(Controls.POINT if follow else Controls.FIXED, false)
	else:
		settings.classic_follow = follow
		settings.save()


func _set_follow(on: bool) -> void:
	follow = on
	if not follow:
		cam_yaw_target = 45.0 + 90.0 * roundf((cam_yaw - 45.0) / 90.0)


## Loop 2a: a control scheme (drive_controls.gd); Point turns the follow camera on, Fixed off,
## Classic takes its saved camera. Saved.
func _set_scheme(scheme: int, set_camera := true) -> void:
	controls.scheme = scheme
	settings.controls = scheme
	settings.save()
	hud.set_scheme(scheme)
	if set_camera:
		_set_follow(scheme == Controls.POINT or (scheme == Controls.CLASSIC and settings.classic_follow))


## Loop 2a: the settings panel, paused; with `menu` (screens v3) the pause screen (pause_menu.gd).
func _open_settings(menu := false) -> void:
	if not _started or title != null or hud.settings_open() or hud.pause_open():
		return
	if not hud.visible:
		# The card lives on the HUD. A screen that hides it (Kemal's counter, padel, the chair race,
		# the drift stadium, Fotka) has its own way out; opened here it would pause the game behind
		# an invisible card that no Back can reach (Astra bug hunt 2026-12-07, S1-2).
		print("settings panel: not opened, the HUD is hidden")
		return
	if _phone_bench:
		_end_phone_bench(false)
	_blip_sound()
	if menu:
		hud.pause_menu.bind(self, func() -> void: _pause.release(PauseReasons.MENU))
		_pause.hold(PauseReasons.MENU)
		hud.open_pause(preload("res://scripts/pause_menu.gd").model_of(self))
		return
	print("settings panel: open (paused)")
	_pause.hold(PauseReasons.SETTINGS)
	hud.open_settings(_settings_state())


## F's asks (2026-10-30): the full-screen map (hud.gd, full_map.gd) on the car or the helicopter,
## the notebook's places found on it. The game pauses under it, like the settings card.
func _open_full_map() -> void:
	if not _started or title != null or hud.settings_open() or hud.full_map_open() or not hud.visible:
		return  # a hidden HUD (club, lounge, padel): an invisible map would pause the game (Astra 6.3 hunt S1-1)
	if _phone_bench:
		_end_phone_bench(false)
	var pos := _vehicle_position()
	var yaw: float = heli.rotation.y if flying else car.rotation.y
	var found := PackedVector2Array()
	if notes != null:
		notes._update_minimap(Vector2(pos.x, pos.z))  # the "?" marks as they are here now
		for place: Dictionary in notes.places:
			if notes.is_found(str(place["id"])):
				found.append(place["at"])
	_main_t = 0.0
	_main_line_tick(0.0)  # the main line's step as it is now (the map can open before the first look)
	_story_key = ""
	_story_tick()  # the questlines' starts and quest focus as they are now (the same)
	print("full map: open (paused), %d places found on it" % found.size())
	_blip_sound()
	# The next step as it is on the road: asked with the map up, every call would read "unavailable" (a card is up).
	var step := phone.next_step() if phone != null else {}
	hud.open_full_map(Vector2(pos.x, pos.z), yaw, found)
	if not hud.full_map_open():
		push_warning("main.gd: map did not open, keeping the city active")
		return
	_pause.hold(PauseReasons.MAP)
	# Astra bug hunt 2026-12-07 C23: the hint tick pauses under the map, so record the open here.
	if hints != null and not hints.did.has("map"):
		hints.did["map"] = 1
		hints.dirty = true
	hud.full_map.hospitals = missions != null and missions.has_target()  # only a rescue needs them
	hud.full_map.apply_season(weather != null and weather.season == weather.SEASON_WINTER)  # the snowflake follows the Settings row
	hud.full_map.tod = tod  # the map's clock, its watch and its looks (F 2026-11-19, game_time.gd)
	if fullmap_span > 0.0:
		hud.full_map.show_span(fullmap_span)
		fullmap_span = 0.0
	if districts != null and districts.ready_ok:
		hud.full_map.set_districts(districts.view(), districts.percent_total(), syrenki.found_count() if syrenki != null else 0,
				syrenki.entries.size() if syrenki != null else 0)  # loop 3h slice 1 (+ slice 2: the Syrenki line)
	hud.full_map.quit_what = _quest_quit_name()  # F 2026-11-08: QUIT on the QUESTS screen's NOW line
	hud.full_map.hints = hints  # 2026-11-16: the map's coach marks (hints.gd)
	hud.full_map.next_step = step
	_wire_full_map()  # before the list: filling it tells the statistics that PLAY NOW was shown
	_fill_map_list(_quest_entries())  # 2026-11-17: the QUESTS screen's facts (quest_book.gd)
	if quest_tab_flag >= 0:
		hud.full_map.show_tab(quest_tab_flag)
		quest_tab_flag = -1
	if quest_pick_flag >= 0:
		hud.full_map.pick_item(quest_pick_flag)
		quest_pick_flag = -1
		if hud.full_map.is_open():
			hud.full_map.close()
	if quests_flag:
		quests_flag = false
		hud.full_map.open_screen()


## 2026-11-17 (F's QUESTS screen): the facts quest_book.gd `tabs` builds the screen from, handed
## to the full map with the quest pin. `entries` is `_quest_entries` (places and requests on offer;
## only the NOW row while something runs). The First steps all seven, each with the place or request
## that does it (`_step_entry`); every questline with its friend, words, hours and NEW mark (a call
## turned down: "qnew_<id>" in [intro]); the jobs done (wallet.gd `jobs`); the rivals' chips, the
## final and the night for it; the collection's counts. The "?" marks of the First steps not done.
func _fill_map_list(entries: Array) -> void:
	var pos := _vehicle_position()
	var here := Vector2(pos.x, pos.z)
	var intro: Dictionary = wallet.intro if wallet != null else {}
	var f := {"car": here, "entries": entries, "jobs": wallet.jobs if wallet != null else {},
			"now": entries[0] if not entries.is_empty() and str(entries[0]["action"]) == Lines.NOW else {},
			"friends": first10 == null or first10.friends_open(), "steps": [], "stories": [],
			"chairs": chairs.book_facts() if chairs != null else {}, "rally": QuestBook.rally_facts(wallet), "play_now": not First10.first_win_due(wallet) and _teleport_refusal().is_empty()}
	var by_group := {}
	for e: Dictionary in entries:
		if str(e["action"]) != Lines.NOW:
			by_group[str(e["group"])] = (by_group.get(str(e["group"]), []) as Array) + [e]
	var left := FirstSteps.left(intro)
	if wallet != null and not left.is_empty():
		for id: String in FirstSteps.IDS:
			var name: Array = FirstSteps.name_of(id)
			f["steps"].append({"id": id, "pl": name[0], "en": name[1], "done": not id in left,
					"locked": id == "garage" and (garage == null or garage.recommendation().is_empty()),
					"entry": _step_entry(id, by_group, here)})
	if wallet != null:
		f["taxi"] = Rides.Rules.account(wallet.keep, int(wallet.jobs.get("podwozka", 0)))  # the taxi app's account (F 2026-11-20)
	if stories != null:
		f["stories"] = QuestBook.story_facts(stories.defs, stories.clock.call(), intro, f["jobs"])
	if wallet != null:
		f["arc"] = QuestBook.StoryArc.rows(intro, wallet.jobs)  # the STORY tab: Doba w Warszawie's chapters
		f["opening"] = tajny.poster_facts() if tajny != null else {}
	if rivals != null and rivals.ladder != null and wallet != null:
		var rows: Array = rivals.ladder_rows()
		f["rivals"] = rivals.ladder.chips()
		f["final"] = rows[rows.size() - 1] if not rows.is_empty() else []
		f["night"] = rivals.ladder.final_waits_night() and not tod.lit() and rivals.night_now.is_valid()
	if districts != null and districts.ready_ok:
		f["districts"] = districts.view()
		f["total"] = districts.percent_total()
	QuestBook.finds(f, syrenki, cassettes, notes)
	# The "?" of the First steps not done whose place nothing else shows (map_track.gd).
	hud.markers.put_all(MapTrack.OWNER, MapTrack.unknown_marks(intro, _unknown_places(),
			{"garage": hud.markers.has("garage:workshop")}) if wallet != null else [])
	var step_id := str(main_step.get("id", ""))
	hud.full_map.set_next([main_step.get("pl", ""), main_step.get("en", "")], main_step.get("at", Vector2.INF),
			step_id.trim_prefix("story_") if step_id.begins_with("story_") else "")
	var route := jobs.stand_entry(jobs.next_stand) if quest_pin.is_empty() and jobs != null and jobs.pointing() else quest_pin
	hud.full_map.set_book(f, route)


## Where the First steps with a fixed place are (map_track.gd PLACED): Mirek's garage, the guide's cassette on the BUW roof.
func _unknown_places() -> Dictionary:
	var out := {}
	if garage != null and garage.at != Vector3.INF:
		out["garage"] = Vector2(garage.at.x, garage.at.z)
	var i: int = cassettes.index_of(First10.CASSETTE_ID) if cassettes != null and cassettes.ready_ok else -1
	if i >= 0:
		out["heli"] = Vector2(cassettes.at(i).x, cassettes.at(i).z)
	return out


## The saved track, found again (map_track.gd): the pin is back once the list or a "?" offers its place.
func _restore_track() -> void:
	var qs: Array = []
	var places := _unknown_places()
	for id: String in places:
		qs.append(MapTrack.entry_of(id, places[id]))
	var story_places := StoryQuests.place_entries(stories.defs) if stories != null else []
	var e := tracking.resolve([_quest_entries(), story_places, qs])
	if not e.is_empty():
		quest_pin = e
		print("quest list: track %s kept from the save" % e["id"])


## The place or request that does First step `id` ({} for none), from the list's entries by group:
## the nearest of a group with places, a request as it is; the race calls out the easiest rival
## still to beat (Janusz z Paszatem first).
func _step_entry(id: String, by_group: Dictionary, here: Vector2) -> Dictionary:
	var group := {"kebab": "kebab", "ride": "ride", "rescue": "call", "garage": "garage"}.get(id, "") as String
	if group != "":
		var best := {}
		for e: Dictionary in by_group.get(group, []):
			if best.is_empty() or (e["at"] != Vector2.INF and here.distance_to(e["at"]) < here.distance_to(best["at"])):
				best = e
		return best
	if id == "race" and rivals != null and rivals.ladder != null and not flying:
		for c: Dictionary in rivals.ladder.chips():
			if str(c["state"]) == "open":
				var e := Lines.entry("step_race", "rival", Lines.Line.CAR, "", "", Vector2.INF, Rivals.RACE_COLOUR, Lines.RIVAL_CALL)
				e["rung"] = int(c["rung"])
				return e
	return {}


## The full map's signals and its refusal, once. PT-19 (2026-11-07): `can_teleport` sat under
## the quest-pick test flag since G12 part 2, so in play a hold teleported mid-race, mid-job or
## mid-chase with no "not now".
func _wire_full_map() -> void:
	if hud.full_map.closed.is_connected(_close_full_map):
		return
	hud.full_map.closed.connect(_close_full_map)
	hud.full_map.teleport.connect(_teleport_from_map)
	hud.full_map.season_toggled.connect(func(winter: bool) -> void:  # F 2026-12-17: Lato / Zima from the map
		weather.set_season(weather.SEASON_WINTER if winter else weather.SEASON_SUMMER)
		settings.save())
	# Astra bug hunt 2026-12-07 C16: rebuild QUESTS from the clock after a watch or look change.
	hud.full_map.time_changed.connect(func() -> void: _fill_map_list(_quest_entries()))
	hud.full_map.quest_picked.connect(_on_quest_picked)
	hud.full_map.quit_quest.connect(_quit_quest)
	hud.full_map.rival_called.connect(_call_rival_out)
	hud.full_map.notebook.connect(func(target: String) -> void:  # settings redesign step 2: from QUESTS
		hud.settings_panel.show_notebook(target)
		_open_settings.call_deferred())
	hud.full_map.my_car.connect(_open_my_car)  # G2: MOJE AUTO
	hud.full_map.my_car_block = func() -> Array: return ["Najpierw dokończ jazdę", "Finish this drive first"] if Garage.car_races(car, meet) else []
	hud.full_map.seen.connect(func(id: String) -> void:
		if wallet != null and wallet.intro.erase(QuestBook.NEW_KEY + QuestBook.line_id(id)):
			wallet.save())  # a questline that invited the player was looked at in QUESTS
	hud.full_map.can_teleport = _teleport_refusal
	PlayStart.wire(self)  # PLAY NOW on the map (F 2026-12-25)


## MOJE AUTO from the map. Code review 13 Dec: not while a drag holds the car's tuning (a switch of car would be
## overwritten by the first car's saved multipliers when the drag ends).
func _open_my_car() -> void:
	if Garage.car_races(car, meet):
		return  # the map already said why (`my_car_block`)
	garage.open_my_car()


## Available places and calls for ZADANIA. A run under way takes over with its Teraz row.
## F 2026-11-08: a quest in progress gets its Teraz row at the active target.
func _quest_entries() -> Array:
	var out: Array = []
	var now := _quest_now()
	if not now.is_empty():
		return [now]
	if (rivals != null and rivals.busy()) or (missions != null and missions.has_target()):
		return out
	var next: Vector3 = jobs.target_position() if jobs != null and jobs.pointing() else Vector3.INF
	var stand := Vector2(next.x, next.z)
	var places: Array = jobs.offer_places() if jobs != null else []
	if trend_job != null and (jobs == null or not activities.job_on()) and (rides == null or not rides.busy()):
		places.append_array(trend_job.offer_places())
	var next_listed := false
	for p: Dictionary in places:
		# QUESTS shows one place per job kind. Use NASTĘPNE's stand for the kebab row.
		if next == Vector3.INF or p["group"] != "kebab" or p["at"] == stand:
			out.append(Lines.place_entry(p))
			next_listed = next_listed or (p["group"] == "kebab" and p["at"] == stand)
	if next != Vector3.INF and not next_listed:
		out.push_front(_quest_now(true))
	if jobs != null and activities.job_on():
		return out
	if rivals != null and rivals.ladder != null and wallet != null:
		var nxt: int = rivals.ladder.next_rung()
		# Janusz z Paszatem (rung 0) comes to the player in the guided first race, so she is listed only
		# once that race is behind them.
		if nxt < Ladder.FINAL and rivals.ladder.is_open(nxt) and (nxt > 0 or str(rivals.first_result) != ""):
			var who := str(Ladder.RUNGS[nxt]["rival"])
			var r_at: Vector2 = rivals.rival_at(who)
			if r_at != Vector2.INF:
				var re := Lines.entry("rival", "rival", Lines.Line.CAR, "Rywal · %s" % who, "Rival · %s" % who, r_at,
						Rivals.RACE_COLOUR)
				re["who"] = who
				out.append(re)
		elif nxt == Ladder.FINAL and rivals.start_marker() != Vector2.INF:
			out.append(Lines.entry("final", "final", Lines.Line.CAR, "Trzy mosty · Seba czeka", "Three bridges · Seba waits",
					rivals.start_marker(), Rivals.FINAL_COLOUR))
	if rides != null and rides.can_list_request() and hud.vehicle_shown:  # the phone is locked until the first success (phone.gd): no row that does nothing
		out.append(Lines.entry("ride", "ride", Lines.Line.CAR, "Łuber · poproś o kurs", "Łuber · ask for a ride",
				Vector2.INF, Rides.COLOUR, "ride"))
	if tapczan != null:
		out.append(tapczan.quest_entry())  # the pub and the Kraftowa crawl's door (SIDE JOBS)
	for a: Activity in activities.list: out.append_array(a.quest_entries() if a.has_method("quest_entries") else [])  # the Spire's staff door, once invited; the street races
	if garage != null and not garage.quest_entry().is_empty():
		out.append(garage.quest_entry())
	if missions != null and missions.can_request():
		out.append(Lines.entry("call", "call", Lines.Line.HELI, "Wezwanie · ratunek z helikoptera",
				"Rescue call · by helicopter", Vector2.INF, Lines.HELI_COLOUR, "call"))
		if missions.peacock_open():
			out.append(Lines.entry("peacock", "peacock", Lines.Line.HELI, "Pan Paw · utknął na dachu",
					"Mr Peacock · stuck on a roof", Vector2.INF, Lines.HELI_COLOUR, "peacock"))
	if stories != null:
		var c: Array = stories.clock.call()
		out.append_array(StoryQuests.entries(stories.defs, float(c[0]), int(c[1])))  # the WĄTKI tab
	if cassettes != null and cassettes.ready_ok and First10.heli_available(wallet, hud.vehicle_shown):
		for c: Dictionary in cassettes.entries:
			var at: Vector3 = c.get("pos", Vector3.INF)
			if at == Vector3.INF or cassettes.is_taken(str(c["id"])):
				continue
			var nm: Array = c.get("name", ["", ""])
			out.append(Lines.entry("cassette_" + str(c["id"]), "cassette", Lines.Line.HELI, "Kaseta · %s" % nm[0],
					"Cassette · %s" % nm[1], Vector2(at.x, at.z), Cassettes.COLOUR))
	return out


## G12c: the row for what is under way ({} when nothing is): a race, a job (Na czasie, Mlask,
## Limitka, Czwarty...), a ride, a side job or a rescue, on the vehicle's own tab, with its target.
func _quest_now(next_stand := false) -> Dictionary:
	if tracking.order_on(quest_pin) and not activities.focus(_quest_running(), missions):
		return Jobs.PhoneRules.pickup_entry(quest_pin, flying)
	if activities.awaited() != null and not activities.busy():
		return activities.awaited().out_pin()
	var what: Array = []
	var at := Vector3.INF
	var colour := Color.WHITE
	var objective: Array = tajny.quest_objective() if tajny != null else []
	if not objective.is_empty():
		what = ["Teraz · %s" % objective[0], "Now · %s" % objective[1]]
		at = tajny.target_position()
		colour = tajny.target_colour()
	elif rivals != null and rivals.has_target():
		what = ["Teraz · Trzy mosty", "Now · Three bridges"] if rivals.final_on else ["Teraz · wyścig do mety", "Now · race to the finish"]
		at = rivals.target_position()
		colour = rivals.target_colour()
	elif trend_job != null and trend_job.has_target():
		what = ["Teraz · zlecenie na czasie", "Now · on-trend job"]
		at = trend_job.target_position()
		colour = trend_job.target_colour()
	elif rides != null and rides.has_target():
		what = ["Teraz · Łuber", "Now · Łuber ride"]
		at = rides.target_position()
		colour = rides.target_colour()
	elif jobs != null and jobs.round_busy() and jobs.roundup.has_target():
		# The Leżak round-up's next Leżak or depot (jobs.gd answered for it before it joined the kit).
		what = ["Teraz · zlecenie", "Now · job"]
		at = jobs.roundup.target_position()
		colour = jobs.roundup.target_colour()
	elif jobs != null and (jobs.has_target() or next_stand):
		what = ["Teraz · zlecenie", "Now · job"]
		at = jobs.target_position()
		colour = jobs.target_colour()
	elif missions != null and missions.has_target():
		what = ["Teraz · akcja ratunkowa", "Now · rescue"]
		at = missions.target_position()
		colour = missions.target_colour()
	elif activities.current() != null and not activities.current().quest_name().is_empty():
		return Lines.run_entry(activities.current(), flying)
	elif stories != null:
		# F 2026-11-08: a questline taken has its "Teraz" row too, at the target shown now.
		for d: Dictionary in stories.defs:
			var b: Callable = d.get("busy", Callable())
			if b.is_valid() and bool(b.call()):
				what = ["Teraz · %s" % d["pl"], "Now · %s" % d["en"]]
				var mt: Vector2 = hud.markers.target()
				at = Vector3(mt.x, 0.0, mt.y) if mt != Vector2.INF else Vector3.INF
				colour = d.get("colour", Lines.STORY_COLOUR)
				break
	if what.is_empty():
		return {}
	var line := Lines.Line.HELI if flying else Lines.Line.CAR
	var xz := Vector2(at.x, at.z) if at != Vector3.INF else Vector2.INF
	var entry := Lines.entry("now", "now", line, str(what[0]), str(what[1]), xz, colour, Lines.NOW)
	if not objective.is_empty():
		entry["objective"] = objective  # PT-73: NEXT uses the same live objective as QUESTS.
	return entry


## F (2026-11-08): the name of the quest under way, [pl, en], for the full map's quit button
## (empty: nothing is on that the player took). A questline by its own name, else the "Teraz" row's.
func _quest_quit_name() -> Array:
	if tracking.order_on(quest_pin) and not activities.focus(_quest_running(), missions):
		return Jobs.PhoneRules.words("pickup_title")
	if not activities.names_run() and not _quest_running() and activities.awaited() == null and (tajny == null or tajny.phase != Activity.Phase.RUN):
		return []
	if stories != null:
		for d: Dictionary in stories.defs:
			var b: Callable = d.get("busy", Callable())
			if b.is_valid() and bool(b.call()):
				return [str(d["pl"]), str(d["en"])]
	var now := _quest_now()
	if not now.is_empty():
		return [str(now["pl"]).trim_prefix("Teraz · "), str(now["en"]).trim_prefix("Now · ")]
	return ["zadanie", "quest"]


## Pickups and activities clear their own targets. A dropped job stays busy through its result.
func _quit_quest() -> void:
	if _drop_food_pickup():
		return
	var accepted := activities.abort()
	if not accepted:  # a rescue (missions.gd) hears the ✕ on its own, not through the director
		hud.abort_pressed.emit(); accepted = _quest_quit_name().is_empty()
	print("quest list: quit quest%s" % ("" if accepted else " (blocked)"))
	if not accepted:
		var line := QuestBook.words("quit_blocked")
		hud.toast(line[0], line[1])


## G12 part 2: a row of the ZADANIA card: a request starts now (the map has closed: a ride's
## request, or a heli rescue call's card), a place becomes the quest pin ({}: the pin goes).
## F 2026-12-03: one way to ask for a ride, through the phone's ŁUBER app.
func _on_quest_picked(e: Dictionary) -> void:
	match str(e.get("action", "")):
		"ride":
			(func() -> void: phone.open_app("luber")).call_deferred()
		"call":
			missions.request_call(true)
			quest_pin = {}
		"peacock":
			missions.request_peacock()
			quest_pin = {}
		Lines.NIGHT:
			# First hour step 4 (the critique's point 5): the final waits for the night; the list's
			# button switches it on, as the sixth win's NOC does (rivals.gd `night_now`).
			quest_pin = {}
			if rivals != null and rivals.night_now.is_valid():
				rivals.night_now.call()
		"story":
			# A refused CALL leaves the tracked place in the save.
			PlayStart.story(self, str(e.get("story", "")), stories.start)
		Lines.NOW:
			return  # G12c: the quest under way keeps its own arrow
		_:
			if e.is_empty() and jobs != null:
				jobs.clear_next_stand()  # STOP TRACKING also owns the transient receipt route.
			quest_pin = e
	print("quest list: %s" % (str(e["id"]) if not e.is_empty() else "pin off"))


## First hour step 5 (The Six): a rival's row on the map's RYWALE card: that rival waits near the
## car (rivals.gd `call_out`), its spot the quest pin (the arrow; the pin follows the rival).
func _call_rival_out(rung: int) -> void:
	if rivals == null or rung < 0 or rung >= Ladder.RUNGS.size():
		return
	var who := str(Ladder.RUNGS[rung]["rival"])
	if flying or rivals.call_out(Rivals.index_of(who)) == Vector2.INF:  # its `waiting` sets the pin
		hud.toast("Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first", Messages.ALERT)
		return
	hud.toast("%s czeka w kole" % who, "%s waits in the ring" % who)


## F's ask (2026-10-31): why a hold on the full map (or a QUESTS start: Astra #8) can't go now
## ([pl, en]), or [] when it can: a race, a job, a rescue, a chase, any run (`player_block`, #16).
func _teleport_refusal(quest_call := false) -> Array:
	if rivals != null and rivals.racing():
		return ["Nie teraz: trwa wyścig", "Not now: you're racing"]
	if (jobs != null and activities != null and activities.job_on()) or (jobs != null and jobs.courier != null and jobs.courier.racing()):
		return ["Najpierw skończ zlecenie", "Finish this job first"]
	if missions != null and missions.has_target():
		return ["Nie teraz: trwa akcja ratunkowa", "Not now: a rescue is on"]
	if police != null and police.chasing():
		return ["Nie teraz: policja siedzi ci na ogonie", "Not now: the police are on your tail"]
	var slot_taken := quest_call and activities != null and activities.slot_blocker(null, true) != null
	return [] if activities == null else activities.player_block(slot_taken or _quest_running(), missions)


## F's ask (2026-10-31): the full map's hold, held: the car onto the lane nearest that spot (in its
## direction of travel), or the nearest lane anywhere when none is within reach; the helicopter
## keeps its height. The camera cuts there; the city streams in round it as on any drive.
func _teleport_from_map(p: Vector2) -> void:
	if flying:
		# Astra bug hunt 2026-12-07 B-07: the landing check applied at the original spot.
		heli.landing = false
		if buses != null:
			buses.cancel_race()
		heli.global_position = Vector3(p.x, heli.global_position.y, p.y)
		heli.vel = Vector3.ZERO
		heli.reset_physics_interpolation()
		cam_focus = heli.global_position
		fcam.reset_lead()
		print("teleport: the helicopter to %.0f, %.0f" % [p.x, p.y])
		return
	var at := Vector3(p.x, map.terrain_height(p.x, p.y), p.y)
	# GAMEPLAY_PLAN 0.1: a hold over the river, by a bridge, lands on the bridge (its deck's
	# level), not on a bank road hundreds of metres away.
	if graph != null and map.in_water(at.x, at.z, at.y):
		var deck := graph.snap(p, 80.0, Vector2.ZERO, true, false, true)
		if not deck.is_empty() and graph.e_dk[deck[0]] >= 0:
			at.y = graph.height(deck[0], deck[2])
	var spot := _lane_spot(at, car.rotation.y)
	if spot.is_empty():
		spot = _node_spot(at)
	if spot.is_empty():
		print("teleport: no lane near %.0f, %.0f" % [p.x, p.y])
		return
	# GAMEPLAY_PLAN 0.1: the lane point, or the nearest spot to it where the car's box is free
	# (a parked car, a shelter, a tunnel portal's wall), as the tow does.
	var to := _free_car_spot(spot[0], spot[1])
	if to == Vector3.INF:
		print("teleport: no clear spot near %.0f, %.0f" % [p.x, p.y])
		return
	if buses != null:
		buses.cancel_race()  # Astra bug hunt 2026-12-07 B-15
	car.relocate(Transform3D(Basis(Vector3.UP, spot[1]), to + Vector3(0, 0.05, 0)))
	_cut_camera()
	print("teleport: the car to %.0f, %.0f (asked %.0f, %.0f), heading %.0f" % [to.x, to.z, p.x, p.y, _compass_yaw(spot[1])])


func _close_full_map() -> void:
	_pause.release(PauseReasons.MAP)
	if weather != null:
		weather.ice_note(hud, flying)
	print("full map: closed%s" % _pause.still())
	_blip_sound()


## What the settings panel shows (loop 2e: also the camera, time of day, weather, style, VHS).
func _settings_state() -> Dictionary:
	# Loop G1: the panel's quality row is Auto, then Low..Ultra, Experimental (the choice + 1).
	var auto_name: String = Tiers.name_of(auto_quality)
	return {"controls": controls.scheme, "follow": follow, "traffic": traffic_level, "quality": quality_choice + 1, "image": int(settings.image_full),
			"auto": auto_name,
			"master": settings.master, "music": settings.music, "effects": settings.effects, "perf": int(show_perf),
			"fps": maxi(0, Settings.FPS.find(settings.fps)), "style": style_index,
			"grade": Grades.SETTING.find(tod.grade) if tod.grade in Grades.SETTING else settings.grade,
			"night_look": maxi(0, Grades.DEV_NIGHT.find(tod.grade)),
			"angle": FollowCamera.camera_row(FollowCamera.VIEW_TOP_DOWN if top_down else settings.camera_view, -camera_pitch), "dev_pitch": FollowCamera.TEST_PITCHES.size() if top_down else FollowCamera.test_pitch_step(-camera_pitch), "ghost": maxi(0, FollowCamera.GHOST_SCALES.find(settings.ghost_scale)), "camera_view": FollowCamera.VIEW_TOP_DOWN if top_down else settings.camera_view, "street_cam": maxi(0, settings.camera_view - FollowCamera.VIEW_TOP_FOLLOW), "promo": int(promo != null and promo.on), "test_device": int(settings.test_device), "tajny": int(settings.tajny), "tasting2": int(settings.tasting2), "padel_3d": settings.padel_3d + 1,
			"weather": weather.mode, "season": weather.season, "time": tod.look_mode(), "zones": int(zone_cap_on), "handling": settings.handling, "chatter": settings.chatter, "rivals": settings.rivals,
			"collide": maxi(0, Car.CollideRules.PRESETS.find(car.collide)) if car != null else settings.collide,
			"soft_fences": int(not soft_things.no_soft) if soft_things != null else int(settings.soft_fences), "character": settings.character,
			"text_large": int(settings.text_large), "calm": int(settings.calm), "color_safe": int(settings.color_safe),
			"vibration": int(settings.vibration), "stop_assist": int(settings.stop_assist),
			"lane_assist": int(car.lane_assist if car != null else settings.lane_assist),
			"pads": settings.pads if hud == null else (0 if hud.arrows_layout else 1),
			"left_handed": int(settings.left_handed), "auto_pour": int(settings.auto_pour), "arrow": settings.arrow, "nav_hints": settings.nav_hints, "lang": Lang.CODES.find(Lang.code), "stats": int(settings.stats),
			"where": _feedback_where(), "snow_road": 1 if weather.snow > 0.0 else 0,
			"chairs_3d": int(settings.chairs_3d), "race_spots": int(settings.race_spots), "previous": wallet != null and wallet.previous_ready(),
			"feel_locked": activities != null and activities.busy()}.merged(FeelTune.state(car))


## Where the player is, for the feedback card (feedback.gd): "Śródmieście · car at -120, 340 · 14:05".
func _feedback_where() -> String:
	if car == null or not _started:
		return ""
	var p := _vehicle_position()
	return "%s · %s at %.0f, %.0f · %s" % [districts.current if districts != null and districts.current != "" else "no district",
			"helicopter" if flying else "car", p.x, p.z, TimeOfDay.NAMES[tod.mode]]


## The save's line on the title screen: "1 240 zł · respekt 87" in the chosen language.
func _resume_line() -> String:
	return "%s · %s %d" % [Wallet.money(wallet.zl), Lang.pick("respekt", "respect"), wallet.respect]


## The title's POLSKI / ENGLISH buttons: keep the choice (a --nosave run keeps it for the session
## only) and renew the line under the prompt.
func _on_language_chosen(code: String) -> void:
	_set_language(code)
	if title != null and wallet != null:
		title.resume_line = _resume_line()


## One language at a time (lang.gd): the choice is saved and every surface that was built in the
## old language is made again (the settings panel at once; the full map when it next opens).
func _set_language(code: String) -> void:
	Lang.set_code(code)
	settings.lang = code
	settings.save()
	print("language: %s" % code)
	if hud != null:
		hud.language_changed(_settings_state())
	# The roadworks' boards at the map's edge carry their words in the meshes (edge_roadworks.gd).
	if map != null:
		EdgeRoadworks.rebuild(map)


func _close_settings() -> void:
	_pause.release(PauseReasons.SETTINGS)
	if weather != null:
		weather.ice_note(hud, flying)
	print("settings panel: closed%s" % _pause.still())
	_blip_sound()


func _on_setting(key: String, value: Variant, batch := false) -> void:
	print("setting: %s = %s" % [key, value])
	match key:
		"controls":
			_set_scheme(int(value))
		"drive":
			# Loop 2e: Point or Classic; Point keeps the camera row's choice (off: Fixed camera).
			if int(value) == 1:
				_set_scheme(Controls.CLASSIC)
			else:
				_set_scheme(Controls.POINT if controls.scheme == Controls.POINT or (controls.scheme == Controls.CLASSIC and follow) else Controls.FIXED)
			hud.settings_panel.sync(_settings_state())
		"camera":
			if (int(value) == 0) != follow:
				_toggle_follow()
			hud.settings_panel.sync(_settings_state())
		"grade":
			settings.grade = clampi(int(value), 0, Grades.SETTING.size() - 1)
			if not batch or not Grades.NIGHT_LOOKS.has(tod.grade):
				tod.set_grade(Grades.SETTING[settings.grade])
		"weather":
			weather.set_mode(int(value))  # Changeable, Clear, Rain (kept in settings.weather)
		"season":
			weather.set_season(int(value))  # Lato, Zima (kept in settings.season)
		"time":
			tod.set_mode(int(value))
		"traffic":
			traffic_level = int(value)
			settings.traffic = traffic_level
			_apply_traffic()
		"quality":
			_set_quality(int(value) - 1, not batch)  # with the level's own cap (Low: 30)
		"image":  # perf thread (F 2026-11-20): Obraz Piksel / Pełny, the screen's own pixels on any level
			settings.image_full = int(value) == 1
			Tiers.full_image = settings.image_full
			_apply_style()
		"perf":
			settings.perf = int(value) == 1
			_set_perf(settings.perf)
		"fps":
			settings.fps = Settings.FPS[clampi(int(value), 0, Settings.FPS.size() - 1)]
			_apply_fps()
		"night_look":  # DEV → Wygląd „Wygląd nocy (test)" (F 2026-12-12, grades.gd NIGHT_LOOKS), session only
			var night: String = Grades.DEV_NIGHT[clampi(int(value), 0, Grades.DEV_NIGHT.size() - 1)]
			tod.set_grade(night if night != "" else Grades.SETTING[settings.grade])
		"snow_road": weather.snow = 1.0 if int(value) == 1 else 0.0  # DEV „Śnieg na drodze" (F 2026-12-11), session only
		"feel_speed", "feel_turn", "feel_nitro", "feel_trial", "feel_snow":  # DEV „Strojenie jazdy" (the driving feel rethink PR 1), „Czucie jazdy" (13 Dec) and „Zima: poślizg" (22 Dec), session only
			if not FeelTune.pick(car, key, int(value), activities):
				hud.settings_panel.sync(_settings_state())
		"angle", "dev_pitch":  # F 2026-11-07 (Obraz) and 2026-12-03 (DEV's test slider): the angle; past the last step, top-down
			var angle := FollowCamera.angle_of(key == "dev_pitch", int(value))
			if angle < 0.0:
				_set_view(FollowCamera.view_of(angle), not batch)  # -1 top-down, -2 the rising chase (Obraz Wznosząca)
			else:
				settings.pitch = angle
				camera_pitch = -angle
				if top_down or fcam.mode != FollowCamera.VIEW_NORMAL:
					_set_view(FollowCamera.VIEW_NORMAL, not batch)
		"ghost": settings.ghost_scale = FollowCamera.GHOST_SCALES[clampi(int(value), 0, FollowCamera.GHOST_SCALES.size() - 1)]  # F 2026-12-03: DEV's see-through window (`_update_ghost`)
		"camera_view":
			_set_view(int(value))
		"street_cam": _set_view(eyes.pick(int(value), settings.camera_view))
		"promo":
			settings.promo = int(value) == 1
			promo.set_on(settings.promo)
		"test_device":
			settings.test_device = int(value) == 1
			play_stats.set_test_device(settings.test_device)
		"tajny": settings.tajny = int(value) == 1  # tajny_klient.gd: from the next launch on a fresh save
		"tasting2": settings.tasting2 = int(value) == 1  # the test tasting (palm_tasting2_ui.gd)
		"tasting2_play":
			if tajny != null: tajny.try_tasting.call_deferred()
			return
		"padel_3d": settings.padel_3d = clampi(int(value) - 1, Settings.AUTO, 1)  # segments Auto, Off, On
		"rivals": settings.rivals = clampi(int(value), 0, Settings.RIVALS_LEVELS - 1)  # read at each race's start (ladder.gd level_of)
		"bench":
			_start_phone_bench.call_deferred()
			return
		"fotka":
			_open_fotka.call_deferred()
			return
		"report":
			_copy_report()  # the error trap (TD-14): Settings → RAPORT
			return
		"unstuck":
			_unstuck.call_deferred()
			return
		"drift", "chairs", "closed_race", "rally", "boar_rush", "toilets", "night_tour":
			return  # DEV → BOKIEM / KRZESŁA / TOR: drift_stadium.gd's, chair_race.gd's and closed_race.gd's own (`_ask_in`), nothing to save
		"chairs_3d", "race_spots":
			settings.set(key, int(value) == 1)  # Circle Back's floor 38 (chair_race.gd makes its view when on); closed_race.gd's starts
		"new_game", "previous_game":
			_on_new_game.call_deferred(key == "previous_game")  # G14: NOWA GRA in the settings (confirmed by two taps)
			return
		"character":
			settings.character = clampf(float(value), 0.0, 1.0)
			car.set_character(settings.character, settings.handling == 1)
		"handling":
			settings.handling = clampi(int(value), 0, 1)
			car.set_character(settings.character, settings.handling == 1)
		"collide":
			var trial := int(value) == Settings.COLLIDE_PRESETS  # the DEV-only Mid2 trial row, never saved
			settings.collide = settings.collide if trial else clampi(int(value), 0, Settings.COLLIDE_PRESETS - 1)
			_apply_collide(Car.CollideRules.MID2 if trial else Car.CollideRules.PRESETS[settings.collide])
		"soft_fences":
			settings.soft_fences = int(value) == 1
			_apply_soft_fences(settings.soft_fences)
		"stats":
			settings.stats = int(value) == 1
			settings.save()
			play_stats.set_enabled(settings.stats)
			if settings.persistent:
				hud.settings_panel.stats_save_notice(settings.last_save_ok)
			_blip_sound()
			return
		"pads":
			# F 2026-11-13: fixed arrows + pedals (0, the default) or the sliding strip (1).
			settings.pads = clampi(int(value), 0, 1)
			hud.set_arrows_layout(settings.pads == Settings.PADS_ARROWS)
			hud.settings_panel.sync(_settings_state())
		"lane_assist":
			settings.lane_assist = int(value) == 1
			car.lane_assist = settings.lane_assist
			car.lane_dir = Vector3.ZERO
		"chatter":
			settings.chatter = clampi(int(value), 0, Chatter.GAPS.size() - 1)
			bubbles.chatter.level = settings.chatter
		"zones":
			settings.zone_cap = int(value) == 1
			zone_cap_on = settings.zone_cap
		"text_large", "calm", "color_safe", "vibration", "stop_assist", "left_handed", "auto_pour", "arrow", "nav_hints":
			# Accessibility (access.gd): all of it shows at once, text size included.
			settings.set(key, clampi(int(value), 0, 2) if key in ["arrow", "nav_hints"] else int(value) == 1)
			Access.apply(settings)
			hud.set_left_handed(Access.left_handed)
			hud.apply_text_scale()
		"lang":
			_set_language(Lang.CODES[clampi(int(value), 0, Lang.CODES.size() - 1)])
		"defaults":
			# Settings redesign step 5: OGÓLNE → PRZYWRÓĆ DOMYŚLNE, each player setting back through
			# its own case above (settings.gd player_defaults); language, stats and DEV stay.
			var fresh: Dictionary = Settings.new().player_defaults()
			# Astra bug hunt 2026-12-07 A27: apply every row, then save and play the blip once.
			for k: String in fresh:
				_on_setting(k, fresh[k], true)
			hud.settings_panel.sync(_settings_state())
		"master", "music", "effects":
			settings.set(key, float(value))
			Sfx.set_levels(settings.master, settings.music, settings.effects)
	if not batch:
		settings.save()
		_blip_sound()


## Beta values: the lane assist's lane direction for the car (lane_assist.gd), every LANE_EVERY s
## while it is on and the car is in Classic.
func _lane_tick(dt: float) -> void:
	if not car.lane_assist or car.target_dir != Vector3.ZERO:
		car.lane_dir = Vector3.ZERO
		return
	_lane_t -= dt
	if _lane_t > 0.0:
		return
	_lane_t = LANE_EVERY
	var fwd := Vector2(-sin(car.rotation.y), -cos(car.rotation.y))
	var h := LaneAssist.lane_heading(graph, Vector2(car.global_position.x, car.global_position.z), fwd, car.vel.length())
	car.lane_dir = Vector3(h.x, 0.0, h.y)


## Loop 2a: the car was pinned against something twice in a few seconds (car.gd): put it on
## the nearest free spot.
func _on_car_stuck() -> void:
	if flying or flags.autopilot or car.in_water:
		return
	_tow_to_lane("car stuck")


## The pause card's POMOC DROGOWA · unstuck button: recover the racing boat or use the car's
## lane or water tow. In the air there is nothing to free.
func _unstuck() -> void:
	if flying or title != null or not _started:
		return
	if boat_race != null and boat_race.recover_player():
		if boat_race.boating(): _boat_frame(); car.reset_physics_interpolation(); _cut_camera()  # v2 off the boat: v2_camera_reset
		return
	if activities.recover_player(): return  # a run with its own way back
	if car.in_water:
		_tow_out_of_water()
		return
	car.reset_motion()
	_tow_to_lane("unstuck")


## First hour step 6: the facts hints.gd decides on, five times a second; the save keeps what was
## shown. Off on the bench, the probe, the demo and with --no-hints; --hint=ID puts one up at once
## (hints.gd `use_flags`).
func _hints_frame(dt: float) -> void:
	_hints_t += dt
	if hints == null or hints.off or _hints_t < 0.2 or title != null or _bench_ghost != null or hud.settings_open():
		return
	if first10 != null and first10.guided():
		_hints_t = 0.0; hints.skipped = hud.get("tips_off") == true  # lesson time is not hint time (F16); SKIP TIPS holds at once (R19)
		return
	if hints.force != "":
		hud.spotlight(Hints.TARGETS.get(hints.force, "car"), hints.words(hints.force), 600.0)
		hints.force = ""
		return
	var at: Vector3 = car.assist_at
	var person: Vector3 = missions.target_position() if missions.needs_heli() else Vector3.INF
	var f := {"context": hud.messages.context, "card": hud.card_showing(), "flying": flying,
			"speed": absf(car.forward_speed), "driving": absf(car.forward_speed) > 1.0, "stalled": car.stalled, "map_open": hud.full_map_open(),
			"in_ring": at != Vector3.INF and Vector2(at.x - car.global_position.x, at.z - car.global_position.z).length() < car.assist_reach,
			"roof_call": missions.call_needs_heli(), "heli_shown": First10.heli_available(wallet, hud.vehicle_shown) and hud.spotlight_target_rect("heli").has_area(),
			"tow_call": activities.needs_heli(), "tesla_next": activities.opening_settled() and ev_tow != null and ev_tow.story_next(wallet.intro, wallet.jobs),
			"declined": tajny != null and tajny.declines > 0, "invited": first10 != null and first10.invites(), "flew": flying and heli.speed() > 3.0, "climbed": flying and absf(heli.climb) > 0.1, "earned": wallet.jobs_done() > 0 or wallet.zl > 0,
			"land_near": person != Vector3.INF and Vector2(person.x - heli.global_position.x, person.z - heli.global_position.z).length() < Hints.LAND_NEAR}
	hints.tick(_hints_t, f, hud)
	_hints_t = 0.0
	if hints.dirty:
		hints.save_to(wallet.intro)
		wallet.save()


## The stuck offer (stuck_offer.gd): POMOC DROGOWA when the car is stalled; main.gd says when it may.
func _stuck_offer_frame() -> void:
	var want: bool = not flying and not flags.autopilot and _bench_ghost == null and title == null \
			and not car.in_water and car.stalled >= Car.STALL_TIME \
			and not (fotka != null and fotka.is_open())
	_stuck_offer.frame(want, car, frame)


## The context button's press (hud.context_pressed): the stuck offer's tow is the game's own.
func _on_context_pressed(owner: String) -> void:
	if owner == "unstuck":
		_stuck_offer.pressed()
		_unstuck()


## Step 7: the soft things, before the city opens (the streamer's first sectors come in with it).
func _build_soft_things(world: Node3D) -> void:
	soft_things = SoftThings.new()
	soft_things.name = "SoftThings"
	soft_things.no_soft = not _soft_on()
	world.add_child(soft_things)
	soft_things.broke.connect(_on_soft_broke)
	smash_feedback.clock = _clock_s
	soft_things.impact.connect(smash_feedback.impact)
	soft_things.pushed.connect(_on_car_pushed)
	panel_states.attach(soft_things)
	print("soft things: fences, hedges and parked cars %s (%s)" % ["breakable" if _soft_on() else "hard",
			"--no-soft" if flags._no_soft else ("--soft" if flags._flag_soft else "the setting")])


## Settings rows: whether the fences and hedges break this run (--no-soft, else --soft, else the
## setting; on by default since F 2026-11-16). A `--nosave` run (the checks and their baselines)
## keeps the measured default, hard fences, unless --soft asks.
func _soft_on() -> bool:
	if flags._no_soft:
		return false
	if flags._flag_soft:
		return true
	return settings.soft_fences if settings.persistent else false


## Settings rows: the collision answer for the run (--collide=, else the setting; mid by default
## since F 2026-11-16). A `--nosave` run keeps v1, the measured baseline, unless --collide= asks.
func _collide_preset() -> StringName:
	if flags._flag_collide != &"":
		return flags._flag_collide
	if not settings.persistent:
		return Car.CollideRules.V1
	return Car.CollideRules.PRESETS[clampi(settings.collide, 0, Settings.COLLIDE_PRESETS - 1)]


## Settings rows, applied live: the collision answer to the car and traffic.
func _apply_collide(preset: StringName) -> void:
	if car != null:
		car.collide = preset
	if traffic != null:
		traffic.collide = preset
	if trains != null:
		trains.heavy = preset == Car.CollideRules.MID2
	print("collide: %s" % preset)


## Settings rows, applied live: the fences and hedges on every loaded sector (soft_things.gd
## `set_soft`). --no-soft keeps them hard for the run.
func _apply_soft_fences(on: bool) -> void:
	if soft_things == null:
		return
	if flags._no_soft:
		print("soft things: --no-soft keeps the fences hard this run")
		return
	var t0 := Time.get_ticks_usec()
	var n := soft_things.set_soft(on)
	print("soft things: fences and hedges %s, %d sectors turned over in %.1f ms" % ["breakable" if on else "hard", n,
			(Time.get_ticks_usec() - t0) / 1000.0])


## Step 7: the car, the camera, the player's place for rule B, the contact log; a dawn repairs.
func _start_soft_things() -> void:
	soft_things.car = car
	soft_things.camera = cam
	soft_things.focus_at = _vehicle_position
	soft_things.contacts = _contacts
	soft_things.graph = graph  # step 8a: a pushed car never comes to rest in a lane
	soft_things.ground_at = map.terrain_height
	tod.lights_switched.connect(func(on: bool) -> void:
		if not on:
			soft_things.on_dawn())


## Step 8a: a parked car was pushed: the knock (`smash_car`, a voice limit of 2), a buzz, the wallet's
## counter, and now and then its owner's bubble (dialogue.json "parked_push").
func _on_car_pushed(_id: String, at: Vector3, _dir: Vector3, speed: float) -> void:
	if wallet != null:
		wallet.count_push()
	var now := _clock_s()
	if now - _push_sound_t < PUSH_SOUND_GAP:
		return
	_push_sound_t = now
	if sfx != null:
		sfx.play_at("smash_car", at, clampf((speed - 8.0) * 0.4, -6.0, 3.0))
	Access.buzz(40, 0.4)
	if dialogue != null and now - _push_said_t > PUSH_SAY_GAP and randf() < PUSH_SAY_CHANCE:
		var said := dialogue.say_reaction(func() -> Vector3: return at, "", "parked_push", "",
				3.5, PUSH_BUBBLE, 2.2, false, "smash")
		if not said.is_empty():
			_push_said_t = now


## Every panel counts for the wallet and rides. Tiered feedback comes through smash_feedback.gd.
func _on_soft_broke(id: String, _panel: int, kind: StringName, at: Vector3, _dir: Vector3, speed: float) -> void:
	if wallet != null:
		wallet.count_smash(String(kind))
	if rides != null:
		rides.smashed(speed)  # the taxi passenger's quip (F 2026-11-20)
	if not soft_things.has_tier(id):
		smash_feedback.broke(soft_things.material_of(id), kind, at, speed)


## The car onto the nearest lane facing its way (else just the nearest free spot), stopped.
func _tow_to_lane(why: String) -> void:
	if _contacts != null:
		_contacts.mark("tow")
	var at := car.global_position
	var lane := _lane_spot(at, car.rotation.y)
	var yaw: float = car.rotation.y if lane.is_empty() else lane[1]
	var spot := _free_car_spot(at if lane.is_empty() else lane[0], yaw)
	# Astra bug hunt 2026-12-07 B-22: a blocked lane is not a successful tow.
	if spot == Vector3.INF:
		var junction := _node_spot(at)
		if not junction.is_empty():
			yaw = junction[1]
			spot = _free_car_spot(junction[0], yaw)
	if spot == Vector3.INF and _last_dry != Vector3.INF:
		yaw = _last_dry_yaw
		spot = _free_car_spot(_last_dry, yaw)
	if spot == Vector3.INF:
		car.reset_stall()
		hud.toast("Pomoc drogowa: brak wolnego miejsca", "Roadside assistance: no clear spot")
		return
	car.relocate(Transform3D(Basis(Vector3.UP, yaw), spot))
	car.reset_stall()
	if hud.pill_shown("unstuck"):
		hud.hide_pill()
	hud.toast("Pomoc drogowa: wyciągnięci!", "Towed free")
	car.towed.emit()
	_cut_camera()
	print("%s: moved to %.1f, %.1f" % [why, spot.x, spot.z])


## The nearest lane to `at` on its level (not a deck overhead, nor a road under the bridge it is
## on), a lane the car's way first, then any: [position, yaw], or [] when there is none within
## the lane graph's reach. Loop 2a's tow; loop 10a shares it with the tow out of the water,
## never gives a lane point in the water, and takes "its level" as the ground (any lane on the
## terrain: the river's bank is metres below the roads above it) or, on a deck, within 4 m.
func _lane_spot(at: Vector3, yaw: float) -> Array:
	if graph == null:
		return []
	var p := Vector2(at.x, at.z)
	# GAMEPLAY_PLAN 0.1 (F, 2026-11-03: a map teleport left the car on a tunnel): tunnel edges
	# only when `at` is itself inside a tunnel, and lanes of the main network (traffic's strongly
	# connected part) before the pockets off it, so the car can drive away from where it lands.
	var no_tunnel: bool = not map.in_tunnel(at.x, at.z, at.y)
	for heading in [Vector2(-sin(yaw), -cos(yaw)), Vector2.ZERO]:
		for scc_only in [true, false]:
			var hit := graph.snap(p, 80.0, heading, scc_only, false, no_tunnel)
			if hit.is_empty():
				continue
			var e: int = hit[0]
			var lane_s: float = hit[2]
			var h := graph.height(e, lane_s)
			var q := graph.point_at(e, lane_s, graph.lane_offset(e, hit[1]))
			if not _same_level(at, q, h) or map.in_water(q.x, q.y, h):
				continue
			var d := graph.direction(e, lane_s)
			return [Vector3(q.x, h, q.y), atan2(-d.x, -d.y)]
	return []


## Loop 10a: the lane nearest to `at` anywhere on the map, on its level and inside the edge
## walls, from the lane graph's junctions (the start of each lane out of one): [position, yaw],
## or [] (no graph). For a tow from far out in the water or a wide beach, where no lane is
## within the lane graph's snapping reach.
func _node_spot(at: Vector3) -> Array:
	if graph == null:
		return []
	var best: Array = []
	var best_d := INF
	for n in graph.node_pos.size():
		var d := graph.node_pos[n].distance_squared_to(Vector2(at.x, at.z))
		if d >= best_d or graph.node_scc[n] == 0:
			continue
		for e in graph.node_out[n]:
			var s := graph.e_s0[e]
			var q := graph.point_at(e, s, graph.lane_offset(e, 0))
			var h := graph.height(e, s)
			if not map.in_map(q, -12.0) or not _same_level(at, q, h) or map.in_water(q.x, q.y, h):
				continue
			var dir := graph.direction(e, s)
			best = [Vector3(q.x, h, q.y), atan2(-dir.x, -dir.y)]
			best_d = d
			break
	return best


## Loop 10a: a lane point q at height h is on the level of `at`: both on the ground (the
## terrain, however high), or within 4 m of each other on a deck. GAMEPLAY_PLAN 0.1: on the
## ground means within a metre of the terrain both ways (a tunnel's floor, metres under it, was
## "on the ground" too); inside a tunnel, the level is the tunnel's (within 4 m, as on a deck).
func _same_level(at: Vector3, q: Vector2, h: float) -> bool:
	if map.in_tunnel(at.x, at.z, at.y):
		return absf(h - at.y) <= 4.0
	if at.y < map.terrain_height(at.x, at.z) + 0.5:
		var g: float = map.terrain_height(q.x, q.y)
		return h < g + 1.0 and h > g - 1.0
	return absf(h - at.y) <= 4.0


## Loop 10a: keeps where the car last stood on dry land or a deck (the tow goes back to that
## level), and tows it out TOW_DELAY s after a splash.
func _water_frame(dt: float) -> void:
	_clock += dt
	if car.in_water:
		if car.water_tow_wait > 0.0:
			car.water_tow_wait -= dt
			if car.water_tow_wait <= 0.0:
				_tow_out_of_water()
	elif not flying and car.collision_mask != 0:
		_last_dry = car.global_position
		_last_dry_yaw = car.rotation.y


## All cues share the tier of the contact episode's first hit (crash_fx.gd says what is metal).
func _on_collision_feedback(collider: Object, tier: Car.CollideRules.Feedback, point: Vector3, normal: Vector3, incoming: Vector3) -> void:
	crash_fx.dust_k = 0.4 if hud.race_view else 1.0
	crash_fx.crash(point, normal, incoming, tier, car.global_position.y, CrashFx.is_metal(collider, point, sfx))
	if sfx != null: sfx.impact(Car.CollideRules.FEEDBACK[tier])
	Haptics.knock(Car.CollideRules.FEEDBACK[tier].get("buzz", Vector2.ZERO))
	crash_fx.start_impact(tier, normal)


## Loop 10a: the car rolled into the water (car.splashed): the splash, its sound and a buzz,
## and the tow on its way.
func _on_car_splashed(speed: float) -> void:
	var p := car.global_position
	splash.burst(p, speed, car.vel)
	if sfx != null:
		sfx.splash(speed)
	Access.buzz(80, clampf(speed / 15.0, 0.4, 1.0))
	car.water_tow_wait = TOW_DELAY
	_splash_at = _clock
	if water_test == 2:
		water_test = 3
	print("water: splash at %.1f, %.1f at %d km/h (%s), frame %d" % [p.x, p.z, roundi(speed * 3.6), _water_kind(p), frame])


## Loop 10a: the tow lifts the car out of the water onto the nearest lane on dry land (back
## on the level it came from), with a line from the tow crew. Nothing else changes: no money,
## no fail; a rescue, a delivery or a race carries on.
func _tow_out_of_water() -> void:
	var at := car.global_position
	var under: float = car.drowned()
	var spot := _water_tow_spot(at, _last_dry, _last_dry_yaw)
	if spot.is_empty():
		car.water_tow_wait = TOW_DELAY
		return
	if _contacts != null:
		_contacts.mark("tow")
	var where: Vector3 = spot[0]
	car.relocate(Transform3D(Basis(Vector3.UP, spot[1]), where))
	car.towed.emit()
	cam_focus = where
	_cut_camera()
	var l: Array = dialogue.line("water_tow", _water_kind(at)) if dialogue != null else []
	if l.size() < 2:
		l = ["Pomoc drogowa: wyciągnięci z wody!", "Roadside assistance: out of the water!"]
	hud.toast(l[0], l[1])
	var lane_off := -1.0
	if graph != null:
		var hit := graph.snap(Vector2(where.x, where.z), 8.0)
		if not hit.is_empty():
			lane_off = graph.point_at(hit[0], hit[2], graph.lane_offset(hit[0], hit[1])).distance_to(Vector2(where.x, where.z))
	print("water: towed after %.2f s from %.0f, %.0f to %.1f, %.1f, %.0f m away, %s from a lane, %s; %s; under %d %%, frame %d · %s" % [
			_clock - _splash_at, at.x, at.z, where.x, where.z, Vector2(at.x, at.z).distance_to(Vector2(where.x, where.z)),
			("%.1f m" % lane_off) if lane_off >= 0.0 else "far", "dry" if map.shore_distance(where.x, where.z) == 0.0 else "WET",
			_activity(), roundi(under * 100.0), frame, l[0]])
	if water_test == 3:
		water_test = 4


## Loop 10a: where the tow puts a car that is in the water at `at`: the nearest lane to where it
## last was on dry land or a deck (`from`, on that level) or to the nearest dry land, else (a wide
## beach, 2026-12-05) back on the bank it went in from (map.beach_spot), else the nearest junction;
## then the free spot there (never in the water). [position, yaw], or [] to retry later.
func _water_tow_spot(at: Vector3, from: Vector3, yaw: float) -> Array:
	var ref := from
	if ref == Vector3.INF or Vector2(ref.x, ref.z).distance_to(Vector2(at.x, at.z)) > 150.0:
		var dry: Vector2 = map.nearest_dry(at.x, at.z)
		ref = Vector3(dry.x, map.terrain_height(dry.x, dry.y), dry.y)
	var spot := _lane_spot(ref, yaw)
	if spot.is_empty(): spot = map.beach_spot(from, at)
	if spot.is_empty(): spot = _node_spot(ref)
	if spot.is_empty(): spot = [ref, yaw]
	var where := _free_car_spot(spot[0], spot[1])
	if where != Vector3.INF:
		return [where, spot[1]]
	if ref != spot[0]:
		where = _free_car_spot(ref, yaw)
		if where != Vector3.INF:
			return [where, yaw]
	return []


## Loop 10a: "river" or "pond" (which tow lines fit).
func _water_kind(p: Vector3) -> String:
	for r in _rivers:
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r):
			return "river"
	return "pond"


## Loop 10a: what is running, for the water test's lines.
func _activity() -> String:
	return "job %s, rescue %s, race %s, wallet %d zł" % ["on" if jobs != null and activities.job_on() else "none",
			"on" if missions.has_target() else "none", "on" if rivals != null and rivals.racing() else "none", wallet.zl]


## First scene items 6-7, --first-life: the start's life and sound after FIRST_LIFE_S s (see `first_life`).
func _first_life_frame(dt: float) -> void:
	_first_life_t += dt
	if _first_life_t < FIRST_LIFE_S:
		return
	first_life = false
	var problems: Array[String] = []
	var at := Vector2(car.global_position.x, car.global_position.z)
	if not FIRST_SCENE.has_point(at):
		problems.append("the car at (%.0f, %.0f) is not in the start's box" % [at.x, at.y])
	var on_pavements := walkers.busy_count()
	if not walkers.busy_now():
		problems.append("the walkers' boost is off over the start")
	if on_pavements < 6:
		problems.append("%d walkers on Marszałkowska's pavements (want 6+)" % on_pavements)
	var standing := 0
	if crowds != null:
		for fid: String in Crowds.FIRST_SCENE:
			if crowds.by_id.has(fid):
				standing += int(crowds.sites[int(crowds.by_id[fid])]["want"])
		if standing < 8:
			problems.append("%d people at the start's furniture (want 8+)" % standing)
	if trams.greeted < 1:
		problems.append("no tram bell in the first %.0f s" % FIRST_LIFE_S)
	if sfx != null and sfx.bed_now() != Sfx.SQUARE_BED:
		problems.append("the bed at the start is '%s' (want %s)" % [sfx.bed_now(), Sfx.SQUARE_BED])
	var line := "%d walkers (%d on the pavements, limit %d), %d standing, %d tram bell, bed %s" % [
			walkers.alive_count(), on_pavements, walkers.limit, standing, trams.greeted, sfx.bed_now() if sfx != null else "-"]
	if problems.is_empty():
		print("first life: OK (%s)" % line)
	else:
		for pr in problems:
			push_error("first life: %s" % pr)
		print("first life: %d problems (%s)" % [problems.size(), line])


## A yaw (radians, rotation.y) as a compass heading in degrees (0 north, 90 east).
static func _compass_yaw(yaw: float) -> float:
	return fposmod(-rad_to_deg(yaw), 360.0)


## While the game is paused (settings) main.gd doesn't process: the frame count and the
## screenshots carry on here.
func _paused_frame() -> void:
	if not is_inside_tree() or not get_tree().paused or not _started:  # a reload (NEW GAME) takes the scene out while the tree still signals it
		return
	if _models.refresh_beacon_access():  # the light settings changed while paused
		if police != null: police._halos_frame()
		if flags.lineup:
			if harness != null: harness._fleet_frame(0.0)
	if barrier_cull != null:
		barrier_cull.update(cam)
	governor.interrupted = true
	frame += 1
	if harness != null: harness._inject_clicks()
	if frame in shots:
		if harness != null: harness._capture(frame)


func _apply_style() -> void:
	var style: Dictionary = STYLES[style_index]
	var screen := get_viewport().get_visible_rect().size
	screen = Vector2(maxf(screen.x, screen.y), minf(screen.x, screen.y))  # Promo Mode's VERTICAL: the landscape image
	# Loop G1: the quality's step and budget (tiers.gd image_scale); --lines= is exact.
	if flags.lines_override > 0:
		view.stretch_shrink = maxi(1, floori(screen.y / flags.lines_override))
	else:
		# Auto and a level picked by hand draw the same image (tiers.gd: the G1b sharp start is gone).
		view.stretch_shrink = Tiers.image_scale(screen, style["lines"], quality)
	post_mat.set_shader_parameter("outline_strength", style["outline"])
	post_mat.set_shader_parameter("levels", style["levels"])
	post_mat.set_shader_parameter("saturation", style["saturation"])
	# The governor's session tally is a diagnostic now (loop G1b's verdict on the sharp image is
	# gone): it counts only for --governor=log's minute lines. The `quality:` line when it changes.
	governor.track = flags._governor_log
	var line := Tiers.describe(quality_choice, quality, model_name, view.stretch_shrink)
	line += " · image %dx%d" % [int(screen.x) / view.stretch_shrink, int(screen.y) / view.stretch_shrink]
	if line != _quality_line:
		_quality_line = line
		print("quality: " + line)


func _process(dt: float) -> void:
	if not _started:
		return
	var t_main := Time.get_ticks_usec()
	_models.advance_beacon(dt)  # Before the police child submits its halos.
	if flags.bench or flags.probe:
		if harness != null: harness._bench_frame()
	_read_input(dt)
	if flags.opening_drive:
		if harness != null: harness._opening_drive_frame(dt)
	_moment_frame(dt)  # loop MW-6: --egg, --tape, --fotka and the VHS of a tape
	_water_frame(dt)
	_stuck_offer_frame()  # G14's "later": POMOC DROGOWA on the context button when stuck
	_hints_frame(dt)  # first hour step 6: a hint when the player needs one
	if flags._flag_push_parked != Vector2.INF or flags._flag_smash_fence.size() > 0:
		if harness != null: harness._soft_shots_frame()  # step 8a's and W6's shots
	Haptics.tick(dt, not flying and absf(car.forward_speed) > 3.0)
	if flags.autopilot or _bench_ghost != null:
		_autopilot(dt)
	_boat_frame()
	_update_camera(dt)
	_stream_frame(dt)  # loop 3c: the sectors round the camera
	if barrier_cull != null:
		barrier_cull.update(cam)
	_title_frame()  # the loading fix: the title's prompt once the start is in
	_remember_frame(dt)  # save and resume: the car's spot for the next launch
	_trap_frame(dt)  # the error trap (TD-14): what the game is doing, for the next error
	_look_frame()  # the loading fix: a look at a new target once its sectors are in
	if flags.cam_log:
		if harness != null: harness._cam_log_frame(dt)
	var pos := _vehicle_position()
	# GAMEPLAY_PLAN 0.3: in a tunnel, or a bridge or viaduct deck between the car and the camera
	# (Trasa Łazienkowska over the streets under it).
	if Engine.get_process_frames() % DECK_XRAY_EVERY == 0:
		_deck_hid = not flying and map.deck_hides(pos + Vector3.UP * 0.8, cam.global_transform.basis.z)
	# F (2026-11-07): under a deck the occlusion ghost now cuts the deck itself (ground.gdshader's
	# deck ghost, building.gdshader for its slab), so the car and the traffic round it show as
	# they are; the silhouette stays for the tunnels, and for decks with --no-ghost.
	# F (2026-11-08): in a tunnel the ground over it opens round the car (the tunnel cutaway), so
	# the silhouette is only for --no-ghost, the top-down view and Fotka's photo.
	var cut := _update_tunnel_cut(pos)
	_xray.show_through(not flying and not cut and not eyes.on and (map.in_tunnel(pos.x, pos.z, pos.y) or (_deck_hid and flags.no_ghost)))
	# Loop 3d-1: the pedestrian zones cap the player's car (police.md 5.6); the log says when.
	# F's asks (2026-10-30): only with the Settings switch on (off by default).
	var zone: String = ped_zones.at(car.global_position.x, car.global_position.z) if ped_zones != null and not flying else ""
	car.zone_cap = PedZones.CAP if zone != "" and zone_cap_on else INF
	if zone != _zone:
		print("zone: %s at %.0f km/h" % [(zone + (" (20 km/h)" if zone_cap_on else " (no cap)")) if zone != "" else "left " + _zone,
				absf(car.forward_speed) * 3.6])
		_zone = zone
	var sz: String = scooter_zones.at(car.global_position.x, car.global_position.z) if not flying else ""
	if sz != _scooter_zone:
		_scooter_zone = sz
		var now := Time.get_ticks_msec() / 1000.0
		if sz != "" and hud != null and now - _scooter_toast_at >= ScooterZones.COOLDOWN:
			_scooter_toast_at = now
			var tw: Array = ScooterZones.toast_for(sz)
			hud.ambient_toast(str(tw[0]), str(tw[1]))
			print("zone: scooter %s (12 km/h for scooters)" % sz)
	_feed_life(pos)
	var boating := boat_race != null and boat_race.busy()
	# An activity of the kit is on (a tour, its guest rides along): no side job is offered
	# meanwhile (the jobs read it as flying). Not when it is a job itself (the round-up): the
	# jobs hold each other off by name, and a job that read itself as flying would stop.
	var touring := activities.busy() and not activities.current().is_job and activities.current() != missions  # (a rescue holds the jobs off by its own tests: M1)
	if police != null:
		# Astra bug hunt 2026-12-07 B-09: driving to the pontoon is still road traffic.
		police.flying = flying or (boat_race != null and boat_race.boating()) or venues.sound_mode() == "boat"
		police.zone = zone  # loop 3g-2: the city guards' zone pill and whistle
		police.zone_cap = zone_cap_on  # F's asks: the pill and the whistle only with the cap on
	if jobs != null:
		# Loop 2b: no side job starts on the bench route (the ghost stops at red lights).
		jobs.flying = flying or _bench_ghost != null or boating or touring
		# Loop 2d-1: no ride is offered from the helicopter, on the title screen or the bench.
		rides.flying = flying or boating or touring
		rides.away = title != null or _bench_ghost != null or _phone_bench
		# 2026-11-07 (BACKLOG "Secret rave"): no ride or "Na czasie" card while Mati's rave run,
		# the club or Bartek's tow is on (their calls already held the rescue calls).
		rides.away = rides.away or (rave != null and rave.busy()) or (club != null and club.inside) \
				or (ev_tow != null and ev_tow.busy()) or (crawl != null and crawl.busy()) \
				or (shisha != null and shisha.busy())
		if trend_job != null:
			trend_job.flying = flying or boating or touring
			trend_job.player_pos = pos
			trend_job.away = rides.away
			# F 2026-11-08: no friend's call (Kebabulo's Dżemini, the coffee run, DESKA) mid-mission.
			trend_job.mission_on = _quest_running()
		eggs.player = pos
		eggs.player_vel = heli.vel if flying else car.vel
		eggs.flying = flying
		zamkowy_life.tick(pos, heli.vel if flying else car.vel, flying, tod.lit())
	car.lights = tod.lights_on
	heli.lights = tod.lights_on
	if promo_heli != null:
		promo_heli.lights = tod.lights_on
	car.wet = weather.wet
	weather.feed_snow([car, traffic, crash_scenes], activities.busy() and not activities.job_on())
	wet_streaks.update(cam, cam_focus, weather.shader_wetness, tod.lights_on)
	if sfx != null:
		sfx.flying = flying
		sfx.mode = _sound_mode()
		sfx.focus = cam_focus
		sfx.yaw = cam_yaw
	if weather.amount > 0.0:
		# The rain streaks drift with the view a little (parallax), in image pixels.
		var px := 0.0 if eyes.on else float(maxi(sv.size.y, 1)) / cam.size
		var b := cam.global_transform.basis
		post_mat.set_shader_parameter("rain_shift", Vector2(cam_focus.dot(b.x), -cam_focus.dot(b.y)) * px)
	var minute := int(tod.now_utc() / 60.0)
	if minute != _clock_minute:
		_clock_minute = minute
		_set_palace_clock()
	hud.set_clock_night(tod.lights_on)  # Loop 2e: the minimap's night with the lamps, until a look is chosen
	if _phone_bench:
		_phone_bench_frame()
	if show_perf:
		_update_perf(dt)
	# Loop 2e: the speed beside the gear (the "prototype" label is gone).
	var speed: float = heli.speed() if flying else car.vel.length()
	if flying:
		hud.set_speed(roundi(speed * 3.6), roundi(heli.height_above))
	else:
		hud.set_speed(roundi(absf(car.forward_speed) * 3.6), -1, car.forward_speed < -0.3)  # backing up: HAMULEC reads WSTECZ
	missions.tick(dt, pos, speed, flying)
	_show_target()
	_stop_assist()
	_main_line_tick(dt)
	_story_t -= dt
	if _story_t <= 0.0:
		_story_t = StoryQuests.TICK
		_story_tick()
	var heading: float = heli.rotation.y if flying else car.rotation.y
	hud.update_minimap(Vector2(pos.x, pos.z), heading, deg_to_rad(cam_yaw), speed)
	# The see-through hole: aimed at the cabin and smaller for the helicopter, which is
	# rarely hidden; a full-size one cuts into the roof edge it has landed on.
	var seen := activities.shown(pos)  # a quest's picture opens it at its people
	var car_view := cam.global_transform.affine_inverse() * (seen + Vector3(0, 3.5 if flying else 1.0, 0))
	# F 2026-12-07: the window opens under a deck too, and reaches ahead to the street the car drives
	# into (follow_camera.gd PEEK_*: the forward peek).
	var peek := fcam.peek_point(seen, Vector3.ZERO if flying else car.vel, flying, dt)
	var hole_size := clampf(cam.size * 0.11, minf(7.0, cam.size * 0.2), 20.0) * (0.55 if flying else 1.0)
	var hole := hole_size * fcam.ghost_gate(map, cam.global_transform.basis, seen, flying, flags.ghost_debug > 0, dt, _deck_hid, peek)
	# F 2026-12-19: a tree crown over the car opens the leaves' hole alone (follow_camera.gd `crowned`).
	var leaf_hole := hole_size * fcam.crown_shown()
	if flags.no_ghost or top_down or eyes.on:
		hole = 0.0; leaf_hole = 0.0  # --no-ghost: the see-through hole is off too
	eyes.clear_trees(map, car_view); tod.see_from_behind(eyes.on)
	building_mat.set_shader_parameter("fade_radius", hole)
	for m: ShaderMaterial in _wall_marks_material():  # W9: the words on walls go with their wall
		m.set_shader_parameter("fade_radius", hole)
	_update_ghost(seen, car_view, peek)
	for m in map.fade_materials:
		m.set_shader_parameter("car_view", car_view)
		m.set_shader_parameter("fade_radius", (leaf_hole if m == map.leaf_material else hole) * 0.8)
	# Loop MW-6: Fotka's photo shows the city whole (no see-through hole, no ghost).
	if fotka != null and fotka.is_open():
		building_mat.set_shader_parameter("fade_radius", 0.0)
		for m: ShaderMaterial in _wall_marks_material():
			m.set_shader_parameter("fade_radius", 0.0)
		for m: ShaderMaterial in [building_mat, map.flat_material, post_mat] + _neon_materials() + _wall_marks_material() + map.ghost_extras():
			m.set_shader_parameter("occlusion_radius", 0.0)
		for m in map.fade_materials:
			m.set_shader_parameter("fade_radius", 0.0)
	_rotor_wash()
	if map != null: map.update_fine(cam.size)
	# A small marker over the vehicle once the view is wide enough to lose it.
	var marker := eyes.spot(cam, pos + Vector3(0, 4.5 if flying else 2.0, 0)) * float(view.stretch_shrink)
	hud.set_car_marker(marker, cam.size > 55.0 and not eyes.on)

	frame += 1
	if harness != null: harness._stop_step()
	if harness != null: harness._inject_clicks()
	if frame == 60 and flags.tap_at != Vector2.INF:
		_on_tap(flags.tap_at)
	if frame == 60 and flags.bench_button:
		_start_phone_bench()
	if frame in flags.honk_frames:
		_honk()  # the night-buses loop: --honk=F
	if frame in shots:
		if harness != null: harness._capture(frame)
	_govern()
	if harness != null: harness._frame(dt)
	_main_usec = Time.get_ticks_usec() - t_main
	# Loop G1, --stress=cpu: after the game loop's own time is taken (the load isn't the game's).
	if flags._stress_kind == "cpu" and _stressing():
		_busy(flags._stress_n)

## The occlusion ghost (ghost.gdshaderinc, loop 1): what stands on the camera's side of
## the vehicle and covers it and its surroundings on screen is cut away, with a dithered rim
## (building.gdshader); the ground lifts the buildings' baked shade there and gives a
## ghosted footprint the sunlight its building takes (ground.gdshader); the post pass
## leaves the ghost's pixels without outlines. The same values go to all three.
## `peek` is the forward peek's point (follow_camera.gd `peek_point`; the vehicle's own when none).
func _update_ghost(pos: Vector3, car_view: Vector3, peek: Vector3) -> void:
	var ahead := -cam.global_transform.basis.z
	var ahead_xz := Vector2(ahead.x, ahead.z).normalized()
	var occ := Vector4(pos.x, pos.z, ahead_xz.x, ahead_xz.y)
	var pv := cam.global_transform.affine_inverse() * (peek + Vector3(0, 3.5 if flying else 1.0, 0))
	var peek_view := Vector4(pv.x, pv.y, peek.x, peek.z)
	var ghost_r := FollowCamera.window(cam.size) * (0.6 if flying else 1.0) * settings.ghost_scale * fcam.gate_shown()
	if flags.no_ghost or top_down or eyes.on:
		ghost_r = 0.0
	for m: ShaderMaterial in [building_mat, map.flat_material, post_mat] + _neon_materials() + _wall_marks_material() + map.ghost_extras():  # sweep 2: + neon; W9: + the words on walls
		m.set_shader_parameter("car_view", car_view)
		m.set_shader_parameter("occluder", occ)
		m.set_shader_parameter("peek_view", peek_view)
		m.set_shader_parameter("occlusion_radius", ghost_r)
	# The sun a ghosted footprint gets back: none without shadows (the night's moon, Low
	# quality: it is lit already), all of it with a high sun, less when it is low (the
	# streets round it lie in long shadows then).
	var to_sun := sun.global_transform.basis.z
	var elevation := rad_to_deg(asin(clampf(to_sun.y, -1.0, 1.0)))
	var give := 0.0
	if sun.visible and sun.shadow_enabled:
		give = sun.shadow_opacity * smoothstep(GHOST_SUN_LOW, GHOST_SUN_HIGH, elevation)
	var lc := sun.light_color.srgb_to_linear()
	map.flat_material.set_shader_parameter("ghost_sun", Vector3(lc.r, lc.g, lc.b) * sun.light_energy * give * GHOST_SUN_SCALE)
	map.flat_material.set_shader_parameter("ghost_sun_dir", to_sun)
	# The deck ghost (ground.gdshader): the car's ground height; off for the helicopter.
	map.flat_material.set_shader_parameter("ghost_car_y", -10000.0 if flying else pos.y)
	if flags.ghost_debug > 0:
		building_mat.set_shader_parameter("ghost_debug", flags.ghost_debug)
		var ppm := float(sv.size.y) / cam.size * float(view.stretch_shrink)
		var c := eyes.spot(cam, pos + Vector3(0, 3.5 if flying else 1.0, 0)) * float(view.stretch_shrink)
		_ghost_px = Vector4(c.x, c.y - 0.2 * ghost_r * ppm, ghost_r / 0.78 * ppm, ghost_r * ppm)


## F (2026-11-08): the tunnel cutaway (tunnel_cut.gdshaderinc). While the car drives in
## a tunnel, the ground over the tunnel's corridor within TUNNEL_CUT_SIZE x the view's height
## (TUNNEL_CUT_MIN..MAX m) of it is dropped, with the trees, lamps, benches and any building part
## standing there: the tunnel's dark walls close the cut's sides and its
## road and the car show from above. Off for the helicopter, --no-ghost, the top-down view and
## Fotka's photo (the silhouette, tunnel_xray.gd, shows then). Returns whether the cut is open.
## A few hundred chord tests in GDScript a frame while in a tunnel, nothing elsewhere.
const TUNNEL_CUT_SIZE := 0.3
const TUNNEL_CUT_MIN := 16.0
const TUNNEL_CUT_MAX := 45.0
const TUNNEL_CUT_CHORDS := 6
## The chords reach this far past the cut's radius each way (the walls' ghost guard, the slot's ends).
const TUNNEL_CUT_PAST := 24.0
var _tunnel_cut_on := false


func _update_tunnel_cut(pos: Vector3) -> bool:
	var chords: Array = []
	if not flying and not flags.no_ghost and not eyes.on and (fotka == null or not fotka.is_open()):
		var reach := clampf(cam.size * TUNNEL_CUT_SIZE, TUNNEL_CUT_MIN, TUNNEL_CUT_MAX)
		chords = map.tunnel_cut_chords(pos.x, pos.z, pos.y, reach + TUNNEL_CUT_PAST, TUNNEL_CUT_CHORDS)
		if not chords.is_empty():
			for m: ShaderMaterial in [map.flat_material, building_mat, wet_streaks.material_override] + map.cut_materials:
				m.set_shader_parameter("tunnel_cut", Vector4(pos.x, pos.z, reach, float(chords[2])))
				m.set_shader_parameter("tunnel_view", -cam.global_transform.basis.z)
				m.set_shader_parameter("tunnel_seg", chords[0])
				m.set_shader_parameter("tunnel_reach", chords[1])
	var on := not chords.is_empty()
	if not on and _tunnel_cut_on:
		for m: ShaderMaterial in [map.flat_material, building_mat, wet_streaks.material_override] + map.cut_materials:
			m.set_shader_parameter("tunnel_cut", Vector4(0.0, 0.0, 0.0, -10000.0))
	_tunnel_cut_on = on
	return on


# --- sweep 2: the neon signs are ghosted too ------------------------------------------------
## The neon signs' material (neon.gdshader, shared by the map node "Neon"'s tiles), found on
## the first ghost update on either city path; empty when the map has no signs.
var _neon_mats: Array[ShaderMaterial] = []
var _neon_found := false


## W9 of the walls look: the walls' slogans and banners (map_builder.gd `marks_material`,
## wall_mark.gdshader), holed and ghosted with the building material so a word goes with its wall;
## none under the classic look.
func _wall_marks_material() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	var m: Variant = map.get("marks_material") if map != null else null
	if m is ShaderMaterial:
		out.append(m)
	return out


func _neon_materials() -> Array[ShaderMaterial]:
	if not _neon_found:
		_neon_found = true
		var holder := map.get_node_or_null("Neon")
		if holder != null:
			for c in holder.get_children():
				var g := c as GeometryInstance3D
				var m := g.material_override as ShaderMaterial if g != null else null
				if m != null and not _neon_mats.has(m):
					_neon_mats.append(m)
	return _neon_mats
# --- end sweep 2 ---------------------------------------------------------------------------


## Loop 1: the Palace of Culture's four dials show the time in Warsaw (the device's clock,
## or --clock= / --date=), drawn by building.gdshader; called when the minute changes.
func _set_palace_clock() -> void:
	var t := tod.now_utc()
	var local := Time.get_datetime_dict_from_unix_time(int(t) + TimeOfDay.warsaw_offset(t))
	var minutes := float(local["minute"])
	var hours := float(int(local["hour"]) % 12) + minutes / 60.0
	building_mat.set_shader_parameter("clock_hands", Vector2(TAU * hours / 12.0, TAU * minutes / 60.0))
	_set_palace_lights(local)


## The Palace's event lighting (palace_lights.gd): set when the real night in Warsaw changes (a
## night is the date it began, to 06:00), or the --palace-lights= row.
func _set_palace_lights(local: Dictionary) -> void:
	var night: Array = PalaceLights.lights_night(local, flags.live_date)
	var key := int(night[0]) * 10000 + int(night[1]) * 100 + int(night[2])
	if key == _palace_night:
		return
	_palace_night = key
	var e := PalaceLights.tonight(int(night[0]), int(night[1]), int(night[2]))
	if PalaceLights.CALENDAR_ON and event_day != null and event_day.palace_lit:
		e = PalaceLights.by_id("independence")
	if flags.palace_lights_id != "":
		e = PalaceLights.by_id(flags.palace_lights_id)
	PalaceLights.apply(building_mat, e)


## Where the player is, for traffic (obstacle, spawn band), trams and rivals.
func _feed_life(pos: Vector3) -> void:
	if traffic == null:
		return
	traffic.refresh_body_detail(absf(car.forward_speed) < Car.DETAIL_SWAP_SPEED)  # a queued rich upgrade lands at a stop
	var ground: Vector3 = car.global_position if not flying else Vector3(pos.x, map.ground_height(pos.x, pos.z), pos.z)
	traffic.player_pos = ground
	traffic.player_vel = car.vel if not flying else Vector3.ZERO
	traffic.player_yaw = car.rotation.y
	# Astra bug hunt 2026-12-07 B-20: the car proxy follows the boat under bridges.
	var on_road := not flying and (boat_race == null or not boat_race.boating()) and venues.sound_mode() != "boat"
	traffic.player_on_road = on_road
	traffic.player_hits = car.collision_mask != 0
	trams.player_pos = ground
	trams.player_yaw = car.rotation.y; trams.player_size = car.half * 2.0  # the sightseeing bus is longer
	trams.player_on_road = on_road
	if trains != null:
		trains.player_pos = ground
		trains.player_on_road = not flying
		trains.view_at = traffic.view_centre
		trains.view_reach = maxf(traffic.view_half.x, traffic.view_half.y) * 1.5 + 150.0
	rivals.flying = flying


## Loop 2b: the bench's sources: what each system's script costs a frame, how many cars and
## people there are.
func _make_stats() -> BenchStats:
	var b := BenchStats.new()
	b.wire(self)  # the systems the card times (bench.gd)
	return b

## jobs.gd and eggs.gd, weather.gd and time_of_day.gd, read as one each.
var _jobs_usec: int:
	get:
		return (jobs.last_usec + eggs.last_usec + (rides.last_usec if rides != null else 0)) if jobs != null else 0
## Loop MW-6: egg_book.gd and tape.gd, read as one (and cleared).
var _moments_usec: int:
	get:
		if egg_book == null:
			return 0
		var t: int = egg_book.spent_usec + (tape.spent_usec if tape != null else 0)
		egg_book.spent_usec = 0
		if tape != null:
			tape.spent_usec = 0
		return t
var _sky_usec: int:
	get:
		var t: int = weather.spent_usec + tod.spent_usec
		weather.spent_usec = 0
		tod.spent_usec = 0
		return t


## Loop 2b, --exp=a,b: switch one cost off to see what it costs (ranking the frame).
func _apply_experiments() -> void:
	map.apply_city_experiments(flags._exp)
	for e in flags._exp:
		match e:
			"nohud":
				hud.visible = false
			"nominimap":
				hud.get("_minimap").visible = false
			"nobubbles":
				bubbles.visible = false
			"noshadow":
				tod.shadows_allowed = false
				tod.refresh()
			"nopost":
				governor.post_active = false
				cam.get_child(0).visible = false
			_:
				if e.begins_with("shadowdist="):
					sun.directional_shadow_max_distance = float(e.trim_prefix("shadowdist="))
				elif e.begins_with("shadowsize="):
					tod.shadow_map_size = int(e.trim_prefix("shadowsize="))
					RenderingServer.directional_shadow_atlas_set_size(tod.shadow_map_size, true)
		print("experiment: ", e)


func _vehicle_position() -> Vector3:
	return heli.global_position if flying else car.global_position


## The quest stop assist (stop_assist.gd): hands the car the ring of the errand on now, in the
## arrow's order (a race has none), so it brakes itself into it.
func _stop_assist() -> void:
	var target := activities.targeted() if not flying else null
	if target == null and not flying and jobs != null and jobs.pointing():
		target = jobs
	var at := target.stop_spot() if target != null else Vector3.INF
	if target == null and not flying and first10 != null:
		at = first10.assist_at()  # first minute v3: the first stand, while its arrow shows
	car.assist_at = at
	car.assist_reach = target.stop_reach() if target != null else StopAssist.RING


## The main line (main_line.gd): the active target is the main line's (_put_target), and its step
## (looked at every MainLine.STEP_EVERY s: the marker, the full map's goal line).
var _main_target := Vector2.INF
var _main_t := 0.0
var main_step: Dictionary = {}
## The main line on the driving screen (main_nudge.gd): its goal line and gold edge arrow, shown
## when nothing else is on (`_free_now`, from `_show_target`).
var _nudge := MainNudge.new()
var _nudge_arrow := false
var _free_now := false


func _guide_on() -> bool:
	return first10 != null and first10.guide_on()


## The active target's pin on both maps (the registry's TARGET mark, TD-13), or none when the
## main line's star stands for it (`main`, `_main_line_tick`).
func _put_target(xz: Vector2, colour: Color, main: bool, source := "", moving := false, height: float = INF, lane_fallback := false) -> void:
	# F 2026-11-08: past the first job the main line is off (main_line.gd FIRST_JOB_ONLY): its
	# targets are ordinary pins then, so nothing hides behind a star that isn't drawn.
	main = main and MainLine.guide_live(_guide_on(), wallet.jobs_done() if wallet != null else 0)
	hud.markers.set_target(xz, colour, source, moving, hud.markers.target_pin(xz, main, hud.quest_focus) != Vector2.INF, height, lane_fallback)
	_main_target = xz if main else Vector2.INF


## The main line's step now (main_line.gd `step`), at most every MainLine.STEP_EVERY s.
func _main_line_tick(dt: float) -> void:
	_main_t -= dt
	if _main_t > 0.0 or hud == null:
		return
	_main_t = MainLine.STEP_EVERY
	if activities != null: activities.inbox()  # an expired missed call leaves the inbox and the phone's badge (Codex review of PR 5)
	var f := {"guide": _guide_on(), "target": _main_target, "target_main": _main_target != Vector2.INF}
	if first10 != null and first10.hint_shown():
		f["guide_at"] = Vector2(first10.hint_at.x, first10.hint_at.z)
		f["guide_word"] = first10.hint_word
	if rivals != null and rivals.ladder != null and wallet != null:
		var nxt: int = rivals.ladder.next_rung()
		f["next"] = nxt
		f["open"] = rivals.ladder.is_open(nxt)
		f["respect"] = int(wallet.respect)
		f["need"] = Ladder.threshold(mini(nxt, Ladder.FINAL))
		if nxt < Ladder.FINAL:
			f["rival"] = str(Ladder.RUNGS[nxt]["rival"])
			f["rival_at"] = rivals.rival_at(f["rival"])
		f["night"] = rivals.night()
		f["final_at"] = rivals.start_marker()
		f["end_jobs"] = First10.END_JOBS
		f["end_seen"] = wallet.intro.has("end_seen")
	else:
		f["next"] = Ladder.FINAL + 1
		f["end_seen"] = true
	if wallet != null:
		f["jobs"] = wallet.jobs_done()
		if stories != null and not (first10 != null and first10.first_win_waits()):  # R01: no story before the first kebab
			var busy := _quest_running() or activities.busy() or not quest_pin.is_empty() or (jobs != null and jobs.pointing())
			f.merge(stories.star_facts(busy, first10 != null and first10.friends_wait()))
			f["story_running"] = activities.chapter_run()
			f["story_run_at"] = hud.markers.target() if f["story_running"] else Vector2.INF
	main_step = MainLine.now(f)
	# The star is the marker registry's MAIN mark (TD-13), written only when it moves.
	if main_step["at"] != hud.markers.where("main:star"):
		hud.markers.put_all("main", MainLine.map_marks(main_step["at"]))
	hud.set_main_goal(str(main_step["pl"]), str(main_step["en"]))
	if phone != null: hud.set_next_line(phone.next_line(_free_now and title == null))
	# Nothing comes by itself on the title or in a camera moment.
	var quiet := title != null or (moments != null and moments.playing())
	var n := _nudge.tick(MainLine.STEP_EVERY, main_step, _free_now, quiet)
	_nudge_arrow = bool(n["arrow"])
	if bool(n["toast"]):
		hud.toast("★ " + str(main_step["pl"]), "★ " + str(main_step["en"]))
		print("main line: goal line %s" % main_step["id"])


## A pickup holds offers without occupying the activity slot needed at the counter.
func _drop_food_pickup(expired := false, run := false) -> bool:  # `run`: a run took the road (activities.gd)
	if not quest_pin.get("order", false) or (not expired and not run and activities.focus(_quest_running(), missions)):
		return false
	if jobs != null and not flying:
		jobs.leave_pickup(quest_pin)
	var line := Jobs.PhoneRules.words("pickup_expire" if expired or not tracking.order_on(quest_pin) else "pickup_cancel")
	quest_pin = {}
	if hud != null:
		hud.toast(line[0], line[1], Messages.QUEST_LINE)
	return true


## The arrow and minimap dot for the mission target.
func _show_target() -> void:
	_free_now = false
	if quest_pin.get("order", false):
		if jobs != null and jobs.order_stand(int(quest_pin.get("stand", -1))) == quest_pin.at:
			quest_pin = {}
		elif not tracking.order_on(quest_pin):
			_drop_food_pickup(true)
	# The activity kit (tech-debt TD-2): whichever activity sends the player somewhere now (in the
	# air one that is flown; the rescue line is, and comes last).
	var act := activities.targeted(flying)
	if act != null:
		var ap: Vector3 = act.target_position()
		var at_a := _vehicle_position()
		var ma := roundi(Vector2(ap.x - at_a.x, ap.z - at_a.z).length())
		var on_a := eyes.spot(cam, ap + Vector3(0, 3.5, 0)) * float(view.stretch_shrink)
		# A job's target is the main line's while the guide runs (the first job is its goal); a race's
		# is too, and for the ladder's next rung (`main_target`), and a race's gets no camera look
		# (`target_source`).
		_put_target(Vector2(ap.x, ap.z), act.target_colour(), act.main_target(_guide_on()), act.nav_source(), false, ap.y)
		hud.set_target(on_a, act.target_label(ma), act.target_colour(), ma > 12 and act.target_arrow(), ma)
		_new_target(act.target_source(), ap)
		return
	if activities.focus(_quest_running(), missions):
		_put_target(Vector2.INF, Color.WHITE, false)
		hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
		_last_target_source = ""
		return
	# The pointer to the next kebab stand (the delivered card's NASTĘPNE): no activity is on then.
	# (A delivery's door is the kit's target, above.)
	if jobs != null and jobs.pointing() and Lines.shows(Lines.Line.CAR, flying):
		var j: Vector3 = jobs.target_position()
		var at_j := _vehicle_position()
		var mj := roundi(Vector2(j.x - at_j.x, j.z - at_j.z).length())
		var on_j := eyes.spot(cam, j + Vector3(0, 3.5, 0)) * float(view.stretch_shrink)
		_put_target(Vector2(j.x, j.z), jobs.target_colour(), _guide_on(), jobs.nav_source(), false, j.y)
		hud.set_target(on_j, "%d m" % mj, jobs.target_colour(), mj > 12, mj)
		_new_target("job", j)
		return
	# G12 part 2: the quest pin picked on the full map, while nothing else is on; reached, it goes.
	# The first minute's stand wins over a map pin while its lesson runs (Astra review v3 F09: one target
	# for the arrow, the route and the stand's assist).
	if not quest_pin.is_empty() and not (first10 != null and first10.guided() and first10.hint_shown()):
		var qp: Vector2 = quest_pin["at"]
		var at_q := _vehicle_position()
		var cassette := str(quest_pin["group"]) == "cassette"
		var cid := str(quest_pin["id"]).trim_prefix("cassette_")
		var rival_ring := quest_pin.has("call_out")
		var call_ended := rival_ring and (rivals == null or not rivals.call_out_live(int(quest_pin["call_out"])))
		if call_ended or (not rival_ring and (cassettes.is_taken(cid) if cassette else Lines.pin_reached(quest_pin, Vector2(at_q.x, at_q.z), flying))):
			print("quest list: pin %s reached" % quest_pin["id"])
			quest_pin = {}
		elif Lines.pin_shows(quest_pin, flying):
			var mq := roundi(Vector2(qp.x - at_q.x, qp.y - at_q.z).length())
			var yq: float = map.ground_height(qp.x, qp.y) + 3.5
			if cassette or rival_ring:
				yq = (cassettes.at(cassettes.index_of(cid)).y if cassette else rivals.call_out_position().y) + 3.5
			var on_q := eyes.spot(cam, Vector3(qp.x, yq, qp.y)) * float(view.stretch_shrink)
			var cq: Color = quest_pin["colour"]
			var level: float = yq - 3.5 if cassette or rival_ring else map.terrain_height(qp.x, qp.y)
			var source := "call-out:%d" % int(quest_pin["call_out"]) if rival_ring else "track:%d" % tracking.generation
			_put_target(qp, cq, false, source, false, level, not rival_ring)
			hud.set_target(on_q, "%d m" % mq, cq, mq > 12 or rival_ring, mq)
			if activities.awaited() != null: activities.awaited().out_status(mq, source, Vector3(qp.x, level, qp.y))
			elif jobs != null and quest_pin.get("order", false):
				jobs.pickup_status(mq, flying, Vector3(qp.x, level, qp.y), source)
			return
	# The guide's car targets wait while airborne.
	if first10 != null and not flying and first10.hint_shown():
		var fp: Vector3 = first10.hint_at
		var at_f := _vehicle_position()
		var mf := roundi(Vector2(fp.x - at_f.x, fp.z - at_f.z).length())
		var on_f := eyes.spot(cam, fp + Vector3(0, 3.5, 0)) * float(view.stretch_shrink)
		_put_target(Vector2(fp.x, fp.z), First10.HINT_COLOUR, true, "guide:" + first10.hint_word, first10.hint_word == "JANUSZ", fp.y)
		hud.set_target(on_f, "%s %d m" % [first10.hint_word, mf], First10.HINT_COLOUR, mf > 12, mf)
		if mf > 12: first10.hint_presented()
		return
	# The main line's nudge (main_nudge.gd): now and then, while nothing else is on, the gold edge
	# arrow to the next rival or the final's start; the minimap keeps its star (no side pin).
	var ma: Vector2 = main_step.get("at", Vector2.INF)
	if _nudge_arrow and ma != Vector2.INF and Lines.shows(Lines.Line.CAR, flying):
		var at_m := _vehicle_position()
		var mm := roundi(Vector2(ma.x - at_m.x, ma.y - at_m.z).length())
		var on_m := eyes.spot(cam, Vector3(ma.x, map.ground_height(ma.x, ma.y) + 3.5, ma.y)) * float(view.stretch_shrink)
		_put_target(Vector2.INF, Color.WHITE, false)
		hud.set_target(on_m, "★ %d m" % mm, MainLine.COLOUR, mm > 12, mm)
		_free_now = true
		return
	_put_target(Vector2.INF, Color.WHITE, false)
	hud.set_target(Vector2.ZERO, "", Color.WHITE, false)
	_last_target_source = ""
	_free_now = true


## Camera loop: a new rescue or delivery target (not a race's: they come one after another) gets a
## short look and back (camera_shots.gd), when the vehicle is slow (under LOOK_SPEED) and no
## finger or pedal is down (a held stick keeps the camera on the car), and not straight after
## the fly-in or another look.
const LOOK_SPEED := 30.0 / 3.6


func _new_target(source: String, t: Vector3) -> void:
	var fresh := source != _last_target_source or _last_target == Vector3.INF \
			or Vector2(t.x - _last_target.x, t.z - _last_target.z).length() > 30.0
	_last_target_source = source
	_last_target = t
	if not fresh or not flags.cinematic_look or source == "race" or moments == null or moments.playing():
		return
	if title != null or _phone_bench or cam_test != "" or fcam.eyed():
		return
	var p := _vehicle_position()
	var speed: float = heli.speed() if flying else absf(car.forward_speed)
	var busy: bool = hud.driver_input() or controls.held or _heli_held
	if speed > LOOK_SPEED or busy or Vector2(t.x - p.x, t.z - p.z).length() < CameraShots.NEAR:
		return
	var ground := Vector3(p.x, map.ground_height(p.x, p.z), p.z) if flying else p
	_queue_look(ground, t)


## Tree crowns near a low helicopter shake in the downwash.
func _rotor_wash() -> void:
	var strength := 0.0
	if flying:
		strength = clampf(1.0 - heli.height_above / 30.0, 0.0, 1.0)
	if strength > 0.0 or _wash_on:
		var p := heli.global_position
		map.leaf_material.set_shader_parameter("wash", Vector3(p.x, p.z, strength))
		_wash_on = strength > 0.0


func _read_input(dt: float) -> void:
	if title != null:
		# The title screen is up: the car waits, parked (loop 2b: it no longer reverses).
		car.target_dir = Vector3.ZERO
		car.steer = 0.0
		car.throttle = 0.0
		car.braking = true
		car.parked = true
		controls.release()
		return
	# Loop MW-6: Fotka holds the car (and the helicopter) still; the city goes on. Parked, not
	# just braking: a held brake at a standstill reverses (car.gd), and the car backed into the
	# buildings behind it for as long as Fotka was open (F, 2026-11-01).
	var taking_photo := fotka != null and fotka.is_open()
	if taking_photo or (promo != null and promo.holds_car()) or (first10 != null and first10.holds_car()):  # first minute v3: under the controls card
		car.target_dir = Vector3.ZERO
		car.steer = 0.0
		car.throttle = 0.0
		car.braking = true
		car.parked = true
		controls.release()
		_heli_held = false
		heli.input_dir = Vector3.ZERO
		heli.climb = 0.0
		# Astra bug hunt 2026-12-07 B-10: the race can coast while Fotka is open.
		if taking_photo and boat_race != null and boat_race.boating() and boat_race.player != null:
			var boat := boat_race.player
			boat.target_dir = Vector3.ZERO
			boat.throttle = 0.0
			boat.steer = 0.0
			boat.braking = false
			boat_race.gas_hold = false
			boat_race.nitro_hold = false
		return
	car.parked = flying
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var gas := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	var space := Input.is_physical_key_pressed(KEY_SPACE)
	if Input.is_action_just_pressed("ui_page_up"):
		cam_yaw_target -= 90.0

	if boat_race != null and boat_race.boating():
		# The boat race: the stick, keys and pedals drive the boat as they drive the car.
		if not boat_race.autopilot:
			var bkeys := {"left": left, "right": right, "up": gas, "down": down, "brake": space}
			var bstick: Vector2 = hud.stick
			var bon: bool = hud.stick_active()
			if not bon and Gamepad.stick() != Vector2.ZERO:
				bstick = Gamepad.stick()
				bon = true
			controls.arrows = hud.arrows()
			controls.drive(boat_race.player, bstick, bon, bkeys, hud.gas or Gamepad.gas(), hud.brake or Gamepad.brake(), cam_yaw, dt)
		# Astra bug hunt 2026-12-07 B-11: Point and Fixed hold gas with the stick.
		var classic := controls.scheme == Controls.CLASSIC
		var gas_hold: bool = gas or hud.gas or Gamepad.gas()
		if not classic and not boat_race.autopilot:
			gas_hold = gas_hold or boat_race.player.throttle > 0.5
		boat_race.pad_frame(gas_hold, classic)  # nitro, start, auto gas
		return
	if flying:
		# The car waits where it was left.
		car.target_dir = Vector3.ZERO
		car.steer = 0.0
		car.throttle = 0.0
		car.braking = true
		controls.release()
		_read_heli_input(left, right, gas, down)
		return

	if cam_test != "":
		if harness != null: harness._cam_test_frame(dt)
		return
	# Loop 2a: the scheme maps the stick, keys and pedals (drive_controls.gd): Point / Fixed
	# point in screen space (the camera waits while held), Classic steers car-relative.
	var keys := {"left": left, "right": right, "up": gas, "down": down, "brake": space}
	# The gamepad loop: the pad's left stick stands in for the touch stick while no finger is on it;
	# RT is GAS, LT or B is BRAKE (gamepad.gd).
	var stick: Vector2 = hud.stick
	var stick_on: bool = hud.stick_active()
	var pad_stick := Gamepad.stick()
	if not stick_on and pad_stick != Vector2.ZERO:
		stick = pad_stick
		stick_on = true
	controls.arrows = hud.arrows()  # F 2026-11-13: the fixed arrow buttons (ramped in drive_controls.gd)
	controls.drive(car, stick, stick_on, keys, hud.gas or Gamepad.gas(), hud.brake or Gamepad.brake(), cam_yaw, dt)
	# The drag (street_meet.gd) holds the strip, any gas full gas; a race's start (rivals.gd) the line; a wedding its picture.
	for a in activities.list:
		a.hold_car(car)
	_lane_tick(dt)
	# G13: the nitro (bought at the garage): the disc, Shift on a keyboard, LB or RB on a pad (N1: the
	# press is a tap that fires a bottle; car.gd). Not N: N switches the time of day.
	car.nitro_hold = car.nitro_fitted() and (hud.nitro_held or Input.is_physical_key_pressed(KEY_SHIFT) or Gamepad.nitro())
	if hud.nitro_pulse and car.nitro_owned and not car.nitro_on and venues.sound_mode() != "boat":
		car.nitro_charge = 1.0  # --pedal=nitro: one bottle after another, for shots of the flame
		car.nitro_fire()
	if venues.sound_mode() != "boat": hud.set_nitro(car.nitro_fitted(), car.nitro_charge, car.nitro_bottles, car.nitro_on)  # a boat venue owns the touch taps
	# Loop 3g-1: a pull-over holds the car; the police's test drivers (--police-auto, --trap with
	# --pedal=gas, the soak's roaming autopilot) drive it.
	if police != null and police.control_car(car, dt):
		return

	if flags.demo:
		car.target_dir = Vector3.ZERO
		car.throttle = 0.8
		car.steer = 0.0 if frame < 200 else 0.5 * sin(frame * 0.02)
	if water_test == 1 or water_test == 2:
		if harness != null: harness._water_test_frame()
	if ram_test == 1 or ram_test == 2:
		if harness != null: harness._ram_test_frame(dt)
	if flags.tram_watch >= 0:
		if harness != null: harness._tram_watch_frame()
	if first_life:
		_first_life_frame(dt)
	if flags.old_tram_flag == "follow":
		_old_tram_follow_frame()  # the vintage-tram loop


## The stick and WASD turn and fly by heading. Space, Shift (or F) and the ▲ ▼ pads set height.
## ADR-0026 used a held screen-relative direction until heading steering replaced it.
func _read_heli_input(left: bool, right: bool, up: bool, down: bool) -> void:
	var stick: Vector2 = hud.stick
	var pad_stick := Gamepad.stick()  # the gamepad loop
	if not hud.stick_active() and pad_stick != Vector2.ZERO:
		stick = pad_stick
	var flight_stick := Vector2(float(right) - float(left), float(down) - float(up))
	var length := stick.length()
	if length > 0.2:
		flight_stick = stick / length * clampf((length - 0.2) / 0.8, 0.0, 1.0)
	_heli_held = flight_stick != Vector2.ZERO
	heli.steer(flight_stick)
	var climb := float(Input.is_physical_key_pressed(KEY_SPACE)) \
			- float(Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_F))
	heli.climb = clampf(climb + hud.climb + Gamepad.climb(), -1.0, 1.0)  # the pad: RT up, LT down
	if flags.heli_stick != Vector2.ZERO:
		heli.input_dir = Vector3(flags.heli_stick.x, 0.0, flags.heli_stick.y).limit_length(1.0)
	if flags.demo and not flags.autopilot:
		# A slow circle at cruise height, for screenshots.
		var a := frame * 0.0035
		heli.input_dir = Vector3(cos(a), 0.0, sin(a)) * 0.55
		heli.climb = 0.0


## Testing aid (--autopilot): heads for the mission target, or the target of the activity of the
## kit that is on (a tour's pickup and stops). The helicopter climbs over whatever blocks it and
## comes straight down onto the target; the car slides there in a straight line, ignoring walls.
func _autopilot(dt: float) -> void:
	if _bench_ghost != null:
		_follow(_bench_ghost)
		return
	if rivals != null and rivals.drive_player():
		return
	var act := activities.targeted()
	if act != null and act.drive_player():
		return  # it drives the car itself (a ride on the app's route: rides.gd)
	if act != null and not flying and not act.flown:
		_slide_car(act.target_position(), dt)
		return
	if not missions.has_target():
		if flying:
			heli.input_dir = Vector3.ZERO
		return
	if missions.needs_heli() and not flying:
		_take_off(Heli.CRUISE)
	var t: Vector3 = missions.target_position()
	var pos := _vehicle_position()
	var to := Vector3(t.x - pos.x, 0.0, t.z - pos.z)
	var d := to.length()
	if flying:
		heli.input_dir = to / maxf(d, 0.001) * clampf(d / 80.0, 0.0, 1.0)
		var ground: float = map.ground_height(pos.x, pos.z)
		var cruise := maxf(Heli.CRUISE, t.y - ground + 20.0)
		if heli.blocked or (d > 6.0 and heli.alt_target < cruise - 1.0):
			heli.climb = 1.0
		elif d < 6.0:
			heli.climb = -1.0
		else:
			heli.climb = 0.0
		return
	_slide_car(t, dt)


## The autopilot's car: straight to `t` at 22 m/s, through walls, and it stands there.
func _slide_car(t: Vector3, dt: float) -> void:
	var to := Vector3(t.x - car.global_position.x, 0.0, t.z - car.global_position.z)
	var d := to.length()
	car.collision_mask = 0
	car.vel = Vector3.ZERO
	car.throttle = 0.0
	if d > 0.5:
		var step := minf(d, 22.0 * dt)
		car.global_position += to / d * step
		car.rotation.y = atan2(-to.x, -to.z)


## The player's car rides on a ghost driver (the bench route).
func _follow(d) -> void:
	car.collision_mask = 0
	car.global_position = d.pos
	car.rotation.y = d.yaw
	car.vel = Vector3(-sin(d.yaw), 0.0, -cos(d.yaw)) * d.v
	car.throttle = 0.0
	car.braking = false
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()


## H or the HELI / CAR button: take off from the car, or land and take the car back.
func _toggle_vehicle() -> void:
	if _phone_bench:
		return
	# Keyboard and pad input can still reach here when a venue hides the HUD.
	if (club != null and club.inside) or (lounge != null and lounge.inside) or (padel != null and padel.inside) or (tapczan != null and tapczan.inside()) or venues.inside_name() != "":
		return
	if flying and activities.load_held(hud): return  # a cow, Oskar or a TESŁO hangs under it
	if not flying:
		var grounded := activities.grounded()
		if not grounded.is_empty():
			hud.toast(str(grounded[0]), str(grounded[1]), Messages.ALERT)
			return
		# DESKA is the one job that can be done from the air.
		if jobs != null and activities.job_on() and (trend_job == null or not trend_job.padel_busy()):
			hud.toast("Najpierw dokończ kurs autem", "Finish the job by car first", Messages.ALERT)
			return
		if car.in_water:
			return  # the tow is on its way
		if not First10.heli_available(wallet):
			hud.explain_locked()
			return
		if hud.refuse_locked():
			return  # 13 Dec: the H key and the pad obey a locked HELI chip too (one toast, hud.gd)
		_take_off(Heli.CRUISE)
		if phone != null:
			phone.first_flight()
		if Gamepad.in_use():
			hud.toast(Gamepad.fmt("Lewa gałka kieruje, {rt} / {lt} to wysokość"), Gamepad.fmt("Left stick steers, {rt} / {lt} for height"))
		else:
			hud.toast("Kieruj palcem, ▲ ▼ to wysokość", "Steer with your finger, ▲ ▼ for height")
		return
	if heli.landing:
		heli.landing = false
		hud.toast("Lądowanie odwołane", "Landing cancelled", Messages.ALERT)
		return
	var why := _landing_problem(heli.global_position)
	if not why.is_empty():
		hud.toast(why[0], why[1], Messages.ALERT)
		return
	heli.landing = true
	hud.toast("Lądujemy…", "Landing…", Messages.ALERT)


## Why the helicopter can't come down at `p` to give the car back: [] if it can, else the toast
## [text, gloss, "roof" | "water" | "occupied"]. Over a roof (v0.5), or, loop 10a, over the water (the car would come back in
## the river; a bridge deck over it is fine, and so is the shallow first metres by the bank:
## the car is put on dry ground next to it).
func _landing_problem(p: Vector3, clear_spot := true) -> Array:
	if not clear_spot or map.top_height(p.x, p.z, Heli.RADIUS) > map.ground_height(p.x, p.z) + 1.0:
		return ["Wyląduj na otwartym terenie, żeby wziąć auto.", "Land on open ground to take the car.", "roof" if clear_spot else "occupied"]
	if map.in_water(p.x, p.z, map.ground_height(p.x, p.z)):
		return ["Tu nie wylądujesz: to woda. Szukaj brzegu.", "No landing on the water: find the bank.", "water"]
	return []


## The helicopter starts just above the car and rises to `height` above the ground.
func _take_off(height: float) -> void:
	var p := car.global_position
	# From the ground, not the car's y: with --at the car hasn't been set down yet.
	var ground: float = map.ground_height(p.x, p.z)
	heli.place(Vector3(p.x, ground + minf(height, 6.0), p.z), car.rotation.y, height)
	_set_flying(true)


## Recheck the place after the descent's drift before bringing the car back.
func _on_heli_landed() -> void:
	var p: Vector3 = heli.global_position
	var why := _landing_problem(p)
	var spot := Vector3.INF
	if why.is_empty():
		spot = _free_car_spot(p, heli.rotation.y)
		if spot == Vector3.INF:
			why = _landing_problem(p, false)
	if not why.is_empty():
		heli.place(p, heli.rotation.y, maxf(Heli.CRUISE, p.y - map.ground_height(p.x, p.z) + Heli.LIFT_CLEAR))
		hud.toast(why[0], why[1])
		return
	car.relocate(Transform3D(Basis(Vector3.UP, heli.rotation.y), spot))
	_set_flying(false)
	if phone != null: phone.close_flight_hook()


func _set_flying(on: bool) -> void:
	flying = on; if rivals != null: rivals.flying = on  # PLAY NOW asks for a rival in this same frame
	_fotka_car = Transform3D.IDENTITY
	heli.visible = on
	heli.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	_heli_held = false
	heli.input_dir = Vector3.ZERO
	heli.climb = 0.0
	hud.set_flying(on)


## The nearest free spot for the car near `p`, or INF (car_spot.gd).
func _free_car_spot(p: Vector3, yaw: float) -> Vector3:
	return CarSpot.find(car, map, [traffic, soft_things, trams], p, yaw)


## v0.8: a tap (or click) on a landmark shows its info card. The ray from the tapped
## pixel walks the roof grid (map_builder.pick_landmark) until it meets something
## standing; only a landmark answers.
func _on_tap(at: Vector2) -> void:
	if not _started or title != null or hud.race_view:
		return
	var p := at / float(view.stretch_shrink)
	var k: int = _pick_unghosted(cam.project_ray_origin(p), cam.project_ray_normal(p))  # sweep 2
	var card: Dictionary = map.landmark_info[k] if k >= 0 and k < map.landmark_info.size() else {}
	if activities.tapped(cam.project_ray_origin(p), cam.project_ray_normal(p), card) or card.is_empty():
		return  # a tour's guide answers it herself
	print("landmark tapped: ", card["name"])
	hud.show_info(card["name"], card["pl"], card["en"])


# --- sweep 2: a tap sees through the ghost --------------------------------------------------
## A roof-grid cell counts as see-through for a tap where the ghost takes at least this share
## of its pixels (building.gdshader keeps none in the core, ghost_keep).
const GHOST_PICK := 0.5


## Sweep 2: map_builder.pick_landmark's walk (1 m steps against the roof grid and the
## ground), stepping on through whatever the occlusion ghost has made see-through, so a tap
## on the cut-away part of a tower in front of the car picks what shows through the cut, not
## the tower. The ghost's test is ghost.gdshaderinc's, on the values _update_ghost gave
## building_mat; the camera is orthographic, so every point of the ray has the tapped
## pixel's view x, y and only the side of the car changes along it.
func _pick_unghosted(origin: Vector3, dir: Vector3) -> int:
	var radius := float(_shader_value(building_mat, "occlusion_radius", 0.0))
	var region := 0.0
	if radius > 0.0:
		var v := cam.global_transform.affine_inverse() * origin
		var car_v: Vector3 = _shader_value(building_mat, "car_view", Vector3(0, 0, -100000))
		var dv := (Vector2(v.x, v.y) - Vector2(car_v.x, car_v.y)) / radius \
				- Vector2(0.0, float(_shader_value(building_mat, "occlusion_lift", 0.2)))
		dv.x *= 0.78
		if dv.y > 0.0:
			dv.y /= float(_shader_value(building_mat, "occlusion_up", 1.35))
		region = 1.0 - smoothstep(0.74, 0.84, dv.length())
	if region < GHOST_PICK or dir.y > -0.01:
		return map.pick_landmark(origin, dir)
	var occ: Vector4 = _shader_value(building_mat, "occluder", Vector4(0, 0, 0, -1))
	var t := maxf(0.0, (origin.y - 340.0) / -dir.y)
	var end := t + 2600.0
	while t < end:
		var q := origin + dir * t
		var top: float = map.roof_height(q.x, q.z)
		if top != MapBuilder.NO_ROOF and q.y <= top:
			var side := (Vector2(q.x, q.z) - Vector2(occ.x, occ.y)).dot(Vector2(occ.z, occ.w))
			if region * smoothstep(1.0, 2.0, -side) < GHOST_PICK:
				return map.landmark_at(q.x, q.z)
		if q.y < map.terrain_height(q.x, q.z) - 0.5:
			return -1
		t += 1.0
	return -1


## A shader parameter's value on a material, or its shader's default when it was never set.
static func _shader_value(m: ShaderMaterial, key: String, fallback: Variant) -> Variant:
	var v: Variant = m.get_shader_parameter(key)
	if v == null and m.shader != null:
		v = RenderingServer.shader_get_parameter_default(m.shader.get_rid(), key)
	return fallback if v == null else v
# --- end sweep 2 ---------------------------------------------------------------------------


## The follow-camera loop: the player's zoom, one VIEWS step wider (+1) or closer (-1), saved.
func _zoom_view(steps: int) -> void:
	if flying:
		fcam.heli_view = FollowCamera.heli_step(fcam.heli_view, steps)  # the helicopter's own, this session
		return
	if hud.zoom_held:
		return  # the tour's view isn't the player's to zoom: nothing changes, nothing is saved
	base_size = fcam.ask_zoom(base_size, steps)
	settings.view = base_size
	settings.save()


## The follow-camera loop: a pinch (`ratio`: the fingers' span now / before) steps the zoom each
## time the span has changed by PINCH_STEP since the last step.
func _on_pinch(ratio: float) -> void:
	_pinch_run = 1.0 if hud.zoom_held else _pinch_run * ratio
	var closer := _pinch_run >= FollowCamera.PINCH_STEP
	if closer or _pinch_run <= 1.0 / FollowCamera.PINCH_STEP:
		_pinch_run = 1.0
		_zoom_view(-1 if closer else 1)
		hud.count_pinch(wallet)


## Foreground screens get their own input. The venue owner includes the floor 38 visit.
func _city_commands_available() -> bool:
	if not _started or title != null or hud == null or not hud.visible or get_tree().paused or hud.modal_open():
		return false
	if (padel != null and padel.inside) or (club != null and club.inside) or venues.inside_name() != "":
		return false
	if fotka != null and fotka.is_open():
		return false
	var focus := get_viewport().gui_get_focus_owner()
	return not (focus is LineEdit or focus is TextEdit)


func _unhandled_input(event: InputEvent) -> void:
	if not _city_commands_available():
		return
	var pad := Gamepad.command(event)
	if pad != "":
		_pad_command(pad)
		get_viewport().set_input_as_handled()
		return
	var flick := Gamepad.view_flick(event)
	if flick != 0:
		_rotate_camera(flick)
		get_viewport().set_input_as_handled()
		return
	var wheel := event as InputEventMouseButton
	if wheel and wheel.pressed:
		if wheel.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_view(-1)
		elif wheel.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_view(1)


func _unhandled_key_input(event: InputEvent) -> void:
	if not _city_commands_available():
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		match key.physical_keycode:
			KEY_Q:
				_rotate_camera(-1)
			KEY_E:
				_rotate_camera(1)
			KEY_C:
				_toggle_follow()
			KEY_T:
				_set_view(FollowCamera.VIEW_NORMAL if top_down else FollowCamera.VIEW_TOP_DOWN)
			KEY_H:
				_toggle_vehicle()
			KEY_B:
				# The night-buses loop: the horn (H was the helicopter's already).
				_honk()
			KEY_M:
				_primary()
			KEY_K:
				_secondary()
			KEY_N:
				_blip_sound()
				tod.next()
			KEY_R:
				# Shift+R skips to the station's next track (2026-10-30: radio.next_track() had no control).
				hud.radio_touched()  # the caption that follows is the player's own (messages.gd)
				if key.shift_pressed:
					radio.next_track()
				else:
					radio.next()
			KEY_O:
				_blip_sound()
				weather.toggle()
			KEY_P:
				_set_perf(not show_perf)
				settings.perf = show_perf
				settings.save()
			KEY_ESCAPE:
				_open_settings(true)
				if hud.pause_open():
					get_viewport().set_input_as_handled()  # the newly opened menu must not resume on this press
			KEY_U:
				# Loop G1: Auto → Low → Medium → High → Ultra → Experimental → Auto.
				_blip_sound()
				_set_quality(Tiers.AUTO if quality_choice >= Tiers.EXPERIMENTAL else quality_choice + 1)
			KEY_L:
				_flash()
			KEY_MINUS:
				_zoom_view(1)
			KEY_EQUAL:
				_zoom_view(-1)


## M / A answers the card, then the context button, then asks the dispatcher for a call.
## One offer at a time (F 2026-12-10), then A can reach KASETA, START KURS and POMOC DROGOWA.
func _primary() -> void:
	if (hud.has_method("press_card_selection") and hud.press_card_selection()) or activities.primary() or hud.press_card(0):
		return
	if not hud.press_pill():
		missions.call_now()


## K / the pad's X: the mission card's second button.
func _secondary() -> void:
	if (police == null or not police.secondary()) and not activities.secondary() and hud.has_method("press_card_secondary"):
		hud.press_card_secondary()


## L / the D-pad's left: flash the lights (loop jobs-2: the courier's challenge first, only while
## it is up).
func _flash() -> void:
	if (jobs == null or not jobs.flash()) and rivals != null:
		rivals.flash()


## The gamepad loop: a button press (gamepad.gd `command`) does what its key does.
func _pad_command(what: String) -> void:
	match what:
		"primary":
			_primary()
		"secondary":
			_secondary()
		"vehicle":
			_toggle_vehicle()
		"follow":
			_toggle_follow()
		"horn":
			_honk()
		"zoom_in":
			_zoom_view(-1)
		"zoom_out":
			_zoom_view(1)
		"radio":
			hud.radio_touched()
			radio.next()
		"flash":
			_flash()
		"map":
			_open_full_map()
		"settings":
			_open_settings(true)


## The gamepad loop (and Mac step 1's keyboard): the pad used last hides the touch pedals and pads (and the HUD speaks of the
## pad's buttons); a finger on the screen brings them back at once (hud.gd `_input`).
func _note_pad(event: InputEvent) -> void:
	var was := Gamepad.in_use()
	Gamepad.note(event)
	if hud != null and Gamepad.in_use() != was:
		hud.set_pad_mode(Gamepad.in_use(), flags.no_touch)
	# Mac step 1 (mac_mode.gd): a key that plays hides the touch pads (the HUD speaks of the
	# keys); a finger or a click brings them back (hud.gd `_input`).
	if hud != null and not hud.keys_mode and MacMode.keys_hide_pads() and MacMode.is_play_key(event):
		hud.set_keys_mode(true, flags.no_touch)


func _update_camera(dt: float) -> void:
	eyes.release(cam, sun)
	if venues.view(cam, camera_pitch, dt):
		return  # a venue off the map placed it (venues.gd: the drift stadium)
	if tapczan != null and tapczan.room_view(cam, camera_pitch):
		return
	if lounge != null and lounge.inside:
		# Senatorek (lounge.gd): the same fixed cutaway view.
		var lb := Basis.from_euler(Vector3(deg_to_rad(camera_pitch), deg_to_rad(lounge.yaw), 0.0))
		cam.size = lounge.view_size
		cam.global_transform = Transform3D(lb, lounge.centre + lb.z * 120.0)
		cam.far = 300.0
		return
	if club != null and club.inside:
		# The club's room (club.gd): a fixed cutaway view from its open corner.
		var cb := Basis.from_euler(Vector3(deg_to_rad(camera_pitch), deg_to_rad(club.yaw), 0.0))
		cam.size = club.view_size
		cam.global_transform = Transform3D(cb, club.centre + cb.z * 120.0)
		cam.far = 300.0
		return
	if promo != null and promo.frame(dt):
		return  # Promo Mode (promo_mode.gd) placed the camera
	if flags.free_cam:
		_update_free_camera()
		return
	if flags.solo_site != "" and not flags._free_cam_car:
		car.visible = false  # a landmark alone (--solo): no car, nothing but the model
	var vehicle: Node3D = heli if flying else car
	var boat_view := boat_race != null and boat_race.v2_camera(flying)
	var speed: float = boat_race.player.speed() if boat_view else (heli.speed() if flying else absf(car.forward_speed))
	if top_down:
		fcam.stop_turning()
		cam_yaw = 0.0
		cam_yaw_target = 0.0
	elif flying and follow:
		cam_yaw = fcam.follow_heli(cam_yaw, rad_to_deg(heli.rotation.y), rad_to_deg(heli.yaw_rate), dt)
		cam_yaw_target = cam_yaw
	elif follow or fcam.eyed():
		var classic := controls.scheme == Controls.CLASSIC
		cam_yaw = fcam.follow_yaw(cam_yaw, rad_to_deg(car.rotation.y), speed, controls.camera_waits() and not fcam.eyed(), controls.held,
				controls.since_release, 0.0 if fcam.eyed() else FollowCamera.FULL_SPEED if classic else FollowCamera.FULL_SPEED_POINT, dt,
				FollowCamera.TURN_GAIN if classic else FollowCamera.RETURN_GAIN)
		cam_yaw = eyes.yaw_now(fcam.mode, cam_yaw, rad_to_deg(car.rotation.y))
		cam_yaw_target = cam_yaw
	else:
		fcam.stop_turning()
		cam_yaw = lerpf(cam_yaw, cam_yaw_target, 1.0 - exp(-8.0 * dt))
	_boat_look = boat_race.look(dt) if boat_race != null and not flying else Vector2.ZERO  # the Szprotka look
	var focus := vehicle.get_global_transform_interpolated().origin
	focus.y += flags.cam_lift
	var shot := activities.close_shot(focus)  # a quest's close shot (activity.gd: the race back's grid)
	focus = Vector3(shot.x, shot.y, shot.z)
	var lens := fcam.eyed() and shot.w >= 1.0  # a quest's own picture is taken from above in every view
	cam_yaw = cam_yaw if lens else activities.turned(cam_yaw, top_down)
	var basis := Basis.from_euler(Vector3(deg_to_rad(_view_pitch()), deg_to_rad(cam_yaw), deg_to_rad(_boat_look.y)))
	var size: float
	var focus_rate := FollowCamera.FOCUS_RATE
	if flying:
		# Aim between the helicopter and its shadow so both stay in view near the usual height;
		# higher up aim nearer the helicopter (the shadow leaves the view), so it stays in the
		# middle of the screen, and widen the view a little, up to HELI_WIDEN_MAX.
		focus.y -= heli.above_ground * heli_aim_share(heli.above_ground)
		fcam.fly_step(dt)  # the rising chase's flight angle
		var heli_view := (fcam.heli_view + heli_widen(heli.above_ground)) * shot.w  # its own zoom, not the car's
		var heli_zoom := fcam.heli_view * FollowCamera.HELI_SPEED_ZOOM * clampf(speed / Heli.MAX_SPEED, 0.0, 1.0)
		size = heli_view + heli_zoom
		_view_size = fcam.zoom_step(_view_size, heli_view, heli_zoom, dt)
		focus_rate = 3.5
	else:
		# The coffee run's bike (car.gd model "bike", Autopilot playtest 2026-11-06: at the car's view
		# it could not be told from a car): the view closes in to BIKE_VIEW of the player's, eased
		# by zoom_step like the speed zoom, and back out when the car returns.
		var bike: bool = car.model == "bike"
		var boating: bool = boat_race != null and boat_race.boating()
		var view := fcam.start_from(base_size, FollowCamera.is_shared(bike or boating, shot.w), boating or _phone_bench or flags.bench or flags.probe) * (CoffeeRun.BIKE_VIEW if bike else 1.0) * shot.w
		var zoom := fcam.speed_zoom(view, speed, car.top_speed() if bike else car.max_speed * car.top_mult, top_down, dt) if not boat_view else boat_race.v2_zoom(fcam, view, speed, top_down, dt)
		if boating:
			var share := boat_race.view_share(speed)  # boat_race.gd: the rings stay readable, flat out it opens up
			view *= share.x
			zoom *= share.y
		size = view + zoom
		_view_size = fcam.zoom_step(_view_size, view, zoom, dt)
	# The look-ahead along the way it goes, and the dead zone's window (follow_camera.gd).
	var forward := Vector3(-basis.z.x, 0.0, -basis.z.z).normalized() \
			if follow and not flying and not top_down and controls.scheme == Controls.CLASSIC else Vector3.ZERO
	fcam.lead_rate = FollowCamera.lead_pace(FollowCamera.TRIAL_LEAD_RATE if FeelTune.trial.has("ahead") else FollowCamera.LEAD_RATE, _view_size) if forward != Vector3.ZERO else FollowCamera.LEAD_RATE
	var lead := boat_race.camera_lead(fcam, _view_size, dt) if boat_view else fcam.lead_step(heli.vel if flying else car.vel, Heli.MAX_SPEED if flying else car.max_speed * car.top_mult,
			_view_size, dt, forward, FollowCamera.HELI_LEAD if flying else FollowCamera.lead_share(_view_size) if forward != Vector3.ZERO else FollowCamera.LEAD_MAX)
	cam_focus = fcam.focus_step(cam_focus, focus + lead, basis, _view_size, focus_rate, dt)

	var vsize := _view_size * (boat_race.view_k(dt) if boat_race != null and not flying else 1.0)  # the nitro's wider view
	cam_focus = boat_race.frame_focus(cam_focus, focus, basis, vsize) if boat_view else cam_focus
	var distance := maxf(CAMERA_DISTANCE, vsize * 1.6)
	var view_xf := Transform3D(basis, _snap_to_pixels(cam_focus, basis, vsize) + basis.z * distance)
	var cinematic := moments != null and moments.frame(view_xf, _view_size, dt)
	if cinematic:
		# A cinematic moment (camera_shots.gd) placed the camera: snap where it put it.
		var b := cam.global_transform.basis
		cam.global_transform = Transform3D(b, _snap_to_pixels(cam.global_transform.origin, b, cam.size))
	else:
		cam.size = vsize
		cam.global_transform = view_xf if tapczan == null else tapczan.sway(view_xf)
		if boat_race != null:
			boat_race.shake_cam(cam, vsize)
		if crash_fx != null and not flying and (boat_race == null or not boat_race.boating()): crash_fx.shake_cam(cam, vsize)
	var driving := not cinematic and not flying and not top_down and (boat_race == null or not boat_race.boating())
	cam.far = _camera_far(maxf(CAMERA_DISTANCE, cam.size * 1.6), size, driving)
	if driving and lens:
		eyes.place(cam, sun, car, fcam.mode, cam_yaw, quality, dt, map)


## --cams: camera `i` of the list becomes the free camera (what it leaves out stays the run's).
func _apply_cam(i: int) -> void:
	var c: Dictionary = flags._cams[i]
	_free_cam_at = c["at"]
	if not is_nan(c["yaw"]):
		cam_yaw = c["yaw"]
		cam_yaw_target = cam_yaw
	if not is_nan(c["pitch"]):
		camera_pitch = c["pitch"]
	if not is_nan(c["size"]):
		base_size = c["size"]


## How high over the focus the free camera's bottom edge stays (m): above the tallest ground near it.
const FREE_CAM_CLEAR := 80.0

## --cam: the free camera's frame (see free_cam): the view fixed on its point.
func _update_free_camera() -> void:
	var focus: Vector3 = flags.step_cam_move(self, get_process_delta_time())
	if is_nan(focus.y):
		focus.y = map.ground_height(focus.x, focus.z)
	focus.y += flags.cam_lift
	car.visible = flags._free_cam_car
	cam_focus = focus
	cam_yaw_target = cam_yaw
	_view_size = base_size
	# F (2026-11-21, the stadium reel: a blue strip under the frame): a wide, shallow view's bottom
	# edge started below the ground, so the ground nearest the screen's foot lay behind the near
	# plane and the sky's colour showed. Back far enough that the bottom edge stays FREE_CAM_CLEAR m
	# over the focus (an orthographic view looks the same from any distance).
	var pitch := _view_pitch()
	if specimen_pitch:
		pitch = minf(camera_pitch, 35.0)  # Use the specimen camera's requested angle, including upward views.
	var sp := sin(deg_to_rad(maxf(absf(pitch), 5.0)))
	var cp := cos(deg_to_rad(pitch))
	var dist := maxf(CAMERA_DISTANCE, (0.5 * _view_size * cp + FREE_CAM_CLEAR) / sp)
	var xf := FollowCamera.free_view(focus, cam_yaw, pitch, _view_size, dist)
	cam.size = _view_size
	cam.global_transform = Transform3D(xf.basis, _snap_to_pixels(xf.origin, xf.basis, _view_size))
	cam.far = _camera_far(maxf(dist, cam.size * 1.6), _view_size)


## A point moved onto the pixel grid of a view `size` m tall turned `basis` (across and up the
## screen), so the city doesn't shimmer while the camera moves.
func _snap_to_pixels(p: Vector3, basis: Basis, size: float) -> Vector3:
	var texel := size / float(maxi(sv.size.y, 1))
	var r := p.dot(basis.x)
	var u := p.dot(basis.y)
	return p - basis.x * (r - snappedf(r, texel)) - basis.y * (u - snappedf(u, texel))


## Loop 2b: the camera's far plane, just past the lowest ground the view can show (the
## slab's walls, the river below the city: FAR_MARGIN). Godot's sun shadow covers an
## orthographic camera's whole depth, near to far (it ignores the light's max distance for
## them), so this sizes the shadow: far was 1,500 m past the view, a shadow map ~2 km across
## drawing every caster in it (the shadow pass had twice the main pass's draw calls) at
## ~0.5 m a texel. The depth is also chosen so the shadow's bounding sphere (Godot fits the
## near-far box's diagonal) keeps one size while the view widens with speed: texels that
## change size make the shadows' pixel edges crawl. Driving keeps that diagonal in steps with
## hysteresis, and the far plane moves as needed to keep the fit as the view widens.
const FAR_MARGIN := 130.0

## The helicopter's framing (GAMEPLAY_PLAN 3.1, 2026-11-03). The camera aims this share of the
## height down from the helicopter: half way to the shadow up to AIM_LOW_TOP, AIM_HIGH from
## AIM_HIGH_FROM up. At the 30° pitch the helicopter and its shadow are h·cos 30° apart on screen,
## so the old fixed half put it at the top edge from ~250 m (12 % from the top at 330 m).
## Build 20: 40 m (was 50): the helicopter's own 116 m start view, narrower than the 143 m this
## was set at, put it 30 % from the top at 65-70 m up.
## F 2026-12-20: 10 and 120 (were 40 and 140) with the closer 90 m start, which put the helicopter
## 25 % from the top at 60-80 m up (check_heli_view.gd keeps it in 30-50 % at every zoom step).
const AIM_LOW_TOP := 10.0
const AIM_HIGH_FROM := 120.0
const AIM_HIGH := 0.1
## The view widens HELI_WIDEN_RATE m a metre over cruise height, never more than this (m): wider showed
## the map's edge and the sky past it from mid-map. F 2026-12-20 playtest: 0.8 m a metre up to 140 m
## flew a ~220 m view at 130 m up with a tiny helicopter; now 0.4 up to 70 m (~150 m there).
const HELI_WIDEN_RATE := 0.4
const HELI_WIDEN_MAX := 70.0


static func heli_aim_share(above_ground: float) -> float:
	return lerpf(0.5, AIM_HIGH, smoothstep(AIM_LOW_TOP, AIM_HIGH_FROM, above_ground))


static func heli_widen(above_ground: float) -> float:
	return minf(maxf(above_ground - Heli.CRUISE, 0.0) * HELI_WIDEN_RATE, HELI_WIDEN_MAX)


var _boat_look := Vector2.ZERO  ## boat_race.gd `look` this frame: (degrees lower, degrees of roll)
var boat_camera_reset := func() -> void: fcam.reset_boat_frame(); _boat_look = Vector2.ZERO; _view_size = base_size; cam_focus = car.global_position if is_instance_valid(car) and car.is_inside_tree() else cam_focus  # WORKAROUND(arch): TD-53, every v2 exit hands the view back to the car
## The camera's pitch this frame: the road view's straight down, or the player's setting.
func _view_pitch() -> float:
	return activities.tilted(TOP_DOWN_PITCH if top_down else minf(fcam.pitch_now(camera_pitch) + _boat_look.x, -10.0))


func _camera_far(distance: float, size: float, driving := false) -> float:
	var pitch := _view_pitch()
	var aspect := float(sv.size.x) / float(maxi(sv.size.y, 1))
	# The view's centre ray meets the ground this far past the focus: the focus's height over the
	# ground under it along the ray (1 / sin pitch), the camera's own aim over the helicopter's
	# ground, not the roof under it (that cut the ground at the screen's top over tall buildings,
	# leaving their upper floors floating over the sky's colour).
	var above := 0.0
	if flying:
		above = maxf(cam_focus.y - minf(map.ground_height(cam_focus.x, cam_focus.z), heli.global_position.y - heli.above_ground), 0.0)
	var low := FAR_MARGIN + above / sin(deg_to_rad(maxf(absf(pitch), 5.0)))
	# The widest this zoom gets: the car's view at top speed, the helicopter's as it is.
	var widest := maxf(cam.size, size if flying else fcam.widest(base_size, top_down))
	return cam.near + fcam.shadow_depth(cam.size, widest, aspect, pitch, distance, CAMERA_DISTANCE, low, driving)


const STOP_DRAWS := 24




# --- Loop 3c: the city in sectors ---------------------------------------------------------
# Kept in one block so other loops' changes to this file merge cleanly. The streamer
# (sector_streamer.gd) owns the map node and the sectors; this block opens it, feeds it the
# camera every frame, gives new sectors the game's state (the time of day, the quality's
# shadows, the fine detail, --exp) and runs the streaming test aids: --monolithic (the whole
# city built at once from centrum.json, as before loop 3c: the pixel diff's reference),
# --sectors=all (every sector loaded and kept), --sectors=proxies (only the sectors the car stands
# in, everything else as its proxy, to look at them), --stream-log (each load and unload with its
# frame and main-thread ms), --spots=X,Z,H/X,Z,H/... with --shots=F1,F2,... (spot k: the car
# jumps there, heading H degrees, 90 frames before shot k, and the sectors the view needs are
# finished 30 frames before it; tools/check_streaming.gd), --stream-soak=MINUTES (the car on
# autopilot over the whole map, the view widening and narrowing, the helicopter for the last
# third; then the streaming numbers, and the game quits).

const SectorStreamer := preload("res://scripts/sector_streamer.gd")
var streamer: SectorStreamer
## Also written by a command-line flag (dev_flags.gd).
var _soak_minutes := 0.0
var _soak_route: Array[Vector2] = []
## Also written by a command-line flag (dev_flags.gd).
var _soak_leg := 0
const PASS_CAR_SPEED := 45.0
const PASS_EVENT_S := 7.0
## Frames since the pass put the vehicle at its start (-1 once the pass runs: the numbers count
## from the first frame at least 180 frames on with nothing left to load).
## Also written by a command-line flag (dev_flags.gd).
var _pass_frames := 0


## Loop 3d-1: "" when the city this run needs is there, else what is missing and how to make it
## (the sector split and the prebuilt sectors are derived, not committed: tools/setup_map.sh).
func _missing_map() -> String:
	if flags.monolithic:
		return "" if FileAccess.file_exists(MAP_PATH) else "map: no %s (the committed map data)" % MAP_PATH
	var use_prebuilt := (flags.prebuilt or not OS.has_feature("editor")) and flags.solo_site == ""
	if use_prebuilt and not ResourceLoader.exists("res://map/index.res"):
		return "map: the prebuilt sectors are missing (map/index.res, sectors/*.scn): run tools/setup_map.sh once (docs/DEVELOPMENT.md \"Map data\")"
	if use_prebuilt:
		return CityBarriers.prebuilt_rules_issue()
	if not FileAccess.file_exists("res://map/index.json"):
		return "map: the sector split is missing (map/index.json, sectors/*.json): run tools/setup_map.sh once (docs/DEVELOPMENT.md \"Map data\")"
	return ""


func _open_streamed_city(world: Node3D, flat_mat: ShaderMaterial) -> Dictionary:
	streamer = SectorStreamer.new()
	streamer.name = "SectorStreamer"
	streamer.load_all = flags._sectors_all
	streamer.proxies_only = flags._sectors_proxies
	streamer.log = flags._stream_log
	streamer.capture_stats = _soak_minutes > 0.0
	streamer.look_ahead = flags._stream_ahead
	streamer.slow_ms = flags._stream_slow
	streamer.gate_pieces = flags._stream_gate
	streamer.city_experiments = flags._exp
	add_child(streamer)
	streamer.sector_ready.connect(_on_sector_ready)
	var use_prebuilt := (flags.prebuilt or not OS.has_feature("editor")) and flags.solo_site == ""
	flags.note_barrier_look(use_prebuilt)  # W2: the prebuilt city's barriers are the look it was baked in
	var start_position := Callable()
	var street_geometry := false
	if harness != null: start_position = harness._place_start_callback()
	if harness != null: street_geometry = harness.street_geometry_only()
	var data := streamer.open(world, use_prebuilt, building_mat, flat_mat, start_at, start_position, street_geometry)
	map = streamer.map
	building_mat = map.building_material
	GpuQuirks.apply_prebuilt_shaders(building_mat, map.flat_material)
	# The ground's AO flags (--debug-ao, --no-ao) on either path's material.
	map.flat_material.set_shader_parameter("debug_ao", flags.debug_ao)
	map.flat_material.set_shader_parameter("ao_strength", 0.0 if flags.no_ao else 1.0)
	if flags._pass_kind != "":
		if harness != null: _soak_route = harness._pass_route(data)
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://stream_soak_result.txt"))
	elif _soak_minutes > 0.0:
		if harness != null: _soak_route = harness._soak_tour(data)
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://stream_soak_result.txt"))
	return data


## The map's own nodes and every loaded sector's (not the proxies).
func _city_nodes() -> Array[Node]:
	var out: Array[Node] = []
	for c in map.get_children():
		if c.name == "Sectors":
			for s in c.get_children():
				out.append_array(s.get_children())
		elif c.name != "Proxies":
			out.append(c)
	return out


## A sector (or, --monolithic, the whole city's map) joins the per-sector lists: its soft lines
## (step 7; with --no-soft, their colliders back), its panels (W6, the broken ones shown again) and
## its lamp heads for the wet streaks (ADR-0036). Its Panels and Slogans also join the visibility trial.
func _add_sector_lists(root: Node3D) -> void:
	wet_streaks.add_sector(root)
	if barrier_cull != null:
		barrier_cull.add_sector(root)
	if soft_things != null:
		soft_things.add_sector(root)
		panel_states.add_sector(root)


## A sector's nodes take what the rest of the city has: the night-only ones shown with the
## lights, small casters' shadows as _apply_extras last set them (the quality, the governor's
## GPU level, the wide view; loop G1).
func _on_sector_ready(root: Node3D) -> void:
	_add_sector_lists(root)
	# Loop MW-2: the storefronts first (the neon atlas, a Neon holder of their own goes in below).
	if storefronts != null:
		storefronts.on_sector_ready(root)
	if buses != null:
		buses.on_sector_ready(root)  # the night-buses loop: the sector's shelters become stops
	var lit := tod != null and tod.lit()
	var small: bool = _small_cast == 1 if _small_cast >= 0 else bool(Tiers.value(quality, "small_shadows"))
	var cast := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if small else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Sweep 2 x loop 3c: each sector holds its own "Neon" node (not the map's root, where
	# _neon_materials looks), so its signs' shared material joins the ghost's list here.
	var neon := root.get_node_or_null("Neon")
	if neon != null:
		for c in neon.get_children():
			var ng := c as GeometryInstance3D
			var nm := ng.material_override as ShaderMaterial if ng != null else null
			if nm != null and not _neon_mats.has(nm):
				_neon_mats.append(nm)
	for n in root.find_children("*", "", true, false):
		if n.is_in_group("night_lights"):
			(n as Node3D).visible = lit
		if n.is_in_group(MapBuilder.SMALL_CASTERS):
			(n as GeometryInstance3D).cast_shadow = cast


func _stream_frame(dt: float) -> void:
	if streamer != null:
		if _soak_minutes > 0.0:
			if harness != null: harness._soak_frame(dt)
		streamer.update(cam_focus, _vehicle_position(), cam)
	if flags._spots.is_empty() or shots.is_empty():
		return
	var sorted := shots.duplicate()
	sorted.sort()
	for k in mini(flags._spots.size(), sorted.size()):
		if frame == sorted[k] - 90:
			if harness != null: harness._jump_to_spot(flags._spots[k])
		elif frame == sorted[k] - 30 and streamer != null:
			streamer.finish_view(cam_focus, cam)


## The loading fix: a look at a new target (camera_shots.gd) is about to show the target and the
## way there: the streamer loads the target's sectors (its view, as it could turn) and the halfway
## view's next, while the camera is still on its way.
## The look waits for them, at most LOOK_WAIT_MS (the camera stays on the vehicle meanwhile): a
## target 2-3 km off needs 5-8 sectors, ~1.2 s of loading on the iPhone 11. [from, to, since (ms)];
## empty: none waiting.
const LOOK_WAIT_MS := 1500
## The look's own length once it starts (camera_shots.gd's legs, and half a second to spare), and
## the most between two views of its way the streamer loads for (the west-sectors fix).
const LOOK_TIME := CameraShots.OUT_TIME + CameraShots.HOLD_TIME + CameraShots.BACK_TIME + 0.5
const LOOK_STEP := 60.0
var _look_queued: Array = []
var _look_requests: Array[Array] = []


func _queue_look(from: Vector3, to: Vector3) -> void:
	if streamer == null:
		var screen := get_viewport().get_visible_rect().size
		moments.look_at_target(from, to, cam_yaw, camera_pitch, _view_size, screen.x / maxf(screen.y, 1.0))
		return
	var time := LOOK_WAIT_MS / 1000.0 + LOOK_TIME
	# The west-sectors fix (2026-11-01): the sectors each view of the look will show (its frustum,
	# towers and all), not a square round the target: the target's view first, then the way there
	# (the views between the car's, MID's and the target's, at most LOOK_STEP m apart).
	var screen := get_viewport().get_visible_rect().size
	var aspect := screen.x / maxf(screen.y, 1.0)
	var kf := CameraShots.look_keys(from, to, cam_yaw, camera_pitch, _view_size, aspect)
	var way: Array = []
	for i in kf.size() - 1:
		var a: Array = kf[i]
		var c: Array = kf[i + 1]
		var n := clampi(ceili((a[0] as Vector3).distance_to(c[0]) / LOOK_STEP), 1, 40)
		for j in n + 1:
			var t := float(j) / float(n)
			way.append([(a[0] as Vector3).lerp(c[0], t), lerpf(a[1], c[1], t)])
	streamer.drop_expected(_look_requests)
	_look_requests = [streamer.expect_shot([kf[-1]], cam_yaw, camera_pitch, aspect, time),
			streamer.expect_shot(way, cam_yaw, camera_pitch, aspect, time, 1)]
	_look_queued = [from, to, Time.get_ticks_msec()]


## Driving cancels the queued look or skips a look at a target already in progress.
func _look_frame() -> void:
	if _look_queued.is_empty():
		if flags._pass_kind == "" and moments != null and moments.moment == "look" and hud.driver_input():
			moments.skip()
		return
	var waited := Time.get_ticks_msec() - int(_look_queued[2])
	if flags._pass_kind == "" and hud.driver_input():
		# Astra bug hunt 2026-12-07 D12: release the cancelled look's streaming priorities.
		streamer.drop_expected(_look_requests)
		_look_requests.clear()
		_look_queued = []
		return
	if not streamer.expected_in(1) and waited < LOOK_WAIT_MS:
		return
	var screen := get_viewport().get_visible_rect().size
	moments.look_at_target(_look_queued[0], _look_queued[1], cam_yaw, camera_pitch, _view_size, screen.x / maxf(screen.y, 1.0))
	streamer.hold_expected(LOOK_TIME)  # the west-sectors fix: kept for the whole look, however long the wait
	print("camera: the look waited %d ms for its %d sectors%s" % [waited, streamer.expected_keys(1).size(),
			"" if streamer.expected_in(1) else " (not all in)"])
	_look_queued = []
	_look_requests.clear()

