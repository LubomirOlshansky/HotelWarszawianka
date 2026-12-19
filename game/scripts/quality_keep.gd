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
var _auto_s := 0.0
var _auto_heavy := 0.0
var _auto_done := false
var _auto_start_level := Tiers.LOW
var _pending_s := -1.0
## The device's own level (auto_level's `base`), for `resumed`.
var _base := -1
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
	if _pending_s >= 0.0:
		m.settings.save()


## Auto's level for this launch: the device's (`base`), less the steps the last sessions earned.
func auto_level(m: Object, base: int) -> int:
	_base = base
	var level := maxi(Tiers.LOW, base - int(m.settings.auto_drop))
	_auto_reset(level)
	if level != base:
		print("quality: Auto steps %s down to %s (%d struggling session%s ago, %d of %d calm since)" % [
				Tiers.NAMES[base], Tiers.NAMES[level], m.settings.auto_drop, "" if m.settings.auto_drop == 1 else "s",
				m.settings.auto_calm, DROP_CALM])
	return level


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
		s.auto_calm = 0
	else:
		s.auto_calm = int(s.auto_calm) + 1
		if int(s.auto_calm) >= DROP_CALM and int(s.auto_drop) > 0:
			s.auto_drop = int(s.auto_drop) - 1
			s.auto_calm = 0
	if s.persistent:
		s.save()
	print("quality: Auto at %s %s (%.0f of %.0f s heavy) · the next launch steps down %d%s" % [Tiers.NAMES[m.quality],
			"struggled" if struggled else "was calm", _auto_heavy, _auto_s, s.auto_drop,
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
	var level := auto_level(m, _base)
	live_steps = 0  # the earned level replaces the live steps of the stretch before the background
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
	if m.settings.quality_pending:
		m.settings.quality_pending = false
		m.settings.save()


## The player picked a level (main.gd `_set_quality`, after the start): saved, Experimental too.
## Restore Defaults passes save_now false and saves all rows together (A27).
func chosen(m: Object, save_now := true) -> void:
	if (m.settings.quality == Tiers.AUTO) != (m.quality_choice == Tiers.AUTO):
		_live_reset()
		_auto_reset(int(m.auto_quality))
		# Code review 13 Dec: a new Auto stretch starts clean, as after the background (`resumed`): the steps and the
		# step-up lock of the stretch before the switch must not charge or hold this one.
		live_steps = 0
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


## Once a frame, from main.gd `_govern`: the guard's clearing and the heavy level's one note.
func frame(m: Object, dt: float) -> void:
	# The bench clock can span a load or a suspended app. Never score that as slow play.
	if dt <= 0.0 or dt >= Governor.GAP:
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
	if m._wide or m.flying or m.title != null or m._opening_on or (m.quality_choice == Tiers.AUTO and m.governor.held):
		_live_reset()
		return
	if m.quality_choice == Tiers.AUTO:
		_live_frame(m, dt)
		if not _auto_done and not Thermal.hot(heat):
			_auto_s += dt
			if float(m.governor.late_share) > HEAVY_SHARE:
				_auto_heavy += dt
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
		m.hud.toast("Jakość %s jest ciężka dla tego urządzenia (%d kl./s)" % [level, fps],
				"%s is heavy on this device (%d fps) · Settings → Obraz" % [level, fps])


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
	var was := int(m.auto_quality)
	var level := clampi(was + by, Tiers.LOW, maxi(_base, was) if by > 0 else was)
	if by > 0 and _base >= 0:
		level = mini(level, _base)
	if level == was:
		_live_reset()
		return
	if by < 0:
		live_steps += 1
		if not Thermal.hot(heat):
			_cool_steps += 1
			var s: Object = m.settings
			if _auto_done and _struggled and int(s.auto_drop) < 3:  # after the verdict: the deeper cool drop is saved now
				s.auto_drop = int(s.auto_drop) + 1
				if s.persistent:
					s.save()
		if _stepped_up:
			_up_locked = true  # it was stepped up and could not hold it: down for the session
	else:
		live_steps -= 1
		_cool_steps = maxi(0, _cool_steps - 1)
		_stepped_up = true
	print("quality: Auto steps %s live, %s to %s (%s)%s" % ["down" if by < 0 else "up", Tiers.NAMES[was], Tiers.NAMES[level], why,
			" · no more steps up this session" if _up_locked else ""])
	var stats: Object = m.get("play_stats")
	if stats != null:
		stats.change_why = "live_down" if by < 0 else "live_up"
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
		m.auto_quality = maxi(Tiers.LOW, _base - int(m.settings.auto_drop))


## Each foreground session and each switch between Auto and manual gets a fresh verdict.
func _auto_reset(level: int) -> void:
	_auto_start_level = level
	_cool_steps = 0
	_struggled = false
	_auto_s = 0.0
	_auto_heavy = 0.0
	_auto_done = false


func _arm(m: Object) -> void:
	_pending_s = 0.0 if m.settings.quality == Tiers.EXPERIMENTAL and m.settings.persistent else -1.0
	m.settings.quality_pending = _pending_s >= 0.0
