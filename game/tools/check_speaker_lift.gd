extends SceneTree
## Loudspeakers for the rave (speaker_lift.gd, rave_scene.gd; docs/design/heli-speakers.md) on the activity kit, the real
## director, the real helicopter and the shared rope, over a flat world; the places on the committed map:
##  1. the words: every tag the script asks for is in dialogue.json in both languages, short enough;
##  2. the rules: one star for arriving, one for a calm flight, one for the sound check, each worth its pay;
##  3. the places: no house, wall or tree in either ring; the people stand on dry ground, out of the ring; the sound check
##     is off the straight line, so it is a choice;
##  4. a whole run flown with the stick: the call only with the helicopter open, a yes by day jumps to the night and one at
##     05:59 too, the hook starts the music and holds the radio, the sound check, the rope lets the stack down, paid once
##     and before the scene, GOLD;
##  5. a straight, weaving flight is still paid, one star, and the bass goes on a wild swing and comes back;
##  6. ✕ with a load pays nothing and leaves neither the stack, the music nor its bus behind;
##  7. the police scene: it ends by itself with nobody touching anything, in the parts' own order; a tap in time is
##     CISZA!, any other skips to the card; the camera, the pause and the HUD are as they were after each; the officers'
##     take has no jump in it.
##   godot --headless --path game --script res://tools/check_speaker_lift.gd -- --nosave
const Access := preload("res://scripts/access.gd")
const Fakes := preload("res://tools/fakes.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Heli := preload("res://scripts/heli.gd")
const Sling := preload("res://scripts/sling.gd")
const Sfx := preload("res://scripts/sfx.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const SpeakerLift := preload("res://scripts/speaker_lift.gd")
const RaveScene := preload("res://scripts/rave_scene.gd")

const DT := 1.0 / 60.0
const ASK_CHARS := 80
const LINE_CHARS := 60
const SCRATCH := "user://check_speaker_lift.cfg"

var _track: WeakRef    ## the last run's playing track
var bad: Array[String] = []
class Words extends Fakes.Dialogue:
	func line(group: String, tag := "", prefer := false) -> Array:
		super(group, tag, prefer)
		return DialogueTable.words(group, tag)


var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _heli: Heli
var _director: Activities
var _lift: SpeakerLift
var _pause: PauseReasons
var _cam: Camera3D
var _flying := false
var _hour := 12.0
var _jumps := 0


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	Sfx.setup_buses()
	_words()
	_rules()
	_places(JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json")))
	_make()
	_whole_run()
	_scene_again()
	_wild_run()
	await _given_up()
	# The mixer lets go of a stopped track some moments later, on its own thread: a quit before that leaves the track's
	# four objects behind and a warning that fails the step (CI, 2026-12-26).
	var until := Time.get_ticks_msec() + 5000
	while _track != null and _track.get_ref() != null and Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await process_frame
	_ok(_track != null and _track.get_ref() == null, "the music's track is still held after the run")
	_wallet.free()
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	if bad.is_empty():
		print("check_speaker_lift: OK")
	for b in bad:
		print("check_speaker_lift: " + b)
	quit(0 if bad.is_empty() else 1)


func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for g: String in ["speaker_lift", "speaker_lift_mati", "speaker_lift_patrol"]:
		for l: Array in d.get(g, []):
			tags[g + "/" + str(l[2]["only"])] = true
			_ok(str(l[0]) != "" and str(l[1]) != "" and str(l[0]).count("{") == str(l[1]).count("{"), "%s: both languages, the same blanks: %s" % [g, l[0]])
			var most := ASK_CHARS if l[2]["only"] == "offer_body" else LINE_CHARS
			_ok(str(l[0]).length() <= most and str(l[1]).length() <= most, "%s: longer than %d letters: %s" % [g, most, l[1]])
	var n := 0
	for m: RegExMatch in RegEx.create_from_string("\"(hint_[a-z]+)\"|_w\\(\"([a-z_]+)\"").search_all(FileAccess.get_file_as_string("res://scripts/speaker_lift.gd")):
		n += 1
		_ok(tags.has("speaker_lift/" + m.get_string(1) + m.get_string(2)), "dialogue.json speaker_lift has no line tagged %s" % (m.get_string(1) + m.get_string(2)))
	_ok(n > 20, "the script's word tags were read (%d)" % n)
	for t: String in ["hook", "swing", "bis"]:
		_ok(tags.has("speaker_lift_mati/" + t), "Mati has no line for '%s'" % t)
	for s: Array in SpeakerLift.SIGHTS:
		for w: Array in [s[2], s[3]]:
			_ok(tags.has("speaker_lift_patrol/" + str(w[1])), "the patrol has no line for '%s'" % w[1])


func _rules() -> void:
	var all := SpeakerLift.pay(true, true)
	var calm := SpeakerLift.pay(true, false)
	var check := SpeakerLift.pay(false, true)
	var none := SpeakerLift.pay(false, false)
	_ok(all[2] == 3 and calm[2] == 2 and check[2] == 2 and none[2] == 1, "one star each for arriving, a calm flight and the sound check")
	_ok(all[0] > calm[0] and calm[0] == check[0] and calm[0] > none[0] and none[0] >= 200, "every star is worth something, arriving most")
	for h: float in [21.0, 23.5, 0.0, 4.0]:
		_ok(SpeakerLift.is_night(h), "%.1f is night" % h)
	for h: float in [5.98, 12.0, 20.0]:
		_ok(not SpeakerLift.is_night(h), "%.1f is no night for a rave" % h)


func _inside(p: Vector2, ring: Array) -> bool:
	var pts := PackedVector2Array()
	for i in ring.size() / 2:
		pts.append(Vector2(ring[i * 2], ring[i * 2 + 1]))
	return Geometry2D.is_point_in_polygon(p, pts)


## The way from `a`, on dry ground, to `b` goes over a shore line.
func _over_shore(a: Vector2, b: Vector2, data: Dictionary) -> bool:
	for line: Dictionary in data["shore"]:
		var p: Array = line["p"]
		for i in range(0, p.size() - 3, 2):
			if Geometry2D.segment_intersects_segment(a, b, Vector2(p[i], p[i + 1]), Vector2(p[i + 2], p[i + 3])) != null:
				return true
	return false


## The view from the helicopter looks down by about 35 degrees: a house hides what is behind it less than its height / this.
const SEEN_FROM := 0.7


func _places(data: Dictionary) -> void:
	var trees: Array = data["trees3d"]
	for place: Array in [["Mati's yard", SpeakerLift.HOME, Sling.HOOK_R], ["the ring", SpeakerLift.DROP, SpeakerLift.DROP_R]]:
		var at: Vector2 = place[1]
		for k in 9:
			var p := at + (Vector2(place[2], 0).rotated(TAU * k / 8.0) if k < 8 else Vector2.ZERO)
			_ok(not data["buildings"].any(func(b: Dictionary) -> bool: return _inside(p, b["p"])), "a building stands in %s at %s" % [place[0], p])
			_ok(not _over_shore(at, p, data), "%s is over water at %s" % [place[0], p])
		for i in range(0, trees.size(), 6):
			_ok(at.distance_to(Vector2(trees[i], trees[i + 1])) > float(place[2]) + float(trees[i + 3]) - 0.5, "a tree stands over %s" % place[0])
		# Seen from the air: from any side, no house tall enough stands between the view and what hangs there (the first
		# yard lay among towers, and the pickup was hidden behind one).
		for b: Dictionary in data["buildings"]:
			var p: Array = b["p"]
			var near := INF
			for j in range(0, p.size(), 2):
				var k := (j + 2) % p.size()
				near = minf(near, at.distance_to(Geometry2D.get_closest_point_to_segment(at, Vector2(p[j], p[j + 1]), Vector2(p[k], p[k + 1]))))
			_ok(float(b["h"]) < SpeakerLift.TALL + near * SEEN_FROM, "a house %.0f m tall, %.0f m away, can hide %s" % [b["h"], near, place[0]])
	var spots := SpeakerLift.crowd_spots()
	_ok(spots.size() >= 18, "only %d people wait for the loudspeakers" % spots.size())
	for s in spots:
		_ok(s.distance_to(SpeakerLift.DROP) > SpeakerLift.DROP_R, "somebody stands in the ring: %s" % s)
		_ok(not _over_shore(SpeakerLift.DROP, s, data), "somebody stands in the river: %s" % s)
	var off := SpeakerLift.CHECK.distance_to(Geometry2D.get_closest_point_to_segment(SpeakerLift.CHECK, SpeakerLift.HOME, SpeakerLift.DROP))
	_ok(off > SpeakerLift.CHECK_R * 1.5 and off < 400.0, "the sound check is %.0f m off the straight line: no choice, or a detour" % off)


func _make() -> void:
	var world := Node3D.new()
	root.add_child(world)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 77.0
	_cam.position = Vector3(1, 2, 3)
	world.add_child(_cam)
	_cam.current = true
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = Words.new()
	_heli = Heli.new()
	_heli.bounds = Rect2(-9000, -9000, 18000, 18000)
	var map := Fakes.FlatMap.new()
	for n: Node in [_hud, _dialogue, _heli, map]:
		world.add_child(n)
	_heli.set_physics_process(false)
	_heli.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_director = Activities.new()
	_director.world_free = func() -> bool: return true
	_pause = PauseReasons.new(self)
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.map = map
	ctx.heli = _heli
	ctx.pause = _pause
	ctx.vehicle = func() -> Array: return [_heli.global_position, _heli.speed() * 3.6, _flying, _heli.speed()]
	ctx.hour = func() -> float: return _hour
	ctx.night_now = func() -> void:
		_hour = 22.0
		_jumps += 1
	ctx.take_off = func() -> void: _flying = true
	_lift = SpeakerLift.new()
	_ok(_lift.install(ctx), "the activity installs")
	world.add_child(_lift)
	_lift.setup_in(ctx)
	_lift.set_process(false)
	_director.add(_lift)
	_lift.joined(ctx)
	_lift.invites["speakers"] = ["x", "x"]
	_to_start()


func _to_start() -> void:
	_heli.place(Vector3(SpeakerLift.HOME.x - 60.0, Heli.CRUISE, SpeakerLift.HOME.y + 30.0), 0.0, Heli.CRUISE)


## Frames of flight: the stick towards `to` as a player holds it, `side` a sideways wobble, `climb` the pads. Stops when
## `done` answers true.
func _fly(to: Vector2, secs: float, climb := 0.0, side := 0.0, done := Callable()) -> bool:
	for i in int(secs / DT):
		var p := _heli.global_position
		var d := to - Vector2(p.x, p.z)
		var push := clampf(d.length() / 30.0, 0.0, 1.0)
		var dir := d.normalized() * push + d.normalized().orthogonal() * side * signf(sin(i * DT * 0.8)) * push
		_heli.input_dir = Vector3(dir.x, 0, dir.y).limit_length(1.0)
		_heli.climb = climb
		_heli._step(DT)
		_lift._process(DT)
		if done.is_valid() and bool(done.call()):
			return true
	return false


func _hook() -> void:
	var home := SpeakerLift.HOME
	# Headless no mesh may load on a worker: "Initializing already initialized RID" failed other pull requests (threaded_art.gd).
	_ok(ResourceLoader.load_threaded_get_status(SpeakerLift.ART) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "headless the art loads on a worker thread")
	_ok(_fly(home, 20.0, 0.0, 0.0, func() -> bool: return Vector2(_heli.global_position.x, _heli.global_position.z).distance_to(home) < 2.0), "the helicopter does not reach the yard")
	_ok(_lift._music == null, "the music plays before the rope is tight")
	_ok(_fly(home, 20.0, -1.0, 0.0, func() -> bool: return _lift.stage == SpeakerLift.Stage.CARRY), "low over the stack the rope does not hook on")


## Straight to the ring until the stack stands on it.
func _drop(side := 0.0) -> void:
	_fly(SpeakerLift.DROP, 240.0, 0.0, side, func() -> bool: return _heli.global_position.distance_to(_lift.drop_at) < 200.0)
	_ok(_fly(SpeakerLift.DROP, 90.0, 0.0, 0.0, func() -> bool: return _lift.stage == SpeakerLift.Stage.SCENE), "the stack never stands in the ring")


func _quiet(when: String) -> void:
	_ok(_lift._music == null and AudioServer.get_bus_index(SpeakerLift.BUS) < 0 and not Sfx.ducked("speakers"), "%s: the music, its bus or the radio's hold is left" % when)


func _whole_run() -> void:
	_hud.vehicle_shown = false
	_ok(not _lift.ring() and _lift.phase == Activity.Phase.IDLE, "Mati rings while the helicopter is locked")
	_hud.vehicle_shown = true
	_hour = 5.98
	_ok(_lift.ring(), "Mati does not ring")
	_ok(_jumps == 0, "the clock jumps before the player said yes")
	_hud.press(0)
	_hud.press(0)
	_ok(_lift.phase == Activity.Phase.RUN and _flying and _lift.stage == SpeakerLift.Stage.FLY, "taking the job does not take off")
	_ok(_jumps == 1 and _hour == 22.0, "a yes at 05:58 does not wait for the night")
	_ok(_lift._scene_script == null, "accepting the job loaded the police scene on the main thread")
	_hook()
	_ok(_lift._music != null and Sfx.ducked("speakers"), "the hook does not start the music, or the radio plays under it")
	_ok(_director.load_words().size() == 2 and str(_director.load_words()[0]) != "", "the helicopter may land with the stack under it")
	_ok(_fly(SpeakerLift.CHECK, 120.0, 0.0, 0.0, func() -> bool: return _lift.checked), "a pass over Plac Teatralny is no sound check")
	_drop()
	print("check_speaker_lift: a calm flight by the square: %s" % _lift.last)
	_ok(_lift.last.get("stars") == 3 and _lift.result == Activity.Result.GOLD, "a calm flight with the sound check is not three stars")
	var zl := _wallet.zl
	_ok(zl == int(_lift.last["pay"]) and int(_wallet.jobs.get("speaker_lift", 0)) == 1, "it is not paid at the touchdown, before the scene")
	_ok(_heli.sling == 0.0 and not _lift.sling.visible, "set down: the rope is still there or the helicopter still heavy")
	_ok(not _lift._can_abort(), "the scene can be given up as a run")
	_ok(_fly(SpeakerLift.DROP, 4.0, 0.0, 0.0, func() -> bool: return _lift.scene != null), "the police scene never starts")
	_untouched()
	_ok(_lift.stage == SpeakerLift.Stage.RESULT and _wallet.zl == zl, "after the scene no card comes, or it paid again")


## The scene with nobody touching the screen: every part in its order, each beat of the officers' take after the other.
func _untouched() -> void:
	var s: RaveScene = _lift.scene
	if s == null:
		return
	s.by_hand = true
	_ok(paused and _pause.held(PauseReasons.LIVE) and not _hud.visible, "the game runs on under the scene")
	_ok(_cam.projection == Camera3D.PROJECTION_PERSPECTIVE, "the scene does not take the camera")
	_calm(s)
	var parts: Array[int] = []
	var secs := 0.0
	var before := -1
	while is_instance_valid(_lift.scene) and s.part != RaveScene.Part.OVER and secs < 60.0:
		if parts.is_empty() or parts[-1] != s.part:
			parts.append(s.part)
		s.step(DT)
		secs += DT
		if s.part >= RaveScene.Part.SILENCE and s.part != RaveScene.Part.OVER:
			var now: int = s.cop_picture(0)
			_ok(before < 0 or now - before in [0, 1] or (now < before and before == RavePartyArt.COP_PICTURES - 1), "the first officer jumps from picture %d to %d" % [before, now])
			before = now
	_ok(parts == [0, 1, 2, 3, 4], "the scene's parts come as %s" % [parts])
	_ok(secs > 15.0 and secs < 24.0, "the scene lasts %.1f s by itself" % secs)
	_ok(not s.in_time, "nobody tapped, and it was in time")
	_after_scene("untouched")


## Calm (no flashing, no shaking): over half a second of one shot the lights burn steady and the hand holds still.
func _calm(s: RaveScene) -> void:
	var part := s.part
	var t := s.t
	var was := Access.calm
	for calm: bool in [true, false]:
		Access.calm = calm
		for p: int in [RaveScene.Part.PARTY, RaveScene.Part.LIGHT]:
			s.part = p
			s.t = 0.0
			var seen := {}
			for i in 30:
				s._age += DT
				s._beats += DT * 2.2
				s._pose_boat()
				s._pose_lights()
				seen["%s %.3f" % [s._beacons.map(func(b: Node3D) -> bool: return b.visible), s._stage_light.light_energy]] = true
			_ok((seen.size() == 1) == calm, "Calm %s, part %d: %d looks of the lights in half a second" % ["on" if calm else "off", p, seen.size()])
	Access.calm = was
	s.part = part
	s.t = t


func _after_scene(how: String) -> void:
	_ok(_lift.scene == null and not paused and _hud.visible, "%s: the scene, its pause or the hidden HUD is left" % how)
	_ok(_cam.projection == Camera3D.PROJECTION_ORTHOGONAL and _cam.size == 77.0 and _cam.position == Vector3(1, 2, 3) and _cam.environment == null, "%s: the camera is not as it was" % how)
	_ok(not Sfx.ducked("scene"), "%s: the city stays silent" % how)


## Replay scene: a tap in time, then a skip; no money or extra flight.
func _scene_again() -> void:
	_ok(_hud.button_words_en.has("REPLAY SCENE") and not _hud.button_words_en.has("FLY AGAIN"),
			"a three-star run can replay the scene without suggesting another flight")
	var zl := _wallet.zl
	for way: String in ["tap", "skip"]:
		_hud.press(1)
		var s: RaveScene = _lift.scene
		_ok(s != null, "JESZCZE RAZ shows nothing")
		if s == null:
			return
		s.by_hand = true
		s._pressed(false)
		_ok(is_instance_valid(_lift.scene), "a tap in the first moment, still from the card, skips the scene")
		if way == "tap":
			while s.part != RaveScene.Part.LIGHT:
				s.step(DT)
			s._pressed(false)
			_ok(s.part == RaveScene.Part.SILENCE and s.in_time, "the tap does not stop the music")
			_ok(_lift._music.stream_paused, "CISZA! and the music plays on")
			# A phone's touch comes twice, the second time as a mouse press; and people tap twice.
			s._pressed(false)
			_ok(is_instance_valid(_lift.scene) and s.part == RaveScene.Part.SILENCE, "a second tap on CISZA! skips the officers")
			var twin := InputEventMouseButton.new()
			twin.pressed = true
			twin.device = InputEvent.DEVICE_ID_EMULATION
			s.step(1.0)
			s._ui._input(twin)
			_ok(is_instance_valid(_lift.scene) and s.part == RaveScene.Part.SILENCE, "the touch's own mouse press skips the officers")
			s._pressed(true)
		else:
			s.step(1.0)
			s._pressed(false)
		_after_scene(way)
		_ok(_lift.stage == SpeakerLift.Stage.RESULT and not _lift._music.stream_paused, "%s: no card, or the music stays off" % way)
	_ok(_wallet.zl == zl, "the scene seen again was paid")
	_hud.press(0)
	_ok(_lift.phase == Activity.Phase.IDLE and _lift._rig != null, "the party stops with the card still in the air")
	_fly(SpeakerLift.CHECK, 40.0)
	_ok(_lift._rig == null, "the player is gone, the stack is not")
	_quiet("after the party")


func _wild_run() -> void:
	_to_start()
	_lift.start()
	_hook()
	var worst := 0.0
	_heli.input_dir = Vector3.ZERO
	for i in 60 * 20:
		_heli.input_dir = Vector3(signf(sin(i * DT * 1.5)), 0, 0)
		_heli._step(DT)
		_lift._process(DT)
		worst = maxf(worst, _lift._filter.cutoff_hz)
	_ok(worst > 500.0, "a wild swing does not take the bass away (%.0f Hz)" % worst)
	_ok(_dialogue.count("speaker_lift_mati", "swing") > 0, "nobody says a word about the swinging")
	_drop(0.8)
	print("check_speaker_lift: a wild flight: %s" % _lift.last)
	_ok(_lift.last.get("stars") == 1 and int(_lift.last.get("pay", 0)) >= 200 and _lift.result == Activity.Result.SILVER, "weaving all the way is not a paid, one star flight")
	_ok(_lift._filter.cutoff_hz < 30.0, "on the ground the bass is still gone")
	_fly(SpeakerLift.DROP, 4.0, 0.0, 0.0, func() -> bool: return _lift.scene != null)
	if _lift.scene != null:
		_lift.scene.by_hand = true
		_lift.scene.step(1.0)
		_lift.scene._pressed(false)
	var zl := _wallet.zl
	var done := int(_wallet.jobs["speaker_lift"])
	var serial := _lift.run_serial
	_ok(_hud.button_words_en.has("FLY AGAIN") and "fly gently" in _hud.body_en and "sound check" in _hud.body_en,
			"a one-star card names both missing stars and offers a new flight")
	_hud.press(2)
	_ok(_lift.stage == SpeakerLift.Stage.FLY and _lift.phase == Activity.Phase.RUN and _lift.run_serial == serial + 1
			and _lift.last.is_empty() and not _lift.checked and _lift.has_target() and _heli.sling == 0.0,
			"Fly again starts a fresh pickup through the activity")
	_ok(_wallet.zl == zl and int(_wallet.jobs["speaker_lift"]) == done, "the retry does not pay until delivery")
	_lift.drop(true)


func _given_up() -> void:
	_to_start()
	_lift.start()
	# Keep the loaded art alive so the synthetic request is a cache hit, even in headless.
	var cached := load(SpeakerLift.ART) as RavePartyArt
	if cached != null and ResourceLoader.load_threaded_request(SpeakerLift.ART) == OK:
		_lift._asked[SpeakerLift.ART] = true
		_lift.drop(true)
		var until := Time.get_ticks_msec() + 1000
		while ResourceLoader.load_threaded_get_status(SpeakerLift.ART) == ResourceLoader.THREAD_LOAD_IN_PROGRESS \
				and Time.get_ticks_msec() < until:
			await process_frame
		_lift._tick(DT)
		await process_frame
		_lift._tick(DT)
		var drained := ResourceLoader.load_threaded_get_status(SpeakerLift.ART) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		_ok(drained and _lift._asked.is_empty(), "giving up before the hook left an open art request")
		if not drained:
			ResourceLoader.load_threaded_get(SpeakerLift.ART)
	else:
		_ok(false, "could not create the cached art request")
	_to_start()
	_lift.start()
	_hook()
	_ok(_lift._rig != null, "retry after giving up does not build the rig")
	var zl := _wallet.zl
	_track = weakref(_lift._music.get_stream_playback())
	_lift.drop(true)
	_ok(_wallet.zl == zl and _heli.sling == 0.0 and not _lift.sling.visible and _lift._rig == null, "given up with a load: something of it is left, or it was paid")
	_quiet("given up")
