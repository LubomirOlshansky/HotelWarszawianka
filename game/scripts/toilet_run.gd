extends "res://scripts/activity.gd"
## Portable toilets to the concert, the test on Wisłostrada (F 2026-12-26, "or drive them on a truck so that they don't
## scatter", then "more like the truckers"; docs/plans/2026-12-26-toilet-truck.md). DEV only: Settings, DEV, TESTY, KIBELKI,
## or --toilets=.
##
## An activity of the kit that starts from its button. The firm lends its big rig with twelve occupied toilets on the trailer
## (toilet_crew.gd). They lean when it swerves (toilet_load.gd); one that goes over the side runs after the trailer and leaps
## back in once the player is off the gas for a moment. What makes one swerve and brake is toilet_road.gd's: road works, steel
## plates (one is fun, a second right after it at speed throws them off), joggers who need one, boars that the horn scares.
## Rolls of paper lead the way and put the concert off, which begins without those who are late. In the circle at the concert
## they get off, the doors open, and the result has AGAIN.
##
## It owns the rules: how far the way is driven, how many fell, when it ends. Nothing is paid and nothing saved in this part,
## the rig least of all: however it ends, the player's own car stands where the way begins.

const DialogueTable := preload("res://scripts/dialogue.gd")
const Models := preload("res://scripts/models.gd")
const Crew := preload("res://scripts/toilet_crew.gd")
const Balance := preload("res://scripts/toilet_load.gd")
const Rig := preload("res://scripts/toilet_rig.gd")
const Road := preload("res://scripts/toilet_road.gd")
const Ribbon := preload("res://scripts/road_ribbon.gd")
const Lang := preload("res://scripts/lang.gd")
const Sfx := preload("res://scripts/sfx.gd")

const PLACE := "res://data/toilet_rig.json"
const WORDS := "toilet_run"
const ORANGE := Color("#e9833a")
const DARK := Color("#2a1a10")
const GOLD := Color("#ffd23f")
const RED := Color("#ff5a4a")
const GREEN := Color("#5fd38a")

## The circle at the concert, and from its middle to the truck's when the nose is in it (m).
const RING := 9.0
const NOSE_IN := RING + 2.5
## The way's points stand so far apart (m); further off it than OFF the line stays where it was, and it is taken up again
## within BACK.
const POINT_M := 4.0
const OFF := 16.0
const BACK := 9.0
const TICK := 0.1
const ROUTE_S := 0.5
const BANNER_S := 1.1
## One that lands in the back pushes it down (radians).
const SQUAT := 0.06
## The view as a share of the player's own: a little wider on the way, so that cones and boars are seen in time to brake a
## rig 14 m long, and close over the row at the end.
const VIEW_WAY := 1.12
## At speed it looks LOOK.x m ahead; while somebody runs after the trailer LOOK.y m, back at them. It follows at LOOK_RATE (1/s).
const LOOK := Vector2(8.0, -7.0)
const LOOK_RATE := 2.0
## What the load is stays on the screen so long after the first gas (s), what the drive is about until HINT_S. The others come
## once in a run, for ONCE_S, and only LATER_S after what they are about began: the box would cover the ones who run.
const LOAD_S := 2.5
const HINT_S := 6.0
const ONCE_S := 3.5
const LATER_S := 1.2
const VIEW_END := 0.68
## It looks so far from the row towards the stage (a share of the way).
const STAGE_SHARE := 0.55
## In the circle the rig stands by itself and waits for those who still run, so long at most (s).
const WAIT_S := 9.0
## They get off once it is slower than this (m/s).
const STANDS := 3.0
## The row stands this far to the right of the way (m): on the pavement, where no car drives through it. The view turns to
## its doors in TURN_S, and stands aside for the card by this share of its height.
const ROW_SIDE := 11.0
const TURN_S := 1.4
const CARD_ASIDE := 0.32
## One that fell is on the screen so near the truck (m).
const SEEN := 28.0
## The town's traffic is thinner while the rig is out, this share of it at most; a car near a runner sounds its horn, not more
## often than HONK_S.
const TRAFFIC_MOST := 0.85
const HONK_S := 1.3
const HONK_BOX := Vector3(6.0, 3.0, 9.0)
const ON_CAR := Vector3(1.0, 3.0, 1.0)

## The concert begins so long after the first gas (s). A roll of paper puts it off by PAPER_S, a jogger who got on by RIDER_S;
## for every BUSH_S that it is late one of the queue runs for the bushes, one after the other (BUSH_EACH) when the rig is so near
## (SEEN_M, m) that the player sees it. Who counts at the end is whoever got a
## cabin in time.
const CONCERT_S := 57.0
const PAPER_S := 0.4
const RIDER_S := 3.0
## What was won stands on the card so long (s). Under HURRY_S the card's bar is red.
const WON_S := 1.6
const HURRY_S := 10.0
## The horn, in the nitro's place: boars so near run (m). It rests so long (s), and everybody in the cabins jumps: a push like
## that of a board (m/s²).
const HORN_M := 60.0
const HORN_REST := 3.0
const HORN_JOLT := 11.0
## The brakes hiss when it brakes harder than this (m/s²) at more than HISS_V m/s, not more often than HISS_S.
const HISS_A := 6.0
const HISS_V := 9.0
const HISS_S := 2.5
## Before it starts and just after, somebody inside bangs on a door this often (s).
const KNOCK_S := 0.55
## A second plate so soon after the first (s), at more than ROUGH_KMH, throws the loose ones off: one plate is only fun.
const IN_A_ROW_S := 2.5
const ROUGH_KMH := 65.0
## Who falls within this (s) falls together.
const SPILL_S := 0.3
## Up to so many falls the card calls it a good drive.
const FEW := 5
const BUSH_S := 2.0
const BUSH_EACH := 0.35
const SEEN_M := 90.0
## The band is heard from here on (m before the end).
const HEARD_M := 160.0
## The people inside scream together, not more often than so (s).
const YELL_S := 1.6

enum Stage { NONE, READY, GO, LAST, RESULT }

var stage := Stage.NONE
var crew: Crew
var road: Road
## How often one went over the side in this run, and how long it took (s).
var falls := 0
var took := 0.0
## Until the concert (s), below 0: it has begun.
var left := CONCERT_S
## (from, to) -> bool: nothing solid between.
var clear: Callable = _clear

var _flag := ""
var _way := PackedVector2Array()
var _place := {}
## The way itself, whose metres count. It isn't drawn (F 2026-12-27: no stripes that say where to drive): the cones, the
## signs and the rolls of paper show the way.
var _ribbon: Ribbon
var _m := 0.0
var _first_bend := false
var _off := false
var _sfx: Node
var _sounds: Node
var _police: Node
var _place_car: Callable
var _traffic: Node
var _own := ""
var _was := {}
var _tick_t := 0.0
var _route_t := 0.0
var _banner_t := 0.0
var _honk_t := 0.0
var _side := 0.0
var _yell_t := 0.0
var _look := Vector3.ZERO
var _bush_t := 0.0
var _horn := 0.0
var _hiss_t := 0.0
var _plate_at := -INF
var _spill := 0
var _spill_t := 0.0
var _vip := false
var _jokes := 0
var _pace := 0.0
var _knock_t := 0.0
var _knocks := 0
var _won := 0.0
var _won_t := 0.0
## Hint -> how long it has been wanted in this run (s).
var _wanted := {}
## Every other run has the road's left and right changed over.
var _mirror := false
var _mirrored := false
## The density this run set, and the language its signs are in.
var _thin := 0.0
var _signs_en := false
## How long it has waited in the circle (s), below 0: not there yet.
var _waits := -1.0
## The row at the end: its middle, where its doors look, how far the view has turned to it (0 to 1) and from where (degrees).
var _row := Vector3.ZERO
var _doors := Vector2.ZERO
var _turned := 0.0
var _yaw := 0.0
## --toilets=...:at:M: the run begins at this metre.
var _from := 0.0
var _bot_kmh := 24.0
var _bot_waits := true


func install(ctx: GameCtx) -> bool:
	_flag = ctx.flags.toilets_flag
	if _flag == "0":
		return false
	super(ctx)
	name = "ToiletRun"
	tag = "toilets"
	colour = ORANGE
	dark = DARK
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	call_cool = 0.0
	arrive = RING
	car = ctx.car
	vehicle = ctx.vehicle
	dialogue = ctx.dialogue
	_sfx = ctx.sfx
	_police = ctx.police
	_place_car = ctx.place_car
	_traffic = ctx.traffic
	log_on = _flag != ""
	var parts := _flag.split(":")
	if parts[0] == "bot" and parts.size() > 1 and parts[1].is_valid_float():
		_bot_kmh = float(parts[1])
	_bot_waits = not parts.has("all")
	if parts.has("at"):
		_from = float(parts[parts.find("at") + 1])
	Models.lent_bodies["player_" + Crew.MODEL] = Rig.tractor
	return true


func setup(world: Node3D) -> void:
	super(world)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == tag:
				ask_in.call_deferred())


func joined(ctx: GameCtx) -> void:
	# The tractor is longer than a car: the traffic and the walkers keep off all of it (bus_tour.gd asks for the same).
	for keeps: Array in [[ctx.traffic, "fit_player"], [ctx.life, "fit_car"]]:
		if keeps[0] != null and not ctx.car.refitted.is_connected(Callable(keeps[0], keeps[1])):
			ctx.car.refitted.connect(Callable(keeps[0], keeps[1]))
	_sounds = ctx.city_sounds
	if _flag != "":
		get_tree().create_timer(1.5).timeout.connect(ask_in)


## DEV's button and the flag: it starts unless the player is busy.
func ask_in() -> void:
	if phase != Phase.IDLE:
		return
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		_toast("land_first")
		return
	var why: String = start_blocker.call()
	if why != "":
		_log("refused: %s" % why)
		if _flag != "":
			get_tree().create_timer(1.0).timeout.connect(ask_in)
		else:
			_toast("busy")
		return
	start()


## Nobody phones about it.
func _idle_tick(_dt: float) -> void:
	pass


func _say(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


func _pick(key: String) -> String:
	var w := _say(key)
	return Lang.pick(str(w[0]), str(w[1]))


func _toast(key: String) -> void:
	var w := _say(key)
	hud.toast(str(w[0]), str(w[1]))


# --- the run -----------------------------------------------------------------------------------

func _begin() -> void:
	if crew == null:
		_build()
	else:
		_new_road()
	_own = car.model
	car.set_model(Crew.MODEL)
	if _police != null and "gentle" in _police:
		_was["gentle"] = _police.gentle
		_police.gentle = true
	if _police != null and "off_duty" in _police:
		_police.off_duty = true
	_clear_traffic()
	Sfx.duck("toilets")
	_set_up()


func _build() -> void:
	_place = JSON.parse_string(FileAccess.get_file_as_string(PLACE))
	var place := _place
	_way = smooth(place["way"])
	var world := _beacon.get_parent()
	_ribbon = Ribbon.new()
	world.add_child(_ribbon)
	_ribbon.lay(_way, _ground(_way[0]), map.drive_height)
	crew = Crew.new()
	crew.name = "ToiletCrew"
	world.add_child(crew)
	crew.setup(map.drive_height, func(a: Vector3, b: Vector3) -> bool: return clear.call(a, b))
	_build_road()
	if _traffic != null and _traffic.has_method("overlaps_car_box"):
		crew.car_at = func(at: Vector3) -> bool: return _traffic.overlaps_car_box(Transform3D(Basis.IDENTITY, at + Vector3.UP), ON_CAR)
	crew.fell.connect(_on_fell)
	crew.boarded.connect(_on_boarded)
	crew.tired.connect(func(_i: int) -> void: hud.cue("ping"))
	crew.door_open.connect(_on_door)
	if _sounds != null:
		var stage_at: Vector3 = road.star_place().origin
		_sounds.add_crowd("toilets_band", "rooftop", stage_at, _playing)
		_sounds.add_crowd("toilets_crowd", "murmur", stage_at, _playing)


## The band and its crowd are heard from the arch on.
func _playing() -> bool:
	return phase == Phase.RUN and _ribbon.metres[-1] - _m < HEARD_M


## Built again when the language has changed, for its signs, or the sides change over.
func _new_road() -> void:
	if _signs_en != Lang.is_en() or _mirrored != _mirror:
		road.queue_free()
		_build_road()


## The rows of the data, or the same with left and right changed over. The joggers and the concert stay on the river's side.
func _rows() -> Array:
	var rows: Array = (_place["road"] as Array).duplicate(true)
	if _mirror:
		for r: Dictionary in rows:
			if r["what"] == "works":
				for gate: Array in r["gates"]:
					gate[1] = -float(gate[1])
			elif not r["what"] in ["jogger", "concert"]:
				for key: String in ["from", "side", "sway", "off"]:
					if r.has(key):
						r[key] = -float(r[key])
	return rows


## What stands on the road.
func _build_road() -> void:
	_signs_en = Lang.is_en()
	_mirrored = _mirror
	road = Road.new()
	road.name = "ToiletRoad"
	_beacon.get_parent().add_child(road)
	road.setup(_rows(), _ribbon.spot, map.drive_height)
	road.jolt.connect(func(push: Vector3) -> void: crew.balance.jolt(push))
	road.said.connect(func(key: String) -> void:
		if key != "boars":  # they show themselves
			_shout(_pick(key)))
	road.thump.connect(func(at: Vector3, sound: String) -> void:
		if _sfx != null:
			_sfx.play_at(sound, at))
	road.hopped_on.connect(_on_hopped)
	road.bumped.connect(_on_bumped)
	road.picked.connect(_on_picked)
	road.grouped.connect(func(count: int) -> void: _show_won(count * PAPER_S))


## The data's corner points as a round line with a point about every POINT_M.
static func smooth(points: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in points:
		p.append(Vector2(q[0], q[1]))
	var out := PackedVector2Array([p[0]])
	for i in p.size() - 1:
		var steps := maxi(roundi(p[i].distance_to(p[i + 1]) / POINT_M), 1)
		for k in range(1, steps + 1):
			out.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], float(k) / steps))
	return out


## A run from its beginning: at its beginning, all twelve aboard, the time standing until the first touch.
func _set_up() -> void:
	hud.capture_nitro_taps = true  # the horn has the nitro's place
	hud.consume_nitro_taps()
	stage = Stage.READY
	falls = 0
	took = 0.0
	left = CONCERT_S
	_yell_t = 0.0
	_bush_t = 0.0
	_horn = 0.0
	_won_t = 0.0
	_plate_at = -INF
	_spill = 0
	_jokes = 0
	_wanted.clear()
	_waits = -1.0
	_m = _from
	_off = false
	_first_bend = _m < road.lesson.x and road.lesson.is_finite()
	_tick_t = 0.0
	_route_t = 0.0
	_banner_t = 0.0
	hud.hide_banner()
	hud.set_pedals_hidden(false)
	_put_car()
	crew.visible = true
	crew.reset()
	crew.tick(0.0, car, Vector3.ZERO)
	road.visible = true
	road.reset()
	_aim()
	_show()


## The truck on the way at metre `_m`, facing along it.
func _put_car() -> void:
	var s := _ribbon.spot(_m)
	var d: Vector2 = s[1]
	_place_car.call(s[0], atan2(-d.x, -d.y))
	car.reset_motion()


func _tick(dt: float) -> void:
	if stage == Stage.NONE:
		return
	crew.tick(dt, car, car.vel)
	_yell_t -= dt
	_won_t -= dt
	_horn = maxf(_horn - dt, 0.0)
	var may := stage in [Stage.READY, Stage.GO]
	hud.set_horn(may, 1.0 - _horn / HORN_REST, may and _horn <= 0.0 and road.hears(HORN_M))
	crew.easy = car.throttle < 0.1 or car.get(&"braking") == true
	_knock(dt)
	_hiss(dt)
	_joke(dt)
	var ahead: Vector3 = (car.vel / 20.0).limit_length(1.0) * (LOOK.y if crew.coming() > 0 else LOOK.x) if stage == Stage.GO else Vector3.ZERO
	_look = _look.lerp(ahead, 1.0 - exp(-LOOK_RATE * dt))
	if crew.balance.landed > 0:
		if _sfx != null:
			_sfx.play_at("toilet_land", crew.tail())
		if crew.balance.landed > 5 and car.has_method("squat"):
			car.squat(-SQUAT)
		crew.balance.landed = 0
	_hear()
	if _banner_t > 0.0:
		_banner_t -= dt
		if _banner_t <= 0.0:
			hud.hide_banner()


func _run_tick(dt: float) -> void:
	var taps: int = hud.consume_nitro_taps()
	match stage:
		Stage.READY:
			if taps > 0 and blow() or _touched():
				stage = Stage.GO
				race_committed.emit()
				if _sfx != null and _horn <= 0.0:
					_sfx.play("rig_horn")
				_log("go")
		Stage.GO:
			took += dt
			if taps > 0 or _flag.begins_with("bot") and _m > _ribbon.metres[-1] * 0.5 and road.hears(HORN_M * 0.7):
				blow()
			_side = _beside()
			road.step(dt, car, car.half, crew.frame, Rig.REAR, _m, _side)
			_honk(dt)
			_count_down(dt)
			var end := _ribbon.spot(INF)
			if _waits >= 0.0:
				_waits += dt
			elif _in_ring(end[0]):
				_waits = 0.0
				crew.balance.hold_all(WAIT_S)
				if _sfx != null:
					_sfx.play("truck_air")
			if _waits >= 0.0 and car.vel.length() < STANDS and (crew.coming() == 0 or _waits > WAIT_S):
				_arrive(end[1])
				return
		Stage.LAST:
			road.step_end(dt)
			_turned = minf(_turned + dt / TURN_S, 1.0)
			if crew.unloaded():
				_result()
			return
	_tick_t -= dt
	if _tick_t <= 0.0:
		_tick_t = TICK
		_follow()
		if _first_bend:
			_first_bend = _m < road.lesson.y
			if _first_bend and not _off:
				crew.balance.hold_all(2.0 * TICK)  # Lean through the lesson; later bends can spill the load.
		_show()


## The player's first gas, brake or wheel.
func _touched() -> bool:
	return absf(car.throttle) > 0.05 or absf(car.steer) > 0.05 or car.target_dir != Vector3.ZERO or car.vel.length() > 1.0


## Driving in is enough: the truck then brakes by itself and waits for those who still run.
func _in_ring(end: Vector3) -> bool:
	return Vector2(car.global_position.x - end.x, car.global_position.z - end.z).length() < NOSE_IN and absf(car.global_position.y - end.y) < Crew.LEVEL


## Houses, walls and parapets stop a toilet; the truck itself doesn't.
func _clear(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1, [car.get_rid()])
	return car.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## How far to the right of the way the tractor is (m).
func _beside() -> float:
	var s := _ribbon.spot(_m)
	var d: Vector2 = s[1]
	return Vector2(car.global_position.x - s[0].x, car.global_position.z - s[0].z).dot(Vector2(-d.y, d.x))


func _clock(seconds: float) -> String:
	var s := ceili(maxf(seconds, 0.0))
	return "%d:%02d" % [s / 60, s % 60]


## The concert waits for nobody: the last seconds tick, then the queue thins out.
func _count_down(dt: float) -> void:
	if _waits >= 0.0:
		return
	var was := left
	left -= dt
	hud.tick_clock(left)
	if left > 0.0:
		return
	if was > 0.0:
		_shout(_pick("late"))
		hud.cue("fail")
	_bush_t -= dt
	if _bush_t <= 0.0 and _ribbon.metres[-1] - _m < SEEN_M and _gone() > 0:
		_bush_t = BUSH_EACH
		road.give_up()


## How many of the queue have had enough by now and still stand there.
func _gone() -> int:
	return mini(ceili(-left / BUSH_S), Balance.COUNT) - (Balance.COUNT - road.waiting()) if left < 0.0 else 0


## The cabins knock the harder the more they lean, and the feet of the nearest runner slap.
func _hear() -> void:
	if _sfx == null or not "rattle" in _sfx:
		return
	var on := stage in [Stage.GO, Stage.LAST]
	var pace := clampf(car.vel.length() / 20.0, 0.0, 1.0)
	_sfx.rattle = clampf(0.25 * pace + 0.9 * crew.balance.worst(), 0.0, 1.0) * (1.0 if crew.balance.count() > 0 else 0.0) if on else 0.0
	var near := crew.nearest_coming(crew.tail())
	_sfx.feet = clampf(1.3 - near.distance_to(crew.tail()) / 45.0, 0.0, 1.0) if on and near.is_finite() else 0.0


func _yell() -> void:
	if _yell_t > 0.0 or _sfx == null:
		return
	_yell_t = YELL_S
	_sfx.play_at("toilet_yell", crew.tail())


func _on_bumped() -> void:
	var kmh: float = car.vel.length() * 3.6
	var rough := took - _plate_at < IN_A_ROW_S and kmh > ROUGH_KMH
	_plate_at = took
	crew.balance.hop(rough)
	if car.has_method("squat"):
		car.squat(SQUAT * 1.5)
	_yell()
	if _sfx != null:
		_sfx.play_at("thump_hard", car.global_position)
	Access.buzz(80, 0.8)
	_log("a plate at %d m, %d km/h" % [roundi(_m), roundi(kmh)])


func _on_picked(count: int) -> void:
	if left > 0.0:
		left += PAPER_S
	if _sfx != null:
		_sfx.play("coin", -13.0, 0.9 + 0.05 * (count % 5))


## The card says by how much the concert was put off.
func _show_won(seconds: float) -> void:
	if left <= 0.0:
		return
	_won = seconds
	_won_t = WON_S
	if _sfx != null:
		_sfx.play("coin", -10.0, 1.4)


## The horn. False while it rests.
func blow() -> bool:
	if not stage in [Stage.READY, Stage.GO] or _horn > 0.0:
		return false
	if _sfx != null:
		_sfx.play("rig_horn")
	_blown()
	return true


## The player's own horn (B, L3) does the same; its sound is the car's.
func honk(_at: Vector3) -> void:
	if stage in [Stage.READY, Stage.GO] and _horn <= 0.0:
		_blown()


func _blown() -> void:
	_horn = HORN_REST
	Access.buzz(40, 0.4)
	if stage == Stage.GO:
		crew.balance.jolt(Vector3(HORN_JOLT * (1.0 if _side > 0.0 else -1.0), 0.0, 0.0))
		_log("horn: %d boars run" % road.scare(HORN_M))


## All occupied: before the start and just after it they bang on the doors, one here, one there.
func _knock(dt: float) -> void:
	if stage != Stage.READY and (stage != Stage.GO or took > LOAD_S):
		return
	_knock_t -= dt
	if _knock_t > 0.0:
		return
	_knock_t = KNOCK_S
	_knocks += 1
	crew.knock(_knocks * 5 % Balance.COUNT)
	if _sfx != null:
		_sfx.play_at("thump_soft", crew.frame.origin)


## Several that fall at once are one joke; the star has one of its own when it falls alone.
func _joke(dt: float) -> void:
	_spill_t -= dt
	if _spill == 0 or _spill_t > 0.0:
		return
	_shout(_pick("fell_vip" if _vip and _spill == 1 else "fell_%d" % (_jokes % 3)))
	_jokes += int(not _vip or _spill > 1)
	_spill = 0


func _hiss(dt: float) -> void:
	_hiss_t -= dt
	var v: float = car.vel.length()
	if dt > 0.0 and _hiss_t <= 0.0 and v > HISS_V and (_pace - v) / dt > HISS_A and _sfx != null:
		_hiss_t = HISS_S
		_sfx.play("truck_air")
	_pace = v


## A driver whom a portable toilet overtakes has something to say.
func _honk(dt: float) -> void:
	_honk_t -= dt
	if _honk_t > 0.0 or _sfx == null or not crew.car_at.is_valid():
		return
	for o in crew.toilets:
		if o.state == Crew.State.RUN and _traffic.overlaps_car_box(Transform3D(Basis(Vector3.UP, o.yaw), o.at + Vector3.UP), HONK_BOX):
			_sfx.play_at("horn_double", o.at)
			_honk_t = HONK_S
			return


## The town keeps off the works and the crossing until the rig is there, and there is less of it.
func _clear_traffic() -> void:
	if _traffic == null:
		return
	_traffic.player_tow = Rig.HITCH + Rig.REAR
	var other: Callable = _traffic.keep_out
	_was["keep_out"] = other
	_was["most"] = _traffic.density_most
	_was["density"] = _traffic.density
	_traffic.keep_out = func(p: Vector2) -> bool: return road.keeps_out(p) or (other.is_valid() and other.call(p))
	_traffic.density_most = minf(TRAFFIC_MOST, _traffic.density_most)
	_thin = minf(_traffic.density, _traffic.density_most)
	_traffic.density = _thin


func _give_traffic_back() -> void:
	if _traffic == null or not _was.has("most"):
		return
	_traffic.player_tow = 0.0
	_traffic.keep_out = _was["keep_out"]
	_traffic.density_most = _was["most"]
	if is_equal_approx(_traffic.density, _thin):  # not changed in Settings meanwhile
		_traffic.density = _was["density"]


func _aim() -> void:
	var end: Vector3 = _ribbon.spot(INF)[0]
	set_target(Vector2(end.x, end.z), false, end, RING)
	_target.y = end.y


## Where the truck is on the way: only the stretch round the last metre counts; one who
## left the way takes it up again anywhere further on.
func _follow() -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	var here := _ribbon.nearest(p, _m - 25.0, _m + 70.0)
	if here.y > (BACK if _off else OFF):
		here = _ribbon.nearest(p, 0.0, _ribbon.metres[-1])
	var off := here.y > (BACK if _off else OFF)
	if off and not _off:
		hud.clear_minimap_route(tag)  # target_route.gd leads back to the circle
	_off = off
	if not off:
		_m = here.x


func _show() -> void:
	var end := _ribbon.metres[-1]
	_route_t -= TICK
	if _route_t <= 0.0 and not _off:
		_route_t = ROUTE_S
		var pts := PackedVector2Array([Vector2(car.global_position.x, car.global_position.z)])
		pts.append_array(_way.slice(_ribbon.metres.bsearch(_m)))
		publish_route(pts, colour, tag, PackedInt32Array(), target_position())
	var out := crew.outside()
	var dots := PackedVector2Array()
	var tints := PackedColorArray()
	for at in out:
		dots.append(Vector2(at.x, at.z))
		tints.append(ORANGE)
	hud.set_quest_dots(dots, tints)
	var key := ""
	if _first_bend and _m >= road.lesson.x:
		key = "hint_first_bend"
	elif stage == Stage.READY or took < LOAD_S:
		key = "hint_go"
	elif took < HINT_S:
		key = "hint_drive"
	elif crew.coming() > 0:
		key = _once("hint_wait", LATER_S)
	elif road.asks():
		key = _once("hint_jogger", 0.0)
	elif not out.is_empty():
		key = _once("hint_tired", LATER_S)
	status(_pick("title"), "%d/%d" % [crew.aboard(), Balance.COUNT], _clock(left), _say(key) if key != "" else ["", ""], clampf(_m / end, 0.02, 1.0),
			RED if left < HURRY_S else GREEN, "+%d s" % roundi(_won) if _won_t > 0.0 else "")


## `key` while its time in this run lasts, else nothing.
func _once(key: String, after: float) -> String:
	var t: float = _wanted.get(key, 0.0) + TICK
	_wanted[key] = t
	return key if t > after and t < after + ONCE_S else ""


func _on_fell(i: int) -> void:
	falls += 1
	_yell()
	if _spill == 0:
		_spill_t = SPILL_S
	_spill += 1
	_vip = i == Balance.GOLD
	if _sfx != null:
		_sfx.play_at("scooter_clatter", crew.toilets[i].at)
	Access.buzz(60, 0.6)
	_log("fell: %d at %d m, %d km/h" % [i, roundi(_m), roundi(car.vel.length() * 3.6)])


func _on_boarded(count: int) -> void:
	if car.has_method("squat"):
		car.squat(SQUAT)
	if _sfx != null:
		_sfx.play_at("toilet_land", crew.tail())
	Access.buzz(35, 0.5)
	_log("back: %d" % count)


func _on_hopped() -> void:
	crew.take_in()
	if _sfx != null:
		_sfx.play_at("door_swish", crew.tail())
	Access.buzz(35, 0.5)
	if left > 0.0:
		left += RIDER_S
	_show_won(RIDER_S)
	_log("a jogger got in")


func _on_door(i: int) -> void:
	if i != Balance.GOLD:
		var o := crew.toilets[i]
		get_tree().create_timer(1.1).timeout.connect(func() -> void: road.rush(o.at))
	if _sfx != null:
		_sfx.play_at("door_swish", crew.toilets[i].at)
	if i == Balance.GOLD:
		_shout(_pick("star"))
		if _sfx != null:
			_sfx.play_at("crowd_cheer", crew.toilets[i].at)


func _shout(text: String) -> void:
	hud.show_banner(text, GOLD)
	_banner_t = BANNER_S


func _arrive(ahead: Vector2) -> void:
	stage = Stage.LAST
	hide_status()
	clear_target()
	hud.clear_minimap_route(tag)
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_doors = Vector2(ahead.y, -ahead.x).normalized()
	_turned = 0.0
	var end: Vector3 = _ribbon.spot(INF)[0]
	_row = end - Vector3(_doors.x, 0.0, _doors.y) * ROW_SIDE
	crew.unload(_row, _doors, road.star_place())
	Sfx.duck("toilets_live")
	while _gone() > 0:
		road.give_up()
	if _sfx != null and crew.aboard() > 0:
		_sfx.play_at("rally_cheer", _row)
	hud.set_pedals_hidden(true)
	hud.cue("checkpoint")


func _result() -> void:
	stage = Stage.RESULT
	hud.hide_banner()
	_banner_t = 0.0
	var n := crew.aboard()
	var all := n == Balance.COUNT
	var eased := mini(n, road.waiting())
	var count := _say("count")
	card_ticket = {"big": [count[0] % [eased, Balance.COUNT], count[1] % [eased, Balance.COUNT]], "lines": [[_say("falls"), str(falls)], [_say("riders"), "%d/%d" % [road.riders(), road.joggers.size()]], [_say("spare"), _clock(left)]], "body": true}
	hud.cue("win" if eased > 0 else "fail")
	show_side_card(_say("name"), _say("none" if n == 0 else "empty" if eased == 0 else "bushes" if eased < n else ("some" if not all else ("clean" if falls == 0 else "few" if falls <= FEW else "all"))),
			PackedStringArray(["%s|%s" % _say("again"), "OK"]))
	_log("result: %d of %d, %d in time, %d fell, %d paper, %.1f s, %.1f left" % [n, Balance.COUNT, eased, falls, road.paper, took, left])


func _card_pressed(index: int) -> void:
	Sfx.release("toilets_live")
	if index == 0:
		_mirror = not _mirror
		_new_road()
		_set_up()
	else:
		finish("done")


## A test run leaves by OK.
func _auto_button() -> int:
	return 1


## However it ends: the player's own car where the way begins, no line, no dots, the police as before.
func _ended() -> void:
	if stage == Stage.NONE:
		return
	stage = Stage.NONE
	crew.reset()
	crew.visible = false
	road.reset()
	road.visible = false
	_give_traffic_back()
	_hear()
	Sfx.release("toilets")
	Sfx.release("toilets_live")
	hud.set_horn(false, 1.0, false)
	hud.capture_nitro_taps = false
	hud.consume_nitro_taps()
	_mirror = false
	hud.hide_banner()
	hud.set_pedals_hidden(false)
	hud.clear_minimap_route(tag)
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	if _was.has("gentle"):
		_police.gentle = _was["gentle"]
	if _police != null and "off_duty" in _police:
		_police.off_duty = false
	_was.clear()
	if car.model == Crew.MODEL:
		car.set_model(_own)
	_own = ""
	_m = 0.0
	_put_car()


# --- what the director and main.gd ask ---------------------------------------------------------

func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN:
		return
	if stage in [Stage.LAST, Stage.RESULT] or _waits >= 0.0:
		c.target_dir = Vector3.ZERO
		c.steer = 0.0
		c.throttle = 0.0
		c.nitro_on = false
		c.braking = true
		c.parked = true
	elif _flag.begins_with("bot"):
		_hold_wheel(c)


## The standard view from above (F: "better the standard one"). At the end over the row, left of the card.
func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN:
		return super(focus)
	if not stage in [Stage.LAST, Stage.RESULT]:
		return Vector4(focus.x + _look.x, focus.y, focus.z + _look.z, VIEW_WAY)
	var cam := get_viewport().get_camera_3d()
	var at := _row.lerp(road.star_place().origin, STAGE_SHARE) + Vector3(_doors.x, 0.0, _doors.y) * 2.0
	if cam != null and stage == Stage.RESULT:
		at += Vector3(cam.global_basis.x.x, 0.0, cam.global_basis.x.z).normalized() * cam.size * CARD_ASIDE
	return Vector4(at.x, focus.y, at.z, VIEW_END)


## At the end the view turns to the doors; seen from above it stays.
func turn_view(yaw: float, from_above := false) -> float:
	if phase != Phase.RUN or not stage in [Stage.LAST, Stage.RESULT] or from_above:
		_yaw = yaw
		return yaw
	return rad_to_deg(lerp_angle(deg_to_rad(_yaw), atan2(_doors.x, _doors.y), smoothstep(0.0, 1.0, _turned)))


## The road leads; an arrow and a turn sign would lie over the toilets that lean.
func target_arrow() -> bool:
	return has_target() and _off


## A tree over the road opens over the one that runs, while it is on the screen.
func shows(pos: Vector3) -> Vector3:
	if phase != Phase.RUN:
		return super(pos)
	if stage in [Stage.LAST, Stage.RESULT]:
		return _row
	var at := crew.nearest_coming(pos)
	return at if at.is_finite() and at.distance_to(pos) < SEEN else pos


## Driving into the circle is enough: the car's own help with stopping, and its hint "stop in the ring", have no place here.
func stop_spot() -> Vector3:
	return Vector3.INF


func target_source() -> String:
	return "race"


func quest_name() -> Array:
	return _say("name") if phase == Phase.RUN else []


func grounded() -> Array:
	return _say("no_heli") if phase == Phase.RUN else []


## The tow brings the truck back to the way where it was; nobody falls from that.
func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if stage in [Stage.READY, Stage.GO]:
		_put_car()
		crew.settle()
	return true


func _quit_words() -> Array:
	return _say("quit")


## --toilets=bot: the wheel, the gas and the brake as a player would hold them, along the way at one speed.
func _hold_wheel(c: Node) -> void:
	c.target_dir = Vector3.ZERO
	const AHEAD := 18.0
	var left_m := _ribbon.metres[-1] - _m
	var goal: Vector3 = _ribbon.spot(minf(_m + AHEAD, _ribbon.metres[-1]))[0]
	var dir: Vector2 = _ribbon.spot(_m)[1]
	var swerve := 3.6 if _bot_waits and road.begging() else road.lane(_m + AHEAD)
	goal += Vector3(-dir.y, 0.0, dir.x) * swerve
	var to := Vector2(goal.x - c.global_position.x, goal.z - c.global_position.z)
	var ahead := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
	var most := _bot_kmh / 3.6
	if _bot_waits and road.begging():
		most = minf(most, 16.0)
	if _bot_waits and crew.coming() > 0:
		most = minf(most, 15.0)
	most = minf(most, sqrt(maxf(left_m - 2.0, 0.0) * 24.0))
	var v: float = c.vel.length()
	c.steer = clampf(-ahead.angle_to(to) * 2.4, -1.0, 1.0) if left_m > 2.0 else 0.0
	c.throttle = clampf((most - v) * 0.8, 0.0, 1.0)
	c.braking = v > most + 1.5 or left_m < 3.0
