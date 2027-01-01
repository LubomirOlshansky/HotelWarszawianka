extends "res://scripts/activity.gd"
## A guided tour, the activity kit's first activity (tech-debt TD-1's pilot). A guest phones (or
## is met in person), the player picks them up and drives them round a list of stops. At each
## stop a card says what happens there; the last one ends the tour with the pay, after a question
## when the tour has one. On the way each leg asks for one optional shot (a way of driving), and
## every hit costs a little.
##
## The tours are data, one file each (`load_data`):
##   - data/kino_tour.json: "Kino objazdowe" (docs/design/kino-tour.md; F's ask 2026-11-07).
##     Wiktor, a director friend, with the only 35 mm copy of his film; four cinemas from south
##     to north; a hit scratches one of the reel's five frames.
##   - data/dekalog_tour.json: "Dekalog na kółkach" (docs/design/dekalog-tour.md; F's ask
##     2026-11-07). Claire, a film student from Lyon; six places where the Dekalog was filmed,
##     ending on the Inflancka estate with her question; a hit costs her patience.
##   - data/night_tour.json: the rainy night drive (docs/plans/2026-12-26-night-tour.md; F's ask 2026-12-26).
##     Latarnik, a fan who believes the street lamps go out for him. DEV and --night-tour= only until F has driven it.
## Until the kit the first two were scripts of 479 and 541 lines, the second a near copy of the first.
##
## A leg's shot, by its `kind`: `long` (so long at 5-40 km/h without a hit), `static` (standing
## still), `reverse` (metres in reverse), `fast` (seconds over 60 km/h), `tunnel` (through the
## tunnel in the data), and two judged on arrival: `quiet` (no hit on the leg) and `in_time`
## (there within so many seconds).
##
## The night tour's stops have no card (`task`): the car rolls into the circle and the shot is done there, by its `kind`:
## `hush` (stand still in silence), `slow` (metres below a speed on the way to the stop's `out`), `laps` (times round the
## `round` centre along its `ring`). Driving away leaves the bonus and nothing else. A stop's `near` is the guest's line on
## arrival, `says` are lines at places on the way there, `quiet` a leg with no banter, `view` the camera's side, height and what it leans to (`look`),
## `talk` the lines before the last stop's card. A tour with a `mood` puts its night on when the guest gets in (mood.gd).
##
## Pay *guess*: base - a hit's price for each hit + a shot's bonus for each shot; the ✕ drops it.
## Cost: nothing per frame while idle but a timer; during the tour one beacon and a status line.

const Lang := preload("res://scripts/lang.gd")
const Mood := preload("res://scripts/mood.gd")
const Sfx := preload("res://scripts/sfx.gd")

enum Stage { TO_PICKUP, LEG, STOP, ASK, DONE, TASK, TALK }

## The car counts as stopped in the ring below this speed, after HOLD s there.
const ARRIVE_KMH := StopAssist.STOP_SPEED * 3.6
const HOLD := 1.0
const BUMP_FREE := 3.0       # m/s: a softer touch costs nothing
const BUMP_WAIT := 1.2       # s between two counted hits
## The last stop's talk: no small talk within this many metres of it, and the card comes after this many seconds at the latest.
const TALK_NEAR := 130.0
const TALK_LAST := 18.0
## How far the view leans from the car to a place's `look`, and how long the panel keeps a word about the pay (s).
const LEAN := 0.5
const NOTE_S := 4.0
## Every kind of shot a tour's data may ask for (the header says what each is).
const KINDS := ["long", "static", "reverse", "fast", "tunnel", "quiet", "in_time", "hush", "slow", "laps"]
## The shots that fill while driving; the others are judged on arrival.
const FILLING := ["long", "static", "reverse", "fast", "tunnel"]

## The shots of a stop with a `task`, done at the place.
const AT_PLACE := ["hush", "slow", "laps"]
## A task's place is left behind this far from it (m), unless the stop says `leave`.
const LEAVE := 45.0
const STILL_KMH := 2.0
const SLOW_KMH := 20.0
## The next point of a ring leads once the car is this near the one before (m).
const RING_NEXT := 14.0
## The view turns to a stop's side in this many seconds, and as calmly back.
const TURN_S := 2.5
const VIEW_MOST := 3.0

## The tour's data file, as read (`configure`).
var data: Dictionary = {}
var stops: Array = []
var shots: Dictionary = {}
var words: Dictionary = {}
var pay: Dictionary = {}

var stage := Stage.TO_PICKUP
## The next stop's index into `stops` while on a leg or at a stop.
var stop := 0
## Hits counted so far, never more than `bump_max`.
var bumps := 0
var bump_max := 0
var shots_done: Array[String] = []
## The answer picked at the last stop's question (-1: none, or the tour has no question).
var answer := -1
var _leg_t := 0.0
var _leg_hit := false
var _hold := 0.0
var _bump_wait := 0.0
var _banter := 20.0
var _banter_range := Vector2(16.0, 24.0)
var _shot_t := 0.0
var _last_pos := Vector3.INF
var _rng := RandomNumberGenerator.new()
var _result: Dictionary = {}
var mood: Mood
## The guest has been driven before: a tour with `again` pays and speaks its second way.
var _again := false
## The `says` of this leg that were said; how far round the ring (degrees, never under 0), the bearing at the last look
## and the ring's point that leads; how long the talk has run and how many of its lines were said.
var _said := {}
var _round := 0.0
var _bearing := INF
var _lead := 0
## The farthest the car has come along a slow stretch (m), from the stop to its `out`.
var _far := 0.0
var _talk_t := 0.0
var _talked := 0
## The camera: its yaw as last given, from where it turns, how far (0 to 1), and how long it has been let go (s).
var _yaw := 0.0
var _yaw_from := 0.0
var _turned := 0.0
var _let_go := TURN_S
var _car_view: Callable
## What the panel says instead of the place's name, and how long still (`_tell`).
var _note: Array = []
var _note_t := 0.0
var _place_car: Callable


## `Tour.new("dekalog")`, `Tour.new("kino")`: the tour main.gd joins (TD-4 b6). The id is its `tag`
## until `configure` sets the same one from the data file; it names the file and the flags `install`
## reads. A check that builds a tour by hand calls `configure` itself.
func _init(id := "") -> void:
	if id != "":
		tag = id


## The tour wires itself (TD-4 b6; main.gd joins each one with one line): off with its own flag at
## "0" (--dekalog=0, --kino-tour=0) or when its data can't be read. `autopilot` is on with the flag
## "auto" too, and the flag set at all calls at any hour. A tour marked `dev` has a button of its tag in Settings, DEV.
func install(ctx: GameCtx) -> bool:
	var own := _own_flags(ctx)
	var how: String = own[0]
	if how == "0":
		return false
	var d := load_data(tag)
	if d.is_empty():
		return false
	super(ctx)
	name = "%sTour" % tag.capitalize()
	configure(d)
	dialogue = ctx.dialogue
	car = ctx.car
	log_on = own[1]
	autopilot = ctx.flags.autopilot or how == "auto"
	force_hours = how != ""
	vehicle = ctx.vehicle
	clock = ctx.life_hour
	_car_view = ctx.car_view
	_place_car = ctx.place_car
	if d.has("mood"):
		mood = Mood.new()
		mood.setup(ctx)
		add_child(mood)
		car.towed.connect(abort)  # a tow ends the night, as giving up does
	return true


## The test starts, at the moment main.gd made them (a timer, a second in): =go and =auto put the
## car at the pickup and start the tour, =call (or the bare flag) rings.
func joined(ctx: GameCtx) -> void:
	var how: String = _own_flags(ctx)[0]
	if how in ["go", "auto"]:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if data.get("dev", false):
				_ask_in(true)
				return
			var at := pickup_at()
			car.global_position = Vector3(at.x, map.ground_height(at.x, at.y), at.y)
			car.reset_physics_interpolation()
			start())
	elif how == "call":
		get_tree().create_timer(1.0).timeout.connect(func() -> void: ring())


## This tour's own test flags, [the flag, the log]: --dekalog=... and --dekalog-log for Claire's,
## --kino-tour=... and --kino-log for Wiktor's. A new tour adds its pair here and in dev_flags.gd.
func _own_flags(ctx: GameCtx) -> Array:
	match tag:
		"dekalog":
			return [ctx.flags.dekalog_flag, ctx.flags.dekalog_log]
		"kino":
			return [ctx.flags.kino_flag, ctx.flags.kino_log]
		"night":
			return [ctx.flags.night_tour_flag, ctx.flags.night_tour_log]
	return ["", false]


## The data of the tour `id` ("kino", "dekalog"): data/<id>_tour.json. {} when it can't be read.
static func load_data(id: String) -> Dictionary:
	var path := "res://data/%s_tour.json" % id
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("tour: %s is missing or is not a JSON object" % path)
		return {}
	return parsed


## A spot in the data ([x, z]) as a point on the map.
static func spot(v: Variant) -> Vector2:
	return Vector2(float(v[0]), float(v[1]))


## Takes the tour's data; before `setup`.
func configure(d: Dictionary) -> void:
	data = d
	tag = str(d.get("id", "tour"))
	colour = Color(str(d.get("colour", "#ffffff")))
	dark = Color(str(d.get("dark", "#000000")))
	# When it calls: the pacing file's numbers under the tour's id (data/pacing.json).
	hours = Pacer.span(tag, "hours")
	first_call = Pacer.num(tag, "first_call")
	call_cool = Pacer.num(tag, "call_cool")
	play_limit = float(d.get("play_limit", 0.0))
	var b: Array = d.get("banter", [16.0, 24.0])
	_banter_range = Vector2(float(b[0]), float(b[1]))
	stops = d.get("stops", [])
	shots = d.get("shots", {})
	words = d.get("words", {})
	pay = d.get("pay", {})
	bump_max = int(d.get("bump_max", 0))


func setup(world: Node3D) -> void:
	super(world)
	_rng.randomize()
	if car != null and car.has_signal("bumped"):
		car.bumped.connect(on_bump)
	var panel: Variant = hud.get("settings_panel")
	if data.get("dev", false) and panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == tag + "_tour":
				_ask_in.call_deferred())


## DEV's button and =go: the car stands where the guest waits and the tour begins, unless the player is busy (=go `waits`).
func _ask_in(waits := false) -> void:
	if phase != Phase.IDLE:
		return
	if bool(vehicle.call()[2]):
		_toast(words["no_fly"])
		return
	var why: String = start_blocker.call()
	if why != "":
		_log("refused: %s" % why)
		if waits:
			get_tree().create_timer(1.0).timeout.connect(_ask_in.bind(true))
		else:
			_toast(words["busy"])
		return
	var at := pickup_at()
	_place_car.call(Vector3(at.x, _ground(at), at.y), deg_to_rad(float(data["pickup"].get("yaw", 0.0))))
	start()


## A tour marked `dev` never phones by itself.
func _idle_tick(dt: float) -> void:
	if not data.get("dev", false):
		super(dt)


func pickup_at() -> Vector2:
	return spot(data["pickup"]["at"])


func stop_at(i: int) -> Vector2:
	return spot(stops[i]["at"])


## The tour's name: [Polish, English].
func title() -> Array:
	return data.get("name", ["", ""])


## A tour with no row of its own in QUESTS says itself what is on.
func quest_name() -> Array:
	return title() if data.get("dev", false) and phase == Phase.RUN else []


func last_result() -> Dictionary:
	return _result


# --- the kit's hooks -----------------------------------------------------------------------------

func _call_card() -> Dictionary:
	return data.get("call", {})


func _offer_card() -> Dictionary:
	return data.get("offer", {})


func _met_words() -> String:
	return str(data["pickup"].get("met", "met in person"))


func _quit_words() -> Array:
	return words.get("quit", [])


func grounded() -> Array:
	return words.get("no_fly", []) if busy() else []


func _tick(dt: float) -> void:
	_bump_wait = maxf(0.0, _bump_wait - dt)


## The tour starts: to the pickup (or straight on when the car is there).
func _begin() -> void:
	stage = Stage.TO_PICKUP
	_hold = 0.0
	stop = 0
	bumps = 0
	answer = -1
	shots_done.clear()
	_result = {}
	_said.clear()
	_again = data.has("again") and wallet != null and int(wallet.jobs.get(str(data.get("pay_kind", tag)), 0)) > 0
	_turned = 0.0
	_let_go = TURN_S
	_note_t = 0.0
	set_target(pickup_at(), true)
	_toast(data["pickup"]["toast"])
	_log("to the pickup")


func _card_pressed(index: int) -> void:
	match stage:
		Stage.STOP:
			stop += 1
			_leg()
		Stage.ASK:
			_finale(clampi(index, 0, (data["answers"] as Array).size() - 1))
		Stage.DONE:
			finish()


# --- driving -------------------------------------------------------------------------------------

func _run_tick(dt: float) -> void:
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var kmh: float = v[1]
	var flying: bool = v[2]
	var at := pickup_at() if stage == Stage.TO_PICKUP else stop_at(stop)
	_note_t = maxf(0.0, _note_t - dt)
	if stage == Stage.STOP:
		return  # the dip to black: a card holds the run by itself
	if stage == Stage.TASK:
		_task_tick(dt, p, kmh, flying)
		return
	if stage == Stage.TALK:
		_talk_tick(dt)
		return
	var d := Vector2(p.x, p.z).distance_to(at)
	if stage == Stage.LEG:
		_leg_t += dt
		_shot_tick(dt, p, kmh, float(v[3]) if v.size() > 3 else 0.0)
		_says_tick(p)
		_banter_tick(dt, d)
	_status(d)
	if stage == Stage.LEG and stops[stop].has("task"):
		if not flying and d < arrive:
			_task_begin()
		return
	if not flying and d < arrive and kmh < ARRIVE_KMH:
		_hold += dt
		if _hold >= HOLD:
			_hold = 0.0
			if stage == Stage.TO_PICKUP:
				_picked_up()
			else:
				_arrive()
	else:
		_hold = 0.0
	_last_pos = p


func _picked_up() -> void:
	if mood != null and not mood.on:
		stage = Stage.STOP  # nothing counts and nothing moves on while the picture is black
		clear_target()
		_status(0.0)  # the panel and its X stay through the dip
		mood.dip(data["mood"], _get_in)
		return
	_get_in()


func _get_in() -> void:
	stage = Stage.LEG
	stop = 0
	_banter = 6.0
	_begin_leg()
	_say("hello", 4.5)
	if mood == null:  # there his own first words say it
		_toast(data["pickup"]["in"])
	_aim()
	_log("picked up")


## On to the next stop.
func _leg() -> void:
	if stop >= stops.size():
		finish()
		return
	stage = Stage.LEG
	_t = 0.0
	_banter = 8.0
	_begin_leg()
	_aim()


func _begin_leg() -> void:
	_leg_t = 0.0
	_leg_hit = false
	_shot_t = 0.0


func _aim() -> void:
	set_target(stop_at(stop), false)
	var shot := _shot()
	if shot != "" and not shots_done.has(shot) and not stops[stop].has("task"):
		_toast(shots[shot]["hint"])


## The shot the leg to `stop` asks for ("" for none).
func _shot() -> String:
	return str(stops[stop].get("shot", stops[stop].get("task", "")))


func _kind(shot: String) -> String:
	return str(shots[shot].get("kind", shot)) if shots.has(shot) else ""


func _need(shot: String) -> float:
	return float(shots[shot].get("need", 1.0))


## The status line: who waits at the pickup; on a leg the stop, the shot asked for and how far
## it is filled.
func _status(d: float) -> void:
	var hint: Array = _fill(data["pickup"]["status"], {"name": data["pickup"]["name"]})
	var progress := 0.0
	if stage != Stage.TO_PICKUP:
		var s: Dictionary = stops[stop]
		var shot := _shot()
		var keys := {"name": s["name"], "episode": s.get("episode", ""), "tape": "%d/%d" % [bump_max - bumps, bump_max]}
		if shot == "":
			hint = _fill(words["status_leg"], keys)
		elif shots_done.has(shot):
			hint = _fill(words["status_got"], keys)
		else:
			var pl := keys.duplicate()
			var en := keys.duplicate()
			pl["shot"] = shots[shot]["hint"][0]
			en["shot"] = shots[shot]["hint"][1]
			hint = [str(words["status_shot"][0]).format(pl), str(words["status_shot"][1]).format(en)]
			match _kind(shot):
				"long", "static", "reverse", "fast", "hush", "slow", "laps":
					progress = clampf(_shot_t / _need(shot), 0.0, 1.0)
				"in_time":
					progress = clampf(1.0 - _leg_t / _need(shot), 0.0, 1.0)
	var count := "%d/%d" % [mini(stop + (0 if stage == Stage.TO_PICKUP else 1), stops.size()), stops.size()]
	if stage == Stage.TASK and _kind(_shot()) == "laps":
		count = "%d/%d" % [mini(int(_shot_t) + 1, int(_need(_shot()))), int(_need(_shot()))]
	# The night tour's panel names the place on the way and, there, what to do.
	var facts := {}
	if stage == Stage.TASK and not shots_done.has(_shot()):
		facts["address"] = Lang.pick(str(shots[_shot()]["do"][0]), str(shots[_shot()]["do"][1]))
	elif mood != null and stage != Stage.TO_PICKUP:
		facts["address"] = str(stops[stop]["name"])
	if stage in [Stage.STOP, Stage.TALK]:
		hint = ["", ""]  # a hint would hold back his words
	if _note_t > 0.0:
		facts["address"] = Lang.pick(str(_note[0]), str(_note[1]))
	status(str(title()[0]), count,
			"" if stage in [Stage.STOP, Stage.TALK] else "%d m" % roundi(d), hint, progress, Color(0, 0, 0, 0), "", {}, false, facts)


## The leg's shot: a timer or a distance that fills while the player drives the way asked.
## `quiet` and `in_time` are judged on arrival (`_arrive`).
func _shot_tick(dt: float, p: Vector3, kmh: float, forward: float) -> void:
	var shot := _shot()
	if shot == "" or shots_done.has(shot):
		return
	var kind := _kind(shot)
	match kind:
		"long":
			_shot_t = _shot_t + dt if kmh >= 5.0 and kmh <= 40.0 else 0.0
		"static":
			# Not at the stop itself: the point is to stop for the city.
			_shot_t = _shot_t + dt if kmh < 2.0 else 0.0
		"reverse":
			if forward < -0.8 and _last_pos != Vector3.INF:
				_shot_t += Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
		"fast":
			_shot_t = _shot_t + dt if kmh > 60.0 else 0.0
		"tunnel":
			if in_tunnel(p):
				_shot_t = _need(shot)
	if kind in FILLING and _shot_t >= _need(shot):
		_got(shot)


## A place that is driven through does not brake the car, nor ask it to stop (main.gd `_stop_assist`).
func stop_spot() -> Vector3:
	if phase == Phase.RUN and stage in [Stage.LEG, Stage.TASK] and _kind(_shot()) in ["slow", "laps"]:
		return Vector3.INF
	return super()


# --- a task at its place --------------------------------------------------------------------------

func _task_begin() -> void:
	stage = Stage.TASK
	_shot_t = 0.0
	_round = 0.0
	_bearing = INF
	_lead = 0
	_far = -INF
	var s: Dictionary = stops[stop]
	if s.has("near"):
		_say(str(s["near"]), 4.5)
	_toast(shots[_shot()]["hint"])
	clear_target()
	match _kind(_shot()):
		"hush":
			set_target(stop_at(stop), false)
		"slow":
			set_target(spot(s["out"]), false)
		"laps":
			set_target(spot(s["ring"][0]), false)
	_log("at %s" % s["id"])


## The task fills while the car does what it asks; it is over when done, when its way is driven, or far from its place.
func _task_tick(dt: float, p: Vector3, kmh: float, flying: bool) -> void:
	var s: Dictionary = stops[stop]
	var at := Vector2(p.x, p.z)
	var shot := _shot()
	var left := at.distance_to(spot(s.get("round", s["at"]))) > float(s.get("leave", LEAVE)) or flying
	match _kind(shot):
		"hush":
			var still := kmh < STILL_KMH and not left
			_shot_t = _shot_t + dt if still else 0.0
			_hush(still)
		"slow":
			# New metres towards the exit only: driving back, or the same stretch again, counts nothing.
			var from := spot(s["at"])
			var along := (at - from).dot((spot(s["out"]) - from).normalized())
			if _far == -INF:
				_far = maxf(along, 0.0)
			if along > _far:
				if kmh <= SLOW_KMH:
					_shot_t += along - _far
				_far = along
			left = left or at.distance_to(spot(s["out"])) < arrive
		"laps":
			_laps_tick(at, s)
	_status(at.distance_to(Vector2(_target.x, _target.z)))
	if _shot_t >= _need(shot) and not shots_done.has(shot):
		_got(shot)
		left = left or _kind(shot) != "slow"  # there the view stays on the place to its end
	if left:
		if not shots_done.has(shot):
			_log("%s left undone" % shot)
		if words.has("missed_tag") and not shots_done.has(shot):
			_say(str(words["missed_tag"]), 3.5)
		_task_end()


func _task_end() -> void:
	_hush(false)
	clear_target()
	stop += 1
	_leg()


## Round the ring the way the traffic goes: what is driven back is taken off again, so to and fro makes no lap.
func _laps_tick(at: Vector2, s: Dictionary) -> void:
	var from := at - spot(s["round"])
	var bearing := rad_to_deg(from.angle())
	if _bearing != INF:
		_round = maxf(0.0, _round - wrapf(bearing - _bearing, -180.0, 180.0))
	_bearing = bearing
	_shot_t = _round / 360.0
	var ring: Array = s["ring"]
	if at.distance_to(spot(ring[_lead])) < RING_NEXT:
		_lead = (_lead + 1) % ring.size()
		clear_target()  # the same place a little further on: no ping
		set_target(spot(ring[_lead]), false)


## Five seconds of nothing but the rain (sfx.gd DUCKS).
func _hush(quiet: bool) -> void:
	if quiet == Sfx.ducked("hush"):
		return
	for row: String in ["hush", "hush_sfx"]:
		if quiet:
			Sfx.duck(row)
		else:
			Sfx.release(row)


## A line of dialogue is on the screen or waits for its turn.
func _speaking() -> bool:
	return hud.has_method("text_busy") and hud.text_busy()


## The lines before the last card: `talk` is [seconds in, tag], the last one with no tag is when the card comes.
func _talk_tick(dt: float) -> void:
	_talk_t += dt
	var talk: Array = stops[stop]["talk"]
	# The next line, and the card, wait for the line that is still on the screen.
	if _talked > 0 and _talk_t < TALK_LAST and _speaking():
		return
	while _talked < talk.size() and _talk_t >= float(talk[_talked][0]):
		if str(talk[_talked][1]) != "":
			_say(str(talk[_talked][1]), 4.0)
		_talked += 1
	if _talked >= talk.size():
		hide_status()
		_finale(-1)


## Lines at places on the way (`says`: [{at, r, tag}]), each once.
func _says_tick(p: Vector3) -> void:
	for l: Dictionary in stops[stop].get("says", []):
		if not _said.has(l["tag"]) and Vector2(p.x, p.z).distance_to(spot(l["at"])) < float(l["r"]):
			_said[l["tag"]] = true
			_banter = maxf(_banter, 9.0)
			_say(str(l["tag"]), 4.5)


## Inside the tour's tunnel (the data's `tunnel`: the line between its two portals, a width, a
## depth): near the line, away from the portals' ramps, below the street.
func in_tunnel(p: Vector3) -> bool:
	if not data.has("tunnel"):
		return false
	var line: Array = data["tunnel"]["line"]
	var a := spot(line[0])
	var b := spot(line[1])
	var q := Vector2(p.x, p.z)
	var t := clampf((q - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
	if t < 0.2 or t > 0.8:
		return false
	if q.distance_to(a.lerp(b, t)) > float(data["tunnel"]["width"]):
		return false
	return p.y < _ground(q) - float(data["tunnel"]["deep"]) or map == null


func _got(shot: String) -> void:
	shots_done.append(shot)
	_shot_t = _need(shot)
	_tell(_fill(words["got"], {"pay": int(pay["shot"])}))
	_say("shot_" + shot, 4.0)
	Access.buzz(40, 0.4)
	_banter = maxf(_banter, 8.0)
	_log("shot %s done" % shot)


func _banter_tick(dt: float, left: float) -> void:
	if stops[stop].get("quiet", false):
		return
	# His last words start on time: no small talk just before them.
	if stops[stop].has("talk") and left < TALK_NEAR:
		return
	_banter -= dt
	if _banter > 0.0:
		return
	_banter = _rng.randf_range(_banter_range.x, _banter_range.y)
	dialogue.say(car, str(data["speaker"]), str(data["lines"]), "", 5.0, colour, 2.4)


## A hit on the way (the car's `bumped`): one more against the pay, and the leg is no longer quiet.
func on_bump(_collider: Object, speed: float) -> void:
	if phase != Phase.RUN or not stage in [Stage.LEG, Stage.TASK] or speed < BUMP_FREE or _bump_wait > 0.0:
		return
	_bump_wait = BUMP_WAIT
	_leg_hit = true
	if _kind(_shot()) == "long":
		_shot_t = 0.0
	if bumps >= bump_max:
		return
	bumps += 1
	Access.buzz(90, 0.9)
	if bumps == bump_max and words.has("bump_last"):
		_say(str(words.get("bump_last_tag", "bump")), 4.5)
		_toast(words["bump_last"])
	else:
		_say("bump", 3.5)
		_tell(_fill(words["bump"], {"left": bump_max - bumps, "max": bump_max, "cost": int(pay["bump"])}))
	_banter = maxf(_banter, 6.0)
	_log("bump: %d of %d" % [bumps, bump_max])


# --- the stops -----------------------------------------------------------------------------------

func _arrive() -> void:
	var s: Dictionary = stops[stop]
	var shot := _shot()
	if shot != "" and not shots_done.has(shot):
		var kind := _kind(shot)
		if kind == "quiet" and not _leg_hit:
			_got(shot)
		elif kind == "in_time" and _leg_t <= _need(shot):
			_got(shot)
	stage = Stage.STOP
	clear_target()
	if s.has("talk"):
		_status(0.0)
	else:
		hide_status()
	_log("stop at %s" % s["id"])
	if s.has("talk"):
		stage = Stage.TALK
		_talk_t = 0.0
		_talked = 0
		return
	if stop < stops.size() - 1:
		show_card(s["title"], s["body"], PackedStringArray([str(words["drive_on"])]))
	elif data.has("answers"):
		stage = Stage.ASK
		var buttons := PackedStringArray()
		for a: Dictionary in data["answers"]:
			buttons.append(str(a["button"]))
		show_card(s["title"], s["body"], buttons)
	else:
		_finale(-1)


## The last stop: the pay and the end card (after the answer `i` when the tour asks a question).
func _finale(i: int) -> void:
	stage = Stage.DONE
	answer = i
	var s: Dictionary = stops[stop]
	var base := int(pay["again"] if _again else pay["base"])
	var amount := maxi(0, base - int(pay["bump"]) * bumps) + int(pay["shot"]) * shots_done.size()
	var respect := maxi(0, int(pay["respect"]) - int(pay["respect_bump"]) * bumps)
	result = Result.SILVER
	pay_and_bank(amount, respect, str(data.get("pay_kind", tag)))
	var of: int = shots.size() if str(data.get("shots_of", "stops")) == "shots" else stops.size()
	var body: Array = []
	for lang in 2:
		var mark: Array = words.get("mark_bumped" if bumps > 0 else "mark_clean", ["", ""])
		var reply := str(data["answers"][i]["reply"][lang]) if i >= 0 else ""
		body.append(str(words["end"][lang]).format({"body": s["body"][lang], "reply": reply, "mark": mark[lang],
				"pay": amount, "respect": respect, "shots": shots_done.size(), "of": of}))
	show_card(s["title"], body, PackedStringArray([str(words["end_button"])]))
	_result = {"pay": amount, "respect": respect, "bumps": bumps, "shots": shots_done.size(), "answer": i, "time": _run_t}
	_log("done: %d zł, %d respect, %d hits, %d shots, answer %d, %.0f s" % [amount, respect, bumps, shots_done.size(), i, _run_t])


## Given up, timed out or paid: the night, the silence and the camera go back.
func _ended() -> void:
	_hush(false)
	if mood != null:
		mood.off()


# --- the camera -----------------------------------------------------------------------------------

## The `view` of the place the car is at ({} none): a leg, a pickup and a card on the way have the player's own.
func _view() -> Dictionary:
	if phase != Phase.RUN or not stage in [Stage.TASK, Stage.TALK, Stage.DONE] or stop >= stops.size():
		return {}
	return stops[stop].get("view", {})


## Only ever wider than the player's own height: `tall` metres.
func close_shot(focus: Vector3) -> Vector4:
	var v := _view()
	if v.has("look"):  # half way to what the place is about, the car still in the picture
		var to := spot(v["look"])
		focus = focus.lerp(Vector3(to.x, focus.y, to.y), LEAN * smoothstep(0.0, 1.0, _turned))
	if not v.has("tall") or not _car_view.is_valid():
		return super(focus)
	return Vector4(focus.x, focus.y, focus.z, clampf(float(v["tall"]) / maxf(float(_car_view.call()), 1.0), 1.0, VIEW_MOST))


## Turns to the place's side and, left alone, lets the follow camera take over as slowly.
func turn_view(yaw: float, from_above := false) -> float:
	var v := _view()
	var dt := get_process_delta_time()
	if v.has("yaw") and not from_above:
		if _turned == 0.0:
			_yaw_from = yaw
		_turned = minf(1.0, _turned + dt / TURN_S)
		_let_go = 0.0
		_yaw = _yaw_from + wrapf(float(v["yaw"]) - _yaw_from, -180.0, 180.0) * smoothstep(0.0, 1.0, _turned)
		return _yaw
	_turned = 0.0
	if _let_go < TURN_S and not from_above:
		_let_go += dt
		_yaw += wrapf(yaw - _yaw, -180.0, 180.0) * smoothstep(0.0, 1.0, _let_go / TURN_S)
		return _yaw
	return yaw


# --- words ---------------------------------------------------------------------------------------

## A [Polish, English] pair with its {keys} filled in.
func _fill(pair: Array, keys: Dictionary) -> Array:
	return [str(pair[0]).format(keys), str(pair[1]).format(keys)]


func _toast(pair: Array) -> void:
	hud.toast(str(pair[0]), str(pair[1]))


## A word about the pay. In the night tour he talks at that moment and a toast would wait behind him until it is old,
## so the panel says it.
func _tell(pair: Array) -> void:
	if mood == null:
		_toast(pair)
		return
	_note = pair
	_note_t = NOTE_S


## The guest speaks a line of the tour's group with this tag, over what else is said.
func _say(line_tag: String, seconds: float) -> void:
	var tag_now := line_tag + "_again" if _again and line_tag in data["again"] else line_tag
	dialogue.say(car, str(data["speaker"]), str(data["lines"]), tag_now, seconds, colour, 2.4, true)
