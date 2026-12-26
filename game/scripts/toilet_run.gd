extends "res://scripts/activity.gd"
## Portable toilets to the concert, part 1: the test on Karowa (F 2026-12-26, "or drive them on a truck so that they don't
## scatter"; docs/plans/2026-12-26-toilet-truck.md). DEV only: Settings, DEV, TESTY, KIBELKI, or --toilets=.
##
## An activity of the kit that starts from its button. The firm lends its open truck with six occupied toilets in the back
## (toilet_crew.gd). They lean in the bends (toilet_load.gd); one that goes over the side runs after the truck and leaps back
## once the player slows down. At the circle at the bottom they get off, the doors open, and the result has AGAIN.
##
## It owns the rules: how far the way is driven, how many fell, when it ends. Nothing is paid and nothing saved in this part,
## the truck least of all: however it ends, the player's own car stands at the top of the street.

const DialogueTable := preload("res://scripts/dialogue.gd")
const Models := preload("res://scripts/models.gd")
const Crew := preload("res://scripts/toilet_crew.gd")
const Balance := preload("res://scripts/toilet_load.gd")
const Ribbon := preload("res://scripts/road_ribbon.gd")
const Lang := preload("res://scripts/lang.gd")

const PLACE := "res://data/toilet_run.json"
const WORDS := "toilet_run"
const ORANGE := Color("#e9833a")
const DARK := Color("#2a1a10")
const GOLD := Color("#ffd23f")
const RED := Color("#ff5a4a")
const GREEN := Color("#5fd38a")

## The circle at the bottom, and from its middle to the truck's when the nose is in it (m).
const RING := 9.0
const NOSE_IN := RING + 2.5
## The way's points stand so far apart (m); further off it than OFF the line stays where it was, and it is taken up again
## within BACK.
const POINT_M := 4.0
const OFF := 16.0
const BACK := 9.0
const TICK := 0.1
const ROUTE_S := 0.5
const BANNER_S := 1.1
## The lean at which the bar turns yellow, then red.
const WARN := 0.45
const DANGER := 0.75
## One that lands in the back pushes it down (radians).
const SQUAT := 0.06
## The view as a share of the player's own: on the way, and over the row at the end.
const VIEW_GO := 0.62
const VIEW_END := 0.5
## The row stands this far to the left of the way (m): on the pavement, where no car drives through it. The view turns to
## its doors in TURN_S, and stands aside for the card by this share of its height.
const ROW_LEFT := 8.6
const TURN_S := 1.4
const CARD_ASIDE := 0.42
## One that fell is on the screen so near the truck (m).
const SEEN := 28.0

enum Stage { NONE, READY, GO, LAST, RESULT }

var stage := Stage.NONE
var crew: Crew
## How often one went over the side in this run, and how long it took (s).
var falls := 0
var took := 0.0
## (from, to) -> bool: nothing solid between.
var clear: Callable = _clear

var _flag := ""
var _way := PackedVector2Array()
var _ribbon: Ribbon
var _m := 0.0
var _off := false
var _sfx: Node
var _police: Node
var _place_car: Callable
var _own := ""
var _was := {}
var _tick_t := 0.0
var _route_t := 0.0
var _banner_t := 0.0
## The row at the end: its middle, where its doors look, how far the view has turned to it (0 to 1) and from where (degrees).
var _row := Vector3.ZERO
var _doors := Vector2.ZERO
var _turned := 0.0
var _yaw := 0.0
## --toilets=...:at:M: the run begins at this metre.
var _from := 0.0
var _bot_kmh := 24.0
var _bot_waits := true


func install(ctx: GameCtx) -> bool:
	_flag = ctx.flags.toilets_flag
	if _flag == "0":
		return false
	super(ctx)
	name = "ToiletRun"
	tag = "toilets"
	colour = ORANGE
	dark = DARK
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	call_cool = 0.0
	arrive = RING
	car = ctx.car
	vehicle = ctx.vehicle
	dialogue = ctx.dialogue
	_sfx = ctx.sfx
	_police = ctx.police
	_place_car = ctx.place_car
	log_on = _flag != ""
	var parts := _flag.split(":")
	if parts[0] == "bot" and parts.size() > 1 and parts[1].is_valid_float():
		_bot_kmh = float(parts[1])
	_bot_waits = not parts.has("all")
	if parts.has("at"):
		_from = float(parts[parts.find("at") + 1])
	Models.lent_bodies["player_" + Crew.MODEL] = Crew.truck_meshes
	return true


func setup(world: Node3D) -> void:
	super(world)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == tag:
				ask_in.call_deferred())


func joined(_ctx: GameCtx) -> void:
	if _flag != "":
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


## Nobody phones about it.
func _idle_tick(_dt: float) -> void:
	pass


func _say(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


func _pick(key: String) -> String:
	var w := _say(key)
	return Lang.pick(str(w[0]), str(w[1]))


func _toast(key: String) -> void:
	var w := _say(key)
	hud.toast(str(w[0]), str(w[1]))


# --- the run -----------------------------------------------------------------------------------

func _begin() -> void:
	if crew == null:
		_build()
	_own = car.model
	car.set_model(Crew.MODEL)
	if _police != null and "gentle" in _police:
		_was["gentle"] = _police.gentle
		_police.gentle = true
	if _police != null and "off_duty" in _police:
		_police.off_duty = true
	_set_up()


func _build() -> void:
	var points: Array = (JSON.parse_string(FileAccess.get_file_as_string(PLACE)) as Dictionary)["way"]
	_way = smooth(points)
	var world := _beacon.get_parent()
	_ribbon = Ribbon.new()
	_ribbon.colour = colour
	world.add_child(_ribbon)
	_ribbon.lay(_way, _ground(_way[0]), map.drive_height)
	crew = Crew.new()
	crew.name = "ToiletCrew"
	world.add_child(crew)
	crew.setup(map.drive_height, func(a: Vector3, b: Vector3) -> bool: return clear.call(a, b))
	crew.fell.connect(_on_fell)
	crew.boarded.connect(_on_boarded)
	crew.tired.connect(func(_i: int) -> void: hud.cue("ping"))
	crew.door_open.connect(_on_door)


## The data's corner points as a round line with a point about every POINT_M.
static func smooth(points: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in points:
		p.append(Vector2(q[0], q[1]))
	var out := PackedVector2Array([p[0]])
	for i in p.size() - 1:
		var steps := maxi(roundi(p[i].distance_to(p[i + 1]) / POINT_M), 1)
		for k in range(1, steps + 1):
			out.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], float(k) / steps))
	return out


## A run from its beginning: at the top, all six in the back, the time standing until the first touch.
func _set_up() -> void:
	stage = Stage.READY
	falls = 0
	took = 0.0
	_m = _from
	_off = false
	_tick_t = 0.0
	_route_t = 0.0
	_banner_t = 0.0
	hud.hide_banner()
	hud.set_pedals_hidden(false)
	_put_car()
	crew.visible = true
	crew.reset()
	crew.tick(0.0, _truck_now(), Vector3.ZERO)
	_aim()
	_show()


## The truck on the way at metre `_m`, facing along it.
func _put_car() -> void:
	var s := _ribbon.spot(_m)
	var d: Vector2 = s[1]
	_place_car.call(s[0], atan2(-d.x, -d.y))
	car.reset_motion()


## The truck's body as it is drawn: what stands in the back leans and dips with it.
func _truck_now() -> Transform3D:
	var n: Node3D = car.inside() if car.has_method("inside") and car.inside() != null else car
	return n.get_global_transform_interpolated() if n.is_inside_tree() else n.transform


func _tick(dt: float) -> void:
	if stage == Stage.NONE:
		return
	crew.tick(dt, _truck_now(), car.vel)
	if _banner_t > 0.0:
		_banner_t -= dt
		if _banner_t <= 0.0:
			hud.hide_banner()


func _run_tick(dt: float) -> void:
	match stage:
		Stage.READY:
			if _touched():
				stage = Stage.GO
				race_committed.emit()
				_log("go")
		Stage.GO:
			took += dt
			var end := _ribbon.spot(INF)
			if _in_ring(end[0]) and crew.coming() == 0:
				_arrive(end[1])
				return
		Stage.LAST:
			_turned = minf(_turned + dt / TURN_S, 1.0)
			if crew.unloaded():
				_result()
			return
	_tick_t -= dt
	if _tick_t <= 0.0:
		_tick_t = TICK
		_follow()
		_show()


## The player's first gas, brake or wheel.
func _touched() -> bool:
	return absf(car.throttle) > 0.05 or absf(car.steer) > 0.05 or car.target_dir != Vector3.ZERO or car.vel.length() > 1.0


## Driving in is enough: the truck then brakes by itself. One that is still running is waited for.
func _in_ring(end: Vector3) -> bool:
	return Vector2(car.global_position.x - end.x, car.global_position.z - end.z).length() < NOSE_IN and absf(car.global_position.y - end.y) < Crew.LEVEL


## Houses, walls and parapets stop a toilet; the truck itself doesn't.
func _clear(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1, [car.get_rid()])
	return car.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _aim() -> void:
	var end: Vector3 = _ribbon.spot(INF)[0]
	set_target(Vector2(end.x, end.z), false, end, RING)
	_target.y = end.y


## Where the truck is on the way. The street passes under itself, so only the stretch round the last metre counts; one who
## left the way takes it up again anywhere further on.
func _follow() -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	var here := _ribbon.nearest(p, _m - 25.0, _m + 70.0)
	if here.y > (BACK if _off else OFF):
		here = _ribbon.nearest(p, 0.0, _ribbon.metres[-1])
	var off := here.y > (BACK if _off else OFF)
	if off and not _off:
		hud.clear_minimap_route(tag)  # target_route.gd leads back to the circle
	_off = off
	if not off:
		_m = here.x


func _show() -> void:
	var end := _ribbon.metres[-1]
	_ribbon.show_line(_m, end, 1.0)
	_route_t -= TICK
	if _route_t <= 0.0 and not _off:
		_route_t = ROUTE_S
		var pts := PackedVector2Array([Vector2(car.global_position.x, car.global_position.z)])
		pts.append_array(_way.slice(_ribbon.metres.bsearch(_m)))
		publish_route(pts, colour, tag, PackedInt32Array(), target_position())
	var out := crew.outside()
	var dots := PackedVector2Array()
	var tints := PackedColorArray()
	for at in out:
		dots.append(Vector2(at.x, at.z))
		tints.append(ORANGE)
	hud.set_quest_dots(dots, tints)
	var key := "hint_drive"
	if stage == Stage.READY:
		key = "hint_go"
	elif crew.coming() > 0:
		key = "hint_wait"
	elif not out.is_empty():
		key = "hint_tired"
	elif end - _m < 40.0:
		key = "hint_stop"
	var lean := crew.balance.worst()
	status(_pick("title"), "%d/%d" % [crew.aboard(), Balance.COUNT], "%d m" % roundi(end - _m), _say(key), maxf(lean, 0.02),
			RED if lean > DANGER else (GOLD if lean > WARN else GREEN))


func _on_fell(i: int) -> void:
	falls += 1
	_shout(_pick("fell_vip" if i == Balance.GOLD else "fell_%d" % ((falls - 1) % 3)))
	if _sfx != null:
		_sfx.play_at("thump_soft", crew.toilets[i].at)
		_sfx.play_at("scooter_clatter", crew.toilets[i].at)
	Access.buzz(60, 0.6)
	_log("fell: %d at %d m, %d km/h" % [i, roundi(_m), roundi(car.vel.length() * 3.6)])


func _on_boarded(count: int) -> void:
	if car.has_method("squat"):
		car.squat(SQUAT)
	if _sfx != null:
		_sfx.play_at("thump_soft", car.global_position)
	hud.cue("checkpoint")
	Access.buzz(35, 0.5)
	_shout("%d/%d" % [count, Balance.COUNT])
	_log("back: %d" % count)


func _on_door(i: int) -> void:
	if _sfx != null:
		_sfx.play_at("door_swish", crew.toilets[i].at)
	if i == Balance.GOLD:
		_shout(_pick("star"))
		if _sfx != null:
			_sfx.play_at("crowd_cheer", crew.toilets[i].at)


func _shout(text: String) -> void:
	hud.show_banner(text, GOLD)
	_banner_t = BANNER_S


func _arrive(ahead: Vector2) -> void:
	stage = Stage.LAST
	hide_status()
	clear_target()
	_ribbon.hide_line()
	hud.clear_minimap_route(tag)
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_doors = Vector2(-ahead.y, ahead.x).normalized()
	_turned = 0.0
	var end: Vector3 = _ribbon.spot(INF)[0]
	_row = end - Vector3(_doors.x, 0.0, _doors.y) * ROW_LEFT
	crew.unload(_row, _doors)
	hud.set_pedals_hidden(true)
	hud.cue("checkpoint")


func _result() -> void:
	stage = Stage.RESULT
	hud.hide_banner()
	_banner_t = 0.0
	var n := crew.aboard()
	var all := n == Balance.COUNT
	card_ticket = {"big": _pick("count") % [n, Balance.COUNT], "lines": [[_say("falls"), str(falls)], [_say("time"), "%d:%02d" % [int(took) / 60, int(took) % 60]]], "body": true}
	hud.cue("win" if n > 0 else "fail")
	show_side_card(_say("name"), _say("none" if n == 0 else ("some" if not all else ("clean" if falls == 0 else "all"))),
			PackedStringArray(["%s|%s" % _say("again"), "OK"]))
	_log("result: %d of %d, %d fell, %.1f s" % [n, Balance.COUNT, falls, took])


func _card_pressed(index: int) -> void:
	if index == 0:
		_set_up()
	else:
		finish("done")


## A test run leaves by OK.
func _auto_button() -> int:
	return 1


## However it ends: the player's own car at the top of the street, no line, no dots, the police as before.
func _ended() -> void:
	if stage == Stage.NONE:
		return
	stage = Stage.NONE
	crew.reset()
	crew.visible = false
	_ribbon.hide_line()
	hud.hide_banner()
	hud.set_pedals_hidden(false)
	hud.clear_minimap_route(tag)
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	if _was.has("gentle"):
		_police.gentle = _was["gentle"]
	if _police != null and "off_duty" in _police:
		_police.off_duty = false
	_was.clear()
	if car.model == Crew.MODEL:
		car.set_model(_own)
	_own = ""
	_m = 0.0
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
	elif _flag.begins_with("bot"):
		_hold_wheel(c)


## Closer than the city's view: the lean has to be seen. At the end over the row, left of the card.
func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN:
		return super(focus)
	if not stage in [Stage.LAST, Stage.RESULT]:
		return Vector4(focus.x, focus.y, focus.z, VIEW_GO)
	var cam := get_viewport().get_camera_3d()
	var at := _row + Vector3(_doors.x, 0.0, _doors.y) * 2.0
	if cam != null and stage == Stage.RESULT:
		at += Vector3(cam.global_basis.x.x, 0.0, cam.global_basis.x.z).normalized() * cam.size * CARD_ASIDE
	return Vector4(at.x, focus.y, at.z, VIEW_END)


## At the end the view turns to the doors; seen from above it stays.
func turn_view(yaw: float, from_above := false) -> float:
	if phase != Phase.RUN or not stage in [Stage.LAST, Stage.RESULT] or from_above:
		_yaw = yaw
		return yaw
	return rad_to_deg(lerp_angle(deg_to_rad(_yaw), atan2(_doors.x, _doors.y), smoothstep(0.0, 1.0, _turned)))


## The line on the road leads; an arrow and a turn sign would lie over the toilets that lean.
func target_arrow() -> bool:
	return has_target() and _off


## Karowa's trees stand over the road: they open over the one that runs, while it is on the screen.
func shows(pos: Vector3) -> Vector3:
	if phase != Phase.RUN:
		return super(pos)
	if stage in [Stage.LAST, Stage.RESULT]:
		return _row
	var at := crew.nearest_coming(pos)
	return at if at.is_finite() and at.distance_to(pos) < SEEN else pos


func target_source() -> String:
	return "race"


func quest_name() -> Array:
	return _say("name") if phase == Phase.RUN else []


func grounded() -> Array:
	return _say("no_heli") if phase == Phase.RUN else []


## The tow brings the truck back to the way where it was; nobody falls from that.
func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if stage in [Stage.READY, Stage.GO]:
		_put_car()
		crew.settle()
	return true


func _quit_words() -> Array:
	return _say("quit")


## --toilets=bot: the wheel, the gas and the brake as a player would hold them, along the way at one speed.
func _hold_wheel(c: Node) -> void:
	c.target_dir = Vector3.ZERO
	var left := _ribbon.metres[-1] - _m
	var goal: Vector3 = _ribbon.spot(minf(_m + 7.0, _ribbon.metres[-1]))[0]
	var to := Vector2(goal.x - c.global_position.x, goal.z - c.global_position.z)
	var ahead := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
	var most := _bot_kmh / 3.6
	if _bot_waits and crew.coming() > 0:
		most = minf(most, 3.0)
	most = minf(most, sqrt(maxf(left - 2.0, 0.0) * 4.0))
	var v: float = c.vel.length()
	c.steer = clampf(-ahead.angle_to(to) * 2.4, -1.0, 1.0) if left > 2.0 else 0.0
	c.throttle = clampf((most - v) * 0.8, 0.0, 1.0)
	c.braking = v > most + 1.5 or left < 3.0
