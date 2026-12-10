extends RefCounted
## Park Fontann's evening show as data (game/data/fountain_show.json; F 2026-12-04): our own
## choreography to a KEBAB FM track, read here and sampled by park_fontann.gd each frame of a show.
## Pure and static (no node, no clock of its own), so check_fountain_show.gd can play it through.
##
## `at(t)` gives the show's state `t` s in: the jets' four pattern weights (`pat`), the two night
## colours, the mist screen's four motif weights (`screen`), the beat's phase 0..1 and how far the
## show has faded in or out (`on`, 0..1 over the first and last ON_S seconds). Each cue blends into
## the next over the file's `fade` seconds.

const PATH := "res://data/fountain_show.json"
## Seconds the show takes to rise at its start and to fall at its end.
const ON_S := 2.5

static var _data: Dictionary = {}
## Start the next show at once, wherever the car stands near the park (the --fountain-show flag).
static var force_now := false


## The file, loaded once (empty, and an error pushed, if it does not parse).
static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f == null:
			push_error("fountain_show: %s does not open" % PATH)
			return {}
		var d: Variant = JSON.parse_string(f.get_as_text())
		if typeof(d) != TYPE_DICTIONARY:
			push_error("fountain_show: %s does not parse" % PATH)
			return {}
		_data = d
	return _data


static func length() -> float:
	return float(data().get("length", 0.0))


static func track() -> String:
	return str(data().get("track", ""))


static func _v4(a: Variant) -> Vector4:
	var l: Array = a if typeof(a) == TYPE_ARRAY else []
	if l.size() < 4:
		return Vector4.ZERO
	return Vector4(float(l[0]), float(l[1]), float(l[2]), float(l[3]))


## The show's state `t` s in (see the header).
static func at(t: float) -> Dictionary:
	var d := data()
	var cues: Array = d.get("cues", [])
	var total := float(d.get("length", 0.0))
	var out := {"on": 0.0, "beat": 0.0, "pat": Vector4.ZERO, "a": Color.BLACK, "b": Color.BLACK,
			"screen": Vector4.ZERO}
	if cues.is_empty() or t < 0.0 or t > total:
		return out
	var i := 0
	while i + 1 < cues.size() and float(cues[i + 1]["t"]) <= t:
		i += 1
	var cur: Dictionary = cues[i]
	var prev: Dictionary = cues[maxi(i - 1, 0)]
	var fade := maxf(float(d.get("fade", 1.0)), 0.01)
	var k := clampf((t - float(cur["t"])) / fade, 0.0, 1.0) if i > 0 else 1.0
	out["pat"] = _v4(prev["pat"]).lerp(_v4(cur["pat"]), k)
	out["screen"] = _v4(prev["screen"]).lerp(_v4(cur["screen"]), k)
	out["a"] = Color(str(prev["a"])).lerp(Color(str(cur["a"])), k)
	out["b"] = Color(str(prev["b"])).lerp(Color(str(cur["b"])), k)
	out["on"] = clampf(minf(t, total - t) / ON_S, 0.0, 1.0)
	out["beat"] = fposmod(t * float(d.get("bpm", 120.0)) / 60.0, 1.0)
	return out


## The show's hours: from FROM_H (lights on as well) to UNTIL_H; it finishes even past UNTIL_H.
const FROM_H := 16.0
const UNTIL_H := 23.0
## Seconds the car must stand at the viewing arc before the show starts.
const PARK_S := 2.0


## Whether a show may start now: dark (the city's lights on) within the show's hours, the car
## parked at the viewing arc for PARK_S, and `cooldown` real seconds since the last show ended
## (the 30x clock makes an evening only ~10-15 real minutes, so the wait is in real seconds).
static func may_start(hour: float, dark: bool, parked_s: float, since_show: float, cooldown: float) -> bool:
	return dark and hour >= FROM_H and hour < UNTIL_H and parked_s >= PARK_S and since_show >= cooldown
