extends RefCounted
## How far this launch got, on the disk from the boot scene's first moment (Android safety, 2026-12-22).
## play_stats.gd's session file starts at "tap to drive", so a crash or a quit in the 40 to 100 s of
## loading before it left no trace. Here one small file is written at each step of the loading bar (about a
## dozen writes a launch, never per frame) and deleted when the player is in the game:
##
## - boot.gd `begin`: reads what an earlier launch left (its file still there: it never got to the
##   game), then writes its own first line; title.gd calls `stage` at each phase and once ready, `away`
##   when the app goes to the background and comes back, and `done` when it goes.
## - play_stats.gd takes `owed` once the city is built and sends each as a `launch_lost`, then calls
##   `settled`. A launch that dies again first keeps the older ones (OWED_MAX).
##
## `how` says "left" for a launch that was in the background when it ended (a swipe-away, another app, the
## system taking the memory) and "lost" for one that ended on screen: a crash, or a quit during a
## frame so long that the engine never heard about the background. It is never called a crash here.
##
## No personal data: a stage, seconds, the time. Loaded before the title, so it preloads nothing
## (check_boot BOOT_SCRIPTS). Off with --nosave, with flags and with the statistics switched off.

const PATH := "user://launch.json"
const OWED_MAX := 5
## The stages in order: title.gd PHASES, then "ready" (the title waits for the tap).
const STAGE_MAX := 16

static var path := PATH
static var on := false
## Earlier launches that never got to the game, oldest first: {stage, seconds, how, at}.
static var owed: Array = []
static var _now := {}
static var _t0 := 0


static func begin(enabled: bool) -> void:
	on = enabled
	owed = []
	_now = {}
	if not on:
		return
	var was := _read()
	for row: Variant in was.get("owed", []) if was.get("owed") is Array else []:
		if row is Dictionary:
			owed.append(_row(row))
	if was.get("now") is Dictionary and was["now"].has("stage"):
		owed.append(_row(was["now"]))
	owed = owed.slice(maxi(0, owed.size() - OWED_MAX))
	stage("boot")


## The loading got to `name`. After `done` (NEW GAME builds the city again) the clock starts anew.
static func stage(name: String) -> void:
	if not on:
		return
	if _now.is_empty():
		_t0 = Time.get_ticks_msec() if name != "boot" else 0
	_now["stage"] = name
	_write()


static func away(gone: bool) -> void:
	if not on or _now.is_empty():
		return
	_now["how"] = "left" if gone else "lost"
	_write()


## The player is in the game: play_stats.gd's session file takes over.
static func done() -> void:
	_now = {}
	if on:
		_write()


## The statistics have `owed` (or never will: they are off).
static func settled() -> void:
	owed = []
	if on:
		_write()


## The statistics were switched off: nothing is kept.
static func stop() -> void:
	owed = []
	_now = {}
	_write()
	on = false


static func _row(d: Dictionary) -> Dictionary:
	return {"stage": str(d.get("stage", "")).left(STAGE_MAX), "how": "left" if str(d.get("how", "")) == "left" else "lost",
			"seconds": _whole(d.get("seconds")), "at": _whole(d.get("at"))}


static func _whole(v: Variant) -> int:
	return maxi(0, int(v)) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else 0


static func _read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
		return json.data
	return {}


static func _write() -> void:
	if _now.is_empty() and owed.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	if not _now.is_empty():
		_now["how"] = _now.get("how", "lost")
		_now["seconds"] = (Time.get_ticks_msec() - _t0) / 1000
		_now["at"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"now": _now, "owed": owed}))
	f.close()
