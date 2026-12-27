extends SceneTree
## The Palace of Culture's event lighting (palace_lights.gd, data/palace_lights.json, F 2026-11-07):
## every row parses (a known pattern, two colours, a date range or nth weekday), the calendar picks
## the right row on known dates (11 November white over red, 31 October Halloween, gold through the rest of October,
## New Year across the year's end, the parade on the third Saturday of June 2027, gold on an
## ordinary night), a night after midnight still belongs to the evening's date, and the shader
## has the uniforms main.gd sets. On an ordinary night the whole Palace glows warm gold, tower
## included (F, 18 Dec 2026: #1622 tinted the tower cool white): every colour literal in the shader's
## `palace_night` is warm (red >= green >= blue, red > blue) and nothing there greys the stone. Prints `check_palace_lights: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_palace_lights.gd

const Lights := preload("res://scripts/palace_lights.gd")


func _init() -> void:
	var bad: Array[String] = []
	for e: Dictionary in Lights.events():
		var id := str(e.get("id", "?"))
		if not Lights.MODES.has(str(e.get("pattern", ""))):
			bad.append("%s: unknown pattern %s" % [id, e.get("pattern")])
		for k: String in ["a", "b"]:
			if not Color.html_is_valid(str(e.get(k, ""))):
				bad.append("%s: colour %s is not a colour" % [id, k])
		if not e.has("nth_weekday") and (str(e.get("from", "")).length() != 5 or str(e.get("to", "")).length() != 5):
			bad.append("%s: no MM-DD range" % id)
	if Lights.events().size() < 10:
		bad.append("only %d events" % Lights.events().size())
	var want := {
		[2026, 11, 11]: "independence", [2026, 10, 31]: "halloween", [2026, 10, 12]: "",
		[2026, 12, 31]: "new_year", [2027, 1, 1]: "new_year", [2027, 6, 19]: "parade", [2027, 6, 12]: "",
		[2026, 7, 10]: "", [2026, 8, 1]: "uprising", [2026, 12, 24]: "christmas",
	}
	for d: Array in want:
		var got := str(Lights.for_date(int(d[0]), int(d[1]), int(d[2])).get("id", ""))
		if got != str(want[d]):
			bad.append("%d-%02d-%02d: %s, want %s" % [d[0], d[1], d[2], got if got != "" else "gold", want[d] if want[d] != "" else "gold"])
	# While the calendar is off (F, 2026-12-27) the game shows gold on every one of those dates.
	for d: Array in want:
		if not Lights.CALENDAR_ON and not Lights.tonight(int(d[0]), int(d[1]), int(d[2])).is_empty():
			bad.append("%d-%02d-%02d: the calendar is off, but the Palace is not gold" % d)
	var late: Array = Lights.night_of({"year": 2026, "month": 11, "day": 12, "hour": 2, "minute": 30, "second": 0})
	if late != [2026, 11, 11]:
		bad.append("02:30 on 12 November belongs to %s, want 2026-11-11" % [late])
	# The calendar is the real one: a game clock dated to Friday 25 December must not keep
	# Christmas on the Palace on the 27th; --date= (shots) keeps the game's date.
	var game := {"year": 2026, "month": 12, "day": 25, "hour": 21, "minute": 0, "second": 0}
	var utc := Time.get_unix_time_from_datetime_string("2026-12-27T20:00:00")
	if Lights.lights_night(game, 0, utc) != [2026, 12, 27]:
		bad.append("the Palace's lights follow the game clock's date, not the real one")
	if Lights.lights_night(game, 20261225, utc) != [2026, 12, 25]:
		bad.append("--date= no longer sets the Palace's lights")
	var src := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	bad.append_array(_events_keep_shape(src))
	for u: String in ["flood_mode", "flood_a", "flood_b", "flood_cycle"]:
		if not ("uniform" in src and src.contains(u)):
			bad.append("building.gdshader has no %s" % u)
	bad.append_array(_nightly_warm(src))
	print("palace lights: %d events" % Lights.events().size())
	if bad.is_empty():
		print("check_palace_lights: OK")
		quit(0)
	else:
		for b in bad:
			print("  " + b)
		print("check_palace_lights: FAIL")
		quit(1)


## The ordinary-night Palace light must stay warm: each vec3 colour literal in `palace_night`
## has red >= green >= blue (and red above blue), and the stone is never mixed towards grey.
func _nightly_warm(src: String) -> Array[String]:
	var out: Array[String] = []
	var at := src.find("vec3 palace_night(")
	if at < 0:
		return ["building.gdshader has no palace_night (update this check with the new nightly light)"]
	var end := src.find("\n}\n", at)
	var body := src.substr(at, end - at)
	var lit := RegEx.create_from_string("vec3\\(\\s*([0-9.]+)\\s*,\\s*([0-9.]+)\\s*,\\s*([0-9.]+)\\s*\\)")
	var n := 0
	for m in lit.search_all(body):
		var r := float(m.get_string(1))
		var g := float(m.get_string(2))
		var b := float(m.get_string(3))
		n += 1
		if not (r >= g and g >= b and r > b):
			out.append("palace_night: %s is not a warm colour (Palace must glow gold at night)" % m.get_string())
	if n == 0:
		out.append("palace_night: no colour literals found")
	if body.contains("luma") or RegEx.create_from_string("vec3\\(\\s*[a-z_]+\\s*\\)").search(body) != null:
		out.append("palace_night: mixes the stone towards grey (the tower reads white)")
	return out


## An event night is lit through the ordinary night's lamps and ribs (palace_night), so the
## walls keep their shape: the colours once had a flat wash of their own, far over full strength.
func _events_keep_shape(src: String) -> Array[String]:
	var at := src.find("vec3 floodlight(")
	var body := src.substr(at, src.find("\n}\n", at) - at) if at >= 0 else ""
	var lamps := body.find("palace_night(")
	var gel := body.find("strength * EVENT_GAIN")
	if lamps < 0 or gel < lamps:
		return ["floodlight: event colours are not lit through palace_night (flat walls)"]
	return []
