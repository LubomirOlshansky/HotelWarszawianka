extends SceneTree
## The portable toilets on a big rig (toilet_run.gd, toilet_crew.gd, toilet_load.gd, toilet_road.gd; docs/plans/2026-12-26-toilet-truck.md) on
## the activity kit and the real director; the truck is moved by the check.
##  T1 the words in both languages;
##  T2 the load: pulling away, braking and a slow bend throw nobody, a fast one throws some, the gold one first; the same
##     drive gives the same result at any frame rate; a truck that is put somewhere throws nobody;
##  T3 one that fell comes back along the way the truck drove, not through what stands between, and is never counted twice;
##     left far behind it stops with its dot on the map, and wakes when the truck is near;
##  T4 the end waits for who is still running, not for who gave up; it doesn't come to a truck that drives through the circle;
##     AGAIN has all twelve in the back and nothing of the last run;
##  T5 however it ends, at any stage: the player's own car at the top of the street, no line, no arrow, no dots, no passengers
##     left in the street, the police as before, nothing paid.
##  T6 the road: every gag stands on the way and in reach of the free lane; driven by that lane no cone falls and nobody is
##     lost; straight on, the boards fly; the jogger gets on when the rig is slow beside him and not when it races past;
##     the boars cost toilets at speed and none when the rig waits for them; a steel plate throws all up and none over the
##     side; paper puts the concert off; late, the queue gets shorter; AGAIN puts all of it back; the signs follow the language.
##   godot --headless --path game --script res://tools/check_toilet_run.gd -- --nosave
const RealCar := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const ToiletRun := preload("res://scripts/toilet_run.gd")
const Crew := preload("res://scripts/toilet_crew.gd")
const Balance := preload("res://scripts/toilet_load.gd")
const Rig := preload("res://scripts/toilet_rig.gd")
const Road := preload("res://scripts/toilet_road.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const Lang := preload("res://scripts/lang.gd")

const DT := 1.0 / 30.0
const OWN := "coupe"
const KMH := 1.0 / 3.6
const BANNER_MOST := 12
## A bend 14 m wide throws some at this speed, not all.
const SOME_KMH := 44.0


class FlatMap extends Fakes.FlatMap:
	func drive_height(_x: float, _z: float, _near: float) -> float:
		return 0.0


class Car extends CharacterBody3D:
	var vel := Vector3.ZERO
	var throttle := 0.0
	var steer := 0.0
	var target_dir := Vector3.ZERO
	var half: Vector2 = RealCar.TOILET_RIG_HALF
	var model := OWN
	func set_model(id: String) -> void:
		model = id
	func reset_motion() -> void:
		vel = Vector3.ZERO


class Police extends Node:
	var gentle := false
	var off_duty := false


## What `hold_car` writes to.
class Pedals extends Node:
	var target_dir := Vector3.ONE
	var steer := 1.0
	var throttle := 1.0
	var nitro_on := true
	var braking := false
	var parked := false


var bad: Array[String] = []
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Fakes.Wallet
var _car: Car
var _police: Police
var _q: ToiletRun
## A wall across x 0: nobody passes it (T3).
var _wall := false


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	_words()
	_load()
	_open()
	_coming_back()
	_first_bend()
	_end()
	_road()
	_endings()
	_world.free()
	if bad.is_empty():
		print("check_toilet_run: OK")
	for b in bad:
		print("check_toilet_run: " + b)
	quit(0 if bad.is_empty() else 1)


func _open() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Fakes.Wallet.new()
	_car = Car.new()
	_police = Police.new()
	var sfx := Fakes.Sfx.new()
	var dialogue := Fakes.Dialogue.new()
	var map := FlatMap.new()
	for n: Node in [_hud, _wallet, dialogue, sfx, _car, map, _police]:
		_world.add_child(n)
	var director := Activities.new()
	director.world_free = func() -> bool: return true
	director.wallet = _wallet
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = dialogue
	ctx.sfx = sfx
	ctx.map = map
	ctx.car = _car as CharacterBody3D
	ctx.police = _police
	ctx.vehicle = func() -> Array: return [_car.global_position, 0.0, false, 0.0]
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_car.global_position = at
		_car.rotation.y = yaw
	_q = ToiletRun.new()
	_ok(_q.install(ctx), "it installs")
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_q.clear = func(a: Vector3, b: Vector3) -> bool: return not _wall or a.x * b.x > 0.0 or absf(a.z) > 40.0
	director.add(_q)
	_q.joined(ctx)


# --- the words and the numbers -----------------------------------------------------------------------

func _words() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/toilet_run.gd")
	var tags := ["fell_0", "fell_1", "fell_2", "fell_vip", "all", "some", "none", "clean", "few"]
	for m in RegEx.create_from_string("(?:_say|_pick|_toast)\\(\"([a-z_]+)\"\\)").search_all(src):
		tags.append(m.get_string(1))
	for m in RegEx.create_from_string("\"(hint_[a-z]+)\"").search_all(src):
		tags.append(m.get_string(1))
	for t: String in tags:
		var w := DialogueTable.words(ToiletRun.WORDS, t)
		_ok(str(w[0]) != t and str(w[0]) != "" and str(w[1]) != "", "T1 no words for \"%s\" in both languages" % t)
	# A longer banner finds no room beside the job card on a phone and is never seen (play-test 2026-12-26; measured at 2340x1080).
	for t: String in ["jogger", "jogger_no", "fell_0", "fell_1", "fell_2", "fell_vip", "late"]:
		var w := DialogueTable.words(ToiletRun.WORDS, t)
		_ok(maxi(str(w[0]).length(), str(w[1]).length()) <= BANNER_MOST, "T1 \"%s\" is too long for a banner" % t)
	_ok(RealCar.BORROWED.has(Crew.MODEL), "T1 car.gd does not lend the truck")


## `push` for `seconds`, then as long with none: who fell, in order.
func _drive(push: Vector3, seconds: float, dt := DT, speed := 10.0) -> PackedInt32Array:
	var b := Balance.new()
	var over := PackedInt32Array()
	for part: Array in [[Vector3.ZERO, Balance.HOLD + 0.5], [push, seconds], [Vector3.ZERO, maxf(seconds, 1.5)]]:
		for i in roundi(float(part[1]) / dt):
			over.append_array(b.step(dt, part[0], speed))
	_ok(b.count() + over.size() == Balance.COUNT, "T2 one fell twice, or fell and still stands")
	return over


## A slide into a wall, sideways: the whole speed is gone in one frame.
func _crash(dt: float) -> PackedInt32Array:
	return _drive(Vector3(12.5 / dt, 0, 0), dt, dt)


## The push of a bend `r` metres wide at `kmh`.
static func _bend(kmh: float, r: float) -> Vector3:
	return Vector3(kmh * kmh * KMH * KMH / r, 0.0, 0.0)


func _load() -> void:
	_ok(_drive(Vector3(0, 0, -9.0), 3.0).is_empty(), "T2 pulling away throws somebody off")
	_ok(_drive(Vector3(0, 0, 12.0), 1.5).is_empty(), "T2 braking hard before a bend throws somebody off")
	_ok(_drive(_bend(36, 14.0), 3.0).is_empty(), "T2 a tight bend at 36 km/h throws somebody off")
	_ok(_drive(Vector3(12, 0, 0), 2.0, DT, 3.5).is_empty(), "T2 turning on the spot at 13 km/h throws somebody off")
	var some := _drive(_bend(SOME_KMH, 14.0), 3.0)
	_ok(not some.is_empty() and some.size() < Balance.COUNT and some[0] == Balance.GOLD, "T2 a tight bend at %d km/h throws %s" % [roundi(SOME_KMH), some])
	_ok(_drive(_bend(65, 14.0), 3.0).size() == Balance.COUNT, "T2 a tight bend at 65 km/h leaves somebody standing")
	for dt: float in [1.0 / 120.0, 1.0 / 60.0, 1.0 / 20.0]:
		_ok(_drive(_bend(SOME_KMH, 14.0), 3.0, dt) == some, "T2 at %d frames a second another one falls" % roundi(1.0 / dt))
	var b := Balance.new()
	for i in 90:
		b.step(DT, Vector3.ZERO, 0.0)
	b.settle()
	_ok(not _crash(1.0 / 60.0).is_empty() and _crash(1.0 / 60.0) == _crash(1.0 / 30.0), "T2 a wall at 45 km/h: %s fall at 60 frames a second, %s at 30" % [_crash(1.0 / 60.0), _crash(1.0 / 30.0)])
	_ok(b.step(DT, Vector3(900, 0, 0), 0.0).is_empty(), "T2 the tow throws somebody off")
	for dt: float in [1.0 / 120.0, 1.0 / 30.0]:
		var p := Balance.new()
		for i in roundi(2.0 / dt):
			p.step(dt, Vector3.ZERO, 22.0)
		p.hop()
		var top := 0.0
		var over := 0
		for i in roundi(3.0 / dt):
			over += p.step(dt, Vector3.ZERO, 22.0).size()
			for h in p.high:
				top = maxf(top, h)
		_ok(over == 0 and top > 0.5 and p.high.count(0.0) == Balance.COUNT, "T2 a steel plate on a straight road: %d fell, %.1f m high" % [over, top])
		p.hop(true)
		over = 0
		for i in roundi(3.0 / dt):
			over += p.step(dt, Vector3.ZERO, 22.0).size()
		_ok(over in range(2, 8), "T2 a second plate at speed: %d fell" % over)


# --- the driver ------------------------------------------------------------------------------------

func _tick(seconds := DT) -> void:
	for i in maxi(roundi(seconds / DT), 1):
		_car.global_position += _car.vel * DT
		_q._process(DT)


func _start() -> void:
	_q.ask_in()
	_ok(_q.phase == Activity.Phase.RUN and _car.model == Crew.MODEL and _q.crew.aboard() == Balance.COUNT, "it does not put the player in a full truck")
	_tick(3.0)
	_ok(_q.stage == ToiletRun.Stage.READY and _q.took == 0.0, "the time runs before the player has touched anything")
	_car.throttle = 1.0
	_tick()
	_car.throttle = 0.0
	_ok(_q.stage == ToiletRun.Stage.GO, "the gas does not start it")


## The truck set down at `at`, looking to -Z, with nobody thrown by it.
func _stand(at: Vector3) -> void:
	_car.global_position = at
	_car.rotation.y = 0.0
	_car.vel = Vector3.ZERO
	_q.crew.settle()
	_tick(Balance.HOLD + 0.2)


func _state(i: int) -> int:
	return _q.crew.toilets[i].state


## Throws the gold one off a truck that stands.
func _throw_one() -> void:
	_q.crew.balance.aboard[Balance.GOLD] = false
	_q.crew.balance.lean[Balance.GOLD] = Vector2(Balance.FALL, 0.0)
	_q.crew._throw(Balance.GOLD, _car.vel)
	_ok(_q.crew.aboard() == Balance.COUNT - 1 and _q.crew.coming() == 1, "T3 one fell: %d aboard, %d coming" % [_q.crew.aboard(), _q.crew.coming()])


func _coming_back() -> void:
	_start()
	_stand(Vector3(20, 0, 0))
	# A drive past 40 km/h that ends in a jolt to the side: some fall, and all are back once the truck waits.
	_car.vel = Vector3(0, 0, -12)
	_tick(1.0)
	_car.vel = Vector3(-12, 0, 0)
	_tick(0.5)
	_car.vel = Vector3.ZERO
	_ok(_q.falls > 0 and _q.crew.aboard() == Balance.COUNT - _q.falls, "T3 a jolt: %d fell, %d aboard" % [_q.falls, _q.crew.aboard()])
	_tick(8.0)
	_ok(_q.crew.aboard() == Balance.COUNT and _q.crew.balance.count() == Balance.COUNT and _q.crew.coming() == 0, "T3 the truck waits: %d of 12 are back" % _q.crew.aboard())
	# Round the end of a wall: it runs the truck's own way, never through.
	_wall = true
	_stand(Vector3(20, 0, 0))
	_throw_one()
	_tick(2.4)
	for leg: Array in [[Vector3(0, 0, -9), 5.0], [Vector3(-9, 0, 0), 3.4], [Vector3(0, 0, 9), 4.0]]:
		_car.vel = leg[0]
		for i in roundi(float(leg[1]) / DT):
			var was := _q.crew.toilets[Balance.GOLD].at
			_tick()
			var now := _q.crew.toilets[Balance.GOLD].at
			_ok(was.x * now.x > 0.0 or absf(now.z) > 39.0, "T3 it runs through the wall")
	_car.vel = Vector3.ZERO
	for i in roundi(9.0 / DT):
		var was := _q.crew.toilets[Balance.GOLD].at
		_tick()
		_ok(was.x * _q.crew.toilets[Balance.GOLD].at.x > 0.0 or absf(was.z) > 39.0, "T3 it runs through the wall to the standing truck")
	_ok(_state(Balance.GOLD) == Crew.State.ABOARD, "T3 round the wall it does not come back (state %d)" % _state(Balance.GOLD))
	_wall = false
	# Left behind: it stops with a dot, and wakes.
	_stand(Vector3(20, 0, 0))
	_throw_one()
	_tick(1.2)
	_car.vel = Vector3(0, 0, -45)
	_tick(7.0)
	for i in 60:
		_car.vel = Vector3(0, 0, -45.0 * (1.0 - i / 60.0))
		_tick()
	_ok(_state(Balance.GOLD) == Crew.State.TIRED and _hud.dots == 1, "T3 left behind: state %d, %d dots" % [_state(Balance.GOLD), _hud.dots])
	_car.vel = Vector3.ZERO
	_tick(3.0)
	_ok(_state(Balance.GOLD) == Crew.State.TIRED, "T3 a tired one runs on by itself")
	_stand(_q.crew.toilets[Balance.GOLD].at + Vector3(0, 0, -15))
	_tick(3.0)
	_ok(_state(Balance.GOLD) == Crew.State.ABOARD and _hud.dots == 0, "T3 the truck came back for it: state %d, %d dots" % [_state(Balance.GOLD), _hud.dots])
	_ok(_q.recover_player() and _q.crew.aboard() == Balance.COUNT, "T3 the tow")
	_tick(1.0)
	_ok(_q.crew.aboard() == Balance.COUNT, "T3 the tow throws somebody off")
	_hud.abort_pressed.emit()
	_back("the cross on the way")


# --- the road -----------------------------------------------------------------------------------------

## Drives the rig from metre `from` to metre `to` at `kmh(metre)`, `off(metre)` to the right of the way, like on rails.
func _along(from: float, to: float, kmh: Callable, off: Callable) -> void:
	var m := from
	var put := func(at: float) -> void:
		var s: Array = _q._ribbon.spot(at)
		var d: Vector2 = s[1]
		_car.global_position = s[0] + Vector3(-d.y, 0.0, d.x) * float(off.call(at))
	put.call(m)
	var d0: Vector2 = _q._ribbon.spot(m)[1]
	_car.rotation.y = atan2(-d0.x, -d0.y)
	_car.vel = Vector3.ZERO
	_q._m = m
	_q.crew.settle()
	while m < to:
		var v: float = float(kmh.call(m)) * KMH
		m += v * DT
		var was := _car.global_position
		put.call(m)
		_car.vel = (_car.global_position - was) / DT
		if v > 0.5:
			_car.rotation.y = atan2(-_car.vel.x, -_car.vel.z)
		_q._process(DT)
	_car.vel = Vector3.ZERO


func _row(what: String) -> float:
	for r: Dictionary in _q.road.rows:
		if str(r["what"]) == what:
			return float(r["m"])
	return INF


## The approach warns before the cones steer the truck, and the first bend can lean without a spill.
func _first_bend() -> void:
	_start()
	var m := _row("works")
	var speed := func(_at: float) -> float: return 45.0
	var lead := _q.road.lesson.x + 25.0
	_along(25.0, lead - 2.0, speed, _q.road.lane)
	_ok(_hud.status in _q._say("hint_first_bend") and is_zero_approx(_q.road.lane(lead - 2.0)),
			"T8 the braking cue appears on the straight before the first bend")
	_ok(absf(_q.road.lane(lead + 10.0)) < absf(_q.road.lane(lead + 35.0)), "T8 the first lane change is spread through a longer taper")
	var m0 := _q._m
	for i in 32:
		_q.crew.balance.jolt(Vector3(23.0, 0.0, 0.0))
		_q._m = m0
		_q._process(DT)
	_ok(_q.crew.balance.worst() > 0.6 and _q.falls == 0, "T8 the practice stretch can lean but does not spill")
	_along(m + 34.0, m + 50.0, speed, _q.road.lane)
	_ok(not _q._first_bend and _hud.status not in _q._say("hint_first_bend"), "T8 the warning and protection end before the next gate")
	_hud.abort_pressed.emit()
	_back("after the first bend")


func _road() -> void:
	var got: Array[int] = [0, 0]  # joggers, bumps
	_start()
	_q.road.hopped_on.connect(func() -> void: got[0] += 1)
	_q.road.jolt.connect(func(_p: Vector3) -> void: got[1] += 1)
	var length: float = _q._ribbon.metres[-1]
	for r: Dictionary in _q.road.rows:
		_ok(float(r["m"]) > 30.0 and float(r["m"]) <= length + 1.0, "T6 %s at %s m is not on the way of %d m" % [r["what"], r["m"], roundi(length)])
	var works := _row("works")
	var always := func(kmh: float) -> Callable: return func(_m: float) -> float: return kmh
	_along(works - 40.0, works + 110.0, always.call(38.0), _q.road.lane)
	_ok(got[1] == 0 and _q.falls == 0, "T6 the works by the free lane at 38 km/h: %d bumps, %d fell" % [got[1], _q.falls])
	_along(works - 40.0, works + 110.0, always.call(38.0), func(_m: float) -> float: return 0.0)
	_ok(got[1] > 0, "T6 straight on through the works and no board flies")
	var jog := _row("jogger")
	_q._set_up()
	_begin_go()
	_along(jog - 80.0, jog + 220.0, always.call(88.0), always.call(3.6))
	_ok(got[0] == 0 and _q.road.riders() == 0, "T6 the jogger got on a rig at 88 km/h")
	_q._set_up()
	_begin_go()
	_along(jog - 80.0, jog + 120.0, func(_m: float) -> float: return 55.0 if _q.road.begging() else 80.0, always.call(3.6))
	_ok(got[0] == 1 and _q.road.riders() == 1, "T6 slow beside the jogger, and he did not get on")
	var boars := _row("boars")
	_q._set_up()
	_ok(_q.road.riders() == 0 and _q.road.boars.all(func(a: Road.Animal) -> bool: return a.state == Road.Boar.WAITS), "T6 AGAIN keeps something of the road")
	_begin_go()
	got[1] = 0
	_along(boars - 100.0, boars + 40.0, always.call(75.0), always.call(0.0))
	_ok(got[1] > 0 and _q.falls > 0 and _q.falls < Balance.COUNT, "T6 through the boars at 75 km/h: %d bumps, %d fell" % [got[1], _q.falls])
	_q._set_up()
	_begin_go()
	got[1] = 0
	var gone := func() -> bool: return _q.road.boars.all(func(a: Road.Animal) -> bool:
		return _q.road.rows[a.row]["m"] != boars or a.state in [Road.Boar.BOLTS, Road.Boar.GONE] or a.at.y * a.to > 5.0)
	_along(boars - 100.0, boars - 22.0, always.call(30.0), always.call(0.0))
	for i in roundi(25.0 / DT):
		if gone.call():
			break
		_tick()
	_ok(gone.call(), "T6 the boars never clear the road for a rig that waits")
	_along(boars - 22.0, boars + 40.0, always.call(30.0), always.call(0.0))
	_ok(got[1] == 0 and _q.falls == 0, "T6 it waited for the boars: %d bumps, %d fell" % [got[1], _q.falls])
	_ok(_q.road.paper == 0 and _q.road.rolls() > 0, "T6 paper picked before any was laid in the way")
	_paper()
	_horn()
	_gas()
	_hud.abort_pressed.emit()
	_back("the cross on the road")
	_late()


## Rolls of paper put the concert off; the plates throw all of them up and none over the side.
func _paper() -> void:
	_q._set_up()
	_begin_go()
	var hops: Array[int] = [0, 0]  # plates, groups
	_q.road.bumped.connect(func() -> void: hops[0] += 1)
	_q.road.grouped.connect(func(_count: int) -> void: hops[1] += 1)
	_along(30.0, 260.0, func(_m: float) -> float: return 60.0, func(m: float) -> float: return _q.road.lane(m) + 3.0 * smoothstep(176.0, 214.0, m))
	_ok(hops[1] == 3 and absf(_q.left + _q.took - ToiletRun.CONCERT_S - _q.road.paper * ToiletRun.PAPER_S) < 0.2, "T6 %d whole groups of paper: %.1f s left after %.1f" % [hops[1], _q.left, _q.took])
	_ok(hops[0] == 1 and _q.falls == 0, "T6 %d plates on the right, %d fell" % [hops[0], _q.falls])
	_q._set_up()
	_begin_go()
	_along(200.0, 240.0, func(_m: float) -> float: return 60.0, func(_m: float) -> float: return -3.0)
	_ok(hops[0] == 1, "T6 it flies over a plate that is on the other side")


## The horn: the boars that are on the road run, once, and nobody falls from it on a straight road.
func _horn() -> void:
	var boars := _row("boars")
	_q._set_up()
	_begin_go()
	_along(boars - 100.0, boars - 40.0, func(_m: float) -> float: return 60.0, func(_m: float) -> float: return 0.0)
	_car.vel = -_car.global_basis.z * 60.0 * KMH
	_ok(_q.road.hears(ToiletRun.HORN_M), "T6 no boars to scare")
	_hud.tap_nitro()
	_tick()
	_ok(not _q.blow(), "T6 a finger on the horn does nothing")
	_ok(not _q.road.hears(ToiletRun.HORN_M), "T6 boars walk on after the horn")
	_tick(1.5)
	_ok(_q.falls == 0, "T6 the horn alone throws %d off" % _q.falls)


## Flat out they are left behind; off the gas they come back.
func _gas() -> void:
	for gas: float in [1.0, 0.0]:
		_q._set_up()
		_begin_go()
		_stand(Vector3(20, 0, 0))
		_throw_one()
		_car.throttle = gas
		_car.vel = Vector3(0, 0, -24.0 if gas > 0.5 else -19.0)
		_tick(6.0)
		_ok((_q.crew.aboard() == Balance.COUNT) == (gas < 0.5), "T3 %s: %d aboard after 6 s" % ["on the gas" if gas > 0.5 else "off the gas", _q.crew.aboard()])
	_car.throttle = 0.0
	_car.vel = Vector3.ZERO


## Once the concert has begun the queue gets shorter, one by one, and AGAIN has all of it back. The signs follow the language.
func _late() -> void:
	_start()
	_ok(_q.road.waiting() == Balance.COUNT, "T6 %d wait for %d cabins" % [_q.road.waiting(), Balance.COUNT])
	_q.left = 0.5
	_tick(0.5 + ToiletRun.BUSH_S * 2.5)
	_ok(_q.road.waiting() == Balance.COUNT, "T6 late: they run where nobody sees it")
	_stand(_q._ribbon.spot(_q._ribbon.metres[-1] - 60.0)[0])
	_tick(2.0)
	_ok(_q.road.waiting() < Balance.COUNT - 2 and _q.road.waiting() >= Balance.COUNT - 6, "T6 late: %d still wait" % _q.road.waiting())
	_q._set_up()
	_ok(_q.road.waiting() == Balance.COUNT and _q.left == ToiletRun.CONCERT_S, "T6 AGAIN: %d wait, %.0f s" % [_q.road.waiting(), _q.left])
	_hud.abort_pressed.emit()
	_back("the cross after the gong")
	var was := _q.road
	var spoke := Lang.code
	Lang.code = Lang.PL if Lang.is_en() else Lang.EN
	_start()
	_ok(_q.road != was and _q.road.boars.size() > 0, "T6 the signs keep the language of the run before")
	_hud.abort_pressed.emit()
	_back("the cross in the other language")
	# AGAIN changes left and right over; leaving puts them back.
	_start()
	var from := float(_q.road.rows.filter(func(r: Dictionary) -> bool: return r["what"] == "boars")[0]["from"])
	_q._card_pressed(0)
	_ok(is_equal_approx(float(_q.road.rows.filter(func(r: Dictionary) -> bool: return r["what"] == "boars")[0]["from"]), -from), "T6 AGAIN is the same road")
	_hud.abort_pressed.emit()
	_back("the cross in a mirrored run")
	Lang.code = spoke


func _begin_go() -> void:
	_car.throttle = 1.0
	_tick()
	_car.throttle = 0.0


# --- the end ------------------------------------------------------------------------------------------

func _ring() -> Vector3:
	return _q._ribbon.spot(INF)[0]


func _end() -> void:
	_start()
	_stand(_ring() + Vector3(0, 0, 4))
	_ok(_q.stage != ToiletRun.Stage.GO, "T4 standing in the circle does not end it")
	_tick(Crew.OUT_S + 0.5)
	_ok(_q.stage == ToiletRun.Stage.RESULT and _hud.card != "", "T4 no result")
	_ok(_q.crew.toilets.all(func(o: Crew.One) -> bool: return o.who != null), "T4 somebody did not get out")
	_ok(not _q.has_target() and _hud.dots == 0, "T4 an arrow or dots beside the result")
	_hud.press(0)
	_ok(_q.stage == ToiletRun.Stage.READY and _q.falls == 0 and _q.crew.aboard() == Balance.COUNT and _q.has_target() and not _hud.pedals_hidden
			and _q.crew.toilets.all(func(o: Crew.One) -> bool: return o.who == null and o.state == Crew.State.ABOARD), "T4 AGAIN keeps something of the last run")
	# Through the circle at speed, then with one running, then with one that gave up.
	_car.throttle = 1.0
	_tick()
	_car.throttle = 0.0
	_stand(_ring() + Vector3(0, 0, 30))
	_car.vel = Vector3(0, 0, -10)
	_tick(4.0)
	var pedals := Pedals.new()
	_q.hold_car(pedals)
	_car.vel = Vector3.ZERO
	_tick()
	_ok(_q.stage == ToiletRun.Stage.LAST and pedals.braking and pedals.throttle == 0.0, "T4 driving into the circle does not end it, or the truck rolls on")
	pedals.free()
	_hud.abort_pressed.emit()
	_back("the cross after a fast finish")
	_start()
	_stand(_ring() + Vector3(0, 0, 30))
	_throw_one()
	_car.global_position = _ring()
	_tick(1.0)
	_ok(_q.stage == ToiletRun.Stage.GO, "T4 it ends without the one that is running")
	var held := Pedals.new()
	_q.hold_car(held)
	_ok(held.braking and held.throttle == 0.0, "T4 it drives on past the circle while one is running")
	held.free()
	_tick(8.0)
	_ok(_q.stage == ToiletRun.Stage.LAST and _q.crew.aboard() == Balance.COUNT, "T4 the one that ran is not in the count")
	_hud.abort_pressed.emit()
	_back("the cross as they get off")
	_start()
	_stand(_ring() + Vector3(0, 0, 150))
	_throw_one()
	_tick(1.2)
	_car.global_position = _ring()
	_tick(3.0)
	_ok(_q.stage == ToiletRun.Stage.LAST and _q.crew.aboard() == Balance.COUNT - 1, "T4 it waits for the one that gave up")
	_tick(Crew.OUT_S + 0.5)
	_hud.press(1)
	_back("OK")


func _endings() -> void:
	for stage in [ToiletRun.Stage.READY, ToiletRun.Stage.GO]:
		_q.ask_in()
		_ok(_police.gentle and _police.off_duty, "T5 the police go on during a run")
		_ok(not _q.grounded().is_empty(), "T5 the helicopter may be taken from the truck")
		if stage == ToiletRun.Stage.GO:
			_car.throttle = 1.0
			_tick()
			_car.throttle = 0.0
			_throw_one()
			_tick(0.5)
		_ok(_q.stage == stage, "T5 not at stage %d" % stage)
		_car.global_position = Vector3(500, 0, 500)
		_hud.abort_pressed.emit()
		_back("the cross at stage %d" % stage)
		_tick(1.0)


func _back(how: String) -> void:
	_car.throttle = 0.0
	_car.vel = Vector3.ZERO
	var top: Vector3 = _q._ribbon.spot(0.0)[0]
	_ok(_q.phase == Activity.Phase.IDLE and _q.stage == ToiletRun.Stage.NONE, "T5 %s: it goes on" % how)
	_ok(_car.model == OWN, "T5 %s: the player is left in %s" % [how, _car.model])
	_ok(_car.global_position.distance_to(top) < 1.0, "T5 %s: the player's car is not at the top of the street" % how)
	_ok(not _q.has_target() and not _q.crew.visible and _hud.dots == 0, "T5 %s: the arrow, the toilets or their dots stay" % how)
	_ok(not _hud.pedals_hidden, "T5 %s: the pedals stay away" % how)
	_ok(not _hud.horn[0] and not _hud.capture_nitro_taps, "T5 %s: the horn stays" % how)
	_ok(_q.crew.toilets.all(func(o: Crew.One) -> bool: return o.who == null), "T5 %s: passengers stay in the street" % how)
	_ok(not _police.gentle and not _police.off_duty, "T5 %s: the police are not as before" % how)
	_ok(_wallet.money == 0, "T5 %s: something was paid" % how)
