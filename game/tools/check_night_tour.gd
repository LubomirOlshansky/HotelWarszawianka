extends SceneTree
## Latarnik's rainy night drive (tour.gd with data/night_tour.json and mood.gd; docs/plans/2026-12-26-night-tour.md).
## The tour's data and its way from the call to the pay are check_activity.gd's; here:
## - every point the car is sent to is on a connected lane, and a road leads from each to the next;
## - the three tasks fill only when done as asked: standing still, creeping, round the square the way the traffic goes
##   (to and fro makes no lap); driving away leaves the bonus and the drive goes on;
## - the night is on once the guest is in, and however the drive ends (paid, given up at any stage) the weather's mode and
##   strength, the colours, the station, the sound and the settings are the player's again;
## - a weather, a colour or a station the player picks on the way wins and stays.
##   godot --headless --path game --script res://tools/check_night_tour.gd

const Fakes := preload("res://tools/fakes.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Mood := preload("res://scripts/mood.gd")
const Radio := preload("res://scripts/radio.gd")
const Sfx := preload("res://scripts/sfx.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Tour := preload("res://scripts/tour.gd")
const Weather := preload("res://scripts/weather.gd")


## The fake HUD with a line of dialogue on the screen while `talking`.
class TalkingHud extends Fakes.Hud:
	var talking := false

	func text_busy() -> bool:
		return talking

const STEP := 0.1
const LANE_M := 3.0
## The way without the laps is no longer than this (m): "not awfully long" (F).
const WAY_M := 2600.0


class Flags extends RefCounted:
	var wet_hold := Vector2.INF
	var showers_log := false
	var showers_flag := ""
	var showers_auto := true
	var weather_forced := false
	var start_weather := 0
	var season := "summer"


class Settings extends RefCounted:
	var weather := Weather.M_CLEAR
	var season := 0


var _fails: Array[String] = []
var _data := {}
var _pos := Vector3.ZERO
var _kmh := 0.0
var _t: Tour
var _hud: Fakes.Hud
var _dlg: Fakes.Dialogue
var _wal: Fakes.Wallet
var _map: Fakes.FlatMap
var _weather: Weather
var _settings: Settings
var _tod: TimeOfDay
var _radio: Radio
var _station := -1


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	_data = Tour.load_data("night")
	_map = Fakes.FlatMap.new()
	root.add_child(_map)
	_roads()
	_world()
	await process_frame
	_radio.tune(_radio.station_index(Radio.DAY_DEFAULT), true)
	_station = _radio.station
	_expect(_station >= 0 and _station != _radio.polnoc_index(), "the radio plays the player's own station")
	await _drive()
	for how: String in ["pickup", "dip", "crosses", "giants", "laps", "talk", "card"]:
		await _give_up(how)
	await _own_pick()
	await _slowly()
	await _showers()
	_expect(_weather.mode == _settings.weather and _settings.season == 0, "the settings keep the player's weather")
	for f in _fails:
		print("check_night_tour: FAIL " + f)
	if _fails.is_empty():
		print("check_night_tour: OK")
	_weather.free()
	_radio.tune(-1, true)
	await create_timer(0.3).timeout
	quit(int(not _fails.is_empty()))


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails.append(what)


func _roads() -> void:
	var path := "res://map/centrum.json"
	if not FileAccess.file_exists(path):
		print("check_night_tour: (no centrum.json, the road test skipped)")
		return
	var graph := LaneGraph.new(JSON.parse_string(FileAccess.get_file_as_string(path))["graph"], _map)
	var way: Array = [["pickup", _data["pickup"]["at"]]]
	for s: Dictionary in _data["stops"]:
		way.append([s["id"], s["at"]])
		if s.has("out"):
			way.append([s["id"] + " out", s["out"]])
		for i in (s.get("ring", []) as Array).size():
			way.append(["%s ring %d" % [s["id"], i], s["ring"][i]])
	var total := 0.0
	var from: Array = []
	for w: Array in way:
		var at := Tour.spot(w[1])
		var hit := graph.snap(at, LANE_M, Vector2.ZERO, true)
		if hit.is_empty():
			_expect(false, "%s is not on a connected lane" % w[0])
			return
		if not from.is_empty():
			var ahead := float(hit[2]) - float(from[2])
			var m := ahead
			if hit[0] != from[0] or ahead < 0.0:
				m = graph.distances_to(graph.e_a[int(hit[0])], INF, false)[graph.e_b[int(from[0])]] + float(hit[2]) + graph.e_len[int(from[0])] - float(from[2])
			_expect(m < 1400.0, "%s: %.0f m of road from the place before" % [w[0], m])
			total += m
			if str(w[0]).contains("ring") :
				_expect(m < 75.0, "%s: the ring is given against the traffic (%.0f m)" % [w[0], m])
		from = hit
	print("check_night_tour: %.0f m of road with one time round the ring" % total)
	_expect(total < WAY_M, "the way is %.0f m long" % total)


func _world() -> void:
	_hud = TalkingHud.new()
	_dlg = Fakes.Dialogue.new()
	_wal = Fakes.Wallet.new()
	_tod = TimeOfDay.new()
	_radio = Radio.new()
	_settings = Settings.new()
	var sun := DirectionalLight3D.new()
	for n: Node in [_hud, _dlg, _wal, _tod, _radio, sun]:
		root.add_child(n)
	_tod.setup(Environment.new(), sun, ShaderMaterial.new(), -50.0)
	_tod.start_clock(20261120)
	_weather = Weather.new()
	_weather.setup(Flags.new(), _settings, func() -> bool: return true)
	var ctx := GameCtx.new()
	ctx.weather = _weather
	ctx.tod = _tod
	ctx.radio = _radio
	ctx.life_hour = func() -> float: return float(_tod.local_clock()["hour"])
	_t = Tour.new()
	_t.configure(_data)
	_t.hud = _hud
	_t.dialogue = _dlg
	_t.wallet = _wal
	_t.map = _map
	_t.vehicle = func() -> Array: return [_pos, _kmh, false, _kmh / 3.6]
	_t.mood = Mood.new()
	_t.mood.setup(ctx)
	_t.add_child(_t.mood)
	root.add_child(_t)
	_t.setup(_map)
	_t.set_process(false)


func _at(p: Variant, kmh := 0.0) -> void:
	var q: Vector2 = p if p is Vector2 else Tour.spot(p)
	_pos = Vector3(q.x, 0.0, q.y)
	_kmh = kmh


func _run(seconds: float) -> void:
	for i in ceili(seconds / STEP):
		_t._process(STEP)
		_weather._frame(STEP)


## From `a` to `b` in a straight line at this speed.
func _roll(a: Variant, b: Variant, kmh: float) -> void:
	var from := Tour.spot(a)
	var to := Tour.spot(b)
	var n := maxi(1, ceili(from.distance_to(to) / (kmh / 3.6 * STEP)))
	for i in n + 1:
		_at(from.lerp(to, float(i) / n), kmh)
		_run(STEP)


func _round(turns: float, kmh := 30.0) -> void:
	var c := Tour.spot(_stop("zbawiciela")["round"])
	var n := ceili(absf(turns) * TAU * 28.0 / (kmh / 3.6 * STEP))
	var start := (Vector2(_pos.x, _pos.z) - c).angle()
	for i in n:
		_at(c + Vector2.from_angle(start - TAU * turns * (i + 1) / n) * 28.0, kmh)
		_run(STEP)


func _stop(id: String) -> Dictionary:
	return _data["stops"].filter(func(s: Dictionary) -> bool: return s["id"] == id)[0]


## He gets in: the dip runs on real frames.
func _get_in() -> void:
	_t.start()
	_at(_data["pickup"]["at"])
	_run(1.5)
	_expect(not _t.has_target(), "nothing leads on while the picture is black")
	var frames := 0
	while _t.stage != Tour.Stage.LEG and frames < 2000:
		await process_frame
		frames += 1
	_expect(_t.stage == Tour.Stage.LEG and _t.mood.on, "he is in and the night is on (stage %d)" % _t.stage)


func _night_is_on() -> bool:
	return is_equal_approx(_weather.amount, 0.45) and _weather.wet == 1.0 and _tod.lent_grade == "taco" and _radio.station == _radio.polnoc_index()


## Everything the player's own again, once the rain has eased off.
func _own_again(how: String) -> void:
	_expect(_t.idle() and not _t.has_target(), how + ": the drive is over")
	_run(20.0)
	_expect(_weather.mode == Weather.M_CLEAR and _weather.amount == 0.0 and _weather.wet == 0.0 and not _weather.raining(),
			"%s: the weather is the player's (mode %d, rain %.2f, wet %.2f)" % [how, _weather.mode, _weather.amount, _weather.wet])
	_expect(_tod.lent_grade == "" and _tod.grade == "warsaw", how + ": the colours are the player's")
	_expect(_radio.station == _station, how + ": the station is the player's")
	_expect(not Sfx.ducked("hush") and not Sfx.ducked("hush_sfx"), how + ": the sound is back")


func _drive() -> void:
	await _get_in()
	_expect(_night_is_on(), "the night's rain, colours and station")
	_expect(absf(float(_tod.local_clock()["hour"]) - 22.5) < 0.1, "it is half past ten")
	_expect(_tod.grade == "warsaw", "the player's own colours stay on record")
	# Silence: rolling through is not enough, and the count starts again after a move.
	var crosses: Array = _stop("crosses")["at"]
	_at(crosses, 30.0)
	_run(1.0)
	_expect(_t.stage == Tour.Stage.TASK and _hud.card == "", "the square begins without a stop and without a card")
	_run(6.0)
	_expect(_t.shots_done.is_empty() and not Sfx.ducked("hush"), "rolling is not standing")
	_at(crosses, 0.0)
	_run(3.0)
	_expect(Sfx.ducked("hush") and Sfx.ducked("hush_sfx"), "standing: only the rain")
	_at(crosses, 10.0)
	_run(0.3)
	_expect(not Sfx.ducked("hush"), "moving: the sound is back")
	_at(crosses, 0.0)
	_run(3.0)
	_expect(_t.shots_done.is_empty(), "three seconds twice are not five")
	_run(2.5)
	_expect(_t.shots_done == ["hush"] and _t.stop == 1 and _t.stage == Tour.Stage.LEG, "five seconds of silence")
	_expect(_t._note_t > 0.0 and "25" in str(_t._note[0]), "the panel says what it paid")
	# The Giants: slowly back towards the square earns nothing.
	var g := _stop("giants")
	_at(g["at"], 15.0)
	_run(STEP)
	_roll(g["at"], Tour.spot(g["at"]) + (Tour.spot(g["at"]) - Tour.spot(g["out"])).normalized() * 40.0, 15.0)
	_expect(_t.stage == Tour.Stage.TASK and _t._shot_t < 1.0, "driving away from the giants earns nothing (%.1f m)" % _t._shot_t)
	# The Giants: too fast leaves the bonus, and the drive goes on.
	_roll(g["at"], g["out"], 45.0)
	_expect(_t.shots_done == ["hush"] and _t.stop == 2, "driven past too fast: no bonus, on to the next (stop %d)" % _t.stop)
	# The ring: to and fro is no lap; twice round is two.
	var z := _stop("zbawiciela")
	_roll(z["says"][0]["at"], z["at"], 40.0)
	_expect(_t.has_target() and _t.stop_spot() == Vector3.INF, "nothing brakes the car on the ring")
	_expect(_dlg.said.count("night_latarnik:mokotowska") == 1, "one line on Mokotowska")
	_expect(_t.stage == Tour.Stage.TASK, "the ring begins")
	for i in 4:
		_round(0.6)
		_round(-0.6)
	_expect(not _t.shots_done.has("laps") and _t._round < 30.0, "to and fro makes no lap (%.0f degrees)" % _t._round)
	_round(-1.5)
	_expect(not _t.shots_done.has("laps"), "nor does the wrong way round")
	_round(1.9)
	_expect(not _t.shots_done.has("laps") and _t.has_target(), "not two laps yet")
	_round(0.2)
	_expect(_t.shots_done == ["hush", "laps"] and _t.stop == 3, "two laps")
	# The end: a stop, his count, the card, the pay.
	_at(_stop("konstytucji")["at"])
	_run(1.5)
	_expect(_t.stage == Tour.Stage.TALK and _hud.card == "" and _hud.status_title != "", "he counts down first, and the panel with its X is there")
	_hud.talking = true
	_run(12.0)
	_expect(_dlg.said.has("night_latarnik:end_look") and not _dlg.said.has("night_latarnik:end_wait") and _hud.card == "", "his next words and the card wait for the line on the screen")
	_hud.talking = false
	_run(6.0)
	_expect(_dlg.said.has("night_latarnik:end_wait") and _t.stage == Tour.Stage.DONE and _hud.card != "", "then the card")
	_expect(_night_is_on(), "the night lasts while the card is up")
	_expect(int(_t.last_result()["pay"]) == 180 + 2 * 25, "paid %s" % [_t.last_result()])
	_hud.press(0)
	_own_again("paid")
	# The second time: his other words and the smaller pay.
	_wal.jobs = {"night_tour": 1}
	await _get_in()
	_expect(_dlg.said.has("night_latarnik:hello_again"), "the second time he says something else")
	_to_end()
	_expect(int(_t.last_result()["pay"]) == 60, "the second time pays 60 (%s)" % [_t.last_result()])
	_hud.press(0)
	_own_again("paid again")
	_wal.jobs = {}


## The slow roll pays once it is long enough and the view stays to the end of the stretch; a pay note never reaches the next run.
func _slowly() -> void:
	await _get_in()
	_at(_stop("crosses")["at"], 50.0)
	_run(0.3)
	_at(Vector2(900, 900), 50.0)
	_run(0.3)
	var g := _stop("giants")
	var a := Tour.spot(g["at"])
	_roll(a, a.lerp(Tour.spot(g["out"]), 0.6), 15.0)
	_expect(_t.shots_done == ["slow"] and _t.stage == Tour.Stage.TASK and _t._view().has("look"), "paid, and the view stays on the giants")
	_t.abort()
	_own_again("given up with a pay note up")
	_t.start()
	_expect(_t._note_t == 0.0, "the next run starts without the old pay note")
	_t.abort()


## Past every place without its task, to the last stop's card.
func _to_end() -> void:
	for id: String in ["crosses", "giants", "zbawiciela"]:
		_at(_stop(id)["at"], 50.0)
		_run(0.3)
		_at(Vector2(900, 900), 50.0)
		_run(0.3)
	_at(_stop("konstytucji")["at"])
	_run(14.0)


func _give_up(how: String) -> void:
	if how == "pickup":
		_t.start()
		_at(Vector2(900, 900), 30.0)
		_run(1.0)
	elif how == "dip":
		_t.start()
		_at(_data["pickup"]["at"])
		_run(1.5)
		_expect(_t.stage == Tour.Stage.STOP and _hud.status_title != "", "the panel stays through the dip")
		for i in 3:
			await process_frame
	else:
		await _get_in()
		for id: String in ["crosses", "giants", "zbawiciela"]:
			_at(_stop(id)["at"], 0.0 if how == id else 50.0)
			_run(2.0 if how == id else 0.3)
			if how == id or (how == "laps" and id == "zbawiciela"):
				break
			_at(Vector2(900, 900), 50.0)
			_run(0.3)
		if how in ["talk", "card"]:
			_at(_stop("konstytucji")["at"])
			_run(3.0 if how == "talk" else 14.0)
	if how == "card":
		_hud.press(0)
	else:
		_expect(_t.phase == Tour.Phase.RUN, how + ": the drive was on")
		_t.abort()
	_own_again("given up at " + how)


## What the player picks on the way stays, and nothing of the night comes back over it.
func _own_pick() -> void:
	await _get_in()
	_weather.set_mode(Weather.M_RAIN)
	_tod.set_grade("neon")
	_radio.next()
	var picked := _radio.station
	_run(10.0)
	_expect(_weather.amount == 1.0 and _tod.lent_grade == "" and _tod.grade == "neon", "a pick on the way shows at once")
	_t.abort()
	_run(10.0)
	_expect(_weather.mode == Weather.M_RAIN and _weather.amount == 1.0, "the rain they picked stays")
	_expect(_tod.grade == "neon" and _radio.station == picked, "the colours and the station they picked stay")
	_weather.set_mode(Weather.M_CLEAR)
	_tod.set_grade("warsaw")
	_radio.tune(_station, true)


## A player on Showers: the borrowed rain ends too, and their next shower keeps its clock.
func _showers() -> void:
	_weather.set_mode(Weather.M_CHANGEABLE)
	_weather.gap = 40.0
	await _get_in()
	_expect(_night_is_on(), "Showers: the night's rain")
	_run(120.0)
	_expect(_night_is_on(), "Showers: it holds for the whole drive")
	_t.abort()
	_run(Weather.BLEND * 2.0 + 1.0)
	_expect(_weather.gap > 20.0 and _weather.gap < 41.0, "Showers: the wait goes on where it was (%.0f s)" % _weather.gap)
	_expect(_weather.amount == 0.0 and _weather.showers and _weather.mode == Weather.M_CHANGEABLE, "Showers: the rain is over (%.2f)" % _weather.amount)
