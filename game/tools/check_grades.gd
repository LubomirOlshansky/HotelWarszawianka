extends SceneTree
## The colour looks (scripts/grades.gd, F 2026-11-15) against time_of_day.gd's base looks:
##   - Settings' three looks (SETTING) and every name in NAMES resolve to day, dusk and night;
##   - a look overrides only keys the base looks or the neutral grade have, with the same type
##     (a mistyped key would be merged in and never read; a wrong type breaks the blend);
##   - "classic" overrides nothing and its grade values are the neutral ones (the picture before
##     2026-11-15, exactly); unknown names fall back to it;
##   - "warsaw" is Natural by day and night with Golden's dusk;
##   - the DEV page's night looks (NIGHT_LOOKS, DEV_NIGHT) are all in NAMES, change only the night
##     and keep Natural's day and Golden's dusk; their film values stay in range (colour 0.4..1.2,
##     mist, halation and the moon path 0..1, grain under 0.1, the extra vignette under 0.4);
##   - the values stay in the range the post pass was tuned for (contrast 0.8..1.4, the pivot
##     above 0, lift under 0.06, the shoulder 0..1, glow at most 1: Low has no glow at all).
## Prints `check_grades: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_grades.gd

const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Weather := preload("res://scripts/weather.gd")
const Tiers := preload("res://scripts/tiers.gd")


func _initialize() -> void:
	var problems: Array[String] = []
	var base: Array = TimeOfDay.LOOKS
	for name: String in Grades.SETTING:
		if name not in Grades.NAMES:
			problems.append("SETTING's %s is not in NAMES" % name)
	for name: String in Grades.NAMES:
		var over: Array = Grades.looks_of(name)
		if name != "warsaw" and name != "taco" and not Grades.LOOKS.has(name) and not Grades.NIGHT_LOOKS.has(name):
			problems.append("%s has no entry in LOOKS" % name)
			continue
		if over.size() != 3:
			problems.append("%s has %d looks, not day, dusk and night" % [name, over.size()])
			continue
		var looks: Array = Grades.apply(base, name)
		for i in 3:
			for key: String in over[i]:
				var ref = base[i].get(key, Grades.NEUTRAL.get(key))
				if ref == null:
					problems.append("%s[%d] overrides '%s', which no look has" % [name, i, key])
				elif typeof(ref) != typeof(over[i][key]):
					problems.append("%s[%d] '%s' is not the base's type" % [name, i, key])
			var look: Dictionary = looks[i]
			if look.size() != base[i].size() + Grades.NEUTRAL.size():
				problems.append("%s[%d] has %d keys, the base and the grade have %d" % [name, i, look.size(), base[i].size() + Grades.NEUTRAL.size()])
			var lift: Vector3 = look["g_lift"]
			if look["g_contrast"] < 0.8 or look["g_contrast"] > 1.4 or look["g_pivot"] <= 0.0 \
					or maxf(lift.x, maxf(lift.y, lift.z)) > 0.06 or look["g_shoulder"] < 0.0 or look["g_shoulder"] > 1.0 \
					or look["glow"] > 1.0:
				problems.append("%s[%d] has a grade value out of range" % [name, i])
			if look["g_sat"] < 0.4 or look["g_sat"] > 1.2 or look["g_mist"] < 0.0 or look["g_mist"] > 1.0 \
					or look["g_halation"] < 0.0 or look["g_halation"] > 1.0 or look["moon_path"] < 0.0 or look["moon_path"] > 1.0 \
					or look["g_grain"] < 0.0 or look["g_grain"] > 0.1 or look["g_vignette"] < 0.0 or look["g_vignette"] > 0.4:
				problems.append("%s[%d] has a film value out of range" % [name, i])
	for i in 3:
		var classic: Dictionary = Grades.apply(base, "classic")[i]
		var unknown: Dictionary = Grades.apply(base, "no such look")[i]
		for key: String in base[i]:
			if classic[key] != base[i][key] or unknown[key] != base[i][key]:
				problems.append("classic[%d] changes '%s'" % [i, key])
		for key: String in Grades.NEUTRAL:
			if classic[key] != Grades.NEUTRAL[key]:
				problems.append("classic[%d] grades the image ('%s')" % [i, key])
	if Grades.looks_of("warsaw") != [Grades.LOOKS["natural"][0], Grades.LOOKS["golden"][1], Grades.LOOKS["natural"][2]]:
		problems.append("warsaw is not Natural with Golden's dusk")
	var warsaw: Array = Grades.looks_of("warsaw")
	for name: String in Grades.NIGHT_LOOKS:
		if name not in Grades.NAMES or name not in Grades.DEV_NIGHT:
			problems.append("night look %s is not in NAMES and DEV_NIGHT" % name)
		var over: Array = Grades.looks_of(name)
		if over[0] != warsaw[0] or over[1] != warsaw[1]:
			problems.append("night look %s changes the day or the dusk" % name)
	if Grades.DEV_NIGHT.size() != Grades.NIGHT_LOOKS.size() + 1 or Grades.DEV_NIGHT[0] != "":
		problems.append("DEV_NIGHT is not the Settings look then every NIGHT_LOOKS name")
	var taco: Array = Grades.looks_of("taco")
	if taco[0] != warsaw[0] or taco[1] != warsaw[1] or taco[2]["g_sat"] >= 1.0 or taco[2]["g_mist"] <= 0.0 \
			or "taco" not in Grades.SETTING:
		problems.append("taco is not Natural by day and dusk with the reel's night grade, or is not in Settings")
	var keys: Array = Grades.TACO_NIGHT.keys()
	keys.sort()
	if keys != ["g_contrast", "g_gain", "g_grain", "g_halation", "g_lift", "g_mist", "g_pivot", "g_rod", "g_sat",
			"g_shoulder", "g_vignette", "tone_amount", "tone_light", "tone_shadow"]:
		problems.append("TACO_NIGHT's key set changed: %s" % str(keys))
	for key: String in Grades.TACO_NIGHT:
		if Grades.NIGHT_LOOKS["film_rain"][key] != Grades.TACO_NIGHT[key]:
			problems.append("taco's %s is not the reel's grade B (film_rain)" % key)
	if Grades.SETTING[0] != "warsaw":
		problems.append("the default look (SETTING[0]) is %s, not warsaw" % Grades.SETTING[0])
	_check_moon_rain(problems)
	for p in problems:
		printerr("check_grades: %s" % p)
	if problems.is_empty():
		print("check_grades: OK (%d looks, Settings offers %s)" % [Grades.NAMES.size(), ", ".join(Grades.SETTING)])
	quit(0 if problems.is_empty() else 1)


## Full rain extinguishes the moon on every tier. Only the falling streaks thin out.
func _check_moon_rain(problems: Array[String]) -> void:
	var ground := FileAccess.get_file_as_string("res://shaders/ground.gdshader")
	var tod := FileAccess.get_file_as_string("res://scripts/time_of_day.gd")
	if not ProjectSettings.has_setting("shader_globals/moon_path") or not ground.contains("global uniform float moon_path;") \
			or not tod.contains('global_shader_parameter_set("moon_path", look["moon_path"])'):
		problems.append("the active grade must supply the river's moon path")
	var weather := Weather.new()
	weather.post = ShaderMaterial.new()
	weather.post.shader = load("res://shaders/post.gdshader")
	weather.set_state(Weather.RAIN, true)
	for tier in Tiers.QUALITY.size():
		weather.density = Tiers.value(tier, "rain")
		weather.refresh()
		if weather.amount != 1.0 or not is_equal_approx(weather.post.get_shader_parameter("rain_density"), weather.density):
			problems.append("%s: full rain and falling streak density are out of sync" % Tiers.NAMES[tier])
		# The daylight veil is the rain's, the same on every tier (lighting review 2026-12-13).
		if not is_equal_approx(weather.post.get_shader_parameter("rain"), 1.0):
			problems.append("%s: the rain veil must not scale with the tier's streak density" % Tiers.NAMES[tier])
	weather.free()
	if not FileAccess.get_file_as_string("res://scripts/weather.gd").contains('global_shader_parameter_set("rain", amount)') \
			or not ground.contains("global uniform float rain;") or not ground.contains("moon_path * (1.0 - rain)"):
		problems.append("the moon must fade with global rain, independent of the tier's streak density")
