extends Node3D
## The place scenes (docs/design/place-scenes.md; F 23 Dec: the small gags of the reels should be in the city).
## A scene belongs to one place and is written in game/data/place_scenes/PLACE.json: people and things with a
## short loop that goes on while the player drives up, and one surprise once they are looking. scene_cast.gd
## plays and draws a scene; this script says when: it wakes a scene out of sight, waits until the driver
## really sees it and the street's beat has room (road_rules.gd: a surprise is a small moment, booked before it
## starts), and puts it to sleep again behind them. Scenes at a spot found on the way are crash_scenes.gd's.
##
## Nothing depends on a scene: nobody is hurt, nothing is paid, and with the scenes hushed (a chase, a race, the
## guide) or from the helicopter there is only the loop.

const Cast := preload("res://scripts/scene_cast.gd")
const QueueCast := preload("res://scripts/queue_cast.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Tiers := preload("res://scripts/tiers.gd")

const DIR := "res://data/place_scenes/"
const PLACES := ["karowa"]
const TICK := 0.1
## A scene wakes inside WAKE m and sleeps past SLEEP m, both only out of sight.
const WAKE := 220.0
const SLEEP := 260.0
## Where the picture behind the car reaches further up a street (tiers.gd "lens_birth"), WAKE is this far past its end.
const PAST_SIGHT := 40.0
## The surprise: its look is inside the picture's middle MIDDLE, clear of roofs, within REACH m, for
## Rules.VISIBLE_SECONDS, and will be there STILL_THERE s later at this speed (it shows its point by then).
const REACH := 90.0
const MIDDLE := 0.86
const STILL_THERE := 2.0
## It waits until the driver is this near (m), where it reads best, or until the look is about to leave the
## picture: LAST_CALL s from now it would be gone.
const NEAR := 32.0
const LAST_CALL := 3.5
const POSE_TICK := 1.0 / 30.0
const DODGE_NEAR := 30.0
const TALK_NEAR := 42.0
const HORN_NEAR := 22.0
const HORN_GAP := 5.0
## This many people off their feet and the scene goes off by itself.
const SPOILED := 3
## Beyond FAR m a scene's people move FAR_TICK s at a time.
const FAR := 70.0
const FAR_TICK := 1.0 / 10.0
## Over the whole group, balloons and all: at head height the box hid the people it belongs to.
const BUBBLE_UP := 5.0
## A surprise's line waits this long (s) for the air to be free.
const CUE_PATIENCE := 2.6
## Small talk waits at most this long (s) for a surprise to begin.
const AIR := 8.0
const BUBBLE := Color("#ffc21a")
## The seconds between lines, and before the same surprise may come again (a game day).
static var TALK_GAP: Vector2 = Pacer.span("place_scenes", "talk_gap")
static var AGAIN: float = Pacer.num("place_scenes", "again")

enum Stage { ASLEEP, LOOP, ACT, AFTER }


## One scene's state.
class Show:
	var cast: Cast
	var id: StringName
	var stage := Stage.ASLEEP
	## Seconds the driver has seen its look; the clock when its surprise may come again.
	var seen_for := 0.0
	var again_at := 0.0
	var cue := 0
	## The line of the surprise still to be said: [member, tag], for how long, and whether one has been heard.
	var waiting: Array = []
	var wait_t := 0.0
	var spoke := false
	var talk := 2.0
	var turn := 0
	var exposure := 0
	var pose_t := 0.0
	## Metres to the player.
	var dist := INF
	## Member -> where they are, for the bubbles: one speaker keeps one anchor.
	var mouths := {}


var traffic: Node3D
var walkers: Node3D
var map: Node3D
var dialogue: Node
var sfx: Node
var weather: Node
var hour: Callable
var vehicle: Callable
## (at, from, leaves): a driver at `from` sees the ground point `at` past roofs and, with `leaves`, past the crowns
## of trees (follow_camera.gd `shows`).
var sees := Callable()
## The street's beat (road_rules.gd `introduce`): the other owners, and the moments nothing new may start.
var peers: Array[Callable] = []
var hushed: Callable
var enabled := true
## Scenes that stay away for now (`hold`).
var held := {}
var log_on := false
## The bench: every scene awake and going, wherever the player is.
var forced := false
## crowds.gd, whose people on the same pavement ("instead") stand aside while a scene is awake.
var crowds: Node

var shows: Array[Show] = []
var spent_usec := 0
## Surprises started, and those the player caused.
var acts := 0
var provoked := 0

## The queues still to be built, one a tick once the game runs: not in the loading.
var _later: Array[Dictionary] = []
var _recency := Rules.Recency.new()
var _prepared := {}
var _prepared_show: Show
var _staged: Show
var _clock := 0.0
var _t := 0.0
var _last := Vector3.INF
var _vel := Vector2.ZERO
var _horn_at := -INF
var _exposure_id := 0
var _rng := RandomNumberGenerator.new()


## The scenes under `parent`, or null when they are off for this run.
static func make(ctx: Object, parent: Node, people: Node3D, driver_sees: Callable, still_crowds: Node = null) -> Node:
	var f: Variant = ctx.flags
	var flag: String = f.place_scenes_flag if f != null else ""
	if ctx.traffic == null or flag == "0" or (flag == "" and f != null and not f._crash_auto):
		return null
	var out: Node3D = (load("res://scripts/place_scenes.gd") as GDScript).new()
	out.name = "PlaceScenes"
	for key: String in ["traffic", "map", "dialogue", "sfx", "weather", "hour", "vehicle"]:
		out.set(key, ctx.get(key))
	out.walkers = people
	out.crowds = still_crowds
	out.sees = driver_sees
	out.forced = flag == "all"
	out.log_on = flag == "log"
	out.add_to_group("place_scenes")
	parent.add_child(out)
	out.setup()
	return out


func setup(seed_value := -1) -> void:
	if seed_value >= 0:
		_rng.seed = seed_value
	_recency.vary(_rng.randf())
	for place: String in PLACES:
		var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + place + ".json"))
		if not file is Dictionary:
			push_error("place scenes: %s.json does not read" % place)
			continue
		for entry: Dictionary in file["scenes"]:
			add(entry)
	_later = QueueCast.entries()


func add(entry: Dictionary) -> Show:
	var show := Show.new()
	show.id = StringName(entry["id"])
	show.cast = QueueCast.new() if entry.has("queue") else Cast.new()
	add_child(show.cast)
	show.cast.setup(entry, map.ground_height if entry["surface"] == "top" else map.terrain_height)
	shows.append(show)
	return show


## Scene `id` stays away while `on` (a quest plays at its place: the wedding quest on Karowa). One in view goes
## once nobody looks. By the group "place_scenes".
func hold(id: StringName, on: bool) -> void:
	if on:
		held[id] = true
	else:
		held.erase(id)


func moment_status() -> Dictionary:
	return _recency.status(false, _staged != null and _staged.stage == Stage.ACT, _prepared)


func _process(dt: float) -> void:
	if dt <= 0.0 or not enabled:
		return
	var t0 := Time.get_ticks_usec()
	_t += dt
	if _t >= TICK:
		step(_t)
		_t = 0.0
	for show in shows:
		if show.stage == Stage.ASLEEP:
			continue
		show.pose_t += dt
		if show.pose_t >= (POSE_TICK if show.dist < FAR else FAR_TICK) and (show.stage == Stage.ACT or _on_screen(show)):
			_advance(show, show.pose_t)
			show.pose_t = 0.0
	spent_usec += Time.get_ticks_usec() - t0


## The clips move on by `dt`: the act's cues, its end.
func _advance(show: Show, dt: float) -> void:
	if show.cast is QueueCast:
		show.cast.wet = weather != null and weather.raining()
	show.cast.pose(minf(dt, 0.25))
	_ask(show, dt)
	if show.stage != Stage.ACT:
		return
	var cues: Array = show.cast.spec.get("cues", [])
	while show.cue < cues.size() and show.cast.clock >= float(cues[show.cue][0]):
		_cue(show, cues[show.cue])
		show.cue += 1
	if show.cast.clock >= show.cast.length():
		show.stage = Stage.AFTER
		show.talk = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
		show.turn = 0
		show.cast.play(Cast.Clip.AFTER)
		Exposure.report(&"place_scenes", show.id, show.exposure, Exposure.Stage.CLEARED)


func _cue(show: Show, cue: Array) -> void:
	if cue[1] == "sound":
		if sfx != null:
			sfx.play_at(cue[2], show.cast.look)
	else:
		show.waiting = [cue[2], cue[3]]
		show.wait_t = CUE_PATIENCE
		_ask(show, 0.0)


## The surprise's own words: the first of them answers the player like a skit's acted line (chatter.gd), and a
## line refused now (another one is up, the gap after it runs) is asked for again for a moment.
func _ask(show: Show, dt: float) -> void:
	if show.waiting.is_empty():
		return
	show.wait_t -= dt
	if show.wait_t < 0.0 or _say(show, show.waiting[0], show.waiting[1], not show.spoke):
		show.spoke = show.spoke or show.wait_t >= 0.0
		show.waiting = []


## One tick, `dt` seconds after the last.
func step(dt: float) -> void:
	_clock += dt
	if not _later.is_empty():
		add(_later.pop_back())
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var player: Vector3 = v[0]
	var flying := bool(v[2])
	var moved := player - _last if _last.is_finite() else Vector3.ZERO
	_last = player
	# The way the vehicle really went: a car sliding sideways is in the way sideways.
	_vel = Vector2(moved.x, moved.z) / dt if moved.length() < 12.0 else Vector2.ZERO
	_recency.advance(dt, not flying and float(v[1]) > Rules.PACING_SPEED * 3.6)
	var wake := maxf(WAKE, float(Tiers.value(Tiers.level, "lens_birth", 0.0)) + PAST_SIGHT)
	for show in shows:
		var dist := Vector2(player.x, player.z).distance_to(Vector2(show.cast.middle.x, show.cast.middle.z))
		show.dist = dist
		if show.stage == Stage.ASLEEP:
			if (dist < wake or forced) and _open(show) and not _on_screen(show, true):
				_wake(show)
			continue
		if not forced and (dist > wake + SLEEP - WAKE or not _open(show)) and not _on_screen(show, true):
			_sleep(show)
			continue
		if flying:
			continue
		if dist < DODGE_NEAR:
			_dodge(show, player)
		if dist < TALK_NEAR:
			_talk(show, dt)
	if _staged != null and _staged.stage == Stage.ACT and _recency.needs_observation():
		_recency.observe(_in_view(_staged, player, 0.0), dt, _staged.id, _flat(_staged), false)
	_surprise(player, flying, dt)


## A scene keeps its hours (a club's run over midnight), and people in their best clothes go home in the rain;
## a queue puts up its umbrellas.
func _open(show: Show) -> bool:
	if held.has(show.id):
		return false
	if forced:
		return true
	var h := float(hour.call()) if hour.is_valid() else 12.0
	var from := float(show.cast.spec["hours"][0])
	var to := float(show.cast.spec["hours"][1])
	var on := h >= from and h < to if from < to else h >= from or h < to
	return on and (show.cast.spec.get("rain", false) or weather == null or not weather.raining())


func _wake(show: Show) -> void:
	show.stage = Stage.LOOP
	show.seen_for = 0.0
	show.talk = _rng.randf_range(TALK_GAP.x, TALK_GAP.y) * 0.4
	show.turn = _rng.randi() % 8
	show.cast.wake()
	if walkers != null:
		walkers.reserve(show.id, _flat(show), float(show.cast.spec["radius"]))
	_make_room(show, true)
	_log("%s wakes" % show.id)


func _sleep(show: Show) -> void:
	if _prepared_show == show:
		_unbook()
	if show.stage == Stage.ACT:
		Exposure.report(&"place_scenes", show.id, show.exposure, Exposure.Stage.CLEARED)
	show.stage = Stage.ASLEEP
	show.cast.sleep()
	if walkers != null:
		walkers.release(show.id)
	_make_room(show, false)
	_log("%s sleeps" % show.id)


func _make_room(show: Show, on: bool) -> void:
	var group: String = show.cast.spec.get("instead", "")
	if crowds != null and group != "":
		crowds.stand_aside(group, on)


## The scene the driver has in view gets its surprise: booked in the beat on one tick, started on the next.
func _surprise(player: Vector3, flying: bool, dt: float) -> void:
	var quiet := flying or (hushed.is_valid() and bool(hushed.call()))
	for show in shows:
		if show.stage != Stage.LOOP or _clock < show.again_at:
			continue
		show.seen_for = show.seen_for + dt if not quiet and _in_view(show, player, STILL_THERE) else 0.0
		if show.seen_for < Rules.VISIBLE_SECONDS:
			if _prepared_show == show:
				_unbook()
			continue
		if _prepared_show != show and _flat(show).distance_to(Vector2(player.x, player.z)) > NEAR \
				and _framed(_look_in(show, LAST_CALL)):
			continue
		var others := Rules.ask(peers)
		if _prepared_show == show:
			# With the radio's news on the screen nobody here could be heard: wait for its end, but not until the
			# place is behind the car.
			if show.seen_for < AIR and dialogue != null and dialogue.has_method("street_free") and not dialogue.street_free() \
					and _framed(_look_in(show, LAST_CALL)):
				continue
			if Rules.may_activate(_prepared, _recency, others):
				_unbook()
				start(show)
		elif _prepared_show == null and _recency.rested(show.id) and Rules.room_for(false, _recency, others) \
				and Rules.site_free(_flat(show), false, _recency, others):
			_prepared_show = show
			_prepared = Rules.prepare_site("place_scenes", shows.find(show), _flat(show), _clock, false)


func _unbook() -> void:
	_prepared = {}
	_prepared_show = null


## The surprise starts now, from wherever everybody is.
func start(show: Show, by_player := false) -> void:
	show.stage = Stage.ACT
	show.cue = 0
	show.spoke = false
	show.waiting = []
	show.again_at = _clock + AGAIN
	show.cast.play(Cast.Clip.ACT)
	acts += 1
	provoked += int(by_player)
	_staged = show
	_recency.reset_action()
	_exposure_id += 1
	show.exposure = _exposure_id
	var cast := show.cast
	var anchor := func() -> Vector3: return cast.middle if is_instance_valid(cast) and cast.visible else Vector3.INF
	Exposure.report(&"place_scenes", show.id, show.exposure, Exposure.Stage.PLACED, null, by_player, "", Exposure.Moment.SMALL)
	Exposure.report(&"place_scenes", show.id, show.exposure, Exposure.Stage.ACTION, anchor, by_player, "", Exposure.Moment.SMALL)
	_log("%s: the surprise%s" % [show.id, " (the player's doing)" if by_player else ""])


func _dodge(show: Show, player: Vector3) -> void:
	var n := show.cast.dodge(player, _vel)
	if n == 0:
		return
	if sfx != null:
		sfx.play_at("crowd_eee", show.cast.middle)
	if show.cast.leaps >= SPOILED and show.cast.leaps - n < SPOILED:
		_say(show, str(show.cast.spec["talk"][0][0]), "spoiled")
		if show.stage == Stage.LOOP and _clock >= show.again_at and not (hushed.is_valid() and bool(hushed.call())):
			start(show, true)


## The player's horn (main.gd `_honk`): everybody near starts, one of them answers.
func honk(at: Vector3) -> void:
	for show in shows:
		if show.stage == Stage.ASLEEP or show.cast.middle.distance_to(at) > HORN_NEAR:
			continue
		show.cast.hop()
		if _clock - _horn_at >= HORN_GAP:
			_horn_at = _clock
			_say(show, str(show.cast.spec["talk"][0][0]), "honk")


func _talk(show: Show, dt: float) -> void:
	show.talk -= dt
	# Small talk leaves the air free for a surprise about to start.
	if show.talk > 0.0 or show.stage == Stage.ACT or show.stage == Stage.LOOP and show.seen_for > 0.0 and show.seen_for < AIR and _clock >= show.again_at:
		return
	show.talk = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
	var turns: Array = show.cast.spec["talk" if show.stage == Stage.LOOP else "talk_after"]
	var row: Array = turns[show.turn % turns.size()]
	show.turn += 1
	_say(show, row[0], row[1])


func _say(show: Show, member: String, tag: String, acted := false) -> bool:
	# Whoever is inside or has gone says nothing.
	if dialogue == null or not show.cast.shown(member):
		return false
	if not show.mouths.has(member):
		var cast := show.cast
		show.mouths[member] = func() -> Vector3: return cast.at(member) if is_instance_valid(cast) else Vector3.ZERO
	var group: String = show.cast.spec["lines"]
	var up := float(show.cast.spec.get("bubble_up", BUBBLE_UP))
	var l: Array = dialogue.say_reaction(show.mouths[member], "", group, tag, 3.2, BUBBLE, up, true, "street_skit") if acted else []
	if l.is_empty():
		# Small talk, and a surprise's words when somebody in the street has just reacted to the player.
		l = dialogue.say_ambient(show.mouths[member], "", group, tag, 3.2, BUBBLE, up, true)
	if not l.is_empty():
		_log("%s: %s" % [member, l[0]])
	return not l.is_empty()


func _flat(show: Show) -> Vector2:
	return Vector2(show.cast.middle.x, show.cast.middle.z)


## The driver sees the scene's look now and, at this speed, `ahead` seconds from now.
func _in_view(show: Show, player: Vector3, ahead: float) -> bool:
	var look := show.cast.look
	if absf(show.cast.middle.y - player.y) > 9.0 or _flat(show).distance_to(Vector2(player.x, player.z)) > REACH:
		return false
	if not _framed(look) or (ahead > 0.0 and not _framed(_look_in(show, ahead))):
		return false
	if not sees.is_valid():
		return true
	# A long scene close by: either end will do, and no crown hides all of it.
	var far := show.cast.far_look
	var leaves := far == look or _flat(show).distance_to(Vector2(player.x, player.z)) > NEAR
	return bool(sees.call(look - Vector3.UP, player, leaves)) or (far != look and bool(sees.call(far - Vector3.UP, player, leaves)))


## Where the look will be in the picture `ahead` s from now: the camera goes with the vehicle.
func _look_in(show: Show, ahead: float) -> Vector3:
	return show.cast.look - Vector3(_vel.x, 0.0, _vel.y) * ahead


func _framed(at: Vector3) -> bool:
	var cam: Camera3D = traffic.cam
	if cam == null or not cam.is_position_in_frustum(at):
		return false
	var rect := cam.get_viewport().get_visible_rect()
	var d := cam.unproject_position(at) - rect.get_center()
	return absf(d.x) < rect.size.x * 0.5 * MIDDLE and absf(d.y) < rect.size.y * 0.5 * MIDDLE


## Anything of the scene is on the screen (the wide test: what appears and goes must not be seen to). `deep`: as far
## as the picture behind the car is clear, not only as far as people are seen to move.
func _on_screen(show: Show, deep := false) -> bool:
	var r := float(show.cast.spec["radius"])
	var m := show.cast.middle
	for at: Vector3 in [m, show.cast.look, m + Vector3(r, 0, 0), m - Vector3(r, 0, 0), m + Vector3(0, 0, r), m - Vector3(0, 0, r)]:
		if (traffic.birth_visible(at, 5.0) if deep else traffic.on_screen(at, 5.0)):
			return true
	return false


func _log(text: String) -> void:
	if log_on:
		print("place scenes: ", text)
