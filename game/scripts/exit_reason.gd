extends RefCounted
## Why Android ended this game's last process (Android safety, 2026-12-22): the system keeps it
## (ActivityManager.getHistoricalProcessExitReasons, Android 11 and newer, no permission), and it tells a
## crash from a full memory or the player's swipe, which our own files can't. Asked through the Java bridge, as
## thermal.gd does, and only when a session or a launch did not end in order. "" anywhere else, on an older
## Android, or when the bridge fails: the statistics then say what they said before.

## ApplicationExitInfo's REASON_* (developer.android.com/reference/android/app/ApplicationExitInfo).
const NAMES := {0: "unknown", 1: "exit_self", 2: "signaled", 3: "low_memory", 4: "crash", 5: "crash_native", 6: "anr",
		7: "init_failure", 8: "permission_change", 9: "excessive_use", 10: "user_requested", 11: "user_stopped",
		12: "dependency_died", 13: "other", 14: "freezer", 15: "package_change", 16: "package_updated"}


## The last process's reason, "" when unknown or when it ended before `since` (unix seconds: the record's
## last write), so an old entry never explains a new loss.
static func last(since := 0) -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return ""
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	var activity: Object = runtime.call("getActivity") if runtime != null else null
	if activity == null:
		return ""
	return read(activity.call("getSystemService", "activity"), str(activity.call("getPackageName")), since)


## `manager`: Android's ActivityManager, or a check's stand-in.
static func read(manager: Object, package: String, since: int) -> String:
	if manager == null:
		return ""
	var list: Variant = manager.call("getHistoricalProcessExitReasons", package, 0, 1)
	if not list is Object or list == null:
		return ""
	# Not list.get(0): the bridge calls Godot's own Object.get first, and Java's is never reached.
	var records: Variant = list.call("toArray")
	if not records is Array or (records as Array).is_empty():
		return ""
	var info: Variant = (records as Array)[0]
	if not info is Object or info == null or _whole(info.call("getTimestamp")) / 1000 < since:
		return ""
	return str(NAMES.get(_whole(info.call("getReason")), "other"))


static func _whole(v: Variant) -> int:
	return int(v) if v is int else -1
