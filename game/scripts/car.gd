extends CharacterBody3D
## Arcade car: forward speed from throttle and brake, steering that needs a little
## speed, and lateral grip that lets the tail slide when braking hard.
## It can flash its headlights (the street-race challenge). When the city's
## lights are on (`lights`, set by the game), its head and tail lamps glow, a
## spotlight lights the road and the walls ahead, and soft cones lie on the road.
##
## Loop 2a (the feel on a phone, measured by tools/check_steering.gd): the most it turns
## depends on speed (sharp when slow, calm when fast: full-lock radius ~2.5 m at 20 km/h,
## ~8.5 m at 50, ~23 m at 90; it was 2.3 / 6.4 / 11.5 m, a 4 g swerve at speed); it pivots
## a little from a standstill with the gas on; the steering is smoothed over 0.08 s;
## point-to-steer (target_dir) turns at a rate set by the heading error with a touch of
## yaw damping, so it settles on the direction without overshooting, and pointing well
## behind at speed brakes first and then turns; a big turn holds the speed (off the gas)
## until it is done; pointing into a wall it is touching, it follows the wall instead. The gas sets a target speed (a light push cruises slowly). Walls: the car keeps what slides along them (was 8 % lost every
## frame of contact), a glancing hit turns it along the wall, a head-on one pushes it back a
## little, and if it is pinned (touching something fixed, getting nowhere, with the gas or
## brake on) for 1.5 s it is turned out of the wall; pinned again soon after, `stuck` asks
## the game to put it on a free spot. Queued against a traffic car is not pinned (until the
## driving-feel loop's CAR_PUSH_TIME, below).
##
## The driving-feel loop (2026-10-30, "the car sticks to everything"): a front corner that
## clips something small (a post, a bench, a parked or traffic car's corner) slips the car
## sideways past it with most of its speed (`_corner_slip`) instead of stopping it dead; held
## against a car or tram for CAR_PUSH_TIME with the gas on, it steers round it like a wall (and
## is turned out after UNSTICK_TIME, never sent to a free spot for it); a kerb takes 3 % of the
## speed (was 8 %) once per KERB_GAP however many kerb lines it crosses (an island is two), and
## the raised ground drags at 0.25/s (was 0.6).
##
## Loop 10a: in the water (the river, a pond: `water_at`, the map's test) it splashes once
## (`splashed`), takes no gas or steering, slows hard and settles a little, bobbing, then goes
## under nose first (2026-12-05, F: drive in at a beach, drown, come back), until the game tows
## it out onto dry land (`leave_water`).

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

const Access := preload("res://scripts/access.gd")
const Contact := preload("res://scripts/car_contact.gd")
const StopAssist := preload("res://scripts/stop_assist.gd")
const Models := preload("res://scripts/models.gd")
const LaneAssist := preload("res://scripts/lane_assist.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const PullCurve := preload("res://scripts/pull_curve.gd")

## Collision listeners (all three signal speeds are closing m/s, with corner-slip attenuation):
##   Closing   | jobs/jars, rides, tours, bar crawl, VIPKAC, chatter, horns, collision feedback
##             | and Tajny delivery.
##   Own share | police bumps/ram, road-life fault and race blame (rivals and Tajny).
##   Response  | Mid2 uses measured closing and the incoming velocity. Older presets use the
##             | first-slide legacy speed and traffic's player_vel sample.
## Read last_hit_own synchronously inside the signal callback for that collider's own approach.
var last_hit_own := 0.0

## The first qualifying hit in a contact episode with this collider (e.g. a police strike or jars).
signal bumped(collider: Object, speed: float)
## Each qualifying contact tick per collider, measured at closing speed.
signal bump_pressure(collider: Object, speed: float)
## The first slide's legacy response speed for traffic shove and daze.
signal traffic_contact(collider: Object, speed: float)
## Mid2 forward contact constraint and episode onset, with the pre-move velocity and best point.
signal mover_contact(collider: Object, closing: float, incoming: Vector3, normal: Vector3, point: Vector3, began: bool)
## The legacy strongest-hit event, used by Tajny's gameplay.
signal impact(collider: Object, speed: float)
## The strongest new episode this tick, ranked by tier and then closing speed.
signal collision_feedback(collider: Object, tier: CollideRules.Feedback, point: Vector3, normal: Vector3, incoming: Vector3)
## v1.0 juice: sliding along something fixed at `speed` m/s, at most SCRAPE_EVERY s apart
## (crash_fx.gd throws a few sparks from `at`, the contact, out along `normal`).
signal scraped(at: Vector3, normal: Vector3, speed: float)
const SCRAPE_EVERY := 0.07
var _scrape_wait := 0.0
## Loop 2a: pinned twice within a few seconds; the game moves the car to a free spot.
signal stuck
## Roadside assistance put the car back on a road, from a wall or out of the water (main.gd emits it).
signal towed
## G13b: the nitro just lit (sfx whoosh, a buzz in main.gd).
signal nitro_started
## G17 (2026-11-02): jammed among traffic cars for JAM_TIME s (never fixed walls); the game tows it.
signal jammed
## Loop 10a: rolled into the water, at `speed` m/s (once; the game splashes and tows it out).
signal splashed(speed: float)
signal relocated

@export var max_speed := 30.0        # m/s, about 108 km/h
## Loop 3d-1: the most the gas asks for here (main.gd sets it in a pedestrian zone: 20 km/h).
var zone_cap := INF
@export var accel := 15.0
@export var brake_decel := 30.0
@export var reverse_speed := 7.0
@export var grip := 16.0
@export var drift_grip := 5.0
## Steering (loop 2a): the most the car turns (rad/s) is turn_cap when slow and
## turn_pull / speed + turn_floor at speed (turn_pull is the sideways pull, m/s²).
@export var turn_cap := 1.8
@export var turn_pull := 10.0
@export var turn_floor := 0.3
## Turning from a standstill with the gas fully on (rad/s); it needs ~2 m/s for full lock.
@export var pivot := 1.4
## Steering input smoothing (s).
@export var steer_time := 0.14
## How much of the gas the car answers with at once (0..1): the rest builds with the gas held,
## so a light touch pulls away gently (Cruise 0.25, Sport 0.35).
@export var onset := 0.25
## G4 (F, 2026-11-01): "very drifty and sensitive, this is a city, not a racer". Two handling
## profiles of the same car (settings.gd `handling`, Settings → Jazda): CRUISE (the default) holds
## the road (stronger grip, a lower steering limit at speed, slower steering, a softer gas) and
## SPORT is the loop 2a feel. `set_handling` writes the numbers; check_handling.gd measures both.
##
## GROUNDED ("Realnie", F 2026-11-04: "driving feels too arcade") is the same car with weight
## (`weighty`): the brakes bite progressively to about 1.1 g instead of 3 g, the car coasts on
## rolling and air drag instead of stopping off the gas, the yaw follows the steering through the
## body's inertia (a short lag that grows with speed), the turn is limited by the tyres' sideways
## grip (about 1.5 g, so a fast corner needs braking first), and the load moves: braking puts weight
## on the nose (sharper turn-in, a lighter tail that can step out), the gas lifts it (a little
## wider), and braking and turning share one friction circle, so hard braking in a bend slides.
## The body pitches and rolls on a damped spring from the real accelerations. The pull (accel),
## the top speed and every wall rule are the other profiles' own, so races and the drag are fair.
## F 2026-12-25 (four days after it became the default: "the steering is heavy, not agile or sensitive
## enough"): in the first 0.3 s of a turn it had turned half as far as the arcade car. It now answers
## about as quickly and holds a tighter line; its weight stays in the brakes, the coasting, the load
## and the tail (check_handling.gd `_turn_in`).
enum Handling { CRUISE, SPORT, GROUNDED }
const PROFILES := {
	Handling.CRUISE: {"grip": 16.0, "drift_grip": 5.0, "turn_cap": 1.8, "turn_pull": 10.0, "turn_floor": 0.3,
			"pivot": 1.4, "steer_time": 0.14, "onset": 0.25, "weighty": false},
	Handling.SPORT: {"grip": 9.0, "drift_grip": 1.6, "turn_cap": 2.3, "turn_pull": 18.0, "turn_floor": 0.35,
			"pivot": 1.5, "steer_time": 0.08, "onset": 0.35, "weighty": false},
	# turn_pull is the tyres' sideways grip here (m/s², with no floor: turn = turn_pull / speed).
	Handling.GROUNDED: {"grip": 11.0, "drift_grip": 5.0, "turn_cap": 2.05, "turn_pull": 15.0, "turn_floor": 0.0,
			"pivot": 1.35, "steer_time": 0.09, "onset": 0.22, "weighty": true},
}
## The controls plan PR 2: Realnie's steering at the slider's sharp end (STEER_FULL and on): the
## turn limit and pivot of Sport, a quicker wheel and a little more of the tyres' sideways grip used.
const GROUNDED_SHARP := {"turn_cap": 2.35, "turn_pull": 17.0, "pivot": 1.5, "steer_time": 0.065}
## ... and at CRUISE_AT (calmer than Realnie was; left of CRUISE_AT the slider's gain calms it more).
const GROUNDED_CALM := {"turn_cap": 1.45, "turn_pull": 10.5, "pivot": 1.05, "steer_time": 0.16}
## The slider's setting default (settings.gd CHARACTER_DEFAULT), where Realnie keeps its own numbers,
## so a player who never moved the slider drives PROFILES' Realnie exactly.
const REALNIE_AT := 0.65
## GROUNDED's numbers (see PROFILES). The brakes' peak (m/s²) and how long they take to build to it
## from BRAKE_FIRST of it (s); the coast off the gas (m/s², plus AIR_DRAG × speed²) and the engine
## braking when the gas asks for less than the speed now.
const GR_BRAKE := 11.0
const BRAKE_FIRST := 0.45
const BRAKE_BUILD := 0.25
const COAST := 1.4
const AIR_DRAG := 0.0012
const ENGINE_BRAKE := 2.6
## The yaw's lag behind the steering (s): YAW_LAG + YAW_LAG_V × speed (0.02 s slow, 0.044 s at 108 km/h);
## the steering's own smoothing grows by speed / STEER_SLOW (×1.15 at 108 km/h).
const YAW_LAG := 0.02
const YAW_LAG_V := 0.0008
const STEER_SLOW := 200.0
## The load (-1 full gas lift .. +1 full braking on the nose) follows the pull with the suspension's
## LOAD_TIME; it scales the turn by 1 + LOAD_STEER × load and the tail's grip by 1 - LOAD_REAR × load.
const LOAD_TIME := 0.12
const LOAD_STEER := 0.18
const LOAD_REAR := 0.25
## The body's pitch and roll (rad) per unit of load and per m/s² of sideways pull, on a spring of
## BODY_HZ with BODY_DAMP damping (a little overshoot as it settles).
const BODY_PITCH := 0.045
const BODY_ROLL := 0.0055
const BODY_HZ := 1.9
const BODY_DAMP := 0.45
## True in GROUNDED (set by set_handling).
var weighty := false
## GROUNDED: the load now (see LOAD_TIME), the brakes' build (0..1) and the body spring's state.
var nose_load := 0.0
var _brake_build := 0.0
var _pitch_v := 0.0
var _roll_v := 0.0
var handling := Handling.CRUISE
## H1 (F 2026-11-22: "the default steering is too dull, I set Sport at once; we have sensitivity, so
## why the modes; one slider from Cruise to sharper, maybe slides, maybe not, and it must get on
## with the car's tuning"): one slider, „Charakter jazdy" (settings.gd `character` 0..1, Settings →
## Jazda), replaces the Cruise/Sport modes and the old sensitivity. Along it:
## - 0 .. CRUISE_AT: Cruise's numbers with the steering's gain from GAIN_LOW up to 1 (calmer than
##   Cruise ever was, for whoever wants it);
## - CRUISE_AT .. STEER_FULL: the steering (turn limit, pull, pivot, speed, the gas's bite) blends
##   from Cruise's to Sport's; the tyres keep Cruise's grip, so the car turns sharp and stays planted;
## - SLIDE_FROM .. 1: the tail's grip blends to Sport's, so the slides only open on the sporty end
##   (F's G4 rule "a city, not a racer" stays true for the rest of the slider). 1 is Sport exactly.
## The setting's default (settings.gd CHARACTER_DEFAULT) turns about two thirds of the way to Sport with Cruise's grip;
## a fresh car (no setting yet, the checks) starts at CRUISE_AT, Cruise's numbers as before.
## Realnie (GROUNDED) stays its own switch with its own numbers; the slider's gain still applies.
## The tuning (grip_mult) and, later, each car's own feel multiply whatever the slider gives.
const CRUISE_AT := 0.35
const STEER_FULL := 0.8
const SLIDE_FROM := 0.7
const GAIN_LOW := 0.7
var character := CRUISE_AT
## How hard the wheel turns the car and how fast it answers (1 from CRUISE_AT up; see above).
var steer_gain := 1.0
## G13 (the upgrade shop, garage.gd / upgrades.gd): the model on the road ("hatch", or "tt", the
## "Ołdi TT" parody), the tuning multipliers (engine: top speed and pull, tyres: grip) and nitro.
## All 1.0 / off by default, so a car nobody has tuned drives exactly as before.
var model := "hatch"
var _tractor: Script
var _tractor_return_pose: Transform3D
var dashboard_boar := false
## F 2026-11-24 (bought at Mirek's, upgrades.gd LOOKS): the GT wing on the body (models.gd
## player_meshes `wing`, the same one mesh) and the underglow (one additive pad under the car,
## drawn only when owned: +1 draw call then, none otherwise).
var wing := false
var neon := false
## The load on the roof (upgrades.gd ROOFS id, "" none): in the body's one mesh too (roof_loads.gd).
var roof := ""
const NEON_COLOUR := Color("#5fd4ff")  # ui_kit.gd NEON_CYAN, the brand's
var _neon_pad: MeshInstance3D
## The coffee run (coffee_run.gd): the player swaps the car for a ROWERILO bike at a dock. On the
## bike (model "bike") the top speed is BIKE_TOP whatever the engine, the pull BIKE_PULL of the
## car's and NITRO never lights; the collision box stays the car's (the same stuck and kerb rules).
## F 2026-11-08: 8.5 m/s (31 km/h) felt very slow at the game's scale; now 11.5 (41 km/h, an
## arcade city bike) and a livelier pull.
const BIKE_TOP := 11.5
const BIKE_PULL := 0.8
## The sightseeing bus (bus_tour.gd, model "ogorek"): 55 km/h whatever the engine, a slow pull, a wider turn.
const BUS_TOP := 15.3
const BUS_PULL := 0.5
const BUS_TURN := 0.8
## NIEDŹWIEDŹ 330: a slow pull, low diesel note and close turns at ploughing speed.
const TRACTOR_TOP := 28.0 / 3.6
const TRACTOR_PULL := 0.32
const TRACTOR_NOTE := 0.60
const TRACTOR_FEEL := {"turn": 1.22, "steer": 1.25, "onset": 0.75, "fade": 0.48}
## The portable toilets' tractor (toilet_rig.gd): half its box.
const TOILET_RIG_HALF := Vector2(1.2, 3.4)
## What the player drives for a job and doesn't own: no nitro, no underglow, none of the car's own tuning.
const BORROWED := {"bike": [BIKE_TOP, BIKE_PULL], "ogorek": [BUS_TOP, BUS_PULL], "rajdowka": [27.0, 1.0],
		"toilet_truck": [25.0, 0.7], "tractor": [TRACTOR_TOP, TRACTOR_PULL]}
## A rally stage's handling (rally_drive.gd; rally.gd lends it with the car "rajdowka" and takes it back), null: the car's own.
var rally: RefCounted
## A trailer for a job (boar_rush.gd): the most any car drives with it (m/s), 0 none. The player's own car then pulls,
## tops out, grips and turns like the plain hatch, without nitro, so no garage buys a record.
var tow_top := 0.0:
	set(v):
		var was := tow_top > 0.0
		tow_top = v
		if was != (v > 0.0):
			_apply_handling()
## Half the collision box, across and along (m). `refitted` reports a change when a different body is fitted.
const HALF := Vector2(0.9, 2.0)
var half := HALF
signal refitted(half: Vector2)
var _box: BoxShape3D
var top_mult := 1.0
var accel_mult := 1.0
## The pull over the knee (`_pull`): the car's `feel.high` × the engine's stages (`set_tuning`).
var high_mult := 0.75
var _high_tune := 1.0
## Driving feel rethink PR 1 (F 2026-12-10, docs: the final driving design): the DEV „Strojenie jazdy"
## page tries the new speed curve, steering and nitro on the phone before they become the game's.
## feel_tune.gd writes it (session only, never saved); {} is today's car exactly. Keys:
## `a0`, `p` the pull curve a = a0 × (1 - (v / top)^p) (m/s², the car's pull_mult on top), `top`
## a multiplier on the top speed, `curve` false the old pull (`new_curve`), `turn` the new steering (sideways grip TUNE_LAT, a quicker wheel
## that unwinds faster on a reversal), `nitro` the new bottle (TUNE_NITRO_*), `snow` a multiplier on Realnie's
## slide allowance on snow (SNOW_HOLD).
var tune := {}
## `tune.turn`: the most sideways pull (m/s²) per unit of today's turn_pull (the default slider's
## 15.3 → 18 m/s², a 10.7 m turn at 50 km/h and ~43 m at 100), the wheel's time × TUNE_STEER, and
## × TUNE_UNWIND more while it swings back through the centre.
const TUNE_LAT := 1.174
const TUNE_STEER := 0.6
const TUNE_UNWIND := 0.5
## The quick release (tried in DEV from 2026-12-13, the game's since F 2026-12-22; Classic only,
## drive_controls.gd sets `quick_release`): the thumb's wheel lets go to the centre in RELEASE_LET of its
## turn-in time and eases a same-side lock in RELEASE_EASE of it (stock 60 -> 40 / 45 ms; the reversal
## keeps TUNE_UNWIND). Shares, so each car's own wheel time stays its own.
const RELEASE_LET := 2.0 / 3.0
const RELEASE_EASE := 0.75
var quick_release := false
## `tune.nitro`: a 2.0 s burn, +2.8 m/s² of extra pull (the design said 2.4; that gave only +10 km/h) that fades to the boosted top, +8 % top.
const TUNE_NITRO_BURN := 2.0
const TUNE_NITRO_KICK := 2.8
const TUNE_NITRO_TOP := 1.08
var grip_mult := 1.0
## Mirek's tyres on the turn itself (upgrades.gd PARTS `turn`): grip alone only ends a slide sooner, so three
## levels left the turning circle as it was. On `turn_pull` in every handling; slow turns keep `turn_cap`.
var turn_mult := 1.0
## C1a (F 2026-11-27: "a few different cars at Mirek's, each drives its own way"): the car's own
## feel on top of the slider and the tuning (upgrades.gd CARS `feel`, all 1.0 for the hatch):
## `turn` the turning (turn limit, sideways pull, pivot), `steer` the steering's lag (more is
## lazier), `slide` how far the tail lets go (only on the slider's sporty end, as the slider's own
## slides), `onset` the gas's first bite, `fade` how much the pull fades near the top (0.6 the
## hatch's; a diesel fades more), `note` the engine sound's pitch (sfx.gd), `high` the pull over
## the knee (car balance, camera rework PR 4: the car's top end; see `_pull`).
const FEEL_PLAIN := {"turn": 1.0, "steer": 1.0, "slide": 1.0, "onset": 1.0, "fade": 0.6, "note": 1.0, "high": 0.75}
## Car balance (camera rework PR 4, F 2026-12-05: top speed and pull against the camera, the cars'
## characters, the garage): every car was at its top speed ~3 s and ~50 m after any corner, so the
## cars differed by a 0.2 s launch and the rising chase never caught up. Now the launch stays (the
## city feel G4 tuned, 0-50 km/h in about a second), and over the knee, KNEE_SHARE of the car's
## top (blended over KNEE_BLEND m/s each side), the pull is the car's `high` share: that range
## (60-110 km/h, out of a corner onto Aleje) is where the cars differ and the engine stages
## (upgrades.gd "high") are felt. The drag on Aleja Zieleniecka keeps its own gearing (`high_mult` 1).
const KNEE_SHARE := 0.58
const KNEE_BLEND := 2.1
var feel := FEEL_PLAIN.duplicate()
## The engine's pitch for sfx.gd (`feel.note`): the strongest cue of which car you are in.
var engine_note := 1.0
## The sightseeing bus turns over lower than any of the garage's cars.
const BUS_NOTE := 0.72
## NITRO ("Kebab Boost"): bought at the garage. N1 (F 2026-11-22: "you have to take your thumb off
## the gas to use it; I want a normal nitro, one tap and a few seconds"): a **tap** fires one bottle,
## which burns NITRO_BURN s with the gas held for you (top speed ×NITRO_TOP, pull ×NITRO_ACCEL);
## holding the button longer adds nothing, BRAKE ends the burn early (what is left of that bottle
## stays). The kit holds `nitro_bottles` bottles (NITRO_BOTTLES), shown as segments of the disc's
## ring; an empty bottle refills in NITRO_REFILL s while nothing burns. `nitro_charge` is the whole
## kit's fill (0..1, a bottle is 1 / nitro_bottles of it), so a loan (the drag) still fills it with
## 1.0. A tap that cannot fire yet (parked, a bottle not full, `nitro_wait` on the drag's line) is
## kept NITRO_KEEP s, or for as long as `nitro_wait` holds it, and fires the moment it can: a tap
## a moment before the green goes off with the green, never as a false start.
## F 2026-12-05 (camera rework): ×1.15, was ×1.3 (~200 km/h outran the view); the pull kick stays.
const NITRO_TOP := 1.15
const NITRO_ACCEL := 2.2
const NITRO_BURN := 2.5
const NITRO_REFILL := 12.0
const NITRO_BOTTLES := 2
const NITRO_KEEP := 0.6
var nitro_owned := false
## The bottles the kit holds (garage: 2; a third later).
var nitro_bottles := NITRO_BOTTLES
## The button (hud.gd's disc or a swipe up from GAS, Shift, or LB / RB on a pad) is down: its press
## (the change from up to down) is the tap.
var nitro_hold := false
var nitro_on := false
var nitro_charge := 1.0
## The drag's line (street_meet.gd hold_car): a tap waits here until the run starts.
var nitro_wait := false
## The bottle's strength and length (NITRO_*): the drag on Aleja Zieleniecka lowers them for its strip
## (street_meet.gd: pull x1.6, top x1.15) and puts them back.
var nitro_accel_scale := NITRO_ACCEL
var nitro_top_scale := NITRO_TOP
var nitro_burn_s := NITRO_BURN
## A tap waiting to fire (s left; INF while `nitro_wait` holds it), the burn's seconds left, and
## the button as it was last step.
var nitro_queued := 0.0
var _nitro_burn := 0.0
var _nitro_was := false
## The road kit is paused while the drag owns the bottle. Its loan can fire once.
var _road_nitro: Dictionary = {}
var _event_bottle_used := false
## Point-to-steer: heading error (rad) to yaw rate (rad/s), and the yaw damping.
@export var point_gain := 6.0
@export var yaw_damping := 0.4
## Pointing more than this far off the nose at more than BRAKE_TURN_SPEED: brake first.
const BRAKE_TURN_ANGLE := deg_to_rad(110.0)
const BRAKE_TURN_SPEED := 5.0
## Pointing more than this far off the nose: hold the speed (above a crawl) until it has turned.
const TURN_HOLD_ANGLE := deg_to_rad(30.0)
## Point with the new steering (NEW_STEER): pointing more than this far off the nose with the aim's
## turn past what the car can turn at this speed: off the gas until it can (the design's "lift").
const POINT_LIFT_ANGLE := deg_to_rad(15.0)
const TURN_CRAWL := 6.0
## Walls: scraping friction (1/s), how fast a glancing hit turns the car along the wall
## (rad/s), the push back off a head-on hit (share of the speed lost, at most 1.2 m/s),
## and how long it may sit pinned before it is turned out (s).
const SCRAPE := 1.2
## PT-1 (2026-11-02): the scrape scales with how hard the car presses into the wall: full at
## SCRAPE_PRESS m/s into it, down to SCRAPE_MIN of it running parallel along a fence (it lost
## 30 → 17 m/s in 0.8 s brushing Marszałkowska's tram-stop fence, 1.2/s of the whole speed).
const SCRAPE_PRESS := 3.0
const SCRAPE_MIN := 0.15
const WALL_TURN := 3.0
const WALL_PUSH := 0.12
const UNSTICK_TIME := 1.5
## The driving-feel loop: corner slip. A touch this near a front corner (m in from the side)
## sidesteps the car past the thing it clipped at up to SLIP_RATE m/s, keeping SLIP_KEEP of
## its speed; the bump it reports is SLIP_HIT of a full one (traffic, jars, ride stars).
const SLIP_REACH := 0.6
const SLIP_RATE := 7.0
const SLIP_KEEP := 0.96
const SLIP_HIT := 0.35
## PT-44 (2026-11-08): the end of something thin met nose on further in than SLIP_REACH (on
## Trasa W-Z's south pavement by the Stare Miasto tram stop, a retaining wall's solid stretch
## began with a square end on the wall's line; a car half over the low ground beside it met that
## end 0.2 m off its middle and stopped dead, 28 to 0 m/s in a frame). A fixed thing's end that a
## sidestep of at most SLIP_WIDE m clears (a wall end, a shelter's end, a post: not a building's
## front, which a sidestep never clears) slips the car past it too, away from the touch.
const SLIP_WIDE := 1.1
## Pushing into a car or a tram (not fixed) this long with the gas on and going nowhere: steer
## round it as round a wall.
const CAR_PUSH_TIME := 0.35
## Classic against a wall: the strip leaning more than this picks the side the car slides off to.
const CLASSIC_WALL_LEAN := 0.2
## The controls plan PR 2: the pause at a standstill before BRAKE, held from forward travel, backs
## the car up (s), and its state (`_reverse_gate`).
const REVERSE_PAUSE := 0.25
var _brake_from_forward := false
var _rest_held := 0.0
## G17 ("stuck with another cars"): held against a traffic car or tram this long with the gas on
## and going nowhere, the car ghosts through it for GHOST_TIME s (a collision exception, never
## for walls); still among cars within JAM_RADIUS m of where it began after JAM_TIME s, `jammed`.
const GHOST_PUSH_TIME := 1.5
const GHOST_TIME := 3.0
const JAM_TIME := 8.0
const JAM_RADIUS := 4.0
## The stuck offer (G14's "later", 2026-11-03): trying to drive (gas, brake or the stick) for
## STALL_TIME s in all and still within STALL_RADIUS m of where it began, whatever holds it (a
## wall nothing pins it against, a gap inside a building, a ledge): `stalled` reaches STALL_TIME
## and the game offers the tow on the context button. Time off the controls neither counts nor
## resets it; leaving the spot does. Parked, held by the stop assist or in the water: never.
## PT-24 (2026-11-06): the spot was 4 m, so backing off a wall to take another run at it (5-8 m
## back) started the count again every try; 10 m holds a ram-and-reverse in one spot, and a car
## that drives on still leaves it in a couple of seconds.
const STALL_TIME := 8.0
const STALL_RADIUS := 10.0
## The driving-feel loop (the ram test): the share of the speed going into a car or a tram that
## is kept for the next frame (it was none: a rear-ended car stopped the player dead).
const CAR_KEEP := 0.5
## The city objects plan, step 6 (drivable-city-build.md item 2): the collision answer's preset
## (collide_rules.gd: &"v1" today's answer, the block in `_step` as it was; &"soft", &"mid",
## &"firm" the v2 answer, `_wall_answer`). main.gd sets it from `--collide=`, else Settings →
## Zderzenia (mid2 for players since 2026-12-31; a `--nosave` run keeps v1, the measured baseline).
var collide := CollideRules.V1:
	set(preset):
		if preset != collide:
			collide = preset
			_hit_turn = 0.0
			_sprung = false
			_clip(0.0)
## v2: this contact episode's head-on kick and corner pivot are spent, the hardest angle it took
## (deg), the speed the answer gave it (m/s: kept, less a light scrape, while the nose turns off
## the wall), and the summed normals of the last two contact frames (the pivot's test).
var _kicked := false
var _pivoted := false
var _ep_angle := -1.0
var _slide_floor := 0.0
## Mid2: the turn of the nose a hit still owes (rad), given over several steps (`_give_turn`).
var _hit_turn := 0.0
## Mid2: it goes backwards because a hit threw it back, not because the player reverses.
var _sprung := false
## Mid2: what the last slip past something narrow keeps, and the way past it when it was met too squarely.
var _slip_keep := SLIP_KEEP
var _slip_share := 0.0
## The side (+1 right) this touch is slipping to: a round trunk turns its face as the corner passes it.
var _clip_side := 0.0
## What it slips past: the collider and its shape (a sector's things share one body).
var _clip_on := Vector2i.ZERO
## The slip of this step met something it was not already slipping past.
var _clip_new := false
var _past := Vector3.ZERO
var _n_hist: Array[Vector3] = []
## Step 6: how many head-on kicks and corner pivots the v2 answer gave (the checks count them).
var kicks := 0
var pivots := 0
## Loop 10a: in the water it loses speed at this rate (1/s: from 91 km/h it stops within
## ~6 m) and settles this far (m) into it.
const WATER_DRAG := 4.0
const SINK := 0.45
## 2026-12-05: after FLOAT_S s afloat it goes under, DROWN m more over DROWN_S s (below the roof:
## the water's surface, drawn in the ground's mesh, hides it); main.gd's TOW_DELAY waits for it.
const FLOAT_S := 0.5
const DROWN_S := 1.2
const DROWN := 2.0
## Loop 3b-2: kerbs you feel. Hopping a kerb keeps KERB_JOLT of the speed and bounces the body
## KERB_BOUNCE m; rolling over an island or a grass median loses KERB_DRAG of the speed per
## second (map_builder.kerb_feel says where; drive_height lifts the car onto them).
const KERB_JOLT := 0.97
const KERB_BOUNCE := 0.07
## A tram rail at full strength: the body's rock (radians) and its hop (m, under tyres_down's limit).
const RAIL_ROCK := 0.016
const RAIL_HOP := 0.018
const KERB_DRAG := 0.25
## The driving-feel loop: kerbs crossed within this long of the last jolt (s) are felt as one.
const KERB_GAP := 0.5
## The look loop (2026-10-28): how strongly the paint and the roof and bonnet stripes light
## from within at night (actor.gdshader's hero part; share of their own colour), so the
## car reads at least 30 luma over the road under it (it was 20-50 darker).
const HERO_PAINT := 1.4
const HERO_STRIPE := 0.3

## Inputs, set every frame by the game. steer > 0 turns left. throttle 0..1 is the
## share of top speed to drive at (1: flat out).
var throttle := 0.0
var steer := 0.0
var braking := false
## Loop 2b: the game has parked the car (the title screen, the player flying): it holds
## still on the brake (a held brake at a standstill would reverse it into whatever is
## behind) and never counts as pinned. A player holding BRAKE to reverse is not parked.
var parked := false:
	set(value):
		parked = value
		if parked and _reversing != null and _reversing.visible:
			_reversing.hide()
## The quality crossed High (main.gd `_set_quality`): the body is swapped for its other level of
## detail when the car next stands still (below DETAIL_SWAP_SPEED m/s), never mid-drive.
var detail_pending := false
const DETAIL_SWAP_SPEED := 0.5
## Quest stop assist (2026-10-31, stop_assist.gd): stopping exactly in a small ring with a finger
## was the hardest part of every pickup and drop-off. The game sets assist_at to the ring of the
## quest on now (Vector3.INF: none) and assist_reach to its radius; the car then caps its own
## speed so it glides in and stops inside the ring, and holds still there for up to
## StopAssist.HOLD s while the quest's hold runs. Holding BRAKE at a standstill (reverse) lets
## go at once; either way it does not grab again until the car has left the ring.
var assist_at := Vector3.INF
var assist_reach := 0.0
## True while the assist slows or holds the car this step (the HUD's hint reads it).
var assisting := false
var _assist_held := 0.0
var _assist_spent := false
## Point-to-steer: when not zero, the car turns towards this world direction.
var target_dir := Vector3.ZERO
## Beta values (2026-11-04): the lane assist ("Asysta pasa", lane_assist.gd), on from Settings →
## Jazda (off by default), and the direction of the lane the car drives in (main.gd sets it 10 times
## a second; ZERO: none). Classic only: with a target_dir (Point, Fixed) it does nothing.
var lane_assist := false
var lane_dir := Vector3.ZERO
## The assist's yaw rate this step (rad/s), for the checks.
var lane_pull := 0.0
## After THE TAPCZAN (tipsy.gd): a gentle yaw rate (rad/s, + left) added while the car moves, so it
## wanders one way and then the other; 0 when sober.
var tipsy_pull := 0.0
## What the car does this step (loop 2a): the brakes are on (the button, or pointing well
## behind at speed: skids and the tyres' squeal read this), the smoothed steering, and
## the yaw rate (rad/s, + is left).
var brakes_on := false:
	set(value):
		if brakes_on == value:
			return
		brakes_on = value
		if is_node_ready():
			_apply_brake_lights()
var steer_now := 0.0
var yaw_rate := 0.0
## How many times it has been turned out of a wall (check_steering.gd counts them).
var unsticks := 0
## Loop 10a: whether a car at (x, z, height) is in the water (the game sets map.in_water). A
## car with its collision off (the testing autopilots glide through walls) or parked never
## splashes.
var water_at: Callable = func(_x: float, _z: float, _y: float) -> bool: return false
## Loop 3b-2: what the ground does to the car on its way from one spot to the next (the game sets
## map.kerb_feel): x the raise under the new spot (an island, a median), y 1 if it crossed a kerb.
var kerb_feel: Callable = func(_from: Vector2, _to: Vector2, _y: float) -> Vector2: return Vector2.ZERO
var _last_xz := Vector2.INF
var _bounce := 0.0
## Loop 10a: in the water, the seconds until the tow, and the time since the splash.
var in_water := false
var water_tow_wait := -1.0  # negative when no tow is pending
var _sink := 0.0

## Height of the road surface under a point for a car at height y; set by the game
## (terrain and bridge decks: a deck overhead is not the road).
var ground_height: Callable = func(_x: float, _z: float, _y: float) -> float: return 0.0
## Last floor contact from the driving step, shared by wet wheel effects.
var road_contact_y := INF
var vel := Vector3.ZERO
var forward_speed := 0.0
## Times the car's state left the numbers (NaN or infinity) and was put back (loop 3h slice 4).
var nan_recoveries := 0
## check_finite.gd's poisoned cars: count the recoveries without the warning (it expects them).
var nan_quiet := false
var _good_xform := Transform3D.IDENTITY
var _good_seen := false
## The state as the last physics step began (the NaN report says what went in).
var _pre_step: Array = []
## Sideways speed in m/s; high when the tail slides (skid marks, the tyres' squeal).
var slip := 0.0
## 0..1, how wet the road is (weather.gd): a little less grip and braking in the rain.
var wet := 0.0
## 0..1, how snowy the road is (weather.gd `snow`; F 2026-12-11, "As planned"): the tail lets go
## (SNOW_GRIP), the brakes bite less (SNOW_BRAKE), the wheels spin from a stop (SNOW_SPIN), and a
## lift-off or a stab of the brake in a corner swings the tail out (`_swing_step`, SWING_*), caught
## again within about a second unless the brake stays on. Realnie also holds the slide (`_snow_hold`).
## Only weather.gd `feed_snow` writes it.
var snow := 0.0
## The yaw rate (rad/s) the snow's tail swing adds now (decays at SWING_CATCH s; see SWING_KICK).
var swing := 0.0
## The raw gas over the last SWING_LIFT_T s (its highest), for a lift-off read off the thumb, not off
## Point steering's own lift before a big turn; the brake as the player pressed it last step.
var _gas_peak := 0.0
var _gas_peak_t := 0.0
var _brake_was := false
## Realnie winter (2026-12-22): the last step was aimed (Point/Fixed `target_dir`), so its release
## tick is not a Classic lift; this step's turn is a wall's line (`_classic_wall_steer`), not the wheel.
var _was_aiming := false
var _wall_turn := false
## Realnie winter: how fast the travel (the ground velocity) turned last step (rad/s, + as `yaw_rate`),
## measured before the collisions; 0 when the step was not one `_snow_hold` may use (see SNOW_HOLD).
var _snow_path_rate := 0.0
## Realnie winter: the car's own share of SNOW_HOLD (its `feel.slide` within SNOW_TAIL_MIN..MAX, times the
## DEV row's `tune.snow`, the whole allowance at most SNOW_HOLD_TOP).
var _snow_tail := 1.0
## 0..1, how much the wheels spin on snow this step (`_pull`: the pull lost as a share of SPIN_GR, times the
## gas; 0 on a dry road, on the brake, coasting or at a speed cap). Set anew every step; sfx.gd revs the
## engine by it.
var spin := 0.0
var _impact_cooldown := 0.0
var _turn_side := 0.0
var _contact := 0.0
## Collider IDs that have emitted bumped, with the time their contact episode expires.
var _bump_episodes: Dictionary[int, float] = {}
var _expired_episodes: Array[int] = []
var _expired_ghosts: Array[PhysicsBody3D] = []
var _contacts: Array[Contact] = [Contact.new(), Contact.new(), Contact.new(), Contact.new()]
## The active prefix is refreshed after move_and_slide for each pass over the slide results.
var _slide_hits: Array[KinematicCollision3D] = []
## Phase 0.2: trying to drive this frame (gas, brake or the stick), for struggling().
var _trying := false
## Seconds left of the last touch of something fixed (a wall, a kiosk, a parked car), not a
## moving car or tram: only those can pin the car (a queue at a red light is not "stuck").
var _fixed_contact := 0.0
var _wall_normal := Vector3.ZERO
## The walls touched since the car was last pinned somewhere new (a corner's two walls).
var _wall_normals := PackedVector3Array()
## Which way along a wall it follows when pointed straight into it (+1 / -1; 0: not chosen).
var _wall_side := 0.0
## The driving-feel loop: how long it has pushed into a car or tram going nowhere (s).
var _car_push := 0.0
## G17: the traffic cars and trams the car ghosts through (body -> seconds left), and how long it
## has been among cars near `_jam_at` (s).
var _ghosted := {}
var _jam := 0.0
var _car_hold := 0.0
var _hold_at := Vector2.ZERO
var _jam_at := Vector2.ZERO
## The stuck offer: seconds spent trying near `_stall_at` (main.gd reads it).
var stalled := 0.0
var _stall_at := Vector2.INF
## The driving-feel loop: seconds since the last kerb jolt.
var _kerb_wait := KERB_GAP
var _pinned := 0.0
var _pin_at := Vector2.ZERO
var _last_unstick := -100.0
var _clock := 0.0
var _body: Node3D
var _film: Node3D = null
## F 2026-11-27: the TT's active spoiler (models.gd tt_spoiler), up above SPOILER_UP m/s, down
## below SPOILER_DOWN (the real one's two speeds, scaled to the game's), sliding in between.
var _spoiler: MeshInstance3D
var _spoiler_want := false
var _spoiler_up := 0.0
const SPOILER_UP := 24.0
const SPOILER_DOWN := 16.0
var _headlights: Array[StandardMaterial3D] = []
var _tails: Array[StandardMaterial3D] = []
var _beams: Node3D
## G13b: the nitro's flame behind the tail, shown while it burns.
var _flame: Node3D
var _night_beams: MeshInstance3D
var _reversing: MeshInstance3D
var _reverse_kind := ""
var _reverse_half := 0.0
var _reverse_rich := false
var _reverse_blocks := false
var _reverse_strength := -1
## The fitted tail-light anchors, reused to place the wet marks below the lamps.
var tail_starts: Array[Vector3] = []
var _spot: SpotLight3D
const BEAMS_UP := 0.2
var _low_lens := false
## The level of graphics lets the car have its one real light (Tiers "car_lamp", set by view_graphics.gd). The light fan on
## the road and the glowing lenses are meshes and stay without it.
var real_lamp := true:
	set(value):
		real_lamp = value
		if _spot != null:
			_spot.visible = value and _headlight_level > 0.0
## Last applied headlight level, so small clock steps accumulate before changing the lights.
var _headlight_level := 0.0
var _flash := 0.0
## The garage loop: the body's paint and stripes and their night glow (garage.gd PAINTS; the
## factory red by default), and the body's MeshInstance3D, whose mesh `set_paint` makes again.
var paint := Color("#d8432f")
var stripe := Color("#f4efe4")
var paint_glow := HERO_PAINT
var stripe_glow := HERO_STRIPE
var _body_mesh: MeshInstance3D
## 0..1, how far the city's lights are on (time_of_day.gd); the game sets it every frame.
var lights := 0.0:
	set(value):
		var night_changed := (value > 0.001) != (lights > 0.001)
		lights = value
		if not is_node_ready():
			return
		if night_changed:
			_apply_lights()
		# Apply the exact day and night energies even if the last clock step was smaller.
		if absf(lights - _headlight_level) > 0.01 or (lights != _headlight_level
				and (lights == 0.0 or lights == 1.0)):
			_apply_headlight_level()


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(half.x * 2.0, 1.2, half.y * 2.0)
	_box = box
	shape.shape = box
	shape.position.y = 0.8
	add_child(shape)
	_body = _make_body()
	add_child(_body)
	_beams = _make_beams()
	_beams.position.z = HALF.y - half.y
	_body.add_child(_beams)
	_flame = _make_flame()
	_body.add_child(_flame)
	_night_beams = MeshInstance3D.new()
	_night_beams.material_override = Models.glow_material()
	_night_beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fit_night_beams((_body.get_child(2) as MeshInstance3D).mesh)
	_night_beams.set_instance_shader_parameter(&"player_beams", true)
	_body.add_child(_night_beams)
	_reversing = MeshInstance3D.new()
	_reversing.name = "Reversing"
	var reverse_material := StandardMaterial3D.new()
	reverse_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	reverse_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	reverse_material.vertex_color_use_as_albedo = true
	reverse_material.render_priority = 1
	_reversing.material_override = reverse_material
	_reversing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_reversing.hide()
	_body.add_child(_reversing)
	_fit_reversing()
	# One real light, the player's own: it catches walls, cars and trees ahead.
	_spot = SpotLight3D.new()
	_spot.light_color = Color("#ffe6b8")
	_spot.spot_range = 34.0
	_spot.spot_angle = 34.0
	_spot.spot_attenuation = 0.8
	_spot.shadow_enabled = false
	_spot.position = Vector3(0, 1.0, -half.y - 0.2)
	_spot.rotation.x = deg_to_rad(-14.0)
	_body.add_child(_spot)
	_apply_lights()
	_apply_headlight_level()


## Through a street-level lens the ground is drawn nearer than it lies (ground.gdshader LENS_LIFT) and would cover all of the
## headlights' light on the road but its first metres, and the two bright lobes by the lamps stand over the roof like smoke: `on`
## lays the light higher and makes it one soft fan that starts further out.
func lift_beams(on: bool) -> void:
	_night_beams.position.y = BEAMS_UP if on else 0.0
	if on != _low_lens:
		_low_lens = on
		_fit_night_beams((_body.get_child(2) as MeshInstance3D).mesh)


## Switch the existing night road lights and choose the matching brake energy.
func _apply_lights() -> void:
	_apply_brake_lights()
	_night_beams.visible = lights > 0.001 and model != "bike"


## Fade with the clock and hide the spotlight at zero to avoid a daytime light.
func _apply_headlight_level() -> void:
	_headlight_level = lights
	_spot.light_energy = 3.0 * _headlight_level
	_spot.visible = real_lamp and _headlight_level > 0.0
	if not _beams.visible:
		_apply_headlight_emission()
	if _reversing.visible:
		_fit_reverse_strength()


## Keep the lamp shader variant warm and let a manual flash override the ordinary glow.
func _apply_headlight_emission() -> void:
	var energy := 4.0 if _beams.visible else 4.0 * _headlight_level
	for m: StandardMaterial3D in _headlights:
		m.emission_energy_multiplier = energy


## Tail emission and streak length follow the player's brakes on the existing meshes.
func _apply_brake_lights() -> void:
	var energy := 2.5 if brakes_on else 0.0
	if lights > 0.001:
		energy = 5.0 if brakes_on else 3.0
	for m in _tails:
		m.emission_energy_multiplier = energy
	_night_beams.set_instance_shader_parameter(&"braking", float(brakes_on))
	if _film != null:
		_film.set_brake(float(brakes_on))


## Fit the streaks to the current model's rear lamps on the same surface as the fan.
func _fit_night_beams(lamps: Mesh) -> void:
	_night_beams.mesh = Models.headlight_pools(half.y + 0.05, 0.58, 17.0, true, 0.4 if _low_lens else 0.52,
			lamps, false, not _low_lens, tail_starts)


## Fit to the visible shell at the same time as its night beams.
func _fit_reversing() -> void:
	_reverse_kind = _kind()
	_reverse_half = _body_mesh.mesh.get_aabb().end.z
	_reverse_rich = Models.rich_road
	_reverse_blocks = Models.Tiers.blocks
	_reverse_strength = -1
	_fit_reverse_strength()
	_sync_reversing()


## Fade the road fan by swapping cached vertex alphas. The lamps stay white
## through the clock change, and a hidden fan needs no updates.
func _fit_reverse_strength() -> void:
	var strength := roundi(clampf(lights, 0.0, 1.0) * 4.0)
	if strength != _reverse_strength:
		_reverse_strength = strength
		_reversing.mesh = Models.reversing_mesh(_reverse_kind, _reverse_half, strength, _reverse_rich, _reverse_blocks)


## Separate on and off thresholds stop the draw from blinking as the car settles.
func _sync_reversing() -> void:
	var was := _reversing.visible
	var on := not parked and not _sprung and _reversing.mesh != null and (forward_speed <= -0.1 if was else forward_speed < -0.3)
	if on != was:
		if on:
			_fit_reverse_strength()
		_reversing.visible = on


## Two quick flashes of the headlights (none with the Calm setting, access.gd).
func flash_lights() -> void:
	_flash = 0.0 if Access.calm else 0.55


func _process(dt: float) -> void:
	if detail_pending and absf(forward_speed) < DETAIL_SWAP_SPEED:
		detail_pending = false
		set_model(model)
	# G13b: the nitro's flame flickers while it burns (one small unshaded mesh, hidden otherwise).
	if nitro_on != _flame.visible:
		_flame.visible = nitro_on
	if nitro_on:
		_flame.scale = Vector3(1.0, 1.0, 0.8 + 0.5 * absf(sin(Time.get_ticks_msec() * 0.045)) + 0.2 * randf())
	if _spoiler != null:
		var fs := absf(forward_speed)
		_spoiler_want = fs > SPOILER_UP or (_spoiler_want and fs > SPOILER_DOWN)
		var up := move_toward(_spoiler_up, 1.0 if _spoiler_want else 0.0, dt * 2.5)
		if up != _spoiler_up:
			_spoiler_up = up
			_spoiler.position.y = Models.SPOILER_LIFT * up
	if _flash <= 0.0 and not _beams.visible:
		return
	_flash -= dt
	var on := _flash > 0.0 and (_flash > 0.38 or _flash < 0.2)
	if on != _beams.visible:
		_beams.visible = on
		_apply_headlight_emission()


func _physics_process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_pre_step = [global_transform, vel, target_dir, steer, steer_now, yaw_rate, throttle, braking, parked, collision_mask, in_water]
	_clean_inputs()
	_step(dt)
	_keep_finite()
	_sync_reversing()
	spent_usec += Time.get_ticks_usec() - t0


## The NaN car (2026-11-02): the stick, the steering and the pedals come from many writers (the
## controls, the police's test drivers, the autopilots, the guide). One that is not a number would
## turn the car by NaN (`signed_angle_to`, then `rotate_y`) and poison its rotation for good, so it
## is dropped here, before the step, and counted with the other recoveries (check_finite.gd).
func _clean_inputs() -> void:
	var dirty := false
	if not target_dir.is_finite():
		target_dir = Vector3.ZERO
		dirty = true
	if not is_finite(steer):
		steer = 0.0
		dirty = true
	if not is_finite(throttle):
		throttle = 0.0
		dirty = true
	if not is_finite(steer_now) or not is_finite(yaw_rate):
		steer_now = 0.0
		yaw_rate = 0.0
		dirty = true
	if dirty:
		nan_recoveries += 1
		if not nan_quiet:
			push_warning("car: an input was not a number (target_dir, steer, throttle or the steering state), dropped (recovery %d); the step began with %s"
					% [nan_recoveries, _pre_step])


## A safety net (loop 3h slice 4): once in ~10 headless first-10 replays the car's position went
## NaN at a rescue pickup (not seen again in 55 replays since, nor found by check_finite.gd's sweep
## of the map's heights, lanes and the car's step; BACKLOG "From loop 3h slice 4"), and a NaN car
## poisons everything that measures from it (every Syrenka "found", the police lookups). If the
## position, rotation or velocity is not a number after a step, the car goes back to its last good
## transform, stopped, and the event is logged once per occurrence.
func _keep_finite() -> void:
	var x := global_transform
	if x.origin.is_finite() and x.basis.x.is_finite() and x.basis.z.is_finite() and vel.is_finite() \
			and is_finite(forward_speed):
		_good_xform = x
		_good_seen = true
		return
	nan_recoveries += 1
	if not nan_quiet:
		push_warning("car: state not a number (pos %s, vel %s, basis z %s, fwd speed %s), put back at %s (recovery %d); the step began with %s"
				% [x.origin, vel, x.basis.z, forward_speed, _good_xform.origin, nan_recoveries, _pre_step])
	vel = Vector3.ZERO
	velocity = Vector3.ZERO
	forward_speed = 0.0
	steer_now = 0.0
	yaw_rate = 0.0
	_clear_snow_motion()
	if not _body.rotation.is_finite():
		_body.rotation = Vector3.ZERO
	if _good_seen:
		global_transform = _good_xform
	reset_physics_interpolation()


## The quest stop assist's speed cap for this step (INF: free): ahead of the ring, the speed from
## which StopAssist.DECEL still stops the car at the ring's centre; inside it, 0 for up to
## StopAssist.HOLD s at a standstill. Only when the car heads into the ring (the centre in front,
## the line of travel through the ring), so driving past or away is never touched.
func _assist_cap(speed: float, fwd: Vector3, dt: float) -> float:
	assisting = false
	if assist_at == Vector3.INF or parked or in_water or assist_reach <= 0.0 or not Access.stop_assist:
		_assist_spent = false
		_assist_held = 0.0
		return INF
	var p := global_position
	var rel := Vector2(assist_at.x - p.x, assist_at.z - p.z)
	var d := rel.length()
	if d > assist_reach + StopAssist.LEAVE:
		_assist_spent = false
		_assist_held = 0.0
	# Reversing out (BRAKE held at a crawl) or a tight spot across a level: the player decides.
	if _assist_spent or (braking and speed < 0.5) or absf(assist_at.y - p.y) > 3.0:
		if d <= assist_reach + StopAssist.LEAVE and (braking and speed < 0.5):
			_assist_spent = true
		return INF
	if d < assist_reach - StopAssist.INSIDE:
		if absf(speed) < 0.3:
			_assist_held += dt
			if _assist_held >= StopAssist.HOLD:
				_assist_spent = true
				return INF
		assisting = true
		return 0.0
	if speed < 0.5 or d > StopAssist.LOOK:
		return INF
	var f2 := Vector2(fwd.x, fwd.z).normalized()
	var along := rel.dot(f2)
	if along <= 0.0 or absf(rel.cross(f2)) > assist_reach - StopAssist.INSIDE:
		return INF
	var cap := sqrt(2.0 * StopAssist.DECEL * maxf(along - 1.0, 0.0))
	assisting = speed > cap
	return cap


func _step(dt: float) -> void:
	_clock += dt
	spin = 0.0
	if in_water:
		_nitro_tick(dt)
		_float(dt)
		return
	var fwd := _forward()
	var speed := vel.dot(fwd)
	var gas := clampf(throttle, 0.0, 1.0)
	var heading_in := rotation.y
	var vel_in := Vector2(vel.x, vel.z)
	# The speed the gas asks for (a share of top speed); a big point-to-steer turn caps it.
	_nitro_tick(dt)
	if nitro_on:
		gas = 1.0
	var top := minf(top_speed(), zone_cap) * gas
	var brake_now := braking
	var turn := max_turn(absf(speed), gas)
	# Moving backwards the car turns the other way for the same steering.
	# (Not while it springs back off a wall: that is no reversing.)
	if brake_now or speed > -0.3:
		_sprung = false
	var backwards := -1.0 if backing(speed) else 1.0

	var s := steer
	if target_dir != Vector3.ZERO:
		_wall_turn = false
		var want := target_dir
		# Reversing (the brake held at a standstill or going back): the tail goes where you point.
		if braking and speed < 0.5:
			want = -want
		# Touching a wall and pointing into it: follow the wall the way the stick leans
		# (straight into it: the way the nose leans) instead of pushing against it. A car or
		# tram only once the car has pushed into it for CAR_PUSH_TIME (a touch in a queue
		# doesn't send it round; holding the gas against one does).
		if _contact > 0.0 and (_fixed_contact > 0.0 or _car_push > CAR_PUSH_TIME) and _wall_normal != Vector3.ZERO:
			var into_wall := want.dot(_wall_normal)
			if into_wall < -0.05:
				var along := want - _wall_normal * into_wall
				if along.length() < 0.25:
					# Picked once per touch: nose-on, the choice would flip every frame.
					var t := _wall_normal.cross(Vector3.UP)
					if _wall_side == 0.0:
						_wall_side = 1.0 if t.dot(fwd * backwards) >= 0.0 else -1.0
					along = t * _wall_side
				want = along.normalized()
		var err := fwd.signed_angle_to(want, Vector3.UP)
		# Pointing straight back: keep turning the way it started, never flip-flop at ±180°.
		if absf(err) > 2.8 and _turn_side != 0.0 and signf(err) != _turn_side:
			err = _turn_side * (TAU - absf(err))
		if absf(err) > 0.2:
			_turn_side = signf(err)
		# A yaw rate from the error, damped by the rate it already turns at: it settles
		# on the direction without swinging past it.
		var rate := err * point_gain - yaw_rate * yaw_damping
		s = clampf(rate / maxf(turn, 0.05), -1.0, 1.0) * backwards
		if not braking:
			var off := absf(err)
			if off > BRAKE_TURN_ANGLE and speed > BRAKE_TURN_SPEED:
				# Well behind at speed: brake first (the tail may slide round), then turn.
				brake_now = true
				gas = 0.0
			elif new_steer() and off > POINT_LIFT_ANGLE and gas > 0.0 and speed > TURN_CRAWL and absf(rate) > turn:
				# The new steering is wider at speed (no floor): an aim it can't turn into at this speed
				# lifts off, as a driver would, so a tight bend between walls (the Międzymurze) is made.
				gas = 0.0
			elif off > TURN_HOLD_ANGLE and gas > 0.0:
				# A big turn: no faster than now (off the gas), so the turn stays tight;
				# from a crawl it still pulls away briskly.
				top = minf(top, maxf(speed, TURN_CRAWL))
	else:
		_turn_side = 0.0
		var w := _classic_wall_steer(fwd, speed, gas)
		_wall_turn = w != 0.0
		if w != 0.0:
			# Collision rework v2, step 1: the player's own steering wins when it turns harder
			# the same way (or away from the wall); otherwise the wall's line does.
			s = signf(w) * maxf(absf(w), absf(s)) if signf(s) == signf(w) else w
			# Turning off the wall from a crawl: hold the speed until it has turned, as Point does.
			top = minf(top, maxf(speed, TURN_CRAWL))
	# GROUNDED: the wheel answers a little slower the faster the car goes.
	var st := steer_time / steer_gain * ((1.0 + absf(speed) / STEER_SLOW) if weighty else 1.0)
	if new_steer() and target_dir == Vector3.ZERO:
		# The quicker wheel is the thumb's (strip, arrows); Point's aim keeps its own wheel time, which
		# its gain and damping were tuned on (quicker, it overshoots a tight yard by 2.5 m).
		var k := TUNE_UNWIND if steer_now * s < 0.0 else 1.0
		if quick_release and steer_now * s >= 0.0 and absf(s) < absf(steer_now):
			k = RELEASE_LET if absf(s) < 0.01 else RELEASE_EASE
		st *= TUNE_STEER * k
	steer_now = lerpf(steer_now, clampf(s, -1.0, 1.0), 1.0 - exp(-dt / st))
	var yaw := steer_now * max_turn(absf(speed), maxf(gas, throttle)) * backwards
	if tipsy_pull != 0.0:
		yaw += tipsy_pull * clampf(absf(speed) / 6.0, 0.0, 1.0) * backwards
	lane_pull = _lane_pull(fwd, speed)
	if lane_pull != 0.0:
		var most := max_turn(absf(speed), maxf(gas, throttle))
		yaw = clampf(yaw + lane_pull, -most, most)
	yaw += _swing_step(speed, clampf(throttle, 0.0, 1.0), dt)
	_was_aiming = target_dir != Vector3.ZERO
	if weighty:
		# GROUNDED: the body's inertia: the yaw follows what the wheels ask for with a short lag.
		yaw_rate = lerpf(yaw_rate, yaw, 1.0 - exp(-dt / (YAW_LAG + YAW_LAG_V * absf(speed))))
		if snow > 0.0:
			yaw_rate = _snow_hold(yaw_rate, fwd, speed)
	else:
		yaw_rate = yaw
	rotate_y(yaw_rate * dt)

	fwd = _forward()
	speed = vel.dot(fwd)
	var lateral := vel - fwd * speed
	slip = lateral.length()

	var speed_in := speed
	if weighty:
		speed = _weighty_speed(speed, top, gas, brake_now, dt)
	elif brake_now:
		if speed > 0.5:
			speed = move_toward(speed, 0.0, brake_decel * road_brake(0.15) * dt)
		elif parked:
			speed = move_toward(speed, 0.0, brake_decel * dt)
		else:
			speed = move_toward(speed, -minf(reverse_speed, zone_cap), accel * 0.6 * dt)
	elif gas > 0.0:
		# The gas sets a speed to drive at; a light push accelerates gently.
		if speed < top:
			speed = _pull(speed, top, gas, dt)
		else:
			speed = move_toward(speed, top, 4.0 * dt)
	else:
		speed = move_toward(speed, 0.0, 5.0 * dt)
	speed = minf(speed, top_speed() if levelled() else max_speed * top_mult * maxf(_tune_top() * TUNE_NITRO_TOP, maxf(NITRO_TOP, nitro_top_scale)))
	speed = _reverse_gate(speed, speed_in, brake_now, dt)
	var cap := _assist_cap(speed, fwd, dt)
	if speed > cap:
		speed = move_toward(speed, cap, brake_decel * dt)
		brake_now = true

	if weighty:
		lateral = _grounded_grip(lateral, (speed - speed_in) / maxf(dt, 0.0001), dt)
		_snow_path_rate = _snow_path(fwd, fwd * speed + lateral, dt) if snow > 0.0 else 0.0
	else:
		# Wet and snowy roads: the tail lets go sooner and slides longer.
		var g := (drift_grip if brake_now and speed > 10.0 else grip) * road_grip()
		lateral *= exp(-g * dt)
	vel = fwd * speed + lateral
	if rally != null:
		# In place of all the above: the walls, the heights and the looks below are the car's own.
		var stands := parked and vel_in.length() < 1.0  # held on the start line: the brake is no reverse there
		rotation.y = rally.step(heading_in, Vector2.ZERO if stands else vel_in, clampf(steer, -1.0, 1.0), clampf(throttle, 0.0, 1.0), braking and not stands, dt)
		vel = Vector3(rally.vel.x, 0.0, rally.vel.y)
		yaw_rate = rally.yaw_rate
		fwd = _forward()
		speed = vel.dot(fwd)
		lateral = vel - fwd * speed
		slip = lateral.length()

	var incoming := vel
	velocity = vel
	move_and_slide()
	var hits := get_slide_collision_count()
	var expired := 0
	for id: int in _bump_episodes:
		if _clock >= _bump_episodes[id]:
			if expired == _expired_episodes.size():
				_expired_episodes.append(id)
			else:
				_expired_episodes[expired] = id
			expired += 1
	for i in expired:
		_bump_episodes.erase(_expired_episodes[i])
	if hits > 0:
		if _slide_hits.size() < hits:
			_slide_hits.resize(hits)
		for k in hits:
			_slide_hits[k] = get_slide_collision(k)
		var slipped := _corner_slip(speed, dt, hits)
		# Keep the original lost-speed calculation for the physical push back.
		var lost := (vel - velocity).length()
		var hit := _slide_hits[0]
		lost = maxf(lost, -vel.dot(hit.get_normal()))
		if slipped:
			lost = lost * lerpf(SLIP_HIT, 1.0, _slip_share) if _contact <= 0.0 or _clip_new else 0.0
		var contact_count := _report_contacts(hits, incoming, lost, slipped, dt)
		var n := Vector3.ZERO
		var slid := vel
		var fixed := false
		var press := 0.0
		# Step 6 (v2 presets only): a tram or a bus answers as a wall; another car keeps a share by
		# how it was hit; the class of the fixed thing pressed (solidity.gd) for the rules.
		var v2 := CollideRules.is_v2(collide)
		var heavy := false
		var mover: Node3D = null
		var cls := &""
		for k in hits:
			# (An AnimatableBody3D, traffic's and the trams' bodies, is a StaticBody3D too: not fixed.)
			var contact := _slide_hits[k]
			var other := contact.get_collider()
			if other is StaticBody3D and not other is AnimatableBody3D:
				_fixed_contact = 0.25
				fixed = true
				if v2 and cls == &"":
					cls = StringName(str(other.get_meta(&"solid", "")))
			elif v2 and other is AnimatableBody3D:
				if bool(other.get_meta(&"heavy", false)):
					heavy = true
				elif mover == null:
					mover = other as Node3D
			var nk := contact.get_normal()
			nk.y = 0.0
			n += nk
			# move_and_slide (floating) slides the motion but leaves the velocity pointing into
			# the wall: take the part going into each contact out of it.
			if nk.length() > 0.01:
				nk = nk.normalized()
				var known := false
				for w in _wall_normals:
					known = known or w.dot(nk) > 0.9
				if not known and _wall_normals.size() < 6:
					_wall_normals.append(nk)
				press = maxf(press, -vel.dot(nk))
				var into_k := slid.dot(nk)
				if into_k < 0.0:
					slid -= nk * into_k
		var first := _contact <= 0.0
		if n.length() > 0.01:
			n = n.normalized()
			_wall_normal = n
		# Against a car or a tram (nothing fixed), trying to go on and getting nowhere.
		if not fixed and not parked and (gas > 0.1 or target_dir != Vector3.ZERO) and absf(speed) < 2.0:
			_car_push += dt
		elif fixed:
			_car_push = 0.0
		# G17: held among traffic cars (touching only them, under 1.5 m from where it began),
		# however much it jiggles between them: the speed alone flips above and below 2 m/s.
		var here_pos := global_position
		var here_xz := Vector2(here_pos.x, here_pos.z)
		if not fixed and not parked and (gas > 0.1 or target_dir != Vector3.ZERO):
			if _car_hold <= 0.0 or here_xz.distance_to(_hold_at) > 1.5:
				_hold_at = here_xz
				_car_hold = dt
			else:
				_car_hold += dt
		else:
			_car_hold = 0.0
		if _car_hold > (CollideRules.ghost_push_time(collide, handling) if v2 else GHOST_PUSH_TIME):
			# G17: held against traffic this long: pass through those cars for a moment.
			for k in hits:
				var body := _slide_hits[k].get_collider() as PhysicsBody3D
				if body != null:
					if not _ghosted.has(body):
						add_collision_exception_with(body)
					_ghosted[body] = GHOST_TIME
			_car_hold = 0.0
		# v1.0 juice: sparks while sliding along something fixed at speed.
		_scrape_wait -= dt
		if fixed and not slipped and _scrape_wait <= 0.0 and slid.length() > 6.0:
			_scrape_wait = SCRAPE_EVERY
			scraped.emit(hit.get_position(), hit.get_normal(), slid.length())
		# What slides along the wall is kept, less a little scrape (loop 2a; it lost 8 % a frame),
		# lighter the less it presses in (PT-1: brushing a fence along the kerb).
		var v_in := vel
		vel = slid * exp(-SCRAPE * clampf(press / SCRAPE_PRESS, SCRAPE_MIN, 1.0) * dt)
		# Step 6: the v2 answer for something fixed (or a tram, a bus), going forward, not parked.
		var wall_v2 := v2 and (fixed or heavy) and not slipped and not parked and speed > 0.0
		var relative_mover := collide == CollideRules.MID2 and mover != null and not heavy and not parked
		if not fixed and not slipped and not wall_v2:
			# A car or a tram gives way (traffic is shoved): keep CAR_KEEP of what went into it,
			# not a dead stop; something that doesn't move takes the rest on the next frames.
			# (Step 6, v2: the share by how it was hit, collide_rules.gd car_keep.)
			if relative_mover:
				for i in contact_count:
					var contact := _contacts[i]
					if contact.collider == mover:
						vel = CollideRules.mover_velocity(incoming, contact.velocity, contact.normal,
							-mover.global_transform.basis.z, CollideRules.stopped_mover_push(first, lost))
						break
			else:
				var keep_car := CAR_KEEP
				if v2 and mover != null and n.length() > 0.01 and v_in.length() > 0.1:
					var into_deg := rad_to_deg(asin(clampf(-v_in.normalized().dot(n), 0.0, 1.0)))
					keep_car = CollideRules.car_keep(collide, into_deg, CollideRules.cross_angle(v_in, -mover.global_transform.basis.z))
				vel += (fwd * speed + lateral - slid) * keep_car
		if slipped:
			# Slipping past a clipped corner: it keeps its speed (the next frames carry it past).
			vel = fwd * speed * (_slip_keep if first or _clip_new else 1.0) + lateral
			n = Vector3.ZERO
			_wall_normal = Vector3.ZERO
		if wall_v2:
			_wall_answer(v_in, n, fwd, first, brake_now, cls, dt)
		elif n != Vector3.ZERO:
			var f := _forward()
			var nose_dot := f.dot(n)
			var into := -nose_dot
			var along := f - n * nose_dot
			if into > 0.05 and into < 0.9 and along.length() > 0.05 and speed > 0.0:
				# A glancing hit: turn the nose along the wall so it slides on.
				var a := f.signed_angle_to(along.normalized(), Vector3.UP)
				rotate_y(clampf(a, -WALL_TURN * dt, WALL_TURN * dt))
			if first and lost > 1.0 and not (relative_mover and not fixed and not slipped):
				# A small push back off the wall (out of corners too).
				vel += n * minf(lost * WALL_PUSH, 1.2)
		_contact = 0.25
		# Let go of this tick's collision objects, so get_slide_collision may reuse its own next
		# tick instead of making new ones (audit note on #2147).
		_slide_hits.fill(null)
	else:
		vel = velocity
		_impact_cooldown = 0.0
		if _slide_floor > 0.0:
			# Step 6 (v2 only sets it): just off the wall, the nose still turning, the speed the hit
			# gave is kept (less the light scrape) until the episode ends; braking lets it go.
			_slide_floor = 0.0 if brake_now else _slide_floor * exp(-CollideRules.SLIDE_SCRAPE * dt)
			var h := Vector3(vel.x, 0.0, vel.z)
			if h.length() > 0.05 and h.length() < _slide_floor:
				vel = h.normalized() * _slide_floor
		_contact -= dt
		if _contact <= 0.0:
			_wall_side = 0.0
			_car_push = 0.0
			_car_hold = 0.0
			_kicked = false
			_pivoted = false
			_ep_angle = -1.0
			_slide_floor = 0.0
			_n_hist.clear()
			_clip(0.0)
	# (Slipping past a post, only once clear of it: a nose turned on its face slides the car back across it.)
	if _hit_turn != 0.0 and (_clip_side == 0.0 or hits == 0):
		_give_turn(dt)
	vel.y = 0.0
	var pose_pos := global_position
	road_contact_y = ground_height.call(pose_pos.x, pose_pos.z, pose_pos.y)
	global_position.y = road_contact_y
	_feel_kerbs(dt)
	forward_speed = vel.dot(_forward())
	# Below zero the pedal drives in reverse, so its brake lamps and skid signal stay off.
	brakes_on = (brake_now if rally == null else braking) and forward_speed >= 0.0
	_fixed_contact -= dt
	pose_pos = global_position
	if not parked and collision_mask != 0 and water_at.call(pose_pos.x, pose_pos.z, pose_pos.y):
		in_water = true
		_sink = 0.0
		_pinned = 0.0
		_clear_snow_motion()
		splashed.emit(vel.length())
		return

	# Pinned: touching something fixed with the gas or the brake on, and getting nowhere (under
	# a metre from where it was pinned, however much it jiggles between a wall and a car).
	# Nosing into the car ahead in a queue doesn't count: traffic moves on by itself. A car
	# the game has parked (loop 2b) is never "trying".
	var trying := not parked and (gas > 0.1 or brake_now or target_dir != Vector3.ZERO)
	_trying = trying
	var here := Vector2(global_position.x, global_position.z)
	if _contact > 0.0 and (_fixed_contact > 0.0 or _car_push > CAR_PUSH_TIME) and trying:
		if _pinned <= 0.0 or here.distance_to(_pin_at) > 1.0:
			_pin_at = here
			_pinned = dt
			_wall_normals.clear()
			if _wall_normal != Vector3.ZERO:
				_wall_normals.append(_wall_normal)
		else:
			_pinned += dt
		if _pinned >= UNSTICK_TIME:
			_unstick()
	else:
		_pinned = 0.0
		if _contact <= 0.0:
			_wall_normals.clear()

	# G17: the ghosting runs out; among cars for JAM_TIME s near one spot: ask the game for a tow.
	expired = 0
	for body: PhysicsBody3D in _ghosted:
		_ghosted[body] -= dt
		if _ghosted[body] <= 0.0 or not is_instance_valid(body):
			if expired == _expired_ghosts.size():
				_expired_ghosts.append(body)
			else:
				_expired_ghosts[expired] = body
			expired += 1
	for i in expired:
		var body := _expired_ghosts[i]
		_ghosted.erase(body)
		if is_instance_valid(body):
			remove_collision_exception_with(body)
	if trying and (_car_hold > 0.0 or _car_push > 0.0 or not _ghosted.is_empty()) and _fixed_contact <= 0.0:
		if _jam <= 0.0 or here.distance_to(_jam_at) > JAM_RADIUS:
			_jam_at = here
			_jam = dt
		else:
			_jam += dt
			if _jam >= JAM_TIME:
				_jam = 0.0
				jammed.emit()
	else:
		_jam = 0.0

	# The stuck offer: the time spent trying near one spot (a car that drives off starts again).
	if _stall_at == Vector2.INF or here.distance_to(_stall_at) > STALL_RADIUS:
		_stall_at = here
		stalled = 0.0
	if trying and not assisting and collision_mask != 0:
		stalled += dt

	if weighty:
		_body_spring(speed, dt)
		return
	# Lean into turns and squat under braking, just for the look.
	var lean := clampf(lateral.dot(global_transform.basis.x) * 0.012, -0.08, 0.08)
	_body.rotation.z = lerpf(_body.rotation.z, lean, 1.0 - exp(-10.0 * dt))
	var pitch := 0.03 if brake_now and speed > 1.0 else (-0.02 if gas > 0.0 else 0.0)
	_body.rotation.x = lerpf(_body.rotation.x, pitch, 1.0 - exp(-8.0 * dt))


## Measure every slide point before dispatch, since pressure can change a mover's speed.
func _report_contacts(hits: int, incoming: Vector3, lost: float, slipped: bool, dt: float) -> int:
	var used := 0
	var strongest: Contact
	var feedback: Contact
	var feedback_tier := CollideRules.Feedback.NONE
	var scale := 1.0
	if slipped:
		scale = lerpf(SLIP_HIT, 1.0, _slip_share) if _contact <= 0.0 or _clip_new else 0.0
	for k in hits:
		var hit := _slide_hits[k]
		for i in hit.get_collision_count():
			var id := hit.get_collider_id(i)
			var normal := hit.get_normal(i)
			var slot := 0
			while slot < used and _contacts[slot].id != id:
				slot += 1
			if slot == used:
				if used == _contacts.size():
					_contacts.append(Contact.new())
				var entry := _contacts[slot]
				entry.id = id
				entry.collider = hit.get_collider(i)
				entry.velocity = Vector3.ZERO
				entry.closing = 0.0
				entry.normal = normal
				var mover := entry.collider as CollideRules.ContactBody
				if mover != null:
					entry.velocity = mover.contact_velocity
				elif entry.collider is AnimatableBody3D and entry.collider.has_meta(CollideRules.CONTACT_VELOCITY):
					var query: Callable = entry.collider.get_meta(CollideRules.CONTACT_VELOCITY)
					entry.velocity = query.call()
				used += 1
			var contact := _contacts[slot]
			var measured := CollideRules.measure(incoming, contact.velocity, normal, false)
			# (The slip softens the post, not a car touched in the same step.)
			var part := 1.0 if _clip_side != 0.0 and contact.collider is AnimatableBody3D else scale
			var closing := measured.x * part
			if closing > contact.closing:
				contact.closing = closing
				contact.own = measured.y * part
				contact.position = hit.get_position(i)
				contact.normal = normal
				if strongest == null or closing > strongest.closing:
					strongest = contact

	var trial := collide == CollideRules.MID2
	if not trial and lost > CollideRules.BUMP_SPEED and used > 0 and _contacts[0].collider is CollideRules.ContactBody:
		traffic_contact.emit(_contacts[0].collider, lost)
	for i in used:
		var contact := _contacts[i]
		var id := contact.id
		if _bump_episodes.has(id):
			_bump_episodes[id] = _clock + CollideRules.BUMP_EPISODE_GAP
		var trial_mover := trial and contact.collider is CollideRules.ContactBody
		var at_impact_speed := contact.closing > CollideRules.BUMP_SPEED or (trial_mover and contact.closing == CollideRules.BUMP_SPEED)
		if at_impact_speed:
			last_hit_own = contact.own
			bump_pressure.emit(contact.collider, contact.closing)
		var began := at_impact_speed and not _bump_episodes.has(id)
		if trial_mover and contact.closing > 0.0:
			mover_contact.emit(contact.collider, contact.closing, incoming, contact.normal, contact.position, began)
		if began:
			_bump_episodes[id] = _clock + CollideRules.BUMP_EPISODE_GAP
			var tier := CollideRules.feedback_tier(contact.closing, CollideRules.feedback_mass(contact.collider))
			if tier > feedback_tier or (feedback != null and tier == feedback_tier and contact.closing > feedback.closing):
				feedback = contact
				feedback_tier = tier
			bumped.emit(contact.collider, contact.closing)

	if feedback != null:
		if trial:
			_rock(feedback.normal, feedback.closing)
		collision_feedback.emit(feedback.collider, feedback_tier, feedback.position, feedback.normal, incoming)
	_impact_cooldown -= dt
	if strongest == null:
		return used
	if strongest.closing > CollideRules.IMPACT_SPEED and _impact_cooldown <= 0.0:
		last_hit_own = strongest.own
		impact.emit(strongest.collider, strongest.closing)
		_impact_cooldown = 0.35
	return used


## Step 6 (drivable-city-build.md item 2, the v2 presets): the answer to something fixed, a tram or
## a bus, after `move_and_slide` and v1's projection (`vel` is v1's slid velocity on entry).
## `v_in` is the velocity that went in, `n` the summed contact normal (on the ground), `fwd` the
## nose before the step's turn. A new hit (the episode's first frame, or 15° harder than it took
## so far) turns the speed along the wall: `t × speed × keep_along + n × speed × bounce`
## (collide_rules.gd), the side the velocity leans (`_wall_side_for`; nose on the stick's or the
## strip's, then the freer side, `_freer_side`, and a kick of the nose once per episode, as far as
## the car fits). While the
## contact lasts the car keeps at least that speed less a light scrape (not when braking), so
## the tyres scrubbing while the nose turns do not bleed it to nothing. A front corner rounding
## something (the normal turned PIVOT_DEG within two frames) pivots about the touch keeping
## PIVOT_KEEP, once per episode. The nose turns toward the new way at the preset's yaw rate.
func _wall_answer(v_in: Vector3, n: Vector3, fwd: Vector3, first: bool, brake_now: bool, cls: StringName, dt: float) -> void:
	v_in.y = 0.0
	var s := v_in.length()
	if n.length() < 0.5 and s >= 0.3:
		# The touches' normals cancel out (both faces of a thin rail, a slip that ended in one): the
		# one pressed hardest is the wall.
		var best := 0.0
		for k in get_slide_collision_count():
			var nk := get_slide_collision(k).get_normal()
			nk.y = 0.0
			if nk.length() > 0.01 and -v_in.dot(nk.normalized()) > best:
				best = -v_in.dot(nk.normalized())
				n = nk.normalized()
	_n_hist.append(n)
	if _n_hist.size() > 3:
		_n_hist.remove_at(0)
	if n.length() < 0.5 or s < 0.3:
		return
	var into := -v_in.dot(n) / s
	var angle := rad_to_deg(asin(clampf(into, 0.0, 1.0)))
	var ans := CollideRules.answer(collide, handling, s, angle, cls)
	var t := n.cross(Vector3.UP).normalized()
	if _corner_pivot(v_in, n, fwd, s):
		return
	if into > 0.0 and (first or _ep_angle < 0.0 or angle > _ep_angle + 15.0):
		var side := _wall_side_for(v_in, t, fwd, angle)
		if float(ans["kick_deg"]) > 0.0 and not _kicked:
			# Head-on: the freer side, and the nose kicked that way once this episode.
			side = _freer_side(n, t, side) if _past == Vector3.ZERO else (1.0 if t.dot(_past) >= 0.0 else -1.0)
			_kicked = true
			kicks += 1
			var a := fwd.signed_angle_to(t * side, Vector3.UP)
			if collide == CollideRules.MID2:
				var most := CollideRules.TURN_WALL if _past == Vector3.ZERO else CollideRules.TURN_NARROW
				_hit_turn = clampf(a, -most, most)
				_sprung = true
				ans["kick_deg"] = 0.0
			var kick := signf(a) * minf(deg_to_rad(float(ans["kick_deg"])), absf(a))
			# Only as far as the car fits there (a pen, a gap narrower than the car is long: turning
			# 45° in it would sit half in the walls, and the next slide would push it out through one).
			for share: float in ([1.0, 0.5] if _hit_turn == 0.0 else []):
				if _fits(Vector3.ZERO, fwd.rotated(Vector3.UP, kick * share)):
					rotate_y(kick * share)
					break
		_wall_side = side
		vel = t * side * s * float(ans["keep_along"]) + n * s * float(ans["bounce"])
		# (Mid2 springing back: the floor would hold it going backwards against the gas.)
		_slide_floor = s * float(ans["keep_along"]) if _hit_turn == 0.0 else 0.0
		_ep_angle = maxf(_ep_angle, angle)
	else:
		_slide_floor *= exp(-float(ans["scrape"]) * dt)
		var h := Vector3(vel.x, 0.0, vel.z)
		if brake_now:
			_slide_floor = 0.0
		elif h.length() < _slide_floor:
			var dir := h.normalized() if h.length() > 0.05 else t * (_wall_side if _wall_side != 0.0 else 1.0)
			vel = dir * _slide_floor
	# The nose turns toward the new way, where the car fits (in a pen it would turn into the walls).
	var go := Vector3(vel.x, 0.0, vel.z)
	if go.length() > 0.5 and _hit_turn == 0.0:
		var turn := _forward().signed_angle_to(go.normalized(), Vector3.UP)
		var most := float(ans["yaw_rate"]) * dt
		turn = clampf(turn, -most, most)
		if absf(turn) > 0.001 and _fits(Vector3.ZERO, _forward().rotated(Vector3.UP, turn)):
			rotate_y(turn)


## Step 6: which way along the wall (+1 / -1 on `t`) a v2 hit sends the car. Met at an angle (under
## HEADON_DEG): the way the velocity leans, whatever the controls say (a stick or strip leaning into
## the wall must not turn a graze round). Nose on: the stick (Point and Fixed: where it points, when
## that leans along the wall), the strip (Classic, past CLASSIC_WALL_LEAN), the side already picked
## this touch, the velocity's lean, else the nose's.
func _wall_side_for(v_in: Vector3, t: Vector3, fwd: Vector3, angle: float) -> float:
	var along := v_in.dot(t)
	if angle < CollideRules.HEADON_DEG and absf(along) > 0.01:
		return signf(along)
	if target_dir != Vector3.ZERO:
		var lean := target_dir.dot(t)
		if absf(lean) > 0.25:
			return signf(lean)
	elif absf(steer) > CLASSIC_WALL_LEAN:
		return 1.0 if signf(fwd.signed_angle_to(t, Vector3.UP)) == signf(steer) else -1.0
	if _wall_side != 0.0:
		return _wall_side
	if absf(along) > 0.01:
		return signf(along)
	return 1.0 if fwd.dot(t) >= 0.0 else -1.0


## Step 6, head-on: two `test_move` casts, the car turned 45° toward each side of the wall (eased
## 0.4 m off it) sliding 3 m that way; the side it gets further along, or `prefer` when they are
## within 0.25 m of each other (an open wall both ways). Only on a head-on frame, once an episode.
func _freer_side(n: Vector3, t: Vector3, prefer: float) -> float:
	var travel := [0.0, 0.0]
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var face := (-n + t * side).normalized()
		var xf := Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.z)), global_position + n * 0.4)
		var hit := KinematicCollision3D.new()
		travel[i] = hit.get_travel().length() if test_move(xf, t * side * 3.0, hit) else 3.0
	if absf(float(travel[0]) - float(travel[1])) < 0.25:
		return prefer
	return 1.0 if float(travel[0]) > float(travel[1]) else -1.0


## Step 6, the corner pivot: the contact's normal turned more than PIVOT_DEG within two frames and
## a touch within PIVOT_REACH of a front corner (rounding the corner of a building or a wall end):
## the car turns about the touch by that much (if it fits there), keeping PIVOT_KEEP of the speed,
## once per episode. True when it pivoted.
func _corner_pivot(v_in: Vector3, n: Vector3, fwd: Vector3, s: float) -> bool:
	if _pivoted or s < 2.0 or _n_hist.size() < 3 or _n_hist[0] == Vector3.ZERO:
		return false
	var turned := _n_hist[0].signed_angle_to(n, Vector3.UP)
	if absf(turned) < deg_to_rad(CollideRules.PIVOT_DEG):
		return false
	# Rounding an outside corner the touch turns away from the way the car goes (it presses in
	# less); in an inside corner (a pen, a dead end) the new wall is more in the way: no pivot.
	var dir := v_in.normalized()
	if -dir.dot(n) >= -dir.dot(_n_hist[0]):
		return false
	var right := fwd.cross(Vector3.UP)
	var at := Vector3.INF
	for k in get_slide_collision_count():
		var rel := get_slide_collision(k).get_position() - global_position
		var local := Vector2(rel.dot(right), rel.dot(fwd))
		for corner: Vector2 in [Vector2(0.9, 2.0), Vector2(-0.9, 2.0)]:
			if local.distance_to(corner) <= CollideRules.PIVOT_REACH:
				at = get_slide_collision(k).get_position()
	if at == Vector3.INF:
		return false
	_pivoted = true
	pivots += 1
	var turn := clampf(turned, -deg_to_rad(CollideRules.PIVOT_DEG), deg_to_rad(CollideRules.PIVOT_DEG))
	var basis_now := Basis(Vector3.UP, turn)
	if collide == CollideRules.MID2:
		if not _fits(Vector3.ZERO, _forward().rotated(Vector3.UP, turn)):
			return false
		_hit_turn = turn
		vel = (basis_now * v_in) * CollideRules.PIVOT_KEEP
		vel -= n * minf(vel.dot(n), 0.0)
		return true
	var origin := at + basis_now * (global_position - at)
	origin.y = global_position.y
	var xf := Transform3D(basis_now * global_transform.basis, origin)
	var hit := KinematicCollision3D.new()
	if test_move(xf, Vector3.ZERO, hit, 0.001, true) and hit.get_depth() > 0.05:
		return false
	global_transform = xf
	vel = (basis_now * v_in) * CollideRules.PIVOT_KEEP
	_slide_floor = s * CollideRules.PIVOT_KEEP
	return true


## Mid2: slipping past something narrow to this side (0: not). The engine slides the whole step along a
## face met square on, whichever way rounding tips it, and that carried the car back across the post:
## while it slips, only the sidestep moves it sideways.
func _clip(side: float) -> void:
	if side != _clip_side:
		_clip_side = side
		wall_min_slide_angle = CollideRules.CLIP_SLIDE if side != 0.0 else 0.0


## Going backwards on purpose: the steering turns round and the brake pedal says so. Not while a hit
## throws the car back.
func backing(speed := forward_speed) -> bool:
	return speed < -0.3 and not _sprung


## Mid2: turns the nose by this step's part of what the hit owes, where the car fits; the player's
## own steering the other way, the brake, or a place too tight, ends it.
func _give_turn(dt: float) -> void:
	var turn := CollideRules.turn_step(_hit_turn, dt)
	# Point and Fixed: only an aim that leads off the wall counts. The stick still held into it is what
	# the hit turns away from.
	var against := steer * _hit_turn < -0.3 * absf(_hit_turn)
	if target_dir != Vector3.ZERO:
		against = target_dir.dot(_wall_normal) > 0.1 and _forward().signed_angle_to(target_dir, Vector3.UP) * _hit_turn < 0.0
	if absf(_hit_turn) < 0.02 or against or braking or parked or collision_mask == 0:
		_hit_turn = 0.0
		return
	if _fits(Vector3.ZERO, _forward().rotated(Vector3.UP, turn)):
		rotate_y(turn)
		_hit_turn -= turn
	elif _contact <= 0.0:
		_hit_turn = 0.0


## Mid2: the hit rocks the body on its springs: the nose dips straight on, the roof leans toward what
## was hit from the side. Only the look: the
## collision box never tilts. Not in Calm: the driver's own view sits on the springs.
func _rock(normal: Vector3, closing: float) -> void:
	var by := minf(closing * CollideRules.ROCK, CollideRules.ROCK_MOST) * Access.shake()
	var pitch := normal.dot(_forward()) * by
	var roll := normal.dot(global_transform.basis.x) * by
	if weighty:
		_pitch_v += pitch
		_roll_v += roll
	else:
		_body.rotation.x += pitch * 0.05
		_body.rotation.z += roll * 0.05


## The gas's pull from `speed` towards `top` this step (every profile: the drag and the races
## measure it). A light push accelerates gently; the pull fades as the car nears its top speed.
func _pull(speed: float, top: float, gas: float, dt: float) -> float:
	var to := _pull_dry(speed, top, gas, dt)
	if snow > 0.0 and drag_fade < 0.0 and to > speed:
		# Snow: the wheels spin from a stop; the pull is back in full by SPIN_V. Realnie going forward
		# loses SPIN_GR of it (the winter plan's slower launch), the rest SNOW_SPIN.
		var share := SPIN_GR if speed >= 0.0 and _realnie_snow_ok() else SNOW_SPIN
		var lost := share * snow * clampf(1.0 - absf(speed) / SPIN_V, 0.0, 1.0)
		to = speed + (to - speed) * (1.0 - lost)
		spin = lost * gas / SPIN_GR
	return to


## `_pull` on a dry road.
func _pull_dry(speed: float, top: float, gas: float, dt: float) -> float:
	if drag_fade >= 0.0:
		return minf(top, speed + accel * accel_mult * (nitro_accel_scale if nitro_on else 1.0) * (onset + (1.0 - onset) * gas) * dt \
				* (1.0 - drag_fade * clampf(speed / maxf(top_speed(), 0.1), 0.0, 1.0)))
	if (tune.has("a0") or new_curve()) and not levelled() and _drag_free():
		# The car's own top end on the curve (its feel.high and the engine's stages, the garage's
		# numbers: 1 on the stock hatch) over the knee, as the old pull had it.
		var a := PullCurve.pull(float(tune.get("a0", PullCurve.A0)) * accel_mult, float(tune.get("p", PullCurve.P)), speed, top_speed()) \
				* (onset + (1.0 - onset) * gas) * _high_rel(speed)
		if nitro_on:
			a = a * (1.0 if tune.get("nitro", false) and _drag_free() else nitro_accel_scale) + _nitro_kick(speed)
		return minf(top, speed + maxf(a, 0.0) * dt)
	if nitro_on and tune.get("nitro", false) and _drag_free():
		return minf(top, speed + (accel * accel_mult * (onset + (1.0 - onset) * gas) * (1.0 - _fade * clampf(speed / top_speed(), 0.0, 1.0)) \
				* high_share(speed) + _nitro_kick(speed)) * dt)
	return minf(top, speed + accel * (BORROWED[model][1] if borrowed() else (1.0 if tow_top > 0.0 else accel_mult)) * (nitro_accel_scale if nitro_on else 1.0) \
			* (onset + (1.0 - onset) * gas) * dt * (1.0 - _fade * clampf(speed / top_speed(), 0.0, 1.0)) * high_share(speed))


## `tune.nitro`'s extra pull at `speed` (m/s²): TUNE_NITRO_KICK fading (with the square of the speed's
## share) to nothing at the boosted top, so most of it is still there at 60-90 km/h.
func _nitro_kick(speed: float) -> float:
	if not tune.get("nitro", false) or not _drag_free():
		return 0.0
	return TUNE_NITRO_KICK * (1.0 - pow(clampf(speed / maxf(top_speed(), 0.1), 0.0, 1.0), 2.0))


## `tune.top` on the top speed: never in the drag, whose top street_meet.gd writes into top_mult
## itself (the audit, 2026-12-10: `tune` never touches top_mult, so it can't overwrite or restore it).
func _tune_top() -> float:
	if not _drag_free() or levelled():
		return 1.0
	return float(tune.get("top", PullCurve.TOP if new_curve() else 1.0))


## The drag (street_meet.gd) has its own bottle: `tune.nitro` stays out while it is set.
func _drag_free() -> bool:
	return drag_fade < 0.0


## On the speed curve: the car's top-end pull over the knee against the stock hatch's (`high_mult`
## over FEEL_PLAIN.high), 1 under it (see KNEE_SHARE).
func _high_rel(speed: float) -> float:
	var knee := KNEE_SHARE * max_speed * top_mult
	return lerpf(1.0, high_mult / float(FEEL_PLAIN["high"]), smoothstep(knee - KNEE_BLEND, knee + KNEE_BLEND, speed))


## The share of the pull at `speed` (m/s): 1 under the knee, `high_mult` over it, blended (see KNEE_SHARE).
func high_share(speed: float) -> float:
	if levelled():
		return 1.0
	var knee := KNEE_SHARE * max_speed * top_mult
	return lerpf(1.0, high_mult, smoothstep(knee - KNEE_BLEND, knee + KNEE_BLEND, speed))


## The controls plan PR 2 (Astra critique 2026-12-05): BRAKE held from forward travel stops the
## car and holds it at a standstill for REVERSE_PAUSE s before it backs up, so a hard stop held a
## moment too long doesn't send a newcomer backwards; a fresh BRAKE press at a standstill (a
## three-point turn, backing out of a wall) reverses at once, as before. Every handling profile.
func _reverse_gate(speed: float, speed_in: float, brake_now: bool, dt: float) -> float:
	if not brake_now:
		_brake_from_forward = false
		_rest_held = 0.0
		return speed
	if speed_in > 0.5:
		_brake_from_forward = true
		_rest_held = 0.0
	if _brake_from_forward and speed < 0.0:
		_rest_held += dt
		if _rest_held < REVERSE_PAUSE:
			return 0.0
	return speed


## GROUNDED's forward speed this step: brakes that build to GR_BRAKE over BRAKE_BUILD s (a
## crisp full bite under 3 m/s, so it stops where the player meant), the same pull as the other
## profiles, engine braking when the gas asks for less, and rolling and air drag off the gas.
func _weighty_speed(speed: float, top: float, gas: float, brake_now: bool, dt: float) -> float:
	if brake_now:
		_brake_build = minf(_brake_build + dt / BRAKE_BUILD, 1.0)
		if speed > 0.5:
			var bite := GR_BRAKE * (BRAKE_FIRST + (1.0 - BRAKE_FIRST) * _brake_build)
			if speed < 3.0:
				bite = GR_BRAKE
			return move_toward(speed, 0.0, bite * grounded_brake(speed) * dt)
		if parked:
			return move_toward(speed, 0.0, brake_decel * dt)
		return move_toward(speed, -minf(reverse_speed, zone_cap), accel * 0.6 * dt)
	_brake_build = 0.0
	if gas > 0.0:
		if speed < top:
			return _pull(speed, top, gas, dt)
		return move_toward(speed, top, ENGINE_BRAKE * dt)
	return move_toward(speed, 0.0, (COAST + AIR_DRAG * speed * speed) * dt)


## GROUNDED's tyres sideways: the slide dies away at `grip` (less on a light tail under braking, less
## in the rain), but by no more than the grip the tyres have left after braking or pulling (one
## friction circle), so a hard stop in a bend, or a turn past the limit, lets the car slide wide.
## `lateral` is the sideways velocity, `a_long` the forward pull this step (m/s²); returns what is left.
func _grounded_grip(lateral: Vector3, a_long: float, dt: float) -> Vector3:
	var wet_k := road_grip()
	nose_load = lerpf(nose_load, clampf(-a_long / GR_BRAKE, -0.6, 1.0), 1.0 - exp(-dt / LOAD_TIME))
	var side := lateral.length()
	if side < 0.0001:
		return lateral
	var g := grip * wet_k * (1.0 - LOAD_REAR * maxf(nose_load, 0.0))
	var circle := sqrt(maxf(1.0 - pow(a_long / (GR_BRAKE * 1.15), 2.0), 0.4))
	var most := turn_pull * 1.08 * _tyres() * circle * wet_k * dt
	var keep := maxf(side * exp(-g * dt), side - most)
	return lateral * (keep / side)


## GROUNDED's body: it pitches with the load (the nose dips under braking, lifts under the gas) and
## rolls out of a turn with the sideways pull, on a damped spring, so it overshoots a little and
## settles. Only the look: the collision box never tilts.
func _body_spring(speed: float, dt: float) -> void:
	var pitch_to := clampf(-nose_load * BODY_PITCH, -0.05, 0.03)
	var roll_to := clampf(-yaw_rate * speed * BODY_ROLL, -0.07, 0.07)
	var w := TAU * BODY_HZ
	_pitch_v += (w * w * (pitch_to - _body.rotation.x) - 2.0 * BODY_DAMP * w * _pitch_v) * dt
	_roll_v += (w * w * (roll_to - _body.rotation.z) - 2.0 * BODY_DAMP * w * _roll_v) * dt
	_body.rotation.x += _pitch_v * dt
	_body.rotation.z += _roll_v * dt


## Something heavy lands in the back: it goes down by `by` (radians) and the springs bring it up. Only the look.
func squat(by: float) -> void:
	_body.rotation.x += by


## A tram rail under a wheel (rail_feel.gd): the body rocks by `pitch` (nose up over 0) and `roll`, -1 to 1,
## and its springs settle it. Only the look, and nothing in the calm view.
func rail_knock(pitch: float, roll: float) -> void:
	if Access.calm:
		return
	if weighty:
		_pitch_v += pitch * RAIL_ROCK * TAU * BODY_HZ
		_roll_v += roll * RAIL_ROCK * TAU * BODY_HZ
	else:
		_body.rotation.x += pitch * RAIL_ROCK
		_body.rotation.z += roll * RAIL_ROCK
	_bounce = maxf(_bounce, RAIL_HOP * absf(pitch))


## The floating body has no floor collision. Use the driving step's contact and its kerb hop.
func tyres_down() -> bool:
	return not in_water and not parked and _bounce <= 0.02 and absf(global_position.y - road_contact_y) < 0.05


## Loop 3b-2: a kerb hopped takes a little speed and bounces the body; an island or a median
## under the car drags like rough ground. Not for a car with its collision off (the testing
## autopilots) or parked.
func _feel_kerbs(dt: float) -> void:
	var here := Vector2(global_position.x, global_position.z)
	_kerb_wait += dt
	# (A jump of more than 5 m is a tow or a landing, not a drive.)
	if collision_mask != 0 and not parked and _last_xz != Vector2.INF and here != _last_xz and here.distance_to(_last_xz) < 5.0:
		var feel: Vector2 = kerb_feel.call(_last_xz, here, global_position.y)
		if feel.y > 0.0 and vel.length() > 1.5 and _kerb_wait >= KERB_GAP:
			vel *= KERB_JOLT
			_bounce = KERB_BOUNCE
			_kerb_wait = 0.0
		if feel.x > 0.0:
			vel *= exp(-KERB_DRAG * dt)
	_last_xz = here
	if _bounce > 0.0 or _body.position.y != 0.0:
		_bounce = maxf(_bounce - dt * 0.6, 0.0)
		_body.position.y = _bounce


## Loop 10a: in the water: no engine, no grip, no steering; it glides to a stop, settles
## SINK metres nose first and bobs, then sinks out of sight (`drowned`).
func _float(dt: float) -> void:
	vel *= exp(-WATER_DRAG * dt)
	vel.y = 0.0
	velocity = vel
	move_and_slide()
	vel = Vector3(velocity.x, 0.0, velocity.z)
	global_position.y = ground_height.call(global_position.x, global_position.z, global_position.y)
	forward_speed = vel.dot(_forward())
	slip = 0.0
	brakes_on = false
	steer_now = 0.0
	yaw_rate = 0.0
	_sink += dt
	var under := drowned()
	var settle := SINK * (1.0 - exp(-5.0 * _sink)) + DROWN * under * under
	_body.position.y = -settle + sin(_sink * 7.0) * 0.04 * minf(_sink * 2.0, 1.0) * (1.0 - under)
	_body.rotation.x = lerpf(_body.rotation.x, -0.09 - 0.3 * under, 1.0 - exp(-6.0 * dt))
	_body.rotation.z = lerpf(_body.rotation.z, sin(_sink * 4.5) * 0.03, 1.0 - exp(-6.0 * dt))


## 2026-12-05: how far the car has gone under, 0 (afloat) to 1 (out of sight).
func drowned() -> float:
	if not in_water:
		return 0.0
	return clampf((_sink - FLOAT_S) / DROWN_S, 0.0, 1.0)


## Clears the splash and stops the car on returning to dry land.
func leave_water() -> void:
	in_water = false
	water_tow_wait = -1.0
	_sink = 0.0
	reset_motion()


## An instant move to a new spot replaces any pending water tow.
func relocate(to: Transform3D) -> void:
	if in_water:
		leave_water()
	else:
		water_tow_wait = -1.0
		vel = Vector3.ZERO
		velocity = Vector3.ZERO
		forward_speed = 0.0
		_nitro_burn = 0.0  # a jump across the map ends the burn (the charge stays)
		nitro_queued = 0.0
		nitro_on = false
		_clear_contact_state()
		_clear_snow_motion()
		if rally != null:
			rally.reset()
	global_transform = to
	reset_physics_interpolation()
	relocated.emit()


## The stuck offer starts again from here (a tow has just moved the car, maybe only a few metres).
func reset_stall() -> void:
	stalled = 0.0
	_stall_at = Vector2.INF


## The city objects plan (TD-24): the one way a soft thing (soft_things.gd) changes the car's speed:
## `vel` scaled by `share` (what a fence smash keeps; 1.0 leaves it), then `nudge` added (m/s: a
## grind's push off the line, a pushed parked car's answer, a carried car's shared speed). Called
## between physics steps; the next `_step` takes the speed from there with the preset's own rules. A
## soft thing that cannot move (a wedged parked car) is a real collider instead, answered in `_step`.
func apply_soft_cost(share: float, nudge: Vector3) -> void:
	var before := vel.length_squared()
	if share != 1.0:
		vel *= share
	vel += nudge
	if vel.length_squared() < before:
		_slide_floor = 0.0


## Stop a car the game has just moved, clearing contact and pending boost while keeping its charge.
func reset_motion() -> void:
	relocated.emit()
	if rally != null:
		rally.reset()
	_body.position.y = 0.0
	_bounce = 0.0
	_last_xz = Vector2.INF
	_body.rotation = Vector3.ZERO
	vel = Vector3.ZERO
	velocity = Vector3.ZERO
	forward_speed = 0.0
	_nitro_burn = 0.0
	nitro_queued = 0.0
	nitro_on = false
	_nitro_was = nitro_hold
	steer_now = 0.0
	yaw_rate = 0.0
	_clear_snow_motion()
	nose_load = 0.0
	_brake_build = 0.0
	_pitch_v = 0.0
	_roll_v = 0.0
	_clear_contact_state()


## A recycled traffic collider belongs to a different car from its next physics step on.
func release_traffic_body(body: PhysicsBody3D) -> void:
	if _ghosted.erase(body):
		remove_collision_exception_with(body)
	_bump_episodes.erase(body.get_instance_id())


## A reset or relocation ends the old contact, including any stuck recovery in progress.
func _clear_contact_state() -> void:
	_pinned = 0.0
	_trying = false
	_contact = 0.0
	_fixed_contact = 0.0
	_wall_normal = Vector3.ZERO
	_wall_normals.clear()
	_wall_side = 0.0
	_slide_floor = 0.0
	_hit_turn = 0.0
	_sprung = false
	_clip(0.0)
	_n_hist.clear()
	_kicked = false
	_pivoted = false
	_ep_angle = -1.0
	_bump_episodes.clear()
	_impact_cooldown = 0.0
	_scrape_wait = 0.0
	_car_push = 0.0
	_car_hold = 0.0
	_jam = 0.0
	_last_unstick = -INF
	reset_stall()
	for body: PhysicsBody3D in _ghosted.keys():
		if is_instance_valid(body):
			remove_collision_exception_with(body)
	_ghosted.clear()


## The --handling= flag's word (cruise, sport, grounded, or the number) as a Handling; -1 if unknown.
static func parse_handling(word: String) -> int:
	match word.to_lower():
		"cruise", "0":
			return Handling.CRUISE
		"sport", "1":
			return Handling.SPORT
		"grounded", "real", "2":
			return Handling.GROUNDED
	return -1


## G4: switch the handling profile for a test run or the --handling= flag: CRUISE and SPORT are the
## slider's CRUISE_AT and right end (H1), GROUNDED is Realnie at the slider's place now.
func set_handling(h: int) -> void:
	match h:
		Handling.SPORT:
			set_character(1.0, false)
		Handling.GROUNDED:
			set_character(character, true)
		_:
			set_character(CRUISE_AT, false)


## H1: the „Charakter jazdy" slider (0..1, see CRUISE_AT) and the Realnie switch. `handling` follows:
## GROUNDED with Realnie, SPORT once the tail loosens (past SLIDE_FROM), else CRUISE (the collision
## answer's profile, collide_rules.gd).
func set_character(level: float, realnie := false) -> void:
	character = clampf(level, 0.0, 1.0)
	if realnie:
		handling = Handling.GROUNDED
	else:
		handling = Handling.SPORT if character > SLIDE_FROM else Handling.CRUISE
	_apply_handling()


## H1: the steering's share of the way from Cruise to Sport, the tail grip's share and the gain at
## `level` (see CRUISE_AT). Static, so the checks and the settings card read the same curve.
static func character_blend(level: float) -> Vector3:
	var c := clampf(level, 0.0, 1.0)
	var steer := clampf((c - CRUISE_AT) / (STEER_FULL - CRUISE_AT), 0.0, 1.0)
	var slide := clampf((c - SLIDE_FROM) / (1.0 - SLIDE_FROM), 0.0, 1.0)
	var gain := lerpf(GAIN_LOW, 1.0, clampf(c / CRUISE_AT, 0.0, 1.0))
	return Vector3(steer, slide, gain)


## The controls plan PR 2: where `level` puts Realnie's steering: -1 GROUNDED_CALM (at CRUISE_AT and
## left of it), 0 Realnie's own (REALNIE_AT), +1 GROUNDED_SHARP (STEER_FULL and right of it).
static func realnie_blend(level: float) -> float:
	var c := clampf(level, 0.0, 1.0)
	if c >= REALNIE_AT:
		return clampf((c - REALNIE_AT) / (STEER_FULL - REALNIE_AT), 0.0, 1.0)
	return -clampf((REALNIE_AT - c) / (REALNIE_AT - CRUISE_AT), 0.0, 1.0)


## Writes the numbers for `handling` and `character` (see PROFILES and CRUISE_AT), then the tuning.
func _apply_handling() -> void:
	var b := character_blend(character)
	steer_gain = b.z
	if handling == Handling.GROUNDED:
		var g: Dictionary = PROFILES[Handling.GROUNDED]
		for k: String in g:
			set(k, g[k])
		# The controls plan PR 2 (F 2026-12-05: "does the slider work in Grounded too?"): before,
		# Realnie kept only the slider's gain, so past CRUISE_AT the slider did nothing. Now the
		# steering (turn limit, sideways grip it may use, pivot, steering lag) blends to
		# GROUNDED_SHARP along the same stretch as the arcade's; the tyres' grip stays Realnie's.
		var r := realnie_blend(character)
		for k: String in GROUNDED_SHARP:
			var to: float = float(GROUNDED_SHARP[k]) if r >= 0.0 else float(GROUNDED_CALM[k])
			set(k, lerpf(float(g[k]), to, absf(r)))
	else:
		var cr: Dictionary = PROFILES[Handling.CRUISE]
		var sp: Dictionary = PROFILES[Handling.SPORT]
		for k: String in cr:
			if k == "weighty":
				set(k, false)
			else:
				set(k, lerpf(float(cr[k]), float(sp[k]), b.y if k == "grip" or k == "drift_grip" else b.x))
	grip *= _tyres()
	drift_grip *= _tyres()
	# The car's own feel (C1a): the turn and the steering's lag always; the tail's grip only as far
	# as the slider lets it slide at all (b.y), so the calm half stays planted in every car.
	# The tractor and the trailer have their own handling while the player's tuning is held for the swap back.
	var fixed_feel := tow_top > 0.0 or model == "tractor"
	var own: Dictionary = TRACTOR_FEEL if model == "tractor" else (FEEL_PLAIN if fixed_feel else feel)
	var tf := float(own.get("turn", 1.0))
	turn_cap *= tf
	turn_pull *= tf * (1.0 if fixed_feel else turn_mult)
	pivot *= tf
	steer_time *= float(own.get("steer", 1.0))
	onset = clampf(onset * float(own.get("onset", 1.0)), 0.05, 1.0)
	var tail := lerpf(1.0, 1.0 / maxf(float(own.get("slide", 1.0)), 0.1), b.y)
	grip *= tail
	drift_grip *= tail
	_fade = float(own.get("fade", 0.6))
	high_mult = float(own.get("high", FEEL_PLAIN["high"])) * _high_tune
	_tune_note()
	_snow_tail = minf(clampf(float(own.get("slide", 1.0)), SNOW_TAIL_MIN, SNOW_TAIL_MAX) * float(tune.get("snow", 1.0)), SNOW_HOLD_TOP / SNOW_HOLD)
	_clear_snow_motion()


## The car's top speed without nitro (m/s): the model's, the engine's and the speed curve's
## (pull_curve.gd TOP). What the police and the racers measure the player's car by.
func cruise_top() -> float:
	return max_speed * top_mult * _tune_top()


## G13: the car's top speed now (m/s): the model's and the engine's, with nitro on top.
func top_speed() -> float:
	if borrowed():
		return BORROWED[model][0]
	if tow_top > 0.0:
		return tow_top
	if nitro_on and not (tune.get("nitro", false) and _drag_free()):
		# The bottle's top is the car's own × nitro_top_scale (F 2026-12-05: ×1.15), as before the
		# speed curve: the curve's TOP is not stacked on it (the stop sight at the fastest car's
		# stage-3 nitro, check_car_balance), so on the curve the nitro adds about the design's +8 %.
		return max_speed * top_mult * maxf(_tune_top(), nitro_top_scale)
	return max_speed * top_mult * _tune_top() * (TUNE_NITRO_TOP if nitro_on else 1.0)


## Snow (see `snow`): the share of the sideways grip lost on full snow (rain loses 0.22), of the
## brakes' bite (the stop about a third longer), and of the pull below SPIN_V m/s (the wheels spin).
## Rain and snow together take the stronger loss, not both (Codex review: 35 % grip and a 1.78x stop
## in GROUNDED otherwise).
const SNOW_GRIP := 0.35
const SNOW_BRAKE := 0.25
const SNOW_SPIN := 0.35
const SPIN_V := 8.3
## Realnie winter (F 2026-12-22, "winter sliding"; plan v1 Opus, review and plan v2 Astra 6.3, SR01-SR10):
## on snow Realnie's body could out-turn its travel without end (the yaw never lost grip, so full lock
## spun the car in 3 s). Now the body may lead the travel by SNOW_HOLD rad (× the car's `_snow_tail`,
## plus SWING_ROOM_T s of a same-way swing up to SWING_ROOM_MAX); near that, `_snow_hold` trims the
## yaw rate to the travel's own measured turn (`_snow_path_rate`) plus a SNOW_HOLD_T s catch back, so
## the tail steps out, holds and comes back when the thumb straightens. It only lowers a yaw that grows
## the lead (a counter-steer passes), blends in from SNOW_HOLD_FROM to SNOW_HOLD_FULL m/s and from no
## snow to SNOW_HOLD_SURFACE (a trace of snow is a trace of hold, SR06), and never for the bike, the
## drag, an event bottle, a parked car, reversing, a contact or a wall's line (`_realnie_snow_ok`).
## The launch loses SPIN_GR below SPIN_V; the brakes lose BRAKE_GR_SNOW up to BRAKE_TAPER_FROM m/s,
## none by BRAKE_TAPER_TO (`grounded_brake`: a longer city stop, high-speed stops no worse than before).
const SNOW_HOLD := 0.30
## The most any car's allowance may be (rad), the DEV row's Mocno on the loosest car included.
const SNOW_HOLD_TOP := 0.48
const SNOW_HOLD_T := 0.20
const SNOW_HOLD_FROM := 3.0
const SNOW_HOLD_FULL := 4.0
const SNOW_HOLD_SURFACE := 0.35
const SNOW_TAIL_MIN := 0.8
const SNOW_TAIL_MAX := 1.5
const SWING_ROOM_T := 0.24
const SWING_ROOM_MAX := 0.12
const SPIN_GR := 0.55
const BRAKE_GR_SNOW := 0.35
const BRAKE_TAPER_FROM := 15.0
const BRAKE_TAPER_TO := 20.0
## The tail swing on snow, every handling (#1524, reworked by #1750 and the winter plan v2): a lift-off
## (the thumb's gas from SWING_LIFT_FROM to under SWING_LIFT_TO within SWING_LIFT_T s) or a stab of the
## player's own brake (it wins over a lift on the same tick) with the wheel turned past SWING_STEER
## (full by SWING_STEER_FULL; the raw wheel and the steering agreeing, the weaker counts) kicks the yaw
## by up to SWING_KICK rad/s (SWING_BRAKE for the brake), inside the speed window `snow_window` (none
## under SWING_V, full SWING_FULL to SWING_FADE, gone by SWING_END: a motorway lane change stays calm).
## It dies away off the gas at SWING_CATCH s, on the brake SWING_HELD s, with the wheel straight (under
## COUNTER_INPUT) SWING_CENTRE s, steering against it SWING_COUNTER s. Never for Point/Fixed aiming (nor
## its release tick), a wall's line, a contact, the bike, the drag, parked, in the water or the stop
## assist (`_swing_ok`), nor a lift while the road nitro holds the gas down.
const SWING_KICK := 0.56
const SWING_BRAKE := 0.68
const SWING_LIFT_FROM := 0.55
const SWING_LIFT_TO := 0.08
const SWING_LIFT_T := 0.15
const SWING_STEER := 0.35
const SWING_STEER_FULL := 0.75
const SWING_V := 8.0
const SWING_FULL := 13.0
const SWING_FADE := 19.0
const SWING_END := 27.5
const SWING_CATCH := 0.36
const SWING_HELD := 0.46
const SWING_CENTRE := 0.18
const SWING_COUNTER := 0.09
const COUNTER_INPUT := 0.12
## Under this forward speed (m/s) any swing left is dropped (a crawl never spins on).
const SWING_STOP := 2.0


## The road's sideways grip share now: the stronger of the rain's and the snow's loss (1 dry).
func road_grip() -> float:
	return 1.0 - maxf(0.22 * wet, SNOW_GRIP * snow)


## The brakes' share on this road (1 dry): the stronger of the rain's `wet_share` and SNOW_BRAKE.
func road_brake(wet_share: float) -> float:
	return 1.0 - maxf(wet_share * wet, SNOW_BRAKE * snow)


## Realnie's brakes' share on this road at forward `v` m/s (1 dry): on snow BRAKE_GR_SNOW in town,
## tapering to none by BRAKE_TAPER_TO (rain's 0.25 stays the floor); `road_brake(0.25)` for the cars
## the winter plan leaves alone (`_realnie_snow_ok`). The lane driver (lane_driver.gd) plans with it.
func grounded_brake(v: float) -> float:
	if not _realnie_snow_ok():
		return road_brake(0.25)
	return 1.0 - maxf(0.25 * wet, BRAKE_GR_SNOW * snow * (1.0 - smoothstep(BRAKE_TAPER_FROM, BRAKE_TAPER_TO, v)))


## Whether the Realnie winter effects (the hold, SPIN_GR, BRAKE_GR_SNOW) are this car's now: GROUNDED
## on snow, not the bike (the coffee job keeps `weighty`), the drag (`_drag_free`), an event bottle
## (`has_event_nitro`), parked or afloat. (Inlined: it runs a few times a snowy step.)
func _realnie_snow_ok() -> bool:
	return weighty and snow > 0.0 and drag_fade < 0.0 and not parked and not in_water and not borrowed() \
			and _road_nitro.is_empty()


## The slide hold (see SNOW_HOLD): `rate` the yaw rate this step, `fwd` the nose before it turns, `v`
## the forward speed. Lowers |rate| only while it grows the body's lead over the travel past the
## allowance, towards the travel's own turn last step plus a SNOW_HOLD_T s catch; never raises it.
func _snow_hold(rate: float, fwd: Vector3, v: float) -> float:
	if rate == 0.0 or v <= 0.0 or _contact > 0.0 or _wall_turn or not _realnie_snow_ok():
		return rate
	var flat := Vector3(vel.x, 0.0, vel.z)
	var u := flat.length()
	if u <= SNOW_HOLD_FROM:
		return rate
	var side := signf(rate)
	var lead := -fwd.signed_angle_to(flat, Vector3.UP) * side
	if lead <= 0.0:
		return rate
	var room := minf(SWING_ROOM_MAX, SWING_ROOM_T * maxf(0.0, swing * side))
	var permitted := maxf(0.0, _snow_path_rate * side + (SNOW_HOLD * _snow_tail + room - lead) / SNOW_HOLD_T)
	var k := smoothstep(SNOW_HOLD_FROM, SNOW_HOLD_FULL, u) * smoothstep(0.0, SNOW_HOLD_SURFACE, snow)
	return side * lerpf(absf(rate), minf(absf(rate), permitted), k)


## The travel's turn this step (rad/s) from the step's entry velocity (`vel`) to `after` (the velocity
## the grip has just made, before the collisions; `f` the nose), for `_snow_hold` next step; 0 when
## not one it may use (not Realnie on snow, backwards, a contact, too slow).
func _snow_path(f: Vector3, after: Vector3, dt: float) -> float:
	if dt <= 0.0 or _contact > 0.0 or not _realnie_snow_ok():
		return 0.0
	var a := Vector3(vel.x, 0.0, vel.z)
	var b := Vector3(after.x, 0.0, after.z)
	if a.dot(f) <= 0.0 or b.dot(f) <= 0.0 or a.length_squared() <= SNOW_HOLD_FROM * SNOW_HOLD_FROM \
			or b.length_squared() <= SNOW_HOLD_FROM * SNOW_HOLD_FROM:
		return 0.0
	return a.signed_angle_to(b, Vector3.UP) / dt


## 0..1, how much of the snow's swing a forward speed `v` (m/s) gets: none under SWING_V, full from
## SWING_FULL to SWING_FADE, none from SWING_END (smooth both ways).
static func snow_window(v: float) -> float:
	return smoothstep(SWING_V, SWING_FULL, v) * (1.0 - smoothstep(SWING_FADE, SWING_END, v))


## Whether the snow's swing is the player's now (see SWING_KICK): the Classic driver's own wheel, on
## snow, every handling; not the bike, the drag, parked, afloat, the stop assist, aiming (or the tick
## after), a wall's line or a contact.
func _swing_ok() -> bool:
	return snow > 0.0 and not borrowed() and _drag_free() and not parked and not in_water and not assisting \
			and target_dir == Vector3.ZERO and not _was_aiming and not _wall_turn and _contact <= 0.0


## No swing, and the pedals' history seeded with now (`gas` the thumb's, `pressed` the player's brake),
## so coming back to snow (a race's end, a tow) can't read an old press as a fresh lift or stab.
func _swing_clear(gas: float, pressed: bool) -> void:
	swing = 0.0
	_gas_peak = gas
	_gas_peak_t = 0.0
	_brake_was = pressed


## Drops the winter's passing state (a reset, a relocation, the water, a NaN recovery, a vehicle or
## handling change): the swing, the pedals' history (seeded from the controls now), the measured travel
## turn and the aiming and wall flags. The car's own momentum is never touched here.
func _clear_snow_motion() -> void:
	_swing_clear(clampf(throttle, 0.0, 1.0), braking)
	_snow_path_rate = 0.0
	spin = 0.0
	_was_aiming = false
	_wall_turn = false


## The snow's tail swing this step (rad/s on top of the steering's yaw; see SWING_KICK): `speed` m/s
## forward, `gas` the thumb's raw throttle; the wheel is `steer`, the player's brake `braking`.
func _swing_step(speed: float, gas: float, dt: float) -> float:
	var pressed := braking
	_gas_peak_t += dt
	if gas >= _gas_peak or _gas_peak_t > SWING_LIFT_T or nitro_on:
		# (The road nitro holds the gas down: no lift while it burns, none made up when it ends.)
		_gas_peak = gas
		_gas_peak_t = 0.0
	var lift := _gas_peak >= SWING_LIFT_FROM and gas <= SWING_LIFT_TO
	var stab := pressed and not _brake_was
	_brake_was = pressed
	if lift:
		_gas_peak = gas
	if not _swing_ok() or speed < SWING_STOP:
		_swing_clear(gas, pressed)
		return 0.0
	var wheel := steer
	var opposite := swing * wheel < 0.0 and absf(wheel) > COUNTER_INPUT
	var intent := minf(absf(wheel), absf(steer_now)) if wheel * steer_now > 0.0 else 0.0
	var turn := smoothstep(SWING_STEER, SWING_STEER_FULL, intent)
	if (lift or stab) and turn > 0.0 and not opposite:
		var kick := (SWING_BRAKE if stab else SWING_KICK) * snow * snow_window(speed) * turn
		if kick > absf(swing):
			swing = signf(steer_now) * kick
	var tau := SWING_CATCH
	if opposite:
		tau = SWING_COUNTER
	elif absf(wheel) <= COUNTER_INPUT:
		tau = SWING_CENTRE
	elif pressed and speed > SWING_V:
		tau = SWING_HELD
	swing *= exp(-dt / tau)
	if absf(swing) < 0.01:
		swing = 0.0
	return swing


## The drag's own pull (street_meet.gd sets DRAG_FADE for its run, -1 off): the drive feel rethink
## PR 2 (Astra 2026-12-10): the live drag and Tadek's simulator (street_meet.gd `sim_run`) pull with
## one curve, a fixed fade and no knee, no car feel and no DEV tuning, so a road retune can't move
## the drag's times or medals.
var drag_fade := -1.0
## The pull's fade near the top (see `feel`).
var _fade := 0.6


## C1a: the car's own feel (upgrades.gd `feel`; {} or missing keys: the plain hatch's), then the
## slider and the tuning are applied again over it.
func set_feel(f: Dictionary) -> void:
	feel = FEEL_PLAIN.duplicate()
	feel.merge(f, true)
	_apply_handling()


## G13: the shop's tuning (upgrades.gd `stats`): multipliers on top speed, pull and grip. Grip goes
## on the handling profile's numbers (Cruise or Sport still decides how the car steers).
func set_tuning(top: float, pull: float, grip_x: float, high := 1.0, turn_x := 1.0) -> void:
	top_mult = top
	accel_mult = pull
	_high_tune = high
	grip_mult = grip_x
	turn_mult = turn_x
	_apply_handling()


## The tyres' share of the grip: the garage's, or the plain hatch's with a job's trailer on.
func _tyres() -> float:
	return 1.0 if tow_top > 0.0 or model == "tractor" else grip_mult


## How much harder than the plain hatch this car corners (its own `feel.turn` and the tyres). The jobs that
## mind a fast corner (rides.gd, jobs.gd) divide by it, or a better car would cost stars and jars.
func corner_share() -> float:
	return maxf(float(feel.get("turn", 1.0)) * turn_mult, 1.0)


## The DEV „Strojenie jazdy" tuning (see `tune`; feel_tune.gd): {} puts today's car back.
func set_tune(t: Dictionary) -> void:
	tune = t.duplicate()
	_apply_handling()


## G13: the model on the road: the three body meshes are made again once (a swap, no new node).
func set_model(id: String) -> void:
	var was_tractor := model == "tractor"
	if id == "tractor" and not was_tractor:
		_tractor_return_pose = global_transform if is_inside_tree() else transform
	model = id if id in Models.PLAYER_BODIES or id in BORROWED else "hatch"
	if was_tractor != (model == "tractor"):
		_tractor = load("res://scripts/tractor.gd") if model == "tractor" else null
		_apply_handling()
	_fit_box()
	_clear_snow_motion()
	if _night_beams != null:
		_apply_lights()
	if _body != null and _body.get_child_count() >= 3:
		var m := Models.player_meshes(Models.fin(paint, Models.HERO, paint_glow),
				Models.fin(stripe, Models.HERO, stripe_glow), _kind(), wing, Models.rich_road, roof)
		(_body.get_child(0) as MeshInstance3D).mesh = m[0]
		(_body.get_child(1) as MeshInstance3D).mesh = m[1]
		(_body.get_child(2) as MeshInstance3D).mesh = m[2]
		_fit_night_beams(m[2])
		_fit_reversing()
		_fit_spoiler(_body)
		_fit_film()
	if _neon_pad != null:
		_neon_pad.visible = neon and not borrowed()  # no underglow under the ROWERILO bike


## While the plough is on loan, the save still describes the parked, owned car.
func resume_pose() -> Transform3D:
	return _tractor_return_pose if model == "tractor" else global_transform


## The two X/Z ends of the cutting edge in a value type for the plow's hot path.
func blade_edge() -> Vector4:
	if model != "tractor":
		return Vector4.ZERO
	var pose := global_transform if is_inside_tree() else transform
	var left: Vector3 = pose * _tractor.BLADE_LEFT
	var right: Vector3 = pose * _tractor.BLADE_RIGHT
	return Vector4(left.x, left.z, right.x, right.z)


## The cutting edge in world X/Z, left to right in travel direction.
func blade_segment() -> Array:
	var edge := blade_edge()
	return [] if edge == Vector4.ZERO else [Vector2(edge.x, edge.y), Vector2(edge.z, edge.w)]


## Videos only (--film-car): film_car.gd's close-up Bolonez over the game's own body, which stays
## hidden under it and keeps lending the beams and lamps their shapes.
func _fit_film() -> void:
	if not Models.film_body and _film == null:
		return
	# An exported game leaves film_car.gd out (export_presets.cfg): it films from the project only.
	var want := Models.film_body and model == "bolonez" and ResourceLoader.exists("res://scripts/film_car.gd")
	if want and _film == null:
		_film = (load("res://scripts/film_car.gd") as GDScript).make(paint, paint_glow)
		_body.add_child(_film)
	elif not want and _film != null:
		_film.queue_free()
		_film = null
	elif want:
		_film.set_paint(paint, paint_glow)
	for i in 3:
		(_body.get_child(i) as MeshInstance3D).visible = not want


## The player's nitro is in the car being driven (a lent bus or bike has none).
func nitro_fitted() -> bool:
	return nitro_owned and not levelled()


## What is driven now is lent for a job (BORROWED), not the player's own.
func borrowed() -> bool:
	return BORROWED.has(model)


## The garage counts for nothing now: a lent vehicle, or the player's own with a job's trailer on.
func levelled() -> bool:
	return borrowed() or tow_top > 0.0


func _tune_note() -> void:
	engine_note = TRACTOR_NOTE if model == "tractor" else float(feel.get("note", 1.0)) * (BUS_NOTE if model == "ogorek" else 1.0)


## The collision box, the lamps' cones and the real light follow the body's length.
func _fit_box() -> void:
	_tune_note()
	var want := HALF
	match model:
		"ogorek": want = Models.Ogorek.HALF
		"toilet_truck": want = TOILET_RIG_HALF
		"tractor": want = _tractor.HALF
	if want == half:
		return
	half = want
	if _box != null:
		_box.size = Vector3(half.x * 2.0, _box.size.y, half.y * 2.0)
		_spot.position.z = -half.y - 0.2
		_beams.position.z = HALF.y - half.y
	refitted.emit(half)


func _kind() -> String:
	return "player_" + model if borrowed() else str(Models.PLAYER_BODIES.get(model, "player"))



## F 2026-11-24: the looks bought at Mirek's: the GT wing (the body made again once) and the underglow.
func set_looks(has_wing: bool, has_neon: bool, on_roof := "") -> void:
	if has_wing != wing or on_roof != roof:
		wing = has_wing
		roof = on_roof
		set_model(model)
	neon = has_neon
	if neon and _neon_pad == null:
		_neon_pad = MeshInstance3D.new()
		_neon_pad.name = "Underglow"
		var q := QuadMesh.new()
		q.size = Vector2(2.9, 5.0)
		q.orientation = PlaneMesh.FACE_Y
		_neon_pad.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = NEON_COLOUR
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.9))
		g.set_color(1, Color(1, 1, 1, 0.0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 32
		t.height = 32
		m.albedo_texture = t
		_neon_pad.material_override = m
		_neon_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_neon_pad.position = Vector3(0.0, 0.06, 0.0)
		_body.add_child(_neon_pad)
	if _neon_pad != null:
		_neon_pad.visible = neon and not borrowed()


## The coffee run: a still copy of the car's three body meshes (the paint, lamps unlit), left at the
## ROWERILO dock while the player rides; the caller adds it to the world and frees it later.
func parked_copy() -> Node3D:
	var root := Node3D.new()
	for i in mini(3, _body.get_child_count()):
		var src := _body.get_child(i) as MeshInstance3D
		if src == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = src.mesh
		mi.material_override = src.material_override if i == 0 else Models.material()
		mi.cast_shadow = src.cast_shadow
		root.add_child(mi)
	root.global_transform = global_transform if is_inside_tree() else transform
	return root


## N1: the nitro's taps, burn and refill (see NITRO_*).
func _nitro_tick(dt: float) -> void:
	var can := not levelled() and nitro_owned and not in_water
	var can_fire := can and not _event_bottle_used
	if nitro_hold and not _nitro_was and can_fire:
		nitro_queued = NITRO_KEEP
	_nitro_was = nitro_hold
	if not can_fire:
		nitro_queued = 0.0
	elif nitro_wait and nitro_queued > 0.0:
		nitro_queued = INF
	elif nitro_queued > 0.0:
		nitro_queued = maxf(0.0, (NITRO_KEEP if is_inf(nitro_queued) else nitro_queued) - dt)
	var n := float(maxi(1, nitro_bottles))
	if _nitro_burn <= 0.0 and nitro_queued > 0.0 and not nitro_wait and not parked and can_fire \
			and nitro_charge * n >= 0.999:
		nitro_queued = 0.0
		_nitro_burn = _burn_len()
		_event_bottle_used = not _road_nitro.is_empty()
		nitro_started.emit()
	if _nitro_burn > 0.0 and (not can or braking or parked):
		_nitro_burn = 0.0
	if _nitro_burn > 0.0:
		nitro_on = true
		var step := minf(dt, _nitro_burn)
		_nitro_burn -= step
		nitro_charge = maxf(0.0, nitro_charge - step / (_burn_len() * n))
		if nitro_charge <= 0.0:
			_nitro_burn = 0.0
	else:
		nitro_on = false
		if _road_nitro.is_empty():
			nitro_charge = minf(1.0, nitro_charge + dt / (NITRO_REFILL * n))
		elif _event_bottle_used:
			nitro_charge = 0.0


## Park the road kit and fit the strip's one-use bottle before the car moves to staging.
func begin_event_nitro(available: bool, pull: float, top: float, burn: float) -> void:
	_road_nitro = {"owned": nitro_owned, "bottles": nitro_bottles, "charge": nitro_charge,
		"pull": nitro_accel_scale, "top": nitro_top_scale, "length": nitro_burn_s,
		"wait": nitro_wait, "queued": nitro_queued, "burn": _nitro_burn, "on": nitro_on}
	_event_bottle_used = false
	nitro_owned = available
	nitro_bottles = 1
	nitro_charge = 1.0 if available else 0.0
	nitro_accel_scale = pull
	nitro_top_scale = top
	nitro_burn_s = burn
	nitro_wait = true
	nitro_queued = 0.0
	_nitro_burn = 0.0
	nitro_on = false
	_nitro_was = nitro_hold


## True while the drag strip has the road kit on loan (begin_event_nitro until end_event_nitro).
func has_event_nitro() -> bool:
	return not _road_nitro.is_empty()


## Resume the road kit and discard any strip input, including a button still held at the exit.
func end_event_nitro() -> void:
	if _road_nitro.is_empty():
		return
	nitro_owned = _road_nitro["owned"]
	nitro_bottles = _road_nitro["bottles"]
	nitro_charge = _road_nitro["charge"]
	nitro_accel_scale = _road_nitro["pull"]
	nitro_top_scale = _road_nitro["top"]
	nitro_burn_s = _road_nitro["length"]
	nitro_wait = _road_nitro["wait"]
	nitro_queued = _road_nitro["queued"]
	_nitro_burn = _road_nitro["burn"]
	nitro_on = _road_nitro["on"]
	_nitro_was = nitro_hold
	_event_bottle_used = false
	_road_nitro.clear()


## A bottle's burn (s): the kit's, or `tune.nitro`'s shorter one.
func _burn_len() -> float:
	return TUNE_NITRO_BURN if tune.get("nitro", false) and _drag_free() else nitro_burn_s


## The burn ends now and the bottle is gone (the drag: a bottle in a low gear is wheelspin).
func nitro_cancel() -> void:
	_nitro_burn = 0.0
	nitro_charge = 0.0
	nitro_on = false


## The burn lasts `s` s more (the drag's STRZAŁ: a shot just after a perfect shift burns longer).
func nitro_extend(s: float) -> void:
	if _nitro_burn > 0.0:
		_nitro_burn = maxf(_nitro_burn, s)
		nitro_burn_s = maxf(nitro_burn_s, s)  # the charge drains on this, or the burn would cut at the old length


## N1: a tap from code (the same as a press of the button): fires a bottle as soon as it can.
func nitro_fire() -> void:
	if nitro_owned and not levelled() and not _event_bottle_used:
		nitro_queued = NITRO_KEEP


## N1: whole bottles ready to fire now (for the HUD and the checks).
func nitro_ready() -> int:
	return floori(nitro_charge * float(maxi(1, nitro_bottles)) + 0.001)


## The most the car turns (rad/s) at `v` m/s: turn_cap when slow, turn_pull / v + turn_floor
## at speed; under 2 m/s it fades out, except for a little pivot with the gas on.
## The lane assist's yaw rate (lane_assist.gd yaw_pull): Classic, going forward, not braking, not
## touching anything (the wall follow and the slips have the steering then), on a lane.
func _lane_pull(fwd: Vector3, speed: float) -> float:
	if not lane_assist or lane_dir == Vector3.ZERO or target_dir != Vector3.ZERO or braking or parked \
			or speed < 0.0 or _contact > 0.0:
		return 0.0
	return LaneAssist.yaw_pull(fwd.signed_angle_to(lane_dir, Vector3.UP), steer, speed)


## The new steering (the driving feel rethink, F 2026-12-12: "the main thing is that the new controls
## get in"): the turn at speed from TUNE_LAT with no floor (about 11 m at 50 km/h, 43 m at 100), the
## wheel quicker (TUNE_STEER) and quicker still unwinding (TUNE_UNWIND). The default; the DEV row
## „Strojenie: kierownica" Stary (`tune.turn` false) drives the old one for comparison.
const NEW_STEER := true


func new_steer() -> bool:
	return bool(tune.get("turn", NEW_STEER))


## The speed curve F chose 2026-12-13 ("Steering + 6 s speed + rivals": pull_curve.gd, the same one
## the racers drive): the default; the DEV row „Strojenie: 0-100" Stary (`tune.curve` false) drives
## the old pull (knee, fade, the engine's high share) for comparison.
const NEW_CURVE := true


func new_curve() -> bool:
	return bool(tune.get("curve", NEW_CURVE))


func max_turn(v: float, gas := 0.0) -> float:
	var w := minf(turn_cap, turn_pull / maxf(v, 0.1) + turn_floor)
	if new_steer():
		w = minf(turn_cap, turn_pull * TUNE_LAT / maxf(v, 0.1))
	var roll := clampf(v / 2.0, 0.0, 1.0)
	# GROUNDED: weight on the nose turns it in sharper, a lifted nose a little wider.
	var weight := (1.0 + LOAD_STEER * nose_load) if weighty else 1.0
	return maxf(w * roll, pivot * gas * (1.0 - roll)) * steer_gain * weight * (BUS_TURN if model in ["ogorek", "toilet_truck"] else 1.0)


## Classic (steer strip + GAS/BRAKE, the default since 2026-11-04): touching a wall with the
## gas on and the nose into it, the steering that turns the car along the wall, so a head-on
## hit slides off instead of stopping dead ("walls redirect, never stop", docs/design/
## road-objects.md section 7 item 1). Point does the same through its aim (`_step`). The side
## follows the strip once it leans past CLASSIC_WALL_LEAN, else the way the nose leans (picked
## once per touch: nose-on it would flip every frame). 0.0 when not against a wall. A car or
## tram only after CAR_PUSH_TIME of pushing, as in Point; reversing is left to the player.
func _classic_wall_steer(fwd: Vector3, speed: float, gas: float) -> float:
	if parked or braking or gas <= 0.1 or speed < -0.3 or _contact <= 0.0 or _wall_normal == Vector3.ZERO:
		return 0.0
	if _fixed_contact <= 0.0 and _car_push <= CAR_PUSH_TIME:
		return 0.0
	if fwd.dot(_wall_normal) >= -0.05:
		return 0.0
	var t := _wall_normal.cross(Vector3.UP)
	if absf(steer) > CLASSIC_WALL_LEAN:
		# The side the strip turns to: a positive steer turns towards a positive signed angle.
		_wall_side = 1.0 if signf(fwd.signed_angle_to(t, Vector3.UP)) == signf(steer) else -1.0
	elif _wall_side == 0.0:
		_wall_side = 1.0 if t.dot(fwd) >= 0.0 else -1.0
	var err := fwd.signed_angle_to(t * _wall_side, Vector3.UP)
	var rate := err * point_gain - yaw_rate * yaw_damping
	var w := clampf(rate / maxf(max_turn(absf(speed), gas), 0.05), -1.0, 1.0)
	return w if absf(w) > 0.001 else 0.0


## Pinned against a wall: turn the car out of it (towards where the player wants to go,
## or along the wall), step it 0.5 m off and send it off at walking pace. Pinned again
## within 5 s, ask the game for a free spot (`stuck`).
## Phase 0.2 (the chatter budget, chatter.gd): the car is struggling: pinned, pressing into
## something at walking pace, held against traffic, or trying near one spot for half of
## STALL_TIME. The city keeps quiet then (no shouts, no dog walkers, no crowds).
func struggling() -> bool:
	if parked:
		return false
	return _pinned > 0.0 or _car_hold > 0.0 or stalled >= STALL_TIME * 0.5 \
			or (_contact > 0.0 and _trying and absf(forward_speed) < STRUGGLE_SPEED)


## Phase 0.2: slower than this (m/s, ~11 km/h) while touching something and trying counts as struggling.
const STRUGGLE_SPEED := 3.0


func _unstick() -> void:
	_pinned = 0.0
	unsticks += 1
	# Out of everything touched while pinned (both walls of a corner).
	var n := Vector3.ZERO
	for w in _wall_normals:
		n += w
	n = n.normalized() if n.length() > 0.1 else (_wall_normal if _wall_normal != Vector3.ZERO else -_forward())
	# The way it moves: forwards, or backwards while reversing (the tail goes where you point).
	var reverse := braking and forward_speed < 0.5
	var moving := _forward() * (-1.0 if reverse else 1.0)
	var want := target_dir if target_dir != Vector3.ZERO else moving
	var t := n.cross(Vector3.UP).normalized()
	var best := n
	var best_score := -INF
	for c: Vector3 in [n, (n + t).normalized(), (n - t).normalized(), t, -t]:
		# Only ways out: none may lead into a wall it is touching (in a corner, along one
		# wall is into the other).
		var blocked := false
		for w in _wall_normals:
			if c.dot(w) < -0.1:
				blocked = true
		if blocked:
			continue
		# Only headings the car fits in there (a 4 m car turned across a 3 m gap sits half in the
		# walls, and driving on from that pose pushed it out through one: check_stuck_offer's pen).
		if not _fits(n * 0.5, -c if reverse else c):
			continue
		var score := c.dot(want) + 0.1 * c.dot(moving)
		if score > best_score:
			best_score = score
			best = c
	global_position += n * 0.5
	var face := -best if reverse else best
	if best_score == -INF:
		# No way out it fits: keep the heading and ease off the wall.
		face = _forward()
		best = n * 0.5
	rotation.y = atan2(-face.x, -face.z)
	vel = best * 3.0
	forward_speed = vel.dot(_forward())
	steer_now = 0.0
	print("car: pinned %.1f s, turned out of the wall at %.0f, %.0f (heading %03.0f°)" % [UNSTICK_TIME,
			global_position.x, global_position.z, fposmod(rad_to_deg(atan2(face.x, -face.z)), 360.0)])
	# Turned out from between cars (nothing fixed): never sent to a free spot for it.
	if _fixed_contact <= 0.0:
		return
	if _clock - _last_unstick < 5.0:
		stuck.emit()
	_last_unstick = _clock


## Would the car, moved by `step` and facing `face`, sit clear of what it collides with (under
## 0.15 m into it)? For the unstick's choice of heading.
func _fits(step: Vector3, face: Vector3) -> bool:
	var xf := Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.z)), global_position + step)
	var hit := KinematicCollision3D.new()
	return not test_move(xf, Vector3.ZERO, hit, 0.001, true) or hit.get_depth() <= 0.15


## The driving-feel loop: every touch this step is at one front corner (Godot reports the car's
## own corner) and the way on is open within SLIP_REACH to the other side (`test_move` from the
## side-stepped spot, the smallest step that clears): step the car sideways that way (at most
## SLIP_RATE m/s) and say so; the caller keeps its speed. A touch along the flank, both corners
## at once, a face met at an angle (the glancing hit turns along it) or no way past don't slip.
func _corner_slip(speed: float, dt: float, hits: int) -> bool:
	_slip_keep = SLIP_KEEP
	_slip_share = 0.0
	_clip_new = false
	_past = Vector3.ZERO
	if speed < 1.0 or parked:
		return false
	var f := _forward()
	var right := f.cross(Vector3.UP)
	var pose := global_transform
	var half := Vector2(0.9, 2.0)  # the collision box's half width and half length
	var side := 0.0
	var reach := SLIP_REACH
	var wide := false
	var rub := 0.0
	var narrow := collide == CollideRules.MID2 and _slide_hits[0].get_collider() is StaticBody3D \
			and not _slide_hits[0].get_collider() is AnimatableBody3D
	var on := Vector2i(_slide_hits[0].get_collider_id(), _slide_hits[0].get_collider_shape_index())
	if not narrow or _contact <= 0.0 or on != _clip_on:
		_clip(0.0)
	for k in hits:
		if _clip_side != 0.0:
			side = _clip_side
			break
		var hit := _slide_hits[k]
		var rel := hit.get_position() - pose.origin
		if rel.dot(f) < half.y - 0.8:
			return false
		var lat := rel.dot(right)
		var n := hit.get_normal()
		# Met nose on (within ~37°): a wall met at an angle is the glancing hit's to turn along.
		if Vector2(n.x, n.z).normalized().dot(Vector2(f.x, f.z)) > -0.8:
			# PT-18 (2026-12-13): the same front corner rubbing along a rail while it meets the
			# next piece's end, a step inward, nose on: the rub alone must not stop the slip off
			# that end, or the car stops dead on it (12 to 1 m/s in a frame on Solec's ramp at
			# 12 m/s, the 6 s curve's speed there). Only a corner's rub; the slip is still away
			# from it and needs a nose-on touch on the same side.
			if absf(lat) < half.x - SLIP_REACH or (rub != 0.0 and rub != -signf(lat)):
				return false
			rub = -signf(lat)
			continue
		if absf(lat) < half.x - SLIP_REACH:
			# PT-44: further in than a corner: only a fixed thing's end, by up to SLIP_WIDE.
			var other := hit.get_collider()
			if not other is StaticBody3D or other is AnimatableBody3D:
				return false
			# (The touch is reported on the car's nose, not at the thing's edge, so either way may
			# be the shorter: both are tried, the nearer clear one first.)
			wide = true
			continue
		var s := -signf(lat)
		if side != 0.0 and s != side:
			return false
		side = s
	if rub != 0.0:
		if side == 0.0 and not wide:
			return false
		if side != 0.0 and side != rub:
			return false
	if wide:
		reach = SLIP_WIDE
		if side == 0.0:
			side = 1.0 if rub == 0.0 else rub
	if side == 0.0:
		return false
	if narrow and rub == 0.0:
		reach = SLIP_WIDE
	var motion := f * 0.6
	var need := 0.15
	while need < reach + 0.149:
		var step := minf(need, reach)
		for i in (2 if wide else 1):
			var away := right * (side if i == 0 else -side)
			if not test_move(pose.translated(away * step), motion):
				if narrow and rub == 0.0 and (_contact <= 0.0 or on != _clip_on):
					_clip_on = on
					_slip_share = CollideRules.clip_share(step, speed)
					# (An end, not the line's long face met at an angle: past it the way on is open.)
					if _slip_share >= 1.0 and StringName(_slide_hits[0].get_collider().get_meta(&"solid", &"")) in CollideRules.LINES \
							and not test_move(pose.translated(away * step), f * 2.0):
						_slip_share = CollideRules.LINE_END
					if _slip_share >= 1.0:
						_slip_share = 0.0
						_past = away  # too square to slip past: `_wall_answer` springs back and turns this way
						return false
					_clip_new = true
					_clip(signf(away.dot(right)))
					_slip_keep = lerpf(SLIP_KEEP, CollideRules.CLIP_KEEP, _slip_share)
					_hit_turn = f.signed_angle_to(away, Vector3.UP) / (PI * 0.5) * CollideRules.CLIP_TURN * _slip_share
				move_and_collide(away * minf(step, SLIP_RATE * dt))
				return true
		need += 0.15
	_clip(0.0)
	return false


func _forward() -> Vector3:
	var f := -global_transform.basis.z
	f.y = 0.0
	return f.normalized()


func set_dashboard_boar(on: bool) -> void:
	dashboard_boar = on


## The body's node (it leans and dips on its springs): eye_view.gd seats the driver's view in it.
func inside() -> Node3D:
	return _body


## The driver's view draws its own cabin and bonnet (cabin.gd): the body then only throws its shadow.
func hide_body(on: bool) -> void:
	_body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _make_body() -> Node3D:
	# A small retro hatchback with twin racing stripes. The front is -Z. Loop 2b: one mesh
	# with vertex colours (one draw call; it was 14 boxes, 14 materials) and each lamp pair
	# one more (their glow). The look loop (2026-10-28): the body is drawn with the actors'
	# material (actor.gdshader, no new shader) as its hero part: at night the paint and the
	# stripes light from within (HERO_PAINT, HERO_STRIPE), so the car is never darker than
	# the road; the stripes are a game pixel wider (0.18 -> 0.3 m) and the tail lamps wrap
	# over the rear deck, so the camera above sees them. Loop 2c (car models): the shape
	# comes from models.gd (player_meshes(): a lofted body with a sloped bonnet and
	# windscreen, a glasshouse narrower at the roof, side windows with pillars, eight-sided
	# wheels in dark arches with light hub caps, black bumpers, a roof spoiler, round head
	# lamps), the stripes running over the nose, bonnet, roof and tailgate; still 3 meshes.
	# The garage loop: the paint and the stripes are the car's (`set_paint`).
	var root := Node3D.new()
	var meshes := Models.player_meshes(Models.fin(paint, Models.HERO, paint_glow),
			Models.fin(stripe, Models.HERO, stripe_glow), _kind(), wing, Models.rich_road, roof)
	_part(root, meshes[0], Models.material(), true)
	_body_mesh = root.get_child(0) as MeshInstance3D
	var lamp := StandardMaterial3D.new()
	lamp.albedo_color = Color("#fff3c4")
	lamp.roughness = 0.8
	lamp.emission_enabled = true
	lamp.emission = Color("#fff8dc")
	lamp.emission_energy_multiplier = 0.0
	_headlights.append(lamp)
	_part(root, meshes[1], lamp, false)
	var tail := StandardMaterial3D.new()
	tail.albedo_color = Color("#b3241f")
	tail.roughness = 0.8
	tail.emission_enabled = true
	tail.emission = Color("#ff2a1c")
	tail.emission_energy_multiplier = 0.0
	_tails.append(tail)
	_part(root, meshes[2], tail, false)
	_fit_spoiler(root)
	return root


## The TT's active spoiler on (or off) the body `root` (child 3, after the body and the lamps).
func _fit_spoiler(root: Node3D) -> void:
	if model == "tt":
		if _spoiler == null:
			_spoiler = MeshInstance3D.new()
			_spoiler.name = "Spoiler"
			_spoiler.material_override = Models.material()
			root.add_child(_spoiler)
		_spoiler.mesh = Models.tt_spoiler(Models.fin(paint, Models.HERO, paint_glow))
	elif _spoiler != null:
		_spoiler.queue_free()
		_spoiler = null


## The garage loop: a new paint job. The body's one mesh is made again once with the new vertex
## colours (the same shared material, so no new draw call or shader); the lamps stay.
func set_paint(body: Color, stripes: Color, body_glow := HERO_PAINT, stripes_glow := HERO_STRIPE) -> void:
	paint = body
	stripe = stripes
	paint_glow = body_glow
	stripe_glow = stripes_glow
	if _body_mesh != null:
		_body_mesh.mesh = Models.player_meshes(Models.fin(paint, Models.HERO, paint_glow),
				Models.fin(stripe, Models.HERO, stripe_glow), _kind(), wing, Models.rich_road, roof)[0]
		if _body != null:
			_fit_spoiler(_body)
			_fit_film()


## G13b: two flames out of the tail, orange fading to a transparent blue-white tip, drawn like the
## beams (unshaded, see-through). The car's tail is +Z; the flames are 3 m long at scale 1.
func _make_flame() -> Node3D:
	var root := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := [Vector3(-0.24, 0.0, 0.0), Vector3(0.0, 0.22, 0.0), Vector3(0.24, 0.0, 0.0), Vector3(0.0, -0.22, 0.0)]
	for x in [-0.45, 0.45]:
		var base := Vector3(x, 0.42, 2.0)
		var tip := base + Vector3(0.0, 0.05, 3.0)
		for k in 4:
			st.set_color(Color(1.0, 0.62, 0.15, 0.95))
			st.add_vertex(base + ring[k])
			st.set_color(Color(1.0, 0.62, 0.15, 0.95))
			st.add_vertex(base + ring[(k + 1) % 4])
			st.set_color(Color(0.55, 0.8, 1.0, 0.0))
			st.add_vertex(tip)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.render_priority = 1
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.visible = false
	return root


## Light thrown on the road ahead while flashing: two pale fans, drawn after the
## post-process pass (see heli.gd) like every see-through surface.
func _make_beams() -> Node3D:
	var root := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-0.58, 0.58]:
		var tip := Vector3(x, 0.12, -2.1)
		st.set_color(Color(1, 0.97, 0.8, 0.75))
		st.add_vertex(tip)
		st.set_color(Color(1, 0.97, 0.8, 0.0))
		st.add_vertex(Vector3(x + 1.3, 0.12, -9.5))
		st.set_color(Color(1, 0.97, 0.8, 0.0))
		st.add_vertex(Vector3(x - 1.3, 0.12, -9.5))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.render_priority = 1
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.visible = false
	return root


## One part of the body: a mesh with its material (loop 2b: the body casts the sun's shadow,
## the lamps don't).
func _part(parent: Node3D, mesh: ArrayMesh, mat: Material, shadows: bool) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
