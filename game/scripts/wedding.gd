extends "res://scripts/activity.gd"
## Foto Wesele, the wedding photographer's quest (F 2026-12-23; docs/design/wedding-quest.md), a side questline
## (story `wedding`). Krzychu, the best man, calls: their photographer drove to the wrong village. The player takes
## Kinga and Igor from the Column through the Old Town's lanes to the Rynek, out to Podwale where the convoy waits
## behind the neighbours' rope (the brama), and drives with it to Karowa and onto Most Świętokrzyski.
##
## The run is a row of stops (data/wedding.json `stops`), each reached one way (`by`: the road, a lane of the Old
## Town, a leg of the convoy) and closed one way (`end`: a photo, the rope). The convoy is wedding_convoy.gd, the
## figures at a stop are one scene_cast.gd a stop.
##
## A photo stop (`Shoot`): the couple walk to their place, the HUD gives way to the viewfinder (wedding_finder.gd),
## and one tap takes the screen as it is (fotka.gd `snap`). What the picture is worth depends only on the second of
## the couple's round (wedding_shoot.gd). Up to SHOTS a stop, the best goes in the album; nobody has to tap, for
## the couple then take one themselves. The album's files are user://photos/wedding/STOP.jpg.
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
const Shot := preload("res://scripts/wedding_shoot.gd")
const Finder := preload("res://scripts/wedding_finder.gd")
const Fotka := preload("res://scripts/fotka.gd")

const DATA := "res://data/wedding.json"
const WORDS := "wedding_quest"
const TALK := "wedding_couple"
const STORY := "wedding"
## The save's key: {"stop": the last one reached, "done": its picture is taken, "ribbons": [leg 1, leg 2],
## "shots": {stop id: wedding_shoot.gd Verdict of its picture}}.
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
## The album's pictures (none are written in a run that saves nothing).
const ALBUM_DIR := "user://photos/wedding"
## Pictures a stop; nobody taps for SELFIE s: the couple take one themselves; one is taken and nobody taps for IDLE s:
## on we go. A print stays up this long (s), an outtake longer, for its joke.
const SHOTS := 3
const SELFIE := 10.0
const IDLE := 7.0
const PRINT_T := 1.5
const OUTTAKE_T := 2.4
## The test driver taps this far into the moment (s).
const BOT_TAP := 0.4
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
## The back seat talks this soon into a drive, then this often on a leg of the convoy (s).
const CHAT_IN := 2.5
const CHAT_GAP := 45.0
## Both ribbons this full: the questline's gold.
const GOLD_RIBBON := 0.9
## The bot's pace: an average player's on the road (the race bench's test driver), m/s in the lanes.
const BOT_PACE := 1.8
const BOT_LANES := 9.0

enum Stage { DRIVE, CONVOY, PHOTO, GATE, DONE }
## A photo stop: the walk from the car, the viewfinder, a print on the screen, the walk back.
enum Shoot { WALK, LIVE, PRINT, LEAVE }

var stage := Stage.DRIVE
var data := {}
## The stop the player drives to, or stands at.
var stop := 0
## How full each leg's ribbon got.
var ribbons: Array[float] = [0.0, 0.0]
var hoots := 0
var shoot := Shoot.WALK
## The pictures of this stop, [verdict, Texture2D or null, its Image or null] each, and the album: stop id -> the verdict of its picture.
var taken: Array[Array] = []
var album := {}
## Where they are kept (a check has its own).
var album_dir := ALBUM_DIR
var finder: Finder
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
var _car_view: Callable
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
var _shoot_t := 0.0
var _called := false
## The album's pictures of this session, by stop id; the rest are read from their files.
var _pictures := {}
var _covers: Finder.Album
var _hud_was := true
var _files := true
var _tick_t := 0.0
var _honk_t := 0.0
var _said_t := -INF
var _bump_t := 0.0
var _chat_t := INF
## Lines of the back seat still to come on this drive: tags of TALK.
var _chats: Array[String] = []
## "group/tag" -> which of its lines was said last (`_pick`).
var _turns := {}
## The second of the couple's round at the last look (`_mishap_tick`).
var _round := 0.0
var _weather: Node
var _route := PackedVector2Array()
var _under_way := false
var _ghost: Traffic.Driver
var _mask := -1
var _most := INF
var _density := 1.0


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
	early_call = true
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
	_weather = ctx.weather
	clock = ctx.hour
	car = ctx.car
	vehicle = ctx.vehicle
	_place_car = ctx.place_car
	_car_view = ctx.car_view
	_files = not ctx.flags.no_save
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


## Taking off puts the call or the offer off: a yes in the air would start a drive with no car.
func _process(dt: float) -> void:
	if phase in [Phase.RING, Phase.OFFER] and bool(vehicle.call()[2]):
		if phase == Phase.RING:
			set_aside()
		else:
			withdraw()
	super(dt)


func _words(key: String) -> Array:
	return DialogueTable.words(WORDS, key)


## One of the lines `group` has for `key`, [Polish, English, notes]: each in its turn, from a random one on.
func _pick(group: String, key: String) -> Array:
	var all := DialogueTable.all_words(group, key)
	var id := group + "/" + key
	_turns[id] = (int(_turns.get(id, randi() % all.size())) + 1) % all.size()
	return all[_turns[id]]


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
	if not r.get("shots", {}) is Dictionary or r["stop"] < 0 or r["stop"] >= stops().size() or full.size() != ribbons.size() \
			or full.any(func(x: Variant) -> bool: return not x is float or not is_finite(x)):
		return {}
	if r["done"] and r["stop"] == stops().size() - 1:  # the last picture ends the run: nothing to go on to
		return {}
	return r


func _save(done: bool) -> void:
	if wallet != null and _only == "":
		wallet.keep_set(KEY, {"stop": stop, "done": done, "ribbons": ribbons.duplicate(), "shots": album.duplicate()})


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
	album = {}
	_pictures = {}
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
	_take_up(at.get("shots", {}))
	var pose := stand(stop)
	_place_car.call(pose.origin, pose.basis.get_euler().y)
	_log("on from %s%s" % [stops()[stop]["id"], "" if at["done"] else ", its picture first"])
	if at["done"]:
		_next()
	else:
		_arrived()


## The verdicts of a saved run, only sound ones of stops that have a picture.
func _take_up(saved: Dictionary) -> void:
	for s: Dictionary in stops():
		var v: Variant = saved.get(s["id"])
		if s["end"] == "photo" and v is int and v >= Shot.Verdict.OUTTAKE and v <= Shot.Verdict.FRAME:
			album[s["id"]] = v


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
	_chats.clear()
	if stop > 0:
		_chats.append("rain" if stop == 1 and _weather != null and _weather.raining() else "to_" + str(row["id"]))
	_chat_t = CHAT_IN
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
	for i in DialogueTable.all_words(TALK, "on_" + on).size():
		_chats.append("on_" + on)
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
			_photo_tick(dt)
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
	# `gap` goes by the road too, and the other carriageway can be as far from the end as the leader is.
	var beside := Vector2(at.x - convoy.lead.pos.x, at.z - convoy.lead.pos.z).length() < PARKED_NEAR
	if convoy.state == Convoy.State.THERE and beside and absf(convoy.gap) < PARKED_NEAR and slow:
		_leg_over()


func _leg_over() -> void:
	print("wedding: %s over in %.1f s, ribbon %.2f, %d reseats, %d hops" % [leg, _stage_t, convoy.ribbon, convoy.reseats, convoy.hops])
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())
	_drop_bot()
	if _only != "":
		hud.cue("checkpoint")
		result = Result.NONE  # one leg is no wedding: the questline stays open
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
		_open_album()
		return
	_save(true)
	_next()


func _next() -> void:
	stop += 1
	_drive_to()


# --- the picture ----------------------------------------------------------------------------------

func _open_photo() -> void:
	stage = Stage.PHOTO
	shoot = Shoot.WALK
	taken = []
	_view = _share(float(stops()[stop]["view"]))
	_set_cast()
	if _cast != null:
		_cast.play(Cast.Clip.ACT)
	_hud_was = hud.visible
	# The HUD hears no finger go up while it is hidden (activity.gd `play_scenes`).
	hud.release_all()
	hud.visible = false
	finder = Finder.new()
	finder.tapped.connect(tap)
	finder.next_pressed.connect(move_on)
	finder.paused.connect(func(on: bool) -> void:
		finder.visible = not on
		hud.visible = on)
	add_child(finder)
	_finder_say("photo_" + str(stops()[stop]["id"]))


## A line of the couple and their guests in the viewfinder, with the face of whose it is.
func _finder_say(key: String) -> void:
	var l := _pick(TALK, key)
	finder.say(_said(l), str((l[2] as Dictionary).get("who", "")))


func _said(l: Array) -> String:
	return Lang.pick(str(l[0]), str(l[1]))


## The view `m` metres tall as a share of the player's own, for `close_shot`; never further out.
func _share(m: float) -> float:
	return clampf(m / float(_car_view.call()), 0.05, 1.0) if _car_view.is_valid() else 1.0


## How much of the view is the picture's, 0 to 1: it turns there as the couple walk to their place and back again.
func _turned() -> float:
	return 1.0 - smoothstep(0.0, TURN, _shoot_t) if shoot == Shoot.LEAVE else smoothstep(0.0, TURN, _stage_t)


## The view turns to the picture's side and, as the couple walk back, to where it was; at the rope it turns up
## the street.
func turn_view(yaw: float, from_above := false) -> float:
	if phase == Phase.RUN and stage == Stage.GATE and _cast != null and not from_above:
		var way := -Vector2(_cast.spec["along"][0], _cast.spec["along"][1])
		return rad_to_deg(lerp_angle(deg_to_rad(_yaw), atan2(-way.x, -way.y), smoothstep(0.0, TURN, _gate_t)))
	if phase != Phase.RUN or stage != Stage.PHOTO:
		_yaw = yaw
		return yaw
	return rad_to_deg(lerp_angle(deg_to_rad(_yaw), deg_to_rad(float(stops()[stop]["look"])), _turned()))


## A picture has its own angle over the ground, whichever the player drives with: its background depends on it.
func tilt() -> Vector3:
	if phase != Phase.RUN or stage != Stage.PHOTO:
		return Vector3.ZERO
	return Vector3(float(stops()[stop]["pitch"]), _turned(), 1.0)


func _photo_tick(dt: float) -> void:
	_shoot_t += dt
	match shoot:
		Shoot.WALK:
			if _stage_t >= _walk_t:
				if _cast != null:
					_cast.play(Cast.Clip.AFTER)
				_go_live()
				finder.say(_said(_words("tap")) if stop == 0 else "")
		Shoot.LIVE:
			_live_tick()
		Shoot.PRINT:
			var v: int = taken[-1][0]
			if _shoot_t >= (OUTTAKE_T if v == Shot.Verdict.OUTTAKE else PRINT_T):
				finder.keep_print(taken[-1][1], v)
				if taken.size() >= SHOTS:
					move_on()
				else:
					_go_live()
		Shoot.LEAVE:
			if _shoot_t >= maxf(_walk_t, TURN):
				_stop_done()


func _go_live() -> void:
	shoot = Shoot.LIVE
	_shoot_t = 0.0
	_called = false
	_round = _second()
	finder.live(true, SHOTS - taken.size(), not taken.is_empty())


## The second of the couple's round.
func _second() -> float:
	return fposmod(_cast.clock, Shot.ROUND) if _cast != null else 0.0


## What goes wrong in the round is heard (the stop's `sound`), and Aunt Bożenka has a word about it, which stays until
## the next shout. Not over the first stop's lesson: there she waits for the first picture.
func _mishap_tick() -> void:
	var was := _round
	_round = _second()
	var row: Dictionary = stops()[stop]
	if sfx != null and _cast != null and row.has("sound") and _passed(was, row["sound"][1]):
		sfx.play_at(row["sound"][0], _cast.middle)
	if stop == 0 and taken.is_empty():
		return
	if _passed(was, Shot.MISHAP.x):
		_finder_say("aunt_" + str(row["id"]))
	elif _passed(was, Shot.CALL):
		finder.say("")


## Second `u` of the round came since second `was`.
func _passed(was: float, u: float) -> bool:
	return (was < u and _round >= u) or (_round < was and (was < u or _round >= u))


## The viewfinder waits for a tap: the guests shout as the moment comes.
func _live_tick() -> void:
	var calls := _cast != null and Shot.calling(_cast.clock)
	if calls != _called:
		_called = calls
		finder.call_out(_said(_words("gorzko")) if calls else "")
		if calls and sfx != null:
			sfx.play_at("wedding_gorzko", _cast.middle)
	_mishap_tick()
	if _bot and not taken.is_empty():
		move_on()
	elif _bot and calls and fposmod(_cast.clock, Shot.ROUND) >= Shot.MOMENT.x + BOT_TAP:
		tap()
	elif taken.is_empty() and _shoot_t >= SELFIE:
		_take(Shot.Verdict.ALBUM, _words("selfie"))
	elif not taken.is_empty() and _shoot_t >= IDLE:
		move_on()


## The shutter: the button, a tap anywhere, M or the pad's A.
func tap() -> void:
	if phase != Phase.RUN or stage != Stage.PHOTO or shoot != Shoot.LIVE:
		return
	var v := Shot.verdict(_cast.clock if _cast != null else 0.0)
	_take(v, _pick(WORDS, "joke_" + str(stops()[stop]["id"]) if v == Shot.Verdict.OUTTAKE else "said_" + str(Shot.NAMES[v])))


## A picture of what is on the screen now. The figures stand still under the print.
func _take(v: int, joke: Array) -> void:
	shoot = Shoot.PRINT
	_shoot_t = 0.0
	var shot := [v, null, null]
	taken.append(shot)
	if sfx != null:
		sfx.play("phone_shutter", 8.0)
		if v != Shot.Verdict.ALBUM and _cast != null:
			sfx.play_at("wedding_cheer" if v == Shot.Verdict.FRAME else "wedding_laugh", _cast.middle)
	finder.live(false)
	finder.say("")
	finder.call_out("")
	_log("picture %d of %s: %s" % [taken.size(), stops()[stop]["id"], Shot.NAMES[v]])
	if DisplayServer.get_name() != "headless":
		finder.visible = false
		var on := finder
		await RenderingServer.frame_post_draw
		if not is_instance_valid(on) or on != finder:
			return
		var img := Fotka.snap(get_viewport(), finder.frame(), Finder.PRINT)
		if img != null:
			shot[1] = ImageTexture.create_from_image(img)
			shot[2] = img
		finder.visible = true
	finder.flash()
	finder.show_print(shot[1], v, _said(_words("v_" + Shot.NAMES[v])), _said(joke))


## Enough pictures: the best one (of two alike the later) goes in the album, the couple go back to the car.
func move_on() -> void:
	if phase != Phase.RUN or stage != Stage.PHOTO or taken.is_empty() or not shoot in [Shoot.LIVE, Shoot.PRINT]:
		return
	var best: Array = taken[0]
	for s in taken:
		if s[0] >= best[0]:
			best = s
	var id: String = stops()[stop]["id"]
	album[id] = best[0]
	_pictures[id] = best[1]
	if _files and best[2] != null:
		DirAccess.make_dir_recursive_absolute(album_dir)
		(best[2] as Image).save_jpg("%s/%s.jpg" % [album_dir, id], 0.9)
	shoot = Shoot.LEAVE
	_shoot_t = 0.0
	if _cast != null:
		_cast.play(Cast.Clip.LEAVE)
	_drop_finder()


func _drop_finder() -> void:
	if finder == null:
		return
	finder.queue_free()
	finder = null
	hud.visible = _hud_was


func primary() -> bool:
	if phase == Phase.RUN and stage == Stage.PHOTO:
		tap()
		return true
	return super()


func secondary() -> bool:
	if phase == Phase.RUN and stage == Stage.PHOTO:
		move_on()
		return true
	return super()


func photo_stops() -> Array:
	return stops().filter(func(s: Dictionary) -> bool: return s["end"] == "photo")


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


func shows(pos: Vector3) -> Vector3:
	return _cast.middle if phase == Phase.RUN and stage == Stage.PHOTO and _cast != null and shoot != Shoot.LEAVE else pos


func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN or _cast == null or not stage in [Stage.PHOTO, Stage.GATE] or (stage == Stage.PHOTO and shoot == Shoot.LEAVE):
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
			if one != _cast or stage != Stage.PHOTO or shoot != Shoot.PRINT:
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
	_cast.setup(spec, Shot.ground(row, map.ground_height) if row.has("couple") else map.ground_height)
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


## The stop's figures (wedding_shoot.gd). Who comes out of a car walks from where it stands now, so a stop's scene is
## set again when the player is there.
func _photo_scene(row: Dictionary) -> Dictionary:
	var cars := {}
	if stage == Stage.PHOTO:
		var p: Vector3 = car.global_position
		cars["car"] = Vector2(p.x, p.z)
		cars["lead"] = Vector2(convoy.lead.pos.x, convoy.lead.pos.z) if convoy != null and convoy.leads() else cars["car"]
		_walk_t = Shot.walk_time(row, (cars["car"] as Vector2).distance_to(_point(row["couple"])))
	return Shot.scene(row, data["party"], cars, _walk_t)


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
	if sfx != null:
		sfx.play_at("wedding_accordion", _cast.middle)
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
		sfx.play_at("wedding_cheer", _cast.middle)
	_neighbour_say(line)


func _neighbour_say(key: String) -> void:
	if bubbles == null or _cast == null:
		return
	var l := _words(key)
	var who := _words("neighbours")
	var at := _cast.middle
	bubbles.say(func() -> Vector3: return at, Lang.pick(str(who[0]), str(who[1])), str(l[0]), str(l[1]), 3.0, ROSE, 3.0)


# --- the end --------------------------------------------------------------------------------------

## [złoty, respect] for a drive with these ribbons and these pictures: an outtake costs nothing.
func pay() -> Array:
	var p: Dictionary = data["pay"]
	var zl := float(p["base"])
	for r in ribbons:
		zl += float(p["ribbon"]) * clampf(r, 0.0, 1.0)
	zl += float(p["framed"]) * album.values().count(Shot.Verdict.FRAME)
	return [roundi(zl), int(p["respect"])]


func _open_album() -> void:
	stage = Stage.DONE
	var paid := pay()
	result = Result.GOLD if ribbons.min() >= GOLD_RIBBON else Result.SILVER
	if wallet != null:
		# The save's record goes with the pay in one write: a closed app can neither pay twice nor lose it.
		wallet.hold_save()
		wallet.keep_unset(KEY)
		pay_and_bank(paid[0], paid[1], STORY)
		wallet.release_save()
	last = {"pay": paid[0], "respect": paid[1], "ribbons": ribbons.duplicate(), "shots": album.duplicate(), "time": _run_t}
	var spoilt := album.size() == photo_stops().size() and album.values().all(func(v: int) -> bool: return v == Shot.Verdict.OUTTAKE)
	var body := _words("album_aunt" if spoilt else ("album_gold" if result == Result.GOLD else "album_silver"))
	var line := _words("album_pay")
	var full := roundi(100.0 * (ribbons[0] + ribbons[1]) * 0.5)
	var pick := _words("album_cover")
	var text := [0, 1].map(func(i: int) -> String: return "%s\n%s\n%s" % [body[i], str(line[i]) % [full, paid[0], paid[1]], pick[i]])
	if sfx != null:
		sfx.play("wedding_accordion")
	show_card(_words("album_title"), text,
			PackedStringArray(["%s|%s" % _words("album_ok")]))
	_log("done: %d zł, ribbons %s, pictures %s, %.0f s" % [paid[0], ribbons, album, _run_t])


## The album's card has its pictures, also when it is put up again.
func _put_card() -> void:
	super()
	if stage != Stage.DONE:
		return
	var cover := _covers.cover if is_instance_valid(_covers) else _best()
	_covers = Finder.Album.new(photo_stops().map(func(s: Dictionary) -> Texture2D: return _picture(s["id"])), hud.pt)
	_covers.choose(cover)
	hud.set_card_art(_covers)


## The first of the album's best pictures: its cover until the player picks one.
func _best() -> int:
	var worth := photo_stops().map(func(s: Dictionary) -> int: return album.get(s["id"], -1))
	return worth.find(worth.max())


## The album's picture of a stop: this session's, else its file; null (an empty frame) when there is none.
func _picture(id: String) -> Texture2D:
	if _pictures.get(id) != null:
		return _pictures[id]
	var path := "%s/%s.jpg" % [album_dir, id]
	if not _files or not album.has(id) or not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	return ImageTexture.create_from_image(img) if img != null and not img.is_empty() else null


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
			var id: String = photo_stops()[_covers.cover]["id"] if is_instance_valid(_covers) else ""
			var l := _words("cover_" + Shot.NAMES[album.get(id, Shot.Verdict.ALBUM)])
			finish()
			hud.toast(str(l[0]), str(l[1]))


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
	_drop_finder()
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
	var l := _pick(WORDS, what)
	if what == &"gone_on":
		hud.toast(str(l[0]), str(l[1]))
	elif bubbles != null:
		var d := convoy.lead
		bubbles.say(func() -> Vector3: return d.pos, BEST_MAN, str(l[0]), str(l[1]), 3.0, ROSE, 3.0)


## A word from the back seat a little into each drive; a leg of the convoy is minutes long and has more of them.
func _chat(dt: float) -> void:
	_chat_t -= dt
	if _chat_t > 0.0 or _chats.is_empty():
		return
	_chat_t = CHAT_GAP
	_couple_say(_chats.pop_front(), 4.5)


## Kinga or Igor, whose the line is.
func _couple_say(what: String, seconds: float) -> void:
	if bubbles == null or _only != "":
		return
	var l := _pick(TALK, what)
	bubbles.say(car, str((l[2] as Dictionary).get("who", "Kinga")), str(l[0]), str(l[1]), seconds, colour, 2.4)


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
		_density = traffic.density
		traffic.density_most = minf(_most, Convoy.TRAFFIC_MOST)
	_ghost = convoy.test_driver(BOT_PACE)


func _drop_bot() -> void:
	if _ghost == null:
		return
	if _alone:
		traffic.density_most = _most
		traffic.density = _density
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
