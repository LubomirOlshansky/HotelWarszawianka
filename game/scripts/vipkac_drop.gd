extends "res://scripts/activity.gd"
## Vipkac's "The drop queue" questline (story `vipkac_drop`; data and rules in vipkac.gd, design
## docs/design/vipkac.md). An activity of the kit:
##   - the call: Fabian, 17, phones by the kit's clock (9:00-20:00, pacing.json `vipkac_drop`), through
##     the call gate and the director's `my_turn`; QUESTS and his start spot on Nowy Świat start it too;
##     played to its end he never phones by the clock again;
##   - the run: pick Fabian up, then the queue committee (Pani Wiesia on Hoża, Pan Gienek on Foksal,
##     Julka on Mokotowska) in any order: the target is always the nearest one left; with all three in,
##     the queue at Vipkac's door. The BALANSIAGA drop opens DROP_TIME s after the pickup: at the door
##     in time the result card grades by the sitters in the car, the clock out gives the empty box.
##   - the queue at Vipkac's front stands while the run is on: crowds.gd's queue site Vipkac.QUEUE_ID
##     (`hold_queue`, the standing figures' MultiMesh, +0 draw calls), gone when the run ends.
## Result: SILVER however the doors opened, GOLD with the whole committee.
## Flags (dev_flags.gd): --vipkac=drop (Fabian met a second in), --vipkac=0, --vipkac-log.
## Cost: idle, the kit's twice-a-second call clock; on a run one beacon, the status line and the queue.

const Vipkac := preload("res://scripts/vipkac.gd")

enum Stage { TO_FABIAN, COMMITTEE, DONE }

const ARRIVE_KMH := StopAssist.STOP_SPEED * 3.6
const HOLD := 1.0
const BUMP_FREE := 3.0
const BUMP_WAIT := 1.2
const BANTER := Vector2(16.0, 24.0)

var stage := Stage.TO_FABIAN
## The sitters in the car (their ids).
var picked: Array[String] = []
## The drop's clock (s), from the pickup.
var left := Vipkac.DROP_TIME
## The last run's result (a check reads it): sitters, pay, respect, left.
var last := {}
## crowds.gd (from the ctx), for the queue at the door; null: no figures.
var crowds: Node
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
	name = "VipkacDrop"
	tag = Vipkac.DROP_ID
	colour = Vipkac.DROP_COLOUR
	dark = Vipkac.DARK
	hours = Vipkac.DROP_HOURS
	first_call = randf_range(Vipkac.DROP_FIRST.x, Vipkac.DROP_FIRST.y)
	call_cool = Vipkac.DROP_COOL
	play_limit = Vipkac.PLAY_LIMIT
	rescue_calls = RescueCalls.HOLD
	log_on = bool(ctx.flags.vipkac_log) if "vipkac_log" in ctx.flags else false
	autopilot = ctx.flags.autopilot
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	car = ctx.car
	crowds = ctx.crowds
	return true


func joined(ctx: GameCtx) -> void:
	if ctx.car != null and ctx.car.has_signal("bumped"):
		ctx.car.bumped.connect(func(_c: Object, speed: float) -> void: on_bump(speed))
	if _flag == "drop":
		get_tree().create_timer(1.0).timeout.connect(func() -> void: meet())


## The questline's def for story_quests.gd (main.gd `_build_stories` adds every activity's `story_def`).
func story_def() -> Dictionary:
	return {"id": Vipkac.DROP_ID, "pl": "Kolejka po dropa", "en": "The drop queue", "who": [Vipkac.KID, Vipkac.KID],
			"hello": _w("hello_drop"), "closed": _w("closed_drop"), "blurb": _w("blurb_drop"),
			"at": Vipkac.FABIAN_AT, "colour": colour, "hours": hours, "days": [],
			"call": ring, "meet": meet, "busy": busy, "idle": idle}


# --- the words -----------------------------------------------------------------------------------

## The words of tag `t` (vipkac.gd `words`), kept once read: the status line asks every frame.
func _w(t: String, args: Array = []) -> Array:
	var key := "%s|%s" % [t, args]
	if not _wc.has(key):
		_wc[key] = Vipkac.words(dialogue, t, args)
	return _wc[key]


func _call_card() -> Dictionary:
	return {"who": Vipkac.KID, "about": _w("call_drop")}


func _offer_card() -> Dictionary:
	return {"title": _w("offer_drop_title"), "body": _w("offer_drop_body"), "face": Vipkac.KID}


func _quit_words() -> Array:
	return _w("quit_drop")


func grounded() -> Array:
	return _w("grounded_drop") if phase == Phase.RUN else []


func _met_words() -> String:
	return "met Fabian on Nowy Swiat"


# --- the run -------------------------------------------------------------------------------------

func _begin() -> void:
	stage = Stage.TO_FABIAN
	picked.clear()
	left = Vipkac.DROP_TIME
	last = {}
	_hold = 0.0
	_queue(true)
	set_target(Vipkac.FABIAN_AT, true)
	var t := _w("go_drop")
	hud.toast(str(t[0]), str(t[1]))
	_log("to Fabian")


func _run_tick(dt: float) -> void:
	_bump_wait = maxf(0.0, _bump_wait - dt)
	if stage == Stage.DONE:
		return
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var here := Vector2(p.x, p.z)
	if stage == Stage.COMMITTEE:
		left -= dt
		hud.tick_clock(left)
		if left <= 0.0:
			_doors(false)
			return
		_banter_tick(dt)
	var to := target_spot(here)
	if Vector2(_target.x, _target.z).distance_to(to) > 1.0:
		set_target(to, true)  # the nearest sitter left changes as the car moves
	var d := here.distance_to(to)
	_status(d, to)
	if bool(v[2]):
		_hold = 0.0
		return
	if d < arrive and float(v[1]) < ARRIVE_KMH:
		_hold += dt
		if _hold >= HOLD:
			_hold = 0.0
			_arrive(to)
	else:
		_hold = 0.0


## Where the car is sent now: Fabian, the nearest sitter left, or the queue at Vipkac's door.
func target_spot(here: Vector2) -> Vector2:
	return Vipkac.FABIAN_AT if stage == Stage.TO_FABIAN else Vipkac.drop_target(picked, here)


func _arrive(at: Vector2) -> void:
	if stage == Stage.TO_FABIAN:
		stage = Stage.COMMITTEE
		_banter = 7.0
		dialogue.say(car, Vipkac.KID, Vipkac.DROP_LINES, "hello", 4.5, colour, 2.4, true)
		var t := _w("in_drop")
		hud.toast(str(t[0]), str(t[1]))
		_log("picked up Fabian")
		return
	if at == Vipkac.DOOR:
		_doors(true)
		return
	for s: Dictionary in Vipkac.SITTERS:
		if s["at"] != at or picked.has(s["id"]):
			continue
		picked.append(str(s["id"]))
		dialogue.say(car, str(s["name"]), Vipkac.SITTER_LINES, str(s["id"]), 4.5, colour, 2.4, true)
		var t := _w("sitter_in", [s["name"], picked.size(), Vipkac.SITTERS.size()])
		hud.toast(str(t[0]), str(t[1]))
		Access.buzz(40, 0.4)
		_banter = 8.0
		_log("sitter %s in (%d)" % [s["id"], picked.size()])
		return


func _status(d: float, to: Vector2) -> void:
	var hint: Array = ["", ""]
	var badge := ""
	var clock_s := ""
	if stage == Stage.TO_FABIAN:
		hint = _w("wait_drop")
	else:
		badge = "%d/%d" % [picked.size(), Vipkac.SITTERS.size()]
		clock_s = Vipkac.mmss(left)
		if to == Vipkac.DOOR:
			hint = _w("committee_full")
		else:
			for s: Dictionary in Vipkac.SITTERS:
				if s["at"] == to:
					hint = ["%s · %s" % [s["name"], s["street"]], "%s · %s" % [s["name"], s["street"]]]
	status("Kolejka po dropa", clock_s, "%d m" % roundi(d), hint, 0.0, Color(0, 0, 0, 0), badge)


func _banter_tick(dt: float) -> void:
	_banter -= dt
	if _banter > 0.0:
		return
	_banter = randf_range(BANTER.x, BANTER.y)
	if not picked.is_empty() and randf() < 0.5:
		var id: String = picked[randi() % picked.size()]
		dialogue.say(car, str(Vipkac.sitter(id).get("name", id)), Vipkac.SITTER_LINES, id, 5.0, colour, 2.4)
	else:
		dialogue.say(car, Vipkac.KID, Vipkac.DROP_LINES, "", 5.0, colour, 2.4)


## A hit only makes Fabian say something.
func on_bump(speed: float) -> void:
	if phase != Phase.RUN or stage != Stage.COMMITTEE or speed < BUMP_FREE or _bump_wait > 0.0:
		return
	_bump_wait = BUMP_WAIT
	if randf() < 0.5:
		dialogue.say(car, Vipkac.KID, Vipkac.DROP_LINES, "bump", 3.5, colour, 2.4, true)


## The doors open: with the committee at the queue (`there`) or without it (the clock ran out).
func _doors(there: bool) -> void:
	stage = Stage.DONE
	clear_target()
	hide_status()
	var n := picked.size() if there else 0
	var pay := Vipkac.drop_pay(n)
	if wallet != null:
		wallet.pay(int(pay[0]), int(pay[1]), Vipkac.DROP_ID)
	result = Result.GOLD if Vipkac.drop_result(n) == 2 else Result.SILVER
	var tier := Vipkac.drop_tier(n)
	var body := _w(tier + "_body")
	var paid := _w("pay_line", [pay[0], pay[1]])
	show_card(_w(tier + "_title"), ["%s\n%s" % [body[0], paid[0]], "%s\n%s" % [body[1], paid[1]]],
			PackedStringArray(["SZTOS!|DOPE!"]))
	last = {"sitters": n, "pay": pay[0], "respect": pay[1], "left": left, "time": _run_t}
	_log("drop done: %d sitters, %d zł, %.0f s left" % [n, pay[0], left])


func _card_pressed(_index: int) -> void:
	if stage == Stage.DONE:
		finish()


## The queue at Vipkac's front (crowds.gd's site), on for the run and off when it ends however it ends.
func _queue(on: bool) -> void:
	if crowds != null and crowds.has_method("hold_queue"):
		crowds.hold_queue(Vipkac.QUEUE_ID, Vipkac.QUEUE_N if on else 0)


func _ended() -> void:
	_queue(false)
	stage = Stage.TO_FABIAN
	picked.clear()
