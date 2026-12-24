extends "res://scripts/activity.gd"
## Foto Wesele, the wedding photographer's quest (F 2026-12-23; docs/design/wedding-quest.md), a side questline
## (story `wedding`). Krzychu, the best man, calls: their photographer drove to the wrong village. The player takes
## Kinga and Igor from the Column through the Old Town's lanes to the Rynek, out to Podwale where the convoy waits
## behind the neighbours' rope (the brama), and drives with it to Karowa and onto Most Świętokrzyski.
##
## The run is a row of stops (data/wedding.json `stops`), each reached one way (`by`: the road, a lane of the Old
## Town, a leg of the convoy) and closed one way (`end`: a photo, the rope). Phase 2: at a photo stop the couple
## take their picture themselves; the viewfinder and the album come in phase 3, which is why the quest is off
## without its flag. The convoy is wedding_convoy.gd, the figures at a stop are one scene_cast.gd a stop.
##
## On a leg of the convoy the target is the leg's stop, not the leader: the way there is the leader's way, and a
## target that drives would have the road guide search the map again every few seconds.
##
## Closing the game: every stop saves its number (`keep`, KEY), and a run cut short goes on from there with the car
## put at that stop, since the game's own resume knows only the roads and the Old Town has none.
## Nothing fails the quest: the convoy waits, the ribbon stands still. Only the ✕ and `play_limit` end it.
##
## Flags (dev_flags.gd): --wedding-quest=on (Krzychu calls by the clock), call (he rings at once), go (it starts),
## a stop's id (it starts there), convoy1|convoy2 (that leg alone); `:bot` drives the player's car through it,
## `:alone` (a leg with `bot`) drives the leg and its traffic without the convoy, for a bench.

const Convoy := preload("res://scripts/wedding_convoy.gd")
const Traffic := preload("res://scripts/traffic.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Lang := preload("res://scripts/lang.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Props := preload("res://scripts/scene_props.gd")
const Models := preload("res://scripts/models.gd")
const Cast := preload("res://scripts/scene_cast.gd")

const DATA := "res://data/wedding.json"
const WORDS := "wedding_quest"
const TALK := "wedding_couple"
const STORY := "wedding"
## The save's key: {"stop": the last one reached, "done": its picture is taken, "ribbons": [leg 1, leg 2]}.
const KEY := "wedding"
const BEST_MAN := "Krzychu"
const ROSE := Color("#f29bb8")
## The wedding is at noon, whatever the clock says.
const NOON := Vector2(12.0, 13.0)
static var HOURS: Vector2 = Pacer.span("wedding", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("wedding", "first_call")
static var CALL_COOL: float = Pacer.num("wedding", "call_cool")
const PLAY_LIMIT := 1500.0
## The street's own wedding on Karowa stands where our couple do (place_scenes.gd).
const OTHER_WEDDING := &"karowa_wedding"
## At a stop: this near (m), this slow (km/h), this long (s).
const NEAR := 8.0
const ARRIVE_KMH := StopAssist.STOP_SPEED * 3.6
const HOLD := 0.6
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
## The picture: the walk from the car (m/s, and its seconds at least and at most), then seconds to the click,
## to the walk back and to the end of it.
const WALK := 4.0
const WALK_T := Vector2(1.0, 4.0)
const CLICK := 1.8
const POSED := 3.0
## The view turns to the picture and back in this long (s).
const TURN := 0.9
## Figures move only this near the player (m).
const CAST_NEAR := 110.0
## The brama: hoots that lift the rope, its place ahead of the convoy's leader and the view of it (m), the
## seconds it takes to fall.
const HOOTS := 3
const ROPE_AHEAD := 7.0
const GATE_VIEW := 30.0
const ROPE_FALLS := 1.6
## A hit from here on (m/s) and the couple say something, not more often than this (s).
const BUMP := 3.0
const BUMP_GAP := 6.0
## Both ribbons this full: the questline's gold.
const GOLD_RIBBON := 0.9
## The bot's pace: an average player's on the road (the race bench's test driver), m/s in the lanes.
const BOT_PACE := 1.8
const BOT_LANES := 9.0

enum Stage { DRIVE, CONVOY, PHOTO, GATE, DONE }

var stage := Stage.DRIVE
var data := {}
## The stop the player drives to, or stands at.
var stop := 0
## How full each leg's ribbon got.
var ribbons: Array[float] = [0.0, 0.0]
var hoots := 0
var convoy: Convoy
var traffic: Traffic
var graph: LaneGraph
var sfx: Node
var bubbles: Node
## The leg of the convoy under way ("" before the first).
var leg := ""
## The last run's end (a check reads it).
var last := {}

var _flag := ""
var _only := ""
var _place_car: Callable
var _bot := false
var _alone := false
var _cast: Cast
var _left: Cast
## The balloons on Krzychu's roof: which of the white cars to follow.
var _balloons: MeshInstance3D
var _cast_of := -1
var _view := 1.0
var _yaw := 0.0
var _gate_t := 0.0
var _hold := 0.0
var _stage_t := 0.0
var _walk_t := 0.0
var _clicked := false
var _tick_t := 0.0
var _honk_t := 0.0
var _said_t := -INF
var _bump_t := 0.0
var _chat_t := INF
var _route := PackedVector2Array()
var _under_way := false
var _ghost: Traffic.Driver
var _mask := -1
var _most := INF


func install(ctx: GameCtx) -> bool:
	var parts: PackedStringArray = ctx.flags.wedding_quest_flag.split(":")
	_flag = parts[0]
	if _flag == "" or _flag == "0" or ctx.traffic == null or ctx.graph == null:
		return false
	super(ctx)
	data = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	name = "Wedding"
	tag = STORY
	colour = ROSE
	dark = Color("#5a2438")
	hours = HOURS
	first_call = randf_range(FIRST_CALL.x, FIRST_CALL.y)
	call_cool = CALL_COOL
	run_hours = NOON
	arrive = NEAR
	play_limit = PLAY_LIMIT
	rescue_calls = RescueCalls.HOLD
	cards_hold = false
	log_on = true
	traffic = ctx.traffic
	graph = ctx.graph
	sfx = ctx.sfx
	bubbles = ctx.bubbles
	dialogue = ctx.dialogue
	clock = ctx.hour
	car = ctx.car
	vehicle = ctx.vehicle
	_place_car = ctx.place_car
	_bot = "bot" in parts
	_only = _flag if data["legs"].has(_flag) else ""
	_alone = _bot and _only != "" and "alone" in parts
	if ctx.police != null:
		ctx.police.lenient = func() -> bool: return phase == Phase.RUN
	return true


func joined(ctx: GameCtx) -> void:
	if ctx.car != null and ctx.car.has_signal("bumped"):
		ctx.car.bumped.connect(func(_c: Object, speed: float) -> void: on_bump(speed))
	if _flag != "on":
		get_tree().create_timer(1.5).timeout.connect(_ask_in)


## The test starts, once the game lets one in.
func _ask_in() -> void:
	if phase == Phase.IDLE and str(start_blocker.call()) == "":
		if _flag == "call":
			ring()
		else:
			start()
	else:
		get_tree().create_timer(1.0).timeout.connect(_ask_in)


# --- the questline and the call --------------------------------------------------------------------

func story_def() -> Dictionary:
	return {"id": STORY, "pl": _words("name")[0], "en": _words("name")[1], "who": [BEST_MAN, BEST_MAN],
			"hello": _words("hello"), "closed": ["", ""], "blurb": _words("blurb"), "at": _point(data["stops"][0]["car"]),
			"colour": colour, "hours": Vector2(-1.0, -1.0), "days": [], "call": ring, "meet": meet, "busy": busy, "idle": idle}


func _call_card() -> Dictionary:
	return {"who": BEST_MAN, "about": _words("call")}


func _offer_card() -> Dictionary:
	return {"title": _words("offer_title"), "body": _words("offer_body"), "face": BEST_MAN}


func _quit_words() -> Array:
	return _words("quit")


func grounded() -> Array:
	return _words("grounded") if phase == Phase.RUN else []


func _words(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


## A no, or nobody there: a run cut short is given up with it (activity.gd `_declined` drops its mark).
func _refused(_timed_out: bool) -> void:
	_forget()


# --- the save --------------------------------------------------------------------------------------

## Where a run cut short goes on: a sound record of KEY, or {}.
func _saved() -> Dictionary:
	var r: Variant = wallet.keep.get(KEY) if wallet != null else null
	if not r is Dictionary or not r.get("stop") is int or not r.get("done") is bool or not r.get("ribbons") is Array:
		return {}
	var full: Array = r["ribbons"]
	if r["stop"] < 0 or r["stop"] >= stops().size() or full.size() != ribbons.size() \
			or full.any(func(x: Variant) -> bool: return not x is float or not is_finite(x)):
		return {}
	return r


func _save(done: bool) -> void:
	if wallet != null and _only == "":
		wallet.keep_set(KEY, {"stop": stop, "done": done, "ribbons": ribbons.duplicate()})


func _forget() -> void:
	if wallet != null and wallet.keep.has(KEY):
		wallet.keep_set(KEY, null)


# --- the run --------------------------------------------------------------------------------------

func stops() -> Array:
	return data["stops"]


func _begin() -> void:
	_under_way = true
	stop = 0
	leg = ""
	ribbons = [0.0, 0.0]
	last = {}
	_bump_t = 0.0
	_said_t = -INF
	_hush(true)
	var at := _saved() if _only == "" else {}
	if _only != "":
		at = {"stop": _before(_only), "done": true, "ribbons": [0.0, 0.0]}
	elif at.is_empty() and _index(_flag) >= 0 and intent == "":
		at = {"stop": _index(_flag), "done": false, "ribbons": [0.0, 0.0]}
	if at.is_empty():
		_drive_to()
		return
	stop = at["stop"]
	ribbons.assign(at["ribbons"])
	var pose := stand(stop)
	_place_car.call(pose.origin, pose.basis.get_euler().y)
	_log("on from %s%s" % [stops()[stop]["id"], "" if at["done"] else ", its picture first"])
	if at["done"]:
		_next()
	else:
		_arrived()


func _index(id: String) -> int:
	for i in stops().size():
		if stops()[i]["id"] == id:
			return i
	return -1


## The stop the leg `id` starts from.
func _before(id: String) -> int:
	for i in stops().size():
		if stops()[i]["by"] == id:
			return i - 1
	return 0


## Where the player's car stands at stop `i`: its own place, the start of the leg that leaves from it, or behind
## the parked leader when none does.
func stand(i: int) -> Transform3D:
	var row: Dictionary = stops()[i]
	var pose: Transform3D
	if row.has("car"):
		var p := _point(row["car"])
		pose = Transform3D(Basis(Vector3.UP, deg_to_rad(row["yaw"])), Vector3(p.x, 0.0, p.y))
	else:
		var on: String = stops()[i + 1]["by"] if i + 1 < stops().size() else ""
		var c := Convoy.new()
		c.setup(graph, traffic)
		if not c.lay(data["legs"][on if on != "" else row["by"]]):
			push_error("wedding: no leg to %s on this map" % row["id"])
		pose = c.grid() if on != "" else c.parked_behind()
	pose.origin.y = _ground(Vector2(pose.origin.x, pose.origin.z))
	return pose


## Off to `stop`.
func _drive_to() -> void:
	var row: Dictionary = stops()[stop]
	_hold = 0.0
	_tick_t = 0.0
	_stage_t = 0.0
	_chat_t = 2.5 if stop > 0 else INF
	_route = PackedVector2Array()
	if data["legs"].has(row["by"]):
		_start_leg(row["by"])
		return
	stage = Stage.DRIVE
	if stop > 0:
		for p: Array in row["way"]:
			_route.append(_point(p))
	if row["end"] == "rope":
		_gather(stops()[stop + 1]["by"])
	else:
		_set_cast()
	var at := stand(stop).origin
	set_target(Vector2(at.x, at.z), stop == 0)
	if stop == 0:
		var go := _words("go")
		hud.toast(str(go[0]), str(go[1]))
	_log("to %s" % row["id"])


## The convoy on its grid behind the neighbours' rope, before the player can see it.
func _gather(on: String) -> void:
	leg = on
	convoy = Convoy.new()
	convoy.setup(graph, traffic)
	convoy.said = _on_said
	if not convoy.lay(data["legs"][on]) or not convoy.start(run_serial, true):
		_log("no room for the convoy on Podwale")
	_set_cast()


## A leg of the convoy: the gathered one drives off, a parked one drives on, else a new one round the player.
func _start_leg(on: String) -> void:
	leg = on
	stage = Stage.CONVOY
	var way: Dictionary = data["legs"][on]
	var v: Array = vehicle.call()
	if convoy != null and convoy.state == Convoy.State.GATHERED:
		convoy.go()
	elif convoy == null or not convoy.onward(way, Vector2(v[0].x, v[0].z)):
		if convoy != null:
			convoy.end()
		convoy = Convoy.new()
		convoy.setup(graph, traffic)
		convoy.said = _on_said
		if not convoy.lay(way):
			push_error("wedding: no leg %s on this map" % on)
			finish("failed")
			return
		if not _alone and not convoy.start(run_serial):
			_log("no cars for the convoy: the couple drive alone")
	if _bot:
		_start_bot()
	_set_cast()
	set_target(Vector2(convoy.stop_at.x, convoy.stop_at.z), false, Vector3.INF, NEAR)
	_honk_t = HONK.x
	_log("%s, %.0f m%s" % [on, convoy.length, " without the convoy" if _alone else ""])


func _run_tick(dt: float) -> void:
	_bump_t = maxf(0.0, _bump_t - dt)
	_stage_t += dt
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	if convoy != null and convoy.leads():
		var fwd := -car.global_basis.z
		convoy.tick(dt, at, Vector2(fwd.x, fwd.z).normalized())
		_horns(dt, at)
		_tie_balloons()
	_figures(dt, at, v)
	match stage:
		Stage.DRIVE:
			_drive_tick(dt, v)
		Stage.CONVOY:
			_convoy_tick(dt, v)
		Stage.PHOTO:
			_photo_tick()
		Stage.GATE:
			_gate_t += dt
			if hoots >= HOOTS and _stage_t >= ROPE_FALLS:
				_stop_done()


func _drive_tick(dt: float, v: Array) -> void:
	var at: Vector3 = v[0]
	var d := Vector2(at.x - _target.x, at.z - _target.z).length()
	_chat(dt)
	if not bool(v[2]) and d < arrive and float(v[1]) < ARRIVE_KMH:
		_hold += dt
		if _hold >= HOLD:
			_arrived()
			return
	else:
		_hold = 0.0
	_tick_t -= dt
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	if not _route.is_empty():
		publish_route(_route, ROSE, STORY, PackedInt32Array(), target_position())
	_status(d, _words("hint_" + stops()[stop]["id"]), 0.0)


func _status(d: float, hint: Array, progress: float) -> void:
	var title := _words("title" if stage == Stage.CONVOY else "offer_title")
	status(Lang.pick(str(title[0]), str(title[1])), "", "%d m" % roundi(d), hint, progress, ROSE,
			"%d/%d" % [stop + 1, stops().size()] if _only == "" else "")


func _convoy_tick(dt: float, v: Array) -> void:
	_chat(dt)
	_tick_t -= dt
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	var at: Vector3 = v[0]
	var d := at.distance_to(convoy.stop_at)
	var slow := absf(float(v[3])) < PARKED_V and not bool(v[2])
	# While Krzychu waits the arrow leads to him; he stands, so the place is set once.
	var waits := convoy.leads() and convoy.state == Convoy.State.WAITING and convoy.lead.v < PARKED_V
	var to := convoy.lead.pos if waits else convoy.stop_at
	if Vector2(_target.x - to.x, _target.z - to.z).length() > NEAR:
		set_target(Vector2(to.x, to.z), false, Vector3.INF, NEAR)
	if not convoy.leads():
		# No convoy (`alone`, no free cars, a lost leader): the couple's own car gets there.
		hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
		_status(d, _words("hint_alone"), 0.0)
		if d < PARKED_NEAR and (slow or _alone):
			_leg_over()
		return
	hud.set_quest_dots(PackedVector2Array([Vector2(convoy.lead.pos.x, convoy.lead.pos.z)]), PackedColorArray([Color.WHITE]))
	_status(d, _words("hint"), convoy.ribbon)
	if convoy.state == Convoy.State.THERE and absf(convoy.gap) < PARKED_NEAR and slow:
		_leg_over()


func _leg_over() -> void:
	print("wedding: %s over in %.1f s, ribbon %.2f, %d reseats, %d hops" % [leg, _stage_t, convoy.ribbon, convoy.reseats, convoy.hops])
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_drop_bot()
	if _only != "":
		hud.cue("checkpoint")
		finish()
		return
	ribbons[data["legs"].keys().find(leg)] = convoy.ribbon
	_arrived()


## The player stands at `stop`: the picture, or the rope.
func _arrived() -> void:
	_save(false)
	clear_target()
	hide_status()
	hud.clear_minimap_route(STORY)
	_stage_t = 0.0
	hud.cue("checkpoint")
	_log("at %s" % stops()[stop]["id"])
	if stops()[stop]["end"] == "rope":
		_open_gate()
	else:
		_open_photo()


func _stop_done() -> void:
	if stop == stops().size() - 1:
		_album()
		return
	_save(true)
	_next()


func _next() -> void:
	stop += 1
	_drive_to()


# --- the picture ----------------------------------------------------------------------------------

func _open_photo() -> void:
	stage = Stage.PHOTO
	_clicked = false
	_view = _share(float(stops()[stop]["view"]))
	_set_cast()
	if _cast != null:
		_cast.play(Cast.Clip.ACT)
	_couple_say("photo_" + stops()[stop]["id"], 3.0)


## The view `m` metres tall as a share of the player's own, for `close_shot`; never further out.
func _share(m: float) -> float:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	return clampf(m / cam.size, 0.05, 1.0) if cam != null and cam.size > 0.0 else 1.0


## The view turns to the picture's side and, as the couple walk back, to where it was; at the rope it turns up
## the street.
func turn_view(yaw: float) -> float:
	if phase == Phase.RUN and stage == Stage.GATE and _cast != null:
		var way := -Vector2(_cast.spec["along"][0], _cast.spec["along"][1])
		return rad_to_deg(lerp_angle(deg_to_rad(_yaw), atan2(-way.x, -way.y), smoothstep(0.0, TURN, _gate_t)))
	if phase != Phase.RUN or stage != Stage.PHOTO:
		_yaw = yaw
		return yaw
	var share := smoothstep(0.0, TURN, _stage_t) * (1.0 - smoothstep(_picture_time() - TURN, _picture_time(), _stage_t))
	return rad_to_deg(lerp_angle(deg_to_rad(_yaw), deg_to_rad(float(stops()[stop]["look"])), share))


func _picture_time() -> float:
	return _walk_t * 2.0 + POSED


func _photo_tick() -> void:
	if not _clicked and _stage_t >= _walk_t + CLICK:
		_clicked = true
		if sfx != null:
			sfx.play("phone_shutter", 8.0)
		var l := DialogueTable.words(WORDS, "taken")
		hud.toast(str(l[0]) % [photo_number(stop), photo_count()], str(l[1]) % [photo_number(stop), photo_count()])
	if _stage_t >= _picture_time():
		_stop_done()


func photo_count() -> int:
	return stops().filter(func(s: Dictionary) -> bool: return s["end"] == "photo").size()


func photo_number(i: int) -> int:
	return stops().slice(0, i + 1).filter(func(s: Dictionary) -> bool: return s["end"] == "photo").size()


## The car stands still while the couple are out of it, and at the rope.
func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN or not stage in [Stage.PHOTO, Stage.GATE]:
		return
	c.target_dir = Vector3.ZERO
	c.steer = 0.0
	c.throttle = 0.0
	c.nitro_on = false
	c.braking = true
	c.parked = true  # a held brake at a standstill reverses (car.gd)


func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN or _cast == null or not stage in [Stage.PHOTO, Stage.GATE]:
		return super(focus)
	if stage == Stage.GATE:
		var mid := focus.lerp(_cast.middle, 0.6)
		return Vector4(mid.x, mid.y, mid.z, _view)
	return Vector4(_cast.middle.x, _cast.middle.y + float(stops()[stop]["raise"]), _cast.middle.z, _view)


# --- the figures ----------------------------------------------------------------------------------

func _figures(dt: float, at: Vector3, v: Array) -> void:
	for one: Cast in [_cast, _left]:
		if one != null and one.middle.distance_to(at) < CAST_NEAR:
			if stage in [Stage.DRIVE, Stage.CONVOY] and not bool(v[2]):
				one.dodge(at, Vector2(car.vel.x, car.vel.z))
			one.pose(minf(dt, 0.25))


## The figures of `stop`, standing there: the couple too when they wait for the car (the first stop). Those of
## the stop before stay (`_left`) while the car drives off.
func _set_cast() -> void:
	if _cast != null and _cast_of != stop:
		if _left != null:
			_left.queue_free()
		_left = _cast
		_cast = null
	elif _cast != null:
		_cast.queue_free()
		_cast = null
	_cast_of = stop
	var row: Dictionary = stops()[stop]
	var spec := _rope_scene() if row["end"] == "rope" else _photo_scene(row)
	if spec.is_empty():
		return
	_cast = Cast.new()
	_beacon.get_parent().add_child(_cast)
	_cast.setup(spec, map.ground_height)
	_cast.wake()


func _tie_balloons() -> void:
	if _balloons == null:
		_balloons = MeshInstance3D.new()
		_balloons.mesh = Props.balloons()
		_balloons.material_override = Models.material()
		_balloons.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_balloons.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_beacon.get_parent().add_child(_balloons)
	var d := convoy.lead
	_balloons.visible = d.visible
	# They lean back with the speed.
	_balloons.global_transform = Transform3D(Basis(Vector3.UP, d.yaw) * Basis(Vector3.RIGHT, minf(d.v * 0.035, 0.6)), d.pos + Vector3.UP * 0.6)


func _drop_cast() -> void:
	if _balloons != null:
		_balloons.queue_free()
		_balloons = null
	for one: Cast in [_cast, _left]:
		if one != null:
			one.queue_free()
	_cast = null
	_left = null


## A photo stop as a scene of scene_cast.gd: `along` is the picture's right, across is towards the camera. Who comes
## out of a car walks from where it stands now, so a stop's scene is set again when the player is there.
func _photo_scene(row: Dictionary) -> Dictionary:
	var yaw := deg_to_rad(float(row["look"]))
	var right := Vector2(cos(yaw), -sin(yaw))
	var front := Vector2(sin(yaw), cos(yaw))
	var at := _point(row["couple"])
	var feet := float(row.get("feet", 0.0))
	var there := stage == Stage.PHOTO
	var cars := {}
	if there:
		var p: Vector3 = car.global_position
		cars["car"] = Vector2(p.x, p.z) - at
		cars["lead"] = Vector2(convoy.lead.pos.x, convoy.lead.pos.z) - at if convoy != null and convoy.leads() else cars["car"]
		_walk_t = WALK_T.x if row["waiting"] else clampf((cars["car"] as Vector2).length() / WALK, WALK_T.x, WALK_T.y)
	var cast: Array = []
	for one: Dictionary in data["party"]:
		var m := one.merged(row.get("spots", {}).get(one["who"], {}), true)
		if m["who"] in row.get("away", []):
			continue
		var inside: bool = m["from"] == "car" and not row["waiting"]
		if not there and (inside or (m["from"] == "lead" and not row["waiting"])):
			continue
		var home := Vector2(m["at"][0], m["at"][1])
		var member := {"id": m["who"], "loop": [[0.0, home.x, home.y, m["turn"], "stand", feet]],
				"escape": [[home.x - 2.5, home.y - 2.0], [home.x + 2.5, home.y - 2.0]]}
		for key: String in ["thing", "paint", "trousers", "size"]:
			if m.has(key):
				member[key] = m[key]
		if there:
			var door := home
			if m["from"] != "place":
				var d: Vector2 = cars[m["from"]]
				door = Vector2(d.dot(right), d.dot(front))
			member["act"] = _posing(m, home, door, feet, m["from"] != "place" and not row["waiting"])
		cast.append(member)
	return {"id": "wedding_" + str(row["id"]), "at": row["couple"], "along": [right.x, right.y], "radius": 22.0, "look": [0, 0, 1],
			"things": "wedding", "loop": 6.0, "act": _picture_time(), "cast": cast}


## One member's part in the picture, as the keys of a clip: out of the car (`out`), the pose, the couple back into
## it. Aunt Bożenka walks into every picture a moment before the click.
func _posing(m: Dictionary, home: Vector2, door: Vector2, feet: float, out: bool) -> Array:
	var click := _walk_t + CLICK
	var pose: String = m.get("pose", "stand")
	var turn: float = m["turn"]
	var turn_in: float = m.get("turn_in", turn)
	var keys: Array = []
	if out:
		keys.append([0.0, door.x, door.y, _facing(home - door), "walk", 0.0])
	else:
		keys.append([0.0, home.x, home.y, turn, "stand", feet])
	if m.has("crash"):
		var into := Vector2(m["crash"][0], m["crash"][1])
		keys.append([click - 1.3, home.x, home.y, _facing(into - home), "walk", feet])
		keys.append([click - 0.35, into.x, into.y, 0.0, "up", feet])
		keys.append([click + 1.2, into.x, into.y, 0.0, "up", feet])
		return keys
	keys.append([_walk_t, home.x, home.y, turn, "stand", feet])
	keys.append([click - 0.5, home.x, home.y, turn_in, pose, feet])
	keys.append([click + 0.7, home.x, home.y, turn_in, pose, feet])
	if m["from"] != "place":
		keys.append([_walk_t + POSED, home.x, home.y, _facing(door - home), "walk", feet])
		keys.append([_walk_t * 2.0 + POSED - 0.05, door.x, door.y, _facing(door - home), "gone", 0.0])
	return keys


static func _facing(way: Vector2) -> float:
	return rad_to_deg(atan2(way.x, way.y))


# --- the brama ------------------------------------------------------------------------------------

## The neighbours over the street ahead of the leader's car: the rope between two of them, the table beside.
func _rope_scene() -> Dictionary:
	var spot := convoy.ahead(Convoy.SPACING + ROPE_AHEAD) if convoy != null else []
	if spot.is_empty():
		return {}
	var at: Vector2 = spot[0]
	var way: Vector2 = -(spot[1] as Vector2)
	var cast: Array = [
		{"id": "rope", "thing": "rope", "loop": [[0, 0, 0, 90, "", 1.25], [2, 0, 0, 90, "", 1.35]], "act": [[0, 0, 0, 90, "", 1.3], [0.5, 0, 0, 90, "", 0.1], [1.6, 0, 0, 90, "", 0.06]],
				"after": [[0, 0, 0, 90, "", 0.06]]},
		{"id": "sweets", "thing": "sweets", "loop": [[0, 0.9, 4.6, 90, "", 0]]},
	]
	for m: Array in [["neighbour1", "#e0b040", -3.5, 0.0], ["neighbour2", "#3f6fa8", 3.5, 0.0], ["neighbour3", "#c8503c", 3.9, 1.8], ["neighbour4", "#6a8f5a", -4.0, 1.3]]:
		cast.append({"id": m[0], "paint": m[1], "trousers": 0.3, "escape": [[m[3] - 1.0, m[2] * 1.3]],
				"loop": [[0, m[3], m[2], 90, "stand"]], "act": [[0, m[3], m[2], 90, "stand"], [0.4, m[3], m[2], 90, "up"], [1.6, m[3], m[2] * 1.15, 90, "up"]],
				"after": [[0, m[3], m[2] * 1.15, 90, "up"], [2, m[3], m[2] * 1.15, 90, "stand"]]})
	return {"id": "wedding_brama", "at": [at.x, at.y], "along": [way.x, way.y], "radius": 8.0, "look": [0, 0, 1], "things": "brama",
			"loop": 4.0, "act": ROPE_FALLS, "cast": cast}


func _open_gate() -> void:
	stage = Stage.GATE
	hoots = 0
	_gate_t = 0.0
	_view = _share(GATE_VIEW)
	if convoy == null:
		_gather(stops()[stop + 1]["by"])
	if _cast == null:
		_stop_done()
		return
	_neighbour_say("rope")
	_gate_card()


func _gate_card() -> void:
	var body := _words("rope_body")
	var hoot := _words("rope_hoot")
	var sweets := _words("rope_sweets")
	show_side_card(_words("rope_title"), body, PackedStringArray(["%s %d/%d|%s %d/%d" % [hoot[0], hoots, HOOTS, hoot[1], hoots, HOOTS],
			"%s|%s" % sweets]))


## The player's horn (main.gd `_honk`), a key or the pad: at the rope it counts as the card's button does.
func honk(_at: Vector3) -> void:
	if phase == Phase.RUN and stage == Stage.GATE and hoots < HOOTS:
		close_card()
		_hoot()


func _hoot() -> void:
	hoots += 1
	if _cast != null:
		_cast.hop()
	if hoots < HOOTS:
		_gate_card()
	else:
		_drop_rope("rope_down")


func _drop_rope(line: String) -> void:
	hoots = HOOTS
	_stage_t = 0.0
	if _cast != null:
		_cast.play(Cast.Clip.ACT)
	if sfx != null and _cast != null:
		sfx.play_at("crowd_cheer", _cast.middle)
	_neighbour_say(line)


func _neighbour_say(key: String) -> void:
	if bubbles == null or _cast == null:
		return
	var l := _words(key)
	var who := _words("neighbours")
	var at := _cast.middle
	bubbles.say(func() -> Vector3: return at, Lang.pick(str(who[0]), str(who[1])), str(l[0]), str(l[1]), 3.0, ROSE, 3.0)


# --- the end --------------------------------------------------------------------------------------

## [złoty, respect] for a drive with these ribbons.
func pay() -> Array:
	var p: Dictionary = data["pay"]
	var zl := float(p["base"])
	for r in ribbons:
		zl += float(p["ribbon"]) * clampf(r, 0.0, 1.0)
	return [roundi(zl), int(p["respect"])]


func _album() -> void:
	stage = Stage.DONE
	var paid := pay()
	result = Result.GOLD if ribbons.min() >= GOLD_RIBBON else Result.SILVER
	if wallet != null:
		# The save's record goes with the pay in one write: a closed app can neither pay twice nor lose it.
		wallet.hold_save()
		wallet.keep_unset(KEY)
		pay_and_bank(paid[0], paid[1], STORY)
		wallet.release_save()
	last = {"pay": paid[0], "respect": paid[1], "ribbons": ribbons.duplicate(), "time": _run_t}
	var body := _words("album_gold" if result == Result.GOLD else "album_silver")
	var line := _words("album_pay")
	var full := roundi(100.0 * (ribbons[0] + ribbons[1]) * 0.5)
	show_card(_words("album_title"), ["%s\n%s" % [body[0], str(line[0]) % [full, paid[0], paid[1]]], "%s\n%s" % [body[1], str(line[1]) % [full, paid[0], paid[1]]]],
			PackedStringArray(["%s|%s" % _words("album_ok")]))
	_log("done: %d zł, ribbons %s, %.0f s" % [paid[0], ribbons, _run_t])


## Paid already: the album is not given up.
func _can_abort() -> bool:
	return stage != Stage.DONE


func _card_pressed(index: int) -> void:
	match stage:
		Stage.GATE:
			if hoots >= HOOTS:
				return
			if index == 0:
				if sfx != null:
					sfx.horn_player()
				_hoot()
			else:
				_drop_rope("rope_sweet")
		Stage.DONE:
			finish()


## The street's own weddings stay away while ours is on (`target_source` keeps the driving ones off).
func _hush(on: bool) -> void:
	if is_inside_tree():
		get_tree().call_group("place_scenes", "hold", OTHER_WEDDING, on)


## However it ends: the cars are the town's, the traffic what the settings say, nothing to go on from.
func _ended() -> void:
	if not _under_way:
		return
	_under_way = false
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	hud.clear_minimap_route(STORY)
	_hush(false)
	_drop_cast()
	_drop_bot()
	if convoy != null:
		convoy.end()
	convoy = null
	_route = PackedVector2Array()
	stage = Stage.DRIVE
	if _only == "":
		_forget()


# --- the talk -------------------------------------------------------------------------------------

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
		bubbles.say(func() -> Vector3: return d.pos, BEST_MAN, str(l[0]), str(l[1]), 3.0, ROSE, 3.0)


## A word from the back seat a little into each drive.
func _chat(dt: float) -> void:
	_chat_t -= dt
	if _chat_t <= 0.0:
		_chat_t = INF
		_couple_say("to_" + stops()[stop]["id"], 4.5)


func _couple_say(what: String, seconds: float) -> void:
	if dialogue != null and _only == "":
		dialogue.say(car, _words("couple")[0], TALK, what, seconds, colour, 2.4, true)


func on_bump(speed: float) -> void:
	if phase != Phase.RUN or not stage in [Stage.DRIVE, Stage.CONVOY] or stop == 0 or speed < BUMP or _bump_t > 0.0:
		return
	_bump_t = BUMP_GAP
	_couple_say("bump", 3.0)


func _horns(dt: float, at: Vector3) -> void:
	_honk_t -= dt
	if _honk_t > 0.0 or sfx == null or stage in [Stage.PHOTO, Stage.DONE]:
		return
	_honk_t = randf_range(HONK.x, HONK.y)
	var cars: Array = [convoy.lead] + convoy.guests
	var d: Traffic.Driver = cars[randi() % cars.size()]
	if d.active and d.pos.distance_to(at) < HEAR:
		sfx.try_traffic_horn(d.pos, randf() < 0.5, randf_range(-6.0, -3.0), Sfx.HornReason.WEDDING)


## On a leg the stop is where the leader parks, and he shows it: no braking for the player on the way.
func stop_spot() -> Vector3:
	return _target if stage == Stage.DRIVE else Vector3.INF


func stop_reach() -> float:
	return NEAR


## A drive in company: the camera does not turn to the stops, and the street's own scenes and weddings wait.
func target_source() -> String:
	return "race"


static func _point(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


# --- the test driver -------------------------------------------------------------------------------

func _start_bot() -> void:
	if _alone:
		_most = traffic.density_most
		traffic.density_most = minf(_most, Convoy.TRAFFIC_MOST)
	_ghost = convoy.test_driver(BOT_PACE)


func _drop_bot() -> void:
	if _ghost == null:
		return
	if _alone:
		traffic.density_most = _most
	traffic.remove(_ghost)
	_ghost = null
	if _mask >= 0:
		car.collision_mask = _mask
		_mask = -1


## `:bot`: on a leg the car goes where its driver is, in the lanes along the drawn way.
func drive_player() -> bool:
	if not _bot or phase != Phase.RUN:
		return false
	if _ghost == null:
		if stage == Stage.DRIVE and not _route.is_empty():
			_bot_lanes(get_process_delta_time())
			return true
		return stage != Stage.DRIVE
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


func _bot_lanes(dt: float) -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	while _route.size() > 1 and p.distance_to(_route[0]) < 1.0:
		_route.remove_at(0)
	var way := _route[0] - p
	var still := way.length() < 1.0
	var to := p if still else p + way.normalized() * minf(BOT_LANES * dt, way.length())
	car.global_position = Vector3(to.x, _ground(to), to.y)
	if not still:
		car.rotation.y = atan2(-way.x, -way.y)
	car.vel = Vector3.ZERO
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()
