extends Node
## What the load on the player's roof does in the city (roof_loads.gd draws them; plan
## docs/plans/2026-12-26-mirek-garage-invitation-and-room.md, part 2). One trick each, which the player causes
## on purpose, so that it can be shown to a friend:
##
## - the taxi sign: stop by people at a bus stop, one of them wants a ride;
## - the Christmas tree: reverse, and the baubles rattle;
## - the giant kebab: stop by the pigeons on Plac Defilad, and they queue behind the car;
## - the sofa: stop near standing people, and one of them wants to buy it.
##
## One trick in GAP s, and one per cause: the car has to drive on (the tree: go forwards) before the next.
## None in a race, a chase, a scripted moment, a lent vehicle, the air, or under a card or a call. The words are
## dialogue.json "roof_tricks" (`<id>`; `first_<id>` the first time), said as a reaction through the chatter
## budget: a line it refuses is not used up, and the trick is tried again while its cause lasts. The tree's are
## eight words at most, all that messages.gd lets a moving player read.
## The owners keep the people and the birds: buses.gd (`first_word`), crowds.gd (`standing_by`), eggs.gd (`queue_up`).

const Messages := preload("res://scripts/messages.gd")

## The player set off the trick of load `id` (play_stats.gd `roof_trick`).
signal tricked(id: String)

## Seconds between two tricks.
const GAP := 40.0
## Stopped: under this (km/h) for STILL s. Away again: over DRIVES km/h.
const STOP_KMH := 1.0
const STILL := 0.5
const DRIVES := 10.0
## Reversing: this fast backwards (m/s) for BACKING s.
const BACK_SPEED := 0.6
const BACKING := 0.4
## A person this near the car wants the sofa (m).
const SOFA_REACH := 13.0
## Seconds between two looks for a person or the pigeons while the car stands.
const LOOK := 0.25
## The baubles: when each clinks (s after the line), quieter and quieter.
const RATTLE := [0.0, 0.16, 0.28, 0.52, 0.66, 1.05]
const BUBBLE := Color("#ffd23f")
const GROUP := "roof_tricks"
## Its reactions' key in the chatter budget (chatter.gd LOUD_KEYS).
const KEY := "roof"
## The loads whose trick was seen (wallet.gd `keep`): an Array of ids.
const SEEN := "roof_tricks"

var car: CharacterBody3D
var dialogue: Node
var sfx: Node
var hud: CanvasLayer
var wallet: Node
var crowds: Node
var eggs: Node
## -> [position, km/h, flying, forward speed m/s] (game_ctx.gd `vehicle`).
var vehicle: Callable
var log_on := false

var _wait := 0.0
var _still := 0.0
var _backing := 0.0
var _look := 0.0
## The car has moved since the last trick (and since the start: none on the title screen).
var _ready_stop := false
var _ready_back := false
var _rattle: Array[float] = []
## The pigeons stand in their queue and the first one has not ordered yet.
var _order_due := false


## Takes what it needs from the game's services; `birds` eggs.gd, `night_buses` buses.gd (null with --no-traffic).
func setup(ctx: RefCounted, birds: Node, night_buses: Node) -> void:
	name = "RoofTricks"
	car = ctx.car
	dialogue = ctx.dialogue
	sfx = ctx.sfx
	hud = ctx.hud
	wallet = ctx.wallet
	crowds = ctx.crowds
	vehicle = ctx.vehicle
	log_on = bool(ctx.flags.garage_log)
	eggs = birds
	if night_buses != null:
		night_buses.first_word = at_stop


func _process(dt: float) -> void:
	_wait = maxf(0.0, _wait - dt)
	_rattle_on(dt)
	var id: String = car.roof
	if _order_due or id != "roof_kebab":
		_queue_on(id)
	if id == "":
		return
	var v: Array = vehicle.call()
	var kmh := float(v[1])
	var ahead := float(v[3])
	if kmh > DRIVES:
		_ready_stop = true
	if ahead > 1.0:
		_ready_back = true
	_still = _still + dt if kmh < STOP_KMH else 0.0
	_backing = _backing + dt if ahead < -BACK_SPEED else 0.0
	if id == "roof_tree":
		if _backing >= BACKING and _ready_back and may(v):
			_tree()
		return
	_look -= dt
	if _still < STILL or _look > 0.0:
		return
	_look = LOOK
	if not _ready_stop or not may(v):
		return
	if id == "roof_kebab" and eggs != null:
		if eggs.queue_up(car.global_transform):
			_order_due = true
			_done(id)
	elif id == "roof_sofa" and crowds != null:
		var mouth: Callable = crowds.standing_by(v[0], SOFA_REACH)
		if mouth.is_valid() and _say(id, mouth):
			_done(id)


## Whether a trick may happen now, whatever the load.
func may(v: Array) -> bool:
	if _wait > 0.0 or bool(v[2]) or car.borrowed() or car.parked or car.in_water:
		return false
	return not hud.cards_up() and not hud.call_showing() and hud.context_now() < Messages.CHASE


## buses.gd asks before one of its people at a stop beside the standing car speaks: true when the load on the
## roof got the word instead (the stop's own line is then not used up). No wait for STILL: the stop speaks in the
## very frame the car stands, and its line would take the chatter budget first.
func at_stop(mouth: Callable) -> bool:
	var id: String = car.roof
	if not id in ["roof_taxi", "roof_sofa"] or not _ready_stop or not may(vehicle.call()):
		return false
	if not _say(id, mouth):
		return false
	_done(id)
	return true


func _tree() -> void:
	if not _say("roof_tree", func() -> Vector3: return car.global_position + Vector3(0.0, 2.6, 0.0)):
		return
	_rattle.assign(RATTLE)
	_done("roof_tree")


## The clinks still to come.
func _rattle_on(dt: float) -> void:
	for i in range(_rattle.size() - 1, -1, -1):
		_rattle[i] -= dt
		if _rattle[i] <= 0.0:
			_rattle.remove_at(i)
			if sfx != null:
				sfx.play("glass_clink", -1.5 * (RATTLE.size() - 1 - _rattle.size()))


## The queue's first pigeon orders once it stands there; a kebab taken off the roof sends them home.
func _queue_on(id: String) -> void:
	if eggs == null:
		return
	if id != "roof_kebab":
		_order_due = false
		eggs.queue_home()
		return
	var mouth: Callable = eggs.queue_mouth()
	if not mouth.is_valid():
		_order_due = eggs.queueing()
	elif _say(id, mouth):
		_order_due = false
		_mark_seen(id)


func _say(id: String, mouth: Callable) -> bool:
	var tag := id if id in _seen() else "first_" + id
	return not dialogue.say_reaction(mouth, "", GROUP, tag, 4.0, BUBBLE, 2.2, true, KEY).is_empty()


func _seen() -> Array:
	var kept: Variant = wallet.keep.get(SEEN, [])
	return kept if kept is Array else []


func _done(id: String) -> void:
	_wait = GAP
	_ready_stop = false
	_ready_back = false
	if id != "roof_kebab":  # seen once its first pigeon has ordered (`_queue_on`)
		_mark_seen(id)
	tricked.emit(id)
	if log_on:
		print("roof trick: %s" % id)


func _mark_seen(id: String) -> void:
	if not id in _seen():
		wallet.keep_set(SEEN, _seen() + [id])
