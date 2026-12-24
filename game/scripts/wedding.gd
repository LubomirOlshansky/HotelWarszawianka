extends "res://scripts/activity.gd"
## Foto Wesele, the wedding photographer's quest (F 2026-12-23; docs/design/wedding-quest.md). Phase 1:
## one leg of the convoy, from its grid to its stop, behind --wedding-quest= and nothing else: no call,
## no pay, nothing saved. The stops, the call and the pay come in phase 2, the photo in phase 3.
##
## The convoy itself is wedding_convoy.gd; this puts the player in it and gives it its words and horns.
## The target is the leg's stop, not the leader: the way there is the leader's way, and a target that
## drives would have the road guide search the map again every few seconds. The leader is a dot on the map.
##
## Flags (dev_flags.gd): --wedding-quest=convoy1|convoy2, `:bot` (a driver that knows the way drives the
## player's car), `:alone` (with `bot`: the same drive and traffic without the convoy, for a bench).

const Convoy := preload("res://scripts/wedding_convoy.gd")
const Traffic := preload("res://scripts/traffic.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Lang := preload("res://scripts/lang.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")

const DATA := "res://data/wedding.json"
const WORDS := "wedding_quest"
const ROSE := Color("#f29bb8")
## The wedding is at noon, whatever the clock says.
const NOON := Vector2(12.0, 13.0)
## The leg is over once the player stands this near the parked leader (m) and this slow (m/s).
const PARKED_NEAR := 30.0
const PARKED_V := 3.0
## The horns: seconds between two, heard from this far (m).
const HONK := Vector2(1.2, 3.5)
const HEAR := 60.0
## The least time between two of Krzychu's lines (s), but for the ones that tell where to go.
const LINE_GAP := 7.0
const MUST_SAY: Array[StringName] = [&"wait", &"wave", &"gone_on", &"there"]
const TICK := 0.25
## The bot's pace: an average player's (the race bench's test driver).
const BOT_PACE := 1.8

var convoy: Convoy
var traffic: Traffic
var graph: LaneGraph
var sfx: Node
var bubbles: Node
var leg := ""

var _place_car: Callable
var _bot := false
var _alone := false
var _tick_t := 0.0
var _honk_t := 0.0
var _said_t := -INF
var _ghost: Traffic.Driver
var _mask := -1
var _most := INF


func install(ctx: GameCtx) -> bool:
	var parts: PackedStringArray = ctx.flags.wedding_quest_flag.split(":")
	leg = parts[0]
	if leg == "" or ctx.traffic == null or ctx.graph == null:
		return false
	super(ctx)
	name = "Wedding"
	tag = "wedding"
	colour = ROSE
	run_hours = NOON
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	log_on = true
	traffic = ctx.traffic
	graph = ctx.graph
	sfx = ctx.sfx
	bubbles = ctx.bubbles
	car = ctx.car
	vehicle = ctx.vehicle
	_place_car = ctx.place_car
	_bot = "bot" in parts
	_alone = _bot and "alone" in parts
	return true


func joined(_ctx: GameCtx) -> void:
	get_tree().create_timer(1.5).timeout.connect(_ask_in)


func _ask_in() -> void:
	if phase == Phase.IDLE and str(start_blocker.call()) == "":
		start()
	else:
		get_tree().create_timer(1.0).timeout.connect(_ask_in)


## No call yet: only the flag starts it.
func _idle_tick(_dt: float) -> void:
	pass


func _begin() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	convoy = Convoy.new()
	convoy.setup(graph, traffic)
	convoy.said = _on_said
	if not data["legs"].has(leg) or not convoy.lay(data["legs"][leg]):
		push_error("wedding: no leg %s on this map" % leg)
		finish("failed")
		return
	var pose := convoy.grid()
	_place_car.call(Vector3(pose.origin.x, _ground(Vector2(pose.origin.x, pose.origin.z)), pose.origin.z), pose.basis.get_euler().y)
	if not _alone and not convoy.start(run_serial):
		finish("failed")
		return
	if _bot:
		_start_bot()
	set_target(Vector2(convoy.stop_at.x, convoy.stop_at.z), false, Vector3.INF, 8.0)
	_tick_t = 0.0
	_honk_t = HONK.x
	_log("%s, %.0f m%s" % [leg, convoy.length, " without the convoy" if _alone else ""])


func _run_tick(dt: float) -> void:
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	var fwd := -car.global_basis.z
	if not _alone:
		convoy.tick(dt, at, Vector2(fwd.x, fwd.z).normalized())
		_horns(dt, at)
	_tick_t -= dt
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	if _alone:
		if at.distance_to(convoy.stop_at) < PARKED_NEAR:
			_over()
		return
	hud.set_quest_dots(PackedVector2Array([Vector2(convoy.lead.pos.x, convoy.lead.pos.z)]), PackedColorArray([Color.WHITE]))
	var title := _words("title")
	status(Lang.pick(str(title[0]), str(title[1])), "", "%d m" % roundi(at.distance_to(convoy.stop_at)), _words("hint"), convoy.ribbon, ROSE)
	if convoy.state == Convoy.State.THERE and convoy.gap < PARKED_NEAR and absf(float(v[3])) < PARKED_V:
		_over()


func _over() -> void:
	print("wedding: %s over in %.1f s, ribbon %.2f, %d reseats, %d hops" % [leg, _run_t, convoy.ribbon, convoy.reseats, convoy.hops])
	hud.cue("checkpoint")
	finish()


func _words(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


## Krzychu's lines, over his car; from the stop he is out of sight, so that one is a note.
func _on_said(what: StringName) -> void:
	_log("%s at %.0f m" % [what, convoy.gap])
	if not what in MUST_SAY and _run_t - _said_t < LINE_GAP:
		return
	_said_t = _run_t
	var l := _words(what)
	if what == &"gone_on":
		hud.toast(str(l[0]), str(l[1]))
	elif bubbles != null:
		var d := convoy.lead
		bubbles.say(func() -> Vector3: return d.pos, "Krzychu", str(l[0]), str(l[1]), 3.0, ROSE, 3.0)


func _horns(dt: float, at: Vector3) -> void:
	_honk_t -= dt
	if _honk_t > 0.0 or sfx == null:
		return
	_honk_t = randf_range(HONK.x, HONK.y)
	var cars: Array = [convoy.lead] + convoy.guests
	var d: Traffic.Driver = cars[randi() % cars.size()]
	if d.active and d.pos.distance_to(at) < HEAR:
		sfx.try_traffic_horn(d.pos, randf() < 0.5, randf_range(-6.0, -3.0), Sfx.HornReason.WEDDING)


## The stop is where the leader parks, and he shows it: no braking for the player on the way.
func stop_spot() -> Vector3:
	return Vector3.INF


## A chase in the street: the camera does not turn to the stop, and the street's own weddings wait.
func target_source() -> String:
	return "race"


func _quit_words() -> Array:
	return _words("quit")


## However it ends: the cars are the town's, the traffic what the settings say.
func _ended() -> void:
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	if convoy != null:
		convoy.end()
	convoy = null
	if _ghost != null:
		if _alone:
			traffic.density_most = _most
		traffic.remove(_ghost)
		_ghost = null
		if _mask >= 0:
			car.collision_mask = _mask
			_mask = -1


# --- the test driver -------------------------------------------------------------------------------

func _start_bot() -> void:
	if _alone:
		_most = traffic.density_most
		traffic.density_most = minf(_most, Convoy.TRAFFIC_MOST)
	_ghost = convoy.test_driver(BOT_PACE)


## --wedding-quest=...:bot: the car goes where its driver is.
func drive_player() -> bool:
	if _ghost == null or convoy == null:
		return false
	if _mask < 0:
		_mask = car.collision_mask
	car.collision_mask = 0
	_ghost.v_cap = 0.0 if _alone else convoy.manners(_ghost)
	car.global_position = _ghost.pos
	car.rotation.y = _ghost.yaw
	car.vel = Vector3(-sin(_ghost.yaw), 0.0, -cos(_ghost.yaw)) * _ghost.v
	car.throttle = 0.0
	car.braking = false
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()
	return true
