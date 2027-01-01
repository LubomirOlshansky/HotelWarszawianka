extends RefCounted
## Perf thread (F 2026-11-19, "remove the switch to lower graphics from Experimental"): a quality
## level the player picked by hand is kept, and Experimental is remembered like any level.
##
## - The governor acts only for Auto and a manual Low (main.gd `_govern` holds it on any other
##   manual level, `holds_governor`). On a manual level above Low it only counts: after HEAVY_AFTER
##   seconds of play with over HEAVY_SHARE of the refreshes missed (not flying, not in a wide view,
##   not under the title or the opening: a stall of a second can't add up to a minute), the game
##   says once a session that the level is heavy here (never at Low: nothing is lower).
## - The guard: a launch at Experimental marks the save (settings.gd `quality_pending`) and clears
##   the mark after PENDING_CLEAR_S of frames; a launch that finds the mark (the last one never got
##   going: a crash on the 8192 shadow map) loads Ultra once (settings.gd `quality_guarded`).
## - The overrides of --gfx= (tiers.gd `value`) are named once in the log.
## Main is read untyped (`m`), as dev_harness.gd does, so this script needs nothing of its type.

const Governor := preload("res://scripts/governor.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Thermal := preload("res://scripts/thermal.gd")
const PlayStats := preload("res://scripts/play_stats.gd")

## Perf thread (2026-11-23): 0.25, not 0.1: at 0.1 a phone at 55 fps (the Samsung A56 at High) read
## as heavy all the time and Auto stepped it down; a quarter of the refreshes missed is about 45 fps.
const HEAVY_SHARE := 0.25
const HEAVY_AFTER := 60.0
const PENDING_CLEAR_S := 10.0

var _heavy_s := 0.0
var _heavy_said := false
## Perf thread (2026-11-23, PostHog: a Motorola edge 40 sat at 27 fps on Auto's High): Auto's level
## steps down one after a session that struggled (over STRUGGLE_SHARE of AUTO_TALLY seconds of
## cool play with over HEAVY_SHARE of the refreshes missed, CPU or GPU alike), and back up one after
## DROP_CALM calm sessions; settings.gd `auto_drop` and `auto_calm`, read at the next launch.
const AUTO_TALLY := 180.0
const STRUGGLE_SHARE := 0.25
const DROP_CALM := 3
## Auto's blocks are for phones that can't play Low at all (F 2026-12-25): the session must also have spent
## STRUGGLE_SHARE of its counted seconds under this many fps at Low. At 15 to 30 fps the usual city stays.
const BLOCKS_FLOOR := 15.0
var _auto_s := 0.0
var _auto_heavy := 0.0
var _auto_floor := 0.0  # seconds under BLOCKS_FLOOR, drawn at Low
## Graphics settings review (2026-12-24, build 21's stats). Three things kept phones under what they can hold:
## - Medium steps down to Low only when it runs under MEDIUM_FLOOR fps: Low is capped at 30, so a phone
##   at 40-56 fps on Medium lost the shadows, the glow and the frames (a Pixel 9, a Galaxy S24+). The
##   seconds over HEAVY_SHARE still count (`_auto_slow`): such a session is not calm either.
## - The steps are kept with the level and the build they were measured on (`_forget_old`): the S24+'s
##   step below High still applied when its own level became Medium, so it sat at Low, a steady 30.
## - Auto can go one level ABOVE the device's (never past Ultra, never on the GPUs with the lite shaders):
##   after RISE_CALM sessions in a row that were smooth (SMOOTH_PART of the counted play missed at most
##   SMOOTH_LATE of the refreshes with the GPU's extras untouched, and no heavy flight), from the
##   next launch. There it is watched all the time, hot or cool, driving and flying: RISE_BAD seconds of
##   AUTO_TALLY too slow, or a heavy flight, and it steps back live and stays back for this build.
##   A session at it that died in the foreground (a crash, a memory kill: `auto_rise_pending` is set until the
##   game leaves in order) does the same.
const MEDIUM_FLOOR := 33.0
const RISE_CALM := 3
const SMOOTH_LATE := 0.08
const SMOOTH_PART := 0.8
const RISE_BAD := 45.0
## The late share that is too slow at a level risen to: about 51 fps at High and Ultra; Medium is above Low's
## 30 cap from 36 on.
const RISE_LATE := 0.15
const RISE_LATE_MEDIUM := 0.4
const AIR_TALLY := 30.0
## Ultra's 4096 shadow map and MSAA need memory: no rise to it on a phone with less, iPhone or Android (GiB).
const ULTRA_RAM_GIB := 5.0
var _auto_slow := 0.0
var _auto_smooth := 0.0
var _rise_on := false
var _rise_s := 0.0
var _rise_bad := 0.0
var _air_s := 0.0
var _air_heavy := 0.0
var _auto_done := false
var _auto_start_level := Tiers.LOW
var _pending_s := -1.0
## The device's own level (auto_level's `base`), for `resumed`.
var _base := -1
var strong := false

## A single trial for the session. Retain completed moving seconds when play is
## interrupted, and never turn a pause or a stationary frame into evidence.
const STREET_SETTLE := 5.0
const STREET_WINDOW := 10
const STREET_SLOW_SECONDS := 8
const STREET_MIN_FPS := 50.0
const STREET_MOVING := 2.0
## Blocks and New Game replace Main's scene. Only a process launch clears the latch.
static var _session_street_fallback := ""
var street_fallback: String:
	get: return _session_street_fallback
var _street_level := -1
var _street_settle := STREET_SETTLE
var _street_s := 0.0
var _street_frames := 0
var _street_slow: Array[bool] = []
## Code review 13 Dec: the live drops taken while the phone was cool (a hot drop earns no saved step), and whether the
## session's verdict was a struggle (a later cool drop is then saved at once).
var _cool_steps := 0
var _struggled := false
var _gfx_said := false

## Auto's live step down and back up (build 20 T5, A1/A2; F 2026-12-10: "only where we have
## consistent 20 and lower fps, and step up as well; take the heat in as well"). Auto's level used to
## change only at the next launch or a resume (above), so a phone Auto started too high played a
## whole session at 10-20 fps. Now, in play (ground driving outside the title and opening):
## - each second's own fps (frames over the second's wall time) goes into a LIVE_WINDOW-second
##   window; **down** one level when LIVE_DOWN_SECONDS of those seconds were under LIVE_LOW_FPS. A
##   hitch or a few slow seconds never does it; only a steady low rate does. A severe heat
##   (thermal.gd, Android) uses LIVE_HOT_FPS instead: the phone is about to throttle harder.
## - nothing is judged for LIVE_SETTLE seconds after any level change (the new level's shaders
##   compile, its first seconds are not its rate);
## - **up** one level (never above the device's level) after LIVE_UP_AFTER seconds in a row with
##   at most LIVE_UP_LATE of the refreshes missed and the governor at its top on both sides (the
##   level has room to spare), and only while the phone is not hot. A level stepped up to that drops
##   again stays down for the session (`_up_locked`): no back and forth.
## - only for Auto; a level the player picked is never touched (the heavy note above stays). A held
##   governor (the bench, the probe, test runs) holds this too.
## The live steps last the session; what the next launch starts at is still the session verdict's
## (`_auto_verdict`), which no longer counts a struggle while the phone is hot (a warm phone's
## slow minutes say nothing about the next cool launch).
const LIVE_WINDOW := 20
const LIVE_DOWN_SECONDS := 16
const LIVE_LOW_FPS := 20.0
const LIVE_HOT_FPS := 26.0
const LIVE_SETTLE := 30.0
const LIVE_UP_AFTER := 120.0
const LIVE_UP_LATE := 0.02
var live_steps := 0
## A race that drives with a camera of its own (closed_race.gd `lend_view`, set by main.gd) is a few minutes in another
## picture, dearer than the city's: what is slow there says nothing about the level the rest of the game can hold (F
## 2026-12-26: an iPhone 16 Pro Max sat at Medium). So a live step taken there is given back with the view, and its
## seconds count for no verdict: not the session's, not the level above's.
var borrowed := false:
	set(on):
		if on != borrowed:
			borrowed = on
			_live_reset()
var _borrowed_steps := 0
var _live_fps: Array[float] = []
var _sec_t := 0.0
var _sec_frames := 0
var _live_level := -1
var _live_settle := LIVE_SETTLE
var _calm_up := 0.0
var _up_locked := false
var _stepped_up := false
var heat := Thermal.UNKNOWN


## The launch: the guard's note, and the mark when this launch is at Experimental.
func launch(m: Object) -> void:
	if m.settings.quality_guarded:
		print("quality: the last launch at Experimental never got going · Ultra this time (settings.gd quality_pending)")
	_arm(m)
	m.settings.auto_rise_pending = _rise_on and m.quality_choice == Tiers.AUTO and m.settings.persistent
	if _pending_s >= 0.0 or m.settings.auto_rise_pending:
		m.settings.save()


## Auto's level for this launch: the device's (`base`), less the steps the last sessions earned, or the one
## above it they earned. Back from the background (`launching` false) only a level already risen to stays.
func auto_level(m: Object, base: int, launching := true) -> int:
	_base = base
	strong = Tiers.strong_device(base, OS.get_name(), Tiers.mac)
	if launching:
		_forget_old(m.settings, base)
	_rise_on = int(m.settings.auto_rise) > 0 and int(m.settings.auto_drop) == 0 and can_rise(base) and (launching or _rise_on)
	var level := _saved_level(m)
	_auto_reset(level)
	if level > base:
		print("quality: Auto rises %s to %s (%d smooth sessions)" % [Tiers.NAMES[base], Tiers.NAMES[level], RISE_CALM])
	elif level != base:
		print("quality: Auto steps %s down to %s (%d struggling session%s ago, %d of %d calm since)" % [
				Tiers.NAMES[base], Tiers.NAMES[level], m.settings.auto_drop, "" if m.settings.auto_drop == 1 else "s",
				m.settings.auto_calm, DROP_CALM])
	return level


## The device's level less the saved steps, or the one above it.
func _saved_level(m: Object) -> int:
	return _base + 1 if _rise_on else maxi(Tiers.LOW, _base - int(m.settings.auto_drop))


## Whether Auto may try the level above `base` on this phone.
static func can_rise(base: int) -> bool:
	return base < Tiers.ULTRA and not Tiers.mac and not GpuQuirks.lite() \
			and (base < Tiers.HIGH or has_ultra_memory(OS.get_name(), Tiers.ram_gib()))


## Ultra on a phone needs ULTRA_RAM_GIB; one that doesn't say how much it has doesn't get it.
static func has_ultra_memory(os_name: String, ram: float) -> bool:
	return ram >= ULTRA_RAM_GIB or not os_name in ["iOS", "Android"]


## What was measured on another level of this phone's, or before these were kept, says nothing now: gone.
## A new build keeps the step down until one calm session (it may be lighter) and may try the level above again.
func _forget_old(s: Object, base: int) -> void:
	var build := PlayStats.build_name(PlayStats.BUILD_STAMP, false)
	if int(s.auto_base) != base:
		if int(s.auto_drop) > 0:
			print("quality: Auto forgets %d step%s down, measured on another level" % [s.auto_drop, "" if s.auto_drop == 1 else "s"])
		s.auto_drop = 0
		s.auto_calm = 0
		s.auto_blocks = 0
		_forget_rise(s)
	elif str(s.auto_build) != build:
		s.auto_calm = maxi(int(s.auto_calm), DROP_CALM - 1)
		s.auto_blocks = 1 if int(s.auto_blocks) > 0 else 0  # one calm session on the new build, then Low once more
		_forget_rise(s)
	elif bool(s.auto_rise_pending):
		print("quality: the last session at the level above died, back to the phone's own")
		s.auto_rise = 0
		s.auto_rise_no = true
	s.auto_rise_pending = false
	s.auto_base = base
	s.auto_build = build


func _forget_rise(s: Object) -> void:
	s.auto_rise = 0
	s.auto_smooth = 0
	s.auto_rise_no = false


## Counts a session towards the level above, or starts the count again.
func _count_smooth(s: Object, smooth: bool) -> void:
	if Tiers.blocks or not smooth or int(s.auto_drop) > 0 or live_steps > 0 or bool(s.auto_rise_no) or not can_rise(_base):
		s.auto_smooth = 0
		return
	s.auto_smooth = int(s.auto_smooth) + 1
	if int(s.auto_smooth) >= RISE_CALM:
		s.auto_smooth = 0
		s.auto_rise = 1
		print("quality: %d smooth sessions, the next launch tries %s" % [RISE_CALM, Tiers.NAMES[_base + 1]])


## The level above could not be held: back to the phone's own now, for this build.
func _rise_down(m: Object, why: String) -> void:
	_rise_on = false
	m.settings.auto_rise = 0
	m.settings.auto_rise_no = true
	m.settings.auto_rise_pending = false
	if m.settings.persistent:
		m.settings.save()
	print("quality: Auto could not hold %s (%s), back to %s" % [Tiers.NAMES[_base + 1], why, Tiers.NAMES[_base]])
	var stats: Object = m.get("play_stats")
	if stats != null:
		stats.change_why = "rise_down"
	m.auto_quality = _base
	m._set_quality(Tiers.AUTO)
	_auto_reset(_base)


## One driving frame at the level above, hot or cool.
func _rise_frame(m: Object, dt: float) -> void:
	if _live_settle > 0.0:
		return
	_rise_s += dt
	if float(m.governor.late_share) > (RISE_LATE_MEDIUM if int(m.quality) == Tiers.MEDIUM else RISE_LATE):
		_rise_bad += dt
	if _rise_bad >= RISE_BAD:
		_rise_down(m, "%.0f of %.0f s too slow" % [_rise_bad, _rise_s])
	elif _rise_s >= AUTO_TALLY:
		_rise_s = 0.0
		_rise_bad = 0.0


## One frame of flight or a wide view on Auto: AIR_TALLY seconds with over STRUGGLE_SHARE of them heavy take
## the level above away, or the smooth sessions towards it.
func _air_frame(m: Object, dt: float) -> void:
	_air_s += dt
	if float(m.governor.late_share) > HEAVY_SHARE:
		_air_heavy += dt
	if _air_s < AIR_TALLY:
		return
	var bad := _air_heavy > _air_s * STRUGGLE_SHARE
	_air_s = 0.0
	_air_heavy = 0.0
	if not bad:
		return
	if _rise_on:
		_rise_down(m, "slow in the air")
	elif int(m.settings.auto_rise) > 0 or int(m.settings.auto_smooth) > 0:
		m.settings.auto_rise = 0
		m.settings.auto_smooth = 0
		if m.settings.persistent:
			m.settings.save()


## The share of missed refreshes over which a second counts against `level`: HEAVY_SHARE, and at Medium the
## one of MEDIUM_FLOOR fps (the player's 30 fps cap keeps HEAVY_SHARE of its own refreshes).
static func struggle_late(level: int, interval_ms: float) -> float:
	return maxf(HEAVY_SHARE, 1.0 - MEDIUM_FLOOR * interval_ms / 1000.0) if level == Tiers.MEDIUM else HEAVY_SHARE


## The share of missed refreshes that means under BLOCKS_FLOOR fps.
static func floor_late(interval_ms: float) -> float:
	return maxf(HEAVY_SHARE, 1.0 - BLOCKS_FLOOR * interval_ms / 1000.0)


## The session's verdict on Auto's level, once AUTO_TALLY cool seconds are counted.
func _auto_verdict(m: Object) -> void:
	_auto_done = true
	var struggled := _auto_heavy > _auto_s * STRUGGLE_SHARE
	_struggled = struggled
	var s: Object = m.settings
	if struggled:
		# Quality audit (2026-12-04): a struggle resets the calm count at Low too, so a phone that
		# struggles at Low can't climb back to Medium on the calm sessions around it.
		if _auto_start_level > Tiers.LOW or live_steps > 0:
			# Code review 13 Dec: the cool steps taken live count too (High to Low is two, not one), so the next
			# launch starts where this session ended; a hot drop earns nothing.
			s.auto_drop = mini(int(s.auto_drop) + maxi(1, _cool_steps), 3)
		elif Tiers.blocks_available() and not Tiers.blocks and not Tiers.mac and _auto_floor > _auto_s * STRUGGLE_SHARE:
			# Nothing lower but the blocks: from the next launch (tiers.gd wants_blocks). A second time on one build
			# keeps them until the next build: the city must not change its look every few launches.
			s.auto_blocks = 2 if int(s.auto_blocks) < 0 else 1
			print("quality: Auto under %.0f fps at Low, the next launch draws blocks" % BLOCKS_FLOOR)
		s.auto_calm = 0
	elif _auto_slow > _auto_s * STRUGGLE_SHARE:
		s.auto_calm = 0  # Medium between its floor and smooth: kept, and no reason to go up
	elif Tiers.blocks:
		# Smooth on blocks says nothing about Medium: the way up is blocks, Low, and only then a saved step.
		if int(s.auto_blocks) == 1:
			s.auto_calm = int(s.auto_calm) + 1
			if int(s.auto_calm) >= DROP_CALM:
				s.auto_calm = 0
				s.auto_blocks = -1
				print("quality: calm on blocks, the next launch tries Low again")
	else:
		s.auto_calm = int(s.auto_calm) + 1
		if int(s.auto_calm) >= DROP_CALM and int(s.auto_drop) > 0:
			s.auto_drop = int(s.auto_drop) - 1
			s.auto_calm = 0
	if not _rise_on:
		_count_smooth(s, _auto_smooth >= _auto_s * SMOOTH_PART)
	if s.persistent:
		s.save()
	print("quality: Auto at %s %s (%.0f of %.0f s heavy) · the next launch steps down %d%s" % [Tiers.NAMES[m.quality],
			"struggled" if struggled else ("was slow but held" if _auto_slow > _auto_s * STRUGGLE_SHARE else "was calm"), _auto_heavy, _auto_s, s.auto_drop,
			"" if s.last_save_ok else " · NOT SAVED (no save, a newer file, or the write failed)"])


## Quality audit (2026-12-04, PostHog: a Redmi 13C at 10 fps for 12.7 minutes came back from the
## background still at Medium; the step down it earned waited for a cold launch that never came):
## back from the background (main.gd `_notification`), Auto takes the level the sessions earned now,
## through the same path as a launch. A level the player picked is never touched.
func resumed(m: Object) -> void:
	if _pending_s >= 0.0 and not m.settings.quality_pending:
		m.settings.quality_pending = true
		m.settings.save()
	if _base < 0 or m.quality_choice != Tiers.AUTO:
		return
	var level := auto_level(m, _base, false)
	if _rise_on and m.settings.persistent:
		m.settings.auto_rise_pending = true
		m.settings.save()
	live_steps = 0  # the earned level replaces the live steps of the stretch before the background
	_borrowed_steps = 0
	_up_locked = false
	_stepped_up = false
	_cool_steps = 0  # steps counted before the background are not credited to the next verdict
	_struggled = false
	_live_reset()
	if level != int(m.auto_quality):
		var stats: Object = m.get("play_stats")
		if stats != null:
			stats.change_why = "resume"
		print("quality: back from the background, Auto takes %s (was %s)" % [Tiers.NAMES[level], Tiers.NAMES[m.auto_quality]])
		m.auto_quality = level
		m._set_quality(Tiers.AUTO)


## Astra bug hunt 2026-12-07 D06: backgrounding cleanly is not an Experimental startup crash.
func paused(m: Object) -> void:
	if m.settings.quality_pending or m.settings.auto_rise_pending:
		m.settings.quality_pending = false
		m.settings.auto_rise_pending = false
		m.settings.save()


## The player picked a level (main.gd `_set_quality`, after the start): saved, Experimental too.
## Restore Defaults passes save_now false and saves all rows together (A27).
func chosen(m: Object, save_now := true) -> void:
	_street_level = -1
	if (m.settings.quality == Tiers.AUTO) != (m.quality_choice == Tiers.AUTO):
		_live_reset()
		_auto_reset(int(m.auto_quality))
		# Code review 13 Dec: a new Auto stretch starts clean, as after the background (`resumed`): the steps and the
		# step-up lock of the stretch before the switch must not charge or hold this one.
		live_steps = 0
		_borrowed_steps = 0
		_up_locked = false
		_stepped_up = false
	m.settings.quality = m.quality_choice
	_arm(m)
	if save_now:
		m.settings.save()
	_heavy_s = 0.0
	_heavy_said = false


## Whether a level the player picked holds the frame governor (main.gd `_govern`): a manual level is
## kept as it is, except Low (fix 3d, 2026-12-10): nothing is below it, so the governor's traffic
## and pedestrian cuts still run there. Auto never holds it.
static func holds_governor(choice: int, level: int) -> bool:
	return choice != Tiers.AUTO and level != Tiers.LOW


## Only a new tier restarts the settle. Play boundaries clear the samples below.
func applied(level: int) -> void:
	if level != _live_level:
		_live_level = level
		_live_settle = LIVE_SETTLE
		_live_reset()
	if not Tiers.overrides.is_empty() and not _gfx_said:
		_gfx_said = true
		print("quality: per-option overrides %s" % Tiers.overrides)


## The image and cap must agree on whether the richer street profile is available.
func enhanced_street(choice: int, level: int) -> bool:
	return street_fallback.is_empty() and Tiers.enhanced_street(level, choice, strong, Tiers.blocks)


## The sample must describe settled driving in the player's own lens. In tests
## and at a sub-50 cap there is no valid trial of the enhanced 60 fps picture.
func street_frame(m: Object, dt: float, own_street: bool) -> void:
	if not enhanced_street(m.quality_choice, m.quality):
		return
	var trial: bool = m.settings.fps > 30 and not m.flags.bench and not m.flags.probe and m.flags.view_bench == "" \
			and (m._cap == 0 or m._cap >= STREET_MIN_FPS)
	var level: int = m.quality if trial else -1
	if level != _street_level:
		_street_level = level
		_street_settle = STREET_SETTLE
		_street_slow.clear()
		_street_s = 0.0
		_street_frames = 0
	# Low's cap is lifted in every view, so heat ends the trial in every view.
	var reason := _street_heat(heat) if trial else ""
	if reason.is_empty():
		if not trial or not own_street or m.title != null or m._opening_on or m._phone_bench or borrowed:
			_street_s = 0.0
			_street_frames = 0
			return
		reason = _street_sample(dt, m.car.vel.length() >= STREET_MOVING, heat)
	if not reason.is_empty():
		_session_street_fallback = reason
		m._apply_fps(true)
		m._apply_style()


static func _street_heat(temperature: int) -> String:
	return "heat: " + Thermal.name_of(temperature) if Thermal.hot(temperature) else ""


## Thermal pressure can end the trial even while stopped or settling. For
## performance, require ten complete valid seconds before judging the window.
func _street_sample(dt: float, moving: bool, temperature: int) -> String:
	var hot := _street_heat(temperature)
	if not hot.is_empty():
		return hot
	if dt <= 0.0 or dt >= Governor.GAP:
		_street_s = 0.0
		_street_frames = 0
		return ""
	if _street_settle > 0.000001:
		_street_settle -= dt
		return ""
	if not moving:
		_street_s = 0.0
		_street_frames = 0
		return ""
	_street_s += dt
	_street_frames += 1
	if _street_s < 1.0 - 0.000001:
		return ""
	_street_slow.append(float(_street_frames) + 0.000001 < _street_s * STREET_MIN_FPS)
	_street_s = 0.0
	_street_frames = 0
	if _street_slow.size() > STREET_WINDOW:
		_street_slow.pop_front()
	if _street_slow.size() == STREET_WINDOW and _street_slow.count(true) >= STREET_SLOW_SECONDS:
		return "%d of the last %d moving seconds below %.0f fps" % [_street_slow.count(true), STREET_WINDOW, STREET_MIN_FPS]
	return ""


## Once a frame, from main.gd `_govern`: the guard's clearing and the heavy level's one note.
func frame(m: Object, dt: float, temporary_camera := false, photo := false) -> void:
	# The bench clock can span a load or a suspended app. Never score that as slow play.
	if dt <= 0.0 or dt >= Governor.GAP:
		_live_reset()
		return
	if photo:
		_live_reset()
		return
	# Astra bug hunt 2026-12-07 D06: credit play frames, with a cap so one stall cannot clear the guard.
	if _pending_s >= 0.0 and m.settings.quality_pending and m.title == null and not m._opening_on:
		_pending_s += minf(dt, 0.1)
		if _pending_s >= PENDING_CLEAR_S:
			_pending_s = -1.0
			m.settings.quality_pending = false
			m.settings.save()
	if m.title == null and not m._opening_on:
		heat = Thermal.status()
	# A manual High governor also counts while held for the heavy note below.
	# A borrowed ground picture cannot teach Auto. Flights still have their own tally.
	if temporary_camera or m._wide or m.flying or m.title != null or m._opening_on or (m.quality_choice == Tiers.AUTO and m.governor.held):
		_live_reset()
		if m.quality_choice == Tiers.AUTO and (m._wide or m.flying) and m.title == null and not m._opening_on and not m.governor.held:
			_air_frame(m, dt)
		return
	if m.quality_choice == Tiers.AUTO:
		if _borrowed_steps > 0 and not borrowed:
			_give_back(m)
			return
		_live_frame(m, dt)
		if borrowed:
			return
		if _rise_on:
			_rise_frame(m, dt)
			return
		if not _auto_done and not Thermal.hot(heat):
			_auto_s += dt
			var late := float(m.governor.late_share)
			if late > struggle_late(int(m.quality), float(m.governor.get("interval_ms"))):
				_auto_heavy += dt
			if int(m.quality) == Tiers.LOW and late > floor_late(float(m.governor.get("interval_ms"))):
				_auto_floor += dt
			if late > HEAVY_SHARE:
				_auto_slow += dt
			if late <= SMOOTH_LATE and int(m.governor.get("gpu")) >= Governor.TOP:
				_auto_smooth += dt
			if _auto_s >= AUTO_TALLY:
				_auto_verdict(m)
		return
	# Fix 3d (2026-12-10): at Low there is nothing lower to go to; the governor's cuts work there instead.
	if _heavy_said or m.quality == Tiers.LOW:
		return
	if float(m.governor.late_share) <= HEAVY_SHARE:
		return
	_heavy_s += dt
	if _heavy_s < HEAVY_AFTER:
		return
	_heavy_said = true
	var fps := roundi(Engine.get_frames_per_second())
	var level: String = Tiers.NAMES[m.quality]
	print("quality: %s is heavy here (%.0f%% of refreshes missed, %d fps) · kept, the player was told once" % [
			level, float(m.governor.late_share) * 100.0, fps])
	if m.hud != null:
		m.hud.toast("Jakość %s zwalnia grę: %d kl./s" % [level, fps],
				"%s quality slows the game: %d fps" % [level, fps])


## One frame of Auto's live steps: the second's fps is taken when a second has passed.
func _live_frame(m: Object, dt: float) -> void:
	if _live_settle > 0.0:
		_live_settle = maxf(0.0, _live_settle - dt)
		return
	_sec_t += dt
	_sec_frames += 1
	if _sec_t < 1.0:
		return
	var fps := float(_sec_frames) / _sec_t
	var span := _sec_t
	_sec_t = 0.0
	_sec_frames = 0
	_live_fps.append(fps)
	if _live_fps.size() > LIVE_WINDOW:
		_live_fps.pop_front()
	# Down: a steady low rate over the window, never a dip.
	var floor_fps := LIVE_HOT_FPS if heat >= Thermal.SEVERE else LIVE_LOW_FPS
	if int(m.quality) > Tiers.LOW and _live_fps.size() >= LIVE_WINDOW:
		var slow := 0
		for f in _live_fps:
			if f < floor_fps:
				slow += 1
		if slow >= LIVE_DOWN_SECONDS:
			_live_step(m, -1, "%d of the last %d s under %.0f fps%s" % [slow, LIVE_WINDOW, floor_fps,
					", the phone hot (%s)" % Thermal.name_of(heat) if heat >= Thermal.SEVERE else ""])
			return
	# Up: only after a live step down, with room to spare, and not while the phone is hot.
	if live_steps <= 0 or _up_locked or Thermal.hot(heat):
		_calm_up = 0.0
		return
	var top := int(m.governor.get("gpu")) >= Governor.TOP and int(m.governor.get("cpu")) >= Governor.TOP
	if top and float(m.governor.get("late_share")) <= LIVE_UP_LATE:
		_calm_up += span
	else:
		_calm_up = 0.0
	if _calm_up >= LIVE_UP_AFTER:
		_live_step(m, 1, "%.0f s calm (%.1f%% of refreshes missed)" % [_calm_up, float(m.governor.get("late_share")) * 100.0])


func _live_step(m: Object, by: int, why: String) -> void:
	if by < 0 and _rise_on and not borrowed:
		_rise_down(m, why)
		return
	var was := int(m.auto_quality)
	var level := clampi(was + by, Tiers.LOW, maxi(_base, was) if by > 0 else was)
	if by > 0 and _base >= 0:
		level = mini(level, _base)
	if level == was:
		_live_reset()
		return
	if by < 0:
		live_steps += 1
		if borrowed:
			_borrowed_steps += 1
		elif not Thermal.hot(heat):
			_cool_steps += 1
			var s: Object = m.settings
			if _auto_done and _struggled and int(s.auto_drop) < 3:  # after the verdict: the deeper cool drop is saved now
				s.auto_drop = int(s.auto_drop) + 1
				if s.persistent:
					s.save()
		if _stepped_up and not borrowed:
			_up_locked = true  # it was stepped up and could not hold it: down for the session
	else:
		live_steps -= 1
		_borrowed_steps = maxi(0, _borrowed_steps - 1)
		_cool_steps = maxi(0, _cool_steps - 1)
		_stepped_up = true
	print("quality: Auto steps %s live, %s to %s (%s)%s" % ["down" if by < 0 else "up", Tiers.NAMES[was], Tiers.NAMES[level], why,
			" · no more steps up this session" if _up_locked else ""])
	var stats: Object = m.get("play_stats")
	if stats != null:
		stats.change_why = "live_down" if by < 0 else "live_up"
	m.auto_quality = level
	m._set_quality(Tiers.AUTO)


## The race's camera is gone: the level it was started at comes back at once. A hot phone keeps the steps and climbs by
## the calm minutes, as after any other step.
func _give_back(m: Object) -> void:
	var steps := _borrowed_steps
	_borrowed_steps = 0
	if Thermal.hot(heat):
		return
	var was := int(m.auto_quality)
	var level := mini(was + steps, maxi(was, _base + int(_rise_on)))
	live_steps = maxi(0, live_steps - steps)
	if level == was:
		return
	print("quality: Auto back from the race's view, %s to %s" % [Tiers.NAMES[was], Tiers.NAMES[level]])
	var stats: Object = m.get("play_stats")
	if stats != null:
		stats.change_why = "view_back"
	m.auto_quality = level
	m._set_quality(Tiers.AUTO)


## FPS buckets and a calm streak need continuous play. Settling accrues across play segments.
func _live_reset() -> void:
	_live_fps.clear()
	_sec_t = 0.0
	_sec_frames = 0
	_calm_up = 0.0


## The player picked Auto again (main.gd `_set_quality`, before the level is applied): Auto's level is the
## device's less the saved steps, not the tier a stretch before the switch had reached.
func rejoin(m: Object) -> void:
	if _base >= 0:
		m.auto_quality = _saved_level(m)


## Each foreground session and each switch between Auto and manual gets a fresh verdict.
func _auto_reset(level: int) -> void:
	_auto_start_level = level
	_cool_steps = 0
	_struggled = false
	_auto_s = 0.0
	_auto_heavy = 0.0
	_auto_floor = 0.0
	_auto_slow = 0.0
	_auto_smooth = 0.0
	_auto_done = false
	_rise_s = 0.0
	_rise_bad = 0.0
	_air_s = 0.0
	_air_heavy = 0.0


func _arm(m: Object) -> void:
	_pending_s = 0.0 if m.settings.quality == Tiers.EXPERIMENTAL and m.settings.persistent else -1.0
	m.settings.quality_pending = _pending_s >= 0.0
