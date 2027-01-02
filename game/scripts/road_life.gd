extends Node
## Road life (F, 2026-11-23: "оживити дороги"; plan https://claude.ai/artifact/SrDXMWUXdudeWwfqSXg6wB,
## docs/design/road-life.md): the moving things on the roads that the player meets, beside the
## standing scenes (crash_scenes.gd: the fender bender and the taxi check).
##
## **The ambulance on a call (karetka na sygnale).** Every FIRST, then GAP seconds, with nothing
## hushing it (`hushed`: a race, a police chase or pull-over, the first minutes' guide, the
## helicopter), an ambulance comes up behind the player's car on the road they drive, AHEAD m back
## and out of sight, its blue lamps going and its own yelp (sfx.gd `ambulance_siren`, not the
## police's two tones), racing to a hospital (rescue_places.gd, the rescues' own) by the racers'
## driver (traffic.gd `race_to`: through reds with care, round slower cars; the traffic ahead pulls
## over for it as for any light bar, `_give_way_to_sirens`). It is the police pool's shape 2
## (police.gd `ambulance_car`, role "ambulance": +0 draw calls, a bump is never an offence).
## KEBAB FM's host reads it out (`radio_host` "ambulance").
##
## The player's part (road_rules.gd, F's choice "−10, але чесно"): in its way, a toast says
## KARETKA Z TYŁU; letting it pass gives +3 respect (KORYTARZ ŻYCIA!) and a paramedic's thanks;
## driving on in its way for 4 s on a road with room to pull aside costs 3; hitting it costs 10,
## only when it was the player's fault and never below the ladder rung reached, with a shout from
## the paramedic and the radio. Once each per ambulance.
##
## **The fire engine on a call (stage 3, F 2026-11-23 "мені всі ідеї подобаються").** FIRE_SHARE of
## the runs are a fire engine instead (the BUS pool's models.gd BUS_FIRE, traffic.gd
## `add_fire_engine`: +0 draw calls), a little slower (FIRE_TOP), with its own slow wail (sfx.gd
## `ambulance_siren(at, true)`), racing to a fire: a
## graph node FIRE_RUN m ahead the way the player drives. The same rules and respect as the
## ambulance, a firefighter's lines; a bump comes by traffic.gd `bumped_siren`. Done, it switches
## its lights off and joins the traffic until the band lets it go out of sight.
##
## **"Zielone!"** The player's car stands at a light that went green GREEN_WAIT s ago with a car
## behind it: that car honks and its driver shouts (dialogue.json `road_life`
## "green"); at most once every HONK_GAP s.
##
## **The Elka (2026-11-26).** traffic.gd dresses a few of the band's cars as a driving school's
## Elka (ELKA_CHANCE, the L box on the roof: models.gd `_dress`, +0 draw calls), slow and careful.
## Tailing one for ELKA_TAIL s, its instructor or learner speaks up (`road_life` "elka_*"); the
## player's horn behind one (`honk`) gets the instructor's look.
## **It stalls at a green** (docs/design/eventful-drives.md, step 4): on the beat of the small moments an Elka
## is put, out of view, first at a red light on the player's way. When the light is green and the player sees
## it, it hops STALL_HOPS times on its hazards and stalls again, then pulls away. The horn costs one more hop.
##
## **The wedding convoy (orszak weselny, 2026-11-26).** Now and then by day (WED_HOURS) WED_CARS
## cars with white ribbons and a bouquet on the bonnet (traffic.gd `add_car`, DRESS_WEDDING: the
## CAR MultiMesh) drive in a column a little slower than the town, ahead of the player the way they
## drive, to a far junction (their church; one bounded route shared by the column), never through
## a red. Near the player they honk all the way (sfx.gd horns, WED_HONK) and shout "Gorzko!"; the
## player's horn by them makes them a wedding guest once a convoy (+WED_GUEST_GAIN respect).
##
## **Pościg** (street_pursuit.gd, 2026-12-24): a share of the emergency runs is the police after
## someone else, in the same slot, so never beside an ambulance, a fire engine or the wedding.
##
## **Roof cargo** (roof_cargo.gd, 2027-01-01): a car with something odd on its roof, when the street has been quiet.
##
## The emergency vehicles use the police MultiMesh. The work is a tick at TICK (4 Hz)
## and one shortest-path table per hospital, made the first
## time that hospital is wanted and kept.

const Exposure := preload("res://scripts/street_exposure.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Messages := preload("res://scripts/messages.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Pursuit := preload("res://scripts/street_pursuit.gd")
const BoarCrossing := preload("res://scripts/boar_crossing.gd")
const Motorcade := preload("res://scripts/motorcade.gd")
const Pacer := preload("res://scripts/pacer.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")

## Park both new moments, including their DEV starts, with one switch.
const CROSSING_AND_COLUMN := true
## The column by itself, off until it reads from behind the car: it queued behind a bus and one car of the five was
## seen (31 Dec). `--motorcade=now` still sends it, without its blue bars: they need a change of actor.gdshader,
## which every car shares, so that waits for the column too.
const COLUMN_COMES := false
static var BOAR_REST := Pacer.num("street_moments", "boar_rest")
static var BOAR_TRY := Pacer.span("street_moments", "boar_try")
static var BOAR_DUSK := Pacer.num("street_moments", "boar_dusk")
static var COLUMN_REST := Pacer.num("street_moments", "motorcade_rest")

const TICK := 0.25
## The big moments' kinds: the memory's (road_rules.gd Recency) and the exposure report's.
const AMBULANCE := &"ambulance_run"
const FIRE := &"fire_run"
const WEDDING := &"wedding"
## Seconds to the first ambulance, and from one leaving to the next.
const FIRST := Vector2(90.0, 180.0)
const GAP := Vector2(150.0, 280.0)
## Where it starts: this many metres back along the player's road (out of sight).
const AHEAD := Vector2(110.0, 170.0)
## Its pace: top speed (m/s, ~72 km/h; RACE_CLASS_TOP caps it by road), pull and corner grip.
const TOP := 20.0
const ACCEL := 3.2
const LAT := 6.0
## A hospital it heads to is at least this far (m) from where it starts, by road.
const MIN_RUN := 500.0
## Its way goes on along the player's road this far past them (m), or it would turn off behind their back.
const PAST := 120.0
## It leaves: at the hospital (or REACHED m from it), after LIFE s, or FAR m from the player out of
## sight; after arriving in view it drives on, lights off, until out of sight (at most LINGER s).
const REACHED := 25.0
const LIFE := 150.0
const FAR := 520.0
const LINGER := 40.0
## The "behind you" toast: an emergency vehicle in the player's way within BEHIND_TOAST m.
const BEHIND_TOAST := 70.0
## The honk at a green: at most once every HONK_GAP s, and only HONK_CHANCE of the times it could.
const HONK_GAP := 120.0
const HONK_CHANCE := 0.6
const LINES := "road_life"
const RADIO_GROUP := "radio_host"
const MEDIC := Color("#ffd23f")
## Stage 3: the share of runs that are a fire engine, its racer stats, how far its fire is (straight
## line, m), the search bound of its one route (m), and its crew's bubble colour.
const FIRE_SHARE := 0.35
const FIRE_TOP := 16.5
const FIRE_ACCEL := 2.4
const FIRE_RUN := Vector2(500.0, 1100.0)
const FIRE_ROUTE := 2600.0
const FIREMAN := Color("#ff7a3d")
## The Elka: how near ahead (m) and how long (s) the player tails one before a line, the side room
## (m) of "behind it", the least gap between its lines (s), the horn's reach (m), its bubble colour.
const ELKA_NEAR := 18.0
const ELKA_TAIL := 3.0
const ELKA_SIDE := 1.8
const ELKA_GAP := 35.0
const ELKA_HONK := 25.0
const ELKA_BUBBLE := Color("#5b9bf0")
## The stall: seconds between two looks for a light, when the player gets there (s), the Elka's middle before
## the stop line and the free lane it needs behind and before it (m), how near the player must be to see it
## (m), its hops, the seconds from one to the next and of one hop, the hop's speed (m/s), and how long it may
## wait for the player, and how far he may have come away from it again (m), before it is let go. `STALL_ON` false: no Elka stalls but --elka=stall's.
const STALL := &"elka_stall"
const STALL_ON := true
const STALL_LOOK := 3.0
const STALL_ARRIVAL := Vector2(5.0, 14.0)
const STALL_LINE := 6.0
const STALL_ROOM := Vector2(8.0, 7.0)
const STALL_NEAR := 50.0
const STALL_HOPS := 3
const STALL_BEAT := 1.5
const STALL_HOP := 0.5
const STALL_KICK := 2.4
const STALL_LIFE := 70.0
const STALL_PASSED := 30.0
## The wedding convoy: seconds to the first and between them, its hours, its cars, their spacing (m),
## where it starts ahead of the player (m along their road), how far its church is (m, straight;
## reached by road within WED_ROUTE m), its pace (× the road's speed), its longest run (s), where
## its horns are heard (m), the gap between honks (s), its shouts at most and their gap (s), the
## guest's reach (m) and respect, and its bubble colour.
const WED_FIRST := Vector2(200.0, 420.0)
const WED_GAP := Vector2(480.0, 900.0)
const WED_HOURS := Vector2(12.0, 21.0)
const WED_CARS := 4
const WED_SPACING := 10.0
const WED_AHEAD := Vector2(110.0, 160.0)
const WED_RUN := Vector2(600.0, 1200.0)
const WED_ROUTE := 2800.0
const WED_PACE := 0.8
const WED_LIFE := 220.0
const WED_HEAR := 45.0
const WED_HONK := Vector2(0.5, 1.6)
const WED_SHOUTS := 3
const WED_SHOUT_GAP := 3.5
const WED_GUEST_NEAR := 30.0
const WED_GUEST_GAIN := 1
const WED_BUBBLE := Color("#f29bb8")
const WED_LEADER_PAINTS := ["#f4f4f0", "#1c1d20"]

## Set by `install` (game_ctx.gd).
var traffic: Node3D
var graph: LaneGraph
var police: Node
var dialogue: Node
var radio: Node
var hud: Node
var wallet: Node
var sfx: Node
var car: Node3D
## [position, km/h, flying, forward m/s] of the player's vehicle.
var vehicle: Callable
## The hospitals (rescue_places.gd `hospitals`: {pos, ...}).
var hospitals: Array = []
## True while no ambulance may start (main.gd: a race, a chase, the guide).
var hushed: Callable
## The hour of the local clock (game_ctx.gd `hour`, 0-24; empty: noon).
var hour: Callable
var log_on := false
## The ambulance on or off (--ambulance=0), the honk on or off.
var ambulance_on := true
var honk_on := true
## The wedding convoys on or off (--wedding=0), the Elkas' lines on or off.
var wedding_on := true
var elka_on := true
## The wedding convoy now ({} = none), the seconds to the next; this session's convoys, guests,
## honks, shouts and Elka lines (the checks, the log).
var convoy := {}
var wed_wait := 0.0
var convoys := 0
var guests := 0
var wed_honks := 0
var wed_shouts := 0
var elka_lines := 0
var _elka_t := 0.0
var _elka_wait := 0.0
var _elka_turn := 0
var _elka_honk_at := -INF
var _elka_encounters := {}
## The Elka that stalls: {d, generation, controller, group, age, t (-1: not yet), hops, left, honked, near}, {}: none.
var stall := {}
var stalls := 0
var stall_on := STALL_ON
var _stall_wait := 20.0
## (at, from): a driver at `from` sees the ground point `at` past the roofs (pavement_scenes.gd `sees`); empty: yes.
var sees := Callable()
## --elka=stall: one at the next light on the way, whatever its colour, in view or not.
var _stall_now := false
var _elka_encounter_serial := 0
var _wed_now := false

## Seconds to the next ambulance; the run now ({} = none).
var wait := 0.0
var run := {}
## The police after someone else, and its share of the emergency runs now (a check sets 0 or 1).
var pursuit := Pursuit.new(self)
var crossing := BoarCrossing.new(self)
var motorcade := Motorcade.new(self)
## roof_cargo.gd, loaded in `setup`: nothing asks for it before the first drive.
var roof: RefCounted
var roof_flag := ""
var _roof_on := true
## kamikaze_taxi.gd, loaded in `setup` too.
var kamikaze: RefCounted
var kamikaze_flag := ""
var _kamikaze_on := true
## Whether the player just drives about: no job, order, mission or chase (daring.gd's rule, set as it is made). Unset: yes.
var free_drive: Callable
var _boar_now := false
var _column_now := false
var _column_loop := false
var _boar_next := INF
var _forced_try := 0.0
var _street_ready: Callable
var _look: Callable
var _map_data := {}
var pursuit_share := Pursuit.SHARE
## --pursuit=now: one from close behind, 2 s in; --pursuit=loop: one after another.
var _pursuit_now := false
var _pursuit_loop := false
## This session: ambulances sent, let through, blocked, hit at fault, honks at a green.
var sent := 0
var thanked := 0
var blocked := 0
var hits := 0
var honks := 0
var fires := 0
## The fire engines' share now (a check sets 0 or 1).
var fire_share := FIRE_SHARE
## The last ambulance reached its hospital (the check).
var reached := false
var spent_usec := 0
var _rng := RandomNumberGenerator.new()
var _t := 0.0
## The other owners' `moment_status` (road_rules.gd `introduce`): the beat of the street's moments.
var peers: Array[Callable] = []
var _sample_seed := -1
var _recency := Rules.Recency.new()
var _prepared_near := {}
var _prepared_kind := ""
var _clock := 0.0
## Hospital graph node -> distances_to it (made once each).
var _routes := {}
var _green_t := 0.0
var _honk_wait := 0.0
## --ambulance=now: one comes up close behind soon after the start.
var _test_now := false


## A road life installed from the ctx, quiet while `hush` says so, added under `parent` and set up;
## or null (freed, so a --no-police run leaks no node at exit) when there is no traffic or police.
static func make(ctx, parent: Node, hush: Callable, driver_sees := Callable(), pursuit_seen := Callable()) -> Node:
	var life: Node = (load("res://scripts/road_life.gd") as GDScript).new()
	if not life.install(ctx):
		life.free()
		return null
	life.name = "RoadLife"
	life.hushed = hush
	life.sees = driver_sees
	life.pursuit.seen = pursuit_seen
	parent.add_child(life)
	life.setup()
	return life


## Copies what it needs from the ctx; false when there is no traffic or police (nothing to drive).
func install(ctx) -> bool:
	traffic = ctx.traffic
	police = ctx.police
	if traffic == null or police == null:
		return false
	graph = ctx.graph
	graph.streets_changed.connect(func() -> void: _routes.clear())
	dialogue = ctx.dialogue
	radio = ctx.radio
	hud = ctx.hud
	wallet = ctx.wallet
	sfx = ctx.sfx
	car = ctx.car
	vehicle = ctx.vehicle
	hour = ctx.hour
	crossing.on = CROSSING_AND_COLUMN
	motorcade.on = CROSSING_AND_COLUMN and COLUMN_COMES
	_map_data = ctx.data
	if ctx.jobs != null:
		motorcade.stands = ctx.jobs.stand_points()
		_street_ready = ctx.jobs.free_now
	if ctx.tod != null:
		_look = ctx.tod.look_mode
	if ctx.missions != null:
		hospitals = ctx.missions.places.hospitals
	# Its test flags (dev_flags.gd): off in a test run unless asked for, as the crash scenes.
	var rescue: Node = ctx.missions
	if rescue != null:
		var may_start := _street_ready
		_street_ready = func() -> bool:
			return not rescue.has_target() and (not may_start.is_valid() or bool(may_start.call()))
	var f = ctx.flags
	if f != null:
		_sample_seed = f.street_seed
		log_on = f.road_log
		_test_now = f.ambulance_flag == "now" or f.ambulance_flag == "fire"
		if f.ambulance_flag == "fire":
			fire_share = 1.0
		ambulance_on = f.ambulance_flag != "0" and (f._crash_auto or f.ambulance_flag != "")
		honk_on = f._crash_auto or f.ambulance_flag != ""
		pursuit.on = f.pursuit_flag in ["on", "now"] or (f._crash_auto and Pursuit.ON and f.pursuit_flag != "0")
		_pursuit_loop = f.pursuit_flag == "loop"
		_pursuit_now = _pursuit_loop or f.pursuit_flag == "now"
		_boar_now = CROSSING_AND_COLUMN and f.boar_crossing_flag == "now"
		_column_loop = CROSSING_AND_COLUMN and f.motorcade_flag == "loop"
		_column_now = _column_loop or (CROSSING_AND_COLUMN and f.motorcade_flag == "now")
		crossing.on = CROSSING_AND_COLUMN and (_boar_now or (f._crash_auto and f.boar_crossing_flag.is_empty()))
		motorcade.on = CROSSING_AND_COLUMN and (_column_now or (COLUMN_COMES and f._crash_auto and f.motorcade_flag != "0"))
		wedding_on = f.wedding_flag != "0" and (f._crash_auto or f.wedding_flag != "")
		_wed_now = f.wedding_flag == "now"
		elka_on = f._crash_auto or f.elka_flag > 0.0 or f.elka_stall
		_stall_now = f.elka_stall
		roof_flag = f.roof_flag
		_roof_on = roof_flag != "0" and (f._crash_auto or roof_flag != "")
		kamikaze_flag = f.kamikaze_flag
		_kamikaze_on = kamikaze_flag != "0" and (f._crash_auto or kamikaze_flag != "")
	return true


func setup(seed_value := -1) -> void:
	if seed_value < 0 and _sample_seed >= 0:
		seed_value = _sample_seed + 211
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	wait = _rng.randf_range(FIRST.x, FIRST.y)
	_recency.vary(posmod(_rng.state, 1000) / 999.0)
	_honk_wait = 30.0
	wed_wait = _rng.randf_range(WED_FIRST.x, WED_FIRST.y)
	if _roof_on:
		roof = (load("res://scripts/roof_cargo.gd") as GDScript).new(self)
		roof.forced = "" if roof_flag == "on" else roof_flag
		if traffic.has_signal("bumped_driver"):
			traffic.bumped_driver.connect(roof.bumped)
	if _kamikaze_on:
		kamikaze = (load("res://scripts/kamikaze_taxi.gd") as GDScript).new(self)
		kamikaze.forced = "" if kamikaze_flag == "on" else kamikaze_flag
	if crossing.on:
		crossing.setup(traffic.get_world_3d(), _map_data)
		_boar_next = _next_boar_try()
	_map_data = {}
	if traffic.has_signal("bumped_police"):
		traffic.bumped_police.connect(_on_bumped)
	if traffic.has_signal("bumped_siren"):
		traffic.bumped_siren.connect(_on_bumped)
	if _test_now:
		get_tree().create_timer(2.0).timeout.connect(func() -> void: send(true))
	if _wed_now:
		get_tree().create_timer(2.0).timeout.connect(func() -> void: send_convoy(true))
	_log("first ambulance in %.0f s (%d hospitals)" % [wait, hospitals.size()])


func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	if crossing.active():
		crossing.frame(dt)
	elif crossing.leaving():
		crossing.run_off(dt)
	if roof != null:
		roof.frame()
	_t += dt
	if _t >= TICK:
		step(_t)
		_t = 0.0
	spent_usec += Time.get_ticks_usec() - t0


func _exit_tree() -> void:
	if crossing.active() and is_instance_valid(traffic):
		crossing.end()
	crossing.dispose()
	if roof != null:
		roof.dispose()
	if motorcade.active() and is_instance_valid(traffic):
		motorcade.end()
	if log_on:
		_log("end (%d sent, %d of them fire engines, %d let through, %d blocked, %d hit, %d honks; %d convoys, %d guests, %d Elka lines, %d pursuits, %d roof loads, %d of them seen, %d kamikaze taxis)" % [
				sent, fires, thanked, blocked, hits, honks, convoys, guests, elka_lines, pursuit.sent,
				roof.sent if roof != null else 0, roof.seen if roof != null else 0, kamikaze.acted if kamikaze != null else 0])


## One tick, `dt` seconds after the last.
func step(dt: float) -> void:
	_clock += dt
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false, 0.0]
	_recency.advance(dt, not bool(v[2]) and float(v[1]) > Rules.PACING_SPEED * 3.6)
	if _big_out() and _quiet():
		_leave_unseen()
	if crossing.active():
		crossing.step(dt, v)
	if motorcade.active():
		motorcade.step(dt, v)
	if (ambulance_on or pursuit.on or motorcade.on) and run.is_empty() and pursuit.out.is_empty() and not motorcade.active():
		wait -= dt
	if not run.is_empty():
		if _recency.needs_observation():
			_observe_run(dt, v)
		_follow(dt, v)
	if not pursuit.out.is_empty():
		_pursuit_step(dt, v)
	if wedding_on:
		if convoy.is_empty():
			wed_wait -= dt
		else:
			_convoy_step(dt, v)
	if roof != null:
		roof.step(dt, v)
	if kamikaze != null:
		kamikaze.step(dt, v)
	if not _big_out() and stall.is_empty() and not waits():
		if _boar_now or _column_now:
			_stage_now(v)
		elif _pursuit_now and not _quiet() and not _peer_active():
			if pursuit.send(true):
				_pursuit_now = _pursuit_loop
		else:
			_schedule(v)
	if honk_on:
		_green_step(dt, v)
	if elka_on:
		_elka_step(dt, v)
		_stall_step(dt, v)


func moment_status() -> Dictionary:
	return _recency.status(crossing.active() or motorcade.active() or not convoy.is_empty() or pursuit.running() \
			or not (run.is_empty() or bool(run["done"])),
			(not stall.is_empty() and float(stall["t"]) >= 0.0), _prepared_near,
			waits())


## The load on a roof or the taxi is on its way to the player.
func waits() -> bool:
	return (roof != null and roof.waiting()) or (kamikaze != null and kamikaze.waiting())


## A roof load was seen or a taxi acted. Publish it for peers and restart the roof's quiet time.
func met_small(kind: StringName, at: Vector3) -> void:
	_recency.credit(kind, Vector2(at.x, at.z), false)
	if roof != null:
		roof.met()


## A big moment of this owner's has its cars on the street.
func _big_out() -> bool:
	return crossing.active() or motorcade.active() or not (run.is_empty() and convoy.is_empty() and pursuit.out.is_empty())


func _peer_active() -> bool:
	for other: Dictionary in Rules.ask(peers):
		if bool(other["major_active"]) or not other["prepared_near"].is_empty():
			return true
	return false


func _quiet() -> bool:
	return hushed.is_valid() and bool(hushed.call())


## These two moments also keep clear of active drives and rescue targets through the activity kit.
func _quiet_new(v: Array) -> bool:
	return bool(v[2]) or _quiet() or (_street_ready.is_valid() and not bool(_street_ready.call()))


func _stage_now(v: Array) -> void:
	if _clock < _forced_try or _quiet_new(v) or _peer_active():
		return
	_forced_try = _clock + 1.0
	if _boar_now and crossing.send(v, true, []):
		_boar_now = false
	elif _column_now and motorcade.send(v, true):
		_column_now = _column_loop


func _next_boar_try() -> float:
	var dusk := _look.is_valid() and int(_look.call()) == TimeOfDay.DUSK
	return _clock + _rng.randf_range(BOAR_TRY.x, BOAR_TRY.y) * (BOAR_DUSK if dusk else 1.0)


func _rest_crossing() -> void:
	crossing.ready_at = _clock + BOAR_REST
	_boar_next = crossing.ready_at


func _rest_motorcade() -> void:
	motorcade.ready_at = _clock + (5.0 if _column_loop else COLUMN_REST)
	wait = _rng.randf_range(GAP.x, GAP.y)


## A race, a chase, the first lesson or a story scene began: what the player can't see is over.
func _leave_unseen() -> void:
	if not run.is_empty():
		var d: Traffic.Driver = run["d"]
		if not d.active or not traffic.on_screen(d.pos, d.size.y):
			_end("quiet")
	if not pursuit.out.is_empty() and not pursuit.in_view():
		pursuit.end("quiet")
		wait = _rng.randf_range(GAP.x, GAP.y)
	if not convoy.is_empty():
		for d: Traffic.Driver in convoy["cars"]:
			if d.active and traffic.on_screen(d.pos, d.size.y):
				return
		_end_convoy("quiet")


func _schedule(v: Array) -> void:
	var kind := _prepared_kind
	if kind.is_empty():
		if crossing.on and _clock >= _boar_next and float(v[1]) >= 12.0:
			kind = "boars"
		elif (ambulance_on or pursuit.on or motorcade.on) and wait <= 0.0:
			kind = "emergency"
		elif wedding_on and wed_wait <= 0.0:
			kind = "wedding"
		else:
			return
	if not _can_prepare(kind, v):
		_defer(kind, 5.0 if kind == "emergency" else 20.0)
		return
	var others := Rules.ask(peers)
	if _prepared_near.is_empty():
		if not Rules.room_for(true, _recency, others):
			_defer(kind, RouteAhead.RETRY_SECONDS)
			return
		var road := _player_road()
		if road.is_empty():
			_defer(kind, RouteAhead.RETRY_SECONDS)
			return
		var p: Vector3 = v[0]
		_prepared_near = Rules.prepare_site("road_life/" + kind, road["e"], Vector2(p.x, p.z), _clock)
		_prepared_kind = kind
		return
	var allowed := Rules.may_activate(_prepared_near, _recency, others)
	_prepared_near = {}
	_prepared_kind = ""
	if allowed:
		match kind:
			"emergency":
				if _send_emergency(v):
					return
			"boars":
				_boar_next = _next_boar_try()
				if crossing.send(v, false, others):
					return
			"wedding":
				if send_convoy(false):
					return
	if allowed:
		Exposure.no_room(&"road_life", StringName(kind))
	_defer(kind, RouteAhead.RETRY_SECONDS)


func _can_prepare(kind: String, v: Array) -> bool:
	if bool(v[2]) or _quiet():
		return false
	if kind == "emergency":
		return (ambulance_on and (_recency.rested(FIRE) or _recency.rested(AMBULANCE))) \
				or _pursuit_rested() or _column_rested(v)
	if kind == "boars":
		return crossing.rested() and _recency.rested(BoarCrossing.KIND) and not _quiet_new(v)
	if kind == "wedding":
		if not _recency.rested(WEDDING):
			return false
		var h := float(hour.call()) if hour.is_valid() else 12.0
		return h >= WED_HOURS.x and h < WED_HOURS.y
	return true


func _pursuit_rested() -> bool:
	return pursuit.on and _recency.rested(Pursuit.KIND)


## The emergency slot's next run: the police after someone else, or an ambulance or a fire engine.
func _column_rested(v: Array) -> bool:
	return motorcade.on and motorcade.rested() and _recency.rested(Motorcade.KIND) and not _quiet_new(v)


func _send_emergency(v: Array) -> bool:
	var crew := ambulance_on and (_recency.rested(FIRE) or _recency.rested(AMBULANCE))
	var chase := _pursuit_rested()
	var column := _column_rested(v)
	if column and (not (crew or chase) or _rng.randf() < Motorcade.SHARE):
		if motorcade.send(v, false):
			return true
		column = false
	if chase and (not crew or _rng.randf() < pursuit_share) and pursuit.send(false):
		return true
	return (crew and send(false)) or (column and motorcade.send(v, false))

## The pursuit's tick. One that ended early and unseen comes again soon; one stuck in traffic doesn't.
func _pursuit_step(dt: float, v: Array) -> void:
	var tried: bool = pursuit.out["met"] or float(pursuit.out["age"]) > Pursuit.GIVE_UP * 0.5
	pursuit.step(dt, v)
	if pursuit.out.is_empty():
		wait = _rng.randf_range(GAP.x, GAP.y) if tried else RouteAhead.RETRY_SECONDS


func _defer(kind: String, retry: float) -> void:
	_prepared_near = {}
	_prepared_kind = ""
	if kind == "emergency":
		wait = retry
	elif kind == "boars":
		_boar_next = maxf(_boar_next, _clock + retry)
	else:
		wed_wait = retry


func _observe_run(dt: float, v: Array) -> void:
	var d: Traffic.Driver = run["d"]
	if d == null or not d.active or bool(run["done"]):
		return
	var p: Vector3 = v[0]
	_recency.observe(not bool(v[2]) and traffic.moment_visible(d.pos, p.y), dt, FIRE if bool(run["fire"]) else AMBULANCE,
			Vector2(d.pos.x, d.pos.z), true)


# --- the ambulance ---------------------------------------------------------------------------

## The player's road and heading now: {e, lane, s, fwd}, or {}. Spawns stay out of
## tunnels, while an active encounter follows the player's actual road level.
func _player_road(on_call := false) -> Dictionary:
	if car == null:
		return {}
	var p := Vector2(car.global_position.x, car.global_position.z)
	var b := car.global_transform.basis.z
	var fwd := -Vector2(b.x, b.z).normalized()
	var hit: Array = graph.snap(p, 8.0, fwd, true, false, not on_call, false, car.global_position.y if on_call else INF)
	if hit.is_empty():
		return {}
	var e: int = hit[0]
	if graph.direction(e, hit[2]).dot(fwd) < 0.5:
		return {}
	return {"e": e, "lane": int(hit[1]), "s": float(hit[2]), "fwd": fwd}


## The lane the player's car is in now (the lane graph's index on their road), or -1.
func _player_lane() -> int:
	var road := _player_road(true)
	return int(road["lane"]) if not road.is_empty() else -1


## A start `back` metres behind (e, s) along the roads into it (the straightest way in at each
## junction, main and secondary roads first): {e, lane, s}, or {} when the roads run out.
func _behind(e: int, s: float, back: float) -> Dictionary:
	var left := back
	for hop in 8:
		var room := s - graph.e_s0[e] - 4.0
		if room >= left:
			return {"e": e, "lane": 0, "s": s - left}
		left -= maxf(room, 0.0)
		var best := -1
		var best_k := -INF
		var into: Vector2 = graph.direction(e, graph.e_s0[e])
		for f: int in graph.node_in[graph.e_a[e]]:
			if graph.e_tn[f] >= 0 or graph.e_dk[f] >= 0:
				continue
			var k := graph.direction(f, graph.e_s1[f]).dot(into) - 0.4 * graph.e_class[f]
			if k > best_k:
				best_k = k
				best = f
		if best < 0:
			return {}
		e = best
		s = graph.e_s1[e]
	return {}


## Sends an ambulance (or, FIRE_SHARE of the time, a fire engine) up behind the player (`near`: a
## test's, 40-60 m back and maybe in view). True if one set off.
func send(near: bool) -> bool:
	if _big_out() or police == null or (near and _peer_active()):
		return false
	var road := _player_road()
	if road.is_empty():
		return false
	var fire := _rng.randf() < fire_share
	# The one the player has just seen rests: the other goes.
	if not near and not _recency.rested(FIRE if fire else AMBULANCE):
		fire = not fire
	if not fire and hospitals.is_empty():
		return false
	var back := _rng.randf_range(40.0, 60.0) if near else _rng.randf_range(AHEAD.x, AHEAD.y)
	var start := _behind(int(road["e"]), float(road["s"]), back)
	if start.is_empty():
		return false
	var e: int = start["e"]
	var s: float = start["s"]
	# The lane by the centre line (lane 0): the traffic pulls over to the kerb for it.
	var lane := 0
	var at := graph.point_at(e, s, graph.lane_offset(e, lane))
	if not near and traffic.on_screen(Vector3(at.x, graph.height(e, s), at.y), 3.4 if fire else 2.6):
		return false
	var room := 8.0 if fire else 6.0
	if not traffic.lane_free(e, lane, s - room, s + room, 2.0):
		return false
	var goal := _fire_for(e, s, road) if fire else _hospital_for(e, s, road)
	if goal.is_empty():
		return false
	var d = traffic.add_fire_engine(e, lane, s) if fire else police.ambulance_car(e, lane, s)
	if d == null:
		return false
	if fire:
		traffic.set_lights(d, true)
		fires += 1
	_arm(d, fire)
	traffic.race_to(d, int(goal["node"]), goal["dist"])
	d.v = 10.0 if fire else 12.0
	sent += 1
	_recency.reset_action()
	run = {"d": d, "fire": fire, "age": 0.0, "block_t": 0.0, "warned": false, "was_in_way": false, "thanked": false,
			"blocked": false, "hit": false, "done": false, "linger": 0.0, "goal": goal["name"], "lane0": -1}
	_run_exposure(Exposure.Stage.ACTION)
	_log("%s %d from %d,%d (edge %d, %.0f m back) to %s, %.0f m by road" % [_what(), sent, roundi(at.x), roundi(at.y),
			e, back, goal["name"], traffic.remaining(d)])
	_announce(graph.e_name[e], "fire" if fire else "ambulance")
	return true


func _run_exposure(stage: Exposure.Stage, cue := "") -> void:
	if Exposure.active == null:
		return
	var anchor := Callable()
	if stage == Exposure.Stage.ACTION:
		var d: Traffic.Driver = run["d"]
		var generation := d.generation
		anchor = func() -> Variant: return d.pos if d.active and d.generation == generation else null
	Exposure.report(&"road_life", FIRE if run.get("fire", false) else AMBULANCE,
			sent, stage, anchor, false, cue, Exposure.Moment.MAJOR)


## "fire engine" or "ambulance" for the log.
func _what() -> String:
	return "fire engine" if bool(run.get("fire", false)) else "ambulance"


## The ambulance's racer stats (traffic.gd's racer mode, as a crazy driver's, but careful: no
## blocks, no mistakes); `fire`: the fire engine's, slower.
func _arm(d, fire := false) -> void:
	d.race_top = FIRE_TOP if fire else TOP
	d.race_accel = FIRE_ACCEL if fire else ACCEL
	d.race_lat = LAT
	d.race_block = 0.0
	d.race_mistake = 0.0
	d.race_share = 1.0
	d.race_effort = 1.0
	d.race_corner = 1.0
	d.race_boost = 1.0
	d.speed_factor = 1.0


## The hospital it heads for from (e, s): reachable, at least MIN_RUN m by road, the one most the
## way the player drives of those whose way runs past them (`road`, `_player_road`): {node, dist, name}.
func _hospital_for(e: int, s: float, road: Dictionary) -> Dictionary:
	var fwd: Vector2 = road["fwd"]
	var from := graph.point_at(e, s)
	var best := {}
	var best_k := -INF
	for h: Dictionary in hospitals:
		var hp := Vector2((h["pos"] as Vector3).x, (h["pos"] as Vector3).z)
		var node := _node_near(hp)
		if node < 0:
			continue
		var k := (hp - from).normalized().dot(fwd)
		if k <= best_k:
			continue
		var dist := _route_to(node)
		var left := graph.remaining(dist, e, s)
		if left == INF or left < MIN_RUN or not passes(e, s, dist, road, PAST):
			continue
		best_k = k
		best = {"node": node, "dist": dist, "name": str(h.get("name", "?"))}
	return best


## The fire engine's fire from (e, s): a graph node FIRE_RUN m away the way the player drives
## (`road`; the most ahead of a few drawn at random whose way runs past them), at least MIN_RUN m by road and reachable
## within FIRE_ROUTE m (one bounded shortest-path search, not kept): {node, dist, name}, or {}.
func _fire_for(e: int, s: float, road: Dictionary) -> Dictionary:
	return _node_ahead(e, s, road["fwd"], FIRE_RUN, FIRE_ROUTE, "a fire",
			func(dist: PackedFloat32Array) -> bool: return passes(e, s, dist, road, PAST))


## The way from (e, s) by `dist` runs past the player (`road`, `_player_road`) and on along it for `beyond` m.
## `lanes`: every road on it but links shorter than `link` m has at least so many.
func passes(e: int, s: float, dist: PackedFloat32Array, road: Dictionary, beyond: float, lanes := 1, link := 0.0) -> bool:
	var left := INF  # what must still be driven, once the player's edge is reached
	for hop in 40:
		var run_m: float = graph.e_len[e]
		if graph.e_lanes[e] < lanes and run_m > link:
			return false
		if e == int(road["e"]) and float(road["s"]) >= s:
			left = float(road["s"]) + beyond
		left -= run_m
		if left <= 0.0:
			return true
		s = 0.0
		var best := -1
		var best_way := INF
		for f: int in graph.node_out[graph.e_b[e]]:
			var way: float = graph.e_len[f] + dist[graph.e_b[f]]
			if way < best_way:
				best_way = way
				best = f
		if best < 0:
			return false
		e = best
	return false


## A graph node `run` m away (straight line) from (e, s) the way `fwd` points (the most ahead of a
## few drawn at random), at least MIN_RUN m by road and reachable within `bound` m (one bounded
## shortest-path search, not kept) whose distances pass `fits`: {node, dist, name} (`what` by node n), or {}.
func _node_ahead(e: int, s: float, fwd: Vector2, run_m: Vector2, bound: float, what: String, fits := Callable()) -> Dictionary:
	var from := graph.point_at(e, s)
	var n_all: int = graph.node_pos.size()
	if n_all == 0:
		return {}
	var picks: Array = []
	for i in 48:
		var n := _rng.randi() % n_all
		var q: Vector2 = graph.node_pos[n] - from
		var far := q.length()
		if far < run_m.x or far > run_m.y or graph.node_in[n].is_empty():
			continue
		var k := q.normalized().dot(fwd)
		if k > 0.3:
			picks.append([k, n])
	picks.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i in mini(picks.size(), 3):
		var node: int = picks[i][1]
		var dist := graph.distances_to(node, bound)
		var left := graph.remaining(dist, e, s)
		if left != INF and left >= MIN_RUN and (not fits.is_valid() or bool(fits.call(dist))):
			return {"node": node, "dist": dist, "name": "%s by node %d" % [what, node]}
	return {}


## The graph node nearest a hospital's door (the nearer end of the road nearest it), or -1.
func _node_near(p: Vector2) -> int:
	var hit: Array = graph.snap(p, 120.0, Vector2.ZERO, true)
	if hit.is_empty():
		return -1
	var e: int = hit[0]
	var node: int = graph.e_b[e]
	if graph.node_pos[graph.e_a[e]].distance_to(p) < graph.node_pos[node].distance_to(p):
		node = graph.e_a[e]
	return node


func _route_to(node: int) -> PackedFloat32Array:
	if not _routes.has(node):
		_routes[node] = graph.distances_to(node)
	return _routes[node]


## The run's tick tracks the ambulance relative to the player, applies the rules, updates its
## siren, and ends the run when it leaves.
func _follow(dt: float, v: Array) -> void:
	var d = run["d"]
	if not d.active:
		_end("gone")
		return
	run["age"] = float(run["age"]) + dt
	var amb := Vector2(d.pos.x, d.pos.z)
	var p: Vector3 = v[0]
	var me := Vector2(p.x, p.z)
	var dist := amb.distance_to(me)
	var seen: bool = traffic.on_screen(d.pos, d.size.y)
	if not bool(run["done"]):
		# An ambulance on a call owes nothing of the town's delay out of sight (traffic.gd AWAY_*):
		# the traffic gives way to it.
		d.away_debt = 0.0
		var there: bool = d.arrived or traffic.remaining(d) < REACHED
		if there or float(run["age"]) > LIFE:
			run["done"] = true
			_run_exposure(Exposure.Stage.CLEARED)
			traffic.to_town(d)
			traffic.set_lights(d, false)
			reached = there
			_log("%s at %s (%.0f s)" % [_what(), run["goal"], run["age"]] if there else "%s gave up after %.0f s" % [_what(), run["age"]])
		elif not bool(v[2]):
			_rules(d, amb, me, v, dt)
		else:
			run["block_t"] = 0.0
	else:
		run["linger"] = float(run["linger"]) + dt
	if (bool(run["done"]) or dist > FAR) and (not seen or float(run["linger"]) > LINGER):
		_end("done" if bool(run["done"]) else "far")
		return
	var fire := bool(run["fire"])
	if sfx != null:
		sfx.ambulance_siren(Vector3.INF if bool(run["done"]) else d.pos + Vector3.UP * (2.6 if fire else 1.6), fire)


## Warn when the ambulance approaches and measure blocking only while the player can pull aside.
func _rules(d: Traffic.Driver, amb: Vector2, me: Vector2, v: Array, dt: float) -> void:
	var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
	var b := car.global_transform.basis.z
	var pf := -Vector2(b.x, b.z).normalized()
	var rel := Rules.relative(amb, fwd, me)
	var road_y := graph.surface(d.edge, me)
	if d.in_conn:
		var t := clampf((d.cu + rel.x) / maxf(d.conn_len, 0.01), 0.0, 1.0)
		road_y = lerpf(d.conn_y0, d.conn_y1, t)
	if absf(car.global_position.y - road_y) > LaneGraph.ROAD_LEVEL_GAP:
		run["block_t"] = 0.0
		run["was_in_way"] = false
		run["lane0"] = -1
		return
	var pv: float = float(v[3]) if v.size() > 3 else float(v[1]) / 3.6
	var way := Rules.in_way(rel, fwd, pf)
	var lanes := 0
	if way and pv >= Rules.BLOCK_MOVING and not d.in_conn:
		var road := _player_road(true)
		if not road.is_empty():
			lanes = graph.e_lanes[int(road["e"])]
	var block_t := Rules.blocking_time(float(run["block_t"]), dt, way, pv, lanes)
	run["block_t"] = block_t
	if way:
		if not bool(run["was_in_way"]):
			run["lane0"] = _player_lane()
		run["was_in_way"] = true
		if not bool(run["warned"]) and rel.x < BEHIND_TOAST:
			run["warned"] = true
			_toast(_tag("behind"), 0)
		if not bool(run["blocked"]) and not bool(run["thanked"]) and block_t >= Rules.BLOCK_TIME:
			run["blocked"] = true
			blocked += 1
			_run_exposure(Exposure.Stage.RESPONDED, "blocked")
			var took: int = wallet.lose_respect(Rules.BLOCK_LOSS, Rules.respect_floor(int(wallet.respect))) if wallet != null else 0
			_toast(_tag("block"), took)
			_shout(d, _crew("block"))
			if sfx != null:
				sfx.horn(d.pos, Sfx.HornReason.EMERGENCY)
			_log("blocked the %s %.1f s at %.0f km/h: -%d respect" % [_what(), block_t, pv * 3.6, took])
	else:
		if bool(run["was_in_way"]) and not bool(run["thanked"]) and not bool(run["blocked"]) and not bool(run["hit"]) \
				and rel.x < -Rules.PASSED and rel.y < 8.0:
			if not Rules.gave_way(int(run["lane0"]), _player_lane(), pv):
				run["was_in_way"] = false  # it went round a car driving on: no thanks
				return
			run["thanked"] = true
			thanked += 1
			_run_exposure(Exposure.Stage.RESPONDED, "gave_way")
			if wallet != null:
				wallet.add_respect(Rules.THANKS_GAIN)
			_toast(_tag("thanks"), Rules.THANKS_GAIN)
			_shout(d, _crew("thanks"))
			_log("let the %s through: +%d respect" % [_what(), Rules.THANKS_GAIN])


## The road_life toast tag for `what` ("behind", "block", ...): the ambulance's or the fire engine's.
func _tag(what: String) -> String:
	return ("fire_" if bool(run.get("fire", false)) else "amb_") + what


## The crew's line tag for `what`: the paramedic's or the firefighter's.
func _crew(what: String) -> String:
	return ("fireman_" if bool(run.get("fire", false)) else "medic_") + what


## traffic.gd's bumped_police (the ambulance) or bumped_siren (the fire engine): the player's car
## hit a car with its lights on; ours only.
func _on_bumped(d, _closing: float) -> void:
	if run.is_empty() or d != run["d"] or bool(run["hit"]) or bool(run["done"]):
		return
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false, 0.0]
	if bool(v[2]):
		return
	var p: Vector3 = v[0]
	var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
	var rel := Rules.relative(Vector2(d.pos.x, d.pos.z), fwd, Vector2(p.x, p.z))
	var pv: float = float(v[3]) if v.size() > 3 else float(v[1]) / 3.6
	var own: float = traffic.last_bump_own
	if not Rules.at_fault(own, pv, rel, d.v):
		_log("bumped by the %s (player approach %.1f m/s)" % [_what(), own])
		return
	run["hit"] = true
	hits += 1
	_run_exposure(Exposure.Stage.RESPONDED, "hit")
	var took: int = wallet.lose_respect(Rules.HIT_LOSS, Rules.respect_floor(int(wallet.respect))) if wallet != null else 0
	_toast(_tag("hit"), took)
	_shout(d, _crew("hit"))
	_announce(graph.e_name[d.edge] if d.edge >= 0 else "", "fire_hit" if bool(run["fire"]) else "ambulance_hit")
	_log("hit the %s (player approach %.1f m/s): -%d respect" % [_what(), own, took])


## The run ends: the siren off, the ambulance back to the pool (the fire engine: out
## of sight, back to its pool; in view, lights off, it drives on as traffic until the band lets it
## go), the next one's time.
func _end(why: String) -> void:
	_run_exposure(Exposure.Stage.CLEARED)
	var d = run.get("d")
	var what := _what()
	if sfx != null:
		sfx.ambulance_siren(Vector3.INF)
	if d != null and d.active:
		if bool(run.get("fire", false)):
			if not d.route.is_empty():
				traffic.to_town(d)
			traffic.set_lights(d, false)
			if traffic.on_screen(d.pos, d.size.y):
				d.persistent = false
			else:
				# add_fire_engine's car is persistent: remove() would keep its driver out of the pool for good.
				traffic.drop_parked(d)
		elif police != null:
			police.scene_leave(d)
	run = {}
	wait = _rng.randf_range(GAP.x, GAP.y)
	_log("%s run over (%s); next in %.0f s" % [what, why, wait])


# --- "Zielone!" ------------------------------------------------------------------------------

## The honk at a green (road_rules.gd honk_at_green).
func _green_step(dt: float, v: Array) -> void:
	_honk_wait -= dt
	if bool(v[2]) or car == null or float(v[1]) / 3.6 > Rules.STILL:
		_green_t = 0.0
		return
	var road := _player_road()
	if road.is_empty():
		_green_t = 0.0
		return
	var e: int = road["e"]
	var front: float = float(road["s"]) + 2.0
	var stops := graph.e_stops[e]
	var to_line := -1.0
	for k in range(0, stops.size(), 3):
		if stops[k] < front - 0.5:
			continue
		if graph.light(int(stops[k + 1]), int(stops[k + 2])) == LaneGraph.GREEN:
			to_line = stops[k] - front
		break
	if to_line < 0.0:
		_green_t = 0.0
		return
	_green_t += dt
	if _honk_wait > 0.0 or _green_t < Rules.GREEN_WAIT:
		return
	var behind := _car_behind(road)
	if behind == null or not Rules.honk_at_green(_green_t, to_line, Vector2(behind.pos.x, behind.pos.z).distance_to(
			Vector2(car.global_position.x, car.global_position.z))):
		return
	_honk_wait = HONK_GAP
	if _rng.randf() > HONK_CHANCE or not Manners.claim_green_horn(traffic, behind):
		return
	honks += 1
	if sfx != null:
		sfx.try_traffic_horn(behind.pos, false, -1.5, Sfx.HornReason.GREEN_WAIT)
	_shout(behind, "green")
	_log("honked at a green after %.1f s" % _green_t)


## The traffic car standing right behind the player's car in their lane, or null.
func _car_behind(road: Dictionary) -> Traffic.Driver:
	var me := car.global_position
	var fwd: Vector2 = road["fwd"]
	var edge: int = road["e"]
	var lane: int = road["lane"]
	var best: Traffic.Driver
	var best_d := Rules.BEHIND_NEAR + 0.001
	for o: Traffic.Driver in traffic.drivers():
		if o.edge != edge or o.lane != lane or o.in_conn or o.ghost \
				or absf(o.pos.y - me.y) > Traffic.BODY_LEVEL_GAP:
			continue
		var rel := Vector2(o.pos.x - me.x, o.pos.z - me.z)
		var along := rel.dot(fwd)
		if along > -2.0 or absf(rel.cross(fwd)) > Rules.WAY_SIDE:
			continue
		if -along < best_d:
			best_d = -along
			best = o
	return best


# --- the Elka -------------------------------------------------------------------------------

## The Elka ahead of the player's car in their way (ELKA_NEAR m, ELKA_SIDE m to the side, going
## their way), or null.
func _elka_ahead(fwd: Vector2):
	var me := Vector2(car.global_position.x, car.global_position.z)
	var best = null
	var best_d := ELKA_NEAR
	for o in traffic.drivers():
		if o.dress != Traffic.DRESS_ELKA:
			continue
		var rel := Vector2(o.pos.x, o.pos.z) - me
		var along := rel.dot(fwd)
		if along < 2.0 or along > best_d or absf(rel.cross(fwd)) > ELKA_SIDE:
			continue
		if Vector2(-sin(o.yaw), -cos(o.yaw)).dot(fwd) < Rules.WAY_COS:
			continue
		best_d = along
		best = o
	return best


## Tailing an Elka: after ELKA_TAIL s behind it, its instructor or learner speaks (in turns), at
## most every ELKA_GAP s.
func _elka_step(dt: float, v: Array) -> void:
	_elka_wait -= dt
	if Exposure.active != null:
		_expire_elka_encounters(v)
	if bool(v[2]) or car == null:
		_elka_t = 0.0
		return
	var b := car.global_transform.basis.z
	var elka = _elka_ahead(-Vector2(b.x, b.z).normalized())
	if elka == null:
		_elka_t = 0.0
		return
	_elka_t += dt
	if _elka_t < ELKA_TAIL or _elka_wait > 0.0:
		return
	_elka_wait = ELKA_GAP
	elka_lines += 1
	_elka_turn += 1
	_shout(elka, "elka_learner" if _elka_turn % 2 == 0 else "elka_instructor", ELKA_BUBBLE)
	_log("tailing an Elka: a line")


## The Elka that stalls at a green: looked for on the beat, or played.
func _stall_step(dt: float, v: Array) -> void:
	if not stall.is_empty():
		_stall_play(dt, v)
		return
	_stall_wait -= dt
	if _stall_wait > 0.0 or _big_out() or waits() or not _prepared_near.is_empty() \
			or bool(v[2]) or car == null or _quiet():
		return
	_stall_wait = STALL_LOOK
	if not _stall_now and (not stall_on or float(v[1]) / 3.6 < Rules.PACING_SPEED or not _recency.rested(STALL) \
			or not Rules.room_for(false, _recency, Rules.ask(peers))):
		return
	_stall_place(v)


## An Elka first at the line of a light on the player's way that is red now, out of view. False: no such light.
func _stall_place(v: Array) -> bool:
	var ask := RouteAhead.Request.new()
	ask.arrival = STALL_ARRIVAL if not _stall_now else Vector2(0.0, STALL_ARRIVAL.y)
	ask.surfaces = RouteAhead.Surface.GROUND
	var b := car.global_basis.z
	var speed := maxf(float(v[1]) / 3.6, 8.0)
	var others := Rules.ask(peers)
	var tried := {}
	for c: Dictionary in RouteAhead.candidates(graph, {}, car.global_position, -Vector2(b.x, b.z), speed, ask):
		var e: int = c["edge"]
		if tried.has(e):
			continue
		tried[e] = true
		var stops := graph.e_stops[e]
		for k in range(0, stops.size(), 3):
			var s := stops[k] - STALL_LINE
			var controller := int(stops[k + 1])
			var group := int(stops[k + 2])
			if s < float(c["s"]) - STALL_ROOM.x or s - STALL_ROOM.x < graph.e_s0[e] or graph.closed_at(e, s):
				continue
			var lane: int = c["lane"]
			var q := graph.point_at(e, s, graph.lane_offset(e, lane))
			if not _stall_now and (graph.light(controller, group) != LaneGraph.RED \
					or traffic.on_screen(Vector3(q.x, graph.height(e, s), q.y), 2.0) \
					or not Rules.site_free(q, false, _recency, others)):
				continue
			if not traffic.lane_free(e, lane, s - STALL_ROOM.x, s + STALL_ROOM.y, 0.0):
				continue
			var d: Traffic.Driver = traffic.add_car(e, lane, s, 0, Color("#f2f2ee"), Traffic.DRESS_ELKA)
			if d == null:
				return false
			traffic.elka_count += 1  # `remove` takes it off again
			d.speed_factor = Traffic.ELKA_PACE
			d.accel_factor = Traffic.ELKA_ACCEL
			d.stun = TICK * 2.0
			stalls += 1
			_stall_now = false
			stall = {"d": d, "generation": d.generation, "controller": controller, "group": group, "age": 0.0,
					"t": -1.0, "hops": 0, "left": STALL_HOPS, "honked": false, "near": INF}
			Exposure.report(&"road_life", STALL, stalls, Exposure.Stage.ELIGIBLE, null, false, "", Exposure.Moment.SMALL)
			Exposure.report(&"road_life", STALL, stalls, Exposure.Stage.PREPARED)
			_log("an Elka waits at the light at %d,%d" % [roundi(q.x), roundi(q.y)])
			return true
	return false


func _stall_play(dt: float, v: Array) -> void:
	var d: Traffic.Driver = stall["d"]
	if not d.active or d.generation != int(stall["generation"]):
		_stall_over("gone")
		return
	stall["age"] = float(stall["age"]) + dt
	var me: Vector3 = v[0]
	var away := d.pos.distance_to(me)
	var seen: bool = not bool(v[2]) and away < STALL_NEAR and traffic.moment_visible(d.pos, me.y) \
			and (not sees.is_valid() or bool(sees.call(d.pos, me)))
	var on := float(stall["t"]) >= 0.0
	stall["near"] = minf(float(stall["near"]), away)
	if not on and (float(stall["age"]) > STALL_LIFE or away > float(stall["near"]) + STALL_PASSED or _quiet()):
		_stall_over("not met")
		return
	var green := graph.light(int(stall["controller"]), int(stall["group"])) == LaneGraph.GREEN
	if not on:
		d.stun = TICK * 2.0
		if not green or not seen:
			return
		# A learner at a red light is nothing to see yet, so it holds nobody back; the moment is asked for now.
		if not Rules.room_for(false, _recency, Rules.ask(peers)):
			_stall_over("no room in the beat")
			return
		_recency.reset_action()
		stall["t"] = 0.0
		d.indicator = Traffic.Indicator.HAZARDS
		_elka_wait = maxf(_elka_wait, ELKA_GAP)
		var generation := d.generation
		Exposure.report(&"road_life", STALL, stalls, Exposure.Stage.ACTION,
				func() -> Variant: return d.pos if d.active and d.generation == generation else null)
		_shout(d, "stall_learner", ELKA_BUBBLE)
		_log("the Elka stalls at the green")
	if _recency.needs_observation():
		_recency.observe(seen, dt, STALL, Vector2(d.pos.x, d.pos.z), false)
	var t := float(stall["t"]) + dt
	stall["t"] = t
	if not green or int(stall["left"]) <= 0:
		_stall_over("away")
		return
	# A hop: the clutch bites, half a car's length, and it stands again.
	if t < STALL_BEAT:
		d.stun = TICK * 2.0
		if t >= STALL_BEAT - STALL_HOP:
			d.stun = 0.0
			d.v = maxf(d.v, STALL_KICK)
	else:
		stall["t"] = 0.0
		stall["hops"] = int(stall["hops"]) + 1
		stall["left"] = int(stall["left"]) - 1
		d.stun = TICK * 2.0
		if int(stall["hops"]) == 2:
			_shout(d, "stall_instructor", ELKA_BUBBLE)


## It drives on as ordinary traffic.
func _stall_over(why: String) -> void:
	var d: Traffic.Driver = stall["d"]
	if d.active and d.generation == int(stall["generation"]):
		d.stun = 0.0
		d.indicator = Traffic.Indicator.OFF
		d.persistent = false
	Exposure.report(&"road_life", STALL, stalls, Exposure.Stage.CLEARED)
	_log("the Elka: %s after %.0f s, %d hops" % [why, stall["age"], stall["hops"]])
	stall = {}


## The player's horn (main.gd `_honk`) at `at`: an Elka near ahead gets the instructor's word, a
## wedding convoy near makes the player a guest (once a convoy) and honks back.
func honk(at: Vector3) -> void:
	crossing.honk(at)
	if roof != null:
		roof.honk(at)
	var me := Vector2(at.x, at.z)
	if elka_on and _clock - _elka_honk_at > 6.0:
		for o in traffic.drivers():
			if o.dress == Traffic.DRESS_ELKA and Vector2(o.pos.x, o.pos.z).distance_to(me) < ELKA_HONK:
				_elka_honk_at = _clock
				elka_lines += 1
				_shout(o, "elka_honked", ELKA_BUBBLE)
				_log("honked at an Elka")
				if not stall.is_empty() and o == stall["d"] and float(stall["t"]) >= 0.0 and not bool(stall["honked"]):
					stall["honked"] = true
					stall["left"] = int(stall["left"]) + 1
					Exposure.report(&"road_life", STALL, stalls, Exposure.Stage.RESPONDED, null, false, "honk")
				break
	if convoy.is_empty() or bool(convoy["guest"]):
		return
	for d in convoy["cars"]:
		if d.active and Vector2(d.pos.x, d.pos.z).distance_to(me) < WED_GUEST_NEAR:
			convoy["guest"] = true
			guests += 1
			Exposure.report(&"road_life", WEDDING, convoys, Exposure.Stage.RESPONDED, null, false, "guest")
			if wallet != null:
				wallet.add_respect(WED_GUEST_GAIN)
			_toast("wed_guest", WED_GUEST_GAIN)
			_shout(d, "wedding_guest", WED_BUBBLE)
			convoy["honk_t"] = 0.0
			_log("the player honked with the wedding: a guest, +%d respect" % WED_GUEST_GAIN)
			return


# --- the wedding convoy ----------------------------------------------------------------------

## A start `ahead` metres along the roads out of (e, s) (the straightest way on at each junction,
## main and secondary roads first): {e, s}, or {} when the roads run out.
func _ahead(e: int, s: float, ahead: float) -> Dictionary:
	return RouteAhead.wedding_start(graph, e, s, ahead)


## Sends a wedding convoy onto the player's road ahead of them, the way they drive (`near`: a
## test's, 50-70 m ahead and maybe in view). True if it set off.
func send_convoy(near: bool) -> bool:
	if _big_out() or (near and _peer_active()):
		return false
	var road := _player_road()
	if road.is_empty():
		return false
	var start := _ahead(int(road["e"]), float(road["s"]), _rng.randf_range(50.0, 70.0) if near else _rng.randf_range(WED_AHEAD.x, WED_AHEAD.y))
	if start.is_empty():
		return false
	var e: int = start["e"]
	var lane: int = graph.e_lanes[e] - 1
	var s_front: float = start["s"]
	var s_back := s_front - float(WED_CARS - 1) * WED_SPACING
	if s_back < graph.e_s0[e] + 4.0:
		s_front += graph.e_s0[e] + 4.0 - s_back
		s_back = graph.e_s0[e] + 4.0
		if s_front > graph.e_s1[e] - 4.0:
			return false
	if not traffic.lane_free(e, lane, s_back - 6.0, s_front + 6.0, 2.0):
		return false
	for i in WED_CARS:
		var s := s_front - float(i) * WED_SPACING
		var q := graph.point_at(e, s, graph.lane_offset(e, lane))
		if not near and traffic.on_screen(Vector3(q.x, graph.height(e, s), q.y), 1.6):
			return false
	var goal := _node_ahead(e, s_front, road["fwd"], WED_RUN, WED_ROUTE, "the church")
	if goal.is_empty():
		return false
	var cars: Array = []
	for i in WED_CARS:
		var shape := 1 if i == 0 else _rng.randi() % 4
		var paints: Array = Models.TRAFFIC[0][shape]["paint"]
		var paint := Color(WED_LEADER_PAINTS[_rng.randi() % 2]) if i == 0 else Color(paints[_rng.randi() % paints.size()])
		var d = traffic.add_car(e, lane, s_front - float(i) * WED_SPACING, shape, paint, Traffic.DRESS_WEDDING)
		if d == null:
			for o in cars:
				traffic.drop_parked(o)  # persistent (add_car), as the fire engine in _end
			return false
		d.speed_factor = WED_PACE
		d.accel_factor = 0.8
		cars.append(d)
	for d in cars:
		traffic.race_to(d, int(goal["node"]), goal["dist"])
		d.v = graph.e_speed[e] * 0.5
	convoys += 1
	_recency.reset_action()
	convoy = {"cars": cars, "age": 0.0, "honk_t": 0.0, "shout_t": 0.0, "shouts": 0, "guest": false,
			"goal": goal["name"], "action": false}
	Exposure.report(&"road_life", WEDDING, convoys, Exposure.Stage.PLACED, null, false, "", Exposure.Moment.MAJOR)
	_log("wedding convoy %d on edge %d (%s) to %s, %.0f m by road" % [convoys, e, graph.e_name[e], goal["name"],
			traffic.remaining(cars[0])])
	_announce(graph.e_name[e], "wedding")
	return true


## The convoy's tick: its horns and shouts near the player, its end at the church, after WED_LIFE s
## or out of sight far away (the cars drive on as town traffic, still dressed, until the band lets
## them go).
func _convoy_step(dt: float, v: Array) -> void:
	convoy["age"] = float(convoy["age"]) + dt
	var p: Vector3 = v[0]
	var me := Vector2(p.x, p.z)
	var near := INF
	var near_car = null
	var seen := false
	var arrived := false
	var cars: Array = convoy["cars"]
	var important_visible := 0
	for i in cars.size():
		var d: Traffic.Driver = cars[i]
		if not d.active:
			continue
		var dd := Vector2(d.pos.x, d.pos.z).distance_to(me)
		if dd < near:
			near = dd
			near_car = d
		if traffic.on_screen(d.pos, d.size.y):
			seen = true
			if i < 2 and _recency.needs_observation() and traffic.moment_visible(d.pos, p.y):
				important_visible += 1
		if d.arrived or traffic.remaining(d) < REACHED:
			arrived = true
	if near_car == null or arrived or float(convoy["age"]) > WED_LIFE or (near > FAR and not seen):
		_end_convoy("at the church" if arrived else "gone" if near_car == null else "over")
		return
	if bool(convoy["action"]) and _recency.needs_observation():
		_recency.observe(important_visible == 2 and not bool(v[2]), dt, WEDDING, me, true)
	if near > WED_HEAR or not seen or bool(v[2]):
		return
	convoy["honk_t"] = float(convoy["honk_t"]) - dt
	if float(convoy["honk_t"]) <= 0.0:
		convoy["honk_t"] = _rng.randf_range(WED_HONK.x, WED_HONK.y)
		var live: Array = (convoy["cars"] as Array).filter(func(o) -> bool: return o.active)
		var who = live[_rng.randi() % live.size()]
		wed_honks += 1
		if not bool(convoy["action"]):
			convoy["action"] = true
			if Exposure.active != null:
				Exposure.report(&"road_life", WEDDING, convoys, Exposure.Stage.ACTION,
						func() -> Array[Vector3]:
							var points: Array[Vector3] = []
							for d in cars:
								points.append(d.pos if d.active and d.dress == Traffic.DRESS_WEDDING else Vector3.INF)
							return points,
						false, "", Exposure.Moment.MAJOR, 2)
		if sfx != null:
			sfx.try_traffic_horn(who.pos, _rng.randf() < 0.5, _rng.randf_range(-4.0, -1.0), Sfx.HornReason.WEDDING)
	convoy["shout_t"] = float(convoy["shout_t"]) - dt
	if int(convoy["shouts"]) < WED_SHOUTS and float(convoy["shout_t"]) <= 0.0:
		convoy["shout_t"] = WED_SHOUT_GAP
		convoy["shouts"] = int(convoy["shouts"]) + 1
		wed_shouts += 1
		_shout(near_car, "wedding", WED_BUBBLE)


func _end_convoy(why: String) -> void:
	Exposure.report(&"road_life", WEDDING, convoys, Exposure.Stage.CLEARED)
	for d in convoy["cars"]:
		if not d.active:
			continue
		if not d.route.is_empty():
			traffic.stop_racing(d)
		d.persistent = false
	_log("wedding convoy over (%s, %.0f s)" % [why, convoy["age"]])
	convoy = {}
	wed_wait = _rng.randf_range(WED_GAP.x, WED_GAP.y)


# --- words -----------------------------------------------------------------------------------

## A toast from dialogue.json `road_life` (`tag`), {n} the respect.
func _toast(tag: String, n: int) -> void:
	if hud == null or dialogue == null:
		return
	if not tag.ends_with("_behind") and n <= 0:
		return  # nothing taken (at the floor): no toast saying it was
	var l: Array = dialogue.line(LINES, tag, true)
	if l.is_empty():
		return
	hud.toast(String(l[0]).replace("{n}", str(n)), String(l[1]).replace("{n}", str(n)), Messages.INFO)


## A waiting driver's line follows the same generation-safe chatter rule as the other scenes.
func _street_line(d: Traffic.Driver, group: String, colour: Color, tag := "") -> void:
	if dialogue == null:
		return
	var at := d.pos
	var generation := d.generation
	var anchor := func() -> Vector3: return d.pos if d.active and d.generation == generation else at
	dialogue.say_ambient(anchor, "", group, tag, 3.0, colour, 2.9, tag != "")


## A line over driver d (the paramedic, the firefighter, the driver behind, an Elka, a wedding
## car), in `colour` (none: the paramedic's or the firefighter's).
func _shout(d, tag: String, colour := Color(0, 0, 0, 0)) -> void:
	if dialogue == null:
		return
	var pos: Vector3 = d.pos
	var generation: int = d.generation
	var anchor := func() -> Vector3: return d.pos if d.active and d.generation == generation else pos
	var high := 3.0 if not tag.begins_with("fireman") else 3.8
	if colour.a == 0.0:
		colour = FIREMAN if tag.begins_with("fireman") else MEDIC
	var line: Array = dialogue.say_ambient(anchor, "", LINES, tag, high, colour, 2.9, true)
	if Exposure.active != null and tag.begins_with("elka_"):
		_report_elka_cue(d, tag, anchor, not line.is_empty())


## Follow each Elka's encounter while that spawn is still within interaction range.
func _expire_elka_encounters(v: Array) -> void:
	var me: Vector3 = v[0]
	for generation: int in _elka_encounters.keys():
		var entry: Array = _elka_encounters[generation]
		var d: Traffic.Driver = entry[0]
		if not d.active or d.generation != generation or bool(v[2]) or d.pos.distance_to(me) > ELKA_HONK:
			Exposure.report(&"road_life", &"elka", entry[1], Exposure.Stage.CLEARED)
			_elka_encounters.erase(generation)


func _report_elka_cue(d: Traffic.Driver, tag: String, anchor: Callable, accepted: bool) -> void:
	if not _elka_encounters.has(d.generation):
		_elka_encounter_serial += 1
		_elka_encounters[d.generation] = [d, "elka-%d-%d" % [d.generation, _elka_encounter_serial]]
	var id: String = _elka_encounters[d.generation][1]
	var honked := tag == "elka_honked"
	Exposure.active.record(&"road_life", &"elka", id, Exposure.Stage.ACTION, null, honked, tag, "honk" if honked else "tail")
	if accepted:
		Exposure.active.record_line(&"road_life", &"elka", null, dialogue, anchor, honked, "", id)


## KEBAB FM's host (`radio_host` lines tagged `tag`, {street} the road's name).
func _announce(street: String, tag: String) -> void:
	if radio == null or dialogue == null or radio.station < 0:
		return
	var l: Array = dialogue.line(RADIO_GROUP, tag, true)
	if l.is_empty() or dialogue.notes(l).get("only", "") != tag:
		return
	var pl := street if street != "" else "Ulica bez nazwy"
	var en := street if street != "" else "A street with no name"
	dialogue.broadcast(radio, l, {"{street}": [pl, en]})


func _log(text: String) -> void:
	if log_on:
		print("road: %s (%.1f s)" % [text, _clock])
