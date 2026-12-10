extends RefCounted
## The phone's heat (build 20 T5, F 2026-12-10: "take the heat in this plan as well"), for Auto's
## live step down and back up (quality_keep.gd). Godot has no thermal call of its own, so:
##
## - **Android** (ADPF Thermal API, developer.android.com/games/optimize/adpf/thermal): the activity's
##   `power` service through the engine's Java bridge (Engine singleton `AndroidRuntime`).
##   PowerManager.getThermalHeadroom(FORECAST_S) (API 30+) first, as Google advises: some phones
##   always report status NONE, and headroom says it before the throttling starts (0 cool .. 1.0
##   severe throttling; ~0.85 light, ~0.95 act now). Mapped onto Android's status levels
##   (`from_headroom`), and the higher of that and getCurrentThermalStatus() (API 29+) is the heat.
##   Levels: 0 none, 1 light, 2 moderate, 3 severe, 4 critical, 5 emergency, 6 shutdown. Headroom
##   asked more often than every 10 s answers NaN, so EVERY is 10 s; a first answer of 0 or NaN
##   means the phone has no headroom (status alone then).
## - **iOS, desktop, an old Android, a bridge that fails**: UNKNOWN (-1). iOS's ProcessInfo.thermalState
##   needs a native plugin (parked: docs/questions/2026-12-10-ios-heat-reading.md); there the fps rules
##   alone decide, as before.
##
## Read at most once every EVERY seconds (`status`), never per frame.
## `forced` (a check, `--heat=N`) stands in for the phone's reading.

const UNKNOWN := -1
const NONE := 0
const LIGHT := 1
## From here on the phone is hot: Auto never steps up, and a struggle is not held against the next launch.
const MODERATE := 2
const SEVERE := 3
const EVERY := 10.0
## Headroom's look ahead (seconds): the heat half a minute from now, so Auto acts before the throttle.
const FORECAST_S := 30

const NAMES := {-1: "unknown", 0: "none", 1: "light", 2: "moderate", 3: "severe", 4: "critical", 5: "emergency", 6: "shutdown"}

## A check's or a flag's reading in place of the phone's (-2: none, read the phone).
static var forced := -2
static var _last := UNKNOWN
static var _next_s := -1.0
static var _power: Object = null
static var _broken := false
static var _headroom_ok := true
static var _headroom_first := true
## The last headroom read (-1: none), for the log and the stats.
static var headroom := -1.0


## The heat now, read again when EVERY seconds have passed (the engine's clock: one for every caller).
static func status() -> int:
	if forced > -2:
		return forced
	var now_s := Time.get_ticks_msec() / 1000.0
	if now_s < _next_s:
		return _last
	_next_s = now_s + EVERY
	_last = _read()
	return _last


## True when the reading says the phone is hot (UNKNOWN is not hot: the fps rules decide alone).
static func hot(level: int) -> bool:
	return level >= MODERATE


static func name_of(level: int) -> String:
	return str(NAMES.get(level, "unknown"))


static func _read() -> int:
	if _broken or OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return UNKNOWN
	if _power == null:
		var runtime: Object = Engine.get_singleton("AndroidRuntime")
		var activity: Object = runtime.call("getActivity") if runtime != null else null
		_power = activity.call("getSystemService", "power") if activity != null else null
		if _power == null:
			_broken = true
			print("thermal: the Android power service is not reachable · heat unknown")
			return UNKNOWN
	var level := UNKNOWN
	if _headroom_ok:  # API under 30: no such method, the bridge answers null (NaN below)
		var h: Variant = _power.call("getThermalHeadroom", FORECAST_S)
		var hf := float(h) if typeof(h) in [TYPE_FLOAT, TYPE_INT] else NAN
		if is_nan(hf) or (_headroom_first and hf <= 0.0):
			if _headroom_first:
				_headroom_ok = false
				print("thermal: no headroom on this phone · the status alone")
		else:
			headroom = hf
			level = from_headroom(hf)
		_headroom_first = false
	var v: Variant = _power.call("getCurrentThermalStatus")  # API 29+
	if typeof(v) == TYPE_INT:
		level = maxi(level, int(v))
	if level == UNKNOWN and not _headroom_ok:
		_broken = true
		print("thermal: neither headroom nor status readable · heat unknown")
	return level


## Headroom (0 cool .. 1 severe throttling, above 1 past it) as Android's status levels, by the
## ADPF page's heuristics: over 1.0 severe, from 0.95 moderate (act now), from 0.85 light.
static func from_headroom(h: float) -> int:
	if h >= 1.0:
		return SEVERE
	if h >= 0.95:
		return MODERATE
	if h >= 0.85:
		return LIGHT
	return NONE

