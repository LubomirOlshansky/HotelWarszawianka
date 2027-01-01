extends RefCounted
## Loop 2a: the player's settings, kept between sessions in user://settings.cfg (a
## ConfigFile beside the wallet's save.cfg, which wallet.gd rewrites whole): the control
## scheme and (for Classic) the camera, the traffic level, quality, three volumes and the
## performance overlay; loop 2b: the frame rate (60, or 30 to save the battery); loop 2e: the
## picture style (it moved off the driving screen into Settings; the time of
## day and the rain are the world's state and start by day and dry). `--nosave` neither reads
## nor writes it; command-line flags (`--controls= --traffic= --quality= --fixed --perf
## --style=`) win for that run and are not saved unless the player then changes the setting.
## Loop G1b's `[auto_image]` section (Auto's sharp image and its fallback) is gone since the
## iPhone 11 slowdown fix (2026-12-06, tiers.gd): an old file's section is not read, and the next
## save leaves it out.
## Loop 3h slice 1 (save v2): the file carries `[meta] version` (VERSION, 2); a file without it is
## version 1 and loads as before (loop G1's High → Auto rule is that migration); the next save
## writes version 2. A file from a newer version is read and never overwritten.

## Both maps follow this choice even while the game clock is paused.
signal map_night_changed(on: bool)

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Tiers := preload("res://scripts/tiers.gd")
const SafeFile := preload("res://scripts/safe_file.gd")
const PATH := "user://settings.cfg"
## Loop 3h slice 1: the settings file's format version (1: before loop 3h, no `[meta]`).
const VERSION := 2
## F 2026-11-16 (TestFlight build 12): the players' defaults for the collision answer (2: mid) and the
## fences that break (on).
const DEFAULT_COLLIDE := 2
const DEFAULT_SOFT := true
## Traffic levels: traffic.gd's density (Busy = 1.0, the level before loop 2a) and the
## share of the pedestrians. Busy's target is more than the spawner can place in the band
## round the view (about 44 cars at the default view, wanted 70), so the densities are set
## from the cars that really appear (bench, default view): Busy 26 on screen, Normal ~17
## (0.65 of it, the new default: the player asked for a little less), Low ~10 (0.4),
## Almost empty ~5. Pedestrians follow more gently (about the square root of those shares).
const TRAFFIC := [0.1, 0.22, 0.38, 1.0]
const PEOPLE := [0.45, 0.65, 0.8, 1.0]
const TRAFFIC_NAMES := ["Almost empty", "Low", "Normal", "Busy"]
const TRAFFIC_KEYS := ["empty", "low", "normal", "busy"]
## The default for a fresh save: Low (F, 2026-11-01: the default was too heavy). Saves keep their choice.
const DEFAULT_TRAFFIC := 1
## How many collision presets can be saved (collide_rules.gd PRESETS: v1, soft, mid, firm;
## not preloaded here: settings.gd is loaded before the title shows, check_boot.gd).
const COLLIDE_PRESETS := 4

## drive_controls.gd: POINT, CLASSIC, FIXED. Classic (steer left / right, GAS and BRAKE) is
## the only scheme in Settings since 2026-11-10 (F: remove the point-to-go option); Point and
## Fixed stay in drive_controls.gd for the --controls= test flag only.
const DEFAULT_CONTROLS := 1
var controls := DEFAULT_CONTROLS
## Classic's touch steering: PADS_SLIDER (1, the default since F 2026-11-14: the sliding steering
## strip) or PADS_ARROWS (0: fixed see-through arrows bottom left, F 2026-11-13). Both have the
## see-through GAZ / HAMULEC pedals bottom right. Settings → Jazda → Sterowanie, key "pads". A save
## without `[controls] pads_default` (every save before 2026-11-14) starts on the slider once, then
## keeps the player's choice.
const PADS_ARROWS := 0
const PADS_SLIDER := 1
var pads := PADS_SLIDER
## Classic only: the camera follows the car (CAM toggles it); Point always follows, Fixed never.
var classic_follow := true
var traffic := DEFAULT_TRAFFIC
## tiers.gd: AUTO (-1, the default since loop G1: the level Auto picks for the device) or
## Low, Medium, High, Ultra (0-3). A file saved before G1 (no `tiers` key) that says High
## loads as Auto, once: High was the default then, not a choice; the next save marks the file.
const AUTO := -1
const HIGH := 2
const ULTRA := 3
const EXPERIMENTAL := 4
const BLOCKS := 5            ## tiers.gd BLOCKS
var quality := AUTO
## Perf thread (2026-11-19): Experimental is saved like any level. quality_keep.gd sets this before a
## launch at Experimental and clears it after 10 s of frames; a launch that finds it still set (the
## last one never got going: a crash on the 8192 shadow map) loads Ultra instead, once (`quality_guarded`).
var quality_pending := false
var quality_guarded := false
## Perf thread (F 2026-11-20): Obraz Piksel / Pełny: the 3D image at the screen's own pixels on any
## level (tiers.gd full_image). Off by default: x2 on a phone is what holds 60.
var image_full := false
## Perf thread (2026-11-23): Auto's level steps down by this many after sessions that struggled, and
## back up one after DROP_CALM calm sessions (quality_keep.gd); `auto_calm` counts those.
var auto_drop := 0
## Auto and the Blocks level (quality_keep.gd `_auto_verdict`): 1 after a session that struggled at Low (Auto draws
## blocks, tiers.gd `wants_blocks`), -1 once calm sessions on blocks earned Low another try, 2 when that struggled
## too: blocks until the next build.
var auto_blocks := 0
## Build 20 T5: the loading bar's phase times (title.gd PHASES -> ms), kept half and half from the
## launches before, so the bar's shares match this phone (title.gd `phase`, `_keep_plan`).
var load_bar: Dictionary = {}
## The phone these values were kept on (load_file; a check gives another).
var device := OS.get_model_name()
var auto_calm := 0
## Graphics settings review (2026-12-24), quality_keep.gd: Auto one level above the device's (`auto_rise` 0 or 1)
## after `auto_smooth` smooth sessions in a row; `auto_rise_no` when it could not hold it (this build),
## `auto_rise_pending` while a session at it is in the foreground. `auto_base` and `auto_build` are the
## device's level and the build all of these were measured on (-1 and "": a save from before).
var auto_rise := 0
var auto_smooth := 0
var auto_rise_no := false
var auto_rise_pending := false
var auto_base := -1
var auto_build := ""
## 0..1 each: everything, the radio (Music bus), the effects (SFX and Ambience buses).
var master := 1.0
var music := 1.0
var effects := 1.0
var perf := false
## Loop 2b: frames per second, 60 (the default; ProMotion phones would otherwise run at 120 and
## warm up) or 30 (battery saver).
const FPS := [60, 30]
var fps := 60
## The follow-camera loop (2026-10-30): the driving view's height in metres, the player's zoom
## (follow_camera.gd VIEWS). The start view is START_VIEW, 28 m (F 2026-12-25; was 40 m from build 20,
## 65 m before). A save keeps the zoom it has, but one still on the old start moves to the new one once.
var view := FollowCamera.START_VIEW
## The `view_default` the save writes: 1 the 28 m start.
const VIEW_DEFAULT := 1
## F, 2026-11-07: the camera's angle over the ground in degrees (follow_camera.gd PITCHES; 30, the
## game's look, is the default). Since the camera rework (2026-12-05) Obraz offers Klasyczna (30°)
## and Wznosząca (`camera_view` VIEW_RISING), key "angle"; the other angles are DEV's test slider.
var pitch := FollowCamera.DEFAULT_PITCH
## F 2026-12-03: DEV → "Okno przez budynki (test)", the see-through window's size as a share of the
## game's (follow_camera.gd GHOST_SCALES; 1 the default). Key "ghost_scale".
var ghost_scale := 1.0
## Circle Back, the chair race's 3D floor (chair_race.gd, scripts/chair3d/): DEV → "Krzesła 3D · Chairs 3D",
## key "chairs_3d". On (F 2026-12-18: in the Saturday build), the Spire's lift offers floor 38 beside
## floor 45 on phones at High and up (chair_race.gd `offers_3d`); Low and Medium, or off, keep the pixel
## race alone and load no 3D asset.
var chairs_3d := true
## DEV's extra starts on the map and in the street. Koszyki and Karowa open for everyone after the opening.
## The other closed courses still need a street spot and this switch (closed_race.gd `_spots_on`).
var race_spots := false
## Behind is the fresh driving view. Files made before the camera key keep Classic.
const DEFAULT_CAMERA_VIEW := FollowCamera.VIEW_HIGH
var camera_view := DEFAULT_CAMERA_VIEW
## The overhead choice still belongs to the player while a street view is saved.
var camera_above := FollowCamera.VIEW_NORMAL
## Only an older file at standard Classic is eligible for the one-time question (hints.gd).
var camera_offer_pending := false
## F 2026-11-20: Promo Mode (promo_mode.gd), DEV → "Tryb promo · Promo mode", key "promo"; off by
## default. `promo_shots`: its saved frames, "x,y,z,yaw,pitch,size,hour,date" each.
var promo := false
## Stats thread 2026-11-21: DEV → "Test device (stats)": marks this device's events `test_device=true` so PostHog can
## filter F's own devices out (play_stats.gd). Off by default, key "test_device".
var test_device := false
## F 2026-11-26: DEV → "Tajny klient · Secret customer": the opening mission (tajny_klient.gd)
## in place of the first-ten-minutes guide, on a fresh save from the next launch. On by default since
## story PR 2 (F: "Tajny klient ON for everyone"), saved under "tajny_on" so an older file's "tajny"
## off (the old default) does not keep it off.
var tajny := true
## The Palm uses the pixel tasting by default. DEV can select the original tasting.
var tasting2 := true
## The 3D padel court beside the pixel one (padel_door.gd offers_3d), DEV → "Padel 3D": AUTO (-1, on
## where the graphics run at High or better, the pixel match alone on weaker phones), 0 off, 1 on.
## Saved as "padel_3d_mode" so the old on/off key (off by default) does not hold it off.
var padel_3d := AUTO
var promo_shots := PackedStringArray()
## Loop 2e: main.gd STYLES (Sharp, Fine, Clean, Chunky). The Retro filter setting (key display/vhs) was removed
## 2026-11-22 (F: it did not work on phones); an old file that still has the key is simply not read.
var style := 0
## The colour look (grades.gd SETTING: 0 "warsaw", shown as Natural, the default; 1 Neon; 2 Classic, the picture
## before 2026-11-15). Settings → Obraz → Kolory, key "grade".
var grade := 0
## The map switch sets this and calls save(). Loading a file also updates any open maps.
var map_night := false:
	set(on):
		if map_night != on:
			map_night = on
			map_night_changed.emit(on)
## Whether the player ever used the map's sun / moon switch; until then the minimap follows the
## lamps (night at night) and the full map is light (audit 13 Dec).
var map_look_chosen := false:
	set(on):
		if map_look_chosen != on:
			map_look_chosen = on
			# The applied look depends on both fields: re-apply when either changes (review 28).
			map_night_changed.emit(map_night)
## F's asks (2026-10-30): the pedestrian zones' 20 km/h cap (ped_zones.gd, loop 3d-1) and its
## pill, off by default (driving made easier); Settings → JAZDA turns it on. The guards stand in
## the zones either way, and the footway clamp is not part of it.
var zone_cap := false
## H1 (F 2026-11-22): the Realnie switch, the car with weight (car.gd GROUNDED, F 2026-11-04 "too
## arcade"): 0 off, 1 on (the default since F 2026-12-21: "the realistic one drifts better, make it
## the default"; a save from before, `handling_default` under 1, starts on once, then keeps the
## player's choice). DEV page, key "handling" (before H1 it held 0 Cruise, 1 Sport, 2 Grounded;
## `load` moves those saves over).
var handling := 1
## The `handling_default` the save writes: 1 the Realnie default (2026-12-21).
const HANDLING_DEFAULT := 1
## H1: „Charakter jazdy" 0..1, Spokojnie to Sportowo (car.gd set_character, CRUISE_AT), one slider
## for what Cruise/Sport and the sensitivity did. Settings → Jazda, key "character".
## About two thirds of the way to Sport's steering, with Cruise's grip (car.gd CRUISE_AT).
const CHARACTER_DEFAULT := 0.65
var character := CHARACTER_DEFAULT
## Beta values (2026-11-04): the lane assist (lane_assist.gd), Classic only. Settings → Jazda, key
## "lane_assist". On by default from 2026-11-13 (F: "A + lane assist", with the fixed arrows) to
## 2026-12-03; off by default since (PT-81, F: "remove the default lane assist"): a save from before
## (`lane_assist_default` under 2) starts off once, then keeps the player's choice.
var lane_assist := false
## The `lane_assist_default` the save writes: 1 the on default (2026-11-13), 2 the off one (PT-81).
const LANE_ASSIST_DEFAULT := 2
## The rivals in a race (ladder.gd EASIER, NORMAL, HARDER; docs/design/race-difficulty.md): 0 Luzik,
## 1 Normalnie (the default), 2 Ostro. Settings → GRA, key "rivals"; read at each race's start.
const RIVALS_LEVELS := 3
var rivals := 1
## Phase 0.2 (docs/GAMEPLAY_PLAN.md): the city's chattiness, chatter.gd GAPS: 0 Mało, 1 Średnio (the
## default), 2 Dużo. Settings → ŚWIAT, key "chatter".
var chatter := 1
## The city objects plan, settings rows (F 2026-11-14): the car's collision answer, an index into
## collide_rules.gd PRESETS (0 v1 "Klasyczne", the default; 1 soft, 2 mid, 3 firm), Settings → ŚWIAT,
## key "collide"; `--collide=` wins for a run. F 2026-11-16 (TestFlight build 12): Medium (2, "mid") is
## the default, and an older file (no `collide_default` key) starts on it once, then keeps the choice.
var collide := DEFAULT_COLLIDE
## Step 7's fences and hedges that break (soft_things.gd), DEV page, key "soft_fences". On by default
## since F 2026-11-16 (TestFlight build 12; before: off, "on for you only, off for testers"); an older
## file (no `collide_default` key) starts on once, then keeps the choice. `--no-soft` keeps them hard
## for a run, `--soft` breakable. A `--nosave` run (the checks) keeps the old measured defaults, hard
## fences and v1, unless a flag says otherwise (main.gd `_soft_on`, `_collide_preset`).
var soft_fences := DEFAULT_SOFT
## The beta's anonymous play stats (play_stats.gd, docs/STATS.md), Settings → DŹWIĘK beside the
## language, key "stats". On by default (F 2026-11-15: no consent card in the beta, an off switch
## in Settings); off stops sending at once and drops what waits to be sent.
var stats := true
## Accessibility (access.gd, Settings → ŁATWOŚĆ): larger HUD text, calm (no flashing or shaking),
## colour-safe markers, the phone's vibration, and the quest stop assist.
var text_large := false
var calm := false
var color_safe := false
var vibration := true
var stop_assist := true
## Accessibility (2026-11-01): the pedals on the left, the stick on the right (hud.gd).
var left_handed := false
## Accessibility (2026-11-26, the kebab stand): the sauce pours itself (access.gd auto_pour).
var auto_pour := false
## The mission arrow (F 2026-12-03, access.gd `arrow`): 0 Trasa (the road route, the default),
## 1 Prosto (straight at the target, the arrow before), 2 Wył. (no edge arrow). Settings → DOSTĘP,
## key "arrow".
var arrow := 0
## Turn cue look (access.gd Hints): Cicho, Zwykle (default), Wyraźnie.
const NAV_HINTS_BALANCED := 1
var nav_hints := NAV_HINTS_BALANCED
## The weather (weather.gd modes, F 2026-12-05): 0 Zmienna · Showers (random short showers, the
## default), 1 Sucho · Dry, 2 Deszcz · Rain. Settings → GRA, key "weather".
var weather := 0
## The season (weather.gd set_season, F 2026-12-14, for testing): 0 Lato · Summer (the default),
## 1 Zima · Winter (snow on the city and the road). Settings → GRA, key "season".
var season := 0
## The language (lang.gd): "" until the player picks one (then the phone decides), "pl" or "en".
var lang := ""
## False with --nosave: nothing is read or written.
var persistent := true
## Where it is kept (tools/check_settings.gd points it at a scratch file).
var path := PATH
## Loop 3h slice 1: the version of the file as loaded (0: no file); true when it is newer than
## VERSION (then save() leaves it alone).
var loaded_version := 0
var newer := false


## Settings redesign step 5 (F 2026-11-23): OGÓLNE → PRZYWRÓĆ DOMYŚLNE. The settings panel's values
## (settings_panel.gd rows) for the player's own settings as a fresh file has them; call it on
## `Settings.new()`. The language, the stats choice and the DEV switches are left alone.
func player_defaults() -> Dictionary:
	return {"pads": pads, "character": character, "lane_assist": int(lane_assist), "rivals": rivals, "weather": 0, "season": 0, "traffic": traffic,
			"angle": maxi(0, FollowCamera.camera_row(camera_view, pitch)), "grade": grade, "quality": quality + 1,
			"fps": maxi(0, FPS.find(fps)), "image": int(image_full), "master": master, "music": music, "effects": effects,
			"text_large": int(text_large), "calm": int(calm), "color_safe": int(color_safe), "vibration": int(vibration),
			"stop_assist": int(stop_assist), "left_handed": int(left_handed), "auto_pour": int(auto_pour), "arrow": arrow, "nav_hints": nav_hints}


func load_file() -> void:
	if not persistent:
		return
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	loaded_version = int(cfg.get_value("meta", "version", 1))
	newer = loaded_version > VERSION
	controls = clampi(int(cfg.get_value("controls", "scheme", controls)), 0, 2)
	# 2026-11-10 (F): the Point option is gone from the game, so a saved Point (or Fixed) scheme loads
	# as Classic; the camera on / off row keeps the follow choice (classic_follow).
	var saved_scheme := controls
	controls = DEFAULT_CONTROLS
	classic_follow = bool(cfg.get_value("controls", "classic_follow", classic_follow))
	pads = clampi(int(cfg.get_value("controls", "pads", pads)), PADS_ARROWS, PADS_SLIDER)
	if not cfg.has_section_key("controls", "pads_default"):
		pads = PADS_SLIDER  # F 2026-11-14: the slider is the default again, once for every older save
	if saved_scheme == 2:  # Fixed camera was Point's still-camera twin: Classic with the camera off
		classic_follow = false
	traffic = clampi(int(cfg.get_value("world", "traffic", traffic)), 0, TRAFFIC.size() - 1)
	quality = clampi(int(cfg.get_value("world", "quality", quality)), AUTO, EXPERIMENTAL)
	if Tiers.blocks_available() and quality == Tiers.LOW and bool(cfg.get_value("world", "blocks", false)):
		quality = BLOCKS
	quality_pending = bool(cfg.get_value("world", "quality_pending", false))
	image_full = bool(cfg.get_value("display", "image_full", false))
	auto_drop = clampi(int(cfg.get_value("world", "auto_drop", 0)), 0, 3)
	auto_blocks = clampi(int(cfg.get_value("world", "auto_blocks", 0)), -1, 2)
	auto_calm = maxi(int(cfg.get_value("world", "auto_calm", 0)), 0)
	auto_rise = clampi(int(cfg.get_value("world", "auto_rise", 0)), 0, 1)
	auto_smooth = maxi(int(cfg.get_value("world", "auto_smooth", 0)), 0)
	auto_rise_no = bool(cfg.get_value("world", "auto_rise_no", false))
	auto_rise_pending = bool(cfg.get_value("world", "auto_rise_pending", false))
	auto_base = clampi(int(cfg.get_value("world", "auto_base", -1)), -1, ULTRA)
	auto_build = str(cfg.get_value("world", "auto_build", ""))
	load_bar = {}
	if cfg.has_section("load_bar"):
		for k: String in cfg.get_section_keys("load_bar"):
			load_bar[k] = clampi(int(cfg.get_value("load_bar", k, 0)), 1, 120000)
	if quality_pending and quality == EXPERIMENTAL:
		quality = ULTRA
		quality_pending = false
		quality_guarded = true
	if quality == HIGH and not cfg.has_section_key("world", "tiers"):
		quality = AUTO
	# Android safety (2026-12-22): a phone's backup brings this file to another phone. What was
	# measured on, or picked for, the old one's graphics chip starts again there.
	var was := str(cfg.get_value("device", "model", device))
	if was != device:
		print("settings: from another phone (%s, this is %s): quality back to Auto" % [was, device])
		quality = AUTO
		quality_guarded = false
		quality_pending = false
		image_full = false
		auto_drop = 0
		auto_blocks = 0
		auto_calm = 0
		auto_base = -1  # quality_keep.gd then forgets the rest too
		load_bar = {}
	master = clampf(float(cfg.get_value("sound", "master", master)), 0.0, 1.0)
	music = clampf(float(cfg.get_value("sound", "music", music)), 0.0, 1.0)
	effects = clampf(float(cfg.get_value("sound", "effects", effects)), 0.0, 1.0)
	perf = bool(cfg.get_value("debug", "perf", perf))
	chairs_3d = bool(cfg.get_value("debug", "chairs_3d", chairs_3d))
	race_spots = bool(cfg.get_value("debug", "race_spots", race_spots))
	fps = int(cfg.get_value("display", "fps", fps))
	if not fps in FPS:
		fps = FPS[0]
	style = clampi(int(cfg.get_value("display", "style", style)), 0, 3)
	grade = clampi(int(cfg.get_value("display", "grade", grade)), 0, Grades.SETTING.size() - 1)
	map_look_chosen = bool(cfg.get_value("display", "map_look_chosen", false))
	map_night = bool(cfg.get_value("display", "map_night", false))
	view = clampf(float(cfg.get_value("display", "view", view)), FollowCamera.VIEWS[0], FollowCamera.VIEWS[-1])
	if int(cfg.get_value("display", "view_default", 0)) < VIEW_DEFAULT and is_equal_approx(view, FollowCamera.OLD_START_VIEW):
		view = FollowCamera.START_VIEW
	pitch = float(cfg.get_value("display", "pitch", pitch))
	if not pitch in FollowCamera.PITCHES and not pitch in FollowCamera.TEST_PITCHES:
		pitch = FollowCamera.DEFAULT_PITCH
	ghost_scale = float(cfg.get_value("display", "ghost_scale", ghost_scale))
	if not ghost_scale in FollowCamera.GHOST_SCALES:
		ghost_scale = 1.0
	var saved_camera: Variant = cfg.get_value("display", "camera_view", FollowCamera.VIEW_NORMAL)
	camera_view = FollowCamera.valid_view(saved_camera)
	if not saved_camera is int or saved_camera != camera_view:
		camera_view = DEFAULT_CAMERA_VIEW
		pitch = FollowCamera.DEFAULT_PITCH
	var above: Variant = cfg.get_value("display", "camera_above", FollowCamera.VIEW_NORMAL)
	camera_above = camera_view if camera_view in [FollowCamera.VIEW_NORMAL, FollowCamera.VIEW_RISING] else FollowCamera.above(above)
	camera_offer_pending = not newer and FollowCamera.camera_row(camera_view, pitch) == 0 \
			and not bool(cfg.get_value("display", "camera_offer_done", false))
	promo = bool(cfg.get_value("debug", "promo", promo))
	test_device = bool(cfg.get_value("debug", "test_device", test_device))
	tajny = bool(cfg.get_value("debug", "tajny_on", tajny))
	tasting2 = bool(cfg.get_value("debug", "tasting2_on", true))
	padel_3d = clampi(int(cfg.get_value("debug", "padel_3d_mode", 1 if bool(cfg.get_value("debug", "padel_3d", false)) else AUTO)), AUTO, 1)
	promo_shots = PackedStringArray(cfg.get_value("debug", "promo_shots", promo_shots))
	zone_cap = bool(cfg.get_value("game", "zone_cap", zone_cap))
	if cfg.has_section_key("game", "character"):
		handling = clampi(int(cfg.get_value("game", "handling", handling)), 0, 1)
		character = clampf(float(cfg.get_value("game", "character", character)), 0.0, 1.0)
	else:
		character = migrate_character(int(cfg.get_value("game", "handling", 0)),
				float(cfg.get_value("game", "sensitivity", 0.5)))
		handling = 1 if int(cfg.get_value("game", "handling", 0)) == 2 else 0
	if int(cfg.get_value("game", "handling_default", 0)) < HANDLING_DEFAULT:
		handling = 1
	lane_assist = bool(cfg.get_value("game", "lane_assist", lane_assist))
	if int(cfg.get_value("game", "lane_assist_default", 0)) < LANE_ASSIST_DEFAULT:
		lane_assist = false
	chatter = clampi(int(cfg.get_value("world", "chatter", chatter)), 0, 2)
	rivals = clampi(int(cfg.get_value("game", "rivals", rivals)), 0, RIVALS_LEVELS - 1)
	collide = clampi(int(cfg.get_value("game", "collide", collide)), 0, COLLIDE_PRESETS - 1)
	soft_fences = bool(cfg.get_value("game", "soft_fences", soft_fences))
	if not cfg.has_section_key("game", "collide_default"):
		# F 2026-11-16: the two rows were on the hidden DEV page, so an older file holds the old
		# defaults, not a choice: once, the new ones.
		collide = DEFAULT_COLLIDE
		soft_fences = DEFAULT_SOFT
	stats = bool(cfg.get_value("game", "stats", stats))
	text_large = bool(cfg.get_value("access", "text_large", text_large))
	calm = bool(cfg.get_value("access", "calm", calm))
	color_safe = bool(cfg.get_value("access", "color_safe", color_safe))
	vibration = bool(cfg.get_value("access", "vibration", vibration))
	stop_assist = bool(cfg.get_value("access", "stop_assist", stop_assist))
	left_handed = bool(cfg.get_value("access", "left_handed", left_handed))
	auto_pour = bool(cfg.get_value("access", "auto_pour", auto_pour))
	arrow = clampi(int(cfg.get_value("access", "arrow", arrow)), 0, 2)
	nav_hints = clampi(int(cfg.get_value("access", "nav_hints", NAV_HINTS_BALANCED)), 0, 2)
	weather = clampi(int(cfg.get_value("game", "weather", weather)), 0, 2)
	season = clampi(int(cfg.get_value("game", "season", season)), 0, 1)
	lang = str(cfg.get_value("game", "lang", lang))
	if lang != "" and not lang in ["pl", "en"]:
		lang = ""


## Title-free tools start in Classic. A view bench also seeds the in-memory choice it will cycle.
func launch_camera(show_title: bool, requested: int, view_bench: bool) -> int:
	if view_bench:
		camera_view = requested
	elif not show_title and not persistent:
		camera_view = FollowCamera.VIEW_NORMAL
	if requested >= 0:
		return requested
	return camera_view


## An explicit choice, including Restore Defaults, resolves the question even if the view stays.
func choose_camera(mode: int) -> void:
	if mode in [FollowCamera.VIEW_NORMAL, FollowCamera.VIEW_RISING]:
		camera_above = mode
	camera_view = mode
	camera_offer_pending = false


## Quality audit (2026-12-04): whether the last save() reached the disk (false: not persistent, a
## newer file kept, or the write failed), so a decision that must survive the launch can say so.
var last_save_ok := false


func save() -> void:
	last_save_ok = false
	if not persistent or newer:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", VERSION)
	cfg.set_value("controls", "scheme", controls)
	cfg.set_value("controls", "classic_follow", classic_follow)
	cfg.set_value("controls", "pads", pads)
	cfg.set_value("controls", "pads_default", 1)
	cfg.set_value("controls", "classic_default", 1)
	cfg.set_value("world", "traffic", traffic)
	# Blocks is kept as Low and a key of its own: a build without it would take 5 for Max, on the weakest phones.
	cfg.set_value("world", "quality", 0 if quality == BLOCKS else quality)
	cfg.set_value("world", "blocks", quality == BLOCKS)
	cfg.set_value("world", "auto_blocks", auto_blocks)
	cfg.set_value("world", "quality_pending", quality_pending)
	cfg.set_value("display", "image_full", image_full)
	cfg.set_value("world", "auto_drop", auto_drop)
	cfg.set_value("world", "auto_calm", auto_calm)
	cfg.set_value("world", "auto_rise", auto_rise)
	cfg.set_value("world", "auto_smooth", auto_smooth)
	cfg.set_value("world", "auto_rise_no", auto_rise_no)
	cfg.set_value("world", "auto_rise_pending", auto_rise_pending)
	cfg.set_value("world", "auto_base", auto_base)
	cfg.set_value("world", "auto_build", auto_build)
	for k: String in load_bar:
		cfg.set_value("load_bar", k, int(load_bar[k]))
	cfg.set_value("world", "tiers", 1)
	cfg.set_value("device", "model", device)
	cfg.set_value("sound", "master", snappedf(master, 0.01))
	cfg.set_value("sound", "music", snappedf(music, 0.01))
	cfg.set_value("sound", "effects", snappedf(effects, 0.01))
	cfg.set_value("debug", "perf", perf)
	cfg.set_value("debug", "chairs_3d", chairs_3d)
	cfg.set_value("debug", "race_spots", race_spots)
	cfg.set_value("display", "fps", fps)
	cfg.set_value("display", "style", style)
	cfg.set_value("display", "grade", grade)
	cfg.set_value("display", "map_night", map_night)
	cfg.set_value("display", "map_look_chosen", map_look_chosen)
	cfg.set_value("display", "view", view)
	cfg.set_value("display", "view_default", VIEW_DEFAULT)
	cfg.set_value("display", "pitch", pitch)
	cfg.set_value("display", "ghost_scale", ghost_scale)
	cfg.set_value("display", "camera_view", camera_view)
	cfg.set_value("display", "camera_above", camera_above)
	cfg.set_value("display", "camera_offer_done", not camera_offer_pending)
	cfg.set_value("debug", "promo", promo)
	cfg.set_value("debug", "test_device", test_device)
	cfg.set_value("debug", "tajny_on", tajny)
	cfg.set_value("debug", "tasting2_on", tasting2)
	cfg.set_value("debug", "padel_3d_mode", padel_3d)
	cfg.set_value("debug", "promo_shots", promo_shots)
	cfg.set_value("game", "zone_cap", zone_cap)
	cfg.set_value("game", "handling", handling)
	cfg.set_value("game", "handling_default", HANDLING_DEFAULT)
	cfg.set_value("game", "character", snappedf(character, 0.05))
	cfg.set_value("game", "lane_assist", lane_assist)
	cfg.set_value("game", "lane_assist_default", LANE_ASSIST_DEFAULT)
	cfg.set_value("game", "collide_default", 1)
	cfg.set_value("world", "chatter", chatter)
	cfg.set_value("game", "rivals", rivals)
	cfg.set_value("game", "collide", collide)
	cfg.set_value("game", "soft_fences", soft_fences)
	cfg.set_value("game", "stats", stats)
	cfg.set_value("access", "text_large", text_large)
	cfg.set_value("access", "calm", calm)
	cfg.set_value("access", "color_safe", color_safe)
	cfg.set_value("access", "vibration", vibration)
	cfg.set_value("access", "stop_assist", stop_assist)
	cfg.set_value("access", "left_handed", left_handed)
	cfg.set_value("access", "auto_pour", auto_pour)
	cfg.set_value("access", "arrow", arrow)
	cfg.set_value("access", "nav_hints", nav_hints)
	cfg.set_value("game", "weather", weather)
	cfg.set_value("game", "season", season)
	if lang != "":
		cfg.set_value("game", "lang", lang)
	last_save_ok = SafeFile.write(cfg, path) == OK  # TD-8: a temp file, then one rename, never half a file


func summary() -> String:
	return "controls %d pads %d, classic camera %s, traffic %s, quality %s, volume %.0f/%.0f/%.0f %%, perf %s, %d fps, style %d, camera view %d, zone cap %s, handling %d character %.2f lane %s rivals %d chatter %d, collide %d soft fences %s stats %s, access large %s calm %s colour-safe %s vibration %s assist %s left-handed %s arrow %d" % [
			controls, pads, "follow" if classic_follow else "fixed", TRAFFIC_NAMES[traffic], "auto" if quality == AUTO else str(quality),
			master * 100.0, music * 100.0, effects * 100.0, perf, fps, style, camera_view, zone_cap, handling, character, lane_assist, rivals, chatter, collide, soft_fences, stats, text_large, calm, color_safe, vibration, stop_assist, left_handed, arrow]


static func parse_traffic(v: String) -> int:
	var k := TRAFFIC_KEYS.find(v.to_lower())
	return k if k >= 0 else clampi(int(v), 0, TRAFFIC.size() - 1)


## H1: a save from before the slider (handling 0 Cruise, 1 Sport, 2 Grounded; sensitivity 0..1, 0.5
## as is) as „Charakter jazdy": Sport is the slider's right end; Cruise was the default nobody chose
## (the modes sat on the DEV page), so it starts at the new default; Grounded keeps the default under
## Realnie. A moved sensitivity shifts the slider by half its offset.
static func migrate_character(old_handling: int, old_sensitivity: float) -> float:
	var c := 1.0 if old_handling == 1 else CHARACTER_DEFAULT
	return clampf(snappedf(c + (clampf(old_sensitivity, 0.0, 1.0) - 0.5) * 0.5, 0.05), 0.0, 1.0)
