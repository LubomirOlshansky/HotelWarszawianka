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
## the run step), `:seed:N`, `:feel:kick|roll`, `:steer:slide|point`, `:track:tour|oval`, `:zoom:N` (14 to
## 28 px a metre across the world canvas), `:league:gentle|staz|etat|zarzad`, `:items:0` and `:hazards:0` (PR 2b: either off; both on
## by default, the kick feel on the tour); --chairs-log (`chairs:` lines: the join, the start,
## each lap with its time and place, the finish, one `race` line a race for F's phone session).
##
## PR 2c: the view gets the talk (dialogue.gd, for the `chair_*` lines of dialogue.json) and the clock's
## hour (the sky over Wola) at each start.
##
## PR 3a "into the city" (chair-race.md 13.3 and 13.9, critique-2 items 16 to 18): the Spire's staff door.
## The canopy's front door has no drivable lane within 60 m, so the way in is the south service drive off
## Łucka: within MARK_R m the door's ring glows at RING (`set_mark`, gold), and once the car stops within
## PILL_R m the context pill says WEJDŹ / GO IN (THE TAPCZAN's pattern). The run is a visit:
##   - the lobby (chair_lobby.gd): Pan Zenek's line (dialogue.json `chair_guard`), the league chips by the
##     saved progress, the day's bonus count, RACE and LEAVE; RACE takes the coffee fund once a visit
##     (`pay.fund` zł through `wallet.spend`, on the firm when the wallet is short), the lift, the race;
##   - the card with the payslip beside it (chair_match.gd `slip`), REMATCH (free) or LIFT DOWN;
##   - Zenek's goodbye, then back at the car with the HUD and the city as they were.
## Pay (`pay_of`, pure; chair_race.json `pay`): the day's first `pay.slots` races are paid; a slot is used
## at GO (`started`), so a ✕ mid-race pays 0 and uses it, and the day's first slot (whatever its place)
## pays its złoty twice. A league's first win pays `league_first_zl` once a save. The kind "chair_gp" is
## neither a job done (wallet.gd NOT_JOBS) nor a district's job (NOT_DISTRICT), and `pay` is called only
## when money or respect moves. Kept in wallet.gd (no new section, no version bump): [keep] chair_league
## (the highest league open: staz, etat, zarzad), chair_wins, chair_races, chair_first_<league> (the day
## of its first win), chair_day and chair_paid (the day and its slots used), chair_rev; [best]
## chair_gp_lap_<track>_r<rev> and chair_gp_<track>_r<rev> at 0.01 s (`rev` is chair_race.json's, so a
## retune starts the records again). The DEV page's CHAIRS button and --chairs=gp stay a test race with
## the session's ladder: no fund, no pay, no records.
## Flags (PR 3a): --chairs=door (the car placed at RING by dev_flags.gd; the probe's `chairs: probe` line
## 4 s after the join), --chairs=door:bot (then the pill pressed and the visit played: lobby, race by the
## decent script, the slip, LIFT DOWN, the goodbye), --chairs=lobby (straight into the lobby), with
## `:bot` and the race's options as `gp`; `:hold` keeps a scripted race's card (and its payslip) up.
##
## Cost idle: a distance test 4 times a second; the ring (one beacon) only within MARK_R m; one map mark.

const Match := preload("res://scripts/chair_match.gd")
const Lobby := preload("res://scripts/chair_lobby.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const Sim := preload("res://scripts/chair_sim.gd")
const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const STEERS := ["slide", "point"]
const START_WAIT := 20.0
## The staff door (chair-race.md 13.3, measured from centrum.json's roads): the ring on the service
## drive's north edge off Łucka, 2 m off its centre line, and the door in the tower's south face behind it
## (spire_staff_door.gd dresses it).
const RING := Vector2(-2712.5, 237.6)
const DOOR := Vector2(-2719.6, 230.4)
const MARK_R := 120.0
const PILL_R := 11.0
const STOP_KMH := 6.0
const PILL := "chairs"
## The saved league ladder's rungs in order (the gentle profile is STAŻ's until the first win).
const RUNGS := ["staz", "etat", "zarzad"]
## The way in from Łucka (centrum.json's roads: the 4.5 m service spur and drive), for the probe's rays.
const DRIVE_IN: Array[Vector2] = [Vector2(-2684.6, 253.0), Vector2(-2685.4, 247.8), Vector2(-2689.0, 239.0),
		Vector2(-2693.0, 235.2), Vector2(-2700.0, 236.4), RING]
## A visit played by the decent script (--chairs=door:bot, lobby:bot): its presses' delays (s).
const AUTO_PRESS := 1.0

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
## PR 3a: the lobby, the lane graph (the probe), the ring and the visit's state.
var lobby: Lobby
var graph: RefCounted
var _poll := 0.0
var _mark_on := false
## This run is a visit through the door (the lobby, the pay) rather than a DEV race.
var _visit := false
var _visit_pending := false
var _fund_paid := false
var _fund_due := 0
var _slot := -1
var _visit_races := 0
var _visit_won := false
var _promoted := false
var _picked := "staz"
var _auto_t := -1.0
## A visit's race between its GO and its result (the ✕ can send the result twice: counted once).
var _race_open := false
## --chairs=door:bot: seconds left to wait for the pill before the flag presses it anyway.
var _await_pill := 0.0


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
	graph = ctx.graph
	_opts = parse(_flag)
	return true


## The flag's options: {"go": true for `gp`, "mode" "door" or "lobby" (PR 3a), "bot", "seed", "feel", "steer", "track", "zoom", "league", "items",
## "hazards"}.
static func parse(flag: String) -> Dictionary:
	var out := {}
	var parts := flag.split(":")
	if parts.is_empty() or not parts[0] in ["gp", "door", "lobby"]:
		return out
	if parts[0] == "gp":
		out["go"] = true
	else:
		out["mode"] = parts[0]
	var i := 1
	while i < parts.size():
		var k := parts[i]
		var v := parts[i + 1] if i + 1 < parts.size() else ""
		match k:
			"bot", "hold":
				out[k] = true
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
				out["zoom"] = clampf(float(v), Match.ZOOM_MIN, Match.ZOOM_MAX)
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
	race_view.started.connect(_on_started)
	lobby = Lobby.new()
	lobby.name = "ChairLobby"
	lobby.log_on = log_on
	parent.add_child(lobby)
	lobby.race_pressed.connect(_on_race_pressed)
	lobby.leave_pressed.connect(_on_leave_pressed)
	lobby.lift_done.connect(_start_race.bind(false))
	lobby.bye_done.connect(func() -> void:
		if phase == Phase.RUN:
			finish())
	hud.context_pressed.connect(func(who: String) -> void:
		if who == PILL and phase == Phase.IDLE:
			hud.hide_pill()
			enter())
	if hud.get("markers") != null:
		# PR 3a: the staff door's mark on both maps, a swivel chair (SERVICE layer, group "chairs").
		hud.markers.put_all("chairs", [{"key": "door", "layer": MapMarkers.Layer.SERVICE, "at": RING, "colour": UiKit.GOLD,
				"shape": MapIcons.POI_CHAIR, "group": "chairs"}])
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == "chairs":
				_ask_in.call_deferred())


## Queue the flag start after the join so the director can wait for camera control.
func joined(ctx: GameCtx) -> void:
	if graph == null:
		graph = ctx.graph
	_log("joined%s" % ("" if _flag == "" else " (--chairs=%s)" % _flag))
	if bool(_opts.get("go", false)):
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			_flag_start_pending = phase == Phase.IDLE)
	match str(_opts.get("mode", "")):
		"door":
			get_tree().create_timer(4.0).timeout.connect(func() -> void:
				probe()
				if bool(_opts.get("bot", false)) and phase == Phase.IDLE:
					_await_pill = 30.0)
		"lobby":
			get_tree().create_timer(1.5).timeout.connect(func() -> void:
				_visit_pending = phase == Phase.IDLE)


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
	if _visit_pending and not _airborne() and start_blocker.call() == "":
		_visit_pending = false
		enter()
		return
	_door_tick(dt)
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
	if hud.pill_shown(PILL):
		hud.hide_pill()
	if _mark != null:
		_mark.visible = false
	_mark_on = false
	_hud_was = hud.visible
	hud.visible = false
	if _car_body != null:
		_car_body.set("vel", Vector3.ZERO)
		_car_body.set("forward_speed", 0.0)
		_car_body.process_mode = Node.PROCESS_MODE_DISABLED
	if _city_drawn.is_valid():
		_city_drawn.call(false)
	race_view.visit = _visit
	if _visit:
		_fund_paid = false
		_fund_due = 0
		_slot = -1
		_visit_races = 0
		_visit_won = false
		_promoted = false
		_picked = top_league(wallet)
		_show_lobby()
		_log("in: the lobby (visit), wallet %d zł" % _zl())
		return
	_start_race(false)


## A race on the canvas: the DEV page's (the session's ladder) or the visit's (the picked league).
func _start_race(again: bool) -> void:
	if phase != Phase.RUN:
		return
	race_view.pt = hud.pt if hud != null and "pt" in hud else 1.0
	# PR 2c: the words (dialogue.json `chair_*` through dialogue.gd) and the sky over Wola by the clock.
	race_view.talk = dialogue
	race_view.hour = float(clock.call()) if clock.is_valid() else 12.0
	race_view.auto = "decent" if bool(_opts.get("bot", false)) else ""
	race_view.hold_card = bool(_opts.get("hold", false))
	race_view.feel = str(_opts.get("feel", "kick"))
	race_view.steer_mode = str(_opts.get("steer", "slide"))
	race_view.track = str(_opts.get("track", "tour"))
	race_view.zoom = float(_opts.get("zoom", Match.ZOOM_DEFAULT))
	race_view.league = str(_opts.get("league", _league))
	if _visit:
		race_view.league = race_league(_picked, wallet)
	race_view.items = bool(_opts.get("items", true))
	race_view.hazards = bool(_opts.get("hazards", true))
	race_view.start(int(_opts.get("seed", 0)), again)
	_log("in: league %s" % race_view.league)


func _on_finished(r: Dictionary) -> void:
	if _visit:
		_visit_finished(r)
		return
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
	if phase != Phase.RUN:
		return
	if _visit:
		# LIFT DOWN or the ✕: Zenek's goodbye, then the car.
		var tag := "bye_won" if _visit_won else "bye_lost"
		if _promoted:
			tag = "league"
		lobby.show_bye(_guard(tag))
		if _auto():
			_auto_t = 0.0
		return
	finish()


func _ended() -> void:
	if race_view.inside:
		race_view.leave()
	if lobby != null:
		lobby.hide_all()
	_visit = false
	_auto_t = -1.0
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


# --- PR 3a: the staff door ------------------------------------------------------------------------

## Into the lobby (the pill, or a flag).
func enter() -> void:
	if phase != Phase.IDLE:
		return
	_visit = true
	start()


func _auto() -> bool:
	return bool(_opts.get("bot", false)) and str(_opts.get("mode", "")) != ""


func _zl() -> int:
	return int(wallet.get("zl")) if wallet != null else 0


## The ring and the pill, four times a second (THE TAPCZAN's door).
func _door_tick(dt: float) -> void:
	_poll -= dt
	if _poll > 0.0 or not vehicle.is_valid():
		return
	_poll = 0.25
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var flying := bool(v[2])
	var d := Vector2(p.x, p.z).distance_to(RING)
	var want_mark := d < MARK_R and not flying
	if want_mark != _mark_on:
		_mark_on = want_mark
		if want_mark:
			set_mark(Vector3(RING.x, _ground(RING), RING.y), 2.2, UiKit.GOLD)
		elif _mark != null:
			_mark.visible = false
	var near := d < PILL_R and not flying and absf(float(v[1])) < STOP_KMH
	if near and free_now.call() and (hud.pill_shown(PILL) or hud.pill_free_for(PILL)):
		if not hud.pill_shown(PILL):
			var w := Sim.ui("enter")
			hud.show_pill(str(w[0]), str(w[1]), PILL)
			print("chairs: pill %s at %.1f m from the ring, %.1f km/h" % [str(w[1]), d, absf(float(v[1]))])
	elif hud.pill_shown(PILL):
		hud.hide_pill()
	if _await_pill > 0.0:
		_await_pill -= 0.25
		if hud.pill_shown(PILL) or _await_pill <= 0.0:
			_log("door: the pill %s, pressed by the flag" % ("shown" if hud.pill_shown(PILL) else "NOT shown in 30 s"))
			_await_pill = 0.0
			hud.hide_pill()
			enter()


## The probe of the door (chair-race.md 13.3's first task; --chairs=door): the ring in play, the nearest
## lane of the connected graph, a route to it from Łucka, solids between the ring and the door, and where
## the car stands. One `chairs: probe` line (printed whether or not --chairs-log is on).
func probe() -> String:
	var parts := PackedStringArray()
	if graph == null:
		parts.append("no lane graph")
	else:
		parts.append("in_play %s" % str(graph.call("in_play", RING)))
		for scc: bool in [false, true]:
			var sn: Array = graph.call("snap", RING, 40.0, Vector2.ZERO, scc)
			var what := "connected lane" if scc else "lane of any kind"
			if sn.is_empty():
				parts.append("no %s within 40 m" % what)
			else:
				var q: Vector2 = graph.call("point_at", int(sn[0]), float(sn[2]))
				parts.append("%s: edge %d at %.1f m" % [what, int(sn[0]), q.distance_to(RING)])
		var n: int = graph.call("nearest_node", RING)
		var np: Vector2 = (graph.get("node_pos") as PackedVector2Array)[n]
		var from: int = graph.call("nearest_node", Vector2(-2660.0, 241.5))
		var dist: PackedFloat32Array = graph.call("distances_to", n)
		parts.append("node %d at %.1f m, from Łucka node %d: %s" % [n, np.distance_to(RING), from,
				"%.0f m by lane" % dist[from] if from >= 0 and dist[from] < INF else "NO ROUTE"])
	if world_node != null and world_node.is_inside_tree():
		var space := world_node.get_world_3d().direct_space_state
		var skip: Array[RID] = []
		if _car_body is CollisionObject3D:
			skip.append((_car_body as CollisionObject3D).get_rid())
		var y := _ground(RING) + 0.6
		var q := PhysicsRayQueryParameters3D.create(Vector3(RING.x, y, RING.y), Vector3(DOOR.x, _ground(DOOR) + 0.6, DOOR.y), 0xFFFFFFFF, skip)
		var hit := space.intersect_ray(q)
		parts.append("ring to door: %s" % ("clear" if hit.is_empty() else "a solid at %.1f m (%s)" % [
				Vector2(hit["position"].x, hit["position"].z).distance_to(RING), str(hit["collider"].name) if hit["collider"] is Node else "?"]))
		# The way in from Łucka along the service drive (centrum.json's roads): a solid on any leg?
		var solids := PackedStringArray()
		for i in DRIVE_IN.size() - 1:
			var a: Vector2 = DRIVE_IN[i]
			var b: Vector2 = DRIVE_IN[i + 1]
			for side: float in [-1.2, 0.0, 1.2]:
				var n := (b - a).normalized().orthogonal() * side
				var r := PhysicsRayQueryParameters3D.create(Vector3(a.x + n.x, _ground(a) + 0.5, a.y + n.y),
						Vector3(b.x + n.x, _ground(b) + 0.5, b.y + n.y), 0xFFFFFFFF, skip)
				var h := space.intersect_ray(r)
				if not h.is_empty():
					solids.append("leg %d (%s)" % [i, str(h["collider"].name) if h["collider"] is Node else "?"])
		parts.append("Łucka to the ring along the drive: %s" % ("clear" if solids.is_empty() else ", ".join(solids)))
	if vehicle.is_valid():
		var v: Array = vehicle.call()
		var p: Vector3 = v[0]
		parts.append("car %.1f m from the ring at %.1f km/h, pill %s (free %s, blocker '%s')" % [Vector2(p.x, p.z).distance_to(RING),
				absf(float(v[1])), "shown" if hud.pill_shown(PILL) else "not shown", str(free_now.call()), str(start_blocker.call())])
	var line := "; ".join(parts)
	print("chairs: probe: " + line)
	return line


# --- PR 3a: the visit ---------------------------------------------------------------------------

## Today as yyyymmdd (the device's date, as the police notebook's day).
static func today() -> int:
	var d := Time.get_date_dict_from_system()
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])


## The highest league the save has open (STAŻ at first).
static func top_league(w: Node) -> String:
	if w == null:
		return "staz"
	var k: Variant = w.get("keep")
	var got := str((k as Dictionary).get("chair_league", "staz")) if k is Dictionary else "staz"
	return got if got in RUNGS else "staz"


## The leagues open to `w`'s save (the chips).
static func open_leagues(w: Node) -> PackedStringArray:
	var out := PackedStringArray()
	for i in RUNGS.find(top_league(w)) + 1:
		out.append(RUNGS[i])
	return out


## The league a race in the picked rung runs: STAŻ's gentle profile until the save's first win.
static func race_league(picked: String, w: Node) -> String:
	var k: Variant = w.get("keep") if w != null else null
	var wins := int((k as Dictionary).get("chair_wins", 0)) if k is Dictionary else 0
	return "gentle" if picked == "staz" and wins == 0 else picked


## The day's paid slots used (0 on a new day).
static func slots_used(w: Node, day: int) -> int:
	var k: Variant = w.get("keep") if w != null else null
	if not k is Dictionary or int((k as Dictionary).get("chair_day", 0)) != day:
		return 0
	return int((k as Dictionary).get("chair_paid", 0))


## The race's pay, pure (chair-race.md 13.9, critique-2 item 18): `place` 1-6, `finished`, the day's
## `slot` this race took (0 the first, -1 none left), whether it is the league's first win. Returns
## {"base", "bonus", "league" (zł), "respect"}; the coffee fund is the visit's, not here.
static func pay_of(place: int, finished: bool, slot: int, league_first: bool) -> Dictionary:
	var t: Dictionary = Sim.table().get("pay", {})
	var out := {"base": 0, "bonus": 0, "league": 0, "respect": 0}
	var slots := int(t.get("slots", 3))
	if finished and place >= 1 and slot >= 0 and slot < slots:
		var zl: Array = t.get("zl", [])
		var rs: Array = t.get("respect", [])
		out["base"] = int(zl[place - 1]) if place - 1 < zl.size() else 0
		out["respect"] = int(rs[place - 1]) if place - 1 < rs.size() else 0
		if slot == 0:
			out["bonus"] = int(out["base"]) * (int(t.get("first_double", 2)) - 1)
	if league_first and finished and place == 1:
		out["league"] = int(t.get("league_first_zl", 150))
		out["respect"] = int(out["respect"]) + int(t.get("league_first_respect", 40))
	return out


## The record keys of `track` under the tune's `rev` (critique-2 item 17): [lap, race].
static func record_keys(track_id: String) -> Array:
	var rev := int(Sim.table().get("rev", 1))
	return ["chair_gp_lap_%s_r%d" % [track_id, rev], "chair_gp_%s_r%d" % [track_id, rev]]


## A line of `chair_guard` (tag) in the player's language.
func _guard(tag: String) -> String:
	if dialogue == null or not dialogue.has_method("line"):
		return ""
	var l: Array = dialogue.call("line", "chair_guard", tag, true)
	return Lang.pick(str(l[0]), str(l[1])) if l.size() >= 2 else ""


func _fund() -> int:
	return int((Sim.table().get("pay", {}) as Dictionary).get("fund", 20))


## The lobby's state for chair_lobby.gd, and Zenek's line for it.
func _show_lobby() -> void:
	var slots := int((Sim.table().get("pay", {}) as Dictionary).get("slots", 3))
	var used := slots_used(wallet, today())
	var k: Dictionary = wallet.get("keep") if wallet != null and wallet.get("keep") is Dictionary else {}
	var tag := "hello"
	if int(k.get("chair_races", 0)) == 0:
		tag = "door"
	elif not _fund_paid and _zl() < _fund():
		tag = "broke"
	elif used >= slots:
		tag = "spent"
	elif used == 0:
		tag = "first"
	var race := Sim.ui("race_go")
	if not _fund_paid:
		race = Sim.ui("race_btn") if _zl() >= _fund() else Sim.ui("race_free")
	var rw := Lang.pick(str(race[0]), str(race[1]))
	if rw.contains("%d"):
		rw = rw % _fund()
	lobby.pt = race_view.pt
	lobby.hour = float(clock.call()) if clock.is_valid() else 12.0
	lobby.show_lobby({"line": _guard(tag), "open": open_leagues(wallet), "league": _picked, "race": rw,
			"bonus": [maxi(0, slots - used), slots]})
	if _auto():
		_auto_t = 0.0


func _tick(dt: float) -> void:
	if _auto_t < 0.0 or phase != Phase.RUN:
		return
	_auto_t += dt
	if _auto_t < AUTO_PRESS:
		return
	_auto_t = -1.0
	if lobby.screen == Lobby.Screen.LOBBY:
		lobby.press_race()
	elif lobby.screen == Lobby.Screen.BYE:
		lobby.tap(Vector2.ZERO)


## RACE: the coffee fund once a visit (on the firm when short), then the lift.
func _on_race_pressed(league: String) -> void:
	if phase != Phase.RUN or not _visit:
		return
	_picked = league if league in open_leagues(wallet) else top_league(wallet)
	if not _fund_paid:
		_fund_paid = true
		var before := _zl()
		if before >= _fund() and wallet.call("spend", _fund()):
			_fund_due = _fund()
		else:
			_fund_due = 0
		_log("coffee fund: %s, wallet %d -> %d" % ["%d zł" % _fund_due if _fund_due > 0 else "on the firm", before, _zl()])
	lobby.show_lift()


func _on_leave_pressed() -> void:
	if phase != Phase.RUN:
		return
	if _visit_races == 0:
		finish()
		return
	lobby.show_bye(_guard("bye_won" if _visit_won else "bye_lost"))


## GO (a race begins, a rematch too): the visit takes the day's next paid slot now, so a ✕ uses it.
func _on_started(again: bool) -> void:
	if not _visit or wallet == null:
		return
	var day := today()
	var slots := int((Sim.table().get("pay", {}) as Dictionary).get("slots", 3))
	var used := slots_used(wallet, day)
	var k: Dictionary = wallet.get("keep")
	k["chair_day"] = day
	if used < slots:
		_slot = used
		k["chair_paid"] = used + 1
	else:
		_slot = -1
		k["chair_paid"] = used
	k["chair_rev"] = int(Sim.table().get("rev", 1))
	_race_open = true
	if wallet.has_method("save"):
		wallet.call("save")
	_log("go: %s, slot %s of the day's %d" % ["rematch" if again else "race", str(_slot + 1) if _slot >= 0 else "none (spent)", slots])


## The visit's race is over (its card, or the ✕): the counts, the leagues, the pay, the records and the slip.
func _visit_finished(r: Dictionary) -> void:
	if not _race_open:
		return
	_race_open = false
	_visit_races += 1
	var done := bool(r.get("finished", false))
	var place := int(r.get("place", 0))
	var lg := str(r.get("league", _picked))
	var rung := "staz" if lg == "gentle" else lg
	var won := done and place == 1
	var k: Dictionary = wallet.get("keep")
	k["chair_races"] = int(k.get("chair_races", 0)) + 1
	var league_first := false
	if won:
		_visit_won = true
		k["chair_wins"] = int(k.get("chair_wins", 0)) + 1
		if not k.has("chair_first_" + rung):
			league_first = true
			k["chair_first_" + rung] = today()
	var up := next_league(lg, place, done)
	up = "staz" if up == "gentle" else up
	if RUNGS.find(up) > RUNGS.find(top_league(wallet)):
		k["chair_league"] = up
		_promoted = true
		_log("league open: %s" % up)
	var pay := pay_of(place, done, _slot, league_first)
	var zl := int(pay["base"]) + int(pay["bonus"]) + int(pay["league"])
	var respect := int(pay["respect"])
	var before := _zl()
	if zl > 0 or respect > 0:
		wallet.call("pay", zl, respect, "chair_gp")
	elif wallet.has_method("save"):
		wallet.call("save")
	var rows: Array = []
	if _slot >= 0 and done:
		rows.append(["slip_base", int(pay["base"])])
		if int(pay["bonus"]) > 0:
			rows.append(["slip_bonus", int(pay["bonus"])])
	if int(pay["league"]) > 0:
		rows.append(["slip_league", int(pay["league"])])
	if _fund_due > 0:
		rows.append(["slip_fund", -_fund_due])
	var slip := {"rows": rows, "total": zl - _fund_due, "spent": _slot < 0, "quit": not done and _slot >= 0,
			"record": _records(r) if done else ""}
	_log("pay: P%d %s, slot %s, double %s, league first %s: %d zł + %d respect, fund %d, wallet %d -> %d" % [place,
			"finished" if done else "not finished", str(_slot + 1) if _slot >= 0 else "none", str(_slot == 0 and done),
			str(league_first), zl, respect, _fund_due, before, _zl()])
	_fund_due = 0
	race_view.slip = slip
	# A rematch from the card runs the picked rung (STAŻ proper after the first win).
	race_view.league = race_league(_picked, wallet)


## The records of a finished race under the tune's rev (wallet.gd at 0.01 s); the card's headline: the race
## record's gain, else the lap record's, else FIRST RECORD on the first time the race is kept ("" none).
func _records(r: Dictionary) -> String:
	var keys := record_keys(str(r.get("track", "tour")))
	var lap_prev: float = wallet.call("best_time", keys[0])
	var race_prev: float = wallet.call("best_time", keys[1])
	var t := float(r.get("time", INF))
	var lap := float(r.get("best_lap", INF))
	var key := ""
	var gain := 0.0
	if t < INF and bool(wallet.call("record", keys[1], t, 0.01)):
		key = "record_new" if race_prev < 0.0 else "record_race"
		gain = race_prev - snappedf(t, 0.01)
	if lap < INF and bool(wallet.call("record", keys[0], lap, 0.01)) and key != "record_race" and lap_prev >= 0.0:
		key = "record_lap"
		gain = lap_prev - snappedf(lap, 0.01)
	if key == "":
		return ""
	_log("record: %s, race %.2f (was %.2f), lap %.2f (was %.2f)" % [key, t, race_prev, lap, lap_prev])
	var w := Sim.ui(key)
	var pl := str(w[0])
	var en := str(w[1])
	if key != "record_new":
		pl = pl % ("%.2f" % gain).replace(".", ",")
		en = en % ("%.2f" % gain)
	return Lang.pick(pl, en)
