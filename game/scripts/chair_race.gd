extends "res://scripts/activity.gd"
## Open Space Grand Prix, the office-chair race on floor 45 of the Spire (docs/design/chair-race.md; PR 1,
## the grey box, as changed by the critique of 2026-11-30): an activity of the kit with no call. In PR 1
## it starts only from the DEV page's CHAIRS button or `--chairs=gp...` (the door at the Spire, the lobby
## and the pay are PR 3). The run: the HUD aside, the car waiting with its process off, the city's 3D off
## (GameCtx.city_drawn), the race full screen (chair_match.gd, its rules chair_sim.gd), AGAIN as often as
## the player likes, BACK or the ✕ to the car. Joined to the venue owner (venues.gd "chairs", on foot,
## no camera of its own), so nothing else starts while inside.
##
## The DEV page's league ladder (PR 2a, critique-2 item 11; saved and dressed in PR 3, section 13.3): a
## session starts in the gentle league (STAŻ's bots with a softer hand, Bożena and Brajan on the held
## gear) until the player wins a race, then STAŻ; a podium there opens ETAT, a win in ETAT opens ZARZĄD.
## A `:league:` in the flag pins one league for the session.
##
## Flags (dev_flags.gd `chairs_flag`, read here): --chairs=0 (none), --chairs=gp (straight to the grid a
## moment after the join, the thumbs drive) with any of `:bot` (the decent script drives chair 0: shots,
## the run step), `:seed:N`, `:feel:kick|roll`, `:steer:slide|point`, `:track:tour|oval`, `:zoom:N` (12 to
## 20 px a metre), `:league:gentle|staz|etat|zarzad`, `:items:0` and `:hazards:0` (PR 2b: either off; both on
## by default, the kick feel on the tour); --chairs-log (`chairs:` lines: the join, the start,
## each lap with its time and place, the finish, one `race` line a race for F's phone session).
##
## PR 2c: the view gets the talk (dialogue.gd, for the `chair_*` lines of dialogue.json) and the clock's
## hour (the sky over Wola) at each start.
##
## Cost idle: nothing (no ring, no mark in PR 1).

const Match := preload("res://scripts/chair_match.gd")
const Sim := preload("res://scripts/chair_sim.gd")
const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const STEERS := ["slide", "point"]
const START_WAIT := 20.0

var race_view: Match
var sfx: Node
var world_node: Node3D
var _car_body: Node3D
var _hud_was := true
var _flag := ""
var _city_drawn := Callable()
## The test start's options (from the flag), the session's wins and its rung of the league ladder.
var _opts: Dictionary = {}
var _wins := 0
var _league := "gentle"
## PT-72: one DEV request can wait through a short blocker and a hidden HUD.
var _pending_start := 0.0
var _request_toast := ""
## PT-72: once due, the flag waits for the player-start gate so it cannot interrupt a flyover.
var _flag_start_pending := false


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.chairs_flag) if "chairs_flag" in ctx.flags else ""
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "ChairRace"
	tag = "chairs"
	colour = UiKit.GOLD
	dark = UiKit.CARD_SOLID
	rescue_calls = RescueCalls.HOLD
	log_on = bool(ctx.flags.chairs_log) if "chairs_log" in ctx.flags else false
	autopilot = ctx.flags.autopilot
	vehicle = ctx.vehicle
	clock = ctx.hour
	sfx = ctx.sfx
	_car_body = ctx.car
	world_node = ctx.world
	_city_drawn = ctx.city_drawn
	dialogue = ctx.dialogue
	_opts = parse(_flag)
	return true


## The flag's options: {"go": true for `gp`, "bot", "seed", "feel", "steer", "track", "zoom", "league", "items",
## "hazards"}.
static func parse(flag: String) -> Dictionary:
	var out := {}
	var parts := flag.split(":")
	if parts.is_empty() or parts[0] != "gp":
		return out
	out["go"] = true
	var i := 1
	while i < parts.size():
		var k := parts[i]
		var v := parts[i + 1] if i + 1 < parts.size() else ""
		match k:
			"bot":
				out["bot"] = true
				i += 1
				continue
			"seed":
				out["seed"] = int(v)
			"feel":
				if v in Sim.FEELS:
					out["feel"] = v
			"steer":
				if v in STEERS:
					out["steer"] = v
			"track":
				if v in Sim.TRACKS:
					out["track"] = v
			"zoom":
				out["zoom"] = clampf(float(v), 12.0, 20.0)
			"league":
				if v in Sim.LEAGUES:
					out["league"] = v
			"items", "hazards":
				out[k] = v != "0"
			_:
				push_warning("chair_race.gd: unknown --chairs part '%s'" % k)
				i += 1
				continue
		i += 2
	return out


func setup(world: Node3D) -> void:
	super.setup(world)
	race_view = Match.new()
	race_view.name = "ChairMatch"
	race_view.log_on = log_on
	# On the root viewport beside the HUD, as THE TAPCZAN's pong view: the city's SubViewport, where
	# this activity lives, stops drawing while the race plays.
	var parent: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
	parent.add_child(race_view)
	race_view.finished.connect(_on_finished)
	race_view.closed.connect(_on_closed)
	race_view.sound = func(n: String, gain: float, pitch: float) -> void:
		if sfx != null and sfx.has_method("play"):
			sfx.play(n, gain, pitch)
	race_view.cue = func(n: String) -> void:
		if hud != null and hud.has_method("cue"):
			hud.cue(n)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == "chairs":
				_ask_in.call_deferred())


## Queue the flag start after the join so the director can wait for camera control.
func joined(_ctx: GameCtx) -> void:
	_log("joined%s" % ("" if _flag == "" else " (--chairs=%s)" % _flag))
	if bool(_opts.get("go", false)):
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			_flag_start_pending = phase == Phase.IDLE)


## PT-72: remember a busy DEV press after Settings closes so the player only needs to press once.
func _ask_in() -> void:
	if phase != Phase.IDLE:
		return
	if _airborne():
		_pending_start = 0.0
		_request_toast = "refuse_air"
		_log("refused: refuse_air")
	else:
		var blocker: String = start_blocker.call()
		if blocker == "":
			start()
			return
		_pending_start = START_WAIT
		_request_toast = "start_queued"
		_log("refused: refuse_busy (by %s), queued for %.0f s" % [blocker, START_WAIT])
	_show_request_toast()


## Check both the press and the queued start, since the player may take off while waiting.
func _airborne() -> bool:
	return vehicle.is_valid() and bool(vehicle.call()[2])


## A DEV press is player feedback. Wait until the closed panel and the HUD let it be seen.
func _show_request_toast() -> void:
	if not hud.visible or hud.hush or hud.settings_open():
		return
	var words := Sim.ui(_request_toast)
	hud.toast(str(words[0]), str(words[1]), Messages.ALERT)
	_request_toast = ""


## Let the director start the race on the first free tick, then forget an old request.
func _idle_tick(dt: float) -> void:
	if _flag_start_pending and not _airborne() and start_blocker.call() == "":
		start()
		return
	if _pending_start > 0.0:
		_pending_start = maxf(0.0, _pending_start - dt)
		if _pending_start == 0.0:
			_request_toast = ""
			_log("queued start expired")
		elif not _airborne() and start_blocker.call() == "":
			_log("queued start ready")
			start()
			return
	if _request_toast != "":
		_show_request_toast()


func _begin() -> void:
	_flag_start_pending = false
	_pending_start = 0.0
	_request_toast = ""
	_hud_was = hud.visible
	hud.visible = false
	if _car_body != null:
		_car_body.set("vel", Vector3.ZERO)
		_car_body.set("forward_speed", 0.0)
		_car_body.process_mode = Node.PROCESS_MODE_DISABLED
	if _city_drawn.is_valid():
		_city_drawn.call(false)
	race_view.pt = hud.pt if hud != null and "pt" in hud else 1.0
	# PR 2c: the words (dialogue.json `chair_*` through dialogue.gd) and the sky over Wola by the clock.
	race_view.talk = dialogue
	race_view.hour = float(clock.call()) if clock.is_valid() else 12.0
	race_view.auto = "decent" if bool(_opts.get("bot", false)) else ""
	race_view.feel = str(_opts.get("feel", "kick"))
	race_view.steer_mode = str(_opts.get("steer", "slide"))
	race_view.track = str(_opts.get("track", "tour"))
	race_view.zoom = float(_opts.get("zoom", Match.ZOOM_DEFAULT))
	race_view.league = str(_opts.get("league", _league))
	race_view.items = bool(_opts.get("items", true))
	race_view.hazards = bool(_opts.get("hazards", true))
	race_view.start(int(_opts.get("seed", 0)))
	_log("in: league %s" % race_view.league)


func _on_finished(r: Dictionary) -> void:
	var done := bool(r.get("finished", false))
	var place := int(r.get("place", 0))
	if place == 1 and done:
		_wins += 1
	if not _opts.has("league"):
		var up := next_league(_league, place, done)
		if up != _league:
			_log("league %s -> %s" % [_league, up])
		_league = up
		race_view.league = _league


## The ladder's next rung after a race in `league` (critique-2 item 18: ETAT opens on a podium once the
## gentle races are over, never from a gentle race).
static func next_league(league: String, place: int, finished: bool) -> String:
	if not finished or place <= 0:
		return league
	match league:
		"gentle":
			return "staz" if place == 1 else league
		"staz":
			return "etat" if place <= 3 else league
		"etat":
			return "zarzad" if place == 1 else league
	return league


func _on_closed() -> void:
	if phase == Phase.RUN:
		finish()


func _ended() -> void:
	if race_view.inside:
		race_view.leave()
	if _city_drawn.is_valid():
		_city_drawn.call(true)
	hud.visible = _hud_was
	if _car_body != null:
		_car_body.process_mode = Node.PROCESS_MODE_INHERIT
	_log("out: the city drawn again")


## The match has its own ✕ (the HUD's is hidden with the HUD).
func _can_abort() -> bool:
	return false


func stop_spot() -> Vector3:
	return Vector3.INF


## In the race (venues.gd: on foot, nothing else starts).
func inside() -> bool:
	return phase == Phase.RUN and race_view != null and race_view.inside


## No camera of its own: the city is not drawn while it plays.
func view(_c: Camera3D, _pitch: float, _dt: float) -> bool:
	return false
