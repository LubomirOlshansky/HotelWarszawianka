extends "res://scripts/activity.gd"
## "Boars to the zoo": the timed round-up north of the Palace (F 2026-12-26, "how many boars you pick up against the
## clock", then "add it as a mission"; docs/plans/2026-12-26-boar-roundup.md).
##
## An activity of the kit that starts from its circle in the street, where the zoo's trailer stands (nobody phones), from
## the maps and QUESTS; DEV's DZIKI and --boar-rush= start it too. The zoo hooks its open trailer (boar_trailer.gd) on the
## player's own car (F 2026-12-26: "not a truck"), boars do Warsaw things on and around the square (boar_herd.gd, data/boar_rush.json), and the clock (the data's `seconds`) runs
## from the player's first touch of the gas, the wheel or the horn. A boar nearer than CATCH to the car or the
## trailer leaps in by itself, over the roof if need be; the horn, which stands where the nitro does and only here, calls those who hear it. Groups caught come back once the
## car is away, and past the back's eight places the boars stand on one another: the pile is the score. Then the result
## with AGAIN, as often as the player likes.
##
## Between the groups stand jokes with people in them (boar_gags.gd). Too hard a turn throws a few boars off (`_tumble_out`);
## they run after the trailer and are caught again once it is slow, so nobody has to drive back for them.
##
## The way home (boar_lift.gd, F 2026-12-27): the first load of FLY_LEAST or more flies to Ogród Saski by itself, later the
## card at the gong offers it beside AGAIN. The round-up is paid and recorded at the gong, the flight has its own bonus.
##
## It owns the rules: the clock, what is caught, when the horn may sound, the pay and the record, `wallet.keep.boar_rush`:
## {"n": the most in one try, "s": the quickest full trailer or 0, "runs", "flown"}. With the trailer on every car
## drives alike (TOW_TOP), so no garage buys a record. However it ends, the car stands without it where it was hooked on.

const DialogueTable := preload("res://scripts/dialogue.gd")
const Models := preload("res://scripts/models.gd")
const Gags := preload("res://scripts/boar_gags.gd")
const Trailer := preload("res://scripts/boar_trailer.gd")
const Herd := preload("res://scripts/boar_herd.gd")
const Lift := preload("res://scripts/boar_lift.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Lang := preload("res://scripts/lang.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const Wallet := preload("res://scripts/wallet.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const First10 := preload("res://scripts/first10.gd")

const PLACE := "res://data/boar_rush.json"
const WORDS := "boar_rush"
## On while a run has the only boars in town: dziki.gd's families stay away.
const GROUP := &"boar_rush"
## The public circle, map mark and QUESTS row shipped in build 26.
const FOR_ALL := true
const KEEP := "boar_rush"
const PILL := "boar_rush"
## Its start circle (start_circle.gd): how far off the parked trailer is drawn (m), how often it looks (s).
const SPOT_SEEN := 150.0
const SPOT_POLL := 0.25
const GOLD := Color("#ffd23f")
const BOAR := Color("#c9a26b")
const DARK := Color("#2b1d12")

## A joke between the groups is heard this near (m), OLÉ! is written up only when it is well in sight, and rests so long (s).
const GAG_M := 34.0
const OLE_M := 20.0
const OLE_REST := 9.0
## The most any car drives with the trailer (m/s).
const TOW_TOP := 18.0
## A turn harder than this (m/s² sideways, evened out over HARD_S) for TIP_S throws a boar off, then another every NEXT_S, at
## most SPILL in one turn. The next can only begin SPILL_REST after the last one fell and once it was below EASY (F 2026-12-26: "turn hard and a few tumble out").
const HARD := 12.0
const EASY := 8.0
const HARD_S := 0.12
const TIP_S := 0.25
const NEXT_S := 0.22
const SPILL := 3
const SPILL_REST := 1.6
## The words come so long after the first one (s), when it no longer tumbles right under them.
const SPILL_WORDS := 1.1
## A boar this near (m) leaps, on the car's level (m) and with no wall between.
const CATCH := 6.0
const LEVEL := 2.5
## Who hears the horn (m), and how long it rests (s).
const HORN_M := 18.0
const HORN_REST := 2.0
## So many landing within so many seconds is worth a shout.
const COMBO := 3
const COMBO_S := 2.2
const BANNER_S := 0.9
## The car stands so long over the last landing before the card (s).
const LAST_S := 1.2
## How hard one boar's landing pushes the trailer down (m/s), and the car's tail with it (radians): grown, young.
const BUMP: Array[float] = [1.5, 0.8]
const SQUAT: Array[float] = [0.03, 0.015]
## The arrow goes this near a group (m).
const ARROW_M := 24.0
## Switch groups only after losing this much ground and passing a clearly nearer group.
const AIM_LOST_M := 30.0
const AIM_MARGIN_M := 20.0
## The rave is heard so near (m).
const MUSIC_M := 60.0
## The view from above, as a share of the player's own: before the start, on the way (the boars are small), over the
## load. Who drives behind the car or inside it keeps that view up to the gong.
const VIEW_READY := 0.62
const VIEW_GO := 0.76
const VIEW_RESULT := 0.62
## In the air, a share of the helicopter's own: as it comes for them, on the way, and on the lawn, which is watched so long (s).
const VIEW_HOOK := 0.42
const VIEW_FLY := 0.42
const VIEW_DOWN := 0.4
const VIEW_LAWN := 0.24
## So far from the ring the people on the lawn are put there (m), out of the picture yet.
const WATCH_FROM := 170.0
## How far the lawn moves aside for the card (m).
const CARD_M := 13.0
## Nobody strolls so near the ring (m): that lawn is for those who run from the boars.
const LAWN_FREE := 17.0
const LAWN_S := 8.6
const BAIL_S := 2.2
## No flight for fewer than this.
const FLY_LEAST := 3
## Near the ring the camera looks further down (degrees), from TILT_FAR to TILT_NEAR (m): seen flat, the load on its long
## rope stands over a ring that is still 60 m ahead. On the lawn it comes back up in TILT_BACK (s).
const TILT := 60.0
const TILT_FAR := 170.0
const TILT_NEAR := 80.0
const TILT_BACK := 1.4

enum Stage { NONE, READY, GO, LAST, FLY, LAWN, RESULT }

var stage := Stage.NONE
var herd: Herd
var seconds := 60.0
var left := 0.0
## (from, to) -> bool: nothing solid between.
var clear: Callable = _clear
## --boar-rush=bot: the test's driver holds the wheel and the horn.
var bot := false

var _flag := ""
var _place := {}
var _sfx: Node
var _traffic: Node3D
var _police: Node
var _place_car: Callable
var _free_spot: Callable
var _trailer: Trailer
var _heli: Node3D
var _take_off: Callable
var _step_down: Callable
var _walkers: Node3D
var _fcam: FollowCamera
## (Vector3) -> bool: on screen.
var _seen: Callable
var _lift: Lift
var _quit_aloft := false
var _caught := 0
## First10 banks the opening handoff with this run’s result.
var opening_banked: Callable
var _opening_refused: Callable
var _aim_group := -1
var _aim_best := INF
## The card at the gong, kept for after the flight ({"head", "body", "zl"}), empty once it has been shown.
var _told := {}
var _last_catch := {}
## FLY THEM is on the card.
var _asks := false
var _lawn_t := 0.0
## The people on the lawn are there.
var _watched := false
var _gags: Gags
## Seconds until OLÉ! may stand on the screen again.
var _ole := 0.0
var _was := {}
## The push to the side now (m/s², above 0: to the trailer's right), how long it has been hard, how many it has cost.
var _push := 0.0
var _tip := 0.0
var _spilt := 0
var _spill_rest := 0.0
var _words_in := 0.0
var _vel_was := Vector3.ZERO
var _horn := 0.0
var _landed: Array[float] = []
var _banner_t := 0.0
var _bail_t := 0.0
var _last_t := 0.0
var _beat := 0
var _bot_way := 0
var _shown := false
## The view the player drove with, where it turns over the load (degrees), how far it has (0 to 1).
var _yaw := 0.0
var _side := 0.0
var _turned := 0.0
var _mark_name := ""
var _parked: Node3D
var _spot_poll := 0.0


func install(ctx: GameCtx) -> bool:
	_flag = ctx.flags.boar_rush_flag
	if _flag == "0":
		return false
	super(ctx)
	name = "BoarRush"
	tag = "boar_rush"
	colour = BOAR
	dark = DARK
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	call_cool = 0.0
	arrive = CATCH
	car = ctx.car
	vehicle = ctx.vehicle
	dialogue = ctx.dialogue
	_sfx = ctx.sfx
	_traffic = ctx.traffic
	_police = ctx.police
	_place_car = ctx.place_car
	_free_spot = ctx.free_spot
	_heli = ctx.heli
	_take_off = ctx.take_off
	_step_down = ctx.step_down
	_walkers = ctx.walkers
	_fcam = ctx.fcam
	_seen = ctx.seen
	log_on = _flag != ""
	bot = _flag == "bot"
	_place = JSON.parse_string(FileAccess.get_file_as_string(PLACE))
	seconds = float(_place["seconds"])
	return true


func setup(world: Node3D) -> void:
	super(world)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == tag:
				ask_in.call_deferred())
	hud.context_pressed.connect(func(who: String) -> void:
		if who == PILL and phase == Phase.IDLE and _parked != null:
			hud.hide_pill()
			# The button is up to SPOT_POLL old: a helicopter that took off since then can't board.
			var v: Array = vehicle.call()
			var at := _start_at()
			var p := Vector2(v[0].x, v[0].z)
			if not bool(v[2]) and p.distance_to(at) <= StartCircle.R and absf(float(v[1])) < StartCircle.STANDS \
					and _open() and not starts.elsewhere(at, p, tag) and str(start_blocker.call()) == "":
				starts.rest(at)
				enter_circle(at, false))


func joined(_ctx: GameCtx) -> void:
	_show_mark(_open())
	if _flag in ["go", "bot", "lift"]:
		get_tree().create_timer(1.5).timeout.connect(ask_in)
	elif _flag == "spot":
		get_tree().create_timer(1.5).timeout.connect(_put_car)


## The first hunt’s maximum including the zoo flight, using the same pay table and seats as the run.
func opening_pay() -> int:
	var pay: Dictionary = _place["pay"]
	var seats := Trailer.seats().size()
	return _catch_pay(seats, int(record()["n"]) == 0, true) + (seats * int(pay["flight"]) if _take_off.is_valid() else 0)


## A button already confirmed the hunt. Use the same start gate as the street entry.
func start_from_choice() -> bool:
	if phase != Phase.IDLE or str(start_blocker.call()) != "":
		return false
	intent = "handoff"
	return meet()


## Resume the offer if the app closed on the story’s result before its boar button was answered.
func offer_after_story(taken: Callable, refused: Callable) -> void:
	if phase != Phase.IDLE or str(start_blocker.call()) != "":
		return
	intent = "handoff"
	_offer()
	if phase == Phase.OFFER:
		before_accept = taken
		_opening_refused = refused


## A refusal or a normal timeout resolves the restored offer. Withdrawal leaves it pending.
func _refused(_timed_out: bool) -> void:
	if intent == "handoff" and _opening_refused.is_valid():
		_opening_refused.call()
		_opening_refused = Callable()


## DEV's button and the flag: it starts unless the player is busy.
func ask_in() -> void:
	if phase != Phase.IDLE:
		return
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		_toast("land_first")
		return
	var why: String = start_blocker.call()
	if why != "":
		_log("refused: %s" % why)
		if _flag != "":
			get_tree().create_timer(1.0).timeout.connect(ask_in)
		else:
			_toast("busy")
		return
	start()


# --- the circle in the street, the maps and QUESTS ---------------------------------------------------

func _start_at() -> Vector2:
	return Vector2(_place["start"][0], _place["start"][1])


func _open() -> bool:
	return _flag != "" or public_available(wallet, FOR_ALL)


## The first receipt may offer the round-up before Kebabulo's chapter is played.
static func public_available(record: Node, released: bool) -> bool:
	return released and record != null and First10.phone_available(record) and not First10.first_win_due(record)


func _show_mark(on: bool) -> void:
	_shown = on
	_mark_name = _pick("name")
	if hud.get("markers") != null:
		hud.markers.put_all(tag, [{"key": tag, "layer": MapMarkers.Layer.SERVICE, "at": _start_at(), "colour": BOAR,
				"shape": MapIcons.POI_SNOUT, "group": tag, "extra": {"name": _mark_name}}] if on else [])


func quest_entries() -> Array:
	_refresh_mark()  # the first receipt opens the map before the proximity poll runs again
	if not _shown:
		return []
	var w := _say("name")
	return [QuestLines.entry(tag, tag, QuestLines.Line.CAR, str(w[0]), str(w[1]), _start_at(), BOAR)]


func _refresh_mark() -> void:
	var on := _open()
	if on != _shown or (on and _pick("name") != _mark_name):
		_show_mark(on)


func _idle_tick(dt: float) -> void:
	_spot_poll -= dt
	if _spot_poll > 0.0 or not vehicle.is_valid():
		return
	_spot_poll = SPOT_POLL
	_refresh_mark()
	var v: Array = vehicle.call()
	var far := Vector2(v[0].x, v[0].z).distance_to(_start_at())
	_show_spot(_shown and not bool(v[2]) and far < SPOT_SEEN and not circle_hidden(_start_at()))
	circle_tick(_start_at() if _parked != null else Vector2.INF, PILL, _say("pill"))


## The zoo's trailer waiting beside the circle.
func _show_spot(on: bool) -> void:
	if on == (_parked != null):
		return
	if not on:
		_parked.queue_free()
		_parked = null
		_mark.visible = false
		return
	var at := _start_at()
	var d := (Vector2(_place["toward"][0], _place["toward"][1]) - at).normalized()
	set_mark(Vector3(at.x, _ground(at), at.y), StartCircle.R, BOAR)
	_parked = Trailer.new()
	_beacon.get_parent().add_child(_parked)
	var stand := at + Vector2(-d.y, d.x) * 4.6 - d * 2.0
	_parked.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(stand.x, _ground(stand), stand.y))


func _offer_card() -> Dictionary:
	var w := _say("name")
	var body := _say("offer").duplicate()
	var most := int(record()["n"])
	for i in 2:
		body[i] = str(body[i]) % int(seconds) + ("\n" + str(_say("best")[i]) % most if most > 0 else "")
	return {"title": [str(w[0]).to_upper(), str(w[1]).to_upper()], "body": body}


## The player's record: {"n", "s", "runs", "flown"}, zeros before the first try.
func record() -> Dictionary:
	var kept: Variant = wallet.keep.get(KEEP) if wallet != null else null
	var row: Dictionary = kept if kept is Dictionary else {}
	return {"n": int(row.get("n", 0)), "s": float(row.get("s", 0.0)), "runs": int(row.get("runs", 0)), "flown": bool(row.get("flown", false))}


func _say(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


func _toast(key: String) -> void:
	var w := _say(key)
	hud.toast(str(w[0]), str(w[1]))


func _pick(key: String) -> String:
	var w := _say(key)
	return Lang.pick(str(w[0]), str(w[1]))


## So many boars, in both languages: one, two to four, more, as Polish counts them.
static func boars_words(n: int) -> Array:
	var few := n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14]
	var w := DialogueTable.words(WORDS, "count_one" if n == 1 else ("count_few" if few else "count_more"))
	return [str(w[0]) % n, str(w[1]) % n]


# --- the run -----------------------------------------------------------------------------------

## What the boars do by the Palace and that they have to go: until one round-up is banked.
func _intro_film() -> String:
	return "boars_intro" if int(record()["runs"]) == 0 else ""


func _begin() -> void:
	_show_spot(false)
	_spot_poll = 0.0
	if hud.pill_shown(PILL):
		hud.hide_pill()
	if herd == null:
		herd = Herd.new()
		herd.name = "BoarHerd"
		_beacon.get_parent().add_child(herd)
		herd.setup(_place["groups"], Trailer.seats(), map.ground_height, map.drive_height)
		_gags = Gags.new()
		_gags.name = "BoarGags"
		_beacon.get_parent().add_child(_gags)
		_gags.setup(_place["groups"], map.ground_height)
		_gags.happened.connect(_on_gag)
		herd.landed.connect(_on_landed)
		herd.smashed.connect(func(at: Vector3) -> void:
			Access.buzz(60, 0.7)
			if _sfx != null:
				_sfx.play_at("smash_fence_wood", at, 2.0))
	add_to_group(GROUP)
	if _trailer == null:
		_trailer = Trailer.new()
		_beacon.get_parent().add_child(_trailer)
		_trailer.joined.connect(_on_joined)
	_trailer.visible = true
	car.tow_top = TOW_TOP
	if _police != null and "gentle" in _police:
		_was["gentle"] = _police.gentle
		_police.gentle = true
	if _police != null and "off_duty" in _police:
		_police.off_duty = true
	if _traffic != null and "police_target" in _traffic:
		_was["patrols"] = _traffic.police_target
		_traffic.police_target = 0
	hud.capture_nitro_taps = true
	_set_up()
	_trailer.join(car)


## A try from its beginning: the trailer empty at the start, everybody at their thing, the clock full and waiting.
func _set_up() -> void:
	_back_to_car()
	_gags.watch(Vector3.INF, map.ground_height)
	_watched = false
	stage = Stage.READY
	_aim_group = -1
	_aim_best = INF
	_caught = 0
	_told = {}
	_last_catch = {}
	left = seconds
	_horn = 0.0
	_landed.clear()
	_push = 0.0
	_tip = 0.0
	_spilt = 0
	_spill_rest = 0.0
	_words_in = 0.0
	_vel_was = Vector3.ZERO
	_banner_t = 0.0
	_bot_way = 0
	hud.hide_banner()
	hud.consume_nitro_taps()
	_put_car()
	herd.visible = true
	_gags.visible = true
	herd.reset()
	_aim()
	_show_status()
	if _flag == "lift":
		for i in herd.boars.size():
			herd.take(i)
		stage = Stage.GO
		left = 1.5


## The car at the round's place `from`, facing `toward`.
func _put_car(from := "start", toward := "toward") -> void:
	var at := Vector2(_place[from][0], _place[from][1])
	var d := Vector2(_place[toward][0], _place[toward][1]) - at
	var spot := Vector3(at.x, _ground(at), at.y)
	var yaw := atan2(-d.x, -d.y)
	if from == "exit" and _free_spot.is_valid():  # a lane the traffic drives: beside whoever stands there, not in them
		var free: Vector3 = _free_spot.call(spot, yaw)
		if free != Vector3.INF:
			spot = free
	_place_car.call(spot, yaw)
	car.reset_motion()
	if _trailer != null:
		_trailer.stand(car)


## Clunk: it is on.
func _on_joined() -> void:
	if car.has_method("squat"):
		car.squat(0.05)
	if _sfx != null:
		_sfx.play_at("thump_soft", _trailer.global_position, 3.0)
	Access.buzz(60, 0.6)


## The herd moves in every stage, under the card too: a full trailer nods to its radio.
func _tick(dt: float) -> void:
	if stage == Stage.NONE:
		return
	var aloft := _lift != null and _lift.leg != Lift.Leg.OFF
	if aloft:
		_lift.tick(dt)
	else:
		_trailer.tick(dt, car, car.vel, map.drive_height)
	herd.tick(dt, _trailer.global_transform, _lift.sling.v if aloft else car.vel)
	_ole -= dt
	_gags.tick(dt, herd.clock(), herd.performing(), [car.global_position, _trailer.global_position], car.vel)
	_music(dt)
	_horn = maxf(_horn - dt, 0.0)
	if _banner_t > 0.0:
		_banner_t -= dt
		if _banner_t <= 0.0:
			hud.hide_banner()
	var may := stage in [Stage.READY, Stage.GO]
	hud.set_horn(may, 1.0 - _horn / HORN_REST, may and _horn <= 0.0 and herd.hearing(car.global_position, HORN_M) > 0)


func _run_tick(dt: float) -> void:
	var taps: int = hud.consume_nitro_taps()
	match stage:
		Stage.READY:
			if taps > 0 and blow() or _touched():
				stage = Stage.GO
				race_committed.emit()
				_log("go")
		Stage.GO:
			if taps > 0:
				blow()
			left -= dt
			hud.tick_clock(left)
			_catch()
			_tumble_out(dt)
			herd.crash(car.global_position, car.vel)
			herd.crash(_trailer.global_position, car.vel)
			herd.refill(dt, car.global_position)
			_aim()
			_show_status()
			if herd.aboard() == herd.seats.size():
				_stop()
			elif left <= 0.0:
				left = 0.0
				_stop()
		Stage.LAST:
			# Whoever is in the air still counts.
			_turned = minf(_turned + dt / LAST_S, 1.0)
			_last_t = 0.0 if herd.leaping() else _last_t + dt
			if _last_t >= LAST_S:
				_caught = herd.aboard()
				_bank()
				if _can_fly() and not bool(record()["flown"]):
					_fly()
				else:
					_result()
		Stage.FLY:
			_fly_status(dt)
		Stage.LAWN:
			_lawn_t += dt
			if _lawn_t >= LAWN_S:
				_home()


func _can_fly() -> bool:
	return _caught >= FLY_LEAST and _take_off.is_valid()


## The zoo's helicopter comes for the trailer; the player has it as soon as it hangs.
func _fly() -> void:
	var at := Lift.room(_trailer, map)
	if not at.is_finite():
		_no_flight()
		return
	stage = Stage.FLY
	_lawn_t = 0.0
	_bail_t = 0.0
	hud.hide_banner()
	if _lift == null:
		_lift = Lift.new()
		_beacon.get_parent().add_child(_lift)
		_lift.hooked.connect(func() -> void:
			_shout(_pick("fly"))
			_banner_t = 1.8
			if _sfx != null:
				_sfx.play("boar_squeal")
			var to := _lift.ring
			set_target(Vector2(to.x, to.z), false, to, Lift.RING_R))
		_lift.left.connect(func(_at: Vector3) -> void:
			_bail_t = BAIL_S
			if _sfx != null:
				_sfx.play("boar_squeal"))
		_lift.down.connect(_on_lawn)
		_lift.stuck.connect(_no_flight)
	var p := Vector2(_place["park"][0], _place["park"][1])
	if _walkers != null and _walkers.has_method("reserve"):
		_walkers.reserve(KEEP, p, LAWN_FREE)
	_take_off.call()
	_trailer.global_position = at
	_lift.start(_heli, _trailer, herd, map, Vector3(p.x, _ground(p), p.y))
	_fly_status(0.0)
	_log("the helicopter comes for %d" % _caught)


func _fly_status(dt: float) -> void:
	if _lift.leg == Lift.Leg.COME or _heli.guide.is_valid():
		flight_status(_say("flight_title"), str(herd.aboard()), "", _say("hint_hook"))
		return
	var far := _lift.metres()
	_bail_t = maxf(0.0, _bail_t - dt)
	if far < WATCH_FROM and _watched == false:
		_watched = true
		_gags.watch(_lift.ring, map.ground_height)
	var key := "hint_wild" if _bail_t > 0.0 or _lift.shaking() else ("hint_lower" if _lift.too_high() else ("hint_ring" if far < 90.0 else "hint_fly"))
	var action := QuestBook.words("flight_clear_load") if _lift.sling.needs_reposition(_lift.ring, Lift.RING_R) else _say(key)
	flight_status(_say("flight_title"), str(herd.aboard()), "%d m" % roundi(far), action)


## On the grass: whoever strolls there makes room.
func _on_lawn() -> void:
	stage = Stage.LAWN
	_lawn_t = 0.0
	clear_target()
	flight_status(_say("flight_title"), str(herd.aboard()), "", _say("hint_lawn"))
	_shout(_pick("garden"))
	_banner_t = 2.6
	Access.buzz(60, 0.6)
	if _sfx != null:
		_sfx.play_at("thump_soft", _trailer.global_position, 3.0)
	if _walkers != null and _walkers.has_method("startle"):
		_walkers.startle(Vector2(_lift.ring.x, _lift.ring.z), 60.0, 5.0)
	if not _watched:
		_gags.watch(_lift.ring, map.ground_height)
	_gags.flee()
	_log("on the lawn: %d of %d, churn %.1f, %.0f s" % [herd.boars.filter(func(b: Herd.Boar) -> bool: return b.state == Herd.State.OUT).size(), _caught, _lift.sling.churn, _lift.sling.secs])


## The helicopter goes home, the player is in the car again.
func _back_to_car() -> void:
	if _lift != null and _lift.leg != Lift.Leg.OFF:
		_know_flight()
		if _walkers != null and _walkers.has_method("release"):
			_walkers.release(KEEP)
		_lift.stop()
		_step_down.call()


## From now on the card asks first, also when they left it in the air.
func _know_flight() -> void:
	var kept := record()
	if not bool(kept["flown"]):
		kept["flown"] = true
		wallet.keep_set(KEEP, kept)


## In the air the arrow and the ring lead to the garden.
func flies_to_target() -> bool:
	return stage == Stage.FLY


func load_words() -> Array:
	return _say("no_landing") if phase == Phase.RUN and stage in [Stage.FLY, Stage.LAWN, Stage.RESULT] and _lift != null and _lift.leg != Lift.Leg.OFF else []


## The player's first gas, brake or wheel (or horn).
func _touched() -> bool:
	return absf(car.throttle) > 0.05 or absf(car.steer) > 0.05 or car.target_dir != Vector3.ZERO or car.vel.length() > 1.0


func _catch() -> void:
	for i in herd.boars.size():
		for at: Vector3 in [car.global_position, _trailer.global_position]:
			var b := herd.boars[i]
			if b.loose() and Vector2(b.at.x - at.x, b.at.z - at.z).length() < CATCH and absf(b.at.y - at.y) < LEVEL \
					and bool(clear.call(at + Vector3.UP * 1.3, b.at + Vector3.UP * 1.1)):
				herd.take(i)


## Houses, walls and parked things stop a leap; the car itself doesn't.
func _clear(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1, [car.get_rid()])
	return get_tree().root.world_3d.direct_space_state.intersect_ray(q).is_empty() if car.get_world_3d() == null \
			else car.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The horn. False while it rests or the car may not drive.
func blow() -> bool:
	if not stage in [Stage.READY, Stage.GO] or _horn > 0.0:
		return false
	if _sfx != null:
		_sfx.play("truck_horn")
	_call_them()
	return true


## The player's own horn (B, L3) does the same; its sound is the car's.
func honk(_at: Vector3) -> void:
	if stage in [Stage.READY, Stage.GO] and _horn <= 0.0:
		stage = Stage.GO
		_call_them()


func _call_them() -> void:
	_horn = HORN_REST
	Access.buzz(40, 0.4)
	var raving := _dancing()
	var n := herd.summon(car.global_position, HORN_M)
	_log("horn: %d come" % n)
	if n > 0 and _sfx != null:
		_sfx.play_at("boar_squeal", car.global_position, 2.0)
	if raving > 0 and _dancing() == 0:
		_shout(_pick("drop"))


## How many dance at the coffee rave now.
func _dancing() -> int:
	var n := 0
	for b in herd.boars:
		n += int(b.state == Herd.State.ACT and b.trick in ["dj", "rave", "spin"])
	return n


## The rave's kick, heard from near while somebody dances to it.
func _music(_dt: float) -> void:
	var beat := int(herd.clock() * Herd.BEAT)
	if beat == _beat or _sfx == null:
		return
	_beat = beat
	if stage in [Stage.LAWN, Stage.RESULT] and _lift != null and _lift.leg == Lift.Leg.DOWN:
		_sfx.play_at("thump_soft", _trailer.global_position + Vector3.UP, 2.0)
		return
	for b in herd.boars:
		if b.trick == "dj" and b.state == Herd.State.ACT and b.at.distance_to(car.global_position) < MUSIC_M:
			_sfx.play_at("thump_soft", b.at + Vector3.UP, 2.0)


## Too hard a turn: the topmost ones on the outer side go over the edge, if there is room for them there.
func _tumble_out(dt: float) -> void:
	var right := _trailer.global_basis.orthonormalized().x
	# What rides along is thrown the other way.
	var now: float = -(car.vel - _vel_was).dot(right) / maxf(dt, 0.001)
	_vel_was = car.vel
	_push = lerpf(_push, clampf(now, -40.0, 40.0), 1.0 - exp(-dt / HARD_S))
	_spill_rest -= dt
	if _words_in > 0.0:
		_words_in -= dt
		if _words_in <= 0.0:
			_shout(_pick("overboard"))
	if absf(_push) < EASY and _spill_rest <= 0.0:
		_tip = 0.0
		_spilt = 0
	if absf(_push) < HARD or _spilt >= SPILL:
		return
	_tip += dt
	if _tip < TIP_S + NEXT_S * _spilt:
		return
	var way := signf(_push)
	var from := _trailer.global_position + Vector3.UP * 1.3
	if not bool(clear.call(from, from + right * way * 4.0 + car.vel * 0.4)) or not herd.spill(way, car.vel):
		return
	_spilt += 1
	_spill_rest = SPILL_REST
	if _spilt == 1:
		_words_in = SPILL_WORDS
	if _sfx != null:
		_sfx.play_at("boar_squeal", _trailer.global_position, 3.0)
	Access.buzz(60, 0.6)
	_log("overboard: %d left aboard, push %.1f" % [herd.aboard(), _push])


func _on_landed(count: int, kind: int) -> void:
	_trailer.bump(BUMP[kind])
	if car.has_method("squat"):
		car.squat(SQUAT[kind])
	if _sfx != null:
		_sfx.play_at("thump_soft", car.global_position)
		_sfx.play_at("boar_squeal" if kind == BoarModels.PIGLET else "boar_grunt", car.global_position, 3.0)
	hud.cue("checkpoint")
	Access.buzz(35, 0.5)
	var now := herd.clock()
	_landed.append(now)
	var together := _landed.filter(func(t: float) -> bool: return now - t < COMBO_S).size()
	if together >= COMBO:
		_shout(_pick("at_once") % together)
	else:
		var w := boars_words(count)
		_shout(Lang.pick(w[0], w[1]))
	_log("aboard: %d, %.1f s left" % [count, left])


## A joke between the groups comes to its point: heard near by, and the bull's is on the screen now and then.
func _on_gag(what: String, at: Vector3) -> void:
	var off := at.distance_to(car.global_position)
	if what != "film" and (off > GAG_M or not stage in [Stage.READY, Stage.GO]):
		return
	if _sfx != null:
		_sfx.play_at({"ole": "crowd_cheer", "flash": "phone_shutter", "flip": "boar_squeal", "film": "phone_shutter"}[what], at)
	if what == "ole" and off < OLE_M and _ole <= 0.0 and _banner_t <= 0.0:
		_ole = OLE_REST
		_shout(_pick("ole"))


func _shout(text: String) -> void:
	hud.show_banner(text, GOLD)
	_banner_t = BANNER_S


## The minimap shows all the groups. The arrow keeps one until it is caught or left behind.
func _aim() -> void:
	var points := PackedVector2Array()
	var colours := PackedColorArray()
	var nearest := Vector2.INF
	var nearest_d := INF
	var nearest_id := -1
	var locked := Vector2.INF
	var here := Vector2(car.global_position.x, car.global_position.z)
	for g: Array in herd.groups_left():
		var p := Vector2(g[0].x, g[0].z)
		var id: int = g[1]
		var d := p.distance_to(here)
		points.append(p)
		colours.append(GOLD if bool((_place["groups"][id] as Dictionary).get("gold", false)) else BOAR)
		if id == _aim_group:
			locked = p
		if d < nearest_d:
			nearest = p
			nearest_d = d
			nearest_id = id
	hud.set_quest_dots(points, colours)
	var locked_d := here.distance_to(locked)
	if not locked.is_finite() or (locked_d > _aim_best + AIM_LOST_M and locked_d > nearest_d + AIM_MARGIN_M):
		_aim_group = nearest_id
		_aim_best = nearest_d
		locked = nearest
	else:
		_aim_best = minf(_aim_best, locked_d)
	if not locked.is_finite():
		clear_target()
	else:
		set_target(locked)
		_beacon.visible = false  # the boars mark the place themselves


func _show_status() -> void:
	var key := "hint_go" if stage == Stage.READY else ("hint_horn" if _horn <= 0.0 and herd.hearing(car.global_position, HORN_M) > 0 else "hint_near")
	var most := int(record()["n"])
	status("%s %d%s" % [_pick("title"), herd.aboard(), " · ★ %d" % most if most > 0 else ""], "%d:%02d" % [ceili(left) / 60, ceili(left) % 60], "", _say(key), left / seconds,
			Color(0, 0, 0, 0) if left > 10.0 else Color("#ff5a4a"), "", {}, true)


func _stop() -> void:
	stage = Stage.LAST
	_side = _free_side()
	_turned = 0.0
	hide_status()
	clear_target()
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_last_t = 0.0
	if _sfx != null:
		_sfx.play("station_gong")
	Access.buzz(80, 0.7)
	if left > 0.0:
		_shout(_pick("full"))
	else:
		_shout(_pick("time"))


## The try counts from here: its pay and its record are in the wallet before anybody flies.
func _bank() -> void:
	var n := _caught
	var all := n == herd.seats.size()
	var had := record()
	var took := seconds - left
	var first: bool = had["n"] == 0
	var better: bool = n > had["n"] or all and (had["s"] == 0.0 or took < had["s"])
	# One line each for the head and the words: a taller card would stand over the tower, not beside it.
	var body := _say("all" if all else ("none" if n == 0 else ("some" if n < 12 else "many"))).duplicate()
	var head := _say("new_best" if better and not first else "name").duplicate()
	for i in 2:
		if all and "%s" in str(body[i]):
			body[i] = str(body[i]) % _tenths(took, i)
		if not first and not better:
			head[i] = str(_say("best_time")[i]) % _tenths(had["s"], i) if had["s"] > 0.0 else str(_say("best")[i]) % had["n"]
	var pay: Dictionary = _place["pay"]
	var zl := _catch_pay(n, first, better)
	# The record and the money in one save.
	wallet.hold_save()
	wallet.keep_set(KEEP, {"n": maxi(n, had["n"]), "s": (minf(took, had["s"]) if had["s"] > 0.0 else took) if all else had["s"], "runs": int(had["runs"]) + 1, "flown": had["flown"]})
	if zl > 0:
		pay_and_bank(zl, int(pay["respect"]), tag)
	if opening_banked.is_valid():
		opening_banked.call()
	wallet.release_save()
	_told = {"head": head, "body": body, "zl": zl}
	_last_catch = _told
	_log("result: %d of %d, %.1f s left, %d zl" % [n, herd.seats.size(), left, zl])


## The catch and record bonus, before any flight payout.
func _catch_pay(n: int, first: bool, better: bool) -> int:
	var pay: Dictionary = _place["pay"]
	return 0 if n == 0 else int(pay["boar"]) * n + (int(pay["first"]) if first else (int(pay["best"]) if better else 0))


## The card at the gong. With a load worth it the zoo's helicopter waits for a word.
func _result(offer_flight := true) -> void:
	var zl: int = _last_catch["zl"]
	_card(_last_catch["head"], _last_catch["body"], [[_say("pay"), "+" + Wallet.money(zl)]] if zl > 0 else [], offer_flight and _can_fly())


## A failed pickup returns to the already paid catch, with no flight button.
func _no_flight() -> void:
	_back_to_car()
	_result(false)


## The card on the lawn: who came along, and a bonus for each (half for those with an umbrella). After the first flight, which
## asked nobody, the round-up's own pay stands on it too.
func _home() -> void:
	var pay: Dictionary = _place["pay"]
	var gone := _lift.gone
	var zl := int(pay["flight"]) * (_caught - gone) + int(pay["umbrella"]) * gone
	wallet.hold_save()
	_know_flight()
	pay_and_bank(zl, int(pay["respect"]), tag, true, false)
	wallet.release_save()
	var lines := []
	if not _told.is_empty() and int(_told["zl"]) > 0:
		lines.append([_say("pay"), "+" + Wallet.money(int(_told["zl"]))])
	lines.append([_say("flight_pay"), "+" + Wallet.money(zl)])
	_log("home: %d by helicopter, %d by umbrella, %d zl" % [_caught - gone, gone, zl])
	_card(_told.get("head", _say("home_head")), _say("home_some" if gone > 0 else "home"), lines, false)


## `lines`: what was paid. `fly`: FLY THEM stands between AGAIN and OK.
func _card(head: Array, body: Array, lines: Array, fly: bool) -> void:
	stage = Stage.RESULT
	_told = {}
	_asks = fly
	hud.hide_banner()
	_banner_t = 0.0
	var title := boars_words(_caught)
	card_ticket = {"big": title, "lines": lines, "body": true}
	hud.cue("win" if _caught > 0 else "fail")
	var buttons := PackedStringArray(["%s|%s" % _say("again"), "OK"])
	if fly:
		buttons.insert(1, "%s|%s" % _say("fly_them"))
	show_side_card(head, body, buttons)


## 15,2 in Polish (`i` 0), 15.2 in English.
static func _tenths(t: float, i: int) -> String:
	return ("%.1f" % t).replace(".", ",") if i == 0 else "%.1f" % t


func _card_pressed(index: int) -> void:
	if index == 0:
		_set_up()
	elif _asks and index == 1:
		_fly()
	else:
		finish("done")


## A test run leaves by OK.
func _auto_button() -> int:
	return 2 if _asks else 1


## However it ends: the player's car without the trailer, in a lane of Świętokrzyska (the round's start stands among the
## Palace's wings, 155 m from a street), no horn, no dots, the city as it was.
func _ended() -> void:
	_opening_refused = Callable()
	if stage == Stage.NONE:
		return
	_quit_aloft = stage in [Stage.FLY, Stage.LAWN]
	_back_to_car()
	stage = Stage.NONE
	remove_from_group(GROUP)
	herd.visible = false
	_gags.visible = false
	hud.hide_banner()
	hud.set_horn(false, 1.0, false)
	hud.capture_nitro_taps = false
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	if _was.has("gentle"):
		_police.gentle = _was["gentle"]
	if _police != null and "off_duty" in _police:
		_police.off_duty = false
	if _was.has("patrols"):
		_traffic.police_target = _was["patrols"]
	_was.clear()
	car.tow_top = 0.0
	_trailer.visible = false
	_put_car("exit", "exit_toward")


# --- what the director and main.gd ask ---------------------------------------------------------

func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN:
		return
	if stage in [Stage.LAST, Stage.FLY, Stage.LAWN, Stage.RESULT]:
		c.target_dir = Vector3.ZERO
		c.steer = 0.0
		c.throttle = 0.0
		c.nitro_on = false
		c.braking = true
		c.parked = true
	elif bot:
		_hold_wheel(c)


## The player drives in a street-level view (behind the car, inside), which the round-up leaves alone.
func _street_view() -> bool:
	return stage in [Stage.READY, Stage.GO] and _fcam != null and _fcam.eyed()


## Closer before the start and over the load, which stands left of the card.
func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN:
		return super(focus)
	if _lift != null and _lift.leg != Lift.Leg.OFF:
		return _air_shot(focus)
	if _street_view():
		return super(focus)
	if stage in [Stage.LAST, Stage.RESULT]:
		focus = focus.lerp(_trailer.global_position, smoothstep(0.0, 1.0, _turned))
	return Vector4(focus.x, focus.y, focus.z, VIEW_READY if stage == Stage.READY else (VIEW_RESULT if stage in [Stage.LAST, Stage.RESULT] else VIEW_GO))


## In the air: on the tower while the rope comes, then on it and the helicopter, then on the lawn. main.gd aims
## lower than what it is given, by the helicopter's height, so that comes back on.
func _air_shot(focus: Vector3) -> Vector4:
	var up: float = _heli.above_ground * FollowCamera.heli_aim_share(_heli.above_ground)
	var at := _trailer.global_position
	match _lift.leg:
		Lift.Leg.COME:
			return Vector4(at.x, at.y + 7.0 + up, at.z, VIEW_HOOK)
		Lift.Leg.DOWN:
			if stage == Stage.RESULT:
				# The card stands in the middle: the lawn goes left of it.
				at += Vector3(cos(_heli.rotation.y), 0, -sin(_heli.rotation.y)) * CARD_M
			return Vector4(at.x, at.y + (3.0 if stage == Stage.FLY else -1.5) + up, at.z, VIEW_DOWN if stage == Stage.FLY else VIEW_LAWN)
	var low := smoothstep(0.0, 1.0, 1.0 - clampf(_lift.metres() / 60.0, 0.0, 1.0))
	return Vector4(focus.x, lerpf(focus.y - 9.0, at.y - 5.0, low) + up, focus.z, lerpf(VIEW_FLY, 0.46, low))


func tilt() -> Vector3:
	if phase != Phase.RUN or _lift == null or not _lift.leg in [Lift.Leg.FLY, Lift.Leg.DOWN]:
		return Vector3.ZERO
	var share := smoothstep(TILT_FAR, TILT_NEAR, _lift.metres())
	return Vector3(TILT, share * (1.0 - smoothstep(0.0, TILT_BACK, _lawn_t)) if _lift.leg == Lift.Leg.DOWN else share, 0.0)


## Over the load the view turns to the tower's side, where it is tallest; seen from above it stays.
func turn_view(yaw: float, from_above := false) -> float:
	if _lift != null and _lift.leg == Lift.Leg.COME and not from_above:
		return rad_to_deg(_side)  # the camera's own ease takes it from there behind the helicopter
	if phase != Phase.RUN or not stage in [Stage.LAST, Stage.RESULT] or from_above or _lift != null and _lift.leg != Lift.Leg.OFF:
		_yaw = yaw
		return yaw
	return rad_to_deg(lerp_angle(deg_to_rad(_yaw), _side, smoothstep(0.0, 1.0, _turned)))


## The side of the trailer from which no house stands before it, the nearer turn first; the player's own view if none.
func _free_side() -> float:
	var at: Vector3 = _trailer.global_position + Vector3.UP * 3.0
	for turn: float in [PI * 0.5, -PI * 0.5, PI * 0.3, -PI * 0.3, PI * 0.7, -PI * 0.7]:
		var a: float = _trailer.global_rotation.y + turn
		if bool(clear.call(at, at + Vector3(sin(a), 0.9, cos(a)) * 80.0)):
			return a
	return deg_to_rad(_yaw)


## Near a group the arrow would lie over it. Behind the car a near group can be out of the picture: it stays then.
func target_arrow() -> bool:
	return has_target() and (_target.distance_to(car.global_position) > ARROW_M
			or _street_view() and _seen.is_valid() and not bool(_seen.call(_target)))


## A group can already be behind the driver when the car is only a few metres away.
func target_arrow_min_distance() -> int:
	return 0


func target_by_road() -> bool:
	return stage != Stage.READY and stage != Stage.GO


func target_source() -> String:
	return "race"


## Nothing to stop in: the catch is made on the move.
func stop_spot() -> Vector3:
	return Vector3.INF


func quest_name() -> Array:
	return _say("name") if phase == Phase.RUN else []


func grounded() -> Array:
	return _say("no_heli") if phase in [Phase.OFFER, Phase.RUN] else []


## The tow brings the car to its start; the clock goes on.
func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if stage in [Stage.READY, Stage.GO]:
		_put_car()
	return true


func _quit_words() -> Array:
	return _say("quit_flight") if _quit_aloft else _say("quit")


## --boar-rush=bot: the wheel, the gas and the horn as a player would hold them, along the data's `bot` way
## ([x, z, km/h]; a fourth value: the horn there).
func _hold_wheel(c: Node) -> void:
	var way: Array = _place["bot"]
	var p := Vector2(c.global_position.x, c.global_position.z)
	c.target_dir = Vector3.ZERO
	if _bot_way >= way.size() or not _trailer.hooked():
		c.steer = 0.0
		c.throttle = 0.0
		c.braking = c.vel.length() > 0.5
		return
	var w: Array = way[_bot_way]
	var to := Vector2(w[0], w[1]) - p
	if to.length() < 4.0:
		if w.size() > 3:
			blow()
		_bot_way += 1
	var v := Vector2(c.vel.x, c.vel.z)
	var ahead := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
	c.steer = clampf(-ahead.angle_to(to) * 2.2, -1.0, 1.0)
	var most := float(w[2]) / 3.6
	c.throttle = clampf((most - v.length()) * 0.8, 0.0, 1.0)
	c.braking = v.length() > most + 1.5 and v.dot(ahead) > 0.0
