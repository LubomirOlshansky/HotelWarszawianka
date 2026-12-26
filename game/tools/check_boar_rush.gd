extends SceneTree
## The timed boar round-up (boar_rush.gd, boar_herd.gd, boar_truck.gd; docs/plans/2026-12-26-boar-roundup.md) on the
## activity kit and the real director; the truck is moved by the check.
##  R1 the words in both languages with the right Polish counts, and a seat for every boar;
##  R2 the clock stands until the player's first touch; a boar counts once, no two take one seat, and none leaps
##     through a wall or from another level;
##  R3 the horn: it rests, the whole rave comes to one honk, the one that fell over at yoga comes too, a call runs out;
##  R4 whoever is in the air at the end of the time still counts, nobody is caught after it, and AGAIN empties all;
##  R5 however it ends, at any stage (the cross, OK, the time): the player's own car at the start, no horn, no dots, no
##     arrow, the police as before, nothing paid.
##   godot --headless --path game --script res://tools/check_boar_rush.gd -- --nosave
const RealCar := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const Herd := preload("res://scripts/boar_herd.gd")
const Truck := preload("res://scripts/boar_truck.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")

const DT := 1.0 / 30.0
const OWN := "coupe"
const FAR := Vector3(-1500, 0, 400)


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


class Traffic extends Node3D:
	var police_target := 3


var bad: Array[String] = []
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Fakes.Wallet
var _car: Car
var _police: Police
var _traffic: Traffic
var _q: BoarRush
var _open_air := true
var _landings := 0


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	_open()
	_words()
	_catching()
	_horn()
	_time()
	_endings()
	_world.free()
	if bad.is_empty():
		print("check_boar_rush: OK")
	for b in bad:
		print("check_boar_rush: " + b)
	quit(0 if bad.is_empty() else 1)


func _open() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Fakes.Wallet.new()
	_car = Car.new()
	_police = Police.new()
	_traffic = Traffic.new()
	var sfx := Fakes.Sfx.new()
	var dialogue := Fakes.Dialogue.new()
	var map := FlatMap.new()
	for n: Node in [_hud, _wallet, dialogue, sfx, _car, map, _police, _traffic]:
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
	ctx.traffic = _traffic
	ctx.vehicle = func() -> Array: return [_car.global_position, 0.0, false, 0.0]
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_car.global_position = at
		_car.rotation.y = yaw
	_q = BoarRush.new()
	_ok(_q.install(ctx), "it installs")
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_q.clear = func(_a: Vector3, _b: Vector3) -> bool: return _open_air
	director.add(_q)
	_q.joined(ctx)


# --- the driver ------------------------------------------------------------------------------------

func _tick(seconds := DT) -> void:
	for i in maxi(roundi(seconds / DT), 1):
		_q._process(DT)


func _start() -> void:
	_q.ask_in()
	_ok(_q.phase == Activity.Phase.RUN and _car.model == Truck.MODEL, "it does not put the player in the truck")
	if not _q.herd.landed.is_connected(_count):
		_q.herd.landed.connect(_count)
	_landings = 0


func _count(_n: int, _kind: int) -> void:
	_landings += 1


## Off with the first touch of the gas, far from everybody.
func _go() -> void:
	_car.global_position = FAR
	_car.throttle = 1.0
	_tick()
	_ok(_q.stage == BoarRush.Stage.GO, "the gas does not start the clock")


func _group(id: String) -> Array[int]:
	var out: Array[int] = []
	for i in _q.herd.boars.size():
		if str((_q._place["groups"][_q.herd.boars[i].group] as Dictionary)["id"]) == id:
			out.append(i)
	return out


func _seats_ok(where: String) -> void:
	var seen := {}
	for b in _q.herd.boars:
		if b.seat >= 0:
			_ok(not seen.has(b.seat), "R2 %s: two boars on seat %d" % [where, b.seat])
			seen[b.seat] = true
	_ok(_landings == _q.herd.aboard(), "R2 %s: %d landed, %d are aboard" % [where, _landings, _q.herd.aboard()])


# --- the rules -------------------------------------------------------------------------------------

func _words() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/boar_rush.gd")
	var find := RegEx.create_from_string("(?:_say|_pick|_toast)\\(\"([a-z_]+)\"")
	var tags := ["hint_go", "hint_horn", "hint_near", "all", "none", "some", "many"]
	for m in find.search_all(src):
		tags.append(m.get_string(1))
	for t: String in tags:
		var w := DialogueTable.words(BoarRush.WORDS, t)
		_ok(str(w[0]) != t and str(w[0]) != "" and str(w[1]) != "", "R1 no words for \"%s\" in both languages" % t)
	for row: Array in [[1, "1 DZIK"], [2, "2 DZIKI"], [5, "5 DZIKÓW"], [8, "8 DZIKÓW"], [12, "12 DZIKÓW"], [23, "23 DZIKI"], [0, "0 DZIKÓW"]]:
		_ok(BoarRush.boars_words(row[0])[0] == row[1], "R1 %d is called \"%s\"" % [row[0], BoarRush.boars_words(row[0])[0]])
	_ok(RealCar.BORROWED.has(Truck.MODEL) and RealCar.BOAR_TRUCK_HALF == Truck.HALF, "R1 car.gd does not lend the truck, or with another size")
	var n := 0
	for g: Dictionary in _q._place["groups"]:
		n += (g["boars"] as Array).size()
	_ok(n <= Truck.SEATS.size(), "R1 %d boars for %d seats" % [n, Truck.SEATS.size()])


func _catching() -> void:
	_start()
	_tick(3.0)
	_ok(_q.stage == BoarRush.Stage.READY and is_equal_approx(_q.left, _q.seconds), "R2 the clock runs before the player has touched anything")
	_go()
	var herd := _q.herd
	var one := herd.boars[_group("first")[0]].at
	_open_air = false
	_car.global_position = one + Vector3(3, 0, 0)
	_tick(1.0)
	_ok(herd.aboard() == 0 and not herd.leaping(), "R2 a boar leaps through a wall")
	_open_air = true
	_car.global_position = one + Vector3(3, 5, 0)
	_tick(1.0)
	_ok(herd.aboard() == 0, "R2 a boar leaps to another level")
	_car.global_position = one + Vector3(3, 0, 0)
	_tick(1.5)
	_ok(herd.aboard() == 1, "R2 beside the first boar for 1.5 s: %d aboard" % herd.aboard())
	_tick(1.0)
	_seats_ok("the first")
	_ok(not herd.take(_group("first")[0]), "R2 a boar aboard is caught again")
	_car.global_position = herd.boars[_group("rave")[1]].at
	_tick(1.5)
	_seats_ok("four at once")
	_car.global_position = herd.boars[_group("yoga")[1]].at
	_tick(2.0)
	_seats_ok("all")
	_ok(herd.aboard() == 8 and _q.stage in [BoarRush.Stage.LAST, BoarRush.Stage.RESULT] and _q.left > 0.0, "R2 all aboard does not end the try")
	_tick(2.0)
	_ok(_q.stage == BoarRush.Stage.RESULT and _q.best == 8, "R2 a full truck brings no result")
	_hud.press(1)
	_back("OK after a full truck")


func _horn() -> void:
	_start()
	_go()
	var herd := _q.herd
	_ok(_hud.horn[0], "R3 no horn in the truck")
	_ok(_q.blow(), "R3 the horn does not sound")
	_ok(not _q.blow(), "R3 the horn does not rest")
	_tick(BoarRush.HORN_REST + 0.1)
	# From the edge of the rave: one hears it, all come.
	var rave := _group("rave")
	var dj := herd.boars[rave[0]].at
	_car.global_position = dj + Vector3(0, 0, -(BoarRush.HORN_M - 0.5))
	_q.blow()
	for i in rave:
		_ok(herd.boars[i].state == Herd.State.COME, "R3 at the rave %d stays when the horn sounds" % i)
	_tick(3.0)
	_ok(herd.aboard() == 4, "R3 one honk at the rave brings %d of 4" % herd.aboard())
	_tick(BoarRush.HORN_REST)
	var yoga := _group("yoga")
	_car.global_position = herd.boars[yoga[1]].at + Vector3(12, 0, 0)
	_tick()
	_q.blow()
	_tick(1.5)
	_ok(herd.boars[yoga[2]].state != Herd.State.ABOARD and herd.boars[yoga[0]].state == Herd.State.ABOARD, "R3 the one that fell over is not the last")
	_tick(1.5)
	_ok(herd.aboard() == 7, "R3 yoga's horn: %d aboard of 7" % herd.aboard())
	# Called and left behind: it stands and waits, and hears the next one.
	_tick(BoarRush.HORN_REST)
	var b := herd.boars[_group("first")[0]]
	_car.global_position = b.at + Vector3(15, 0, 0)
	_q.blow()
	_tick()
	_car.global_position = FAR
	_tick(Herd.COME_S + 0.5)
	_ok(b.state == Herd.State.ACT and herd.hearing(b.at, 5.0) == 1, "R3 a call that ran out leaves the boar deaf")
	_hud.abort_pressed.emit()
	_tick()
	_back("the cross with seven aboard")


func _time() -> void:
	_start()
	_car.throttle = 0.0
	_q.honk(_car.global_position)
	_tick()
	_ok(_q.stage == BoarRush.Stage.GO, "R2 the horn calls boars before the clock runs")
	_hud.abort_pressed.emit()
	_back("the cross after a first horn")
	_start()
	_go()
	var herd := _q.herd
	_q.left = 0.1
	_car.global_position = herd.boars[_group("first")[0]].at + Vector3(2, 0, 0)
	_tick(0.2)
	_ok(_q.stage == BoarRush.Stage.LAST and herd.leaping(), "R4 the time does not end the try")
	_car.global_position = herd.boars[_group("rave")[1]].at
	_tick(3.0)
	_ok(_q.stage == BoarRush.Stage.RESULT and herd.aboard() == 1, "R4 %d aboard: the one in the air counts, nobody after it" % herd.aboard())
	_ok(not _q.has_target(), "R4 an arrow to the boars left behind stays beside the result card")
	_hud.press(0)
	_car.throttle = 0.0
	_ok(_q.stage == BoarRush.Stage.READY and herd.aboard() == 0 and is_equal_approx(_q.left, _q.seconds) and _car.model == Truck.MODEL,
			"R4 AGAIN does not begin a new try")
	_landings = 0
	_tick(1.0)
	_go()
	_car.global_position = herd.boars[_group("rave")[1]].at
	_tick(1.5)
	_ok(herd.aboard() == 4, "R4 after AGAIN the rave gives %d of 4: seats of the last try are still taken" % herd.aboard())
	_seats_ok("after AGAIN")
	_q.left = 0.05
	_tick(3.0)
	_hud.press(1)
	_back("OK after the time")


func _endings() -> void:
	for stage in [BoarRush.Stage.READY, BoarRush.Stage.GO, BoarRush.Stage.LAST]:
		_start()
		_car.throttle = 0.0
		_ok(_police.gentle and _police.off_duty and _traffic.police_target == 0 and get_nodes_in_group(BoarRush.GROUP).size() == 1,
				"R5 the police and the town's own boars go on during a run")
		_ok(not _q.grounded().is_empty(), "R5 the helicopter may be taken from the truck")
		if stage != BoarRush.Stage.READY:
			_go()
		if stage == BoarRush.Stage.LAST:
			_q.left = 0.01
			_tick()
		_ok(_q.stage == stage, "R5 not at stage %d" % stage)
		_car.global_position = FAR
		_hud.abort_pressed.emit()
		_back("the cross at stage %d" % stage)
		_tick(1.0)


func _back(how: String) -> void:
	_car.throttle = 0.0
	var at := Vector2(_q._place["start"][0], _q._place["start"][1])
	_ok(_q.phase == Activity.Phase.IDLE and _q.stage == BoarRush.Stage.NONE, "R5 %s: it goes on" % how)
	_ok(_car.model == OWN, "R5 %s: the player is left in %s" % [how, _car.model])
	_ok(Vector2(_car.global_position.x, _car.global_position.z).distance_to(at) < 1.0, "R5 %s: the player's car is not at the start" % how)
	_ok(not _hud.horn[0] and not _hud.capture_nitro_taps, "R5 %s: the horn stays" % how)
	_ok(not _q.has_target() and not _q.herd.visible, "R5 %s: the arrow or the herd stays" % how)
	_ok(not _police.gentle and not _police.off_duty and _traffic.police_target == 3, "R5 %s: the police are not as before" % how)
	_ok(get_nodes_in_group(BoarRush.GROUP).is_empty(), "R5 %s: the town's own boars stay away" % how)
	_ok(_wallet.money == 0 and _wallet.payments.is_empty(), "R5 %s: something was paid" % how)
