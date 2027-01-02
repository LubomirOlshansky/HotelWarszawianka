extends "res://scripts/activity.gd"
## Plow the Plac Konstytucji car park in a borrowed NIEDŹWIEDŹ 330 (snow-clearing plan, 2027-01-01).
## The activity owns admission, the loans and the receipt. SnowField and SnowSurface own the snow.

const DialogueTable := preload("res://scripts/dialogue.gd")
const Furniture := preload("res://scripts/furniture_models.gd")
const Lang := preload("res://scripts/lang.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MdmSquare := preload("res://scripts/mdm_square.gd")
const MdmLandmarks := preload("res://scripts/landmarks/shared.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Weather := preload("res://scripts/weather.gd")

const PLACE := "res://data/snow_clear.json"
const OBJECTS := "res://data/road_objects.json"
const FIELD := "res://scripts/snow_field.gd"
const SURFACE := "res://scripts/snow_surface.gd"
const DRESSING := "res://scripts/snow_clear_dressing.gd"
const KEEP := "snow_clear"
const PILL := "snow_clear"
const MODEL := "tractor"
const COLOUR := Color("#a8e0f3")
const DARK := Color("#264559")
const DUMP_COLOUR := Color("#ffc473")
const PASS := 0.85
const THIRD_STAR := 0.97
const DUMP_SOON := 0.75
const CLEARANCE := 1.5  # Half the 3 m cutting edge, around obstacles and inside the border.
const POLL := 0.2
const SCRAPE_GAP := 0.65
const BLADE_JUMP := 4.0
const RESULT_CLOSE := 1
const BOT_SPEED := 5.0
const BOT_SWATH := 2.5
const LOST := 30.0  # metres past the car park at which the arrow to the dump zone comes on

var field_script: Script
var surface_script: Script
var _place: Dictionary
var _flag := ""
var _date := 0
var _weather: Weather
var _soft: Node
var _sfx: Node
var _place_car: Callable
var _start := Vector2.ZERO
var _heading := 0.0
var _area := PackedVector2Array()
var _dump := PackedVector2Array()
var _dump_at := Vector2.ZERO
var _bounds := Rect2()
var _holes: Array = []
var _parked_bays: Dictionary
var _world: Node3D
var _dressing: Node3D
var _field: RefCounted
var _surface: Node3D
var _own_model := ""
var _lent_winter := false
var _last_blade := Vector2.INF
var _last_edge := Vector4.ZERO
var _last_y := INF
var _poll := 0.0
var _patch := Vector2.INF
var _first_bite := true
var _scrape_wait := 0.0
var _on_map := false
var _mark_name := ""
var _spots_ready := false
var _done := false
var _gags: Dictionary
var _told: Dictionary
var _bot_route := PackedVector2Array()
var _bot_next := 0
var _bot_back_from := Vector2.INF


func install(ctx: GameCtx) -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACE))
	if not data is Dictionary:
		push_error("snow_clear.gd: missing or invalid mission data")
		return false
	super(ctx)
	_place = data
	_flag = ctx.flags.snow_clear_flag
	_date = ctx.flags.live_date
	_weather = ctx.weather as Weather
	_soft = ctx.soft_things
	_sfx = ctx.sfx
	_place_car = ctx.place_car
	car = ctx.car
	vehicle = ctx.vehicle
	tag = KEEP
	name = "SnowClear"
	colour = COLOUR
	dark = DARK
	is_job = true
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	log_on = _flag != ""
	_start = _point(_place["start"])
	var direction := _point(_place["toward"]) - _start
	_heading = atan2(-direction.x, -direction.y)
	var right := PackedVector2Array()
	for strip: Array in _place["strips"]:
		_area.append(_point(strip[0]))
		right.append(_point(strip[1]))
	right.reverse()
	_area.append_array(right)
	_bounds = Rect2(_area[0], Vector2.ZERO)
	for p: Vector2 in _area:
		_bounds = _bounds.expand(p)
	for pair: Array in _place["dump"]:
		var p := _point(pair)
		_dump.append(p)
		_dump_at += p
	_dump_at /= _dump.size()
	_gags = _place["gags"]
	return true


func setup(world: Node3D) -> void:
	super(world)
	_world = world
	hud.context_pressed.connect(_context_pressed)
	_weather.season_changed.connect(func(_season: int) -> void: _refresh_mark())


func joined(_ctx: GameCtx) -> void:
	_refresh_mark()
	if _flag != "":
		get_tree().create_timer(1.5).timeout.connect(_dev_start)


## The real Warsaw calendar governs the summer offer, including leap day.
static func winter_date(ymd: int) -> bool:
	var md := ymd % 10000
	return md >= 1201 or (md >= 101 and md <= 229)


func _available() -> bool:
	return _flag != "" or _weather.season == Weather.SEASON_WINTER or winter_date(_date if _date > 0 else Weather._today())


func _refresh_mark() -> void:
	var on := _available()
	var label := _label("name")
	if on == _on_map and label == _mark_name:
		return
	_on_map = on
	_mark_name = label
	hud.markers.put_all(tag, [{"key": tag, "layer": MapMarkers.Layer.SERVICE, "at": _start,
			"colour": colour, "group": tag, "extra": {"name": label}}] if on else [])


func quest_entries() -> Array:
	_refresh_mark()
	var words := _words("name")
	return [QuestLines.entry(tag, tag, QuestLines.Line.CAR, str(words[0]), str(words[1]), _start, colour)] if _on_map else []


func quest_name() -> Array:
	return _words("name") if phase == Phase.RUN else []


func _idle_tick(dt: float) -> void:
	_poll -= dt
	if _poll > 0.0:
		return
	_poll = POLL
	_refresh_mark()
	var v: Array = vehicle.call()
	var at := _start if _on_map and not bool(v[2]) and _xz(v[0]).distance_to(_start) < 150.0 			and not circle_hidden(_start) else Vector2.INF
	if at.is_finite():
		if _mark == null or not _mark.visible:
			set_mark(_at(at), StartCircle.R, colour)
	elif _mark != null:
		_mark.visible = false
	circle_tick(at, PILL, _words("pill"))


func _context_pressed(who: String) -> void:
	if who != PILL or not hud.pill_shown(PILL):
		return
	if phase == Phase.RUN:
		if not _done and _field.cleared_share() >= PASS:
			_result_card()
		return
	if phase != Phase.IDLE:
		return
	var v: Array = vehicle.call()
	var p := _xz(v[0])
	if _available() and not bool(v[2]) and p.distance_to(_start) <= StartCircle.R and absf(float(v[1])) < StartCircle.STANDS 			and not starts.elsewhere(_start, p, tag) and str(start_blocker.call()) == "":
		hud.hide_pill()
		starts.rest(_start)
		enter_circle(_start, false)


func _dev_start() -> void:
	if phase != Phase.IDLE:
		return
	if str(start_blocker.call()) != "" or bool(vehicle.call()[2]):
		get_tree().create_timer(1.0).timeout.connect(_dev_start)
		return
	starts.rest(_start)
	start()


func _offer_card() -> Dictionary:
	return {"title": _words("name"), "body": _words("offer")} if _available() else {}


## Nothing lent is written to the wallet or settings. A close in the middle has no run to resume.
func _begin() -> void:
	if not _available() or bool(vehicle.call()[2]):
		finish("unavailable")
		return
	if hud.pill_shown(PILL):
		hud.hide_pill()
	if field_script == null:
		field_script = load(FIELD)
	if surface_script == null:
		surface_script = load(SURFACE)
	_prepare_spots()
	_own_model = car.model
	car.set_model(MODEL)
	if car.model != MODEL:
		push_error("snow_clear.gd: the borrowed tractor is unavailable")
		finish("unavailable")
		return
	_lent_winter = _weather.borrow_winter()
	if _soft != null:
		_soft.pin_parked(_parked_in_worksite)
	if _mark != null:
		_mark.visible = false  # the blue start ring would read as a second dump zone
	_reset_try()


## Build the snow holes from the same parked bays, lamp plinths and bollard spans the city uses.
func _prepare_spots() -> void:
	if _spots_ready:
		return
	_spots_ready = true
	var objects: Variant = JSON.parse_string(FileAccess.get_file_as_string(OBJECTS))
	if not objects is Dictionary or not objects.get("point_fixes", {}).has("mdm_carpark"):
		push_error("snow_clear.gd: no MDM parked car positions")
	else:
		for row: Array in objects["point_fixes"]["mdm_carpark"]["parked"]:
			var at := _point(row)
			if not _bounds.grow(3.0).has_point(at):
				continue
			_parked_bays[SoftThings.car_id(at.x, at.y)] = true
			var basis := Basis(Vector3.UP, float(row[2]))
			var corners := PackedVector2Array()
			for p: Vector3 in [Vector3(-1.06, 0, -2.26), Vector3(1.06, 0, -2.26), Vector3(1.06, 0, 2.26), Vector3(-1.06, 0, 2.26)]:
				corners.append(at + _xz(basis * p))
			_holes.append(corners)
	for at: Vector2 in MdmLandmarks.MDM_CANDELABRAS:
		if _bounds.grow(Furniture.CANDELABRA_PLINTH).has_point(at):
			_holes.append(_round_hole(at, Furniture.CANDELABRA_PLINTH, 8, -0.35))
	for span: Array in MdmSquare.BOLLARD_SPANS:
		for i: int in int(span[2]):
			var at: Vector2 = (span[0] as Vector2).lerp(span[1], float(i) / maxi(1, int(span[2]) - 1))
			if _bounds.grow(4.0).has_point(at):
				_holes.append(_round_hole(at, 0.4, 6))
	_holes.append(_round_hole(_point(_gags["snowman"]), 0.68, 8))
	_holes.append(_round_hole(_point(_gags["chair"]), 0.44, 8))


func _parked_in_worksite(at: Vector2) -> bool:
	return _parked_bays.has(SoftThings.car_id(at.x, at.y))


## AGAIN resets the snow in place, sharing the worksite mask, sampled heights and draw buffers.
func _reset_try() -> void:
	_done = false
	_told = {}
	if _field == null:
		_field = field_script.make(_area, _holes, 0.5, CLEARANCE)
		_field.set_dump(_dump)
		_surface = surface_script.new()
		_world.add_child(_surface)
		_surface.setup(_field, _surface_height)
		_dressing = load(DRESSING).new()
		_world.add_child(_dressing)
		_dressing.setup(_gags, _surface_height, _bounds.grow(4.0))
	else:
		_field.reset()
		_surface.reset()
		_dressing.reset()
	_put_car()
	_first_bite = true
	_scrape_wait = 0.0
	_sweep_blade(0.0)
	set_target(_dump_at, false, _at(_dump_at), 2.3)
	_beacon.recolour(DUMP_COLOUR)
	_poll = 0.0
	_patch = Vector2.INF
	_bot_next = 0
	_bot_back_from = Vector2.INF
	_bot_route = _sweep_route() if _flag == "bot" or autopilot else PackedVector2Array()
	_progress(0.0)


func _run_tick(dt: float) -> void:
	if _done:
		return
	_sweep_blade(dt)
	_poll -= dt
	if _poll > 0.0:
		return
	_poll = POLL
	var share: float = _field.cleared_share()
	var end_of_passes := not _bot_route.is_empty() and _bot_next == _bot_route.size()
	if share >= THIRD_STAR:
		_result_card()
		return
	if end_of_passes:
		_bot_cleanup()
	if share >= PASS and not _field.needs_cut(_patch):
		_patch = _field.top_patch()
		if _patch.is_finite():
			_surface.highlight([_patch])
			set_target(_patch, false, _at(_dump_at), 2.3)
	_progress(share)
	_jokes()


func _sweep_blade(dt: float) -> void:
	_scrape_wait -= dt
	var edge: Vector4 = car.blade_edge()
	var position: Vector3 = car.global_position
	if edge == _last_edge and position.y == _last_y:
		return
	_last_edge = edge
	_last_y = position.y
	if edge == Vector4.ZERO or position.y > _surface_height(position.x, position.z) + 1.1:
		if _last_blade.is_finite():
			_lift_blade()
		return
	var left := Vector2(edge.x, edge.y)
	var right := Vector2(edge.z, edge.w)
	var mid := (left + right) * 0.5
	if _last_blade.distance_squared_to(mid) > BLADE_JUMP * BLADE_JUMP:
		_field.lift()
	var carried: float = _field.load
	var dumped: float = _field.dumped
	_field.push(left, right)
	_surface.load_wall(left, right, _field.load)
	_last_blade = mid
	if _field.fresh_cut > 0 and _scrape_wait <= 0.0:
		if _sfx != null:
			_sfx.play_at("wiper_rub", _at(mid), 5.0 if _first_bite else -1.0)
		_scrape_wait = SCRAPE_GAP
		if _first_bite:
			Access.buzz(35, 0.3)
			_first_bite = false
	if carried > 0.0 and _field.dumped > dumped:
		if _sfx != null:
			_sfx.play("lift_ding", 2.0)
		Access.buzz(60, 0.68)
		_toast("unloaded")
	elif carried < DUMP_SOON and _field.load >= DUMP_SOON:
		_toast("dump")


func _lift_blade() -> void:
	_field.lift()
	_last_blade = Vector2.INF
	_surface.load_wall(Vector2.ZERO, Vector2.ZERO, 0.0)


func _progress(share: float) -> void:
	var eligible := share >= PASS
	if eligible and not hud.pill_shown(PILL) and hud.pill_free_for(PILL):
		var claim := _words("claim")
		hud.show_pill(str(claim[0]), str(claim[1]), PILL)
	elif not eligible and hud.pill_shown(PILL):
		hud.hide_pill()
	var hint := "last" if eligible else "plow"
	if not eligible and _field.load >= DUMP_SOON:
		hint = "full" if _field.load >= 1.0 else "dump"
	var percent := floori(share * 100.0 + 0.0001)
	status(_label("pill"), "%d%%" % percent, "", _words(hint), share, colour)  # the heap on the blade shows how full it is


## Give each sighting a few metres of lead-in, so it happens in the driver's view.
func _jokes() -> void:
	var at := _xz(car.global_position)
	var forward := _ahead(car)
	if car.forward_speed < 0.3:
		return
	for key: String in _gags:
		if _told.has(key):
			continue
		var point := _point(_gags[key])
		var to := point - at
		var ahead := to.dot(forward)
		if ahead < 3.0 or ahead > 11.0 or absf(to.cross(forward)) > ahead * 0.75:
			continue
		_told[key] = true
		if key == "tram" and _sfx != null:
			_sfx.tram_bell(_at(point))
		if key == "slippers":
			_dressing.show_owner()
		_toast(key)
		break


func _toast(key: String) -> void:
	var words := _words(key)
	hud.toast(str(words[0]), str(words[1]))


## Bank once before the card. The best percentage and stars survive a lower-scoring rematch.
func _result_card() -> void:
	_done = true
	_lift_blade()
	_surface.highlight([])
	hide_status()
	clear_target()
	if hud.pill_shown(PILL):
		hud.hide_pill()
	var share: float = _field.cleared_share()
	var perfect := share >= THIRD_STAR
	var percent := floori(share * 100.0 + 0.0001)
	var stars := 3 if perfect else 2
	var saved: Variant = wallet.keep.get(KEEP)
	var old: Dictionary = saved if saved is Dictionary else {}
	var pay: Dictionary = _place["pay"]
	var zl := int(pay["two_stars"]) + (int(pay["three_stars_bonus"]) if perfect else 0)
	wallet.hold_save()
	wallet.keep_set(KEEP, {"percent": maxi(percent, int(old.get("percent", 0))),
			"stars": maxi(stars, int(old.get("stars", 0))), "runs": int(old.get("runs", 0)) + 1})
	pay_and_bank(zl, int(pay["respect"]), tag)
	wallet.release_save()
	card_ticket = {"big": _label("score") % [percent, stars], "lines": [[_words("pay"), "+" + Wallet.money(zl)]], "body": true}
	hud.cue("win")
	show_card(_words("name"), _words("perfect" if perfect else "passed"), PackedStringArray(["%s|%s" % _words("again"), "OK"]))
	_log("result: %d%%, %d stars, %d zl" % [percent, stars, zl])


func _put_card() -> void:
	super()
	if _done:
		hud.set_card_close(RESULT_CLOSE)


func _card_pressed(index: int) -> void:
	if index == 0:
		_reset_try()
	else:
		finish()


func _auto_button() -> int:
	return -1  # Keep the result visible for unattended test runs and screenshots.


## The kit's end owns the cards and marks. Here only the field and the things lent are returned.
func _ended() -> void:
	if _own_model.is_empty():
		return
	if hud.pill_shown(PILL):
		hud.hide_pill()
	_clear_try()
	_done = false
	var pose: Transform3D = car.resume_pose()
	car.set_model(_own_model)
	_own_model = ""
	if _lent_winter:
		_weather.give_back_season()
		_lent_winter = false
	if _soft != null:
		_soft.pin_parked(Callable())
	_place_car.call(pose.origin, pose.basis.get_euler().y)
	_refresh_mark()


func _clear_try() -> void:
	if _surface != null:
		_surface.hide()
		_surface.queue_free()
		_surface = null
	if _dressing != null:
		_dressing.hide()
		_dressing.queue_free()
		_dressing = null
	_field = null
	_last_blade = Vector2.INF


func _put_car() -> void:
	_place_car.call(Vector3(_start.x, _surface_height(_start.x, _start.y), _start.y), _heading)
	_last_blade = Vector2.INF
	_last_edge = Vector4.ZERO
	_last_y = INF


func grounded() -> Array:
	return _words("grounded") if phase == Phase.RUN else []


func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if not _done:
		_lift_blade()
		_put_car()
	return true


func _quit_words() -> Array:
	return _words("quit")


func stop_spot() -> Vector3:
	return Vector3.INF  # The load is dropped on the move.


func target_by_road() -> bool:
	return false


func target_arrow() -> bool:
	return has_target() and (_patch.is_finite() or _field.load >= DUMP_SOON
			or not _bounds.grow(LOST).has_point(_xz(car.global_position)))  # far off, the arrow is the way back


func target_arrow_min_distance() -> int:
	return 2 if _patch.is_finite() else super()


func hold_car(c: Node) -> void:
	if phase != Phase.RUN:
		return
	if _done:
		c.parked = true
	elif not _bot_route.is_empty():
		_hold_wheel(c)


func drive_player() -> bool:
	return phase == Phase.RUN and not _bot_route.is_empty()


## A deterministic test driver follows overlapping passes along the authored aisle. Its blade
## still goes through the same field and receipt code as the player's. Leave the result up.
func _sweep_route() -> PackedVector2Array:
	var strips: Array = _place["strips"]
	var width := 0.0
	for strip: Array in strips:
		width = maxf(width, _point(strip[0]).distance_to(_point(strip[1])))
	var lanes := maxi(2, ceili((width - 2.0 * CLEARANCE) / BOT_SWATH))
	var route := PackedVector2Array()
	var forward := _ahead(car)
	for pass_index: int in lanes:
		# Start in the middle. Skipping a lane gives room to turn at each end.
		var shift := pass_index / (lanes / 2) if lanes % 2 == 0 else 0
		var lane := (lanes / 2 + 2 * pass_index + shift) % lanes
		var share := float(lane) / (lanes - 1)
		for i: int in range(1 if pass_index == 0 else 0, strips.size()):
			var index := i if pass_index % 2 == 0 else strips.size() - 1 - i
			var strip: Array = strips[index]
			var lo := _point(strip[0])
			var hi := _point(strip[1])
			var across := (hi - lo).normalized() * (CLEARANCE + 0.7)
			var point := (lo + across).lerp(hi - across, share)
			if index == strips.size() - 1:
				point -= forward * 3.0  # Turn in the gap in the east row. The blade extends past the tractor.
			route.append(point)
	return route


## After the passes, drive to the largest remaining patches.
func _bot_cleanup() -> void:
	_bot_route.clear()
	_bot_next = 0
	var patch: Vector2 = _field.top_patch()
	if patch.is_finite():
		_bot_leg(_xz(car.global_position), patch)


## Along the aisle between targets, following its bends around the parked rows.
func _bot_leg(from: Vector2, to: Vector2) -> void:
	var forward := Vector2(-sin(_heading), -cos(_heading))
	var along := to.dot(forward) > from.dot(forward)
	var sign_along := 1.0 if along else -1.0
	var strips: Array = _place["strips"]
	for i: int in strips.size():
		var strip: Array = strips[i if along else strips.size() - 1 - i]
		var mid := _point(strip[0]).lerp(_point(strip[1]), 0.5)
		if (mid - from).dot(forward) * sign_along > 0.5 and (to - mid).dot(forward) * sign_along > 0.5:
			_bot_route.append(mid)
	_bot_route.append(to)


## Use the same wheel and gas as the player. Ease off for the headland turns.
func _hold_wheel(c: Node) -> void:
	c.target_dir = Vector3.ZERO
	c.braking = false
	c.throttle = 0.0
	c.steer = 0.0
	if _bot_next >= _bot_route.size():
		return
	var at := _xz(c.global_position)
	var to := _bot_route[_bot_next] - at
	if to.length_squared() < 1.15 * 1.15:
		_bot_next += 1
		if _bot_next == _bot_route.size():
			return
		to = _bot_route[_bot_next] - at
	var forward := _ahead(c)
	var angle := forward.angle_to(to)
	var nose := Vector3(forward.x, 0.0, forward.y)
	# Make a three-point turn if the nose is about to run out of room.
	if not _bot_back_from.is_finite() and absf(angle) > 0.45 and c.test_move(c.global_transform, nose * 0.7):
		_bot_back_from = at
	if _bot_back_from.is_finite():
		if at.distance_squared_to(_bot_back_from) < 2.25 and not c.test_move(c.global_transform, -nose * 0.25):
			c.steer = clampf(angle * 2.2, -1.0, 1.0)
			c.braking = c.forward_speed > -1.8
			return
		_bot_back_from = Vector2.INF
	c.steer = clampf(-angle * 2.2, -1.0, 1.0)
	var speed := lerpf(BOT_SPEED, 1.3, smoothstep(0.12, 1.2, absf(angle)))
	c.throttle = speed / c.top_speed()


static func _ahead(c: Node3D) -> Vector2:
	return Vector2(-sin(c.rotation.y), -cos(c.rotation.y))


func _surface_height(x: float, z: float) -> float:
	return map.ground_height(x, z)


func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, _surface_height(p.x, p.y), p.y)


static func _round_hole(at: Vector2, radius: float, sides: int, yaw := 0.0) -> PackedVector2Array:
	var loop := PackedVector2Array()
	for i: int in sides:
		loop.append(at + _xz(Basis(Vector3.UP, yaw) * Furniture.fixture_rim(i, sides, radius, 0.0)))
	return loop


static func _point(pair: Array) -> Vector2:
	return Vector2(float(pair[0]), float(pair[1]))


static func _xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


static func _words(key: String) -> Array:
	return DialogueTable.words(KEEP, key)


static func _label(key: String) -> String:
	var words := _words(key)
	return Lang.pick(str(words[0]), str(words[1]))
