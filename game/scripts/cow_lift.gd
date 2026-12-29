extends "res://scripts/activity.gd"
## The flying cow (story `cow`, F 2026-12-23: "in the film they carried a cow", then "he needs the cow for a
## music video"; docs/design/heli-carry.md). Młody Pyza, a rapper from Praga, films his video "Krowa na dachu" on
## the roof of Chałubińskiego 8, and its star, Mućka, is sunbathing on the Poniatówka beach. An activity of the
## kit, flown:
##   - the call: Pyza phones by the kit's clock (pacing.json `cow_lift`), or the player picks it in QUESTS;
##     neither before the helicopter is open;
##   - the run: the helicopter takes off, low and slow over Mućka hooks her harness on, then 2.8 km over the
##     river and the centre to the ring on the roof, 140 m up, where the rope lets her down to the crew
##     (clip_crew.gd);
##   - the swing (sling.gd `churn`) is her mood: chilled, dizzy, then wild. All three make a video and are paid,
##     chilled best. Nothing fails: ✕ sends her back to the beach by water tram.
## Result: stars for arriving, for a chilled cow and for under QUICK s; all three are GOLD.
## Flags (dev_flags.gd): --cow=call (Pyza rings), --cow=fly (taken, over the beach), --cow=carry (hooked
## on), --cow=roof (over the roof), --cow=film (its pixel
## scenes one after the other), --cow=0; --cow-log.
## Cost: idle, the kit's call clock; on a run Mućka's 8 draw calls, the rope, the towel, one beacon and the crew's 5 (6 with her chain).

const Cow := preload("res://scripts/cow.gd")
const ClipCrew := preload("res://scripts/clip_crew.gd")
const Sling := preload("res://scripts/sling.gd")
const Models := preload("res://scripts/models.gd")
const First10 := preload("res://scripts/first10.gd")
const Heli := preload("res://scripts/heli.gd")
const Lang := preload("res://scripts/lang.gd")

enum Stage { NONE, FLY, CARRY, SHOW, RESULT }
enum Mood { CHILLED, DIZZY, WILD }

const STORY := "cow"
const JOB := "cow_lift"
const PYZA := "Młody Pyza"
const COLOUR := Color("#ff5fa2")        ## his shades
const PICK_COLOUR := Color("#ffc23a")   ## the pickup ring, as every flown pickup
const TINTS: Array[Color] = [Color("#8fd6ff"), Color("#ffc23a"), Color("#ff5fa2")]

static var HOURS: Vector2 = Pacer.span("cow_lift", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("cow_lift", "first_call")
static var CALL_COOL: float = Pacer.num("cow_lift", "call_cool")

## Mućka's towel on the open sand of the Poniatówka beach, and the way she faces.
const BEACH := Vector2(1204.0, -322.0)
const BEACH_YAW := 0.7
## The ring: the middle of Chałubińskiego 8's roof. It is flat and bare for 28 m across and nothing within 125 m is
## taller, so it is in full view from the helicopter; the Palace stands 600 m off, behind the star.
const ROOF := Vector2(-1358.0, 857.0)
const ROOF_YAW := 0.95
const DROP_R := 12.0
const DROP_HOLD := 0.8

const PAY: Array[int] = [320, 270, 220]
const QUICK := 140.0
const QUICK_PAY := 60
const RESPECT := 30
## The churn she goes wild at (she is dizzy from Sling.CAREFUL on).
const WILD_AT := 25.0

## Near a ring the view looks this much lower, so the ring, and she in it, stand clear of the hint and the
## talk at the bottom of the screen.
const LOOK_DOWN := 15.0
const LOOK_NEAR := 60.0
## Over the roof the view comes in this close (a share of the player's), looking this high over the roof, and closer
## for the SHOW s the crew films her before the video plays (pixel_scenes.json `cow_clip`) and the card comes.
const ROOF_NEAR := 0.5
const ROOF_UP := 17.0
const SHOW_NEAR := 0.32
const SHOW_UP := 11.0
const SHOW := 2.5
## Under the card the view looks this high, so she stands below it.
const CARD_UP := 25.0
## She speaks this long after the lift; within QUIET_R of the roof nobody chats over the hints.
const HOOKED_HINT := 5.0
const QUIET_R := 220.0

const TICK := 0.25
const TALK_GAP := 9.0
const SWING_GAP := 25.0
## She stands on the roof for this long after the card, or until the player is gone.
const LINGER := 40.0
const LINGER_R := 230.0
## Things she says once, over the place: [middle, radius, tag].
const SIGHTS: Array[Array] = [[Vector2(700.0, -90.0), 330.0, "river"], [Vector2(-600.0, 515.0), 330.0, "city"]]

var stage := Stage.NONE
var heli: Node3D
var take_off: Callable
var sling: Sling
## The ring's middle on the roof, and how far from it Pyza starts waving.
var roof_at := Vector3.ZERO
const WAVE_R := 260.0
## The last run (a check reads it): mood, stars, pay, secs.
var last := {}

var _rig := {}
var _towel: MeshInstance3D
var _crew := {}
var _chain: MeshInstance3D
var _cow_at := Vector3.ZERO
var _yaw := 0.0
var _clock := 0.0
var _slow := 0.0
var _hook_t := 0.0
var _drop_t := 0.0
var _show_t := 0.0
var _talk_t := 0.0
var _swing_t := 0.0
var _linger := 0.0
var _mood := Mood.CHILLED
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
	run_hours = HOURS
	first_call = randf_range(FIRST_CALL.x, FIRST_CALL.y)
	call_cool = CALL_COOL
	rescue_calls = RescueCalls.HOLD
	flown = true
	early_call = true
	log_on = bool(ctx.flags.cow_log)
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	heli = ctx.heli
	take_off = ctx.take_off
	return true


func setup(world: Node3D) -> void:
	super(world)
	roof_at = Vector3(ROOF.x, map.top_height(ROOF.x, ROOF.y, 1.2), ROOF.y)
	sling = Sling.new()
	sling.map = map
	world.add_child(sling)


## The test starts, a second into the drive.
func joined(ctx: GameCtx) -> void:
	if _flag in ["call", "fly", "carry", "roof", "film"]:
		var focus_at: Callable = ctx.focus_at
		get_tree().create_timer(1.0).timeout.connect(func() -> void: _test_start(focus_at))


func _test_start(focus_at: Callable) -> void:
	if _flag == "call":
		super.ring()
		return
	if _flag == "film":
		play_scenes(["cow_roof", "cow_beach", "cow_clip"], func() -> void: _log("the film is over"))
		return
	start()
	var at := _cow_at + Vector3(0, Sling.ROPE + Cow.TALL - 0.5, 0)
	if _flag == "fly":
		at += Vector3(-45.0, 14.0, 12.0)
	heli.place(at, PI * 0.5, at.y - _ground(Vector2(at.x, at.z)))
	if _flag != "fly":
		_hook()
	if _flag == "roof":
		var over: Vector3 = roof_at + Vector3(6.0, Heli.LIFT_CLEAR + Heli.LIFT_ROPE, -4.0)
		heli.place(over, PI * 0.5, over.y - _ground(ROOF))
		sling.p = over - Vector3(0, Sling.ROPE, 0)
	focus_at.call(heli.global_position)


# --- the questline and the calls ------------------------------------------------------------------

func story_def() -> Dictionary:
	return {"id": STORY, "pl": _w("name")[0], "en": _w("name")[1], "who": [PYZA, PYZA],
			"hello": ["", ""], "closed": _w("closed"), "blurb": _w("blurb"), "at": Vector2.INF, "map_at": BEACH, "colour": colour, "hours": hours,
			"days": [], "shown": open, "ready": open, "unlock": QuestBook.words.bind("unlock_heli_after_opening"),
			"call": ring, "meet": func() -> bool: return false, "busy": busy, "idle": idle}


## The helicopter is the player's and the first minutes are over, as for Bartek's chapter.
func open() -> bool:
	return First10.heli_available(wallet, hud.vehicle_shown) \
			and (not opening_settled.is_valid() or bool(opening_settled.call()))


func ring() -> bool:
	return open() and super()


func can_call() -> bool:
	return open()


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
	return {"who": PYZA, "about": _w("call")}


func _reward() -> Array:
	return up_to(PAY.max() + QUICK_PAY)


func _offer_card() -> Dictionary:
	return {"title": _w("offer_title"), "body": _w("offer_body"), "face": PYZA}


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


## What the swinging has done to her.
static func mood_of(churn: float) -> Mood:
	return Mood.CHILLED if churn < Sling.CAREFUL else (Mood.DIZZY if churn < WILD_AT else Mood.WILD)


## [złoty, respect, stars] for a flight.
static func pay(churn: float, secs: float) -> Array:
	var quick := secs <= QUICK
	return [PAY[mood_of(churn)] + (QUICK_PAY if quick else 0), RESPECT, Sling.stars(mood_of(churn) == Mood.CHILLED, quick)]


func close_shot(focus: Vector3) -> Vector4:
	var ring := _cow_at if stage == Stage.FLY else roof_at
	if stage == Stage.NONE or phase == Phase.IDLE or not bool(vehicle.call()[2]) or _flat(focus, ring) >= LOOK_NEAR:
		return Vector4(focus.x, focus.y, focus.z, 1.0)
	if stage == Stage.FLY:
		return Vector4(focus.x, focus.y - LOOK_DOWN, focus.z, 1.0)
	var filming := stage != Stage.CARRY
	return Vector4(roof_at.x, roof_at.y + (CARD_UP if stage == Stage.RESULT else SHOW_UP if filming else ROOF_UP), roof_at.z, SHOW_NEAR if filming else ROOF_NEAR)


## Paid already: the show and its card are not given up.
func _can_abort() -> bool:
	return stage != Stage.SHOW and super()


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
	_crew = ClipCrew.build()
	_beacon.get_parent().add_child(_crew["root"])
	_crew["root"].global_position = roof_at
	stage = Stage.FLY
	last = {}
	_hook_t = 0.0
	sling.uncoach()
	_drop_t = 0.0
	_talk_t = 0.0
	_mood = Mood.CHILLED
	_seen = {}
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.recolour(PICK_COLOUR)
	set_target(BEACH, false, Vector3.INF, Sling.HOOK_R)
	_fly(0.0)
	if _flag in ["fly", "carry", "roof"]:
		_off()
	else:
		play_scenes(["cow_roof", "cow_beach"], _off)


## Off to the beach, once the scenes have told why.
func _off() -> void:
	if phase != Phase.RUN or stage != Stage.FLY:
		return
	if not bool(vehicle.call()[2]) and take_off.is_valid():
		take_off.call()
	_fly(0.0)
	_log("to the beach")


## Every frame, whatever the phase: Mućka's pose, the rope, and her last minute on the roof.
func _tick(dt: float) -> void:
	if _rig.is_empty():
		return
	_clock += dt
	if stage == Stage.CARRY and phase == Phase.RUN:
		sling.fly(dt, heli, roof_at, DROP_R)
		var near := Vector2(sling.p.x - roof_at.x, sling.p.z - roof_at.z).length() < DROP_R * 3.0
		_yaw = lerp_angle(_yaw, ROOF_YAW if near else heli.rotation.y + PI, 1.0 - exp(-1.2 * dt))
		var pose := sling.pose(Sling.anchor_of(heli), _yaw)
		_rig["root"].global_transform = pose
		_cow_at = pose.origin
		Cow.pose(_rig, _clock, Cow.Mood.STAND if sling.resting else Cow.Mood.HANG, clampf(sling.angle / Sling.SWING_WILD, 0.0, 1.0))
	else:
		_rig["root"].global_transform = Transform3D(Basis(Vector3.UP, _yaw), _cow_at)
		Cow.pose(_rig, _clock, Cow.Mood.LIE if stage == Stage.FLY else Cow.Mood.STAND)
		if stage != Stage.FLY:
			_after_ride()
		if stage == Stage.SHOW and phase == Phase.RUN:
			_show_t += dt
			if _show_t >= SHOW:
				_show_t = -INF  # once: the video plays, then the card
				play_scenes(["cow_clip"], _card)
	var show := ClipCrew.Show.RAP
	if stage in [Stage.FLY, Stage.CARRY]:
		show = ClipCrew.Show.WAVE if stage == Stage.CARRY and _flat(_cow_at, roof_at) < WAVE_R else ClipCrew.Show.WAIT
	ClipCrew.pose(_crew, _clock, show)
	if phase == Phase.IDLE:
		_linger -= dt
		if _linger <= 0.0 or _flat(vehicle.call()[0], _cow_at) > LINGER_R:
			_put_away()


## How she stands after the flight: nodding to the beat, or swaying about if it shook her.
func _after_ride() -> void:
	var wild := float(_mood) / float(Mood.WILD)
	var head: Node3D = _rig["head"]
	head.rotation = Vector3(0.12 * absf(sin(_clock * 9.0)), 0.5 * wild * sin(_clock * 1.7), 0.55 * wild * sin(_clock * 2.6))
	(_rig["body"] as Node3D).rotation.z = 0.07 * wild * sin(_clock * 2.6)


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
	var cue := []
	if not bool(v[2]):
		hint = _w("hint_heli")
		_hook_t = 0.0
		sling.uncoach()
	elif Sling.can_hook(d, at.y - _cow_at.y - Cow.TALL, heli.speed()):
		_hook_t += dt
		if _hook_t >= Sling.HOOK_HOLD:
			_hook()
			return
	else:
		_hook_t = maxf(0.0, _hook_t - dt)
	if bool(v[2]):
		sling.coach(dt, at, heli.vel, _cow_at + Vector3(0, Cow.TALL, 0))
		cue = sling.cue_words(dialogue)
	flight_status(_w("title"), "", _metres(d), hint if cue.is_empty() else cue, _hook_t / Sling.HOOK_HOLD, PICK_COLOUR)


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
	set_target(ROOF, false, roof_at, DROP_R)
	flight_status(_w("carrying"), "0:00", _metres(_flat(heli.global_position, roof_at)), _w("hint_roof"))
	Access.buzz(30, 0.4)
	_log("hooked on")


func _carry(dt: float) -> void:
	var d := _flat(heli.global_position, roof_at)
	if sling.stands_on(roof_at, DROP_R):
		_drop_t += dt
		if _drop_t >= DROP_HOLD:
			_set_down()
			return
	else:
		_drop_t = 0.0
	var now := mood_of(sling.churn)
	if now != _mood:
		_mood = now
		hud.cue("ping")
		_log("she is %s now (churn %.1f)" % [Mood.keys()[now], sling.churn])
	# What the flight is about comes first, alone on the screen: she speaks after it.
	var hint := _w("hint_roof")
	if sling.needs_reposition(roof_at, DROP_R):
		hint = QuestBook.words("flight_clear_load")
	elif sling.lowering:
		hint = _w("hint_lower" if sling.too_high(Sling.anchor_of(heli), roof_at) else "hint_hold")
	elif sling.swing == Sling.Swing.WILD:
		hint = _w("hint_swing")
	elif d < 90.0:
		hint = _w("hint_ring")
	var secs := int(sling.secs)
	var mood := _w("mood_%d" % _mood)
	var title := ["%s · %s" % [_mucka(), mood[0]], "%s · %s" % [_mucka(), mood[1]]]
	flight_status(title, "%d:%02d" % [secs / 60, secs % 60],
			_metres(d), hint, clampf(sling.churn / WILD_AT, 0.0, 1.0), TINTS[_mood])
	_chat(dt)


static func _metres(d: float) -> String:
	return "%d m" % roundi(d) if d < 1000.0 else "%.1f km" % (d / 1000.0)


## A few short lines a run (F 2026-12-23: too much text): the lift, two sights, a wild swing.
func _chat(dt: float) -> void:
	_swing_t -= dt
	_talk_t -= dt
	if sling.swing == Sling.Swing.WILD and _swing_t <= 0.0:
		_swing_t = SWING_GAP
		_say("swing")
		return
	if sling.lowering or _flat(_cow_at, roof_at) < QUIET_R:
		return
	for s: Array in SIGHTS:
		if not _seen.has(s[2]) and Vector2(_cow_at.x, _cow_at.z).distance_to(s[0]) < float(s[1]):
			_seen[s[2]] = true
			_talk_t = TALK_GAP
			_say(s[2])
			return
	if _talk_t <= 0.0 and not _seen.has("hook"):
		_seen["hook"] = true
		_talk_t = TALK_GAP
		_say("hook")


## Every line hangs on Mućka herself: when she goes, what is still waiting to be said goes with her (after ✕ she
## talked on), and a new line takes the place of the old one instead of queueing over the hints.
func _say(t: String) -> void:
	if dialogue != null and not _rig.is_empty():
		dialogue.say(_rig["root"], _mucka(), "cow_lift_mucka", t, 3.2, colour, 6.0, true)


func _set_down() -> void:
	stage = Stage.SHOW
	_show_t = 0.0
	_cow_at = sling.p - Vector3(0, Cow.TALL, 0)
	_chain = MeshInstance3D.new()
	_chain.mesh = ClipCrew.chain_mesh()
	_chain.material_override = Models.material()
	(_rig["body"] as Node3D).add_child(_chain)
	var churn := sling.churn
	var secs := sling.secs
	sling.release()
	heli.sling = 0.0
	clear_target()
	flight_status(_w("title"), "", "", _w("landed"))
	var p := pay(churn, secs)
	var made := mood_of(churn)
	_mood = made
	last = {"mood": made, "stars": p[2], "pay": p[0], "secs": secs, "churn": churn}
	result = Result.GOLD if p[2] == 3 else Result.SILVER
	pay_and_bank(p[0], p[1], JOB)
	_say("roof")
	_log("set down: %s, churn %.1f, %.0f s, %d stars, pay %d" % [Mood.keys()[made], churn, secs, p[2], p[0]])


func _card() -> void:
	stage = Stage.RESULT
	var made: Mood = last["mood"]
	var title := _w("done_%d_title" % made)
	var body := _w("done_%d_body" % made)
	var tally := _w("tally", ["★" if made == Mood.CHILLED else "☆", "★" if float(last["secs"]) <= QUICK else "☆", "%d:%02d" % [int(QUICK) / 60, int(QUICK) % 60]])
	var paid := _w("paid", [last["pay"], RESPECT])
	var stars := Sling.star_text(last["stars"])
	show_card(["%s %s" % [title[0], stars], "%s %s" % [title[1], stars]],
			["%s\n%s\n%s" % [body[0], tally[0], paid[0]], "%s\n%s\n%s" % [body[1], tally[1], paid[1]]], PackedStringArray(["MUU!|MOO!"]))


func _card_pressed(_index: int) -> void:
	if stage == Stage.RESULT:
		finish()


## Mućka and the crew stay on the roof for a while after a delivery; any other end takes her away.
func _ended() -> void:
	if stage == Stage.CARRY:
		heli.sling = 0.0
		sling.release()
	if stage in [Stage.SHOW, Stage.RESULT]:
		_linger = LINGER
	else:
		_put_away()


func _put_away() -> void:
	if not _rig.is_empty():
		_rig["root"].queue_free()
		_rig = {}
	if not _crew.is_empty():
		_crew["root"].queue_free()
		_crew = {}
	if _towel != null:
		_towel.queue_free()
		_towel = null
	stage = Stage.NONE
