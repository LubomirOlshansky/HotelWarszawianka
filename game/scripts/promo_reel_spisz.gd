extends Node
## ŚPISZ? / MY NIE. Movie Maker, 30 fps, four seconds of preroll.
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Lamps := preload("res://scripts/spisz_lamps.gd")
const ROLL := 120
const LENGTH := 300
static var picture := -1

var _game: Node
var _building: ShaderMaterial
var _frames: Array
var _images := {}
var _textures := {}
var _settled := false
var _frozen := false


# Connected by boot before its deferred scene change. Count even during loading.
static func count_picture() -> void:
	picture += 1


static func make(map: Node3D, world: Node3D, game: Node, overcast: float) -> void:
	var rig := new()
	rig.name = "Spisz"
	rig.process_priority = 1000
	rig.process_mode = Node.PROCESS_MODE_ALWAYS
	rig._game = game
	rig._building = map.get("building_material") as ShaderMaterial
	world.add_child(rig)
	rig._prepare(overcast)


func _fail(reason: String) -> void:
	set_process(false)
	push_error("spisz: " + reason)
	get_tree().quit(1)


func _level(v: Variant) -> bool:
	return (v is float or v is int) and v >= 0 and v <= 100 and v == floorf(v)


func _row(row: Variant, width: int) -> bool:
	if not row is Array or row.size() != width:
		return false
	for value in row:
		if not _level(value):
			return false
	return true


func _valid(data: Variant) -> bool:
	if not data is Array or data.size() != LENGTH:
		return false
	for f in LENGTH:
		var d: Variant = data[f]
		if not d is Dictionary or d.get("f") != f or not d.get("warm") is bool:
			return false
		if not _level(d.get("palace")) or not _row(d.get("hotel"), 27):
			return false
		if not _row(d.get("msn"), 2) or not _row(d.get("lamps"), 9):
			return false
		for k: String in ["a", "b"]:
			if not d.get(k) is Array or d[k].size() != 7:
				return false
			for row in d[k]:
				if not _row(row, 34 if k == "a" else 30):
					return false
	return true


func _send(key: String, value: Variant) -> void:
	RenderingServer.global_shader_parameter_set(key, value)


func _linear(hex: String) -> Vector3:
	var c := Color(hex).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


func _mask(key: String, width: int, height: int) -> bool:
	var img := Image.create(width, height, false, Image.FORMAT_RF)
	if img == null or img.is_empty():
		return false
	var texture := ImageTexture.create_from_image(img)
	if texture == null or not texture.get_rid().is_valid():
		return false
	_images[key] = img
	_textures[key] = texture
	_send(key, texture)
	return true


func _front(k: String, rect: Vector4, ends: Vector4, cols: int, height: float, hue: String) -> bool:
	var span := Vector2(ends.z - ends.x, ends.w - ends.y)
	var axis := span.normalized()
	var rgb := _linear(hue)
	_send("ticker_rect_" + k, rect)
	_send("ticker_at_" + k, Vector4(ends.x, ends.y, axis.x, axis.y))
	_send("ticker_cell_" + k, Vector4(span.length() / cols, height, 4.6, 0))
	_send("ticker_txt_" + k, Vector4(cols, 7, 1, -1))
	_send("ticker_col_" + k, Vector4(rgb.x, rgb.y, rgb.z, 1))
	return _mask("ticker_mask_" + k, cols, 7)


func _prepare(overcast: float) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../art/spisz/frames.json").simplify_path()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not _valid(data):
		_fail("missing or invalid lighting score")
		return
	_frames = data
	if _building == null:
		_fail("no building material")
		return
	var flood: Variant = _building.get_shader_parameter("floodlit")
	if not flood is Vector4 or flood.z <= 0:
		_fail("missing Palace floodlight")
		return
	var a := _front("a", Vector4(-1471, -65, -1352, -23), Vector4(-1470.5, -24.4, -1352.7, -63.7), 34, 3.2, "#ffe0ad")
	var b := _front("b", Vector4(-1309, -114, -1204, -77), Vector4(-1308.6, -78.2, -1204.6, -112.6), 30, 3.3, "#ffe8c5")
	if not a or not b or not _mask("spisz_hotel", 27, 1):
		_fail("cannot allocate masks")
		return
	Lamps.bind_pools()
	_send("spisz_felt", _linear("#ffb461"))
	_send("spisz_museum", _linear("#f0f2ef"))
	_send("spisz_clouds", overcast)
	_send("spisz_on", true)
	print("spisz: flood ", flood, " overcast ", overcast)
	_play(posmod(picture - ROLL, LENGTH))


func _upload(key: String, rows: Array) -> void:
	var img: Image = _images[key]
	for r in img.get_height():
		for x in img.get_width():
			img.set_pixel(x, r, Color(float(rows[r][x]) * 0.01, 0, 0))
	var texture: ImageTexture = _textures[key]
	texture.update(img)


func _play(f: int) -> void:
	var d: Dictionary = _frames[f]
	_upload("ticker_mask_a", d["a"])
	_upload("ticker_mask_b", d["b"])
	_upload("spisz_hotel", [d["hotel"]])
	_send("spisz_f", float(d["a"][5][27]) * 0.01)
	_send("spisz_glass", _linear("#fff0d5" if f < 195 else "#ffe0ad"))
	_send("spisz_hue_h", _linear("#ffd69f" if d["warm"] else "#fff5e5"))
	_send("spisz_msn", Vector2(d["msn"][0], d["msn"][1]) * 0.01)
	var lamps: Array = d["lamps"]
	for k in 3:
		var i := k * 3
		_send("spisz_l%d" % k, Vector3(lamps[i], lamps[i+1], lamps[i+2]) * 0.01)
	_building.set_shader_parameter("flood_mode", 0)
	_building.set_shader_parameter("flood_cycle", 0.0)
	_building.set_shader_parameter("flood_gain", float(d["palace"]) * 0.01)
	_building.set_shader_parameter("clock_hands", Vector2(PI / 2, 0))


func _freeze() -> void:
	var t: float = _game.tod.now_utc()
	var local := Time.get_datetime_dict_from_unix_time(int(t) + TimeOfDay.warsaw_offset(t))
	var stamp := Time.get_datetime_string_from_datetime_dict(local, true)
	print("spisz: Warsaw ", stamp, " viewport ", _game.sv.size, " shrink ", _game.view.stretch_shrink)
	if stamp != "2026-10-14 03:00:00" or _game.sv.size != Vector2i(1080, 1920) or _game.view.stretch_shrink != 1:
		_fail("wrong local time or render size")
		return
	if _game.streamer != null and _game.streamer.prebuilt:
		_fail("stale baked sectors")
		return
	# Keep the viewport drawing and the rig running, stop actors and physics.
	get_tree().paused = true
	_frozen = true


func _process(_delta: float) -> void:
	if not _settled and picture >= ROLL - 35 and _game._started:
		if _game.streamer != null:
			_game.streamer.finish_view(_game.cam_focus, _game.cam)
		_settled = true
	if not _frozen and picture >= ROLL - 5:
		if not _settled or picture >= ROLL:
			_fail("city missed preroll")
			return
		_freeze()
	var f := posmod(picture - ROLL, LENGTH)
	_play(f)
	if picture in [119, 120, 195, 330, 345, 375, 419, 420]:
		print("spisz: n=%d f=%d palace=%d" % [picture, f, _frames[f]["palace"]])
