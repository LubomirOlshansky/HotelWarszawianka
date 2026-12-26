extends SceneTree
## The portable toilets on a truck (toilet_run.gd, toilet_crew.gd, toilet_load.gd; docs/plans/2026-12-26-toilet-truck.md) on
## the activity kit and the real director; the truck is moved by the check.
##  T1 the words in both languages;
##  T2 the load: pulling away, braking and a slow bend throw nobody, a fast one throws some, the gold one first; the same
##     drive gives the same result at any frame rate; a truck that is put somewhere throws nobody;
##  T3 one that fell comes back along the way the truck drove, not through what stands between, and is never counted twice;
##     left far behind it stops with its dot on the map, and wakes when the truck is near;
##  T4 the end waits for who is still running, not for who gave up; it doesn't come to a truck that drives through the circle;
##     AGAIN has all six in the back and nothing of the last run;
##  T5 however it ends, at any stage: the player's own car at the top of the street, no line, no arrow, no dots, no passengers
##     left in the street, the police as before, nothing paid.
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
const Truck := preload("res://scripts/boar_truck.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")

const DT := 1.0 / 30.0
const OWN := "coupe"
const KMH := 1.0 / 3.6


class FlatMap extends Fakes.FlatMap:
	func drive_height(_x: float, _z: float, _near: float) -> float:
		return 0.0


class Car extends CharacterBody3D:
	var vel := Vector3.ZERO
	var throttle := 0.0
	var steer := 0.0
	var target_dir := Vector3.ZERO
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
	_end()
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
	var tags := ["fell_0", "fell_1", "fell_2", "fell_vip", "all", "some", "none", "clean"]
	for m in RegEx.create_from_string("(?:_say|_pick|_toast)\\(\"([a-z_]+)\"\\)").search_all(src):
		tags.append(m.get_string(1))
	for m in RegEx.create_from_string("\"(hint_[a-z]+)\"").search_all(src):
		tags.append(m.get_string(1))
	for t: String in tags:
		var w := DialogueTable.words(ToiletRun.WORDS, t)
		_ok(str(w[0]) != t and str(w[0]) != "" and str(w[1]) != "", "T1 no words for \"%s\" in both languages" % t)
	_ok(RealCar.BORROWED.has(Crew.MODEL) and RealCar.BOAR_TRUCK_HALF == Truck.HALF, "T1 car.gd does not lend the truck")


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
	_ok(_drive(_bend(24, 14.0), 3.0).is_empty(), "T2 a tight bend at 24 km/h throws somebody off")
	_ok(_drive(Vector3(12, 0, 0), 2.0, DT, 3.5).is_empty(), "T2 turning on the spot at 13 km/h throws somebody off")
	var some := _drive(_bend(36, 14.0), 3.0)
	_ok(not some.is_empty() and some.size() < Balance.COUNT and some[0] == Balance.GOLD, "T2 a tight bend at 36 km/h throws %s" % some)
	_ok(_drive(_bend(55, 14.0), 3.0).size() == Balance.COUNT, "T2 a tight bend at 55 km/h leaves somebody standing")
	for dt: float in [1.0 / 120.0, 1.0 / 60.0, 1.0 / 20.0]:
		_ok(_drive(_bend(36, 14.0), 3.0, dt) == some, "T2 at %d frames a second another one falls" % roundi(1.0 / dt))
	var b := Balance.new()
	for i in 90:
		b.step(DT, Vector3.ZERO, 0.0)
	b.settle()
	_ok(not _crash(1.0 / 60.0).is_empty() and _crash(1.0 / 60.0) == _crash(1.0 / 30.0), "T2 a wall at 45 km/h: %s fall at 60 frames a second, %s at 30" % [_crash(1.0 / 60.0), _crash(1.0 / 30.0)])
	_ok(b.step(DT, Vector3(900, 0, 0), 0.0).is_empty(), "T2 the tow throws somebody off")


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
	_q.crew._throw(Balance.GOLD, _car.global_transform, _car.vel)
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
	_ok(_q.crew.aboard() == Balance.COUNT and _q.crew.balance.count() == Balance.COUNT and _q.crew.coming() == 0, "T3 the truck waits: %d of 6 are back" % _q.crew.aboard())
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
	_car.vel = Vector3(0, 0, -20)
	_tick(8.0)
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
	_ok((_q._ribbon._line.mesh as ArrayMesh).get_surface_count() == 0, "T5 %s: the line stays on the road" % how)
	_ok(_q.crew.toilets.all(func(o: Crew.One) -> bool: return o.who == null), "T5 %s: passengers stay in the street" % how)
	_ok(not _police.gentle and not _police.off_duty, "T5 %s: the police are not as before" % how)
	_ok(_wallet.money == 0, "T5 %s: something was paid" % how)
