extends "res://scripts/activity.gd"
## The flying cow (story `cow`, F 2026-12-23: "in the film they carried a cow"; docs/design/heli-carry.md).
## KROWA 2.0, the milk bar on Żelazna, promises milk straight from the cow, and an inspector is coming to
## see the cow. Mućka is sunbathing on the Poniatówka beach. An activity of the kit, flown:
##   - the call: Sylwia phones by the kit's clock (pacing.json `cow_lift`), or the player picks it in QUESTS;
##     neither before the helicopter is open;
##   - the run: the helicopter takes off, low and slow over Mućka hooks her harness on, then 3.4 km over the
##     river and past the Palace to the ring by the bar, where the rope lets her down;
##   - the swing (sling.gd `churn`) turns the milk into cream and then butter: all three are paid, milk
##     best. Nothing fails: ✕ sends her back to the beach by water tram.
## Result: stars for arriving, for milk and for under QUICK s; all three are GOLD.
## Flags (dev_flags.gd): --cow=call (Sylwia rings), --cow=fly (taken, over the beach), --cow=carry (hooked
## on), --cow=bar (over the bar), --cow=0; --cow-log.
## Cost: idle, the kit's call clock; on a run Mućka's 8 draw calls, the rope, the towel and one beacon.

const Cow := preload("res://scripts/cow.gd")
const Sling := preload("res://scripts/sling.gd")
const Models := preload("res://scripts/models.gd")
const First10 := preload("res://scripts/first10.gd")
const Heli := preload("res://scripts/heli.gd")
const Lang := preload("res://scripts/lang.gd")

enum Stage { NONE, FLY, CARRY, RESULT }
enum Product { MILK, CREAM, BUTTER }

const STORY := "cow"
const JOB := "cow_lift"
const SYLWIA := "Sylwia"
const COLOUR := Color("#8fd6ff")        ## the bar's neon
const PICK_COLOUR := Color("#ffc23a")   ## the pickup ring, as every flown pickup
const TINTS: Array[Color] = [Color("#8fd6ff"), Color("#ffe3a3"), Color("#ffb62e")]

static var HOURS: Vector2 = Pacer.span("cow_lift", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("cow_lift", "first_call")
static var CALL_COOL: float = Pacer.num("cow_lift", "call_cool")

## Mućka's towel on the open sand of the Poniatówka beach, and the way she faces.
const BEACH := Vector2(1204.0, -322.0)
const BEACH_YAW := 0.7
## The ring: the street corner by the zebra, 50 m from KROWA 2.0's door (storefronts.gd `krowa_norblin`):
## the one spot of paving near it that neither the towers nor the square's trees hide from a helicopter
## coming from the river.
const BAR := Vector2(-2144.0, 208.0)
const BAR_YAW := -1.2
const DROP_R := 9.0
const DROP_HOLD := 0.8

const PAY: Array[int] = [320, 270, 220]
const QUICK := 165.0
const QUICK_PAY := 60
const RESPECT := 30
## The churn that ends the cream (the milk's end is Sling.CAREFUL).
const BUTTER := 25.0

## Near a ring the view looks this much lower, so the ring, and she in it, stand clear of the hint and the
## talk at the bottom of the screen.
const LOOK_DOWN := 15.0
const LOOK_NEAR := 60.0
## The first seconds on the rope say how the milk works; within QUIET_R of the bar nobody chats over the hints.
const HOOKED_HINT := 5.0
const QUIET_R := 220.0

const TICK := 0.25
const TALK := Vector2(9.0, 14.0)
const SWING_GAP := 10.0
## She stands at the bar for this long after the card, or until the player is gone.
const LINGER := 40.0
const LINGER_R := 230.0
## Things she says once, over the place: [middle, radius, tag].
const SIGHTS: Array[Array] = [[Vector2(700.0, -190.0), 330.0, "river"], [Vector2(-1230.0, 245.0), 330.0, "palace"]]

var stage := Stage.NONE
var heli: Node3D
var take_off: Callable
var sling: Sling
## The ring's middle on the ground.
var bar_at := Vector3.ZERO
## The last run (a check reads it): product, stars, pay, secs.
var last := {}

var _rig := {}
var _towel: MeshInstance3D
var _cow_at := Vector3.ZERO
var _yaw := 0.0
var _clock := 0.0
var _slow := 0.0
var _hook_t := 0.0
var _drop_t := 0.0
var _talk_t := 0.0
var _swing_t := 0.0
var _linger := 0.0
var _product := Product.MILK
var _seen := {}
var _flag := ""
var _wc := {}


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.cow_flag)
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "CowLift"
	tag = JOB
	colour = COLOUR
	dark = Color("#2b282d")
	hours = HOURS
	first_call = randf_range(FIRST_CALL.x, FIRST_CALL.y)
	call_cool = CALL_COOL
	rescue_calls = RescueCalls.HOLD
	flown = true
	log_on = bool(ctx.flags.cow_log)
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	heli = ctx.heli
	take_off = ctx.take_off
	return true


func setup(world: Node3D) -> void:
	super(world)
	bar_at = Vector3(BAR.x, _ground(BAR), BAR.y)
	sling = Sling.new()
	sling.map = map
	world.add_child(sling)


## The test starts, a second into the drive.
func joined(ctx: GameCtx) -> void:
	if _flag in ["call", "fly", "carry", "bar"]:
		var focus_at: Callable = ctx.focus_at
		get_tree().create_timer(1.0).timeout.connect(func() -> void: _test_start(focus_at))


func _test_start(focus_at: Callable) -> void:
	if _flag == "call":
		super.ring()
		return
	start()
	var at := _cow_at + Vector3(0, Sling.ROPE + Cow.TALL - 0.5, 0)
	if _flag == "fly":
		at += Vector3(-45.0, 14.0, 12.0)
	heli.place(at, PI * 0.5, at.y - _ground(Vector2(at.x, at.z)))
	if _flag != "fly":
		_hook()
	if _flag == "bar":
		var over: Vector3 = bar_at + Vector3(6.0, Heli.CRUISE, -4.0)
		heli.place(over, PI * 0.5, Heli.CRUISE)
		sling.p = over - Vector3(0, Sling.ROPE, 0)
	focus_at.call(heli.global_position)


# --- the questline and the calls ------------------------------------------------------------------

func story_def() -> Dictionary:
	return {"id": STORY, "pl": _w("name")[0], "en": _w("name")[1], "who": [SYLWIA, SYLWIA],
			"hello": ["", ""], "closed": _w("closed"), "blurb": _w("blurb"), "at": Vector2.INF, "colour": colour, "hours": hours,
			"days": [], "shown": open, "ready": open, "call": ring, "meet": func() -> bool: return false, "busy": busy, "idle": idle}


## The helicopter is the player's and the first minutes are over, as for Bartek's chapter.
func open() -> bool:
	return First10.heli_available(wallet, hud.vehicle_shown) \
			and (not opening_settled.is_valid() or bool(opening_settled.call()))


func ring() -> bool:
	return open() and super()


## The words of tag `t` (dialogue.json group `cow_lift`), kept once read; `args` fill its {0}, {1}...
func _w(t: String, args: Array = []) -> Array:
	if not _wc.has(t):
		var l: Array = dialogue.line("cow_lift", t, true) if dialogue != null else []
		_wc[t] = [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]
	var out: Array = _wc[t]
	return out if args.is_empty() else [str(out[0]).format(args), str(out[1]).format(args)]


func _mucka() -> String:
	return _w("mucka")[0]


func _call_card() -> Dictionary:
	return {"who": SYLWIA, "about": _w("call")}


func _offer_card() -> Dictionary:
	return {"title": _w("offer_title"), "body": _w("offer_body"), "face": SYLWIA}


func _quit_words() -> Array:
	return _w("quit")


## Mućka hangs on the rope: the vehicle button may not land (activities.gd `load_words`).
func load_words() -> Array:
	return _w("no_landing") if phase == Phase.RUN and stage == Stage.CARRY else []


func needs_heli() -> bool:
	return phase == Phase.RUN and stage == Stage.FLY


func target_colour() -> Color:
	return COLOUR if stage == Stage.CARRY else PICK_COLOUR


## No stop assist: the rings are for the helicopter.
func stop_spot() -> Vector3:
	return Vector3.INF


## What the churn has made of the milk.
static func product(churn: float) -> Product:
	return Product.MILK if churn < Sling.CAREFUL else (Product.CREAM if churn < BUTTER else Product.BUTTER)


## [złoty, respect, stars] for a flight.
static func pay(churn: float, secs: float) -> Array:
	var quick := secs <= QUICK
	return [PAY[product(churn)] + (QUICK_PAY if quick else 0), RESPECT, Sling.stars(product(churn) == Product.MILK, quick)]


func close_shot(focus: Vector3) -> Vector4:
	var ring := _cow_at if stage == Stage.FLY else bar_at
	var near := stage in [Stage.FLY, Stage.CARRY] and bool(vehicle.call()[2]) and _flat(focus, ring) < LOOK_NEAR
	return Vector4(focus.x, focus.y - (LOOK_DOWN if near else 0.0), focus.z, 1.0)


# --- the run --------------------------------------------------------------------------------------

func _begin() -> void:
	_put_away()
	_rig = Cow.build()
	_beacon.get_parent().add_child(_rig["root"])
	_towel = MeshInstance3D.new()
	_towel.mesh = Cow.beach_mesh()
	_towel.material_override = Models.material()
	_beacon.get_parent().add_child(_towel)
	_cow_at = Vector3(BEACH.x, _ground(BEACH), BEACH.y)
	_yaw = BEACH_YAW
	_towel.global_transform = Transform3D(Basis(Vector3.UP, _yaw).scaled(Vector3.ONE * Cow.SIZE), _cow_at)
	stage = Stage.FLY
	last = {}
	_hook_t = 0.0
	_drop_t = 0.0
	_talk_t = 0.0
	_product = Product.MILK
	_seen = {}
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.recolour(PICK_COLOUR)
	set_target(BEACH, false, Vector3.INF, Sling.HOOK_R)
	if not bool(vehicle.call()[2]) and take_off.is_valid():
		take_off.call()
	var t := _w("go")
	hud.toast(str(t[0]), str(t[1]))
	_log("to the beach")


## Every frame, whatever the phase: Mućka's pose, the rope, and her last minute at the bar.
func _tick(dt: float) -> void:
	if _rig.is_empty():
		return
	_clock += dt
	if stage == Stage.CARRY and phase == Phase.RUN:
		sling.fly(dt, heli, bar_at, DROP_R)
		var near := Vector2(sling.p.x - bar_at.x, sling.p.z - bar_at.z).length() < DROP_R * 3.0
		_yaw = lerp_angle(_yaw, BAR_YAW if near else heli.rotation.y + PI, 1.0 - exp(-1.2 * dt))
		var pose := sling.pose(Sling.anchor_of(heli), _yaw)
		_rig["root"].global_transform = pose
		_cow_at = pose.origin
		Cow.pose(_rig, _clock, Cow.Mood.STAND if sling.resting else Cow.Mood.HANG, clampf(sling.angle / Sling.SWING_WILD, 0.0, 1.0))
	else:
		_rig["root"].global_transform = Transform3D(Basis(Vector3.UP, _yaw), _cow_at)
		Cow.pose(_rig, _clock, Cow.Mood.LIE if stage == Stage.FLY else Cow.Mood.STAND)
	if phase == Phase.IDLE:
		_linger -= dt
		if _linger <= 0.0 or _flat(vehicle.call()[0], _cow_at) > LINGER_R:
			_put_away()


func _run_tick(dt: float) -> void:
	_slow += dt
	if _slow < TICK:
		return
	var step := _slow
	_slow = 0.0
	match stage:
		Stage.FLY:
			_fly(step)
		Stage.CARRY:
			_carry(step)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _fly(dt: float) -> void:
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	var d := _flat(at, _cow_at)
	var hint := _w("hint_down" if d < 120.0 else "hint_beach")
	if not bool(v[2]):
		hint = _w("hint_heli")
		_hook_t = 0.0
	elif Sling.can_hook(d, at.y - _cow_at.y - Cow.TALL, heli.speed()):
		_hook_t += dt
		if _hook_t >= Sling.HOOK_HOLD:
			_hook()
			return
	else:
		_hook_t = maxf(0.0, _hook_t - dt)
		if d < 70.0 and not _seen.has("hello"):
			_seen["hello"] = true
			_say(_mucka(), "hello")
	status(Lang.pick(_w("title")[0], _w("title")[1]), "", _metres(d), hint, _hook_t / Sling.HOOK_HOLD, PICK_COLOUR)


## The harness is on: up she goes, the helicopter back to its cruise height by itself.
func _hook() -> void:
	heli.landing = false
	heli.alt_target = maxf(heli.alt_target, Heli.CRUISE)
	heli.sling = 1.0
	sling.hook(_cow_at, Cow.TALL)
	stage = Stage.CARRY
	_talk_t = HOOKED_HINT
	_swing_t = HOOKED_HINT
	_beacon.pattern = Beacon.Pattern.SOLID
	_beacon.recolour(COLOUR)
	set_target(BAR, false, bar_at, DROP_R)
	Access.buzz(30, 0.4)
	_log("hooked on")


func _carry(dt: float) -> void:
	var d := _flat(heli.global_position, bar_at)
	if sling.stands_on(bar_at, DROP_R):
		_drop_t += dt
		if _drop_t >= DROP_HOLD:
			_set_down()
			return
	else:
		_drop_t = 0.0
	var now := product(sling.churn)
	if now != _product:
		_product = now
		hud.cue("ping")
		_say(SYLWIA, "cream" if now == Product.CREAM else "butter")
		_log("the milk is %s now (churn %.1f)" % [Product.keys()[now], sling.churn])
	# What the flight is about comes first, alone on the screen: she speaks after it.
	var hint := _w("hooked" if sling.secs < HOOKED_HINT else "hint_bar")
	if sling.lowering:
		hint = _w("hint_lower" if sling.too_high(Sling.anchor_of(heli), bar_at) else "hint_hold")
	elif sling.swing == Sling.Swing.WILD:
		hint = _w("hint_swing")
	elif d < 90.0:
		hint = _w("hint_ring")
	var secs := int(sling.secs)
	status("%s · %s" % [_mucka().to_upper(), Lang.pick(_w("product_%d" % _product)[0], _w("product_%d" % _product)[1])], "%d:%02d" % [secs / 60, secs % 60],
			_metres(d), hint, clampf(sling.churn / BUTTER, 0.0, 1.0), TINTS[_product])
	_chat(dt)


static func _metres(d: float) -> String:
	return "%d m" % roundi(d) if d < 1000.0 else "%.1f km" % (d / 1000.0)


## A wild swing first, then the sights, then small talk.
func _chat(dt: float) -> void:
	_swing_t -= dt
	_talk_t -= dt
	if sling.swing == Sling.Swing.WILD and _swing_t <= 0.0:
		_swing_t = SWING_GAP
		_say(_mucka(), "swing")
		return
	if sling.lowering or _flat(_cow_at, bar_at) < QUIET_R:
		return
	for s: Array in SIGHTS:
		if not _seen.has(s[2]) and Vector2(_cow_at.x, _cow_at.z).distance_to(s[0]) < float(s[1]):
			_seen[s[2]] = true
			_talk_t = TALK.x
			_say(_mucka(), s[2])
			return
	if _talk_t <= 0.0 and not _seen.has("hook"):
		_seen["hook"] = true
		_talk_t = TALK.x
		_say(_mucka(), "hook")
	elif _talk_t <= 0.0:
		_talk_t = randf_range(TALK.x, TALK.y)
		_say(SYLWIA if randf() < 0.45 else _mucka(), "")


## Every line hangs on Mućka herself: when she goes, what is still waiting to be said goes with her (after ✕ she
## talked on), and a new line takes the place of the old one instead of queueing over the hints.
func _say(who: String, t: String) -> void:
	if dialogue == null or _rig.is_empty():
		return
	var mucka := who == _mucka()
	dialogue.say(_rig["root"], who, "cow_lift_mucka" if mucka else "cow_lift_sylwia", t, 4.6, colour, 6.0, t != "")


func _set_down() -> void:
	stage = Stage.RESULT
	_cow_at = sling.p - Vector3(0, Cow.TALL, 0)
	var churn := sling.churn
	var secs := sling.secs
	sling.release()
	heli.sling = 0.0
	clear_target()
	hide_status()
	var p := pay(churn, secs)
	var made := product(churn)
	last = {"product": made, "stars": p[2], "pay": p[0], "secs": secs, "churn": churn}
	result = Result.GOLD if p[2] == 3 else Result.SILVER
	pay_and_bank(p[0], p[1], JOB)
	var title := _w("done_%d_title" % made)
	var body := _w("done_%d_body" % made)
	var tally := _w("tally", ["★" if made == Product.MILK else "☆", "★" if secs <= QUICK else "☆", "%d:%02d" % [int(QUICK) / 60, int(QUICK) % 60]])
	var paid := _w("paid", [p[0], p[1]])
	var stars := Sling.star_text(p[2])
	show_card(["%s %s" % [title[0], stars], "%s %s" % [title[1], stars]],
			["%s\n%s\n%s" % [body[0], tally[0], paid[0]], "%s\n%s\n%s" % [body[1], tally[1], paid[1]]], PackedStringArray(["MUU!|MOO!"]))
	_say(_mucka(), "bar")
	_log("set down: %s, churn %.1f, %.0f s, %d stars, pay %d" % [Product.keys()[made], churn, secs, p[2], p[0]])


func _card_pressed(_index: int) -> void:
	if stage == Stage.RESULT:
		finish()


## Mućka stays at the bar for a while after a delivery; any other end takes her away.
func _ended() -> void:
	if stage == Stage.CARRY:
		heli.sling = 0.0
		sling.release()
	if stage == Stage.RESULT:
		_linger = LINGER
	else:
		_put_away()


func _put_away() -> void:
	if not _rig.is_empty():
		_rig["root"].queue_free()
		_rig = {}
	if _towel != null:
		_towel.queue_free()
		_towel = null
	stage = Stage.NONE
