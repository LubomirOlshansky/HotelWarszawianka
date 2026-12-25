extends "res://scripts/closed_race.gd"
## A rally stage against the clock (F 2026-12-25: "like Rajd Barbórka on Karowa, from behind the car as our race, you are given a
## rally car, something you can drive up to, a quest on the map"; docs/plans/2026-12-25-rally-stage.md). The frame is the
## closed race's: the start in the street, the shut town, the fade, 3-2-1, the way back, the result, the two views. Its own:
## one car and no rivals, a lent car that slides (rally_drive.gd in car.gd `rally`), a way that isn't a lap (rally_stage.gd), a
## circle round each barrel, signs before the bends (rally_sign.gd) and the time with what a clean slide takes off and a
## barrel puts on.
##
## Nothing is paid. Saved: `wallet.keep.rally`, {stage: {"v": version, "behind": s, "above": s}}, written once at the finish.
## In the street only with DEV's "Races on the map", as the closed races.
##
## However it ends (`_ended`) the player has their own car back, standing at the start.
##
## Flags: --rally=go, =bot, =spot, =spot:card, each with `:above`, the first two with `:at:M` (from metre M of the stage); =0 (none).

const RallyStage := preload("res://scripts/rally_stage.gd")
const RallyDrive := preload("res://scripts/rally_drive.gd")
const RallySign := preload("res://scripts/rally_sign.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const CAR := "rajdowka"
const KEEP := "rally"
## A barrel touched costs this, a clean slide gives this (s); so many bends count, and one slide round each barrel.
const HIT_COST := 3.0
const STAR_GAIN := 1.0
const BEND_STARS := 4
## A slide counts after this long over the angle of a slide (s); round a barrel for this share of the circle.
const STAR_S := 0.8
const ROUND_SHARE := 0.55
## The car and the barrel: half its sides and the drum with its tyres (m).
const TOUCH := Vector2(1.3, 2.35)
## A bend's sign comes this long before it (s), at least and at most so many metres; it goes once the car is this far in.
const SIGN_S := 2.3
const SIGN_M := Vector2(18.0, 55.0)
const SIGN_PAST := 7.0
const BARREL_M := 60.0
## Round a barrel the camera looks along the circle and this much into it (degrees), and so on for this long after (s).
const ROUND_IN := 16.0
const ROUND_AFTER := 0.45
## The people within this of a sliding car cheer (m), for so long, not oftener than (s).
const FANS_NEAR := 26.0
const CHEER_S := 1.6
const CHEER_GAP := 3.5
## Along a fence this share of the speed goes each second, above so many m/s.
const SCRAPE := 0.9
const SCRAPE_V := 6.0
## Past a barrel, or this far off the stage (m), for so long (s): the car is put back.
const MISS_T := 0.9
const ASTRAY_M := 7.0
const ASTRAY_T := 1.2
## Parked cars this near the way, or the ring's fence and its people, are away for the run (m).
const BAY_ROOM := 3.4
const RING_ROOM := 9.5
const OTHER_SCENES: Array[StringName] = [&"karowa_wedding", &"karowa_piano"]

var way: RallyStage
var stars := 0
var hits := 0
var slides := 0

var _soft: Node
var _own := ""
var _drive := RallyDrive.new()
var _sign: RallySign
var _hit_now := false
var _slide_t := 0.0
var _slide_paid := false
var _round_slid := 0.0
var _round_hit := false
var _after := 0.0
var _after_look := 0.0
var _cheer_in := 0.0
var _word_t := 0.0
var _miss_t := 0.0
var _astray_t := 0.0
var _hint := ["", ""]
var _drawn: Array[Array] = [[], []]


func install(ctx: GameCtx) -> bool:
	pill = "rally"
	spot_pill = "rally_spot"
	word_group = "rally"
	scene_script = "res://scripts/rally_scene.gd"
	_soft = ctx.soft_things
	if not super(ctx):
		return false
	name = "Rally"
	Models.lent_bodies["player_" + CAR] = _car_meshes
	_course_id = str(RallyStage.stage_table()[0]["id"])
	return true


static var _car_parts: Array[ArrayMesh] = []


## The lent car (data/show_cars/rajdowka.json), built at the first run, with lamps of its own that can be switched.
static func _car_meshes() -> Array[ArrayMesh]:
	if _car_parts.is_empty():
		var body := ShowCars.mesh(CAR)
		var box := body.get_aabb()
		var heads := Models.Shape.new()
		var tails := Models.Shape.new()
		for x: float in [-0.62, 0.62]:
			heads.box(Vector3(x, 0.66, box.position.z + 0.06), Vector3(0.3, 0.14, 0.1), Models.fin(Color("#fff2d0"), Models.LIT_SIGN))
			tails.box(Vector3(x, 0.84, box.end.z - 0.06), Vector3(0.26, 0.12, 0.1), Models.fin(Color("#ff2a22"), Models.LIT_SIGN))
		_car_parts = [body, heads.mesh(), tails.mesh()]
	return _car_parts


func _flag_in(ctx: GameCtx) -> String:
	return ctx.flags.rally_flag


func _name_it() -> void:
	tag = "rally"


func _table() -> Array:
	return RallyStage.stage_table()


func _load_course(id: String) -> ClosedCourse:
	return RallyStage.load_stage(graph, id)


func _pick(n: int) -> void:
	_from_above = n == 2


func setup(world: Node3D) -> void:
	super(world)
	_sign = RallySign.new()
	_sign.setup(UiKit.font_for(700))
	# In the HUD, under its buttons: the race's own layer (_veil) lies in the city's picture, which a weaker phone draws at half its size.
	hud.add_child(_sign)
	hud.move_child(_sign, 0)


func _offer_card() -> Dictionary:
	var head := _say("offer_title")
	var name: Array = _spot["name"]
	var body := _say("offer").duplicate()
	var goals: Array = RallyStage.stage_table()[0]["medals"][0]
	for i in 2:
		body[i] += "\n" + str(_say("goals")[i]) % [clock_words(goals[0]), clock_words(goals[1]), clock_words(goals[2])]
	var had := best(false)
	if had < INF:
		var w := _say("record")
		for i in 2:
			body[i] += "\n" + str(w[i]) % clock_words(had)
	return {"title": [str(head[0]) % str(name[0]).to_upper(), str(head[1]) % str(name[1]).to_upper()], "body": body}


## The kept best time on this stage as it is laid now (s), INF: none.
func best(above: bool) -> float:
	var kept: Variant = wallet.keep.get(KEEP, {}) if wallet != null else {}
	var row: Variant = (kept as Dictionary).get(_course_id, {}) if kept is Dictionary else {}
	if not row is Dictionary or int((row as Dictionary).get("v", 0)) != _version():
		return INF
	return float((row as Dictionary).get("above" if above else "behind", INF))


func _version() -> int:
	for row: Dictionary in _table():
		if str(row["id"]) == _course_id:
			return int(row["version"])
	return 0


func _keep_best(t: float) -> void:
	if wallet == null:
		return
	var kept: Dictionary = (wallet.keep.get(KEEP, {}) as Dictionary).duplicate(true) if wallet.keep.get(KEEP, {}) is Dictionary else {}
	var row: Dictionary = kept.get(_course_id, {}) if kept.get(_course_id, {}) is Dictionary else {}
	if int(row.get("v", 0)) != _version():
		row = {"v": _version()}
	row["above" if _from_above else "behind"] = t
	kept[_course_id] = row
	wallet.keep_set(KEEP, kept)


# --- the run ---------------------------------------------------------------------------------

func _set_grid() -> bool:
	if course == null or course.id != _course_id:
		if _scene != null:
			_scene.queue_free()
			_scene = null
		course = _load_course(_course_id)
		if course.error != "":
			push_error("rally: %s" % course.error)
			course = null
			return false
	way = course
	way.level(map.drive_height, _ground(way.way[0]))
	way.begin()
	_close_town()
	_scene.seen_from(_from_above)
	_scene.visible = _dressed
	_lend(_own_view())
	_race_hud(true)
	_give_car()
	stars = 0
	hits = 0
	slides = 0
	resets = 0
	race_t = 0.0
	_hit_now = false
	_slide_t = 0.0
	_slide_paid = false
	_round_slid = 0.0
	_round_hit = false
	_after = 0.0
	_cheer_in = 0.0
	_word_t = 0.0
	_miss_t = 0.0
	_astray_t = 0.0
	var parts := _flag.split(":")
	if "at" in parts:
		way.skip_to(float(parts[parts.find("at") + 1]))
	_good_at = way.at
	_put_car(way.pose(way.spot(way.at)))
	_log("stage %s: %.0f m, %d signs, %d streets shut" % [way.id, way.length, way.notes.size(), way.shut.size()])
	return true


## Neither the phone nor the helicopter's button nor a tap on a house comes into the run, in both views (_lend asks for it only
## with the race's own camera).
func _race_hud(on: bool) -> void:
	if "race_view" in hud:
		hud.race_view = on


## The rally car under the player, with its handling.
func _give_car() -> void:
	if car.model != CAR:
		_own = car.model
		car.set_model(CAR)
	_drive.reset()
	car.rally = _drive


func _close_town() -> void:
	if _closed:
		return
	super()
	if _soft != null:
		_soft.keep_clear(_in_the_way)
	_hold_scenes(true)


func _open_town() -> void:
	if not _closed:
		return
	super()
	if _soft != null:
		_soft.keep_clear(Callable())
	_hold_scenes(false)


func _hold_scenes(on: bool) -> void:
	if is_inside_tree():
		for id in OTHER_SCENES:
			get_tree().call_group("place_scenes", "hold", id, on)


## A parked car at `p` stands on the stage.
func _in_the_way(p: Vector2) -> bool:
	for d in way.donuts:
		if p.distance_to(d.at) < d.r + RING_ROOM:
			return true
	for i in range(0, way.way.size(), 2):
		if p.distance_to(way.way[i]) < way.halves[i] + BAY_ROOM:
			return true
	return false


## The way's own height: the viaduct lies over the road below it, so the highest level is not always the right one.
func _put_car(pose: Transform3D) -> void:
	var p := pose.origin
	_place_car.call(Vector3(p.x, map.drive_height(p.x, p.z, p.y), p.z), pose.basis.get_euler().y)
	car.reset_motion()


## Nothing to steer for: the fences and the signs show the way. (stop_spot: the braking help would stop the car at it.)
func _aim() -> void:
	clear_target()


func stop_spot() -> Vector3:
	return Vector3.INF


func _metres() -> float:
	return way.at


func _way_driven() -> Vector2:
	var d := way.donut_now()
	return way.way_at(way.at) if d == null else _round_way(d)


## The way round `d` where the car is.
func _round_way(d: RallyStage.Donut) -> Vector2:
	var out := Vector2(car.global_position.x, car.global_position.z) - d.at
	return Vector2(out.y, -out.x).normalized()


func _race_frame(dt: float) -> void:
	race_t += dt
	var v := Vector2(car.vel.x, car.vel.z).length()
	var circle := way.donut_now()
	var said := way.follow(car.global_position, v)
	_touch_barrels(circle)
	_judge(dt, circle, said == "round", v)
	if said == "round":
		_round_done()
	if _count >= 0 and _stage_t > GO_SHOWN:
		_count = -1
		hud.hide_banner()
	if way.at >= way.finish_at and way.donut_now() == null:
		_over_line()
		return
	_care(dt)
	_point(v)
	_scrape(dt)
	_after = maxf(_after - dt, 0.0)
	_word_t -= dt
	_tick_t -= dt
	if _tick_t <= 0.0:
		_tick_t = TICK
		_show_status()


## Along a fence the car loses speed all the while: the fences steer nobody round the stage for nothing.
func _scrape(dt: float) -> void:
	if car._contact > 0.0 and car.vel.length() > SCRAPE_V:
		car.vel *= exp(-SCRAPE * dt)


## Off the stage, or past a barrel without its circle: back at once, and why.
func _care(dt: float) -> void:
	if bot:
		return
	var p := Vector2(car.global_position.x, car.global_position.z)
	var gone := way.missed(way.donut_now(), p)
	if gone and _miss_t == 0.0:
		_tell("missed")
	_miss_t = _miss_t + dt if gone else 0.0
	_astray_t = _astray_t + dt if not gone and way.from_loop(p) > ASTRAY_M else 0.0
	if _miss_t > MISS_T or _astray_t > ASTRAY_T:
		_reset()
		_tell("missed" if gone else "astray")
	elif not gone:
		super(dt)


## A barrel touched: it falls over, and it costs, once a visit.
func _touch_barrels(circle: RallyStage.Donut) -> void:
	var on := false
	for i in way.donuts.size():
		var d := way.donuts[i]
		var y := way.ys[way._i(d.from + 1.0)]
		if absf(car.global_position.y - y) > 2.5:
			continue
		var off := Vector2(car.global_position.x, car.global_position.z) - d.at
		var nose := RallyDrive.ahead(car.rotation.y)
		if absf(off.dot(nose)) > TOUCH.y or absf(off.dot(Vector2(-nose.y, nose.x))) > TOUCH.x:
			continue
		on = true
		if _hit_now:
			continue
		_scene.knock(i, Vector2(car.vel.x, car.vel.z))
		if sfx != null:
			sfx.play_at("clang", car.global_position, 0.0)
		Access.buzz(40, 0.6)
		if d == circle and not _round_hit:
			_round_hit = true
			hits += 1
			_tell("hit")
	_hit_now = on


## The slides: a clean one through a bend, and the circle driven sideways.
func _judge(dt: float, circle: RallyStage.Donut, round_done: bool, v: float) -> void:
	var sliding: bool = v > 5.0 and absf(_drive.slip) > RallyDrive.SLIDING
	_cheer_in -= dt
	if sliding and _cheer_in <= 0.0 and _fans_near():
		_cheer_in = CHEER_GAP
		_scene.cheer(CHEER_S)
		if sfx != null:
			sfx.play_at("rally_cheer", car.global_position, 0.0)
	if circle != null:
		if sliding:
			_round_slid += absf(_drive.vel.length()) * dt
		if round_done:
			if not _round_hit and _round_slid > ROUND_SHARE * circle.angle * circle.r:
				stars += 1
				_tell("round")
			_round_slid = 0.0
			_round_hit = false
		_slide_t = 0.0
		return
	if sliding and car._contact <= 0.0:
		_slide_t += dt
		if _slide_t > STAR_S and not _slide_paid and slides < BEND_STARS:
			_slide_paid = true
			slides += 1
			stars += 1
			_tell("star")
	elif not sliding and _slide_t > 0.0 or car._contact > 0.0:
		_slide_t = 0.0
		_slide_paid = false


func _fans_near() -> bool:
	return _scene.fans_near(car.global_position, FANS_NEAR)


func _round_done() -> void:
	_after = ROUND_AFTER
	_after_look = _look()
	hud.cue("checkpoint")


## A word under the time, for a moment.
func _tell(key: String) -> void:
	_hint = _say(key)
	_word_t = 1.6
	_tick_t = 0.0
	hud.cue("ping" if key in ["star", "round"] else "fail")


## What the co-driver holds up.
func _point(v: float) -> void:
	var d := way.donut_now()
	_sign.pt = float(hud.pt) if "pt" in hud else 1.0  # (the phone's size is known only once the HUD is laid out)
	if d != null:
		_sign.circle(absf(d.wound) / (d.angle - RallyStage.WIND_SPARE)) if d.last != Vector2.INF and absf(d.wound) > 0.2 and _miss_t == 0.0 else _sign.barrel(Lang.pick(_say("barrel")[0], _say("barrel")[1]))
		return
	if _after > 0.0:
		_sign.leave()
		return
	if _count >= 0:
		_sign.hide_sign()  # GO! stands there
		return
	var far := clampf(v * SIGN_S, SIGN_M.x, SIGN_M.y)
	for o in way.donuts:
		if not o.done:
			if o.from - way.at < minf(far * 1.3, BARREL_M) and not way.notes.any(func(n: Dictionary) -> bool: return n["at"] > way.at - SIGN_PAST and n["at"] < o.from):
				_sign.barrel(Lang.pick(_say("barrel")[0], _say("barrel")[1]))
				return
			break
	for n in way.notes:
		var to: float = n["at"] - way.at
		if to > -SIGN_PAST:
			if to < far:
				_sign.bend(n)
				return
			break
	_sign.hide_sign()


func _show_status() -> void:
	if _word_t <= 0.0:
		_hint = ["", ""]
	var off := hits * HIT_COST - stars * STAR_GAIN
	var extra := "" if off == 0.0 else ("%s%d s" % ["+" if off > 0.0 else "−", absi(roundi(off))])
	status(Lang.pick(str(way.name[0]), str(way.name[1])).to_upper(), clock_words(race_t), extra, _hint, clampf(way.at / way.finish_at, 0.0, 1.0), GOLD, "", {}, true)


func _look() -> float:
	if way == null or _walk != null:
		return super()
	var d := way.donut_now()
	if _miss_t > 0.0:
		return rad_to_deg(car.rotation.y)
	if d != null and d.last != Vector2.INF:
		var t := _round_way(d)
		return rad_to_deg(atan2(-t.x, -t.y)) + ROUND_IN
	if _after > 0.0:
		return _after_look
	return super()


func _way(along: float) -> float:
	return rad_to_deg(way.yaws[way._i(along)])


## Back on the stage where the car last was on it; round a barrel, on its circle.
func _reset() -> void:
	resets += 1
	_still_t = 0.0
	_moved = false
	_off_t = 0.0
	_wrong_t = 0.0
	_miss_t = 0.0
	_astray_t = 0.0
	_veil.modulate.a = 1.0
	_veil_on(0.0)
	var d := way.donut_now()
	if d != null:
		way.unwind(d)
		_good_at = way.at
		_round_slid = 0.0
	_put_car(way.pose(way.spot(_good_at)))
	_log("reset %d at %.0f m" % [resets, _good_at])


## A test run's log: what a frame draws along the stage, printed at the finish (`:look:0`: the same without the stage's look).
func _measure(_dt: float) -> void:
	if Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME) == 0:
		return  # a frame the play-test tool did not draw
	_drawn[0].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_drawn[1].append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)


func _measured() -> void:
	var n: int = _drawn[0].size()
	if n > 10:
		_drawn[0].sort()
		_drawn[1].sort()
		_log("drawn%s: %d calls (most %d), %dk triangles (most %dk)" % ["" if _dressed else ", bare", _drawn[0][n / 2], _drawn[0][n - 1], _drawn[1][n / 2], _drawn[1][n - 1]])
	_drawn = [[], []]


## The test's driver holds the wheel after main.gd has set the car's inputs.
func _tick(dt: float) -> void:
	super(dt)
	if bot and stage == Stage.RACE:
		_hold_wheel()


func _clear_race() -> void:
	super()
	_sign.hide_sign()


## The time with what the slides took off and the barrels put on (s).
func total() -> float:
	return maxf(race_t_home - stars * STAR_GAIN + hits * HIT_COST, 0.0)


var race_t_home := 0.0


## 1 gold, 2 silver, 3 bronze, 0 none.
func medal_of(t: float) -> int:
	var row: Array = way.medals[1 if _from_above else 0]
	for i in row.size():
		if t <= float(row[i]):
			return i + 1
	return 0


func _over_line() -> void:
	race_t_home = race_t
	_measured()
	_go_to(Stage.HOME)
	_clear_race()
	var w := _say("finish")
	var t := clock_words(total())
	hud.show_banner(Lang.pick(str(w[0]) % t, str(w[1]) % t), GOLD)
	hud.cue("win" if medal_of(total()) > 0 else "checkpoint")
	_scene.cheer(3.0)
	if sfx != null:
		sfx.play_at("rally_cheer", car.global_position, 0.0)
	Access.buzz(80, 0.7)


func _result(_late: bool) -> void:
	_go_to(Stage.RESULT)
	_clear_race()
	var t := total()
	var medal := medal_of(t)
	var had := best(_from_above)
	var record := t < had
	if record:
		_keep_best(t)
	var head := _say("medal_%d" % medal)
	var body: Array[String] = ["", ""]
	for i in 2:
		var lines: Array[String] = [str(_say("driven")[i]) % clock_words(race_t_home)]
		if stars > 0:
			lines.append(str(_say("stars")[i]) % stars)
		if hits > 0:
			lines.append(str(_say("hits")[i]) % hits)
		if record and had < INF:
			lines.append(str(_say("new_best")[i]))
		elif not record:
			lines.append(str(_say("record")[i]) % clock_words(had))
		if medal != 1:
			var next := 3 if medal == 0 else medal - 1
			var short := "%.1f" % (t - float(way.medals[1 if _from_above else 0][next - 1]))
			lines.append(str(_say("to_%d" % next)[i]) % (short.replace(".", ",") if i == 0 else short))
		body[i] = "\n".join(lines)
	_receipt(0, 0, "won" if medal > 0 else "lost", Result.NONE)
	show_card(["%s · %s" % [head[0], clock_words(t)], "%s · %s" % [head[1], clock_words(t)]], body,
			PackedStringArray(["%s|%s" % _say("again"), "%s|%s" % _say("see_behind" if _from_above else "see_above"), "OK"]), 0.0, false,
			GOLD if medal > 0 else LOST)
	print("rally: %s from %s, %.1f s driven, %d stars, %d barrels, total %.1f, medal %d, %d resets" % [way.id, "above" if _from_above else "behind",
			race_t_home, stars, hits, t, medal, resets])


## However it ends: the player's own car back, standing in the start's circle (a parked car may come back to where it stood).
func _ended() -> void:
	var was := _closed
	_sign.hide_sign()
	super()
	_race_hud(false)
	car.rally = null
	if car.model == CAR and _own != "":
		car.set_model(_own)
	_own = ""
	if was:
		_stand_in()
		car.reset_motion()


func _stand_in() -> void:
	super()
	_spot_poll = 1.0


func _exit_tree() -> void:
	if is_instance_valid(_sign):
		_sign.queue_free()
	if car != null and is_instance_valid(car):
		car.rally = null
	super()


# --- the test's driver -------------------------------------------------------------------------

## How hard the test's driver goes: this share of what the tyres hold.
var bot_grip := 0.8

func drive_player() -> bool:
	return false


## --rally=bot: the wheel, the gas and the brake as a player would hold them.
func _hold_wheel() -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	var v := Vector2(car.vel.x, car.vel.z)
	var speed := v.length()
	var going := v if speed > 2.0 else RallyDrive.ahead(car.rotation.y)
	var d := way.donut_now()
	var most := RallyDrive.TOP
	var s := 0.0
	if d != null and d.last != Vector2.INF and p.distance_to(d.at) < d.r + 4.0:
		var want := _round_way(d)
		var off := clampf((p.distance_to(d.at) - d.r) * 0.3, -0.8, 0.8)  # too far out: more to the left
		s = clampf(_to(going, want.rotated(-off)) * 2.5 + 0.9, -1.0, 1.0)
		most = 11.0
	else:
		var aim := way.point(way.at + clampf(speed * 0.5, 5.0, 14.0))
		s = clampf(_to(going, aim - p) * 2.4, -1.0, 1.0)
	for k in range(2, 60, 2):
		var i := way._i(way.at + k)
		var bend := absf(wrapf(way.yaws[way._i(way.at + k + 3)] - way.yaws[way._i(way.at + k - 3)], -PI, PI)) / 6.0
		if bend > 0.01 and i < way.way.size() - 4:
			most = minf(most, sqrt(RallyDrive.GRIP * bot_grip / bend + 2.0 * 9.0 * k))
	car.target_dir = Vector3.ZERO
	car.steer = s
	car.braking = speed > most + 1.0
	car.throttle = 1.0 if speed < most else 0.0


## The angle from `a` to `b` (rad, to the left +).
static func _to(a: Vector2, b: Vector2) -> float:
	return -a.angle_to(b)
