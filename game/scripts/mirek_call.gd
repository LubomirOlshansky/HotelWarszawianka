extends "res://scripts/activity.gd"
## Mirek's one invitation (docs/plans/2026-12-26-mirek-garage-invitation-and-room.md, part 1; before it he
## phoned once 300 zł were saved, and in build 23 that call rang for nobody). Once the first mission is over (a
## story chapter, a friend's quest, a bus tour or a race, a lost one too) and its result card is answered, a small card
## comes beside the car at the next free moment on the ground: the player's own car with a load on the roof.
## SHOW ME opens the roof screen where the car stands (garage.gd mode "remote"), no drive to the workshop.
## LATER is for good: the gift waits in MY CAR on the map. A card that another call, a chase or a closed app took away comes
## again at the next free moment; one that ran out unread comes once more, call_cool s later.
## Kept: garage.gd INVITE and GIFT in wallet `keep`. The old phone call's `mirek_called` counts as an answer.

const Garage := preload("res://scripts/garage.gd")
const RoofPictures := preload("res://scripts/roof_pictures.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const StoryArc := QuestBook.StoryArc

## Seconds free on the ground before the card comes, and how long it stays.
const SETTLE := 2.5
const CARD_S := 20.0
## Runs that earn nothing: the pub (leaving it is a plain end), the rescue line, this card itself.
const NOT_EARNED := ["tapczan", "rescue", "mirek"]
## Races whose `failed` is a race lost.
const RACES := ["rival race", "closed_race", "boat race", "rally", "meet", "chairs"]
const OLD_CALL := ["mirek_called", "mirek_missed_until"]
## The closer look at the car once the screen closes: its share of the usual view, held and eased out (s).
const LOOK := 0.6
const LOOK_HOLD := 1.6
const LOOK_EASE := 0.9
const PICTURE := Vector2(104.0, 76.0)

var garage: Garage
var _free := 0.0
var _unread := false
var _look := 0.0
var _took := false


func _init(g: Garage = null) -> void:
	garage = g
	commit_on_start = false


func install(ctx: GameCtx) -> bool:
	if ctx.wallet == null or garage == null:
		return false
	super(ctx)
	name = "MirekCall"
	tag = "mirek"
	colour = Garage.GARAGE_COLOUR
	card_life = CARD_S
	first_call = Pacer.num("mirek", "first_call")
	call_cool = Pacer.num("mirek", "call_cool")
	vehicle = ctx.vehicle
	dialogue = ctx.dialogue
	car = ctx.car
	log_on = bool(ctx.flags.garage_log) if "garage_log" in ctx.flags else false
	autopilot = ctx.flags.autopilot
	garage.call_tells = true  # the card tells of Mirek, not the first-earnings toast
	# The race or tour payout already saved its count before showing the result card.
	if StoryArc.done_count(wallet.intro, wallet.jobs) > 0 or int(wallet.jobs.get("race", 0)) > 0 or int(wallet.jobs.get("bus_tour", 0)) > 0:
		_earn()
	garage.shop_action.connect(func(action: String, _id: String, _price: int) -> void: _took = _took or action == "gift")
	garage.opened.connect(func() -> void: _took = false)
	garage.closed.connect(func() -> void:
		if _took and garage.mode == "remote":
			_look = LOOK_HOLD + LOOK_EASE)
	return true


func _earn() -> void:
	garage.earn_gift(OLD_CALL.any(func(key: String) -> bool: return wallet.keep.has(key)))


## Another activity's run is over: does it earn the gift?
func other_ended(a: Node) -> void:
	if wallet != null and garage != null and earns(a):
		_earn()


func earns(a: Node) -> bool:
	if StoryArc.done_count(wallet.intro, wallet.jobs) > 0:
		return true
	var story := str(a.get("ended_story"))
	if story == "" and a.has_method("stats_chapter"):
		story = str(a.call("stats_chapter"))
	if StoryArc.number(story) > 0:
		return false  # a chapter counts once it is in the save, above
	if (bool(a.get("is_job")) and a.get("tag") != "bus_tour") or bool(a.get("replay_run")) or a.get("tag") in NOT_EARNED:
		return false
	var how := str(a.get("end_how"))
	return how in ["done", "won", "lost"] or (how == "failed" and a.get("tag") in RACES)


func pending() -> bool:
	return wallet != null and garage != null and garage.gift_waiting() \
			and str(wallet.keep.get(Garage.INVITE, "")) == Garage.INVITE_PENDING


## Free as for a mission the player starts: no card, call, job, chase or scene, on the ground, and the
## ringing card's own test for the road (hud.gd `ring_ok`). Not the calls' long quiet time after a run.
func _free_moment() -> bool:
	if garage.is_open() or str(start_blocker.call()) != "":
		return false
	if _flying():
		return false
	# A breath after any other card: his came a second after Kebabulo's call (F's plan for minutes 2 to 15).
	var words: Variant = hud.get("messages")
	if words != null and not words.spaced():
		return false
	return not hud.has_method("ring_ok") or bool(hud.ring_ok())


func _flying() -> bool:
	return vehicle.is_valid() and bool(vehicle.call()[2])


## The closer look's time left: it is the car's, so one earned in the air waits for the ground, and taking
## off in the middle of one ends it.
static func look_step(left: float, flying: bool, dt: float) -> float:
	if flying:
		return left if left >= LOOK_HOLD + LOOK_EASE else 0.0
	return maxf(0.0, left - dt)


func _idle_tick(dt: float) -> void:
	_look = look_step(_look, _flying(), dt)
	if autopilot or _session < _next_call or not pending():
		return
	_free = _free + dt if _free_moment() else 0.0
	if _free >= SETTLE:
		_free = 0.0
		_offer()


## Up in the helicopter the car is not there to show: the card goes, and comes again on the ground.
func _tick(_dt: float) -> void:
	if phase == Phase.OFFER and _flying():
		_hide_own_card()
		withdraw()


func _offer_card() -> Dictionary:
	var yes := garage.line("invite_yes")
	var no := garage.line("invite_later")
	return {"title": ["MIREK", "MIREK"], "body": garage.line("invite"), "buttons": ["%s|%s" % yes, "%s|%s" % no]}


## The card and the picture on it: this car, this paint, the tree on the roof.
func _offer() -> void:
	super()
	if phase != Phase.OFFER:
		return
	garage.invite_said("invite")
	if hud.has_method("set_card_art"):
		var st := garage.shop_state()
		var load_id := str(Upgrades.STARTERS[1 if Upgrades.has_look(st["tune"], Upgrades.STARTERS[0]) else 0])
		hud.set_card_art(RoofPictures.car(str(st["car"]), Garage.find(garage.current()), load_id, PICTURE * float(hud.pt)), true)


## SHOW ME opens the roof screen; it settles the invitation when it closes, so an app closed over it asks again.
func start() -> void:
	garage.invite_said("invite_yes")
	_end(0.0)
	garage.open_card(Garage.GarageCard.ROOF, "remote")


func _refused(timed_out: bool) -> void:
	if timed_out and not _unread:
		_unread = true
		return
	garage.invite_said("invite_later")
	garage.settle_invite()


## The kit's rest after a card: none after a displaced one, call_cool after one nobody read.
func _ended() -> void:
	_next_call = _session + (call_cool if _unread and pending() else 0.0)


func close_shot(focus: Vector3) -> Vector4:
	if _look <= 0.0 or _flying():
		return super(focus)
	return Vector4(focus.x, focus.y, focus.z, lerpf(1.0, LOOK, smoothstep(0.0, LOOK_EASE, _look)))
