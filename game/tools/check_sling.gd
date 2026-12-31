extends SceneTree
## The shared rope under the helicopter (sling.gd, docs/design/heli-carry.md), with the real heli.gd on a
## synthetic world, no map:
##  1. the rules: the hook's reach, the colour bands and their way back, the stars, what counts as a wall;
##  2. a normal flight (stand, full stick, let go) and a gentle one are careful; weaving is not;
##  3. over the ring the rope pays out until the load stands in its middle, from the cruise height and from
##     high up, and the helicopter keeps the height it would have had without the ring;
##  4. outside a ring, over it at speed, and with no ring at all, the rope stays its own length; flying off
##     winds it in, and none of that costs the flight;
##  5. a load let down beside a house and flown away never jumps onto its roof nor stays inside it;
##  6. a roof inside the ring is not a delivery; dragging the load along the ground is not careful;
##  7. the pickup's words: each limit has its own, and a pilot who only does what they say, a moment late,
##     hooks the load on from any side, with no word flickering.
## Prints "check_sling: OK" or the problems.
##   godot --headless --path game --script res://tools/check_sling.gd
const Fakes := preload("res://tools/fakes.gd")
const Heli := preload("res://scripts/heli.gd")
const Sling := preload("res://scripts/sling.gd")
const DT := 1.0 / 60.0
const TALL := 1.6

var bad: Array[String] = []


## Flat ground with one house, HOUSE m tall, on `block`.
class World extends Fakes.FlatMap:
	const HOUSE := 18.0
	var block := Rect2()

	func top_height(x: float, z: float, r := 0.0) -> float:
		return HOUSE if block.has_area() and block.grow(r).has_point(Vector2(x, z)) else 0.0


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	_rules()
	_missing()
	_coached()
	_grading()
	_lowering()
	_house()
	_roof_in_ring()
	_seen()
	_slow_frames()
	if bad.is_empty():
		print("check_sling: OK")
	for b in bad:
		print("check_sling: " + b)
	quit(0 if bad.is_empty() else 1)


## Ten half-second frames are five seconds on the missions' clock; the swing stays clamped and stable.
func _slow_frames() -> void:
	var rig := _rig(Vector3.ZERO, 45.0)
	var s: Sling = rig[1]
	var anchor := Sling.anchor_of(rig[0])
	for i in 10:
		s.step(0.5, anchor, Vector3.ZERO)
	_ok(is_equal_approx(s.secs, 5.0), "ten slow frames of 0.5 s count %.2f s on the clock, not 5" % s.secs)
	_ok(s.p.is_finite() and s.p.distance_to(anchor) <= s.length + 0.1, "slow frames threw the load off its rope")
	rig[2].free()


## The rope takes at least a whole pixel at the widest usual zoom and the governor's half 3D scale: thinner,
## it vanished in every few frames.
func _seen() -> void:
	root.size = Vector2i(1266, 585)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 110.0
	root.add_child(cam)
	cam.current = true
	root.scaling_3d_scale = 0.5
	var s := Sling.new()
	root.add_child(s)
	var dots := s._thick() / cam.size * root.get_visible_rect().size.y * root.scaling_3d_scale
	_ok(dots >= 1.0, "the rope is %.2f pixels wide zoomed out" % dots)
	root.scaling_3d_scale = 1.0
	s.free()
	cam.free()


func _rules() -> void:
	_ok(Sling.can_hook(3.0, 8.0, 2.0), "low, slow and near hooks")
	_ok(not Sling.can_hook(9.0, 8.0, 2.0) and not Sling.can_hook(3.0, 14.0, 2.0) and not Sling.can_hook(3.0, 8.0, 12.0),
			"too far, too high or too fast must not hook")
	_ok(Sling.band(0.3, Sling.Swing.CALM) == Sling.Swing.CALM and Sling.band(0.5, Sling.Swing.CALM) == Sling.Swing.SWINGS \
			and Sling.band(0.7, Sling.Swing.SWINGS) == Sling.Swing.WILD, "green, yellow, red by the angle")
	_ok(Sling.band(Sling.SWING_WILD - 0.01, Sling.Swing.WILD) == Sling.Swing.WILD \
			and Sling.band(Sling.SWING_WILD - 0.01, Sling.Swing.SWINGS) == Sling.Swing.SWINGS, "the colour does not flicker on its line")
	_ok(Sling.stars(false, false) == 1 and Sling.stars(true, false) == 2 and Sling.stars(true, true) == 3, "finishing is always a star")
	_ok(Sling.star_text(2) == "★★☆", "two stars read ★★☆")
	_ok(Sling.shake(Sling.SWING_CALM, 1.0) == 0.0 and is_equal_approx(Sling.shake(Sling.SWING_WILD, 1.0), 1.0), "churn: 0 on the yellow line, 1 a second on the red")


func _missing() -> void:
	var top := Vector3(0, TALL, 0)
	var say := func(flat: float, above: float, speed: float, was := Sling.Cue.NONE) -> Sling.Cue:
		return Sling.missing(Vector3(-flat, TALL + above, 0), Vector3(speed, 0, 0), top, was)
	# The cow video of 25 Dec: over her at 37 km/h, and the hint said "lower".
	_ok(say.call(2.0, 8.0, 37.0 / 3.6) == Sling.Cue.RELEASE, "over the load at 37 km/h: release")
	_ok(say.call(2.0, 40.0, 1.0) == Sling.Cue.LOWER and say.call(2.0, -1.0, 1.0) == Sling.Cue.HIGHER, "over it: down from above, up from beside it")
	_ok(say.call(20.0, 40.0, 3.0) == Sling.Cue.CENTRE and say.call(20.0, 8.0, -15.0) == Sling.Cue.CENTRE, "beside it, or flying away: the centre")
	_ok(say.call(Sling.COACH_R + 5.0, 8.0, 3.0) == Sling.Cue.NONE, "further off nothing is said")
	for flat: float in [0.0, 5.0, 6.9, 7.1, 9.0]:
		for above: float in [0.0, 0.6, 11.9, 12.1]:
			for speed: float in [0.0, 7.9, 8.1]:
				for was: Sling.Cue in [Sling.Cue.NONE, Sling.Cue.CENTRE, Sling.Cue.RELEASE, Sling.Cue.LOWER, Sling.Cue.HOLD]:
					_ok((say.call(flat, above, speed, was) == Sling.Cue.HOLD) == Sling.can_hook(flat, above, speed),
							"\"hold\" and the hook disagree at %.1f m, %.1f m up, %.1f m/s" % [flat, above, speed])
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for t in Sling.CUE_TAGS.slice(1):
		var l: Array = d["sling"].filter(func(q: Array) -> bool: return (q[2] as Dictionary).get("only") == t)
		# The status line's title cuts what is longer.
		_ok(l.size() == 1 and str(l[0][0]) != "" and str(l[0][0]).length() <= 17 and str(l[0][1]) != "" and str(l[0][1]).length() <= 17,
				"dialogue.json sling: one short line in both languages for \"%s\"" % t)


## A pilot who knows nothing but the word on the screen: the stick to the load, let go on "release", ▼ and ▲ as
## told, each LATE s after the word. The load must hook on.
func _coached() -> void:
	const LATE := 0.35
	const TICK := 0.25
	for start: Array in [[Vector3(-250, 0, 0), 45.0], [Vector3(30, 0, 20), 45.0], [Vector3(0, 0, 3), 45.0], [Vector3(9, 0, 0), 3.0],
			[Vector3(-250, 0, 90), 14.0], [Vector3(0, 0, 0), 0.5]]:
		var rig := _rig(start[0], start[1])
		var h: Heli = rig[0]
		var s: Sling = rig[1]
		s.release()
		h.sling = 0.0
		var top := Vector3(0, TALL, 0)
		var held := 0.0
		var acc := 0.0
		var secs := 0.0
		var said: Array[int] = []
		var stood := 0.0
		var heard: Array[int] = []
		while held < Sling.HOOK_HOLD and secs < 40.0:
			secs += DT
			acc += DT
			var p := h.global_position
			if acc >= TICK:
				if Sling.can_hook(Vector2(p.x, p.z).length(), p.y - top.y, h.speed()):
					held += acc
				else:
					held = maxf(0.0, held - acc)
				var was := s.cue
				stood += acc
				if s.coach(acc, p, h.vel, top) != was:
					_ok(stood >= Sling.WORD_LEAST or was == Sling.Cue.NONE or s.cue in [Sling.Cue.NONE, Sling.Cue.HOLD],
							"\"%s\" stood only %.2f s" % [Sling.CUE_TAGS[was], stood])
					said.append(s.cue)
					stood = 0.0
				acc = 0.0
			heard.append(s.cue)
			var word: Sling.Cue = heard[maxi(0, heard.size() - 1 - int(LATE / DT))]
			h.input_dir = Vector3(-p.x, 0, -p.z).normalized() if word in [Sling.Cue.NONE, Sling.Cue.CENTRE] else Vector3.ZERO
			h.climb = -1.0 if word == Sling.Cue.LOWER else 1.0 if word == Sling.Cue.HIGHER else 0.0
			h._step(DT)
		var words := " ".join(said.map(func(c: int) -> String: return Sling.CUE_TAGS[c]))
		print("check_sling: from %s, %.0f m up: %.1f s: %s" % [start[0], start[1], secs, words])
		_ok(held >= Sling.HOOK_HOLD, "doing what the words say from %s never hooks on: %s" % [start[0], words])
		_ok(said.size() <= 8, "the words change %d times on one pickup: %s" % [said.size(), words])
		rig[2].free()


## A helicopter at `at`, `up` m high, with a load standing (or hanging) under it. [heli, sling].
func _rig(at: Vector3, up: float, block := Rect2()) -> Array:
	var w := World.new()
	w.block = block
	root.add_child(w)
	var h := Heli.new()
	w.add_child(h)
	h.set_physics_process(false)
	h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	h.top_height = w.top_height
	h.ground_height = w.ground_height
	h.tallest_near = w.top_height
	h.bounds = Rect2(-9000, -9000, 18000, 18000)
	h.place(at + Vector3(0, up, 0), 0.0, up)
	h._launching = false
	h.sling = 1.0
	var s := Sling.new()
	s.map = w
	w.add_child(s)
	s.hook(Vector3(at.x, maxf(0.0, up - Sling.ROPE - TALL), at.z), TALL)
	return [h, s, w]


## Flies `secs` with the stick `stick.call(t)`; `each.call()` after every step.
func _fly(rig: Array, secs: float, stick: Callable, ring := Vector3.INF, r := 0.0, each := Callable()) -> void:
	var h: Heli = rig[0]
	var s: Sling = rig[1]
	for i in int(secs / DT):
		h.input_dir = (stick.call(i * DT) as Vector3).limit_length(1.0)
		h._step(DT)
		s.fly(DT, h, ring, r)
		if each.is_valid():
			each.call()


func _grading() -> void:
	var flights := {
		"stand, full stick, let go": [func(t: float) -> Vector3: return Vector3.RIGHT if t > 5.0 and t < 40.0 else Vector3.ZERO, true],
		"a gentle start and stop": [func(t: float) -> Vector3: return Vector3.RIGHT * clampf(minf(t / 4.0, (45.0 - t) / 6.0), 0.0, 1.0), true],
		"weaving all the way": [func(t: float) -> Vector3: return Vector3(1.0, 0, 0.8 * signf(sin(t * 0.8))), false],
		"stop and go": [func(t: float) -> Vector3: return Vector3.RIGHT if fmod(t, 8.0) < 5.0 else Vector3.ZERO, false],
	}
	for what: String in flights:
		var rig := _rig(Vector3.ZERO, 45.0)
		_fly(rig, 60.0, flights[what][0])
		var s: Sling = rig[1]
		print("check_sling: %s: churn %.1f" % [what, s.churn])
		_ok((s.churn < Sling.CAREFUL) == flights[what][1], "%s: churn %.1f, careful is under %.0f" % [what, s.churn, Sling.CAREFUL])
		rig[2].free()


func _lowering() -> void:
	for up: float in [30.0, 45.0, 65.0]:
		var ring := Vector3(4.0, 0.0, 3.0)
		var rig := _rig(Vector3.ZERO, up)
		var h: Heli = rig[0]
		var s: Sling = rig[1]
		_fly(rig, 12.0, func(_t: float) -> Vector3: return Vector3.ZERO, ring, 9.0)
		_ok(s.stands_on(ring, 2.0), "%.0f m up over the ring: the load stands at %s, not in the middle of %s" % [up, s.p, ring])
		_ok(absf(h.global_position.y - up) < 0.5, "lowering the load moved the helicopter from %.0f to %.1f m" % [up, h.global_position.y])
		_ok(s.churn == 0.0, "lowering the load cost the flight %.1f churn" % s.churn)
		# Away again: the rope comes in, and the load off the ground.
		_fly(rig, 6.0, func(_t: float) -> Vector3: return Vector3.RIGHT, ring, 9.0)
		_ok(is_equal_approx(s.length, Sling.ROPE) and not s.resting, "flying off leaves %.0f m of rope out" % s.length)
		rig[2].free()
	var rig := _rig(Vector3(-200, 0, 0), 45.0)
	var s: Sling = rig[1]
	var most := [0.0]
	var watch := func() -> void: most[0] = maxf(most[0], s.length)
	_fly(rig, 12.0, func(_t: float) -> Vector3: return Vector3.RIGHT, Vector3.ZERO, 9.0, watch)
	_ok(most[0] == Sling.ROPE, "crossing the ring at speed paid out rope (%.1f m)" % most[0])
	_fly(rig, 8.0, func(_t: float) -> Vector3: return Vector3.ZERO, Vector3.INF, 0.0, watch)
	_ok(most[0] == Sling.ROPE, "hovering away from any ring paid out rope (%.1f m)" % most[0])
	rig[2].free()


## Let down 12 m short of a house and flown over it at once.
func _house() -> void:
	var block := Rect2(12, -30, 40, 60)
	var rig := _rig(Vector3.ZERO, 45.0, block)
	var s: Sling = rig[1]
	_fly(rig, 10.0, func(_t: float) -> Vector3: return Vector3.ZERO, Vector3.ZERO, 9.0)
	_ok(s.stands_on(Vector3.ZERO, 9.0), "beside the house: the load does not reach the ring")
	var seen := {"y": s.p.y, "jump": 0.0, "inside": 0}
	_fly(rig, 6.0, func(_t: float) -> Vector3: return Vector3.RIGHT, Vector3.ZERO, 9.0, func() -> void:
		seen["jump"] = maxf(seen["jump"], s.p.y - seen["y"])
		seen["y"] = s.p.y
		if block.has_point(Vector2(s.p.x, s.p.z)) and s.p.y - TALL < World.HOUSE - Sling.WALL - 0.1:
			seen["inside"] += 1)
	_ok(seen["jump"] < 0.8, "the load jumped %.1f m up in one frame at the house" % seen["jump"])
	_ok(seen["inside"] == 0, "the load was inside the house for %d frames" % seen["inside"])
	_ok(s.p.distance_to((rig[0] as Heli).global_position) < Sling.ROPE + 2.0, "the load stayed behind at the house")
	rig[2].free()


func _roof_in_ring() -> void:
	var rig := _rig(Vector3(20, 0, 0), World.HOUSE + 11.0, Rect2(12, -30, 40, 60))
	var s: Sling = rig[1]
	s.p.y = World.HOUSE + TALL
	_fly(rig, 5.0, func(_t: float) -> Vector3: return Vector3.ZERO)
	var ring := Vector3(20, 0, 0)
	_ok(s.resting and not s.stands_on(ring, 9.0), "a load standing on a roof inside the ring counts as delivered")
	s.lowering = true
	_ok(s.needs_reposition(ring, 9.0), "the winch tells the player to lift a load stranded on a roof")
	_ok(not s.needs_reposition(ring + Vector3.UP * World.HOUSE, 9.0), "a load on the correct surface can be delivered")
	rig[2].free()
	# Dragged along the ground: low over it, full stick.
	var low := _rig(Vector3.ZERO, Sling.ROPE + TALL - 2.0)
	_fly(low, 30.0, func(_t: float) -> Vector3: return Vector3.RIGHT)
	_ok((low[1] as Sling).churn > Sling.CAREFUL, "dragging the load along the ground counts as careful (%.1f)" % (low[1] as Sling).churn)
	low[2].free()
