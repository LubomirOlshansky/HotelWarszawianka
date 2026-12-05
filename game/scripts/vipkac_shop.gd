extends "res://scripts/activity.gd"
## Vipkac's "Personal shopper" questline (story `vipkac_shop`; data and rules in vipkac.gd, design
## docs/design/vipkac.md). An activity of the kit:
##   - the call: Klaudia phones by the kit's clock (10:00-20:00, pacing.json `vipkac_shop`), through the
##     call gate and the director's `my_turn` like every friend; the QUESTS screen's phone and her start
##     spot at Vipkac's door start it too; played to its end she never phones by the clock again;
##   - the run: to the door (Klaudia and five bags get in), leg 1 to the Bristol; half way Pani Bożena
##     rings in the phone view beside the car (the quest's own beat: not a card of the kit, the car keeps
##     driving under it, `card_pressed`), "ecru, not beige, and I'm at the Szeraton's spa"; answered or
##     not, back to Vipkac for the swap card, then the Szeraton and the result card. One clock for the run
##     (SHOP_TIME); late halves the pay but still finishes; hits over BUMP_FREE m/s crumple a bag.
## Result: SILVER for any delivery, GOLD on time with SHOP_GOLD_BAGS bags smooth (vipkac.gd).
## Flags (dev_flags.gd): --vipkac=shop (Klaudia met at the door a second in), --vipkac=call (she rings at
## once), --vipkac=client (picked up and Pani Bożena rings at once), --vipkac=0 (neither questline),
## --vipkac-log.
## Cost: idle, the kit's twice-a-second call clock; on a run one beacon and the status line.

const Vipkac := preload("res://scripts/vipkac.gd")
const Messages := preload("res://scripts/messages.gd")

enum Stage { TO_DOOR, LEG, SWAP, DONE }

const ARRIVE_KMH := StopAssist.STOP_SPEED * 3.6
## Seconds slow in the ring before it counts.
const HOLD := 1.0
## A hit at this speed or more (m/s) crumples a bag; then none for BUMP_WAIT s.
const BUMP_FREE := 3.0
const BUMP_WAIT := 1.2
## Klaudia's chatter on the way (s between two lines).
const BANTER := Vector2(16.0, 24.0)

var stage := Stage.TO_DOOR
## The leg (index into Vipkac.SHOP_LEGS) while on the way.
var leg := 0
var bags := Vipkac.BAGS
## The run's clock (s), from the pickup.
var left := Vipkac.SHOP_TIME
## Pani Bożena has rung this run.
var called := false
## The last run's result (a check reads it): pay, respect, bags, left, late.
var last := {}
## s since Pani Bożena's call rang while it is up; -1 when not.
var _call_t := -1.0
var _leg_from := 1.0
var _leg_t := 0.0
var _hold := 0.0
var _bump_wait := 0.0
var _banter := 0.0
var _flag := ""
var _wc := {}


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.vipkac_flag) if "vipkac_flag" in ctx.flags else ""
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "VipkacShop"
	tag = Vipkac.SHOP_ID
	colour = Vipkac.SHOP_COLOUR
	dark = Vipkac.DARK
	hours = Vipkac.SHOP_HOURS
	first_call = randf_range(Vipkac.SHOP_FIRST.x, Vipkac.SHOP_FIRST.y)
	call_cool = Vipkac.SHOP_COOL
	play_limit = Vipkac.PLAY_LIMIT
	rescue_calls = RescueCalls.HOLD
	log_on = bool(ctx.flags.vipkac_log) if "vipkac_log" in ctx.flags else false
	autopilot = ctx.flags.autopilot
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	car = ctx.car
	return true


func joined(ctx: GameCtx) -> void:
	if ctx.car != null and ctx.car.has_signal("bumped"):
		ctx.car.bumped.connect(func(_c: Object, speed: float) -> void: on_bump(speed))
	match _flag:
		"shop":
			get_tree().create_timer(1.0).timeout.connect(func() -> void: meet())
		"call":
			get_tree().create_timer(1.0).timeout.connect(func() -> void: ring())
		"client":
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				if meet():
					_picked_up()
					client_rings())


## The questline's def for story_quests.gd (main.gd `_build_stories` adds every activity's `story_def`).
func story_def() -> Dictionary:
	return {"id": Vipkac.SHOP_ID, "pl": "Personal shopper", "en": "Personal shopper", "who": [Vipkac.SHOPPER, Vipkac.SHOPPER],
			"hello": _w("hello_shop"), "closed": _w("closed_shop"), "blurb": _w("blurb_shop"),
			"at": Vipkac.DOOR, "colour": colour, "hours": hours, "days": [],
			"call": ring, "meet": meet, "busy": busy, "idle": idle}


# --- the words -----------------------------------------------------------------------------------

## The words of tag `t` (vipkac.gd `words`), kept once read: the status line asks every frame.
func _w(t: String, args: Array = []) -> Array:
	var key := "%s|%s" % [t, args]
	if not _wc.has(key):
		_wc[key] = Vipkac.words(dialogue, t, args)
	return _wc[key]


func _call_card() -> Dictionary:
	return {"who": Vipkac.SHOPPER, "about": _w("call_shop")}


func _offer_card() -> Dictionary:
	return {"title": _w("offer_shop_title"), "body": _w("offer_shop_body"), "face": Vipkac.SHOPPER}


func _quit_words() -> Array:
	return _w("quit_shop")


func grounded() -> Array:
	return _w("grounded_shop") if phase == Phase.RUN else []


func _met_words() -> String:
	return "met Klaudia at the door"


# --- the run -------------------------------------------------------------------------------------

func _begin() -> void:
	stage = Stage.TO_DOOR
	leg = 0
	bags = Vipkac.BAGS
	left = Vipkac.SHOP_TIME
	called = false
	last = {}
	_call_t = -1.0
	_hold = 0.0
	set_target(Vipkac.DOOR, true)
	var t := _w("go_shop")
	hud.toast(str(t[0]), str(t[1]))
	_log("to the door")


func _run_tick(dt: float) -> void:
	_bump_wait = maxf(0.0, _bump_wait - dt)
	if stage != Stage.TO_DOOR and stage != Stage.LEG:
		return
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var here := Vector2(p.x, p.z)
	if stage == Stage.LEG:
		_leg_t += dt
		left -= dt
		hud.tick_clock(left)
		_banter_tick(dt)
		_client_tick(dt, here)
	var to := _spot()
	var d := here.distance_to(to)
	_status(d)
	if _call_t >= 0.0 or bool(v[2]):
		_hold = 0.0
		return
	if d < arrive and float(v[1]) < ARRIVE_KMH:
		_hold += dt
		if _hold >= HOLD:
			_hold = 0.0
			_arrive()
	else:
		_hold = 0.0


func _spot() -> Vector2:
	return Vipkac.DOOR if stage == Stage.TO_DOOR else Vipkac.SHOP_LEGS[leg]["at"]


func _arrive() -> void:
	if stage == Stage.TO_DOOR:
		_picked_up()
		return
	match str(Vipkac.SHOP_LEGS[leg]["id"]):
		"bristol":
			# Reached the Bristol before she rang (a very fast driver): she rings now, at its door.
			client_rings()
		"swap":
			stage = Stage.SWAP
			hide_status()
			show_card(_w("swap_title"), _w("swap_body"), PackedStringArray(["DO SZERATONU|TO THE SZERATON"]))
			_log("swap at Vipkac")
		_:
			_shop_end()


## Klaudia and the bags get in; the clock starts.
func _picked_up() -> void:
	stage = Stage.LEG
	leg = 0
	_leg_t = 0.0
	_banter = 7.0
	_leg_from = maxf(1.0, _car2().distance_to(Vipkac.BRISTOL))
	dialogue.say(car, Vipkac.SHOPPER, Vipkac.SHOP_LINES, "hello", 4.5, colour, 2.4, true)
	var t := _w("in_shop")
	hud.toast(str(t[0]), str(t[1]))
	set_target(Vipkac.BRISTOL)
	_log("picked up")


func _status(d: float) -> void:
	var hint: Array = ["", ""]
	var badge := ""
	var clock_s := ""
	if stage == Stage.TO_DOOR:
		hint = _w("wait_shop")
	else:
		badge = "%d/%d" % [leg + 1, Vipkac.SHOP_LEGS.size()]
		clock_s = Vipkac.mmss(left)
		hint = _w("leg_shop" if left > 0.0 else "leg_shop_late", [Vipkac.SHOP_LEGS[leg]["name"], bags, Vipkac.BAGS])
	status("Personal shopper", clock_s, "%d m" % roundi(d), hint, 0.0, Color(0, 0, 0, 0), badge)


func _banter_tick(dt: float) -> void:
	_banter -= dt
	if _banter > 0.0 or _call_t >= 0.0:
		return
	_banter = randf_range(BANTER.x, BANTER.y)
	dialogue.say(car, Vipkac.SHOPPER, Vipkac.SHOP_LINES, "", 5.0, colour, 2.4)


## A hit (car.gd `bumped`): a bag crumples (never below none); the clock does not care.
func on_bump(speed: float) -> void:
	if phase != Phase.RUN or stage != Stage.LEG or speed < BUMP_FREE or _bump_wait > 0.0 or bags <= 0:
		return
	_bump_wait = BUMP_WAIT
	bags -= 1
	Access.buzz(90, 0.9)
	var t := _w("bags_ruined") if bags == 0 else _w("bag_hit", [bags, Vipkac.BAGS])
	dialogue.say(car, Vipkac.SHOPPER, Vipkac.SHOP_LINES, "ruined" if bags == 0 else "bump", 3.5, colour, 2.4, true)
	hud.toast(str(t[0]), str(t[1]))
	_banter = maxf(_banter, 6.0)
	_log("bump: %d bags left" % bags)


# --- Pani Bożena's call --------------------------------------------------------------------------

## On leg 1, past CALL_SHARE of the way (and CALL_AFTER s in), she rings; up, it rings out after CALL_LIFE.
func _client_tick(dt: float, here: Vector2) -> void:
	if leg != 0:
		return
	if _call_t >= 0.0:
		_call_t += dt
		if _call_t > Vipkac.CALL_LIFE:
			_client_news(false)
		elif autopilot and _call_t > AUTO_ANSWER:
			_client_news(true)
		return
	if called or _leg_t < Vipkac.CALL_AFTER:
		return
	if 1.0 - here.distance_to(Vipkac.BRISTOL) / _leg_from >= Vipkac.CALL_SHARE:
		client_rings()


## Pani Bożena rings: the phone view beside the car (hud.gd `show_call` records the ring). Her call is
## this run's own beat, so it does not ask the call gate; it waits only for a card somebody else has up.
func client_rings() -> bool:
	if phase != Phase.RUN or stage != Stage.LEG or leg != 0 or called:
		return false
	if hud.has_method("card_showing") and hud.card_showing() and not hud.card_is(self):
		return false
	called = true
	_call_t = 0.0
	hud.show_call(Vipkac.CLIENT, str(_w("client_about")[0]), colour, str(_w("client_about")[1]), Vipkac.CLIENT)
	_own_card()
	Access.buzz(60, 0.6)
	_log("client rings")
	return true


## Her call's buttons come here (the kit's own cards go on to the base).
func card_pressed(index: int) -> void:
	if phase == Phase.RUN and _call_t >= 0.0:
		_client_news(index == 0)
		return
	super(index)


## The news, answered (ODBIERZ) or not (ODRZUĆ or rung out: Klaudia's phone, on speaker): back to Vipkac.
func _client_news(answered: bool) -> void:
	_call_t = -1.0
	_hide_own_card()
	var t := _w("news_answered" if answered else "news_missed")
	hud.toast(str(t[0]), str(t[1]), Messages.ALERT)
	dialogue.say(car, Vipkac.SHOPPER, Vipkac.SHOP_LINES, "call", 4.5, colour, 2.4, true)
	leg = 1
	set_target(Vipkac.DOOR)
	_log("client news (%s): back to Vipkac" % ("answered" if answered else "missed"))


## The ✕ waits while her call is up (its buttons answer it).
func _can_abort() -> bool:
	return _call_t < 0.0


# --- the cards and the end -----------------------------------------------------------------------

func _card_pressed(_index: int) -> void:
	match stage:
		Stage.SWAP:
			stage = Stage.LEG
			leg = 2
			set_target(Vipkac.SZERATON)
		Stage.DONE:
			finish()


func _shop_end() -> void:
	stage = Stage.DONE
	clear_target()
	hide_status()
	var pay := Vipkac.shop_pay(bags, left)
	if wallet != null:
		wallet.pay(int(pay[0]), int(pay[1]), Vipkac.SHOP_ID)
	var late := left <= 0.0
	result = Result.GOLD if Vipkac.shop_result(bags, left) == 2 else Result.SILVER
	var crumpled := Vipkac.BAGS - bags
	var bag := _w("bags_smooth") if crumpled == 0 else _w("bags_crumpled", [crumpled])
	var body := _w("shop_late_body" if late else "shop_done_body")
	var paid := _w("pay_line", [pay[0], pay[1]])
	show_card(_w("shop_late_title" if late else "shop_done_title"),
			["%s\n%s  %s" % [body[0], bag[0], paid[0]], "%s\n%s  %s" % [body[1], bag[1], paid[1]]],
			PackedStringArray(["BRAWO!|BRAVO!"]))
	last = {"pay": pay[0], "respect": pay[1], "bags": bags, "left": left, "late": late, "time": _run_t}
	_log("shop done: %d zł, %d bags, %.0f s left, %s" % [pay[0], bags, left, "GOLD" if result == Result.GOLD else "SILVER"])


func _ended() -> void:
	_call_t = -1.0
	stage = Stage.TO_DOOR


func _car2() -> Vector2:
	if not vehicle.is_valid():
		return Vipkac.DOOR
	var p: Vector3 = vehicle.call()[0]
	return Vector2(p.x, p.z)
