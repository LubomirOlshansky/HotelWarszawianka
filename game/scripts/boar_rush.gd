extends "res://scripts/activity.gd"
## The timed boar round-up north of the Palace, part 1, "Is it fun?" (F 2026-12-26, "how many boars you pick up
## against the clock"; docs/plans/2026-12-26-boar-roundup.md). For our own tests alone: DEV's DZIKI and --boar-rush=.
##
## An activity of the kit with no call and no pay: the zoo lends its open truck (boar_truck.gd), eight boars do Warsaw
## things on the square (boar_herd.gd, data/boar_rush.json), and the clock (the data's `seconds`) runs from the player's first touch of the
## gas, the wheel or the horn. A boar nearer than CATCH leaps into the back by itself; the horn, which stands where the nitro
## does and only in this truck, calls those who hear it. Then the result with AGAIN, as often as the player likes.
##
## It owns the rules: the clock, what is caught, when the horn may sound. The truck is never saved, and however it ends
## the player's own car stands where the truck was handed over.

const DialogueTable := preload("res://scripts/dialogue.gd")
const Models := preload("res://scripts/models.gd")
const Truck := preload("res://scripts/boar_truck.gd")
const Herd := preload("res://scripts/boar_herd.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Lang := preload("res://scripts/lang.gd")

const PLACE := "res://data/boar_rush.json"
const WORDS := "boar_rush"
## On while a run has the only boars in town: dziki.gd's families stay away.
const GROUP := &"boar_rush"
const GOLD := Color("#ffd23f")
const BOAR := Color("#c9a26b")
const DARK := Color("#2b1d12")

## A boar this near (m) leaps, on the truck's level (m) and with no wall between.
const CATCH := 6.0
const LEVEL := 2.5
## Who hears the horn (m), and how long it rests (s).
const HORN_M := 18.0
const HORN_REST := 4.0
## So many landing within so many seconds is worth a shout.
const COMBO := 3
const COMBO_S := 2.2
const BANNER_S := 0.9
## The truck stands so long over the last landing before the card (s).
const LAST_S := 1.2
## How hard one boar's landing pushes the back down (radians): grown, young.
const SQUAT: Array[float] = [0.075, 0.035]
## The arrow goes this near a group (m).
const ARROW_M := 24.0
## The rave is heard so near (m).
const MUSIC_M := 60.0
## The view, as a share of the player's own: before the start, on the way (the boars are small), over the load.
const VIEW_READY := 0.62
const VIEW_GO := 0.76
const VIEW_RESULT := 0.62

enum Stage { NONE, READY, GO, LAST, RESULT }

var stage := Stage.NONE
var herd: Herd
var seconds := 30.0
var left := 0.0
## The most caught in one try since the game was opened.
var best := 0
## ... and the quickest full truck (s).
var best_s := INF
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
var _own := ""
var _was := {}
var _horn := 0.0
var _landed: Array[float] = []
var _banner_t := 0.0
var _last_t := 0.0
var _beat := 0
var _bot_way := 0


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
	log_on = _flag != ""
	bot = _flag == "bot"
	_place = JSON.parse_string(FileAccess.get_file_as_string(PLACE))
	seconds = float(_place["seconds"])
	Models.lent_bodies["player_" + Truck.MODEL] = Truck.meshes
	return true


func setup(world: Node3D) -> void:
	super(world)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == tag:
				ask_in.call_deferred())


func joined(_ctx: GameCtx) -> void:
	if _flag in ["go", "bot"]:
		get_tree().create_timer(1.5).timeout.connect(ask_in)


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


## No call: it starts from the DEV page and the flag.
func _idle_tick(_dt: float) -> void:
	pass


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

func _begin() -> void:
	if herd == null:
		herd = Herd.new()
		herd.name = "BoarHerd"
		_beacon.get_parent().add_child(herd)
		herd.setup(_place["groups"], Truck.SEATS, map.ground_height, map.drive_height)
		herd.landed.connect(_on_landed)
	add_to_group(GROUP)
	_own = car.model
	car.set_model(Truck.MODEL)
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


## A try from its beginning: the truck empty at the start, everybody at their thing, the clock full and waiting.
func _set_up() -> void:
	stage = Stage.READY
	left = seconds
	_horn = 0.0
	_landed.clear()
	_banner_t = 0.0
	_bot_way = 0
	hud.hide_banner()
	hud.consume_nitro_taps()
	_put_car()
	herd.visible = true
	herd.reset()
	_aim()
	_show_status()


func _put_car() -> void:
	var at := Vector2(_place["start"][0], _place["start"][1])
	var d := Vector2(_place["toward"][0], _place["toward"][1]) - at
	_place_car.call(Vector3(at.x, _ground(at), at.y), atan2(-d.x, -d.y))
	car.reset_motion()


## The truck's body as it is drawn: the boars in the back lean and dip with it.
func _truck_now() -> Transform3D:
	var n: Node3D = car.inside() if car.has_method("inside") and car.inside() != null else car
	return n.get_global_transform_interpolated() if n.is_inside_tree() else n.transform


## The herd moves in every stage, under the card too: a full truck nods to its radio.
func _tick(dt: float) -> void:
	if stage == Stage.NONE:
		return
	herd.tick(dt, _truck_now(), car.vel)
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
			_aim()
			_show_status()
			if herd.aboard() == herd.boars.size():
				_stop()
			elif left <= 0.0:
				left = 0.0
				_stop()
		Stage.LAST:
			# Whoever is in the air still counts.
			_last_t = 0.0 if herd.leaping() else _last_t + dt
			if _last_t >= LAST_S:
				_result()


## The player's first gas, brake or wheel (or horn).
func _touched() -> bool:
	return absf(car.throttle) > 0.05 or absf(car.steer) > 0.05 or car.target_dir != Vector3.ZERO or car.vel.length() > 1.0


func _catch() -> void:
	var at: Vector3 = car.global_position
	for i in herd.boars.size():
		var b := herd.boars[i]
		if b.loose() and Vector2(b.at.x - at.x, b.at.z - at.z).length() < CATCH and absf(b.at.y - at.y) < LEVEL \
				and bool(clear.call(at + Vector3.UP * 1.3, b.at + Vector3.UP * 1.1)):
			herd.take(i)


## Houses, walls and parked things stop a leap; the truck itself doesn't.
func _clear(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1, [car.get_rid()])
	return get_tree().root.world_3d.direct_space_state.intersect_ray(q).is_empty() if car.get_world_3d() == null \
			else car.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The horn. False while it rests or the truck may not drive.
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
	for b in herd.boars:
		if b.trick == "dj" and b.state == Herd.State.ACT and b.at.distance_to(car.global_position) < MUSIC_M:
			_sfx.play_at("thump_soft", b.at + Vector3.UP, 2.0)


func _on_landed(count: int, kind: int) -> void:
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


func _shout(text: String) -> void:
	hud.show_banner(text, GOLD)
	_banner_t = BANNER_S


## One dot for each group still out, the best one gold, and the arrow to the nearest.
func _aim() -> void:
	var points := PackedVector2Array()
	var colours := PackedColorArray()
	var near := Vector2.INF
	var here := Vector2(car.global_position.x, car.global_position.z)
	for g in herd.groups_left():
		var p := Vector2(g[0].x, g[0].z)
		points.append(p)
		colours.append(GOLD if bool((_place["groups"][g[1]] as Dictionary).get("gold", false)) else BOAR)
		if p.distance_to(here) < near.distance_to(here):
			near = p
	hud.set_quest_dots(points, colours)
	if near == Vector2.INF:
		clear_target()
	else:
		set_target(near)
		_beacon.visible = false  # the boars mark the place themselves


func _show_status() -> void:
	var key := "hint_go" if stage == Stage.READY else ("hint_horn" if _horn <= 0.0 and herd.hearing(car.global_position, HORN_M) > 0 else "hint_near")
	status("%s %d/%d" % [_pick("title"), herd.aboard(), herd.boars.size()], "0:%02d" % ceili(left), "", _say(key), left / seconds,
			Color(0, 0, 0, 0) if left > 10.0 else Color("#ff5a4a"), "", {}, true)


func _stop() -> void:
	stage = Stage.LAST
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


func _result() -> void:
	stage = Stage.RESULT
	hud.hide_banner()
	_banner_t = 0.0
	var n := herd.aboard()
	var all := n == herd.boars.size()
	var had := best
	var had_s := best_s
	var took := seconds - left
	best = maxi(best, n)
	best_s = minf(best_s, took) if all else best_s
	var title := boars_words(n)
	var body := _say("all" if all else ("none" if n == 0 else ("some" if n < 5 else "many"))).duplicate()
	for i in 2:
		if all:
			body[i] = "%s\n%s" % [str(_say("took")[i]) % _tenths(took, i), body[i]]
		# Against the tries before this one: the count, and between full trucks the time.
		if n > had and had > 0 or all and took < had_s and had_s < INF:
			body[i] += "\n" + str(_say("new_best")[i])
		elif had_s < INF:
			body[i] += "\n" + str(_say("best_time")[i]) % _tenths(best_s, i)
		elif had > 0:
			body[i] += "\n" + str(_say("best")[i]) % best
	hud.cue("win" if n > 0 else "fail")
	show_side_card(title, body, PackedStringArray(["%s|%s" % _say("again"), "OK"]))
	_log("result: %d of %d, %.1f s left" % [n, herd.boars.size(), left])


## 15,2 in Polish (`i` 0), 15.2 in English.
static func _tenths(t: float, i: int) -> String:
	return ("%.1f" % t).replace(".", ",") if i == 0 else "%.1f" % t


func _card_pressed(index: int) -> void:
	if index == 0:
		_set_up()
	else:
		finish("done")


## A test run leaves by OK.
func _auto_button() -> int:
	return 1


## However it ends: the player's own car where the truck was handed over, no horn, no dots, the city as it was.
func _ended() -> void:
	if stage == Stage.NONE:
		return
	stage = Stage.NONE
	remove_from_group(GROUP)
	herd.visible = false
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
	if car.model == Truck.MODEL:
		car.set_model(_own)
	_own = ""
	_put_car()


# --- what the director and main.gd ask ---------------------------------------------------------

func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN:
		return
	if stage in [Stage.LAST, Stage.RESULT]:
		c.target_dir = Vector3.ZERO
		c.steer = 0.0
		c.throttle = 0.0
		c.nitro_on = false
		c.braking = true
		c.parked = true
	elif bot:
		_hold_wheel(c)


## Closer before the start and over the load, which stands left of the card.
func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN:
		return super(focus)
	return Vector4(focus.x, focus.y, focus.z, VIEW_READY if stage == Stage.READY else (VIEW_RESULT if stage in [Stage.LAST, Stage.RESULT] else VIEW_GO))


## Near a group the arrow would lie over it.
func target_arrow() -> bool:
	return has_target() and _target.distance_to(car.global_position) > ARROW_M


func target_source() -> String:
	return "race"


## Nothing to stop in: the catch is made on the move.
func stop_spot() -> Vector3:
	return Vector3.INF


func quest_name() -> Array:
	return _say("name") if phase == Phase.RUN else []


func grounded() -> Array:
	return _say("no_heli") if phase == Phase.RUN else []


## The tow brings the truck to its start; the clock goes on.
func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if stage in [Stage.READY, Stage.GO]:
		_put_car()
	return true


func _quit_words() -> Array:
	return _say("quit")


## --boar-rush=bot: the wheel, the gas and the horn as a player would hold them, along the data's `bot` way
## ([x, z, km/h]; a fourth value: the horn there).
func _hold_wheel(c: Node) -> void:
	var way: Array = _place["bot"]
	var p := Vector2(c.global_position.x, c.global_position.z)
	c.target_dir = Vector3.ZERO
	if _bot_way >= way.size():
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
