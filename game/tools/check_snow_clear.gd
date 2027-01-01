extends SceneTree
## The snow job's real Activity, weather and wallet, on flat ground with the two parallel parts stood in.
## Run with --headless --path game --script res://tools/check_snow_clear.gd --quit-after 1200 -- --nosave.

const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const Fakes := preload("res://tools/fakes.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const Settings := preload("res://scripts/settings.gd")
const SnowClear := preload("res://scripts/snow_clear.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Weather := preload("res://scripts/weather.gd")
const OWN := "coupe"


class Tractor extends CharacterBody3D:
	var model := OWN
	var blade_up := false
	var parked := false

	func set_model(id: String) -> void:
		model = id

	func blade_segment() -> Array:
		if model != SnowClear.MODEL or blade_up:
			return []
		var left := to_global(Vector3(-1.5, 0.0, -2.5))
		var right := to_global(Vector3(1.5, 0.0, -2.5))
		return [Vector2(left.x, left.z), Vector2(right.x, right.z)]


class Field extends RefCounted:
	var area: PackedVector2Array
	var holes: Array
	var zone: PackedVector2Array
	var load := 0.0
	var share := 0.0
	var lifts := 0
	var pushes := 0
	var mid := Vector2.INF

	static func make(polygon: PackedVector2Array, masked: Array) -> Field:
		var field := Field.new()
		field.area = polygon
		field.holes = masked
		return field

	func set_dump(value: PackedVector2Array) -> void:
		zone = value

	func push(left: Vector2, right: Vector2) -> void:
		pushes += 1
		mid = (left + right) * 0.5

	func lift() -> void:
		lifts += 1

	func cleared_share() -> float:
		return share

	func leftovers(_max_n := 12) -> Array:
		return [area[2]]


class Surface extends Node3D:
	var patches: Array
	var wall := 0.0
	var floor_y := INF

	func setup(_field: RefCounted, ground: Callable) -> void:
		floor_y = ground.call(0.0, 0.0)

	func highlight(points: Array) -> void:
		patches = points

	func load_wall(_left: Vector2, _right: Vector2, load: float) -> void:
		wall = load


var _bad: Array[String] = []
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Wallet
var _weather: Weather
var _settings: Settings
var _soft: SoftThings
var _tractor: Tractor
var _director: Activities
var _q: SnowClear
var _air := false
var _free := true


func _initialize() -> void:
	_check.call_deferred()


func _expect(ok: bool, why: String) -> void:
	if not ok:
		_bad.append(why)


func _check() -> void:
	_open()
	_admission()
	_plow()
	_payout()
	_bot()
	_weather_choice()
	_world.free()
	if _bad.is_empty():
		print("check_snow_clear: OK")
	else:
		for problem: String in _bad:
			print("FAIL: ", problem)
		print("check_snow_clear: FAIL")
	quit(0 if _bad.is_empty() else 1)


func _open() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_weather = Weather.new()
	_settings = Settings.new()
	_tractor = Tractor.new()
	_soft = SoftThings.new()
	var map := Fakes.FlatMap.new()
	for n: Node in [_hud, _wallet, _weather, _tractor, _soft, map]:
		_world.add_child(n)
	_wallet.persistent = false
	_wallet.car = OWN
	_settings.persistent = false
	var flags := preload("res://scripts/dev_flags.gd").new()
	_weather.setup(flags, _settings, func() -> bool: return false)
	_weather.set_process(false)
	_soft.set_physics_process(false)
	_director = Activities.new()
	_director.wallet = _wallet
	_director.world_free = func() -> bool: return _free
	var ctx := preload("res://scripts/game_ctx.gd").new()
	ctx.flags = flags
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.weather = _weather
	ctx.soft_things = _soft
	ctx.map = map
	ctx.car = _tractor
	ctx.vehicle = func() -> Array: return [_tractor.global_position, 0.0, _air, 0.0]
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_tractor.global_position = at
		_tractor.rotation.y = yaw
	_q = SnowClear.new()
	_q.field_script = Field
	_q.surface_script = Surface
	_expect(_q.install(ctx), "part C installs with the planned interfaces")
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_director.add(_q)
	_q.joined(ctx)


func _admission() -> void:
	for date: int in [20261130, 20270301, 20270701]:
		_q._date = date
		_expect(_q.quest_entries().is_empty(), "no summer quest outside the season on %d" % date)
	_expect((_hud.markers.marks_of(MapMarkers.Layer.SERVICE)["at"] as PackedVector2Array).is_empty(), "the out-of-season map pin is gone")
	for date: int in [20261201, 20270228, 20280229]:
		_q._date = date
		_expect(_q.quest_entries().size() == 1, "calendar admits %d" % date)
	_q._date = 20270701
	_weather.set_season(Weather.SEASON_WINTER)
	var rows := _q.quest_entries()
	var jobs := QuestBook._jobs(rows, _q._start, "", _wallet.jobs)
	_expect(jobs.size() == 1 and jobs[0]["id"] == "job_snow_clear", "winter opens the side job all year")
	var pins: PackedVector2Array = _hud.markers.marks_of(MapMarkers.Layer.SERVICE)["at"]
	_expect(pins.size() == 1 and pins[0] == _q._start and rows[0]["at"] == _q._start, "QUESTS and the map lead to the same circle")
	_expect(not QuestLines.pin_reached(MapTrack.start_pin(rows[0]), _q._start + Vector2(16.0, 0.0)),
			"the route stays pinned until the game reaches the actual start circle")
	_weather.set_season(Weather.SEASON_SUMMER)
	_q._date = 20270101
	_q._put_car()
	_air = true
	_q._idle_tick(1.0)
	_expect(not _hud.pill_shown(_q.tag), "a helicopter cannot take the tractor")
	_air = false
	_free = false
	_q._idle_tick(1.0)
	_expect(not _hud.pill_shown(_q.tag), "another activity holds the offer")
	_free = true
	_q._idle_tick(1.0)
	_expect(_hud.pill_shown(_q.tag) and _q._mark.visible, "start circle and context button are up")
	_hud.context_pressed.emit(_q.tag)
	_expect(_q.phase == Activity.Phase.OFFER and _hud.body_en.contains("85%"), "the bilingual offer explains the goal")
	_hud.press(1)
	_expect(_q.idle() and _tractor.model == OWN and _weather.season == Weather.SEASON_SUMMER,
			"declining leaves no loans and the circle can be tried again")


func _plow() -> void:
	_weather.set_mode(Weather.M_CHANGEABLE)
	_weather._start_phase(Weather.BUILD, 10.0)
	_weather._frame(5.0)
	_weather.snow = 0.27  # A road-snow driving override predates the loan.
	_weather.xmas = false
	var before := _weather_state()
	var balance := _wallet.zl
	var save_before := _wallet._save_config().encode_to_text()
	var car_in_bay := SoftThings.Parked.new()
	# The first west-row bay in road_objects.json's mdm_carpark point fixes.
	car_in_bay.bay.origin = Vector3(-540.81, 0.0, 1306.45)
	car_in_bay.id = SoftThings.car_id(car_in_bay.bay.origin.x, car_in_bay.bay.origin.z)
	car_in_bay.xf.origin = car_in_bay.bay.origin + Vector3.RIGHT * 3.0
	car_in_bay.state = SoftThings.MOVED
	_soft._car_of[car_in_bay.id] = car_in_bay
	_soft._off_bay.append(car_in_bay)
	_q.starts.aim(_q._start, _q.tag)
	_q._idle_tick(1.0)
	_expect(_q.phase == Activity.Phase.RUN and _tractor.model == SnowClear.MODEL and not _q.grounded().is_empty(),
			"a chosen start begins with the tractor and holds the helicopter")
	_expect(_weather.season == Weather.SEASON_WINTER and _weather.wet == 0.0 and _settings.season == Weather.SEASON_SUMMER,
			"the weather loan changes the road and leaves Settings alone")
	_expect(not _weather.xmas, "borrowed snow does not change the Christmas calendar")
	var field := _q._field as Field
	var surface := _q._surface as Surface
	_expect(field.holes.size() > 20 and Geometry2D.is_point_in_polygon(_q._dump_at, field.zone) and surface.floor_y == 0.0,
			"the authored cars and furniture cut holes and the dump is handed to the field")
	_expect(_soft._pinned_bays.is_valid() and car_in_bay.xf == car_in_bay.bay
			and not _soft._start_slide(car_in_bay, Vector2.RIGHT, 4.0, 0.0),
			"cars pushed before the run return to their authored bays and cannot slide again during the job")
	_weather._frame(5.0)
	field.load = 0.95
	_q._run_tick(1.0)
	var blade := _tractor.blade_segment()
	_expect(field.pushes == 1 and field.mid.is_equal_approx((blade[0] + blade[1]) * 0.5)
			and surface.wall == field.load and _q.target_arrow(), "the moving blade, loaded wall and dump pointer use the planned interfaces")
	var lifts := field.lifts
	_tractor.blade_up = true
	_q._run_tick(0.3)
	_expect(field.lifts > lifts and surface.wall == 0.0, "an unavailable blade breaks the sweep and hides the wall")
	_tractor.blade_up = false
	_q._run_tick(0.3)
	lifts = field.lifts
	_tractor.global_position.x += 15.0
	_q._run_tick(0.3)
	_expect(field.lifts > lifts, "a relocation lifts before it can clear a line across the car park")
	_expect(_wallet._save_config().encode_to_text() == save_before, "a save in mid-run contains no borrowed vehicle or job progress")
	_director.abort()
	_expect(_q.idle() and _tractor.model == OWN and _weather_state() == before and _wallet.zl == balance
			and not _wallet.keep.has(SnowClear.KEEP) and not _soft._pinned_bays.is_valid(),
			"the kit's abort returns the car, weather and floor with no payout")
	_expect(not surface.visible and _q._field == null and not _q.has_target() and _hud.status.is_empty(),
			"no wall, surface, status or target from the aborted run")
	_director.abort()


func _payout() -> void:
	_q._idle_tick(1.0)
	_hud.context_pressed.emit(_q.tag)
	_hud.press(0)
	var field := _q._field as Field
	var surface := _q._surface as Surface
	var balance := _wallet.zl
	var writes := _wallet.write_count()
	field.share = 0.849
	_q._run_tick(600.0)
	_expect(_q.phase == Activity.Phase.RUN and not _hud.pill_shown(_q.tag) and _wallet.zl == balance,
			"no clock ends the job and progress below 85% cannot claim pay")
	field.share = 0.85
	_q._run_tick(0.3)
	_expect(_hud.pill_shown(_q.tag) and _hud.count == "85%" and not surface.patches.is_empty(),
			"85% reveals the last patches and offers a choice to finish")
	_hud.context_pressed.emit(_q.tag)
	_hud.context_pressed.emit(_q.tag)
	var kept: Dictionary = _wallet.keep[SnowClear.KEEP]
	_expect(kept["percent"] == 85 and kept["stars"] == 2 and kept["runs"] == 1 and _wallet.write_count() == writes + 1,
			"the reward and two-star result bank once before the receipt")
	_expect(_wallet.zl > balance and _wallet.jobs[SnowClear.KEEP] == 1 and _hud.card_close() == 1,
			"the receipt has a payout, an AGAIN button and a close button")
	_hud.press(0)
	_hud.press(0)
	var next := _q._field as Field
	_expect(next != field and not surface.visible and next.share == 0.0 and _tractor.model == SnowClear.MODEL
			and _weather.season == Weather.SEASON_WINTER and kept["runs"] == 1, "AGAIN starts fresh with the same loans")
	next.share = 1.0
	_q._run_tick(0.3)
	kept = _wallet.keep[SnowClear.KEEP]
	_expect(kept["percent"] == 100 and kept["stars"] == 3 and kept["runs"] == 2 and _wallet.write_count() == writes + 2,
			"100% banks the third star with no extra claim press")
	_hud.press_card_close()
	_expect(_q.idle() and _tractor.model == OWN and _weather.season == Weather.SEASON_SUMMER,
			"the receipt's ✕ returns the loans")


func _bot() -> void:
	_q._flag = "bot"
	_q._date = 20270701
	_q._dev_start()
	var field := _q._field as Field
	var end := _q._bot_route[-1]
	for i: int in 2400:
		if _q._bot_next == _q._bot_route.size():
			break
		_q._step_bot(0.1)
		_q._sweep_blade()
	_expect(_q._bot_next == _q._bot_route.size() and field.pushes > 200 and field.mid.distance_to(end) < 0.1,
			"the test driver follows the aisle with its real blade calls and no score shortcut")
	_q._run_tick(0.3)
	_expect(not _q._done and _q._bot_next == 0 and _q._bot_route[-1] == _q._dump_at,
			"a sweep below 85% sends the bot after missed patches and back to the dump")
	for i: int in 800:
		if _q._bot_next == _q._bot_route.size():
			break
		_q._step_bot(0.1)
		_q._sweep_blade()
	field.share = 0.92
	_q._run_tick(0.3)
	var best: Dictionary = _wallet.keep[SnowClear.KEEP]
	_expect(_hud.card_is(_q) and best["stars"] == 3 and best["runs"] == 3,
			"the bot banks a passing result at the final waypoint and preserves the better record")
	_hud.press_card_close()


func _weather_choice() -> void:
	_q._flag = "go"
	_q._dev_start()
	_weather.set_season(Weather.SEASON_WINTER)
	_director.abort()
	_expect(_weather.season == Weather.SEASON_WINTER and _settings.season == Weather.SEASON_WINTER,
			"a new season chosen during play wins over the loan")
	_q._dev_start()
	_director.abort()
	_expect(_weather.season == Weather.SEASON_WINTER, "a winter player keeps winter after the job")
	_weather.set_season(Weather.SEASON_SUMMER)
	_q._dev_start()
	_weather.set_mode(Weather.M_CLEAR)
	_director.abort()
	_expect(_weather.mode == Weather.M_CLEAR and _weather.season == Weather.SEASON_SUMMER,
			"a new weather mode also wins over the loan")


func _weather_state() -> Array:
	return [_weather.season, _weather.mode, _weather.amount, _weather.wet, _weather.snow,
		_weather.snow_cover, _weather.trees_now, _weather.xmas, _weather.state, _weather.phase, _weather._pt, _weather.gap]
