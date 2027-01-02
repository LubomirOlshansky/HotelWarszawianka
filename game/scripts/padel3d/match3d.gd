extends CanvasLayer
## The 3D padel match on screen: owns the simulation's clock, the 3D world, the camera and the HUD,
## and turns what the player does into commands. Its own World3D, so nothing of the city is drawn
## or lit with it; free the node and everything goes. The simulation (match_sim.gd) never sees a
## node: it runs at 120 Hz whatever the frame rate, and what you see is blended between two ticks.
##
## With `menus` in its info it is a whole evening at the club: the title over the live court, the
## menus (menus.gd), an introduction, the match, pause, replays and the result. `stage` says which of
## these is on; only &"play" runs the simulation.

## A match has been played to its end: the same numbers as `done`, once for every match.
signal finished(games_us: int, games_them: int, stats: Dictionary)
## A setting, confirmed difficulty, or record should be kept.
signal keep(key: String, value: Variant)
## A match or a selected practice starts. The first-time lesson has its own lifecycle.
signal began(mode: StringName, level: int)
## A game ended and the match goes on.
signal game(state: Dictionary)
## The player goes back to the city (or a single match is over).
signal done(games_us: int, games_them: int, stats: Dictionary)

const Sim := preload("res://scripts/padel3d/match_sim.gd")
const Court := preload("res://scripts/padel3d/court.gd")
const Follow := preload("res://scripts/padel3d/follow_camera.gd")
const Controls := preload("res://scripts/padel3d/controls.gd")
const Hud := preload("res://scripts/padel3d/match_hud.gd")

const TICK := 1.0 / 120.0
## The most ticks one frame may catch up: after a hitch the match slows instead of jumping.
const MAX_TICKS := 12
## The timing bar covers the last BAR_TICKS before contact; its lime zone is where a release counts
## as clean, so it moves with the stroke: a volley is let go later than a smash.
const BAR_TICKS := 108.0
## "Hit now" comes this long before the best release.
const CUE_TICKS := 29
## The steady player's rest between two shots, in ticks so that it plays alike at any frame rate.
const AUTO_WAIT := 90
## The winners raise an arm this long after the point.
const CHEER_AFTER := 22
## Holding the button is answered with "release" only this close to the contact.
const RELEASE_TICKS := 30
## The receiver calls the ball this many ticks after the hit (0.18 s, as measured in Costa).
const CALL_TICKS := 22
const POINT_WORDS := ["0", "15", "30", "40"]
## Your side in the game's own gold (ui_kit.gd): the ring under you, your partner's calls, the goal.
const LIME := Color("#ffd23f")
const Athlete := preload("res://scripts/padel3d/athlete.gd")
const Cast := preload("res://scripts/padel3d/cast.gd")
const Crowd := preload("res://scripts/padel3d/crowd.gd")
const Guest := preload("res://scripts/padel3d/guest3d.gd")
const Venue := preload("res://scripts/padel3d/venue.gd")
const Deska := preload("res://scripts/padel3d/venue_deska.gd")
const Palety := preload("res://scripts/padel3d/venue_palety.gd")
const CONTACT := preload("res://shaders/padel3d_contact.gdshader")
const Metrics := preload("res://scripts/padel3d/metrics.gd")
const Motion := preload("res://scripts/padel3d/motion.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Sound := preload("res://scripts/padel3d/sound3d.gd")
const Access := preload("res://scripts/access.gd")
const Menus := preload("res://scripts/padel3d/menus.gd")
const Show := preload("res://scripts/padel3d/show_camera.gd")
const Replay := preload("res://scripts/padel3d/replay3d.gd")
const Tally := preload("res://scripts/padel3d/tally.gd")
const Drill := preload("res://scripts/padel3d/drill.gd")
const Lesson := preload("res://scripts/padel3d/lesson.gd")
const Fx := preload("res://scripts/padel3d/fx3d.gd")
const Pairs := preload("res://scripts/padel_pairs.gd")
const Power := preload("res://scripts/padel_power.gd")
## You and your partner; the two across the net come from padel_pairs.gd.
const PLAYERS: Array[String] = ["alex", "kuba"]
## The ball is drawn this much bigger than it is: on a phone a real one is two pixels at the far end.
const BALL_SIZE := 1.7
const BALL_NEAR := 11.0
## The world holds its breath for a moment on a hard clean contact, longer on a PETARDA (seconds)...
const STOP_SWEET := 0.035
const STOP_BLAST := 0.085
## ...and runs slowly for a moment after the shot that decided a game.
const DRAMA_PACE := 0.35
const DRAMA_SECONDS := 0.55
## How the four take a stolen ball.
const BOAR_MOODS: Array[StringName] = [&"head_hands", &"shrug", &"belly", &"tantrum"]
## How far the camera jumps on a PETARDA, metres.
const SHAKE := 0.085
## Reactions start this many ticks after a point.
const EMOTE_AFTER := 14
## Where a serve meets the racket, from the feet: right, up, forward.
const SERVE_REACH := Vector3(0.52, 0.61, 0.48)
## Where you stand on the title, with your back to the camera.
const TITLE_SPOT := Vector3(1.5, 0.0, 8.2)
const VIEWS: Array[StringName] = [&"follow", &"broadcast", &"competitive"]
const PRACTICE: Array[StringName] = [&"practice", &"target", &"lesson"]
const COMPETITIVE: Array[StringName] = [&"story", &"cup", &"quick", &"tiebreak", &"full"]
const SPEEDS: Array[float] = [0.6, 0.3, 1.0]
## "Slow first 3 returns": time runs at this rate while the ball comes to you.
const SLOW := 0.62
const SLOW_TICKS := 84
## The result follows the last point by this long.
const RESULT_AFTER := 0.5
## A real match shows its winners up close for this long before the result (s).
const PODIUM := 1.8

## mode, seed, level (0..2), names_us, names_them, words, touch, auto_play, indoor, quality, stay_on (a
## test run keeps playing when its window loses focus), menus (start at the title), story (one match
## with its introduction and result, no rematch), story_picker, preferred_level, fixed_venue,
## settings, best_target, streaks.
var info := {}
var stage: StringName = &"play"
var mode: StringName = &"quick"
var sim: Sim
var paused := false
var auto_play := false
var log_on := false
var tally := Tally.new()
var settings := {"move_assist": 1.0, "aim_assist": 1.0, "slow_start": false, "camera": &"follow",
	"guide": true, "sound": true, "voices": true, "haptics": true, "intro": true, "camera_fx": true, "lesson": false, "swipe_seen": false,
	"petarda_seen": false}
## The first-time lesson while it runs (lesson.gd), the last shot released for it, and when its
## "ready" card gives way to what comes next.
var _lesson: Lesson = null
var _lesson_ends := -1.0
var _lesson_asked := false
## The match waiting for the lesson. The lesson has its own simulator and difficulty.
var _requested_mode: StringName
var _requested_level: int

var metrics: Metrics
var _view: SubViewport
var _court: Court
var _cam: Camera3D
var _follow: Follow
var _controls: Controls
var _hud: Hud
var _menus: Menus
var _show := Show.new()
var _replay := Replay.new()
var _drill: Drill
var _venue_nodes: Array[Node] = []
var _machine: MeshInstance3D
var _goal: MeshInstance3D
## The dashed ring on the far court where the swipe under the finger would land.
var _aim_spot: MeshInstance3D
var _stage_t := 0.0
var _title_view := 0
## The replay on show, where it is, and the stage it goes back to.
var _take: Replay.Take
var _take_t := 0.0
var _take_speed := 0
var _take_view := 0
var _take_on := true
var _back_to: StringName = &"pause"
var _point_hits := 0
## The pair that won the last point.
var _cheers := -1
## How happy the stands still are about the last point (crowd.gd), and where they look.
var _joy := 0.0
## The boar that runs in now and then, and whether she was seen in this point.
var _guest: Guest
var _visited := false
var _seen := Vector3.ZERO
var _matches := 0
var _streaks: Array = [0, 0, 0]
var _best_target := 0
## Where the cup stands (padel_pairs.gd), and the pair across the net in this match: its place in
## the list, or -1 when whoever opened the court named its own rivals (Kuba's match).
var _cup := {}
var _pair := -1
## The round the finished cup match was, and whether it was won with it (for the result).
var _round := 0
## The flame was tapped: the next hard hit is asked to be a PETARDA.
var _armed := false
var _fx: Fx
var _moves: Motion
var _cast: Array[String] = []
## Seconds the world still stands still, and still runs slowly.
var _stop := 0.0
var _drama := 0.0
var _shake := 0.0
var _shake_t := 9.0
## What each player shows between points, and the tick it began.
var _emotes: Array[StringName] = [&"", &"", &"", &""]
var _last_struck := {}
## Returns you have made with "slow first 3 returns" on, and how fast time runs now.
var _eased := 0
var _pace := 1.0
## The small zoom when you hit: how strong, and for how long it has run.
var _punch := 0.0
var _punch_t := 9.0
## The command given to the simulation, with the stick turned to the court's own axes.
var _command := {}
var _athletes: Array[Athlete] = []
## What each of the game's levels gives the court: megapixels drawn, edge smoothing, texture
## sharpness, sun shadows (Low keeps the soft spots under the feet). The shadow map's size and
## softness are the game's own (main.gd sets them for the level), and so is Low's 30 fps.
const LOOK: Array[Dictionary] = [
	{"pixels": 0.7, "msaa": Viewport.MSAA_DISABLED, "aniso": Viewport.ANISOTROPY_2X, "shadows": false},
	{"pixels": 1.0, "msaa": Viewport.MSAA_2X, "aniso": Viewport.ANISOTROPY_2X, "shadows": true},
	{"pixels": 1.6, "msaa": Viewport.MSAA_2X, "aniso": Viewport.ANISOTROPY_4X, "shadows": true},
	{"pixels": 4.0, "msaa": Viewport.MSAA_4X, "aniso": Viewport.ANISOTROPY_8X, "shadows": true},
	{"pixels": 8.0, "msaa": Viewport.MSAA_4X, "aniso": Viewport.ANISOTROPY_16X, "shadows": true},
]

var _ball: MeshInstance3D
var _contacts: MultiMesh
var _ring: MeshInstance3D
var _mark: MeshInstance3D
var _clock := 0.0
## The phase in the last drawn frame: a new point puts everyone in place.
var _shown_phase: StringName = &""
var _was_ball := Vector3.ZERO
var _was_at: Array[Vector2] = []
var _over_for := -1.0
## The ends as drawn: +1 when our pair stands at +z.
var _ends := 1
## Pictures drawn since the pause; a paused court is drawn until it has settled, then left alone.
var _still := 0
## The hit hint teaches the first few balls only.
var _hints_left := 8
var sound: Sound
## The tick at which the receiver calls the ball, -1 for none.
var _call_at := -1
var _foot_up: Array[bool] = [false, false, false, false, false, false, false, false]
var _auto_seq := 0
var _wall := false
var _wall_hit := -1
var _wall_to := -1
var _auto_at := -AUTO_WAIT


func enter(match_info: Dictionary) -> void:
	var started := Time.get_ticks_usec()
	info = match_info
	if info.get("measure", false):
		metrics = Metrics.new()
	auto_play = bool(info.get("auto_play", false))
	settings.merge(info.get("settings", {}) as Dictionary, true)
	_best_target = int(info.get("best_target", 0))
	_streaks = (info.get("streaks", _streaks) as Array).duplicate()
	_cup = (info.get("cup", {}) as Dictionary).duplicate()
	_requested_mode = StringName(info.get("mode", &"quick"))
	_requested_level = clampi(int(info.get("level", 0)), 0, 2)
	mode = _requested_mode
	layer = 60
	# Everything here is placed every frame, already blended between two ticks; the project's own
	# smoothing on top would show it a step late.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sim = Sim.new(&"quick", 1, 0)
	_build()
	for key: String in settings:
		_apply(key, settings[key])
	if info.has("resume"):
		var resume: Dictionary = info["resume"]
		_begin(StringName(str(resume["mode"])), int(resume.get("level", _requested_level)))
	elif info.get("story_picker", false):
		_set_stage(&"title")
		_menus.show_screen(&"difficulty", {"us": _us(), "them": _them()})
	elif _first_time():
		_begin(&"lesson", 0)
	elif info.get("menus", false):
		_go_title()
	else:
		_begin(_requested_mode, _requested_level)
	if metrics != null:
		metrics.mark("construction", started)


## A new match (or practice): fresh simulation, numbers and replay, then the introduction.
func _begin(kind: StringName, level: int) -> void:
	mode = kind
	level = clampi(level, 0, 2)
	var practice := kind in PRACTICE
	var rules: StringName = &"practice" if practice else (&"quick" if kind == &"cup" else kind)
	sim = Sim.new(rules, int(info.get("seed", 1)) + _matches * 101, level)
	_choose_pair()
	_matches += 1
	_armed = false
	_stop = 0.0
	_drama = 0.0
	_shake_t = 9.0
	_last_struck = {}
	_emotes.fill(&"")
	_fx.clear()
	_fx.prewarm()
	_guest.reset(sim.seed_value)
	_visited = false
	var numbers: Dictionary = (info.get("resume", {}) as Dictionary).get("tally", {})
	_pick_up()
	if kind != &"lesson":
		began.emit(kind, level)
	tally = Tally.new()
	tally.restore(numbers)
	_drill = null
	_lesson = Lesson.new(_lesson_course()) if kind == &"lesson" else null
	_lesson_ends = -1.0
	if kind == &"target":
		sim.practice_balls = Drill.BALLS
		_drill = Drill.new()
		_drill.level = level
	if _lesson != null:
		sim.practice_balls = 100000
	_replay.forget()
	_replay.start()
	paused = false
	_clock = 0.0
	_over_for = -1.0
	_call_at = -1
	_hints_left = 0 if _lesson != null else 8
	_eased = 0
	_pace = 1.0
	_punch_t = 9.0
	_shown_phase = &""
	_controls.reset()
	_hud.let_go()
	_ends = sim.score.ends
	sound.clear()
	sound.hold(false)
	_snapshot()
	for i in 4:
		_athletes[i].visible = sim._active(i)
	_machine.visible = practice
	_hud.set_counts([])
	_show_lesson()
	if kind == &"training":
		_hud.set_names(_word("you", "You"), str(Pairs.pair(maxi(_pair, 0))["names"][0]))
	else:
		# The scoreboard has room for the first names alone.
		_hud.set_names(_us(), _them().replace("Pani ", "").replace("Pan ", ""))
	_show_score()
	_follow.end = sim.side_of(0)
	_follow.cut()
	if settings["intro"] and not practice and (info.get("menus", false) or info.get("story", false)):
		_set_stage(&"intro")
		var card := {"venue": _venue_key(), "mode": kind, "us": _us(), "them": _them()}
		if kind == &"cup":
			card["round"] = _round
		_menus.show_screen(&"intro", card)
	else:
		_play()


## Who stands across the net: the cup's round, the pair of a match picked up again, Kuba's own two,
## or the pairs in turn. They bring their way of playing with them, and their own faces.
func _choose_pair() -> void:
	_round = clampi(int(_cup.get("round", 0)), 0, Pairs.FINAL)
	if info.has("names_them"):
		_pair = -1
	elif mode == &"cup":
		_pair = _round
	else:
		_pair = posmod(int((info.get("resume", {}) as Dictionary).get("pair", int(info.get("seed", 1)) + _matches)), Pairs.PAIRS.size())
	if _pair >= 0:
		sim.set_rivals(Pairs.pair(_pair)["d3"])
	sim.power_on = mode in COMPETITIVE or mode == &"training"
	_recast()


## Puts the right people on the court, and builds only those who changed.
func _recast() -> void:
	var names: Array[String] = []
	names.assign(info.get("players", PLAYERS + (Pairs.pair(maxi(_pair, 0))["players"] as Array)))
	for i in 4:
		if i < _cast.size() and _cast[i] == names[i]:
			continue
		var a := Athlete.new()
		_view.add_child(a)
		a.setup(names[i], _moves)
		if i < _athletes.size():
			_athletes[i].queue_free()
			_athletes[i] = a
		else:
			_athletes.append(a)
	_cast = names
	_replay.setup(_athletes)


## The games of a match the app was closed on: the same score, server and ends as then.
func _pick_up() -> void:
	if not info.has("resume"):
		return
	var r: Dictionary = info["resume"]
	info.erase("resume")
	sim.resume(Vector2i(int(r["games"][0]), int(r["games"][1])), Vector2i(int(r["sets"][0]), int(r["sets"][1])),
			int(r.get("served", -1)), int(r.get("ends", 0)))


## Everything a match needs to go on from its last finished game, in plain values for the save.
func _open_match() -> Dictionary:
	var s: RefCounted = sim.score
	return {"mode": str(mode), "level": sim.difficulty, "games": [s.games.x, s.games.y], "sets": [s.sets.x, s.sets.y],
		"served": s.service_game, "ends": s.ends, "tally": tally.saved(), "pair": _pair}


## What a finished match is worth as the club's first-to-two: the winner's two games, and one for the
## other pair if it got at least half as far.
func worth() -> Vector2i:
	var s: RefCounted = sim.score
	if mode == &"story":
		return s.games
	var got: Vector2i = s.points if mode == &"tiebreak" else s.sets if mode == &"full" else s.games
	var lost := 1 if 2 * got[1 - s.winner] >= got[s.winner] else 0
	return Vector2i(2, lost) if s.winner == 0 else Vector2i(lost, 2)


func _play() -> void:
	_set_stage(&"play")
	_menus.show_screen(&"none")
	_follow.cut()
	if not mode in PRACTICE:
		sound.umpire(&"play", 0.1)


func _us() -> String:
	return str(info.get("names_us", "%s / %s" % [_word("you", "You"), _partner()]))


func _them() -> String:
	return str(info.get("names_them", Menus.pair_names(Pairs.pair(maxi(_pair, 0)))))


func _venue_key() -> StringName:
	return &"palety" if info.get("indoor", false) else &"deska"


func _go_title() -> void:
	sim = Sim.new(&"quick", 1, 0)
	mode = &"cup"
	_choose_pair()
	_fx.clear()
	_guest.reset(0)
	_emotes.fill(&"")
	_ends = sim.score.ends
	_snapshot()
	paused = false
	sound.clear()
	sound.hold(false)
	_shown_phase = &""
	for a in _athletes:
		a.visible = true
		a.scared = false
	_machine.visible = false
	_set_stage(&"title")
	_show_title()


func _show_title() -> void:
	var key: String = ["", "view_sideline", "view_club"][_title_view]
	_menus.show_screen(&"title", {"view": "" if key == "" else _menus.words(key)})


func _set_stage(to: StringName) -> void:
	stage = to
	_stage_t = 0.0
	_hud.visible = (to == &"play" or to == &"pause") and not info.get("reel", false)


## The game's quality level (tiers.gd), Low to Max.
func _level() -> int:
	return clampi(int(info.get("quality", 2)), 0, LOOK.size() - 1)


## Draws the court at the level's share of the screen's pixels; the HUD is always at full size.
func _fit_view() -> void:
	var px := get_viewport().get_visible_rect().size * get_viewport().get_screen_transform().get_scale()
	var most: float = LOOK[_level()].pixels
	_view.scaling_3d_scale = clampf(sqrt(most * 1e6 / maxf(px.x * px.y, 1.0)), 0.4, 1.0)
	print("padel3d view: screen %dx%d, view %dx%d, 3D scale %.2f, mode %d" % [px.x, px.y, _view.size.x, _view.size.y, _view.scaling_3d_scale, _view.scaling_3d_mode])


func _build() -> void:
	var started := Time.get_ticks_usec()
	var box := SubViewportContainer.new()
	box.stretch = true
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.msaa_3d = LOOK[_level()].msaa
	_view.anisotropic_filtering_level = LOOK[_level()].aniso
	box.add_child(_view)
	if metrics != null:
		RenderingServer.viewport_set_measure_render_time(_view.get_viewport_rid(), true)
		metrics.mark("viewport", started)
	_dress()
	var step := Time.get_ticks_usec()
	_moves = Motion.new()
	if metrics != null:
		step = metrics.mark("motion", step)
	_pair = clampi(int(_cup.get("round", 0)), 0, Pairs.FINAL)
	_recast()
	if metrics != null:
		step = metrics.mark("athletes", step)
	var ball := SphereMesh.new()
	ball.radius = 0.0335
	ball.height = 0.067
	ball.radial_segments = 12
	ball.rings = 6
	_ball = _mesh(ball, Color("#e6ff3c"), true)
	_ball.scale = Vector3.ONE * BALL_SIZE
	_guest = Guest.new(_ball)
	_view.add_child(_guest)
	_fx = Fx.new()
	_view.add_child(_fx)
	_contacts = MultiMesh.new()
	RenderingServer.multimesh_set_physics_interpolated(_contacts.get_rid(), false)
	_contacts.transform_format = MultiMesh.TRANSFORM_3D
	_contacts.use_colors = true
	var spot := PlaneMesh.new()
	_contacts.mesh = spot
	_contacts.instance_count = 9
	var spots := MultiMeshInstance3D.new()
	spots.multimesh = _contacts
	var dark := ShaderMaterial.new()
	dark.shader = CONTACT
	spots.material_override = dark
	spots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_view.add_child(spots)
	_ring = _torus(0.44, 0.475, LIME)
	_mark = _torus(0.19, 0.22, Color("#fcfcf4"))
	_mark.mesh = _two_rings(_mark.mesh, 0.62)
	_cam = Camera3D.new()
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_cam.near = 0.1
	_cam.far = 400.0
	_view.add_child(_cam)
	_cam.make_current()
	_machine = _build_machine()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.004
	_goal = _mesh(disc, Color(LIME, 0.5), true)
	_goal.visible = false
	_aim_spot = _mesh(_dashes(0.52, 0.90, 8), Color(Hud.SWING_BG, 1.0), true)
	_aim_spot.visible = false
	_follow = Follow.new()
	_controls = Controls.new()
	if metrics != null:
		step = metrics.mark("props_camera_controls", step)
	_hud = Hud.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	if info.has("touch"):
		_hud.touch_ui = info["touch"]
	add_child(_hud)
	if metrics != null:
		step = metrics.mark("hud", step)
	_menus = Menus.new()
	if info.has("touch"):
		_menus.touch_ui = info["touch"]
	_menus.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_menus)
	_menus.setup({"venue": _venue_key(), "fixed_venue": info.get("fixed_venue", false), "quality": _level(),
		"settings": settings, "best_target": _best_target, "streak": _streaks[0],
		"preferred_level": info.get("preferred_level", 0), "cup": _cup})
	_menus.chosen.connect(_on_menu)
	if metrics != null:
		step = metrics.mark("menus", step)
	_hud.set_words(_hud_words())
	if metrics != null:
		step = metrics.mark("menu_words", step)
	_fit_hud()
	get_viewport().size_changed.connect(_fit_hud)
	get_viewport().size_changed.connect(_fit_view)
	get_viewport().size_changed.connect(func() -> void: _still = 0)
	_fit_view()
	_hud.pause_pressed.connect(toggle_pause)
	_hud.camera_pressed.connect(_on_camera_button)
	_hud.lesson_skip.connect(_skip_lesson)
	_hud.power_pressed.connect(_arm)
	_controls.power_requested.connect(_arm)
	_controls.pause_requested.connect(toggle_pause)
	_controls.camera_requested.connect(next_view)
	_controls.replay_requested.connect(func() -> void:
		if stage == &"play" and sim.rally_hits > 1:
			toggle_pause()
			if stage == &"pause":
				_start_replay(_replay.now, &"pause"))
	if metrics != null:
		metrics.mark("layout_and_replay", step)
		metrics.mark("build", started)


## The club around the court, its light and its sound. Called again when another venue is chosen.
func _dress() -> void:
	var started := Time.get_ticks_usec()
	for n in _venue_nodes:
		n.get_parent().remove_child(n)
		n.queue_free()
	var venue: Venue = (Palety if info.get("indoor", false) else Deska).new()
	venue.name = "Palety" if info.get("indoor", false) else "Deska"
	venue.quality = mini(_level(), 2)
	venue.metrics = metrics
	_court = Court.new()
	_court.name = "Court"
	var style := venue.style()
	for key: String in style:
		_court.set(key, style[key])
	var we := WorldEnvironment.new()
	we.environment = venue.make_environment()
	_view.add_child(we)
	var step := started
	if metrics != null:
		step = metrics.mark("environment", step)
	_view.add_child(venue)
	if not LOOK[_level()].shadows:
		for sun: Node in venue.find_children("*", "DirectionalLight3D", true, false):
			(sun as DirectionalLight3D).shadow_enabled = false
	if metrics != null:
		step = metrics.mark("venue", step)
	_view.add_child(_court)
	if metrics != null:
		step = metrics.mark("court", step)
	sound = Sound.new()
	add_child(sound)
	sound.set_on(bool(settings["sound"]), bool(settings["voices"]))
	sound.setup(bool(info.get("indoor", false)), metrics)
	_venue_nodes = [we, venue, _court, sound]
	if metrics != null:
		metrics.mark("sound", step)
		metrics.mark("dress", started)


func render_sample() -> Dictionary:
	return Metrics.render_sample(_view, get_viewport())


## The ball machine: a dark hopper with a lime rim on three legs, mouth where the feeds start.
func _build_machine() -> MeshInstance3D:
	var st := SurfaceTool.new()
	var body := CylinderMesh.new()
	body.top_radius = 0.2
	body.bottom_radius = 0.13
	body.height = 0.34
	st.append_from(body, 0, Transform3D(Basis.IDENTITY, Vector3(0.0, 1.13, 0.0)))
	var mouth := CylinderMesh.new()
	mouth.top_radius = 0.06
	mouth.bottom_radius = 0.06
	mouth.height = 0.18
	st.append_from(mouth, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 1.14, 0.2)))
	var leg := CylinderMesh.new()
	leg.top_radius = 0.018
	leg.bottom_radius = 0.018
	leg.height = 1.02
	for k in 3:
		var turn := Basis(Vector3.UP, TAU * k / 3.0)
		st.append_from(leg, 0, Transform3D(turn * Basis(Vector3.RIGHT, 0.28), turn * Vector3(0.0, 0.49, 0.16) * Vector3(1.0, 1.0, -1.0)))
	var rim := TorusMesh.new()
	rim.inner_radius = 0.18
	rim.outer_radius = 0.23
	var n := _mesh(st.commit(), Color("#1b2a33"))
	var lime := _mesh(rim, LIME, true)
	lime.reparent(n)
	lime.position = Vector3(0.0, 1.3, 0.0)
	n.position = Vector3(0.0, 0.0, Sim.MACHINE.z)
	n.visible = false
	return n


func _mesh(m: Mesh, c: Color, flat := false) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	if flat:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if c.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	if flat:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_view.add_child(n)
	return n


func _torus(inner: float, outer: float, c: Color) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 40
	t.ring_segments = 4
	var n := _mesh(t, c, true)
	n.scale.y = 0.12
	return n


## A flat dashed ring with a dot in the middle, one draw.
static func _dashes(inner: float, outer: float, count: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for dash: int in count:
		for part: int in 3:
			var a := Vector3.FORWARD.rotated(Vector3.UP, TAU * (dash + part * 0.2) / count)
			var b := Vector3.FORWARD.rotated(Vector3.UP, TAU * (dash + (part + 1) * 0.2) / count)
			for v: Vector3 in [a * outer, a * inner, b * outer, b * outer, a * inner, b * inner]:
				st.add_vertex(v)
	for part: int in 8:
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3.FORWARD.rotated(Vector3.UP, TAU * part / 8.0) * inner * 0.5)
		st.add_vertex(Vector3.FORWARD.rotated(Vector3.UP, TAU * (part + 1) / 8.0) * inner * 0.5)
	return st.commit()


## A ring with a smaller one inside it, still one draw.
func _two_rings(ring: Mesh, inner: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.append_from(ring, 0, Transform3D.IDENTITY)
	st.append_from(ring, 0, Transform3D(Basis.from_scale(Vector3(inner, 1.0, inner)), Vector3.ZERO))
	return st.commit()


## The HUD's unit is Costa's CSS pixel on a 390-high phone; the safe area keeps it off the notch.
func _fit_hud() -> void:
	var px := get_viewport().get_visible_rect().size
	if _hud.touch_ui:
		_hud.ui_scale = maxf(px.y / 390.0, 0.85)
	var screen := Vector2(DisplayServer.screen_get_size())
	if OS.has_feature("mobile") and screen.x > 0.0:
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var k := px / screen
		_hud.set_safe_area(Rect2(safe.position * k, safe.size * k))
		_menus.set_safe_area(Rect2(safe.position * k, safe.size * k))
	else:
		_hud.relayout()


func _hud_words() -> Dictionary:
	var out := {}
	for key: String in ["hit", "serve", "smash", "lob", "slice", "bandeja", "petarda"]:
		out[key] = _word(key, key.capitalize())
	out["score_sets"] = _word("score_sets", "Sets")
	return out


func toggle_pause() -> void:
	if sim.phase == &"over" or not (stage == &"play" or stage == &"pause"):
		return
	paused = stage == &"play"
	_set_stage(&"pause" if paused else &"play")
	sound.hold(paused)
	_controls.cancel()
	_hud.let_go()
	_hud.set_process(not paused)
	_still = 0
	if paused:
		_menus.show_screen(&"pause", {"longest": tally.longest})
	else:
		_menus.show_screen(&"none")


## What the menus ask for. They change their own screens; everything that moves the court is here.
func _on_menu(what: StringName, o: Dictionary) -> void:
	match what:
		&"start":
			info["indoor"] = StringName(str(o["venue"])) == &"palety"
			var kind: StringName = StringName(str(o["mode"]))
			var level: int = clampi(int(o["level"]), 0, 2)
			if kind in COMPETITIVE and not auto_play:
				keep.emit("preferred_level", level)
			if kind == &"story" and _first_time():
				_requested_level = level
				_begin(&"lesson", 0)
			else:
				_begin(kind, level)
		&"venue":
			info["indoor"] = StringName(str(o["venue"])) == &"palety"
			_dress()
		&"camera":
			_title_view = (_title_view + 1) % Show.TITLE_VIEWS.size()
			_show_title()
		&"leave":
			done.emit(0, 0, tally.kept(false))
		&"resume":
			toggle_pause()
		&"skip_intro":
			_play()
		&"quit_match":
			# Leaving the lesson leaves: only its own Skip goes on to the match it stands before.
			if info.get("menus", false):
				_go_title()
			else:
				leave()
		&"to_title":
			if info.get("menus", false):
				_go_title()
			else:
				leave()
		&"rematch":
			_begin(mode, sim.difficulty)
		&"lesson":
			_lesson_asked = true
			_begin(&"lesson", 0)
			_lesson_asked = false
		&"replay":
			_start_replay(_replay.now if _replay.now.length() > 1.0 else _replay.last, &"pause")
		&"highlight":
			_start_replay(_replay.best, &"result")
		&"last_point":
			_start_replay(_replay.last, &"result")
		&"replay_pause":
			_take_on = not _take_on
		&"replay_seek":
			_take_t = float(o["t"]) * _take.length()
			_show.cut()
		&"replay_speed":
			_take_speed = (_take_speed + 1) % SPEEDS.size()
		&"replay_camera":
			_take_view = (_take_view + 1) % 3
			_show.cut()
		&"replay_exit":
			_end_replay()
		&"setting":
			settings[o["key"]] = o["value"]
			_apply(str(o["key"]), o["value"])
			keep.emit(str(o["key"]), o["value"])


func _apply(key: String, value: Variant) -> void:
	match key:
		"move_assist":
			_controls.movement_assist = float(value)
		"aim_assist":
			_controls.aim_assist = float(value)
		"sound", "voices":
			sound.set_on(bool(settings["sound"]), bool(settings["voices"]))
		"camera":
			_follow.view = maxi(VIEWS.find(StringName(str(value))), 0) as Follow.View
			_still = 0
			_follow.cut()


func _start_replay(take: Replay.Take, back: StringName) -> void:
	if take == null or take.length() <= 0.0:
		return
	_take = take
	_take_t = 0.0
	_take_speed = 0
	_take_view = 0
	_take_on = true
	_back_to = back
	_show.cut()
	sound.set_aside()
	sound.hold(false)
	_set_stage(&"replay")
	_menus.show_screen(&"replay")


func _end_replay() -> void:
	_shown_phase = &""
	for i in 4:
		if _athletes[i].visible:
			_athletes[i].put(_athletes[i].place, _side(i))
	if _back_to == &"result":
		_show_result()
		return
	sound.hold(true)
	sound.bring_back()
	_still = 0
	_set_stage(&"pause")
	_menus.show_screen(&"pause", {"longest": tally.longest})


func _show_result() -> void:
	_set_stage(&"result")
	var level: int = sim.difficulty
	var data := {"level": level, "mode": mode, "story": info.get("story", false), "streak": _streaks[level]}
	if mode in PRACTICE:
		data["title"] = _menus.words("practice_done")
		data["reason"] = _menus.words("target" if _drill != null else "machine")
		var all := "%d / %d" % [tally.returned, tally.fed]
		data["rows"] = [[_word("returns", "Returns"), all], [_menus.words("accuracy"), "%d%%" % _accuracy()]]
		if _drill != null:
			data["rows"] = [[_word("targets", "Targets"), "%d / %d" % [_drill.total, Drill.MOST]],
				[_menus.words("best"), "%d / %d" % [_best_target, Drill.MOST]], [_word("returns", "Returns"), all]]
	else:
		var s: RefCounted = sim.score
		data.merge({"won": s.winner == 0, "games": [s.games.x, s.games.y], "longest": tally.longest, "reason": tally.reason,
			"winners": [tally.winners.x, tally.winners.y], "faults": [tally.faults.x, tally.faults.y], "analysis": tally.analysis()})
		if mode == &"tiebreak":
			data["games"] = [s.points.x, s.points.y]
		elif mode == &"full":
			data["games"] = [s.sets.x, s.sets.y]
		if _pair >= 0 and mode != &"training":
			data["quote"] = "%s: „%s”" % [Pairs.pair(_pair)["names"][0], _menus.words(str(Pairs.pair(_pair)["id"]) + ("_won" if s.winner == 0 else "_lost"))]
		if mode == &"cup":
			data["cup"] = {"round": int(_cup.get("round", 0)), "titles": int(_cup.get("titles", 0)), "passed": _round + int(s.winner == 0)}
			if s.winner == 0 and _round == Pairs.FINAL:
				data["title"] = _menus.words("cup_won")
		if info.has("reward"):
			data["reward"] = (info["reward"] as Callable).call()
		if info.has("next"):
			data["next"] = str(info["next"])
	_menus.show_screen(&"result", data)


func _accuracy() -> int:
	return roundi(100.0 * tally.returned / maxi(tally.fed, 1))


## Which lesson: all six steps when it was asked for under How to play, the short one before a first
## match, and only the swipe for a player who learned the game before it showed swipes.
func _lesson_course() -> StringName:
	if _lesson_asked:
		return &"full"
	return &"swipe" if bool(settings.get("lesson", false)) else &"first"


## The lesson opens a player's first visit (and Kuba's first match in 3D), never for the steady test
## player or a match picked up again.
func _first_time() -> bool:
	return not (bool(settings.get("lesson", false)) and bool(settings.get("swipe_seen", false))) and not auto_play and not info.has("resume") \
			and (info.get("menus", false) or _requested_mode == &"story")


func _input_kind() -> String:
	return "touch" if _hud.touch_ui else ("pad" if not Input.get_connected_joypads().is_empty() else "keys")


## The lesson card for the step now: the words for this kind of input and, on touch, the finger.
func _show_lesson() -> void:
	if _lesson == null or _lesson.finished:
		_hud.set_lesson("", 0, 0, {}, "")
		return
	var how := _input_kind()
	_hud.set_lesson(_menus.words("lesson_%s_%s" % [_lesson.key(), how]), _lesson.step + 1, _lesson.total(),
			_lesson.gesture() if _hud.touch_ui else {}, _word("skip", "Skip"))


## A step was done: the next one, or the end of the lesson.
func _lesson_moved_on() -> void:
	if not _lesson.finished:
		_show_lesson()
		return
	_show_lesson()
	_lesson_learned()
	_hud.show_point(_word("lesson_ready", "You're ready!"), _word("lesson_ready_d", "Find it again under How to play."), true)
	_lesson_ends = 2.2


func _skip_lesson() -> void:
	if _lesson == null:
		return
	_lesson_learned()
	_after_lesson()


func _lesson_learned() -> void:
	for seen: String in ["lesson", "swipe_seen"]:
		settings[seen] = true
		keep.emit(seen, true)


## After the lesson: Kuba's match where it was waiting, otherwise the club's title.
func _after_lesson() -> void:
	_lesson = null
	_lesson_ends = -1.0
	_hud.set_lesson("", 0, 0, {}, "")
	tally = Tally.new()  # the lesson is not a game: leaving after it plays nothing
	if info.get("menus", false):
		_go_title()
	else:
		_begin(_requested_mode, _requested_level)


## The match is booked the moment its last point is won: whoever leaves on the point card has still won.
func _book() -> void:
	if mode in COMPETITIVE:
		var level: int = sim.difficulty
		_streaks[level] = int(_streaks[level]) + 1 if sim.score.winner == 0 else 0
		keep.emit("streaks", _streaks.duplicate())
	if mode == &"cup":
		_cup = Pairs.after(_cup, sim.score.winner == 0)
		keep.emit("cup", _cup.duplicate())
	var stats: Dictionary = tally.kept(false)
	stats["played"] = _played()
	finished.emit(worth().x, worth().y, stats)


## The score that was really played, for whoever tells it later: `worth()` is the club's sum, not a score.
func _played() -> Array:
	var s: RefCounted = sim.score
	match mode:
		&"tiebreak":
			return ["punkty %d:%d" % [s.points.x, s.points.y], "points %d-%d" % [s.points.x, s.points.y]]
		&"full":
			return ["sety %d:%d" % [s.sets.x, s.sets.y], "sets %d-%d" % [s.sets.x, s.sets.y]]
	return ["gemy %d:%d" % [s.games.x, s.games.y], "games %d-%d" % [s.games.x, s.games.y]]


## The last point has been seen: the result (or straight out).
func _finish() -> void:
	_replay.finish(_point_hits)
	var level: int = sim.difficulty
	if _drill != null and _drill.total > _best_target:
		_best_target = _drill.total
		keep.emit("best_target", _best_target)
	_menus.setup({"best_target": _best_target, "streak": _streaks[level], "cup": _cup})
	if info.get("menus", false) or info.get("story", false):
		_show_result()
	else:
		set_process(false)
		leave()


## The button. Skip of the match's opening stands on the same spot, so a tap a moment late is not taken.
func _on_camera_button() -> void:
	if _stage_t > 0.8:
		next_view()


func next_view() -> void:
	settings["camera"] = VIEWS[(_follow.view + 1) % 3]
	_apply("camera", settings["camera"])
	_menus.setup({"settings": settings})
	keep.emit("camera", settings["camera"])


func leave() -> void:
	done.emit(sim.score.games.x, sim.score.games.y, tally.kept(not sim.score.finished))


func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	var key := event as InputEventKey
	var pad := event as InputEventJoypadButton
	if stage != &"play":
		# The menus take their own input; these two keys also close the pause.
		if stage == &"pause" and ((key != null and key.pressed and not key.echo and key.keycode == KEY_P) \
				or (pad != null and pad.pressed and pad.button_index == JOY_BUTTON_START)):
			toggle_pause()
			get_viewport().set_input_as_handled()
		return
	var held: bool = _controls.holding()
	if _hud.handle_event(event) or _controls.feed(event, _hud.layout()):
		get_viewport().set_input_as_handled()
		# A press between points asks for the next ball; it must not also serve when it lets go.
		if not held and _controls.holding() and sim.skip_break():
			_controls.drop_hold()
			_hud.clear_point()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and sim != null and stage == &"play" and not auto_play and not info.get("stay_on", false):
		toggle_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and sim != null and visible and not is_queued_for_deletion():
		var door := get_parent()
		if door != null and "pick" in door and is_instance_valid(door.get("pick")):
			return
		if stage == &"play":
			toggle_pause()
		else:
			_menus.back()


func _snapshot() -> void:
	_was_ball = sim.ball.position
	_was_at.clear()
	for p in sim.players:
		_was_at.append(p.position)


func _process(dt: float) -> void:
	if sim == null:
		return
	_stage_t += dt
	match stage:
		&"title", &"intro":
			sound.step(dt)
			if stage == &"intro" and _stage_t >= Show.INTRO_SECONDS:
				_play()
			else:
				_draw_waiting(dt)
				return
		&"replay":
			sound.step(dt)
			_draw_replay(dt)
			return
	if stage == &"play":
		_advance(dt)
	elif stage == &"pause":
		_still += 1
		if _still > 3:
			return
		dt = 0.0
	_draw_frame(dt)


func _advance(dt: float) -> void:
	if _stop > 0.0:
		# The hit stop: nobody and nothing moves, and what the player does waits for the next tick.
		_stop -= dt
		sound.step(dt)
		return
	# The release is read once a frame and given to the first tick of it.
	var command := _auto() if auto_play else _turned(_controls.command(dt))
	var was: Vector2 = sim.players[0].position
	var eta: int = sim.contact_eta(0) if sim.phase == &"rally" else -1
	var slow: bool = settings["slow_start"] and _eased < 3 and eta >= 0 and eta < SLOW_TICKS
	_drama = maxf(0.0, _drama - dt)
	if _drama > 0.0:
		_pace = DRAMA_PACE
	else:
		_pace = move_toward(_pace, SLOW if slow else 1.0, dt * 3.0)
	_clock = minf(_clock + dt * _pace, MAX_TICKS * TICK)
	while _clock >= TICK:
		_clock -= TICK
		_snapshot()
		for e in sim.step({0: command}):
			_on_event(e)
		if sim.tick == _call_at:
			_call_ball()
	if not mode in PRACTICE and info.get("guests", not auto_play):
		_guest.step(dt * _pace, sim)
		_hear_guest()
	if _lesson != null and Vector2(float(command.get("stick_x", 0.0)), float(command.get("stick_z", 0.0))).length() > 0.2 \
			and _lesson.walked(was.distance_to(sim.players[0].position)):
		_lesson_moved_on()
	if _lesson != null and _lesson.waited(dt):
		_lesson_moved_on()
	if _lesson_ends >= 0.0:
		_lesson_ends -= dt
		if _lesson_ends < 0.0:
			_after_lesson()
	sound.step(dt)
	if sim.phase == &"over":
		_over_for = maxf(_over_for, 0.0) + dt
		if _over_for > (RESULT_AFTER if mode in PRACTICE or auto_play else PODIUM):
			_finish()


## What the boar has just done: she runs in, stops the ball, or picks it up after the point.
func _hear_guest() -> void:
	if _guest.news == "":
		return
	var at := _guest.snout()
	match _guest.news:
		"in":
			_visited = true
			_fx.burst(at)
			sound.snort(at)
			_joy = maxf(_joy, 0.5)
			_hud.call_out(_word("boar", "A boar!"), Hud.HOT)
		"take":
			if sim.let_again():
				sound.snort(at, 1.25)
				_on_event({"type": &"call", "reason": &"boar", "tick": sim.tick, "position": at, "player": -1})
		"keep":
			sound.snort(at, 1.25)
			_hud.call_out(_word("boar_keeps", "The boar has the ball!"), Hud.HOT)


## Controls speak from the player's seat (up = towards the net); the court's axes are fixed, so after
## a change of ends the stick is turned round. Aim is relative to the player already.
func _turned(c: Dictionary) -> Dictionary:
	_command.merge(c, true)
	var side := sim.side_of(0)
	_command["stick_x"] = float(c["stick_x"]) * side
	_command["stick_z"] = float(c["stick_z"]) * side
	_command["petarda"] = _armed
	return _command


## The flame was tapped: the next hard hit is a PETARDA, or not after all if it was tapped twice.
func _arm() -> void:
	if stage != &"play" or not sim.power_on or not Power.ready(sim.bars[0]):
		return
	_armed = not _armed


## The title and the introduction: everyone waits in place and only the camera moves.
func _draw_waiting(dt: float) -> void:
	var title := stage == &"title"
	_ball.visible = false
	_guest.visible = false
	_spot(8, sim.ball.position, 0.11, 0.0)
	_ring.visible = false
	_mark.visible = false
	_goal.visible = false
	_aim_spot.visible = false
	for i in 4:
		var at := Vector3(sim.players[i].position.x, 0.0, sim.players[i].position.y)
		if i == 0:
			if title:
				at = TITLE_SPOT
			_athletes[0].put(at, sim.side_of(0))
			_athletes[0].lounge(_stage_t)
			for k in 2:
				_spot(k, _athletes[0].foot(k), 0.2, 0.8)
			continue
		if not title and i >= 2 and _stage_t < Show.MEET:
			at = Show.portrait_spot(i, _side(i))
		_pose_athlete(i, at, sim.ball.position, dt, false)
	_cam.transform = _show.title(Show.TITLE_VIEWS[_title_view], _stage_t) if title else _show.intro(_stage_t, sim.side_of(0))
	_cam.fov = _show.fov
	_court.watch_from(_cam.position)
	sound.ear = _cam.transform


func _draw_replay(dt: float) -> void:
	_guest.visible = false
	var was := _take_t
	if _take_on:
		_take_t += dt * SPEEDS[_take_speed]
		for s in _take.sounds:
			if s[0] > was and s[0] <= _take_t:
				if s[1] == &"hit":
					sound.hit(s[2], s[3], s[4])
				else:
					sound.touch(s[2], s[3], s[4])
	var whole := _take.length()
	if _take_t >= whole and _take_on:
		_end_replay()
		return
	var ball := _replay.show(_take, _take_t, _athletes)
	if _take_on:
		_fx.follow(ball, 12.0, true)
		_fx.step(dt * SPEEDS[_take_speed], _cam.position)
	_ball.visible = true
	_ball.position = ball
	_spot(8, ball, 0.11 + maxf(ball.y, 0.0) * 0.03, 0.75 if absf(ball.x) < 5.0 and absf(ball.z) < 10.0 else 0.0)
	for i in 4:
		for k in 2:
			var foot := _athletes[i].foot_shown(k)
			_spot(i * 2 + k, foot, 0.2 + maxf(foot.y, 0.0) * 0.5, 0.8 * clampf(1.0 - foot.y * 3.0, 0.0, 1.0) if _athletes[i].visible else 0.0)
	_ring.visible = false
	_mark.visible = false
	_goal.visible = false
	_aim_spot.visible = false
	_tell_crowd(dt, ball)
	_cam.transform = _show.replay(_take_view, _take_t / whole, ball, dt)
	_cam.fov = _show.fov
	_court.watch_from(_cam.position, Show.is_travelling_replay(_take_view))
	sound.ear = _cam.transform
	_menus.set_replay(_take_t / whole, _take_t, _take_on, SPEEDS[_take_speed])


func _draw_frame(dt: float) -> void:
	var k := clampf(_clock / TICK, 0.0, 1.0)
	var fresh := _shown_phase == &"point" and sim.phase != &"point"
	# The winners up close before the result, in a real match.
	var podium: bool = sim.phase == &"over" and _over_for >= 0.0 and sim.score.winner >= 0 and not mode in PRACTICE
	if fresh and sim.phase != &"over":
		# A point the boar was in is no replay: she isn't in the recording.
		_replay.finish(0 if _visited else _point_hits)
		_visited = false
		_replay.start()
	_ball.visible = true
	_ring.visible = true
	# A new point moves everybody at once: never smear that over a frame.
	var ball := sim.ball.position if _was_ball.distance_to(sim.ball.position) > 1.0 else _was_ball.lerp(sim.ball.position, k)
	# The boar has it: everybody looks after her until the next point opens with a new ball.
	var stolen: bool = _guest.has_ball and _guest.here() and (sim.phase == &"point" or sim.phase == &"over")
	if stolen:
		ball = _guest.snout()
	_ball.visible = not stolen
	_ball.position = ball
	# Never smaller on the screen than an eye can follow: it grows with its distance from the camera.
	_ball.scale = Vector3.ONE * BALL_SIZE * clampf(_cam.position.distance_to(ball) / BALL_NEAR, 1.0, 2.0)
	_fx.follow(ball, sim.ball.velocity.length(), not stolen and (sim.phase == &"rally" or sim.phase == &"point"))
	var on_court := absf(ball.x) < 5.0 and absf(ball.z) < 10.0
	_spot(8, ball, 0.11 + ball.y * 0.03, 0.75 if on_court and not stolen else 0.0)
	var me := Vector3.ZERO
	# The score changes ends at once; the players and the camera do when the next point opens.
	if sim.phase != &"point" and sim.phase != &"over":
		_ends = sim.score.ends
	for i in 4:
		var now: Vector2 = sim.players[i].position
		var at := now if fresh or _was_at[i].distance_to(now) > 0.5 else _was_at[i].lerp(now, k)
		var p := Vector3(at.x, 0.0, at.y)
		if podium and (i < 2) == (sim.score.winner == 0):
			p = Show.portrait_spot(i, _side(i))
		var afraid := _guest.scares(p)
		if afraid and not _athletes[i].scared:
			_athletes[i].split()
		_athletes[i].scared = afraid
		_pose_athlete(i, p, ball, dt, fresh)
		if i == 0:
			me = p
	_guest.visible = _guest.here() and not podium
	_shown_phase = sim.phase
	_ring.position = me + Vector3(0.0, 0.01, 0.0)
	var land: Vector3 = sim.landing() if sim.has_method("landing") else Vector3.INF
	_mark.visible = settings["guide"] and land.is_finite() and sim.phase == &"rally"
	_goal.visible = _drill != null and _drill.count < Drill.BALLS
	if _goal.visible:
		var goal: Vector2 = _drill.ring()[0]
		_goal.position = Vector3(goal.x, 0.008, goal.y)
		_goal.scale = Vector3(_drill.radius(), 1.0, _drill.radius())
	if _mark.visible:
		_mark.position = Vector3(land.x, 0.01, land.z)
	if _follow.end != float(_side(0)):
		_follow.end = _side(0)
		_follow.cut()
	_follow.step(dt, me, ball)
	_cam.transform = _follow.transform()
	_punch_t += dt if stage == &"play" else 0.0
	_cam.fov = _follow.fov() - _punch * (exp(-3.2 * _punch_t) - exp(-15.0 * _punch_t))
	if podium:
		_hud.visible = false
		_cam.transform = _show.portrait(_over_for, _side(0 if sim.score.winner == 0 else 2))
		_cam.fov = _show.fov
	_court.watch_from(_cam.position)
	_tell_crowd(dt, ball)
	sound.ear = _cam.transform
	_shake_t += dt
	if _shake_t < 0.6:
		var jolt := _shake * exp(-9.0 * _shake_t)
		_cam.position += _cam.basis * Vector3(sin(_shake_t * 71.0) * jolt, cos(_shake_t * 89.0) * jolt, 0.0)
	_fx.calm = Access.calm
	_fx.step(0.0 if _stop > 0.0 else dt * _pace, _cam.position)
	if stage == &"play" and _stop <= 0.0:
		_replay.keep(dt, _athletes, ball)
	_show_play()


## The people in the stands look after the ball, a little late, and calm down after a point.
func _tell_crowd(dt: float, ball: Vector3) -> void:
	_joy = maxf(0.0, _joy - dt * 0.45)
	_seen = _seen.lerp(ball, 1.0 - exp(-7.0 * dt))
	get_tree().call_group(Crowd.GROUP, &"watch", _seen, _joy)


## The soft spot under one foot (two per player) or the ball (8).
func _spot(i: int, at: Vector3, size: float, dark: float) -> void:
	_contacts.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size, 1.0, size)), Vector3(at.x, 0.006, at.z)))
	_contacts.set_instance_color(i, Color(0.0, 0.0, 0.0, dark))


## The end a player is drawn at.
func _side(i: int) -> int:
	return (1 if i < 2 else -1) * _ends


func _pose_athlete(i: int, at: Vector3, ball: Vector3, dt: float, fresh: bool) -> void:
	var a := _athletes[i]
	if not a.visible:
		for k in 2:
			_foot_up[i * 2 + k] = false
			_contacts.set_instance_color(i * 2 + k, Color(0.0, 0.0, 0.0, 0.0))
		return
	var side := _side(i)
	if a.side != side or a.place.distance_to(at) > 0.5 or fresh:
		a.put(at, side)
	a.place = at
	var between := sim.phase == &"point" or sim.phase == &"over"
	var since: int = sim.tick - sim._point_start
	a.emote = _emotes[i] if between and since > EMOTE_AFTER else &""
	a.cheer = a.emote == &"" and _emotes[i] == &"" and _cheers == (0 if i < 2 else 1) and sim.phase == &"point" and since > CHEER_AFTER
	a.speed = sim.players[i].velocity
	a.ball = ball
	var now := sim.tick - 1.0 + clampf(_clock / TICK, 0.0, 1.0)
	var eta := sim.contact_eta(i)
	if stage == &"title" or stage == &"intro":
		a.rest()
	elif i == sim.score.server() and (sim.phase == &"ready" or sim.phase == &"serve"):
		a.aim(&"serve", sim.tick + (eta if sim.phase == &"serve" else 84), SERVE_REACH)
	elif sim.phase == &"rally" and eta >= 0 and eta < 60:
		var reach: Vector3 = sim.contact_reach(i)
		var asked: StringName = &"drive"
		var release: Dictionary = sim.players[i].valid_release(sim.tick)
		if not release.is_empty():
			asked = release.shot
		elif sim.humans[i] and not auto_play:
			# The racket waits behind until you let go.
			eta = maxi(eta, 14)
		var bounce := _bounce_eta(side)
		a.aim(Stroke.kind_for(asked, reach.y, bounce >= 0 and bounce < eta), sim.tick + eta, reach)
	else:
		a.rest()
	a.move(dt * _pace if not paused and _stop <= 0.0 else 0.0, now)
	for k in 2:
		var foot := a.foot(k)
		var up := foot.y > 0.035
		if _foot_up[i * 2 + k] and not up and not paused:
			sound.shoe(foot, a.speed.length())
		_foot_up[i * 2 + k] = up
		_spot(i * 2 + k, foot, 0.2 + foot.y * 0.5, 0.8 * clampf(1.0 - foot.y * 3.0, 0.0, 1.0))


func _show_play() -> void:
	var serve := sim.phase == &"ready" and sim.score.server() == 0
	var high: bool = sim.has_method("is_high") and sim.is_high(0)
	_controls.high_ball = high
	_hud.set_mode(serve, high)
	_hud.set_charge(_controls.charge())
	_armed = _armed and Power.ready(sim.bars[0])
	_hud.set_power(sim.power_on, sim.bars[0], sim.bars[1], _armed)
	_show_aim()
	_hud.set_stick(_controls.stick_active, _controls.stick_origin, _controls.stick_offset)
	_hud.set_pressed(_controls.pressed)
	var eta: int = sim.contact_eta(0) if sim.has_method("contact_eta") else -1
	var mine := eta >= 0 and sim.phase == &"rally"
	var best := 21 if high else (14 if eta < _bounce_eta(sim.side_of(0)) or _bounce_eta(sim.side_of(0)) < 0 else 17)
	var title := _word("your_ball", "Your ball")
	var shot_ready: bool = not sim.players[0].valid_release(sim.tick).is_empty()
	if shot_ready:
		title = _word("ready", "Shot ready")
	elif _controls.charge() > 0.0 and eta <= RELEASE_TICKS:
		title = _word("release", "Release now")
	elif eta <= best + CUE_TICKS:
		title = _word("hit_now", "Hit now")
	elif mine and _wall_first(eta):
		title = _word("after_glass", "After glass")
	_hud.set_timing(settings["guide"] and mine and eta <= BAR_TICKS, title, 1.0 - eta / BAR_TICKS,
			1.0 - (best + 28.0 * Stroke.CLEAN) / BAR_TICKS, 1.0 - (best - 20.0 * Stroke.CLEAN) / BAR_TICKS)
	var hint := ""
	if serve:
		hint = _word("serve_hint", "") if _hud.touch_ui else _word("serve_key", "")
	elif _drill != null and sim.phase != &"point":
		hint = "%s · %s" % [_menus.words("t_" + str(_drill.ring()[1])), _menus.words("t_aim")]
	elif sim.power_on and Power.ready(sim.bars[0]) and not _armed and not settings["petarda_seen"] and not auto_play:
		hint = _word("petarda_" + _input_kind(), "")
	elif mine and _hints_left > 0 and not shot_ready:
		hint = _word("hit_hint", "").replace("{shot}", _word("smash" if high else "hit", "")) if _hud.touch_ui else _word("hit_key", "")
	# F 2026-12-20 playtest: "Tap Serve or swipe" stood under the lesson's card; the card says the step.
	if lesson_card_up():
		hint = ""
	_hud.set_hint(hint)


## The swipe under the finger, as it would be played now: its trail and power on the screen and its
## spot on the far court. Timing and reach still move the ball, so it is what was asked for, not a promise.
func _show_aim() -> void:
	var shot: Dictionary = _controls.preview() if stage == &"play" and sim.phase != &"point" else {}
	_aim_spot.visible = not shot.is_empty() and bool(shot.swiped)
	if not _aim_spot.visible:
		return
	_hud.set_trail(_controls.trail(), float(shot.power))
	var at: Vector2 = aim_spot(shot)
	_aim_spot.position = Vector3(at.x, 0.012, at.y)


## Where on the court this shot is asked to land: the serve's box, or the stroke the next contact allows.
func aim_spot(shot: Dictionary) -> Vector2:
	var side: int = sim.side_of(0)
	if sim.phase in [&"ready", &"serve"]:
		return Stroke.serve_target(side, sim.score.service_box(), float(shot.aim), float(shot.depth), float(shot.power))
	var eta: int = sim.contact_eta(0)
	var bounce: int = _bounce_eta(side)
	var kind: StringName = Stroke.kind_for(shot.shot, 1.6 if _controls.high_ball else 1.0, eta < 0 or (bounce >= 0 and bounce <= eta))
	return Stroke.target_for(kind, side, float(shot.aim), float(shot.depth))


## The first-time lesson's card is up (it teaches each control itself: no other hint under it).
func lesson_card_up() -> bool:
	return _lesson != null and not _lesson.finished


## Ticks until the ball lands on our side, or -1: before it, the coming contact is a volley.
func _bounce_eta(side: int) -> int:
	if sim.bounces > 0:
		return 0
	var land: Vector3 = sim.landing()
	if not land.is_finite() or land.z * side <= 0.0:
		return -1
	var v: Vector3 = sim.ball.velocity
	var rest := maxf(sim.ball.position.y - 0.0335, 0.0)
	return int((v.y + sqrt(maxf(v.y * v.y + 2.0 * 9.81 * rest, 0.0))) / 9.81 * 120.0)


func _word(key: String, english: String) -> String:
	var own: Dictionary = info.get("words", {})
	var text := str(own.get(key, _menus.words("w_" + key)))
	return english if text == "w_" + key else text


func _reason(why: String) -> String:
	var key := "r_" + why.to_lower().replace(" ", "_")
	var text := _menus.words(key)
	return why if text == key else text


## One line of advice after a lost point: a fault's advice only when the player made it (not the partner or a
## rival), the pair's own faults (a double bounce, a body hit) always.
func _tip(why: String, last_player: int) -> String:
	if last_player != 0 and not why in ["Double bounce", "Body contact"]:
		return ""
	var key := "tip_" + why.to_lower().replace(" ", "_")
	var text := _menus.words(key)
	return "" if text == key else text


func _on_event(e: Dictionary) -> void:
	if log_on:
		print("padel3d: ", e["tick"], " ", e["type"], " p", e.get("player", -1), " ", e.get("stroke", ""), " ", e.get("reason", ""), " v", snappedf(float(e.get("speed", 0.0)), 0.1), " x", snappedf((e["position"] as Vector3).x, 0.1))
	tally.take(e, mode in PRACTICE, sim.rally_hits)
	if mode in PRACTICE and (e["type"] == &"call" or (e["type"] == &"hit" and int(e["player"]) != 0)):
		if e["type"] == &"hit":
			sound.hit(&"volley", e["position"], 12.0)
			_replay.heard(&"hit", &"volley", e["position"], 12.0)
			_show_score()
		return
	match e["type"]:
		&"swing":
			var who := int(e["player"])
			var late_contact: Vector3 = e["position"] - Vector3(0.0, 0.0, 0.14 * sim.side_of(who))
			_athletes[who].strike(e["stroke"], e["tick"], late_contact)
		&"hit":
			var who := int(e["player"])
			var serve := sim.rally_hits <= 1 and who == sim.score.server()
			_athletes[who].strike(&"serve" if serve else e["stroke"], e["tick"], e["position"])
			if serve:
				_hud.clear_point()
			for i in 4:
				if _athletes[i].visible and sim.side_of(i) != sim.side_of(who):
					_athletes[i].split()
			if int(e["player"]) == 0:
				_show_shot(e)
			var fast := (e["velocity"] as Vector3).length()
			_feel(e, who, fast, serve)
			if who == 0:
				_eased += int(not serve)
				if settings["camera_fx"]:
					_punch = (0.27 + 0.0275 * fast) / 0.516 * Access.shake()
					_punch_t = 0.0
				if _drill != null:
					_drill.struck(e["stroke"], Stroke.is_clean(float(e.get("timing", 1.0))))
				if _lesson != null and _lesson.struck(e["stroke"], float(e.get("timing", 1.0)), e):
					_lesson_moved_on()
			_replay.heard(&"hit", &"serve" if serve else e["stroke"], e["position"], fast)
			sound.hit(&"serve" if serve else e["stroke"], e["position"], fast)
			if who == 0 and not auto_play and settings["haptics"]:
				Access.buzz(roundi(remap(clampf(fast, 8.0, 38.0), 8.0, 38.0, 24.0, 60.0)), clampf(fast / 34.0, 0.35, 1.0))
			_call_at = sim.tick + CALL_TICKS
		&"floor", &"glass", &"fence", &"net":
			if _guest.has_ball:
				return
			sound.touch(e["type"], e["position"], float(e.get("speed", 5.0)))
			_replay.heard(&"touch", e["type"], e["position"], float(e.get("speed", 5.0)))
			if sim.phase == &"rally":
				_leave_mark(e)
		&"point":
			_point_hits = int(e["hits"])
			_call_at = -1
			if mode in PRACTICE:
				_show_return(e)
				return
			_show_score()
			sound.stands(int(e["hits"]), false)
			_joy = minf(0.4 + 0.07 * int(e["hits"]), 1.1)
			var tied_at_forty: bool = sim.score.points == Vector2i(3, 3) and not sim.score.is_tiebreak()
			if tied_at_forty and mode != &"story":
				sound.umpire(&"deuce")
			var ours := int(e["team"]) == 0
			_cheers = int(e["team"])
			_guest.point()
			_react_to(e)
			var title: String = _word("point_us", "Your point") if ours else _word("point_them", "Point lost")
			if tied_at_forty and mode == &"story":
				title = _word("golden_point", "Golden point")
			_hud.show_point(title,
					"%s · %s" % [_reason(str(e["reason"])), _menus._shots(int(e["hits"]))], ours, "" if ours else _tip(str(e["reason"]), int(e["player"])))
		&"fault":
			_hud.call_out(_word("fault_second", "Fault · second serve") if int(e["attempt"]) == 1 else _word("fault", "Fault"), Color("#ff7a5c"))
		&"call":
			if e["reason"] == &"let":
				_hud.call_out(_word("let", "Let"), LIME)
			elif e["reason"] == &"boar":
				_boar_took_it()
			elif e["reason"] == &"receiver" and int(e["player"]) < 2 and not _guest.just_in():
				_hud.call_out(_partner() + " · " + (_word("yours", "Yours!") if int(e["player"]) == 0 else _word("mine", "Mine!")), LIME)
			elif e["reason"] == &"game":
				_big_moment(sim.score.finished)
				sound.umpire(&"game")
				sound.stands(0, true)
				if not sim.score.finished:
					game.emit(_open_match())
			elif e["reason"] == &"match":
				# A tie-break match ends without a "game" call.
				_big_moment(true)
				sound.umpire(&"match", Sound.UMPIRE_AFTER + 0.9)
				_book()
			_show_score()


## What a contact feels like: sparks, a moment of stillness, a jolt of the camera, and the words for
## what the flame did.
func _feel(e: Dictionary, who: int, fast: float, serve: bool) -> void:
	var blast := bool(e.get("petarda", false))
	var sweet: bool = who == 0 and not serve and absf(float(e.get("timing", 1.0))) < Power.SWEET
	_last_struck = {"who": who, "blast": blast}
	_fx.strike(e["position"], e["velocity"], sweet, blast)
	var fx: float = Access.shake() if settings["camera_fx"] else 0.0
	if blast:
		_stop = STOP_BLAST * fx
		_shake = SHAKE * fx
		_shake_t = 0.0
		_hud.call_out(_word("petarda", "PETARDA") + "!", Hud.HOT)
		sound.stands(0, true)
		if who == 0:
			_armed = false
			if not settings["petarda_seen"]:
				settings["petarda_seen"] = true
				keep.emit("petarda_seen", true)
	elif who == 0:
		if e.has("block"):
			_hud.call_out(_word("block", "Petarda stopped!"), Hud.GOOD)
		elif e.has("glass"):
			_hud.call_out(_word("off_glass", "Clean off the glass!"), Hud.GOOD)
		if sweet and fast > 15.0:
			_stop = STOP_SWEET * fx


## Dust on the court, a ripple on the glass.
func _leave_mark(e: Dictionary) -> void:
	var at: Vector3 = e["position"]
	var speed := float(e.get("speed", 5.0))
	match e["type"]:
		&"floor":
			_fx.floor_hit(at, speed)
		&"glass":
			var out := Vector3(-signf(at.x), 0.0, 0.0) if absf(at.x) > 4.7 and absf(at.z) < 9.7 else Vector3(0.0, 0.0, -signf(at.z))
			_fx.glass_hit(at, out, speed)


## How everyone takes the point: short, and only when there is something to show. The full scene is
## for a game and the match (`_big_moment`).
func _react_to(e: Dictionary) -> void:
	_emotes.fill(&"")
	var won := int(e["team"])
	var hits := int(e["hits"])
	var who := int(e["player"])
	var winner: bool = str(e["reason"]) == "Winner" or str(e["reason"]) == "Double bounce"
	var big: bool = hits >= 9 or bool(_last_struck.get("blast", false))
	if winner:
		var hero := int(_last_struck.get("who", won * 2))
		if hero / 2 != won:
			hero = won * 2
		_emotes[hero] = (&"spin" if hits % 2 == 0 else &"jump") if big else Cast.mood(_cast[hero], true)
		if big:
			_fx.burst(e["position"])
			_drama = DRAMA_SECONDS if settings["camera_fx"] and not Access.calm else 0.0
	elif who >= 0 and who / 2 != won:
		_emotes[who] = &"head_hands" if big else Cast.mood(_cast[who], false)


## The boar stopped the ball: the point is played again, and each takes it in their own way.
func _boar_took_it() -> void:
	_call_at = -1
	_cheers = -1
	_joy = 1.2
	sound.stands(9, false)
	for i in 4:
		_emotes[i] = BOAR_MOODS[(i + _matches) % BOAR_MOODS.size()]
	_hud.show_point(_word("boar_keeps", "The boar has the ball!"), _word("boar_let", "We play the point again. The ball has gone to the woods."), true)


## A game (or the match) is won: both winners and both losers show it.
func _big_moment(whole_match: bool) -> void:
	_joy = 1.6
	for i in 4:
		if i / 2 == _cheers:
			_emotes[i] = Cast.mood(_cast[i], true) if i % 2 == 0 or not whole_match else &"jump"
		else:
			_emotes[i] = (&"faint" if i % 2 == 0 else &"knees") if whole_match else Cast.mood(_cast[i], false)


## A practice ball is over.
func _show_return(e: Dictionary) -> void:
	var good: bool = e["reason"] == &"In"
	if _lesson != null:
		# The lesson card is the one thing to read; the numbers above count the returns.
		_show_score()
		return
	if _drill == null:
		_hud.show_point(_reason(str(e["reason"])), "", good)
	else:
		_drill.land(good, e["position"])
		_hud.show_point(_menus.words(_drill.why, {"n": _drill.last}), "%d / %d" % [_drill.total, Drill.MOST], _drill.last > 1)
	_show_score()


func _partner() -> String:
	return str(info.get("partner", "Kuba"))


## The player who takes this ball calls it, like Costa's: "Glass!" when it will come off a wall first.
func _call_ball() -> void:
	var who := sim.receiver
	if sim.phase != &"rally" or who < 0:
		return
	var eta := sim.contact_eta(who)
	var wall := eta >= 0 and _wall_first(eta)
	# You never shout for yourself: your partner warns you, and only of the glass.
	var says := 1 if who == 0 else who
	if eta < 0 or (who == 0 and not wall) or not sim._active(says):
		return
	var word := sound.call_ball(Vector3(sim.players[says].position.x, 1.5, sim.players[says].position.y), wall)
	if word == &"glass" and says == 1 and not _guest.just_in():
		_hud.call_out(_partner() + " · " + _word("glass", "Glass!"), LIME)


## Whether the ball meets the glass or the mesh before the contact `eta` ticks away. Found once a flight.
func _wall_first(eta: int) -> bool:
	if _wall_hit != sim._last_hit_tick or _wall_to < sim.tick + eta:
		_wall_hit = sim._last_hit_tick
		_wall_to = sim.tick + eta
		_wall = sim.wall_before(eta)
	return _wall


func _show_shot(e: Dictionary) -> void:
	var kmh := int(round((e["velocity"] as Vector3).length() * 3.6))
	var word := _word("serve", "Serve")
	var clean := false
	if e["stroke"] != &"serve":
		_hints_left -= 1
		var t := float(e.get("timing", 0.0))
		clean = Stroke.is_clean(t)
		word = _word("perfect", "Perfect") if clean else (_word("late", "Late") if t > 0.0 else _word("early", "Early"))
	_hud.show_shot("%s · %d km/h" % [word, kmh], clean)


func _show_score() -> void:
	var s: RefCounted = sim.score
	if _drill != null:
		_hud.set_counts([[_word("targets", "Targets"), _drill.total, "/ %d" % Drill.MOST],
			[_menus.words("w_ball", {"n": clampi(tally.fed, 1, Drill.BALLS)}), "", "/ %d" % Drill.BALLS]])
		return
	if mode == &"practice" or mode == &"lesson":
		_hud.set_counts([[_word("returns", "Returns"), tally.returned, "%d%%" % _accuracy()], [_word("fed", "Balls fed"), "", tally.fed]])
		return
	var a := str(s.points.x)
	var b := str(s.points.y)
	if not s.is_tiebreak():
		a = _points(s.points.x, s.points.y)
		b = _points(s.points.y, s.points.x)
	var sets: Vector2i = s.sets if mode == &"full" else Hud.NO_SETS
	_hud.set_score(a, b, s.games.x, s.games.y, s.server() < 2, sets)


static func _points(mine: int, theirs: int) -> String:
	if mine >= 3 and theirs >= 3 and mine != theirs:
		return "AD" if mine > theirs else "40"
	return POINT_WORDS[mini(mine, 3)]


## The check's own hand: serves after a beat and releases 17 ticks before contact.
func _auto() -> Dictionary:
	var eta: int = sim.contact_eta(0) if sim.has_method("contact_eta") else 17
	var serve := sim.phase == &"ready" and sim.score.server() == 0
	if absi(sim.tick - _auto_at) >= AUTO_WAIT and (serve or (sim.phase == &"rally" and eta >= 0 and eta <= 18)):
		_auto_seq += 1
		_auto_at = sim.tick
		return {"seq": _auto_seq, "shot": &"drive", "aim_x": sin(_auto_seq * 2.3) * 0.7, "depth": 0.69, "power": 0.62, "petarda": true}
	return {"seq": _auto_seq}
