extends SceneTree
## Loop 2a: settings.gd round trip. Saves every setting to a scratch file in user://, loads
## it into a fresh copy and compares; a missing file gives the defaults (Behind, Low
## traffic, High, full volumes, overlay off, 60 fps; loop 2e: Classic's camera following, the
## Sharp style, no VHS; loop G1: quality Auto instead of High); with persistent = false (--nosave)
## nothing is written. Loop G1: a file saved before G1 (no `tiers` key) that says High loads as
## Auto, once (a file saved since keeps High, Medium stays Medium, Ultra round-trips). A file
## with loop G1b's old `[auto_image]` section loads, and its next save leaves the section out (the
## iPhone 11 slowdown fix, 2026-12-06). --nosave writes nothing. F's asks (2026-10-30): the
## pedestrian zones' cap (`zone_cap`) is off in a missing file and round-trips on. F (2026-11-07): the closest zoom (40 m) and
## the camera angle (`pitch`) round-trip; an angle that isn't a choice loads as 30°. Settings rows
## (2026-11-14): a missing file has the collision answer v1 (`collide` 0) and the fences hard
## (`soft_fences` off); mid and breakable round-trip; a hand-edited preset out of range is clamped. The real
## user://settings.cfg is never touched. H1 (2026-11-22): a save from before „Charakter jazdy" moves over
## (Sport to 1, Cruise to the default, Grounded to Realnie, the sensitivity's offset halved). Deletes its scratch files.
##   godot --headless --path game --script res://tools/check_settings.gd

const Lang := preload("res://scripts/lang.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
const Settings := preload("res://scripts/settings.gd")
const Access := preload("res://scripts/access.gd")
const Tiers := preload("res://scripts/tiers.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const SettingsPanel := preload("res://scripts/settings_panel.gd")
const SCRATCH := "user://settings_check.cfg"
const SCRATCH_OFF := "user://settings_check_nosave.cfg"
const SCRATCH_OLD := "user://settings_check_old.cfg"


func _initialize() -> void:
	var ok := true
	# TD-19: the nav hints row's words come from dialogue.json group "settings", never code.
	for key in ["nav_hints", "nav_quiet", "nav_balanced", "nav_clear"]:
		var w: Array = preload("res://scripts/dialogue.gd").words("settings", key)
		if w.size() != 2 or str(w[0]) == key or str(w[1]) == key:
			print("  settings: dialogue.json group settings has no words for %s" % key)
			ok = false
	var fresh := Settings.new()
	fresh.path = "user://settings_check_missing.cfg"
	fresh.load_file()
	var defaults := fresh.controls == 1 and fresh.traffic == Settings.DEFAULT_TRAFFIC and fresh.quality == Settings.AUTO \
			and fresh.master == 1.0 and fresh.music == 1.0 and fresh.effects == 1.0 and not fresh.perf and fresh.classic_follow \
			and fresh.fps == 60 and fresh.style == 0 and not fresh.zone_cap and fresh.handling == 1 and is_equal_approx(fresh.character, Settings.CHARACTER_DEFAULT) \
			and not fresh.text_large and not fresh.calm and not fresh.color_safe and fresh.vibration and fresh.stop_assist \
			and not fresh.left_handed and not fresh.auto_pour and not fresh.lane_assist and fresh.pads == Settings.PADS_SLIDER and fresh.view == Main.FollowCamera.START_VIEW and fresh.pitch == 30.0 and fresh.camera_view == Main.FollowCamera.VIEW_HIGH \
			and fresh.collide == Settings.DEFAULT_COLLIDE and fresh.soft_fences == Settings.DEFAULT_SOFT and fresh.arrow == 0 \
			and fresh.rivals == 1 and int(fresh.player_defaults()["rivals"]) == 1 \
			and fresh.nav_hints == Access.Hints.BALANCED
	print("defaults from a missing file: %s (%s)" % ["OK" if defaults else "WRONG", fresh.summary()])
	ok = ok and defaults

	# Loop G1: the quality saved before G1 (a file without the `tiers` key, as loop 2a wrote it).
	var cases := [[2, false, Settings.AUTO], [1, false, 1], [0, false, 0], [2, true, 2], [Settings.ULTRA, true, Settings.ULTRA],
			[Settings.AUTO, true, Settings.AUTO]]
	var migrated := true
	for c in cases:
		var cfg := ConfigFile.new()
		cfg.set_value("world", "quality", c[0])
		if c[1]:
			cfg.set_value("world", "tiers", 1)
		cfg.save(SCRATCH_OLD)
		var s := Settings.new()
		s.path = SCRATCH_OLD
		s.load_file()
		if s.quality != c[2]:
			migrated = false
			print("  quality %d saved %s G1 loads as %d, wanted %d" % [c[0], "after" if c[1] else "before", s.quality, c[2]])
	# Once: loaded as Auto and saved, it stays Auto; a High chosen after that stays High.
	var once := Settings.new()
	once.path = SCRATCH_OLD
	var cfg_old := ConfigFile.new()
	cfg_old.set_value("world", "quality", 2)
	cfg_old.save(SCRATCH_OLD)
	once.load_file()
	once.save()
	once.quality = 2
	once.save()
	var again := Settings.new()
	again.path = SCRATCH_OLD
	again.load_file()
	migrated = migrated and again.quality == 2
	print("quality saved before loop G1: %s (High → Auto once, the rest kept, High chosen since kept: %d)" % [
			"OK" if migrated else "WRONG", again.quality])
	ok = ok and migrated

	# 2026-11-10 (F): the Point option is gone. Every saved scheme loads as Classic; a saved Fixed
	# camera becomes Classic with the camera off.
	var ctl_ok := true
	for c in [[0, false, 1, true], [2, false, 1, false], [1, false, 1, true], [0, true, 1, true]]:
		var cfg_c := ConfigFile.new()
		cfg_c.set_value("controls", "scheme", c[0])
		if c[1]:
			cfg_c.set_value("controls", "classic_default", 1)
		cfg_c.save(SCRATCH_OLD)
		var sc := Settings.new()
		sc.path = SCRATCH_OLD
		sc.load_file()
		if sc.controls != c[2] or sc.classic_follow != c[3]:
			ctl_ok = false
			print("  controls %d saved load as %d (follow %s), wanted %d (follow %s)" % [c[0], sc.controls, sc.classic_follow, c[2], c[3]])
	print("controls saved as Point or Fixed: %s (all load as Classic, Fixed with the camera off)" % ("OK" if ctl_ok else "WRONG"))
	ok = ok and ctl_ok

	var a := Settings.new()
	a.path = SCRATCH
	a.controls = 1
	a.classic_follow = false
	a.traffic = 0
	a.quality = 1
	a.master = 0.7
	a.music = 0.35
	a.effects = 0.0
	a.perf = true
	a.fps = 30
	a.style = 3
	a.grade = 1  # Neon by choice (Warsaw is the default, F 2026-11-15)
	a.zone_cap = true
	a.handling = 0  # arcade by choice (Realnie is the default since 2026-12-21) survives
	a.collide = 3  # firm and hard fences by choice (mid and breakable are the defaults since 2026-11-16) survive
	a.soft_fences = false
	a.character = 0.8
	a.text_large = true
	a.calm = true
	a.color_safe = true
	a.vibration = false
	a.stop_assist = false
	a.left_handed = true
	a.auto_pour = true
	a.arrow = 2  # the mission arrow off by choice (Trasa, the road route, is the default; 2026-12-03)
	a.nav_hints = Access.Hints.CLEAR
	a.lane_assist = true  # on by choice (off is the default since 2026-12-03, PT-81) survives the round trip
	a.pads = Settings.PADS_ARROWS  # the arrows by choice (the slider is the default since 2026-11-14) survive
	a.view = 40.0
	a.pitch = 50.0
	a.camera_view = 2
	a.rivals = 2  # Ostro (race-difficulty.md) survives the round trip
	a.season = 1  # Zima by choice (Lato is the default, F 2026-12-14) survives the round trip
	a.save()
	var b := Settings.new()
	b.path = SCRATCH
	b.load_file()
	var same := a.summary() == b.summary() and b.classic_follow == a.classic_follow and b.view == 40.0 and b.pitch == 50.0 and b.camera_view == 2 \
			and b.lane_assist and b.pads == Settings.PADS_ARROWS and b.collide == 3 and not b.soft_fences and b.grade == 1 and b.auto_pour and b.arrow == 2 and b.rivals == 2 and b.season == 1 \
			and b.nav_hints == Access.Hints.CLEAR
	# The rivals level (race-difficulty.md): a value out of range loads clamped.
	var bad := ConfigFile.new()
	bad.set_value("game", "rivals", 9)
	bad.set_value("display", "camera_view", 99)
	bad.set_value("display", "camera_above", Main.FollowCamera.VIEW_CABIN)
	bad.set_value("display", "pitch", 50.0)
	bad.save(SCRATCH_OLD)
	var br := Settings.new()
	br.path = SCRATCH_OLD
	br.load_file()
	if br.rivals != Settings.RIVALS_LEVELS - 1:
		print("check_settings: a saved rivals 9 loads as %d" % br.rivals)
		same = false
	if br.camera_view != Main.FollowCamera.VIEW_HIGH or br.pitch != Main.FollowCamera.DEFAULT_PITCH \
			or br.camera_above != Main.FollowCamera.VIEW_NORMAL or br.camera_offer_pending:
		print("check_settings: an invalid camera ID should load as Behind without the question")
		same = false
	for mode: int in [Main.FollowCamera.VIEW_HIGH, Main.FollowCamera.VIEW_CABIN]:
		a.camera_above = Main.FollowCamera.VIEW_RISING
		a.camera_view = mode
		a.save()
		b.load_file()
		if b.camera_view != mode or b.camera_above != Main.FollowCamera.VIEW_RISING or b.view != 40.0:
			print("check_settings: camera view %d and the overhead zoom should survive a save" % mode)
			same = false
	# H1: saves from before the „Charakter jazdy" slider: Sport is its right end, Cruise the new
	# default, Grounded Realnie, and a moved sensitivity shifts it by half its offset.
	for row: Array in [[1, 0.5, 1.0, 1], [0, 0.5, Settings.CHARACTER_DEFAULT, 1], [2, 0.5, Settings.CHARACTER_DEFAULT, 1], [0, 0.9, Settings.CHARACTER_DEFAULT + 0.2, 1]]:
		var old := ConfigFile.new()
		old.set_value("game", "handling", row[0])
		old.set_value("game", "sensitivity", row[1])
		old.save(SCRATCH_OLD)
		var m := Settings.new()
		m.path = SCRATCH_OLD
		m.load_file()
		if m.rivals != 1:
			print("check_settings: an old save with no rivals key loads as %d, not Normalnie" % m.rivals)
			same = false
		if not is_equal_approx(m.character, float(row[2])) or m.handling != int(row[3]):
			print("check_settings: an old save %s loads as character %.2f handling %d" % [row, m.character, m.handling])
			ok = false
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_OLD))
	# PT-81 (F 2026-12-03): a save from the on default (lane assist on, `lane_assist_default` 1, no
	# `pads`) loads with the lane assist off, once; F 2026-11-14: and the slider.
	var cfg_la := ConfigFile.new()
	cfg_la.set_value("game", "lane_assist", true)
	cfg_la.set_value("game", "lane_assist_default", 1)
	cfg_la.save(SCRATCH_OLD)
	var la := Settings.new()
	la.path = SCRATCH_OLD
	la.load_file()
	var la_ok := not la.lane_assist and la.pads == Settings.PADS_SLIDER
	print("an old save's lane assist and pads: %s (lane assist %s, pads %d)" % ["OK" if la_ok else "WRONG", la.lane_assist, la.pads])
	ok = ok and la_ok
	# F 2026-11-14: a save from 2026-11-13 (`pads` 0, the arrows default then, no `pads_default`)
	# loads with the slider, once; saved again, the player's arrows would stay.
	var cfg_pd := ConfigFile.new()
	cfg_pd.set_value("controls", "pads", Settings.PADS_ARROWS)
	cfg_pd.set_value("game", "lane_assist_default", 1)
	cfg_pd.set_value("access", "arrow", Access.ARROW_DIRECTION)
	cfg_pd.save(SCRATCH_OLD)
	var pd := Settings.new()
	pd.path = SCRATCH_OLD
	pd.load_file()
	var pd_ok := pd.pads == Settings.PADS_SLIDER
	print("a 2026-11-13 save's pads: %s (pads %d)" % ["OK" if pd_ok else "WRONG", pd.pads])
	ok = ok and pd_ok
	var hints_ok := pd.arrow == Access.ARROW_DIRECTION and pd.nav_hints == Access.Hints.BALANCED
	print("older Direction setting loads with Balanced hints: %s" % ("OK" if hints_ok else "WRONG"))
	ok = ok and hints_ok
	# F (2026-11-07): a hand-edited angle that isn't one of the choices loads as the default.
	var cfg_p := ConfigFile.new()
	cfg_p.set_value("display", "pitch", 33.0)
	cfg_p.set_value("display", "view", 10.0)
	cfg_p.save(SCRATCH_OLD)
	var sp := Settings.new()
	sp.path = SCRATCH_OLD
	sp.load_file()
	var angle_ok := sp.pitch == 30.0 and sp.view == Main.FollowCamera.VIEWS[0]  # clamped to the closest step
	print("camera angle and zoom from a hand-edited file: %s (%.0f°, %.0f m)" % ["OK" if angle_ok else "WRONG", sp.pitch, sp.view])
	ok = ok and angle_ok
	# F 2026-12-03: DEV's test angle (TEST_PITCHES) and see-through window (GHOST_SCALES) round-trip;
	# a window size that isn't a step loads as 1.
	var t := Settings.new()
	t.path = SCRATCH_OLD
	t.pitch = 15.0
	t.ghost_scale = 1.5
	t.save()
	var tl := Settings.new()
	tl.path = SCRATCH_OLD
	tl.load_file()
	var cfg_g := ConfigFile.new()
	cfg_g.set_value("display", "ghost_scale", 3.3)
	cfg_g.save(SCRATCH_OLD)
	var tg := Settings.new()
	tg.path = SCRATCH_OLD
	tg.load_file()
	var test_ok := tl.pitch == 15.0 and tl.ghost_scale == 1.5 and tg.ghost_scale == 1.0
	print("DEV test angle and see-through window: %s (%.0f°, ×%.2f; hand-edited ×%.2f)" % ["OK" if test_ok else "WRONG",
			tl.pitch, tl.ghost_scale, tg.ghost_scale])
	ok = ok and test_ok
	# Settings rows (2026-11-14): a hand-edited collision preset out of range is clamped.
	var cfg_c := ConfigFile.new()
	cfg_c.set_value("game", "collide", 9)
	cfg_c.set_value("game", "soft_fences", false)
	cfg_c.set_value("game", "collide_default", 1)
	cfg_c.save(SCRATCH_OLD)
	var sc := Settings.new()
	sc.path = SCRATCH_OLD
	sc.load_file()
	# The DEV row appends the old Medium, session-only, after the saved choices.
	var collide_ok := sc.collide == Settings.COLLIDE_PRESETS - 1 and not sc.soft_fences \
			and CollideRules.PRESETS[0] == CollideRules.V1 \
			and CollideRules.PRESETS.find(CollideRules.MID) == Settings.COLLIDE_PRESETS \
			and SettingsPanel.COLLIDE.size() == CollideRules.PRESETS.size() \
			and CollideRules.PRESETS[Settings.DEFAULT_COLLIDE] == CollideRules.MID2
	print("collision preset from a hand-edited file: %s (%d, fences %s)" % ["OK" if collide_ok else "WRONG", sc.collide,
			"breakable" if sc.soft_fences else "hard"])
	ok = ok and collide_ok
	# F 2026-11-16 (TestFlight build 12): a file from before (v1 and hard fences saved, no
	# `collide_default`) loads with mid and breakable fences, once.
	var cfg_cd := ConfigFile.new()
	cfg_cd.set_value("game", "collide", 0)
	cfg_cd.set_value("game", "soft_fences", false)
	cfg_cd.save(SCRATCH_OLD)
	var sd := Settings.new()
	sd.path = SCRATCH_OLD
	sd.load_file()
	var migrate_ok := sd.collide == Settings.DEFAULT_COLLIDE and sd.soft_fences == Settings.DEFAULT_SOFT
	print("older file gets the build 12 defaults: %s (%d, fences %s)" % ["OK" if migrate_ok else "WRONG", sd.collide,
			"breakable" if sd.soft_fences else "hard"])
	ok = ok and migrate_ok
	print("round trip: %s\n  saved  %s\n  loaded %s" % ["OK" if same else "DIFFERENT", a.summary(), b.summary()])
	ok = ok and same

	# The iPhone 11 slowdown fix (2026-12-06): a file from loop G1b with its `[auto_image]` section
	# loads as before and the next save drops the section.
	var cfg_image := ConfigFile.new()
	cfg_image.set_value("world", "quality", -1)
	cfg_image.set_value("world", "tiers", 1)
	cfg_image.set_value("auto_image", "fallback", true)
	cfg_image.set_value("auto_image", "wait", 4)
	cfg_image.save(SCRATCH_OLD)
	var g1b := Settings.new()
	g1b.path = SCRATCH_OLD
	g1b.load_file()
	g1b.save()
	var cfg_back := ConfigFile.new()
	cfg_back.load(SCRATCH_OLD)
	var image_ok: bool = g1b.quality == Settings.AUTO and not cfg_back.has_section("auto_image")
	print("a G1b file's [auto_image]: %s (quality %d, section kept: %s)" % ["OK" if image_ok else "WRONG", g1b.quality,
			cfg_back.has_section("auto_image")])
	ok = ok and image_ok

	var off := Settings.new()
	off.path = SCRATCH_OFF
	off.persistent = false
	off.traffic = 3
	off.save()
	var wrote := FileAccess.file_exists(SCRATCH_OFF)
	print("--nosave writes nothing: %s" % ("OK" if not wrote else "WROTE A FILE"))
	ok = ok and not wrote

	for f in [SCRATCH, SCRATCH_OFF, SCRATCH_OLD]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	ok = _check_tint() and ok
	ok = _check_emergency_lenses() and ok
	ok = _check_beacons() and ok
	await process_frame
	ok = _camera_launch() and ok
	ok = _restore_defaults() and ok
	ok = await _check_retap() and ok
	ok = await _check_wheel() and ok
	ok = await _check_confirms() and ok
	ok = await _check_howto() and ok
	ok = _check_padel_3d() and ok
	ok = _check_tasting_default() and ok
	print("settings: %s" % ("OK" if ok else "PROBLEM"))
	quit(0 if ok else 1)


## Colour-safe (access.gd `tint`): off, every colour as it is; on, the game's success green and fail
## red (every script's constant for them) turn blue and vermilion, and other colours stay.
func _check_tint() -> bool:
	var A := preload("res://scripts/access.gd")
	var greens := [A.GREEN, load("res://scripts/missions.gd").DROPOFF_COLOUR, load("res://scripts/rivals.gd").WIN_COLOUR]
	var reds := [A.RED, load("res://scripts/missions.gd").FAIL_COLOUR, load("res://scripts/rivals.gd").LOSE_COLOUR,
			load("res://scripts/jobs.gd").FAIL_COLOUR, load("res://scripts/rides.gd").FAIL_COLOUR,
			load("res://scripts/roundup_job.gd").FAIL_COLOUR, load("res://scripts/trend_job.gd").FAIL_COLOUR]
	var others := [Color("#ffd23f"), Color("#ff8a3d"), Color("#4fd8c4"), Color("#ff4fd8"), Color.WHITE]
	var good := true
	var was: bool = A.color_safe
	A.color_safe = false
	for c in greens + reds + others:
		good = good and A.tint(c) == c
	A.color_safe = true
	for c in greens:
		good = good and A.tint(c) == A.GREEN_SAFE
	for c in reds:
		good = good and A.tint(c) == A.RED_SAFE
	for c in others:
		good = good and A.tint(c) == c
	var faded := Color(A.GREEN, 0.5)
	good = good and is_equal_approx(A.tint(faded).a, 0.5) and A.tint(faded).b > 0.9
	A.color_safe = was
	print("colour-safe tint: %s (%d greens -> blue, %d reds -> vermilion, %d others kept)" % ["OK" if good else "WRONG",
			greens.size(), reds.size(), others.size()])
	return good


## Calm and colour-safe reach the emergency roof lenses (LC-L01, 20 Dec): actor.gdshader draws them
## and reads only the shader global `access_lights`, so Access.apply must hand both settings over
## (Calm: steady lenses like police.gd's halos; colour-safe: the red lens white), and the shader must
## gate its flash on that global. Before the fix the halos went steady while the bar kept flashing.
func _check_emergency_lenses() -> bool:
	var A := preload("res://scripts/access.gd")
	var was := [A.calm, A.color_safe]
	const Models := preload("res://scripts/models.gd")
	var clock := Models.new()
	var previous_pattern := Models.emergency_pattern
	Models.set_emergency_pattern(Models.PRODUCTION_BEACON)
	var good := Models.PRODUCTION_BEACON == Models.Beacon.LEGACY
	var phase := 0.49
	clock.advance_beacon(phase)
	for mode in [0, 1, 3, 2, 0]:
		var settings := Settings.new()
		settings.calm = bool(mode & 1)
		settings.color_safe = bool(mode & 2)
		A.apply(settings)
		clock.refresh_beacon_access()
		good = good and A.lights_pushed == Vector2(float(settings.calm), float(settings.color_safe)) \
				and is_equal_approx(clock._beacon_time, phase) \
				and Models.emergency_lights.is_equal_approx(Models.emergency_sample(phase, Models.Beacon.LEGACY, settings.calm))
	Models.set_emergency_pattern(previous_pattern)
	Models.set_emergency_sample(Vector4.ZERO)
	# The dummy renderer cannot shade a frame. Check that both sources of emission use the
	# resolved lens and that the exact ivory branch bypasses the normal contrast reduction.
	var src := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	var fragment := src.get_slice("void fragment()", 1)
	var ivory := fragment.find("if (red_lens && access_lights.y > 0.5 && (!blue_bar || siren.z > 1.75))")
	var blue := fragment.find("lens = srgb_to_linear(vec3(0.2392, 0.4824, 1.0));")
	var street := fragment.find("lens * lamp_light(world_pos.xz)")
	var exact := RegEx.create_from_string("lens = vec3\\(1\\.0, 0\\.97, 0\\.88\\);\\s*\\} else \\{")
	var gated := src.contains("global uniform vec2 access_lights") and fragment.contains("access_lights.x > 0.5") \
			and ivory >= 0 and blue > ivory and street > blue and exact.search(fragment, ivory) != null \
			and fragment.contains("lens * lit * (1.2 + 2.8 * lights_on)") \
			and not fragment.contains("tint * lamp_light")
	A.calm = was[0]
	A.color_safe = was[1]
	A.push_lights()
	print("emergency lenses: four live settings %s, street-light shader paths %s" % [
			"OK" if good else "WRONG", "OK" if gated else "WRONG"])
	return good and gated and _check_live_light_settings(A, was, src)


func _check_live_light_settings(A: GDScript, was: Array, src: String) -> bool:
	var good := true
	var on := Settings.new()
	on.calm = true
	on.color_safe = true
	A.apply(on)
	var on_got: Vector2 = A.lights_pushed
	good = good and on_got == Vector2(1, 1)
	var off := Settings.new()
	A.apply(off)
	var got: Vector2 = A.lights_pushed
	good = good and got == Vector2(0, 0)
	var gated := src.contains("global uniform vec2 access_lights") and src.contains("access_lights.x > 0.5") \
			and src.contains("access_lights.y > 0.5")
	good = good and gated
	# Review 2026-12-22: Calm holds the HUD's police lights and the challenge's headlight flash too.
	var car: Node = load("res://scripts/car.gd").new()
	for calm: bool in [true, false]:
		A.calm = calm
		var turns := {}
		for k in 7:
			turns[Hud.lights_flip(100)] = true
			OS.delay_msec(37)
		car.flash_lights()
		good = good and turns.size() == (1 if calm else 2) and (float(car._flash) > 0.0) != calm
	car.free()
	A.calm = was[0]
	A.color_safe = was[1]
	A.push_lights()
	print("emergency lenses follow Calm/colour-safe: %s (global on %s then off %s, shader gated %s)" % ["OK" if good else "WRONG", on_got, got, gated])
	return good


## Colour-safe's 3D markers (beacon.gd): off, every circle is whole and in its own colour; on, the
## drop-off's green turns blue, the rescue pickup's ring is dashed and the race ring chequered
## (white blocks between coloured ones), so the race and rescue rings differ by more than hue;
## switching the setting mid-call re-draws a placed beacon without a restart.
func _check_beacons() -> bool:
	var A := preload("res://scripts/access.gd")
	var B := preload("res://scripts/beacon.gd")
	var M := load("res://scripts/missions.gd")
	var R := load("res://scripts/rivals.gd")
	var was: bool = A.color_safe
	var kinds := [[M.PICKUP_COLOUR, B.Pattern.DASHED], [M.DROPOFF_COLOUR, B.Pattern.SOLID], [R.RACE_COLOUR, B.Pattern.CHEQUER]]
	var beacons := []
	for k in kinds:
		var b: Node3D = B.new()
		b.setup(k[0], Color.WHITE)
		b.pattern = k[1]
		# place()'s part without the tree (it sets a global position): a 9 m ring, shown.
		b._ring_radius = 9.0
		b._refresh()
		b.visible = true
		beacons.append(b)
	var good := true
	var notes := PackedStringArray()
	for safe in [false, true]:
		A.color_safe = safe
		for i in beacons.size():
			var b: Node3D = beacons[i]
			b._process(0.016)  # notices the switch by itself, like a frame would
			var st := _ring_stats(b.ring_mesh())
			var want_col: Color = A.tint(kinds[i][0])
			var shape: int = kinds[i][1] if safe else B.Pattern.SOLID
			var fine: bool = b.shown_colour() == want_col and st["coloured"] > 0 and st["unsunk"] == 0
			match shape:
				B.Pattern.SOLID:
					fine = fine and st["blocks"] == B.SEGMENTS and st["white"] == 0
				B.Pattern.DASHED:
					fine = fine and st["blocks"] == B.DASHES and st["white"] == 0
				B.Pattern.CHEQUER:
					fine = fine and st["white"] > 0 and st["white"] == st["coloured"]
			if not fine:
				notes.append("%s %s: %s" % ["safe" if safe else "off", B.Pattern.keys()[kinds[i][1]], str(st)])
			good = good and fine
	good = good and beacons[1].shown_colour() == A.GREEN_SAFE  # the drop-off, still on
	A.color_safe = was
	for b in beacons:
		b.free()
	print("colour-safe beacons: %s (rescue pickup dashed, race chequered, drop-off blue, live switch)%s" % [
			"OK" if good else "WRONG", "" if notes.is_empty() else "\n  " + "\n  ".join(notes)])
	return good


## Blocks of wall in a circle's mesh (UV.x is 1 on the wall, two triangles a block), and how many are
## white (the chequer's) or coloured. `unsunk`: corners whose UV.y is not their height on the wall (m), by
## which the shader sinks it in front of a driver's eyes (place_circle.gdshader).
func _ring_stats(mesh: ArrayMesh) -> Dictionary:
	var arrays := mesh.surface_get_arrays(0)
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var foot := mesh.get_aabb().position.y
	var out := {"blocks": 0, "white": 0, "coloured": 0, "unsunk": 0}
	var i := 0
	while i < cols.size():
		if uvs[i].x < 0.5:
			i += 3
			continue
		var c: Color = cols[i]
		out["blocks"] += 1
		out["white" if c.r > 0.9 and c.g > 0.9 and c.b > 0.9 else "coloured"] += 1
		for k in range(i, i + 6):
			if not is_equal_approx(uvs[k].y, verts[k].y - foot):
				out["unsunk"] += 1
		i += 6
	return out


## Apply Restore Defaults through the real settings handler, observing its save and sound calls.
func _restore_defaults() -> bool:
	var game := DefaultsGame.new()
	var settings := CountingSettings.new()
	settings.quality = Tiers.LOW
	settings.character = 1.0
	settings.nav_hints = Access.Hints.QUIET
	game.settings = settings
	game.top_down = game.fcam.set_mode(Main.FollowCamera.VIEW_CABIN)
	settings.camera_above = Main.FollowCamera.VIEW_RISING
	settings.camera_view = Main.FollowCamera.VIEW_CABIN
	settings.pitch = 50.0
	settings.camera_offer_pending = true
	game._started = true
	game.car = Main.Car.new()
	root.add_child(game.car)
	game.hud = Hud.new()
	root.add_child(game.hud)
	game.sv = SubViewport.new()
	game.weather = Main.Weather.new()
	game.tod = Main.TimeOfDay.new()
	game.tod.env = Environment.new()
	game.tod.sun = DirectionalLight3D.new()
	game.tod.post = ShaderMaterial.new()
	settings.grade = Grades.SETTING.find("neon")
	game._on_setting("night_look", Grades.DEV_NIGHT.find("moon"), true)
	game._on_setting("defaults", 1)
	var ok := settings.camera_above == Main.FollowCamera.VIEW_NORMAL and settings.writes == 1 and game.blips == 1 and settings.quality == Settings.AUTO \
			and game.fcam.mode == Main.FollowCamera.VIEW_HIGH and settings.camera_view == Main.FollowCamera.VIEW_HIGH \
			and settings.pitch == Main.FollowCamera.DEFAULT_PITCH and not settings.camera_offer_pending \
			and is_equal_approx(settings.character, Settings.CHARACTER_DEFAULT) \
			and settings.nav_hints == Access.Hints.BALANCED and Access.nav_hints == Access.Hints.BALANCED
	if not ok:
		print("A27 Restore Defaults called save %d times and played %d blips" % [settings.writes, game.blips])
	if settings.grade != Settings.new().grade or game.tod.grade != "moon":
		print("Restore Defaults should reset Colours and keep the session's Moon override")
		ok = false
	var writes := settings.writes
	settings.camera_offer_pending = true
	game._on_setting("angle", 1)
	if settings.camera_offer_pending:
		print("A camera pick in Settings should resolve the question")
		ok = false
	settings.camera_offer_pending = true
	game._set_view(Main.FollowCamera.VIEW_HIGH, true, true, "hud")
	if settings.camera_offer_pending:
		print("A camera pick from the view button should resolve the question")
		ok = false
	game._set_view(Main.FollowCamera.VIEW_CABIN, true, true, "hud")
	if settings.writes != writes + 3 or settings.camera_above != Main.FollowCamera.VIEW_RISING or settings.camera_view != Main.FollowCamera.VIEW_CABIN:
		print("Each camera choice should save once and remember the last overhead mode")
		ok = false
	ok = _check_night_picker(game) and ok
	ok = _check_collision_picker(game) and ok
	for node: Node in [game.car, game.hud, game.sv, game.weather, game.tod.sun, game.tod, game]:
		node.free()
	return ok


## Run the early language save and the game's real launch settings, with the tool flag variants.
func _camera_launch() -> bool:
	var boot := Main.Boot.new()
	boot._settings = Settings.new()
	boot._settings.path = SCRATCH_OLD
	boot._settings.load_file()
	boot._on_language_chosen("en")
	var ok := boot._settings.last_save_ok
	boot.free()
	var player := Main.new()
	player.settings.path = SCRATCH_OLD
	player._load_settings()
	ok = (player.settings.lang == "en" and not player.settings.camera_offer_pending
			and player.fcam.mode == Main.FollowCamera.VIEW_HIGH and ok)
	player.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_OLD))
	for row: Array in [
		[["--collide=mid2", "--soft", "--quality=low", "--governor=off"], Main.FollowCamera.VIEW_HIGH],
		[["--notitle"], Main.FollowCamera.VIEW_NORMAL],
		[["--bench"], Main.FollowCamera.VIEW_NORMAL],
		[["--notitle", "--camview=6"], Main.FollowCamera.VIEW_CABIN],
		[["--notitle", "--view-bench=behind"], Main.FollowCamera.VIEW_HIGH],
		[["--view-bench=classic"], Main.FollowCamera.VIEW_NORMAL],
	]:
		var run := Main.new()
		run.flags.m = run
		run.flags.parse_with(PackedStringArray(["--nosave"] + row[0]))
		run._load_settings()
		if run.fcam.mode != row[1] or run.settings.camera_offer_pending:
			print("Unexpected launch camera %d for %s" % [run.fcam.mode, row[0]])
			ok = false
		run.free()
	print("camera launch and early language save: %s" % ("OK" if ok else "WRONG"))
	return ok


## DEV's old Medium changes the live car and leaves the saved chooser index on Medium.
func _check_collision_picker(game: DefaultsGame) -> bool:
	var panel: Control = game.hud.settings_panel
	panel.set_page("dev")
	panel.show_dev_group(0)
	var trial := CollideRules.PRESETS.find(CollideRules.MID)
	panel._groups["collide"][trial].pressed.emit()
	var ok: bool = game.car.collide == CollideRules.MID and game.settings.collide == Settings.DEFAULT_COLLIDE \
			and game._collide_preset() == CollideRules.MID2
	panel._groups["collide"][Settings.DEFAULT_COLLIDE].pressed.emit()
	ok = ok and game.car.collide == CollideRules.MID2
	print("DEV collision picker: %s" % ("old Medium live, Medium saved and selectable" if ok else "WRONG"))
	return ok


## In one visit a Colours change clears the DEV override. Its old button must work again.
func _check_night_picker(game: DefaultsGame) -> bool:
	var panel: Control = game.hud.settings_panel
	panel.open(game._settings_state())
	panel.changed.connect(game._on_setting)
	panel.set_page("dev")
	var n1: Button = panel._groups["night_look"][Grades.DEV_NIGHT.find("n1")]
	n1.pressed.emit()
	var ok: bool = game.tod.grade == "n1"
	panel.set_page("picture")
	panel._groups["grade"][Grades.SETTING.find("neon")].pressed.emit()
	panel.set_page("dev")
	ok = ok and game.tod.grade == "neon" and panel._chosen("night_look") == 0
	n1.pressed.emit()
	ok = ok and game.tod.grade == "n1" and n1.button_pressed
	print("night picker N1 → Neon → N1: %s" % ("OK" if ok else "WRONG"))
	return ok


## Fix 3b (2026-12-10): a tap on a segment row's lit option (the quality's, any row's) keeps it lit and
## asks nothing of main.gd (a re-tap re-applied the whole quality level and saved); another option
## asks once, and a tap on it again asks nothing more. play_stats.gd counts a repeated value once.
func _check_retap() -> bool:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var panel: Control = SettingsPanel.new()
	panel.pt = 3.0
	vp.add_child(panel)
	panel.open({"controls": 1, "follow": true, "traffic": 1, "quality": 0, "auto": "High", "master": 1.0, "music": 1.0,
			"effects": 1.0, "fps": 0, "weather": 0, "time": 0})
	await process_frame
	var asked := []
	panel.changed.connect(func(k: String, v: Variant) -> void: asked.append([k, v]))
	var tap := func(key: String, i: int) -> void:
		var b: Button = panel._groups[key][i]
		b.set_pressed_no_signal(not b.button_pressed)  # what a real tap on a toggle button does first
		b.pressed.emit()
	tap.call("quality", 0)
	var good: bool = asked.is_empty() and panel._chosen("quality") == 0
	tap.call("quality", 2)
	tap.call("quality", 2)
	good = good and asked == [["quality", 2]] and panel._chosen("quality") == 2
	tap.call("weather", 0)
	good = good and asked == [["quality", 2]] and panel._chosen("weather") == 0
	var third: Button = panel._groups["weather"][2]
	tap.call("season", 1)
	good = good and SettingsPanel.UiKit.pill_text(third) == Lang.pick("Śnieg", "Snow").to_upper()
	tap.call("season", 0)
	good = good and SettingsPanel.UiKit.pill_text(third) == Lang.pick("Deszcz", "Rain").to_upper()
	asked.clear()
	panel.sync({"angle": 0, "camera_offer_pending": true})
	tap.call("angle", 0)
	panel.sync({"angle": 0, "camera_offer_pending": false})
	tap.call("angle", 0)
	good = good and asked == [["angle", 0]]
	# A test's button past the panel's edge can't be tapped (the boar round-up's, 2026-12-26).
	panel.set_page("dev")
	panel.show_dev_group(3)
	await process_frame
	await process_frame
	for b: Control in panel.find_child("dev_tests", true, false).get_children():
		if b.get_global_rect().end.x > vp.size.x:
			print("DEV, TESTS: %s ends at %d of %d px" % [b, b.get_global_rect().end.x, vp.size.x])
			good = false
	asked.clear()
	var stats: Node = load("res://scripts/play_stats.gd").new()
	stats.mode = 1  # PlayStats.Mode.LOG: tracked, not sent
	stats._on_setting("quality", 2)
	stats._on_setting("quality", 2)
	stats._on_setting("quality", 3)
	var counted: int = stats.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "setting").size()
	good = good and counted == 2
	print("segment re-tap: %s (asked %s, lit quality %d, stats counted %d of 3 with one repeat)" % ["OK" if good else "WRONG",
			asked, panel._chosen("quality"), counted])
	stats.free()
	vp.queue_free()
	await process_frame
	return good


## Scrolling over an input leaves its value and the open panel alone.
func _check_wheel() -> bool:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.disable_3d = true
	root.add_child(vp)
	var panel := SettingsPanel.new()
	vp.add_child(panel)
	panel.open({"traffic": 1, "master": 1.0})
	await process_frame
	var changed: Array[String] = []
	panel.changed.connect(func(key: String, _value: Variant) -> void: changed.append(key))
	var targets: Array[Control] = [panel._stepbars["traffic"], panel._bars["master"]]
	var shade := panel.get_child(0) as ColorRect
	var press := InputEventMouseButton.new()
	press.pressed = true
	for button: MouseButton in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		press.button_index = button
		for target: Control in targets:
			target.gui_input.emit(press)
		shade.gui_input.emit(press)
	var good := changed.is_empty() and panel.visible
	changed.clear()
	panel.open({"traffic": 1, "master": 1.0})
	press.button_index = MOUSE_BUTTON_LEFT
	for target: Control in targets:
		target.gui_input.emit(press)
	good = good and changed == ["traffic", "master"]
	vp.free()
	print("settings wheel routing: %s" % ("OK" if good else "WRONG"))
	return good


## Onboarding phase 2 (13 Dec, P3): JAK GRAĆ? opens from the first tab, its sections fit the controls
## in use (Classic's GAS, arrows vs slider, Point's finger, keys, the pad) in both languages, and its
## tips buttons ask "tips" off / on and "tips_replay" (first10.gd acts on them).
func _check_howto() -> bool:
	var good := true
	for c: Array in [[1, true, true, false, false, "GAS"], [1, false, true, false, false, "Slide"], [0, false, true, false, false, "finger"],
			[1, true, false, false, true, "W is gas"], [1, true, false, true, false, "Left stick"]]:
		var secs: Array = SettingsPanel.howto_sections(c[0], c[1], c[2], c[3], c[4])
		var all := ""
		for sec: Array in secs:
			for line: Array in sec:
				good = good and line.size() == 2 and str(line[0]) != "" and str(line[1]) != "" and str(line[1]).length() <= 90
				all += str(line[1]) + " "
		good = good and secs.size() == 4 and all.contains(str(c[5])) and all.contains("QUESTS") and all.contains("HELI")
		good = good and not all.to_lower().contains("skip")  # the controls lesson can't be skipped
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var hud := Hud.new()
	vp.add_child(hud)
	var panel: Control = hud.settings_panel
	panel.open({"controls": 1, "follow": true, "pads": 1})
	await process_frame
	var on := [true]
	panel.tips_on = func() -> bool: return on[0]
	var asked := []
	panel.changed.connect(func(k: String, v: Variant) -> void: asked.append([k, v]))
	panel.set_page("general")
	await process_frame
	var b: Button = panel.find_child("howto", true, false)
	good = good and b != null and b.is_visible_in_tree()
	if b != null:
		b.pressed.emit()
	await process_frame
	good = good and panel.page() == "howto"
	var toggle: Button = panel.find_child("tips_toggle", true, false)
	if toggle != null:
		toggle.pressed.emit()
	good = good and int(panel._lit.get("tips_row", -1)) == 0  # K17-5: General's tips switch follows How to Play
	var replay: Button = panel.find_child("tips_replay", true, false)
	if replay != null:
		replay.pressed.emit()
	good = good and asked == [["tips", 0], ["tips_replay", 1]]
	panel.open({"controls": 1, "pads": 1})  # replay closes the card
	var old_lang := Lang.code
	var old_pad := Gamepad.last_pad
	for mode: String in ["pad", "keys", "touch"]:
		var pad := mode == "pad"
		hud.set_keys_mode(mode == "keys", false)
		Lang.code = Lang.EN if pad else Lang.PL
		Gamepad.last_pad = Gamepad.last_other + int(pad)
		var state := {"controls": 0 if pad else 1, "pads": 0, "follow": true}
		panel.rebuild(state)
		await process_frame
		for reopen: bool in [false, true]:
			if reopen:
				panel.close()
				panel.open(state)
				await process_frame
			var scroll := panel._howto.get_parent() as ScrollContainer
			var words := SettingsPanel.howto_word("pad_point" if pad else ("keys" if mode == "keys" else "gas"))
			var line := panel._howto.get_child(1) as Label
			good = good and panel.page() == "howto" and line.is_visible_in_tree() and line.text == Lang.pick(words[0], words[1])
			good = good and panel._howto.find_children("tips_replay", "Button", true, false).size() == 1
			good = good and scroll.scroll_vertical == 0 and (not pad or panel.focus_target().has_focus())
			scroll.scroll_vertical = 100
	Lang.code = old_lang
	Gamepad.last_pad = old_pad
	# PICTURE and ACCESS fit the smallest phone whole, in both languages: FOTKA and Left-handed were cut
	# at the foot with nothing to say the page scrolls (UI critique 2026-12-21).
	var small := SubViewport.new()
	small.size = Vector2i(1334, 750)
	small.disable_3d = true
	root.add_child(small)
	var small_hud := Hud.new()
	small.add_child(small_hud)
	var little: Control = small_hud.settings_panel
	little.open({"controls": 1, "pads": 1})
	var old_scale := Access.text_scale
	Access.text_scale = Access.LARGE_TEXT
	for code: String in [Lang.PL, Lang.EN]:
		Lang.code = code
		await process_frame
		little.rebuild({"controls": 1, "pads": 1})
		for page: String in ["picture", "access"]:
			little.set_page(page)
			await process_frame
			await process_frame
			var body := little._pages[SettingsPanel.page_of(page)] as ScrollContainer
			var tall: float = (body.get_child(0) as Control).get_combined_minimum_size().y
			if tall > body.size.y + 0.5:
				good = false
				print("settings %s %s: %.0f px of rows in %.0f px" % [page, code, tall, body.size.y])
			if page == "picture":
				for i in SettingsPanel.ANGLE.size():
					var button := little.find_child("angle_%d" % i, true, false) as Button
					var words: Array = SettingsPanel.ANGLE[i]
					if button == null or not button.is_visible_in_tree() or (button.get_child(0) as Label).text != Lang.pick(words[0], words[1]) \
							or button.get_global_rect().end.x > body.get_global_rect().end.x + 0.5:
						good = false
						print("settings: Camera choice %d should fit in Picture in %s" % [i, code])
	Access.text_scale = old_scale
	small.queue_free()
	Lang.code = old_lang
	print("how to play: %s (page %s, asked %s)" % ["OK" if good else "WRONG", panel.page(), asked])
	vp.queue_free()
	await process_frame
	return good


## UI-F01/F02/F03 (13 Dec): the two-tap NOWA GRA and PRZYWRÓĆ DOMYŚLNE never stay armed past a
## close or a rebuild (a language change), an old 4 s timer never disarms a newer arm, and a new
## game that fails leaves the panel open with the reason and the button back to NOWA GRA.
func _check_confirms() -> bool:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	vp.disable_3d = true
	root.add_child(vp)
	var panel: Control = SettingsPanel.new()
	panel.pt = 3.0
	vp.add_child(panel)
	var state := {"controls": 1, "follow": true, "traffic": 1, "quality": 0, "auto": "High", "master": 1.0, "music": 1.0,
			"effects": 1.0, "fps": 0, "weather": 0, "time": 0}
	panel.open(state)
	await process_frame
	var asked := []
	panel.changed.connect(func(k: String, v: Variant) -> void: asked.append(k))
	var ng: Button = panel._new_game_button
	var df: Button = panel._defaults_button
	var problems: Array[String] = []
	ng.pressed.emit()
	panel.close()
	panel.open(state)
	ng.pressed.emit()
	if asked.has("new_game") or not panel._new_game_armed:
		problems.append("NOWA GRA armed before a close still wiped on the first tap after it")
	panel.close()
	panel.open(state)
	df.pressed.emit()
	panel.rebuild(state)
	await process_frame
	if panel._defaults_armed:
		problems.append("PRZYWRÓĆ DOMYŚLNE stays armed after a rebuild")
	ng = panel._new_game_button
	ng.pressed.emit()
	panel.set_tab(panel._tab + 1 if panel._tab == 0 else 0)
	if panel._new_game_armed:
		problems.append("NOWA GRA stays armed on another page")
	panel.set_tab(0 if panel._tab != 0 else 1)
	ng = panel._new_game_button
	ng.pressed.emit()
	panel._disarm_new_game(panel._confirm_gen - 1)  # a stale timer from an older arm
	if not panel._new_game_armed:
		problems.append("an old arm's timer disarmed the new one")
	ng.pressed.emit()
	panel.new_game_failed()  # main.gd calls this when the save could not be wiped
	if not asked.has("new_game") or not panel.visible or panel._new_game_armed:
		problems.append("a failed new game: asked %s, panel visible %s, armed %s" % [asked, panel.visible, panel._new_game_armed])
	# Android safety (2026-12-22): BRING BACK THE PREVIOUS GAME shows only when one is kept, and asks twice.
	if panel._previous_button.visible:
		problems.append("the previous game is offered when none is kept")
	panel.sync(state.merged({"previous": true}))
	panel._previous_button.pressed.emit()
	if not panel._previous_button.visible or asked.has("previous_game"):
		problems.append("the previous game: hidden, or taken on the first tap")
	panel._previous_button.pressed.emit()
	if not asked.has("previous_game"):
		problems.append("the previous game: the second tap did nothing")
	# Arming one confirm takes the others back: their timer is stale by then and would never do it.
	for pair: Array in [["_on_new_game_pressed", "_on_previous_pressed", "_new_game_armed"],
			["_on_previous_pressed", "_on_defaults_pressed", "_previous_armed"],
			["_on_defaults_pressed", "_on_new_game_pressed", "_defaults_armed"]]:
		panel._disarm_confirms()
		panel.call(pair[0])
		panel.call(pair[1])
		if panel.get(pair[2]):
			problems.append("%s stays armed after another confirm was armed" % pair[2])
	print("settings confirms: %s%s" % ["OK" if problems.is_empty() else "WRONG", "" if problems.is_empty() else " " + str(problems)])
	vp.queue_free()
	await process_frame
	return problems.is_empty()


class CountingSettings extends Settings:
	var writes := 0

	func save() -> void:
		writes += 1


class DefaultsGame extends Main:
	var blips := 0

	func _blip_sound() -> void:
		blips += 1

	func _apply_style() -> void:
		pass

	func _apply_extras() -> void:
		pass


## 3D padel for Saturday's testers (release, 2026-12-18): a missing file is Auto; the old on/off key's
## on still means on and its off (the old default) loads as Auto; Auto, off and on round-trip; Auto
## offers the 3D court from High graphics up and keeps the pixel match alone on Low and Medium.
func _check_padel_3d() -> bool:
	const Door := preload("res://scripts/padel_door.gd")
	var good := true
	var fresh := Settings.new()
	fresh.path = "user://settings_check_missing.cfg"
	fresh.load_file()
	if fresh.padel_3d != Settings.AUTO:
		print("  padel 3D: a missing file gives %d, not Auto" % fresh.padel_3d)
		good = false
	for c: Array in [[{"padel_3d": true}, 1], [{"padel_3d": false}, Settings.AUTO], [{"padel_3d_mode": 0}, 0],
			[{"padel_3d_mode": 1}, 1], [{"padel_3d_mode": Settings.AUTO}, Settings.AUTO], [{"padel_3d_mode": 7}, 1]]:
		var cfg := ConfigFile.new()
		for k: String in (c[0] as Dictionary):
			cfg.set_value("debug", k, c[0][k])
		cfg.save(SCRATCH_OLD)
		var s := Settings.new()
		s.path = SCRATCH_OLD
		s.load_file()
		if s.padel_3d != int(c[1]):
			print("  padel 3D: %s loads as %d, wanted %d" % [c[0], s.padel_3d, c[1]])
			good = false
	if FileAccess.file_exists(SCRATCH_OLD):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_OLD))
	for q in range(Tiers.NAMES.size()):
		if Door.offers_3d(Settings.AUTO, q) != (q >= Door.AUTO_3D_FROM) or Door.offers_3d(0, q) or not Door.offers_3d(1, q):
			print("  padel 3D: graphics level %s offers the wrong courts" % Tiers.NAMES[q])
			good = false
	if SettingsPanel.AUTO_OFF_ON.size() != 3:
		print("  padel 3D: the switch is not Auto, Off, On")
		good = false
	return good

func _check_tasting_default() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("debug", "tasting2", false)
	cfg.save(SCRATCH_OLD)
	var s := Settings.new()
	s.path = SCRATCH_OLD
	s.load_file()
	var upgraded := s.tasting2
	s.tasting2 = false
	s.device = ""
	s.save()
	var reloaded := Settings.new()
	reloaded.path = SCRATCH_OLD
	reloaded.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_OLD))
	var ok := Settings.new().tasting2 and upgraded and not reloaded.tasting2
	if not ok:
		print("tasting2: new and upgraded players should get 2.0, and the current DEV override should survive reload")
	return ok
