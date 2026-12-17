extends CanvasLayer
## The 3D padel match on screen: owns the simulation's clock, the 3D world, the camera and the HUD,
## and turns what the player does into commands. Its own World3D, so nothing of the city is drawn
## or lit with it; free the node and everything goes. The simulation (match_sim.gd) never sees a
## node: it runs at 120 Hz whatever the frame rate, and what you see is blended between two ticks.
## Phase 2 of the plan: plain court and stand-in athletes; phases 3 to 5 dress it.

## The match is over or left: games for each pair and the numbers the padel job keeps.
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
## The receiver calls the ball this many ticks after the hit (0.18 s, as measured in Costa).
const CALL_TICKS := 22
## |timing| under this reads "Perfect" and shows in lime; over it "Early" or "Late".
const CLEAN := 0.34
const POINT_WORDS := ["0", "15", "30", "40"]
const LIME := Color("#deff55")
const Athlete := preload("res://scripts/padel3d/athlete.gd")
const Venue := preload("res://scripts/padel3d/venue.gd")
const Deska := preload("res://scripts/padel3d/venue_deska.gd")
const Palety := preload("res://scripts/padel3d/venue_palety.gd")
const CONTACT := preload("res://shaders/padel3d_contact.gdshader")
const Motion := preload("res://scripts/padel3d/motion.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Sound := preload("res://scripts/padel3d/sound3d.gd")
const Access := preload("res://scripts/access.gd")
## You, your partner, and the two across the net.
const PLAYERS := ["alex", "mia", "leo", "ines"]
## Where a serve meets the racket, from the feet: right, up, forward.
const SERVE_REACH := Vector3(0.52, 0.61, 0.48)

## mode, seed, level (0..2), names_us, names_them, words, touch, auto_play, and stay_on (a test run
## keeps playing when its window loses focus).
var info := {}
var sim: Sim
var paused := false
var auto_play := false
var log_on := false
var stats := {"your_hits": 0, "longest": 0, "smashes": 0, "quit": false}

var _view: SubViewport
var _court: Court
var _cam: Camera3D
var _follow: Follow
var _controls: Controls
var _hud: Hud
var _pause_card: Control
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
	{"pixels": 2.6, "msaa": Viewport.MSAA_4X, "aniso": Viewport.ANISOTROPY_8X, "shadows": true},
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
## The hit hint teaches the first few balls only.
var _hints_left := 8
var sound: Sound
## The tick at which the receiver calls the ball, -1 for none.
var _call_at := -1
var _foot_up: Array[bool] = [false, false, false, false, false, false, false, false]
var _auto_seq := 0
var _auto_wait := 0


func enter(match_info: Dictionary) -> void:
	info = match_info
	auto_play = bool(info.get("auto_play", false))
	sim = Sim.new(StringName(info.get("mode", &"quick")), int(info.get("seed", 1)), int(info.get("level", 0)))
	layer = 60
	# Everything here is placed every frame, already blended between two ticks; the project's own
	# smoothing on top would show it a step late.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_build()
	_snapshot()
	_show_score()
	_follow.cut()
	sound.umpire(&"play", 0.1)


## The game's quality level (tiers.gd), Low to Max.
func _level() -> int:
	return clampi(int(info.get("quality", 2)), 0, LOOK.size() - 1)


## Draws the court at the level's share of the screen's pixels; the HUD is always at full size.
func _fit_view() -> void:
	var px := get_viewport().get_visible_rect().size * get_viewport().get_screen_transform().get_scale()
	var most: float = LOOK[_level()].pixels
	_view.scaling_3d_scale = clampf(sqrt(most * 1e6 / maxf(px.x * px.y, 1.0)), 0.4, 1.0)


func _build() -> void:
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
	var venue: Venue = (Palety if info.get("indoor", false) else Deska).new()
	venue.quality = mini(_level(), 2)
	_court = Court.new()
	var style := venue.style()
	for key: String in style:
		_court.set(key, style[key])
	var we := WorldEnvironment.new()
	we.environment = venue.make_environment()
	_view.add_child(we)
	_view.add_child(venue)
	if not LOOK[_level()].shadows:
		for sun: Node in venue.find_children("*", "DirectionalLight3D", true, false):
			(sun as DirectionalLight3D).shadow_enabled = false
	_view.add_child(_court)
	var moves := Motion.new()
	for i in 4:
		var a := Athlete.new()
		_view.add_child(a)
		a.setup(str((info.get("players", PLAYERS) as Array)[i]), moves)
		_athletes.append(a)
	var ball := SphereMesh.new()
	ball.radius = 0.0335
	ball.height = 0.067
	ball.radial_segments = 12
	ball.rings = 6
	_ball = _mesh(ball, Color("#e6ff3c"), true)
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
	_cam = Camera3D.new()
	_cam.near = 0.1
	_cam.far = 400.0
	_view.add_child(_cam)
	_cam.make_current()
	sound = Sound.new()
	add_child(sound)
	sound.setup(bool(info.get("indoor", false)))
	_follow = Follow.new()
	_controls = Controls.new()
	_hud = Hud.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	if info.has("touch"):
		_hud.touch_ui = info["touch"]
	if info.has("words"):
		_hud.set_words(info["words"])
	add_child(_hud)
	_fit_hud()
	get_viewport().size_changed.connect(_fit_hud)
	get_viewport().size_changed.connect(_fit_view)
	_fit_view()
	_hud.set_names(str(info.get("names_us", "You / Sol")), str(info.get("names_them", "Cruz / Díaz")))
	_hud.pause_pressed.connect(toggle_pause)
	_hud.camera_pressed.connect(next_view)
	_controls.pause_requested.connect(toggle_pause)
	_controls.camera_requested.connect(next_view)
	_pause_card = _build_pause()
	add_child(_pause_card)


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
	else:
		_hud.relayout()


## A plain pause card until the full menus (plan phase 5).
func _build_pause() -> Control:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.visible = false
	var v := VBoxContainer.new()
	c.add_child(v)
	for row: Array in [["resume", "Resume", toggle_pause], ["leave", "Leave match", leave]]:
		var b := Button.new()
		b.text = _word(row[0], row[1])
		b.custom_minimum_size = Vector2(0.4, 0.14) * get_viewport().get_visible_rect().size.y
		b.add_theme_font_size_override("font_size", int(0.045 * get_viewport().get_visible_rect().size.y))
		b.pressed.connect(row[2])
		v.add_child(b)
	return c


func toggle_pause() -> void:
	if sim.phase == &"over":
		return
	paused = not paused
	_pause_card.visible = paused
	sound.hold(paused)
	_controls.cancel()


func next_view() -> void:
	_follow.view = ((_follow.view + 1) % 3) as Follow.View
	_follow.cut()


func leave() -> void:
	stats["quit"] = not sim.score.finished
	done.emit(sim.score.games.x, sim.score.games.y, stats)


func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	if paused:
		var key := event as InputEventKey
		var pad := event as InputEventJoypadButton
		if (key != null and key.pressed and not key.echo and key.keycode in [KEY_P, KEY_ESCAPE]) \
				or (pad != null and pad.pressed and pad.button_index == JOY_BUTTON_START):
			toggle_pause()
			get_viewport().set_input_as_handled()
		return
	if _hud.handle_event(event) or _controls.feed(event, _hud.layout()):
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and sim != null and not paused and not auto_play and not info.get("stay_on", false):
		toggle_pause()


func _snapshot() -> void:
	_was_ball = sim.ball.position
	_was_at.clear()
	for p in sim.players:
		_was_at.append(p.position)


func _process(dt: float) -> void:
	if sim == null:
		return
	if not paused:
		# The release is read once a frame and given to the first tick of it.
		var command := _auto() if auto_play else _turned(_controls.command(dt))
		_clock = minf(_clock + dt, MAX_TICKS * TICK)
		while _clock >= TICK:
			_clock -= TICK
			_snapshot()
			for e in sim.step({0: command}):
				_on_event(e)
			if sim.tick == _call_at:
				_call_ball()
		sound.step(dt)
		if sim.phase == &"over":
			_over_for = maxf(_over_for, 0.0) + dt
			if _over_for > 3.0:
				set_process(false)
				leave()
				return
	_draw_frame(dt)


## Controls speak from the player's seat (up = towards the net); the court's axes are fixed, so after
## a change of ends the stick is turned round. Aim is relative to the player already.
func _turned(c: Dictionary) -> Dictionary:
	_command.merge(c, true)
	var side := sim.side_of(0)
	_command["stick_x"] = float(c["stick_x"]) * side
	_command["stick_z"] = float(c["stick_z"]) * side
	return _command


func _draw_frame(dt: float) -> void:
	var k := clampf(_clock / TICK, 0.0, 1.0)
	var fresh := _shown_phase == &"point" and sim.phase != &"point"
	# A new point moves everybody at once: never smear that over a frame.
	var ball := sim.ball.position if _was_ball.distance_to(sim.ball.position) > 1.0 else _was_ball.lerp(sim.ball.position, k)
	_ball.position = ball
	var on_court := absf(ball.x) < 5.0 and absf(ball.z) < 10.0
	_spot(8, ball, 0.11 + ball.y * 0.03, 0.75 if on_court else 0.0)
	var me := Vector3.ZERO
	for i in 4:
		var now: Vector2 = sim.players[i].position
		var at := now if fresh or _was_at[i].distance_to(now) > 0.5 else _was_at[i].lerp(now, k)
		var p := Vector3(at.x, 0.0, at.y)
		_pose_athlete(i, p, ball, dt, fresh)
		if i == 0:
			me = p
	_shown_phase = sim.phase
	_ring.position = me + Vector3(0.0, 0.01, 0.0)
	var land: Vector3 = sim.landing() if sim.has_method("landing") else Vector3.INF
	_mark.visible = land.is_finite() and sim.phase == &"rally"
	if _mark.visible:
		_mark.position = Vector3(land.x, 0.01, land.z)
	if _follow.end != float(sim.side_of(0)):
		_follow.end = sim.side_of(0)
		_follow.cut()
	_follow.step(dt, me, ball)
	_cam.transform = _follow.transform()
	_cam.fov = _follow.fov()
	_court.watch_from(_cam.position)
	sound.ear = _cam.transform
	_show_play()


## The soft spot under one foot (two per player) or the ball (8).
func _spot(i: int, at: Vector3, size: float, dark: float) -> void:
	_contacts.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size, 1.0, size)), Vector3(at.x, 0.006, at.z)))
	_contacts.set_instance_color(i, Color(0.0, 0.0, 0.0, dark))


func _pose_athlete(i: int, at: Vector3, ball: Vector3, dt: float, fresh: bool) -> void:
	var a := _athletes[i]
	var side := sim.side_of(i)
	if a.side != side or a.place.distance_to(at) > 0.5 or fresh:
		a.put(at, side)
	a.place = at
	a.speed = sim.players[i].velocity
	a.ball = ball
	var now := sim.tick - 1.0 + clampf(_clock / TICK, 0.0, 1.0)
	var eta := sim.contact_eta(i)
	if i == sim.score.server() and (sim.phase == &"ready" or sim.phase == &"serve"):
		a.aim(&"serve", sim.tick + (eta if sim.phase == &"serve" else 84), SERVE_REACH)
	elif sim.phase == &"rally" and eta >= 0 and eta < 60:
		var reach: Vector3 = sim.contact_reach(i)
		var asked: StringName = &"drive"
		if not sim.players[i].releases.is_empty():
			asked = sim.players[i].releases[0].shot
		elif sim.humans[i] and not auto_play:
			# The racket waits behind until you let go.
			eta = maxi(eta, 14)
		var bounce := _bounce_eta(side)
		a.aim(Stroke.kind_for(asked, reach.y, bounce >= 0 and bounce < eta), sim.tick + eta, reach)
	else:
		a.rest()
	a.move(dt if not paused else 0.0, now)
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
	_hud.set_stick(_controls.stick_active, _controls.stick_origin, _controls.stick_offset)
	_hud.set_pressed(_controls.pressed)
	var eta: int = sim.contact_eta(0) if sim.has_method("contact_eta") else -1
	var mine := eta >= 0 and sim.phase == &"rally"
	var best := 21 if high else (14 if eta < _bounce_eta(sim.side_of(0)) or _bounce_eta(sim.side_of(0)) < 0 else 17)
	var title := _word("your_ball", "Your ball")
	if not sim.players[0].releases.is_empty():
		title = _word("ready", "Shot ready")
	elif _controls.charge() > 0.0:
		title = _word("release", "Release now")
	elif eta <= best + CUE_TICKS:
		title = _word("hit_now", "Hit now")
	_hud.set_timing(mine and eta <= BAR_TICKS, title, 1.0 - eta / BAR_TICKS,
			1.0 - (best + 28.0 * CLEAN) / BAR_TICKS, 1.0 - (best - 20.0 * CLEAN) / BAR_TICKS)
	var hint := ""
	if serve:
		hint = _word("serve_hint", "Tap Serve or swipe")
	elif mine and _hints_left > 0 and sim.players[0].releases.is_empty():
		hint = _word("hit_hint", "Swipe or tap Hit")
	_hud.set_hint(hint)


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
	return str((info.get("words", {}) as Dictionary).get(key, english))


func _on_event(e: Dictionary) -> void:
	if log_on:
		print("padel3d: ", e["tick"], " ", e["type"], " p", e.get("player", -1), " ", e.get("stroke", ""), " ", e.get("reason", ""), " v", snappedf(float(e.get("speed", 0.0)), 0.1), " x", snappedf((e["position"] as Vector3).x, 0.1))
	match e["type"]:
		&"hit":
			var who := int(e["player"])
			var serve := sim.rally_hits <= 1 and who == sim.score.server()
			_athletes[who].strike(&"serve" if serve else e["stroke"], e["tick"], e["position"])
			for i in 4:
				if sim.side_of(i) != sim.side_of(who):
					_athletes[i].split()
			if int(e["player"]) == 0:
				stats["your_hits"] += 1
				if e["stroke"] == &"smash":
					stats["smashes"] += 1
				_show_shot(e)
			stats["longest"] = maxi(stats["longest"], sim.rally_hits)
			var fast := (e["velocity"] as Vector3).length()
			sound.hit(&"serve" if serve else e["stroke"], e["position"], fast)
			if who == 0 and not auto_play:
				Access.buzz(roundi(remap(clampf(fast, 8.0, 38.0), 8.0, 38.0, 24.0, 60.0)), clampf(fast / 34.0, 0.35, 1.0))
			_call_at = sim.tick + CALL_TICKS
		&"floor", &"glass", &"fence", &"net":
			sound.touch(e["type"], e["position"], float(e.get("speed", 5.0)))
		&"point":
			_show_score()
			_call_at = -1
			sound.stands(int(e["hits"]), false)
			if sim.score.points == Vector2i(3, 3) and not sim.score.is_tiebreak():
				sound.umpire(&"deuce")
			var ours := int(e["team"]) == 0
			_hud.show_point(_word("point_us", "Your point") if ours else _word("point_them", "Point lost"),
					"%s · %d %s" % [_word(str(e["reason"]), str(e["reason"])), int(e["hits"]), _word("shots", "shots")], ours)
		&"fault":
			_hud.call_out(_word("fault", "Fault"), Color("#ff7a5c"))
		&"call":
			if e["reason"] == &"let":
				_hud.call_out(_word("let", "Let"), LIME)
			elif e["reason"] == &"receiver" and int(e["player"]) < 2:
				_hud.call_out(_partner() + " · " + (_word("yours", "Yours!") if int(e["player"]) == 0 else _word("mine", "Mine!")), LIME)
			elif e["reason"] == &"game":
				sound.umpire(&"game")
				sound.stands(0, true)
			elif e["reason"] == &"match":
				sound.umpire(&"match", Sound.UMPIRE_AFTER + 0.9)
			_show_score()


func _partner() -> String:
	return str(info.get("partner", "Sol"))


## The player who takes this ball calls it, like Costa's: "Glass!" when it will come off a wall first.
func _call_ball() -> void:
	var who := sim.receiver
	if sim.phase != &"rally" or who < 0 or (who == 0 and not auto_play):
		return
	var eta := sim.contact_eta(who)
	if eta < 0:
		return
	var ahead: RefCounted = sim.ball.copy()
	var wall := false
	for i in eta:
		for c: Dictionary in ahead.advance(sim.seed_value):
			wall = wall or c.type == &"glass" or c.type == &"fence"
	var word := sound.call_ball(Vector3(sim.players[who].position.x, 1.5, sim.players[who].position.y), wall)
	if word == &"glass" and who == 1:
		_hud.call_out(_partner() + " · " + _word("glass", "Glass!"), LIME)


func _show_shot(e: Dictionary) -> void:
	var kmh := int(round((e["velocity"] as Vector3).length() * 3.6))
	var word := _word("serve", "Serve")
	var clean := false
	if e["stroke"] != &"serve":
		_hints_left -= 1
		var t := float(e.get("timing", 0.0))
		clean = absf(t) < CLEAN
		word = _word("perfect", "Perfect") if clean else (_word("late", "Late") if t > 0.0 else _word("early", "Early"))
	_hud.show_shot("%s · %d km/h" % [word, kmh], clean)


func _show_score() -> void:
	var s: RefCounted = sim.score
	var a := str(s.points.x)
	var b := str(s.points.y)
	if not s.is_tiebreak():
		a = _points(s.points.x, s.points.y)
		b = _points(s.points.y, s.points.x)
	_hud.set_score(a, b, s.games.x, s.games.y, s.server() < 2)


static func _points(mine: int, theirs: int) -> String:
	if mine >= 3 and theirs >= 3 and mine != theirs:
		return "AD" if mine > theirs else "40"
	return POINT_WORDS[mini(mine, 3)]


## The check's own hand: serves after a beat and releases 17 ticks before contact.
func _auto() -> Dictionary:
	_auto_wait -= 1
	var eta: int = sim.contact_eta(0) if sim.has_method("contact_eta") else 17
	var serve := sim.phase == &"ready" and sim.score.server() == 0
	if _auto_wait <= 0 and (serve or (sim.phase == &"rally" and eta >= 0 and eta <= 18)):
		_auto_seq += 1
		_auto_wait = 45
		return {"seq": _auto_seq, "shot": &"drive", "aim_x": sin(_auto_seq * 2.3) * 0.7, "depth": 0.69, "power": 0.62}
	return {"seq": _auto_seq}
