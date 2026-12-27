extends SceneTree
## The timed boar round-up (boar_rush.gd, boar_herd.gd, boar_trailer.gd; docs/plans/2026-12-26-boar-roundup.md) on the
## activity kit and the real director; the car is moved by the check.
##  R1 the words in both languages with the right Polish counts, no trick without its move;
##  R2 the clock stands until the player's first touch; a boar counts once, no two take one seat, and none leaps
##     through a wall or from another level;
##  R3 the horn: it rests, the whole rave comes to one honk, the one that fell over at yoga comes too, a call runs out;
##  R4 whoever is in the air at the end of the time still counts, nobody is caught after it, and AGAIN empties all;
##  R5 however it ends, at any stage (the cross, OK, the time): the player's own car at the start, no horn, no dots, no
##     arrow, the police as before, nothing paid by the cross.
##  R6 a group caught whole comes back only while the truck is away; the tower takes every seat once, layer by layer, and
##     only a full one ends the try early; the stall flies once;
##  R7 the result pays by the boar, the first try and a better one get more, a worse one never lowers the record;
##  R8 for players: closed until FOR_ALL; open, the circle, the trailer, the mark and the QUESTS row stand together, the
##     button asks, nothing of them during a run or over another quest.
##  R9 the trailer: it hangs on the hitch in every bend, folds no further than FOLD, backing up straightens it, a car put
##     elsewhere has it straight behind; it goes round a lamp and never holds the car; every car drives alike with it.
##  R10 the jokes between the groups: not marked on the map, their boars can be caught, the people get out of the car's way
##     from any side and are there again with their boar on AGAIN; the four fit the boxes there are; nothing left after.
##  R11 a hard turn throws off a few, the topmost first, and frees their seats; a soft one and a short jerk nobody; they run
##     after the trailer on its own way and are aboard again once it is slow; who can't keep up sulks, is not on the map, and
##     still hears the horn; none falls where a wall is.
##   godot --headless --path game --script res://tools/check_boar_rush.gd -- --nosave
const RealCar := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const StartCircle := preload("res://scripts/start_circle.gd")
const Herd := preload("res://scripts/boar_herd.gd")
const Gags := preload("res://scripts/boar_gags.gd")
const Trailer := preload("res://scripts/boar_trailer.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")

const Lang := preload("res://scripts/lang.gd")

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
	var tow_top := 0.0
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
var _paid := 0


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
	_tower()
	_money()
	_street()
	_jokes()
	_overboard()
	_towing()
	await _round_a_lamp()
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
	ctx.vehicle = func() -> Array: return [_car.global_position, 0.0, false, _kmh]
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

## The car's speed as the activities are told it (km/h).
var _kmh := 0.0


func _tick(seconds := DT) -> void:
	for i in maxi(roundi(seconds / DT), 1):
		_q._process(DT)


func _start() -> void:
	_q.ask_in()
	_ok(_q.phase == Activity.Phase.RUN and _car.model == OWN and _car.tow_top > 0.0 and _q._trailer.visible, "R9 the trailer is not on the player's own car")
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


func _aboard(id: String) -> int:
	return _group(id).filter(func(i: int) -> bool: return _q.herd.boars[i].state == Herd.State.ABOARD).size()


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
	var tags := ["hint_go", "hint_horn", "hint_near", "all", "none", "some", "many", "offer", "pill", "name", "best", "best_time", "new_best"]
	for m in find.search_all(src):
		tags.append(m.get_string(1))
	for t: String in tags:
		var w := DialogueTable.words(BoarRush.WORDS, t)
		_ok(str(w[0]) != t and str(w[0]) != "" and str(w[1]) != "", "R1 no words for \"%s\" in both languages" % t)
	for row: Array in [[1, "1 DZIK"], [2, "2 DZIKI"], [5, "5 DZIKÓW"], [8, "8 DZIKÓW"], [12, "12 DZIKÓW"], [23, "23 DZIKI"], [0, "0 DZIKÓW"]]:
		_ok(BoarRush.boars_words(row[0])[0] == row[1], "R1 %d is called \"%s\"" % [row[0], BoarRush.boars_words(row[0])[0]])
	var herd_src := FileAccess.get_file_as_string("res://scripts/boar_herd.gd")
	for g: Dictionary in _q._place["groups"]:
		for b: Dictionary in g["boars"]:
			_ok(b["trick"] == "stand" or herd_src.contains("\"%s\"" % b["trick"]), "R1 boar_herd.gd has no trick \"%s\"" % b["trick"])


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
	_seats_ok("eight")
	_ok(herd.aboard() == 8 and _q.stage == BoarRush.Stage.GO, "R2 %d aboard of 8, or the try ends with the back full" % herd.aboard())
	_hud.abort_pressed.emit()
	_back("the cross with eight aboard")


func _horn() -> void:
	_start()
	_go()
	var herd := _q.herd
	_ok(_hud.horn[0], "R3 no horn with the trailer")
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
	_ok(_aboard("rave") == 4, "R3 one honk at the rave brings %d of 4" % _aboard("rave"))
	_tick(BoarRush.HORN_REST)
	var yoga := _group("yoga")
	_car.global_position = herd.boars[yoga[1]].at + Vector3(12, 0, 0)
	_tick()
	_q.blow()
	_tick(1.5)
	_ok(herd.boars[yoga[2]].state != Herd.State.ABOARD and herd.boars[yoga[0]].state == Herd.State.ABOARD, "R3 the one that fell over is not the last")
	_tick(1.5)
	_ok(_aboard("yoga") == 3, "R3 yoga's horn: %d aboard of 3" % _aboard("yoga"))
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
	_ok(_q.stage == BoarRush.Stage.READY and herd.aboard() == 0 and is_equal_approx(_q.left, _q.seconds) and _q._trailer.visible,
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
		_ok(not _q.grounded().is_empty(), "R5 the helicopter may be taken with the trailer on")
		if stage != BoarRush.Stage.READY:
			_go()
		if stage == BoarRush.Stage.LAST:
			_q.left = 0.01
			_tick()
		_ok(_q.stage == stage, "R5 not at stage %d" % stage)
		_car.global_position = FAR
		_paid = _wallet.money
		_hud.abort_pressed.emit()
		_back("the cross at stage %d" % stage)
		_tick(1.0)


func _back(how: String) -> void:
	_car.throttle = 0.0
	var at := Vector2(_q._place["start"][0], _q._place["start"][1])
	_ok(_q.phase == Activity.Phase.IDLE and _q.stage == BoarRush.Stage.NONE, "R5 %s: it goes on" % how)
	_ok(_car.model == OWN and _car.tow_top == 0.0 and not _q._trailer.visible, "R5 %s: the trailer stays on the car" % how)
	_ok(Vector2(_car.global_position.x, _car.global_position.z).distance_to(at) < 1.0, "R5 %s: the player's car is not at the start" % how)
	_ok(not _hud.horn[0] and not _hud.capture_nitro_taps, "R5 %s: the horn stays" % how)
	_ok(not _q.has_target() and not _q.herd.visible, "R5 %s: the arrow or the herd stays" % how)
	_ok(not _police.gentle and not _police.off_duty and _traffic.police_target == 3, "R5 %s: the police are not as before" % how)
	_ok(get_nodes_in_group(BoarRush.GROUP).is_empty(), "R5 %s: the town's own boars stay away" % how)
	_ok(not how.begins_with("the cross") or _wallet.money == _paid, "R5 %s: something was paid" % how)
	_paid = _wallet.money


# --- the mission -----------------------------------------------------------------------------------

func _tower() -> void:
	_start()
	_go()
	var herd := _q.herd
	var all := herd.boars.size()
	_car.global_position = herd.boars[_group("rave")[1]].at
	_tick(Herd.BACK_S + 3.0)
	_ok(herd.boars.size() == all and herd.aboard() == 4, "R6 the rave comes back under the player's eyes")
	_car.global_position = FAR
	# A new instance count wipes the whole MultiMesh, so it may only change where the frame is drawn (27 Dec: the tower
	# blinked each time a group came back).
	var drawn := herd._mm.instance_count
	_ok(herd.refill(DT, FAR) == 4 and herd._mm.instance_count == drawn, "R6 every boar is gone for a frame when a group comes back")
	_tick(0.5)
	_ok(herd._mm.instance_count == herd.boars.size(), "R6 %d boars drawn of %d" % [herd._mm.instance_count, herd.boars.size()])
	_ok(herd.boars.size() == all + 4 and _group("rave").size() == 8, "R6 a rave caught whole does not come back")
	_tick(Herd.BACK_S + 1.0)
	_ok(herd.boars.size() == all + 4, "R6 a group that dances comes again")
	var seats := herd.seats.size()
	var layer := 0
	for round_no in 12:
		if herd.aboard() == seats:
			break
		for i in herd.boars.size():
			if herd.take(i):
				var l := int(herd.seats[herd.boars[i].seat]["layer"])
				_ok(l >= layer, "R6 a boar goes under those who already stand")
				layer = l
		_q.left = 20.0
		_tick(Herd.BACK_S + 1.0)
	_landings = herd.aboard()
	_seats_ok("the tower")
	_ok(herd.aboard() == seats and _q.stage == BoarRush.Stage.RESULT and _q.left > 0.0, "R6 %d of %d in the tower, stage %d" % [herd.aboard(), seats, _q.stage])
	_ok(float(_q.record()["s"]) > 0.0 and int(_q.record()["n"]) == seats, "R7 a full tower is not kept with its time")
	_hud.press(0)
	_car.throttle = 0.0
	_ok(herd.boars.size() == all, "R6 AGAIN leaves the boars of the last try")
	_go()
	var hits := [0]
	herd.smashed.connect(func(_at: Vector3) -> void: hits[0] += 1)
	var stall := herd.boars[_group("queue")[0]].home + Vector3(0, 0, -3.4)
	herd.crash(stall, Vector3(0, 0, -1))
	_ok(hits[0] == 0, "R6 a crawling car breaks the stall")
	herd.crash(stall, Vector3(0, 0, -12))
	herd.crash(stall, Vector3(0, 0, -12))
	_ok(hits[0] == 1, "R6 the stall breaks %d times" % hits[0])
	_tick(4.0)
	var set_of := herd.boars[_group("queue")[0]].group
	for th: Herd.Thing in herd._things:
		_ok(th.set_of != set_of or th.vel == Vector3.ZERO and th.xf.origin.y > 0.0, "R6 a piece of the stall flies on or lies in the ground")
	for i in _group("queue"):
		herd.take(i)
	_tick(Herd.BACK_S + 1.0)
	for th: Herd.Thing in herd._things:
		_ok(th.set_of != set_of or th.breaks and th.xf == th.stood, "R6 the queue comes back to a broken stall")
	_paid = _wallet.money
	_hud.abort_pressed.emit()
	_back("the cross after the stall")


## A try that ends with the group `id` aboard: what it paid.
func _try_with(id: String) -> int:
	_start()
	_go()
	var had := _wallet.money
	if id != "":
		_car.global_position = _q.herd.boars[_group(id)[mini(1, _group(id).size() - 1)]].at
		_tick(1.5)
	_q.left = 0.05
	_tick(3.0)
	_ok(_q.stage == BoarRush.Stage.RESULT, "R7 no result")
	_hud.press(1)
	_back("OK with " + id)
	return _wallet.money - had


func _money() -> void:
	var pay: Dictionary = _q._place["pay"]
	_wallet.keep.clear()
	_ok(_try_with("") == 0 and int(_q.record()["runs"]) == 1, "R7 a try with nobody pays")
	_wallet.keep.clear()
	_ok(_try_with("first") == int(pay["boar"]) + int(pay["first"]), "R7 the first try's pay")
	_ok(_try_with("rave") == 4 * int(pay["boar"]) + int(pay["best"]), "R7 a better try's pay")
	_ok(_try_with("first") == int(pay["boar"]), "R7 a worse try's pay")
	_ok(int(_q.record()["n"]) == 4 and int(_q.record()["runs"]) == 3, "R7 the record after 1, 4 and 1 is %s" % _q.record())


func _street() -> void:
	var at := _q._start_at()
	_car.global_position = Vector3(at.x, 0, at.y)
	_tick(0.5)
	if not BoarRush.FOR_ALL:
		_ok(_q.quest_entries().is_empty() and _q._parked == null and _hud.pill == "", "R8 the round-up stands in the street for players")
	_q._flag = "spot"
	_tick(0.5)
	_ok(_q.quest_entries().size() == 1 and _q._parked != null and _hud.pill == BoarRush.PILL, "R8 at its circle: no row, no trailer or no button")
	var was := Lang.code
	for c: String in [Lang.PL, Lang.EN]:
		Lang.set_code(c)
		_tick(0.5)
		_ok(_mark_name() == _q._pick("name"), "R8 the map mark keeps the old language")
	Lang.set_code(was)
	_tick(0.5)
	_hud.quest_on = func() -> bool: return true
	_tick(0.5)
	_ok(_q._parked == null and _hud.pill == "", "R8 the circle stays over another quest")
	_hud.quest_on = Callable()
	_tick(0.5)
	_hud.context_pressed.emit(BoarRush.PILL)
	_ok(_q.phase == Activity.Phase.OFFER, "R8 the button does not ask")
	_hud.press(0)
	_tick()
	_ok(_q.phase == Activity.Phase.RUN and _q._parked == null and _hud.pill == "", "R8 GO does not start it, or the parked trailer stays")
	_paid = _wallet.money
	_hud.abort_pressed.emit()
	_back("the cross after the circle")
	# Driven into at speed (start_circle.gd): picked on the map it begins, by chance it only asks.
	for picked: bool in [true, false]:
		_q.starts = StartCircle.new()
		if picked:
			_q.starts.aim(at)
		_kmh = 60.0
		_car.global_position = Vector3(at.x + 20.0, 0, at.y)
		_tick(0.5)
		_ok(_q.phase == Activity.Phase.IDLE, "R8 it begins 20 m from its circle (picked %s)" % picked)
		_car.global_position = Vector3(at.x, 0, at.y)
		_tick(0.5)
		_ok(_q.phase == (Activity.Phase.RUN if picked else Activity.Phase.OFFER), "R8 driven into at 60 km/h, picked %s: phase %s" % [picked, _q.phase])
		if picked:
			_paid = _wallet.money
			_hud.abort_pressed.emit()
			_back("the cross after a picked start")
		else:
			_hud.press(1)
	_kmh = 0.0
	_q._flag = ""


func _mark_name() -> String:
	var own: Array = _hud.markers.owned(_q.tag)
	return "" if own.is_empty() else str(own[0].get("name", own[0].get("extra", {}).get("name", "")))


# --- the trailer -----------------------------------------------------------------------------------

## How far the coupling is from the hitch behind the car (m, seen from above), and how far it is folded (radians).
## R10. The cars of the check drive on open ground, 18 m/s, from every side and at every moment of the joke.
func _jokes() -> void:
	_start()
	_go()
	var all: Array = _q._place["groups"]
	var jokes: Array[String] = []
	for i in all.size():
		if (all[i] as Dictionary).has("gag"):
			jokes.append(str(all[i]["id"]))
			_ok(str(all[i]["gag"]) in Gags.TRICKS and str(all[i]["boars"][0]["trick"]) == str(all[i]["gag"]), "R10 %s: people and boar tell two jokes" % all[i]["id"])
			_ok(not _q.herd.groups_left().any(func(g: Array) -> bool: return g[1] == i), "R10 %s is marked on the map" % all[i]["id"])
	_ok(jokes.size() == _q._gags.gags.size() and not jokes.is_empty(), "R10 %d jokes in the data, %d with people" % [jokes.size(), _q._gags.gags.size()])
	var gags: Gags = _q._gags
	var here := _q.herd.performing()
	for g in gags.gags:
		for turn in 8:
			for beat in 5:
				var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * turn / 8.0)
				var clock := 20.0 + beat * 1.37 + turn * 0.31
				gags.tick(DT, clock, here, [FAR])
				g.aside.fill(Vector3.ZERO)
				gags.tick(DT, clock, here, [g.at + Vector3(0, 0, 60)])
				var at := g.feet[0] - dir * 30.0
				for i in 80:
					at += dir * 18.0 * DT
					clock += DT
					gags.tick(DT, clock, here, [at], dir * 18.0)
					_ok(gags._n > 0 and gags._n < Gags.MOST, "R10 %s: %d boxes" % [g.trick, gags._n])
					for f in g.feet:
						if f.is_finite():
							var off := (f - at) * Vector3(1, 0, 1)
							_ok(absf(off.dot(dir)) > 2.3 or absf(off.dot(dir.cross(Vector3.UP))) > 1.3, "R10 %s, from side %d, beat %d: the car drives over somebody" % [g.trick, turn, beat])
	for id in jokes:
		_car.global_position = _q.herd.boars[_group(id)[0]].at
		_tick(1.5)
		_ok(_aboard(id) == 1, "R10 the boar of %s can't be caught" % id)
	for g in gags.gags:
		_ok(g.gone > 0.0, "R10 %s goes on without its boar" % g.trick)
	_hud.abort_pressed.emit()
	_ok(not gags.visible, "R10 the people stay after the end")
	_tick(1.0)
	_start()
	_go()
	for g in gags.gags:
		_ok(g.gone == 0.0, "R10 %s has no boar on the next try" % g.trick)
	_hud.abort_pressed.emit()
	_tick(1.0)


## R11. The car goes round at `v` m/s with `push` m/s² to the side for `s` seconds.
func _turn(v: float, push: float, s: float) -> void:
	var t := 0.0
	while t < s:
		_car.rotate_y(push / v * DT)
		_car.vel = -_car.global_basis.z * v
		_car.global_position += _car.vel * DT
		_tick()
		t += DT


func _loaded(id: String) -> int:
	_start()
	_go()
	_car.global_position = _q.herd.boars[_group(id)[0]].at
	_car.vel = Vector3.ZERO
	_tick(2.0)
	_car.global_position = FAR
	_tick(0.5)
	return _q.herd.aboard()


func _in(state: int) -> int:
	return _q.herd.boars.filter(func(b: Herd.Boar) -> bool: return b.state == state).size()


func _overboard() -> void:
	var had := _loaded("rave")
	_ok(had >= 3, "R11 only %d aboard to begin with" % had)
	_turn(12.0, 9.0, 3.0)
	_turn(12.0, 0.0, 1.0)
	_turn(12.0, 15.0, 0.2)
	_turn(12.0, 0.0, 1.0)
	_ok(_q.herd.aboard() == had, "R11 a soft turn or a jerk throws off %d" % (had - _q.herd.aboard()))
	_open_air = false
	_turn(12.0, 15.0, 1.5)
	_ok(_q.herd.aboard() == had, "R11 somebody falls into a wall")
	_open_air = true
	_turn(12.0, 0.0, 2.0)
	_turn(14.0, 15.0, 1.4)
	var off := had - _q.herd.aboard()
	_ok(off >= 1 and off <= BoarRush.SPILL and _in(Herd.State.FALL) == off, "R11 a hard turn throws off %d, %d fall" % [off, _in(Herd.State.FALL)])
	_ok(_q.herd._taken.count(true) == _q.herd.aboard(), "R11 a seat stays taken")
	_turn(17.0, 0.0, 2.0)
	_ok(_in(Herd.State.CHASE) == off, "R11 they don't run after it")
	for b in _q.herd.boars:
		if b.state == Herd.State.CHASE:
			_ok(_q.herd._way.any(func(p: Vector3) -> bool: return (p - b.at).length() < 6.0), "R11 one runs its own way")
	_turn(3.0, 0.0, 5.0)
	_ok(_q.herd.aboard() == had, "R11 slow again, %d of %d are back" % [_q.herd.aboard(), had])
	_turn(14.0, 15.0, 1.4)
	off = had - _q.herd.aboard()
	_turn(18.0, 0.0, Herd.FALL_S + Herd.CHASE_S + 1.0)
	var sulking := _q.herd.boars.filter(func(b: Herd.Boar) -> bool: return b.sulks)
	_ok(off > 0 and sulking.size() == off, "R11 %d fell, %d gave up" % [off, sulking.size()])
	if not sulking.is_empty():
		_ok(not _q.herd.groups_left().any(func(g: Array) -> bool: return (g[0] as Vector3).distance_to(sulking[0].at) < 5.0), "R11 one that gave up is on the map")
		_ok(_q.herd.hearing(sulking[0].at, 3.0) > 0, "R11 one that gave up is deaf")
	_hud.abort_pressed.emit()
	_car.vel = Vector3.ZERO
	_tick(1.0)


func _hang(t: Trailer, car: Node3D) -> Vector2:
	var nose := t.global_transform * Vector3(0, 0, Trailer.NOSE)
	var hook := car.global_transform * Vector3(0, 0, Trailer.TAIL + Trailer.GAP)
	var a := t.global_transform.basis.z
	var b := car.global_transform.basis.z
	return Vector2(Vector2(nose.x - hook.x, nose.z - hook.z).length(), absf(Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))))


func _towing() -> void:
	var car := Node3D.new()
	var t := Trailer.new()
	_world.add_child(car)
	_world.add_child(t)
	t.stand(car)
	_ok(_hang(t, car).length() < 0.01, "R9 it does not stand straight behind the car")
	var most := 0.0
	# A full lock, on and on, then straight.
	for i in 400:
		car.rotate_y(2.4 * DT if i < 300 else 0.0)
		var v := -car.global_transform.basis.z * 9.0
		car.global_position += v * DT
		t.tick(DT, car, v, Callable())
		var h := _hang(t, car)
		most = maxf(most, h.y)
		_ok(h.x < 0.05 and h.y <= Trailer.FOLD + 0.01, "R9 frame %d of a bend: %.2f m off the hitch, folded %.2f" % [i, h.x, h.y])
	_ok(most > 0.4, "R9 it does not cut the bend: folded %.2f at most" % most)
	_ok(_hang(t, car).y < 0.05, "R9 it does not come straight after the bend")
	for i in 60:
		car.rotate_y(1.2 * DT)
		t.tick(DT, car, -car.global_transform.basis.z * 6.0, Callable())
	for i in 90:
		var v := car.global_transform.basis.z * 4.0
		car.global_position += v * DT
		t.tick(DT, car, v, Callable())
	_ok(_hang(t, car).y < 0.1, "R9 backing up folds it: %.2f" % _hang(t, car).y)
	car.global_transform = Transform3D(Basis(Vector3.UP, 2.0), Vector3(300, 0, 300))
	t.tick(DT, car, Vector3.ZERO, Callable())
	# Another job's, longer and hooked on over the axle of what tows it.
	var long := Trailer.new(BoxMesh.new())
	long.nose = 0.0
	long.axle = 7.0
	long.hitch = 1.75
	_world.add_child(long)
	long.stand(car)
	_ok((long.global_position - car.global_transform * Vector3(0, 0, 1.75)).length() < 0.01 and (long.get_child(0) as MeshInstance3D).mesh is BoxMesh, "R9 a trailer with its own measures hangs elsewhere")
	long.free()
	_ok(_hang(t, car).length() < 0.01, "R9 a car put elsewhere drags it across the town")
	var clunks := [0]
	t.joined.connect(func() -> void: clunks[0] += 1)
	t.join(car)
	_ok(not t.hooked() and _hang(t, car).x > 2.0, "R9 it does not roll up from behind")
	for i in 60:
		t.tick(DT, car, Vector3.ZERO, Callable())
	_ok(t.hooked() and clunks[0] == 1 and _hang(t, car).length() < 0.05, "R9 it does not hook on once by itself")
	t.join(car)
	t.tick(DT, car, Vector3(0, 0, -3), Callable())
	_ok(t.hooked() and clunks[0] == 2, "R9 who drives off at once leaves it behind")
	car.free()
	t.free()
	var tops := {}
	for mult: float in [0.8, 1.0, 1.5]:
		var real := RealCar.new()
		real.top_mult = mult
		real.accel_mult = mult
		real.nitro_owned = true
		real.tow_top = BoarRush.TOW_TOP
		tops["%.2f %.3f %s" % [real.top_speed(), real._pull(5.0, real.top_speed(), 1.0, DT), real.nitro_fitted()]] = true
		real.free()
	_ok(tops.size() == 1 and str(tops.keys()[0]).ends_with("false"), "R9 with the trailer on the garage still counts: %s" % [tops.keys()])
	# Tyres, turning and the car's own character too (the falling boars go by the sideways pull), in both handlings,
	# whichever comes first, the garage or the trailer; without the trailer the car is its own again.
	for h: int in [RealCar.Handling.CRUISE, RealCar.Handling.GROUNDED]:
		var plain := RealCar.new()
		plain.set_handling(h)
		plain.tow_top = BoarRush.TOW_TOP
		for late: bool in [false, true]:
			var fast := RealCar.new()
			fast.set_handling(h)
			if late:
				fast.tow_top = BoarRush.TOW_TOP
			fast.set_feel({"turn": 1.2, "steer": 0.7, "slide": 1.4, "onset": 1.3, "fade": 0.4, "high": 0.95})
			fast.set_tuning(1.3, 1.4, 1.5, 1.2, 1.2)
			var own := _corners(fast)
			fast.tow_top = BoarRush.TOW_TOP
			_ok(_corners(fast) == _corners(plain), "R9 with the trailer on a tuned car corners its own way: %s, plain %s" % [_corners(fast), _corners(plain)])
			fast.tow_top = 0.0
			_ok(_corners(fast) != _corners(plain) and (late or _corners(fast) == own), "R9 the car stays levelled without the trailer")
			fast.free()
		plain.free()


## All that decides how `c` takes a bend and leaves it.
func _corners(c: RealCar) -> String:
	var left := c._grounded_grip(Vector3(6, 0, 0), 0.0, DT).x
	var all := [c.grip, c.drift_grip, c.turn_cap, c.turn_pull, c.pivot, c.steer_time, c.onset, c._fade, c._snow_tail, left]
	return " ".join(all.map(func(v: float) -> String: return "%.4f" % v))


## A lamp post half a metre off the car's way: the trailer goes round it, the car drives on.
func _round_a_lamp() -> void:
	var car := Node3D.new()
	var t := Trailer.new()
	var post := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	(shape.shape as CylinderShape3D).radius = 0.15
	(shape.shape as CylinderShape3D).height = 6.0
	post.add_child(shape)
	for n: Node3D in [car, t, post]:
		_world.add_child(n)
	car.global_position = Vector3(500, 0, 20)
	post.global_position = Vector3(500.75, 0, 0)
	t.stand(car)
	await physics_frame
	await physics_frame
	var most := 0.0
	for i in 150:
		var v := Vector3(0, 0, -8)
		car.global_position += v * DT
		t.tick(DT, car, v, Callable())
		most = maxf(most, 500.0 - (t.global_transform * Vector3(0, 0, 1)).x)
		_ok(_hang(t, car).x < 0.05, "R9 the lamp holds the trailer back")
	_ok(most > 0.2, "R9 it goes through a lamp: %.2f m aside" % most)
	_ok(_hang(t, car).y < 0.05, "R9 it does not come straight after the lamp")
	for n: Node3D in [car, t, post]:
		n.free()
