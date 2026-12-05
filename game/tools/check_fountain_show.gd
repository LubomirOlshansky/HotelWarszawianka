extends SceneTree
## Park Fontann's evening show (fountain_show.gd, data/fountain_show.json): the file parses, its
## track loads and is long enough, the tempo and the cues make sense (sorted from 0, inside the
## show, four weights 0..1 each with at least one on, colours that parse), and playing it through
## every 0.1 s gives a show that rises from nothing, is fully on in the middle, ends at nothing and
## never jumps (no weight moves faster than the cue fade allows). Also the start rule (may_start):
## only dark, in the hours, parked long enough and after the cooldown.
## Prints `check_fountain_show: OK` and exits 0, else the problems and exits 1.
##   godot --headless --path game --script res://tools/check_fountain_show.gd

const Show := preload("res://scripts/fountain_show.gd")

var _fails: Array[String] = []


func _initialize() -> void:
	var d := Show.data()
	_expect(not d.is_empty(), "the file does not load")
	if d.is_empty():
		_end()
		return
	var total := Show.length()
	var bpm := float(d.get("bpm", 0.0))
	var fade := float(d.get("fade", 0.0))
	_expect(total >= 30.0 and total <= 180.0, "length %.1f s is not 30-180" % total)
	_expect(bpm >= 60.0 and bpm <= 200.0, "bpm %.1f is not 60-200" % bpm)
	_expect(fade > 0.0 and fade <= 5.0, "fade %.2f is not in (0, 5]" % fade)
	var stream: Variant = load(Show.track()) if ResourceLoader.exists(Show.track()) else null
	_expect(stream is AudioStream, "the track %s does not load" % Show.track())
	if stream is AudioStream:
		_expect((stream as AudioStream).get_length() >= total, "the track is shorter than the show")
	var cues: Array = d.get("cues", [])
	_expect(cues.size() >= 4, "only %d cues" % cues.size())
	var last := -1.0
	for i in cues.size():
		var c: Dictionary = cues[i]
		var t := float(c.get("t", -1.0))
		_expect(t > last, "cue %d at %.1f s is not after the one before" % [i, t])
		_expect(t < total, "cue %d at %.1f s is past the show's end" % [i, t])
		last = t
		for key: String in ["pat", "screen"]:
			var w: Array = c.get(key, [])
			_expect(w.size() == 4, "cue %d: %s needs 4 weights" % [i, key])
			var any := false
			for v: Variant in w:
				_expect(float(v) >= 0.0 and float(v) <= 1.0, "cue %d: %s weight %s is not 0..1" % [i, key, str(v)])
				any = any or float(v) > 0.0
			_expect(any, "cue %d: %s has every weight at 0" % [i, key])
		for key: String in ["a", "b"]:
			_expect(Color.html_is_valid(str(c.get(key, ""))), "cue %d: colour %s does not parse" % [i, key])
	_expect(cues.size() > 0 and float(cues[0].get("t", 1.0)) == 0.0, "the first cue is not at 0 s")
	# Played through.
	var step := 0.1
	var prev: Dictionary = Show.at(0.0)
	_expect(float(prev["on"]) == 0.0, "the show starts already on")
	_expect(float(Show.at(total * 0.5)["on"]) == 1.0, "the show is not fully on in the middle")
	_expect(float(Show.at(total)["on"]) == 0.0, "the show does not end at nothing")
	var most := step / maxf(fade, 0.01) + 0.001
	var t := step
	while t <= total:
		var s: Dictionary = Show.at(t)
		for key: String in ["pat", "screen"]:
			var dv: Vector4 = (s[key] as Vector4) - (prev[key] as Vector4)
			var jump := maxf(maxf(absf(dv.x), absf(dv.y)), maxf(absf(dv.z), absf(dv.w)))
			_expect(jump <= most, "%s jumps by %.2f at %.1f s" % [key, jump, t])
		_expect(float(s["beat"]) >= 0.0 and float(s["beat"]) < 1.0, "beat %.2f at %.1f s" % [float(s["beat"]), t])
		prev = s
		t += step
	_expect(float(Show.at(-1.0)["on"]) == 0.0 and float(Show.at(total + 1.0)["on"]) == 0.0, "the show plays outside its time")
	# The start rule.
	_expect(Show.may_start(20.0, true, 3.0, 999.0, 120.0), "a dark evening, parked, after the cooldown: no show")
	_expect(not Show.may_start(20.0, false, 3.0, 999.0, 120.0), "a show while it is light")
	_expect(not Show.may_start(23.5, true, 3.0, 999.0, 120.0), "a show after its hours")
	_expect(not Show.may_start(5.0, true, 3.0, 999.0, 120.0), "a show before dawn")
	_expect(not Show.may_start(20.0, true, 1.0, 999.0, 120.0), "a show before the car stood still long enough")
	_expect(not Show.may_start(20.0, true, 3.0, 60.0, 120.0), "a show inside the cooldown")
	_check_dark()
	_end()


## The park knows it is dark from the game clock's owner (ctx "clock"), never from the `lights_on`
## shader global: global_shader_parameter_get is editor-only, an error and null in the game, so the
## show never started by itself (found 2026-12-05).
func _check_dark() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/park_fontann.gd")
	_expect(not src.contains("global_shader_parameter_get"), "park_fontann.gd reads a shader global (editor-only)")
	var park: Node3D = load("res://scripts/park_fontann.gd").new()
	var tod := _Lights.new()
	park.ctx = {"clock": tod.local_clock}
	tod.lights_on = 1.0
	_expect(park.call("_dark"), "the park does not see the night's lights")
	tod.lights_on = 0.0
	_expect(not park.call("_dark"), "the park sees night by day")
	park.ctx = {}
	_expect(not park.call("_dark"), "the park sees night without a clock")
	park.free()


## A stand-in for time_of_day.gd: its lights and its clock.
class _Lights:
	extends RefCounted
	var lights_on := 0.0
	func local_clock() -> Dictionary:
		return {"hour": 20.0, "weekday": 5}


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails.append(what)


func _end() -> void:
	if _fails.is_empty():
		print("check_fountain_show: OK (%d cues, %.0f s)" % [(Show.data().get("cues", []) as Array).size(), Show.length()])
		quit(0)
		return
	for f in _fails:
		print("check_fountain_show: FAIL " + f)
	quit(1)
