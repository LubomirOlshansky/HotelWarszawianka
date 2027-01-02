extends SceneTree
## The streak for daring driving (daring.gd): what counts as a close pass, that a streak banks, pays by its row, is capped,
## is lost in a crash and dropped without pay when the player isn't free, and that nothing counts beside a card or a
## parked car. Run: godot --headless --path game --script res://tools/check_daring.gd

const Daring := preload("res://scripts/daring.gd")
const BenchFolk := preload("res://scripts/bench_folk.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Lang := preload("res://scripts/lang.gd")

## The pill without the HUD it sizes itself by.
class FakePill extends "res://scripts/daring_pill.gd":
	var text := ""
	func show_streak(name_: String, _n: int, what: String) -> void:
		text = name_ + " " + what

class Car extends CharacterBody3D:
	signal impact(other: Object, speed: float)
	signal traffic_contact(other: Object, speed: float)
	signal splashed(speed: float)
	signal relocated
	var vel := Vector3.ZERO
	var slip := 0.0
	var half := Vector2(0.9, 2.0)
	var nitro := 0.0
	func nitro_add(b: float) -> void:
		nitro += b

class Purse extends Node:
	var zl := 0
	var respect := 0
	func pay(a: int, gain := 0, _kind := "") -> void:
		zl += a
		respect += gain

class Town extends Traffic:
	var all: Array[Traffic.Driver] = []
	func _ready() -> void:
		set_process(false)
		set_physics_process(false)
	func drivers() -> Array[Traffic.Driver]:
		return all

## The build context Daring reads when wiring its event producers.
class Game extends Node:
	var flags := {"daring_flag": "1", "_crash_auto": false}
	var car: Car
	var traffic: Town
	var wallet: Purse
	var sfx: Node3D
	var hud: CanvasLayer
	var road_life: Node
	var walkers: Node
	var life: Node
	var fans: Node
	var crowds := {"bench_folk": BenchFolk.new()}
	var soft_things: Node
	func _build_ctx() -> Dictionary:
		return {"world": self}

var problems := 0
var it: Daring
var car: Car
var purse: Purse
var town: Town
var is_free := [true]


func _want(ok: bool, text: String) -> void:
	if not ok:
		problems += 1
		print("  PROBLEM " + text)


func _fresh() -> void:
	if it != null:
		it.free()
	is_free[0] = true
	car = Car.new()
	purse = Purse.new()
	town = Town.new()
	it = Daring.new()
	it.car = car
	it.traffic = town
	it.wallet = purse
	it.free_drive = func() -> bool: return is_free[0]
	for n: Node in [car, purse, town]:
		it.add_child(n)
	it.setup(Daring.read())
	root.add_child(it)
	it.set_physics_process(false)


## The player (north, -z, `v` m/s) goes past somebody `side` m to the right; how many counted.
func _pass(side: float, v: float, their_v: float, same_way: bool, parked := false) -> int:
	_fresh()
	var d := Traffic.Driver.new()
	d.active = true
	d.parked = parked
	d.v = their_v
	d.yaw = 0.0 if same_way else PI
	d.pos = Vector3(side, 0.0, -20.0)
	town.all.append(d)
	car.vel = Vector3(0.0, 0.0, -v)
	for i in 240:
		car.position += car.vel / 60.0
		d.pos.z += (-their_v if same_way else their_v) / 60.0
		it.step(1.0 / 60.0)
		if car.position.z < d.pos.z - 10.0:
			break
	return it.points


## Nothing daring for longer than a streak waits.
func _calm() -> void:
	for i in ceili(float(it.rules["bank"]["calm"]) * 10.0) + 5:
		it.step(0.1)

## Use make()'s wiring and go through the bench's reaction and the traffic collision.
func _disturbances() -> void:
	it.free()
	var game := Game.new()
	car = Car.new()
	town = Town.new()
	purse = Purse.new()
	game.car = car
	game.traffic = town
	game.wallet = purse
	var bench_folk: BenchFolk = game.crowds["bench_folk"]
	town.bikes = Traffic.BikeRiders.new()
	for node: Node in [car, town, purse, bench_folk, town.bikes]:
		game.add_child(node)
	root.add_child(game)
	it = Daring.make(game)
	it.free_drive = func() -> bool: return true
	it.set_physics_process(false)
	for i in 6:
		it.add("close")
	var bench := BenchFolk.Bench.new()
	bench.at = Vector3(0.0, 0.0, -9.0)
	var sitter := BenchFolk.Sitter.new()
	sitter.pos = bench.at
	bench.folk.append(sitter)
	bench_folk.benches[bench.key] = bench
	bench_folk.vehicle = func() -> Array: return [car.position, 43.2, false]
	bench_folk.step(1.0 / 60.0)
	car.position.z = -1.0
	bench_folk.step(1.0 / 60.0)
	_want(bench.fled, "the fixture did not scatter the bench")
	_calm()
	_want(purse.zl == 0, "a streak was paid after scattering bench sitters")

	var cash := purse.zl
	for i in 6:
		it.add("close")
	var bike := Traffic.Driver.new()
	bike.kind = Traffic.Kind.BIKE
	bike.active = true
	bike.clip = 1.0
	bike.size = Vector3(0.8, 1.4, 2.0)
	bike.pos = Vector3(0.0, 0.0, -2.9)
	town._active.append(bike)
	town._counts[Traffic.Kind.BIKE] = 1
	town._hit_prev_pos = Vector3(0.0, 0.0, 0.7)
	town.player_vel = Vector3(0.0, 0.0, -12.0)
	town._bike_hits()
	_want(not bike.active and town.bikes.busy(), "the fixture did not knock the rider off the bike")
	_calm()
	_want(purse.zl == cash, "a streak was paid after hitting a bike rider")
	game.free()
	it = null


func _initialize() -> void:
	await process_frame
	# Both cars are 1.8 m wide: middles 2.4 m apart leave 0.6 m.
	_want(_pass(2.4, 18.0, 8.0, true) == 1, "an overtake 0.6 m off doesn't count")
	_want(_pass(3.3, 18.0, 8.0, true) == 0, "an overtake one lane off counts")
	_want(_pass(2.4, 12.0, 9.5, true) == 0, "crawling past counts")
	_want(_pass(2.9, 14.0, 10.0, false) == 2, "1.1 m from an oncoming car doesn't count double")
	_want(_pass(2.4, 18.0, 0.0, true) == 0, "a standing car counts")
	_want(_pass(2.4, 18.0, 8.0, true, true) == 0, "a parked car counts")

	_fresh()
	it.step(0.1)
	it.add("close")
	_calm()
	_want(purse.zl == 0 and it.banked == 0 and it.count == 0, "one thing alone is paid")
	var rows: Array = it.rules["tiers"]
	for row: Dictionary in rows:
		_fresh()
		it.step(0.1)
		for i in maxi(2, int(row["points"])):
			it.add("close")
		_want(purse.zl == 0, "paid before it was banked")
		_calm()
		_want(purse.zl == int(row["zl"]) and purse.respect == int(row["respect"]), "%s pays %d zł, %d respect" % [row["pl"], purse.zl, purse.respect])
		_want(car.nitro > 0.0, "the kit got nothing back")
	# The same again until the cap, then the window passes.
	for n in 8:
		for i in 12:
			it.add("close")
		_calm()
	var cap: Dictionary = it.rules["cap"]
	_want(purse.zl == int(cap["zl"]) and purse.respect == int(cap["respect"]), "the cap let %d zł and %d respect through" % [purse.zl, purse.respect])
	it._clock += float(cap["window"])
	_want(it.room(20, 3) == Vector2i(20, 3), "the cap never ends")

	_fresh()
	it.step(0.1)
	for i in 6:
		it.add("drift")
	car.impact.emit(null, 1.0)
	_want(it.count == 6, "a brush loses it")
	car.traffic_contact.emit(null, 6.0)
	_want(it.count == 0 and it.lost == 1, "a crash doesn't lose it")
	_calm()
	_want(purse.zl == 0, "a lost streak is paid")
	for i in 6:
		it.add("close")
	is_free[0] = false
	_calm()
	_want(purse.zl == 0 and it.count == 0 and it.lost == 1, "a card or a mission doesn't end it quietly")
	it.smashed()
	_want(it.count == 0, "a fence counts in a mission")

	_fresh()
	for i in 6:
		it.add("close")
	it.step(1.0 / 60.0)
	it.left = 0.001
	it._look = 1.0
	is_free[0] = false  # a chase begins between two looks
	it.step(1.0 / 60.0)
	_want(purse.zl == 0 and it.count == 0, "paid in the quarter second after the drive was no longer free")

	_fresh()
	car.vel = Vector3(0.0, 0.0, -14.0)
	car.slip = 5.0
	var hold: float = it.rules["drift"]["hold"]
	it.step(hold - 0.01)
	is_free[0] = false  # the slide crosses the threshold before the next look
	it.step(0.02)
	_want(car.nitro == 0.0 and it.count == 0, "a slide added nitro after a chase began")

	_disturbances()

	_fresh()
	var said := FakePill.new()
	it.pill = said
	var was := Lang.code
	Lang.code = Lang.PL
	it.step(0.1)
	it.add("close")
	it.add("close")
	var polish := said.text
	Lang.code = Lang.EN
	it.step(1.0 / 60.0)
	_want(polish != "" and said.text != polish, "the running pill stays in the old language")
	Lang.code = was
	it.pill = null
	said.free()

	_want(Daring.note(2) > Daring.note(1) and Daring.note(99) == Daring.note(11), "the notes don't rise, or never stop")

	_fresh()
	car.vel = Vector3(0.0, 0.0, -14.0)
	car.slip = 5.0
	for i in 60:
		it.step(1.0 / 60.0)
	_want(it.count == 1, "a slide of a second counts %d times" % it.count)
	it.free()
	print("check_daring: OK" if problems == 0 else "check_daring: %d problems" % problems)
	quit(mini(problems, 1))
