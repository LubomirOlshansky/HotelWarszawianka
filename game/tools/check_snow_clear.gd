extends SceneTree
## The snow job's real Activity, vehicle, weather and wallet, on flat ground.
## Run with --headless --path game --script res://tools/check_snow_clear.gd --quit-after 1200 -- --nosave.

const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const Car := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const FullMap := preload("res://scripts/full_map.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const Settings := preload("res://scripts/settings.gd")
const SnowClear := preload("res://scripts/snow_clear.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Weather := preload("res://scripts/weather.gd")
const OWN := "tt"


class Tractor extends Car:
	var blade_up := false

	func blade_edge() -> Vector4:
		return Vector4.ZERO if blade_up else super()


class SnowHud extends Fakes.Hud:
	var full_map: FullMap
	var arrows_layout := false


class SnowMap extends Fakes.FlatMap:
	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false

	func drive_height(_x: float, _z: float, _near_y: float) -> float:
		return 0.0


class Game extends "res://scripts/main.gd":
	var map_entries: Array

	func _fill_map_list(entries: Array) -> void:
		map_entries = entries


class Sounds extends Fakes.Sfx:
	func tram_bell(at: Vector3) -> void:
		play_at("tram_bell", at)


class Field extends RefCounted:
	var area: PackedVector2Array
	var holes: Array
	var zone: PackedVector2Array
	var load := 0.0
	var dumped := 0.0
	var fresh_cut := 0
	var share := 0.0
	var patches: Array
	var lifts := 0
	var pushes := 0
	var mid := Vector2.INF
	var next_load := -1.0

	static func make(polygon: PackedVector2Array, masked: Array, _cell: float, _clearance: float) -> Field:
		var field := Field.new()
		field.area = polygon
		field.holes = masked
		field.reset()
		return field

	func reset() -> void:
		share = 0.0
		load = 0.0
		dumped = 0.0
		fresh_cut = 0
		patches = [area[2], area[3]]

	func set_dump(value: PackedVector2Array) -> void:
		zone = value

	func push(left: Vector2, right: Vector2) -> void:
		pushes += 1
		mid = (left + right) * 0.5
		if next_load >= 0.0:
			if next_load == 0.0:
				dumped += load
			load = next_load
			next_load = -1.0

	func lift() -> void:
		lifts += 1

	func cleared_share() -> float:
		return share

	func needs_cut(at: Vector2) -> bool:
		return patches.has(at)

	func top_patch() -> Vector2:
		return patches[0] if not patches.is_empty() else Vector2.INF


class Surface extends Node3D:
	var patches: Array
	var wall := 0.0
	var floor_y := INF

	func setup(_field: RefCounted, ground: Callable) -> void:
		floor_y = ground.call(0.0, 0.0)

	func reset() -> void:
		patches.clear()
		wall = 0.0

	func highlight(points: Array) -> void:
		patches = points

	func load_wall(_left: Vector2, _right: Vector2, load: float) -> void:
		wall = load


var _bad: Array[String] = []
var _world: Node3D
var _hud: SnowHud
var _wallet: Wallet
var _weather: Weather
var _settings: Settings
var _soft: SoftThings
var _sfx: Fakes.Sfx
var _tractor: Tractor
var _director: Activities
var _q: SnowClear
var _game: Game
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
	await _bot()
	_weather_choice()
	_game.tod.free()
	_game.free()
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
	_hud = SnowHud.new()
	_hud.full_map = FullMap.new()
	_hud.add_child(_hud.full_map)
	_wallet = Wallet.new()
	_weather = Weather.new()
	_settings = Settings.new()
	_tractor = Tractor.new()
	_soft = SoftThings.new()
	_sfx = Sounds.new()
	var map := SnowMap.new()
	for n: Node in [_hud, _wallet, _weather, _tractor, _soft, _sfx, map]:
		_world.add_child(n)
	_tractor.set_physics_process(false)
	_tractor.set_model(OWN)
	_tractor.set_character(_settings.character, _settings.handling == 1)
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
	ctx.sfx = _sfx
	ctx.soft_things = _soft
	ctx.map = map
	ctx.car = _tractor
	ctx.vehicle = func() -> Array: return [_tractor.global_position, _tractor.forward_speed, _air, 0.0]
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_tractor.relocate(Transform3D(Basis(Vector3.UP, yaw), at))
	_q = SnowClear.new()
	_expect(_q.install(ctx), "the mission installs")
	for resource: String in [SnowClear.FIELD, SnowClear.SURFACE, SnowClear.DRESSING,
			"res://shaders/snow_field.gdshader", "res://scripts/tractor.gd"]:
		_expect(not ResourceLoader.has_cached(resource), "%s stays unloaded at install" % resource)
	_q.field_script = Field
	_q.surface_script = Surface
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_director.add(_q)
	_q.joined(ctx)
	_game = Game.new()
	_game.hud = _hud
	_game.map = map
	_game.wallet = _wallet
	_game.car = _tractor
	_game.weather = _weather
	_game.settings = _settings
	_game.tod = Game.TimeOfDay.new()
	_game.activities = _director
	_game._wire_full_map()


func _admission() -> void:
	for date: int in [20261130, 20270301, 20270701]:
		_q._date = date
		_expect(_q.quest_entries().is_empty(), "no summer quest outside the season on %d" % date)
	_expect((_hud.markers.marks_of(MapMarkers.Layer.SERVICE)["at"] as PackedVector2Array).is_empty(), "the out-of-season map pin is gone")
	for date: int in [20261201, 20270228, 20280229]:
		_q._date = date
		_expect(_q.quest_entries().size() == 1, "calendar admits %d" % date)
	_q._date = 20270701
	_hud.full_map._choose_season()
	var mark_id := "%s:%s" % [SnowClear.KEEP, SnowClear.KEEP]
	_expect(_game.map_entries.size() == 1 and _hud.markers.has(mark_id),
			"the winter map toggle updates QUESTS and the pin synchronously")
	var rows := _q.quest_entries()
	var jobs := QuestBook._jobs(rows, _q._start, "", _wallet.jobs)
	_expect(jobs.size() == 1 and jobs[0]["id"] == "job_snow_clear", "winter opens the side job all year")
	var pins: PackedVector2Array = _hud.markers.marks_of(MapMarkers.Layer.SERVICE)["at"]
	_expect(pins.size() == 1 and pins[0] == _q._start and rows[0]["at"] == _q._start, "QUESTS and the map lead to the same circle")
	_expect(not QuestLines.pin_reached(MapTrack.start_pin(rows[0]), _q._start + Vector2(16.0, 0.0)),
			"the route stays pinned until the game reaches the actual start circle")
	_hud.full_map._choose_season()
	_expect(_game.map_entries.is_empty() and not _hud.markers.has(mark_id),
			"the summer map toggle removes the out-of-season job and pin synchronously")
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
	var owned_pose := Transform3D(Basis(Vector3.UP, 0.7), _tractor.position + Vector3(0.6, 0, 0.2))
	_tractor.relocate(owned_pose)
	var car_in_bay := SoftThings.Parked.new()
	# The first west-row bay in road_objects.json's mdm_carpark point fixes.
	car_in_bay.bay.origin = Vector3(-540.81, 0.0, 1306.45)
	car_in_bay.id = SoftThings.car_id(car_in_bay.bay.origin.x, car_in_bay.bay.origin.z)
	car_in_bay.xf.origin = car_in_bay.bay.origin + Vector3.RIGHT * 3.0
	car_in_bay.state = SoftThings.MOVED
	var moved_pose := car_in_bay.xf
	_soft._car_of[car_in_bay.id] = car_in_bay
	_soft._off_bay.append(car_in_bay)
	var tow_id := SoftThings.car_id(-540.75, 1303.53)
	var towed_pose := Transform3D(Basis(Vector3.UP, 0.3), Vector3(-544.0, 0.0, 1302.5))
	_soft._car_rest[tow_id] = [towed_pose, true]
	_q.starts.aim(_q._start, _q.tag)
	_q._idle_tick(1.0)
	_expect(_q.phase == Activity.Phase.RUN and _tractor.model == SnowClear.MODEL and not _q.grounded().is_empty(),
			"a chosen start begins with the tractor and holds the helicopter")
	_expect(_weather.season == Weather.SEASON_WINTER and _weather.wet == 0.0 and _settings.season == Weather.SEASON_SUMMER,
			"the weather loan changes the road and leaves Settings alone")
	_expect(_game._settings_state()["season"] == Weather.SEASON_SUMMER, "Settings shows the saved summer during the winter loan")
	_expect(not _weather.xmas, "borrowed snow does not change the Christmas calendar")
	var field := _q._field as Field
	var surface := _q._surface as Surface
	_expect(field.holes.size() > 20 and Geometry2D.is_point_in_polygon(_q._dump_at, field.zone) and surface.floor_y == 0.0,
			"the authored cars and furniture cut holes and the dump is handed to the field")
	_expect(_soft._pinned_bays.is_valid() and car_in_bay.xf == car_in_bay.bay
			and not _soft._start_slide(car_in_bay, Vector2.RIGHT, 4.0, 0.0),
			"cars pushed before the run return to their authored bays and cannot slide again during the job")
	_expect(not _soft._car_rest.has(tow_id), "a towed car's sector can load into its original bay during the loan")
	_weather._frame(5.0)
	field.next_load = 0.78
	field.fresh_cut = 1
	_tractor.position += Vector3.FORWARD * 0.15
	_q._run_tick(1.0)
	var blade := _tractor.blade_segment()
	_expect(field.pushes == 2 and field.mid.is_equal_approx((blade[0] + blade[1]) * 0.5)
			and surface.wall == field.load and _q.target_arrow(), "the moving blade, loaded wall and dump pointer use the planned interfaces")
	_expect(_hud.toasts_en.back().contains("filling") and _sfx.played.back()[0] == "wiper_rub" and not _q._first_bite,
			"the first cut scrapes and the dump warning sounds before capacity")
	var sounds := _sfx.played.size()
	_q._run_tick(0.1)
	_expect(_sfx.played.size() == sounds, "the blade doesn't play the scrape every frame")
	_q._run_tick(0.65)
	_expect(field.pushes == 2 and _sfx.played.size() == sounds, "an unchanged blade does no sweep or sound work")
	_tractor.position += Vector3.FORWARD * 0.15
	_q._run_tick(0.1)
	_expect(_sfx.played.size() == sounds + 1, "continuous fresh cutting repeats the quiet scrape")
	field.fresh_cut = 0
	field.next_load = 0.0
	_tractor.position += Vector3.FORWARD * 0.15
	_q._run_tick(0.3)
	_expect(surface.wall == 0.0 and _hud.toasts_en.back().contains("Snow dumped") and _sfx.played.back()[0] == "lift_ding",
			"unloading at the dump gives words and a sound as the heap empties")
	sounds = _sfx.played.size()
	_q._run_tick(1.0)
	_expect(_sfx.played.size() == sounds, "an empty blade neither scrapes nor plays a second unload")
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
	_game._remember_on = true
	_game._started = true
	_game._remember_frame(6.0)
	_game._remember_frame(0.0, true)
	var saved := _wallet.resume_spot()
	_expect(saved.size() == 3 and (saved[0] as Vector3).distance_to(owned_pose.origin) < 0.01
			and is_equal_approx(float(saved[1]), 0.7) and _wallet.car == OWN and not _wallet.keep.has(SnowClear.KEEP),
			"periodic and forced saves keep the owned car's position and heading during the loan")
	_game._remember_on = false
	_game._started = false
	_director.abort()
	_expect(_q.idle() and _tractor.model == OWN and _weather_state() == before and _wallet.zl == balance
			and not _wallet.keep.has(SnowClear.KEEP) and not _soft._pinned_bays.is_valid(),
			"the kit's abort returns the car, weather and floor with no payout")
	_expect(not surface.visible and _q._field == null and not _q.has_target() and _hud.status.is_empty(),
			"no wall, surface, status or target from the aborted run")
	_expect(_tractor.global_transform.is_equal_approx(owned_pose) and car_in_bay.xf == moved_pose
			and car_in_bay.state == SoftThings.MOVED and _soft._off_bay.has(car_in_bay),
			"abort restores the owned car and the previously pushed car's poses")
	_expect(_soft._car_rest.get(tow_id, []) == [towed_pose, true, true], "release restores the unloaded towed car and its visibility")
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
	var first: Vector2 = field.patches[0]
	_expect(_hud.pill_shown(_q.tag) and _hud.count == "85%" and surface.patches == [first]
			and _q.target_position() == Vector3(first.x, 0.0, first.y) and _q.target_arrow(),
			"85% points to exactly one patch and offers a choice to finish")
	field.patches.reverse()
	_q._run_tick(0.3)
	_expect(surface.patches == [first], "the arrow stays put while that patch has fresh snow")
	field.patches.erase(first)
	_q._run_tick(0.3)
	_expect(surface.patches == field.patches and _q.target_arrow_min_distance() < 12, "the arrow advances once the patch is cut")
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
	_expect(next == field and _q._surface == surface and surface.visible and surface.patches.is_empty()
			and next.share == 0.0 and _tractor.model == SnowClear.MODEL
			and _weather.season == Weather.SEASON_WINTER and kept["runs"] == 1, "AGAIN starts fresh with the same loans")
	next.share = 0.969
	_q._run_tick(0.3)
	_expect(not _q._done, "96.9% stays short of the third star")
	next.share = 0.97
	_q._run_tick(0.3)
	kept = _wallet.keep[SnowClear.KEEP]
	_expect(kept["percent"] == 97 and kept["stars"] == 3 and kept["runs"] == 2 and _wallet.write_count() == writes + 2,
			"97% banks the third star with the actual percentage and no claim press")
	_hud.press_card_close()
	_expect(_q.idle() and _tractor.model == OWN and _weather.season == Weather.SEASON_SUMMER,
			"the receipt's ✕ returns the loans")


func _bot() -> void:
	_q.field_script = null
	_q.surface_script = null
	_q._flag = "bot"
	_q._date = 20270701
	_q._dev_start()
	# Use the worksite's actual footprints as solid obstacles on the test floor.
	var obstacles := StaticBody3D.new()
	obstacles.set_meta(&"solid", &"landmark")
	_world.add_child(obstacles)
	for hole: PackedVector2Array in _q._holes.slice(0, -2):  # The snowman and chair are dressing.
		var shape := ConvexPolygonShape3D.new()
		var points := PackedVector3Array()
		for p: Vector2 in hole:
			var local := p - hole[0]
			points.append(Vector3(local.x, 0.0, local.y))
			points.append(Vector3(local.x, 1.2, local.y))
		shape.points = points
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(hole[0].x, 0.0, hole[0].y)
		obstacles.add_child(collider)
	await physics_frame
	await physics_frame
	var field := _q._field
	var step := 1.0 / 60.0
	var max_step := 0.0
	var max_yaw := 0.0
	var sideways_time := 0.0
	var max_sideways_time := 0.0
	var start := _tractor.position
	var bite_travel := INF
	_tractor.snow = 1.0
	for i: int in 24000:
		var before := _tractor.position
		var yaw := _tractor.rotation.y
		_q.hold_car(_tractor)
		_tractor._physics_process(step)
		_q._run_tick(step)
		var motion := _tractor.position - before
		max_step = maxf(max_step, motion.length())
		max_yaw = maxf(max_yaw, absf(angle_difference(yaw, _tractor.rotation.y)))
		# A grazing collision can deflect the car briefly. It must settle back onto its heading.
		var heading := _tractor.transform.basis
		var sideways := absf(motion.dot(heading.x)) > maxf(0.015, absf(motion.dot(heading.z)))
		sideways_time = sideways_time + step if sideways else 0.0
		max_sideways_time = maxf(max_sideways_time, sideways_time)
		if not is_finite(bite_travel) and field.cleared_share() > 0.0:
			bite_travel = _tractor.position.distance_to(start)
		if _q._done:
			break
	_expect(bite_travel < 0.15, "the first pull through fresh snow cuts within %.2f m" % bite_travel)
	_expect(_tractor.unsticks == 0 and max_step < _tractor.top_speed() * step + 0.01
			and max_sideways_time < 0.25 and max_yaw < 0.08,
			"the bot drives smoothly (step %.3f m, sideways %.2f s, turn %.2f rad per step)" %
			[max_step, max_sideways_time, max_yaw])
	var best: Dictionary = _wallet.keep[SnowClear.KEEP]
	_expect(_hud.card_is(_q) and best["stars"] == 3 and best["runs"] == 3 and field.cleared_share() >= SnowClear.THIRD_STAR,
			"the bot banks the third star on the real field (%.2f%%, waypoint %d/%d at %s)" %
			[field.cleared_share() * 100.0, _q._bot_next, _q._bot_route.size(), _tractor.position])
	_expect(field.dumped > 0.0, "the bot unloads on the real dump polygon")
	for key: String in _q._gags:
		var words := SnowClear._words(key)
		_expect(_hud.toasts_en.count(str(words[1])) == 1, "the bot sees the %s joke once" % key)
	print("snow bot: %.2f%% cleared, first bite after %.2f m, longest sideways motion %.2f s" %
		[field.cleared_share() * 100.0, bite_travel, max_sideways_time])
	obstacles.free()
	_hud.press_card_close()


func _weather_choice() -> void:
	_q._flag = "go"
	_q._dev_start()
	_game._on_setting("season", Weather.SEASON_WINTER)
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
