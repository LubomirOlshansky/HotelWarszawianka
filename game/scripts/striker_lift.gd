extends "res://scripts/activity.gd"
## The late striker (story `striker`, F 2026-12-23: "take a footballer from a club, The View maybe, to the
## stadium where the match is about to start"; docs/design/heli-striker.md). Oskar Spalony is still on a sofa
## at THE WJU, the club on Spektrum Tower's roof, and LEGUMINA kicks off soon. An activity of the kit, flown:
##   - the call: Halina, the team's manager, phones by the kit's clock (pacing.json `striker_lift`), or the
##     player picks it in QUESTS; neither before the helicopter is open;
##   - the run: hover over the club's deck and the sofa hooks on with Oskar on it; the clock to the kick-off
##     starts there. 3.2 km past the Palace to Stadion Leguminy, full of fans (stadium_match.gd);
##     over the middle of the pitch the rope lets them down, and Oskar gets up and scores;
##   - the clock is the outcome: in the starting eleven, off the bench, or in stoppage time. All three are
##     paid. Nothing fails: ✕ sends Oskar back to his smoothie.
## Result: stars for arriving, for the kick-off and for a careful flight; all three are GOLD.
## Flags (dev_flags.gd): --striker=call (Halina rings), --striker=fly (taken, near the club), --striker=carry
## (hooked on), --striker=beer (hooked on just past the club), --striker=pitch (over the stadium), --striker=late (the same after the kick-off), --striker=hold (over the
## stadium and never let down, to measure the frame), --striker=dark (the same without its two lamps), --striker=gate (over the police at
## the entrance), --striker=0; --striker-log.
## Cost: idle, the kit's call clock; on a run Oskar's 7 draw calls, the club's rug, the rope and one beacon, and the match's
## (stadium_match.gd, match_police.gd) from MATCH_R on; the party on the roof (club_party.gd) until then.

const Striker := preload("res://scripts/striker.gd")
const StrikerBeer := preload("res://scripts/striker_beer.gd")
const StadiumMatch := preload("res://scripts/stadium_match.gd")
const ClubParty := preload("res://scripts/club_party.gd")
const MatchPolice := preload("res://scripts/match_police.gd")
const Sling := preload("res://scripts/sling.gd")
const Models := preload("res://scripts/models.gd")
const First10 := preload("res://scripts/first10.gd")
const Heli := preload("res://scripts/heli.gd")
const Lang := preload("res://scripts/lang.gd")

enum Stage { NONE, FLY, CARRY, SHOW, RESULT }
## When he got there: before the kick-off, in the first BENCH s after it, or later.
enum Entry { STARTS, BENCH, STOPPAGE }

const STORY := "striker"
const JOB := "striker_lift"
const HALINA := "Halina"
const COLOUR := Color("#7dffa8")        ## the stadium's neon
const PICK_COLOUR := Color("#ffc23a")   ## the pickup ring, as every flown pickup
const TINTS: Array[Color] = [Color("#7dffa8"), Color("#ffc23a"), Color("#ff8f5a")]

static var HOURS: Vector2 = Pacer.span("striker_lift", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("striker_lift", "first_call")
static var CALL_COOL: float = Pacer.num("striker_lift", "call_cool")

## The sofa's place on THE WJU's deck: the free corner behind the DJ's booth, between two palms (landmarks/
## shared.gd `spektrum_layout`), and the deck's height over the street (`spektrum_plan` deck_h).
const CLUB := Vector2(-1674.5, -95.2)
const CLUB_DECK := 125.4
const CLUB_YAW := 0.0
## The ring round it: the deck's free corner. The rope hooks on from Sling.HOOK_R all the same.
const PICK_R := 4.6
## No guest stands nearer to the sofa than this.
const PARTY_OFF := 3.1
## From the hook until this far from the club the helicopter keeps over the roof.
const CLUB_CLEAR := 60.0

## The ring on the pitch: its middle circle.
const DROP_R := 9.0
const DROP_HOLD := 0.8
## The stadium becomes the target this long after the hook: a new target in a hands-off hover sends the camera
## off to look at it (main.gd `_new_target`), right over the lift.
const AIM_AFTER := 3.5
## How he hangs over the ring: across the pitch's length, facing the goal he will score in.
const PITCH_YAW := -0.09

## Seconds from the hook to the kick-off, and how long after it the bench is still a good place.
const KICKOFF := 150.0
const BENCH := 60.0
const PAY: Array[int] = [320, 270, 220]
const CAREFUL_PAY := 60
const RESPECT := 30
const GOAL_FILMS: Array[String] = ["oskar_goal", "oskar_goal_bench", "oskar_goal_stoppage"]

## Near a ring the view looks this much lower (cow_lift.gd), and over the club and the stadium it tilts down to
## TILT degrees: at the usual angle the stadium's near roof hides the middle of the pitch.
const LOOK_DOWN := 15.0
const LOOK_NEAR := 60.0
const CLUB_NEAR := 0.65
const CLUB_UP := 9.0
const SHOW_ALONG := 26.0
const SHOW_DOWN := 14.0
const SHOW_NEAR := 0.55
const TILT := 52.0
const TILT_FAR := 240.0
const TILT_NEAR := 110.0

const TICK := 0.25
const HOOKED_HINT := 5.0
const SWING_GAP := 14.0
## The match is built when he is this near, and stands until the player is LINGER_R away or LINGER s passed.
const MATCH_R := 900.0
const LINGER := 60.0
const LINGER_R := 420.0
## Things he says once, over the place: [middle, radius, tag].
const SIGHTS: Array[Array] = [[Vector2(-1230.0, 245.0), 330.0, "palace"], [Vector2(920.0, 1375.0), 420.0, "stadium"]]

## The show after the set-down (s): he gets up, runs to the ball, shoots, the ball is in, the card.
const UP := 0.8
const DIZZY := 1.4
const DASH := 1.5
const SHOT := 1.1
const PARTY := 2.0
## The ball's place and where it goes in, in the match's frame (LEGUMINA attacks +z).
const BALL_AT := Vector3(-2.0, 0.0, 14.0)
const TOP_CORNER := Vector3(-4.6, 2.6, 53.8)

var stage := Stage.NONE
var heli: Node3D
var take_off: Callable
## The game's sounds (null in a check): the whistle and the stands.
var sfx: Node
## The city's sounds, for the chant of the full stands (null in a check).
var city_sounds: Node
var sling: Sling
var beer := StrikerBeer.new()
## The sofa's foot on the deck, and the ring's middle on the pitch (what the map says a load stands on there:
## the roof grid holds the grass; `_grass` is where it is drawn).
var club_at := Vector3.ZERO
var pitch_at := Vector3.ZERO
var match_scene: StadiumMatch
## The guests on the club's roof, from the start of the run until it is well behind.
var party: ClubParty
## The last run (a check reads it): entry, stars, pay, secs.
var last := {}

var _rig := {}
var _rug: MeshInstance3D
var _at := Vector3.ZERO
var _yaw := 0.0
var _clock := 0.0
var _slow := 0.0
var _hook_t := 0.0
var _drop_t := 0.0
var _aim_t := 0.0
var _talk_t := 0.0
var _swing_t := 0.0
var _show_t := 0.0
var _show_from := Vector3.ZERO
var _dizzy := 0.0
var _scored := false
## Read the old run mark before Activity.start records the new one.
var _opening := false
## The goal was shown as a pixel scene, so the pitch starts at the cheering.
var _filmed := false
var _linger := 0.0
var _entry := Entry.STARTS
var _seen := {}
var _flag := ""
var _wc := {}


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.striker_flag)
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "StrikerLift"
	tag = JOB
	colour = COLOUR
	dark = Color("#1d2b24")
	hours = HOURS
	run_hours = HOURS
	first_call = randf_range(FIRST_CALL.x, FIRST_CALL.y)
	call_cool = CALL_COOL
	rescue_calls = RescueCalls.HOLD
	flown = true
	early_call = true
	log_on = bool(ctx.flags.striker_log)
	beer.off = bool(ctx.flags.autopilot)
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	heli = ctx.heli
	take_off = ctx.take_off
	sfx = ctx.sfx
	city_sounds = ctx.city_sounds
	return true


func setup_in(ctx: GameCtx) -> void:
	super(ctx)
	beer.locate(ctx.data, map, ctx.graph)


func setup(world: Node3D) -> void:
	super(world)
	club_at = Vector3(CLUB.x, _ground(CLUB) + CLUB_DECK, CLUB.y)
	var mid := StadiumMatch.CENTRE
	pitch_at = Vector3(mid.x, map.top_height(mid.x, mid.y, 1.2), mid.y)
	sling = Sling.new()
	sling.map = map
	world.add_child(sling)
	if city_sounds != null:
		city_sounds.add_crowd("striker_stands", "stands", Vector3(mid.x, _grass(), mid.y), func() -> bool: return match_scene != null)


## The test starts, a second into the drive.
func joined(ctx: GameCtx) -> void:
	if _flag in ["call", "fly", "carry", "beer", "pitch", "late", "hold", "dark", "gate", "film"]:
		var focus_at: Callable = ctx.focus_at
		get_tree().create_timer(1.0).timeout.connect(func() -> void: _test_start(focus_at))


func _test_start(focus_at: Callable) -> void:
	if _flag == "call":
		super.ring()
		return
	if _flag == "film":
		play_scenes(["oskar_pickup", "oskar_goal"], func() -> void: _log("the film is over"))
		return
	super.start()
	var at := club_at + Vector3(0, Sling.ROPE + Striker.TALL - 0.5, 0)
	if _flag == "fly":
		at += Vector3(-50.0, 0.0, -10.0)
	heli.place(at, -PI * 0.5, at.y - _ground(Vector2(at.x, at.z)))
	if _flag != "fly":
		_hook()
	if _flag == "beer":
		var along := CLUB.direction_to(Vector2(beer.at.x, beer.at.z) if beer.at.is_finite() else StadiumMatch.CENTRE)
		var over := at + Vector3(along.x, 0.0, along.y) * (CLUB_CLEAR + 8.0)
		heli.place(over, -PI * 0.5, over.y - _ground(Vector2(over.x, over.z)))
		sling.p = over - Vector3(0.0, Sling.ROPE, 0.0)
		_aim_t = TICK
	elif _flag in ["pitch", "late", "hold", "dark"]:
		var over := pitch_at + Vector3(-6.0, Heli.CRUISE, -4.0)
		heli.place(over, -PI * 0.5, over.y - pitch_at.y)
		sling.p = over - Vector3(0, Sling.ROPE, 0)
		if _flag == "late":
			sling.secs = KICKOFF - 3.0
	elif _flag == "gate":  # in from the city, over the police at the entrance
		var over := StadiumMatch.frame(_grass()) * Vector3(-79.0, Heli.CRUISE, -112.0)
		heli.place(over, -PI * 0.75, over.y - _ground(Vector2(over.x, over.z)))
		sling.p = over - Vector3(0, Sling.ROPE, 0)
	focus_at.call(heli.global_position)


# --- the questline and the calls ------------------------------------------------------------------

func story_def() -> Dictionary:
	return {"id": STORY, "pl": _w("name")[0], "en": _w("name")[1], "who": [HALINA, HALINA],
			"hello": ["", ""], "closed": _w("closed"), "blurb": _w("blurb"), "at": Vector2.INF, "map_at": CLUB, "colour": colour, "hours": hours,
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


## The words of tag `t` (dialogue.json group `striker_lift`), kept once read; `args` fill its {0}, {1}...
func _w(t: String, args: Array = []) -> Array:
	if not _wc.has(t):
		var l: Array = dialogue.line("striker_lift", t, true) if dialogue != null else []
		_wc[t] = [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]
	var out: Array = _wc[t]
	return out if args.is_empty() else [str(out[0]).format(args), str(out[1]).format(args)]


func _oskar() -> String:
	return _w("oskar")[0]


func _call_card() -> Dictionary:
	return {"who": HALINA, "about": _w("call")}


func _reward() -> Array:
	return up_to(PAY.max() + CAREFUL_PAY)


func _offer_card() -> Dictionary:
	return {"title": _w("offer_title"), "body": _w("offer_body"), "face": HALINA}


func _quit_words() -> Array:
	return _w("quit")


## Oskar hangs on the rope: the vehicle button may not land (activities.gd `load_words`).
func load_words() -> Array:
	return _w("no_landing") if phase == Phase.RUN and stage == Stage.CARRY else []


func needs_heli() -> bool:
	return phase == Phase.RUN and stage == Stage.FLY


func target_colour() -> Color:
	if beer.active():
		return StrikerBeer.TINT
	return COLOUR if stage == Stage.CARRY else PICK_COLOUR


func target_label(metres: int) -> String:
	return "%s · %d m" % [_w("beer_place")[0], metres] if beer.active() else super(metres)


## No stop assist: the rings are for the helicopter.
func stop_spot() -> Vector3:
	return Vector3.INF


## How he gets into the match, `secs` after the hook.
static func entry(secs: float) -> Entry:
	return Entry.STARTS if secs <= KICKOFF else (Entry.BENCH if secs <= KICKOFF + BENCH else Entry.STOPPAGE)


## [złoty, respect, stars] for a flight.
static func pay(churn: float, secs: float) -> Array:
	var e := entry(secs)
	var careful := churn < Sling.CAREFUL
	return [PAY[e] + (CAREFUL_PAY if careful else 0), RESPECT, Sling.stars(careful, e == Entry.STARTS)]


## The clock on the screen `secs` after the hook: down to the kick-off, then the match's minute (one a second,
## the 90th and its stoppage time at the end).
static func clock_text(secs: float) -> String:
	var left := ceili(KICKOFF - secs)
	if left > 0:
		return "%d:%02d" % [left / 60, left % 60]
	var minute := int(secs - KICKOFF) + 1
	return "%d'" % minute if minute <= 90 else "90+%d'" % (minute - 90)


func _grass() -> float:
	return _ground(StadiumMatch.CENTRE) + StadiumMatch.GRASS


## The ring he is flown to now.
func _ring_at() -> Vector3:
	return club_at if stage == Stage.FLY else pitch_at


## Near a ring lower, over the club closer too; over the show closest, between the ring and the goal.
func close_shot(focus: Vector3) -> Vector4:
	if stage in [Stage.SHOW, Stage.RESULT] and phase == Phase.RUN and bool(vehicle.call()[2]) and _flat(focus, pitch_at) < LINGER_R * 0.3:
		var at := pitch_at + Vector3(StadiumMatch.AXIS.x, 0, StadiumMatch.AXIS.y) * SHOW_ALONG
		return Vector4(at.x, focus.y - SHOW_DOWN, at.z, SHOW_NEAR)
	if not stage in [Stage.FLY, Stage.CARRY] or not bool(vehicle.call()[2]) or _flat(focus, _ring_at()) >= LOOK_NEAR:
		return Vector4(focus.x, focus.y, focus.z, 1.0)
	if stage == Stage.CARRY:
		return Vector4(focus.x, focus.y - LOOK_DOWN, focus.z, 1.0)
	var mid := focus.lerp(club_at, 0.55)
	return Vector4(mid.x, focus.y + CLUB_UP, mid.z, CLUB_NEAR)


func tilt() -> Vector3:
	if stage == Stage.NONE or phase == Phase.IDLE or not bool(vehicle.call()[2]):
		return Vector3.ZERO
	return Vector3(TILT, smoothstep(TILT_FAR, TILT_NEAR, _flat(vehicle.call()[0], _ring_at())), 0.0)


# --- the run --------------------------------------------------------------------------------------

func start() -> void:
	_opening = not _restoring and not cut_short()
	super.start()
	_opening = false


func _begin() -> void:
	_put_away()
	_rig = Striker.build()
	_beacon.get_parent().add_child(_rig["root"])
	_rug = MeshInstance3D.new()
	_rug.mesh = Striker.rug_mesh()
	_rug.material_override = Models.material()
	_beacon.get_parent().add_child(_rug)
	_rug.global_position = club_at
	party = ClubParty.new()
	_beacon.get_parent().add_child(party)
	party.global_position = Vector3(ClubParty.CENTRE.x, club_at.y, ClubParty.CENTRE.y)
	party.build(CLUB - ClubParty.CENTRE, PARTY_OFF, _lit())
	_at = club_at
	_yaw = CLUB_YAW
	stage = Stage.FLY
	last = {}
	_hook_t = 0.0
	sling.uncoach()
	_drop_t = 0.0
	_talk_t = 0.0
	_entry = Entry.STARTS
	_seen = {}
	_scored = false
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.recolour(PICK_COLOUR)
	set_target(CLUB, false, club_at, PICK_R)
	_target.y = club_at.y + 9.0  # the arrow stands over the sofa, not in the street under the tower
	if _opening:
		play_scenes(["oskar_intro"], _depart)
	else:
		_depart()


func _depart() -> void:
	if not bool(vehicle.call()[2]) and take_off.is_valid():
		take_off.call()
	_fly(0.0)
	_log("to the club")
	var t := _w("go")
	hud.toast(str(t[0]), str(t[1]))


## Every frame, whatever the phase: Oskar's pose, the rope, the show, and the last minute on the pitch.
func _tick(dt: float) -> void:
	if _rig.is_empty():
		return
	_clock += dt
	if stage == Stage.CARRY and phase == Phase.RUN:
		sling.fly(dt, heli, pitch_at, DROP_R)
		var near := Vector2(sling.p.x - pitch_at.x, sling.p.z - pitch_at.z).length() < DROP_R * 3.0
		_yaw = lerp_angle(_yaw, PITCH_YAW if near else heli.rotation.y + PI, 1.0 - exp(-1.2 * dt))
		var pose := sling.pose(Sling.anchor_of(heli), _yaw)
		_at = pose.origin
		# He comes down onto the grass as it is drawn, not into it.
		if near:
			pose.origin.y += (_grass() - pitch_at.y) * clampf(1.0 - (_at.y - pitch_at.y) / 3.0, 0.0, 1.0)
		_rig["root"].global_transform = pose
		Striker.lounge(_rig, _clock, clampf((sling.angle - 0.35) / (Sling.SWING_WILD - 0.35), 0.0, 1.0))
		if not cards_hold and not hud.card_is(self):
			beer.answer(self, false)
		if beer.active():
			beer.animate(self, dt)
	elif stage in [Stage.NONE, Stage.FLY]:
		_rig["root"].global_transform = Transform3D(Basis(Vector3.UP, _yaw), _at)
		Striker.lounge(_rig, _clock)
	else:
		_show(dt)
	if phase == Phase.IDLE:
		_linger -= dt
		if _linger <= 0.0 or _flat(vehicle.call()[0], _at) > LINGER_R:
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


## Paid already: the show and its card are not given up.
func _can_abort() -> bool:
	return stage != Stage.SHOW and super()


func _fly(dt: float) -> void:
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	var d := _flat(at, club_at)
	var hint := _w("hint_down" if d < 60.0 else "hint_club")
	var cue := []
	if not bool(v[2]):
		hint = _w("hint_heli")
		_hook_t = 0.0
		sling.uncoach()
	elif Sling.can_hook(d, at.y - club_at.y - Striker.TALL, heli.speed()):
		_hook_t += dt
		if _hook_t >= Sling.HOOK_HOLD:
			_hook()
			play_scenes(["oskar_pickup"], func() -> void: pass)
			return
	else:
		_hook_t = maxf(0.0, _hook_t - dt)
		if d < 70.0 and not _seen.has("hello"):
			_seen["hello"] = true
			_say(_oskar(), "hello")
	if bool(v[2]):
		sling.coach(dt, at, heli.vel, club_at + Vector3(0, Striker.TALL, 0))
		cue = sling.cue_words(dialogue)
		# The roof can be straight ahead while the helicopter is still below its deck.
		if d < LOOK_NEAR and at.y < club_at.y + Striker.TALL + 0.5:
			cue = _w("hint_up")
	flight_status(_w("title"), "", _metres(d), hint if cue.is_empty() else cue, _hook_t / Sling.HOOK_HOLD, PICK_COLOUR)


## The straps are on: straight up off the deck, and the clock runs. The helicopter is back at its cruise height
## by itself once the club is behind (`_carry`).
func _hook() -> void:
	heli.landing = false
	heli.alt_target = maxf(heli.alt_target, club_at.y - _ground(CLUB) + Sling.ROPE + Striker.TALL + 6.0)
	heli.sling = 1.0
	sling.hook(club_at, Striker.TALL)
	stage = Stage.CARRY
	party.wave()
	_talk_t = HOOKED_HINT
	_swing_t = HOOKED_HINT
	_beacon.pattern = Beacon.Pattern.SOLID
	_beacon.recolour(COLOUR)
	clear_target()
	_aim_t = AIM_AFTER
	flight_status(_w("carrying"), clock_text(0.0), _metres(_flat(heli.global_position, pitch_at)), _w("hint_pitch"), 1.0)
	Access.buzz(30, 0.4)
	_log("hooked on")


func _carry(dt: float) -> void:
	if _aim_t > 0.0:
		_aim_t -= dt
		if _aim_t <= 0.0:
			_aim_pitch()
	var d := _flat(heli.global_position, pitch_at)
	var from_club := _flat(heli.global_position, club_at)
	if not _seen.has("clear") and from_club > CLUB_CLEAR:
		_seen["clear"] = true
		heli.alt_target = Heli.CRUISE
	if party != null and from_club > MATCH_R:
		party.queue_free()
		party = null
	if match_scene == null and d < MATCH_R:
		_kick_up()
	if sling.stands_on(pitch_at, DROP_R) and not _flag in ["hold", "dark"]:
		_drop_t += dt
		if _drop_t >= DROP_HOLD:
			_set_down()
			return
	else:
		_drop_t = 0.0
	if _seen.has("clear") and _aim_t <= 0.0 and pixel_scenes == null:
		beer.poll(self, dt, d)
	var now := entry(sling.secs)
	if now != _entry:
		_entry = now
		_sound("whistle", 6.0)
		_say(HALINA, "late" if now == Entry.BENCH else "stoppage")
		_log("%s now" % Entry.keys()[now])
		if match_scene != null:
			match_scene.act = StadiumMatch.Act.PLAY
	hud.tick_clock(KICKOFF - sling.secs)
	var hint := _w("hooked" if sling.secs < HOOKED_HINT else "hint_pitch")
	if sling.needs_reposition(pitch_at, DROP_R):
		hint = QuestBook.words("flight_clear_load")
	elif sling.lowering:
		hint = _w("hint_lower" if sling.too_high(Sling.anchor_of(heli), pitch_at) else "hint_hold")
	elif sling.swing == Sling.Swing.WILD:
		hint = _w("hint_swing")
	elif d < 90.0:
		hint = _w("hint_ring")
	if beer.active():
		hint = _w("beer_hover")
		d = _flat(heli.global_position, beer.at)
	var left := KICKOFF - sling.secs
	flight_status(_w("carrying"), clock_text(sling.secs), _metres(d), hint,
			clampf(left / KICKOFF, 0.0, 1.0) if left > 0.0 else clampf(1.0 + left / BENCH, 0.0, 1.0), TINTS[now])
	_chat(dt)


func _aim_pitch() -> void:
	_beacon.recolour(COLOUR)
	set_target(StadiumMatch.CENTRE, false, Vector3(pitch_at.x, _grass() + 0.05, pitch_at.z), DROP_R)


func _beer_seat() -> Vector3:
	return (_rig["root"] as Node3D).global_transform * StrikerBeer.SEAT_SIDE


## The stadium fills up.
func _kick_up() -> void:
	match_scene = StadiumMatch.new()
	match_scene.act = StadiumMatch.Act.WARM_UP if _entry == Entry.STARTS else StadiumMatch.Act.PLAY
	match_scene.ball_at = BALL_AT + Vector3(0, 0, 6.0)
	_beacon.get_parent().add_child(match_scene)
	match_scene.global_transform = StadiumMatch.frame(_grass())
	match_scene.lamps(_lit() and _flag != "dark")
	var police := MatchPolice.new()
	match_scene.add_child(police)
	var field := match_scene.global_transform
	police.build(func(p: Vector2) -> float:
		var at := field * Vector3(p.x, 0, p.y)
		return map.ground_height(at.x, at.z) - at.y, _lit())


func _lit() -> bool:
	return clock_node != null and clock_node.lit()


func _sound(n: String, louder := 0.0) -> void:
	if sfx != null:
		sfx.play(n, louder)


static func _metres(d: float) -> String:
	return "%d m" % roundi(d) if d < 1000.0 else "%.1f km" % (d / 1000.0)


## One short line each: at the lift, over the sights, and on a wild swing.
func _chat(dt: float) -> void:
	_swing_t -= dt
	_talk_t -= dt
	if sling.swing == Sling.Swing.WILD and _swing_t <= 0.0:
		_swing_t = SWING_GAP
		_say(_oskar(), "swing")
		return
	if sling.lowering:
		return
	for s: Array in SIGHTS:
		if not _seen.has(s[2]) and Vector2(_at.x, _at.z).distance_to(s[0]) < float(s[1]):
			_seen[s[2]] = true
			_say(_oskar(), s[2])
			return
	if _talk_t <= 0.0 and not _seen.has("hook"):
		_seen["hook"] = true
		_say(_oskar(), "hook")


## Every line hangs on the sofa: when it goes, what is still waiting to be said goes with it (cow_lift.gd).
func _say(who: String, t: String) -> void:
	if dialogue == null or _rig.is_empty():
		return
	dialogue.say(_rig["root"], who, "striker_lift_oskar" if who == _oskar() else "striker_lift_halina", t, 4.6, colour, 6.0, true)


## He is on the grass: the run is decided and paid here; the show and its card come after.
func _set_down() -> void:
	close_card()
	cards_hold = true
	beer.reset()
	stage = Stage.SHOW
	var churn := sling.churn
	var secs := sling.secs
	sling.release()
	heli.sling = 0.0
	clear_target()
	flight_status(_w("title"), "", "", _w("landed"))
	if match_scene == null:
		_kick_up()
	_at = Vector3(sling.p.x, _grass(), sling.p.z)
	var p := pay(churn, secs)
	last = {"entry": entry(secs), "stars": p[2], "pay": p[0], "secs": secs, "churn": churn}
	result = Result.GOLD if p[2] == 3 else Result.SILVER
	pay_and_bank(p[0], p[1], JOB)
	_show_t = 0.0
	_filmed = false
	_dizzy = 0.0 if churn < Sling.CAREFUL else 1.0
	_show_from = _rig["root"].global_transform * (Vector3(0.0, 0.0, 1.5) * Striker.SIZE)
	_show_from.y = _at.y
	match_scene.act = StadiumMatch.Act.WARM_UP
	_sound("whistle", 6.0)
	_log("set down: %s, churn %.1f, %.0f s, %d stars, pay %d" % [Entry.keys()[last["entry"]], churn, secs, p[2], p[0]])
	# Use the same settled entry for the film, pay and result card.
	var before := pixel_scenes
	play_scenes([GOAL_FILMS[last["entry"]]], func() -> void:
		if _filmed:
			_show_t = UP + DIZZY * _dizzy + DASH + SHOT
			_show(0.0))
	_filmed = pixel_scenes != before


## Up from the sofa (swaying if the flight was wild), a run to the ball, a shot, a goal, and everyone on him.
func _show(dt: float) -> void:
	_show_t += dt
	if not heli.landing:  # up and off him, whatever ▼ says: a low helicopter hides the goal
		heli.alt_target = maxf(heli.alt_target, Heli.CRUISE)
	_rig["root"].global_transform = Transform3D(Basis(Vector3.UP, _yaw), _at)
	_rig["ball"].visible = false
	var field := match_scene.global_transform
	var spot := field * BALL_AT
	var goal_yaw := atan2(StadiumMatch.AXIS.x, StadiumMatch.AXIS.y)
	var run_at := UP + DIZZY * _dizzy
	var kick := run_at + DASH
	if _show_t < run_at:
		Striker.stand(_rig, _show_from, _yaw, _clock, 0.0, 0.0, _dizzy)
	elif _show_t < kick:
		var k := (_show_t - run_at) / DASH
		var d := spot - _show_from
		Striker.stand(_rig, _show_from.lerp(spot - d.normalized() * 1.2, k), atan2(d.x, d.z), _clock, 1.0)
	else:
		Striker.stand(_rig, spot, goal_yaw, _clock, 0.0, smoothstep(kick + SHOT * 0.7, kick + SHOT, _show_t))
	var fly := clampf((_show_t - kick) / SHOT, 0.0, 1.0)
	match_scene.ball_at = (match_scene.ball_at.lerp(BALL_AT, 1.0 - exp(-6.0 * dt)) if fly <= 0.0
			else BALL_AT.lerp(TOP_CORNER, fly) + Vector3(0, 7.0 * fly * (1.0 - fly), 0))
	if _show_t >= kick + SHOT and not _scored:
		_scored = true
		match_scene.hero = BALL_AT
		match_scene.clear_of = Vector3.INF
		match_scene.act = StadiumMatch.Act.GOAL
		match_scene.joy = 1.0
		match_scene.score(1)
		_sound("crowd_cheer", 2.0)
		Access.buzz(60, 0.6)
	if stage == Stage.SHOW and phase == Phase.RUN and _show_t >= kick + SHOT + PARTY:
		_card()


func _card() -> void:
	stage = Stage.RESULT
	var e: int = last["entry"]
	var title := _w("done_%d_title" % e)
	var body := _w("done_%d_body" % e)
	var tally := _w("tally", ["★" if e == Entry.STARTS else "☆", "★" if float(last["churn"]) < Sling.CAREFUL else "☆"])
	var paid := _w("paid", [last["pay"], RESPECT])
	var stars := Sling.star_text(last["stars"])
	show_card(["%s %s" % [title[0], stars], "%s %s" % [title[1], stars]],
			["%s\n%s\n%s" % [body[0], tally[0], paid[0]], "%s\n%s\n%s" % [body[1], tally[1], paid[1]]], PackedStringArray(["GOOOL!|GOAL!"]))


func _card_pressed(index: int) -> void:
	if stage == Stage.CARRY:
		beer.answer(self, index == 0)
	if stage == Stage.RESULT:
		finish()


func _card_expired() -> void:
	if stage == Stage.CARRY:
		beer.answer(self, false)
	else:
		super()


## The match goes on for a while after a delivery; any other end takes it all away.
func _ended() -> void:
	if stage == Stage.CARRY:
		heli.sling = 0.0
		sling.release()
	if stage in [Stage.SHOW, Stage.RESULT]:
		_linger = LINGER
	else:
		_put_away()


func _put_away() -> void:
	beer.reset()
	cards_hold = true
	if not _rig.is_empty():
		_rig["root"].queue_free()
		_rig = {}
	if _rug != null:
		_rug.queue_free()
		_rug = null
	if party != null:
		party.queue_free()
		party = null
	if match_scene != null:
		match_scene.queue_free()
		match_scene = null
	stage = Stage.NONE
