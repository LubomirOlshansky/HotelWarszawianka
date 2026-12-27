extends "res://scripts/activity.gd"
## Closed-city racing, the test version (F 2026-12-22, "let's try it, and make a test version"; the
## overall plan's phase 0). A few streets round the Palace are shut with barriers and boards, and four
## cars race two laps through what is left of the town's traffic. DEV page: TOR / TRACK, or --closed-race=go.
##
## A course with a `spot` in closed_courses.json also starts in the street (F 2026-12-24, "something on the map you
## can drive up to and start the race", docs/design/race-start-spot.md): a flag on both maps and a row in QUESTS under
## RACES; a circle at the kerb and a course board on the pavement; WYŚCIG / RACE once the car stops in it, the offer
## card with the lap drawn, and the same race. The result offers the lap again and, on a course with a camera of its
## own, the same lap in the other view.
##
## This script is the run: the fade, the grid, 3-2-1, the status line, RESET, the result and the
## rematch. The course is closed_course.gd, its look closed_course_scene.gd, the race itself (laps,
## gates, clock, order, who is home) closed_race_session.gd, which knows no HUD.
##
## While it is on the streets are shut in the lane graph itself (LaneGraph.close_streets), so the
## racers' plans, the town's cars and the spawns all read one closed town; `_open_town` puts back
## everything it changed, however the run ends.
##
## Nothing is paid and nothing kept: a test. No rung of the ladder, no record, no police.
##
## Per frame only while a race is on: the session's slice of one plan, four looks at the course. The
## status, the order and the dots at TICK_HZ. Idle: a distance test four times a second; the circle and the
## board (one mesh) only within SPOT_SEEN m.
##
## Flags (dev_flags.gd): --closed-race=go (straight to the grid) or =bot (the same, the player's car
## driven by a driver like the rivals', the result read and left), with `:rivals:N`, `:course:ID` and `:look:0` (no street level), `:above` (seen from above);
## --closed-race=go:walk:STEP[,FROM,TO] (the street critic's pictures, race_walk.gd), --closed-race=spot (the car stands in the circle; `spot:card` with the offer up); --closed-race=0 (none).

const Lang := preload("res://scripts/lang.gd")
const Models := preload("res://scripts/models.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Settings := preload("res://scripts/settings.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceCast := preload("res://scripts/race_cast.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RaceSignals := preload("res://scripts/race_signals.gd")
const RaceBody := preload("res://scripts/race_body.gd")
const ClosedCourse := preload("res://scripts/closed_course.gd")
const Session := preload("res://scripts/closed_race_session.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const RaceWalk := preload("res://scripts/race_walk.gd")

## The course's look with its street kit (street_level.gd, street_parts.gd), loaded when a race or a start board first
## needs it (`_scenery`) and not with the game: preloaded, its 4,500 lines are compiled together with
## main.tscn's whole set and count in the launch's memory peak (check_load_memory.gd).
const COURSE_SCENE := "res://scripts/closed_course_scene.gd"

const WORDS := "closed_race"
## The courses by the DEV page's number, from 1 (`--closed-race=go:course:ID` by name).
const COURSES: Array[String] = ["palace_loop", "koszyki_loop"]
## A race from behind the car (closed_course.gd `view`): the camera looks at the road this far ahead (s of
## driving, at least and at most so many m), LOOK_SHARE of the way from where the car points to there, so
## that it turns into a corner before the car does.
const LOOK_S := 0.9
const LOOK_M := Vector2(9.0, 24.0)
const LOOK_SHARE := 0.65
const LOOK_MOST := 50.0
## The look is tied to the street from so far off the road's edge to so far (m), then to so many degrees of it.
const PAVEMENT := Vector2(-1.5, 1.5)
const PAVEMENT_MOST := 4.0
## On the road: so many degrees off the way at most (more in a bend, taken BEND_M before and after the car), and
## the other way round once the car has turned past the second angle, until it is back under the first.
const LOOK_SIDE := 28.0
const BEND_M := 10.0
const LOOK_TURN := Vector2(70.0, 110.0)
const PILL := "closed_race"
## The start in the street: its button, how near its circle and board are drawn, the button comes (standing) and
## the open card goes again (m), the circle's radius.
const SPOT_PILL := "race_spot"
const SPOT_SEEN := 120.0
const SPOT_NEAR := 7.0
const SPOT_LEFT := 20.0
const SPOT_R := 2.8
const SPOT_KMH := 6.0
const SPOT_POLL := 0.25
## The board stands this far past the carriageway (m).
const BOARD_OFF := 1.7
const GOLD := Color("#d4ff1f")
const LOST := Color("#ff2fa0")
## How many rivals (race_cast.gd: who, how they race, what they drive).
const RIVALS := 3
## The town's traffic on the course: never more than Settings' Low (the plan's first guess to try).
const TRAFFIC_MOST: float = Settings.TRAFFIC[1]
## A cruising street racer met on a shut street is sent at least this far away (m).
const SENT_M := 700.0
## The screen goes dark in FADE s, stays so HOLD s while the grid is set and the city streams in.
const FADE := 0.35
const HOLD := 1.3
## The target stands this far past the gate (m): beyond the junction of the widest corner.
const AIM_PAST := 22.0
const COUNT_FROM := 3
const COUNT_STEP := 0.9
const GO_SHOWN := 0.8
const TICK := 0.1
## Nearer than this (s) two cars are side by side, not one ahead of the other.
const LEVEL_S := 0.15
## ... and until they are so far apart again. The hint line keeps one rival at least HINT_HOLD s, or three names flash by at the start.
const LEVEL_OUT := 0.35
const HINT_HOLD := 1.2
## RESET: offered after STUCK s under STUCK_V m/s; made by itself after LOST_T s further than LOST_M m
## off the course. The car comes back where it was last on it, standing.
const STUCK := 2.5
const STUCK_V := 1.5
const LOST_M := 22.0
const LOST_T := 3.0
const WRONG_T := 1.2
## The player's race is stopped this long after the last rival is home.
const LATE := 60.0
## Over the line the car rolls on this long under its place, before the result (s).
const ROLL := 1.6
## `_measure` takes a bend from this far before it to this far after it (m).
const BEND_NEAR := 40.0

enum Stage { NONE, FADE_OUT, SET, COUNT, RACE, HOME, RESULT }

var graph: LaneGraph
var traffic: Node3D
var police: Node
var settings: Variant
var tod: Node
var sfx: Node
var course: ClosedCourse
var session: Session
var me: Session.Entrant
var stage := Stage.NONE
## What a run of another kind on the same frame sets for itself before `install` (rally.gd): its buttons' names, the group of its
## words in dialogue.json, the script of its look.
var pill := PILL
var spot_pill := SPOT_PILL
var word_group := WORDS
var scene_script := COURSE_SCENE
var race_t := 0.0
var rivals := RIVALS
## Driven by the test's driver (--closed-race=bot).
var bot := false
var resets := 0

var _course_id := COURSES[0]
var _fcam: RefCounted
var _lend_view: Callable
## The ground's material, for the paint on the road.
var _ground_mat: Material
var _out_dir := ""
## The street critic's walk (race_walk.gd), while it takes its pictures.
var _walk: RaceWalk
var _flag := ""
var _place_car: Callable
var _scene: Node3D  # COURSE_SCENE's
static var _scenery_scripts: Dictionary[String, GDScript] = {}
## The people on the footways: none are about while a railed course is on (F 2026-12-23).
var _walkers: Node3D
## The city's cyclists, couriers and runners (city_life.gd): the same.
var _life: Node3D
## The people who stand about at the city's places (crowds.gd): the same.
var _crowds: Node
## Whether the street level is drawn (closed_course_scene.gd `dressed`; `:look:0` leaves it out, to measure what it costs).
var _dressed := true
## `:above`: the same race in the player's own view, from above.
var _from_above := false
## `_measure`, for each sharp bend: where (m), the most speed before it and the least in it (km/h), the least room (m).
var _bends: Array = []
## `_measure`: for the finished piece and for the rest, the frames' ms, draw calls, thousands of triangles, the GPU's ms.
var _cost := [[[], [], [], []], [[], [], [], []]]
var _planner: RacePlanner
var _cuts: RaceCuts
var _stage_t := 0.0
var _tick_t := 0.0
var _count := -1
var _place := 1
## What the hint line says of whom, and since when.
var _told := ["", null]
var _told_at := -INF
var _lamps: Array[Node3D] = []
var _bodies: Array[RaceBody] = []
var _ghost: Traffic.Driver
var _ghost_racer: Session.Racer
var _closed := false
var _was := {}
var _veil: ColorRect
var _veil_to := 0.0
var _good_at := 0.0
var _still_t := 0.0
## Whether the car has left its place on the grid: until then it waits, it isn't stuck.
var _moved := false
## Whether the camera behind the car looks back down the street (`_look`).
var _look_back := false
var _off_t := 0.0
var _wrong_t := 0.0
var _send_t := 0.0
var _wrong_shown := false
var _last_home_t := INF
## The courses that start in the street: [{id, name, laps, view, at: Vector2}].
var _spots: Array[Dictionary] = []
var _spots_shown := false
var _marks_lang := ""  # the language the marks' names are in
## The spot whose circle and board stand now ({}: none), and the board.
var _spot := {}
var _board: Node3D
var _spot_poll := 0.0
## The view lent for the race now (`_race_view`), -1 none.
var _lent := -1


func install(ctx: GameCtx) -> bool:
	_flag = _flag_in(ctx)
	_out_dir = ctx.flags.out_dir
	if ctx.traffic == null or ctx.graph == null or _flag == "0":
		return false
	super(ctx)
	name = "ClosedRace"
	_name_it()
	colour = GOLD
	rescue_calls = RescueCalls.HOLD
	default_result = Result.NONE
	call_cool = 0.0
	graph = ctx.graph as LaneGraph
	traffic = ctx.traffic
	police = ctx.police
	settings = ctx.settings
	tod = ctx.tod
	sfx = ctx.sfx
	car = ctx.car
	_walkers = ctx.walkers
	_life = ctx.life
	_crowds = ctx.crowds
	vehicle = ctx.vehicle
	_place_car = ctx.place_car
	_fcam = ctx.fcam
	_lend_view = ctx.lend_view
	_ground_mat = ctx.ground_mat
	log_on = _flag != ""
	var parts := _flag.split(":")
	if "look" in parts:
		_dressed = parts[parts.find("look") + 1] != "0"
	_from_above = "above" in parts
	bot = parts[0] == "bot"
	autopilot = ctx.flags.autopilot
	for i in range(1, parts.size() - 1):
		if parts[i] == "rivals":
			rivals = clampi(int(parts[i + 1]), 1, RaceCast.table().size())
		elif parts[i] == "course" and parts[i + 1] in COURSES:
			_course_id = parts[i + 1]
	for row: Dictionary in _table():
		if row.has("spot"):
			_spots.append({"id": str(row["id"]), "name": row["name"], "laps": int(row.get("laps", 1)), "view": int(row.get("view", -1)),
					"at": Vector2(float(row["spot"][0]), float(row["spot"][1]))})
	return true


## The test's flag, the tag it goes by everywhere, the rows of its courses and one of them, read.
func _flag_in(ctx: GameCtx) -> String:
	return ctx.flags.closed_race_flag


func _name_it() -> void:
	tag = "closed_race"


func _table() -> Array:
	return ClosedCourse.table()


func _load_course(id: String) -> ClosedCourse:
	return ClosedCourse.load_course(graph, id)


func setup(world: Node3D) -> void:
	super(world)
	var layer := CanvasLayer.new()
	layer.layer = 25
	add_child(layer)
	_veil = ColorRect.new()
	_veil.color = Color.BLACK
	_veil.modulate.a = 0.0
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.visible = false
	layer.add_child(_veil)
	hud.context_pressed.connect(func(who: String) -> void:
		if who == pill and stage == Stage.RACE:
			hud.hide_pill()
			_reset()
		elif who == spot_pill and phase == Phase.IDLE and not _spot.is_empty():
			hud.hide_pill()
			if bool(vehicle.call()[2]):  # it took off since the last look at the start (Astra R01, 2026-12-26)
				_toast("land_first")
			else:
				_ask())
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, v: Variant) -> void:
			if key == tag:
				if phase == Phase.IDLE:
					_pick(int(v))
				ask_in.call_deferred())


## DEV's button `n`: 1 the Palace, 2 Koszyki from behind the car, 3 Koszyki from above.
func _pick(n: int) -> void:
	_course_id = COURSES[clampi(n - 1, 0, COURSES.size() - 1)]
	_from_above = n == 3


func joined(_ctx: GameCtx) -> void:
	_show_marks(_spots_on())
	if _flag.begins_with("go") or bot:
		get_tree().create_timer(1.5).timeout.connect(ask_in)
	elif _flag.begins_with("spot") and not _spots.is_empty():
		get_tree().create_timer(1.5).timeout.connect(_stand_in)


## The DEV page's button and the flag: the race starts unless the player is busy.
func ask_in() -> void:
	if phase != Phase.IDLE:
		return
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		_toast("land_first")
		return
	var why: String = start_blocker.call()
	if why != "":
		_log("refused: %s" % why)
		_toast("busy")
		if _flag != "":
			get_tree().create_timer(1.0).timeout.connect(ask_in)
		return
	start()


# --- the start in the street -------------------------------------------------------------------

## No call: it starts from its spot, the DEV page and the flag.
func _idle_tick(dt: float) -> void:
	_spot_poll -= dt
	if _spot_poll > 0.0 or _spots.is_empty() or not vehicle.is_valid():
		return
	_spot_poll = SPOT_POLL
	var open := _spots_on()
	if open != _spots_shown or open and Lang.code != _marks_lang:  # opened, or the language changed
		_show_marks(open)
	var v: Array = vehicle.call()
	var p := Vector2((v[0] as Vector3).x, (v[0] as Vector3).z)
	var near := {}
	if open and not bool(v[2]):
		for s in _spots:
			if p.distance_to(s["at"]) < SPOT_SEEN and (near.is_empty() or p.distance_to(s["at"]) < p.distance_to(near["at"])):
				near = s
	# While the player is on something else its target stands alone in the street, as on the maps (quest focus).
	var focus: Variant = hud.get("quest_on")
	if not near.is_empty() and focus is Callable and (focus as Callable).is_valid() and bool((focus as Callable).call()):
		near = {}
	if near != _spot:
		_show_spot(near)
	var stands: bool = not near.is_empty() and p.distance_to(near["at"]) < SPOT_NEAR and absf(float(v[1])) < SPOT_KMH
	if stands and str(start_blocker.call()) == "" and (hud.pill_shown(spot_pill) or hud.pill_free_for(spot_pill)):
		if not hud.pill_shown(spot_pill):
			var w := _say("spot")
			hud.show_pill(str(w[0]), str(w[1]), spot_pill)
	elif hud.pill_shown(spot_pill):
		hud.hide_pill()


## Whether the starts are in the game: for our own tests alone (DEV's switch or a test's flag; F 2026-12-24: "we
## don't give it to people"), and once the story's opening is done.
func _spots_on() -> bool:
	return (_flag != "" or bool(settings.get("race_spots"))) and bool(opening_settled.call())


## The flags on both maps, while the starts are in the game.
func _show_marks(on: bool) -> void:
	_spots_shown = on
	_marks_lang = Lang.code
	if hud.get("markers") == null:
		return
	var marks: Array = []
	var word := _say("map_name")
	for s in _spots if on else []:
		marks.append({"key": s["id"], "layer": MapMarkers.Layer.SERVICE, "at": s["at"], "colour": GOLD, "shape": MapIcons.POI_FLAG,
				"group": tag, "extra": {"name": Lang.pick(str(word[0]) % str(s["name"][0]), str(word[1]) % str(s["name"][1]))}})
	hud.markers.put_all(tag, marks)


## QUESTS' NOW row and its QUIT while the race is on.
func quest_name() -> Array:
	if phase != Phase.RUN or course == null:
		return []
	var word := _say("map_name")
	return [str(word[0]) % str(course.name[0]), str(word[1]) % str(course.name[1])]


## The row of QUESTS (main.gd `_quest_entries`; quest_book.gd puts it under RACES).
func quest_entries() -> Array:
	var out: Array = []
	for s in _spots if _spots_shown else []:
		out.append(QuestLines.entry("%s_%s" % [spot_pill, s["id"]], tag, QuestLines.Line.CAR, str(s["name"][0]), str(s["name"][1]), s["at"], GOLD))
	return out


## The circle and the board of spot `s` ({}: none).
func _show_spot(s: Dictionary) -> void:
	_spot = s
	if _board != null:
		_board.queue_free()
		_board = null
	if _mark != null:
		_mark.visible = false
	if s.is_empty():
		return
	var at: Vector2 = s["at"]
	set_mark(Vector3(at.x, _ground(at), at.y), SPOT_R, GOLD)
	_mark.pattern = Beacon.Pattern.CHEQUER
	var lane := graph.snap(at, 12.0, Vector2.ZERO, true, true)
	if lane.is_empty():
		push_error("closed_race: the start of %s is on no street" % s["id"])
		return
	var way := graph.direction(lane[0], lane[2])
	var edge := graph.point_at(lane[0], lane[2], graph.lane_offset(lane[0], graph.e_lanes[lane[0]] - 1) + graph.e_lw[lane[0]] * 0.5 + BOARD_OFF)
	var xf := Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.y)), Vector3(edge.x, _ground(edge), edge.y))
	_board = _scenery().start_board(str(Lang.pick(str(s["name"][0]), str(s["name"][1]))), xf.affine_inverse() * Vector3(at.x, _ground(at), at.y), Models.material())
	_beacon.get_parent().add_child(_board)
	_board.global_transform = xf


## The button pressed: the offer, with the player's course and the race's own camera.
func _ask() -> void:
	_course_id = str(_spot["id"])
	_from_above = false
	intent = "meet"
	_offer()


func _offer_card() -> Dictionary:
	var name: Array = _spot["name"]
	var laps: int = _spot["laps"]
	var head := _say("offer_one" if laps == 1 else "offer_laps")
	var title := [str(head[0]) % str(name[0]).to_upper(), str(head[1]) % str(name[1]).to_upper()] if laps == 1 \
			else [str(head[0]) % [str(name[0]).to_upper(), laps], str(head[1]) % [str(name[1]).to_upper(), laps]]
	return {"title": title, "body": _say("offer" if int(_spot["view"]) >= 0 else "offer_above")}


## The offer with the lap drawn on it.
func _offer() -> void:
	super()
	if phase != Phase.OFFER or not hud.has_method("set_card_art"):
		return
	var lap := _load_course(_course_id)
	if lap.error != "":
		return
	var art := LapSketch.new()
	art.points = float(hud.pt)
	art.closed = not lap.open_way
	for row: Array in lap.driven(4.0):
		art.way.append(row[0])
	for spot: Array in _sketch_spots(lap):
		art.spots.append(spot)
	art.custom_minimum_size = LapSketch.SIZE * art.points
	hud.set_card_art(art, true)


## What else the offer's sketch marks: [place, colour].
func _sketch_spots(_lap: ClosedCourse) -> Array:
	return []


## Driving away puts the card down, and so does taking off.
func _left_spot() -> bool:
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	return _spot.is_empty() or bool(v[2]) or Vector2(p.x, p.z).distance_to(_spot["at"]) > SPOT_LEFT


## --closed-race=spot: the car in the circle, `:card` with the offer up.
func _stand_in() -> void:
	var at: Vector2 = _spots[0]["at"]
	var lane := graph.snap(at, 12.0, Vector2.ZERO, true, true)
	var way := graph.direction(lane[0], lane[2])
	_place_car.call(Vector3(at.x, _ground(at), at.y), atan2(-way.x, -way.y))
	if "card" in _flag.split(":"):
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			if phase == Phase.IDLE and not _spot.is_empty():
				hud.hide_pill()
				_ask())


## The lap as the offer card draws it: the way round, the line, and the way it is driven.
class LapSketch extends Control:
	const SIZE := Vector2(96.0, 72.0)
	const PAD := 9.0
	var way := PackedVector2Array()
	var points := 1.0
	## A lap; else a way from a start to a finish.
	var closed := true
	var spots: Array[Array] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if way.size() < 3:
			return
		var box := Rect2(way[0], Vector2.ZERO)
		for p in way:
			box = box.expand(p)
		var room := size - Vector2.ONE * PAD * 2.0 * points
		var zoom := minf(room.x / box.size.x, room.y / box.size.y)
		var line := PackedVector2Array()
		for p in way:
			line.append(size * 0.5 + (p - box.get_center()) * zoom)
		if closed:
			line.append(line[0])
		draw_polyline(line, Color("#141418"), 7.0 * points, true)
		draw_polyline(line, GOLD, 3.4 * points, true)
		for s: Array in spots:
			var at := size * 0.5 + ((s[0] as Vector2) - box.get_center()) * zoom
			draw_circle(at, 6.5 * points, Color("#141418"), true, -1.0, true)
			draw_circle(at, 4.6 * points, s[1], true, -1.0, true)
		# The line, a chequered tile, and an arrow a little way on.
		var q := 2.6 * points
		for k in 9:
			draw_rect(Rect2(line[0] + (Vector2(k % 3, k / 3) - Vector2.ONE * 1.5) * q, Vector2.ONE * q),
					Color.WHITE if k % 2 == 0 else Color("#141418"))
		var i := line.size() / 2
		var d := (line[i + 1] - line[i]).normalized()
		var n := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([line[i] + d * 7.0 * points, line[i] - d * 4.0 * points + n * 6.0 * points,
				line[i] - d * 4.0 * points - n * 6.0 * points]), Color.WHITE)


func _say(key: String) -> Array:
	return DialogueTable.words(word_group, key)


func _toast(key: String) -> void:
	var w := _say(key)
	hud.toast(str(w[0]), str(w[1]))


# --- the run -----------------------------------------------------------------------------------

func _begin() -> void:
	if hud.pill_shown(spot_pill):
		hud.hide_pill()
	_show_spot({})
	if dialogue != null and dialogue.get("bubbles") != null:
		dialogue.bubbles.clear()  # a rival's challenge from the street would stand over the countdown
	_go_to(Stage.FADE_OUT)
	_veil_on(1.0)


func _go_to(next: Stage) -> void:
	stage = next
	_stage_t = 0.0


func _veil_on(to: float) -> void:
	_veil_to = to
	_veil.visible = true


## The veil and the hold on the grid: every frame, after main.gd has set the car's inputs.
func _tick(dt: float) -> void:
	if _veil != null and _veil.visible:
		_veil.modulate.a = move_toward(_veil.modulate.a, _veil_to, dt / FADE)
		if _veil.modulate.a <= 0.0 and _veil_to <= 0.0:
			_veil.visible = false
	if phase == Phase.OFFER and _left_spot():
		withdraw()
	if _lent >= 0 and not _from_above and course != null and _fcam != null:
		_fcam.look_to = _look()
	if log_on and stage == Stage.RACE:
		_measure(dt)
	_send_t -= dt
	if _closed and _send_t <= 0.0:
		_send_t = 1.0
		_send_off(false)
	if stage in [Stage.FADE_OUT, Stage.SET, Stage.COUNT, Stage.RESULT] and car != null:
		car.target_dir = Vector3.ZERO
		car.steer = 0.0
		car.throttle = 0.0
		car.nitro_on = false
		car.braking = true
		car.parked = true
	elif stage == Stage.HOME and car != null:
		car.target_dir = Vector3.ZERO
		car.steer = 0.0
		car.throttle = 0.0
		car.nitro_on = false


## Where the camera behind the car looks (degrees): between where the car points and the road ahead. The
## car turned round is looked after the other way along the street. Never far across it, and on the pavement of a
## stretch without a rail not at all: behind a car that stands across a street of houses the lens is in one.
func _look() -> float:
	if _walk != null:
		return _walk.look
	var at := Vector2(car.global_position.x, car.global_position.z)
	var free := _look_free(at)
	# In a bend the way is all that lies between a few metres back and a few on.
	var along := course.along(at)
	var way := _way(along - BEND_M)
	var bend := wrapf(_way(along + BEND_M) - way, -180.0, 180.0) * 0.5
	way += bend
	var off := wrapf(free - way, -180.0, 180.0)
	_look_back = absf(off) > (LOOK_TURN.x if _look_back else LOOK_TURN.y)
	if _look_back:
		way += 180.0
		off = wrapf(off - 180.0, -180.0, 180.0)
	var most := lerpf(absf(bend) + LOOK_SIDE, PAVEMENT_MOST, smoothstep(PAVEMENT.x, PAVEMENT.y, course.from_loop(at)))
	return way + clampf(off, -most, most)


func _way(along: float) -> float:
	return rad_to_deg(course.pose(course.spot(fposmod(along, course.length))).basis.get_euler().y)


func _look_free(at: Vector2) -> float:
	var heading := rad_to_deg(car.rotation.y)
	var along := course.along(at)
	var ahead := course.pose(course.spot(along + clampf(Vector2(car.vel.x, car.vel.z).length() * LOOK_S, LOOK_M.x, LOOK_M.y))).origin
	var to := Vector2(ahead.x, ahead.z) - at
	var turn := wrapf(rad_to_deg(atan2(-to.x, -to.y)) - heading, -180.0, 180.0)
	if absf(turn) > 110.0:
		return heading
	return heading + clampf(turn * LOOK_SHARE, -LOOK_MOST, LOOK_MOST)


## The course's street level: what the cars touch goes over.
func _street(dt: float) -> void:
	if _scene == null or _scene.things == null or session == null:
		return
	var others := []
	for r in session.racers:
		if r.d != _ghost:
			others.append([r.d.pos, Vector2(-sin(r.d.yaw), -cos(r.d.yaw)) * r.d.v])
	_scene.things.step(dt, car, others)


## What the frame costs on the finished piece of the street and on the rest of the lap, side by side in one
## run (a test run's log, `_measured` says it each lap). What the street level itself costs is the finished
## piece here against the same metres with `:look:0`, with --fps=0 and --bench or --probe for the GPU's time.
func _measure(dt: float) -> void:
	if _scene.finished == Vector2.ZERO:
		return
	var m := course.along(Vector2(car.global_position.x, car.global_position.z))
	var row: Array = _cost[0] if m >= _scene.finished.x and m <= _scene.finished.y else _cost[1]
	(row[0] as Array).append(dt * 1000.0)
	(row[3] as Array).append(RenderingServer.viewport_get_measured_render_time_gpu(car.get_viewport().get_viewport_rid()))
	(row[1] as Array).append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	(row[2] as Array).append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)


	# How the bends are driven: the speed coming in, the least in it, the least room to a rail (the car's middle).
	if _bends.is_empty():
		for b: Array in _scenery().sharp_bends(course):
			_bends.append([float(b[0]), 0.0, INF, INF])
	for b: Array in _bends:
		var to := wrapf(m - float(b[0]), -course.length * 0.5, course.length * 0.5)
		if absf(to) > BEND_NEAR:
			continue
		var v := Vector2(car.vel.x, car.vel.z).length() * 3.6
		b[1] = maxf(b[1], v) if to < 0.0 else b[1]
		b[2] = minf(b[2], v)
		var p := Vector2(car.global_position.x, car.global_position.z)
		for line: PackedVector2Array in [course.rail_left, course.rail_right]:
			for i in line.size():
				b[3] = minf(b[3], p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[(i + 1) % line.size()])))


func _measured() -> void:
	for b: Array in _bends:
		_log("bend at %.0f m: in at %.0f km/h, slowest %.0f, %.1f m from the rail at the least" % b)
	_bends.clear()
	for i in 2:
		var row: Array = _cost[i]
		var n: int = row[0].size()
		if n < 10:
			continue
		for list: Array in row:
			list.sort()
		_log("cost, %s: %d frames, %.1f ms middle, %.1f ms slowest in a hundred, GPU %.2f ms, %d draw calls (most %d), %dk triangles (most %dk)" % [
				"the finished piece%s" % ("" if _dressed else ", bare") if i == 0 else "the rest of the lap", n, row[0][n / 2], row[0][n * 99 / 100], row[3][n / 2],
				row[1][n / 2], row[1][n - 1], row[2][n / 2], row[2][n - 1]])
	_cost = [[[], [], [], []], [[], [], [], []]]


func _on_knocked(at: Vector3, speed: float, tall: bool) -> void:
	if sfx != null:
		sfx.play_at("clang" if tall else "thump_soft", at, clampf(speed * 0.3 - 6.0, -6.0, 0.0))
	Access.buzz(25 if tall else 12, 0.3)


## No one walks or stands about by the course while it is shut, also after a change of the graphics level, which
## sets both amounts anew (main.gd `_set_quality`): the new ones are what the town gets back.
func _hush() -> void:
	if _was.has("life") and _life.amount > 0.0:
		_was["life"] = _life.amount
		_life.amount = 0.0
	if _was.has("crowds") and _crowds.amount > 0.0:
		_was["crowds"] = _crowds.amount
		_crowds.amount = 0.0
		_crowds.refresh()


func _run_tick(dt: float) -> void:
	_hush()
	_stage_t += dt
	_street(dt)
	match stage:
		Stage.FADE_OUT:
			if _veil.modulate.a >= 1.0:
				if not _set_grid():
					_toast("no_course")
					finish("failed")
					return
				_go_to(Stage.SET)
		Stage.SET:
			if _start_walk():
				return
			_think(true)
			if _stage_t >= HOLD:
				_veil_on(0.0)
				_count = -1
				_go_to(Stage.COUNT)
		Stage.COUNT:
			_think(true)
			_count_down()
		Stage.RACE:
			_race_frame(dt)
		Stage.HOME:
			race_t += dt
			_think(false)
			if session != null:
				session.advance(race_t)
			if _stage_t >= ROLL:
				_result(false)


## The rivals' slice of thinking, if there are any.
func _think(held: bool) -> void:
	if session != null:
		session.plan_tick(held)


## --closed-race=go:walk:STEP: no race, the street's pictures instead.
func _start_walk() -> bool:
	var parts := _flag.split(":")
	if _walk == null and "walk" in parts:
		_drop_field()
		_veil.visible = false
		hud.visible = false
		_walk = RaceWalk.new()
		add_child(_walk)
		_walk.start(course, parts[parts.find("walk") + 1], _put_car, _out_dir)
	return _walk != null


## The streets shut, the town's cars put down anew on what is open, the field on the grid. False:
## the course does not lie on this map.
func _set_grid() -> bool:
	if course == null or course.id != _course_id:
		if _scene != null:
			_scene.queue_free()
			_scene = null
		course = _load_course(_course_id)
		if course.error != "":
			push_error("closed_race: %s" % course.error)
			course = null
			return false
	if _planner == null:
		_planner = RacePlanner.new(graph)
		_cuts = RaceCuts.new()
	_drop_field()
	_close_town()
	_scene.seen_from(_from_above or course.view < 0)
	_lend(_race_view())
	session = Session.new()
	session.lay(course, traffic, _planner, _cuts, Ladder.level_of(settings))
	resets = 0
	race_t = 0.0
	_last_home_t = INF
	var spots := course.grid(rivals + 1)
	var mine: Array = spots[rivals]
	var pc := Ladder.car_class(float(car.top_mult), float(car.accel_mult)) if "top_mult" in car else 0
	var level := Ladder.level_of(settings)
	var who := RaceCast.field(course.field, rivals)
	for k in rivals:
		var at: Array = spots[k]
		var node := RaceCast.car(who[k])
		_beacon.get_parent().add_child(node)
		(node.get_node("beams") as Node3D).visible = tod != null and tod.lit()  # (main switches them only when the lights change)
		var d = traffic.add_node_driver(node, RaceCast.size(who[k]), at[0], at[1], at[2])
		d.paint = RaceCast.paint(who[k])
		d.held = true
		session.enter_racer(d, str(int(RaceCast.table()[who[k]]["club"])), RaceCast.skill(who[k], level), Ladder.CLUB_PACE,
				{"top": Ladder.class_top(0, pc), "dice": hash("closed/%s/%d" % [who[k], randi()]), "from": at[0], "craft": RaceCast.craft(who[k])})
		var lamps := RaceSignals.build(d.size, RaceBody.lamps(d.size), RaceBody.LAMP_SCALE, false)
		lamps.visible = false
		node.get_node("body").add_child(lamps)
		_lamps.append(lamps)
		_bodies.append(RaceBody.new())
	me = session.enter("")
	var pose := course.pose(mine)
	_put_car(pose)
	_good_at = course.along_on(mine[0], mine[2], Vector2.ZERO)
	if bot:
		_ghost = traffic.add_ghost(mine[0], mine[1], mine[2])
		_ghost.held = true
		_ghost_racer = session.add(_ghost, "bot", Ladder.club(3), Ladder.CLUB_PACE, {"top": Ladder.class_top(0, pc), "cuts": false, "from": mine[0]})
		# It looks for a way past as the rivals do.
		session.craft.leave(me.car)
		me.car = session.craft.enter(_ghost, {}, randi())
	session.prepare()
	_scene.set_gate(1)
	_log("grid: %d rivals, lap %.0f m, %d streets shut" % [session.entrants.size() - 1, course.length, course.shut.size()])
	return true


## The view the race is driven in: the course's own camera (closed_courses.json `view`) or, from above, the player's. A
## street-level view kept in the settings is none from above: the fixed one then, for its best times are kept apart. -1: the
## course has no camera of its own, so the player's stays.
func _race_view() -> int:
	if course.view < 0:
		return -1
	if not _from_above:
		return course.view
	var mine := int(settings.camera_view)
	return mine if mine < FollowCamera.VIEW_CHASE else FollowCamera.VIEW_NORMAL


## `view` for the race, or the player's own back (-1).
func _lend(view: int) -> void:
	if view == _lent or not _lend_view.is_valid():
		return
	_lent = view
	_lend_view.call(view)
	var own := view >= 0 and not _from_above
	if "race_view" in hud:
		hud.race_view = own
	if not own and _fcam != null:
		_fcam.look_to = INF


## The script of the course's look, loaded once a run.
func _scenery() -> GDScript:
	if not _scenery_scripts.has(scene_script):
		_scenery_scripts[scene_script] = load(scene_script)
	return _scenery_scripts[scene_script]


## What the race changes in the town, each with its way back (`_open_town`).
func _close_town() -> void:
	if _closed:
		return
	_closed = true
	add_to_group(&"town_closed")  # main.gd keeps the garage shut
	if _scene == null:
		_scene = _scenery().new()
		_scene.name = "ClosedCourse"
		_beacon.get_parent().add_child(_scene)
		_scene.dressed = _dressed
		_scene.build(course, map, Models.material(), _beacon.get_parent(), _ground_mat)
		if _scene.things != null:
			_scene.things.knocked.connect(_on_knocked)
	_scene.show_course(true)
	if _scene.things != null:
		_scene.things.restore()
	if course.quiet and _walkers != null:
		_was["walkers"] = [_walkers.visible, _walkers.process_mode]
		_walkers.visible = false
		_walkers.process_mode = Node.PROCESS_MODE_DISABLED  # nobody sees them walk
	if course.quiet and _life != null:
		_was["life"] = _life.amount
		_life.amount = 0.0
	if course.quiet and _crowds != null:
		_was["crowds"] = _crowds.amount  # nobody stands about in a yard by the course either
		_crowds.amount = 0.0
		_crowds.refresh()
	if course.quiet and "kerb_feel" in car:
		# Between rails the pavement is racing road; its kerbs would brake the player alone (the rivals keep to
		# the lanes).
		_was["kerb"] = car.kerb_feel
		car.kerb_feel = func(_from: Vector2, _to: Vector2, _y: float) -> Vector2: return Vector2.ZERO
	graph.close_streets(course.shut)
	_was.merge({"density": traffic.density, "most": traffic.density_most, "crazy": traffic.crazy_target, "lorries": traffic.lorries.most}, true)
	var most := TRAFFIC_MOST if course.town else 0.0
	traffic.density_most = most
	traffic.density = minf(traffic.density, most)
	traffic.crazy_target = 0
	traffic.lorries.most = 0
	if not course.town:
		_was["patrols"] = traffic.police_target
		traffic.police_target = 0
		if police != null and "off_duty" in police:
			police.off_duty = true
	if police != null and "gentle" in police:
		_was["gentle"] = police.gentle
		police.gentle = true
	traffic.refill()
	_send_off(true)
	traffic.turned_back.connect(_on_turned_back)
	traffic.hop_refused.connect(_on_hop_refused)
	traffic.bumped_driver.connect(_on_bumped)


## The street racers who cruise the town are nobody's to clear (`persistent`): one on a shut street would drive round the
## course for the whole run, against the cars on it. To an open street well away; during the run only out of sight.
func _send_off(all: bool) -> void:
	for d in traffic.drivers().duplicate():
		if d.node == null or d.ghost or d.held or not d.route.is_empty() or not graph.closed.has(d.edge) or (d.visible and not all):
			continue
		if session != null and session.racers.any(func(r: Session.Racer) -> bool: return r.d == d):
			continue
		for attempt in 400:
			var e := randi() % graph.e_a.size()
			var s := (graph.e_s0[e] + graph.e_s1[e]) * 0.5
			if graph.closed.has(e) or graph.e_class[e] > 1 or graph.e_shut[e] < INF or graph.e_s1[e] - graph.e_s0[e] < 20.0 \
					or graph.node_scc[graph.e_a[e]] == 0 or graph.node_scc[graph.e_b[e]] == 0 \
					or graph.point_at(e, s).distance_to(Vector2(car.global_position.x, car.global_position.z)) < SENT_M \
					or not traffic.lane_free(e, 0, s - 3.0, s + 3.0, 6.0):
				continue
			traffic.teleport(d, e, 0, s)
			break


func _open_town() -> void:
	if not _closed:
		return
	_closed = false
	remove_from_group(&"town_closed")
	_scene.show_course(false)
	_lend(-1)
	if _was.has("walkers"):
		_walkers.visible = _was["walkers"][0]
		_walkers.process_mode = _was["walkers"][1]
		_was.erase("walkers")
	if _was.has("life"):
		_life.amount = _was["life"]
		_was.erase("life")
	if _was.has("crowds"):
		_crowds.amount = _was["crowds"]
		_was.erase("crowds")
		_crowds.refresh()
	if _was.has("kerb"):
		car.kerb_feel = _was["kerb"]
		_was.erase("kerb")
	graph.open_streets()
	traffic.density_most = _was["most"]
	if _was.has("patrols"):
		traffic.police_target = _was["patrols"]
		if police != null and "off_duty" in police:
			police.off_duty = false
		_was.erase("patrols")
	traffic.density = _was["density"]
	traffic.crazy_target = _was["crazy"]
	traffic.lorries.most = _was["lorries"]
	if _was.has("gentle"):
		police.gentle = _was["gentle"]
	traffic.refill()
	traffic.turned_back.disconnect(_on_turned_back)
	traffic.hop_refused.disconnect(_on_hop_refused)
	traffic.bumped_driver.disconnect(_on_bumped)


func _on_turned_back(d) -> void:
	if session != null:
		session.turned_back(d)


func _on_hop_refused(d) -> void:
	if session != null:
		session.hop_refused(d)


## The player ran into rival `d`: it says so (its horn is traffic_manners.gd's).
func _on_bumped(d) -> void:
	if session == null:
		return
	for r in session.racers:
		if r.d == d and not r.home:
			r.sig.struck()


## The field off the road: the cars back to the pool.
func _drop_field() -> void:
	if session == null:
		return
	session.end()
	for r in session.racers:
		r.d.held = false
		r.d.persistent = false
		traffic.remove(r.d)
		if r.d.node != null:
			r.d.node.queue_free()
			r.d.node = null
	_lamps.clear()
	_bodies.clear()
	if _ghost != null:
		car.collision_mask = _was.get("mask", car.collision_mask)
	_ghost = null
	_ghost_racer = null
	session = null
	me = null
	hud.set_quest_dots(PackedVector2Array(), PackedColorArray())


func _count_down() -> void:
	var n := int((_stage_t - FADE) / COUNT_STEP)
	if _stage_t < FADE or n == _count:
		return
	_count = n
	if n < COUNT_FROM:
		hud.show_banner(str(COUNT_FROM - n), GOLD)
		hud.cue("count")
		return
	var go := _say("go")
	hud.show_banner(Lang.pick(go[0], go[1]), GOLD)
	hud.cue("go")
	Access.buzz(80, 0.7)
	for r in session.racers if session != null else []:
		r.d.held = false
		session.start(r)
	race_committed.emit()
	_go_to(Stage.RACE)
	_tick_t = 0.0
	_still_t = 0.0
	_moved = false
	_off_t = 0.0
	_wrong_t = 0.0
	_aim()


## The arrow, the ring and the lit gate on the end of the leg the player drives: on the way out of the
## corner, not in the middle of the crossroads, where the road guide took whichever street was nearest
## for the goal and sent the player left into a shut one. The last leg ends on the line itself.
func _aim() -> void:
	var last := me.leg >= course.legs() - 1
	var at := course.pose(course.spot(course.leg_end(me.leg) + (0.0 if last else AIM_PAST))).origin
	set_target(Vector2(at.x, at.z), false, Vector3.INF, 8.0)
	_scene.set_gate(me.leg % course.gate_nodes.size() + 1 if not last else 0)


func _race_frame(dt: float) -> void:
	race_t += dt
	session.plan_tick(false)
	session.advance(race_t)
	if bot and _ghost_racer != null and _ghost_racer.home and _ghost.arrived:
		session.roll_on(_ghost_racer)  # over the line, as the rivals go
	match session.drive(me, car.global_position, car.global_rotation.y):
		"gate":
			hud.cue("checkpoint")
			_aim()
		"lap":
			_lap_said()
			_measured()
		"home":
			_measured()
			_over_line()
			return
	if hud.has_method("hide_banner") and _stage_t > GO_SHOWN and _count >= 0:
		_count = -1
		hud.hide_banner()
	session.signals(dt, true)
	for k in _lamps.size():
		var r := session.entrants[k].racer
		var lit: bool = not r.home and r.d.visible
		_lamps[k].visible = lit
		if lit:
			RaceSignals.show(_lamps[k], r.sig)
			(r.d.node.get_node("body") as Node3D).transform = _bodies[k].pose(r.d, r.d.size.x * 0.5, r.sig.yaw, dt)
	_care(dt)
	_tick_t -= dt
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	# The effort is worked out five times a second (race_session.gd), the words ten.
	if int(race_t / TICK) % 2 == 0:
		session.rank(me.left)
	_place = session.place_now(me)
	_show_status()
	_dots()
	if _last_home_t == INF and session.entrants.all(func(x: Session.Entrant) -> bool: return x == me or x.home):
		_last_home_t = race_t
	if race_t - _last_home_t > LATE:
		_result(true)


func _lap_said() -> void:
	var t := me.laps[-1] - (me.laps[-2] if me.laps.size() > 1 else 0.0)
	var w := _say("last_lap" if me.laps.size() + 1 == course.laps else "lap")
	hud.toast("%s · %s" % [w[0], clock_words(t)], "%s · %s" % [w[1], clock_words(t)], MessagesScript.ALERT)
	_log("lap in %.1f s" % t)


## Stuck, off the course, the wrong way: what helps the player back.
func _care(dt: float) -> void:
	if bot:
		return
	car.stalled = 0.0  # the race has its own way back: no tow truck offered over it (stuck_offer.gd)
	var p := Vector2(car.global_position.x, car.global_position.z)
	var off := course.from_loop(p)
	var v := Vector2(car.vel.x, car.vel.z)
	if off < 0.0:
		_good_at = _metres()
	_moved = _moved or v.length() > STUCK_V * 2.0
	_still_t = _still_t + dt if _moved and v.length() < STUCK_V else 0.0
	if _still_t > STUCK:
		var w := _say("reset")
		hud.show_pill(str(w[0]), str(w[1]), pill)
	elif _still_t == 0.0 and hud.pill_shown(pill):
		hud.hide_pill()
	_off_t = _off_t + dt if off > LOST_M else 0.0
	if _off_t > LOST_T:
		_reset()
		return
	var against := v.length() > 4.0 and v.normalized().dot(_way_driven()) < -0.5
	_wrong_t = _wrong_t + dt if against else 0.0
	if (_wrong_t > WRONG_T) != _wrong_shown:
		_wrong_shown = not _wrong_shown
		if _wrong_shown:
			var w := _say("wrong_way")
			hud.show_banner(Lang.pick(w[0], w[1]), LOST)
		else:
			hud.hide_banner()


## How far round the player is (m), and the way driven there.
func _metres() -> float:
	return me.at


func _way_driven() -> Vector2:
	var here := course.spot(me.at)
	return graph.direction(here[0], here[2])


## The car back on the course where it last was, or the first free lane behind that.
func _reset() -> void:
	resets += 1
	_still_t = 0.0
	_moved = false  # the car stands: nothing to offer until it has driven again
	_off_t = 0.0
	_wrong_t = 0.0
	_veil.modulate.a = 1.0
	_veil_on(0.0)
	var to := course.spot(_good_at)
	for back in range(0, 60, 6):
		var found := false
		for lane in graph.e_lanes[course.spot(_good_at - back)[0]]:
			var s := course.spot(_good_at - back, lane)
			if traffic.lane_free(s[0], s[1], s[2] - 3.0, s[2] + 3.0, 4.0):
				to = s
				found = true
				break
		if found:
			break
	var pose := course.pose(to)
	_put_car(pose)
	_log("reset %d at %.0f m" % [resets, _good_at])


func _put_car(pose: Transform3D) -> void:
	var p := pose.origin
	_place_car.call(Vector3(p.x, _ground(Vector2(p.x, p.z)), p.z), pose.basis.get_euler().y)


func _show_status() -> void:
	var list := session.order()
	var i := list.find(me)
	var v := maxf(float(car.forward_speed) if "forward_speed" in car else 0.0, 12.0)
	var gap := ""
	var now := ["alone", null]
	if i > 0:
		now = ["ahead", list[i - 1]]
		gap = _gap_box(session.gap(me, list[i - 1], v), "+")
	elif list.size() > 1:
		now = ["behind", list[1]]
		gap = _gap_box(session.gap(me, list[1], v), "−")
	# Door to door nobody is ahead or behind, and 0.1 s says nothing.
	for o: int in [i - 1, i + 1]:
		if o >= 0 and o < list.size() and absf(session.gap(me, list[o], v)) < (LEVEL_OUT if _told == ["level", list[o]] else LEVEL_S):
			now = ["level", list[o]]
			break
	var hint := _hint_line(now, i, list, v)
	status("%s · %d/%d" % [Lang.pick(str(course.name[0]), str(course.name[1])).to_upper(), mini(me.laps.size() + 1, course.laps), course.laps],
			clock_words(race_t), gap,
			hint, 0.0, GOLD, Lang.place_badge(_place, list.size()), {}, true)


## The words for `now` ([word, rival]), or still those for the last one while they are true and not yet read.
func _hint_line(now: Array, i: int, list: Array, v: float) -> Array:
	var o: Session.Entrant = _told[1]
	var at := list.find(o)
	var true_yet: bool = at >= 0 and (at < i if _told[0] == "ahead" else at > i if _told[0] == "behind" else absf(session.gap(me, o, v)) < 1.0)
	if now != _told and (not true_yet or race_t - _told_at > HINT_HOLD or race_t < _told_at):
		_told = now
		_told_at = race_t
		o = now[1]
	match str(_told[0]):
		"alone":
			return _say("alone")
		"level":
			var w := _say("level")
			var who := racer_name(o)
			return [str(w[0]) % who[0], str(w[1]) % who[1]]
	return _gap_words(str(_told[0]), o, session.gap(me, o, v))


## The gap for the status box, which stays when the hint line has gone: "+1.3 s" to the car ahead, "−0.8 s" for the
## leader, to the car behind.
func _gap_box(s: float, sign: String) -> String:
	var t := "%.1f" % absf(s)
	return "%s%s s" % [sign, Lang.pick(t.replace(".", ","), t)]


func _gap_words(key: String, o: Session.Entrant, s: float) -> Array:
	var w := _say(key)
	var who := racer_name(o)
	return [str(w[0]) % [who[0], ("%.1f" % absf(s)).replace(".", ",")], str(w[1]) % [who[1], "%.1f" % absf(s)]]


func racer_name(x: Session.Entrant) -> Array:
	return _say("you") if x == me else DialogueTable.words("night_meet", "rival_%s" % x.name)


func _dots() -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for k in session.entrants.size() - 1:
		var x := session.entrants[k]
		if not x.home:
			pts.append(Vector2(x.racer.d.pos.x, x.racer.d.pos.z))
			cols.append(x.racer.d.paint)
	hud.set_quest_dots(pts, cols)


## 1:23.4
static func clock_words(t: float) -> String:
	var tenths := roundi(t * 10.0)
	return "%d:%02d.%d" % [tenths / 600, tenths / 10 % 60, tenths % 10]


## Over the line: the place in the banner while the car rolls on, then the result.
func _over_line() -> void:
	_go_to(Stage.HOME)
	_clear_race()
	var at := session.order().find(me)
	var w := _placed(at, false)
	hud.show_banner(Lang.pick(w[0], w[1]), GOLD if at == 0 else LOST)
	hud.cue("win" if at == 0 else "fail")
	Access.buzz(80, 0.7)


## The race's own words off the screen.
func _clear_race() -> void:
	hud.hide_banner()
	hud.hide_pill()
	hide_status()
	clear_target()
	_wrong_shown = false


func _placed(at: int, late: bool) -> Array:
	var w := _say("won" if at == 0 and not late else ("late" if late else "placed"))
	return [str(w[0]) % (at + 1), str(w[1]) % (at + 1)] if at > 0 and not late else [str(w[0]), str(w[1])]


func _result(late: bool) -> void:
	_go_to(Stage.RESULT)
	_clear_race()
	var list := session.order()
	var at := list.find(me)
	var rows: Array[String] = []
	for i in list.size():
		var x := list[i]
		var who := racer_name(x)
		var t := session.estimate(x)
		var time := "—" if x == me and late else ("%s%s" % ["" if x.home else "~", clock_words(t)])
		rows.append("%d. %s  %s" % [i + 1, Lang.pick(who[0], who[1]), time])
	var best := INF
	for i in me.laps.size():
		best = minf(best, me.laps[i] - (me.laps[i - 1] if i > 0 else 0.0))
	var foot := _say("best_lap")
	var table := "\n".join(rows)
	var body: Array[String] = [table, table]
	if best < INF and course.laps > 1:
		for i in 2:
			body[i] += "\n%s %s" % [foot[i], clock_words(best)]
	var title := _placed(at, late)
	var buttons := PackedStringArray(["%s|%s" % _say("again")])
	if course.view >= 0:
		buttons.append("%s|%s" % _say("see_behind" if _from_above else "see_above"))
	buttons.append("OK")
	_receipt(0, 0, "won" if at == 0 and not late else "lost", Result.NONE)
	show_card(title, body, buttons, 0.0, false,
			GOLD if at == 0 and not late else LOST)
	if late:
		hud.cue("fail")
	print("closed race: %s, place %d of %d in %.1f s, laps %s, %d resets, field %s" % ["late" if late else "home", at + 1, list.size(), race_t,
			str(me.laps.map(func(t: float) -> float: return snappedf(t, 0.1))), resets,
			", ".join(list.map(func(x: Session.Entrant) -> String: return "%s %.1f" % [racer_name(x)[1], session.estimate(x)]))])


func _card_pressed(index: int) -> void:
	var other := index == 1 and course.view >= 0
	if index > 0 and not other:
		finish()
		return
	# The same lap in the other view: the grid's `_lend` turns the camera behind the veil.
	_from_above = _from_above != other
	attempt.emit("rerun", {})
	commit_run("retry")
	_begin()


## The test's driver leaves after one race.
func _auto_button() -> int:
	return 2 if course.view >= 0 else 1


## The play stats tell the courses and the two views apart, each lap taken a run of its own.
func attempt_name() -> String:
	return "%s_%s%s" % [tag, _course_id, "_above" if _from_above else ""]


func grounded() -> Array:
	return _say("busy")


## No look at each new gate from above, as for the other races (main.gd `_new_target`).
func target_source() -> String:
	return "race"


## The gate ahead is driven through and the line crossed at speed: no help with braking there (StopAssist).
func stop_spot() -> Vector3:
	return Vector3.INF


## The pause menu's tow truck: back on the course, not onto the nearest lane.
func recover_player() -> bool:
	if stage == Stage.RACE:
		_reset()
	return stage != Stage.NONE


func _can_abort() -> bool:
	return stage == Stage.RACE


func _quit_words() -> Array:
	return _say("quit")


## However it ends: the town open again, under a blink of the veil.
func _ended() -> void:
	stage = Stage.NONE
	hud.hide_banner()
	if hud.pill_shown(pill):
		hud.hide_pill()
	_wrong_shown = false
	_drop_field()
	if _closed:
		_veil.modulate.a = 1.0
		_veil_on(0.0)
		_open_town()
	else:
		_veil_on(0.0)


func _exit_tree() -> void:
	if graph != null and _closed:
		graph.open_streets()


## --closed-race=bot: the car goes where its driver is.
func drive_player() -> bool:
	if _ghost == null:
		return false
	if not _was.has("mask"):
		_was["mask"] = car.collision_mask
	car.collision_mask = 0
	car.global_position = _ghost.pos
	car.rotation.y = _ghost.yaw
	car.vel = Vector3(-sin(_ghost.yaw), 0.0, -cos(_ghost.yaw)) * _ghost.v
	car.throttle = 0.0
	car.braking = false
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()
	return true
