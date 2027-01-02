extends SceneTree
## Random rain showers (weather.gd, F 2026-12-05), headless, no map: weather.gd stepped with a
## fake clock (seeded, 10 steps a second) and no look attached:
##   1. Changeable: the first shower waits FIRST, then each one rises (onset, build), holds near its
##      peak and fades to 0; peaks inside PEAK/DOWNPOUR; 3-4.5 min each; gaps inside GAP; the
##      streets wet with it and stay wet after it (dry within ~2 min); rain ~8-25 % of 4 hours;
##   2. `state` turns Rain and back with its margin, never flickering inside one shower;
##   3. a hold (an activity) keeps a due shower from starting, and fades one that is on;
##   4. Clear and Rain never schedule one; the settings row keeps the mode;
##   5. the flags: a test run gets no showers, --showers=now starts one, --weather= forces,
##      and --wet-hold keeps two independent values through weather changes;
##   6. the season (Settings „Pora roku", F 2026-12-14): Lato has no snow anywhere; Zima covers the
##      city, makes the road snowy, bares the trees, lets snow fall and turns a shower into thicker
##      snow with no rain streaks; back to Lato clears all of it and gives the trees their look back;
##      the row keeps the choice and --season=winter pins it;
##   7. the filming rain (film_rain.gd, `film`) takes the flat streaks off the picture, stays off
##      through a quality change, and does so only when asked (F 2026-12-22);
##   8. the filming splash (film_splash.gd): the same water at 30 and 240 frames a second, none
##      while the car stands or on a dry street.
## Prints "check_showers: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_showers.gd

const Weather := preload("res://scripts/weather.gd")
const Fakes := preload("res://tools/fakes.gd")
const DT := 0.1

var problems: Array[String] = []


class FakeFlags:
	extends RefCounted
	var showers_flag := ""
	var showers_log := false
	var showers_auto := true
	var weather_forced := false
	var start_weather := 0
	var wet_hold := Vector2.INF
	var season := ""
	var snow_road := -1.0
	var winter_cover := -1.0


class FakeSettings:
	extends RefCounted
	var weather := 0
	var season := 0


## Counts requests to re-apply the time-of-day look.
class LookCounter extends Node:
	var calls := 0

	func set_weather(_amount: float) -> void:
		calls += 1


func _initialize() -> void:
	var digest := _changeable()
	_hold()
	_modes()
	_flags()
	_drying_look()
	_film()
	await process_frame  # the splash needs its _ready
	_film_splash()
	await _season()
	_xmas()
	if problems.is_empty():
		print("check_showers: OK (%s)" % digest)
		quit(0)
	else:
		for p in problems:
			print("check_showers: FAIL ", p)
		quit(1)


func _make(flags: FakeFlags = null, settings: FakeSettings = null) -> Weather:
	var w: Weather = Weather.new()
	w.setup(flags if flags != null else FakeFlags.new(), settings if settings != null else FakeSettings.new(),
			func() -> bool: return false)
	w.rng.seed = 7
	w.gap = w.rng.randf_range(Weather.FIRST.x, Weather.FIRST.y)
	return w


func _changeable() -> String:
	var w := _make()
	if not w.showers or w.mode != Weather.M_CHANGEABLE:
		problems.append("a normal launch with a fresh settings file is not Changeable")
	var first := w.gap
	var t := 0.0
	var rain_t := 0.0
	var showers: Array[Dictionary] = []
	var cur := {}
	var last_end := -1.0
	var gaps: Array[float] = []
	var flips := 0
	var prev_state := w.state
	var prev_phase := w.phase
	var dry_after := -1.0
	while t < 4.0 * 3600.0:
		w._frame(DT)
		t += DT
		if w.amount > 0.0:
			rain_t += DT
		if w.state != prev_state:
			flips += 1
			prev_state = w.state
		if prev_phase == Weather.IDLE and w.phase != Weather.IDLE:
			if showers.is_empty() and absf(t - first) > 1.0:
				problems.append("the first shower began at %.0f s, not at its %.0f s" % [t, first])
			if last_end >= 0.0:
				gaps.append(t - last_end)
			cur = {"start": t, "max": 0.0, "peak": w.peak, "flips": flips, "rising": true, "fell": false}
		if w.phase != Weather.IDLE:
			cur["max"] = maxf(float(cur["max"]), w.amount)
			if w.phase in [Weather.ONSET, Weather.BUILD] and w.amount + 1e-4 < float(cur.get("last", 0.0)):
				cur["fell"] = true
			cur["last"] = w.amount
		if prev_phase != Weather.IDLE and w.phase == Weather.IDLE:
			cur["len"] = t - float(cur["start"])
			cur["flips"] = flips - int(cur["flips"])
			cur["wet_end"] = w.wet
			showers.append(cur)
			last_end = t
			dry_after = t
		if dry_after >= 0.0 and w.wet == 0.0:
			if t - dry_after > 150.0:
				problems.append("the streets took %.0f s to dry after a shower" % (t - dry_after))
			dry_after = -1.0
		prev_phase = w.phase
	if showers.size() < 6:
		problems.append("only %d showers in 4 hours" % showers.size())
	var downpours := 0
	for s in showers:
		var pk: float = s["peak"]
		var in_range := (pk >= Weather.PEAK.x and pk <= Weather.PEAK.y) or (pk >= Weather.DOWNPOUR.x and pk <= Weather.DOWNPOUR.y)
		if not in_range:
			problems.append("a peak of %.2f outside the ranges" % pk)
		if pk >= Weather.DOWNPOUR.x:
			downpours += 1
		if float(s["max"]) < pk - Weather.WOBBLE - 0.01 or float(s["max"]) > minf(1.0, pk + Weather.WOBBLE + 0.01):
			problems.append("a shower of peak %.2f reached %.2f" % [pk, s["max"]])
		if bool(s["fell"]):
			problems.append("a shower's onset or build went down")
		if float(s["len"]) < 120.0 or float(s["len"]) > 270.0:
			problems.append("a shower lasted %.0f s (2-4.5 min wanted)" % s["len"])
		if int(s["flips"]) != 2:
			problems.append("`state` changed %d times in one shower (2 wanted)" % s["flips"])
		if float(s["wet_end"]) <= 0.05:
			problems.append("the streets were dry as the shower ended (they stay wet a while)")
	for g in gaps:
		if g < Weather.GAP.x - 1.0 or g > Weather.GAP.y + 1.0:
			problems.append("a gap of %.0f s outside GAP" % g)
	var share := rain_t / t
	if share < 0.08 or share > 0.25:
		problems.append("it rained %.0f %% of the time (8-25 %% wanted)" % (share * 100.0))
	w.free()
	return "%d showers in 4 h, %d downpours, rain %.0f %% of the time, first at %.0f s" % [showers.size(), downpours, share * 100.0, first]


func _hold() -> void:
	var busy := [true]
	var w := _make()
	w.hold = func() -> bool: return busy[0]
	w.gap = 5.0
	for i in 600:  # a minute held: due, but no start
		w._frame(DT)
	if w.phase != Weather.IDLE or w.amount > 0.0:
		problems.append("a shower started while an activity was on")
	busy[0] = false
	var waited := 0.0
	while w.phase == Weather.IDLE and waited < 120.0:
		w._frame(DT)
		waited += DT
	if w.phase == Weather.IDLE:
		problems.append("the due shower never started after the activity ended")
	elif waited < Weather.AFTER_HOLD.x - 1.0:
		problems.append("the due shower started %.0f s after the activity (no breath)" % waited)
	for i in 300:  # 30 s into the shower
		w._frame(DT)
	var at := w.amount
	busy[0] = true
	w._frame(DT)
	if w.phase != Weather.FADE:
		problems.append("a shower did not fade when an activity started")
	for i in 700:
		w._frame(DT)
	if w.amount > 0.0 or w.phase != Weather.IDLE:
		problems.append("the faded shower (from %.2f) was still on 70 s later" % at)
	w.free()


func _modes() -> void:
	var s := FakeSettings.new()
	var w := _make(null, s)
	w.set_mode(Weather.M_CLEAR)
	for i in 36000:
		w._frame(DT)
	if w.amount > 0.0 or w.phase != Weather.IDLE:
		problems.append("Clear scheduled a shower")
	if s.weather != Weather.M_CLEAR:
		problems.append("the settings row did not keep Clear")
	w.set_mode(Weather.M_RAIN)
	for i in 100:
		w._frame(DT)
	if w.amount < 1.0 or w.state != Weather.RAIN:
		problems.append("Rain did not reach full rain in 10 s")
	w.set_mode(Weather.M_CHANGEABLE)
	if w.phase != Weather.FADE:
		problems.append("Changeable from Rain did not fade the rain as a shower")
	for i in 700:
		w._frame(DT)
	if w.amount > 0.0:
		problems.append("Changeable from Rain left it raining")
	w.toggle()
	if w.showers or w.state != Weather.RAIN:
		problems.append("key O did not force the rain")
	w.free()


func _flags() -> void:
	var f := FakeFlags.new()
	f.showers_auto = false
	var w := _make(f)
	if w.showers:
		problems.append("a test run got random showers")
	w.free()
	f = FakeFlags.new()
	f.showers_auto = false
	f.showers_flag = "now"
	w = Weather.new()
	w.setup(f, FakeSettings.new(), func() -> bool: return false)
	w._frame(DT)
	if not w.showers or w.phase == Weather.IDLE:
		problems.append("--showers=now did not start a shower")
	w.free()
	f = FakeFlags.new()
	f.weather_forced = true
	f.start_weather = Weather.RAIN
	w = Weather.new()
	w.setup(f, FakeSettings.new(), func() -> bool: return false)
	if w.showers or w.amount < 1.0:
		problems.append("--weather=rain did not force the rain")
	w.free()
	f.wet_hold = Vector2(0.2, 0.8)
	f.showers_flag = "now"
	var s := FakeSettings.new()
	w = _make(f, s)
	if w._applied != f.wet_hold:
		problems.append("--wet-hold did not apply both values at setup")
	w.toggle()
	w.set_mode(Weather.M_CLEAR)
	w.set_state(Weather.CLEAR, true)
	for i in 6000:
		w._frame(DT)
	if w.showers or w.phase != Weather.IDLE or w.state != Weather.RAIN \
			or Vector2(w.amount, w.wet) != f.wet_hold or s.weather != Weather.M_CHANGEABLE:
		problems.append("--wet-hold did not keep the weather pinned for the run")
	w.free()


## A dry spell updates the wetness in steps and leaves the clear sky alone.
func _drying_look() -> void:
	var w := _make()
	var look := LookCounter.new()
	w.tod = look
	w.gap = 1000.0
	w.wet = 0.8
	w._apply()
	look.calls = 0
	var wet_updates := 0
	for i in 20:
		var previous := w._applied.y
		w._frame(DT)
		wet_updates += int(w._applied.y != previous)
	var fact := "D13 during 20 drying frames: %d wetness updates, %d time-of-day updates" % [wet_updates, look.calls]
	print(fact)
	if wet_updates < 1 or wet_updates >= 20 or look.calls != 0:
		problems.append(fact)
	for i in 900:
		w._frame(DT)
	if w._applied.y != 0.0:
		problems.append("D13 the final dry endpoint was not applied")
	w.free()
	look.free()


func _film() -> void:
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	var w := _make()
	w.post = post
	w.set_mode(Weather.M_RAIN)
	w.refresh()
	if float(post.get_shader_parameter("rain_density")) <= 0.0:
		problems.append("film: the game's own rain lost its streaks")
	w.film = true
	w.apply_level(4)
	if float(post.get_shader_parameter("rain_density")) != 0.0:
		problems.append("film: the flat streaks draw under the filming rain")
	w.free()


## What film_splash.gd reads of main.gd.
class FakeMain:
	extends Node
	var weather: Node
	var car: Node3D
	var traffic: Node


## Two seconds at `speed` m/s, `fps` frames a second: the births of each part.
func _drive_wet(fps: int, speed: float, wet: float) -> Dictionary:
	var m := FakeMain.new()
	m.weather = Weather.new()
	m.weather.wet = wet
	m.car = Node3D.new()
	var world := Node3D.new()
	root.add_child(world)
	world.add_child(m.car)
	var f: Node3D = (load("res://scripts/film_splash.gd") as GDScript).call("make", m, world, "1")
	for i in fps * 2:
		m.car.position.z = -speed * float(i) / fps
		f.call("_process", 1.0 / fps)
	var born: Dictionary = (f.get("born") as Dictionary).duplicate()
	born["pools"] = f.call("pool_at", 0.0, 0.0, 0.0)
	world.free()
	m.weather.free()
	m.free()
	return born


func _film_splash() -> void:
	var slow := _drive_wet(30, 12.0, 1.0)
	var fast := _drive_wet(240, 12.0, 1.0)
	for part: String in ["d", "m", "t"]:
		var a := float(slow[part])
		if a < 20.0:
			problems.append("film splash: no %s on a wet street (%d)" % [part, a])
		elif absf(a - float(fast[part])) > a * 0.06:
			problems.append("film splash: %s depends on the frame rate (%d at 30, %d at 240)" % [part, a, fast[part]])
	for still: Array in [[0.0, 1.0, "a standing car"], [12.0, 0.0, "a dry street"]]:
		var none := _drive_wet(30, still[0], still[1])
		if int(none["d"]) + int(none["m"]) + int(none["t"]) > 0:
			problems.append("film splash: %s throws water" % still[2])


## The Christmas set's one rule (weather.gd `xmas_on`): always in Zima; in Lato on the city's own days
## (1 December to 14 February), never with --season=summer; and a switch of the season tells the map.
func _xmas() -> void:
	for row: Array in [[0, false, 20261224, true], [0, false, 20270214, true], [0, false, 20270215, false],
			[0, false, 20261130, false], [0, false, 20270701, false], [0, true, 20261224, false],
			[1, false, 20270701, true], [1, true, 20270701, true]]:
		if Weather.xmas_on(row[0], row[1], row[2]) != row[3]:
			problems.append("Christmas in season %d (summer pinned: %s) on %d: should be %s" % row)
	var f := FakeFlags.new()
	f.season = "summer"
	var w := _make(f, FakeSettings.new())
	var said := []
	w.xmas_changed.connect(func(on: bool) -> void: said.append(on))
	if w.xmas:
		problems.append("--season=summer keeps the Christmas set")
	w.set_season(Weather.SEASON_WINTER)
	w.set_season(Weather.SEASON_SUMMER)
	if said != [true, false]:
		problems.append("the season's switch told the map %s, not Christmas on and off" % [said])
	w.free()


## The ice warning waits through flight and clears if the player changes back to summer.
func _ice_after_landing() -> void:
	var w := _make()
	var hud := Fakes.Hud.new()
	w.set_season(Weather.SEASON_WINTER)
	w.ice_note(hud, true)
	if not hud.toasts.is_empty():
		problems.append("LS06 winter does not warn about driving while in flight")
	w.set_season(Weather.SEASON_WINTER)
	w.ice_note(hud, false)
	w.ice_note(hud, false)
	if hud.toasts.size() != 1:
		problems.append("LS06 landing delivers the winter warning once")
	w.set_season(Weather.SEASON_SUMMER)
	w.set_season(Weather.SEASON_WINTER)
	w.set_season(Weather.SEASON_SUMMER)
	w.ice_note(hud, false)
	if hud.toasts.size() != 1:
		problems.append("LS06 returning to summer cancels the winter warning")
	hud.free()
	w.free()


func _season() -> void:
	_ice_after_landing()
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	var s := FakeSettings.new()
	var w := _make(null, s)
	var base := w.trees_now
	w.post = post
	w.set_mode(Weather.M_RAIN)
	for i in 100:
		w._frame(DT)
	var cover := func() -> float: return w.snow_cover
	var fall := func() -> float: return float(post.get_shader_parameter("snowfall"))
	var streaks := func() -> float: return float(post.get_shader_parameter("rain"))
	if w.season != Weather.SEASON_SUMMER or w.snow > 0.0 or cover.call() > 0.0 or fall.call() > 0.0:
		problems.append("a fresh settings file is not a snowless Lato")
	if streaks.call() <= 0.0:
		problems.append("Lato's rain shows no streaks")
	w.set_season(Weather.SEASON_WINTER)
	if s.season != Weather.SEASON_WINTER:
		problems.append("the settings row did not keep Zima")
	if cover.call() < 0.5 or w.snow < 1.0:
		problems.append("Zima did not cover the city (%.2f) or snow the road (%.2f)" % [cover.call(), w.snow])
	var trees: Vector4 = w.trees_now
	if trees.y < 1.0 or trees.w <= 0.0:
		problems.append("Zima left the trees in leaf or without snow (%s)" % trees)
	if streaks.call() > 0.0 or fall.call() < 0.99:
		problems.append("a shower in Zima still shows rain streaks or thin snow (rain %.2f, snowfall %.2f)" % [streaks.call(), fall.call()])
	# F 2026-12-20: snow is not rain. In Zima nothing liquid falls or lies: no umbrellas (raining()), no
	# puddle/streak driver (wet, shader_wetness), no rain loop (rain_amount()), however hard it snows.
	_no_liquid(w, "forced Rain in Zima")
	w.set_mode(Weather.M_CLEAR)
	for i in 100:
		w._frame(DT)
	w.set_mode(Weather.M_CHANGEABLE)
	w.set_state(Weather.RAIN, true)
	w.mode = Weather.M_RAIN
	for i in 50:
		w._frame(DT)
		_no_liquid(w, "Zima snow step %d" % i)
	w.set_season(Weather.SEASON_SUMMER)
	if not w.raining() or w.rain_amount() <= 0.0:
		problems.append("back in Lato the rain did not come back as rain")
	for i in 100:
		w._frame(DT)
	if w.wet <= 0.0:
		problems.append("Lato's rain left the streets dry")
	w.set_season(Weather.SEASON_WINTER)
	_no_liquid(w, "the switch to Zima after a wet Lato (puddles must go at once)")
	# The visual cut must follow live changes in both directions without thinning the road.
	var winter_cover := w.snow_cover
	var writes := {}
	var set_global := w._set_shader_global
	w._set_shader_global = func(key: StringName, value: float) -> void:
		set_global.call(key, value)
		writes[key] = value
	var probe: SubViewport
	if DisplayServer.get_name() != "headless":
		await process_frame
		probe = _snow_detail_probe()
	for q: int in [Weather.Tiers.LOW, Weather.Tiers.MEDIUM, Weather.Tiers.HIGH, Weather.Tiers.LOW]:
		writes.clear()
		w.apply_level(q)
		var expected := 0.0 if q == Weather.Tiers.HIGH else 1.0
		if writes.get(&"simple_snow") != expected:
			problems.append("%s did not apply simple_snow=%s" % [Weather.Tiers.NAMES[q], expected])
		if probe != null:
			probe.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var pixel := probe.get_texture().get_image().get_pixel(4, 4)
			if not is_equal_approx(pixel.r, expected):
				problems.append("%s rendered simple_snow=%.2f, expected %.0f" % [Weather.Tiers.NAMES[q], pixel.r, expected])
		if not is_equal_approx(fall.call(), float(Weather.Tiers.value(q, "rain"))) \
				or w.snow_cover != winter_cover or w.snow != 1.0 or w.trees_now != trees or streaks.call() != 0.0:
			problems.append("winter quality change lost the shower, trees or snowy driving surface")
	if probe != null:
		probe.free()
	if not ProjectSettings.has_setting("shader_globals/simple_snow"):
		problems.append("missing winter detail global")
	w.set_mode(Weather.M_CLEAR)
	for i in 100:
		w._frame(DT)
	if fall.call() > 0.0:
		problems.append("a dry Zima day shows snowfall under a clear sun (%.2f)" % fall.call())
	w.set_season(Weather.SEASON_SUMMER)
	if cover.call() > 0.0 or w.snow > 0.0 or fall.call() > 0.0 or w.trees_now != base:
		problems.append("back to Lato left snow behind or did not give the trees their look back")
	w.free()
	# reading a shader global back is editor-only (an error and null in the game, as in the fountain's
	# check_fountain_show): the season keeps what it wrote itself
	if FileAccess.get_file_as_string("res://scripts/weather.gd").contains("global_shader_parameter" + "_get"):
		problems.append("weather.gd reads a shader global back (editor-only)")
	var f := FakeFlags.new()
	f.season = "winter"
	var pinned := _make(f, FakeSettings.new())
	if pinned.season != Weather.SEASON_WINTER or pinned.snow < 1.0:
		problems.append("--season=winter did not pin Zima")
	pinned.free()
	var g := FakeFlags.new()
	g.season = "winter"
	g.snow_road = 0.0
	var dry := _make(g, FakeSettings.new())
	if dry.snow > 0.0:
		problems.append("--snow-road=0 did not keep the road dry in Zima (driving tests)")
	dry.free()
	# F 2026-12-17 (castle shot at a thin cover): what a thin snow leaves bare must read as winter, not as
	# summer lawn, hedge or roof tile. --winter-cover= sets the thin cover; the ground and building shaders
	# dull the bare lawn, hedge and roof from the FIRST snow (a ramp on snow_cover, never the cover's amount).
	var t := FakeFlags.new()
	t.season = "winter"
	t.winter_cover = 0.35
	var thin := _make(t, FakeSettings.new())
	if absf(thin.snow_cover - 0.35) > 0.001:
		problems.append("--winter-cover=0.35 did not set a thin Zima cover (%.2f)" % thin.snow_cover)
	thin.set_season(Weather.SEASON_SUMMER)
	thin.set_season(Weather.SEASON_WINTER)
	if absf(thin.snow_cover - 0.35) > 0.001:
		problems.append("a season switch lost the thin --winter-cover")
	thin.free()
	for shader_path: String in ["res://shaders/ground.gdshader", "res://shaders/building.gdshader", "res://shaders/panel.gdshader", "res://shaders/actor.gdshader"]:
		var code := FileAccess.get_file_as_string(shader_path)
		if not code.contains("smoothstep(0.0, 0.3, snow_cover)"):
			problems.append("%s lost the winter dulling of bare lawn / hedge / roof / poured shrub (thin snow would show summer colours)" % shader_path)
	_city_tree_stays_green()
	_every_surface_has_a_winter()


## The big Christmas tree on Plac Zamkowy is built from one lamp tag, and the building shader knows the tree by
## it: without the exception the hedge rule and the snow turned the whole tree grey (2026-12-24).
func _city_tree_stays_green() -> void:
	var tree := FileAccess.get_file_as_string("res://scripts/landmarks/old_town.gd")
	var from := tree.find("func _zamkowy_choinka()")
	var tag := RegEx.create_from_string("_mode = M_LAMP \\+ ([0-9.]+)").search(tree, maxi(from, 0))
	var code := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	var rule := RegEx.create_from_string("float s_tree = .*mode == M_LAMP.*style_x\\) - ([0-9.]+)\\) <").search(code)
	if from < 0 or tag == null or rule == null:
		problems.append("the city tree's foliage tag (old_town.gd) or building.gdshader's s_tree was not found")
	elif absf(tag.get_string(1).to_float() - rule.get_string(1).to_float()) > 0.001:
		problems.append("building.gdshader keeps lamp tag %s green in the snow, the city tree wears %s" % [rule.get_string(1), tag.get_string(1)])
	elif code.count("* s_tree") < 2:
		problems.append("building.gdshader no longer spares the city tree from the hedge dulling and the snow")


## Every ground surface the map lays (map_builder.gd `L_*`) is named in the ground shader's winter block,
## or stays bare on purpose: the car parks came a day before Zima and stood summer-black in the snow.
const NO_SNOW := {"L_WATER": "open water", "L_WET": "the wet bank", "L_FOAM": "the waterline", "L_SAND": "beach sand"}


func _every_surface_has_a_winter() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/ground.gdshader")
	var from := code.find("if (snow_cover > 0.001) {")
	var block := code.substr(from, code.find("float s_patch", from) - from)
	if from < 0 or block.is_empty():
		problems.append("ground.gdshader's winter block was not found")
		return
	var ids := {}
	for hit in RegEx.create_from_string("id == (\\d+)").search_all(block):
		ids[int(hit.get_string(1))] = true
	if block.contains("id <= 0"):
		ids[0] = true
	# A layer the shader turns into another before the winter block (wheel tracks and gutters into road)
	# wears that one's snow.
	for hit in RegEx.create_from_string("if \\(id == (\\d+)\\) \\{[^}]*\\bid = (\\d+);").search_all(code.substr(0, from)):
		if ids.has(int(hit.get_string(2))):
			ids[int(hit.get_string(1))] = true
	var layers := 0
	var consts: Dictionary = load("res://scripts/map_builder.gd").get_script_constant_map()
	for layer: String in consts:
		if not layer.begins_with("L_") or not consts[layer] is float:
			continue
		layers += 1
		if not ids.has(int(consts[layer])) and not NO_SNOW.has(layer):
			problems.append("ground.gdshader has no winter for %s (%d): it stays summer-coloured in Zima" % [layer, int(consts[layer])])
	if layers < 20:
		problems.append("only %d ground surfaces read from map_builder.gd" % layers)


## With a renderer, also read the uniform from a shader consuming it.
func _snow_detail_probe() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(8, 8)
	var rect := ColorRect.new()
	rect.size = Vector2(vp.size)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = "shader_type canvas_item; global uniform float simple_snow; void fragment() { COLOR = vec4(vec3(simple_snow), 1.0); }"
	rect.material = mat
	vp.add_child(rect)
	root.add_child(vp)
	return vp


## Zima's precipitation is snow: nothing that means liquid rain may be on (the umbrellas, the puddles,
## the lamp streaks, the rain loop and the tyre hiss all read these).
func _no_liquid(w: Variant, what: String) -> void:
	if w.raining() or w.rain_amount() != 0.0 or w.wet != 0.0 or w.shader_wetness != 0.0:
		problems.append("%s: liquid rain in snow (raining %s, rain %.2f, wet %.2f, shader %.2f)" % [
				what, w.raining(), w.rain_amount(), w.wet, w.shader_wetness])
